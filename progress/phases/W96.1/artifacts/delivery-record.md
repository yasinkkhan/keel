# Delivery record - W96.1

**Phase:** W96.1 - the push gate, the workflow and the release read. **Delivered:** 2026-12-02.
**Workstream:** W96 - Pushes stop waiting on unchanged code.

## What was delivered

- The pre-push hook runs `check-suite-docs.ps1 -PushGate`: every check except the twelve suites.
  The push that carried this change ran it in 22 seconds, printing `clean`.
- `.github/workflows/suites.yml` runs `check-suite-docs.ps1 -Strict` on GitHub's Windows runner
  after a push to `main` that changes a path outside the records paths, and on `workflow_dispatch`.
- `check-suite-docs.ps1` section 27 holds the workflow's `paths-ignore` equal to the records paths at
  every gate; `*.yml` is pinned LF.
- `keel-release.ps1` refuses at 6 unless GitHub's newest run of `suites.yml` for HEAD's commit
  completed with success, read between steps 4 and 5; it no longer runs `-Strict`.
- `CONTRIBUTING.md` says where the suites run, how to read a run and how to run them by hand.

## Evidence

- **Repo `keel`:** product commit `c2fd2dd` ("Pushes run the quick checks; the twelve suites run on
  GitHub"), six files; patch `progress/phases/W96.1/artifacts/changes-keel.patch` (taken at gate 4
  with `git diff HEAD -- <six paths>`; the verifier found the live diff byte-identical to it). Pushed
  with the records commit `88f0250` and the five commits waiting since W92.3 and W96.0
  (`a6c8589..88f0250`).
- Plan review: one round, 3 findings, all taken (see `plan.md`, "Plan review").
- Verify: round 1, `verify-report.md`: C1 to C7 PASS, C9's verify-time half PASS, C8 INCONCLUSIVE by
  its `post-enact` declaration. Human gate APPROVED 2026-12-02. Enact: `enact-record.md`.

## Post-enact checks

- **W96.1-C8:** `git ls-remote origin refs/heads/main` printed `88f025063da8abea2e01860700ec8dac70132ee5`,
  equal to the pushed HEAD. The push's output shows the push gate's ran lines (7a's
  `changelog: entry heading`, the `suites: the twelve suites were not run at this gate` line, section
  27's `workflow skip: ... equals the records paths`) and no `case(s)` line. `gh run list` shows run
  46866572997 (workflow `suites`, event `push`, head `88f0250`), the only run of the repo; before the
  push `gh run list` printed nothing. **Conclusion: failure**, job time 16m15s
  (10:58:41Z to 11:14:56Z). Of the twelve suites, eight passed with 0 failures (gate 176 cases,
  quarantine 7, outward guard 45, private names 77, history ids 117, concurrent writes 27, dispatch
  check 51, item store 67). Four failed, each before running a case, for one cause: each extracts an
  older release with `git archive <tag>`, and the checkout holds no tags (`actions/checkout@v4`
  fetches one commit and no tags by default):
  - section 15, `scripts/test-signal-judgement.ps1`: `-NameRef 'v0.95.0' could not be archived (git
    exit 128)`;
  - section 21, `scripts/test-shared-progress.ps1`: `-MoveRef 'v0.94.0' could not be archived: fatal:
    not a valid object name: v0.94.0`, 0 cases;
  - section 22, `scripts/test-ordered-plan.ps1`: `-OldRef 'v0.85.0' could not be extracted.`, exit 90;
  - section 26, `scripts/test-rule-hooks.ps1`: `git archive of v0.96.0 failed with exit 128. Is the
    tag present? (git fetch --tags)`.
  Every other section passed on the runner. Section 16 printed `private names: NOT CHECKED - no
  list` and 7c printed `cited signal ids NOT CHECKED - no signal store`, as designed for a fresh
  clone. The run also carried GitHub's annotation that `actions/checkout@v4` targets Node.js 20,
  which is deprecated and forced to Node.js 24.
- **W96.1-C9 (commit half, post-enact by the dated line in the spec):** `git diff --name-only adefa1e
  c2fd2dd` lists the six product paths; `git diff --name-only c2fd2dd 88f0250` lists records paths
  only (the spec, the index, `progress/phases/W96.1/`); `git diff --name-only adefa1e 88f0250 | grep
  -c '^plugins/'` printed 0. The pre-commit printed `clean` on both commits.

## Items the verify report noted as deciding nothing

- 7a's ran line prints even when the heading is missing: as before this phase; nothing done, outside
  scope.
- "changes code" in the docs, where the rule is any path outside the records paths: the "Pushing"
  section of `CONTRIBUTING.md` states the exact rule; nothing done.
- "About an hour" on GitHub was unmeasured: measured now, 16m15s for a run in which four suites
  stopped before their first case, so a full run's time is still unknown; W96.2 measures it.

Docs impact: none

Remaining phases: unchanged - W96.2's scope (the suites pass on the runner, changing files outside
`plugins/`) covers the one cause found; the cause is in the checkout, not in plugin code, so D10's
stop does not apply.
