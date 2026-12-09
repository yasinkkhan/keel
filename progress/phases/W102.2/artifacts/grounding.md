# Grounding - W102.2 (the state tool under PowerShell 7, the resolve line, clearing repos; the release)

Taken 2026-12-09 at `3f9f1f4` (local `main`; `git ls-remote origin refs/heads/main` printed
`3f9f1f4b0c6787c859a0d3e5ae10ba53cc38f7de`, the same commit). `git pull --ff-only`: `Already up to
date.`

Measured:

- `keel-state.ps1 status`: next `W102.2`, brief `plan/prompts/W102.2-prompt.md`; W102.2 planned,
  owner p-3f0f; W102.1, W102.3, W102.4 delivered. No escalation, no version warning. Stage set to
  `grounding` by this session.
- The wrapper is unchanged since `2cb800d`: `git diff 2cb800d HEAD --stat -- <wrapper>` printed
  nothing (rc 0). So the spec's anchors hold, re-found by text: `grep -n 'still OPEN on GitHub'`
  printed one line in the `resolve-signal` arm (`Say "  Issue #$issueNum is still OPEN on GitHub.
  Re-run with -CloseIssue to close it, or close it by hand."`); `grep -n -E 'revise-phase .*-Repos'`
  printed one line, the implement gate's refusal (`Assert-ActLog ... revise-phase -Repos ...`);
  the `revise-phase` arm holds `Assert-ReposDeclared -Proj $proj -RepoNames $revNames` inside `if
  ($Repos) { ... }`, with no branch for `none`.
- `scripts/` and `plugins/` unchanged since W102.4's commit: `git diff 27a085a HEAD --stat --
  scripts plugins` printed nothing (rc 0).
- The wrapper's header: lines "Windows PowerShell 5.1 compatible ... not the 7.x on pwsh"; the exit
  table's 90 line reads `90  bad argument, invalid id, or an attempt to change something immutable`.
  The `param(` block closes at line 149; the next statement is `$ErrorActionPreference = 'Stop'`
  (read with `sed`, and with the parser in `investigation.md`).
- Hosts on this machine: `pwsh` prints `7.6.11` and `Core`; `powershell.exe` prints
  `5.1.26100.10248` and `Desktop`.
- Versions: `.claude-plugin/marketplace.json` marketplace `0.99.0`, `keel-workflow` `0.91.0`;
  `plugins/keel-workflow/.claude-plugin/plugin.json` `0.91.0`; `CHANGELOG.md` opens `## marketplace
  0.99.0 - 2026-12-06`.
- W102.4's delivery record (`progress/phases/W102.4/artifacts/delivery-record.md`): GitHub run
  48359107599 for `27a085a` on `main`, `success`, 72 minutes. `gh run list --workflow suites.yml
  --limit 3` re-read it as `completed success ... main push 48359107599 1h12m6s`.
- The W99.4 measurement C1 cites is in `progress/phases/W99.4/artifacts/verify-report.md` ("Under
  PowerShell 7 (`pwsh` 7.6.10), a stamp already stored in a committed progress file is rewritten into
  UTC ... `created` after `2026-03-04T10:06:07Z`").
- **Case counts at grounding** (the three suites run at `3f9f1f4` by this session, one after another,
  output in `~/.keel/projects/keel/phases/W102.2/scratch/baseline/`): `test-shared-progress: 244
  case(s), 0 failure(s), 0 inconclusive` (exit 0); `test-ordered-plan: 145 case(s), 0 failure(s)`
  (exit 0); `test-signal-judgement: 361 case(s), 0 failure(s).` (exit 0). `grep -c '^FAIL'` over each
  output: 0, 0, 0. The same three counts W102.4 recorded.

Not read:

- Whether GitHub's `windows-latest` runner has `pwsh`: C9 reads it after the push; nothing here can.
- The plugins other than `keel-workflow`, the skills' prose and `DESIGN-CHARTER.md` beyond the read
  the plugins gate needs: D10 keeps every other file under `plugins/` unchanged.
- The eight other suites: C8 bounds the phase to three; `check-suite-docs.ps1 -CommitGate` runs at
  commit and the full `-Strict` run on GitHub at C9.
- `scripts/keel-release.ps1` beyond its version check: its preview runs only after the push (C9).
