# W104.1 plan - the state tool reports as data

Phase W104.1 of W104 (spec `plan/workstreams/W104_read-only-local-web-dashboard.md`, section 5).
"Wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`. Line numbers
below are a dated snapshot at commit `49ee1c3`, for the reader; the edits are made by anchor.

## Changes

### 1. The wrapper

1. **Parameters.** Add `[switch]$Report` and `[switch]$Remote` to the top-level `param(` block, each
   with a comment naming its verb.
2. **`Say` gains `-Kind` and `-More`.** New signature `param([string]$Message, [switch]$Act,
   [string]$Kind = '', [switch]$More)`. When `$script:RepOn` is false it behaves exactly as today
   (`-Kind` and `-More` are ignored), so every text output is unchanged. When `$script:RepOn` is
   true it prints nothing: a call with `-Act` records an entry (a new one, or the line appended to
   the previous entry when `-More` is given), and every other call appends its message to
   `$script:RepLines` (used only to read the `next:`, `others:` and `unowned:` text back).
3. **Every one of the 53 `Say -Act` calls passes `-Kind`**, written `Say -Act -Kind <name>` or
   `Say -Act:$var -Kind <name>`, and continuation calls add `-More`. The 37 kinds are the advisor's
   from W104.0 (`advisor1-notes.md`), one per call site:

   | Kind | Call sites (dated line, function) | `-More` on |
   |---|---|---|
   | concluded | 6584, 6585 (arm) | 6585 |
   | worktree | 6588 (arm) | |
   | keel-version-drift | 6594, 6595 (arm) | 6595 |
   | merge-problem | 6607 (arm) | |
   | order-key-dropped | 6608 (arm) | |
   | patch-rule-missing | 6609 (arm) | |
   | person-computer-name | 6616 (arm) | |
   | goals-unclaimed | 6634 (arm) | |
   | phases-no-run-order | 6662, 6663 (arm) | 6663 |
   | next-merge-clash | 6727 (arm) | |
   | next-ambiguous | 6738 to 6741 (arm) | 6739, 6740, 6741 |
   | brief-missing | 6761 (arm) | |
   | phase-need-revised | 6860 (arm) | |
   | phase-need-abandoned | 6866 (arm) | |
   | phase-need-missing | 6868 (arm) | |
   | escalated | 6881, 6882 (arm) | 6882 |
   | overdue | 6906 (arm) | |
   | chase | 6913 (arm) | |
   | signals-open | 6946, 6949, 6953 (arm) | |
   | binding-uncomparable | 3108, 3116 (`Write-BindStatusLine`) | |
   | binding-moved | 3113 (`Write-BindStatusLine`) | |
   | dispatch-unreadable | 3290 (`Write-DispatchStatusLines`) | |
   | dispatch-unclosed | 3293 (`Write-DispatchStatusLines`) | |
   | dispatch-list-failed | 3298 (`Write-DispatchStatusLines`) | |
   | order-ws-unplaced | 4128 (`Write-OrderWarnings`) | |
   | order-phase-orphaned | 4132 (`Write-OrderWarnings`) | |
   | ws-need-revised | 4275 (`Write-WsNeedLines`) | |
   | ws-need-abandoned | 4281 (`Write-WsNeedLines`) | |
   | ws-need-missing | 4283 (`Write-WsNeedLines`) | |
   | unpushed-reading | 4634 (`Write-UnpushedCommitsLine`) | |
   | remote-not-pulled | 4778 (`Write-SpRemoteLines`) | |
   | remote-behind | 4779 (`Write-SpRemoteLines`) | |
   | remote-not-checked | 4780 (`Write-SpRemoteLines`) | |
   | progress-uncommitted-unchecked | 4789 (`Write-SpRemoteLines`) | |
   | progress-uncommitted | 4795 (`Write-SpRemoteLines`) | |
   | handoff-stale | 4858, 4860 (`Write-HandoffLine`); 4906 twice, 4908 (`Write-SpHandoffLines`) | 4860, 4908 |
   | items-received | 5739, 5740, 5741 (`Write-ItemLines`) | 5740, 5741 |

   `Write-OrderWarnings` is also called by the `order` verb; there `$script:RepOn` is false, so it
   prints as today.
4. **An entry's ids** are read from the entry's own lines by a new function `Get-PlanIds`: every
   match, in order of first appearance and without repeats, of the case-sensitive pattern
   `(?<![A-Za-z0-9])(?:G\d+|E\d+|W\d+(?:\.\d+[a-z]?)?|S\d{4}|I\d{4})(?![A-Za-z0-9])` (goal, epic,
   workstream, phase including a hand-over successor such as `W5.2b`, signal and item ids). Each
   entry is `{ kind, ids, lines }`, `lines` being the messages exactly as `Say` would print them
   after `KEEL: `.
5. **The `status` arm.**
   - Refusals, at the top beside the `-Phase` validation, each through `Fail 90` (message on
     stderr, nothing on stdout), each message naming both switches and saying nothing was read:
     `-Report` with `-Json` ("status -Report cannot be combined with -Json: -Json prints the stored
     state alone, and -Report already carries it under 'state'."); `-Report` with `-Actionable`
     ("status -Report cannot be combined with -Actionable: -Report already carries the actionable
     lines, as entries."); `-Remote` without `-Report` ("-Remote applies only to status -Report:
     plain status always reads the remote."). The suite asserts each message by a fragment naming
     the two switches.
   - Under `-Report`: before anything computed, take `$repStateJson = $state | ConvertTo-Json
     -Depth 14` (the exact text `status -Json` prints, from the same object, before any computed line
     can touch it), set `$script:RepOn = $true` and `$script:RepRemote = $Remote.IsPresent`.
   - The four `$Actionable` guards on `Write-Output` (the phase table and the three blank lines
     before the `-Phase` ledgers) become `$stQuiet = $Actionable -or $Report`, so report mode prints
     nothing but the JSON.
   - **The remote reading only under `-Remote` (D3):** `Write-SpRemoteLines` takes
     `Get-UnpushedReading` only when not in report mode or when `$script:RepRemote`; otherwise it
     leaves `$script:UpReading` as an empty reading (no lines, nothing not pulled, nothing behind,
     nothing not checked) and still counts uncommitted progress files (a local `git status`).
     `Write-UnpushedCommitsLine` returns at once in report mode without `-Remote`.
     `Get-UnpushedReading` sets `$script:RepRemoteRead = $true` immediately before its `ls-remote`
     call, so the report says whether a reading was actually taken, not only whether it was asked
     for (a project with no git, no commit, a detached HEAD or `KEEL_OUTWARD` blocked takes none).
   - **The next item as data**, set beside the existing `if/elseif` chain from the same variables,
     with no branch's printing changed: concluded, or a merge clash on next, or a tie, or nothing
     runnable, gives `$null`; an ordered project gives `$stWalk.Next` as `{ kind: phase|plan|close,
     id }`; otherwise the single `$runnable[0]` as `{ kind: phase, id }`. The tie set `$tiedLow` is
     computed before the chain (same expression) so the reasons can read it.
   - **`others` and `unowned` as data**, inside the same `if ($stMine -and -not $stConcluded)` block
     that prints them, so the report holds exactly what is printed: each person added to the
     `others:` line is also added as `{ person, name, text, ids }` (`ids` by `Get-PlanIds` over
     `text`), and, where the `unowned:` line is printed, each of its derived items as `{ kind, id,
     text }`.
   - **Every unfinished phase's reasons**, by a new function `Get-PhaseReasons`, given the tables the
     arm already holds (`$pending`, `$stHeld`, `$stWsHeld`, `$stRpHeld`, `$stRpLater`, `$stMerge`,
     `$stSeq`, `Get-OrderOrphans`, `$stMine`/`$stMe`, `$tiedLow`, `$stConcluded`, `$stOrdered`) and
     the next item. Each unfinished phase (stage not `delivered`, `abandoned` or `handed-over`, the
     set `$pending` holds) gets `{ id, ws, stage, owner, next, reasons, folder }`: `next` true for
     the phase named next, else false with at least one reason `{ kind, ids }` from this closed list:

     | Reason kind | When | ids |
     |---|---|---|
     | concluded | the project is concluded | none |
     | another-person | a shared project, this machine's person is known, and the phase's owner is someone else | none (the owner is in `owner`) |
     | no-run-order | the phase has no run order and, in an ordered project, is not placed itself | none |
     | waiting | its stage is `waiting` | none |
     | phase-need | `$stHeld` holds it | the ids of the needs not met |
     | workstream-need | `$stWsHeld` holds its workstream | the workstream, then its needs not met |
     | replan-hold | `$stRpHeld` or `$stRpLater` holds it | the re-plan holding it |
     | merge-clash | `$stMerge.Clash` holds it, or (ordered) `$stMerge.OrderClash` holds it or its workstream | the other phases of the clash, or the item |
     | unplaced | an ordered project, the phase is not placed and its workstream is unplaced (`$stSeq.Unplaced`) or closed or missing (`Get-OrderOrphans`) | its workstream |
     | tie | an unordered project, `$tiedLow` holds it and more than one phase | the other tied phases |
     | lower-first | none of the above, and something else comes first: the item named next, or, with nothing named, the phase whose merge clash stops next being named, or the tied phases | that item, that phase, or the tied phases |
     | unexplained | none of the above, and nothing comes first | none |

     `unexplained` is a fallback so that no phase is ever left with neither `next` nor a reason; no
     fixture is expected to produce it, and a suite row asserts none does. `folder` is
     `Get-PhaseDir <slug> <id>`.
   - **Every phase's folder (D2, D10)**: the report also carries `folders`, an object keyed by every
     phase id in the state, delivered, abandoned and handed over included, each `Get-PhaseDir <slug>
     <id>`, so the page can name the folder of any phase it shows.
   - **Writing the report**, by a new function `Write-StatusReport`, called just before the arm's
     final `exit 0` and before the early `exit 0` for a project with no phases and no order (where
     the unfinished list is empty and `next` is null): a `[ordered]` object `{ report: 1, project,
     root, shared, changePath, remote: { asked, read }, actionable, next, nextLine, others, unowned,
     unfinished, folders }` converted with `ConvertTo-Json -Depth 8`, its closing brace replaced by
     `, "state": <$repStateJson> }`, printed as one string. `changePath` is `Get-ProgressDir <slug>`
     in a shared project, else `Get-StatePath <slug>`. `nextLine` is the `  next: ...` message from
     `$script:RepLines`, or null. `remote.asked` is `$Remote.IsPresent`; `remote.read` is
     `$script:RepRemoteRead`.
6. **`list -Json`.** Under `-Json`, the arm builds one object per project in the same loop and with
   the same reads it already makes, and prints `{ projects: [...] }` instead of the table and the
   missing-roots lines: `name` (the state's `project`), `root`, `rootExists`, `shared`, `concluded`
   (as the text table reads it: the state's `status` for a project kept here, `progress/project.json`
   for a shared one, `null` when that file cannot be read), `quarantine` (from `<root>\keel.json`,
   `null` when the root or the file is missing), `delivered` and `phases` (the counts the table
   prints; `null` for a shared project, whose row prints none). With no project known it prints `{
   "projects": [] }`.
7. **The verb list** (no arguments) gains lines naming `status -Json`, `status -Report [-Remote]` and
   `list -Json`, after the `status -Actionable` paragraph.
8. **The comment above `Say`** and the comment above the `-Actionable` switch name the report mode.

### 2. Suite rows

**`scripts/test-ordered-plan.ps1`** gains a group **REPORT** at the end of its main block (after
REPOS, before the `-RealProjects` note) and a group **LIST** after it, each with a header entry.
The header's line on `KEEL_OUTWARD` changes to: `block` for every row except the three
REPORT-remote rows, which set it to `allow` for their own calls only, after asserting that the
fixture's `origin` is a bare repository inside the scratch home.

**The comparison helper** `Test-ReportAgrees -Dir <fixture> [-ReportText <text>]` runs `status
-Report -Remote` (or takes `-ReportText`, for a control), `status -Actionable`, plain `status` and
`status -Json` in the fixture and returns one result per comparison, each naming what differed:

- **C1**: the report exits 0 and parses; its `state.project` and its state's phase ids equal
  `status -Json`'s.
- **C2**: the actionable entries' `lines`, joined in order, equal `-Actionable`'s lines with the
  leading `KEEL: ` removed; every `kind` is one of the 37 in 1.3; every entry's `ids` equal the ids
  the suite's own instrument finds in its lines. That instrument is not the wrapper's pattern: it
  splits the joined lines on every character outside `[A-Za-z0-9.]`, trims a trailing `.` from each
  token, keeps each token that matches, anchored, `^(G[0-9]+|E[0-9]+|W[0-9]+(\.[0-9]+[a-z]?)?|S[0-9]{4}|I[0-9]{4})$`,
  and drops repeats, keeping first appearance.
- **C4**: the `unfinished` ids equal `status -Json`'s phases whose stage is not `delivered`,
  `abandoned` or `handed-over`; each carries `next: true` or at least one reason whose kind is in the
  closed list of 1.5; at most one carries `next: true`, and when one does it is `next.id`.
- **C5**: plain `status`'s `next:` line decides `next`. With no such line, or one beginning `next:
  none named` or `next: nothing`, the report's `next` must be null; otherwise `next.id` must equal
  the first id the suite's instrument finds after `next: ` on that line. The ids on the `others:`
  line must equal the report's `others` ids in order, and those on the `unowned:` line the
  report's `unowned` ids, each empty when the line is absent.

Fixtures (new ones built in the group, the rest the suite's existing ones):

- `rpn`: one-person, no phases, no order (the early exit).
- `rpu`: unordered; its first workstream added by the `-OldRef` keel as `New-Fx` does. W1 with W1.1
  (order 1, started) and W1.2 (order 2), and re-plan W1.3 (`-Kind replan`, order 3) holding them;
  W2 with W2.1 (order 5), W2.2 (order 6, `-Needs W2.1`), W2.3 (no run order), W2.4 (order 8,
  waiting); `revise-phase W2.1 -Scope` after the need (a revised need, actionable); `dispatch-open`
  on W2.1 left open; a handoff written, then a state write (stale). Next: W1.3.
- `rpo`: built unordered, then ordered. `New-Fx` (first workstream W1 by the old keel); with the
  current keel, `add-workstream W2` and `add-workstream W3 -Needs W1` in the still unordered project,
  so neither gets a `W<n>.0` (measured: `add-workstream` creates `W<n>.0` only for a placed delivery
  workstream, and the `order` arm creates none); phases W1.1 (order 1), W1.2 (order 2), W2.1 (order
  1), W3.1 (order 1); then `order -Set W1,W3`, leaving W2 unplaced. Next: W1.1.
- `rpt`: unordered; W1.1 (order 1), W1.2 (order 2), W2.1 (order 1). A tie on order 1.
- `rpc`: a fresh one-person project with W1.1 and W1.2 planned, used only for C12.
- `rpg`: one-person, git, one commit pushed to a bare `origin` inside the scratch home.
- `$fa` (`plan W1`), `$fb` (`close W1`), `$fcc`, `$fe`, `$ach` (stale handoff), and `$sA` (shared,
  with others and unowned).

Rows, in the order they run:

| Row | Fixture | Checks |
|---|---|---|
| REPORT-agree-<name> | `rpn`, `rpu`, `rpo`, `rpt`, `rpg`, `$fa`, `$fb`, `$fcc`, `$fe`, `$ach`, `$sA` | C1, C2, C4, C5 |
| REPORT-shared-lines-present | `$sA`: plain `status` prints a non-empty `others:` line and a non-empty `unowned:` line (the fixture is extended with a derived item if it prints none) | instrument row for C5 |
| REPORT-agree-CONTROL-dropped | `rpu`'s report with one actionable entry removed | C2 control: the comparison reports a difference |
| REPORT-agree-CONTROL-ids | `rpu`'s report with one entry's `ids` emptied | C2 control |
| REPORT-unfinished-CONTROL | `rpu`'s report with one unfinished phase removed | C4 control |
| REPORT-next-CONTROL-close | `$fb`'s report with `next` set to null | C5 control |
| REPORT-others-CONTROL / REPORT-unowned-CONTROL | `$sA`'s report with `others`, then `unowned`, emptied | C5 controls |
| REPORT-reason-<kind> | no-run-order (`rpu` W2.3), phase-need (`rpu` W2.2, ids W2.1), replan-hold (`rpu` W1.1, ids W1.3), waiting (`rpu` W2.4), lower-first (`rpu` W2.1, ids W1.3), workstream-need (`rpo` W3.1, ids W3 then W1), unplaced (`rpo` W2.1, ids W2), lower-first (`rpo` W1.2, ids W1.1), tie (`rpt` W1.1 ids W2.1, `rpt` W2.1 ids W1.1), lower-first (`rpt` W1.2, ids W1.1 and W2.1), another-person (`$sA`, every phase another person owns) | C4 |
| REPORT-refusals | `rpu`: `-Report -Json`, `-Report -Actionable` and `-Remote` alone each exit 90, print nothing on stdout, and print their message (1.5) on stderr; control: `status -Report` on the same store exits 0 | the refusals in 1.5 |
| REPORT-reason-CONTROL-need-met | `rpu` after `Complete-Phase W2.1`: W2.2 no longer carries phase-need | C4 control |
| REPORT-reason-concluded | `rpo` after `conclude-project`: every unfinished phase carries concluded and `next` is null; then REPORT-agree-rpo-concluded | C4, C1, C2, C5 |
| REPORT-reason-none-unexplained | every report the group took | C4 (the fallback never fires) |
| REPORT-remote-plain-CONTROL / REPORT-remote-off / REPORT-remote-on | `rpg`, each call with `GIT_TRACE` pointing at its own file | C6: plain `status` records 1 `built-in: git ls-remote` line (control); `status -Report` records 0, `remote.asked` false and `remote.read` false; `status -Report -Remote` records 1, `remote.asked` true and `remote.read` true |
| REPORT-paths-oneperson / REPORT-paths-oneperson-CONTROL | `rpc`: `changePath` equals the fixture's state file; `grounding.md` written into W1.1's reported `folder` and `record-verdict -Gate ground` exits 0; control: `grounding.md` written only into the shared shape's folder (`<root>\progress\phases\W1.2\artifacts`) for W1.2, and `record-verdict` exits 96 | C12 |
| LIST-json / LIST-json-CONTROL | a new home holding a project kept here, a quarantined one, a concluded one, a shared one and one whose root was deleted: `list -Json` exits 0, parses, and each field of each project is as set up; control: plain `list` on the same home does not parse as JSON and names the same projects | C7 |
| LIST-agree-<name> | each project of that home whose root exists | C1, C2, C4, C5 |

**`scripts/test-shared-progress.ps1`**, ORIENT group, at the run-order clash (W5.1, P's, and W5.2,
Q's, both at order 0), after `ORIENT-merge-clash-writes` and before Q's repair:
**REPORT-agree-merge** (the same comparison on P's clone: C1, C2, C4, C5),
**REPORT-reason-merge-clash** (W5.1 and W5.2 each carry merge-clash, ids the other), then
**REPORT-paths-shared-CONTROL** and **REPORT-paths-shared**, in that order, both on W5.1 (C12:
`changePath` equals `$dirP\progress`; control first: `grounding.md` written only into the one-person
shape's folder under P's home, and `record-verdict -Gate ground` as P exits 96; then written into
W5.1's reported folder, and the same call exits 0). The existing repair row then still expects
`next: W5.1`, which a started W5.1 keeps. The comparison helper is copied into that
suite, since each suite is self-contained. Both suite headers name the new rows and what they do not
cover.

**C1 and C2 on keel itself** are checked outside the suites, by a scratch script under
`%USERPROFILE%\.keel\projects\keel\phases\W104.1\scratch\` that runs the same comparisons on the
keel project, and by the verifier.

### 3. Release chore (D7)

- `CHANGELOG.md`: new top entry `## marketplace 0.101.0 - 2026-12-10`, `keel-workflow` 0.93.0: the
  three forms, the report's fields, the 37 entry kinds and the closed list of reason kinds, the
  refusals, and the suite rows. No timing figure (E4 D10).
- `plugins/keel-workflow/.claude-plugin/plugin.json` 0.92.0 to 0.93.0; `.claude-plugin/marketplace.json`
  keel-workflow 0.93.0 and marketplace 0.101.0. The last release is `v0.100.0` (`git describe --tags
  --abbrev=0 --match 'v*'`), whose keel-workflow is 0.92.0, so this is the release's first bump.
- `powershell -File scripts/gen-suite-docs.ps1 -Write` rebuilds `README.md` and `ARCHITECTURE.html`.

### 4. Not changed

Every text `status`, `status -Actionable` and `list` print (C10 is the check); `status -Json`'s
output; any other verb.

## Checks

The spec's W104.1-C1 to W104.1-C12, verbatim in the phase prompt `plan/prompts/W104.1-prompt.md`.
How each is decided here: C1, C2, C4, C5, C6, C7, C12 by the rows above; C3 by the spec's two greps
over the wrapper (expected 53 and 53) and the kind list in this plan; C8 by `grep -o -i -E` over the
verb list; C9 by reading the manifests and the CHANGELOG and running `scripts/gen-suite-docs.ps1`
and the commit gate; C10 by `scripts/check-suite-docs.ps1 -Strict` locally and, after the push,
GitHub's suites run (post-enact), with one named row per suite asserting `status` text, chosen from
the suites themselves at verify preparation; C11 by timing three runs each of `status -Report` and
`status -Report -Remote` in keel and in the largest one-person project on this machine, taken while
no suite run is going on, so the machine is otherwise idle; C1 and C2 on keel itself by the scratch
script named in section 2.

## Order of work

1. Wrapper changes 1 to 8; run `status`, `status -Actionable`, `status -Json`, `status -Report`,
   `status -Report -Remote`, `list`, `list -Json` in keel, and diff `status` and `status
   -Actionable` against the committed wrapper's; run the keel scratch comparison script.
2. Suite rows; run both suites.
3. C11 timings, before any long suite run starts.
4. Release chore; `gen-suite-docs.ps1 -Write`; then `check-suite-docs.ps1 -Strict` (all thirteen
   suites) in the background.
5. Patch: `git -C <root> diff > changes-keel.patch`, with the new files of the change staged with
   `git add -N` first so the diff shows them (none expected: every change is to a tracked file).

## Enact

Push the phase's commit to `main`, no tag (`git push origin main`); observe with `git ls-remote
origin refs/heads/main` and GitHub's suites run. Reversible: partial. Observable: yes.

## Plan review, round 1

A fresh reviewer returned 13 findings (iteration 1 of 3). Each is resolved above: (1) phases behind
a tie carry lower-first naming the tied phases, and fixture `rpt` asserts it; (2) C5's comparison
rule for a `next:` line naming nothing; (3) `remote` carries `asked` and `read`, `read` set only when
`ls-remote` actually runs; (4) `folders` for every phase in the state; (5) agree rows also on `rpg`,
`rpo` after conclusion and the LIST home's projects, and on keel by a scratch script; (6) the suite's
id instrument is a tokeniser, not the wrapper's pattern; (7) row order fixed, and C12 moved to its
own fixture `rpc`; (8) `rpo` built unordered, then ordered, so no `W<n>.0` appears; (9) C11 timed
outside any suite run; (10) refusal rows assert the message too; (11) the suite header's
`KEEL_OUTWARD` line names the remote rows' exception; (12) `$sA`'s `others:` and `unowned:` lines
asserted present, with controls emptying each; (13) `unowned` built inside the same block that
prints it.
