"""What a writing verb refuses: each rule once, with its exit code and its one line."""
import re

from . import needs, paths, shared, shared_write
from .out import Stop, fail
from .plan_items import (find_node, finished, goals, is_ws, nodes, phase_kind, phases, run_key, id_key, run_order, stage,
                         ws_claims, ws_kind)
from .psrules import PSError, blank, eq, has, lst, match, prop, s, sort_by, trim
from .stamps import exact_date
from .state import assert_phase_id

ACTORS = ("agent", "self", "external")
PHASE_KINDS = ("deliver", "plan", "replan")
WS_KINDS = ("delivery", "planning")
UNREADABLE = (PSError, OSError)  # what a reading that failed raises


def stop(code):
    """End here with an exit code; what there was to say has been said."""
    raise Stop(code)


# ------------------------------------------------------------------- arguments --

def require(options, *names):
    for name in names:
        if blank(getattr(options, name)):
            fail(90, "-%s is required for '%s'." % (name, options.Command))


def require_phase(options):
    require(options, "Phase")
    assert_phase_id(options.Phase)


def one_of(value, allowed, parameter):
    if not has(allowed, value):
        fail(90, "-%s '%s' is not valid. Expected one of: %s." % (parameter, value, ", ".join(allowed)))


def date(value, parameter):
    if not match(r"^\d{4}-\d{2}-\d{2}$", value):
        fail(90, "-%s '%s' is not a date. Expected yyyy-MM-dd." % (parameter, value))
    if exact_date(value) is None:
        fail(90, "-%s '%s' is not a real date." % (parameter, value))


def split_list(value):
    return [part for part in (trim(p) for p in value.split(",")) if not eq(part, "")]


def goal_id(value):
    if not match(r"^G\d+$", value):
        fail(90, "-Id '%s' is not a goal id. Expected G<n>, e.g. G1." % value)


def epic_id(value):
    if not match(r"^E\d+$", value):
        fail(90, "-Id '%s' is not an epic id. Expected E<n>, e.g. E3." % value)


def ws_id(value, parameter="Id"):
    if not match(r"^W\d+$", value):
        fail(90, "-%s '%s' is not a workstream id. Expected W<n>, e.g. W4." % (parameter, value))


# ------------------------------------------------------------------------ plan --

def not_abandoned(node):
    if node is not None and eq(prop(node, "status", ""), "ABANDONED"):
        fail(90, "Workstream '%s' is ABANDONED and cannot be changed: %s. New work takes a new workstream."
             % (s(node["id"]), s(prop(node, "abandonedReason", ""))))


def repos_declared(project, names):
    if not names:
        return
    known = paths.declared_repos(project.config).names()
    for name in names:
        if not has(known, name):
            fail(94, "Repo '%s' is not declared for project '%s'. Known: %s. Declare it first: add-repo -Name %s -RepoPath "
                     "<relative-or-absolute path>." % (name, project.slug, ", ".join(known) or "(none)", name))


def goals_exist(state, ids):
    known = [goal["id"] for goal in goals(state)]
    for one in ids:
        if not has(known, one):
            fail(98, "Goal '%s' does not exist in this project. Add it with add-goal first." % one)


def claimants(state, goal):
    return [node for node in nodes(state) if ws_claims(node) and has(lst(prop(node, "goals")), goal)]


def parent_fits(state, parent_id, child_role):
    """Only an epic may hold an epic or a workstream. Returns the parent as it is stored."""
    if blank(parent_id) or eq(parent_id, "root"):
        return ""
    node = find_node(state, parent_id)
    if node is None:
        fail(94, "Parent '%s' does not exist." % parent_id)
    if not eq(node["role"], "epic"):
        fail(93, "Parent '%s' is a %s. Only an epic may contain a %s (charter P17)."
             % (parent_id, s(node["role"]), child_role))
    return parent_id


def none_delivered_beneath(state, node_id, role):
    """A delivery record cites the title and the goals it was delivered under, so they stay."""
    found = [node_id] if role == "workstream" else []
    pending = [] if role == "workstream" else [node_id]
    while pending:
        current = pending.pop(0)
        for node in nodes(state):
            if eq(prop(node, "parent", ""), current):
                if is_ws(node):
                    found.append(node["id"])
                elif eq(prop(node, "role", ""), "epic"):
                    pending.append(node["id"])
    hit = [p for p in phases(state) if has(found, p["ws"]) and eq(prop(p, "stage", ""), "delivered")] if found else []
    if hit:
        fail(90, "'%s' has %d delivered phase(s) beneath it: %s. A delivery record cites evidence that exists and checks that "
                 "were run. If delivered work needs redoing, that is a NEW phase whose scope says what it supersedes."
             % (node_id, len(hit), ids_of(hit)))


def ids_of(items):
    return ", ".join(s(item["id"]) for item in items)


def run_order_free(state, ws, order, but=None):
    """The phase that already has a run order, None when it is free. A handed-over phase gives its up."""
    for phase in phases(state):
        if (eq(phase["ws"], ws) and (but is None or not eq(phase["id"], but)) and eq(run_order(phase), order)
                and not eq(prop(phase, "stage", ""), "handed-over")):
            return phase
    return None


def is_zero(ws, phase_id):
    """Whether a phase is the one that plans its workstream: W<n>.0, or a letter after it."""
    return re.search("^" + re.escape(ws) + r"\.0[a-z]?$", phase_id) is not None


def kind_fits(state, node, phase_id, kind):
    ws = s(node["id"])
    planning = eq(ws_kind(node), "planning")
    zero = is_zero(ws, phase_id)
    if planning and eq(kind, "deliver"):
        fail(93, "%s is a planning workstream, which holds only planning phases (charter P17). Give %s -Kind plan or -Kind "
                 "replan. Nothing was written." % (ws, phase_id))
    if eq(kind, "plan") and not planning and not zero:
        fail(90, "The planning phase of a delivery workstream is %s.0, the phase that plans it, and %s is not it. Use "
                 "-Phase %s.0, or leave -Kind out. Nothing was written." % (ws, phase_id, ws))
    if eq(kind, "replan"):
        if zero:
            fail(90, "%s.0 is the phase that plans %s, so it cannot be a re-plan. Give the re-plan the next free number in %s. "
                     "Nothing was written." % (ws, ws, ws))
        still_open = [p for p in phases(state) if eq(s(prop(p, "ws", "")), ws) and s(p["id"]) != phase_id
                      and eq(phase_kind(p), "replan") and not finished(p)]
        if still_open:
            fail(90, "%s already has an open re-plan, %s. Deliver or abandon it first: two open re-plans of one workstream "
                     "would each hold the other. Nothing was written." % (ws, s(still_open[0]["id"])))


# --------------------------------------------------------------------- persons --

def phase_open(project, phase):
    if paths.is_shared(project.slug) and eq(stage(phase), "handed-over"):
        phase_id, after = s(phase["id"]), s(prop(phase, "handedOverTo", "?"))
        fail(90, "Phase '%s' was handed over and is finished: %s continues it, so work on %s instead. note-friction, "
                 "open-question and revise-phase -Correction still accept entries on %s. Nothing was written."
             % (phase_id, after, after, phase_id))


def phase_owner(project, phase, doing):
    """In a shared project a phase that has started is its owner's alone."""
    slug = project.slug
    owner = s(prop(phase, "owner", "")) if paths.is_shared(slug) else ""
    if not owner:
        return
    me = shared_write.writer(slug)
    if me != owner:
        phase_id = s(phase["id"])
        fail(88, "Phase '%s' is owned by %s; only its owner may %s it, and this machine is %s. Ask them, or, if they cannot "
                 "finish it, hand it over: keel-state.ps1 hand-over -Phase %s -To <person id> -Detail \"<why>\". Nothing was "
                 "written." % (phase_id, shared.person_text(slug, owner), doing, shared.person_text(slug, me), phase_id))


# ------------------------------------------------------- what a delivery frees --

def held_by_needs(state, slug):
    """Every unfinished phase that waits on a need, its own or its workstream's."""
    still_open = [p for p in phases(state) if not finished(p)]
    out = needs.held_phases(state, slug, still_open)
    by_ws = needs.held_workstreams(state, slug)
    for phase in still_open:
        if s(prop(phase, "ws", "")) in by_ws:
            out[s(phase["id"])] = True
    return out


def freed_lines(before, state, slug):
    """Each phase that waited and does not now, and has no prompt: its prompt is due at this delivery."""
    after, out = held_by_needs(state, slug), []
    for phase in sort_by(phases(state), run_key, id_key):
        one = s(phase["id"])
        if one not in before or one in after or finished(phase):
            continue
        if prop(phase, "promptPath", "") or eq(phase_kind(phase), "plan"):
            continue
        out.append("%s's needs are met by this delivery, and it has no prompt. Write one from the phase prompt template, "
                   "against what the delivered work produced, and register it: revise-phase -Phase %s -PromptPath "
                   "plan/prompts/%s-prompt.md" % (one, one, one))
    return out


# -------------------------------------------------------------------- revision --

def _joined(item, name):
    return ",".join(s(v) for v in lst(prop(item, name)))


def node_signature(node):
    """What a need on a workstream was declared against."""
    out = "%s\n%s" % (s(prop(node, "title", "")), _joined(node, "goals"))
    if node.has("needs"):
        out += "\n" + ",".join(needs.need_ids(node))
    if s(prop(node, "kind", "")):
        out += "\nkind:" + s(prop(node, "kind", ""))
    return out


def phase_signature(phase):
    parts = [s(prop(phase, "scope", "")), s(prop(phase, "actor", "")), _joined(phase, "repos"), s(prop(phase, "due", "")),
             s(run_order(phase)), s(prop(phase, "owner", "")), ",".join(needs.need_ids(phase))]
    if s(prop(phase, "kind", "")):
        parts.append("kind:" + s(prop(phase, "kind", "")))
    return "\n".join(parts)
