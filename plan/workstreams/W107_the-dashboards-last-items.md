# W107 - The dashboard's last items are built together, then the whole dashboard is used

**Status: PLANNED - no phase delivered yet.** · **Created:** 2026-12-26 · **Last updated:** 2026-12-26

**Parent:** E4 (`plan/epics/E4_local-web-dashboard.md`)
**Goals:** G1
**Repos:** keel (this repository's own top folder)
**Source:** epic E4's ledger row "The items the copy never built", its done-means for W107, D13, D15, D21 to D23
and the W107 rows of its section 9; planned at W107.0, whose `progress/phases/W107.0/artifacts/grounding.md`
and `investigation.md` hold the measurements and the questions put to the operator
**Related:** W104 (the server and page), W105 (the session records), W106 (the runner every session here uses)

<!-- keel:phases W107.1,W107.2 run=W107.1,W107.2 -->

---

## 1. The finding

Three workstreams of dashboard are released and no session was ever started from it by hand. Five things are still
missing: the operator cannot order the projects, put one away, start a session that belongs to no planned work,
start a new project, or choose how the page looks. A new project is where a newcomer begins: with
no project yet, keel's page has nothing to offer them.

**Measured 2026-12-26, at commit `89995e2`, Claude Code 2.1.357:**

- **No page session was started by hand here.** `ls -a` of `%USERPROFILE%\.keel\dashboard` printed one entry,
  `sessions`, and no `settings.json`, the file `Save-KrSettings` in `keel-runner.ps1` writes when a session starts
  or a choice is saved. Control: the same listing shows the folder that is there. The suite's paid runs started some
  and took the file away again, so the listing alone does not settle it; W106.3's delivery record says "Nobody has
  used the page by hand yet".
- **The order of the projects is the state tool's.** Read in `keel-dashboard.ps1`: `Use-KdList` sets `KdOrder` to
  the names as `list -Json` gives them, and `Get-KdOverviewJson` sends them in that order; in `app.js`, `renderMenu`
  and `renderHome` draw them as sent.
- **Five of the eleven projects have no folder.** `keel-state.ps1 list` printed 11 projects, 5 marked
  `[PATH MISSING]`.
- **A start needs an item.** Read in `keel-runner.ps1`: `Invoke-KrStart` takes a project and an item, asks
  `Get-KrStart` whether it may start, and writes the first message itself; `Get-KrReopen` compares a stopped
  session's first message with the one its item gives.
- **A folder's own commands run with no question asked.** `q1.py hook` (this phase's scratch) started Claude Code as
  the dashboard does in a folder made a moment before, whose `.claude\settings.json` holds a `SessionStart` hook: the
  hook ran and left its file. In a second new folder with no hook there was no such file. `claude --help` says the
  trust dialog is skipped with `-p`.
- **Keel's setup of a new project starts in a folder that holds no project.** `q1.py newproj sonnet` sent "Start a
  new keel project." with one goal, in an empty folder, everything it asked for denied: it loaded `using-keel`, went to
  `keel-plan-project`, asked its questions as text and made nothing. It asked permission for its first state-tool
  command and to read a skill file. It cost 0.17 dollars. Afterwards the folder held `.remember`, left by another
  plugin of the operator's, so a used folder is not an empty one. `keel-state.ps1 resolve`, run in
  `%USERPROFILE%\.keel\dashboard`, exits 91, so no project is found there.
- **With no project at all, `list` says so.** Under an empty user folder, `keel-state.ps1 list` printed
  "No keel projects yet." at exit 0.
- **Colours.** `app.css` holds eight colours as custom properties in its `:root`; a search of the rest for hex and
  `rgba` values printed 12, of six kinds, written in place. No rule names `prefers-color-scheme` (`grep` of the `web`
  folder exit 1; the same for `font-size` finds rules).
- **GitHub's run for the last release** took 1 h 30 min of the 150 minutes allowed: `gh run view 51953625898`
  printed `success`, created 13:21:08Z and updated 14:51:21Z.

**Not read:** the downstream copy's source, which is not public; whether keel's setup finishes, folder and all,
in a page session, which W107.1-C6 decides; how readable any colour pair is, which W107.1-C8 computes.

## 2. Scope decision - what this workstream does not repair

- **Starting Claude in any folder:** only a keel project's folder and the dashboard's own one for new projects
  (D3, D4). Decided by the operator.
- **Installing keel and starting the server without a terminal.** A newcomer still needs one for both. The
  session told the operator so with the New project design, before they approved it (`investigation.md`, Q3); it is in
  section 7.
- **Creating a project by a form.** Keel's own setup does it, in conversation (D4).
- **Repairs of what the use turns up.** Each becomes a signal, or work of its own.
- **What E4 section 2 leaves out:** budgets, caps, a pause control, comments on plan text, button-driven stages.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-26 | Everything is built first and used once, at the end: E4 D13's order stays. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-26, choosing option B in their own word ("B"). Recorded as E4 D21. Rejected: the trial first, which was recommended; reordering and hiding first, then the trial. Cost kept: a problem in the basic page surfaces after more stands on it. |
| **D2** | 2026-12-26 | One build phase holds all five items and the release, and the operator tests nothing until it is out. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-26, in their own words: "it's better to just build something more complete and then test it in regular use". Recorded as charter C6. That this makes one build phase, not two, is the planning session's reading. The suites and the fresh verifier are unchanged. |
| **D3** | 2026-12-26 | A session with no phase starts in the folder of a keel project on the page's list, and nowhere else. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-26, in their own words: "only my keel projects, proceed with recommendation". Recorded as E4 D22. Rejected: also folders listed by hand; any existing folder. The reason is section 1's hook: a folder's own commands run unasked. |
| **D4** | 2026-12-26 | The home page has a New project button. It starts a session in an empty folder of the dashboard's own, with what the operator typed, and keel's existing setup does the rest: it asks where the project goes, shows the folder, and makes it. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-26: they want "a button that can be used to create a new project instead of having to do it in the terminal", since keel should "become something others can use", and approved this design put to them ("Yep proceed with this plan"). Recorded as E4 D23. Rejected: no button; a parent folder written into the settings file by hand. |
| **D5** | 2026-12-26 | Each new-project session gets a folder of its own, `%USERPROFILE%\.keel\dashboard\new-project\<session id>\`, which the server makes and puts nothing in. Reopening one uses the same folder. | **Proposed by the planning session.** It amends E4 D11 and D17 on what the server writes, with D4. Rejected: one folder for all, since what one session leaves there, a hook or a `keel.json` among it, would act on the next. Cost kept: a small folder stays per session. |
| **D6** | 2026-12-26 | A session with no phase is sent the operator's own text. A new project's is sent `Start a new keel project. What I want to get done: ` and then the text. These are the first messages the page supplies; W106 D6 stands for every item. | **Proposed by the planning session.** The fixed words are those section 1's probe used. |
| **D7** | 2026-12-26 | A text that is only an item's start words (`start phase <phase>`, `resume <phase>`, a phase being any id the state tool gives, a hand-over's lettered one included, `close out W<n>`, `plan W<n>`), whatever its case and outer spaces, is refused in both boxes, pointing to that item's own control. | **Proposed by the planning session**, from E4 section 9. Sent as plain text it would go round the checks on what may start. |
| **D8** | 2026-12-26 | The settings file's line for such a session has no item, says `plain` or `new`, and holds none of the text. Reopening one is decided as W106 decides it, but for the comparison of the first message. | **Proposed by the planning session.** The id is one the server made, and storing the text or a mark of it would break "it holds no text of a session". |
| **D9** | 2026-12-26 | A project's page lists its sessions with no phase: those open, and the five newest stopped ones. New-project sessions are listed the same way on the home page. | **Proposed by the planning session.** W106 shows a stopped session beside its item, and these have none. |
| **D10** | 2026-12-26 | The order and the archived names are kept in the settings file, by the server. A project not yet in the order stands first. | **Proposed by the planning session.** The browser must not hold a quarantined project's name (W104), and the file already names projects. A new project is then seen at once. |
| **D11** | 2026-12-26 | Archiving moves a project into a folded "Archived" part at the end of the menu. Its entries stay on the home list, labelled "archived"; Restore puts it back. Nothing in the project changes. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, at W103.1's Q6, that it is page-only (E4 section 2). The label and the folded part are proposed by the planning session, from E4 section 9. |
| **D12** | 2026-12-26 | Five colour schemes, three dark and two light, and first "as this computer", which follows Windows between one of each. The choice is kept in the browser, like the menu's. The palettes are keel's own unless a borrowed one's licence allows it, with its notice. | **Proposed by the planning session**, from E4 section 9. |
| **D13** | 2026-12-26 | One release: `keel-surfaces` 0.9.0 and marketplace 0.105.0; no other plugin changes. | **Proposed by the planning session**, from E4 D7 and `CONTRIBUTING.md` "Versioning". |
| **D14** | 2026-12-26 | The paid rows keep W106 D15's bounds: the operator's own Windows profile, the Haiku model, 0.50 dollars a session. If a new project cannot be made within that, the phase stops and asks. | **Proposed by the planning session.** A scratch profile is not signed in and has no keel. |
| **D15** | 2026-12-26 | The use may run from this repository's own `plugins` folder, where the operator's Claude Code reads keel, as long as that folder equals the tag `v0.105.0` on each day of use. It amends E4 D13's "from an installed copy whose version is named". | **Proposed by the planning session**, and put to the operator by name at W107.0's human gate. The files are then the released ones, byte for byte. Rejected: a second, installed copy beside it, which would show also that installing works, at the cost of switching the operator's setup back and forth. |
| **D16** | 2026-12-26 | The use at the end is ordinary work, not a script: the operator works through the dashboard for at least two sittings on separate days, and what E4 D13 asks to be known is written down from that. | **Proposed by the planning session**, from D2 ("test it in regular use") and E4 D13. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W107.1** | The five items built and released together: projects ordered by grip or arrow keys, a page-only archive, a session with no phase in a project, a New project button that runs keel setup in a folder of the dashboard, and colour schemes; suite rows for each, a paid row that creates a scratch project from the button, the skill text and the release cut | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/`, the dashboard suites, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated, the tag `v0.105.0` and the `release` branch | push to `main`, the tag and `release`; read GitHub's suites run |
| **W107.2** | The whole dashboard in regular use: the operator does ordinary keel work through the released page on at least two separate days, starts a new project from the button, and has two sessions open in two projects at once; what was wrong, missing and right is recorded and each defect filed as a signal | self | - | - | `record/W107/W107.2-use.md` | none |

**Run order: W107.1, W107.2**, numeric order: the use is of what was built (D1).

The next runnable phase is **W107.1**.

## 5. Phases in detail

Every check below is unmeasured at W107.0, because the thing it checks is not built or has not happened. The
control each names is a suite row, a command or a reading the phase makes and reports with what it printed.

### Phase W107.1 - the five items, and the release

**Order.** Each project in the menu has a grip. It is dragged, or focused and moved with the Up and Down arrow keys,
and the home list follows. The menu is drawn again every few seconds, which must not drop a drag or the focus. **Archive.**
Each project has Archive, or Restore once archived (D11).

**A session with no phase.** A project's page has a box, with room for pasted images under W106's limits, and Start.
It uses the choices bar, the panel, permissions, questions, stop, end and reopen of W106, the warning of a project already
open included. It is offered wherever the project's folder is
there, a concluded project included, since it starts no planned work. In a project where this machine is registered as
no one it is not offered, and the page says why, as E4 D2 has it. W106's fixed instruction tells a session to send the operator to "Start or
Continue beside the item"; a session with no item is told where its own control stands instead.

**New project.** The home page has the button and its box; with no project on the list it is the main thing there, with
one sentence on what keel is for. The session runs under W106's rules at an address without a project. What it is
told beside that: that it runs in a folder of the dashboard's, where nothing of the project is kept; and
that once the project is made, the operator opens it from the menu and presses Start there. The menu shows the new
project without a reload. The phase sees whether keel's own files are asked about one by one in such a session, and
says what it did about it; it widens no permission without saying so at the human gate.

**Colour schemes** (D12). Every colour becomes a custom property.

**Also mended:** the header of `scripts/test-dashboard.ps1` says 20 s of S7 where it is 40 s (W106.3's record).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | projects ordered by grip or arrow keys | W107.1-C1 |
| R2 | the page-only archive | W107.1-C2 |
| R3 | a session with no phase in a project, with images, where the text above offers it | W107.1-C3, W107.1-C4 |
| R4 | such a session after a stop | W107.1-C5 |
| R5 | the New project button, and what it leads to | W107.1-C6, W107.1-C7 |
| R6 | colour schemes | W107.1-C8 |
| R7 | suite rows for each, and the paid row | W107.1-C6, W107.1-C9 |
| R8 | the skill text | W107.1-C10 |
| R9 | the release cut | W107.1-C11, W107.1-C12 |
| R10 | the suite header mended | W107.1-C9 |
| R11 | what the phase did about keel's own files being asked about | W107.1-C6 |
| R12 | what each kind of session is told | W107.1-C14 |

W107.1-C13 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W107.1-C1** - By a drag, and by arrow keys, a project moves in the menu and in the home list; the order survives a
  reload and a server restart, a redraw during the drag does not end it, focus stays on the moved grip, and a
  project not in the saved order stands first. Control: with no saved order the state tool's order shows. (from D10)
- **W107.1-C2** - An archived project leaves the menu's open part, is in the folded one, and keeps every entry on the
  home list, labelled "archived"; Restore undoes it; both survive a restart; no file in the project's folder or its
  state changes. Control: a project not archived carries no label, and a file planted in the folder is found.
  (from D11)
- **W107.1-C3** - The text typed and the images pasted reach the stand-in unchanged as its first message, in the
  project's own folder, with the chosen mode, model and effort; a project already open draws the warning first. It is
  offered in a concluded project. The server refuses a name not on its list, a missing folder, a project where this machine
  is no one's (E4 D2, with the reason on the page), an empty message, a body over its cap, and a request
  failing W106's guard, and starts nothing. Control: each put right starts. (from D3)
- **W107.1-C4** - In each box, each of D7's four forms, also in capitals, with spaces round it and with a lettered phase id, is refused by the
  server and nothing starts. Control: the same words with another word after them start. (from D7)
- **W107.1-C5** - A session with no phase, and a new-project one, is listed while open and after a restart says what it
  was doing and reopens in its own folder with its conversation; one that a live process holds, one whose transcript is
  gone and one begun in another program are each refused with the reason; of six stopped, the five newest are listed. Control: the settings file holds their ids and not a marker
  that was in their text. (from D8, D9)
- **W107.1-C6** - A `-Live` row sends the server what the button sends, under D14's bounds, answers keel's questions, names
  a scratch folder as the place, and ends with a project whose `keel.json` and `CHARTER.md` are in the folder that was asked for, that
  `list` names, and that the overview shows without a restart; its next item can be started. Nothing of the project is
  in the session's folder. The report says which of keel's own files were asked about and what the phase did about it.
  Control: before the answers are given, no such folder exists. What the row made is removed by exact path or id - the
  scratch project, its state under `.keel`, the session's folder, its transcript and its settings line - and the suite's
  own search for the project's name then finds nothing. (from D4, D14)
- **W107.1-C7** - On the page, the button starts a session in a new empty folder of D5, a second press in another, whose first message is
  D6's words and the text, at an address that names no project; a waiting one is on the home list and opens from it.
  With no project on the list the button and its sentence are what the home page shows. Control: with one project the
  home list stands there as before, and a file left in the first session's folder is not in the second's. (from D4, D5,
  D6)
- **W107.1-C8** - Each scheme gives every text at least 4.5 to 1 against what it stands on, and each mark that
  carries meaning by colour 3 to 1, computed by a suite row from the page's own computed styles; the choice survives
  a reload and a restart of the server; "as this computer" changes with the browser's own setting. A search finds no colour
  value outside the schemes. Control: a scheme with one text colour set to its background fails the row, and the
  search finds a colour planted in a rule. (from D12)
- **W107.1-C9** - The three free dashboard suites pass, and the header of `scripts/test-dashboard.ps1` gives S7's present
  time. Run against `v0.104.0`'s server and page, each new row fails, apart from controls, each named; and no older row
  fails, apart from rows this phase changed, each named. Control: the suites as `v0.104.0` left them pass on it.
- **W107.1-C10** - Every statement in `SKILL.md`, its description and the scripts' headers holds when re-taken, those on
  what the server writes, what a request may name and where a session may start among them. Control: at `v0.104.0`
  the runner's header says "A request names an item, never a text", which this phase makes false.
- **W107.1-C11** - `CHANGELOG.md`'s `## marketplace 0.105.0` entry matches what ships, each statement in it re-taken, and
  the manifests carry D13's versions. Control: the newest entry, read 2026-12-26, is `## marketplace 0.104.0`.
  (from D13)
- **W107.1-C12** - `git ls-remote origin` shows the tag `v0.105.0`, `release` and `main` at the release commit, and
  GitHub's suites run for it concluded `success` inside its 150 minutes. `post-enact`: they exist only after the push.
  Control: the same command, run 2026-12-26, shows `v0.104.0` and `release` at `5149b5f`. (from D13)
- **W107.1-C13** - Bounds the phase: beside what `v0.104.0` writes (its settings file, and the session reader's records under
  `.keel\dashboard\sessions`), the server writes D5's folders and nothing else; and it starts Claude Code only in a listed
  project's root, in a folder of D5, or, to read the model list and with no session, in the user folder as before. Decided
  by a suite row that compares the disk before and after, and by reading every place the server starts a process or
  writes. Control: a planted file is found. (from D3, D5)
- **W107.1-C14** - The added instruction a session gets, as the stand-in records it: a new-project session's says that it runs
  in the dashboard's folder, that nothing of the project is kept there, and that the operator then opens the project from
  the menu and presses Start; a session with no phase is not sent to a control beside an item. Control: a session on an
  item still gets W106's.

**Repos:** keel
**Due:** -
**Enact:** push to `main`, the tag `v0.105.0` and the `release` branch. **Reversible:** partial ·
**Observable:** yes
**Waiting risk:** none
**Risk:** medium - five items in one phase is a large change to verify at once; the operator chose fuller builds (D2).
**Out of scope for this phase:** section 2's items, and the use itself.

### Phase W107.2 - the whole dashboard in regular use

The operator does the keel work they would do anyway, through the dashboard at its released version, on at least
two separate days. The session of this phase gives the one command to start it, then writes down what they report.
It suggests no test list beyond the three things below that ordinary work might not reach. It also reads what the
machine itself can tell: the settings file's lines, and the session records.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | ordinary work on at least two separate days | W107.2-C1 |
| R2 | a new project started from the button | W107.2-C2 |
| R3 | two sessions open in two projects at once | W107.2-C2 |
| R4 | what was wrong, missing and right, recorded | W107.2-C3 |
| R5 | each defect filed as a signal | W107.2-C4 |

**Actor:** self - Yasin Khan

**Checks - each must be able to fail:**

- **W107.2-C1** - `record/W107/W107.2-use.md` names the version used and at least two dates; the settings file holds a page
  session started on each, or a transcript of one holds messages of that day; and on each `git diff --quiet v0.105.0 --
  plugins` exited 0 and `git status --short plugins` printed nothing. Control: a day with no use has none, and the first
  command against `v0.104.0` exits 1. (from E4 D13, D15, D16)
- **W107.2-C2** - The times of the messages in two page sessions' transcripts, of two projects, show each session with a
  message inside the same ten minutes, and the session records tie each to its own phase where it had one; and a session of kind `new` is in the settings file, with the project it made on `list`, or
  the record says why it made none. Control: the same reading of two sessions whose first and last times cross but which
  were not used together says no; if no such pair exists, a made-up one is read.
  (from E4 D13, E4 D23)
- **W107.2-C3** - The record says what the page showed wrong, missed and got right; how it looked at other widths and in a
  browser other than Edge; whether it followed changes fast enough on keel; whether a permission left for hours was
  still answered, if one was; and whether the dashboard is worth keeping. Each has an answer or "not met in use". Control: the
  operator reads the record and says it is what they meant. A human runs this. (from E4 D13)
- **W107.2-C4** - Every defect in the record has a signal id that `keel-state.ps1 signals` lists, or a line saying why none
  was filed. Control: an id not filed is not in that list.

**Repos:** -
**Due:** -
**Enact:** none.
**Waiting risk:** the operator, for as long as two days of ordinary work take to come round.
**Risk:** low - the page starts real sessions on real projects, under keel's own gates.
**Out of scope for this phase:** repairing what it finds.

### Delivery record - W107.0 (appended 2026-12-26, from `progress/phases/W107.0/artifacts/delivery-record.md`)

**Phase:** W107.0, planning workstream W107 (the dashboard's last items, then the whole dashboard in use), kind plan.
Delivered 2026-12-26.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W107_the-dashboards-last-items.md` (the spec), D21 to D24 in `plan/epics/E4_local-web-dashboard.md`, C6
in `CHARTER.md`, `plan/prompts/W107.1-prompt.md`, and the artifacts under `progress/phases/W107.0/artifacts/`. The commit
that carries them is pushed to `main` after this record is written; its hash is in the session's hand-back.

**What it produced:** a spec with two phases in numeric run order - W107.1, the five items built and released together as
marketplace 0.105.0, and W107.2, the operator's regular use of the whole dashboard - with 16 decisions and 18 checks.

**The operator's answers:** the trial stays last (E4 D21); a session with no phase starts only in a keel project (E4 D22);
the home page gets a New project button (E4 D23), which the session first advised against; keel is planned as fewer, fuller
builds (charter C6); and, at the human gate, the trial runs from this repository's own `plugins` folder (spec D15), which
is thereby decided by the operator and recorded as E4 D24.

**W107.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both ways.
`progress/phases/` holds W107.1 and W107.2 besides W107.0 and no other phase of W107, and section 4 lists those two. Each
stored scope equals its cell, and actor, run order and repo are as it says.

**Items the last verify report noted rather than failed**, both answered in W107.1's prompt and not in the spec, whose text
they do not contradict:

1. A project that is concluded and in which this machine is no one's: the second decides, so no session with no phase is
   offered there.
2. A project not read yet: the box is not offered until it is read, with that reason, as for every other start.

**How it went:** plan review round 1 returned 10 findings, all accepted. Verify round 1 failed on one contradiction with
E4 D2 outside the check rows, with C1 to C7 passed; round 2, by another fresh verifier, passed them all again. When the
first verifier's dispatch was closed, two paths had changed, `plan.md` and the spec: both were this session's own repairs,
begun after the verifier had reported.

**Measured on the way, for later work:** Claude Code started by a program runs a folder's own hook without asking; and
keel's setup of a new project begins in a folder with no project, asking permission for keel's own files there.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W107.1 (appended 2026-12-27, from `progress/phases/W107.1/artifacts/delivery-record.md`)

**Phase:** W107.1, the dashboard's five last items built and released together. Delivered 2026-12-27 as keel 0.105.0.

**Evidence, repo keel:** commits `ef049ac` and `6dc4208` on `main`, the second tagged `v0.105.0`, and `changes-keel.patch` beside this record, which holds
both and was taken before the second.

**What it produced:** projects are ordered by a grip or the arrow keys and archived on the page alone; a project's page starts a session
with no phase; the home page's New project button starts one that runs keel's setup in a folder of the dashboard's own; five colour schemes,
or the computer's. The skill text and the changelog's 0.105.0 entry describe what ships. Suites: the runner's part `texts` (33 rows) and,
under `-Live`, its part `project`; the page's part `home` (40 rows).

**W107.1-C12, declared `post-enact`: holds.** `git ls-remote origin` shows `main`, `release` and `v0.105.0` at
`6dc4208d428ccc8964efc1e9c19b31d0c7917346`, and `v0.104.0` still at `5149b5f`. GitHub's suites run 52061668854 for that commit concluded
`success` in 1 h 45 min of the 150 minutes allowed: sixteen suites, 0 failures, the page suite with 308 cases, the session reader's with 119
and the runner's with 149 among them. That is 15 minutes more than for 0.104.0, so 45 are left for what later work adds.

**Keel's own files, asked about in a session for a new project:** nothing was widened. The runs asked 5 to 13 permissions, with the Haiku
model; the operator was told so before the approval.

**Older rows this phase changed,** each named in `build-notes.md` with what it shows against `v0.104.0`: in the page suite
`C6-case-start-only-where-offered`, `S11-case-start-only-where-offered` and `T1-case-start-only-where-offered`, and the header's time for S7,
now 40 s; in the runner suite `C9-case-every-route-is-walked`, `C9-case-each-route-refused` and `C9-control-all-right-is-accepted`, the list
of allowed writes and process starts, and the paid row `C6-case-live-what-was-asked`, which names a request the suite refuses and no longer
fails on it.

**Items the verify reports of rounds 5 and 6 noted without deciding on them:**

1. The suite's own filter, `Test-DrMay`, refuses any command holding `push`, a harmless `Push-Location` included, so one paid run's project had no
   document index. Left: it is in the test alone, the project was made and startable, and an edit would have called for another verify round. That
   session also said an earlier try at the index had failed; the cause is not known. W107.2's prompt has the session look for the index in
   the project the operator makes.
2. The skill's description says a project's page "opens on its Claude Code sessions by day", though its entries and the new box stand above that
   list. Left: the skill's body gives the order rightly, and the phrase names the main list.
3. Windows' path limit is in the server too: from a user folder of 67 characters or more a new-project session's transcript is said to be gone
   while it is there. Left: under `C:\Users\` that takes a folder name of 58 characters, and a Windows account name has at most 20. For an item's
   session, or one with no phase, the limit comes where user folder and project folder together have 199 characters, as at `v0.104.0`.
4. The suite's comment says Windows takes 260 characters; that counts the closing null, so a path of 260 fails already. Left: the lengths
   it gives are right.
5. The runner suite's part `texts` reaches 250 characters on GitHub's runner, and would fail from a temporary folder of 44 characters, where the
   runner's has 39. Left: it passes there. A longer name in either suite's folders is to be counted first.

**Paths a helper's close named,** all written by the working session itself and all left in place, as the operator was told at the human gate: the plan
reviewer's, `plan.md`; the round 4 verifier's, `SKILL.md` and `changes-keel.patch`; the round 5
verifier's, `wrappers/keel-dashboard.ps1` and
`changes-keel.patch`, in a last wording change of that script's header made after the dispatch was opened and before the verifier was started.

**What later work should know:**

- Two older timing rows, `C11-case-overview-within-2-s-of-30-MB` and `C5-case-the-largest-holds-nothing-up`, failed once on a busy machine and
  passed alone.
- That a new-project session keeps the project out of its own folder is an instruction to a model, not a lock.
- The operator's dashboard and this repository's `plugins/` are the same files: nothing there may change while W107.2 is open.

**How it went:** plan review round 1 returned 7 findings, all accepted. Verify rounds 1 to 4 each failed on C10 alone, over sentences in the skill
text or a script's header, several of them older than this phase; no round found a fault in what the dashboard does. The cap was reached after round 3
and the operator allowed two more. Round 5 found no failing row, and the operator approved the release on 2026-12-26. GitHub's suites run
52041364434 for `ef049ac` then failed nine rows of the page suite, from one cause in the suite: a path too long for Windows on the runner alone.
The operator allowed one more round, and round 6, by a fresh verifier, reproduced the failure and passed the repair.

Docs impact: none

Remaining phases: unchanged

## 6. Out of scope

- The items section 2 names, each with where it went.

## 7. Open questions

- How a newcomer installs keel and starts the dashboard without a terminal: no workstream yet; the operator decides
  after W107.2.
- Whether a permission can wait for hours (from W106): W107.2-C3.

## 8. Process lessons

## 9. Was it worth it
