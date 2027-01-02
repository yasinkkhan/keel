"""The suite for the write lock: two commands writing the same thing at once both land, or one is refused with exit 89.

Never does a write vanish while its command reports success.

  STATE, REPO, SIGNAL  rounds of two writers released together, on a project's state, its keel.json and the signal store.
                       Each write carries a token of its own, looked for afterwards. Each has a sequential control: as many
                       writes one after another, which must all land.
  HELD                 the suite holds the project's lock past the tool's wait: exit 89, a message that says to re-run,
                       nothing written; after the release the same write lands.
  LOCK-OFF             the same held lock against a copy whose lock is switched off: it writes and exits 0. So 89 above
                       comes from the lock.
  PAUSED               a writer is stopped while it holds the lock: recording a verify verdict on a phase with a repo calls
                       git, and the git it finds waits.
      CHANGED          the file is rewritten meanwhile, as a writer without the lock would: exit 89 and that write kept
      KILLED           the holder is killed while a second writer waits: the second lands, well within its wait

PerMachine keeps the project's state under the state home. Shared runs the same rows on projects that share their progress
through their repo, where nearly every write is a file of its own, and adds
  ITEM                 both writers rewrite one file, each another field of it, looked at after every round
  ITEM-UNLOCKED        the same against a copy with the lock and the check of the file's text taken out, and a wait in that
                       check's place, longer for the second writer, so that it writes over the first from what it read
                       before: a write must be lost, or ITEM proves nothing

A writer killed in the middle of writing a file is not covered: that instant cannot be hit on purpose.
Each part has a state home of its own, and up to four run side by side.
"""
import concurrent.futures
import os
import re
import time

from harness import LOCK_WAIT, HeldLock, Suite, file_hash, listed, main, now, overlapped, read_json, rows, state_folder, together, tree_hash, write

ROUNDS = 20
RERUN = re.compile("re-run", re.IGNORECASE)
LOCK_OFF = ("keel_state/locks.py", "def enter(target, what):\n", "def enter(target, what):\n    return\n\n\ndef _unused(target, what):\n")
UNCHECKED = ("keel_state/shared_write.py", "\n    _assert_as_read(batch)\n", "\n    import sys, time\n"
             "    time.sleep(0.5 if '-Scope' in sys.argv else 1.5)\n")

BOTH = tuple(
    "%s-%s" % (family, row) for family in ("STATE", "REPO", "SIGNAL")
    for row in ("overlapped", "no-silent-loss", "every-write-landed", "sequential-control")) + (
    "SIGNAL-no-shared-id", "SIGNAL-file-name-is-id",
    "HELD-exit-89", "HELD-waited-the-bound", "HELD-names-the-rerun", "HELD-state-unchanged", "HELD-control-after-release",
    "LOCK-OFF-exit-0",
    "PAUSED-CHANGED-exit-89", "PAUSED-CHANGED-names-the-rerun", "PAUSED-CHANGED-foreign-write-kept", "PAUSED-CHANGED-control",
    "PAUSED-KILLED-next-write-landed", "PAUSED-KILLED-was-waiting", "PAUSED-KILLED-within-the-wait",
    "PAUSED-KILLED-control-live-holder-waits")


class Project:
    """A project in a state home of its own, with two phases. 'bound' gives the first a repo, so a verify verdict calls git."""

    def __init__(self, world, name, shared, bound=False):
        self.world, self.name, self.shared = world, name, shared
        self.home, self.root = world.folder("homes", name), world.folder("work", name)
        self.state = os.path.join(state_folder(self.home, name), "state.json")  # the lock's name in either layout
        self.progress = os.path.join(self.root, "progress")
        if shared:
            world.repo(self.root)
        self.must("init-project", "-Title", "suite " + name, *(() if shared else ("-NoGit",)))
        self.must("add-goal", "-Id", "G1", "-Text", "suite goal")
        self.must("add-workstream", "-Id", "W1", "-Title", "suite workstream", "-Parent", "root", "-Goals", "G1")
        for number in "12":
            self.must("add-phase", "-Phase", "W1." + number, "-Scope", "suite phase", "-Actor", "agent", "-RunOrder", number)
        if bound:
            self.must("add-repo", "-Name", "bound", "-RepoPath", ".")
            self.must("revise-phase", "-Phase", "W1.1", "-Repos", "bound")
        if shared:
            world.commit(self.root)
            self.must("share-progress")
        if os.path.exists(self.state) == shared:
            raise AssertionError("the fixture's state is not where its layout keeps it")
        if bound:
            folder = os.path.join(state_folder(self.home, name), "phases", "W1.1")
            if shared:
                folder = os.path.join(self.progress, "phases", "W1.1", "artifacts")
            write(os.path.join(folder, "verify-report.md"),
                  "| W1.1-C1 | PASS | run-by: agent |\r\n\r\nPositive control: suite fixture\r\n")
            write(os.path.join(folder, "changes-bound.patch"), "suite fixture\r\n")

    def must(self, *args):
        return self.world.must(*args, "-Path", self.root, home=self.home)

    def keel(self, *args, **more):
        return self.world.keel(*args, "-Path", self.root, home=self.home, **more)

    def writer(self, *args, **more):
        return self.world.writer(*args, "-Path", self.root, home=self.home, **more)

    def state_hash(self):
        return tree_hash(self.progress) if self.shared else file_hash(self.state)

    def phase_files(self, phase, *names):
        folder = os.path.join(self.progress, "phases", phase, *names)
        return [read_json(os.path.join(folder, name)) for name in listed(folder)]

    def phases(self):
        return read_json(self.state)["phases"]

    def friction(self):
        """The text of every friction entry."""
        if self.shared:
            return [one["detail"] for phase in ("W1.1", "W1.2") for one in self.phase_files(phase, "friction")]
        return [one["detail"] for phase in self.phases() for one in phase.get("friction") or []]

    def repos(self):
        return list(read_json(os.path.join(self.root, "keel.json"))["repos"])

    def signals(self):
        folder = os.path.join(self.home, ".keel", "signals")
        return {name[:-len(".json")]: read_json(os.path.join(folder, name)) for name in listed(folder) if re.match(r"S\d{4}", name)}

    def item(self):
        held = read_json(os.path.join(self.progress, "phases", "W1.1", "phase.json"))
        return [held["scope"], held["promptPath"]]

    def verdict(self):
        """The verdict of the verify gate, '' for none."""
        if self.shared:
            held = self.phase_files("W1.1", "gates", "verify")
            return held[-1]["verdict"] if held else ""
        (phase,) = [one for one in self.phases() if one["id"] == "W1.1"]
        return ((phase.get("gates") or {}).get("verify") or {}).get("verdict") or ""


def friction(token, side="A"):
    return ("note-friction", "-Phase", "W1.1" if side == "A" else "W1.2", "-Kind", "gap", "-Detail", token)


def add_repo(token, side="A"):
    return ("add-repo", "-Name", token, "-RepoPath", ".")


def signal(token, side="A"):
    return ("signal", "-Phase", "W1.1" if side == "A" else "W1.2", "-Kind", "gap", "-Detail", token, "-Evidence", "suite evidence")


def one_item(token, side="A"):
    return ("revise-phase", "-Phase", "W1.1", "-Scope" if side == "A" else "-PromptPath", token)


VERDICT = ("record-verdict", "-Phase", "W1.1", "-Gate", "verify", "-Verdict", "PASS")


class Concurrent(Suite):
    SHARED = False

    @classmethod
    def project(cls, name, bound=False):
        return Project(cls.world, name, cls.SHARED, bound)

    @classmethod
    def parts(cls):
        return [lambda: cls.family("STATE", friction, Project.friction), lambda: cls.family("REPO", add_repo, Project.repos),
                lambda: cls.family("SIGNAL", signal, lambda one: [held["detail"] for held in one.signals().values()]),
                cls.held, cls.changed, cls.killed]

    @classmethod
    def scenario(cls):
        with concurrent.futures.ThreadPoolExecutor(4) as pool:
            for future in [pool.submit(part) for part in cls.parts()]:
                future.result()

    # ---------------------------------------------------------- two at a time --

    @classmethod
    def race(cls, project, words, present, name, rounds=ROUNDS, more=ROUNDS, each_round=False, wrappers=None):
        """(rounds, rounds that overlapped, writes, writes refused, writes found, writes lost with exit 0, the writers)."""
        def token(number, side):
            return "%s-%03d-%s" % (name, number, side)

        seen = set()
        pairs = together(lambda number, side: project.writer(*words(token(number, side), side), wrappers=wrappers), rounds, more,
                         after=(lambda number: seen.update(present(project))) if each_round else None)
        seen.update(present(project))
        sent = [(token(number, side), writer) for number, pair in enumerate(pairs) for side, writer in zip("AB", pair)]
        return (len(pairs), sum(overlapped(*pair) for pair in pairs), len(sent), sum(writer.code != 0 for _, writer in sent),
                sum(name in seen for name, _ in sent), sum(writer.code == 0 and name not in seen for name, writer in sent),
                [writer for _, writer in sent])

    @classmethod
    def family(cls, label, words, present):
        record, project = cls.record, cls.project(label.lower() + "-pairs")
        rounds, both, writes, refused, found, lost, sent = cls.race(project, words, present, label)
        text = "%d rounds, %d overlapped: %d of %d writes found, %d refused, %d lost with exit 0" % (
            rounds, both, found, writes, refused, lost)
        record(label + "-overlapped", both >= ROUNDS, text)
        record(label + "-no-silent-loss", lost == 0, text)
        record(label + "-every-write-landed", refused == 0 and found == writes, text)
        if label == "SIGNAL":
            ids = re.findall(r"Filed signal (S\d{4})", "\n".join(writer.text for writer in sent))
            record("SIGNAL-no-shared-id", len(ids) == writes and len(set(ids)) == writes,
                   "%d ids printed, %d of them distinct" % (len(ids), len(set(ids))))
            held = project.signals()
            record("SIGNAL-file-name-is-id", bool(held) and all(one["id"] == name for name, one in held.items()),
                   "%d signal files" % len(held))
        cls.sequential(label, words, present)

    @classmethod
    def sequential(cls, label, words, present):
        project = cls.project(label.lower() + "-one-by-one")
        codes, seen = [], set()
        tokens = ["%s-SEQ-%03d" % (label, number) for number in range(2 * ROUNDS)]
        for token in tokens:
            codes.append(project.keel(*words(token)).code)
            if label == "ITEM":  # each write replaces the last one's text
                seen.update(present(project))
        seen.update(present(project))
        found = sum(token in seen for token in tokens)
        cls.record(label + "-sequential-control", not any(codes) and found == len(tokens),
                   "%d of %d found, %d exited 0" % (found, len(tokens), codes.count(0)))

    # ----------------------------------------------------------- the held lock --

    @classmethod
    def held(cls):
        record, project = cls.record, cls.project("held")
        off = cls.world.altered("lock-off", LOCK_OFF)
        before = project.state_hash()
        with HeldLock(project.home, project.state):
            did = project.writer(*friction("HELD-1")).start().done()
            after = project.state_hash()
            unlocked = project.keel(*friction("HELD-2"), wrappers=off)
            there = "HELD-2" in project.friction()
        waited = (did.end - did.start) / 1e9
        record("HELD-exit-89", did.code == 89, did)
        # The tool's own clock can step by a sixtieth of a second.
        record("HELD-waited-the-bound", waited >= LOCK_WAIT - 0.1, "gave up after %.2f seconds" % waited)
        record("HELD-names-the-rerun", RERUN.search(did.text) is not None, did)
        record("HELD-state-unchanged", before != "" and before == after and "HELD-1" not in project.friction(),
               "the same hash before and after the refused write: %s" % (before == after))
        record("LOCK-OFF-exit-0", unlocked.code == 0 and there,
               "with the same lock held, a copy without one exited %d and its write is there: %s" % (unlocked.code, there))
        did = project.keel(*friction("HELD-1"))
        record("HELD-control-after-release", did.code == 0 and "HELD-1" in project.friction(), did)

    # ------------------------------------------------------- the paused writer --

    @classmethod
    def paused(cls, name):
        """(a project, its writer stopped with the lock held, what lets it go on)."""
        project, pause = cls.project(name, bound=True), cls.world.pausing_git()
        writer = project.writer(*VERDICT, first=pause.folder).start()
        pause.reached()
        return project, writer, pause

    @classmethod
    def changed(cls):
        record = cls.record
        project, writer, pause = cls.paused("changed")
        path = os.path.join(project.progress, "phases", "W1.1", "run.json") if cls.SHARED else project.state
        with open(path, "ab") as file:  # the same JSON with a space after it: still valid, and another file
            file.write(b" ")
        foreign = file_hash(path)
        pause.release()
        did = writer.done()
        record("PAUSED-CHANGED-exit-89", did.code == 89, did)
        record("PAUSED-CHANGED-names-the-rerun", RERUN.search(did.text) is not None, did)
        record("PAUSED-CHANGED-foreign-write-kept", file_hash(path) == foreign and project.verdict() == "", did)
        project, writer, pause = cls.paused("changed-control")
        pause.release()
        did = writer.done()
        record("PAUSED-CHANGED-control", did.code == 0 and project.verdict() == "PASS", did)

    @classmethod
    def killed(cls):
        record = cls.record
        project, writer, pause = cls.paused("killed")
        second = project.writer(*friction("KILLED-1", "B")).start()
        time.sleep(2.5)
        waiting, at = second.running(), now()
        writer.kill()
        did = second.done()
        pause.release()
        seconds = (did.end - at) / 1e9
        record("PAUSED-KILLED-next-write-landed", did.code == 0 and "KILLED-1" in project.friction(), did)
        # Not by the times: where a clock moves in steps, a quick end can carry the time of the kill.
        record("PAUSED-KILLED-was-waiting", waiting, "2.5 seconds after it started and just before the kill, it was still "
               "running: %s" % waiting)
        record("PAUSED-KILLED-within-the-wait", did.end > 0 and seconds < LOCK_WAIT, "it finished %.2f seconds after the kill" % seconds)

        project, writer, pause = cls.paused("killed-control")
        second = project.writer(*friction("LIVE-1", "B")).start()
        time.sleep(2.5)
        waiting, at = second.running(), now()
        pause.release()
        first, did = writer.done(), second.done()
        record("PAUSED-KILLED-control-live-holder-waits",
               first.code == 0 and did.code == 0 and waiting and "LIVE-1" in project.friction(),
               "the holder exited %d, the second %d, %.2f seconds after the release" % (first.code, did.code, (did.end - at) / 1e9))


@rows
class PerMachine(Concurrent):
    ROWS = BOTH


@rows
class Shared(Concurrent):
    SHARED = True
    ROWS = BOTH + ("ITEM-overlapped", "ITEM-no-silent-loss", "ITEM-UNLOCKED-loses-a-write", "ITEM-sequential-control")

    @classmethod
    def parts(cls):
        return super().parts() + [cls.items]

    @classmethod
    def items(cls):
        record = cls.record
        rounds, both, writes, refused, _, lost, _ = cls.race(cls.project("item-pairs"), one_item, Project.item, "ITEM", each_round=True)
        text = "%d rounds, %d overlapped: %d writes, %d refused, %d lost with exit 0" % (rounds, both, writes, refused, lost)
        record("ITEM-overlapped", both >= ROUNDS, text)
        record("ITEM-no-silent-loss", lost == 0, text)
        rounds, both, writes, refused, _, lost, _ = cls.race(
            cls.project("item-unlocked"), one_item, Project.item, "UNLOCKED", rounds=5, more=0, each_round=True,
            wrappers=cls.world.altered("no-guards", LOCK_OFF, UNCHECKED))
        record("ITEM-UNLOCKED-loses-a-write", lost >= 1,
               "%d rounds without the guards: %d writes, %d refused, %d lost with exit 0" % (rounds, writes, refused, lost))
        cls.sequential("ITEM", one_item, Project.item)


if __name__ == "__main__":
    main()
