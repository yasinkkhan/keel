# W104.0 - grounding

Planning W104, "A read-only local web dashboard of every project's plan and what needs attention,
read through the state tool". No phase prompt: the brief is the epic `plan/epics/E4_local-web-dashboard.md`
(decisions D1 to D11, its open questions for W104) and W103.1's
`progress/phases/W103.1/artifacts/investigation.md`. Paths under the user folder are written from
`%USERPROFILE%`. "Wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`
(10557 lines by `wc -l`). Project names other than keel are withheld: several are on this machine's
private-names list, so other projects are numbered in the order the probe found them.

Measured: 2026-12-09, at keel commit `9410ff1` (`main`, equal to `origin/main` by `git ls-remote`).

- `keel-state.ps1 status` (exit 0): next `W104.0 [plan]`, no brief line; W105 and W106 wait on W104,
  W107 on W106, W95 on W94; the handoff named is this session's own, written after closing W103; "12
  open signal(s) ... all pushed" before S0217 and S0218 were filed and pushed this session (issues 51
  and 52, `signals-push -Id <id> -Apply`, each exit 0).
- `keel-state.ps1 order` (exit 0): #1 W104, #2 W105, #3 W106, #4 W107 (all E4), #5 W94, #6 W95, #7
  W100. `tree`: W104 under E4 claiming G1 and G7, holding only W104.0, owner Yasin Khan (p-3f0f), the
  one person registered; every open phase has that owner. `goal-coverage`: G1 "CLAIMED by 4: W104,
  W105, W106, W107", G7 "CLAIMED by 5: W92, W94, W99, W104, W106".
- `keel-state.ps1 list` (exit 0): 11 projects, 5 `[PATH MISSING]`; keel's row reads "shared: its
  progress is in its repo". `list -Json` (exit 0) prints the same text table: `list` has no data form.
- Scratch probe `%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\ground-probe.ps1`, under
  `powershell.exe` 5.1.26100.10248, output `ground-out.txt` beside it. For each of the 6 folders under
  `%USERPROFILE%\Projects` holding a `keel.json`: `status -Json` exit 0 every time, project1 2113
  lines, 17 phases, 0.98 s; project2 16691 lines, 126 phases, 1.18 s; keel 5915 lines, 34 phases,
  4.33 s; project4 2711 lines, 26 phases, 1.00 s; project5 48 lines, 0 phases, 0.90 s; project6 990
  lines, 7 phases, 0.95 s. `status -Actionable`, exit 0 each: 5, 3, 4, 3, 3 and 3 lines in 1.83,
  2.43, 9.59, 2.08, 1.12 and 3.28 s. The keel figure for `status -Json` was 4.95 s and 30 phases at
  W103.1; the population has grown by four phases since.
- Same probe: not an administrator (`IsInRole(Administrator)` False); `System.Net.HttpListener` with
  prefix `http://127.0.0.1:47811/` started and answered a `WebClient` request with `pong`, and so did
  `http://localhost:47812/`. So a non-admin 5.1 process can serve on the loopback address with no
  URL reservation.
- Same probe: `msedge.exe` exists under `C:\Program Files (x86)\Microsoft\Edge\Application\` and not
  under `C:\Program Files\`; `System.Net.WebSockets.ClientWebSocket` constructs in 5.1; .NET
  Framework release key 534296.
- Wrapper, `status` arm (`'status' {` at line 6517): `if ($Json) { $state | ConvertTo-Json -Depth 14;
  exit 0 }` at line 6549, before every computed line, so `-Json` prints the stored state and none of
  what `status` works out (next, holds, warnings). `-Actionable` sets `$script:SayActOnly`, and `Say`
  (line 309) prints only lines passed `-Act`: `grep -o -E 'Say -Act' | wc -l` gives 55 sites. `resolve
  -Json` (line 6322) prints `{slug, root}` compressed.
- The verb list printed with no arguments: `grep -i json` over it, 0 lines (S0218, issue 52).
- Plugins: `plugins/keel-surfaces/` holds `.claude-plugin/plugin.json` (version 0.4.0) and two skills,
  `keel-documents` and `keel-tracker`, no scripts and no web files. `keel-workflow` 0.92.0 in its
  `plugin.json` and in `.claude-plugin/marketplace.json`; marketplace 0.100.0; `CHANGELOG.md`
  newest heading `## marketplace 0.100.0 - 2026-12-09`.
- `.gitattributes`: `*.ps1 text eol=crlf`, `*.html text eol=lf`; `git check-attr eol -- x.js x.css`
  prints `unspecified` for both, `x.html` `lf` (the control).
- Suites: `ls scripts/test-*.ps1 | wc -l` gives 13; none named for a browser or a listener.

Not read:

- The wrapper's status arm line by line, and how each of the 55 `Say -Act` sites and each hold
  decides its text: that is what the investigation asks an advisor, since W104.1's design rests on it.
- Claude Code transcripts and the session flags: W105 and W106 read them; the read-only page needs
  none of it.
- The two project folders whose names `list` shows but whose roots are missing: nothing to read there.
- Whether Edge in headless mode serves a DevTools endpoint the suite can drive under a scratch
  `USERPROFILE`: the phase that builds the suite measures it; this phase needs only that Edge and a
  WebSocket client exist.
