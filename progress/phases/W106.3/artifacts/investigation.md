# W106.3 investigation

Positive control: named in each section, with what it printed and what a broken instrument would print.

Everything about Claude Code below was measured on version 2.1.357 with paid sessions on Haiku in a scratch project, about 0.0006 to 0.003 dollars
each. The scripts and their outputs are in `%USERPROFILE%\.keel\projects\keel\phases\W106.3\scratch\`, named in brackets. Runs whose output had not been kept were made again.

## 1. Which record a resumed session goes on from

Neither the last `last-prompt` record nor the last record of the file decides it alone. The rule that fits every case:

> N is the record the last `last-prompt` names (`leafUuid`); L is the last `user` or `assistant` record in the file. B is N, or, where N is no such record, the nearest one
> above it; where that is a tool's result, the call it answers; and where that is a tool call, the first record of the same response. If N is missing or not in the
> file, or L descends from B by `parentUuid`, the session goes on from L. Otherwise it goes on from N, and what follows N is not on its branch.

Method: copies of real transcripts, each edited in one way, resumed and asked for the words they had been given.

- Two branches made by two processes [`branch2.py`, `branch2.out`]: 10 copies, 10 as the rule says.
- Results of calls made side by side, which fork the file in ordinary sessions [`par2.py`, `par2-AB.out`, `par2-CD.out`, `par2-EF.out`]: 6 copies. With one result named and the conversation gone on
  through another, the session goes on from the end of the file and knows all of it. **The first form of this rule, without B, said the opposite**; a plan review found it.
- A conversation shortened just before the stop [`comp.py`, `comp.out`]: 2 copies. The session goes on from the record named before the shortening: only `parentUuid` counts, not the
  boundary's `logicalParentUuid`.
- W106.0's two transcripts: `p8-twice` goes on from 58 and `p3` from 149, as the rule says.
- Replayed at each of 24,823 points of 112 transcripts of this project, counts only [`rule.py`, `rule.out`]: the first form leaves the line the session itself went on with at 789 of them,
  the rule above at 16 (it counted a boundary's logical parent as a parent, which the third measurement then ruled out).

Control: pairs of copies differ only in the record named, and the answer changed with it (1 and 2, 3 and 4 in `branch2.out`). Had the question not reached the branch, each would have
given the same words or none.

A session killed while a permission waited fits too: `last-prompt` names a record before the request, and the request descends from it, so the
request is on the branch.

## 2. How a transcript ends

Taken from real sessions killed, or stopped, in each state [`tails.py`, `under.py`, `tail-*.out`, `under-*.out`]:

| State | End of the transcript |
|---|---|
| turn over | `assistant` text with `stop_reason` `end_turn` |
| pending permission | `assistant` `tool_use` with no result, and no `call-started` for it |
| pending question | the same, the tool being `AskUserQuestion`, its questions in the input |
| two tools, one waiting | `tool_use` Read, its result, then `tool_use` Write with no result; all of one message id |
| two Bash calls, the first running | both `tool_use` records with no result; one `call-started`, for the first, standing **before** them in the file. In 20 s no permission was asked for the second: they go one after another |
| Bash, PowerShell or an MCP tool under way | `tool_use` with no result and a `call-started` with its `toolUseId` |
| Grep, Glob, Read, WebSearch, a Bash command that only reads (`sleep 20` too) under way | `tool_use` with no result and **no** `call-started` |
| a subagent under way (`Agent`) | the same, no `call-started`; a permission its subagent waits on is not in this file |
| a slash command finished (`/compact`) | user records `<command-name>` and `<local-command-stdout>`, and no reply |
| a turn Claude Code ended with a message of its own, such as an error of the API | `assistant` of model `<synthetic>`, `stop_reason` `stop_sequence` or `end_turn` |
| interrupted turn | an error result, an attachment, then a user record `[Request interrupted by user for tool use]` or `[Request interrupted by user]` |

**A correction to the spec's fact**: `call-started` does not say of every tool that it ran. A read-only call cut short looks exactly like a pending
permission. So the first call without a result decides the text; with its `call-started`, or for `Agent`, which was never asked about, it reads as work;
any other reads as waiting on the operator. The wrong case is a read-only call cut short, and it errs towards looking at the session. `SKILL.md` says so.

`last-prompt` and `cost-state` records follow in each state and change nothing, since only `user`, `assistant` and `call-started` count.
Control: `call-started` was found in the runs with a Bash `ping`, and not in those with Grep, by the same search; a broken search finds it in neither.

## 3. What else a transcript holds

Over 40 transcripts of this project, shapes only, no text [`kinds.py`]: no record's parent stands after it; no sidechain record is in a main
file. Not part of what was said: `isMeta` and `isCompactSummary` records, thinking, attachments other than a queued prompt, task notifications (`promptSource`
`system`). A message typed while a turn runs is an `attachment` of type `queued_command` with `commandMode` `prompt`. Results of calls run side by side
fork: each hangs from its own `tool_use`, so they are gathered by tool id and put in file order. A shortened conversation has a
`compact_boundary` whose `logicalParentUuid` names what came before; in 29 of 40 such records of this project that record is not in the file, so what stands before the boundary in the file is taken. Resuming a session with an unanswered request writes, with the first new message, an
error result for it and an assistant record of model `<synthetic>` saying `No response requested.`; resuming and sending nothing adds no message.
Control for "none": the same script counts 40 files and every record type it met; had it parsed nothing both counts would be 0.

## 4. Images

Claude Code 2.1.357 takes an image as a content block of the user message and shrinks it itself [`big.py`, `big2.py`]. Accepted, each turn ending `success`:
one PNG of 11,065,717 bytes (stored as about 634 KB); one 9,000 px wide; 21 in one message; a GIF alone; messages of 12.8 MB, 21,361,272 and 22,392,488
bytes of images, in 2.2 to 3.4 s. Bytes that are no image are replaced by a text and the session goes on.
The limits are therefore not Claude Code's but this phase's: **20 images, 10 MiB each, 20 MiB a message**, all inside what was measured to work.
**Claude Code also writes each image to `%TEMP%\claude\<code>\<session id>\images\` and leaves it there** after the session.
Control: the answers named the colours; an image not received would have been answered as absent, as the one that was no image was.

## 5. The server's side

- `KeelHosted.Send` queues, so a large message does not hold the request loop while Claude Code reads it. Reading 28 MB of a body and parsing it does; C5's row measures it.
- The page's content policy allows images only from the server itself. A thumbnail drawn on a `<canvas>` from the pasted bytes needs no change to it, and leaves
  nothing in the browser's files, which is checked as W106.2 checked typed text.
- The transcript's folder is the project's path with every character outside `[A-Za-z0-9]` turned into `-` (`Get-KdHead`), cut at 200.
- A record of a finished `/clear`, of a session forked by hand, or of a format not met above is not known here; a line that does not parse, or of an unknown type, is passed over.

## 6. Nothing here is the operator's to decide

No recorded decision is contradicted. The corrected fact of section 2 is measured, is told at the human gate, and is logged with the other questions settled here.
