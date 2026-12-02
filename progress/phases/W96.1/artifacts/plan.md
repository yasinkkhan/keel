# W96.1 plan - the push gate, the workflow and the release read

Spec: `plan/workstreams/W96_pushes-stop-waiting-on-unchanged-code.md` section 5, phase W96.1.
Prompt: `plan/prompts/W96.1-prompt.md`. Repo: `keel` (the project folder). Decisions D1, D2, D4, D5,
D10.

## Changes

1. **`.githooks/pre-push`** (LF): `-Strict` becomes `-PushGate` on the command line and in the
   failure echo; the comment line becomes "keel pre-push: every check except the twelve suites,
   which run on GitHub (.github/workflows/suites.yml)".
2. **`scripts/check-suite-docs.ps1`** (CRLF, ASCII, Edit tool only):
   - `param(` gains `[switch]$PushGate`; the header's switch list gains a `-PushGate` line ("every
     check except the twelve suites; used by .githooks/pre-push") and the `-Strict` line becomes
     "every check, including the twelve suites (run by .github/workflows/suites.yml on GitHub, and
     by hand)".
   - 7a's guard `if ($Strict)` becomes `if ($Strict -or $PushGate)`; the comment "7a keeps its
     -Strict guard" becomes "7a runs at -Strict and -PushGate, not at the commit gate".
   - The twelve suite guards stay `if ($Strict)`, untouched.
   - Section 9's comment "-Strict ONLY, so the commit gate stays fast ... That is a per-push cost,
     not a per-commit one." becomes "-Strict ONLY: neither git hook runs it. The pre-push runs
     -PushGate, and GitHub runs -Strict after a push that changes code
     (.github/workflows/suites.yml)." The other suite comments that say "-Strict ONLY ... so the
     commit gate stays fast" stay as they are: they remain true.
   - Section 13's comment "-Strict at push is what catches pure terminator drift in a file nobody
     edited." becomes "the push gate, which reads every tracked file, is what catches pure
     terminator drift in a file nobody edited." (Section 13 reads every tracked file whenever
     `-CommitGate` is absent, so it runs at `-PushGate`.) Every other comment line of the checker
     that `grep -n -i -E 'strict|at push|per-push|pre-push'` printed (lines 13, 292, 453, 807, 1102,
     1142, 1310-1311, 1389, 1452, 1525, 1609, 1702, 1779, 1848, 1912, 1974, 2035, 2095, 2154, 2214,
     2272, and the strict-mode mentions) was read: 13, 1102, 1310-1311 and 1609 change; the rest say
     a suite is `-Strict` only or speak of push-time commit messages, both still true.
   - New **section 27**, placed after section 26 and before section 25's call, run at every gate
     (no switch guard): reads `.github/workflows/suites.yml` as lines; refuses (Problem) when the
     file is missing; refuses unless exactly one line matches `^\s*paths-ignore:`; reads its items
     as a flow list on that line or as `- item` lines indented deeper, quotes stripped; builds the
     expected list from `$script:RecordsFiles` (each as itself), `$script:RecordsFolders` (each as
     `<folder>/**`) and `$script:RecordsDocs` (as `<docs>/**` when set), after calling
     `Initialize-RecordsPaths`; compares ordinally and refuses naming each missing, each extra and
     each duplicate entry; on agreement prints `Ran "workflow skip: .github/workflows/suites.yml
     paths-ignore equals the records paths (<n> entries: <list>)"`. Its comment states the reader's
     limits and that the list is held equal so a records-only push runs no suite and a code push
     cannot be skipped by a stale list.
   - After section 26, `if ($PushGate -and -not $Strict) { Ran 'suites: the twelve suites were not
     run at this gate (-PushGate); they run on GitHub after a push to main that changes code
     (.github/workflows/suites.yml), and by hand with -Strict' }`.
3. **`.github/workflows/suites.yml`** (new, LF): `name: suites`; `on: push: branches: [main]`,
   `paths-ignore:` the six records paths (`keel.json`, `CHARTER.md`, `plan/**`, `record/**`,
   `reference/**`, `progress/**`), and `workflow_dispatch:`; `permissions: contents: read`; one job
   `suites`, `runs-on: windows-latest`, `timeout-minutes: 150`; steps `actions/checkout@v4` and a
   step with `shell: powershell` running `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
   scripts/check-suite-docs.ps1 -Strict` then `exit $LASTEXITCODE`. No workstream or record id.
4. **`.gitattributes`**: a `*.yml text eol=lf` line with a one-line comment, beside the other data
   formats.
5. **`scripts/keel-release.ps1`** (CRLF, ASCII, Edit tool only):
   - Header: exit 6 becomes "GitHub's run of .github/workflows/suites.yml for HEAD's commit could
     not be read, is missing, has not finished, or did not succeed (read with gh run list)"; the
     refusal order listed as 9, 2, 3, 4, 6, 5, 7; the last paragraph's sentence about the pre-push
     running -Strict becomes "The pre-push hook, where one is active, runs its quick checks
     (-PushGate) on that push."
   - A new `Invoke-Gh` beside `Invoke-Git`: `Continue` around the call, exit code to
     `$script:GhExit`, a `CommandNotFoundException` (no `gh`) caught and reported as exit 127.
   - A new step `# --- 6: GitHub ran the suites on this commit, and they passed ---` placed between
     step 4 and step 5: `gh run list --workflow suites.yml --commit $head --limit 20 --json
     databaseId,status,conclusion,headSha,createdAt,event,url`; a failed or missing `gh` refuses 6
     naming the exit; output that does not parse as JSON refuses 6; no run refuses 6 naming `gh
     workflow run suites.yml --ref main`; the newest run by `createdAt` is printed (`keel-release:
     suites   run <id> <status>/<conclusion> <url>`), and refuses 6 unless `status` is `completed`
     and `conclusion` is `success`, naming the run and, while it runs, `gh run watch <id>`.
   - The old step 6 block (`$checker` ... `Stop-Release 6 "check-suite-docs.ps1 -Strict exited
     ..."`) removed. The preview's summary gains the `suites` line already printed above.
6. **`CONTRIBUTING.md`**:
   - "The change process" step 5: the pre-commit runs the validator on staged files; the pre-push
     runs every check except the twelve suites, in seconds; a push that changes code runs the suites
     on GitHub.
   - "Releasing" step 2: `-Strict` passing replaced by "GitHub's run of the suites for that commit
     finished and succeeded"; a release commit with no run gets one by `gh workflow run suites.yml
     --ref main`, and the release waits for it to be green. Step 3: "runs -Strict again ... budget
     for two runs" replaced by "the pre-push hook runs its quick checks on that push".
   - "Pushing": the second bullet rewritten: the pre-push runs the quick checks in seconds; the
     twelve suites run on GitHub after a push to `main` that changes a path outside the records
     paths, and not after a records-only push; read a run with `gh run list --workflow suites.yml`
     and `gh run view <id>` (`--log-failed` for a failure); a failed run is answered by a follow-up
     commit; `scripts/check-suite-docs.ps1 -Strict` still runs them by hand, in about an hour. The
     first bullet (PSModulePath) stays.
   - "Writing a suite" first sentence: the suites are what `-Strict` runs, on GitHub after a code
     push and by hand; a new suite must also pass on GitHub's Windows runner, where `-Strict` runs
     under Windows PowerShell 5.1 with no state home, no signal store and no private-names list.

No file under `plugins/` changes. No version bump, no CHANGELOG entry, no inventory rebuild (no
plugin file moves; `gen-suite-docs.ps1` runs in the commit gate's section 3 and must stay clean).

## Order and evidence

The six product paths, named once: `.githooks/pre-push`, `scripts/check-suite-docs.ps1`,
`.github/workflows/suites.yml`, `.gitattributes`, `scripts/keel-release.ps1`, `CONTRIBUTING.md`.

1. Edit the six files; count CRLF pairs against terminators for the two `.ps1` files (every LF
   preceded by CR) and 0 CRLF for the hook, `.gitattributes` and the workflow.
2. `git add -N .github/workflows/suites.yml`, then take the patch with
   `git diff HEAD -- <the six product paths> > progress/phases/W96.1/artifacts/changes-keel.patch`.
   `git diff HEAD` compares the working tree with the commit, so it holds staged and unstaged
   changes alike, and only the six paths: no records path enters it.
3. Run `-PushGate` (timed) from the repo root.
4. Stage exactly the six product paths by name (`git add -- <six paths>`), run `-CommitGate`, and
   leave them staged; nothing under `progress/` is staged. Re-take the patch with step 2's command
   and compare its bytes with step 2's (they must be equal: staging changes nothing `git diff HEAD`
   reads).
5. Build my own smoke clones (C1 heading mutation, C4 three mutations, C6 fake `gh`) under
   `~/.keel/projects/keel/phases/W96.1/scratch/`, each a `git clone` of the repo at HEAD with the
   patch from step 2 applied by `git apply`; the verifier builds its own the same way.
6. The product commit is made after the human gate, at enact, and the push carries it. C9's half
   that reads the phase's commits is therefore `post-enact`: a dated SUPERSEDED line now sits under
   W96.1-C9 in the spec saying so and naming its verify-time replacement (step 2's file list, and
   step 4's `-CommitGate` run over exactly the six paths); the delivery record answers the commit
   half after the commit.

## Checks

The spec's W96.1-C1 to W96.1-C9, as written in section 5; C8 is `post-enact` and is answered in the
delivery record after the push. C9 carries a dated SUPERSEDED line (above): its commit half is
`post-enact`, and the verifier runs its stated replacement.

## Plan review

Round 1 (fresh reviewer): 3 findings, all taken. (1) the patch, taken with a plain `git diff` after
staging, would drop the staged files: now `git diff HEAD -- <six paths>`, with the staging scoped
to those paths and the clones built after the patch. (2) C9 reads commits made only at enact: its
commit half declared `post-enact` by a SUPERSEDED line with a verify-time replacement. (3) Section
13's comment would still say `-Strict` runs at push: now changed, and every other matching comment
line listed and read.

## Risks

- A `paths-ignore` written in a form the section cannot read refuses at every commit until fixed:
  the intended direction.
- The first GitHub run may fail on the runner; recorded, fixed in W96.2.
- Git's credential may lack the `workflow` scope; the push then refuses and the phase waits on the
  operator.
