# Delivery record - W98.2 (delivered 2026-12-04)

**Phase:** W98.2 - the absence rows controlled, and the hooks setting left alone
**Repo:** keel - commit `ca7601d` "W98.2: outward-guard absence rows controlled, hooks setting left
alone", pushed to `origin/main`; patch `progress/phases/W98.2/artifacts/changes-keel.patch`.

## What was delivered

- `scripts/test-outward-guard.ps1`: `Invoke-WrapperInProcess` (a child `powershell.exe` started
  with `-Command`, which sets `PATH`, `ProgramFiles`, `ProgramFiles(x86)` and `LOCALAPPDATA` to an
  empty folder inside itself and runs the wrapper in that same process) and the control row
  `G1-CONTROL-gh-missing-text-matched-in-process` (signals-push -Apply, exit 90 with
  `$OgGhMissing` matched by the same `-like` form as the four absence rows). The four rows were
  renamed without `UNCONTROLLED` and their comments replaced; three header paragraphs rewritten.
  46 cases (45 before).
- `scripts/test-signal-judgement.ps1` and `scripts/test-ordered-plan.ps1`: `Get-HooksPathSetting`
  and `Restore-HooksPathSetting` around the session-start hook in `Invoke-Hook`, putting back the
  repo's local `core.hooksPath` (unset included); a failed restore adds a failing result rather
  than throwing. 343 and 124 cases, unchanged.

## How it went

- Plan review: 6 findings in one round, all taken (among them a measured fact: only `ProgramFiles`,
  of the four variables, fails to reach a child set from the parent; and a throwing restore would
  have ended the signal suite with no summary line). No second review round was dispatched.
- Verify: round 1 FAIL on C5 alone, one header sentence ("On every guarded path the wrapper resolves
  gh before it asks the guard") that status's `ls-remote` site and `resolve-signal -CloseIssue`
  contradict; scoped to the four rows' verbs. Round 2: C1-C5 PASS, C6 and C7 INCONCLUSIVE by
  declaration. Two of three iterations used.
- Human gate APPROVED 2026-12-04 ("proceed with recommendation", option A).
- Investigation section 2 carries the same over-broad wording ("On every guarded path the wrapper
  checks the destination, then resolves gh, then asks the guard"); it lists the four paths it means
  in its parentheses, and is left as written as the record of what was believed at the time.

## Post-enact checks

- **W98.2-C6, commit half:** PASS. `git show --stat ca7601d` lists the three suites and 21 files
  under `progress/phases/W98.2/`, nothing else; the pre-commit run of `check-suite-docs.ps1
  -CommitGate` printed `clean`, exit 0, `history ids: 3 staged path(s) in the repository`.
- **W98.2-C7:** PASS. `git ls-remote origin refs/heads/main`:
  `ca7601d787e4163f8042a39ed6e690d2f2ad27da`, equal to the pushed commit. `gh run list --workflow
  suites.yml --commit ca7601d7...`: run `47319557961`; `gh run watch 47319557961 --exit-status`
  exit 0; `gh run view 47319557961 --json conclusion,headSha`: `success`, headSha `ca7601d7...`.
  From `gh run view 47319557961 --log`, the three suites: `outward guard suite: 46 case(s), 0
  failure(s)`, `signal judgement suite: 343 case(s), 0 failure(s)`, `ordered plan suite: 124
  case(s), 0 failure(s)` (all twelve ran lines at 0 failures). The run's one annotation is the
  `actions/checkout@v4` Node.js 20 deprecation W98.3 moves off (D7).

## Items the verify report noted as deciding nothing

- *One added comment line in `scripts/test-signal-judgement.ps1` is 140 characters, unwrapped with
  its paragraph:* left as is, on the operator's choice of option A at the human gate; it is true and
  layout only, and re-wrapping it would have needed another verify round.
- *The patch equals the live `git diff HEAD`:* nothing to do.

Docs impact: none

Remaining phases: unchanged
