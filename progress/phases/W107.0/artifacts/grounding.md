# W107.0 grounding

Taken 2026-12-26 on this machine, at commit `89995e2`, in step with `origin/main`, Claude Code 2.1.357.

Measured: the state, the sources and the dashboard as it stands, as listed below.

**State.** `keel-state.ps1 status` exits 0 and names W107.0 next; `order` prints W107, W94, W95 (waiting on
W94), W100. `keel-index.ps1` exits 0 (63 documents). `git ls-remote origin` shows `release` and `v0.104.0` at
`5149b5f` and `main` at `89995e2`.

**Nobody has used the dashboard to run a session.** `%USERPROFILE%\.keel\dashboard\` holds one entry, the folder
`sessions`, and no `settings.json`, which the server writes when a session starts or a choice is saved. The
same listing shows the folder that is there, so it does list what exists. This says nothing about
whether the page was opened to read, since reading leaves no such file.

**What a trial would run.** `claude plugin list` shows `keel-surfaces` 0.8.0, enabled and read from this repo's own
`plugins/` folder, not from a copy: a change made here reaches the operator's dashboard as soon as the server
is started again. E4 D13 asks for "an installed copy whose version is named".

**The four items, against the source.**

- *Project order.* `/api/overview` sends the projects in the order the server holds them (`KdOrder`), and both the
  menu and the home list draw them in that order (`renderMenu`, `renderHome`). No stored order was seen in the
  functions read.
- *Archive.* `keel-state.ps1 list` names 11 projects; 5 are marked `[PATH MISSING]`. Each has a row in the menu.
- *A session with no phase.* `Invoke-KrStart` needs a project and an item, writes the first message from the item,
  and refuses an item the project does not offer. It starts Claude in that project's own folder.
- *Colour schemes.* `app.css` names eight colours as custom properties at its top, and a search for colour values
  finds others written in place, such as `#6b21a8` and `#dbe8f6`. It has no `prefers-color-scheme` rule.

**The settings file** is written by the runner alone (`Save-KrSettings`) and holds the last choices, `denyServers`
and one line per session started.

**What the records say to weigh.** E4 D13, decided by the operator on 2026-12-23, puts the one trial after everything is
built. W106's close-out (section 9, 2026-12-26) asks this planning to weigh how much to build ahead of it,
since three workstreams now stand and none has been used by hand. E4 D15 holds two questions for the operator.

Not read: the rest of `app.js`, `app.css` and the suites, which the building phases read; the text of any
session; the downstream copy's source, which is not public; `DESIGN-CHARTER.md`, because this phase changes no
plugin file; whether GitHub's run for `5149b5f` passed, taken from W106's record.
