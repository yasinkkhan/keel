# W104.0 - plan

Plan W104, "A read-only local web dashboard of every project's plan and what needs attention, read
through the state tool", with the planning procedure as the gates' guide. The brief is epic E4
(`plan/epics/E4_local-web-dashboard.md`, decisions D1 to D11 and its open questions for W104) and
W103.1's investigation. The operator answered the one question this phase put (investigation, Q1,
2026-12-09T22:02:30-05:00): `.js` and `.css` stay without a line-ending pin.

**Revision 2, after plan review round 1** (16 findings). Answered in the draft: scope cells reworded
to hold no apostrophe (1); W104.1-C8 now counts each of the three phrases, with its measured zero and
a control (2); W104.1-C3 counts calls outside comments and fixes the `-Kind` form, 53 against 0 (3);
every section 5 check carries a control form, and the shared reason for "unmeasured at W104.0" is
stated once at the head of section 5 (4); the GitHub halves of W104.1-C10 and W104.2-C10 are declared
`post-enact` (5); E4 D2's next marking is W104.3 R9 and C9 (6); the quarantine folder is W104.2 R5
under C4 and is re-checked at W104.3-C11 (7); E4 D8's "never parsed as HTML" is D13, W104.2-C13 and
W104.3-C10 (8); the menu count, the phase short name and the lane blocks are now asserted (9);
W104.1-C4 compares the report's unfinished set with the stored state's (10); the P3 search is re-run
at W104.3-C11 (11); W104.1 rebuilds the inventories (12); keel's `status` time was split by
`time-probe.ps1` (`ls-remote` about 0.5 s of about 8.7 s), D3 reworded, the report now carries the
stored state so the page makes one call per change, and W104.1-C11 times the report (13); section 1
cites `Say`'s parameter block and the verb-list control (14); section 1's `ls-remote` and plugin
listing items are re-taken as their commands print (15). Finding 16 (the repository is public, and
the records carry the operator's name and a quoted exchange): project records under `plan/` and
`progress/` have been pushed with the same labels for every earlier plan, the epic included, and
text leaving the project is defined as signals, cards, outbound drafts and pull requests, not these
records; it is shown at the human gate rather than put as a separate question.

**Revision 3, after plan review round 2** (13 findings; the reviewer's measurements were re-taken
before use and each held: `a.css` keeps 1 CRLF pair, three suites print 0 for `grep -o -i -w
'status'`, the history pattern finds `w104` in the old marker, and `CONTRIBUTING.md` and
`suites.yml` hold no suite count). Answered in the draft: section 1 states the `.js` and `.css`
counts separately (1); W104.1-C10 asks each suite for a named row or "none", with the per-suite
counts written in (2); D9 and both GitHub halves now agree that the GitHub run is answered in the
delivery record and a failed run is repaired by a phase the next phase needs (3); the marker is now
`<b id="dashprobe">x</b>`, measured to match nothing under the history pattern (4); W104.1-C2 asserts
each entry's ids, with a control (5); the arm's early exit is in section 1, R14 and C1 (6); D2 has the
report carry the change path and each phase's folder from the wrapper's own path functions, D10 and
D11 read them, and W104.1-C12 checks them (7); W104.3 R14 and C12 refuse a document request naming a
path (8); D11 keeps the remote lines on the page until the next reading, and W104.2-C8 demands at
least the automatic readings and shows the kept line (9); E4 D10's two missing lessons are carried in
D9 and W104.1-C11 now records timings in the delivery record only, conforming the draft to that epic
decision (11); W104.2-C2 checks a new key per start and the key after `#` (12); W104.2-C10 names the
four count lines and the ordinal by number (13). Finding 10 (the 2-second check of progress files
misses a commit, which clears the "not committed" warning, and a date passing, which raises OVERDUE
and CHASE) touches E4 D1, which the operator decided; it is put to them before the plan verdict.

**Question put to the operator at this gate (Q2), and the answer.** Put in prose on 2026-12-09, as
"When should the page re-read a project?", stake "This decides how out of date the 'needs you' list
can get", after a recap of E4 D1 (the 2-second check of progress files) and E4 D4 (the GitHub reading
at most once a minute and on a button) and the lines they miss. Options: A (recommended), make the
once-a-minute reading a whole fresh report so every line is at most about a minute old, no extra
calls, about 9 s per reading on keel (plain `status`, measured; the report itself unmeasured); B, A
plus a re-read when the project's git files or the date change (which git file a commit always
touches unmeasured); C, D1 as written. Nothing irreversible. Answer, given 2026-12-10T05:28-05:00 by
Yasin Khan (p-3f0f): "A, proceed with recommendation". Recorded as E4 D12 (appended, amending D1,
which stays), carried into the draft's D11 and W104.2-C8.

The spec as it will be written is drafted in full at
`%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\W104-spec-draft.md`; the implement gate
copies it, with any repairs this review asks for, to the path below.

## Checks (fixed, copied from `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`)

- **W104.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W104.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W104.0-C3** - Each check in the spec's section 5 is numbered `W104.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W104.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W104.0-C5** - Every Decision row opens with a who-decided label.
- **W104.0-C6** - The workstream claims at least one goal, and each claimed goal exists.
- **W104.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W104.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Changes

1. **Create** `plan/workstreams/W104_read-only-local-web-dashboard.md`, from the draft: section 1
   (measured at `9410ff1`, with Not read), section 2 (scope), section 3 (D1 to D13, each opening with a
   who-decided label; D6 decided by the operator at Q1, the rest proposed by the planning session),
   section 4 (four rows, W104.1 to W104.4, run order numeric, next runnable W104.1), section 5 (each
   phase's requirement table and checks: W104.1-C1 to C12, W104.2-C1 to C13, W104.3-C1 to C12,
   W104.4-C1 to C4), sections 6 to 9. LF line endings (`*.md` is pinned `lf`).
1a. **Append** E4 D12 to `plan/epics/E4_local-web-dashboard.md`'s Decisions, below D11: the
   operator's answer to Q2, amending D1, which stays as written (made at this gate, 2026-12-10, one
   line added, LF kept: 0 CRLF pairs after).
2. **Write** `progress/phases/W104.0/artifacts/act-log.md` at implement (the planning phase declares no
   repos, so no patch).
3. **At enact, after the human gate approves the spec**, register the four rows, scope cells verbatim
   from section 4, in single quotes:

   ```
   keel-state.ps1 add-phase -Phase W104.1 -Scope '<section 4 scope of W104.1>' -Actor agent -RunOrder 1 -Repos keel
   keel-state.ps1 add-phase -Phase W104.2 -Scope '<section 4 scope of W104.2>' -Actor agent -RunOrder 2 -Repos keel
   keel-state.ps1 add-phase -Phase W104.3 -Scope '<section 4 scope of W104.3>' -Actor agent -RunOrder 3 -Repos keel
   keel-state.ps1 add-phase -Phase W104.4 -Scope '<section 4 scope of W104.4>' -Actor self -RunOrder 4
   ```

   No `-Needs` (W104 needs no other open workstream; E4 D6), no `-Due`, no `-Owner` (the planner,
   p-3f0f, owns them by default), no `-PromptPath` yet. Write
   `progress/phases/W104.0/artifacts/enact-record.md` with `Reversible: partial` and `Observable: yes`
   and the commands as run, then `tree` to show the rows.
4. **At record**, write `progress/phases/W104.0/artifacts/delivery-record.md`, answering C8's
   post-enact half from `tree` and `status`; append it to the spec's section 5, below W104.4's block;
   write the next runnable phase's prompt, `plan/prompts/W104.1-prompt.md`, from the phase prompt
   template, and register it with `revise-phase -Phase W104.1 -PromptPath
   plan/prompts/W104.1-prompt.md`; write no prompt for W104.2 to W104.4.
5. **Then**, in the order write, repair, rebuild, commit: count CRLF pairs in each new `.md` and repair
   any (`plan/` and `progress/` are LF-pinned by `*.md`), rebuild `reference/INDEX.md`, run the commit
   check's private-names and user-path sections (`scripts/check-suite-docs.ps1 -PrivateNamesOnly`,
   then `-UserPathsOnly`) over the staged files, commit the spec, the epic, the prompt, the progress
   files and the index together, and push `main` at once (a project that shares its progress pushes an approved
   plan at once).

## What is not changed

No plugin file, no script, no charter, and no existing epic decision: E4 gains only the appended D12
(change 1a). The epic's ledger already names W104; its open questions for W104 move into the spec's
checks (W104.2-C6, C7) and open questions.

## Risks

- A scope cell carries backticks and `<` `>`; passed in single quotes from Git Bash it reaches the
  wrapper as written, and `tree` after the enact shows it. A cell holding an apostrophe would break
  the quoting: the four cells, extracted to scratch `scopes.txt`, give `grep -n -o -E
  "[A-Za-z]*'[A-Za-z]*"` exit 1 with nothing printed, while `printf "a'b\n" | grep -c "'"` prints 1.
- Section 18 of the commit check refuses record ids in product files; every file changed here is
  under the records paths.
- Sections 16 and 25 refuse private names and user-folder paths in every tracked file, records
  included: the artifacts and the spec name other projects by number and write paths from
  `%USERPROFILE%`.
