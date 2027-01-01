"""Whether work here has reached the remote, and whether this copy lacks what others pushed.

Read from 'git ls-remote' and never from refs/remotes/origin: that ref is a cache, and can say
"nothing to push" while the remote is behind. A project with no git, no origin, no commits or a
detached HEAD is silent, each being ordinary. The one failure that must be heard is a remote that
is configured and could not be read.
"""
import re
import types

from . import shared
from .out import report, say
from .proc import blocked_message, git, outward_blocked
from .psrules import blank, eq, lower, match, net, prop, s, trim, truth

PATCH_RULE = "progress/**/*.patch -text"

# The reading a shared project takes at the top of 'status', kept for the line at the bottom.
_taken = {}


def _reading():
    return types.SimpleNamespace(lines=[], not_pulled=None, behind=0, not_checked=None)


def _has_origin(root):
    return git(root, "config", "--get", "remote.origin.url").code == 0


def read_unpushed(project, config, is_shared):
    """One local call says whether this is a repo, with commits, on a branch; then one ls-remote."""
    out = _reading()
    if not truth(prop(config, "git", False)):
        return out
    root = project.root
    head = git(root, "rev-parse", "HEAD", "--symbolic-full-name", "HEAD")
    if head.not_found:
        out.lines.append("  git NOT FOUND on PATH, so whether this project's commits have reached the remote 'origin' was "
                         "NOT checked. Install Git for Windows, or put git on PATH.")
        out.not_checked = "git not found"
        return out
    if head.code != 0:
        return out
    found = [trim(line) for line in head.output if not blank(line)]
    if len(found) < 2:
        return out
    local, ref = found[0], found[1]
    if not lower(ref).startswith("refs/heads/"):
        if is_shared and _has_origin(root):
            out.not_checked = "a detached HEAD has no branch to compare"
        return out
    branch = ref[len("refs/heads/"):]

    blocked = outward_blocked()
    if blocked is not None:
        out.lines.append("  " + blocked_message(blocked, ["git -C %s ls-remote origin %s" % (root, ref)],
                                                "No reading of the remote was attempted, so this says NOTHING about "
                                                "whether local commits have been pushed."))
        if is_shared and _has_origin(root):
            out.not_checked = blocked
        return out

    # A remote that wants credentials fails instead of waiting on a prompt nobody is watching.
    report.remote_read = True
    listed = git(root, "ls-remote", "origin", ref, extra_env={"GIT_TERMINAL_PROMPT": "0"})
    if listed.code != 0:
        if not _has_origin(root):
            return out
        out.lines.append("  COULD NOT REACH the remote 'origin' (git ls-remote exit %d). This says NOTHING about whether "
                         "local commits have been pushed - it is not a clean reading." % listed.code)
        out.not_checked = "the remote 'origin' could not be reached"
        return out
    # A branch the remote lacks is exit 0 with nothing printed.
    remote = "" if blank(listed.text) else re.split(net(r"\s+"), trim(listed.text))[0]
    if remote == "":
        count = git(root, "rev-list", "--count", "HEAD")
        out.lines.append("  branch '%s' is NOT on the remote 'origin': all %s local commit(s) on it exist only on this "
                         "machine." % (branch, trim(count.text) if count.code == 0 else "an unknown number of"))
        return out
    if eq(remote, local):
        return out
    _compare(root, branch, remote, is_shared, out)
    return out


def _number(text):
    text = trim(text)
    return int(text) if re.match(r"^[+-]?[0-9]+$", text) else 0


def _compare(root, branch, remote, is_shared, out):
    short = remote[:7]
    count = git(root, "rev-list", "--count", remote + "..HEAD")
    if count.code != 0:
        # The remote's commit is not in this clone; a shared project says so at the top.
        if is_shared:
            out.not_pulled = "%s on '%s'" % (short, branch)
        else:
            out.lines.append("  the remote 'origin' holds %s on '%s', which is not in this clone, so the unpushed count "
                             "could not be computed. Fetch, then re-run." % (short, branch))
        return
    ahead = _number(count.text)
    if ahead > 0:
        out.lines.append("  %d commit(s) on '%s' have NOT reached the remote 'origin' (%s..HEAD), read live from git "
                         "ls-remote. They exist only on this machine." % (ahead, branch, short))
    if is_shared:
        behind = git(root, "rev-list", "--count", "HEAD.." + remote)
        if behind.code == 0:
            out.behind = _number(behind.text)


def say_unpushed(project, config):
    """The commits that have never left this machine, near the end of 'status'."""
    if report.on and not report.remote:
        return
    reading = _taken.get(project.slug) or read_unpushed(project, config, False)
    for line in reading.lines:
        say(line, act=True, kind="unpushed-reading")


def say_copy(project, config):
    """The top of 'status' in a shared project: what this copy may lack, and what is not committed."""
    reading = _reading() if report.on and not report.remote else read_unpushed(project, config, True)
    _taken[project.slug] = reading
    if reading.not_pulled:
        say("  WARNING: the remote 'origin' holds work this copy has not pulled (%s). Pull before acting on what follows."
            % reading.not_pulled, act=True, kind="remote-not-pulled")
    if reading.behind > 0:
        say("  WARNING: this copy is %d commit(s) behind 'origin'. Pull before acting on what follows." % reading.behind,
            act=True, kind="remote-behind")
    if reading.not_checked:
        say("  WARNING: whether this copy is behind 'origin' was NOT checked (%s), so what follows may lack others' pushed "
            "work." % reading.not_checked, act=True, kind="remote-not-checked")
    if not truth(prop(config, "git", False)):
        return
    listed = git(project.root, "status", "--porcelain", "--untracked-files=all", "--", "progress", split=True)
    if listed.not_found:
        say("  WARNING: whether progress files here are committed was NOT checked (git not found).", act=True,
            kind="progress-uncommitted-unchecked")
        return
    if listed.code != 0:
        return
    # A subfolder of a phase's artifacts can only hold scratch, so its files are not counted.
    waiting = [line for line in listed.output if not blank(line)
               and not match(r"^progress/phases/[^/]+/artifacts/[^/]+/", line[3:].strip('"'))]
    if waiting:
        say("  WARNING: %d progress file(s) written here are not committed, so nobody else can see them." % len(waiting),
            act=True, kind="progress-uncommitted")


def patch_rule_lines(project):
    """The warning where git would store a committed patch as text and strip its carriage returns."""
    probe = "progress/phases/W1.1/artifacts/changes-repo.patch"
    answer = git(project.root, "check-attr", "text", "--", probe, split=True)
    if answer.not_found or answer.code != 0:
        return []
    first = next((line for line in answer.output if not blank(line)), "")
    found = match(r": text: (\S+)\s*$", first)
    if not found or eq(found.group(1), "unset"):
        return []
    return ["git would store this project's committed patches as text: 'git check-attr text' reads '%s' for %s, so where "
            "core.autocrlf is on a patch is committed with its carriage returns stripped. Add this line to the "
            ".gitattributes in the project's top folder: %s" % (found.group(1), probe, PATCH_RULE)]


def computer_name_lines(slug):
    """A person file that lists a machine by its computer name. The name itself is never printed."""
    out = []
    for person in shared.people_by_id(slug):
        named = [m for m in shared.machines(person) if not re.search(r"^m-[0-9a-f]{8}$", s(m))]
        if named:
            out.append("  WARNING: person %s (%s) lists %d machine(s) by computer name, not by machine code. The next write "
                       "from such a machine with this keel replaces its entry with its code; a keel older than this one "
                       "recognises and writes computer names, so update keel there."
                       % (s(prop(person, "id", "?")), s(prop(person, "name", "?")), len(named)))
    return out
