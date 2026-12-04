# W98.3 - grounding

Re-measured 2026-12-04 at `2062f13` (HEAD; the working tree clean apart from this phase's
`progress/phases/W98.3/run.json`, written by `set-stage`).

Measured:

- `git log --oneline -1`: `2062f13 W98.2 delivered: absence rows controlled, W98.3 prompt written`.
  The prompt's "re-measured at `ca7601d`" still holds for the product: `2062f13` holds records only
  (the W98.2 delivery commit), as the line numbers below agree.
- `grep -n -E '^# --- [0-9]+' scripts/check-suite-docs.ps1`: section 7's staged limb at 1059, the
  second section 7 (changelog) at 1082, section 8 at 1188, section 9 at 1340, section 13 at 1616,
  section 26 at 2301, section 27 at 2366, section 25's call at 2474; the file is 2481 lines (`wc -l`).
  Every number the prompt gives for this file holds.
- `grep -n -E '^function '`: `Get-StagedFiles` 67, `Get-EolPinSet` 106, `Get-IgnoredPathSet` 130,
  `Invoke-GitText` 162, `Invoke-HistoryIdCheck` 573, `Write-Verdict` 848. `grep -n -i quotepath`:
  153 (a comment) and 171 (inside `Invoke-GitText`) only.
- Read in full: lines 1-290 (header, helpers, records paths), 495-667 (section 18 and its function,
  the model for a section run alone), 840-1190 (verdict, the three `-...Only` exits at 862-875,
  sections 1-7), 1340-1410 (section 9, the model for a suite section), 1616-1722 (section 13),
  2230-2481 (sections 24, 26, the `-PushGate` skip line, section 27, the end). Section 7's staged
  limb (1059-1080): staged list from `Get-StagedFiles`; `-like 'plugins/*'`; problem texts at 1066
  (CHANGELOG), 1073 (`... is not staged. Every plugin change carries a version bump.`) and 1076
  (marketplace). Section 13's tracked list at 1662: `& git -C $RepoRoot ls-files`, no quotePath.
- `git grep -n -i -w twelve -- . ':!CHANGELOG.md' ':!progress' ':!plan' ':!record' ':!reference'`:
  21 lines, the prompt's set exactly: 16 counting the suites (`.githooks/pre-push` 2,
  `.github/workflows/suites.yml` 1, `CONTRIBUTING.md` 33, 101, 102, 109, `scripts/check-suite-docs.ps1`
  13, 14, 2359, 2363, 2368, 2393, 2456, 2459, `scripts/keel-release.ps1` 21, 154) and five not
  (`CHARTER.md` 82, `keel-orchestrator/SKILL.md` 304, `keel-plan-epic/SKILL.md` 27,
  `scripts/test-rule-hooks.ps1` 3, `scripts/test-shared-progress.ps1` 1785). The same command with
  `-E 'thirteen|13 suites|twelve'` printed the same 21 lines, so no line holds `thirteen` today.
- `grep -n "checkout@" .github/workflows/suites.yml`: line 35, `- uses: actions/checkout@v4`;
  `fetch-depth: 0` at line 37 (read in full).
- `git describe --tags --abbrev=0 --match 'v*' HEAD`: `v0.98.0`, exit 0; `git tag --list 'v*' | wc -l`:
  21; marketplace version `0.98.0` (line 4). Each plugin's version at HEAD equals its version at
  `v0.98.0` (`git show <ref>:plugins/<n>/.claude-plugin/plugin.json`): keel-project 0.4.9, keel-surfaces
  0.4.0, keel-workflow 0.90.0. So in this repo today the new rule would not differ from the old one.
- `ls scripts/test-*.ps1 | wc -l`: 12, named: concurrent-writes, dispatch-check, history-ids, items,
  ordered-plan, outward-guard, plugins-gate, private-names, quarantine, rule-hooks, shared-progress,
  signal-judgement.
- `CONTRIBUTING.md` read in full: "The change process" lines 22-41 (line 33 counts the suites, lines
  38-39 "Read the last committed version ... the working tree is exactly one increment above it");
  "Versioning" 43-56 (line 56 "Fold, don't stack. Compute the bump against the last committed
  version"); "Writing a suite" 136-252, whose rules the new suite follows.
- `scripts/test-history-ids.ps1` read in full (736 lines): the model for driving a validator copy
  in a scratch repo under a section-only switch. It does not point `HOME`, `GIT_CONFIG_GLOBAL` or
  `GIT_CONFIG_NOSYSTEM` away and does not override `USERPROFILE`; the new suite must (W98.3-C3).
- Generated inventories: `grep -c "test-" README.md ARCHITECTURE.html` prints 0 and 0, so no
  inventory lists the suites and adding one needs no `gen-suite-docs.ps1 -Write` beyond the usual
  check.
- Section 18 (history ids) reads every staged product path, so the new suite and every changed
  comment must hold no record id: no workstream id of 10 or more, no signal id, no issue number.

Not read:

- Sections 8, 10, 11, 12, 14-17, 19-23 of `check-suite-docs.ps1` beyond their headers: this phase
  changes none of them, and the new suite section copies section 26's shape, read in full.
- `scripts/test-private-names.ps1`: `test-history-ids.ps1` is the same pattern and was read whole.
- Whether `actions/checkout@v7` changes a default the suites rely on: GitHub's run answers it
  (W98.3-C8).
- The café quoting behaviour was not re-taken here: the spec's section 1 measured it at W98.0, and the
  new suite's rows and the verifier's broken-case run are the measurement.
