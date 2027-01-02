"""The suite for quarantine: what a project with "quarantine": true may not put in a tracked folder.

  R1  its handoff goes to the quarantine store under the state home, not into the repo
  R2  a signal's evidence longer than a reference is refused, exit 97
  R3  a declared docs folder is refused by keel-index.ps1, exit 90, because the index copies headings into the repo

Each row about the quarantined project stands beside the same call on a project without the flag, which must not be
refused: a tool that refused everybody would otherwise pass. R3 also asks for the word in the message, since that
script has ten other refusals with the same code.
"""
import os
import re

from harness import REPO, WINDOWS, Suite, change_json, main, rows, run, write

INDEX = os.path.join(REPO, "plugins", "keel-project", "skills", "keel-project-context", "wrappers", "keel-index.ps1")
LONG = "e" * 300


def project(world, name, *flags):
    root = world.folder(name)
    write(os.path.join(root, "docs", "note.md"), "# Fixture note\n")
    world.must("init-project", "-Title", "quarantine suite fixture", "-Path", root, "-Tracker", "none", *flags)
    change_json(os.path.join(root, "keel.json"), docs="docs")
    world.must("add-goal", "-Id", "G1", "-Text", "fixture goal", "-Path", root)
    world.must("add-workstream", "-Id", "W1", "-Title", "fixture workstream", "-Parent", "root", "-Goals", "G1", "-Path", root)
    world.must("add-phase", "-Phase", "W1.1", "-Scope", "fixture phase", "-Actor", "agent", "-RunOrder", "1", "-Path", root)
    return root


def in_quarantine(path):
    return re.search(r"[\\/]quarantine[\\/]", path) is not None


@rows
class Quarantine(Suite):
    ROWS = (
        "HARNESS-CONTROL-quarantined-signal-refused",
        "R1-quarantined-handoff-outside-repo", "R1-control-handoff-inside-repo",
        "R2-quarantined-evidence-refused", "R2-control-evidence-accepted",
        "R3-quarantined-docsroot-refused", "R3-control-docsroot-not-refused",
    )
    SKIP = {} if WINDOWS else {name: "keel-index.ps1 is a PowerShell script, for Windows" for name in ROWS[5:]}

    @classmethod
    def scenario(cls):
        world, record = cls.world, cls.record
        held, control = project(world, "fixture-quarantined", "-Quarantine"), project(world, "fixture-control")

        def signal(root, detail):
            return world.keel("signal", "-Kind", "gap", "-Phase", "W1.1", "-Detail", detail, "-Evidence", LONG, "-Path", root)

        def handoff(root):
            done = world.keel("handoff", "-Next", "fixture next", "-Detail", "fixture detail", "-Path", root)
            found = re.search(r"(?m)Handoff written:\s*(.+?)\s*$", done.text)
            return done, os.path.join(root, found.group(1)) if found else ""  # an absolute path stays as it is

        # If this one is not refused, the suite is not reaching the mechanism and no row below means anything.
        done = signal(held, "harness control")
        record("HARNESS-CONTROL-quarantined-signal-refused", done.code == 97, done)

        done, path = handoff(held)
        record("R1-quarantined-handoff-outside-repo",
               done.code == 0 and os.path.isfile(path) and not path.startswith(held + os.sep) and in_quarantine(path), done)
        done, path = handoff(control)
        record("R1-control-handoff-inside-repo",
               done.code == 0 and os.path.isfile(path) and path.startswith(control + os.sep) and not in_quarantine(path), done)

        done = signal(held, "r2 quarantined")
        record("R2-quarantined-evidence-refused", done.code == 97 and "quarantine" in done.text, done)
        done = signal(control, "r2 control")
        record("R2-control-evidence-accepted", done.code == 0, done)

        if WINDOWS:
            def index(root):
                return run(["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", INDEX, "-Path", root],
                           world.env(), world.base)

            done = index(held)
            record("R3-quarantined-docsroot-refused", done.code == 90 and "quarantine" in done.text, done)
            # Not 0: an index that was never built is exit 1, which has nothing to do with quarantine.
            done = index(control)
            record("R3-control-docsroot-not-refused", done.code in (0, 1) and "quarantine" not in done.text, done)


if __name__ == "__main__":
    main()
