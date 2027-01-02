"""Shows that each suite can fail: runs it on a copy of the plugin that holds a fault, and names the row that must see it.

    python scripts/tests/faults.py                every suite
    python scripts/tests/faults.py items ...      those named
    python scripts/tests/faults.py --self-test    gives each suite the unchanged plugin as its fault; each must be reported

Each suite runs twice, on an unchanged copy, which must pass, and on the faulted one, where the row named below must fail.
A new suite needs a fault here: one without is reported. Exit 0: every fault was seen. Exit 1: one was not.
"""
import argparse
import concurrent.futures
import os
import re
import sys
import tempfile

from harness import WRAPPERS, alter
from run import names, run_suite

_SH_RUN = 'exec "$python" $three -I -S -X "pycache_prefix=$cache/keel/pycache" "$here/keel_state/main.py" "$@"\n'


def _cmd_run(name, command):
    run = ':%s\r\n%s %%KEEL_FLAGS%% "%%~dp0keel_state\\main.py" %%*\r\nexit /b ' % (name, command)
    return "keel.cmd", run + "%errorlevel%", run + "0"


# Suite: (the row that must fail, the edits that make the fault).
FAULTS = {
    "concurrent_writes": ("HELD-exit-89", [
        ("keel_state/locks.py", "def enter(target, what):\n", "def enter(target, what):\n    return\n\n\ndef _unused(target, what):\n")]),
    "dispatch_check": ("a-case-new-file-named", [
        ("keel_state/binding_write.py", 'return "new" if there and not before else "removed" if before and not there else "changed"',
         'return "changed"')]),
    "items": ("f-case-quarantine-two-line-detail-97", [
        ("keel_state/write_item.py", "        _refuse_content(project, options.Detail)\n", "        pass\n")]),
    "outward_guard": ("HARNESS-CONTROL-signals-push-guarded", [
        ("keel_state/proc.py", "    if full(HOME).lower().startswith(", "    if False and full(HOME).lower().startswith(")]),
    "quarantine": ("R1-quarantined-handoff-outside-repo", [
        ("keel_state/paths.py", "    return bool(value)\n", "    return False\n")]),
    "launcher": ("LAUNCH-refusal-code-passed-on", [
        ("keel", _SH_RUN, _SH_RUN[len("exec "):] + "            exit 0\n"),
        _cmd_run("python3", "python3"), _cmd_run("python", "python"), _cmd_run("py", "py -3")]),
}


def check(base, suite, unchanged):
    """(whether the fault was seen, what to print)."""
    if suite not in FAULTS:
        return False, "no fault is written for it"
    row, edits = FAULTS[suite]
    clean = alter(WRAPPERS, os.path.join(base, suite, "clean"), ())
    code, ran, _, _, log = run_suite(suite, {"KEEL_TEST_WRAPPERS": clean})
    if code != 0 or not ran:
        return False, "it does not pass on the unchanged plugin, so a failure below would prove nothing\n" + log
    faulted = clean if unchanged else alter(WRAPPERS, os.path.join(base, suite, "faulted"), edits)
    code, ran, _, _, log = run_suite(suite, {"KEEL_TEST_WRAPPERS": faulted})
    failed = sorted(set(re.findall(r"(?m)^(?:FAIL|ERROR): test_(\S+)", log)))
    text = "%d test(s) run on the fault, exit %d, %d row(s) failed: %s" % (ran, code, len(failed), ", ".join(failed) or "none")
    return code != 0 and row in failed, "%s must fail. %s" % (row, text)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("suites", nargs="*")
    parser.add_argument("--jobs", type=int, default=min(4, os.cpu_count() or 1))
    parser.add_argument("--self-test", action="store_true")
    options = parser.parse_args()
    chosen = options.suites or names()
    unknown = [name for name in chosen if name not in names()]
    if unknown:
        parser.error("no suite named %s; there are %s" % (", ".join(unknown), ", ".join(names())))
    missed = []
    with tempfile.TemporaryDirectory(prefix="keel-faults-") as base, concurrent.futures.ThreadPoolExecutor(options.jobs) as pool:
        running = {pool.submit(check, os.path.realpath(base), name, options.self_test): name for name in chosen}
        for future in concurrent.futures.as_completed(running):
            name, (seen, text) = running[future], future.result()
            print("%-20s %s  %s" % (name, "seen    " if seen else "NOT SEEN", text), flush=True)
            if not seen:
                missed.append(name)
    if options.self_test:
        good = len(missed) == len(chosen)
        print("self-test: %d of %d unchanged plugins reported as a fault nobody saw" % (len(missed), len(chosen)))
        return 0 if good else 1
    print("%d of %d faults seen" % (len(chosen) - len(missed), len(chosen)))
    return 1 if missed else 0


if __name__ == "__main__":
    sys.exit(main())
