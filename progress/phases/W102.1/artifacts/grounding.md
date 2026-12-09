# W102.1 grounding - the plugins gate, section 6 and the suites' cache

Taken 2026-12-08 at HEAD `8d3ea67` (W102.0 delivered). `git diff 2cb800d HEAD --stat -- scripts/`
printed nothing (exit 0), so every script this phase changes is byte-identical to the planning
snapshot at `2cb800d`. `DESIGN-CHARTER.md` read in full with the Read tool this session (714 lines).

Measured:

- **The gate.** `scripts/keel-plugins-gate.ps1`, `$WriteIntoPlugins` at lines 152 to 159, six
  patterns: redirect; `'\bsed\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]'`;
  `'\bperl\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]'`; the cp/mv/rm family; the PowerShell cmdlets; and
  the git-or-patch limb whose git half is `\b(?:git\s+apply|git\s+checkout|git\s+restore)\b`.
  Matched with `$commandText -match $pattern` (line 264), which is **case-insensitive**, so `-i\b`
  also matches `-I`. The known-gaps comment (lines 101 to 106) lists `sed -ibak`, `sed -Ei`,
  `sed --in-place` and `git -C <dir> checkout` as gaps; the comment beginning "The three git
  alternatives are two-token forms" (line 132) describes the git half as it stands.
- **The gate suite.** `scripts/test-plugins-gate.ps1 -Quiet` printed
  `test-plugins-gate: 168 case(s), working tree 0 failure(s).`, exit 0, 72 s. This is the count
  W102.1-C2 compares against. Rows live in `New-CaseSet`, groups 1 to 9; Group 6 holds
  `patch-noun-same-line` (line 546), `patch-noun-later-line` (547) and, under the comment headed
  "THIS ROW PINS A SHAPE THE NOUN RULE DELIBERATELY RELEASES", `CONTROL-patch-wordprefix-flagless`
  (573), all in `$patchAllowed` at exit 0. `-AgainstGate <p>` runs the same cases against a named
  gate in a mirrored sandbox (lines 969 to 976).
- **Section 6.** `scripts/check-suite-docs.ps1` lines 1259 to 1298: walks every `.ps1` under the
  repo with `Get-ChildItem -Recurse` (1275), sets aside records paths (1276), finds the block with
  `'(?ms)^param\((.*?)^\)'` (1279), refuses a line matching `'^\s*\$(\w+)\s*=[^=]'` whose name is a
  parameter (1290), and prints `param shadowing: {0} .ps1 file(s) with a param() block scanned, {1}
  records path(s) left alone` (1298). The validator's `param(` (lines 30 and 31) has
  `-VersionBumpOnly` and `-LineEndingsOnly`, each a function defined ahead of section 1 and run
  alone at lines 1107 to 1116, then `Write-Verdict`. The comment beginning "The array's closing
  parenthesis stays off column 0" is at lines 1436 to 1439. Git paths are read through
  `Invoke-GitText` (176).
- **Section 6 today.** `check-suite-docs.ps1 -PushGate`, exit 0, printed
  `ran   param shadowing: 15 .ps1 file(s) with a param() block scanned, 2 records path(s) left alone`
  and `clean` (lines read through `Select-String` on the captured output; the run's exit code is the
  verdict).
- **Readers of that line.** `git grep -n -i 'param shadowing'` (exit 0): only records files
  (plan, prompt, W102.0 and W98.3 artifacts, W96.0 grounding) and line 1298 itself. Nothing parses
  it, so adding a count to it breaks no reader. The two section-alone switches are named outside the
  validator only in `scripts/test-commit-gate.ps1` (header lines 60 and 61, locals 233 and 235).
- **The commit-gate suite.** `scripts/test-commit-gate.ps1` printed
  `test-commit-gate: 26 case(s), 0 failure(s).`, exit 0, 22 s. It copies the validator into an
  untracked `<scratch>\repo\scripts\check-suite-docs.ps1`, so section 6 run there walks that copy
  as an untracked file; rows are added through `Add-Result`, `Measure-CgRow` matches whole printed
  lines.
- **The ten suites.** `git grep -n -E '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1'` (exit 0)
  printed 21 lines in the ten files the prompt names. The moves into a scratch home, as opposed to
  restores: test-commit-gate 486 (main), test-concurrent-writes 564 (main), test-dispatch-check 108
  (`Invoke-DcK`), test-items 100 (`Invoke-ItK`) and 316 (inside a here-string a writer child runs),
  test-ordered-plan 178 (`Invoke-K`) and 1506 (`Invoke-Hook`), test-private-names 122
  (`Invoke-PnCheck`), test-quarantine 91 (`Invoke-Wrapper`, conditional on a home), test-rule-hooks
  266 (main), test-shared-progress 407 (`Invoke-K`) and 791 (main, the probe home, which runs
  before any `Invoke-K`), test-signal-judgement 1839. Each suite holds a script-scope scratch root:
  `$script:CgRootFull`, `$scratchFull`, `$DcRoot`, `$ItRoot`, `$scratch` (ordered-plan),
  `$PnTempRootFull`, `$TqTempRoot`, `$Scratch` (rule-hooks), `$scratch` (shared-progress),
  `$SjTempRoot`. `git grep -l PSModuleAnalysisCachePath -- 'scripts/test-*.ps1'` exit 1, nothing
  printed.
- **Issue 42's body** (`gh issue view 42 -R yasinkkhan/keel`): the stray folder is
  `Microsoft\Windows\PowerShell\ModuleAnalysisCache` in the working folder, conditional; its
  suggested direction is to set the variable "into each suite's scratch root once, beside its first
  USERPROFILE move".
- Line endings: `.gitattributes` pins `*.ps1 text eol=crlf` and `*.md text eol=lf`.

Not read:

- The bodies of the ten suites beyond the move sites and their scratch-root definitions: the change
  is one line beside each move, and each suite's own run is the check.
- Whether PowerShell creates the cache file's parent folder or reads the variable at start or at
  write time: unmeasured; the variable is set before any child starts, which covers either reading.
  Whether the stray folder stops appearing is out of scope (spec section 2).
- The W102.0 scratch probes were not re-run here; the rows this phase adds re-take each shape
  against the shipped gate and against the gate at `2cb800d` (W102.1-C1, C2).
- The other 24 validator sections: section 6 is moved into a function and nothing else is touched;
  the full validator run at the commit is the check (C4, C7).
