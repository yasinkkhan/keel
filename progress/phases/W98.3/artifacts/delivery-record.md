# Delivery record - W98.3 (delivered 2026-12-04)

**Phase:** W98.3 - the commit gate's version rule and file list, and their suite. Actor: agent.

**What was delivered**, at commit `3832f45` on `main`, pushed:

- `scripts/check-suite-docs.ps1`: section 7's staged limb (`Invoke-VersionBumpCheck`) measures a
  plugin's bump from the last release: while HEAD's marketplace version has no `v<version>` tag and
  the plugin's version at HEAD differs from its version at the newest `v*` tag reachable from HEAD,
  a further change needs neither manifest staged again, CHANGELOG.md still required; otherwise the
  old rule, with one ran line saying which applied. `Get-StagedFiles`, section 13's tracked list and
  `Get-EolPinSet` go through `Invoke-GitText`, so a non-ASCII name is seen as itself. Both sections
  run alone under `-VersionBumpOnly` and `-LineEndingsOnly`, listed in the header. Section 28 runs
  the new suite at `-Strict`.
- `scripts/test-commit-gate.ps1`, the thirteenth suite: 26 rows.
- The suite count made true in `.githooks/pre-push`, `.github/workflows/suites.yml`,
  `CONTRIBUTING.md`, `scripts/check-suite-docs.ps1` and `scripts/keel-release.ps1`;
  `CONTRIBUTING.md` states the release-based bump rule; `suites.yml` on `actions/checkout@v7`.

**Evidence for the repo `keel`:** `progress/phases/W98.3/artifacts/changes-keel.patch` (the six
product paths, taken at gate 4 and re-taken after the round-1 repair), commit `3832f45`.

**Gates:** ground DONE; investigate DONE (three questions resolved without asking, shown at the human
gate); plan APPROVED after one review round (6 findings, all taken); implement DONE (`act-log.md`
records the five mutations and the old-rules run, and three differences from the plan's predicted
table, each answered in the suite); verify round 1 FAIL on one false sentence in the suite's header
(the validator before the switches does not refuse them; 18 of 26 rows fail against it, 8 pass),
repaired; verify round 2 C1-C6 PASS, C7's diff half PASS, C7's commit half and C8 INCONCLUSIVE by
their `post-enact` declaration; human APPROVED 2026-12-04 ("proceed with recommendation"); enact
DONE, reversible partial, observable yes (`enact-record.md`).

**Post-enact checks:**

- **W98.3-C7, commit half: PASS.** Commit `3832f45` holds the six product paths and 22 files under
  `progress/phases/W98.3/`, none under `plugins/`, not `DESIGN-CHARTER.md`, not `CHARTER.md`; the
  pre-commit check printed `clean`, exit 0.
- **W98.3-C8: PASS.** `git ls-remote origin refs/heads/main`:
  `3832f45176537c8fcfe0f2ba2e653d0149c18c6b`, equal to `git rev-parse HEAD`. GitHub's run
  `47374648027` of `suites.yml` for that sha: `status completed`, `conclusion success`, one job
  `suites` (`145186417867`) `success`; `gh run view 47374648027 --log` holds 13 suite ran lines, each
  at 0 failures (gate 168, quarantine 7, outward guard 46, signal judgement 343, private names 77,
  history ids 117, concurrent writes 27, shared progress 196, ordered plan 124, dispatch check 51,
  item store 67, rule hooks 99, commit gate 26), and the validator's `clean`. The job's annotations
  (`gh api .../check-runs/145186417867/annotations`): none at all, so no "Node.js 20 is deprecated"
  line. Control: the same call on run `47143312997`'s job `144384442736` printed an annotation
  holding "Node.js 20 is deprecated", so the instrument reads one when it is there.

**Items noted in the verify reports:** round 2 noted nothing outside the rows. Round 1 noted that
when the validator's output goes to a pipe or a file, an accented name comes out as code page 437
bytes, as sections 16, 18 and 25 already print it; the validator holds the name correctly and the
suite reads it back as written. Nothing was done: it is how every section prints, not a defect of
this phase.

Docs impact: none

Remaining phases: no phases remain
