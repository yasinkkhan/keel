# Delivery record - W99.4

**Phase:** W99.4 - the worktree resolution, stamps with zones, `status -Actionable` and the release
**Delivered:** 2026-12-06 · **Actor:** agent · **Repos:** keel

## What shipped

- **Linked worktrees (D13).** `keel-state.ps1`'s new `Get-WorktreeMain` reads a folder's `.git` file
  and, when it names `<common git dir>/worktrees/<name>` under a `.git` folder, returns the main
  checkout, with no git process; a submodule's `.git` file and a bare repo's worktree are not taken.
  `Resolve-Project` names the project by the main checkout's folder and keeps the root at the
  worktree, so writes and a relative repo path land in the copy being edited. `resolve` and
  `status` print a line saying the folder is a linked worktree; `resolve -Json` adds `worktreeOf`.
  `keel-index.ps1` (keel-project 0.4.10) takes the same name, from a commented copy of the
  function, and `-Write` and `-Json` keep the date the index records for an entry whose sha is
  unchanged.
- **Stamps (D2, D14).** `Now` writes the local offset; a stamp this run made goes into a committed
  file (a shared project's progress files, every handoff's `Written:` and `State revision:`) in UTC
  with a `Z`, and `share-progress` writes every stamp of the state it exports in UTC. A stored
  stamp, bare, with an offset or with a `Z`, is kept as written when its file is written again.
  The issue body's `| Filed |` and the sighting comment's `| Seen |` lines are in UTC.
  `Write-HandoffLine`, the shared handoff line and `clear-waiting` compare stamps as instants. Every
  stored stamp a display prints (`status`, `tree`, `signals`, `signals-name`, `items`, the lines
  `record-verdict`, `handoff` and the dispatch verbs print, and the refusals naming a time) is in
  local time with no zone.
- **`status -Actionable` (D12).** `Say -Act` marks a line at its print site; with the switch only
  marked lines print. `scripts/keel-session-start.ps1` runs it and forwards every line; its word
  list is gone.
- **Suites.** `test-shared-progress.ps1` 220 -> 244 cases (groups WT, 12 rows, and STAMP, 12 rows;
  the layout, NEEDS and END rows taught the new forms); `test-ordered-plan.ps1` 138 -> 145 (7 ACT
  rows); `test-signal-judgement.ps1` 358 -> 361 (rows ZONE; JUDGED and SEEN in local time).
- **Release.** `keel-project` 0.4.10 in its `plugin.json` and the marketplace; the 0.99.0
  `CHANGELOG.md` entry completed and dated 2026-12-06; inventories rebuilt; marketplace 0.99.0
  released as `v0.99.0`.

## Evidence

- **keel:** commit `411f560fa1b4993f95302905ff0dc078d1a6f8d6` on `main`, on `release` and tagged
  `v0.99.0`, all pushed; patch `progress/phases/W99.4/artifacts/changes-keel.patch` (taken at gate 4,
  before staging, with `git diff HEAD`, re-taken after each repair); verify reports
  `verify-report-round-1.md` (FAIL) and `verify-report.md` (round 2, INCONCLUSIVE by declaration);
  enact record `enact-record.md`.

## Checks

| Check | Result | Decided by |
|---|---|---|
| W99.4-C1 | PASS | verify round 2: from a per-machine project's worktree, `resolve` names the main checkout's project and says it is a worktree; `status` exit 0 with the same lines |
| W99.4-C2 | PASS | verify round 2: a shared project's `note-friction` from the worktree lands in the worktree only; `status` names the main checkout's project; `repos` resolves `.` to the worktree |
| W99.4-C3 | PASS | verify round 2: an ordinary checkout's `resolve` equal to `b59fc7a`'s; a submodule-form `.git` file not taken; no git call in `Resolve-Project` |
| W99.4-C4 | PASS | verify round 2 on the patch; answered as written below, from the commit |
| W99.4-C5 | PASS | verify round 2: offset forms per machine, `Z` forms in progress files and handoffs, bare and `-05:00` stored stamps kept |
| W99.4-C6 | PASS | verify round 2: `Filed` and `Seen` lines end `Z`, no offset in either body |
| W99.4-C7 | PASS | verify round 2: 13 suites exit 0, 0 failures, each at least its grounding count; NEEDS-export passes |
| W99.4-C8 | PASS | verify round 2: the seven ACT rows and the real hook |
| W99.4-C9 | PASS | verify round 2: every listed form marked at its print site; the unmarked lines below |
| W99.4-C10 | PASS | verify round 2, after round 1's FAIL was repaired |
| W99.4-C11 | PASS | verify round 2: versions; no inventory drift; commit gate `clean` |
| W99.4-C12 | PASS (post-enact) | answered here, below |
| W99.4-C13 | PASS (post-enact) | answered here, below |
| W99.4-C14 | PASS | verify round 2: current against the same instant, STALE a second later; `clear-waiting` takes the later instant across daylight saving |
| W99.4-C15 | PASS | verify round 2: `status` and `tree` show `2026-12-04T17:05:20Z` as `2026-12-04T12:05:20`, no `Z` |

**W99.4-C4, answered as written.** From a fresh worktree of this repo at `411f560`
(`git worktree add --detach`), that commit's `keel-index.ps1 -Write` printed `Wrote 32 document(s)
to reference/INDEX.md`, exit 0; `cmp` of its `reference/INDEX.md` against the main checkout's exited
0; the title read `# Document index - keel`; `git status --porcelain` in the worktree printed nothing.
The worktree was removed. PASS.

**W99.4-C12 (declared `post-enact`), answered:** `git ls-remote origin refs/heads/main` printed
`411f560fa1b4993f95302905ff0dc078d1a6f8d6`, the pushed commit; `gh run view 47716945365` printed
`411f560fa1b4993f95302905ff0dc078d1a6f8d6 completed success 2026-12-06T23:33:46Z
2026-12-07T00:36:10Z suites: success`. PASS.

**W99.4-C13 (declared `post-enact`), answered:** read right after `keel-release.ps1 -Apply`, before
the records commit moved `main`: `git ls-remote origin refs/heads/main refs/heads/release
refs/tags/v0.99.0` printed `411f560fa1b4993f95302905ff0dc078d1a6f8d6` three times. PASS. The records
commit that carries this file moves `main` past `release`, as the plan says.

**W99.4-C9, the lines a reader found unmarked outside the list**, each answered: a plain `waits on`
line (a held phase is not something to do; its warning forms are marked); `items sent` (nothing to
do here); `note: next: is over everyone's phases` and the `next:` forms, among them `next: none
named - the open work left has no place in the order` (informing; the order warnings that explain it
are marked and print with it, an auto-resolved question); `N/A census`, the `questions:` and
`friction:` counts and the `-Phase` ledgers (informing). Marked lines outside `status` (13, in
`record-verdict`, `tree` and other verbs) are out of the hook's reach and unchanged.

## SUPERSEDED lines this phase wrote

None.

## Items the verify report sent here

- **PowerShell 7.** Under `pwsh`, whose `ConvertFrom-Json` hands a stamp over as a [datetime], a
  stored stamp in a committed progress file is rewritten in UTC on an unrelated write, since
  `ConvertTo-SpStamp` sends every [datetime] to UTC; under Windows PowerShell 5.1, which the wrapper
  declares, both forms are kept. Shown to the operator at the human gate; not added to the
  CHANGELOG, which would have needed a third verify round. Left for a later triage.

## Also done in this phase

- Plan review round 1 returned 7 findings (iteration 1 of 3), all resolved: one escalated (an
  export kept stored offsets in committed files against D14), resolved by following D14; the enact
  order, C4's commit, C15's row, two CHANGELOG defects and the function's twin comment.
- Verify round 1 FAIL on C10 (iteration 2 of 3): a bare stamp in a committed file was rewritten in
  UTC; the code was repaired to keep it, against D2 and D14, with row `STAMP-c5-bare-progress-kept`.
- Five suite rows the first full run failed were mistakes in the tests, repaired: four NEEDS rows
  expected the old stamp forms, and WT-c1-status compared a line a detached worktree never prints.
- Friction: the two iterations above.

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: no phases remain

W99.4 is W99's last phase; the workstream's close-out is next.
