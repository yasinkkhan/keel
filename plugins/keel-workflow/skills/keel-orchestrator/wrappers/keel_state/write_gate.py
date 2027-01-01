"""A gate's verdict, and the reading taken before and after a helper is sent out."""

from . import binding, binding_write, contracts, paths, rules, stamps
from .files import write_json
from .out import fail, say
from .plan_items import find_node, stage
from .psjson import read_json
from .psrules import Obj, PSError, blank, delete_file, eq, exists, give, has, lower_local, prop, s
from .state import lock, phase_or_fail, read_state, write_state
from .write_phase import HOLD_STAGE, PASS_STAGE, PASSING, append
from .write_plan import freed_by

VERDICTS = {"ground": ("DONE",), "investigate": ("DONE", "BLOCKED"), "plan": ("APPROVED", "REJECTED"),
            "implement": ("DONE",), "verify": ("PASS", "FAIL", "INCONCLUSIVE"), "human": ("APPROVED", "REJECTED"),
            "enact": ("DONE", "N/A", "DEFERRED"), "record": ("DONE",)}
# The stages a verdict does not move a phase out of.
_STAYS = ("waiting", "abandoned")


def _enact_answers(options):
    """Asked before the act and not after: an act that can be neither undone nor observed is held."""
    if blank(options.Reversible):
        fail(95, "-Reversible none|partial|full is required to record 'enact'. Declared before the act, not discovered after "
                 "(charter P21).")
    rules.one_of(lower_local(options.Reversible), ("none", "partial", "full"), "Reversible")
    if blank(options.Observable):
        fail(95, "-Observable yes|no is required to record 'enact'. An irreversible act whose outcome is unobservable holds until it "
                 "can be observed.")
    rules.one_of(lower_local(options.Observable), ("yes", "no"), "Observable")
    if lower_local(options.Reversible) == "none" and lower_local(options.Observable) == "no" and eq(options.Verdict, "DONE"):
        fail(95, "Refusing DONE: this act is irreversible AND its outcome is currently unobservable. Record DEFERRED and hold until "
                 "it can be observed (charter P21).")


def _bind(project, phase, gate, options, gates, entry, state):
    """Bind a verify verdict to what it covered, or compare a later gate with that. Returns what prints it."""
    if gate == "verify" and has(("PASS", "INCONCLUSIVE"), options.Verdict):
        entry["binding"] = taken = binding_write.new_binding(project, paths.read_config(project.config), phase,
                                                             options.Verdict)
        if taken["error"]:
            return lambda: say("note: %s's verify verdict is recorded, but its binding could not be taken: %s. Later gates will "
                               "say so." % (options.Phase, taken["error"]))
    elif gate in ("human", "enact", "record"):
        before = prop(prop(gates, "verify"), "binding")
        if before is not None:
            result = binding.compare(before, project, phase, state)
            entry["bindingCheck"] = binding_write.check_entry(result, project)
            return lambda: binding_write.say_gate(options.Phase, before, result)
    return lambda: None


def record_verdict(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Gate")
    gate = lower_local(options.Gate)
    if gate not in VERDICTS:
        fail(90, "-Gate '%s' is not a gate. Expected one of: %s." % (options.Gate, ", ".join(VERDICTS)))
    rules.require(options, "Verdict")
    verdict = options.Verdict
    rules.one_of(verdict, VERDICTS[gate], "Verdict (for gate '%s')" % options.Gate)
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    rules.phase_open(project, phase)
    rules.phase_owner(project, phase, "record a verdict on")
    if eq(stage(phase), "delivered"):
        fail(90, "Phase '%s' is delivered; its gates are closed." % options.Phase)
    delivers = gate == "record"  # its one verdict is DONE
    if delivers and eq(stage(phase), "abandoned"):
        fail(90, "Phase '%s' is abandoned and cannot be delivered: %s. Work that did happen takes a new phase."
             % (options.Phase, s(prop(phase, "abandonedReason", ""))))
    rules.not_abandoned(find_node(state, phase["ws"]))
    if gate == "enact" and has(("DONE", "DEFERRED"), verdict):
        _enact_answers(options)
    contracts.check(phase, options.Gate, verdict, project.slug, paths.read_config(project.config))
    gates = prop(phase, "gates")
    if gates is None:
        phase["gates"] = gates = Obj()
    entry = Obj([("verdict", verdict), ("at", stamps.now()), ("artifact", options.Artifact or contracts.ARTIFACTS.get(gate))])
    if gate == "enact":
        entry["reversible"] = lower_local(options.Reversible) or None
        entry["observable"] = lower_local(options.Observable) or None
    say_binding = _bind(project, phase, gate, options, gates, entry, state)
    give(gates, options.Gate, entry)
    freed, why = [], None
    if delivers:
        freed, why = freed_by(state, project.slug, lambda: phase.__setitem__("stage", PASS_STAGE[gate]))
    elif not has(_STAYS, stage(phase)):
        phase["stage"] = (PASS_STAGE if has(PASSING, verdict) else HOLD_STAGE)[gate]
    write_state(project.slug, state)
    say_binding()
    say("%s gate '%s' = %s (recorded %s)." % (options.Phase, options.Gate, verdict, stamps.local(stamps.now())))
    if delivers:
        say("%s is DELIVERED." % options.Phase)
    for text in freed:
        say(text)
    if why:
        say("WARNING: could not list the waiting phases %s's delivery frees: %s. The verdict is recorded regardless."
            % (options.Phase, why))


# ------------------------------------------------------------------- dispatches --

def _read_or_none(path):
    try:
        return read_json(path)
    except PSError:
        return None


def dispatch_open(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Name")
    lock(project.slug)
    phase = phase_or_fail(read_state(project.slug), options.Phase)
    path = binding_write.dispatch_path(project.slug, options.Phase, options.Name)
    if exists(path):
        fail(90, "Dispatch '%s' is already open on %s (opened %s). Close it with dispatch-close -Phase %s -Name '%s' before opening "
                 "it again, or give this dispatch another name. Nothing was written."
             % (options.Name, options.Phase, stamps.local(prop(_read_or_none(path), "openedAt", "?")), options.Phase,
                options.Name))
    held = binding_write.new_dispatch(project, paths.read_config(project.config), phase, options.Name)
    write_json(path, held)
    if held["error"]:
        say("WARNING: dispatch '%s' on %s is open, but the trees could not be read at open: %s. Its close will say that nothing can "
            "be compared." % (options.Name, options.Phase, held["error"]))
    elif not held["trees"]:
        say("dispatch '%s' on %s: this project has no git tree, so the project folder and the repos it uses cannot be compared; only "
            "the phase folder is." % (options.Name, options.Phase))


def dispatch_close(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Name")
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    path = binding_write.dispatch_path(project.slug, options.Phase, options.Name)
    if not exists(path):
        fail(90, "No dispatch '%s' is open on %s, so there is nothing to close. Run dispatch-open -Phase %s -Name '%s' before the "
                 "helper starts. Nothing was written." % (options.Name, options.Phase, options.Phase, options.Name))
    held = _read_or_none(path)
    if held is None:
        moved, error, opened = [], "its reading at open could not be read back", "?"
    else:
        opened = stamps.local(prop(held, "openedAt", "?"))
        moved, error = binding_write.compare_dispatch(held, project, phase)
    at = stamps.now()
    if error:
        say("WARNING: dispatch '%s' on %s (opened %s) could not be compared: %s. What was written while it was out is not known."
            % (options.Name, options.Phase, opened, error))
    elif moved:
        while_out = "out from %s to %s: %d path(s) written while it was out:" % (opened, stamps.local(at), len(moved))
        say("WARNING: dispatch '%s' on %s, %s" % (options.Name, options.Phase, while_out))
        for one in moved:
            say("  " + binding_write.shown(one))
        say("  Name each in this gate's artifact and leave each file in place until the operator says what to do with it. A path "
            "the session wrote itself in that window is named too.")
        append(phase, "friction", Obj([("kind", "dispatch-write"),
                                       ("detail", "dispatch '%s', %s %s" % (options.Name, while_out, "; ".join(
                                           binding_write.shown(one) for one in moved))), ("at", at)]))
        write_state(project.slug, state)
    delete_file(path)
