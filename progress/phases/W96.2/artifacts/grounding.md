# Grounding - W96.2

**Phase:** W96.2 - the suites pass on GitHub, and the skip and the release read are observed.
**Date:** 2026-12-02.

Measured: `keel-state.ps1 status` (exit 0) names W96.2 next with brief `plan/prompts/W96.2-prompt.md`,
and 1 commit on `main` not on the remote (`88f0250..HEAD`, which is `3c420f5`, W96.1's records
commit). `git ls-remote origin refs/heads/main refs/heads/ci-trial` printed only
`88f025063da8abea2e01860700ec8dac70132ee5 refs/heads/main` (exit 0): `ci-trial` does not exist yet,
and the remote's `main` is as the prompt says. `gh run list --workflow suites.yml --json
databaseId,headSha,headBranch,conclusion,status,event,createdAt` (exit 0) printed one run:
46866572997, `push`, `main`, head `88f0250...`, `completed`/`failure`, created 2026-12-02T10:58:37Z,
as the prompt says. `gh api repos/yasinkkhan/keel/actions/workflows` lists `suites active
.github/workflows/suites.yml`. `.github/workflows/suites.yml` read whole: the checkout step is
`- uses: actions/checkout@v4` with no `with:` block, and the test step is as the prompt quotes.
`git ls-remote --tags origin` (exit 0) holds 20 `refs/tags/` lines (`grep -c 'refs/tags/'`, line
count), among them `v0.85.0`, `v0.94.0`, `v0.95.0` and `v0.96.0` (`grep -oE`), the four tags the
failing suites archive; so the tags exist on the remote and the checkout only has to fetch them.
The local clone holds `v0.90.0` to `v0.97.0` (`git tag -l 'v0.9*'`). `git diff --name-only 88f0250
HEAD` lists records paths only (the W96.2 prompt, the spec, W96.1's records, `progress/phases/W96.2/
phase.json`, `reference/INDEX.md`); `git diff --stat 88f0250 HEAD -- 'scripts/test-*.ps1'` printed
nothing (exit 0), so no suite file has changed since W96.1's pushed commit. The W96.2 section of the
spec (lines 266 to 330) read: the checks match the prompt's verbatim copy. W96.1's delivery record
read: the four failures and their messages match the prompt's list. The local `-Strict` baseline at
`88f0250` is running in the background in a detached worktree of this repo at the scratchpad path
`.../scratchpad/w962base/keel` (created with `git worktree add --detach`), its output to
`.../scratchpad/w962base/strict.log`; its counts are taken when it finishes.

Not read: the run's full log (`gh run view 46866572997 --log`); W96.1's record already quotes the
four failure lines and the eight passing counts, and the cause (no tags in the checkout) is checked
directly by the trial run, not by re-reading the old log. Whether anything beyond the tags is missing
on the runner: unknowable until a run with tags exists, and the trial run answers it. The
`keel-release.ps1` text: it is read at enact, where C5 exercises it against GitHub.
