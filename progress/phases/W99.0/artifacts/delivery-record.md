# Delivery record - W99.0 (planning W99, delivered 2026-12-04)

**Phase:** W99.0 - Plan W99, "The state tool, its hooks and its hand-offs fixed". Kind `plan`, actor
agent, owner `p-3f0f`.

## What was delivered

- `plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md` (new): the W99 spec. Four
  phases - W99.1 signal records and their issues, and two release notes corrected (S0191, S0204,
  S0201, S0198); W99.2 needs, held prompts and the epic ledger (S0196, S0192, S0197); W99.3 a
  project's end and the patches a shared project commits (S0194, S0199); W99.4 worktrees, stamps and
  the session hook, then the release (S0193, S0183, S0178). Decisions D1-D14; D1, D2 and D14 decided
  by the operator.
- State: W99.1, W99.2, W99.3 and W99.4 registered (actor agent, run orders 1-4, repos `keel`, owner
  `p-3f0f`), `enact-record.md`; committed and pushed as `9b8b411`.
- `plan/prompts/W99.1-prompt.md` (new), registered on W99.1 with `revise-phase -PromptPath`.
- Evidence: this phase declares no repos; its artifacts are `grounding.md`, `investigation.md`,
  `plan.md`, `act-log.md`, `verify-report-round1.md`, `verify-report.md`, `enact-record.md`.

## How it went

- **Investigate:** two advisors (stamp readers; status lines and the project status field), a
  worktree probe and a line-ending probe in scratch. One question put to the operator, answered
  2026-12-04 ("proceed with recommendation"): new stamps carry an offset, the two published times in
  UTC; S0205 and S0206 stay out (D1, D2). Five questions resolved by measurement and logged; the
  first one's answer said `git check-attr text` printed nothing with no rule, which plan review
  corrected to `text: unspecified` (the spec carries the corrected value).
- **Plan review:** one round, 18 findings (7 in a measured fact), all answered as `plan.md` lists.
  One escalated: this repo is public and committed progress files already carry the offset, so the
  first question's "nothing about your zone leaves the machine" held for issue bodies only (friction
  noted). Put to the operator, answered "proceed with recommendation": committed stamps in UTC,
  displays in local time (D14).
- **Verify:** round 1 FAIL on C3 (three checks "unmeasured" with no reason) and C4 (two prose checks
  covering no requirement row), repaired; round 2 INCONCLUSIVE - C1-C7 PASS, C8's post-enact half
  INCONCLUSIVE by declaration. Iterations used: 2 of 3.
- **Human gate:** APPROVED 2026-12-04 ("proceed with recommendation"), read at 13:20 -05:00: the spec
  as written, D3-D13 included.
- **Enact:** the four rows registered, each `add-phase` exit 0; committed `9b8b411` and pushed
  (`git ls-remote origin refs/heads/main`: `9b8b4111...`).

## The post-enact half of W99.0-C8

**PASS.** After enact, `progress/phases/W99.<p>/phase.json` read with a Python loop gives W99.1 order
1, W99.2 order 2, W99.3 order 3, W99.4 order 4, each actor `agent`, repos `['keel']`, owner `p-3f0f`,
and each scope equal to its section 4 cell (`scope-equal= True` four times). Both ways: no row in
section 4 is unregistered, and `ls progress/phases/` lists no W99 phase besides W99.0-W99.4.

## Items noted by the verifiers, answered

Round 1's noted items were repaired before round 2 (`plan.md`; the five are listed in the iteration
2 detail). Round 2's, each answered here and not by editing the spec, since an edit would be a repair
owing another verify round; each W99 phase re-measures what it depends on at its grounding gate:

1. *Section 1 quotes `keel-run-phase` line 545 with its closing bold marker moved*: the words match;
   noted, no action.
2. *S0194's "no line writes `'concluded'`" has a weak control*: correct, the hit on line 5670 shows
   the search reads the file, not that it would find `'concluded'`. W99.3's grounding re-measures
   with a control that holds the word (the change itself adds it).
3. *W99.4-C2's and C3's "broken instrument" texts describe a wrong repair; four checks keep a bare
   "Unmeasured today." beside another form*: correct; each still carries a valid form (C3 PASS).
   W99.4's plan gate may sharpen them.
4. *The `resolve-signal` arm has another `exit 0` (line 9725), for a resolution recorded as an
   instance fix only*: correct; it returns before any `-CloseIssue` path, so W99.1-C1's claim holds
   for the closing paths. W99.1's grounding names it.
5. *`grounding.md` names the repo owner's GitHub login and `p-3f0f`*: both are already public, in
   the repo's URL and in every committed progress file; the private-names check passed at commit.
   No action.

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: unchanged - W99.1 to W99.4 were registered by this phase as section 4 states them;
W99.1 runs next, with its prompt written.
