# W106.1 plan

What is built, file by file. The checks are the spec's W106.1-C1 to C17; "D<n>" is a decision in its section 3.

## Changes

### 1. `wrappers/keel-runner.ps1` (new, in the `keel-dashboard` skill)

Functions only, loaded by `keel-dashboard.ps1`. Everything about sessions the page starts is here.

- **The helper**, a C# class compiled with `Add-Type` when the server starts, and a JSON reader and writer of its own
  (investigation 1). If it cannot be compiled the server still serves the page and every start is refused, saying why.
  For each session: it makes a Windows job object set to end what is in it when the server ends, *before* it starts
  the process, then starts it and puts it in. Where the job cannot be made nothing is started; where the process cannot
  be put in, that process is stopped; both are errors the start gives back (D14). One thread reads the output's
  lines into a queue, one keeps the end of the error stream, one writes the input, so no request waits on a session.
- **What is started** (D5): `claude.exe -p --input-format stream-json --output-format stream-json --verbose
  --permission-prompt-tool stdio` with `--session-id <new id>` and `--append-system-prompt <fixed text>`, or `--resume
  <id>` alone; `--permission-mode`, `--model` and `--effort` where chosen; `--settings` with `deniedMcpServers` where
  `denyServers` holds a name (D17). Folder: the project's root. The program is `-Claude`, else `claude.exe` on `PATH`,
  else `%USERPROFILE%\.local\bin\claude.exe`; with none, a start is refused and says so.
- **Environment** (D13): the one the server was given, read before the server adds its git settings, less every
  `CLAUDE*` name, `NO_COLOR` and `PSExecutionPolicyPreference`, which PowerShell sets
  itself (investigation 3), and with the user's module folder taken out of `PSModulePath`, which PowerShell puts there
  itself too and any PowerShell a session starts puts back.
- **What may start** (D1, D7), one function used by the start route and the project's page data: `start phase <id>` for
  a planned phase, `resume <id>` for one under way, `close out <W>` and `plan <W>` for the report's next item of
  that kind. A phase may start when it is next or its only reason is `lower-first` or `tie`, which is given with it.
  Everything else is refused with 409 and its reasons. Refused before the item is looked at: the project's folder is
  missing, the project is concluded, no report was read yet, or it is shared and this machine is no person in it.
  A workstream with no unfinished phase that is not the report's next is answered too: `unowned` where the report
  lists it so, else `not-next`, with what is. D1 and E4 D20 say "whatever the project names as next", and the state
  tool names an unowned item to nobody, so it has no start; this is put to the operator at the human gate.
- **Who has the project open** (D2, D3): each `<pid>.json` in `.claude\sessions` whose process is alive with the start
  time the file gives, and the server's own live sessions. A process that is alive but whose start time Windows will not give (one run
  as administrator, say) counts as open. A session belongs to the deepest known project folder
  that holds its working directory, compared by whole folder names. A start or a resume with one open answers 409,
  `kind: open`, and lists each: page, editor, terminal or program, when it started, and the page item, the phase
  its record says it last moved, or that this is not known. `confirm: true` goes on. A resume of an id a live
  process holds is 409, `kind: held`, naming the process, confirm or not; an id that is not in the settings file is 409, `kind: not-listed`.
- **Events and status.** At most 150 ms of a loop goes to reading sessions, taken in turn; when lines are left the
  loop does not wait its 200 ms. Each event has a number: a message sent, a reply's text, a tool with its input, a
  tool's result, a request, its answer, its withdrawal, a mode, a result, a note. Message text is whole. A tool's input over
  8,000 characters, or a result over 8,000, is cut and says how many were left out; a permission's input is never cut,
  since the operator is asked to allow it. Thinking is left out. Status: ended; else the oldest request waiting (a
  question for `AskUserQuestion`, a permission for any other tool); else working while a turn runs; else a reply.
  The status holds the mode last reported (`default` reads manual), the model, the cost, the context used and the
  servers `init` named, each with its status (D17). A control request of a kind the server does not know is answered with an error, so that nothing waits on it.
- **End** closes the input; a process still there after 10 s is stopped with everything in its job. An exit code after
  End is no error; without End it is, with the last line of the error stream or the last result's error. When a session has
  ended, whatever it left running in its job is stopped.
- **Settings file** (D10, D17), `%USERPROFILE%\.keel\dashboard\settings.json`: `choices`, `sessions` (id, project, item,
  which message, start time) and `denyServers`; other keys are kept. Read again before each use and each write; written
  to a temporary file beside it, then replaced. The session's line is written before the process starts and taken
  out again if it does not start; a resume neither adds nor takes out a line. A file that cannot be read is reported and never overwritten, and starts are
  refused while it is so, since the servers to deny are not known.
- **Choices** (D8): the first request for them starts Claude Code once with `--safe-mode --no-session-persistence`
  (investigation 4), sends `initialize` and nothing else, and stops it after 20 s without an answer; a failure is
  tried again on a later request, no sooner than 60 s after. Until it is read only "my settings", an empty value, is offered.
  Then: the five modes, the models but `default`, each with its effort levels; with the model left at "my settings" the
  effort levels of all the models. Anything else is 400.

### 2. `wrappers/keel-dashboard.ps1`

- `-Claude <path>`; exit 2 when it is not a file, and when `keel-runner.ps1` is missing. The environment is copied first.
- **Routes, all POST behind the key, the server's own Origin and `application/json`; another method is 405:**
  `/api/choices` (`save` keeps choices), `/api/session/start`, `/resume`, `/read` (status, and events after `since`),
  `/reply`, `/answer`, `/interrupt`, `/mode`, `/end`. Body cap 4,096 bytes, but 1 MB for a reply and 256 KB for an answer.
  A session this server is not running is 404 on every route but `/resume`; an ended one, a request answered or withdrawn, and an interrupt with no turn are 409.
  `/api/refresh` goes through the same guard function; what it answers does not change.
- `/api/overview` gains `pageSessions` (id, project, ref, item, status, start time, exit code) and `settingsError`;
  `/api/project` gains `start` on each unfinished phase, and a list of the workstreams to plan or close with the same:
  whether it can, which message, and why.
- The header says what it starts, writes and refuses.

### 3. `scripts/test-dashboard-runner.ps1` (new suite) and its section in `scripts/check-suite-docs.ps1`

- **The stand-in for `claude.exe`** is a small C# program the suite compiles in its scratch root. It records its command
  line, folder, environment and input, leaves a file in `.claude\sessions` as Claude Code does, answers `initialize` from a list
  beside it, and acts on words in a reply: ask a permission or a question, withdraw one, write many lines or one long
  one, hang in a turn with a child process, exit with a code, stay after its input is closed.
- **Real fixtures through the state tool**, for every kind of reason but `unexplained`.
- Three parts, `-Only starts|talk|bounds`, each with its own scratch root and ports, so that they can run at once; with
  none given the suite runs them at once itself.
- `-Mutations` breaks one thing at a time in a copy of the server (the six of C12) and expects failing rows, and an
  unbroken copy to pass; run by hand. `-Live` runs C13's paid rows and says what they cost; without it the suite says they did not run.
- `-Live`: the real Claude Code on Haiku through a pass-through that adds `--max-budget-usd 0.50`; a stand-in state tool lists
  the scratch project alone, so no other project is read. It lists what it made and removes that alone, by exact path or id, and restores
  the choices the settings file held. The names in the `.keel` and `.claude` folders are listed before and after, and a
  difference that names the scratch project fails a row.
- Section 31 of `check-suite-docs.ps1`, on the pattern of 29 and 30; "fifteen suites" becomes sixteen.

### 4. Text and versions

- `SKILL.md`: the description, "The server writes nothing" and what follows, starting it (from a terminal, not from a Claude
  session, D14), stopping it (which ends its sessions), `denyServers`, `-Claude`. The page has no control for this until W106.2, and
  the text says so.
- `plugin.json` and `marketplace.json`: `keel-surfaces` 0.8.0, marketplace 0.104.0, and "read-only" out of both descriptions;
  `CHANGELOG.md` `## marketplace 0.104.0`; `README.md` and `ARCHITECTURE.html` rebuilt. `keel-workflow` and `web/` do not change.

### 5. One reading of the real thing (C5)

The built server, with a stand-in state tool that lists this project alone and a stand-in for `claude.exe`, is asked to start
an item while a real editor session and a real plain-terminal session are open here; the answer must name both. No start is confirmed.

## Review round 1

Ten findings, nine answered in the text above: resume's 409, the servers and the mode in the status, `PSModulePath`,
items that are not next, C5's real reading, C13's listing, the settings line on a failed resume, an unreadable start time. The
tenth, whether an unowned item may be started, is the operator's and is put at the human gate; the plan follows the
decision's words until then.

## The charter's eleven questions

1 (a new thing): yes, one script and one suite; no new skill, and the server's file would otherwise grow by about its
own length again. 2, 3: no; the settings file holds choices and ids, no state. 4: no; every refusal is the server's.
5: no; the refusals are the epic's, not harder rules on projects. 6: no hook. 7: a session is started with the words keel's entry
skill takes up, so its gates run. 8: no. 9: no contract changes. 10: no. 11: Anthropic's Agent SDK hosts sessions the
same way; it needs Node or Python, which keel does not ask of a machine.

## Order

Runner and server; stand-in and suite; mutations; the page suite; `-Live`; text, versions and inventories; line endings; patch.

## Enact

Push the phase's commit to `main`, no tag. Reversible: partial. Observable: `git ls-remote origin refs/heads/main`.

## Known limits, stated in the header

Between a process starting and being put in its job there is a moment in which a server killed would leave it. A session's own
`.key` file in `.claude\sessions` is never opened.
