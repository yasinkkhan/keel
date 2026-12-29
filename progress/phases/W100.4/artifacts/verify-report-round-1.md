# Verify report — W100.4

Round 1, 2026-12-28. Run from the project folder (a working copy on `main` at `7182264`, `plugins/` at
`e939c97`), reading the worktree `%USERPROFILE%\.keel\projects\keel\phases\W100.4\scratch\keel` (branch
`w100.4-build`, HEAD `e939c97`, 28 paths staged, none committed, no unstaged difference). Below, "scratch"
is `%USERPROFILE%\.keel\projects\keel\phases\W100.4\scratch` and "the record" is
`record/W100/W100.2-layout.md`. The brief's slot for what a previous round confirmed arrived filled
("first round, nothing carried forward"), not missing. The checks file handed to me
(`scratch\verifier-checks.md`) was compared with the spec by `diff`: lines 546 to 642, 448 to 471, 524 to
527 and the D19 and D20 rows each differ in nothing (exit 0 four times).

Positive control: `python scratch\rows.py record/W100/W100.2-layout.md <worktree>` printed as its last line `map rows read: 152  naming a heading: 137  found once: 137`, exit 0; the same command with the project folder as the tree printed seven `ROW ... counts NO FILE` lines (rows 7 and 8 of `keel-project-context/SKILL.md`, 4 and 8 of `keel-dashboard/SKILL.md`, 12, 13 and 14 of `keel-plan-workstream/SKILL.md`), then `map rows read: 152  naming a heading: 137  found once: 130`, exit 1. Second control, for the absence claims below: `grep -rn -E 'amend\.md' plugins --include=*.md` in the worktree printed line 309 of `keel-plan-workstream/SKILL.md`, where the same command for `rationale\.md` printed nothing (exit 1). Third: `blocks.py` with `. --commit e939c97` printed `count=0` four times and its control line `count=1`.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W100.4-C1 | PASS | run-by: agent | `git ls-files` of `*.md` under the eight skill folders in the worktree lists 20 paths, the 20 that section 3.2 of the record lists there; a `find` over the same folders gives the same 20 (`diff` exit 0); `git ls-tree -r e939c97` gives 15. `wc -c` of each against its budget: project-context 5995/6000, documentation.md 10198/10200, dashboard 11581/11600, server-sessions.md 9796/9800, documents 5257/5300, tracker 6271/6300, close-workstream 25689/25700 (D19), plan-epic 10397/10400, EPIC_TEMPLATE 5344/5400, FIXED_CHECKS_PLANNING_WORKSTREAM 1021/1050, plan-project 15784/15800, PROJECT_CHARTER_TEMPLATE 8681/8700, plan-workstream 21481/21700, amend.md 2935/3200, meeting.md 4527/4700, rationale.md 8936/10000, FIXED_CHECKS_PLAN 3621/4000, FIXED_CHECKS_REPLAN 1522/1550, PHASE_PROMPT_TEMPLATE 3709/5000, SPEC_TEMPLATE 6498/8000. Blob sizes in the index (`git cat-file -s`) equal `wc -c` for all 20. 6498 < 9696 and 3709 < 5523. Four bodies: 4071 + 36507 + 30609 + 21481 = 92668, at or under 94238; each of the three at or under 4600, 36900, 31000. Contrast at `e939c97`: 4399 + 36829 + 30985 + 43405 = 115618. |
| W100.4-C2 | PASS | run-by: agent | Clause 1: `rows.py` on the worktree, 137 of 137 rows found once, exit 0, each of the fifteen per-file lines equal to the one in `plan.md`; control above. Clause 2, my own loop (`grep -E '^#{1,6} '` of each built file against `git show e939c97:<file>`): the 15 existing files give 10/10, 9/9, 9/9, 9/9, 17/17, 9/9, 9/9, 1/1, 13/13, 12/12, 15/14, 1/1, 1/1, 10/10, 12/12 with an empty `diff` for every file but `keel-plan-workstream/SKILL.md`, whose only difference is the one line the plan names (`### The judgement amend mode exists for`, absent); the 5 new files hold 2, 2, 2, 1 and 4 heading lines, the ones the plan's table names; totals 137 at the base and 147 built; no heading line occurs twice in any of the 20 files. |
| W100.4-C3 | FAIL | run-by: agent | The record holds 33 questions and 190 items for the fifteen files (counted with `awk` over lines 567 to 1041: 88 for reader A's files, 44 for B's, 58 for C's). Readers B and C: every one of their 102 items is stated in their answers. Reader A: 82 of 88 stated; 2 items of `keel-plan-workstream/SKILL.md` question 5 are not given at all and 4 are given in part. Not given, both marked "(after the layout: in `keel-plan-workstream/references/meeting.md`)": "the sources are listed before the helper runs" and "every cell acted on is re-taken, each change is put to the operator with contradictions first, and the meeting is cited by date and timestamp". Reader A wrote that it did not open `meeting.md` ("no meeting is in play"); `grep -o -iE` in `reader-a-answers.md` counts 0 for `timestamp`, `contradictions`, `sources`, `quarantine store`, `grain`, `finer`, `count is over`, `own sentences`, against 10 for `meeting` (control). In part: the third meeting item (only "neither enters a tracked folder", not where they stay); the description item (no "never a session entry point": `grep -n -i -E 'entry point'` prints nothing for reader A and 6 lines for B, 1 for C); the two items of `### The check set covers what the row demands` (no "from the row's own sentences", no "the count is over demands", no grain or finer reading). By the plan's rule an item the reader did not give fails the check. What I observed directly: every one of these texts is in the built files (`meeting.md` is the base section with 0 changed lines and holds `timestamp` 1, `sources` 1, `contradict` 4; the description and the four rules about the table are in the built `keel-plan-workstream/SKILL.md`), so no obligation was dropped by the build in these six; the reading did not show it. The two extra readings both hold: built `SPEC_TEMPLATE.md` counts 1 and 0 for the two phrases (0 and 1 at `e939c97`), and reader A's item 40 holds the record's item for `#### Delivered`; `grep -n -i -E 'hand-back'` on the built close-out file prints line 191, under the heading at line 188 and above the next at 195 (line 196 at the base). |
| W100.4-C4 | PASS | run-by: agent | `grep -m1 '^description:' <file> \| wc -c` over the eleven `SKILL.md` files in the worktree: 568, 882, 553, 599, 625, 618, 643, 559, 753, 718, 636, sum 7154, at or under 7388; at `e939c97` 11083. Each file holds one `description:` line. Read: all five stage descriptions say "Dispatched by keel-orchestrator only" and "never a session entry point". The twenty phrase counts are each 1; the ten phrases of the last three skills each count 0 in `keel-tracker`'s line. Each of the three lines of the first build's bodies states its item at lines 684, 937 and 1025 of the record. |
| W100.4-C5 | PASS | run-by: agent | No session was started by me. Read from the seven saved streams with `probe-read.py`, `initkeys.py` and my own reader (`scratch\verify-1\myread.py`), names and figures only. `check-1`, `check-2`, `check-3`: `permissionMode: dontAsk`, the three keel plugins under the worktree at versions 0.5.0, 0.10.0 and 0.95.0 (the build's), one tool call each, `Skill(keel-workflow:using-keel)`, 0 tool results marked as errors. `control-1`, `control-2`, `control-3`: the same, plugins under the project folder at 0.4.10, 0.9.0, 0.94.0, first call `Skill(keel-workflow:using-keel)`. `initkeys.py` on `check-1` against the project folder and on `control-1` against the worktree printed `NO` three times each. Each request string occurs in its stream (2 or 3 times). Cost, each stream's `total_cost_usd`: 0.378424 + 0.2027111 + 0.1762832 + 0.1751189 + 0.1597908 + 0.1599788 + 0.0859219 = 1.3382287 over all seven, at or under 2. The three departures are judged under "Anything else I noticed"; none changes what the spec's sentence asks. |
| W100.4-C6 | PASS | run-by: agent | `python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py progress/phases/W100.4/artifacts/plan.md <worktree>` printed `blocks found in the plan: 4`, then `count=1` for S0176, S0177, S0180 (`keel-plan-workstream/SKILL.md`, 396, 270 and 461 bytes) and S0179 (`FIXED_CHECKS_PLAN.md`, 369 bytes), then `control: a sentence known to stand in keel-run-phase/SKILL.md: count=1`, exit 0. With `. --commit e939c97`: `count=0` four times, control `count=1`, exit 0. Read in place: the three rules are the last three of the list under `### Checks that can fail`, and the fourth block ends check C3. |
| W100.4-C7 | INCONCLUSIVE | run-by: — | Declared `post-enact` by the spec: "It cannot be decided earlier for the reason W100.3-C9 gives." Its control re-taken today: `keel-state.ps1 signals` (exit 0) read by `verdicts.py` printed `final=none` for S0176, S0177, S0179, S0180 and S0202 and `final=PROMOTED` for S0174 and S0175. Answered in the delivery record. |
| W100.4-C8 | PASS | run-by: agent | Every figure of the entry `## marketplace 0.107.0 - 2026-12-28`, each taken in the worktree with `wc -c` and at `e939c97` with `git cat-file -s`: 43,405 (plan-workstream at the base) and 21,481; 11,083 and 7,154 (descriptions); 92,668 (four bodies); 102,455 down from 150,373 (the eight bodies, summed by a loop); 6,498 down from 9,698 and 3,709 down from 5,523 (templates); 25,689 down from 26,872; 5,995 down from 16,806; 11,581 down from 21,549; versions 0.95.0, 0.5.0, 0.10.0 and 0.107.0 in the three `plugin.json` files and `marketplace.json`; "three new files" (3 listed); "ten pointers" (9 changed lines in `rationale.md`, 1 pointer over 2 lines in `shared-progress.md`); "four templates are unchanged" (none of the four is in the diff); "ten of them where a spec holds more than ten" (in block 4). All equal. One statement of the entry that is not a figure is false: see "Anything else I noticed", item 1. |
| W100.4-C9 | INCONCLUSIVE | run-by: — | Declared `post-enact` by the spec: "It cannot be decided earlier because both follow the push." Nothing is pushed, tagged or released; answered in the delivery record. |
| W100.4-C10 | PASS | run-by: agent | `git diff --cached --name-only e939c97 -- plugins` in the worktree: 24 paths, 0 ending `.ps1` (control: `git ls-files plugins` holds 5 `.ps1`). The 24 are the eleven rebuilt files, the three bodies, the five new files, the two repaired reference files and the three `plugin.json`, as the SUPERSEDED line's replacement says, and no other. `--numstat` over the nine files of W100.3 prints three lines, each `1 1`, and the six changed lines all begin `description:`. The claim re-taken: by `awk` over section 1 of the record, the four unchanged files hold 10, 2, 13 and 2 map rows, every one marked keep, and none of the four is in the diff. |
| W100.4-C11 | PASS | run-by: agent | `git status --short -- plugins` in the project folder printed nothing, exit 0, at the start and at the end of this run; in the worktree it lists 24 lines. `git diff --name-only e939c97 HEAD -- plugins scripts .claude-plugin CHANGELOG.md README.md ARCHITECTURE.html` in the project folder: 0 paths. |
| W100.4-C12 | PASS | run-by: agent | Run in the worktree with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File`: `check-suite-docs.ps1` exit 0, last line `clean`; `test-history-ids.ps1` exit 0, `117 case(s), 0 failure(s)`; `test-plugins-gate.ps1` exit 0, `220 case(s), working tree 0 failure(s)`; `check-suite-docs.ps1 -CommitGate` exit 0, `staged: 28 path(s) staged, 24 of them under plugins/`, `version bump: HEAD's marketplace version 0.106.0 is tagged v0.106.0 (released), so each changed plugin owes a bump`, last line `clean`. After the four runs the worktree still shows 28 status lines, no unstaged difference and no untracked file. Case counts equal the baselines in my brief. |

## Overall
FAIL — W100.4-C3 fails on reader A's answers (two items not given, four given in part), and the changelog entry holds one false sentence; C7 and C9 are INCONCLUSIVE by declaration; the other nine checks pass.

## Anything else I noticed

1. **A false statement in the changelog entry (belongs nearest W100.4-C8; no row covers it; I count it
   against the verdict as well).** The entry says: "**Three new files under
   `keel-plan-workstream/references/`**, each read when a line in the body says so: `amend.md` ...,
   `meeting.md` ..., and `rationale.md`". No line of the built `keel-plan-workstream/SKILL.md` names
   `rationale.md`: `grep -n -i -E 'rationale'` on it prints one line, 147, which is about another thing,
   and `grep -rn -E 'rationale\.md' plugins` in the worktree prints nothing at all (control above). The
   record's section 3.2 gives that file's reader as "nobody while a phase runs", so the build follows
   the layout and the sentence is what is wrong. A repair of the entry moves no figure I checked, but
   C12's `check-suite-docs.ps1` runs would be owed again.

2. **W100.4-C3 fails in the reading, not in the built text, as far as these six items go.** Reader A was
   a planning session and then a re-plan with no meeting, so it followed the body's line to `amend.md`
   and not the one to `meeting.md`; three items of the record sit in that file. The other three partial
   items are a non-exhaustive answer. A repair that leaves the build alone and re-runs a reader for
   `keel-plan-workstream/SKILL.md` (told the change comes from a meeting) is another verify round.

3. **The three departures of the routing check.** (a) `control-1b`, the extra session under another
   model on the released tree, made no `Skill` call (one `Bash` call, refused). It is outside the three
   and three the spec names, its cost is in the sum, and it says routing under that model is not shown
   for the released descriptions or for the rebuilt ones. (b) `control-1` ran under a cap of 0.28 and
   the other five under 0.05; all six of the spec's sessions ended `error_max_budget_usd`, and every
   session cost more than its cap (0.378424 against 0.28; 0.0859 to 0.1763 against 0.05), so the cap
   does not bound a session. The check reads only the first skill loaded, which the cap difference
   does not touch. (c) `check-1` ended before the skill's text reached the stream (3 rows, no tool
   result), so for it "loads" is the `Skill` call naming `using-keel`, and the tree is shown by the
   plugin paths and versions in the stream's first row, not by the loaded text. One session for each
   request is the sample. Not verified by me: the log's sentence that the seven other plugins listed
   are not installed plugins of the user settings, which would need a file I was told not to print.

4. **The five drafts in `resolutions.md`.** No line names a person or credits a decision, wish,
   proposal, agreement or statement to anyone. Sentences with no source in the built files, the
   changelog entry or the spec, and missing from each draft's `Proposed lines: none`:
   - S0176: "This is a rule in prose for the session that plans: nothing refuses a spec whose check
     names HEAD." (`grep -n -i -E 'nothing refuses|refuses a spec'` over the spec prints nothing; the
     changelog's "nothing refuses" sentence is about reading a file.)
   - S0177: "This is a rule in prose for the session that plans: nothing refuses a spec whose check
     searches its own document." (The same.)
   - S0202: "Every section of the eleven skills and their templates was weighed against the session
     that reads it and the occasion it is read on, and the skills were rebuilt from that". Its source
     is section 4 of the record, which is none of the three places the draft names.
   Every other sentence of the five I found in the built rule text, the changelog entry, or decision D6
   of the spec. The issue numbers in the drafts' headings are not part of the published text and were
   not checked.

5. **Two map rows marked keep differ, both accounted for.** My own section-by-section comparison
   (`scratch\verify-1\sections.py`): of the rows marked keep in the fifteen files, the section is
   byte-identical for all but two: `## Step 9` of the close-out skill (5861 to 5855 bytes, the one
   sentence of decision D20) and the one heading of `FIXED_CHECKS_PLAN.md` (2269 to 2638 bytes, exactly
   the 369-byte block the record adds to check C3). The seven moved sections against their text in the
   new files (`scratch\verify-1\moved.py`): 0 changed lines in four, and in the other three only the
   six edits `plan.md` lists. Each sentence of the new rationale file not found in the base body is an
   added opening line, a bold rule opener, or one of the two listed edits.

6. **The two instruments that decide no check.** `pointers.py` on the worktree: `files read: 38`,
   `quoted-heading pointers: in a heading=83  in a line only=3  MISSING=0`, `paths named: file there=135
   NOFILE=0`, exit 0; on the project folder `files read: 33`, `in a heading=86  in a line only=3
   MISSING=0`, `file there=132  NOFILE=0`, exit 0. `quoted.py . <worktree>`: `files read: 38  quoted
   phrases: 309  open a heading at the base: 85  still open one: 85  GONE=0`, exit 0.

7. **Files changed against `plan.md`.** The 28 staged paths are the 28 of the plan's "Changes" (11 + 3 +
   5 + 2 + 7), none more and none fewer, and `changes-keel.patch` is byte-identical to today's `git diff
   --cached e939c97` (`cmp` exit 0, 199241 bytes). In the project folder the spec gained 12 lines and
   lost none since `e939c97`. One figure differs between records: the spec's C1 and the record give
   `SPEC_TEMPLATE.md` as 9,696 bytes, measured before the first build; at `e939c97` it is 9,698, which
   is what `plan.md` and the changelog entry state. It moves no check.

8. **Text a shortened template no longer states, each still stated elsewhere.** The spec template's
   Decisions comment no longer says that a row ruling out an option is put to the operator first (it is
   in `## Step 3` of the skill body) nor that rows written before the label existed stay valid (still in
   the two unchanged templates); the prompt template's delivery-record section now points at gate 8 of
   `keel-run-phase` for the form of the `Docs impact` answer, which that file holds. Neither is an
   item of the record.
