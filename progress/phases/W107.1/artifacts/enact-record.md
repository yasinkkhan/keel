# W107.1 - enact record

Reversible: partial - a later release can supersede it, but the pushed commits, the tag and the moved `release` branch are public.
Observable: yes - `git ls-remote origin`, and GitHub's suites run for the commit.

**The acts.** The operator approved the first on 2026-12-26 ("proceed with recommendation", to option A: commit, push to `main`, and, only if
GitHub's run succeeds, the tag `v0.105.0` and the `release` branch), and the rest the same day, in the same words, to option A of the question
put after the failed run: one more check round, then commit, push and, once GitHub's tests pass, release.

1. Commit `ef049ac` ("W107.1: new projects and free sessions from the dashboard, order and colours", 43 files) pushed to `main` on 2026-12-26.
2. GitHub's suites run 52041364434 for it: `failure`, nine rows of `scripts/test-dashboard.ps1`. Nothing was released.
3. Commit `6dc4208` ("W107.1: the page suite's home part fits GitHub's longer temporary folder", 11 files) pushed to `main` on 2026-12-27.
4. GitHub's suites run 52061668854 for it: `success`, 05:16 to 07:01 UTC on 2026-12-27.
5. `scripts/keel-release.ps1`, preview, then `-Apply`, exit 0: one atomic push of `release` and `v0.105.0`.

**What the remote answered** (`git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.104.0 refs/tags/v0.105.0`):

```
6dc4208d428ccc8964efc1e9c19b31d0c7917346	refs/heads/main
6dc4208d428ccc8964efc1e9c19b31d0c7917346	refs/heads/release
5149b5fae04253ccda599711f000ebd1f5b96828	refs/tags/v0.104.0
6dc4208d428ccc8964efc1e9c19b31d0c7917346	refs/tags/v0.105.0
```

Proposed lines: none. The published text is the changelog's entry.
