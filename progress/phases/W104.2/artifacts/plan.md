# W104.2 plan - the server, its guard, the menu, the home list and the suite

Phase W104.2 of W104 (a read-only local web dashboard). The spec is
`plan/workstreams/W104_read-only-local-web-dashboard.md`, section 5, phase W104.2; its checks
W104.2-C1 to W104.2-C13 are the checks, and this plan answers each. Facts it rests on are in
`grounding.md` and `investigation.md` beside it.

## Changes

New files (all under `plugins/keel-surfaces/skills/keel-dashboard/` unless named):

1. `SKILL.md` - frontmatter `name: keel-dashboard` and a short description that names the operator's
   own words for it ("open the dashboard", "show keel in the browser") and says it is read-only. Body:
   what the page shows; the command that starts it, with `-StateTool` (the path of `keel-state.ps1`
   the session already uses, as `keel-orchestrator` gives it) and `-NoBrowser` for a session that
   needs the URL; that the first line printed names the URL (with its key only under `-NoBrowser`)
   and the process id; how to stop it (`Stop-Process -Id <id>`, and how to find the id by command line
   if the line was lost); that it writes nothing and never starts a session.
2. `wrappers/keel-dashboard.ps1` - the server, Windows PowerShell 5.1, ASCII, no record id in it.
   - `param([int]$Port = 47800, [switch]$NoBrowser, [string]$StateTool = '')`. Without `-StateTool`
     it uses the clone layout's sibling `..\..\..\..\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1`
     only if that file exists, else exits 2 naming `-StateTool` (investigation section 4).
   - One `System.Net.HttpListener` with the single prefix `http://127.0.0.1:<port>/` (grounding: it
     listens on 127.0.0.1 only). A start failure exits 3 with the reason (port in use).
   - A 64-hex key from `RNGCryptoServiceProvider` at each start. It prints one line: with
     `-NoBrowser`, `keel-dashboard: open http://127.0.0.1:<port>/#k=<key> (process <pid>; stop that
     process to stop the server)`; otherwise it opens that URL with `Start-Process` and prints the URL
     without the key. Written with `[Console]::Out.WriteLine` and flushed.
   - Routes. Static: `GET`/`HEAD` `/` and `/index.html` (`text/html`, `Cache-Control: no-store`, a
     `Content-Security-Policy` allowing only same-origin script, style and fetch), `/app.js` and
     `/app.css` (`Cache-Control: no-cache`, stored and revalidated), served from a fixed list of three
     files read from `web\`, never from a path built from the request. API: `GET /api/overview` and
     `POST /api/refresh`. Any other path is 404 with `no-store`.
   - The guard, in this order: a method other than GET, HEAD or POST is 405; a POST to any path but
     `/api/refresh` is 405; every `/api/` request without the key in the `X-Keel-Key` header (compared
     in fixed time) is 403, and a key anywhere else (the query string) is never read; a POST whose
     `Origin` is not `http://127.0.0.1:<port>` exactly, or whose `Content-Type` is not
     `application/json` (a `; charset=` suffix allowed), is 403; a POST body declared or read over 4096
     bytes is 413 (it reads at most 4097 bytes); a body that is not a JSON object is 400. No response
     carries any `Access-Control-*` header. Every response carries `X-Content-Type-Options: nosniff`
     and `Referrer-Policy: no-referrer`; every one but the two static files carries
     `Cache-Control: no-store`.
   - One thread. The loop waits up to 200 ms for a request (`GetContextAsync`), answers it from
     memory, then ticks: every 2 s, for each project with a known change path, takes the largest
     `LastWriteTimeUtc` of that path and everything under it (the state file of a one-person project,
     the progress folder of a shared one, as the report names it) and queues a local reading when it
     moved since the last reading began; queues a remote reading for a project whose last one began
     60 s ago; starts queued readings (at most two state-tool processes at once, at most one per
     project); collects finished ones. A reading that runs over 120 s is stopped and reported as an
     error on that project.
   - Readings. `list -Json` at start, every 60 s and on the button. Each project whose root exists:
     first `status -Path <root> -Report -Remote`, then `status -Path <root> -Report` on change, the
     remote reading again once a minute and on the button. A remote reading replaces every entry of
     the project and keeps its entries of the four kinds only a remote reading prints
     (`unpushed-reading`, `remote-not-pulled`, `remote-behind`, `remote-not-checked`, a coupling to
     the state tool's kind names declared in a comment and held by the W104.2-C8 row) with the time it
     was read; a local reading replaces every other entry and leaves those. A project whose root is
     missing is never read. Each state-tool process is `powershell.exe -NoProfile -ExecutionPolicy
     Bypass -EncodedCommand <b64>`, where the command sets `[Console]::OutputEncoding` to UTF-8 with no
     BOM and calls the tool as `& '<tool>' <verb> -Path '<root>' -Report [-Remote]`: the verb and the
     parameter names are bare tokens the server writes itself, never taken from a request, and only
     values are single-quoted with any `'` doubled, because a quoted `'-Path'` binds as a positional
     value and the wrapper refuses it (plan review round 1, measured); its output is
     read as UTF-8; the server's own environment has `GIT_OPTIONAL_LOCKS=0`, which every child inherits
     (investigation section 1).
   - `GET /api/overview` returns `{ "projects": [...] }`, each with `name`, `title` (the stored
     state's `title`), `rootExists`, `shared`, `concluded`, `quarantine` (a null read as false),
     `updated` (the stored state's `updated`), `entries` (each `kind`, `lines`, `ids`, `remote`,
     `readAt`), `human` (each phase at `awaiting-human`: `id`, its workstream's `title`, its `scope`),
     `count` (the number of entries), `localReadAt`, `remoteReadAt`, `reading` and `error`. Built with
     `ConvertTo-Json -InputObject` over `@()` arrays so a one-element list stays a list.
   - `POST /api/refresh` with `{}` queues a remote reading of every project whose root exists and a
     `list -Json`, at once (after a reading already running for that project), and answers
     `{"queued": <n>}`.
   - The server reads nothing but the state tool's output, the change paths' write times and its own
     three `web\` files. It writes no file. Stopped by stopping its process.
3. `web/index.html` - a shell with a header (title, the refresh button `#refresh`, a status line), a
   `<nav id="menu">` and a `<main>`; one `<script src="app.js">` and one stylesheet, no inline script.
4. `web/app.js` - plain JavaScript, no library. On load it takes the key from `#k=` in the address,
   keeps it in `sessionStorage` (so a reload still works) and removes it from the address bar with
   `history.replaceState`. Every 2 s it fetches `/api/overview` with the key in `X-Keel-Key`. It
   builds the menu (one row per project: name, title, an `open`/`concluded` mark, `[PATH MISSING]`, a
   `quarantine` badge when on, the count, and the read times) and the home list (`ul#home-list`,
   created by the script: each project's entries, each entry's lines joined by a newline and shown
   pre-wrapped, a remote entry with "read at <time>", then each phase at the human gate as "<id> is
   at the human gate - <workstream title>: <scope>"). Every text goes in with `textContent` or
   `document.createTextNode`; no `innerHTML`, `outerHTML`, `insertAdjacentHTML` or `document.write`
   anywhere. Rows carry `data-` attributes the suite reads (`data-project`, `data-kind`,
   `data-remote`, `data-count`, `data-updated`). The refresh button POSTs `{}` to `/api/refresh` with
   `Content-Type: application/json` and the key header (the browser adds `Origin`). A comment holds a
   fixed marker string that the API never serves, for the W104.2-C6 control.
5. `web/app.css` - layout and the marks; no external font or image.
6. `scripts/test-dashboard.ps1` - the fourteenth suite (below), ASCII, in the isolation shape of
   `scripts/test-items.ps1`, summary line `test-dashboard: <n> case(s), <n> failure(s).`

Changed files:

7. `scripts/check-suite-docs.ps1` - a new section 29, "the dashboard still behaves: run its committed
   suite", the fourteenth sibling of the suite sections, the same shape as section 28 (missing file a
   problem, exit code decides, summary parsed or a problem, a `Ran` line `dashboard suite: ...`),
   under `-Strict` only, placed after section 28. The four counts become "fourteen": lines 13 and 14
   of the help, the comment above the `-PushGate` line ("The fourteen suite sections above (9, 11, 14,
   15, 17, 19, 20, 21, 22, 23, 24, 26, 28 and 29)") and the `Ran` text. Section 28's "The thirteenth
   sibling" stays.
8. `plugins/keel-surfaces/.claude-plugin/plugin.json` - version 0.5.0; the description gains "and a
   read-only local dashboard".
9. `.claude-plugin/marketplace.json` - `keel-surfaces` version 0.5.0 and the same description words;
   the marketplace stays 0.101.0 (unreleased, so folded: `CONTRIBUTING.md` "Fold, don't stack";
   `v0.100.0` is the last tag and holds `keel-surfaces` 0.4.0, so this bump is owed once).
10. `CHANGELOG.md` - a bullet in `## marketplace 0.101.0 - 2026-12-10` for `keel-surfaces` 0.5.0: what
    the dashboard shows, how it reads (the state tool only, on change, the remote reading once a minute
    and on the button), the guard, that it writes nothing, and the suite; no figure the release does
    not need.
11. `README.md` and `ARCHITECTURE.html` - regenerated with `scripts/gen-suite-docs.ps1 -Write` (the
    skills column gains `keel-dashboard`, the version 0.5.0).

Not changed: `.gitattributes` (D6), `.github/workflows/suites.yml` (changed only if the GitHub run
shows the runner lacks Edge, by the repair phase D9 provides for), the state tool (out of scope).

## The suite, `scripts/test-dashboard.ps1`

Isolation as `test-items.ps1`: a scratch root under the temp folder, refused if it resolves elsewhere;
`USERPROFILE` at a scratch home inside it; every `GIT_*` cleared, `GIT_CONFIG_GLOBAL` and
`GIT_CONFIG_NOSYSTEM` set, `HOME` at scratch; a fake `gh.cmd` first on `PATH` that logs and exits 7;
`KEEL_OUTWARD=block` for fixture building; the module analysis cache pointed into the scratch root (not
the home) and warmed once. The server is started as its own `powershell.exe` with redirected output,
`-NoBrowser` and `-StateTool <stand-in>`, and stopped by its process id. The stand-in is a `.ps1` the
suite writes in the scratch root: it appends one line per call (time, arguments) to a log there and
calls the real wrapper in its own process (`& <wrapper> @args`, so the console encoding the server's
child set is the one the wrapper writes with, and the TEXT row tests the server, not the stand-in),
printing nothing of its own and passing the wrapper's exit code. Edge is found at `${env:ProgramFiles(x86)}` or
`$env:ProgramFiles` `\Microsoft\Edge\Application\msedge.exe`; if absent the suite fails a harness row
(never skips). Edge runs `--headless=new` with a scratch profile and a debugging port; the page is
opened in a tab made with `PUT /json/new` and driven with `Runtime.evaluate` over `ClientWebSocket`;
Edge is stopped by every process holding the profile path. HTTP from the suite uses `HttpWebRequest`.
Ports are taken from 47900 to 47999, the first with no listener.

Fixtures, under the scratch root:
- **F1 one-person** (no git): title holding the marker `<b id="dashprobe">x</b>` and an API marker
  built at run time; workstream W1 titled with the marker; W1.1 at `awaiting-human` (`set-stage`);
  W1.2 waiting with a past review date and `-WaitingOn` holding the marker (a CHASE entry); W1.3
  planned (the C7 target).
- **F2 shared** (git, `share-progress`, committed), then one `note-friction` left uncommitted (a
  `progress-uncommitted` entry).
- **F3 concluded** (`conclude-project`), its title holding a non-ASCII letter built at run time.
- **F4 quarantined** (`init-project -Quarantine`), W1.1 with no due date (the C5 control target).
- **F5 path missing**: registered, then its folder deleted.
- **F6 not pushed** (git, a bare `origin` inside the scratch root, one commit pushed, one not).

Rows, named HARNESS- (pass on any code), `<check>-case-` (must fail without the feature) and
`<check>-control-` (may pass on the old code); each failing row prints what it saw:

- HARNESS: scratch home, fake `gh` first on `PATH`, Edge found, each fixture's `status -Report` exits
  0, the stand-in logs a direct call and forwards its exit code, every `origin` URL is a folder inside
  the scratch root (before `KEEL_OUTWARD` is lifted for the page run).
- **C2**: listening only on 127.0.0.1 (`Get-NetTCPConnection -LocalPort <p> -State Listen`, every
  local address 127.0.0.1, at least one row); `GET /api/overview` with no key 403, a wrong key 403,
  the right key in the query string 403, control the right key in the header 200; two starts print
  two URLs, each with `#k=` and 64 hex and no `?`, and the keys differ; after `Stop-Process` nothing
  listens on the port.
- **C3**, on the guard server (its own instance, stopped before the page run starts, so none of its
  POSTs reaches C8's window): control POST `/api/refresh` with key, `Origin` and `application/json`, body `{}`, 200; the
  same without the key header 403, with `Origin: http://evil.example` 403, with `text/plain` 403;
  a 4097-byte body 413 against a 4096-byte body (padded JSON) 200; `PUT` and `DELETE` 405 against
  `GET` 200; no response the suite received carries `Access-Control-Allow-Origin`, with the control
  that every one of them carries the `X-Content-Type-Options` header (so headers were read).
- **C6, headers**: `/`, `/index.html` and every API response carry `Cache-Control: no-store`;
  control: `/app.js` carries `no-cache` and not `no-store`.
- **C5**: the page shows each fixture in the menu with the right open or concluded mark, path-missing
  mark and quarantine badge, and a count equal to `status -Report`'s actionable count for F1 to F4
  (each read by the suite, and none holding a remote kind); the home list's texts equal, as a set
  with repeats, the union of every fixture's report entries (F6's from `status -Report -Remote`) plus
  one line per phase at `awaiting-human`. Control: `revise-phase -Due 2020-01-01` on F4's W1.1 gives
  F4 one more home line and a count one higher.
- **C13**: the marker shows as literal text in the menu (F1's title) and the home list (the CHASE
  entry and W1.1's workstream title); `document.querySelector('#dashprobe')` is null; control:
  `document.querySelector('#home-list')`, which the script creates, is not null.
- **TEXT**: F3's title shows its non-ASCII letter (a case: it fails if the children do not print
  UTF-8).
- **C7**: right after a remote reading of F1 lands in the log, 10 s with no write leave F1's local
  call count unchanged (control); then `set-stage -Phase W1.3 -Stage awaiting-human` on F1 shows on
  the page (a new human-gate line) within 10 s, the time printed, and F1's local call count rises by
  exactly one by 6 s after the page shows it.
- **C8**: from the page opening, over at least 130 s, each read project's `-Remote` call count is 2 or
  3 (zero fails; the page server receives no POST in that window); the click on `#refresh` is made
  only once every read project's latest remote reading began less than 30 s earlier (read from the
  log), so no automatic reading is due within the next 30 s, and it raises each count by exactly one
  within 15 s (control: the count before the click). F6's home list shows its not-pushed line with a read time; after a
  `note-friction` on F6 is picked up (F6's local count rises and the page's `localReadAt` is later than
  `remoteReadAt`) the line is still shown. F2's `progress-uncommitted` line is shown (control), the row
  commits the progress file with `git add`/`git commit`, and the line leaves the page within 70 s.
- **C6, cache**: after Edge is stopped, the API marker is found in no file under the profile's
  `Default\Cache` folder, and the static marker from `app.js` is found in at least one (the control);
  both counts printed.
- **C12**: snapshots (path, length, write time, SHA-256) of the scratch home and every fixture folder
  (the bare `origin` included) are taken before the server starts, around each of the row's own acts
  (wrapper writes, `git` commands, the suite's own `status` reads, which are made inside an act), and
  after the server stops; every window between acts is empty. One act, after the C8 commit, moves a
  tracked file of F2 (`keel.json`) a few minutes back in write time, as the probe did, so the next
  `git status` has a stale stat to refresh; the window after it lasts until the log shows a reading
  of F2 that began after the act. Without that act `git status` has nothing to refresh, and the
  `GIT_OPTIONAL_LOCKS` mutation could not fail C12 (plan review round 1). Control: a file the row writes into
  the scratch home inside a marked window is found in that window.

The suite's own state-tool reads are run inside act windows so a `.git\index` refresh they cause is
attributed to the row; the suite never sets `GIT_OPTIONAL_LOCKS` for the server, so C12 fails on a
server that does not set it (the mutation pass below shows it).

**Mutation pass** (each reverted after; the result is recorded in the delivery record): drop the key
check (C2 cases fail); drop the Origin check (C3 foreign-origin fails); set `no-store` on `app.js` (C6
control fails); render with `innerHTML` (C13 case fails); drop `GIT_OPTIONAL_LOCKS` (C12 case
fails); drop the kept remote entries (C8 kept-line case fails); drop the UTF-8 step (TEXT fails).

## How each check is answered

| Check | Answered by |
|---|---|
| W104.2-C1 | `git add -N` on every new file before the patch is taken and before verify, so `git ls-files plugins/keel-surfaces/skills/keel-dashboard` lists them at verify and the gate-4 patch (`git diff`) carries them; the listing again after the commit; the parse check under `powershell.exe` 5.1; section 4's ASCII rule in `-Strict` |
| W104.2-C2 | the C2 rows |
| W104.2-C3 | the C3 rows |
| W104.2-C4 | the verifier's search of `keel-dashboard.ps1` and `web\` for the six terms, and the same over the wrapper as the control; the server holds no `state.json`, `phase.json`, `run.json`, `gates` or `progress\phases` string and names `quarantine` only as the badge field; the phase states the per-file counts of both runs (each dashboard file and the wrapper) in the delivery record |
| W104.2-C5 | the C5 rows |
| W104.2-C6 | the C6 header and cache rows; both counts in the delivery record |
| W104.2-C7 | the C7 rows, the time printed; keel's figure taken once by hand: the server on this machine's real home with `-NoBrowser` and a small poller of `/api/overview` reading keel's `updated`, around a real gate write of this phase; both in the delivery record |
| W104.2-C8 | the C8 rows |
| W104.2-C9 | the verifier runs the commands `SKILL.md` gives |
| W104.2-C10 | `scripts/check-suite-docs.ps1 -Strict` locally (run in the background, about an hour plus this suite); the `thirteen\|fourteen` grep quoted whole; GitHub's run after the push (post-enact) |
| W104.2-C11 | the CHANGELOG entry, both manifests, `gen-suite-docs.ps1` exit 0 |
| W104.2-C12 | the C12 rows |
| W104.2-C13 | the C13 rows; the verifier's search of `web\` for the four sinks, 0 hits expected |

## Decisions made here (technical, within the spec)

- Only `http://127.0.0.1:<port>` is an accepted `Origin`: the listener answers on 127.0.0.1 alone,
  so a page served from `localhost` cannot exist and allowing its origin would allow nothing. (The
  copy also allowed `localhost`; it listened the same way.)
- The menu's count excludes the human-gate lines, so it equals the report's actionable count.
- `/api/overview` carries entries, not the stored state, so a poll every 2 s moves a few kilobytes,
  not the 600 KB report keel's state makes.

## The charter's eleven questions

1. **A new thing?** Yes: a skill, a server script, a page and a suite. The epic's decision (a third
   skill in keel-surfaces) is the operator's; nothing existing serves a page or speaks HTTP, and the
   server adds no rule of its own about what needs the operator.
2. **A duplicated fact?** One coupling: the server names the four kinds only a remote reading prints,
   to keep those lines between remote readings. It is declared in a comment and held by the C8 row (a
   renamed kind would drop the kept line and fail it). Everything shown is the state tool's.
3. **Fast knowledge cached in a file?** No. The server keeps its readings in memory and writes nothing.
4. **A rule enforced only by prose?** No new rule. `SKILL.md`'s "stop it by its process" is how to
   stop it, not a rule; the guard is code, held by suite rows.
5. **Enforcement escalated?** No.
6. **A plugin hook?** No.
7. **A stage without its gates?** No: the page reads; it starts nothing and writes nothing.
8. **An unmeasured claim about live state?** The page shows each project's readings with the time
   they were read; the remote lines show when they were read.
9. **A tightened contract?** No: a new skill, `keel-surfaces` minor (0.5.0); no existing contract moves.
10. **One project's signal acted on for all?** No: the epic was planned from the operator's own
    decisions.
11. **A known solved problem?** Yes: a local web tool serving on loopback with a per-start token,
    as notebook servers do. Keel takes that pattern and keeps the token out of the query string (the
    fragment never reaches the server or its logs), checks `Origin` and the content type on every
    POST, and sends no CORS header.

## Order of work

Write the server and page; run them by hand against the scratch fixtures; write the suite and run it
until it passes; the mutation pass; the CHANGELOG, manifests and regeneration; section 29 and the
counts; `git add -N` on every new file; `check-suite-docs.ps1 -Strict` in the background; take the
patch with `git diff`; the keel timing by hand
around the implement gate's write.

## Plan review, round 1

A fresh reviewer returned 6 findings (1 in a measured fact). Each is resolved above:

1. defect, measured: single-quoted parameter names (`'-Path'`) bind as positional values and the
   wrapper refuses them. Re-taken here: `& '<wrapper>' 'goal-coverage' '-Path' '<keel>'` printed "A
   positional parameter cannot be found that accepts argument '-Path'." The server now writes the
   verb and parameter names as bare tokens and quotes only values (Changes, item 2, Readings).
2. defect: new files are untracked at verify and absent from a `git diff` patch. `git add -N` on
   every new file before the patch and verify (check table, C1; Order of work).
3. gap: without a stale stat `git status` writes nothing either way, so the `GIT_OPTIONAL_LOCKS`
   mutation could not fail C12. A back-dating act on F2 and a window lasting until F2 is read again
   (the suite, C12).
4. defect: the button click was untimed against the minute timer, and C3's POSTs could fall in
   C8's window. C3 runs on its own server instance; the click waits until every project's latest
   remote reading began under 30 s earlier (the suite, C3 and C8).
5. gap: how the stand-in calls the wrapper. In its own process, so the TEXT row tests the server's
   encoding step (the suite, the stand-in).
6. gap: C4's per-file counts of both runs were not to be recorded. They go in the delivery record
   (check table, C4).
