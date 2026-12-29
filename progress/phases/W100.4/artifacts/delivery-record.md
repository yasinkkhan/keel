# Delivery record - W100.4

**Phase:** W100.4, the planning and closing files, the templates and the descriptions rebuilt and released, of
workstream W100 (what every session carries, cut down). Actor agent. Delivered 2026-12-29.

**Evidence, repo keel:** commit `18ab80d`, "keel-workflow 0.95.0: the planning and close-out skills at two
thirds their size", 28 files, merged into `main` by `2fad9d7`, with the records commit `5f4687f` above it; all
on `origin`, released as tag `v0.107.0`. `git diff e939c97 18ab80d` is byte for byte
`progress/phases/W100.4/artifacts/changes-keel.patch` (`cmp` exited 0, 199,448 bytes), the patch the fourth
verify round read.

**What it produced:**

- The eight skill bodies a planning, closing or surface session loads, rebuilt to the layout: together 102,455
  bytes against 150,373 before. `keel-plan-workstream/SKILL.md` is 21,481 bytes against 43,405, and the four
  bodies a planning session loads total 92,668.
- Five new files under `references/`: `documentation.md` (project context), `server-sessions.md` (dashboard),
  and `amend.md`, `meeting.md` and `rationale.md` (workstream planning).
- Two shorter templates, `SPEC_TEMPLATE.md` (6,498 from 9,698) and `PHASE_PROMPT_TEMPLATE.md` (3,709 from
  5,523), and `FIXED_CHECKS_PLAN.md` with the block that answers S0179 (3,621 from 3,607).
- All eleven skill descriptions shortened: 7,154 bytes together against 11,083, under the limit of 7,388.
- Four text blocks answering S0176, S0177, S0180 and S0179, each as approved.
- Two files of the first build repaired under decision D20: nine lines of
  `keel-orchestrator/references/rationale.md` and one pointer in `shared-progress.md`; and one sentence of
  `## Step 9` of the close-out skill.
- `keel-workflow` 0.95.0, `keel-project` 0.5.0, `keel-surfaces` 0.10.0 and marketplace 0.107.0: the changelog
  entry, four manifests and both inventories.

**The operator's answers,** each to a question on that point:

1. At the investigate gate, 2026-12-28, "proceed with recommedation": decision D19, the close-out skill's
   budget raised to 25,700 bytes, since the sections the layout keeps are larger than the budget it gave.
2. At the plan gate, 2026-12-28, "proceed with recommendation": decision D20, both repairs outside the phase's
   stated scope go in.
3. After three failed verify rounds, 2026-12-28, "proceed with recommendation": the round limit raised by one
   for this phase, recorded with `lift-cap`.
4. At the human gate, 2026-12-28, "proceed with recommendatin": the build, the push, the tag and the five
   resolutions with their issue closes. One answer covering every act named; the enact record says so.
5. After two failed runs of GitHub's suites, "proceed with recommendation": a third run, and the release if
   it passed.

**The two checks declared `post-enact`:**

- **W100.4-C7:** answered, met. On 2026-12-29 `keel-state.ps1 signals` (exit 0), read by
  `verdicts.py S0176 S0177 S0179 S0180 S0202 S0175`, printed `final=PROMOTED` for each of the five and
  `without a final verdict: 0 of 6`. Control: the verifier's run of the same instrument before the acts
  printed `final=none` for the same five and `final=PROMOTED` for S0175, as S0175 prints now. The first run
  of this reading was made with no ids and printed `0 of 0`, which decides nothing and was run again. A
  second instrument: `gh issue view` printed `CLOSED` for issues 11, 12, 14, 15 and 37, each with the
  approved text whole in its last comment.
- **W100.4-C9:** answered, met. GitHub's suites run 52433302166 for commit
  `5f4687f851f2e033ad9be9c01693ae438e8a38a9` is `completed`, `success`, on its third attempt; `git ls-remote
  origin` shows `refs/heads/release` and `refs/tags/v0.107.0` at that commit. Before the release, `release`
  stood at `8b67998` and no `v0.107.0` existed. The first two attempts failed, as below.

**GitHub's suites failed twice before they passed.** Both failures were one case,
`C5-case-the-largest-holds-nothing-up` of `scripts/test-dashboard-runner.ps1`, which allows 2,000 ms and took
6,164 ms and then 2,723 ms on GitHub's machine; in the project folder the suite printed 149 cases and 0
failures. The build changes no script. The case measures elapsed time on a shared machine, so it can fail
with nothing wrong, and it held this release up twice. Recorded as friction for the close-out; nothing was
changed in this phase, which may not touch a script (decision D3).

**The routing probe,** check W100.4-C5: seven sessions, 1.3382287 US dollars against the limit of 2. The
three sessions on the rebuilt descriptions and the three on the released ones each called
`keel-workflow:using-keel` first. Three things a reader should know. A seventh session, under another model
on the released descriptions, called no skill at all for the bare request "plan this"; so the check says
nothing about that model, before or after this release. A cost cap is read between turns, so every session
ran past its cap (0.378 under a cap of 0.28). And one check session's stream ends before the skill's text
arrives, so for it the first call and the plugin paths of its first row are the evidence.

**How it went:** the plan review returned 6 findings in one round, two of them put to the operator (D20).
Verify ran four rounds against a limit of three, raised by one on the operator's words. Round 1 failed two
checks: one reader's answers gave 82 of its 88 items, repaired by a fresh reader and not by a change to the
build, and one changelog sentence was false. Rounds 2 and 3 each failed on one statement of the changelog
entry and on nothing else. Round 4 passed ten checks, with the two above declared `post-enact`. Across the
four rounds no skill file was found at fault; every failure after round 1 was prose in the changelog entry.

**Lines this phase wrote under checks in the spec,** shown to the operator at the human gate: one dated
SUPERSEDED line under W100.4-C10, whose listing names 24 paths where the check's control names fifteen.

**The enact gate's warning about the verify verdict:** the state tool printed that 28 paths had moved since
the verify verdict. They are the 28 files of the build arriving in the project folder by the merge, not a
repair: the `cmp` above shows the committed build is the patch that was verified.

**Helpers and their briefs:** nine helpers were started (one plan reviewer, the readers A, B, C and A2, four
verifiers), and for each the first tool call in its transcript was a Read of its brief: 9 of 9, read by tool
names only. Control: the same instrument given a wrong brief name printed NO and exited 1.

**Dispatches that named paths:** six closes named paths in the phase folder. The readers' closes named the
four answers files, each written by its own reader, and `probe-log.md`, `resolutions.md` and `plan.md`, which
the running session wrote while the readers were out. All are committed with the records and were shown at
the human gate. The plan reviewer's and the verifiers' closes named nothing.

**Items the verify reports noted as deciding nothing,** each answered:

1. Round 4: the changelog entry says a pointer in `shared-progress.md` named another file for "a section of
   its own", where the target is a bold list entry and the pointer stood across two lines. Not changed: the
   substance holds and no reader is sent anywhere wrong, and a change after the round would have needed a
   fifth. It is released as written.
2. Rounds 3 and 4: check W100.4-C8 as the spec words it ("Every figure") cannot fail on a false statement,
   and three rounds failed it on one. Nothing done to the check here; recorded as friction, since a check on
   a changelog entry should name its statements as well as its figures.
3. Rounds 2 to 4: one item of the 190 under W100.4-C3 rests on a follow-up reading of the lines before the
   first heading (Part 4 of `reader-a2-answers.md`), written by a session that knew which item was missing.
   Read to the letter the count is 189 of 190. Left as it is and shown at the human gate. The cause is in the
   layout record, which files a statement about entry points under a question that does not ask for it.
4. Round 4: whether each reader opened only the files its brief allowed was taken from the readers' own
   statements. Nothing done; the transcripts were read for the first tool call only.
5. Rounds 1 to 4, the five resolution texts: the unsourced sentences round 1 found were listed under
   `Proposed lines:` or removed before round 4, which found none missing. The S0202 text says its first half
   "is not answered and will not be" where decision D6 says "answered as not reachable". Shown at the human
   gate with the texts and published as approved.
6. Rounds 1 to 4: `pointers.py` and `quoted.py` decide no check; they printed MISSING=0, NOFILE=0 and GONE=0
   each round. Nothing to do.
7. Rounds 1 to 4: the 28 changed files are the 28 the plan names. Nothing to do.
8. Round 4: the long dash in the verify report stands only where the report's fixed shape has it. Nothing to
   do.
9. Rounds 1 and 2: the spec's W100.4-C1 gives `SPEC_TEMPLATE.md` as 9,696 bytes and the file was 9,698 at
   the base; the built file is 6,498, so the check is not moved. Nothing done.
10. Round 1: two map rows marked keep differ, each by an approved change (the D20 sentence and the S0179
    block). Nothing to do.
11. Round 1: two statements a shortened template no longer makes are each still made elsewhere (in `## Step
    3` of the skill body and in the two unchanged templates). Nothing done; neither is an item of the layout
    record.

**Known and left:** the build script's own defect, an edit entry silently passed over for some files, was
caught by reading the built file and repaired in scratch; the script is not a product file.

Docs impact: none

Remaining phases: unchanged

W100.5 remains and waits on workstream W110, whose planning phase is not yet run. No prompt is written for
it here unless the record gate's verdict says its needs are met.
