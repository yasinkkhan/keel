# W100.4 - grounding

Taken 2026-12-28, in the working tree this machine loads keel from, at commit `e939c97` on `main`.
`DESIGN-CHARTER.md` was read in full with the Read tool first, then the spec
(`plan/workstreams/W100_what-every-session-carries-cut-down.md`), the prompt
(`plan/prompts/W100.4-prompt.md`), `progress/phases/W100.3/artifacts/delivery-record.md` whole, the sections of
`progress/phases/W100.3/artifacts/plan.md` the prompt names and its "Headings", "Checks" and "The enact step"
sections, and of `record/W100/W100.2-layout.md`: its reading guide, the map rows and the question lists of the
fifteen files, the totals of the map, and sections 3 and 4 whole.

This session runs on the skills as W100.3 rebuilt them, the first phase to do so.

## The snapshot, re-measured

Measured: `git ls-remote origin refs/heads/main refs/heads/release 'refs/tags/v0.106.0*'` (exit 0) answered
`e939c9701ebdf11a4b5c369586b8dcb62e447e20` for `main`, and `8b679984cf4e9e89f8ec296670811164bcfbfa06` for both
`release` and the tag. `git rev-parse HEAD` printed the first. The prompt says `main` on `origin` is at
`8b67998` with one records commit above it; it is two commits above it now (the delivery records, and the
acknowledgement of keel 0.94.0 for this project), and nothing here is unpushed. `git status --short` printed
nothing at the session's start.

Measured: `git diff --name-only 8b67998 HEAD -- plugins scripts` printed nothing (exit 0), so no file under
`plugins/` or `scripts/` has changed since the release. Control: the same command with no path filter printed
11 paths, so it does print changed paths.

Measured: `wc -c` of the three bodies: `using-keel/SKILL.md` 4,399, `keel-orchestrator/SKILL.md` 36,829,
`keel-run-phase/SKILL.md` 30,985; together 72,213, as the prompt says. `keel-plan-workstream/SKILL.md` is
43,405. `SPEC_TEMPLATE.md` is 9,698 and `PHASE_PROMPT_TEMPLATE.md` 5,523, as the prompt says.

Measured: `wc -c` and `grep -c -E '^#{1,6} '` (a count of heading lines) over each of the fifteen files, in
the order the map lists them: `keel-project-context/SKILL.md` 16,806 and 10; `keel-dashboard/SKILL.md` 21,549
and 9; `keel-documents/SKILL.md` 5,591 and 9; `keel-tracker/SKILL.md` 6,573 and 9;
`keel-close-workstream/SKILL.md` 26,872 and 17; `keel-plan-epic/SKILL.md` 11,248 and 9; `EPIC_TEMPLATE.md`
5,344 and 9; `FIXED_CHECKS_PLANNING_WORKSTREAM.md` 1,021 and 1; `keel-plan-project/SKILL.md` 18,329 and 13;
`PROJECT_CHARTER_TEMPLATE.md` 8,681 and 12; `keel-plan-workstream/SKILL.md` 43,405 and 15;
`FIXED_CHECKS_PLAN.md` 3,607 and 1; `FIXED_CHECKS_REPLAN.md` 1,522 and 1; `PHASE_PROMPT_TEMPLATE.md` 5,523
and 10; `SPEC_TEMPLATE.md` 9,698 and 12. The headings sum to 137, the figure check W100.4-C2 gives, and each
size equals the map's figure for its file but `SPEC_TEMPLATE.md`, two bytes over since W100.3's pointer
repair. From the map, by another instrument (a script that cuts each file at its heading lines and sums the
pieces, `%USERPROFILE%\.keel\projects\keel\phases\W100.4\scratch\floors.py`): 152 rows over the fifteen
files, which is 137 headings and fifteen rows for the text before a first heading, each file's pieces summing
to its `wc -c`.

Measured: the eleven `description:` lines, by `grep -m1 '^description:' <file> | wc -c` for each `SKILL.md` in
the order `ls` gives them: 872, 1,520, 887, 901, 949, 940, 976, 844, 1,136, 1,094, 964; summed, 11,083, the
control check W100.4-C4 states.

Measured: `git ls-files` lists 33 `.md` files under the eleven skill folders: the 24 of the map and the nine
W100.3 created. `plugins/keel-workflow/agents/` holds `keel-helper.md`.

Measured (check W100.4-C7's control): `keel-state.ps1 signals` (exit 0, 1,184 lines), read by
`%USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\verdicts.py`, printed `final=none` with the mark `*`
for S0176, S0177, S0179, S0180 and S0202. Control in the same run: S0174 and S0175 printed `final=PROMOTED`.

Measured (check W100.4-C12's baseline, in the project folder): `scripts/check-suite-docs.ps1`,
`scripts/test-history-ids.ps1` and `scripts/test-plugins-gate.ps1`, each run with `env -u PSModulePath
powershell.exe -NoProfile -ExecutionPolicy Bypass -File`, each exited 0; the last two printed `117 case(s), 0
failure(s)` and `220 case(s), working tree 0 failure(s)`. The baseline in the worktree itself is taken when
the worktree is cut.

## The prompt's instructions, re-taken

Measured: the three items the first build left for this phase.

- `keel-project-context/SKILL.md`, under `## How the documentation accumulates`, holds "its contents are
  appended" (`grep -n -i -E 'append'` prints one line, in the paragraph that begins "Do not confuse"). It is
  in a section the map moves whole to `keel-project-context/references/documentation.md`.
- `keel-orchestrator/references/rationale.md` is 25,930 bytes. `grep -n -i -E '\b(above|below)\b'` prints 14
  lines there: 24, 47, 53, 65, 74, 78, 104, 122, 158, 174, 198, 208, 271, 292. The prompt names eight of them
  (24, 53, 65, 78, 158, 174, 198, 208). The other six are "the rung above" (74, 104, 122), "the measurement
  above" (271), one that names its section in the same clause (47) and one that names
  `keel-plan-workstream/SKILL.md` (292); which of the fourteen point at text that is not in that file is read
  line by line in the investigation.
- `keel-orchestrator/references/shared-progress.md` holds "When to hand a phase over" twice
  (`grep -n -F`): as the bold line that opens its rule, and in a pointer further down that names
  `keel-orchestrator` for it.

Measured: the scratch scripts the prompt names are on this machine: `pointers.py`, `blocks.py`, `build.py`
and `moved.py` under `%USERPROFILE%\.keel\projects\keel\phases\W100.3\scratch\`, with `verify-1` and
`verify-2`; `verdicts.py`, `cited.py` and `headings.py` under the W100.0 scratch folder. `python --version`
prints `Python 3.14.0`.

Measured: the caps of section 3.2 of the record against the map's own marks, by `floors.py`: for each file,
the bytes of the rows the map marks keep, and what the cap then leaves for every other row. For fourteen
files the kept rows fit under the cap. For `keel-close-workstream/SKILL.md` they do not: its fifteen kept
rows hold 24,598 bytes and its cap is 23,400. The investigation takes this up.

## What moved since the prompt was written

Nothing in the files this phase changes. The prompt's "measured at W100.3's delivery" figures each re-took
to the same value, except where `main` stands, as above.

Not read: the map rows and question lists of the nine files of W100.3, beyond the lines that say what each
`description:` must still say (they are read when those three descriptions are written); section 5 and the
appendix of the record (no trial in it is of a file this phase rebuilds); the four templates the map keeps
whole (`EPIC_TEMPLATE.md`, `FIXED_CHECKS_PLANNING_WORKSTREAM.md`, `PROJECT_CHARTER_TEMPLATE.md`,
`FIXED_CHECKS_REPLAN.md`), which this phase does not change; the bodies of `keel-dashboard`, `keel-documents`
and `keel-tracker` below their frontmatter, read at the build; `scripts/keel-session-measure.py`, which this
phase runs only for the routing probe's cost; W100.3's `verify-1` and `verify-2` scripts, opened when a
check here reuses one.
