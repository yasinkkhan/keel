# W106.3 grounding

Taken 2026-12-25 at commit `c4672e3`, which is `origin/main` (`git ls-remote origin`).

Measured: what the phase depends on, each re-taken today:

- **The spec's block and the prompt's copy agree** on the scope, R1 to R7 and C1 to C11, both read whole. W106.0's correction to this phase,
  copied into the prompt, was read in the spec too, and decisions D1 to D18.
- **The code**: `keel-runner.ps1` (1100 lines) and `keel-dashboard.ps1` (966) read whole; of `web/app.js` (2766 lines) its head, the home
  list, the boxes beside items, starting, the session panel and polling; `SKILL.md` (214) whole.
- **What the server knows of a session of an earlier run**: nothing beyond its line in the settings file. Every session route but `resume`
  answers 404 for it, and `resume` works only for such a line; it checks that no process holds the id and does not look at the transcript.
- **Release facts**: `git ls-remote origin` shows `main` at `c4672e3`, `release` and `v0.103.0` at `7978e97`, no `v0.104.0`. The manifests hold
  `keel-surfaces` 0.8.0 and marketplace 0.104.0; the newest changelog entry is `## marketplace 0.104.0`.
- **GitHub's suites run 51849487339 for `cb83a29` concluded `success`** (1 h 43 min). It is also the control of C7: the suites as W106.2 left them
  pass on that commit.
- **Installed Claude Code**: 2.1.357.
- **Text that is no longer true once this phase lands**: in the head of `keel-dashboard.ps1` "It opens no transcript, and writes one file", the
  cap of 1 MB for a reply, and "these two are the only files this server opens besides its own page files"; in `app.js` the sentence that none of a past
  conversation can be shown; in `SKILL.md` what the server opens; in the changelog the same.
- `reference/INDEX.md` is current (`keel-index.ps1`, exit 0).

Not read: the page suite's `pages` and `list` parts beyond the helpers the `talk` part uses, and
`scripts/test-dashboard-sessions.ps1`, neither of which this phase changes; W106.1's and W106.2's verify reports beyond what their delivery records
quote, since the code was read; the text of any real session, by rule.
