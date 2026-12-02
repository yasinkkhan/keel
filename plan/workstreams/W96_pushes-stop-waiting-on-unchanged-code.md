# W96 - Pushes stop waiting on unchanged code

**Status: DELIVERED 2026-12-02.** · **Created:** 2026-12-01 · **Last updated:** 2026-12-02

**Parent:** project root
**Goals:** G2, G4
**Repos:** keel (the product: this repo's own top folder, registered at W96.0's enact, D6)
**Source:** the operator's choice of 2026-12-01 during W92.3's plan gate, recorded in W92 spec row
D14 (`plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md`) and the handoff
`plan/handoffs/p-3f0f-run-w96-0-plan-w96-pushes-that-stop-waiting-on-u.md`; planned at W96.0
**Related:** E3 (`plan/epics/E3_one-public-repo.md`) - its D3 put checks on GitHub in a later epic;
W96 amends that (D3, E3 D13, charter C5). W92 - its D14 sent W92.3's record commit out with W96's
first push. W93, W94, W95 - placed after W96, so every push they make is a fast one.

<!-- keel:phases W96.1,W96.2 run=W96.1,W96.2 -->

This spec is written for the public repo: it names no user folder, no machine and no other project
on this machine. A path under the user folder is written from `~`.

---

## 1. The finding

Every push to the product waits about an hour, whatever it changes. The pre-push hook runs
`check-suite-docs.ps1 -Strict`, and `-Strict` runs twelve test suites that each start a child
PowerShell per case. A push holding only records (plans, progress, handoffs) re-tests code nobody
touched. The operator chose, on 2026-12-01, to keep the quick checks on this machine before each
push, run the suites on GitHub after a push that changes code, run no suite for a records-only push,
and have a release wait for GitHub's result.

**Measured 2026-12-01, at fce8d25:**

- `keel-state.ps1 status`: exit 0, `next: W96.0 [plan]`; W93.0, W94.0 and W95.0 planned; W95 waits
  on W93 and W94; 3 commits on `main` not on the remote (`a6c8589..HEAD`). `tree`: W96 sits at the
  project root, claims G2 and G4, at order #1; W93 #2, W94 #3, W95 #4; one person, `p-3f0f`, owns
  every phase.
- `.githooks/pre-push` (read in full, 10 lines): runs `powershell.exe -NoProfile -ExecutionPolicy
  Bypass -File "scripts/check-suite-docs.ps1" -Strict` and exits with its code;
  `.githooks/pre-commit` runs the same script with `-CommitGate`. `git config core.hooksPath`
  printed `.githooks`.
- `grep -n 'if ($Strict)' scripts/check-suite-docs.ps1` printed 13 lines: 7a (a changelog-heading
  test) and twelve suite sections, 9, 11, 14, 15, 17, 19, 20, 21, 22, 23, 24 and 26, each running
  one `scripts/test-*.ps1` in a child `powershell.exe`; `ls scripts` lists exactly those twelve
  `test-*.ps1` files. Sections 13, 16, 18 and 25 read every tracked file whenever `-CommitGate` is
  absent.
- `check-suite-docs.ps1` run with neither `-CommitGate` nor `-Strict` (the push scope less 7a and
  the suites), `PSModulePath` unset: exit 0 in 18 seconds, `clean`, 16 `ran` lines, among them line
  endings over 99 tracked files, private names over 102 paths and 3 unpushed commit messages,
  history ids over 63 paths, user paths over 102 paths.
- W92.3's delivery record (`progress/phases/W92.3/artifacts/delivery-record.md`): "The product's
  push ran from 19:32:54 to 20:29:57, its pre-push `-Strict` printing `clean` with every suite at 0
  failures". W92 spec row D14: twelve suites and 1,284 cases, "about an hour, whatever the push
  changes"; W92.2 pushed twice and ran it twice, the second time on a push holding only records.
- The records paths are defined in one place in the product's checks, `check-suite-docs.ps1` above
  section 16 (`scripts/test-history-ids.ps1` lists the same names again, among the fixture paths its
  cases leave behind, as test data):
  `$script:RecordsFiles = @('keel.json', 'CHARTER.md')`, `$script:RecordsFolders = @('plan',
  'record', 'reference', 'progress')`, and a docs root a tracked `keel.json` declares; `keel.json`
  (read in full) declares none and its `repos` is empty. `Test-RecordsPath` answers for one path.
- `scripts/keel-release.ps1` (209 lines): its header lists refusal exit 6, "scripts/check-suite-docs.ps1
  -Strict failed (run last, because it is the slow one)", run after 9, 2, 3, 4, 5 and 7; `grep -n
  check-suite-docs` printed line 23 (header) and lines 156, 158 and 162 (the call). `git ls-remote
  origin 'refs/tags/v0.97*' refs/heads/release` printed `refs/tags/v0.97.0` and `release` at the
  same sha, `12504ad...`; `.claude-plugin/marketplace.json` is at `0.97.0`.
- `CONTRIBUTING.md`: flattened (`tr '\n' ' '`), `grep -o -E` counted 1 each of `the pre-push runs
  +every +suite`, ``runs +`-Strict` +again +on +that +push`` and `pre-push runs +it +strict`; its
  "Writing a suite" opens "The suites under `scripts/` are what `scripts/check-suite-docs.ps1
  -Strict` runs at push", and its "Releasing" step 2 lists `-Strict` passing among the release's
  refusals.
- GitHub: `gh repo view` printed `"visibility":"PUBLIC"`; `gh api repos/yasinkkhan/keel/actions/permissions`
  printed `"enabled":true` and `"allowed_actions":"all"`; `.../actions/workflows` printed
  `"total_count":0`; `gh run list` printed nothing, exit 0; `ls .github` exit 2, while the same `ls`
  listed `.githooks`. `gh auth status`: logged in, token scopes include `workflow`. `gh --version`:
  2.98.0, and `gh run list --help` lists `--commit`, `--workflow`, `--branch` and `--json`.
- `git check-attr eol -- .github/workflows/suites.yml` printed `eol: unspecified`: `.gitattributes`
  pins `.githooks/*`, `*.ps1`, `*.md`, `*.json`, `*.html` and `*.txt`, and no YAML.
- A scratch repo with a bare remote, `core.hooksPath` = `hooks`: a push printed `HOOK-OLD`; the hook
  edited to print `HOOK-NEW`, committed and pushed, printed `HOOK-NEW`. So the push carrying a hook
  change runs the changed hook, and W96.1's own push runs the fast one.
- GitHub's billing docs ("Billing and usage", "Actions runner pricing", read 2026-12-01): standard
  hosted runners are free and unlimited on public repositories; `windows-latest` gives a public
  repository a 4-CPU, 16 GB machine. GitHub's workflow syntax reference for github.com
  (`docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax`, read with `curl`
  2026-12-01): with `paths-ignore` a push runs the workflow when at least one changed file falls
  outside the patterns, but "If the generated diff contains more than 3,000 files and the files the
  workflow filter matches are not in the first 3,000 returned by the filter, the workflow will
  **not** run" (the Enterprise Server 3.21 copy says 300).
- Python's `yaml` module imports, version 6.0.3.
- The suites' dependencies (`grep -o -i ... | wc -l` per `scripts/test-*.ps1`): all but two override
  `USERPROFILE` into a scratch home; `test-signal-judgement.ps1`, `test-outward-guard.ps1` and
  `test-items.ps1` name `gh`, and all three write a fake `gh` first on `PATH` (their headers say
  so).

**Not read:**

- Whether the twelve suites pass on GitHub's Windows runner: not measurable before a workflow runs
  there. It is W96.1's first observation and W96.2's subject.
- The 1,284 case count was not re-taken (an hour's run); nothing here depends on the exact number.
- Whether Git Credential Manager's token, which `git push` uses, carries the `workflow` scope a push
  of a file under `.github/workflows/` needs; `gh`'s token does. W96.1's push answers it.
- Whether the operator's GitHub account emails on a failed run.

## 2. Scope decision - what this workstream does not repair

- **Suites mapped to the files they cover** (option C, rejected by the operator, D1). A code push
  runs all twelve on GitHub.
- **A suite for `keel-release.ps1`.** It has none today; W96.1's checks exercise its new read in a
  scratch clone with a fake `gh`, and W96.2's against GitHub itself.
- **Branch protection and required status checks.** They gate pull requests, which stay closed (D9).
- **The commit gate**, beyond D4's one new section, which reads one file.
- **GitHub notification settings.**
- **Any file under `plugins/`** (D10), so no release and no CHANGELOG entry. A runner failure caused
  by plugin code is handed back for a re-plan.
- **The private-names and user-path checks stay on this machine, before the push.** GitHub holds no
  private-names list, and a check after the push is too late to stop a name going public.
- **Unverified, stated:** whether all twelve suites pass on the runner (W96.2); whether git's token
  can push a workflow file (W96.1's push).

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-01 | The work splits by where it runs. Before every push, on this machine: every check the push ran before except the twelve suites (seconds). On GitHub, after a push to `main` that changes a path outside the records paths: the twelve suites (`check-suite-docs.ps1 -Strict`). A records-only push runs no suite anywhere. | **Decided by the operator**, 2026-12-01, approving option 1 of the question put to them on this point ("proceed with recommendation"), after writing that "a combination of A and D" was where they were leaning. The approved text: "On your machine, before every push: the quick checks. Seconds. On GitHub, after a push that touches code: the 12 test scripts. ... Records-only pushes: no test scripts anywhere". Rejected: B, one push per phase and nothing else; C, running only the suites mapped to the changed files, which needs a map that drifts; option 3, A alone, which keeps the hour on every code push and release. |
| **D2** | 2026-12-01 | A release waits for GitHub: `scripts/keel-release.ps1` refuses unless the suites run for the release commit itself completed with success, in place of running `-Strict` locally. | **Decided by the operator**, 2026-12-01, by approving text put to them on this point: "For a release, the phase that ships it would wait for GitHub's green tick", and "I'd also have keel check the run's result before a release phase can finish". The mechanism - the refusal living in `keel-release.ps1`, before the tag, for the release commit itself, in place of the local `-Strict` run - is the planning session's design of that wait (see D4). A failed run on `main` is answered by a follow-up commit, not a blocked push. |
| **D3** | 2026-12-01 | E3 D3 is amended: checks on GitHub come forward from the later epic into W96. Recorded as E3 D13 and charter C5. | **Decided by the operator**, 2026-12-01, approving option 1, whose text said "W96 would amend D3 as your decision". D3 had deferred the checks as part of the package for outside contributions; push speed was never weighed there. |
| **D4** | 2026-12-01 | The records-only skip is the workflow's `paths-ignore`, and a new `check-suite-docs.ps1` section, run at every gate, refuses unless that list equals the records paths the script already defines. Because `paths-ignore` can skip a push whose diff holds more than 3,000 files and did change code, D2's read takes the run for the release commit itself, and the workflow also runs on `workflow_dispatch`, so a release commit with no run gets one by `gh workflow run`. The release's read runs right after step 4 reads the remote's `main`, before the tag (5) and fast-forward (7) steps, and prints the run it read. | **Proposed by the planning session.** One authority for the records paths (charter P10), held mechanically (P11). The read moves ahead of step 5 because the old order put the slow check last, and it is no longer slow; ahead of 5 it can be observed on the real repo, where the current version is already tagged. Rejected: deciding records-only inside the job (every push then starts a runner, and a green tick on a skipped run would read as a pass). |
| **D5** | 2026-12-01 | The push gate is a new switch, `-PushGate`: every section `-Strict` runs except the twelve suites, which print one line saying they run on GitHub. `-Strict` stays: GitHub runs it, and a person can run it by hand. The commit gate gains only D4's section. | **Proposed by the planning session.** Measured: the push scope less the suites takes 18 seconds. A line naming where the suites went keeps a skipped suite from reading like a clean one. |
| **D6** | 2026-12-01 | The product folder is registered as repo `keel` (`add-repo -Name keel -RepoPath . -Branch main`), so W96's code phases carry a `changes-keel.patch`. | **Proposed by the planning session.** `keel.json` declares no repos today, and a phase that touches code declares its repo. |
| **D7** | 2026-12-01 | Two phases. W96.1 lands the mechanism on `main` and records the first GitHub run's outcome, pass or fail. W96.2 makes the suites pass on GitHub's runner without weakening a case, and observes the records-only skip and the release read against GitHub. To learn whether a fix works there, W96.2's implement step pushes its work in progress to a trial branch `ci-trial` on the public repo and runs the workflow on it with `gh workflow run`; the branch is deleted at its enact. | **Proposed by the planning session.** The runner's behaviour is unknown until a workflow runs, which needs a push. The trial-branch pushes happen before W96.2's human gate and are put to the operator at W96.0's human gate. |
| **D8** | 2026-12-01 | W96.0's commits are not pushed at once; they go out with W96.1's push, which runs the new hook. | **Proposed by the planning session**, as W92 D14 did for W92.3's record commit; named to the operator at W96.0's human gate, because the planning procedure pushes an approved plan at once in a shared project, and today that push runs the hour-long hook. One person works on this project, so no one else can take W96's numbers meanwhile. |
| **D9** | 2026-12-01 | The rest of E3 D3 stands: outside pull requests, issue and pull request templates and a security policy stay with the later epic. W96 stays at the project root, where it was registered. | **Proposed by the planning session**, as the reading of D3's amendment; the approved option named only the checks. |
| **D10** | 2026-12-01 | W96 changes no file under `plugins/`. A runner failure whose cause is in plugin code is not fixed in W96.2: W96.2 stops and hands back for a re-plan. | **Proposed by the planning session.** A plugin change ships a release (a version bump, a CHANGELOG entry, a release cut), which is scope and cost the operator decides. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W96.1** | The push runs every check but the twelve suites; a GitHub workflow runs the suites on a push to main that changes a non-records path, and on demand; its records-only skip is held equal to the records paths; a release reads GitHub's run for its commit instead of running the suites | agent | keel | - | `.githooks/pre-push`, `scripts/check-suite-docs.ps1`, `.github/workflows/suites.yml`, `.gitattributes`, `scripts/keel-release.ps1`, `CONTRIBUTING.md`; the phase's act log and delivery record | push `main`, carrying the commits waiting since W92.3 and W96.0; the first GitHub run read |
| **W96.2** | The twelve suites pass on GitHub's Windows runner with no case removed or skipped; the records-only skip and the release read observed against GitHub | agent | keel | - | the suites and scripts outside `plugins/` that the runner needs changed; the phase's act log and delivery record | `ci-trial` merged to `main` and pushed, the branch deleted; a records-only push |

**Run order: W96.1, W96.2 - numeric.** W96.2 needs W96.1's workflow on `main` and its first run.
The next runnable phase is **W96.1**.

## 5. Phases in detail

### Phase W96.1 - the push gate, the workflow and the release read

Change `.githooks/pre-push` to run `check-suite-docs.ps1 -PushGate`. Add the `-PushGate` switch:
7a and every section the push ran before, the twelve suite sections skipped with one line saying
they run on GitHub (D5). Add a section that reads `.github/workflows/suites.yml` and refuses unless
its `paths-ignore` list equals the records paths (`keel.json`, `CHARTER.md`, `plan/**`, `record/**`,
`reference/**`, `progress/**`, and a declared docs root), run at every gate (D4). Add
`.github/workflows/suites.yml`: on a push to `main` with that `paths-ignore`, and on
`workflow_dispatch`; one job on `windows-latest` with a `timeout-minutes`, checking out the repo and
running `scripts/check-suite-docs.ps1 -Strict` under Windows PowerShell. Pin `*.yml` to LF in
`.gitattributes`. In `keel-release.ps1`, replace the `-Strict` run with a read of GitHub's run of
`suites.yml` for HEAD's commit, right after step 4 and before step 5, refusing at 6 unless it
completed with success and printing what it read; a commit with no run is answered by naming `gh
workflow run suites.yml --ref main` (D2, D4). Update `CONTRIBUTING.md` ("Commit" step, "Releasing",
"Pushing", "Writing a suite") and the two scripts' headers to say where the suites run, how to read a
run, and how to run them by hand. Push `main` at enact and read the first run.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | The pre-push runs every check it ran before except the twelve suites | W96.1-C1, W96.1-C2 |
| R2 | A GitHub workflow runs the twelve suites on a push to `main` that changes a non-records path, and on demand | W96.1-C3, W96.1-C8 |
| R3 | The workflow's records-only skip, held equal to the records paths by a check | W96.1-C3, W96.1-C4 |
| R4 | The workflow file pinned to LF | W96.1-C5 |
| R5 | A release reads GitHub's run for its commit, after step 4 and before step 5, instead of running the suites | W96.1-C6 |
| R6 | The docs and script headers say where the suites run | W96.1-C7 |
| R7 | Pushed, and the first GitHub run read and recorded | W96.1-C8 |

W96.1-C9 covers no requirement: it bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W96.1-C1** - `.githooks/pre-push` runs `check-suite-docs.ps1 -PushGate` and holds no `-Strict`
  (grep counts 1 and 0; 0 CRLF pairs by `xxd -p | tr -d '\n' | grep -o 0d0a | wc -l`). `-PushGate`
  from the repo root exits 0 in under 120 seconds, prints the 7a ran line `changelog: entry
  heading`, prints one line saying the suites run on GitHub, and prints no line matching
  `case\(s\)`. Control: in a scratch clone with the phase's patch applied and `CHANGELOG.md`'s
  current heading renamed, `-PushGate` exits non-zero and its output holds 7a's own text `has no
  ENTRY HEADING for marketplace version`; a push gate that skipped 7a still exits non-zero there (7b
  refuses the same mutation) but without that text, so the text is the discriminator. Unmeasured
  today: the switch does not exist. (from D5)
- **W96.1-C2** - Each of the twelve suite sections runs at `-Strict` and not at `-PushGate`: the
  verifier reads the guard enclosing each of the twelve `scripts/test-*.ps1` invocations and states,
  per suite, the condition it tests; each must be true under `-Strict` and false under `-PushGate`
  alone, and 7a's guard true under both. No fixed count of guard lines is required. The behavioural
  half is C1's run, which prints no `case(s)` line, and C8's GitHub run, which prints twelve. Broken
  instrument: a suite guard reading `$Strict -or $PushGate` is true under `-PushGate`, and C1's run
  would then print that suite's `case(s)` line. Unmeasured today: the guards do not exist. (from D5)
- **W96.1-C3** - `.github/workflows/suites.yml` parsed with Python's `yaml` (6.0.3; it reads the
  key `on` as `True`) shows: a `push` trigger with `branches: [main]` and a `paths-ignore` list, a
  `workflow_dispatch` trigger, one job on `windows-latest` with `timeout-minutes` set, and a step
  running `scripts/check-suite-docs.ps1 -Strict` under Windows PowerShell (`shell: powershell` or
  `powershell.exe`). Control: the same parse of a copy with `workflow_dispatch` deleted prints it
  absent. Unmeasured today: the file does not exist. (from D1, D4)
- **W96.1-C4** - The new section's ran line, at `-PushGate` and at `-CommitGate`, says the
  workflow's `paths-ignore` equals the records paths. In a scratch clone with the patch applied,
  each of three mutations makes `-PushGate` exit non-zero naming the difference: `progress/**`
  removed from the list; `scripts/**` added; the workflow file deleted. Broken instrument: a section
  that did not compare exits 0 on the first two. Unmeasured today: the section does not exist.
  (from D4)
- **W96.1-C5** - `git check-attr eol -- .github/workflows/suites.yml` prints `eol: lf`, and the
  file has 0 CRLF pairs (`xxd -p <file> | tr -d '\n' | grep -o 0d0a | wc -l`). Control: before the
  change the same `git check-attr` printed `eol: unspecified` (measured 2026-12-01).
- **W96.1-C6** - `keel-release.ps1` no longer runs `check-suite-docs.ps1`: `grep -n check-suite-docs
  scripts/keel-release.ps1` prints no line numbered after the header's closing `#>` (at fce8d25 it
  printed lines 156, 158 and 162 after `#>` at line 36, and line 23 inside the header). In a scratch
  clone whose `origin` is a scratch bare repo holding HEAD on `main`, at a marketplace version not
  tagged there, with a fake `gh` first on `PATH` that logs its arguments, the preview: (a) no run ->
  exit 6, naming `gh workflow run`; (b) run in progress -> exit 6; (c) run completed with failure ->
  exit 6, naming the run; (d) `gh` exits non-zero -> exit 6; (e) run completed with success -> exit
  0, printing the run it read. With the tag for that version created in the scratch origin and the
  fake answering success, the preview prints the run it read and then exits 5, which shows the read
  runs before step 5. The fake's log shows the HEAD sha passed as the commit. Rows (a) and (e) differ
  only in the fake's answer, so (e) is the control for (a); a release that skipped the read exits 0
  on (a). Unmeasured today: the read does not exist. (from D2, D4)
- **W96.1-C7** - Every line of the shipped `CONTRIBUTING.md`, `.githooks/pre-push`, and the header
  comment blocks of `check-suite-docs.ps1` and `keel-release.ps1` that `grep -n -i -E
  'strict|pre-push|pushgate|suite|workflow'` prints, plus every line W96.1 adds or changes in those
  files (from `git diff -U0`), that states what a hook, a script, a switch or the workflow does, is
  true of the shipped files, each checked against the code it describes; closed-world over that
  extracted list. And over `tr '\n' ' ' < CONTRIBUTING.md`, the extended patterns `the pre-push runs
  +every +suite`, ``runs +`-Strict` +again +on +that +push`` and `pre-push runs +it +strict`, counted
  with `grep -o -E ... | wc -l`, each print 0 (each printed 1 at fce8d25, measured with the same
  command). Broken instrument: a pattern that no longer matches the phrase prints 0 whether or not
  the phrase is there; each pattern printed 1 at fce8d25, so each was shown to match before the
  change.
- **W96.1-C8** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed HEAD; the push's own output shows the push gate's ran lines and
  no `case(s)` line; `gh run list --workflow suites.yml --commit <pushed sha>` shows a run, and its
  conclusion is recorded in the delivery record (success, or failure with each failing section
  named). Control: `gh run list` printed nothing before the push (measured 2026-12-01), so a run
  listed after it is this push's. (from D1)
- **W96.1-C9** - Bounds the phase: no file under `plugins/` changes (`git diff --name-only` over the
  phase's commits lists none under `plugins/`; the same command lists the phase's own files, which
  shows it reads the commits), and the pre-commit passes on every commit made (its section 18
  refuses a record id in a product file). Unmeasured today: the phase's commits do not exist.
  (from D10)
  SUPERSEDED in part, 2026-12-01, at W96.1's plan gate: the phase's product commit is made after its
  human gate, so "over the phase's commits" and "every commit made" cannot be measured at verify;
  that half is `post-enact` and is answered in the delivery record, as C8 is. Its working
  replacement at verify: `git diff HEAD --name-only` (after `git add -N` of the new workflow) lists
  none under `plugins/` and does list the phase's six product paths, and
  `check-suite-docs.ps1 -CommitGate` with exactly those six paths staged exits 0 with section 18's
  ran line.

**Repos:** keel
**Due:** -
**Enact:** push `main` to the public repo, carrying the commits waiting since W92.3 and W96.0; read
the first run of `suites.yml`.
  **Reversible:** partial (a later commit can revert the change; what was published stays in
  history) · **Observable:** yes (`git ls-remote`, `gh run list`)
**Waiting risk:** none
**Risk:** low. A first run that fails on the runner leaves a red cross on `main` until W96.2; a push
refused for want of the `workflow` scope on git's token needs the operator to re-authorise git.
**Out of scope for this phase:** making failing suites pass on the runner (W96.2); any file under
`plugins/`.

### Phase W96.2 - the suites pass on GitHub, and the skip and the release read are observed

Read every run of `suites.yml` since W96.1's push. For each failing section, find the cause in the
runner's environment and change the suite or script outside `plugins/` so it passes there without
removing or skipping a case. A cause in plugin code stops the phase for a re-plan (D10). Push the
work in progress to `ci-trial` and run the workflow there with `gh workflow run suites.yml --ref
ci-trial` until it is green (D7). At enact, merge `ci-trial` into `main`, push, delete the branch,
read the run on `main`, run the release preview against GitHub, then make a records-only push and
confirm it starts no run.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | Every failure the runner showed, named with its cause | W96.2-C1 |
| R2 | The twelve suites pass on the runner with no case removed or skipped | W96.2-C2, W96.2-C3 |
| R3 | The records-only skip observed on a real push | W96.2-C4 |
| R4 | The release read observed against GitHub | W96.2-C5 |

W96.2-C6 covers no requirement: it bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W96.2-C1** - The act log lists every run of `suites.yml` from W96.1's push to W96.2's enact
  (`gh run list --workflow suites.yml --json databaseId,headSha,headBranch,conclusion`), and for
  each failing section in each, its cause and the change that answers it, or `none failed`;
  closed-world over that list. Broken instrument: a list built from memory misses a run the `gh`
  listing shows. Unmeasured today: no run exists.
- **W96.2-C2** - For each of the twelve suites, the case count printed in the green `ci-trial` run
  of the commit W96.2 merges is at least the count a local `-Strict` run printed at W96.1's pushed
  commit (taken once, in the background, at W96.2's grounding), and every case a count lost or a
  line of a `scripts/test-*.ps1` file removed between those commits (`git diff` of
  `scripts/test-*.ps1`) is named in the act log with why; a lower count without that fails. Broken
  instrument: comparing two runs of the same commit, which a deleted case lowers equally. Unmeasured
  today: neither run exists.
- **W96.2-C3** - `post-enact`, because `main` holds W96.2's change only after its push: the newest
  run on `main` of a commit whose paths outside the records paths equal `main`'s tip concludes
  `success`, and its log holds twelve suite ran lines, each `0 failure(s)`. Control: C1's listing
  shows the failing runs before it, so the instrument reads failures. Unmeasured today: no run
  exists. (from D1)
- **W96.2-C4** - `post-enact`, because the skip shows only on a real push: a push holding only
  records paths, made after C5, has no run 10 minutes after (`gh run list --commit <sha>` prints
  none), while the code commit before it has one (the control, read by the same command). Unmeasured
  today: no run exists. (from D1,
  D4)
- **W96.2-C5** - `post-enact`: in a fresh clone of `origin` (branch `main`, clean, equal to the
  remote's `main`, which is C3's green commit), the release preview prints the line naming C3's run
  and then refuses at 5 (the tag `v0.97.0` exists; W96 bumps no version) or a later step, or exits
  0; it does not refuse at 6. Broken instrument: a preview that skipped the read prints no run line
  before its refusal at 5. (from D2, D4)
- **W96.2-C6** - Bounds the phase: no file under `plugins/` changes (D10), and `ci-trial` is absent
  from `git ls-remote origin` after enact (the control: the same command
  lists `main`; on 2026-12-01 `git ls-remote origin refs/heads/main` printed `a6c8589...
  refs/heads/main`). (from D7,
  D10)

**Repos:** keel
**Due:** -
**Enact:** merge `ci-trial` into `main` and push; delete `ci-trial` on the remote; a records-only
push.
  **Reversible:** partial · **Observable:** yes (`git ls-remote`, `gh run list`)
**Waiting risk:** none
**Risk:** medium. A failure whose cause is in plugin code stops the phase (D10); a suite that
depends on this machine in a way the runner cannot copy may need a redesign of that suite's
fixture.
**Out of scope for this phase:** any file under `plugins/`; new cases; a release.

#### Delivery record - W96.0 (planning, delivered 2026-12-01)

This spec, E3 D13 and charter C5 were written and approved; the repo `keel` and phases W96.1 and
W96.2 registered as section 4 says. Plan review: 14 findings in one round, one escalated (the
`ci-trial` pushes), all answered. Verify: round 1 FAIL on the check forms, repaired; round 2 PASS on
all eight fixed checks; the post-enact half of the eighth PASS on the rows read back. Human gate
APPROVED 2026-12-01 ("proceed with recommendation"). Not pushed: out with W96.1's push (D8). Docs
impact: none. Remaining phases: unchanged. Full record:
`progress/phases/W96.0/artifacts/delivery-record.md`.

#### Delivery record - W96.1 (delivered 2026-12-02)

The pre-push runs `-PushGate` (22 seconds on the push that carried it, `clean`); `suites.yml` runs
`-Strict` on GitHub after a code push to `main` and on demand; section 27 holds its `paths-ignore`
equal to the records paths; `*.yml` pinned LF; `keel-release.ps1` reads GitHub's run for HEAD as
refusal 6, before the tag step; `CONTRIBUTING.md` updated. Product commit `c2fd2dd`, pushed with
`88f0250` and the five waiting commits (`a6c8589..88f0250`). Plan review: 3 findings in one round,
all taken; C9's commit half declared `post-enact` by the dated line under it. Verify round 1: C1 to
C7 and C9's verify-time half PASS, C8 INCONCLUSIVE by declaration. Human gate APPROVED 2026-12-02
("proceed with recommendation"). C8 after the push: the remote's `main` equals the pushed HEAD; the
first run, 46866572997, concluded **failure** in 16m15s: eight suites passed, and four (sections
15, 21, 22, 26) failed before their first case because the checkout holds no tags for their `git
archive <tag>`. C9: no `plugins/` path in either commit; the pre-commit was clean on both. Docs
impact: none. Remaining phases: unchanged. Full record:
`progress/phases/W96.1/artifacts/delivery-record.md`.

#### Delivery record - W96.2 (delivered 2026-12-02)

One cause, one change: `suites.yml`'s checkout now fetches every branch and tag (`fetch-depth: 0`),
so the four suites that `git archive` an older tag run on the runner. Product commit `5e92333`,
green on `ci-trial` (run 46886633676, 45m08s), merged as `515e7df` and pushed; `ci-trial` deleted.
Case counts on GitHub equal a local `-Strict` run at `88f0250` for all twelve suites; no suite file
changed. Plan review: 3 findings, two taken, one moot. Verify round 1: C1 and C2 PASS, C3 to C6
INCONCLUSIVE by declaration (C6's `plugins/` half PASS). Human gate APPROVED 2026-12-02 ("proceed
with recommendation"). After enact: C3 PASS (run 46902204478 on `515e7df`, success, twelve suites at
0 failures, 56m13s); C5 PASS (the release preview in a fresh clone printed that run, then refused at
5 on the existing tag `v0.97.0`); C4 PASS (records-only `2bc257a` had no run 10 minutes after its
push, the code commit had one); C6 PASS (no `plugins/` path; no `ci-trial` on the remote).
`actions/checkout@v4`'s Node.js 20 annotation left as a follow-up. Docs impact: none. Remaining
phases: no phases remain. Full record: `progress/phases/W96.2/artifacts/delivery-record.md`.

## 6. Out of scope

- **Outside pull requests, issue and pull request templates, a security policy** - the later epic
  E3 D3 named (D9).
- **Running fewer suites on a code push** (option C) - not doing (D1).

## 7. Open questions

- ~~W96.0's human gate puts two points to the operator: the trial-branch pushes of D7, and D8's
  push timing.~~ Answered 2026-12-01 at W96.0's human gate: both as written, the operator approving
  option 1 ("proceed with recommendation"), which named the `ci-trial` pushes before W96.2's human
  gate and W96.0's commits going out with W96.1's push.

## 8. Process lessons

## 9. Was it worth it

*Judged 2026-12-02 at close-out, against the charter's section on what "done" means and the goals W96
claims, G2 and G4: the charter has no "Why this is worth doing" section, so the first rung of the
ladder was unavailable, and this broader standard is the weaker test. Neither goal names push speed,
which was this workstream's own purpose (section 1).*

**Did it achieve what it was for?** Yes. A push now runs the quick checks only (22 seconds on the
push that carried the change, against about an hour before), and the suites still run independently
of the author's machine (G2): re-taken at close-out with `gh run list --workflow suites.yml`, the
code merge `515e7df` has a successful run, and the two records-only commits after it (`2bc257a`,
`79a2636`) have none. G4 is unchanged in substance: the private-names and user-path checks still
run at commit and before every push, and at commit they refused a user path in a W96.2 gate
artifact before it could leave.

**Is the declared order still right?** Yes: W93 then W94, with W95 waiting on both, and every push
they make is now a fast one. One follow-up is left unplanned: `actions/checkout@v4` runs on a
deprecated Node.js and GitHub forces it onto a newer one; it is a one-line change to fold into the
next phase that touches `suites.yml`, not a workstream. Nothing is proposed for dropping.
