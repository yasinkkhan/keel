# W92.3 - plan

Phase: W92.3, the old folder switched off, run in the fresh project. Actor: agent. Repos: none, so
gate 4's artifact is `act-log.md`. Paths are from `~` and from the product; the old folder is
`../keel-records/keel` from the product and is the top of its own repo (the "old repo").

Scratch for this phase is `~/.keel/projects/keel/phases/W92.3/scratch/`, one of the four folders D8
leaves in place; raw command output goes there, and the artifacts here quote only what carries no
user folder path.

Revised after plan review round 1 (8 findings). The one escalated finding, C9's ordering clause,
went to the operator, who chose to amend it (2026-12-01, "proceed with recommendation"); they also
chose, the same day, that this phase push the product once rather than twice. Both are written as
dated Decision rows (D below), not as a SUPERSEDED line.

## Changes

### A. The old repo: rename and hook (D7), one local commit

1. `.githooks/pre-commit` (LF, ASCII): comment lines and an early exit added before the index
   check, so the file reads:

   ```sh
   #!/bin/sh
   # keel-records pre-commit: reference/INDEX.md must be current (W65 decision D7). Every other
   # validator stays with the product. The index script lives in the product, so a missing sibling
   # refuses here rather than letting a commit through unchecked.
   # Since W92.3 (2026-12-01) this folder is frozen: keel.json is renamed keel.json.frozen and keel's
   # project is in the product. With no keel.json there is no project for the index check to read
   # (keel-index.ps1 exits 91 there), so the hook says so and passes. A keel.json put back turns the
   # check on again.
   # Bypass only with --no-verify, and only when you mean it.
   if [ ! -f keel.json ]; then
     echo "pre-commit: no keel.json in this folder (frozen since W92.3), so the index check is skipped."
     exit 0
   fi
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "../../keel/plugins/keel-project/skills/keel-project-context/wrappers/keel-index.ps1"
   ...the rest unchanged...
   ```

   The `echo` line is the hook's own trace: a commit made with `--no-verify` does not print it, so
   C6 can fail (review finding 2). Edited with the Edit tool; CRLF pairs counted with `xxd` after the
   write (must be 0).
2. `git mv keel.json keel.json.frozen`.
3. `git add .githooks/pre-commit`; `git commit -F <message file>` with hooks active (no
   `--no-verify`, `core.hooksPath` untouched), output and exit code captured to scratch. C6 is
   decided by exit 0 **and** the `pre-commit: no keel.json in this folder` line in that output.
   Message, exactly:

   ```
   W92.3: this folder is frozen; keel's project is in the product

   keel.json is renamed keel.json.frozen, so keel-state.ps1 no longer
   resolves a project here (W92 D7). The pre-commit hook now passes when
   no keel.json is present, since its index check has no project to read,
   and says so on one line; a keel.json put back turns the check on again.

   Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
   ```

   Not pushed here (enact).

**Why this commit comes before verify, where the spec's enact line says "commit and push" at enact
(review finding 6):** C6, which is not `post-enact`, needs the commit to exist, and C1 and C2 need
the rename in place, so the spec is read as committing locally at implement and pushing at enact, as
W92.2 did. The local commit is undone by `git reset` before the push if the human gate rejects.

Done first, so that nothing can resolve the old folder and write the old state after its hash is
taken in B.

### B. The old state moved (D8)

1. A SHA-256 manifest of every file in the 205 folders to move (the 209 on
   `W92.2/phase-folders.txt` less W92.3, W93.0, W94.0, W95.0), written to scratch as
   `manifest-before.txt` (relative path and hash per line), with its file count.
2. `sha256sum ~/.keel/projects/keel/state.json`, written into `act-log.md` immediately before the
   move.
3. `mkdir -p ~/.keel/frozen/keel-records/phases`; `mv` `state.json` to
   `~/.keel/frozen/keel-records/state.json`; `mv` each of the 205 folders, by name from the list,
   into `~/.keel/frozen/keel-records/phases/`. Same volume, so each `mv` is a rename and moves no
   bytes. Left in place: `state.json.shared-2026-12-01` and the four shared-id folders.
4. The manifest re-taken at the new place (`manifest-after.txt`) and compared with `diff` (must be
   exit 0); the frozen `state.json` hashed again (must equal B2).

### C. The four local pointers (closed list)

1. **The product's memory notes** (`~/.claude/projects/<product slug>/memory/`): two new notes,
   adapted from the old folder's:
   - `repl-text-readers-normalise-line-endings.md`: the old note's body, plus a line saying keel
     work happens in the product repo (written as its full folder path in the local note) since
     2026-12-01, and its "CLAUDE.md trap 10" citation replaced by the product's
     `.claude/rules/shell-and-measurement.md` section "Line endings".
   - `worktree-sessions-in-the-keel-repo.md` (title and description name the keel repo, not the old
     one): opens with a line saying keel work happens in this repo, written as its full folder path,
     since 2026-12-01 (review finding 5); the `-Path` example names the product folder; the
     index-junction workaround kept; the hook-junction workaround replaced by a line that the
     product's hook needs none because it runs `scripts/check-suite-docs.ps1` from inside the repo,
     **marked as read from the hook text and not yet run in a worktree** (review finding 8); the
     git-word guard and idle-session points kept; the measured points marked as measured in the old
     folder on 2026-11-21.
   - `MEMORY.md`: one line added for each, ` - ` separated, no em dash.
2. **The old folder's memory notes**: a new note `keel-work-is-in-the-product.md` saying keel's
   project is in the product repo since 2026-12-01, this folder is frozen (`keel.json.frozen`, state
   at `~/.keel/frozen/keel-records/`), and a session opened here for keel work asks to be reopened
   in the product; one line for it added to that `MEMORY.md`.
3. **The product's `CLAUDE.local.md`** (untracked) rewritten to:

   ```
   # On this machine

   Keel's own project (its `keel.json`, `CHARTER.md`, `plan/`, `reference/` and `progress/`) is in
   this repo, at its top folder, since 2026-12-01: a session working on keel starts here. The private
   sibling repo `keel-records` holds keel's earlier records, frozen: its `keel.json` is renamed
   `keel.json.frozen`, its old state is under `%USERPROFILE%\.keel\frozen\keel-records\`, and
   nothing more runs there. This file is not tracked; `.git/info/exclude` names it.
   ```

   It does not contain the string `../keel-records/keel`, which C5 searches for.
4. **The old folder's `.claude/settings.json`**: no change. Both hook commands already run
   `${CLAUDE_PROJECT_DIR}/../../keel/scripts/...`; C5 re-reads it.

### D. The product: two dated Decision rows, index, local commit

1. Appended to the Decisions table of `plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md`
   (section 3), after D12; nothing else in the spec changes (the phase table and section 5 are not
   rewritten):

   - **D13**, 2026-12-01: W92.3-C9's handoff clause, written from D4, is amended to read: "the old
     folder's `git log --name-only` holds, in or after the commit carrying the spec append of W92.2's
     delivery record, a commit adding a file under `plan/handoffs/` whose `## Next` names the
     product, with `reference/INDEX.md` in the same commit, and that handoff's `Written:` stamp is
     later than W92.2's `record` verdict time in the old state". The rest of C9 stands. Reasoning
     opens **Decided by the operator**, 2026-12-01, approving option A put to them at W92.3's plan
     gate ("proceed with recommendation"); measured: one commit, `f7a61eb`, carries both, the
     handoff stamped 18:47:52 against the record verdict at 18:47:13; D4 asks for the handoff, its
     index rebuild and a commit, not a separate commit. Rejected: B, keeping the clause, which fails
     unless the handoff is re-committed after the fact; C, recording C9 failed.
   - **D14**, 2026-12-01: W92.3 pushes the product once, at enact, carrying the D13 and D14 rows,
     the index and W92.3's progress through enact. The record gate's commit (delivery record, the
     spec append, the index, the record verdict) is local and reaches `main` with the next push,
     W96's, which goes out next. Amends the section 4 row and the section 5 Enact line ("committed
     and pushed in the product at enact and at the record gate") for this phase. W92.3-C8's last
     clause, written with no decision behind it but naming both pushes by implication, reads: "and
     `git ls-remote` shows W92.3's enact commit on the product's `main` (`post-enact`); the record
     commit is checked by its own pre-commit and goes out with the next push". Reasoning opens
     **Decided by the operator**, 2026-12-01, approving option 1 put to them during W92.3's plan gate
     ("proceed with recommendation"), after measuring that each push to the product runs the full
     pre-push suite (12 suites, 1,284 cases, about an hour), and that W92.2's two pushes ran it
     twice on unchanged code. Rejected: two pushes as planned; pausing W92.3 for W96.
2. `reference/INDEX.md` rebuilt with `keel-index.ps1 -Write` from the product; line endings checked
   by byte count against each file's `eol` pin.
3. `act-log.md` finished (E) **before** this commit, so the commit check reads its final form
   (review finding 3); it records A3's hash but not this commit's own, which goes in the verify
   brief and the delivery record.
4. A local commit in the product, staged by path: the spec, `reference/INDEX.md` and every file the
   wrapper and this session have written under `progress/` for W92.3 (`git status --short progress/`
   lists them). The pre-commit runs `check-suite-docs.ps1 -CommitGate`; its output is captured to
   scratch for C8 (private-names section a ran line, refused nothing; user-path section refused
   nothing). Message, exactly:

   ```
   W92.3: C9 and the product push amended; gate artifacts to implement

   Two dated rows in the W92 spec's Decisions: D13 reads C9's handoff
   clause as "in or after" the commit carrying W92.2's delivery record,
   ordered by the handoff's Written stamp; D14 has W92.3 push the
   product once, at enact, its record commit going out with the next
   push. W92.3's grounding, investigation, plan and act log, and
   reference/INDEX.md rebuilt.

   Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
   ```

### E. Gate 4 artifact

`act-log.md` (`Done by: claude`, `Done on: 2026-12-01`, `Produced:` each file above), with the B2
hash, the manifest file count and the `diff` exit code, A3's commit hash and its hook exit code and
trace line.

## Commits after implement (review finding 4)

- **Enact commit, product**, staged by path: every file under `progress/` written by the verify,
  human and enact gates (`verify-report.md`, `enact-record.md`, `run.json` and the rest that
  `git status --short progress/` lists), through its pre-commit (output captured; answered in the
  delivery record for C8). Message, exactly:

  ```
  W92.3 enacted: the old records folder is switched off

  W92.3's verify report, enact record and progress through the enact
  gate. The old records repo is pushed.

  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  ```

- **Record commit, product**, local only (D14): `delivery-record.md`, the record verdict's progress,
  the spec section 5 append, `reference/INDEX.md`. Message, exactly:

  ```
  W92.3 delivered: delivery record in the W92 spec

  The old records folder is switched off: its keel.json renamed, its
  state frozen, this machine's pointers naming the product.

  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  ```

Commit messages are the project's history; none names a person or credits a view, and they publish
no requirement, date or figure beyond what the records hold (review finding 7). No other text leaves
the project: `Proposed lines: none`.

## Checks

The spec's W92.3-C1 to W92.3-C9 (section 5), with C9 read as D13 amends it and C8's last clause as
D14 amends it. C7 and C8's last clause are `post-enact`.

| Check | What decides it after this plan | Evidence produced by |
|---|---|---|
| C1 | `status` exit 91 in the old folder, 0 in the product | A2 |
| C2 | session start from the old folder prints no `keel:` line; from the product it does | A2 |
| C3 | frozen `state.json` hash equals `act-log.md`'s; no `state.json` in the projects folder; 205 folders frozen and gone, the four in place | B |
| C4 | `list` prints the `keel` row as shared | B3 |
| C5 | 9 notes and 9 index lines in the product; the two name the product; the old folder's note and line; no `../keel-records/keel` in `CLAUDE.local.md`; settings unchanged | C |
| C6 | A3's exit 0 and the hook's trace line in its captured output | A3 |
| C7 | post-enact: `ls-remote` on the old repo | enact |
| C8 | D4's commit check output; post-enact `ls-remote` showing the enact commit | D4, enact |
| C9 | the frozen state's JSON fields; the handoff in `f7a61eb` with its stamp against W92.2's record verdict (D13); the export file in the frozen W92.2 folder; `brief:` line in `status` (seen at grounding, re-run before delivery) | B, D1 |

## Enact (after the human gate)

- Old repo: `git push origin main`, carrying `f7a61eb` and A3's commit; settled with `git ls-remote
  origin refs/heads/main` equal to `HEAD`. It has no pre-push hook, so it returns at once.
- Product: the enact commit, then one `git push origin main` in the background (`env -u
  PSModulePath`; the pre-push runs `check-suite-docs.ps1 -Strict`, about an hour), settled with `git
  ls-remote origin refs/heads/main` equal to `HEAD`.
- Reversible: partial; Observable: yes.

## After record (not part of W92.3's change set)

W96 registered and placed first in the order (`add-workstream`, which creates its planning phase
W96.0, then `order -Id W96 -First`), as the operator chose: records-only pushes skip the twelve
suites, and the slow suites move to checks on GitHub (amending E3 D3 there). Then the handoff, the
index rebuild and a local commit.

## Order and undo

A, B, C, D in that order. Each step is a rename, a move or a file write, undone by its reverse:
`git reset` of A3's commit before the push (or `git revert` after), `mv` back from
`~/.keel/frozen/keel-records/`, the notes deleted or restored. Nothing is deleted anywhere.

## Out of scope

The frozen note at the old folder's top and the archive (W95); the open signals (W93); the second
machine (W94); anything under the product's `plugins/`; the old copy of the W92 spec (D10: not
written again); W96's own planning.
