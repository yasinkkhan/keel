# Delivery record - W102.4 (GitHub's run of the suites passing again, delivered 2026-12-09)

## What was done

Since `362760c`, GitHub's run of `.github/workflows/suites.yml` on `main` was cancelled at its
150-minute limit (run 48199308846, both attempts). W102.4 timed it on GitHub's runner from a
temporary branch `ci-timing`, found the cause, repaired it under `scripts/`, ran the repaired tree
there, deleted the branch, and pushed the repair to `main`, whose run passed.

- **Diagnosis, run 48301076043** (`workflow_dispatch`, `ci-timing`, head `a507a67`, cancelled by
  this session after the probe and three suites had settled the cause). On the runner (`Image:
  windows-2025-vs2026`, 264 modules), a child `powershell.exe` start took 22.94 to 25.68 s in every
  probe condition (default cache, the user folder moved with and without the scratch cache, a seeded
  copy of a partial default cache), and 0.54 to 0.55 s only after one child had run its lookups and
  waited 15 s, which saved a 1678137-byte cache against the 293640 bytes short children saved.
  `test-quarantine` took 301 s there (`SUITE test-quarantine end ... seconds=301`) and
  `test-outward-guard` 1,281 s; `test-quarantine` took 20 s here (a local timing, which varies from
  run to run: 16 s in the baseline below, about 30 s in the verifier's run with the warming).
- **Cause:** the eleven suites that point `PSModuleAnalysisCachePath` into their scratch root (D6,
  D14) gave every child a fresh cache file that no child saved whole, so on the runner every wrapper
  call in them re-analysed 264 modules, about 24 s each. Why the runs before `362760c` were fast was
  not measured (`investigation.md`, "Not measured").
- **Repair:** each of the eleven suites defines `Initialize-ScratchModuleCache` just after its
  `Set-StrictMode` line and calls it after each of its 17 `$env:PSModuleAnalysisCachePath = ...`
  lines; once per cache path it starts one child that runs the probe's lookups and waits 15 s. The
  cache path, its scratch root and its place before every `USERPROFILE` move are unchanged, so D14
  and D6 stand (D17). A rule in `.claude/rules/powershell-scripts.md` records the trap.
- **Repaired tree on the branch, run 48330164867** (`workflow_dispatch`, head `537c90b`, whose
  `scripts/`, `.claude/rules/` and `.github/` equal the commit's): `success`, 14:57:09Z to
  15:46:36Z, 49 minutes. Branch deleted on the operator's word before verify.
- **Here:** the eleven suites passed before (`672a098`) and after the change with equal case counts:
  commit-gate 38, concurrent-writes 27, dispatch-check 51, items 67, ordered-plan 145, outward-guard
  46, private-names 77, quarantine 7, rule-hooks 99, shared-progress 244, signal-judgement 361; all
  0 failures (`plan.md`).
- **Gates:** one plan review round (5 findings, resolved in `plan.md`), one verify round (C1 to C6
  PASS, C7 INCONCLUSIVE by its post-enact declaration, `verify-report.md`); approved by the operator
  at the human gate on 2026-12-09.

## Evidence

- keel: commit `27a085a` ("W102.4: suites warm their scratch module cache once, so GitHub's run
  finishes"), pushed to `main`; the change is `changes-keel.patch` beside this file.

## W102.4-C7 (post-enact)

**PASS.** `git ls-remote origin refs/heads/main` printed `27a085a80d405904d1459e24c04e2233a098221e`,
the pushed commit. `gh run view 48359107599 --json event,headBranch,headSha,status,conclusion,createdAt,updatedAt`:
`push`, `main`, head `27a085a...`, `conclusion` `success`, created 2026-12-09T17:14:12Z, updated
18:26:18Z: **72 minutes**, within D18's 75. Its log reports every suite with 0 failures and ends
`clean`.

**The margin is thin.** The same tree took 49 minutes on the branch and 72 on `main`, three minutes
under the bound; the twelve runs before `362760c` took 39 to 63. What made this run 23 minutes slower
than the branch run was not measured (the two ran on different runners hours apart). A run on `main`
that crosses 75 minutes would read as "not its usual time" under D18 while still finishing well
inside the 150-minute limit. Recorded as friction on W102.4 for close-out.

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: unchanged. W102.2 runs next; its W102.2-C9 needed a passing run on `main`, which
run 48359107599 is. Its prompt is written at this gate: `plan/prompts/W102.2-prompt.md`.

## Items the verifier noted

- Local suite timings differ between runs and between records (test-quarantine 20 s, 16 s, about
  30 s): answered above by labelling every local timing as local; nothing the checks rest on uses a
  local timing.
