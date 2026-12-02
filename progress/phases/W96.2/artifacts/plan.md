# Plan - W96.2

**Phase:** W96.2 - the suites pass on GitHub, and the skip and the release read are observed.
**Repo:** `keel` (this repo's top folder). No file under `plugins/` changes (D10).

## Changes

1. **`.github/workflows/suites.yml`**, the checkout step: add a `with:` block holding
   `fetch-depth: 0`, so the checkout fetches every branch and tag and the four suites can
   `git archive` `v0.85.0`, `v0.94.0`, `v0.95.0` and `v0.96.0`. A one-line comment above it says
   why (the suites archive older release tags). `actions/checkout` stays at `@v4` (investigation
   finding 6).
2. **Only if the trial run shows a further failure:** the change outside `plugins/` that answers its
   cause, named in the act log with the run that showed it. A cause in plugin code stops the phase
   for a re-plan (D10); nothing is removed or skipped.
3. **The suites' duration on GitHub, from the green run's measured job time**, where a text says
   they take "about an hour" on GitHub and the measurement says otherwise:
   - `CONTRIBUTING.md` line 105 (`They take about an hour.`, in the "Pushing" section, about the run
     on GitHub);
   - `.github/workflows/suites.yml` line 4 (header comment: `these suites take about an hour`);
   - `scripts/keel-release.ps1` line 154 (comment: `The twelve suites take about an hour, so they run
     on GitHub, not here`), a comment only, ASCII, edited with the Edit tool.
   `CONTRIBUTING.md` line 110 (the local `-Strict` run "in about an hour") is about a local run and
   is changed only if this phase's local baseline measures otherwise. Each edit states the measured
   figure in round terms (for example "about 25 minutes on GitHub"), not a figure to the second.
   The act log quotes the green run's job start and end times, so the verifier can check each new
   figure against the measurement. The prompt names `CONTRIBUTING.md` only; the other two sites
   carry the same false figure and are folded in under the operator's standing preference that a
   related one-line defect is fixed in the same workstream, not queued (shown at the human gate).
   They cost no extra run beyond the one `CONTRIBUTING.md`'s edit already needs.
4. **Phase records** under `progress/phases/W96.2/artifacts/`: `act-log.md` (every run of
   `suites.yml` from W96.1's push to enact, with each failing section's cause and answer, for C1;
   the case-count comparison for C2), `changes-keel.patch`, `verify-report.md`, `enact-record.md`,
   `delivery-record.md`; the spec's section 5 gets the delivery record appended; `reference/INDEX.md`
   rebuilt.

## How

- **Trial branch.** Make a worktree of this repo on a new branch `ci-trial` from `main`'s HEAD, in
  the scratchpad at a folder named `keel` (so folder-name-based paths read as here). Commit change 1
  there by path, with a subject line, a blank line and a body; push `ci-trial` to `origin` (the
  pre-push runs its quick checks; no run starts, as the workflow triggers on pushes to `main` only);
  then `gh workflow run suites.yml --ref ci-trial`, and read the run with `gh run list --workflow
  suites.yml` and `gh run view <id>` / `--log`.
- **Iterate** on any failure: diagnose from `--log-failed`, change outside `plugins/`, commit, push
  `ci-trial`, dispatch again. Each round is a row in the act log.
- **Once green:** take the job time; make change 3 as a second commit on `ci-trial` if the figure
  differs from "about an hour"; push; dispatch once more, so the commit W96.2 merges is the commit
  that ran green (C2 reads that run). If no text changes, the first green commit is the one merged.
- **Case counts (C2):** read each suite's `case(s)` / ran line from the final green run's log and
  from the local baseline log (`-Strict` at `88f0250`, running since grounding, in a detached
  worktree in the scratchpad); tabulate in the act log. `git diff 88f0250 <merged commit> --
  'scripts/test-*.ps1'` is taken; any removed line is named with why.
- **Patch:** `git diff 3c420f5 ci-trial > changes-keel.patch`, unrestricted by path, so a change
  in any file (a fourth file from change 2, or a `plugins/` file) is in the verified change set.
  `3c420f5` is `main`'s HEAD that `ci-trial` branches from, and `ci-trial` holds only this phase's
  product commits (records are committed on `main`, never on `ci-trial`).
- **C6's `plugins/` half:** `git diff --name-only 3c420f5 ci-trial` lists every path the merged
  change touches; `grep -c '^plugins/'` over it must print 0. Control: the same listing prints
  `.github/workflows/suites.yml`, so an empty or broken listing is visible. Re-taken after the merge
  as `git diff --name-only 3c420f5 main | grep -c '^plugins/'` (records paths appear there too, and
  none of them is under `plugins/`).
- **Line endings:** `*.yml` is pinned LF and `.ps1`/`.md` per `git check-attr eol`; count CRLF pairs
  as bytes after each write and repair against the pin.
- **Enact (after the human gate):** `git merge --no-ff ci-trial` into `main` (records commits will
  have landed on `main` meanwhile) or fast-forward if `main` has not moved; push `main`; `git push
  origin --delete ci-trial`; remove the trial worktree and local branch; find the run the push started on `main`
  (`gh run list --workflow suites.yml --commit <merge sha>`) and **wait for it to finish** with
  `gh run watch <id> --exit-status` in the background (a full run takes many minutes, and
  `keel-release.ps1` refuses at 6 while the run for HEAD is unfinished); read it with `gh run view
  <id> --log`; only then run `scripts/keel-release.ps1` (preview, no `-Apply`) in a fresh clone of
  `origin`; then commit the
  enact record (records only), push, and after 10 minutes read `gh run list --commit <sha>` for it
  and for the code commit before it.

## Checks (copied from the spec, section 5, phase W96.2)

- **W96.2-C1** - The act log lists every run of `suites.yml` from W96.1's push to W96.2's enact
  (`gh run list --workflow suites.yml --json databaseId,headSha,headBranch,conclusion`), and for
  each failing section in each, its cause and the change that answers it, or `none failed`;
  closed-world over that list. Broken instrument: a list built from memory misses a run the `gh`
  listing shows.
- **W96.2-C2** - For each of the twelve suites, the case count printed in the green `ci-trial` run
  of the commit W96.2 merges is at least the count a local `-Strict` run printed at W96.1's pushed
  commit, and every case a count lost or a line of a `scripts/test-*.ps1` file removed between
  those commits (`git diff` of `scripts/test-*.ps1`) is named in the act log with why; a lower
  count without that fails.
- **W96.2-C3** - `post-enact`: the newest run on `main` of a commit whose paths outside the records
  paths equal `main`'s tip concludes `success`, and its log holds twelve suite ran lines, each
  `0 failure(s)`.
- **W96.2-C4** - `post-enact`: a push holding only records paths, made after C5, has no run 10
  minutes after (`gh run list --commit <sha>` prints none), while the code commit before it has one.
- **W96.2-C5** - `post-enact`: in a fresh clone of `origin` the release preview prints the line
  naming C3's run and then refuses at 5 or a later step, or exits 0; it does not refuse at 6.
- **W96.2-C6** - no file under `plugins/` changes (D10), and `ci-trial` is absent from
  `git ls-remote origin` after enact (control: the same command lists `main`).

## Plan review

Round 1 (fresh reviewer): 3 findings. F1 (defect) the patch was limited to three paths and C6's
`plugins/` half had no unrestricted instrument: taken, the patch is unrestricted and C6 reads
`git diff --name-only`. F2 (gap) no wait for the merge commit's run before the release preview:
taken, `gh run watch --exit-status` before the preview. F3 (escalate) the two comment edits beyond
`CONTRIBUTING.md` and the extra run: answered from the operator's standing preference to fold in
adjacent one-line fixes; the extra run is owed by the prompt's own `CONTRIBUTING.md` fix anyway; put
to the operator at the human gate. The reviewer wrote no file (the dispatch close printed nothing).

## Risk and what reaches the operator

- The `ci-trial` pushes were approved at W96.0's human gate (D7). Nothing reaches `main` before this
  phase's human gate. A cause found in plugin code stops the phase (D10).
- Each `workflow_dispatch` run uses GitHub Actions minutes on a public repo (free for public
  repositories on standard runners).
