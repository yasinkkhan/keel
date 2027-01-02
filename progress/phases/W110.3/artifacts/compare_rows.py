"""The script of W110.3-C1: every row name an old suite prints against the names its port prints.

    python compare_rows.py old <copy> <folder>      runs the five old suites and writes the names each records to <folder>
    python compare_rows.py compare <folder> <log>   compares them with a log of scripts/tests/run.py

<copy> is an unpacked copy of the repository ('git archive HEAD | tar -x -C <copy>'), which 'old' edits: two of the old
suites print only the rows that fail, so the one function in each that records a row is made to print its name too. The
ported names are read from the log of a run and not from the source, so a row counts only where it was run.

The modes of the old suites that compare with an older keel by hand (-AgainstHead) are not run here; the plan lists their
rows with the reason each was not ported. Exit 0: every name is there. Exit 1: one is missing, or a side has no name.
"""
import os
import re
import subprocess
import sys

# Suite: the line that records a row, and the variable that holds its name.
RECORDS = {
    "concurrent-writes": ("    $script:CaseCount++\n    if ($Ok)", "$CaseName"),
    "dispatch-check": ("    $script:DcRows += ", "$DcName"),
    "items": ("    $script:ItRows += ", "$ItName"),
    "outward-guard": ("    $script:OgResults += ", "$OgName"),
    "quarantine": ("    $script:TqResults += ", "$TqName"),
}
# An old run, and the ported test class that answers it.
PAIRS = {"concurrent-writes": "PerMachine", "concurrent-writes-shared": "Shared", "dispatch-check": "DispatchCheck",
         "items": "Items", "outward-guard": "OutwardGuard", "quarantine": "Quarantine"}


def old(copy, folder):
    os.makedirs(folder, exist_ok=True)
    for name, (find, variable) in RECORDS.items():
        path = os.path.join(copy, "scripts", "test-%s.ps1" % name)
        with open(path, encoding="ascii", newline="") as file:
            text = file.read().replace("\r\n", "\n")
        if text.count(find) != 1:
            raise SystemExit("%s records its rows in another way than this script knows" % name)
        text = text.replace(find, '    [Console]::Out.WriteLine("ROWNAME " + %s)\n%s' % (variable, find))
        with open(path, "w", encoding="ascii", newline="") as file:
            file.write(text.replace("\n", "\r\n"))
    env = {name: value for name, value in os.environ.items() if name.upper() != "PSMODULEPATH"}
    for name, more in [(name, []) for name in RECORDS] + [("concurrent-writes", ["-Shared"])]:
        done = subprocess.run(["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File",
                               os.path.join(copy, "scripts", "test-%s.ps1" % name)] + more, env=env,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=False)
        rows = re.findall(r"(?m)^ROWNAME (\S+)\r?$", done.stdout.decode("utf-8", "replace"))
        label = name + ("-shared" if more else "")
        with open(os.path.join(folder, label + ".rows"), "w", encoding="utf-8", newline="\n") as file:
            file.write("\n".join(rows) + "\n")
        print("%-26s exit %d, %d rows, %d different" % (label, done.returncode, len(rows), len(set(rows))), flush=True)
    return 0


def compare(folder, log):
    with open(log, encoding="utf-8", errors="replace") as file:
        ran = re.findall(r"(?m)^test_(\S+) \(__main__\.(\w+)", file.read())
    bad = False
    for label, suite in PAIRS.items():
        with open(os.path.join(folder, label + ".rows"), encoding="utf-8") as file:
            before = set(file.read().split())
        now = {name for name, where in ran if where == suite}
        missing, added = sorted(before - now), sorted(now - before)
        bad = bad or bool(missing) or not before or not now
        print("%-26s old %d, ported %d; missing: %s; added: %s"
              % (label, len(before), len(now), ", ".join(missing) or "none", ", ".join(added) or "none"))
    print("a name is missing" if bad else "every name is there")
    return 1 if bad else 0


if __name__ == "__main__":
    if len(sys.argv) != 4 or sys.argv[1] not in ("old", "compare"):
        raise SystemExit(__doc__)
    sys.exit({"old": old, "compare": compare}[sys.argv[1]](*sys.argv[2:]))
