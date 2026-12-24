# W105.1 - delivery record

**Phase:** W105.1, the session reader, first of two phases of W105 (the dashboard shows each workstream's
session history and each phase's cost at list price). Delivered 2026-12-24.

**Evidence, repo `keel`:** commit `ef14504`, pushed to `main`; patch
`progress/phases/W105.1/artifacts/changes-keel.patch`. GitHub's suites run 51635441830 for that commit:
`success`, all fifteen
suites with 0 failures, the new one at 103 cases. No tag was made and nothing was released.

**What it produced:** `keel-sessions.ps1`, which keeps one record per Claude Code session of a project under
`%USERPROFILE%\.keel\dashboard\sessions\<project>\`; `prices.json`, 21 rates read from the pricing page on
2026-12-24; `scripts/test-dashboard-sessions.ps1`, 103 cases, run by section 30 of
`scripts/check-suite-docs.ps1`; keel-surfaces 0.7.0 and marketplace 0.103.0. Nothing runs the reader by itself
until W105.2, and no record of a real session had been written when this record was.

**How it went:** the plan review returned 12 findings, all answered. Verify round 1 passed all thirteen checks and
noted four faults, which were repaired; round 2, by a fresh verifier, passed all thirteen again. On one copy of
keel's own transcripts the reader, `second.py` and a program of the verifier's own agreed exactly: 44
sessions, 10,608 responses, $898.41168450.

**The operator's approval (2026-12-24, "proceed with recommendation"):** the change, and two things D2 and
D15 did not name: a short hash per response counted, and the name, size and time of each file read. Recorded as
D16 in the spec.

**What the real fork showed:** a forked session's transcript opens with the first one's lines, same message,
request and record ids and times, with nothing marking them or naming the parent. So whose a response is has
to be remembered, which is what the hashes are for.

**Why Claude Code's own cost figure is higher:** it counts requests whose response is in no transcript:
compaction summaries, and requests that read the cache and write almost nothing, whose source is not
known. On the 40 sessions whose counter did not restart the gap is $0.00 to $3.63. The two far-off sessions had
their counter restart when they were opened again later.

**Items the verify reports noted rather than failed.** Round 1's four were repaired before round 2 (`plan.md`,
"Verify round 1, and the repairs"). Round 2's:

- *A fork's start, days and modes are wrong in two rare shapes, its cost right.* Not repaired here: no
  transcript of 130 has the shape. The operator was told; W105.2 fixes it.
- *A fork whose only own response is a `<synthetic>` note gets an empty record.* The same, in W105.2.
- *The script's header leaves out that file names are kept.* The same, in W105.2. `SKILL.md` and the changelog
  say it.
- *`mutate.ps1` fails for every copy when started from PowerShell 7.* It is a scratch helper and is not
  shipped; started with `powershell.exe` it works. Nothing done.
- *The comparison with Claude Code's own figure was not taken again in round 2.* Round 1 took it, and no repair
  touched a cost.

**The limit on session files stays at 90 days on this machine.** It was raised until this phase shipped, but
nothing runs the reader by itself yet, so it is still what keeps transcripts until W105.2 ships.

**Next phase's prompt:** `plan/prompts/W105.2-prompt.md`, registered with `revise-phase -Phase W105.2
-PromptPath plan/prompts/W105.2-prompt.md`.

Docs impact: none

Remaining phases: unchanged
