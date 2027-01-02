"""What the suites of keel's state tool share: a scratch world, fakes of gh and git, writers, and the rows.

A suite declares its rows, a list of names. Its scenario runs once and records a result for each; every name is one
test, so the log names it and the count of tests is the count of rows. A declared row that was never recorded fails,
and so does one recorded without being declared.

Nothing here may reach a real project or GitHub. A suite starts only where its scratch folder resolves inside the
system's temp folder. Each child gets the scratch home as its user folder, a fake gh first on its path, and
KEEL_OUTWARD=block unless the row is about the block. A suite whose fake gh was called fails.

KEEL_TEST_WRAPPERS names another copy of the 'wrappers' folder to test, in the plugin's own layout.
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import traceback
import types
import unittest
import uuid

sys.dont_write_bytecode = True

WINDOWS = os.name == "nt"
LINUX = sys.platform.startswith("linux")
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WRAPPERS = os.path.realpath(os.environ.get("KEEL_TEST_WRAPPERS") or os.path.join(
    REPO, "plugins", "keel-workflow", "skills", "keel-orchestrator", "wrappers"))
# Not a virtual environment's own python: on Windows that one is a second process in front of the real one, and a
# row that kills a writer would kill the wrong process.
PYTHON = getattr(sys, "_base_executable", None) or sys.executable
LOCK_WAIT = 10  # seconds, as the tool's own refusal states
CHILD_LIMIT = 120

# The time of day in nanoseconds, the same in every process. Python 3.9 has no clock on Windows that is both that and
# fine: its time_ns moves in steps of a sixtieth of a second there, and its perf_counter starts anew in each process.
_CLOCK = """import os, time
if os.name == "nt":
    import ctypes
    def now():
        held = ctypes.c_ulonglong()
        ctypes.windll.kernel32.GetSystemTimePreciseAsFileTime(ctypes.byref(held))
        return held.value * 100
else:
    now = time.time_ns
"""
exec(_CLOCK)  # gives now()

# Runs one command in this process at the moment it is given, so that two of them start together.
_WRITER = _CLOCK + """import sys
sys.path.insert(0, sys.argv.pop(1))
from keel_state.cli import main
print("READY", flush=True)
at = int(sys.stdin.readline())
while now() < at:
    pass
start = now()
code = main(sys.argv[1:])
print("WRITER code=%d start=%d end=%d" % (code, start, now()), flush=True)
"""

_FAKE_GH = """import sys
with open(%r, "a", encoding="utf-8") as log:
    log.write(" ".join(sys.argv[1:]) + "\\n")
sys.stderr.write("fake gh: these suites never call GitHub\\n")
sys.exit(7)
"""

# Says that it was reached, waits to be let go, and fails. Every later call fails at once.
_PAUSING_GIT = """import os, sys, time
here = os.path.dirname(os.path.abspath(__file__))
try:
    os.close(os.open(os.path.join(here, "paused.flag"), os.O_CREAT | os.O_EXCL))
except FileExistsError:
    sys.exit(1)
end = time.time() + 60
while not os.path.exists(os.path.join(here, "go.flag")) and time.time() < end:
    time.sleep(0.02)
sys.exit(1)
"""


# ------------------------------------------------------------------------ rows --

class Suite(unittest.TestCase):
    """One scenario, run once. A subclass gives ROWS, and SKIP for the rows a system cannot run, with the reason."""

    ROWS = ()
    SKIP = {}
    world = None

    @classmethod
    def scenario(cls):
        raise NotImplementedError

    @classmethod
    def record(cls, name, passed, info=""):
        """info: a measurement, printed in the log, or a finished command, printed only where the row fails."""
        if name not in cls.ROWS:
            raise AssertionError("row %s is not declared" % name)
        if name in cls.results:
            raise AssertionError("row %s was recorded twice" % name)
        cls.results[name] = (bool(passed), info)

    @classmethod
    def setUpClass(cls):
        cls.results, cls.stopped = {}, None
        cls.world = World()
        try:
            cls.scenario()
        except Exception:  # the rows already recorded keep their results, the others say why they have none
            cls.stopped = traceback.format_exc()

    @classmethod
    def tearDownClass(cls):
        called = cls.world.gh_calls()
        cls.world.remove()
        if called:
            raise AssertionError("gh was called: %s" % " || ".join(called))

    def shortDescription(self):
        info = self.results.get(self._testMethodName[len("test_"):], (None, None))[1]
        return info if isinstance(info, str) and info else None


def rows(cls):
    """Makes each declared row of a suite a test of its own."""
    if len(set(cls.ROWS)) != len(cls.ROWS):
        raise AssertionError("a row is declared twice")
    for name in cls.ROWS:
        def test(self, name=name):
            if name in self.SKIP:
                self.skipTest(self.SKIP[name])
            if name not in self.results:
                self.fail("this row was not reached. %s" % (self.stopped or "The scenario never recorded it."))
            passed, info = self.results[name]
            self.assertTrue(passed, info if isinstance(info, str) else brief(info))
        setattr(cls, "test_" + name, test)
    return cls


def brief(done):
    return "exit %d; printed: [%s]" % (done.code, done.text)


def main():
    unittest.main(verbosity=2)


# ------------------------------------------------------------------- the world --

class World:
    """A scratch folder, and every command run in it."""

    def __init__(self):
        if not os.path.isfile(os.path.join(WRAPPERS, "keel_state", "main.py")):
            raise AssertionError("no keel_state/main.py in the wrappers folder under test")
        temp = os.path.realpath(tempfile.gettempdir())
        # realpath: the temp folder can be given in a short form on Windows and through a link on macOS.
        self.base = os.path.realpath(tempfile.mkdtemp(prefix="keel-suite-", dir=temp))
        if os.path.dirname(self.base) != temp:
            raise AssertionError("refusing to run: the scratch folder does not resolve inside the temp folder")
        self.home = self.folder("home")
        self.gh_log = os.path.join(self.base, "fake-gh.log")
        self.fakes = self.fake("fake-gh", "gh", _FAKE_GH % self.gh_log)
        write(os.path.join(self.base, "gitconfig"), "[user]\n\tname = Suite Person\n\temail = suite@example.invalid\n"
              "[core]\n\tautocrlf = false\n[init]\n\tdefaultBranch = main\n")
        drop = re.compile(r"^(GIT_|KEEL_|PYTHON|GH_|GITHUB_TOKEN$|PSMODULEPATH$|XDG_)", re.IGNORECASE)
        self.clean = {name: value for name, value in os.environ.items() if not drop.match(name)}
        self.clean.update({
            "TEMP": self.base, "TMP": self.base, "TMPDIR": self.base, "COMPUTERNAME": "KEEL-SUITE",
            "LOCALAPPDATA": self.folder("appdata", "local"), "APPDATA": self.folder("appdata", "roaming"),
            "GH_CONFIG_DIR": self.folder("gh-config"), "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": os.path.join(self.base, "gitconfig")})

    def remove(self):
        for _ in range(20):  # a program that was just stopped can hold a file a moment longer
            shutil.rmtree(self.base, ignore_errors=True)
            if not os.path.exists(self.base):
                return
            time.sleep(0.25)

    def folder(self, *names):
        made = os.path.join(self.base, *names)
        os.makedirs(made, exist_ok=True)
        return made

    def fake(self, folder, name, program):
        """A folder holding a program of this name, for the front of a path."""
        made = self.folder(folder)
        write(os.path.join(made, name + "-fake.py"), program)
        if WINDOWS:
            write(os.path.join(made, name + ".cmd"), '@"%s" -I -S "%%~dp0%s-fake.py" %%*\r\n' % (PYTHON, name))
        else:
            path = os.path.join(made, name)
            write(path, '#!/bin/sh\nexec "%s" -I -S "%s-fake.py" "$@"\n' % (PYTHON, path))
            os.chmod(path, 0o755)
        return made

    def gh_calls(self):
        return read(self.gh_log).splitlines() if os.path.exists(self.gh_log) else []

    def env(self, home=None, outward="block", path=None, first=None, more=None):
        """A child's environment. path: the whole path in place of the usual one. first: a folder in front of it."""
        home = home or self.home
        out = dict(self.clean, USERPROFILE=home, HOME=home)
        if outward:
            out["KEEL_OUTWARD"] = outward
        out["PATH"] = self.fakes + os.pathsep + self.clean.get("PATH", "") if path is None else path
        if first:
            out["PATH"] = first + os.pathsep + out["PATH"]
        out.update(more or {})
        return out

    def python(self, *args):
        return [PYTHON, "-I", "-S", "-X", "pycache_prefix=" + os.path.join(self.base, "pycache")] + list(args)

    def keel(self, *args, wrappers=None, **around):
        """One command of the tool under test."""
        return run(self.python(os.path.join(wrappers or WRAPPERS, "keel_state", "main.py"), *args), self.env(**around),
                   self.base)

    def must(self, *args, **around):
        """A step of a fixture: a refusal stops the scenario."""
        done = self.keel(*args, **around)
        if done.code != 0:
            raise AssertionError("fixture step '%s' failed: %s" % (" ".join(args), brief(done)))
        return done

    def git(self, folder, *args):
        done = run(["git", "-C", folder] + list(args), self.env(), self.base)
        if done.code != 0:
            raise AssertionError("git %s failed: %s" % (" ".join(args), brief(done)))
        return done

    def repo(self, folder):
        os.makedirs(folder, exist_ok=True)
        self.git(folder, "init", "-q")
        self.git(folder, "checkout", "-q", "-B", "main")
        return folder

    def commit(self, folder, *paths):
        self.git(folder, "add", *(("--",) + paths if paths else ("-A",)))
        self.git(folder, "commit", "-q", "-m", "fixture")

    def writer(self, *args, wrappers=None, **around):
        return Writer(self.python("-c", _WRITER, wrappers or WRAPPERS, *args), self.env(**around), self.base)

    def pausing_git(self):
        return Pause(self.fake("fake-git-" + uuid.uuid4().hex[:8], "git", _PAUSING_GIT))

    def altered(self, name, *edits):
        """A copy of the plugin with each (file of keel_state, text, text in its place) applied; its wrappers folder."""
        return alter(WRAPPERS, self.folder("altered", name), edits)


def alter(wrappers, folder, edits):
    """Copies the plugin that holds a wrappers folder and edits it. Each text must be there exactly once."""
    plugin = os.path.dirname(os.path.dirname(os.path.dirname(wrappers)))
    copy = os.path.join(folder, os.path.basename(plugin))
    shutil.copytree(plugin, copy, ignore=shutil.ignore_patterns("__pycache__"))
    out = os.path.join(copy, os.path.relpath(wrappers, plugin))
    for name, find, put in edits:
        path = os.path.join(out, *name.split("/"))
        with open(path, encoding="utf-8", newline="") as file:
            text = file.read()
        if text.count(find) != 1:
            raise AssertionError("the text to edit in %s is there %d time(s), not once" % (name, text.count(find)))
        with open(path, "w", encoding="utf-8", newline="") as file:
            file.write(text.replace(find, put))
    return out


def run(command, env, folder):
    done = subprocess.run(command, env=env, cwd=folder, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, timeout=CHILD_LIMIT, check=False)
    return types.SimpleNamespace(code=done.returncode, text=_text(done.stdout))


def _text(data):
    return data.decode("utf-8", "replace").replace("\r\n", "\n")


# --------------------------------------------------------------------- writers --

class Writer:
    """One command in a process that is ready to run it and waits for the word."""

    def __init__(self, command, env, folder):
        self.process = subprocess.Popen(command, env=env, cwd=folder, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                        stderr=subprocess.STDOUT)

    def ready(self):
        line = self.process.stdout.readline().decode("utf-8", "replace").strip()
        if line != "READY":
            raise AssertionError("a writer did not start: %s" % (line + _text(self.process.communicate()[0])))
        return self

    def go(self, at=0):
        """Starts it at this reading of now(), at once without one."""
        self.process.stdin.write(b"%d\n" % at)
        self.process.stdin.flush()
        return self

    def start(self):
        return self.ready().go()

    def running(self):
        return self.process.poll() is None

    def kill(self):
        """Stops it and lets its pipes go unread: a program it started can hold the other end for longer."""
        self.process.kill()
        self.process.wait(CHILD_LIMIT)
        self.process.stdin.close()
        self.process.stdout.close()

    def done(self):
        text = _text(self.process.communicate(timeout=CHILD_LIMIT)[0])
        found = re.search(r"(?m)^WRITER code=(-?\d+) start=(\d+) end=(\d+)$", text)
        code, start, end = (int(part) for part in found.groups()) if found else (-1, 0, 0)
        return types.SimpleNamespace(code=code, start=start, end=end, text=text)


def overlapped(one, two):
    return one.start < two.end and two.start < one.end


def together(make, rounds=20, more=20, after=None):
    """Rounds of two writers released together. make(round, side) gives a writer; after(round) reads between rounds.

    Rounds that did not overlap are made up for, up to 'more' of them.
    """
    out, count = [], 0
    while count < rounds or (count < rounds + more and sum(overlapped(*pair) for pair in out) < rounds):
        pair = [make(count, side) for side in "AB"]
        for writer in pair:
            writer.ready()
        at = now() + 30_000_000  # time enough for both to have read it
        for writer in pair:
            writer.go(at)
        out.append([writer.done() for writer in pair])
        if after:
            after(count)
        count += 1
    return out


class Pause:
    """A git that stops whoever calls it until release()."""

    def __init__(self, folder):
        self.folder = folder

    def reached(self, seconds=30):
        end = time.time() + seconds
        while not os.path.exists(os.path.join(self.folder, "paused.flag")):
            if time.time() > end:
                raise AssertionError("the writer never reached git")
            time.sleep(0.02)

    def release(self):
        write(os.path.join(self.folder, "go.flag"), "go")


# ------------------------------------------------------------------- the lock --

class HeldLock:
    """The tool's own write lock, held by the suite.

    Its name is worked out here and not asked of the tool: 'keel-write-' and the SHA-256 of the guarded path, whole and
    in lower case. If the two ever differ, the rows that hold it fail, because nobody waits for this one.
    """

    def __init__(self, home, target):
        self.home = home
        self.mark = hashlib.sha256(os.path.abspath(target).lower().encode("utf-8")).hexdigest()

    if WINDOWS:
        def __enter__(self):
            import ctypes
            from ctypes import wintypes
            self.kernel = ctypes.WinDLL("kernel32", use_last_error=True)
            self.kernel.CreateMutexW.argtypes = [ctypes.c_void_p, wintypes.BOOL, wintypes.LPCWSTR]
            self.kernel.CreateMutexW.restype = wintypes.HANDLE
            for name in ("ReleaseMutex", "CloseHandle"):
                getattr(self.kernel, name).argtypes = [wintypes.HANDLE]
            self.kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
            self.handle = self.kernel.CreateMutexW(None, False, "Global\\keel-write-" + self.mark)
            if not self.handle or self.kernel.WaitForSingleObject(self.handle, 0) not in (0, 0x80):
                raise AssertionError("the suite could not take the lock itself")
            return self

        def __exit__(self, *_):
            self.kernel.ReleaseMutex(self.handle)
            self.kernel.CloseHandle(self.handle)
    else:
        def __enter__(self):
            import fcntl
            folder = os.path.join(self.home, ".keel", "locks")
            os.makedirs(folder, exist_ok=True)
            self.handle = os.open(os.path.join(folder, self.mark + ".lock"), os.O_RDWR | os.O_CREAT, 0o600)
            fcntl.flock(self.handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
            return self

        def __exit__(self, *_):
            os.close(self.handle)


# ----------------------------------------------------------------------- files --

def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as file:
        file.write(text.encode("utf-8"))


def read(path):
    with open(path, encoding="utf-8-sig", newline="") as file:
        return file.read()


def read_json(path):
    return json.loads(read(path))


def change_json(path, **fields):
    """Sets fields no verb can set without reaching GitHub, or that no verb sets at all."""
    held = read_json(path)
    held.update(fields)
    write(path, json.dumps(held, indent=4))


def listed(folder, ending=".json"):
    return sorted(name for name in os.listdir(folder) if name.endswith(ending)) if os.path.isdir(folder) else []


def file_hash(path):
    """A file's hash, '' when there is none."""
    if not os.path.isfile(path):
        return ""
    with open(path, "rb") as file:
        return hashlib.sha256(file.read()).hexdigest()


def tree_hash(folder):
    """One hash over every file's place and bytes, '' for a folder that is not there."""
    if not os.path.isdir(folder):
        return ""
    lines = []
    for where, _, names in os.walk(folder):
        for name in names:
            path = os.path.join(where, name)
            lines.append("%s:%s" % (os.path.relpath(path, folder), file_hash(path)))
    return hashlib.sha256("\n".join(sorted(lines)).encode("utf-8")).hexdigest()


def state_folder(home, slug):
    return os.path.join(home, ".keel", "projects", slug)


def has(text, *parts):
    return all(part in text for part in parts)
