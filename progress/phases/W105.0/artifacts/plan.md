# W105.0 - plan

Plan W105, "The dashboard shows each workstream's session history and each phase's cost at list price",
with the planning procedure as the gates' guide. The brief is epic E4
(`plan/epics/E4_local-web-dashboard.md`: W105's done-means, D1 to D17, section 7's question for W105 and
the W105 rows of section 9) and this phase's `grounding.md` and `investigation.md`. The operator answered
both questions this phase put: the dashboard keeps its own record of each session (Q1, E4 D17), and the
list comes first with the tree folded below it (Q2).

The spec as it will be written is drafted in full at
`%USERPROFILE%\.keel\projects\keel\phases\W105.0\scratch\W105-spec-draft.md`; the implement gate copies
it, with any repair the review asks for.

**Revision 2, after plan review round 1** (7 findings, all answered in the draft or here). Two counts in
section 1 moved because records with no time passed the cut: `measure.py` now leaves them out, and the
counts are re-taken (1). The page works out the run order from the model's `order` and `runOrder`, and
W105.2-C3 is decided by the `order` verb (2). D5 lists the stage-moving commands and the plan-changing
ones, which are recorded and move no cost (3). The reader asks git for worktrees; one removed from outside
the root is a stated limit (4). D14 and W105.1-C5 cover a response copied into a forked session (5). A phase
abandoned with no verdict has a line of its own (6). Change 2 says what is already made (7).

The dispatch check named `plan.md` as changed while the reviewer was out: this session corrected one
sentence under Risks in that window. The reviewer wrote nothing there.

**Revision 3, after verify round 1** (FAIL on C1 alone; `verify-report-round1.md`). Section 1 said four
projects have no transcript folder; two have a folder with no transcript in it, and the item now says no
transcript. Its four noted items are answered in the spec too: the cut's exception for Claude Code's own
cost records, the controls that could be run now, the longer keeping of desktop sessions, and D15, which
names what the record holds beyond D2. The dispatch check named the spec as changed while the verifier was
out: this session reworded two phrases (D5, D11) just before the verifier began.

## Checks (fixed, copied from `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`)

- **W105.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W105.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W105.0-C3** - Each check in the spec's section 5 is numbered `W105.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W105.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W105.0-C5** - Every Decision row opens with a who-decided label.
- **W105.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W105.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W105.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Changes

1. **Create** `plan/workstreams/W105_session-history-and-cost.md` from the draft: two build phases,
   W105.1 (the session reader, its record, the prices, a suite) and W105.2 (the list, the cost on the
   page, the release). LF line endings.
2. **Already made at gate 2, on the operator's answers:** in E4, D17 (amending D11) and D18 appended, and
   the answer noted under its section 7 question on shared projects. No existing row was edited. Nothing
   more is written to E4 at implement.
3. **Write** `progress/phases/W105.0/artifacts/act-log.md` (this phase declares no repo, so no patch).
4. **At enact, after the human gate approves the spec,** register the two rows, each scope verbatim from
   section 4 in single quotes:

   ```
   keel-state.ps1 add-phase -Phase W105.1 -Scope '<section 4 scope of W105.1>' -Actor agent -RunOrder 1 -Repos keel
   keel-state.ps1 add-phase -Phase W105.2 -Scope '<section 4 scope of W105.2>' -Actor agent -RunOrder 2 -Repos keel
   ```

   No `-Needs`: W105 already needs W104, which is delivered, and E4 D6 names no other. No `-Due`; the
   owner is the planner by default. Write `enact-record.md` (`Reversible: partial`, `Observable: yes`).
5. **At record,** write `delivery-record.md`, answering C8's second half from `tree` and `status`; append
   it to the spec's section 5; write the one next prompt, `plan/prompts/W105.1-prompt.md`, and register it
   with `revise-phase -Phase W105.1 -PromptPath plan/prompts/W105.1-prompt.md`.
6. **Then** repair line endings if a byte count shows any owed, rebuild `reference/INDEX.md`, commit by
   path and push `main`.

## What is not changed

No plugin file, no script, no charter line, no existing epic row.

## Risks

- A scope cell with an apostrophe would break the quoting in change 4. `upd2.py` in the scratch folder
  asserts that neither cell holds one; it ran after the last edit to the cells and exited 0.
- The figures in section 1 move as sessions run. `measure.py` and `measure5.py` fix the end time so a
  later reader gets the same ones.
