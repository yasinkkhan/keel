# W96.0 - grounding

Taken 2026-12-01, from the product at `fce8d25` (clean tree, `main`), before any change. Planning
phase: the brief is the handoff `plan/handoffs/p-3f0f-run-w96-0-plan-w96-pushes-that-stop-waiting-on-u.md`
and the W92 spec's row D14; there is no spec yet and no prompt.

Measured:

- `keel-state.ps1 status`: exit 0, `next: W96.0 [plan]`; W93.0, W94.0, W95.0 planned; W95 waits on
  W93 and W94; 3 commits on `main` not on the remote (`a6c8589..HEAD`); 30 open signals, 1 unpushed.
  `tree`: W96 sits at the project root (not under E3), claims G2 and G4, order #1; W93 #2, W94 #3,
  W95 #4. No one else's work: one person, `p-3f0f`, owns every phase.
- The handoff's `## Next` and `## Why`: W96 plans records-only pushes skipping the twelve suites and
  the slow suites running on GitHub, "amending E3 D3, the operator choice of 2026-12-01"; the three
  local commits go out with the first W96 push.
- W92 spec row D14 (`plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md` line 178):
  decided by the operator 2026-12-01; states every push runs the pre-push `check-suite-docs.ps1
  -Strict`, twelve suites, 1,284 cases, about an hour; "W96 ... makes records-only pushes skip the
  suites and moves the slow suites to checks on GitHub".
- E3 row D3 (`plan/epics/E3_one-public-repo.md` line 154): "Outside pull requests are not taken; a
  later epic decides. Checks on GitHub, issue and pull request templates and a security policy go to
  that later epic too." Decided by the operator 2026-11-26 in the word "C" on pull requests; the move
  of the checks was "a stated reading of that answer and was not corrected".
- The operator's choice, read from the previous session's transcript
  (the session file under `~/.claude/projects/` for this repo, id beginning `c79b8570`): at 2026-12-02T00:10Z UTC
  (2026-12-01 evening local) they wrote "I think a combination of A and D is probably where I'm
  leaning"; the reply (00:11Z) laid out the split: "On your machine, before every push: the quick
  checks. Seconds. On GitHub, after a push that touches code: the 12 test scripts. ... Records-only
  pushes: no test scripts anywhere", "For a release, the phase that ships it would wait for GitHub's
  green tick", "I'd also have keel check the run's result before a release phase can finish", and
  option 1 "W96 would amend D3 as your decision, add the records-only skip to the push hook, add the
  GitHub workflow, and test whether the suites pass there". The operator answered "proceed with
  recommendation" at 00:13Z.
- `.githooks/pre-push` (LF, 10 lines): runs `scripts/check-suite-docs.ps1 -Strict`, exits with its
  code. `.githooks/pre-commit` runs `-CommitGate`. `git config core.hooksPath` printed `.githooks`.
- `scripts/check-suite-docs.ps1` (2328 lines): `grep -n 'if ($Strict)'` finds 13 guards: 7a
  (line 1129, a changelog heading test, cheap) and twelve suite sections, 9, 11, 14, 15, 17, 19, 20,
  21, 22, 23, 24, 26, each running one `scripts/test-*.ps1` in a child `powershell.exe` and parsing
  its summary line. The twelve `scripts/test-*.ps1` files on disk (`ls scripts`) are exactly those
  twelve. Sections 13, 16, 18 and 25 read every tracked file whenever `-CommitGate` is absent.
- Run with neither `-CommitGate` nor `-Strict` (the push scope less 7a and the suites), with
  `PSModulePath` unset: exit 0 in 18 seconds, `clean`, 16 `ran` lines (charter, manifests,
  inventory, records paths, ascii, state writer, param shadowing, changelog newest heading and
  signal ids, gate wiring, index, wrapper help, line endings 99 files, private names 48 entries over
  102 paths and 3 unpushed messages, history ids 63 paths, user paths 102 paths).
- The push that took an hour: W92.3's delivery record
  (`progress/phases/W92.3/artifacts/delivery-record.md` line 34) "The product's push ran from
  19:32:54 to 20:29:57, its pre-push `-Strict` printing `clean` with every suite at 0 failures";
  that push's own output file (previous session's task `bwm5o26uf.output`) holds `clean` and
  `a036008..a6c8589  main -> main`.
- The records paths are defined once, in `check-suite-docs.ps1` lines 181-284:
  `$script:RecordsFiles = @('keel.json', 'CHARTER.md')`, `$script:RecordsFolders = @('plan',
  'record', 'reference', 'progress')`, plus a docs root a tracked `keel.json` declares
  (`keel.json` declares none: read in full, keys `$schema`, `name`, `title`, `created`, `git`,
  `tracker`, `quarantine`, `repos`, `keelVersion`, `progress`). `Test-RecordsPath` answers for one
  path. Section 18 refuses a workstream id of 10 or more in any non-records tracked file.
- `scripts/keel-release.ps1` (209 lines): header lists refusal exit 6, "scripts/check-suite-docs.ps1
  -Strict failed (run last, because it is the slow one)"; `-Apply` pushes `release` and the tag in
  one atomic push, "The pre-push hook ... runs -Strict again on that push".
- `CONTRIBUTING.md` lines naming the push-time suites: 32 ("pre-push runs it strict"), 73, 78-79
  ("runs `-Strict` again on that push, so budget for two runs of it"), 91-97 ("the pre-push runs
  every suite"), 125 ("what `scripts/check-suite-docs.ps1 -Strict` runs at push"); found with `grep
  -rn -i "pre-push\|\-Strict" --include=*.md` over the repo outside the records paths, which also
  listed only `CHANGELOG.md` history lines and one unrelated `Set-StrictMode` rule line.
- GitHub: `git remote -v` = `https://github.com/yasinkkhan/keel.git`; `gh repo view` printed
  `"visibility":"PUBLIC"`; `gh api .../actions/permissions` printed `"enabled":true,
  "allowed_actions":"all"`; `.../actions/workflows` printed `"total_count":0`; `gh run list` printed
  nothing, exit 0. `ls .github` exit 2 (no such folder); the same `ls` listed `.githooks`. `git
  ls-files` holds 0 `.yml`/`.yaml` files. `gh auth status`: logged in, token scopes include
  `workflow`.
- `git check-attr eol -- .github/workflows/suites.yml` printed `eol: unspecified`, so a new YAML
  file has no pin (`.gitattributes` pins `.githooks/*`, `*.ps1`, `*.md`, `*.json`, `*.html`,
  `*.txt`).
- GitHub's billing docs (docs.github.com, "Billing and usage" and "Actions runner pricing", searched
  today): standard GitHub-hosted runner use is free and unlimited on public repositories; the
  standard Windows labels (`windows-latest`) run on 4-CPU, 16 GB machines for public repositories.
- The suites' dependencies, by `grep -o -i ... | wc -l` per file over `scripts/test-*.ps1`: every
  suite but two overrides `USERPROFILE` into a scratch home; `test-signal-judgement.ps1`,
  `test-outward-guard.ps1` and `test-items.ps1` name `gh` (15 to 53 times), and the first two write
  their own fake `gh` into a scratch folder first on `PATH` (their headers say so);
  `test-outward-guard.ps1` notes Program Files cannot be hidden from a child process.

Not read:

- Whether all twelve suites pass on GitHub's Windows runner: not measurable without a workflow
  running there, which is the planned work's first observation. Recorded in the spec as unmeasured.
- The 1,284 case count was not re-taken (an hour's run); it comes from D14 and W92.3's plan. Nothing
  here depends on the exact number.
- Whether Git Credential Manager's token, which `git push` uses (`credential.helper` = `manager`),
  carries the `workflow` scope that pushing a file under `.github/workflows/` needs: `gh`'s token
  does; git's was not read. The first push of the workflow answers it.
- Whether the operator's GitHub account sends email on a failed run: notification settings were not
  read.
- The suites' bodies beyond the dependency counts and their headers: their behaviour on the runner
  is the planned work's subject, not this plan's.
