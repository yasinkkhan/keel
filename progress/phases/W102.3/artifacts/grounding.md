# W102.3 - grounding

Re-plan of W102: add a phase that gets GitHub's run of `suites.yml` on `main` passing again, ahead of
W102.2. Procedure: `keel-plan-workstream` amend mode; checks: the seven fixed re-plan checks.

Measured: the following, on 2026-12-09, at `be35e0c`.

- `keel-state.ps1 status` (exit 0): next is W102.3 `[re-plan]`, brief `plan/prompts/W102.3-prompt.md`;
  W102.1 delivered, W102.2 `planned` and "held by re-plan W102.3", W102.3 `planned`, run orders
  W102.1 #1, W102.2 #2, W102.3 #3; every open phase owned by Yasin Khan (p-3f0f). W102.3's
  `phase.json`: kind `replan`, repos `["keel"]`, owner `p-3f0f`.
- `git ls-remote origin refs/heads/main` printed `be35e0c87bb7ac5808ef524269986944fd7db9e0` (exit 0),
  equal to `git rev-parse HEAD`: nothing unpushed. `be35e0c` touched records paths only, which
  `suites.yml`'s `paths-ignore` skips, so the newest suites run on `main` is still the one for
  `362760c`.
- `gh run list --workflow suites.yml --limit 6 --json ...` (exit 0): run 48199308846, head `362760c`,
  attempt 2, `completed` / `cancelled`, created 2026-12-09T00:48:31Z, updated 07:01:52Z; the five
  before it each `completed` / `success`, with created-to-updated spans of 63, 62, 47, 58 and 43
  minutes (heads `1a4c2bc`, `411f560`, `7e8a58d`, `6080360`, `40a6007`). The prompt's "twelve runs
  took 39 to 63 minutes" is re-taken here for these five only; all five lie inside that range.
- `git grep -c PSModuleAnalysisCachePath 362760c -- scripts` (exit 0): 11 files, 1+1+1+1+2+2+1+1+1+2+4
  = 17 lines: test-commit-gate 1, test-concurrent-writes 1, test-dispatch-check 1, test-items 1,
  test-ordered-plan 2, test-outward-guard 2, test-private-names 1, test-quarantine 1, test-rule-hooks
  1, test-shared-progress 2, test-signal-judgement 4. The same search at HEAD lists 11 files (`git
  grep -c ... HEAD -- scripts | wc -l`). `git grep -l PSModuleAnalysisCachePath 2cb800d -- scripts`
  exit 1, printing nothing: the control that the instrument tells the two commits apart.
- `.github/workflows/suites.yml` read whole: `on: push` to `main` with `paths-ignore` of the records
  paths, and `workflow_dispatch:`; the header names `gh workflow run suites.yml --ref <branch>` as the
  on-demand route; job `runs-on: windows-latest`, `timeout-minutes: 150`, one step running
  `check-suite-docs.ps1 -Strict` under `powershell.exe`. A push to a branch other than `main` starts
  no run by itself.
- The W102 spec read whole (480 lines): sections 1 to 9, decisions D1 to D14, the phase table with
  W102.1 and W102.2, section 5's two phase blocks and the delivery records of W102.0 and W102.1. Line
  14 holds `<!-- keel:phases W102.1,W102.2 run=W102.1,W102.2 -->`; line 3 reads "Status: PLANNED - no
  phase delivered yet."
- The `keel:phases` marker's readers: `git grep -n "keel:phases" -- ':!plan' ':!progress' ':!record'`
  printed only `SPEC_TEMPLATE.md` lines 7 and 20 (the template says "it is machine-read");
  `grep -rn "phases.*run=" plugins --include=*.ps1` printed nothing. Control: the same `git grep`
  without the exclusions prints the marker line of eight specs in `plan/workstreams/` (W92, W93,
  W96, W97, W98, W99, W101, W102) and quotations of it in earlier phases' plans and verify reports,
  so the instrument reads the marker where it exists. No script reads it; earlier planning
  verifiers compared it by eye with the phase table.
- Precedent: `grep -l '"replan"' progress/phases/*/phase.json` lists only W102.3, so this is the
  repository's first re-plan phase; no earlier spec shows an amended phase table to copy.
- The wrapper: `Get-ReplanHolds` (line 3687) holds every unfinished non-replan phase of a workstream
  with an open re-plan; the `add-phase` arm (from line 7759) has no refusal tied to an open re-plan
  other than a second replan; the `revise-phase` arm (from line 7834) accepts `-RunOrder` and has no
  branch for a held phase. So `add-phase -Phase W102.4` and `revise-phase -Phase W102.2 -RunOrder`
  are expected to work at enact; not run, since each writes state.
- `~/.keel/projects/keel/phases/W102.1/scratch/cache-timing.ps1` read whole (21 lines): three child
  `powershell.exe -NoProfile -Command` runs that look up a command, with the default cache, then
  three with `PSModuleAnalysisCachePath` set into a fresh folder, then whether the cache file exists
  and `Get-Module -ListAvailable` count. Its results are quoted in the prompt from the W102.1
  delivery record; not re-run here (see Not read).
- Line-ending pins (`git check-attr eol`): the spec, `progress/` artifacts and `plan/prompts/` are all
  `lf`.

Not read:

- The cache-timing probe was not re-run, nor any suite timed: the re-plan changes no script and its
  checks do not rest on those figures; the new phase re-takes them on GitHub's runner, which is the
  measurement that matters.
- The two CI logs beside the probe (`ci-bad.log`, `ci-ok.log`): the prompt and the W102.1 delivery
  record say the step prints nothing until `check-suite-docs.ps1` ends, so neither names a suite; the
  new phase's diagnosis does not depend on them.
- How many modules GitHub's `windows-latest` image lists, and whether PowerShell 5.1 writes the
  analysis cache under some other condition: the new phase's subject (its investigate gate).
- `DESIGN-CHARTER.md`: this phase changes nothing under `plugins/`, and the gate that requires it
  covers plugin changes.
- W102.2's draft prompt in W102.1's scratch (`w102-2-head.md`, `w102-2-tail.md`): W102.2's prompt is
  written when the phase before it delivers, which after this re-plan is the new phase, not here.
