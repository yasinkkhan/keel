# W93.1 enact record

Approved at the human gate 2026-12-02 ("proceed with recommendation", option 1: commit, push, wait
for GitHub's run, then release 0.98.0). Answered before the act:

Reversible: partial - a push and a release cannot be unsent; a bad release is superseded by a newer one.
Observable: yes - `git ls-remote origin`, `gh run list --workflow suites.yml --commit <sha>`.

## The acts, in order

1. One commit on `main` holding the code change, the release chore and W93.1's progress files so
   far, staged by path.
2. Push `main`; settled with `git ls-remote origin refs/heads/main`.
3. GitHub's suites run for that commit, watched to its conclusion.
4. `scripts/keel-release.ps1` preview, then `-Apply`, from a fresh clone of `origin`.
5. Confirm `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.98.0`.

## What happened

(filled in as each act lands)
