# W99.2 - investigation

Taken 2026-12-04 at `7325e9e`, before any change. Every reading below is from the Read tool or a
command run this session; wrapper line numbers are a dated snapshot at that commit (P8).

## 1. Where a need's revision is decided (S0196, D6)

- `Get-NeedState` (wrapper 3238-3290) has two branches. The workstream branch walks every phase of
  the needed workstream (`$NsIndex.Ws[$nsId]`) and sets `Revised` when a phase's `created` is later
  than the need's `at`, unless the phase `continues` another (a hand-over's successor); then once
  more when the node's `revisedAt` is later than the need. The phase branch reads only `revisedAt`
  along the hand-over chain. So the planning case is the workstream branch alone.
- Its callers: `Get-HeldPhases` (3292, for phases' own needs) and `Get-WsNeedHeld` (3591, for a
  workstream's needs). `status` prints the phase warning at 6522-6523 (`revise-phase -Needs`) and
  `Write-WsNeedLines` (4003) the workstream warning (`revise-workstream -Needs`). One function feeds
  both, so one change covers a phase's need and a workstream's need on a planned workstream.
- What "the planning phase" is: `Assert-PhaseKindFits` (3478) allows kind `plan` in a delivery
  workstream only on `W<n>.0` or a hand-over successor of it (`^W<n>\.0[a-z]?$`). A planning
  workstream's phases are all kind `plan` or `replan` with other numbers, so "kind `plan` and number
  `.0`" names a delivery workstream's planning phase and nothing in a planning workstream unless
  someone registers a `.0` there. `Get-PhaseKind` (3403) reads the kind.
- When it was delivered: `record-verdict` stores each gate's entry with `at = (Now)` (7716-7720) under
  the phase's `gates`; in this shared project the record entry is a file under
  `progress/phases/<id>/gates/record/` with `at` (read: `W99.0`'s, `2026-12-04T13:24:50-05:00`). A
  phase delivered by `set-stage -Stage delivered` has no record entry; `Get-SpTicks` (780) returns 0
  for a missing stamp, so such a planning phase gives no end to the window, and the rule falls back
  to today's (a phase counts).
- `add-phase -Kind plan` on a workstream registered `-Express`: `-Express` only stops
  `add-workstream` creating `W<n>.0`; `Assert-PhaseKindFits` reads the workstream's kind, not how it
  was registered, so `W2.0 -Kind plan` on an express delivery workstream is accepted. Read, and the
  new test row runs it (C1's unmeasured half).

## 2. Which waiting phases a delivery frees (S0192, D7)

- A phase's own needs are met when the needed phase's chain ends `delivered` (`Get-NeedState` phase
  branch, 3281) or the needed workstream's node `status` is `DELIVERED` (3251). `record-verdict
  -Gate record -Verdict DONE` sets the stage at 7794-7795; `close` sets `status` at 8165. Those are
  the only two writes that meet a need besides `set-stage -Stage delivered` (not in D7).
- `Get-HeldPhases $state $slug <phases>` returns, by id, each phase with a need not met. Taken over
  the unfinished phases before and after the stage or status write, in memory, the ids in the first
  and not the second are the phases this delivery freed: no new reader of needs is written.
- A workstream's own needs (`Get-WsNeedHeld`) hold every phase of it, and `status` combines both
  maps when it chooses `next:` (6321-6328). First read here as the phase's own needs only;
  **superseded at plan review round 1**: the spec's R6a and C3 treat a planning phase held only by
  its workstream's need as freed by the `close` that meets it, and exclude it by its kind, so D7's
  "needs" covers the workstream's need too. Taken over both maps, a phase whose own need is met
  while its workstream is still held is freed later, by the delivery that meets the workstream's
  need, and no promptless shape goes unnamed.
- Neither verb prints anything about another phase today: `record-verdict` ends with the gate line
  and `<phase> is DELIVERED.` (7819-7820); `close` with `<ws> closed. Run keel-close-workstream to
  route its friction.` (8168). Positive control for the reading: the same Read shows the
  binding-warning block printed between `Write-State` and the gate line (7811-7817), the place a
  printing defect is already guarded so it cannot change exit 0.
- `add-phase -PromptPath` stores the text and checks no file (7459), so a test fixture can give a
  phase a prompt by path alone.

## 3. The verify binding's exemptions (S0197, D8)

- `Test-BindExempt` (2439-2451) is called at two kinds of site: `Get-BindPatchSha` (2503, which
  drops exempt sections from a stored patch's hash, reached through `Get-BindFolderFiles` from
  `New-Binding`, `Compare-Binding` and the dispatch comparison at 2973 and 3019), and the project
  tree loop in `Compare-Binding` (2847). The warning S0197 reports is the second: a path in the
  project tree moved since verify.
- Changing the patch-hash site would change the hash `Compare-Binding` re-takes for a patch already
  holding an epic document's section, against the hash stored at verify by this keel, and warn
  "changed" on an unchanged patch of a phase in flight across the upgrade. The fix goes on the tree
  site only; the patch site keeps its exemptions as they were taken, the same reason the comment on
  `Get-BindTreeFiles` gives for not passing `--no-renames` there.
- The epics above a workstream: nodes carry `parent`; an epic's is another epic, `root`, or empty
  (this repo's `progress/nodes/E3.json` has `"parent": ""`; `W93.json` and `W94.json` have `"E3"`).
  `Compare-Binding` is called from `record-verdict` (7747) and `Write-BindStatusLine` (2900, from
  `status` at 6553), both holding the state, so the state is passed in rather than re-read.
- Broken output, re-measured: `progress/closed/W93.json` holds a record-gate `bindingCheck` with
  `"count": 1` and `"(project):plan/epics/E3_one-public-repo.md (new since PASS)"`, at
  `2026-12-02T11:47:13-05:00`; W93's node names `E3` as parent, so that document is an epic above
  the phase's workstream. Control: the same search over `progress/closed/*.json` also finds the path
  in `W96.json`, as a stored file hash, not a moved entry, so the search reads these files.

## 4. Where the suites' rows go

- Needs rows live in `scripts/test-shared-progress.ps1`, group NEEDS (2122-2478), on a per-machine
  and a shared fixture, delivering by `set-stage` and closing by `close`. Its fixtures' first
  `add-workstream` runs a seed wrapper (`Invoke-K`, 359), so they are unordered and have no
  `W<n>.0`: every existing NEEDS row reads as today under D6 (its `W7.2`, added after `W2.6`'s need,
  is in a workstream with no planning phase, which is R4).
- `scripts/test-ordered-plan.ps1`, group KIND (794-1100), builds fresh ordered fixtures (`New-Fx
  -FxFresh`), delivers through all eight gates (`Complete-Phase`, 281) and takes a phase to a verify
  binding (`Start-Verify`, 807). Its header says ids of ten or more are built at run time, because
  the history check refuses them as literals; the new rows use ids under ten.
- So: the planning-window rows (C1, C2) and the epic binding rows (C5) go in `test-ordered-plan.ps1`
  as a new group, PLANNED; the freed-prompt rows (C3) go in `test-shared-progress.ps1`'s NEEDS group,
  per machine and in the shared fixture, through record gates.

Positive control: section 3's search for `plan/epics` over `progress/closed/*.json` found the
known W93 entry and a second, differently shaped one in `W96.json`; section 2's Read of the
`record-verdict` arm found the existing guarded printing block, so the arm was read where printing
happens; `grep -n "function Get-WsNeedHeld"` printed 3591 for a function known to exist.

## 5. Questions resolved without asking

Logged with `open-question`: whether a workstream's need counts as a phase's "needs" for D7's line
(no, section 2); which binding site D8 changes (the tree site only, section 3); what ends the
planning window for a planning phase delivered with no record gate (nothing, so today's rule,
section 1).
