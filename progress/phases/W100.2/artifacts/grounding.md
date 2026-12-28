# W100.2 - grounding

Taken 2026-12-27, in the project folder, on the tree at commit `67b97da` (`git rev-parse --short HEAD`), which
`git ls-remote origin refs/heads/main` also answers. `keel-state.ps1 status` named W100.2 as next, with its brief.

Scratch files named below are in `%USERPROFILE%\.keel\projects\keel\phases\W100.2\scratch\`.

## Measured

Measured: each item below names the command or the file and what came back.

**Read whole, with the Read tool:** `DESIGN-CHARTER.md` (713 lines); the spec
`plan/workstreams/W100_what-every-session-carries-cut-down.md` (all of it, sections 1 and 3 among them);
`record/W100/W100.1-before.md`; `plan/prompts/W100.2-prompt.md`; and all 24 skill files. Three of the 24
(`using-keel`, `keel-orchestrator` and `keel-run-phase`) were read as the skill bodies this session loaded; the
other 21 with the Read tool.

**The 24 files and their sizes.** `ls plugins/*/skills/*/SKILL.md plugins/*/skills/*/templates/* plugins/*/skills/*/references/* | xargs wc -c`
printed 24 files and `379728 total`. The eleven `SKILL.md` sizes equal the spec's section 1 one for one
(`keel-orchestrator` 97,944 down to `keel-documents` 5,591); the thirteen others sum to 84,283.

**The headings.** `python sections.py . tsv` (scratch), which reads each file as bytes and splits it at lines that
start with one to six `#` and a space, printed `TOTAL files=24 headings=237 bytes=379728` and 261 rows (237
headings and 24 rows for the text before a file's first heading). It asserts, file by file, that the rows sum to
the file's size. The spec's control figures hold: 24 headings in `keel-orchestrator/SKILL.md`, 18 in
`keel-run-phase/SKILL.md`, 15 in `keel-plan-workstream/SKILL.md`. Every one of the 24 files has 0 CRLF pairs.
Seven of the 237 heading lines are inside a code block of a template (the shape a template gives its
reader): 3 in `DECISION_BRIEF.md`, 3 in `VERIFIER_BRIEF.md`, 1 in `SPEC_TEMPLATE.md`; they are counted, as
the spec's definition counts them. (Corrected 2026-12-27 at the investigate gate: this line first said
twelve, written before the count was taken.)

**The descriptions.** `grep -m1 '^description:' <file> | wc -c` over the eleven `SKILL.md` files, in `ls` order:
872, 1,520, 887, 901, 949, 940, 976, 844, 1,136, 1,094, 964; total 11,083, the spec's figure.

**Today's sums.** 7,064 + 97,944 + 40,064 = 145,072 (the three bodies a delivery phase loads); with
`keel-plan-workstream` 43,405, 188,477. Both equal the spec.

**The ten cited headings, and nine more.** `python pointers.py .` (scratch) flattens each of the 24 files and
lists every double-quoted phrase that stands next to a skill's name, in either order. It printed
`TOTAL pointers=113 distinct=26`; one of the 26 is not a pointer (the dispatch name `advisor <n>` beside
`keel-state`). Folding the short and the long form of one heading together, the pointers name 19 places:

- the spec's ten: eight headings of `keel-orchestrator/SKILL.md`, "When the change comes from a meeting" in
  `keel-plan-workstream/SKILL.md` (3 pointers) and "Write the next phase's prompt" in `keel-run-phase/SKILL.md`
  (1 by this pattern);
- nine the spec's count did not hold, because its pattern asked for `/SKILL.md` after the skill's name:
  "Rebuilding the index" in `keel-project-context` (7 pointers from 7 files, the most widely cited of the
  nine), "What a current-state page may say" there (1), "Step 0.5" (2) and "Step 3.5" (3, one of them written
  with a hyphen where the heading has a dash) in `keel-orchestrator`, two bold passages of `keel-orchestrator`
  that are not headings ("A file is named by its full path, as text", 2; "When to hand a phase over", 1),
  "Decomposing an area" in `keel-plan-epic` (1), "The check set covers what the row demands" in
  `keel-plan-workstream` (1) and "Before anything: what kind of phase is this?" in `keel-run-phase` (1).

The count is still a floor: a pointer with words between the skill's name and the quotation is not matched
(`keel-plan-workstream` cites "Write the next phase's prompt" after the words `gate 8,`), and pointers by number
("gate 5", "Step 9", "question 4") are not quoted phrases at all.

**The scripts that read a skill file.** `git grep -l -E "skills|SKILL" -- scripts .githooks .github .claude`
printed 19 paths. Read by what each does with a skill file:

- `scripts/gen-suite-docs.ps1` lists the folders under each plugin's `skills` folder that hold a `SKILL.md`,
  and writes their names into `README.md` and `ARCHITECTURE.html`. It reads no line of a skill.
- `scripts/check-suite-docs.ps1` reads every tracked file, the skill files among them, for an entry of the
  private-names list, a record id, a user folder path and line endings, and every `.ps1` and `.md` file for a
  direct write of `state.json`. It names no heading of a skill.
- `scripts/keel-session-measure.py` counts a Read of a path that matches
  `/skills/(using-keel|keel-<name>)/.../<file>.md`, so a new `.md` file anywhere under a skill's folder is
  counted as skill text.
- `scripts/keel-plugins-gate.ps1` and its suite `scripts/test-plugins-gate.ps1` match paths under `plugins/` in
  a command's text; `scripts/test-history-ids.ps1` uses made-up skill paths as fixtures. None reads a skill.
- The other twelve name `skills` only in the path of the state tool or of the dashboard's scripts.
- **Two tools print a pointer into a skill**, found by a second search, over the scripts inside `plugins/`
  (`git grep` for the cited headings, `Step <n>`, `gate <n>` and skill names in `.ps1`, `.json`, `.js`, `.html`):
  `keel-index.ps1` prints `command under "Rebuilding the index" in the keel-project-context skill`, and
  `keel-state.ps1` prints `(keel-run-phase gate 5)` and `Run keel-close-workstream to route its friction.`
  The state tool does not change in W100 (D3), so those three must stay true of the rebuilt skills.

**The state tool sets aside named paths when it compares what a verify round read.** `keel-state.ps1`, at the
lines commented `gate 8`, exempts `reference/INDEX.md`, `plan/handoffs/*.md`, the workstream's own spec and
`plan/prompts/<workstream>.*-prompt.md`. A record gate that writes one line into the spec, in place of the
whole record, still writes only the spec.

**W100.1's figures, re-taken.** `python scripts/keel-session-measure.py --phase W104.3` exited 0 with nothing on
its error stream and printed, for each of that session's two compactions, `body_bytes=39093+60114+6221`,
`held_for_reload=97154` and `skill_bodies_reentered=105615`, and for its three helpers request sizes of 128,686,
142,611 and 134,664 bytes. Each equals the record's cell. Control: the same run's first line of figures printed
`compactions=2`, so the script found the compactions.

**The eleven reports.** `keel-state.ps1 signals`, written to a scratch file (632,371 bytes; it was not printed
into the session), holds an open entry for each of S0174, S0176, S0177, S0179, S0180, S0181, S0182, S0190,
S0202 and S0207 with its full text, each judged CONFIRMED at W97.1 or W101.1 and none with a final verdict.
S0209 is listed by title only, since it was filed on another machine; its text was read from its issue on the
signals repository (`gh issue view 39`, state OPEN) and from its row in `record/W101/W101.1-triage.md`.

**What a phase writes.** `wc -c` of the six baseline phases' files (the figures are in the record's section 5):
the specs of W96, W98, W104 and W105 are 34,342, 50,757, 96,094 and 44,135 bytes; W108 has no spec and W96.0
and W108.1 no prompt; the four prompts are 9,950 to 16,162 bytes. The spec's control for W100.2-C7,
`wc -c plan/workstreams/W96_pushes-stop-waiting-on-unchanged-code.md`, printed 34,342.

**No helper type is named and no agent definition ships.** `git grep -o -i 'general-purpose' -- plugins | wc -l`
printed 0 and `git ls-files 'plugins/*/agents/*' | wc -l` printed 0. Control: `git grep -o -i 'subagent' --
plugins | wc -l` printed 52. `git ls-files '*.py' | wc -l` now prints 1, the measuring script W100.1 added.

**Line endings.** `git check-attr eol` gives `lf` for this phase's artifacts, for `record/W100/W100.2-layout.md`,
for the spec, the next prompt and `reference/INDEX.md`.

## Not read

Not read: the transcripts of the six baseline sessions, beyond the one run of the measuring script above, which
prints numbers only; the other five sessions' figures, taken from W100.1's record as its verifier confirmed
them; the frozen private records (D6); the suites under `scripts/` beyond the lines that name a skill file,
since this phase changes none of them; the state tool beyond the lines that name a skill, a gate or a prompt;
the dashboard's page and scripts, which W100 does not touch; `CONTRIBUTING.md`, read at W100.3 when a plugin
changes. Not measured: whether a body between 39,093 and 60,114 bytes comes back whole after a compaction;
what a helper of a type keel would define itself is started with; whether half is reachable without losing a
rule, which is what this phase's map is for.
