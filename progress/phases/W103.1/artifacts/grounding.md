# W103.1 - grounding

Phase: W103.1, kind plan, in planning workstream W103 under epic E4 ("keel has a local web
dashboard"). No prompt was written for it: its brief is its scope line, the W101.1 triage record
(`record/W101/W101.1-triage.md`, section "The dashboard request" and Q1) and issue 48, which carries
the copy's design. Procedure: `keel-plan-epic`; checks: the four fixed checks of a planning
workstream's phase (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`).

Measured: (2026-12-09, local time UTC-5)
- `keel-state.ps1 status` (exit 0): next is W103.1 [plan]; W103 is #1 in the order, then W94, W95
  (waits on W94), W100; 12 open signals, all pushed; no STOP, OVERDUE or CHASE line; handoff
  `plan/handoffs/p-3f0f-run-w103-1-the-dashboard-investigation-that-plan.md`.
- `keel-state.ps1 tree`: E4 [epic] "keel has a local web dashboard" -> G1,G7, groups line "the
  dashboard investigation and the build workstreams it decides: a read-only page of the plan, the
  session history and cost, sessions started from the page, and the items the copy never built",
  order from #1; it holds W103 [workstream, planning] and W103.1 only. G1 and G6 carry the stored
  label UNADDRESSED. No `plan/epics/` file exists for E4 (`ls plan/epics` holds none named E4).
- Issue 48 (`gh issue view 48 --repo yasinkkhan/keel`, exit 0): OPEN, 0 comments, title "[signal:gap]
  keel has no dashboard: a local web page for the plan, what needs you, and sessions started from
  it"; its body is the brief (server and guard, menu and attention, tree, lanes, side panel, story,
  cost, sessions from the page, five unbuilt items, seven questions keel must work out, rules that
  held, lessons, suggested start). Issue 40 fetched too (closed, re-filed into 48 at W101.1).
- GitHub's suites run for the W102 close-out (48440546261, commit 079767d): `in_progress` at
  00:45Z; a background `gh run watch` waits on it. `git ls-remote origin refs/heads/main` prints
  d751606, equal to local HEAD.
- `keel-state.ps1 list`: 11 projects, 5 marked [PATH MISSING]; keel prints "shared: its progress is
  in its repo", the others "n/m phases delivered".
- State shapes, opened: a one-person project is one file,
  `%USERPROFILE%\.keel\projects\<slug>\state.json` of a one-person project with quarantine on (17 phases), top-level keys `schema, project,
  root, title, created, updated, plannedUnder, status, goals, nodes, phases, versionAcks`, phases an
  array whose items carry `gates` as an object keyed by gate name and `friction` inline. A shared
  project (keel) holds `progress/project.json` (schema 2), and folders `acks closed goals nodes
  people phases`; a phase is a folder, `progress/phases/W102.2/` holding `artifacts friction gates
  questions`, `phase.json` (definition, with `owner`, `needs`, `continues`, `kind`, `by`, `machine`,
  `at`) and `run.json` (stage, waiting, iterations); `gates/` holds one folder per gate. The keel
  project's old one-file state sits beside as `state.json.shared-2026-12-01`.
- Status cost, timed with `Measure-Command` in PowerShell 7 calling `powershell.exe -NoProfile`:
  keel (shared, reads the remote) 9.2 s; a one-person project of 126 phases 2.6 s; the 17-phase one above 2.01 s;
  a bare `powershell.exe` start 0.21 s. Polling `status` every 2 s, as the copy polled its stamp
  route, is not possible at these costs.
- The wrapper's verb list (no arguments, exit 0) has no verb that prints state as JSON; it is
  10557 lines.
- `plugins/keel-surfaces/skills` holds `keel-documents` and `keel-tracker`, each a lone `SKILL.md`;
  the plugin has no scripts folder.
- Claude Code transcripts for this project are under
  `%USERPROFILE%\.claude\projects\<the project path, every non-alphanumeric character as ->\` (36 `.jsonl` files and session
  folders); other folders there are named from scratch and worktree paths. `claude --version`
  prints `2.1.331 (Claude Code)`.
- `git check-attr eol` pins `progress/phases/W103.1/artifacts/*.md` and `plan/epics/*.md` to `lf`.

Not read:
- The copy's source: issue 48 says it is not public, so every figure about the copy (eleven
  releases, 211 cases, server and page sizes) is the issue's, unmeasured here.
- The wrapper's code paths for assembling shared progress, the status attention lines, quarantine
  handling and the design charter's rules: these are investigation questions, sent to advisors at
  gate 2 rather than settled here.
- Claude Code's headless stream-json protocol, permission prompts over stdio and transcript schema
  beyond the folder listing: the copy measured them; whether they hold on 2.1.331 is a question for
  the slice that builds sessions, and the investigation records what it can establish cheaply.
- The other ten projects' state files beyond the 17-phase project's keys: one one-person file is the
  shape; a project with quarantine on is looked for at gate 2.
