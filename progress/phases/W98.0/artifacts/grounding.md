# W98.0 - grounding

Taken 2026-12-03, from the product at `12c2368` (clean tree, `main`, equal to the remote's `main` by
`git ls-remote origin refs/heads/main`), before any change. Planning phase: the brief is the handoff
`plan/handoffs/p-3f0f-run-w98-0-plan-w98-the-repo-scripts-fixed-test-s.md` and the triage record
`record/W97/W97.1-triage.md`, section "Workstreams to register"; there is no spec yet and no prompt.

Measured:

- `keel-state.ps1 status`: exit 0, `next: W98.0 [plan]`; W99.0, W94.0, W95.0, W100.0 planned; W95
  waits on W94; 30 open signals, all pushed. `order`: #1 W98, #2 W99, #3 W94, #4 W95 (waits on W94),
  #5 W100. `tree`: W98 at the project root, claims G2 and G3, no needs; one person, `p-3f0f`, owns
  every open phase. `goal-coverage`: G2 claimed by W96, W98, W100; G3 by W93, W97, W98, W99, W100;
  G1 and G6 UNADDRESSED (declared), matching `tree`'s labels.
- The triage record's W98 bullet: "Goals: G2, G3. Signals (9): S0175, S0184, S0185, S0186, S0187,
  S0188, S0189, S0195, S0200. Place: first after W97." Each of the nine rows reads `CONFIRMED - fixed
  in W98`.
- The product is unchanged since the triage measured it: `git diff --quiet 2088336 HEAD -- plugins
  scripts .claude/settings.json CLAUDE.md DESIGN-CHARTER.md CONTRIBUTING.md CHANGELOG.md
  .gitattributes .githooks .github` exits 0. Control: the same diff over `.claude/rules plan` exits 1
  (`git diff --name-only 2088336 HEAD` outside the records folders lists only
  `.claude/rules/shell-and-measurement.md`, changed by `12c2368`).
- The nine signal records (`~/.keel/signals/S0175.json` ... `S0200.json`, read with a Python loop):
  issues 10, 19, 20, 21, 22, 23, 24, 30, 35 on `yasinkkhan/keel`; each holds one judgement, the W97.1
  CONFIRMED naming W98. Their titles and repairs are re-measured against the code below.
- **S0175** `scripts/test-plugins-gate.ps1` (926 lines), `function Write-SetComparison` (lines
  855-867): `$onlyWorking`/`$onlyOther` are the set differences; `if ($onlyWorking.Count -eq 0 -and
  $onlyOther.Count -eq 0)` prints `  Failure sets are IDENTICAL: location changed no verdict.`; no line
  of the function reads `$WorkingNames.Count` or `$OtherNames.Count`. Called at lines 918
  (`-AgainstHead`) and 922 (`-AgainstGate`). Holds.
- **S0186** the same file: `$noArmCwd` (lines 703-709) holds `@{ n = 'cwd-relative'; d = '.' }`, run
  at lines 710-713 with no `-RunFrom`; `Invoke-Case` line 183 `if ($Case.RunFrom) { Push-Location
  -LiteralPath $Case.RunFrom }`, so otherwise the gate process runs in the suite's own location;
  `cwd-drive-relative` (lines 721-722) passes `-RunFrom $RootPath` and its comment says why. Holds.
- **S0187** the same file: line 80 `$SuiteSession = 'keel-gate-suite'`, line 82 `$MarkerFile =
  Join-Path $MarkerDir "charter-$SuiteSession.marker"` under `~/.keel/markers`; `Invoke-Case` removes
  the marker at entry and exit (lines 151, 227) and asserts on its existence (line 209). Holds.
- **S0184** `scripts/keel-plugins-gate.ps1` (358 lines): `$CharterReadCommands` (lines 102-108)
  holds five exact commands; line 246 `if ($CharterReadCommands -ccontains $commandText.Trim())` arms
  where the payload's `cwd` resolves to the gate's own root. `wc -c -l DESIGN-CHARTER.md`: 713 lines,
  46947 bytes. The harness's PowerShell tool description in this session says output over 30000
  characters is truncated. Holds.
- **S0185** `.claude/settings.json` (read in full): the gate is registered under `PreToolUse` with
  matcher `Read|Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell`; the file holds no `PostToolUse`
  key. Gate lines 350-353: `if ($readsCharter) { ... Set-Content -LiteralPath $marker ... }`, in the
  PreToolUse call. `CLAUDE.md` line 24: "A Read of the charter that came back refused is not a charter
  read, though the gate counts it as one; read it again until the text arrives." Holds.
- The gate's other readers: `scripts/check-suite-docs.ps1` section 8 (from line 1188) requires a
  `PreToolUse` hook wired to `keel-plugins-gate.ps1` whose matcher names every tool the script
  handles (lines 1218-1239, 1287, 1296); section 9 (from line 1307) runs `test-plugins-gate.ps1` and
  parses `^test-plugins-gate:\s+(\d+)\s+case\(s\),\s+working tree\s+(\d+)\s+failure\(s\)` (line
  1358). `scripts/test-rule-hooks.ps1` line 70 names `keel-plugins-gate.ps1`. `DESIGN-CHARTER.md`
  line 5 and `README.md` line 200 say a repo-local `PreToolUse` gate enforces the read; `CLAUDE.md`
  lines 19-35 describe the Read route, the refused-Read limit and the five-command shell route;
  `CONTRIBUTING.md` line 24 names the `PreToolUse` gate.
- Gate suite baseline: `env -u PSModulePath powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  scripts/test-plugins-gate.ps1 -Quiet`: exit 0, `test-plugins-gate: 176 case(s), working tree 0
  failure(s).`, 1m09s.
- **S0188** `scripts/test-outward-guard.ps1` (843 lines): `grep -n UNCONTROLLED`: comments 448, 492,
  678 and rows 451 (G1), 493 (G2), 679 (G7), 748 (G9), each `...-does-NOT-claim-gh-missing-UNCONTROLLED`;
  header lines 65-72 say `ProgramFiles` set in the parent does not reach a child process, so 'GitHub
  CLI not found' "is unreachable from any child-process test"; `Invoke-Wrapper` (line 170 on) sets
  `PATH`, `ProgramFiles`, `ProgramFiles(x86)`, `LOCALAPPDATA` in the parent and runs the wrapper as a
  child (line 211). The signal's in-process probe (exit 90 and the missing-CLI line when the process
  that runs the wrapper sets those itself) was not re-run here; it is re-taken at investigate. Holds as
  read.
- **S0189** `scripts/keel-session-start.ps1` (132 lines), lines 21-28: when `git -C $RepoRoot config
  core.hooksPath` is not `.githooks`, sets it and adds `keel: re-pointed core.hooksPath at .githooks`.
  `scripts/test-signal-judgement.ps1` (3299 lines) `Invoke-Hook` (from line 305) runs that script from
  `$SjRepoRoot` and the comment above it says the hooks read is "a read while the value is
  already .githooks"; nothing in it reads the value before or writes it after. Holds.
- **S0195** `scripts/check-suite-docs.ps1` (2448 lines) section 7, staged limb (lines 1059-1080):
  with any staged `plugins/*` path, refuses unless `CHANGELOG.md`, `plugins/<name>/.claude-plugin/plugin.json`
  and `.claude-plugin/marketplace.json` are staged (lines 1066, 1073, 1076). It reads no tag.
  `CONTRIBUTING.md` lines 38-39: "the working tree is exactly one increment above it" (the last
  committed version); line 56: "Fold, don't stack. Compute the bump against the last committed
  version, never the working tree." Releases are tagged `v<version>` (line 61). Holds.
- **S0200** the same file, section 13 (lines 1583-1687): at `-CommitGate` the list is
  `Get-StagedFiles` (line 68, `git -C $RepoRoot diff --cached --name-only`), elsewhere line 1629 `git
  -C $RepoRoot ls-files`, both without `core.quotePath=false`; pins come from `Get-EolPinSet` (line
  106, `git check-attr eol -- <paths>`, also without it). `Invoke-GitText` (line 162) passes `-c
  core.quotePath=false` and sets UTF-8 output decoding; sections 16, 18 and 25 use it (lines 393,
  584, 744). `Get-StagedFiles` is also section 7's list (line 1061). Holds.
- The validator's sections and suites: 12 `scripts/test-*.ps1` files; section 16 has
  `test-private-names.ps1` and section 18 `test-history-ids.ps1`, each building a scratch repo that
  runs a copy of `check-suite-docs.ps1`; sections 7 and 13 have no suite (no `test-*.ps1` header
  names either).
- The follow-up W96's close left: W96 spec section 9, "`actions/checkout@v4` runs on a deprecated
  Node.js ... a one-line change to fold into the next phase that touches `suites.yml`".
  `.github/workflows/suites.yml` line 35 holds `- uses: actions/checkout@v4`.
- Work this could need: the open workstreams are W99 (state tool, hooks, hand-offs), W94, W95 and
  W100, all one person's. W99 carries S0178, which changes `keel-session-start.ps1`'s token filter;
  S0189's repair can live in the suite instead, so the two do not edit one file. None is a
  prerequisite of W98, which is first in the order.
- `claude --version`: `2.1.331 (Claude Code)`, on `PATH`; the means for a live hook probe at
  investigate.

Not read:

- Whether Claude Code's `PostToolUse` event fires for a Read the harness refused, and what its
  payload carries for a Read that succeeded: the repair S0185 proposes rests on both, and both are
  measured at investigate with a live probe rather than assumed.
- The full bodies of `test-outward-guard.ps1` and `test-signal-judgement.ps1` beyond the regions
  above: their fixtures are the implementing phases' subject.
- The release script beyond the tag naming in `CONTRIBUTING.md`: S0195's repair reads tags, not the
  release script.
- The other ten suites: no W98 signal names them.
