"""'tree', 'goal-coverage' and the listing form of 'order': the plan as it is stored."""
from . import needs, order, paths, stamps
from .merge import problems
from .out import line, say
from .plan_items import (finished, goals, is_ws, line_extras, nodes, phase_kind, phases, run_order, stage, ws_claims,
                         ws_finished, ws_kind)
from .psrules import Table, eq, has, lst, pad, prop, s, sort_by, ucut, ulen
from .state import read_state


def _descendants(state, epic_id):
    """The unfinished workstreams under an epic, nested epics included."""
    out, queue, seen = [], [epic_id], Table()
    while queue:
        current = queue.pop(0)
        if current in seen:
            continue
        seen[current] = True
        for node in nodes(state):
            if not eq(s(prop(node, "parent", "")), current):
                continue
            if eq(s(prop(node, "role", "")), "epic"):
                queue.append(s(node["id"]))
            elif is_ws(node) and not ws_finished(node):
                out.append(node)
    return out


def tree(options):
    project = paths.project_or_fail(options.Path)
    state = read_state(project.slug)
    say("%s - %s" % (s(state["project"]), s(state["title"])))
    if paths.is_shared(project.slug):
        for text in problems(project.slug, state).lines:
            say("  WARNING: after a merge, " + text)
    for goal in goals(state):
        mark = "  [UNADDRESSED]" if eq(prop(goal, "status", "OPEN"), "UNADDRESSED") else ""
        revisions = [r for r in lst(prop(goal, "revisions")) if r is not None]
        if revisions:
            mark += "  (reworded %s)" % stamps.local_date(prop(revisions[-1], "at", ""))
        line("  %s  %s%s" % (s(goal["id"]), s(goal["text"]), mark))
    line()
    _show(state, project.slug, order.sequence(state).pos, "", 0)


def _needs_text(item):
    ids = needs.need_ids(item)
    return "  needs: " + ", ".join(ids) if ids else ""


def _show(state, slug, places, parent_id, depth):
    indent = "  " + "   " * depth
    for node in [n for n in nodes(state) if eq(prop(n, "parent", ""), parent_id)]:
        role, node_id, closed = s(node["role"]), s(node["id"]), s(prop(node, "status", ""))
        is_workstream = eq(role, "workstream")
        claims = ",".join(s(g) for g in lst(prop(node, "goals")))
        tail = "  -> " + claims if lst(prop(node, "goals")) else ""
        if is_workstream:
            if closed:
                # closedAt stays as history on a workstream closed and abandoned later.
                when = prop(node, "abandonedAt" if eq(closed, "ABANDONED") else "closedAt", "")
                tail += "  [%s%s]" % (closed, " " + stamps.local_date(when) if when else "")
            if node_id in places:
                tail += "  #%d" % places[node_id]
            tail += _needs_text(node)
            if ws_kind(node) == "planning":
                role = "workstream, planning"
        line("%s%s [%s] %s%s" % (indent, node_id, role, s(node["title"]), tail))
        if is_workstream and eq(closed, "ABANDONED"):
            line("%s     abandoned: %s" % (indent, s(prop(node, "abandonedReason", ""))))
        if eq(role, "epic"):
            held = [places[s(n["id"])] for n in _descendants(state, node_id) if s(n["id"]) in places]
            line("%s     groups: %s%s" % (indent, s(prop(node, "groups", "")),
                                          "   order: from #%d" % min(held) if held else ""))
            _show(state, slug, places, node_id, depth + 1)
        else:
            _show_phases(state, slug, places, node_id, indent)


def _show_phases(state, slug, places, ws, indent):
    for phase in sort_by([p for p in phases(state) if eq(p["ws"], ws)], run_order):
        phase_id = s(phase["id"])
        after, owner = line_extras(phase, slug)
        kind = phase_kind(phase)
        line("%s   %s [phase] %s  actor:%s  %s%s%s%s%s%s"
             % (indent, phase_id, s(phase["scope"]), s(prop(phase, "actor", "?")), stage(phase, "?"), after,
                "" if eq(kind, "deliver") else "  kind:" + kind, _needs_text(phase), owner,
                "  #%d" % places[phase_id] if phase_id in places else ""))
        for entry in lst(prop(phase, "corrections")):
            line("%s      correction %s: %s" % (indent, stamps.local_date(prop(entry, "at", "")),
                                                s(prop(entry, "text", ""))))


def goal_coverage(options):
    state = read_state(paths.project_or_fail(options.Path).slug)
    for goal in goals(state):
        claimants = [n for n in nodes(state) if ws_claims(n) and has(lst(prop(n, "goals")), goal["id"])]
        if claimants:
            text = "CLAIMED by %d: %s" % (len(claimants), ", ".join(s(n["id"]) for n in claimants))
        elif eq(prop(goal, "status", "OPEN"), "UNADDRESSED"):
            text = "UNADDRESSED (declared): " + s(prop(goal, "statusReason", ""))
        else:
            text = "UNCLAIMED - no workstream points at this and it is not marked UNADDRESSED (charter P22)"
        line("%s  %s" % (s(goal["id"]), text))


def show_order(options):
    project = paths.project_or_fail(options.Path)
    state = read_state(project.slug)
    name = s(state["project"])
    if not order.is_ordered(state):
        say("order of %s - nothing is placed, so status names next as it always has. Adopt an order with: order -Set <ids "
            "in order>" % name)
        return
    placed = order.sequence(state)
    held = needs.held_phases(state, project.slug, [p for p in phases(state) if not finished(p)])
    ws_held = needs.held_workstreams(state, project.slug)
    workstreams = sum(1 for item in placed.items if item.kind == "ws")
    say("order of %s - %d unfinished workstream(s), %d placed phase(s)"
        % (name, workstreams, len(placed.items) - workstreams))
    for item in placed.items:
        whole = item.kind == "ws"
        label = s(prop(item.obj, "title" if whole else "scope", ""))
        if ulen(label) > 40:
            label = ucut(label, 37) + "..."
        under = s(prop(item.obj, "parent" if whole else "ws", "")) or "root"
        line("  %s %s %s %s next item: %s" % (pad("#%d" % item.pos, -4), pad(item.id, -6), pad(label, -41),
                                              pad("(%s)" % under, -7), order.item_text(state, item, held, ws_held)))
    order.say_unreached(placed, state)
