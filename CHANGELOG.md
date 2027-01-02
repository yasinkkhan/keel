# Changelog

All notable changes to the keel marketplace. Versions are per plugin; the marketplace version
at the top of each entry is the one in `.claude-plugin/marketplace.json`. Each entry says what
changed and why.

## marketplace 0.109.0 - 2027-01-01

- **`keel-workflow` 0.97.0: the writing half of the second state tool, written in Python. Nothing uses it yet.**
  The package `keel-orchestrator/wrappers/keel_state/` now has every verb `keel-state.ps1` has. The PowerShell tool
  is unchanged and stays the tool every skill and hook calls; the change over to the new one is a later release.
  - **Either tool can go on where the other stopped.** The new one stores the same bytes: the same key order,
    indentation, line endings and closing newline, the same escaped characters, the same forms of a time, the same
    file names in a shared project. It takes the same lock, by the same name, and refuses with the same exit 89 when
    a file moved between its reading and its writing, so the two can run at the same moment on one project. Windows itself
    is asked how to fold a letter, whether two words are equal and what a folder's short name such as `MYPROJ~1` stands
    for, since Python's own answer differs and a lock named after such a folder would be another lock.
  - **It has suites of its own, in Python, for Windows, Linux and macOS.** `scripts/tests/` holds the five smaller of
    the eight suites of the PowerShell tool with the same row names (concurrent writes, dispatch check, items,
    outward guard and quarantine) and one for the launcher. `scripts/tests/run.py` runs them side by side,
    `scripts/tests/faults.py` shows that each fails on a tool that holds a fault, and GitHub runs them on the three
    systems with Python 3.9 and the newest. The PowerShell suites stay and go on testing the PowerShell tool.
  - **The verify gate and `dispatch-open` compare folders rightly on Linux and macOS.** They took a folder's end to
    be a `\`, so there a file named under `Produced:` counted as outside its work tree, and a quarantined folder was not
    passed over. A project that shares its progress holds a work tree's folder as Windows writes it, and the
    other systems now read that. On Windows nothing changes, and the stored bytes are the same.
  - **Every outward act goes through one place.** The package starts a program in one function alone, and that
    function refuses a call that would reach GitHub while `KEEL_OUTWARD` is `block`.
  - **`keel_state/forward.ps1` is to stand at the PowerShell tool's own path later. Do not use it yet.** It
    finds the package in its own folder or in the `keel_state` folder beside it, refuses PowerShell 7 with the same words
    and exit 90, and names its own process to the tool, which ends when that process is killed: Windows would leave it running, with its lock held.
    Typed inside a PowerShell session it reads `-Reopen:$true` and `-RunOrder 1kb` as the PowerShell tool does, and
    refuses a list such as `-Text a,b`, where PowerShell refuses the line; the exit code is then 1. A text in quotes that
    starts with a dash, such as `-Text '--'`, is taken as the text. A command line longer than Windows allows, about
    32,700 characters, in which a quotation mark counts twice, is refused with exit 90, as is a text that
    holds a NUL character; typed in such a session the PowerShell tool takes both. With `2>&1` such a
    session wraps the tool's error text in its own, as it does for any program.
    It has faults, and it is rewritten before anything uses it. These are known, and there may be more:
    1. Called from a function or a script that has a `$LASTEXITCODE` of its own, it ends with exit 0 for a command the
       tool refused when that variable is 0, and refuses a good command when it is empty or another number.
    2. A text that ends in a backslash and a line feed is stored with the backslash twice, and nothing is said.
    3. The word `--%` alone is dropped by PowerShell. Most such commands are then refused. Some are not: they answer
       as if they had stored the text, or store the next option's value in its place, as
       `revise-phase -Scope '--%' -Due <date>` does.
    4. Output captured in a session, `$o = & <path> tree`, loses the letters the console's code page does not have.
       What is stored is right.
    5. After `| Select-Object -First 1` the exit code is -1, also for a command that was stored.
  - **With no `USERPROFILE` the new tool refuses every command, as the PowerShell one does.** It would otherwise keep a
    project's progress in a folder at the top of the drive. A `USERPROFILE` on a drive that is not there is refused too.
  - **A file another program is writing at that moment is refused, as the PowerShell tool refuses it**, in the same words.
    Python would read it half written, or write into it.
  - **Files that Windows treats apart are handled as the PowerShell tool handles them.** A file named after a device, such
    as `aux.txt`, is not handed to git, which cannot read it, so the fingerprint at the verify gate is still taken. A file
    marked read-only that a command deletes is deleted.
  - **`scripts/compare-state-tools.py` compares writing too.** A writing case, in `scripts/compare_state_writes.py`, is a
    sequence of commands that each tool runs on its own copy of a scratch home and project. After each command the
    script compares the exit code, both outputs, every stored file and what a stand-in for gh was sent. A time or an id
    made in the run is replaced by which command made it and in which form, so a wrong form still shows. A case in
    which the PowerShell tool refuses every command is reported, since two tools that refuse alike agree on nothing
    that is written. `--trace` writes down what each command answered. `--self-test` plants a fault for each group
    of writing verbs. The case for a file name of more than 255 characters in an act log now sits where a wrong count
    shows.
  - **Known limits.** Those of 0.96.0 stand, save that a stored time with a small `t` or `z` is now read as the PowerShell
    tool reads it, and the one on damaged stored data covers writing too: where a stored value
    has a shape no command stores, such as a list inside the list of goals, a write may store something else than the
    PowerShell tool's does, or be refused where that one goes on. For a project on a network share, `\\server\share\project`, these answers
    differ too. None is met on a drive letter:
    1. `status` counts the commits not yet pushed; the PowerShell tool says nothing of them.
    2. `status` names a handoff by its path within the project; the PowerShell tool gives its whole path.
    3. A relative path under `Produced:` in an act log is watched for a change after the verify gate; the PowerShell tool
       leaves it out, so the number of paths it counts as moved can be lower.
    4. `-Path` with full stops in the path, such as `\\server\share\project\.` or `\\server\share\a\..\project`, finds the
       project under its own name and folder; the PowerShell tool keeps the stops, and takes those at the end for the name.
       `-Path \\server\share\project\..` names the folder above and exits 91, no project found; the PowerShell tool finds
       the project.
    5. `resolve -Path` with a `/` at the end prints the folder with a `\` at its end; the PowerShell tool prints the `/`.
    6. `resolve -Path \` from a folder on a share exits 91, no project found; the PowerShell tool exits 90, no such path.
    7. Every verb that writes works there but `share-progress`, which both tools refuse. In a project that keeps its
       state on the machine, the PowerShell tool ends with an error on `handoff`, `add-repo` and `ack-keel-version`,
       and at the verify gate and `dispatch-open` says that it could not read what the project's files hold. In a
       project that shares its progress it refuses every command that reads the progress; `resolve`, `repos`, `list`,
       `items`, `signals`, `signals-name` and `init-project` answer, and `add-repo` ends with an error.

    `init-project` there stores the folder as the PowerShell tool does, with `Microsoft.PowerShell.Core\FileSystem::`
    before it, and prints it without.

    Both tools take two texts for the same when Windows does: `Strasse` and `Straße`, or an accented letter written as
    one character and as two. An edit that changes no more than that is not stored, or is refused as no change. In a
    project that shares its progress `set-waiting` does so for the case of letters too. In each case but the refusals the
    answer still names the new text.
    Dates are read and written in the ordinary calendar whatever region Windows is set to. The PowerShell tool follows the
    region: with a Thai one a phase due next month shows as overdue and a new project's date is stored as the year 2569, and
    with a Saudi one the same due date is refused. Where the language of Windows is Turkish or Azerbaijani, a text check that
    ignores letter case may also treat an `i` differently.

    Two things the PowerShell tool does not do the same way twice, so this one cannot match it. Of a file renamed in letter
    case alone between two readings, one of the two names is told; in a project that shares its progress which one can
    change from run to run. And a `COMPUTERNAME` that is set and empty is stored as nothing or as an empty text.

    An empty line in an error gh prints shows as `System.Management.Automation.RemoteException` in the PowerShell tool
    and as an empty line in this one.

## marketplace 0.108.0 - 2026-12-29

- **`keel-workflow` 0.96.0: the reading half of a second state tool, written in Python. Nothing uses it yet.**
  The state tool, `keel-state.ps1`, is one PowerShell file of more than ten thousand lines that runs on Windows
  alone. It is being rewritten in modules that can run on Linux and macOS too, in several releases. The PowerShell
  tool is unchanged in this one and stays the tool every skill and hook calls.
  - **The new tool is the package `keel-orchestrator/wrappers/keel_state/`**, in the standard library of Python 3.9
    or newer and nothing else. It reads both state layouts, and answers every verb and form that only reads:
    `resolve`, `list`, `repos`, `status`, `tree`, `goal-coverage`, `order`, `signals`, `items`, `signals-target` and
    `signals-name` without an option that changes something, and the previews of `signals-push` and
    `signals-relink`. A verb or form that writes exits 90, says that it is not built yet, and writes nothing.
  - **It prints what the PowerShell tool prints, with the same exit codes**, on every case the comparison below
    runs. Two kinds of line differ on purpose. A command line that PowerShell itself refuses to read, and an error
    PowerShell raises inside the script (over a stored date that is none, an empty state file, a file that is not
    JSON, a progress file whose `id` line a merge lost, a `-Path` such as `a|b`), get PowerShell's message after
    `KEEL-STATE: `, without the script path and position PowerShell adds; the exit code is 1 in both. A dash
    standing alone ends both with exit 2 and no text. And `-?` prints the verb list. A stored file is read as
    PowerShell reads it: a key that a merge left twice, or a name in single quotes, is taken, a file saved by
    PowerShell's own `>` is read by its mark, a hidden file is left out of a listing, and a file that is not JSON is
    refused in the same words. An id is found in any case, as there: a phase declared `w2.1` is the one a need on
    `W2.1` names.
  - **Two launchers start it**, `wrappers/keel` for a shell and `wrappers/keel.cmd` for Windows. Each takes the
    first of `python3`, `python` and, on Windows, `py -3` that runs and is new enough, and exits 90 naming the
    version where there is none. Each passes the tool's exit code on. Python's compiled files go to the user's own
    cache folder, never into the plugin.
  - **`keel_state/forward.ps1` passes a PowerShell command line on to it** with each argument whole: spaces, double
    quotes, a trailing backslash, an empty string and a line break. A script that calls it can capture what the
    tool prints. It is for the day the old path has to go on working, and nothing calls it.
  - **`scripts/compare-state-tools.py` runs both tools on the same input** and reports what differs in the exit code,
    the output, the calls to gh and the stored bytes; for the two kinds of line above it compares the exit code and
    PowerShell's whole message. It builds its own projects in a scratch folder;
    `--projects` compares copies of the projects on the machine and prints counts alone, and `--self-test` plants
    four faults that must be found.
  - **Known limits.** The package and the shell launcher have run on Windows only. `keel.cmd` is a batch file, so
    cmd reads the arguments first: it cuts one at a line break, replaces a variable's name between two `%`, and
    outside double quotes acts on `^` and `&`; the other two pass each argument whole, save that a bare `-`, `--` or
    `--%` does not reach the tool through `forward.ps1` as it was written. From PowerShell the launcher is
    `keel.cmd`, or `keel` found on the path: a full path to `keel` with no extension starts nothing there. A `-Path`
    on a PowerShell drive that is not a disk, such as `env:`, is refused with exit 90, where the PowerShell tool
    walks up from it and exits 91; `-Path FileSystem::<folder>` is refused with exit 90 where the PowerShell tool
    takes it, and for a `-Path` that starts with `\\?\` the project's folder is printed in another form; and in a
    folder whose name holds square brackets, where PowerShell cannot start, the new tool finds the project.
    `-OutBuffer 1` or more can make the PowerShell tool print less, or nothing, and changes nothing here.
    `-OutVariable` and its three siblings set nothing here, so a name PowerShell will not set, such as `true`, `?`
    or `global:`, ends the PowerShell tool and not this one. An option name that holds a digit or a mark of a script
    other than Latin is refused by both with exit 1, and the message can name it differently; where it holds a
    non-breaking blank, the PowerShell tool's message leaves that blank out. Any stored stamp written
    with a small `t` or `z`, a handoff's among them, is read by the PowerShell tool and not by this one. For a
    project on a network share, `\\server\share\project`, this tool prints the root as that path, where the
    PowerShell tool puts `Microsoft.PowerShell.Core\FileSystem::` before it; `repos` names the branch checked out
    there, where that tool says `unknown`; and a project there that shares its progress is read, where that tool
    exits 90. Other input that no skill gives and nobody working normally types may still be answered differently.
  - **Damaged stored data can still be answered differently**, in ways no command of either tool stores. Where a
    list or an object stands in place of a single value, or a value of another type where a list or an object
    belongs, the new tool may print other text, print more or fewer lines before it stops, or stop where the
    PowerShell tool goes on or go on where it stops; a line that starts `this tool failed in` is such a case. Where
    an item in a stored state has lost its id, or holds an empty one, this tool may do the same. And the two read
    these texts apart: a string of the form `"\/Date(0)\/"`, a key named `__type` or `PSObject`, nesting past 100
    levels, a superscript digit as a number, and a number nearer nought than 1e-28 or written `-0E02`.

## marketplace 0.107.0 - 2026-12-28

- **`keel-workflow` 0.95.0: the planning and close-out skills, two of their templates and every skill's
  description are shorter.** The three skills every working session loads were cut down in 0.94.0; the skill a
  planning session adds was still 43,405 bytes, and the descriptions every session carries, of every skill, were
  11,083.
  - **`keel-plan-workstream/SKILL.md` is 21,481 bytes, down from 43,405.** A planning session's four skill bodies
    (`using-keel`, `keel-orchestrator`, `keel-run-phase` and this one) now total 92,668 bytes. The eight skill
    bodies other than the three every session loads total 102,455, down from 150,373; those three change in
    their `description:` line only.
  - **Three new files under `keel-plan-workstream/references/`.** Two are read when a line in the body says so:
    `amend.md` for a workstream in flight that is shaped wrong, and `meeting.md` for a change that comes from a
    meeting; each heading that other files cite stays in the body, over a line that names the file and the one
    rule that must hold for a session that never opens it. The third, `rationale.md`, holds the failure behind
    eleven of the body's seventeen rules for writing a check. No line of the body names it. Its own opening says
    no session reads it while a phase runs, and that a session that proposes to change one of those rules reads
    that rule's entry first.
  - **The eleven `description:` lines total 7,154 bytes, down from 11,083.** Each of the five stage skills says
    it is dispatched by `keel-orchestrator` only and is never a session entry point, and `using-keel` says it
    is the first skill for any work in a project folder, however small.
  - **The spec and prompt templates are shorter**: `SPEC_TEMPLATE.md` 6,498 bytes, down from 9,698, and
    `PHASE_PROMPT_TEMPLATE.md` 3,709, down from 5,523.
  - **The spec template says what the record gate does since 0.94.0**: when a phase ships, one line naming its
    delivery record's path is added under the phase, where the template told a session to append the record.
    `keel-close-workstream/SKILL.md` says the same of the records a close-out re-measures.
  - **Three more rules for writing a check**, in `keel-plan-workstream/SKILL.md`. A check or a control names a
    fixed commit or a tag, never `HEAD` or a branch, because it is run phases later, after the repository has
    moved. A check over what a document says leaves that document out of the files it searches, since a search
    that includes it finds the document's own sentence. And a control that depends on the working tree, the
    index or the current branch says so and says what ends that state, and the phase that uses it runs it again.
  - **A planning phase's third fixed check now runs the controls a spec states**
    (`keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`): the verifier runs each control, ten of them where a
    spec holds more than ten, and a stated output the command does not print fails the check, unless the control
    is marked as depending on a state that has since ended. This is a tighter contract. It reaches planning
    phases run after this release; a spec already delivered is not checked again.
  - **`keel-close-workstream/SKILL.md` states the rules for pushing a signal once, by pointing**: its section on
    filing keeps that filing is local, that a signal with no destination chosen stays on this machine and the
    hand-back says so, and that `-Apply` is never run unprompted, and sends a session to
    `keel-orchestrator/references/signals.md` before a push. The file is 25,689 bytes, down from 26,872; its other
    sections are unchanged but for the one sentence named above.
  - **Ten pointers repaired in two files of 0.94.0.** Nine phrases of `keel-orchestrator/references/rationale.md`
    said "above" or "below" of text that is in another file, and one line of
    `keel-orchestrator/references/shared-progress.md` named another file for a section of its own.
  - **Known limits.** "Read this file when" is an instruction to a model, and nothing refuses a session that
    does not. Four templates are unchanged: `EPIC_TEMPLATE.md`, `FIXED_CHECKS_PLANNING_WORKSTREAM.md`,
    `PROJECT_CHARTER_TEMPLATE.md` and `FIXED_CHECKS_REPLAN.md`. What a session carries after this release has
    not been measured in a real session.
- **`keel-project` 0.5.0: `keel-project-context/SKILL.md` is 5,995 bytes, down from 16,806.** A session reads it
  to ground itself, and more than half of it was two sections about writing documentation. How the
  documentation accumulates and what a current-state page may say are now in a new file,
  `keel-project-context/references/documentation.md`, read before writing or judging a page under a project's
  docs root; both headings stay in the body over a line that names it. The command that rebuilds the index is
  still in the body.
- **`keel-surfaces` 0.10.0: `keel-dashboard/SKILL.md` is 11,581 bytes, down from 21,549.** The sessions the server
  starts and the record it keeps of each are now in a new file, `keel-dashboard/references/server-sessions.md`,
  read when a session is asked about such a session, its record or its cost; the body keeps both headings
  and the rules that stopping the server ends the sessions it started and that a record holds no text of a
  session. `keel-documents` and `keel-tracker` change in their `description:` line only.

## marketplace 0.106.0 - 2026-12-28

- **`keel-workflow` 0.94.0: the three skills every working session loads are half their size, and a helper reads
  its own brief.** A session that ran one phase carried 145,072 bytes of skill text (`using-keel` 7,064,
  `keel-orchestrator` 97,944, `keel-run-phase` 40,064), most of it written for occasions that phase never met.
  - **The three bodies now total 72,213 bytes**: `using-keel/SKILL.md` 4,399, `keel-orchestrator/SKILL.md` 36,829
    and `keel-run-phase/SKILL.md` 30,985. Two rules were removed, named below; every other rule is still stated,
    in fewer words or in a file read when it is needed.
  - **Nine new files under `references/` hold what a session needs only on an occasion**, each read when a line in
    the body says so: `using-keel/references/no-project.md`; in `keel-orchestrator/references/`,
    `shared-progress.md`, `signals.md`, `items.md`, `new-work.md`, `replanning.md`, `decisions.md` and
    `rationale.md`; and `keel-run-phase/references/rationale.md`. A heading that other files cite stays in its
    body, over a line that names the file.
  - **The two `rationale.md` files hold why each rule stands at the rung it does**: the failure behind it and what
    would move it up. No session reads them while a phase runs. A session that proposes to change a rule reads
    that rule's entry first.
  - **The gate table stands once**, under `# Run one phase` in `keel-run-phase/SKILL.md`, naming each gate's
    artifact and verdicts; what an artifact must carry is stated at its gate. An `agent` phase reads no recipe
    file: its recipe is at gate 4, and `actor-recipes.md` is read for a `self` or `external` phase or a named
    surface.
  - **A helper reads its own brief.** The session that starts an advisor, a plan reviewer or a verifier gives it
    the brief's path and a value for each slot, and no longer takes the brief in to fill it;
    `keel-run-phase/SKILL.md` lists each brief's slots. A new agent definition, `agents/keel-helper.md`, is the
    type a helper is started as, with the default type where that one is not offered. It declares five tools:
    Read, Grep, Glob, Bash and Write.
  - **The two rules removed.** Every phase no longer reads `actor-recipes.md`: an `agent` phase whose checks name
    no surface reads none of it. And the delivery record is no longer copied into the spec: the record gate adds
    one line to the spec's section 5 naming the record's path.
  - **One pointer repaired in a file not otherwise changed**: `keel-plan-workstream/templates/SPEC_TEMPLATE.md`
    cited a heading of `keel-orchestrator/SKILL.md` with a hyphen where the heading holds a long dash.
  - **Where a control was run is stated beside it**, at gate 2 and in a slot of each of the three briefs: the
    folder, its commit, and whether it was a working copy or a worktree. A helper that ran a control somewhere
    else could not tell a changed place from a broken instrument.
  - **Gate 1 re-takes a prompt's instructions, not only its facts**: each command, path, count and check the
    prompt gives is run or opened before it is acted on, and named under `Measured:` or `Not read:`.
  - **The plan reviewer is asked two more questions**: whether the checks cover every demand the phase's row
    makes, and which claims inside a question's options were not measured.
  - **A question that holds an outward act names each act and asks for it by name**, at gate 6. A bare yes to a
    question that listed several things has been read as less than that, and the call recording it refused.
  - **A verifier's report in a project that shares its progress** is written with paths from `%USERPROFILE%` or
    the project folder and names no machine, and the session reads it for those before committing it.
  - **Known limits.** That a helper reads its brief before anything else is an instruction to a model, in the
    agent definition, and nothing refuses a helper that does not. A helper started as `keel-helper` has those
    five tools only. The other eight skills are not yet shortened.

## marketplace 0.105.0 - 2026-12-26

- **`keel-surfaces` 0.9.0: the dashboard starts new projects and sessions with no phase, and its projects can be
  ordered, archived and shown in a chosen colour scheme.** Whoever had no project yet, or a question outside the
  plan, still had to go to a terminal, and the menu could not be arranged.
  - **A New project button on the home page.** What is typed in its box starts a session that runs keel's own
    setup: it asks what it needs, among it the folder, and makes the project there. The project is in the menu
    without a restart or a reload. With no project on the machine the button and its box are the home page.
  - **A session with no phase**, from a box on each project's page. The text and any pasted images are sent as they
    are, in the project's folder, a concluded project included. The warning of a project that is already open
    comes first, as for an item.
  - **A text that is only an item's own message** (`start phase W2.1`, `resume W2.1`, `close out W2`, `plan W2`) is
    refused in both boxes: the item's own Start checks whether it may begin.
  - **Both kinds are listed under their box**, the open ones and the five newest that are over, with Reopen after a
    stop, and one for a new project that waits stands on the home list. Its address holds no project: `#s=<id>`.
  - **Projects are ordered** by dragging a grip or with the Up and Down keys on it, and the home list follows. A
    project not in the order yet stands first. Without an order the state tool's stands, as before.
  - **Archive** moves a project to a folded part at the end of the menu and **Restore** puts it back. It is a choice of
    the page: nothing in the project changes, and its entries stay on the home list, labelled "archived".
  - **Five colour schemes**, Light, Paper, Dark, Midnight and Forest, and "as this computer", which comes first and
    follows Windows. Every text has a contrast of at least 4.5 to 1 in each, and every mark that says something 3 to 1.
    The choice is kept in the browser. Text that was grey, small and faint now stands out more.
  - **What the server writes grew by two things**: `order` and `archived` in its settings file, and an empty folder
    `%USERPROFILE%\.keel\dashboard\new-project\<session id>\` for each session that is to make a project. Such a
    folder stays when the session is over. The settings file holds none of the text a session was started with.
  - **Two new routes**, `POST /api/session/start-text` and `POST /api/projects`, behind the same key, Origin and JSON
    type. `/api/overview` gives each project's `archived` and each session's `kind`, and `/api/project` a `box`.
  - **What a session is told beside its first message** now fits its kind: one with no item is told where its own
    control stands, and one for a new project that nothing of the project belongs in the folder it runs in.
  - **Known limits.** A session for a new project asks before it reads some of keel's own files; no permission was
    widened for it. That it keeps the project out of its own folder is an instruction to a model, not a lock.
  - **The suites**: `scripts/test-dashboard-runner.ps1` has a part `texts` and, under `-Live`, a part `project` that has
    a session make a project and takes away what it made; `scripts/test-dashboard.ps1` has a part `home`.

## marketplace 0.104.0 - 2026-12-25

- **`keel-surfaces` 0.8.0: Claude Code sessions are started and answered from the dashboard.** To act on what
  the page showed, a terminal had to be opened in the project's folder and the item's name typed there.
  - **Start or Continue stands beside each unfinished item the server would start**: on the home list, under
    Next, in the list, the tree, the lanes and a phase's side panel. Where it would not, the reason stands
    there, unless that line shows it already. An item with a session has a link to it, which reads
    "done in session" once that session finished the item.
  - **A bar at the top chooses the mode, model and effort** of the next start; "my settings" comes first.
  - **A session opens in the side panel**, at an address of its own: the conversation with its formatting,
    each tool call folded to a line, permissions with Allow and Deny, questions with their choices and a box
    for one's own words, a reply box, **Proceed with recommendation**, **Stop** and **End**. It shows the
    status, mode, model, effort, context, cost, MCP servers and whether the prompt cache is probably warm.
    The mode can be changed there. The message that waits is marked, with a link to it when out of view.
  - **The home list has a line for each of these sessions that waits** for a permission, an answer or a
    reply, and the menu counts it. A session waits for a reply whenever its turn is over.
  - **Images can be pasted into a reply**: up to 20, each PNG, JPEG, GIF or WebP and at most 10 MB, 20 MB
    together, each shown small with Remove. A reply may hold images alone.
  - **After the server was stopped, an item says what its session was doing**: "stopped while waiting on
    you", with the first line of its last message, its question or the tool it asked for, or "stopped
    mid-work". Its panel shows the earlier conversation.
  - **Reopen goes on with that session** under its own id. It is offered only for a session this server
    started, whose transcript is there and begins as the server began it, and which no process holds;
    otherwise the reason stands there. A session ended from the page can be reopened too.
  - **Nothing a session said, and nothing typed or pasted to one, is in an address or kept by the browser.**
    What is not sent goes when the page closes.
  - **It starts a session for what a project names as next** (a phase, a close-out or a workstream to
    plan), or for a phase whose only reason is that another comes first or is tied with it. It refuses the
    rest with the state tool's reasons. A request names an item and never a text: the server writes the
    first message. `/api/project` says of each unfinished item whether it may start, or why not.
  - **A project that is already open draws a warning** that names each open session, where it runs and
    what it works on where that is known; a confirm starts anyway. Sessions in an editor or a terminal
    count. A session that a running process holds is never resumed.
  - **What a session says and asks is passed on, and answered**: replies, permission requests, questions
    with one or several choices, a stop, a change of permission mode and an end. `/api/overview` lists the
    sessions with their status and nothing any of them said.
  - **The mode, model and effort are chosen from what the installed Claude Code offers.** The mode that
    skips every permission is never offered. The last choice is kept.
  - **The new routes are all POST**, behind the key, the server's own Origin and the JSON type, each with
    a cap on its body.
  - **The server now writes one file**, `%USERPROFILE%\.keel\dashboard\settings.json`: the last choices,
    one line per session it started, and `denyServers`, the names of MCP servers to keep out of these
    sessions. It holds no text of a session. **It opens the transcripts of the sessions it started**, and no
    other's; a transcript is read again only when it changed, from where the last read stopped.
  - **Sessions end with the server**, however it ends, so start it from a terminal and not from a Claude
    Code session.
  - **`-Claude <path>`** names the `claude.exe` to use. **`keel-runner.ps1`**, in the skill's `wrappers`
    folder, holds all of this; the server exits 2 without it.
  - **Known limits.** Sessions are hosted through `--permission-prompt-tool stdio`, which Claude Code's
    public pages do not describe, so an update of Claude Code may change it, and the same holds for a
    transcript's shape. A session open on another machine is not seen. A session cut off while a tool that
    only reads was running is said to have asked for that tool. Claude Code leaves the images it is sent in
    `%TEMP%\claude`.
  - **`scripts/test-dashboard-runner.ps1`** is the suite, with a stand-in for Claude Code, run by section
    31 of `scripts/check-suite-docs.ps1 -Strict`. `-Live` runs paid rows against the installed Claude
    Code, by hand only. `scripts/test-dashboard.ps1` has the page's rows, in two parts of their
    own, `-Only talk` and `-Only stop`.

## marketplace 0.103.0 - 2026-12-24

- **`keel-surfaces` 0.7.0: a project's page in the dashboard opens on what each Claude Code session did
  and cost, and keeps that after the session's transcript is gone.** The page showed the plan alone:
  which session worked on a phase and what the phase cost could be read nowhere, and Claude Code
  deletes a transcript after a while.
  - **One list opens the page**: the sessions by day, a marker that names what is next, then every
    unfinished phase in the project's run order, each with its owner, its reasons and whether it was
    started. A session that moved a phase is a card with its times, each phase and the gates it recorded,
    what it sent out or set up next, its mode, models, effort, context and cost; one that moved none
    is a line. Next, which had a heading of its own, is now the marker.
  - **A gate on a card shows the state tool's verdict only where that session was the last to record it.**
  - **The goals and the plan fold as a whole** and are folded at first; the lanes stay in view. A link
    to a workstream unfolds them. The choice is kept as the other folds are.
  - **Each phase shows its cost and each workstream the sessions that worked on it**, with the sum of
    its phases' costs. The page says that every cost is at list price, gives the rates' source and
    date, and counts responses with no rate beside the cost. A phase that no session of this machine
    worked on reads "cost not known", never zero.
  - **Choosing a phase in the lanes marks its sessions, and choosing a session marks its phases.**
  - **The server runs the session reader** for every project that has a phase: one at a time, off its request
    loop, once after it starts and then at most once a minute and only when a transcript's size or time
    changed. The server itself opens no transcript and still writes no file. `GET /api/sessions` sends
    the records, behind the same key; `-SessionReader` names another reader. When a reading fails the page
    gives its exit code and keeps the records it had.
  - **A child's error is read past the progress records PowerShell writes before it**, which could stand
    in its place in a message, and an error the child did not catch gives its text.
  - **`keel-sessions.ps1`**, in the `keel-dashboard` skill's `wrappers` folder, reads the transcripts
    of one project and writes one JSON file per session under
    `%USERPROFILE%\.keel\dashboard\sessions\<project>\`, outside every project. It can be run by hand
    too; the skill gives the command.
  - **A record holds** the session's times, the accepted state-tool commands it ran, its models, modes and
    efforts, the context it used, its tokens, and their cost at list price, split by phase and by main
    thread and subagents. It holds no text of the session.
  - **A session belongs to a project by the first working directory in its transcript**: the project's
    folder, one below it, or a linked worktree of it.
  - **A response is counted once**, however many lines or forked sessions hold it. Each record keeps
    a short hash of the ids of the responses it counted, so this still holds after a transcript is
    deleted, and the name, size and time of each file it read, so that an unchanged session is not
    read again. A forked session's own times begin after the lines copied into it, and a start once
    recorded is never moved back.
  - **`prices.json`** holds the list prices, with their source and the date they were read. A response
    with no rate is counted by model as unpriced and adds nothing to the cost.
  - **Known limits.** The cost is a little under Claude Code's own figure, which includes requests no
    transcript records. A state-tool command run from inside a script file, or whose printed line was
    cut or sent to a file, is not seen, and its cost goes to the next command that is, or to the
    project's own share.
  - **`scripts/test-dashboard-sessions.ps1`** is the reader's suite, over made-up transcripts, run by
    section 30 of `scripts/check-suite-docs.ps1 -Strict`. **`scripts/test-dashboard.ps1`** has a fourth
    session for the list, over made-up transcripts and the real reader, and `-Only pages|list` runs
    its first three sessions or the fourth alone.

## marketplace 0.102.0 - 2026-12-23

- **`keel-surfaces` 0.6.0: the dashboard's project page can be worked, not only read.** A plan of any
  size was one long page with every goal and phase drawn, a waiting phase named no one until its
  review date had come, and the next item was text to search for.
  - **A waiting phase says whom it waits on and when to check again**, on its line in the tree.
    `/api/project` sends each phase's stored `reviewOn` beside `waitingOn`.
  - **Goals, epics and workstreams fold**, by a click, Enter or Space: a heading with something
    under it is a button, and says how many lines it hides while folded. Goals is folded at first
    and the rest open. The choice is kept in the browser, per project, and survives a redraw and a
    reload.
  - **Each id under Next is a link**: a phase's opens its side panel, a workstream's unfolds what
    hides its heading, brings it into view and leaves the address as it was.
  - **The menu hides and shows** with a button, and the browser keeps the choice.
  - **Phase lines carry a tint**: one for delivered and handed over, one for work under way, none for
    planned and abandoned. The stage is still written on the line.
  - **In a narrow tree (860 px or less) a phase line puts its id and name above its stage,
    gates and marks**, where they ran together before. A long line wraps further.
  - **The side panel is resized by its left edge**, between 360 px and 80% of the window, a width the
    browser keeps, and Esc closes it.
  - **A project with quarantine on is named by a code in the page's addresses**, as is one whose
    setting cannot be read. The browser keeps every address it opens, so its history held the names
    of the projects whose names are the sensitive part. The code is made from the project's name and
    folder, is the same at every start, and is written nowhere by the server; `/api/project` and
    `/api/doc` take a project's name or its code. An address holding such a name is replaced by the
    code in its own history entry. The folds of such a project last until the page closes or reloads,
    and are never stored. Names already in a browser's history are not removed.
  - **The address a restarted server prints works in a tab already open.** Only the fragment changes
    there, so the page kept the old key and was refused.
  - **`scripts/test-dashboard.ps1`** has a third session in a fresh browser profile, by real clicks,
    key presses and drags: cases for the above, most beside a control, the closed browser's history
    and session files searched for a quarantined project's name among them. Two rows in its second
    session cover an address holding such a name and a fold entry stored under one.

## marketplace 0.101.0 - 2026-12-13

- **`keel-workflow` 0.93.0: the state tool reports as data.** `status -Report [-Remote]` prints the
  status as one JSON document, `list -Json` prints the projects list as JSON, and the no-argument
  help names both and `status -Json`, which it never named. Something that reads keel's state, such
  as a page that shows it, otherwise has to parse text written for people, and a line that changes
  its wording would break it without a word. Every text form prints exactly what it printed before.
  - **`status -Report`** prints one JSON object and nothing else: `report` (1), `project`, `root`,
    `shared`, `changePath` (the progress folder of a project that shares its progress, else its
    state file), `remote` (`asked`, and `read`: whether a reading of the remote was taken),
    `actionable`, `next`, `nextLine`, `others`, `unowned`, `me`, `people`, `unfinished`, `folders`
    and `state`.
    `actionable` holds the lines `status -Actionable` prints, in its order, each entry with a `kind`
    and the `ids` its text names (goals, epics, workstreams, phases, signals and items). The kind is
    named where each line is printed, one of 37: `concluded`, `worktree`, `keel-version-drift`,
    `merge-problem`, `order-key-dropped`, `patch-rule-missing`, `person-computer-name`,
    `goals-unclaimed`, `phases-no-run-order`, `next-merge-clash`, `next-ambiguous`,
    `brief-missing`, `phase-need-revised`, `phase-need-abandoned`, `phase-need-missing`,
    `escalated`, `overdue`, `chase`, `signals-open`, `binding-uncomparable`, `binding-moved`,
    `dispatch-unreadable`, `dispatch-unclosed`, `dispatch-list-failed`, `order-ws-unplaced`,
    `order-phase-orphaned`, `ws-need-revised`, `ws-need-abandoned`, `ws-need-missing`,
    `unpushed-reading`, `remote-not-pulled`, `remote-behind`, `remote-not-checked`,
    `progress-uncommitted-unchecked`, `progress-uncommitted`, `handoff-stale` and `items-received`.
    `next` is the item `status` names next (`kind` phase, plan or close, and `id`), or null where it
    names none. `others` and `unowned` are the items on those lines in a project that shares its
    progress. `me` is the person this machine is registered as there (`id` and `name`), or null
    where it is none or the project keeps its progress on one machine; `people` is every person of
    such a project, by id, with each one's name, and empty in any other. A page can then say whose a
    phase is by name and which items are the reader's own, where the text forms name a person only
    inside a line. `unfinished` is every phase not delivered, abandoned or handed over, with its stage,
    owner and folder, and either `next: true` or the reasons it is not next, each with the ids it
    rests on, from a closed list: `concluded`, `another-person`, `no-run-order`, `waiting`,
    `phase-need`, `workstream-need`, `replan-hold`, `merge-clash`, `unplaced`, `tie`, `lower-first`
    and `unexplained`, a fallback no case produces. `folders` names every phase's folder, finished
    ones included. `state` is the text `status -Json` prints.
  - **The remote is read only with `-Remote`**: `status -Report` alone runs no `git ls-remote`, and
    `status -Report -Remote` takes the reading plain `status` takes.
  - **Refused at exit 90, writing nothing and reading no remote**: `-Report` with `-Json`,
    `-Report` with `-Actionable`, and `-Remote` without `-Report`. Each combination is new, so no
    call that worked before is refused.
  - **`list -Json`** prints `{ "projects": [...] }`, each project's `name`, `root`, `rootExists`,
    `shared`, `concluded`, `quarantine` (from its `keel.json`; null with no root or no file),
    `delivered` and `phases` (null for a project that shares its progress, whose row prints none).
  - **`scripts/test-ordered-plan.ps1`**, groups REPORT and LIST: the report agrees with `status
    -Actionable`, plain `status` and `status -Json` on eleven fixtures, its ids read by a tokenizer
    of the suite's own; each reason kind on a phase built to carry it; the three refusals; the
    remote read once by plain `status`, never by `-Report` and once by `-Report -Remote`, counted
    by `GIT_TRACE`; a gate artifact accepted in the reported folder; and `list -Json` on five
    projects, each field as set up. Each comparison has a control that alters one part of a report
    and is caught by name. **`scripts/test-shared-progress.ps1`**, group ORIENT: at a run-order
    clash after a merge the report agrees, each clashing phase carries `merge-clash` naming the
    other, and a gate artifact is accepted in the reported folder under `progress/` and refused in
    the per-machine shape's.
- **`keel-surfaces` 0.5.0: a read-only local dashboard.** A new skill, `keel-dashboard`, starts a
  small web server on this machine and opens a page that lists every keel project and, on one home
  list, what needs the operator in each: the lines `status -Actionable` prints, a not-pushed or
  not-pulled line with the time the remote was read, and each phase waiting at the human gate with
  its workstream's title and scope. The menu marks each project open or concluded, `[PATH MISSING]`
  when its folder is gone and `quarantine` when that is on, with its count of entries.
  - **Each project has a page of its own**, opened from the menu: what needs the operator there,
    above its plan; who is next, and each other person's next; the goals with the workstreams that
    claim them; the plan as a tree of epics, workstreams and phases, each phase line with its short
    name, stage, kind, its eight gates' verdicts, its owner by name ("(you)" for the reader's own)
    and the reasons it is or is not next, a handed-over phase shown finished and a phase out of the
    order shown apart; and the workstreams as lanes of phase blocks marked by actor, with an arrow
    for each declared need and a re-plan's holds marked. A phase opens a side panel with its scope,
    its prompt and its plan, and its address links straight to it. In a project that shares its
    progress, a machine registered as no one is told so. Nothing on the page starts anything.
  - **A document is asked for by a phase id and a document name**, `plan` or `prompt`, never by a
    path: the server serves the phase's `plan.md` from the folder the state tool names, or its
    stored prompt only when that lies inside the project's folder, and refuses anything else before
    it opens a file.
  - **It reads only through the state tool** (`list -Json` and `status -Report`), a project again
    within seconds of a change to its state file or progress folder, each remote once a minute, and
    every remote at once on the page's button. It writes no file and never starts or drives a
    session.
  - **It listens on 127.0.0.1 only** and refuses every request to its data without the key it makes
    at each start and prints in the page's address after `#`. The button's request is refused
    without that key, from another origin, with another content type or with a body over 4 KiB; no
    response allows another origin to read it. Every text is shown as text, never as markup, and
    the page and its data are sent so that the browser keeps no copy.
  - **`scripts/test-dashboard.ps1`**, the fourteenth suite, run by `check-suite-docs.ps1 -Strict` in
    its new section 29, starts the server against scratch projects and drives the page in headless
    Edge: each guard beside a request it lets through, the menu and the home list against the
    state tool's own reports, markup in a title shown as text, a change reaching the page, the remote
    reading's pace and its button, the browser's cache, and that no file changes while the server
    runs between the suite's own acts. A second session reads the page of each of eight scratch
    projects against the state tool's reports, among them a shared one with two people in two homes
    and one whose first workstream an older keel added: the entries, the tree, the lanes and their
    arrows, every reason, the owners, each person's next, the side panel by deep link, and the
    document route's refusals beside a plan it serves.

## marketplace 0.100.0 - 2026-12-09

- **`keel-workflow` 0.92.0: the state tool refuses to run under PowerShell 7; a signal resolved
  without `-CloseIssue` no longer says its issue is still open; and `revise-phase -Repos none`
  clears the repos a phase declares.** The state tool is written for Windows PowerShell 5.1, and
  under PowerShell 7 a write rewrote a stamp already stored in a committed progress file into UTC:
  PowerShell 7's JSON reader hands a stamp over as a date, which the tool then writes back in UTC,
  where 5.1 keeps it as the text it read. `resolve-signal` without `-CloseIssue` printed that the
  issue was still open on GitHub, though it never read the issue. And `revise-phase -Repos` could
  replace a phase's repos but not clear them, so a phase planned with a repo that turned out to
  produce no code could not take an act log at its implement gate.
  - **`keel-state.ps1`, a run under PowerShell 7** (`$PSVersionTable.PSEdition` is `Core`) exits 90
    before anything is read or written, whatever the verb, the no-argument help included, with a
    message naming `powershell.exe` and the command to run instead. **This is a tightening**: a
    call made from a PowerShell 7 prompt that exited 0 now exits 90. The cited failure is the
    rewritten stamp above. The migration is to run the same command with `powershell.exe -NoProfile
    -ExecutionPolicy Bypass -File <keel-state.ps1> ...`, which the message prints; keel's own hooks,
    checks and suites already run it that way. Windows PowerShell 5.1 runs as before. The exit
    table's line for 90 names a run under PowerShell 7. Stamps a PowerShell 7 run already rewrote
    are not changed back.
  - **`resolve-signal` without `-CloseIssue`**: the line naming the issue says this command did not
    close it and did not read its state on GitHub, and keeps the advice to re-run with
    `-CloseIssue` or close it by hand. It makes no GitHub call, as before.
  - **`revise-phase -Repos none`** stores an empty list of repos, as `-Needs none` stores no needs,
    wherever `revise-phase -Repos` is accepted; the phase then takes `act-log.md` at implement, as
    one registered with no repos does. In a project that declares a repo named `none`, `-Repos
    none` names that repo, as it did before. The no-argument help gains a line for `-Repos
    <names|none>`.
  - **`scripts/test-shared-progress.ps1`**, groups HOST and REPOS: under PowerShell 7 the tool exits
    90 naming `powershell.exe` for `revise-phase`, `status` and no verb, and a committed phase file
    keeps its bytes (a machine with no `pwsh` prints a SKIP line instead); the same write under
    `powershell.exe` keeps a `-05:00` stamp as written; a parse finds the refusal as the script's
    first statement; and in a shared project `-Repos none` clears the list and the implement gate
    takes an act log. **`scripts/test-ordered-plan.ps1`**, group REPOS: the same in a project kept
    on one machine, and a repo named `none` still named. **`scripts/test-signal-judgement.ps1`**,
    group LINK: a resolution without `-CloseIssue` says it did not close the issue, prints no line
    saying open and calls no `gh`.

## marketplace 0.99.0 - 2026-12-06

- **`keel-workflow` 0.91.0: a signal resolution whose GitHub call fails says so in its exit code,
  and a re-filed signal's last judgement goes with it; a needed workstream's own planning stops
  reading as a revision of it, a delivery names the waiting phases it frees that have no prompt,
  and an epic's document stops tripping the verify binding; a project can be recorded as
  concluded, and a project that shares its progress commits its patches with their line endings
  intact; a linked git worktree resolves as its main checkout's project, every new stamp names its
  zone, and the session-start hook forwards what `status` marks as asking for action.**
  `resolve-signal -CloseIssue` ended at 0
  after a closing comment or a close that GitHub refused, so a caller reading the exit code saw
  success. And a signal re-filed in new words left its judgement on the old record, which is no
  longer open, so a deferral's return date stopped being counted. A need declared on a workstream
  before it was planned warned that the workstream had been revised as soon as its planning phase
  and the rows that phase registered existed, though those rows are the plan the need waited for. A
  phase planned to wait on other work, with its prompt to be written once that work delivered, was
  freed with no prompt and no session told to write one. And a planning phase's record gate, which
  appends to the document of the epic its workstream sits under, warned that the verify verdict no
  longer matched. No verb could record that a project was over, so a finished project's `status`
  kept naming next work and listing overdue phases and waits to chase, and `list` could not tell it
  from a live one. And where `core.autocrlf` is on, git stored a shared project's committed patches
  as text and stripped their carriage returns, so a CRLF patch no longer matched the change it
  recorded. In a linked git worktree the project took the worktree folder's name, so a project kept
  on this machine found no state there (exit 91) and a shared one's `status` named a project that
  does not exist; and an index rebuilt there took that name as its title and dated every entry by
  the checkout. A stamp kept on this machine carried no zone, a stamp written into a shared
  project's progress carried this machine's offset into a public repo, and two stamps of different
  offsets were compared as text, which does not order them by time. And the session-start hook
  chose which `status` lines to forward by a list of words, which dropped lines asking for action
  (a stale handoff among them) and forwarded a `next:` line whose scope held one of the words.
  - **`keel-state.ps1`, `resolve-signal -CloseIssue`**: when the closing comment's POST or the
    `gh issue close` call fails, the verb records the local resolution and prints the line it
    printed before, then exits 99, the code its exit table gives to an outward act that did not
    complete, as `signals-push` and `signals-relink` already do. The paths that make no GitHub call
    (no destination chosen, gh not resolved, the outward guard, a closing comment held for
    findings) still exit 0 with their lines. A re-run with `-CloseIssue` retries as before.
  - **`resolve-signal -As REFILED -Into S<nnnn>`**: when the new signal holds no judgement, the old
    signal's last judgement is copied onto it unchanged (verdict, return date, text, time and phase)
    with a new field, `carriedFrom`, naming the old signal, so the due and unscheduled counts read it.
    Nothing is copied onto a new signal that holds a judgement of its own, and the verb prints which
    happened, or that the old signal held none. Only on the first resolution: a retry copies nothing.
    Records written before carry nothing and are not changed.
  - **`signals`**: a carried judgement's `JUDGED` line ends its markers with `carried from <id>`, and
    the legend gains a line explaining it; a judgement without the field prints what it printed
    before.
  - **`scripts/test-signal-judgement.ps1`**, group REFILE: a refused comment and a refused close each
    end at 99 with the resolution recorded, and a re-run after a refused close closes at 0; a
    re-file carries the last judgement onto an unjudged signal, which is then counted DUE, carries
    nothing onto a judged one, and says when there was nothing to carry. Group RECORD's fake gh
    refuses `issue close` while a flag file sits in its folder. The existing row whose first call
    and retry meet a refused comment now expects 99 for both.
  - **`keel-state.ps1`, the revised-need warning**: a needed workstream's planning phase (kind
    `plan`, its `W<n>.0` or a hand-over successor of it) never counts as revising the workstream,
    and neither does a phase of it created while the planning phase is undelivered: from the
    earliest planning phase's creation until the delivered one's record gate. A phase created after
    the need and before any planning phase existed, or after the planning phase was delivered,
    still counts, and a workstream with no planning phase reads as before. The same rule serves a
    phase's need on a workstream and a workstream's need on another.
  - **`record-verdict -Gate record -Verdict DONE` and `close`**: one line for each phase the
    delivery frees, held before it by a need of its own or of its workstream and by none after,
    that is unfinished, has no prompt and is not a planning phase: `<id>'s needs are met by this
    delivery, and it has no prompt. Write one from the phase prompt template, against what the
    delivered work produced, and register it: revise-phase -Phase <id> -PromptPath
    plan/prompts/<id>-prompt.md`. Printed after the gate's or the close's own lines; a failure to
    list them prints one warning and changes neither the verdict nor the exit code.
  - **`keel-run-phase`, `keel-close-workstream` and `keel-plan-workstream` skills**: the session
    that sees that line writes the freed phase's prompt there, from the phase prompt template,
    against what the delivered work produced, and registers it with `revise-phase -PromptPath`:
    gate 8's "Write the next phase's prompt", the close's Step 1, and the planning skill's sentence
    on a phase that waits for other work.
  - **The verify binding**: a document under `plan/epics/` of an epic above the phase's workstream,
    at any depth, is exempt from the comparison of the project folder at the `human`, `enact` and
    `record` gates and in `status`; another epic's document still warns. The hash of a stored
    patch keeps the exemptions it had, so a binding taken before this change compares as it did.
  - **`scripts/test-ordered-plan.ps1`**, group PLANNED: the planning window on a workstream need
    and a phase need at once, with each row's timing read from the state file; a phase added before
    the planning phase existed, after it was delivered, or in a workstream with none, still warns;
    the baseline wrapper's warning as a control; and an epic document above the workstream, two
    levels up and one, not named by the binding while another epic's is.
    **`scripts/test-shared-progress.ps1`**, group NEEDS: the freed-phase line at a record gate and
    at a close per machine, and at a record gate in a project that shares its progress; and none
    for a phase with a prompt, one still waiting on another need, a planning phase, or one whose
    workstream is still held.
  - **`keel-state.ps1`, a new verb, `conclude-project -Detail "<why>"`**: sets the project's
    `status` to `concluded`, with `statusReason` and `statusSetAt` beside it (the names a goal's
    status uses), in `state.json` for a project kept on this machine and in `progress/project.json`
    for one that shares its progress; `conclude-project -Reopen -Detail "<why>"` sets it back to
    `active` the same way. With no `-Detail` it exits 95 and writes nothing. Running it again on a
    concluded project, or `-Reopen` on an active one, replaces the reason and the time. No other
    verb is refused in a concluded project. `progress/project.json` carries the two new fields only
    once the verb has run, so a project never concluded writes and reads what it did before.
  - **`status`, a concluded project**: the line after the project's title is `CONCLUDED
    <yyyy-MM-dd>: <reason>`, with one line beneath it saying how to reopen it; no `next:` line is
    printed (nor its `brief:`, `questions:` and `friction:` lines), no `others:` or `unowned:` line,
    and no `OVERDUE:` or `CHASE:` line, in a project with an order and in one without. Everything
    else prints as before. Both new lines are marked as asking for action, so `status -Actionable`
    prints them and the session-start hook forwards them (see `status -Actionable` below). A
    `progress/project.json` that reads
    `concluded` with no reason or time prints `CONCLUDED ?: (no reason recorded)`.
  - **`list`**: a concluded project's row ends with `[concluded]`, read from `state.json` for a
    project kept on this machine and from `progress/project.json` at the row's root for one that
    shares its progress; an active project's row is unchanged.
  - **`share-progress`**: also writes `progress/**/*.patch -text` into the project's
    `.gitattributes`, adding the line (in the file's own line ending, after any lines already
    there) or creating the file, unless a line of it already reads so; it says which, and a failed
    export puts `.gitattributes` back as it was. The closing line asks for `.gitattributes` to be
    reviewed and committed with `progress/` and `keel.json`.
  - **`status`, a project that shares its progress**: a `WARNING:` line when `git check-attr text`
    for `progress/phases/W1.1/artifacts/changes-repo.patch`, a path standing for every patch the
    layout commits, does not read `unset`, naming the line to add to `.gitattributes`. It is keyed
    on `git check-attr`, so any rule covering the path, `*.patch -text` included, silences it; it
    prints nothing when git is not found or the call fails.
  - **`scripts/test-shared-progress.ps1`**, group END: `conclude-project` on a per-machine project
    and a shared one, its refusal with no `-Detail`, the stored fields, the `CONCLUDED` line, the
    lines it silences and their return after `-Reopen`, `list`'s marks, `status -Actionable`
    printing the two new lines, and a `project.json` stripped of the reason and time; group PATCH: the rule
    written into a repo with no `.gitattributes` and into one holding `* text=auto`, a CRLF patch's
    stored carriage returns with the rule and without it, and the status warning with no rule, with
    `* text=auto` only, with the rule and with `*.patch -text`. The layout check accepts the two
    new fields on a project file. **`scripts/test-ordered-plan.ps1`**, group END: the same
    `status` lines in an ordered project, where the walk names a phase or a derived item.
  - **`keel-state.ps1`, a linked git worktree**: where the project folder's `.git` is a file
    reading `gitdir: <path>/.git/worktrees/<name>`, the project is the main checkout's. Its name is
    the main checkout's folder name, so a project kept on this machine reads and writes the main
    checkout's state, and a shared one is named as in the main checkout. The project root stays
    the worktree, so `progress/`, the handoffs and a relative repo path in `keel.json` are read and
    written in the copy being edited. It is read from the `.git` file alone, with no git process;
    a submodule's `.git` file (naming `.git/modules/<name>`), a worktree of a bare repository and a
    `.git` folder are not taken for one. `resolve` prints a line saying the folder is a linked
    worktree of the main checkout at its path, and its `-Json` output gains `worktreeOf` there;
    `status` prints the same line beneath its root line.
  - **Stamps**: a new stamp carries this machine's UTC offset (`2026-12-04T12:05:20-05:00`) where
    it was bare. One written into a committed file, a shared project's progress files and every
    handoff's `Written:` and `State revision:` lines, is in UTC with a `Z`
    (`2026-12-04T17:05:20Z`), and so are the `| Filed |` line of an issue body and the `| Seen |`
    line of a sighting's comment. A stamp already stored is kept as written, bare, with an offset or
    with a `Z`, when its file is written again, and every reader accepts all three forms; a bare
    stamp reads as this machine's local time. `share-progress`, which first writes a project's
    stamps into committed files, writes every one in UTC, those stored bare or with an offset
    included.
  - **Compared as instants**: `status`'s handoff line, in a project kept on this machine and in
    one that shares its progress, compares the handoff's revision with the state's as instants, and
    `clear-waiting` takes the latest gate as an instant, so stamps of different offsets, across a
    change of daylight saving included, order by time.
  - **Shown in local time**: `status` (a stale handoff, a revised need, the verify binding's and an
    open dispatch's times, the `-Phase` ledgers, the `CONCLUDED` date), `tree` (correction, close,
    abandon and reword dates), `signals` (`INSTANCE FIXED`, `JUDGED`, `SEEN`), `signals-name`,
    `items`, the lines `record-verdict`, `handoff`, `dispatch-open` and `dispatch-close` print, and
    the messages naming a stored time show it in this machine's local time, with no zone.
  - **`status -Actionable`**: prints only the lines `status` marks as asking for action, each with
    the continuation lines beneath it, and nothing on a project with none. Marked: every
    `WARNING:`, `STOP:`, `OVERDUE:` and `CHASE:` line; the unpushed-commit, branch-not-on-the-remote
    and remote-not-reached lines; the open-signal count; a stale handoff with its `STALE` line; a
    phase's missing brief; a dispatch never closed; received items not yet answered; the
    `CONCLUDED` lines; the linked-worktree line; a need naming no phase or workstream on this copy;
    the `next: none named` line of two phases sharing a run order after a merge, with the ambiguity
    lines and their candidates. The phase table, any other `next:` line and its scope, and every
    line that only informs are not marked.
  - **`scripts/test-shared-progress.ps1`**: group WT, a linked worktree per machine and shared, an
    ordinary checkout against HEAD's wrapper, a submodule's `.git` file (control: a worktree's), no
    git call in either resolution, and the index rebuilt from a fresh worktree; group STAMP, the
    forms written per machine and shared, an export's stamps all in UTC, bare and offset stamps
    kept, the handoff and `clear-waiting` comparisons, and `status` and `tree` in local time. The
    layout check accepts a stamp in UTC with a `Z` beside one with an offset; NEEDS expects a shared
    need's stamp in UTC and the revised-need warning's stamp in local time, and NEEDS-export compares
    the need's stamp as an instant; WT compares the two checkouts' `status` with the remote reading's
    line aside, since a detached worktree reads no remote; END's shared `statusSetAt` is in UTC. **`scripts/test-ordered-plan.ps1`**, group HOOK:
    `status -Actionable` on a clean project, a scope holding the old filter's words, a stale and a
    current handoff, the hook forwarding exactly its lines, and no `-cmatch` in the hook.
    **`scripts/test-signal-judgement.ps1`**: rows ZONE, the two published lines from an offset, a
    bare and a sighting stamp; the `JUDGED` and `SEEN` lines expected in local time.
  - **Known limits, not a complete list.** A copy that fails after the old record is written leaves
    the old signal re-filed and the new one without the judgement, and a retry does not copy it.
    Stamps are to the second, so a phase created in the same second as the planning phase's record
    gate is read as inside the planning window. A planning phase delivered without its record gate
    (`set-stage -Stage delivered`) closes no window, so the needed workstream's other phases count
    as before. `set-stage -Stage delivered` prints no freed-phase line. The epic exemption does not
    reach a records tree kept in a declared repo. A keel older than this one that rewrites
    `progress/project.json` keeps `status` and drops `statusReason` and `statusSetAt`, with no
    warning. `share-progress` writes the patch rule only at the export: a project already sharing
    its progress is warned by `status`, not changed. The rollback of `.gitattributes` after a failed
    export is not exercised by a suite. A project whose `keel.json` sits below the top of a linked
    worktree is named by its own folder, as before. A line `status` does not mark, the `note:`
    beneath a `next:` line among them, is not forwarded by the hook. Text a verb stores in a
    sentence (a dispatch's friction entry) names its times in local time, with no zone.
- **`keel-project` 0.4.10: an index rebuilt in a linked git worktree reads as the one in the main
  checkout.** `keel-index.ps1` titled the index with the folder's name, which in a worktree is the
  worktree's, and dated each entry by the file's write time, which a fresh checkout sets to the
  moment of checkout, so a rebuild there rewrote the title and every date with nothing changed.
  - **`keel-index.ps1`**: the project's name in a linked worktree is the main checkout's folder
    name, read from the `.git` file as the state tool reads it, with no git process. `-Write` keeps
    the date the index already records for an entry whose sha is the one recorded for the same
    path; a new, changed or renamed file takes its date from disk as before. `-Json` reports the
    same dates.
- **`scripts/keel-session-start.ps1` forwards what `status` marks as asking for action.** It ran
  `status -Brief` and forwarded the lines matching a list of words, which dropped lines asking for
  action and could forward a phase's scope. It now runs `status -Actionable` and forwards every
  line it prints; the word list is gone. The open-signal line for a session on keel itself is
  unchanged.
- **Corrections to earlier entries' known limits.** The 0.96.0 entry says a command kept waiting
  more than 10 seconds for the project code lock refuses at exit 89, writing nothing; that refusal
  can follow a project code already saved for another project in the same run, and its message then
  names what the command had written. The 0.92.0 entry's known limits of the dispatch comparison
  leave out one case: a file a helper creates and deletes before it returns is in neither reading,
  so the comparison does not see it.

## marketplace 0.98.0 - 2026-12-02

- **`keel-workflow` 0.90.0: a signal re-filed in new words can be ended as re-filed, naming the
  signal that carries it on.** A signal whose defect still stands but whose wording no longer fits
  could only be ended as REJECTED, which reads as declined, or left open beside its new filing, so
  one defect held two open records and its old issue was closed by hand with nothing recorded.
  - **`keel-state.ps1`, `resolve-signal`**: a fourth verdict, `-As REFILED -Into S<nnnn>`, where
    `-Into` names the OPEN signal the old one was re-filed as. The old record ends as the other
    verdicts end it, with `state` and `resolvedAs` REFILED, its `resolution` and `resolvedAt`, and a
    new field `refiledInto` holding the new signal's id, upper-cased if typed in lower case; the new
    signal stays OPEN. Refusals, each
    writing nothing: REFILED with no `-Into` at 95; `-Into` with PROMOTED, REJECTED or
    UNREPRODUCIBLE at 90; `-Into` not shaped `S<nnnn>` at 90; `-Into` naming no signal at 94; `-Into`
    naming the signal being resolved at 90; `-Into` naming a signal that is not OPEN at 90.
  - **With `-CloseIssue`**, the closing comment reads `Resolved as REFILED into <new id> (<new
    issue link>): <resolution>`. The link is the new record's own stored link, else its issue number
    on the repo its record falls back to, the destination; never the old issue's repo, since the two
    can be on different repos. While the new signal holds no issue, the call refuses at 90, writing
    nothing and calling gh not at all, and names `signals-push -Id` to push it first. A retry of a
    REFILED close must name the same `-Into` as the one stored, else it refuses at 90, writing
    nothing.
  - **`signals`**: a re-filed record's terminal line reads `REFILED into <new id>: <resolution>`, and
    the legend gains a line explaining `REFILED into <id>`. A record without the new field prints
    what it printed before.
  - **A tightening, stated:** `-Into` with the other three verdicts was accepted and dropped; it is
    now refused, because a dropped answer reads to the caller as an accepted one. Nothing in this
    repository passed `-Into` to this verb, and no stored record changes.
  - **`scripts/test-signal-judgement.ps1`** gains group REFILE, each refusal compared by the SHA-256
    of the whole store before and after, the closing comment read from a fake gh's captured bodies;
    and a new switch, `-RefileOnly`, human-invoked and off the push path, which runs only that group.
  - **Known limits, not a complete list.** The wrapper checks that `-Into` names an open signal, not
    that it describes the same defect. A retry does not re-test the new signal's state. The link is
    built from the new record as stored and is not read back from GitHub.

## marketplace 0.97.0 - 2026-12-01

- **`keel-workflow` 0.89.0: `init-project` no longer replaces another project's state, and a project
  that shares its progress no longer commits a full path in its verify binding.** A project's name is
  its folder's last name, and its state on this machine is kept under that name, so `init-project` in
  a second folder with the same last name replaced the first project's state with no warning. And in
  a project that shares its progress, the binding a passed verify stores named each tree by its full
  path, which is written into `progress/` and committed, so a user folder's path went into the repo
  and the user-path check refused the commit in a public project.
  - **`keel-state.ps1`, `init-project`**: refuses at 90, writing nothing, when a project with the same
    name already has its state on this machine. The message names that project's root and the state
    file, says a project's name comes from its folder's name, and says to rename the folder; where
    that root is this folder, it says the `keel.json` is missing and is to be restored. A name whose
    state folder holds only a shared project's renamed state file is not refused, since nothing there
    would be replaced. Only a new project's first command meets the refusal.
  - **`keel-state.ps1`, the verify binding**: in a project that shares its progress, each tree's
    folder is stored relative to the project folder: `.` for the project itself, a declared repo by
    its `keel.json` path as written there, any other folder by its relative path, and only a folder on
    another drive by its full path. The `human`, `enact` and `record` gates and `status` resolve a
    relative folder against the project folder, never against the working directory; a stored full
    path is used as it is, so a binding written by an earlier keel still compares. A binding error's
    stored text has the project's and each declared repo's folder put in the same form, and any user
    folder path left written `~`. A per-machine project's binding is unchanged.
  - **`keel-state.ps1`, `share-progress`**: an existing verify binding is exported in the same form,
    its folders relative and its stored error texts cleaned the same way; the state file it renames is
    not rewritten.
  - **`scripts/test-shared-progress.ps1`** gains group LEAF (the refusal beside another name in the
    same home and beside a shared project's renamed state) and group RELDIR (the stored folders, no
    user folder or scratch root anywhere under `progress/`, the error text, the export, the gates
    quiet with nothing changed and naming a changed file, and verify entries written by the previous
    release's keel still compared). New switches, human-invoked and off the push path: `-FolderOnly`,
    which runs only those two groups, and `-BindRef <rev>`, the keel that writes the older entries
    (default `v0.96.0`).
  - **`.claude/rules/shell-and-measurement.md`**: a rule on `sed` and the pipe: in this shell's GNU
    `sed` an escaped pipe is alternation, a literal pipe is `|` or `[|]`, and the two characters `\|`
    are `[\][|]`.
  - **Known limits, not a complete list.** A keel older than this one reads a relative folder wrongly:
    it resolves it against its working directory and never matches an act log's `Produced:` path to
    it, so in a project shared between two keel versions it can print a moved-binding warning that is
    not true, at the `human`, `enact` and `record` gates and in `status`; it never refuses. Bindings
    already committed keep their full paths. A binding error's text is cleaned of the folders named
    above and of user folder paths in the spellings matched, not of every path a tool could print. A
    shared project and a per-machine project with the same name still share one per-machine scratch
    folder and one `list` row.

## marketplace 0.96.0 - 2026-11-29

- **`keel-workflow` 0.88.0: a published signal report names its project by a code unless its name
  is allowed.** The issue body and a sighting's comment named the project a report came from, and a
  project's name is often on the machine's private-names list, so the check before publishing held
  every report from such a project, and a report sent past it published the name.
  - **`keel-state.ps1`**: the issue body's `filed from project` line and a sighting comment's `from
    project` line name the project by its code, `proj-` and eight lowercase hex characters, kept in
    `%USERPROFILE%\.keel\project-codes.json` and made at the first push or preview that needs one;
    random, never derived from the name, one per project on this machine. The preview shows the code
    exactly as `-Apply` sends it. The title and the resolution comment are unchanged, and the local
    signal records keep the project's name.
  - A new verb, `signals-name`: with no arguments it lists each project this machine knows, its code
    and whether its name is allowed; `-Project <name> -Allow` lets reports and sightings from it name
    it by name, and `-Clear` withdraws that, so they carry its code again. It refuses an unknown
    project at 91, and at 90 `-Allow` with `-Clear`, either without `-Project`, and `-Project` with
    neither, each writing nothing. It makes no network call.
  - A `project-codes.json` that does not hold the store refuses a push, a preview and `signals-name`
    at 96, naming the file; it is not replaced on its own.
  - **`keel-orchestrator`**: "Signals cross machines; improvements cross back" says how a report
    names its project, that allowing a name is the operator's decision, and that a report's own text
    can still name the project.
  - **`GETTING-STARTED.md`**: "Where keel keeps things" lists `project-codes.json` and what deleting
    it does.
  - **`scripts/test-signal-judgement.ps1`** gains group NAME: the code in a preview and in the body
    sent, the name once allowed, one code per project, the code kept in the state home with the
    project's folder and state unchanged, the listing and `-Clear`, each refusal beside a success, a
    sighting's comment, and a report whose only private name was its project line, held by the
    previous release's keel and not by this one. New switches, human-invoked and off the push path:
    `-NameOnly`, `-NameRef <rev>` and `-List`, which prints every row.
  - **Known limits, not a complete list.** A report's own title, detail and evidence can still name
    the project, and the findings check holds them as before. Issues already published keep the
    name. A project has a different code on each machine, and a deleted `%USERPROFILE%\.keel` makes
    new codes. A preview may now write `project-codes.json`, as it may write `machine-code.txt`. Two
    commands reading or changing the codes at once wait on each other's lock, which each holds only
    for its read or write; one kept waiting more than 10 seconds refuses at 89, writing nothing.

## marketplace 0.95.0 - 2026-11-29

- **`keel-workflow` 0.87.0: in a project that shares its progress, a machine is named by its
  machine code, never by its computer name.** Such a project commits its person files and progress
  files to its repo, and each of them named the computer that wrote it, so a repo that is public
  published every contributor's computer name.
  - **`keel-state.ps1`**: a person file's `machines` list holds machine codes, the `m-` and eight
    lowercase hex characters already kept in `%USERPROFILE%\.keel\machine-code.txt` for published
    signal reports, and every progress file's `machine` field and an authored handoff's `Machine:`
    line hold the writing machine's code. `join`, `share-progress` and every other write in such a
    project make that file on first need. For a write, this machine is the one person file whose
    list holds its code or its computer name; for reading (`status`), the one whose list holds its
    code, or, where none does, the one whose list holds its computer name.
  - A person file that lists this machine by its computer name, as an earlier keel wrote it, is
    moved over by the first write from this machine with this keel: in the same write the entry
    becomes the code, and the write prints `Moved this machine in person <id> (<name>) from its
    computer name to its machine code, <code>.` with the file to commit. `join` from such a machine
    moves the entry and makes no second person file. `handoff` moves it too, and stamps the handoff
    so that `status` does not mark it STALE because of the move. A command refused before it writes
    moves nothing and makes no `machine-code.txt`, and `status` makes none either.
  - `status` prints `WARNING: person <id> (<name>) lists N machine(s) by computer name, not by
    machine code.` for each person file still holding such an entry, naming the person file and
    never the entry.
  - A `machine-code.txt` that holds no code refuses every write in such a project at 96, naming the
    file and saying that deleting it makes this machine a new machine in every such project, to be
    registered again with `join -As <person id>`. `status` still reads, recognising the machine by
    its computer name. A signal push refuses such a file with its own message, as before.
  - **`keel-orchestrator`**: "Resuming a project that shares its progress" says a machine is known
    by its code, how a machine listed by its computer name is moved over, and what a lost or
    damaged code file means; the `status` table gains a row for the warning.
  - **`scripts/test-shared-progress.ps1`** gains group CODE, run first: two fixtures exported by the
    previous release's keel, which lists a machine by its computer name, and one made by this keel.
    It checks reading before the first write, the warning and its silence, a code file holding no
    code for a read and for a write, a refused write moving nothing, the first write, `join` and
    `handoff` moving the entry, the previous release's keel refused on a moved project and its
    `join -As`, the code in a new person file and an authored handoff, every file changed since
    the export naming a code, and, last of the run, no simulated computer name in any other
    fixture's progress files or handoffs. New modes, human-invoked and off the push path:
    `-AgainstWrapper <path>`, `-CodeOnly` and `-MoveRef <rev>`. Its person lookups read codes.
    Against the previous release's wrapper, every group CODE row that asserts a code fails.
  - **`scripts/test-ordered-plan.ps1`** passes each simulated machine to every keel it runs as the
    code its scratch home holds, so the older keels it compares with recognise the same machine,
    and its person lookups read codes. No row is added.
  - **Known limits, not a complete list.** Only the person file's entry is moved: stamps in other
    progress files, authored handoffs and git history keep a computer name an earlier keel wrote. A
    keel older than this one, run on a moved project, refuses to write until its own
    `join -As <person id>`, which lists the computer name again until this keel's next write from
    that machine. The code is kept per state home, so a deleted `%USERPROFILE%\.keel` or a second
    Windows account is a new machine. A machine listed by its computer name in one person file and
    by its code in another is not seen by a reader elsewhere; that machine's own next write
    refuses at 90, as for any machine two person files list.

## marketplace 0.94.0 - 2026-11-26

- **`keel-workflow` 0.86.0: a project can send work to another project on this machine, and the
  receiving project answers it.** A session writes only in the project it works in, and keel had no
  way to hand a piece of work to another project. A follow-up written as prose into the other
  project's spec showed nowhere in that project's `status`, and an edit the other project needed
  was left for someone to make by hand.
  - **`keel-state.ps1`** gains three verbs and one parameter, `-Into`.
    `send -To <project> -Title <text> -Detail <text> [-Phase <phase>]`, run in the sending project,
    writes one record, `I<nnnn>.json`, to a new item store under `%USERPROFILE%\.keel\items\`, and
    prints its id. The record holds `id`, `from`, `fromPhase`, `to`, `title`, `detail`, `created`,
    `keelVersion`, `state` (`SENT`, `ACCEPTED` or `DECLINED`), `answeredAt`, `into` and `reason`.
    `send` writes nothing in either project's folder or state, and every write to the store takes a
    write lock of its own. The sender is the project the working directory resolves to. `-To` must
    name a project this machine knows: a folder of the projects home holding `state.json`, or the
    `state.json.shared-*` that `share-progress` leaves, the same rule `list` now reads through one
    function. It refuses a missing `-To`, `-Title` or `-Detail`, a title over 100 characters or
    holding a line break, and `-To` naming the sending project (each exit 90); a `-To` this machine
    does not know (91, naming `list`); and a `-Phase` the sending project has not declared (94).
    From a project with quarantine on, `-Detail` must be one line of at most 240 characters, a
    reference, or `send` exits 97, as a signal's evidence does.
  - `answer-item -Id I<nnnn> -As accepted -Into <W<n>|W<n>.<p>>`, run in the receiving project,
    records the workstream or phase there that now carries the item; `-As declined -Detail <why>`
    records the reason. Accepting takes unfinished work, or delivered work for an item already
    done, and creates nothing: the receiving project registers new work first with `add-workstream`
    or `add-phase`. It refuses an unknown id (94), an item sent to another project or already
    answered (90), an `-As` other than the two values (90), acceptance without `-Into`, with an
    `-Into` that is not a workstream or phase id, or with `-Detail` (90), a declined answer with
    `-Into` (90) or without `-Detail` (95), an `-Into` naming nothing in the project's state (94),
    and an `-Into` naming an abandoned workstream, an abandoned phase, a phase under an abandoned
    workstream, or a handed-over phase, whose refusal names the phase that continues it (90). An
    item file that does not parse is refused at 96.
  - `items` lists every item sent from or to the current project, newest first, with its state and
    its answer; `items -Id I<nnnn>` prints one item in full, its detail included. Neither writes.
  - **`status`** prints `N item(s) received and not yet answered:`, one line per item naming its
    id, the sending project and its title, and a line pointing at `items -Id`, and
    `N item(s) sent and not yet answered:`, one line per item. Each block prints only while an
    item waits, after the open-signals lines, and also in a project with no phases yet.
  - **`keel-orchestrator`** gains two rows in Step 0's status table and a subsection,
    `### Work for another project is sent, never written there`: work found for another project is
    sent with `send` and never written in that project's files; the receiving session reads the
    item with `items -Id`, registers or picks the plan item and answers with
    `answer-item -As accepted -Into`, or declines with a reason; replacement text an item carries is
    applied through the receiving project's own gates; items stay on this machine, and a project
    with quarantine on sends only a reference.
  - **`scripts/test-items.ps1`**, a new suite, run by `check-suite-docs.ps1 -Strict` as section 24
    and parsed by its summary line as the other suites are. Against scratch projects it checks the
    record and its fields, that neither project's folder or per-machine state changes on a send,
    both status blocks and their silence, each answer, every refusal above with its message and
    with nothing written, the listing, a receiver that shares its progress, and the store's lock:
    held past the wait, `send` exits 89 and writes nothing, and two writers sending together for
    20 rounds get 40 distinct ids. A fake `gh` first on `PATH` is never called. Against the wrapper
    of the previous release every case row fails, and against a copy with `send`'s lock removed the
    held-lock row fails.
  - **Tried once; nothing is claimed beyond one run.** A fresh helper, given only the new
    subsection, the wrapper's help text and a command that runs the wrapper against a scratch home,
    was asked to hand a follow-up recorded in one scratch project's spec over to another. It sent
    one item naming the follow-up, wrote nothing in the receiving project's folder, and left the
    machine's real item store untouched.
  - **Known limits, and this is not a complete list:**
    - Items stay on this machine. A person working on a project that shares its progress from
      another machine does not see an item sent here, and a clone of such a project that never
      exported from this machine cannot be sent to (91).
    - The session-start nudge does not show the new lines; `status` does.
    - Nothing applies an item's replacement text, and accepting an item creates no work.
    - Under quarantine only `-Detail` is held to a reference; `-Title` is checked for its length
      and its line breaks, not its content.
    - An item stays `SENT` until the receiving project answers it; no verb withdraws one.

## marketplace 0.93.0 - 2026-11-26

- **`keel-workflow` 0.85.0: a meeting transcript can amend the plan, each thing said in it checked
  against the code, the tickets and the project's own records.** A meeting can change a project's
  scope, dates or budget, and nothing in keel said how to take its transcript, pull out what was
  decided and check it before the plan is amended. A session doing it from a plain request checked
  what was said against the code only, and missed that the project's own ticket contradicted a
  statement of fact the meeting was told.
  - **`keel-plan-workstream`** gains `### When the change comes from a meeting` under
    `## Amend mode`. The transcript and its reading are kept in a `meeting\` folder of the re-plan's
    machine-local phase folder, or in the quarantine store, never in a tracked folder. The sources
    are listed before the reading is dispatched: the code, the tickets (the tracker `keel.json`
    declares and any ticket system the operator points at, handed over as an export or a read-only
    command) and the project's own records. Tickets are read as claims to check, never as the
    plan's truth. Every cell the session acts on is re-taken, `says nothing` included. Each proposed
    change is put to the operator; an approved one lands at the re-plan's own gates by an existing
    route, or, where keel holds no field for it, such as a budget, as a dated Decision row.
    Committed records cite the meeting by its date and the transcript's timestamp, never by who
    attended or who said what.
  - **`keel-run-phase/templates/TRANSCRIPT_BRIEF.md`**, a new brief beside the three dispatch
    briefs: a fresh helper writes one row for every decision and every statement of fact said in
    the meeting, with one cell per source, each beginning `agrees`, `contradicts: "<quote>" (<where>)`,
    `says nothing` or `could not check: <why>`, each naming what was read or searched, none blank.
    The speaker is named only in that machine-local reading.
  - **`keel-orchestrator`** Step 3.5 says where such a re-plan is registered: in the workstream a
    meeting plainly concerns; or, for a meeting that reaches several workstreams, a goal or the
    order, or whose reach is not known until it is read, in a planning workstream, which in a
    project that has placed its workstreams is moved first with
    `order -Id <planning workstream> -First`. In a project with no order that command is not run,
    since it would place that one workstream alone; the re-plan is named in the handoff instead.
    The workstreams it reads about are not held.
  - **`using-keel`** lists a meeting transcript among the asks that route into keel, and
    **`keel-run-phase`** Gate 2 names the new brief.
  - **Tried once each; nothing is claimed beyond one run.** A fresh helper given the filled brief
    and a made-up transcript of five items, checked against a code file, a ticket export and a spec,
    gave each item one row, filled every cell with one of the four values, marked the claim only the
    ticket contradicts and the claim only the code contradicts as `contradicts`, each quoting its
    source exactly, and named the plan item a decision touched. A second fresh helper, given only
    the new guidance and a made-up project whose `keel.json` declares a Jira tracker and which holds
    a ticket export, asked only to amend the plan from a transcript that mentions no ticket, listed
    the tickets among its sources beside the code and the spec, and put the reading's path in a
    `meeting\` folder of the machine-local phase folder.

## marketplace 0.92.0 - 2026-11-25

- **`keel-workflow` 0.84.0: a helper told to read only is checked for what it wrote.** An advisor
  and a plan reviewer were each told by their brief to edit nothing, and a plan reviewer could write
  a simulation of the change it was reading into the project folder anyway, with nothing in keel
  noticing: a brief is text, and no gate looked at what the helper then did.
  - **`keel-state.ps1`** gains `dispatch-open -Phase <phase> -Name <helper>` and `dispatch-close`
    with the same two arguments. Open stores a reading of the project folder (when `keel.json` has
    `git: true`), every git repo `keel.json` registers and the top level of the phase folder, read
    with the functions the verify fingerprint uses. Close re-takes it and, when it finds paths new,
    changed or removed since open, prints one `WARNING` line, a line `<tree>: <path> (<how>)` for
    each and a line of advice, and appends one friction entry of a new kind, `dispatch-write`,
    naming the dispatch and its window. A clean close prints and records nothing,
    and both exit 0 whatever they find: they detect, they do not block. The new suite checks that
    close names a new file, an edit (a second edit to a file already modified at open included), a
    deletion, a file committed while the helper was out, a file restored to its committed content,
    and a rename through git under both names.
    **Known limits, not a complete list.** These can go unnamed: a file git ignores in the project
    folder or a registered repo; a change git or keel treats as no change, such as one only to line
    endings or only to the letter case of a name; a file below the top level of the phase folder,
    or one there that Windows marks hidden; and a commit of changes already in the folder. In a project
    with no git tree only the phase folder is compared, and open says so. When more than 2000 paths
    in one tree differ from its last commit at open, close can report only that the tree changed,
    not which paths. The per-path list for the project folder leaves out `progress/`, which keel
    writes itself, and the verifier's own report in the phase folder is not compared. A tree says
    what changed while a helper was out, not who changed it, so a file the session writes in that
    window is named too. Close with no open dispatch of that name, open of a name already
    open, and either without `-Name` exit 90; an unknown phase exits 94. `status` prints
    `WARNING: <phase> dispatch '<name>' opened <time> was never closed` for each dispatch left open.
  - **`ADVISOR_BRIEF.md`**, **`PLAN_REVIEW_BRIEF.md`** and **`VERIFIER_BRIEF.md`** name one scratch
    folder, `%USERPROFILE%\.keel\projects\<slug>\phases\<phase>\scratch\`, as the place a helper's
    scratch file goes; the verifier's used to go to the top of the phase folder, which the close
    compares. All three tell the helper that the project folder, every repo it uses and the top
    level of the phase folder are compared before and after it runs, and that a file it writes
    there other than its report can be recorded against it by name.
  - **`keel-run-phase`** Gates 2, 3 and 5 run `dispatch-open` before a brief is handed over and
    `dispatch-close` when the helper returns; a close that names paths has them named in that gate's
    artifact, each file left in place until the operator says what to do with it. Gate 6 presents
    any `dispatch-write` entries with the change set.
  - **`scripts/test-dispatch-check.ps1`**, a new suite, checks the two commands against scratch
    projects, each case beside a control; `check-suite-docs.ps1 -Strict` runs it as section 23.

## marketplace 0.91.0 - 2026-11-24

- **`keel-workflow` 0.83.0: what the operator is handed is in the conversation, names each file by
  its full path, and keeps its recap short.** For a step only the operator could do, a session
  could write the steps to a file and hand over a link that did not open. And a question could meet
  every rule for how it is written and still go unanswered, because its recap was too long.
  - **`keel-run-phase`** Gate 4, for a `self` or `external` phase: the steps go in the conversation,
    and a file holding them is only the record. Each step is one action and says what the operator
    should see if it worked. The session gives steps up to the next point where it needs something
    back from the operator, then waits; actions with nothing to report between them go in one
    message. The test is that the operator can start without opening anything.
  - **`keel-orchestrator`** "Asking the human" gains a paragraph: a file named to the operator, in a
    question, a step, the presentation of a change set or a hand-back, is written as its full path in
    plain text and never as a link to a place outside the project folder, which can fail without
    saying so. `keel-run-phase` points at it from Gate 4's `self` and `external` block and from Gate 6.
  - **`keel-orchestrator`** obligation 5: the recap's three things, what the project is for, what was
    tried and what came back, take at most five short sentences, with no file names, version numbers,
    counts or process history; a measurement goes in the option it supports, in section 5 of
    `DECISION_BRIEF.md`.
  - **`DECISION_BRIEF.md`** section 3: what the project is for takes one sentence, what was tried and
    what came back one or two each, and the last names section 5 as where its measurement goes. Its
    comment says that obligation 5 bounds the three.

## marketplace 0.90.0 - 2026-11-24

- **`keel-workflow` 0.82.0: a planning phase's checks have a point where a fresh reader stops,
  and a reviewing subagent may read the state.** Two of the eight fixed checks a planning phase
  copies asked a fresh verifier to confirm that every factual premise in a spec's first section
  carried its command, and that every check stated how it could fail. Neither named a list to check
  against, so a verifier could always find one more sentence to fail, and planning phases ran
  verify round after round on wording while every measured figure agreed.
  - **`FIXED_CHECKS_PLAN.md`**: check C1 now grades the items listed under the spec's `Measured`
    heading, and fails one that names no command or result, re-takes differently or states an
    absence a reader finds present. Check C3 grades the checks in section 5, each numbered, saying what
    decides it and carrying a positive control, a broken-instrument output or the word unmeasured
    with a reason. Anything a reader finds beyond
    those lists, such as an unbacked phrase inside a listed item or a form judged weak, is noted in the verify
    report and answered in the delivery record, and does not decide the verdict.
  - **`keel-run-phase`** Gate 8 says the delivery record answers each such noted item in one line,
    and that an answer editing what the verifier read is a repair, followed by another verify round.
  - **`SPEC_TEMPLATE.md`** says each premise is listed under `Measured`, one item each, because that
    list is what C1 reads.
  - **The verifier and plan-review briefs** forbade running `keel-state.ps1` at all, while a
    planning phase's checks ask for figures that come from the wrapper's reads. Both now forbid only
    the verbs that write, and name the forms that write nothing: `status` with no arguments, `tree`,
    `order` with no arguments, `signals` and `goal-coverage`. `status -Phase` and `status -Json`
    stay out, because they print the working session's own notes, which a fresh reader is kept
    from.

## marketplace 0.89.0 - 2026-11-24

- **`keel-workflow` 0.81.0 and `keel-surfaces` 0.4.0: text that leaves a project names no one, and a
  draft marks the lines its session proposed.** Before this, keel had no general rule against
  naming people, or saying who decided or wanted what, in text it publishes; its narrower rules
  covered a project with quarantine on and what a signal push checks for. A drafted outbound text
  could mix the session's own proposals with sourced facts
  while its preview called all of it sourced.
  - **`keel-orchestrator`** has a new section, "Text that leaves the project names no one, and marks what the session proposed". It names what is published (a
    signal's title, detail and evidence, a sighting's detail and evidence, and a resolution's text;
    tracker cards; a phase's outbound drafts; pull request text) and what is not (the project's own
    records, and commit messages). Published text names no one and attributes no decision, wish,
    proposal, agreement or statement to anyone, by name or by a role, the operator included; a
    decision is stated as the decision and a quotation carries no speaker; fields that exist to
    hold a person are untouched; the operator may direct otherwise for one text, which is recorded
    in the phase's `enact-record.md` or, where there is no enact record, in the hand-back; and
    published text already written is not rewritten. A draft carries a `Proposed lines:` list
    beside it, quoting each line the session wrote with no source behind it, or
    `Proposed lines: none`, and no preview calls a text sourced, checked or traceable as a whole
    unless that list is empty and a fresh reader has checked the draft. The rule is skill prose; no
    exit code enforces it. The "Who decided is part of the record" paragraph now says its label is
    for the project's own records, and the signals section points at the new section.
  - **`keel-run-phase`** points at it at Gate 4, for a draft; at Gate 6, whose preview gains a fifth
    item quoting the proposed lines word for word; and at Gate 7, which names `enact-record.md` as
    where a direction for one text is recorded. Its plan-review brief has an eighth question, on a
    line naming or crediting a person and an unsourced line missing from the proposed list, each a
    defect, and its verifier brief tells the verifier to report both under "Anything else I
    noticed".
  - **`keel-close-workstream`** Step 4 points at it: a signal's title, detail and evidence are
    published as written.
  - **`keel-tracker`** points at it, its preview example's wait reads `waiting on the accountant`,
    and a card projects a stored wait's "who" as a role or leaves it out, never as a person's name,
    unless the card has a field that exists to hold a person, where the name goes in that field and
    never in the card's text.

## marketplace 0.88.0 - 2026-11-23

- **`keel-workflow` 0.80.0: a goal's wording can be changed, and the wording it replaces is kept.**
  Before this, a goal's text was fixed once `add-goal` registered it. When a project decision
  reworded a goal, the new wording went into the charter by hand, the state kept the old text, and
  `tree`, the one command that prints a goal's wording, went on printing the superseded goal.
  - **`revise-goal -Id G<n> -Text "<new wording>" -Detail "<why>"`** sets the goal's text and
    appends `{ text, reason, at }` (the wording it replaced, the reason and the time) to a
    `revisions` list on the goal. The goal's status and every workstream's link to it are
    unchanged. It refuses a missing `-Id` or `-Text`, an id that is not `G<n>`, and a `-Text`
    equal to the current wording at exit 90, a missing `-Detail` at exit 95, and a goal that does
    not exist at exit 98, and writes nothing when it refuses.
  - **`tree`** prints the current wording and, for a goal with at least one revision, appends
    `  (reworded <yyyy-MM-dd>)`, the date of the last one. A goal never reworded prints exactly what
    it printed before, and its stored record gains no key. `status -Json` shows the whole list.
    `goal-coverage` and `status` print goal ids, not wording, and are unchanged.
  - **Shared progress.** In a project that shares its progress, a goal file carries `revisions`
    only when the goal holds it, so an unrevised goal's file keeps its bytes. When a keel older than
    this one rewrites a reworded goal's file and drops the list, `status`, and only `status`,
    warns: `<path> held revisions at an earlier commit and no longer does - a keel older than this
    one rewrote it. The earlier wordings are in: git log -p -- <path>`. No command restores the
    list; its history is in git.
  - **The planning skills.** `keel-plan-project` Step 5, the goals comment in its charter template
    and `keel-plan-workstream`'s amend mode each say that when a goal's wording changes, the
    charter's row and `keel-state.ps1 revise-goal` change in the same act, with the reason.
  - **Tests.** `scripts/test-ordered-plan.ps1` gains group GOAL and `-GoalOldRef` (default
    `v0.87.0`), the older keel its controls compare with, refused at exit 90 if it already knows
    `revise-goal`. `scripts/test-shared-progress.ps1`'s layout check allows a goal's `revisions`,
    each element exactly `text`, `reason` and `at` with a UTC offset, and its two-person fixture
    rewords a goal.

## marketplace 0.87.0 - 2026-11-22

- **`keel-workflow` 0.79.0: planning a workstream, re-planning one and closing one are work `status`
  can name.** Before this, `status` could only name a phase of delivery work. Planning a workstream
  happened in a session no gate read, a re-plan was a session that `status` did not know about,
  so it named the next phase of a workstream whose plan was being changed, and a handoff file had to
  carry what came next. This release also carries the order between workstreams from 0.78.0, which
  no release named.
  - **A phase has a kind.** `add-phase -Kind plan` or `-Kind replan` registers a planning phase;
    `deliver` is the default, and a phase registered without `-Kind` stores no kind, so every existing phase is what it was. The kind
    selects what a phase's artifacts hold and which fixed checks apply, never which gates run: a
    planning phase runs the same eight. In a delivery workstream, kind `plan` is `W<n>.0`, the
    phase that plans it. `status` prints `next: <id>  [plan]  (<scope>)` or `[re-plan]`, and the
    phase table marks such a phase `plan` or `re-plan`; `tree` prints `kind:plan` or
    `kind:replan`.
  - **The re-plan hold, in any project.** While a workstream has an open re-plan, every other
    unfinished phase of it is held where it is: nothing is written to it, so it keeps its gates, its
    iteration count and its verify fingerprint, and it is not named as next. The phase table marks
    it `held by re-plan <id>`, and a started one gets the line `<id> is held at <stage> by re-plan
    <id>; it resumes there once <id> is delivered.` Once the re-plan is delivered, the held phases
    are named again at the stages they were at. A workstream has one open re-plan at a time
    (`add-phase` refuses a second at exit 90).
  - **`add-workstream` creates the planning phase.** In a project that has placed its workstreams,
    a new workstream is placed and created with `W<n>.0` (kind plan, run order 0), which `status`
    names until it is delivered. A project holding no workstream at all is ordered from its first
    one, whether or not it holds an epic: that workstream is placed at 1 and gets its `W<n>.0`. A
    project that already holds workstreams and no order sees none of this until it adopts an order
    with `order -Set`. `-Express` creates no `W<n>.0`, because the express phase's own plan gate
    carries the plan.
  - **Planning workstreams.** `add-workstream -Kind planning` makes a workstream whose phases plan
    work above one workstream: decomposing an epic, or re-planning an epic or the project's order. It
    declares no goal (`-Goals` with it exits 98), is never counted as covering one, holds only
    planning phases (a phase of kind deliver in it exits 93), gets no `W<n>.0`, and is placed like
    any workstream. `tree` prints it `[workstream, planning]`. A delivery workstream with no
    `-Goals` is still refused at exit 98.
  - **The walk.** For each workstream in the order, `status` names the first of its open re-plan,
    its planning phase `W<n>.0`, its first runnable phase by run order and `close W<n>`. In a
    project that shares its progress, a `close W<n>` belongs to the owner of `W<n>.0`, so it is on
    their `next:` and on everyone else's `others:`; with no `W<n>.0` it belongs to nobody and is
    on `unowned:`.
  - **Shared progress.** A node file carries `kind` for a planning workstream, and a planning
    phase's `phase.json` carries `kind`, only when set. A planning phase is owned like any phase.
    After a merge, two open re-plans of one workstream print a warning naming both, and the later is
    not named as next. When an older keel rewrites a file and drops its kind, `status` warns and
    names the command that restores it: `revise-phase -Kind` or `revise-workstream -Kind`, which
    set an unfinished item's kind under the rules `add-phase` and `add-workstream` apply; set back to the default, a kind keeps its key, so this keel's own change is never read as an older keel's drop.
  - **Fixed-check templates.** The checks of a planning phase ship as templates nobody writes:
    `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md` (eight, for `W<n>.0`),
    `FIXED_CHECKS_REPLAN.md` (seven, for a re-plan) and
    `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md` (four, for a planning
    workstream's phase). `keel-run-phase` names which one each kind copies into its plan and its
    verifier brief.
  - **The skills.** `keel-orchestrator`: "Step 3.5" registers a re-plan as a phase, dispatched to
    `keel-run-phase` with `keel-plan-workstream`'s amend mode as its procedure, and documents the
    `order` verb; "Step 0.4" routes a workstream-level or epic-level ask in an ordered project
    through `W<n>.0` or a planning workstream; "Step 1" registers a spec's rows at the planning
    phase's enact step; the handoff table owes no handoff for `close W<n>`; the `status` table
    has a row for every new line. `keel-plan-workstream`: amend mode is the procedure of a re-plan
    phase, and Step 5's registration is the planning phase's enact step. `keel-plan-epic`: order
    and blocked-by go into the state when an area is registered, and in an ordered project `status`,
    not the ledger, names the next decomposition session. `keel-plan-project`: Step 6 registers
    the first planning work so that `status` names the next session, and owes a handoff only when
    nothing is registered. `keel-run-phase`: a phase's kind, the templates, the enact act of a
    planning phase, and a re-plan's delivery record naming where each held phase resumes.
    `keel-close-workstream`: a planning workstream closes the way an express one does.
  - **The charter.** P2 gains the kind beside the actor; P17 gives a workstream a kind, which is
    not a role; P22 exempts a planning workstream from claiming a goal; P10 makes the state the
    authority for the plan's order, its planning work and its dependencies.
  - **What does not change.** A project that holds workstreams, places nothing, declares no
    workstream need and registers no re-plan prints exactly what it printed. No verb gains a
    required parameter.
  - **`scripts/test-ordered-plan.ps1`** gains a group for the kinds, each case beside a control; it
    and `scripts/test-shared-progress.ps1` make a fixture's first workstream with a keel that
    predates the order, so that a project with no order still exists to test.

## marketplace 0.86.0 - 2026-11-22

- **`keel-workflow` 0.78.0: the state can hold the order between workstreams, and `status` walks
  it.** Until now `status` named next only from phases' run orders, which are unique within one
  workstream: two workstreams each holding a phase at the same run order made it decline to choose,
  and a workstream with no phases, or one whose phases were all finished, was work it could not name
  at all. The order lived only in a project's own prose. No release carries this yet; it reaches an
  installed copy with the next one.
  - **Order on workstreams and phases.** A workstream may carry an `order`, and so may a single
    phase, which is then placed in the sequence on its own instead of running inside its workstream.
    The project's sequence is its unfinished workstreams and placed phases by order; `tree` and
    `order` print each one's position (`#1`, `#2`), and an epic's line in `tree` shows the
    position of its first unfinished workstream (`order: from #1`). Epics store no order.
  - **The `order` verb.** With no arguments it prints the sequence: a header with the counts, then
    one line per position with the id, title, parent and the item the walk would name for it; with
    nothing placed it says so and writes nothing. `order -Id <id> -Before <id>` (or `-After <id>`,
    `-First`, `-Last`) moves one workstream or phase between its neighbours and rewrites no other
    record; an epic's id moves all its unfinished workstreams as one block, keeping their order among
    themselves, while a placed phase keeps its own position. `order -Set <ids in order>` places many
    at once, which is how a project adopts an order; it must list every unfinished item already
    placed, and refuses at exit 90 otherwise. No input names a number: each one is computed between
    two neighbours, so one writer cannot make two items share a place. Order belongs to no one, so
    in a project that shares its progress anyone may place work, while a phase keeps its owner.
  - **The walk.** Once anything is placed, `status` walks the sequence: a placed phase is named if
    it can run; a workstream gives its first runnable phase by run order, `next: plan W<n>  (<title>
    - no phases yet)` when it has no phases, and `next: close W<n>  (<title> - every phase
    finished)` when all are finished; a workstream or phase that cannot run is passed over. The order
    decides, so there is no ambiguity warning. An open workstream with no place prints `WARNING: <n>
    open workstream(s) have no place in the order: <ids>. Place each with: order -Id <id> -After
    <id>` and is never named; a pending phase under a closed workstream gets a line of its own.
    `add-workstream` in an ordered project places the new workstream right after the last one under
    its parent epic, or last. In a project that shares its progress, `next:` is the first item of
    the walk you own, `others:` gives everyone else's by the same walk, and a `plan` or `close`
    item, which belongs to nobody, is printed to everyone on an `unowned:` line.
  - **Needs on whole workstreams.** `add-workstream -Needs <ids>` and `revise-workstream -Needs
    <ids|none>` declare the phases or workstreams a workstream needs delivered first, with the
    refusals a phase's needs have (itself or one of its own phases and a cycle at 90, an unknown id at
    94). Until a need is met none of the workstream's phases is named next, in any project, and
    `status` prints `<id> waits on ...` as it does for a phase. `-Needs` alone is accepted on a
    workstream that has delivered phases, and refused on a closed one. `tree` prints a workstream's
    needs.
  - **Shared progress.** A node file carries `order` and `needs`, and a placed phase's
    `phase.json` carries `order`, only when they are set. After a merge, `status` and `tree` warn
    when two unfinished items share an order (neither is named next), when a workstream's need names
    no file, and when needs form a cycle through a workstream. Because an older keel rewrites a file it
    changes with only the fields it knows, `status` also warns when an unfinished item's file held
    `order` or `needs` at an earlier commit and no longer does, and when a phase an older keel handed
    over lost its place.
  - **What does not change.** A project that places nothing and declares no workstream need prints
    exactly what it printed, line for line, and no verb gains a required parameter.
  - **`scripts/test-ordered-plan.ps1`**, a new suite that `check-suite-docs.ps1 -Strict` runs, checks
    the walk, the verb, the placement, workstream needs, the shared files and checks and the
    session-start hook, each case beside a control; `-AgainstWrapper <path>` runs it against another
    copy, and `-RealProjects` compares `status` and `tree` on this machine's projects, read only.

## marketplace 0.85.0 - 2026-11-21

- **`keel-workflow` 0.77.0: every approved write is committed locally and reported.** A session that
  wrote an approved re-plan ended with nothing committed and offered to show a commit's contents
  first, so its operator had to ask for the commit; and the skill that creates a project left even
  its first commit to the operator.
  - **The rule.** `keel-orchestrator`'s section "Whether to ask, or to act and report" now says that
    in every project whose `keel.json` has `"git": true`, a session commits locally, in the project
    folder's own repo, each write it makes there that the operator approved (a spec, prompt, epic
    ledger, charter, goals or decision row) or that a passed gate or a close-out requires (a
    delivery record, spec append, next prompt, handoff, line-ending repair, index rebuild, close-out
    stamp and sections, `reference/` notes). Each step's writes are committed together once the step
    is complete, and each commit is reported by its short hash, subject and files. The section says
    this is the operator's standing request.
  - **How the commit is made.** By path, only the files the session wrote, never `git add -A`, `.`
    or `-u`; a path that already held uncommitted changes is left uncommitted and named; never
    `--no-verify`, never an amend or a rewrite; a commit a hook refuses is fixed at its cause and
    made again, or reported as not made.
  - **What does not change.** Such a commit is not pushed. A project that shares its progress still
    commits and pushes an approved plan at once, a phase's own change in a declared repo stays its
    enact step, and `"confirmEveryAct": true` does not reach these commits. No wrapper verb, state field,
    `keel.json` key or hook changes.
  - **The skills that point at it.** `keel-plan-project` makes a new project's first commit once the
    operator has approved its charter and goals, and the orchestrator's "Ending a session" no longer
    has a project-creation exception. `keel-plan-workstream` (registering the phases, the prompt,
    amend mode), `keel-plan-epic`, `keel-run-phase` (the record gate, its Must not and its
    description) and `keel-close-workstream` (its hand-back and its Must not) point at the rule,
    and the orchestrator's Must NOT list and `PHASE_PROMPT_TEMPLATE.md`'s "Do not" list no longer
    forbid such a commit.
  - **The charter.** P6 carries a dated amendment saying the same.

## marketplace 0.84.0 - 2026-11-21

- **`keel-workflow` 0.76.0: signal records are easy to read and repair.** A report's issue title was
  the whole detail cut at 240 characters, the version it showed was the plugin's rather than the
  release, a push could leave its payload files behind in `TEMP`, an issue whose number a push failed
  to record could not be attached to its record, and an open signal seen again had nowhere to go but a
  second signal.
  - **Short titles.** `signal` and `adopt-signal` take an optional `-Title`, stored on the record
    as `title`: one line of at most 100 characters, refused at exit 90 otherwise. An issue's title is
    `[signal:<kind>] <title>`; with no title it is the detail's first sentence, kept whole when it
    fits in 80 characters and otherwise cut to the whole words that fit, followed by `...`. The whole
    detail stays in the body, and the preview says when a title was taken from the detail.
    `adopt-signal -Title` prints the title the record carries. Titles already published are not
    changed.
  - **The published title is kept.** A push stores the title it sent as `issueTitle`. `signals-relink`
    compares an issue's title with that, else with the title an adopted record was adopted with, else
    with the title the old 240-character builder makes, so records pushed before this release still
    match their issues. An adopted record is now compared with its issue's own title, which before
    could never match.
  - **The release beside the plugin version.** A record filed or adopted from now on stores the keel
    release as `release`, read from the marketplace manifest that lists this keel-workflow at the
    version running: two levels above the plugin in a clone or a directory source, or the
    marketplace's own copy under `~/.claude/plugins/marketplaces/<marketplace>` for an installed
    copy; otherwise `unknown`. An installed copy whose marketplace was updated without its plugins,
    past a release that left keel-workflow unchanged, reads that later release. A report's body shows
    `keel release` and `keel-workflow plugin` in two rows; a record from before shows its stored
    number as the plugin's and the release as `not recorded`. What `keel.json` stores and `status`
    compares is unchanged.
  - **No temp files.** `signals-push -Apply`, `resolve-signal -CloseIssue` and the new sighting
    comment send their JSON to `gh api --input -` on standard input, so nothing is written to `TEMP`.
  - **Attaching a known issue.** `signals-relink -Id <id> -Issue <n> [-Repo <owner/name>]` reads the
    issue, compares its title with the record's (either builder's for a record with no stored title)
    and previews `MATCH` or `MISMATCH`; `-Apply` writes `issue`, `issueUrl` and `issueTitle`. It
    refuses at exit 90, writing nothing, a record that already has a link, an issue another record
    holds on that repo, a record that is not OPEN, `-From` given as well, and a mismatch without
    `-Detail "<why>"`; with it the mismatch is attached and `attachReason` records the reason. It
    reads the issue through the same one call the re-point form uses.
  - **Sightings.** `signal -Id <open signal>` with `-Phase`, `-Detail` and `-Evidence` appends a
    dated sighting to that signal's `sightings` instead of filing a new signal, under the same
    evidence and quarantine rules; it refuses an unknown id at 94, a signal not OPEN at 90, a
    different `-Kind` at 90 and `-Title` at 90. `signals` lists each as a `SEEN` line under its
    signal, marked `POSTED` once sent. `signals-push` previews each unsent sighting as a comment
    below its signal, checks it for findings with the report, holds it the same way, and with
    `-Apply` posts it to the signal's issue on the repo the record names, after creating the issue
    first when the signal has none; each sighting records `commentedAt` and `commentUrl`, and a
    `-Clearance` used on it is recorded as `clearance`. `signals-push -Id` now accepts a pushed
    signal that has a sighting waiting. Comments are never read back.
  - **Skills.** `keel-close-workstream`'s signal command passes `-Title`, and it records a sighting
    with `signal -Id` for an open signal seen again. `keel-orchestrator`'s signals section describes
    sightings and the attach form.
- **`keel-project` 0.4.9: the index rebuild no longer needs `Get-FileHash`.** A Windows PowerShell
  child that inherits PowerShell 7's module path cannot load that cmdlet, and `keel-index.ps1` failed
  outright there. It now hashes with .NET's SHA-256 and keeps the same first 12 lowercase hex
  characters, so every stored index still compares.
- **Suites.** `test-signal-judgement.ps1` gains group RECORD (`-RecordOnly`) for short titles, the
  stored published title, the release, temp files, the attach form and sightings; group LINK's
  expected comment calls now read `--input -`, and group PUBLISH's fake reads the body from standard
  input. `test-outward-guard.ps1` counts eight outward calls, the sighting comment added, and its
  Group 9 runs the comment and the attach read under the guard.

## marketplace 0.83.0 - 2026-11-20

- **`keel-workflow` 0.75.0: a report is checked before it is published, and names its machine by a
  code.** `signals-push` sent each record's title and body as written, and `resolve-signal
  -CloseIssue` posted its comment the same way; nothing read the text in between. A record filed on
  a machine carries that machine's name in the body's Machine row, and its detail and evidence can
  carry a user folder path or a name the operator keeps private, so a push could publish any of them.
  - **What is checked.** The exact title and body a push would send, and the comment a close would
    post, for three things: an entry of `%USERPROFILE%\.keel\private-names.txt`, matched as the
    product's own private-names check matches it (anywhere and in any case, or a `word:` entry as a
    whole word with case); this machine's name, as a whole word in any case; and a user folder path,
    a drive letter and `Users` in any slash form, the JSON-escaped double backslash and the
    `/c/Users` form included. With no list, the output says the list was not checked and the other
    two checks still run. A list entry that check cannot read (empty, holding a non-ASCII character or
    a double quote) is a finding until its line is rewritten, as that check refuses it too.
  - **What a finding shows.** Its category, its list line for a list entry, and where it is: the
    title, or a numbered line of the body or comment. Never the matched text, because command output
    gets pasted into the places this protects. The preview prints each signal's findings after its
    body.
  - **Whether the destination is public.** Both routes print `Destination visibility: public`,
    `private` or `could not tell`, read with `gh repo view <slug> --json visibility` before
    anything is sent. It informs and never decides: a finding holds on a private repo too. The read
    honours `KEEL_OUTWARD` and fails open: blocked, failed or unclear, it says `could not tell`
    and the verb goes on. The preview now makes this one read.
  - **The hold, a tightening.** `signals-push -Apply` now sends nothing while any signal it would
    push holds a finding, and exits 95 naming them, so a push that succeeded before can now be
    refused. To send one anyway: `signals-push -Apply -Id <id> -Clearance "<why it may be
    published>"`. A clearance covers that one signal, needs `-Id` (exit 90 without it) and a reason
    (exit 95 with none), and is written to the record as `pushClearance`, with its time, reason and
    number of findings. `resolve-signal -CloseIssue` with a finding in its comment records the
    resolution, posts nothing, leaves the issue open and exits 0; re-running the same command with
    `-Clearance "<why>"` posts the comment and closes the issue, recording `commentClearance`.
    `-Clearance` on `resolve-signal` without `-CloseIssue` exits 90.
  - **The machine code.** A published issue's Machine row now shows this machine's code, `m-` and
    eight hexadecimal characters: random, made on first need and kept in `machine-code.txt` in the
    state home, and the same on every report from that state home. A preview may create that file. The
    record's own `machine` field still holds the name, locally. A `machine-code.txt` that holds no
    code is refused at exit 96; delete it and a new code is made.
  - **What a machine owes after updating.** Nothing until a push is held. Then preview that signal,
    read each finding against the body above it, and either leave it unsent or clear that one signal
    with the operator's reason.
  - The outward-call suite now counts seven calls that leave the machine, the visibility read being
    the seventh. The signal suite gains a group for these checks, one row of which runs the product's
    private-names check and this one over the same list and text and compares the list lines each
    flags.

## marketplace 0.82.0 - 2026-11-20

- **`keel-workflow` 0.74.0: a signal's GitHub issue is its repo and its number, and a new verb
  re-points records whose issues moved.** A record used to be matched by its issue number alone, so
  the same number on two repos read as one issue. Two things went wrong: `adopt-signal` refused a
  report filed on another repo because a record here held the same number on this machine's own,
  and `resolve-signal -CloseIssue` commented on and closed that number on this machine's
  destination, whatever repo the record's issue was on, which could be an unrelated issue.
  - **Where the repo comes from.** The link a record already stores, `issueUrl`
    (`https://github.com/<owner>/<name>/issues/<n>`). No field is added. A record with an issue
    and no link of that shape is read as on the destination the call uses (`-Repo` for that call,
    else the one chosen with `signals-target`), which is how every record was read before, so it
    behaves exactly as it did.
  - **`adopt-signal`** refuses only an issue held here on the same repo and number; the same number
    from another repo is adopted. The refusal now names the repo.
  - **`resolve-signal -CloseIssue`** comments on and closes the issue on the repo the record's link
    names. A destination must still be chosen before anything is sent. **A `-Repo` that names a
    different repo from the record's link is now refused at exit 90**, before the resolution is
    written, so nothing is written and nothing is sent; the message names the `signals-relink`
    command to run if the issue really moved. A `-Repo` that agrees with the link, or one given for
    a record with no link, works as before. Without `-CloseIssue`, `-Repo` is not checked.
  - **`signals-relink -From <owner/name> [-Repo <owner/name>] [-Id <ids>] [-Apply]`**, new. For
    every record linked to an issue on the `-From` repo it reads the issue with the same number on
    the new repo (`-Repo`, else the chosen destination) with `gh issue view`, and lists the old
    link, the new link and MATCH, MISMATCH or NOT READ, comparing the issue's title with the title
    `signals-push` builds for the record, whitespace collapsed. Without `-Apply` it writes
    nothing. With `-Apply` it rewrites `issueUrl` alone on each MATCH record, and on a MISMATCH
    record only when it is named with `-Id` (comma-separated ids); a NOT READ record is never
    rewritten. It takes the signal store's write lock on every run, the preview included, so a
    signal written meanwhile waits and may stop at exit 89. It honours `KEEL_OUTWARD` like the other
    signal verbs, refuses at 90 with no repo to point at, and exits 99 if any issue could not be read.
  - **What a machine owes after updating.** If this machine's reports were moved from one GitHub
    repo to another keeping their numbers, its records still link to the old repo, and the old
    repo's numbers now mean whatever that repo holds. Run
    `keel-state.ps1 signals-relink -From <old owner/name> -Repo <new owner/name>`, read the
    preview, run it again with `-Apply`, and for each MISMATCH you have checked by hand run it
    with `-Id <that id> -Apply`. A machine whose reports never moved has nothing to do: the
    preview says no record links to the old repo.
  - The wrapper's help text, `keel-orchestrator`'s section on signals crossing machines,
    `GETTING-STARTED.md`'s list of what leaves your machine and the README's requirements row
    say so.
- **`scripts/test-signal-judgement.ps1`** gains group LINK: seven pairs of a case, a control and a
  row asserting they differ, for adopting, closing and re-pointing, run against a fake `gh` that
  answers, plus a harness row. It now runs 117 cases. `-AgainstWrapper <path>` runs it against
  another copy of the wrapper, and `-LinkOnly` runs the new group alone.
- **`scripts/test-outward-guard.ps1`** covers six outward calls, with a group for
  `signals-relink`, and now parses the wrapper on every run and fails if its count of outward
  calls differs from the six it lists. It runs 36 cases and takes `-AgainstWrapper <path>`.
- **`scripts/test-shared-progress.ps1`**: the row comparing the state a project kept on one machine
  gets from this wrapper and from the committed one no longer fails on every uncommitted change to
  the wrapper. Whether `revisedAt` should differ is now read from the committed wrapper's own
  output, not from whether the two wrappers are the same file.

## marketplace 0.81.0 - 2026-11-12

- **`keel-workflow` 0.73.0: a phase can declare the work it needs delivered first, and `status`
  holds it back until then.** Without this, a phase that cannot start before another person's work
  lands was named as next anyway, and nothing said what it was waiting for. It works in every
  project, shared or kept on one machine. Keel records a need someone declared and never guesses
  one from a scope or a run order.
  - **Declaring needs.** `add-phase -Needs <ids>` and `revise-phase -Needs <ids>` take phase ids
    (`W4.2`) and whole workstream ids (`W4`), comma-separated; `revise-phase -Needs none` clears
    them. Each need is stored with the instant it was declared, and `revise-phase -Needs` replaces
    the list whole, dating each need afresh. Refused, writing nothing: an id that names no phase or
    workstream on this copy (exit 94; in a shared project the message says to pull first), an id
    of neither form, a phase needing itself or its own workstream, and a need that would close a
    cycle, whose path the message prints (each exit 90). `-Needs` cannot be combined with
    `-Correction`.
  - **When a need is met.** A phase need is met once that phase is delivered, or, if it was handed
    over, once the last phase of its hand-over chain is; a workstream need once the workstream is
    `DELIVERED`. An abandoned phase, an `ABANDONED` workstream or a chain ending in an abandoned
    successor never meets it.
  - **`status`.** A phase with a need not met is never named as next, for this person or on
    `others:`. For each such need it prints `<phase> waits on <id> (<stage>)`, with the owner in a
    shared project, or for a workstream its open phases. Two lines start `WARNING:` and so reach a
    resuming session: needed work that was abandoned (the need can never be met; the line says how
    to re-declare without it), and needed work revised after the need was declared (check the need
    still holds, then re-declare it). When nothing is runnable because of a need, the `next:` line
    says so.
  - **What counts as a revision.** A phase is revised when `revise-phase` changes its scope, actor,
    repos, due date, run order, owner or needs, and a workstream when `revise-workstream` changes
    its title or goals or a phase is added to it, not counting a hand-over's successor. Registering
    a prompt path, adding a correction, or setting a field to the value it already holds is not a
    revision: every phase after a workstream's first has its prompt registered when its predecessor
    delivers, and counting that would raise the warning on routine bookkeeping. Each real change is
    stamped `revisedAt`.
  - **What is stored.** A project kept on one machine gains `needs` on a phase only where one is
    declared, and `revisedAt` on a phase or workstream only when a revise changes one of the fields
    above. A shared project's `phase.json` and node files gain a `revisedAt` field, null until such
    a change; a file is not rewritten just because the field is new. `share-progress` carries both.
    **An older keel ignores both fields**: measured on such a state, the 0.80.0 wrapper names the
    held phase as next and prints no `waits on` line.
  - **`tree`** ends the line of a phase with needs with `needs: <ids>`, in declared order, before
    any `owner:`.
  - **Two more checks after a merge**, printed by `status`, `tree` and every write in a shared
    project: a need on an id with no file under `progress/`, and needs that form a cycle out of two
    writes each valid alone, naming every phase in it.
  - Skills: `keel-plan-workstream` and `keel-plan-epic`, while grounding, list the workstreams
    still open, those serving the same goal first and whose they are in a shared project, and ask
    whether the new work needs any; each need goes on the first phase that needs it, and an epic's
    "blocked by" becomes that need when the blocked workstream's phases are planned.
    `keel-orchestrator` says what a `waits on` line, the revised warning, the abandoned warning and
    the two new merge checks mean, and what to do about each.
- **`scripts/test-shared-progress.ps1`** gains a group for dependencies, on a project kept on one
  machine and on its own bare remote and two clones. It now runs 156 cases and took about nineteen
  minutes in one run, so `check-suite-docs.ps1 -Strict` and a push take that much longer.

## marketplace 0.80.0 - 2026-11-12

- **`keel-workflow` 0.72.0: in a project that shares its progress, each phase has one owner, and
  only the owner works on it.** Without this, two people could both run one phase and nothing
  would say so; the previous release recorded each phase's owner but enforced nothing. A project
  that keeps its progress on one machine has no owners and behaves exactly as before.
  - **Ownership.** `add-phase -Owner <person id>` sets a phase's owner, the person running it when
    left out; `revise-phase -Owner` changes it while the phase is still `planned`, and is refused
    once work has started. A person id that no person file holds is refused (exit 90), and `-Owner`
    in a project that keeps its progress on one machine is refused too.
  - **Exit 88, new: not the owner.** Anyone but the owner is refused, writing nothing, on
    `set-stage`, `set-waiting`, `clear-waiting`, `record-verdict`, `new-iteration` and `lift-cap`
    at any stage, and on `revise-phase` and `abandon -Phase` once the phase has left `planned`. The
    message names the owner by name and person id, and how to hand the phase over. `note-friction`
    and `open-question` stay open to anyone, and while a phase is `planned` anyone may revise it,
    change its owner or abandon it.
  - **`hand-over -Phase <X> -To <person id> -Detail "<why>"`, a new verb**, for a started phase whose
    owner cannot finish it. Anyone may run it. It ends X as `handed-over`, recording the successor
    and the reason, and creates the successor, X's id with the next free letter (W5.2b, then
    W5.2c), carrying X's scope, actor, repos, due date, prompt path, needs and run order, owned by
    the person named, continuing X, and `planned`. It is refused, writing nothing (exit 90), on a
    phase that is `planned` (change its owner instead), `delivered`, `abandoned` or already
    handed over, when the person names no person file, and in a project that keeps its progress
    on one machine.
  - **A handed-over phase is finished.** Every verb the owner check covers refuses it (exit 90),
    naming its successor, `abandon -Phase` included, so it can never also read as abandoned;
    `note-friction`, `open-question` and `revise-phase -Correction` still accept entries on it, from
    anyone. `close` counts it as done and the workstream's folded file records the hand-over;
    `abandon -Ws` refuses a workstream with one, as it refuses one with a delivered phase; the run
    order check of `add-phase` and `revise-phase` sets it aside, so its successor takes its order;
    and `status` no longer lists it as overdue or warns about its verify fingerprint.
  - **`status` and `tree`** print a handed-over phase as `handed-over -> <successor>`, and end the
    line of each phase not yet finished with `owner: <name> (<person id>)`.
  - **One more check after a merge**: a gate entry written by someone other than the phase's owner,
    which only a merge can produce (one person changed a planned phase's owner while another,
    offline, started it). `status`, `tree` and every write name the entry and both people.
  - **`revise-phase -Correction`** now also refuses to be combined with `-Owner`, and a non-owner
    using it on a started phase gets exit 88 rather than advice to use `-Scope`.
  - Skills: `keel-orchestrator` says what a phase's owner means, what exit 88 means, and when and
    how to hand a phase over; `keel-run-phase` says a phase is run only by its owner, who gives the
    human verdict, and that a successor grounds against its predecessor's artifacts, re-measured,
    never inherited; `keel-plan-workstream` says each phase is planned with an owner, work two
    people would share is planned as two phases, and a successor is pushed at once.
- **`scripts/test-shared-progress.ps1`** gains a group for ownership and hand-over, on its own bare
  remote and two clones. It now runs 118 cases and took about twenty minutes in one run, so
  `check-suite-docs.ps1 -Strict` and a push take that much longer.

## marketplace 0.79.0 - 2026-11-11

**The first release that carries shared progress.** 0.78.0, which added it, was never released on
its own: it waited for the warnings below, so that no installed copy could share a project's
progress without them. Updating to this release brings both.

- **`keel-workflow` 0.71.0: in a project that shares its progress, `status`, `tree` and handoffs
  say what this copy can and cannot see.** Several people now write one project's progress, so a
  copy can lack someone's pushed work, a merge can join two writes into a whole the wrapper would
  have refused from one writer, and two people's handoffs can collide. A project that keeps its
  progress on one machine prints exactly what it did.
  - **The behind reading.** Before anything else, `status` prints `WARNING: the remote 'origin'
    holds work this copy has not pulled` when the remote's commit is not in this clone, and
    `WARNING: this copy is <n> commit(s) behind 'origin'` once it is fetched and not merged, each
    saying to pull before acting on what follows. Both come from the `git ls-remote` reading
    `status` already took, so there is no new network call. When that reading cannot be taken (the
    remote cannot be reached, outward acts are blocked, the copy is on a detached HEAD, or git is
    missing) it says so rather than staying silent.
  - **The uncommitted count:** `WARNING: <n> progress file(s) written here are not committed, so
    nobody else can see them`. It counts files, so a new folder counts every file in it. It leaves
    out files in a subfolder of a phase's artifacts folder, where only scratch belongs, and that
    scratch should be kept in the per-machine phase folder instead: nothing stops a commit from
    taking it.
  - **The check after a merge.** `status`, `tree` and every write print one `WARNING: after a merge,
    ...` line per broken rule: two phases of one workstream at one run order (neither is then named
    as next, and another phase at that order is still refused, exit 92); a phase still open under a
    closed or abandoned workstream; a phase's workstream, a node's parent, a workstream's goal, a
    phase's owner or the phase it continues naming no file; and one machine listed by two person
    files. Other writes go on, so a clash in one workstream does not stop work in another.
  - **`next:` is this person's**: the lowest-order runnable phase owned by the person this machine is
    registered as. A new `others:` line names each other person's next, by name. A machine no
    person file lists, or two do, is shown the whole project's next and told so.
  - **Authored handoffs.** `handoff` names its file `<person id>-<slug>.md` and adds `Author:` and
    `Machine:` lines, so two people ending with the same words no longer overwrite each other. Like
    every other write in a shared project it is refused, writing nothing, from a machine no person
    file lists (exit 95, naming `join`) or two do (exit 90). `status` names the newest handoff by
    time compared as an instant, not as text, so one written in a time zone behind this one is not
    passed over, with its author; and names your own newest too, as `your last handoff:`, when it
    is a different file. Each is marked STALE once the project's progress has moved past it.
  - **Until a later release, a shared project records each phase's owner without enforcing it:**
    `next:` reads the owner, but nothing yet refuses one person's gates on another person's phase.
  - Skills: `keel-orchestrator` says that resuming a shared project starts with the behind reading
    (pull first), that `next:` is this person's, and what each warning after a merge means and how
    to repair it; `using-keel` says a fresh clone of a shared project needs no `init-project`, that
    each machine runs `join`, and that `status` says when the copy is behind.
- **`scripts/test-shared-progress.ps1`** gains a group for all of this, on its own bare remote and
  two clones, with controls that must behave differently. It now takes about nine minutes, so
  `check-suite-docs.ps1 -Strict` and a push take that much longer.

## marketplace 0.78.0 - 2026-11-11

**Not yet released.** This is on `main` only: no installed copy gets it until the release that also
adds the warnings a shared project needs (a copy that has not pulled a colleague's work, a merge
that breaks a rule, whose handoff is newest). A keel clone used as a directory source has it now,
and it changes nothing for a project until that project runs `share-progress`.

- **`keel-workflow` 0.70.0: a project can keep its progress in its own repo, so several people can
  work on it.** Until now a project's progress (its goals, workstreams, phases, gate verdicts,
  friction and questions) lived in one `state.json` on one machine, so a second person had no way
  to see it. A project can now keep it under `progress/` in the project repo instead, one small
  JSON file per item and per entry, each naming who wrote it by a person id, the machine, and the
  time with its UTC offset. Two people writing different things write different files, so git
  merges them; one id taken by both is a conflict on that item's file at the second pull. The
  layout can be read without keel.
  - **`share-progress`**, a new verb, makes the switch once. It writes `progress/` from
    `state.json`, marking every file as exported and naming the person who ran it; folds each
    closed or abandoned workstream into one file; copies each phase's gate artifacts into
    `progress/phases/<id>/artifacts/`; writes `"progress": "repo"` into `keel.json`; and renames
    `state.json` to `state.json.shared-<date>`, so an older keel refuses the project (exit 91)
    rather than writing to a copy nobody reads. It commits nothing. It refuses a project with
    quarantine on, one with `git: false`, a repo with uncommitted changes and a project already
    shared (exit 90), and a repo with no `git config user.name` (exit 95).
  - **`join`**, a new verb, registers a machine as a person: a new one, named once from `git config
    user.name`, or with `-As <person id>` one already listed. `join -As <id> -Clear` takes the
    machine off that person. A write from a machine no person lists is refused (exit 95, naming
    `join`), and so is one from a machine two people list after a merge (exit 90), until one drops
    it.
  - A workstream that is closed or abandoned folds its phases into `progress/closed/<id>.json`, so
    a long project does not grow thousands of small files. Its gate artifacts stay where they are.
  - In a shared project the phase directory, where gate artifacts go, is
    `progress/phases/<id>/artifacts/`; the per-machine phase folder stays as that machine's scratch.
    The verify fingerprint does not warn about files under `progress/`, which the gates themselves
    write. `list` shows a shared project as `shared`, with its root.
  - A project that does not choose this is unchanged: nothing it stores, prints or writes moves.
  - Not in this version: each phase records an `owner` (whoever planned it) that nothing enforces
    yet, and a `needs` list that nothing reads yet.
  - Skills: `keel-run-phase` and its verifier brief say where artifacts and scratch go;
    `keel-close-workstream` routes everyone's friction, each entry naming its author;
    `keel-plan-project` describes the choice and that quarantine excludes it; `keel-plan-workstream`
    and `keel-plan-epic` name the person in a "Decided by the operator" label and commit and push an
    approved plan at once, since a number is taken by whoever pushes it first.
- **`keel-project` 0.4.8:** `keel-project-context` reads a shared project's gate artifacts from
  `progress/`.
- **`DESIGN-CHARTER.md`:** P15 lets a project that shares its progress keep it in its repo, while
  sensitive material still never leaves the quarantine; P26 is retitled "A signal crosses machines
  only as a report", since signals are no longer the only thing that crosses.
- **`scripts/test-shared-progress.ps1`**, a new suite, checks the layout, two clones merging, the
  people refusals, the fold, the export and its refusals, and that a project that has not chosen
  this is unchanged. `check-suite-docs.ps1 -Strict` runs it; it takes about five minutes.
  `scripts/test-concurrent-writes.ps1 -Shared` runs the write-lock suite on shared projects, with a
  case in which two writers rewrite one file.

## marketplace 0.77.0 - 2026-11-10

- **`keel-workflow` 0.69.0: two keel commands writing at once no longer lose a write.** Two
  sessions on one machine writing the same project at overlapping moments, for example one
  recording a gate while another adds a phase, each read the whole state file, changed their own
  copy and wrote it back, so one of the two writes vanished while both commands reported success.
  `keel-state.ps1` now takes a lock before it reads anything it will rewrite and lets go after
  writing, so the second command waits and then works on the first one's result. The lock covers
  three stores: a project's `state.json`, its `keel.json`, and the signal store, where a new
  signal also takes its number in a way two filings cannot share. A command that cannot get the
  lock within 10 seconds stops with a new exit code, **89**, and writes nothing; the answer is to
  run it again. A command also checks, immediately before writing, that the file has not changed
  since it read it, and stops with 89 if it has; that is how it notices a writer that takes no
  lock, such as an older copy of keel. The exception is the record of a GitHub call just made (a
  pushed issue's number, a closing comment, a closed issue), which is merged into the file as it
  then stands rather than refused, so the call is never left unrecorded. An older copy writing at
  the same moment can still lose a write, its own or this command's, so run one version of keel
  at a time. A signal push holds the signal store across its GitHub calls, so a judgement or resolution
  started during a long push can also stop with 89. Nothing else changes: no
  verb, argument, state field or existing exit code.
- **`scripts/test-concurrent-writes.ps1`** runs overlapping writes against all three stores and
  checks that none is lost, plus a held lock, a file changed under a waiting command and a command
  killed while holding the lock. `check-suite-docs.ps1 -Strict` runs it; it takes about a minute.
- **`ARCHITECTURE.html`'s exit-code table** lists 89, and now 99 as well, which it had left out.

## marketplace 0.76.0 - 2026-11-05

- **`keel-workflow` 0.68.7: creating a project.** `keel-plan-project` now has the session make the
  project folder before it runs `init-project`. The steps were the other way round, and
  `init-project` refuses a folder that does not exist, so following them in the order written
  failed. The skill also now says to write the handoff note before handing back, and not to commit
  it, and `keel-orchestrator`'s "Ending a session" names project creation as the one boundary whose
  handoff and rebuilt index are left uncommitted. The two skills had given that session opposite
  instructions: one said never to commit, the other to commit the handoff.
- **Worded for a public repository.** The README, `GETTING-STARTED.md` and the marketplace manifest
  no longer say the repository is private or that installing needs read access to it, and the
  three plugins' marketplace category is `productivity` in place of `internal`.
- **The README gives keel's token cost**, as Claude Code estimates it, so a reader can see what
  keel adds to every session before installing it.
- **`scripts/gen-suite-docs.ps1` keeps each file's byte-order mark as it finds it.** Under Windows
  PowerShell 5.1 it wrote `README.md` back with a mark the file did not have, so rebuilding the
  inventory changed the file's first line. `ARCHITECTURE.html` keeps its mark, because it declares
  no character set and the mark is what tells a browser it is UTF-8.
- **`GETTING-STARTED.md` matches what a first session does.** keel was installed in a fresh, separate
  Claude Code setup and the guide's first project was walked through step by step. Step 4 said keel
  asks where the project goes even when you are already in the folder; a request that says "here",
  as the guide's example does, already answers that, so the session goes straight to the preview.
  Step 6 now says the session may also ask a few facts for the charter. The guide also says how to
  keep `KEEL_OUTWARD=block` on permanently, through the `env` key of Claude Code's settings file,
  which in that setup blocked the remote read as the variable does, and did not once the key was
  removed.

## marketplace 0.75.0 - 2026-11-03

The first entry in this file. It describes keel as it stands at this version; the development
history before it is not part of this repository.

Keel is three plugins:

- **`keel-workflow` 0.68.6.** `using-keel` is the entry point and `keel-orchestrator` the one skill
  that dispatches the others. `keel-plan-project`, `keel-plan-epic` and `keel-plan-workstream` plan
  at each level, `keel-run-phase` runs one phase through its eight gates, and
  `keel-close-workstream` closes a workstream. Its wrapper, `keel-state.ps1`, is the only writer of
  each project's state, which is kept under `%USERPROFILE%\.keel\` and never in a git repo.
- **`keel-project` 0.4.7.** `keel-project-context` answers what a project already knows from its
  files, through a generated document index that it checks against disk before use.
- **`keel-surfaces` 0.3.2.** `keel-tracker` projects a project's plan onto Trello, Jira or GitHub
  Projects and never reads the tracker back as truth. `keel-documents` reads documents a project
  does not own, such as Drive files and PDFs, and never writes to them.

Keel runs on Windows. It installs from this repository's `release` branch: the commands are in
`README.md` under "Install", and `GETTING-STARTED.md` walks through a first project.
