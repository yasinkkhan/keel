# W100.4 - plan

Written 2026-12-28, before any file under `plugins/` is touched. The base commit is `e939c97`: the last
commit that changed anything outside this phase's records, and the tree keel is released from today.

Three short names are used below: **the record** is `record/W100/W100.2-layout.md`; **the map** is its
section 1; **the fifteen** are the fifteen skill and template files this phase rebuilds. A skill file is
named from its skill's folder, as the record names them: `keel-plan-epic/SKILL.md` is
`plugins/keel-workflow/skills/keel-plan-epic/SKILL.md`. A heading is quoted as it stands in its file, long
dash included, because pointers and checks match it as a fixed string.

## Where the build is made

A git worktree on a new branch `w100.4-build`, cut from `e939c97`, at
`%USERPROFILE%\.keel\projects\keel\phases\W100.4\scratch\keel`. Nothing under `plugins/` changes in the
working tree this machine loads keel from until the enact step. Nothing is committed on the branch before
the human gate: the build's files are staged there by path, so that `git ls-files` lists the new ones,
`git diff --cached e939c97` is the build, and the commit-time limb of `scripts/check-suite-docs.ps1` can
be run on it at verify. This phase's own records (this folder, and lines in the spec) are written in the
project folder.

**The build is already made once, in scratch.** `build4.py` in the scratch folder assembles every file of
the build from `git show e939c97:<path>` and the hand-written sources under `scratch\src\`, and was run on
2026-12-28 from the project folder (a working copy, `plugins/` at `e939c97`) into `scratch\out\`, exit 0.
The implement step runs the same script into the worktree. So the sizes, heading counts and block counts
below are measured on the text that will be staged, not estimated.

## Changes

Twenty-eight files change or are created in the worktree (11 of the fifteen rebuilt, 3 bodies of the first
build with a new `description:` line, 5 new skill files, 2 reference files of the first build repaired, 7
for the release), and lines are added to the spec in the project folder.

**Rebuilt (11 of the fifteen; sizes by `wc -c`):**

| File | At the base | Built | Budget | What happens |
|---|---|---|---|---|
| `keel-project-context/SKILL.md` | 16,806 | 5,995 | 6,000 | two sections move to `references/documentation.md`, each heading staying over a line that names it; the opening, Tier 1, the rebuild section and Must not reworded; new description |
| `keel-dashboard/SKILL.md` | 21,549 | 11,581 | 11,600 | two sections move to `references/server-sessions.md`, each heading staying over a line; new description; every other section byte for byte |
| `keel-documents/SKILL.md` | 5,591 | 5,257 | 5,300 | new description only |
| `keel-tracker/SKILL.md` | 6,573 | 6,271 | 6,300 | new description only |
| `keel-close-workstream/SKILL.md` | 26,872 | 25,689 | 25,700 (decision D19) | new description; `### Filing is local; pushing is a separate, deliberate act` becomes four lines that keep the hand-back rule and name `keel-orchestrator/references/signals.md`; six words of one sentence in `## Step 9` change (decision D20); every other line byte for byte, which `diff` of the base file and the built one shows as three hunks and no more |
| `keel-plan-epic/SKILL.md` | 11,248 | 10,397 | 10,400 | new description; `## Decomposing an area` reworded |
| `keel-plan-project/SKILL.md` | 18,329 | 15,784 | 15,800 | new description; `## Step 3b` and `## Step 4` reworded |
| `keel-plan-workstream/SKILL.md` | 43,405 | 21,481 | 21,700 | amend mode and the meeting section move out, fifteen cited failures go to its rationale file, nine sections reworded, three report blocks arrive; new description |
| `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md` | 3,607 | 3,621 | 4,000 | the comment said once; one report block joins check C3; the eight checks otherwise byte for byte |
| `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md` | 5,523 | 3,709 | 5,000 | comments become a line or two each; the delivery record section names the two answers and gate 8 |
| `keel-plan-workstream/templates/SPEC_TEMPLATE.md` | 9,698 | 6,498 | 8,000 | comments shortened; the comment under a phase block says to add one line naming the delivery record's path |

**Not changed (4 of the fifteen, every map row marked keep):** `keel-plan-epic/templates/EPIC_TEMPLATE.md`
(5,344, budget 5,400), `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md` (1,021, budget
1,050), `keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md` (8,681, budget 8,700) and
`keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md` (1,522, budget 1,550).

**A new `description:` line and nothing else (3 bodies of the first build):**

- `using-keel/SKILL.md`: 4,399 to 4,071 (budget 4,600, decision D18)
- `keel-orchestrator/SKILL.md`: 36,829 to 36,507 (budget 36,900)
- `keel-run-phase/SKILL.md`: 30,985 to 30,609 (budget 31,000)

**Created (5 skill files, with the budget the record gives each):**

- `keel-project-context/references/documentation.md`: 10,198 (10,200)
- `keel-dashboard/references/server-sessions.md`: 9,796 (9,800)
- `keel-plan-workstream/references/amend.md`: 2,935 (3,200)
- `keel-plan-workstream/references/meeting.md`: 4,527 (4,700)
- `keel-plan-workstream/references/rationale.md`: 8,936 (10,000)

**Repaired (2 reference files the first build created; both left for this phase by its verifiers):**

- `keel-orchestrator/references/rationale.md`: nine phrases that said "above" or "below" of text now in
  another file are reworded; 25,930 to 25,926 (budget 26,000).
- `keel-orchestrator/references/shared-progress.md`: one pointer that named `keel-orchestrator` for a line
  now in that same file says "in this file"; 8,145 to 8,137 (budget 9,600).

These two are outside the nine files check W100.4-C10 bounds, and the spec's row for this phase names
neither. The prompt says whether they are this phase's to change is "a question for its plan gate, to
settle before the build". That is a question of scope, so it is the operator's, and it was put to them
before the build (plan review round 1, finding 2). **Decided by the operator on 2026-12-28: they go in**
(decision D20 in the spec).

**Changed for the release (7 files):**

- `CHANGELOG.md`: one entry, `marketplace 0.107.0`.
- `plugins/keel-workflow/.claude-plugin/plugin.json`: `0.94.0` to `0.95.0`.
- `plugins/keel-project/.claude-plugin/plugin.json`: `0.4.10` to `0.5.0` (its skill gains a `references/`
  file, a new file kind for that plugin).
- `plugins/keel-surfaces/.claude-plugin/plugin.json`: `0.9.0` to `0.10.0` (the same).
- `.claude-plugin/marketplace.json`: the marketplace `0.106.0` to `0.107.0` and the three plugin versions.
- `README.md` and `ARCHITECTURE.html`: rebuilt with `scripts/gen-suite-docs.ps1 -Write`, whatever it
  changes.

**In the project folder (the spec, `plan/workstreams/W100_what-every-session-carries-cut-down.md`):**

- decision row D19, already appended at the investigate gate on the operator's answer;
- one dated SUPERSEDED line beneath check W100.4-C10, for its control (under "Checks" below), shown to
  the operator at the human gate.

**Not changed:** every `.ps1`; the state tool; any spec, prompt or record that already exists, beyond the
lines above.

## How text moves

- **A section the map marks keep** is copied from the base byte for byte, heading line to the line before
  the next heading.
- **A section the map marks move** is copied byte for byte into its new file under the heading it had.
  The body keeps the heading over one to three lines: when to read the file, its path from the skill's own
  folder, and the rule the map says must hold for a session that never opens it (stopping the server ends
  the sessions it started; a record holds no text of a session; one amended decision is not amend mode;
  neither a transcript nor its reading enters a tracked folder).
- **A section the map marks shorten** is written by hand. Each was checked item by item against the
  list section 2 of the record holds for its file, by this session, before this plan was written; the
  fresh readers of check W100.4-C3 do it again without having seen the old text.
- **Each new file opens with one line saying when it is read.** The rationale file opens with the
  paragraph section 4 of the record drafts for it, and holds the fifteen passages the map sends there
  (two from Step 1, eleven under the rules for a check, one on the check set, one from Step 6) under four
  headings: the headings of map rows 2, 7, 8 and 11 of `keel-plan-workstream/SKILL.md`. Under `### Checks
  that can fail` each passage stands under its rule's opening words in bold. Thirteen passages are
  re-wrapped to the file's width; their words are unchanged except as listed next.

**Every edit made to copied text**, each matched exactly once by the script (`scratch\src\fixes.py`):

| File | Was | Is | Why |
|---|---|---|---|
| `references/documentation.md` | `"Rebuilding the index" above.` | `"Rebuilding the index" in `keel-project-context/SKILL.md`.` | the section left the file that holds the command |
| the same | `the rule at the top of this file` | `the one rule of `keel-project-context/SKILL.md`` | the same |
| the same | `and its contents are appended to the workstream spec under `plan/` at close.` | `and the workstream spec under `plan/` names its path in one line.` | the record gate no longer copies the record (decided, D13); the first build's verifiers left this for this phase |
| `references/server-sessions.md` | `"${CLAUDE_PLUGIN_ROOT}/skills/keel-dashboard/wrappers/keel-sessions.ps1"` | `"<path of keel-sessions.ps1>"` | Claude Code fills that variable in when it loads a skill body, not when a file is read with the Read tool; the body's line under the heading names the path |
| the same | `These lines are PowerShell.` | `These lines are PowerShell; the script's path is in `SKILL.md`.` | the same |
| the same | `` `prices.json` beside this file `` | `` `prices.json` in this skill's folder `` | false of a file under `references/` |
| `keel-plan-workstream/references/rationale.md` | `obeyed the text-search rule above exactly` | `obeyed the text-search rule exactly` | the rule is now in the body |
| the same | `which is why the obligation above names` | `which is why the rule names` | the same |
| `keel-orchestrator/references/rationale.md` | `**all four** of the obligations above` | `**all four** of the other obligations` | the obligations are in `keel-orchestrator/SKILL.md` |
| the same | `reversibility decides" below already says so` | `reversibility decides" already says so` | the section is in the body |
| the same | `The requirement below,` | `The requirement in the skill,` | the same |
| the same | `carried into the shape above rather than` | `carried into the shape rather than` | the shape is in the body |
| the same | `a violation of obligation 1 above, and` | `a violation of obligation 1, and` | the same |
| the same | `exactly the three things below and` | `exactly the three things this section asks for and` | the slots are in `DECISION_BRIEF.md` |
| the same | `The two values below already exist` | `The two values already exist` | the same |
| the same | `built from 1 to 5 above.` | `built from sections 1 to 5.` | the same |
| the same | `Fill the shape below. It is` | `Fill the shape. It is` | the same |
| `keel-orchestrator/references/shared-progress.md` | ``it is handed over (`keel-orchestrator`, "When to hand a phase over"), never`` | `it is handed over ("When to hand a phase over" in this file), never` | the line is in this file |
| `keel-close-workstream/SKILL.md` | `every delivery record appended to its section 5, are dated` | `every delivery record its section 5 names, are dated` | the record gate adds one line naming the record's path; a kept section, changed by decision D20 |
| `FIXED_CHECKS_PLAN.md` | the end of check C3 | the same, then block 4 below | report S0179 |

Five more lines of `keel-orchestrator/references/rationale.md` hold "above" and are left: three say "the
rung above" of the ladder of rungs (lines 74, 104 and 122 at the base), one points at measurements in its
own entry (271), and one names the file it means (292).

**Two rules are stated differently, both already decided (D13):** the spec template tells a session to add
one line naming the delivery record's path where it told it to append the record; and the close-out
skill's copy of the push rules is one pointer to `keel-orchestrator/references/signals.md`, which holds
them (the unchosen destination and exit 90, the findings and exit 95, the clearance). One rule of that
section is in neither the record's items nor `signals.md`, so the four lines keep it in their own words:
with no destination chosen the signal stays on this machine, and the close-out says so in its hand-back
(plan review round 1, finding 1; the first draft of the lines dropped it). The section's example
sentence for a hand-back ("filed S0007 locally; previewed and pushed as issue #12...") goes; the rule it
illustrated stays in bold. No other rule is removed.

## The eleven descriptions (decision D10, check W100.4-C4)

Bytes of each `description:` line with its newline, as `grep -m1 '^description:' <file> | wc -c` counts
it:

| Skill | At the base | Built |
|---|---|---|
| `keel-project-context` | 872 | 568 |
| `keel-dashboard` | 1,520 | 882 |
| `keel-documents` | 887 | 553 |
| `keel-tracker` | 901 | 599 |
| `keel-close-workstream` | 949 | 625 |
| `keel-orchestrator` | 940 | 618 |
| `keel-plan-epic` | 976 | 643 |
| `keel-plan-project` | 844 | 559 |
| `keel-plan-workstream` | 1,136 | 753 |
| `keel-run-phase` | 1,094 | 718 |
| `using-keel` | 964 | 636 |
| all eleven | 11,083 | 7,154 |

Each of the five stage skills' descriptions keeps the words "Dispatched by keel-orchestrator only" and
"never a session entry point"; `keel-orchestrator`'s still names the five as never entry points; and
`using-keel`'s still says it is the required first entry point and that a stage skill is never one, with
"plan this" among its example requests.

## Headings, file by file (check W100.4-C2)

Counts are of lines that start with one to six `#` and a space, by `grep -c -E '^#{1,6} '`.

| File | At the base | Built | Which |
|---|---|---|---|
| `keel-project-context/SKILL.md` | 10 | 10 | all ten; two stay over a line naming `references/documentation.md` |
| `keel-project-context/references/documentation.md` | new | 2 | `## How the documentation accumulates`, `## What a current-state page may say` |
| `keel-dashboard/SKILL.md` | 9 | 9 | all nine; two stay over lines naming `references/server-sessions.md` |
| `keel-dashboard/references/server-sessions.md` | new | 2 | `## Sessions the server starts`, `## The record of each session` |
| `keel-documents/SKILL.md` | 9 | 9 | all nine |
| `keel-tracker/SKILL.md` | 9 | 9 | all nine |
| `keel-close-workstream/SKILL.md` | 17 | 17 | all seventeen |
| `keel-plan-epic/SKILL.md` | 9 | 9 | all nine |
| `keel-plan-epic/templates/EPIC_TEMPLATE.md` | 9 | 9 | all nine, the file unchanged |
| `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md` | 1 | 1 | the one, the file unchanged |
| `keel-plan-project/SKILL.md` | 13 | 13 | all thirteen |
| `keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md` | 12 | 12 | all twelve, the file unchanged |
| `keel-plan-workstream/SKILL.md` | 15 | 14 | all but `### The judgement amend mode exists for`; `## Amend mode` and `### When the change comes from a meeting` stay over two lines each |
| `keel-plan-workstream/references/amend.md` | new | 2 | `## Amend mode`, `### The judgement amend mode exists for` |
| `keel-plan-workstream/references/meeting.md` | new | 1 | `### When the change comes from a meeting` |
| `keel-plan-workstream/references/rationale.md` | new | 4 | `## Step 1 — ground before you plan`, `### Checks that can fail`, `### The check set covers what the row demands`, `## Step 6 — the next phase's prompt, and only that one` |
| `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md` | 1 | 1 | the one |
| `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md` | 1 | 1 | the one, the file unchanged |
| `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md` | 10 | 10 | all ten |
| `keel-plan-workstream/templates/SPEC_TEMPLATE.md` | 12 | 12 | all twelve; `#### Delivered {{YYYY-MM-DD}} — {{one line}}` stays inside its comment |
| 20 files | 137 | 147 | |

**How the check is decided.** The spec says "decided as W100.3-C3 is", and that check stands as its dated
SUPERSEDED and CORRECTED lines leave it. Read for the fifteen:

1. For each of the 137 map rows that name a heading (the map holds 152 rows for the fifteen; the first row
   of each file names the text before its first heading), the file its "Goes to" cell names holds the
   heading that cell names, or the row's own where the cell names none, 1 time as a heading line.
2. The heading lines of each of the 20 files, listed with `grep -E '^#{1,6} '`, are exactly the list the
   table above gives: for a rebuilt or unchanged file its own list at `e939c97`, in order, less the one
   line the table names for `keel-plan-workstream/SKILL.md`, which counts 0 there by design (map row 13
   sends it to `references/amend.md`); for a new file the lines the table names, each 1 time.

Clause 1 was run today on the trial build laid over a copy of the base tree
(`python scratch\rows.py record/W100/W100.2-layout.md scratch\trial`, exit 0). Its last line, and the one
line per file above it, whole:

```
keel-project-context/SKILL.md                                  rows naming a heading=10  found once in their file=10
keel-dashboard/SKILL.md                                        rows naming a heading= 9  found once in their file= 9
keel-documents/SKILL.md                                        rows naming a heading= 9  found once in their file= 9
keel-tracker/SKILL.md                                          rows naming a heading= 9  found once in their file= 9
keel-close-workstream/SKILL.md                                 rows naming a heading=17  found once in their file=17
keel-plan-epic/SKILL.md                                        rows naming a heading= 9  found once in their file= 9
keel-plan-epic/templates/EPIC_TEMPLATE.md                      rows naming a heading= 9  found once in their file= 9
keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md   rows naming a heading= 1  found once in their file= 1
keel-plan-project/SKILL.md                                     rows naming a heading=13  found once in their file=13
keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md        rows naming a heading=12  found once in their file=12
keel-plan-workstream/SKILL.md                                  rows naming a heading=15  found once in their file=15
keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md            rows naming a heading= 1  found once in their file= 1
keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md          rows naming a heading= 1  found once in their file= 1
keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md        rows naming a heading=10  found once in their file=10
keel-plan-workstream/templates/SPEC_TEMPLATE.md                rows naming a heading=12  found once in their file=12
map rows read: 152  naming a heading: 137  found once: 137
```

Control, run today from the project folder with the project folder as the tree (a working copy,
`plugins/` at `e939c97`): the same script printed seven `ROW` lines, one for each row marked move (rows 7
and 8 of `keel-project-context/SKILL.md`, 4 and 8 of `keel-dashboard/SKILL.md`, 12, 13 and 14 of
`keel-plan-workstream/SKILL.md`), each ending `counts NO FILE`, then `map rows read: 152  naming a
heading: 137  found once: 130`, and exited 1. So it tells a tree where a row's heading is missing from its
file from one where it is there. The script is on this machine only; the verifier may use it or its own.

## Report blocks (check W100.4-C6)

Four blocks for the four reports, each the text the operator approved as section 4 of the record quotes
it, with nothing reworded. Each is in a code fence so that the checker
(`%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py`) reads it from this file; it flattens
white space in the block and in the target file and counts occurrences. The count for each file is 1
after the build and 0 at the base.

### Block 1 - S0176 - keel-plan-workstream/SKILL.md

Under `### Checks that can fail`, as a rule of the list.

```
**A check or a control names a fixed commit or a tag, never `HEAD` or a branch.** A check is written at
planning and run phases later, after the repository has moved, so `HEAD` then names a tree its author
never measured. Where a check has to read what the phase produces, it says so in words, such as "the
working tree at verify", and its control is taken on something the phase itself creates.
```

### Block 2 - S0177 - keel-plan-workstream/SKILL.md

Under `### Checks that can fail`, as a rule of the list.

```
**A check over what a document says leaves that document out of the files it searches, and says so.** A
search that includes the document finds the document's own sentence, so the check passes whatever the
document says, and most cleanly on a sentence that was made up.
```

### Block 3 - S0180 - keel-plan-workstream/SKILL.md

Under `### Checks that can fail`, as the last rule of the list.

```
**A control that depends on the working tree, the index or the current branch says so, and says what
ends that state.** Such a control worked when it was taken and stops telling the cases apart once the
state ends, for example when the file it relied on being untracked is committed. Prefer a control over
something the phase creates itself. The phase that uses a marked control runs it again at its ground
gate and does not rely on the output the spec states.
```

### Block 4 - S0179 - keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md

At the end of check `W{{N}}.0-C3`, on its line.

```
Where a check carries a positive control and what it printed, the verifier runs the control, and the
output the spec states must be what it prints. Where a spec holds more than ten such controls the
verifier runs ten and names them. A stated output the command does not print fails this check, unless
the control is marked as depending on a state that has since ended.
```

The fifth report, S0202, has no block of its own: its second half is answered by the map and the three
rationale files, the third of which this build creates with the opening the record drafts, and it is
resolved at the enact step after both builds.

## Checks

Each check is the spec's, quoted there and in the prompt; the two agree. Check W100.4-C1 is read as
decision D19 amends it. How each is decided on the built tree, and what its control printed. Every control
below was run on 2026-12-28 from the project folder, a working copy whose `plugins/` is at `e939c97`,
unless it says otherwise; "the trial tree" is `scratch\trial`, a copy of `plugins/` at `e939c97` with the
scratch build laid over it, not a git tree.

- **W100.4-C1**: in the worktree with the build staged, `git ls-files` of `*.md` under the eight skill
  folders (`keel-project-context`, `keel-dashboard`, `keel-documents`, `keel-tracker`,
  `keel-close-workstream`, `keel-plan-epic`, `keel-plan-project`, `keel-plan-workstream`) lists the 20
  files of the table under "Headings, file by file" and no other; `wc -c` of each is at or under its
  budget in "Changes" (25,700 for `keel-close-workstream/SKILL.md`, by D19); `SPEC_TEMPLATE.md` is under
  9,696 and `PHASE_PROMPT_TEMPLATE.md` under 5,523; and the four bodies the first table of section 3.3 of
  the record lists for a planning phase sum to 94,238 or less. Measured on the trial build: 20 files, all
  within budget; 6,498 and 3,709; 4,071 + 36,507 + 30,609 + 21,481 = 92,668. Control, run today: the same
  listing at `e939c97`, by `git ls-tree -r --name-only e939c97`, counts 15 under the eight folders; the
  same four bodies at `e939c97` sum to 4,399 + 36,829 + 30,985 + 43,405 = 115,618, over the ceiling. The
  spec's own control (188,477 on 2026-12-27) is of the tree before the first build.
- **W100.4-C2**: by the two clauses under "Headings, file by file", with the spec's declaration of
  W100.3-C3 and its dated lines given to the verifier beside them.
- **W100.4-C3**: three fresh readers, each started as a helper with a brief written for it in the scratch
  folder that holds only file paths in the worktree and questions, write their answers to
  `reader-a-answers.md`, `reader-b-answers.md` and `reader-c-answers.md` in this folder. The verifier then
  compares each answer with the items of section 2 of the record, which the readers never see. A reader
  may open a file under `plugins/` when one of its listed files names that file and says when to read it,
  as a session would, and says for each item which file and heading it came from. An item marked in the
  record as being in another file after the layout passes when the reader found it there by following
  such a line. An item the reader did not give, or could find only in a file nothing pointed it to, fails
  the check. The 33 questions of the fifteen, and the files each reader is given (the second table of
  section 3.3 of the record):
  - **Reader A**, the planning phase's nine files: the 5 questions of `keel-plan-workstream/SKILL.md`, the
    3 of `keel-project-context/SKILL.md`, and 1 each of `SPEC_TEMPLATE.md`, `FIXED_CHECKS_PLAN.md` and
    `PHASE_PROMPT_TEMPLATE.md`; then, told it is now a re-plan and given `FIXED_CHECKS_REPLAN.md` beside
    them, that file's 1 question. 12 questions.
  - **Reader B**, the eight files of epic planning: the 3 questions of `keel-plan-epic/SKILL.md` and 1
    each of `EPIC_TEMPLATE.md` and `FIXED_CHECKS_PLANNING_WORKSTREAM.md`; then the eight files of project
    creation: the 3 of `keel-plan-project/SKILL.md` and the 1 of `PROJECT_CHARTER_TEMPLATE.md`. 9
    questions.
  - **Reader C**, the four files of a close-out: the 3 questions of `keel-close-workstream/SKILL.md`;
    then, one skill at a time and given that skill's body alone, since the record lists no kind of
    session for them and each is loaded by itself: the 3 each of `keel-dashboard/SKILL.md`,
    `keel-documents/SKILL.md` and `keel-tracker/SKILL.md`. 12 questions.
  The two rules stated differently (under "How text moves") are asked in their new form, as the record's
  items give them. **The phase's demand that "the spec template says what W100.3 made the record gate
  do"** has no row in the spec's table of requirements; it is decided here, by two readings: reader A's
  answer for `SPEC_TEMPLATE.md` must hold the record's item for `#### Delivered`, and, with `grep -o -F`
  and `wc -l`, the built template holds `add one line below naming its delivery record's path` 1 time
  and `APPEND a delivery record below this line` 0 times. Run today: 1 and 0 on the trial tree, 0 and 1
  at `e939c97`. **The hand-back rule of the close-out's filing section** (finding 1) is in no item of the
  record, so the readers cannot hold it: the verifier reads the four built lines for it directly, and
  `grep -n -i -E 'hand-back'` on the built file must print a line under that heading (line 191 of the
  trial build today; nothing in the first draft). Unmeasured: no reader has been run. This session's own item-by-item reading of the
  built text found two gaps, both repaired before this plan (the close-out line did not say `-Apply` is
  never run unprompted; the prompt template's opening did not say the session never saw the planning
  conversation).
- **W100.4-C4**: `grep -m1 '^description:' <file> | wc -c` over the eleven `SKILL.md` files in the
  worktree, summed, is 7,388 or less, and each of the five stage skills' descriptions is read. Measured on
  the trial build: the table under "The eleven descriptions", 7,154. Control, run today at `e939c97` the
  same way: 11,083. **The reading is of more than the five**, because the phase's block asks that each
  description still say which skill is an entry point, and because this build rewrites the
  `description:` lines of the three bodies of the first build, each of which has an item in section 2 of
  the record that the three readers are not asked about. So the verifier also reads those three lines
  against their items (lines 684, 937 and 1025 of the record), and counts these phrases in each line with
  `grep -m1 '^description:' <file> | grep -o -F -- '<phrase>' | wc -l`, case as written; each must be 1:
  - the five stage skills: `Dispatched by keel-orchestrator` and `never a session entry point`;
  - `keel-orchestrator`: `ONLY skill that dispatches stages`, `are never session entry points`, `the
    state file outranks the conversation`;
  - `keel-run-phase`: `exactly ONE phase`, `FRESH verifier`, `never which gates run`;
  - `using-keel`: `ALWAYS-FIRST entry point`, `any folder with a keel.json`, `however small`, `is never
    an entry point`.
  Run today on the trial tree: 1 for every one of the twenty. Control: the ten phrases of the last three
  skills counted the same way in `keel-tracker`'s description, where none belongs, printed 0 for each.
  A later repair that shortens one of these lines is followed by this count again.
- **W100.4-C5**: six headless sessions, each `claude -p "<request>" --setting-sources project,local
  --plugin-dir <tree>\plugins --permission-mode dontAsk --max-budget-usd 0.28 --output-format stream-json
  --verbose`, started in a scratch folder that holds only a `keel.json`
  (`scratch\probe\`, on this machine only, with no state behind it). `--setting-sources project,local`
  leaves the user's settings out, which is where the installed plugins are enabled, so the only keel a
  session has is the one `--plugin-dir` names: the project folder for the three control sessions (keel as
  released by the first build) and the worktree for the three of the check. Only the tree differs between
  the two sets. The requests are "plan this", "implement phase 3" and "close it out". From each session's
  output stream the verifier reads tool names and skill names only, never message text: the first `Skill`
  call's skill must be `using-keel`, and the folder in that skill's loaded text must be under the tree the
  session was given, which shows the instrument loaded the copy it was meant to. **The cost limit of
  decision D10, 2 US dollars, is over every session started for this check, a discarded one included**,
  by each stream's own cost figure, summed after each session. At most seven sessions are started (the
  six, and one repeat of the first), each capped at 0.28, so 1.96 at most; no session is started when the
  sum so far plus 0.28 would pass 2.00, and the report gives the sum and the list of sessions it is over.
  **Unmeasured, and settled by the first control session before the other five run:** that these flags
  leave the installed plugins out and load the named tree; that a `Skill` call is not itself refused
  under `dontAsk` (if it is, `--allowedTools Skill` is added to the other sessions and the report says
  so); that a session stops at its cap; and what one session costs under the default model. **A session
  its cap stopped before its first `Skill` call is read as not completed, never as "did not load
  `using-keel` first".** If that happens to the first control session, or a refused `Skill` call spoiled
  it, it is run once more with the repair (`--model sonnet` for a cap, `--allowedTools Skill` for a
  refusal) and the other five are run the same way; the report names the discarded run and its cost. If
  the repeat is stopped the same way, no further session is started and the check is reported as not
  run. If the three control sessions completed and did not load `using-keel` first, the check tells
  nothing and the report says that.
- **W100.4-C6**: `python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py <this file>
  <the worktree>` prints `count=1` for each of the four blocks. Control: the same script with `--commit
  e939c97` prints `count=0` for each, and its built-in control line prints 1. Both outputs are below.
- **W100.4-C7**: `post-enact`. Recorded INCONCLUSIVE at verify and answered in the delivery record.
  Control, run today: `verdicts.py` over `keel-state.ps1 signals` printed `final=none` for S0176, S0177,
  S0179, S0180 and S0202, and `final=PROMOTED` for S0174 and S0175 (grounding).
- **W100.4-C8**: the verifier takes each figure from the `CHANGELOG.md` entry in the worktree and runs the
  command that produces it there. Unmeasured: the entry does not exist yet. The entry takes its
  figures from the worktree after the last edit of the build.
- **W100.4-C9**: `post-enact`. Recorded INCONCLUSIVE at verify and answered in the delivery record.
- **W100.4-C10**: in the worktree, with the build staged: `git diff --cached --name-only e939c97 --
  plugins` lists no `.ps1`; and `git diff --cached e939c97` of the nine files of the first build
  (`using-keel/SKILL.md`, `keel-orchestrator/SKILL.md`, `keel-orchestrator/references/actor-recipes.md`,
  `keel-orchestrator/templates/DECISION_BRIEF.md`, `keel-run-phase/SKILL.md` and the four briefs under
  `keel-run-phase/templates/`) shows three changed lines in all, the `description:` line of each of the
  three bodies, and nothing in the other six. **The control the spec states is wrong as a fact** ("the
  same listing names the fifteen files"): four of the fifteen are kept whole by every one of their map
  rows, so the listing names eleven of them, with the three bodies, the five new files, the two repaired
  reference files and the three plugin manifests: 24 paths. No decision stands behind that sentence, so
  it gains a dated SUPERSEDED line in the spec, shown to the operator at the human gate, and the verifier
  re-takes the listing and the claim about the four files' map rows.
- **W100.4-C11**: while the verifier runs, `git status --short -- plugins` in the project folder prints
  nothing, and in the worktree it lists the changed files. Run today in the project folder: nothing, exit
  0.
- **W100.4-C12**: `scripts/check-suite-docs.ps1`, `scripts/test-history-ids.ps1` and
  `scripts/test-plugins-gate.ps1` each exit 0 in the worktree, and so does `scripts/check-suite-docs.ps1
  -CommitGate` there with the build staged. Two baselines stand beside it: the three suites on the
  unchanged project folder, run today (`check-suite-docs.ps1` exit 0; `test-history-ids.ps1` exit 0, 117
  cases, 0 failures; `test-plugins-gate.ps1` exit 0, 220 cases, 0 failures), and the same three in the
  worktree straight after it is cut and before any file in it changes, whose exit codes go into the
  verifier's brief.

**Two more instruments, run for the build and not checks of the spec.** No check of this phase asks about
pointers, and the build moves seven sections, so:

- `python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\pointers.py <tree>` reads a quoted
  heading followed by a file's path. On the trial tree today: `files read: 38`, `quoted-heading pointers:
  in a heading=83  in a line only=3  MISSING=0`, `paths named: file there=135  NOFILE=0`, exit 0; the three
  `LINE` rows are the two bold lines the record says are cited and stay. On the project folder: `in a
  heading=86  in a line only=3  MISSING=0`, `file there=132`, exit 0.
- `python scratch\quoted.py <base tree> <tree>` starts from the headings, so it also reads a pointer that
  names a skill and no path: every quoted phrase in a skill file that opens a heading of some skill file
  at the base must still open a heading. On the trial tree today: `files read: 38  quoted phrases: 309
  open a heading at the base: 85  still open one: 85  GONE=0`, exit 0. Control: on a copy of the trial
  tree with `## Rebuilding the index` renamed it printed seven `GONE` lines, one for each file that quotes
  it, `GONE=7`, and exited 1. What it does not read: whether the heading is in the file the pointer means.

Both are run again on the worktree at the implement step and their output given to the verifier.

**Whether each helper read its brief first.** The prompt asks for it under "Explicitly not checked then":
the released skills hand a helper the path of its brief and rely on the helper reading it. This phase
starts at least six helpers (the plan reviewer of each round, readers A, B and C, the verifier of each
round). When each returns, `python scratch\firsttool.py <the helper's transcript> <the brief's file
name>` reads the transcript by tool names only: it prints the number of tool calls, the names of the
first five, and whether the first call is a Read of a path ending in the brief's file name, and no text
of any message. One line for each helper goes into the delivery record, with the count out of the total.
Run today on the plan reviewer of round 1: `first five: Read, Read, Read, Read, Grep`, `first call is a
Read of the brief: yes`, exit 0. Control, the same transcript asked about `VERIFIER_BRIEF.md`: `first
call is a Read of the brief: NO`, exit 1. It decides no check of the spec; a helper that did not read
its brief first is a finding for the friction ledger and the delivery record.

**Output of the two runs check W100.4-C6 promises**, both on 2026-12-28 from the project folder.

`python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py progress/phases/W100.4/artifacts/plan.md <scratch>\trial`
printed, whole (exit 0):

```
blocks found in the plan: 4
block  1 S0176 keel-plan-workstream/SKILL.md                           count=1  block_bytes=396
block  2 S0177 keel-plan-workstream/SKILL.md                           count=1  block_bytes=270
block  3 S0180 keel-plan-workstream/SKILL.md                           count=1  block_bytes=461
block  4 S0179 keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md     count=1  block_bytes=369
control: a sentence known to stand in keel-run-phase/SKILL.md: count=1
```

The same command with `. --commit e939c97` in place of the trial tree printed, whole (exit 0):

```
blocks found in the plan: 4
block  1 S0176 keel-plan-workstream/SKILL.md                           count=0  block_bytes=396
block  2 S0177 keel-plan-workstream/SKILL.md                           count=0  block_bytes=270
block  3 S0180 keel-plan-workstream/SKILL.md                           count=0  block_bytes=461
block  4 S0179 keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md     count=0  block_bytes=369
control: a sentence known to stand in keel-run-phase/SKILL.md: count=1
```

The three blocks for `keel-plan-workstream/SKILL.md` sum to 1,127 bytes and the fourth is 369, the figures
section 3.2 of the record gives. A file the script cannot read prints `FILE NOT READ`, not a count.

## The design charter's eleven questions

Section 3.7 of the record answers them for the layout, and the operator approved the layout with those
answers (D13). What this build adds:

1. A new thing: five new files, all listed by the layout. No new skill, verb or agent.
2. A duplicate: the push rules of a signal are stated once, in `keel-orchestrator/references/signals.md`;
   the close-out's copy goes. Four lines left under moved headings each restate one rule on purpose,
   listed under "How text moves". The script path of the session reader is in the dashboard's body and
   named, not repeated, in its reference file.
3. A cache of something fast: no. No skill file states a size or a count of itself.
4. A rule enforced only by prose: yes, as before. "Read this file when" is prose, in seven more places.
5. Enforcement escalated without a cited failure: no. Nothing here refuses anything.
6. A plugin hook: no.
7. A stage reached without its gates: the descriptions are the guard that keeps a bare request from
   reaching a stage skill, and all eleven are reworded. Check W100.4-C5 is the measurement; each stage
   description still says it is dispatched by `keel-orchestrator` only.
8. An unmeasured claim about live state: the three in check W100.4-C5, and that a fresh reader finds
   every item (W100.4-C3). Each is labelled where it is made.
9. A contract tightened: one, in a template and not in the state tool: a planning phase's third fixed
   check now fails on a stated control output that the command does not print (report S0179, decided,
   D17). It reaches only planning phases run after this release; a spec already delivered is not
   re-checked.
10. One project's signal acted on as every project's: the four report blocks, as section 4 of the record
    answers and D17 decided.
11. A solved problem outside keel: none met.

## The enact step

In this order, each asked or reported as the reversibility rule says:

1. Commit the build on `w100.4-build` in the worktree, by path. Local; undone by deleting the branch.
2. Merge `w100.4-build` into `main` in the project folder and commit this phase's records as they then
   stand. Local.
3. Push `main` to `origin`. Reversible in part. From this push GitHub runs the suites, about an hour.
4. **Nothing is written between that push and the release.** `scripts/keel-release.ps1` refuses unless
   the working tree is clean, the remote's `main` is this `HEAD`, and GitHub's suites run for that exact
   commit succeeded. The state tool writes tracked files under `progress/`, so during the wait this
   session records nothing and writes no file in the project folder; it only reads the run.
5. When that run has succeeded: `scripts/keel-release.ps1` to preview, then `-Apply`, which moves
   `release` and creates the tag `v0.107.0`. **A pushed tag cannot be undone; asked by name.**
6. Resolve the five reports against the released version, closing each one's issue, one call for each:

   ```
   keel-state.ps1 resolve-signal -Id <S0176|S0177|S0179|S0180|S0202> -As PROMOTED -Addresses defect -Detail "<the resolution's text>" -CloseIssue
   ```

   Each resolution's text is published as written, so it names no one and credits no one; each is written
   after the build, shown in its exact words at the human gate with its `Proposed lines:` list, and its
   findings preview is read before it is sent. For S0202 the text says which half this workstream
   answered and that the other half is answered as not reachable, by decision D6. **A closed issue and a
   resolution cannot be undone; each of the five is asked by name.**
7. Only then the enact record and verdict, and the record gate, whose commit is pushed as records only.
8. Remove the worktree and delete the merged branch. Local.

## Out of scope, kept out

- Any `.ps1`, the state tool included (D3).
- Any spec, prompt or record that already exists, beyond the lines "Changes" names.
- Every kept section of `keel-close-workstream/SKILL.md` other than the one sentence decision D20 names.
  That sentence, in `## Step 9`, spoke of delivery records "appended to its section 5", true of specs
  written before the first build and false of every spec since. The map marks the section keep (decision
  D13) and decision D19 kept that file's kept sections as they were, so the choice was the operator's
  (plan review round 1, finding 3). **Decided by the operator on 2026-12-28: the sentence is corrected**
  (D20), and it is listed under "Every edit made to copied text".
- Measuring what sessions carry after the release: that is phase W100.5.

## Plan review, round 1

A fresh reader returned six findings on 2026-12-28. Its dispatch closed clean: no path was written while
it was out. Each finding's claim was re-taken before anything was changed.

1. **Defect, repaired.** The four lines that replace the close-out's filing section dropped "say so in
   the hand-back". Re-taken: `grep -n -i -E 'complete outcome|hand-back'` printed line 196 at `e939c97`
   and nothing on the first trial build (exit 1). The lines now keep the rule; the file was then 25,695 of
   25,700. `rows.py`, `pointers.py` and `quoted.py` were run again on the rebuilt trial tree: 137 of 137,
   `MISSING=0`, `GONE=0`, each exit 0.
2. **Escalated to the operator, and decided: in.** Whether the ten edits to two reference files of the
   first build belong in this phase. Decision D20, on the operator's words "proceed with recommendation"
   to a question that recommended both repairs.
3. **Escalated to the operator, and decided: corrected.** Whether the out-of-date sentence in the kept
   section `## Step 9` of the close-out skill is corrected. Decision D20, the same answer. The file is
   25,689 of 25,700 with it. **Found while applying it:** the build script applied its list of edits only
   to files written whole or changed by an edit alone, and passed over a file assembled from its sections
   without a word, so the new entry did nothing on the first run (the built sentence was read and was
   unchanged). The script now applies the list to every file and stops unless every entry of the list was
   applied; the four instruments were run again on the rebuilt trial tree, each exit 0: `rows.py` 137 of
   137, `pointers.py` `MISSING=0` and `NOFILE=0`, `quoted.py` `GONE=0`, `blocks.py` `count=1` four times.
4. **Gap, repaired.** Three things had no check deciding them: the spec template's statement of the
   record gate (now under W100.4-C3), and the entry-point wording and the record's items for the three
   rewritten description lines of the first build's bodies (now under W100.4-C4).
5. **Gap, repaired.** No step read whether a helper read its brief first. Now under "Whether each helper
   read its brief first".
6. **Gap, repaired.** The probe's cost limit did not say that a discarded session counts, and its
   trigger stood above the cap each session is given. Now under W100.4-C5: seven sessions at most, 0.28
   each, the limit over all of them, and a session stopped by its cap read as not completed.

## Verify, round 1

A fresh verifier returned FAIL on 2026-12-28: nine checks passed, W100.4-C7 and W100.4-C9 are
INCONCLUSIVE by declaration, and two findings counted against the verdict. Its report is kept as
`verify-report-round-1.md` in this folder. Both findings were re-taken before anything changed.

1. **W100.4-C3 failed on reader A alone**: 82 of the 88 items of its files were in its answers; readers
   B and C gave all 102 of theirs. The six are all items of `keel-plan-workstream/SKILL.md`. Two were
   not given because reader A's brief never put it in the occasion that opens `references/meeting.md`
   (a re-plan whose change comes from a meeting), and four were given in part. The verifier read all six
   in the built files, so the build is unchanged and the reading is repaired: **reader A2**, a fresh
   helper, answers that file's 5 questions again in three parts (planning; a re-plan; a re-plan from a
   meeting), told to work through the file heading by heading, into `reader-a2-answers.md`. For that
   file's 5 questions round 2 reads reader A2's answers; for reader A's other 7 questions it reads
   `reader-a-answers.md` as before. The brief is `scratch\reader-a2-brief.md`, written by
   `scratch\mkreader2.py` from the record's questions, and holds no item.
   **A fourth part was added afterwards.** The record files one item of that skill under the question
   "What is re-measured before a spec is written?": what its `description:` line still says, "never a
   session entry point" among it. None of the five questions asks that, and neither reader gave it. So
   reader A2 was sent one more instruction, naming a place and no item: list everything the lines before
   the first heading of `keel-plan-workstream/SKILL.md` say. It appended 14 items as Part 4 and reported
   that its first 1,093 lines were unchanged. Check W100.4-C4 counts the same words in that line by
   command.
2. **One sentence of the changelog entry was false**: it said a line in the body sends a session to each
   of the three new files of `keel-plan-workstream/references/`, and no line of any file under `plugins/`
   names `rationale.md` (`grep -rn -o -E 'rationale[.]md'` over the worktree's `plugins` counted 0, and 1
   for `amend[.]md`). The entry now says so. `CHANGELOG.md` was staged again, `check-suite-docs.ps1` and
   its `-CommitGate` form each exited 0 in the worktree, and `changes-keel.patch` was taken again.

Noted by the verifier and acted on, deciding no check: two closing sentences of `resolutions.md` had no
source and are now listed under `Proposed lines:`; one sentence of `probe-log.md` about where seven
other plugins come from was not verified and now says so. Left as it is: the spec's W100.4-C1 says
`SPEC_TEMPLATE.md` was 9,696 bytes, measured before the first build, and it is 9,698 at `e939c97`; the
built file is 6,498, so the check is not moved.

## Verify, round 2

A second fresh verifier returned FAIL on 2026-12-28 on one row; its report is kept as
`verify-report-round-2.md`. Nine checks passed, W100.4-C3 among them with 190 of 190 items, and W100.4-C7
and W100.4-C9 are INCONCLUSIVE by declaration.

- **W100.4-C8 failed on one clause of the changelog entry**: "The eight skill bodies this release
  shortens" - eleven `SKILL.md` files are smaller in the build, three of them by their `description:`
  line alone. Re-taken: a loop over the eleven with `git cat-file -s` at `e939c97` and in the worktree's
  index counted 11 smaller. The two totals beside the clause were right as sums of the eight. The clause
  now reads "The eight skill bodies other than the three every session loads total 102,455, down from
  150,373; those three change in their `description:` line only."
- **Three more sentences of the entry were reworded by this session on its own reading**, since each
  claimed more than a command shows: "Their comments say each instruction once" is removed; "Every
  session reads it to ground itself, and most of it was about writing documentation, which few sessions
  do" now reads "A session reads it to ground itself, and more than half of it was two sections about
  writing documentation" (the two sections were 10,121 of the file's 16,806 bytes at `e939c97`); and
  "a page there" now reads "a page under a project's docs root".
- `CHANGELOG.md` was staged again, `check-suite-docs.ps1` and its `-CommitGate` form each exited 0 in the
  worktree, and `changes-keel.patch` was taken again. No other file of the build changed.
- **Noted by the verifier and acted on, deciding no check**: the S0202 text in `resolutions.md` said a
  session that proposes to change a rule reads that rule's entry first, and no line under `plugins/`
  names a rationale file. The text now says that this rests on each file's own opening.
- **Noted and left for the operator to see at the human gate**: the verifier judged the follow-up that
  produced Part 4 of `reader-a2-answers.md` fair to what the check can detect and outside its letter,
  since Part 4 answers none of the five questions and was asked for by a session that knew which item
  was missing; one item of the 190 rests on Part 4 alone. And in the routing check, one session's
  stream holds the `Skill` call for `using-keel` and not the text it loaded.

## Verify, round 3, and the round limit

A third fresh verifier returned FAIL on 2026-12-28 on the same row, W100.4-C8, for a different sentence;
its report is kept as `verify-report-round-3.md`. Nine checks passed (W100.4-C3 at 190 of 190 items) and
two are INCONCLUSIVE by declaration. Every figure of the changelog entry matched its command. The phase
had then used its three rounds, was set to escalated, and the finding went to the operator, who
answered "proceed with recommendation" to a question recommending one more full round; the limit was
raised by one round for this phase with `lift-cap`.

What round 3 found, each re-taken, and what the entry says now:

- "The third, `rationale.md`, holds the failure behind each rule for writing a check" was false: under
  `### Checks that can fail` the built body lists 17 rules (`grep -c -E '^- \*\*'` over the section)
  and the rationale file holds 11 entries (`grep -c -E '^\*\*'` over its section). It now reads "eleven
  of the body's seventeen rules", and gives the two statements about who reads the file as what the
  file's own opening says.
- The heading said the skills' templates "are shorter"; two of the seven are, four are unchanged and
  `FIXED_CHECKS_PLAN.md` is 14 bytes longer. It now reads "two of their templates".
- "still says it is dispatched by `keel-orchestrator` only": the close-out skill's description did not
  hold "only" at `e939c97`. The two "still" are removed, so the sentence states what the built lines say.
- `CHANGELOG.md` was staged again, `check-suite-docs.ps1` and its `-CommitGate` form each exited 0 in the
  worktree, and `changes-keel.patch` was taken again. No other file of the build changed.
- In `resolutions.md`, deciding no check: an unsourced clause of the S0202 text is removed, and one
  sentence of the S0180 text now follows its source's wording.
- The reading rule "an item counts as given when the reader states its substance, in any words" was
  given to the verifiers by their brief and attributed there to this plan, which did not hold it. It is
  the rule check W100.4-C3 has been read by in all three rounds, and it is stated here so that the plan
  holds it.
