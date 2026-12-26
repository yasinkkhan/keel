# W106.3 plan

The checks are the spec's W106.3-C1 to C11; "D<n>" is a decision in its section 3; "section <n>" alone is the investigation's.

## Changes

### 1. `wrappers/keel-runner.ps1`

- **A transcript reader**, a C# class beside `KeelHosted`. One background thread reads all transcripts, one at a time; the request loop only
  looks at a file's size and time and takes the last finished result.
  - It keeps the offset after the last whole line. A file whose size and time are as at the last read is not opened. A grown one is read from
    the offset. One shorter than the offset, or whose first new line is no JSON, is read from its start.
  - It opens with sharing for reading, writing and deleting, so Claude Code is never in the way. It counts opens and bytes.
  - Of each record it keeps what the page will show and what the branch needs, never the line. A tool's input and result are cut at 8,000
    characters with the count left out, as for a live session; a message is never cut; of an image only the count is kept.
- **The branch**: the rule of section 1. On it, results are gathered by tool id and calls by message id, and all is put in file order.
- **What it was doing**: section 2, read on that branch. One text for each state:

  | End of the branch | Text |
  |---|---|
  | a finished reply | `stopped while waiting on you: "<first line, cut at 200>"` |
  | the first call without a result is `AskUserQuestion` | `stopped while waiting on you, for an answer: "<first question>"` |
  | that call has no `call-started` and is no subagent's | `stopped while waiting on you: it asked to use <tool>` |
  | the interrupt's own record | `stopped while waiting on you: its turn had been stopped` |
  | anything else | `stopped mid-work` |

- **What was said**, as events of the kinds a live session has: typed and queued messages, replies, tools, results, a shortened conversation,
  a slash command and its output. Left out: thinking, `isMeta`, the summary of a shortened conversation, task notifications and `No response requested.`
- **Which file**: `%USERPROFILE%\.claude\projects\<folder of the project's root>\<id>.jsonl`, for an id that is a UUID and stands in the settings file's list,
  and for no other. The folder's name comes from `Get-KdHead`; one cut at 200 characters is matched by its beginning.
- **`/api/overview` gains `stoppedSessions`**: for each unfinished item, its newest listed session, where that is not one this server runs or ran. Id, project, ref,
  item, start time and a mark that changes when there is something new to ask for. Nothing that was said (D12).
- **`/api/session/stopped`** `{ id }`, POST, behind the guard: the text above, whether it may be reopened, why not, and the counts of opens and bytes.
- **`/api/session/read`** answers for a listed session that does not run here too: status `stopped`, its conversation, the text, and `reopen` `{ can, kind, why }`. A session that
  ended while this server ran gets `reopen` as well. A new field `gen` says which list of events the numbers belong to; asked with another
  `gen`, the server sends from the first. A request without `gen` works as today.
- **`/api/session/resume`** is refused with 409 also when: the transcript is gone or cannot be read; its first typed record's `entrypoint` is not
  `sdk-cli`; its first message is not the one the settings line stands for; or it is still being read, which the request waits for up to 1.5 s. The refusals there today stay:
  not listed, held, folder missing, D2's warning. The same function decides what is offered and what is refused. A resumed session's events are the transcript's conversation, then
  `resumed`. The mode, model and effort are the bar's, as for Start.
- **Images**: `/api/session/reply` takes `images`, a list of `{ type, data }`: png, jpeg, gif or webp, at most 20, 10 MiB each, 20 MiB together, each checked for its count, type,
  base64 and first bytes; the text may then be empty and is still at most 1 MB. The route's cap becomes 28 MiB. Claude Code gets the images, then the text. The `sent` event holds
  the text and the number of images.

### 2. `wrappers/keel-dashboard.ps1`

- The loop looks at stopped sessions at most every 2 s; the overview gives `stoppedSessions`.
- A request's buffer is as large as the body it announces, not as the route's cap.
- The header: what it starts, writes and opens, the transcripts of its own sessions among them; the caps; that stopping it ends its sessions.

### 3. `web/app.js`, `web/app.css`

- **An item's box**: the stopped session's text, **Reopen** or the reason there is none, and **Open session**, beside Start or Continue. D2's warning, with **Reopen anyway**, stands in
  the box that was pressed.
- **The panel** of a stopped or ended session: its conversation, its text as the status, Reopen or the reason, the warning; the reply box off until it is reopened. When `gen` changes the
  log is built anew.
- **Images**: pasted into the reply box, shown small above it, each with **Remove**; drawn on a canvas from the pasted bytes, so that the page's content policy stays as it is. Limits as the server's, and a line says which image was refused and why. An image
  with a question open is not sent: the page says to answer first. A failed send keeps them. A sent message shows how many images it had.
- The comment at the top.

### 4. Suites

- **The stand-in** (`scripts/test-dashboard-runner.ps1`): writes a transcript in Claude Code's shape where a flag file says so, appends to it on `--resume`, makes
  another on `--fork-session`; takes a list of blocks as a message and answers with the count, sizes and a hash of the images.
- **Runner suite, a new part `stops`**: C1 over made-up transcripts of every state in section 2, each also with `last-prompt` and `cost-state` after it, and each with one more
  reply as its control; C2 with a copy of the server that adds `--fork-session` as its control; C3 five cases and each put right; C4 the conversation of a made-up transcript, equal to a list written by hand,
  with both kinds of branch; C5 bytes, order, limits, and the overview's time beside the largest message; C6 the marker in a terminal session's transcript, asked for by every route; C11 with 30 MB.
- **C6 by reading**: the verifier lists every call that opens a file. A suite row also takes them from the scripts by the parser and compares them with a list in the
  suite, so that a new one shows.
- **Page suite, a new part `-Only stop`** with a server, home, ports and fixtures of its own: the item's text and controls, Reopen from an item and from the panel, the warning, the reasons, the conversation and the
  markers, images pasted, removed, refused and sent, and that the closed browser's files hold no pasted image. Each `-case-` stands beside a `-control-`.
- **Rows changed**: `T4-control-a-session-of-the-last-server-said-gone` asks for an id that was never listed, since a listed one is now shown; `T11-case-quarantined-by-its-code` presses again until the
  project's page is there. In the runner suite the two rows that resume get a transcript, and those on the reply's cap get the new cap. Any other is named in the delivery record.
- **`-Live` rows**: one session held by two processes and one by three, the conversation shown against what the resumed session remembers; one killed while a permission waits, then
  reopened; two colours named from two images. They remove their sessions' empty folders under `%TEMP%\claude` by session id.

### 5. Text

- `SKILL.md`: the description, what the server starts, writes and opens, after a stop, Reopen, images and their limits, the known limit of section 2.
- `CHANGELOG.md` `## marketplace 0.104.0`: what this phase adds; the statements it makes untrue go. `README.md` and `ARCHITECTURE.html` rebuilt if they change. No version moves (D16).

### 6. Release, at the enact step

- One commit pushed to `main`; GitHub's suites run read until `success`; then `scripts/keel-release.ps1`, preview, `-Apply`: the tag `v0.104.0` and `release`.

## Order

1 and 2 with the stand-in and the part `stops`; then 3 with the part `stop`; then 5; then every free part, `-Live`, and the page suite against `cb83a29`.

## The charter's eleven questions

1. **A new thing?** Two routes' worth of answers (`/api/session/stopped`, and `read` for a stopped session) and one class. The session reader of the same plugin
   could not be used: it is another process, keeps no text by its contract, and works on whole files. No new file, dependency or setting.
2. **A duplicated fact?** The image limits stand in the page and in the server, each naming the other, as the panel's widths do; the server decides. Whether a session
   may be reopened is worked out in one function, for the offer and the refusal.
3. **Something fast cached in a file?** No. What is read is held in memory and goes with the server.
4. **A rule enforced only by prose?** No. That no other transcript is opened is held by the one function that makes the path, and by rows.
5. **Enforcement escalated without a cited failure?** None escalated.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** No: a reopened session goes on where it was, under the same skills. Nothing is sent to it on reopening.
8. **An unmeasured claim about live state?** What a stopped session was doing is read from its transcript; the one case the transcript does not settle is documented (section 2).
9. **A contract tightened?** `/api/session/resume` refuses more than it did, on a route not yet released.
10. **One project's signal taken as every project's?** The work comes from the epic and its spec.
11. **Solved elsewhere?** `claude --resume` lists sessions in a terminal, without knowing a keel project's items; editors' panels show images. Neither is on the page.

**How it could be wrong unseen:** an update of Claude Code that changes the transcript's shape. An unknown record is passed over, and a transcript that yields no first message is not offered for reopening.

## Review round 1

A fresh reader returned twelve findings. All are accepted. Where this section and the text above differ, this section holds.

1. **The branch rule was wrong for calls made side by side.** Measured again with paid copies; the rule of section 1 is replaced, and `stops` gets rows for it, with
   the old rule as a mutation. A `-Live` row makes such calls.
2. **A finished slash command** reads `stopped while waiting on you`. It is in C1's list.
3. **A reply** is a text whose `stop_reason` is there and is not `tool_use`, so Claude Code's own closing messages count. It is in C1's list.
4. **C1's transcripts** end with a `last-prompt` naming a record before the request, as the killed sessions had. One that names the last record is beside each.
5. **Images stay in `%TEMP%\claude`** after a session: `SKILL.md` says so, and the `-Live` rows remove the whole folder of each of their sessions, by its id.
6. **New page rows that would pass on the old page** are joined to something only the new one does: "no image sends none" and "none is kept by the browser" each need an image sent in the same step.
7. **The enact step**: everything under `progress/` is committed before the push; nothing is written in the project folder until `-Apply` has run; C10 is read then, before the records' commit.
8. **GitHub's time**: 103 of 150 minutes on the last run. The runner's new part runs beside the others there; the page's new part is kept under 5 minutes here, which three to one is 15 there.
   If the run is cancelled all the same, nothing is released: the workflow's limit is a change of its own, then a new push.
9. **A listed session another process holds** is not said to have stopped: the text is `open in an editor`, `in a terminal` or `in another program`, and there is no Reopen.
10. **`/api/session/stopped`** joins the list of routes the guard's rows walk, and that list is compared with the server's own.
11. **A body with no announced length** is read into a buffer of the cap, as today. A row sends one.
12. **The outputs** of the branch and image runs are kept beside their scripts, and the count is corrected to 10.
