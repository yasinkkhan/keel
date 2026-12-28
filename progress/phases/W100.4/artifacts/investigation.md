# W100.4 - investigation

Taken 2026-12-28, in the project folder, a working copy at commit `e939c97` with nothing changed under
`plugins/` (`git status --short -- plugins` prints nothing, exit 0). Every base file was read with
`git show e939c97:<path>`. The trial build wrote only under
`%USERPROFILE%\.keel\projects\keel\phases\W100.4\scratch\out\`, never into the project folder.

## The question this gate had to settle

Grounding left one thing open: whether each of the fifteen files, and the five new ones, can meet the
cap section 3.2 of `record/W100/W100.2-layout.md` gives it, with no rule removed. It was settled by
building all of them in scratch and measuring, not by estimate.

## What was built

`build4.py` in the scratch folder assembles the whole build from the base commit and hand-written
sources under `scratch\src\`. A section the map marks keep is copied from the base byte for byte; a
section it marks move is copied byte for byte into its new file; only a section marked shorten, a
`description:` line, the line left under a moved heading and the short opening of a new file are
hand-written. A small list (`src\fixes.py`) holds every edit made to copied text, each matched exactly
once.

## Result: sizes against caps

The script's own output, whole (`python build4.py . <scratch>\out`, exit 0):

```
descriptions (bytes of the whole line, newline included):
  keel-project-context       568  budget   580  ok
  keel-dashboard             882  budget  1000  ok
  keel-documents             553  budget   590  ok
  keel-tracker               599  budget   600  ok
  keel-close-workstream      625  budget   630  ok
  keel-orchestrator          618  budget   625  ok
  keel-plan-epic             643  budget   650  ok
  keel-plan-project          559  budget   560  ok
  keel-plan-workstream       753  budget   755  ok
  keel-run-phase             718  budget   725  ok
  using-keel                 636  budget   640  ok
  total 7154  limit 7388  ok
files:
  plugins/keel-project/skills/keel-project-context/SKILL.md                        5995  cap   6000  ok, 5 to spare
  plugins/keel-project/skills/keel-project-context/references/documentation.md    10198  cap  10200  ok, 2 to spare
  plugins/keel-surfaces/skills/keel-dashboard/SKILL.md                            11581  cap  11600  ok, 19 to spare
  plugins/keel-surfaces/skills/keel-dashboard/references/server-sessions.md        9796  cap   9800  ok, 4 to spare
  plugins/keel-surfaces/skills/keel-documents/SKILL.md                             5257  cap   5300  ok, 43 to spare
  plugins/keel-surfaces/skills/keel-tracker/SKILL.md                               6271  cap   6300  ok, 29 to spare
  plugins/keel-workflow/skills/keel-close-workstream/SKILL.md                     25641  cap  23400  OVER by 2241
  plugins/keel-workflow/skills/keel-orchestrator/SKILL.md                         36507  (no cap: description only)
  plugins/keel-workflow/skills/keel-orchestrator/references/rationale.md          25926  cap  26000  ok, 74 to spare
  plugins/keel-workflow/skills/keel-orchestrator/references/shared-progress.md     8137  cap  12500  ok, 4363 to spare
  plugins/keel-workflow/skills/keel-plan-epic/SKILL.md                            10397  cap  10400  ok, 3 to spare
  plugins/keel-workflow/skills/keel-plan-project/SKILL.md                         15784  cap  15800  ok, 16 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/SKILL.md                      21481  cap  21700  ok, 219 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/references/amend.md            2935  cap   3200  ok, 265 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/references/meeting.md          4527  cap   4700  ok, 173 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/references/rationale.md        8936  cap  10000  ok, 1064 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md   3621  cap   4000  ok, 379 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md   3620  cap   5000  ok, 1380 to spare
  plugins/keel-workflow/skills/keel-plan-workstream/templates/SPEC_TEMPLATE.md     6498  cap   8000  ok, 1502 to spare
  plugins/keel-workflow/skills/keel-run-phase/SKILL.md                            30609  (no cap: description only)
  plugins/keel-workflow/skills/using-keel/SKILL.md                                 4071  (no cap: description only)
files over cap: 1
```

The three files marked "description only" keep the budgets decision D18 gave them (36,900, 31,000 and
4,600) and each is within it. That run gave `shared-progress.md` a cap of 12,500 by this session's
mistake; the layout's is 9,600, and the file is within that too. A planning phase's four bodies come to 4,071 + 36,507 + 30,609 + 21,481 =
92,668 bytes against the ceiling of 94,238. `SPEC_TEMPLATE.md` is 6,498 against "smaller than 9,696"
and `PHASE_PROMPT_TEMPLATE.md` 3,620 against "smaller than 5,523".

## Finding 1: one file cannot meet its cap under the approved map

`keel-close-workstream/SKILL.md` lands at 25,641 bytes against a cap of 23,400.

- The map marks fifteen of its seventeen sections keep. Those fifteen alone are 24,598 bytes at the
  base (`floors.py`, which cuts the file at its heading lines and asserts the pieces sum to the file),
  1,198 over the cap before the frontmatter and the one shortened section are added.
- The two rows that may change were both cut: the description from 986 bytes of frontmatter to 662, and
  `### Filing is local; pushing is a separate, deliberate act` from 1,288 bytes to 381.
- The map's rows 14 and 16 say of the two longest kept sections that their reasons stay "in its own
  skill", and the layout gives this skill no rationale file.
- The cap is 87% of the file's size at the base (26,872), the same proportion the layout asked of
  `keel-orchestrator/SKILL.md`, whose sections are marked shorten.
- Paragraphs that open with a bolded "Why" hold 851 bytes of the file (`closereasons.py`: 343 and 508).
  Whether 2,241 bytes of reasoning can leave the kept sections without touching a rule is unmeasured.

So the layout's marks and its cap disagree for this one file. Both are part of what the operator
approved as a whole (decision D13), and check W100.4-C1 is written from the cap, so this goes to the
operator before the plan is written. The file is not one of the bodies either ceiling of decision D14
is set on; a close-out loads it once per workstream.

**The operator's answer, 2026-12-28.** Put to them as three options: keep the sections and set this
file's budget where they land (recommended); move the reasons to a new rationale file; reword the kept
sections in place. They replied "proceed with recommedation". Recorded as decision D19 of the spec,
which carries check W100.4-C1's amended reading: this file's budget is 25,700. A re-run of the trial
build with that budget, and with the corrected caps of the note above, prints `files over cap: 0`.

## Finding 2: a moved command would lose its path

`## The record of each session` in `keel-dashboard/SKILL.md` holds a command written with
`${CLAUDE_PLUGIN_ROOT}`. Claude Code fills that in when it loads a skill body (this session's loaded
bodies show the resolved path) and not when a session reads a file with the Read tool, which is how a
file under `references/` is read. The layout moves the section whole. Resolved in the build: the line
left under the heading in the body names the script's path, and the moved command reads
`"<path of keel-sessions.ps1>"`, the form the same block already uses for the state tool. The same
section says `prices.json` is "beside this file", which is false of a file under `references/`: it
becomes "in this skill's folder". No other moved section holds the variable
(`grep -rn 'CLAUDE_PLUGIN_ROOT' plugins --include=*.md` prints 8 lines, in five `SKILL.md` files, one of
them this command).

## Finding 3: the three items carried over from the first build

- `keel-project-context`, the sentence that a delivery record's contents are appended to the spec: it
  is in a section that moves to `references/documentation.md`, and is corrected there to say the spec
  names the record's path in one line. Two direction phrases in the moved text that pointed at the
  body ("above", "the rule at the top of this file") now name `keel-project-context/SKILL.md`.
- `keel-orchestrator/references/rationale.md`: `grep -n -i -E '\b(above|below)\b'` prints 14 lines (24,
  47, 53, 65, 74, 78, 104, 122, 158, 174, 198, 208, 271, 292). Read one by one: nine point at text now in
  another file (the eight the verifier named, and line 47) and are reworded; three use "the rung above"
  of the ladder of rungs, not of a place in a file (74, 104, 122); line 271 points at measurements in
  its own entry; line 292 names the file it means. The nine edits bring the file from 25,930 to 25,926.
- `keel-orchestrator/references/shared-progress.md`: the pointer to "When to hand a phase over" names
  `keel-orchestrator`, and the line is in that same file; it now says "in this file".

The last two are in files the first build created, outside the nine that check W100.4-C10 bounds. They
are folded into this build and listed in the plan.

## Other facts the plan needs

- **Headings.** The fifteen files hold 137 headings at the base. In the trial build every heading is in
  the file the map sends it to: fourteen files keep their count, and `keel-plan-workstream/SKILL.md`
  goes from 15 to 14 because `### The judgement amend mode exists for` moves with its section to
  `references/amend.md`. In `SPEC_TEMPLATE.md` the `#### Delivered` line stays, inside the comment, over
  the one line that names the delivery record's path.
- **Report blocks** (`blocks4.py`, each block flattened and counted in the file it lands in):

  ```
  S0176          keel-plan-workstream/SKILL.md                                  built=1 base=0 bytes=395
  S0177          keel-plan-workstream/SKILL.md                                  built=1 base=0 bytes=269
  S0180          keel-plan-workstream/SKILL.md                                  built=1 base=0 bytes=460
  S0179          keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md            built=1 base=0 bytes=368
  S0202 opening  keel-plan-workstream/references/rationale.md                   built=1 base=no such file bytes=413
  ```

  No block was reworded.
- **Stage descriptions.** Each of the five stage skills' new descriptions still says it is dispatched
  by `keel-orchestrator` only and is never a session entry point; `using-keel`'s does not hold the
  phrase, as expected.
- **Scripts.** `grep -rn -E` for the names of the changed skills and templates over `scripts` and
  `plugins`, in `.ps1`, `.py` and `.js` files, prints 3 lines, all comments
  (`scripts/check-suite-docs.ps1:1379`, `keel-state.ps1:2563` and `:6870`). No script reads one of
  these files.
- **The rationale file of `keel-plan-workstream`** holds the fifteen passages the map sends there
  (two from Step 1, eleven under the rules for a check, one on the check set, one from Step 6), each
  copied from the base, thirteen of them re-wrapped, under its rule's opening words. Two of them said
  "above" of a rule now in the body and are reworded.

Positive control: the size instrument is shown to tell the cases apart by the one file it reports over
(`OVER by 2241`) beside twenty it reports within; `floors.py` asserts for each file that its sections
sum to its byte size, and reports `keel-plan-workstream/SKILL.md` keep=2,051 against cap 21,700 where
the map marks little as keep, and 24,598 against 23,400 where it marks nearly all. The block counter
prints 0 for every block at the base commit and 1 in the built tree. The script search does find a
template's name where one is written: it prints `keel-state.ps1:2563`, a comment naming
`PHASE_PROMPT_TEMPLATE.md`. Broken instrument: `build4.py` stops with an assertion, printing no size
table, when a marker names a heading the base file does not hold or an edit's text is not found exactly
once.

Not measured here: whether a fresh reader can answer each file's questions from the rebuilt text (check
W100.4-C3, at verify), and the routing probe (check W100.4-C5, at verify).
