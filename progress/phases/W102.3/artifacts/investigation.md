# W102.3 - investigation

What the amended plan needs that grounding did not settle: whether the new phase can time the suites
on GitHub's runner without touching `main`, what a branch push costs here, what "its usual time" is,
and how the amendment can be recorded under the fixed re-plan checks.

## 1. A run on GitHub's runner without touching `main`

- `gh run list --workflow suites.yml --event workflow_dispatch --limit 5` printed one run:
  46886633676, head branch `ci-trial`, `success`, 2026-12-02T12:58:59Z. So the route the workflow's
  header names (`gh workflow run suites.yml --ref <branch>`) has been used here once, on a branch,
  and the branch's run concluded.
- `git ls-remote origin 'refs/heads/*'` printed `main` (`be35e0c`) and `release` (`411f560`) only:
  `ci-trial` was deleted afterwards. Precedent for a temporary branch that is pushed, dispatched and
  removed.
- `.githooks/pre-push` (read whole, 7 lines) runs `check-suite-docs.ps1 -PushGate`, "every check
  except the suites". So pushing a temporary branch costs the push gate's seconds, not the hour of
  suites, and a push to a branch other than `main` starts no run (`suites.yml`: `on: push: branches:
  [main]`).

Conclusion: the new phase can run the suites, or a timing probe, on GitHub's `windows-latest` from a
temporary branch through `workflow_dispatch`, and delete the branch afterwards. The branch and its
run are public while they exist, and a run's log stays visible after the branch is deleted: that is
an outward act, put to the operator with the amendment (plan, "Put to the operator").

## 2. "Its usual time", re-taken

`gh run list --workflow suites.yml --limit 40` printed 15 runs. The twelve `push` runs on `main`
that concluded `success`, created to updated: 63, 62, 47, 58, 43, 39, 57, 45, 56, 54, 40 and 56
minutes (2026-12-02T14:24 to 2026-12-08T00:34). Range 39 to 63 minutes, as the prompt says. The
others: 48199308846 (`362760c`, `cancelled`, two attempts at 150 minutes), 46886633676 (dispatch on
`ci-trial`, 45 minutes) and 46866572997 (`push`, `failure`, 16 minutes, 2026-12-02T10:58).

## 3. How the amendment is recorded under the fixed checks

- Fixed check C1 requires the spec's diff to add lines only, outside the phase table. Amend mode
  says "Revise the phase table and the declared run order". The two are reconciled by appending: the
  amended table is a new, dated table appended at the end of section 4, below the original run-order
  paragraph, and the original table and paragraph stay as written.
- Line 3 ("Status: PLANNED - no phase delivered yet.") and line 14 (the `keel:phases` comment) are
  out of date and stay so: rewriting either breaks C1. Grounding measured that no script reads the
  `keel:phases` comment (only earlier planning verifiers compared it by eye), and the status line is
  stamped at close-out.
- This is the repository's first re-plan phase (grounding), so there is no earlier amended spec to
  copy.

## 4. Decisions the amendment touches

- **D1** (two phases, decided by the operator 2026-12-08) is amended by the operator's choice of
  2026-12-09 to repair the timeout in a phase of its own: W102 now has three delivery phases. Checks
  written from D1, by their `(from ...)` tags: W102.1-C7 (delivered, frozen), W102.2-C6 and
  W102.2-C8. Neither W102.2 check's wording depends on the number of phases: C6 names the versions
  and the changelog entry, C8 the paths W102.2 may touch, and the new phase's files will already be
  committed when W102.2 takes its diff against its own HEAD. Their text is unchanged, recorded by
  check id.
- **D6 and D14** (the suites keep the module analysis cache inside their scratch root; D14 decided by
  the operator 2026-12-08) are what the new phase's most likely repair would undo. The amendment does
  not decide that: removing the cache lines amends D14 and so goes to the operator, at the new
  phase's investigate or plan gate, with the measurement in hand. A repair that keeps the cache in
  the scratch root and makes it cheap leaves D14 standing.
- **D10** (no file under `plugins/` changes except the wrapper and `keel-workflow`'s `plugin.json`
  in W102.2) stands: the new phase changes nothing under `plugins/`, and a cause found in plugin code
  stops it for a re-plan rather than widening it.

## 5. Run order

W102.1 holds order 1 (delivered), W102.2 order 2, W102.3 order 3. Run orders are unique per
workstream. The new phase W102.4 takes order 4, and W102.2 moves from 2 to 5, so the next runnable
phase once W102.3 delivers is W102.4. No `-Needs`: W102.2 could begin its implementation without the
new phase; only its C9 needs a passing run, and run order already puts it after.

Positive control: the dispatch-history query in section 1 returned the one `workflow_dispatch` run
that exists (46886633676), so a query that printed no dispatch run would have meant none existed;
`git ls-remote origin 'refs/heads/*'` printed both live branches, `main` and `release`, so it would
have printed `ci-trial` had it remained. Broken-instrument output: a query with a wrong workflow name
prints nothing for both events, which section 2's fifteen rows rule out.

## 6. Correction after verify round 1

Grounding listed the two CI logs as not read, and took from W102.1's record that neither names a
suite. That holds for attempt 1 of run 48199308846 only. Attempt 2's log (the default for `gh run
view 48199308846 --log`) prints, 88 minutes into the step, `test-concurrent-writes` failing its row
`PAUSED-KILLED-within-the-wait` (17177 ms against a 10000 ms wait), then nothing for 61 minutes
until the cancellation. The amendment's D16, D17 and W102.4's block were repaired to say so.
