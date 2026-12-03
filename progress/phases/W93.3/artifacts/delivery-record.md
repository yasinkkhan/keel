# W93.3 - delivery record

**Phase:** W93.3 - the other 15 open signals judged and moved, and the destination switched.
**Delivered:** 2026-12-03. **Actor:** agent. **Repos:** none declared (evidence: `act-log.md`,
`record/W93/W93.3-judgement.md`, `enact-record.md`).

## What was done

The 15 open signals S0139, S0140, S0141, S0144, S0161, S0162, S0163, S0164, S0165, S0166, S0169,
S0170, S0171, S0172 and S0173 were re-checked against keel at `bfa5504`. All 15 were live; S0140
was re-filed narrowed on the operator's answer (question 1, 2026-12-03 06:34 -05:00, "proceed with
recommendation"). `record/W93/W93.3-judgement.md` holds the verdict table, each re-filing draft and
resolution text with its `Proposed lines:` list, and the enact steps.

At enact, approved at the human gate on 2026-12-03 (08:42, texts; 08:43, the switch; both "proceed
with recommendation"): each was re-filed as S0188 to S0202, pushed to `yasinkkhan/keel` as issues
#23 to #37, and its old record ended REFILED; the 14 old issues on `yasinkkhan/keel-records` (#148,
#149, #150, #153, #156, #157, #158, #159, #160, #161, #164, #165, #166, #167) were closed with a
comment naming the new signal and issue; S0173, never pushed, was resolved with no issue. Then this
machine's signal destination was set to `yasinkkhan/keel`. 60 enact steps and the target step, all
exit 0 (`enact-record.md`).

Plan review: one round, 8 findings, all answered. Verify: rounds 1 to 3 FAIL (2, 2 and 1 failing
rows; each round's measured-fact finding a different one), the cap reached; the operator lifted it
by two rounds ("B", 2026-12-03 08:21); round 4 INCONCLUSIVE with C1 to C6 PASS and C7 to C10
post-enact. The enact driver's scratch test found and fixed one defect before the human gate (a
resolution text echoing the words "NOT closed" stopped the run).

## Post-enact checks

Each answered by `postenact.py` (machine-local phase scratch), reading the approved texts from the
judgement document and every `gh` call's exit code; output in `postenact-out.txt` there.

- **W93.3-C7 PASS.** For each of the 15, `gh issue view <n> -R yasinkkhan/keel --json title,body`:
  the title equals `[signal:<kind>] ` plus the approved title, and the body holds the approved
  detail and evidence, whitespace-normalised; for each of the 14 old issues, `gh issue view <n> -R
  yasinkkhan/keel-records --json state,comments` holds a comment equal to `Resolved as REFILED into
  <new id> (https://github.com/yasinkkhan/keel/issues/<n>): <approved resolution>`. Control: the
  same comparison with one word of S0139's approved detail changed returns false against issue #23.
- **W93.3-C8 PASS.** 15 old records read: each REFILED, `refiledInto` S0188 to S0202 in order, its
  stored resolution equal to the approved text; each of the 14 old issues CLOSED; each new signal
  OPEN, project `keel`, phase W93.3, its `issueUrl` repo exactly `yasinkkhan/keel`.
- **W93.3-C9 PASS.** S0173: no `issue`, no `issueUrl`, state REFILED. S0166: REFILED, exactly one
  sighting with no `commentUrl`. `gh issue list -R yasinkkhan/keel-records --state all` (exit 0): 167
  issues, none created on or after 2026-12-03 (newest 2026-11-29T23:32:35Z).
- **W93.3-C10 PASS.** `~/.keel/signals-target.txt` reads exactly `yasinkkhan/keel` (and
  `signals-target` prints `Report destination: yasinkkhan/keel`); none of the 30 ids of W93 is OPEN;
  all 29 signals filed in W93.2 and W93.3 (S0174 to S0202) hold an issue on `yasinkkhan/keel`; the
  file's modification time, 2026-12-03T08:47:00, is later than the latest `resolvedAt` of the 30,
  2026-12-03T08:46:37.

## Items the verify report noted as deciding nothing

From round 4's "Anything else I noticed":

- `c4_private.py` cannot see the private-names list's whole-word entries (it searches for the
  literal `word:` prefix). Nothing was done in this phase: the round-4 verifier's own script covered
  them and found nothing, and every push ran the wrapper's findings check (`FINDINGS: 0` on all 15).
  A script that misses a class of entries is noted as friction for the close-out.
- The act log's id scan was taken with a trailing word boundary, so it missed `E3` inside a file
  path in S0166's published evidence. An epic id in a path; the plan's rule names workstream and
  phase ids. Nothing was done.
- S0139's evidence quotes the CLI message without its last sentence; S0144's detail says "the single
  exit 0" where a second sits on a path `-CloseIssue` cannot reach. Put to the operator at the human
  gate, who approved the texts as written.
- S0169's "a verifier ... disclosed" read as an automated helper. Nothing was done.

Docs impact: none

Remaining phases: no phases remain

The next event is W93's close-out.
