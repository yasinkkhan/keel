Read when asked about a started session.

## Sessions the server starts

**On the page.** An unfinished item has **Start**, or **Continue** where work on it has begun, wherever the
server would start it, and the reason where it would not. The bar at the top holds the mode, model and
effort the next start uses; "my settings" leaves each to Claude Code's own settings. A press opens the
session in the side panel. Two more boxes start a session from the operator's own text, by **Start** or Enter:

- **Session with no phase**, on a project's page, sends the text and any pasted images as they are, in that
  project's folder. A concluded project has it too. Where the folder is missing, the project could
  not be read, or it shares its progress and lists this machine as no one's, the page gives that reason instead.
- **New project**, on the home page, starts a session that sets up a keel project: it asks what it needs to
  know and where the project is to go, and makes it there. The project is in the menu within a minute, with
  Start beside its next item. The session itself runs in an empty folder of its own and does none of the
  project's work. It asks before it reads some of keel's own files and before
  most commands, unless your settings or the mode allow them, so expect several permissions.

Under each box stand its sessions: the open ones, and the five newest that are over. In a session's panel:

- **Enter sends** what is typed and Shift+Enter starts a new line. A message sent while the session works is
  read when it gets to it. **Proceed with recommendation** sends those words, and is there only while the
  session waits for a reply.
- **A permission** shows what it is for, whole, with **Allow** and **Deny**. Deny refuses that one request; it
  does not steer the session, which may try another way. To steer it, press **Stop** and reply.
- **A question** has its choices and a box for one's own words; the reply box answers the first question that
  has no answer yet. Nothing is sent until every question has one.
- **Stop** ends the turn and the session goes on. **End** ends the session with no second question;
  one that does not stop by itself is ended after ten seconds.
  **Close**, or closing the page, ends nothing: the link beside its item, or under its box, opens the session again. Text typed and
  images pasted but not sent are lost when the page closes.
- **Paste an image** into the reply box, or a box that starts a session, with Ctrl+V. It is shown small above the
  box, with **Remove**. A message holds at most 20 images, each PNG, JPEG, GIF or WebP and at most 10 MB,
  20 MB together, and needs no text, except for a new project. When one is refused the page says why. While a question is open no image can be sent.
- **The cache line** says whether the next reply is probably cheap. The cache of a conversation lives one hour
  after its last response on a Claude subscription within its usage, and five minutes otherwise
  (https://code.claude.com/docs/en/prompt-caching, read 2026-12-25). The server reads from the responses
  which one was asked for; until a response says, the page takes five minutes and says so.
- **The cost** is the figure Claude Code reports, at list price.

And of every session:

- **What can start:** of a project's items, the phase, close-out or workstream to plan that it names as next, and a
  phase that is only later in the order or tied. Any other item is refused, with the reason. A session
  with no phase or for a new project starts no planned work, so none of those reasons holds it.
- **Where it runs:** in the project's folder, or in the empty folder made for it,
  `%USERPROFILE%\.keel\dashboard\new-project\<session id>\`. The page starts none in any other folder.
  The server deletes that folder only when the session could not start.
- **What it is told:** for an item the server writes the first message: `start phase <id>`,
  `resume <id>`, `close out <workstream>` or `plan <workstream>`, so that keel's gates run as in any session.
  With no phase it is the operator's text; for a new project that text after `Start a new keel project. What I
  want to get done: `. A text that is only one of the four messages of an item is refused in both boxes,
  because the item's own Start checks whether it may begin. Beside its first message each session is told
  that it runs in this page. One on an item or with no phase is told how the operator starts it again, and one for a
  new project that the operator goes on from the menu, with Start beside the project's next item.
- **A project that is already open** in a session, this server's or one in an editor or a terminal, starts
  another only after a warning that names it and a confirm. Two sessions in one folder can overwrite
  each other's files. A session that a running process holds is never opened a second time.
- **They end with the server.** Stopping it, or closing its terminal, ends every session it started, at
  once and in the middle of a turn. Work already in files stays, and see "After a stop" below.
- **They use the account Claude Code is signed in with**, and cost what any session costs.
- **The settings file**, `%USERPROFILE%\.keel\dashboard\settings.json`, holds the last mode, model and
  effort chosen, the order of the projects and the archived ones, and one line per session started: its id, project,
  item, which of the four messages, and the time. With no phase it has no item and the word `plain`; for a new
  project no project either, and the word `new`. It holds no text of a session, nor what started one. A file that cannot be read is left as it is, and nothing
  starts, and no project is moved or archived, until it is mended or removed.
- **To keep an MCP server out of these sessions**, for example a connector that hides a plugin's server of the
  same kind, add its name to that file by hand: `"denyServers": ["<name>"]`.
- **Claude Code keeps the images it is sent** in `%TEMP%\claude\<code>\<session id>\images\`, and leaves them
  there when the session ends.

**After a stop.** Once the server runs again, an item whose session stopped says what it was doing, and so does each
of the five newest under a box:

- **"stopped while waiting on you"**, with the first line of its last message, the question it asked or the
  tool it asked to use; or that its turn had been stopped;
- **"stopped mid-work"** where it was still working.

**Reopen** goes on with that session, under its own id, in the mode, model and effort the bar shows. Nothing is
sent to it: it waits for a reply. Its panel shows the earlier conversation before it is reopened and after.
Start or Continue stays beside it, for a new session instead. A session ended with **End** can be reopened in
the same way, from its panel. Where the project has another session open, the same warning comes first.

Where a session cannot be reopened, the reason stands there, such as another process holding it, its folder or its
transcript gone, or a transcript not of a session this server began. Only sessions in the settings file are looked at, and
beside an item stands only its newest one.

- **Known limit.** Claude Code does not record that a tool which only reads has begun, so a session cut off
  during such a call is said to have asked for that tool.

## The record of each session

Claude Code deletes a session's transcript after a while. A second script, `keel-sessions.ps1`, reads
the transcripts of one project's sessions and keeps a small record of each, which outlives the
transcript. **The server runs it by itself for every project that has a phase**, so a session is recorded when
the dashboard runs while its transcript is still there. To record without the dashboard, run it by
hand, in the project's folder:

```
$state = powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<path of keel-state.ps1>" status -Report | Out-String | ConvertFrom-Json
$phases = @($state.state.phases | ForEach-Object { $_.id }) -join ','
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<path of keel-sessions.ps1>" -Project $state.project -Root $state.root -Phases $phases
```

These lines are PowerShell; the script's path is in `SKILL.md`. `-Phases` must hold every phase of the project, delivered ones included:
cost is split by those ids, and a short list gives a wrong split. The script prints every record as
one JSON document; exit 2 names a bad argument, and nothing is written.

- **What a record holds:** the session's times and days, how it was started, the state-tool commands it ran
  that were accepted (verb, phase, gate, time), its models, modes and efforts, how much context it
  used, its tokens, and their cost at list price, split by phase and by main thread and subagents.
- **What it never holds:** any text of the session. No message, reply, title, command or result.
- **It also keeps**, and does not print, a short hash of the ids of each response it counted, so that a
  forked session's copied responses are never counted twice, and the name, size and time of each file it read,
  so that an unchanged session is not read again.
- **Where:** `%USERPROFILE%\.keel\dashboard\sessions\<project>\`, one file per session, on this machine
  only. The script never deletes one.
- **The rates** are in `prices.json` in this skill's folder, with their source and the date they were read.
  A response whose model, speed or prompt size has no rate there is counted as unpriced, by model, and
  adds nothing to the cost. When the rates change, each session whose transcript is still there is
  priced again; the others keep the cost and the date they had.

The cost is a little under Claude Code's own figure, which includes requests no transcript records.
The script's header lists what else it cannot see.
