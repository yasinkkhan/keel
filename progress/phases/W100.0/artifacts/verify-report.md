# Verify report - W100.0

Positive control: three, each run by this verifier at `acea803` with uncommitted work, from the project folder.
(1) Em dash search, `grep -c $'\xe2\x80\x94' <file>`: over `plugins/keel-workflow/skills/keel-orchestrator/SKILL.md`
it printed 101, exit 0; over the spec it printed 0, exit 1; over each of `act-log.md`, `grounding.md`,
`investigation.md` and `plan.md` it printed 0; over the added lines of `git diff -- plan/epics` it printed 0.
(2) Final verdicts, `keel-state.ps1 signals` (exit 0, 1,178 lines) read by `verdicts.py` with thirteen ids: it
printed `final=none` for the eleven reports and `final=PROMOTED` for S0175 and S0066, so the reader does find a
verdict line where one stands; an `awk` reading of the same listing, a second instrument, printed
`S0066 PROMOTED:` and `S0175 PROMOTED` and nothing for the eleven. (3) Apostrophes in the five scope cells:
`grep -E '^\| \*\*W100\.[1-5]\*\*' <spec>`, then `cut -d'|' -f3`, then `grep -n "'"` printed nothing, exit 1, over
5 cells; `grep -c "'" <spec>` printed 127, so the pattern finds an apostrophe in this file where one stands.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W100.0-C1 | PASS | run-by: agent | Heading reads "Measured 2026-12-27, at commit `acea803`"; `git rev-parse --short HEAD` printed `acea803` and `git status --short` lists no path under `plugins/` or `scripts/`. The list holds 18 items (awk between the heading and `Not read`, lines starting `- **`: 18). All 18 re-taken, each with the command or file it names; every figure, quotation and reading came back as written, and no stated absence was found present. The items and what I got are listed under "C1, item by item" below. One item (the skill loader's base directory) is another session's output and cannot be re-run; a different instrument agrees with it. |
| W100.0-C2 | PASS | run-by: agent | Section 4 has five rows, W100.1 to W100.5; each has a non-empty Scope cell and Actor `agent` (cut of fields 2,4,5,6 printed `W100.1 agent keel -`, `W100.2 agent - -`, `W100.3 agent keel -`, `W100.4 agent keel -`, `W100.5 agent - -`). Line 17 reads `<!-- keel:phases W100.1,W100.2,W100.3,W100.4,W100.5 run=W100.1,W100.2,W100.3,W100.4,W100.5 -->`: five ids, none repeated. Line 147 reads "**Run order: W100.1, W100.2, W100.3, W100.4, W100.5**, numeric order", the same sequence. |
| W100.0-C3 | PASS | run-by: agent | `grep -o -E '^- \*\*W100\.[1-5]-C[0-9]+\*\*' <spec>` counted per phase: 9, 8, 14, 12, 7, total 50; `sort` then `uniq -d` printed 0 lines (no id repeated); of the 50 list items in section 5, none fails the pattern `^- \*\*W100\.[1-5]-C[0-9]+\*\* - ` (inverse grep printed nothing, exit 1; the 50 matching lines are the control). I read all 50: each states the observation that decides it. Forms, by id, are listed under "C3, by id" below. Every check carries at least one; for four of them that rests on my reading a failing-case sentence as the broken-output form, named in the notes. |
| W100.0-C4 | PASS | run-by: agent | A script of mine (`verifier-forms.py` in the scratch folder) parsed the five requirement tables and the 50 checks; I read the tables against it. 34 numbered rows (R1-R6, R1-R7, R1-R8, R1-R8, R1-R6), each naming at least one check id that exists in its phase. Of the 50 checks, 42 are named by a row and the other 8 say "Bounds the phase" (W100.1-C8, C9; W100.2-C8; W100.3-C12, C14; W100.4-C10, C12; W100.5-C7); W100.3-C13 and W100.4-C11 are named by a row and say it too. No check is an orphan; no row names a check that does not exist. One further row, in W100.2's table, has `-` for a number and says it is **uncovered**: "whether each mark in the map is the right one". I pass the check on the 34 numbered rows and report that row in the notes: it is a judgement, not an observation, that it is a disclosure and not a requirement row. |
| W100.0-C5 | PASS | run-by: agent | A `grep -c -E` for table rows that open with a bold `D` and a number printed 11 over the spec. Field 5 of each row (the Reasoning cell) opens: D1, D5, D6, D7, D8 with `**Decided by the operator**`; D2, D9, D11 with `**Proposed by the planning session.**`; D3, D4, D10 with `**Proposed by the planning session**,`. Epic rows D12 and D13 each open `**Decided by the operator**`. Control: the same cut over all 13 epic rows printed 9 of the first label and 4 of the second, so the instrument tells the two apart. |
| W100.0-C6 | PASS | run-by: agent | Spec line 6 reads `**Goals:** G2, G3`. `CHARTER.md` section 4 holds rows `**G1**` to `**G7**`, G2 and G3 among them. `keel-state.ps1 tree` (exit 0) prints W100 with `-> G2,G3`. W100 is not a planning workstream, so the "none" case does not apply. |
| W100.0-C7 | PASS | run-by: agent | Spec line 152 reads "**The next runnable phase is W100.1.**"; W100.1 is first in the `run=` list on line 17 and in the "Run order" sentence on line 147. |
| W100.0-C8 | INCONCLUSIVE | run-by: agent | First half holds: `plan.md` Changes item 4 has five `add-phase` commands, W100.1 to W100.5, against five table rows, no id on one side only. Each has `-Actor agent`; `-RunOrder` 1 to 5 in the table's declared order; `-Repos keel` on W100.1, W100.3 and W100.4, whose Repos cells read `keel`, and no `-Repos` on W100.2 and W100.5, whose cells read `-`; no `-Due`, and every Due cell reads `-`; `-Needs W110` on W100.5 only, and the spec says "W100.5 needs W110 (D7)". The wrapper's parameter block declares `$Needs` "for 'add-phase' and 'revise-phase'" and accepts a workstream id. Each `-Scope` is a placeholder for the section 4 cell, to be cut by a script at enact, so the scope text itself is not compared here. Second half not run: the rows are registered only after the human gate, so there are no registered rows to compare; `tree` shows W100.0 alone under W100. |

## Overall
INCONCLUSIVE - seven checks pass on my own observations and W100.0-C8 can only be answered in its first half before the rows are registered.

## C1, item by item

The 18 items, in the spec's order, with what my run printed. Figures from `out.txt` are sums I took from its rows
`Skill load`, `Skill re-injection after compaction`, `Shell: keel-state.ps1` and `Shell: keel-state.ps1 AND suite
in one command`.

1. Six sessions, 2,412,423 bytes: W109.1 `investigation.md` lines 30-31 give 1,313,040, 576,599 and 522,784; they
   sum to 2,412,423; over six that is 402,070.5, written as 402,070.
2. Session by session: W96.0 141,517 / 0 / 33,947; W98.1 141,427 / 0 / 43,215; W104.3 240,102 / 211,230 / 82,979;
   W108.1 179,947 / 0 / 132,186; W104.5 353,798 / 243,584 / 105,006; W105.1 256,249 / 121,785 / 125,451;
   `compactions=` 0, 0, 2, 0, 2, 1. Lowest session total 175,464 (W96.0), highest 702,388 (W104.5).
3. Skill bodies alone: 462,891 / 3 = 154,297; 1,426,748 / 3 = 475,582.67, written 475,583.
4. State tool share: 362,643 / 3 = 120,881; 522,784 / 6 = 87,130.67, written 87,131.
5. `cleanupPeriodDays` is a key of the settings file and reads 90 (one key read); `transcript_exists=True` on all
   six `SESSION` lines of `out.txt`.
6. `gate_probe.py`, exit 0: the six lines of counts are exactly the spec's, with `unparsed 0` and `other 0` on each.
7. `wc -c plugins/*/skills/*/SKILL.md`: total 295,445 over 11 files, each of the eleven sizes as written. `wc -c` of
   the twelve files under `templates/` and the one under `references/`: total 84,283.
8. 7,064 + 97,944 + 40,064 = 145,072; with 43,405, 188,477.
9. Nine files: 145,072 + 7,755 + 11,425 + 4,373 + 10,525 + 5,143 + 9,668 = 193,961; 379,728 - 193,961 = 185,767.
10. Descriptions, in `ls` order: 872, 1520, 887, 901, 949, 940, 976, 844, 1136, 1094, 964; sum 11,083.
11. `headings.py`: `237  total over 24 files`; the nine files 7 + 24 + 18 + 7 + 13 + 6 + 6 + 7 + 12 = 100; the rest 137.
12. Same script: `73  total pointers, 11 distinct (target, heading) pairs`; 9 pairs for `keel-orchestrator`, two of
    them two spellings of one heading, so eight headings; 1 for `keel-plan-workstream`; 1 for `keel-run-phase`. In
    the four templates named: 2 + 4 + 2 + 4 = 12.
13. Verdicts as in the positive control above; marks `*` on ten and `<` on S0209 and on S0066. `git diff --stat
    016ae64 HEAD -- plugins/*/skills` (unquoted) lists nine files: eight under `keel-dashboard/` and `keel-state.ps1`.
    `grounding.md` holds the table, eleven rows.
14. `grep -c -F 'Then **append** the delivery record to the spec'` over the run-phase skill: 1, exit 0.
15. `git grep -o "SKILL\.md" -- scripts .githooks .github`, counted: `gen-suite-docs.ps1` 2, `test-history-ids.ps1` 2,
    `test-plugins-gate.ps1` 3.
16. `git ls-files '*.py'` piped to `wc -l`: 0; `git ls-files 'plugins/*/agents/*'`: 0; `Python 3.14.0`; control
    `git ls-files 'plugins/*/skills/*/SKILL.md'`: 11.
17. `git log --format=%h --diff-filter=A -- plugins`, last of 6 lines: `ac343d1`.
18. Not re-runnable. A script of mine that printed key names and booleans only found, in
    `%USERPROFILE%\.claude\plugins\known_marketplaces.json`, the keys `keel/source/path` and `keel/installLocation`
    both equal to the project folder.

## C3, by id

control = a positive control is stated; broken = what a broken or wrong run prints is stated; unmeasured = the
word, with a reason.

- W100.1: C1 control, broken. C2 broken. C3 broken, unmeasured. C4 broken, unmeasured. C5 broken, unmeasured.
  C6 control, broken. C7 broken, unmeasured. C8 control. C9 broken.
- W100.2: C1 control, broken. C2 broken, unmeasured. C3 control. C4 control. C5 unmeasured. C6 broken. C7 control,
  broken. C8 control.
- W100.3: C1 control. C2 control, broken. C3 unmeasured. C4 unmeasured. C5 control, broken. C6 control.
  C7 unmeasured. C8 control, broken. C9 control. C10 broken, unmeasured. C11 unmeasured. C12 control. C13 broken.
  C14 broken.
- W100.4: C1 control. C2 unmeasured. C3 unmeasured. C4 control. C5 control, unmeasured. C6 control. C7 control.
  C8 broken, unmeasured. C9 unmeasured. C10 control. C11 broken. C12 broken.
- W100.5: C1 broken. C2 broken, unmeasured. C3 broken. C4 broken. C5 control. C6 control. C7 control.

## Anything else I noticed

None of these decides the verdict; each is for the delivery record to answer.

- **The uncovered row (C4).** W100.2's requirements table ends with a row numbered `-`: whether each mark in the
  map is the right one, "**uncovered**: it is a reading of 237 sections". Read to the letter, C4 says every
  requirement row is covered, and this one is not. I passed C4 because the row is not one of the things the scope
  cell asks the phase to produce and it states its own gap and who answers it (the plan reviewer on a sample, the
  operator on the layout). What is at stake: W100.2-C1 decides that the map is complete and adds up, and nothing
  in W100.2 decides that a mark is right. A wrong mark is caught, if at all, two phases later by the fresh-reader
  checks W100.3-C4 and W100.4-C3, and only for a rule that some question item names. The operator should approve
  that knowingly, not by this row passing.
- **Weak forms (C3).** Four checks carry only a sentence saying what a wrong result prints, with no labelled
  control and no "unmeasured": W100.2-C6, W100.3-C13, W100.4-C11 (which refers to C13) and W100.5-C4. I counted
  that sentence as the broken-output form; a reader who does not would fail C3 on those four. W100.3-C13 does
  hold a control in substance (the same command lists the files in the worktree). Seven controls describe output
  that cannot have been printed yet and do not say unmeasured: W100.1-C1, W100.1-C8, W100.2-C8, W100.3-C8,
  W100.3-C12, W100.4-C6, W100.4-C10. W100.2-C7's control says the command "prints a size today" and does not give
  the size; my run of it printed 34,342.
- **Section 1, item 9** (the two sets of files) names the files and no command. Its two figures re-take exactly
  from `wc -c`.
- **Section 1, item 12** gives three of the eight `keel-orchestrator` headings by their first clause: "Asking the
  human", "Ending a session" and "Whether to ask, or to act and report". The file's headings at lines 315, 1169
  and 1038 each continue after a dash. `cited.py` prints `in-headings=1` for each short form, so each still
  identifies one heading, but the spec does not say they are shortened, and W100.3-C5 matches "the words of the
  heading".
- **Section 1, item 15** is headed "Three scripts read skill files". Its command finds the files that hold the
  text `SKILL.md`, which are those three. `git grep -l -E 'skills' -- scripts .githooks .github` lists 17 files
  under `scripts/`, `check-suite-docs.ps1` among them; I did not read whether any of the other fourteen reads a
  skill file by another route, so the heading is wider than its command backs.
- **Section 1, item 13:** the command as written, `git diff --stat 016ae64 HEAD -- plugins/*/skills`, gives the
  stated result only when the shell expands the path. With the path in single quotes it printed nothing and
  exited 0, which reads as "no change at all".
- **W100.4, row R7** (the five remaining reports answered) names C6 and C7. C6 lists text blocks for four reports;
  S0202 is covered by C7 alone, a final verdict after release, and the phase text says "the whole restructure
  answers" it.
- **Not checked by me:** the items of the sixteen questions in W100.3 against the skills (the spec gives that to
  W100.2-C3), and the 61, 109 and 363,680 of W100.1-C3 beyond finding them on line 54 of W109.1's
  `investigation.md`.
- The spec is byte-identical to the draft in the scratch folder (`cmp` exit 0); the spec, the epic and the four
  artifacts hold 0 CR bytes (control: `scripts/keel-release.ps1` holds 258) and are pinned `eol: lf`.
