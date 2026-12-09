# Investigation - W102.2 (the state tool under PowerShell 7, the resolve line, clearing repos; the release)

Measured 2026-12-09, at `3f9f1f4` (the wrapper unchanged since `2cb800d`; `grounding.md`).

## 1. Where the refusal goes, and what runs before it

- `[System.Management.Automation.Language.Parser]::ParseFile` on the wrapper (under
  `powershell.exe`): `errors=0`, `paramEnd=149`, `first=$ErrorActionPreference = 'Stop'`,
  `firstLine=151`, `begin=False process=False dynamicparam=False`. So the script is one end block,
  and a statement put directly after the `param(...)` block, ahead of line 151, is its first: every
  verb, and the no-verb help (the `if ([string]::IsNullOrWhiteSpace($Command))` block under
  `# ==== main ==`), runs after it.
- Before the end block runs, only parameter binding happens. The `param` block's defaults
  (`sed -n 42,149p | grep -n '='`): `[int]$RunOrder = -1` and `[int]$Issue = 0`, both literals, and
  the `Position = 0` attribute. No default reads a file or the environment.
- The wrapper parses and runs under PowerShell 7 today: `pwsh -NoProfile -ExecutionPolicy Bypass
  -File <wrapper>` exited 0 and printed 115 lines, the first `keel-state.ps1 - the only writer of
  keel project state.` So a refusal placed first is reached under `pwsh`; a parse failure there would
  have printed no help.
- `$PSVersionTable.PSEdition`: `Core` under `pwsh` 7.6.11, `Desktop` under `powershell.exe`
  5.1.26100.10248 (both printed by this session). The key exists from 5.1; an older Windows
  PowerShell has none, which reads as `$null` before `Set-StrictMode` is set.
- How the wrapper prints a refusal: `function Fail` writes `KEEL-STATE: <message>` to standard error
  with `[Console]::Error.WriteLine` and exits with the code. Functions are defined below line 151, so
  the refusal cannot call `Fail`; it writes the same way inline.

## 2. The resolve line

- The `resolve-signal` arm's branch without `-CloseIssue` is the `else` of `if ($CloseIssue)` and
  holds one statement, the `Say` printing `Issue #$issueNum is still OPEN on GitHub. Re-run with
  -CloseIssue to close it, or close it by hand.` No `Invoke-Native`, `Resolve-Gh` or `$gh` occurs in
  that branch: the arm's `Invoke-Native` and `Resolve-Gh` calls all sit inside `if ($CloseIssue)`.
- Other lines the arm prints on that path: `Signal $Id -> $($asUpper): $Detail` (the detail is the
  caller's text) and, for `-Into` only, the carried-judgement lines. `-As PROMOTED -Addresses
  instance` prints `The signal STAYS OPEN ...` but exits before the issue branch and is not this
  path; the row uses `-As REJECTED`.
- `scripts/test-signal-judgement.ps1` group LINK already has the fake `gh` this check needs:
  `New-AnsweringGh` writes a `gh.cmd` that appends every call's arguments to a log
  (`echo %*>>"<log>"`), `Invoke-WrapperGh` puts it first on `PATH` with `KEEL_OUTWARD=allow`, and
  `Get-GhLogLines` / `Get-NewLines` read it. Row LINK2 shows the fake records a `-CloseIssue`
  resolution as two lines (`api --method POST ...` and `issue close ...`).

## 3. `revise-phase -Repos`

- The arm sets repos with `if ($Repos) { $revNames = @(Split-Csv $Repos); Assert-ReposDeclared
  -Proj $proj -RepoNames $revNames; Set-Prop $p 'repos' $revNames }`. `Assert-ReposDeclared` reads
  `keel.json`'s `repos` names and fails 94 on any it does not hold; it returns at once for an empty
  list. So at `2cb800d` `-Repos none` fails 94 in a project that declares no repo named `none`, and
  stores `['none']` in one that does.
- `add-phase` with no `-Repos` stores `repos = @(Split-Csv $Repos)`, an empty list; nine committed
  phase files here hold `repos`, and five of them (`W100.0`, `W102.0`, `W103.1`, `W94.0`, `W95.0`)
  hold `[]` (a Python read of each `progress/phases/*/phase.json`). So an empty list is a form
  every reader already meets.
- The implement gate reads `@(Get-Prop $PhaseObj 'repos' @())`; for an agent phase with a count of 0
  it accepts a `changes-*.patch` or an `act-log.md` and refuses neither at 96 (the message naming
  `revise-phase -Repos`). With a declared repo it needs that repo's patch.
- `add-repo` needs the path to exist on disk (94 otherwise) and a name matching
  `^[A-Za-z0-9][A-Za-z0-9._-]*$`, which `none` does; `-RepoPath .` resolves to the project folder.
- `-Needs none` is read by `Read-NeedsParam` as `$RnRaw.Trim() -eq 'none'`: case-insensitive, as
  PowerShell's `-eq` is, and `Assert-ReposDeclared`'s `-notcontains` is case-insensitive too.
- The help block has no line for `revise-phase -Repos`: its `revise-phase` lines are `-Correction`,
  `-Needs <ids|none>` and `-Kind`.
- `check-suite-docs.ps1` section 12 (the help names every verb) takes a help line as a verb list only
  when every token on it matches `^[a-z][a-z0-9-]*$`; a prose line with quotes is not one.

## 4. The suites

- Case counts at this phase's grounding: `grounding.md`.
- `test-shared-progress.ps1`: `Invoke-K` runs `powershell.exe` only, with
  `PSModuleAnalysisCachePath` set to the scratch root's cache and `Initialize-ScratchModuleCache`
  called; a `pwsh` call has to be made inline. Group STAMP already builds a committed shared project
  and rewrites a stamp with `Set-FixtureJson` (defined in STAMP, before the place the new rows go).
  `$script:InconCount` is printed in the summary and never incremented; `check-suite-docs.ps1` reads
  only `<n> case(s), <n> failure(s)` from each suite (its lines 1684 to 2117 by
  `grep -n -iE "inconcl|failure\(s\)"`: no `inconcl` match).
- `test-shared-progress.ps1` has no `Set-RowsFailed`: a setup call through `Assert-K` that fails
  throws, and the suite exits 6. A row that must fail under the old wrapper has to call through
  `Invoke-K` up to its assertion.
- `test-ordered-plan.ps1`: each group's rows are listed in `$rows` and its `catch` calls
  `Set-RowsFailed`, so a refused setup fails the rows instead of stopping the run; `Complete-Phase`,
  `Invoke-X` and `New-Fx` build a machine-local fixture.

## 5. Risk found: a shared module analysis cache

The suites point every child at one cache file under their scratch root and warm it once, because a
child that re-analyses modules costs about 24 s on GitHub's runner (W102.4). PowerShell 7 reads the
same variable, `PSModuleAnalysisCachePath`. Whether a `pwsh` child would rewrite that file in a form
the 5.1 children then re-analyse is unmeasured, and a slowdown there is what timed GitHub's run out
before. The `pwsh` calls therefore get a cache path of their own in the scratch root (decided in
`plan.md`), so the 5.1 children's file is never handed to `pwsh`.

## 6. The release

- `.claude-plugin/marketplace.json` `"version": "0.99.0"`, `keel-workflow` `0.91.0`;
  `plugins/keel-workflow/.claude-plugin/plugin.json` `0.91.0`; `CHANGELOG.md` opens
  `## marketplace 0.99.0 - 2026-12-06`.
- `gh run list --workflow suites.yml --limit 3`: `completed success` for 48359107599 (`main`, `push`,
  W102.4's commit, 1h12m6s), 48330164867 (`ci-timing`, success) and 48301076043 (`ci-timing`,
  cancelled). `main`'s head `3f9f1f4` is a records-only commit, which starts no run. This is C9's
  control re-taken: a run for a pushed commit prints a row, and `3f9f1f4` has none.

## Positive control

Positive control: each absence above has a control on the same instrument. The parser that reported
no begin, process or dynamicparam block reported the end block's first statement and the param
block's last line, so it read the file. The `grep` of the help block for a `-Repos` line found the
`revise-phase -Needs <ids|none>` line (line 5769) in the same block. The search of the
`resolve-signal` branch for a GitHub call is a reading of a one-statement `else`; the same arm's
`if ($CloseIssue)` branch holds the `Invoke-Native` calls, so the reading would have found one. The
`grep -n -iE "inconcl|failure\(s\)"` over `check-suite-docs.ps1` that found no `inconcl` printed the
`failure(s)` lines of five suites in the same run.

## Questions resolved without asking (logged with `open-question`)

1. Refuse on `PSEdition -ne 'Desktop'` rather than `-eq 'Core'`: see `plan.md`.
2. The `pwsh` calls' own module analysis cache path: section 5.
3. A missing `pwsh` counts as inconclusive in the summary: see `plan.md`.
