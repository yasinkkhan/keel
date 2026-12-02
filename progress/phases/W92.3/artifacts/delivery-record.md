# Delivery record - W92.3 (delivered 2026-12-01)

W92.3 - the old folder switched off, run in the fresh project. Actor: agent.

## What was delivered

The old records folder (`../keel-records/keel` from the product) is no longer a keel project: its
`keel.json` is renamed `keel.json.frozen` and its pre-commit passes, saying so on one line, when no
`keel.json` is present (commit `bac154a`, made through the hook). The old state and 205 old phase
folders are under `~/.keel/frozen/keel-records/`, moved byte for byte (8033 files, the same SHA-256
manifest before and after; the state's SHA-256 `b612635c...` taken just before the move and equal
after it). This machine's four pointers name the product: two memory notes added to the product's
memory folder, one to the old folder's, and the product's `CLAUDE.local.md` rewritten; the old
folder's settings still run the product's scripts. In the product, D13 (C9's handoff clause read as
"in or after") and D14 (one product push, at enact) were appended to the W92 spec, both decided by
the operator at this phase's plan gate.

## Gates

- Plan review: 8 findings in one round, all resolved; one escalated to the operator (C9, written
  from D4), answered as D13; the operator also chose one push instead of two (D14).
- Verify, one round: C1 to C6 and C9 PASS on the verifier's own re-runs; C7 and C8's push clause
  INCONCLUSIVE as post-enact. `verify-report.md`.
- Human gate: APPROVED 2026-12-01 ("proceed with recommendation").
- Enact: both pushes. `enact-record.md`.

## Post-enact checks, answered

- **W92.3-C7**: PASS. The old records repo's push exited 0, `0c8725e..bac154a  main -> main`;
  `git ls-remote origin refs/heads/main` printed `bac154ac2cb58e8fe4fff4b358553c22520130fd`, equal
  to its `HEAD`.
- **W92.3-C8**, as D14 amends it: PASS. The enact commit `a6c8589` passed its pre-commit (private
  names: a ran line over 6 staged paths, nothing refused; user paths: 0 refused; `clean`), as did
  `f7ec693` at implement (18 staged paths). The product's push ran from 19:32:54 to 20:29:57, its
  pre-push `-Strict` printing `clean` with every suite at 0 failures, and `a036008..a6c8589  main ->
  main`, exit 0; `git ls-remote origin refs/heads/main` printed
  `a6c85899196d6aea874fde7afa4bed89758037ee`, equal to `HEAD`. The record commit after this file
  goes out with the next push (D14).

## Items the verifier noted

- The old repo's `f7a61eb` was unpushed: it went out with `bac154a` in the old repo's push (C7).
- The verify report carried two em dashes from the brief's template shape: replaced with ` - ` in
  its heading and Overall line before the verify verdict was recorded; no other text changed.

Evidence: `act-log.md` (no declared repos); commits `bac154a` (old records repo) and `f7ec693`,
`a6c8589` (product).

Docs impact: none

Remaining phases: no phases remain

W92's close-out follows in this project, reading the frozen `friction-export.txt` for W92.0 to
W92.2 (D9). Then W96, registered first in the order after this record: records-only pushes skip the
suites and the slow suites move to checks on GitHub.
