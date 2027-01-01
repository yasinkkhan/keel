"""What a merge can leave behind in a project that shares its progress.

Git merges two files without asking keel, so two writes that are each valid alone can make a whole
that breaks a rule one writer would have been refused. Each broken rule is one line, and the items
in a clash are kept, because 'status' never names one of them as next.
"""
import types

from . import needs, nethash, shared
from .order import open_replans, sequence
from .plan_items import (find_node, finished, format_order, goals, has_run_order, id_key, is_ws, is_ws_id, nodes, phases,
                         run_order, stage, ws_finished, ws_of_phase)
from .psrules import Table, eq, lst, names_of, prop, s, sort_by

_PULL = "Pull again, or have whoever wrote it commit and push that file."


def _all_but_last(ids):
    # One id is named three times: the old tool's range 0..-1 is the first entry and the last.
    return "%s and %s" % (", ".join(ids[:-1] if len(ids) > 1 else ids * 2), ids[-1])


def _run_order_clashes(state, out):
    # Every stage counts, as it does where the rule refuses one writer; a handed-over phase does
    # not, since the phase that continues it takes its place.
    groups = Table()
    for phase in phases(state):
        if not has_run_order(phase) or eq(stage(phase), "handed-over"):
            continue
        groups.setdefault("%s|%s" % (s(phase["ws"]), s(run_order(phase))), []).append(phase)
    for key in nethash.in_order(groups):
        same = sort_by(groups[key], id_key)
        if len(same) < 2:
            continue
        ids = [s(p["id"]) for p in same]
        ws, order = s(same[0]["ws"]), run_order(same[0])
        out.lines.append("%s share run order %s in %s, so %s named as next. Move one with revise-phase -RunOrder, agreed "
                         "with whoever owns the other."
                         % (" and ".join(ids), s(order), ws, "neither is" if len(ids) == 2 else "none of them is"))
        for one in ids:
            out.clash[one] = types.SimpleNamespace(order=order, ws=ws, others=[i for i in ids if not eq(i, one)])


def _open_under_closed(state, by_id, out):
    for phase in phases(state):
        node = by_id.get(s(phase["ws"]))
        if not finished(phase) and node is not None and ws_finished(node):
            out.lines.append("phase %s is %s under %s, which is %s. Abandon the phase, or plan its work in an open "
                             "workstream." % (s(phase["id"]), stage(phase), s(phase["ws"]), s(prop(node, "status", ""))))


def _missing_need(kind, item, by_id, phase_ids, out):
    for need in needs.need_ids(item):
        if is_ws_id(need):
            if need not in by_id:
                out.lines.append("%s %s needs %s, which has no file under progress/nodes/. %s"
                                 % (kind, s(item["id"]), need, _PULL))
        elif need not in phase_ids:
            out.lines.append("%s %s needs %s, which has no file under progress/phases/ or progress/closed/. %s"
                             % (kind, s(item["id"]), need, _PULL))


def _missing_files(state, slug, by_id, phase_ids, out):
    goal_ids = names_of(s(g["id"]) for g in goals(state))
    person_ids = names_of(s(prop(p, "id", "")) for p in shared.people(slug))
    for phase in phases(state):
        _missing_need("phase", phase, by_id, phase_ids, out)
        phase_id = s(phase["id"])
        if s(phase["ws"]) not in by_id:
            out.lines.append("phase %s names workstream %s, which has no file under progress/nodes/. %s"
                             % (phase_id, s(phase["ws"]), _PULL))
        owner = s(prop(phase, "owner", ""))
        if owner and owner not in person_ids:
            out.lines.append("phase %s names owner %s, which has no file under progress/people/. %s"
                             % (phase_id, owner, _PULL))
        before = s(prop(phase, "continues", ""))
        if before and before not in phase_ids:
            out.lines.append("phase %s continues %s, which has no file under progress/phases/ or progress/closed/. %s"
                             % (phase_id, before, _PULL))
    for node in nodes(state):
        above = s(prop(node, "parent", ""))
        if above and not eq(above, "root") and above not in by_id:
            out.lines.append("%s %s names parent %s, which has no file under progress/nodes/. %s"
                             % (s(node["role"]), s(node["id"]), above, _PULL))
        if is_ws(node):
            for goal in lst(prop(node, "goals")):
                if s(goal) not in goal_ids:
                    out.lines.append("workstream %s names goal %s, which has no file under progress/goals/. %s"
                                     % (s(node["id"]), s(goal), _PULL))


def _phase_cycles(state, out):
    cycles = needs.phase_cycles(state)
    for ids in cycles:
        if len(ids) == 2:
            text = "phases %s need each other in a cycle, so neither" % " and ".join(ids)
        else:
            text = "phases %s need each other in a cycle, so none of them" % _all_but_last(ids)
        out.lines.append("%s can be named as next. Re-declare one's needs with revise-phase -Phase %s -Needs <ids, or "
                         "none>." % (text, ids[0]))
    return cycles


def _order_clashes(state, out):
    # Grouped by the number and never by its text: 6 and 6.0 are one place.
    groups = []
    for item in sequence(state).items:
        if groups and groups[-1][0] == item.order:
            groups[-1][1].append(item.id)
        else:
            groups.append((item.order, [item.id]))
    for order, same in groups:
        if len(same) < 2:
            continue
        for one in same:
            out.order_clash[one] = True
        shown = format_order(order)
        if len(same) == 2:
            out.lines.append("%s and %s share order %s, so neither is named as next. Move one with order -Id %s -After "
                             "%s." % (same[0], same[1], shown, same[1], same[0]))
        else:
            out.lines.append("%s share order %s, so none of them is named as next. Move all but %s with order -Id <id> "
                             "-After <id>." % (_all_but_last(same), shown, same[0]))


def _two_replans(state, out):
    held = open_replans(state)
    for ws in nethash.in_order(held):
        ids = [s(p["id"]) for p in held[ws]]
        if len(ids) == 2:
            out.lines.append("%s and %s are both open re-plans of %s, so %s, the later, is not named as next. Abandon one, "
                             "or deliver %s first." % (ids[0], ids[1], ws, ids[1], ids[0]))
        elif len(ids) > 2:
            out.lines.append("%s are all open re-plans of %s, so only %s, the earliest, is named as next. Abandon the "
                             "others, or deliver %s first." % (_all_but_last(ids), ws, ids[0], ids[0]))


def _ws_cycles(state, by_id, phase_groups, out):
    if not needs.any_ws_needs(state):
        return
    named_already = names_of("|".join(ids) for ids in phase_groups)
    for group in needs.ws_cycles(state):
        ids = [v[2:] for v in group]
        workstreams = [v[2:] for v in group if v.startswith("W:")]
        if not workstreams and "|".join(sort_by(ids)) in named_already:
            continue
        named = [w for w in workstreams if needs.need_ids(find_node(state, w))]
        if not named:
            named = [w for w in (ws_of_phase(i) for i in ids) if w in by_id and needs.need_ids(by_id[w])][:1]
        if len(ids) == 2:
            text = "%s need each other in a cycle, so neither" % " and ".join(ids)
        else:
            text = "%s need each other in a cycle, so none of them" % _all_but_last(ids)
        out.lines.append("%s can be named as next. Re-declare one workstream's needs with revise-workstream -Id %s -Needs "
                         "<ids, or none>." % (text, named[0] if named else ids[0]))


def _gate_authors(state, slug, out):
    # The owner cannot change once work has started, so only a merge gives a gate another author.
    written = shared.context(slug).gate_by
    for phase in phases(state):
        owner = s(prop(phase, "owner", ""))
        phase_id = s(phase["id"])
        if not owner or phase_id not in written:
            continue
        by_author = Table()
        for by, name in written[phase_id]:
            if by and by != owner:
                by_author.setdefault(by, []).append(name)
        for by, entries in by_author.items():
            one = len(entries) == 1
            out.lines.append(
                "phase %s's %s %s %s by %s, but its owner is %s: the owner was changed while the phase was planned, as "
                "someone else started it. Agree who finishes it; if not its owner, hand it over: hand-over -Phase %s -To "
                "<person id>." % (phase_id, "gate entry" if one else "gate entries", ", ".join(entries),
                                  "is" if one else "are", shared.person_text(slug, by),
                                  shared.person_text(slug, owner), phase_id))


def _machines_twice(slug, out):
    names = Table()
    for person in shared.people(slug):
        for machine in shared.machines(person):
            names.setdefault(s(machine), []).append(person)
    for machine in nethash.in_order(names):
        if len(names[machine]) < 2:
            continue
        who = " and ".join("%s (%s)" % (s(prop(p, "id", "?")), s(prop(p, "name", "?"))) for p in names[machine])
        out.lines.append("machine %s is listed by two person files, %s, so writes from it are refused until one drops it: "
                         "join -As <person id> -Clear." % (machine, who))


def problems(slug, state):
    """The lines, the phases in a run-order clash, and the items in an order clash."""
    out = types.SimpleNamespace(lines=[], clash=Table(), order_clash=Table())
    by_id = Table((s(n["id"]), n) for n in nodes(state))
    phase_ids = names_of(s(p["id"]) for p in phases(state))
    _run_order_clashes(state, out)
    _open_under_closed(state, by_id, out)
    _missing_files(state, slug, by_id, phase_ids, out)
    phase_groups = _phase_cycles(state, out)
    _order_clashes(state, out)
    _two_replans(state, out)
    for node in nodes(state):
        if is_ws(node):
            _missing_need("workstream", node, by_id, phase_ids, out)
    _ws_cycles(state, by_id, phase_groups, out)
    _gate_authors(state, slug, out)
    _machines_twice(slug, out)
    return out
