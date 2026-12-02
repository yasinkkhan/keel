# Delivery record - W96.2

**Phase:** W96.2 - the suites pass on GitHub, and the skip and the release read are observed.
**Delivered:** 2026-12-02. **Workstream:** W96 - Pushes stop waiting on unchanged code.

## What was delivered

- `.github/workflows/suites.yml`: the `actions/checkout@v4` step fetches every branch and tag
  (`fetch-depth: 0`), with a two-line comment saying why. The four suites that `git archive` an
  older release tag (signal judgement, shared progress, ordered plan, rule hooks) now run on
  GitHub's runner. No other file changed; no case was removed or skipped.
- The twelve suites pass on GitHub: on `ci-trial` (run 46886633676, 45m08s) and on `main` (run
  46902204478, 56m13s), with the same case counts as a local `-Strict` run at `88f0250`.
- Observed against GitHub: a records-only push starts no run, and the release preview reads the run
  for HEAD's commit before its tag step.

## Evidence

- **Repo `keel`:** product commit `5e92333` ("The suites workflow fetches every branch and tag"),
  merged into `main` as `515e7df`; patch `progress/phases/W96.2/artifacts/changes-keel.patch` (taken
  at gate 4 as `git diff 3c420f5 ci-trial`; the verifier found it byte-identical to that diff, 708
  bytes). Pushed `88f0250..515e7df`, then the records-only commit `515e7df..2bc257a`.
- Act log: `progress/phases/W96.2/artifacts/act-log.md`. Enact record:
  `progress/phases/W96.2/artifacts/enact-record.md`.
- Plan review: one round, 3 findings: two taken (the patch unrestricted by path, C6 read with
  `git diff --name-only`; a wait for the merge commit's run before the release preview), the third
  (two comment edits beyond `CONTRIBUTING.md`) moot, as no duration text changed.
- Verify round 1 (`verify-report.md`): C1 and C2 PASS; C3, C4, C5 INCONCLUSIVE by their `post-enact`
  declaration; C6 INCONCLUSIVE, its `plugins/` half PASS and its branch half post-enact. Human gate
  APPROVED 2026-12-02 ("proceed with recommendation").
- After verify, `investigation.md` was edited: a quoted `file:///` clone URL held the user folder
  path, and the pre-commit's private-names and user-paths checks refused it; the URL is now
  `file:///<this repo's folder>`. The verifier was not asked to read that file. The merge then
  brought the verified workflow change into `main`'s working tree. These are the paths `status`
  reports as moved since the verify verdict; no deliverable a check read was repaired.

## Post-enact checks

- **W96.2-C3: PASS.** `main`'s tip is `2bc257a`, whose only changes over `515e7df` are under
  `progress/` (records paths), so the run of `515e7df` is the one that counts. Run 46902204478,
  event `push`, head `515e7df1a4352f5ab8516ee6637828e854b3686f`, concluded `success` (job 14:24:31Z
  to 15:20:44Z). `grep -cE "case\(s\), 0 failure\(s\)"` over `gh run view 46902204478 --log` printed
  12: gate 176, quarantine 7, outward guard 45, signal judgement 298, private names 77, history ids
  117, concurrent writes 27, shared progress 196, ordered plan 124, dispatch check 51, item store 67,
  rule hooks 99. Control: the same listing shows the failing run 46866572997 before it.
- **W96.2-C4: PASS.** The records-only commit `2bc257a` (five paths, all under
  `progress/phases/W96.2/`) was pushed at 15:23:23Z, after C5. At 15:33:50Z,
  `gh run list --commit 2bc257ae34078fdd5cbd1ae6f7a18c250d8ff6e5 --json
  databaseId,headSha,event,status` printed `[]`, while the same command for the code commit
  `515e7df1a4352f5ab8516ee6637828e854b3686f` printed run 46902204478 (`push`, `completed`,
  `success`).
- **W96.2-C5: PASS.** In a fresh clone of `https://github.com/yasinkkhan/keel.git` (HEAD
  `515e7df...`, branch `main`, `git status --short` empty), `scripts/keel-release.ps1` with no
  `-Apply` exited 5, printing first
  `keel-release: suites   run 46902204478 completed/success for 515e7df1a4352f5ab8516ee6637828e854b3686f (push) https://github.com/yasinkkhan/keel/actions/runs/46902204478`
  and then `keel-release: REFUSED - the tag v0.97.0 already exists in this clone.` It did not refuse
  at 6. (Then the remote's `main` was `515e7df`, C3's green commit.)
- **W96.2-C6: PASS.** `git diff --name-only 3c420f5 HEAD | grep -c '^plugins/'` printed 0 after the
  merge. `git ls-remote origin | grep -c ci-trial` printed 0 after enact, while the same
  `git ls-remote origin` listed `refs/heads/main` (`2bc257ae34078fdd5cbd1ae6f7a18c250d8ff6e5`).
- **W96.2-C1, the runs at enact:** `gh run list --workflow suites.yml --json
  databaseId,headSha,headBranch,conclusion` at 15:33:50Z printed three runs: 46902204478 (`main`,
  `515e7df`, success: none failed), 46886633676 and 46866572997 (both in the act log). The records
  push added none.

## Items the verify report noted as deciding nothing

- GitHub's annotation that `actions/checkout@v4` targets the deprecated Node.js 20 (forced onto
  Node.js 24): left as is, since nothing fails; moving to a version that targets Node.js 24 is a
  follow-up for a later workstream, not taken here (prompt: only if needed or approved at the plan
  gate).

## Measured, for the docs

GitHub's full run took 45m08s and 56m13s; the local `-Strict` run took 62 minutes. Both stand within
the "about an hour" that `CONTRIBUTING.md`, `.github/workflows/suites.yml` and
`scripts/keel-release.ps1` state, so no text changed.

Docs impact: none

Remaining phases: no phases remain - W96.2 is W96's last phase; the next event is W96's close-out.
