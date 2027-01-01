"""The writing cases of compare-state-tools.py: sequences of commands, each run by both tools on copies of its own.

A story is a list of steps. A text is a command line, split as a shell splits it; a function is an edit made to both
copies between two commands, as a person or another program makes one; a Step is a command line with something more.
After each command the exit code, both outputs, every stored file and what a fake gh was sent are compared.

A time made during the run is replaced by the number of the command that made it, and its form is kept: one in UTC, one
with an offset and one with neither stay three things. Two commands never share a second, so a time copied from an
earlier command shows as one. A made person id is replaced, and an entry's number in its file name by its rank.

A fingerprint of a shared project lists the entries made during the run, so its hashes and its order follow from times
and numbers that no two runs share. There each hash is looked up among the files the project has held, the digest is
worked out again from the list, and the list is put in the order of its masked names.
"""
import ctypes
import datetime
import glob
import hashlib
import json
import os
import re
import shlex
import shutil
import stat
import subprocess
import sys
import tempfile

TEN = "W%d" % 10
FAR = "W%d" % 99


class Step:
    """A command line with the folder it runs in, how its errors are compared, its environment, or the exit code
    the old tool must give for the case to test what it is there for. '//' before a folder is that folder on a
    network share."""

    def __init__(self, line, where=None, mode="exact", needs=None, **env):
        self.args = shlex.split(line) if isinstance(line, str) else list(line)
        self.where, self.mode, self.needs, self.env = where, mode, needs, env


class Story:
    world = "full"
    mode = "writing"
    refused = False  # whether every command of it is meant to be refused

    def __init__(self, name, build, where, *steps):
        self.name, self.build, self.where = "writing: " + name, build, where
        self.steps = [step if callable(step) or isinstance(step, Step) else Step(step) for step in steps]


# =================================================================== what a run made ==

_TIME = re.compile(rb"(?<!\d)(\d{4})-(\d\d)-(\d\d)T(\d\d):(\d\d):(\d\d)(Z|[+-]\d\d:\d\d)?")
_COMPACT = re.compile(rb"(?<!\d)(\d{4})(\d\d)(\d\d)T(\d\d)(\d\d)(\d\d)(Z)")
_PERSON = re.compile(rb"\bp-[0-9a-f]{4}\b")
_ENTRY = re.compile(r"^(\d{8}T\d{6}Z-p-[0-9a-f]{4}-)([0-9a-f]{4})\.json$")


class Mask:
    """Replaces what one tool's run made, so that two runs can be compared."""

    def __init__(self, normal):
        self.normal, self.windows, self.blobs, self.people, self.made = normal, [], set(), set(), set()

    def window(self, start, end):
        self.windows.append((int(start), int(end)))

    def files(self, world, made):
        """Take note of the person files that are new: a command made their ids, or the case itself put them there."""
        now = {os.path.basename(path)[:-5].encode() for path in glob.glob(
            os.path.join(glob.escape(world.projects), "*", "progress", "people", "p-*.json"))}
        if made:
            self.made |= now - self.people
        self.people |= now

    def _time(self, found):
        parts, zone = [int(x) for x in found.groups()[:6]], found.group(7)
        try:
            when = datetime.datetime(*parts)
            if zone:
                shift = 0 if zone == b"Z" else (int(zone[1:3]) * 60 + int(zone[4:6])) * (-1 if zone[:1] == b"-" else 1)
                when = when.replace(tzinfo=datetime.timezone(datetime.timedelta(minutes=shift)))
            at = int(when.timestamp())
        except (ValueError, OverflowError, OSError):
            return found.group()
        for number, (start, end) in enumerate(self.windows, 1):
            if start <= at <= end:
                form = "bare" if not zone else "utc" if zone == b"Z" else "offset"
                return b"<made by command %d, %s>" % (number, form.encode())
        return found.group()

    def __call__(self, data):
        data = _COMPACT.sub(self._time, _TIME.sub(self._time, self.normal(data)))
        return _PERSON.sub(lambda m: b"<person>" if m.group() in self.made else m.group(), data)


_LISTED = re.compile(rb'("digest": +")([0-9a-f]{64})(",\r?\n +"files": +\{\r?\n)((?: +"[^\n]*",?\r?\n)+)')
_MADE = re.compile(rb"(<made by command [^>]*>-p-[0-9a-f]{4}-)([0-9a-f]{4})(?=\.json)")


def _blob(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def fingerprint(data, mask):
    """A fingerprint's file lists made comparable, those alone that name an entry this run made."""
    def one(found):
        rows = json.loads(b"{" + found.group(4).strip().rstrip(b",") + b"}")
        if not any(_MADE.search(mask(name.encode("utf-8"))) for name in rows):
            return found.group()
        joined = "\n".join("%s\0%s" % (n, rows[n]) for n in sorted(rows, key=lambda n: n.encode("utf-16-be")))
        right = hashlib.sha256(joined.encode("utf-8")).hexdigest().encode() == found.group(2)
        out, ranks = [], {}
        for name in sorted(rows):
            def ranked(made):
                ranks[made.group(1)] = rank = ranks.get(made.group(1), 0) + 1
                return b"%s#%d" % (made.group(1), rank)
            shown = _MADE.sub(ranked, mask(name.encode("utf-8")))
            out.append(b"%s: %s\n" % (shown, b"a file it held" if rows[name] in mask.blobs else rows[name].encode()))
        return b"".join([found.group(1), b"right" if right else b"wrong", found.group(3)] + sorted(out))

    return _LISTED.sub(one, data)


def stored(world, mask):
    """Every file under the state home and the project folders, by a name with nothing in it that the run made."""
    out = {}
    for top in (world.home, world.projects):
        for folder, folders, names in os.walk(top):
            folders[:] = sorted(f for f in folders if f not in (".git", "AppData"))
            ranks = {}
            for name in sorted(names):
                path = os.path.join(folder, name)
                entry, shown = _ENTRY.match(name), name
                if entry:
                    ranks[entry.group(1)] = rank = ranks.get(entry.group(1), 0) + 1
                    shown = "%s#%d.json" % (entry.group(1), rank)
                key = mask(os.path.relpath(os.path.join(folder, shown), world.root).encode("utf-8")).decode("utf-8")
                while key in out:
                    key += "+"
                with open(path, "rb") as handle:
                    data = handle.read()
                if top == world.projects:
                    mask.blobs.add(_blob(data))
                out[key] = data
                if os.sep + "artifacts" + os.sep in path:
                    out[key + " (its time)"] = b"%d" % (os.stat(path).st_mtime_ns // 1000000000)
            if not folders and not names:
                out[mask(os.path.relpath(folder, world.root).encode("utf-8")).decode("utf-8") + " (a folder)"] = b""
    return {key: mask(fingerprint(data, mask)) for key, data in out.items()}


def moved(old, new):
    """What differs between two readings of the stored files, a line of each file shown."""
    out = []
    for name in sorted(old.keys() | new.keys()):
        a, b = old.get(name), new.get(name)
        if a == b:
            continue
        if a is None or b is None:
            out.append("stored: %s is there on the %s side alone" % (name, "new" if a is None else "old"))
            continue
        rows = [pair for pair in zip(a.split(b"\n"), b.split(b"\n")) if pair[0] != pair[1]][:2]
        out.append("stored: %s: %s" % (name, rows or "one is longer: %d and %d bytes" % (len(a), len(b))))
    return out


# ========================================================================= the worlds ==

def make_worlds(kit):
    """The project folders the stories start from, built with the comparison script's own fixture functions."""
    w = kit

    def one(world, **more):
        """A project on this machine alone, in git, with a second repo it does not own."""
        world.config("one", repos={"here": {"path": ".", "branch": "main", "external": False, "note": None},
                                   "lib": {"path": "../lib", "branch": "main", "external": True, "note": None}}, **more)
        w.write(os.path.join(world.folder("lib"), "a.txt"), "a\n")
        world.repo("lib", "none")
        w.write(os.path.join(world.folder("one"), "src", "a.txt"), "one\n")
        w.write(os.path.join(world.folder("one"), "src", "b.txt"), "two\n")
        w.write(os.path.join(world.folder("one"), ".gitignore"), "ignored/\n")
        world.repo("one", "none")
        world.state("one", goals=[
            {"id": "G1", "text": "Claimed", "status": "OPEN", "created": "2026-01-01T09:00:00"},
            {"id": "G2", "text": "Later", "status": "UNADDRESSED", "statusReason": "not yet",
            "created": "2026-01-01T09:00:01"},
            {"id": "G3", "text": "Free \u2014 caf\u00e9", "status": "OPEN", "created": "2026-01-01T09:00:02-05:00"}],
            nodes=[w.node("E1", "epic"), w.node("E2", "epic", "E1"), w.node("W1", parent="E2", goals=["G1"]),
                   w.node("W2", parent="E1", goals=["G1"]), w.node("W3", kind="planning"),
                   w.node("W4", goals=["G1"], needs=[w.need("W1")]),
                   w.node("W5", status="ABANDONED", abandonedReason="no", abandonedAt="2026-01-09T09:00:00", goals=["G1"])],
            phases=[w.phase("W1.1", 1), w.phase("W1.2", 2, repos=["here", "lib"]), w.phase("W1.3", 3, "implementing"),
                    w.phase("W1.4", 4, actor="self", needs=[w.need("W1.1")]),
                    w.phase("W1.5", 5, "waiting", waitingOn="Ana", reviewOn="2026-02-01",
                            gates={"ground": w.gate("DONE"), "plan": w.gate("REJECTED", "2026-01-13T10:00:00Z")}),
                    w.phase("W1.6", 6, "verifying", iterations=3, friction=[
                        {"kind": "rework", "detail": "iteration 2 triggered by plan: two", "at": "2026-01-11T09:00:00"},
                        {"kind": "rework", "detail": "iteration 1 triggered by plan: one", "at": "2026-01-10T09:00:00"},
                        {"kind": "gap", "detail": "iteration 9 triggered by none", "at": "2026-01-10T09:00:00"}]),
                    w.phase("W2.1", 1, "delivered"), w.phase("W3.1", 1, kind="plan"), w.phase("W4.1", 1, promptPath="x.md"),
                    w.phase("W4.2", 2)])

    def ordered(world):
        world.config("ord", git=False)
        world.state("ord", goals=[{"id": "G1", "text": "g", "status": "OPEN", "created": "2026-01-01T09:00:00"}], nodes=[
            w.node("E1", "epic"), w.node("E2", "epic", "E1"), w.node("E3", "epic"), w.node("W1", parent="E1", order=1,
            goals=["G1"]),
            w.node("W2", parent="E2", order=2, goals=["G1"]), w.node("W3", order=3, goals=["G1"]),
            w.node("W4", parent="E1", order=4.5, goals=["G1"]), w.node("W5", status="DELIVERED", order=5),
            w.node("W6", parent="E3", goals=["G1"])],
            phases=[w.phase("W1.1", 1), w.phase("W3.1", 1), w.phase("W3.2", 2, order=6), w.phase("W5.1", 1, "delivered")])

    def quiet(world):
        """Quarantine on, no git, and a docs root."""
        world.config("quiet", git=False, quarantine=True, docs="docs")
        world.state("quiet", nodes=[w.node("W1")], phases=[w.phase("W1.1", 1), w.phase("W1.2", 2, "recording")])
        world.config("beta", git=False)
        world.state("beta", nodes=[w.node("W2"), w.node("W3", status="ABANDONED")],
                    phases=[w.phase("W2.1"), w.phase("W2.2", 2, "abandoned"),
                            w.phase("W2.3", 3, "handed-over", handedOverTo="W2.3b"), w.phase("W3.1")])

    def bare(world):
        """Folders with no project in them, one inside a project, and a project with nothing planned."""
        for name in ("fresh", "New Thing", "caf\u00e9"):
            w.write(os.path.join(world.folder(name), "a.txt"), "a\n")
        world.config("held", git=False)
        w.write(os.path.join(world.folder("held"), "inner", "a.txt"), "a\n")
        world.config("start", git=False)
        world.state("start", goals=[{"id": "G1", "text": "g", "status": "OPEN", "created": "2026-01-01T09:00:00"}])
        w.write(os.path.join(world.folder("start"), "sub", "a.txt"), "a\n")

    def known(world):
        """This machine has the code the shared projects list it by: without one, every write there is refused."""
        w.write(os.path.join(world.keel, "machine-code.txt"), w.MACHINE)

    def team(world):
        known(world)
        w.add_team(world)

    def team_order(world):
        known(world)
        w.add_team_ordered(world)

    def people(world):
        """Shared projects this machine is in by its computer name, not in at all, and in twice."""
        def made(name, some):
            world.config(name, progress="repo")
            t = w.Shared(world, name, people=some)
            t.goal("G1")
            t.node("W1", goals=["G1"])
            t.phase("W1.1", 1)
            world.repo(name, "none")

        made("renamed", [("p-0001", "Me Myself", ["m-22222222", w.COMPUTER, "m-22222222"]),
        ("p-0002", "Ana", ["m-33333333"])])
        made("stranger", [("p-0002", "Ana", ["m-22222222"]), ("p-0003", "Bo", [])])
        made("double", [("p-0001", "Me", [w.MACHINE]), ("p-0002", "Ana", [w.MACHINE, "m-22222222"])])

    def people_known(world):
        known(world)
        people(world)

    def stores(world):
        """The signal and item stores, with a project for each signal to be judged from."""
        quiet(world)
        one(world)
        w.add_stores(world)

    return {f.__name__: f for f in (one, ordered, quiet, bare, team, team_order, people, people_known, stores)}


# ======================================================================== the edits ==

def put(path, text):
    """Write a file under the project folders."""
    def edit(world):
        world.put(os.path.join(world.projects, *path.split("/")), text)
    return edit


def artifact(project, phase, name, text, shared=False):
    def edit(world):
        base = (os.path.join(world.folder(project), "progress", "phases", phase, "artifacts") if shared
                else os.path.join(world.keel, "projects", project, "phases", phase))
        world.put(os.path.join(base, name), text)
    return edit


def drop(path):
    def edit(world):
        os.remove(os.path.join(world.projects, *path.split("/")))
    return edit


def recased(was, now, text):
    """Rename a file in letter case alone, and write it anew. Both paths start from the world's own folder."""
    def edit(world):
        old, new = (os.path.join(world.root, *path.split("/")) for path in (was, now))
        os.rename(old, new + ".moved")
        os.rename(new + ".moved", new)
        world.put(new, text)
    return edit


def copied(project, was, now):
    """A copy of a progress file beside it, as Explorer leaves one."""
    def edit(world):
        folder = os.path.join(world.folder(project), "progress")
        shutil.copy(os.path.join(folder, *was.split("/")), os.path.join(folder, *now.split("/")))
    return edit


def git(project, *args):
    def edit(world):
        world.git(world.folder(project), *args)
    return edit


def change_state(project, change):
    """Edit the stored state of a project, as an older keel could have left it."""
    def edit(world):
        path = os.path.join(world.keel, "projects", project, "state.json")
        with open(path, encoding="utf-8-sig") as handle:
            held = json.load(handle)
        change(held)
        world.put(path, json.dumps(held, indent=2, ensure_ascii=False))
    return edit


# Holds the lock of a stored file, by the name the old tool gives it, until its input closes.
_HOLD = """
$path = [IO.Path]::GetFullPath($env:KEEL_HELD).ToLowerInvariant()
$sum = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($path))
$lock = New-Object Threading.Mutex($false, ('Global\\keel-write-' + (-join ($sum | ForEach-Object { $_.ToString('x2') }))))
[void]$lock.WaitOne()
[Console]::Out.WriteLine('held')
[void][Console]::In.ReadLine()
$lock.ReleaseMutex()
"""


def held(project, *steps):
    """The steps, run while another program holds the project's lock."""
    holders = []

    def take(world):
        env = dict(os.environ, KEEL_HELD=os.path.join(world.keel, "projects", project, "state.json"))
        holders.append(subprocess.Popen(["powershell.exe", "-NoProfile", "-Command", _HOLD], env=env, text=True,
                                        stdin=subprocess.PIPE, stdout=subprocess.PIPE))
        if holders[-1].stdout.readline().strip() != "held":
            raise SystemExit("the lock could not be held")

    def let_go(_world):
        if holders:
            holders.pop().communicate("\n")

    let_go.always = True
    return [take, *steps, let_go]


def in_use(path, *steps):
    """The steps, run while another program has a file open for writing. The path starts from the world's own folder."""
    handles = []

    def take(world):
        handles.append(open(os.path.join(world.root, *path.split("/")), "r+b"))

    def let_go(_world):
        if handles:
            handles.pop().close()

    let_go.always = True  # also when the case stops before it, at a difference
    return [take, *steps, let_go]


def read_only(*paths):
    """Mark files read-only, each found by a pattern that starts from the world's own folder."""
    def edit(world):
        for path in paths:
            found = glob.glob(os.path.join(world.root, *path.split("/")))
            if not found:
                raise SystemExit("no file to mark read-only: " + path)
            for one in found:
                os.chmod(one, stat.S_IREAD)
    return edit


def device_named(path):
    """A file by a device's name, which Windows makes only for a path in its longest form."""
    def edit(world):
        with open("\\\\?\\" + os.path.join(world.root, *path.split("/")), "wb") as handle:
            handle.write(b"1\n")
    return edit


def short_names():
    """Whether Windows gives a folder a second name in its short form here; a volume can be set not to."""
    with tempfile.TemporaryDirectory(prefix="keel long name ") as folder:
        room = ctypes.create_unicode_buffer(1024)
        ctypes.windll.kernel32.GetShortPathNameW(folder, room, 1024)
        return "~" in os.path.basename(room.value)


def on_share(path):
    """A folder of this machine as its own network share of the whole drive names it."""
    return "\\\\localhost\\%s$%s" % (path[0], path[2:])


def share_answers():
    """Whether that share can be read; a machine can be set not to have it, and an ordinary user may not read it."""
    return os.path.isdir(on_share(tempfile.gettempdir()))


def long_home(world):
    """Give the state home a long name with a blank in it, so that Windows gives it a short one too."""
    home = os.path.join(world.root, "a long home folder")
    os.rename(world.home, home)
    world.home, world.keel = home, os.path.join(home, ".keel")


def in_state(project, was, now):
    """Replace bytes of a stored state, for what JSON written by Python would not hold."""
    def edit(world):
        path = os.path.join(world.keel, "projects", project, "state.json")
        with open(path, "rb") as handle:
            data = handle.read()
        if data.count(was) != 1:
            raise SystemExit("the text to replace in a stored state is not there once")
        world.put(path, data.replace(was, now))
    return edit


REPORT = "# Report\n\n| Check | Result |\n|---|---|\n| %s-C1 | PASS run-by: helper |\n\nPositive control: seen\n"


def to_verify(project, phase, shared=False, patches=()):
    """The first four gates of a phase, passed."""
    def give(name, text):
        return artifact(project, phase, name, text, shared)

    steps = [give("grounding.md", "Measured: a\r\nNot read: b\r\n"),
         "record-verdict -Phase %s -Gate ground -Verdict DONE" % phase,
             give("investigation.md", "Positive control: c\n"),
             "record-verdict -Phase %s -Gate investigate -Verdict DONE" % phase,
             give("plan.md", "## Changes\n\n- src/a.txt\n"), "record-verdict -Phase %s -Gate plan -Verdict APPROVED" % phase]
    steps += [give(name, "diff\n") for name in patches] or [
        give("act-log.md", "Done by: claude\nDone on: 2026-01-20\nProduced: `src/a.txt`, ignored/x.txt\n")]
    return steps + ["record-verdict -Phase %s -Gate implement -Verdict DONE" % phase]


def record_text(phase, extra=""):
    return "%s delivered. Repo here: commit abc. Repo lib: commit def.\n\nDocs impact: none\nRemaining phases: unchanged\n%s" % (
        phase, extra)


# ====================================================================== the stories ==

def stories(kit):
    """Every story. 'kit' is the comparison script, whose fixture functions and constants they use."""
    sid = kit.sid
    worlds = make_worlds(kit)
    out = []

    def tell(name, world, where, *steps, refused=False):
        flat = []
        for step in steps:
            flat.extend(step if isinstance(step, list) else [step])
        out.append(Story(name, worlds[world], where, *flat))
        out[-1].refused = refused

    for world, where in (("one", "one"), ("team", "team")):
        tell("goals, " + where, world, where,
             "add-goal -Id G9 -Text 'caf\u00e9 <b> & \u201cq\u201d \\ \U0001f600'", "add-goal -Id g9 -Text again",
             "add-goal -Id X -Text t",
             "add-goal -Id G8", "add-goal -Text t", "add-goal -Id g7 -Text low",
             "set-goal-status -Id G9 -Status unaddressed", "set-goal-status -Id G9 -Status unaddressed -Detail 'none yet'",
             "set-goal-status -Id G1 -Status UNADDRESSED -Detail x", "set-goal-status -Id G9 -Status Open -Detail ignored",
             "set-goal-status -Id G9 -Status closed", "set-goal-status -Id G55 -Status OPEN",
             "revise-goal -Id G1 -Text New", "revise-goal -Id G1 -Text New -Detail 'said better'",
             "revise-goal -Id G1 -Text New -Detail again", "revise-goal -Id G1 -Text 'new' -Detail 'letter case'",
             "revise-goal -Id G55 -Text a -Detail b")
        tell("epics, " + where, world, where,
             "add-epic -Id E7 -Title T -Groups 'what it groups'", "add-epic -Id E7 -Title T -Groups g",
             "add-epic -Id W1 -Title T -Groups g",
             "add-epic -Id E8 -Title T -Groups ' t '", "add-epic -Id E8 -Title T -Groups g -Parent W1",
             "add-epic -Id E8 -Title T -Groups g -Parent E99", "add-epic -Id E8 -Title T -Groups g -Goals G1,G55",
             "add-epic -Id E8 -Title T -Groups g -Goals 'G1, G2,,' -Parent e7",
             "add-epic -Id E9 -Title T -Groups g -Parent root",
             "revise-epic -Id E8", "revise-epic -Id E8 -Title U", "revise-epic -Id E8 -Groups u",
             "revise-epic -Id E8 -Goals G1 -Groups h",
             "revise-epic -Id W1 -Title x", "revise-epic -Id E99 -Title x", "revise-epic -Id E1 -Title x",
             "revise-epic -Id E1 -Groups 'other things'", "revise-epic -Id E8 -Title U2 -Goals ,")
        tell("workstreams, " + where, world, where,
             "add-workstream -Id W7 -Title Seven", "add-workstream -Id W7 -Title Seven -Goals G2,G1 -Parent E1",
             "add-workstream -Id W7 -Title Seven -Goals G2", "add-workstream -Id W8 -Title Eight -Kind planning -Goals G1",
             "add-workstream -Id W8 -Title Eight -Kind planning -Express",
             "add-workstream -Id W8 -Title Eight -Kind Planning",
             "add-workstream -Id W9 -Title Nine -Goals G1 -Needs W7,W1.1",
             "add-workstream -Id %s -Title T -Goals G1 -Kind x" % TEN,
             "add-workstream -Id %s -Title T -Goals G1 -Needs W9,%s" % (TEN, FAR),
             "add-workstream -Id %s -Title T -Goals G44" % TEN,
             "add-workstream -Id %s -Title T -Goals G1 -Parent W1" % TEN, "revise-workstream -Id W9",
             "revise-workstream -Id W9 -Title 'Nine again'", "revise-workstream -Id W9 -Needs none",
             "revise-workstream -Id W9 -Needs W7 -Goals G2",
             "revise-workstream -Id W7 -Needs W9", "revise-workstream -Id W8 -Kind delivery",
             "revise-workstream -Id W8 -Kind delivery -Goals G1",
             "revise-workstream -Id W7 -Kind planning", "revise-workstream -Id W9 -Goals ,",
             "revise-workstream -Id W2 -Title x",
             "revise-workstream -Id E1 -Title x", "revise-workstream -Id %s -Title x" % FAR,
             "revise-workstream -Id W1 -Kind planning",
             "close -Ws W1", "close -Ws E1", "close -Ws W9", "close", "abandon -Ws W7", "abandon -Ws W7 -Detail 'not now'",
             "abandon -Ws W7 -Detail again", "abandon -Ws W1 -Detail x", "abandon -Ws W7 -Phase W1.1 -Detail x",
             "revise-workstream -Id W7 -Title x",
             "tree", "goal-coverage")
        tell("phases, " + where, world, where,
             "add-phase -Phase W1.20 -Scope 'a scope' -Actor agent",
             "add-phase -Phase W1.21 -Scope s -Actor agent -RunOrder 21 -Due 2026-05-01 -PromptPath a/b.md",
             "add-phase -Phase W1.21 -Scope s -Actor agent", "add-phase -Phase W1.22 -Scope s -Actor agent -RunOrder 21",
             "add-phase -Phase W1.22 -Scope s -Actor robot", "add-phase -Phase W1.22 -Scope s -Actor agent -Due 2026-13-01",
             "add-phase -Phase W1.22 -Scope s -Actor agent -Due soon",
             "add-phase -Phase W1.22 -Scope s -Actor agent -Repos nope",
             "add-phase -Phase W1.22 -Scope s -Actor SELF -Needs W1.21,W2 -RunOrder 22",
             "add-phase -Phase W1.23 -Scope s -Actor agent -Kind plan",
             "add-phase -Phase W1.23 -Scope s -Actor agent -Kind replan -RunOrder 23",
             "add-phase -Phase W1.24 -Scope s -Actor agent -Kind replan",
             "add-phase -Phase W1.0 -Scope s -Actor agent -Kind replan",
             "add-phase -Phase W1.0 -Scope s -Actor agent -Kind plan -RunOrder 0",
             "add-phase -Phase %s -Scope s -Actor agent" % FAR, "add-phase -Phase %s.1 -Scope s -Actor agent" % FAR,
             "add-phase -Phase W1.25 -Scope s -Actor agent -Owner p-0002",
             "add-phase -Phase W1.26 -Scope s -Actor agent -Owner p-7777",
             "add-phase -Phase W1.27 -Scope s", "revise-phase -Phase W1.21 -Scope other -RunOrder 25 -Due 2026-06-01",
             "revise-phase -Phase W1.21 -Needs none",
             "revise-phase -Phase W1.22 -Needs none", "revise-phase -Phase W1.22 -Needs W1.22",
             "revise-phase -Phase W1.21 -Needs W1.22,W2.1",
             "revise-phase -Phase W1.22 -Needs W1.21", "revise-phase -Phase W1.21 -Owner p-0003",
             "revise-phase -Phase W1.21 -Actor robot",
             "revise-phase -Phase W1.21 -Repos none", "revise-phase -Phase W1.21 -Kind replan",
             "revise-phase -Phase W1.21 -RunOrder 23",
             "revise-phase -Phase W1.21 -PromptPath p.md", "revise-phase -Phase W1.21", "revise-phase -Phase W2.1 -Scope x",
             "revise-phase -Phase W1.21 -Correction c", "revise-phase -Phase W2.1 -Correction 'it was four'",
             "revise-phase -Phase W2.1 -Correction c -Scope d",
             "revise-phase -Phase W2.1 -Correction ''", "abandon -Phase W1.23", "abandon -Phase W1.23 -Detail 'no need'",
             "abandon -Phase W2.1 -Detail x",
             "set-stage -Phase W1.23 -Stage planned", "revise-phase -Phase W1.23 -Kind deliver", "abandon",
             "abandon -Detail x", "status")
        tell("stages, " + where, world, where,
             "set-stage -Phase W1.1 -Stage grounding", "set-stage -Phase W1.1 -Stage waiting",
             "set-stage -Phase W1.1 -Stage nowhere",
             "set-stage -Phase W2.1 -Stage planned", "set-stage -Phase W1.77 -Stage planned",
             "set-stage -Phase w1.1 -Stage Planning",
             "set-waiting -Phase W1.1", "set-waiting -Phase W1.1 -WaitingOn Ana",
             "set-waiting -Phase W1.1 -WaitingOn Ana -ReviewOn x",
             "set-waiting -Phase W1.1 -WaitingOn 'Ana (supplier)' -ReviewOn 2026-05-01", "clear-waiting -Phase W1.1",
             "clear-waiting -Phase W1.1",
             "clear-waiting -Phase W1.5", "set-waiting -Phase W2.1 -WaitingOn a -ReviewOn 2026-05-01",
             "set-waiting -Phase W1.3 -WaitingOn a -ReviewOn 2026-05-01",
             "note-friction -Phase W1.1 -Kind gap -Detail 'one'",
             "note-friction -Phase W2.1 -Kind stale-doc -Detail 'two\r\nlines'",
             "note-friction -Phase W1.1 -Kind bad -Detail x", "note-friction -Phase W1.1 -Kind gap",
             "note-friction -Phase W1.2 -Kind Rework -Detail late",
             "open-question -Phase W1.1 -Question 'Which?'", "open-question -Phase W1.1 -Question 'Which?' -Answer This",
             "open-question -Phase W1.1",
             "lift-cap -Phase W1.1", "lift-cap -Phase W1.1 -Rounds 2", "lift-cap -Phase W1.1 -Rounds 0 -Detail x",
             "lift-cap -Phase W2.1 -Rounds 1 -Detail x",
             ["new-iteration -Phase W1.1 -Trigger verify -Detail 'round %d'" % n for n in (1, 2, 3)],
             "new-iteration -Phase W1.1 -Trigger plan -Detail over", "lift-cap -Phase W1.1 -Rounds 1 -Detail 'go on, once'",
             "new-iteration -Phase W1.1 -Trigger plan -Detail over", "new-iteration -Phase W1.1 -Trigger human -Detail over",
             "new-iteration -Phase W1.1 -Trigger x -Detail y", "new-iteration -Phase W1.1 -Trigger plan",
             "status -Phase W1.1")
        tell("versions and the end, " + where, world, where,
             "ack-keel-version", "ack-keel-version -Detail 'read it'", "ack-keel-version -Detail 'read it'",
             "conclude-project",
             "conclude-project -Reopen", "conclude-project -Detail 'done, all of it'", "status",
             "conclude-project -Reopen -Detail 'more came'",
             "conclude-project -Reopen -Detail 'again'")
        tell("handoffs, " + where, world, where,
             "handoff", "handoff -Next x",
             "handoff -Next 'Run W1.2, the \u00c9pic one: caf\u00e9 & more, a long line that is cut here' -Detail 'two\r\nlines \u201cq\u201d'",
             "handoff -Next '***' -Detail d", "add-goal -Id G9 -Text t", "status", "handoff -Next '***' -Detail e",
             "status -Actionable")
        shared = world == "team"
        tell("a phase through its gates, " + where, world, where,
             *(["add-phase -Phase W1.40 -Scope s -Actor agent -RunOrder 40",
             "add-phase -Phase W1.41 -Scope s -Actor agent -RunOrder 41 -Needs W1.40"]
               + ["record-verdict -Phase W1.40 -Gate ground -Verdict DONE",
               "record-verdict -Phase W1.40 -Gate nowhere -Verdict DONE",
                  "record-verdict -Phase W1.40 -Gate ground -Verdict PASS", "record-verdict -Phase W1.40 -Verdict DONE",
                  artifact(where, "W1.40", "grounding.md", "", shared),
                  "record-verdict -Phase W1.40 -Gate ground -Verdict DONE",
                  artifact(where, "W1.40", "grounding.md", "Measured: a\n", shared),
                  "record-verdict -Phase W1.40 -Gate ground -Verdict DONE",
                  "record-verdict -Phase W1.40 -Gate investigate -Verdict BLOCKED",
                  artifact(where, "W1.40", "plan.md", "Changes: none\n", shared),
                  "record-verdict -Phase W1.40 -Gate plan -Verdict APPROVED",
                  "record-verdict -Phase W1.40 -Gate plan -Verdict REJECTED",
                  "record-verdict -Phase W1.40 -Gate implement -Verdict DONE"]
               + to_verify(where, "W1.40", shared)),
             "record-verdict -Phase W1.40 -Gate verify -Verdict PASS", artifact(where, "W1.40", "verify-report.md",
             "| W1.40-C1 | PASS |\n", shared),
             "record-verdict -Phase W1.40 -Gate verify -Verdict PASS", artifact(where, "W1.40", "verify-report.md",
             REPORT % "W1.40", shared),
             put(where + "/src/a.txt", "changed\n"), put(where + "/ignored/x.txt", "made\n"),
             "record-verdict -Phase W1.40 -Gate verify -Verdict FAIL",
             "record-verdict -Phase W1.40 -Gate Verify -Verdict pass",
             "record-verdict -Phase W1.40 -Gate human -Verdict APPROVED",
             put(where + "/src/a.txt", "changed again\n"), put(where + "/src/caf\u00e9 new.txt", "new\n"),
             put(where + "/ignored/x.txt", "made again\n"),
             "record-verdict -Phase W1.40 -Gate human -Verdict REJECTED",
             "record-verdict -Phase W1.40 -Gate human -Verdict APPROVED",
             "record-verdict -Phase W1.40 -Gate enact -Verdict DONE",
             "record-verdict -Phase W1.40 -Gate enact -Verdict DONE -Reversible none",
             "record-verdict -Phase W1.40 -Gate enact -Verdict DONE -Reversible none -Observable no",
             "record-verdict -Phase W1.40 -Gate enact -Verdict DONE -Reversible most -Observable yes",
             "record-verdict -Phase W1.40 -Gate enact -Verdict DONE -Reversible Full -Observable Yes",
             "record-verdict -Phase W1.40 -Gate enact -Verdict DEFERRED -Reversible none -Observable no",
             artifact(where, "W1.40", "enact-record.md", "Reversible: full\nObservable: yes\n", shared),
             "record-verdict -Phase W1.40 -Gate enact -Verdict DONE -Reversible Full -Observable Yes -Artifact other.md",
             "record-verdict -Phase W1.40 -Gate record -Verdict DONE", artifact(where, "W1.40", "delivery-record.md",
             "w1.40\n", shared),
             "record-verdict -Phase W1.40 -Gate record -Verdict DONE", artifact(where, "W1.40", "delivery-record.md",
             record_text("W1.40"), shared),
             "record-verdict -Phase W1.40 -Gate record -Verdict DONE",
             "record-verdict -Phase W1.40 -Gate human -Verdict APPROVED",
             "set-stage -Phase W1.40 -Stage planned", "status -Phase W1.40", "status")
        tell("a helper sent out, " + where, world, where,
             "dispatch-open -Phase W1.1", "dispatch-open -Phase W1.1 -Name 'advisor 1'",
             "dispatch-open -Phase W1.1 -Name 'advisor 1'",
             "dispatch-close -Phase W1.1 -Name 'advisor 1'", "dispatch-close -Phase W1.1 -Name 'advisor 1'",
             "dispatch-open -Phase W1.1 -Name 'a/b: \u00e9?'",
             put(where + "/src/new.txt", "n\n"), put(where + "/src/a.txt", "moved\n"), artifact(where, "W1.1", "grounding.md",
             "x\n", shared),
             "dispatch-close -Phase W1.1 -Name 'a/b: \u00e9?'", "dispatch-open -Phase W1.1 -Name two",
             git(where, "add", "src"),
             git(where, "commit", "-q", "-m", "theirs", "--", "src"), "dispatch-close -Phase W1.1 -Name two",
             "dispatch-open -Phase W1.1 -Name three",
             put(where + "/src/a.txt", "x\n"), "dispatch-close -Phase W1.1 -Name three",
             "dispatch-close -Phase W1.77 -Name three", "status -Phase W1.1")

    # Which of the two names is told follows the order of all the names listed. In a project that shares its progress some
    # of those are made during the run, and there the old tool does not agree with itself.
    for number, more in enumerate(([], ["a.md", "b.md", "k.md"], ["n%d.md" % n for n in range(9)])):
        kept = "home/.keel/projects/one/phases/W1.1/"
        tell("files renamed in letter case %d" % number, "one", "one",
             *to_verify("one", "W1.1"), artifact("one", "W1.1", "notes.md", "a"),
             *[artifact("one", "W1.1", name, "1") for name in more],
             *[put("one/src/new/" + name, "1") for name in more + ["tool.md"]],
             artifact("one", "W1.1", "verify-report.md", REPORT % "W1.1"),
             "record-verdict -Phase W1.1 -Gate verify -Verdict PASS", "dispatch-open -Phase W1.1 -Name a",
             recased(kept + "notes.md", kept + "Notes.md", "b"),
             recased("p/one/src/new/tool.md", "p/one/src/new/Tool.md", "b"),
             "dispatch-close -Phase W1.1 -Name a", "record-verdict -Phase W1.1 -Gate human -Verdict APPROVED", "status")

    for number, name in enumerate(("G1 - Copy", "G1 (2)", "a")):
        tell("two files of one id %d" % number, "team", "team", copied("team", "goals/G1.json", "goals/%s.json" % name),
             copied("team", "nodes/W1.json", "nodes/%s.json" % name.replace("G", "W")),
             "revise-goal -Id G1 -Text n -Detail d", "note-friction -Phase W1.1 -Kind gap -Detail x",
             "revise-workstream -Id W1 -Title n", "add-goal -Id G9 -Text t", "status")
    for label, given in (("no", None), ("an empty", "")):
        tell(label + " user folder", "one", "one",
             *[Step(line, mode="message", needs=1, USERPROFILE=given) for line in (
                 "init-project -Title t", "add-goal -Id G9 -Text t", "status", "")], refused=True)
    # An empty computer name is not run: PowerShell reads an empty variable as nothing once and as an empty text after.
    tell("no computer name", "stores", "one",
         *[Step(line, COMPUTERNAME=None) for line in (
             "signal -Kind gap -Detail d -Phase W1.1 -Evidence e",
             "signal -Id %s -Detail again -Phase W1.1 -Evidence e" % sid(1), "signals-push -Id %s" % sid(1),
             "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '8'")])

    def stopped(line):
        return Step(line, mode="stored", needs=1)  # PowerShell wraps the path in its message, each copy's at another place

    phase = "home/.keel/projects/one/phases/W1.1/"
    tell("files another program writes", "stores", "one", *to_verify("one", "W1.1"),
         artifact("one", "W1.1", "verify-report.md", REPORT % "W1.1"),
         *in_use(phase + "plan.md", "dispatch-open -Phase W1.1 -Name a", "record-verdict -Phase W1.1 -Gate verify -Verdict PASS",
                 "status"),
         "dispatch-close -Phase W1.1 -Name a",
         *in_use("home/.keel/projects/one/state.json", stopped("add-goal -Id G9 -Text t"), stopped("status")),
         *in_use("p/one/keel.json", stopped("add-repo -Name x -RepoPath ../lib"), stopped("ack-keel-version -Detail d"),
                 "add-goal -Id G9 -Text t", "status"),
         *in_use("home/.keel/signals/%s.json" % sid(1), stopped("signal -Id %s -Detail again -Phase W1.1 -Evidence e" % sid(1)),
                 "signals"))
    tell("progress files another program writes", "team", "team",
         *in_use("p/team/progress/goals/G1.json", "revise-goal -Id G1 -Text n -Detail d", "status"),
         "revise-goal -Id G1 -Text n -Detail d")

    tell("read-only files deleted", "stores", "one",
         "dispatch-open -Phase W1.1 -Name a", read_only(phase + "dispatch/*"), "dispatch-close -Phase W1.1 -Name a", "status",
         "signals-target -Repo octo/private", read_only("home/.keel/signals-target.txt"),
         "signals-target -Clear", "signals-target")
    # Windows before 11 opens the device itself for such a name.
    if sys.getwindowsversion().build >= 22000:
        tell("files by a device's name", "one", "one", *to_verify("one", "W1.1"),
             artifact("one", "W1.1", "verify-report.md", REPORT % "W1.1"), device_named("p/one/src/aux.txt"),
             device_named("p/one/src/com1"), device_named("p/one/src/aux.a.txt"),
             "record-verdict -Phase W1.1 -Gate verify -Verdict PASS", "dispatch-open -Phase W1.1 -Name a",
             "dispatch-close -Phase W1.1 -Name a", "status")
        # The copy stops at the second file, and the first, read-only, goes with the rest of what was written.
        tell("an artifact by a device's name", "one", "one", artifact("one", "W1.1", "a.md", "a\n"), read_only(phase + "a.md"),
             device_named(phase + "aux.txt"), git("one", "config", "user.name", "Me"), stopped("share-progress"), "status")
    tell("a user folder on no drive", "bare", "fresh", Step("init-project -Title t -NoGit", "New Thing"),
         *[Step("init-project -Title t -NoGit", mode="stored", needs=1, USERPROFILE=given)
           for given in ("1:\\nobody", "\"C:\\nobody\"", "ab:\\nobody")])

    def elsewhere(world):
        """A tree read in a folder whose name differs from the project's own in the case of an accented letter."""
        path, = glob.glob(os.path.join(world.keel, "projects", "*", "state.json"))
        with open(path, encoding="utf-8-sig") as handle:
            state = json.load(handle)
        state["phases"][0]["gates"] = {"verify": dict(kit.gate("PASS"), binding={"trees": [
            {"name": name, "dir": os.path.join(world.projects, *folder)} for name, folder in
            (("a", ("CAF\u00c9", "lib")), ("b", ("Caf\u00e9", "lib")), ("c", ("caf\u00e9",)), ("d", ("other",)))]})}
        world.put(path, json.dumps(state, indent=2, ensure_ascii=False))

    def alone(world):
        """An empty folder in git, with no other project beside it."""
        kit.write(os.path.join(world.folder("caf\u00e9"), "a.txt"), "a\n")
        world.repo("caf\u00e9", "none")

    worlds["alone"] = alone
    tell("a tree in a folder of another letter case", "alone", "caf\u00e9", "init-project -Title T",
         "add-goal -Id G1 -Text g", "add-workstream -Id W1 -Title w -Goals G1",
         "add-phase -Phase W1.1 -Scope s -Actor agent -RunOrder 1", elsewhere, git("caf\u00e9", "config", "user.name", "Me"),
         git("caf\u00e9", "add", "-A"), git("caf\u00e9", "commit", "-q", "-m", "all"), "share-progress", "status")

    tell("repos and their patches", "one", "one",
         *to_verify("one", "W1.2", patches=("changes-here.patch",)), artifact("one", "W1.2", "changes-lib.patch", ""),
         "record-verdict -Phase W1.2 -Gate implement -Verdict DONE", artifact("one", "W1.2", "changes-lib.patch", "diff\n"),
         "record-verdict -Phase W1.2 -Gate implement -Verdict DONE", artifact("one", "W1.2", "verify-report.md",
         REPORT % "W1.2"),
         put("lib/a.txt", "b\n"), put("lib/new.txt", "b\n"), "record-verdict -Phase W1.2 -Gate verify -Verdict INCONCLUSIVE",
         drop("lib/new.txt"),
         put("lib/a.txt", "c\n"), "record-verdict -Phase W1.2 -Gate human -Verdict APPROVED",
         git("one", "mv", "src/b.txt", "src/c.txt"),
         "dispatch-open -Phase W1.2 -Name r", git("one", "mv", "src/c.txt", "src/d.txt"),
         "dispatch-close -Phase W1.2 -Name r",
         "record-verdict -Phase W1.2 -Gate enact -Verdict N/A", artifact("one", "W1.2", "delivery-record.md",
         "W1.2 only here\n"),
         "record-verdict -Phase W1.2 -Gate record -Verdict DONE", artifact("one", "W1.2", "delivery-record.md",
         record_text("W1.2")),
         "record-verdict -Phase W1.2 -Gate record -Verdict DONE")
    tell("a phase a person does", "one", "one",
         artifact("one", "W1.4", "act-log.md", "did it\n"), "record-verdict -Phase W1.4 -Gate implement -Verdict DONE",
         artifact("one", "W1.4", "act-log.md", "**Done by:** Ana\n- Done on: today\n"),
         "record-verdict -Phase W1.4 -Gate implement -Verdict DONE",
         "record-verdict -Phase W1.5 -Gate human -Verdict APPROVED", "clear-waiting -Phase W1.5",
         "record-verdict -Phase W5.1 -Gate human -Verdict APPROVED",
         "new-iteration -Phase W1.6 -Trigger plan -Detail 'one more'", "lift-cap -Phase W1.6 -Rounds 2 -Detail 'carry on'",
         "new-iteration -Phase W1.6 -Trigger plan -Detail 'one more'")
    tell("closing what others wait on", "one", "one",
         *["abandon -Phase W1.%d -Detail 'not needed'" % n for n in (1, 2, 3, 4, 5, 6)], "abandon -Ws W1 -Detail x",
         "close -Ws W1", "close -Ws W1",
         "revise-workstream -Id W1 -Needs W2", "revise-workstream -Id W1 -Kind planning",
         "add-phase -Phase W1.9 -Scope late -Actor agent", "close -Ws W2",
         "status", "tree")
    tell("a state edited by hand", "one", "one",
         change_state("one", lambda held: held.pop("goals")), "add-goal -Id G1 -Text t",
         change_state("one", lambda held: held.update(goals=None, extra={"a": [], "b": [None, 1.50, True], "c": {}})),
         "add-goal -Id G1 -Text t",
         change_state("one", lambda held: held["phases"][0].update(friction=None, questions={"question": "q"},
         iterations="2")),
         "note-friction -Phase W1.1 -Kind gap -Detail x", "open-question -Phase W1.1 -Question q",
         "new-iteration -Phase W1.1 -Trigger plan -Detail d",
         change_state("one", lambda held: held["phases"][0].pop("gates")), artifact("one", "W1.1", "grounding.md",
         "## Measured\na\n**Not read:** b\n"),
         "record-verdict -Phase W1.1 -Gate ground -Verdict DONE")

    tell("the first workstream", "bare", "start",
         "add-workstream -Id W1 -Title 'The first' -Goals G1", "add-workstream -Id W2 -Title Second -Goals G1 -Express",
         "add-epic -Id E1 -Title E -Groups g",
         "add-workstream -Id W3 -Title Third -Goals G1 -Parent E1", "add-workstream -Id W4 -Title Fourth -Kind planning",
         "add-workstream -Id W5 -Title Fifth -Goals G1 -Parent E1", "order", "status")
    tell("the order set whole", "ordered", "ord",
         "order -Set W3,W1", "order -Set W3,W3", "order -Set ,", "order -Set W3,W1,W2,W4,W3.2,W6,W1.1", "order -Set W3,W5",
         "order -Set %s" % FAR, "order -Set E1",
         "order -Set E9", "order -Set W3.9", "order -Set W5.1", "order -Set x", "order -Set w3", "order -Set W3 -First",
         "order -Set W3 -Id W3", "order")
    tell("one item moved", "ordered", "ord",
         "order -Id W4 -First", "order -Id W4 -Last", "order -Id W4 -Before W2", "order -Id W4 -After W1",
         "order -Id W4 -After W4",
         *["order -Id %s -After W1" % ("W4" if n % 2 else "W2") for n in range(14)],
         *["order -Id W3 -First", "order -Id W4 -First"] * 4,
         "order -Id W6 -After W3.2", "order -Id W1.1 -Before W3.2", "order -Id W3.2 -Last", "order -Id W5 -First",
         "order -Id W5.1 -First", "order -Id W4 -After W5",
         "order -Id W4 -After %s" % FAR, "order -Id W4", "order -Id W4 -First -Last", "order -First", "order -Id x -First",
         "order -Id %s -First" % FAR, "order -Id W3.8 -First", "order")
    tell("an epic moved", "ordered", "ord",
         "order -Id E1 -Last", "order -Id E1 -First", "order -Id E1 -After W3", "order -Id E1 -Before W2",
         "order -Id E3 -First", "order -Id E9 -First", "order -Id E1 -After E3",
         "add-workstream -Id W7 -Title T -Goals G1 -Parent E1",
         "add-workstream -Id W8 -Title T -Goals G1 -Parent E3 -Express", "order -Id E1 -After W3.2", "order")
    tell("a shared project's order", "team_order", "team-order",
         "order -Id W5 -First", "order -Id W3.1 -After W4", "order -Set W5,W1,W2,W3,W4,W3.1,W5.1",
         "add-workstream -Id W6 -Title T -Goals G1", "close -Ws W1",
         "add-phase -Phase W5.9 -Scope s -Actor agent", "order", "status")

    tell("a new project", "bare", "fresh",
         "init-project", "init-project -Title T -Tracker bad", "init-project -Title 'A \u201cnew\u201d one' -Tracker GitHub",
         "init-project -Title T", "add-goal -Id G1 -Text t",
         "add-repo -Name lib -RepoPath ../held", "add-repo -Name LIB -RepoPath ../held",
         "add-repo -Name in -RepoPath . -Branch main -Detail 'a note'",
         "add-repo -Name 'a b' -RepoPath .", "add-repo -Name gone -RepoPath ../nowhere", "add-repo -Name x",
         "add-repo -RepoPath .",
         Step(["add-repo", "-Name", "abs", "-RepoPath", "{p}\\start"]), "repos", drop("fresh/keel.json"),
              "init-project -Title T")
    tell("projects refused and made", "bare", "New Thing",
         Step("init-project -Title T", "held/inner"), Step("init-project -Title T -Path nowhere"),
              Step("init-project -Title T -Quarantine -NoGit", "caf\u00e9"),
         "init-project -Title T -Path '../New Thing'", "list", Step("add-repo -Name y -RepoPath .", "fresh"))

    tell("work that is quarantined", "quiet", "quiet",
         "signal -Kind gap -Detail d -Phase W1.1 -Evidence 'two\nlines'",
         "signal -Kind gap -Detail d -Phase W1.1 -Evidence " + "x" * 241,
         "signal -Kind gap -Detail d -Phase W1.1 -Evidence 'a path, what it shows'",
         "send -To beta -Title T -Detail 'two\nlines'",
         "send -To beta -Title T -Detail 'a path' -Phase W1.1", "handoff -Next n -Detail d", "status", "share-progress",
         artifact("quiet", "W1.2", "delivery-record.md", "W1.2\n"), "record-verdict -Phase W1.2 -Gate record -Verdict DONE",
         artifact("quiet", "W1.2", "delivery-record.md", "W1.2\n\n## Docs impact\n\nnone\n"),
         "record-verdict -Phase W1.2 -Gate record -Verdict DONE",
         "dispatch-open -Phase W1.1 -Name a", artifact("quiet", "W1.1", "plan.md", "x"), "dispatch-close -Phase W1.1 -Name a")

    bound = to_verify("one", "W1.1") + [artifact("one", "W1.1", "verify-report.md", REPORT % "W1.1"),
    "record-verdict -Phase W1.1 -Gate verify -Verdict PASS",
                                        "record-verdict -Phase W1.1 -Gate human -Verdict APPROVED"]
    settled = [git("one", "add", "-A"), git("one", "commit", "-q", "-m", "all", "--allow-empty")]
    tell("progress shared", "one", "one",
         *bound, "revise-phase -Phase W2.1 -Correction c", "lift-cap -Phase W1.6 -Rounds 1 -Detail w",
         "ack-keel-version -Detail seen", put("one/loose.txt", "x\n"),
         "share-progress", *settled, git("one", "config", "user.name", ""), "share-progress",
         git("one", "config", "user.name", "Me \u00c9"),
         put("one/progress/x.txt", ""), *settled, "share-progress", drop("one/progress/x.txt"), *settled,
         lambda world: os.rmdir(os.path.join(world.folder("one"), "progress")), "share-progress", "share-progress", "status",
         "tree",
         "add-goal -Id G9 -Text after", "set-stage -Phase W1.3 -Stage verifying",
         "record-verdict -Phase W1.1 -Gate enact -Verdict N/A", "join", "list")
    tell("progress shared, with rules for git", "one", "one",
         put("one/.gitattributes", "* text=auto\r\n*.x -text"), git("one", "config", "user.name", "Me"), *settled,
         "share-progress", "status")
    def times(state):
        state["goals"] = [{"id": "G%d" % n, "text": "g", "status": "OPEN", "created": when} for n, when in enumerate((
            "2026-01-05T09:00:00+15:00", "2026-01-05T09:00:00+05:60", "2026-01-05T09:00:00+5:30", "2026-01-05t09:00:00+05:30",
            "2026-01-05T09:00:00z", "2026-01-05T09:00:00.5", "2026-01-05T09:00:00-05:00", "1500-07-01T00:00:00",
            "0001-01-01T00:00:00", "9999-12-31T09:00:00", "x"), 1)]
    tell("times by hand, shared", "one", "one", change_state("one", times), git("one", "config", "user.name", "Me"), *settled,
         "share-progress", "status")
    tell("a project that cannot be shared", "bare", "start", "share-progress", refused=True)

    tell("this machine in a team", "people", "stranger",
         "status", "add-goal -Id G9 -Text t", "join -Clear", "join -As p-0009", "join -As p-0003 -Clear", "join -As p-0003",
         "join", "add-goal -Id G9 -Text t",
         "join -As p-0002", "join -As p-0003 -Clear", git("stranger", "config", "user.name", ""), "join",
         git("stranger", "config", "user.name", "New One"), "join",
         "note-friction -Phase W1.1 -Kind gap -Detail x")
    tell("a machine listed by its name", "people", "renamed", "status", "note-friction -Phase W1.1 -Kind gap -Detail x",
         "status")
    tell("a machine listed by its name, joining", "people", "renamed", "join -As p-0002", "join", "join")
    tell("a machine listed by its name, handing off", "people", "renamed", "handoff -Next n -Detail d", "status",
         "handoff -Next n -Detail d")
    tell("a machine listed twice", "people_known", "double",
         "add-goal -Id G9 -Text t", "join", "join -As p-0002 -Clear", "add-goal -Id G9 -Text t", Step("join", "../p/double"))
    tell("nobody to join", "one", "one", "join", "hand-over -Phase W1.1 -To p-0001 -Detail d", refused=True)

    tell("another person's work", "team", "team",
         "set-stage -Phase W1.2b -Stage verifying", "revise-phase -Phase W1.4 -Scope 'theirs, not started'",
         "revise-phase -Phase W1.4 -Owner p-0001",
         "revise-phase -Phase W1.4 -Owner p-0002", "record-verdict -Phase W1.3 -Gate human -Verdict APPROVED",
         "note-friction -Phase W1.3 -Kind gap -Detail 'mine on theirs'",
         "hand-over -Phase W1.4 -To p-0001 -Detail d", "hand-over -Phase W1.2 -To p-0001 -Detail d",
         "hand-over -Phase W2.1 -To p-0001 -Detail d",
         "hand-over -Phase W1.3 -To p-0009 -Detail d", "hand-over -Phase W1.3 -Detail d",
         "hand-over -Phase W1.3 -To p-0001 -Detail 'they are away'",
         "hand-over -Phase W1.2b -To p-0001 -Detail 'back to me'", "set-stage -Phase W1.2b -Stage planned",
         "set-stage -Phase W1.2c -Stage grounding",
         "revise-phase -Phase W1.3 -Scope x", "revise-phase -Phase W1.3 -Correction 'still theirs'",
         "note-friction -Phase W1.3 -Kind gap -Detail later", "status")
    tell("a shared workstream closed and kept in one file", "team", "team",
         "add-workstream -Id W6 -Title Six -Goals G2", "add-phase -Phase W6.1 -Scope a -Actor agent -RunOrder 1",
         "add-phase -Phase W6.2 -Scope b -Actor agent -RunOrder 2",
         "note-friction -Phase W6.1 -Kind gap -Detail one", "note-friction -Phase W6.1 -Kind gap -Detail two",
         "open-question -Phase W6.1 -Question q -Answer a",
         "set-stage -Phase W6.1 -Stage delivered", "abandon -Phase W6.2 -Detail no", "close -Ws W6",
         "note-friction -Phase W6.1 -Kind gap -Detail 'after the fold'",
         "revise-phase -Phase W6.1 -Correction 'after the fold'", "revise-phase -Phase W2.2 -Correction 'on the older one'",
         "status", "status -Json", "tree")
    tell("letter case alone", "team", "team",
         "revise-phase -Phase W1.4 -Scope 'A Scope'", "revise-phase -Phase W1.4 -Scope 'a scope'",
         "revise-epic -Id E1 -Groups 'What E1 Groups'",
         "set-goal-status -Id G2 -Status UNADDRESSED -Detail LATER",
         "set-waiting -Phase W1.1 -WaitingOn ana -ReviewOn 2027-01-01",
         "set-waiting -Phase W1.1 -WaitingOn Ana -ReviewOn 2027-01-01")

    # Windows calls these words equal: a sharp s and ss, a letter with its accent on or apart, a joined fi, a sign
    # with the mark that picks its picture.
    words = (("Strasse", "Stra\u00dfe"), ("caf\u00e9", "cafe\u0301"), ("fine", "\ufb01ne"), ("\u26a0 a", "\u26a0\ufe0f a"),
             ("\u039f\u03a3", "\u03bf\u03c2"), ("a", "\uff41"), ("\u0130", "i"))
    for world, where in (("one", "one"), ("team", "team")):
        edits = []
        for number, (first, then) in enumerate(words, 20):
            edits += [
                "add-goal -Id G%d -Text '%s'" % (number, first), "revise-goal -Id G%d -Text '%s' -Detail d" % (number, then),
                "revise-phase -Phase W1.4 -Scope '%s'" % first, "revise-phase -Phase W1.4 -Scope '%s'" % then,
                "add-epic -Id E%d -Title '%s' -Groups '%s'" % (number, first, then),
                "revise-epic -Id E1 -Groups '%s'" % first, "revise-epic -Id E1 -Groups '%s'" % then,
                "set-waiting -Phase W1.1 -WaitingOn '%s' -ReviewOn 2027-01-01" % first,
                "set-waiting -Phase W1.1 -WaitingOn '%s' -ReviewOn 2027-01-01" % then]
        tell("words Windows calls equal, " + where, world, where, *edits,
             *["%s 'W4,\ufeff'" % line for line in ("add-workstream -Id W9 -Title t -Goals G1 -Needs",
                                                    "revise-phase -Phase W1.4 -Needs")],
             "add-workstream -Id W8 -Title Strasse -Goals G1 -Express", "revise-workstream -Id W8 -Title 'Stra\u00dfe'",
             "status -Json")
        tell("letters in file names, " + where, world, where,
             "dispatch-open -Phase W1.1 -Name '\u0130 \u212a \u0131 \u017f'",
             "dispatch-close -Phase W1.1 -Name '\u0130 \u212a \u0131 \u017f'",
             "add-repo -Name '\u017frc' -RepoPath .", "add-repo -Name '\u212aeel' -RepoPath .", "repos",
             "handoff -Next '\u0130stanbul \u0131 K\u212a \u017f \u00c4' -Detail d")
    for name in ("\u0395\u03a1\u0393\u0391\u03a3\u0399\u0395\u03a3", "\u0130 one", "STRA\u1e9eE", "\u01c5 \u10d0\u1c90"):
        note = "note-friction -Phase W1.0 -Kind gap -Detail x"
        tell("the lock of " + ascii(name), "bare", name,
             put(name + "/a.txt", "a"), Step("init-project -Title T -NoGit", needs=0), "add-goal -Id G1 -Text t",
             "add-workstream -Id W1 -Title t -Goals G1", held(name, Step(note, needs=89)), Step(note, needs=0), "status")

    def odd_numbers(state):
        state["numbers"] = "NUMBERS"

    def put_numbers(world):
        change_state("one", odd_numbers)(world)
        path = os.path.join(world.keel, "projects", "one", "state.json")
        with open(path, encoding="utf-8-sig") as handle:
            text = handle.read()
        world.put(path, text.replace('"NUMBERS"', '{"list": [7.9228162514264338E+28, 1e15, 1e14, 123456789012345678e0, -0E02, -0.0,'
                                     ' 1.7976931348623157e308, 5e-324, 1e-5, 0.1e1, 79228162514264337593543950336,'
                                     ' 79228162514264337593543950335.5, 65555194100726672254562896323802, 123456789012345678901234567890123, 0.12345678901234567890123456789012345,'
                                     ' 1.99999999999999999999999999999999, 0.00000000000000000000000000005, 2.50],'
                                     ' "time": "\\/Date(1700000000123+0200)\\/", "text": "\\/Date(x)\\/", "inner": {"__type": "x", "b": 1}}'))
    tell("numbers and times by hand", "one", "one", put_numbers, "add-goal -Id G9 -Text t", "add-goal -Id G10 -Text t",
         "status -Json", git("one", "config", "user.name", "Me"), git("one", "add", "-A"),
         git("one", "commit", "-q", "-m", "z", "--allow-empty"), "share-progress", "status")
    def round_of(value, lifted=1):
        def change(state):
            state["phases"][0].update(iterations=value, capLifts=[{"rounds": lifted, "at": "2026-01-12T10:00:00"}])
        return [change_state("one", change), "new-iteration -Phase W1.1 -Trigger plan -Detail d"]

    tell("a round count by hand", "one", "one",
         *[round_of(value) for value in (0, 1.5, 2.5, 2.7, 3.5, "2.5", "", "0x2", " 1 ", "1e0", "1,0", True, [], [1])],
         *[round_of(3, lifted) for lifted in (0.5, 1.5, "1.5", "0x1", None)],
         *[[step, Step(line, mode="message", needs=1)] for step, line in (round_of("x"), round_of([1, 2]), round_of(1e10))])
    for text in ("[]", "[{}]", "[{}, {}]", "[1]", '"x"', "5", "null"):
        tell("a phase's gates as " + text, "one", "one", artifact("one", "W1.1", "grounding.md", "Measured: a\nNot read: b\n"),
             change_state("one", lambda state, text=text: state["phases"][0].update(gates=json.loads(text))),
             "record-verdict -Phase W1.1 -Gate ground -Verdict DONE", "add-goal -Id G9 -Text t")
    tell("names every object has", "one", "one", "add-goal -Id G9 -Text t",
         *[Step("add-repo -Name %s -RepoPath ../lib" % name, mode="message", needs=1)
           for name in ("PSObject", "psbase", "PSAdapted", "PSExtended", "Equals", "gettype", "GetHashCode", "ToString")],
         "add-repo -Name PSTypeNames -RepoPath ../lib", "add-repo -Name Count -RepoPath ../lib", "repos",
         *[step for name in ("PSObject", "psbase", "PSTypeNames") for step in (
             change_state("one", lambda state, name=name: state.update({name: 1})),
             Step("add-goal -Id G10 -Text t", mode="message", needs=1),
             change_state("one", lambda state, name=name: state.pop(name)))],
         change_state("one", lambda state: state.update(Equals=1)), "add-goal -Id G10 -Text t")
    tell("bytes that are no text", "one", "one",
         *[step for data in (b"\xed\xa0\x80", b"\xe0\x80\x80", b"\xf4\x90\x80\x80", b"\xf0\x9f\x98", b"\xc0\xaf", b"\xff\xfe")
           for step in (change_state("one", lambda state: state.update(odd="ODDBYTES")), in_state("one", b"ODDBYTES", data),
                        "set-goal-status -Id G1 -Status OPEN")])
    tell("labels in other letters", "one", "one",
         *[step for text in ("Mea\u017fured: a", "Measured\u200d: a", "Measured\u0301: a", "Measured\u203f: a", "MEASURED: a",
                             "Measured \u200b: a", "Mea\u017fured: a\nMeasured: b")
           for step in (artifact("one", "W1.1", "grounding.md", text + "\nNot read: b\n"),
                        "record-verdict -Phase W1.1 -Gate ground -Verdict DONE")])
    tell("a signal numbered past what fits", "stores", "one", "signal -Kind gap -Detail d -Phase W1.1 -Evidence e",
         lambda world: world.put(os.path.join(world.keel, "signals", "S99999999999.json"), "{}"),
         Step("signal -Kind gap -Detail d -Phase W1.1 -Evidence e", mode="message", needs=1))
    # Both tools take a digit of another script in an id where .NET's pattern does, which knows none beyond the first
    # 65,536 characters, and in a date neither takes any but 0 to 9.
    wide, bold = "\uff12", "\U0001d7d0"
    for world, where in (("one", "one"), ("team", "team")):
        shared = world == "team"
        tell("digits of other scripts, " + where, world, where,
             *[line % digit for digit in (bold, wide, "\u0663", "\u0de8", "\u00b2") for line in (
                 "add-goal -Id G%s -Text t", "add-epic -Id E%s -Title t -Groups g", "add-workstream -Id W%s -Title t -Goals G1",
                 "add-phase -Phase W1.3%s -Scope s -Actor agent", "add-phase -Phase W1.60 -Scope s -Actor agent -Due %s026-04-30",
                 "revise-phase -Phase W1.4 -Due 2026-0%s-01", "revise-phase -Phase W1.4 -Needs W1.3%s",
                 "set-waiting -Phase W1.1 -WaitingOn Ana -ReviewOn 2026-04-%s0", "close -Ws W%s")],
             "tree", "status", "goal-coverage", "status -Json",
             artifact(where, "W1.1", "plan.md", "Changes:\n%s. one\n" % bold, shared),
             "record-verdict -Phase W1.1 -Gate plan -Verdict APPROVED",
             artifact(where, "W1.1", "plan.md", "Changes:\n%s. one\n" % wide, shared),
             "record-verdict -Phase W1.1 -Gate plan -Verdict APPROVED",
             *[step for digit in (bold, wide) for step in (
                 artifact(where, "W1.1", "verify-report.md", (REPORT % "W1.1").replace("C1", "C" + digit), shared),
                 "record-verdict -Phase W1.1 -Gate verify -Verdict PASS")])
    tell("dates and numbers in the digits of another script", "stores", "one", "add-goal -Id G9 -Text t",
         "judge-signal -Id %s -Phase W1.1 -As deprioritised -ReviewOn %s026-12-01 -Detail d" % (sid(1), wide),
         "signal -Id S%s -Detail d -Phase W1.1 -Evidence e" % (wide * 4),
         "answer-item -Id I%s -As declined -Detail d" % (wide * 4), "order -Set W%s" % wide,
         change_state("one", lambda held: held["phases"][0].update(iterations=wide)),
         Step("new-iteration -Phase W1.1 -Trigger plan -Detail d", mode="message", needs=1),
         change_state("one", lambda held: held["phases"][0].update(iterations=0, due=wide + "026-04-30")),
         Step("status", mode="message", needs=1))
    if share_answers():
        tell("a project on a network share", "one", "//one",
             "add-goal -Id G9 -Text t", "add-phase -Phase W1.20 -Scope s -Actor agent", "set-stage -Phase W1.1 -Stage grounding",
             artifact("one", "W1.1", "grounding.md", "Measured: a\nNot read: b\n"),
             "record-verdict -Phase W1.1 -Gate ground -Verdict DONE", "note-friction -Phase W1.1 -Kind gap -Detail d",
             "close -Ws W2", git("one", "add", "-A"), git("one", "commit", "-q", "-m", "all", "--allow-empty"),
             git("one", "config", "user.name", "Me"), Step("share-progress", needs=90), "tree", "goal-coverage",
             Step("init-project -Title T -NoGit", "//lib", mode="stored", needs=0), Step("add-goal -Id G1 -Text t", "//lib", needs=0),
             "list")
    if short_names():
        near = {"USERPROFILE": "{root}\\ALONGH~1", "HOME": "{root}\\ALONGH~1"}
        add = "add-goal -Id G%d -Text t"
        tell("a home in Windows' short form", "one", "one", long_home, Step(add % 20, needs=0, **near),
             held("one", Step(add % 21, needs=89, **near)), add % 21, Step("status", **near))
        tell("a project folder in Windows' short form", "one", "one",
             put("My long project/a.txt", "a\n"), put("a long library/a.txt", "a\n"), put("a long parent/proj/a.txt", "a\n"),
             Step("init-project -Title T -NoGit", "MYLONG~1", needs=0), Step("handoff -Next n -Detail d", "MYLONG~1"),
             Step("add-goal -Id G1 -Text t", "My long project", needs=0), Step("status", "MYLONG~1"),
             Step("init-project -Title T -NoGit", "ALONGP~1/proj", needs=0), Step("list", "ALONGP~1/proj"),
             git("a long library", "init", "-q", "-b", "main"), git("a long library", "add", "-A"),
             git("a long library", "commit", "-q", "-m", "one"),
             "add-repo -Name long -RepoPath '../a long library'", "add-repo -Name short -RepoPath ../ALONGL~1",
             "revise-phase -Phase W1.2 -Repos long,short", "dispatch-open -Phase W1.2 -Name a",
             put("a long library/b.txt", "b\n"), "dispatch-close -Phase W1.2 -Name a", "repos")
    for text in ("[]", '[{"git": true}]', '[[{"git": true}]]', '[{"git": true}, {"b": 1}]', '[{"keelVersion": "1"}, {"b": 1}]',
                 "[1, 2]", '"x"', "5", "null", '{"repos": []}', '{"repos": [{"a": {"path": "."}}]}',
                 '{"repos": "x"}', '{"repos": 5}', '{"repos": [{"a": {"path": "."}}, {"b": 1}]}', '{"repos": [[]]}'):
        mode = "message" if "keelVersion" in text else "exact"
        tell("keel.json as " + text, "one", "one", put("one/keel.json", text), "add-repo -Name q -RepoPath ../lib",
             Step("ack-keel-version -Detail d", mode=mode), "note-friction -Phase W1.1 -Kind gap -Detail x", "status")

    tell("signals filed", "stores", "one",
         "signal", "signal -Kind bad", "signal -Kind gap", "signal -Kind gap -Detail d",
         "signal -Kind gap -Detail d -Phase x", "signal -Kind gap -Detail d -Phase W1.1",
         "signal -Kind gap -Detail d -Phase W1.77 -Evidence e",
         "signal -Kind Gap -Detail 'd. More' -Phase W1.1 -Evidence 'one\ntwo \u00e9'",
         "signal -Kind gap -Detail d -Phase W1.1 -Evidence e -Title 'A title '",
         "signal -Kind gap -Detail d -Phase W1.1 -Evidence e -Title ''",
         ["signal -Kind gap -Detail d -Phase W1.1 -Evidence e -Title " + "t" * 101],
         "signal -Id %s -Detail again -Phase W1.1 -Evidence e" % sid(1),
         "signal -Id %s -Detail again -Phase W1.1 -Evidence e" % sid(3),
         "signal -Id %s -Kind unsafe -Detail a -Phase W1.1 -Evidence e" % sid(1),
         "signal -Id %s -Detail a -Phase W1.1 -Evidence e" % sid(6),
         "signal -Id %s -Detail a -Phase W1.1 -Evidence e" % sid(88), "signal -Id S1 -Detail a -Phase W1.1 -Evidence e",
         "signal -Id %s -Title t -Detail a -Phase W1.1 -Evidence e" % sid(1), "signals-target -Clear",
         "signals-target -Clear", "signal -Kind gap -Detail d -Phase W1.1 -Evidence e",
         "signal -Id %s -Detail a -Phase W1.1 -Evidence e" % sid(1), "signals-target -Repo nope",
         "signals-target -Repo octo/a -Clear", "signals-target -Repo ' octo/public '", "signals-target", "signals -Brief")
    # A title is cut at 77 of the characters as Windows counts them, an emoji being two, and then at the last blank;
    # a blank before a combining accent is no blank to Windows, and a text of zero-width characters is an empty one.
    for name, detail in (("an emoji on the cut", "word " * 15 + "x\U0001f600 and more words after it"),
                         ("an emoji before the cut", "word " * 15 + "\U0001f600 and more words after it"),
                         ("a blank before an accent", "a" * 60 + " bbbb cccc \u0301" + "d" * 30),
                         ("no blank", "\U0001f600" * 50), ("nothing to see", "\u200b\u200b")):
        tell("a title sent, " + name, "stores", "one",
             ["signal -Kind gap -Phase W1.1 -Evidence e -Detail '%s'" % detail],
             Step("signals-push -Apply -Clearance x -Id " + sid(99), needs=0), "signals")
    tell("signals judged", "stores", "one",
         "judge-signal -Id %s" % sid(1), "judge-signal -Id %s -Phase W1.1" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As deprioritised" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As deprioritised -ReviewOn 2026-13-01 -Detail d" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As deprioritised -ReviewOn 2026-12-01 -Detail 'later'" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As confirmed -Detail 'real' -Addresses Defect" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As maybe -Detail d" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As confirmed -Detail d" % sid(6),
         "judge-signal -Id %s -Phase W1.88 -As confirmed -Detail d" % sid(1),
         "judge-signal -Id %s -Phase W1.1 -As confirmed -Detail d" % sid(88))
    tell("signals resolved here", "stores", "one",
         "resolve-signal -Id %s" % sid(1), "resolve-signal -Id %s -As promoted -Detail d" % sid(1),
         "resolve-signal -Id %s -As promoted -Detail 'one place' -Addresses Instance" % sid(1),
         "resolve-signal -Id %s -As promoted -Detail d -Addresses instance -CloseIssue" % sid(1),
         "resolve-signal -Id %s -As rejected -Detail d -Addresses defect" % sid(1),
         "resolve-signal -Id %s -As promoted -Detail 'fixed' -Addresses defect" % sid(1),
         "resolve-signal -Id %s -As promoted -Detail 'fixed' -Addresses defect" % sid(1),
         "resolve-signal -Id %s -As refiled -Detail d" % sid(11),
         "resolve-signal -Id %s -As refiled -Detail d -Into %s" % (sid(11), sid(11)),
         "resolve-signal -Id %s -As refiled -Detail d -Into %s" % (sid(11), sid(6)),
         "resolve-signal -Id %s -As refiled -Detail d -Into %s" % (sid(11), sid(2)),
         "resolve-signal -Id %s -As refiled -Detail d -Into %s" % (sid(12), sid(13)),
         "resolve-signal -Id %s -As refiled -Detail d -Into %s" % (sid(14), sid(13)),
         "resolve-signal -Id %s -As rejected -Detail d -Into %s" % (sid(15), sid(13)),
         "resolve-signal -Id %s -As unreproducible -Detail d -Clearance x" % sid(15),
         "resolve-signal -Id %s -As unreproducible -Detail d" % sid(3),
         "resolve-signal -Id %s -As rejected -Detail d" % sid(88), "signals")
    clean = "it was looked at"
    tell("signals resolved and closed", "stores", "one",
         "resolve-signal -Id %s -As rejected -Detail '%s' -CloseIssue" % (sid(3), clean),
         "resolve-signal -Id %s -As rejected -Detail '%s' -CloseIssue" % (sid(3), clean),
         "resolve-signal -Id %s -As rejected -Detail 'names PRIVATEWORD' -CloseIssue" % sid(4),
         "resolve-signal -Id %s -As rejected -Detail 'other' -CloseIssue -Clearance ' said so '" % sid(4),
         "resolve-signal -Id %s -As rejected -Detail d -CloseIssue -Repo octo/other" % sid(8),
         Step("resolve-signal -Id %s -As rejected -Detail '%s' -CloseIssue" % (sid(8), clean), KEEL_FAKE_GH_FAIL="comments"),
         Step("resolve-signal -Id %s -As rejected -Detail '%s' -CloseIssue -Clearance y" % (sid(8), clean),
              KEEL_FAKE_GH_FAIL="close"),
              "resolve-signal -Id %s -As promoted -Detail d -Addresses defect -CloseIssue" % sid(8),
         "resolve-signal -Id %s -As rejected -Detail '%s' -CloseIssue" % (sid(8), clean),
         "resolve-signal -Id %s -As refiled -Detail '%s' -Into %s -CloseIssue" % (sid(7), clean, sid(2)),
         "resolve-signal -Id %s -As refiled -Detail '%s' -Into %s -CloseIssue" % (sid(7), clean, sid(10)),
         Step("resolve-signal -Id %s -As rejected -Detail d -CloseIssue" % sid(10), KEEL_OUTWARD="block"),
         "signals-target -Clear", "resolve-signal -Id %s -As rejected -Detail d -CloseIssue" % sid(10))
    tell("signals pushed", "stores", "one",
         "signals-push -Apply", "signals-push -Apply -Id %s" % sid(1), "signals-push -Apply -Id %s" % sid(1),
         "signals-push -Apply -Id %s" % sid(15), "signals-push -Apply -Id %s -Clearance ' it may '" % sid(15),
         "signals-push -Apply -Id %s -Clearance x" % sid(11), "signals-push -Apply -Id %s" % sid(4),
         "signals-push -Apply -Id %s -Clearance ok" % sid(5), Step("signals-push -Apply -Id %s" % sid(12),
         KEEL_FAKE_GH_FAIL="issues"),
         Step("signals-push -Apply -Id %s" % sid(12), KEEL_OUTWARD="block"),
              "signal -Id %s -Detail 'seen here' -Phase W1.1 -Evidence e" % sid(12),
              Step("signals-push -Apply -Id %s" % sid(12), KEEL_FAKE_GH_FAIL="comments"),
         "signals-push -Apply -Id %s" % sid(12), "signals-push -Apply -Id %s -Repo octo/odd" % sid(18),
         "signals-push -Apply -Id %s" % sid(19), "signals-push -Apply -Clearance x", "signals")
    tell("signals pushed together", "stores", "one",
         *["resolve-signal -Id %s -As rejected -Detail d" % sid(n) for n in (5, 14, 15)], "signals-push -Apply",
         "signals-push -Apply", "signals-push")
    # An issue's number is quoted here because the repository's check takes a plain one for a record of this project.
    tell("signals adopted", "stores", "one",
         "adopt-signal", "adopt-signal -Project far -Phase W1.1 -Kind gap",
         "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '7' -Id x",
         "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '7' -Id %s -Name FAR-PC -Title 'Mine'" % sid(7),
         "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '7'",
         "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '3'",
         "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '99'",
         "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '33'",
         Step("adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '8'", KEEL_OUTWARD="block"),
              "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '8'",
              "adopt-signal -Project far -Phase W1.1 -Kind gap -Issue '8' -Title 'a\nb'", "signals")
    tell("links moved", "stores", "one",
         "signals-relink -From octo/old -Repo octo/private -Apply",
         "signals-relink -From octo/old -Repo octo/private -Apply -Id %s" % sid(8),
         "signals-relink -From octo/old -Repo octo/private -Apply",
         "signals-relink -Issue '30' -Id %s -Apply" % sid(14), "signals-relink -Issue '32' -Id %s -Apply" % sid(12),
         "signals-relink -Issue '32' -Id %s -Apply -Detail ' it is '" % sid(12),
         "signals-relink -Issue '32' -Id %s -Apply" % sid(13),
         Step("signals-relink -Issue '31' -Id %s -Apply" % sid(1), KEEL_OUTWARD="block"),
              "signals-relink -Issue '33' -Id %s -Apply" % sid(1))
    tell("project names", "stores", "one",
         "signals-name -Project one", "signals-name -Allow", "signals-name -Project one -Allow -Clear",
         "signals-name -Project nowhere -Allow", "signals-name -Project '' -Allow", "signals-name -Project ' ONE ' -Allow",
         "signals-name -Project one -Allow", "signals-push -Id %s" % sid(1), "signals-name -Project one -Clear",
         "signals-name -Project one -Clear", "signals-name -Project quiet -Clear", "signals-name -Project BETA -Clear",
         "signals-name")
    tell("items sent and answered", "stores", "one",
         "send -Title T -Detail d", "send -To beta -Title T", "send -To one -Title T -Detail d",
         "send -To nowhere -Title T -Detail d", ["send -To beta -Detail d -Title " + "t" * 101],
         "send -To BETA -Title ' A title ' -Detail 'two\r\nlines \u00e9'",
         "send -To beta -Title T -Detail d -Phase W1.77", "send -To beta -Title T -Detail d -Phase W1.1", "items",
         Step("items", "beta"), Step("answer-item -Id I0100 -As accepted", "beta"),
              Step("answer-item -Id I0100 -As accepted -Into W2 -Detail x", "beta"),
         *[Step("answer-item -Id I0100 -As accepted -Into " + into, "beta") for into in ("x", "W8", "W3", "W2.9", "W2.2",
         "W3.1", "W2.3")], "answer-item -Id I0100 -As accepted -Into W1",
         Step("answer-item -Id I0100 -As Accepted -Into ' W2.1 '", "beta"),
         Step("answer-item -Id I0100 -As declined -Detail no", "beta"), Step("answer-item -Id I0101 -As declined", "beta"),
              Step("answer-item -Id I0101 -As declined -Into W2", "beta"),
                   Step("answer-item -Id I0101 -As declined -Detail 'not\nours'", "beta"),
         Step("answer-item -Id I0101 -As accepted -Into W2", "beta"), Step("answer-item -Id I0555 -As declined -Detail n",
              "beta"), Step("answer-item -Id x -As declined", "beta"), "items", Step("status", "beta"))
    return out
