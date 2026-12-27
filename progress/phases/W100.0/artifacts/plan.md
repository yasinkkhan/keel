# W100.0 - plan (revision 2, after plan review round 1)

Plan W100, "What every session carries, cut down", with the planning procedure as the gates' guide. The brief is
epic E5 (`plan/epics/E5_design-reassessed-other-models-voice.md`: the ledger row for W100 and its done-means, D1,
D8 and D10, now read with D12 and D13), sections 1 and 6 of `progress/phases/W109.1/artifacts/investigation.md`,
and this phase's `grounding.md` and `investigation.md`.

The spec as it will be written is drafted in full at
`%USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\W100-spec-draft.md`; the implement gate copies it.

## What changed since revision 1

A fresh plan reviewer read revision 1 (four phases, 43 checks, ten decisions) and returned 16 findings, 3 of them
in a measured fact. Five went to the operator as questions, because each touched scope, risk or a recorded
decision; the operator answered "proceed with recommendations" to all five, on 2026-12-27. The other eleven were
the implementer's to repair.

| # | Finding | Answer in revision 2 |
|---|---|---|
| 1 | The record-gate change sat in the planning-files build, but its text is in `keel-run-phase` | Moved to the phase-files build (W100.3-C6) |
| 2 | The ledger's total swings with compaction | Each session judged against baseline sessions of its own kind (spec D1) |
| 3 | The cut needed was argued from a mean; it is nearer 53% | Superseded by the operator's answer: skill text, at half (spec D1, epic E5 D12) |
| 4 | Two-thirds ceilings did not imply the pass mark | Ceilings are half: 72,536 and 94,238 (spec D2) |
| 5 | The last phase needing W110 against epic E5 D10 | Operator accepted the wait (spec D7, epic E5 D13) |
| 6 | The wait had no end with fewer than three sessions | W100.5 records a wait with a date and takes the next whole-phase sessions |
| 7 | "Marks all eleven open" was false for S0209 | Decided by the final verdict line; `grounding.md` corrected |
| 8 | Two post-enact checks carried none of the three forms | Each now carries one (W100.3-C9, C11; W100.4-C7, C9) |
| 9 | The layout check was too narrow; compaction unmeasured | Seven kinds, ten headings, eleven answers counted (W100.2-C5); compaction measured from the baseline (W100.1-C6) |
| 10 | "Shorter templates" had no figure; artifact sizes unreported | Budgets below 9,696 and 5,523 (W100.2-C4, W100.4-C1); sizes reported at W100.5-C4 |
| 11 | The sixteen answer keys were never re-taken | W100.2 re-takes each item (W100.2-C3) |
| 12 | "No rule lost" held only at heading level | A shortened or merged row names what it removes (W100.2-C2) |
| 13 | A decline counted as resolving a report | Only when the operator makes it (spec D5); W100.5-C7 has no escape |
| 14 | Reading the frozen private records against charter C1 | Not read (spec D6) |
| 15 | A half-rebuilt skill is live on this machine | Builds are edited in a git worktree (spec D8; W100.3-C13, W100.4-C11) |
| 16 | The first phase was too large | Split in two: W100.1 the instrument and figures, W100.2 the map and layout (spec D4) |

The dispatch of the reviewer closed clean: no path outside its report changed while it was out.

## What the spec plans

Five phases, in numeric run order, 50 checks (9, 8, 14, 12 and 7), eleven decisions:

1. **W100.1**, agent: the measuring script, and the figures before for the six baseline sessions.
2. **W100.2**, agent: the map of every section, the question lists, the layout and each report's place, which
   the operator decides on at that phase's human gate.
3. **W100.3**, agent: the nine files a phase session reads, rebuilt in a worktree and released, with six reports.
4. **W100.4**, agent: the fifteen files a planning or closing session reads, the templates and all eleven
   descriptions, rebuilt in a worktree and released, with the other five reports.
5. **W100.5**, agent, needs W110: the figures after, over the first three whole-phase sessions started after
   the second release, and the verdict on the pass mark.

## Checks (fixed, copied from `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`)

- **W100.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W100.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W100.0-C3** - Each check in the spec's section 5 is numbered `W100.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W100.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W100.0-C5** - Every Decision row opens with a who-decided label.
- **W100.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W100.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W100.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Changes

1. **Create** `plan/workstreams/W100_what-every-session-carries-cut-down.md` from the draft. LF line endings.
2. **Already changed, at the plan gate, on the operator's answer:**
   `plan/epics/E5_design-reassessed-other-models-voice.md` gained decision rows D12 and D13 and one dated line
   under its ledger amendments. No existing row was edited.
3. **Write** `progress/phases/W100.0/artifacts/act-log.md` (this phase declares no repo, so no patch).
4. **At enact, after the human gate approves the spec,** register the five rows, each scope cut from its cell of
   section 4 by a script and passed as one argument:

   ```
   keel-state.ps1 add-phase -Phase W100.1 -Scope '<section 4 scope of W100.1>' -Actor agent -RunOrder 1 -Repos keel
   keel-state.ps1 add-phase -Phase W100.2 -Scope '<section 4 scope of W100.2>' -Actor agent -RunOrder 2
   keel-state.ps1 add-phase -Phase W100.3 -Scope '<section 4 scope of W100.3>' -Actor agent -RunOrder 3 -Repos keel
   keel-state.ps1 add-phase -Phase W100.4 -Scope '<section 4 scope of W100.4>' -Actor agent -RunOrder 4 -Repos keel
   keel-state.ps1 add-phase -Phase W100.5 -Scope '<section 4 scope of W100.5>' -Actor agent -RunOrder 5 -Needs W110
   ```

   No `-Due`; the owner is the planner by default. Write `enact-record.md` (`Reversible: partial`,
   `Observable: yes`).
5. **At record,** write `delivery-record.md`, answering C8's second half; append it to the spec's section 5, as
   the record gate still requires until W100.3 changes it; write the one next prompt,
   `plan/prompts/W100.1-prompt.md`, and register it with
   `revise-phase -Phase W100.1 -PromptPath plan/prompts/W100.1-prompt.md`.
6. **Then** repair line endings if a byte count shows any owed, rebuild `reference/INDEX.md`, commit by path and
   push `main`, since this project shares its progress and an approved plan is pushed at once.

## What is not changed

No plugin file, no script, no charter row. In the epic, nothing but the three appended lines of change 2.

## Risks

- A scope cell holding an apostrophe would break the quoting in change 4. After the last edit of the draft,
  `grep -E '^\| \*\*W100\.[1-5]\*\*' <draft> | cut -d'|' -f3 | grep -n "'"` printed nothing and exited 1, over five
  cells.
- The spec plans checks against records that W100.1 and W100.2 write. Those checks carry the word unmeasured
  with that reason, and each of those phases' delivery records must say whether the phases after it still hold.
- The spec's checks on the eleven reports name a script in this machine's scratch folder (`verdicts.py`). A
  session on another machine reads the same listing by eye; the check says what the listing must show.
- No second review round was run on revision 2. The round shares its budget of three with the verify and human
  loops, one is used, and the fresh verifier reads the whole spec against the eight fixed checks next.
