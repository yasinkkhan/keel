"""Taking the readings binding.py compares: at a verify verdict, and before a helper is sent out."""
import os
import re
import types

from . import nethash, paths, stamps
from .binding import (CAP, PROJECT_TREE, Problem, as_table, digest, folder_files, move, produced, safe_text, sha,
                      tree_files)
from .out import say
from .plan_items import ws_of_phase
from .proc import find, git
from .psrules import (SEP, WINDOWS, Obj, PSError, Table, eq, full, is_file, join, lower_local, lst, match, prop, rooted,
                      s, starts, trim, ucut)

_NO_COMMIT = "4b825dc642cb6eb9a060e54bf8d69288fbee4904"  # git's empty tree, for a repo with no commit yet
_ERRORS = (Problem, PSError, OSError)


# ----------------------------------------------------------------------- trees --

def _is_work_tree(folder):
    """(whether git calls it one, its exit code)."""
    answer = git(folder, "rev-parse", "--is-inside-work-tree", split=True)
    return answer.code == 0 and trim(answer.text) == "true", answer.code


def _trees(project, config, repos):
    """Each work tree, by name and folder: the project's own, then each repo named that is another one.

    The quarantine folder is never read.
    """
    out, seen = [], Table()
    quarantine = lower_local(full(join(paths.HOME, "quarantine")).rstrip(SEP)) + SEP
    root = full(project.root).rstrip(SEP)
    has_git = bool(prop(config, "git", False))
    if (has_git or repos) and find("git") is None:
        raise Problem("git not found on PATH")
    if has_git and not starts(lower_local(root) + SEP, quarantine):
        inside, code = _is_work_tree(root)
        if not inside:
            raise Problem("the project root is not a git work tree (rev-parse exit %d)" % code)
        out.append(types.SimpleNamespace(name=PROJECT_TREE, folder=root))
        seen[root] = True
    declared = prop(config, "repos")
    for name in repos:
        where = s(prop(prop(declared, name), "path", ""))
        if not where:
            continue
        folder = full(where if rooted(where) else join(root, where)).rstrip(SEP)
        if folder in seen or starts(lower_local(folder) + SEP, quarantine) or not os.path.isdir(folder):
            continue
        if _is_work_tree(folder)[0]:
            out.append(types.SimpleNamespace(name=name, folder=folder))
            seen[folder] = True
    return out


def _read_trees(project, config, trees, stored_dir, no_renames=False):
    out = []
    for tree in trees:
        folder = tree.folder
        head = git(folder, "rev-parse", "--verify", "-q", "HEAD", split=True)
        base = trim(head.text) if head.code == 0 and trim(head.text) else _NO_COMMIT
        files = tree_files(folder, base, paths.is_quarantined(config), no_renames)
        out.append(Obj([("name", tree.name), ("dir", stored_dir(folder)), ("base", base), ("count", len(files)),
                        ("digest", digest(files)), ("files", nethash.stored(files) if len(files) <= CAP else None)]))
    return out


def _relative(root, path):
    """Uri.MakeRelativeUri between two folders: on Windows, plain letters alone match in either case."""
    a, b = (p.replace("\\", "/") + "/" for p in (root, path))
    low_a, low_b = ("".join(ch.lower() if WINDOWS and ch.isascii() else ch for ch in p) for p in (a, b))
    same = len(os.path.commonprefix([low_a, low_b]))
    if same <= (b.find("/", 2) if b.startswith("//") else 0):
        return path  # on another drive, or another computer's share
    last = a.rfind("/", 0, same)
    return ("..\\" * a.count("/", same) + b[last + 1:].replace("/", "\\")).rstrip("\\") or "."


def shared_dir(project, config, folder):
    """A tree's folder as a committed file holds it: against the project, since a clone lies elsewhere."""
    try:
        root = full(project.root).rstrip(SEP)
        path = full(folder).rstrip(SEP)
        if lower_local(path) == lower_local(root):
            return "."
        declared = prop(config, "repos")
        for _, held in declared.items() if isinstance(declared, Obj) else ():
            where = s(prop(held, "path", ""))
            if where and lower_local(full(where if rooted(where) else join(root, where)).rstrip(SEP)) == lower_local(path):
                return where
        return _relative(root, path)
    except (PSError, OSError):
        return folder


# --------------------------------------------------------------------- binding --

def new_binding(project, config, phase, verdict):
    """What a verify verdict covered. A reading that fails is stored as its error."""
    out = Obj([("takenAt", stamps.now()), ("boundTo", verdict), ("folder", Obj()), ("trees", []), ("produced", Obj()),
               ("error", None)])
    shared = paths.is_shared(project.slug)
    try:
        folder = paths.phase_dir(project.slug, s(phase["id"]))
        files = folder_files(folder, ws_of_phase(phase["id"]))
        trees = _trees(project, config, [s(r) for r in lst(prop(phase, "repos"))])
        stored = _read_trees(project, config, trees, lambda d: shared_dir(project, config, d) if shared else d)
        made = produced(folder, project.root, trees)
        out["folder"], out["trees"], out["produced"] = nethash.stored(files), stored, nethash.stored(made)
    except _ERRORS as problem:
        out["error"] = safe_text(str(problem), project)
    return out


def shown(one, stored=False):
    return "%s:%s%s (%s)" % (one.where, "" if stored else " ", one.path, one.how)


def check_entry(result, project):
    """What a later gate stores of its comparison."""
    moved, error, not_taken = result
    if error:
        error = safe_text("it was not taken at verify (%s)" % error if not_taken else error, project)
    return Obj([("at", stamps.now()), ("count", None if error else len(moved)),
                ("moved", [shown(one, True) for one in moved[:10]]), ("error", error)])


def say_gate(phase_id, binding, result):
    """A gate's own lines when what verify covered has moved. The verdict is recorded all the same."""
    moved, error, not_taken = result
    after = "This gate's verdict is recorded regardless."
    if error:
        why = " - it was not taken at verify (%s)" % error if not_taken else ": " + error
        say("WARNING: could not compare %s's verify binding%s. %s" % (phase_id, why, after))
    elif moved:
        say("WARNING: %s's verify %s (recorded %s) no longer matches what it verified. %d path(s) moved since:"
            % (phase_id, s(prop(binding, "boundTo", "?")), stamps.local(prop(binding, "takenAt")), len(moved)))
        for one in moved[:10]:
            say("  " + shown(one))
        if len(moved) > 10:
            say("  ... and %d more" % (len(moved) - 10))
        say("  If that was a repair, run another verify round before relying on the verdict (keel-run-phase gate 5). " + after)


# ------------------------------------------------------------------- dispatches --
# What a helper wrote while it was out. The record is this machine's, never committed.

def dispatch_path(slug, phase_id, name):
    # The two letters after the 9 are a capital I with a dot and the Kelvin sign: .NET, ignoring case, reads them as i and k.
    stem = "".join(ch if re.match("[A-Za-z0-9\u0130\u212a._-]", ch) else "-" * (2 if ord(ch) > 0xFFFF else 1) for ch in name)
    mark = sha(name.encode("utf-8", "replace"))[:12]
    return join(paths.PROJECTS, slug, "phases", phase_id, "dispatch", "%s-%s.json" % (ucut(stem, 40), mark))


def new_dispatch(project, config, phase, name):
    out = Obj([("name", name), ("phase", phase["id"]), ("openedAt", stamps.now()), ("folder", Obj()), ("trees", []),
               ("error", None)])
    try:
        files = folder_files(paths.phase_dir(project.slug, s(phase["id"])), ws_of_phase(phase["id"]))
        declared = prop(config, "repos")
        trees = _trees(project, config, declared.names() if isinstance(declared, Obj) else [])
        out["trees"] = _read_trees(project, config, trees, lambda d: d, no_renames=True)
        out["folder"] = nethash.stored(files)
    except _ERRORS as problem:
        out["error"] = str(problem)
    return out


def _how(tree, base, name, was):
    there = is_file(join(tree, name))
    before = not eq(was, "deleted")
    if was is None:
        before = git(tree, "cat-file", "-e", "%s:./%s" % (base, name), split=True).code == 0
    return "new" if there and not before else "removed" if before and not there else "changed"


def _compare_tree(held, mask, moved):
    name, folder, base = (s(prop(held, key, "")) for key in ("name", "dir", "base"))
    now = tree_files(folder, base, mask, no_renames=True)
    if prop(held, "files") is None:
        if not eq(digest(now), s(prop(held, "digest", ""))):
            moved.append(move(name, "(%s paths read at open, over the %d cap - not itemised)" % (s(prop(held, "count", 0)), CAP),
                              "changed"))
        return
    before = as_table(prop(held, "files"))
    for path in nethash.all_names(before, now):
        if eq(name, PROJECT_TREE) and lower_local(path.replace("\\", "/")).startswith("progress/"):
            continue
        if not eq(before.get(path), now.get(path)):
            moved.append(move(name, path, _how(folder, base, path, before.get(path))))


def compare_dispatch(held, project, phase):
    """(what was written while a helper was out, why that could not be told or None)."""
    failed = prop(held, "error")
    if failed:
        return [], "the reading at open failed (%s)" % s(failed)
    try:
        moved = []
        config = paths.read_config(project.config)
        before = as_table(prop(held, "folder"))
        now = folder_files(paths.phase_dir(project.slug, s(phase["id"])), ws_of_phase(phase["id"]))
        for name in nethash.all_names(before, now):
            if eq(name, "verify-report.md") or match(r"^verify-report-round\d+\.md$", name):
                continue
            if not eq(before.get(name), now.get(name)):
                moved.append(move("phase folder", name,
                                  "new" if name not in before else "removed" if name not in now else "changed"))
        for tree in lst(prop(held, "trees")):
            _compare_tree(tree, config is None or paths.is_quarantined(config), moved)
        return moved, None
    except _ERRORS as problem:
        return [], str(problem)


