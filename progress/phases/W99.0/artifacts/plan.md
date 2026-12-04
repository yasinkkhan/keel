# W99.0 - plan

Planning phase for W99, "The state tool, its hooks and its hand-offs fixed". Kind `plan`; its checks
are the eight fixed checks below. The brief is the handoff
`plan/handoffs/p-3f0f-run-w99-0-plan-w99-the-state-tool-its-hooks-and.md` and the triage record
`record/W97/W97.1-triage.md`, section "Workstreams to register". The operator's answer at the
investigate gate (option A: new stamps carry an offset, published times in UTC; S0205 and S0206
stay out) is in `investigation.md`, section 7.

**The spec's full draft is the outline of this plan**, kept on this machine until the plan gate
closes: `~/.keel/projects/keel/phases/W99.0/scratch/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md`.
It is copied unchanged in substance into `plan/workstreams/` at the implement step, with the plan
review's findings answered.

## Changes

1. **`plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md`** (new): the spec, from
   `SPEC_TEMPLATE.md`, sections 1-9 in the template's order and columns, as drafted at the path
   above. Written for the public repo: no user folder, no machine, no private name; paths under the
   user folder from `~`.
2. **State, at enact** (after the operator approves at the human gate), owner `p-3f0f` by default, no
   `-Needs` (W99 waits on no other workstream; it is #1 in the order), no `-Due`:
   - `keel-state.ps1 add-phase -Phase W99.1 -Scope "<row W99.1 scope>" -Actor agent -RunOrder 1 -Repos keel`
   - `keel-state.ps1 add-phase -Phase W99.2 -Scope "<row W99.2 scope>" -Actor agent -RunOrder 2 -Repos keel`
   - `keel-state.ps1 add-phase -Phase W99.3 -Scope "<row W99.3 scope>" -Actor agent -RunOrder 3 -Repos keel`
   - `keel-state.ps1 add-phase -Phase W99.4 -Scope "<row W99.4 scope>" -Actor agent -RunOrder 4 -Repos keel`
   Each `<row ... scope>` is the section 4 Scope cell, word for word. The repo `keel` is registered
   (`keel.json` `repos.keel`, path `.`).
3. **`plan/prompts/W99.1-prompt.md`** (new), at the record gate, from `PHASE_PROMPT_TEMPLATE.md`,
   registered with `revise-phase -PromptPath`; the later phases' prompts are written at their
   predecessors' record gates.
4. **`progress/phases/W99.0/artifacts/`**: grounding, investigation, plan, act log, verify report,
   enact record, delivery record; the spec's section 5 gains the delivery pointer; `reference/INDEX.md`
   rebuilt; a handoff only if `status` prints no brief.
5. **Commits and push**: nothing is committed before the operator approves at the human gate. Then
   the spec, the artifacts and the registered rows are committed locally and reported at enact, and
   pushed at once (`keel-plan-workstream` Step 5: a project that shares its progress commits and
   pushes the approved plan at once); the prompt, delivery record and index follow at the record
   gate, committed and pushed the same way. A records-only push runs the quick checks only.

No product file changes in this phase.

## Fixed checks - W99.0, planning W99

- **W99.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W99.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W99.0-C3** - Each check in the spec's section 5 is numbered `W99.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W99.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W99.0-C5** - Every Decision row opens with a who-decided label.
- **W99.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W99.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W99.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## How the plan meets them

- C1: section 1's heading is `**Measured 2026-12-04, at b59fc7a:**`; every item names its command or
  file and its output, taken from `grounding.md` and `investigation.md`.
- C2: four rows, W99.1-W99.4, actor `agent`, run orders 1-4; the run-order line says numeric and
  why.
- C3, C4: each phase block carries its requirement table and its checks, each check with a control
  and what it printed, a broken-instrument output, or `Unmeasured today` with the reason.
- C5: D1, D2 and D14 open "Decided by the operator", D3-D13 "Proposed by the planning session".
- C6: G3 and G7, both in `CHARTER.md` (lines 58, 62) and in `tree`.
- C7: section 4: "The next runnable phase is **W99.1**."
- C8: the four `add-phase` rows above against section 4's table; read back after enact from each
  `progress/phases/W99.<p>/phase.json` (scope, actor, run order, repos), since the `status` table
  prints no scope and no repos.

## Plan review round 1 - 18 findings, how each is answered

Reviewer report received 2026-12-04; iteration 1 of 3 recorded (trigger `plan`). Each fact a finding
relied on was re-taken before it was acted on.

1. *(defect)* D1's quotation did not match the record. The record was the draft written before the
   question was reworded for the conversation; **taken**: `investigation.md` section 7 now copies
   both questions as shown in the conversation, and D1 quotes that text.
2. *(escalate)* The repo is public and committed progress files already carry the offset (re-taken:
   `gh repo view` `PUBLIC`; 63 of 189). **Put to the operator** at the plan gate; answer option A,
   recorded as D14 (committed stamps in UTC, displays in local time), carried into W99.4 (R8, R11,
   C5, C15) and section 1.
3. *(defect)* No signal state RESOLVED (re-taken: `grep -n "'RESOLVED'"` 0 lines; the `-As` enum is
   PROMOTED, REJECTED, UNREPRODUCIBLE, REFILED). **Taken**: W99.1-C1 reads `state` `REJECTED`.
4. *(gap)* Four more `NOT closed` paths at exit 0 (re-taken: lines 9770, 9773, 9792 and the held
   comment). **Taken**: D3 keeps them at 0 and says why; R1a and W99.1-C3 cover them.
5. *(defect)* W99.2-C1 declared the need after W2.0 existed. **Taken**: C1 declares it first
   (`-Express`, need, then `add-phase -Kind plan`), with the route marked unmeasured.
6. *(defect)* Entry files hold no slug. **Taken**: W99.4-C2 reads where the file landed and the
   worktree's `status` header instead.
7. *(defect)* `git check-attr text` prints `text: unspecified` with no rule (re-taken in a scratch
   repo, exit 0). **Taken**: W99.3-C4, section 1 and `investigation.md` section 4.
8. *(unmeasured)* The `active` figure was the triage's. **Taken**: re-measured at W99.0 (10 states,
   all `active`), and W99.3-C1 cites that run.
9. *(defect)* No dropped-field warning reads `project.json` (re-taken: `Get-OrderDropLines` diffs
   `progress/nodes`, `progress/phases`, `progress/goals` only). **Taken**: W99.3's Risk states it as
   accepted, section 2 lists it.
10. *(defect)* D9's three saved runs do not exist. **Taken**: D9's reasoning now names the saving as
    three release confirmations and three updates.
11. *(gap)* W99.4-C9 missed the lines W99.3 and W99.4 add. **Taken**: C9 and R14 name the patch-rule
    warning and the linked-worktree line; the run-order line names both W99.3 lines.
12. *(defect)* Plain `status` shows no scope. **Taken**: C8 reads `phase.json` after enact (above).
13. *(defect)* The first commit was before the human gate. **Taken**: Changes item 5.
14. *(gap)* Two readers compare stamps as text. **Taken**: W99.4 compares them as instants (R10,
    C14, with a fall-back example whose text order and instant order differ).
15. *(unmeasured)* Three absence claims with no control. **Taken**: section 1 now carries each with
    its control, re-taken by this session.
16. *(defect)* Standing line pointers in W99.1-C6 and D13. **Taken**: both quote text instead.
17. *(gap)* S0193's relative repo path. **Taken**: D13 says it resolves from the worktree, as
    intended; R3 and W99.4-C2 check `repos`.
18. *(gap)* A freed planning phase would get a prompt line. **Taken**: D7 and W99.2 exclude kind
    `plan`; R6a and a W99.2-C3 row cover it.

## Put to the operator at the human gate

D3-D13 are the planning session's proposals and are shown as such, with what each rules out. Three
carry most of the weight: D9 (one release at the end rather than one per phase), D10 (a new verb,
`conclude-project`) and D12 (a new `status -Actionable` switch for the session-start hook).
