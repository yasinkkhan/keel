# W108.1 - plan: the dashboard re-planned around one trial at the end

Kind `replan`, in a planning workstream. Documents amended: `plan/epics/E4_local-web-dashboard.md`
and `plan/workstreams/W104_read-only-local-web-dashboard.md`. Basis: the operator's answer B of
2026-12-23 (`investigation.md`).

## Changes

1. **The epic**, added lines only: rows D13 to D16 below D12; a new section 9 at the end. (Texts A, B)
2. **The W104 spec**, added lines only: a second `keel:phases` line below the first; rows D15 and D16
   below D14; an amended phase table at the end of section 4; the W104.5 block at the end of section
   5, above section 6. (Texts C to F)
3. **State rows, at enact, after the human gate**, in this order:
   - `abandon -Phase W104.4 -Detail "<reason>"`
   - `add-phase -Phase W104.5 -Scope '<scope cell of text E>' -Actor agent -RunOrder 5 -Repos keel -Owner p-3f0f`
   - `revise-workstream -Id W107 -Title "The dashboard's unbuilt items: project order, archive, a session with no phase, colour schemes; then one trial of the whole dashboard"`
   - `revise-phase -Phase W107.0 -Scope "Plan W107 - <that title>"`, whose stored scope is a copy of the
     old title
   - `revise-workstream -Id W105 -Needs W104` and the same for W106: re-declared, because W104 gains a
     phase after the need was declared.
4. **At record:** `plan/prompts/W104.5-prompt.md` written and registered; the delivery record's
   pointer under the epic's ledger amendments; the index rebuilt; commit and push to `main`.

Nothing under `plugins/` or `scripts/` changes.

## Rows to register

| Phase | Run order | Kind | Actor | Repos | State action |
|---|---|---|---|---|---|
| W104.4 | 4 | deliver | self | none | `abandon` |
| W104.5 | 5 | deliver | agent | keel | `add-phase` |
| W107.0 | 0 | plan | agent | none | `revise-phase -Scope` |

## Held phases

None: W108 holds no other phase, and a re-plan in a planning workstream holds no other workstream's.
W104.4's prompt stays as written.

## Checks

- **W108.1-C1** - every amendment is an appended, dated, labelled row and nothing above it is rewritten (the spec's diff against the commit before the phase adds lines only, outside the phase table);
- **W108.1-C2** - no delivered phase's plan text or delivery record changes;
- **W108.1-C3** - every check written from an amended decision has its amended text recorded by check id;
- **W108.1-C4** - each held phase is named with the stage it resumes at, and no held phase's prompt is rewritten (the amended spec outranks it);
- **W108.1-C5** - the rows to revise equal the amended table, both ways (post-enact half answered at record);
- **W108.1-C6** - run orders stay unique;
- **W108.1-C7** - the next runnable phase after the re-plan is named by declared run order.

## Review round 1

Ten findings, none for the operator, all repaired above: the quarantine folding's stated effect was
false (per-tab storage reaches the disk); W104.5-C7 held on the released page; W104.5-C10 named a
search that sees no write; the risk line missed the server change; two lessons and the archive row
had lost a part; the marks were not all defined; two judgements stayed with the abandoned trial;
W107.0's scope copied the old title.

The dispatch close named `plan.md` and `investigation.md` as written while the reviewer was out: both
writes are this session's own repair, made before the close was run.

## Verify round 1

C3 failed: D16 did not name every check written from W104 D7. Repaired, with three omissions the
report noted: the installed copy in D13's trial, and two details of the second report in section 9.

## Texts

### A. Epic, rows below D12

~~~A
| **D13** | 2026-12-23 | Amends D7 and the "done" of section 1: the dashboard gets one trial, a `self` phase that ends W107, after everything in section 9 that applies is built. No other build workstream ends with real use. Each still ships as its own release. The trial carries what the four trials asked for: at least two sittings on separate days over the operator's own projects, from an installed copy whose version is named, two page sessions in two projects at once, what the page showed wrong, missed and got right, and each defect filed as a signal. It also judges what W104 left to its own trial: how the page looks at other widths and in browsers other than Edge, and whether it follows a change fast enough on keel. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-23, choosing option B in their own word ("B"). Rejected: A, a small build phase and then the trial of the read-only page, which was recommended; C, the trial at once. Cost kept: a problem in the basic page surfaces only after three more parts stand on it. |
| **D14** | 2026-12-23 | The second report on issue 48 is placed item by item in section 9, which each of W104, W105, W106 and W107 plans from beside section 4. | **Proposed by the planning session**, following D13. The report is a downstream copy's; its source is not public, so each technical claim in it is re-measured on this machine by the workstream that uses it. |
| **D15** | 2026-12-23 | Two items wider than section 1 are not yet in any workstream and are put to the operator at W107's planning: a plain session started in any existing folder, and a new project started from the home page. | **Proposed by the planning session.** The first lets whoever holds the page's key start Claude anywhere on the machine, where the plan so far stops at a project's own folder; that is a risk for the operator to weigh. |
| **D16** | 2026-12-23 | W104 ships twice: marketplace 0.101.0, and a second release with W104.5. | **Proposed by the planning session**, reading D7's release half as one release per finished slice. |
~~~

### B. Epic, new last section

~~~B

## 9. The second report on issue 48, placed (added 2026-12-23 by re-plan W108.1)

The report is a comment on issue 48 dated 2026-12-23. "Keep" means as reported; "adapt" says what
keel changes, or which part keel's page already has; "ask" means in no workstream until the operator
decides (D15); "left out" means not built. No item was already there whole; "Next" was in part.

### What the copy gained

| Item | Mark | Where | What keel does |
|---|---|---|---|
| A waiting phase shows when to check on it again | adapt | W104.5 | shows who it waits on too |
| The left menu collapses and remembers it | keep | W104.5 | |
| Goals start folded | keep | W104.5 | with the folding W103.1 marked keep and W104.3 did not build |
| Next, per project, taking you to it | adapt | W104.5 | "Next" is there; its entries become links, each other person's and unowned ones included |
| Story boxes start folded | keep | W105 | |
| Context used on each card, with compactions and the peak, no percentage | keep | W105 | |
| One view of the plan: sessions by day, a Next marker, unfinished phases in run order | adapt | W105 | a phase started and then moved later by a re-plan is drawn at its new place, marked started; keel orders workstreams, not only phases, and has owners; whether the list replaces the tree is put to the operator at W105's planning |
| Sessions shown with the phases they touched; the rest one per line | keep | W105 | this machine's sessions only, in a shared project |
| Mode, model and effort on every card and panel | keep | W105 cards, W106 panel | |
| The model list read from Claude Code's `initialize` answer, with each model's effort levels | keep | W106 | |
| What a stopped session was doing | keep | W106 | |
| Controls only where they work; a refusal beside its control; End in one click; "done in session" | keep | W106 | End in one click replaces the confirm in the first report |
| Long messages whole; every other cut says how much it left out | keep | W106 | |
| Answering questions from the reply box, one box per question | keep | W106 | |
| Up to 20 pasted images per message | adapt | W106 | needs a body cap of its own beside D8's |
| The open session gets the whole panel; the reply box grows; buttons read Start and Continue | keep | W106 | |
| Page sessions told they run in the page, and how to restart there | keep | W106 | |
| The new-session box takes images too | keep | W107 | |
| Plain sessions in any existing folder | ask | W107 | D15 |
| A new project from the home page | ask | W107 | D15; keel's entry would be its own project planning |
| The external per-ticket pipeline | left out | none | section 2 |

### What the first report listed as not built

| Item | Mark | Where | What keel does |
|---|---|---|---|
| Project order, by grip or arrow keys | keep | W107 | the home list follows it |
| Archive a project | keep | W107 | page only, as section 2 says; its needs-attention entries stay on the home list, labelled "archived", so archiving never hides owed work |
| An unplanned session in a project | keep | W107 | a first message that is exactly a phase's start words is refused |
| Colour schemes, three dark and two light | keep | W107 | every colour a custom property; a borrowed palette only under its licence, with its notice |
| A real-use phase | adapt | W107 | once, at the end (D13) |
| Budgets and caps, a pause control, comments on plan text, stages driven by buttons | left out | none | section 2; the copy has not built them either |

### What the copy learned

| Lesson | Where |
|---|---|
| Prove each new suite row can fail: run the changed suite against the previous release's server and page | every build phase from W104.5 |
| Write new rows to read an older server's answer without a strict-mode error | every build phase from W104.5 |
| Keep polls off slow reads; read a file again only when its size or time changes; read a grown transcript from where the last read stopped | W105, W106 |
| Context used comes from the last main-thread response; a `compact_boundary` record resets it; the window size is never in a transcript | W105 |
| `entrypoint` is `sdk-cli` for a headless start and `cli` for a terminal one; after a restart a stopped page session is found by that and an exact match of its first prompt | W105, W106; answers section 7's question once re-measured here |
| `--resume` appends to the same file, `--fork-session` makes a second | W105, W106 |
| Remove every `CLAUDE*` variable and `NO_COLOR` from a hosted session's environment; in the suite, any marker variable too | W106 |
| An unknown flag is refused before anything starts, so a start that reaches `init` and a `result` proves its flags; a made-up flag is the control | W106 |
| A process ending is not the work finishing: read the state from the transcript's tail, counting only `user` and `assistant` records, since others (`last-prompt`, `cost-state`) are written after the last message | W105, W106 |
| Never cut message text silently | W106 |
| Ask the CLI for its models off the request loop, with a timeout, and with a switch that keeps the suite off the real CLI | W106 |
| `ConvertTo-Json -Depth` flattens an array at its limit; `,array` returns are wrapped twice by `@()` callers; helpers that unroll hide shape bugs | every build phase from W104.5 |
| A claude.ai connector can hide a plugin's MCP server in a headless session; check `init`'s server list, and deny the connector by name with `--settings '{"deniedMcpServers":[...]}'` | W106 |

**Done means, amended (D13):** W104 no longer needs a real-use phase, and also needs W104.5 released.
W105 and W106 need no real-use record. W107 also needs the trial of the whole dashboard recorded.
~~~

### C. Spec, second marker line

~~~C
<!-- keel:phases W104.1,W104.2,W104.3,W104.5 run=W104.1,W104.2,W104.3,W104.5 - amended 2026-12-23 by re-plan W108.1 (D15, D16); the line above is the plan as first written -->
~~~

### D. Spec, rows below D14

~~~D
| **D15** | 2026-12-23 | Amends D1: W104.4 (real use) is abandoned unstarted, and W104.5, which adds what the read-only page lacks, is W104's last phase. Checks written from D1's real-use phase: **W104.4-C1**, **W104.4-C2**, **W104.4-C3** and **W104.4-C4** are withdrawn here; the trial that ends W107 is planned with checks that ask the same of the whole dashboard. What sections 2 and 7 leave to W104.4 (other widths and browsers; whether the page is slow to follow a change) goes to that trial, and the status line's "W104.4 next" is read as W104.5. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-23, choosing one trial after everything is built (E4 D13). |
| **D16** | 2026-12-23 | Amends D7: W104 cuts a second release at W104.5's enact, `keel-surfaces` 0.6.0 and marketplace 0.102.0; `keel-workflow` stays at 0.93.0. Checks written from D7: **W104.1-C9**, **W104.2-C11** and **W104.3-C7** belong to delivered phases and are unchanged, as is **W104.3-C8**, which reads the first release's tag; the second release has checks of its own, W104.5-C11 and W104.5-C12. | **Proposed by the planning session**, from E4 D16. New page behaviour is a minor bump; the state tool does not change, since the stored state it reports already holds each phase's review date. |
~~~

### E. Spec, end of section 4

~~~E

#### Phase table as amended by re-plan W108.1, 2026-12-23 (D15, D16)

The table above is the plan as first written. From 2026-12-23 the phases are:

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W104.1**, **W104.2**, **W104.3** | Delivered; scopes as in the table above | agent | keel | - | as above | done |
| **W104.4** | Abandoned unstarted (D15) | self | - | - | none | none |
| **W104.5** | What the read-only page lacks: a waiting phase says who it waits on and when to check again; Goals, epics and workstreams fold, Goals folded at first; the menu collapses; each next item is a link; phase lines tinted by progress and laid out for a narrow window; the side panel resizes and closes on Esc; suite rows; a second release | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/`, `scripts/test-dashboard.ps1`, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated, the tag `v0.102.0` and the `release` branch | push to `main`, the tag and `release`; read GitHub's suites run |

**Run order as amended: W104.1 (1), W104.2 (2), W104.3 (3), W104.5 (5).** The next runnable phase is
**W104.5**.
~~~

### F. Spec, end of section 5

~~~F
### Phase W104.5 - what the read-only page lacks (added by re-plan W108.1, 2026-12-23)

Four items come from the second report on issue 48 (epic E4, section 9) and the rest were marked keep
at W103.1 and not built by W104.3. The page stays read-only and the server still writes nothing: what
the page remembers is kept by the browser. For a project with quarantine on the folding is kept in the
page's memory alone and is lost at a reload, so this phase adds nothing about it to the browser's
profile (E4 D3). The page's address already leaves a project's name in the browser's history; that is
as W104.3 built it and is not changed here.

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

**Repos:** keel
**Due:** -
**Enact:** push to `main`, the tag `v0.102.0` and the `release` branch. **Reversible:** partial ·
**Observable:** yes
**Waiting risk:** none
**Risk:** low - read-only. The server changes in one place: it sends each phase's stored `reviewOn`
beside `waitingOn` (R1). The rest is the page.
**Out of scope for this phase:** sessions, story and cost (W105, W106); project order, archive and
colour schemes (W107); a list that replaces the tree (W105's planning).

~~~

## 8. Process lessons

- 2026-12-23: a check drafted for work that extends a released page is first tried against that
  release. W104.5-C7 as first drafted already held on the `v0.101.0` stylesheet, its control
  included, so it could not have shown the narrow layout missing; the plan reviewer found it by
  rendering two lines, which the drafting session could have done.

## 9. Was it worth it

Judged 2026-12-23 at the close of W108.

**Did it achieve what it was for?** Yes. The standard is the charter's *What "done" means* (rung 2):
the charter has no *Why this is worth doing* section, and a planning workstream claims no goals, so
W108 is judged against what its scope planned. The epic's section 9 places each reported item, W104.5
is registered and next with its prompt, and W107 carries the one trial. That is a weak test: it shows
the plan was written, not that it is the better plan.

**Is the order still right?** Yes. What changed: the dashboard has no real use until W107 ends, so the
closes of W104, W105 and W106 cannot judge from use whether it is worth having; that waits for the
trial. The highest-value next thing is W104.5. Nothing is proposed for dropping.
