# W92.3 - act log

Done by: claude
Done on: 2026-12-01

Paths are from `~` and from the product; the old folder is `../keel-records/keel` from the product,
the top of its own repo. Raw output is in this machine's scratch folder for the phase
(`~/.keel/projects/keel/phases/W92.3/scratch/`), not committed.

## A. The old repo: rename and hook (D7)

- `.githooks/pre-commit`: four comment lines and an early exit added before the index check; when
  `keel.json` is absent it prints `pre-commit: no keel.json in this folder (frozen since W92.3), so
  the index check is skipped.` and exits 0. 0 CRLF pairs (`xxd`), no non-ASCII byte (`LC_ALL=C grep
  -c '[^ -~]'` printed 0). Pinned `eol: lf`.
- `git mv keel.json keel.json.frozen`, exit 0.
- Commit `bac154a` "W92.3: this folder is frozen; keel's project is in the product", made with
  `git commit -F <message file>`, no `--no-verify`; `core.hooksPath` read just before it was the
  repo's own `.githooks` (unchanged). Exit 0. Its output holds the hook's line `pre-commit: no
  keel.json in this folder (frozen since W92.3), so the index check is skipped.` and `2 files changed,
  8 insertions(+)`, `rename keel.json => keel.json.frozen (100%)`. Not pushed (enact). The old repo's
  `main` is now `bac154a` on `f7a61eb`, two commits ahead of the remote's `0c8725e`.

## B. The old state moved (D8)

- To move: the 209 names in the old `W92.2/phase-folders.txt` less W92.3, W93.0, W94.0 and W95.0:
  205 names (`grep -vxE` over the CR-stripped list, `wc -l`).
- Manifest before: SHA-256 of every file in the 205 folders, relative paths: 8033 files, in 1856
  folders (the 205 and their subfolders).
- SHA-256 of `~/.keel/projects/keel/state.json`, taken at 2026-12-01T19:18:32, immediately before the
  move:

  `b612635c3f3669dbe39278f2b68053069877554dbbd997d8d50415beba6a60ab`

- `mv` of `state.json` to `~/.keel/frozen/keel-records/state.json`, exit 0; `mv` of each of the 205
  folders into `~/.keel/frozen/keel-records/phases/`, 0 failures.
- After: `~/.keel/projects/keel/` holds `phases/` and `state.json.shared-2026-12-01`;
  `~/.keel/projects/keel/phases/` holds W92.3, W93.0, W94.0, W95.0 only;
  `~/.keel/frozen/keel-records/phases/` holds 205 folders.
- Manifest after, taken at the frozen place: 8033 files in 1856 folders; `diff -q` against the
  manifest before exit 0. SHA-256 of the frozen `state.json`: the same value as above.

## C. The four local pointers

1. The product's memory folder: added `repl-text-readers-normalise-line-endings.md` and
   `worktree-sessions-in-the-keel-repo.md`, each opening with a line that keel work happens in the
   product repo (named by its full folder path in the local note) since 2026-12-01; the first's rule
   citation now names the product's `.claude/rules/shell-and-measurement.md`, "Line endings"; the
   second's hook point is marked as read from the hook text and not yet run in a worktree. Two lines
   appended to its `MEMORY.md`.
2. The old folder's memory folder: added `keel-work-is-in-the-product.md`; one line appended to its
   `MEMORY.md`.
3. The product's `CLAUDE.local.md` (untracked) rewritten: keel's project is in this repo since
   2026-12-01 and a session working on keel starts here; the private sibling repo `keel-records`
   holds the earlier records, frozen.
4. The old folder's `.claude/settings.json`: not changed.

## D. The product

- `plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md`: two rows appended to section 3,
  D13 (C9's handoff clause, decided by the operator) and D14 (one product push, at enact; C8's last
  clause), nothing else changed.
- `reference/INDEX.md` rebuilt; committed locally with the spec and W92.3's `progress/` files. That
  commit's hash and its check output are given in the verify brief and the delivery record, since
  this file is inside it.

Produced:

- `../keel-records/keel/.githooks/pre-commit` (changed), `../keel-records/keel/keel.json.frozen`
  (renamed from `keel.json`), commit `bac154a` in the old repo
- `~/.keel/frozen/keel-records/state.json` and `~/.keel/frozen/keel-records/phases/` (205 folders,
  moved)
- the product's memory folder: `repl-text-readers-normalise-line-endings.md`,
  `worktree-sessions-in-the-keel-repo.md`, `MEMORY.md` (two lines)
- the old folder's memory folder: `keel-work-is-in-the-product.md`, `MEMORY.md` (one line)
- the product's `CLAUDE.local.md`
- the product's `plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md` (D13, D14) and
  `reference/INDEX.md`
- `progress/phases/W92.3/artifacts/`: `grounding.md`, `investigation.md`, `plan.md`, this file
