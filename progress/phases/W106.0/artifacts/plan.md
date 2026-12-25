# W106.0 - plan

Plan W106, "Phase sessions are started, answered and reopened from the dashboard", with the planning
procedure as the gates' guide. The brief is epic E4 (`plan/epics/E4_local-web-dashboard.md`: W106's done-means,
D1 to D20, section 7's questions for W106 and the W106 rows of section 9) and this phase's `grounding.md` and
`investigation.md`. The operator answered both questions this phase put: a second session in one project
starts after a warning (Q1, E4 D19), and Start covers whatever is next, close-outs included (Q2, E4 D20).

The spec as it will be written is drafted in full at
`%USERPROFILE%\.keel\projects\keel\phases\W106.0\scratch\W106-spec-draft.md`; the implement gate copies it,
with any repair the review asks for.

**Revision 2, after plan review round 1 (14 findings).** All 14 are answered in the draft: the added instruction,
denied servers, transcript reads, the mode switch and the four panel items have requirement rows and checks;
W106.1 gives each item's startability and the list of page sessions; models are asked for lazily, so the page suite
starts no Claude Code; the transcript's end, the ask and the withdrawal follow new measurements; the `-Live` rows
name their profile and clean-up; "default" became "my settings"; W106.3-C6 is decided by reading; section 1's
two-process claim was measured again; and Start on unowned items, which went past the operator's answer, is gone.
One was not taken as proposed: the instruction is not passed on a resume, where a probe shows it is not seen.
Measuring a stop in the middle of a turn, which the first draft left to W106.1, turned over D14: a session goes on without its server, so the server
ties each one to itself (D14, W106.1-C17).

**Revision 3, after verify round 1 (INCONCLUSIVE by C8's declaration, no failed check, 7 notes).** All 7 are
answered in the spec: an interrupted turn is a waiting one after a restart; the settings line holds which first
message was sent; Continue (a new session) and Reopen (an old one by id) are told apart; the behaviours no check
decided have one; an earlier conversation follows the branch the session goes on from; W106.1 corrects `SKILL.md`
as it changes what it says; and the smaller wording points are fixed.

**Revision 4, after verify round 2 (INCONCLUSIVE by C8's declaration, no failed check, 4 notes).** All 4 are
answered: how the branch a session goes on from is known was read in a transcript and gets a paid row; the
control beside Reopen is the item's own, Start or Continue; the reading of editor sessions' files is kept in an
output; and the search for "read-only" ignores case.

## Checks (fixed, copied from `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`)

- **W106.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W106.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W106.0-C3** - Each check in the spec's section 5 is numbered `W106.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W106.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W106.0-C5** - Every Decision row opens with a who-decided label.
- **W106.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W106.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W106.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Changes

1. **Create** `plan/workstreams/W106_sessions-from-the-page.md` from the draft: three build phases, W106.1 (the
   runner on the server), W106.2 (the page) and W106.3 (reopening, images, the release). LF line endings.
2. **Already made at gate 2, on the operator's answers:** in E4, D19 and D20 appended, and the answers noted
   under two of its section 7 questions. No existing row was edited. Nothing more is written to E4 at implement.
3. **Write** `progress/phases/W106.0/artifacts/act-log.md` (this phase declares no repo, so no patch).
4. **At enact, after the human gate approves the spec,** register the three rows, each scope verbatim from
   section 4 in single quotes:

   ```
   keel-state.ps1 add-phase -Phase W106.1 -Scope '<section 4 scope of W106.1>' -Actor agent -RunOrder 1 -Repos keel
   keel-state.ps1 add-phase -Phase W106.2 -Scope '<section 4 scope of W106.2>' -Actor agent -RunOrder 2 -Repos keel
   keel-state.ps1 add-phase -Phase W106.3 -Scope '<section 4 scope of W106.3>' -Actor agent -RunOrder 3 -Repos keel
   ```

   No `-Needs`: W106 already needs W104, which is delivered, and E4 D6 names no other. No `-Due`; the owner is
   the planner by default. Write `enact-record.md` (`Reversible: partial`, `Observable: yes`).
5. **At record,** write `delivery-record.md`, answering C8's second half from `tree` and `status`; append it to
   the spec's section 5; write the one next prompt, `plan/prompts/W106.1-prompt.md`, and register it with
   `revise-phase -Phase W106.1 -PromptPath plan/prompts/W106.1-prompt.md`.
6. **Then** repair line endings if a byte count shows any owed, rebuild `reference/INDEX.md`, commit by path and
   push `main`.

## What is not changed

No plugin file, no script, no charter line, no existing epic row.

## Risks

- A scope cell with an apostrophe would break the quoting in change 4; the draft's cells are searched for one
  after the last edit.
- The probes cannot be run again to the same words, since a model answers them; what each printed is kept.
