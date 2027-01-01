"""The verbs that change one phase: what it is, where it has got to, and what happened on the way."""
import re

from . import needs, paths, rules, shared, shared_write, stamps
from .netint import to_int
from .out import err, fail, say
from .plan_items import (ITERATION_CAP, add_row, effective_cap, find_node, find_phase, finished, has_run_order, order_value,
                         phase_kind, run_order, stage, ws_of_phase)
from .psrules import Obj, blank, ceq, eq, has, lower, lst, match, net, prop, s, trim
from .state import phase_or_fail, read_state, write_state
from .write_plan import make_phase_folder, new_phase, say_needs

STAGES = ("planned", "grounding", "investigating", "planning", "implementing", "verifying", "awaiting-human", "enacting",
          "recording", "delivered", "waiting", "escalated", "abandoned")
FRICTION_KINDS = ("correction", "rework", "assertion", "gap", "stale-doc", "dispatch-write")
PASS_STAGE = {"ground": "investigating", "investigate": "planning", "plan": "implementing", "implement": "verifying",
              "verify": "awaiting-human", "human": "enacting", "enact": "recording", "record": "delivered"}
HOLD_STAGE = {"ground": "grounding", "investigate": "investigating", "plan": "planning", "implement": "implementing",
              "verify": "verifying", "human": "awaiting-human", "enact": "enacting", "record": "recording"}
PASSING = ("DONE", "APPROVED", "PASS", "N/A")


def _open_phase(options, *required):
    """(project, state, phase) for a verb that names a phase, read for writing."""
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, *required)
    state = read_state(project.slug, for_write=True)
    return project, state, phase_or_fail(state, options.Phase)


def append(phase, name, entry):
    """Add an entry to one of a phase's lists, and return how many it now holds."""
    phase[name] = lst(prop(phase, name)) + [entry]
    return len(phase[name])


# ------------------------------------------------------------- what a phase is --

def _run_order_clash(state, ws, order, but=None):
    taken = rules.run_order_free(state, ws, order, but)
    if taken is None:
        return
    text = "Run order %d is already taken in %s by '%s'." % (order, s(ws), s(taken["id"]))
    if but is None:
        text += (" Move it first with revise-phase; two phases sharing an order makes 'what runs next' arbitrary while status "
                 "answers it confidently.")
    fail(92, text)


def _owner_needs_sharing(project):
    if not paths.is_shared(project.slug):
        fail(90, "-Owner is for a project that shares its progress; '%s' keeps its progress on this machine, so its phases have no "
                 "owner. Nothing was written." % project.slug)


def add_phase(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Scope", "Actor")
    rules.one_of(options.Actor, rules.ACTORS, "Actor")
    kind = options.Kind or "deliver"
    rules.one_of(kind, rules.PHASE_KINDS, "Kind")
    slug, phase_id, ws = project.slug, options.Phase, ws_of_phase(options.Phase)
    state = read_state(slug, for_write=True)
    node = find_node(state, ws)
    if node is None:
        fail(94, "Workstream '%s' does not exist. A phase's id carries its workstream." % ws)
    if not eq(node["role"], "workstream"):
        fail(93, "'%s' is a %s. Only a workstream may contain phases (charter P17)." % (ws, s(node["role"])))
    rules.not_abandoned(node)
    if find_phase(state, phase_id) is not None:
        fail(90, "Phase '%s' already exists." % phase_id)
    rules.kind_fits(state, node, phase_id, kind)
    owner = options.Owner
    if owner:
        _owner_needs_sharing(project)
        shared_write.assert_person(slug, owner, "Owner")
    elif paths.is_shared(slug):
        owner = shared_write.writer(slug)
    if options.RunOrder >= 0:
        _run_order_clash(state, ws, options.RunOrder)
    if options.Due:
        rules.date(options.Due, "Due")
    repos = rules.split_list(options.Repos)
    rules.repos_declared(project, repos)
    wanted = needs.read_phase_needs(state, slug, phase_id, ws, options.Needs, True) if options.given("Needs") else []
    phase = new_phase(phase_id, ws, options.Scope, options.Actor, options.RunOrder, repos, options.Due or None,
                      options.PromptPath or None)
    if owner:
        phase["owner"] = owner
    if wanted:
        phase["needs"] = wanted
    if not eq(kind, "deliver"):
        phase["kind"] = kind
    add_row(state, "phases", phase)
    write_state(slug, state)
    make_phase_folder(slug, phase_id)
    say("Added phase %s (actor: %s, order: %s%s%s%s)."
        % (phase_id, options.Actor, options.RunOrder if options.RunOrder >= 0 else "NOT DECLARED",
           ", owner: " + shared.person_text(slug, owner) if owner else "",
           ", needs: " + rules.ids_of(wanted) if wanted else "", ", kind: " + kind if not eq(kind, "deliver") else ""))
    if eq(kind, "replan"):
        say("  While it is open, every other unfinished phase of %s is held where it is, and status names %s."
            % (ws, phase_id))
    if options.RunOrder < 0:
        say("  NOTE: no run order declared. status will refuse to guess what runs next.")


def _correct(project, state, phase, options):
    """The one thing a finished phase still takes: a dated correction beside its scope."""
    rules.require(options, "Correction")
    at = stage(phase)
    if not has(("delivered", "handed-over"), at):
        if not eq(at, "planned"):
            rules.phase_owner(project, phase, "revise")
        fail(90, "Phase '%s' is not delivered, so its scope is still yours to change: use -Scope. -Correction is for a delivered or "
                 "handed-over phase." % options.Phase)
    if (options.Scope or options.Actor or options.Repos or options.Due or options.PromptPath or options.Owner or options.Needs
            or options.Kind or options.RunOrder >= 0):
        fail(90, "-Correction stands alone. Phase '%s' is %s and every other revise-phase parameter still refuses; nothing was "
                 "stored." % (options.Phase, at))
    count = append(phase, "corrections", Obj([("at", stamps.now()), ("text", options.Correction)]))
    write_state(project.slug, state)
    say("Correction appended to %s. (%d recorded; the scope is unchanged.)" % (options.Phase, count))


def _revise_owner(project, phase, options):
    _owner_needs_sharing(project)
    if not eq(stage(phase), "planned"):
        fail(90, "Phase '%s' is %s, so its owner can no longer change: work has started under them. If they cannot finish it, hand "
                 "it over: keel-state.ps1 hand-over -Phase %s -To <person id> -Detail \"<why>\". Nothing was written."
             % (options.Phase, stage(phase), options.Phase))
    shared_write.assert_person(project.slug, options.Owner, "Owner")


def _revised_repos(project, text):
    names = rules.split_list(text)
    if eq(trim(text), "none") and not has(paths.declared_repos(project.config).names(), "none"):
        names = []
    rules.repos_declared(project, names)
    return names


def revise_phase(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    node = find_node(state, phase["ws"])
    rules.not_abandoned(node)
    if options.given("Correction"):
        _correct(project, state, phase, options)
        return
    rules.phase_open(project, phase)
    at = stage(phase)
    if eq(at, "delivered"):
        fail(90, "Phase '%s' is delivered. Its record cites evidence that exists and checks that were run. If delivered work needs "
                 "redoing, that is a NEW phase whose scope says what it supersedes." % options.Phase)
    if not eq(at, "planned"):
        rules.phase_owner(project, phase, "revise")
    if options.Owner:
        _revise_owner(project, phase, options)
    wanted = None
    if options.given("Needs"):
        wanted = needs.read_phase_needs(state, project.slug, options.Phase, s(phase["ws"]), options.Needs, False)
    if options.Kind:
        if has(("handed-over", "abandoned"), at):
            fail(90, "Phase '%s' is %s, so its kind no longer matters. Nothing was written." % (options.Phase, at))
        rules.one_of(options.Kind, rules.PHASE_KINDS, "Kind")
        rules.kind_fits(state, node, options.Phase, options.Kind)
    before = rules.phase_signature(phase)
    if options.Owner:
        phase["owner"] = options.Owner
    if options.Scope:
        phase["scope"] = options.Scope
    if options.Actor:
        rules.one_of(options.Actor, rules.ACTORS, "Actor")
        phase["actor"] = options.Actor
    if options.Repos:
        phase["repos"] = _revised_repos(project, options.Repos)
    if options.Due:
        rules.date(options.Due, "Due")
        phase["due"] = options.Due
    if options.PromptPath:
        phase["promptPath"] = options.PromptPath
    if options.Kind and (not eq(options.Kind, "deliver") or phase.has("kind")):
        phase["kind"] = options.Kind
    if options.RunOrder >= 0:
        _run_order_clash(state, phase["ws"], options.RunOrder, phase["id"])
        phase["runOrder"] = options.RunOrder
    if wanted:
        phase["needs"] = wanted
    elif wanted is not None:
        phase.remove("needs")
    if not ceq(rules.phase_signature(phase), before):
        phase["revisedAt"] = stamps.now()
    write_state(project.slug, state)
    say("Revised %s." % options.Phase)
    if wanted is not None:
        say_needs(wanted)


# ------------------------------------------------------------- where it got to --

def set_stage(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Stage")
    rules.one_of(options.Stage, STAGES, "Stage")
    if eq(options.Stage, "waiting"):
        fail(90, "Use 'set-waiting' for the waiting stage - it needs -WaitingOn and -ReviewOn (charter P19).")
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    rules.phase_open(project, phase)
    rules.phase_owner(project, phase, "set-stage")
    if eq(stage(phase), "delivered") and not eq(options.Stage, "delivered"):
        fail(90, "Phase '%s' is delivered and cannot move backwards." % options.Phase)
    rules.not_abandoned(find_node(state, phase["ws"]))
    phase["stage"], phase["waitingOn"], phase["reviewOn"] = options.Stage, None, None
    write_state(project.slug, state)
    say("%s -> %s" % (options.Phase, options.Stage))


def set_waiting(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    if blank(options.WaitingOn):
        fail(95, "-WaitingOn is required: name who or what this waits on. 'them' is not a name (charter P19).")
    if blank(options.ReviewOn):
        fail(95, "-ReviewOn is required: the date this gets re-checked. A wait with no review date is an abandoned phase wearing a "
                 "status (charter P19).")
    rules.date(options.ReviewOn, "ReviewOn")
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    rules.phase_open(project, phase)
    rules.phase_owner(project, phase, "set-waiting")
    if eq(stage(phase), "delivered"):
        fail(90, "Phase '%s' is delivered." % options.Phase)
    rules.not_abandoned(find_node(state, phase["ws"]))
    phase["stage"], phase["waitingOn"], phase["reviewOn"] = "waiting", options.WaitingOn, options.ReviewOn
    write_state(project.slug, state)
    say("%s is waiting on '%s', review %s." % (options.Phase, options.WaitingOn, options.ReviewOn))


def _latest_gate(phase):
    """(name, entry) of the gate recorded last, None with none."""
    held, best = prop(phase, "gates"), None
    for name, entry in held.items() if isinstance(held, Obj) else ():
        if best is None or stamps.ticks(prop(entry, "at")) > stamps.ticks(prop(best[1], "at")):
            best = (name, entry)
    return best


def clear_waiting(options):
    project, state, phase = _open_phase(options)
    rules.phase_open(project, phase)
    rules.phase_owner(project, phase, "clear-waiting")
    if not eq(stage(phase), "waiting"):
        fail(90, "Phase '%s' is not waiting (stage: %s)." % (options.Phase, stage(phase, "?")))
    latest, back, from_gate = _latest_gate(phase), "planned", "no gate recorded yet"
    if latest is not None:
        verdict = s(prop(latest[1], "verdict", ""))
        back = (PASS_STAGE if has(PASSING, verdict) else HOLD_STAGE).get(lower(latest[0]))
        from_gate = "from its latest recorded gate '%s' = %s" % (latest[0], verdict)
    phase["stage"], phase["waitingOn"], phase["reviewOn"] = back, None, None
    write_state(project.slug, state)
    say("%s is no longer waiting; stage %s, %s." % (options.Phase, s(back), from_gate))


# ------------------------------------------------------------------- the loops --

def _cap_reached(phase, phase_id, used, cap, cap_text):
    """The refusal at the cap. It prints every round, so that whoever decides sees them all."""
    err("KEEL-STATE: CAP-REACHED. %s has already looped %d times (%s). Nothing was incremented. Run set-stage -Stage escalated and "
        "hand the accumulated feedback to the human. The cap is this script's verdict, not your memory of how many times you have "
        "looped." % (phase_id, used, cap_text))
    rounds = []
    for place, entry in enumerate(lst(prop(phase, "friction"))):
        detail = s(prop(entry, "detail", ""))
        found = match(r"^iteration (\d+) triggered by ", detail)
        if eq(prop(entry, "kind", ""), "rework") and found:
            rounds.append(((2 * to_int(found.group(1)), place), prop(entry, "at", "?"), detail))
    for place, lift in enumerate(lst(prop(phase, "capLifts"))):
        after = to_int(prop(lift, "afterIteration", 0))
        rounds.append(((2 * after + 1, place), prop(lift, "at", "?"),
                       "cap lifted by %s round(s) after round %d on the operator's words: %s"
                       % (s(prop(lift, "rounds", "?")), after, s(prop(lift, "words", "")))))
    err("KEEL-STATE:   rounds recorded on %s, oldest first:" % phase_id)
    if not rounds:
        err("KEEL-STATE:     (none recorded)")
    for _, at, text in sorted(rounds, key=lambda row: row[0]):
        err("KEEL-STATE:     [%s] %s" % (stamps.local(at), text))
    rules.stop(2)


def new_iteration(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Trigger")
    rules.one_of(options.Trigger, ("verify", "human", "enact", "plan"), "Trigger")
    rules.require(options, "Detail")
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    rules.phase_open(project, phase)
    rules.phase_owner(project, phase, "loop on")
    rules.not_abandoned(find_node(state, phase["ws"]))
    used, cap = to_int(prop(phase, "iterations", 0)), effective_cap(phase)
    lifted = "%d plus %d lifted" % (ITERATION_CAP, cap - ITERATION_CAP) if lst(prop(phase, "capLifts")) else ""
    if used >= cap:
        _cap_reached(phase, options.Phase, used, cap, "cap %d%s" % (cap, ": " + lifted if lifted else ""))
    phase["iterations"] = used + 1
    append(phase, "friction", Obj([("kind", "rework"), ("detail", "iteration %d triggered by %s: %s"
                                                        % (used + 1, options.Trigger, options.Detail)),
                                   ("at", stamps.now())]))
    write_state(project.slug, state)
    say("%s iteration %d of %d (trigger: %s%s)." % (options.Phase, used + 1, cap, options.Trigger,
                                                    "; cap " + lifted if lifted else ""))


def lift_cap(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    if blank(options.Rounds):
        fail(95, "-Rounds is required for 'lift-cap': how many extra rounds the operator authorised.")
    if blank(options.Detail):
        fail(95, "-Detail is required for 'lift-cap': the operator's own words authorising the rounds. A lift with no words is not "
                 "on the record.")
    if not re.search(r"^[1-9][0-9]{0,2}$", options.Rounds):
        fail(90, "-Rounds '%s' is not a whole number from 1 to 999." % options.Rounds)
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    rules.phase_open(project, phase)
    rules.phase_owner(project, phase, "lift the cap of")
    rules.not_abandoned(find_node(state, phase["ws"]))
    if finished(phase):
        fail(90, "%s is %s. A lift there changes nothing, and would be a misleading record." % (options.Phase, stage(phase)))
    used = to_int(prop(phase, "iterations", 0))
    append(phase, "capLifts", Obj([("rounds", int(options.Rounds)), ("afterIteration", used), ("words", options.Detail),
                                   ("at", stamps.now())]))
    write_state(project.slug, state)
    cap = effective_cap(phase)
    say("%s cap lifted by %s round(s) on the record: cap %d (%d plus %d lifted), %d used."
        % (options.Phase, options.Rounds, cap, ITERATION_CAP, cap - ITERATION_CAP, used))
    say("  operator's words: " + options.Detail)
    say("  A new-iteration refused at the cap recorded nothing: issue it again. An escalated phase resumes at its next "
        "record-verdict.")


def note_friction(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    rules.require(options, "Kind")
    rules.one_of(options.Kind, FRICTION_KINDS, "Kind")
    rules.require(options, "Detail")
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    count = append(phase, "friction", Obj([("kind", options.Kind), ("detail", options.Detail), ("at", stamps.now())]))
    write_state(project.slug, state)
    say("Noted %s on %s. (%d friction item(s) recorded for this phase.)" % (options.Kind, options.Phase, count))


def open_question(options):
    project, state, phase = _open_phase(options, "Question")
    answered = bool(options.Answer)
    append(phase, "questions", Obj([("question", options.Question), ("answer", options.Answer or None),
                                    ("resolvedBy", "agent" if answered else None), ("at", stamps.now())]))
    write_state(project.slug, state)
    if answered:
        say("Logged an auto-resolved question on %s. It will be re-surfaced at the human gate." % options.Phase)
    else:
        say("Logged an open question on %s." % options.Phase)


# ------------------------------------------------------------------- hand-over --

def _successor(state, phase_id):
    """The id that continues a phase: the first free letter after its own."""
    base = re.match(net(r"^W\d+\.\d+"), phase_id)
    base = base.group(0) if base else ""
    last = phase_id[-1] if re.search("[a-z]$", phase_id) else "a"
    for code in range(ord(last) + 1, ord("z") + 1):
        if find_phase(state, base + chr(code)) is None:
            return base + chr(code)
    return fail(90, "Phase '%s' has no free successor id: every letter after its own up to z is taken under %s. Plan the rest as a "
                    "new phase with add-phase. Nothing was written." % (phase_id, base))


def hand_over(options):
    project = paths.project_or_fail(options.Path)
    rules.require_phase(options)
    slug, phase_id = project.slug, options.Phase
    if not paths.is_shared(slug):
        fail(90, "hand-over is for a project that shares its progress: it hands a phase to another person, and '%s' keeps its "
                 "progress on this machine. Nothing was written." % slug)
    rules.require(options, "To", "Detail")
    state = read_state(slug, for_write=True)
    phase = phase_or_fail(state, phase_id)
    rules.not_abandoned(find_node(state, phase["ws"]))
    at = stage(phase)
    if eq(at, "planned"):
        fail(90, "Phase '%s' is planned: no work has started, so change its owner instead: keel-state.ps1 revise-phase -Phase %s "
                 "-Owner <person id>. Nothing was written." % (phase_id, phase_id))
    if eq(at, "handed-over"):
        fail(90, "Phase '%s' was already handed over: %s continues it. Hand that one over instead. Nothing was written."
             % (phase_id, s(prop(phase, "handedOverTo", "?"))))
    if finished(phase):
        fail(90, "Phase '%s' is %s, so it is finished and there is nothing to hand over. Nothing was written." % (phase_id, at))
    shared_write.assert_person(slug, options.To, "To")
    after = _successor(state, phase_id)
    new = new_phase(after, phase["ws"], phase["scope"], prop(phase, "actor", "agent"), run_order(phase),
                    lst(prop(phase, "repos")), prop(phase, "due"), prop(phase, "promptPath"))
    new["owner"], new["needs"], new["continues"] = options.To, lst(prop(phase, "needs")), phase_id
    if order_value(phase) is not None:
        new["order"] = order_value(phase)
    if not eq(phase_kind(phase), "deliver"):
        new["kind"] = phase_kind(phase)
    phase["stage"], phase["handedOverTo"], phase["handOverReason"] = "handed-over", after, options.Detail
    phase["waitingOn"], phase["reviewOn"] = None, None
    add_row(state, "phases", new)
    write_state(slug, state)
    make_phase_folder(slug, after)
    say("%s handed over to %s: %s continues it from grounding, at run order %s. Reason: %s"
        % (phase_id, shared.person_text(slug, options.To), after,
           s(run_order(phase)) if has_run_order(phase) else "NOT DECLARED", options.Detail))
    say("  %s is finished. Its artifacts are evidence for %s to re-measure, never to inherit." % (phase_id, after))
    say("  Commit and push now, so the new owner sees %s." % after)
