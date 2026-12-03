# W98.1 enact record

**Act:** commit the phase's change and its records on `main`, push `main` to `origin`, then read
GitHub's run of `.github/workflows/suites.yml` for the pushed commit.

Reversible: partial - a later commit reverts the change; what was pushed stays in history.
Observable: yes - `git ls-remote origin refs/heads/main` reads the pushed commit, and
`gh run list --workflow suites.yml --commit <sha>` and `gh run view <id> --log` read the run.

**Approved:** at the human gate, 2026-12-03, the operator's reply to option A of the change-set
question: "A, approve".

**Commit contents (staged by path):** the five product files `scripts/keel-plugins-gate.ps1`,
`.claude/settings.json`, `scripts/check-suite-docs.ps1`, `scripts/test-plugins-gate.ps1`,
`CLAUDE.md`; the records `plan/workstreams/W98_the-repo-scripts-fixed.md` (the dated SUPERSEDED
line under W98.1-C3), `reference/INDEX.md` (rebuilt), and `progress/phases/W98.1/` (phase state and
artifacts).

**Outcome, 2026-12-03:**

- The first commit attempt was refused by the pre-commit check (sections 16 and 25): the five
  verify reports held this machine's user folder path, which also matched two private-names
  entries. Each such path was rewritten as `%USERPROFILE%` (a `sed` over the five reports; nothing
  else in them changed), the check then passed, and the commit was made. That rewrite moved files
  the verify verdict fingerprinted; it changed no measured content.
- Commit `7c8151e` "W98.1: plugins gate arms only on a whole Read, from its result", 42 files.
- `git push origin main`: exit 0, `89093ca..7c8151e  main -> main`. `git ls-remote origin
  refs/heads/main`: `7c8151ed2a00e5d2140601c43d2323d887a9fdc2`, equal to `git rev-parse HEAD`.
- `gh run list --workflow suites.yml --commit 7c8151ed...`: run `47218125883`, `in_progress` at
  2026-12-03T22:30:44Z. Its conclusion is answered in the delivery record (W98.1-C9).
