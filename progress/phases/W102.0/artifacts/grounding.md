# W102.0 - grounding

Planning W102, "Six open defects fixed in the repo scripts and the state tool". No phase prompt: the
brief is the handoff `plan/handoffs/p-3f0f-run-w102-0-plan-w102-the-six-open-defects-in-the.md` and
the triage `record/W101/W101.1-triage.md`, sections "Verdict table" and "Work to register". Paths
under the user folder are written from `~`. "Wrapper" is
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`.

Measured: 2026-12-08, at keel commit `2cb800d` (`main`, equal to `origin/main` by `git ls-remote`).

- `keel-state.ps1 status` (exit 0): next `W102.0 [plan]`, no brief line; the handoff above is named
  and not stale; "14 open signal(s) filed from this project and not yet triaged in keel; all pushed
  as GitHub issues"; `W95 waits on W94`.
- `keel-state.ps1 order` (exit 0): #1 W102, #2 W103 (E4), #3 W94 (E3), #4 W95 (E3, waits on W94),
  #5 W100. `tree`: W102 at the root claiming G2 and G3, holding only W102.0, owner Yasin Khan
  (p-3f0f); every open phase in the project has that one owner. Open workstreams claiming G2 or G3
  besides W102: W100 only (`goal-coverage`: G2 "CLAIMED by 4: W96, W98, W100, W102", G3 "CLAIMED by
  7: W93, W97, W98, W99, W100, W101, W102").
- The six records, a Python read of `~/.keel/signals/<id>.json` (fields kind, issue, state, title,
  detail, evidence): S0205 gap #44 OPEN; S0206 refusal #45 OPEN; S0208 gap #47 OPEN; S0211 wrong-doc
  #41 OPEN; S0212 gap #42 OPEN; S0213 gap #43 OPEN. The last three are adopted records whose detail is
  the issue title and whose evidence is the issue link; their filed text was read with `gh issue view
  <n> -R yasinkkhan/keel --json body,title,state` (each OPEN).
- **S0205** (plugins gate write scan). `~/.keel/projects/keel/phases/W102.0/scratch/gate-probe.ps1`
  (copied from W101.1's scratch) sends six PreToolUse Bash payloads to `scripts/keel-plugins-gate.ps1`
  under a fresh session id, so no charter read is on record: `sed -ibak 's/a/b/' plugins/a`, `sed -Ei
  's/a/b/' plugins/a`, `sed --in-place 's/a/b/' plugins/a`, `sudo patch plugins/a`, `git -C .
  checkout plugins/a` each printed `exit 0`; the control `sed -i 's/a/b/' plugins/a` printed `exit
  2`. Unchanged from the filed text and from W101.1.
- **S0206** (section 6 param scan). `scripts/check-suite-docs.ps1` line 1279 reads `if ($joined
  -notmatch '(?ms)^param\((.*?)^\)') { continue }`. `param-probe.ps1` (same scratch) applies that
  pattern: a one-line `param([string]$Repos)` followed by `$a = 1` and a column-0 `)` closing an
  array printed `one-line: matched=True names=Repos,a,list`; the multi-line control printed
  `multi-line: matched=True names=Repos`. As filed.
- **S0208** (pwsh stamps). Wrapper line 915 `function ConvertTo-SpStamp`; its first line sends every
  `[datetime]` to `ConvertTo-UtcStamp`. `grep -n -i DateKind` over the wrapper: exit 1;
  `grep -n -iE 'PSEdition|PSVersionTable|#requires'`: exit 1 (control: the first grep matched line 915
  in the same file). `stamp-probe.ps1` (same scratch) parses `{"a":"2026-03-04T05:06:07-05:00",
  "b":"2026-03-04T05:06:07"}` and printed, under `pwsh` 7.6.10, `a is DateTime, b is DateTime;
  DateKind parameter present: True`, and under `powershell.exe` 5.1.26100.10068, `a is String, b is
  String; DateKind parameter present: False`. The end-to-end rewrite (a write under pwsh changing a
  committed stamp) was not re-run here; it is the W99.4 verify report's measurement, cited by the
  signal. The wrapper's header (lines 4 and 5) says it is Windows PowerShell 5.1 compatible and runs
  through `powershell.exe -NoProfile`. `grep -n ConvertFrom-Json` over the wrapper lists 12 lines; two
  are the shared readers, `Read-Json` (line 428, state files) and `Read-SpFile` (line 1065, progress
  files); line 4507 opens a comment recording the same host split for `Format-StateStamp`.
- **S0211** (resolve-signal message). `grep -n 'still OPEN on GitHub'` over the wrapper: line 10323,
  `Say "  Issue #$issueNum is still OPEN on GitHub. Re-run with -CloseIssue to close it, or close it
  by hand."`. Same line W101.1 measured at `016ae64`.
- **S0212** (suites' analysis cache). `git grep -l PSModuleAnalysisCachePath -- plugins scripts`:
  exit 1, nothing printed; control `git grep -l 'function Split-Csv' -- plugins scripts` printed the
  wrapper alone, exit 0. `git grep -l -E '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1'` printed ten
  paths: test-commit-gate, test-concurrent-writes, test-dispatch-check, test-items, test-ordered-plan,
  test-private-names, test-quarantine, test-rule-hooks, test-shared-progress, test-signal-judgement
  (issue 42 filed nine; the tenth, test-commit-gate, came with W98.3).
- **S0213** (revise-phase -Repos). Wrapper lines 7890 to 7894: `if ($Repos) { $revNames = @(Split-Csv
  $Repos); Assert-ReposDeclared -Proj $proj -RepoNames $revNames; Set-Prop $p 'repos' $revNames }`,
  no branch for `none`. Help line 5769 offers `revise-phase -Needs <ids|none>`; `grep -n -E
  "revise-phase .*-Repos"` over the wrapper printed one line, 2348, a refusal message, and no help
  line with `-Repos none`.
- **Suites already touching these areas.** `ls scripts/` lists 13 `test-*.ps1` suites, among them
  `test-plugins-gate.ps1` and `test-commit-gate.ps1`. `grep -n -i -E 'section 6|Section6|param
  shadow' scripts/test-commit-gate.ps1`: nothing, so no row there exercises section 6 by those names.
  `grep -n -i revise-phase scripts/test-*.ps1 | grep -i repos`: two rows set repos
  (`test-concurrent-writes.ps1` line 227, `test-shared-progress.ps1` line 1247); none clears them.
- **Releases.** `.claude-plugin/marketplace.json` version 0.99.0, `keel-workflow` 0.91.0 in both
  manifests; `CHANGELOG.md` newest heading `## marketplace 0.99.0 - 2026-12-06`. `CONTRIBUTING.md`
  "Versioning": patch for "a fix with no contract change", minor for "a new verb, a new skill, a
  widened contract", major for "a tightened contract". W98's spec (D8) recorded that a phase changing
  nothing under `plugins/` ships no release, version bump or CHANGELOG entry; W99's D9 cut one release
  at its last phase.

Not read:

- The plugins gate's code and its ~fifty control rows in `scripts/test-plugins-gate.ps1`, and the
  bodies of the ten suites that move the user folder: the implementing phases' subject; this phase
  needs only that the defects stand and where they live.
- Whether `PSModuleAnalysisCachePath` is honoured when set inside a suite's child process: issue 42's
  suggested direction, unmeasured here; the phase that adds it measures it.
- `ConvertFrom-Json -DateKind` behaviour on pwsh releases older than 7.6.10: only one pwsh is on
  this machine. Investigation weighs what that leaves unknown.
- The other ten `ConvertFrom-Json` sites in the wrapper beyond the two shared readers: they read
  `gh` output, `keel.json` and machine-local files; the phase that fixes S0208 enumerates them.
