# W92.3 enact record

Approved at the human gate 2026-12-01 ("proceed with recommendation").

Reversible: partial - each push is published (one to a private repo, one to the public product
repo) and can only be superseded by later commits, not withdrawn.
Observable: yes - `git ls-remote origin refs/heads/main` in each repo, compared with its `HEAD`.

## 1. The old records repo (private)

`git push origin main` from `../keel-records/keel`, exit 0: `0c8725e..bac154a  main -> main`,
carrying `f7a61eb` (W92.2's record commit) and `bac154a` (this phase's rename and hook change). The
repo has no pre-push hook. `git ls-remote origin refs/heads/main` printed `bac154ac2cb5...`, equal to
`HEAD` (`bac154ac2cb58e8fe4fff4b358553c22520130fd`).

## 2. The product (public), one push (D14)

The enact commit carries this file, the verify report and W92.3's progress through this gate, on
`f7ec693`. Then one `git push origin main`, run in the background with `env -u PSModulePath`; its
pre-push runs `check-suite-docs.ps1 -Strict`. Its result, and `git ls-remote` against `HEAD`, are
recorded in the delivery record, since this file is inside the commit being pushed.

The record gate's commit stays local and goes out with the next push (D14).
