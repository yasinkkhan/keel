"""From a command line to a verb, and every way out: an exit code and one line."""
import os

from . import (helptext, locks, outbound, paths, send_signal, verbs_plan, verbs_projects, verbs_signals, verbs_status,
               write_gate, write_item, write_phase, write_plan, write_project, write_signal)
from .options import HelpAsked, read
from .out import Stop, err, fail, flush
from .proc import OutwardRefused
from .psrules import PSError, blank, eq, trim

VERBS = {
    "init-project": write_project.init_project, "resolve": verbs_projects.resolve, "list": verbs_projects.list_projects,
    "status": verbs_status.status, "ack-keel-version": write_project.ack_keel_version, "handoff": write_project.handoff,
    "share-progress": write_project.share_progress, "join": write_project.join_project,
    "conclude-project": write_project.conclude_project,
    "add-repo": write_project.add_repo, "repos": verbs_projects.repos,
    "add-goal": write_plan.add_goal, "set-goal-status": write_plan.set_goal_status, "revise-goal": write_plan.revise_goal,
    "goal-coverage": verbs_plan.goal_coverage,
    "add-epic": write_plan.add_epic, "revise-epic": write_plan.revise_epic, "add-workstream": write_plan.add_workstream,
    "revise-workstream": write_plan.revise_workstream, "tree": verbs_plan.tree, "order": write_plan.order_verb,
    "close": write_plan.close, "abandon": write_plan.abandon,
    "add-phase": write_phase.add_phase, "revise-phase": write_phase.revise_phase, "hand-over": write_phase.hand_over,
    "set-stage": write_phase.set_stage, "set-waiting": write_phase.set_waiting, "clear-waiting": write_phase.clear_waiting,
    "new-iteration": write_phase.new_iteration, "lift-cap": write_phase.lift_cap,
    "note-friction": write_phase.note_friction, "open-question": write_phase.open_question,
    "record-verdict": write_gate.record_verdict, "dispatch-open": write_gate.dispatch_open,
    "dispatch-close": write_gate.dispatch_close,
    "signal": write_signal.signal, "judge-signal": write_signal.judge_signal, "signals": verbs_signals.signals,
    "signals-target": verbs_signals.signals_target, "signals-name": verbs_signals.signals_name,
    "signals-push": verbs_signals.signals_push, "signals-relink": verbs_signals.signals_relink,
    "adopt-signal": send_signal.adopt_signal, "resolve-signal": send_signal.resolve_signal,
    "send": write_item.send, "answer-item": write_item.answer_item, "items": verbs_signals.items,
}


def run(options):
    if blank(options.Command):
        helptext.show()
        return
    verb = next((known for known in VERBS if eq(known, options.Command)), options.Command)
    # Checked before any verb runs, so that no verb can refuse it after a write.
    if verb != "signals-target" and not blank(options.Repo) and not outbound.is_repo(trim(options.Repo)):
        fail(90, "-Repo '%s' is not owner/name (for example octo-org/keel-reports). Nothing was written and nothing was "
                 "sent." % options.Repo)
    if verb not in VERBS:
        fail(90, "Unknown command '%s'. Run with no arguments for the verb list." % options.Command)
    VERBS[verb](options)


def main(argv):
    code = 0
    try:
        try:
            options = read(argv)
            paths.assert_home()
            run(options)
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
