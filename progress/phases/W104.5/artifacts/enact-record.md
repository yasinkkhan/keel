# Enact record - W104.5

**Acts, in this order:** (1) push the phase's commit to `main` on `origin` (GitHub); (2) wait for
GitHub's suites run on that commit; (3) cut the release: `scripts/keel-release.ps1` (preview), then
`-Apply`, which moves `release` to that commit and tags it `v0.102.0` in one push; (4) read
`git ls-remote`. A failed run at (2) stops the release. Approved at the human gate on 2026-12-23 in
the operator's words "proceed with recommendation", the recommendation being "1. Publish".

Reversible: partial - a later commit can revert the change and the tag and the branch can be moved or
deleted, but a pushed commit stays in the remote's history and an installed copy that updates in the
meantime keeps 0.102.0.
Observable: yes - `git ls-remote origin` names the commit, the branch and the tag, and GitHub's suites
run for that commit reports its conclusion.

**Before the act:** `git ls-remote origin` printed `main` at
`f7781f090b49e284ae9bf5f41808ccfa74fd9bca`, `release` at
`bb55023e452ac189435f5c58c2b4b3606c7fbcdd`, and no `v0.102.0`.

**After the act:** recorded in `delivery-record.md`, with the remote's answer and the GitHub run.
