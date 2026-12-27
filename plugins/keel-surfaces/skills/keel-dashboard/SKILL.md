---
name: keel-dashboard
description: Starts keel's local dashboard - a page in the browser that lists every keel project on this machine and, on one home list, what needs the operator in each (warnings, overdue lines, work not pushed, phases at the human gate), with a page per project that opens on its Claude Code sessions by day, what each did and cost at list price, then what is next and every unfinished phase in run order, and below that the plan as a tree and as lanes, and each phase's prompt and plan. Use when the operator asks to "open the dashboard", "show keel in the browser" or "see all my projects at once". The page also starts Claude Code sessions - for what a project names as next, on the operator's own text in a project, or to make a new keel project - and carries the conversation: replies with pasted images, permissions, questions, stop and end. The operator sets the order of the projects, archives those not in use and picks a colour scheme. Stopping the server ends the sessions it started, so it is started from a terminal; once started again, the page says what each was doing and reopens it. The server itself changes no project and no state: it writes its own settings file, makes an empty folder for each session that is to make a project, and opens the transcripts of the sessions it started, and the session reader it runs keeps one small record per session, all under .keel and with no text of a session. It listens on 127.0.0.1 only and gives project data only with a key made at each start. Windows only.
---

# The dashboard

A local web page that shows, for every keel project on this machine, what the state tool reports and
what its Claude Code sessions did and cost:

- **the menu** - one row per project: its name and title, open or concluded, `[PATH MISSING]` when
  its folder is gone, a `quarantine` badge when that is on, how many entries need the operator, and
  when it was last read, in the order the operator gave them, with the archived ones folded away at the end;
- **the New project button**, above the home list: see "Sessions the server starts" below. With no project
  on this machine it is what the home page shows;
- **the home list** - one list, project by project: each session of this dashboard that waits for the
  operator, then the project's entries as the state tool prints them, a not-pushed or not-pulled line with
  the time the remote was read, then each phase waiting at the human gate with its workstream's title and
  its scope. A session for a new project that waits comes first, and an archived project is labelled so;
- **a project's page**, opened from its name in the menu - its entries, a box to start a session with no
  phase, then one list: its sessions
  by day, a **Next** marker that names who is next and each other person's next, and every unfinished
  phase in run order. Below the list come the goals and the plan as a tree, folded at first (each
  phase with its short name, stage, whom it waits on and when to check again, gate verdicts, cost,
  owner and the reasons it is or is not next, and each workstream with its sessions), the workstreams
  as lanes with an arrow for each declared need, and a side panel with a phase's scope, prompt and
  plan. A phase's address (`#p=<project>&ph=<phase>`) opens it directly;
- **a session**, in the same side panel, at `#p=<project>&s=<session id>`, or at `#s=<session id>` where it is
  for a new project: see "Sessions the server starts" below.

## The list of sessions

- **A card** is a session that moved a phase: that recorded a gate or changed a stage, a wait, an
  iteration, a cap or an owner. It gives the session's times, each phase it moved with a dot per gate
  it recorded, what it sent out or set up next, its mode, models and effort, the context it used and
  its cost; **Details** gives its responses and tokens. A session that moved no phase is one line.
- **A dot has the colour of the verdict** the state tool holds for that gate, where this session was
  the last to record it: green for done, passed or approved, red for failed, rejected or blocked, gray
  for not applicable, deferred or inconclusive. The faintest dot is a gate recorded here whose verdict now
  is not from this session. A dot's tooltip says which it is.
- **A finished phase that no session here worked on** is a line on the day of its last verdict, one
  abandoned before it started a line above the marker, and its cost reads "cost not known".
- **Every cost is at list price**, not the amount billed. The note above the list gives the total, how
  much of it belongs to no phase, and the rates' source and date. A response that has no rate is
  counted beside the cost, by model. Only this machine's sessions are counted.
- **A session goes to the phase it moved next**: a response's cost is counted to the first phase the
  session moved at or after it, so what a session did after its last command belongs to no phase
  until it moves one.

## Working the page

- **Fold a heading.** The tree, Goals, each epic, each workstream with something under it and each
  workstream's sessions fold and unfold by a click, or by Enter or Space. A folded one says how many
  goals, epics, workstreams and phases it hides, and a workstream's sessions how many sessions; the
  line of sessions under a workstream is not in its count. The tree, Goals and the sessions are folded
  at first, the rest open.
- **Choose a phase in the lanes** by its **sessions** button or a click on its block: the sessions that
  moved it are marked and the first is brought into view. Choose a session by **Mark in the lanes** or a
  click on its card, and its phases' blocks are marked. The same again clears it.
- **Follow a next item.** Each id under **Next** is a link: a phase's opens its side panel, a
  workstream's goes to its heading in the tree, unfolding the tree and what hides it.
- **Order the projects.** Drag one by the grip left of its name, or focus the grip and press Up or Down. The
  home list follows. A project the order does not hold yet, such as a new one, stands first.
- **Archive a project** with **Archive**: it moves to the folded **Archived** part at the end of the menu.
  **Restore** puts it back. It is a choice of this page alone, and nothing in the project changes; its
  entries stay on the home list, labelled "archived".
- **Choose the colours** at the top: "as this computer", which follows Windows between light and dark, or
  Light, Paper, Dark, Midnight or Forest.
- **Hide the menu** with **Hide projects**, and show it again with **Show projects**.
- **Widen the side panel** by dragging its left edge, between 360 px and 80% of the window. Esc or
  **Close** closes it.
- **The tints.** In the tree and after the marker, the line of a delivered or handed-over phase has a
  green tint, one under way (waiting included) a yellow one, a planned or abandoned one none. The stage
  is written on every such line too.

It reads a project again within seconds of a change to its state, reads each remote once a minute,
and reads every remote at once when the page's **Read remotes now** button is pressed. It reads a
project's sessions once after it starts, and then at most once a minute and only when a transcript
changed in the project's own transcript folders or in one whose name begins as theirs do. The first
reading of a project can take a minute. Every text is shown as text, never as HTML,
and what a session says with its headings, lists and code laid out.

**The server writes one file**, its settings (see "Sessions the server starts"), and makes one empty folder for
each session that is to make a new project: no state file, no project file, no log, no cache. **It opens the transcripts of the sessions it started** and of no
other, to say what a stopped one was doing and to show its conversation; what it reads there is kept in
memory only. The session reader it runs writes its records, and only those; see
"The record of each session" below. The server never changes a project's state itself; a session it starts
does, through keel's gates.

**What the browser keeps.** The addresses it opens, in its history; and, in its local storage, the
page's own choices: whether the menu is shown, the side panel's width, the colour scheme, and which
headings are folded in each project, under the project's name. The order of the projects and the archive
are not kept there but in the server's settings file. An address names a session by its id; nothing a session said
and nothing typed or pasted to one is in an address or kept by the browser. A project with `quarantine` on, or whose setting cannot be
read, is named in its address by a code (`#p=q-<16 hex characters>`) that stays the same at every
start, and its folds last only until the page closes or is reloaded, so neither its history nor its
storage gains the name from the page's own links. An address typed with that project's name still
opens it, and that visit is in the history. Names already in a browser's history are not removed.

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

## Start it

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-dashboard/wrappers/keel-dashboard.ps1" -StateTool "<path of keel-state.ps1>" -NoBrowser
```

- `-StateTool` is the path of the `keel-state.ps1` this session already calls (the wrapper path
  `keel-orchestrator` gives). Without it the server looks for the state tool beside its own plugin in
  a keel clone, and exits 2 naming `-StateTool` when it is not there.
- `-NoBrowser` prints the address instead of opening it. Leave it out when the operator is at this
  machine and wants the page opened in their default browser.
- `-Port <n>` picks another port; the default is 47800. Exit 3 means the port could not be used:
  another program holds it, or a dashboard is already running there.
- `-Claude <path>` names the `claude.exe` to start sessions with. Without it the server takes the first
  one on the `PATH`, then `.local\bin\claude.exe` in the user folder.

**Where to run it.** For a server that is to start sessions, give the operator the command, with its paths
filled in, to run in a terminal of their own: one started from a Claude Code session can end when that
session does, and its sessions with it. To read the page alone, run it from here in the background; it runs
until it is stopped, so a foreground call never returns.

## The address and its key

The first line the server prints is the address:

```
keel-dashboard: open http://127.0.0.1:47800/#k=<64 hex characters> (process <pid>; stop that process to stop the server)
```

Give the operator the whole address. The key after `#k=` is made fresh at each start, and the page
keeps it for that browser tab only. Without it the page opens but shows no project, since every request for
data is refused. Without `-NoBrowser` the line names the address without the key, because the browser was
opened with it.

## Stop it

```
Stop-Process -Id <pid>
```

with the process id from the first line. **This ends every session the server started.** If that line is lost, find the server by its command line:

```
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*keel-dashboard.ps1*' } | Select-Object ProcessId, CommandLine
```

Once it is stopped nothing listens on the port, and an open page shows the failed fetch in its
status line and keeps the last reading it had.

## The record of each session

Claude Code deletes a session's transcript after a while. A second script, `keel-sessions.ps1`, reads
the transcripts of one project's sessions and keeps a small record of each, which outlives the
transcript. **The server runs it by itself for every project that has a phase**, so a session is recorded when
the dashboard runs while its transcript is still there. To record without the dashboard, run it by
hand, in the project's folder:

```
$state = powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<path of keel-state.ps1>" status -Report | Out-String | ConvertFrom-Json
$phases = @($state.state.phases | ForEach-Object { $_.id }) -join ','
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-dashboard/wrappers/keel-sessions.ps1" -Project $state.project -Root $state.root -Phases $phases
```

These lines are PowerShell. `-Phases` must hold every phase of the project, delivered ones included:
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
- **The rates** are in `prices.json` beside this file, with their source and the date they were read.
  A response whose model, speed or prompt size has no rate there is counted as unpriced, by model, and
  adds nothing to the cost. When the rates change, each session whose transcript is still there is
  priced again; the others keep the cost and the date they had.

The cost is a little under Claude Code's own figure, which includes requests no transcript records.
The script's header lists what else it cannot see.

## Must not

- **Edit what it shows by hand to change the page.** The page is a reading of the state tool; change
  the state through the wrapper, in the project's own session, and the page follows.
- **Share the address.** The key is the only thing between another program on this machine and the
  readings; it is made for the operator alone.
