# W105 - The dashboard shows each workstream's session history and each phase's cost at list price

**Status: DELIVERED 2026-12-24 - closed out; every phase delivered.** · **Created:** 2026-12-24 · **Last updated:** 2026-12-24

**Parent:** E4 (`plan/epics/E4_local-web-dashboard.md`)
**Goals:** G1
**Repos:** keel (this repository's own top folder)
**Source:** epic E4's ledger row "Session history and cost", its done-means for W105 and the W105 rows
of its section 9; planned at W105.0, whose `progress/phases/W105.0/artifacts/grounding.md` and
`investigation.md` hold the measurements and the questions put to the operator
**Related:** W104 (the server and page this extends); W106 (sessions from the page, which reads the same
transcripts); W107 (the one trial of the whole dashboard)

<!-- keel:phases W105.1,W105.2 run=W105.1,W105.2 -->

---

## 1. The finding

The dashboard shows a project's plan and what needs the operator, and nothing about the work itself:
which sessions ran, on what, and what they cost. Claude Code's transcripts hold it, but only for as long
as Claude Code keeps them. "Probe n" is `probe<n>.py` in
`%USERPROFILE%\.keel\projects\keel\phases\W105.0\scratch\`; each prints counts, dates and money only.
Transcripts grow as sessions run, so `measure.py` and `measure5.py` there leave out every record after
15:00:00 UTC on 2026-12-24, and `measure.py` every record with no time
except Claude Code's own cost records, which carry none, and print the same figures when
run again from the repository's root; what they printed is beside them
in `measure.out` and `measure5.out`.

**Measured 2026-12-24, at keel commit `a9fd927`:**

- **The page holds nothing about sessions, and no gate time.** `Set-KdModel` in
  `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1`, read whole, copies each
  gate's `verdict` and not its `at`, and names no transcript.
- **The state tool already reports the time.** `keel-state.ps1 status -Report` on keel, saved and read:
  40 phases, closed workstreams' included; 264 gates hold a verdict, each with `verdict`, `artifact` and
  `at`, and no author or machine.
- **Keel's transcripts are complete enough to use.** `measure.py` over keel's transcript folder: 42
  sessions and 116 subagent files, 61,541 records with a time, no line unreadable; 10,517 distinct responses (message
  id with request id) stand over 20,441 records, and none is in two files. Probe 2: every subagent file
  is `<session>/subagents/agent-<id>.jsonl` with the parent's session id.
- **What those sessions cost at list price.** `measure.py`, at the rates below: $868.89, of which $324.56
  is in subagent files. Given to the first stage-moving command at or after each response, $823.16 goes to
  phases, $18.09 comes after a session's last such command and $27.63 is in sessions with none.
- **A second instrument mostly agrees.** Claude Code writes its own running cost into 42 of the
  sessions. `measure.py` prints both: ours equals it or is a few percent under on most (23.01 and 23.01;
  35.29 and 36.00; 77.72 and 81.34); two differ otherwise (37.25 and 0.00; 10.88 and 10.39). Why is not
  known.
- **A verdict can be tied to the session that recorded it by the command.** `measure.py`: for all 301
  verdicts in `progress/closed/`, one session ran the matching `record-verdict`, and the nearest record
  in time named the same one. No two sessions overlap in time, so this data does not show which method
  holds when they do.
- **A command that ran is not a verdict recorded.** `measure5.py`: of 305 `record-verdict` commands in keel's
  sessions, 301 have the state tool's `KEEL: <phase> gate '<gate>' = <verdict>` line in their
  result and 4 do not.
- **A folder's name does not say whose sessions it holds.** `measure5.py`: of the two transcript folders
  whose names begin with keel's, the first working directory of all 42 sessions in one is keel's root, and of all 44
  in the other is elsewhere.
- **Some sessions touch no phase, and some span days.** `measure5.py`: of the 42 sessions with
  a message before that time, 9 ran no stage-moving command; 8 hold messages on two days, 34 on one and
  none on more.
- **Transcripts are deleted.** Claude Code's settings reference
  (`https://code.claude.com/docs/en/settings-reference.md`, `cleanupPeriodDays`): default 30 days, a
  background sweep, "without showing a message". Probe 4, run while the setting was unset: the oldest
  session transcript on the machine was 30.1 days old. It is 90 on this machine since this date
  (E4 D17). By the same page, sessions started or last continued in Claude Desktop are kept longer by default.
- **Four other projects have work and no transcripts.** Probe 4: 101, 915, 176 and 55 verdicts, the
  newest dated 2026-11-07, and no transcript. Control: the same match finds keel's 43.
- **The report gives the unfinished phases in another order than the plan's.** In the saved report,
  `unfinished` runs W100.0, W105.0, W106.0, W107.0, W94.0, W95.0; `keel-state.ps1 order` prints W105,
  W106, W107, W94, W95, W100. The page's model already carries each item's `order` and `runOrder`.
- **The report names no worktree**, among its 16 top-level keys. `git worktree list` in keel prints the
  main checkout alone, so there is none here to test with.
- **A phase can be finished with no verdict.** W104.4 was abandoned with none
  (`progress/closed/W104.json`).
- **Reading is quick enough off the request loop.** `read-probe.ps1` under Windows PowerShell 5.1:
  all 335.6 MB read and the assistant lines parsed in 3,916 ms. Probe 5: the largest session, its
  subagents included, is 29.2 MB. The server answers requests on one thread (its script, read whole).
- **The rates.** Anthropic's pricing page (`https://platform.claude.com/docs/en/about-claude/pricing`),
  dollars per million tokens for Claude Opus 5.6 and 5.5, the only models with a rate that `measure.py` found: input 4,
  5-minute cache write 5, 1-hour cache write 8, cache read 0.20, output 20. Its third model name,
  `<synthetic>`, is on 59 records and has no rate.

**Not read:** the text of any message in a transcript; other projects' transcripts beyond counts and
dates; the downstream copy's source, which is not public; sessions that overlap in time, of which there
are none here.

## 2. Scope decision - what this workstream does not repair

- **Another machine's sessions.** A shared project's transcripts from other machines are not here. The
  page says so for each phase it has no session for, and never shows that phase's cost as zero (D7).
- **Sessions started outside the project's folder.** A session opened elsewhere that drove the project
  with `-Path` is not counted for it. `measure.py` found one stage-moving command with `-Path` in keel's.
- **A session in a linked worktree outside the root that was removed before the reader first saw it.**
  Git no longer lists the worktree, so nothing ties the session to the project (D4). One below the root
  is found either way.
- **History already deleted.** Nothing brings it back. A phase finished before its transcripts could be
  recorded is shown by the dates the state tool reports.
- **What was actually billed.** The figures are list prices, said so on the page. A subscription is not
  billed by the token.
- **Sessions started, answered or reopened from the page, and a stopped session's state:** W106.
- **Budgets and caps:** left out by E4 section 2.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-24 | Two phases, in order: W105.1 the session reader, its record and the prices, with a suite; W105.2 the page and the release. | **Proposed by the planning session.** The reader is judged on numbers and the page on a browser; one review would hold both. The reader goes first because the page shows nothing else, and because each day without it can lose sessions. Rejected: one build phase. |
| **D2** | 2026-12-24 | The dashboard keeps one small record per session on this machine, outside every project, holding its dates, phases, model, token counts and cost and none of the conversation; it outlives the transcript. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-24, approving option A put to them at W105.0's Q1 ("proceed with recommendation"); recorded as E4 D17. Rejected: only a longer limit on transcripts; showing only what is still there. Cost kept: a session is missed if the dashboard does not run before its transcript goes. |
| **D3** | 2026-12-24 | On a project's page the day-by-day list comes first and the tree stays below it, folded at first; the lanes stay. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-24, approving option A put to them at W105.0's Q2 ("proceed with recommendation"). Rejected: B, the list replacing the tree, as the downstream copy did; C, the tree first. Cost kept: a longer page and two views to maintain. |
| **D4** | 2026-12-24 | A session belongs to a project when the first working directory its transcript names is the project's root, a folder below it, or a linked worktree of it. A transcript folder's name only picks candidates. The reader asks git for the worktrees itself (`git worktree list`), since the report names none. | **Proposed by the planning session**, from section 1: a folder whose name begins with keel's holds 44 sessions of another folder. |
| **D5** | 2026-12-24 | Each response is counted once, by message id with request id, subagents' included. It goes to the phase of the first stage-moving command its session's main thread ran at or after it, and otherwise to the project, not to a phase. The stage-moving commands are `record-verdict`, `set-stage`, `new-iteration`, `set-waiting`, `clear-waiting`, `hand-over` and `lift-cap`. The commands that change the plan (`add-phase`, `revise-phase`, `abandon`, `add-workstream`, `close`) are recorded for the card and move no cost. A command counts only when it names a phase or workstream the project has, is not aimed elsewhere by `-Path`, and its result shows the state tool accepted it. | **Proposed by the planning session**, from issue 48's cost rule, tightened by section 1: 4 of 305 commands show no accepted verdict. A planning session that registers a phase has not worked on it, so registering must not take its cost. |
| **D6** | 2026-12-24 | A session is tied to a phase and a gate by the commands it ran, never by the nearest time. The verdict a card shows is the state tool's, shown only where the report's verdict is the one that command recorded; an earlier round shows the gate with no verdict. | **Proposed by the planning session.** Issue 48 matched by time; both agree here, but only the command still holds once sessions run side by side, which W106 makes ordinary. Charter P3 keeps gate status with the state tool. |
| **D7** | 2026-12-24 | A phase with no session here says "no session of this phase is on this machine", and its cost reads "not known". It stands in the list on the day of its last verdict; one abandoned with no verdict is named on a line of its own, "abandoned before it started", just before the marker. | **Proposed by the planning session**, answering E4 section 7's question on shared projects; it serves the four projects of section 1 too. |
| **D8** | 2026-12-24 | Rates are in a `prices.json` shipped with the skill, holding their source and the date they were read, and a rate for each usage it can price. A response whose model, speed or size has no rate there is counted and named, never priced. A record is priced again when the rates change only while its transcript exists. | **Proposed by the planning session**, from issue 48's cost rule and E4 section 9. |
| **D9** | 2026-12-24 | The reader is a script of its own, run as a child of the server, one at a time, beside the two state-tool reads and not in their place. The server looks at file sizes and times, and starts it for a project at most once a minute and only when one moved. It reads a changed session whole. | **Proposed by the planning session.** E4 section 9 carries the lesson "read a grown transcript from where the last read stopped", itself proposed by a planning session. The largest session is 29.2 MB and the whole 335.6 MB took about 4 s, so rereading one session a minute costs little, and it avoids keeping half-counted responses between reads. W106, which follows a live session, still needs the offset. |
| **D10** | 2026-12-24 | Nothing a person or Claude wrote in a session leaves the reader: no message, no session title, no first prompt, no command text. | **Proposed by the planning session**, from D2 ("none of the conversation"). A session's title is made from its conversation. |
| **D11** | 2026-12-24 | The reader gets a suite of its own, `scripts/test-dashboard-sessions.ps1`, over made-up transcripts under a scratch `USERPROFILE`; the page's rows go in `scripts/test-dashboard.ps1`. | **Proposed by the planning session.** The reader needs no browser, which every run of the dashboard suite starts. |
| **D12** | 2026-12-24 | In the tree, each workstream carries a folded box of its own sessions by day with their total, and each phase line its cost. | **Proposed by the planning session**, from E4's done-means for W105 and the "Story boxes start folded" row of its section 9, kept now that the list is the main view. |
| **D13** | 2026-12-24 | One release, cut at W105.2: `keel-surfaces` 0.7.0 and marketplace 0.103.0; `keel-workflow` stays at 0.93.0. W105.1 bumps both once and pushes to `main` with no tag. | **Proposed by the planning session**, from E4 D7 and D13 and `CONTRIBUTING.md` "Versioning". |
| **D14** | 2026-12-24 | A response found in two sessions' transcripts counts once in the project's figures, in the session that ran it first, even after that session's transcript is gone. | **Proposed by the planning session**, from E4 section 9: `--fork-session` makes a second transcript. Whether a fork copies earlier responses with their ids is not measured; W105.1 measures it on one real fork before building the rule. |
| **D15** | 2026-12-24 | Beside what D2 names, the record holds how the session was started, its mode and effort, the context it used with the peak and compactions, and the gates and plan changes its commands made. | **Proposed by the planning session**, from the cards E4 section 9 asks for. D2 as the operator approved it did not name these, so they are shown at W105.0's human gate. None is text from the conversation. |
| **D16** | 2026-12-24 | Adds to D2 and D15: the stored record also holds a short hash of the ids of each response it counted, and the name, size and time of each transcript file it was made from. Neither is printed. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-24, approving option 1 put to them at W105.1's human gate ("proceed with recommendation"). A real fork showed that nothing marks a copied response, so without the hashes it would be charged twice once the first transcript is deleted (D14). Rejected: leaving the hashes out. No check's text depended on it. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W105.1** | The session reader: from the transcripts on this machine, one small record per session (dates, phases and gates, model, mode, effort, context used, tokens, list-price cost, none of the conversation) kept outside every project and outliving the transcript; the dated price list; a suite of its own; versions bumped, no release | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-sessions.ps1`, `plugins/keel-surfaces/skills/keel-dashboard/prices.json`, `scripts/test-dashboard-sessions.ps1`, `scripts/check-suite-docs.ps1`, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated | push to `main` |
| **W105.2** | The project page opens on one list: sessions by day as cards, a Next marker, then every unfinished phase in run order; the tree folded below it with a session box per workstream and a cost per phase; the server runs the reader off its request loop; suite rows; the release cut | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/`, `scripts/test-dashboard.ps1`, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated, the tag `v0.103.0` and the `release` branch | push to `main`, the tag and `release`; read GitHub's suites run |

**Run order: W105.1, W105.2**, numeric order, because the page shows only what the reader records.

The next runnable phase is **W105.1**.

## 5. Phases in detail

Every check below is unmeasured at W105.0, because the thing it checks is not built; the control each
names is a suite row or a command the phase runs and reports with what it printed. Three controls could be
run at planning, and each of those checks says what its control printed.

### Phase W105.1 - the session reader

A script, `keel-sessions.ps1` in the skill's `wrappers` folder (Windows PowerShell 5.1, ASCII), given a
project's name, its root and the ids of its phases, reads the transcripts that
belong to it (D4) and writes one JSON record per session to
`%USERPROFILE%\.keel\dashboard\sessions\<project>\`, each to a temporary file then replaced. It prints
the project's records as one JSON document. A record whose transcript is gone is kept and printed. It
runs by hand too, which is how records start being kept before the page exists.

A record holds: the session's id; its start, end and days; how it was started (`entrypoint`); each
accepted stage-moving or plan-changing command (D5) as a verb, phase or workstream, gate and time; the models, modes and efforts used; the
context the last main-thread response used, the peak and the number of compactions; tokens by kind and
cost, split by phase and by main thread and subagents; the counts of unpriced responses by model; and
the date of the rates used.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | one record per session of the project, and of no other folder | W105.1-C1 |
| R2 | each session's dates | W105.1-C2 |
| R3 | each session's phases and gates | W105.1-C3 |
| R4 | model, mode and effort | W105.1-C2 |
| R5 | context used | W105.1-C4 |
| R6 | tokens | W105.1-C5 |
| R7 | list-price cost, split by phase | W105.1-C5, W105.1-C6 |
| R8 | none of the conversation | W105.1-C7 |
| R9 | kept outside every project | W105.1-C8 |
| R10 | outlives the transcript | W105.1-C9 |
| R11 | the dated price list | W105.1-C10 |
| R12 | a suite of its own | W105.1-C11 |
| R13 | versions bumped, no release | W105.1-C12 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W105.1-C1** - Over fixtures, the records are exactly the sessions whose first working directory is
  the project's root, a folder below it or a linked worktree of it, the worktrees read from git in a fixture repository that has one outside its
  root. Control: a folder whose name begins
  with the project's and whose sessions ran elsewhere gives none. (from D4)
- **W105.1-C2** - A fixture session's start, end, days, models, modes and efforts equal those written
  into it, for one that crosses midnight and changes model. Control: a second fixture with other values
  gives those.
- **W105.1-C3** - Each accepted command of either kind in D5 is in the record with its phase or
  workstream, gate and time; an `add-phase` moves no cost. Control: a refused command, one with `-Path` to another project, one naming a phase the project does
  not have and one run by a subagent are not. (from D5, D6)
- **W105.1-C4** - The context figure is the last main-thread response's input, cache-read and
  cache-write tokens; the peak and the compaction count match the fixture. Control: a larger subagent
  response and one before a compaction do not change the last figure.
- **W105.1-C5** - On keel's own transcripts, the total tokens by kind and the total cost equal those of
  a second program that shares no code with the reader, taken over the same files at the same moment.
  Control: a fixture whose response is written three times is counted once, and the second program with
  its once-only rule removed disagrees. Over a fixture made in the shape a real fork was measured to
  have, the project's total counts a copied response once, before and after the first transcript is
  deleted. (from D5, D14)
- **W105.1-C6** - In every record the split adds up to its total: phases plus the project's share, and
  main thread plus subagents. A fixture's responses before, between and after two commands go to the
  first phase, the second and the project. Control: moving one command moves its cost. (from D5)
- **W105.1-C7** - Markers put in a fixture's user message, reply, command, tool result, session title
  and subagent prompt are in no record and not in the output. Control: the same search finds each in
  the transcript. (from D2, D10)
- **W105.1-C8** - In a run over fixtures, only files under the scratch
  `.keel\dashboard\sessions\` folder change; no transcript, project folder or state file does. Control:
  a file planted elsewhere in the window is found. (from D2)
- **W105.1-C9** - After a fixture's transcript is deleted, its record is unchanged byte for byte and
  still printed. After a price change, a record with a transcript is priced again and one without keeps
  its cost and its rates' date. Control: a session never recorded and then deleted is absent. (from D2,
  D8)
- **W105.1-C10** - `prices.json` names its source and the date it was read, and each rate in it equals
  the page's on the day of the check. A response with an unknown model, or a speed or size with no
  rate, is counted by model as unpriced and adds nothing to the cost. Control: the same response with a
  known model adds its cost. (from D8)
- **W105.1-C11** - The new suite passes, is run by a section of its own in
  `scripts/check-suite-docs.ps1`, and fails when each of these is broken in a copy of the reader: the
  once-only count, the accepted-command test, the folder test, the no-text rule. Control: an unbroken copy
  passes. (from D11)
- **W105.1-C12** - Versions read `keel-surfaces` 0.7.0, `keel-workflow` 0.93.0, marketplace 0.103.0;
  each statement in the changelog entry holds when re-taken; no tag `v0.103.0` exists. Control:
  `git ls-remote origin refs/tags/v0.102.0 refs/tags/v0.103.0`, run 2026-12-24, printed one line, `v0.102.0`
  at `8e64854`. (from D13)
- **W105.1-C13** - Bounds the phase: `keel-dashboard.ps1`, `web/` and `plugins/keel-workflow/` are
  unchanged from `v0.102.0`. Control: the same `git diff --stat` names the new reader.

**Repos:** keel
**Due:** -
**Enact:** push to `main`. **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - a figure wrong in a plausible way. C5's second program is the guard. The transcript
format is Claude Code's own and can change without notice; a line the reader cannot read is counted and
reported, never skipped silently.
**Out of scope for this phase:** anything on the page; the server.

### Phase W105.2 - the list, the cost and the release

**The list (D3).** The project page opens, below "Needs you", on one list. First, finished and past
work: every session as a card under the heading of the day it started, oldest first, a phase with no
session here as D7 says, and sessions that touched no phase one per line. Then
a Next marker naming what the report names next, and every unfinished phase in the project's run order
(by its own place in the order or its workstream's, then its run order, then its id; those with no place
last) with its stage, owner and reasons;
one already started and moved later by a re-plan stands at its new place, marked started. The list opens
scrolled so that the marker and the latest day are in view.

**A card** says when the session ran and for how long, across which days; each phase it touched, a link
to its side panel, with a dot per gate it recorded; "sent something out" when it recorded an enact; "set
up next" and "changed the plan" where it registered phases or delivered a re-plan; mode, model and
effort; context used, the peak and compactions, with no percentage; and its cost, whose details name the
responses, tokens, unpriced models and the source and date of the rates. Choosing a lane block lights
the cards that touched its phase, and choosing a card lights its blocks.

**The tree and lanes** stay below, the tree folded at first, with a folded box of sessions and a total
per workstream and a cost per phase (D12). The page says the figures are list prices, how much of the
project's cost belongs to no phase, and that only this machine's sessions are counted.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | sessions by day as cards | W105.2-C1, W105.2-C2 |
| R2 | a Next marker | W105.2-C3 |
| R3 | every unfinished phase in run order | W105.2-C3 |
| R4 | the tree folded below the list | W105.2-C4 |
| R5 | a session box per workstream | W105.2-C5 |
| R6 | a cost per phase | W105.2-C6 |
| R7 | the server runs the reader off its request loop | W105.2-C7 |
| R8 | a phase with no session here says so | W105.2-C8 |
| R9 | sessions that touched no phase, one per line | W105.2-C1 |
| R10 | cards and lane blocks light each other | W105.2-C9 |
| R11 | suite rows, each shown able to fail | W105.2-C10 |
| R12 | the release cut | W105.2-C12, W105.2-C13 |

W105.2-C11 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W105.2-C1** - Over fixtures, the list holds one card per record that touched a phase and one line
  per record that touched none, each under its start day, oldest first. Control: a new session adds one
  within 70 s.
- **W105.2-C2** - A card's times, days, phases, gates, marks, mode, model, effort, context, peak,
  compactions and cost equal the fixture's record, and no percentage is shown. A gate recorded twice
  shows the report's verdict on the later card and none on the earlier. Control: a second card differs
  where its record does. (from D6)
- **W105.2-C3** - After the marker stand exactly the report's unfinished phases, in the order the state
  tool's `order` verb prints their items and, inside a workstream, by run order; the marker names the
  report's next, and that phase's line is marked; owners and reasons are as reported; one started and then
  moved later stands at its new place, marked started. Control: moving a phase with the state tool moves
  its line.
- **W105.2-C4** - In a fresh profile the list is above the tree, the tree is folded and the lanes are
  shown; the tree unfolds by click, Enter and Space, a reload keeps it, and a link to a workstream
  unfolds it and brings the heading into view. For a quarantine fixture the fold is lost at a reload.
  Control: a second project keeps its own choice. (from D3)
- **W105.2-C5** - Each workstream's box starts folded, holds the cards of the sessions that touched it,
  by day, and its total equals the sum of its phases' costs. Control: a session that touched two
  workstreams is in both boxes and its cost is split between them. (from D12)
- **W105.2-C6** - Each phase's cost equals the sum of its shares in the records; the phases and the
  project's own share add up to all records; the page says "list price" and gives the rates' source and
  date. Control: a phase whose responses are partly unpriced says how many and of which model.
- **W105.2-C7** - With a stand-in reader that takes 20 s, a request for the overview is answered within
  2 s throughout and both state-tool reads still run; the reader starts at most once a minute per
  project, and not at all while no transcript moved. Control: an appended line starts it once.
  (from D9)
- **W105.2-C8** - A finished phase with no session here stands on the day of its last verdict and reads
  "no session of this phase is on this machine", its cost "not known"; one abandoned with no verdict is on its own line before the marker; every phase of
  the report is somewhere in the list; no phase reads as costing
  nothing for want of a record. Control: a phase with a record shows its cost. (from D7)
- **W105.2-C9** - Choosing a lane block marks exactly the cards that touched its phase and brings the
  first into view; choosing a card marks exactly its blocks. Control: a phase with no card marks none.
- **W105.2-C10** - Both dashboard suites pass. Run with `-AgainstServer` on the `v0.102.0` copy of the
  skill, the page suite reaches its end, every new `-case-` row fails and no row that release passed
  fails, apart from rows this phase changed because the tree now starts folded, each named. Control: the
  suite as `v0.102.0` shipped it passes on that copy.
- **W105.2-C11** - Bounds the phase: the server itself opens no transcript and writes no file, the
  reader writes only its records (W105.1-C8's row passes with the server running), every new response
  needs the key and says no-store, every text shown is shown as text, no control starts a session, and
  nothing under `plugins/keel-workflow/` changes. Controls: as W104's rows for each.
- **W105.2-C12** - `CHANGELOG.md`'s `## marketplace 0.103.0` entry, the skill's description and
  `SKILL.md` match the page; each statement in the entry holds when re-taken. Control: a search of
  `v0.102.0`'s `SKILL.md` for "cost" without regard to case, run 2026-12-24, found 0, and for "lanes" 2.
  (from D13)
- **W105.2-C13** - `git ls-remote origin` shows the tag `v0.103.0`, `release` and `main` at the release
  commit, and GitHub's suites run for it concluded `success`. `post-enact`: they exist only after the
  push. Control: the same command, run 2026-12-24, found `v0.102.0` at `8e64854`. (from
  D13)

**Repos:** keel
**Due:** -
**Enact:** push to `main`, the tag `v0.103.0` and the `release` branch. **Reversible:** partial ·
**Observable:** yes
**Waiting risk:** none
**Risk:** medium - the page's first view changes, and nobody but the suite uses it until W107's trial
(E4 D13).
**Out of scope for this phase:** starting, answering or reopening a session, and a stopped session's
state (W106); project order, archive and colour schemes (W107).

### Delivery record - W105.0 (appended 2026-12-24, from `progress/phases/W105.0/artifacts/delivery-record.md`)

**Phase:** W105.0, planning workstream W105 (the dashboard shows each workstream's session history and
each phase's cost at list price), kind plan. Delivered 2026-12-24.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W105_session-history-and-cost.md` (the spec), decisions D17 and D18 appended to
`plan/epics/E4_local-web-dashboard.md`, `plan/prompts/W105.1-prompt.md`, and this phase's artifacts
under `progress/phases/W105.0/artifacts/`. The commit that carries them is pushed to `main` after this
record is written; its hash is in the session's hand-back.

**What it produced:** a spec with two phases in numeric run order - W105.1 the session reader, its
record, the prices and a suite, W105.2 the day-by-day list, the cost on the page and the release
(marketplace 0.103.0) - with decisions D1 to D15 and 26 checks, 13 per phase. Two decisions are the
operator's: D2 (the dashboard keeps its own record of each session) and D3 (the list first, the tree
folded below it). On this machine Claude Code's limit on session files was raised to 90 days, with the
operator's approval, until W105.1 ships.

**How it went:** plan review round 1 returned 7 findings, all answered in the draft. Verify round 1
failed C1 on one section 1 item (four projects said to have no transcript folder, where two have a
folder with no transcript in it); it was repaired. Verify round 2, by a fresh verifier, returned PASS on
all eight checks. The human gate approved on 2026-12-24 ("proceed with recommendation"), and the rows
were registered at enact.

**W105.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both
ways. `progress/phases/` holds W105.1 and W105.2 besides W105.0 and no other phase of W105, and section 4
lists exactly those two. Each stored scope equals its section 4 cell, and actor, run order and repo are
as section 4 says.

**D15, shown at the human gate as it says:** the operator was told that the record also holds how a
session was started, its mode and effort, how full its context got, and the plan steps it recorded, and
was offered a smaller record; they approved the record as written.

**Items the verify reports noted rather than failed.** Round 1's four were answered in the spec before
round 2: the cut's exception for cost records is stated in section 1, the controls that can be run now
say what they printed, desktop sessions being kept longer is in section 1, and D15 was added. Round 2's
five, with no edit to the spec's verified text:

- *No check covers how a session was started.* The W105.1 prompt asks for `entrypoint` to be asserted in
  the rows that decide W105.1-C2.
- *The spec does not say whose midnight divides days.* The machine's local time does, as in the counts
  section 1 quotes. The operator was told so at the human gate, and the W105.1 prompt says it.
- *`measure5.py` counts files and sizes before its cut.* True: its session and size line will move as
  sessions are added. No figure the spec quotes rests on that session count, and the largest session's
  size is a dated reading.
- *W105.2-C10's control looks runnable now and the spec does not say why it was left out.* It is a whole
  run of the page suite in a browser; W105.2 runs it as part of the check, so nothing was gained by
  running it here.
- *The report's free text uses the word worktree.* The spec's statement is about its fields, and holds.

**Next phase's prompt:** `plan/prompts/W105.1-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W105.1 -PromptPath plan/prompts/W105.1-prompt.md`. No prompt is
written for W105.2; it is written at W105.1's record gate.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W105.1 (appended 2026-12-24, from `progress/phases/W105.1/artifacts/delivery-record.md`)

**Phase:** W105.1, the session reader, first of two phases of W105 (the dashboard shows each workstream's
session history and each phase's cost at list price). Delivered 2026-12-24.

**Evidence, repo `keel`:** commit `ef14504`, pushed to `main`; patch
`progress/phases/W105.1/artifacts/changes-keel.patch`. GitHub's suites run 51635441830 for that commit:
`success`, all fifteen
suites with 0 failures, the new one at 103 cases. No tag was made and nothing was released.

**What it produced:** `keel-sessions.ps1`, which keeps one record per Claude Code session of a project under
`%USERPROFILE%\.keel\dashboard\sessions\<project>\`; `prices.json`, 21 rates read from the pricing page on
2026-12-24; `scripts/test-dashboard-sessions.ps1`, 103 cases, run by section 30 of
`scripts/check-suite-docs.ps1`; keel-surfaces 0.7.0 and marketplace 0.103.0. Nothing runs the reader by itself
until W105.2, and no record of a real session had been written when this record was.

**How it went:** the plan review returned 12 findings, all answered. Verify round 1 passed all thirteen checks and
noted four faults, which were repaired; round 2, by a fresh verifier, passed all thirteen again. On one copy of
keel's own transcripts the reader, `second.py` and a program of the verifier's own agreed exactly: 44
sessions, 10,608 responses, $898.41168450.

**The operator's approval (2026-12-24, "proceed with recommendation"):** the change, and two things D2 and
D15 did not name: a short hash per response counted, and the name, size and time of each file read. Recorded as
D16 in the spec.

**What the real fork showed:** a forked session's transcript opens with the first one's lines, same message,
request and record ids and times, with nothing marking them or naming the parent. So whose a response is has
to be remembered, which is what the hashes are for.

**Why Claude Code's own cost figure is higher:** it counts requests whose response is in no transcript:
compaction summaries, and requests that read the cache and write almost nothing, whose source is not
known. On the 40 sessions whose counter did not restart the gap is $0.00 to $3.63. The two far-off sessions had
their counter restart when they were opened again later.

**Items the verify reports noted rather than failed.** Round 1's four were repaired before round 2 (`plan.md`,
"Verify round 1, and the repairs"). Round 2's:

- *A fork's start, days and modes are wrong in two rare shapes, its cost right.* Not repaired here: no
  transcript of 130 has the shape. The operator was told; W105.2 fixes it.
- *A fork whose only own response is a `<synthetic>` note gets an empty record.* The same, in W105.2.
- *The script's header leaves out that file names are kept.* The same, in W105.2. `SKILL.md` and the changelog
  say it.
- *`mutate.ps1` fails for every copy when started from PowerShell 7.* It is a scratch helper and is not
  shipped; started with `powershell.exe` it works. Nothing done.
- *The comparison with Claude Code's own figure was not taken again in round 2.* Round 1 took it, and no repair
  touched a cost.

**The limit on session files stays at 90 days on this machine.** It was raised until this phase shipped, but
nothing runs the reader by itself yet, so it is still what keeps transcripts until W105.2 ships.

**Next phase's prompt:** `plan/prompts/W105.2-prompt.md`, registered with `revise-phase -Phase W105.2
-PromptPath plan/prompts/W105.2-prompt.md`.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W105.2 (appended 2026-12-24, from `progress/phases/W105.2/artifacts/delivery-record.md`)

**Phase:** W105.2, the list, the cost and the release, last of two phases of W105 (the dashboard shows each
workstream's session history and each phase's cost at list price). Delivered 2026-12-24.

**Evidence, repo `keel`:** commit `7978e97`, pushed to `main`; patch
`progress/phases/W105.2/artifacts/changes-keel.patch`. Released as marketplace 0.103.0, with keel-surfaces 0.7.0.

**W105.2-C13, declared `post-enact`: holds.** `git ls-remote origin` gives
`7978e977785845e23dd57113f22a399d3cf37ac3` for `main`, `release` and the tag `v0.103.0`. GitHub's suites run 51692241964 for
that commit concluded `success`: fifteen suites, 0 failures, the dashboard's at 175 cases and the reader's at 117.

**What it produced:** a project's page opens on one list: its sessions by day as cards, a Next marker, then every
unfinished phase in run order. The goals and plan fold below it, with a box of sessions per workstream and a cost per
phase. The server runs the session reader by itself, off its request loop. Rows: 14 new in the reader's suite, and a fourth
session in the page's, which `-Only list` runs alone (45 cases with the harness rows).

**How it went:** the plan review returned 8 findings, all answered. Verify passed C1 to C11 in all three rounds. Rounds 1
and 2 each failed C12 on two statements of `SKILL.md`; round 3 passed C12 too. All three iterations were used.

**The operator's approval (2026-12-24, "proceed with recommendation"):** the change and its release. They were shown one
departure from the spec: a card that recorded the `enact` gate says "sent something out" only for a verdict of `DONE`,
and otherwise "nothing to send out", "sending held back" or "enact step recorded", because the one wording would be untrue.

**What became of what W105.1 left:**

- *A fork's start, days and modes in two rare shapes:* fixed, with rows, also after the source is deleted.
- *A fork whose only own response is a `<synthetic>` note:* it now gets no record; a row holds it.
- *The script's header:* it now names the file names that are kept, and the fork rule with its remaining limit.
- *A command run inside a script file, or whose line was cut, is in no record:* stands; a known limit in the changelog.
- *The figure is a little under Claude Code's own:* the page says list price and not the amount billed.
- *`unlisted` and the ids passed:* the server passes every phase id of the report, delivered ones included.
- *The limit on session files, 90 days on this machine:* left at 90. The server records sessions only while it runs, so the
  limit still decides how long an unrecorded transcript waits. The setting is the operator's.

**Items the verify reports noted rather than failed:**

- *A child's uncaught error left an empty reason* (round 1): fixed, with a row.
- *A phase added after a reading waits for a transcript to move* (round 1): nothing done. D9 has the reader start only when
  one moved, and a session at work writes its transcript moments later.
- *A long uncaught error is cut at its first wrapped line* (round 2): nothing done; a message gives one line.
- *No row read the words of the note's sums* (round 2): `S6-case-sums-to-all-records` now does.
- *Two `-Only list` runs begun in the same second can take the same port* (round 3): nothing done. The repository's own check
  runs the suite once, and `-Only pages` beside `-Only list` does not clash.

**Not run by hand:** `scripts/check-suite-docs.ps1 -Strict`. GitHub's run holds its fifteen suites.

**Records on this machine:** trying the page on keel's own project wrote 45 records under
`%USERPROFILE%\.keel\dashboard\sessions\keel\`, as the server does from now on. They are not part of the repository.

Docs impact: none

Remaining phases: no phases remain

## 6. Out of scope

- The items section 2 names, each with where it went. None was put to the operator as a question of its
  own; all are shown at W105.0's human gate.

## 7. Open questions

- Whether tying a session to a phase by its commands holds when two sessions run side by side: W106 is
  the first to make such data.
- Why Claude Code's own cost figure is a few percent above ours on many sessions, and far from it on
  two: W105.1 looks while building C5's second program, and records the answer or that it is not known.
  Answered 2026-12-24 by W105.1 (its delivery record): Claude Code also counts requests whose response is
  in no transcript, and the two far-off sessions had their counter restart when they were reopened.

## 8. Process lessons

- None kept here. The two lessons this work gave apply to any phase, so they are rules:
  `CONTRIBUTING.md`, "The change process", and `.claude/rules/powershell-scripts.md`, "Native commands".

## 9. Was it worth it

*Judged 2026-12-24 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goal W105 claims, G1 (a large project's plan survives sessions, compaction and months of gaps);
rung 1 is unavailable because the charter has no *Why this is worth doing* section, and this broader
standard is the weaker test.

**Did it achieve what it was for? It was built as planned; whether it helps is not judgeable yet.**
The epic's done-means for W105, as amended, is met: a released page shows each workstream's sessions by
day and each phase's list-price cost from this machine's transcripts. Re-taken at close-out,
`git ls-remote` shows `release` and `v0.103.0` at `7978e97`, GitHub's suites run 51692241964 on that
commit succeeded, and 45 session records of this project stand on this machine, so its history no longer
goes when Claude Code deletes a transcript. That is the part of G1 it plainly serves. No record shows
the page used to decide anything; the trial at the end of W107 is where that is judged.

**Is the order still right?** Yes: W106 (sessions started and answered from the page) next, then W107,
W94, W95 and W100, as placed. What changed: sessions are recorded only while the dashboard runs, so a
machine that never starts it keeps nothing past Claude Code's own limit; W106 makes a running dashboard
the ordinary case. W106 is also the first work here to act on a session rather than read one, so its
planning carries more risk than W105's did. Nothing is proposed for dropping.
