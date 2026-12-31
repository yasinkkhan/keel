"""'resolve', 'list' and 'repos': which project this is, which this machine knows, and its repos."""
import os
import re

from . import paths, stores
from .out import fail, line, say
from .plan_items import phases
from .proc import git
from .psjson import dumps, quote, read_json
from .psrules import Obj, PSError, blank, eq, exists, is_file, join, pad, prop, rooted, s, sort_by, trim, truth


def resolve(options):
    project = paths.find_project(options.Path)
    if project is None:
        fail(91, "No keel project found by walking up from '%s'." % (options.Path or os.getcwd()))
    if options.Json:
        rows = [("slug", project.slug), ("root", project.root)]
        if project.worktree is not None:
            rows.append(("worktreeOf", project.worktree))
        line("{" + ",".join("%s:%s" % (quote(name), quote(value)) for name, value in rows) + "}")
        return
    say("project '%s' at '%s'" % (project.slug, project.root))
    if project.worktree is not None:
        say(paths.worktree_line(project))


def _folder(root):
    """A stored root as a path: the PowerShell tool stores one on a network share after its provider's name."""
    return re.sub(r"^(?:Microsoft\.PowerShell\.Core\\)?FileSystem::", "", root, flags=re.IGNORECASE)


def _quarantine(root, missing):
    """Whether a project's keel.json turns quarantine on, None when that cannot be told."""
    config = None if missing or not is_file(join(root, "keel.json")) else paths.read_config(join(root, "keel.json"))
    return None if config is None else truth(prop(config, "quarantine", False))


def _shared_status(root):
    """Whether a shared project is concluded, from its own file: the copy here is never written again."""
    path = join(join(root, "progress"), "project.json")
    try:
        held = read_json(path) if is_file(path) else None
    except PSError:
        held = None
    return None if held is None else eq(s(prop(held, "status", "")), "concluded")


def list_projects(options):
    folders = stores.project_folders()
    if not folders:
        if options.Json:
            line('{ "projects": [] }')
        else:
            say("No keel projects yet.")
        return
    rows, total, missing = [], 0, 0
    for folder in folders:
        known = stores.known_project(join(paths.PROJECTS, folder))
        if known is None:
            continue
        state = Obj() if known.state is None else known.state
        root = s(prop(state, "root", ""))
        at = _folder(root)
        gone = blank(root) or not exists(at)
        total += 1
        missing += gone
        some = [] if known.shared else phases(state)
        delivered = sum(1 for p in some if eq(p["stage"], "delivered"))
        if known.shared:
            concluded = None if gone else _shared_status(at)
        else:
            concluded = eq(s(prop(state, "status", "")), "concluded")
        name = s(state["project"])
        if options.Json:
            rows.append({"name": name, "root": root, "rootExists": not gone, "shared": known.shared,
                         "concluded": concluded, "quarantine": _quarantine(at, gone),
                         "delivered": None if known.shared else delivered,
                         "phases": None if known.shared else len(some)})
            continue
        marks = ("   [concluded]" if concluded else "") + ("   [PATH MISSING]" if gone else "")
        where = "shared: its progress is in its repo" if known.shared else "%d/%d phases delivered" % (delivered,
                                                                                                       len(some))
        line("%s %s   %s%s" % (pad(name, -22), where, root, marks))
    if options.Json:
        line(dumps({"projects": rows}, 4))
        return
    if missing:
        line()
        say("%d of %d recorded root(s) do not exist on disk - marked [PATH MISSING] above." % (missing, total))
        say("  A project is resolved by walking up from the working directory (charter P20), so a project that MOVED still "
            "works from its new folder and only this stored path is stale. A project that was deleted is gone and this row "
            "is its last trace.")


def _branch(folder):
    """(what is checked out, whether git was missing). symbolic-ref answers with no commits yet too."""
    named = git(folder, "symbolic-ref", "--short", "HEAD")
    if named.not_found:
        return "", True
    if named.code == 0:
        return trim(named.text), False
    detached = git(folder, "rev-parse", "--short", "HEAD")
    return ("DETACHED at " + trim(detached.text) if detached.code == 0 else "unknown"), False


def repos(options):
    project = paths.project_or_fail(options.Path)
    declared = paths.declared_repos(project.config)
    names = sort_by(declared.names())
    if not names:
        say("No repos declared for '%s'. Declare one with: add-repo -Name <n> -RepoPath <relative-or-absolute>"
            % project.slug)
        return
    say("%d repo(s) declared for '%s'. Measured now, not recalled:" % (len(names), project.slug))
    problems = 0
    for name in names:
        held = declared.raw(name)
        path = s(prop(held, "path", ""))
        folder = path if rooted(path) else join(project.root, path)
        there = exists(folder)
        is_repo = there and exists(join(folder, ".git"))
        want = s(prop(held, "branch", ""))
        line("  %s %s %s" % (pad(name, -18), pad("EXTERNAL" if truth(prop(held, "external", False)) else "in-project", -11),
                             folder))
        trouble, text = True, ""
        if not there:
            text = "MISSING - the path does not exist"
        elif not is_repo:
            text = "not a git repo (no .git)"
        else:
            actual, no_git = _branch(folder)
            if no_git:
                text = "branch: NOT read - git was not found on PATH"
            elif want and actual and not eq(want, actual):
                text = "BRANCH MISMATCH: declared '%s', checked out '%s'" % (want, actual)
            elif eq(actual, "unknown"):
                text = "branch: could not be determined"
            else:
                trouble = False
                text = "branch: %s%s" % (actual, " (declared %s)" % want if want else " (none declared)")
        problems += trouble
        line(" " * 21 + text)
        note = s(prop(held, "note", ""))
        if note:
            line(" " * 21 + "note: " + note)
    if problems:
        say("%d repo(s) need attention before a phase declares them." % problems)
