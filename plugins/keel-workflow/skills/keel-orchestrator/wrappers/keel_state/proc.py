"""The one place a process starts, and the block on what leaves this machine.

A test run that moves the state home into the temp folder moves the state and nothing else: gh and
the git remote would still be the real ones. So outward calls are refused there, and KEEL_OUTWARD
('allow' or 'block') decides instead where it is set. Each caller asks first and prints its own
message; run() asks again and raises, so that a call added without asking cannot get out. The
exception is a type of its own, so no caller can report it as an exit code of gh.
"""
import os
import re
import subprocess

from .files import utf8
from .out import err, flush
from .paths import HOME
from .psjson import from_utf8
from .psrules import SEP, WINDOWS, PSError, blank, env, env_folder, eq, full, is_file, join, trim

NO_WINDOW_INPUT = subprocess.DEVNULL
_REMOTE_GIT = {"ls-remote", "push", "fetch", "pull", "clone", "submodule", "remote-https", "send-pack"}


class OutwardRefused(Exception):
    """An outward command reached run() while outward acts are blocked."""


class Result:
    def __init__(self, output=(), code=-1, text="", stderr=(), not_found=False):
        self.output, self.code, self.text = list(output), code, text
        self.stderr, self.not_found = list(stderr), not_found


def _block_reason(warn):
    setting = env("KEEL_OUTWARD")
    if not blank(setting):
        setting = trim(setting)
        if eq(setting, "allow"):
            return None
        if eq(setting, "block"):
            return "KEEL_OUTWARD is set to 'block'"
        if warn:
            err("KEEL-STATE: KEEL_OUTWARD='%s' is neither 'allow' nor 'block'; ignoring it and deciding "
                "automatically." % setting)
    temp = env("TEMP") if WINDOWS else (env("TMPDIR") or "/tmp")
    if blank(temp):
        return None  # with no temp folder there is nothing to compare; KEEL_OUTWARD=block still works
    if full(HOME).lower().startswith(full(temp).rstrip("\\/").lower() + SEP):
        return "this run's state home resolves inside the temp directory, so it is treated as a sandboxed run"
    return None


def outward_blocked():
    """Why outward acts are blocked, None when they are not."""
    return _block_reason(True)


def blocked_message(reason, commands, assurance):
    """The refusal, in one wording: the reason, what is not the cause, and what would have run."""
    return ("Outward acts are blocked: %s. %s Would have run: %s. Set KEEL_OUTWARD=allow to permit outward acts from "
            "this state home." % (reason, assurance, ", then ".join(commands)))


def _is_outward(exe, args):
    name = os.path.splitext(os.path.basename(exe))[0].lower()
    if name == "gh":
        return True
    if name != "git":
        return False
    rest = list(args)
    while rest and rest[0].startswith("-"):
        rest = rest[2:] if rest[0] in ("-C", "-c") else rest[1:]
    return bool(rest) and (rest[0] in _REMOTE_GIT or rest[:2] == ["remote", "update"])


def find(name):
    """A command's full path from PATH, None when it is not there. Never the current folder's."""
    if os.path.dirname(name):
        return name if is_file(name) else None
    endings = [""]
    if WINDOWS:
        endings = [e for e in env("PATHEXT").split(";") if e]
        if os.path.splitext(name)[1]:
            endings.insert(0, "")
    for folder in env("PATH").split(os.pathsep):
        folder = trim(folder).strip('"')
        if not folder or not os.path.isabs(folder):
            continue
        for ending in endings:
            path = join(folder, name + ending.lower())
            if is_file(path) and (WINDOWS or os.access(path, os.X_OK)):
                return path
    return None


def find_gh():
    """gh, on PATH or where its installer puts it: it can be installed without being on PATH."""
    found = find("gh")
    if found or not WINDOWS:
        return found
    places = [join(env_folder(base), rest) for base, rest in (
        ("ProgramFiles", "GitHub CLI\\gh.exe"), ("ProgramFiles(x86)", "GitHub CLI\\gh.exe"),
        ("LOCALAPPDATA", "Programs\\GitHub CLI\\gh.exe"))]
    return next((place for place in places if is_file(place)), None)


def _lines(data):
    lines = re.split(r"\r\n|\n|\r", from_utf8(data))
    if lines and lines[-1] == "":
        lines.pop()
    return lines


def run(exe, args, given=None, split=False, extra_env=None):
    """Run a command and return its lines and exit code.

    given: lines for its standard input. split: keep standard error apart, for output read as data;
    otherwise the two arrive together. A tool that is not found is a failed result that says so.
    """
    path = find(exe)
    if path is None:
        missing = exe + " was not found on PATH"
        return Result(text=missing, stderr=[missing], not_found=True)
    if WINDOWS and not env("PATHEXT"):  # PowerShell starts no program then, and says it so
        raise PSError("The variable '$LASTEXITCODE' cannot be retrieved because it has not been set.")
    if _is_outward(path, args):
        reason = _block_reason(False)
        if reason is not None:
            raise OutwardRefused("an outward command was started while outward acts are blocked: %s" % reason)
    flush()
    child_env = dict(os.environ, **extra_env) if extra_env else None
    options = {"input": utf8("".join(line + "\n" for line in given))} if given is not None else {
        "stdin": NO_WINDOW_INPUT}
    done = subprocess.run([path] + list(args), stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE if split else subprocess.STDOUT, env=child_env, check=False, **options)
    output = _lines(done.stdout)
    return Result(output, done.returncode, "\n".join(output), _lines(done.stderr) if split else ())


def git(folder, *args, **options):
    """git -C <folder> <args>."""
    return run("git", ["-C", folder] + list(args), **options)
