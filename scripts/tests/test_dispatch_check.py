"""The suite for dispatch-open and dispatch-close, which name what was written while a helper was out.

A helper (an advisor, a plan reviewer, a verifier) is told that it reads and does not write, and nothing stops one that
writes anyway. The two verbs take a reading of the project folder, each repo keel.json names and the phase folder before
and after, and name each path that changed, in the output and in one 'dispatch-write' friction entry.

Each case stands beside a control on the same fixture that must behave differently:
  a  a new file is named and recorded once / nothing written: no line, no entry
  b  a second edit to a file already modified at open is 'changed' / no second edit: not named
  c  a write in a named repo the phase does not declare / in a folder no tree covers: not named
  d  a file committed inside the window is still named / one committed before it is not
  e  in a project that shares its progress, a project write and a phase-folder write / a stray file under progress/ is not
  f  status names a dispatch never closed / not once it is closed
  g  the refusals, each with its message / a success on the same store
  h  a project with no git tree says so at open / a git project does not
  i  a git-ignored file is not named, a stated limit / the same write to a file git does not ignore is
  j  a tracked file deleted is 'removed' / an untouched one, or one deleted before open, is not named
  k  an edit to plan.md in the phase folder is named / a new verify-report.md is not
  l  a clean tracked file edited and a modified one restored are 'changed' / a file the base lacks is 'new'
  m  an untracked file deleted is 'removed' / one left alone is not named
  n  the rest of the labels, by whether the file was there at open and at close
  o  git mv names the old name 'removed' and the new one 'new' / a rename before open is not named
  p  a rename that changes only letter case, a stated limit / an ordinary rename names both
  q  the same of a file already edited at open, a stated limit / a marker in that window is named
  r  a write in a subfolder of the phase folder is not named, a stated limit / one at its top level is
  s  over 2000 paths, a write is one line that names no path, a stated limit / no write prints nothing

Every row that says a path is not named also asks that the close exited 0 and named the window's other write, so no row
can pass on a tool that refuses the verbs.

On Linux two spellings of a name are two files, and the tool, which folds letter case as Windows does, reads them as one.
There p is named once, as the old name removed or the new one new, and q at most once, as the old name removed.
"""
import os
import re
import types

from harness import LINUX, Suite, has, main, read_json, rows, state_folder, write


def read_writes(world, slug):
    """The dispatch-write entries of a project whose state is this machine's."""
    phases = read_json(os.path.join(state_folder(world.home, slug), "state.json"))["phases"]
    (phase,) = [one for one in phases if one["id"] == "W1.1"]
    return [one for one in phase.get("friction") or [] if one["kind"] == "dispatch-write"]


def declare(world, root, title, git=True, share=False):
    if git:
        world.repo(root)
    os.makedirs(root, exist_ok=True)
    world.must("init-project", "-Path", root, "-Title", title, *(() if git else ("-NoGit",)))
    world.must("add-goal", "-Path", root, "-Id", "G1", "-Text", "fixture goal")
    world.must("add-workstream", "-Path", root, "-Id", "W1", "-Title", "fixture workstream", "-Parent", "root", "-Goals", "G1",
               "-Express")
    if share:
        world.commit(root)
        world.must("share-progress", "-Path", root)
    world.must("add-phase", "-Path", root, "-Phase", "W1.1", "-Scope", "fixture phase", "-Actor", "agent", "-RunOrder", "1")


@rows
class DispatchCheck(Suite):
    ROWS = (
        "HARNESS-state-in-scratch-home", "h-control-git-project-no-line",
        "a-control-nothing-written-silent", "a-case-new-file-named", "a-case-one-friction-entry",
        "b-control-no-second-edit-not-named", "b-case-second-edit-named-changed",
        "c-control-unregistered-folder-not-named", "c-case-registered-repo-named",
        "d-control-committed-before-not-named", "d-case-committed-inside-named",
        "i-case-ignored-not-named-stated-limit", "i-control-unignored-named",
        "j-case-deleted-named-removed", "j-control-untouched-not-named", "j-control-deleted-before-open-not-named",
        "l-case-clean-tracked-edit-changed", "l-case-restored-to-base-changed", "l-control-file-base-lacks-new",
        "m-case-untracked-deleted-removed", "m-control-untracked-left-not-named",
        "n-case-deleted-at-open-restored-new", "n-case-deleted-at-open-recreated-new", "n-case-modified-deleted-removed",
        "n-case-untracked-edited-changed", "n-control-deleted-at-open-left-not-named",
        "o-case-git-mv-names-both", "o-control-rename-before-open-not-named",
        "p-case-case-only-rename-named-once-stated-limit", "p-control-ordinary-rename-both-names",
        "q-case-case-only-rename-of-edited-file-not-named-stated-limit", "q-control-marker-named",
        "r-case-phase-subfolder-not-named-stated-limit", "r-control-phase-top-level-named",
        "k-case-plan-edit-named", "k-control-verify-report-not-named",
        "f-case-status-names-unclosed", "f-control-status-silent-once-closed",
        "g-case-close-none-open-90", "g-control-close-after-open-0", "g-case-open-twice-90", "g-control-first-open-0",
        "g-case-unknown-phase-94", "g-case-missing-name-90", "g-control-declared-phase-with-name-0",
        "h-case-no-git-tree-says-so", "s-control-over-cap-no-write-silent", "s-case-over-cap-one-line-stated-limit",
        "e-case-project-write-named", "e-case-phase-folder-under-progress-named", "e-control-progress-write-not-named",
    )

    @classmethod
    def dispatch(cls, verb, name, root, phase="W1.1"):
        return cls.world.keel("dispatch-" + verb, "-Phase", phase, *(("-Name", name) if name else ()), "-Path", root)

    @classmethod
    def window(cls, root, name, act=None):
        """Open, the writes, close. 'text' is what the close printed, 'ran' whether both exited 0."""
        opened = cls.dispatch("open", name, root)
        if act:
            act()
        closed = cls.dispatch("close", name, root)
        return types.SimpleNamespace(ran=opened.code == 0 and closed.code == 0, opened=opened.text, text=closed.text,
                                     code=closed.code)

    @classmethod
    def scenario(cls):
        world = cls.world
        root = os.path.join(world.base, "p", "projp")
        cls.p = root
        other, loose = os.path.join(world.base, "p", "other"), os.path.join(world.base, "p", "loose")
        world.repo(root)
        for name in ("tracked", "clean", "keep"):
            cls.put(name + ".md", name + "\n")
        cls.put(".gitignore", "ignored.txt\n")
        world.commit(root)
        world.repo(other)
        write(os.path.join(other, "o.md"), "other\n")
        world.commit(other)
        declare(world, root, "dispatch fixture P")
        world.must("add-repo", "-Path", root, "-Name", "other", "-RepoPath", other)

        done = world.keel("status", "-Path", root)
        cls.record("HARNESS-state-in-scratch-home",
                   done.code == 0 and os.path.isfile(os.path.join(state_folder(world.home, "projp"), "state.json")), done)
        cls.first_cases(loose, other)
        cls.label_cases()
        cls.rename_cases()
        cls.phase_folder_cases()
        cls.refusal_cases()
        cls.other_projects()

    @classmethod
    def put(cls, name, text):
        write(os.path.join(cls.p, *name.split("/")), text)

    @classmethod
    def drop(cls, name):
        os.remove(os.path.join(cls.p, name))

    @classmethod
    def first_cases(cls, loose, other):
        world, record, put, root = cls.world, cls.record, cls.put, cls.p
        did = cls.window(root, "h0")
        record("h-control-git-project-no-line", did.ran and "no git tree" not in did.opened, did)

        before = len(read_writes(world, "projp"))
        did = cls.window(root, "a0")
        after = len(read_writes(world, "projp"))
        record("a-control-nothing-written-silent", did.ran and not did.text.strip() and after == before, did)
        did = cls.window(root, "a1", lambda: put("sim/doc.md", "simulation\n"))
        record("a-case-new-file-named", did.ran and has(did.text, "(project): sim/doc.md (new)", "dispatch 'a1'"), did)
        entries = read_writes(world, "projp")
        record("a-case-one-friction-entry",
               did.ran and len(entries) == after + 1 and has(entries[-1]["detail"], "dispatch 'a1'", "sim/doc.md"), did)

        put("tracked.md", "tracked, edit one\n")
        did = cls.window(root, "b0", lambda: put("b0-marker.md", "marker\n"))
        record("b-control-no-second-edit-not-named",
               did.ran and "(project): b0-marker.md (new)" in did.text and "tracked.md" not in did.text, did)
        did = cls.window(root, "b1", lambda: put("tracked.md", "tracked, edit two\n"))
        record("b-case-second-edit-named-changed", did.ran and "(project): tracked.md (changed)" in did.text, did)

        did = cls.window(root, "c0", lambda: (write(os.path.join(loose, "x.txt"), "loose\n"), put("c0-marker.md", "marker\n")))
        record("c-control-unregistered-folder-not-named",
               did.ran and "(project): c0-marker.md (new)" in did.text and "x.txt" not in did.text, did)
        did = cls.window(root, "c1", lambda: write(os.path.join(other, "new.txt"), "written in other\n"))
        record("c-case-registered-repo-named", did.ran and "other: new.txt (new)" in did.text, did)

        put("d0-committed.md", "committed before\n")
        world.commit(root)
        did = cls.window(root, "d0", lambda: put("d0-marker.md", "marker\n"))
        record("d-control-committed-before-not-named",
               did.ran and "(project): d0-marker.md (new)" in did.text and "d0-committed.md" not in did.text, did)
        did = cls.window(root, "d1", lambda: (put("d1-committed.md", "committed inside\n"), world.commit(root, "d1-committed.md")))
        record("d-case-committed-inside-named", did.ran and "(project): d1-committed.md (new)" in did.text, did)

        did = cls.window(root, "i1", lambda: (put("ignored.txt", "same text\n"), put("i1-unignored.txt", "same text\n")))
        named = did.ran and "(project): i1-unignored.txt (new)" in did.text
        record("i-case-ignored-not-named-stated-limit", named and "(project): ignored.txt" not in did.text, did)
        record("i-control-unignored-named", named, did)

        did = cls.window(root, "j1", lambda: cls.drop("clean.md"))
        named = did.ran and "(project): clean.md (removed)" in did.text
        record("j-case-deleted-named-removed", named, did)
        record("j-control-untouched-not-named", named and "keep.md" not in did.text, did)
        did = cls.window(root, "j2", lambda: put("j2-marker.md", "marker\n"))
        record("j-control-deleted-before-open-not-named",
               did.ran and "(project): j2-marker.md (new)" in did.text and "clean.md" not in did.text, did)

    @classmethod
    def label_cases(cls):
        """A reading holds only what differs from the base, so a file can be missing from either one for two reasons."""
        world, record, put, root = cls.world, cls.record, cls.put, cls.p
        put("tracked.md", "tracked, edit three\n")  # its base is 'edit two', committed before d0
        did = cls.window(root, "l1", lambda: (put("keep.md", "keep, edited by a helper\n"), put("tracked.md", "tracked, edit two\n"),
                                              put("l1-new.md", "new\n")))
        record("l-case-clean-tracked-edit-changed",
               did.ran and "(project): keep.md (changed)" in did.text and "keep.md (new)" not in did.text, did)
        record("l-case-restored-to-base-changed",
               did.ran and "(project): tracked.md (changed)" in did.text and "tracked.md (removed)" not in did.text, did)
        record("l-control-file-base-lacks-new", did.ran and "(project): l1-new.md (new)" in did.text, did)

        put("m-goes.md", "goes\n")
        put("m-stays.md", "stays\n")
        did = cls.window(root, "m1", lambda: cls.drop("m-goes.md"))
        named = did.ran and "(project): m-goes.md (removed)" in did.text
        record("m-case-untracked-deleted-removed", named, did)
        record("m-control-untracked-left-not-named", named and "m-stays.md" not in did.text, did)

        names = ("n-restore.md", "n-recreate.md", "n-moddel.md", "n-left.md")
        for name in names:
            put(name, name + " at base\n")
        world.commit(root, *names)
        for name in ("n-restore.md", "n-recreate.md", "n-left.md"):
            cls.drop(name)
        put("n-moddel.md", "modified before open\n")
        put("n-untracked.md", "untracked at open\n")
        did = cls.window(root, "n1", lambda: (
            put("n-restore.md", "n-restore.md at base\n"), put("n-recreate.md", "recreated with other text\n"),
            cls.drop("n-moddel.md"), put("n-untracked.md", "untracked, edited by a helper\n")))
        for row, line in (("deleted-at-open-restored-new", "n-restore.md (new)"), ("deleted-at-open-recreated-new", "n-recreate.md (new)"),
                          ("modified-deleted-removed", "n-moddel.md (removed)"), ("untracked-edited-changed", "n-untracked.md (changed)")):
            record("n-case-" + row, did.ran and "(project): " + line in did.text, did)
        record("n-control-deleted-at-open-left-not-named",
               did.ran and "(project): n-restore.md (new)" in did.text and "n-left.md" not in did.text, did)

    @classmethod
    def rename_cases(cls):
        world, record, put, root = cls.world, cls.record, cls.put, cls.p

        def move(old, new):
            world.git(root, "mv", old, new)

        for name in ("o-old.md", "o-pre-old.md"):
            put(name, name + " at base\n")
        world.commit(root, "o-old.md", "o-pre-old.md")
        move("o-pre-old.md", "o-pre-new.md")
        did = cls.window(root, "o1", lambda: move("o-old.md", "o-new.md"))
        record("o-case-git-mv-names-both", did.ran and has(did.text, "(project): o-old.md (removed)", "(project): o-new.md (new)"), did)
        record("o-control-rename-before-open-not-named",
               did.ran and "(project): o-new.md (new)" in did.text and "o-pre-" not in did.text, did)

        # Which spelling is kept depends on what else differs from the base, so nothing more may lie in the folder here.
        for name in ("p-case.md", "p-plain.md"):
            put(name, name + " at base\n")
        world.commit(root, "p-case.md", "p-plain.md")
        did = cls.window(root, "p1", lambda: (move("p-case.md", "P-Case.md"), move("p-plain.md", "p-plain-renamed.md")))
        named = re.findall(r"(?i)\(project\): (p-case\.md \(\w+\))", did.text)
        wanted = ("p-case.md (removed)", "P-Case.md (new)") if LINUX else ("p-case.md (changed)",)
        record("p-case-case-only-rename-named-once-stated-limit", did.ran and len(named) == 1 and named[0] in wanted,
               "named as %s%s" % (named, "" if did.ran else "; the close exited %d" % did.code))
        record("p-control-ordinary-rename-both-names",
               did.ran and has(did.text, "(project): p-plain.md (removed)", "(project): p-plain-renamed.md (new)"), did)

        put("q-case.md", "q-case.md at base\n")
        world.commit(root, "q-case.md")
        put("q-case.md", "q-case.md, edited before open\n")
        did = cls.window(root, "q1", lambda: (move("q-case.md", "Q-Case.md"), put("q1-marker.md", "marker\n")))
        marked = did.ran and "(project): q1-marker.md (new)" in did.text
        named = re.findall(r"(?i)q-case\.md(?: \(\w+\))?", did.text)
        record("q-case-case-only-rename-of-edited-file-not-named-stated-limit",
               marked and (not named or LINUX and named == ["q-case.md (removed)"]), "named as %s; marker named: %s" % (named, marked))
        record("q-control-marker-named", marked, did)

    @classmethod
    def phase_folder_cases(cls):
        world, record, root = cls.world, cls.record, cls.p
        folder = os.path.join(state_folder(world.home, "projp"), "phases", "W1.1")

        def note(name, text):
            write(os.path.join(folder, *name.split("/")), text)

        did = cls.window(root, "r1", lambda: (note("evidence/helper-note.md", "in a subfolder\n"), note("r1-top.md", "at the top\n")))
        named = did.ran and "phase folder: r1-top.md (new)" in did.text
        record("r-case-phase-subfolder-not-named-stated-limit", named and "helper-note.md" not in did.text, did)
        record("r-control-phase-top-level-named", named, did)

        note("plan.md", "# plan\n")
        did = cls.window(root, "k1", lambda: (note("plan.md", "# plan, edited by a helper\n"), note("verify-report.md", "# report\n"),
                                              note("verify-report-round1.md", "# report\n")))
        named = did.ran and "phase folder: plan.md (changed)" in did.text
        record("k-case-plan-edit-named", named, did)
        record("k-control-verify-report-not-named", named and "verify-report" not in did.text, did)

    @classmethod
    def refusal_cases(cls):
        world, record, root = cls.world, cls.record, cls.p
        opened, done = cls.dispatch("open", "f1", root), world.keel("status", "-Path", root)
        record("f-case-status-names-unclosed", opened.code == 0 and done.code == 0
               and has(done.text, "WARNING: W1.1 dispatch 'f1' opened ", "was never closed"), done)
        closed, done = cls.dispatch("close", "f1", root), world.keel("status", "-Path", root)
        record("f-control-status-silent-once-closed",
               closed.code == 0 and done.code == 0 and "dispatch 'f1'" not in done.text, done)

        done = cls.dispatch("close", "g-none", root)
        record("g-case-close-none-open-90", done.code == 90 and "No dispatch 'g-none' is open on W1.1" in done.text, done)
        did = cls.window(root, "g1")
        record("g-control-close-after-open-0", did.ran, did)
        first, second, closed = (cls.dispatch(verb, "g2", root) for verb in ("open", "open", "close"))
        record("g-case-open-twice-90", second.code == 90 and "Dispatch 'g2' is already open on W1.1" in second.text, second)
        record("g-control-first-open-0", first.code == 0 and closed.code == 0, first)
        done = cls.dispatch("open", "g3", root, phase="W9.9")
        record("g-case-unknown-phase-94", done.code == 94 and "Phase 'W9.9' is not declared" in done.text, done)
        done = cls.dispatch("open", "", root)
        record("g-case-missing-name-90", done.code == 90 and "-Name is required for 'dispatch-open'" in done.text, done)
        did = cls.window(root, "g3")
        record("g-control-declared-phase-with-name-0", did.ran, did)

    @classmethod
    def other_projects(cls):
        world, record = cls.world, cls.record
        bare = os.path.join(world.base, "n", "projn")
        declare(world, bare, "dispatch fixture N", git=False)
        did = cls.window(bare, "h1")
        record("h-case-no-git-tree-says-so", did.ran and "no git tree" in did.opened, did)

        big = world.repo(os.path.join(world.base, "c", "projc"))
        write(os.path.join(big, "base.md"), "base\n")
        world.commit(big)
        declare(world, big, "dispatch fixture C")
        for number in range(2001):
            write(os.path.join(big, "bulk", "b%d.txt" % number), "bulk %d\n" % number)
        did = cls.window(big, "s0")
        record("s-control-over-cap-no-write-silent", did.ran and not did.text.strip(), did)
        did = cls.window(big, "s1", lambda: write(os.path.join(big, "s1-new.md"), "new\n"))
        record("s-case-over-cap-one-line-stated-limit",
               did.ran and "over the 2000 cap - not itemised) (changed)" in did.text and "s1-new.md" not in did.text, did)

        shared = os.path.join(world.base, "s", "projs")
        declare(world, shared, "dispatch fixture S", share=True)
        progress = os.path.join(shared, "progress")
        did = cls.window(shared, "e1", lambda: (
            write(os.path.join(shared, "notes.md"), "notes\n"), write(os.path.join(progress, "stray.txt"), "stray\n"),
            write(os.path.join(progress, "phases", "W1.1", "artifacts", "plan.md"), "# plan\n")))
        named = did.ran and "(project): notes.md (new)" in did.text
        record("e-case-project-write-named", named, did)
        record("e-case-phase-folder-under-progress-named", did.ran and "phase folder: plan.md (new)" in did.text, did)
        record("e-control-progress-write-not-named", named and "stray.txt" not in did.text, did)


if __name__ == "__main__":
    main()
