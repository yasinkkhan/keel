"""Runs the PowerShell state tool and the Python one on the same input and reports every difference.

    python -I scripts/compare-state-tools.py              the fixtures: every form that only reads, every refusal, and the
                                                          writing cases of compare_state_writes.py
    python -I scripts/compare-state-tools.py --projects   the projects on this machine, in copies; counts only, no name
    python -I scripts/compare-state-tools.py --self-test  planted faults, one for each group of verbs at least; each must be found

    --new <folder>    another copy of the package folder keel_state
    --python <exe>    another Python to run it with
    --only <text>     only the cases whose name holds the text
    --trace <file>    write each writing case's commands there, with the old tool's exit code and output
    --keep            leave the scratch folder, and print where it is

Compared: the exit code, standard output, standard error, the calls made to gh, and every byte stored under the state
home and the project folders. Replaced on both sides before comparing: the folder each copy is in, and a machine or
project code made during the run; in a writing case, also what compare_state_writes.py names. Nothing else is.

Two kinds of line are compared by exit code and message alone, because the old tool's text there is PowerShell's own,
with a script path, a position and a category around the message: a command line PowerShell cannot bind, and an error
PowerShell raises inside the script. The message is compared whole, with its white space taken out, since PowerShell
breaks it to the console's width.

Exit 0: no difference. Exit 1: a difference, or a planted fault that was missed. Exit 2: the run could not start.
"""
import argparse
import concurrent.futures
import ctypes
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True

import compare_state_writes as writes  # noqa: E402

WRAPPERS = os.path.join(os.path.dirname(HERE), "plugins", "keel-workflow", "skills", "keel-orchestrator", "wrappers")
OLD = os.path.join(WRAPPERS, "keel-state.ps1")
MACHINE = "m-0a1b2c3d"
COMPUTER = "FIXTURE-PC"
_NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)
NOW = datetime.datetime.now(datetime.timezone.utc).replace(microsecond=0)
GIT_ENV = {"GIT_AUTHOR_NAME": "a", "GIT_AUTHOR_EMAIL": "a@example.com", "GIT_COMMITTER_NAME": "a",
           "GIT_COMMITTER_EMAIL": "a@example.com", "GIT_AUTHOR_DATE": "2026-01-05T10:00:00Z",
           "GIT_COMMITTER_DATE": "2026-01-05T10:00:00Z", "GIT_CONFIG_NOSYSTEM": "1"}


def sid(number):
    """A signal's id. Built, because the repository's check takes a written one for a record of this project."""
    return "S%04d" % number


# Workstreams with two digits, built for the same reason.
TEN, LONE, GONE, LOST, NONE = ("W%d" % number for number in (10, 66, 77, 88, 99))


def git_folder():
    """Git's folder made for a plain path: started from mingw64, git finds no shell there and a push crashes."""
    found = os.path.dirname(shutil.which("git") or "")
    plain = os.path.normpath(os.path.join(found, "..", "..", "cmd"))
    return plain if os.path.isfile(os.path.join(plain, "git.exe")) else found


def day(offset):
    return (NOW + datetime.timedelta(days=offset)).strftime("%Y-%m-%d")


# =================================================================== the fixture ==
# Written straight to disk, not by either tool, so that neither decides what the other is given. Built twice, in two
# folders whose paths are equally long, from fixed dates, so both copies hold the same bytes but for that path.

class World:
    """One folder holding a state home, project folders, their remotes and a fake gh."""

    def __init__(self, root):
        self.root = root
        self.home = os.path.join(root, "home")
        self.keel = os.path.join(self.home, ".keel")
        self.projects = os.path.join(root, "p")
        for folder in (self.keel, self.projects, os.path.join(root, "bin"), os.path.join(root, "empty")):
            os.makedirs(folder)
        write(os.path.join(root, "gitconfig"), "[core]\n\tautocrlf = false\n[protocol \"file\"]\n\tallow = always\n")
        write(os.path.join(root, "bin", "gh.cmd"), '@"%s" -I "%%~dp0fakegh.py" %%*\r\n' % sys.executable)
        write(os.path.join(root, "bin", "fakegh.py"), FAKE_GH)
        write(os.path.join(root, "bin", "answers.json"), json.dumps(GH_ANSWERS))

    def env(self, **more):
        system = os.environ.get("SystemRoot", "C:\\Windows")
        git = git_folder()
        path = [os.path.join(self.root, "bin"), git, os.path.join(system, "System32"), system,
                os.path.join(system, "System32", "WindowsPowerShell", "v1.0")]
        out = {k: v for k, v in os.environ.items() if not k.upper().startswith(("GIT_", "KEEL_", "PYTHON"))}
        empty = os.path.join(self.root, "empty")
        out.update({"USERPROFILE": self.home, "HOME": self.home, "COMPUTERNAME": COMPUTER, "PATH": os.pathsep.join(path),
                    "TEMP": os.path.dirname(self.root), "TMP": os.path.dirname(self.root), "KEEL_OUTWARD": "allow",
                    "ProgramFiles": empty, "ProgramFiles(x86)": empty, "LOCALAPPDATA": empty,
                    "GIT_CONFIG_GLOBAL": os.path.join(self.root, "gitconfig")})
        out["PSModuleAnalysisCachePath"] = os.path.join(os.path.dirname(self.root), "modules")
        out.update(GIT_ENV)
        for name, value in more.items():
            if name.upper() == "PATHEXT":
                raise SystemExit("a case may not change %s: without it the fake gh is not found, and the real one is" % name)
            if value is None:
                out.pop(name, None)
            else:
                out[name] = value.replace("{root}", self.root)
        return out

    def put(self, path, text):
        write(path, text)

    def git(self, folder, *args):
        done = subprocess.run([os.path.join(git_folder(), "git"), "-C", folder] + list(args), env=self.env(),
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, check=False)
        if done.returncode:
            raise SystemExit("the fixture's git %s failed: %s" % (args[0], done.stdout.decode("utf-8", "replace")))
        return done.stdout.decode("utf-8", "replace").strip()

    def folder(self, name):
        return os.path.join(self.projects, name)

    def config(self, name, **more):
        held = {"$schema": "keel/project", "name": name, "title": name, "git": True, "quarantine": False, "repos": {},
                "keelVersion": "0.0.1"}
        held.update(more)
        write(os.path.join(self.folder(name), "keel.json"), dump(held))

    def state(self, name, **more):
        held = {"schema": 1, "project": name, "root": self.folder(name), "title": "Project " + name,
                "created": "2026-01-01T09:00:00", "updated": "2026-02-01T09:00:00-05:00", "plannedUnder": "0.0.1",
                "status": "active", "goals": [], "nodes": [], "phases": []}
        held.update(more)
        write(os.path.join(self.keel, "projects", name, "state.json"), dump(held), bom=True)

    def repo(self, name, origin="level"):
        """Commit the project folder; its origin is a local bare repository, by a relative path."""
        folder = self.folder(name)
        self.git(folder, "init", "-q", "-b", "main")
        self.git(folder, "add", "-A")
        self.git(folder, "commit", "-q", "-m", "one", "--allow-empty")
        if origin == "none":
            return
        self.git(folder, "remote", "add", "origin", "../../r/%s.git" % name)
        if origin == "gone":
            return
        bare = os.path.join(self.root, "r", name + ".git")
        os.makedirs(bare)
        self.git(bare, "init", "-q", "--bare", "-b", "main")
        if origin != "absent":
            self.git(folder, "push", "-q", "origin", "main")

    def commit(self, name, message="more"):
        self.git(self.folder(name), "add", "-A")
        self.git(self.folder(name), "commit", "-q", "-m", message, "--allow-empty")


def write(path, text, bom=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as handle:
        handle.write((b"\xef\xbb\xbf" if bom else b"") + (text if isinstance(text, bytes) else text.encode("utf-8")))


def read(path):
    with open(path, encoding="utf-8-sig") as handle:
        return handle.read()


def dump(value):
    return json.dumps(value, indent=2, ensure_ascii=False)


def node(node_id, role="workstream", parent=None, **more):
    held = {"id": node_id, "role": role, "title": "Title of " + node_id, "parent": parent, "goals": [],
            "created": "2026-01-02T09:00:00"}
    held.update({"groups": "what %s groups" % node_id} if role == "epic" else {"status": "OPEN"})
    held.update(more)
    return held


def phase(phase_id, place=1, stage="planned", **more):
    held = {"id": phase_id, "ws": phase_id.split(".")[0], "scope": "Scope of " + phase_id, "actor": "agent",
            "runOrder": place, "repos": [], "due": None, "promptPath": None, "stage": stage, "waitingOn": None,
            "reviewOn": None, "iterations": 0, "gates": {}, "friction": [], "questions": [],
            "created": "2026-01-0%dT09:00:00" % (3 + min(max(int(place), 0), 5))}
    held.update(more)
    return held


def need(need_id, at="2026-01-10T09:00:00-05:00"):
    return {"id": need_id, "at": at}


def gate(verdict, at="2026-01-12T10:00:00", **more):
    return dict({"verdict": verdict, "at": at, "artifact": None}, **more)


RUNNING = json.load(open(os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(WRAPPERS))), ".claude-plugin",
                                      "plugin.json"), encoding="utf-8"))["version"]


def add_alpha(w):
    """The rich per-machine project: every stage, needs of every kind, repos of every kind, verify bindings."""
    w.config("alpha", repos={
        "here": {"path": ".", "branch": "main", "external": False, "note": None},
        "other": {"path": "../lib-other", "branch": "main", "external": True, "note": "a note, caf\u00e9"},
        "loose": {"path": "../lib-detached", "branch": None, "external": True},
        "nobranch": {"path": "../lib-other", "external": True},
        "gone": {"path": "../lib-gone", "branch": "main", "external": True},
        "plain": {"path": "../lib-plain", "external": True},
        "young": {"path": "../lib-young", "branch": "main", "external": True},
        "Absolute": {"path": w.folder("lib-other"), "branch": "side", "external": True}})
    write(os.path.join(w.folder("lib-other"), "a.txt"), "a\n")
    w.repo("lib-other", "none")
    w.git(w.folder("lib-other"), "checkout", "-q", "-b", "side")
    write(os.path.join(w.folder("lib-detached"), "a.txt"), "a\n")
    w.repo("lib-detached", "none")
    w.git(w.folder("lib-detached"), "checkout", "-q", "--detach")
    write(os.path.join(w.folder("lib-plain"), "a.txt"), "a\n")
    os.makedirs(w.folder("lib-young"))
    w.git(w.folder("lib-young"), "init", "-q", "-b", "main")
    write(os.path.join(w.folder("alpha"), "src", "a.txt"), "one\n")
    write(os.path.join(w.folder("alpha"), "src", "b b.txt"), "two\n")
    write(os.path.join(w.folder("alpha"), "src", "old.txt"), "to be deleted\n")
    write(os.path.join(w.folder("alpha"), "plan", "prompts", "W1.1-prompt.md"), "brief\n")
    write(os.path.join(w.folder("alpha"), ".gitignore"), "ignored/\nkeel.json\n")
    w.repo("alpha")
    base = w.git(w.folder("alpha"), "rev-parse", "HEAD")
    w.git(w.folder("alpha"), "worktree", "add", "-q", "-b", "wt", w.folder("alpha-tree"))
    shutil.copy(os.path.join(w.folder("alpha"), "keel.json"), w.folder("alpha-tree"))  # git ignores it, so it is not there
    write(os.path.join(w.folder("alpha"), "src", "a.txt"), "changed\n")
    write(os.path.join(w.folder("alpha"), "src", "new.txt"), "new\r\nlines\r\n")
    os.remove(os.path.join(w.folder("alpha"), "src", "old.txt"))
    write(os.path.join(w.folder("alpha"), "ignored", "made.txt"), "made\n")

    def blob(name):
        return w.git(w.folder("alpha"), "hash-object", os.path.join("src", name))

    now = {"src/a.txt": blob("a.txt"), "src/new.txt": blob("new.txt"), "src/old.txt": "deleted"}
    made = hashlib.sha256(b"made\n").hexdigest()

    def bound(phase_id, folder=None, files=None, produced=None, log=None, **more):
        where = os.path.join(w.keel, "projects", "alpha", "phases", phase_id)
        log = log or ("Done by: x\n- **Produced:** `ignored/made.txt`, src/a.txt; nowhere/x.txt, src/*.txt; "
                      "https://example.com/x, <none>\nProduced: src/a.txt; %s\n" % ("a sentence " * 24))
        write(os.path.join(where, "act-log.md"), log.replace("\n", "\r\n"))
        write(os.path.join(where, "verify-report.md"), "report\r\n")
        tree = {"name": "(project)", "dir": w.folder("alpha"), "base": base, "count": 3, "digest": digest(now),
                "files": now if files is None else files}
        tree.update(more.pop("tree", {}))
        held = {"takenAt": "2026-01-12T10:00:00", "boundTo": "PASS", "trees": [tree],
                "folder": folder or {"act-log.md": sha(log), "verify-report.md": sha("report\n")},
                "produced": produced or {"ignored/made.txt": made, "nowhere/x.txt": "missing"}}
        held.update(more)
        return {"verify": gate("PASS", binding=held), "human": gate("N/A")}

    # A name of more than 255 characters, as Windows counts them, is no file and is passed over. With no tree bound,
    # one that is taken for a file shows as moved.
    long = "Produced: nowhere/x.txt, %s, %s\n" % ("z" * 256, "y" * 252 + "\U0001f600" * 3)
    log_moved = {"act-log.md": "0" * 64, "verify-report.md": sha("report\n"), "gone.md": "1" * 64}
    w.state("alpha", goals=[
        {"id": "G1", "text": "Claimed goal", "status": "OPEN", "created": "2026-01-01T09:00:00"},
        {"id": "G2", "text": "Unclaimed goal \u2014 \u201cquoted\u201d", "status": "OPEN", "created": "2026-01-01T09:00:01"},
        {"id": "G3", "text": "Left alone", "status": "UNADDRESSED", "statusReason": "later", "created": "x"},
        {"id": "G4", "text": "Reworded", "status": "OPEN", "created": "2026-01-01T09:00:03",
         "revisions": [{"text": "was", "at": "2026-01-20T23:30:00Z", "detail": "why"}]}],
        nodes=[node("E1", "epic"), node("E2", "epic", "E1"), node("W1", parent="E2", goals=["G1", "G4"]),
               node("W2", goals=["G1"], status="DELIVERED", closedAt="2026-01-15T09:00:00Z"),
               node("W3", parent="E1", status="ABANDONED", closedAt="2026-01-15T09:00:00",
                    abandonedAt="2026-01-16T09:00:00", abandonedReason="not needed", goals=["G2"]),
               node("W4", kind="planning"), node("W5", needs=[need("W1"), need("W3"), need("W2"), need(NONE)]),
               node(TEN, parent="E1", revisedAt="2026-01-20T09:00:00")],
        phases=[
            phase("W1.1", 1, "implementing", promptPath="plan/prompts/W1.1-prompt.md", gates=bound("W1.1"), repos=["here"],
                  questions=[{"question": "Which one?", "answer": "This one", "resolvedBy": "agent",
                              "at": "2026-01-11T09:00:00"}, {"question": "Open?", "at": "2026-07-11T09:00:00Z"}],
                  friction=[{"kind": "gap", "detail": "WARNING: looks like a warning", "at": "2026-01-11T09:00:00"},
                            {"kind": "rework", "detail": "", "at": "?"}]),
            phase("W1.2", 2, "verifying", gates=bound("W1.2", folder=log_moved), due=day(-3)),
            phase("W1.3", 3, "verifying", gates=bound("W1.3", files=dict(now, **{"src/a.txt": "2" * 40}))),
            phase("W1.4", 4, "verifying", gates=bound("W1.4", tree={"base": "3" * 40})),
            phase("W1.5", 5, "verifying", gates=bound("W1.5", tree={"files": None, "count": 2500, "digest": "4" * 64})),
            phase("W1.6", 6, "verifying", gates=bound("W1.6", error="git was not found")),
            phase("W1.7", 7, "waiting", waitingOn="Ana (supplier)", reviewOn=day(-1), actor="external"),
            phase("W1.8", 8, "waiting", waitingOn="Bo", reviewOn=day(9), due=day(20)),
            phase("W1.9", 9, "escalated", iterations=3, capLifts=[{"rounds": 1, "at": "2026-01-12T10:00:00"}]),
            phase("W1.10", 10, needs=[need("W1.1"), need("W2.1"), need("W3.1"), need("W9.9"), need(TEN), need("W2")]),
            phase("W1.11", 11, needs=[need("W1.12", "2026-01-01T00:00:00Z")]),
            phase("W1.12", 12, revisedAt="2026-01-09T09:00:00", due=day(0)),
            phase("W1.13", -1),
            phase("W1.13b", 13, "handed-over", handedOverTo="W1.14", handOverReason="away"),
            phase("W1.14", 14, "grounding", continues="W1.13b"),
            phase("W1.15", 15, "verifying", gates=bound("W1.15", log=long, trees=[], produced={"nowhere/x.txt": "missing"})),
            phase("W2.1", 1, "delivered", due=day(-30), gates={"enact": gate("N/A"), "record": gate("DONE")},
                  corrections=[{"at": "2026-01-14T23:45:00Z", "text": "it was three"},
                               {"at": "2026-01-15T10:00:00", "text": "four"}]),
            phase("W3.1", 1, "abandoned", abandonedReason="no", due=day(-30)),
            phase("W4.1", 20, kind="plan", actor="self"), phase("W5.1", 21), phase(TEN + ".1", 22, repos=["here", "other"])])
    records = os.path.join(w.keel, "projects", "alpha", "phases", "W1.1", "dispatch")
    write(os.path.join(records, "verifier round 1.json"),
          dump({"phase": "W1.1", "name": "verifier round 1", "openedAt": "2026-01-12T10:00:00Z"}))
    write(os.path.join(records, "broken.json"), "{")
    write(os.path.join(w.folder("alpha"), "plan", "handoffs", "old-one.md"), handoff("2026-01-20T09:00:00"))
    write(os.path.join(w.folder("alpha"), "plan", "handoffs", "by-hand.md"), "no stamp here\n")


def sha(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def digest(files):
    names = sorted(files, key=lambda n: n.encode("utf-16-be"))
    return sha("\n".join("%s\0%s" % (n, files[n]) for n in names))


def handoff(stamp, author=None):
    who = "Author: %s\r\nMachine: %s\r\n" % (author, MACHINE) if author else ""
    return "# Handoff\r\n\r\nWritten: x\r\nState revision: %s\r\n%sProject: p\r\n\r\n## Next\r\n\r\nthis\r\n" % (stamp, who)


def add_ordered(w):
    """A project whose workstreams have an order, ahead of its remote, and the walk's other answers."""
    w.config("beta")
    w.repo("beta")
    w.commit("beta")
    w.commit("beta")
    long_title = "A title well past forty characters, so that the listing cuts it \u00e9"
    w.state("beta", plannedUnder=RUNNING, nodes=[
        node("W1", order=2.5, title=long_title), node("W2", order=1, needs=[need("W3.1")]), node("W3", order=3),
        node("W4", order=4), node("W5"), node("W6", status="DELIVERED"), node("W7", order=7, needs=[need("W1")])],
            phases=[phase("W1.1", 1, "waiting", waitingOn="C", reviewOn=day(3)), phase("W1.2", 2, order=2.75),
                    phase("W2.1", 1), phase("W3.1", 1, "delivered"), phase("W3.2", 2, needs=[need("W1.1")]),
                    phase("W5.1", 1), phase("W6.1", 1), phase("W6.2", 2, order=9), phase("W7.1", 1)])
    write(os.path.join(w.folder("beta"), "plan", "handoffs", "now.md"), handoff("2026-02-01T14:00:00Z"))

    w.config("walk-plan", git=False)
    w.state("walk-plan", nodes=[node("W1", order=1)])
    w.config("walk-close", git=False)
    w.state("walk-close", nodes=[node("W1", order=1), node("W2", order=2)], phases=[phase("W1.1", 1, "delivered")])
    w.config("walk-held", git=False)
    w.state("walk-held", nodes=[node("W1", order=1, needs=[need("W2")]), node("W2")], phases=[phase("W1.1")])
    w.config("walk-wait", git=False)
    w.state("walk-wait", nodes=[node("W1", order=1)], phases=[phase("W1.1", 1, "waiting", waitingOn="D",
                                                                    reviewOn=day(5))])
    w.config("walk-lost", git=False)
    w.state("walk-lost", nodes=[node("W1", order=1, status="DELIVERED"), node("W2")], phases=[phase("W1.1")])
    w.config("walk-done", git=False)
    w.state("walk-done", nodes=[node("W1", order=1, status="DELIVERED")], phases=[phase("W1.1", 1, "delivered")])


def add_small(w):
    """One project for each answer 'next:' has where nothing is placed, and each state of a remote."""
    w.config("replan")
    w.state("replan", nodes=[node("W1"), node("W2")], phases=[
        phase("W1.1", 1, "verifying"), phase("W1.2", 2), phase("W1.3", 3, "grounding", kind="replan"),
        phase("W1.4", 4, kind="replan", created="2026-01-20T09:00:00"), phase("W2.0", 9, kind="plan")])
    w.repo("replan")
    elsewhere = w.folder("replan-elsewhere")
    w.git(w.projects, "clone", "-q", "../r/replan.git", elsewhere)
    w.git(elsewhere, "commit", "-q", "--allow-empty", "-m", "theirs")
    w.git(elsewhere, "push", "-q", "origin", "main")

    w.config("over", git=True)
    w.state("over", status="concluded", statusReason="it is done", statusSetAt="2026-03-01T02:00:00Z",
            nodes=[node("W1")], phases=[phase("W1.1", due=day(-1)), phase("W1.2", 2, "waiting", waitingOn="E",
                                                                          reviewOn=day(-1))])
    w.repo("over", "absent")
    w.config("over-bare", git=False)
    w.state("over-bare", status="concluded", nodes=[node("W1", order=1)], phases=[phase("W1.1")])

    w.config("empty", quarantine=True)
    w.state("empty", goals=[{"id": "G1", "text": "g", "created": "2026-01-01T09:00:00"}])
    w.repo("empty", "gone")
    write(os.path.join(w.keel, "quarantine", "empty", "handoffs", "h.md"), handoff("2026-02-01T09:00:00-05:00"))

    w.config("tie")
    w.state("tie", nodes=[node("W1"), node("W2"), node("W3")],
            phases=[phase("W2.1", 1), phase("W1.1", 1), phase("W3.1", 1), phase("W3.2", 2)])
    w.repo("tie")
    w.git(w.folder("tie"), "checkout", "-q", "--detach")

    w.config("waits", git=False)
    w.state("waits", nodes=[node("W1")], phases=[phase("W1.1", 1, "waiting", waitingOn="F", reviewOn=day(2))])
    w.config("held", git=False)
    w.state("held", nodes=[node("W1")], phases=[phase("W1.1", 1, "waiting", waitingOn="F", reviewOn=day(2)),
                                                phase("W1.2", 2, needs=[need("W1.1")])])
    w.config("done", git=False)
    w.state("done", nodes=[node("W1", status="DELIVERED")], phases=[phase("W1.1", 1, "delivered")])
    w.config("nobrief")
    w.state("nobrief", nodes=[node("W1")], phases=[phase("W1.1", 1, promptPath="plan/prompts/missing.md")])
    w.repo("nobrief", "none")
    w.config("nostate")
    w.config("baddate", git=False)
    w.state("baddate", nodes=[node("W1")], phases=[phase("W1.1", 1, due="2026-13-45")])
    os.makedirs(os.path.join(w.root, "nothing here"))
    # Stored data no command writes: a phase with no run order at all, one as text, and gates that are a list.
    w.config("odd", git=False)
    bare = phase("W1.1")
    del bare["runOrder"]
    w.state("odd", nodes=[node("W1"), node("W2")], phases=[
        phase("W1.2", 2), bare, phase("W1.3", "3", "grounding"), phase("W1.4", 10, gates=[]), phase("W2.1", -1)])

    # Two phases whose ids differ in case alone, and an item that needs itself.
    w.config("selves", git=False)
    w.state("selves", nodes=[node("W1", goals=["g1"], needs=[need("w1.1")]), node("W2", needs=[need("W2")])],
            phases=[phase("W1.1", 1), phase("w1.1", 2), phase("W1.2", 3, needs=[need("W1.2")])])

    # A quarantined project whose verdict's tree has a base git does not know: the file names stay out of the message.
    w.config("masked", quarantine=True)
    write(os.path.join(w.folder("masked"), "secret.txt"), "s\n")
    w.repo("masked", "none")
    tree = {"name": "(project)", "dir": w.folder("masked"), "base": "5" * 40, "count": 0, "digest": "", "files": {}}
    os.makedirs(os.path.join(w.keel, "projects", "masked", "phases", "W1.1"))
    w.state("masked", nodes=[node("W1")], phases=[phase("W1.1", 1, "human", gates={"verify": gate("PASS", binding={
        "takenAt": "2026-01-12T10:00:00", "boundTo": "PASS", "folder": {}, "trees": [tree], "produced": {}})})])

    # Known to 'list' and nowhere on disk, and a clone of a shared project that left its copy behind.
    # JSON as PowerShell takes it and a stricter reader does not: a key a merge left twice, single quotes, bare names.
    w.config("twice", git=False)
    config = os.path.join(w.folder("twice"), "keel.json")
    write(config, read(config).replace('"repos": {}', '"repos": {}, "repos": {"here": {"path": ".", "path": "."}}'))
    w.state("twice", nodes=[node("W1"), node("W2", needs=[need("w1.1")])], phases=[phase("W1.1", 1, "grounding"),
                                                                                  phase("W2.1", 2)])
    path = os.path.join(w.keel, "projects", "twice", "state.json")
    write(path, read(path).replace('"stage": "grounding"', '"stage": "planned",\n"stage": "grounding"'), bom=True)
    w.config("loose", git=False)
    write(os.path.join(w.folder("loose"), "keel.json"), "{'name': 'loose', repos: {'r': {'path': '.', external: true}}}")
    w.state("loose", nodes=[node("W1")], phases=[phase("W1.1", 1)])

    w.config("on-share", quarantine=True)
    w.state("on-share", root=PROVIDER + w.folder("on-share"), phases=[phase("W1.1", 1, "delivered")])
    w.state("off-share", root=PROVIDER + os.path.join(w.root, "vanished"), phases=[phase("W1.1", 1, "delivered")])
    w.state("vanished", root=os.path.join(w.root, "vanished"), phases=[phase("W1.1", 1, "delivered")])
    write(os.path.join(w.keel, "projects", "team", "state.json.shared-20260101"),
          dump({"project": "team", "root": w.folder("team")}), bom=True)
    write(os.path.join(w.keel, "projects", "team-over", "state.json.shared-20260101"),
          dump({"project": "team-over", "root": w.folder("team-over")}))
    write(os.path.join(w.keel, "projects", "not-a-project", "x.txt"), "x")


# -------------------------------------------------------------- the shared layout --

ME, ANA, BO = "p-0001", "p-0002", "p-0003"


class Shared:
    """Writes one project's progress/ files in the layout's own form."""

    def __init__(self, world, name, people=None, **project):
        self.w, self.name = world, name
        self.dir = os.path.join(world.folder(name), "progress")
        self.file("project.json", dict({"schema": 2, "title": "Shared " + name, "created": "2026-01-01T09:00:00Z",
                                        "status": "active"}, **project), at="2026-01-01T09:00:00Z")
        if people is None:
            people = [(ME, "Me Myself", [MACHINE]), (ANA, "Ana", ["m-22222222"]), (BO, "B\u00f8", ["m-33333333"])]
        for person, called, machines in people:
            self.file("people/%s.json" % person, {"id": person, "name": called, "machines": machines})

    def file(self, path, held, by=ME, at="2026-01-05T09:00:00Z", **more):
        held = dict(held, by=by, machine=MACHINE, at=at, **more)
        write(os.path.join(self.dir, *path.split("/")), dump(held) + "\n")

    def goal(self, goal_id, **more):
        self.file("goals/%s.json" % goal_id, dict({"id": goal_id, "text": "Goal " + goal_id, "status": "OPEN",
                                                   "statusReason": None, "statusSetAt": None,
                                                   "created": "2026-01-01T09:00:00Z"}, **more))

    def node(self, *args, **more):
        held = node(*args, **more)
        held["created"] = "2026-01-02T09:00:%02dZ" % (int(re.sub(r"\D", "", held["id"])) % 60)
        self.file("nodes/%s.json" % held["id"], held)

    def phase(self, phase_id, place=1, stage="planned", owner=ME, run=None, entries=(), at="2026-01-06T09:00:00Z", **more):
        held = phase(phase_id, place, stage)
        decl = {k: held[k] for k in ("id", "ws", "scope", "actor", "runOrder", "repos", "due", "promptPath")}
        decl.update({"created": "2026-01-03T09:00:%02dZ" % (place % 60 if place > 0 else 0), "revisedAt": None,
                     "owner": owner, "needs": [], "continues": None})
        decl.update(more)
        base = "phases/%s/" % phase_id
        self.file(base + "phase.json", decl, by=owner or ME, at=at)
        self.file(base + "run.json", dict({"stage": stage, "waitingOn": None, "reviewOn": None, "iterations": 0,
                                           "abandonedReason": None}, **(run or {})), by=owner or ME, at=at)
        for kind, number, entry in entries:
            when = "2026-01-07T09:00:%02dZ" % number
            path = "%s%s/20260107T0900%02dZ-%s.json" % (base, kind, number, entry.pop("by", owner or ME))
            self.file(path, entry, by=path[-11:-5], at=entry.pop("at", when))


def add_team(w):
    """A shared project in good order: owners, gates by file, a folded workstream, a hand-over, handoffs."""
    w.config("team", progress="repo")
    t = Shared(w, "team")
    t.goal("G1")
    t.goal("G2", status="UNADDRESSED", statusReason="later")
    t.goal("G3", text="Again", revisions=[{"text": "was", "at": "2026-01-04T09:00:00Z", "detail": "d"}])
    t.node("E1", "epic")
    t.node("W1", parent="E1", goals=["G1", "G3"])
    t.node("W2", status="DELIVERED", closedAt="2026-01-09T09:00:00Z")
    t.node("W3", goals=["G3"], needs=[need("W1", "2026-01-04T09:00:00Z")])
    t.phase("W1.1", 1, "human", promptPath="plan/prompts/W1.1-prompt.md", entries=[
        ("gates/ground", 1, {"gate": "ground", "verdict": "DONE", "artifact": "grounding.md"}),
        ("gates/plan", 2, {"gate": "plan", "verdict": "REJECTED", "artifact": None}),
        ("gates/plan", 3, {"gate": "plan", "verdict": "APPROVED", "artifact": "plan.md"}),
        ("gates/enact", 4, {"gate": "enact", "verdict": "N/A", "artifact": None}),
        ("friction", 5, {"kind": "gap", "detail": "first"}), ("friction", 4, {"kind": "rework", "detail": "earlier"}),
        ("questions", 1, {"question": "Q\u00e9?", "answer": "A", "resolvedBy": "agent"}),
        ("cap-lifts", 1, {"rounds": 2, "afterIteration": 3, "words": "go on"})])
    t.phase("W1.2", 2, "handed-over", run={"handedOverTo": "W1.2b", "handOverReason": "away"})
    t.phase("W1.2b", 3, "implementing", ANA, continues="W1.2", needs=[need("W1.1")])
    t.phase("W1.3", 4, "waiting", BO, run={"waitingOn": "G", "reviewOn": day(-2)})
    t.phase("W1.4", 5, "planned", BO, due=day(-2))
    t.phase("W3.1", 1, "planned", ANA)
    folded = []
    for number in (1, 2):
        held = phase("W2.%d" % number, number, "delivered", owner=ANA, revisedAt=None, needs=[], continues=None,
                     created="2026-01-02T10:00:0%dZ" % number, abandonedReason=None)
        held["gates"] = [dict(gate=name, verdict="DONE", artifact=None, by=ANA, machine=MACHINE, at=at) for name, at in
                         (("ground", "2026-01-03T09:00:00Z"), ("record", "2026-01-08T09:00:00Z"))]
        held["friction"] = [{"kind": "gap", "detail": "folded", "by": ANA, "machine": MACHINE, "at": "2026-01-03T09:00:00Z"}]
        held["corrections"], held["capLifts"] = [], []
        folded.append(held)
    t.file("closed/W2.json", {"ws": "W2", "phases": folded})
    t.file("phases/W2.1/corrections/20260110T090000Z-p-0002.json", {"text": "a later note"}, by=ANA,
           at="2026-01-10T09:00:00Z")
    t.file("acks/20260106T090000Z-p-0001.json", {"from": "0.0.1", "to": RUNNING, "detail": "read"})
    write(os.path.join(w.folder("team"), "plan", "prompts", "W1.1-prompt.md"), "brief\n")
    write(os.path.join(w.folder("team"), ".gitattributes"), "progress/**/*.patch -text\n")
    folder = os.path.join(w.folder("team"), "plan", "handoffs")
    write(os.path.join(folder, "p-0001-mine.md"), handoff("2026-01-06T09:00:00Z", "Me Myself (p-0001)"))
    write(os.path.join(folder, "p-0003-theirs.md"), handoff("2026-01-11T09:00:00Z", "B\u00f8 (p-0003)"))
    w.repo("team")
    write(os.path.join(t.dir, "phases", "W1.1", "artifacts", "plan.md"), "not committed\n")
    write(os.path.join(t.dir, "phases", "W1.1", "artifacts", "scratch", "x.txt"), "not counted\n")
    # A verdict bound by a relative folder, as a shared project stores it.
    head = w.git(w.folder("team"), "rev-parse", "HEAD")
    t.phase("W1.5", 6, "verifying", entries=[("gates/verify", 1, {
        "gate": "verify", "verdict": "PASS", "artifact": "verify-report.md", "binding": {
            "takenAt": "2026-01-07T09:00:00Z", "boundTo": "PASS", "folder": {}, "produced": {}, "trees": [
                {"name": "(project)", "dir": ".", "base": head, "count": 0, "digest": "", "files": {"a.txt": "deleted"}},
                {"name": "x", "dir": "../nowhere", "base": head, "count": 0, "digest": "", "files": {}}]}})])

    w.config("team-twice", progress="repo", git=False)
    t = Shared(w, "team-twice")
    t.node("W1")
    t.phase("W1.1", 1, "grounding")
    for path in (os.path.join(w.folder("team-twice"), "keel.json"), os.path.join(t.dir, "phases", "W1.1", "run.json")):
        text = read(path).replace('"progress": "repo"', '"progress": "repo", "progress": "repo"')
        write(path, text.replace('"stage": "grounding"', '"stage": "planned", "stage": "grounding"'))

    w.config("team-over", progress="repo", git=False)
    Shared(w, "team-over", status="concluded", statusReason="over", statusSetAt="2026-01-04T09:00:00Z")


def add_team_ordered(w):
    """A shared project with an order, ahead of its remote, some of whose keys an older keel dropped."""
    w.config("team-order", progress="repo")
    t = Shared(w, "team-order")
    t.goal("G1", revisions=[{"text": "was", "at": "2026-01-04T09:00:00Z", "detail": "d"}])
    t.node("W1", order=1, goals=["G1"])
    t.node("W2", order=2, needs=[need("W1", "2026-01-04T09:00:00Z")], kind="planning")
    t.node("W3", order=3)
    t.node("W4", order=4)
    t.node("W5", order=5)
    t.phase("W1.0", 1, "delivered", ANA, kind="plan")
    t.phase("W1.1", 2, "delivered", BO)
    t.phase("W3.1", 1, "planned", BO, order=3.5)
    t.phase("W4.0", 1, "handed-over", ANA, kind="plan", run={"handedOverTo": "W4.0b", "handOverReason": "r"})
    t.phase("W4.0b", 2, "delivered", ME, kind="plan", continues="W4.0")
    t.phase("W5.1", 1, "planned", ME, order=6)
    t.phase("W5.2", 2, "handed-over", ME, order=7, run={"handedOverTo": "W5.2b", "handOverReason": "r"})
    t.phase("W5.2b", 3, "planned", ANA, continues="W5.2")
    w.repo("team-order")
    t.goal("G1")
    t.node("W2")
    t.node("W3", needs=[])
    t.phase("W5.1", 1, "planned", ME)
    w.commit("team-order", "an older keel wrote these")
    t.node("W4")


def add_team_merged(w):
    """What two people's writes can leave after a merge: each rule one writer would have been refused."""
    w.config("team-merge", progress="repo")
    t = Shared(w, "team-merge", people=[(ME, "Me Myself", [MACHINE, "OLD-NAME"]), (ANA, "Ana", ["m-22222222"]),
                                        (BO, "Bo", ["m-22222222", "OTHER-PC", "THIRD-PC"])])
    t.node("E9", "epic", "E404")
    t.node("W1", goals=["G404"])
    t.node("W2", status="DELIVERED")
    t.node("W3", needs=[need("W4")])
    t.node("W4", needs=[need("W3"), need(GONE)])
    t.phase("W1.1", 1)
    t.phase("W1.2", 1, "planned", ANA)
    t.phase("W1.3", 2, needs=[need("W1.4")])
    t.phase("W1.4", 3, needs=[need("W1.3"), need("W1.99"), need(LOST)])
    t.phase("W1.5", 4, needs=[need("W1.6")])
    t.phase("W1.6", 5, needs=[need("W1.7")])
    t.phase("W1.7", 6, needs=[need("W1.5")])
    t.phase("W2.1", 1, "grounding")
    t.phase(LONE + ".1", 1, "planned", "p-9999", continues=LONE + ".0")
    t.phase("W3.1", 7, "planned", ANA)
    t.phase("W4.1", 8, "planned", BO, entries=[("gates/ground", 1, {"gate": "ground", "verdict": "DONE", "by": ANA})])
    t.phase("W1.8", 9, "grounding", BO, entries=[
        ("gates/ground", 1, {"gate": "ground", "verdict": "DONE", "by": ANA}),
        ("gates/plan", 2, {"gate": "plan", "verdict": "APPROVED", "by": ANA})])
    w.repo("team-merge")
    elsewhere = w.folder("team-merge-elsewhere")
    w.git(w.projects, "clone", "-q", "../r/team-merge.git", elsewhere)
    w.git(elsewhere, "commit", "-q", "--allow-empty", "-m", "theirs")
    w.git(elsewhere, "push", "-q", "origin", "main")
    w.git(w.folder("team-merge"), "fetch", "-q")

    w.config("team-order-clash", progress="repo", git=False)
    t = Shared(w, "team-order-clash")
    for number, place in ((1, 1), (2, 1.0), (3, 2), (4, 2), (5, 2)):
        t.node("W%d" % number, order=place)
        t.phase("W%d.1" % number, 1)
    for number, made in ((2, "2026-01-08T09:00:00Z"), (3, "2026-01-08T10:00:00Z"), (4, "2026-01-08T11:00:00Z")):
        t.phase("W5.%d" % number, number, "planned", ANA, kind="replan", created=made)
        if number < 4:
            t.phase("W1.%d" % number, number, "planned", ANA, kind="replan", created=made)

    # Cycles that hold one item alone: a workstream that needs its own phase, a phase that needs itself.
    w.config("team-self", progress="repo", git=False)
    t = Shared(w, "team-self")
    t.node("W1", needs=[need("W1.1")])
    t.node("W2")
    t.node("W3", needs=[need("W3")])
    t.phase("W1.1", 1)
    t.phase("W2.1", 1, needs=[need("W2.1")])
    t.phase("W2.2", 2)
    w.config("team-stranger", progress="repo")
    t = Shared(w, "team-stranger", people=[(ANA, "Ana", ["m-22222222"]), (BO, "Bo", ["m-33333333"])])
    t.node("W1")
    t.phase("W1.1", 1, "planned", ANA)
    w.repo("team-stranger")
    w.git(w.folder("team-stranger"), "checkout", "-q", "--detach")

    w.config("team-unpulled", progress="repo")
    t = Shared(w, "team-unpulled", people=[(ME, "Me Myself", [COMPUTER]), (ANA, "Ana", ["m-22222222"])])
    t.node("W1")
    t.node("W2")
    t.phase("W1.1", 1)
    t.phase("W2.1", 1, "planned", ANA)
    t.phase("W2.2", 1, "planned", ANA)
    w.repo("team-unpulled")
    elsewhere = w.folder("team-unpulled-elsewhere")
    w.git(w.projects, "clone", "-q", "../r/team-unpulled.git", elsewhere)
    w.git(elsewhere, "commit", "-q", "--allow-empty", "-m", "theirs")
    w.git(elsewhere, "push", "-q", "origin", "main")

    w.config("team-bad", progress="repo", git=False)
    t = Shared(w, "team-bad")
    write(os.path.join(t.dir, "nodes", "W1.json"), "")
    w.config("team-none", progress="repo", git=False)


# ------------------------------------------------------------- edited by hand --

LOST_LINES = {"phase": ("phases/W1.1/phase.json", "id"), "node": ("nodes/W1.json", "id"), "goal": ("goals/G1.json", "id"),
              "person": ("people/p-0001.json", "id"), "gate": ("closed/W2.json", "gate")}
# How the PowerShell tool stores the root of a project on a network share: its provider's name, then the path.
PROVIDER = "Microsoft.PowerShell.Core\\FileSystem::"
HAND_REPOS = {"slash": '{"b": {"path": "../lib-other"}, "c": {"path": "..\\new-app"}}', "list": '["../lib-other"]',
              "lists": '["a", "b"]', "nested": "[[]]", "none": "[]", "text": '"../lib-other"',
              "rows": '[{"b": {"path": "../lib-other"}}]',
              "left": '{"b": {"path": "<path to the repo>"}}'}


def widen(path):
    """The file as Windows PowerShell's '>' saves it."""
    write(path, read(path).encode("utf-16"))


def hide(path):
    ctypes.WinDLL("kernel32").SetFileAttributesW(ctypes.c_wchar_p(path), 2)


def add_by_hand(w):
    """What people do to the files themselves: another encoding, a mistyped repo, a line lost in a merge, a hidden file."""
    for name, repos in HAND_REPOS.items():
        write(os.path.join(w.folder("hand-" + name), "keel.json"), '{"title": "x", "repos": %s}' % repos)
    w.config("hand-wide", repos={"other": {"path": "../lib-other"}}, git=False)
    w.state("hand-wide", nodes=[node("W1")], phases=[phase("W1.1")])
    widen(os.path.join(w.folder("hand-wide"), "keel.json"))
    widen(os.path.join(w.keel, "projects", "hand-wide", "state.json"))

    def team(name):
        w.config(name, progress="repo", git=False)
        shutil.copytree(os.path.join(w.folder("team"), "progress"), os.path.join(w.folder(name), "progress"))
        return lambda path: os.path.join(w.folder(name), "progress", *path.split("/"))

    inside = team("hand-wide-team")
    widen(os.path.join(w.folder("hand-wide-team"), "keel.json"))
    widen(inside("project.json"))
    widen(inside("phases/W1.1/phase.json"))
    inside = team("hand-hidden")
    hide(inside("goals/G1.json"))
    hide(inside("phases/W1.1"))
    for what, (path, key) in LOST_LINES.items():
        inside = team("hand-lost-" + what)
        write(inside(path), re.sub(r'(?m)^ *"%s": "[^"]*",\n' % key, "", read(inside(path)), count=1))


# ------------------------------------------------------- ids in another case --
# The old tool finds an id in any case and stores it as it was typed, so W2.1 may be declared w2.1 and named either
# way. Each project below is a copy of one above: in "-low" every id is declared in small letters and named in
# capitals; in "-mix" every second word, of the ids and of the fixed words beside them, is in the other case.

RECASED = ("alpha beta walk-held walk-plan walk-close walk-lost replan tie held twice team team-order team-merge "
           "team-order-clash team-self selves").split()
_NAMED = ("ws", "parent", "goals", "continues", "handedOverTo", "owner")
_WORDS = ("role", "status", "stage", "kind")


class Recase:
    def __init__(self, style):
        self.style, self.count = style, 0

    def text(self, value, declared=False):
        self.count += 1
        if self.style == "low":
            return value.lower() if declared else value
        return value.swapcase() if self.count % 2 else value

    def held(self, value, key=""):
        if isinstance(value, dict):
            return {k: self.held(v, k if k != "id" or key != "needs" else "need") for k, v in value.items()}
        if isinstance(value, list):
            return [self.held(v, key) for v in value]
        if not isinstance(value, str) or (key in _WORDS and self.style == "low"):
            return value
        return self.text(value, key == "id") if key in _NAMED + _WORDS + ("id", "need") else value


def add_recased(w):
    for name in RECASED:
        for style in ("low", "mix"):
            new, case = "%s-%s" % (name, style), Recase(style)
            shared = os.path.join(w.folder(name), "progress")
            if not os.path.isdir(shared):
                held = json.loads(read(os.path.join(w.keel, "projects", name, "state.json")))
                w.config(new, git=False)
                w.state(new, **{k: case.held(held[k], k) for k in ("goals", "nodes", "phases")})
                continue
            w.config(new, git=False, progress="repo")
            for folder, folders, names in os.walk(shared):
                folders.sort()
                for file in sorted(names):
                    path = os.path.relpath(os.path.join(folder, file), shared).split(os.sep)
                    text = read(os.path.join(folder, file))
                    if file.endswith(".json"):
                        held = json.loads(text)
                        people = path[0] == "people"  # an owner is found by the person's id as it is written there
                        text = dump(held if people or path[0] == "project.json" else case.held(held)) + "\n"
                    if path[0] in ("goals", "nodes", "phases", "closed"):
                        path[1] = path[1].lower() if style == "low" else path[1]
                    write(os.path.join(w.folder(new), "progress", *path), text)


# ------------------------------------------------------------ the machine's stores --

GH_ANSWERS = {
    "visibility": {"octo/public": "PUBLIC", "octo/private": "PRIVATE", "octo/inside": "INTERNAL", "octo/odd": "what?"},
    "issues": {"octo/private#7": "[signal:gap] An old one that moved", "octo/private#8": "Another title",
               "octo/private#30": "[signal:refusal] It refused. Twice.", "octo/private#31": "[signal:refusal] It  refused.",
               "octo/private#32": "Something else", "octo/private#33": None}}

FAKE_GH = r'''"""Stands in for gh: answers from answers.json, logs each call, and reaches nothing."""
import json, os, sys
here = os.path.dirname(os.path.abspath(__file__))
args = sys.argv[1:]
with open(os.environ["KEEL_FAKE_GH_LOG"], "a", encoding="utf-8") as log:
    log.write(json.dumps(args) + "\n")
    sent = sys.stdin.buffer.read().decode("utf-8").replace("\r\n", "\n") if "--input" in args else ""
    log.write(sent)
answers = json.load(open(os.path.join(here, "answers.json"), encoding="utf-8"))
if args[:2] == ["repo", "view"] and args[2] in answers["visibility"]:
    print(answers["visibility"][args[2]])
elif args[:2] == ["issue", "view"] and args[4] + "#" + args[2] in answers["issues"]:
    title = answers["issues"][args[4] + "#" + args[2]]
    if title is not None:
        print(json.dumps({"number": int(args[2]), "title": title, "state": "OPEN", "url": "u"}))
elif args[:3] == ["api", "--method", "POST"] or args[:2] == ["issue", "close"]:
    what = "close" if args[0] == "issue" else args[3].rsplit("/", 1)[1]
    if os.environ.get("KEEL_FAKE_GH_FAIL") == what:
        sys.stderr.write("HTTP 422: it was refused, caf\u00e9\n")
        sys.exit(1)
    count = os.path.join(here, "count.txt")
    number = 100 + (os.path.getsize(count) if os.path.exists(count) else 0)
    if what == "issues":
        open(count, "ab").write(b"x")
        print("%d\nhttps://github.com/%s/%d" % (number, args[3][6:], number))
    elif what == "comments":
        print("https://github.com/%s#c1" % args[3][6:])
else:
    sys.stderr.write("GraphQL: could not resolve to that thing\n")
    sys.exit(1)
'''


def signal(number, project="alpha", kind="gap", state="OPEN", **more):
    held = {"id": "S%04d" % number, "project": project, "phase": "W1.1", "kind": kind, "state": state,
            "detail": "Detail of signal %d. And a second sentence." % number, "evidence": "line one\nline two",
            "evidenceMode": "literal", "created": "2026-01-10T09:00:00", "machine": COMPUTER, "keelVersion": "0.0.1",
            "release": "0.1.0"}
    held.update(more)
    return held


def add_stores(w, codes=True):
    seen = {"project": "beta", "phase": "W2.1", "at": "2026-01-12T09:00:00Z", "detail": "again", "evidence": "e",
            "evidenceMode": "literal", "keelVersion": "0.0.2"}
    judged = {"at": "2026-01-13T09:00:00", "phase": "W1.1", "detail": "judged"}
    link = "https://github.com/%s/issues/%d"
    rows = [
        signal(1), signal(2, "beta", "unsafe", title="A given title"),
        signal(3, "Alpha", "friction", issue=3, issueUrl=link % ("octo/private", 3), pushedAt="2026-01-11T09:00:00Z"),
        signal(4, "team", "gap", issue=4, issueUrl=link % ("octo/public", 4), sightings=[seen, dict(seen, commentedAt="x")]),
        signal(5, "beta", "gap", sightings=[dict(seen, at="2026-01-12T09:00:00"),
        dict(seen, detail="C:\\%s\\x here" % "Users")]),
        signal(6, kind="wrong-doc", state="PROMOTED", resolution="fixed", addresses="defect", resolvedAs="PROMOTED",
               instanceFixes=[{"at": "2026-01-12T09:00:00Z", "detail": "one place"}], issue=6),
        signal(7, detail="An old one that moved", issue=7, issueUrl=link % ("octo/old", 7)),
        signal(8, "beta", issue=8, issueUrl=link % ("Octo/Old", 8), issueTitle="Kept title"),
        signal(9, "beta", state="REFILED", refiledInto=sid(10), resolution="in new words", issue=9,
               issueUrl=link % ("octo/old", 9) + "/"),
        signal(10, "far", "gap", origin={"issueTitle": "Theirs"}, issue=10, issueUrl=link % ("octo/public", 10)),
        signal(11, judgements=[dict(judged, **{"as": "DEPRIORITISED"}),
                               dict(judged, **{"as": "DEPRIORITISED", "reviewOn": day(0), "addresses": "instance"})]),
        signal(12, judgements=[dict(judged, **{"as": "DEPRIORITISED", "carriedFrom": sid(9)})]),
        signal(13, judgements=[dict(judged, **{"as": "CONFIRMED", "reviewOn": day(30)}),
                               dict(judged, **{"as": "CONFIRMED", "reviewOn": "soon"}),
                               dict(judged, **{"as": "CONFIRMED"})]),
        signal(14, "gamma\u00e9", "refusal", detail="It refused. Twice.", evidence="on %s, with fixture-pc" % COMPUTER),
        signal(15, detail="Names PRIVATEWORD and Whole, not Wholesome, at /c/%s/someone and D:\\\\%s\\\\x" % (("Users",) * 2),
               title="Has privateword"),
        signal(16, detail="   \n second line", phase="W2.1"),
        signal(17, detail="A first sentence that runs on well past the eighty characters a title may have, and more. End"),
        signal(18, detail="x" * 300), signal(19, detail="\U0001f600" * 45 + " tail", kind="friction")]
    for row in rows:
        write(os.path.join(w.keel, "signals", row["id"] + ".json"), dump(row), bom=row["id"] < sid(9))
    write(os.path.join(w.keel, "signals", sid(98) + ".json"), "{ broken")
    if codes:
        write(os.path.join(w.keel, "machine-code.txt"), MACHINE)
        write(os.path.join(w.keel, "project-codes.json"), dump({"projects": [
            {"project": name, "code": "proj-0000000%d" % i, "nameAllowed": i == 2,
             "allowedAt": "2026-01-09T09:00:00" if i == 2 else None}
            for i, name in enumerate(("ALPHA", "beta", "gamma\u00e9", "team", "only-coded"), 1)]}))
    write(os.path.join(w.keel, "private-names.txt"),
          "# names\n\nprivateword\nword:Whole\nword:\ncaf\u00e9\nquote\"d\n  word: Second \n")
    write(os.path.join(w.keel, "signals-target.txt"), "octo/private\r\n")
    item = {"from": "alpha", "to": "beta", "title": "Do this", "detail": "line one\r\nline two", "state": "SENT",
            "created": "2026-01-10T09:00:00Z", "keelVersion": "0.0.1", "fromPhase": "W1.1"}
    items = [item, dict(item, **{"from": "beta", "to": "Alpha", "fromPhase": None}),
             dict(item, state="ACCEPTED", into="W4", answeredAt="2026-01-11T09:00:00"),
             dict(item, state="DECLINED", reason="not\n ours", answeredAt="2026-01-11T09:00:00Z"),
             dict(item, **{"from": "team", "to": "alpha"})]
    for number, held in enumerate(items, 1):
        write(os.path.join(w.keel, "items", "I%04d.json" % number), dump(dict(held, id="I%04d" % number)))
    write(os.path.join(w.keel, "items", "I0099.json"), "")


def set_times(root):
    """The same write times in both copies, in name order, for the rules that take the file written last."""
    for folder, folders, names in os.walk(root):
        folders[:] = [f for f in folders if f != ".git"]
        for place, name in enumerate(sorted(names)):
            when = 1767000000 + place
            os.utime(os.path.join(folder, name), (when, when))


def build(root, kind):
    w = World(root)
    if kind == "full":
        for part in (add_alpha, add_ordered, add_small, add_team, add_team_ordered, add_team_merged,
                     add_recased, add_by_hand):
            part(w)
        add_stores(w)
    else:  # a state home with no codes yet, so that a preview makes them
        w.config("beta", git=False)
        w.state("beta", nodes=[node("W2")], phases=[phase("W2.1")])
        add_stores(w, codes=False)
    set_times(w.home)
    return w


# ===================================================================== the cases ==

class Case:
    def __init__(self, name, args, where="", mode="exact", world="full", first=None, **env):
        self.name, self.args, self.where, self.mode, self.world = name, args, where, mode, world
        self.first, self.env = first, env


def forms():
    """Every form that only reads, on a project of every kind."""
    plain = ("alpha beta walk-plan walk-close walk-held walk-wait walk-lost walk-done replan over over-bare empty tie waits "
             "held done nobrief masked twice loose odd selves").split()
    shared = "team team-over team-order team-merge team-order-clash team-stranger team-unpulled team-twice team-self".split()
    out = [Case("help", []), Case("help, blank verb", [" "]), Case("list", ["list"]), Case("list json", ["list", "-Json"])]
    for name in plain + shared:
        for verb in ("status", "tree", "goal-coverage", "order"):
            out.append(Case("%s in %s" % (verb, name), [verb], name))
        for more in (["-Actionable"], ["-Report", "-Remote"]):
            out.append(Case("status %s in %s" % (" ".join(more), name), ["status"] + more, name))
    for name in ["%s-%s" % (name, style) for name in RECASED for style in ("low", "mix")]:
        for args in (["status"], ["status", "-Actionable"], ["status", "-Report"], ["tree"], ["goal-coverage"], ["order"]):
            out.append(Case("%s in %s" % (" ".join(args), name), args, name))
        out.append(Case("status -Phase in " + name, ["status", "-Phase", "w1.2"], name))
    for name in ("alpha", "beta", "empty", "team", "team-order", "team-merge", "twice", "loose", "team-twice"):
        for more in (["-Brief"], ["-Json"], ["-Report"]):
            out.append(Case("status %s in %s" % (more[0], name), ["status"] + more, name))
        for more in ([], ["-Json"]):
            out.append(Case("resolve %s in %s" % (more, name), ["resolve"] + more, name))
        out += [Case("repos in " + name, ["repos"], name), Case("items in " + name, ["items"], name),
                Case("blocked status in " + name, ["status"], name, KEEL_OUTWARD="block"),
                Case("blocked report in " + name, ["status", "-Report", "-Remote"], name, KEEL_OUTWARD="block")]
    for phase_id, name in (("W1.1", "alpha"), ("W2.1", "alpha"), ("w1.7", "alpha"), ("W1.1", "team"), ("W2.1", "team")):
        for more in ([], ["-Actionable"], ["-Json"]):
            out.append(Case("status -Phase %s %s in %s" % (phase_id, more, name), ["status", "-Phase", phase_id] + more,
                            name))
    for verb in ("resolve", "repos", "status", "tree", "goal-coverage", "order", "items"):
        out.append(Case(verb + " -Path", [verb, "-Path", "{p}\\alpha\\src"], ""))
        out.append(Case(verb + " in a worktree", [verb], "alpha-tree"))
    out += [
        Case("resolve json in a worktree", ["resolve", "-Json"], "alpha-tree"),
        # Git writes a line to this file each time it is started. The second is the control.
        Case("resolve in a worktree, no git started", ["resolve"], "alpha-tree", GIT_TRACE="{root}\\trace-none.txt"),
        Case("repos in a worktree, git started", ["repos"], "alpha-tree", GIT_TRACE="{root}\\trace-some.txt"),
        Case("resolve -Path with slashes", ["resolve", "-Path", "{p}/alpha/src/"]),
        Case("resolve from a subfolder", ["RESOLVE"], "alpha\\plan\\prompts"),
        Case("order with an empty id", ["order", "-Id", ""], "beta"),
        Case("resolve from the user's folder", ["resolve", "-Path", "~"]),
        Case("resolve from below the user's folder", ["resolve", "-Path", "~\\none"]),
        Case("sandboxed status", ["status"], "alpha", KEEL_OUTWARD=None),
        Case("sandboxed shared status", ["status"], "team", KEEL_OUTWARD=" "),
        Case("an unknown outward setting", ["status"], "beta", KEEL_OUTWARD="maybe"),
        Case("no git", ["status"], "alpha", PATH="{root}\\bin;C:\\Windows\\System32"),
        Case("no git, shared", ["status"], "team", PATH="{root}\\bin;C:\\Windows\\System32"),
        Case("no git, repos", ["repos"], "alpha", PATH="{root}\\bin;C:\\Windows\\System32"),
        Case("this machine by its name alone", ["status"], "team-unpulled", world="full", COMPUTERNAME="fixture-pc"),
        Case("signals", ["signals"]), Case("signals -Cluster", ["signals", "-Cluster"]),
        Case("signals -Brief", ["signals", "-Brief"]), Case("signals of a kind", ["signals", "-Kind", "Gap"]),
        Case("signals of a project", ["signals", "-Project", "alpha"]),
        Case("signals of one project, clustered", ["signals", "-Project", "alpha", "-Cluster"]),
        Case("signals of no project", ["signals", "-Project", "nobody"]),
        Case("one signal", ["signals", "-Id", sid(11).lower()]),
        Case("one signal, filtered out", ["signals", "-Id", sid(2), "-Project", "alpha"]),
        Case("item, sent", ["items", "-Id", "I0001"], "beta"), Case("item, taken", ["items", "-Id", "I0003"], "beta"),
        Case("item, declined", ["items", "-Id", "I0004"], "beta"), Case("item, no phase", ["items", "-Id", "i0002"], "beta"),
        Case("signals-target", ["signals-target"]), Case("signals-name", ["signals-name"]),
        Case("push preview", ["signals-push"]), Case("push preview, blocked", ["signals-push"], KEEL_OUTWARD="block"),
        Case("push preview, sandboxed", ["signals-push"], KEEL_OUTWARD=None),
        Case("push preview to a public repo", ["signals-push", "-Repo", "octo/public"]),
        Case("push preview, internal repo", ["signals-push", "-Repo", " octo/inside ", "-Id", sid(2)]),
        Case("push preview, odd answer", ["signals-push", "-Repo", "octo/odd", "-Id", sid(2)]),
        Case("push preview, no such repo", ["signals-push", "-Repo", "octo/none", "-Id", sid(2)]),
        Case("push preview, cleared", ["signals-push", "-Id", sid(15).lower(), "-Clearance", "they said so"]),
        Case("push preview, sighting only", ["signals-push", "-Id", sid(4)]),
        Case("push preview makes the codes", ["signals-push", "-Id", sid(2)], world="bare"),
        Case("push preview of all makes the codes", ["signals-push"], world="bare"),
        Case("signals-name with no codes", ["signals-name"], world="bare"),
        Case("items with no codes", ["status"], "beta", world="bare"),
        Case("relink", ["signals-relink", "-From", "octo/old"]),
        Case("relink, one named", ["signals-relink", "-From", " OCTO/old", "-Id", sid(7) + ", " + sid(8), "-Repo",
        "octo/private"]),
        Case("relink, none", ["signals-relink", "-From", "octo/never"]),
        Case("attach, old title", ["signals-relink", "-Issue", "30", "-Id", sid(14)]),
        Case("attach, short title", ["signals-relink", "-Issue", "31", "-Id", sid(14).lower()]),
        Case("attach, other title", ["signals-relink", "-Issue", "32", "-Id", sid(14)]),
        Case("a store with nothing in it: list", ["list"], world="none"),
        Case("a store with nothing in it: list json", ["list", "-Json"], world="none"),
        Case("a store with nothing in it: signals", ["signals"], world="none"),
        Case("a store with nothing in it: names", ["signals-name"], world="none"),
        Case("a store with nothing in it: target", ["signals-target"], world="none"),
        Case("a store with nothing in it: push", ["signals-push", "-Repo", "octo/public"], world="none"),
        Case("a target that is no repo", ["signals-target"], world="badtarget"),
        Case("status with no target", ["list"], world="badtarget")]
    for name in HAND_REPOS:
        if name not in ("slash", "left"):
            out.append(Case("repos written as " + name, ["repos"], "hand-" + name))
    for name in ("hand-wide", "hand-wide-team", "hand-hidden", "hand-lost-person"):
        for args in (["status"], ["tree"], ["order"], ["goal-coverage"], ["status", "-Report"], ["repos"]):
            out.append(Case("%s in %s" % (" ".join(args), name), args, name))
    for world in ("wide", "hidden"):
        for args in (["list"], ["signals"], ["signals-push"], ["signals-name"], ["items"], ["status"]):
            out.append(Case("%s, a %s state home" % (args[0], world), args, "beta", world=world, KEEL_OUTWARD="block"))
    for path in ("{p}\\alpha.", "{p}\\alpha\\ ", "{p}\\alpha.\\plan", "...", ".. "):
        for verb in ("resolve", "status"):
            out.append(Case("%s -Path %s" % (verb, ascii(path)), [verb, "-Path", path], "alpha"))
    for path in ("./", ".\\", "../", "..\\", "../../", "./../", ".//", "..//", "../../src/", "./../../src/../"):
        for verb in ("resolve", "status"):
            out.append(Case("%s -Path %s from below" % (verb, path), [verb, "-Path", path], "alpha\\plan\\prompts"))
            out.append(Case("%s -Path %s" % (verb, path), [verb, "-Path", path], "alpha"))
    return out


def refusals():
    """Every way these forms refuse. The number of them is printed, so that one left out shows."""
    out = []
    finders = ("resolve", "repos", "status", "tree", "goal-coverage", "order", "items")
    for verb in finders:
        out.append(Case(verb + ", no project", [verb], "..\\nothing here"))
        out.append(Case(verb + ", no such -Path", [verb, "-Path", "{p}\\no such folder"]))
    for path in ('"{p}\\alpha"', "\t{p}\\alpha", "{p}\\alpha ", "..\\alpha ", "zz:\\a|b"):
        out.append(Case("resolve -Path " + ascii(path), ["resolve", "-Path", path], "alpha"))
    for verb in ("status", "tree", "goal-coverage", "order"):
        out += [Case(verb + ", no state", [verb], "nostate"), Case(verb + ", no project.json", [verb], "team-none"),
                Case(verb + ", unreadable progress file", [verb], "team-bad")]
    for verb in finders + ("list", "signals", "signals-name", "signals-push", "signals-relink", "nonsense"):
        out.append(Case(verb + ", malformed -Repo", [verb, "-Repo", "not a repo"], "alpha"))
    for args in (["-Phase", "W1"], ["-Phase", "W1.99"], ["-Phase", "W1.99", "-Json"], ["-Report", "-Json"],
                 ["-Report", "-Actionable"], ["-Remote"], ["-Phase", "x\u00e9"]):
        out.append(Case("status " + ascii(args), ["status"] + args, "alpha"))
    push, relink = "signals-push", "signals-relink"
    for args in (["nonsense"], ["Nonsense\u00e9"], ["signals", "-Kind", "odd"], ["signals", "-Id", "S1"],
                 ["signals", "-Id", sid(404)], ["items", "-Id", "I1"], ["items", "-Id", "I0404"], ["items", "-Id", "I0099"],
                 [push, "-Clearance", "why"], [push, "-Clearance", " ", "-Id", sid(2)], [push, "-Id", "2"],
                 [push, "-Id", sid(404)], [push, "-Id", sid(6)], [push, "-Id", sid(3)], [relink], [relink, "-From", "x"],
                 [relink, "-From", "octo/private"], [relink, "-From", "octo/old", "-Id", "S0007,7"],
                 [relink, "-From", "octo/old", "-Id", sid(1)], [relink, "-Issue", "5", "-From", "octo/old"],
                 [relink, "-Issue", "-5", "-Id", sid(1)], [relink, "-Issue", "5"], [relink, "-Issue", "5", "-Id", "1"],
                 [relink, "-Issue", "5", "-Id", sid(404)], [relink, "-Issue", "5", "-Id", sid(6)],
                 [relink, "-Issue", "5", "-Id", sid(3)], [relink, "-Issue", "3", "-Id", sid(1)],
                 [relink, "-Issue", "77", "-Id", sid(1)], [relink, "-Issue", "33", "-Id", sid(1)]):
        out.append(Case(ascii(args), args, "alpha"))
    for args in ([push], [relink, "-From", "octo/old"], [relink, "-Issue", "5", "-Id", sid(1)]):
        out.append(Case(ascii(args) + ", no gh", args, PATH="C:\\Windows\\System32"))
        out.append(Case(ascii(args) + ", no destination", args, world="badtarget"))
    # A send is refused before anything is written, so it runs in a copy of its own only to show that.
    args = [push, "-Apply", "-Id", sid(12)]
    out.append(Case(ascii(args) + ", no gh", args, world="alone", PATH="C:\\Windows\\System32"))
    for args in ([relink, "-From", "octo/old"], [relink, "-Issue", "5", "-Id", sid(1)]):
        out.append(Case(ascii(args) + ", blocked", args, KEEL_OUTWARD="block"))
    for args in ([push, "-Id", sid(50)], [relink, "-Issue", "5", "-Id", sid(50)]):
        out.append(Case(ascii(args) + ", empty record", args, world="badtarget", first=sid(50)))
    for args, world in ((["signals-name"], "full"), ([push], "full"), ([relink, "-From", "octo/old"], "full")):
        out.append(Case(ascii(args) + ", while another command writes", args, world="locked"))
    for args in (["-Json"], ["-Report"], ["-Phase", "W1.1"], ["-Actionable", "-Phase", "W1.1"]):
        out.append(Case("empty state file, " + ascii(args), ["status"] + args, "beta",
                        "message" if args == ["-Report"] else "exact", world="nullstate"))
    out += [Case(verb + ", empty state file", [verb], "beta", how, world="nullstate")
            for verb, how in (("tree", "message"), ("order", "message"), ("goal-coverage", "exact"))]
    out += [Case("codes store that is not one", ["signals-name"], world="badtarget"),
            Case("push with a bad codes store", [push, "-Repo", "octo/public"], world="badtarget"),
            Case("push with a bad machine code", [push, "-Repo", "octo/public", "-Id", sid(2)], world="badcode")]
    return out


def bindings():
    """Command lines PowerShell cannot bind, and errors it raises itself: exit code and message only."""
    out = [Case("binding: " + ascii(args), args, "alpha", "message") for args in (
        ["status", "-Nope"], ["status", "-P", "x"], ["status", "-Phase"], ["status", "-Phase", "W1.1", "-Phase", "W1.2"],
        ["status", "extra"], ["signals-relink", "-Issue", "abc"], ["signals-relink", "-Issue", "99999999999"],
        ["status", "-Json:yes"], ["status", "-Phase", "-Json"],
        ["status", "-ErrorAction", "zz"], ["status", "-WarningAction", "s"], ["status", "-ErrorAction", "9"],
        ["status", "-ErrorAction", "Suspend"], ["status", "-OutBuffer", "-1"], ["status", "-WarningAction", "Suspend"],
        ["status", "-OutBuffer", "x"], ["status", "-OutVariable", ""], ["status", "-ErrorVariable", "+"],
        ["status", "---Phase", "W1.1"], ["status", "-RunOrder", "0x1FFFFFFFF"], ["status", "-ErrorAction", "stop,zz"],
        ["status", "-ErrorAction", "stop,suspend"], ["status", "-WarningAction", "Ignore,stop"],
        ["status", "-ErrorAction", "continue,ignore"], ["status", "-ErrorAction", "sto,continue"],
        ["status", "-Issue", "-0x1"], ["status", "-Issue", "0x"], ["status", "-Issue", "0x1g"], ["status", "-Issue", "#zz"],
        ["status", "-Issue", "1e10"], ["status", "-Issue", "0x-1"], ["tree", "-Issue", " "], ["tree", "-OutBuffer", "\t"],
        # Two faults on one line, and which is named; two hyphens with a colon; the types of a missing value.
        ["status", "-Nope", "-Phase"], ["status", "-Nope", "-RunOrder", "x"], ["status", "-zz", "-P", "x"],
        ["status", "extra", "-Nope"], ["status", "-Nope", "extra", "more"], ["status", "-P:x", "-Phase"],
        ["status", "-Phase:W1.1", "-pha:x"], ["status", "--Phase:W1.1"], ["status", "--Phase:", "W1.1"],
        ["signals", "--Kind:gap"],
        ["tree", "-ErrorAction"], ["tree", "-ErrorAction", " "], ["tree", "--ErrorAction:"], ["tree", "--OutBuffer:"],
        ["tree", "-ErrorVariable", "a:b"], ["tree", "-Verbose:x"], ["tree", "--%", "x"], ["tree", "x", "--%"],
        ["tree", "-RunOrder", "5\x1f"], ["tree", "-\x1f"], ["tree", "-Issue", "\x1f"], ["status", "-Path", "\x1f"],
        ["signals", "-Id", sid(2) + "\n"], ["signals-push", "-Id", sid(2) + "\n"], ["items", "-Id", "I0001\n"],
        ["signals-relink", "-Issue", "5", "-Id", sid(2) + "\n"])]
    out += [Case("PowerShell's own: a line lost in a merge, %s, %s" % (what, verb), [verb], "hand-lost-" + what, "message")
            for what in LOST_LINES if what != "person" for verb in ("status", "tree", "order")]
    out += [Case("PowerShell's own: a repo's path it cannot read, " + name, ["repos"], "hand-" + name, "message")
            for name in ("slash", "left")]
    out.append(Case("PowerShell's own: a -Path it cannot read", ["status", "-Path", "a|b"], "alpha", "message"))
    out += [Case("PowerShell's own: a list entry that is no object, %s, %s" % (verb, world), [verb], "beta", "message",
                 world=world) for verb in ("status", "list", "tree") for world in ("badnode", "badphase")
            if (verb, world) not in (("list", "badnode"), ("status", "badphase"))]
    out += [Case("PowerShell's own: a state file that is not JSON, " + verb, [verb], "beta", "message", world="badjson")
            for verb in ("status", "list", "tree", "order", "goal-coverage", "signals-name")]
    out += [Case("PowerShell's own: an empty state file, " + " ".join(args), args, "beta", "message", world="nullstate")
            for args in (["status"], ["list"], ["list", "-Json"])]
    out.append(Case("PowerShell's own: an empty signal file", ["status"], "beta", "message", world="badtarget"))
    out += [Case("PowerShell's own: a due date that is none", ["status"], "baddate", "message"),
            Case("a common option that changes nothing", ["tree", "-ErrorAction", "silent"], "alpha"),
            Case("two actions in one", ["tree", "-WarningAction", "stop,continue"], "alpha"),
            Case("a number written as a colour is", ["signals-relink", "-Issue", "#5", "-Id", sid(1)], "alpha"),
            Case("a hexadecimal number whose top bit is set", ["tree", "-RunOrder", "0xFFFFFFFF"], "alpha"),
            *(Case("a short name the script's own option wins, " + short, ["tree", short, "x"], "alpha")
              for short in ("-De", "-V", "-Ve", "-Ver", "-In")),
            *(Case("a dash alone, " + ascii(args), args, "alpha")
              for args in (["tree", "-"], ["tree", "- "], ["signals", "-Project", "- "], ["tree", "-RunOrder", "- "],
                   ["tree", "-:"])),
            Case("two hyphens and a colon as a value", ["signals", "-Project", "--Id:x"], "alpha"),
            Case("a switch set to nothing", ["status", "--Json:"], "alpha"),
            Case("a writing switch set to nothing", ["order", "--First:"], "alpha"),
            Case("a writing switch set to nothing, preview", ["signals-push", "--Apply:"], "alpha"),
            Case("a value with a dash and a blank after it", ["signals", "-Project", "-x "], "alpha"),
            Case("a line that binds oddly", ["status", "-phase:W1.1", "-bri"], "alpha"),
            Case("a value with a dash", ["signals", "-Project", "-x"], "alpha"),
            Case("a loose --%", ["tree", "--%"], "alpha"), Case("--% before the verb", ["--%", "tree"], "alpha"),
            Case("--% as a value", ["signals", "-Project", "--%"], "alpha"),
            Case("a device as a path", ["tree", "-Path", "nul"], "alpha"),
            Case("a console as a path", ["tree", "-Path", "con"]),
            Case("a phase id with a line break after it", ["status", "-Phase", "W1.1\n"], "alpha"),
            Case("a control character as a verb", ["\x1f"], "alpha"),
            Case("a control character as a clearance", ["signals-push", "-Id", sid(2), "-Clearance", "\x1f"]),
            Case("a control character before a repo", ["signals", "-Repo", "\x1fo/x"]),
            Case("a control character around a repo", ["signals-relink", "-From", "octo/old\x1c"])]
    return out


# ================================================================ running and comparing ==

class Tools:
    def __init__(self, new, python):
        self.new, self.python = new, python

    def command(self, side, args, cache):
        if side == "old":
            return ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", OLD] + args
        return [self.python, "-I", "-S", "-X", "pycache_prefix=" + cache, os.path.join(self.new, "main.py")] + args


def without_gh(command, side):
    """The same call with gh's usual folder hidden from inside the process.

    Windows gives every new process its own ProgramFiles, whatever the parent set, so emptying it out here hides
    nothing, and a tool that does not find gh on the path would go on to start the real one.
    """
    if side == "old":
        place = command.index("-File")
        words = [w if re.match("-[A-Z]", w) else "'%s'" % w.replace("'", "''") for w in command[place + 1:]]
        text = "$env:ProgramFiles = 'C:\\none'; & %s; exit $LASTEXITCODE" % " ".join(words)
        return command[:place] + ["-Command", text]
    main = [i for i, word in enumerate(command) if word.endswith("main.py")][0]
    hide = ("import os, runpy, sys; os.environ['ProgramFiles'] = 'C:/none'; sys.argv = sys.argv[1:]; "
            "runpy.run_path(sys.argv[0], run_name='__main__')")
    return command[:main] + ["-c", hide] + command[main:]


def run(tools, side, args, cwd, env, cache, hide_gh=False):
    # A console of its own for each: the old tool changes its console's code page while it calls git, and a process
    # sharing that console would print in the changed one.
    command = tools.command(side, args, cache)
    done = subprocess.run(without_gh(command, side) if hide_gh else command, creationflags=_NO_WINDOW,
                          cwd=cwd, env=env, stdin=subprocess.DEVNULL,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False)
    return done.returncode, done.stdout, done.stderr


_CODE = re.compile(rb"\b(proj-|m-)[0-9a-f]{8}\b")


def normal(data, root, known):
    """A copy's own folder, in each form a text may hold it, and codes made in the run."""
    plain = root.encode("utf-8")
    masked = re.sub(rb"^[A-Za-z]:\\Users\\[^\\]+", b"~", plain)  # as the tools print a folder under a user's own
    share = b"\\\\localhost\\" + plain[:1] + b"$" + plain[2:]
    data = data.replace(share.replace(b"\\", b"\\\\"), b"<shared root>").replace(share, b"<shared root>")
    for form in [f for p in (plain, masked) for f in (p.replace(b"\\", b"\\\\"), p, p.replace(b"\\", b"/"))]:
        data = re.sub(re.escape(form), b"<root>", data, flags=re.IGNORECASE)
    return _CODE.sub(lambda m: m.group() if m.group() in known else m.group(1) + b"<made>", data)


def stored(world, known):
    """Every file under the state home and the project folders, git's own aside."""
    out = {}
    for top in (world.home, world.projects):
        for folder, folders, names in os.walk(top):
            folders[:] = [f for f in folders if f != ".git"]
            for name in names:
                path = os.path.join(folder, name)
                with open(path, "rb") as handle:
                    data = handle.read()
                if data[:2] == b"\xff\xfe":  # its own folder is found in UTF-8 alone
                    data = data[:2] + data[2:].decode("utf-16-le").encode("utf-8")
                out[os.path.relpath(path, world.root)] = normal(data, world.root, known)
    return out


def squeeze(data):
    return re.sub(r"\s+", "", data.decode("utf-8", "replace"))


def differences(case, results, clean, logs):
    """What differs between the two tools for one case, as short texts."""
    old, new = results
    out = []
    if old[0] != new[0]:
        out.append("exit code: old %d, new %d" % (old[0], new[0]))
    streams = [("output", old[1], new[1]), ("errors", old[2], new[2])]
    if case.mode == "message":
        # PowerShell's message stands whole between "<command> : " and the position or category that follows it.
        text, whole = (squeeze(clean[side](data)) for data, side in ((new[2], 1), (old[2], 0)))
        said = text[len("KEEL-STATE:"):]
        around = r"(?:[^:]*|[A-Za-z]:[^:]*):%s(?:At[A-Z]:\\|\+CategoryInfo)" % re.escape(said)
        if not said or not text.startswith("KEEL-STATE:") or not re.match(around, whole):
            out.append("message: old %r, new %r" % (old[2][:400], new[2]))
        streams = streams[:1]
    elif case.mode == "stored":  # the two are known to print another text here
        streams = []
    for label, a, b in streams:
        a, b = clean[0](a), clean[1](b)
        if a != b:
            rows = [(x, y) for x, y in zip(a.split(b"\n"), b.split(b"\n")) if x != y][:2]
            out.append("%s: %s" % (label, rows or "one is longer: %d and %d bytes" % (len(a), len(b))))
    if logs[0] != logs[1]:
        rows = [(x, y) for x, y in zip(*(log.split(b"\n") for log in logs)) if x != y][:1]
        out.append("calls to gh: %s" % (rows or "old %d lines, new %d" % tuple(log.count(b"\n") for log in logs)))
    return out


def hold(path):
    """Take the write lock both tools ask for on a stored file or folder, for as long as this script runs."""
    kernel = ctypes.WinDLL("kernel32")
    kernel.CreateMutexW.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_wchar_p]
    kernel.CreateMutexW.restype = ctypes.c_void_p
    kernel.CreateMutexW(None, True, "Global\\keel-write-" + hashlib.sha256(path.lower().encode("utf-8")).hexdigest())


def safe_to_start(world):
    """Nothing a case can reach may be outside this machine: gh is the fake, and each origin a local folder."""
    env = world.env()
    if os.path.normcase(shutil.which("gh", path=env["PATH"]) or "") != os.path.normcase(
            os.path.join(world.root, "bin", "gh.cmd")):
        return "gh on the fixture's path is not the fake"
    for name in os.listdir(world.projects):
        config = os.path.join(world.projects, name, ".git", "config")
        if os.path.isfile(config):
            with open(config, encoding="utf-8") as handle:
                for url in re.findall(r"(?m)^\s*(?:push)?url\s*=\s*(.+)$", handle.read()):
                    if not (url.startswith("../") or os.path.isabs(url)):
                        return "an origin in the fixture is not a local folder"
    return None


class Bench:
    """The pairs of worlds the cases run in, and the results."""

    def __init__(self, scratch, tools):
        self.scratch, self.tools, self.count, self.trace = scratch, tools, 0, None
        self.known = {MACHINE.encode()} | {b"m-22222222", b"m-33333333"} | {b"proj-0000000%d" % i for i in range(1, 6)}

    def pair(self, kind):
        """Two copies, built at the same time. The full pair is shared by the cases, which only read."""
        self.count += 1
        roots = [os.path.join(self.scratch, "%s%02d" % (side, self.count)) for side in "ab"]
        with concurrent.futures.ThreadPoolExecutor(2) as pool:
            made = list(pool.map(lambda root: build(root, "full" if kind == "full" else "bare"), roots))
        for world in made:
            home = world.keel
            if kind == "none":
                for name in ("signals", "items", "projects", "signals-target.txt", "private-names.txt"):
                    path = os.path.join(home, name)
                    shutil.rmtree(path) if os.path.isdir(path) else os.remove(path)
            if kind == "locked":
                for name in ("signals", "project-codes.json"):
                    hold(os.path.join(home, name))
            if kind == "wide":
                write(os.path.join(home, "machine-code.txt"), MACHINE)
                write(os.path.join(home, "project-codes.json"), dump({"projects": [
                    {"project": "beta", "code": "proj-00000002", "nameAllowed": True, "allowedAt": "2026-01-09T09:00:00"}]}))
                for name in ("private-names.txt", "project-codes.json", "signals/%s.json" % sid(2), "items/I0001.json"):
                    widen(os.path.join(home, *name.split("/")))
            if kind == "hidden":
                for folder, folders, names in os.walk(home):
                    for name in folders + names:
                        hide(os.path.join(folder, name))
            if kind == "nullstate":
                write(os.path.join(home, "projects", "beta", "state.json"), "")
            if kind in ("badnode", "badphase"):
                path = os.path.join(home, "projects", "beta", "state.json")
                held = json.loads(read(path))
                held["nodes" if kind == "badnode" else "phases"].append("word" if kind == "badnode" else None)
                write(path, dump(held))
            if kind == "badjson":
                write(os.path.join(home, "projects", "beta", "state.json"), "{ not json")
            if kind in ("badtarget", "badcode"):
                write(os.path.join(home, "signals-target.txt"), "nowhere at all")
                write(os.path.join(home, "signals", sid(50) + ".json"), "")
                if kind == "badtarget":
                    write(os.path.join(home, "project-codes.json"), '{"projects":[{"project":"x","code":"proj-1"}]}')
                else:
                    write(os.path.join(home, "machine-code.txt"), "")
            problem = safe_to_start(world)
            if problem:
                raise SystemExit("not started: " + problem)
        return made

    def one(self, number, case, pair):
        results, logs = [], []
        for side, world in zip(("old", "new"), pair):
            log = os.path.join(self.scratch, "gh-%d-%s.log" % (number, side))
            write(log, "")
            env = world.env(KEEL_FAKE_GH_LOG=log, **case.env)
            args = [a.replace("{p}", world.projects) for a in case.args]
            if case.first and "-Repo" not in args:
                args += ["-Repo", "octo/public"]
            cwd = os.path.normpath(os.path.join(world.projects, case.where))
            results.append(run(self.tools, side, args, cwd, env, os.path.join(self.scratch, "cache"),
                               case.name.endswith(", no gh")))
            with open(log, "rb") as handle:
                logs.append(handle.read())
        clean = [lambda data, root=w.root: normal(data, root, self.known) for w in pair]
        found = differences(case, results, clean, tuple(logs))
        if "GIT_TRACE" in case.env:
            wanted = case.name.endswith(", git started")
            found += ["the %s tool %s" % (side, "started no git" if wanted else "started git")
                      for side, world in zip(("old", "new"), pair)
                      if os.path.exists(case.env["GIT_TRACE"].replace("{root}", world.root)) != wanted]
        return found, results

    def story(self, number, story):
        """Run a story's steps, both tools side by side, and stop at the first that differs."""
        pair = []
        for side in "ab":
            world = World(os.path.join(self.scratch, "s%s%03d" % (side, number)))
            story.build(world)
            set_times(world.home)
            set_times(world.projects)
            problem = safe_to_start(world)
            if problem:
                raise SystemExit("not started: " + problem)
            pair.append(world)
        masks = [writes.Mask(lambda data, root=w.root: normal(data, root, self.known)) for w in pair]
        for world, mask in zip(pair, masks):
            mask.files(world, False)
            writes.stored(world, mask)  # so that a fingerprint of what the project holds now is known later
        logs = [os.path.join(self.scratch, "gh-s%03d-%s.log" % (number, side)) for side in "ab"]
        codes = []
        for step in story.steps:
            if callable(step):
                if time.time() % 1 > 0.7:  # an edit to both copies falls in one second, for a file's time is compared
                    time.sleep(0.31)
                for world, mask in zip(pair, masks):
                    step(world)
                    mask.files(world, False)
                continue

            def one(side, step=step):
                world, mask = pair[side], masks[side]
                while mask.windows and int(time.time()) <= mask.windows[-1][1]:
                    time.sleep(0.05)
                write(logs[side], "")
                env = world.env(KEEL_FAKE_GH_LOG=logs[side], **step.env)
                args = [a.replace("{p}", world.projects) for a in step.args]
                where = step.where or story.where
                cwd = os.path.normpath(os.path.join(world.projects, where.lstrip("/")))
                if where.startswith("//"):
                    cwd = writes.on_share(cwd)
                start = time.time()
                done = run(self.tools, ("old", "new")[side], args, cwd, env, os.path.join(self.scratch, "cache"))
                mask.window(start, time.time())
                mask.files(world, True)
                return done

            with concurrent.futures.ThreadPoolExecutor(2) as both:
                results = list(both.map(one, (0, 1)))
            sent = []
            for log, mask in zip(logs, masks):
                with open(log, "rb") as handle:
                    sent.append(mask(handle.read()))
            found = differences(step, results, masks, tuple(sent))
            found += writes.moved(*(writes.stored(w, m) for w, m in zip(pair, masks)))
            if step.needs not in (None, results[0][0]):
                found.append("the old tool gave exit %d and the case needs %d, so it tested nothing" % (results[0][0], step.needs))
            codes.append(results[0][0])
            if self.trace is not None:
                self.trace.append((number, len(codes), story.name, step.args, results[0]))
            if found:
                for late in story.steps:
                    if getattr(late, "always", False):
                        for world in pair:
                            late(world)
                return ["%s: %s" % (step.args, text) for text in found], codes
        return [], codes

    def stories(self, some):
        """(name, what differs) for each story that differs, and the exit code of each command run."""
        with concurrent.futures.ThreadPoolExecutor(max(2, (os.cpu_count() or 4) * 2 // 3)) as pool:
            done = list(pool.map(lambda job: self.story(*job), enumerate(some)))
        bad = [(story.name, found) for story, (found, _) in zip(some, done) if found]
        # Two tools that refuse everything alike agree on nothing that is written.
        bad += [(story.name, ["the old tool refused every command, so nothing written was compared"])
                for story, (found, codes) in zip(some, done) if not found and all(codes) and not story.refused]
        return bad, [c for _, codes in done for c in codes]

    def cases(self, some):
        """(name, what differs) for each case that differs, the number of refusals, and what differs on disk."""
        shared = [c for c in some if c.world == "full"]
        alone = [c for c in some if c.world != "full"]
        full = self.pair("full") if shared else []
        jobs = [(c, full) for c in shared] + [(c, self.pair(c.world)) for c in alone]
        before = [stored(w, self.known) for w in full]
        with concurrent.futures.ThreadPoolExecutor(max(2, (os.cpu_count() or 4) - 2)) as pool:
            done = list(pool.map(lambda job: self.one(job[0], *job[1]), enumerate(jobs)))
        bad = [(case.name, found) for (case, _), (found, _) in zip(jobs, done) if found]
        refused = sum(1 for (case, _), (_, r) in zip(jobs, done) if case.mode == "exact" and r[0][0] not in (0, None))
        for case, pair in ([(None, full)] if shared else []) + [(c, p) for c, p in jobs if c.world != "full"]:
            files = [stored(w, self.known) for w in pair]
            moved = sorted(n for n in files[0].keys() | files[1].keys() if files[0].get(n) != files[1].get(n))
            if moved:
                bad.append((case.name if case else "the shared copies", ["stored bytes differ: " + ", ".join(moved)]))
            if case is None and files != before:
                bad.append(("the shared copies", ["a reading form changed a stored file"]))
        return bad, refused


def report(bench, some):
    told = [c for c in some if c.mode == "writing"]
    some = [c for c in some if c.mode != "writing"]
    bad, refused = bench.cases(some)
    late, codes = bench.stories(told)
    bad += late
    for name, found in bad:
        for text in found:
            print("DIFFERS  %s: %s" % (name, ascii(text) if not text.isascii() else text))
    modes = [c.mode for c in some]
    print("%d case(s): %d on forms that read, %d of them refusals; %d where PowerShell itself raises"
          % (len(some), modes.count("exact"), refused, modes.count("message")))
    print("%d writing case(s) of %d command(s), %d of them refused" % (len(told), len(codes), sum(1 for c in codes if c)))
    print("%d difference(s)" % len(bad))
    return bad


# =============================================================== the other two uses ==

# What is planted, the file it is planted in, the text there and what replaces it, and the case that must find it.
FAULTS = (
    ("an exit code", "state.py", "fail(94, \"Phase", "fail(90, \"Phase", "status ['-Phase', 'W1.99']"),
    ("one word", "verbs_plan.py", "CLAIMED by", "CLAIMED for", "goal-coverage in alpha"),
    ("a message cut short", "options.py", "matches parameter name '%s'.\"", "matches parameter name '%s'\"",
     "binding: ['status', '-Nope']"),
    ("a made code stored with a blank", "files.py", "write_bytes(path, utf8(text))", "write_bytes(path, utf8(text) + b\" \")",
     "push preview makes the codes"),
    ("a long name counted in characters", "psrules.py", "ulen(part) > 255", "len(part) > 255", "status in alpha"),
    ("a long name not counted", "psrules.py", "ulen(part) > 255", "ulen(part) > 9999", "status in alpha"),
    ("a byte at the end of a stored file", "files.py", "if mark else b\"\") + data)", "if mark else b\"\") + data + b\" \")",
     "writing: a new project"),
    ("a new goal", "write_plan.py", "(\"text\", options.Text), (\"status\", \"OPEN\")",
     "(\"status\", \"OPEN\"), (\"text\", options.Text)", "writing: a new project"),
    ("a place in the order", "write_plan.py", "\"%s at #%d\"", "\"%s at %d\"", "writing: one item moved"),
    ("a friction note", "write_phase.py", "(\"kind\", options.Kind), (\"detail\", options.Detail)",
     "(\"detail\", options.Detail), (\"kind\", options.Kind)", "writing: a state edited by hand"),
    ("a verdict's time without its zone", "write_gate.py", "(\"verdict\", verdict), (\"at\", stamps.now())",
     "(\"verdict\", verdict), (\"at\", stamps.now()[:19])", "writing: a phase a person does"),
    ("a person's name", "shared_write.py", "(\"name\", name), (\"machines\"", "(\"name\", name + \" \"), (\"machines\"",
     "writing: a machine listed by its name, joining"),
    ("a judgement", "write_signal.py", "(\"phase\", options.Phase), (\"as\", verdict)",
    "(\"as\", verdict), (\"phase\", options.Phase)",
     "writing: signals judged"),
    ("a title sent to GitHub", "send_signal.py", "(\"title\", one.title)", "(\"title\", one.title + \".\")",
    "writing: signals pushed"),
    ("an item sent", "write_item.py", "Sent item %s to '%s': %s", "Sent item %s to '%s' %s",
    "writing: items sent and answered"),
    ("words compared letter by letter", "psrules.py", "        return _same_word(a, b, False)", "        return lower(a) == lower(b)",
     "writing: words Windows calls equal, team"),
    ("a lock named by Python's own letters", "psrules.py", "return lower(full(path))", "return full(path).lower()",
     "writing: the lock of '\\u0395\\u03a1\\u0393\\u0391\\u03a3\\u0399\\u0395\\u03a3'"),
    ("a short name not written out", "psrules.py", "        return _written_out(out)", "        return out",
     "writing: a home in Windows' short form"),
    ("a title cut by Python's count", "outbound.py", "ucut(cut, last_blank(cut))", "ucut(cut, cut.rfind(' '))",
     "writing: a title sent, a blank before an accent"),
    ("a number stored short", "psrules.py", "else _digits(value, 17)", "else _digits(value, 16)",
     "writing: numbers and times by hand"),
    ("digits as Python has them", "psrules.py", "part = DIGITS if inside else \"[%s]\" % DIGITS", "pass",
     "writing: digits of other scripts, one"),
    ("a date in any digits", "stamps.py", "re.compile(r\"[0-9]{4}-[0-9]{2}-[0-9]{2}\\Z\")",
     "re.compile(r\"\\d{4}-\\d{2}-\\d{2}\\Z\")", "writing: digits of other scripts, one"),
    ("progress shared from a network share", "write_project.py", " or named != project.root", "",
     "writing: a project on a network share"),
    ("names in the order they came in", "nethash.py", "for table in tables for name in listed(table.keys())",
     "for table in tables for name in table.keys()", "writing: files renamed in letter case 0"),
    ("the first of two files compared with", "shared_write.py", "for sub, item in ctx.read:",
     "for sub, item in reversed(ctx.read):", "writing: two files of one id 0"),
    ("a run with no user folder", "cli.py", "            paths.assert_home()\n", "", "writing: no user folder"),
    ("a file read while another program writes it", "psrules.py", "_SHARE_READ, _SHARE_BOTH = 1, 3",
     "_SHARE_READ, _SHARE_BOTH = 3, 3", "writing: files another program writes"),
    ("a read-only file left in place", "psrules.py", "        os.chmod(path, stat.S_IREAD | stat.S_IWRITE)\n    os.remove",
     "        pass\n    os.remove", "writing: read-only files deleted"),
    ("a file by a device's name read", "psrules.py", "return WINDOWS and bool(_DEVICE", "return False and bool(_DEVICE",
     "writing: files by a device's name"),
    ("a file by a device's name copied", "write_project.py", "if not exists(join(source, name)):", "if False:",
     "writing: an artifact by a device's name"),
    ("a user folder on no drive taken", "psrules.py", "    _assert_drive(held)\n", "", "writing: a user folder on no drive"),
    ("an accented letter in either case", "binding_write.py", "ch.lower() if WINDOWS and ch.isascii() else ch",
     "ch.lower()", "writing: a tree in a folder of another letter case"),
    ("an empty machine name", "paths.py", "env(\"COMPUTERNAME\", None)", "env(\"COMPUTERNAME\")",
     "writing: no computer name"),
)


def self_test(scratch, tools):
    """An unchanged copy of the package shows no difference on the cases below, and each planted fault shows one."""
    faults = tuple(f for f in FAULTS if ("short form" not in f[-1] or writes.short_names())
                   and ("network share" not in f[-1] or writes.share_answers())
                   and ("device's name" not in f[-1] or sys.getwindowsversion().build >= 22000))
    named = {fault[-1] for fault in faults}
    some = [c for c in forms() + refusals() + bindings() + writes.stories(sys.modules[__name__]) if c.name in named]
    if {c.name for c in some} != named:
        raise SystemExit("no such case: " + ", ".join(sorted(named - {c.name for c in some})))

    def one(job):
        number, (label, file, was, planted, name) = job
        # Copied with the folders above it, for the tool reads its version from there.
        top = os.path.join(scratch, "planted%d" % number)
        plugin = os.path.join(top, "plugins", "keel-workflow")
        new = os.path.join(plugin, os.path.relpath(tools.new, os.path.join(tools.new, *[os.pardir] * 4)))
        shutil.copytree(tools.new, new, ignore=shutil.ignore_patterns("__pycache__"))
        shutil.copytree(os.path.join(tools.new, *[os.pardir] * 4, ".claude-plugin"), os.path.join(plugin, ".claude-plugin"))
        shutil.copytree(os.path.join(tools.new, *[os.pardir] * 6, ".claude-plugin"), os.path.join(top, ".claude-plugin"))
        if file:
            path = os.path.join(new, file)
            with open(path, encoding="utf-8", newline="") as handle:
                text = handle.read()
            if text.count(was) != 1:
                raise SystemExit("the fault '%s' has no single place to be planted in %s" % (label, file))
            write(path, text.replace(was, planted))
        folder = os.path.join(scratch, "run%d" % number)
        os.makedirs(folder)
        bench = Bench(folder, Tools(new, tools.python))
        mine = [c for c in some if name in (None, c.name)]
        bad = bench.cases([c for c in mine if c.mode != "writing"])[0] + bench.stories([c for c in mine if c.mode == "writing"])[0]
        good = bool(bad) if file else not bad
        shown = "; ".join("%s: %s" % (n, "; ".join(f)[:300]) for n, f in bad) or "no difference"
        return good, "%s: planted %s; %s" % ("ok" if good else "FAILED", label, ascii(shown)[1:-1])

    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        done = list(pool.map(one, enumerate((("nothing", None, "", "", None),) + faults)))
    for _, text in done:
        print(text)
    return sum(1 for good, _ in done if not good)


def deep(path):
    """The form of a path in which Windows allows more than 260 characters."""
    return "\\\\?\\" + os.path.abspath(path)


def tree_hash(folder):
    out, folder = {}, deep(folder)
    for here, folders, names in os.walk(folder):
        folders[:] = [f for f in folders if f != ".git"]
        for name in names:
            path = os.path.join(here, name)
            with open(path, "rb") as handle:
                out[path] = hashlib.sha256(handle.read()).hexdigest()
    return out


# What a project folder may hold in bulk and neither tool reads but as names in a git listing.
_BULK = shutil.ignore_patterns("node_modules", ".venv", "venv", "__pycache__", ".gradle", "Pods", "DerivedData", "build",
                               "dist", ".next", ".expo")


def copy_quietly(source, target, ignore, links=False):
    """Copy a folder. An error says how many files were not copied and never which: a path can hold a name."""
    try:
        shutil.copytree(deep(source), deep(target), ignore=ignore, symlinks=links)
    except shutil.Error as problem:
        print("%d file(s) could not be copied, so neither tool sees them" % len(problem.args[0]))


def records_only(folder, names):
    """What the copy of the state home leaves out: a phase's own folders but for its open dispatches."""
    if re.search(r"[\\/]phases[\\/][^\\/]+\Z", folder):
        return [n for n in names if n != "dispatch" and os.path.isdir(os.path.join(folder, n))]
    return [n for n in names if n in ("quarantine", "frozen", "backups")]


def projects(scratch, tools):
    """status, tree, order and goal-coverage on every project here whose folder exists, in copies. Prints no name."""
    home = os.path.join(os.environ["USERPROFILE"], ".keel")
    env = {k: v for k, v in os.environ.items() if not k.upper().startswith("KEEL_")}
    env["KEEL_OUTWARD"] = "block"
    # With no folder of its own to keep it in, PowerShell writes its module cache into the project's folder.
    env["PSModuleAnalysisCachePath"] = os.path.join(scratch, "modules")
    env["GIT_OPTIONAL_LOCKS"] = "0"  # a repo declared by a full path is read where it is: git must not refresh its index
    copy = os.path.join(scratch, "home")
    copy_quietly(home, os.path.join(copy, ".keel"), records_only)
    code, listed, _ = run(tools, "old", ["list", "-Json"], scratch, dict(env, USERPROFILE=copy), scratch)
    if code:
        raise SystemExit("the project list could not be read")
    rows = json.loads(listed.decode("oem", "replace"))["projects"]
    here = [r for r in rows if r["rootExists"]]
    print("%d project(s) listed; %d left out because the folder is not there" % (len(rows), len(rows) - len(here)))
    child = dict(env, USERPROFILE=copy)
    child["GIT_CONFIG_COUNT"], child["GIT_CONFIG_KEY_0"], child["GIT_CONFIG_VALUE_0"] = "1", "safe.directory", "*"

    def one(job):
        """What differs for one project, and whether the old tool exits 0 on all four verbs."""
        number, row = job
        folder = os.path.join(scratch, "p%02d" % number, os.path.basename(row["root"].rstrip("\\/")))
        copy_quietly(row["root"], folder, _BULK, True)
        before, exits, found = tree_hash(folder), [], []
        for verb in ("status", "tree", "order", "goal-coverage"):
            old, new = (run(tools, side, [verb], folder, child, os.path.join(scratch, "cache")) for side in ("old", "new"))
            exits.append(old[0])
            parts = [n for n, a, b in zip(("exit code", "output", "errors"), old, new) if a != b]
            if parts:
                found.append("%s: %s" % (verb, ", ".join(parts)))
                for side, answer in (("old", old), ("new", new)):  # kept with --keep; the console gets no name
                    write(os.path.join(scratch, "differ", "%d-%s-%s.txt" % (number, verb, side)), answer[1] + answer[2])
        if before != tree_hash(folder):
            found.append("a file in the project folder changed")
        return found, exits == [0, 0, 0, 0]

    before = tree_hash(os.path.join(copy, ".keel"))
    with concurrent.futures.ThreadPoolExecutor(max(2, (os.cpu_count() or 4) // 2)) as pool:
        done = list(pool.map(one, enumerate(here, 1)))
    for number, (found, _) in enumerate(done, 1):
        for text in found:
            print("DIFFERS  project %d, %s" % (number, text))
    changed = before != tree_hash(os.path.join(copy, ".keel"))
    if changed:
        print("DIFFERS  a stored file changed")
    kinds = [[ok for row, (_, ok) in zip(here, done) if bool(row["shared"]) is shared] for shared in (False, True)]
    print("compared: %d with progress on this machine, %d of them exit 0 on all four verbs; %d with progress in the repo, "
          "%d of them exit 0 on all four" % (len(kinds[0]), sum(kinds[0]), len(kinds[1]), sum(kinds[1])))
    bad = sum(bool(found) for found, _ in done)
    print("%d project(s) differ" % bad)
    return bad or changed or not (any(kinds[0]) and any(kinds[1]))


def remove(folder):
    def unlock(act, path, _):
        os.chmod(path, 0o700)
        act(path)

    shutil.rmtree(deep(folder), onerror=unlock)


def main():
    parser = argparse.ArgumentParser(description="Compare the two state tools.")
    parser.add_argument("--projects", action="store_true")
    parser.add_argument("--self-test", action="store_true")
    parser.add_argument("--new", default=os.path.join(WRAPPERS, "keel_state"))
    parser.add_argument("--python", default=sys.executable)
    parser.add_argument("--only", default="")
    parser.add_argument("--trace", default="")
    parser.add_argument("--keep", action="store_true")
    asked = parser.parse_args()
    if os.name != "nt":
        print("The PowerShell tool runs on Windows only, so there is nothing to compare here.")
        return 2
    tools = Tools(os.path.abspath(asked.new), asked.python)
    scratch = os.path.realpath(tempfile.mkdtemp(prefix="keel-compare-"))
    try:
        if asked.projects:
            return 1 if projects(scratch, tools) else 0
        if asked.self_test:
            return 1 if self_test(scratch, tools) else 0
        some = [c for c in forms() + refusals() + bindings() + writes.stories(sys.modules[__name__]) if asked.only in c.name]
        bench = Bench(scratch, tools)
        bench.trace = [] if asked.trace else None
        bad = report(bench, some)
        for _, _, name, args, (code, output, errors) in sorted(bench.trace or [], key=lambda row: row[:2]):
            with open(asked.trace, "ab") as handle:
                handle.write(("== %s: %s\n%d\n" % (name, args, code)).encode("utf-8") + output + errors)
        return 1 if bad else 0
    finally:
        if asked.keep:
            print("kept: " + scratch)
        else:
            remove(scratch)


if __name__ == "__main__":
    sys.exit(main())
