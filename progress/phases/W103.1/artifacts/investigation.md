# W103.1 - investigation

What the dashboard brief (issue 48) needs keel to work out, measured against keel as it stands on
2026-12-09 (keel-workflow 0.92.0, marketplace 0.100.0), then each feature of the copy marked keep,
adapt or drop, then the questions put to the operator.

Four advisors were dispatched, each bracketed with `dispatch-open` / `dispatch-close` (all four
closes printed nothing). Their scratch files are under
`%USERPROFILE%\.keel\projects\keel\phases\W103.1\scratch\` (claude-help.txt, jsonl_entry.py,
jsonl_keys.py, picked.txt, status-act.txt, status-out.txt, table.txt, tree-out.txt), on this machine
only.

## Correction to grounding

`grounding.md` says the wrapper has no verb that prints state as JSON, read from the verb list. That
is wrong: `status -Json` prints the whole assembled state (advisor 1, the status arm of
`keel-state.ps1`, `if ($Json) { $state | ConvertTo-Json -Depth 14; exit 0 }`). Re-measured here:
`keel-state.ps1 status -Json` in the keel folder, exit 0, 5517 lines, top-level keys `schema, project,
root, title, created, updated, plannedUnder, status, goals, nodes, phases, versionAcks`, 30 phases,
4.95 s. The verb list printed with no arguments does not mention `-Json`. Recorded as friction
(assertion).

## The seven questions issue 48 says keel must work out

### 1. Where state lives and how projects are found

- State home is `%USERPROFILE%\.keel\`. The wrapper reads no override variable: `grep -o -E
  '\$env:[A-Za-z_]+' keel-state.ps1 | sort | uniq -c` printed COMPUTERNAME 8, GIT_TERMINAL_PROMPT 3,
  KEEL_OUTWARD 1, LOCALAPPDATA 1, ProgramFiles 1, TEMP 3, USERPROFILE 2. The control is the same
  listing: it finds every variable the wrapper reads, so an override variable would have printed.
  Suites move `USERPROFILE` instead; the copy's dashboard had a state-home variable, keel's would
  follow `USERPROFILE`.
- Projects: `keel-state.ps1 list` prints 11, 5 of them `[PATH MISSING]`; keel's own row reads
  "shared: its progress is in its repo". A project is resolved by walking up to `keel.json`.
- One model, two loaders (advisor 1): `Read-State` returns `Read-SharedState` for a project that
  shares its progress, else the one file `state.json`; both build the same object with the same
  twelve keys. Shared extras: merge checks (`Get-SpMergeProblems`) and per-person lines.
- Shape of shared progress: `progress/project.json`, `people/<id>.json`, `goals/<id>.json`,
  `nodes/<id>.json`, `phases/<id>/phase.json` and `run.json`, one entry file per gate verdict,
  friction, question, correction and cap lift (`<yyyyMMddTHHmmss>Z-<person>-<4 hex>.json`; a gate's
  verdict is its newest entry), `phases/<id>/artifacts/`, `closed/<ws>.json` (a closed
  workstream's phases folded into one file), `acks/`. Handoffs are under `plan/handoffs/`, or under
  the quarantine folder when quarantine is on.
- The order is not a list: each workstream node and each placed phase carries a decimal `order`
  key, sorted at read time (`Get-OrderSequence`).
- Artifacts: one-person `%USERPROFILE%\.keel\projects\<slug>\phases\<id>\` (the 17-phase one-person project's W1.1
  holds `grounding.md investigation.md plan.md verify-report.md act-log.md delivery-record.md`);
  shared `progress\phases\<id>\artifacts\`. Prompts at the phase's `promptPath`, under `plan/prompts/`.

**Cost of asking the wrapper**, timed with `Measure-Command`: `status` 9.2 s on keel (one `git
ls-remote`, 1.6 to 1.8 s by the code's own comment, not skippable by a switch), 2.6 s and 2.01 s on
two one-person projects; `status -Json` 4.95 s on keel, exiting before the remote reading; `tree`
6.4 s on keel (advisor 1); a bare `powershell.exe` start 0.21 s. A page polling every 2 s, as the
copy did, cannot call the wrapper on every poll; it can poll file write times and call it on change.

### 2. Projects that share their progress

Per-person lines (advisor 2): `next:` (filtered to the owner this machine is), `others:`,
`unowned:` and `your last handoff:`. The person is `Get-SpMe`: this machine's code from
`machine-code.txt` matched against `progress/people/*.json`; no match prints the whole project's
next with a note. OVERDUE, CHASE, STOP, waits and warnings are computed over everyone. Working on a
phase someone else owns is refused at exit 88 by every stage-moving verb, so a session the page
started on another person's phase would be refused at its first gate. Which view the page shows and
whether it offers Start on another person's phase is put to the operator (below).

### 3. Keel-only phase states and holds

The reasons a phase is not named next, in the order the status arm applies them (advisor 2):
finished (delivered, abandoned, handed-over); no run order; an unmet phase need (`Get-HeldPhases`);
an unmet workstream need (`Get-WsNeedHeld`); held by an open re-plan (`Get-ReplanHolds`,
`Get-ReplanLater`); waiting; not this person's (shared); a merge clash; a tie across workstreams
(ambiguous); and in an ordered project the order walk (`Get-OrderWalk`), which also derives `plan
W<n>` and `close W<n>` and leaves unplaced work unreached. A concluded project names nothing. The
copy knew none of handed-over, kinds plan and replan, planning workstreams, workstream needs, the
project order or ownership.

### 4. What else may need the operator

Every line `status` marks as asking for something prints through `Say -Act`, and `status
-Actionable` prints exactly those (advisor 2, 34 kinds tabled in its report; the live run printed 7
lines on keel, every one also in plain `status`). Beyond the copy's escalated, overdue, chase and
waiting: concluded, linked worktree, keel-version warning, behind the remote (network), progress not
committed, after-a-merge clashes, dropped fields, patches stored as text, person listed by computer
name, unclaimed goals, no run order, unplaced work, ambiguous next, missing brief, revised or
abandoned needs, stale handoff, verify binding moved, dispatch never closed, unpushed commits
(network), git not found, outward acts blocked, open signals, items received. Not `-Act`: `next:`,
`others:`, `unowned:`, holds, a fresh handoff, the N/A census, items sent. The phase table's
`awaiting-human` is a stage, not an attention line. Which of these belong on the page is put to the
operator.

### 5. Projects with quarantine on

Three of the six projects still on disk have quarantine on (`grep -o '"quarantine": *[a-z]*'
../*/keel.json`: three one-person projects true; keel and two others false; names withheld, they are
on the private-names list). Charter P23 keeps sensitive source material and anything derived from it
before redaction in `%USERPROFILE%\.keel\quarantine\<project>\`, redacted at extraction; it does not
say whether state counts as redacted. The wrapper treats state as possibly identifying by keeping it
on the machine: `share-progress` refuses a quarantined project because "nothing can check that a
friction note, a question, a scope or a gate artifact quotes nothing identifying", handoffs move into
the quarantine folder, and signals and items carry a reference only (advisor 3). A page bound to
127.0.0.1 keeps everything on the machine, but it does render it in a browser. Put to the operator.

### 6. The first prompt

The copy sent `start phase <id>` and `resume <id>`. Keel's entry skill (`using-keel`) is reached on
any request in a project folder, and its orchestrator's own description names "resume W4" and
"start phase W4.2" as entry phrasings; status names the next item. The same two forms work.

### 7. Where the plugin lives, and holding a second reader in step

- `plugins/keel-surfaces/` holds `.claude-plugin/plugin.json` and two skills (`keel-documents`,
  `keel-tracker`), no scripts. No plugin ships html, js or css today: the 28 files under `plugins/`
  are 23 md, 3 json, 2 ps1 (advisor 3).
- The commit check's ASCII rule (section 4) scans `*.ps1` only; private names, record ids and user
  paths (16, 18, 25) scan every tracked text file; `.gitattributes` pins `*.html` lf and `*.ps1` crlf
  and leaves `.js` and `.css` unpinned, which section 13 then skips. A plugin change needs its
  changelog entry and both version bumps (section 7). The generated inventories list skills only.
- No suite drives a browser or starts a listener (the one loopback hit is a `ping` used as a sleep).
- The charter rules the brief runs into, word for word (advisor 3): P3's "Violation looks like" ends
  "Any code path that reads gate status from anywhere but the wrapper."; P10 "Every fact has exactly
  one home. Other places point at it; they do not restate it."; P12 "New plugin, new skill, new
  script, new state field, new node role: default REJECT. The suite grows by deepening what exists.";
  P13's ladder; P25 (the request is accepted as an argued exception at W101.1). Of these only P10
  carries an amendment (2026-11-22, decided by the maintainer: the order, planning work and
  dependencies are held in the state). The charter mentions no dashboard, web page, server, listener
  or browser (`grep -n -i -o` over those words exit 1; control `network` hit line 671, `tracker` four
  lines).
- So the copy's answer, a dashboard that reads state files and derives readiness and attention
  itself, held to `status` by a suite with negative controls, is a second reader of gate status, which
  P3 names as a violation. `status -Json` already gives the page the assembled state through the
  wrapper. Put to the operator.

### Claude Code on this machine (advisor 4)

`claude --version` 2.1.331. Transcripts: `%USERPROFILE%\.claude\projects\<path with every
non-alphanumeric character as ->\<session id>.jsonl`; assistant records carry
`message.usage.{input_tokens, output_tokens, cache_read_input_tokens, cache_creation_input_tokens}`
with `cache_creation.ephemeral_5m_input_tokens` and `ephemeral_1h_input_tokens`, `message.id`,
top-level `requestId`, `message.model`, top-level `timestamp` (UTC, milliseconds), `sessionId`
(equal to the file name), `entrypoint` (`claude-vscode` in 35 files, `cli` in 1; no `sdk-cli` seen,
the value the copy used to find a page-started session). The help lists `-p`, `--input-format
stream-json`, `--output-format stream-json`, `--verbose`, `--session-id`, `--resume`,
`--permission-mode` (acceptEdits, auto, bypassPermissions, manual, dontAsk, plan), `--model`,
`--effort` (low to max), `--setting-sources`, `--strict-mcp-config`, `--max-budget-usd`,
`--include-partial-messages`. `--permission-prompt-tool` has no line of its own; it is named inside
`--permission-prompts <host|none>`; "stdio" appears nowhere in the help (control: the same grep finds
`--model` and `--strict-mcp-config`). Whether the copy's `--permission-prompt-tool stdio` still
works is UNMEASURED and belongs to the slice that builds sessions.

## Each feature of the copy: keep, adapt or drop

Derived from issue 48's own headings and bullets (its sections, in order), not from a list carried
in. K = keep, A = adapt, D = drop.

| Feature (issue 48 section) | Mark | Reason |
|---|---|---|
| Server: one PowerShell 5.1 script, HttpListener on 127.0.0.1, `-Port` 47800, `-Project`, `-NoBrowser`, `-Claude`, `-ClaudeArgs` | K | matches keel's rule that scripts are 5.1 and ASCII; `.ps1` is ASCII-checked |
| Page: plain HTML, CSS, JS in `web\`, no library, no build | A | keep the shape; pin `.js` and `.css` line endings in `.gitattributes`, today unpinned and so unchecked |
| Reads: every project's state file | A | read through the wrapper (`status -Json`), not the files, per P3; called on change, not per poll |
| Reads: transcripts (times, first prompt, usage), prompt and plan, `prices.json` | A | transcripts keyed as measured above; plan from the phase's artifacts folder in either shape |
| Writes one settings file outside every project, temp then replace, UTF-8 no BOM | K | the wrapper stays the only writer of state |
| Key in the URL fragment; guard (Origin, token header, `application/json`); 403; body caps 413; 405; no CORS | K | a local server that starts processes needs all of it |
| Routes (`/api/projects`, `attention`, `state`, `stamp`, `phasefile`, `costs`, `sessions`, `ready`, POSTs, `session`) | A | `state` is the wrapper's assembled state, not file bytes; `stamp` watches `progress\` or `state.json` write times |
| Reading files without blocking a wrapper write; a torn read ignored until the next poll | K | applies to transcripts and artifacts |
| Menu: every project, title, open or closed, attention count, priority; 2 s refresh | A | closed = concluded (`conclude-project`) or every workstream finished; `[PATH MISSING]` projects shown as such |
| Home page: one needs-attention list across projects | A | keel has more kinds of attention (above); which go on it is a question |
| Project page: its own attention above the plan | K | |
| Attention marks held to `status` by a suite with a control copy | A | taken from the wrapper rather than re-derived, if the operator chooses that |
| Tree: goals with claiming workstreams, nodes by parent, phases in run order, "Unplaced phases" | A | keel adds kinds (plan, re-plan), planning workstreams, handed-over chains, the project order and owners |
| Phase line: id, kind badge, short name, stage, eight gate dots, cost, start control; 960 px container query | K | |
| Tint by progress; folding with remembered state | K | |
| Lanes: per workstream, blocks, gate-dot colours, arrows for needs (transitive reduction), borders by actor, re-plan marks | A | needs include workstream needs; actor badge agent / self / external; handed-over shown as finished |
| Side panel: scope, prompt, plan; deep link; resizable | A | plan from either artifacts location; in a quarantine project depends on the answer below |
| Story: session cards per workstream by day, sessions matched to gate entries by time, quiet sessions hidden, cross-highlighting | A | in a shared project another machine's sessions have no transcript here; cards cover this machine's sessions only |
| Cost per phase at list price, counted once by message id and request id, `prices.json` with source and date, unpriced models named | K | the keys exist as measured |
| Readiness and the first reason a phase may not start; 409 on a refused start | A | keel's reasons (above), taken from the wrapper if the operator chooses that; plus "owned by someone else" |
| Start and Resume sending `start phase <id>` / `resume <id>` | K | keel's entry phrasings |
| Session runner: `claude -p` with stream-json in and out, permission prompts over the control channel, no `CLAUDE*` variables | A | flags present on 2.1.331 except `--permission-prompt-tool`, unlisted; to be measured by that slice |
| Choices bar: mode (never bypassPermissions), model, effort, "default" first, remembered; `-ClaudeArgs` fixes | K | flags present as measured |
| Session panel: markdown as DOM, tools folded, permissions and questions, replies with pasted screenshots, Proceed / Stop / End, status, cost and cache estimate | K | |
| Several sessions side by side | K | |
| Reopening a stopped session | A | the copy found page sessions by entrypoint `sdk-cli`, which no transcript here carries yet; re-measure when the slice runs |
| Unbuilt: drag-and-drop project order in the settings file | K | |
| Unbuilt: archive a project, settings only, its attention still shown | A | keel already has `conclude-project`, recorded in state; whether archive is that verb or a page-only hide is a question |
| Unbuilt: an unplanned session in a project | K | |
| Unbuilt: colour schemes (three dark, two light) | K | |
| Unbuilt: a real-use phase after the build | K | a `self` phase closing each build workstream |
| Later, never planned: budgets and caps, pause, commenting on plan text, stages driven by buttons | D | the copy never planned them; out of this epic |
| The copy's phase type handing work to an external per-ticket pipeline | D | keel has no such phase type (issue 48 itself says so) |
| Rules that held (wrapper the only writer; the guard; second reader held by a suite; free suite by default, paid rows under `-Live`; one release per slice) | K / A | all kept; "a second reader held by a suite" becomes "no second reader" if the operator chooses the wrapper route |
| Lessons (no raw sockets; `..` untestable; headless Edge tab; flaky rows measured; stopping the server; slow suite; prose fails more than code; real use finds what suites cannot) | K | carried into the epic's decisions for every build workstream |

Positive control: every absence in this record names the query that would have found the thing and
its output: the env-var listing (finds USERPROFILE, so it would find an override); `dashboard`
absent from `plugins/` and `scripts/` (exit 1) while `tracker` matched 20 files in the same run;
the charter's server/listener/browser words absent while `network` and `tracker` hit; no html in
`plugins/` while `git ls-files '*.html'` finds `ARCHITECTURE.html`; "stdio" absent from the help while
`--model` and `--strict-mcp-config` are found; no `sdk-cli` entrypoint across all 36 transcripts while
`claude-vscode` and `cli` are counted by the same scan. A broken instrument prints nothing for the
control as well, which none of these did.

## Open work in the project

From `tree`: W94 (keel developed from a second machine, needs W92), W95 (the old records frozen and
archived, needs W93 and W94) and W100 (the skills sized to their readers) are open; all owned by the
one person registered, p-3f0f. None reads or builds what the dashboard reads or builds (W101.1's Q1
said the same). Whether any build area needs one first is put to the operator.

## Questions put to the operator

(Each question is copied here word for word as put, with its answer, as it is answered.)

Measured for Q1 after the table above: `status -Json` in the largest one-person project (126
phases) took 1.18 s, exit 0, 16691 lines.

### Q1 - how the page gets a project's state (put 2026-12-09T19:58:22-05:00)

> # 🔶 How the dashboard should read a project's state
>
> **This decides whether keel's state tool stays the only thing that reads a project's progress, or whether the dashboard becomes a second reader that has to be kept in step with it.**
>
> The dashboard is the local web page you chose to plan yesterday: every project's plan, what needs you, and later Claude sessions started from a click. A work copy of keel on another machine built one, and issue 48 carries its design. This session is measuring that design against keel before splitting the build into workstreams. The copy's page read each project's files itself and worked out on its own what needs you and which phase may start, with a test suite comparing its answers to the terminal's. Keel differs in two ways. Its state tool can already print a project's whole state as data. And keel's design charter names "any code path that reads gate status from anywhere but the wrapper" as a violation of its rules (rule 3, on what makes a gate satisfied; the record does not say who decided it, and it has no amendment). Keeping that rule costs speed: asking the state tool takes about 1 to 5 seconds per project, so the page cannot ask on every refresh.
>
> Nothing here is irreversible: whichever you pick is written as a decision of the dashboard epic, and a later dated row can change it.
>
> ## The options
>
> > ✅ **A - Everything through the state tool.** The page asks the state tool for each project's state, and the state tool also prints, as data, what its terminal summary flags for you and why each phase is or is not next. The page checks every 2 seconds whether any progress file was written and asks the tool again only then.
> > - Measured: the tool's data output took 4.95 s on keel (shared, 30 phases) and 1.18 s on your largest one-person project (126 phases). From the code, it makes no network call.
> > - Cost: the first build changes the state tool too, so that build is also a keel-workflow release. A change shows on the page a few seconds after it is written.
>
> **B - The copy's way.** The page reads the files itself and works out what needs you and what may start. A suite compares its answers with the terminal's, using deliberately broken copies to prove the comparison can fail.
> - Fast: file reads take milliseconds (UNMEASURED here, since there is no page yet).
> - Cost: it is the second reader the charter rule names. The shared-progress loading and the rules for holds would be rewritten in a second language and changed twice from then on.
>
> **C - Mixed.** The page gets the state through the tool, as in A, but works out what needs you and what may start itself, held in step by a suite, as in B.
> - Cost: no change to the state tool in the first build, but the rules for holds still live in two places.
>
> ## Why I recommend A
>
> It keeps one home for each rule, which the charter asks for, and the tool already does most of it. Its delay of a few seconds after a change matters less for a page you read than for one you type into.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

**Answer** (given 2026-12-09T20:00:40-05:00 by Yasin Khan, p-3f0f): "proceed with recommendation" -
option A, everything through the state tool.

### Q2 - whose view a shared project shows, and who may start what (put 2026-12-09T20:02:00-05:00)

Measured for Q2: `progress/people/` holds one person, p-3f0f (Yasin Khan), with one machine. The
owner refusal is `Fail 88 "Phase '...' is owned by ...; only its owner may ... it ..."` in the
wrapper's ownership check (the comment above it: the verbs that change a phase's stage "refuse
anyone else once it has left 'planned', each at 88").

> # 🔶 Whose plan a shared project's page shows, and who may start a phase from it
>
> **This decides what a person sees and may click when several people work on one keel project.**
>
> Some keel projects, keel itself among them, keep their progress in the project's own repo so that several people can work on it, each from their own machine. Every phase then has one owner, and the state tool already refuses anyone else who tries to move that phase on: their session stops at its first step with a message naming the owner. In the terminal, such a project shows "next" as your own next phase and lists each other person's next phase by name. Today keel has one person registered (you, with one machine), so this matters only once a second person joins, but the page's first build has to pick a behaviour.
>
> Nothing here is irreversible: it becomes a decision of the dashboard epic, changeable by a later dated row.
>
> ## The options
>
> > ✅ **A - Show the whole project; offer Start only on your own phases.** Every phase is drawn, with its owner's name on it. Your next phase is marked as yours, and each other person's next is named, as the terminal does. A phase someone else owns shows "owned by <name>" instead of a Start button. On a machine no person is registered for, the page shows everything and offers no Start, saying why (the state tool refuses writes from an unregistered machine).
> > - Measured: the refusal for another person's phase exists in the state tool (the ownership check, exit 88). Not measured: how a refusal for an unregistered machine reads on the page, since there is no page.
>
> **B - Show only your own phases.** Simpler to read, but you lose sight of what others are doing and which of your phases wait on theirs.
>
> **C - Show everything and offer Start on any phase.** The session for someone else's phase would be refused at its first step, so the button would start a session that can do nothing except tell you to ask the owner or hand the phase over.
>
> ## Why I recommend A
>
> It matches what the terminal already shows, and it never offers a button the state tool would refuse.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

(As put in the conversation, A's measured line read: "the refusal for someone else's phase is in the
state tool's code. Not re-run here: the refusal for an unregistered machine, which comes from keel's
own instructions, and how either refusal would look on a page, since no page exists yet." The block
above was written before it was sent and differs in that line only.)

**Answer** (given 2026-12-09T20:02:19-05:00 by Yasin Khan, p-3f0f): "proceed with recommendation" -
option A, the whole project shown, Start only on this person's own phases.

### Q3 - what the page may show from a project with quarantine on (put 2026-12-09T20:04:00-05:00)

Measured for Q3: `ls %USERPROFILE%\.keel\quarantine\` lists 8 project folders. Charter P23 (heading
"Sensitive material never enters a tracked folder") carries no amendment (advisor 3: amendments on
P2, P6, P10, P15, P17, P22, P26 only).

> # 🔶 What the dashboard may show from a project with quarantine on
>
> **This decides whether your three projects that hold sensitive material appear on the page in full, in part, or not at all.**
>
> Keel lets a project hold sensitive material, such as statements or personal records, in a separate folder outside every repo; that is what "quarantine on" means, and three of the six projects still on disk have it (three project names, withheld from this record because they are on the private-names list). Keel's design charter rule 23 says such material never enters a tracked folder and is redacted when anything is drawn from it. The state tool goes further and keeps these projects' whole progress on this machine: it refuses to share it through a repo, because nothing can check that a phase's wording or notes quote nothing identifying. The dashboard would only ever run on this machine, bound to this computer's own address and opened with a key made at each start, but it does display things in a browser, and its session panel shows Claude's conversation, which in these projects can include text read from the sensitive folder.
>
> Nothing here is irreversible: it becomes a decision of the dashboard epic, changeable by a later dated row.
>
> ## The options
>
> > ✅ **A - Show them like any other project, never read the sensitive folder, and mark them.** Their plan, prompts, plans and sessions appear as for any project, with a "quarantine" badge. The page never opens the sensitive folder itself, and it tells the browser not to keep copies of what it shows.
> > - Everything it would show is already in plain files on this machine (the state, the phase documents and Claude's own session logs). UNMEASURED: that the browser honours "do not keep a copy"; it is standard, but no page exists to test it.
>
> **B - Show their plan only.** The tree, stages and what needs you appear, but no phase documents and no session conversation. Sessions for these projects would have to be run from the terminal, which leaves three of your six projects without the largest part of the dashboard.
>
> **C - Leave them off the page.** Simplest and safest; the page then covers three projects today (keel and two others; names withheld from this record, as above).
>
> ## Why I recommend A
>
> The page shows nothing that is not already sitting in plain files on this machine, it never sends anything off it, and B or C would take most of your real work off the page.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

(As put, A's list read "Their plan, phase documents and sessions appear as for any project" and its
claim was split into two bullets, the unmeasured one reading "that the browser honours 'do not keep
a copy'. It's a standard instruction, but there's no page yet to test it on."; the substance is the
block above.)

**Answer** (given 2026-12-09T20:04:31-05:00 by Yasin Khan, p-3f0f): "proceed with recommendation" -
option A, shown like any other project with a quarantine badge, the sensitive folder never read, the
browser told to keep no copy.

### Q4 - which "needs you" flags go on the home page (put 2026-12-09T20:06:00-05:00)

Measured for Q4: `status -Actionable` on keel, captured by advisor 2 at 19:5x while three advisor
dispatches were open, printed 7 lines: 3 progress files not committed; the handoff, STALE; three
dispatches never closed (closed since); 12 open signals, all pushed. The two remote lines (commits
not on the remote, copy behind the remote) need one `git ls-remote`, 1.6 to 1.8 s by the wrapper's
own comment; `status -Json` skips it.

> # 🔶 What the home page lists as needing you
>
> **This decides how long the home page's "needs you" list is, and whether the page ever talks to GitHub.**
>
> The home page is one list, across all projects, of what needs you. The copy listed five things: phases stopped after too many failed rounds, phases waiting for your approval, phases past their due date, waits past their review date, and its own sessions waiting on an answer. Keel's terminal summary already flags many more, through a short form of the summary that prints only lines asking for something. Among them: a keel update not yet acknowledged, progress files not committed, a handoff note gone out of date, a helper whose work was never compared, commits not yet pushed, open reports of keel defects, and work sent from another project. On keel just now that short form printed seven lines, three of them about helpers this session had not yet closed. Two of the flags (commits not pushed, and this copy behind the remote) need a call to GitHub of under two seconds; everything else is read from this machine.
>
> Nothing here is irreversible: it becomes a decision of the dashboard epic, changeable by a later dated row.
>
> ## The options
>
> > ✅ **A - Everything the terminal flags, plus what is waiting for you.** The home list holds every line the terminal's short form prints, as the state tool reports it, plus phases waiting for your approval and page sessions waiting on an answer. The two GitHub flags are read at most once a minute and on a button press, never on every refresh.
> > - Measured: the short form exists and printed seven lines on keel. The once-a-minute reading is a design choice, not measured.
>
> **B - The copy's five only.** A short, calm list; everything else stays in the terminal, and you would see an unacknowledged keel update or unpushed commits only by running the summary there.
>
> **C - A, without the GitHub flags.** The page never talks to GitHub; unpushed commits and a copy behind the remote stay terminal-only.
>
> ## Why I recommend A
>
> One definition of "needs you", the state tool's, so the page and the terminal never disagree; the GitHub reading is rare enough to cost nothing noticeable.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

(As put, the copy's five and keel's extra flags were bulleted lists and "a helper whose work was never
compared" read "a helper whose work was never checked afterwards"; the substance is the block above.)

**Answer** (given 2026-12-09T20:07:49-05:00 by Yasin Khan, p-3f0f): "proceed with recommendation" -
option A, everything the short form prints plus approvals and page sessions waiting, the GitHub
flags at most once a minute and on a button.

### Q5 - where the dashboard lives (put 2026-12-09T20:09:00-05:00)

Measured for Q5: `plugins/keel-surfaces/.claude-plugin/plugin.json` version 0.4.0, description
"Tracker projection and external document grounding for keel projects. The only external-write
surface. Windows only."; its marketplace entry calls it "The only external-write surface and the only
sensitive-material surface in the suite". It holds two skills and no scripts.

> # 🔶 Which part of keel the dashboard is shipped in
>
> **This decides whether installing keel gives everyone the dashboard, and how its releases relate to the rest of keel.**
>
> Keel is installed as a few separately versioned plugins: keel-workflow carries the state tool and the skills every project runs through; keel-project carries project grounding; keel-surfaces carries the parts that face outward, today the tracker-board copy of a plan and reading documents kept outside a project. The dashboard is a server script, a folder of web files and a short skill telling a session how to start and stop it. Keel's design charter rule 12 says a new plugin, skill or script is turned down by default and keel "grows by deepening what exists" (the record does not say who decided it; you approved the project charter that repeats it, as a whole, on 2026-11-26). You already weighed that rule for the dashboard as a whole yesterday and chose to plan it; this question is only where it goes.
>
> Nothing here is irreversible, though moving it after the first release means a release of two plugins and a note for anyone who installed it.
>
> ## The options
>
> > ✅ **A - A third skill in keel-surfaces.** The dashboard's skill, server script and web folder go into the plugin that already holds keel's outward-facing parts. No new plugin; it ships with every keel-surfaces install and is versioned with it.
> > - Measured: keel-surfaces holds two skills and no scripts today, so this adds its first script. Every build of the dashboard will also be a keel-workflow release, since you chose to have the state tool report what the page shows.
>
> **B - A new plugin of its own.** Someone who does not want a dashboard does not install it, and it has its own version. It is the "new plugin" the charter rule turns down by default.
>
> **C - Inside keel-workflow, beside the state tool.** One plugin and one version for the page and the tool it reads. But keel-workflow is what every project loads, so every session would carry a skill most sessions never use.
>
> ## Why I recommend A
>
> It deepens what exists, as the rule asks, in the plugin whose job is already the surfaces outside the terminal.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

(As put, the three plugins were a bulleted list and A's claim split into two bullets; the substance is
the block above.)

**Answer** (given 2026-12-09T20:09:28-05:00 by Yasin Khan, p-3f0f): "proceed with recommendation" -
option A, a third skill in keel-surfaces.

### Q6 - the build workstreams and where they go (put 2026-12-09T20:11:00-05:00)

Measured for Q6: the highest workstream number in use is W103 (`ls` of `progress/nodes`,
`progress/phases`, `progress/closed`, `plan/workstreams`, `plan/prompts`, plus `git grep -o -E
'\bW1[0-9]{2}\b' -- plan progress record`, sorted unique: W101, W102, W103 last); the same instrument
lists W101 and W102, so a W104 would have shown. `keel-state.ps1 order`: W103, W94, W95, W100.

> # 🔶 How the dashboard build is split, and when it runs
>
> **This decides how many separate pieces of work the dashboard becomes, which must wait for which, and whether it runs before or after the three other open pieces of keel work.**
>
> Your five answers so far settle the design: everything goes through the state tool, shared projects show everyone's work with Start only on your own phases, quarantined projects appear with a badge, the home list holds everything the terminal flags, and the dashboard ships in keel-surfaces. Issue 48 suggested building in four slices, each released before the next, with a stretch of real use after each. Keel has three other pieces of open work, none of which touches what the dashboard reads or builds: developing keel from a second machine, freezing and archiving keel's old records (which waits on the first), and resizing keel's skills for their readers.
>
> Nothing here is irreversible: the workstreams are registered in keel's own state, and any can be re-ordered, re-planned or abandoned later. Each workstream's phases are planned only when it is picked up.
>
> ## The proposed split
>
> 1. **W104 - a read-only dashboard.** The state tool learns to report, as data, what needs you and why each phase is or is not next; the server with its security guard; the project menu, the home "needs you" list, the plan as a tree and as lanes, and the side panel with a phase's prompt and plan; the quarantine badge; a free test suite driving a headless browser. Ends with a phase where you use it for real. Needs nothing first.
> 2. **W105 - session history and cost.** The "what has happened" story of sessions per workstream and the list-price cost per phase. Needs W104.
> 3. **W106 - sessions from the page.** Start, resume and reopen a phase's session, the choices bar (mode, model, effort), and the session panel with answers to permission prompts and questions; paid real-session tests only on request. Needs W104. Ends with real use: two sessions in two projects at once.
> 4. **W107 - the items the copy never built.** Drag-and-drop project order, archiving a project, a session with no phase, and colour schemes. Archiving here hides a project on the page only and changes nothing in it; concluding a project stays the state tool's own, separate act. Needs W106, because a session with no phase uses its session runner.
>
> Left out: the copy's budgets and caps, pause button, comments on plan text, and stages driven by buttons (never planned there either), and its hand-off to an outside ticket pipeline (keel has none).
>
> ## The options for when it runs
>
> > ✅ **A - The whole dashboard next.** W104 to W107 run straight after this planning work, then the second-machine work, the old records and the skill resizing, in their current order.
> > - Measured: the current order is this planning work, then those three; none of the three is needed by the dashboard (each touches neither what the page reads nor what it builds, as found at the triage yesterday).
>
> **B - Read-only page first, then the older work, then the rest.** W104 next; then the second-machine work, the old records and the skill resizing; then W105 to W107. You get a useful page soon and the older work is not pushed back far.
>
> **C - The older work first.** The three open pieces, then W104 to W107.
>
> ## Why I recommend A
>
> The design is fresh now, the slices build on each other, and no work outside the three older pieces waits on them. If you would rather the split itself differ (fewer or more workstreams, or archiving done another way), say so too.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

(As put, the five settled answers, the three open pieces of work, each workstream's contents and the
left-out items were bulleted lists; the substance is the block above.)

**Answer** (given 2026-12-09T20:12:31-05:00 by Yasin Khan, p-3f0f): "proceed with recommendation" -
the split as proposed (W104 read-only dashboard, W105 session history and cost needing W104, W106
sessions from the page needing W104, W107 the unbuilt items needing W106; archive a page-only hide;
the never-planned items and the outside pipeline left out) and option A, the whole dashboard next:
W103, W104, W105, W106, W107, then W94, W95, W100.
