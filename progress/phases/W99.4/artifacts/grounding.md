# W99.4 - grounding

Taken 2026-12-06, on the working tree at `3725a16` (W99.3's delivery commit), clean but for this
phase's own `progress/phases/W99.4/run.json` (the stage set to grounding). `git ls-remote origin
refs/heads/main refs/heads/release refs/tags/v0.98.0 refs/tags/v0.99.0` printed `3725a16...` for
main and `79f8f24...` for `release` and `v0.98.0`, and no line for `v0.99.0`: nothing unpushed, and
the tag this phase cuts does not exist yet. The newest `suites.yml` run is for `7e8a58d`
(47667681215, success); `3725a16` changed records only and started none.

Measured:

- **The prompt's anchors, re-taken** with `grep -n` over the wrapper
  (`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`, 10407 lines,
  `i/lf w/crlf attr/text eol=crlf`): `function Now      { (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss') }`
  294; `function Resolve-Project {` 622; `function Add-SpOffset {` 786; `function ConvertTo-SpValue {`
  815; `function Write-HandoffLine {` 4671; `'status' {` 6357; `'clear-waiting' {` 7849. In
  `keel-index.ps1` (443 lines, CRLF-pinned): `Slug = (Split-Path -Leaf $dir)` 112 and
  `modified = $File.LastWriteTime.ToString('yyyy-MM-dd')` 310. In `scripts/keel-session-start.ps1`
  (132 lines, CRLF-pinned): the `-cmatch` filter at line 50, as the prompt quotes it. All as stated.
- **Versions**: `keel-workflow` 0.91.0, `keel-project` 0.4.9, the marketplace 0.99.0
  (`.claude-plugin/marketplace.json` and each `plugin.json`); the newest `CHANGELOG.md` heading is
  `## marketplace 0.99.0 - 2026-12-04`.
- **S0193's broken state**, in a scratch repo with a linked worktree, unedited wrapper
  (investigation, section 1): `resolve` printed `project 'linkp'`, `status`'s header `linkp - exp`.
- **S0183's broken state**: the stamp census against the unedited wrapper (investigation, section 3)
  printed `+09:00` and `Z` stamps as stored in `status` and `status -Phase`; the handoff the unedited
  wrapper wrote read `Written: 2026-12-06T13:04:29` (bare) and `State revision:
  2026-12-06T13:04:24-05:00`.
- **S0178's broken state**: this session's start ran the hook here; it forwarded the uncommitted-files
  warning and the open-signal line, while `status` printed `handoff: ...` and
  `STALE - written at state revision 2026-12-04T12:05:20-05:00; state has since moved to
  2026-12-06T11:58:31-05:00.` (lines 33 and 34), which the hook did not forward.
- **Every suite on the unedited tree** (W99.4-C7's floor), run one after another into this machine's
  phase scratch folder `ground-suites-1/`, each to its end, exit codes in `exits.txt`:
  - `test-commit-gate: 26 case(s), 0 failure(s).` exit 0
  - `test-concurrent-writes: 27 case(s), 0 failure(s), 0 inconclusive` exit 0
  - `test-dispatch-check: 51 case(s), 0 failure(s).` exit 0
  - `test-history-ids: 117 case(s), 0 failure(s).` exit 0
  - `test-items: 67 case(s), 0 failure(s).` exit 0
  - `test-ordered-plan: 138 case(s), 0 failure(s)` exit 0
  - `test-outward-guard: 46 case(s), 0 failure(s).` exit 0
  - `test-plugins-gate: 168 case(s), working tree 0 failure(s).` exit 0
  - `test-private-names: 77 case(s), 0 failure(s).` exit 0
  - `test-quarantine: 7 case(s), 0 failure(s).` exit 0
  - `test-rule-hooks: 99 case(s), 0 failure(s).` exit 0
  - `test-shared-progress: 220 case(s), 0 failure(s), 0 inconclusive` exit 0
  - `test-signal-judgement: 358 case(s), 0 failure(s).` exit 0
  Thirteen suites, `ls scripts/test-*.ps1`. The two the prompt quotes from W99.3's verify (220 and
  138) agree.
- **The repo's scripts were not edited during these runs.** The repairs were drafted in copies under
  the phase scratch folder (`dev/`), which no suite reads.

Not read: `scripts/keel-release.ps1` beyond how it picks its version, its run check and its tag and
fast-forward refusals (investigation, section 6), since the phase changes nothing in it; the
wrapper's verb arms that neither print nor compare a stamp nor print a `status` line; GitHub's run
for `7e8a58d` beyond its conclusion, which W99.3's record settled; the old records repository, which
holds nothing this phase reads.
