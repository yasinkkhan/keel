# W107.1 - plan

**Spec:** `plan/workstreams/W107_the-dashboards-last-items.md` section 5, phase W107.1. Its decisions D1 to D16 hold and are
cited, not repeated. **Grounding and probes:** `grounding.md`, `investigation.md` beside this file.

Paths below are under `plugins/keel-surfaces/skills/keel-dashboard/` unless they start with `scripts/` or name the root.

## Changes

### 1. `wrappers/keel-runner.ps1`

- **One new route, `/api/session/start-text`** (POST, behind the guard, cap 29360128 bytes as for a reply):
  `{ kind: "plain" | "new", project, text, images, confirm, mode, model, effort }`. `/api/session/start` goes on naming an item and
  never a text, at 4096 bytes. `plain` needs a project on the list, by its address; `new` takes none. Images follow the reply's
  limits in both boxes. `plain` needs a text or an image, `new` a text.
- **D7:** a typed text that is only one of the four forms is refused with 409 and kind `item-words`, by one pattern without regard
  to case: `^\s*(start\s+phase\s+W\d+\.\d+[a-z]?|resume\s+W\d+\.\d+[a-z]?|close\s+out\s+W\d+|plan\s+W\d+)\s*$` (written with `[0-9]`).
  Images beside such a text do not make it pass.
- **What is offered where:** one function gives `{ can, why }` for a project: `no-folder`, then `not-read`, then `no-person`. A concluded
  project is offered. The page shows it and the route refuses by it. The open-warning of D2 (W106) comes before a `plain` start;
  a `new` one has no project that could be open.
- **What is sent:** `plain`: the operator's text and images, unchanged. `new`: D6's words, then the text.
- **The folder of a `new` session**, `%USERPROFILE%\.keel\dashboard\new-project\<session id>\`, is made just before its process is started. When the start fails the folder is deleted if it is empty, and the settings line is taken back.
- **The added instruction** is built from a common part, W106's first sentences, and a last part per kind. For an item the whole
  stays byte for byte what it is. `plain`: to start again, press End on this session's panel and use the box on the project's page. `new`: the
  session runs in a folder of the dashboard's own, where nothing of the project is kept; the project goes in the folder the
  operator names; once it is made, tell the operator to open it from the dashboard's menu and press Start beside its next item, and
  do not do that work here. As today, it is not passed again on a reopen.
- **The settings line** (D8): `plain` `{ id, project, message: "plain", startedAt }`, `new` `{ id, message: "new", startedAt }`, no item key.
  v0.104.0 passes over both when it reads the file.
- **The transcript's folder** for a `new` line is worked out from the id, whose shape is checked first; a `plain` one's from its project.
- **Reopen:** as today, without the comparison with a first message. A `new` session whose folder is gone is refused.
- **Stopped sessions:** beside one per unfinished item, the five newest `plain` ones of each project and the five newest `new` ones (D9).
- **Order and archive** (D10, D11): the settings file gets `order` and `archived`, lists of project names, checked as `denyServers` is. Route **`/api/projects`** (POST, guard, cap 65536): one of
  `{ move, before }`, `{ move, after }`, `{ archive }`, `{ restore }`, each value a project's address. The server works out the whole order and saves it.
  A name no longer on the list stays where it is in the saved order. Settings that cannot be read: 409, nothing written.
- **The list is read again at once** when a turn of a `new` session ends or the session ends, so a new project shows without a reload.
- The header, which this makes false in three places.

### 2. `wrappers/keel-dashboard.ps1`

- The overview gives the projects in the effective order, each with `archived`; `listed`, whether the list has been read; the sessions' `kind`.
- A project's page data gets `box`, the offer above.
- A wish to read the list again that comes while it is being read is kept.
- The header: routes, caps, what is written (settings, D5's folders), what may start and where.

### 3. `web/app.js`, `web/index.html`, `web/app.css`

- **Menu:** each project has a grip and Archive (or Restore). The grip is a button: dragged with the pointer, a line showing where it would land, moved on release,
  Escape cancels; Up and Down move it one place. A redraw waits while a drag is on; focus is put back on the same project's control
  after one. Archived projects stand in a folded "Archived" part at the end. A refused move says so in a line of the menu.
- **Home list:** follows the order; an archived project's heading there carries "archived", so every entry under it stands under the label.
- **Project page:** a box "Session with no phase" with image paste, Start, the warning with "Start anyway", or the reason it is not offered. It is
  not redrawn while the page is, so text and caret stay. Below it the sessions with no phase: open ones and the five newest stopped, with what each was doing, Open session, and Reopen or the reason.
- **Home page:** "New project" opens the same box with one sentence on what keel is for; with no project on the list that box and sentence
  are all the page shows, open. New-project sessions stand below it, and a waiting one is in "Needs you".
- **Addresses:** a session may stand without a project, `#s=<id>`; the panel opens over the home page.
- **Schemes** (D12): five and "as this computer", a labelled select in the top bar, kept in the browser, applied before the page is drawn. Every
  colour is a custom property set by a scheme. The five `opacity` rules use a colour. Marks that say something get 3 to 1.
- The comment at the top of `app.js`.

### 4. Suites

- **Runner, a new part `texts`:** C3 (text and images unchanged, folder, mode, model, effort, warning, concluded, each refusal and it put right), C4 (each form in
  each box, four spellings, control with another word), C5 (reopen of both kinds, held, transcript gone, begun elsewhere, five of six, the marker), C2's and C1's server half (order, archive,
  restart, unreadable settings, a planted file found), C13 (the disk before and after with a planted file; every start's working folder), C14 (each kind's instruction, an item's equal to
  W106's).
- **Runner `-Live`, one session:** C6, with the session's `--max-budget-usd 0.50`, Haiku, on the operator's profile; clean-up by exact path and id, each checked to be what the row made before it is removed.
- **Page, a new part `-Only home`** with its own server, folder, browser and ports: C1 (drag, keys, reload, restart, a poll during the drag, focus, new project first, control), C2, C3's and C4's page half, C5's
  page half, C7 (with one project and with none), C8 (all five schemes over the home page, a project's page, the panel with a permission and a question; text on its real ground; the named marks; the choice over reload and restart; the browser's setting switched; the colour search over the
  three web files), each with its control.
- **Older rows changed** only where this phase makes them false: the runner's list of allowed writes and its list of process starts, and the page's row that every Start stands in an item's box. Each changed row is named in the delivery record.
- **S7's time** in the header of `scripts/test-dashboard.ps1`: 40 s.

### 5. Text and versions

- `SKILL.md` (description, menu, home list, what can start, what it is told, what is written, after a stop, what the browser keeps), `CHANGELOG.md` `## marketplace 0.105.0`,
  `plugins/keel-surfaces/.claude-plugin/plugin.json` 0.9.0, `.claude-plugin/marketplace.json` 0.105.0, `README.md` and `ARCHITECTURE.html` by `scripts/gen-suite-docs.ps1 -Write`.

### 6. Release, at the enact step, after the operator's approval

1. The phase's change and everything under `progress/` committed by path, pushed to `main`.
2. GitHub's suites run read until it ends. Not `success`: nothing is released.
3. `scripts/keel-release.ps1`, its preview read, then `-Apply`: tag `v0.105.0` and `release`. Nothing is written in the project folder between 1 and 3.
4. `git ls-remote origin` answers C12.

The recorded verb: `record-verdict -Phase W107.1 -Gate enact -Verdict DONE -Reversible partial -Observable yes`.

## Order

1 and 2 with the runner's part `texts`; 3 with the page's part `home`, palettes computed first; 4's `-Live`; 5; then all free parts at once where they do not share ports, the new parts against `v0.104.0`, and
the patch `changes-keel.patch`.

A half-made change is live for any dashboard started meanwhile, so the work is done in a clone in the session's scratch folder and copied into the repository once its parts pass there.

## How each check can fail

C1, C2, C5, C7 and C8 have the controls the spec names, and each is a row. Rows for C3 and C4 count the stand-in's starts, so a refusal that also starts one fails. C13's disk row lists
everything under the made-up user folder. C10 and C11 are read by the verifier against the code. C6 fails when any of the named files is missing, or anything but another plugin's own folder is in the session's folder. C12 is `post-enact`.

## GitHub's time

The last run took 90 of 150 minutes. Runner parts run side by side there; the page's part `home` is kept under 5 minutes here, which at W106.3's rate of three to one is 15 there. That rate is an estimate and the push
decides.

## The charter's eleven questions

1. **A new thing?** Two routes and two kinds of session, on the machinery that is there: one start function, one panel, one settings file. No new file, dependency or skill.
2. **A duplicated fact?** The order of the projects on the page is not the state tool's `order`, which is of work inside a project; nothing else holds it. Image limits stay as they were.
3. **Something fast cached?** No. Order and archive are choices, not cached readings.
4. **A rule held only by prose?** What a new-project session is told is prose to a model; that no project lands in its folder is not enforced. The live row measures it once.
5. **Enforcement escalated without a cited failure?** The refusal of item words (D7) is new with the box it guards; nothing existing is made stricter.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** A session with no phase could be told in other words to run one. It loads the same skills, whose gates hold. D7 catches the plain forms.
8. **An unmeasured claim about live state?** Contrast and time are measured by rows; GitHub's time is marked an estimate.
9. **A contract tightened?** No. An older dashboard passes over the new settings lines and keys.
10. **One project's signal as every project's?** No signal is behind this; the epic is.
11. **Solved elsewhere?** Reordering by pointer and keys, and schemes by custom properties, are the usual ways and are used as such, by hand because the page takes no library.

**How it could be wrong unseen:** a drag works in headless Edge by simulated pointer events and not under a hand. W107.2, regular use, is where that shows.

## Review round 1

A fresh reader returned seven findings, one of them on a measured fact (what the runner suite holds). All are accepted. Where this section and the text above differ, this
section holds.

1. **Rows changed in the runner suite, part `talk`:** the row that walks every route gets `/api/session/start-text` and `/api/projects`, its pattern a hyphen, and the cap of each route from one table. The new routes so go
   through every wrong way of the guard there, over-cap bodies included.
2. **There is no list of process starts today.** A new row takes from the scripts, by the parser, every call that starts a process or makes, moves or deletes a file or folder, and
   compares it with a list in the suite. The older row on calls that open files stays.
3. **C13's disk row** covers the made-up user folder and the projects' folders, over plain and new starts, refused ones, a reopen, a move and an archive.
4. **C8** also brings up and measures: chosen and lit cards and blocks, finished blocks, disabled buttons and boxes, the warning of an open project, a start error, a settings error, a refused move, the
   Archived part unfolded, a stopped session's text, an image under a box. The row fails when a named state is not on the page.
5. **The paid row** gets a part of its own, `-Live -Only project`: one session. The list it reads holds a small scratch project, which the server needs to start, and
   the project that is to be made, whose name is fixed before. `-Live` alone runs the older paid rows and this one. Both are run once at the end, since the function every start goes through changes; W106.3's paid run is what the older ones cost.
6. **Both suites' headers** are gone through whole: the count and names of the parts, what `-Live` makes, C6's sentence on where a control that names starting stands, S7's time.
7. **The refusal of D7** says where to press: open the project from the menu, and press Start or Continue beside the item. The same words hold in the New project box, which knows no project. C4's rows read them.

The close of the reviewer's dispatch named one path, this file: the working session wrote this section while the reviewer was still out.
