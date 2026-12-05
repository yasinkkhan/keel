# Delivery record - W99.2

**Phase:** W99.2 - needs, held prompts and the epic ledger
**Delivered:** 2026-12-04 · **Actor:** agent · **Repos:** keel

## What shipped

- `Get-NeedState`: a needed workstream's planning phase (kind `plan`, `<ws>.0` or a hand-over
  successor) and the phases of it created inside its window (from the earliest planning phase's
  creation to the delivered one's record gate, or open while one is unfinished) no longer count as
  revising it; a phase created before the window or after it still does; a workstream with no
  planning phase reads as before (D6).
- `record-verdict -Gate record -Verdict DONE` and `close`: one line for each phase the delivery
  frees, held before by a need of its own or of its workstream and by none after, unfinished, with no
  prompt and not kind `plan`, naming it and `revise-phase -Phase <id> -PromptPath
  plan/prompts/<id>-prompt.md`, guarded so it cannot change the verdict or the exit code (new
  `Get-NeedHeldIds`, `Get-FreedPromptLines`). `keel-run-phase` gate 8, `keel-close-workstream` Step 1
  and `keel-plan-workstream`'s held-phase sentence say the delivering session writes that prompt,
  from the phase prompt template, registered with `revise-phase -PromptPath` (D7).
- The verify binding exempts `plan/epics/<E>_*.md` for every epic above the phase's workstream, in
  the project-tree comparison at the `human`, `enact` and `record` gates and in `status`; another
  epic's document still warns; a stored patch's hash keeps its exemptions (new `Get-BindEpics`) (D8).
- `scripts/test-ordered-plan.ps1` group PLANNED (10 rows): 124 -> 134 cases.
  `scripts/test-shared-progress.ps1` rows `NEEDS-freed-*` (5 rows): 196 -> 201 cases.
- `CHANGELOG.md`: lines under the existing `## marketplace 0.99.0` entry. No version bump (D9).

## Evidence

- **keel:** commit `60803604b36e8dffabd2a14b516c60f80886e1e0` on `main`, pushed (`git ls-remote
  origin refs/heads/main` prints that sha); patch `progress/phases/W99.2/artifacts/changes-keel.patch`
  (taken before verify round 1; the changelog sentence reworded after it is the only difference,
  measured by `git patch-id --stable` in round 2); verify report
  `progress/phases/W99.2/artifacts/verify-report.md` (round 2; round 1 in `verify-report-round1.md`);
  enact record `enact-record.md`.

## Checks

| Check | Result | Decided by |
|---|---|---|
| W99.2-C1 | PASS | verify rounds 1 and 2: changed wrapper silent after W2.0, W2.1, W2.2 for a workstream need and a phase need; the wrapper at `b59fc7a` warns after each |
| W99.2-C2 | PASS | verify rounds 1 and 2: warning after W2.0 is delivered and W2.3 added, and for a workstream with no planning phase |
| W99.2-C3 | PASS | verify rounds 1 and 2: the line for W6.1 at W7.1's record gate; at `close -Ws W9` for the phases it frees; none for a phase with a prompt, one still waiting, or a planning phase; none at all on the old wrapper |
| W99.2-C4 | PASS | verify round 1: each passage read for who, when, which template, registered how |
| W99.2-C5 | PASS | verify rounds 1 and 2: `bindingCheck` count 1 (the other epic's document only) against 3 on the old wrapper |
| W99.2-C6 | PASS | verify round 2 over the repaired changelog; round 1 over the rest (round 1's one note repaired) |
| W99.2-C7 | PASS | verify round 2: 134 >= 124 and 201 >= 196, 0 failures, exit 0; commit gate `clean`; no manifest staged; no inventory drift |
| W99.2-C8 | PASS (post-enact) | answered here, below |

**W99.2-C8 (declared `post-enact`, INCONCLUSIVE at verify by declaration), answered:** `git ls-remote
origin refs/heads/main` printed `60803604b36e8dffabd2a14b516c60f80886e1e0 refs/heads/main`, the
pushed commit. `gh run view 47449126201 --json headSha,status,conclusion,createdAt,updatedAt,jobs`
printed `60803604b36e8dffabd2a14b516c60f80886e1e0 completed success 2026-12-04T23:44:27Z
2026-12-05T00:42:22Z suites: success`. PASS.

## SUPERSEDED lines this phase wrote

None.

## Items the verify reports sent here

- Round 1: the changelog's sentence on the NEEDS rows claimed a close in a shared project, which no
  row runs. Repaired: reworded to "at a record gate and at a close per machine, and at a record gate
  in a project that shares its progress"; round 2 re-verified it.
- Round 2: that sentence's "none for ..." clause does not say at which gate each excluded case is
  run (all four at the record gate, the planning phase also at a close). Nothing done: the clause
  claims no coverage it lacks, and the row names say which gate each runs.

## Also done in this phase

- Plan review round 1 returned 6 findings (iteration 1 of 3), all resolved in the plan before the
  gate: the planning window gained its opening bound; D7 read as the spec's R6a and C3 read it (a
  workstream's need frees its phases too); the planning skill's sentence carries the whole
  obligation; the C1 rows assert their own timing; implementation waited for the baseline runs.

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: unchanged

W99.3's prompt is written at `plan/prompts/W99.3-prompt.md` and registered.
