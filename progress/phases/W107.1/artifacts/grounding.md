# W107.1 - grounding

**Date:** 2026-12-26 · **Commit:** `24c8fb1` (`main`, level with `origin/main`)

Measured: each fact below that the prompt states under "What is already true", re-taken this session from its source.

| Fact in the prompt | Command or reading | What came back |
|---|---|---|
| the released product is what the working tree holds | `git diff --stat v0.104.0 -- plugins`; control: `git diff --stat v0.103.0 -- plugins` is not empty in kind, since 0.104.0 changed `plugins/` | empty |
| versions | both manifests read | `keel-surfaces` 0.8.0, marketplace 0.104.0; newest changelog heading `## marketplace 0.104.0 - 2026-12-25`; tag `v0.104.0` there, no `v0.105.0` |
| the remote | `git ls-remote origin` | `main` at `24c8fb1`; `release` and `v0.104.0` at `5149b5f` |
| where a start is decided | `keel-runner.ps1` read whole (1648 lines) | `Invoke-KrStart`, `Get-KrStart`, `Get-KrReopen`, `$KrRoutes` (start 4096 bytes, reply 29360128), `$KrInstruction` as stated |
| "A request names an item, never a text" | runner header, line 13 | there; this phase makes it false |
| a concluded project hides the other reasons | `Get-KrProjectReasons` read | it returns no-folder, then `concluded`, then not-read, then no-person, each alone, as the prompt's first settled case says |
| where a session is tied to a project | runner, server and `app.js` read | the settings line, `Find-KdProject`, `Get-KrTranscript` (the one place that makes a transcript path), `Update-KrStopped`, `Get-KrListed`, `Get-KrOpen`; in the page `fragmentOf`, `currentRoute`, `renderHome`, `sessionLink`, `openTalk`'s caller, `leavePanel`, `showHead` |
| the order | `Use-KdList`, `Get-KdOverviewJson`, `renderMenu` | the state tool's order, and the menu cleared and drawn whole at each poll |
| colours | `app.css` read whole; a search for hex and `rgba` outside `:root` | 8 custom colour properties; 12 values in place, of six kinds; no `prefers-color` rule (grep exit 1) |
| the suite header | `scripts/test-dashboard.ps1` line 122 against the row | header says 20 s, the row asserts 40 |
| projects without a folder | `keel-state.ps1 list -Json`, counted | 11 projects, 5 without a folder, none concluded. A line count of the plain `list` gave 6 for the same mark, one line more than the projects; the JSON count is the one used |
| no page session was started by hand | keys of `%USERPROFILE%\.keel\dashboard` | only `sessions`; no settings file |
| Claude Code | `claude --version` | 2.1.357, as at planning |

Two things the reading adds to the prompt:

- Opacity is used where text stands (`.block[data-finished]` 0.55, disabled buttons 0.5, `.arrow` 0.6). A contrast
  computed from the colour alone would be too good; the row must multiply the opacity in.
- `/api/session/start` carries a cap of 4096 bytes, so images cannot go through it as it is.

**The baseline** W107.1-C9's control needs, `v0.104.0`'s suites on a clone of `v0.104.0`, was started in this stage. Its result
is in `investigation.md`.

Not read: the browser's own history or any session's text, which are private and not needed; the other plugins' code, since
none changes; `keel-sessions.ps1` line by line, since a session with no phase is recorded by it as any session in the
project's folder is, and nothing in it changes; how GitHub's runner behaves with the new rows, which only the push shows.
