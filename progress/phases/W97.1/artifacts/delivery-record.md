# Delivery record - W97.1 (the open signals triaged), delivered 2026-12-03

**What was delivered.** All 29 open signals, S0174 to S0202, were re-checked against keel at
`2088336` and found live. One new signal, S0204, was filed for the defect that re-filing drops a
signal's earlier review dates. All 30 are judged CONFIRMED and assigned to three fix workstreams,
registered and placed as the operator chose (option A, 2026-12-03T12:17:37-05:00): W98 (the repo
scripts, 9 signals), W99 (the state tool, 12), W100 (skill text, 9), in the order W97, W98, W99, W94,
W95, W100. The 18 earlier deferrals are shown beside their new verdicts and replaced. No issue was
closed. S0204 is public as issue #38 on `yasinkkhan/keel`. S0203, the first filing of the same text,
was ended locally as superseded and never published.

**Evidence:** the triage document `record/W97/W97.1-triage.md`; `act-log.md`; `enact-record.md`;
`verify-report.md` (round 3), beside `verify-report-round1.md` and `verify-report-round2.md`; the
store records S0174 to S0204; issue #38. No repo is declared for this phase, so there is no patch.

**Gates.** Ground and investigate DONE. Plan APPROVED after one fresh review round (4 findings, all
answered). Implement DONE. Verify: round 1 FAIL (C2, one live count), round 2 FAIL (C7, one public
evidence line describing a control range wrongly), round 3 INCONCLUSIVE with no check failed (C8, C9
post-enact). That used all three of the phase's iterations. Human APPROVED. Enact DONE (Reversible:
none, Observable: yes).

## Post-enact checks

- **W97.1-C8 - PASS.** `c8_check.py` read 30 records (S0174 to S0202 and S0204): each OPEN with a last
  judgement CONFIRMED, phase W97.1, detail equal to the approved text and naming W98, W99 or W100,
  each registered under C9; 0 mismatches. No record is DEPRIORITISED, so no return date applies.
  S0204's issue #38 (`gh issue view 38 -R yasinkkhan/keel --json title,body,state`): OPEN; its title
  holds the approved title; its body, whitespace-normalised, holds the approved detail and evidence.
  No signal was resolved with `-CloseIssue`, so no closed issue or closing comment is owed. S0203:
  REJECTED, no issue, resolution equal to the approved text. The enact record carries each approved
  command.
- **W97.1-C9 - PASS.** `tree`: W98 "The repo scripts fixed: test suites, validator and plugins gate"
  (G2, G3), W99 "The state tool, its hooks and its hand-offs fixed" (G3, G7), W100 "The skills sized to
  their readers, with the rules for checks and controls weighed in" (G2, G3), each at the project root
  with a planning phase W98.0, W99.0, W100.0; goals G2, G3 and G7 exist (`goal-coverage`). `order`: #1
  W97, #2 W98, #3 W99, #4 W94, #5 W95, #6 W100, the approved order.

## The verifiers' notes, answered

- Round 3: `act-log.md` line 6 still says the triage document holds "no resolution texts"; it now
  holds one, S0203's local text. And `investigation.md`'s section on the new signal still gives the
  ranges 9510-9892 and 9118-9509 (41), which the triage document and S0204 correct (9510-9889, and the
  judge-signal arm 9118-9314: 33). Both are left as written: neither text is published, and editing a
  file the verifier read would need a fourth verify round, beyond the phase's cap. This record is the
  correction.
- Round 3: S0178's live reading moved with work after the document; the defect it shows stands. No
  action.
- Round 2: the `resolve-signal` range running past its brace, the leftover S0194 count in
  `investigation.md`, and the "quoted from option A" wording were repaired before round 3.
- Round 1: the answer time (now the session log's stamp, 12:17:37) and the question copy's opening
  sentence were repaired before round 2.
- The questions ledger's entry on S0197 says the moved evidence path was "Shown to the operator at
  the investigate question". It was not. The ledger cannot be edited; friction entry 2 on this phase
  and `investigation.md` correct it. Its entry on re-filing gives the loose ranges answered above.

Docs impact: none

Remaining phases: no phases remain

W97's next event is its close-out. The fix workstreams W98, W99 and W100 are each planned by their own
planning phase.
