---
name: keel-dashboard
description: Starts keel's local dashboard - a page in the browser that lists every keel project on this machine and what needs the operator in each, with a page per project showing its Claude Code sessions by day, what each did and cost, what is next, every unfinished phase and the plan. Use when the operator asks to "open the dashboard" or "show keel in the browser". The page also starts Claude Code sessions - for what a project names as next, on the operator's own text, or to make a new keel project - and carries the conversation. Stopping the server ends the sessions it started, so it is started from a terminal. The server itself changes no project and no state: it writes only its own settings and one small record per session under .keel, with no text of a session. It listens on 127.0.0.1 only and gives project data only with a key made at each start. Windows only.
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

In `references/server-sessions.md`, read when asked about such a session. Stopping the server ends the sessions it started.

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

In `references/server-sessions.md`, read when asked about a session's record or its cost. A record
holds no text of a session. The script that keeps the records is
`${CLAUDE_PLUGIN_ROOT}/skills/keel-dashboard/wrappers/keel-sessions.ps1`.

## Must not

- **Edit what it shows by hand to change the page.** The page is a reading of the state tool; change
  the state through the wrapper, in the project's own session, and the page follows.
- **Share the address.** The key is the only thing between another program on this machine and the
  readings; it is made for the operator alone.
