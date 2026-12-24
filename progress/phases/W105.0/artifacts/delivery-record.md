# W105.0 - delivery record

**Phase:** W105.0, planning workstream W105 (the dashboard shows each workstream's session history and
each phase's cost at list price), kind plan. Delivered 2026-12-24.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W105_session-history-and-cost.md` (the spec), decisions D17 and D18 appended to
`plan/epics/E4_local-web-dashboard.md`, `plan/prompts/W105.1-prompt.md`, and this phase's artifacts
under `progress/phases/W105.0/artifacts/`. The commit that carries them is pushed to `main` after this
record is written; its hash is in the session's hand-back.

**What it produced:** a spec with two phases in numeric run order - W105.1 the session reader, its
record, the prices and a suite, W105.2 the day-by-day list, the cost on the page and the release
(marketplace 0.103.0) - with decisions D1 to D15 and 26 checks, 13 per phase. Two decisions are the
operator's: D2 (the dashboard keeps its own record of each session) and D3 (the list first, the tree
folded below it). On this machine Claude Code's limit on session files was raised to 90 days, with the
operator's approval, until W105.1 ships.

**How it went:** plan review round 1 returned 7 findings, all answered in the draft. Verify round 1
failed C1 on one section 1 item (four projects said to have no transcript folder, where two have a
folder with no transcript in it); it was repaired. Verify round 2, by a fresh verifier, returned PASS on
all eight checks. The human gate approved on 2026-12-24 ("proceed with recommendation"), and the rows
were registered at enact.

**W105.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both
ways. `progress/phases/` holds W105.1 and W105.2 besides W105.0 and no other phase of W105, and section 4
lists exactly those two. Each stored scope equals its section 4 cell, and actor, run order and repo are
as section 4 says.

**D15, shown at the human gate as it says:** the operator was told that the record also holds how a
session was started, its mode and effort, how full its context got, and the plan steps it recorded, and
was offered a smaller record; they approved the record as written.

**Items the verify reports noted rather than failed.** Round 1's four were answered in the spec before
round 2: the cut's exception for cost records is stated in section 1, the controls that can be run now
say what they printed, desktop sessions being kept longer is in section 1, and D15 was added. Round 2's
five, with no edit to the spec's verified text:

- *No check covers how a session was started.* The W105.1 prompt asks for `entrypoint` to be asserted in
  the rows that decide W105.1-C2.
- *The spec does not say whose midnight divides days.* The machine's local time does, as in the counts
  section 1 quotes. The operator was told so at the human gate, and the W105.1 prompt says it.
- *`measure5.py` counts files and sizes before its cut.* True: its session and size line will move as
  sessions are added. No figure the spec quotes rests on that session count, and the largest session's
  size is a dated reading.
- *W105.2-C10's control looks runnable now and the spec does not say why it was left out.* It is a whole
  run of the page suite in a browser; W105.2 runs it as part of the check, so nothing was gained by
  running it here.
- *The report's free text uses the word worktree.* The spec's statement is about its fields, and holds.

**Next phase's prompt:** `plan/prompts/W105.1-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W105.1 -PromptPath plan/prompts/W105.1-prompt.md`. No prompt is
written for W105.2; it is written at W105.1's record gate.

Docs impact: none

Remaining phases: unchanged
