"""Where things are: the state home, the project of a folder, its configuration, keel's version.

The project is derived from the working folder on every call and never stored, because a stored
one is wrong, without a word, as soon as two windows are open.
"""
import os
import re
import types

from .out import fail
from .psjson import decode, read_json
from .psrules import (WINDOWS, Obj, PSError, blank, env, env_folder, eq, exists, full, handed_on, here, is_file, join, leaf, lower, lst, match,
                      parent, prop, read_bytes, resolve, s)

_HOME_VARIABLE = "USERPROFILE" if WINDOWS else "HOME"
USER_HOME = env(_HOME_VARIABLE)
HOME = join(USER_HOME, ".keel")
PROJECTS = join(HOME, "projects")
SIGNALS = join(HOME, "signals")
ITEMS = join(HOME, "items")
SIGNALS_TARGET = join(HOME, "signals-target.txt")
MACHINE_CODE = join(HOME, "machine-code.txt")
PROJECT_CODES = join(HOME, "project-codes.json")
PRIVATE_NAMES = join(HOME, "private-names.txt")
MACHINE_NAME = env("COMPUTERNAME", None) if WINDOWS else (os.uname().nodename if hasattr(os, "uname") else "")

# The plugin's own folder: wrappers/keel_state is five levels down from it.
_WRAPPERS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PLUGIN = parent(parent(parent(_WRAPPERS)))

# The projects found to share their progress through their repo: name -> root folder.
shared_roots = {}


def assert_home():
    """Refuse a run whose environment names no user folder: the state home would land at the top of the drive."""
    env_folder(_HOME_VARIABLE)


def is_shared(slug):
    return lower(slug) in shared_roots


def shared_root(slug):
    return shared_roots[lower(slug)]


def progress_dir(slug):
    return join(shared_root(slug), "progress")


def worktree_main(folder):
    """The main checkout of a linked git worktree, else None.

    Read from the .git file alone, with no git process, because this runs on every command. A
    submodule's file, a bare repo's worktree and a .git folder are none of them one.
    """
    marker = join(folder, ".git")
    if not is_file(marker):
        return None
    try:
        lines = decode(read_bytes(marker))
    except (PSError, OSError):
        return None
    found = match(r"^gitdir:\s*(.+?)\s*$", re.split(r"[\r\n]", lines, maxsplit=1)[0])
    if not found:
        return None
    target = found.group(1)
    if not os.path.isabs(target):
        target = join(folder, target)
    target = full(target).rstrip("\\/")
    worktrees = parent(target)
    if not worktrees or not eq(leaf(worktrees), "worktrees"):
        return None
    common = parent(worktrees)
    if not common or not eq(leaf(common), ".git"):
        return None
    return parent(common) or None


def folder_of(start):
    """The folder a -Path names, or this one; refused when it is not there."""
    folder = start
    if blank(folder):
        folder = here()
    if re.match(r"^~($|[\\/])", folder):
        home = (env("HOMEDRIVE") + env("HOMEPATH") if WINDOWS else "") or USER_HOME
        folder = join(home, folder[2:]) if folder[2:] else home
        if not exists(folder):
            folder = start
    if not exists(folder):
        fail(90, "-Path '%s' does not exist." % folder)
    return resolve(folder)


def stored(root, given=None):
    """A folder as PowerShell writes it into the state, where one on a network share carries its provider's name.

    One named by its whole path there is written as it was given, dots and separators included.
    """
    if WINDOWS and root.startswith("\\\\") and re.match(r"[\\/]{2}", given or ""):
        root = given
    return "Microsoft.PowerShell.Core\\FileSystem::" + root if WINDOWS and re.match(r"[\\/]{2}", root) else root


def plain(root):
    """A stored root as a path, without that name."""
    return re.sub(r"^(?:Microsoft\.PowerShell\.Core\\)?FileSystem::", "", root, flags=re.IGNORECASE)


def find_project(start):
    """The project whose folder holds the given one, else None."""
    folder = folder_of(start)
    while True:
        config = join(folder, "keel.json")
        if exists(config):
            main = worktree_main(folder)
            slug = leaf(main if main is not None else folder)
            held = read_config(config)
            if held is not None and eq(s(prop(held, "progress", "")), "repo"):
                shared_roots[lower(slug)] = folder
            return types.SimpleNamespace(slug=slug, root=folder, config=config, worktree=main)
        above = parent(folder)
        if blank(above) or eq(above, folder):
            return None
        folder = above


def project_or_fail(start):
    project = find_project(start)
    if project is None:
        fail(91, "No keel project here. Walked up from '%s' and found no keel.json. Run 'init-project' in the project "
                 "folder, or cd into one." % (start or here()))
    return project


def worktree_line(project):
    return ("  this folder is a linked git worktree of the main checkout at '%s': the project is '%s', the main "
            "checkout's, and what keel writes in the project folder lands in this copy."
            % (project.worktree, project.slug))


def state_path(slug):
    return join(PROJECTS, slug, "state.json")


def phase_dir(slug, phase_id):
    """Where a phase's artifacts are: with the project where it shares its progress."""
    if is_shared(slug):
        return join(progress_dir(slug), "phases", phase_id, "artifacts")
    return join(PROJECTS, slug, "phases", phase_id)


def read_config(path):
    """keel.json, None when it is missing or not JSON. A list gives its one item, none for an empty one."""
    try:
        config = read_json(path)
    except PSError:
        return None
    while isinstance(config, list) and len(config) < 2:
        config = handed_on(config)
    return config


def declared_repos(path):
    """keel.json's repos by name.

    Written as a list or a text it declares none, and PowerShell then reads the names of that value's
    own properties; a list of one is its one item.
    """
    held = prop(read_config(path), "repos")
    if isinstance(held, Obj):
        return held
    names = "Length" if isinstance(held, str) else ""
    if isinstance(held, list):
        names = "Count IsFixedSize IsReadOnly IsSynchronized Length LongLength Rank SyncRoot"
    return Obj((name, 0) for name in names.split())


def is_quarantined(config):
    value = prop(config, "quarantine", False)
    return bool(value)


def handoff_dir(project, config):
    # A quarantined project's handoffs may name what must not reach a tracked folder.
    if is_quarantined(config):
        return join(HOME, "quarantine", project.slug, "handoffs")
    return join(project.root, "plan", "handoffs")


# ---------------------------------------------------------------- keel version --
# Read live from the manifests, never written here.

def keel_version():
    """keel-workflow's own version, which every project's keel.json stores and status compares."""
    try:
        manifest = join(PLUGIN, ".claude-plugin", "plugin.json")
        if exists(manifest):
            return s(read_json(manifest)["version"])
    except PSError:
        pass
    return "unknown"


def keel_release():
    """The keel release, from a manifest that lists this plugin at the version running.

    Beside the plugin in a clone, or, for an installed copy at cache/<market>/<plugin>/<version>,
    in the marketplace's own copy. A manifest of another release is never read as this one's.
    """
    own = read_config(join(PLUGIN, ".claude-plugin", "plugin.json"))
    name, version = s(prop(own, "name", "")), s(prop(own, "version", ""))
    if not name or not version:
        return "unknown"
    places = [join(parent(parent(PLUGIN)), ".claude-plugin", "marketplace.json")]
    market = parent(parent(PLUGIN))
    cache = parent(market)
    if cache and eq(leaf(cache), "cache"):
        places.append(join(parent(cache), "marketplaces", leaf(market), ".claude-plugin", "marketplace.json"))
    for place in places:
        held = read_config(place) if is_file(place) else None
        release = s(prop(held, "version", ""))
        if not re.match(r"^[0-9]+\.[0-9]+\.[0-9]+$", release):
            continue
        for entry in lst(prop(held, "plugins")):
            if s(prop(entry, "name", "")) == name and s(prop(entry, "version", "")) == version:
                return release
    return "unknown"
