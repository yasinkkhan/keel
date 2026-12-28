# W100.3 - grounding

Taken 2026-12-28, in the working tree this machine loads keel from, at commit `37a0336` on `main`.
`DESIGN-CHARTER.md` was read in full with the Read tool before anything else, then the spec
(`plan/workstreams/W100_what-every-session-carries-cut-down.md`), the prompt
(`plan/prompts/W100.3-prompt.md`) and, of `record/W100/W100.2-layout.md`: its reading guide, the map rows of
the nine files, the sixteen questions re-taken, the question lists of the nine files, sections 3 and 4 whole,
"What the layout makes lighter" of section 5, and the appendix.

## The snapshot, re-measured

Measured: `git ls-remote origin refs/heads/main` answered `37a03361f69cb811ae66c9083523a505f1ca8034`, equal to
`git rev-parse HEAD`. The prompt says `main` on `origin` is at `358f064`; it has moved one commit, to the
commit that holds W100.2's delivery records and this phase's prompt. `git status --short` printed nothing.

Measured: `git diff --name-only 67b97da HEAD -- plugins scripts` printed nothing (exit 0), so no file under
`plugins/` or `scripts/` has changed since the record's commit. Control: the same command with no path
filter lists the records of W100.2, so the command does print changed paths.

Measured: `wc -c` of the nine files, each equal to the prompt's "Today" column: `using-keel/SKILL.md` 7,064;
`keel-orchestrator/SKILL.md` 97,944; `keel-orchestrator/references/actor-recipes.md` 7,755;
`keel-orchestrator/templates/DECISION_BRIEF.md` 11,425; `keel-run-phase/SKILL.md` 40,064;
`keel-run-phase/templates/ADVISOR_BRIEF.md` 4,373; `PLAN_REVIEW_BRIEF.md` 10,525; `VERIFIER_BRIEF.md` 9,668;
`TRANSCRIPT_BRIEF.md` 5,143; total 193,961. The three bodies sum to 145,072.

Measured: `git ls-files` of `*.md` under the three skill folders lists nine files (the nine above), and
`git ls-files 'plugins/*/agents/*' | wc -l` prints 0, so no agent definition exists yet. `plugins/keel-workflow`
holds one folder, `skills`.

## The two counts the prompt asked to be re-taken

Measured (check W100.3-C3, "100 headings"): `grep -c -E '^#{1,6} '` over each of the nine files printed 24
(`keel-orchestrator/SKILL.md`), 7 (`actor-recipes.md`), 13 (`DECISION_BRIEF.md`), 18
(`keel-run-phase/SKILL.md`), 6 (`ADVISOR_BRIEF.md`), 6 (`PLAN_REVIEW_BRIEF.md`), 7 (`TRANSCRIPT_BRIEF.md`), 12
(`VERIFIER_BRIEF.md`) and 7 (`using-keel/SKILL.md`): 100. This count is by lines, which is what a heading is.
From the map, by a different instrument (an `awk` count of table rows that open with a number, between the
nine files' sub-headings of section 1): 109 rows, which is 100 headings and nine rows for the text before a
first heading. The file headings of section 1 state the same nine counts. The spec's figure stands.

Measured (check W100.3-C5, "nine headings"): the check's count is right as written, and gains no SUPERSEDED
line. Section 1 of the spec names ten cited headings: eight of `keel-orchestrator/SKILL.md`, one of
`keel-plan-workstream/SKILL.md` and one of `keel-run-phase/SKILL.md`. The check speaks of the nine "cited in
these files", eight and one, and leaves out the one in `keel-plan-workstream/SKILL.md`, which is not one of
this phase's nine files. Section 3.4 of the record lists all ten because it covers both builds.
`python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\cited.py`, run here from the project folder,
printed twelve lines (three headings are searched as two phrases each), every one with `in-headings=1`:
ten for `keel-orchestrator`, one for `keel-plan-workstream`, one for `keel-run-phase`. A heading that was
missing would print `in-headings=0`; the script takes a commit as an argument, and is the same instrument
the spec's control names.

## The prompt's instructions outside its snapshot, re-taken

Measured: the files the prompt tells this phase to create do not exist yet: `using-keel/references/`,
`keel-run-phase/references/` and `plugins/keel-workflow/agents/` are absent, and
`keel-orchestrator/references/` holds `actor-recipes.md` alone.

Measured: the scripts the prompt names exist under `scripts/`: `gen-suite-docs.ps1`, `check-suite-docs.ps1`,
`test-history-ids.ps1`, `test-plugins-gate.ps1`, `keel-release.ps1`, `keel-session-measure.py`. None was run
at this gate.

Measured: the versions a release would move. `plugins/keel-workflow/.claude-plugin/plugin.json` reads
`0.93.0`, and `.claude-plugin/marketplace.json` reads `0.105.0` for the marketplace and `0.93.0` for
`keel-workflow`. `git describe --tags --abbrev=0 --match 'v*'` printed `v0.105.0`, and `git ls-remote origin`
shows `refs/heads/release` and `refs/tags/v0.105.0` both at `6dc4208`. So the marketplace version at `HEAD`
is already tagged, and this change takes a bump in both manifests (`CONTRIBUTING.md`, "The change process").

Measured: `CONTRIBUTING.md` says a release waits for GitHub's run of the suites on the pushed commit, which
takes about an hour, and that `scripts/keel-release.ps1` refuses without it. The prompt's enact step lists
"cut the release" before "read GitHub's suites run"; the order that works is push, wait for the run, then
cut the release. This is a fact about the order of the enact step, carried into `plan.md`.

Measured (check W100.3-C9's control): `keel-state.ps1 signals`, piped to
`python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\verdicts.py S0174 S0181 S0182 S0190 S0207 S0209 S0175`,
printed `final=none` for the six reports and `final=PROMOTED` for S0175, and
`without a final verdict: 6 of 7`. Five of the six carry the mark `*` and S0209 the mark `<`.

Measured: the source files hold `${CLAUDE_PLUGIN_ROOT}` where a loaded skill shows this machine's path, by
the trial text in the record's appendix; each occurrence is counted in the files at the plan gate.

Measured: an agent definition's form, read from one installed plugin's agent file on this machine (its
frontmatter keys only: `name`, `description`, `model`, `color`, `tools`, the last a list of tool names).
Whether the harness withholds a tool the list leaves out is unmeasured, as the prompt says; this phase
measures it.

## What was not read

Not read: the fifteen other skill and template files, beyond knowing their paths; `plan.md` enumerates the
lines in them that name a moved heading or file, by a search at the investigate gate. Not read: sections 1
and 2 of the record for those fifteen files, and section 5's tables of sizes, which this phase does not act
on. Not read: `record/W100/W100.1-before.md`, whose figures the prompt quotes; the one this phase leans on,
a helper's start, is re-measured by check W100.3-C7 and not inherited. Not read: the six reports' bodies on
GitHub; their approved text is section 4 of the record, read whole. Not run: any suite, the measuring
script, and a helper from keel's own agent definition, which does not exist yet. The sixteen questions'
items were not looked up again in the skills here: W100.2 re-took them, and check W100.3-C4 has a fresh
reader take them from the rebuilt files.
