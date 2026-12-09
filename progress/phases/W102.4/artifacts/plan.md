# W102.4 plan - GitHub's run of the suites passing again

Phase W102.4; spec `plan/workstreams/W102_six-open-defects-fixed.md` section 5 (W102.4 block), D14
to D19; prompt `plan/prompts/W102.4-prompt.md`; facts from `grounding.md` and `investigation.md`
beside this file.

## What the investigation found (short)

On GitHub's runner (264 modules) every child `powershell.exe` start costs about 24 seconds unless
the module analysis cache it reads was saved whole; short-lived children save it only in part. Since
`362760c` the eleven suites point every child at a fresh cache file in their scratch root that no
child saves whole, so every wrapper call in them costs about 24 seconds there (run 48301076043:
`test-quarantine` 301 s there against 20 s here; `test-outward-guard` 1281 s). One child that runs the
probe's lookups (a missing command, `ConvertTo-Json`, `Get-FileHash`) with the user folder moved and
then waits 15 seconds saved the cache whole (1678137 bytes), and starts after it took 0.54 to 0.55 s
on the runner (probe condition E).

## Changes

1. **The eleven suites that hold the cache line** gain one helper each, defined once near the top
   (just after the file's `Set-StrictMode` line and the blank line after it), and one call to it just
   after each of their 17 `$env:PSModuleAnalysisCachePath = ...` lines, at that line's indentation:

   | File | `Set-StrictMode` line | Cache lines (each gains a call after it) |
   |---|---|---|
   | `scripts/test-commit-gate.ps1` | 120 | 587 |
   | `scripts/test-concurrent-writes.ps1` | 85 | 565 |
   | `scripts/test-dispatch-check.ps1` | 76 | 109 |
   | `scripts/test-items.ps1` | 67 | 101 |
   | `scripts/test-ordered-plan.ps1` | 99 | 179, 1508 |
   | `scripts/test-outward-guard.ps1` | 138 | 206, 287 |
   | `scripts/test-private-names.ps1` | 87 | 123 |
   | `scripts/test-quarantine.ps1` | 62 | 93 |
   | `scripts/test-rule-hooks.ps1` | 56 | 267 |
   | `scripts/test-shared-progress.ps1` | 210 | 408, 793 |
   | `scripts/test-signal-judgement.ps1` | 111 | 182, 384, 1842, 2524 |

   (line numbers at `672a098`). The helper, the same in each file except the name of its one
   script-scope variable, `$script:<P>ModuleCacheWarmed`:

   ```powershell
   # A child powershell.exe analyses every module again when it starts unless the module analysis
   # cache it reads was saved whole, and a child that exits soon after its lookups saves none or
   # only part of it: about 24 seconds a start on GitHub's runner, which lists 264 modules. So once
   # per cache path, before any other child reads it, one child runs a few lookups and then waits
   # 15 seconds, which saves the cache whole. Call it just after pointing
   # $env:PSModuleAnalysisCachePath into the scratch root; it creates the cache file's folder first.
   $script:<P>ModuleCacheWarmed = ''
   function Initialize-ScratchModuleCache {
       if ($script:<P>ModuleCacheWarmed -eq $env:PSModuleAnalysisCachePath) { return }
       $script:<P>ModuleCacheWarmed = $env:PSModuleAnalysisCachePath
       New-Item -ItemType Directory -Path (Split-Path -Parent $env:PSModuleAnalysisCachePath) -Force | Out-Null
       & (Join-Path $PSHOME 'powershell.exe') -NoProfile -Command 'Get-Command Missing-CommandXyz -ErrorAction SilentlyContinue | Out-Null; ConvertTo-Json @{a=1} | Out-Null; Get-FileHash -Path $PSHOME\powershell.exe | Out-Null; Start-Sleep -Seconds 15' | Out-Null
   }
   ```

   The child's command is the probe's warming command exactly (`cache-probe.ps1`, condition E: its
   `$cmd` plus `; Start-Sleep -Seconds 15`), so what the runner measured is what runs. `<P>` follows
   each file's own naming rule: `Cg`, `Dc`, `It`, `Og`, `Pn`, `Tq` and `Sj` in the seven files whose
   header says every local is so prefixed (test-commit-gate, test-dispatch-check, test-items,
   test-outward-guard, test-private-names, test-quarantine, test-signal-judgement); empty, so
   `$script:ModuleCacheWarmed`, in the four that state no such rule (test-concurrent-writes,
   test-ordered-plan, test-rule-hooks, test-shared-progress). Each call is the one line
   `Initialize-ScratchModuleCache`.

   **The warm runs before the user folder moves** (the call follows the cache line, which precedes
   the move), where probe E warmed after it. Whether that order saves the cache whole is measured
   here before any edit, in both orders, once the baseline run below has ended (order of work step
   1); the result is recorded under "Warm order, measured" below, and if the before-move order saves
   less than the after-move order, the call moves to just after each site's `USERPROFILE` move
   instead. Every cache line, its comment, its
   path and its place before the user folder moves stay as they are, so D14 and D6 stand (D17). Each
   suite has one scratch root per run (its root variable is assigned once, and removed only in its
   final cleanup), so each suite warms once per run: about 17 s here (local probe), about 40 s on the
   runner. The flag, not a file test, decides "once", so a machine where the warming child saves
   nothing does not warm again on every call. Names checked: none of the eleven suites holds
   `ScratchModuleCache` (`grep -c -i`, 0 in each; `ModuleCacheWarmed` is checked the same way before
   writing); `Get-Alias
   Initialize-ScratchModuleCache` holds no alias (checked before writing); the helper assigns no
   local, so section 6 has nothing to see. `$SjPwsh` and `$OgPwsh` are `Join-Path $PSHOME
   'powershell.exe'`, the same host the helper starts, so the cache format matches.

2. **`.claude/rules/powershell-scripts.md`**, section "Calling PowerShell from another shell", gains
   one rule:

   > - A child `powershell.exe` analyses every module again when it starts unless the module
   >   analysis cache it reads was saved whole, and a child that exits soon after its lookups saves
   >   none or only part of it. On GitHub's runner, which lists 264 modules, that is about 24 seconds
   >   a start. Where `PSModuleAnalysisCachePath` points at a fresh file, have one child look up a
   >   missing command and wait 15 seconds before any other starts. Example: eleven suites pointed
   >   the cache into their scratch roots, every child start then cost about 24 seconds on the
   >   runner, and the suites' run, which had taken 39 to 63 minutes, was cancelled at 150.

3. **Records**, under `progress/phases/W102.4/artifacts/` (this plan, the verify report, the enact
   and delivery records), and at the record gate the spec's section 5 append, W102.2's prompt
   (W102.2 is the next phase and has none), `reference/INDEX.md` rebuilt. No file under `plugins/`,
   `.github/` or anywhere else changes.

## Order of work

0. **Wait for the baseline run to end** (`baseline-672a098.txt` ends with `DONE`), and record its
   counts below. Nothing else runs suites, PowerShell children in bulk, or touches the `ci-timing`
   worktree before then: the baseline reads its scripts from that worktree, and its timing rows are
   load-sensitive.
1. Measure the warm order here (`~/.keel/projects/keel/phases/W102.4/scratch/warm-order.ps1`): in a
   fresh folder each, the helper's exact child command run (a) with the real user folder and (b) with
   `USERPROFILE` moved to the scratch home, then the cache file's size and three timed child starts
   with the user folder moved, as the suites start them. Record it below; choose the call's place
   from it.
2. Write changes 1 and 2 with the Edit tool; count CRLF terminators on each file after (all eleven
   suites are pinned `crlf`; the rule file is pinned `lf`, read with `git check-attr eol`).
3. Run the eleven suites here with `~/.keel/projects/keel/phases/W102.4/scratch/run-suites.ps1`;
   each must exit 0 with 0 failures and a case count at least its grounding count (below). Run
   `check-suite-docs.ps1 -CommitGate` with the phase's files staged, then unstage (W102.4-C4).
4. **On the branch `ci-timing`** (worktree
   `~/.keel/projects/keel/phases/W102.4/scratch/wt`): one new commit on top of `a507a67` that puts
   `.github/workflows/suites.yml` back to `672a098`'s, deletes `.github/ci-probe.ps1` and
   `.github/ci-suite.ps1`, and applies the same `scripts/` and `.claude/rules/` change (the
   working-tree diff of those two paths, applied with `git apply`). So the branch's head tree equals
   `672a098` plus this phase's change, and no force push is needed. **Shown to the operator as the
   exact commit, branch and commands, and pushed and dispatched only on their word (D16):**
   `git -C <wt> push origin ci-timing` and `gh workflow run suites.yml --ref ci-timing`.
5. Read the run: `gh run view <id> --json event,headSha,conclusion,createdAt,updatedAt`; it must
   conclude `success` within 75 minutes (W102.4-C2). If it does not, the run's log says which suite
   or row, and the phase loops (a repair under `scripts/`) or stops for a re-plan (D17).
6. Delete the branch: once step 5's run is read, the delete is shown to the operator as its exact
   command, `git push origin --delete ci-timing`, and made on their word at that moment (D16: a
   push of that branch, so no earlier word covers it). Then `git worktree remove` and `git branch -D
   ci-timing` here, both local. Then verify.
7. Enact (after the human gate): commit the change and records on `main`, push, read `main`'s run
   (W102.4-C7, post-enact).

## Case counts at grounding (for W102.4-C4)

Taken at `672a098` here (see `investigation.md`); filled in from
`~/.keel/projects/keel/phases/W102.4/scratch/baseline-672a098.txt` at step 0, before any edit. That
file ends `DONE`; every suite exited 0 with 0 failures:

| Suite | Cases at `672a098` | Seconds here |
|---|---|---|
| test-commit-gate | 38 | 28 |
| test-concurrent-writes | 27 | 66 |
| test-dispatch-check | 51 | 136 |
| test-items | 67 | 126 |
| test-ordered-plan | 145 | 939 |
| test-outward-guard | 46 | 71 |
| test-private-names | 77 | 72 |
| test-quarantine | 7 | 16 |
| test-rule-hooks | 99 | 129 |
| test-shared-progress | 244 | 1741 |
| test-signal-judgement | 361 | 522 |

## Warm order, measured

`~/.keel/projects/keel/phases/W102.4/scratch/warm-order.ps1`, output `warm-order.txt` beside it,
exit 0, run after the baseline ended:

```
WARM a-before-move: warming child 17.28s exit=0
WARM a-before-move: cache exists, 72088 bytes
WARM a-before-move: moved child start 1: 0.42s exit=0
WARM a-before-move: moved child start 2: 0.39s exit=0
WARM a-before-move: moved child start 3: 0.39s exit=0
WARM b-after-move: warming child 16.90s exit=0
WARM b-after-move: cache exists, 72088 bytes
WARM b-after-move: moved child start 1: 0.39s exit=0
WARM b-after-move: moved child start 2: 0.39s exit=0
WARM b-after-move: moved child start 3: 0.38s exit=0
```

Both orders save the same 72088-byte file here, the size probe E saved here, and the moved children
after either start in 0.38 to 0.42 s. So the call stays where change 1 puts it, after the cache line
and before the move. Not measured: the before-move order on GitHub's runner; W102.4-C2's run of the
whole repaired tree there settles it.

## Steps 3 to 5, as run (appended after the plan gate)

- Step 3, here: `run-suites.ps1` over the repaired tree, output
  `~/.keel/projects/keel/phases/W102.4/scratch/repaired-run.txt`, ends `DONE`; all eleven exit 0
  with 0 failures and the same case counts as the table above. `check-suite-docs.ps1 -CommitGate`
  with the 23 phase paths staged exited 0, `clean` (`commitgate.txt` beside it), then unstaged.
- Step 4: commit `537c90b` on `ci-timing` (on top of `a507a67`), pushed and dispatched on the
  operator's word ("proceed with recommendation", 2026-12-09). `git diff 537c90b --name-only` here
  listed `progress/phases/W102.4/run.json` only.
- Step 5: run 48330164867, `workflow_dispatch`, head `537c90b`, `conclusion` `success`, created
  14:57:09Z, updated 15:46:36Z (49 minutes); every suite line in its log reports 0 failures, among
  them `concurrent writes suite: 27 case(s), 0 failure(s)`. Log saved as
  `~/.keel/projects/keel/phases/W102.4/scratch/run-48330164867.log`.
- `changes-keel.patch` beside this file is `git diff --binary -- scripts .claude/rules`, byte-equal
  (`cmp`) to the `repair.patch` applied on the branch.

## Plan review round 1 (5 findings) and what was done

1. The rule's "under an hour" was false (runs of 62 and 63 minutes): reworded to "which had taken 39
   to 63 minutes".
2. The helper's child command and its warm-before-move order were not what probe E measured: the
   command is now E's exactly, and the order is measured above, the same in both here.
3. An unprefixed variable in seven files whose header says every local is prefixed: the variable now
   takes each file's prefix.
4. The baseline was not ordered before the suite runs and the worktree apply: step 0 now waits for
   it, and its counts are above.
5. The branch delete took its word in advance, against D16: step 6 now asks for it when the run has
   been read. D16 is kept as written, so nothing goes to the operator as a decision.

## Checks (copied from the spec's W102.4 block; the spec is the authority)

- **W102.4-C1** - `investigation.md` names each `workflow_dispatch` run the diagnosis used and quotes
  the timing lines the conclusion rests on; the verifier finds each quoted line in `gh run view <id>
  --log`, `event` `workflow_dispatch`, head branch not `main`, and an `Image: windows-` line. Here:
  run 48301076043.
- **W102.4-C2** - a `workflow_dispatch` run on the temporary branch concludes `success` within 75
  minutes, and `git diff <headSha> --name-only` against the working tree lists records paths only
  (with `git status --porcelain` listing no untracked path outside them).
- **W102.4-C3** - D14 stands, read from the working tree: `grep -l PSModuleAnalysisCachePath
  scripts/test-*.ps1` lists the eleven, and each sets the cache path, under its scratch root, at or
  before every line that moves `USERPROFILE`. This plan keeps every such line, so no amending row.
- **W102.4-C4** - every suite the phase changes (the eleven) exits 0 with 0 failures here, case
  count at least its grounding count; `check-suite-docs.ps1 -CommitGate` with the files staged
  exits 0.
- **W102.4-C5** - at verify, `git diff HEAD --name-only` and `git status --porcelain` list nothing
  outside `scripts/`, `.claude/rules/` and the records paths, nothing under `plugins/` or `.github/`;
  `git ls-remote origin 'refs/heads/*'` lists only `main` and `release`.
- **W102.4-C6** - every comment line added in `scripts/` and every line changed in `.claude/rules/`
  (`git diff -U0`), and each timing, run id and cause the delivery record states, is true of the code
  or matches the run log or command cited.
- **W102.4-C7** - post-enact: `main` on the remote equals the pushed commit, and its `suites.yml` run
  concludes `success` within 75 minutes.

## Enact

Commit on `main` by path (the eleven suites, the rule file, the records), push `main`, read the run
for the commit. Reversible: partial; observable: yes (`git ls-remote origin refs/heads/main`, `gh run
view <id> --json headSha,conclusion,createdAt,updatedAt`).

## Risk

- A second cause behind the first: the three suites the diagnosis finished were all slowed the
  same way, but ten were not timed under the current tree. Step 4's whole run bounds it.
- `test-concurrent-writes`' timing row failed on the runner in attempt 2 of run 48199308846; a
  24-second child start explains it, unproven. Step 4 answers it; a bound is not loosened without the
  operator (D17).
- The warming costs about 3 minutes here across the eleven suites and about 7 on the runner.
