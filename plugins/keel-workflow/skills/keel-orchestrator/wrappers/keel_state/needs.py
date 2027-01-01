"""What waits on what. A phase or a workstream may need other work delivered before it is named next.

A need is { id, at }: a phase, which stands for the hand-over chain it continues into, or a whole
workstream. A need is declared by someone and never inferred. A finished phase's needs hold nothing
back, so they form no cycle.
"""
import re
import types

from . import nethash, stamps
from .out import fail
from .paths import is_shared
from .plan_items import (find_node, finished, id_key, is_ws, is_ws_id, nodes, phase_kind, phases, run_key, stage,
                         ws_finished)
from .psrules import Obj, Table, cmatch, eq, lst, match, prop, s, sort_by, trim


def index(state):
    """Every phase by id, and each workstream's phase ids."""
    out = types.SimpleNamespace(phase=Table(), ws=Table())
    for phase in phases(state):
        out.phase[s(phase["id"])] = phase
        out.ws.setdefault(s(prop(phase, "ws", "")), []).append(s(phase["id"]))
    return out


def need_ids(item):
    return [i for i in (s(prop(need, "id", "")) for need in lst(prop(item, "needs"))) if i]


def chain(idx, phase_id):
    """(the phase and each phase its hand-over chain continues into, the id of a missing link)."""
    links, seen, current = [], Table(), phase_id
    while current and current not in seen:
        seen[current] = True
        phase = idx.phase.get(current)
        if phase is None:
            return links, current
        links.append(phase)
        if not eq(stage(phase), "handed-over"):
            break
        current = s(prop(phase, "handedOverTo", ""))
        if not current:
            return links, "?"
    return links, None


def _targets(idx, need_id, new_id="", new_ws=""):
    """The phases a need stands for. new_id is a phase about to be added to new_ws."""
    if is_ws_id(need_id):
        out = list(idx.ws.get(need_id, ()))
        return out + [new_id] if new_id and eq(new_ws, need_id) and new_id not in out else out
    return [s(phase["id"]) for phase in chain(idx, need_id)[0]]


def _planning_window(node_id, members):
    """When a workstream's planning phase was registering its phases: (its ids, from, to, still open).

    Those phases are the plan a need waited for, and not a revision of it.
    """
    ids, start, end, still_open = Table(), 0, 0, False
    for phase in members:
        if not eq(phase_kind(phase), "plan") or not re.search("^" + re.escape(node_id) + r"\.0[a-z]?$", s(phase["id"])):
            continue
        ids[s(phase["id"])] = True
        made = stamps.ticks(prop(phase, "created"))
        if made > 0 and (start == 0 or made < start):
            start = made
        if not finished(phase):
            still_open = True
        elif eq(stage(phase), "delivered"):
            recorded = stamps.ticks(prop(prop(prop(phase, "gates"), "record"), "at"))
            end = max(end, recorded)
    return ids, start, end, still_open


def _owned(slug, phase):
    from .shared import person_text

    if slug and is_shared(slug) and prop(phase, "owner", ""):
        return ", owned by " + person_text(slug, s(phase["owner"]))
    return ""


def _ws_need(idx, state, slug, need_id, at, out):
    node = find_node(state, need_id)
    if node is None:
        out.kind = "missing"
        return out
    status = s(prop(node, "status", ""))
    if eq(status, "DELIVERED"):
        out.kind = "met"
        return out
    if eq(status, "ABANDONED"):
        out.kind, out.text = "never", "workstream " + need_id
        return out
    members = [idx.phase[i] for i in idx.ws.get(need_id, ())]
    plan_ids, start, end, still_open = _planning_window(need_id, members)
    open_now = []
    for phase in sort_by(members, run_key, id_key):
        # A phase added since the need is a revision of it, except a hand-over's successor, which
        # continues work the workstream had, and what its planning phase registered.
        made = stamps.ticks(prop(phase, "created"))
        planned = s(phase["id"]) in plan_ids or (start > 0 and made >= start
                                                 and (still_open or (end > 0 and made <= end)))
        if at > 0 and not prop(phase, "continues") and not planned and made > at:
            out.revised = True
        if finished(phase):
            continue
        open_now.append("%s %s%s" % (s(phase["id"]), s(prop(phase, "stage", "?")), _owned(slug, phase)))
    if at > 0 and stamps.ticks(prop(node, "revisedAt")) > at:
        out.revised = True
    listed = "open: " + "; ".join(open_now) if open_now else "no open phases; met once the workstream is closed"
    out.text = "%s (workstream %s; %s)" % (need_id, status, listed)
    return out


def need_state(idx, state, slug, need):
    """Where one need stands: met, never, missing or waiting, with its text and whether it moved."""
    need_id = s(prop(need, "id", ""))
    at = stamps.ticks(prop(need, "at"))
    out = types.SimpleNamespace(kind="waiting", text=need_id, revised=False)
    if is_ws_id(need_id):
        return _ws_need(idx, state, slug, need_id, at, out)
    links, missing = chain(idx, need_id)
    if missing or not links:
        out.kind = "missing"
        if links:
            out.text = "%s, handed over to %s" % (need_id, missing)
        return out
    text = ", handed over to ".join(s(phase["id"]) for phase in links)
    last = links[-1]
    last_stage = stage(last)
    if eq(last_stage, "delivered"):
        out.kind = "met"
        return out
    if eq(last_stage, "abandoned"):
        out.kind, out.text = "never", text
        return out
    for phase in links:
        if at > 0 and stamps.ticks(prop(phase, "revisedAt")) > at:
            out.revised = True
    out.text = "%s (%s%s)" % (text, last_stage, _owned(slug, last))
    return out


def _unmet(state, slug, items):
    out, idx = Table(), None
    for item in items:
        wanted = lst(prop(item, "needs"))
        if not wanted:
            continue
        idx = idx or index(state)
        rows = []
        for need in wanted:
            at = need_state(idx, state, slug, need)
            if at.kind != "met":
                rows.append(types.SimpleNamespace(need=need, state=at))
        if rows:
            out[s(item["id"])] = rows
    return out


def held_phases(state, slug, some):
    """Each phase given that has a need not met, by id: what it waits on."""
    return _unmet(state, slug, some)


def held_workstreams(state, slug):
    return _unmet(state, slug, [n for n in nodes(state) if is_ws(n) and not ws_finished(n)])


def held_need_ids(rows):
    return [s(prop(row.need, "id", "")) for row in rows]


def _path_back(start, edges):
    """The shortest way from an item back to itself, each step on it, None when there is none."""
    before, queue = Table([(start, "")]), [start]
    while queue:
        current = queue.pop(0)
        for target in edges(current):
            if eq(target, start):
                path = [start]
                while not eq(current, start):
                    path.insert(0, current)
                    current = before[current]
                return [start] + path
            if target not in before:
                before[target] = current
                queue.append(target)
    return None


def _reach(start, edges):
    seen, queue = Table(), [start]
    while queue:
        for target in edges(queue.pop(0)):
            if target not in seen:
                seen[target] = True
                queue.append(target)
    return seen


def phase_cycles(state):
    """The groups of unfinished phases whose needs form a cycle, each sorted. Only a merge makes one."""
    idx = index(state)
    starts = [p for p in phases(state) if need_ids(p) and not finished(p)]

    def edges(phase_id):
        phase = idx.phase.get(phase_id)
        if phase is None or finished(phase):
            return []
        return [t for need in need_ids(phase) for t in _targets(idx, need)]

    reach = Table((s(p["id"]), _reach(s(p["id"]), edges)) for p in starts)
    groups = Table()
    for one in nethash.in_order(reach):
        if one in reach[one]:
            members = sort_by([k for k in nethash.listed(reach.keys()) if k in reach[one] and one in reach[k]])
            groups["|".join(members)] = members
    return list(groups.values())


def any_ws_needs(state):
    return any(is_ws(node) and need_ids(node) for node in nodes(state))


def _ws_edges(idx, state, vertex, asked=None, new=("", "")):
    """What a vertex waits on: 'P:<phase>' its needs and its workstream's, 'W:<workstream>' its
    unfinished phases, since it closes after them, and its needs.

    asked holds needs about to be written, by vertex; new is a phase about to be added and its workstream.
    """
    asked = asked or Table()
    kind, item_id = vertex[0], vertex[2:]
    out, wanted = [], []
    if kind == "P":
        phase = idx.phase.get(item_id)
        if phase is not None and finished(phase):
            return []
        ws = s(prop(phase, "ws", "")) if phase is not None else new[1] if eq(item_id, new[0]) else ""
        wanted += asked[vertex] if vertex in asked else need_ids(phase)
        if "W:" + ws in asked:
            wanted += asked["W:" + ws]
        elif ws:
            node = find_node(state, ws)
            if node is not None and not ws_finished(node):
                wanted += need_ids(node)
    else:
        node = find_node(state, item_id)
        if node is not None and ws_finished(node):
            return []
        out += ["P:" + i for i in idx.ws.get(item_id, ()) if not finished(idx.phase[i])]
        if new[0] and eq(new[1], item_id):
            out.append("P:" + new[0])
        wanted += asked[vertex] if vertex in asked else need_ids(node)
    for need in wanted:
        if is_ws_id(need):
            out.append("W:" + need)
        else:
            out += ["P:" + s(phase["id"]) for phase in chain(idx, need)[0]]
    return out


def ws_cycles(state):
    """The groups of unfinished items in a cycle that may run through a workstream's needs."""
    idx = index(state)
    vertices = ["W:" + s(n["id"]) for n in nodes(state) if is_ws(n) and not ws_finished(n)]
    vertices += ["P:" + s(p["id"]) for p in phases(state) if not finished(p)]
    reach = Table((v, _reach(v, lambda x: _ws_edges(idx, state, x))) for v in vertices)
    groups = Table()
    for one in vertices:
        if one in reach[one]:
            members = [v for v in vertices if v in reach[one] and one in reach[v]]
            groups["|".join(members)] = members
    return list(groups.values())


# ------------------------------------------------------------ needs as they are given --

def _read_ids(state, slug, raw, refuse_own):
    """The ids of a -Needs value, each one that exists on this copy. refuse_own refuses one of the item's own."""
    ids = list(dict.fromkeys(part for part in (trim(p) for p in raw.split(",")) if not eq(part, "")))
    if not ids:
        fail(90, "-Needs names no id. Give phase or workstream ids, comma-separated, or none for no needs. Nothing was "
                 "written.")
    pull = " If someone else added it, pull first." if is_shared(slug) else ""
    idx = index(state)
    for one in ids:
        if not cmatch(r"^W\d+$", one) and not cmatch(r"^W\d+\.\d+[a-z]?$", one):
            fail(90, "-Needs '%s' is not a phase or workstream id. Expected W<n>.<p> for a phase (e.g. W4.2 or W4.5b) or W<n> "
                     "for a whole workstream (e.g. W4). Nothing was written." % one)
        refuse_own(one)
        if is_ws_id(one):
            if not is_ws(find_node(state, one)):
                fail(94, "-Needs '%s' names no workstream on this copy.%s Nothing was written." % (one, pull))
        elif one not in idx.phase:
            fail(94, "-Needs '%s' names no phase on this copy.%s Nothing was written." % (one, pull))
    return idx, ids


def _refuse_cycle(path, what):
    if path:
        fail(90, "-Needs would close a cycle of needs: %s. %s in it could ever be named as next. Nothing was written."
             % (" -> ".join(path), what))


def _stored_needs(ids):
    at = stamps.now()
    return [Obj([("id", one), ("at", at)]) for one in ids]


def read_phase_needs(state, slug, phase_id, ws, raw, is_new):
    """The needs -Needs gives a phase, as they are stored. Refuses its own workstream, and a cycle."""
    if eq(trim(raw), "none"):
        return []

    def refuse_own(one):
        if one == phase_id:
            fail(90, "Phase '%s' cannot need itself. Nothing was written." % phase_id)
        if one == ws:
            fail(90, "Phase '%s' cannot need its own workstream %s: it is part of it, so the need could never be met. Order "
                     "the phases of one workstream by run order. Nothing was written." % (phase_id, ws))

    idx, ids = _read_ids(state, slug, raw, refuse_own)
    new = (phase_id, ws) if is_new else ("", "")

    def edges(one):
        if eq(one, phase_id):
            wanted = ids
        else:
            phase = idx.phase.get(one)
            wanted = [] if phase is None or finished(phase) else need_ids(phase)
        return [target for need in wanted for target in _targets(idx, need, new[0], ws)]

    _refuse_cycle(_path_back(phase_id, edges), "No phase")
    if any_ws_needs(state):
        start = "P:" + phase_id
        path = _path_back(start, lambda vertex: _ws_edges(idx, state, vertex, Table([(start, ids)]), new))
        _refuse_cycle([one[2:] for one in path or ()], "No phase")
    return _stored_needs(ids)


def read_ws_needs(state, slug, ws, raw):
    """The needs -Needs gives a workstream, as they are stored."""
    if eq(trim(raw), "none"):
        return []

    def refuse_own(one):
        if one == ws:
            fail(90, "Workstream '%s' cannot need itself. Nothing was written." % ws)
        if match(r"^W\d+\.", one) and one.split(".")[0] == ws:
            fail(90, "Workstream '%s' cannot need its own phase %s: the phase is part of it, so the need could never be met. "
                     "Order the phases of one workstream by run order. Nothing was written." % (ws, one))

    idx, ids = _read_ids(state, slug, raw, refuse_own)
    asked = Table([("W:" + ws, ids)])
    for start in ["W:" + ws] + ["P:" + i for i in idx.ws.get(ws, ()) if not finished(idx.phase[i])]:
        path = _path_back(start, lambda vertex: _ws_edges(idx, state, vertex, asked))
        _refuse_cycle([one[2:] for one in path or ()], "Nothing")
    return _stored_needs(ids)
