# keel - working rules for a Claude session

The rules for working in this repository are in four files. This one holds what every session needs
first. `.claude/rules/shell-and-measurement.md` loads in every session too: how commands and counts go
wrong here. `.claude/rules/powershell-scripts.md` loads when a session reads or writes a `.ps1` here,
and `scripts/keel-script-rules.ps1` hands it to a session that writes a `.ps1` outside this repository.
`CONTRIBUTING.md` holds the change process, writing a suite and pushing. A rule marked **Check** or
**Hook** names the check or hook that also holds it.

## What this repository holds

This repository is the `keel` plugin marketplace: the plugins under `plugins/`, the scripts under
`scripts/`, `DESIGN-CHARTER.md`, the manifests and two generated inventories. Keel's own project
belongs at the top of this repository, though none is there yet: its `keel.json`, `CHARTER.md`,
`plan/`, `record/`, `reference/` and `progress/` go beside `plugins/` and `scripts/`.

## Before you change a plugin

- **Read `DESIGN-CHARTER.md` in full before changing anything under `plugins/`**, this session,
  with the Read tool. A repo-local gate (`.claude/settings.json` runs
  `scripts/keel-plugins-gate.ps1`) refuses the plugin changes it recognises until you have; it does
  not recognise every write, so the rule holds whether or not the gate refuses.
- The gate counts a Read of the charter once the whole file came back, judged from the result: a
  Read that returned only part of the file does not count, nor does a Read the harness refused, and
  no shell command counts, since a shell tool can hand the session less of its output than the
  command printed. Read it with no limit or offset, so that the whole file comes back.
- The gate's write scan is a pattern match over the command text, not a parser: it refuses many shell
  writes into `plugins/`, lets some through, and also refuses some commands that write nothing there
  but name a write verb and a `plugins/` path together. When it refuses a command that writes nothing
  there, put the verb and the path in separate commands. Example: a capture of a read-only listing,
  cleared of its stale target first, was refused for the clearing step alone.
- When the gate refuses a command only because it quotes a write (a note or a message whose text names
  one), write the text to a file with the Write tool and pass it as `-Detail "$(cat <file>)"`; do not
  reword the quote, and a shell redirect cannot create that file.

## The change process and the hooks

- **The change process is in `CONTRIBUTING.md`.** A plugin change ships with its `CHANGELOG.md`
  entry, its version in the plugin's `plugin.json` and in `.claude-plugin/marketplace.json`, and
  both generated inventories, `README.md` and `ARCHITECTURE.html`, rebuilt with
  `scripts/gen-suite-docs.ps1 -Write`. `scripts/check-suite-docs.ps1` enforces this at commit and
  push.
- **The git hooks are in `.githooks/`.** The SessionStart hook, `scripts/keel-session-start.ps1`,
  points `core.hooksPath` at that folder; where it has not run, set it with
  `git config core.hooksPath .githooks`, or the commit and push checks do not run.
- **Scripts are Windows PowerShell 5.1-compatible and ASCII-only.** They run from git hooks and
  Claude Code hooks through `powershell.exe -NoProfile`, which is 5.1, and
  `scripts/check-suite-docs.ps1` refuses a `.ps1` holding a non-ASCII byte.

## State and the wrapper

- Never edit a project's `state.json`, kept under `%USERPROFILE%\.keel\`, by hand: the state file
  outranks the conversation, so a hand edit makes it authoritatively wrong.
- The wrapper's verb list, which exits 0 from here:

  ```
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1"
  ```

## Where work belongs

- This repository changes keel itself; a user's own work belongs in its own project folder with its
  own `keel.json`. Example: a session that finds itself planning a tax return or a smart contract here
  is in the wrong folder.
- Which piece of work, signal, issue or measurement earned a product change belongs in the records;
  product files state the rule and its reason in general terms, and the history check refuses record
  ids in them. **Check:** `scripts/check-suite-docs.ps1` section 18 refuses a record id in the
  staged files at commit and every tracked file at push, setting aside the records paths (`keel.json`,
  `CHARTER.md`, `plan/`, `record/`, `reference/`, `progress/`, a declared docs root) once a root
  `keel.json` is tracked.
- Never copy an entry of the private-names list into a tracked file, a signal, the friction ledger or
  a check's output; the list exists to keep those names out of everything that leaves the machine.
  **Check:** `scripts/check-suite-docs.ps1` section 16 refuses an entry of this machine's
  `%USERPROFILE%\.keel\private-names.txt` in a staged or tracked text file, its path, or an unpushed
  commit message; with no list it prints that it did not check.
- A phase's gate artifacts here are tracked files: the project shares its progress, so each one is
  committed under `progress/phases/<id>/artifacts/`. Write grounding, investigation and plan text
  clean from the first draft: withhold a private name, and write a path from `%USERPROFILE%` or the
  project folder, never from a user folder. **Check:** sections 16 and 25 of
  `scripts/check-suite-docs.ps1` refuse both, the records paths included. Example: a plan review
  found such lines in a phase's artifacts before commit, and the repair cost a review round.
- A working rule goes in these rule files, not only in a workstream's records, which the next session
  does not read.
