# W98.2 - grounding

**Phase:** W98.2 - the absence rows controlled, and the hooks setting left alone
**Date:** 2026-12-03 · **HEAD:** `736ec825` (W98.1 delivered at `7c8151e`, its record at `736ec82`)

## The files have not moved since planning

- `git diff --quiet 12c2368 HEAD -- scripts/test-outward-guard.ps1 scripts/test-signal-judgement.ps1
  scripts/test-ordered-plan.ps1 scripts/keel-session-start.ps1 plugins`: exit 0. Control, the same
  over all of `scripts`: exit 1 (W98.1 changed the gate, its suite and the validator), so the diff
  reads the tree. Every line number the prompt quotes is therefore still the planning one, and each
  was re-read below rather than inherited.
- `git config core.hooksPath` in this repo: `.githooks` (exit 0).

## S0188 - the outward-guard suite

- `grep -n UNCONTROLLED scripts/test-outward-guard.ps1`: 448, 451, 492, 493, 678, 679, 748 (comments
  448, 492, 678; rows 451 G1, 493 G2, 679 G7, 748 G9). `grep -o UNCONTROLLED ... | wc -l`: 7 (the
  marks are written in capitals; the spec's check uses the same case-sensitive command).
- Line 140: `$OgGhMissing    = 'GitHub CLI not found'`. The four absence rows (452, 494, 680, 749)
  each assert `(-not ($OgG<n>Case.Text -like "*$OgGhMissing*"))`.
- Header lines 65-72: the paragraph `THE REASON CONTROL CANNOT USE 'GitHub CLI not found'`, ending
  "'GitHub CLI not found' is unreachable from any child-process test". Lines 104-108: `THE ASSERTIONS
  ON 'GitHub CLI not found' ARE KEPT AND ARE LABELLED`, "with no live control behind them they are
  assertions this suite CANNOT prove able to fire". Both become false once the control exists, so
  both are in this phase's change (the prompt names only the first; C5's closed-world covers every
  changed line).
- `Invoke-Wrapper` (170-227) sets `PATH`, `ProgramFiles`, `ProgramFiles(x86)` and `LOCALAPPDATA`
  in the suite's own process and starts `& $OgPwsh ... -File <wrapper>`; the blind folder `$OgBlind`
  holds a copy of the fake gh (383).
- Wrapper `keel-state.ps1`: `Resolve-Gh` at 4648 reads `Get-Command gh`, then `$env:ProgramFiles`,
  `${env:ProgramFiles(x86)}` and `$env:LOCALAPPDATA` fallbacks. Guarded paths, destination then gh
  then guard: signals-push 8462 / 8464 / 8598; adopt-signal 8798 / 8800 / 8808; attach form 8951 /
  8953 / 8976; signals-relink 9024 / 9039 / 9063. Comment at 4703: "AFTER Resolve-Gh and
  Get-SignalsDestination have both succeeded". `grep -n 'GitHub CLI not found'`: 8466, 8802, 8955,
  9041 (each a `Fail 90` beginning `GitHub CLI not found.`) and 9780 (a comment).

## S0189 - the hooks setting

- `scripts/keel-session-start.ps1` lines 22-27: when `<root>\.git` exists it reads `git -C <root>
  config core.hooksPath` and, if that is not `.githooks`, sets it and prints `keel: re-pointed
  core.hooksPath at .githooks`; `<root>` is the script's parent folder (line 16).
- `grep -l keel-session-start scripts/*.ps1 .githooks/* .github/workflows/*`: the script,
  `test-ordered-plan.ps1`, `test-signal-judgement.ps1`; no other suite runs it.
- `test-signal-judgement.ps1`: `$SjRepoRoot` 108, `$SjHook` 111, `Invoke-Hook` 305-328 (calls at 803
  and 1088), its comment 302-304 calling the hook's git call "a read while the value is already
  .githooks". `test-ordered-plan.ps1`: `$utRoot` / `$utHook` 113-115, `Invoke-Hook` 1266-1278 (calls
  at 1285), the filter of the re-pointed line at 1277. `grep -o -i hookspath` counts: 1 in each
  suite (the comment, the filter). Neither saves or restores the value.

## The three suites' case counts at `12c2368` (for W98.2-C4)

From GitHub's run of `suites.yml` for `12c2368` (run 47173381129, `headSha`
`12c2368e31990e42993a6cebaa4f7a0af86f659f`, conclusion `success`), `gh run view 47173381129 --log`,
every `case(s)` line (12 lines, one per suite), the three this phase touches:

- `outward guard suite: 45 case(s), 0 failure(s)`
- `signal judgement suite: 343 case(s), 0 failure(s)`
- `ordered plan suite: 124 case(s), 0 failure(s)`

A second instrument, local runs of the unpatched tree at `736ec82` (the three files byte-identical to
`12c2368`, above), started at grounding: `test-outward-guard: 45 case(s), 0 failure(s).`, exit 0.
The ordered-plan and signal runs were still running when this was written; their lines are added to
the investigation record when they finish.

Measured: the diffs, greps, line reads and the GitHub run log above, each with its output.
Not read: the bodies of the three suites outside the regions named (fixtures this phase does not
change); the signal suite's run time (it runs in the background); where gh is installed on GitHub's
runner (it does not matter: `Resolve-Gh`, line 4648, looks only on `PATH` and under the three
variables the new runner blinds).
