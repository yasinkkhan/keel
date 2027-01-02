# Delivery record - W110.3

**Phase:** W110.3, the smaller suites and the three systems, of workstream W110 (the state tool rewritten:
cross-platform, in modules, short output). Actor agent. Delivered 2027-01-01.

**Evidence, repo keel:** commit `6f1585b`, "The smaller suites of the state tool in Python, run on three systems", 17
files, with the records commit `ce08c35` above it, both on `origin`. The change is byte for byte
`progress/phases/W110.3/artifacts/changes-keel.patch`, the patch the verify round read.

**What it produced:**

- `scripts/tests/`: concurrent-writes, dispatch-check, items, outward-guard and quarantine in Python with the old row names,
  one suite for the launcher, `harness.py` that they share, `run.py` and `faults.py`. 237 tests on Windows.
- `.github/workflows/suites.yml`: the job `python-suites`, on three systems with Python 3.9 and the newest.
- The package's folder comparisons repaired for Linux and macOS, in `binding.py`, `binding_write.py` and one line of
  `write_project.py`. On Windows `scripts/compare-state-tools.py` still reports 0 differences.
- The changelog, under marketplace 0.109.0 with no new version, and `CONTRIBUTING.md` on running and writing these suites.

**The checks that waited for the push,** read from GitHub's run 53234379053 for `ce08c35`:

- **W110.3-C3: passes.** All six jobs of `python-suites` succeeded. Tests run, and skipped:

  | System | Python | Run | Skipped |
  |---|---|---|---|
  | Windows | 3.9.13 | 237 | 0 |
  | Windows | 3.15.3 | 237 | 0 |
  | Linux (Ubuntu 24.04) | 3.9.25 | 235 | 2 |
  | Linux (newest Ubuntu) | 3.15.3 | 235 | 2 |
  | macOS | 3.9.13 | 235 | 2 |
  | macOS | 3.15.3 | 235 | 2 |

  The two skipped are `R3-quarantined-docsroot-refused` and `R3-control-docsroot-not-refused`, which test
  `keel-index.ps1`, a PowerShell script.
- **W110.3-C5: passes,** on Linux and macOS, with both Pythons and in both layouts. `STATE-every-write-landed`: on Linux
  40 of 40 writes found in 20 rounds, and in one of the four cases 42 of 42 in 21; on macOS 44 of 44 in 22 rounds, and in
  one case 50 of 50 in 25, since rounds that did not overlap are made up for until 20 have. None was lost.
  `HELD-exit-89` and `HELD-state-unchanged` pass, and `LOCK-OFF-exit-0`, the same lock held against a copy without one,
  exits 0 with its write there.

The job `suites` of that run, the old PowerShell suites, was still going when this was written; it takes about an hour and a
half and tests the old tool, which did not change.

**The operator's answers:** the temporary branch on GitHub, and at the human gate the change and the pushes to `main`. Both
are quoted in `enact-record.md`.

**How it went:** the plan review returned 3 findings in one round. Verify ran one round and failed nothing. The trial on
GitHub found no fault in the package and five in the suites and the workflow, listed in `plan.md`. The friction entry on it
says five trial commits; there were four.

**Items the verify report noted as deciding nothing,** each answered:

1. `faults.py --self-test` also counts a suite that fails on the unchanged tool. Left for W110.4, which extends that script;
   its prompt asks for the repair.
2. Four rows assert a little less than the old ones. Left: the report judges none of them material.
3. The changelog's two sentences on GitHub, Linux and macOS waited for the push. The run above bears out the first. For the
   second, dispatch-check passes there, which reads work trees through the repaired code. No row reads a folder stored
   by one system on another; see below.
4. The changed planted fault in `scripts/compare-state-tools.py` was not run by the verifier. The working session ran the
   whole `--self-test` after that edit: the fault was found, and it ended with exit 0.

**Known and left:**

- A folder of a work tree stored by Windows and read on Linux or macOS, with backslashes, is handled and has no row. A
  repo's path written with a backslash into `keel.json` on Windows is not found on the other systems. Shared-progress, in
  W110.4, is the suite for both.
- `faults.py` was run on Windows alone.
- This machine's state home holds 1,351,178 files, which makes one hash of it take about 8 minutes. Most are probably
  scratch copies of earlier phases; that is unmeasured. Told to the operator, nothing deleted.

Docs impact: none

Remaining phases: unchanged in scope, order and existence. One check needs a correction when W110.4 is planned: W110.4-C3
asks that every row skipped on Linux and macOS be one that runs an older PowerShell keel, and the two rows above are not;
nor will rows be that run `scripts/keel-session-start.ps1` or `keel-index.ps1`. The prompt of W110.4 says so.

W110.4 is next. Its prompt is `plan/prompts/W110.4-prompt.md`.
