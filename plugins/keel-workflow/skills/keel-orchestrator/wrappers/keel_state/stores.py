"""The stores this machine keeps for every project: signals, items, and which projects it knows."""
import os
import re
import types

from . import paths, stamps
from .out import fail
from .psjson import read_json
from .psrules import Obj, PSError, by, eq, exists, join, list_dir, lst, prop, s, sort_by

SIGNAL_KINDS = ("unsafe", "refusal", "wrong-doc", "gap", "friction")


def _read_or_none(path):
    try:
        return read_json(path)
    except PSError:
        return None


# --------------------------------------------------------------------- signals --

def signals(slug="", kind=""):
    out = []
    for name in list_dir(paths.SIGNALS, lambda n: re.match(r"^S.*\.json\Z", n, re.IGNORECASE)):
        try:
            signal = read_json(join(paths.SIGNALS, name))
        except PSError:
            continue
        # An empty file reads as null, which holds no property: a filter raises on it, and the sort drops it.
        if slug and not eq((signal or Obj())["project"], slug):
            continue
        if kind and not eq((signal or Obj())["kind"], kind):
            continue
        out.append(signal)
    return sort_by(out, by("id"))


def sightings(signal):
    return lst(prop(signal, "sightings"))


def is_pending(sighting):
    """Whether a sighting is not yet posted on its signal's issue."""
    return prop(sighting, "commentedAt") is None


def is_open(signal):
    return eq(signal["state"], "OPEN")


def review_state(judgement, today):
    """'due', 'scheduled', 'unscheduled' or ''.

    A date that arrives raises a signal again and never ends it. A stored date that does not parse
    reads as scheduled, so that a garbled field cannot make one due.
    """
    on = prop(judgement, "reviewOn", "")
    if s(on) != "":
        date = stamps.exact_date(on)
        return "due" if date is not None and date <= today else "scheduled"
    return "unscheduled" if eq(prop(judgement, "as", ""), "DEPRIORITISED") else ""


def signal_review_state(signal, today):
    """By the last judgement, which is the one in force."""
    trail = lst(prop(signal, "judgements"))
    return review_state(trail[-1], today) if trail else ""


# ----------------------------------------------------------------------- items --

def items():
    out = []
    for name in list_dir(paths.ITEMS, lambda n: re.match(r"^I\d{4}\.json\Z", n, re.IGNORECASE)):
        item = _read_or_none(join(paths.ITEMS, name))
        if item is not None:
            out.append(item)
    return sort_by(out, by("id"))


def item_or_fail(item_id):
    path = join(paths.ITEMS, item_id + ".json")
    if not exists(path):
        fail(94, "Item '%s' does not exist on this machine. 'keel-state.ps1 items' lists the items sent from or to this "
                 "project. Nothing was written." % item_id)
    item = _read_or_none(path)
    if item is None:
        fail(96, "Item '%s' did not parse to an object. The file at '%s' is empty, truncated or not JSON. Nothing was "
                 "written." % (item_id, path))
    return item


# -------------------------------------------------------------- known projects --

def _written(path):
    try:
        return os.stat(path).st_mtime_ns // 100
    except OSError:
        return 0


def known_project(folder):
    """A folder of the projects home that is a project this machine knows, else None.

    It holds state.json or, once the project shares its progress, the copy that sharing left. A
    clone of a shared project is not known: nothing here records it.
    """
    path = join(folder, "state.json")
    if exists(path):
        return types.SimpleNamespace(shared=False, state=read_json(path))
    copies = [join(folder, name) for name in list_dir(folder, lambda n: n.lower().startswith("state.json.shared-"))]
    if not copies:
        return None
    state = _read_or_none(sort_by(copies, _written)[-1])
    return None if state is None else types.SimpleNamespace(shared=True, state=state)


def project_folders():
    return list_dir(paths.PROJECTS, lambda n: True, files=False)
