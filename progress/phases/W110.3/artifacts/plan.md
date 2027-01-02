# W110.3 plan

The five smaller suites become Python programs that test the new state tool, and GitHub runs them on Windows, Linux and
macOS, on Python 3.9 and on the newest Python, beside today's job.

## Changes

| File | What |
|---|---|
| `scripts/tests/harness.py` (new) | The scratch folder and its fence, the clean environment, the fakes, the writer pairs, the rows |
| `scripts/tests/test_concurrent_writes.py`, `test_dispatch_check.py`, `test_items.py`, `test_outward_guard.py`, `test_quarantine.py` (new) | The five ports |
| `scripts/tests/test_launcher.py` (new) | `keel` and `keel.cmd` on each system; see "One suite more" |
| `scripts/tests/run.py` (new) | Runs the suites side by side, prints each test's name and the totals, fails on a suite that ran none |
| `scripts/tests/faults.py` (new) | Runs each suite on a copy of the plugin holding its fault, and fails where a suite passes |
| `.github/workflows/suites.yml` | A second job, `python-suites`: three systems by two Python versions, `fail-fast: false`, 30 minutes at most |
| `keel_state/binding.py`, `keel_state/binding_write.py`, one line of `keel_state/write_project.py` | The folder tests and the stored relative folder made to work with either separator; any further fault a row shows on Linux or macOS |
| `CHANGELOG.md` | Two points under marketplace 0.109.0. No new version: keel-workflow was 0.95.0 at the last release, v0.107.0, and is 0.97.0 now, so it already carries the next release's bump, and `CONTRIBUTING.md` allows no second one. The inventories are rebuilt and do not change. *(Corrected while implementing: this row first named 0.97.1 and 0.109.1.)* |
| `CONTRIBUTING.md` | How to run the Python suites, write one, and try one on a temporary branch |
| `.gitignore` | `__pycache__/`: running a script here leaves one under `scripts/` today |
| `progress/phases/W110.3/artifacts/compare_rows.py`, `hash_home.py` | The scripts of W110.3-C1 and W110.3-C4 |
| `scripts/compare-state-tools.py` | One planted fault of its `--self-test` is found by a line of `binding_write.py` that the separator repair changed; it names the new line |

Not changed: `keel-state.ps1`, `keel-index.ps1`, the eight old suites, every skill, `forward.ps1`. No tag is cut.

## How a ported suite works

- **Rows.** Each suite declares its row names in a list. Its scenario runs once, in `setUpClass`, and records a result for
  each name. Each name is one `unittest` test, so the log prints it and the count is a count of rows. A name recorded and
  not declared, or declared and not recorded, fails. A row that cannot apply on a system is skipped with its reason.
- **Isolation.** The scratch folder must resolve inside the system's temp folder or nothing starts. Each child gets an
  environment without the caller's `GIT_*`, `KEEL_*`, `PYTHON*` and GitHub token variables, `USERPROFILE` and `HOME` both at the
  scratch home, `KEEL_OUTWARD=block` unless the row tests the block, and the fake gh first on the path. After the run the
  suite fails if the fake gh was called.
- **The tool** is started as the launcher starts it, `main.py` with `-I -S`, by the interpreter that runs the suite, with its
  compiled files in the scratch folder. `KEEL_TEST_WRAPPERS` names another copy of the `wrappers` folder, in place of the old
  suites' `-AgainstWrapper`.
- **Fakes** are Python programs. Windows finds each by a one-line `.cmd` beside it, other systems by a two-line shell script.
  The fake gh logs its words and exits 7. The fake git says it was reached, waits to be let go, and exits 1.
- **Two writers together.** As measured in the investigation: 20 rounds, released by the same parent. A round counts as
  overlapped by its times, and more rounds are run, up to 20, only where some did not overlap.
- **The held lock** is the real one: the named mutex on Windows, `flock` on the lock's file elsewhere, its name worked out in
  the suite and not taken from the package, so that a changed name fails the row.

## Rows

Ported under their own names: all 27 of concurrent-writes and the 4 that its `-Shared` mode adds (that mode is a second test
class with the same names), all 51 of dispatch-check, all 67 of items, all 46 of outward-guard, all 7 of quarantine.

| Row | What differs |
|---|---|
| outward-guard `G0-ast-outward-count-equals-declared` | Counts with Python's parser over the package, and expects 6: one posting function serves three of the old eight |
| outward-guard `G0-CONTROL-filter-discriminates` | The same filter on a text with one gh call and one local git call |
| outward-guard `G1-CONTROL-gh-missing-text-matched-in-process` | The empty path is set inside the program that runs the tool, so Python is still found. The block is on |
| concurrent-writes `ITEM-UNLOCKED-loses-a-write` | The copy loses both guards, the lock and the check of the file's text before the write (`_assert_as_read`), and waits in that check's place, after its reading, the second writer a second longer. The suite requires a loss |
| dispatch-check `p-case-...` and `q-case-...` (a rename that changes letter case only) | On Windows and macOS as before. On Linux the two spellings are two files and the package reads them as one, a stated limit. Expected there, before any run: `p` is named once, as `p-case.md (removed)` or `P-Case.md (new)`, never both and never `(changed)`; `q` is named at most once, and then only as `q-case.md (removed)`. Which one depends on the sort |
| quarantine `R3-quarantined-docsroot-refused`, `R3-control-docsroot-not-refused` | They test `keel-index.ps1`, a PowerShell script: run on Windows, skipped elsewhere with that reason |

**Added:** `LOCK-OFF-exit-0` in concurrent-writes, which W110.3-C5 asks for: with the lock held, a copy whose lock is switched
off writes and exits 0.

**Not ported, with the reason:** `HEAD-STATE-loses-a-write`, `HEAD-REPO-or-SIGNAL-loses-a-write`, `HEAD-STATE-sequential-control`,
`HEAD-REPO-sequential-control`, `HEAD-SIGNAL-sequential-control`, `LIMIT-unlocked-writer-overwrites-after` and the
unscored report `MIXED`. They belong to `-AgainstHead`, a mode run by hand that compares the PowerShell tool with the last
committed one, to show that the suite can see a loss. Here `ITEM-UNLOCKED-loses-a-write` and the fault below show it. The
`-RealProjects` listing of quarantine has no rows and reads real projects, which a ported suite must not.

## One suite more

`test_launcher.py` is not among the five. W110.1 left its launcher requirement to W110.3-C3, and no ported row starts the
launcher, so without it the launcher would reach W110.5 untried on Linux and macOS. Its rows: a folder with a space; the
same text as `main.py`; a refusal's exit code passed on; no Python on the path gives 90 and the message; nothing new in the
plugin's folder.

## The fault for each suite (W110.3-C2)

| Suite | Fault in the copy | The row that must fail |
|---|---|---|
| concurrent-writes | `locks.enter` returns at once | `HELD-exit-89` |
| dispatch-check | the label of a moved file is always `changed` | `a-case-new-file-named` |
| items | `send` skips its quarantine check | `f-case-quarantine-two-line-detail-97` |
| outward-guard | the automatic block of a home under the temp folder is gone | `HARNESS-CONTROL-signals-push-guarded` |
| quarantine | no project counts as quarantined | `R1-quarantined-handoff-outside-repo` |
| launcher | the shell launcher and `keel.cmd` end with 0 whatever the tool said | `LAUNCH-refusal-code-passed-on` |

`faults.py` requires the named row to fail, not only the suite, and runs the unchanged copy first, which must pass.
The outward-guard fault cannot reach GitHub: the fake gh is first on the path, and the run fails if it is called.

## How each check is run

- **C1** `compare_rows.py`: the names the old suites print, taken from runs of a scratch copy, against the names the ported
  ones print in their own log. Broken: a scratch copy of one ported suite with a row deleted is reported.
- **C2** `run.py` on this machine, then `faults.py`. Broken: the unchanged tool given to `faults.py` as a fault is reported,
  since the suite then passes.
- **C4** A hash of every file under `%USERPROFILE%\.keel` before and after a full `run.py`, with no other keel command running.
  Broken: a file planted under a scratch home changes the same hash.
- **Stored bytes (D7)** After the package is repaired, `scripts/compare-state-tools.py` reports 0 differences, and its
  `--self-test` finds each planted fault. Not a check of the spec; the implement step holds itself to it.
- **C3 and C5** After the push: the run on `main`, its count of tests per system and version, and the rows of C5 by name.

**What fails a check.** The check's own words, and nothing else. Anything else the verifier finds is listed and settled in
the delivery record. A fault in the package fails only if a ported row shows it.

## Order of work

1. The harness and the suites, on Windows, until green; the faults.
2. The package's separator repairs, the workflow, the texts and versions, the commit check.
3. GitHub, from a temporary branch whose workflow holds only the new job, as `CONTRIBUTING.md` asks for a new suite. The
   operator is asked first. What Linux and macOS show is repaired there; the branch is then deleted.
4. The patch, the fresh verifier, the human gate, the push to `main`, the run read, the record.

## What the trial on GitHub changed

Five repairs, all in the suites or the workflow and none in the package:

- GitHub has no Python 3.9 for the newest Ubuntu, so the 3.9 job of Linux runs on `ubuntu-24.04`. The newest Python runs on
  `ubuntu-latest`.
- `ITEM-UNLOCKED-loses-a-write`: with one half-second wait for both writers the loss was not certain and a reading could
  meet a half-written file. The second writer now waits 1.5 seconds, so it always writes over the first.
- `PAUSED-KILLED-was-waiting` and its control ask whether the second writer was still running just before the kill or the
  release. They compared two times before, and with Python 3.9 on Windows a clock moves in steps of a sixtieth of a second.
- Two writers are released at one moment of one clock, not by two lines sent one after the other: on a slow machine only 19
  of 40 rounds of the quickest verb overlapped.
- That clock is Windows' own precise time of day there, since Python 3.9 has none that is both fine and shared.

After them three runs of one commit passed, six systems each.

## The fresh review

Round 1: three findings, each repaired above: the Linux form of the two letter-case rows is stated before a run; the
comparison with the old tool follows the package repair; the copy without a lock names both guards it loses.

## Questions

None on scope. One act needs the operator's word before the human gate: the temporary branch of step 3.

## The charter's eleven questions

1. **A new thing where deepening would do?** Five suites more beside the old ones, until W110.5 removes those. The spec's
   decision.
2. **A fact with two homes?** The same rows in two languages until W110.5. `compare_rows.py` reports a difference now.
3. **A cache in a file?** No. Compiled files go to the scratch folder.
4. **A rule held only by prose?** `CONTRIBUTING.md` gains how to run and write a suite; the job enforces that they pass.
5. **Enforcement raised without a cited failure?** No new refusal.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** No.
8. **An unmeasured claim about live state?** The changelog says which systems were run, and only after the run.
9. **A contract tightened for a project in flight?** No. Stored bytes on Windows stay the same: the comparison of
   `scripts/compare-state-tools.py`, run after the repair, shows it.
10. **One project's signal treated as every project's?** No.
11. **Solved elsewhere?** `unittest` and GitHub's matrix are the usual way, and are used.
