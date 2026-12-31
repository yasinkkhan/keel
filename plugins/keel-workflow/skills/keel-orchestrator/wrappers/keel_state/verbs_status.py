"""'status': where a project stands and what is next. It is how every session resumes.

Lines marked act are what 'status -Actionable' prints and the session-start hook forwards, so
which lines a session is nudged with is decided here, where each is printed.
"""
import types

from . import needs, order, paths, remote, shared, stamps, stores
from .binding import say_open_dispatches, say_status
from .handoffs import say_handoff
from .merge import problems
from .out import fail, line, plan_ids, report, say
from .outbound import destination
from .plan_items import (goals, has_run_order, id_key, kind_tag, nodes, order_value, phase_line, phases, finished, run_key,
                         run_order, stage, ws_claims)
from .psjson import dumps
from .psrules import (Obj, Table, WHITE, blank, eq, exists, has, join, lst, match, names_of, pad, prop, s, sort_by,
                      sort_unique)
from .state import NOTHING, assert_phase_id, phase_or_fail, read_state

_NOTHING = " Nothing was written and the remote was not read."


def _by_run(some):
    return sort_by(some, run_key, id_key)


def _ids(some):
    return ", ".join(s(p["id"]) for p in some)


def status(options):
    project = paths.project_or_fail(options.Path)
    state = read_state(project.slug)
    config = paths.read_config(project.config)
    asked = None
    if options.Phase:
        assert_phase_id(options.Phase)
        asked = phase_or_fail(state, options.Phase)
    if options.Report and options.Json:
        fail(90, "status -Report cannot be combined with -Json: -Json prints the stored state alone, and -Report already "
                 "carries it under 'state'." + _NOTHING)
    if options.Report and options.Actionable:
        fail(90, "status -Report cannot be combined with -Actionable: -Report already carries the actionable lines, as "
                 "entries." + _NOTHING)
    if options.Remote and not options.Report:
        fail(90, "-Remote applies only to status -Report: plain status always reads the remote." + _NOTHING)
    if options.Json:
        if state is not NOTHING:
            line(dumps(state, 14))
        return
    view = types.SimpleNamespace(
        project=project, state=state, config=config, phases=phases(state), nodes=nodes(state), goals=goals(state),
        shared=paths.is_shared(project.slug), ordered=order.is_ordered(state), merge=None, me=None, me_id="",
        concluded=eq(s(prop(state, "status", "active")), "concluded"), stored="", next=None, others=[], unowned=[],
        tied=[], seq=None, walk=None, clash_first="", quiet=options.Actionable or options.Report)
    if options.Report:
        view.stored = dumps(state, 14)
        report.on, report.remote = True, options.Remote
    report.act_only = options.Actionable

    _say_head(view)
    if view.shared:
        _say_shared(view)
    if not options.Brief:
        say("  goals: %d   nodes: %d   phases: %d" % (len(view.goals), len(view.nodes), len(view.phases)))
    _say_unclaimed(view)
    if not view.phases and not view.ordered:
        say("  No phases declared yet.")
        say_handoff(project, state)
        remote.say_unpushed(project, config)
        _say_items(project.slug)
        if options.Report:
            _print_report(view, [])
        return

    view.held_by_replan = order.replan_holds(state)
    view.later_replans = order.later_replans(state)
    if view.phases and not view.quiet:
        _print_table(view)
    _choose_next(view)
    _say_next(view)
    _name_next(view)
    if view.mine and not view.concluded:
        _say_others(view)
    _say_waits(view)
    say_handoff(project, state)
    _say_attention(view)
    remote.say_unpushed(project, config)
    _say_signals(project.slug, options)
    _say_items(project.slug)
    if asked is not None:
        _say_ledgers(asked, view.quiet)
    if options.Report:
        _print_report(view, _reasons(view))


# ------------------------------------------------------------------ the opening --

def _say_head(view):
    state, project = view.state, view.project
    say("%s - %s" % (s(state["project"]), s(state["title"])))
    if view.concluded:
        date = stamps.local_date(prop(state, "statusSetAt")) or "?"
        why = s(prop(state, "statusReason", ""))
        say("  CONCLUDED %s: %s" % (date, "(no reason recorded)" if blank(why) else why), act=True, kind="concluded")
        say("           Nothing is named next, and no overdue phase or due review is reported, while it is concluded. "
            "Reopen it with: conclude-project -Reopen -Detail '<why>'", act=True, kind="concluded", more=True)
    say("  root: " + project.root)
    if project.worktree is not None:
        say(paths.worktree_line(project), act=True, kind="worktree")
    running, planned = paths.keel_version(), prop(state, "plannedUnder", "unknown")
    if not eq(running, planned):
        say("  WARNING: planned under keel %s, running keel %s. Contracts may have moved (charter P24)."
            % (s(planned), running), act=True, kind="keel-version-drift")
        say("           Check the CHANGELOG between them, then: ack-keel-version -Detail '<what you checked>'", act=True,
            kind="keel-version-drift", more=True)


def _say_shared(view):
    """What this copy may lack, then what a merge broke: every line below is worked out from it."""
    slug = view.project.slug
    remote.say_copy(view.project, view.config)
    view.merge = problems(slug, view.state)
    for text in view.merge.lines:
        say("  WARNING: after a merge, " + text, act=True, kind="merge-problem")
    for text in order.drop_lines(view.project, view.state):
        say("  WARNING: " + text, act=True, kind="order-key-dropped")
    for text in remote.patch_rule_lines(view.project):
        say("  WARNING: " + text, act=True, kind="patch-rule-missing")
    for text in remote.computer_name_lines(slug):
        say(text, act=True, kind="person-computer-name")
    view.me = shared.me(slug)
    view.me_id = s(prop(view.me, "id", ""))


def _say_unclaimed(view):
    claimed = [goal for node in view.nodes if ws_claims(node) for goal in lst(prop(node, "goals"))]
    unclaimed = [g for g in view.goals
                 if not has(claimed, g["id"]) and not eq(prop(g, "status", "OPEN"), "UNADDRESSED")]
    if unclaimed:
        say("  WARNING: %d goal(s) with no workstream and not marked UNADDRESSED: %s" % (len(unclaimed), _ids(unclaimed)),
            act=True, kind="goals-unclaimed")


def _print_table(view):
    line()
    line("  %s %s %s %s" % (pad("PHASE", -9), pad("ORDER", -9), pad("ACTOR", -9), pad("STAGE", -15)))
    for phase in _by_run(view.phases):
        line(phase_line(phase, view.project.slug, view.held_by_replan))
    line()


# ------------------------------------------------------------------------ next --

def _choose_next(view):
    """What can run, by declared order only. In a shared project that is this person's own work."""
    state, slug = view.state, view.project.slug
    view.pending = [p for p in view.phases if not finished(p)]
    no_order = [p for p in view.pending if not has_run_order(p)]
    if no_order:
        say("  WARNING: %d pending phase(s) have no declared run order: %s" % (len(no_order), _ids(no_order)), act=True,
            kind="phases-no-run-order")
        say("           Run order is declared data. This script will not guess it.", act=True, kind="phases-no-run-order",
            more=True)
    view.mine = view.shared and view.me is not None
    pool = view.pending
    if view.mine:
        pool = [p for p in pool if s(prop(p, "owner", "")) == view.me_id]
    elif view.shared:
        say("  note: next: is over everyone's phases - this machine is not registered in this project (join), or is listed "
            "twice.")
    view.held = needs.held_phases(state, slug, view.pending)
    view.ws_held = needs.held_workstreams(state, slug)
    view.held_all = names_of(view.held.keys() + [s(p["id"]) for p in view.pending if s(prop(p, "ws", "")) in view.ws_held]
                             + view.held_by_replan.keys() + view.later_replans.keys())
    view.in_order = sort_by([p for p in pool if has_run_order(p)], run_order)
    view.runnable = [p for p in view.in_order if not eq(stage(p), "waiting") and s(p["id"]) not in view.held_all]
    if view.shared and view.runnable:
        first = view.runnable[0]
        tied = [p for p in view.runnable if eq(run_order(p), run_order(first))]
        if len(tied) == 1 and s(first["id"]) in view.merge.clash and not view.ordered:
            view.clash_first = s(first["id"])
    if view.ordered:
        view.seq = order.sequence(state)
        view.unreached = order.say_unreached(view.seq, state)
        view.walk = _walk(view, view.me_id if view.mine else None)
        named = view.walk.next
        view.runnable = [named.obj] if named is not None and named.kind == "phase" else []


def _walk(view, owner):
    clash = view.merge.order_clash if view.merge is not None else ()
    return order.walk(view.state, view.seq.items, view.held, view.ws_held, clash, owner, view.held_by_replan,
                      view.later_replans)


def _say_next(view):
    if view.concluded:
        return
    walked, you = view.walk, " you own" if view.mine else ""
    waits = "is waiting or waits on other work (see the waits on lines below)."
    if view.ordered and walked.next is None:
        if walked.held:
            say("  next: nothing runnable - every pending phase%s %s" % (you, waits))
        elif walked.waiting:
            say("  next: nothing runnable - every pending phase%s is waiting." % you)
        elif walked.skipped or view.unreached:
            say("  next: none named - the open work left has no place in the order (see the warnings above).")
        else:
            say("  next: nothing pending%s." % (" that you own" if view.mine else ""))
    elif view.ordered and walked.next.kind != "phase":
        say("  next: " + order.derived_text(walked.next))
    elif view.clash_first:
        clash = view.merge.clash[view.clash_first]
        say("  next: none named - %s shares run order %s in %s with %s after a merge (see the warning above)."
            % (view.clash_first, s(clash.order), clash.ws, ", ".join(clash.others)), act=True, kind="next-merge-clash")
    elif view.runnable:
        _say_runnable(view)
    elif any(s(p["id"]) in view.held_all for p in view.in_order):
        say("  next: nothing runnable - every pending phase%s %s" % (you, waits))
    elif view.in_order:
        say("  next: nothing runnable - every pending phase%s is waiting." % you)
    else:
        say("  next: nothing pending%s." % (" that you own" if view.mine else ""))


def _lowest(view):
    low = run_order(view.runnable[0])
    return sort_by([p for p in view.runnable if eq(run_order(p), low)], id_key)


def _say_runnable(view):
    # Run order is unique within a workstream only, so two can hold a phase at the same one. No
    # winner is picked: the project's own order between workstreams decides.
    tied = _lowest(view)
    if len(tied) > 1:
        workstreams = sort_unique([prop(p, "ws", "") for p in tied])
        for text, more in ([("  WARNING: next is ambiguous - %d phases share the lowest run order %s, across %d "
                             "workstream(s)." % (len(tied), s(run_order(tied[0])), len(workstreams)), False),
                            ("           Run order is unique per workstream, so this state cannot say which workstream "
                             "runs first.", True),
                            ("           Read this project's declared cross-workstream order and run that. Candidates:",
                             True)]
                           + [("             %s  (%s)" % (s(p["id"]), s(prop(p, "scope", ""))), True) for p in tied]):
            say(text, act=True, kind="next-ambiguous", more=more)
        return
    phase = view.runnable[0]
    phase_id = s(phase["id"])
    say("  next: %s%s  (%s)" % (phase_id, kind_tag(phase), s(phase["scope"])))
    brief = s(prop(phase, "promptPath", ""))
    if brief and exists(join(view.project.root, brief)):
        say("        brief: " + brief)
    elif brief:
        say("        brief: %s  (MISSING - no file at this path)" % brief, act=True, kind="brief-missing")
    asked, friction = len(lst(prop(phase, "questions"))), len(lst(prop(phase, "friction")))
    if asked:
        say("        questions: %d recorded - re-surfaced at the human gate. Read them: status -Phase %s"
            % (asked, phase_id))
    if friction:
        say("        friction: %d recorded - routed at close-out. Read them: status -Phase %s" % (friction, phase_id))


def _name_next(view):
    """What _say_next named, as data for -Report."""
    if view.concluded:
        return
    if view.ordered:
        if view.walk.next is not None:
            view.next = {"kind": view.walk.next.kind, "id": view.walk.next.id}
    elif not view.clash_first and view.runnable:
        view.tied = [s(p["id"]) for p in _lowest(view)]
        if len(view.tied) == 1:
            view.next = {"kind": "phase", "id": view.tied[0]}


def _their_next(view, theirs):
    """One person's next where nothing is placed, by the rule 'next:' uses."""
    in_order = sort_by([p for p in theirs if has_run_order(p)], run_order)
    runnable = [p for p in in_order if not eq(stage(p), "waiting") and s(p["id"]) not in view.held_all]
    if not runnable:
        if any(s(p["id"]) in view.held_all for p in in_order):
            return "waiting or waits on other work"
        return "waiting" if in_order else "no declared run order"
    tied = sort_by([p for p in runnable if eq(run_order(p), run_order(runnable[0]))], id_key)
    if len(tied) > 1:
        return "ambiguous, " + " or ".join(s(p["id"]) for p in tied)
    if s(runnable[0]["id"]) in view.merge.clash:
        return "none named (run-order clash in %s)" % s(runnable[0]["ws"])
    return s(runnable[0]["id"])


def _say_others(view):
    texts = []
    for person in sort_by(shared.people(view.project.slug), lambda p: s(prop(p, "name", "")), id_key):
        person_id = s(prop(person, "id", ""))
        if person_id == view.me_id:
            continue
        theirs = [p for p in view.pending if s(prop(p, "owner", "")) == person_id]
        # In the order, a person with no pending phase may still own a close-out.
        walked = _walk(view, person_id) if view.ordered else None
        if not theirs and (walked is None or walked.next is None):
            continue
        text = order.next_text(walked) if view.ordered else _their_next(view, theirs)
        name = s(prop(person, "name", "?"))
        texts.append("%s (%s): %s" % (name, person_id, text))
        view.others.append({"person": person_id, "name": name, "text": text, "ids": plan_ids(text)})
    if texts:
        say("  others: " + "; ".join(texts))
    if view.ordered and view.walk.derived:
        for item in view.walk.derived:
            view.unowned.append({"kind": item.kind, "id": item.id, "text": order.derived_text(item, short=True)})
        say("  unowned: " + "; ".join(item["text"] for item in view.unowned))


# ----------------------------------------------------------------------- waits --

def _say_waits(view):
    held_now = [p for p in view.phases if s(p["id"]) in view.held_by_replan and not eq(stage(p), "planned")]
    for phase in _by_run(held_now):
        by = view.held_by_replan[s(phase["id"])]
        say("  %s is held at %s by re-plan %s; it resumes there once %s is delivered."
            % (s(phase["id"]), stage(phase, "?"), by, by))
    for phase in _by_run([p for p in view.pending if s(p["id"]) in view.held]):
        phase_id = s(phase["id"])
        for row in view.held[phase_id]:
            _say_need(phase, phase_id, row)
    if view.ws_held:
        order.say_ws_needs(view.ws_held, view.state)


def _say_need(phase, phase_id, row):
    need_id = s(prop(row.need, "id", ""))
    if row.state.kind == "waiting":
        say("  %s waits on %s" % (phase_id, row.state.text))
        if row.state.revised:
            say("  WARNING: %s needs %s, which was revised after the need was declared (%s). Check the need still holds, "
                "then re-declare it with revise-phase -Needs."
                % (phase_id, need_id, stamps.local(prop(row.need, "at", "?"))), act=True, kind="phase-need-revised")
    elif row.state.kind == "never":
        rest = ",".join(i for i in needs.need_ids(phase) if not eq(i, need_id)) or "none"
        say("  WARNING: %s needs %s, which was abandoned, so the need can never be met. Re-declare %s's needs without it: "
            "revise-phase -Phase %s -Needs %s." % (phase_id, row.state.text, phase_id, phase_id, rest), act=True,
            kind="phase-need-abandoned")
    else:
        say("  %s waits on %s, which names no phase or workstream on this copy." % (phase_id, row.state.text), act=True,
            kind="phase-need-missing")


# ------------------------------------------------------------------- attention --

def _say_attention(view):
    escalated = [p for p in view.phases if eq(stage(p), "escalated")]
    if escalated:
        say("  STOP: %d phase(s) escalated after hitting the iteration cap: %s" % (len(escalated), _ids(escalated)),
            act=True, kind="escalated")
        say("        Surface this to the human before doing anything else. Do not quietly retry.", act=True,
            kind="escalated", more=True)
    for phase in view.pending:
        say_status(view.project, phase, view.state)
    say_open_dispatches(view.project)

    today = stamps.exact_date(stamps.today())
    overdue = [p for p in view.pending if prop(p, "due", "") and stamps.parse_date(p["due"]) < today]
    if overdue and not view.concluded:
        say("  OVERDUE: " + ", ".join("%s (due %s)" % (s(p["id"]), s(p["due"])) for p in overdue), act=True,
            kind="overdue")
    chase = [p for p in view.phases
             if eq(stage(p), "waiting") and prop(p, "reviewOn", "") and stamps.parse_date(p["reviewOn"]) <= today]
    if chase and not view.concluded:
        say("  CHASE: " + "; ".join("%s waiting on %s since review date %s" % (s(p["id"]), s(prop(p, "waitingOn", "?")),
                                                                              s(p["reviewOn"])) for p in chase),
            act=True, kind="chase")
    waived = 0
    for phase in view.phases:
        gates = prop(phase, "gates")
        waived += sum(1 for _, gate in (gates.items() if isinstance(gates, Obj) else ())
                      if eq(prop(gate, "verdict", ""), "N/A"))
    if waived:
        say("  N/A census: %d gate(s) waived across this project." % waived)


def _say_signals(slug, options):
    waiting = [x for x in stores.signals(slug) if stores.is_open(x)]
    if not waiting:
        return
    lead = "  %d open signal(s) filed from this project and not yet triaged in keel; " % len(waiting)
    unpushed = sum(1 for x in waiting if prop(x, "issue") is None)
    if not unpushed:
        lead += "all pushed as GitHub issues."
    else:
        lead += "%d NOT yet pushed - those exist only on this machine." % unpushed
        # A pointer at a push that would refuse for want of a destination is a dead end.
        if destination(options) is not None:
            lead += " Run: keel-state.ps1 signals-push"
        else:
            lead += (" No report destination is chosen, so they stay here; to send them, choose one: keel-state.ps1 "
                     "signals-target -Repo owner/name")
    say(lead, act=True, kind="signals-open")


def _say_items(slug):
    waiting = [i for i in stores.items() if eq(s(prop(i, "state", "")), "SENT")]
    received = [i for i in waiting if eq(s(prop(i, "to", "")), slug)]
    sent = [i for i in waiting if eq(s(prop(i, "from", "")), slug)]
    if received:
        say("  %d item(s) received and not yet answered:" % len(received), act=True, kind="items-received")
        for item in received:
            say("    %s from %s: %s" % (s(item["id"]), s(prop(item, "from", "?")), s(prop(item, "title", ""))), act=True,
                kind="items-received", more=True)
        say("    Read: keel-state.ps1 items -Id <id>", act=True, kind="items-received", more=True)
    if sent:
        say("  %d item(s) sent and not yet answered:" % len(sent))
        for item in sent:
            say("    %s to %s: %s" % (s(item["id"]), s(prop(item, "to", "?")), s(prop(item, "title", ""))))


def _say_ledgers(phase, quiet):
    """One phase's questions, friction and corrections in full, word for word."""
    phase_id = s(phase["id"])

    def head(entries, text):
        if entries and not quiet:
            line()
        if entries:
            say("  " + text % (phase_id, len(entries)))
        return enumerate(entries, 1)

    def when(entry):
        return stamps.local(prop(entry, "at", "?"))

    for number, entry in head(lst(prop(phase, "questions")),
                              "questions on %s - %d recorded, re-surfaced at the human gate:"):
        say("    %d. [%s] %s" % (number, when(entry), s(prop(entry, "question", "?"))))
        answer = s(prop(entry, "answer", ""))
        if answer:
            say("       -> answered by %s: %s" % (s(prop(entry, "resolvedBy", "agent")), answer))
        else:
            say("       -> OPEN, no answer recorded.")
    for number, entry in head(lst(prop(phase, "friction")), "friction on %s - %d recorded, routed at close-out:"):
        say("    %d. [%s] %s" % (number, when(entry), s(prop(entry, "kind", "?"))))
        say("       -> " + (s(prop(entry, "detail", "")) or "no detail recorded."))
    for number, entry in head(lst(prop(phase, "corrections")), "corrections on %s - %d recorded:"):
        say("    %d. [%s] %s" % (number, when(entry), s(prop(entry, "text", "?"))))


# ---------------------------------------------------------------------- report --

def _reasons(view):
    """Each unfinished phase, and every reason it is not next, from the tables that chose next."""
    unreached = order.orphans(view.state) if view.ordered else []
    out = []
    for phase in _by_run(view.pending):
        phase_id = s(phase["id"])
        is_next = view.next is not None and view.next["kind"] == "phase" and view.next["id"] == phase_id
        rows = [] if is_next else _why_not(view, phase, phase_id, unreached)
        out.append({"id": phase_id, "ws": s(prop(phase, "ws", "")), "stage": stage(phase),
                    "owner": s(prop(phase, "owner", "")), "next": is_next,
                    "reasons": [{"kind": kind, "ids": ids} for kind, ids in rows],
                    "folder": paths.phase_dir(view.project.slug, phase_id)})
    return out


def _why_not(view, phase, phase_id, unreached):
    ws = s(prop(phase, "ws", ""))
    placed = view.ordered and order_value(phase) is not None
    rows = []
    if view.concluded:
        rows.append(("concluded", []))
    if view.mine and s(prop(phase, "owner", "")) != view.me_id:
        rows.append(("another-person", []))
    if not has_run_order(phase) and not placed:
        rows.append(("no-run-order", []))
    if eq(stage(phase), "waiting"):
        rows.append(("waiting", []))
    if phase_id in view.held:
        rows.append(("phase-need", needs.held_need_ids(view.held[phase_id])))
    if ws in view.ws_held:
        rows.append(("workstream-need", [ws] + needs.held_need_ids(view.ws_held[ws])))
    by = view.held_by_replan.get(phase_id) or view.later_replans.get(phase_id)
    if by:
        rows.append(("replan-hold", [by]))
    if view.merge is not None:
        if phase_id in view.merge.clash:
            rows.append(("merge-clash", list(view.merge.clash[phase_id].others)))
        elif view.ordered and phase_id in view.merge.order_clash:
            rows.append(("merge-clash", [phase_id]))
        elif view.ordered and ws in view.merge.order_clash:
            rows.append(("merge-clash", [ws]))
    if view.ordered and not placed and (ws in view.seq.unplaced or phase_id in unreached):
        rows.append(("unplaced", [ws]))
    if not view.ordered and len(view.tied) > 1 and phase_id in view.tied:
        rows.append(("tie", [i for i in view.tied if i != phase_id]))
    if not rows:
        if view.next is not None:
            rows.append(("lower-first", [view.next["id"]]))
        elif view.clash_first:
            rows.append(("lower-first", [view.clash_first]))
        elif len(view.tied) > 1:
            rows.append(("lower-first", list(view.tied)))
        else:
            rows.append(("unexplained", []))
    return rows


def _print_report(view, unfinished):
    """One JSON document: the actionable lines as entries, what is next and why, the stored state."""
    slug = view.project.slug
    entries = [{"kind": e["kind"], "ids": plan_ids("\n".join(e["lines"])), "lines": e["lines"]} for e in report.entries]
    every = report.lines + [text for e in report.entries for text in e["lines"]]
    me, people = None, []
    if view.shared:
        if view.me is not None:
            me = {"id": view.me_id, "name": s(prop(view.me, "name", ""))}
        people = [{"id": s(prop(p, "id", "")), "name": s(prop(p, "name", ""))} for p in shared.people_by_id(slug)]
    folders = Table()  # of ids that differ in case alone, the last one's name stands in the first one's place
    for phase in view.phases:
        phase_id = s(phase["id"])
        folders[phase_id] = (phase_id, paths.phase_dir(slug, phase_id))
    text = dumps({
        "report": 1, "project": s(prop(view.state, "project", "")), "root": view.project.root, "shared": view.shared,
        "changePath": paths.progress_dir(slug) if view.shared else paths.state_path(slug),
        "remote": {"asked": report.remote, "read": report.remote_read},
        "actionable": entries, "next": view.next,
        "nextLine": next((t for t in every if match(r"^  next: ", t)), None),
        "others": view.others, "unowned": view.unowned, "me": me, "people": people, "unfinished": unfinished,
        "folders": dict(folders.values())}, 8)
    line(text[:text.rindex("}")].rstrip(WHITE) + ",\r\n    \"state\":  " + view.stored + "\r\n}")
