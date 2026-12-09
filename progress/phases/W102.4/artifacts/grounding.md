# W102.4 grounding - 2026-12-09

Phase: W102.4, GitHub's run of the suites passing again. Prompt `plan/prompts/W102.4-prompt.md`,
spec `plan/workstreams/W102_six-open-defects-fixed.md` section 5 (W102.4 block), D14 to D19 in
section 3.

Measured: run from the project folder at `672a098` (HEAD, clean working tree, `git pull --ff-only`
"Already up to date"):

- `git ls-remote origin 'refs/heads/*'` (exit 0): `672a098...` `refs/heads/main` and `411f560...`
  `refs/heads/release`, nothing else. So `main` has moved past `be35e0c` (the prompt's snapshot) to
  `672a098`, the re-plan's record commit, which touched records paths only and so started no run.
- `gh run list --workflow suites.yml --limit 6 --json ...` (exit 0): the newest run is still
  48199308846, `push`, `main`, head `362760c`, `cancelled`, created 2026-12-09T00:48:31Z, updated
  07:01:52Z (both attempts). Before it, 47955005147 (`1a4c2bc`, success, 00:34:50 to 01:37:56, 63
  minutes), 47716945365 (`411f560`, success, 62 minutes), 47667681215, 47449126201, 47416811129, all
  success. No run since the cancelled one.
- `git grep -n PSModuleAnalysisCachePath -- scripts` (exit 0): 17 lines in 11 files
  (`git grep -l ... | wc -l` 11, `git grep -o ... | wc -l` 17), the same eleven suites and per-file
  counts the prompt lists. Each line is `$env:PSModuleAnalysisCachePath = Join-Path <scratch root>
  'ModuleAnalysisCache'`, set just before `$env:USERPROFILE` is moved. Control:
  `git grep -c PSModuleAnalysisCachePath 2cb800d -- scripts` exits 1 and prints nothing, as the prompt
  states.
- `.github/workflows/suites.yml` read whole: `on: push` to `main` with `paths-ignore` of the six
  records paths, and `workflow_dispatch:`; `runs-on: windows-latest`, `timeout-minutes: 150`; one
  step running `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/check-suite-docs.ps1
  -Strict`. As the prompt states.
- `~/.keel/projects/keel/phases/W102.1/scratch/cache-timing.ps1` read: it times three child
  `powershell.exe -NoProfile -Command <command discovery>` starts with the default cache and three with
  the variable pointed at a file in a fresh folder, and reports whether that file exists afterwards.
  It does not move `USERPROFILE`, so it does not time the condition before `362760c` (user folder
  moved, no variable).
- `scripts/test-items.ps1` lines 92-115 and `scripts/test-concurrent-writes.ps1` lines 555-570 read:
  the variable is set immediately before `$env:USERPROFILE = <scratch>`; every wrapper call is a fresh
  child `powershell.exe`, so a child that analyses the modules pays that on every call.
- The PowerShell source behaviour that would explain "no cache file written" (the analysis cache is
  saved by a task queued to run some seconds after the last update, so a child that exits sooner never
  saves it) is recalled, not measured: it is a hypothesis for investigate to test on the runner.

Case counts for C4 ("a case count at least its count at W102.4's grounding"): no suite is changed
yet, and which suites change is not known until the cause is. The count for each suite the phase
changes is taken by running that suite at `672a098` (this grounding's HEAD) before its edit, and
recorded in `investigation.md` or the plan; this file names the commit they are counted at.

Not read: the twelve older successful runs' logs (their durations are the D18 baseline already
measured at W102.3 and re-confirmed above for the five newest); the cancelled run's logs again
(quoted at W102.3, and no run has happened since that could change them); every one of the eleven
suites in full (two read at the lines that set the variable; the 17 lines' form is uniform in the
grep output); GitHub's runner image contents, module count and timing, which no local command can
read and which investigate measures by dispatch (D16); the PowerShell 5.1 source for the cache's
save timing, which is not on this machine.
