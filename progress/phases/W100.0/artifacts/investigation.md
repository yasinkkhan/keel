# W100.0 investigation

2026-12-27, at commit `acea803`. The one probe script is in this phase's machine-local scratch folder,
`%USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\gate_probe.py`. It prints counts and no transcript text.
No advisor was sent: each question below was a reading of a committed file or this one probe.

## What was measured

1. **A transcript can be split at the gates.** The ledger asks for a table of cost per gate, and nothing had shown
   that a session's transcript says where one gate ends. The probe read the six baseline transcripts and counted
   the shell commands that call `record-verdict` with `-Gate`, by gate. Every session holds at least one call for
   each of the eight gates, and every model response carries a `usage` record:

   | Session | Lines | Responses with usage | Verdict calls: ground, investigate, plan, implement, verify, human, enact, record |
   |---|---|---|---|
   | W96.0 | 1,306 | 204 | 1, 1, 1, 1, 2, 1, 1, 1 |
   | W98.1 | 2,195 | 356 | 1, 1, 1, 1, 6, 1, 1, 1 |
   | W104.3 | 3,021 | 493 | 1, 1, 1, 1, 2, 1, 1, 1 |
   | W108.1 | 841 | 106 | 1, 1, 1, 2, 2, 1, 1, 1 |
   | W104.5 | 1,386 | 160 | 1, 1, 1, 2, 1, 1, 1, 1 |
   | W105.1 | 1,054 | 141 | 1, 1, 1, 2, 1, 1, 1, 1 |

   No line failed to parse, and no call named a gate outside the eight.

2. **Where the 268 KB can come from.** A session in the baseline carries, on average, 218,840 bytes of skill bodies
   loaded, 96,100 carried across a compaction and 87,131 of state tool output (each of section 1's three figures
   over six). The state tool is rewritten by W110, whose ledger row gives it short output by default, so W100
   leaves its output alone. To reach 268,047 with the state tool's 87,131 unchanged, skill text must fall from
   314,940 a session to 180,916 or less: a cut of 43%.

3. **The measure has a hole that a split would fall through.** The ledger counts skill bodies and state tool
   output. A skill split into files that a session reads with the Read tool moves bytes out of "skill bodies" and
   into "file reads", which the ledger's measure does not count: the figure would fall and the context would not.
   The six sessions already read templates that way. So the measure needs a second form that also counts reads
   of the skills' own files (D1 of the plan).

4. **The sessions that prove the result come after W100's last build.** The ledger asks for three whole-phase
   sessions run after it ships. W100's own building sessions run before its last release, so the three are
   sessions of later work: W110's first phases, by the order. W111 needs both W100 and W110 already, so a last
   phase of W100 that waits for W110 delays nothing that was not waiting.

5. **Ten of the eleven reports ask for text to be added.** Only S0202 asks for less. Each of the ten names one or
   two files, and they fall on the two sides of the split the plan proposes: the files a phase session reads
   (S0174, S0181, S0182, S0190, S0207, S0209) and the files a planning session reads (S0176, S0177, S0179, S0180).

Positive control: for 1, the probe's pattern found 8 to 13 calls in every transcript; a pattern that could not
match would have printed eight zeros a session, and a transcript it could not read would have printed
`NO TRANSCRIPT` or a non-zero `unparsed`. For 2, the three figures are the ones `investigation.md` section 1 of
W109.1 commits, and their sum over six, 402,070, equals the ledger's baseline.

## Resolved without asking

- **Whether W100 needs open work first.** E5 D10 records that the operator was asked on 2026-12-27 and named none.
  Not asked again.
- **Whether the threshold changes.** It stays at the ledger's 268 KB. The second form of the measure (point 3) is a
  tightening, which the ledger allows this planning without the operator.
- **Whether W100 changes the state tool.** No: the ledger gives its output to W110, approved the same day.
- **How many building phases.** Two, along the line between the files a phase session reads and the files a
  planning or closing session reads, read from charter C6 (fewer, fuller builds) and from the size of the text:
  379,728 bytes of skills and templates is more than one session can rewrite and have verified.
- **The language of the measuring script.** Python, standard library only: E5 D3 plans the state tool in it, the
  script W109.1's advisor wrote is in it, and 3.14.0 is installed here.

## For the operator

Nothing at this gate. What the plan leaves for them is at the human gate: the spec as a whole, with its
proposals marked (the second measure, the last phase waiting for W110, the state tool left alone, and the layout
of the split being designed and put to them at the first phase).

## Added at the plan gate, after review round 1

The plan reviewer read the six sessions one by one in W109.1's `out.txt`, and this session re-took its sums from
the same file. Skill bodies loaded, carried, and both state tool rows, per session: W96.0 141,517 + 0 + 33,947 =
175,464; W98.1 141,427 + 0 + 43,215 = 184,642; W104.3 240,102 + 211,230 + 82,979 = 534,311; W108.1 179,947 + 0 +
132,186 = 312,133; W104.5 353,798 + 243,584 + 105,006 = 702,388; W105.1 256,249 + 121,785 + 125,451 = 503,485.
The six sum to 2,412,423, the baseline's total. W104.3 and W104.5 compacted twice, W105.1 once, the others not.
So the ledger's measure swings with compaction, two sessions are under 268,047 already, and the state tool's
share is 120,881 in the three sessions from 2026-12-22 on against 87,131 over all six. Point 2 above, which
argued from the mean, understates the cut the ledger's figure would need: about 53%, not 43%.

Five questions went to the operator at this gate, each with a recommendation, and the answer to all five was
"proceed with recommendations" (2026-12-27):

- **What counts as success.** Skill text alone, at half its baseline, each session compared with baseline
  sessions of its own kind; the 268 KB total reported beside it. Keeping 268 KB, and two thirds of the skill text
  alone, were offered. Recorded as E5 D12.
- **The last phase waits for W110**, amending E5 D10, which was shown. Recorded as E5 D13.
- **A declined report counts as resolved only when the operator declines it**, report by report.
- **The frozen private records are not read.** Charter C1 stands; the half of report S0202 that asks what the
  clean-up removed is answered as not reachable, by that decision.
- **The two builds are edited in a git worktree**, so the live skills move once, after approval.

Positive control for the added figures: the six per-session sums add up to the committed total, 2,412,423; a row
misread from `out.txt` would break the sum.
