# W102.2 enact record - 2026-12-09

Approved at the human gate by the operator, 2026-12-09 ("A, approve": commit, push, read GitHub's
run, then preview the release). The release cut was asked for separately after the run passed and
given in the operator's words "A, cut it".

Reversible: partial - a pushed commit can be followed by a revert, and a later release can undo the
change, but a copy that updated to 0.92.0 after the cut cannot be pulled back.
Observable: yes - `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.100.0` and
`gh run view <id> --json headSha,conclusion,createdAt,updatedAt`.

This record and the enact verdict were written after the cut, as the approved plan's enact sequence
says: from the push to the cut the tree stayed clean and HEAD stayed on the code commit, because the
release script refuses a dirty tree and a HEAD with no passing run.

## The act

1. Commit on `main`, staged by path: the wrapper, the three suites, `CHANGELOG.md`, both manifests,
   `README.md`, `ARCHITECTURE.html`, and this phase's records through the human gate.
2. Push `main` to `origin`.
3. Read GitHub's run of `suites.yml` for the pushed commit, and its log for the PowerShell 7 row.
4. `scripts/keel-release.ps1` preview, shown to the operator; then `-Apply` on their word.

## What happened

- Commit `5af246f` ("W102.2: the state tool refuses PowerShell 7; resolve and -Repos none fixed"),
  16 paths, the commit check `clean`.
- `git push origin main`: `3f9f1f4..5af246f  main -> main`, exit 0, the push check `clean`;
  `git ls-remote origin refs/heads/main` printed `5af246fb7af4d37e9c0fadeb823bf159865ccb65`, equal to
  `git rev-parse HEAD`.
- GitHub's run 48422626316 (`push`, head `5af246f`, created 2026-12-09T22:40:00Z, updated
  23:52:29Z) concluded `success`. Its log prints one summary line per suite: shared progress
  `249 case(s), 0 failure(s)`, ordered plan `148 case(s), 0 failure(s)`, signal judgement
  `364 case(s), 0 failure(s)`, and the other ten suites with 0 failures. The log holds no per-row
  line, so neither a `HOST-pwsh-refused` PASS line nor a SKIP line appears in it (a case-insensitive
  search for `skip`, `inconclusive` and `pwsh` found 5 lines, all of them check-suite-docs section
  lines, none from a suite row). The count decides it: the row counts no case when `pwsh` is not found, so a runner
  without `pwsh` gives 248; the run gave 249 with 0 failures, so the runner found `pwsh` and the row
  passed.
- `scripts/keel-release.ps1` with no `-Apply`: exit 0, `version 0.100.0`, `tag v0.100.0`, `release
  moved from 411f560fa1b4993f95302905ff0dc078d1a6f8d6 to 5af246fb7af4d37e9c0fadeb823bf159865ccb65`,
  `PREVIEW only - no ref was changed.` Shown to the operator in full.
- `scripts/keel-release.ps1 -Apply`, on the operator's word: exit 0, `411f560..5af246f  HEAD ->
  release`, `* [new tag] HEAD -> v0.100.0`, `RELEASED.` `git ls-remote origin refs/heads/main
  refs/heads/release refs/tags/v0.100.0` printed `5af246fb7af4d37e9c0fadeb823bf159865ccb65` for all
  three.
