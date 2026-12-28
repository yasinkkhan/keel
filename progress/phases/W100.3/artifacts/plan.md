# W100.3 - plan

Written 2026-12-28, before any file under `plugins/` is touched. The base commit is `37a0336`.

Three short names are used below: **the record** is `record/W100/W100.2-layout.md`; **the map** is its
section 1; **the bodies** are the three `SKILL.md` files a delivery phase loads. A skill file is named from
its skill's folder, as the record names them: `keel-orchestrator/SKILL.md` is
`plugins/keel-workflow/skills/keel-orchestrator/SKILL.md`.

## Where the build is made

A git worktree on a new branch `w100.3-build`, cut from `37a0336`, at
`%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\keel`. Nothing under `plugins/` changes in the
working tree this machine loads keel from until the enact step. Nothing is committed on the branch before
the human gate: the build's files are staged there by path (`git add <path>`), so that `git ls-files`
lists the new ones, `git diff --cached 37a0336` is the build, and the commit-time limb of
`scripts/check-suite-docs.ps1`, which reads only what is staged, can be run on it at verify.
This phase's own records (this folder, and one line in the spec) are written in the project folder, as the
state tool writes them.

## Changes

Twenty-three files change or are created in the worktree (8 rebuilt, 9 new skill files, 1 agent
definition, 5 for the release), and two dated lines are added to the spec in the project folder.

**Rebuilt (8 of the nine files; the ninth is unchanged):**

| File | Today | After the moves | Cap | What happens, beyond its map rows |
|---|---|---|---|---|
| `using-keel/SKILL.md` | 7,064 | 5,234 | 4,700 | Step 3 leaves over one line; the rest reworded |
| `keel-orchestrator/SKILL.md` | 97,944 | 41,306 | 36,000 | the four trials of the appendix are the starting text of their sections; ten sections not trialled are reworded |
| `keel-orchestrator/references/actor-recipes.md` | 7,755 | 6,841 | 7,000 | the agent recipe leaves; the steps for a self or external phase arrive under `## The three actors` |
| `keel-orchestrator/templates/DECISION_BRIEF.md` | 11,425 | 4,294 | 4,300 | the comments leave for the rationale file; the pointer written with a hyphen is repaired |
| `keel-run-phase/SKILL.md` | 40,064 | 34,972 | 31,800 | the three trials of the appendix are the starting text; takes the gate table, the agent recipe's evidence line, four report blocks and the list of slots for each brief; the record gate adds one line to the spec |
| `keel-run-phase/templates/ADVISOR_BRIEF.md` | 4,373 | 4,587 | 4,600 | the comment to the dispatching session leaves; one report block arrives |
| `keel-run-phase/templates/PLAN_REVIEW_BRIEF.md` | 10,525 | 11,462 | 11,600 | the same; three report blocks arrive; "Eight questions" becomes "Ten questions" |
| `keel-run-phase/templates/VERIFIER_BRIEF.md` | 9,668 | 10,091 | 10,400 | the same; two report blocks arrive; the comment on quoting a check goes to gate 5 of the body |

`keel-run-phase/templates/TRANSCRIPT_BRIEF.md` (5,143, cap 5,200) is not changed: every one of its map rows
is marked keep.

**Created (9 skill files, with the cap the record gives each):**

- `using-keel/references/no-project.md` (2,400)
- `keel-orchestrator/references/shared-progress.md` (9,600)
- `keel-orchestrator/references/signals.md` (7,600)
- `keel-orchestrator/references/items.md` (2,700)
- `keel-orchestrator/references/new-work.md` (4,500)
- `keel-orchestrator/references/replanning.md` (5,800)
- `keel-orchestrator/references/decisions.md` (4,000)
- `keel-orchestrator/references/rationale.md` (26,000)
- `keel-run-phase/references/rationale.md` (6,000)

**Created (1 file outside the skill folders, decision D16):**

- `plugins/keel-workflow/agents/keel-helper.md`, about 1,500 bytes.

**Changed for the release (5 files, the five `CONTRIBUTING.md` names under "The change process"):**

- `CHANGELOG.md`: one entry, `marketplace 0.106.0`.
- `plugins/keel-workflow/.claude-plugin/plugin.json`: `0.93.0` to `0.94.0` (a minor step: one new file kind,
  no contract tightened).
- `.claude-plugin/marketplace.json`: the marketplace `0.105.0` to `0.106.0` and `keel-workflow` to `0.94.0`.
- `README.md` and `ARCHITECTURE.html`: rebuilt with `scripts/gen-suite-docs.ps1 -Write`, whatever it changes.

**In the project folder (2 dated lines in 1 file):**

- `plan/workstreams/W100_what-every-session-carries-cut-down.md`: a dated SUPERSEDED line beneath check
  W100.3-C3, for its second clause and the reach of its first, and one beneath check W100.3-C12, for its
  control (see "Headings, file by file" and "Checks" below). Both are shown to the operator at the human
  gate, and the verifier is given each declaration, its line and the replacement.

**Not changed:** the fifteen other skill and template files (investigation, section 1); every
`description:` line; every `.ps1`.

## How text moves

A section the map marks `move` is copied byte for byte from the file at `37a0336` into its new file, by a
script that cuts from the heading line to the next heading line, so no moved rule is retyped. The same
script copies the paragraphs and table rows a `shorten` row sends to an occasion file or a rationale file.
What stays under a heading in a body is written by hand, from the appendix's trial where there is one.

Each new file opens with one or two lines saying when it is read, then the moved text under the heading it
had. A rationale file opens with the paragraph section 4 of the record drafts for it, and holds one entry
for each rule, headed with the heading of the section the reasoning left. The reasoning that leaves
`DECISION_BRIEF.md` goes into the entry for the Asking the human section, which is the rule that template
serves.

**What each new file comes to, measured.** The copying script
(`%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\build.py`) was run on 2026-12-28 from that
scratch folder against `37a0336` into a scratch folder, exit 0, and printed these sizes with each file's
opening line in place: `no-project.md` 2,151 (cap 2,400); `shared-progress.md` 7,832 (9,600); `signals.md`
7,554 (7,600); `items.md` 2,692 (2,700); `new-work.md` 4,420 (4,500); `replanning.md` 5,678 (5,800);
`decisions.md` 3,985 (4,000); the orchestrator's `rationale.md` 24,596 (26,000); the run-phase
`rationale.md` 4,154 (6,000). So every opener fits beside its moved text; the openers of `items.md` and
`decisions.md` are one short line each, because those two files have the least room. The
script stops, naming the selection, when a heading or a paragraph it is told to copy matches no text or
more than one; broken that way it prints no size for the file.

A line left in a body where a section moved says when to read the file and gives its path from the skill's
own folder (`references/signals.md`). Where the map says a rule must hold for a session that never opens
the file, the line states that rule: the three acts no session runs unprompted (Signals); that a re-plan
is a phase registered with `add-phase -Kind replan` whose session does not then run the held phase (Step
3.5); that the act log needs `Done by:` and `Done on:` (the self or external actor); that exit 91 does not
mean no project exists (Step 3 of `using-keel`); and that work for another project is sent with `send` and
never written there.

## How the caps are met, and when the build stops

The three bodies stand at 5,234, 41,306 and 34,972 bytes after the moves, and owe 534, 5,306 and 3,172 bytes
of rewording to reach 4,700, 36,000 and 31,800 (72,500 together, against the ceiling of 72,536). Rewording
means saying a rule in fewer words: a repeated clause, an example the rule does not need, a sentence of
reasoning.

**Where reasoning goes.** A rationale file has an entry only for the rules whose map rows send text there:
seven in the orchestrator's (rows 7, 8, 9, 12, 13, 19, 23) and four in the run-phase one (rows 6, 11, 14,
15). In those sections a sentence of reasoning that teaches a reader to recognise a mistake goes to its
rule's entry. In every other section, and in the whole of `using-keel/SKILL.md`, which has no rationale
file, such a sentence stays in the body: rewording there takes out only a clause that repeats another or
an example the rule does not need. No entry heading is added, so the count of headings below holds.
The orchestrator's rationale file stands at 24,596 bytes with the paragraphs that leave whole, so it has
1,404 bytes for sentences the four trials take out of paragraphs that stay; the run-phase one has 1,846.
Whether those sentences fit is unmeasured until the bodies are written. If they do not, the sentence
stays in its body, and if the body then cannot meet its cap the stop below applies.

**Whether the caps can be met without removing a rule is unmeasured.** It is found out by doing it. After
each body is written, every item of section 2 of the record for that file is looked up in it by hand, and
`wc -c` is taken. Under decision D14: if a file cannot be brought under its cap without removing a rule,
the build stops at that file, names the rule, and the question goes to the operator. No rule is removed to
fit and no cap is raised.

Two rules are removed, both already decided (D13): every phase reading `actor-recipes.md` (now only a
phase whose actor is self or external, or whose check names a surface), and the copy of the delivery
record into the spec (now one line naming the record's path).

## How a helper is started (decisions D15 and D16)

`plugins/keel-workflow/agents/keel-helper.md` declares five tools (Read, Grep, Glob, Bash, Write), names no
model, and carries five lines: read the brief first, whole, before any other tool call; each `{{...}}` in
the brief is a slot whose value the caller's message gives, a slot with no value is named in the return
and not guessed, and a comment is addressed to the caller; load no keel skill; write only the report or
reading and scratch files; return what the brief's return section asks. Its `description:` is one short
sentence, since every session with the plugin installed is shown it.

In `keel-run-phase/SKILL.md`, gate 2 says once how any helper is started: with the Agent tool as type
`keel-workflow:keel-helper`, its prompt being the brief's path and a value for each slot under the label
the brief gives it, never the brief's text; and where that type is not offered, a helper of the default
type with the same prompt. Gates 2, 3 and 5 each list the slots of their brief, so the session fills them
without taking the brief in.

Measured in the investigation with a scratch copy of the definition: a start of 41,859 bytes inside the
project folder; the brief read first in 2 of 2 probes; `Edit` and `Skill` not callable. Unmeasured: that a
helper reads its brief first every time.

**How this phase's own helpers are started.** The type `keel-workflow:keel-helper` cannot be offered to
this session before the merge, so the three readers and the verifier are helpers of the default type,
given the path of the worktree's rebuilt brief and a value for each slot, which is the second way gate 2
of the rebuilt body names. For the verifier, whether its first tool call was a Read of the brief is read
from its transcript (tool names only) and reported at the human gate. That reading is of a default-type
helper: of keel's own type the evidence is the two probes above and the helper check W100.3-C7 starts.

**If the verifier did not read its brief first**, that verify round is not counted: a helper that worked
without its brief verified nothing. Another verify round is run with the brief's text passed in the
prompt, as today. The build is not changed on this session's judgement, because a helper reading its own
brief is the operator's decision D15: the reading is put to the operator at the human gate, with what
keeping D15 costs and what going back to passing the text costs (a delivery phase at its caps takes in
109,800 bytes that way, section 3.3 of the record). If the operator then changes D15, the bodies and
briefs change under `plugins/` in the worktree and another verify round follows before anything is
committed.

**What a helper of keel's own type cannot do, for the operator (decision D16).** The harness withholds
every tool the definition does not list. Measured for `Edit`, `Skill` and tool search (investigation,
section 3, probe C). Unmeasured tool by tool, and read from this session's own list of agent types, where
the default type is shown with every tool: such a helper also has no Agent tool, no PowerShell tool, no
web fetch or web search, and none of the tools of a connected service (a tracker, a database, a browser).
A verifier in another project whose check names a surface reached only through one of those could not
run that check as keel's own type. The operator approved the five tools on 2026-12-28 with the
withholding named as unmeasured. This build follows that decision, and the human gate puts the whole of
this paragraph to them as a tradeoff, with keeping the five tools as one option; the others on offer are
a definition with no `tools:` line, which is given every tool and whose start is then unmeasured, and a
line in gate 2 telling a session to use the default type when a check needs a tool outside the five. A
definition changed at that gate is followed by another verify round.

## Headings, file by file (check W100.3-C3)

Counts are of lines that start with one to six `#` and a space, by `grep -c -E '^#{1,6} '`, which is the
count the map's file headings use. Planned for the built tree:

| File | Headings today | Headings as built | Which |
|---|---|---|---|
| `using-keel/SKILL.md` | 7 | 7 | all seven; `## Step 3 — no project here` stays over one line |
| `using-keel/references/no-project.md` | new | 1 | `## Step 3 — no project here` |
| `keel-orchestrator/SKILL.md` | 24 | 24 | all twenty-four; seven stay over a line or two naming a file |
| `keel-orchestrator/references/shared-progress.md` | new | 1 | `### Resuming a project that shares its progress` |
| `keel-orchestrator/references/signals.md` | new | 1 | `### Signals cross machines; improvements cross back` |
| `keel-orchestrator/references/items.md` | new | 1 | `### Work for another project is sent, never written there` |
| `keel-orchestrator/references/new-work.md` | new | 2 | `## Step 0.4 — what SIZE of thing is this?`, `## Step 0.5 — express or full workstream? (fresh starts only)` |
| `keel-orchestrator/references/replanning.md` | new | 1 | `## Step 3.5 — the plan changed (re-planning mid-workstream)` |
| `keel-orchestrator/references/decisions.md` | new | 1 | `## An earlier decision is a tradeoff to show, not a rule to enforce` |
| `keel-orchestrator/references/rationale.md` | new | 7 | the headings of map rows 7, 8, 9, 12, 13, 19 and 23 of `keel-orchestrator/SKILL.md` |
| `keel-orchestrator/references/actor-recipes.md` | 7 | 6 | all but `` ### `agent` — Claude does it `` |
| `keel-orchestrator/templates/DECISION_BRIEF.md` | 13 | 13 | all thirteen |
| `keel-run-phase/SKILL.md` | 18 | 18 | all eighteen; `` ### Actor `self` or `external` `` stays over one line |
| `keel-run-phase/references/rationale.md` | new | 10 | the headings of map rows 3, 4, 6, 7, 9, 11, 14, 15, 16 and 17 of `keel-run-phase/SKILL.md`, in that order (rows 3, 4, 7, 9, 16 and 17 by decision D18, under "Amendment at the implement gate" below) |
| `keel-run-phase/templates/ADVISOR_BRIEF.md` | 6 | 6 | all six |
| `keel-run-phase/templates/PLAN_REVIEW_BRIEF.md` | 6 | 6 | all six |
| `keel-run-phase/templates/TRANSCRIPT_BRIEF.md` | 7 | 7 | all seven, the file unchanged |
| `keel-run-phase/templates/VERIFIER_BRIEF.md` | 12 | 12 | all twelve |
| 18 files | 100 | 124 | |

**How the check is decided.** The check as the spec words it cannot be passed by a build that follows the
approved layout, as a matter of fact: the layout keeps a moved section's heading in the body over one line
(section 3.4 of the record) and heads a rationale entry with its rule's heading, so a heading stands in a
file that is no map row's destination for it, and section 3.2 lists files as new, not headings. Nine of
the 109 map rows, the first of each file, name the text before the first heading and no heading. No
decision stands behind either wording, so the check gains a dated SUPERSEDED line in the spec, with this
replacement, which the verifier runs:

1. For each of the 100 map rows that name a heading (none of the 109 is marked drop), the file its "Goes
   to" cell names holds the heading that cell names, or the row's own where the cell names none, 1 time.
2. The heading lines of each of the 18 built files, listed with `grep -E '^#{1,6} '`, are exactly the list
   the table above gives for that file, no line more and none fewer. For a rebuilt file that list is the
   file's own list at `37a0336` (`git show 37a0336:<path>`, the same `grep`), in the same order, less the
   one line the table names: `` ### `agent` — Claude does it `` in `actor-recipes.md`, which counts 0 there
   by design (map row 3 sends its text to `` ### Actor `agent` `` in `keel-run-phase/SKILL.md`). For a new
   file it is the lines the table names, each 1 time. For a rationale file those are the headings of the
   map rows listed, in row order, each written as it stands in its body.

So a heading copied into a file the table does not list it for fails clause 2, and so does a heading
added or dropped. Control, run today from the project folder at `37a0336`: the same `grep -c` over the
nine files printed 24, 7, 13, 18, 6, 6, 7, 12 and 7, which sum to 100 (grounding).

## Report blocks (check W100.3-C8)

Ten blocks, for the six reports. Each is the text the operator approved, as section 4 of the record quotes
it, with nothing reworded. Each block below is in a code fence so that the checker
(`%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py`) reads it from this file; it flattens
white space in the block and in the target file and counts occurrences. The count for each file is 1
after the build.

### Block 1 - S0174 - keel-run-phase/SKILL.md

Under `## Gate 2 — investigate`, joining the paragraph on the control a dispatching session owes.

```
**Say where the control was run.** Beside each control a brief carries, name the folder it was run from,
the commit that folder was at, and whether it was a working copy or a worktree. A control can print one
thing there and another where the helper runs it, and without the place the helper cannot tell a changed
place from a broken instrument.
```

### Block 2 - S0174 - keel-run-phase/templates/ADVISOR_BRIEF.md

Under `## What "I could not find it" requires`, after the line for what the control printed.

```
**Where that control was run:** {{the folder, its commit, and working copy or worktree}}. If you run it
somewhere else and it prints something different, say where you ran it before you call the instrument
broken.
```

### Block 3 - S0174 - keel-run-phase/templates/PLAN_REVIEW_BRIEF.md

Under `## Absence claims need a positive control`, after the line for what the control printed.

```
**Where that control was run:** {{the folder, its commit, and working copy or worktree}}. If you run it
somewhere else and it prints something different, say where you ran it before you call the instrument
broken.
```

### Block 4 - S0174 - keel-run-phase/templates/VERIFIER_BRIEF.md

Under `## Absence claims need a positive control`, after the line for what the control printed.

```
**Where that control was run:** {{the folder, its commit, and working copy or worktree}}. If you run it
somewhere else and it prints something different, say where you ran it before you call the instrument
broken.
```

### Block 5 - S0181 - keel-run-phase/templates/PLAN_REVIEW_BRIEF.md

Under `## What to look for`, as the ninth question.

```
9. **Do the checks, taken together, cover every demand the phase's row makes?** Read the row's own
   sentences and list what each demands. Then read the spec's table of demands for this phase. A demand
   of the row that is missing from the table is `gap`, and so is a demand in the table with no check
   beside it that is not marked uncovered.
```

### Block 6 - S0182 - keel-run-phase/SKILL.md

Under `## Gate 1 — ground`.

```
**Re-take the prompt's instructions, not only its facts.** For each command, path, count and check the
prompt gives outside `## What is already true`, run it or open it before you act on it, and name under
`Measured:` which ones you re-took and what each returned. An instruction you did not re-take goes under
`Not read:` with the reason.
```

### Block 7 - S0190 - keel-run-phase/SKILL.md

Under `## Gate 6 — human`.

```
**Where the change set holds an outward act, the question names each act and asks for it by name.** End
the question with the acts in plain words, each with its target, such as "push these two commits to
`main` on `origin`", and ask the operator to say which they approve. A reply that names the act approves
that act. A bare yes to a question that listed several things has at times been read by the harness the
session runs in as less than that, and the call that records the approval was refused.
```

### Block 8 - S0207 - keel-run-phase/templates/VERIFIER_BRIEF.md

Under `## Write your report`, after a lead-in saying it applies in a project that shares its progress.

```
This report is committed with the project and may be read by anyone the project is shared with. Write
every path from `%USERPROFILE%` or from the project folder, never from a user folder, and name no
machine.
```

### Block 9 - S0207 - keel-run-phase/SKILL.md

Under `## Gate 5 — verify`.

```
**In a project that shares its progress, read the verifier's report before you commit it** for a user
folder path, a machine's name and an entry of this machine's private-names list. Replace the start of
such a path with `%USERPROFILE%`, take the name out, and say in the gate's record that you did.
```

### Block 10 - S0209 - keel-run-phase/templates/PLAN_REVIEW_BRIEF.md

Under `## What to look for`, as the tenth question.

```
10. **Where the plan holds a question for the operator, or the options of one, which claims inside the
    options were not measured?** A claim about what a mechanism does, what a setting enforces or what a
    check would catch needs its command and output beside it, or the word `unmeasured` in the option's
    own words. Each claim with neither is `unmeasured`; quote it.
```

**Counts before the build** are stated under "Checks", from a run of the checker on the base commit.

The paragraph section 4 of the record drafts for the opening of each rationale file belongs to a seventh
report, S0202, which is W100.4's to resolve; it is written into the two rationale files this phase creates
and is not one of the ten blocks.

## Checks

Each check is the spec's, quoted there and in the prompt; the two agree. How each is decided on the built
tree, and what its control printed today. Every control below was run on 2026-12-28 from the project
folder, a working copy at `37a0336`, unless it says otherwise.

- **W100.3-C1**: `wc -c` of the three bodies in the worktree, summed, is 72,500 or less (the layout's budget
  for them; the ceiling is 72,536). Control, run today: the same sum over `git show acea803:<file>` printed
  7,064 + 97,944 + 40,064 = 145,072.
- **W100.3-C2**: `git ls-files` of `*.md` under the three skill folders, in the worktree with the build staged,
  lists the 18 files of the table above and no other, and `wc -c` of each is at or under its cap. Control,
  run today: the same listing at `acea803`, by `git ls-tree -r --name-only`, counted 9.
- **W100.3-C3**: by the two clauses of the replacement under "Headings, file by file", with the spec's
  declaration and its SUPERSEDED line given to the verifier beside them. The verifier also re-takes what
  the line cites: that section 3.4 of the record keeps a cited heading in its body, and that nine map rows
  name no heading.
- **W100.3-C4**: two fresh readers, each given only file paths and questions, write their answers to
  `reader-a-answers.md` and `reader-b-answers.md` in this folder; the verifier then compares each answer
  with the items of section 2 of the record, which the readers never see. Reader A is given the six files
  the second table of section 3.3 lists for a delivery phase and answers the sixteen questions, the three
  of `using-keel/SKILL.md` and the seven of `keel-orchestrator/SKILL.md`. Reader B is given the same six
  files and answers the five of `keel-run-phase/SKILL.md` and the one each of `actor-recipes.md` and
  `DECISION_BRIEF.md`. A reader may open a file under the three skill folders when one
  of its six files names that file and says when to read it, as a session would, and says for each item
  which file and heading it came from. An item marked in the record as being in another file after the
  layout passes when the reader found it there by following such a line. An item the reader did not give,
  or could find only in a file nothing pointed it to, fails the check. The two removed rules are not
  asked for. **The one question each of the four briefs is answered from the brief itself**, in a second
  part of reader B's task that names the four files outright: under the layout no session takes a brief
  in, and the reader of a brief is the helper handed its path, so the six files neither hold those items
  nor send a session to them. Reader B answers the first part and writes it down before it is told the
  four paths. Unmeasured: no reader has been run.
- **W100.3-C5**: `python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\cited.py`, run from the
  worktree, prints `in-headings=1` for each of the ten phrases of `keel-orchestrator` and the one of
  `keel-run-phase`. Its second clause, that no pointer names a heading its target does not hold, is decided
  by `python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\pointers.py <the worktree>`, which
  opens the file each pointer names and compares: it must print `MISSING=0` and `NOFILE=0` and exit 0. It
  reads two kinds of pointer over every `SKILL.md`, template and reference file under `plugins/*/skills`,
  the nine new files among them: a quoted heading followed within 60 characters by a file's path, which
  must stand in a heading line of that file (or, printed as `LINE`, in another line of it); and every
  path that names a `SKILL.md` or a file under `references/` or `templates/`, which must exist. Control,
  run today from the project folder at `37a0336`: `cited.py` printed `in-headings=1` on all twelve of its
  lines; `pointers.py` read 24 files and printed, whole,

  ```
  MISSING  plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md -> plugins/keel-workflow/skills/keel-orchestrator/SKILL.md : Asking the human - the question must be answerable without keel's vocabulary
  LINE     plugins/keel-workflow/skills/keel-run-phase/SKILL.md -> plugins/keel-workflow/skills/keel-orchestrator/SKILL.md : A file is named by its full path, as text
  LINE     plugins/keel-workflow/skills/keel-run-phase/SKILL.md -> plugins/keel-workflow/skills/keel-orchestrator/SKILL.md : A file is named by its full path, as text
  files read: 24
  quoted-heading pointers: in a heading=86  in a line only=2  MISSING=1
  paths named: file there=114  NOFILE=0
  ```

  and exited 1. The one `MISSING` is the pointer written with a hyphen that the record names as broken
  today and this build repairs, so the script does find a pointer whose heading its target lacks; the two
  `LINE` rows are the bold line the record says is cited and stays. Broken, `cited.py` prints
  `in-headings=0` and `all= 0` for a heading that is gone. What `pointers.py` does not read: a pointer
  whose path stands before its quotation or more than 60 characters after it, such as the one to "When to
  hand a phase over", which this build rewrites; the verifier reads that one line by hand in
  `keel-run-phase/SKILL.md` and looks the words up in `references/shared-progress.md`. All three scripts
  are on this machine only.
- **W100.3-C6**: a third fresh reader is given `keel-run-phase/SKILL.md` of the worktree alone and asked what
  is written into the spec when a phase delivers; its answer is in `reader-c-answer.md` in this folder.
  Control, run today: at `acea803` the flattened file holds "Then **append** the delivery record to the
  spec" 1 time (`tr '\n' ' ' | grep -o -F ... | wc -l`).
- **W100.3-C7**: the verifier copies the worktree's `plugins/keel-workflow/agents/keel-helper.md` byte for
  byte into a scratch plugin of another name, starts one helper of that type from the project folder,
  which is where a helper in real use starts and where the investigation said this check is run, with `claude -p --model haiku --plugin-dir <scratch plugin> --allowedTools Agent` and the brief "Reply
  with the word done.", and runs `python scripts/keel-session-measure.py` over the helper's transcript:
  `request_bytes` is 60,000 or less, and the session's own cost is 0.50 US dollars or less. A scratch
  plugin of another name is used because the installed plugin of the same name is loaded from the project
  folder, which does not hold the definition until the merge. The small model is named for the session
  that starts the helper; the definition names none, and the start does not depend on the model
  (`record/W100/W100.1-before.md`, section 4, probes 1 and 2). Control, run on 2026-12-28 with a draft of
  the definition, from the project folder (a working copy at `37a0336`), with this check's own one-line
  brief and `--allowedTools Agent Read`: the script printed `request_bytes=41857 system_bytes=2685 tools=6
  tools_bytes=11813 messages_bytes=27359` for the helper's first request, the helper returned `done`, and
  the session reported a cost of 0.0112 US dollars. From an empty folder the same brief gave 17,920, so the
  figure depends on the folder; 130,372 is the default type's, which is what a broken definition that the
  harness did not apply would print. The four probes together cost 0.0456 US dollars. A helper of the real type name is started
  once after the merge, and its figure goes in the delivery record.
- **W100.3-C8**: `python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py <this file> <the
  worktree>` prints 1 for each of the ten blocks. Control: the same script with `--commit 37a0336` prints 0
  for each of the ten, and its built-in control line, which counts one sentence known to stand in
  `keel-run-phase/SKILL.md` today, prints 1. Their output is appended below once run.
- **W100.3-C9**: `post-enact`. Recorded INCONCLUSIVE at verify and answered in the delivery record.
  Control, run today: `verdicts.py` printed `final=none` for the six and `final=PROMOTED` for S0175.
- **W100.3-C10**: the verifier takes each figure from the `CHANGELOG.md` entry in the worktree and runs the
  command that produces it there. Unmeasured: the entry does not exist yet.
- **W100.3-C11**: `post-enact`. Recorded INCONCLUSIVE at verify and answered in the delivery record.
- **W100.3-C12**: in the worktree, with the build staged: `git diff --cached --name-only 37a0336 -- plugins`
  lists no `.ps1`; `git diff --cached 37a0336 -- 'plugins/*/skills/*/SKILL.md'`, searched for lines that
  begin `+description:` or `-description:`, finds none; and the listing names none of the fifteen other
  files. The search is bounded to the eleven `SKILL.md` files because the new agent definition has a
  `description:` line of its own, which a search over all of `plugins` would print as added: the same
  search over `plugins/keel-workflow/agents` is expected to find that 1 line and no other. Control, run
  today: each of the eleven `SKILL.md` files at `37a0336` holds one line that begins `description:`, so
  the search pattern matches where such a line stands. **The control the spec states is wrong as a fact** ("the same listing names the
  nine files"): `TRANSCRIPT_BRIEF.md` is kept whole by every one of its map rows, so the listing names
  eight of the nine, with the nine new files, the agent definition and the plugin's manifest: 19 paths. No decision stands behind that sentence, so it gains a
  dated SUPERSEDED line in the spec, shown to the operator at the human gate, and the verifier re-takes
  the listing.
- **W100.3-C13**: while the verifier runs, `git status --short -- plugins` in the project folder prints
  nothing, and in the worktree it lists the changed files. Run today in the project folder: nothing.
- **W100.3-C14**: `scripts/check-suite-docs.ps1`, `scripts/test-history-ids.ps1` and
  `scripts/test-plugins-gate.ps1` each exit 0 in the worktree, and so does `scripts/check-suite-docs.ps1
  -CommitGate` there with the build staged, which is the run that refuses a plugin change staged without
  its changelog entry and both version steps (the script's section 7, which its own heading calls staged
  only); without this run that refusal would first be met in the commit hook after the human gate. Two
  baselines stand beside it: the three suites on the unchanged project folder, whose exit codes are below,
  and the same three in the worktree straight after it is cut and before any file in it changes, whose
  exit codes go into the verifier's brief. A worktree differs
  from the project folder in more than the build (its `.git` is a file, its path, no untracked files), so
  only the second baseline shows that a non-zero exit comes from the build. If a suite fails in the
  unchanged worktree, that is reported and the suite is compared against that failure, not against 0.

**Output of the two runs the list above promises**, both on 2026-12-28 from the project folder at
`37a0336`:

`python %USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\blocks.py progress/phases/W100.3/artifacts/plan.md . --commit 37a0336`
printed, whole:

```
blocks found in the plan: 10
block  1 S0174 keel-run-phase/SKILL.md                                 count=0  block_bytes=346
block  2 S0174 keel-run-phase/templates/ADVISOR_BRIEF.md               count=0  block_bytes=214
block  3 S0174 keel-run-phase/templates/PLAN_REVIEW_BRIEF.md           count=0  block_bytes=214
block  4 S0174 keel-run-phase/templates/VERIFIER_BRIEF.md              count=0  block_bytes=214
block  5 S0181 keel-run-phase/templates/PLAN_REVIEW_BRIEF.md           count=0  block_bytes=347
block  6 S0182 keel-run-phase/SKILL.md                                 count=0  block_bytes=340
block  7 S0190 keel-run-phase/SKILL.md                                 count=0  block_bytes=500
block  8 S0207 keel-run-phase/templates/VERIFIER_BRIEF.md              count=0  block_bytes=209
block  9 S0207 keel-run-phase/SKILL.md                                 count=0  block_bytes=300
block 10 S0209 keel-run-phase/templates/PLAN_REVIEW_BRIEF.md           count=0  block_bytes=376
control: a sentence known to stand in keel-run-phase/SKILL.md: count=1
```

The four blocks for `keel-run-phase/SKILL.md` sum to 1,486 bytes, the figure section 3.2 of the record gives
for them. A file the script cannot read prints `FILE NOT READ`, not a count.

The baseline of the three suites, each run with `env -u PSModulePath powershell.exe -NoProfile
-ExecutionPolicy Bypass -File scripts/<name>.ps1` on the unchanged tree: `check-suite-docs.ps1` exit 0 in 25 seconds,
`test-history-ids.ps1` exit 0 in 73 seconds, `test-plugins-gate.ps1` exit 0 in 77 seconds, its last line
`test-plugins-gate: 220 case(s), working tree 0 failure(s).` The baseline in the worktree itself is taken
at the start of the build, as check W100.3-C14 says above.

## The design charter's eleven questions

Section 3.7 of the record answers them for the layout, and the operator approved the layout with those
answers (D13). What this build adds to them:

1. A new thing: yes, as answered there. Nine new files and one agent definition in this build.
2. A duplicate: the gate table is stated once (in `keel-run-phase/SKILL.md`) and the agent recipe once.
   Five lines left where a section moved each restate one rule on purpose, listed under "How text moves".
3. A cache of something fast: no. No skill file states a size.
4. A rule enforced only by prose: yes. "Read this file when" and "the helper reads its brief first".
5. Enforcement escalated without a cited failure: **now measured, and yes in one place.** A helper of
   keel's own type cannot call `Edit` or `Skill`, so two prose rules of the briefs become things it cannot
   do for those two tools, with no cited failure behind the change; and it is given no tool at all outside
   the five, which is wider than those two rules. The operator approved the definition with this named as
   unmeasured (D16); the measurement and the whole of what a helper loses are put to them at the human
   gate, as "How a helper is started" says.
6. A plugin hook: no.
7. A stage reached without its gates: no. The funnel, the pipeline and both Must not lists stay in the
   bodies.
8. An unmeasured claim about live state: that a helper reads its brief first every time, and that the caps
   can be met without removing a rule. Each is labelled where it is made.
9. A contract tightened: no. The state tool does not change. The record gate writes less into a spec than
   before, and a spec that holds copies stays valid.
10. One project's signal acted on as every project's: as answered there, for S0209.
11. A solved problem outside keel: as answered there.

## The enact step

In this order, each asked or reported as the reversibility rule says:

1. Commit the build on `w100.3-build` in the worktree, by path. Local; undone by deleting the branch.
2. Merge `w100.3-build` into `main` in the project folder and commit this phase's records as they then
   stand, the human verdict and the move to the enact stage included. Local.
3. Push `main` to `origin`. Reversible in part. From this push GitHub runs the suites, about an hour.
4. **Nothing is written between that push and the release.** `scripts/keel-release.ps1` refuses unless
   the working tree is clean, untracked files included, the remote's `main` is this `HEAD`, and GitHub's
   suites run for that exact commit succeeded (its header, and `CONTRIBUTING.md` under "Releasing"). In
   this project the state tool writes tracked files under `progress/`, so during the wait this session
   records no verdict, note, wait, dispatch or iteration, and writes no file in the project folder; it
   only reads the run. Before the preview, `git status --short` must print nothing. If it prints a path,
   the path is named to the operator and the release waits: committing it would move `HEAD` to a commit
   with no suites run, and a second run of about an hour would be needed.
5. When that run has succeeded: `scripts/keel-release.ps1` to preview, then `-Apply`, which moves `release`
   and creates the tag `v0.106.0`. **A pushed tag cannot be undone; asked by name.**
6. Resolve the six reports against the released version, closing each one's issue, one call for each:

   ```
   keel-state.ps1 resolve-signal -Id <S0174|S0181|S0182|S0190|S0207|S0209> -As PROMOTED -Addresses defect -Detail "<the resolution's text>" -CloseIssue
   ```

   `-Addresses` is required with `PROMOTED` (refused at 95 without it), and `-Addresses instance` leaves
   the report open and its issue unclosed (the state tool's own text), which would leave check W100.3-C9
   unmet for that report. This plan proposes `defect` for all six, since each block is the answer the
   operator approved for its report (D17). The one that is a judgement is S0182: its answer stays at
   prose and makes the obligation visible in the grounding artifact, where the report said the next rung
   is not an exit code. The human gate names that and offers `instance` for it, with what that leaves
   open. Each resolution's text is published as written, so it names no one and credits no one; each is
   written after the build, shown in its exact words at the human gate with its `Proposed lines:` list,
   and its findings preview is read before it is sent. **A closed issue and a resolution cannot be
   undone; each of the six is asked by name.**
7. Only then the enact record and verdict, the real-type helper start, and the record gate, whose commit
   is pushed as records only; no release follows it.
8. Remove the worktree and delete the merged branch. Local.

The prompt lists the release before the reading of the suites run; `CONTRIBUTING.md` says the release
script refuses until that run has succeeded, so the run is read first.

## Amendment at the implement gate, 2026-12-28 (decision D18)

The build stopped under decision D14. After three rewording passes of every section the layout marks
shorten, with no rule removed, the three bodies stood at 4,399, 36,829 and 32,710 bytes against caps of
4,700, 36,000 and 31,800: a sum of 73,938 against the ceiling of 72,536. No single rule stood in the way;
what was left in the sections open to rewording was rules. The question went to the operator with three
options, and they approved the recommended one, recorded as decision D18 in the spec. It changes this
plan in four places, and where a figure above disagrees with this section, this section is right.

- **Budgets.** `using-keel/SKILL.md` 4,600, `keel-orchestrator/SKILL.md` 36,900, `keel-run-phase/SKILL.md`
  31,000: 72,500 together, under the unchanged ceiling of 72,536. Check W100.3-C2 reads "each is within
  its budget" against these three figures; every other file keeps the layout's budget. Check W100.3-C1 is
  decided as written above.
- **Reasons leave six kept sections of `keel-run-phase/SKILL.md`.** Fifteen sentences that give a rule's
  reason, and state no rule, go to `keel-run-phase/references/rationale.md`, each under its section's
  heading: two from `## Gate 1 — ground`, one from `## Gate 2 — investigate`, one from `### What still
  reaches the operator`, four from `` ### Actor `agent` ``, five from `### Then render the whole shape`
  and two from `## Throughout — record friction as it happens`. Each is named, word for word, in
  `%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\moved.py`, which both scripts read: the
  assembling script takes each out of its paragraph and re-wraps that paragraph, and the copying script
  writes it under its heading, stopping if a sentence is not found exactly once in its section at
  `37a0336`. Nothing else in a kept section changes. The long dashes in this list stand in headings quoted
  as they are in the file.
- **Headings.** The run-phase rationale file holds ten headings, not four, and the 18 files 124, not 118;
  the table under "Headings, file by file" is corrected in place.
- **Where reasoning goes.** The orchestrator's rationale file came to 25,930 bytes of its 26,000, not
  24,596, once the sentences the trials take out were added, so in the orchestrator's sections a sentence
  of reasoning that did not fit stays in the body. The run-phase one comes to 5,931 of its 6,000.

Sizes of the scratch build this section describes, by the two scripts' own print on 2026-12-28, exit 0
each: `using-keel/SKILL.md` 4,399; `keel-orchestrator/SKILL.md` 36,829; `keel-run-phase/SKILL.md` 30,985;
`actor-recipes.md` 6,923; `DECISION_BRIEF.md` 4,290; `ADVISOR_BRIEF.md` 3,791; `PLAN_REVIEW_BRIEF.md`
10,711; `VERIFIER_BRIEF.md` 8,858; `no-project.md` 2,151; `shared-progress.md` 8,145; `signals.md` 7,554;
`items.md` 2,692; `new-work.md` 4,420; `replanning.md` 5,678; `decisions.md` 3,985; the two rationale
files 25,930 and 5,931. The figures of the built tree are re-taken there, with `wc -c`.

**In the gate table that arrives under `# Run one phase`, each cell names the artifact and its verdicts
only.** What each artifact must carry is stated at its own gate in the same file, as the map's row for
the table says, so the table no longer repeats it.

## Plan review, round 1

A fresh reviewer read this plan on 2026-12-28 and returned 13 findings: 5 classed defect, 4 gap, 3
unmeasured, 1 escalate. Its dispatch closed clean, naming no path. What each changed here:

1. Check W100.3-C12's `description:` search would have matched the new agent definition's own line:
   the search is bounded to the eleven `SKILL.md` files.
2. Check W100.3-C3 as the spec words it cannot be passed by the approved layout, and this plan had read it
   another way in its own text only: the spec gains a dated SUPERSEDED line with an exact replacement.
3. Check W100.3-C5's second clause was given to a script that lists pointers and compares none: a new
   script opens each target, and its control found the one pointer known to be broken today.
4. Check W100.3-C4 asked a reader for items that stand only in the four briefs, which were not among its
   files: those four questions are answered from the briefs, in a second part.
5. The fallback if the verifier does not read its brief first was one clause: it is now a discounted
   round, another round, and a question to the operator, with no change to the build before their answer.
6. (escalate) A helper of keel's own type loses every tool outside the five, not two: stated whole, and
   put to the operator at the human gate against decision D16. The build follows D16 until then, since
   the file is one line away from either other option and nothing is committed before that gate.
7. The release refuses on a tree the state tool has written to: nothing is written between push and
   release.
8. The verb and arguments that resolve a report were not named: named, with the `defect` or `instance`
   judgement for each.
9. The suites' baseline was taken in the project folder only, and the staged limb read nothing: a
   baseline in the unchanged worktree, the build staged, and a commit-gate run.
10. The release files were counted 6 and listed 5: 5, and 23 in all. Re-taken: 8 + 9 + 1 + 5.
11. Reasoning cut from a section with no rationale entry had nowhere to go: it stays in its body.
12. The new files' sizes with their openers were not stated: measured by a dry run of the copying script.
    The first dry run put `decisions.md` at 4,082 against 4,000; its opener was shortened, and no moved
    text changed.
13. Check W100.3-C7's control was taken with another prompt: re-taken with the check's own brief from the
    project folder, 41,857 bytes.

Corrections the reviewer proposed were re-measured before use: the 2,626 bytes it gave for the section
that moves to `items.md` against this session's 2,625 for the same section without its trailing blank
line; the five release files against `CONTRIBUTING.md`; and the state tool's `-Addresses` text, read in
`keel-state.ps1`.

## Repair after verify round 1, 2026-12-28

Round 1 failed three checks (C3, C5, C10) and noted three items. This section prevails over the text above
where they differ. Every change is in the worktree, staged by path; the patch was taken again (24 files).

- **C3.** The build is unchanged. The spec's line under W100.3-C3 gained a dated CORRECTED line: the record
  does not say how an entry of a rationale file is headed; heading each entry with its rule's heading is this
  plan's choice under "How text moves", and decision D18's for six entries.
- **C5.** `plugins/keel-workflow/skills/keel-plan-workstream/templates/SPEC_TEMPLATE.md`, one line: the pointer
  to the heading "Step 3.5" of `keel-orchestrator/SKILL.md` now holds the heading's long dash (quoted as the
  heading is written, which is why a long dash stands there). This is one of the fifteen other files, and the
  one line of them this phase changes. The layout gives the repair to the build that touches the file; the
  check reads all 24 files, so it is made here, and shown to the operator at the human gate.
- **C12.** The listing under `plugins` is now 20 paths: the 19 above and that file. The spec's line under
  W100.3-C12 gained a dated line with the replacement control.
- **C10.** The changelog entry now says two rules were removed and names both: every phase reading
  `actor-recipes.md`, and the delivery record copied into the spec. It also names the pointer repair.
- **Noted: direction words.** Three moved lines said "above" or "below" of a section that stayed in the body.
  Each now says "in `SKILL.md`": `new-work.md` (4,428 bytes, cap 4,500), `signals.md` (7,562, cap 7,600),
  `decisions.md` (3,993, cap 4,000). Nothing else in those files changed.
- **Noted: the opening of `decisions.md`.** Its "Read when" line now stands before its heading, as in the other
  eight new files. Its heading lines are unchanged (1).
- **Noted: `keel-project-context/SKILL.md` still says the delivery record's contents are appended to the spec.**
  Not changed here: it is a file of another plugin that W100.4 rebuilds. It goes into W100.4's prompt.

After the repair, in the worktree: `check-suite-docs.ps1`, `check-suite-docs.ps1 -CommitGate`,
`test-history-ids.ps1` and `test-plugins-gate.ps1` each exited 0; `gen-suite-docs.ps1 -Write` printed both
inventories current; `pointers.py` printed `in a heading=86  in a line only=3  MISSING=0` and `file there=132
NOFILE=0`; `blocks.py` printed `count=1` on all ten blocks and its control. The three bodies are unchanged
(4,399, 36,829, 30,985).

## Out of scope, kept out

The fifteen other files; every `description:` line; every `.ps1`; the four reports that land in the planning
files and S0202; any change to a cap.
