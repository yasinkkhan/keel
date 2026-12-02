# W96.1 grounding

Taken 2026-12-01, at adefa1e, from the repo root.

Measured: `keel-state.ps1 status` exit 0, `next: W96.1`, brief `plan/prompts/W96.1-prompt.md`, W96.0
delivered, 5 commits on `main` not on the remote (`a6c8589..HEAD`: 55649ec, 4f4cecf, fce8d25,
59413e7, adefa1e, listed by `git log --oneline a6c8589..HEAD`). `.githooks/pre-push` read in full (10
lines): runs `check-suite-docs.ps1 -Strict`, comment "the full validator, including the slow
checks". `git config core.hooksPath` printed `.githooks`. `.gitattributes` read in full: pins
`.githooks/*`, `*.ps1` (crlf), `*.md`, `*.json`, `*.html`, `*.txt` (lf), `*.patch -text`; no YAML.
`grep -n 'if ($Strict)' scripts/check-suite-docs.ps1` printed 13 lines (1129 = 7a; 1319, 1390, 1703,
1780, 1849, 1914, 1975, 2038, 2097, 2156, 2216, 2274 = sections 9, 11, 14, 15, 17, 19, 20, 21, 22,
23, 24, 26, read by the section headings beside each). Sections 9 to 26 read by eye at 1304-1371 and
2263-2319: each suite section is `if ($Strict) { ... & powershell.exe ... test-*.ps1 }` and prints
`... case(s), ... failure(s)` as a ran line. The comment at 1310-1311 says "-Strict ONLY, so the
commit gate stays fast ... That is a per-push cost, not a per-commit one"; 1102 says "7a keeps its
-Strict guard". `param(` at line 22: CommitGate, Strict, PrivateNamesOnly, HistoryOnly, UserPathsOnly;
the three *Only modes exit through `Write-Verdict` at lines 860-873, before section 1.
`$script:RecordsFiles = @('keel.json', 'CHARTER.md')` and `$script:RecordsFolders = @('plan',
'record', 'reference', 'progress')` at lines 216-217; `$script:RecordsDocs` set by
`Initialize-RecordsPaths` from the index's `keel.json`; this `keel.json` (read in full) has no `docs`
key. Every suite that runs a copy of the checker passes an *Only switch (`grep -n check-suite-docs
scripts/test-*.ps1`, then the invocation lines: test-history-ids.ps1:126 `-HistoryOnly`,
test-private-names.ps1:128 `$PnOnly`, test-signal-judgement.ps1 `-PrivateNamesOnly`), so a section
placed after line 873 never runs inside a suite. `scripts/keel-release.ps1` read in full (209 lines):
header `#>` at 36; `grep -n check-suite-docs` printed 23, 156, 158, 162; refusal order 9, 2, 3, 4, 5,
7, 6; `Invoke-Git` sets `Continue` and reads `$LASTEXITCODE`. `CONTRIBUTING.md` read in full (244
lines); flattened with `tr '\n' ' '`, `grep -o -E` counted 1 each for `the pre-push runs +every
+suite`, ``runs +`-Strict` +again +on +that +push`` and `pre-push runs +it +strict`. `git ls-remote
origin refs/heads/main 'refs/tags/v0.97*'`: main a6c8589, tag v0.97.0 12504ad; marketplace version
0.97.0. `gh run list` printed nothing, exit 0; `gh api repos/yasinkkhan/keel/actions/workflows --jq
.total_count` printed 0; `ls .github` exit 2 (no such file). `git check-attr eol --
.github/workflows/suites.yml` printed `eol: unspecified`. Python `yaml` 6.0.3; `gh` 2.98.0.

Not read: the push-scope timing (18 s at planning) was not re-taken here; the implement step runs
`-PushGate` and times it, which is C1. `gh auth status` scopes were not re-read: the push and the
first `gh run list` answer them. Sections 13, 16, 18 and 25 were not read line by line: the change
does not alter their guards, which test `-CommitGate` only, so they run at `-PushGate` as they did at
`-Strict`. Whether the twelve suites pass on GitHub's runner is not measurable before a push (W96.2).
