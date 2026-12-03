# Delivery record - W98.0 (planning W98, delivered 2026-12-03)

**Phase:** W98.0 - Plan W98, "The repo scripts fixed: test suites, validator and plugins gate".
Kind `plan`, actor agent, owner `p-3f0f`.

## What was delivered

- `plan/workstreams/W98_the-repo-scripts-fixed.md` (new): the W98 spec. Three phases - W98.1 the
  plugins gate arms only on a whole Read and its suite is fixed (S0184, S0185, S0175, S0186, S0187);
  W98.2 the outward-guard suite's control and the hooks setting left alone (S0188, S0189); W98.3 the
  commit gate's version rule and non-ASCII names with a thirteenth suite, the suite count in prose,
  and the checkout move (S0195, S0200, D7). Decisions D1-D9; D1 decided by the operator.
- State: W98.1, W98.2 and W98.3 registered (actor agent, run orders 1-3, repos `keel`, owner
  `p-3f0f`), `enact-record.md`.
- `plan/prompts/W98.1-prompt.md` (new), registered on W98.1 with `revise-phase -PromptPath` (exit 0).
- Evidence: this phase declares no repos; its artifacts are `grounding.md`, `investigation.md`,
  `plan.md`, `act-log.md`, `verify-report-round1.md`, `verify-report.md`, `enact-record.md`.

## How it went

- **Investigate:** a live hook probe (`claude -p`, scratch folder) showed a refused Read reaches
  `PreToolUse` only and a shell read stops at 30000 characters; one question put to the operator, who
  chose option A on 2026-12-03 ("A, proceed with recommendation"): only a whole Read arms the gate.
  Four questions resolved by measurement and logged.
- **Plan review:** one round, 11 findings (2 in a measured fact), all answered as `plan.md` lists;
  the D7 scope call carried to the human gate.
- **Verify:** round 1 FAIL on C1 (the suite-count lines were 16, not 15; a control quoted in part),
  repaired; round 2 INCONCLUSIVE - C1-C7 PASS, C8's post-enact half INCONCLUSIVE by declaration.
  Iterations used: 2 of 3.
- **Human gate:** APPROVED 2026-12-03 ("A, proceed with recommendation"): the spec as written,
  including the checkout move (D7).
- **Enact:** the three rows registered, each `add-phase` exit 0.

## The post-enact half of W98.0-C8

**PASS.** After enact, `progress/phases/W98.<p>/phase.json` read with a Python loop gives W98.1 order
1, W98.2 order 2, W98.3 order 3, each actor `agent`, repos `['keel']`, owner `p-3f0f`, and each scope
equal to its section 4 cell; `tree` lists the three `planned` under W98. Both ways: no row in
section 4 is unregistered and no registered W98 phase besides W98.0 is absent from section 4.

## Items noted by the verifiers, answered

Round 1's four noted items were repaired before round 2 (`plan.md`, "Verify round 1"). Round 2's,
each answered here and not by editing the spec, since an edit would be a repair owing another verify
round; each W98 phase re-measures what it depends on at its grounding gate:

1. *"The last green run (47143312997)" is out of date*: `12c2368`'s own run 47173381129 has since
   succeeded with the same Node.js 20 annotation. The control still holds (the instrument reads the
   annotation); W98.3-C8 may cite either run.
2. *`test-shared-progress.ps1:1785` matches the title string `'ws twelve'`, not `$wsTwelve`*:
   correct; the line holds both and the hit is the string. It does not count the suites either way,
   so the 16/5 split stands.
3. *`Invoke-GitText` has a further caller at line 231 (`Initialize-RecordsPaths`)*: correct; the
   spec's list of its users was not meant as complete. W98.3 re-reads its callers before changing
   `Get-StagedFiles`.
4. *Three ranges a line off* (the switch help runs 16-21; `CLAUDE.md`'s bullets end at 34; the
   charter's sentence starts on line 4): noted; W98.1's closed-world check (C7) extracts the lines
   itself, so no check depends on these ranges.
5. *The probe removed only the `PATH` entries naming GitHub CLI, not all of `PATH`*: correct; section
   1's wording "blinds ... and `PATH`" means that removal. W98.2's runner is designed at its own plan
   gate.
6. *The spec is clean for public release*: no action.

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: unchanged - W98.1, W98.2 and W98.3 were registered by this phase as section 4
states them; W98.1 runs next, with its prompt written.
