"""The verify binding: whether what a verify verdict covered has moved since, and open dispatches.

A verdict stores a fingerprint of the phase folder, of each work tree the phase can write to and of
each file its act log names. 'status' takes the same reading again. A reading that fails is
reported as a failure, never as an empty list: silence would read like a phase with no binding.
"""
import hashlib
import re
import types

from . import nethash, paths, stamps
from .out import say
from .plan_items import find_node, ws_of_phase
from .proc import git
from .psjson import decode, dumps, parse, read_json
from .psrules import (SEP, WINDOWS, Obj, PSError, Table, blank, content_bytes, eq, full, full_or_none, has, is_file, join,
                      list_dir, lower_local, lst, match, net, prop, read_bytes, replace, rooted, s, sort_by, sort_unique,
                      starts, trim)

FOLDER_EXEMPT = ("enact-record.md", "delivery-record.md")
FOLDER_ARTIFACT = r"^(changes-.+\.patch|act-log\.md)$"
CAP = 2000
PROJECT_TREE = "(project)"


class Problem(Exception):
    """A reading that could not be taken; its text is what is printed."""


def as_table(held):
    return Table((name, s(value)) for name, value in held.items()) if isinstance(held, Obj) else Table()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def _folded(path):
    """A file's bytes with CRLF as LF, so that a line-ending repair is not a change."""
    try:
        return read_bytes(path).replace(b"\r\n", b"\n")
    except OSError as problem:
        raise Problem("Could not read '%s': %s" % (path, problem.strerror)) from None


def _git_message(answer, mask, names):
    """git's own words for a failed call. Under quarantine a file name must not be stored, so each
    known name is masked, and with none known the message is withheld."""
    errors = [line for line in answer.stderr if line]
    picked = [line for line in errors if re.match(r"^(fatal|error):", line, re.IGNORECASE)] or errors[-1:]
    text = trim(" ".join(picked))
    if not text:
        return ""
    if mask:
        if not names:
            return ": <git's message withheld: quarantine>"
        forms = sorted(set(names) | {n.replace("/", "\\") for n in names}, key=len, reverse=True)
        text = re.sub("|".join(re.escape(f) for f in forms), "<masked: quarantine>", text)
        text = re.sub(r"'[^']*'", "'<masked: quarantine>'", text)
        text = re.sub(r'"[^"]*"', '"<masked: quarantine>"', text)
    return ": " + text


def exempt(path, ws, epics=()):
    """The writes the gates after verify require, in the project tree. A row missing here is loud: a
    warning that names the path."""
    path = lower_local(path.replace("\\", "/"))
    ws = lower_local(ws)
    if path == "reference/index.md" or path.startswith("progress/"):
        return True
    if re.match(r"^plan/handoffs/.*\.md\Z", path, re.DOTALL):
        return True
    if path.startswith("plan/workstreams/%s_" % ws) and path.endswith(".md"):
        return True
    if path.startswith("plan/prompts/%s." % ws) and path.endswith("-prompt.md"):
        return True
    return any(path.startswith("plan/epics/%s_" % lower_local(epic)) and path.endswith(".md") for epic in epics if epic)


def _epics_above(state, ws):
    out, seen = [], Table()
    node = find_node(state, ws)
    while node is not None:
        above = s(prop(node, "parent", ""))
        if not above or eq(above, "root") or above in seen:
            break
        seen[above] = True
        node = find_node(state, above)
        if node is not None and eq(s(prop(node, "role", "")), "epic"):
            out.append(above)
    return out


def _version_ack_only(folder, base):
    """Whether keel.json differs from the stored base in keelVersion alone, as an acknowledgement writes."""
    try:
        # './', because a bare path is read from the top of the work tree even under -C.
        before = git(folder, "show", base + ":./keel.json", split=True)
        if before.code != 0:
            return False
        then, now = parse(before.text), read_json(join(folder, "keel.json"))
        if then is None or now is None:
            return False
        then.remove("keelVersion")
        now.remove("keelVersion")
        return dumps(then, 20) == dumps(now, 20)
    except (PSError, AttributeError):
        return False


def _patch_sha(path, ws):
    """A patch hashed without its sections for exempt paths, so one re-taken after the record gate's
    own writes hashes the same."""
    text = _folded(path).decode("latin-1")
    kept = []
    for section in re.split(r"(?m)^(?=diff --git )", text):
        found = re.match(net(r"^diff --git a/(\S+) b/(\S+)"), section, re.IGNORECASE)
        if not (found and exempt(found.group(2), ws)):
            kept.append(section)
    return sha("".join(kept).encode("latin-1"))


def folder_files(folder, ws):
    """The top-level files of a phase folder, each by its hash."""
    out = Table()
    for name in list_dir(folder, lambda n: True):
        path = join(folder, name)
        low = lower_local(name)
        is_patch = low.startswith("changes-") and low.endswith(".patch")
        out[name] = _patch_sha(path, ws) if is_patch else sha(_folded(path))
    return out


def _nul_names(text):
    return [n for n in (part.strip("\r\n") for part in text.split("\0")) if n]


def tree_files(folder, base, mask, no_renames=False):
    """What differs from a base in a work tree, untracked files included, each by git's own hash."""
    both = ["--no-renames"] if no_renames else []
    diff = git(folder, "diff", "--name-only", "--relative", "-z", *both, base, split=True)
    if diff.code != 0:
        raise Problem("git diff against %s failed in '%s' (exit %d)%s"
                      % (base, folder, diff.code, _git_message(diff, mask, ())))
    others = git(folder, "ls-files", "-o", "--exclude-standard", "-z", split=True)
    if others.code != 0:
        raise Problem("git ls-files failed in '%s' (exit %d)%s" % (folder, others.code, _git_message(others, mask, ())))
    out, present = Table(), []
    for name in sort_unique(_nul_names(diff.text) + _nul_names(others.text)):
        if is_file(join(folder, name)):
            present.append(name)
        else:
            out[name] = "deleted"
    if present:
        # hash-object reads each path from the top of the work tree, even under -C.
        top = git(folder, "rev-parse", "--show-prefix", split=True)
        prefix = trim(top.text) if top.code == 0 else ""
        from_top = [prefix + name for name in present]
        hashed = git(folder, "hash-object", "--stdin-paths", given=from_top, split=True)
        hashes = [trim(line) for line in hashed.output if line]
        if hashed.code != 0 or len(hashes) != len(present):
            raise Problem("git hash-object failed in '%s' (exit %d, %d of %d hashed)%s"
                          % (folder, hashed.code, len(hashes), len(present),
                             _git_message(hashed, mask, from_top + present)))
        for name, value in zip(present, hashes):
            out[name] = value
    return out


def digest(files):
    lines = ["%s\0%s" % (name, files[name]) for name in sorted(files.keys(), key=lambda n: n.encode("utf-16-be"))]
    return sha("\n".join(lines).encode("utf-8"))


def _tree_folder(root, folder):
    """A stored tree folder in full: a relative one against the project, never the working folder."""
    if blank(folder) or rooted(folder):
        return folder
    if not WINDOWS:  # it is stored as Windows writes it, whichever system took the reading
        folder = folder.replace("\\", "/")
    return full(join(root, folder)).rstrip(SEP)


def safe_text(text, project, shared=None):
    """An error's text for a project that shares its progress, with no folder of this machine in it."""
    if not (paths.is_shared(project.slug) if shared is None else shared) or not text:
        return text
    root = full(project.root).rstrip(SEP)
    pairs = []
    for _, held in paths.declared_repos(project.config).items():
        where = s(prop(held, "path", ""))
        try:
            long = None if not where or rooted(where) else full_or_none(join(root, where))
        except PSError:
            return text
        if long is not None:
            pairs.append((long.rstrip(SEP), where))
        elif where and not rooted(where):
            return text
    pairs.append((root, "."))
    for long, short in pairs:
        for form in (long, long.replace("\\", "/")):
            text = replace(re.escape(form), short, text)
    text = replace(r"[A-Za-z]:[\\/]+Users[\\/]+[^\\/'\"\s]+", "~", text)
    text = replace(r"/[A-Za-z]/Users/[^/'\"\s]+", "~", text)
    return text if WINDOWS else re.sub(r"(?<![\w.~-])/(?:home|Users)/[^/'\"\s]+", "~", text)


def produced(folder, root, trees):
    """The files an act log says were produced and that no bound tree covers."""
    out = Table()
    log = join(folder, "act-log.md")
    if not is_file(log):
        return out
    lines = re.split(r"\r\n|\n|\r", decode(content_bytes(log)))
    quarantine = lower_local(full(join(paths.HOME, "quarantine")).rstrip(SEP) + SEP)
    for text in lines:
        found = match(r"^\s*(?:[-*]\s*)?\**Produced\**\s*:\s*(.+)$", text)
        for token in re.split("[,;]", found.group(1)) if found else ():
            name = trim(trim(token).strip("`*"))
            if not name:
                continue
            try:
                path = full_or_none(name if rooted(name) else join(root, name))
            except PSError:
                path = None
            if path is None:
                continue
            covered = False
            for tree in trees:
                start = lower_local(tree.folder.rstrip(SEP)) + SEP
                if starts(lower_local(path), start):
                    inside = path[len(start):].replace("\\", "/")
                    if git(tree.folder, "check-ignore", "-q", "--", inside, split=True).code != 0:
                        covered = True
            if covered:
                continue
            if starts(lower_local(path), quarantine):
                name = "quarantine-store file " + sha(lower_local(path).encode("utf-8"))[:12]
            out[name] = sha(_folded(path)) if is_file(path) else "missing"
    return out


def move(where, path, how):
    return types.SimpleNamespace(where=where, path=path, how=how)


def _compare_trees(trees, mask, ws, epics, moved):
    for tree in trees:
        now = tree_files(tree.folder, tree.base, mask)
        if tree.files is None:  # over the cap at verify: only the digest was stored
            if not eq(digest(now), tree.digest):
                moved.append(move(tree.name, "(%s paths bound, over the %d cap - not itemised)" % (s(tree.count), CAP),
                                   "changed"))
            continue
        before = as_table(tree.files)
        in_project = eq(tree.name, PROJECT_TREE)
        for name in nethash.all_names(before, now):
            if in_project and exempt(name, ws, epics):
                continue
            was, is_now = before.get(name), now.get(name)
            if eq(was, is_now):
                continue
            if in_project and eq(name, "keel.json") and was is None and _version_ack_only(tree.folder, tree.base):
                continue
            how = "new since PASS" if was is None else "reverted since PASS" if is_now is None else "changed"
            moved.append(move(tree.name, name, how))


def compare(binding, project, phase, state):
    """(what moved, an error's text or None, whether the binding was never taken)."""
    failed = prop(binding, "error")
    if failed:
        return [], s(failed), True
    try:
        moved = []
        ws = ws_of_phase(phase["id"])
        epics = _epics_above(state, ws)
        folder = paths.phase_dir(project.slug, s(phase["id"]))
        config = paths.read_config(project.config)
        mask = config is None or paths.is_quarantined(config)
        before = as_table(prop(binding, "folder"))
        now = folder_files(folder, ws)
        for name in nethash.in_order(before):
            if has(FOLDER_EXEMPT, name):
                continue
            if name not in now:
                moved.append(move("phase folder", name, "removed"))
            elif not eq(now[name], before[name]):
                moved.append(move("phase folder", name, "changed"))
        for name in nethash.in_order(now):
            if name not in before and not has(FOLDER_EXEMPT, name) and match(FOLDER_ARTIFACT, name):
                moved.append(move("phase folder", name, "new"))
        trees = [types.SimpleNamespace(name=s(prop(t, "name", "")),
                                       folder=_tree_folder(project.root, s(prop(t, "dir", ""))),
                                       base=s(prop(t, "base", "")), count=prop(t, "count", 0),
                                       digest=s(prop(t, "digest", "")), files=prop(t, "files"))
                 for t in lst(prop(binding, "trees"))]
        _compare_trees(trees, mask, ws, epics, moved)
        before = as_table(prop(binding, "produced"))
        now = produced(folder, project.root, trees)
        for name in nethash.all_names(before, now):
            if not eq(before.get(name), now.get(name)):
                moved.append(move("Produced", name, "changed"))
        return moved, None, False
    except (Problem, PSError, OSError) as problem:
        return [], safe_text(str(problem), project), False


def say_status(project, phase, state):
    """One line for a phase whose binding moved or could not be compared; none otherwise."""
    binding = prop(prop(prop(phase, "gates"), "verify"), "binding")
    if binding is None:
        return
    moved, failed, not_taken = compare(binding, project, phase, state)
    phase_id = s(phase["id"])
    if failed:
        why = "it was not taken at verify (%s)" % failed if not_taken else failed
        say("  WARNING: %s verify binding could not be compared: %s." % (phase_id, why), act=True,
            kind="binding-uncomparable")
    elif moved:
        say("  WARNING: %s verify %s no longer matches what it verified: %d path(s) moved since %s, first %s: %s."
            % (phase_id, s(prop(binding, "boundTo", "?")), len(moved), stamps.local(prop(binding, "takenAt")),
               moved[0].where, moved[0].path), act=True, kind="binding-moved")


def say_open_dispatches(project):
    """One line per dispatch opened and never closed, in any phase."""
    root = join(paths.PROJECTS, project.slug, "phases")
    for name in sort_by(list_dir(root, lambda n: True, files=False)):
        folder = join(root, name, "dispatch")
        for record in sort_by(list_dir(folder, lambda n: lower_local(n).endswith(".json"))):
            held = paths.read_config(join(folder, record))
            if held is None:
                say("  WARNING: %s dispatch record '%s' could not be read, so a dispatch there may never have been closed."
                    % (name, record), act=True, kind="dispatch-unreadable")
                continue
            say("  WARNING: %s dispatch '%s' opened %s was never closed: run dispatch-close with that name, or what the "
                "helper wrote is never compared." % (s(prop(held, "phase", name)), s(prop(held, "name", "?")),
                                                     stamps.local(prop(held, "openedAt"))),
                act=True, kind="dispatch-unclosed")
