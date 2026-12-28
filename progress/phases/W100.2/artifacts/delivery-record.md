# Delivery record - W100.2

**Phase:** W100.2, the map and the layout, of workstream W100 (what every session carries, cut down). Actor
agent. Delivered 2026-12-28.

**Evidence, repo keel:** commit `358f064` on `main`, "W100.2: the section map and the layout of the split, with
the operator's five decisions", 48 files, pushed; before the push `git ls-remote origin refs/heads/main`
answered `67b97daa1d76654328583defb8581fd6b7bab062`, the push exited 0, and after it the same command answered
`358f064abeb9ee91b9b8b98848c535ba797a5c6c`, equal to `git rev-parse HEAD`. The phase declares no repo for a
patch: its output is a record, named in `progress/phases/W100.2/artifacts/act-log.md`.

**What it produced:**

- `record/W100/W100.2-layout.md`, 236,711 bytes, in five sections and an appendix: the section map (24 files,
  261 rows over 237 headings; keep 168, shorten 77, move 14, merge 2, drop 0); the question lists (54
  questions, 349 items, 30 of them marked with the file they are found in after the layout); the layout (38
  files, 14 of them new, each with a byte cap, and what each of seven kinds of session loads); the eleven
  reports, each with its file and drafted text; what a phase writes; and seven trial rewordings.
- In the spec, decision row D12, two SUPERSEDED lines under checks W100.2-C3 and W100.2-C8, and decision rows
  D13 to D17.
- Nothing under `plugins/` or `scripts/`.

**The figures later phases stand on** (all in the record):

- The three bodies a delivery phase loads: 145,072 bytes today, 81,512 after the moves, 72,500 at the caps,
  against the ceiling of 72,536. The four a planning phase loads: 188,477, 111,375, 94,200, against 94,238.
- The caps of the three bodies W100.3 rebuilds: `using-keel/SKILL.md` 4,700, `keel-orchestrator/SKILL.md`
  36,000, `keel-run-phase/SKILL.md` 31,800. After the moves they stand at 5,234, 41,306 and 34,972, so the
  build owes 534, 5,306 and 3,172 bytes of rewording. `keel-plan-workstream/SKILL.md`, W100.4's, owes 8,163
  of 29,863, the largest share.
- Seven trial rewordings took their sections from 44,512 bytes to 26,614, 40% less, with no rule removed.
  Whether that rate holds for sections not tried is unmeasured.
- The layout does not show decision D1 met. Over the three baseline sessions that did not compact, the files
  each took in come to 238,811 bytes on average today, 122,598 after the moves and 106,183 at the caps,
  against 91,602. D1 is measured at W100.5.
- A helper's start: 130,372 bytes today for the one-line probe; the layout's figure is 60,000 with keel's own
  agent definition, unmeasured until W100.3 creates it.

**The operator's answers,** at the human gate, 2026-12-28, each in the words "proceed with recommendation" to a
question put on that point alone, and each now a decision row of the spec:

- D13: the layout as a whole is approved, with the one rule it removes (that every phase reads the actor
  recipe file).
- D14: the two ceilings are kept as caps the builds must meet; a build that cannot bring a file under its cap
  without removing a rule stops at the first such file, names the rule, and returns to the operator.
- D15: a helper reads its own brief.
- D16: keel ships its own helper agent definition, created and measured in W100.3.
- D17: all eleven reports are answered as drafted; none is declined.

Earlier, at the plan gate on 2026-12-27, D12: the ceilings are counted over the skill bodies each figure was
derived from.

**W100.2-C8, the form that could only be run after the commit:** answered. `git diff --name-only 67b97da HEAD
-- plugins scripts` printed nothing. Positive control: the same command over `record` printed
`record/W100/W100.2-layout.md`.

**How it went:** the plan review returned 15 findings and then 9, and the layout was redone on measured
paragraph sizes after the first. Verify ran seven rounds. Rounds 1 to 6 each passed all eight checks and failed
on statements of the record outside them: 1, 1, 1, 1, 3 and 3 findings, none in a figure of the layout, some in
text an earlier repair had written. The operator lifted the round cap three times, by 1, 2 and 2 rounds (cap 8),
and on 2026-12-28 decided that round 7 be a closed round, in which only the eight checks, the SUPERSEDED lines
and the lines changed since round 6 could fail it. Round 7 passed. The repairs between rounds swept, with
helpers, every item of section 2 against the section it names, the prose of the other sections, and the 79
shortened and merged rows against their items. One dispatch close ("sweep C") named a path written while the
helper was out, `record/W100/W100.2-layout.md`: this session wrote it.

**Items the round 7 verify report noted rather than failed,** each answered. Nothing the verifier read was
changed after its pass.

1. The verifier's brief said section 5 has 66 sizes; the verifier counted 67 stated sizes over 63 distinct
   files, all correct. Not changed: the record states no such count; the 66 was the brief's and an earlier
   round's way of counting. W100.3's prompt gives no count of them.
2. The item under the Signals heading of `keel-orchestrator/SKILL.md` says "the state file outranks the
   conversation", where the paragraph says "the state file is right"; the words "outranks the conversation"
   stand before the file's first heading. Not changed: the sense is the same. W100.3's prompt tells the build
   that an item of section 2 is matched by sense, and by a search only where it quotes.
3. The record writes 39,093 where `record/W100/W100.1-before.md` writes `39093`. Not changed; the figure is
   right.

Round 6's report also listed, as not deciding: that the seven trial blocks in the appendix each measure one
byte less than the size stated for the trial file, which fits a final newline the block does not carry
(not opened by the verifier, and not re-measured here); and
that its reading of items against rows was complete for the phase session's files and sampled for the rest.
The sweep of all 79 shortened and merged rows before round 6 covered the rest.

**For W100.3 to re-take, not inherit:** the spec's check W100.3-C5 speaks of nine cited headings, eight in
`keel-orchestrator/SKILL.md` and one in `keel-run-phase/SKILL.md`; section 3.4 of the record lists ten. Which
is right is a fact for that phase's ground gate. The spec's "100 headings" in the nine files (W100.3-C3) is
likewise re-taken there from the map.

Docs impact: none

Remaining phases: unchanged

A note that does not change their scope: D16 adds one file to W100.3's build that lies outside the three skill
folders its check W100.3-C2 lists, `plugins/keel-workflow/agents/keel-helper.md`; no check of that phase
refuses it, and its prompt carries the decision.
