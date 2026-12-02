# W96.0 - delivery record

W96.0 planned W96, "Pushes stop waiting on unchanged code". Delivered 2026-12-01.

The spec `plan/workstreams/W96_pushes-stop-waiting-on-unchanged-code.md` holds ten Decisions (D1 to
D3 the operator's, from their 2026-12-01 choice; D4 to D10 the planning session's) and two agent
phases: W96.1, the push gate, the GitHub workflow and the release read, ending in a push; W96.2, the
suites made to pass on GitHub's runner, with the records-only skip and the release read observed.
E3 D13 and charter C5 amend E3 D3: checks on GitHub come forward; outside pull requests, templates
and a security policy stay with the later epic. Committed locally as `59413e7`, the record commit
after it; neither pushed (D8).

Plan review: one round, 14 findings (2 in measured facts: the release's refusal order, and section
7b refusing the 7a control's mutation too), one escalated (the `ci-trial` pushes before W96.2's
human gate), all answered in the revised plan. Verify: round 1 FAIL on W96.0-C3 (four checks
carrying no control form); repaired; round 2 PASS on C1 to C8. Human gate APPROVED 2026-12-01
("proceed with recommendation", option 1: the plan as written, the `ci-trial` pushes and D8
included).

## Checks

| Check | Result | Evidence |
|---|---|---|
| W96.0-C1 to C7 | PASS | `verify-report.md`, round 2 |
| W96.0-C8, first half | PASS | `verify-report.md`, round 2: plan.md's rows equal the phase table both ways |
| W96.0-C8, second half (post-enact) | PASS | Registered rows read back from `progress/phases/W96.1/phase.json` and `W96.2/phase.json`: W96.1 and W96.2 with the section 4 scope cells word for word (backticks dropped from W96.1's cell before verify round 2), actor agent, run orders 1 and 2, repos `keel`, owner `p-3f0f`; `keel.json` holds `repos.keel` (`path` `.`, `branch` `main`). The spec's phase table holds exactly W96.1 and W96.2, and `status` lists exactly those two phases under W96 besides W96.0. |

The enact gate warned that `keel.json` moved since the verify PASS: that is the `add-repo` write
the enact step makes (Changes item 4), not a repair, so no further verify round was run.

## Items the verifiers noted, answered

- Round 1 notes (D2's mechanism over-attributed; the 300-file limit being the Enterprise Server
  copy's, github.com saying 3,000; C7's broken-instrument clause; `test-items.ps1` also faking `gh`;
  the records paths repeated in a test fixture; backticks in W96.1's scope): each repaired in the
  spec before round 2, which re-took them.
- Round 2: section 1 says the three suites' "headers say so" of a fake `gh` first on `PATH`; in
  `test-signal-judgement.ps1` the header says "its OWN fake gh" and "first on PATH" is in the body.
  Left as is: the fact stands, and nothing in W96 depends on where the file says it.
- Round 2: the 300-file figure remains in this phase's `plan.md` and in `investigation.md` section
  4. Left as written: both are records of what was believed when they were written; `investigation.md`
  carries a dated correction at its end, and the spec carries the github.com figure.
- Round 2: W96.2-C6's control runs `git ls-remote origin refs/heads/main`, narrower than the
  unfiltered command the check reads. Left for W96.2's verifier: the narrower command reads the same
  remote, and W96.2's run of the check will show the unfiltered listing.
- Round 2: the only owner-name match in the spec is the repo slug in a `gh api` path, already in the
  public README; no private-names entry and no user folder path.
- The auto-resolved question logged at investigate said "a diff over 300 files"; the github.com
  figure is 3,000, as above. The answer's conclusion is unchanged.

Docs impact: none

Remaining phases: unchanged - W96.1 then W96.2, as registered; W96.1's prompt is
`plan/prompts/W96.1-prompt.md`, W96.2's is written at W96.1's record gate.
