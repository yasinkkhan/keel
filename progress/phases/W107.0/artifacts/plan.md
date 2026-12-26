# W107.0 - plan

Plan W107, "The dashboard's last items are built together, then the whole dashboard is used", with the planning
procedure as the gates' guide. The brief is epic E4 (`plan/epics/E4_local-web-dashboard.md`: the W107 done-means as
amended, D1 to D23, the W107 rows of section 9) and this phase's `grounding.md` and `investigation.md`. The operator
answered three questions and gave one standing instruction (`investigation.md`).

The spec as it will be written is drafted in full at
`%USERPROFILE%\.keel\projects\keel\phases\W107.0\scratch\W107-spec-draft.md`; the implement gate copies it, with any
repair the review asks for.

**Revision 2, after plan review round 1 (10 findings).** All 10 are answered in the draft. The paid row runs under the
operator's own profile, on Haiku, within the 0.50 dollars W106 D15 set (D14), where the first draft had a scratch profile
and 2 dollars; reopening refuses what W106 refuses; the bound on what the server writes and starts names what it does
already; "started by hand" replaces a wider claim; each new-project session has a folder of its own (D5); what each kind of
session is told has a check (C14); use at the same time is read from message times, not from a record's first and last;
and the condition E4 D13 set, an installed copy, is no longer dropped in silence but put to the operator as D15.

**Revision 3, after verify round 1 (FAIL on one contradiction outside the rows; C1 to C7 passed; 4 notes).** The spec
offered a session with no phase where this machine is registered as no one, against E4 D2, which offers no Start there. It
now follows D2, with the reason shown. The 4 notes are answered too: the item called "the fifth" was the fourth in its own
list; the dashboard has three suites, not two; a hand-over's lettered phase id counts in D7; and the absence of
`prefers-color-scheme` has a control.

## Checks (fixed, copied from `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`)

- **W107.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W107.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W107.0-C3** - Each check in the spec's section 5 is numbered `W107.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W107.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W107.0-C5** - Every Decision row opens with a who-decided label.
- **W107.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W107.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W107.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Changes

1. **Create** `plan/workstreams/W107_the-dashboards-last-items.md` from the draft: one build phase, W107.1, and one
   phase of use, W107.2. LF line endings.
2. **Already made at gate 2, on the operator's answers:** E4 D21, D22 and D23 with a dated note under its section 9, and
   charter C6. No existing row was edited.
3. **Write** `progress/phases/W107.0/artifacts/act-log.md` (this phase declares no repo, so no patch).
4. **At enact, after the human gate approves the spec,** register the two rows, each scope verbatim from section 4 in
   single quotes:

   ```
   keel-state.ps1 add-phase -Phase W107.1 -Scope '<section 4 scope of W107.1>' -Actor agent -RunOrder 1 -Repos keel
   keel-state.ps1 add-phase -Phase W107.2 -Scope '<section 4 scope of W107.2>' -Actor self -RunOrder 2
   ```

   No `-Needs`: W107 already needs W106, which is delivered. No `-Due`; the owner is the planner by default. Write
   `enact-record.md` (`Reversible: partial`, `Observable: yes`).
5. **At record,** write `delivery-record.md`, answering C8's second half; append it to the spec's section 5; write the
   one next prompt, `plan/prompts/W107.1-prompt.md`, and register it with
   `revise-phase -Phase W107.1 -PromptPath plan/prompts/W107.1-prompt.md`.
6. **Then** repair line endings if a byte count shows any owed, rebuild `reference/INDEX.md`, commit by path and push
   `main`.

## What is not changed

No plugin file, no script, no existing charter or epic row.

## Risks

- A scope cell with an apostrophe would break the quoting in change 4; the cells are searched for one after the last edit.
