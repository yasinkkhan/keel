---
name: keel-dashboard
description: Starts keel's read-only local dashboard - a page in the browser that lists every keel project on this machine and, on one home list, what needs the operator in each (warnings, overdue and chase lines, work not pushed, phases waiting at the human gate), with a page per project showing its plan as a tree that folds and as lanes, each phase's owner, gates, whom it waits on and the reasons it is or is not next, a link to each next item, and a phase's prompt and plan. Use when the operator asks to "open the dashboard", "show keel in the browser" or "see all my projects at once". READ-ONLY: the server reads only through keel-state.ps1, writes no file, and never starts or drives a session. It listens on 127.0.0.1 only and refuses every request without the key printed when it starts. Windows only.
---

# The dashboard

A local web page that shows, for every keel project on this machine, what the state tool reports:

- **the menu** - one row per project: its name and title, open or concluded, `[PATH MISSING]` when
  its folder is gone, a `quarantine` badge when that is on, how many entries need the operator, and
  when it was last read;
- **the home list** - every project's entries in one list, each as the state tool prints it, a
  not-pushed or not-pulled line with the time the remote was read, then each phase waiting at the
  human gate with its workstream's title and its scope;
- **a project's page**, opened from its name in the menu - its entries above its plan, who is next
  and each other person's next, the goals and the workstreams that claim them, the plan as a tree
  (each phase with its short name, stage, whom it waits on and when to check again, gate verdicts,
  owner and the reasons it is or is not next), the workstreams as lanes with an arrow for each
  declared need, and a side panel with a phase's scope, prompt and plan. A phase's address
  (`#p=<project>&ph=<phase>`) opens it directly.

## Working the page

- **Fold a heading.** Goals, each epic and each workstream with something under it fold and unfold
  by a click, or by Enter or Space; a folded one says how many lines it hides. Goals is folded at
  first, the rest open.
- **Follow a next item.** Each id under **Next** is a link: a phase's opens its side panel, a
  workstream's goes to its heading in the tree, unfolding what hides it.
- **Hide the menu** with **Hide projects**, and show it again with **Show projects**.
- **Widen the side panel** by dragging its left edge, between 360 px and 80% of the window. Esc or
  **Close** closes it.
- **The tints.** A delivered or handed-over phase line has a green tint, one under way (waiting
  included) a yellow one, a planned or abandoned one none. The stage is written on every line.


It reads a project again within seconds of a change to its state, reads each remote once a minute,
and reads every remote at once when the page's **Read remotes now** button is pressed. Every text is
shown as text, never as markup.

**The server writes nothing.** Not a state file, not a project file, not a log, not a cache. It never starts
a session, runs a phase or changes the state; to act on what it shows, open a session in the
project's folder.

**What the browser keeps.** The addresses it opens, in its history; and, in its local storage, the
page's own choices: whether the menu is shown, the side panel's width, and which headings are folded
in each project, under the project's name. A project with `quarantine` on, or whose setting cannot be
read, is named in its address by a code (`#p=q-<16 hex characters>`) that stays the same at every
start, and its folds last only until the page closes or is reloaded, so neither its history nor its
storage gains the name from the page's own links. An address typed with that project's name still
opens it, and that visit is in the history. Names already in a browser's history are not removed.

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

Run it in the background: the server runs until it is stopped, so a foreground call never returns.

## The address and its key

The first line the server prints is the address:

```
keel-dashboard: open http://127.0.0.1:47800/#k=<64 hex characters> (process <pid>; stop that process to stop the server)
```

Give the operator the whole address. The key after `#k=` is made fresh at each start, and the page
keeps it for that browser tab only; a request without it is refused. Without `-NoBrowser` the line
names the address without the key, because the browser was opened with it.

## Stop it

```
Stop-Process -Id <pid>
```

with the process id from the first line. If that line is lost, find the server by its command line:

```
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*keel-dashboard.ps1*' } | Select-Object ProcessId, CommandLine
```

Once it is stopped nothing listens on the port, and an open page shows the failed fetch in its
status line and keeps the last reading it had.

## Keep a record of each session

Claude Code deletes a session's transcript after a while. A second script, `keel-sessions.ps1`, reads
the transcripts of one project's sessions and keeps a small record of each, which outlives the
transcript. **The page does not show these records yet**, and nothing runs the script by itself: run
it by hand, in the project's folder, as often as transcripts would otherwise be lost.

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
  readings; it is printed for the operator alone.
