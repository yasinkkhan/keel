# W106.1 grounding

Taken 2026-12-25 at keel commit `d8cbfa4`, which is `origin/main` (`git ls-remote`). `S` below is this phase's
scratch folder, `%USERPROFILE%\.keel\projects\keel\phases\W106.1\scratch\`.

Measured: what the phase depends on, each re-taken today:

- **Claude Code** is still 2.1.357 (`claude --version`), the version the planning probes ran on. `--help` lists
  `--session-id`, `--resume`, `--model`, `--effort` (low, medium, high, xhigh, max), `--permission-mode`
  (acceptEdits, auto, bypassPermissions, manual, dontAsk, plan), `--append-system-prompt`, `--settings` and
  `--max-budget-usd`; `--permission-prompt-tool` is not in it, as the spec's D5 says.
- **The server**, `keel-dashboard.ps1`, read whole: one POST route, `/api/refresh`; one loop that waits up to
  200 ms and then ticks; it sets `GIT_OPTIONAL_LOCKS` and one `GIT_CONFIG_COUNT` entry in its own process.
- **`Get-PhaseReasons`** in `keel-state.ps1`, read whole: twelve kinds, as the prompt says: concluded,
  another-person, no-run-order, waiting, phase-need, workstream-need, replan-hold, merge-clash, unplaced, tie,
  lower-first, unexplained. `lower-first` is added only where no other reason is; `tie` can stand with others.
  The report's `next` holds a kind, `phase`, `plan` or `close`, and an id (`Get-OrderWalk`, read whole).
- **A close-out that belongs to nobody** is in the report's `unowned`, never its `next`.
- **Releases:** `v0.103.0` is at `7978e97` here and on the remote; the remote has no `v0.104.0` (the same
  `git ls-remote --tags` printed the first and not the second). `plugins/` and `scripts/` have no change since
  that tag, so both manifests take the release's one bump in this phase.
- **Open-session files:** each `<pid>.json` in `%USERPROFILE%\.claude\sessions\` holds `pid`, `sessionId`,
  `cwd`, `entrypoint`, `startedAt` and `procStart`. For seven live sessions `procStart` equalled the process's
  start time as a file time (UTC), so a process id used again by another program can be told apart.
- **A session in a plain terminal leaves one** (the spec's open item): started in a console window in this
  project's folder, it had a file within 1 s, entrypoint `cli`. In a folder Claude Code had not been told to
  trust it had none after 12 s; its trust question was probably still open, which was not looked at.
- **`initialize`** with the operator's own plugins took 2.2 to 2.5 s, ran their session-start hook, and one of them
  made a folder in the working directory. With `--safe-mode` it took 0.4 s, ran no hook and gave the same 15
  models with the same effort levels (`S\g1.out`, `S\g2.out`).
- **A resumed session with no message** printed nothing for 8 s and stayed alive, then took a message.
- **A reply sent during a turn** was taken as a turn of its own after the first result (`S\g1.out`).

Not read: the page's `web/app.js` and `app.css`, which this phase must not change; `keel-sessions.ps1` beyond its
header and one record's keys, because only the records' `session` and `commands` are used; Anthropic's Agent SDK
source. A phase started by a session with keel's own plugins loaded, and a permission left for ten minutes, are
this phase's own `-Live` rows and are not known yet.
