# W104.1 investigation - the state tool reports as data

Facts the plan needs that grounding did not settle, measured 2026-12-10 at keel commit `49ee1c3`.
"Wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`. Probe files
are under `%USERPROFILE%\.keel\projects\keel\phases\W104.1\scratch\` (this machine's, never
committed).

## 1. How the status arm prints, read whole

- The arm (lines 6517 to 7037) and the advisor's notes from W104.0
  (`%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\advisor1-notes.md`, its 37 kinds) agree:
  every line `status -Actionable` prints goes through `Say -Act`, and every other line through a
  plain `Say` or a `Write-Output` guarded by `-not $Actionable` (the phase table and three blank
  lines before the `-Phase` ledgers).
- Multi-line entries are continuation calls with no marker today: the CONCLUDED pair (6584, 6585),
  the version drift pair (6594, 6595), the no-run-order pair (6662, 6663), the ambiguity block (6738
  to 6741, the last in a loop), the STOP pair (6881, 6882), each STALE line after its handoff line
  (4858/4860, 4906/4908) and the items block (5739 to 5741). So an entry boundary has to be stated
  at the call: the report cannot recover it from the text.
- The next decision is a chain of `if/elseif` branches (6710 to 6813) that prints as it decides;
  `others:` (6833) and `unowned:` (6836) are built just after. The tie set (`$tiedLow`) exists only
  inside its print branch.
- Holds come from tables the arm keeps: `$stHeld` (phase needs, `Get-HeldPhases`), `$stWsHeld`
  (workstream needs), `$stRpHeld` / `$stRpLater` (re-plans), `$stMerge.Clash` and
  `$stMerge.OrderClash` (merges), `$stSeq.Unplaced` and `Get-OrderOrphans` (the order), the
  `waiting` stage, `$stPool` (ownership), `$noOrder` (no run order), `$stConcluded`. The walk
  (`Get-OrderWalk`) returns only `Next` and four booleans, so a per-phase reason has to be derived
  from the same tables, beside the walk, not read out of it.

## 2. The remote reading

- `grep -n -E 'Write-SpRemoteLines|Write-UnpushedCommitsLine|Get-UnpushedReading' <wrapper>`, comment
  lines removed (`grep -v -E '^[0-9]+:\s*#'`), piped to `wc -l`, prints 8: the three definitions
  (4629, 4637, 4774), the reuse inside `Write-UnpushedCommitsLine` (4632), the call inside
  `Write-SpRemoteLines` (4776) and the three status call sites (6605, 6641, 6931). So skipping `Get-UnpushedReading` in report mode at those two
  helpers removes the one network call from `status -Report`, and nothing else reaches it.
- `Write-SpRemoteLines` also runs `git status --porcelain -- progress`, which is local; it stays in
  report mode.
- What `GIT_TRACE` records for an `ls-remote` (probe in `scratch\gt`, a bare origin and a clone,
  `GIT_TRACE=<abs path> git ls-remote origin refs/heads/main`, exit 0): six trace lines, exactly one
  holding `trace: built-in: git ls-remote origin refs/heads/main`; the others are `upload-pack` and
  `exec-cmd` lines. So a count of `built-in: git ls-remote` lines in a `GIT_TRACE` file is the
  stand-in C6 names as "an equivalent the phase states", and it records each call without replacing
  `git`. Broken case: if the child did not inherit `GIT_TRACE`, the file is absent and the count is 0,
  which the control row (plain `status` must record 1) catches.
- Under the suites' `KEEL_OUTWARD=block`, `Get-UnpushedReading` takes no `ls-remote` (it prints the
  blocked line instead, 4690 to 4700), so C6's row sets `KEEL_OUTWARD=allow` for its three calls,
  after asserting the origin is a bare repository inside the scratch home, as
  `scripts/test-shared-progress.ps1`'s ORIENT rows do.
- `Get-UnpushedReading` returns early with no `ls-remote` when the repo has no commit (`rev-parse`
  exits 128, line 4653), so C6's fixture commits and pushes once first.

## 3. Fixture facts

- `probe1.ps1` (scratch home, a fresh project): `add-phase` with no `-RunOrder` exits 0 and prints
  `NOTE: no run order declared`; `status -Actionable` then prints the two no-run-order lines.
  `dispatch-open` with no matching close makes `status -Actionable` print `WARNING: W1.2 dispatch
  'probe helper' opened ... was never closed: ...`. Both are available to a fixture.
- The same probe: the first `add-workstream` of a fresh project placed it (`order #1`), so a project
  with no order is made as `scripts/test-ordered-plan.ps1` already makes one: its first workstream
  added by the `-OldRef` keel (`New-Fx` without `-FxFresh`).
- `test-ordered-plan.ps1` already builds, and keeps until the end of the run: an ordered project
  naming `plan W1` (`$fa`), one naming `close W1` (`$fb`), an unordered tie (`$fcc`), a workstream
  need (`$fe`), a shared project with three people (`$sA`, `$sB`, home C), a stale handoff (`$ach`)
  and an unplaced workstream (`$hkc`). `test-shared-progress.ps1`'s ORIENT group builds a run-order
  clash after a merge (`$mcP`, W5.1 and W5.2 at order 0), repaired three rows later.
- `init-project` writes `quarantine` into `keel.json` only (the `$cfg` object); the state file has no
  such field. So `list -Json` reads quarantine from `<root>\keel.json` and can only say "unknown"
  (null) for a project whose root is missing.
- `list` prints phase counts only for a project kept on this machine; a shared row prints `shared:
  its progress is in its repo` and no count, and reads `concluded` from `progress/project.json`.

## 4. Size and parse

- `probe1.ps1`: keel's `status -Json` is 565423 characters; `ConvertFrom-Json` in Windows PowerShell
  5.1.26100 parses it in 0.09 s and finds 38 phases (the run took 4.13 s). So a report carrying the
  stored state parses in the same shell the dashboard's server will use.

## 5. Names

- `grep -n -i -E '\$(script:)?rep[a-z]*\b'` over the wrapper, `$repo`, `$repos` and `$repo<X>` set
  aside, prints nothing: a `$script:Rep...` prefix collides with no variable. `-Report` and `-Remote`
  collide with no parameter or local (`grep -n -i -E '\$(report|remote)\b'` prints nothing).
- `Say`'s new parameter is named `Kind`, as the spec writes the call (`Say -Act -Kind <name>`). The
  script's top-level `param(` block also declares `$Kind`; a function's own parameter shadows it
  inside the function, and `Say` never assigns it, so `check-suite-docs.ps1` section 6 (plain
  assignments at the start of a line) is not engaged.

Positive control: section 2's caller search found the three definitions as well as the five calls,
so the pattern does match each name where it occurs; section 5's empty search was run beside the
same pattern widened to `\$(script:)?rp[a-z]*` (`grep -n -i -E`), which prints 42 lines, the
first `$rpMain` at line 755, so a prefix collision would have shown; the GIT_TRACE probe printed the
`ls-remote` line it was looking for.

## Questions resolved without asking

1. How does a report entry know where a multi-line entry ends? Each continuation call passes
   `-More`, a new switch on `Say`; section 1 lists the continuation sites. Logged with
   `open-question`.
2. Where do an entry's ids come from? From the entry's own text, by one function in the wrapper
   (`Get-PlanIds`), so the ids cannot disagree with the line they belong to (charter P10: one home
   per fact); the suite compares them with a pattern of its own, and C2's second control empties an
   entry's ids. Logged with `open-question`.
3. What does `status -Report` do with `-Json`, `-Actionable`, or `-Remote` without `-Report`? Each is
   refused at exit 90 with nothing printed, since each would otherwise be silently ignored (the arm's
   own comment on `-Phase` gives that reason). Logged with `open-question`.

Nothing here touches scope, cost, risk, irreversibility, a person or a recorded Decision.
