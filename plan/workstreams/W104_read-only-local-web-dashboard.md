# W104 - A read-only local web dashboard of every project's plan and what needs attention, read through the state tool

**Status: DELIVERED 2026-12-24 - closed out; W104.0 to W104.3 and W104.5 delivered, W104.4 abandoned.** · **Created:** 2026-12-09 · **Last updated:** 2026-12-24

**Parent:** E4 (`plan/epics/E4_local-web-dashboard.md`)
**Goals:** G1, G7
**Repos:** keel (this repository's own top folder)
**Source:** epic E4's ledger row "Read-only dashboard" and its done-means for W104; planned at W104.0,
whose `progress/phases/W104.0/artifacts/grounding.md` and `investigation.md` hold the measurements
**Related:** W105 and W106 need W104 (the server and page they extend); W107 needs W106; S0218
(issue 52, the verb list never names `status -Json`) is folded into W104.1 (D5)

<!-- keel:phases W104.1,W104.2,W104.3,W104.4 run=W104.1,W104.2,W104.3,W104.4 -->
<!-- keel:phases W104.1,W104.2,W104.3,W104.5 run=W104.1,W104.2,W104.3,W104.5 - amended 2026-12-23 by re-plan W108.1 (D15, D16); the line above is the plan as first written -->

---

## 1. The finding

Epic E4 decided that keel gets a local web page showing every project's plan and one list of what
needs the operator, everything read through the state tool (E4 D1), with this workstream as the first,
read-only build. What the state tool, this machine and the repository offer for that today was
re-measured at W104.0. Other projects are numbered, not named: several names are on this machine's
private-names list. "Wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`.

**Measured 2026-12-09, at keel commit `9410ff1`:**

- **`status -Json` prints stored state, nothing computed.** The `status` arm's line `if ($Json) {
  $state | ConvertTo-Json -Depth 14; exit 0 }` comes before every computed line (wrapper, `'status'
  {` arm, read with `sed -n`), so it carries no next item, hold, warning or reason.
- **`status -Report` does not exist.** `keel-state.ps1 status -Report` exits 1 printing `A parameter
  cannot be found that matches parameter name 'Report'.`
- **What needs the operator is decided and printed in one step.** `grep -n -o -E -- '-Act\b'
  keel-state.ps1 | cut -d: -f1 | sort -u | wc -l` prints 55; three are comments (lines 146, 305,
  6551) and `uniq -c` shows one line, 4906, holding two, so 52 code lines make 53 `Say -Act` calls. A
  fresh advisor at W104.0 grouped them into 37 kinds and found the arm interleaved: for example the
  unclaimed goals are counted and printed on consecutive lines, and `Write-OrderWarnings` computes
  orphaned phases and prints them inside itself (the advisor's notes:
  `%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\advisor1-notes.md`, re-taken counts in
  `investigation.md` section 1). No call can carry a kind today: `Say`'s parameter block reads
  `param([string]$Message, [switch]$Act)` (`sed -n 309,311p`), with no third parameter.
- **Holds are kept, but not per phase.** The same advisor, by function: `Get-HeldPhases`,
  `Get-WsNeedHeld`, `Get-ReplanHolds`, `Get-ReplanLater`, `Get-SpMergeProblems` and `Get-OrderWalk`
  return tables the arm keeps in variables; the combined hold table stores workstream-need and re-plan
  entries as empty arrays, the walk's held and waiting flags are for the whole walk, and phases left
  out as another person's are dropped with no reason. `grep -n -E "^function
  (Get-SpMergeProblems|Get-HeldPhases|Get-ReplanHolds|Get-WsNeedHeld|Get-OrderWalk)\b"` prints lines
  1535, 3521, 3697, 3852 and 4014, one per name.
- **Only the remote reading needs the network.** `grep -n ls-remote keel-state.ps1` prints 17 lines:
  comments, strings and one call, `Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'ls-remote',
  'origin', $upRef)` at line 4709 in `Get-UnpushedReading`; `grep -n Invoke-Native | grep -c
  ls-remote` prints 1. The wrapper's own comment at the line reading "An AST parse of this whole file
  finds EIGHT" (line 4938, read with `sed -n`) lists the eight process calls that leave the machine:
  the `gh` calls of `signals-push`, `adopt-signal`, `signals-relink` and `resolve-signal -CloseIssue`,
  the `gh repo view` in `Get-DestinationVisibility`, and the `git ls-remote` in `Get-UnpushedReading`,
  the only one it names as reached from `status`.
- **`list` has no data form.** `keel-state.ps1 list -Json` (exit 0) prints the same text table as
  `list`: 11 projects, 5 `[PATH MISSING]`, keel's row reading "shared: its progress is in its repo".
- **The verb list never names `-Json`.** `keel-state.ps1` with no arguments (exit 0, 117 lines, saved
  to scratch `verbs.txt`): `grep -i json` over it, 0 lines; `grep -o -i -E` for `status -Json`,
  `status -Report` and `list -Json`, 0 each; the control, the same grep for `status -Actionable`, 1.
- **Cost of asking the wrapper.** `ground-probe.ps1` (scratch, output `ground-out.txt`), over the 6
  folders under `%USERPROFILE%\Projects` holding a `keel.json`: `status -Json` exit 0 each, 0.90 to
  1.18 s on the five one-person projects (0 to 126 phases) and 4.33 s on keel (34 phases);
  `status -Actionable` 1.12 to 3.28 s on the one-person projects and 9.59 s on keel.
  `time-probe.ps1` (scratch, output `time-out.txt`), three runs in keel: plain `status` 9.05, 8.67 and
  8.64 s; `status -Json` 4.13, 4.36 and 4.39 s; `git ls-remote origin refs/heads/main` alone 0.56,
  0.49 and 0.52 s. So on keel the remote reading is about half a second of `status`, and about 4 s
  goes to the computed lines `status -Json` skips.
- **A non-admin 5.1 process can serve on loopback.** Same probe, `IsInRole(Administrator)` False:
  `HttpListener` on `http://127.0.0.1:47811/` started and answered a `WebClient` request with `pong`.
- **Headless Edge can be driven with no library.** `edge-probe.ps1` (scratch, output `edge-out.txt`):
  `msedge.exe --headless=new` with a scratch profile served `/json/version` after 1.39 s
  (Edg/158.0.4370.61); `PUT /json/new` opened a tab; `Runtime.evaluate` of `1+2` over
  `System.Net.WebSockets.ClientWebSocket` returned `"value":3`; stopping the 15 processes holding the
  scratch profile by id left 0. `msedge.exe` is under `C:\Program Files (x86)\` and not under
  `C:\Program Files\`.
- **Where it ships.** `ls -a plugins/keel-surfaces` prints `.claude-plugin` and `skills`;
  `ls -R plugins/keel-surfaces/skills` prints `keel-documents` and `keel-tracker`, each holding only
  `SKILL.md`, so no script and no web file; `.claude-plugin/plugin.json` reads version 0.4.0.
  `keel-workflow` 0.92.0 and marketplace 0.100.0 (`grep '"version"'` over the manifests);
  `CHANGELOG.md` newest heading `## marketplace 0.100.0 - 2026-12-09`.
- **Line endings.** `git check-attr eol -- x.js x.css` prints `unspecified` for both and `lf` for
  `x.html`; `git ls-files '*.js' '*.css' | wc -l` prints 0. In a scratch repo with this repo's
  `.gitattributes` and `core.autocrlf` true, a CRLF `.js` and `.css` were stored with 0 CRLF pairs
  (`git cat-file -p :a.js | xxd -p | tr -d '\n' | grep -o 0d0a | wc -l`, the same for `:a.css`), the
  working copies keeping 2 (`a.js`) and 1 (`a.css`).
- **A project can have nothing to report.** The `status` arm exits early at
  `if ($phases.Count -eq 0 -and -not $stOrdered) { Say '  No phases declared yet.'; ...; exit 0 }`
  (wrapper line 6641), and `ground-out.txt` shows a project on this machine with 0 phases.
- **The wrapper alone builds where a project's files are.** `Get-StatePath` (line 788) builds the
  machine-local state file's path, `%USERPROFILE%\.keel\projects\<slug>\state.json`, with no branch
  on the storage shape; `Get-PhaseDir` (line 791) branches on `Test-SharedProgress` (line 890) and
  builds a phase's folder for each shape, under `progress\phases\<id>\artifacts\` from
  `Get-ProgressDir` (line 891) in a shared project and as
  `%USERPROFILE%\.keel\projects\<slug>\phases\<id>\` otherwise (`$ProjectsHome`, line 167). `status -Json` in keel (exit 0, re-taken 2026-12-10 at the same commit, frozen in scratch
  `status-json-2026-12-10.txt`, since every later verify verdict of PASS or INCONCLUSIVE adds to it)
  prints the project's `root` (line 4) and relative paths of artifacts: `grep -o -E
  'progress/phases/[^/"]+/artifacts/' | sort -u | wc -l` prints 28 folders: 27 on lines outside the
  text of recorded questions, answers and notes (the path lists of recorded verify bindings; the same
  count after `grep -v -E '"(answer|question|detail|text|note)"'` prints 27) and one (`W1.1`) inside
  the text of a recorded answer; W104.0's own folder is not among them though it held artifacts. The
  same file's 6 occurrences of `state.json` (`grep -o`) are all free text, none a path field: 2 in
  recorded questions (lines 548 and 3913), 2 in recorded answers (lines 549 and 2679) and 2 in one
  friction note's `detail` (line 2272). So it names no state file, and no folder for a phase with no recorded verify binding,
  which includes every phase not yet past its verify gate; `list`'s text table names none of these.
- **Suites.** `ls scripts/test-*.ps1 | wc -l` prints 13; `scripts/check-suite-docs.ps1`'s help names
  "the thirteen suites"; `.github/workflows/suites.yml` runs on `windows-latest` with
  `timeout-minutes: 150`.

**Not read:**

- Whether GitHub's `windows-latest` image has `msedge.exe` at the path above: W104.2 learns it from
  GitHub's suites run after its push (W104.2-C10, post-enact).
- How long a `status -Report` takes: it does not exist yet. From the timings above it should cost
  about what plain `status` costs less its half-second remote reading, about 8 s on keel and 1 to 3 s
  on the one-person projects; unmeasured until W104.1 builds it and times it (W104.1-C11).
- Whether Edge keeps a copy of a response sent with `Cache-Control: no-store`, and how long a change
  takes to reach the page end to end: the epic's two open questions for W104, answered by W104.2's
  checks C6 and C7.
- Claude Code transcripts and session flags: W105 and W106 read them.

## 2. Scope decision - what this workstream does not repair

- **No session control.** No Start, Resume, Stop or answer button: that is W106. A shared project's
  phase owned by someone else shows "owned by <name>" (E4 D2), and nothing shows Start.
- **No story and no cost**: W105. **No project order, archive, colour schemes or session without a
  phase**: W107.
- **No change to what the state tool decides.** `status`, `status -Actionable` and `list` print
  exactly what they print today; W104.1 adds data forms beside them and changes no text.
- **No pin for `.js` or `.css`** (D6).
- **The server writes nothing in W104.** Folding state is kept by the browser; the settings file E4
  D11 allows is not needed until a later workstream.
- **S0217** (issue 51, a planning template's checks) touches nothing W104 builds and is not folded.
- **Unverified here:** that the page renders well at every width and in browsers other than Edge. The
  suite drives Edge only; W104.4's real use is where other looks would be noticed.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-09 | Four phases, run in order: W104.1 the state tool's data forms; W104.2 the server, its guard, the menu, the home list and the browser suite; W104.3 the project page (tree, lanes, side panel) and the release; W104.4 real use. | **Proposed by the planning session.** E4's done-means for W104 names these four parts; the data forms come first because the page reads nothing else (E4 D1), and the release comes once, at the last build phase (D7). Rejected: one build phase, which would put the wrapper change, a server, a page and a new suite in one review. |
| **D2** | 2026-12-09 | `status -Report` prints, as one JSON document, every line `status -Actionable` would print, each with a kind and the ids it names, and for every unfinished phase the reasons it is or is not named next, with the next item, `others` and `unowned` as `status` names them. Each actionable entry is captured at the `Say -Act` call that prints the text, so the text and the data come from one place. The report also carries the stored state `status -Json` prints, so the page makes one call per change, and the paths the page needs, built by the wrapper's own path functions: the file or folder whose write time marks a change (a one-person project's `state.json`, a shared project's `progress\` folder) and each phase's folder of artifacts. A project with no phases still gets a report. | **Proposed by the planning session**, from E4 D1 and D4, and charter P10: the storage layout keeps one home, the wrapper, rather than a second copy in the server. The arm decides and prints in one step (section 1), so capturing at the call is the only way to keep one home per rule (charter P10) rather than re-deriving the lines. Rejected: changing `status -Json`'s output, which prints stored state and is read as such. |
| **D3** | 2026-12-09 | `status -Report` leaves the remote reading out unless `-Remote` is passed, and says which it did. | **Proposed by the planning session**, from E4 D4 (the two GitHub readings at most once a minute and on a button). The remote reading is the one network call (`git ls-remote`, about 0.5 s on keel by section 1); leaving it out keeps the network off every change the page reads. |
| **D4** | 2026-12-09 | `list -Json` prints, per known project, its name, root, whether the root exists, whether it shares its progress, whether it is concluded, whether quarantine is on, and the phase counts `list` already prints. | **Proposed by the planning session**, from E4 D1 and D3 (the menu and the quarantine badge read through the state tool). |
| **D5** | 2026-12-09 | S0218 is folded into W104.1: the verb list names `status -Json`, `status -Report [-Remote]` and `list -Json`. | **Proposed by the planning session**, following the operator's standing preference that a related one-line defect is fixed in the workstream that touches it. W104.1 changes the same verb list. |
| **D6** | 2026-12-09 | `.js` and `.css` get no line-ending pin in `.gitattributes`. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A put to them at W104.0's investigate gate ("A, proceed with recommendation"; the question as put is in `progress/phases/W104.0/artifacts/investigation.md`, "Questions put to the operator"). `* text=auto` already stores them LF (section 1); charter P13 climbs enforcement only on a cited failure. Rejected: B, a pin like `*.html`'s. |
| **D7** | 2026-12-09 | One release for the workstream, cut at W104.3's enact: `keel-workflow` 0.93.0 (minor: new switches widen `status` and `list`), `keel-surfaces` 0.5.0 (minor: a new skill), marketplace 0.101.0. W104.1 and W104.2 bump their plugin's manifests and the marketplace once, folded per `CONTRIBUTING.md` "Fold, don't stack", and push to `main` with no tag. | **Proposed by the planning session**, from E4 D7 (each build workstream ships as its own release) and `CONTRIBUTING.md` "Versioning". |
| **D8** | 2026-12-09 | The dashboard is `plugins/keel-surfaces/skills/keel-dashboard/`: `SKILL.md` (how a session starts and stops it), `wrappers/keel-dashboard.ps1` (the server, Windows PowerShell 5.1, ASCII) and `web/` (plain HTML, CSS and JavaScript, no library, no build step). | **Proposed by the planning session**, from E4 D5 (a third skill in keel-surfaces) and the layout the other skills with scripts use (`keel-orchestrator/wrappers/`, `keel-project-context/wrappers/`). |
| **D9** | 2026-12-09 | A fourteenth suite, `scripts/test-dashboard.ps1`, starts the server under a scratch `USERPROFILE` holding fixture projects and drives headless Edge in a new tab over the DevTools protocol with `ClientWebSocket`; it is run by a section of its own in `scripts/check-suite-docs.ps1`. It passes locally before W104.2's verify, and on GitHub's runner before W104.3 starts: W104.2's delivery record answers the GitHub run, and a failed run is repaired by a phase registered then, which W104.3 needs. A row found flaky is repaired only once its failure rate is measured before and after the repair. | **Proposed by the planning session**, from E4 D9, E4 D10's lessons (no raw sockets; a new headless tab, not the first; a flaky row repaired only on a failure rate measured before and after; the server stopped by its process) and the edge probe (section 1). The GitHub run exists only after the push, so it cannot hold W104.2's own delivery. |
| **D10** | 2026-12-09 | Gate status, holds, next items and what needs the operator come to the page only from `status -Report` (which carries the stored state) and `list -Json`. The page reads documents (a phase's prompt and plan) from disk, read-only, at paths those outputs name: the prompt at its stored `promptPath`, the plan in the phase folder the report names. A request for a document names a phase id and which document, never a path, and anything else is refused. | **Proposed by the planning session**, from E4 D1 and charter P3, whose violation is reading gate status from anywhere but the wrapper; a prompt or a plan is a document, not gate status. |
| **D11** | 2026-12-09 | The server checks every 2 s the write time of the path each project's report names (D2) and calls `status -Report` only when it moved; the remote reading (`status -Report -Remote`) is taken once a minute per project and when the page asks, never more often; it is a whole fresh report, and the page replaces every line of that project with it (E4 D12). Its remote lines (behind the remote, commits not pushed) stay on the page with the time they were read until the next remote reading replaces them. | **Proposed by the planning session**, from E4 D1, D4 and D12 (D12 decided by the operator at this planning phase's plan gate, 2026-12-10) and the timings in section 1. E4 D4 puts every line `status -Actionable` prints on the home list, so the remote lines must not drop out at the next local change, and E4 D12 bounds how stale a line that changes with no progress write can get. |
| **D12** | 2026-12-09 | Every response the server sends carries `Cache-Control: no-store`, apart from the static script and style files; projects with quarantine on are shown with a badge and the server never opens `%USERPROFILE%\.keel\quarantine\`. | **Proposed by the planning session**, from E4 D3 (decided by the operator at W103.1's Q3). The static files carry no project data, which is what lets W104.2-C6 run a control. |
| **D13** | 2026-12-09 | The page puts every text it shows from state or a document (titles, scopes, actionable lines, prompts, plans) into the page as text, never parsed as HTML. | **Proposed by the planning session**, from E4 D8 ("message text never parsed as HTML"), which keeps the copy's guard whole; scopes and documents hold `<` and `>`. |
| **D14** | 2026-12-13 | Amends W104.3's scope (the W104.3 prompt's out-of-scope line "Any change to the state tool's text forms or data forms"): W104.3 also adds two fields to `status -Report`, `me` (this machine's person, id and name, or null where it is registered as no one or the project keeps its progress on one machine) and `people` (each person's id and name), with suite rows; no text `status` prints changes, and `keel-workflow` stays at its unreleased 0.93.0. W104.3-C6 and C9 read who this machine is from `me` and names from `people`; their wording is unchanged. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-13, approving option A put to them at W104.3's investigate gate ("proceed with recommendation"). W104.3's grounding measured that the report names no person for this machine: the registered person's name occurs once in keel's report, inside a handoff line, against 15 times in plain `status`, and the not-registered note is not an actionable line, so C6 and C9 could not be met from the report (D10). Rejected: B, a separate phase that widens the report first; C, weakening C6 and C9. |
| **D15** | 2026-12-23 | Amends D1: W104.4 (real use) is abandoned unstarted, and W104.5, which adds what the read-only page lacks, is W104's last phase. Checks written from D1's real-use phase: **W104.4-C1**, **W104.4-C2**, **W104.4-C3** and **W104.4-C4** are withdrawn here; the trial that ends W107 is planned with checks that ask the same of the whole dashboard. What sections 2 and 7 leave to W104.4 (other widths and browsers; whether the page is slow to follow a change) goes to that trial, and the status line's "W104.4 next" is read as W104.5. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-23, choosing one trial after everything is built (E4 D13). |
| **D16** | 2026-12-23 | Amends D7: W104 cuts a second release at W104.5's enact, `keel-surfaces` 0.6.0 and marketplace 0.102.0; `keel-workflow` stays at 0.93.0. Checks written from D7: **W104.1-C9**, **W104.2-C11** and **W104.3-C7** belong to delivered phases and are unchanged, as is **W104.3-C8**, which reads the first release's tag; the second release has checks of its own, W104.5-C11 and W104.5-C12. | **Proposed by the planning session**, from E4 D16. New page behaviour is a minor bump; the state tool does not change, since the stored state it reports already holds each phase's review date. |
| **D17** | 2026-12-23 | W104.5 also does this: a project with quarantine on is named by a code in the page's address, so opening it leaves no name in the browser's history; other projects keep their names there. The code stays the same across server starts and the server still writes nothing. Its scope gains that clause, and check **W104.5-C13** covers it. Names already in a browser's history are not removed. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-23, approving option A put to them on this point ("proceed with recommendation"), adding that no one else views this history. Rejected: B, codes for every project; C, leaving it. It carries E4 D3's wish that the browser keep no copy one step further. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W104.1** | The state tool reports as data: `status -Report [-Remote]` (each actionable line with a kind and ids, captured where it is printed; the reasons each unfinished phase is or is not next; next, others, unowned; the stored state), `list -Json`, and the verb list naming both and `status -Json` (S0218); suite rows; keel-workflow and marketplace bumped, inventories rebuilt, no release | agent | keel | - | `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`, `scripts/test-ordered-plan.ps1`, `scripts/test-shared-progress.ps1`, `CHANGELOG.md`, the two manifests, `README.md` and `ARCHITECTURE.html` regenerated | push to `main` |
| **W104.2** | The dashboard skill in keel-surfaces: the server with its guard, change detection and the once-a-minute remote reading; the page menu and home "needs you" list with the quarantine badge, all text shown as text; the fourteenth suite driving headless Edge, passing locally and on the GitHub runner | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/`, `scripts/test-dashboard.ps1`, `scripts/check-suite-docs.ps1`, `.github/workflows/suites.yml` if it needs a change, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated | push to `main` |
| **W104.3** | The project page: the tree, the lanes, the side panel with the scope, prompt and plan of a phase, owners, the next items of each person, and the reasons of each phase from `status -Report`; suite rows; the release cut | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/web/`, `scripts/test-dashboard.ps1`, `CHANGELOG.md`, the tag `v0.101.0` and the `release` branch | push to `main`, the tag and `release`; read GitHub's suites run |
| **W104.4** | Real use: the operator runs the released dashboard from an installed copy over their own projects and records what it showed wrong, missed or got right | self | - | - | `progress/phases/W104.4/artifacts/act-log.md`; each defect found filed as a signal | none |

**Run order: W104.1, W104.2, W104.3, W104.4**, numeric order, because each builds on the one before:
the page reads the data forms, the project page extends the server and the suite, and real use needs
the release.

The next runnable phase is **W104.1**.

#### Phase table as amended by re-plan W108.1, 2026-12-23 (D15, D16)

The table above is the plan as first written. From 2026-12-23 the phases are:

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W104.1**, **W104.2**, **W104.3** | Delivered; scopes as in the table above | agent | keel | - | as above | done |
| **W104.4** | Abandoned unstarted (D15) | self | - | - | none | none |
| **W104.5** | What the read-only page lacks: a waiting phase says who it waits on and when to check again; Goals, epics and workstreams fold, Goals folded at first; the menu collapses; each next item is a link; phase lines tinted by progress and laid out for a narrow window; the side panel resizes and closes on Esc; suite rows; a second release | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/`, `scripts/test-dashboard.ps1`, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated, the tag `v0.102.0` and the `release` branch | push to `main`, the tag and `release`; read GitHub's suites run |

**Run order as amended: W104.1 (1), W104.2 (2), W104.3 (3), W104.5 (5).** The next runnable phase is
**W104.5**.

## 5. Phases in detail

A check below marked "unmeasured at W104.0" carries that word because what it runs against - a
switch, a server, a page or a suite row - does not exist until the phase writes it; the phase runs its
control and states what it printed. Each reason is given where it differs.

### Phase W104.1 - the state tool reports as data

Add `-Report` and `-Remote` to the wrapper's `status`, and `-Json` to `list`. `Say` gains a kind and
the ids its line names; in report mode a call with `-Act` records the entry instead of printing it.
Every one of the 53 `Say -Act` calls (section 1) passes a kind, written as `Say -Act -Kind <name>` (or
`Say -Act:$var -Kind <name>`) so one search can count them. A function built from the source hold
tables (`Get-HeldPhases`, `Get-WsNeedHeld`, `Get-ReplanHolds`, `Get-ReplanLater`,
`Get-SpMergeProblems`, the order walk, the waiting stage, ownership) gives every unfinished phase its
reasons. The report carries the stored state as `status -Json` prints it, and the change path and
each phase's folder from `Get-StatePath`, `Get-ProgressDir` and `Get-PhaseDir` (D2); the arm's early exit for a project
with no phases and no order emits a report too. The remote reading runs
only under `-Remote` (D3). The verb list gains the three forms (D5). Suite rows go into
`scripts/test-ordered-plan.ps1` and `scripts/test-shared-progress.ps1`, whose fixtures already hold
ordered, held, shared and merged projects. `CHANGELOG.md` gets an entry; `keel-workflow` goes to
0.93.0 and the marketplace to 0.101.0 in both manifests (D7); `scripts/gen-suite-docs.ps1 -Write`
rebuilds `README.md` and `ARCHITECTURE.html`, which print the plugin versions. Pushed to `main`, with
no tag.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | `status -Report` prints one JSON document | W104.1-C1 |
| R2 | it carries the stored state `status -Json` prints | W104.1-C1 |
| R3 | each line `status -Actionable` prints appears in it, with a kind and the ids it names | W104.1-C2 |
| R4 | each entry captured where its line is printed | W104.1-C3 |
| R5 | every unfinished phase's reasons for being or not being named next | W104.1-C4 |
| R6 | the next item, `others` and `unowned`, as `status` names them | W104.1-C5 |
| R7 | the remote reading left out unless `-Remote` is passed, and the report says which | W104.1-C6 |
| R8 | `list -Json` with the fields D4 names | W104.1-C7 |
| R9 | the verb list names `status -Json`, `status -Report [-Remote]` and `list -Json` | W104.1-C8 |
| R10 | suite rows | W104.1-C2, C4, C5, C6, C7, C12 (each is decided by rows the phase adds) |
| R11 | `CHANGELOG.md` entry, the two version bumps and the rebuilt inventories | W104.1-C9 |
| R12 | the time `status -Report` takes, known | W104.1-C11 |
| R13 | the change path and each phase's folder, from the wrapper's own path functions | W104.1-C12 |
| R14 | a report for a project with no phases and no order | W104.1-C1 |

W104.1-C10 bounds the phase: it covers no requirement.

**Actor:** agent

**Checks - each must be able to fail:**

- **W104.1-C1** - `keel-state.ps1 status -Report` run in keel and in each fixture project of the new
  suite rows exits 0, its whole output parses with `ConvertFrom-Json`, and the parsed object holds the
  stored state, its phase ids equal to those of `status -Json` for the same project. The fixtures
  include one with no phases and no order, which takes the arm's early exit (section 1): its report
  parses and holds an empty phase list. Broken
  instrument, measured at W104.0: at `9410ff1` the command exits 1 printing `A parameter cannot be
  found that matches parameter name 'Report'.` (from D2)
- **W104.1-C2** - For each fixture the new rows use, and for keel, the text of `status -Report
  -Remote`'s actionable entries, in order, each entry's lines included, equals the output of `status
  -Actionable` run on the same state with each line's `KEEL: ` prefix removed, line for line; each
  entry has a non-empty kind; and each entry's ids are exactly the plan ids its text names (goal,
  epic, workstream, phase, signal and item ids, as written in the text), compared over every entry.
  A suite row asserts it per fixture; the verifier re-runs it on keel. The fixtures include, named in
  the rows, at least one producing a merge problem, a held need, a stale handoff and an open dispatch.
  Controls: the same comparison with one entry dropped from the report must report a difference, and
  with one entry's ids emptied must report a difference; unmeasured at W104.0. (from D2)
- **W104.1-C3** - Every `Say -Act` call outside a comment passes a kind: over the wrapper's lines that
  do not start with `#`, `grep -o -E 'Say -Act(:\$[A-Za-z]+)?'` counted with `wc -l` equals `grep -o
  -E 'Say -Act(:\$[A-Za-z]+)? -Kind [A-Za-z-]+'` counted the same way. Broken instrument, measured at
  W104.0: 53 against 0 (`grep -v -E '^\s*#'` then the first grep prints 53; `Say`'s parameter block has
  no kind parameter). The phase also lists the distinct kind names with the count of each, and the
  verifier compares that list with the 37 kinds in `advisor1-notes.md`; a difference is explained in
  the delivery record rather than failing. (from D2)
- **W104.1-C4** - For each fixture, the set of phase ids the report lists as unfinished equals the set
  of phases in `status -Json` whose stage is not `delivered`, `abandoned` or `handed-over`, compared
  by a suite row; and each of them carries either `next: true` or at least one reason, each reason
  one of a closed list of kinds the CHANGELOG entry states (at least: no run order, phase need,
  workstream need, re-plan hold, waiting, another person's, merge clash, tie, a lower phase first,
  unplaced, concluded). A suite row asserts the expected reason for one phase per kind the fixtures
  can produce, naming the fixture. Control: a fixture phase whose need is then delivered loses its
  need reason in the next report; unmeasured at W104.0.
- **W104.1-C5** - For each fixture, the report's next item equals the id on `status`'s `next:` line,
  and its `others` and `unowned` equal the ids on those lines, compared by a suite row, including a
  fixture whose next is `plan W<n>` and one whose next is `close W<n>`. Control: the row for the `close
  W<n>` fixture fails against a report that names only phases; unmeasured at W104.0.
- **W104.1-C6** - In a fixture with an `origin`, `status -Report` takes no `git ls-remote` and reports
  the remote reading as not taken, and `status -Report -Remote` takes it once and reports it; decided
  by a suite row with `git` replaced by a stand-in first on `PATH` that records each call and passes
  it on, or an equivalent the phase states. Control: the stand-in records the `ls-remote` that plain
  `status` takes; unmeasured at W104.0. (from D3)
- **W104.1-C7** - `list -Json` exits 0, parses, and carries for each project the fields D4 names; a
  suite row with fixtures holding a missing root, a concluded project and a quarantined project
  asserts each field. Broken instrument, measured at W104.0: `list -Json` prints the text table, which
  does not parse as JSON. (from D4)
- **W104.1-C8** - The verb list printed with no arguments names each form: `grep -o -i -E` for
  `status -Json`, for `status -Report` and for `list -Json` over its output prints at least 1 each,
  quoted in the verify report. Broken instrument, measured at W104.0: 0 each, while the same grep for
  `status -Actionable` prints 1 (scratch `verbs.txt`). (from D5)
- **W104.1-C9** - `CHANGELOG.md` has a new top entry naming the three forms; `keel-workflow` reads
  0.93.0 in its `plugin.json` and in `.claude-plugin/marketplace.json`, and the marketplace 0.101.0;
  `scripts/gen-suite-docs.ps1` reports no drift and `scripts/check-suite-docs.ps1` exits 0 at commit;
  each quantity and command the entry states matches what the verifier re-takes. Broken instrument,
  measured at W104.0: the versions read 0.92.0 and 0.100.0. (from D7)
- **W104.1-C10** - The text forms are unchanged: the thirteen suites pass under
  `scripts/check-suite-docs.ps1 -Strict` locally, which includes `scripts/test-signal-judgement.ps1`'s
  rows for `scripts/keel-session-start.ps1`; and GitHub's suites run for the pushed commit concludes
  `success`. For each of the thirteen suites the phase names one existing row asserting `status` or
  `status -Actionable` text, or writes that the suite has none; the verifier reads each named row, and
  a named row asserting no such text fails. At W104.0, `grep -o -i -w 'status' <suite> | wc -l`
  prints 0 for `test-concurrent-writes.ps1`, `test-history-ids.ps1` and `test-private-names.ps1`, so
  those three are expected to read "none", and 1 to 172 for the other ten (commit-gate 1,
  dispatch-check 14, items 25, ordered-plan 128, outward-guard 13, plugins-gate 2, quarantine 2,
  rule-hooks 10, shared-progress 172, signal-judgement 1). Bounds the phase. The GitHub half is
  `post-enact`: the run exists only once the enact push has landed; the delivery record answers it,
  and a failed run is repaired by a phase registered then, which W104.2 needs. Unmeasured at W104.0
  for the local half.
- **W104.1-C11** - The phase times `status -Report` and `status -Report -Remote` in keel and in the
  largest one-person project, three runs each, and records the figures in the delivery record, not in
  the CHANGELOG entry (E4 D10: no figure a release does not need in its prose); a figure the verifier
  re-takes and finds more than twice as long fails. Unmeasured at W104.0: the switch does not exist
  (section 1 expects about 8 s on keel).
- **W104.1-C12** - For a one-person fixture and a shared fixture, the report's change path exists and
  is the state file (one-person) or the `progress` folder (shared), and for one phase per fixture the
  phase folder the report names holds the `grounding.md` the row wrote before `record-verdict -Gate
  ground` accepted it (the verb refuses at exit 96 unless the file is where the wrapper looks). Control:
  the row fails against a report naming the other storage shape's folder; unmeasured at W104.0. (from
  D2)

**Repos:** keel
**Due:** -
**Enact:** push to `main`.
  **Reversible:** partial · **Observable:** yes (`git ls-remote origin refs/heads/main`)
**Waiting risk:** none
**Risk:** medium - the wrapper is every project's only writer of state; a `Say` change that alters a
text breaks the session-start hook and every suite asserting it, which is what C10 is for. If the
report takes about 8 s on keel, a change reaches the page in about that time (W104.2-C7 records it).
**Out of scope for this phase:** any page, server or skill; changing any text `status` prints.

### Phase W104.2 - the server, its guard, the menu, the home list and the suite

Create `plugins/keel-surfaces/skills/keel-dashboard/` (D8). `keel-dashboard.ps1` serves on
`http://127.0.0.1:<port>/` (default 47800, `-Port`, `-NoBrowser`), makes a key at each start and
opens the page with it in the URL fragment, and enforces E4 D8's guard: loopback only, the key on
every API request, `Origin` and a token header and `application/json` on every POST, body caps (413),
405 on other methods, no CORS header. It reads projects with `list -Json` and each project with
`status -Report` (D10), on change (D11), and the remote reading at most once a minute per project and
on the page's refresh button (D3, D11). It never opens the quarantine folder (D12). The page shows the
menu (every project, open or concluded, `[PATH MISSING]`, a quarantine badge, its count of actionable
entries) and the home list (every project's actionable entries, as E4 D4 decided, plus phases at the
human gate), every text as text (D13). Responses carry `Cache-Control: no-store` (D12). `SKILL.md`
tells a session how to start it, find its URL and stop it by process. `scripts/test-dashboard.ps1`
(D9) is added and wired into `scripts/check-suite-docs.ps1` as the fourteenth suite, with every prose
count of the suites updated. `CHANGELOG.md`, `keel-surfaces` 0.5.0 in both manifests,
`scripts/gen-suite-docs.ps1 -Write`.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the dashboard skill, server script and web folder at D8's paths | W104.2-C1 |
| R2 | the server bound to loopback with a per-start key in the URL fragment | W104.2-C2 |
| R3 | the guard: key, `Origin`, token header, `application/json`, body caps, 405, no CORS | W104.2-C3 |
| R4 | projects read only through `list -Json` and `status -Report` | W104.2-C4 |
| R5 | the quarantine folder never opened | W104.2-C4 |
| R6 | change detection every 2 s and the wrapper called only on change | W104.2-C7 |
| R7 | the remote reading once a minute and on the button, its lines kept until the next reading | W104.2-C8 |
| R8 | the menu: open or concluded, path missing, quarantine badge | W104.2-C5 |
| R9 | the menu: each project's count of actionable entries | W104.2-C5 |
| R10 | the home list: every actionable entry plus phases at the human gate | W104.2-C5 |
| R11 | every text shown as text, never parsed as HTML | W104.2-C13 |
| R12 | `Cache-Control: no-store` on responses | W104.2-C6 |
| R13 | `SKILL.md` with start, URL and stop | W104.2-C9 |
| R14 | the fourteenth suite, wired and passing locally and on the GitHub runner | W104.2-C10 |
| R15 | CHANGELOG, `keel-surfaces` 0.5.0, inventories regenerated | W104.2-C11 |

W104.2-C12 bounds the phase: it covers no requirement.

**Actor:** agent

**Checks - each must be able to fail:**

- **W104.2-C1** - `git ls-files plugins/keel-surfaces/skills/keel-dashboard` lists `SKILL.md`,
  `wrappers/keel-dashboard.ps1` and at least an `.html`, a `.js` and a `.css` file under `web/`;
  `keel-dashboard.ps1` parses under `powershell.exe` 5.1 and passes section 4's ASCII rule. Broken
  instrument, measured at W104.0: at `9410ff1` the listing prints nothing. (from D8)
- **W104.2-C2** - A suite row starts the server and finds it listening on `127.0.0.1` only
  (`Get-NetTCPConnection -LocalPort <port> -State Listen` shows local address `127.0.0.1` and no
  other), and an API request with no key or a wrong key gets 403. The row starts the server twice and
  finds two different keys in the two printed URLs, each URL carrying its key after `#` and holding no
  `?`; an API request carrying the right key in the query string instead of where the page sends it
  gets 403. Control: the same request with the right key where the page sends it gets 200; unmeasured
  at W104.0. (from E4 D8)
- **W104.2-C3** - Suite rows, each with a control row that differs in the one header or size and gets
  200: a POST without the token header, with a foreign `Origin`, or with another content type gets
  403; a body over the cap gets 413; `PUT` and `DELETE` get 405; no response carries an
  `Access-Control-Allow-Origin` header. Unmeasured at W104.0. (from E4 D8)
- **W104.2-C4** - Gate status reaches the server only through the wrapper, and the quarantine folder
  is never opened: a search of `keel-dashboard.ps1` and every file under `web/` for `state.json`,
  `phase.json`, `run.json`, `gates`, `progress\phases` (either slash) and `quarantine` finds, per file,
  only the change-detection write-time check (which reads `LastWriteTime` alone, quoted) and the
  quarantine badge field from `list -Json`, each hit quoted with its file. Control: the same search
  over the wrapper finds its own `state.json` reads and its quarantine path, so the pattern matches
  where such reads exist; the phase states the per-file counts of both runs. Unmeasured at W104.0.
  (from D10, D12)
- **W104.2-C5** - Over a scratch `USERPROFILE` with fixtures of a one-person project, a shared
  project, a concluded project, a quarantined project and a registered project whose root is missing,
  the page driven in headless Edge shows each project in the menu with the right open or concluded
  mark, path-missing mark, quarantine badge and count of actionable entries (equal to the count in
  its `status -Report`), and the home list shows exactly the union of every fixture's actionable
  texts plus each phase at `awaiting-human`, compared by a suite row. Control: a fixture given one more
  actionable entry (an overdue due date) shows one more line and a count one higher; unmeasured at
  W104.0. (from E4 D3 and D4)
- **W104.2-C6** - Every API and page response carries `Cache-Control: no-store`, and after a page
  visit a search of the scratch Edge profile's cache folder for a marker string served only in an API
  response finds nothing, while the same search finds a marker served in the static `.js` file (the
  control, D12); both counts are recorded in the delivery record. Answers E4's open question on whether the browser keeps a
  copy. Unmeasured at W104.0.
- **W104.2-C7** - A suite row: with the page open on a fixture, a wrapper write to that fixture (a
  `note-friction` or `set-stage`) shows on the page within 10 s, and the time is recorded in the
  delivery record, with the same measurement taken once by hand on keel and recorded beside it
  (keel's figure decides nothing); between writes the server calls `status -Report` no more than once
  per project per change, counted by a log or stand-in the phase states. Answers E4's open question on
  how long a change takes to reach the page. Control: with no write, the call count stays where it was
  over 10 s; unmeasured at W104.0. (from D11)
- **W104.2-C8** - A suite row: over 130 s with the page open, `status -Report -Remote` runs at least
  twice and at most three times per project, and pressing the page's refresh button runs it once more
  at once, counted as in C7. In a fixture with an `origin` and a commit not pushed, the home list shows
  the not-pushed line with the time it was read, and still shows it after a wrapper write to that
  fixture is picked up by a local `status -Report`. In a shared fixture holding an uncommitted progress
  file, the home list shows the not-committed warning; the row commits that file with `git` (no
  progress write) and the warning leaves the home list within 70 s. Controls: the count after the
  press is one higher than before it; a count of zero automatic readings fails the row; the warning is
  shown before the commit; unmeasured at W104.0. (from D3, D11, E4 D4, E4 D12)
- **W104.2-C9** - `SKILL.md` names the command that starts the server, how the URL with its key is
  found, and how to stop it by process; the verifier runs each command it gives and each does what the
  file says. Unmeasured at W104.0: the file does not exist.
- **W104.2-C10** - `scripts/check-suite-docs.ps1 -Strict` runs `scripts/test-dashboard.ps1` in a
  section of its own and passes locally; every prose count of the suites in
  `scripts/check-suite-docs.ps1` reads fourteen; and GitHub's suites run for the pushed commit
  concludes `success` with the new suite run, not skipped. Broken instrument, measured at W104.0:
  `git grep -n -i -E 'thirteen|fourteen' -- scripts/check-suite-docs.ps1` prints lines 13, 14, 2605
  and 2609, four counts reading "thirteen", and line 2547, "The thirteenth sibling of sections ...",
  an ordinal naming the existing thirteenth suite section, which stays; the four counts must read
  fourteen and no "thirteen" count may remain (the verify report quotes the whole grep output). The
  same grep over `CONTRIBUTING.md` and `.github/workflows/suites.yml` exits 1 at W104.0, so they hold
  no count and nothing is asked of them. The GitHub half is `post-enact`: the run exists only once the
  enact push has landed, and whether the runner has Edge is learned there; if it fails, the delivery
  record says so and a phase to repair it is registered then, which W104.3 needs (D9). (from D9)
- **W104.2-C11** - `CHANGELOG.md`'s top entry names the dashboard skill; `keel-surfaces` reads 0.5.0
  in its `plugin.json` and in the marketplace manifest; `scripts/gen-suite-docs.ps1` reports no drift;
  each quantity the entry states matches what the verifier re-takes. Broken instrument, measured at
  W104.0: `keel-surfaces` reads 0.4.0. (from D7)
- **W104.2-C12** - The server writes nothing: a suite row records the scratch `USERPROFILE` and the
  fixture project folders before and after a run with the page open and finds no file the server
  created or changed (the wrapper's own writes, made by the row, set aside by name). Bounds the phase.
  Control: a file the row writes on purpose is found; unmeasured at W104.0.
- **W104.2-C13** - A fixture whose workstream title and one actionable line hold the marker
  `<b id="dashprobe">x</b>` shows the literal text in the menu and home list, and a DOM query for
  `#dashprobe` returns nothing (the marker sits in `scripts/test-dashboard.ps1`, which section 18's
  history check reads, and that check's pattern matches nothing in it; measured at W104.0: the pattern
  finds `w104` in `<b id="w104probe">x</b>` and nothing in `<b id="dashprobe">x</b>`); a search of `web/` for `innerHTML`, `outerHTML`,
  `insertAdjacentHTML` and `document.write` finds no use that receives state or document text, each
  hit quoted. Control: the same search over `plugins/` and `scripts/` at `9410ff1` prints 0 for
  `innerHTML`, so a hit in `web/` is new; the DOM query finds an element the page itself creates with
  an id. Unmeasured at W104.0. (from D13)

**Repos:** keel
**Due:** -
**Enact:** push to `main`.
  **Reversible:** partial · **Observable:** yes (`git ls-remote`)
**Waiting risk:** none
**Risk:** high - a local server that a later workstream lets start processes; the guard rows (C2,
C3) are the protection, and the GitHub runner may lack Edge, which would need the workflow changed.
**Out of scope for this phase:** the project page (W104.3); any POST beyond the remote refresh.

### Phase W104.3 - the project page and the release

The page gains a project view: its actionable entries above the plan; the tree (goals with the
workstreams claiming them, nodes by parent, phases in run order with kind badges for plan and re-plan,
handed-over chains shown finished, unplaced phases apart, each phase line with id, short name, stage,
eight gate marks and owner); the lanes (per workstream, one block per phase, arrows for phase and
workstream needs, actor marks for agent, self and external, re-plan holds marked); and a side panel
with a phase's scope, prompt and plan, read from the paths the report names, for either storage shape
(D10), with a deep link; the route that serves a document takes a phase id and which document, and
refuses anything else. Each phase shows its reasons from `status -Report`. In a shared project this
person's next item is marked and each other person's next is named (E4 D2); a phase someone else owns
shows "owned by <name>"; nothing offers Start. Every text is put in as text (D13). Suite rows extend
`scripts/test-dashboard.ps1`. Then the release: `CHANGELOG.md` finished for marketplace 0.101.0, the
tag `v0.101.0` and the `release` branch as `CONTRIBUTING.md` "Releasing" says, and GitHub's suites run
for the release commit read.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the project's actionable entries above its plan | W104.3-C1 |
| R2 | the tree: goals with claiming workstreams, nodes by parent, phases in run order | W104.3-C2 |
| R3 | the tree: kind badges, handed-over finished, unplaced apart | W104.3-C2 |
| R4 | each phase line: id, short name, stage, gate marks, owner | W104.3-C2 |
| R5 | the lanes: one block per phase, phase and workstream need arrows, actor marks, re-plan holds | W104.3-C3 |
| R6 | the side panel: scope, prompt and plan for either storage shape, with a deep link | W104.3-C4 |
| R7 | each phase's reasons from `status -Report` | W104.3-C5 |
| R8 | "owned by <name>" and no Start | W104.3-C6 |
| R9 | this person's next marked, each other person's next named | W104.3-C9 |
| R10 | every text put in as text | W104.3-C10 |
| R11 | suite rows | W104.3-C1 to C6, C9, C10, C12 (each is decided by rows the phase adds) |
| R12 | the release: CHANGELOG, versions | W104.3-C7 |
| R13 | the release: tag, `release` branch, GitHub's run read | W104.3-C8 |
| R14 | the document route takes a phase id and a document name only, and refuses anything else | W104.3-C12 |

W104.3-C11 bounds the phase: it covers no requirement.

**Actor:** agent

**Checks - each must be able to fail:**

- **W104.3-C1** - For each fixture, the project view's attention list equals that project's `status
  -Report` actionable texts, compared by a suite row. Control: a fixture given one more actionable
  entry shows one more line; unmeasured at W104.0.
- **W104.3-C2** - For a fixture holding a planning workstream, a re-plan, a handed-over phase, an
  unplaced phase and two goals (one unclaimed), the tree's goals, workstreams and phases, read from
  the DOM in headless Edge, equal those of the report's stored state for that fixture, in run order,
  each phase line carrying its id, a short name taken from its scope, its stage, its kind badge where
  it has one, gate marks equal to its recorded verdicts and its owner; a suite row compares them.
  Control: a phase added to the fixture appears; unmeasured at W104.0.
- **W104.3-C3** - For the same fixture, the lanes hold one block per phase of each workstream and one
  arrow per declared phase need and per workstream need (read from the stored state), each phase's
  actor mark matches its actor, and a phase held by a re-plan is marked; a suite row compares counts
  and ids. Control: a need removed from the fixture removes its arrow; unmeasured at W104.0.
- **W104.3-C4** - The side panel shows a phase's scope, the text of its prompt file and the text of
  its `plan.md`, for a one-person fixture (artifacts under the scratch `USERPROFILE`) and a shared
  fixture (`progress\phases\<id>\artifacts\`); a deep link opens the panel on that phase; a suite row
  matches a marker string from each file. Control: a phase with no `plan.md` shows that it has none
  rather than another phase's; unmeasured at W104.0. (from D10)
- **W104.3-C5** - Each unfinished phase in the view shows the reason kinds `status -Report` gives it,
  compared by a suite row over fixtures holding at least the reason kinds W104.1-C4's rows produce.
  Control: the delivered-need fixture of W104.1-C4 drops its need reason on the page too; unmeasured at
  W104.0.
- **W104.3-C6** - In a shared fixture with two persons and this machine registered as one, the other
  person's phases show "owned by <their name>"; on a fixture machine registered as no one, the page
  says that it is not registered; no element anywhere offers Start (a DOM search for a start control,
  by the selector the phase states, returns nothing). Control: the owner text search finds this
  machine's person's name on their own phases' owner field; unmeasured at W104.0. (from E4 D2)
- **W104.3-C7** - `CHANGELOG.md` has the `## marketplace 0.101.0 - <date>` entry covering W104.1 to
  W104.3's changes; versions read `keel-workflow` 0.93.0, `keel-surfaces` 0.5.0, marketplace 0.101.0;
  every quantity and command the entry states matches what the verifier re-takes. Broken instrument,
  measured at W104.0: the newest heading is `## marketplace 0.100.0 - 2026-12-09`. (from D7)
- **W104.3-C8** - After enact: `git ls-remote origin refs/tags/v0.101.0 refs/heads/release
  refs/heads/main` shows the tag and both branches at the release commit, and GitHub's suites run for
  that commit concluded `success`. `post-enact`: the tag, the branch and the run exist only once the
  push has happened. Broken instrument, measured at W104.0: `git ls-remote origin refs/tags/v0.101.0
  refs/heads/release` prints only `release` (at the `v0.100.0` commit `5af246f`) and no `v0.101.0`.
- **W104.3-C9** - In the two-person shared fixture, this machine's person's next item (from the
  report's `next`) carries a "your next" mark and each other person's next (from `others`) is named
  with that person; a suite row compares the marked ids with the report. Control: moving the fixture's
  next (delivering it) moves the mark; unmeasured at W104.0. (from E4 D2)
- **W104.3-C10** - A fixture whose phase scope, prompt and `plan.md` each hold the marker
  `<b id="dashprobe">x</b>` shows the literal text in the tree, lanes and side panel, and a DOM query
  for `#dashprobe` returns nothing; W104.2-C13's search of `web/` is re-run over the phase's final
  files. Control: as W104.2-C13's; unmeasured at W104.0. (from D13)
- **W104.3-C11** - W104.2-C4's search is re-run over the final `keel-dashboard.ps1` and `web/`: the
  only new reads are of a phase's prompt file at its `promptPath` and of `plan.md` in the phase folder
  the report names, each quoted, and none of `phase.json`, `run.json`, a gate entry or the quarantine
  folder. Bounds the phase. Control: as W104.2-C4's; unmeasured at W104.0. (from D10, D12)
- **W104.3-C12** - Suite rows send the document route a request naming a path instead of a phase id:
  one with `..\`, one with an absolute path, one naming a file under the scratch
  `%USERPROFILE%\.keel\quarantine\` (which the row creates, holding a marker), and one with an unknown
  phase id; each gets 400 or 404, and no response body holds the quarantine marker or any fixture
  file's marker. Control: the same route with a known phase id and `plan` returns that phase's
  `plan.md` marker; unmeasured at W104.0. (from D10, D12)

**Repos:** keel
**Due:** -
**Enact:** push to `main`, the tag `v0.101.0` and the `release` branch.
  **Reversible:** partial (a tag can be deleted, but an installed copy may already have updated) ·
  **Observable:** yes (`git ls-remote`, GitHub's run)
**Waiting risk:** none
**Risk:** medium - the lanes and tree are the most complex page code; the release reaches every
installed copy that updates.
**Out of scope for this phase:** sessions, story, cost and the W107 items.

### Phase W104.4 - real use

The operator updates an installed copy of keel to the release (`claude plugin marketplace update
keel`, then `claude plugin update keel-surfaces@keel` and `keel-workflow@keel`), starts the dashboard
in a new session and uses it over their own projects across at least two separate sittings, noting
what it shows wrong, what it misses that the terminal shows, and what was useful. The session records
what they report in `act-log.md`; each defect is filed as a signal, which is triaged in keel.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the released dashboard run from an installed copy | W104.4-C1 |
| R2 | use over the operator's own projects in at least two sittings | W104.4-C2 |
| R3 | what it showed wrong, missed or got right, recorded | W104.4-C3 |
| R4 | each defect found filed as a signal | W104.4-C4 |

**Actor:** self

**Checks - each must be able to fail:**

- **W104.4-C1** - `act-log.md` carries `Done by:` and `Done on:` and names the keel-surfaces version
  the installed copy ran, read by the operator from `claude plugin list` or the dashboard's own page;
  a version older than 0.5.0 fails. The human runs it. Unmeasured at W104.0: the release does not
  exist yet.
- **W104.4-C2** - `act-log.md` names at least two sittings by date, as the operator reports them;
  fewer than two fails. Unmeasured at W104.0: the sittings have not happened.
- **W104.4-C3** - `act-log.md` has, for each sitting, what the page showed wrong, what it missed and
  what was useful, each possibly "nothing", in the operator's words or approved by them; a sitting
  missing one of the three fails. Unmeasured at W104.0: nothing has been reported yet.
- **W104.4-C4** - Each defect `act-log.md` names has a signal id beside it, and `keel-state.ps1
  signals` lists each id as filed from W104.4; a defect with no id fails. Broken instrument, measured
  at W104.0: over `signals`, the rows matching `^[ *]S0[0-9]+ ` holding `W104.4` number 0, while those
  holding `W103.1` number 2 (S0217 and S0218, the control).

**Repos:** -
**Due:** -
**Enact:** none.
  **Reversible:** full · **Observable:** yes
**Waiting risk:** the operator's time; the phase waits on them with a review date if they cannot
start it at once.
**Risk:** low.
**Out of scope for this phase:** fixing what is found: that is triage's.

### Delivery record - W104.0 (appended 2026-12-10, from `progress/phases/W104.0/artifacts/delivery-record.md`)

**Phase:** W104.0, planning workstream W104 (a read-only local web dashboard of every project's plan
and what needs attention, read through the state tool), kind plan. Delivered 2026-12-10.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W104_read-only-local-web-dashboard.md` (the spec), decision D12 appended to
`plan/epics/E4_local-web-dashboard.md`, `plan/prompts/W104.1-prompt.md`, and this phase's artifacts
under `progress/phases/W104.0/artifacts/`. The commit that carries them is pushed to `main` after
this record is written; its hash is in the session's hand-back.

**What it produced:** a spec with four phases in numeric run order - W104.1 the state tool's data
forms (`status -Report [-Remote]`, `list -Json`, the verb list), W104.2 the server, its guard, the
menu, the home list and a fourteenth suite driving headless Edge, W104.3 the project page and the
release (marketplace 0.101.0), W104.4 the operator's real use - with decisions D1 to D13 and 41
checks. Two decisions are the operator's: D6 (no line-ending pin for `.js` and `.css`, Q1 at
investigate) and E4 D12 (the once-a-minute remote reading is a whole fresh report, Q2 at plan,
carried into the spec's D11).

**How it went:** plan review round 1 returned 16 findings and round 2 returned 13; each was answered
in the draft (plan.md, revisions 2 and 3). Verify round 1 failed C1 on one section 1 item (an absence
claim about `status -Json`), and round 2 failed C1 on the repair of that same item (six matches
classed from two read in context). That reached the iteration cap of 3; the operator lifted it by one
round in their words, "A, allow one more round and fix both sentences" (2026-12-10). Verify round 3
returned INCONCLUSIVE with no failing row: C1 to C7 PASS, C8 INCONCLUSIVE for its declared
post-enact half, and nothing under "Anything else I noticed". The human gate approved on 2026-12-10
("A, proceed with recommendation"), and the rows were registered at enact.

**W104.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both
ways. `tree` lists exactly W104.1, W104.2, W104.3 and W104.4 under W104 besides W104.0 itself, and
section 4 lists exactly those four. Read back from each `progress/phases/W104.<p>/phase.json`: each
stored scope equals its section 4 cell (case-sensitive, True for all four), actors agent, agent,
agent, self, run orders 1, 2, 3, 4, repos `keel` for the first three and none for W104.4, as section
4 says.

**Items the verify reports noted rather than failed:** round 3 noted none. Round 1 noted the spec's
"Last updated" date (fixed to 2026-12-10) and a misdescription of a scratch repo in the brief (the
brief was corrected; the spec was not affected). Round 2 noted that `Get-StatePath` has no
storage-shape branch and that a `gh` sentence cited an unrecorded control; both section 1 items were
rewritten and round 3 re-took them.

**Next phase's prompt:** `plan/prompts/W104.1-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.1 -PromptPath plan/prompts/W104.1-prompt.md`. No prompt is
written for W104.2 to W104.4; each is written at the record gate of the phase before it.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W104.1 (appended 2026-12-10, from `progress/phases/W104.1/artifacts/delivery-record.md`)

**Phase:** W104.1, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-10.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `27df60d`
("W104.1: the state tool reports as data"), pushed to `main` on `origin`: `git ls-remote origin
refs/heads/main` printed `27df60deb5f494726523d72774acc68c42d7ea62	refs/heads/main` after the push
(it printed `49ee1c3...` before it). No tag.

**What it produced:** `keel-state.ps1 status -Report [-Remote]`, the status reading as one JSON
document (each actionable line with one of 37 kinds and the plan ids it names; every unfinished
phase with `next: true` or its reasons from a closed list; next, others and unowned; the change path
and every phase's folder; the stored state), `list -Json`, and the verb list naming both and
`status -Json`. Every `Say -Act` call passes a kind. Groups REPORT and LIST in
`scripts/test-ordered-plan.ps1` and four REPORT rows in `scripts/test-shared-progress.ps1`.
`keel-workflow` 0.93.0 and marketplace 0.101.0, CHANGELOG entry `## marketplace 0.101.0 -
2026-12-10`, `README.md` and `ARCHITECTURE.html` rebuilt. The keel version move this caused was
acknowledged (`progress/acks/20261210T163658Z-p-3f0f-4b69.json`, `keel.json` 0.93.0).

**How it went:** plan review round 1 returned 13 findings, 2 in measured facts, each resolved in
`plan.md` ("Plan review, round 1"). Both suites passed on their first run (ordered-plan 194 cases,
shared-progress 253, 0 failures), and `check-suite-docs.ps1 -Strict` was clean over the thirteen
suites. Verify round 1 returned INCONCLUSIVE with no FAIL (`verify-report-round1.md`) and noted two
items outside the rows: the three new refusals and the CHANGELOG said nothing was read, while the
state is read before them, and a comment the new functions had separated from `Write-ItemLines`.
Both were repaired (the refusals now end "Nothing was written and the remote was not read"; the
CHANGELOG bullet reads "writing nothing and reading no remote"; the comment moved back), `-Strict`
re-run clean, and verify round 2 returned INCONCLUSIVE with no FAIL (`verify-report.md`): 25 rows
PASS, C10's GitHub half INCONCLUSIVE by its post-enact declaration. The human gate approved on
2026-12-10 ("approve, push it").

**W104.1-C10, the post-enact half:** answered - PASS. GitHub's suites run 48607308085 for
`27df60deb5f494726523d72774acc68c42d7ea62` concluded `success` (job `suites`: `success`), created
2026-12-10T17:41:53Z and updated 19:00:32Z (`gh run view 48607308085 --json
status,conclusion,headSha,createdAt,updatedAt,jobs`). No repair phase is owed, so W104.2 needs
nothing new.

**W104.1-C11, the timings** (three runs each, by `%USERPROFILE%\.keel\projects\keel\phases\W104.1\scratch\timings.ps1`,
with no suite running, every run exit 0):

| Project | `status -Report` | `status -Report -Remote` |
|---|---|---|
| keel | 8.51 s, 8.40 s, 8.54 s | 9.34 s, 9.13 s, 9.24 s |
| the largest one-person project on this machine (126 phases) | 2.44 s, 2.37 s, 2.37 s | 2.61 s, 2.59 s, 2.58 s |

The round 2 verifier re-took them within 1.1 times these figures.

**W104.1-C3, the kind list against `advisor1-notes.md`:** no difference. Both name the same 37
kinds; the counts of calls per kind are binding-moved 1, binding-uncomparable 2, brief-missing 1,
chase 1, concluded 2, dispatch-list-failed 1, dispatch-unclosed 1, dispatch-unreadable 1,
escalated 2, goals-unclaimed 1, handoff-stale 5, items-received 3, keel-version-drift 2,
merge-problem 1, next-ambiguous 4, next-merge-clash 1, order-key-dropped 1, order-phase-orphaned 1,
order-ws-unplaced 1, overdue 1, patch-rule-missing 1, person-computer-name 1,
phase-need-abandoned 1, phase-need-missing 1, phase-need-revised 1, phases-no-run-order 2,
progress-uncommitted 1, progress-uncommitted-unchecked 1, remote-behind 1, remote-not-checked 1,
remote-not-pulled 1, signals-open 3, unpushed-reading 1, worktree 1, ws-need-abandoned 1,
ws-need-missing 1, ws-need-revised 1 (53 calls).

**W104.1-C10, the named row per suite:** commit-gate none; concurrent-writes none; dispatch-check
`f-case-status-names-unclosed`; history-ids none; items `b-case-receiver-status-block`; ordered-plan
`ACT-stale-handoff`; outward-guard `G4-scope-control-rest-of-status-intact`; plugins-gate none;
private-names none; quarantine none run by `-Strict`; rule-hooks none; shared-progress
`ORIENT-next-per-person`; signal-judgement none. Both verify rounds read each and agreed.

**Items the verify reports noted rather than failed:**
- Round 1, the refusal wording and the moved comment: repaired, as above, and re-verified in round 2.
- Round 2, C2's fixture coverage is indirect: no row asserts that fixture `rpu` prints the held-need,
  open-dispatch and stale-handoff lines one by one; its seven-line agreement and the verifier's run on
  keel (which held an open dispatch and a stale handoff) carry it. Nothing done here: the agreement
  rows compare every line in order, so a missing line fails them; a per-kind assertion is a test
  hardening W104.2's suite work can add if it wants it.
- Round 2, two of the session's suite runs (`op-run1.txt`, `sp-run1.txt`) predate the repair's
  wrapper edit: the `-Strict` run after the repair (`strict-run2.txt`) and the verifier's own
  ordered-plan re-run are the readings of the final tree. Nothing further owed.

**Next phase's prompt:** `plan/prompts/W104.2-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.2 -PromptPath plan/prompts/W104.2-prompt.md`.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W104.2 (appended 2026-12-10, from `progress/phases/W104.2/artifacts/delivery-record.md`)

**Phase:** W104.2, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-10.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `0f34195`
("W104.2: a read-only local dashboard"), pushed to `main` on `origin`: `git ls-remote origin
refs/heads/main` printed `0f34195f0f12ee1b5c94a3b33eea8a47faf7e50c	refs/heads/main` after the push
(it printed `420151dc406c24c1d95d1ce3e17f169fd8747357` before it, as `enact-record.md` records). No
tag.

**What it produced:** the skill `plugins/keel-surfaces/skills/keel-dashboard/`: `SKILL.md` (how to
start the server, find its address with the key and stop it by process), `wrappers/keel-dashboard.ps1`
(one listener on `http://127.0.0.1:<port>/`, a new 64-hex key at each start carried in the address
after `#k=`, the guard in the order 405, 403 without the key, `Origin`, content type, 413 above 4096
bytes, 400 for a body that is not a JSON object; `Cache-Control: no-store` on the page and every API
response and `no-cache` on `app.js` and `app.css`; projects read only with `list -Json` and
`status -Report`, change detection every 2 s, the remote reading once a minute per project and on the
page's button, the remote-only lines kept through local readings; git run with optional locks off and
`diff.autoRefreshIndex=false`, so a reading rewrites no index) and `web/index.html`, `web/app.js`,
`web/app.css` (the menu and the home list, every text put in with `textContent`). The fourteenth
suite, `scripts/test-dashboard.ps1` (56 cases, headless Edge over the DevTools protocol, a stand-in
state tool that logs each call, `-AgainstServer` to run against a copy), run by a new section 29 of
`scripts/check-suite-docs.ps1`, whose prose counts of the suites now read fourteen. `keel-surfaces`
0.5.0 in both manifests, a bullet folded into the unreleased `## marketplace 0.101.0 - 2026-12-10`,
`README.md` and `ARCHITECTURE.html` rebuilt.

**How it went:** plan review round 1 returned 6 findings, 1 in a measured fact, each resolved in
`plan.md` ("Plan review, round 1"). The suite took several local runs to settle, each failure a
defect in the suite or the server found and fixed before verify: a GET sent with a body, a C5 count
for a shared project with no origin (the expected count now comes from the remote report), the
not-pushed line missing because the state tool blocks outward reads in a scratch state home unless
`KEEL_OUTWARD=allow` (the suite now sets it only after checking every origin sits in its scratch
root), and a fixed floor on the home-list union replaced by a check on the entries the fixtures were
built to show. A mutation pass then ran the suite against seven altered copies of the server; one
survived (git's optional locks turned back on), because the stale-file act had moved `keel.json`,
which the state tool's pathspec-limited `git status` never reads. The act now moves a tracked file
under `progress/`, and doing so showed the real server still rewrote `.git\index`: `git diff HEAD`
refreshes a stale index even with optional locks off (git 2.48), which `diff.autoRefreshIndex=false`
stops. Both that mutant and a new one (the auto-refresh setting removed) were then caught.
`check-suite-docs.ps1 -Strict` ran clean over the fourteen suites (dashboard 56 cases, 0 failures).
Verify round 1 returned INCONCLUSIVE with no FAIL (`verify-report.md`): twelve rows PASS and
C10's GitHub half INCONCLUSIVE by its post-enact declaration. The human gate approved on 2026-12-10
("proceed with recommendation", the recommendation being "Approve and push").

**W104.2-C10, the post-enact half:** answered - PASS. GitHub's suites run 48681986614 for
`0f34195f0f12ee1b5c94a3b33eea8a47faf7e50c` concluded `success` (job `suites`: `success`), created
2026-12-11T00:29:21Z and updated 01:52:53Z, about 83 minutes. Its log holds `dashboard suite: 56
case(s), 0 failure(s)` and ends `clean`, so the runner has Edge and the new suite ran, not skipped.
No repair phase is owed, so W104.3 needs nothing new.

**W104.2-C6, the cache counts** (suite run 1, the scratch Edge profile's cache folder after a page
visit): files holding the marker served only by the API, 0; files holding the marker served in the
static `app.js`, 1 (the control). This answers E4's open question: the browser keeps no copy of an
API response.

**W104.2-C7, the times:** a wrapper write to fixture `fone` showed on the page after 3.7 s in the
suite (run 7: 3.9 s; the verifier's run: 3.7 s). On keel, by hand, once: the dashboard's reading of
keel moved its `updated` from 2026-12-10T21:09:46Z to 2026-12-10T22:46:43Z 10.4 s after the
implement gate's `record-verdict` write returned (`%USERPROFILE%\.keel\projects\keel\phases\W104.2\scratch\keel-timing.txt`);
that figure decides nothing, as the check says, and sits with W104.1's 8.4 to 8.5 s for one
`status -Report` on keel. This answers E4's open question on how long a change takes to reach the
page: a few seconds on a small project, about 10 s on keel.

**W104.2-C4, the per-file counts** (`grep -o -i -E` over the pattern the check names, piped to
`wc -l`, from the skill folder), the same in the session's run and the verifier's:
`wrappers/keel-dashboard.ps1` 5, `web/index.html` 0, `web/app.js` 5, `web/app.css` 1, every hit the
quarantine badge field; the control over `keel-state.ps1`, 154.

**The mutation pass** (`-AgainstServer`, each mutant one change to a copy of the server; evidence in
`%USERPROFILE%\.keel\projects\keel\phases\W104.2\scratch\mutation-pass-1.txt` and
`mutation-pass-2-index.txt`):

| Mutant | Run | Rows that failed |
|---|---|---|
| nokey (the key check removed) | pass 1, 55 cases | C2, three rows, and C3's no-token row |
| noorigin (the `Origin` check removed) | pass 1 | C3's foreign-origin row |
| jsnostore (`app.js` sent no-store) | pass 1 | C6's two control rows |
| innerhtml (text put in as HTML) | pass 1 | C13, three rows, and C5's union row |
| nolocks (optional locks left on) | pass 1: survived; pass 2, 56 cases: caught | C12 |
| noautorefresh (the auto-refresh setting removed) | pass 2 | C12 |
| nokeep (remote lines not kept) | pass 1 | C8's kept-line row |
| noutf8 (children not set to UTF-8) | pass 1 | the TEXT row |

The verifier ran a mutant copy of its own with four changes (body cap 8192, remote reading every
25 s, menu count from local entries only, API sent `Cache-Control: private`): 4 failures, one per
change (C3 body over cap, C8 two or three in 130 s, C5 counts equal report, C6 no-store).

**Items the verify report noted rather than failed:**
- `web/app.js` and `web/app.css` carry no line-ending pin: nothing done. Decision D6, decided by the
  operator on 2026-12-09, gives `.js` and `.css` no pin in `.gitattributes`, and `* text=auto`
  stores them LF; section 13 skips them as unpinned, as it should.
- C7's clock starts after `Invoke-DhAct` returns, after the act's snapshot of the watched folders, so
  the 3.7 s leaves the snapshot time out. Nothing changed here, since the margin to 10 s is wide and
  an edit now would need another verify round; the fix (start the clock before the act's snapshot)
  is carried into the W104.3 prompt as a suite change that phase makes while it extends the suite.

**Next phase's prompt:** `plan/prompts/W104.3-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.3 -PromptPath plan/prompts/W104.3-prompt.md`.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W104.3 (appended 2026-12-13, from `progress/phases/W104.3/artifacts/delivery-record.md`)

**Phase:** W104.3, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-13.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `bb55023`
("W104.3: the project page and the release"), pushed to `main` on `origin` and released as `v0.101.0`.
`git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.101.0` printed, after the
release:

```
bb55023e452ac189435f5c58c2b4b3606c7fbcdd	refs/heads/main
bb55023e452ac189435f5c58c2b4b3606c7fbcdd	refs/heads/release
bb55023e452ac189435f5c58c2b4b3606c7fbcdd	refs/tags/v0.101.0
```

Before the act it printed `main` at `fd4e507...`, `release` at `5af246f...` and no `v0.101.0`, as
`enact-record.md` records.

**What it produced:** in `plugins/keel-surfaces/skills/keel-dashboard/`, a page per project:
`wrappers/keel-dashboard.ps1` builds a model from each `status -Report` (`Set-KdModel`: me, people,
next, others, unowned, goals, nodes, phases with their gate verdicts, unfinished with reasons) and
serves it at `/api/project`, and serves `/api/doc` (`Send-KdDoc`), which takes a phase id and the
name `plan` or `prompt` only: a document name other than those two and a phase id not of the form
`W1.2` get 400; an unknown project, a phase not in the last report and a stored prompt path outside
the project folder get 404; a file is read up to 1 MiB. `web/app.js`, `web/index.html` and
`web/app.css` render the entries that need the operator, the tree (goals, then the plan's nodes, each
phase with its stage, kind badge, gate marks, owner, hand-over and reasons), the lanes with their need
arrows, and the side panel, opened by `#p=<project>&ph=<phase>`, every text put in with
`textContent`. `keel-state.ps1`'s `status -Report` gains `me` and `people` (decision D14, the
operator's, 2026-12-13), with no text form changed. `scripts/test-dashboard.ps1` gains a second
server session over eight scratch projects (103 cases in all). `SKILL.md` names the project page.
`CHANGELOG.md`'s `## marketplace 0.101.0 - 2026-12-13` entry covers W104.1 to W104.3.

**How it went:** grounding found that the report named no person for this machine, which checks C6
and C9 need; the operator chose to widen the report in this phase (D14, "proceed with
recommendation"). Plan review round 1 returned 6 findings, 1 in a measured fact (the fixtures could
not be left unordered with the current state tool, so one is built with the v0.85.0 tool); each was
resolved in `plan.md`. The suite's first runs failed two new rows for the suite's own reasons: C2 asked
for 10 phase lines where its fixture holds 9, and C12's write watch saw object files of a fixture's
bare origin change write time, because a local clone hard-links them and git re-touches an object it
writes again; C2 now compares every stored phase, the clones are made with `--no-hardlinks` and the
snapshot reads each file's own length and write time. A mutation pass (below) caught each of its five
mutants. `check-suite-docs.ps1 -Strict` ran clean over the fourteen suites (dashboard 102 cases,
0 failures). Verify round 1 returned INCONCLUSIVE with no FAIL (`verify-report-round1.md`) and noted
that no row reached the route's check on a stored prompt path, and that the CHANGELOG said "nine"
projects where eight pages are read; a row `C12-case-stored-prompt-outside` was added and caught a
mutant without that check, and the sentence now reads eight. Verify round 2 returned INCONCLUSIVE
with no FAIL (`verify-report.md`): eleven rows PASS and C8 INCONCLUSIVE by its post-enact
declaration. The human gate approved on 2026-12-13 ("proceed with recommendation", the
recommendation being "A. Approve: I do steps 1 to 4 and report each result").

**W104.3-C8, post-enact:** answered - PASS. The ls-remote above shows the tag and both branches at the
release commit `bb55023e452ac189435f5c58c2b4b3606c7fbcdd`. GitHub's suites run 49136652490 for that
commit concluded `success` (job `suites`: `success`), created 2026-12-13T16:50:59Z and updated
18:10:29Z, about 80 minutes; its log holds `dashboard suite: 103 case(s), 0 failure(s)` and ends
`clean`. `scripts/keel-release.ps1` previewed `git push --atomic origin HEAD:refs/heads/release
HEAD:refs/tags/v0.101.0`, and `-Apply` pushed it (`5af246f..bb55023 HEAD -> release`, `[new tag]
HEAD -> v0.101.0`).

**W104.3-C7, the time beside W104.2's 3.7 s:** a write to fixture `fone` reached the page 3.8 s
after the write ended (this session's run of 102 cases), 4.1 s (this session's run of 103 cases),
3.6 s (verifier round 1) and 3.8 s (verifier round 2). The clock now starts when the act's body ends,
before the act's snapshot of the watched folders, as the W104.3 prompt asked, so these include the
snapshot time W104.2's 3.7 s left out.

**The mutation pass** (`-AgainstServer`, each mutant a copy of the skill with one change; this
session's mutants in its scratch, the verifiers' under
`%USERPROFILE%\.keel\projects\keel\phases\W104.3\scratch\`):

| Mutant | Rows that failed |
|---|---|
| m1, the document route's guards removed | C12-case-dotdot, -absolute, -quarantine, -unknown-phase |
| m2, "(you)" dropped from the owner text | C2's case, C6-control-own-name |
| m3, merge-clash reasons hidden | C5-case |
| m4, `.short` set with `innerHTML` | C10-case (`#dashprobe` found) |
| m5, a Start span with a click listener | C6-case-no-start and its planted-Start control |
| m6, only the stored-prompt-path check removed | C12-case-stored-prompt-outside (both prompts served the quarantine marker, 200) |
| verifier round 1: workstream arrows and others' next marks removed | C3-case-lanes, C9-case-marks-equal-report |
| verifier round 2: the stored-prompt-path check removed | C12-case-stored-prompt-outside |

**W104.3-C11, the per-file counts** of W104.2-C4's search, as verifier round 2 took them, final
against HEAD `fd4e507`: `wrappers/keel-dashboard.ps1` 11 against 5, `web/app.js` 14 against 5,
`web/app.css` 2 against 1, `web/index.html` 0 against 0; every new hit a gate verdict read from the
report's stored state, the quarantine field from `list -Json`, a comment or a style.

**Items the verify reports noted rather than failed:**
- Round 1, no row reached `Send-KdDoc`'s check that a stored prompt path lies inside the project:
  repaired. The state tool takes any text for `-PromptPath`, so the check is reachable in real use;
  row `C12-case-stored-prompt-outside` registers the quarantine test file as two prompts and expects
  404 with no marker, and it fails on a copy without the check (m6 and the round 2 verifier's mutant).
- Round 1, the CHANGELOG's "nine scratch projects": repaired to "the page of each of eight scratch
  projects"; nine are registered, and the ninth's folder is deleted, so it has no report and no page.
- Round 1, the nine Start scans run before any side panel is opened: nothing done. The panel holds no
  control (`index.html`'s `aside#panel` is text, a link to the phase and a close button), and the
  verifier's search of `app.js` and `index.html` for `start` found only a comment and the status
  text `starting`.
- Round 1, `C3-control-need-removed` alone cannot catch missing workstream arrows: nothing done; the
  control shows a removed phase need removes its arrow, as C3 asks, and `C3-case-lanes` compares every
  arrow, workstream ones included, which the verifier's mutant confirmed.
- Round 2, whether the new row disturbs the rows after it: nothing to do. Every later control and the
  write-watch row (21 windows, no change) passed in the verifier's runs; a stored prompt path adds an
  actionable line only for a phase that is next, and W2.3 and W2.4 are never next.
- Round 2, `changes-keel.patch` is byte-identical to `git diff HEAD` at that time (135047 bytes): no
  action.

**Next phase's prompt:** `plan/prompts/W104.4-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.4 -PromptPath plan/prompts/W104.4-prompt.md`. It notes that
`keel-surfaces` reads 0.5.0 both before and after this phase, so W104.4-C1's version line alone does
not show the project page is present.

Docs impact: none

Remaining phases: unchanged

### Phase W104.5 - what the read-only page lacks (added by re-plan W108.1, 2026-12-23)

Four items come from the second report on issue 48 (epic E4, section 9) and the rest were marked keep
at W103.1 and not built by W104.3. The page stays read-only and the server still writes nothing: what
the page remembers is kept by the browser. For a project with quarantine on the folding is kept in the
page's memory alone and is lost at a reload, so this phase adds nothing about it to the browser's
profile (E4 D3). The page's address already leaves a project's name in the browser's history; that is
as W104.3 built it and is not changed here.
**SUPERSEDED 2026-12-23 (W104.5's plan review):** the last sentence, by D17, which was added after it: for
a project with quarantine on this phase does change the address, and W104.5-C13 checks it.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | a waiting phase says who it waits on and when to check again | W104.5-C1 |
| R2 | Goals, epics and workstreams fold; Goals folded at first; remembered per project | W104.5-C2, W104.5-C3 |
| R3 | the menu collapses and remembers it | W104.5-C4 |
| R4 | each next item is a link | W104.5-C5 |
| R5 | phase lines tinted by progress | W104.5-C6 |
| R6 | phase lines laid out for a narrow window | W104.5-C7 |
| R7 | the side panel resizes, remembers its width and closes on Esc | W104.5-C8 |
| R8 | suite rows, each shown able to fail | W104.5-C9 |
| R9 | a second release | W104.5-C11, W104.5-C12 |

W104.5-C10 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail** (each unmeasured until the phase runs; the controls are suite
rows):

- **W104.5-C1** - A fixture's waiting phase shows, on its tree line, the `waitingOn` and `reviewOn`
  its stored state holds. Control: after `clear-waiting` neither is shown.
- **W104.5-C2** - In a fresh browser profile Goals is folded and epics and workstreams are open. A
  click, Enter and Space each toggle a Goals, an epic and a workstream heading; a folded heading says
  how many items it hides, equal to the count in the report. Control: an unfolded heading says none.
- **W104.5-C3** - A fold survives a redraw caused by a state change and a page reload, and folding one
  project leaves another as it was. For a quarantine fixture a fold survives a redraw and not a reload,
  and neither `localStorage` nor `sessionStorage` holds a key or value naming the project. Control:
  the same search finds the name of a project without quarantine.
- **W104.5-C4** - The menu collapses and opens from the keyboard and by click, and a reload keeps the
  choice. Control: a fresh profile shows it open.
- **W104.5-C5** - Under "Next", each id in the report's `next`, `others` and `unowned` is a link: a
  phase's opens its side panel; a workstream's brings its heading into view, unfolding what hides it.
  Control: a fixture with nothing next shows no link.
- **W104.5-C6** - The computed background of a delivered line, of a line under way and of a planned
  line are three different values, and an abandoned line's equals the planned one's. Control: the row
  fails when the tint rules are removed.
- **W104.5-C7** - With the tree 680 px wide every phase line, a short one included, is laid out in
  rows: its id and short name on the first, its stage and gate marks starting lower, and nothing
  wider than the tree. At 1200 px a short line's id, name, stage and gate marks share one row.
  Control: the `v0.101.0` stylesheet keeps a short line in one row at 680 px, so the row fails there.
- **W104.5-C8** - Dragging the panel's edge changes its width, held between 360 px and 80% of the
  window; a reload keeps it; Esc closes the panel and drops the phase from the address. Control: Esc
  with no panel open leaves the address as it was.
- **W104.5-C9** - The whole suite passes. Run with `-AgainstServer` on the `v0.101.0` copy of the
  skill, it reaches its end, every new `-case-` row fails and no row that release passed fails. A new row that
  holds on that release too is named `-control-`.
- **W104.5-C10** - The diff of `keel-dashboard.ps1` against `v0.101.0` adds no call that opens or
  writes a file; the suite's `C12-case-server-writes-nothing` row passes; W104.2-C4's and W104.2-C13's
  searches, re-run, find no new read of a state file and no text parsed as HTML; the suite's no-Start
  row passes; nothing under `plugins/keel-workflow/` changes. Controls: as those checks' and rows'.
- **W104.5-C11** - `CHANGELOG.md` has the `## marketplace 0.102.0` entry; versions read `keel-surfaces`
  0.6.0, `keel-workflow` 0.93.0, marketplace 0.102.0; each statement in the entry holds when re-taken;
  the skill's description and `SKILL.md` match the page. (from D16)
- **W104.5-C12** - `git ls-remote origin` shows the tag `v0.102.0`, `release` and `main` at the release
  commit, and GitHub's suites run for it concluded `success`. `post-enact`: they exist only after the
  push.
- **W104.5-C13** - (added 2026-12-23, from D17) In a fresh browser profile, after a quarantine fixture's
  page and one of its phases are opened from the menu, from "Next" and by its coded address, and the
  browser is closed, no file of the profile's history or sessions holds the fixture's name; the coded
  address still opens the same project after the server restarts. Control: the same search finds the
  name of a fixture without quarantine, whose address keeps its name. The row fails on `v0.101.0`.

**Repos:** keel
**Due:** -
**Enact:** push to `main`, the tag `v0.102.0` and the `release` branch. **Reversible:** partial ·
**Observable:** yes
**Waiting risk:** none
**Risk:** low - read-only. The server changes in one place: it sends each phase's stored `reviewOn`
beside `waitingOn` (R1). The rest is the page.
**SUPERSEDED 2026-12-23 (W104.5's plan review):** "one place", by D17: the server also makes each project's
address code and takes it where it takes a name. It still opens and writes no further file (C10).
**Out of scope for this phase:** sessions, story and cost (W105, W106); project order, archive and
colour schemes (W107); a list that replaces the tree (W105's planning).

### Delivery record - W104.5 (appended 2026-12-23, from `progress/phases/W104.5/artifacts/delivery-record.md`)

**Phase:** W104.5, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-23.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `8e64854`
("W104.5: the dashboard page can be worked, not only read; keel-surfaces 0.6.0"), pushed to `main` on
`origin` and released as `v0.102.0`. After the release, `git ls-remote origin refs/heads/main
refs/heads/release refs/tags/v0.102.0` printed:

```
8e648545b99f42da1f0915485af08628e89aed65	refs/heads/main
8e648545b99f42da1f0915485af08628e89aed65	refs/heads/release
8e648545b99f42da1f0915485af08628e89aed65	refs/tags/v0.102.0
```

**What it produced:** in `plugins/keel-surfaces/skills/keel-dashboard/`, a project page that can be
worked: a waiting phase's line names whom it waits on and when to check again; Goals, epics and
workstreams fold; the menu hides; each id under Next is a link; phase lines are tinted by progress and
laid out for a narrow tree; the side panel resizes and closes on Esc; a project with quarantine on, or
whose setting cannot be read, is named by a code in the page's addresses (D17). The server sends each
phase's `reviewOn` and each project's `ref`, and still writes nothing. `scripts/test-dashboard.ps1`
gains a third browser session (133 cases in all). `keel-surfaces` is 0.6.0, the marketplace 0.102.0.

**How it went:** plan review round 1 returned 13 findings, resolved in `plan.md`. The first full suite
runs stopped at a new row holding a badly escaped quote; the row was repaired and both runs taken
again: 133 cases and 0 failures on the working tree, and 21 failures against `v0.101.0`, exactly the 21
new `-case-` rows. Verify round 1 returned FAIL on C11 alone (`verify-report-round1.md`): two
statements in the CHANGELOG entry did not hold. Those and two loose phrases were repaired. Round 2
returned INCONCLUSIVE with no FAIL (`verify-report.md`): C1 to C11 and C13 PASS, C12 INCONCLUSIVE by
its post-enact declaration. The human gate approved on 2026-12-23 ("proceed with recommendation").

**W104.5-C12, post-enact:** answered - PASS. The ls-remote above shows the tag, `release` and `main` at
the release commit. GitHub's suites run 51500002702 for that commit concluded `success` (job `suites`:
`success`), created 2026-12-24T03:24:00Z and updated 04:53:32Z, about 90 minutes; its log holds
`dashboard suite: 133 case(s), 0 failure(s)` and ends `clean`.

**Items the verify reports noted rather than failed:**
- Suite rows weaker than their check (C7's nothing wider than the tree, C8's panel drawn, C5's `next`
  link, a handed-over phase's tint, a restarted server's address without a code): nothing done. The
  verifiers' own probes covered each and found no fault.
- `SKILL.md` has two blank lines in a row after "The tints": nothing done, it changes no meaning.
- In round 1, a verifier's browser probe copied and printed rows of this machine's own browsing
  history, which Edge puts in a fresh headless profile. It deleted the copies; nothing of it is in a
  tracked file. The round 2 brief forbade it. Recorded as friction.

**Next phase's prompt:** none; no phase follows in this workstream, so its close-out is next.

Docs impact: none

Remaining phases: no phases remain

## 6. Out of scope

- Sessions from the page, the story and cost, and the W107 items: their own workstreams under E4
  (E4 D6, decided by the operator).
- A pin for `.js` and `.css`: D6, decided by the operator.

## 7. Open questions

- Whether GitHub's `windows-latest` runner has Edge at `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`:
  W104.2.
- How long `status -Report` takes on keel and on the largest one-person project: W104.1 times it
  (W104.1-C11); if keel's figure makes the page slow to follow a change, real use (W104.4) is where it
  is judged.

## 8. Process lessons

- **A sentence that reports a measurement is checked again like a change.** All three verify rounds
  that returned FAIL in this workstream failed on a written sentence, none on the page, the server or
  the state tool: twice at W104.0, on an absence claim about `status -Json` and then on its repair,
  which classed six matches after reading two of them, and once at W104.5, on two statements in the
  changelog entry. W104.1's second round was run for a changelog wording too. Before a verify round,
  read every match a sentence counts, and re-take every statement in the changelog entry. (W104.0
  friction 3 to 5, W104.1 friction 2, W104.5 friction 3.)
- **A check that nothing is written must first create the state in which the write would happen.**
  W104.2's probe found `GIT_OPTIONAL_LOCKS=0` enough to keep git from rewriting `.git/index`, because
  it never made a tracked file's stat stale; the suite's own row then staled `keel.json`, which the
  state tool's reading of `progress/` never looks at, and could not fail either. Once it staled a
  progress file, `git diff HEAD` was seen to write the index, and the server now also turns off
  `diff.autoRefreshIndex`. (W104.2 friction 2 and 3.)

## 9. Was it worth it

*Judged 2026-12-24 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goals W104 claims, G1 (a large project's plan survives sessions, compaction and months of gaps)
and G7 (several people can work on one project without overwriting each other); rung 1 is unavailable
because the charter has no *Why this is worth doing* section, and this broader standard is the weaker
test.

**Did it achieve what it was for? It was built as planned; whether it helps is not judgeable yet.**
The epic's done-means for W104, as amended, is met: the state tool reports as data what needs the
operator and why each phase is or is not next, and a released page shows the menu, the home list, the
tree, the lanes and the side panel. Re-taken at close-out, `git ls-remote` shows `release` and
`v0.102.0` at `8e64854`, and GitHub's suites run 51500002702 on that commit succeeded. But no
record shows the page used for real work: the real-use phase was abandoned (D15) in favour of one
trial at the end of W107. Nothing here shows that G1 or G7 holds better than before; that trial is
where it is judged.

**Is the order still right?** Yes: W105 (session history and cost) next, then W106 and W107, then W94,
W95 and W100, as placed. What changed: W105 and W106 can both start now, and the wait for evidence of
use is the known cost of E4 D13. S0218, which W104.1 fixed, is still open in the queue with its issue;
closing it is an outward act for the operator to approve. Nothing is proposed for dropping.
