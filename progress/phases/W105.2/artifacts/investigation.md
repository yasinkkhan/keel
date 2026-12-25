# W105.2 investigation

Taken 2026-12-24 at commit `18086e7`. The instruments are in
`%USERPROFILE%\.keel\projects\keel\phases\W105.2\scratch\` ("the scratch folder"). They print counts,
ids, times and money, never a line of a session.

## What the plan needed and the brief did not settle

**1. Can the server look for a moved transcript inside its one-thread loop?** Yes. `probe-investigate.ps1`
listed keel's transcript folders (89 transcripts, sizes and write times only): 90 ms the first time in a
process, then 9, 8 and 8 ms. With the subagents' files too (`stamp-all.ps1`): 334 files, 44, 39, 41
and 42 ms. Taken every 3 s, and only once a minute has passed since the reader last started, that is about 1%
of one processor for this project while it is idle.

**2. Do two readers at once damage the records?** No. The same probe started two readers together on one
made-up project of 60 sessions in a scratch home: both exit 0, both printed 60 records and no problem;
60 record files were left and no temporary file. The server runs one at a time; a run by hand beside it is
safe.

**3. What does taking the printed document apart and writing it again cost the loop?** 9, 6 and 6 ms for
64,735 characters. The real one is about twice that.

**4. When is a gate's verdict the one a command recorded?** The report's `at` is written after the
command's own message, in one of two shapes: `2026-12-24T01:28:50Z` and, in older entries,
`2026-12-01T14:12:51-05:00`. Both carry their offset, so a browser reads both. The seconds are cut, so
`at` can read up to a second before the message.

**5. Is the project's order in what the page already holds?** Yes. Each workstream's `order` and each phase's
`order` and `runOrder` are in the page's model. `keel-state.ps1 order` prints W105, W106, W107, W94, W95,
W100; the report's `unfinished` list is in another order, so the page sorts by the order and not by that list.

**6. Which finished phases have no verdict?** One of 42: W104.4, abandoned. Every other finished phase has a
last verdict to give it a day.

**7. How does the reader go wrong in the two fork shapes W105.1 left?** By reading `ConvertTo-KsRecord`. It
learns whose copy a fork starts with only from responses in the copy that belong to another session. A
session that held only prompts has no response, so nothing names it; and in a fork of a fork whose middle
held only an unanswered prompt, the owner found is the first session, whose transcript does not hold the
middle's prompt. In both, the copied prompts are taken as the fork's own, which moves its start earlier. A
copy keeps the ids of its lines, so the first prompt's id is the same through a whole family of forks, and
that is a cheap way to find the other sources.

**8. Can the page suite run in parts at the same time?** Its three server sessions share one scratch folder
and one watch over it, so they cannot be split without changing what the watch proves. A fourth session with
fixtures of its own can run apart from them, in a process of its own with its own scratch folder and ports.

Positive control: for 1, the count of 89 transcripts is the number the same rule gave in a second program
(`stamp.ps1` and `stamp-all.ps1`, both 89); a wrong folder rule would print 0. For 2, a damaged store would
show as a record count other than 60, a problem, or a `.tmp` file left; the probe prints all three. For 6,
`ph.py` prints the unfinished phases too (six planned or under way with no verdict), so it can find a phase
with no verdict. For 7, the two shapes get a suite row each that must fail on the reader as it is now; the
implement step runs them against it first and keeps what they print.

## Questions settled here

Each is in the phase's question ledger.
