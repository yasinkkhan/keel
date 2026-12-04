# W98.2 - plan

**Phase:** W98.2 - the absence rows controlled, and the hooks setting left alone
**Repos:** keel (this repo's own top folder) · **Actor:** agent · **Base:** `736ec82`
**Revision:** 2, after plan review round 1 (6 findings, answered under "Review round 1" below)

The checks are the spec's, W98.2-C1 to W98.2-C7 (`plan/workstreams/W98_the-repo-scripts-fixed.md`
section 5); nothing here changes them.

## Changes

### 1. `scripts/test-outward-guard.ps1`

- **A new function, `Invoke-WrapperInProcess`,** defined after `Invoke-Wrapper`, with a comment
  saying why it exists. Parameters `-OgArgs`, `-OgHome`, `-OgEmptyDir`. It sets `USERPROFILE` to
  the home and clears `KEEL_OUTWARD` in this process (saved and restored in a `finally`, as
  `Invoke-Wrapper` does), then starts `$OgPwsh -NoProfile -ExecutionPolicy Bypass -Command <text>`
  under `Continue`, capturing `2>&1` through `ToString()`. The text, statements joined by `; `:
  `$env:PATH`, `$env:ProgramFiles`, `${env:ProgramFiles(x86)}` and `$env:LOCALAPPDATA` set to the
  empty folder; `& '<wrapper under test>' <args>`; `exit $LASTEXITCODE`. Each argument is written
  as itself when it is a switch name (`^-[A-Za-z]+$`, case-sensitive), otherwise single-quoted with
  `'` doubled, by a small helper `ConvertTo-OgArgText`. It returns `Code` and `Text` like
  `Invoke-Wrapper`. Nothing is set to the blind folder in the suite's own process.
- **A second blind folder,** `$OgBlindEmpty = <scratch root>\blind-empty`, created in
  `Invoke-Cases` beside `$OgBlind`. It holds no fake gh (the existing `$OgBlind` holds one, so gh
  would resolve to it).
- **One control row in Group 1,** after the G1 absence row and before the scope controls:
  `G1-CONTROL-gh-missing-text-matched-in-process`, running `$OgPushArgs` (signals-push -Apply on
  the fixture project, destination set, one pending signal) through `Invoke-WrapperInProcess` and
  passing when `($OgG1Ctl.Code -eq 90) -and ($OgG1Ctl.Text -like "*$OgGhMissing*")`. Its comment
  says it shows the match the four rows use fires on the text the wrapper prints, and does not show
  those rows can reach it. The run refuses at the gh check (`Fail 90` at wrapper line 8466, before
  the clearance and plan code below it), so the rows after it see the same state as today.
- **The four absence rows,** unchanged in what they run and assert, renamed:
  `G1-case-does-NOT-claim-gh-missing`, `G2-...`, `G7-...`, `G9-...` (the `-UNCONTROLLED` suffix
  dropped). The three `UNCONTROLLED BY DESIGN` comments (G1, G2, G7) are replaced, and G9 gains
  one: each says the control row is what shows its match can fire, and that the row itself runs
  with gh resolving to the fake, so the guard's message is the only text it meets.
- **Three header paragraphs rewritten** (C5's subject):
  - the reason-control paragraph (`THE REASON CONTROL CANNOT USE 'GitHub CLI not found'`, lines
    65-72). Its measurement is about `ProgramFiles` alone, and stays so: set in the parent, it did
    not reach the child, which got `C:\Program Files` back (re-measured at review: `PATH`,
    `ProgramFiles(x86)` and `LOCALAPPDATA` set in the parent do reach the child). Its conclusion is
    narrowed from "unreachable from any child-process test" to: no row run through `Invoke-Wrapper`
    can print it, because every such child has the fake gh on `PATH` (the blind folder carries a
    copy, and otherwise the fake folder is put first), and `Resolve-Gh` asks `PATH` first;
  - the labelled-assertions paragraph (`THE ASSERTIONS ON 'GitHub CLI not found' ARE KEPT AND ARE
    LABELLED`, lines 104-108), which today says no live control stands behind the four: it says
    instead what the control does (a child that sets `PATH`, `ProgramFiles`, `ProgramFiles(x86)`
    and `LOCALAPPDATA` to an empty folder inside itself and runs signals-push -Apply in that same
    process, which then refuses at exit 90 with the missing-CLI text) and what it does not show
    (that any of the four rows reaches that text; the rows' verbs are signals-push for G1 and G9,
    adopt-signal for G2 and signals-relink for G7, and the control runs signals-push only; the
    other two verbs' missing-CLI refusals begin with the same sentence, which the control does not
    run);
  - the `NO ROW CAN REACH THE REAL gh` paragraph (lines 82-91), whose "every child runs with that
    folder FIRST on PATH" and "Program Files cannot be hidden from a child" the new runner makes
    false: it says every child `Invoke-Wrapper` starts has the fake first on `PATH`, and that
    `ProgramFiles` set from the parent does not reach such a child; and that the one child without
    the fake, the control's, hides `PATH` and the three fallback roots inside itself, so gh resolves
    to nothing there, and runs with `KEEL_OUTWARD` unset, so the guard (the home is under
    `%TEMP%`) stands behind it.
- **Case count:** 45 becomes 46 (one row added, none removed).

### 2. `scripts/test-signal-judgement.ps1`

- **Two new functions above `Invoke-Hook`,** `Get-HooksPathSetting -SjRoot` and
  `Restore-HooksPathSetting -SjRoot -SjBefore`, with one comment saying why. Get: where
  `<root>\.git` exists (the hook's own condition), reads `git -C <root> config --local
  core.hooksPath` under `Continue`; exit 0 is set (its value), exit 1 is unset; any other exit, or
  no `.git`, returns `$null` and nothing is put back. Restore: reads again, and only if the value
  now differs from the one read before, writes it back (`config --local core.hooksPath <value>`) or
  unsets it (`config --local --unset core.hooksPath`). **It never throws** (a throw from
  `Invoke-Hook`'s `finally` would end the run with no summary line, since `Invoke-Cases` has no
  `catch`): a write that exits non-zero, or a value that still differs after the write, is recorded
  as a failing result, `Add-Result 'HOOK-hooksPath-not-restored' $false <what was read before and
  after>`, so the run reports one more failure and still prints its summary. That row exists only
  when the restore fails.
- **`Invoke-Hook`** reads the setting for `$SjRepoRoot` before `Push-Location`, and calls the
  restore last in its `finally`, after `USERPROFILE` and the location are put back.
- **Its comment** (lines 302-304) is rewritten whole, in the hook's own order: the hook first
  re-points this repo's `core.hooksPath` at `.githooks` when it reads anything else, which
  `Invoke-Hook` puts back; then it runs `status -Brief`, which exits 91 under a scratch home with no
  project state, so it forwards nothing. (Today's sentence says `status -Brief` is the first section,
  which `keel-session-start.ps1` lines 21-28 contradict.)
- **Case count:** unchanged when the restore succeeds (343).

### 3. `scripts/test-ordered-plan.ps1`

- **The same two functions,** above `Invoke-Hook` (line 1266), with parameters named for this file
  (`-HpRoot`, `-HpBefore`); same behaviour, and on a failed restore `Add-Case
  'HOOK-hooksPath-not-restored' $false <before and after>` (this file's result helper, which
  counts the case and the failure).
- **`Invoke-Hook`** reads the setting for `$utRoot` (the root of the hook it runs) before running
  it and calls the restore in its `finally`. Its comment gains one sentence that claims only what
  the code checks: the hook re-points its root's `core.hooksPath` when it reads anything else, so
  the local value is read first and put back after, and where that root holds no `.git` nothing is
  read or written. Nothing is said about `-AgainstWrapper`. The filter of the `re-pointed` line
  stays: the hook still prints it when it re-points.
- **Case count:** unchanged when the restore succeeds (124).

### Not changed

No file under `plugins/`, not `scripts/keel-session-start.ps1` (D4, D8), no other suite, no doc.

## Order of work and the author's own checks before verify

1. Edit the three files with the Edit tool; count CRLF and LF bytes of each against its pin after
   the edits (`git check-attr eol`), and repair if any writer changed them.
2. `grep -o UNCONTROLLED scripts/test-outward-guard.ps1 | wc -l` (want 0); a parse of each file
   (`[System.Management.Automation.Language.Parser]::ParseFile`, zero errors); and
   `check-suite-docs.ps1 -CommitGate` with the three staged (record ids, ASCII, line endings).
3. Run the three suites in the patched tree (the signal suite in the background); each exits 0 with
   0 failures; counts 46, 343, 124.
4. This repo's `core.hooksPath` is `.githooks`, which the hook leaves alone, so step 3 does not
   exercise the restore. The author runs a short version of C3 first. **The patch is uncommitted
   until enact, so a plain `git clone` holds the unpatched suites:** the clone is made from HEAD
   and the three working-tree files are then copied over it (and `git diff --stat` in the clone
   shows the three), before `git config core.hooksPath other-hooks`; the ordered-plan suite (the
   shorter) runs there, then `git config core.hooksPath`; and the same with the value unset. The
   verifier's brief carries the same recipe for the full C3.
5. Test every changed comment line against the code (the W98.1 lesson), preferring a line that
   claims less.

## Enact and record (after the human gate)

- **Enact:** stage the three suite files by path and commit them with the phase's state and
  artifacts under `progress/phases/W98.2/`, and push `main` (Reversible: partial; Observable: yes).
  Then `git ls-remote origin refs/heads/main` against the commit's hash; `gh run list --workflow
  suites.yml --commit <sha>` for the run; `gh run watch <id> --exit-status`, then `gh run view <id>
  --log` for the three suites' ran lines (`outward guard suite: 46 case(s), 0 failure(s)`, and the
  signal and ordered-plan suites at 0 failures).
- **Record:** `delivery-record.md` answers C6's commit half (the commit's file list and the
  `-CommitGate` run) and C7 (the `ls-remote` hash and the run's conclusion and ran lines), each by
  its id; `Docs impact: none`; `Remaining phases:` W98.3 holds or not; then the record appended to
  spec section 5, W98.3's prompt written and registered, the index rebuilt and committed with them.

## Risks

- The child's argument quoting: every argument the suite passes is ASCII, and paths are
  single-quoted with a `'` doubled. Measured working in the prototype (investigation section 1).
- If the in-process blinding ever failed to hide gh, the control would reach the guard (home under
  `%TEMP%`, `KEEL_OUTWARD` unset), print the guard's message, fail, and run no gh: the guard is the
  backstop, and the row fails rather than passing.

## Review round 1 (6 findings) and what changed

1. *(gap) The `NO ROW CAN REACH THE REAL gh` paragraph is contradicted by the runner* - taken: it is
   the third rewritten paragraph.
2. *(defect) Only `ProgramFiles` fails to reach a child set from the parent* - re-measured by the
   author with the reviewer's `scratch/review-envleak.ps1`: the child printed the scratch folder
   for `PATH`, `ProgramFiles(x86)` and `LOCALAPPDATA` and `C:\Program Files` for `ProgramFiles`.
   Taken: the paragraph's measurement names `ProgramFiles` alone, and its conclusion gives the real
   reason (the fake on `PATH`).
3. *(defect) A throwing restore ends the signal suite with no summary* - taken: the restore never
   throws; a failure becomes a failing result in both suites.
4. *(defect) Two comment sentences claim more than the code* - taken: the ordered-plan sentence says
   "where that root holds no `.git`" and nothing about `-AgainstWrapper`; the signal suite's
   sentence is rewritten whole in the hook's order.
5. *(gap) The scratch clone would hold the unpatched suites* - taken: step 4's recipe, and the
   verifier's brief.
6. *(gap) No enact or delivery steps* - taken: the section above.

## Dispatches

- Plan reviewer round 1: `dispatch-close` named one path written while it was out,
  `progress/phases/W98.2/artifacts/investigation.md` (changed). The author wrote it in that window:
  the section recording the baseline runs that finished then. The reviewer's two scratch files,
  `review-envleak.ps1` and `review-hash.ps1`, are in the scratch folder, where its brief allowed
  them.
- A bracket named `plan reviewer round 2` was opened and closed at once with no helper dispatched:
  every round 1 finding was taken as stated, so the review round closed without a second read, to
  keep the phase's iteration budget (one of three used) for verify. The close named no path.
