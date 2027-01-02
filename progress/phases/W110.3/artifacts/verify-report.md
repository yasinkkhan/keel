# Verify report - W110.3

Everything below was run fresh by the verifier on Windows 11, in the project folder at HEAD 961e336 with the change
uncommitted. `<scratch>` is the verifier's scratch folder. Python is 3.14.0 unless a line says 3.13.

Positive control: one control for each check that could be run, each with its actual output.

- C1, a row deleted: in a scratch copy of `scripts/tests`, `g-case-open-twice-90` was taken out of `test_dispatch_check.py`
  (its name and its record line) and the suite run: `50 test(s) run`, exit 0. `compare_rows.py compare` on that log printed
  `dispatch-check old 51, ported 50; missing: g-case-open-twice-90; added: none`, `a name is missing`, exit 1.
- C2, the unchanged tool given as the fault: `faults.py --self-test` printed `NOT SEEN` for all six suites, each with `exit 0,
  0 row(s) failed: none`, then `self-test: 6 of 6 unchanged plugins reported as a fault nobody saw`, exit 0.
- C4, a planted file: `hash_home.py` on a scratch folder printed `5e8c02fe... 1 file(s)`; with a second file planted
  `fb65bed4... 2 file(s)`; with it removed `5e8c02fe... 1 file(s)` again; with one byte of the first file changed
  `00d94ca0... 1 file(s)`.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.3-C1 | PASS | run-by: agent | `compare_rows.py old` on a fresh `git archive HEAD` copy: all six runs exit 0, with 27, 51, 67, 46, 7 and (`-Shared`) 31 rows. `compare_rows.py compare` against the verifier's own `run.py` log: `concurrent-writes old 27, ported 28; missing: none; added: LOCK-OFF-exit-0`, `concurrent-writes-shared old 31, ported 32; missing: none; added: LOCK-OFF-exit-0`, `dispatch-check old 51, ported 51; missing: none`, `items old 67, ported 67; missing: none`, `outward-guard old 46, ported 46; missing: none`, `quarantine old 7, ported 7; missing: none`, `every name is there`, exit 0. The names only `-AgainstHead` prints, read from the old source, are the six the plan lists with their reason, and `MIXED`, which is a report and not a row |
| W110.3-C2 | PASS | run-by: agent | `run.py`, exit 0 on Python 3.14.0 and again on 3.13, each time: concurrent_writes 60, dispatch_check 51, items 67, outward_guard 46, quarantine 7, launcher 6 tests run, 0 skipped, all `ok`. `faults.py`: `6 of 6 faults seen`, exit 0. The row the plan names failed in each: `HELD-exit-89` (9 rows failed), `a-case-new-file-named` (25), `f-case-quarantine-two-line-detail-97` (2), `HARNESS-CONTROL-signals-push-guarded` (17), `R1-quarantined-handoff-outside-repo` (3), `LAUNCH-refusal-code-passed-on` (1) |
| W110.3-C3 | INCONCLUSIVE | run-by: - | Declared `post-enact`: GitHub runs the workflow on what has been pushed, and this change is not committed. Runnable once the commit is on `main`, by reading that commit's run |
| W110.3-C4 | PASS | run-by: agent | In one background command, `hash_home.py`, `run.py` (exit 0), `hash_home.py`. Before: `a5212d7305fc984628e4b7ce8b5fd75b34caa1de4092dc9ddc103858bcf559ec 1351178 file(s), 0 unreadable`. After: the same hash, `1351178 file(s), 0 unreadable`. A second instrument, a listing of sizes and write times taken before and after: no file added, none gone, no size changed, and 0 files with a write time at or after the start of the run |
| W110.3-C5 | INCONCLUSIVE | run-by: - | Declared `post-enact`: only GitHub's machines run Linux and macOS. Runnable once pushed, by reading the rows `STATE-*`, `HELD-*` and `LOCK-OFF-exit-0` in the Linux and macOS logs. On Windows, which this check does not ask about, they pass: `20 rounds, 20 overlapped: 40 of 40 writes found, 0 refused, 0 lost with exit 0` |

## Overall
INCONCLUSIVE - C1, C2 and C4 pass; C3 and C5 can be read only after the push.

## Anything else I noticed

None of these decides the verdict.

1. **`faults.py --self-test` also counts a suite that does not pass on the unchanged tool.** `check` returns "not seen" both
   when the suite passes on its fault and when it fails before the fault is tried, and the self-test counts either. Shown:
   with `KEEL_TEST_WRAPPERS` at a scratch copy of the plugin whose quarantine test always says no, `faults.py --self-test
   quarantine` printed `NOT SEEN  it does not pass on the unchanged plugin, so a failure below would prove nothing`, then
   `self-test: 1 of 1 unchanged plugins reported as a fault nobody saw`, exit 0. So its last line and its exit code alone
   prove less than they say. In this round's run the six lines above it each said `exit 0, 0 row(s) failed`, so C2's
   control stands.
2. **Ported rows that assert a little less than the old row of the same name.** Found by reading the old and the ported
   source of the five suites side by side; no row was found that asserts materially less.
   - `HELD-names-the-rerun` and `PAUSED-CHANGED-names-the-rerun` look for `re-run` in both output streams together; the old
     rows looked in standard error alone.
   - `b-case-receiver-status-block` asks for ` items -Id <id>`; the old row asked for `Read: keel-state.ps1 items -Id <id>`,
     which the new tool still prints.
   - `HELD-waited-the-bound` allows 9.9 seconds where the old row asked for the whole 10. Its comment gives the reason.

   Some assert more: `G3-case-local-resolution-still-recorded` also reads the stored signal, and
   `R1-quarantined-handoff-outside-repo` also asks that the file is there.
3. **The changelog, `CONTRIBUTING.md` and the workflow against what was built.** They agree, as far as Windows can show:
   the five suites and the launcher's, side by side, the faults, three systems by two Python versions in the job.
   "On Windows nothing changes, and the stored bytes are the same" was checked by running
   `scripts/compare-state-tools.py`: `897 case(s)`, `116 writing case(s) of 1408 command(s)`, `0 difference(s)`, exit 0.
   Two sentences rest on C3 and C5 until the push: "GitHub runs them on the three systems" and "The verify gate and
   `dispatch-open` compare folders rightly on Linux and macOS".
4. **Not verified: the changed planted fault in `scripts/compare-state-tools.py`.** Its `--self-test`, limited to the one
   case, was started and stopped by the verifier after several minutes with nothing printed yet. That the new line of
   `binding_write.py` is still found as a fault therefore rests on the working session's word.
