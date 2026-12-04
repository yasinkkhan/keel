# W99.2 - plan

Spec: `plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md`, section 5, phase
W99.2; decisions D6, D7, D8, D9. Grounding and investigation in this folder. No version bump (D9):
`keel-workflow` 0.91.0 and the marketplace 0.99.0 are already in.

## Changes

1. **`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`**
   - **`Get-NeedState`, workstream branch (D6).** Before the loop over the needed workstream's
     phases, find its planning phases: the phases of it whose kind is `plan` and whose id is
     `<ws>.0` or a hand-over successor of it (`^<ws>\.0[a-z]?$`). If there are none, the loop reads
     as today. If there are, the window opens at the earliest `created` among them and closes at the
     record-gate `at` of the one delivered, or stays open while one of them is unfinished. A phase
     does not count as a revision when it is one of them, or when its `created` is at or after the
     window's opening and (the window is open, or its `created` is at or before the closing). A
     phase created after the need but before any planning phase existed still counts, and so does
     one created after the planning phase was delivered (review round 1, finding 1). A planning
     phase delivered with no record-gate entry (by `set-stage -Stage delivered`) gives no closing
     time: the window is then not open and has no closing, so every phase but the planning phases
     counts as today. The comment holding "A phase added since the need counts as a
     revision" is rewritten to state both exceptions. The node `revisedAt` check is unchanged.
   - **Freed phases with no prompt (D7).** Two new functions beside `Get-HeldPhases`:
     `Get-NeedHeldIds $state $slug` returns, by id, each unfinished phase held by a need not met,
     its own (`Get-HeldPhases` over the unfinished phases) or its workstream's (`Get-WsNeedHeld`), as
     `status` already combines them for `next:`; `Write-FreedPromptLines $before $state $slug` takes
     that map again after the write and prints one line for each phase in the first map and not the
     second that is unfinished, has no `promptPath` and is not kind `plan`. So a phase held only by
     its workstream's need is freed when that need is met (the spec's R6a and C3 read D7 so: the
     planning phase of a workstream whose need is met is excluded by its kind), and a phase whose own
     need is met while its workstream is still held is freed later, by the delivery that meets the
     workstream's need (review round 1, findings 2 and 3). The line, after `KEEL: `:
     `<id>'s needs are met by this delivery, and it has no prompt. Write one from the phase prompt
     template, against what the delivered work produced, and register it: revise-phase -Phase <id>
     -PromptPath plan/prompts/<id>-prompt.md`. Phases in table order (run order, then id).
     - `record-verdict`: when `-Gate record -Verdict DONE`, the map is taken just before the stage
       is set to `delivered`, inside a `try`, and the lines are printed after `<phase> is
       DELIVERED.`, inside a `try`/`catch` that prints a one-line warning on failure, as the binding
       lines are guarded, so neither can change the exit code or stop the verdict being written.
     - `close`: the map is taken before `status` is set to `DELIVERED`, the lines printed after the
       `closed` line, guarded the same way.
   - **Epic documents exempt from the binding (D8).** `Test-BindExempt` gains an optional
     `[string[]]$BdEpics` (default empty) and returns true for `plan/epics/<E>_*.md` for each `<E>`
     in it; a new `Get-BindEpics $state $wsId` walks the workstream node's `parent` chain and
     returns the ids of the nodes of role `epic` on it (stops at an empty parent, `root`, an unknown
     id, or a repeat). `Compare-Binding` gains an optional `$BdState`; when given, it takes the epics
     once and passes them to `Test-BindExempt` at the project-tree site only. `Write-BindStatusLine`
     gains `$BdState` and passes it on. Callers: `record-verdict` passes `$state`, `status` passes
     `$state`. `Get-BindPatchSha` keeps calling `Test-BindExempt` with no epics (investigation 3),
     and the function's comment says so. The comment above `Test-BindExempt` gains the epic row's
     source: `keel-run-phase` gate 8's append to the epic document's ledger amendments.
   - Help text: no verb, switch or exit code is added, so no help line changes.

2. **`plugins/keel-workflow/skills/keel-run-phase/SKILL.md`**, under "Write the next phase's prompt":
   a new paragraph after "Registration is not bookkeeping": when the `record` gate printed a line
   naming a phase whose needs this delivery met and which has no prompt, this session writes that
   phase's prompt too, now, from the same template, against what this phase produced (not what was
   planned), to `plan/prompts/<id>-prompt.md`, and registers it with `revise-phase -PromptPath`; a
   planning phase gets no line, because its brief is its workstream's handoff or the planning
   procedure; and in a project that shares its progress, the phase may be someone else's: a planned
   phase's prompt may be registered by anyone, a started one only by its owner, so the prompt is
   written and the owner told.

3. **`plugins/keel-workflow/skills/keel-close-workstream/SKILL.md`**, Step 1, after the `close`
   command block: the same obligation for the lines `close` prints, written before the close's own
   writes are committed, with the same template, path and registration, and pointing at
   `keel-run-phase` gate 8 for the rest (one home for the full rule).

4. **`plugins/keel-workflow/skills/keel-plan-workstream/SKILL.md`**, the sentence ending "that
   phase's prompt is written after the needed work delivers, against what it actually produced.":
   extended to carry the obligation whole, as C4 reads it: the session that delivers the needed
   work writes it (who), when its `record` gate or its `close` prints the line naming the phase
   (when), from the phase prompt template, `templates/PHASE_PROMPT_TEMPLATE.md` (which template),
   registered with `revise-phase -Phase <id> -PromptPath plan/prompts/<id>-prompt.md` (how),
   pointing at `keel-run-phase` gate 8 and `keel-close-workstream` Step 1 for the rest (review round
   1, finding 4).

5. **`scripts/test-ordered-plan.ps1`**: a new group, PLANNED, after KIND, its header line in the
   comment block's group list.
   - `PLANNED-c1-*` (C1): a fresh fixture; `W2` added `-Express`; `W3` added `-Needs W2` and
     `W4.1` added `-Needs W2` (a workstream need and a phase need, so both warning sites are read),
     both before any planning phase; then, each in a later second (a sleep of 1.2 s), a planning
     phase `W2.0 -Kind plan`, `W2.1` and `W2.2`. After each of the three, `status` prints no
     `WARNING: W3 needs W2, which was revised` and no `WARNING: W4.1 needs W2, which was revised`.
     **In-row timing assertion** (review round 1, finding 6): read from the state file, each of
     W2.0's, W2.1's and W2.2's `created` is a later instant than both needs' `at`; a row whose
     timing does not hold fails with that reason, so the rows can fail on an unpatched wrapper
     without relying on the baseline control.
   - `PLANNED-c1-before-plan` (finding 1): a second fixture: `W5` added `-Express`, `W6 -Needs W5`,
     then `W5.1` added in a later second (the warning prints, as today), then `W5.0 -Kind plan`
     added: the warning still prints; `W5.0` delivered through its gates: still prints.
   - `PLANNED-c2-after` (C2): `W2.0` delivered through its gates, then `W2.3` added in a later
     second: the warning prints for W3 and for W4.1. `PLANNED-c2-noplan` (C2, R4): `W7` added
     `-Express` with `W7.1`, `W8 -Needs W7`, then `W7.2` added in a later second: the warning
     prints. `PLANNED-c2-control-base`: the C1 sequence's first step run against the baseline
     wrapper prints the warning after `W2.0` is added (passes with a note saying it compared the
     wrapper with itself when the baseline is this wrapper, as the suite's other controls do).
   - `PLANNED-c5-*` (C5): a fresh git fixture; epics `E1` holding `E3` holding `W1`, and `E2` at the
     root; `plan/epics/E1_one.md`, `E2_two.md`, `E3_three.md` committed; `W1.1` taken to a verify
     binding; a line appended to each of the three documents; `human`, `enact` and `record`
     recorded. The record gate's output names `plan/epics/E2_two.md` and names neither
     `E1_one.md` nor `E3_three.md`; `status` before the record gate likewise.
6. **`scripts/test-shared-progress.ps1`**, group NEEDS, a new block before the layout check:
   - per machine, a fresh fixture with workstreams W1-W9: `W6.1 -Needs W7.1` with no prompt;
     `W6.2 -Needs W7.1 -PromptPath plan/p.md`; `W6.3 -Needs W7.1,W5.1`; `W4.0 -Kind plan -Needs
     W7.1`. W7.1 delivered through its gates: the record gate's output holds the line for W6.1 with
     `revise-phase -Phase W6.1 -PromptPath`, and none naming W6.2, W6.3 or W4.0
     (`NEEDS-freed-record-machine`, `NEEDS-freed-record-CONTROL`).
   - `W8.1 -Needs W9` with no prompt; `W3` given `-Needs W9` with `W3.0 -Kind plan` and `W3.1`, no
     prompts; `W2.1 -Needs W7.1`, no prompt, in `W2` given `-Needs W9` (its own need met at W7.1's
     record gate, its workstream still held); `W9.1` delivered, then `close -Ws W9`: the record gate
     of W7.1 prints no line for W2.1; the close's output holds the line for W8.1, W3.1 and W2.1 and
     none for W3.0 (`NEEDS-freed-close-machine`, `NEEDS-freed-close-CONTROL`).
   - shared: on the shared fixture, a promptless phase needing another of NA's phases, the needed
     one delivered through its gates by NA: the line prints (`NEEDS-freed-record-shared`).

7. **`CHANGELOG.md`**: lines under the existing `## marketplace 0.99.0` entry, in the `keel-workflow`
   0.91.0 item's list: one bullet per repair (the planning window, the freed-phase line and the
   three skills, the epic exemption), one for the suites' new rows, and known limits (stamps are to
   the second, so a phase added in the same second as the planning phase's record gate is read as
   inside the window; a planning phase delivered without a record gate closes no window; the patch
   hash keeps its exemptions). The item's bold heading sentence is extended to cover them.

No manifest, `README.md` or `ARCHITECTURE.html` change is expected; `gen-suite-docs.ps1` is run to
confirm there is no drift (C7).

## Order of work

**No product file is edited until both baseline suite runs started at grounding have finished**,
because each suite calls the working-tree wrapper live; their counts go into `grounding.md`'s
addendum first (review round 1, finding 5). Then the wrapper, with the suite rows; run the two
suites; then the skills and the changelog; then the commit gate with the phase's files staged (C7).

## Checks (copied from the spec, section 5, phase W99.2)

W99.2-C1 to W99.2-C8 as in the spec; C8 is `post-enact` and is answered in the delivery record.
The case-count floor for C7, from grounding: see `grounding.md`.

## Risk

`Get-NeedState` is read by `status`, `tree` and the order walk: an exemption read too wide hides a
real revision. C2's two halves are the guard: a revision after delivery, and a workstream with no
planning phase, must still warn.
