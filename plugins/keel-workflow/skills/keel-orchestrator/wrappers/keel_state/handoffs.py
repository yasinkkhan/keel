"""The handoff the last session wrote for this one, and whether the state has moved past it.

Stamps are compared as instants: a stamp in UTC and an older bare local one do not sort as text.
Staleness is worked out on each read and never stored.
"""
import os
import re
import types

from . import shared, stamps
from .out import say
from .paths import handoff_dir, is_shared, read_config
from .psjson import read_plain
from .psrules import blank, exists, full, join, list_dir, net, prop, s, sort_by

_STAMP = re.compile(net(r"^State revision:[ \t]*(\S+)[ \t\r]*$"), re.IGNORECASE | re.MULTILINE)
_AUTHOR = re.compile(r"^Author:[ \t]*(.*?)[ \t]*\((p-[0-9a-f]{4})\)[ \t\r]*$", re.IGNORECASE | re.MULTILINE)


def _written(path):
    try:
        return os.stat(path).st_mtime_ns // 100
    except OSError:
        return 0


def _read(folder):
    """Each file with a readable stamp, in the order written. A note written by hand has none."""
    paths = [full(join(folder, name)) for name in list_dir(folder, lambda n: n.lower().endswith(".md"))]
    for path in sort_by(paths, _written):
        text = read_plain(path)
        if text is None or blank(text):
            continue
        found = _STAMP.search(text)
        when = stamps.instant(found.group(1)) if found else None
        if when is None:
            continue
        author = _AUTHOR.search(text)
        name, person = author.groups() if author else ("", "")
        yield types.SimpleNamespace(path=path, stamp=found.group(1), when=when, name=name, person=person)


def _shown(path, root):
    return path[len(root):].lstrip("\\/") if path.startswith(root) else path


def _say_stale(entry, live):
    say("           STALE - written at state revision %s; state has since moved to %s."
        % (stamps.local(entry.stamp), stamps.local(live)), act=True, kind="handoff-stale", more=True)


def say_handoff(project, state):
    folder = handoff_dir(project, read_config(project.config))
    if not exists(folder):
        return
    if is_shared(project.slug):
        _say_shared(project, state, folder)
        return
    best = None
    for entry in _read(folder):
        # At an equal stamp the file written last wins: two handoffs of one session share a stamp.
        if best is None or entry.when >= best.when:
            best = entry
    if best is None:
        return
    live = prop(state, "updated")
    stale = stamps.instant(live) != best.when
    say("  handoff: " + _shown(best.path, project.root), act=stale, kind="handoff-stale")
    if stale:
        _say_stale(best, s(live))


def _say_shared(project, state, folder):
    """The newest handoff by anyone, with its author, and this person's own newest where another's is newer."""
    live_text = s(prop(state, "updated", ""))
    live = stamps.instant(live_text)
    mine_id = s(prop(shared.me(project.slug), "id", ""))
    best = mine = None
    for entry in _read(folder):
        if best is None or entry.when >= best.when:
            best = entry
        if mine_id and entry.person == mine_id and (mine is None or entry.when >= mine.when):
            mine = entry
    if best is None:
        return
    rows = [("handoff", best)]
    if mine is not None and mine.path.lower() != best.path.lower():
        rows.append(("your last handoff", mine))
    for label, entry in rows:
        stale = live is not None and live > entry.when
        by = ""
        if label == "handoff":
            by = "  (by %s, %s)" % (entry.name, entry.person) if entry.person else "  (author not recorded)"
        say("  %s: %s%s" % (label, _shown(entry.path, project.root), by), act=stale, kind="handoff-stale")
        if stale:
            _say_stale(entry, live_text)
