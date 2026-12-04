# Delivery record - W99.1

**Phase:** W99.1 - signal records and their issues, and two release notes corrected
**Delivered:** 2026-12-04 · **Actor:** agent · **Repos:** keel

## What shipped

- `resolve-signal -CloseIssue` exits 99 when the closing comment's POST or the `gh issue close` call
  fails, after recording the resolution and printing the line it printed before; the four paths
  that make no GitHub call still exit 0 (D3).
- `resolve-signal -As REFILED -Into <id>` copies the old signal's last judgement onto a new signal
  holding none, marked `carriedFrom`, copies nothing onto one holding its own, and says which, or
  that the old held none; `signals` marks a carried judgement (`carried from <id>`) and its legend
  explains the marker (D4).
- `CHANGELOG.md` `## marketplace 0.99.0`, with the two corrections to earlier entries' known limits
  (exit 89 after a code saved in the same run; a file created and deleted while a helper is out)
  (D5).
- `keel-workflow` 0.91.0, marketplace 0.99.0, inventories regenerated (D9). The release is cut at
  W99.4.
- `scripts/test-signal-judgement.ps1`: rows RF6-RF10, RF5 expecting 99 where its comment is
  refused, and the record fake's `closefail` flag. 343 -> 358 cases.

## Evidence

- **keel:** commit `40a600797c33fff153910e73032839b5bedeeb20` on `main`, pushed
  (`git ls-remote origin refs/heads/main` prints that sha); patch
  `progress/phases/W99.1/artifacts/changes-keel.patch`; verify report
  `progress/phases/W99.1/artifacts/verify-report.md` (round 2; round 1 in
  `verify-report-round1.md`); enact record `enact-record.md`.

## Checks

| Check | Result | Decided by |
|---|---|---|
| W99.1-C1 | PASS | verify round 2: RF6 passes on the shipped wrapper and fails only on its exit code against the wrapper at `b59fc7a` (the SUPERSEDED replacement) |
| W99.1-C2 | PASS | verify round 2: RF7, same replacement run |
| W99.1-C3 | PASS | verify round 2: every `-CloseIssue` row listed by name; RF5 per its SUPERSEDED replacement; four no-call paths by row, live run or code |
| W99.1-C4 | PASS | verify round 2: RF8 and the verifier's own scratch store, `1 deprioritised signal(s) DUE for review` (0 on the old wrapper) |
| W99.1-C5 | PASS | verify round 2: RF9 and the verifier's scratch store |
| W99.1-C6 | PASS | verify round 2: one 37-line hunk above the 0.98.0 heading; both sentences read against the code |
| W99.1-C7 | PASS | verify round 2 (round 1 FAIL: a comment said the flag was set after its line printed; repaired) |
| W99.1-C8 | PASS | verify round 2: 0.91.0 / 0.99.0; no drift; 358 >= 343 and 46 >= 46, 0 failures; commit gate clean; 30 paths in the allowed set |
| W99.1-C9 | PASS (post-enact) | answered here, below |

**W99.1-C9 (declared `post-enact`, INCONCLUSIVE at verify by declaration), answered:** `git ls-remote
origin refs/heads/main` printed `40a600797c33fff153910e73032839b5bedeeb20 refs/heads/main`, the
pushed commit. `gh run view 47416811129 --json headSha,status,conclusion,createdAt,updatedAt`
printed `40a600797c33fff153910e73032839b5bedeeb20 completed success 2026-12-04T20:15:57Z
2026-12-04T20:58:40Z`; its one job, `suites: success`. PASS.

## SUPERSEDED lines this phase wrote

Two, in the spec's section 5, both dated 2026-12-04: beneath W99.1-C1 (its control "no row reaches
either failure" missed REFILE row RF5; replacement: RF6 and RF7 run against the wrapper at
`b59fc7a`) and beneath W99.1-C3 (RF5's two exit-0 assertions read 99 under D3). Verify round 2 re-took
the measurement both cite and it held.

## Items the verify reports sent here

- Round 1, C7 FAIL (the `$rsCallFailed` comment said "after its line is printed" while the code set
  it before): repaired by moving both assignments below their `Say` lines; round 2 passed C7.
- Round 1, a changelog known limit naming "a later judgement on the old record", which `judge-signal`
  refuses on a terminal signal (exit 90): the sentence was removed.
- Round 1, no legend line for the `carried from` marker: added, and the changelog says so.
- Round 2, the no-destination path's outward-guard row (G3-reason) asserts its text and not its exit
  code, and no row reaches the gh-not-resolved path: nothing done. C3 accepts "shown by a row or read
  in the code"; round 2 ran the no-destination path live (exit 0) and read the other in the code, and
  adding rows to the outward-guard suite is outside this phase's file list.
- No miss outside C7's list was reported.

## Also done in this phase

- `keel.json` `keelVersion` 0.90.0 -> 0.91.0 by `ack-keel-version`: this clone is the project's load
  path, so W99.1's own bump raised the version-drift warning.
- `verify-report-round1.md` line 23: one full user folder path redacted to `%USERPROFILE%`, because
  the commit gate refuses user paths in tracked files (friction noted).

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: unchanged

W99.2's prompt is written at `plan/prompts/W99.2-prompt.md` and registered.
