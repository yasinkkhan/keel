"""Runs the suites of keel's state tool, side by side, and prints every test and the totals.

    python scripts/tests/run.py               all of them
    python scripts/tests/run.py items ...     those named, without 'test_' and '.py'
    python scripts/tests/run.py --jobs 1      one after another

Each suite is a program of its own (python scripts/tests/test_items.py runs one alone). Exit 0: every suite ran at
least one test and none failed. Exit 1: one failed, or ran no test.
"""
import argparse
import concurrent.futures
import glob
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
LIMIT = 1200


def names():
    return sorted(os.path.basename(path)[len("test_"):-len(".py")] for path in glob.glob(os.path.join(HERE, "test_*.py")))


def run_suite(name, extra_env=None):
    """(its exit code, tests run, tests skipped, seconds, its log)."""
    start = time.time()
    try:
        done = subprocess.run([sys.executable, "-B", os.path.join(HERE, "test_%s.py" % name)], stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, env=dict(os.environ, **(extra_env or {})), timeout=LIMIT, check=False)
        code, log = done.returncode, done.stdout
    except subprocess.TimeoutExpired as late:
        code, log = 1, (late.stdout or b"") + b"\nstopped: it ran too long\n"
    log = log.decode("utf-8", "replace").replace("\r\n", "\n")
    ran = re.findall(r"(?m)^Ran (\d+) tests? in", log)
    skipped = re.findall(r"(?m)^(?:OK|FAILED) \(.*?skipped=(\d+)", log)
    return code, int(ran[-1]) if ran else 0, int(skipped[-1]) if skipped else 0, time.time() - start, log


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("suites", nargs="*")
    parser.add_argument("--jobs", type=int, default=min(4, os.cpu_count() or 1))
    options = parser.parse_args()
    unknown = [name for name in options.suites if name not in names()]
    if unknown:
        parser.error("no suite named %s; there are %s" % (", ".join(unknown), ", ".join(names())))
    chosen = options.suites or names()
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    print("Python %s on %s" % (sys.version.split()[0], sys.platform), flush=True)
    totals, failed = [], False
    with concurrent.futures.ThreadPoolExecutor(options.jobs) as pool:
        running = {pool.submit(run_suite, name): name for name in chosen}
        for future in concurrent.futures.as_completed(running):
            name, (code, ran, skipped, seconds, log) = running[future], future.result()
            print("\n===== %s =====\n%s" % (name, log), flush=True)
            # A suite whose every test was skipped has tested nothing either.
            bad = code != 0 or ran - skipped <= 0
            failed = failed or bad
            totals.append("%-20s %s  %d test(s) run, %d skipped, %.0f s"
                          % (name, "FAILED" if bad else "ok    ", ran - skipped, skipped, seconds))
    print("\n===== totals =====\n" + "\n".join(sorted(totals)))
    return 1 if failed or not chosen else 0


if __name__ == "__main__":
    sys.exit(main())
