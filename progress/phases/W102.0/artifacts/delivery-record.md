# Delivery record - W102.0

Planning phase for W102, "Six open defects fixed in the repo scripts and the state tool". Delivered
2026-12-08.

## What was delivered

- `plan/workstreams/W102_six-open-defects-fixed.md` (new): the spec, planning two delivery phases
  over the six signals W101.1 confirmed (S0205, S0206, S0208, S0211, S0212, S0213): W102.1, the
  plugins gate, section 6 of the commit check and the suites' cache, with no release; W102.2, the
  state tool under PowerShell 7, the resolve message and `-Repos none`, ending in keel-workflow
  0.92.0 and marketplace 0.100.0. Decisions D1 to D13.
- The state rows for W102.1 and W102.2, registered at enact (see `enact-record.md`).
- `plan/prompts/W102.1-prompt.md` (new): the one prompt, for the next runnable phase, registered with
  `revise-phase -Phase W102.1 -PromptPath plan/prompts/W102.1-prompt.md` (exit 0). Its checks are
  the spec's W102.1-C1 to C8, copied verbatim (a Python substring test: True, 5879 characters).
  W102.2's prompt is written when W102.1 delivers.
- `reference/INDEX.md`, rebuilt.

## How it went

- The operator chose W102's shape at the investigate gate, 2026-12-08T09:44:14-05:00 ("proceed with
  recommendation", option A: two phases, the PowerShell 7 refusal, four of the five gate shapes
  closed); recorded as D1, D2, D4, D7 and D9.
- Plan review round 1: 14 findings, one escalated. The escalation, whether the PowerShell 7 refusal
  makes the release a breaking change, was put to the operator as Q2 and answered at
  2026-12-08T10:08:09-05:00 ("proceed with recommendation", option A: keep the minor numbers and ship
  the refusal as a tightening with its cited failure and migration); recorded as D12.
- Plan review round 2: 8 findings, among them a private project name in the draft and a changelog
  citation the history check would refuse; each repaired, and the two escalations answered by
  changing the plan rather than by a question (D8 no longer tightens; the operator's name on the
  decision rows is what the spec template requires). The `perl -pi` gap it found was folded in as
  D13. How each finding of both rounds was answered is at the end of `plan.md`.
- One verify round, INCONCLUSIVE with no check failed: W102.0-C1 to C7 PASS; C8's first half PASS,
  its second half post-enact by declaration.
- The operator approved at the human gate on 2026-12-08T11:33:06 ("proceed with recommendation",
  option A, D13 included).

## Post-enact: W102.0-C8, second half

PASS. The registered rows equal the spec's section 4 rows, both ways: a Python read of
`progress/phases/W102.1/phase.json` and `progress/phases/W102.2/phase.json` against each scope cell
extracted from section 4 gives scope equal True for both, actor agent, runOrder 1 and 2, repos
`['keel']`, kind absent (deliver). `keel-state.ps1 tree` lists W102 with exactly W102.0, W102.1 and
W102.2, and section 4 holds exactly the rows W102.1 and W102.2.

## Items the verify report noted, answered

1. W102.2-C2's broken-instrument form names the instrument (a row that runs only `pwsh` cannot tell a
   refusal from a broken fixture) without what it prints. The check's own assertion supplies it: the
   same `revise-phase` under `powershell.exe` exits 0 with `created` unchanged, so a broken fixture
   shows as a non-zero exit or a moved stamp there. No edit; W102.2's verifier runs it.
2. `plan.md` gave the scope as a reference to section 4, not the literal text: `enact-record.md`
   writes both commands out in full as run, and C8's second half above compares them character for
   character.
3. Section 1's "clean" push-gate reading: the verifier's run reported `reference/INDEX.md is stale`,
   from the then-uncommitted spec; the index is rebuilt in this phase's commit. The section 6 line it
   re-took was identical.
4. The public-repository sweeps found no private-names entry and no user folder path in the spec.

None of these edits anything the verifier read, so no further verify round is owed.

## Questions the ledger holds

Question 1's recorded answer says the `pwsh` search found "eight lines"; it found nine (plan review
round 2). The ledger is not edited; the figure is corrected in `investigation.md` and in the spec's
section 1, and the answer's conclusion is unchanged.

Docs impact: none

Remaining phases: unchanged
