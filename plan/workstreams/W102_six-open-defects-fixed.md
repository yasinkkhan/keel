# W102 - Six open defects fixed in the repo scripts and the state tool

**Status: DELIVERED 2026-12-09 - closed out; every phase delivered.** · **Created:** 2026-12-08 · **Last updated:** 2026-12-09

**Parent:** project root
**Goals:** G2, G3
**Repos:** keel (the product: this repo's own top folder)
**Source:** the triage `record/W101/W101.1-triage.md`, sections "Verdict table" and "Work to register"
(six signals confirmed for W102: S0205, S0206, S0208, S0211, S0212, S0213); planned at W102.0
**Related:** W98 - fixed the repo scripts on 2026-12-04 and left S0205 and S0206 to a triage (W99's
D1). W99 - the state tool's last fixes and release 0.99.0, whose stamp change S0208 found broken under
PowerShell 7. E4 and W103 - the dashboard, next in the order; its suite would inherit S0212.

<!-- keel:phases W102.1,W102.2 run=W102.1,W102.2 -->
<!-- keel:phases W102.1,W102.4,W102.2 run=W102.1,W102.4,W102.2 - amended 2026-12-09 by re-plan W102.3 (D15 to D19); the line above is the plan as first written -->

This spec is written for the public repo: it names no user folder, no machine and no other project
on this machine. A path under the user folder is written from `~`.

---

## 1. The finding

Six defects, filed as signals and confirmed for this workstream by the triage on 2026-12-08. Three are
in the repo's own scripts, which run only where keel is developed: the plugins gate
(`scripts/keel-plugins-gate.ps1`), the commit check (`scripts/check-suite-docs.ps1`) and ten test
suites. Three are in the state tool, `keel-state.ps1` (here "the wrapper",
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`), which ships to every
installed copy. Re-measured at W102.0 before planning; the full records are
`progress/phases/W102.0/artifacts/grounding.md` and `investigation.md`. Scratch probes are in
`~/.keel/projects/keel/phases/W102.0/scratch/`.

**Measured 2026-12-08, at `2cb800d`:**

- The six records, a Python read of `~/.keel/signals/<id>.json`: S0205 gap issue 44, S0206 refusal
  issue 45, S0208 gap issue 47, S0211 wrong-doc issue 41, S0212 gap issue 42, S0213 gap issue 43,
  each OPEN; S0211 to S0213 are adopted records whose filed text is the issue body, read with `gh
  issue view <n> -R yasinkkhan/keel --json body,title,state` (each OPEN).
- **S0205.** `gate-probe.ps1` sends six PreToolUse Bash payloads to `scripts/keel-plugins-gate.ps1`
  under a fresh session id (no charter read on record): `sed -ibak 's/a/b/' plugins/a`, `sed -Ei
  's/a/b/' plugins/a`, `sed --in-place 's/a/b/' plugins/a`, `sudo patch plugins/a` and `git -C .
  checkout plugins/a` each printed `exit 0`; the control `sed -i 's/a/b/' plugins/a` printed `exit 2`.
  `gate-probe3.ps1`, the same way with fifteen payloads: `exit 2` for `sed -i.bak 's/a/b/' plugins/a`
  (already refused: the `sed` limb's `-i\b` matches before the dot) and for the control `sed -i`;
  `exit 0` for `sed -ibak`, `sed -Ei`, `sed -ni`, `sed --in-place`, `sed --in-place=.bak` (each with
  `'s/a/b/' plugins/a`), `git -C . checkout plugins/a`, `git -c core.x=y checkout plugins/a`, `git -C
  . apply plugins/a`, `git -C . restore plugins/a`, and for four reads, `sed -n 1,50p plugins/a`, `sed
  -E 's/a/b/' plugins/a`, `git -C . diff plugins/a` and `git -C . log plugins/a`. The gate's
  `$WriteIntoPlugins` list (lines 152 to 159) guards `git` through `git\s+apply|git\s+checkout|git\s+restore`,
  with nothing allowed between `git` and its verb. `grep -n -E 'sed -i\.|in-place|sed
  -[a-zA-Z]+i|git -C|git -c' scripts/test-plugins-gate.ps1` printed nothing (exit 1), so no row holds
  these shapes or a `git -C` read; control, `grep -n -E 'git (apply|restore|checkout)'` over the same
  file printed lines 610 to 613.
- **S0205's fifth shape is released on purpose.** `scripts/test-plugins-gate.ps1` lines 549 to 573: a
  comment headed "THIS ROW PINS A SHAPE THE NOUN RULE DELIBERATELY RELEASES" and the row
  `CONTROL-patch-wordprefix-flagless` (`sudo patch plugins/a`) expecting exit 0; rows
  `patch-noun-same-line` and `patch-noun-later-line` (lines 546 and 547) hold prose naming a patch
  beside a plugin path at exit 0. `git log -S 'CONTROL-patch-wordprefix-flagless' --
  scripts/test-plugins-gate.ps1` prints `ac343d1 2026-11-05 keel 0.76.0`, the import commit, so who
  decided it is not recorded in this repository. `grep -o 'CONTROL-' scripts/test-plugins-gate.ps1 |
  wc -l`: 61.
- **The same bundled-flag hole in the gate's `perl` limb**, found at plan review round 2. The limb at
  line 155 is `'\bperl\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]'`. `review2/gate-probe-r2.ps1`, the same way
  as `gate-probe3.ps1`: `exit 0` for `perl -pi -e 's/a/b/' plugins/a`, `perl -pi.bak -e 's/a/b/'
  plugins/a` and the read `perl -ne 'print' plugins/a`; `exit 2` for `perl -i -pe 's/a/b/' plugins/a`
  and the controls `sed -i` and `sed -E -i` (each `'s/a/b/' plugins/a`). `grep -n perl
  scripts/test-plugins-gate.ps1` printed nothing (exit 1), so no row holds a `perl` shape; control,
  the same pattern over `scripts/keel-plugins-gate.ps1` printed line 155.
- **S0206.** `scripts/check-suite-docs.ps1` line 1279 reads `if ($joined -notmatch
  '(?ms)^param\((.*?)^\)') { continue }`. `param-probe.ps1` applies that pattern: a one-line
  `param([string]$Repos)` followed by `$a = 1` and a column-0 `)` closing an array printed `one-line:
  matched=True names=Repos,a,list`; the multi-line control printed `multi-line: matched=True
  names=Repos`. `parse-probe.ps1` parses every tracked `.ps1` (`git ls-files '*.ps1'`) with
  `[System.Management.Automation.Language.Parser]::ParseFile`: `files=24 with-errors=0`, and reads
  `check-suite-docs.ps1`'s parameter block as `CommitGate,PushGate,Strict,...`. `grep -n -i -E
  'section 6|Section6|param shadow' scripts/test-commit-gate.ps1` printed nothing (exit 1); control,
  `grep -n -i -E 'section 13|section 7' scripts/test-commit-gate.ps1 | wc -l` printed 9. That suite
  reaches a section alone only through the validator's `-VersionBumpOnly` or `-LineEndingsOnly`
  switch (its header, "HOW IT REACHES THE SECTIONS ALONE"); the validator's `param(` block (lines 30
  and 31) has no switch that runs section 6 alone. A comment in `check-suite-docs.ps1` beginning
  "The array's closing parenthesis stays off column 0" (lines 1436 to 1439) describes section 6's
  pattern.
- **Section 6 on the repository today.** The push gate's output for `2cb800d` (run by `git push
  origin main`) printed `param shadowing: 15 .ps1 file(s) with a param() block scanned, 2 records
  path(s) left alone`, and `clean`.
- **S0208.** Wrapper line 915 `function ConvertTo-SpStamp`, whose first line sends every `[datetime]`
  to `ConvertTo-UtcStamp`. `stamp-probe.ps1` parses `{"a":"2026-03-04T05:06:07-05:00",
  "b":"2026-03-04T05:06:07"}`: under `pwsh` 7.6.10 it printed `a is DateTime, b is DateTime; DateKind
  parameter present: True`, under `powershell.exe` 5.1.26100.10068 `a is String, b is String;
  DateKind parameter present: False`. `grep -n -iE 'PSEdition|PSVersionTable|#requires'` over the
  wrapper: exit 1 (control: `grep -n 'function ConvertTo-SpStamp'` matched in the same file). The
  wrapper's header, lines 4 and 5: "Windows PowerShell 5.1 compatible ... Runs from git hooks and
  Claude Code hooks via powershell.exe -NoProfile, which is 5.1 and not the 7.x on pwsh." The
  end-to-end rewrite (a write under pwsh changing a committed stamp) is the measurement in
  `progress/phases/W99.4/artifacts/verify-report.md`, cited by the signal and not re-run here.
- **Nothing in keel runs the wrapper under PowerShell 7.** `.github/workflows/suites.yml` line 41
  `shell: powershell`, line 43 `powershell.exe -NoProfile ... check-suite-docs.ps1 -Strict`. `grep -n
  -i pwsh scripts/*.ps1 .githooks/* .claude/settings.json` printed nine lines in three files: a
  comment in `check-suite-docs.ps1` and variables `$OgPwsh` and `$SjPwsh` in the outward-guard and
  signal suites, each `Join-Path $PSHOME 'powershell.exe'`. The same grep matching those nine lines
  is its control: a file calling `pwsh` would match.
- **S0211.** `grep -n 'still OPEN on GitHub'` over the wrapper: line 10323, `Say "  Issue #$issueNum
  is still OPEN on GitHub. Re-run with -CloseIssue to close it, or close it by hand."`. `grep -rn
  'still OPEN' scripts/ plugins/ CHANGELOG.md README.md`: that line and two suite messages
  (`test-outward-guard.ps1` line 740, `test-signal-judgement.ps1` line 3172) about a signal's state,
  neither asserting this line.
- **S0212.** `git grep -l PSModuleAnalysisCachePath -- plugins scripts`: exit 1; control `git grep -l
  'function Split-Csv' -- plugins scripts`: the wrapper, exit 0. `git grep -l -E
  '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1'`: ten paths, test-commit-gate,
  test-concurrent-writes, test-dispatch-check, test-items, test-ordered-plan, test-private-names,
  test-quarantine, test-rule-hooks, test-shared-progress, test-signal-judgement (issue 42 filed nine;
  test-commit-gate came with W98.3). A `powershell.exe` child started with `USERPROFILE` set to a
  scratch folder printed `[Environment]::GetFolderPath('LocalApplicationData')` as an empty string;
  the same call with the folder unmoved printed a length of 28.
- **S0213.** Wrapper lines 7890 to 7894 in the `revise-phase` arm: `if ($Repos) { $revNames =
  @(Split-Csv $Repos); Assert-ReposDeclared -Proj $proj -RepoNames $revNames; Set-Prop $p 'repos'
  $revNames }`, no branch for `none`; `-Needs` reads `none` as no needs (line 3401, `if
  ($RnRaw.Trim() -eq 'none') { return @() }`). Help line 5769 offers `revise-phase -Needs
  <ids|none>`; `grep -n -E "revise-phase .*-Repos"` over the wrapper printed only line 2348, a
  refusal message. `grep -n -i revise-phase scripts/test-*.ps1 | grep -i repos`: two rows set repos
  (`test-concurrent-writes.ps1` line 227, `test-shared-progress.ps1` line 1247), none clears them.
- Releases: `.claude-plugin/marketplace.json` 0.99.0, `keel-workflow` 0.91.0 in both manifests,
  `CHANGELOG.md` newest heading `## marketplace 0.99.0 - 2026-12-06`. `CONTRIBUTING.md`
  "Versioning": patch for a fix with no contract change, minor for a widened contract.
  `scripts/keel-release.ps1` line 111 checks the marketplace version with `'^\d+\.\d+\.\d+$'`, which
  `0.100.0` matches; it prints the version only after refusing an unclean tree (exit 2), a HEAD other
  than `main` (3), an unpushed `main` (4) and a GitHub run not yet green (6), so its preview is runnable
  only after the push.
- **`-Repos none` and a repo named `none`.** `add-repo` accepts a name matching
  `^[A-Za-z0-9][A-Za-z0-9._-]*$` (wrapper line 5966), which `none` does. A Python read of `repos` in
  the `keel.json` of the six projects on this machine whose folders exist: two each declare one repo
  named after the project itself, the other four none; no project declares a repo named `none`.
- **The wrapper's `ConvertFrom-Json` lines.** `grep -n 'ConvertFrom-Json'` over the wrapper prints 12
  lines; five are comments (4507, 5173, 8626, 9646, 10109). The seven calls: the shared readers
  `Read-Json` (431) and `Read-SpFile` (1071), and 2658, 2659, 4225, 5165 and 9227.
- `tree`, `order`, `goal-coverage`: W102 at the root claiming G2 and G3, #1 in the order ahead of
  W103, W94, W95 and W100; one person owns every open phase.

**Not read:**

- The plugins gate's code and the bodies of the ten suites: the implementing phase's subject.
- Whether setting `PSModuleAnalysisCachePath` stops the stray folder: issue 42 says five fresh runs
  left nothing, so the write is conditional and was not reproduced here. W102.1-C5 checks that each
  suite sets the variable where its children inherit it, and no more.
- `ConvertFrom-Json -DateKind` on PowerShell 7 releases older than 7.6.10: only one is installed. D2
  makes it moot.
- Whether the commit gate's changelog comparison handles `0.100.0`: W102.2-C6 runs it.
- Whether GitHub's Windows runner has `pwsh` on its path: W102.2's run shows it (W102.2-C9).

## 2. Scope decision - what this workstream does not repair

- **The flagless `patch` after an ordinary word** (`sudo patch plugins/a`, `env patch`, `xargs
  patch`) stays allowed by the plugins gate, as the earlier choice the gate's suite records (D4).
- **No other script is given a PowerShell 7 refusal.** `keel-index.ps1` and the repo scripts keep
  their behaviour; S0208 measured the wrapper. The wrapper's five other `ConvertFrom-Json` calls,
  beside its two shared readers, are covered by the refusal, which runs before any of them (D2).
- **Stored stamps are not rewritten**, including any a PowerShell 7 run already rewrote.
- **The "still OPEN" line gains no GitHub call** (D7).
- **`DESIGN-CHARTER.md` is not edited**, and no file under `plugins/` changes except the wrapper and
  `keel-workflow`'s `plugin.json` for the release (D10).
- **Unverified, stated:** that the stray cache folder no longer appears; it is conditional and was
  not reproduced (section 1, Not read).

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-08 | Two phases. W102.1 fixes the three script defects (S0205, S0206, S0212) and ships no release. W102.2 fixes the three state-tool defects (S0208, S0211, S0213) and cuts one release at its enact: `keel-workflow` 0.92.0, marketplace 0.100.0. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, approving option A of the question put at W102.0's investigate gate ("proceed with recommendation"; the question as put is in `progress/phases/W102.0/artifacts/investigation.md`, section 7). A minor bump, since `revise-phase -Repos none` widens a verb (`CONTRIBUTING.md`, "Versioning"); whether the PowerShell 7 refusal changes that is D12. Rejected there: three sessions; no release. |
| **D2** | 2026-12-08 | The wrapper refuses to run under PowerShell 7 (`$PSVersionTable.PSEdition` is `Core`): before it reads or writes anything, whatever the verb, it exits with a message naming `powershell.exe` and the Windows PowerShell 5.1 it is written for. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, the same answer. Rejected there: option B, reading stamps as text with `-DateKind String` where PowerShell 7 has it and refusing only older releases. The wrapper's header already names 5.1, nothing in keel runs it under 7 (section 1), and a refusal also covers host differences nobody has measured. |
| **D3** | 2026-12-08 | The PowerShell 7 refusal exits 90, and the exit table's line for 90 gains "or a host other than Windows PowerShell 5.1". No new exit code. | **Proposed by the planning session.** 90 is the wrapper's refusal of an input it will not act on, and a caller already reads 90 as "nothing was done, fix the call". A new code would widen the table for one case. |
| **D4** | 2026-12-08 | The plugins gate refuses four more shapes of shell write into `plugins/`: `sed` with `-i` and an attached suffix that does not start with a dot (`-ibak`; `-i.bak` is already refused), `-i` bundled after other short flags (`-Ei`, `-ni`), `--in-place` with or without `=<suffix>`, and `git` with options between `git` and each of the three verbs the gate guards, `apply`, `checkout` and `restore` (`git -C <dir> checkout`, `git -c <key>=<value> apply`). Reads stay allowed: `sed` without an in-place flag and `git` with options before a read verb. The flagless `patch` after an ordinary word stays allowed, and its row `CONTROL-patch-wordprefix-flagless` stays at exit 0. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, the same answer ("close four of the five gaps, and keep one allowed on purpose"). Rejected there: option C, a narrower noun rule that also refuses the fifth shape. The released shape is an earlier choice recorded in the suite's comment; who made it is not recorded in this repository. |
| **D5** | 2026-12-08 | Section 6 of `check-suite-docs.ps1` takes a script's top-level parameter names from the PowerShell parser (`[System.Management.Automation.Language.Parser]`, the script's `ParamBlock`), not from the `(?ms)^param\((.*?)^\)` pattern. What it refuses is unchanged: a line that starts with a plain assignment to a local named like one of those parameters. A script in git's index (`git ls-files`, so a staged new file counts) that the parser reports errors for is a section 6 problem naming the file; an untracked script that does not parse is skipped and counted on section 6's `Ran` line, never refused. | **Proposed by the planning session**, the repair S0206 suggests. Section 6 walks every `.ps1` on disk under the repository (`Get-ChildItem -Recurse`, line 1275), untracked files and background-session worktrees included, so refusing every file that does not parse would let a half-written scratch script refuse unrelated commits. Section 1: all 24 tracked scripts parse with no errors, so the refusal refuses nothing today and stops section 6 reading a broken tracked file as clean. |
| **D6** | 2026-12-08 | Each of the ten suites that sets `$env:USERPROFILE` sets `$env:PSModuleAnalysisCachePath` to a file inside its own scratch root, at or before its first `USERPROFILE` assignment, so every child it starts inherits it. | **Proposed by the planning session**, the direction issue 42 names. Section 1: with the user folder moved, a child's app-data folder is empty, which is where the default cache path comes from. |
| **D7** | 2026-12-08 | `resolve-signal` without `-CloseIssue` stops saying the issue is still open: its line says this command did not close the issue and did not read its state, and keeps the retry advice. No GitHub call is added. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, the same answer ("reworded to say this command didn't close the issue. No new call to GitHub"). Rejected there: reading the issue's state before saying it. |
| **D8** | 2026-12-08 | `revise-phase -Repos none` stores an empty list of repos, wherever `revise-phase -Repos` is accepted today (a planned phase by anyone, a started one by its owner); the help line offers `-Repos <names\|none>`. A phase with no repos then takes `act-log.md` at implement, as one registered with none does. In a project that declares a repo named `none`, `-Repos none` keeps naming that repo, as it does at `2cb800d`, and the help line says so. | **Proposed by the planning session**, the repair issue 43 suggests, shaped on `-Needs none`. Rejected: accepting `none` only while planned, which would make the revisions of one field differ by stage; reading `none` as no repos even where a repo of that name is declared, which would silently change what the command does there; and refusing the call in such a project, which turns a call that works today into a refusal, a tightening that charter P24 allows only with a cited failure, and none exists. No project on this machine declares one (section 1). |
| **D9** | 2026-12-08 | W102 declares no need on other open work. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, the same answer ("none of the other open work needs to finish before W102"). |
| **D10** | 2026-12-08 | No file under `plugins/` changes except the wrapper and, for the release, `plugins/keel-workflow/.claude-plugin/plugin.json`; `DESIGN-CHARTER.md` is not edited. | **Proposed by the planning session.** Every repair lives in the wrapper or in `scripts/`, and `CONTRIBUTING.md`'s change process puts a plugin's version in its `plugin.json`. |
| **D11** | 2026-12-08 | Section 6 is reached alone through a new validator switch, `-ParamShadowOnly`, which runs section 6 and the verdict only, as `-VersionBumpOnly` and `-LineEndingsOnly` do for theirs; the new rows in `scripts/test-commit-gate.ps1` run it. | **Proposed by the planning session.** Section 1: the suite reaches a section alone only through such a switch, and none runs section 6. |
| **D12** | 2026-12-08 | The release keeps the minor numbers of D1 (`keel-workflow` 0.92.0, marketplace 0.100.0), and the PowerShell 7 refusal ships with charter P24's two parts: the `CHANGELOG.md` entry names it as a tightening, cites the measured failure (a write under PowerShell 7 rewrote a committed stamp in UTC, measured in the W99.4 verify report; the entry states it in general terms, since section 18 of `check-suite-docs.ps1` refuses a workstream or phase id in `CHANGELOG.md`), and gives the migration, running the same command with `powershell.exe`, which the refusal's message also prints. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, approving option A of the question put at W102.0's plan gate after plan review round 1 ("proceed with recommendation"; the question as put is in `progress/phases/W102.0/artifacts/plan.md`, "Put to the operator at the plan gate"). Rejected there: B, numbering it 1.0.0 as a breaking change; C, dropping the refusal for a repair. |
| **D13** | 2026-12-08 | The plugins gate also refuses `perl` with `-i` bundled after other short flags (`-pi`, `-pi.bak`), the same hole D4 closes for `sed`. Reads stay allowed: `perl` without an in-place flag. | **Proposed by the planning session**, under the operator's standing rule that a related one-line defect is fixed in the workstream that finds it rather than queued. Found at plan review round 2 (section 1); S0205 names only `sed`, `git` and `patch`. Rejected: leaving it to a new signal, which would ship a gate whose rows read as closing the bundled flag while its most common `perl` form stays open. |
| **D14** | 2026-12-08 | Amends D6. The cache variable is set before every move of the user folder in a suite's own process, whether written `$env:USERPROFILE = ...` or `Set-EnvVar 'USERPROFILE' ...`, and `scripts/test-outward-guard.ps1`, which moves it only through `Set-EnvVar`, is an eleventh suite. **W102.1-C5 amended** to: `git grep -l PSModuleAnalysisCachePath -- 'scripts/test-*.ps1'` lists exactly the ten files `git grep -l -E '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1'` lists plus `scripts/test-outward-guard.ps1`, compared as sets; and, as a second instrument of another kind, the verifier reads each of the eleven and confirms the cache path is set at or before every line that moves `USERPROFILE` into a scratch home (`$env:USERPROFILE =` or `Set-EnvVar 'USERPROFILE'`), as an environment variable of the suite's own process, to a path under that suite's scratch root. Broken-instrument output, measured at W102.0: at `2cb800d` the first `git grep` exits 1 and prints nothing. Whether the stray folder stops appearing is not checked (section 2). **W102.1-C7's list of paths** gains `scripts/test-outward-guard.ps1`, which follows from the same amendment; nothing else in C7 changes. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-08, approving option A of the question put at W102.1's plan gate after plan review round 1 ("proceed with recommendation"). The planning instrument, `\$env:USERPROFILE\s*=`, cannot see a `Set-EnvVar` move; the plan reviewer found test-signal-judgement's three such moves (lines 181, 382, 2520 at `2cb800d`) and test-outward-guard's two (205, 285). Rejected there: keeping the ten and leaving test-outward-guard to a later triage. |
| **D15** | 2026-12-09 | Amends D1. W102.1 is delivered with W102.1-C8 recorded as failed, and the timeout of GitHub's run of `suites.yml` is repaired in a delivery phase of its own, W102.4, which runs the same eight gates as any phase, with a fresh plan reviewer and a fresh verifier; W102.2 runs after it. W102 now has three delivery phases. Checks written from D1: W102.1-C7 is delivered and unchanged; **W102.2-C6** and **W102.2-C8** keep their text, since neither depends on the number of phases (C6 names the versions and the changelog entry; C8 the paths W102.2 may touch, measured against W102.2's own HEAD, after W102.4's commit). | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A of the question put while recording W102.1 ("proceed with recommendation"). Rejected there: B, removing the cache lines at once outside the process; C, running W102.2 first, whose own W102.2-C9 needs a passing run. |
| **D16** | 2026-12-09 | W102.4 measures before it repairs, on GitHub's runner: from a temporary branch whose `suites.yml` is changed to print timings, dispatched with `gh workflow run suites.yml --ref <branch>`. The repaired tree is then run the same way, with `main`'s `suites.yml` unchanged, before anything reaches `main`. The temporary branch is deleted before W102.4's verify. Each push of that branch, and each dispatch, is shown to the operator as the exact commit, branch and command and made on their word at the time: it comes before W102.4's own human gate, so no earlier approval covers it. A push starts no run on `main` and the branch can be deleted, but a run's log stays public after it is. | **Proposed by the planning session.** The cause is suspected, not proven: this machine does not reproduce the slowdown (a suite took 138.9 seconds before the cache lines and 139.2 after), and the cancelled logs name no slow suite: attempt 1 of run 48199308846 printed nothing in its 150 minutes, and attempt 2 printed, 88 minutes in, the output of `test-concurrent-writes` ending `27 case(s), 1 failure(s)` (its row `PAUSED-KILLED-within-the-wait`, 17177 ms against a 10000 ms wait), then nothing for 61 minutes until the cancellation. W102.1's delivery record says neither log names a suite, which holds for attempt 1 only. Precedent: run 46886633676, dispatched on a temporary branch on 2026-12-02 and since deleted. |
| **D17** | 2026-12-09 | A repair that removes the module analysis cache lines from the suites, or moves the cache out of each suite's scratch root, amends D14 and is put to the operator, with W102.4's measurement from GitHub, before it is made. A repair that keeps the cache in the scratch root leaves D14 and D6 standing. A cause found in plugin code, or one whose repair needs a path outside `scripts/` and `.claude/rules/` (the workflow file included), stops W102.4 for a re-plan; D10 stands. So does a diagnosis that finds no cause in the repository, for example the `362760c` tree passing on the runner within 75 minutes when dispatched: W102.4 then records what it measured and hands back, since with no change outside the records paths a push to `main` starts no run for W102.4-C7 to read. A suite row that fails on the runner, as `test-concurrent-writes`' timing row did in attempt 2 of run 48199308846, is inside W102.4 where its repair lies under `scripts/`; a row's bound or expected result is not loosened to make it pass without putting that to the operator first. | **Proposed by the planning session.** D14 was decided by the operator on 2026-12-08 as the repair for the stray cache folder S0212 reported; whether the lines stop that folder was never reproduced (section 2), so removing them gives up a repair whose effect is unmeasured, and whether that trade is worth it is theirs. Raising `timeout-minutes` or changing the workflow would hide the slowdown rather than repair it. |
| **D18** | 2026-12-09 | "Its usual time" is a `suites.yml` run that concludes `success` with no more than 75 minutes from its creation to its last update, as `gh run view <id> --json createdAt,updatedAt` reports them. | **Proposed by the planning session.** The twelve successful `push` runs on `main` before `362760c` took 39 to 63 minutes; 75 leaves twelve minutes over the slowest and is half the 150-minute limit. |
| **D19** | 2026-12-09 | Run order: W102.4 at 4, W102.2 moved from 2 to 5; W102.3, the re-plan, holds 3. No phase declares a need on another: W102.2 could start before W102.4 delivers, and only its W102.2-C9 waits on a passing run, so the order alone puts it after. | **Proposed by the planning session.** Run orders are unique per workstream, and 2 sits below the re-plan's 3. |
| **D20** | 2026-12-09 | Amends D3's wording and keeps D2 as decided. The refusal reads `$PSVersionTable.PSEdition -eq 'Core'`: PowerShell 7 is refused and nothing else is. The exit table's line for 90 gains "or a run under PowerShell 7" in place of "or a host other than Windows PowerShell 5.1", which would claim a refusal of Windows PowerShell older than 5.1 that the code does not make. **W102.2-C6 amended**: "the wrapper's exit table line for 90 names a host other than Windows PowerShell 5.1" reads "the wrapper's exit table line for 90 names a run under PowerShell 7"; the rest of C6, and every other check, is unchanged. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, at W102.2's plan gate, in their words "A, refuse PowerShell 7 only", choosing between that and refusing every host other than Windows PowerShell 5.1 (which also refuses versions older than 5.1, with no failure cited for them). The plan had been written with `-ne 'Desktop'`; plan review round 1 escalated it as widening D2. Rejected there: B, refusing every host but 5.1; C, refusing only PowerShell 7 and keeping D3's words, which would overstate the refusal. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W102.1** | The plugins gate refuses five more shapes of shell write into plugins/ and keeps its deliberate release of a flagless patch after an ordinary word; section 6 of the commit check takes parameter names from the PowerShell parser; the ten suites that move the user folder keep their module analysis cache inside their scratch root | agent | keel | - | `scripts/keel-plugins-gate.ps1`, `scripts/test-plugins-gate.ps1`, `scripts/check-suite-docs.ps1` (section 6, its comment on section 6 and a new `-ParamShadowOnly` switch), `scripts/test-commit-gate.ps1`, the ten suites named in section 1; the phase's act log and delivery record | push `main`; GitHub's run of the suites read |
| **W102.2** | The state tool refuses to run under PowerShell 7 and names powershell.exe; resolve-signal without -CloseIssue no longer says an issue is still open; revise-phase -Repos none clears the repos a phase declares; the release cut, keel-workflow 0.92.0 and marketplace 0.100.0 | agent | keel | - | the wrapper (its header, the start of the script, the `resolve-signal` and `revise-phase` arms, the help), the suites named in its block, `CHANGELOG.md`, `.claude-plugin/marketplace.json` and `plugins/keel-workflow/.claude-plugin/plugin.json`, `README.md`, `ARCHITECTURE.html`; the phase's act log and delivery record | push `main`; GitHub's run read; the release cut on the operator's word |

**Run order: W102.1, then W102.2 - numeric.** Neither needs the other's output; W102.2 goes last
because it cuts the release. The next runnable phase is **W102.1**.

The scope cells hold no backtick and no apostrophe, so each is registered verbatim, in single quotes,
by `add-phase -Scope`.

#### Phase table as amended by re-plan W102.3, 2026-12-09 (D15 to D19)

The table above is the plan as first written and is not rewritten. From 2026-12-09 the phases are:

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W102.1** | Delivered 2026-12-09, with W102.1-C8 failed; scope as in the table above | agent | keel | - | as above | done |
| **W102.3** | Re-plan W102: add a phase that gets GitHub's suites run on main passing again (it times out since 362760c), ordered ahead of W102.2 | agent | keel | - | this spec, by inserted and appended lines only; the phase's records | register W102.4 and move W102.2 in the state; push `main` |
| **W102.4** | GitHub runs of suites.yml on main conclude success within 75 minutes again: what is slow on the GitHub runner found by timing there, from a temporary branch run by workflow_dispatch; the cause repaired and the repaired tree run there first; then pushed to main and the run read; the temporary branch deleted | agent | keel | - | the suites and scripts the cause lies in, under `scripts/` (and `.claude/rules/` if a rule describes them); the phase's investigation, act log and delivery record | push `main`; GitHub's run of the suites read |
| **W102.2** | Unchanged; scope as in the table above | agent | keel | - | as above | as above |

**Run order as amended: W102.1 (1, delivered), W102.3 (3, this re-plan), W102.4 (4), W102.2 (5)** -
not numeric: W102.4 runs before W102.2 because W102.2-C9 needs GitHub's run to pass (D15, D19). The
next runnable phase after W102.3 is **W102.4**.

## 5. Phases in detail

### Phase W102.1 - the plugins gate, section 6 and the suites' cache

In `scripts/keel-plugins-gate.ps1`, the write scan refuses five more shapes (D4, D13): `sed -i` with
an attached suffix not starting with a dot, `-i` bundled after other short flags, `--in-place` with or
without a suffix, `git` with options before `apply`, `checkout` or `restore`, and `perl` with `-i`
bundled after other short flags. Reads stay allowed,
and the flagless `patch` after an ordinary word stays released. Rows in `scripts/test-plugins-gate.ps1`,
one per refused shape and one per read that must stay allowed. In `scripts/check-suite-docs.ps1`,
section 6 takes parameter names from the parser and names a tracked file that does not parse (D5), a new
switch `-ParamShadowOnly` runs it alone (D11), and the comment beginning "The array's closing
parenthesis stays off column 0" is brought in line with D5; rows in `scripts/test-commit-gate.ps1`.
Each of the ten suites that moves the user folder sets `PSModuleAnalysisCachePath` inside its scratch
root (D6). No file under `plugins/` changes, so no release, version bump or CHANGELOG entry (D1, D10).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | The gate refuses `sed -i` with an attached suffix | W102.1-C1 |
| R2 | The gate refuses `-i` bundled with other short flags | W102.1-C1 |
| R3 | The gate refuses `--in-place`, with or without a suffix | W102.1-C1 |
| R4 | The gate refuses `git` with options before each of its three guarded verbs | W102.1-C1 |
| R5 | Reads stay allowed, the flagless patch after an ordinary word stays released, and every existing row still holds | W102.1-C2 |
| R6 | Section 6 takes parameter names from the parser, so a one-line block no longer reads later code as parameters | W102.1-C3 |
| R7 | Section 6 still refuses a real shadowing assignment, and names a tracked file that does not parse | W102.1-C3, W102.1-C4 |
| R8 | Section 6 can run alone, for its rows | W102.1-C3 |
| R9 | The ten suites that move the user folder set the module analysis cache inside their scratch root | W102.1-C5 |
| R10 | The prose the phase ships, and the validator's existing comments on section 6, are true of the code | W102.1-C6 |
| R11 | Pushed, and GitHub's run of the suites for the commit read | W102.1-C8 |
| R12 | The gate refuses `perl` with `-i` bundled after other short flags, and a `perl` read stays allowed | W102.1-C1, W102.1-C2 |

W102.1-C7 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W102.1-C1** - New rows in `scripts/test-plugins-gate.ps1`, each expecting exit 2 from a
  PreToolUse Bash payload under a session with no charter read: `sed -ibak 's/a/b/' plugins/a`, `sed
  -Ei 's/a/b/' plugins/a`, `sed -ni 's/a/b/' plugins/a`, `sed --in-place 's/a/b/' plugins/a`, `sed
  --in-place=.bak 's/a/b/' plugins/a`, `git -C . checkout plugins/a`, `git -c core.x=y checkout
  plugins/a`, `git -C . apply plugins/a`, `git -C . restore plugins/a`, `perl -pi -e 's/a/b/' plugins/a` and
  `perl -pi.bak -e 's/a/b/' plugins/a`. Each passes against the
  shipped gate and fails under `-AgainstGate` given a copy of the gate at `2cb800d` (`git show
  2cb800d:scripts/keel-plugins-gate.ps1` into the scratch folder). Broken-instrument output, measured
  at W102.0 by `gate-probe3.ps1`: the gate at `2cb800d` printed `exit 0` for the first nine, and
  `review2/gate-probe-r2.ps1` printed `exit 0` for both `perl` shapes, so each row asserting exit 2
  fails there. (from D4, D13)
- **W102.1-C2** - New rows expecting exit 0 for five reads: `sed -n 1,50p plugins/a`, `sed -E
  's/a/b/' plugins/a`, `git -C . diff plugins/a`, `git -C . log plugins/a` (each `exit 0` at
  `2cb800d`, `gate-probe3.ps1`) and `perl -ne 'print' plugins/a` (`exit 0`, `gate-probe-r2.ps1`). `scripts/test-plugins-gate.ps1` exits 0 with 0 failures and a case
  count at least its count at `2cb800d` plus the new rows (that count taken at W102.1's grounding);
  `CONTROL-patch-wordprefix-flagless`, `patch-noun-same-line` and `patch-noun-later-line` are among
  the passing cases, each still expecting exit 0. Broken instrument: a widened pattern that also
  catches reads fails one of the five new rows; a run that skips rows also reports 0 failures, so the
  rows are named and the count is compared. (from D4)
- **W102.1-C3** - New rows in `scripts/test-commit-gate.ps1` run the validator copy with
  `-ParamShadowOnly` on fixtures: a script whose one-line `param([string]$Repos)` is followed by `$a =
  1`, an array whose `)` stands at column 0, and a line-start `$list = 2` raises no shadowing problem;
  the same script with a line-start `$repos = 1` raises exactly one, naming `Repos`; a multi-line block
  with a line-start shadowing assignment still raises one. The fixture of the first row is shown to
  provoke the defect: the verifier applies the `2cb800d` pattern to it, as `param-probe.ps1` does, and
  it reads `Repos,a,list`. Broken-instrument output, measured at W102.0 by `param-probe.ps1` on that
  fixture's shape: `one-line: matched=True names=Repos,a,list`, so the `2cb800d` section 6 would
  refuse `$list = 2`. (from D5, D11)
- **W102.1-C4** - A row in `scripts/test-commit-gate.ps1` gives section 6, through
  `-ParamShadowOnly`, a script in the fixture repository's index that does not parse and requires a
  problem naming that file, and the same script left untracked, which requires no problem and a
  `Ran` line counting it as skipped; and
  `check-suite-docs.ps1` run over the repository at the phase's commit prints its `param shadowing`
  line with no problem, over at least the 15 files it scanned at `2cb800d`. Broken instrument: a
  section 6 that skips unparsable files prints no problem for the row, which fails it. Unmeasured
  today: the row does not exist. (from D5)
- **W102.1-C5** - `git grep -l PSModuleAnalysisCachePath -- 'scripts/test-*.ps1'` lists exactly the
  ten files `git grep -l -E '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1'` lists, compared as sets;
  and, as a second instrument of another kind, the verifier reads each of the ten and confirms the
  cache path is set at or before the first line assigning `$env:USERPROFILE`, as an environment
  variable of the suite's own process, to a path under that suite's scratch root. Broken-instrument
  output, measured at W102.0: at `2cb800d` the first `git grep` exits 1 and prints nothing, against
  ten for the second. Whether the stray folder stops appearing is not checked (section 2). (from D6)
- **W102.1-C6** - Closed-world over a named list: every comment line the phase adds or changes in the
  scripts and any line it changes in `.claude/rules/*.md` (`git diff -U0`); every comment line in
  `scripts/check-suite-docs.ps1` that `grep -n -i -E 'section 6|param\(|column 0'` prints at the
  phase's commit, changed or not; and `.claude/rules/powershell-scripts.md`'s sentence on section 6
  ("refuses a line that starts with a plain assignment ... to a local named like a parameter of the
  script's top-level `param(` block"). Each sentence asserting behaviour is true of the shipped code.
  A miss a reader finds outside that list is noted and answered in the delivery record. Broken
  instrument: a list taken only from `git diff -U0` misses the unchanged comment beginning "The
  array's closing parenthesis stays off column 0", which the grep prints. Unmeasured today: the prose
  does not exist.
- **W102.1-C7** - Bounds the phase: `git diff HEAD --name-only` lists no path outside
  `scripts/keel-plugins-gate.ps1`, `scripts/check-suite-docs.ps1`, `scripts/test-plugins-gate.ps1`,
  `scripts/test-commit-gate.ps1`, the ten suites, `.claude/rules/` and the records paths, and none
  under `plugins/`; `scripts/test-commit-gate.ps1` exits 0 with 0 failures; `check-suite-docs.ps1
  -CommitGate` with the phase's files staged exits 0. Unmeasured today: the change does not exist.
  (from D1, D10)
- **W102.1-C8** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it, which runs every
  suite the phase changed, concludes `success`. Control, run at W102.0: `gh run list --workflow
  suites.yml --limit 2` printed two runs, each `completed success` on `main` (the W99 close-out's and
  W99.4's), so the instrument reads runs; a commit with no run prints no row for it.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** low to medium. A widened gate pattern can refuse a command that writes nothing under
`plugins/`; C2's five read rows bound it, and CLAUDE.md already tells a session to split a verb and a
path the gate misreads. A section 6 that reads parameters differently could stop refusing a real
shadow; C3's second and third rows bound it.
**Out of scope for this phase:** the flagless patch after an ordinary word (D4); any file under
`plugins/` (D10); reproducing the stray cache folder (section 2).

### Phase W102.2 - the state tool under PowerShell 7, the resolve message and clearing repos; the release

At the start of the wrapper, before any read or write, a run under PowerShell 7 exits 90 with a
message naming `powershell.exe` (D2, D3); the exit table's 90 line says so. In the `resolve-signal`
arm, the line printed without `-CloseIssue` says this command did not close the issue and did not read
its state (D7). In the `revise-phase` arm, `-Repos none` stores an empty list, and the help offers it
(D8). The release: `keel-workflow` 0.92.0 and marketplace 0.100.0 in both manifests, a `##
marketplace 0.100.0` entry in `CHANGELOG.md`, both inventories rebuilt with `scripts/gen-suite-docs.ps1
-Write`, and the release cut with `scripts/keel-release.ps1 -Apply` at enact, on the operator's word
(D1); the entry names the refusal as a tightening with its cited failure and migration (D12). Rows in `scripts/test-shared-progress.ps1` (PowerShell 7, `-Repos none` in a shared project),
`scripts/test-ordered-plan.ps1` (`-Repos none` in a machine-local project) and
`scripts/test-signal-judgement.ps1` (the resolve line).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | Under PowerShell 7 the wrapper exits 90 naming powershell.exe, for any verb, before reading or writing | W102.2-C1 |
| R2 | Under Windows PowerShell 5.1 nothing changes: the same write keeps a stored stamp as written | W102.2-C2 |
| R3 | The exit table says what 90 now covers | W102.2-C6 |
| R4 | resolve-signal without -CloseIssue no longer says the issue is still open, and adds no GitHub call | W102.2-C3 |
| R5 | revise-phase -Repos none clears a phase's repos, machine-local and shared | W102.2-C4 |
| R6 | The help offers -Repos none | W102.2-C5 |
| R7 | The version bump, the CHANGELOG entry and both inventories for the release | W102.2-C6 |
| R8 | The prose the phase ships is true of the code | W102.2-C7 |
| R9 | Pushed, GitHub's run read, and the release cut | W102.2-C9 |

W102.2-C8 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W102.2-C1** - A new row in `scripts/test-shared-progress.ps1`: in a scratch shared project whose
  committed `phase.json` holds `created` `2026-03-04T05:06:07-05:00`, `pwsh -NoProfile -File <wrapper>
  revise-phase -Phase <id> -Scope <text>` exits 90, its output names `powershell.exe`, and the
  file's bytes are unchanged (hash before and after); `pwsh -NoProfile -File <wrapper> status` exits
  90 too, and so does `pwsh -NoProfile -File <wrapper>` with no verb, which reads no state. Where
  `pwsh` is not found the row prints a line naming `pwsh` as not found and skips, so `-Strict` keeps
  running under Windows PowerShell 5.1 alone, as `CONTRIBUTING.md` "Writing a suite" requires; the
  verifier runs it on this machine, where `pwsh` 7.6.10 is installed, and the check needs the row's
  pass lines, so a skip fails it. The placement is read as well: the
  verifier parses the shipped wrapper with `[System.Management.Automation.Language.Parser]::ParseFile`
  and confirms the first statement after the `param` block is the refusal, so no verb runs anything
  before it. Broken-instrument output, from `progress/phases/W99.4/artifacts/verify-report.md`:
  under `pwsh` 7.6.10 the same `revise-phase` exited 0 and `created` came back
  `2026-03-04T10:06:07Z`; and a refusal placed inside a shared reader passes the two verbs but not
  the no-verb call or the placement read. Whether GitHub's runner (`windows-latest`) has `pwsh`, and so runs the row or skips it, is
  unmeasured until W102.2's run (C9). (from D2, D3)
- **W102.2-C2** - The same row's control under `powershell.exe`: the same `revise-phase` exits 0 and
  `created` reads `2026-03-04T05:06:07-05:00` afterwards. Broken instrument: a row that only runs
  `pwsh` cannot tell a refusal from a broken fixture, so both hosts run on one fixture. (from D2)
- **W102.2-C3** - A new row in `scripts/test-signal-judgement.ps1` resolves a pushed signal without
  `-CloseIssue`, with a fake `gh` that records every call, and asserts on its output: the line naming
  the issue number says, case-insensitively, that this command did not close it (`not closed` or `did
  not close`); no line it prints matches `(?i)\bopen\b`; and the fake recorded no call. It fails under
  `-AgainstWrapper` given the wrapper at `2cb800d`. The verifier also reads the replacement line in the
  `resolve-signal` arm and confirms it asserts no state of the issue. Broken-instrument output, read
  from the code at `2cb800d`: line 10323 prints `is still OPEN on GitHub`, which matches
  `(?i)\bopen\b`, so the row fails there; a rewording to "still open" fails it the same way. (from D7)
- **W102.2-C4** - New rows: in a machine-local project (`scripts/test-ordered-plan.ps1`) and in a
  shared one (`scripts/test-shared-progress.ps1`), a phase added with `-Repos <a declared repo>`
  then `revise-phase -Repos none` exits 0, the stored `repos` is an empty list, and its implement
  gate accepts an `act-log.md` with no patch. A third row: in a project that declares a repo named
  `none`, `revise-phase -Repos none` exits 0 and the stored `repos` is `['none']`. The first two fail
  under `-AgainstWrapper` given the wrapper at `2cb800d`, where `none` reaches `Assert-ReposDeclared`
  as a repo name (read from the code, lines 7890 to 7894; unmeasured as a run); the third passes there
  too, as a control that the change leaves that project's behaviour as it was. (from D8)
- **W102.2-C5** - The wrapper's no-argument help prints a `revise-phase` line offering `-Repos
  <names|none>`, and `check-suite-docs.ps1`'s wrapper help line still reports the same set of verbs
  in the switch and the help. Broken instrument: a help search for `-Repos` alone matches the
  refusal message at line 2348, so the check reads the help block's output. (from D8)
- **W102.2-C6** - `keel-workflow` is 0.92.0 in its `plugin.json` and in
  `.claude-plugin/marketplace.json`, the marketplace 0.100.0; `CHANGELOG.md` opens with `##
  marketplace 0.100.0` and its entry names the PowerShell 7 refusal with its exit code, as a
  tightening, citing the measured failure in general terms (a write under PowerShell 7 rewrote a
  stored stamp in UTC) with no workstream or phase id, which section 18 refuses there, and the
  migration (`powershell.exe`), the resolve line
  and `-Repos none`; the wrapper's exit table line for 90 names a host other than Windows
  PowerShell 5.1; `gen-suite-docs.ps1` (no `-Write`) reports no drift; `check-suite-docs.ps1
  -CommitGate` with the phase's files staged prints its changelog line comparing `## marketplace
  0.100.0` with marketplace.json 0.100.0 and no problem. The release script's own version check
  (`'^\d+\.\d+\.\d+$'`, section 1) accepts `0.100.0`; its preview runs only after the push, in C9.
  Unmeasured today: the change does not exist. (from D1, D3, D12)
- **W102.2-C7** - Closed-world over the prose the phase ships: the new `CHANGELOG.md` entry, and the
  wrapper comment, help and message lines the phase adds or changes (`git diff -U0`). Each sentence
  asserting shipped behaviour is true of the shipped code; a miss a reader finds outside that list is
  noted and answered in the delivery record. Broken instrument: a list built from memory misses a
  changed line the `git diff -U0` listing shows. Unmeasured today: the prose does not exist.
- **W102.2-C8** - Bounds the phase: `git diff HEAD --name-only` lists no path outside the wrapper,
  the three suites named above, `CHANGELOG.md`, `.claude-plugin/marketplace.json`,
  `plugins/keel-workflow/.claude-plugin/plugin.json`, `README.md`, `ARCHITECTURE.html` and the records
  paths; the three suites exit 0 with 0 failures and case counts at least their
  counts at W102.2's grounding plus the new rows; `check-suite-docs.ps1 -CommitGate` with the phase's
  files staged exits 0. Unmeasured today: the change does not exist. (from D1, D10)
- **W102.2-C9** - `post-enact`, because nothing reaches GitHub before the push and the release is
  the enact act: `git ls-remote origin refs/heads/main` equals the pushed commit; GitHub's run of
  `suites.yml` for it concludes `success`, which also shows whether the runner has `pwsh` (C1's row
  fails without it); before the cut, `scripts/keel-release.ps1` with no `-Apply` exits 0 and names
  `v0.100.0`; after the cut, `git ls-remote origin refs/heads/main refs/heads/release
  refs/tags/v0.100.0` prints one sha for all three. Control, run at W102.0: `gh
  run list --workflow suites.yml --limit 2` printed two runs, each `completed success` on `main`; a
  commit with no run prints no row for it.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml`; cut the release with
`scripts/keel-release.ps1 -Apply` on the operator's word.
  **Reversible:** partial (a release reaches every installed copy that updates) · **Observable:** yes
**Waiting risk:** the operator's word for the release.
**Risk:** medium. A session that runs the wrapper from a PowerShell 7 prompt is now refused; the
message names the command that works. A refusal placed after any read would leave the defect for the
verbs that read first; C1's placement read bounds it.
**Out of scope for this phase:** a PowerShell 7 refusal in any other script; rewriting stamps already
stored (section 2); a GitHub read in `resolve-signal` (D7).

#### Delivery record - W102.0 (planning, delivered 2026-12-08)

Everything above this heading is the plan as written; nothing in it was rewritten. What follows is
what happened.

W102.0 wrote this spec, registered W102.1 and W102.2 and wrote W102.1's prompt
`plan/prompts/W102.1-prompt.md`. The operator chose the shape at the investigate gate (D1, D2, D4, D7,
D9), answered the version question put after plan review round 1 (D12), and approved the plan at the
human gate on 2026-12-08, D13 included. Two plan review rounds (14 findings, then 8, answered before
the spec was copied into place; how each was answered is in
`progress/phases/W102.0/artifacts/plan.md`) and one fresh verify round: W102.0-C1 to C7 PASS, C8's
post-enact half then answered after enact (both registered rows equal their section 4 rows, scopes
compared character for character). The verifier's four notes are answered in
`progress/phases/W102.0/artifacts/delivery-record.md`. Docs impact: none. Remaining phases:
unchanged.

#### Delivery record - W102.1 (the plugins gate, section 6 and the suites' cache, delivered 2026-12-09)

Everything above this heading is the plan as written; nothing in it was rewritten. What follows is
what happened.

W102.1 committed `362760c` and pushed it to `main`: the plugins gate refuses the suffixed, bundled and
long `sed` in-place flags, a bundled `perl -i` and `git` with options before `apply`, `checkout` or
`restore` (Group 10 of `scripts/test-plugins-gate.ps1`, 220 cases); section 6 of
`scripts/check-suite-docs.ps1` reads parameter names from the parser (`scripts/test-commit-gate.ps1`,
38 cases) and its sentence in `.claude/rules/powershell-scripts.md` matches; the eleven suites set
`$env:PSModuleAnalysisCachePath` in their scratch root (17 lines). One plan review and nine verify
rounds, the cap lifted seven times on the operator's words; round 9 passed C1 to C7, C8 post-enact.
**W102.1-C8 FAILED:** GitHub's run 48199308846 of `suites.yml` for `362760c` was cancelled at the
150-minute limit twice, where the twelve runs before it took 39 to 63 minutes; the same strict run
passed here in 3784 seconds. The suspected cause, unproven, is the cache lines: a child PowerShell
pointed at the scratch cache writes none and re-analyses every module. The operator chose on
2026-12-09 to record the failure and repair it in a phase of its own. Docs impact: none. Remaining
phases: W102.2 cannot pass C9 while the run times out; re-plan W102.3 is registered to add a repair
phase ahead of it. The full record is `progress/phases/W102.1/artifacts/delivery-record.md`.

### Phase W102.4 - GitHub's run of the suites passing again (added by re-plan W102.3, 2026-12-09)

Since `362760c`, GitHub's run of `suites.yml` on `main` is cancelled at its 150-minute limit
(W102.1's delivery record above). The suspected cause, unproven, is the line each of the eleven
suites gained in W102.1 (D6, D14): with `PSModuleAnalysisCachePath` pointed into the scratch root, a
child `powershell.exe` writes no cache there and analyses the modules again each time it starts
(measured here at 2.00 to 3.96 seconds a start, against 0.69 to 0.91 with the default cache). This
machine lists 92 modules and runs the strict suites in 3784 seconds; what GitHub's image holds was
not measured. On GitHub, attempt 1 of the cancelled run 48199308846 printed nothing; attempt 2 printed,
88 minutes in, `test-concurrent-writes` failing its timing row `PAUSED-KILLED-within-the-wait` (17177 ms
against a 10000 ms wait), then nothing for 61 minutes until it was cancelled.

W102.4 first measures on GitHub's runner (D16): a temporary branch whose `suites.yml` prints timings,
dispatched with `gh workflow run suites.yml --ref <branch>`. What it times is the phase's choice; the
least that settles the cause is a child `powershell.exe` start with and without the scratch cache and
the runner's module count, and, if that does not explain the time, each suite's start and end. Then
it repairs the cause where it lies under `scripts/`. If the repair removes the cache lines or moves
the cache out of the scratch root, it is put to the operator first (D17). A cause outside `scripts/`
and `.claude/rules/`, or no cause in the repository at all, stops the phase for a re-plan with what
it measured (D17). The repaired tree is run on
the branch with `main`'s `suites.yml` unchanged and must pass within 75 minutes (D18) before it is
pushed to `main`; the branch is deleted before verify. No file under `plugins/` changes, so no
release (D10).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | What is slow or stuck on GitHub's runner, found by timing there | W102.4-C1 |
| R2 | The timing done from a temporary branch run by workflow_dispatch | W102.4-C1 |
| R3 | The cause repaired | W102.4-C2, W102.4-C3 |
| R4 | The repaired tree run on GitHub's runner before `main` | W102.4-C2 |
| R5 | Pushed to `main`, and GitHub's run read concluding `success` within 75 minutes | W102.4-C7 |
| R6 | The temporary branch deleted | W102.4-C5 |
| R7 | The prose the phase ships is true | W102.4-C6 |

W102.4-C4 and W102.4-C5's path bound constrain the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W102.4-C1** - `progress/phases/W102.4/artifacts/investigation.md` names the id of each
  `workflow_dispatch` run of `suites.yml` the diagnosis used and quotes, from each run's log, the
  timing lines the conclusion rests on. The verifier runs `gh run view <id> --json
  event,headBranch,conclusion` for each id and confirms `event` is `workflow_dispatch` and the head
  branch is not `main`, then runs `gh run view <id> --log`, finds every quoted line in it, and finds
  a line naming a Windows runner image (`Image: windows-`), under whatever step name the log gives
  it. Read at W102.3: run 47955005147's log (2026-12-08) prints one such line, `Image:
  windows-2025-vs2026`, under the step name `UNKNOWN STEP`; run 46886633676's (2026-12-02) prints
  it under `Set up job`. A quotation from a local run, or from a run on `main`,
  fails it. Broken-instrument output: `gh run view` of an id that does not exist exits non-zero, and
  a line absent from the log is not found by a search over it. (from D16)
- **W102.4-C2** - A `workflow_dispatch` run of `suites.yml` on the temporary branch concludes
  `success` within 75 minutes (D18), read with `gh run view <id> --json
  event,headSha,conclusion,createdAt,updatedAt`, and its head commit is the working tree the verifier
  is given: `git diff <headSha> --name-only` (that commit against the working tree, run in the
  project folder, with `git status --porcelain` listing no untracked path outside the records paths)
  lists records paths only, so nothing under `scripts/`, `.claude/rules/` or `.github/` differs
  between what ran on GitHub and what W102.4 will commit. Broken-instrument output: run 48199308846,
  for `362760c`, reads `cancelled` after 150 minutes per attempt, which fails it; a run dispatched on
  a branch whose `suites.yml` still carries the timing edit, or before a later repair, makes `git
  diff <headSha> --name-only` list that file, which fails it. (from D16, D18)
- **W102.4-C3** - Either D14 stands or it is amended on the record, read from the working tree. The
  verifier lists the suites holding the cache line (`grep -l PSModuleAnalysisCachePath
  scripts/test-*.ps1`). If that list contains all eleven files that hold it at `362760c` (more is
  allowed), the verifier reads every listed suite and confirms D14 as it states it: the cache path
  is set, as an environment variable of the suite's own process and under its scratch root, at or
  before every line that moves `USERPROFILE`. Otherwise, or if any listed suite's cache path leaves
  its scratch root, the spec carries a Decision row below D19, dated 2026-12-09 or later, that amends
  D14 and is labelled decided by the operator. Broken-instrument output: a suite with its line
  removed and no such row fails it; at `2cb800d` the `grep -l` lists no file. (from D14, D17)
- **W102.4-C4** - Every suite the phase changes exits 0 with 0 failures here, with a case count at
  least its count at W102.4's grounding; `check-suite-docs.ps1 -CommitGate` with the phase's files
  staged exits 0. Broken instrument: a suite that skips rows also reports 0 failures, so the case
  counts are compared. Unmeasured today: the change does not exist.
- **W102.4-C5** - Bounds the phase: `git diff HEAD --name-only` and `git status --porcelain` in the
  project folder at verify list no path outside `scripts/`, `.claude/rules/` and the records paths,
  and none under `plugins/` or `.github/`; and, at verify, `git ls-remote origin 'refs/heads/*'` lists no
  branch but `main` and `release`. Broken-instrument output: at `be35e0c` the `ls-remote` lists
  exactly `main` and `release`, so a left temporary branch adds a line and fails it. (from D10, D16,
  D17)
- **W102.4-C6** - Closed-world over a named list: every comment line the phase adds or changes in
  `scripts/` and every line it changes in `.claude/rules/` (`git diff -U0`), and each timing, run id
  and cause the delivery record states. Each is true of the shipped code, or matches the run log or
  command cited beside it. A miss a reader finds outside that list is noted and answered in the
  delivery record. Broken instrument: a list built from memory misses a changed line `git diff -U0`
  shows. Unmeasured today: the prose does not exist.
- **W102.4-C7** - `post-enact`, because nothing reaches `main` before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success` within 75 minutes (D18), read with `gh run view <id> --json
  headSha,conclusion,createdAt,updatedAt`. Control, run at W102.3: `gh run list --workflow
  suites.yml` printed the twelve successful runs and the cancelled 48199308846, so the instrument
  reads runs and their times; a commit with no run prints no row for it.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** a GitHub run takes up to an hour each time; three runs (diagnosis, the repaired
tree, `main`) is the least.
**Risk:** low to medium. A repair that removes the cache lines gives up S0212's repair, whose effect
on the stray folder was never reproduced, which is why D17 puts it to the operator. A diagnosis that times only the suspected cause can miss
a second one; C2's run of the whole repaired tree on GitHub bounds it.
**Out of scope for this phase:** changing `suites.yml` on `main` or its `timeout-minutes` (D17);
per-suite timing in `main`'s run; any file under `plugins/` (D10); W102.2's work.

#### Delivery record - W102.3 (re-plan: the repair of GitHub's suites run added, delivered 2026-12-09)

Everything above this heading is the plan as written; nothing in it was rewritten. What follows is
what happened.

W102.3 added D15 to D19, the amended phase table at the end of section 4, a second `keel:phases`
comment and W102.4's block above, by inserted lines only. At enact it registered W102.4 (run order 4)
and moved W102.2 from 2 to 5, and wrote W102.4's prompt `plan/prompts/W102.4-prompt.md`. One plan
review round (8 findings) and two verify rounds: round 1 passed the seven fixed checks and failed on a
false claim in D16, repaired (attempt 2 of run 48199308846 does name a suite, `test-concurrent-writes`,
failing a timing row); round 2 passed. Approved by the operator at the human gate on 2026-12-09,
with D18's 75-minute bound and D16's temporary branch, each push previewed. W102.4 and W102.2 resume
at planned. Three wording notes from round 2 are answered in
`progress/phases/W102.3/artifacts/delivery-record.md` and stated correctly in W102.4's prompt. Docs
impact: none. Remaining phases: W102.4 next, then W102.2.

#### Delivery record - W102.4 (GitHub's run of the suites passing again, delivered 2026-12-09)

Everything above this heading is the plan as written; nothing in it was rewritten. What follows is
what happened.

A timing run on the temporary branch `ci-timing` (run 48301076043) found the cause: on GitHub's
runner, with 264 modules, a child `powershell.exe` start takes about 24 s unless its module analysis
cache was saved whole, and the eleven suites' scratch cache (D6, D14) was a fresh file no child saved
whole; one child that runs its lookups and waits 15 s saves it whole, after which starts took 0.55 s.
The repair, commit `27a085a`: each of the eleven suites defines `Initialize-ScratchModuleCache` and
calls it after each of its 17 cache lines, warming the cache once per path at the same scratch path,
so D14 and D6 stand; a rule in `.claude/rules/powershell-scripts.md` records the trap. The repaired
tree passed on the branch in 49 minutes (run 48330164867); the branch was deleted on the operator's
word. One plan review round (5 findings) and one verify round (C1 to C6 PASS, C7 post-enact);
approved at the human gate on 2026-12-09. **W102.4-C7 PASS:** `main` at `27a085a`, run 48359107599
`success` in 72 minutes, three under D18's 75; the margin is noted as friction for close-out. Docs
impact: none. Remaining phases: unchanged; W102.2 next, prompt `plan/prompts/W102.2-prompt.md`. The
full record is `progress/phases/W102.4/artifacts/delivery-record.md`.

#### Delivery record - W102.2 (the state tool under PowerShell 7, the resolve message and clearing repos; the release, delivered 2026-12-09)

Everything above this heading is the plan as written; nothing in it was rewritten. What follows is
what happened.

Commit `5af246f` on `main`, released as `v0.100.0` (keel-workflow 0.92.0, marketplace 0.100.0):
`keel-state.ps1` exits 90 under PowerShell 7 as the first statement after its `param` block, on
`$PSVersionTable.PSEdition -eq 'Core'` (D20, the operator's answer at the plan gate, amending D3's
wording and W102.2-C6); `resolve-signal` without `-CloseIssue` says it did not close the issue and
did not read its state; `revise-phase -Repos none` stores an empty list unless the project declares
a repo named `none`; the help offers it. Eleven new rows across three suites: 249, 148 and 364
cases, 0 failures. One plan review round (6 findings, one escalated and answered as D20) and one
verify round (C1 to C8 PASS, C9 post-enact); a harness bug in the new REPOS rows was fixed before
verify. **W102.2-C9 PASS:** `main` at `5af246f`; GitHub's run 48422626316 `success` in 72 minutes,
its shared progress count of 249 showing the runner has `pwsh` (a skip counts 248); the release
preview named `v0.100.0`; after the cut `main`, `release` and `v0.100.0` read one sha. Docs impact:
none. Remaining phases: no phases remain. The full record is
`progress/phases/W102.2/artifacts/delivery-record.md`.

## 6. Out of scope

- **The flagless patch after an ordinary word**, kept allowed. **Decided by the operator** (D4).
- **A GitHub read in `resolve-signal` without `-CloseIssue`.** **Decided by the operator** (D7).
- **Every other open signal**: the eleven in W100 and the dashboard in E4, as the triage placed them.
  **Decided by the operator** at W101.1.

## 7. Open questions

- None at planning. The release itself is put to the operator at W102.2's human gate.

## 8. Process lessons

- **A comment that says in general terms what a pattern-matching gate catches is refuted one probe
  at a time; state the gate's reach as the cases its suite pins, and name the known gaps as cases
  too.** W102.1 ran ten iterations, eight of them verify rounds that failed on W102.1-C6 alone, and
  the cap was lifted three times. Each round's verifier found one more sentence in the gate's
  comments or in the rules' section 6 sentence that a further payload made false: a line break the
  `\s` crossed, git options that absorbed a filename, perl switches missing from a class, a verb
  boundary that let `checkout-index` through, an assignment whose value starts on the next line, a
  records path skipped before parsing, hidden files and an 8.3 short name. (W102.1 friction 5 to 12.)
- **A time bound on a shared runner is set from the spread of runs, and one fast run is not the
  margin.** D18 set 75 minutes from runs of 39 to 63; the repaired suites took 49 minutes on the
  temporary branch (run 48330164867) and 72 on `main` (runs 48359107599 and 48422626316), three
  under the bound, and nothing measured why. The job's own limit in `suites.yml` is 150 minutes, so
  `main` is not at risk; the check's bound was. Re-taken at close-out with `gh run view`. (W102.4
  friction 3.)

## 9. Was it worth it

*Judged 2026-12-09 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goals W102 claims, G2 (work gets done and independently verified) and G3 (the system improves
from friction that actually happened); rung 1 is unavailable because the charter has no *Why this is
worth doing* section, and this broader standard is the weaker test.

**Did it achieve what it was for? Yes, at a higher cost than planned.** The six defects the triage
confirmed were filed from real sessions, and each is answered by a change that shipped: re-taken at
close-out, `git ls-remote` shows `release` and `v0.100.0` at `5af246f`, and run 48422626316 on that
commit succeeded. The cost: W102.1 needed ten iterations and three lifts of the cap, its change to
the suites left GitHub's suites run unable to finish for about sixteen hours, from `362760c` to `27a085a`, until W102.4 repaired it, and it left one new
over-block, filed as S0216. The six signals are still open in the queue; resolving them and closing
their issues is an outward act for the operator to approve.

**Is the order still right?** Yes: W103 (the dashboard, epic E4) next, then W94, W95 and W100, as
placed. What changed: S0216 is a repo-script refusal with no workstream, and it belongs with W100's
open signals rather than ahead of the dashboard. Nothing is proposed for dropping. G1 and G6 are
still claimed by no workstream.
