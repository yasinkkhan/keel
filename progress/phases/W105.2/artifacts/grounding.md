# W105.2 grounding

Taken 2026-12-24 on this machine, at commit `18086e7`. Instruments and their output are in
`%USERPROFILE%\.keel\projects\keel\phases\W105.2\scratch\` ("the scratch folder"). They print counts,
ids, times and money, never a line of a session.

Measured: the prompt's "What is already true" and what the page, the server and the suites depend on, as
listed below.

**The repository.** `main` here and on the remote is `18086e7`; `release` and the tag `v0.102.0` are at
`8e64854`; no tag `v0.103.0`. The manifests read keel-surfaces 0.7.0, marketplace 0.103.0 and
keel-workflow 0.93.0. `git diff --stat v0.102.0` prints nothing for `scripts/test-dashboard.ps1`, for
`plugins/keel-workflow` and for the skill's `web` folder: the page and its suite are as that release had them.
GitHub's suites run for `ef14504`, the reader's commit, concluded `success`.

**The reader.** `scripts/test-dashboard-sessions.ps1`: exit 0, 103 cases, 0 failures, 26 s
(`base-reader.txt`). It has not been run on this machine's real store: no
`%USERPROFILE%\.keel\dashboard\sessions\keel` folder exists. It prints `{project, read, problems, records}`,
and neither the rates' source nor the folders it looked in, both of which the page needs. Its header names
neither fork shape W105.1 left.

**The control for C10.** The `v0.102.0` tag was cloned into the scratch folder and its own page suite run
on its own copy: exit 0, 133 cases, 0 failures, 630 s (`control-old-on-old.txt`).

**The page suite as it is now:** exit 0, 133 cases, 0 failures, 637 s (`base-page.txt`).

**The page.** Read whole: `web/app.js` (950 lines), `web/app.css`, `web/index.html`, the server (744 lines),
the reader (786 lines) and the page suite (2,310 lines). The page asks for one project every 2 s and draws it
again, whole, only when something but the reading's time changed. Folds are kept per project in the browser,
never for one with quarantine on.

**The report** for keel (`report.json`): 17 workstreams, 42 phases, 280 recorded gate times. Phases with no
verdict: W94.0, W95.0, W100.0, W106.0 and W107.0 (planned), W104.4 (abandoned) and this one. The state
tool's `order` prints W105, W106, W107, W94, W95, W100.

Not read: any message, title or command text of a session, since nothing here needs one; any other project's
transcripts, for the same reason; a project whose folder has a very long path, which this machine has none of
to try, so the 200-character cut in the folder name stays the reader's untested rule.
