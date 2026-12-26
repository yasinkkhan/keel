# W106 - Phase sessions are started, answered and reopened from the dashboard

**Status: DELIVERED 2026-12-26 - closed out; every phase delivered.** · **Created:** 2026-12-24 · **Last updated:** 2026-12-26

**Parent:** E4 (`plan/epics/E4_local-web-dashboard.md`)
**Goals:** G1, G7
**Repos:** keel (this repository's own top folder)
**Source:** epic E4's ledger row "Sessions from the page", its done-means for W106 and the W106 rows of its
section 9; planned at W106.0, whose `progress/phases/W106.0/artifacts/grounding.md` and `investigation.md`
hold the measurements and the questions put to the operator
**Related:** W104 (the server and page this extends); W105 (the session records, which the page reads); W107
(a session with no phase uses this runner, and the one trial of the whole dashboard)

<!-- keel:phases W106.1,W106.2,W106.3 run=W106.1,W106.2,W106.3 -->

---

## 1. The finding

The dashboard shows what is next and cannot act on it: every phase is still started in a terminal or an
editor, and a session that waits on an answer is seen only in the window it runs in. The installed Claude
Code can be run by another program that relays its prompts, which is what this work builds on.

"p<n>" is a probe in `%USERPROFILE%\.keel\projects\keel\phases\W106.0\scratch\`, run once, with what it
printed beside it in `p<n>.out`, or in `p<n>-<part>.out` or `p4<letter>.out` where it ran in parts. They
drove Claude Code in a scratch folder on the Haiku model. `p8` to `p10` ran after the plan review and `p11`
after the second verify round, to answer them; `p7`, which kept no output, is taken again in `p11`.

**Measured 2026-12-24, at keel commit `0921cce`, Claude Code 2.1.357:**

- **The dashboard acts on nothing.** `keel-dashboard.ps1`, read whole: its one POST route is `/api/refresh`;
  any other POST is 405; one thread waits up to 200 ms for a request, then does its upkeep.
- **Permission prompts reach a hosting program.** `p2.out`: started with `--permission-prompt-tool stdio` in
  manual mode, a file write arrived as a `can_use_tool` request; allowed, the file existed; denied with a
  message, it did not, and the reply quoted the message.
- **Questions arrive the same way.** `p2.out`: a request for the tool `AskUserQuestion` held two questions
  with their options; answered by question text, both answers were repeated back right. `p8-ask.out`: two
  choices sent as `Apple, Pear` and an answer in free words, on no list of options, came back right too.
- **A turn can be stopped without ending the session.** `p2.out`: an interrupt gave a result of
  `error_during_execution`, and the next message was answered.
- **A request can be withdrawn.** `p8-cancel.out`: an interrupt while a permission waited brought a
  `control_cancel_request` naming that request, then a result of `error_during_execution`; when its input was
  closed the session left with exit 1.
- **The mode of a running session can be changed.** `p8-cancel.out`: switched from manual to `acceptEdits`,
  it sent a `status` message with the new mode and then wrote a file without asking.
- **The models can be asked for before any message.** `p1.out`: `initialize` was answered in 0.4 s with 15
  models, 14 of them with effort levels and one, Haiku 4.5, without.
- **A refused flag shows at once.** `p1.out`: a made-up flag gave exit 1, `error: unknown option` on the
  error stream and no message on the output.
- **A page session can be recognised afterwards.** `p3.out`: its transcript's `user` and `assistant` records
  all carry the entrypoint `sdk-cli`, and the first user record holds the first message word for word.
- **Resuming keeps one file.** `p3.out`: resumed from another folder, the session's one transcript grew from
  107 to 118 records and no second file appeared.
- **One session open twice loses work.** `p8-twice.out`: two processes resumed one session; the first was
  told ALPHA, the second BRAVO, the first CARGO. Resumed again, the session listed ALPHA and BRAVO: it had
  lost a message it had answered, which is still in its file, on a second branch from the same reply. Neither
  process was refused.
- **The file says which branch goes on.** `p11.out`, over that transcript: CARGO's reply is the later of the
  two, and the last `last-prompt` record before the resume names BRAVO's in its `leafUuid`; the resumed
  session went on from BRAVO's.
- **An open session names itself.** `p6.out`: while it ran, a file in `%USERPROFILE%\.claude\sessions\` named
  for its process id held its session id and status; after it closed no file there held that id. `p11.out`:
  three sessions open in VS Code in this project's folder had such a file too, with the entrypoint
  `claude-vscode` and a live process.
- **An id cannot be started twice.** `p6.out`: `--session-id` with the id of an existing session gave exit 1,
  "already in use".
- **What each mode does with a file write.** `p4m.out`: `auto` and `acceptEdits` wrote it unasked; `dontAsk`
  refused it unasked; `plan` asked for its plan to be approved. A running session answered a switch to
  `bypassPermissions` with an error.
- **Images arrive.** `p4i.out`: two images in one message were named right, in order.
- **A working session outlives its host unless Windows is told otherwise.** `p8-midturn.out`: with the host
  killed in the middle of a turn, the session still ran 45 s later. `p9.out`: put in a Windows job object set
  to end with its host, it was gone in 0.1 s; without one it still ran after 10 s. `p4k.out`: with the host
  killed while a permission waited, it was gone within 14 s. `p2.out`: closing the input of an idle one ended
  it in 0.6 s.
- **The end of a transcript tells waiting from working.** `p8-tail.out`: while a permission waited, the last
  record was the assistant's `tool_use`; while an allowed command ran, a `call-started` record followed it.
  Killing the session changed neither.
- **An added instruction holds from the start only.** `p10-instr.out`: a word given with
  `--append-system-prompt` was known to a new session and still known when it was resumed; a session started
  without one and resumed with one answered NONE.
- **An MCP server can be denied by name.** `p10-deny.out`: `init` listed the servers `pa` and `pb`; with
  `--settings` holding `deniedMcpServers` for `pa`, it listed `pb` alone.
- **Windows PowerShell 5.1 can host one.** `p5.out`: text with an accent and a check mark came back
  unchanged, and the longest single look at its output took 10 ms.
- **The server's children inherit git settings meant for reading.** `keel-dashboard.ps1` sets
  `GIT_OPTIONAL_LOCKS` and adds a `GIT_CONFIG_COUNT` entry in its own process, which every child inherits; a
  session that commits must not have them.
- **`status -Report` says who may start what.** `Get-PhaseReasons` in `keel-state.ps1`, read: a phase that is
  not next carries every reason from a closed list of twelve kinds, `lower-first` standing only where no
  other does. The report's `next` has a kind besides the id; `Get-OrderWalk`'s comment names `plan W<n>` and
  `close W<n>`.

**Not measured, each settled by the phase named:** a page-started session that loads keel's own skills and
runs a phase's first step (W106.1, paid); how long a permission prompt may wait (W106.1); which claude.ai
connector hides which plugin's server, a lesson of the downstream copy (none: D17 needs no list of them);
what a transcript ends in when several tools were asked for at once, or while a question waits (W106.3);
whether the last `last-prompt` record names the branch in every transcript, one having been read (W106.3); a
file in `.claude\sessions` for a session in a plain terminal (W106.1).
**Not read:** the downstream copy's source, which is not public. `stdio` as a value is on none of the public
pages advisor 1 read; Anthropic's own Agent SDK passes it.

## 2. Scope decision - what this workstream does not repair

- **A session with no phase, project order, archive, colour schemes, and images in a new session's box:**
  W107 (E4 section 9).
- **Two sessions of one project overwriting each other's files.** The page warns and lets the operator go on
  (D2); it separates nothing. A copy of the folder per session was offered and not chosen.
- **A session open in a terminal or an editor is named, never answered or taken over from the page.**
- **A session on another machine** is not seen.
- **What Claude Code's hosting channel does after an update.** It is not a documented contract (D5). A start
  that fails says why; nothing here keeps an older Claude Code.
- **Budgets, caps and a pause control:** left out by E4 section 2.
- **Real use:** W107's trial (E4 D13).

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-24 | Start is offered on whatever the project names as next: a phase, `close W<n>` or `plan W<n>`. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-24, approving option A put to them at W106.0's Q2 ("proceed with recommendation"). It widens E4's "phase sessions"; recorded as E4 D20. Rejected: phases only, which would send them back to a terminal at the end of every workstream. |
| **D2** | 2026-12-24 | A session started in a project that already has one open starts only after a warning that names the open one and what it works on, and a confirm. Sessions open in an editor or a terminal count. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-24, approving option A put to them at W106.0's Q1 ("proceed with recommendation"); recorded as E4 D19. Rejected: refusing it, since an idle session would block Start; a copy of the folder for each session. Cost kept: once confirmed, two sessions can still clash. |
| **D3** | 2026-12-24 | One session is never open twice: the server refuses to resume a session that a running process holds, whoever started it. | **Proposed by the planning session**, from section 1: messages are lost and nothing warns. The operator was told at Q1 that this would be planned. |
| **D4** | 2026-12-24 | Three phases: W106.1 the runner on the server, with a suite; W106.2 the page; W106.3 what happens after a stop, images, and the release. | **Proposed by the planning session.** The runner is judged on processes and refusals and the page on a browser, as W105 split. What survives a restart is a subject of its own. Rejected: two phases, whose second would hold the whole page and all of reopening. |
| **D5** | 2026-12-24 | Sessions run as `claude.exe -p` with stream-json both ways and `--permission-prompt-tool stdio`. | **Proposed by the planning session.** It works as measured and is what Anthropic's Agent SDK uses, but no public page documents the value. Rejected: an MCP permission tool, which is documented and would need a second server and still not carry questions as measured here. The operator was told of the risk with Q1. |
| **D6** | 2026-12-24 | The server writes every session's first message itself, from the item's id: `start phase <id>` for a planned phase, `resume <id>` for one under way, `close out <W>`, `plan <W>`. Continue is the second of these: a new session that takes the phase up from its records. Reopen is another thing: an earlier page session resumed by its own id, with its conversation. The page sends an item, never text, to start one. | **Proposed by the planning session**, from issue 48, the phrases keel's entry skills name and, for `plan <W>`, the words `status` prints. |
| **D7** | 2026-12-24 | Start is offered on an unfinished phase that is next or whose only reason is `lower-first` or `tie`, saying in that case what comes first or what it is tied with; every other reason, D2 of E4's ownership among them, shows itself in place of the control. The server decides, and refuses with 409 and the reason what it does not offer. | **Proposed by the planning session**, from E4 D1, D2 and section 9 ("Controls only where they work"). Starting out of order is the operator's to choose; a need or a hold is not. |
| **D8** | 2026-12-24 | Modes offered: manual, acceptEdits, auto, plan and dontAsk; never `bypassPermissions`. "My settings" is first for mode, model and effort, and passes no flag. | **Proposed by the planning session**, from issue 48. It follows the operator's own Claude Code settings. It is not called "default", which is also the first entry of Claude Code's model list, left out here as the same choice, and the name a session in manual mode reports, shown here as manual. |
| **D9** | 2026-12-24 | A permission offers Allow and Deny, for that one request. "Always allow" is not offered. | **Proposed by the planning session**: a standing permission granted from a small box is easy to give and hard to see afterwards. Changing the mode for the session is offered instead, in plain sight. |
| **D10** | 2026-12-24 | The settings file E4 D11 allows, `%USERPROFILE%\.keel\dashboard\settings.json`, holds the last choices, D17's names, and one line per page-started session: its id, project, item, which of D6's four messages it was sent, and start time, and none of the conversation. Reopening goes by that line, and checks the transcript's entrypoint and first message against it. | **Proposed by the planning session.** The downstream copy searched every transcript for a matching first message; the server knows what it started, so it need not guess, and a second session of one phase is told from the first. |
| **D11** | 2026-12-24 | The routes that carry conversation or act on a session are all POST, behind E4 D8's guard. Reading a session is a POST too. | **Proposed by the planning session.** E4 D8 asks for the Origin on the session route, and a browser sends none on a same-origin GET. |
| **D12** | 2026-12-24 | The server opens the transcript of a page-started session, to show its earlier conversation when it is reopened and what it was doing when it stopped, and no other transcript. | **Proposed by the planning session**, amending W105.2-C11's bound that the server opens none. What it reads goes only to the guarded route and is stored nowhere. |
| **D13** | 2026-12-24 | A hosted session gets the environment the server was given, without any `CLAUDE*` variable or `NO_COLOR`, and without the git settings the server adds for its own reads. | **Proposed by the planning session**, from E4 section 9 and section 1. |
| **D14** | 2026-12-24 | Stopping the dashboard, or losing it, ends its sessions at once: each runs in a Windows job object that ends with the server. A start fails, saying so, when the job cannot be made. `SKILL.md` says so, and says to start the server from a terminal and not from a Claude session, whose end can take it along. | **Proposed by the planning session**, from section 1. Rejected: leaving it to Claude Code, whose session goes on working with nobody able to see or answer it. Work kept in files stays; reopening picks up the conversation. |
| **D15** | 2026-12-24 | The runner gets a suite of its own, `scripts/test-dashboard-runner.ps1`, with a stand-in for `claude.exe`; page rows go in `scripts/test-dashboard.ps1`. Paid rows run only under `-Live`, on Haiku, in a scratch project, each session capped at 0.50 dollars, and never in a check at commit, push or on GitHub. They run under the operator's own Windows profile, where Claude Code is signed in; every other row runs under a scratch one. | **Proposed by the planning session**, from E4 D9. The suite copies no sign-in to another profile. |
| **D16** | 2026-12-24 | One release, cut at W106.3: `keel-surfaces` 0.8.0 and marketplace 0.104.0; `keel-workflow` stays at 0.93.0. W106.1 bumps both once; W106.1 and W106.2 push to `main` with no tag. | **Proposed by the planning session**, from E4 D7 and `CONTRIBUTING.md` "Versioning". |
| **D17** | 2026-12-24 | The panel lists the MCP servers `init` names, each with its status. Names listed in the settings file under `denyServers` are denied to every page session with `--settings`; the operator adds one there when a connector hides a plugin's server. | **Proposed by the planning session**, from E4 section 9's lesson and section 1. Rejected: working out by itself which connector hides which server, which nothing measured here tells. |
| **D18** | 2026-12-25 | A close-out or a workstream to plan that the project lists as belonging to nobody is refused on the page, with that reason. It is started from a terminal, as before. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-25, approving option 1 put to them at W106.1's human gate ("proceed with recommendation"). It reads D1's "whatever the project names as next" as written: the state tool names an unowned item to nobody. Rejected: starting it from the page, which would let two people start the same work at once. Cost kept: a trip to a terminal, for work with no planning phase of its own in a shared project. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W106.1** | The runner: the dashboard server starts, continues, answers, interrupts and ends Claude sessions for what a project names as next and for phases that may start, refuses the rest with the reason, warns of a session already open and never opens one twice; the model list and the remembered choices; guarded routes; the list of page sessions and their status; a suite of its own with a stand-in and paid rows under -Live; versions bumped, no release | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/wrappers/` and its `SKILL.md`, `scripts/test-dashboard-runner.ps1`, `scripts/check-suite-docs.ps1`, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated | push to `main` |
| **W106.2** | The page: a Start or Continue control where one works and the reason where not; the choices bar; the session panel with the whole conversation, permissions, questions, replies, stop and end; page sessions waiting on an answer on the home list; suite rows; no release | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/web/`, `scripts/test-dashboard.ps1`, `CHANGELOG.md` | push to `main` |
| **W106.3** | After a stop: a stopped page session says what it was doing and reopens with its earlier conversation; pasted images in a reply; the skill text and the release cut | agent | keel | - | `plugins/keel-surfaces/skills/keel-dashboard/`, both dashboard suites, `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated, the tag `v0.104.0` and the `release` branch | push to `main`, the tag and `release`; read GitHub's suites run |

**Run order: W106.1, W106.2, W106.3**, numeric order: the page drives the runner, and reopening needs both.

The next runnable phase is **W106.1**.

## 5. Phases in detail

Every check below is unmeasured at W106.0, because the thing it checks is not built; the control each names
is a suite row or a command the phase runs and reports with what it printed. W106.3-C9 and W106.3-C10 name a
control that could be run now, and say what it printed.

### Phase W106.1 - the runner

**Starting.** A route takes a project, an item and the choices, works out from the project's last report
whether the item may start (D1, D7), the same answer the project's page data gives for every unfinished item,
with the reason where it may not, and starts `claude.exe` in the project's root with a new session id, the
first message of D6 and a fixed added instruction that the session runs in the dashboard, what that means for
its questions, and how the operator restarts it there. Another route resumes a session by id, for ids in the
settings file alone (D10); a resumed session keeps the instruction it was started with, so none is passed
again. With a session of that project already open it answers with who holds it (its start, and the page item
or the phase it last moved, or that this is not known) and starts only when asked again with a confirm (D2).
A session is open when a file in `.claude\sessions` names a folder in the project and its process is alive.

**Relaying.** Each session's output is read line by line without holding up a request, and kept as events in
memory; another route gives a session's status and its events since a number. Status is one of working,
waiting on a permission, waiting on a question, waiting on a reply, and ended with its exit code and last
error; an exit code after End is no error. The overview's answer lists every page session with its project,
item and status, and nothing it said. Further routes reply, answer a permission or a question, interrupt,
switch the mode, and end. A request withdrawn by a `control_cancel_request` leaves the list. Message text is
never cut; a tool's input or result may be, saying how many characters were left out.

**Choices.** The model list comes from `initialize`, asked off the request loop with a time limit, the first
time a request asks for the choices and never when the server starts, so the page suite, whose page does not
ask until W106.2, starts no Claude Code. Until it is read, "my settings" alone is offered. The last choices
are kept in the settings file (D10). `-Claude <path>` names another program than the installed one, which is
how a suite never starts the real one.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | starts sessions for what is next and for phases that may start | W106.1-C1, W106.1-C2 |
| R2 | refuses the rest with the reason | W106.1-C2 |
| R3 | continues, answers | W106.1-C1, W106.1-C3 |
| R4 | interrupts, ends | W106.1-C4 |
| R5 | warns of a session already open | W106.1-C5 |
| R6 | never opens one twice | W106.1-C6 |
| R7 | the model list | W106.1-C7 |
| R8 | the remembered choices | W106.1-C8 |
| R9 | guarded routes | W106.1-C9 |
| R10 | the list of page sessions and their status | W106.1-C16 |
| R11 | a suite of its own with a stand-in | W106.1-C12 |
| R12 | paid rows under -Live | W106.1-C13 |
| R13 | versions bumped, no release | W106.1-C14 |
| R14 | the project's page data says of each unfinished item whether it may start, or why not | W106.1-C2 |
| R15 | the added instruction | W106.1-C1 |
| R16 | the mode switch | W106.1-C4 |
| R17 | the servers a session has, and the denied names | W106.1-C16 |
| R18 | sessions end with the server | W106.1-C17 |
| R19 | the resume route, for the server's own sessions | W106.1-C6 |

W106.1-C10, W106.1-C11 and W106.1-C15 bound the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W106.1-C1** - The stand-in records its command line, folder, environment and input: the folder is the
  project's root, the first message is D6's for each of the four kinds of item, the chosen mode, model and
  effort are passed once and "my settings" passes no flag, and the added instruction is passed once at a
  start and not at a resume. It sees no `CLAUDE*` variable, no `NO_COLOR` and no git setting the server
  added, with all of them set where the server was started but a git setting of the operator's own, which it
  does see. Control: the same variables are in the environment of a plain child of that shell. (from D1, D6,
  D8, D13)
- **W106.1-C2** - Over fixtures holding each kind of reason `Get-PhaseReasons` can print but `unexplained`, a
  start succeeds for what is next, a phase, a close-out and a workstream to plan each once, and for a phase
  whose only reason is `lower-first` or `tie`, and for each other is refused with 409 and names the reason;
  nothing starts. The project's page data says the same of each item. Another person's phase, a machine
  registered as no one, a concluded project and a missing root are refused too. Control: delivering the
  needed phase makes the refused one start. (from D1, D7, E4 D2)
- **W106.1-C3** - A reply reaches the stand-in as sent, accents and line breaks included; an allowed request
  is answered with its own input, a denied one with the operator's words, two questions with both answers,
  several choices joined by a comma and a space as `p8-ask.out` shows; a request withdrawn or answered twice
  is refused with 409. Control: an answer naming another request's id changes nothing.
- **W106.1-C4** - An interrupt ends the turn and the session takes the next reply; a mode switch reaches the
  stand-in and the status shows the mode it reports back; End closes the input and, when the process has not
  left within a stated time, stops that process and what it started and no other. An exit code after End is
  not shown as an error, and the same code without End is. Control: a second session beside it goes on.
- **W106.1-C5** - With a session of the project open, page-started or not, a start answers with who holds the
  project and starts nothing; repeated with the confirm it starts. A session in another project, in a folder
  whose name only begins like the project's, and one whose process is gone draw no warning. The phase also
  reads, once, the file a session open in a plain terminal and one in an editor leave, and reports that the
  server counts both. Control: the same start with none open begins at once. (from D2)
- **W106.1-C6** - Resuming a session that a running process holds is refused with 409 and names the process,
  confirm or no confirm; an id that is not in the settings file is refused with 409 too. Control: once that
  process ends the same request is accepted. (from D3)
- **W106.1-C7** - The models and each one's effort levels equal the stand-in's `initialize` answer; a model,
  effort or mode not offered, `bypassPermissions` among them, is refused with 400. With a stand-in that never
  answers, the overview is still answered within 2 s, "my settings" alone is offered and the asking process
  is stopped. The list's own `default` is not offered, a reported mode of `default` reads manual, and a
  server nobody asks for choices starts no process. Control: another stand-in list gives another offer. (from
  D8)
- **W106.1-C8** - The choices survive a restart of the server; the settings file is written to a temporary
  file then replaced, and holds the choices, D10's lines and D17's names, and no marker put in a message, a
  reply or a tool result. An unreadable settings file is reported, not overwritten. Control: the marker is
  found in the stand-in's record of its input. (from D10)
- **W106.1-C9** - Each new route, without the key, with a foreign Origin, with none, or with another content
  type, is 403 and starts, sends or shows nothing; a GET is 405; a body over its route's stated cap is 413.
  Control: the same request with all three is accepted. (from D11, E4 D8)
- **W106.1-C10** - Bounds the phase: with three sessions each writing 2,000 lines, a request for the overview
  is answered within 2 s throughout, both state-tool reads still run, every event arrives once and in order,
  and a message of 200,000 characters arrives whole. Control: a stand-in line dropped on purpose is missed by
  the same count.
- **W106.1-C11** - Bounds the phase: the server writes only the settings file and the reader its records; no
  state, project folder or transcript changes but by the stand-in. Control: a file planted in the window is
  found. (from E4 D11, D17)
- **W106.1-C12** - The new suite passes, is run by a section of its own in `scripts/check-suite-docs.ps1` and
  never starts the installed Claude Code. It fails when each of these is broken in a copy of the server: the
  reason test, the warning, the one-holder test, the environment, the Origin test, the job object. Control:
  an unbroken copy passes. (from D15)
- **W106.1-C13** - Under `-Live`, on Haiku with each session capped: a start reaches a result; a permission
  and a question with several choices are answered; an interrupt withdraws a waiting permission; the mode is
  switched; a session resumed by id remembers; a permission left waiting ten minutes can still be answered; a
  server killed in the middle of a turn leaves no session process 10 s later; and in a scratch keel project a
  start loads keel's entry skill. Run under the operator's profile, the rows list what they made there (the
  project's state and records, its transcripts, lines in the settings file) and remove those alone, by exact
  path or id; a listing of the `.keel` and `.claude` folders they touch, taken before and after, shows no
  other difference that names the scratch project. The phase reports each row and what the run cost. Control:
  a made-up flag is refused. Without `-Live` the suite says these did not run. (from D5, D14, D15)
- **W106.1-C14** - Versions read `keel-surfaces` 0.8.0, `keel-workflow` 0.93.0, marketplace 0.104.0; each
  statement in the changelog entry holds when re-taken; `SKILL.md` and the script's header no longer say the
  server writes nothing or starts no session, and say what this phase makes true; no tag `v0.104.0` exists.
  Control: the same `git ls-remote` finds `v0.103.0`. (from D16)
- **W106.1-C15** - Bounds the phase: `web/` and `plugins/keel-workflow/` are unchanged from `v0.103.0`, and
  the page suite passes. Control: the same `git diff --stat` names the server.
- **W106.1-C16** - The overview's answer lists sessions in two projects with the status each stand-in is in,
  through all five kinds, and holds no marker put in a message; a session's status holds the servers of its
  `init`; a name under `denyServers` is passed by `--settings` and with none no `--settings` is. Control: the
  marker is in the session route's answer. (from D11, D17)
- **W106.1-C17** - With the server closed, and again with it killed, a stand-in in the middle of a turn and a
  process that stand-in started are gone within 10 s. In a copy of the server whose job object cannot be
  made, a start is refused, says so and leaves no process. Control: a stand-in started outside the server
  still runs. (from D14)

**Repos:** keel
**Due:** -
**Enact:** push to `main`. **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** high - the server stops being read-only and starts programs that can change files, for whoever
holds its key. C2, C5, C6 and C9 are the guard. The `-Live` rows cost a little usage.
**Out of scope for this phase:** anything on the page; reopening after a restart; images.

### Phase W106.2 - the page

**Controls.** What is next, and each phase line in the list, the tree and the side panel, carries Start when
planned and Continue when under way (D6), or the reason it has none; an item with a page session has "Open
session", and one whose session finished the phase reads "done in session". A refusal shows beside the
control that caused it. The warning of D2 stands on the page itself, with the open session named and a button
to go on. The choices bar offers mode, model and effort, and the panel can switch the mode of its session.

**The session panel** has the whole panel's height, and an address of its own. It shows the conversation in
order, with headings, bold, lists, tables and code built as elements and never parsed as HTML; each tool call
folded to a line; each permission with Allow and Deny and what it is for; each question with its options and
a box of its own, answered from the reply box too when there is one. It shows the status, the mode, model and
effort, the context used, the cost Claude Code reports, whether the cache is probably warm (by the time since
the last response, against a cache time the phase states and sources), and the MCP servers the session has.
The reply box grows with its text; Enter sends, Shift+Enter breaks the line; "Proceed with recommendation" is
there while a reply is waited on; Stop ends the turn, and End ends the session in one click. The message that
waits is marked where it stands, with a link to it when it is out of view.

**The home list** gains a line for each page session waiting on a permission, a question or a reply (E4 D4).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | a Start or Continue control where one works, the reason where not | W106.2-C1, W106.2-C2 |
| R2 | the choices bar | W106.2-C3 |
| R3 | the panel with the whole conversation | W106.2-C4 |
| R4 | permissions | W106.2-C5 |
| R5 | questions | W106.2-C5 |
| R6 | replies | W106.2-C6 |
| R7 | stop and end | W106.2-C7 |
| R8 | waiting page sessions on the home list | W106.2-C8 |
| R9 | suite rows | W106.2-C10 |
| R10 | "done in session" | W106.2-C1 |
| R11 | the whole panel, with an address of its own | W106.2-C4 |
| R12 | whether the cache is probably warm | W106.2-C4 |
| R13 | the mode switch in the panel | W106.2-C3 |
| R14 | the waiting message marked, with a link to it | W106.2-C8 |

W106.2-C9 and W106.2-C11 bound the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W106.2-C1** - Over the suite's fixtures, every place that shows an unfinished item shows a control
  exactly where the server would start or continue it, and elsewhere the reason; a click starts it and the
  panel opens. A close-out and a workstream to plan that are next have theirs; a phase its session has
  delivered reads "done in session". Control: a delivered need brings the control. (from D1, D7, E4 D2)
- **W106.2-C2** - With a session open in the project, a click shows the warning with that session named and
  starts nothing; going on starts one and leaving it starts none. A refusal's text stands beside its own
  control. Control: with none open there is no warning. (from D2)
- **W106.2-C3** - The bar offers "my settings" first and what the server offers, with only the chosen model's
  effort levels; a choice is there after a reload and goes with the next start; a mode chosen in the panel
  reaches the stand-in and the panel shows what it reports back. Control: a second list from the stand-in
  changes the bar.
- **W106.2-C4** - Every message of a scripted conversation is there once, in order and whole, one of 200,000
  characters included; a cut tool result says how much is left out; the formatted kinds are elements; a
  marker that is an HTML element shows as text. Context, cost, mode, model, effort and servers equal the
  stand-in's. The open session fills the panel's height, its address opens it again, and the cache reads warm
  just after a response and not after the stated time. Control: an element the page makes is found. (from E4
  D8)
- **W106.2-C5** - Allow, Deny with words, a choice, several choices and free text each reach the stand-in as
  given; two questions have two boxes, and each can be answered from the reply box; a withdrawn request
  leaves the panel. Control: Deny does not allow.
- **W106.2-C6** - Enter sends once and Shift+Enter does not; the box grows; the "Proceed with recommendation"
  button is there only while a reply is waited on and sends those words; text being typed survives the page's
  own redraws. Control: an empty box sends nothing.
- **W106.2-C7** - Stop ends the turn and the session answers again; End ends it in one click; a session that
  ended by itself says so with its last error. Control: closing the panel ends nothing.
- **W106.2-C8** - A page session waiting on each of the three kinds has one line on the home list and counts
  in the menu, and it leaves within 5 s of the answer. In the panel the waiting message carries its mark, and
  the link to it shows only while it is out of view and brings it into view. Control: a session at work has
  none of these. (from E4 D4)
- **W106.2-C9** - Bounds the phase: two sessions in two projects, and two in one, run side by side with each
  answer reaching its own; over two transcripts overlapping in time in one project, each session's record
  holds only its own phase and cost. Control: exchanging the two transcripts' commands exchanges the records.
- **W106.2-C10** - Both suites of the page and the reader pass. Run with `-AgainstServer` on the `v0.103.0`
  copy, the page suite reaches its end, every new `-case-` row fails and no row that release passed fails,
  apart from rows this phase changed, each named. `-Claude` with the stand-in is passed to every server that
  has the parameter, and no run starts the installed Claude Code. Control: the suite as `v0.103.0` shipped it
  passes on that copy.
- **W106.2-C11** - Bounds the phase: conversation text is in no address, in nothing the browser stores and in
  no answer but the session route's; a project with quarantine on starts and shows a session with its badge,
  and its name is in no address. Control: the marker is found in the session route's answer. (from E4 D3)

**Repos:** keel
**Due:** -
**Enact:** push to `main`. **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - the largest page change so far, judged only by a browser suite until W107's trial.
**Out of scope for this phase:** reopening after a restart; images; the release.

### Phase W106.3 - after a stop, images, and the release

**After a restart**, an item whose page session stopped says what it was doing, read from the end of its
transcript, counting `user` and `assistant` records and the `call-started` one that says a tool ran: "stopped
while waiting on you", with the first line of its last message or the tool it asked for; the same, saying its
turn had been stopped, where the last record is the interrupt's own; or "stopped mid-work". What it was doing
is read on that same branch. The transcript is read off the request loop, again only when its size or time
changed, and from where the last read stopped. "Reopen" resumes that session under its own id, after showing
the earlier conversation from the transcript (messages, replies, tools with results, on the branch the
resumed session goes on from, which the last `last-prompt` record names and the last message in the file may
not) and a line that it was reopened. It is offered only for a session in the server's own list (D10) whose
transcript is there, was run headless and opens with the message the server sent, and which no process holds
(D3). The item's own control, Start or Continue (D6), stays beside it. A second warning, as D2, applies.

**Images.** Up to 20 images can be pasted into a reply, each shown small with Remove, and a reply may hold
images alone. The phase sets the size limits, from what the installed Claude Code takes, and the page says
when one is refused.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | a stopped session says what it was doing | W106.3-C1 |
| R2 | it reopens | W106.3-C2, W106.3-C3 |
| R3 | with its earlier conversation | W106.3-C4 |
| R4 | pasted images in a reply | W106.3-C5 |
| R5 | the skill text | W106.3-C8 |
| R6 | the release cut | W106.3-C9, W106.3-C10 |
| R7 | transcripts read once, from where the last read stopped | W106.3-C11 |

W106.3-C6 and W106.3-C7 bound the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W106.3-C1** - Over transcripts ending in a waiting message, a pending permission, a pending question, a
  tool under way, two tools of which one waits, an interrupted turn, and each of those followed by
  `last-prompt` and `cost-state` records, the item says the matching text. Control: the same transcript with
  one more reply says the other. The shapes of the pending question and the two tools are first taken from a
  real session and reported. (from D12)
- **W106.3-C2** - After the server is stopped and started, Reopen resumes the same id in the same folder and
  the conversation goes on in the same transcript, with no second one; the panel says it was reopened, the
  item's own control, Start or Continue, stands beside Reopen until then, and with another session of the
  project open Reopen brings D2's warning first. Control: a copy of the server that adds `--fork-session`
  makes a second transcript, and the row fails on it. (from D2)
- **W106.3-C3** - Reopen is not offered, and is refused with 409 when asked for, where: a process holds the
  session; the transcript is gone; its entrypoint is not `sdk-cli`; its first message is another; the id is
  not in the server's list. Control: each of the five put right brings it back. (from D3, D10)
- **W106.3-C4** - The earlier conversation shown equals the transcript's messages, replies and tools, once
  and in order, with no internal record and no thinking; of a transcript with two branches, only the one the
  resumed session answers from. A `-Live` row makes such a transcript by opening one session in two
  processes, as `p8.py` does, and compares what is shown with what the resumed session says it remembers; if
  the last `last-prompt` record does not decide it, the phase says what does. Control: a marker in an
  internal record is not on the page and one in a message is.
- **W106.3-C5** - Images pasted reach the stand-in byte for byte and in order; a removed one does not; the
  twenty-first and one over the limit are refused on the page and by the server, and the largest message
  allowed holds up no other answer beyond 2 s. A `-Live` row names two colours right. Control: a reply with
  no image sends none.
- **W106.3-C6** - Bounds the phase: the server opens the transcript of no session but one in its own list.
  Decided by reading: every call in the server that opens a file is listed with the paths it can be given,
  and none can be given another transcript. A marker in a terminal session's transcript reaches no answer
  either. Control: the list names the call that reads a page session's transcript, and the marker in that one
  does reach an answer. (from D12)
- **W106.3-C7** - Bounds the phase: every free dashboard suite passes, and the `-Live` rows pass on the
  release's own code, with what they cost reported. Run on W106.2's commit, every new page row fails and no
  older one does, apart from rows this phase changed, each named. Control: the suite as W106.2 left it passes
  on that commit.
- **W106.3-C8** - `SKILL.md`, its description and the script's header hold no "read-only", in capitals or
  not, that is said of the server, and say what the released dashboard starts, writes and opens, that
  stopping it ends its sessions, and to start it from a terminal (D14); each statement holds when re-taken.
  Control: the same search, ignoring case, of `v0.103.0` finds two in `SKILL.md` and one in the script.
- **W106.3-C9** - `CHANGELOG.md`'s `## marketplace 0.104.0` entry matches what ships; each statement in it
  holds when re-taken. Control: the changelog's newest entry, read 2026-12-24, is `## marketplace 0.103.0`.
  (from D16)
- **W106.3-C10** - `git ls-remote origin` shows the tag `v0.104.0`, `release` and `main` at the release
  commit, and GitHub's suites run for it concluded `success`. `post-enact`: they exist only after the push.
  Control: the same command, run 2026-12-24 for `v0.103.0` and `v0.104.0`, printed one line, `v0.103.0` at
  `7978e97`. (from D16)
- **W106.3-C11** - With a page session's transcript of 30 MB, the overview is answered within 2 s while it is
  read; left alone, it is not opened again; grown by one message, only the part after the last read is read,
  shown by the bytes the server counts. Control: a changed transcript that is shorter than before is read
  from its start.

**Repos:** keel
**Due:** -
**Enact:** push to `main`, the tag `v0.104.0` and the `release` branch. **Reversible:** partial ·
**Observable:** yes
**Waiting risk:** none
**Risk:** medium - a session reopened wrongly loses work; C2 and C3 are the guard.
**Out of scope for this phase:** a session with no phase, and anything else of W107.

### Delivery record - W106.0 (appended 2026-12-24, from `progress/phases/W106.0/artifacts/delivery-record.md`)

**Phase:** W106.0, planning workstream W106 (phase sessions are started, answered and reopened from the
dashboard), kind plan. Delivered 2026-12-24.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W106_sessions-from-the-page.md` (the spec), decisions D19 and D20 appended to
`plan/epics/E4_local-web-dashboard.md`, `plan/prompts/W106.1-prompt.md`, and this phase's artifacts under
`progress/phases/W106.0/artifacts/`. The commit that carries them is pushed to `main` after this record is
written; its hash is in the session's hand-back.

**What it produced:** a spec with three phases in numeric run order - W106.1 the runner on the server, W106.2
the page, W106.3 what happens after a stop, images and the release (marketplace 0.104.0) - with decisions D1 to
D17 and 39 checks, 17, 11 and 11 by phase. D1 and D2 are the operator's.

**A correction to W106.3, which outranks the spec's text for that phase.** Section 5 says the last
`last-prompt` record of a transcript names the branch a resumed session goes on from, and that what a stopped
session was doing is read on that branch. Measured after the last verify round, the first does not hold and the
second would lose what matters:

- `p12.out`, over the two scratch transcripts that branch: in `p8-twice.out`'s, the resumed session went on from
  record 58, which the last `last-prompt` names, while the last reply in the file is 67. In `p3.out`'s it went on
  from record 149, the last reply in the file, while the last `last-prompt` names 117, before the branching. So
  neither the record nor the file's last reply is right in both.
- In both transcripts of `p8-tail.out`, of sessions killed as D14 will kill them, the last `last-prompt` names
  a record before the tool request, so reading back from it shows no pending request (verify round 3, note 3).

So W106.3 works out the rule from real sessions before it builds on one: one session held by two processes, as
`p8.py` does it; one held by three, as `p3.py` does it; and one killed while a permission waited, then resumed.
W106.3-C4's paid row makes the first two, and compares what is shown with what the resumed session remembers.
W106.3-C1's made-up transcripts keep the `leafUuid` a killed session was measured to leave. Until a rule is
found, what a stopped session was doing is read from the last records of the file. If no rule is found, the page
says that the session has two versions instead of choosing one. W106.3's prompt, written at W106.2's record
gate, carries this.

**How it went:** plan review round 1 returned 14 findings, all answered. Verify rounds 1, 2 and 3, each by a fresh
verifier, found no failed check: C1 to C7 passed each time, and C8 was INCONCLUSIVE by its declaration. Rounds
1 and 2 left 7 and 4 notes, answered in the spec; round 3 left the three above, which reached the operator with
the approval because the phase's three iterations were used. The human gate approved on 2026-12-24 ("proceed
with recommendation"), and the rows were registered at enact.

**W106.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both ways.
`progress/phases/` holds W106.1, W106.2 and W106.3 besides W106.0 and no other phase of W106, and section 4 lists
exactly those three. Each stored scope equals its section 4 cell, and actor, run order and repo are as it says.

**Items the last verify report noted rather than failed:** its three notes are the correction above. No verified
text was edited for them.

**Shown to the operator at the human gate:** that stopping the dashboard ends its sessions, that there is no
"always allow", that the connection rests on an undocumented value, and that the `-Live` tests use their account.

**Next phase's prompt:** `plan/prompts/W106.1-prompt.md`, registered with `revise-phase -Phase W106.1
-PromptPath plan/prompts/W106.1-prompt.md`. No prompt is written for W106.2 or W106.3.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W106.1 (appended 2026-12-25, from `progress/phases/W106.1/artifacts/delivery-record.md`)

**Phase:** W106.1, the runner. Delivered 2026-12-25.

**Evidence, repo keel:** commit `f686a47` on `main`, and `changes-keel.patch` beside this record, taken before it.

**What it produced:** the dashboard's server starts, continues, answers, interrupts and ends Claude Code sessions, in
`keel-runner.ps1` beside `keel-dashboard.ps1`; nine guarded routes; the settings file; `pageSessions` in the overview and
`start` on each unfinished item of a project; the suite `scripts/test-dashboard-runner.ps1` (72 rows, and 12 paid ones
under `-Live`) and section 31 of `scripts/check-suite-docs.ps1`. `keel-surfaces` 0.8.0, marketplace 0.104.0, no release.
The page has no control for any of it until W106.2.

**The paid rows** (`-Live`, 2026-12-25, Haiku, `live-run.txt`), 12 of 12 passed:

| Row | What came back |
|---|---|
| a made-up flag is refused (control) | exit 1 |
| the choices are read | after 1 s |
| a start loads keel's entry skill | `keel-workflow:using-keel`, then the orchestrator, in a scratch keel project |
| a start reaches a result | success, 14 servers named |
| a permission is allowed | the file it asked to write was there |
| a question with several choices | "Town: Oslo; fruits: Apple, Plum." |
| a stop withdraws a waiting permission | the session then waited on a reply |
| the mode is switched | acceptEdits |
| a session resumed by id remembers | the word it was given |
| a permission left waiting ten minutes | still answered, after 610 s |
| a server killed in the middle of a turn | 2 processes before, none after |
| nothing left behind | nothing naming the scratch project in `.keel` or `.claude` |

Cost: 0.0494 dollars together (0.0218 the first session, 0.0134 the second, 0.0142 the second resumed), less the turn that
was killed, whose cost Claude Code did not report.

**A session in a plain terminal does leave a file in `.claude\sessions`**, with entrypoint `cli`, as one in an editor does
with `claude-vscode`. The server counted both (`real-reading.txt`; the verifier's second run agreed).

**What later phases should know:**

- **A denial's words can be taken for tool output.** Haiku, refused with "No. This is a test: do nothing more ...", wrote
  that the tool had returned that text instead of its result, and went on. The words arrive as the tool's result. So
  on the page, Stop and a reply are the sure way to change a session's course, and Deny refuses that one request.
- **The paid rows leave empty folders** at `%TEMP%\claude\<code>\<session id>\started`, one per session, which the suite does not
  clean (verifier's first note). Those of this run were removed by hand. W106.3, which changes the `-Live` rows,
  should clean them by session id.

**Items the verify report noted without deciding on them:** the empty folders are the point above. The second, a page suite run the
verifier's own cleanup had broken, was run again by the verifier and passed; nothing is owed.

**How it went:** plan review round 1 returned 10 findings, nine answered in the plan and one put to the operator. Verify round 1,
by a fresh verifier, passed all 17 checks. The operator approved on 2026-12-25 and decided that an unowned close-out or
workstream to plan stays refused on the page, recorded as D18 of the spec.

**GitHub's suites run** for `f686a47` had started and not ended when this was written; no check of this phase rests on it.
The page of the run: `gh run view 51812633886`.

**Added after delivery, 2026-12-25: GitHub's suites run failed, on a defect in what this phase shipped.** Run
51812633886 for `f686a47` ended in failure: fifteen suites passed and `scripts/test-dashboard-runner.ps1` did not. No
session starts on a machine where Windows gives no Documents folder. `Start-KrProcess` in `keel-runner.ps1` joins
`[Environment]::GetFolderPath('MyDocuments')` with the module folder's name, and that call answers an empty text when the
folder does not exist, as on GitHub's runner under the suite's scratch user folder. Reproduced here with the Music folder,
which gives the same empty text and the same message; the Documents folder of this machine exists, so no local run
showed it. The run's other failures in that suite look like consequences of no session starting, which is not proven.
Neither the plan review, the 72 rows nor the verifier could see it on this machine. The repair is the first item of
W106.2's prompt.

**Next phase's prompt:** `plan/prompts/W106.2-prompt.md`, registered with `revise-phase -Phase W106.2 -PromptPath
plan/prompts/W106.2-prompt.md`.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W106.2 (appended 2026-12-25, from `progress/phases/W106.2/artifacts/delivery-record.md`)

**Phase:** W106.2, the page. Delivered 2026-12-25.

**Evidence, repo keel:** commit `cb83a29` on `main`, and `changes-keel.patch` beside this record, taken before it.

**What it produced:** the dashboard's page starts and continues Claude Code sessions and carries their conversation: Start or
Continue, or the reason, at every place that shows an unfinished item; the choices bar; the session panel with permissions,
questions, replies, stop and end, at an address of its own; a line on the home list for each session that waits. On the server,
`start` on the human-gate entries of the overview, `cacheSeconds` in a session's reading, and choices kept only when the list was read.
Suites: the page's new part `-Only talk` (72 rows), two rows for the reader, eight more for the runner. No version moved, no release.

**The defect W106.1 shipped is repaired:** a session starts where Windows gives no Documents folder. The runner suite passed on
GitHub from a temporary branch, 80 cases, 0 failures (run 51825261798); the branch is deleted.

**What later phases should know:**

- **A box to write to a session in must not be a form field.** Edge keeps what is typed in one in its own files (the session file; its form
  data in `Web Data`), text that was sent among it; `autocomplete="off"` stops only the first. The three boxes are `textBox` in `app.js`, an
  editable element that is no form field and behaves as a text area. It takes over the paste and drop of text that ends in a line break.
  Text put in some other way must go through it too.
- **Differences from a text area that are left:** a paste that ends in a line break takes two undos; Ctrl+Backspace on a line holding only a
  space takes the line break before it too. The plan's "837 sequences, 0 different" did not try that key; the verifier found it.
- **A held press on a project's name in the menu can be lost**, because the menu is built anew every 2 s. `v0.103.0` does the same.
- **No real Claude Code session was started from the page**, only the stand-in. The paid rows of the runner suite did not run in this phase.

**Items the verify report noted without deciding on them:**

1. The Ctrl+Backspace difference: left, since the box shows what it sends. Named above.
2. Two undos for such a paste: left, no check forbids it. Named above.
3. `T11-case-quarantined-by-its-code` failed once, in a probe run of the verifier's: left as it is, since an edit of the suite would have
   called for another verify round. W106.3's prompt asks for the row to press again until the project's page is there.

**How it went:** plan review round 1 returned 5 findings, all answered. Verify round 1 failed C11 (the browser kept typed text), round 2
failed C5 (pasted text ending in a line break) with a fault the first repair brought in, and round 3, each by a fresh verifier, passed all
11 checks. The three iterations were used. The operator approved on 2026-12-25.

**GitHub's suites run** for `cb83a29` had not ended when this was written; no check of this phase rests on it. The page's suites had not
run there with this change before.

**Added after delivery, 2026-12-25: that run passed.** Run 51849487339 for `cb83a29` concluded `success` in 1 h 43 min, of the 150 minutes the
workflow allows: all sixteen suites, 0 failures, the page suite with 245 cases and the runner suite with 80 among them.

**Next phase's prompt:** `plan/prompts/W106.3-prompt.md`, registered with `revise-phase -Phase W106.3 -PromptPath
plan/prompts/W106.3-prompt.md`.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W106.3 (appended 2026-12-26, from `progress/phases/W106.3/artifacts/delivery-record.md`)

**Phase:** W106.3, after a stop, images, and the release. Delivered 2026-12-26 as keel 0.104.0.

**Evidence, repo keel:** commit `5149b5f` on `main`, tagged `v0.104.0`, and `changes-keel.patch` beside this record, taken before it.

**What it produced:** after the dashboard's server was stopped and started again, an item says what its session was doing, its panel
shows the earlier conversation, and Reopen goes on with it under its own id, or the reason stands there. Up to 20 images can be pasted
into a reply. The skill text and the changelog's 0.104.0 entry describe what ships. Suites: the runner's part `stops` (35 rows) and six
`-Live` rows; the page's part `-Only stop` (31 rows).

**W106.3-C10, declared `post-enact`: holds.** `git ls-remote origin` shows `main`, `release` and `v0.104.0` at
`5149b5fae04253ccda599711f000ebd1f5b96828`, and `v0.103.0` still at `7978e97`. GitHub's suites run 51953625898 for that commit concluded
`success` in 1 h 30 min of the 150 minutes allowed: sixteen suites, 0 failures, the page suite with 272 cases, the session reader's with 119
and the runner's with 116 among them.

**Facts the spec had otherwise, as measured on Claude Code 2.1.357:**

- **The last `last-prompt` record does not alone decide which branch a resumed session goes on from.** The rule that fits every measured
  transcript is in `investigation.md` and in the plan's "Review round 1"; the paid rows compare it with what the session remembers.
- **A `call-started` record is not written for every tool that runs.** One that only reads leaves none, so a session cut off during such a
  call reads as waiting for a permission. `SKILL.md` names this limit.

**Rows of the older parts this phase changed:** in the page suite `T4-control-a-session-of-the-last-server-said-gone`, now
`T4-control-a-session-never-listed-said-gone`; `T11-case-quarantined-by-its-code`; `S7-case-overview-beside-a-slow-reader` and
`S7-case-both-state-reads-beside-it`. In the runner suite the two rows that resume a session got a transcript, the rows on the reply's cap
the new cap, and `C9-case-every-route-is-walked` was added. Against `cb83a29` 26 of the 31 rows of `stop` fail and the other five are the
harness's own; no older row fails.

**What the paid rows cost:** 0.13083365 and 0.13171878 dollars for the two full runs that passed here, 0.09681076 and 0.06803706 for the
verifiers', and less for an earlier run that stopped at a fault of the suite and a shortened trial. A turn that is killed reports no cost.

**Items the verify report noted without deciding on them:**

1. The header of `scripts/test-dashboard.ps1` says of S7 "while the reader takes 20 s", where it is now 40 s: left, since the edit would have
   called for another verify round and changes nothing that runs. W107, which touches that suite next, can mend it.
2. From round 1: the comment "This server only reads" and the sentence on a refused image were mended, and S7 no longer depends on a quiet
   machine.

**What later work should know:**

- **A model is accepted only once the server has read Claude Code's list**, so a request sent right after a start that names one is refused.
  The page's "my settings" is not.
- **Claude Code leaves pasted images** in `%TEMP%\claude` after a session; nothing of keel removes them.
- **Nobody has used the page by hand yet**; that is W107's trial.

**How it went:** plan review round 1 returned 12 findings, all accepted. Verify round 1 failed C7 on two rows of the suites, none in the
product; round 2, by a fresh verifier, passed every check that could run before the push. The operator approved on 2026-12-26. What the probe
sessions left outside the repository was removed by exact id. A `memory` folder of that scratch project went with it, unread.

Docs impact: none

Remaining phases: no phases remain

## 6. Out of scope

- The items section 2 names, each with where it went.

## 7. Open questions

- Whether a permission can wait for hours without the session giving up: W106.1 measures ten minutes, and
  W107's trial shows the rest.
  Answered in part 2026-12-25 by W106.1 (its delivery record): one left waiting 610 s was still answered.
  Hours are not measured.
- W105's question, whether tying a session to a phase by its commands holds side by side: W106.2-C9.
  Answered 2026-12-25 by W106.2-C9: it holds for two made-up sessions side by side, each keeping its own
  phase and cost. Two real ones have not been read; W107's trial runs them.

## 8. Process lessons

- None kept here. The two lessons this work gave apply to any phase, so they are rules:
  `CONTRIBUTING.md`, "Pushing", and `.claude/rules/shell-and-measurement.md`, "Writing files and commands".

## 9. Was it worth it

*Judged 2026-12-26 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with the
goals W106 claims, G1 (a large project's plan survives sessions, compaction and months of gaps) and G7
(several people work on one project without losing each other's work); rung 1 is unavailable because the
charter has no *Why this is worth doing* section, and this broader standard is the weaker test.

**Did it achieve what it was for? It was built as planned; whether it helps is not judgeable yet.** The
epic's done-means for W106, as amended, is met: a released page starts, resumes and reopens phase sessions
and answers their permission prompts and questions, and the paid rows run only under `-Live`. Re-taken at
close-out, `git ls-remote` shows `release` and `v0.104.0` at `5149b5f`, and GitHub's suites run 51953625898
on that commit succeeded. Nobody has used it: this machine has no `%USERPROFILE%\.keel\dashboard\settings.json`,
the file the server writes when a page session starts. For G7 it refuses another person's phase and never
opens one session twice, which the suites show and no shared use has.

**Is the order still right?** Yes: W107 (the unbuilt items, then the one trial of the whole dashboard) next,
then W94, W95 and W100, as placed. What changed: three workstreams of dashboard are now built and none has
been used by hand, so the trial at the end of W107 is worth more than any item before it. W107's planning
should weigh how much to build ahead of it. Nothing is proposed for dropping.
