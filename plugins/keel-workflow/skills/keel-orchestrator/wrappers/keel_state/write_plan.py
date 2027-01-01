"""The verbs that change the plan: goals, epics, workstreams and the order between them."""
from decimal import Decimal

from . import needs, order, paths, rules, shared_write, stamps, verbs_plan
from .files import ensure_dir
from .out import fail, say
from .plan_items import (add_row, find_node, find_phase, finished, goals, id_key, is_ws, nodes, order_value, phase_kind, phases,
                         stage, ws_finished)
from .psrules import (Obj, Table, blank, ceq, cmatch, eq, has, lower_local, lst, names_of, prop, s, sort_by, trim,
                      upper_local)
from .state import phase_or_fail, read_state, write_state


# ----------------------------------------------------------------------- goals --

def _goal_or_fail(state, goal):
    for held in goals(state):
        if eq(held["id"], goal):
            return held
    return fail(98, "Goal '%s' does not exist in this project. Add it with add-goal first." % goal)


def add_goal(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.goal_id(options.Id)
    rules.require(options, "Text")
    state = read_state(project.slug, for_write=True)
    if has([goal["id"] for goal in goals(state)], options.Id):
        fail(90, "Goal '%s' already exists." % options.Id)
    add_row(state, "goals", Obj([("id", options.Id), ("text", options.Text), ("status", "OPEN"), ("created", stamps.now())]))
    write_state(project.slug, state)
    say("Added goal %s." % options.Id)


def set_goal_status(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.goal_id(options.Id)
    rules.require(options, "Status")
    wanted = upper_local(options.Status)
    rules.one_of(wanted, ("OPEN", "UNADDRESSED"), "Status")
    state = read_state(project.slug, for_write=True)
    goal = _goal_or_fail(state, options.Id)
    unaddressed = wanted == "UNADDRESSED"
    if unaddressed:
        if blank(options.Detail):
            fail(95, "-Detail is required to mark a goal UNADDRESSED. Say WHY no workstream claims it - 'the workstream that "
                     "would decompose it (W1.3) has not run' is an answer; silence is what P22 exists to break.")
        claimed = rules.claimants(state, options.Id)
        if claimed:
            fail(98, "Goal '%s' is already claimed by %s. A claimed goal is not unaddressed (charter P22)."
                 % (options.Id, rules.ids_of(claimed)))
    goal["status"] = wanted
    goal["statusReason"] = options.Detail if unaddressed else None
    goal["statusSetAt"] = stamps.now()
    write_state(project.slug, state)
    if unaddressed:
        say("Goal %s marked UNADDRESSED: %s" % (options.Id, options.Detail))
    else:
        say("Goal %s set back to OPEN. It now needs a workstream to claim it (charter P22)." % options.Id)


def revise_goal(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.goal_id(options.Id)
    rules.require(options, "Text")
    if blank(options.Detail):
        fail(95, "-Detail is required for 'revise-goal'. Say WHY the wording changed - the decision that reworded the goal - so "
                 "the wording it replaces keeps its reason.")
    state = read_state(project.slug, for_write=True)
    goal = _goal_or_fail(state, options.Id)
    before = s(prop(goal, "text", ""))
    if ceq(before, options.Text):
        fail(90, "-Text is already goal %s's wording, so there is nothing to revise. Nothing was written." % options.Id)
    kept = [one for one in lst(prop(goal, "revisions")) if one is not None]
    kept.append(Obj([("text", before), ("reason", options.Detail), ("at", stamps.now())]))
    goal["text"] = options.Text
    goal["revisions"] = kept
    write_state(project.slug, state)
    say("Goal %s reworded. The wording it replaces is kept on the goal with the reason (%d earlier wording(s); status -Json "
        "shows them)." % (options.Id, len(kept)))
    say("Change goal %s's row in the project's CHARTER.md to the same wording, if it does not already say it." % options.Id)


def _claim(state, ids):
    """Clear UNADDRESSED on each goal a workstream now claims, and return those."""
    cleared = []
    for one in ids:
        goal = next((g for g in goals(state) if eq(g["id"], one)), None)
        if goal is None or not eq(prop(goal, "status", "OPEN"), "UNADDRESSED"):
            continue
        goal["status"], goal["statusReason"], goal["statusSetAt"] = "OPEN", None, stamps.now()
        cleared.append(one)
    return cleared


def _say_cleared(cleared, ws):
    if cleared:
        say("  Cleared UNADDRESSED on %s - now claimed by %s (charter P22)." % (", ".join(cleared), ws))


# ----------------------------------------------------------------------- epics --

_RUNG = "It must say what this epic GROUPS, so each rung of the nesting justifies itself (charter P17)."


def add_epic(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.epic_id(options.Id)
    rules.require(options, "Title", "Groups")
    state = read_state(project.slug, for_write=True)
    if find_node(state, options.Id) is not None:
        fail(90, "Node '%s' already exists." % options.Id)
    if eq(trim(options.Groups), trim(options.Title)):
        fail(93, "-Groups restates the title. " + _RUNG)
    parent = rules.parent_fits(state, options.Parent, "epic")
    ids = rules.split_list(options.Goals)
    rules.goals_exist(state, ids)
    add_row(state, "nodes", Obj([("id", options.Id), ("role", "epic"), ("title", options.Title), ("parent", parent),
                                 ("groups", options.Groups), ("goals", ids), ("created", stamps.now())]))
    write_state(project.slug, state)
    say("Added epic %s under '%s'." % (options.Id, parent or "root"))


def revise_epic(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.epic_id(options.Id)
    state = read_state(project.slug, for_write=True)
    node = find_node(state, options.Id)
    if node is None:
        fail(94, "Epic '%s' does not exist." % options.Id)
    if not eq(node["role"], "epic"):
        fail(93, "'%s' is a %s, not an epic (charter P17)." % (options.Id, s(node["role"])))
    if not (options.Title or options.Groups or options.Goals):
        fail(90, "Supply at least one of -Title, -Groups or -Goals for 'revise-epic'. A revise that changes nothing has asked "
                 "for nothing.")
    if options.Title or options.Goals:
        rules.none_delivered_beneath(state, options.Id, "epic")
    title = options.Title or s(prop(node, "title", ""))
    groups = options.Groups or s(prop(node, "groups", ""))
    if eq(trim(title), trim(groups)):
        fail(93, "The resulting -Groups would restate the resulting -Title. " + _RUNG)
    if options.Goals:
        ids = rules.split_list(options.Goals)
        rules.goals_exist(state, ids)
        node["goals"] = ids
    if options.Title:
        node["title"] = options.Title
    if options.Groups:
        node["groups"] = options.Groups
    write_state(project.slug, state)
    say("Revised epic %s." % options.Id)


# ----------------------------------------------------------------- workstreams --

def _first_place(state, parent):
    """A new workstream's place: after the last of its epic's, else at the end."""
    items = order.sequence(state).items
    low = None
    if parent:
        mine = names_of(s(node["id"]) for node in order.descendants(state, parent))
        for item in items:
            if item.kind == "ws" and item.id in mine:
                low = item.order
    if low is None and items:
        low = items[-1].order
    high = next((item.order for item in items if low is not None and item.order > low), None)
    return order.between(low, high, 1)[0]


def new_phase(phase_id, ws, scope, actor, run_order, repos=(), due=None, prompt=None):
    return Obj([("id", phase_id), ("ws", ws), ("scope", scope), ("actor", actor), ("runOrder", run_order),
                ("repos", list(repos)), ("due", due), ("promptPath", prompt), ("stage", "planned"), ("waitingOn", None),
                ("reviewOn", None), ("iterations", 0), ("gates", Obj()), ("friction", []), ("questions", []),
                ("created", stamps.now())])


def make_phase_folder(slug, phase_id):
    ensure_dir(paths.phase_dir(slug, phase_id))


def add_workstream(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.ws_id(options.Id)
    rules.require(options, "Title")
    if options.Kind:
        rules.one_of(options.Kind, rules.WS_KINDS, "Kind")
    planning = eq(options.Kind, "planning")
    if planning and options.Express:
        fail(90, "-Express is for a delivery workstream: a planning workstream has no planning phase W<n>.0 to leave out. Nothing "
                 "was written.")
    state = read_state(project.slug, for_write=True)
    if find_node(state, options.Id) is not None:
        fail(90, "Node '%s' already exists." % options.Id)
    parent = rules.parent_fits(state, options.Parent, "workstream")
    ids = rules.split_list(options.Goals)
    if planning and ids:
        fail(98, "A planning workstream declares no goal (charter P22): it plans work, and the work it plans claims the goals. "
                 "Drop -Goals. Nothing was written.")
    if not planning and not ids:
        fail(98, "-Goals is required for a workstream: at least one goal id, e.g. -Goals G1,G2. Coverage is a query, not a "
                 "feeling (charter P22).")
    rules.goals_exist(state, ids)
    first = not any(is_ws(node) for node in nodes(state))
    cleared = _claim(state, ids)
    node = Obj([("id", options.Id), ("role", "workstream"), ("title", options.Title), ("parent", parent), ("goals", ids),
                ("status", "PLANNED"), ("created", stamps.now())])
    wanted = needs.read_ws_needs(state, project.slug, options.Id, options.Needs) if options.given("Needs") else []
    if wanted:
        node["needs"] = wanted
    if planning:
        node["kind"] = "planning"
    placed = first or order.is_ordered(state)
    if placed:
        node["order"] = _first_place(state, parent)
    add_row(state, "nodes", node)
    plan_id = ""
    if placed and not planning and not options.Express:
        plan_id = options.Id + ".0"
        phase = new_phase(plan_id, options.Id, "Plan %s - %s" % (options.Id, options.Title), "agent", 0)
        if paths.is_shared(project.slug):
            phase["owner"] = shared_write.writer(project.slug)
        phase["kind"] = "plan"
        add_row(state, "phases", phase)
    write_state(project.slug, state)
    if plan_id:
        make_phase_folder(project.slug, plan_id)
    note = ", order #%d" % order.sequence(state).pos[options.Id] if placed else ""
    if wanted:
        note += ", needs: " + rules.ids_of(wanted)
    if planning:
        say("Added planning workstream %s%s." % (options.Id, note))
    else:
        say("Added workstream %s -> %s%s." % (options.Id, ",".join(ids), note))
    if plan_id:
        say("  Added its planning phase %s (kind plan, run order 0); status names it until it is delivered." % plan_id)
    _say_cleared(cleared, options.Id)


def _ws_kind_fits(state, node, options):
    ws, kind = options.Id, options.Kind
    rules.one_of(kind, rules.WS_KINDS, "Kind")
    if eq(s(prop(node, "status", "")), "DELIVERED"):
        fail(90, "Workstream '%s' is closed, so its kind no longer matters. Nothing was written." % ws)
    claims = rules.split_list(options.Goals) if options.Goals else [s(g) for g in lst(prop(node, "goals"))]
    members = [p for p in phases(state) if eq(s(prop(p, "ws", "")), ws)]
    if eq(kind, "planning"):
        if claims:
            fail(98, "A planning workstream declares no goal (charter P22), and '%s' declares %s. Nothing was written."
                 % (ws, ",".join(claims)))
        delivers = [p for p in members if eq(phase_kind(p), "deliver") and not has(("abandoned", "handed-over"), stage(p))]
        if delivers:
            fail(93, "A planning workstream holds only planning phases (charter P17), and '%s' holds %s. Nothing was written."
                 % (ws, rules.ids_of(delivers)))
        return
    if not claims:
        fail(98, "A delivery workstream declares at least one goal (charter P22): give -Goals with -Kind delivery. Nothing was "
                 "written.")
    plans = [p for p in members if eq(phase_kind(p), "plan") and not finished(p) and not rules.is_zero(ws, s(p["id"]))]
    if plans:
        fail(93, "A delivery workstream's planning phase is %s.0, and '%s' holds planning phase(s) %s. Finish or abandon them, or "
                 "give each another kind with revise-phase -Kind, first. Nothing was written." % (ws, ws, rules.ids_of(plans)))


def say_needs(wanted):
    say("  needs: " + (rules.ids_of(wanted) or "none"))


def revise_workstream(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    rules.ws_id(options.Id)
    state = read_state(project.slug, for_write=True)
    node = find_node(state, options.Id)
    if node is None:
        fail(94, "Workstream '%s' does not exist." % options.Id)
    if not eq(node["role"], "workstream"):
        fail(93, "'%s' is a %s, not a workstream (charter P17)." % (options.Id, s(node["role"])))
    rules.not_abandoned(node)
    if not (options.Title or options.Goals or options.given("Needs") or options.Kind):
        fail(90, "Supply at least one of -Title, -Goals, -Needs or -Kind for 'revise-workstream'. A revise that changes nothing "
                 "has asked for nothing.")
    if options.Kind:
        _ws_kind_fits(state, node, options)
    if options.Title or options.Goals:
        rules.none_delivered_beneath(state, options.Id, "workstream")
    wanted = None
    if options.given("Needs"):
        if eq(s(prop(node, "status", "")), "DELIVERED"):
            fail(90, "Workstream '%s' is closed, so nothing of it is left to wait on other work. Nothing was written."
                 % options.Id)
        wanted = needs.read_ws_needs(state, project.slug, options.Id, options.Needs)
    before, cleared = rules.node_signature(node), []
    if options.Kind and (not eq(options.Kind, "delivery") or node.has("kind")):
        node["kind"] = options.Kind
    if options.Goals:
        ids = rules.split_list(options.Goals)
        if not ids:
            fail(98, "-Goals resolved to no goal at all. A workstream declares at least one; coverage is a query, not a feeling "
                     "(charter P22).")
        rules.goals_exist(state, ids)
        cleared = _claim(state, ids)
        node["goals"] = ids
    if options.Title:
        node["title"] = options.Title
    if wanted is not None:
        node["needs"] = wanted
    if not ceq(rules.node_signature(node), before):
        node["revisedAt"] = stamps.now()
    write_state(project.slug, state)
    say("Revised workstream %s." % options.Id)
    if wanted is not None:
        say_needs(wanted)
    _say_cleared(cleared, options.Id)


def freed_by(state, slug, change):
    """Make a change that finishes work, and return the lines on the prompts now due and why there are none."""
    try:
        before = rules.held_by_needs(state, slug)
    except rules.UNREADABLE as problem:
        change()
        return [], str(problem)
    change()
    try:
        return rules.freed_lines(before, state, slug), None
    except rules.UNREADABLE as problem:
        return [], str(problem)


def close(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Ws")
    rules.ws_id(options.Ws, "Ws")
    ws = options.Ws
    state = read_state(project.slug, for_write=True)
    node = _workstream(state, ws)
    rules.not_abandoned(node)
    still_open = [p for p in phases(state) if eq(p["ws"], ws) and not finished(p)]
    if still_open:
        fail(90, "%s still has %d phase(s) not finished (delivered, handed over or abandoned): %s."
             % (ws, len(still_open), rules.ids_of(still_open)))

    def change():
        node["status"], node["closedAt"] = "DELIVERED", stamps.now()

    lines, why = freed_by(state, project.slug, change)
    write_state(project.slug, state)
    say("%s closed. Run keel-close-workstream to route its friction." % ws)
    for text in lines:
        say(text)
    if why:
        say("WARNING: could not list the waiting phases closing %s frees: %s. The close is recorded regardless." % (ws, why))


def _workstream(state, ws):
    node = find_node(state, ws)
    if node is None:
        fail(94, "Workstream '%s' does not exist." % ws)
    if not eq(node["role"], "workstream"):
        fail(93, "'%s' is a %s, not a workstream." % (ws, s(node["role"])))
    return node


# --------------------------------------------------------------------- abandon --

def abandon(options):
    project = paths.project_or_fail(options.Path)
    if options.Ws:
        _abandon_workstream(project, options)
        return
    rules.require_phase(options)
    rules.require(options, "Detail")
    state = read_state(project.slug, for_write=True)
    phase = phase_or_fail(state, options.Phase)
    rules.phase_open(project, phase)
    if eq(stage(phase), "delivered"):
        fail(90, "Phase '%s' is delivered and cannot be abandoned." % options.Phase)
    if not eq(stage(phase), "planned"):
        rules.phase_owner(project, phase, "abandon")
    rules.not_abandoned(find_node(state, phase["ws"]))
    phase["stage"], phase["abandonedReason"] = "abandoned", options.Detail
    write_state(project.slug, state)
    say("%s abandoned: %s" % (options.Phase, options.Detail))


def _abandon_workstream(project, options):
    ws = options.Ws
    if options.Phase:
        fail(90, "Name -Ws or -Phase for 'abandon', not both.")
    rules.ws_id(ws, "Ws")
    rules.require(options, "Detail")
    state = read_state(project.slug, for_write=True)
    node = _workstream(state, ws)
    rules.not_abandoned(node)
    members = [p for p in phases(state) if eq(p["ws"], ws)]
    ran = [p for p in members if has(("delivered", "handed-over"), stage(p))]
    if ran:
        fail(90, "%s has delivered or handed-over phase(s) and so did run: %s. A finished phase's description takes 'revise-phase "
                 "-Correction'." % (ws, rules.ids_of(ran)))
    still_open = [p for p in members if not eq(stage(p), "abandoned")]
    if still_open:
        fail(90, "%s still has %d open phase(s): %s. Abandon each with -Phase first, so each keeps its own reason."
             % (ws, len(still_open), rules.ids_of(still_open)))
    node["status"], node["abandonedReason"], node["abandonedAt"] = "ABANDONED", options.Detail, stamps.now()
    write_state(project.slug, state)
    say("%s abandoned: %s" % (ws, options.Detail))
    say("  goal-coverage no longer counts it, and this cannot be undone: new work takes a new workstream.")


# ----------------------------------------------------------------------- order --

def _at_places(state, ids, form):
    pos = order.sequence(state).pos
    return ", ".join(form(one, pos[one]) for one in ids)


def _set_item(state, one):
    """The item an id in -Set names; each id that can take no place is refused."""
    if cmatch(r"^W\d+$", one):
        node = find_node(state, one)
        if node is None:
            fail(94, "-Set '%s' names no workstream. Nothing was written." % one)
        if not is_ws(node):
            fail(90, "-Set '%s' is a %s, not a workstream. Nothing was written." % (one, s(node["role"])))
        if ws_finished(node):
            fail(90, "-Set '%s' is %s, so it has no place left to take. Nothing was written." % (one, s(prop(node, "status"))))
        return node
    if cmatch(r"^W\d+\.\d+[a-z]?$", one):
        phase = find_phase(state, one)
        if phase is None:
            fail(94, "-Set '%s' names no phase. Nothing was written." % one)
        if finished(phase):
            fail(90, "-Set '%s' is %s, so it has no place left to take. Nothing was written." % (one, stage(phase)))
        return phase
    if cmatch(r"^E\d+$", one):
        if find_node(state, one) is None:
            fail(94, "-Set '%s' names no epic. Nothing was written." % one)
        fail(90, "-Set '%s' is an epic, which holds no place of its own: list its workstreams, or move them as a block with order "
                 "-Id %s -Before <id>. Nothing was written." % (one, one))
    return fail(90, "-Set '%s' is not a workstream or phase id. Expected W<n> or W<n>.<p>. Nothing was written." % one)


def order_verb(options):
    """'order': the listing, one item or block moved, or every place set at once."""
    how = [name for name in ("Before", "After") if options.given(name)]
    how += [name for name in ("First", "Last") if getattr(options, name)]
    if options.given("Set"):
        set_order(paths.project_or_fail(options.Path), options, how)
    elif options.Id or how:
        move_in_order(paths.project_or_fail(options.Path), options, how)
    else:
        verbs_plan.show_order(options)


def set_order(project, options, how):
    if options.Id or how:
        fail(90, "-Set places many items at once and stands alone: name no -Id, -Before, -After, -First or -Last with it. Nothing "
                 "was written.")
    state = read_state(project.slug, for_write=True)
    ids = []
    for one in rules.split_list(options.Set):
        if one in ids:
            fail(90, "-Set names '%s' twice. Each item takes one place. Nothing was written." % one)
        ids.append(one)
    if not ids:
        fail(90, "-Set names no id. Give workstream and phase ids in the order they run, comma-separated. Nothing was written.")
    items = [_set_item(state, one) for one in ids]
    missing = [item.id for item in order.sequence(state).items if item.id not in ids]
    if missing:
        fail(90, "-Set must list every unfinished item already placed, so none loses its place without being named. Missing: %s. "
                 "Add them where they belong, or move items one at a time with order -Id. Nothing was written."
             % ", ".join(missing))
    for place, item in enumerate(items, 1):
        item["order"] = Decimal(place)
    write_state(project.slug, state)
    say("Set the order: %s." % _at_places(state, ids, lambda one, pos: "#%d %s" % (pos, one)))


def _block(state, one):
    """(the items an id moves, the words for them): an epic's workstreams move as one block."""
    if cmatch(r"^W\d+$", one):
        node = find_node(state, one)
        if node is None:
            fail(94, "Workstream '%s' does not exist." % one)
        if not is_ws(node):
            fail(90, "'%s' is a %s, not a workstream." % (one, s(node["role"])))
        if ws_finished(node):
            fail(90, "Workstream '%s' is %s, so it has no place left to take. Nothing was written."
                 % (one, s(prop(node, "status"))))
        return [node], ""
    if cmatch(r"^W\d+\.\d+[a-z]?$", one):
        phase = find_phase(state, one)
        if phase is None:
            fail(94, "Phase '%s' does not exist." % one)
        if finished(phase):
            fail(90, "Phase '%s' is %s, so it has no place left to take. Nothing was written." % (one, stage(phase)))
        return [phase], ""
    if not cmatch(r"^E\d+$", one):
        fail(90, "-Id '%s' is not a workstream, phase or epic id. Expected W<n>, W<n>.<p> or E<n>." % one)
    epic = find_node(state, one)
    if epic is None:
        fail(94, "Epic '%s' does not exist." % one)
    if not eq(s(prop(epic, "role", "")), "epic"):
        fail(90, "'%s' is a %s, not an epic." % (one, s(epic["role"])))
    members = order.descendants(state, one)
    if not members:
        fail(90, "Epic '%s' holds no unfinished workstream, so there is nothing to move. Nothing was written." % one)
    unplaced = [node for node in members if order_value(node) is None]
    if unplaced:
        fail(90, "Epic '%s' holds workstream(s) with no place in the order yet: %s. A block keeps its workstreams' order among "
                 "themselves, which these do not have; place them first, or use order -Set. Nothing was written."
             % (one, rules.ids_of(unplaced)))
    return sort_by(members, order_value, id_key), one + "'s workstream(s) "


def _beside(state, rest, moving, how, target):
    """The two places a block goes between."""
    if target in moving:
        fail(90, "-%s '%s' is one of the items being moved. Nothing was written." % (how, target))
    at = next((item.order for item in rest if item.id == target), None)
    if at is None:
        if find_node(state, target) is None and find_phase(state, target) is None:
            fail(94, "-%s '%s' names no workstream or phase." % (how, target))
        fail(90, "-%s '%s' has no place in the order (it is finished, not placed, or an epic), so nothing can go beside it. "
                 "Nothing was written." % (how, target))
    if how == "Before":
        return next((item.order for item in reversed(rest) if item.order < at), None), at
    return at, next((item.order for item in rest if item.order > at), None)


def move_in_order(project, options, how):
    rules.require(options, "Id")
    if len(how) != 1:
        fail(90, "order -Id takes exactly one of -Before <id>, -After <id>, -First or -Last%s. Nothing was written."
             % ("; it was given " + " and ".join(how) if how else ""))
    how = how[0]
    state = read_state(project.slug, for_write=True)
    block, what = _block(state, options.Id)
    moving = Table((s(item["id"]), True) for item in block)
    rest = [item for item in order.sequence(state).items if item.id not in moving]
    if how in ("First", "Last"):
        where, low, high = lower_local(how), None, None
        if rest:
            low, high = (None, rest[0].order) if how == "First" else (rest[-1].order, None)
    else:
        target = getattr(options, how)
        where = "%s %s" % (lower_local(how), target)
        low, high = _beside(state, rest, moving, how, target)
    for item, place in zip(block, order.between(low, high, len(block))):
        item["order"] = place
    write_state(project.slug, state)
    say("Placed %s%s, %s." % (what, _at_places(state, moving.keys(), lambda one, pos: "%s at #%d" % (one, pos)), where))
