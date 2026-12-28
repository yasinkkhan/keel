# W100.2 - investigation

Taken 2026-12-27 on the tree at commit `67b97da`, from the project folder. Scratch files are in
`%USERPROFILE%\.keel\projects\keel\phases\W100.2\scratch\`.

## 1. The sections, by bytes

`sections.py` in the scratch folder splits each of the 24 files at every line that starts with one to six `#`
and a space, reading bytes, and adds a first section for the text before the first heading. It asserts that
each file's sections sum to the file's size. `python sections.py <project folder> tsv`, with
`PYTHONIOENCODING=utf-8`, wrote `sections.tsv`: 261 rows, which is 237 headings and 24 opening sections, and
printed `TOTAL files=24 headings=237 bytes=379728` on its error stream.

Positive control: the same run with no `tsv` argument printed `headings=24` for
`keel-orchestrator/SKILL.md`, `headings=18` for `keel-run-phase/SKILL.md` and `headings=15` for
`keel-plan-workstream/SKILL.md`, the three figures the spec's check C1 names, and the 24 sizes it printed
equal `wc -c` of each file as section 1 of the spec lists them. A splitter that missed a heading would
print one fewer for that file, and one that mis-sized a section fails its own assertion and prints a
traceback in place of the table.

One opening section holds 0 bytes: `references/actor-recipes.md` starts at its first heading. Seven heading
lines are inside a code block of a template (3 in `DECISION_BRIEF.md`, 3 in `VERIFIER_BRIEF.md`, 1 in
`SPEC_TEMPLATE.md`): `python` over the same files, tracking fence lines, printed `total 7`. The spec's
definition counts them, so the map has a row for each.

## 2. All 24 files were read in full in this session

The three skill bodies the session loaded (`using-keel`, `keel-orchestrator`, `keel-run-phase`) and the other
21 files with the Read tool, each whole. The map's marks and the items of section 2 are written from that
reading and from nothing carried in. Not done: no second reader has read them; the plan reviewer reads a
sample, as the spec says.

## 3. What a delivery phase takes in today, like for like

The spec's 145,072 is three skill bodies. A delivery phase that follows the skills as written also takes in
what they tell it to read. By `wc -c`, 2026-12-27:

| File | Bytes | Why a delivery phase reads it |
|---|---|---|
| `using-keel/SKILL.md` | 7,064 | the entry skill |
| `keel-orchestrator/SKILL.md` | 97,944 | the dispatcher |
| `keel-run-phase/SKILL.md` | 40,064 | the eight gates |
| `keel-project-context/SKILL.md` | 16,806 | Step 0.6 grounding, and the only place the index rebuild command is written |
| `references/actor-recipes.md` | 7,755 | Step 2: "load exactly one actor recipe per phase" |
| `templates/PLAN_REVIEW_BRIEF.md` | 10,525 | filled at gate 3 |
| `templates/VERIFIER_BRIEF.md` | 9,668 | filled at gate 5 |
| `templates/DECISION_BRIEF.md` | 11,425 | filled before the human gate's question |
| `templates/PHASE_PROMPT_TEMPLATE.md` | 5,523 | the next phase's prompt, at gate 8 |
| sum | 206,774 | |

The same nine with `keel-plan-workstream/SKILL.md` (43,405), `SPEC_TEMPLATE.md` (9,696) and
`FIXED_CHECKS_PLAN.md` (3,607), less nothing, are what a planning phase takes in: 263,482.

## 4. How the baseline sessions took the templates in

`template_use.py` and `template_use2.py` in the scratch folder read the six baseline transcripts and print
counts, fixed labels and sizes only. They show that W96.0 alone read template files with the Read tool
(6 reads, the figure `record/W100/W100.1-before.md` section 1 gives as 86,723 bytes), and that the other
five sessions took `VERIFIER_BRIEF.md`, `PLAN_REVIEW_BRIEF.md`, `PHASE_PROMPT_TEMPLATE.md` and
`DECISION_BRIEF.md` in through a shell command that printed the file: results of 9,667 to 9,776 bytes for
the verifier brief, 10,524 for the plan review brief, 5,522 for the prompt template, and up to 27,936 for
one call that printed several.

What this means: `scripts/keel-session-measure.py` counts a file under a skill folder only when the Read
tool read it, so decision D1's "before" figure leaves out template text that five of the six sessions did
take in, and a layout that only moved text from skill bodies into files printed by a shell command would
pass D1 while the session's context did not shrink. The layout is therefore budgeted on every file a
session is told to take in, whichever tool it uses, and section 3 of the record says so.

Positive control: the scripts report 6 Read-tool reads for W96.0, the count the W100.1 record holds for
it, and 0 for W98.1, which that record also gives as 0. A script that could not see Read-tool reads would
print 0 for W96.0.

## 5. What the layout rests on

- **A skill body of 39,093 bytes came back whole after every compaction, and the one of 97,154 came back
  cut to 60,114** (`record/W100/W100.1-before.md` section 3). Where between the two sizes the cut begins is
  not measured. Every body in the layout is budgeted under 39,093.
- **No file read comes back after a compaction** (same section: 0 of 5 to 19). So a rule every run needs
  stays in a body, and a file read on an occasion has a line in the body that names it and its occasion,
  which does come back.
- **A helper's start is set by its type** (section 4 of that record): 128,367 to 142,611 bytes for the
  default type, 48,802 and 42,588 for the two plugin types that declare their tools. No plugin of keel
  ships an agent definition (`git ls-files 'plugins/*/agents/*' | wc -l` printed 0; control: `git ls-files
  'plugins/*/skills/*/SKILL.md' | wc -l` printed 11). What a keel-shipped definition would start at is
  unmeasured.
- **Three bodies and their gate files fit the ceilings only if the briefs stop passing through the
  session.** The four briefs under `keel-run-phase/templates/` are 29,709 bytes; the layout has the helper
  read its brief itself. Whether a helper told to read a file first does so every time is unmeasured.

## 6. Scripts and tool output that read or name a skill file

Listed in the record's section 3, from `git grep -l -i -E 'skills|SKILL' -- scripts .githooks .github
.claude`, which printed 20 paths at exit 0, all under `scripts/`: `check-suite-docs.ps1`,
`gen-suite-docs.ps1`, `keel-session-measure-fixture/session.jsonl`,
`keel-session-measure-fixture/sizes.txt`, `keel-session-measure.py`, `keel-session-start.ps1`,
`test-concurrent-writes.ps1`, `test-dashboard-runner.ps1`, `test-dashboard-sessions.ps1`,
`test-dashboard.ps1`, `test-dispatch-check.ps1`, `test-history-ids.ps1`, `test-items.ps1`,
`test-ordered-plan.ps1`, `test-outward-guard.ps1`, `test-plugins-gate.ps1`, `test-quarantine.ps1`,
`test-rule-hooks.ps1`, `test-shared-progress.ps1`, `test-signal-judgement.ps1`. Each was read at the
matching lines to say what it does with a skill file. Positive control: `git grep -c -i 'keel-state' --
scripts .githooks .github .claude | wc -l` printed 18, so the search reaches those folders; a search
that reached nothing prints 0. Not covered by this search: a script that reaches a skill file without
either word in its text, which is why the record's list also names the three scripts that walk every
tracked file.

Positive control: `python sections.py` printed `TOTAL files=24 headings=237 bytes=379728`, the spec's three
figures; with a heading pattern that cannot match (seven `#`) it prints `headings=0`.
