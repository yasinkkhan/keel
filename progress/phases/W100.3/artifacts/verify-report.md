# Verify report - W100.3

Round 2, 2026-12-28. Run by a fresh helper whose first tool call was a Read, whole, of
`keel-run-phase/templates/VERIFIER_BRIEF.md` in the worktree. It replaces round 1's report.

Short names: **the worktree** is `%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\keel`, branch
`w100.3-build`, HEAD `37a0336`, the build staged in its index and nothing unstaged (`git diff
--name-only` there printed nothing, before and after the suites). **The project folder** is a working
copy on `main` at `37a0336`. **The record** is `record/W100/W100.2-layout.md`. **My scratch** is
`%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\verify-2\`. A skill file is named from
`plugins/keel-workflow/skills/`. Every command below was run in this round; nothing is carried from
round 1 except where a line says so.

Positive control: four instruments were each run where the thing looked for is known to stand and where it is known not to. (1) My pointer instrument `ptr3.py`, which starts from every double-quoted span and looks it up byte for byte in every heading, printed on the project folder at `37a0336` two `DASHONLY` rows, the pointer in `DECISION_BRIEF.md` and the pointer in `SPEC_TEMPLATE.md` that the record names as broken at the base, and on the worktree `DASHONLY=0`; so it finds a pointer written with a hyphen where the heading holds a long dash, and stops finding both once repaired. (2) `ptr2.py`, an instrument of another kind (it starts from the headings), printed `GONE=2` for the same two on the base and `GONE=0` on the worktree. (3) The block counter `c8.py` printed `built=1 base=0` for each of the ten blocks, `built=1` for a sentence read in the built `VERIFIER_BRIEF.md` and `built=0` for a marker that stands nowhere. (4) The heading comparison `c3.py`, given the base commit in place of the build, printed `base files differing from planned list (expect 1, actor-recipes): 1`. The search behind the CORRECTED line of C3 (0 matches in the record) printed 2 and 3 matches for the same two patterns over the spec, so the patterns match where the words stand.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W100.3-C1 | PASS | run-by: agent | `wc -c` in the worktree: 4399 + 36829 + 30985 = 72213, under 72,500 and 72,536; the staged blobs are the same three sizes. Control at `acea803`: 7064, 97944, 40064 (145,072). Evidence 1. |
| W100.3-C2 | PASS | run-by: agent | `git ls-files` lists 18 `.md` files under the three folders, the 18 of section 3.2 of the record, both ways; each at or under its budget, the three bodies against decision D18's figures. Control at `acea803`: 9 files. Evidence 2. |
| W100.3-C3 | PASS | run-by: agent | The replacement passes both clauses (100 heading rows each found 1 time; 18 files, 124 heading lines, 0 files differing). The CORRECTED line's measurement holds: `headed` and `its rule.s heading` each occur 0 times in the record, flattened. The three other measurements of the SUPERSEDED line hold. Evidence 3. |
| W100.3-C4 | PASS | run-by: agent | A fresh comparison, not round 1's: 230 items as my two helpers split them (148 for reader A, 82 for reader B), 226 held under their question, 3 held under another question of the same reader, 1 behind a pointer line and found where the record says. 0 missing, 0 partial. Evidence 4. |
| W100.3-C5 | PASS | run-by: agent | First clause: `cited.py` printed `in-headings=1` on all twelve lines. Second clause: three instruments of three kinds over the 33 files (`pointers.py` `MISSING=0 NOFILE=0`; `ptr2.py` `GONE=0`; `ptr3.py` `DASHONLY=0`), and the 50 quotations `ptr3.py` could not place in a heading were read by hand: none is a pointer to a heading its target lacks. `SPEC_TEMPLATE.md` now cites the heading as it is written. Evidence 5. |
| W100.3-C6 | PASS | run-by: agent | `reader-c-answer.md` answers "one line, added to the spec's section 5, naming the path of the delivery record". The sentence it quotes stands 1 time in the built `keel-run-phase/SKILL.md`; the control sentence stands 1 time at `acea803` and 0 times in the build. Evidence 6. |
| W100.3-C7 | PASS | run-by: agent | A new probe this round: a helper of a byte-for-byte copy of the definition (1174 bytes, `cmp` exit 0), started from the project folder with the one-line brief: `request_bytes=41989`, under 60,000; the session's cost 0.011667025 US dollars, under 0.50. No permission-bypass flag was passed. Evidence 7. |
| W100.3-C8 | PASS | run-by: agent | Ten blocks, each 1 time in its file in the worktree and 0 times at `37a0336`, by `blocks.py` and by `c8.py`; each also 1 time in section 4 of the record. Evidence 8. |
| W100.3-C9 | INCONCLUSIVE | run-by: agent | Declared `post-enact` by the spec: a report is resolved against a released version, and closing its issue is asked at the enact step. Not run. |
| W100.3-C10 | PASS | run-by: agent | Every figure of the entry `## marketplace 0.106.0 - 2026-12-28`, taken from the entry as it now reads, equals its command. "Two rules were removed, named below": 2 map rows of the nine files name a removed rule, and the entry's bullet names those two. Evidence 10. |
| W100.3-C11 | INCONCLUSIVE | run-by: agent | Declared `post-enact` by the spec: the suites run, the tag and `release` all follow the push. Not run. |
| W100.3-C12 | PASS | run-by: agent | `git diff --cached --name-only 37a0336 -- plugins` lists 20 paths, the 19 of the first SUPERSEDED line and `keel-plan-workstream/templates/SPEC_TEMPLATE.md`, no `.ps1`; that file's diff is 1 line removed and 1 added, each naming "Step 3.5"; 0 `description:` lines differ in the eleven `SKILL.md` files. Both SUPERSEDED lines' measurements hold, one in part unmeasurable now (evidence 12). |
| W100.3-C13 | PASS | run-by: agent | `git status --short -- plugins` in the project folder printed nothing at the start of this round, after the probe and at the end; in the worktree `git status --short -- plugins` lists 20 staged files. Evidence 13. |
| W100.3-C14 | PASS | run-by: agent | In the worktree: `check-suite-docs.ps1 EXIT=0`, `test-history-ids.ps1 EXIT=0`, `test-plugins-gate.ps1 EXIT=0`, `check-suite-docs.ps1 -CommitGate EXIT=0`. Evidence 14. |

## Overall
INCONCLUSIVE - twelve checks pass and none fails; C9 and C11 are INCONCLUSIVE because the spec declares them `post-enact`, and nothing else stands between this build and a pass.

## Evidence

### 1. C1

In the worktree:

```
$ wc -c plugins/keel-workflow/skills/using-keel/SKILL.md plugins/keel-workflow/skills/keel-orchestrator/SKILL.md plugins/keel-workflow/skills/keel-run-phase/SKILL.md
 4399 plugins/keel-workflow/skills/using-keel/SKILL.md
36829 plugins/keel-workflow/skills/keel-orchestrator/SKILL.md
30985 plugins/keel-workflow/skills/keel-run-phase/SKILL.md
72213 total
```

`git cat-file -s :<path>` for the same three printed 4399, 36829, 30985. `git show acea803:<path> | wc
-c`: 7064, 97944, 40064. The same at `37a0336`: 7064, 97944, 40064.

### 2. C2

`git ls-files` of `*.md` under the three skill folders in the worktree, piped to `wc -c`, printed, whole:

```
 36829 plugins/keel-workflow/skills/keel-orchestrator/SKILL.md
  6923 plugins/keel-workflow/skills/keel-orchestrator/references/actor-recipes.md
  3993 plugins/keel-workflow/skills/keel-orchestrator/references/decisions.md
  2692 plugins/keel-workflow/skills/keel-orchestrator/references/items.md
  4428 plugins/keel-workflow/skills/keel-orchestrator/references/new-work.md
 25930 plugins/keel-workflow/skills/keel-orchestrator/references/rationale.md
  5678 plugins/keel-workflow/skills/keel-orchestrator/references/replanning.md
  8145 plugins/keel-workflow/skills/keel-orchestrator/references/shared-progress.md
  7562 plugins/keel-workflow/skills/keel-orchestrator/references/signals.md
  4290 plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md
 30985 plugins/keel-workflow/skills/keel-run-phase/SKILL.md
  5931 plugins/keel-workflow/skills/keel-run-phase/references/rationale.md
  3791 plugins/keel-workflow/skills/keel-run-phase/templates/ADVISOR_BRIEF.md
 10711 plugins/keel-workflow/skills/keel-run-phase/templates/PLAN_REVIEW_BRIEF.md
  5143 plugins/keel-workflow/skills/keel-run-phase/templates/TRANSCRIPT_BRIEF.md
  8858 plugins/keel-workflow/skills/keel-run-phase/templates/VERIFIER_BRIEF.md
  4399 plugins/keel-workflow/skills/using-keel/SKILL.md
  2151 plugins/keel-workflow/skills/using-keel/references/no-project.md
178439 total
```

The staged blob of each, by `git cat-file -s`, is the same size as the file on disk, all 18. Budgets,
read this round from the table of section 3.2 of the record, with decision D18's three figures for the
bodies, in the order of the listing: 36,900; 7,000; 4,000; 2,700; 4,500; 26,000; 5,800; 9,600; 7,600;
4,300; 31,000; 6,000; 4,600; 11,600; 5,200; 10,400; 4,600; 2,400. Each file is at or under its
figure; the closest are `decisions.md` (7 under), `items.md` (8 under) and `DECISION_BRIEF.md` (10
under). The 18 paths are the 18 rows of that table under the three folders. Control: `git ls-tree -r
--name-only acea803` over the three folders, `.md` only, printed 9 paths (the three bodies,
`actor-recipes.md`, `DECISION_BRIEF.md` and the four briefs).

### 3. C3

`python c3.py <project folder> <worktree>` (round 1's script, read before use and copied into my
scratch; it parses the map rows of the nine files from the record and compares heading lines), exit 0.
Its summary lines, whole; the 18 rows it prints under clause 1 and the 18 under clause 2 are in my
scratch as `c3.out`, and every one of the 18 clause 2 rows ends `SAME`:

```
rows=109  no-heading=9  heading=100  count!=1: 0  marks={'shorten': 35, 'keep': 65, 'move': 7, 'merge': 2}
files=18 heading lines=124 files differing=0
== control: same comparison with the base commit as the build
  base differs: keel-orchestrator/references/actor-recipes.md
base files differing from planned list (expect 1, actor-recipes): 1
```

**The dated lines beneath the check, re-taken.**

- CORRECTED line: "a search of the whole record, flattened, for `headed` and for `its rule.s heading`
  prints nothing". Holds. `tr '\n' ' ' < record/W100/W100.2-layout.md | tr -s ' ' | grep -o -iE
  'headed' | wc -l` printed 0, and the same with `'its rule.s heading'` printed 0. Control: the two
  patterns over the spec printed 2 and 3. A wider search of the record for how an entry is headed
  found only "reads the rule's entry first" and "that rule's entry here first", which name an entry
  and say nothing of its heading.
- CORRECTED line: the heading is this phase's `plan.md`, under "How text moves". Holds: the plan,
  flattened, holds "headed with the heading of the section the reasoning left" 1 time. Decision D18
  reads "each under its section's heading". "The 17 heading lines of the two rationale files": 7 and
  10 in `c3.out`.
- SUPERSEDED line, the three measurements the CORRECTED line leaves standing: section 3.4 of the
  record reads "a heading that is cited keeps its text, in the file it is in today ... or the heading
  stays with one line under it naming the file the section moved to" (read); `rows=109 no-heading=9`
  above, and no row is marked drop; and the table of section 3.2 marks nine files under the three
  folders `new` and names no heading (read).

The wrong sentence of the SUPERSEDED line stays in the spec with the correction beneath it, which is
the form the built `keel-orchestrator/references/decisions.md` gives for a line measured wrong.

### 4. C4

**What I re-took, and how.** The two reader files are the ones round 1 read (their modification
times, 14:40 local, are before round 1's report and before the repair; every one of the 18 built files
but `decisions.md`, `new-work.md` and `signals.md` was last written before the readers finished). I
did not reuse round 1's two tables. Two fresh helpers of mine, told not to open round 1's scratch,
each read one reader file whole and the item lists of section 2 of the record, and wrote one row for
each item with the reader's line number and a quotation: `c4-a.md` and `c4-b.md` in my scratch. They
split the sixteen questions into more items than round 1 did (71 against 32), which is why the total
is 230 and not 191; the lists for the nine files count the same as round 1 (14, 63, 40, 5, 10, 6, 8,
5, 8).

| List | Items | Held under its question | Held under another question | Behind a pointer line |
|---|---|---|---|---|
| the sixteen questions (reader A, 1 to 16) | 71 | 71 | 0 | 0 |
| `using-keel/SKILL.md` (reader A, 17 to 19) | 14 | 13 | 0 | 1 |
| `keel-orchestrator/SKILL.md` (reader A, 20 to 26) | 63 | 61 | 2 | 0 |
| `keel-run-phase/SKILL.md` (reader B, 1 to 5) | 40 | 40 | 0 | 0 |
| `actor-recipes.md` (reader B, 6) | 5 | 5 | 0 | 0 |
| `DECISION_BRIEF.md` (reader B, 7) | 10 | 10 | 0 | 0 |
| `ADVISOR_BRIEF.md` (reader B, 8) | 6 | 6 | 0 | 0 |
| `PLAN_REVIEW_BRIEF.md` (reader B, 9) | 8 | 8 | 0 | 0 |
| `TRANSCRIPT_BRIEF.md` (reader B, 10) | 5 | 5 | 0 | 0 |
| `VERIFIER_BRIEF.md` (reader B, 11) | 8 | 7 | 1 | 0 |
| all | 230 | 226 | 3 | 1 |

- **Behind a pointer line.** "A fresh clone of a shared project needs `join` once and a pull before
  starting", which the record marks as being in `keel-orchestrator/references/shared-progress.md`
  after the layout. Reader A did not open that file and quotes the body's line that names it. I read
  the built file: "**A fresh clone.** A fresh clone of it needs no `init-project`: its state came with
  the clone. Run `join` once on each machine", and the helper found "pull before starting" in the same
  paragraph. Held where the record says.
- **Held under another question:** the three acts no session runs unprompted (reader A, under
  questions 25, 4 and 8, not 20); that a repair is decided by counting bytes, with the rebuild command
  under "Rebuilding the index" (reader A, question 11, not 26); and that an amended check is quoted as
  amended (reader B, question 3, from gate 5 of `keel-run-phase/SKILL.md`, where the record says it is
  after the layout).
- **Two judgement calls the helpers named, both counted held.** Reader A gives the ending order under
  question 26 with the word "repair" and says the repair is of line endings under question 11. Reader B
  gives "recorded as not run, never passed or dropped; `INCONCLUSIVE` is a legitimate verdict" where the
  record's item reads "INCONCLUSIVE, never PASS"; the built gate 5 is worded as the reader has it, and
  the obligation is the same.
- The two removed rules appear in both reader files in their new form only, with one exception that
  is not an item: see "Anything else I noticed", second entry.
- Whether the repair could change an answer: the three changed lines replace "above" or "below" with
  "in `SKILL.md`" and carry no item (evidence 15).

### 5. C5

First clause. `python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\cited.py`, run from the
worktree, exit 0, printed, whole:

```
keel-orchestrator      all= 1 in-headings=1  A control varies the one thing that could make the claim wrong
keel-orchestrator      all= 2 in-headings=1  An earlier decision is a tradeoff to show, not a rule to enforce
keel-orchestrator      all= 2 in-headings=1  Asking the human
keel-orchestrator      all= 1 in-headings=1  Ending a session
keel-orchestrator      all= 1 in-headings=1  write the handoff before you hand back
keel-orchestrator      all= 2 in-headings=1  Material keel produced is re-measured before you act on it
keel-orchestrator      all= 1 in-headings=1  Signals cross machines
keel-orchestrator      all= 1 in-headings=1  Text that leaves the project names no one, and marks what the session proposed
keel-orchestrator      all= 3 in-headings=1  Whether to ask, or to act and report
keel-orchestrator      all= 2 in-headings=1  reversibility decides
keel-plan-workstream   all= 1 in-headings=1  When the change comes from a meeting
keel-run-phase         all= 1 in-headings=1  Write the next phase's prompt
```

Second clause, three instruments.

`python pointers.py keel`, from the phase's scratch folder, exit 0, printed, whole:

```
LINE     plugins/keel-workflow/skills/keel-orchestrator/references/actor-recipes.md -> plugins/keel-workflow/skills/keel-orchestrator/SKILL.md : A file is named by its full path, as text
LINE     plugins/keel-workflow/skills/keel-run-phase/SKILL.md -> plugins/keel-workflow/skills/keel-orchestrator/references/shared-progress.md : When to hand a phase over
LINE     plugins/keel-workflow/skills/keel-run-phase/SKILL.md -> plugins/keel-workflow/skills/keel-orchestrator/SKILL.md : A file is named by its full path, as text
files read: 33
quoted-heading pointers: in a heading=86  in a line only=3  MISSING=0
paths named: file there=132  NOFILE=0
```

Given the project folder at `37a0336` it exited 1 with one `MISSING` row (`DECISION_BRIEF.md`), `files
read: 24`, `in a heading=86  in a line only=2  MISSING=1`, `file there=114  NOFILE=0`. Both as the
brief said. It cannot see a pointer that names a skill and no path.

`python ptr2.py <worktree> <project folder>` (round 1's, read before use; it takes every quoted span
whose words, dashes dropped, are those of a heading of either tree), exit 0. Its last two lines, and
the only flagged rows that matter; the whole print, 46 lines, is `ptr2-built.out` in my scratch:

```
files read: 33  headings known: 218
citations of a heading: 161  ok=117  GONE=0  LINEONLY=17  ELSEWHERE=27
```

On the project folder alone it printed two `GONE` rows, `DECISION_BRIEF.md` and `SPEC_TEMPLATE.md`
(`"Step 3.5 - the plan changed" | named near: ['keel-orchestrator']`), and `GONE=2`. The 17 `LINEONLY`
and 27 `ELSEWHERE` rows on the worktree are quoted words that are not pointers (a skill's name, a verb
of the state tool, the word "unmeasured") or pointers to a heading that another file holds, each read.

`python ptr3.py <worktree>` (mine, written this round, of a third kind: it knows no heading in
advance, takes every double-quoted span of 12 to 200 characters that opens with a capital, and looks
it up as written in every heading line), exit 0, last two lines:

```
files read: 33
quotations read: 178  HEADING=128  DASHONLY=0  BOLD=5  TEXT=3  NOWHERE=42
```

On the project folder at `37a0336`: `files read: 24`, `quotations read: 192  HEADING=137  DASHONLY=2
BOLD=5  TEXT=4  NOWHERE=44`, the two `DASHONLY` rows being the same two pointers. I read all 50 rows
of the worktree's print that are not `HEADING` (`ptr3-built.out`). 41 are quoted speech or examples.
The nine that point somewhere: the bold line "A file is named by its full path, as text", cited
twice with `keel-orchestrator/SKILL.md`, which holds it; "When to hand a phase over", cited from
`keel-run-phase/SKILL.md` with `keel-orchestrator/references/shared-progress.md`, which holds it as a
bold line, and once more from inside that file (see "Anything else I noticed"); "A completeness check
over a population defined by a judgement" and "How the benefit is recognised", each a bold line of
the file named, in files this build does not change; `"After a stop" below` in
`keel-dashboard/SKILL.md`, a file this build does not change; `"Earlier decisions it may touch"
above` in `PLAN_REVIEW_BRIEF.md`, a slot label of that same file; and `"The phase table and section 5
are not rewritten" above` in `decisions.md`, whose words stand 15 lines above it in that file. None
names a heading that the file it names does not hold.

What none of the three reads: a pointer with no quotation at all (a bare "Step 2", "gate 5"). Against
that: `c3.out` shows every heading of the nine files at the base still stands in its file except
`` ### `agent` `` followed by a long dash and "Claude does it" in `actor-recipes.md`, and `grep -n -E
'Claude does it'` over the 33 files printed nothing (exit 1), so no file cites the one heading that
left. Every `references/` or `templates/` path token in the 33 files was also resolved by a shell
loop of mine: 28 distinct file and token pairs, 0 with no file; that loop has no broken-case run of
its own and stands beside `pointers.py`, which has.

The repaired line. `git diff --cached 37a0336` of `SPEC_TEMPLATE.md` shows one line removed and one
added; the added line cites `keel-orchestrator` and, in double quotes, "Step 3.5", a long dash, "the
plan changed". `grep -n -E '^## Step 3\.5'` over the built `keel-orchestrator/SKILL.md` printed its
line 369, the heading with that long dash.

### 6. C6

`reader-c-answer.md` (unchanged since before round 1) names its one source, `keel-run-phase/SKILL.md`,
and answers: "**Written into the spec:** one line, added to the spec's section 5, naming the path of
the delivery record. The file states nothing else as written into the spec at delivery." The staged
`keel-run-phase/SKILL.md`, flattened (`tr '\n' ' ' | tr -s ' '`), searched with `grep -o -E "Then add
one line to the spec.s section 5 naming the delivery record.s path" | wc -l`: 1, and `c10.py` places
it under the record gate's sub-heading on writing the next phase's prompt. Control: the same file at
`acea803`, `grep -o -F 'Then **append** the delivery record to the spec' | wc -l`: 1; in the build
that sentence counts 0 and the word "append", case folded, counts 0.

### 7. C7

`plugins/keel-workflow/agents/keel-helper.md` of the worktree (1174 bytes on disk and as a staged
blob) was copied into a new scratch plugin named `kv2-probe` in my scratch; `cmp` exited 0. From the
project folder:

```
claude -p --model haiku --plugin-dir <my scratch>/kv2-probe --allowedTools Agent --output-format json "<start one helper of type kv2-probe:keel-helper with exactly this prompt: Reply with the word done.>"
```

It exited 0 with nothing on its error stream. Fields of its result object, printed by a script that
prints numbers and flags only: `is_error = False`, `num_turns = 2`, `total_cost_usd = 0.011667025`,
`subtype = success`; its result text names `kv2-probe:keel-helper` and holds the word "done". `python
scripts/keel-session-measure.py <that session's transcript>`, exit 0, printed for the helper:

```
helpers=1 placed_with_no_starting_call=0
  helper 1 (responses=1): request_bytes=41989 system_bytes=2685 tools=6 tools_bytes=11813 messages_bytes=27491 messages_missing=0 messages_kept_from_before=0 first_response_context_tokens=15349
```

and a total of 0.0115 US dollars at list prices. 41,989 is under 60,000 and far from the 130,372 the
plan gives for the default type, so the harness applied the definition (6 tools). Only counts and
sizes were printed, no line of a transcript and no value of a file under `%USERPROFILE%\.claude`. The
built gate 2 names the type: "With the Agent tool, as type `keel-workflow:keel-helper`, or the default
type where that one is not offered." This probe is of a copy under another plugin name, as the plan
says; the real type name cannot be offered before the merge.

### 8. C8

`python blocks.py <plan.md> keel`, from the phase's scratch folder, exit 0, printed, whole:

```
blocks found in the plan: 10
block  1 S0174 keel-run-phase/SKILL.md                                 count=1  block_bytes=346
block  2 S0174 keel-run-phase/templates/ADVISOR_BRIEF.md               count=1  block_bytes=214
block  3 S0174 keel-run-phase/templates/PLAN_REVIEW_BRIEF.md           count=1  block_bytes=214
block  4 S0174 keel-run-phase/templates/VERIFIER_BRIEF.md              count=1  block_bytes=214
block  5 S0181 keel-run-phase/templates/PLAN_REVIEW_BRIEF.md           count=1  block_bytes=347
block  6 S0182 keel-run-phase/SKILL.md                                 count=1  block_bytes=340
block  7 S0190 keel-run-phase/SKILL.md                                 count=1  block_bytes=500
block  8 S0207 keel-run-phase/templates/VERIFIER_BRIEF.md              count=1  block_bytes=209
block  9 S0207 keel-run-phase/SKILL.md                                 count=1  block_bytes=300
block 10 S0209 keel-run-phase/templates/PLAN_REVIEW_BRIEF.md           count=1  block_bytes=376
control: a sentence known to stand in keel-run-phase/SKILL.md: count=1
```

With `<project folder> --commit 37a0336` it printed the same eleven lines with `count=0` on each of the
ten blocks and `count=1` on the control line, exit 0. `c8.py` (round 1's, read before use; it reads
the fenced blocks from `plan.md` itself) printed `built=1 base=0 in-layout-section-4=1` on each of the
ten, `built=1` for a sentence read in the built `VERIFIER_BRIEF.md` and `built=0` for a marker that
stands nowhere; whole print in `c8.out`. `c10.py` places blocks 6, 1 and 7 under gates 1, 2 and 6 of
`keel-run-phase/SKILL.md`, and `PLAN_REVIEW_BRIEF.md` holds 10 numbered questions and "Ten questions"
1 time, against 8 and "Eight questions" at the base.

### 10. C10

The entry is the 45 lines `git diff --cached 37a0336 -- CHANGELOG.md` adds, read whole this round.
Each figure against its command, in the worktree:

| Figure in the entry | Command | Printed | Agrees |
|---|---|---|---|
| marketplace 0.106.0; `keel-workflow` 0.94.0 | `git diff --cached 37a0336` of the two manifests | `0.105.0` to `0.106.0`; `0.93.0` to `0.94.0` in both | yes |
| 145,072; 7,064; 97,944; 40,064 | `git show 37a0336:<body> \| wc -c` | 7064, 97944, 40064 | yes |
| 72,213; 4,399; 36,829; 30,985 | `wc -c` of the three bodies | 4399, 36829, 30985, 72213 total | yes |
| "half their size" | 72,213 / 145,072 | 49.8% | yes |
| "Two rules were removed, named below" | map rows of the nine files whose Removes cell is neither empty nor opens `wording only`, by `c10.py` | 109 rows: 72 empty, 35 `wording only`, 2 other | yes |
| "The two rules removed", named | the two rows, below; the built `## Step 2` and the sentence of evidence 6 | the same two | yes |
| "Nine new files under `references/`", named 1 + 7 + 1 | status `A` under the three folders in the worktree's `git status --short` | 9, the nine named | yes |
| "The two `rationale.md` files" | the same listing | 2 | yes |
| the gate table "under `# Run one phase`"; "its recipe is at gate 4" | `c10.py`, the heading chain each passage stands under | `# Run one phase`; gate 4, `` ### Actor `agent` `` | yes |
| "`keel-run-phase/SKILL.md` lists each brief's slots", for an advisor, a plan reviewer, a verifier | the word "slots" under gates 2, 3 and 5 | "An advisor's slots:", "Its slots:", "**Its slots:**" | yes |
| "five tools: Read, Grep, Glob, Bash and Write" | the `tools:` line of the staged `agents/keel-helper.md` | `tools: Read, Grep, Glob, Bash, Write` | yes |
| "one line to the spec's section 5" | evidence 6 | 1 | yes |
| "One pointer repaired in a file not otherwise changed" | `git diff --cached --numstat 37a0336` of `SPEC_TEMPLATE.md` | `1 1` | yes |
| "at gate 2 and in a slot of each of the three briefs" | blocks 1 to 4 of evidence 8 | 1 each: gate 2, and three briefs | yes |
| "Gate 1"; "at gate 6" | `c10.py`, blocks 6 and 7 | gate 1; gate 6 | yes |
| "two more questions" | numbered questions in `PLAN_REVIEW_BRIEF.md`, base and built | 8 and 10 | yes |
| "The other eight skills" | 11 `SKILL.md` files under `plugins/`, less the 3 in the listing of evidence 12 | 8 | yes |

The two rows `c10.py` printed (each long dash of a heading written here as `[long dash]`, and the
second row cut after its first clause):

```
OTHER | keel-orchestrator/SKILL.md | row 15 `## Step 2 [long dash] load exactly one actor recipe per phase` | the rule that every phase reads `references/actor-recipes.md`: an agent phase whose checks name no surface no longer reads it
OTHER | keel-run-phase/SKILL.md | row 15 `### Write the next phase's prompt [long dash] this is where later prompts come from` | the rule that the delivery record is appended whole to the spec's section 5: one line naming the record's path is added to the spec in its place
```

The built `## Step 2` reads "Read `references/actor-recipes.md` when the actor is `self` or `external`,
or when a check names a surface"; the base reads "Read `references/actor-recipes.md` and load the
recipe matching that phase's actor."

### 12. C12

In the worktree, `git diff --cached --name-only 37a0336 -- plugins` (exit 0) printed, whole:

```
plugins/keel-workflow/.claude-plugin/plugin.json
plugins/keel-workflow/agents/keel-helper.md
plugins/keel-workflow/skills/keel-orchestrator/SKILL.md
plugins/keel-workflow/skills/keel-orchestrator/references/actor-recipes.md
plugins/keel-workflow/skills/keel-orchestrator/references/decisions.md
plugins/keel-workflow/skills/keel-orchestrator/references/items.md
plugins/keel-workflow/skills/keel-orchestrator/references/new-work.md
plugins/keel-workflow/skills/keel-orchestrator/references/rationale.md
plugins/keel-workflow/skills/keel-orchestrator/references/replanning.md
plugins/keel-workflow/skills/keel-orchestrator/references/shared-progress.md
plugins/keel-workflow/skills/keel-orchestrator/references/signals.md
plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md
plugins/keel-workflow/skills/keel-plan-workstream/templates/SPEC_TEMPLATE.md
plugins/keel-workflow/skills/keel-run-phase/SKILL.md
plugins/keel-workflow/skills/keel-run-phase/references/rationale.md
plugins/keel-workflow/skills/keel-run-phase/templates/ADVISOR_BRIEF.md
plugins/keel-workflow/skills/keel-run-phase/templates/PLAN_REVIEW_BRIEF.md
plugins/keel-workflow/skills/keel-run-phase/templates/VERIFIER_BRIEF.md
plugins/keel-workflow/skills/using-keel/SKILL.md
plugins/keel-workflow/skills/using-keel/references/no-project.md
```

20 lines by `wc -l`: the eight rebuilt files, the nine new ones, the agent definition, the plugin's
manifest and `SPEC_TEMPLATE.md`, and no other. The whole staged set, without `-- plugins`, is 24 paths:
these and `.claude-plugin/marketplace.json`, `ARCHITECTURE.html`, `CHANGELOG.md`, `README.md`.

- `.ps1` paths in the listing, `grep -c -E '\.ps1$'`: 0. Control, the same pattern over `git ls-files
  -- plugins`: 5.
- `git diff --cached 37a0336 -- 'plugins/*/skills/*/SKILL.md' | grep -c -E '^[+-]description:'`: 0.
  Second instrument: each of the eleven `SKILL.md` files holds 1 line that begins `description:` at
  the base, and the `sha1sum` of that line at the base and in the index is the same for all eleven.
  The same search over all of `plugins` printed 1 line, the new agent definition's own.
- The fifteen other files: one is in the listing. Its diff, whole, is one line removed and one added,
  each naming "Step 3.5" of `keel-orchestrator`, a heading of the layout (evidence 5).
- First SUPERSEDED line: all 8 map rows of `TRANSCRIPT_BRIEF.md` in the record are marked keep (read
  this round), and the file is not in the listing.
- Second SUPERSEDED line: that the pointer was written with a hyphen at the base holds (the removed
  line of the diff, and the `DASHONLY` and `GONE` rows of evidence 5 on the base). That it also stood
  so "in the first build" cannot be measured now, since the first build's index is not kept; round
  1's report records it. Nothing in the replacement depends on it.

### 13. C13

In the project folder, `git status --short -- plugins | wc -l` printed 0 at the start of this round,
after the probe of evidence 7 and at the end, and `git diff --name-only 37a0336 -- plugins | wc -l`
printed 0. `git status --short` there lists the spec, `progress/phases/W100.3/run.json` and four
untracked folders of this phase. In the worktree `git status --short -- plugins | wc -l` printed 20
and `git status --short` 24 lines, each staged (`M ` or `A `), the same before and after the four
suite runs (`cmp` of the two listings exited 0).

### 14. C14

Each run from the worktree as `env -u PSModulePath powershell.exe -NoProfile -ExecutionPolicy Bypass
-File scripts/<name>.ps1`, the exit code written by the shell straight after each:

```
check-suite-docs.ps1 EXIT=0
test-history-ids.ps1 EXIT=0
test-plugins-gate.ps1 EXIT=0
check-suite-docs.ps1 -CommitGate EXIT=0
```

`check-suite-docs` ended ` clean`; `test-history-ids` ended `test-history-ids: 117 case(s), 0
failure(s).`; `test-plugins-gate` ended `test-plugins-gate: 220 case(s), working tree 0 failure(s).`;
the commit-gate run read `24 staged path(s)` and ended ` clean`. The logs are in my scratch as
`suite-*.log`.

### 15. The repair, item by item

1. **C3.** The build is unchanged and the CORRECTED line holds: evidence 3.
2. **C5.** One line of `SPEC_TEMPLATE.md`: evidence 5 and 12.
3. **C12.** The second SUPERSEDED line and its replacement control: evidence 12.
4. **C10.** The entry re-read whole: evidence 10.
5. **The three reference files.** Round 1's index is not kept, so I compared each staged file with
   the base text the map moves into it. `r5.py` (mine) aligns the words of the staged file against the
   words of its section or sections of `keel-orchestrator/SKILL.md` at `37a0336` and prints every run
   of words the base does not hold. Whole of what it printed for the built side:

   ```
   == references/new-work.md  base words=711 built words=730 built bytes=4428
      insert  base[] -> built[Read when a session is given an ask that `status` does not already name, before anything is registered.]
      replace base[above,] -> built[in `SKILL.md`,]
   == references/signals.md  base words=1243 built words=1244 built bytes=7562
      insert  base[] -> built[Read before filing, pushing, adopting, relinking or resolving a signal, and when `status` warns that the project was planned under another keel version.]
      replace base[below.] -> built[in `SKILL.md`.]
   == references/decisions.md  base words=1478 built words=703 built bytes=3993
      insert  base[] -> built[Read when a decision is amended, a check is measured wrong, or planning would rule an option out.]
      replace base[below] -> built[in `SKILL.md`]
   ```

   So each file is its opening line, the base text, and one replacement. Each replacement adds 8
   bytes, and each file is 8 bytes larger than the size round 1's report lists for it (4420, 7554,
   3985). The base words the files do not hold are paragraphs the map leaves in the body: 23 words of
   the Signals section, which the built body holds ("Do not re-run a stage whose verdict is already
   recorded"), and three runs of the decisions section. In `decisions.md` the "Read when" line is line
   1 and the heading line 3; its heading lines are still 1 (`c3.out`). The sizes of the other 15 files
   equal round 1's listing, file for file.
6. **`keel-project-context/SKILL.md`**, not changed: see below.

The committed patch: `git diff --cached 37a0336` in the worktree, written to my scratch, is byte for
byte `progress/phases/W100.3/artifacts/changes-keel.patch` (`cmp` exit 0, 274,567 bytes, 24 files).

## Decision D18, checked

- **Budgets.** 4,399 of 4,600, 36,829 of 36,900 and 30,985 of 31,000; 72,213 against 72,536.
- **Sentences that left the six kept sections.** `d18.py` (round 1's, read before use) printed, for
  each of the 15 sentences `moved.py` names, `base=1 built=0 rationale-entry=1`: once in its section
  at `37a0336`, gone from the built section, once under the same heading in
  `keel-run-phase/references/rationale.md`. By section: 2, 1, 1, 4, 5, 2. With those sentences taken
  out, the word-for-word comparison of each section printed no deletion and no replacement, and four
  insertions: block 6 under gate 1; "How any helper is started" and block 1 under gate 2; and "An
  `agent` check accepts" under `` ### Actor `agent` ``. Each is text the map says the section gains.
  Whole print in `d18.out`. No rule left a kept section.

## Anything else I noticed

None of these belongs to a failing row, and none changes the verdict.

- **Direction words of the same kind as the three the repair fixed still stand in
  `keel-orchestrator/references/rationale.md`.** Reasoning copied there says "above" or "below" of text
  that is in `keel-orchestrator/SKILL.md` or in `DECISION_BRIEF.md`, not in that file: "all four of
  the obligations above" (line 24), "The requirement below" (53), "the shape above" (65), "obligation
  1 above" (78), "the three things below" (158), "The two values below" (174), "built from 1 to 5
  above" (198) and "Fill the shape below" (208). No check row reads them; the file is one the layout
  says no session reads while a phase runs, and the text was moved byte for byte by design. The
  repair's own account ("Three lines that said above or below") is true of the occasion files and does
  not cover these. In the other eight new files every "above" and "below" was read and points inside
  its own file.
- **`plugins/keel-project/skills/keel-project-context/SKILL.md` still states the removed rule**, under
  its heading on how the documentation accumulates: the delivery record's "contents are appended to
  the workstream spec under `plan/` at close" (lines 119 to 121 of the built file). Reader B met it
  and quoted it beside the new rule. No check of this phase covers it: C6 reads the record gate alone,
  C4's items do not include it, and C12 lets the fifteen other files change only where a line names a
  file or heading. But the release's changelog entry says the record "is no longer copied into the
  spec" while a skill shipped in the same release says it is. The plan gives it to W100.4; the
  operator should know the release carries the disagreement.
- **One pointer in a new file names the skill and not the file it is in.**
  `keel-orchestrator/references/shared-progress.md`, in the paragraph on a phase run only by its
  owner, says a phase is handed over "(`keel-orchestrator`, "When to hand a phase over")". Those words
  stand as a bold line in that same file, about twenty lines up, and 0 times in
  `keel-orchestrator/SKILL.md` (the staged file flattened, `grep -o -E`, case kept, `wc -l`). A bold line is not a heading and no file is
  named, so C5 does not read it; a reader who goes to the skill's body for it does not find it there.
- **Slots of the brief.** Every slot had a value in the message that started this round. The slot
  "Changed" was given as the worktree and its staged index, and the patch file was named under the
  phase directory.
