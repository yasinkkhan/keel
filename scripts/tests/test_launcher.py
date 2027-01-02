"""The suite for the launcher: 'keel' on Linux and macOS, 'keel.cmd' on Windows.

It finds a Python that is new enough, starts the tool with the words it was given and passes its exit code on. Run from a
copy of the plugin in a folder whose name holds a space.
"""
import os

from harness import PYTHON, WINDOWS, WRAPPERS, Suite, alter, main, rows, run, tree_hash, write


@rows
class Launcher(Suite):
    ROWS = ("LAUNCH-same-text-as-the-tool", "LAUNCH-from-a-folder-with-a-space", "LAUNCH-refusal-code-passed-on",
            "LAUNCH-passes-over-a-python-that-fails", "LAUNCH-no-python-90", "LAUNCH-writes-nothing-in-the-plugin")

    @classmethod
    def launch(cls, wrappers, *args, **around):
        name = os.path.join(wrappers, "keel.cmd" if WINDOWS else "keel")
        command = [name] if WINDOWS else ["/bin/sh", name]
        return run(command + list(args), cls.world.env(**around), cls.world.base)

    @classmethod
    def scenario(cls):
        world, record = cls.world, cls.record
        wrappers = alter(WRAPPERS, world.folder("a folder"), ())
        before = tree_hash(wrappers)
        # The Python that runs the suite, found by name as a user's would be.
        found = {"first": os.path.dirname(PYTHON)}
        root = world.folder("project")
        done = cls.launch(wrappers, "init-project", "-Path", root, "-Title", "launcher fixture", "-NoGit", **found)
        record("LAUNCH-from-a-folder-with-a-space", done.code == 0 and os.path.isfile(os.path.join(root, "keel.json")), done)
        asked = ("status", "-Path", root)
        done, direct = cls.launch(wrappers, *asked, **found), world.keel(*asked, wrappers=wrappers)
        record("LAUNCH-same-text-as-the-tool", done.code == 0 and "root:" in done.text and done.text == direct.text, done)
        done = cls.launch(wrappers, "set-stage", "-Path", root, "-Phase", "W9.9", "-Stage", "planning", **found)
        record("LAUNCH-refusal-code-passed-on", done.code == 94 and "is not declared" in done.text, done)

        # Windows puts a python3 on the path that only opens its store; another system can have one that is too old.
        broken = world.folder("broken")
        for name in ("python3", "python"):
            path = os.path.join(broken, name + (".cmd" if WINDOWS else ""))
            write(path, "@exit /b 1\r\n" if WINDOWS else "#!/bin/sh\nexit 1\n")
            os.chmod(path, 0o755)
        only = world.folder("only")
        # One name of each that fails, and under the next name one that works.
        if WINDOWS:
            write(os.path.join(only, "python3.cmd"), "@exit /b 1\r\n")
            write(os.path.join(only, "python.cmd"), '@"%s" %%*\r\n' % PYTHON)
        else:
            write(os.path.join(only, "python3"), "#!/bin/sh\nexit 1\n")
            write(os.path.join(only, "python"), '#!/bin/sh\nexec "%s" "$@"\n' % PYTHON)
            for name in ("python3", "python"):
                os.chmod(os.path.join(only, name), 0o755)
        done = cls.launch(wrappers, *asked, path=only)
        record("LAUNCH-passes-over-a-python-that-fails", done.code == 0 and "root:" in done.text, done)
        done = cls.launch(wrappers, *asked, path=broken)
        record("LAUNCH-no-python-90", done.code == 90 and "needs Python 3.9 or newer" in done.text, done)
        record("LAUNCH-writes-nothing-in-the-plugin", before != "" and tree_hash(wrappers) == before,
               "the same files before and after: %s" % (tree_hash(wrappers) == before))


if __name__ == "__main__":
    main()
