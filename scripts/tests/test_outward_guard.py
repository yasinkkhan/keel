"""The suite for the calls that leave this machine: gh, and git's reading of the remote.

A test run that moves the state home into the temp folder moves the state and nothing else, so gh and the git remote
would still be the real ones. The tool refuses outward acts there, and KEEL_OUTWARD ('allow' or 'block') decides where it
is set. The package makes such a call in six places, which group 0 counts in its source, so that one more fails here:

  outbound.py     the issue read (adopt-signal's own is in send_signal.py), and the destination's visibility
  send_signal.py  one posting function, for an issue, a sighting's comment and a closing comment; the issue read of
                  adopt-signal; the issue close
  remote.py       git ls-remote

Each group holds three kinds of row, and none touches the network:
  the case             a scratch home and KEEL_OUTWARD unset: the guard's message, and the verb's own exit code
  the scope control    the same home and a local act: exit 0 and no guard text. A guard that refused everything would pass
                       every case
  the reason control   the same home, KEEL_OUTWARD=allow and the verb's other refusal provoked: that text and not the
                       guard's, so the text a case asserts absent is one the suite can produce

The reason controls clear the chosen destination and check that its file is gone. Every child finds a fake gh first, which
logs and exits 7, and the suite fails if it was called. The one child with no gh at all empties its path inside itself and
runs with the block on. The fixture's git remote is a folder that is not there, so a reading of it fails on this machine.
"""
import ast
import glob
import os
import re

from harness import WINDOWS, WRAPPERS, Suite, change_json, has, main, read_json, rows, run, write

DECLARED = 6
GUARD = "Outward acts are blocked"
NO_GH = "GitHub CLI not found"
UNREACHABLE = "COULD NOT REACH the remote"
NO_TARGET = "No report destination is chosen"
NOT_A_REPO = "is not owner/name"
VISIBILITY = "Destination visibility: could not tell"
TARGET = "example/fixture-target"

# main.py with the path emptied inside it, so that Python is found and gh is not.
_BLIND = """import os, sys
folder, main = sys.argv[1], sys.argv[2]
for name in ("PATH", "ProgramFiles", "ProgramFiles(x86)", "LOCALAPPDATA"):
    os.environ[name] = folder
sys.path.insert(0, os.path.dirname(os.path.dirname(main)))
from keel_state.cli import main
sys.exit(main(sys.argv[3:]))
"""


def outward_calls(source):
    """(every call of run() or git(), those that leave the machine): gh is always passed as a variable of that name."""
    every = outward = 0
    for node in ast.walk(ast.parse(source)):
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id in ("run", "git") and node.args:
            every += 1
            words = [one.value for one in ast.walk(node) if isinstance(one, ast.Constant)]
            first = node.args[0]
            outward += isinstance(first, ast.Name) and first.id == "gh" or "gh" in words or "ls-remote" in words
    return every, outward


@rows
class OutwardGuard(Suite):
    ROWS = (
        "G0-ast-outward-count-equals-declared", "G0-CONTROL-filter-discriminates", "HARNESS-CONTROL-signals-push-guarded",
        "G1-case-signals-push-apply-refused-90", "G1-case-names-the-declined-command", "G1-case-does-NOT-claim-gh-missing",
        "G1-CONTROL-gh-missing-text-matched-in-process", "G1-scope-control-preview-not-guarded",
        "G1-scope-control-handoff-not-guarded", "G1-reason-control-other-refusal-still-produced",
        "G2-case-adopt-signal-refused-90", "G2-case-names-the-declined-command", "G2-case-does-NOT-claim-gh-missing",
        "G2-scope-control-signal-not-guarded", "G2-reason-control-other-refusal-still-produced",
        "G3-case-resolve-signal-continues-0", "G3-case-names-row3-comment-call", "G3-case-names-row4-close-call",
        "G3-case-does-NOT-claim-no-destination", "G3-case-local-resolution-still-recorded",
        "G3-scope-control-signal-not-guarded", "G3-reason-control-no-destination-text-still-produced",
        "G4-case-status-continues-0", "G4-case-names-the-declined-command", "G4-case-does-NOT-claim-remote-unreachable",
        "G4-scope-control-rest-of-status-intact", "G4-reason-control-unreachable-still-produced",
        "G5-case-block-engages-from-a-non-sandboxed-home", "G5-case-block-names-the-variable-as-the-reason",
        "G5-control-unset-does-NOT-engage-from-the-same-home", "G6-case-bad-repo-refused-90-nothing-written",
        "G6-control-good-repo-passes-the-check", "G7-case-signals-relink-refused-90", "G7-case-names-the-declined-command",
        "G7-case-does-NOT-claim-gh-missing", "G7-scope-control-nothing-to-repoint-not-guarded",
        "G7-reason-control-other-refusal-still-produced", "G8-case-preview-visibility-not-read",
        "G8-case-block-names-its-reason", "G8-reason-control-other-refusal-still-produced",
        "G9-case-sighting-comment-refused-90", "G9-case-does-NOT-claim-gh-missing",
        "G9-scope-control-preview-shows-the-comment-unguarded", "G9-reason-control-other-refusal-still-produced",
        "G9-case-attach-read-refused-90", "G9-reason-control-attach-other-refusal-still-produced",
    )

    # ------------------------------------------------------------- the calls --

    @classmethod
    def keel(cls, *args, outward=None, home=None, more=None):
        return cls.world.keel(*args, outward=outward, home=home or cls.home, more=more)

    @classmethod
    def target(cls, home, *words):
        done = cls.keel("signals-target", *words, home=home)
        there = os.path.exists(os.path.join(home, ".keel", "signals-target.txt"))
        if done.code != 0 or there != (words[0] == "-Repo"):
            raise AssertionError("signals-target %s did not do it: %s" % (words[0], done.text))

    @classmethod
    def without_target(cls, home, *args):
        """A reason control: the block is off, and the verb meets its own refusal for want of a destination."""
        cls.target(home, "-Clear")
        # Only the fake gh on the path, so that no git is reached either.
        done = cls.world.keel(*args, outward="allow", home=home, path=cls.world.fakes)
        cls.target(home, "-Repo", TARGET)
        return done

    @classmethod
    def fixture(cls, name, home, git=False):
        world, root = cls.world, cls.world.folder(name)
        cls.must(home, "init-project", "-Title", "outward guard fixture", "-Path", root, "-Tracker", "none")
        cls.must(home, "add-goal", "-Id", "G1", "-Text", "fixture goal", "-Path", root)
        cls.must(home, "add-workstream", "-Id", "W1", "-Title", "fixture workstream", "-Parent", "root", "-Goals", "G1",
                 "-Path", root)
        cls.must(home, "add-phase", "-Phase", "W1.1", "-Scope", "fixture phase", "-Actor", "agent", "-RunOrder", "1",
                 "-Path", root)
        if git:
            world.repo(root)
            write(os.path.join(root, "fixture.txt"), "fixture\n")
            world.commit(root)
            world.git(root, "remote", "add", "origin", os.path.join(root, "no-such-remote-directory"))
        return root

    @classmethod
    def must(cls, home, *args):
        return cls.world.must(*args, outward=None, home=home)

    @classmethod
    def signal(cls, root, home, detail, **fields):
        """Files a signal and returns its id and its file. Fields such as its issue number only a push would write."""
        done = cls.must(home, "signal", "-Kind", "gap", "-Phase", "W1.1", "-Detail", detail, "-Evidence",
                        "a fixture, no real defect", "-Path", root)
        made = re.search(r"Filed signal\s+(S\d{4})", done.text).group(1)
        path = os.path.join(home, ".keel", "signals", made + ".json")
        if fields:
            change_json(path, pushedAt="2026-01-01T00:00:00", **fields)
        return made, path, done

    # ------------------------------------------------------------- the cases --

    @classmethod
    def scenario(cls):
        cls.home = cls.world.home
        cls.root, cls.git_root = cls.fixture("fixture-project", cls.home), cls.fixture("fixture-gitrepo", cls.home, git=True)
        cls.target(cls.home, "-Repo", TARGET)
        cls.the_count()
        cls.push()
        cls.adopt()
        cls.resolve()
        cls.remote()
        cls.repo_shape()
        cls.relink()
        cls.visibility()
        cls.comment_and_attach()

    @classmethod
    def refused(cls, group, name, done, command):
        """The three rows of a verb that refuses: its code and the guard's text, the command it names, no false reason."""
        cls.record("%s-case-%s-refused-90" % (group, name), done.code == 90 and GUARD in done.text, done)
        cls.record(group + "-case-names-the-declined-command", re.search(command, done.text) is not None, done)
        cls.record(group + "-case-does-NOT-claim-gh-missing", NO_GH not in done.text, done)

    @classmethod
    def reason(cls, row, home, *args):
        done = cls.without_target(home, *args)
        cls.record(row, NO_TARGET in done.text and GUARD not in done.text, done)

    @classmethod
    def the_count(cls):
        every = outward = 0
        for path in glob.glob(os.path.join(WRAPPERS, "keel_state", "*.py")):
            with open(path, encoding="utf-8") as file:
                counts = outward_calls(file.read())
            every, outward = every + counts[0], outward + counts[1]
        cls.record("G0-ast-outward-count-equals-declared", outward == DECLARED,
                   "outward calls %d, declared %d; one added or removed needs its row here" % (outward, DECLARED))
        one = outward_calls("run(gh, ['issue', 'view', '1'])\ngit(root, 'status')\n")
        cls.record("G0-CONTROL-filter-discriminates", every > outward and one == (2, 1),
                   "the package: %d calls, %d outward; the sample: %d and %d" % ((every, outward) + one))

    @classmethod
    def push(cls):
        world, record, root, home = cls.world, cls.record, cls.root, cls.home
        cls.signal(root, home, "outward guard fixture signal", issue=1)
        # One with no issue has to wait to be sent, or the verb ends at 'Nothing to push', before the guard.
        cls.signal(root, home, "outward guard fixture pending signal")
        push = ("signals-push", "-Apply", "-Path", root)
        done = cls.keel(*push)
        # If the guard does not engage here, nothing below means anything.
        record("HARNESS-CONTROL-signals-push-guarded", GUARD in done.text, done)
        cls.refused("G1", "signals-push-apply", done, r"gh api --method POST repos/\S+/issues")

        blind = run(world.python("-c", _BLIND, world.folder("empty"), os.path.join(WRAPPERS, "keel_state", "main.py"), *push),
                    world.env(), world.base)
        record("G1-CONTROL-gh-missing-text-matched-in-process", blind.code == 90 and NO_GH in blind.text, blind)
        done = cls.keel("signals-push", "-Path", root)
        record("G1-scope-control-preview-not-guarded",
               done.code == 0 and "PREVIEW ONLY" in done.text and GUARD not in done.text, done)
        done = cls.keel("handoff", "-Next", "fixture next", "-Detail", "fixture detail", "-Path", root)
        record("G1-scope-control-handoff-not-guarded", done.code == 0 and GUARD not in done.text, done)
        cls.reason("G1-reason-control-other-refusal-still-produced", home, *push)

    @classmethod
    def adopt(cls):
        adopt = ("adopt-signal", "-Issue", "999999", "-Project", "fixture-project", "-Phase", "W1.1", "-Kind", "gap", "-Path",
                 cls.root)
        cls.refused("G2", "adopt-signal", cls.keel(*adopt), "gh issue view 999999")
        _, _, done = cls.signal(cls.root, cls.home, "scope control signal")
        cls.record("G2-scope-control-signal-not-guarded", done.code == 0 and GUARD not in done.text, done)
        cls.reason("G2-reason-control-other-refusal-still-produced", cls.home, *adopt)

    @classmethod
    def close(cls, signal_id):
        return ("resolve-signal", "-Id", signal_id, "-As", "PROMOTED", "-Detail", "fixture resolution", "-Addresses", "defect",
                "-CloseIssue", "-Path", cls.root)

    @classmethod
    def resolve(cls):
        """This verb does not refuse: it records the local half, says the other half was not done, and exits 0."""
        record = cls.record
        made, path, _ = cls.signal(cls.root, cls.home, "outward guard fixture signal", issue=424242)
        done = cls.keel(*cls.close(made))
        record("G3-case-resolve-signal-continues-0", done.code == 0 and GUARD in done.text, done)
        # Two calls in one verb: naming one of them would leave the other untested.
        record("G3-case-names-row3-comment-call",
               re.search(r"gh api --method POST repos/\S+/issues/424242/comments", done.text) is not None, done)
        record("G3-case-names-row4-close-call", "gh issue close 424242" in done.text, done)
        record("G3-case-does-NOT-claim-no-destination", NO_TARGET not in done.text, done)
        record("G3-case-local-resolution-still-recorded",
               made + " -> PROMOTED" in done.text and read_json(path)["state"] == "PROMOTED", done)
        _, _, done = cls.signal(cls.root, cls.home, "group 3 scope control")
        record("G3-scope-control-signal-not-guarded", done.code == 0 and GUARD not in done.text, done)
        made, _, _ = cls.signal(cls.root, cls.home, "outward guard fixture signal", issue=515151)
        cls.reason("G3-reason-control-no-destination-text-still-produced", cls.home, *cls.close(made))

    @classmethod
    def remote(cls):
        """status reads the remote. Under the guard it goes on and says that nothing was read, not that it failed."""
        world, record = cls.world, cls.record
        status = ("status", "-Path", cls.git_root)
        done = cls.keel(*status)
        record("G4-case-status-continues-0", done.code == 0 and GUARD in done.text, done)
        record("G4-case-names-the-declined-command", "ls-remote origin" in done.text, done)
        record("G4-case-does-NOT-claim-remote-unreachable", UNREACHABLE not in done.text, done)
        record("G4-scope-control-rest-of-status-intact", has(done.text, "root:", "goals:"), done)
        done = cls.keel(*status, outward="allow")
        record("G4-reason-control-unreachable-still-produced", UNREACHABLE in done.text and GUARD not in done.text, done)

        # With the temp folder moved the home is no longer inside it, so only the variable can engage the guard. Asked of
        # status alone: if 'block' did nothing, the worst is a reading of a remote that is a folder on this machine.
        away = world.folder("temp-elsewhere")
        moved = {"TEMP": away} if WINDOWS else {"TMPDIR": away}
        done = cls.keel(*status, outward="block", more=moved)
        record("G5-case-block-engages-from-a-non-sandboxed-home",
               done.code == 0 and GUARD in done.text and UNREACHABLE not in done.text, done)
        record("G5-case-block-names-the-variable-as-the-reason", "KEEL_OUTWARD" in done.text, done)
        done = cls.keel(*status, more=moved)
        record("G5-control-unset-does-NOT-engage-from-the-same-home",
               done.code == 0 and UNREACHABLE in done.text and GUARD not in done.text, done)

    @classmethod
    def repo_shape(cls):
        """A -Repo of a wrong shape is refused before the verb that writes first has written anything."""
        made, path, _ = cls.signal(cls.root, cls.home, "outward guard fixture signal", issue=616161)
        done = cls.keel(*cls.close(made), "-Repo", "a/b/c")
        cls.record("G6-case-bad-repo-refused-90-nothing-written",
                   done.code == 90 and NOT_A_REPO in done.text and read_json(path)["state"] == "OPEN", done)
        done = cls.keel(*cls.close(made), "-Repo", "example/fixture-other")
        cls.record("G6-control-good-repo-passes-the-check",
                   done.code == 0 and NOT_A_REPO not in done.text and read_json(path)["state"] != "OPEN", done)

    @classmethod
    def relink(cls):
        cls.signal(cls.root, cls.home, "outward guard fixture signal", issue=717171,
                   issueUrl="https://github.com/example/fixture-old/issues/717171")
        relink = ("signals-relink", "-From", "example/fixture-old", "-Path", cls.root)
        cls.refused("G7", "signals-relink", cls.keel(*relink), "gh issue view.*--repo " + TARGET)
        done = cls.keel("signals-relink", "-From", "example/fixture-none", "-Path", cls.root)
        cls.record("G7-scope-control-nothing-to-repoint-not-guarded",
                   done.code == 0 and "Nothing to re-point" in done.text and GUARD not in done.text, done)
        cls.reason("G7-reason-control-other-refusal-still-produced", cls.home, *relink)

    @classmethod
    def visibility(cls):
        """The visibility read: under the guard the preview goes on and says that it could not tell, and why."""
        record = cls.record
        cls.signal(cls.root, cls.home, "visibility fixture signal")
        preview = ("signals-push", "-Path", cls.root)
        done = cls.keel(*preview)
        record("G8-case-preview-visibility-not-read", done.code == 0 and has(done.text, VISIBILITY, "temp directory")
               and GUARD not in done.text and not cls.world.gh_calls(), done)
        done = cls.keel(*preview, outward="block")
        record("G8-case-block-names-its-reason",
               done.code == 0 and has(done.text, VISIBILITY, "KEEL_OUTWARD is set to 'block'"), done)
        done = cls.without_target(cls.home, *preview)
        record("G8-reason-control-other-refusal-still-produced",
               done.code == 90 and NO_TARGET in done.text and "Destination visibility" not in done.text, done)

    @classmethod
    def comment_and_attach(cls):
        """In a home of its own, so that the sighting is the only thing waiting to be sent."""
        record, home = cls.record, cls.world.folder("home9")
        root = cls.fixture("fixture-project9", home)
        cls.target(home, "-Repo", TARGET)
        made, _, _ = cls.signal(root, home, "outward guard fixture signal", issue=33,
                                issueUrl="https://github.com/%s/issues/33" % TARGET)
        cls.must(home, "signal", "-Id", made, "-Phase", "W1.1", "-Detail", "outward guard fixture sighting", "-Evidence",
                 "a fixture, no real defect", "-Path", root)
        push = ("signals-push", "-Apply", "-Path", root)
        done = cls.keel(*push, home=home)
        record("G9-case-sighting-comment-refused-90",
               done.code == 90 and has(done.text, GUARD, "gh api --method POST repos/%s/issues/33/comments" % TARGET), done)
        record("G9-case-does-NOT-claim-gh-missing", NO_GH not in done.text, done)
        done = cls.keel("signals-push", "-Path", root, home=home)
        record("G9-scope-control-preview-shows-the-comment-unguarded",
               done.code == 0 and has(done.text, "PREVIEW ONLY", "COMMENT 1 -> ") and GUARD not in done.text, done)
        cls.reason("G9-reason-control-other-refusal-still-produced", home, *push)

        free, _, _ = cls.signal(root, home, "outward guard fixture unlinked signal")
        attach = ("signals-relink", "-Id", free, "-Issue", "34", "-Path", root)
        done = cls.keel(*attach, home=home)
        record("G9-case-attach-read-refused-90",
               done.code == 90 and has(done.text, GUARD, "gh issue view 34 --repo " + TARGET), done)
        cls.reason("G9-reason-control-attach-other-refusal-still-produced", home, *attach)


if __name__ == "__main__":
    main()
