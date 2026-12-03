# W93.3 - investigation

Taken 2026-12-03 at `bfa5504`. Every reading cited here is listed, with what it printed, in
`grounding.md` beside this file. This file turns them into one verdict per signal, under spec D7:
fixed is PROMOTED (`-Addresses defect`), unwanted is REJECTED, not reproducible is UNREPRODUCIBLE,
live is re-filed; a signal only partly fixed, or fixed in one instance, is live.

Issue states, read live: `gh issue list -R yasinkkhan/keel-records --state open` printed 14 numbers,
148 149 150 153 156 157 158 159 160 161 164 165 166 167 - the same set as the 14 stored `issue`
values of this phase's signals. `gh issue list -R yasinkkhan/keel --state all` printed #1 to #8
CLOSED and #9 to #22 OPEN (W93.2's re-filings). `yasinkkhan/keel-records`: PRIVATE, not archived.

## Verdicts proposed

| Signal | Filed premise, in short | Re-measured at bfa5504 | Verdict proposed |
|---|---|---|---|
| S0139 | two outward-guard rows asserting gh is not named missing are uncontrolled, on a ground that holds only for a child process | still uncontrolled, and now four rows (G1, G2, G7, G9); the suite still starts the wrapper as a child | live: re-file |
| S0140 | a suite the validator runs re-points `core.hooksPath` in the clone it sits in, undoing a test fixture; seen when the release script ran `-Strict` before pushing | the re-point and the suite's run of it unchanged, nothing restores the setting; but the release script no longer runs `-Strict` (it reads GitHub's run), so the route the instance took is gone | live, premise partly refuted: re-file narrowed - see question 1 |
| S0141 | no skill says what reply form a harness will accept as approval of an outward act | no skill text on it (`auto mode`, `name the acts`, `permission`, `reply form` all 0) | live: re-file |
| S0144 | `resolve-signal -CloseIssue` exits 0 when the comment or close fails | unchanged: both failure messages then the arm's single `exit 0` | live: re-file |
| S0161 | a phase held by a need on another workstream never gets a prompt from any step | unchanged in substance; planning now says the prompt is written after the needed work delivers, but no step names who writes it; the handoff table owes a handoff at that boundary | live: re-file |
| S0162 | a git worktree of a project folder resolves as a different project | project name and index slug still taken from the folder name; no worktree handling anywhere | live: re-file |
| S0163 | a concluded project has no state saying so, so status still names its open work | no verb concludes a project; the `status` field is written once as `active` | live: re-file |
| S0164 | a fix to a committed but unreleased plugin version needs a second bump | the commit gate and the "last committed version" rule unchanged; nothing reads the last release tag | live: re-file |
| S0165 | planning a workstream another phase needs raises the revised-need warning for an unchanged need | any phase added after the need still counts as a revision; seen again in this project (`73a6740`) | live: re-file |
| S0166 | the verify binding warns on the epic ledger row a planning phase writes at its record gate | `Test-BindExempt` still has no epic row; seen again at W93.0's record gate | live: re-file |
| S0169 | `dispatch-close` misses a file a helper creates and removes inside the window, and no limit says so | the 0.92.0 known limits do not name it; no later entry does | live: re-file |
| S0170 | a shared project's committed patches lose their carriage returns, and keel gives the repo no rule against it | the wrapper neither reads nor writes `.gitattributes` | live: re-file |
| S0171 | the validator's line-ending section skips a tracked file whose name holds a non-ASCII character | section 13 still lists with plain `git ls-files` and `git diff --cached --name-only`; reproduced in a scratch repo | live: re-file |
| S0172 | the 0.96.0 changelog says a code-store lock timeout writes nothing, which a multi-project push can contradict | the clause stands at line 121, uncorrected in 0.97.0 and 0.98.0; the per-project lock unchanged | live: re-file |
| S0173 | nothing has checked whether removing history from the product dropped teaching examples; the skills are long | no record takes up the check; sizes unchanged (1264, 4028) | live: re-file (never pushed; resolved without `-CloseIssue`) |

Count: 15 rows. Proposed: 15 re-filed, S0140 narrowed if question 1 is answered as recommended.

## Where a verdict meets a recorded decision or a refuted premise

- **S0140's premise is partly refuted.** Its detail says the harm reached a release because "the
  release script ... runs -Strict before pushing". Since W96 (`keel-release.ps1` lines 21-24 and 37)
  the release reads GitHub's run of the suites and pushes through the pre-push hook's `-PushGate`,
  which skips the suites; on GitHub the suites run in a fresh checkout, where the re-point harms
  nothing. What still stands: running `test-signal-judgement.ps1`, alone or through a local
  `check-suite-docs.ps1 -Strict`, rewrites the `core.hooksPath` of the clone it lives in. Re-filing it
  narrowed departs from the filed premise, so C3 needs the operator's answer, timed before the
  implement gate. Put to the operator as question 1.
- **S0161 has partly changed around it**, without the defect moving: the planning skill now says the
  held phase's prompt "is written after the needed work delivers", and the handoff table owes a
  handoff where the next item is a phase with no prompt. Neither writes the prompt, so the premise
  stands and the re-filing states both. No departure, so no question.
- **S0141's harm is intermittent**: the same reply was accepted at W93.0's, W93.1's and W93.2's human
  gates (spec section 5's delivery records). The premise is that no skill says what reply form a
  harness accepts, and that holds; the re-filing says the refusal is intermittent. No departure.
- **S0173 holds no issue** (D5): it is re-filed in the public repo and resolved REFILED without
  `-CloseIssue`, and nothing is pushed to the old repo.

## Advisors

None dispatched: every reading is a direct file read, count or scratch run by this session, listed
in `grounding.md`.

Positive control: each absence was taken with an instrument shown to find a known-present term in
the same files - `positive control` 36 hits in 14 of the 23 plugin `.md` files under the flattened
search (beside S0141's and S0161's zeros); `known limits` 6 in `CHANGELOG.md` under the same
flattening (beside S0169's zeros); `exit 99` found at two lines of the wrapper (beside its absence
from `resolve-signal`); `core.quotePath=false` found at line 171 of the validator (beside its absence
from section 13); the one `gitattributes` line in the wrapper found by the same grep that shows no
read or write. Broken-instrument output: a search that failed to open its files prints 0 for the
control too, which none of these did.

## Operator answers

- **Question 1** (S0140: premise partly refuted - re-file narrowed, re-file as filed, or decline),
  put at this gate with three options, A recommended: re-file narrowed, stating only what still
  stands. Answer, given 2026-12-03 at 06:34 (-05:00; hook stamp `[06:34 SAPST]`, read back as
  2026-12-03T06:34:39-0500 by `date` on receipt): "proceed with recommendation". So S0140 is
  re-filed narrowed.

Split, final: 15 re-filed (S0139, S0140 narrowed, S0141, S0144, S0161, S0162, S0163, S0164, S0165,
S0166, S0169, S0170, S0171, S0172, S0173); none PROMOTED, REJECTED or UNREPRODUCIBLE.
