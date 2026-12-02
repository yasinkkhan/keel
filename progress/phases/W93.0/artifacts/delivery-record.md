# Delivery record - W93.0 (planning W93), delivered 2026-12-02

W93.0 planned W93, "Open signals re-checked and the live ones re-filed", as three phases, registered
at its enact step: W93.1 (a re-filed verdict for `resolve-signal`, released), W93.2 and W93.3 (15 of
the 30 open signals each, re-checked and resolved or re-filed into the public repo; W93.3 then moves
this machine's signal destination). Spec: `plan/workstreams/W93_open-signals-re-checked-and-re-filed.md`.

## What happened

- Investigate: the wrapper has no re-file route, so the operator was asked how a re-filed record
  ends; answer option A, a new verdict first (spec D1, 2026-12-02).
- Plan: two fresh review rounds, 11 findings each, all answered in `plan.md`; one escalated (26 or
  30 signals), answered by the operator: all 30 (spec D2, 2026-12-02).
- Verify: round 1 FAIL on C1 (section 1 said a grep printed one line; it prints three); repaired;
  round 2 PASS; two artifact lines repaired after that PASS (a placeholder user path in round 1's
  report that the commit check would refuse, and a grep reading in `investigation.md` that named one
  of three lines); round 3 PASS on all eight checks. Reports: `verify-report-round1.md`,
  `verify-report-round2.md`, `verify-report.md`.
- Human: approved 2026-12-02 ("proceed with recommendation"), with the `actions/checkout@v4`
  follow-up left out of W93.
- Enact: three `add-phase` calls, each exit 0, read back equal to the spec's section 4
  (`enact-record.md`).

## Checks

| Check | Result | Evidence |
|---|---|---|
| W93.0-C1 to C7 | PASS | verify round 3, `verify-report.md` |
| W93.0-C8 first half | PASS | verify round 3: the rows to register equal section 4 |
| W93.0-C8 second half (post-enact) | PASS | `progress/phases/W93.1/phase.json`, `W93.2`, `W93.3` read back by a Python loop: each `scope` equals its section 4 cell (True x3), actor agent, run orders 1, 2, 3, repos `["keel"]`, `[]`, `[]`, W93.1's `promptPath` `plan/prompts/W93.1-prompt.md`; no other W93 phase exists (`keel-state.ps1 tree` lists W93.0 to W93.3) |

## Items noted under the verify reports' "Anything else I noticed", answered

- Round 1: the `signals` figure of 82 named no pattern - repaired in section 1 (anchored pattern,
  unanchored 85). Section 7 says "filed" where `plan.md` said "pushed" - the spec's word is the
  intended one (D8 applies the naming answer before the first filing); left. E3's 0 was called a
  positive control - repaired to "negative control" in W93.2-C1 and W93.3-C1.
- Round 2: the placeholder user path in round 1's report - repaired with angle brackets, then
  verified in round 3. `investigation.md`'s gh.cmd reading - repaired, verified in round 3. The
  count of middle dots in the spec header - no change needed. A line past the wrap width - layout
  only, left.
- Round 3: a repaired line in `investigation.md` past the wrap width - layout only, left. Non-ASCII
  middle dots in the spec and `plan.md` - the spec template's own header uses them; left.

At the record gate the wrapper warned that verify's PASS "no longer matches what it verified",
naming `plan/epics/E3_one-public-repo.md`. That path holds the ledger amendment `plan.md` Changes
item 4 schedules for this gate, not a repair, so no verify round followed. The warning is the
defect open signal S0166 describes (the verify binding does not exempt an epic's ledger amendment
written at a planning phase's record gate), seen again; it is evidence for W93.3, which judges
S0166, and is noted as friction on this phase.

Docs impact: none

Remaining phases: unchanged - W93.1, W93.2, W93.3 stand as registered; W93.1's prompt written at
this gate (`plan/prompts/W93.1-prompt.md`), the others at their predecessors' record gates.

Evidence (repo keel): commit `0f6ce4c` (spec and verified phase records) and this gate's commit.
