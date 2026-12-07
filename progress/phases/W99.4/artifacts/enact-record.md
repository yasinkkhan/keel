# W99.4 - enact record

Act: commit the approved change set and push `main`; read GitHub's run of `suites.yml` for the
pushed commit; preview `scripts/keel-release.ps1`, and with it clean cut the release: branch
`release` and tag `v0.99.0` at the pushed commit.

Reversible: none - a later commit can revert the change on `main`, but the pushed tag `v0.99.0` and
the `release` branch's move are fetched by every install that updates from it and cannot be taken
back.
Observable: yes - `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.99.0` and
`gh run view 47716945365`.

Approved at the human gate on 2026-12-06 ("approve both, release if the preview is clean"), after
the change set, the verify reports of both rounds, the four auto-resolved questions (one correcting
another), the reviewer's escalated finding and the PowerShell 7 observation were shown, and the
release was described as irreversible.

- Commit `411f560` ("W99.4: worktrees, stamps with zones, status -Actionable"), 31 files: the 11
  product files and this phase's records under `progress/phases/W99.4/` up to the human gate. The
  commit gate ran in the hook and printed `clean`; `git status --porcelain` printed nothing after it.
- `git push origin main`: `3725a16..411f560  main -> main`, exit 0; the push gate printed `clean`.
- GitHub's run of `suites.yml` for `411f560`: run `47716945365`. A first `gh run watch` stopped on an
  HTTP 502 from GitHub's API while the run was in progress; a poll then read
  `411f560fa1b4993f95302905ff0dc078d1a6f8d6 completed success 2026-12-06T23:33:46Z
  2026-12-07T00:36:10Z suites: success`.
- `scripts/keel-release.ps1` (preview), exit 0: version `0.99.0`, tag `v0.99.0`, commit `411f560`,
  `release  moved from 79f8f249efd5942fd511695a64a7b32ce2015510 to
  411f560fa1b4993f95302905ff0dc078d1a6f8d6`, push `git push --atomic origin HEAD:refs/heads/release
  HEAD:refs/tags/v0.99.0`. Nothing else moved, so it was clean by the operator's condition.
- `scripts/keel-release.ps1 -Apply`, exit 0: its push gate printed `clean`; `79f8f24..411f560  HEAD
  -> release` and `* [new tag]  HEAD -> v0.99.0`.
- Read at once, before anything else was written or committed: `git ls-remote origin refs/heads/main
  refs/heads/release refs/tags/v0.99.0`, exit 0:

  ```
  411f560fa1b4993f95302905ff0dc078d1a6f8d6	refs/heads/main
  411f560fa1b4993f95302905ff0dc078d1a6f8d6	refs/heads/release
  411f560fa1b4993f95302905ff0dc078d1a6f8d6	refs/tags/v0.99.0
  ```

- No wrapper verb ran between the code commit and this reading, so the tree stayed clean for the
  release script; the enact gate is recorded after it.
