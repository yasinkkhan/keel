"""The order between workstreams, and the walk that names what is next.

A workstream may carry an order, and so may a phase, which is then walked at its own place and not
inside its workstream. An item's position is its rank among the unfinished items placed. Order is a
preference and a need is a dependency: a held item is passed over wherever it stands.
"""
import re
import types
from decimal import Decimal

from . import needs, stamps
from .netdecimal import add, over, times
from .out import fail, say
from .plan_items import (find_node, find_phase, finished, goals, has_run_order, id_key, is_ws, nodes, order_value,
                         phase_kind, phases, run_key, run_order, stage, ws_finished)
from .proc import git
from .psjson import read_json
from .psrules import PSError, Table, eq, exists, join, lower, net, prop, s, sort_by


def open_replans(state):
    """Each workstream's open re-plans, the earliest first."""
    out = Table()
    for phase in phases(state):
        if not finished(phase) and eq(phase_kind(phase), "replan"):
            out.setdefault(s(prop(phase, "ws", "")), []).append(phase)
    return Table((ws, sort_by(some, lambda p: stamps.ticks(prop(p, "created")), id_key)) for ws, some in out.items())


def replan_holds(state):
    """While a workstream has an open re-plan, every other unfinished phase of it, by id the re-plan.

    Nothing is written to a held phase: it is not named until the re-plan is delivered.
    """
    held = open_replans(state)
    return Table((s(p["id"]), s(held[s(prop(p, "ws", ""))][0]["id"])) for p in phases(state)
                 if s(prop(p, "ws", "")) in held and not finished(p) and not eq(phase_kind(p), "replan"))


def later_replans(state):
    """Each open re-plan that is not its workstream's earliest, by id the earliest."""
    return Table((s(p["id"]), s(some[0]["id"])) for some in open_replans(state).values() for p in some[1:])


def is_ordered(state):
    """Ordered once anything carries an order, finished or not."""
    return (any(is_ws(n) and order_value(n) is not None for n in nodes(state))
            or any(order_value(p) is not None for p in phases(state)))


def sequence(state):
    """The placed unfinished items in order, the unfinished workstreams not placed, each position."""
    items, unplaced = [], []
    for node in nodes(state):
        if not is_ws(node) or ws_finished(node):
            continue
        order = order_value(node)
        if order is None:
            unplaced.append(s(node["id"]))
        else:
            items.append(types.SimpleNamespace(kind="ws", id=s(node["id"]), obj=node, order=order, pos=0))
    for phase in phases(state):
        order = None if finished(phase) else order_value(phase)
        if order is not None:
            items.append(types.SimpleNamespace(kind="phase", id=s(phase["id"]), obj=phase, order=order, pos=0))
    items = sort_by(items, lambda i: i.order, lambda i: i.id)
    for place, item in enumerate(items, 1):
        item.pos = place
    return types.SimpleNamespace(items=items, unplaced=unplaced, pos=Table((i.id, i.pos) for i in items))


def descendants(state, epic_id):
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


def between(low, high, count):
    """Evenly spaced places between two, either of which may be the end of the order (None)."""
    if low is None and high is None:
        return [Decimal(i) for i in range(1, count + 1)]
    if low is None:
        low = add(high, count + 1, -1)
    elif high is None:
        high = add(low, count + 1)
    out, gap = [low], add(high, low, -1)
    for i in range(1, count + 1):
        value = add(low, over(times(gap, i), count + 1))
        if value <= out[-1] or value >= high:
            fail(90, "There is no number left between these two places in the order: they have been split too many times. "
                     "Number the whole order again with: order -Set <ids in order>. Nothing was written.")
        out.append(value)
    return out[1:]


def _named(kind, item_id, obj):
    return types.SimpleNamespace(kind=kind, id=item_id, obj=obj)


def _planner(idx, zero):
    """Who planned a workstream: its planning phase, or the phase that finished it after hand-overs."""
    end = zero
    for _ in range(26):
        if not eq(stage(end), "handed-over"):
            break
        following = idx.phase.get(s(prop(end, "handedOverTo", "")))
        if following is None:
            break
        end = following
    return s(prop(end, "owner", ""))


def walk(state, items, held, ws_held, clash, owner=None, replan_held=(), replan_later=()):
    """Walk the sequence for the next item: for everybody, or for one owner.

    A placed phase is named if it can run. A workstream gives 'plan' when it has no phases, 'close'
    when all are finished, else its open re-plan, its planning phase W<n>.0, then the rest by run
    order. For one owner only their phases count; a 'close' belongs to whoever planned the
    workstream, and one that nobody planned is kept apart, as nobody's.
    """
    out = types.SimpleNamespace(next=None, derived=[], held=False, waiting=False, skipped=False)
    idx = needs.index(state)
    mine = owner is not None

    def name(kind, item_id, obj):
        if out.next is None:
            out.next = _named(kind, item_id, obj)

    for item in items:
        if item.id in clash:
            out.skipped = True
        elif item.kind == "phase":
            phase, phase_id = item.obj, s(item.obj["id"])
            if mine and s(prop(phase, "owner", "")) != owner:
                continue
            if eq(stage(phase), "waiting"):
                out.waiting = True
            elif (phase_id in held or s(prop(phase, "ws", "")) in ws_held or phase_id in replan_held
                  or phase_id in replan_later):
                out.held = True
            else:
                name("phase", phase_id, phase)
        elif item.id in ws_held:
            out.held = True
        else:
            _walk_workstream(idx, item, held, owner, replan_held, replan_later, out, name)
    return out


def _walk_workstream(idx, item, held, owner, replan_held, replan_later, out, name):
    members = [idx.phase[i] for i in idx.ws.get(item.id, ())]
    zero_id = item.id + ".0"
    open_now = [p for p in members if not finished(p)]
    if not open_now:
        kind = "close" if members else "plan"
        zero = [p for p in members if s(p["id"]) == zero_id and eq(phase_kind(p), "plan")]
        if owner is None:
            name(kind, item.id, item.obj)
        elif kind == "close" and zero:
            if _planner(idx, zero[0]) == owner:
                name(kind, item.id, item.obj)
        else:
            out.derived.append(_named(kind, item.id, item.obj))
        return

    def rank(phase):
        if eq(phase_kind(phase), "replan"):
            return 0
        return 1 if s(phase["id"]) == zero_id and eq(phase_kind(phase), "plan") else 2

    can = [p for p in open_now if order_value(p) is None and has_run_order(p) and s(p["id"]) not in replan_later
           and (owner is None or s(prop(p, "owner", "")) == owner)]
    for phase in sort_by(can, rank, run_order, id_key):
        if eq(stage(phase), "waiting"):
            out.waiting = True
        elif s(phase["id"]) in held or s(phase["id"]) in replan_held:
            out.held = True
        else:
            name("phase", s(phase["id"]), phase)
            break


def derived_text(item, short=False):
    """A 'plan' or 'close' item as 'next:' and 'unowned:' print it."""
    title = s(prop(item.obj, "title", ""))
    if short:
        return "%s %s (%s)" % (item.kind, item.id, title)
    return "%s %s  (%s - %s)" % (item.kind, item.id, title,
                                 "no phases yet" if item.kind == "plan" else "every phase finished")


def next_text(walked):
    """One person's next, in a few words, for the 'others:' line."""
    if walked.next is not None:
        return walked.next.id if walked.next.kind == "phase" else "%s %s" % (walked.next.kind, walked.next.id)
    if walked.held:
        return "waiting or waits on other work"
    return "waiting" if walked.waiting else "nothing placed in the order"


def orphans(state):
    """Pending phases the order never reaches: not placed, under a closed or missing workstream."""
    out = []
    for phase in phases(state):
        if finished(phase) or order_value(phase) is not None:
            continue
        node = find_node(state, s(prop(phase, "ws", "")))
        if node is None or ws_finished(node):
            out.append(s(phase["id"]))
    return out


def say_unreached(seq, state):
    """The warnings about work the walk cannot reach. Returns whether there is any."""
    if seq.unplaced:
        say("  WARNING: %d open workstream(s) have no place in the order: %s. Place each with: order -Id <id> -After <id>"
            % (len(seq.unplaced), ", ".join(seq.unplaced)), act=True, kind="order-ws-unplaced")
    lost = orphans(state)
    if lost:
        say("  WARNING: %d pending phase(s) sit under a closed workstream, so the order never reaches them: %s. Place "
            "each with: order -Id <id> -After <id>" % (len(lost), ", ".join(lost)), act=True,
            kind="order-phase-orphaned")
    return bool(seq.unplaced or lost)


def item_text(state, item, held, ws_held):
    """What the walk would name for one item alone, for the 'order' listing."""
    replan_held = replan_holds(state)
    walked = walk(state, [item], held, ws_held, (), None, replan_held, later_replans(state))
    if walked.next is not None:
        return next_text(walked)
    if item.kind == "ws" and item.id in ws_held:
        return "waits on " + ", ".join(needs.held_need_ids(ws_held[item.id]))
    if item.kind == "phase":
        some = [item.obj]
    else:
        some = sort_by([p for p in phases(state) if eq(p["ws"], item.id) and not finished(p)
                        and order_value(p) is None], run_key, id_key)
    for phase in some:
        phase_id, ws = s(phase["id"]), s(prop(phase, "ws", ""))
        if phase_id in held:
            return "%s waits on %s" % (phase_id, ", ".join(needs.held_need_ids(held[phase_id])))
        if ws in ws_held:
            return "%s waits on %s" % (phase_id, ", ".join(needs.held_need_ids(ws_held[ws])))
        if eq(stage(phase), "waiting"):
            return phase_id + " waiting"
        if phase_id in replan_held:
            return "%s held by re-plan %s" % (phase_id, replan_held[phase_id])
    return "nothing runnable"


# ------------------------------------------------ what an older keel dropped --

_KEY_LINE = re.compile(net(r'^([-+])\s*"(order|needs|kind|revisions)"\s*:\s*"?([A-Za-z]*)'))
_FOLDERS = ("progress/nodes", "progress/phases", "progress/goals")


def _table_order(keys):
    """The order PowerShell lists these keys of a hash table in, measured for every order of adding them."""
    if len(keys) == 3:
        return sorted(keys, key=("needs", "order", "kind").index)
    return sorted(keys, key=lambda key: key == "order")


def _dropped_keys(root):
    """[file, key, the value it had] for each key a commit or the working copy removed.

    Read from two local git calls: the uncommitted diff and the last 100 commits.
    """
    drops = Table()
    calls = (["diff", "HEAD", "-U0", "--no-renames", "--no-color", "--", *_FOLDERS],
             ["log", "-n", "100", "-p", "-U0", "--no-renames", "--no-color", "--format=%x01%H", "--", *_FOLDERS])
    for call in calls:
        answer = git(root, *call, split=True)
        if answer.not_found or answer.code != 0:
            continue
        path, deleted, removed, added = None, False, {}, set()
        for text in answer.output + ["\x01END"]:
            is_file_line = lower(text).startswith("diff --git ")
            if (is_file_line or text.startswith("\x01")) and path is not None:
                if not deleted:
                    for key in _table_order(removed):
                        if key not in added:
                            drops[path + "|" + key] = (path, key, removed[key])
                path = None
            if is_file_line:
                found = re.match(net(r"^diff --git a/(\S+) b/"), text)
                path = found.group(1) if found else None
                deleted, removed, added = False, {}, set()
                continue
            if path is None:
                continue
            if lower(text).startswith("deleted file mode"):
                deleted = True
            elif not text.startswith(("---", "+++")):
                found = _KEY_LINE.match(text)
                if found and found.group(1) == "-":
                    removed[found.group(2)] = found.group(3)
                elif found:
                    added.add(found.group(2))
    return drops.values()


def _dropped_item(state, path, key):
    """(the unfinished item whose file lost the key, its kind), else (None, '')."""
    node = re.match(net(r"^progress/nodes/(W\d+)\.json$"), path)
    phase = re.match(net(r"^progress/phases/(W\d+\.\d+[a-z]?)/phase\.json$"), path)
    goal = re.match(net(r"^progress/goals/(G\d+)\.json$"), path)
    if node and key != "revisions":
        item = find_node(state, node.group(1))
        return (None, "") if item is None or ws_finished(item) else (item, "ws")
    if phase and key in ("order", "kind"):
        item = find_phase(state, phase.group(1))
        return (None, "") if item is None or finished(item) else (item, "phase")
    if goal and key == "revisions":
        for item in goals(state):
            if eq(s(item["id"]), goal.group(1)):
                return item, "goal"
    return None, ""


def drop_lines(project, state):
    """A shared project only: what a keel older than a field dropped when it rewrote a file.

    That keel writes only the fields it knows, so a key that vanishes from a file still there is its
    write. Reported for unfinished items alone, since the remedy refuses a finished one.
    """
    out = []
    older = "%s held %s at an earlier commit and no longer does - a keel older than this one rewrote it. "
    for path, key, was in _dropped_keys(project.root):
        item, kind = _dropped_item(state, path, key)
        where = join(project.root, path)
        if item is None or not exists(where):
            continue
        try:
            held = read_json(where)
        except PSError:
            held = None
        if held is None or held.has(key):
            continue
        item_id = s(item["id"])
        if kind == "goal":
            out.append(older % (path, "revisions") + "The earlier wordings are in: git log -p -- " + path)
        elif key == "kind":
            verb = "revise-workstream -Id " if kind == "ws" else "revise-phase -Phase "
            out.append(older % (path, "kind '%s'" % was) + "Restore it with: %s%s -Kind %s" % (verb, item_id, was))
        elif key == "order":
            out.append(older % (path, "order") + "Place it again with: order -Id %s -After <id>" % item_id)
        else:
            out.append(older % (path, "needs")
                       + "Declare them again with: revise-workstream -Id %s -Needs <ids>" % item_id)
    for phase in phases(state):
        before = s(prop(phase, "continues", ""))
        if finished(phase) or order_value(phase) is not None or not before:
            continue
        previous = find_phase(state, before)
        if previous is not None and order_value(previous) is not None:
            out.append("%s continues %s, which held a place in the order, but holds none itself - a keel older than this "
                       "one handed it over. Place it again with: order -Id %s -After <id>"
                       % (s(phase["id"]), before, s(phase["id"])))
    return out


def say_ws_needs(ws_held, state):
    """What each held workstream waits on, in state order: one line per need not met."""
    for node in nodes(state):
        node_id = s(node["id"])
        for row in ws_held.get(node_id, ()):
            need_id = s(prop(row.need, "id", ""))
            if row.state.kind == "waiting":
                say("  %s waits on %s" % (node_id, row.state.text))
                if row.state.revised:
                    say("  WARNING: %s needs %s, which was revised after the need was declared (%s). Check the need still "
                        "holds, then re-declare it with revise-workstream -Needs."
                        % (node_id, need_id, stamps.local(prop(row.need, "at", "?"))), act=True, kind="ws-need-revised")
            elif row.state.kind == "never":
                rest = ",".join(i for i in needs.need_ids(node) if not eq(i, need_id)) or "none"
                say("  WARNING: %s needs %s, which was abandoned, so the need can never be met. Re-declare %s's needs "
                    "without it: revise-workstream -Id %s -Needs %s." % (node_id, row.state.text, node_id, node_id, rest),
                    act=True, kind="ws-need-abandoned")
            else:
                say("  %s waits on %s, which names no phase or workstream on this copy." % (node_id, row.state.text),
                    act=True, kind="ws-need-missing")
