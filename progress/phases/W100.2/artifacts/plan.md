# W100.2 - plan

Written 2026-12-27 on the tree at commit `67b97da`, and rewritten the same day after each of two plan reviews
(the findings of both and the answer to each are at the end). The checks are the eight of the spec,
`plan/workstreams/W100_what-every-session-carries-cut-down.md`, phase W100.2. Nothing under `plugins/` or
`scripts/` changes.

## Changes

1. **New file `record/W100/W100.2-layout.md`**, the phase's one output: five sections as the spec orders
   them, and an appendix holding seven trial rewordings. It names `67b97da` as the commit its headings, bytes
   and sizes were taken at.
2. **Three additions to the spec.** A dated Decision row, D12, recording the operator's answer at this
   phase's plan gate on what the ceilings of D2 are counted over, with the amended first clause of check
   W100.2-C4. And two dated `SUPERSEDED` lines, each directly beneath a check's declaration in section 5:
   one beneath W100.2-C3 and one beneath W100.2-C8 (texts below). Nothing else in either declaration
   changes.
3. **The enact commit**, after the operator's approval at the human gate: the record, the spec with its two
   lines, and the phase's gate artifacts and progress files under `progress/phases/W100.2/`, staged by path,
   committed and pushed to `main`. This session amends no check of a later phase. If the operator changes a
   ceiling of decision D2, the delivery record says so in one line and a re-plan phase is registered, as the
   phase prompt directs; the re-plan, in a session of its own, amends the spec.
4. **The record commit**, after the enact gate is recorded: `delivery-record.md` and `enact-record.md`, one
   line in the spec's section 5 naming the delivery record (or the record appended, as the skill in force
   says), `plan/prompts/W100.3-prompt.md` written and registered, and `reference/INDEX.md` rebuilt; staged
   by path, committed and pushed to `main`. If the operator changes a ceiling of D2, or
   decides that the map shows half is not reachable, no prompt is written: a re-plan phase is registered
   with `add-phase -Kind replan` in its place, as the phase prompt directs.

No other file is written. The record is generated: `build.py` in the phase's scratch folder
(`%USERPROFILE%\.keel\projects\keel\phases\W100.2\scratch\`) reads `sections.tsv` (the byte split of the 24
files), the annotation files under `ann\` (one row per section, the question items, the layout's files and
caps, and `leave.txt`, which names by paragraph the text that leaves each shortened section), the hand-written
prose under `parts\` and the seven trial files under `trials\`, checks them against the 24 files, and writes
the whole record to `W100.2-layout.md` in that folder. Every figure in the prose is a placeholder the script
fills, so the prose and the tables cannot disagree. The current output is there for the plan reviewer to
read: 236,711 bytes, `build.py` exit 0 with `problems 0`.

## What changed after the first plan review

The first plan set every budget by judgement so that the sums came in under the spec's ceilings. The review
found that the budgets could not hold what the rows said they kept. The design now rests on measurement:

- **"After the moves" is computed.** For each file: its bytes today, less the paragraphs and table rows
  `leave.txt` sends elsewhere (sizes taken by `paras.py`, which splits each section into paragraphs whose
  bytes sum to the section), plus whole sections and paragraphs arriving, plus the lines left under moved
  headings (estimates) and the text section 4 adds (measured from its quoted blocks), listed, 12,106 bytes in all, with seven sections at the size of
  a trial rewording written in full.
- **Seven trials.** The four longest kept sections of `keel-orchestrator/SKILL.md` and three of
  `keel-run-phase/SKILL.md` were reworded with every rule kept: 44,512 bytes of text that stays became
  26,614, a cut of 40%. They are in the record's appendix for the operator and the reviewer to judge.
- **The result.** The three bodies a delivery phase loads come to 81,712 bytes after the moves, against
  145,072 today and a ceiling of 72,536. The four of a planning phase come to 111,575 against a ceiling of
  94,238. Half is not reached by moving text.
- **The caps are set at the ceilings all the same** (4,700 + 36,000 + 31,800 = 72,500; with 21,700 for
  `keel-plan-workstream/SKILL.md`, 94,200), and the record shows for each file the rewording its cap still
  needs: 10%, 13% and 9% of the three bodies, and 27% of `keel-plan-workstream/SKILL.md`, none of whose
  sections was trialled. That the caps can be met without removing a rule is labelled unmeasured.
- **The ceilings go to the operator.** Decision D2 of the spec (proposed by the planning session, approved
  with the spec as a whole) says that if the map does not show half reachable without losing a rule, this
  phase says so and the operator decides. The record's section 3.9 puts three options: keep the ceilings as
  caps the build must meet; set them at the measured figures, which a re-plan phase would write into D2 and
  the checks that quote 72,536 and 94,238; or name rules to remove (the record names none).

## What the record says

### Section 1, the map

261 rows: 237 headings and 24 opening sections. By mark: keep 168 rows (147,014 bytes today), shorten 77
(180,707), move 14 (47,885), merge 2 (4,122), drop 0; the bytes sum to 379,728. Three rows remove a rule:
two remove the copying of the delivery record into the spec (`keel-run-phase/SKILL.md` and
`SPEC_TEMPLATE.md`), which the spec of W100.3 already decided, and one changes who reads the actor recipe
file (`keel-orchestrator/SKILL.md`, Step 2: only a phase whose actor is self or external, or whose check
names a surface). Of the other 76 shorten and merge rows, 51 read `wording only` and 25 read `wording only`
followed by the bytes that leave the section and the file they go to.

Declared readings, each stated in the record's legend:

- **shorten** means the section stays under its heading in fewer bytes: text leaves for the file the reason
  names, or is reworded, or both.
- **`wording only`** means no rule is removed from the layout. Where text leaves the body for an occasion or
  rationale file, the cell says so with its bytes, and every question item whose text moves is marked with
  the file it is found in afterwards (30 of 349 items).
- **A row for a heading line inside a template's code block** is a row like any other; there are seven.
- **A row marked move leaves one line under its old heading** naming the file it went to.

### Section 2, the question lists

54 questions and 348 items over the 24 files. The sixteen questions of W100.3 are re-taken in a table of
their own, each with where its items stand today and after the layout: every item was found; question 12 is
corrected (the skill's sentence also holds "agreed"), and questions 3 and 4 each gain an item.

### Section 3, the layout

38 files where there are 24: the 24 stay at their paths and 14 are new, all under a `references/` folder.
No `published-text.md`: everything a session acts on in that section stays in the body. No text of a skill
that phase W100.4 changes is written into a folder that phase W100.3 changes.

- **3.1** the three kinds of file (body, occasion file, rationale file), the helper that reads its own brief,
  the gate table stated once.
- **3.2** every file with today's size, the measured size after the moves, its budget (the cap), the
  rewording the cap still needs, and who reads it when; the table of estimated added text; the eleven
  description budgets (7,355 against a ceiling of 7,388) as a table; the agent definition.
- **3.3** two tables. The first is the spec's two ceilings over the bodies they were set on. The second is
  everything a session of each of the seven kinds takes in, with what such a session takes in today (206,774
  for a delivery phase, 263,482 for a planning phase, the figures of `investigation.md` section 3). Then the
  comparison with decision D1, which the record states is not shown met: at the caps the six baseline rows
  average 96,992 against D1's line of 91,602.
- **3.4** the ten cited headings of the spec, each quoted in full with its file and what happens to it, and
  nine further cited places found by searching the 24 files for quoted headings.
- **3.5** the compaction paragraph, citing `record/W100/W100.1-before.md` section 3 (60,114; 97,154 and
  97,168; 39,093; 105,428; 0 of 5 to 19 reads).
- **3.6** the helper paragraph, citing its section 4 (128,367 to 142,611; 130,372; 48,802 and 42,588; 21,357;
  0.4854 and 0.0061 US dollars), and the cost of an agent definition, the design charter's P12 among it.
- **3.7** the design charter's eleven questions, numbered and answered.
- **3.8** every script that reads a skill file: the 20 paths `git grep -l -i -E 'skills|SKILL' -- scripts
  .githooks .github .claude` printed, `scripts/keel-plugins-gate.ps1`, and the four wrappers under `plugins/`.
- **3.9** what the operator decides: the layout, the ceilings, the helper that reads its own brief, the
  agent definition, and the eleven reports.

**What check W100.2-C4 counts, put to the operator at this gate.** The check says "the files a delivery
phase loads total 72,536 bytes or less" and gives as its control today's figures of 145,072 and 188,477, which
are the sizes of three skill bodies and of four; the spec's opening calls those "the three skill bodies a
phase session loads". The spec also asks the layout to list, for each kind of session, "the files it loads
when nothing exceptional happens", and that list holds three more files a delivery phase reads at its gates.
Counted over the three bodies, the caps sum to 72,500. Counted over the six files, they sum to 87,800. The
check was written from decision D2, so which count it means is the operator's to say, and the second plan
review classed it so. The question was put to the operator before this gate's verdict, and they chose the three bodies; the answer is
recorded under "The operator's answer at the plan gate" below, and the record and the verifier's brief
follow it.

### Section 4, the eleven reports

One row each, with drafted text in a quoted block and the layout file it lands in. No decline is proposed by
this session; each row gives the operator the choice. S0202's row names the map and the rationale files for
its second half and, for its first, decision D6, by which the operator already answered it as not reachable;
nothing on that half is asked again.

### Section 5, what a phase writes

Sizes by `wc -c` of four specs, four prompts and each gate artifact of the six baseline phases, and what the
layout makes lighter: the delivery record no longer copied into the spec, and shorter spec and prompt
templates (caps of 8,000 and 5,000, both labelled unmeasured).

## The two `SUPERSEDED` lines

**Beneath W100.2-C3.** The check says every item names a heading. 23 of the 24 files hold text before their
first heading (`awk -F'\t' '$2==0 && $3>0' sections.tsv | wc -l` printed 23; the one that does not is
`references/actor-recipes.md`), and the 11 skill bodies open with a `description:` there (`head -1` of each
prints `---`, 11 times). An item read from that text has no heading to name; 18 items are so read. The line:

> SUPERSEDED 2026-12-27 (W100.2): 23 of the 24 files hold text before their first heading, the eleven
> `description:` lines among it, and an item read from that text has no heading to name. Replacement: such an
> item names an opening string of that text (`description:` for a `SKILL.md`, the title line of a template's
> opening comment), and `grep -c -F` of that string in its file prints 1 or more; every other item names a
> heading, as written.

**Beneath W100.2-C8.** The check reads `git diff --name-only <base commit> HEAD -- plugins scripts`, with the
control "the same command over `record` lists the record". The verifier runs before the enact commit, when
`HEAD` is still the base commit: `git rev-parse --short HEAD` prints `67b97da`, so the command compares a
commit with itself and prints nothing whatever was changed, and its control prints nothing too. The line:

> SUPERSEDED 2026-12-27 (W100.2): at verify `HEAD` is still the base commit, so this compares a commit with
> itself and its control prints nothing. Replacement, run in the working tree after `git add -N
> record/W100/W100.2-layout.md`: `git status --short -- plugins scripts` and `git diff --name-only 67b97da --
> plugins scripts` each print nothing; control: `git status --short -- record` lists the record. The form as
> written is answered in the delivery record, after the enact commit.

## Each check, and the control run for it

Controls were run on 2026-12-27 against the generated record in the scratch folder, after its last build.

| Check | How it is decided | Control run, and what a broken instrument prints |
|---|---|---|
| W100.2-C1 | heading lines of each file by `grep -E '^#{1,6} '` against the record's rows for that file, both ways; each file's row bytes summed against `wc -c`; every row with a mark and, unless drop, a file and heading | `grep -c -E '^#{1,6} '` printed 24, 18 and 15 for the three files the spec names and 237 over all 24; `wc -c` of the 24 summed to 379,728. Section 1 of the record holds 261 rows by `grep -E '^[|] [0-9]+ [|]' \| wc -l` over its lines. `build.py` refuses a file whose rows do not sum to its size, and a section with no row |
| W100.2-C2 | rows marked shorten or merge, and those among them whose last cell neither lists a rule nor reads `wording only` | 79 rows match `[|] (shorten\|merge) [|]`; 76 end in `wording only`, alone or followed by the bytes that leave; 3 name a removed rule; 0 end in an empty cell. Control: the empty-cell pattern `[|]  [|]$` over the keep and move rows prints 182, so it can see an empty cell |
| W100.2-C3 | per file, the count of questions; each item's heading by `grep -c -F` in its file, or its opening string under the `SUPERSEDED` line; the shorten and merge rows against the headings items name; the sixteen-question table | `grep -c -F 'Gate 5' plugins/keel-workflow/skills/keel-run-phase/SKILL.md` printed 1 and `grep -c -F 'Gate 9'` on the same file printed 0. `build.py` checks the same over the data and exited 1 while `keel-documents/SKILL.md` held two questions |
| W100.2-C4 | arithmetic over the budget column, counted as decision D12 says; the description table; the two template budgets; each map destination looked up in the layout's file list | the first table of section 3.3 prints today's 145,072 and 188,477 beside budgets summing to 72,500 and 94,200; the descriptions sum to 11,083 today by `grep -m1 '^description:' <file> \| wc -c`, and to 7,355 as budgeted; `build.py` refuses a destination the layout does not list and a budget sum over its ceiling |
| W100.2-C5 | counting the seven kinds, the ten headings, the eleven answers; the figures looked up in `record/W100/W100.1-before.md` | the second table of section 3.3 has seven rows; section 3.4 numbers ten headings; section 3.7 numbers eleven answers. The figures cited were read in W100.1's record at the investigate gate: 60,114 and 39,093 in its section 3, 48,802 and 142,611 in its section 4 |
| W100.2-C6 | `grep -o -E 'S0(174\|176\|177\|179\|180\|181\|182\|190\|202\|207\|209)'` over section 4, `sort -u \| wc -l` | printed 11 over the generated record's section 4; a table without one report prints 10 |
| W100.2-C7 | `wc -c` of each file section 5 names | `wc -c plan/workstreams/W96_pushes-stop-waiting-on-unchanged-code.md` printed 34342, the figure in the section |
| W100.2-C8 | the replacement in its `SUPERSEDED` line | `git status --short -- plugins scripts \| wc -l` printed 0 and `git diff --name-only 67b97da -- plugins scripts \| wc -l` printed 0; control: `git status --short -- progress \| wc -l` printed 5, so the command sees a changed folder |

Not covered by any check, as the spec's own table says: whether each of the 261 marks is the right one. The
plan reviewer reads a sample; the operator decides on the layout.

## What goes to the operator at the human gate

In plain words, one question at a time, recommendation first:

1. The layout as a whole, with the one rule it removes that the spec had not decided (who reads the actor
   recipe file).
2. The two ceilings: keep them as caps, set them at the measured figures (by a re-plan), or name rules to
   remove.
3. The helper that reads its own brief.
4. The agent definition, a new kind of file in keel, which the design charter's P12 answers no by default.
   No check of phase W100.3 refuses it; an approval is recorded in the delivery record and carried into that
   phase's prompt. With it the helper figure for W100.3's seventh check is 60,000 bytes; without it, 130,372.
5. Each of the eleven reports.

Also shown: the two `SUPERSEDED` lines, what the ceiling is counted over as answered at the plan gate, the
questions this session answered for itself, and the friction entries.

## The operator's answer at the plan gate

Asked on 2026-12-27 as one question in plain words, with three options: count each ceiling over the skill
bodies its figure was derived from (recommended); count every file a delivery phase reads at its gates against
72,536, under which the layout's budgets do not pass; or count those files against half of what a delivery
phase takes in today, which changes the figure by a re-plan. The question said that the first reading is the
one under which the draft passes, and that the layout does not show decision D1 met.

The operator's reply: "proceed with recommendation". The ceilings are counted over the skill bodies. It is
recorded in the spec as decision D12, a dated row labelled as the operator's, which names D2 as the row it
follows and gives the amended first clause of check W100.2-C4. No check of a later phase is rewritten.

## Plan review, round 1

Fifteen findings, returned as findings and not as a verdict. Each, and what was done:

1. **The budget of `keel-plan-workstream/SKILL.md` (16,800) could not hold what its rows keep.** Accepted.
   Measured after the moves: 28,736. The cap is 21,700, and the record shows the 24% of rewording it needs
   as unmeasured.
2. **The budget of `keel-orchestrator/SKILL.md` (26,500) could not hold what its rows keep.** Accepted.
   Measured after the moves, with four sections trialled: 41,036. The cap is 36,000 (12% more rewording).
3. **The budgets of `keel-run-phase/SKILL.md` (27,200) and `DECISION_BRIEF.md` (3,000) the same.** Accepted.
   Measured: 35,016 with three sections trialled, cap 31,800; and 4,294 with every comment out and 500 bytes
   of lines in their place, cap 4,300.
4. **The session lists left out files sessions read**, in a project that shares its progress and in a
   planning phase that writes Decision rows. Accepted. What a shared project prints in ordinary work stays in
   the body (six table rows and the paragraph on where artifacts go); the label every Decision row opens
   with stays in the body; the occasion files are listed with their caps as what a session adds on an
   occasion.
5. **Moving the signals section dropped "Do not re-run a stage whose verdict is already recorded", and two
   rows left rules out.** Accepted. That paragraph stays in the body, under Step 0; the rows for Step 5 and
   for ending a session now name every rule they keep, and items were added for each.
6. **Step 2 was marked keep though its text changes, and the surface recipes were out of reach.** Accepted.
   The row is shorten, names the rule it removes, and sends a phase whose check names a surface to the
   recipe file.
7. **Step 0.5 left no line though `keel-close-workstream/SKILL.md` cites it, and nine cited places were not
   handled.** Accepted. Every moved heading keeps its heading over one line, and the record's section 3.4
   lists the nine.
8. **`wording only` was used for text moved to files a session does not load.** Accepted. The cell now adds
   the bytes that leave and where they go, and the items whose text moves are marked with the file.
9. **The anchor for an item before a first heading needs a `SUPERSEDED` line.** Accepted; the line is above.
10. **The description budgets were not in the layout.** Accepted; they are a table in section 3.2.
11. **The sixteen-question table was not drafted.** Accepted; it opens section 2.
12. **The plan did not name the ten headings in full or the scripts list.** Accepted; sections 3.4 and 3.8.
13. **Six rows carried text of files phase W100.4 changes into folders phase W100.3 changes.** Accepted. Each
    of those texts stays in its own skill; the copy of the signals rules in `keel-close-workstream/SKILL.md`
    is deleted there and nothing is written into the orchestrator's folder.
14. **The enact push comes before the record gate, so one commit cannot hold both.** Accepted; two commits,
    as Changes 3 and 4 say.
15. **The agent definition is a new thing under the design charter's P12 and lies outside W100.3's listed
    folders; that is the operator's to decide.** Accepted, and not decided here: it is the fourth thing put
    to the operator, with the dated row its approval would need.

Of the fifteen, four were in a measured fact (1, 2, 3 and 10); the rest were in the plan's structure or its
wording. The reviewer's own figures were re-taken and not carried: its 3,779 bytes for `DECISION_BRIEF.md`
without comments was re-measured by `build.py` as 3,794 (11,425 less the comments it finds), and the caps
rest on the re-measurement.

## Plan review, round 2

Nine findings from a second fresh reviewer. Each claim it made was re-taken before being acted on.

1. **What the ceiling check counts is a reading of decision D2, and the operator's.** Accepted as theirs to
   say. Re-taken: the spec uses "loads" both for the three skill bodies (its opening) and for the layout's
   per-kind lists. Put to the operator at this gate; the record's section 3.9 now lists it as a decision of
   its own and repeats that decision D1 is not shown met.
2. **The row for report S0202 left its first half open, against decision D6.** Accepted. Re-taken: D6 reads
   "answered as not reachable, by this decision", and is the operator's. The row and its paragraph now say
   so and ask nothing.
3. **The text section 4 adds was counted for one file only.** Accepted. The blocks are now measured by
   `build.py` from the quoted blocks themselves and added to each file they land in. Re-taken figures:
   `keel-plan-workstream/SKILL.md` 29,863 after the moves (the reviewer's figure, reproduced), the plan
   review brief 11,462 against a cap raised to 11,600, the three delivery bodies 81,712 and the planning
   four 111,575.
4. **The record offered the first option on a rule the spec does not hold.** Accepted. Re-taken: the spec
   has no rule that stops a build which cannot meet a cap. The record now says so and proposes one.
5. **Two rules are removed and the record's summary said one.** Accepted. The head, section 5 and section
   3.9 name both.
6. **The plan would have amended later phases' checks without a re-plan.** Accepted. Re-taken in the phase
   prompt: a changed ceiling is one line in the delivery record and a registered re-plan. Changes 3 and 4
   now say that, and the agent definition needs no check amended.
7. **Two figures for a helper's start let the later check pass either way.** Accepted. One figure for each
   answer the operator can give: 60,000 with the definition, 130,372 (the one-line probe) without.
8. **The bytes of the table rows that leave Step 0 were typed, and wrong.** Accepted. `build.py` now finds
   the rows by how each line starts and computes their bytes; each prefix must match one line.
9. **Two of the rows sent away are printed in ordinary work.** Accepted. `unowned:` and `your last
   handoff:` stay in the body, the trial holds them word for word, an item was added for them, and seven
   rows leave where nine did.

Of the nine, two were in a measured fact (3 and 8).

## After the verify rounds: figures that moved

The figures above are the plan's, as written before verify. Six verify rounds each passed the eight
checks and failed on a statement or an item outside them, and the repairs moved some figures. As the record stands
(236,711 bytes, 349 items, 30 of them marked "after the layout"):

- The three bodies of a delivery phase come to 81,512 bytes after the moves (81,712 above), and the four of
  a planning phase to 111,375 (111,575 above): a table row counted twice in `keel-orchestrator/SKILL.md`
  (200 bytes) was taken out.
- `keel-project-context/SKILL.md` is 7,185 after the moves and `keel-dashboard/SKILL.md` 12,293: the four
  lines left where their sections move (250 bytes each, estimated) were not counted before.
- The three rationale files each gain the 414 bytes of their opening, measured from section 4's block.
- The text files gain that no section supplies is 14,148 bytes in all (12,106 above).
- The comparison with decision D1 is over the three baseline sessions that did not compact, which is what
  the 183,205 average is taken over: their three rows average 106,183 at the caps and 122,598 after the
  moves (96,992 and 110,256 above were averages of six rows).

No cap changed.

The seventh verify round is a closed round, decided by the operator on 2026-12-28 ("proceed with
recommendation", to the question whether to run the last round so that only the eight checks and the lines
changed since round 6 can fail it): anything else a reader finds is listed in the verify report and answered
in the delivery record. The eight checks are unchanged.
