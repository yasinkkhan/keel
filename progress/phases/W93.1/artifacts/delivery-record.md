# Delivery record - W93.1 (keel gains a re-filed verdict, delivered 2026-12-02)

`resolve-signal -As REFILED -Into S<nnnn>` ends a signal re-filed in new words and stores the open
signal that carries it on (`refiledInto`, upper-cased). With `-CloseIssue` the closing comment reads
`Resolved as REFILED into <new id> (<new issue link>): <resolution>`, the link from the new record;
the call refuses at 90, writing nothing and calling gh not at all, while the new signal holds no
issue. `signals` prints `REFILED into <id>` and a legend line. Released as marketplace 0.98.0,
`keel-workflow` 0.90.0.

## Evidence

- **keel** (the repo, this project's own top folder): commit `79f8f24` on `main`, pushed;
  `progress/phases/W93.1/artifacts/changes-keel.patch` (the diff against 73a6740, ten files);
  release tag `v0.98.0` and branch `release` at 79f8f249 (`enact-record.md`).
- Verify: `verify-report.md` (round 2) and `verify-report-round1.md`, each C1-C6 and C8 PASS, C7
  INCONCLUSIVE as declared post-enact. Suite `test-signal-judgement.ps1`: 298 cases before, 343 after,
  0 failures; group REFILE 45 cases, 35 failing against the wrapper at 73a6740.

## Post-enact check

- **W93.1-C7** - PASS on observation: GitHub run 46991566581 for 79f8f249 concluded `success`
  (`gh run view 46991566581 --json conclusion,status,headSha`); `scripts/keel-release.ps1` read it
  ("run 46991566581 completed/success for 79f8f249...") and published; `git ls-remote origin
  refs/heads/main refs/heads/release refs/tags/v0.98.0` printed 79f8f249... on all three.

## Items noted outside the check rows

- A lowercase `-Into` was stored lowercase (verify round 1): repaired, `-Into` upper-cased before any
  check, rows `RF1-lowercase-into-is-stored-upper-case`; verify round 2 re-ran everything.
- `-CloseIssue` with a new signal holding no issue refuses even when the old signal has no issue to
  close: left as is. The spec's R3 states the refusal without that exception, and the refusal writes
  nothing, so the caller re-runs without `-CloseIssue`.
- `adopt-signal`'s triage hint still lists three verdicts: left as is, `adopt-signal` is out of scope
  for this phase (prompt, "Out of scope").
- The GitHub run's annotation that `actions/checkout@v4` targets a deprecated Node.js: the known
  follow-up, out of W93 by the operator's answer at W93.0.
- Decision D9 (operator, 2026-12-02): the `-Into` refusal on the other three verdicts kept, minor
  release.

Docs impact: none

Remaining phases: unchanged
