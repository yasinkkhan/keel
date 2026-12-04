# W99.1 - grounding

Taken 2026-12-04 at `74677de` (`main`), before any change. The working-tree changes are this
phase's own `progress/phases/W99.1/` files. Brief: `plan/prompts/W99.1-prompt.md`; spec
`plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md` section 5, phase W99.1.
`DESIGN-CHARTER.md` read in full this session with the Read tool.

Measured:

- `keel-state.ps1 status`: exit 0, `next: W99.1` with `brief: plan/prompts/W99.1-prompt.md`; no
  unpushed or behind warning; the W99.0 handoff marked STALE (a brief exists, so none is owed).
- **The product is what planning measured.** `git diff --quiet b59fc7a HEAD -- plugins scripts
  CHANGELOG.md .claude-plugin README.md ARCHITECTURE.html` exits 0; control `git diff --quiet 2088336
  HEAD -- scripts` exits 1. `git log --oneline b59fc7a..HEAD`: `9b8b411` and `74677de`, both W99.0
  records commits.
- The wrapper's `resolve-signal` arm, re-read (Read tool, lines 9510-9889): opens at 9510, last line
  `exit 0` at 9888. Failed-call lines at 9865 (`NOT closed: the closing comment could not be posted`)
  and 9878-9879 (`NOT closed: $($res.Text)`, `The closing comment is posted. Re-run ...`). No-call
  paths at 9770 (no destination), 9773 (gh not resolved), 9792 (guard blocked), 9846 (`NOT commented
  on or closed`, comment held). Exit table line 39: `99  an outward act did not complete`.
  `signals-push` `if ($failed -gt 0) { exit 99 }` (8742); `signals-relink` `if ($rlUnread -gt 0) {
  exit 99 }` (9113). `refiledInto` written at 9752 on the old record only.
  `Get-SignalReviewState` at 4127 reads the last judgement; the due line at 9371.
- `CHANGELOG.md`: top entry `## marketplace 0.98.0 - 2026-12-02` (line 7); the 0.96.0 entry's
  sentence "one kept waiting more than 10 seconds refuses at 89, writing nothing." (lines 120-121);
  the 0.92.0 entry's "**Known limits, not a complete list.**" (line 304) lists no create-and-delete
  case. `$LockWaitSeconds = 10` (wrapper 183). `Get-ProjectPublicName` re-read (5104-5121).
- Versions: `git describe --tags --abbrev=0 --match 'v*'` -> `v0.98.0`; `keel-workflow` 0.90.0 in
  its `plugin.json` and in `.claude-plugin/marketplace.json`; marketplace 0.98.0.
- **Baseline suite counts, for W99.1-C8**, at this commit (product = `b59fc7a`), each run whole,
  outputs at the scratchpad and quoted whole here:
  - `scripts/test-signal-judgement.ps1`: `343 case(s), 0 failure(s).` exit 0.
  - `scripts/test-outward-guard.ps1`: `46 case(s), 0 failure(s).` exit 0.
- How the signal suite's fakes are built (the prompt's "not checked"): `New-AnsweringGh` (LINK),
  `New-PublishGh` (PUBLISH), `New-RecordGh` (RECORD, reused by REFILE) - read in full; investigation
  section 1 lists what each answers. RECORD's fake refuses an `api` body holding `FAILME`; none
  refuses `issue close`.
- **A planning claim that did not hold**: "no row reaches either failure" (C1, C3). Row RF5 of group
  REFILE passes `-Detail 'FAILME retry fixture' -CloseIssue`, reaches the failed-comment path twice
  and asserts exit 0 both times; the baseline run above passes it. See investigation section 1.

Not read:

- The suites' rows outside the `-CloseIssue` calls and the REFILE group: this phase changes only
  `resolve-signal`'s outcome and adds rows; the full runs above and at verify cover the rest.
- The other suites (`test-ordered-plan.ps1`, `test-shared-progress.ps1`, the rest): no call of
  `resolve-signal` outside the two suites named (`grep -rln resolve-signal scripts .githooks .github
  plugins`), so they cannot see the change; GitHub's run at enact runs them all (C9).
- GitHub's state of the twelve W99 issues: nothing in this phase reaches GitHub before enact.
