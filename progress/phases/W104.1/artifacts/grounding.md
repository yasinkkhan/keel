# W104.1 grounding - the state tool reports as data

Re-measured 2026-12-10 at keel commit `49ee1c3` (the prompt's snapshot was taken at `9410ff1`).
"Wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`.

Measured:

- `git diff --stat 9410ff1 HEAD -- plugins scripts .claude-plugin` printed nothing (exit 0): the
  wrapper, the suites and the manifests are byte-for-byte what planning measured, so every line
  reference in the spec's section 1 still holds.
- `keel-state.ps1 status -Report` exit 1, printing `A parameter cannot be found that matches parameter
  name 'Report'.` (C1's broken instrument holds).
- `keel-state.ps1 list -Json` exit 0, printing the text table (first row starts with a project name
  and `9/11 phases delivered`), not JSON (C7's broken instrument holds).
- `keel-state.ps1` with no arguments, exit 0; `grep -o -i -E 'status -Json|status -Report|list
  -Json|status -Actionable' | sort | uniq -c` prints one line, `1 status -Actionable` (C8's broken
  instrument holds, with its control).
- `grep -v -E '^\s*#' <wrapper> | grep -o -E 'Say -Act(:\$[A-Za-z]+)?' | wc -l` prints 53, and the
  full `grep -n -E 'Say -Act'` listing shows 55 lines: two comments (lines 146 and 6551) and 53 calls
  on 52 lines (line 4906 holds two). The calls sit in the `status` arm (lines 6584 to 6953) and in
  eight helpers it calls: `Write-BindStatusLine` (3), `Write-DispatchStatusLines` (3),
  `Write-OrderWarnings` (2), `Write-WsNeedLines` (3), `Write-UnpushedCommitsLine` (1),
  `Write-SpRemoteLines` (5), `Write-HandoffLine` (2), `Write-SpHandoffLines` (3), `Write-ItemLines`
  (3).
- `Say` reads `param([string]$Message, [switch]$Act)` (wrapper line 310); the `status` arm starts
  at line 6517 and `if ($Json) { $state | ConvertTo-Json -Depth 14; exit 0 }` is line 6549, before
  every computed line; the early exit for a project with no phases and no order is line 6641.
- `$Actionable` is read at four sites: line 6559 (sets `$script:SayActOnly`), line 6649 (the phase
  table) and lines 6987, 7010, 7026 (blank lines before the `-Phase` ledgers).
- The only `ls-remote` call is in `Get-UnpushedReading` (line 4709), reached from `status` through
  `Write-SpRemoteLines` (top of a shared project's status) and `Write-UnpushedCommitsLine` (bottom,
  and the early exit), which reuses `$script:UpReading` when the first took it.
- `Get-StatePath` (line 788), `Get-PhaseDir` (791), `Test-SharedProgress` (890), `Get-ProgressDir`
  (891) as the spec says.
- `keel-workflow` reads 0.92.0 in `plugins/keel-workflow/.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`; the marketplace 0.100.0; newest `CHANGELOG.md` heading `##
  marketplace 0.100.0 - 2026-12-09` (line 7).
- `ls scripts/test-*.ps1 | wc -l` prints 13.
- `scripts/test-ordered-plan.ps1` (1735 lines) and `scripts/test-shared-progress.ps1` (3368 lines)
  read at their headers and helpers: fixtures are made in a scratch home by `New-Fx`, a wrapper call
  is `Invoke-X` (own `powershell.exe`, `USERPROFILE` and `COMPUTERNAME` set per call), a row is
  `Add-Case <name> <bool> <info>`, and `Complete-Phase` delivers a phase through all eight gates.

Not read:

- How long `status -Report` takes: it does not exist yet; C11 times it once built.
- Which existing row in each of the thirteen suites asserts `status` text: that is C10's own list,
  taken at the verify-preparation step from the suites themselves, not from the counts planning
  recorded.
- `scripts/test-shared-progress.ps1` beyond its header and helpers: read in full where its fixtures
  are reused, at the investigate gate.
- The other projects on this machine beyond `list`'s first rows: C11 needs only the largest
  one-person project, which `list` names by its phase count at the timing step.
