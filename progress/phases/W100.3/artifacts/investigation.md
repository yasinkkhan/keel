# W100.3 - investigation

Taken 2026-12-28. Four facts the plan needs that grounding did not settle: which lines outside the nine
files name something the layout moves; what the six files not yet read hold; how keel's own agent
definition behaves; and where the build is made.

## 1. Lines outside the nine files that name a moved heading or file

The layout moves, out of the three bodies: `## Step 3 — no project here` (`using-keel/SKILL.md`);
`### Resuming a project that shares its progress`, `### Work for another project is sent, never written
there`, `## Step 0.4`, `## Step 0.5`, `## Step 3.5` and `## Step 4` (`keel-orchestrator/SKILL.md`); most of
`### Signals cross machines; improvements cross back`; the agent recipe of `actor-recipes.md`; and
``### Actor `self` or `external` `` (`keel-run-phase/SKILL.md`).

Searched with `git grep -n -E` for seventeen phrases of those headings and for `actor-recipes`, over
`plugins`, `scripts` and every tracked `*.md` outside `plan`, `record`, `progress`, `reference` and
`CHANGELOG.md`, leaving out the three bodies themselves. Outside the nine files it printed lines that cite
one of these, in three files:

- `keel-close-workstream/SKILL.md`: "Step 0.5 — express or full workstream?" (twice), "Signals cross
  machines" (once), "Step 3.5 — the plan changed" (once).
- `keel-plan-workstream/SKILL.md`: "`keel-orchestrator` Step 3.5" (once).
- `keel-plan-workstream/templates/SPEC_TEMPLATE.md`: "Step 3.5 - the plan changed" (once, written with a
  hyphen; section 3.4 of the record gives its repair to the build that rebuilds that file, which is W100.4).

Every other line it printed names another skill's own "Step 3" or "Step 4" heading, the state tool's own
output line, or ordinary words ("no project here").

Each of the four cited headings stays in `keel-orchestrator/SKILL.md` under the layout, over a line that
names the file its section moved to (section 3.4 of the record). So a reader who follows any of these
pointers still lands on the heading. **No line of the fifteen other files has to change in this build.**
`actor-recipes` is named nowhere outside the nine files.

Positive control: the same search found the four pointers above, so the pattern and the path filter do
match a pointer where one stands; a filter that left `plugins` out would have printed only
`GETTING-STARTED.md`. A second instrument of another kind,
`python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\headings.py`, which looks for a quoted
heading followed by `in <skill>/SKILL.md` over the 24 files, printed 73 pointers to 11 distinct headings: 9
of `keel-orchestrator/SKILL.md`, 1 of `keel-plan-workstream/SKILL.md`, 1 of `keel-run-phase/SKILL.md`. All
eleven are headings the layout keeps in the file named. That script does not see a pointer written without
`in <skill>/SKILL.md` after the quotation, which is why the first search was by heading words.

Not established: a pointer that cites a moved rule by words that are in neither search. Check W100.3-C5
searches again on the built tree.

Inside the nine files the pointers that move with their sections are rewritten in the build:
`keel-run-phase/SKILL.md` cites "When to hand a phase over" in `keel-orchestrator`, which moves to
`references/shared-progress.md`; and `DECISION_BRIEF.md` holds one pointer written with a hyphen where the
heading has a long dash.

## 2. The six files not read at grounding

Read whole: `actor-recipes.md`, `DECISION_BRIEF.md`, `ADVISOR_BRIEF.md`, `PLAN_REVIEW_BRIEF.md`,
`VERIFIER_BRIEF.md`, `TRANSCRIPT_BRIEF.md`. What bears on the plan:

- Each of the four briefs is written to be filled by the dispatching session: an opening comment addressed
  to that session, and slots written `{{...}}`. A helper that reads the brief itself sees the slots
  unfilled. The plan therefore has the helper's own instructions say that each `{{...}}` is filled by its
  caller's message and that a comment is addressed to the caller.
- `TRANSCRIPT_BRIEF.md` is marked keep in every row and stands at 5,143 bytes against a cap of 5,200, so it
  is left as it is.
- `${CLAUDE_PLUGIN_ROOT}` stands in `keel-orchestrator/SKILL.md` twice, `keel-run-phase/SKILL.md` once and
  `using-keel/SKILL.md` once (`grep -c`, which counts lines; each line holds it once), and in none of the
  six. A loaded skill shows this machine's path in its place.

## 3. Keel's own agent definition, tried from a scratch copy

A draft of the definition was put in a scratch plugin (`probe-plugin\agents\keel-helper.md` under
`%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\`, plugin name `keel-probe`), and three short
sessions were started with `claude -p --model haiku --plugin-dir <that plugin> --allowedTools Agent Read`,
each told to start one helper of type `keel-probe:keel-helper`. Figures are from each helper's own
transcript, read by `python scripts/keel-session-measure.py <transcript>`; nothing of a transcript was
printed but tool names and counts.

| Probe | Started from | Helper's prompt | First request, bytes | Tool definitions | What came back |
|---|---|---|---|---|---|
| A | an empty scratch folder | "Reply with the word done." | 17,920 | 6 | `done` |
| B | the project folder | a brief's path and one slot value | 41,859 | 6 | the tool list, the slot value, and a word that stands only in the brief |
| C | the project folder | a brief's path and one slot value | not taken | not taken | both attempts "could not be called" |

- **A helper started inside the project folder was given 41,859 bytes**: system 2,685, tools 11,813,
  messages 27,361. That is under the layout's 60,000 and a third of the 130,372 measured for today's
  default type. Started from an empty folder the same helper was given 17,920, so where the probe is run
  from decides the figure, and check W100.3-C7 is run from the project folder.
- **The helper read its brief first, in 2 of 2 probes.** In probe B its first tool call was Read, on the
  brief's path, and its answer held both the slot value given in the caller's message and a word that
  stands nowhere but in the brief. In probe C it read the brief (two Read calls, no other tool). Two probes
  do not show that a helper does so every time; that stays unmeasured.
- **The harness withholds a tool the definition does not list.** The definition lists Read, Grep, Glob,
  Bash and Write. Asked to list its tools, the helper named those five. Asked in probe C to call `Edit` on
  a scratch file and `Skill`, and to use any tool search it had to obtain them, it reported that neither
  was in its list and that it had no tool search; its transcript holds two tool calls, both Read; and the
  scratch file still read `alpha`. So for a helper of this type "load no keel skill" and "edit nothing"
  stop being prose alone for those two tools. It can still write a file with Write or Bash, so "write only
  your report and scratch" stays prose. The transcript counts six tool definitions where the helper named
  five; which the sixth is was not established.

Positive control: probe B is the control for probe C's absence. The same helper type, asked to use a tool
it does have, made the call (Read, on the path given), so "could not be called" is not a helper that calls
nothing. Broken, a harness that did not withhold would show an `Edit` call in the transcript and `beta` in
the scratch file.

The three probes cost 0.0085, 0.0124 and 0.0135 US dollars as each session's own result reports: 0.0344 in
all, on the small model. A first form of probe C that asked for every permission to be bypassed was refused
by this session's permission check and was not run; the form above asks for no bypass.

Not established: the start of a helper of the real type `keel-workflow:keel-helper`, which cannot exist in
any session until the build is loaded. The scratch copy differs from it in its plugin name alone.

## 4. Where the build is made

A git worktree on a new branch, at `%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\keel`: on this
machine only, outside the project folder, and in a folder named `keel` so that scripts which take a name
from the folder see the same one. Measured: `.gitignore` names no worktree folder, so a worktree inside
the project folder would show in `git status` there, and check W100.3-C13 reads that listing. The state
tool is run from the project folder throughout, never from the worktree.

## Questions settled here without asking

Each is logged with `open-question` and shown at the human gate: the count of cited headings in check
W100.3-C5 (nine is right); that no line of the fifteen other files changes; how the second clause of check
W100.3-C3 is read for a heading that the layout keeps in two files; the order of the enact step; that the
probes above cost 0.0344 US dollars, which no decision of the spec provides for; and what the harness does
with an unlisted tool.
