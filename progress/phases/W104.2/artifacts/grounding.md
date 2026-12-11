# W104.2 grounding

Phase W104.2 of W104 (a read-only local web dashboard): the server, its guard, the menu, the home
list and the fourteenth suite. Taken 2026-12-10 at keel commit `420151d` (`main` on `origin`,
`git ls-remote origin refs/heads/main` printed `420151dc...`), working tree clean before this phase.
Scratch is `%USERPROFILE%\.keel\projects\keel\phases\W104.2\scratch\`.

## The prompt's "What is already true", re-taken

- `status -Report` in keel: exit 0, 601622 bytes, saved as scratch `report-keel.json`. Its top-level
  fields, read by `ConvertFrom-Json`: `report` (Int32), `project`, `root`, `shared` (Boolean),
  `changePath` (String, `...\keel\progress` here), `remote` (`{"asked":false,"read":false}`),
  `actionable` (3 entries: kinds `progress-uncommitted`, `handoff-stale`, `signals-open`, each with
  `kind`, `ids`, `lines`), `next` (`{"kind":"phase","id":"W104.2"}`), `nextLine`, `others`,
  `unowned`, `unfinished` (each with `id`, `ws`, `stage`, `owner`, `next`, `reasons`, `folder`),
  `folders` and `state`. Matches the prompt. The `next:` line is not an actionable entry: it is in
  `nextLine` only.
- `list -Json`: exit 0, 5006 bytes (scratch `list.json`), `{ "projects": [...] }` with `name`, `root`,
  `rootExists`, `shared`, `concluded`, `quarantine`, `delivered`, `phases`. A project whose root is
  missing reads `"quarantine": null`, so the badge must treat null as off. Matches the CHANGELOG
  entry, which also says `phases` is null for a project that shares its progress.
- `plugins/keel-surfaces/.claude-plugin/plugin.json` reads `0.4.0`; the marketplace manifest reads
  `keel-surfaces` `0.4.0` and the marketplace `0.101.0`; `CHANGELOG.md`'s newest heading is
  `## marketplace 0.101.0 - 2026-12-10` (unreleased: `git describe` work is for the plan).
- `git grep -n -i -E 'thirteen|fourteen' -- scripts/check-suite-docs.ps1` (exit 0) printed four
  lines: 13 (`-PushGate every check except the thirteen suites`), 14 (`-Strict every check,
  including the thirteen suites`), 2547 (`# The thirteenth sibling of sections 9, 11, ...`), 2605
  (`# The thirteen suite sections above (...)`) and 2609 (`Ran 'suites: the thirteen suites were
  not run ...`). That is five lines, as the spec records (13, 14, 2547, 2605, 2609).
- The suite sections in `scripts/check-suite-docs.ps1` are 9, 11, 14, 15, 17, 19, 20, 21, 22, 23, 24,
  26 and 28 (the `# --- <n>.` headings, read with `grep -n`); the numbers in use run to 28, so the
  new section is 29. Each runs its suite with `& powershell.exe -NoProfile -ExecutionPolicy Bypass
  -File <suite>` under `-Strict` only and parses `^test-<name>:\s+(\d+)\s+case\(s\),\s+(\d+)\s+failure\(s\)`.
- `msedge.exe`: present at `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe` (the
  W104.0 probe; re-taken by the suite at run time, which refuses to guess a path).
- `.github/workflows/suites.yml`: `runs-on: windows-latest`, `timeout-minutes: 150`, one step
  running `check-suite-docs.ps1 -Strict` under `shell: powershell`.

## New measurements this phase depends on

- **HttpListener on `http://127.0.0.1:<port>/` listens on 127.0.0.1 only.** Scratch `hl-probe.ps1`
  (exit 0): `started: True`, `Get-NetTCPConnection -LocalPort 47833 -State Listen` printed one row,
  `listen: 127.0.0.1:47833 pid=4`, `count: 1`; `netsh http show iplisten` printed an empty list.
  The owning process is 4 (System, HTTP.sys), so a check of "who listens" cannot name the server's
  own process id; the server is stopped by its own `powershell.exe` process, which releases the
  registration.
- **Issue 48 (the copy's own description, read with `gh issue view 48`, scratch `issue48.md`):** the
  key is 64 hex, carried in the fragment as `#k=...`, kept by the page and removed from the address
  bar, never served, printed only with `-NoBrowser`; the guard on every POST is the server's own
  Origin (`http://127.0.0.1:<port>` or `http://localhost:<port>`), "the key in a token header" and
  `Content-Type: application/json`, else 403; a body over its route's cap is 413 (4 KiB for the small
  routes); any other POST target and any method but GET and HEAD is 405; no CORS header. Lessons:
  HttpListener and `HttpWebRequest`, never a raw socket (antivirus blocked one); drive a tab opened
  with `PUT /json/new`, not the first; stop the server by its process.
- **The remote kinds.** In the wrapper the lines that exist only under a remote reading are printed
  with kinds `unpushed-reading` (`Write-UnpushedCommitsLine`, which returns early under `-Report`
  without `-Remote`), `remote-not-pulled`, `remote-behind` and `remote-not-checked`
  (`Write-SpRemoteLines`, which stands in an empty reading under `-Report` without `-Remote`).
  `progress-uncommitted` and `progress-uncommitted-unchecked` are local (`git status --porcelain
  ... -- progress`) and are in every report.
- **The remote reading fetches nothing.** `Get-UnpushedReading`'s native calls are `rev-parse`,
  `config --get remote.origin.url`, `ls-remote origin <ref>` and `rev-list --count` (read with
  `awk` over the function); no `fetch`.
- **The wrapper's `git status` calls carry no `--no-optional-locks`** (`grep` for `optional-locks`
  and `GIT_OPTIONAL_LOCKS` in the wrapper: 0 lines, while the same grep finds the two `'status',
  '--porcelain'` calls). `git status` may refresh `.git/index` as it reads, which would be a write
  in a fixture the server only reads; the plan answers it.
- **Stages.** `$Stages` in the wrapper: `planned, grounding, investigating, planning, implementing,
  verifying, awaiting-human, enacting, recording, delivered, waiting, escalated, abandoned`; a phase
  "at the human gate" is stage `awaiting-human`.
- **Change detection cost on keel.** Enumerating every entry under keel's `progress\` and taking the
  largest `LastWriteTimeUtc`: 767 entries, 90.8 ms a scan (five scans averaged). `find progress |
  wc -l` printed 768 (the folder itself plus its 767 entries), so the two instruments agree.
- **Fixture verbs exist and are used by the suites:** `init-project`, `share-progress`, `join`,
  `conclude-project` (named in `status`'s help and in `test-ordered-plan.ps1`), `add-phase -Due`,
  `note-friction`, `set-stage`. `scripts/test-items.ps1` holds the isolation pattern (scratch
  `USERPROFILE` under the temp folder refused if it resolves elsewhere, `GIT_*` cleared,
  `GIT_CONFIG_GLOBAL` and `GIT_CONFIG_NOSYSTEM`, a fake `gh.cmd` first on `PATH`, the module-cache
  warm-up, the summary line).

Measured: the commands above, each with its exit code and output as quoted: `status -Report` and
`list -Json` in keel, both manifests, the CHANGELOG head, the `thirteen|fourteen` grep, the suite
section headings, the workflow file, the HttpListener probe, issue 48, the wrapper's remote and git
status call sites, its stage list, a write-time scan of keel's `progress\`.

Not read: whether GitHub's `windows-latest` image carries Edge at the same path (learned only from
the post-enact run, as W104.2-C10 declares); the 13 existing suites' rows (none is changed); the
other projects on this machine beyond `list -Json` (the dashboard reads them only through the
wrapper, and their names stay out of this record); the wrapper's `status` arm line by line beyond
the call sites above (W104.1 delivered and verified it; a defect found in it is handed back, not
repaired here).
