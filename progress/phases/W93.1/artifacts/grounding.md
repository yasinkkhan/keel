# W93.1 grounding

Taken 2026-12-02 at commit 73a6740 (main, clean), in this session.

Measured: the prompt's "What is already true", re-taken:
- `resolve-signal`'s `Assert-Enum` reads `@('PROMOTED', 'REJECTED', 'UNREPRODUCIBLE')` (verb
  `'resolve-signal' {` in the wrapper); its retry guard compares the stored `resolvedAs` with `-As`;
  `-Addresses` is required on PROMOTED and refused at 90 on the others; the terminal write sets
  `state`, `resolvedAs`, `resolution`, `resolvedAt` (and `addresses` when given). Matches the prompt.
- The closing comment is still `$commentBody = "Resolved as $($asUpper): $(Get-Prop $sig 'resolution' '')"`,
  sent on standard input to `gh api --method POST repos/<repo>/issues/<n>/comments`, then `gh issue close`.
- The comment block above `'judge-signal' {` argues a fourth `-As` value was declined because it
  would sit beside three verdicts that END a signal while not ending one. Read in full.
- `scripts/test-signal-judgement.ps1` writes a fake `gh.cmd` in three functions: `New-AnsweringGh`,
  `New-PublishGh`, `New-RecordGh`; the last reads bodies from standard input into a bodies file.
- Versions: `keel-workflow` 0.89.0 in `plugins/keel-workflow/.claude-plugin/plugin.json` and in
  `.claude-plugin/marketplace.json`; marketplace 0.97.0; newest CHANGELOG heading
  `## marketplace 0.97.0 - 2026-12-01`.
- Signal store, Python loop over `~/.keel/signals/*.json` (utf-8-sig): 173 files, PROMOTED 133,
  REJECTED 8, UNREPRODUCIBLE 2, OPEN 30. `keel-state.ps1 signals` exit 0, summary
  `30 open of 173 total; 1 open signal(s) not yet pushed.` Same as at planning.
- **The suite's case count before this phase** (prompt's "not checked then"): a full local run of
  `scripts/test-signal-judgement.ps1` against the wrapper at 73a6740 printed
  `test-signal-judgement: 298 case(s), 0 failure(s).`, exit 0, in 7m58s.
- **Readers of `resolvedAs` and `state`** (prompt's "not checked then"), enumerated from the code
  with `grep -rn -E "resolvedAs"` and `grep -rn -E "\.state -(eq|ne) '..."` over plugins and scripts:
  no script reads `resolvedAs`; every wrapper reader of `state` outside `resolve-signal` tests only
  `OPEN` against not-OPEN (detail in `investigation.md` Q2), so a new terminal value needs no change
  there.
- **The renderer lines `signals` prints per state** (prompt's "not checked then"): read in the verb
  body `'signals' {`: one row per record (mark, id, push column, kind, project, phase, detail); then
  INSTANCE FIXED, JUDGED and SEEN continuation lines whatever the state; then, only when not OPEN, one
  terminal line `      <state>[ (<addresses>)]: <resolution>`; then a fixed legend of eight lines and
  two summary lines.
- Line-ending pins: the wrapper and the suite `eol: crlf`; `CHANGELOG.md` `eol: lf`.
- `-Into` already exists as a top-level parameter, read only by `answer-item` (investigation Q1).

Not read: the other eleven suites (`scripts/test-*.ps1` beyond this one) - they do not exercise
`resolve-signal`'s verdict set except `test-outward-guard.ps1`'s PROMOTED rows, which this change
leaves on the same path, and they all run on GitHub at the enact step; GitHub's own run history
beyond what W96 recorded, since C7 reads the run for this phase's commit after the push; the
`release` branch's current sha, which `scripts/keel-release.ps1` reads itself at enact.
