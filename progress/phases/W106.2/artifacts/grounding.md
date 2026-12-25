# W106.2 grounding

Taken 2026-12-25 at commit `c9092c5`, which is `origin/main` (`git ls-remote`). The code is W106.1's: `git diff --stat f686a47
HEAD -- plugins scripts CHANGELOG.md README.md ARCHITECTURE.html .claude-plugin` prints nothing.

Measured: what the phase depends on, each re-taken today:

- **The spec's block and the prompt's copy of it agree** on the scope, R1 to R14 and C1 to C11, both read whole.
- **`keel-runner.ps1` read whole** (1090 lines). The prompt's list of routes, refusals, status fields and events holds. Two things it
  does not say: `lastResponseAt` moves with a subagent's response too, and a start saves the choices it sent.
- **The page**: `app.js` (1518 lines), `app.css` (362) and `index.html` (42) read whole. A route is built or parsed in six places, each
  with `p` and `ph` only: `fragmentOf`, `takeKey`, `currentRoute`, `leavePanel`, `pollProject` and the `hashchange` listener. A project is drawn
  whole again when its data changes, so what is typed must stand outside `#project`.
- **`scripts/test-dashboard.ps1`** (3047 lines) read whole. No server it starts is given `-Claude`, as the prompt says; it starts them in
  one function, `Start-DhServer`.
- **The untrue sentences**: in `CHANGELOG.md` "The page has no control for this yet; what follows is the server's."; in `SKILL.md` the
  description ("the page has no control for that yet"), "The page has no control that starts a session yet" and "The page does not call
  them yet"; and the head comment of `app.js` ("nothing on the page starts, stops or answers anything").
- **Baseline suites, run today on the unchanged code**: runner 72 rows, page 133 (`-Only pages`) and 45 (`-Only list`), session reader 117; no failures,
  each with exit 0.
- **Tags**: `v0.103.0` is here and no `v0.104.0`; versions are already at `keel-surfaces` 0.8.0 and marketplace 0.104.0 (D16).
- **Line endings** pinned: `index.html`, `SKILL.md` and `CHANGELOG.md` LF, the `.ps1` files CRLF; `app.js` and `app.css` have no pin and hold no CRLF pair.

Not read: W106.1's verify report and live-run text beyond what the spec's delivery record quotes, since the code itself was read; lines
330 to 709 of `keel-dashboard.ps1` (reading reports and the session reader's runs), which this phase does not change; any real
session's text, by rule. What a browser does with the new page is not known until it is built.
