# W104.2 investigation

The facts the plan needs that grounding did not settle, each measured. Scratch is
`%USERPROFILE%\.keel\projects\keel\phases\W104.2\scratch\`. No advisor was dispatched: every
question was answerable by one probe in this session, each named below with its output file.

## 1. Does reading a project through the state tool write anything?

Probe `probe-writes.ps1` (output `probe-writes-out.txt`, exit 0), in a scratch `USERPROFILE` under
the temp folder: a one-person git project with a local bare `origin` and one commit not pushed, and a
shared project with one uncommitted progress file (a `note-friction`). Before each call a tracked
file's write time was moved back so `git status` had a stat to refresh. Each `status -Path <p>
-Report` and `-Report -Remote` was bracketed by a snapshot (length and write time of every file under
the scratch home and both project folders):

```
locks-default p1 remote=False: exit 0, 0 change(s):
locks-default p1 remote=True: exit 0, 0 change(s):
locks-default p2 remote=False: exit 0, 1 change(s): CHANGED ...\p2\.git\index
locks-default p2 remote=True: exit 0, 0 change(s):
locks-off p1 remote=False: exit 0, 0 change(s):
locks-off p1 remote=True: exit 0, 0 change(s):
locks-off p2 remote=False: exit 0, 0 change(s):
locks-off p2 remote=True: exit 0, 0 change(s):
```

So the report itself writes nothing in the state home, but in a shared project its `git status
--porcelain -- progress` call refreshes `.git\index` when a stat is stale. With `GIT_OPTIONAL_LOCKS=0`
in the environment (git's documented switch for exactly this) the same call wrote nothing. **The
server sets `GIT_OPTIONAL_LOCKS=0` for every state-tool process it starts**, which keeps "the server
writes nothing" (W104.2-C12) true without changing the state tool. The suite must not set it for the
server, or C12 could not fail on a server that forgot it.

Positive control: the `locks-default p2 remote=False` row found the index change, so the snapshot
instrument sees a write a report causes; with it broken (a snapshot of the wrong folder) every row
would read 0 changes, the locks-default row included.

## 2. What the remote reading prints, and when

- In the probe, `-Report -Remote` on the project with an `origin` printed kind `unpushed-reading` and
  `remote` `{"asked":true,"read":false}`: the scratch run had `KEEL_OUTWARD=block`, so the outward
  guard declined the `ls-remote` and printed its own line, with the same kind (the wrapper's
  `Write-UnpushedCommitsLine` and the guard branch in `Get-UnpushedReading`, read with `sed`). A
  suite row that wants the real not-pushed line must lift `KEEL_OUTWARD` for the server, and
  `CONTRIBUTING.md` ("Allow an outward call in a test only after checking its destination resolves
  inside the scratch home") requires the row to check first that the `origin` URL is a folder inside
  the scratch root.
- The kinds that appear only with `-Remote` are `unpushed-reading`, `remote-not-pulled`,
  `remote-behind` and `remote-not-checked` (grounding). `progress-uncommitted` is in every report, so
  a commit with `git` (no progress write) changes no write time the server watches, and only the next
  remote reading, which is a whole fresh report, drops the warning: within 70 s by the once-a-minute
  rule, which is what W104.2-C8 asks.
- `list -Json` on the probe's two projects: the shared one reads `"delivered": null, "phases": null`;
  `quarantine` false for both.

Positive control: the same `-Remote` call printed the `unpushed-reading` entry, so the kind filter
the server uses has a line to find; a filter on a misspelt kind would keep nothing and the C8 row
fails on the missing not-pushed line.

## 3. Reading the state tool's output text

The report is written with `Write-Output` (the wrapper's report builder, read with `sed`), so a
child `powershell.exe` with redirected output encodes it with `[Console]::OutputEncoding`, code page
437 on this machine (the wrapper's own comment at its `Invoke-Native` says so). A non-ASCII title
would reach a reader mangled. **The server starts each state-tool process with a small encoded
command that sets `[Console]::OutputEncoding` to UTF-8 without a BOM and then calls the tool, and
reads the output as UTF-8.** A suite row puts a non-ASCII letter (built at run time, since the suite
file is ASCII) in a fixture's title and checks the page shows it.

Positive control: unmeasured here; the suite row is its control, and it fails if the encoding step
is removed (the letter arrives as a different character). The plan's mutation pass runs that.

## 4. Where the server finds the state tool

`keel-project-context/SKILL.md` ("Rebuilding the index"): keel's plugins can be installed as separate
copies, each in a folder of its own, and "a skill's text can carry the path of its own plugin and of
no other"; the installed cache on this machine holds `keel-workflow\<version>\` and
`keel-surfaces\<version>\` side by side (`ls ~/.claude/plugins/cache/keel/*`). So a path built from
the dashboard's own location to `keel-state.ps1` exists in a clone (`plugins\keel-surfaces\...` beside
`plugins\keel-workflow\...`) and not in an installed copy. **The server takes `-StateTool <path>`;
without it, it uses the clone layout's sibling path only if that file exists, and otherwise refuses,
naming `-StateTool`.** `SKILL.md` tells a session to pass the path of `keel-state.ps1` it already
uses, which `keel-orchestrator` gives. This keeps one home for that path and never guesses one.

Positive control: `Test-Path` on the sibling path from this repo's layout is True
(`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1` exists, read by the status
call above); from the installed layout, `cache/keel/keel-surfaces/<v>/...` four levels up plus the
sibling path names a folder `ls` shows does not exist.

## 5. The browser and the listener

- HttpListener on `http://127.0.0.1:<port>/` listens on 127.0.0.1 only, owned by process 4
  (grounding). The server is stopped by its own process (issue text's lesson), which a suite row
  does and then checks nothing listens on the port.
- Headless Edge over the DevTools protocol with `ClientWebSocket`, a scratch profile and a tab from
  `PUT /json/new`: the W104.0 probe (`%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\edge-probe.ps1`)
  is the pattern; it evaluated `1+2` and stopped 15 Edge processes by the profile path.
- Whether Edge keeps an HTTP-cache copy of a `no-store` response, and where: unmeasured until the
  suite runs; W104.2-C6 measures it with a control (a marker in the static script, served with
  `Cache-Control: no-cache`, which a browser stores and revalidates). If the control finds nothing,
  the instrument is wrong and the row fails rather than reading clean.

## 6. Fixture verbs

`set-stage` accepts any stage but `waiting` and refuses moving a delivered phase back (its arm, read
with `sed`), so a row can put a phase at `awaiting-human` with one write; `conclude-project` needs
only `-Detail`, and a concluded project's report opens with a `concluded` entry
(`test-ordered-plan.ps1`, its conclude rows); `add-phase -Due 2020-01-01` and `set-waiting -ReviewOn`
in the past give `overdue` and `chase` entries, the CHASE line carrying the `-WaitingOn` text, so a
marker in it reaches an actionable line (the `Say -Act -Kind chase` line in the wrapper).

## Questions resolved without asking (logged with open-question)

1. The "token header" on a POST is the key header itself: issue text, "the key in a token header".
2. The `.git\index` refresh: `GIT_OPTIONAL_LOCKS=0` for the server's children (section 1).
3. Output encoding: the children set UTF-8 output (section 3).
4. The state tool's path: `-StateTool`, else the clone sibling if it exists, else refuse (section 4).
5. The menu's count is the number of entries the home list shows for that project: the report's
   actionable entries, with the remote entries kept from the last remote reading (D11). For a project
   with no `origin` it equals `status -Report`'s count, which is what W104.2-C5 compares.
6. What the page shows from the stored state: the project's title in the menu (`state.title`), and
   for each phase at `awaiting-human` its id, its workstream's title and its scope in the home list.
   That is where W104.2-C13's marker in a workstream title is shown.
7. The static script and style are served with `Cache-Control: no-cache` (stored, revalidated), every
   other response with `no-store`: D12 exempts the static files, and the C6 control needs one stored.
8. The calls are counted by a stand-in state tool the suite passes as `-StateTool`: it appends one
   line per call to a log in the scratch root and forwards to the real tool. The server keeps no log.
9. The first reading of each project at start is the remote one (a whole report), then once a
   minute and on the button; local readings on change between them.

Positive control: each section above names the query or probe that would have found the opposite
and what it printed.
