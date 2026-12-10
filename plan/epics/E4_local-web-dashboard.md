# E4 - keel has a local web dashboard

**Status: PLANNING - 4 of 4 build areas decomposed.** · **Created:** 2026-12-09 · **Last updated:** 2026-12-09

**Groups:** the dashboard investigation and the build workstreams it decides: a read-only page of the plan, the session history and cost, sessions started from the page, and the items the copy never built
**Parent:** project root
**Goals served:** G1, G7
**Source:** issue 48 on `yasinkkhan/keel` (issue 40 re-filed into it), a report from a downstream
copy of keel that built and used a dashboard through eleven releases; accepted as this epic at W101.1
(`record/W101/W101.1-triage.md`, "The dashboard request" and Q1); investigated and decomposed at
W103.1, whose `progress/phases/W103.1/artifacts/investigation.md` holds the measurements, the full
keep, adapt or drop table and the six questions put to the operator with their answers.

---

## 1. What "done" means for this epic

One command on this machine starts a local page, bound to 127.0.0.1 and opened with a key made at
each start, that shows every keel project's plan, as a tree and as lanes, and one list of what needs
the operator across all projects, everything read through the state tool. The page also shows each
workstream's session history and each phase's cost at list price; starts, answers and reopens a
phase's Claude session; and offers the four items the copy never built. Each of the four build
workstreams ships as its own release and ends with a phase of real use.

Not part of done: the items section 2 leaves out.

## 2. Scope boundary

- **Left out:** budgets and caps, a pause control, commenting on plan text, and stages driven by
  buttons, which the copy never planned either; and the copy's phase type that handed work to an
  outside per-ticket pipeline, which keel does not have. Both decided by the operator, Yasin Khan
  (p-3f0f), at W103.1's Q6, approving the split that listed them as left out.
- **Archiving a project** (W107) hides it on the page only and changes nothing in the project; it is
  distinct from `conclude-project`, which stays the state tool's own act. Decided by the operator,
  Yasin Khan (p-3f0f), Q6.
- **What the server writes** is D11 below, proposed by the planning session: its own settings file
  only. That is a design rule, not an exclusion the operator was asked about.

## 3. Inventory - what exists that this must account for

**Measured 2026-12-09, by W103.1's grounding and four fresh advisors** (keel-workflow 0.92.0,
marketplace 0.100.0):

- **State, two storage shapes, one model.** A one-person project's state is one file,
  `%USERPROFILE%\.keel\projects\<slug>\state.json`; a project sharing its progress keeps a tree under
  `progress\` (project, people, goals, nodes, a folder per phase with `phase.json`, `run.json`, one
  entry file per gate verdict, friction, question, correction and cap lift, its artifacts, closed
  workstreams folded into `closed\`, acks). The wrapper's `Read-State` loads either into the same
  object of twelve top-level keys. The order between workstreams is a decimal `order` key on each
  placed node or phase, sorted at read time. State home follows `USERPROFILE`; no override variable.
- **Reading through the wrapper.** `status -Json` prints the whole assembled state for either shape
  and exits before the remote reading: 4.95 s on keel (30 phases), 1.18 s on the largest one-person
  project (126 phases). Plain `status` took 9.2 s on keel, of which one `git ls-remote` is 1.6 to
  1.8 s by the wrapper's own comment, and about 2 to 2.6 s on one-person projects; a bare
  `powershell.exe` start 0.21 s. `status -Json` is not in the verb list.
- **What needs the operator.** Every line `status` marks as asking for something prints through one
  helper, and `status -Actionable` prints exactly those: concluded, linked worktree, keel-version
  warning, behind the remote, progress not committed, after-a-merge clashes, dropped fields, patches
  stored as text, a person listed by computer name, unclaimed goals, no run order, unplaced work, an
  ambiguous next, a missing brief, revised or abandoned needs, a stale handoff, a moved verify
  binding, a dispatch never closed, STOP, OVERDUE, CHASE, unpushed commits, git not found, outward
  acts blocked, open signals, items received. Two of them (behind, unpushed) need the network.
- **Why a phase is not next:** finished (delivered, abandoned, handed-over); no run order; an unmet
  phase need; an unmet workstream need; held by an open re-plan; waiting; not this person's; a merge
  clash; a tie across workstreams; the order walk, which also names `plan W<n>` and `close W<n>`.
- **Shared projects.** `next:` is this machine's person's (matched by machine code against
  `progress\people\`), with `others:` and `unowned:`; anyone else's work on a phase is refused at exit
  88. One person is registered today.
- **Quarantine.** Three of the six projects on disk have quarantine on. Charter P23 keeps sensitive
  source material in `%USERPROFILE%\.keel\quarantine\<project>\`, redacted at extraction; the wrapper
  keeps such a project's whole progress on the machine.
- **Where it ships.** `keel-surfaces` holds two skills and no scripts; no plugin ships html, js or
  css. The commit check's ASCII rule reads `.ps1` only; `.html` is pinned `lf`, `.js` and `.css` are
  unpinned. No suite drives a browser or starts a listener.
- **Claude Code 2.1.331.** Transcripts under `%USERPROFILE%\.claude\projects\<the project path,
  every non-alphanumeric character as ->\<session id>.jsonl` carry per-response usage with the
  5-minute and 1-hour cache split, message id, request id, model, timestamp and session id. The help
  lists `-p`, stream-json input and output, `--session-id`, `--resume`, `--permission-mode`,
  `--model`, `--effort`, `--setting-sources`, `--strict-mcp-config` and `--max-budget-usd`.
- **The copy's features**, each marked keep, adapt or drop with its reason: the table in
  `progress/phases/W103.1/artifacts/investigation.md`, "Each feature of the copy". In short: the
  server, guard, settings file, cost and session panel are kept; the state reads, menu, attention,
  tree, lanes, side panel, story and readiness are adapted to keel's state and to reading through
  the wrapper; the never-planned items and the outside pipeline are dropped.

**Not enumerated**, each with the workstream that settles it:

- The copy's source: not public, so its figures (releases, cases, sizes) are the issue's. No owner.
- Whether `--permission-prompt-tool stdio` still works on 2.1.331: the help names the flag only inside
  `--permission-prompts` and nowhere says "stdio". W106.
- What entrypoint a page-started session's transcript carries, which reopening depends on: none of
  this project's transcripts was started headless. W106.
- Whether the browser honours "do not keep a copy" for the page's responses. W104.
- How long a change takes to reach the page end to end. W104.
- Transcripts written on other machines in a shared project, which this machine never holds. W105.

## 4. Decomposition ledger

| Area | Status | Goals | Blocked by | Notes |
|---|---|---|---|---|
| The investigation and decomposition | `W103` | none (a planning workstream declares none) | none | W103.1 |
| Read-only dashboard | `W104` | G1, G7 | none | first build; changes the state tool too |
| Session history and cost | `W105` | G1 | W104 | needs W104's server and page |
| Sessions from the page | `W106` | G1, G7 | W104 | needs W104's server and readiness |
| The items the copy never built | `W107` | G1 | W106 | a session with no phase uses W106's runner |
| Budgets, caps, pause, plan comments, button-driven stages | `EXCLUDED` | none | none | never planned by the copy; decided by the operator, Yasin Khan (p-3f0f), Q6 |
| Hand-off phase type to an outside ticket pipeline | `EXCLUDED` | none | none | keel has no such phase type; decided by the operator, Yasin Khan (p-3f0f), Q6 |

**Done means, per row:**

- **W103:** this document written, and W104 to W107 registered and placed.
- **W104:** the state tool reports, as data, what needs the operator and why each phase is or is not
  next; a released page serves the menu, the home list, the tree, the lanes and the side panel
  behind the guard; a free headless-browser suite passes; a real-use phase is recorded.
- **W105:** a released page shows each workstream's sessions by day and each phase's list-price cost
  from this machine's transcripts; real use is recorded.
- **W106:** a released page starts, resumes and reopens phase sessions and answers their permission
  prompts and questions; paid test rows run only under `-Live`; real use with two sessions in two
  projects at once is recorded.
- **W107:** a released page offers drag-and-drop project order, a page-only archive, a session with no
  phase and colour schemes; real use is recorded.
- **Each EXCLUDED row:** nothing is built.

**Decomposed 4 of 4 build areas.** Nothing is left `NOT-DECOMPOSED`. The next item is closing W103,
then W104's planning phase, W104.0.

**Ledger amendments:**

- 2026-12-09: W103.1 delivered; record `progress/phases/W103.1/artifacts/delivery-record.md`.

## 5. Workstream manifest

| Workstream | Goals | Finishes independently? | Blocked by | Mostly which actor? |
|---|---|---|---|---|
| **W104** read-only dashboard | G1, G7 | yes | none | agent, ending with a `self` real-use phase |
| **W105** session history and cost | G1 | no - needs W104 | W104 | agent, ending with a `self` real-use phase |
| **W106** sessions from the page | G1, G7 | no - needs W104 | W104 | agent, ending with a `self` real-use phase |
| **W107** the items the copy never built | G1 | no - needs W106 | W106 | agent, ending with a `self` real-use phase |

The order between workstreams is the state's: this document holds no order of its own. Below is a
copy of `keel-state.ps1 order`'s output on 2026-12-09, taken at W103.1's enact step right after the
registrations; `order` is the authority from then on.

```
KEEL: order of keel - 8 unfinished workstream(s), 0 placed phase(s)
  #1   W103   The dashboard investigated and planned    (E4)    next item: W103.1
  #2   W104   A read-only local web dashboard of ev...  (E4)    next item: W104.0
  #3   W105   The dashboard shows each workstream's...  (E4)    next item: waits on W104
  #4   W106   Phase sessions started, answered and ...  (E4)    next item: waits on W104
  #5   W107   The dashboard's unbuilt items: projec...  (E4)    next item: waits on W106
  #6   W94    Keel developed from a second machine,...  (E3)    next item: W94.0
  #7   W95    The old records frozen and archived       (E3)    next item: waits on W94
  #8   W100   The skills sized to their readers, wi...  (root)  next item: W100.0
```

## 6. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-09 | Everything through the state tool: the page asks it for each project's state, and the state tool also reports, as data, what needs the operator and why each phase is or is not next. The page checks every 2 s whether a progress file was written and asks again only then. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A put to them on this point at W103.1's Q1 ("proceed with recommendation"). Charter P3 names "any code path that reads gate status from anywhere but the wrapper" as a violation. Rejected: B, the copy's own reader of the files held to `status` by a suite; C, state through the tool with holds and attention worked out on the page. Cost kept: the first build is also a keel-workflow release, and a change reaches the page a few seconds after it is written. |
| **D2** | 2026-12-09 | A shared project's page shows every phase with its owner; this person's next is marked and each other person's next named; Start is offered only on this person's own phases, others showing "owned by <name>"; on a machine no person is registered for, everything is shown, no Start is offered, and the page says why. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A put to them at Q2 ("proceed with recommendation"). Rejected: own phases only; Start on any phase, which the state tool would refuse at the session's first step. |
| **D3** | 2026-12-09 | Projects with quarantine on are shown like any other, with a quarantine badge; the page never opens the quarantine folder; it tells the browser not to keep copies of what it shows. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A put to them at Q3 ("proceed with recommendation"). Everything shown already sits in plain files on this machine, and the page sends nothing off it. Rejected: plan only, no documents or session text; left off the page. |
| **D4** | 2026-12-09 | The home list holds every line `status -Actionable` prints, as the state tool reports it, plus phases waiting at the human gate and page sessions waiting on an answer; the two readings that need GitHub are taken at most once a minute and on a button. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A put to them at Q4 ("proceed with recommendation"). One definition of what needs the operator, the state tool's. Rejected: the copy's five kinds only; no GitHub readings. |
| **D5** | 2026-12-09 | The dashboard ships as a third skill in `keel-surfaces`, with its server script and web folder. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A put to them at Q5 ("proceed with recommendation"). Charter P12 turns a new plugin down by default. Rejected: a plugin of its own; inside `keel-workflow`, which every session loads. |
| **D6** | 2026-12-09 | Four build workstreams, W104 to W107, with W105 and W106 needing W104 and W107 needing W106; archiving page-only; the two exclusions of section 2; and the order W103, W104, W105, W106, W107, then W94, W95, W100. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving the split and option A put to them at Q6 ("proceed with recommendation"). None of W94, W95 or W100 touches what the page reads or builds. Rejected: the read-only page first, then the older work, then the rest; the older work first. |
| **D7** | 2026-12-09 | Every build workstream ships as its own release and ends with a `self` phase of real use. | **Proposed by the planning session**, from issue 48's rule ("one release per slice") and lesson ("real use found what the suite could not"). |
| **D8** | 2026-12-09 | The copy's guard is kept whole: loopback only; a per-start key in the URL fragment; Origin, token header and `application/json` on every POST and on the session route; body caps; 405 on other methods; no CORS; message text never parsed as HTML. | **Proposed by the planning session**, from issue 48, "Server and security model" and "Rules that held". |
| **D9** | 2026-12-09 | The free suite drives headless Edge with a stand-in `claude.exe` under a scratch `USERPROFILE` and runs with the other suites; paid rows run only under `-Live`, fenced. | **Proposed by the planning session**, from issue 48, "Rules that held". |
| **D10** | 2026-12-09 | The copy's lessons go into every build workstream's planning: no raw sockets; drive a new headless tab, not the first; repair a flaky row only once its failure rate is measured before and after; stop the server by its process; write no figure a release does not need in its prose. | **Proposed by the planning session**, from issue 48, "Lessons". |
| **D11** | 2026-12-09 | The server writes only its own settings file, outside every project, to a temp file then replaced; it never writes a project's state, a transcript or a project folder. Sessions it starts are Claude sessions and write as any session does. | **Proposed by the planning session**, from issue 48, "Rules that held", and charter P15 (state written only through `keel-state.ps1`). |
| **D12** | 2026-12-10 | Amends D1: the once-a-minute GitHub reading D4 allows is a whole fresh report, and the page replaces every line of that project with it, so a line that changes with no progress-file write (the not-committed warning after a commit, an OVERDUE or CHASE line once a date passes) is at most about a minute old. D1's 2-second check stays as written. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-10, approving option A put to them at W104.0's plan gate ("A, proceed with recommendation"; the question as put is in `progress/phases/W104.0/artifacts/plan.md`). W104.0's second plan review found those lines change with no progress-file write. Rejected: B, also re-reading when a git file or the date changes; C, D1 alone. Cost kept: each reading takes about 9 s on keel (plain `status`, measured at W104.0). |

## 7. Open questions

- Whether `--permission-prompt-tool stdio` works on the installed Claude Code: W106.
- What entrypoint a page-started session's transcript carries, for reopening: W106.
- Whether the browser honours "do not keep a copy": W104.
- How long a change takes to reach the page end to end: W104.
- How the story and cost treat a shared project whose other machines' transcripts are not here: W105.
- `.js` and `.css` have no line-ending pin in `.gitattributes` (`git check-attr eol` reads
  `unspecified` for both), so the commit check's line-ending section skips them. Whether to pin them
  changes what that check refuses, and is put to the operator at W104's planning, against charter P13.

## 8. Session log

| Date | Covered | Left open |
|---|---|---|
| 2026-12-09 | W103.1: inventory measured; six questions put to the operator and answered; 4 of 4 build areas decomposed into W104 to W107 | section 7 |
