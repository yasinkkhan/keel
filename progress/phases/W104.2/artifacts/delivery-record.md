# W104.2 - delivery record

**Phase:** W104.2, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-10.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `0f34195`
("W104.2: a read-only local dashboard"), pushed to `main` on `origin`: `git ls-remote origin
refs/heads/main` printed `0f34195f0f12ee1b5c94a3b33eea8a47faf7e50c	refs/heads/main` after the push
(it printed `420151dc406c24c1d95d1ce3e17f169fd8747357` before it, as `enact-record.md` records). No
tag.

**What it produced:** the skill `plugins/keel-surfaces/skills/keel-dashboard/`: `SKILL.md` (how to
start the server, find its address with the key and stop it by process), `wrappers/keel-dashboard.ps1`
(one listener on `http://127.0.0.1:<port>/`, a new 64-hex key at each start carried in the address
after `#k=`, the guard in the order 405, 403 without the key, `Origin`, content type, 413 above 4096
bytes, 400 for a body that is not a JSON object; `Cache-Control: no-store` on the page and every API
response and `no-cache` on `app.js` and `app.css`; projects read only with `list -Json` and
`status -Report`, change detection every 2 s, the remote reading once a minute per project and on the
page's button, the remote-only lines kept through local readings; git run with optional locks off and
`diff.autoRefreshIndex=false`, so a reading rewrites no index) and `web/index.html`, `web/app.js`,
`web/app.css` (the menu and the home list, every text put in with `textContent`). The fourteenth
suite, `scripts/test-dashboard.ps1` (56 cases, headless Edge over the DevTools protocol, a stand-in
state tool that logs each call, `-AgainstServer` to run against a copy), run by a new section 29 of
`scripts/check-suite-docs.ps1`, whose prose counts of the suites now read fourteen. `keel-surfaces`
0.5.0 in both manifests, a bullet folded into the unreleased `## marketplace 0.101.0 - 2026-12-10`,
`README.md` and `ARCHITECTURE.html` rebuilt.

**How it went:** plan review round 1 returned 6 findings, 1 in a measured fact, each resolved in
`plan.md` ("Plan review, round 1"). The suite took several local runs to settle, each failure a
defect in the suite or the server found and fixed before verify: a GET sent with a body, a C5 count
for a shared project with no origin (the expected count now comes from the remote report), the
not-pushed line missing because the state tool blocks outward reads in a scratch state home unless
`KEEL_OUTWARD=allow` (the suite now sets it only after checking every origin sits in its scratch
root), and a fixed floor on the home-list union replaced by a check on the entries the fixtures were
built to show. A mutation pass then ran the suite against seven altered copies of the server; one
survived (git's optional locks turned back on), because the stale-file act had moved `keel.json`,
which the state tool's pathspec-limited `git status` never reads. The act now moves a tracked file
under `progress/`, and doing so showed the real server still rewrote `.git\index`: `git diff HEAD`
refreshes a stale index even with optional locks off (git 2.48), which `diff.autoRefreshIndex=false`
stops. Both that mutant and a new one (the auto-refresh setting removed) were then caught.
`check-suite-docs.ps1 -Strict` ran clean over the fourteen suites (dashboard 56 cases, 0 failures).
Verify round 1 returned INCONCLUSIVE with no FAIL (`verify-report.md`): twelve rows PASS and
C10's GitHub half INCONCLUSIVE by its post-enact declaration. The human gate approved on 2026-12-10
("proceed with recommendation", the recommendation being "Approve and push").

**W104.2-C10, the post-enact half:** answered - PASS. GitHub's suites run 48681986614 for
`0f34195f0f12ee1b5c94a3b33eea8a47faf7e50c` concluded `success` (job `suites`: `success`), created
2026-12-11T00:29:21Z and updated 01:52:53Z, about 83 minutes. Its log holds `dashboard suite: 56
case(s), 0 failure(s)` and ends `clean`, so the runner has Edge and the new suite ran, not skipped.
No repair phase is owed, so W104.3 needs nothing new.

**W104.2-C6, the cache counts** (suite run 1, the scratch Edge profile's cache folder after a page
visit): files holding the marker served only by the API, 0; files holding the marker served in the
static `app.js`, 1 (the control). This answers E4's open question: the browser keeps no copy of an
API response.

**W104.2-C7, the times:** a wrapper write to fixture `fone` showed on the page after 3.7 s in the
suite (run 7: 3.9 s; the verifier's run: 3.7 s). On keel, by hand, once: the dashboard's reading of
keel moved its `updated` from 2026-12-10T21:09:46Z to 2026-12-10T22:46:43Z 10.4 s after the
implement gate's `record-verdict` write returned (`%USERPROFILE%\.keel\projects\keel\phases\W104.2\scratch\keel-timing.txt`);
that figure decides nothing, as the check says, and sits with W104.1's 8.4 to 8.5 s for one
`status -Report` on keel. This answers E4's open question on how long a change takes to reach the
page: a few seconds on a small project, about 10 s on keel.

**W104.2-C4, the per-file counts** (`grep -o -i -E` over the pattern the check names, piped to
`wc -l`, from the skill folder), the same in the session's run and the verifier's:
`wrappers/keel-dashboard.ps1` 5, `web/index.html` 0, `web/app.js` 5, `web/app.css` 1, every hit the
quarantine badge field; the control over `keel-state.ps1`, 154.

**The mutation pass** (`-AgainstServer`, each mutant one change to a copy of the server; evidence in
`%USERPROFILE%\.keel\projects\keel\phases\W104.2\scratch\mutation-pass-1.txt` and
`mutation-pass-2-index.txt`):

| Mutant | Run | Rows that failed |
|---|---|---|
| nokey (the key check removed) | pass 1, 55 cases | C2, three rows, and C3's no-token row |
| noorigin (the `Origin` check removed) | pass 1 | C3's foreign-origin row |
| jsnostore (`app.js` sent no-store) | pass 1 | C6's two control rows |
| innerhtml (text put in as HTML) | pass 1 | C13, three rows, and C5's union row |
| nolocks (optional locks left on) | pass 1: survived; pass 2, 56 cases: caught | C12 |
| noautorefresh (the auto-refresh setting removed) | pass 2 | C12 |
| nokeep (remote lines not kept) | pass 1 | C8's kept-line row |
| noutf8 (children not set to UTF-8) | pass 1 | the TEXT row |

The verifier ran a mutant copy of its own with four changes (body cap 8192, remote reading every
25 s, menu count from local entries only, API sent `Cache-Control: private`): 4 failures, one per
change (C3 body over cap, C8 two or three in 130 s, C5 counts equal report, C6 no-store).

**Items the verify report noted rather than failed:**
- `web/app.js` and `web/app.css` carry no line-ending pin: nothing done. Decision D6, decided by the
  operator on 2026-12-09, gives `.js` and `.css` no pin in `.gitattributes`, and `* text=auto`
  stores them LF; section 13 skips them as unpinned, as it should.
- C7's clock starts after `Invoke-DhAct` returns, after the act's snapshot of the watched folders, so
  the 3.7 s leaves the snapshot time out. Nothing changed here, since the margin to 10 s is wide and
  an edit now would need another verify round; the fix (start the clock before the act's snapshot)
  is carried into the W104.3 prompt as a suite change that phase makes while it extends the suite.

**Next phase's prompt:** `plan/prompts/W104.3-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.3 -PromptPath plan/prompts/W104.3-prompt.md`.

Docs impact: none

Remaining phases: unchanged
