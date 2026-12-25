# W106.0 - delivery record

**Phase:** W106.0, planning workstream W106 (phase sessions are started, answered and reopened from the
dashboard), kind plan. Delivered 2026-12-24.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W106_sessions-from-the-page.md` (the spec), decisions D19 and D20 appended to
`plan/epics/E4_local-web-dashboard.md`, `plan/prompts/W106.1-prompt.md`, and this phase's artifacts under
`progress/phases/W106.0/artifacts/`. The commit that carries them is pushed to `main` after this record is
written; its hash is in the session's hand-back.

**What it produced:** a spec with three phases in numeric run order - W106.1 the runner on the server, W106.2
the page, W106.3 what happens after a stop, images and the release (marketplace 0.104.0) - with decisions D1 to
D17 and 39 checks, 17, 11 and 11 by phase. D1 and D2 are the operator's.

**A correction to W106.3, which outranks the spec's text for that phase.** Section 5 says the last
`last-prompt` record of a transcript names the branch a resumed session goes on from, and that what a stopped
session was doing is read on that branch. Measured after the last verify round, the first does not hold and the
second would lose what matters:

- `p12.out`, over the two scratch transcripts that branch: in `p8-twice.out`'s, the resumed session went on from
  record 58, which the last `last-prompt` names, while the last reply in the file is 67. In `p3.out`'s it went on
  from record 149, the last reply in the file, while the last `last-prompt` names 117, before the branching. So
  neither the record nor the file's last reply is right in both.
- In both transcripts of `p8-tail.out`, of sessions killed as D14 will kill them, the last `last-prompt` names
  a record before the tool request, so reading back from it shows no pending request (verify round 3, note 3).

So W106.3 works out the rule from real sessions before it builds on one: one session held by two processes, as
`p8.py` does it; one held by three, as `p3.py` does it; and one killed while a permission waited, then resumed.
W106.3-C4's paid row makes the first two, and compares what is shown with what the resumed session remembers.
W106.3-C1's made-up transcripts keep the `leafUuid` a killed session was measured to leave. Until a rule is
found, what a stopped session was doing is read from the last records of the file. If no rule is found, the page
says that the session has two versions instead of choosing one. W106.3's prompt, written at W106.2's record
gate, carries this.

**How it went:** plan review round 1 returned 14 findings, all answered. Verify rounds 1, 2 and 3, each by a fresh
verifier, found no failed check: C1 to C7 passed each time, and C8 was INCONCLUSIVE by its declaration. Rounds
1 and 2 left 7 and 4 notes, answered in the spec; round 3 left the three above, which reached the operator with
the approval because the phase's three iterations were used. The human gate approved on 2026-12-24 ("proceed
with recommendation"), and the rows were registered at enact.

**W106.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both ways.
`progress/phases/` holds W106.1, W106.2 and W106.3 besides W106.0 and no other phase of W106, and section 4 lists
exactly those three. Each stored scope equals its section 4 cell, and actor, run order and repo are as it says.

**Items the last verify report noted rather than failed:** its three notes are the correction above. No verified
text was edited for them.

**Shown to the operator at the human gate:** that stopping the dashboard ends its sessions, that there is no
"always allow", that the connection rests on an undocumented value, and that the `-Live` tests use their account.

**Next phase's prompt:** `plan/prompts/W106.1-prompt.md`, registered with `revise-phase -Phase W106.1
-PromptPath plan/prompts/W106.1-prompt.md`. No prompt is written for W106.2 or W106.3.

Docs impact: none

Remaining phases: unchanged
