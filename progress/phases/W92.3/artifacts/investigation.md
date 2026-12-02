# W92.3 - investigation

Taken 2026-12-01, from the product. No advisor was dispatched: each question below was settled by a
direct read or command.

## 1. The old state's last writes (for W92.3-C9)

`~/.keel/projects/keel/state.json` read as JSON (PowerShell `ConvertFrom-Json`; `nodes` and
`phases` are arrays keyed by `id`): node W92 `status=DELIVERED`, node W73 `DELIVERED`; nodes W93,
W94, W95 `ABANDONED`, each with an `abandonedReason` naming keel's fresh project in the product repo;
phases W73.5 and W92.3 `stage=abandoned`, each with an `abandonedReason` (W73.5's names W94). The
state's `updated` is 2026-12-01 18:47:49. W92.2's `record` gate is `DONE` at 2026-12-01T18:47:13.

## 2. The handoff and W92.3-C9's ordering clause

C9 asks for "after the commit carrying W92.2's delivery record, a commit adding a file under
`plan/handoffs/` ... with `reference/INDEX.md` in the same commit". Measured in the old records repo:
there is one commit, `f7a61eb`, which carries the spec append of W92.2's delivery record, the E3
ledger amendment, the new handoff `plan/handoffs/keel-work-now-happens-in-the-product-repo-keel-f.md`
and `reference/INDEX.md`. No later commit exists (`HEAD` is `f7a61eb`, tree clean). The handoff is
stamped `Written: 2026-12-01T18:47:52`, after the record verdict (18:47:13) and after the state's
last write (18:47:49), and its `## Next` names the product (`../../keel` from there).

So what C9's clause exists to establish holds: the handoff was written after W92.2's record verdict,
it names the product, and the index rebuild is in the commit that adds it. Its literal shape, a
second commit after the one carrying the delivery record, does not: the record session put both in
one commit. D4 asks for "the old project's handoff naming the fresh project, its index rebuild and
commit" and does not ask for a separate commit, so no decision is contradicted; the clause predicted
a commit shape. Route: a dated `SUPERSEDED` line beneath C9's declaration in the spec (keel-orchestrator,
"A check or control measured wrong, with no decision behind it"), its replacement reading "in or
after", with the handoff's `Written:` stamp later than W92.2's record verdict as the ordering
evidence. Shown at the human gate; the verifier re-takes the measurement.

## 3. What the move leaves alone

- Signals are stored under `~/.keel/signals/` (`$SignalsHome` in the wrapper), not in the state, so
  moving the old `state.json` does not hide the 30 open signals from W93.
- `list` reads a projects-home folder's `state.json` first and `state.json.shared-*` only when it is
  absent (`Read-KnownProject`), so the move is what turns the `keel` row to its shared form (C4).
- The product's own writes go to `progress/`; the four shared-id folders under
  `~/.keel/projects/keel/phases/` hold W92.3's per-machine scratch and dispatch readings (D8), and
  stay.

## 4. Session start from the old folder after the rename (for W92.3-C2)

`scripts/keel-session-start.ps1` prints its `keel:` signals line only when `Test-SessionOnKeel` is
true: the working folder is the product or under it, or the nearest `keel.json` walking up declares
a repo resolving to the product. The old folder is a sibling, not under the product. With its
`keel.json` renamed, the walk goes on to its parents: `ls` of `keel.json` in the old repo's parent,
in the projects root and in the user folder each exit 2. Expected: no line. Measured only after the
rename, at verify.

## 5. The hook change

Git runs `pre-commit` from the repo's top folder; the existing hook's relative path
`../../keel/plugins/...` works only from there, and it ran on every past commit (the last,
`f7a61eb`, at 18:48). So a test `[ -f keel.json ]` in the hook reads the top folder. The change:
exit 0 before the index check when `keel.json` is absent; otherwise run it as now. The file stays
LF and ASCII (pinned `eol: lf`).

## 6. Where the old repo's push goes

`origin` is a GitHub repo named `keel-records`; `gh repo view --json visibility` prints
`PRIVATE`, not archived. Its `main` is at `0c8725e` on the remote, so the push carries `f7a61eb`
(W92.2's record commit) and this phase's commit.

## 7. The two memory notes the product lacks

`repl-text-readers-normalise-line-endings.md` names no folder; it cites "CLAUDE.md trap 10", which
is the old folder's working rules. The product's line-ending rules are in
`.claude/rules/shell-and-measurement.md`, section "Line endings". Adapted: that citation, and a line
naming the product folder as where keel work happens.

`worktree-sessions-in-keel-records.md` describes a worktree of the old repo. For the product: the
wrapper and `keel-index.ps1` still take the project's name from the folder's leaf, so the `-Path` and
junction workarounds carry; the hook-junction workaround does not, because the product's
`.githooks/pre-commit` runs `scripts/check-suite-docs.ps1` by a path inside the repo, present in a
worktree too (read from the hook text, not run in a worktree). Adapted as a new note named for the
product, the measured parts marked as measured in the old folder on 2026-11-21.

Positive control: each absence above was checked against a presence the same instrument reads. The
three `ls` of `keel.json` above the old folder (exit 2) beside `ls` of the old folder's own
`keel.json` (present, listed at grounding); the JSON read that found no `abandonedReason` on W92 and
W73 found one on W93, W94, W95, W73.5 and W92.3 in the same pass; the search for a later handoff
commit (`git log` from `HEAD`, which is `f7a61eb`) is the same listing that shows `f7a61eb` holding
the handoff file (`git show --name-only`). The four empty shared-id folders were read with `ls -A`,
which lists W92.2's 18 entries in its folder.
