# W105.1 investigation

Taken 2026-12-24. Scripts named here are in the scratch folder `grounding.md` names.

## 1. What a real fork holds

A one-message session was started in an empty scratch folder, continued with `--resume <id>
--fork-session`, and then the original was continued too: three replies of one word, on Haiku, about
$0.04 by Claude Code's own figure. Key names, ids and times were then compared.

- **The fork's transcript holds the earlier response with the same message id, request id, record id and
  time.** Only `sessionId` is rewritten.
- **Nothing marks a copy.** No record of either file has a key containing "fork", and the fork does not
  name its parent. (Control: the same key search lists a key of every record when the pattern is empty;
  `derived-from` records exist in both files and name the process that started the session, not the
  parent.)
- So the two files start at the same time and at the same first record, and only the file's own creation
  time, and what an earlier run recorded, say which came first.

**What follows for D14.** To keep a copied response counted once after the first transcript is deleted,
the reader must remember which responses each session was given. The stored record therefore also holds
one short hash per response counted (12 hex characters of a SHA-256 over its two ids). They are left out
of what the reader prints. The hashes hold no text, but D15 does not name them, so they are shown at the
human gate.

A copied command was not run by the fork, so it is left out of the fork's commands, and a fork's dates,
modes, models, context and compactions are taken from what came after the copy. **Corrected after verify
round 1:** the copy ends at its last line, not its last response. The first version of the reader used the
last response, so a copy ending on a prompt with no response (an interrupted turn) gave the fork the first
session's start. The reader now also compares the ids of the prompts with the first session's transcript.
None of the 87 transcripts the verifier looked at ends that way.

## 2. Why Claude Code's own figure differs

`costgap.py` compares token counts by kind, `oddcost.py` the two sessions that were far off.

- **The two far off: the counter restarts when a session is opened again later.** Session `e402ecad`'s
  only cost record has a counter that started at 13:18 on 2026-12-11, eleven hours after the session's
  last message, and reads 0.00. Session `5d0361ca`'s last one started at 18:09 on 2026-12-23, after
  $0.99 of main-thread work the day before; the rest agrees as closely as the others do.
- **The few percent: requests Claude Code paid for whose response is in no transcript.** In every session
  where Claude Code's figure is above ours, it counts more cached input: 0.14 to 7.5 million tokens
  more, with few output tokens beside them, except where the session was compacted, which adds some 5,000
  to 10,000 output tokens a time (the summary), and in two sessions with no compaction (`6cca67a5`,
  `8590ac95`: 6,683 and 4,871 more output tokens), which is not explained. Where the two agree to the cent, the extra cached input is 0.
  Which feature sends the requests with almost no output is not known.
- **So our figure is what the recorded responses cost, a little under the whole.** On the 40 sessions
  whose counter did not restart the gap runs from $0.00 to $3.63.

## 3. How a command is recognised

The state tool prints one line per accepted change, beginning `KEEL: ` and naming the id. The reader
takes the id and gate from that line, and only where the command itself holds the verb with `-Phase`,
`-Ws` or `-Id`, so a log being printed is not a command. A literal id or gate in the command must equal
the line's; a variable takes what the line says. `-Path` must resolve to the project's folder, one below
it or a linked worktree of it; one that cannot be resolved is not counted.

## 4. Rates

The page gives fast-mode input and output prices and says the caching multipliers apply on top, so the
fast cache rates are computed from it. US-only inference, batch and any other service tier are left
without a rate and counted as unpriced: none has been seen in a transcript here.

Positive control: `cmds.py`'s verb-in-command test finds 310 of the 311 accepted `record-verdict` lines,
and its "absent" bucket is not empty (17 lines over all verbs), so both outcomes occur; `schema.py`'s
usage comparison was run over 20,715 records and would have counted a difference in any of four token
fields.

**Questions answered without the operator** are logged on the phase with `open-question`.
