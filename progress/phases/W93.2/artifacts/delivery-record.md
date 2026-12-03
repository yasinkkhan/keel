# Delivery record - W93.2 (the first 15 open signals judged and moved)

**Phase:** W93.2 · **Workstream:** W93 - open signals re-checked and the live ones re-filed ·
**Actor:** agent · **Delivered:** 2026-12-03

## What was delivered

The 15 open signals S0076 to S0138 were re-checked against keel at commit bf42249 and judged in
`record/W93/W93.2-judgement.md`: 14 live and re-filed in new words, 1 (S0137) REJECTED; none
PROMOTED or UNREPRODUCIBLE. At enact the project's name was allowed in reports from this machine,
each re-filing was filed (S0174 to S0187), previewed against the approved text, pushed to
`yasinkkhan/keel` as issues #9 to #22, and its old record resolved REFILED into it with its old issue
on `yasinkkhan/keel-records` closed; S0137 was resolved REJECTED and its issue #154 closed. The map
of old to new ids and issues is in `enact-record.md`.

Evidence: no repo is declared for this phase; the artifacts are `act-log.md`, the judgement
document, `enact-driver.ps1`, `enact-record.md` and the 14 `push-preview-S0174.txt` to
`push-preview-S0187.txt`, all in `progress/phases/W93.2/artifacts/` or `record/W93/`.

## How it went

- Operator answers: question 1 at investigate (2026-12-02 19:06 -05:00: S0084 re-filed, its record's
  sunset set aside; S0137 declined); question 2 after the plan gate (19:30: S0102, S0130, S0136
  re-filed narrowed - S0102's part later found to rest on a wrong reading, see below); the naming
  question at the human gate (2026-12-03 05:52: name allowed); approval (05:53: all 15 as written).
- Plan review: one round, 5 findings, all answered (iteration 1).
- Verify: round 1 FAIL, 5 findings (3 measured facts: S0110's grep matches line 74; S0136's loop
  lines; S0134's bytes read as characters; 2 unsourced lines in S0100 and S0084), repaired
  (iteration 2); round 2 FAIL, 1 finding (S0102 dated its template line from this repository's root
  commit; the line predates the signal), repaired (iteration 3, the last); round 3 INCONCLUSIVE, C1
  to C6 PASS, C7 to C9 post-enact by declaration.
- **S0102 correction.** Question 2 told the operator S0102 was partly fixed since keel 0.76.0. That
  came from `git log -S` in this repository, whose root commit ac343d1 imported the history; the
  frozen records repository dates the line to d3abb28, 2026-09-06, the day before the signal. S0102
  is fully live; it was re-filed under D7 stating its whole premise, and the operator was told at
  the human gate before approving.

## Post-enact checks

- **W93.2-C7** - PASS. `postenact.py` (output quoted in `enact-record.md`): for all 14 new issues on
  `yasinkkhan/keel`, the title equals `[signal:<kind>] <approved title>` and the body holds the
  approved detail and evidence, whitespace-flattened, and "filed from project `keel`"; for all 15
  old issues on `yasinkkhan/keel-records`, the last comment holds the approved resolution, and each
  REFILED one begins `Resolved as REFILED into <new id> (<new issue url>): `. The comparison is
  against the document's approved blocks, not the stored records. Each saved preview
  `push-preview-<id>.txt` printed "preview MATCHES ... FINDINGS: 0" before its push.
- **W93.2-C8** - PASS. The same run read 15 rows: each old record no longer OPEN (14 REFILED, 1
  REJECTED, as its row gave); each old issue CLOSED; each REFILED one names a new signal that is
  OPEN, project `keel`, phase W93.2, with an issue on `yasinkkhan/keel`; signals filed in W93.2: 14,
  none without an issue. `~/.keel/signals-target.txt` still reads `yasinkkhan/keel-records`.
- **W93.2-C9** - PASS. `enact-record.md` quotes the operator's naming answer with its time;
  `signals-name` prints `keel  proj-b2d2d609  name allowed since 2026-12-03T05:54:10`;
  `project-codes.json` holds `nameAllowed: true`, `allowedAt: 2026-12-03T05:54:10`, earlier than the
  `created` of every signal filed in W93.2 (`allowedAt<created=True` on all 14 rows).

## Items noted under the verify report's "Anything else I noticed" (round 3)

- S0102 cites SPEC_TEMPLATE "lines 136-137" where the quoted words sit on 137: left; the range holds
  the quote, and a repair would have needed a verify round past the cap. Published as written.
- S0100's evidence shows the handoff and STALE lines as one: left, for the same reason; neither line
  passes the filter, so the claim holds.
- S0119's "No repair has been designed." is not in its `Proposed lines:`: left; it matches the old
  record, which proposed none, and is no requirement, method, date or figure.
- S0137's "nothing runs there" is about practice; the frozen folder's settings would still run the
  hook if a session were opened there: left; the operator approved the text with this point shown.
- The departing rows cite their question by number, with the quote and time in "The operator's
  answers": no change; C3 passed on that layout.

Earlier rounds' notes were each answered by the repair that followed them (`act-log.md`).

Docs impact: none

Remaining phases: unchanged - W93.3 judges S0139 to S0173 the same way and then switches the
destination. It inherits the naming answer: reports from this machine now name the project `keel`.
