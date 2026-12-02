# W96.2 enact record

Act: merge `ci-trial` into `main` and push; delete `ci-trial` on the remote; read the run on `main`;
run the release preview in a fresh clone of `origin`; then a records-only push. Approved at the human
gate on 2026-12-02 (the operator: "proceed with recommendation", the recommended option: merge, push,
delete the trial branch, read the run, preview the release, make a records-only push).

Reversible: partial - a later commit can revert the change, but what was pushed stays in the public
repo's history; the deleted branch's one commit stays reachable from `main` through the merge.
Observable: yes - `git ls-remote origin` and `gh run list` read it.

## What was done and observed

- **Merge:** `git merge --no-ff ci-trial` on `main` made `515e7df` ("Merge ci-trial: the suites
  workflow fetches every branch and tag"), parents `6975c8f` (W96.2's records to verify) and
  `5e92333` (the product commit that ran green on `ci-trial`). The merge changed one file,
  `.github/workflows/suites.yml`, 4 insertions. `git diff --name-only 3c420f5 HEAD | grep -c
  '^plugins/'` printed 0.
- **Push:** `env -u PSModulePath git push origin main` exited 0; the pre-push printed `clean`; git
  printed `88f0250..515e7df  main -> main`. `git ls-remote origin refs/heads/main` printed
  `515e7df1a4352f5ab8516ee6637828e854b3686f`, equal to `git rev-parse HEAD`. Pushed: `3c420f5`
  (W96.1's records), `6975c8f`, `5e92333` and `515e7df`.
- **Branch deleted:** `git push origin --delete ci-trial` exited 0 (`- [deleted] ci-trial`).
  `git ls-remote origin` then listed `HEAD`, `refs/heads/main`, `refs/heads/release` and the tags,
  and no `ci-trial`. The local branch (`git branch -d ci-trial`) and both scratch worktrees were
  removed; `git worktree list` lists only the main checkout.
- **Run on `main`:** run 46902204478, event `push`, head `515e7df...`, concluded `success`; job
  14:24:31Z to 15:20:44Z (56m13s). A first `gh run watch` lost its connection to api.github.com
  mid-run (exit 1, "error connecting to api.github.com"); `gh run view` showed the run still
  `in_progress`, and a second watch read it to completion. Its log holds twelve suite lines, each
  `0 failure(s)` (`grep -cE "case\(s\), 0 failure\(s\)"` over `gh run view 46902204478 --log`
  printed 12): gate 176, quarantine 7, outward guard 45, signal judgement 298, private names 77,
  history ids 117, concurrent writes 27, shared progress 196, ordered plan 124, dispatch check 51,
  item store 67, rule hooks 99.
- **Release preview:** `git clone -q https://github.com/yasinkkhan/keel.git <scratch>/relclone/keel`
  (HEAD `515e7df...`, branch `main`, `git status --short` empty), then
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/keel-release.ps1` with no
  `-Apply`, exit 5, printing:
  `keel-release: suites   run 46902204478 completed/success for 515e7df1a4352f5ab8516ee6637828e854b3686f (push) https://github.com/yasinkkhan/keel/actions/runs/46902204478`
  `keel-release: REFUSED - the tag v0.97.0 already exists in this clone. Bump the marketplace version for a new release.`
  Nothing was released and no ref changed.
- **Records-only push:** made after this record is committed; its sha and the run reading 10 minutes
  later are in the delivery record (W96.2-C4).
