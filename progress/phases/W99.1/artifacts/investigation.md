# W99.1 - investigation

Taken 2026-12-04 at `74677de` (product files byte-identical to `b59fc7a`; see `grounding.md`). No
advisor was dispatched: every question below was settled by reading the code and the suite named,
and each is logged with `open-question`.

## 1. Which existing rows reach a failed comment or close (the population C3 protects)

The prompt and spec say "no row reaches either failure", from `grep -n "NOT closed"` over the two
suites. That grep searched the suites' source for the wrapper's output text, which a row need not
quote, so it could not see a row that provokes the failure and asserts only an exit code.

- Every call of `resolve-signal ... -CloseIssue` in `scripts/`: `grep -rln resolve-signal scripts
  .githooks .github plugins` lists only `test-outward-guard.ps1`, `test-signal-judgement.ps1`,
  `check-suite-docs.ps1` (a comment, line 320) and the wrapper and orchestrator skill.
- The fakes each call meets, read from their definitions:
  - group LINK, `New-AnsweringGh`: `issue close` exits 0, `api` exits 0 - no failure reachable.
  - group PUBLISH, `New-PublishGh`: `issue close` exits 0, `api` exits 0 - no failure reachable.
  - group RECORD and REFILE, `New-RecordGh`: `issue close` exits 0; `api` exits 1 when the body
    read on standard input holds `FAILME` (`findstr /c:"FAILME"`).
  - `test-outward-guard.ps1` group 3 and group 6: the outward guard blocks before gh, or the -Repo
    shape check refuses at 90; no gh call.
- `grep -n FAILME scripts/test-signal-judgement.ps1`: the fake's line (2480), RECORD's push row
  (2818, `signals-push`, not `resolve-signal`), and **RF5 (3270, 3273, 3276)**: `resolve-signal -As
  REFILED -Into ... -Detail 'FAILME retry fixture' -CloseIssue`.
- **RF5 reaches the failed-comment path twice and asserts exit 0 both times**: `$SjSetup5` requires
  `$SjF5.Code -eq 0` (the first call, whose comment the fake refuses), and the control requires
  `$SjMat.Code -eq 0` (the retry naming the stored `-Into`; its comment is still unposted, so it is
  built again from the stored resolution `FAILME retry fixture` and refused again). `$SjMis` refuses
  at 90 before gh and is unaffected.
- **Positive control:** the same `grep -n FAILME` that found RF5 also found RECORD's push row at
  2818, a second, independent use of the trigger; and the baseline full-suite run at this commit
  passes RF5 (see `grounding.md`), so the exit-0 assertions on a failed comment are measured, not
  read: that is W99.1-C1's broken output observed as a run.

**Consequence.** D3 makes a failed comment exit 99, so RF5's setup and control must read 99. That is
the decision applied, not a regression, but W99.1-C3's text ("still reads exit 0 where it read it at
`b59fc7a`") would fail it. A fact about the check, measured; no decision is behind the wrong text.
Route: a dated `SUPERSEDED` line beneath C3's declaration in the spec's section 5, and one beneath
C1's control sentence, naming RF5 and the replacement; the verifier re-takes the measurement.

## 2. A fake that answers the comment and fails the close (C2)

`New-RecordGh`'s `issue close` line always exits 0. A flag file in the fake's own folder is the
least change: `if "%1"=="issue" if "%2"=="close" if exist "<dir>\closefail" exit /b 1`, placed
before the `close exit /b 0` line. It must test the close verb itself: the fake dispatches `api`
after the close line, so an unconditional flag line would refuse the comment POST as well (found by
plan review round 1). With no flag file the fake behaves as today, so every RECORD and REFILE row is
unaffected; the C2 row creates the flag, runs, removes it and re-runs.

## 3. Where a carried judgement is written, and what can go wrong (D4)

- The terminal write is the `else` branch at the resolve-signal arm's terminal write (`Set-Prop $sig
  'state' $asUpper` ... `Write-GuardedJson $sp $sig`), reached only on a first resolution: a retry
  takes the `$isRetry` branch and an instance fix the `instance` branch, both before it. So a carry
  placed after the old record's write runs once per signal and never on a retry.
- The new record is read at `$rsIntoSig = Read-Json $rsIntoPath`, under the store lock taken by
  `Enter-WriteLock $SignalsHome` near the arm's top. `Write-GuardedJson` checks only paths recorded
  by `Save-ReadSha`; the new record's path is not recorded today, so a `Save-ReadSha $rsIntoPath`
  beside that read makes its write refuse at 89 if it changed after being read.
- A judgement's keys, from `judge-signal`: `at`, `phase`, `as`, `addresses` (optional), `reviewOn`
  (optional), `detail`, in that order. A copy that takes every key of the old record's last
  judgement and appends `carriedFrom` keeps verdict, return date and text unchanged.
- The due and unscheduled counts read `Get-SignalReviewState`, the LAST judgement of each OPEN
  signal; a carried judgement on a new record with none is its last, so it is counted with no change
  to the counting code.
- Three outcomes, so the verb says which: carried; not carried because the new record holds its own
  judgement(s); nothing to carry because the old record holds none.
- `signals` prints each judgement as `JUDGED <as> <at> <phase><addresses><review>: <detail>`; a
  ` carried from <id>` suffix appended after the review suffix, only where `carriedFrom` is stored,
  leaves every existing row byte-identical. `grep -rn JUDGED` over `scripts` and `plugins` `.ps1`
  outside the signal suite: the wrapper's two lines only, so no reader outside the suite parses it.

## 4. The exit code (D3)

`signals-push` ends `if ($failed -gt 0) { exit 99 }`, `signals-relink` `if ($rlUnread -gt 0) { exit
99 }`. The arm's two failed calls are the comment `POST` (`if ($res.Code -ne 0)` after the api call)
and the close (`else` after `issue close`); a flag set at each and read before the arm's last `exit
0` gives 99 there and leaves the four no-call paths, which never set it, at 0.

No caller reads the code: `grep -rln resolve-signal` (above) finds no script calling the verb outside
the two suites; the orchestrator skill tells a session to read the printed line and re-run.

## 5. The two changelog corrections (D5)

- `$LockWaitSeconds = 10` (wrapper line 183). `Get-ProjectPublicName` takes the code lock per
  project, once per run (`$script:ProjectShown`), and `Save-ProjectCodeStore` writes through
  `Write-GuardedJson`, which adds `project-codes.json` to `$script:WrittenList`; a later 89 prints
  `Get-WrittenNote`, "This command had already written project-codes.json; nothing more was
  written." So a refusal can follow a code saved for another project in the same run, and its
  message names it.
- `dispatch-open` writes a snapshot (`New-DispatchSnapshot`) and `dispatch-close` compares it with a
  fresh reading (`Compare-DispatchSnapshot`): two readings, one at each end. A file absent at both
  is in neither.

## 6. Questions put to the operator

None: no scope, cost, risk, irreversibility or person question arose, and nothing found contradicts
a recorded Decision. The C1 and C3 corrections are facts about checks (section 1).

Positive control: section 1's `grep -n FAILME` found RECORD's push row (2818) as well as RF5, so the
search for failure triggers matches where one is known; and the baseline run passes RF5's exit-0
assertions on a refused comment.
