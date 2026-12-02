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

1. Commit `79f8f24` "keel-workflow 0.90.0: resolve-signal gains a re-filed verdict", 32 paths,
   pre-commit check `clean`.
2. `git push origin main`: exit 0, `73a6740..79f8f24  main -> main`, pre-push `clean`;
   `git ls-remote origin refs/heads/main` read `79f8f249efd5942fd511695a64a7b32ce2015510`.
3. GitHub run 46991566581 (`suites.yml`, push, headSha 79f8f249...), watched with
   `gh run watch --exit-status`: exit 0; `gh run view` reads `completed` / `success`. One annotation:
   `actions/checkout@v4` targets Node.js 20, forced to Node.js 24 (the known follow-up, out of scope).
4. Fresh clone of `origin` at 79f8f249 under the phase's scratch folder. `keel-release.ps1` preview:
   exit 0, named run 46991566581 completed/success, version 0.98.0, tag v0.98.0, release moving from
   12504ad to 79f8f24. `-Apply`: exit 0, its pre-push `clean`, `12504ad..79f8f24  HEAD -> release`,
   `[new tag] HEAD -> v0.98.0`, `RELEASED`.
5. `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.98.0`: all three
   `79f8f249efd5942fd511695a64a7b32ce2015510`.

Proposed lines: none. The closing comment's form, `Resolved as REFILED into <new id> (<new issue
link>): <resolution>`, follows spec D1 and R3, approved with the change set at the human gate.
