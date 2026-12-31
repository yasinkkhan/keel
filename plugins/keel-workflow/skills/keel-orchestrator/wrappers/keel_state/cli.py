"""From a command line to a verb, and every way out: an exit code and one line."""
import os

from . import helptext, locks, outbound, verbs_plan, verbs_projects, verbs_signals, verbs_status
from .options import HelpAsked, read
from .out import Stop, err, fail, flush
from .proc import OutwardRefused
from .psrules import PSError, blank, trim

# Each verb built so far, with the options that make a call one that writes.
READS = {
    "resolve": (verbs_projects.resolve, ()),
    "list": (verbs_projects.list_projects, ()),
    "repos": (verbs_projects.repos, ()),
    "status": (verbs_status.status, ()),
    "tree": (verbs_plan.tree, ()),
    "goal-coverage": (verbs_plan.goal_coverage, ()),
    "order": (verbs_plan.show_order, ("Set", "Id", "Before", "After", "First", "Last")),
    "signals": (verbs_signals.signals, ()),
    "signals-target": (verbs_signals.signals_target, ("Repo", "Clear")),
    "signals-name": (verbs_signals.signals_name, ("Project", "Allow", "Clear")),
    "signals-push": (verbs_signals.signals_push, ("Apply",)),
    "signals-relink": (verbs_signals.signals_relink, ("Apply",)),
    "items": (verbs_signals.items, ()),
}

# The verbs that write, still to come. The old tool runs them until then.
WRITES = ("init-project ack-keel-version handoff share-progress join conclude-project add-repo add-goal set-goal-status "
          "revise-goal add-epic add-workstream add-phase revise-epic revise-workstream revise-phase set-stage set-waiting "
          "clear-waiting record-verdict new-iteration lift-cap note-friction open-question abandon hand-over close "
          "dispatch-open dispatch-close signal adopt-signal judge-signal resolve-signal send answer-item").split()


def _not_built(what):
    fail(90, "%s is not built yet in this tool, so nothing was written. Use keel-state.ps1." % what)


def run(options):
    if blank(options.Command):
        helptext.show()
        return
    verb = options.Command.lower()
    # Checked before any verb runs, so that no verb can refuse it after a write.
    if verb != "signals-target" and not blank(options.Repo) and not outbound.is_repo(trim(options.Repo)):
        fail(90, "-Repo '%s' is not owner/name (for example octo-org/keel-reports). Nothing was written and nothing was "
                 "sent." % options.Repo)
    if verb in WRITES:
        _not_built("'%s'" % verb)
    if verb not in READS:
        fail(90, "Unknown command '%s'. Run with no arguments for the verb list." % options.Command)
    act, writing = READS[verb]
    # An empty -Id, or a switch set to nothing, is none to the old tool; every other option here counts once it is given.
    used = [name for name in writing if options.given(name) and getattr(options, name) is not False
            and not (name == "Id" and options.Id == "")]
    if used:
        _not_built("'%s' with -%s" % (verb, used[0]))
    act(options)


def main(argv):
    code = 0
    try:
        try:
            run(read(argv))
        except HelpAsked:
            helptext.show()
        except (PSError, OutwardRefused, OSError) as problem:
            err("KEEL-STATE: %s" % problem)
            code = 1
        except Stop:
            raise
        except Exception as problem:  # a defect in this tool: one line that says where, and no trace
            where = problem.__traceback__
            while where.tb_next:
                where = where.tb_next
            err("KEEL-STATE: this tool failed in %s, line %d: %s: %s" % (
                os.path.basename(where.tb_frame.f_code.co_filename), where.tb_lineno, type(problem).__name__, problem))
            code = 1
        flush()
    except Stop as stop:
        flush()
        code = stop.code
    finally:
        locks.leave_all()
    return code
