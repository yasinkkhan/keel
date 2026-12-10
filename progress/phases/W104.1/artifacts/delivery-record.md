# W104.1 - delivery record

**Phase:** W104.1, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-10.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `27df60d`
("W104.1: the state tool reports as data"), pushed to `main` on `origin`: `git ls-remote origin
refs/heads/main` printed `27df60deb5f494726523d72774acc68c42d7ea62	refs/heads/main` after the push
(it printed `49ee1c3...` before it). No tag.

**What it produced:** `keel-state.ps1 status -Report [-Remote]`, the status reading as one JSON
document (each actionable line with one of 37 kinds and the plan ids it names; every unfinished
phase with `next: true` or its reasons from a closed list; next, others and unowned; the change path
and every phase's folder; the stored state), `list -Json`, and the verb list naming both and
`status -Json`. Every `Say -Act` call passes a kind. Groups REPORT and LIST in
`scripts/test-ordered-plan.ps1` and four REPORT rows in `scripts/test-shared-progress.ps1`.
`keel-workflow` 0.93.0 and marketplace 0.101.0, CHANGELOG entry `## marketplace 0.101.0 -
2026-12-10`, `README.md` and `ARCHITECTURE.html` rebuilt. The keel version move this caused was
acknowledged (`progress/acks/20261210T163658Z-p-3f0f-4b69.json`, `keel.json` 0.93.0).

**How it went:** plan review round 1 returned 13 findings, 2 in measured facts, each resolved in
`plan.md` ("Plan review, round 1"). Both suites passed on their first run (ordered-plan 194 cases,
shared-progress 253, 0 failures), and `check-suite-docs.ps1 -Strict` was clean over the thirteen
suites. Verify round 1 returned INCONCLUSIVE with no FAIL (`verify-report-round1.md`) and noted two
items outside the rows: the three new refusals and the CHANGELOG said nothing was read, while the
state is read before them, and a comment the new functions had separated from `Write-ItemLines`.
Both were repaired (the refusals now end "Nothing was written and the remote was not read"; the
CHANGELOG bullet reads "writing nothing and reading no remote"; the comment moved back), `-Strict`
re-run clean, and verify round 2 returned INCONCLUSIVE with no FAIL (`verify-report.md`): 25 rows
PASS, C10's GitHub half INCONCLUSIVE by its post-enact declaration. The human gate approved on
2026-12-10 ("approve, push it").

**W104.1-C10, the post-enact half:** answered - PASS. GitHub's suites run 48607308085 for
`27df60deb5f494726523d72774acc68c42d7ea62` concluded `success` (job `suites`: `success`), created
2026-12-10T17:41:53Z and updated 19:00:32Z (`gh run view 48607308085 --json
status,conclusion,headSha,createdAt,updatedAt,jobs`). No repair phase is owed, so W104.2 needs
nothing new.

**W104.1-C11, the timings** (three runs each, by `%USERPROFILE%\.keel\projects\keel\phases\W104.1\scratch\timings.ps1`,
with no suite running, every run exit 0):

| Project | `status -Report` | `status -Report -Remote` |
|---|---|---|
| keel | 8.51 s, 8.40 s, 8.54 s | 9.34 s, 9.13 s, 9.24 s |
| the largest one-person project on this machine (126 phases) | 2.44 s, 2.37 s, 2.37 s | 2.61 s, 2.59 s, 2.58 s |

The round 2 verifier re-took them within 1.1 times these figures.

**W104.1-C3, the kind list against `advisor1-notes.md`:** no difference. Both name the same 37
kinds; the counts of calls per kind are binding-moved 1, binding-uncomparable 2, brief-missing 1,
chase 1, concluded 2, dispatch-list-failed 1, dispatch-unclosed 1, dispatch-unreadable 1,
escalated 2, goals-unclaimed 1, handoff-stale 5, items-received 3, keel-version-drift 2,
merge-problem 1, next-ambiguous 4, next-merge-clash 1, order-key-dropped 1, order-phase-orphaned 1,
order-ws-unplaced 1, overdue 1, patch-rule-missing 1, person-computer-name 1,
phase-need-abandoned 1, phase-need-missing 1, phase-need-revised 1, phases-no-run-order 2,
progress-uncommitted 1, progress-uncommitted-unchecked 1, remote-behind 1, remote-not-checked 1,
remote-not-pulled 1, signals-open 3, unpushed-reading 1, worktree 1, ws-need-abandoned 1,
ws-need-missing 1, ws-need-revised 1 (53 calls).

**W104.1-C10, the named row per suite:** commit-gate none; concurrent-writes none; dispatch-check
`f-case-status-names-unclosed`; history-ids none; items `b-case-receiver-status-block`; ordered-plan
`ACT-stale-handoff`; outward-guard `G4-scope-control-rest-of-status-intact`; plugins-gate none;
private-names none; quarantine none run by `-Strict`; rule-hooks none; shared-progress
`ORIENT-next-per-person`; signal-judgement none. Both verify rounds read each and agreed.

**Items the verify reports noted rather than failed:**
- Round 1, the refusal wording and the moved comment: repaired, as above, and re-verified in round 2.
- Round 2, C2's fixture coverage is indirect: no row asserts that fixture `rpu` prints the held-need,
  open-dispatch and stale-handoff lines one by one; its seven-line agreement and the verifier's run on
  keel (which held an open dispatch and a stale handoff) carry it. Nothing done here: the agreement
  rows compare every line in order, so a missing line fails them; a per-kind assertion is a test
  hardening W104.2's suite work can add if it wants it.
- Round 2, two of the session's suite runs (`op-run1.txt`, `sp-run1.txt`) predate the repair's
  wrapper edit: the `-Strict` run after the repair (`strict-run2.txt`) and the verifier's own
  ordered-plan re-run are the readings of the final tree. Nothing further owed.

**Next phase's prompt:** `plan/prompts/W104.2-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.2 -PromptPath plan/prompts/W104.2-prompt.md`.

Docs impact: none

Remaining phases: unchanged
