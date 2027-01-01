"""Goals, nodes and phases: how each is found, what kind it is, and the line a phase prints as."""
from decimal import Decimal, InvalidOperation

from .netint import to_int
from .paths import is_shared
from .psrules import Obj, PSError, by, compare, eq, has, lst, match, pad, prop, s, ulen

CLOSED = ("DELIVERED", "ABANDONED")
FINISHED = ("delivered", "abandoned", "handed-over")
ITERATION_CAP = 3


def _rows(value):
    """A stored list's entries. One that is no object is read as an object with nothing in it, which it is to PowerShell."""
    return [row if isinstance(row, Obj) else Obj() for row in lst(value)]


def add_row(state, name, row):
    """Add an entry to a stored list, every other entry staying as it is written."""
    state[name] = lst(state.raw(name)) + [row]


def nodes(state):
    return _rows(prop(state, "nodes"))


def phases(state):
    return _rows(prop(state, "phases"))


def goals(state):
    return _rows(prop(state, "goals"))


def find_node(state, node_id):
    for node in nodes(state):
        if eq(node["id"], node_id):
            return node
    return None


def find_phase(state, phase_id):
    for phase in phases(state):
        if eq(phase["id"], phase_id):
            return phase
    return None


def ws_of_phase(phase_id):
    return s(phase_id).split(".")[0]


def effective_cap(phase):
    """The iteration cap of one phase: the default plus every lift recorded on it."""
    return ITERATION_CAP + sum(to_int(prop(lift, "rounds", 0)) for lift in lst(prop(phase, "capLifts")))


def is_ws(node):
    return eq(s(prop(node, "role", "")), "workstream")


def ws_finished(node):
    return has(CLOSED, s(prop(node, "status", "")))


def ws_claims(node):
    """Whether a node counts as claiming its goals: an abandoned workstream does not."""
    return eq(node["role"], "workstream") and not eq(prop(node, "status", ""), "ABANDONED")


def finished(phase):
    return has(FINISHED, s(prop(phase, "stage", "")))


def stage(phase, default=""):
    return s(prop(phase, "stage", default))


def phase_kind(phase):
    """'plan' or 'replan' when stored, else 'deliver'."""
    kind = s(prop(phase, "kind", ""))
    return kind if eq(kind, "plan") or eq(kind, "replan") else "deliver"


def ws_kind(node):
    return "planning" if eq(s(prop(node, "kind", "")), "planning") else "delivery"


def kind_tag(phase):
    """What 'next:' adds after a planning phase's id."""
    kind = phase_kind(phase)
    return "  [plan]" if eq(kind, "plan") else "  [re-plan]" if eq(kind, "replan") else ""


def run_order(phase):
    """The stored number, or the text '-1' where none is stored: the old tool's default is that text, and it sorts and
    prints as one, so such a phase counts as having an order."""
    return prop(phase, "runOrder", "-1")


def has_run_order(phase):
    """Whether it is declared, and not below nought. One stored as text is compared as text, as PowerShell does."""
    order = run_order(phase)
    return isinstance(order, list) or compare(order, 0) >= 0


def run_key(phase):
    """The sort key that puts a phase with no run order last."""
    return run_order(phase) if has_run_order(phase) else 9999


id_key = by("id")


def order_value(item):
    """An item's place in the order as a decimal, None when it has none.

    Decimal, because it is stored in full and read back equal, so there is always one more number
    between two neighbours.
    """
    value = prop(item, "order")
    if value is None or eq(s(value), ""):
        return None
    try:
        return Decimal(s(value))
    except InvalidOperation:
        raise PSError('Cannot convert value "%s" to type "System.Decimal". Error: "Input string was not in a correct '
                      'format."' % s(value)) from None


def format_order(value):
    text = format(value, "f")
    return (text.rstrip("0").rstrip(".") or "0") if "." in text else text


def is_ws_id(text):
    return match(r"^W\d+$", text) is not None


def line_extras(phase, slug):
    """In a shared project: where a handed-over phase went, and an unfinished one's owner."""
    from .shared import person_text

    if not slug or not is_shared(slug):
        return "", ""
    after, owner = "", ""
    at = stage(phase)
    if eq(at, "handed-over"):
        after = " -> " + s(prop(phase, "handedOverTo", "?"))
    who = s(prop(phase, "owner", ""))
    if who and not has(FINISHED, at):
        owner = "  owner: " + person_text(slug, who)
    return after, owner


def phase_line(phase, slug="", held=None):
    """A phase's row in 'status' and 'tree'. held maps a phase to the re-plan that holds it."""
    after, owner = line_extras(phase, slug)
    mark = ""
    if held and s(phase["id"]) in held:
        mark = "held by re-plan " + held[s(phase["id"])]
    elif eq(phase_kind(phase), "plan"):
        mark = "plan"
    elif eq(phase_kind(phase), "replan"):
        mark = "re-plan"
    shown = stage(phase, "?") + after
    if mark and ulen(shown) >= 15:
        mark = "  " + mark  # a stage longer than its column would run into the mark
    wait = ""
    if eq(prop(phase, "stage", ""), "waiting"):
        wait = "  waiting-on: %s review: %s" % (s(prop(phase, "waitingOn", "?")), s(prop(phase, "reviewOn", "?")))
    due = s(prop(phase, "due", ""))
    if due:
        due = "  due: " + due
    order = "#" + s(run_order(phase)) if has_run_order(phase) else "NO-ORDER"
    return "  %s %s %s %s%s%s%s%s" % (pad(phase["id"], -9), pad(order, -9),
                                      pad(prop(phase, "actor", "?"), -9), pad(shown, -15), mark, due, wait, owner)
