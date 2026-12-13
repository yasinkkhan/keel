# Enact record - W104.3

**Acts, in this order:** (1) push the phase's commit to `main` on `origin` (GitHub): `git push origin
main`; (2) wait for GitHub's suites run on that commit; (3) cut the release:
`scripts/keel-release.ps1` (preview), then `scripts/keel-release.ps1 -Apply`, which moves `release` to
that commit and tags it `v0.101.0` in one push; (4) read `git ls-remote origin refs/heads/main
refs/heads/release refs/tags/v0.101.0`. A failed run at (2) stops the release.
Approved at the human gate on 2026-12-13 in the operator's words "proceed with recommendation", the
recommendation being "A. Approve: I do steps 1 to 4 and report each result."

Reversible: partial - a later commit can revert the change and the tag and the branch can be moved or
deleted, but a pushed commit stays in the remote's history and an installed copy that updates in the
meantime keeps 0.101.0.
Observable: yes - `git ls-remote origin` names the commit, the branch and the tag, and GitHub's suites
run for that commit reports its conclusion.

**Before the act:** `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.101.0`
printed `fd4e50711f36939482b01333150f8aca5d25dff0	refs/heads/main` and
`5af246fb7af4d37e9c0fadeb823bf159865ccb65	refs/heads/release`, and no `v0.101.0`; the local `HEAD` is
`fd4e507`.

**The commit:** the change set in `changes-keel.patch` (`CHANGELOG.md`,
`plan/workstreams/W104_read-only-local-web-dashboard.md`, the five files of
`plugins/keel-surfaces/skills/keel-dashboard/`,
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`, `reference/INDEX.md`,
`scripts/test-dashboard.ps1`) and the phase's records under `progress/phases/W104.3/`.

**After the act:** recorded in `delivery-record.md`, with the remote's answer and the GitHub run.
