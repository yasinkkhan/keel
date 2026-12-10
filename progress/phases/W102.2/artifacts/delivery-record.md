# Delivery record - W102.2

**W102.2** - the state tool under PowerShell 7, the resolve message and clearing repos; the release.
Delivered 2026-12-09.

## Evidence, per declared repo

- **keel**: commit `5af246f` on `main` ("W102.2: the state tool refuses PowerShell 7; resolve and
  -Repos none fixed"), pushed; GitHub's run 48422626316 of `suites.yml` `success`; released as
  `v0.100.0`, with `main`, `release` and the tag at `5af246fb7af4d37e9c0fadeb823bf159865ccb65`. The
  change as verified is `progress/phases/W102.2/artifacts/changes-keel.patch`.

## What was delivered

- `keel-state.ps1` exits 90 under PowerShell 7 (`$PSVersionTable.PSEdition -eq 'Core'`, D20) as the
  first statement after its `param` block, before anything is read or written, whatever the verb,
  with a message naming `powershell.exe` and the command to run; the exit table's 90 line names a
  run under PowerShell 7.
- `resolve-signal` without `-CloseIssue` says this command did not close the issue and did not read
  its state on GitHub; no GitHub call added (D7).
- `revise-phase -Repos none` stores an empty repos list, unless the project declares a repo named
  `none`, which it then names; the help offers `-Repos <names|none>` (D8).
- Rows: `test-shared-progress.ps1` groups HOST (3 rows) and REPOS (2), `test-ordered-plan.ps1`
  group REPOS (3), `test-signal-judgement.ps1` LINK8 (3). Counts 249, 148 and 364, each 0 failures,
  against 244, 145 and 361 at grounding.
- keel-workflow 0.92.0, marketplace 0.100.0, the `## marketplace 0.100.0` entry in `CHANGELOG.md`
  naming the refusal as a tightening with its failure and migration (D12), both inventories rebuilt.

## How it went

One plan review round (6 findings, one escalated: the plan's `-ne 'Desktop'` widened D2; the operator
chose "A, refuse PowerShell 7 only", recorded as D20 with W102.2-C6 amended). The first full run of
the shared suite exposed a harness bug in the new REPOS rows (an `if` yielding an empty array assigns
nothing, so `.Count` threw); both REPOS blocks were fixed before the final runs and the verify round,
noted as rework. One verify round: W102.2-C1 to C8 PASS, C9 INCONCLUSIVE by its post-enact
declaration. Approved at the human gate ("A, approve"); the release cut on the operator's word ("A,
cut it"). Iterations used: 1 of 3.

## W102.2-C9 (post-enact), answered

**PASS.**
- `git ls-remote origin refs/heads/main` printed `5af246fb7af4d37e9c0fadeb823bf159865ccb65`, the
  pushed commit.
- GitHub's run 48422626316 for it concluded `success` (created 22:40:00Z, updated 23:52:29Z, 72
  minutes).
- Whether the runner has `pwsh`: the run's log prints one summary line per suite and no per-row line,
  so the `HOST-pwsh-refused` line itself is not in it. Its shared progress line reads `249 case(s), 0
  failure(s)`; the row counts no case when `pwsh` is not found (248 there), so the runner found
  `pwsh` and the row passed.
- Before the cut, `scripts/keel-release.ps1` with no `-Apply` exited 0 and named `v0.100.0`.
- After the cut, `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.100.0` printed
  one sha, `5af246fb7af4d37e9c0fadeb823bf159865ccb65`, for all three.

The details are in `progress/phases/W102.2/artifacts/enact-record.md`.

## The verifier's note, answered

The verify report's `Anything else I noticed`: run against the wrapper at `2cb800d`, the shared suite
also failed `ORIENT-next-per-machine-CONTROL` and `NEEDS-tree-CONTROL`. Nothing was done: both
compare `status` and `tree` from the wrapper under test with HEAD's wrapper, and the two sides read
different plugin versions after the bump, so one side printed the "planned under keel 0.91.0,
running keel 0.92.0" warning the other did not (the failing row's diff quotes that line). Both pass on the shipped tree (the
final run and GitHub's run, 249 cases, 0 failures). A measurement artefact of `-AgainstWrapper` after
a version bump, not a defect in the change.

Docs impact: none

Remaining phases: no phases remain
