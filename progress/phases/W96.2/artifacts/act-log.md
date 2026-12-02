# Act log - W96.2

Done by: claude
Done on: 2026-12-02
Produced: `.github/workflows/suites.yml` (commit `5e92333` on branch `ci-trial`, pushed to `origin`);
`progress/phases/W96.2/artifacts/changes-keel.patch`; this file.

## The change

One commit on `ci-trial`, `5e92333` ("The suites workflow fetches every branch and tag"), parent
`3c420f5` (`main`'s HEAD). It adds `with: fetch-depth: 0` to the `actions/checkout@v4` step and a
two-line comment saying why. `git diff --name-only 3c420f5 ci-trial` lists one path,
`.github/workflows/suites.yml`; piped to `grep -c '^plugins/'` it printed 0. The pre-commit printed
`clean`; the push of `ci-trial` ran the pre-push quick checks and printed `clean`, and
`git ls-remote origin refs/heads/ci-trial` then printed `5e9233322320a49ae0aeb67ee8bad2654768141c`.
`gh run list --workflow suites.yml` right after the push still listed only run 46866572997: the
push to `ci-trial` started no run, as the workflow triggers on pushes to `main` only.

Plan change 3 (the "about an hour" texts) made no edit: the green job took 45m08s, which is within
"about an hour" (question logged on the phase). The local `-Strict` baseline took 62 minutes
(07:48:34 to 08:50:34 local), so `CONTRIBUTING.md`'s local figure stands too. Plan change 2 was not
needed: no further failure appeared.

## Every run of suites.yml (W96.2-C1)

`gh run list --workflow suites.yml --json databaseId,headSha,headBranch,conclusion`, taken
2026-12-02 after the trial run finished, printed two runs:

| Run | Branch | Head | Conclusion | Failing sections, cause, answer |
|---|---|---|---|---|
| 46866572997 | `main` | `88f0250` | failure | Four suites stopped before their first case, one cause: the checkout held no tags, so `git archive <tag>` failed. Section 15 `scripts/test-signal-judgement.ps1` (`v0.95.0`), section 21 `scripts/test-shared-progress.ps1` (`v0.94.0`), section 22 `scripts/test-ordered-plan.ps1` (`v0.85.0`), section 26 `scripts/test-rule-hooks.ps1` (`v0.96.0`). Answered by `5e92333` (`fetch-depth: 0`). Cause reproduced here: a `--depth 1 --no-tags` clone fails `git archive v0.94.0` with exit 128 and the runner's message; a full clone archives it (investigation). |
| 46886633676 | `ci-trial` | `5e92333` | success | none failed. Event `workflow_dispatch` (`gh workflow run suites.yml --ref ci-trial`); job 12:59:04Z to 13:44:12Z, 45m08s. |

The runs on `main` made at enact are added in the delivery record (C3, C4).

## Case counts (W96.2-C2)

Green run: 46886633676, head `5e92333`, the commit W96.2 merges; lines read from `gh run view
46886633676 --log`. Local: `scripts/check-suite-docs.ps1 -Strict` at `88f0250` (W96.1's pushed
commit) in a detached worktree, exit 0, `clean`.

| Suite | Script | Local at `88f0250` | GitHub at `5e92333` |
|---|---|---|---|
| gate | `scripts/test-plugins-gate.ps1` | 176, 0 failures | 176, 0 failures |
| quarantine | `scripts/test-quarantine.ps1` | 7, 0 | 7, 0 |
| outward guard | `scripts/test-outward-guard.ps1` | 45, 0 | 45, 0 |
| signal judgement | `scripts/test-signal-judgement.ps1` | 298, 0 | 298, 0 |
| private names | `scripts/test-private-names.ps1` | 77, 0 | 77, 0 |
| history ids | `scripts/test-history-ids.ps1` | 117, 0 | 117, 0 |
| concurrent writes | `scripts/test-concurrent-writes.ps1` | 27, 0 | 27, 0 |
| shared progress | `scripts/test-shared-progress.ps1` | 196, 0 | 196, 0 |
| ordered plan | `scripts/test-ordered-plan.ps1` | 124, 0 | 124, 0 |
| dispatch check | `scripts/test-dispatch-check.ps1` | 51, 0 | 51, 0 |
| item store | `scripts/test-items.ps1` | 67, 0 | 67, 0 |
| rule hooks | `scripts/test-rule-hooks.ps1` | 99, 0 | 99, 0 |

Every GitHub count equals the local count, so no case was lost. `git diff --stat 88f0250 5e92333 --
'scripts/test-*.ps1'` printed nothing (exit 0): no line of a suite file was removed or changed
between the two commits.
