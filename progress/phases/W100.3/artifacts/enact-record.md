# Enact record - W100.3

Reversible: none
Observable: yes

Answered for the act as a whole by its least reversible parts: a pushed tag and six closed issues cannot be
undone. The merge and the push of `main` are reversible in part.

The acts, in the order they happened on 2026-12-28, each approved by the operator in the words "proceed with
recommendation" (the second time spelled "recommendatin") to a question that named the act:

1. **The build committed** on the branch `w100.3-build` in the worktree: commit `ea8402d`, "keel-workflow
   0.94.0: the three session skills at half their size", 24 files. The commit check ended `clean`.
2. **Merged into `main`** in the project folder, fast-forward, and this phase's records committed as they then
   stood: commit `8b67998`, "W100.3: the first rebuild verified and approved, with its records".
3. **`main` pushed to `origin`.** Before the push `git ls-remote origin refs/heads/main` gave `37a0336`, the
   commit the work was based on; after it, `8b679984cf4e9e89f8ec296670811164bcfbfa06`. The push check ended
   `clean`. Approved with the change set at the human gate.
4. **GitHub's suites run** for that commit: run 52379692630, `completed`, `success`. Nothing was written in the
   project folder between the push and the release; `git status --short` printed nothing before the preview.
5. **The release**, asked by name with the script's preview quoted whole: `scripts/keel-release.ps1 -Apply`
   exited 0 and pushed `release` and the tag `v0.106.0`. The remote then read `8b67998` for `refs/heads/main`,
   `refs/heads/release` and `refs/tags/v0.106.0`.
6. **Six reports resolved and their issues closed**, asked by name with each comment quoted word for word:
   S0174 (issue 9), S0181 (16), S0182 (17), S0190 (25), S0207 (46) and S0209 (39), each
   `resolve-signal -As PROMOTED -Addresses defect -CloseIssue`, each exit 0 and each printing `Closed issue`.
   `gh issue view` then printed `CLOSED` for all six. No findings were raised on any comment and no clearance
   was given. Each comment names no one and credits no one; no direction to name a person was given.
   `Proposed lines: none` stood beside each draft. The option to record S0182 as answering an instance only
   was put to the operator, who chose `defect`.

Observable: `git ls-remote origin`, `gh run view 52379692630`, `gh issue view <n>`, `keel-state.ps1 signals`.

After the release, one helper was started as the released type `keel-workflow:keel-helper` from the project
folder with the brief "Reply with the word done.": `request_bytes=41601`, `tools=6`, the session's cost
0.016410065 US dollars. Only counts were printed.
