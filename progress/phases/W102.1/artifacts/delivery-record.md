# Delivery record - W102.1 (the plugins gate, section 6 and the suites' cache)

**Delivered:** 2026-12-09 · **Actor:** agent · **Commit:** `362760c` on `main`, pushed

## What happened

Three repairs to the repository's own scripts, from S0205 (issue 44), S0206 (issue 45) and S0212
(issue 42), with no release and no file under `plugins/` changed (D1, D10):

- **The plugins gate**, `scripts/keel-plugins-gate.ps1`, refuses `sed` with a suffixed, bundled or
  long in-place flag, `perl` with a bundled `-i` (the argument-free switches only), and `git` with
  options before `apply`, `checkout` or `restore`. The original patterns are unchanged, and the git
  verb ends at a word boundary as before, so nothing the gate at `2cb800d` refused is released. The
  flagless `sudo patch` release stays (D4). Three over-blocks are named in the gate's comment and
  pinned by COST- rows. Group 10 of `scripts/test-plugins-gate.ps1`: 52 rows, 220 cases.
- **Section 6** of `scripts/check-suite-docs.ps1` reads parameter names from the PowerShell parser,
  refuses a tracked script that does not parse, sees an assignment whose value starts on a later
  line, reads only `.ps1` files, and runs alone with `-ParamShadowOnly`. Rows in
  `scripts/test-commit-gate.ps1`: 38 cases. Its sentence in `.claude/rules/powershell-scripts.md` was
  rewritten to state what the code does.
- **The eleven suites that move `USERPROFILE`** (the ten D6 named and `test-outward-guard`, D14) set
  `$env:PSModuleAnalysisCachePath` inside their scratch root before each of 17 moves.

Rounds: one plan review; nine verify rounds. Round 1 failed C6 (a comment on line breaks); round 2
C6 and C7 (three git reads refused, a CRLF continuation, a user path in a report); rounds 3 to 8 C6
only: perl letters, a git sentence, the `checkout-index` release the round-2 repair caused, the
section 6 sentence (a value on the next line, then records paths, then hidden files and `.ps1xml`).
Round 9 INCONCLUSIVE: C1 to C7 PASS, C8 post-enact. The cap was lifted seven times, each on the
operator's words ("proceed with recommendation"), recorded under `progress/phases/W102.1/cap-lifts/`.
Reports: `progress/phases/W102.1/artifacts/verify-report-round1.md` to `verify-report-round8.md`
and `verify-report.md`; every repair is in `act-log.md`.

Docs impact: none

Remaining phases: W102.2 can no longer run next. GitHub's run of the suites times out on `main`
since `362760c`, so W102.2-C9 (that run concluding `success`) cannot pass until that is repaired,
and the spec holds no phase that repairs it. Re-plan W102.3 is registered to add one ahead of
W102.2; no prompt is written for W102.2.

## The post-enact check, answered

- **W102.1-C8** - **FAIL.** `git ls-remote origin refs/heads/main` printed `362760c...`, the pushed
  commit, so the first half holds. GitHub's run of `suites.yml` for it did not conclude `success`:
  run 48199308846 was cancelled at the workflow's 150-minute limit twice, attempt 1 from 00:48:41 to
  03:18:36 UTC and attempt 2 (a rerun of the same commit) from 04:31:46 to 07:01:51 UTC on
  2026-12-09. The twelve runs before it on `main` took 39 to 63 minutes; the last, 47955005147 on
  `1a4c2bc`, took 63. The step prints nothing until the script ends, so neither log names the suite.
  On this machine the same `check-suite-docs.ps1 -Strict` at `362760c` exited 0, clean, in 3784
  seconds, every suite at 0 failures. The suspected cause, not proven: the
  `$env:PSModuleAnalysisCachePath` lines this phase added (17 lines in 11 suites). Measured here,
  three child `powershell.exe` runs each way that look up a command: 0.91, 0.69, 0.70 seconds with
  the default cache, and 3.96, 2.00, 2.00 seconds with the variable pointing into an empty scratch
  folder, where no cache file was written afterwards, so each child analyses every installed module
  again (92 here; GitHub's image has many more). Against that, `scripts/test-items.ps1` took 138.9
  seconds at `2cb800d` and 139.2 at `362760c` here. The probe, both CI logs and the timing folder are
  in this phase's scratch folder under `%USERPROFILE%\.keel\projects\keel\phases\W102.1\scratch\`.
  The operator chose, on 2026-12-09, to record this as failed and repair it in a phase of its own
  rather than here: this phase's ten rounds are spent.

## Items the verify reports noted, answered

- **The git limb refuses some reads the `2cb800d` gate allowed** (round 9): a search naming `git`,
  an option-like token and a guarded verb, such as `grep -n -e git -e checkout plugins/a`. No write
  is released and a charter read clears it. Put to the operator at the human gate, who approved
  recording it rather than another round; filed as signal S0216 (kind refusal), local until a
  signals push, for triage.
- **Concurrent `-AgainstValidator` runs interfered** (round 9): three started together mangled one
  accented name; each passed alone. Not a phase defect; no action.
- **`if ('sed' -in $list) ...` refused** (round 6): named as the gate's third cost in round 7's
  repair, with `COST-word-sed-then-in`.
- **`git -C -x checkout plugins/a` passes** (round 5, minor): an argument starting with a hyphen is
  not taken; the git comment says so, and the `2cb800d` gate let it pass too.
- **`--super-prefix` is rejected by this machine's git 2.48.1** (round 4): the comment says older git
  accepts it and newer git rejects it; it stays in the list, which costs nothing.
- **`perl -Vpi` and an indented flag after a backtick continuation pass** (round 4): both are named
  in the gate's known gaps.
