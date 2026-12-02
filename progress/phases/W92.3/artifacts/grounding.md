# W92.3 - grounding

Taken 2026-12-01, from the product, before any change. Paths are written from `~` and from the
product; the old records folder is `../keel-records/keel` from the product.

Measured:

- `status` from the product: exit 0, `next: W92.3` with `brief: plan/prompts/W92.3-prompt.md`; W93
  and W94 wait on W92, W95 on W93 and W94; one person registered, owner of every phase.
- `~/.keel/projects/keel/` holds `phases/`, `state.json` (3067256 bytes, modified 2026-12-01 18:47)
  and `state.json.shared-2026-12-01`. `~/.keel/frozen/` does not exist (`ls` exit 2): W92.2's step 1
  found the four shared-id folders empty and so moved nothing and made no folder.
- `~/.keel/projects/keel/phases/` holds 209 folders; `diff` of the sorted live listing against the
  sorted, CR-stripped `W92.2/phase-folders.txt` (209 lines) exit 0, no difference. The list holds
  W92.3, W93.0, W94.0 and W95.0 (`grep -cxE` over the four ids: 4), and each of the four folders is
  empty (`ls -A`).
- `W92.2/` in the old phase folders holds `friction-export.txt` and `delivery-record.md`, among 18
  entries.
- The old records repo (`../keel-records/keel`, its own top folder): clean tree; `HEAD` `f7a61eb`
  "W92.2 delivered: keel's fresh project is in the product", one commit ahead of `origin/main`;
  `git ls-remote origin refs/heads/main` = `0c8725e...`, so `f7a61eb` is unpushed. `core.hooksPath`
  is the repo's own `.githooks`.
- `f7a61eb` holds four files: the E3 document, the W92 spec (W92.2's delivery record appended), a new
  handoff `plan/handoffs/keel-work-now-happens-in-the-product-repo-keel-f.md` and
  `reference/INDEX.md`. The handoff is stamped `Written: 2026-12-01T18:47:52`, `State revision:
  2026-12-01T18:47:49`, and its `## Next` says keel work now happens in the product repo
  (`../../keel` from there). There is no separate later commit for the handoff: it is in the same
  commit as the spec append (taken up at investigate, against W92.3-C9's wording).
- Old `.githooks/pre-commit`: 13 lines, LF (0 CRLF pairs by `xxd`), pinned `eol: lf`; it runs the
  product's `keel-index.ps1` and exits 1 on any non-zero code. `keel.json` and
  `.claude/settings.json` are pinned `eol: lf`.
- Old `.claude/settings.json`: two hook commands, the plugins gate and session start, each
  `${CLAUDE_PROJECT_DIR}/../../keel/scripts/<script>.ps1`.
- Memory folders (`ls`): the product's holds 7 notes besides `MEMORY.md`; the old folder's 9, the two
  extra being `repl-text-readers-normalise-line-endings.md` and `worktree-sessions-in-keel-records.md`,
  each with a line in the old `MEMORY.md`. Neither `MEMORY.md` holds a CRLF pair.
- The product's `CLAUDE.local.md` (untracked, named in `.git/info/exclude`, LF) says a session
  working on keel starts in `../keel-records/keel`.
- The product's `.githooks/pre-commit` runs `scripts/check-suite-docs.ps1` by a path relative to the
  repo top, so it runs in a worktree of the product too (the old folder's hook does not).
- Broken-case readings, before the change: `list` prints `keel   197/209 phases delivered` (C4);
  `status` from the old folder exit 0, `KEEL: keel - keel - the tooling itself`, `phases: 209` (C1);
  `keel-session-start.ps1` run from the old folder exit 0 and prints `keel: 30 open signal(s)
  awaiting triage...` (C2's broken case), and from the product exit 0 with the same line (C2's
  control).
- `~/.keel/private-names.txt` exists, 68 lines (C8 can print a ran line).

Not read:

- The old `state.json`'s content and its SHA-256: taken at investigate (C9's reads) and just before
  the move (C3), since a hash taken now would be the same file but is owed at the move.
- The content of the 205 old phase folders: they move whole and byte for byte; nothing in them is
  read or changed.
- `state.json.shared-2026-12-01`: D8 leaves it in place; nothing here reads it.
- The old folder's other files (`CLAUDE.md`, `CHARTER.md`, `docs/`, `record/`): out of scope; the
  frozen note at its top is W95's.
- Other machines' copies (E1 D9).
