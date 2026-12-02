# W96.0 - plan

Planning phase for W96, "Pushes stop waiting on unchanged code: records-only pushes skip the suites,
the slow suites run as checks on GitHub". Kind `plan`; its checks are the eight fixed checks below.
The brief is the handoff `plan/handoffs/p-3f0f-run-w96-0-plan-w96-pushes-that-stop-waiting-on-u.md`
and W92 spec row D14; the operator's choice it rests on is quoted in `grounding.md`.

Revised after plan review round 1 (14 findings; how each is answered is listed at the end).

## Changes

1. **`plan/workstreams/W96_pushes-stop-waiting-on-unchanged-code.md`** (new): the spec, from
   `SPEC_TEMPLATE.md`, sections 1-9 in the template's order and columns (Decisions with a Date
   column and the labels **Decided by the operator** / **Proposed by the planning session**; the
   phase table with its `Due` and `Enact step` columns; the header's `Goals: G2, G4` and `Repos:
   keel`). It holds the outline below. Written for the public repo: no user folder, no machine, no
   private name; paths under the user folder written from `~`.
2. **`plan/epics/E3_one-public-repo.md`**: one dated row appended to section 6, **D13**, amending
   D3 as spec D3 and D9 say; and beneath section 1's "Not part of done" line and section 2's
   "Outside contributions" bullet, one dated line each: "Amended 2026-12-01 (D13): the suites run as
   checks on GitHub after a push that changes code; the rest stands." No existing text is edited.
3. **`CHARTER.md`**: a decision row **C5** appended to section 6 (the same amendment, project
   level, since W96 sits at the project root), and beneath the section 3 bullet "Outside pull
   requests", one dated line: "Amended 2026-12-01 (C5): the suites run as checks on GitHub after a
   push that changes code; the rest stands." No existing text is edited.
4. **State, at enact** (after the operator approves at the human gate):
   - `keel-state.ps1 add-repo -Name keel -RepoPath . -Branch main -Detail "the product: this repo's own top folder"`
     (writes `keel.json` `repos`);
   - `keel-state.ps1 add-phase -Phase W96.1 -Scope "<row W96.1 scope>" -Actor agent -RunOrder 1 -Repos keel -PromptPath plan/prompts/W96.1-prompt.md`;
   - `keel-state.ps1 add-phase -Phase W96.2 -Scope "<row W96.2 scope>" -Actor agent -RunOrder 2 -Repos keel`.
   No `-Needs` (the operator placed W96 first; it needs no open workstream), no `-Due`, owner the
   planner by default (`p-3f0f`, the only person).
5. **`plan/prompts/W96.1-prompt.md`** (new), at the record gate, from `PHASE_PROMPT_TEMPLATE.md`;
   W96.2's prompt is written at W96.1's record gate.
6. **`progress/phases/W96.0/artifacts/`**: this phase's artifacts (grounding, investigation, plan,
   act log, verify report, enact record, delivery record), and `reference/INDEX.md` rebuilt.
7. **Commits**: the spec, the E3 and charter lines and the artifacts after verify; the state rows,
   `keel.json`, prompt, delivery record and index at the record gate; each local and reported. Not
   pushed: they go out with W96.1's push, which runs the new hook (spec D8). This is named to the
   operator at the human gate, because the planning procedure pushes an approved plan at once in a
   shared project and today that push runs the hour-long pre-push.

## The spec's outline

### Section 1

The Measured items of `grounding.md` and the facts of `investigation.md`, each with its command or
file and what it printed, under `**Measured 2026-12-01, at fce8d25:**`; the Not read items beneath.

### Decisions (dated 2026-12-01)

- **D1** - The work splits by where it runs. Before every push, on this machine: every check the
  push ran before except the twelve suites (seconds). On GitHub, after a push to `main` that changes
  a path outside the records paths: the twelve suites (`check-suite-docs.ps1 -Strict`). A
  records-only push runs no suite anywhere. Rejected: B (one push per phase only), C (suites mapped
  to the files they cover), option 3 (A alone). **Decided by the operator**, 2026-12-01, approving
  option 1 of the question put on this point ("proceed with recommendation"), after writing "a
  combination of A and D".
- **D2** - A release waits for GitHub: `keel-release.ps1` refuses unless the suites run for the
  release commit itself completed with success, in place of running `-Strict` locally. **Decided by
  the operator**, same approval of text put on this point: "For a release, the phase that ships it
  would wait for GitHub's green tick", "I'd also have keel check the run's result before a release
  phase can finish".
- **D3** - E3 D3 is amended: checks on GitHub come forward from the later epic into W96, for push
  speed, which D3 never weighed. **Decided by the operator**, same approval: "W96 would amend D3 as
  your decision".
- **D4** - The records-only skip is the workflow's `paths-ignore`, and a new `check-suite-docs.ps1`
  section, run at every gate, holds that list equal to the records paths the script already defines
  (one authority, P10, mechanically held, P11). Because `paths-ignore` can skip a push of more than
  300 files that did change code, D2's release read takes the run for the release commit itself,
  and the workflow also runs on `workflow_dispatch`, so a release commit with no run gets one by
  `gh workflow run`. The release's GitHub read runs right after it reads the remote's `main` (step
  4), before the tag and fast-forward steps, and prints the run it read. **Proposed by the planning
  session.**
- **D5** - The push gate is a new switch, `-PushGate`: every section `-Strict` runs except the
  twelve suites, which print one line saying they run on GitHub. `-Strict` stays: GitHub runs it,
  and a person can run it by hand. The commit gate gains only D4's new section, which reads one
  file. **Proposed by the planning session.**
- **D6** - The product folder is registered as repo `keel` (`add-repo`), so W96's code phases carry
  a `changes-keel.patch`. **Proposed by the planning session.**
- **D7** - Two phases. W96.1 lands the mechanism on `main` and records the first GitHub run's
  outcome, pass or fail. W96.2 makes the suites pass on GitHub's runner without weakening a case,
  and observes the records-only skip and the release read against GitHub itself. To learn whether a
  fix works there, W96.2's implement step pushes its work in progress to a trial branch `ci-trial`
  on the public repo and runs the workflow on it with `gh workflow run`; the branch is deleted at its
  enact. **Proposed by the planning session**; the trial-branch pushes, which happen before W96.2's
  human gate, are put to the operator at W96.0's human gate.
- **D8** - W96.0's commits are not pushed at once; they go out with W96.1's push, which runs the new
  hook, as D14 of W92 did for W92.3's record commit. **Proposed by the planning session**, and named
  to the operator at the human gate.
- **D9** - The rest of E3 D3 stands: outside pull requests, issue and pull request templates and a
  security policy stay with the later epic. W96 stays at the project root, where it was registered.
  **Proposed by the planning session**, as the reading of D3's amendment.
- **D10** - W96 changes no file under `plugins/`. A runner failure whose cause is in plugin code is
  not fixed in W96.2: W96.2 stops and hands back for a re-plan, because a plugin change ships a
  release (scope and cost). **Proposed by the planning session.**

### Section 2 (scope) holds

Not mapped suites to files (option C). No new suite for `keel-release.ps1` (it has none today);
W96.1's checks exercise it in a scratch clone with a fake `gh`. No branch protection or required
status checks (they gate pull requests, which D9 keeps closed). The commit gate changes only by D4's
section. No GitHub notification settings. No file under `plugins/` (D10), so no release and no
CHANGELOG entry. The private-names and user-path checks stay on this machine, before the push:
GitHub has no private-names list, and a check after the push is too late (stated in the approved
option). Unverified and stated: whether all twelve suites pass on the runner (W96.2's subject);
whether Git Credential Manager's token can push a workflow file (W96.1's push answers it).

### Section 7 (open questions)

None open at writing. The two named to the operator at the human gate (D7's trial-branch pushes, D8)
are recorded there as answered, with the date, once answered; a different answer is appended as a
dated Decision row.

### Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| W96.1 | The push runs every check but the twelve suites; a GitHub workflow runs the suites on a push to `main` that changes a non-records path, and on demand; its records-only skip is held equal to the records paths; a release reads GitHub's run for its commit instead of running the suites | agent | keel | - | `.githooks/pre-push`, `scripts/check-suite-docs.ps1`, `.github/workflows/suites.yml`, `.gitattributes`, `scripts/keel-release.ps1`, `CONTRIBUTING.md`; the act log and delivery record | push `main` (the waiting commits with it); the first GitHub run read |
| W96.2 | The twelve suites pass on GitHub's Windows runner with no case removed or skipped; the records-only skip and the release read observed against GitHub | agent | keel | - | the suites and scripts outside `plugins/` the runner needs changed; the act log and delivery record | `ci-trial` merged to `main` and pushed, the branch deleted; a records-only push |

Run order: W96.1, W96.2 (numeric; W96.2 needs W96.1's workflow on `main` and its first run).
Next runnable: **W96.1**, the phase whose prompt the record gate writes.

### W96.1 requirements and checks

R1 pre-push runs every check but the suites (C1, C2). R2 a workflow runs the suites on a code push to
`main` and on demand (C3). R3 the records-only skip, held equal to the records paths (C3, C4). R4 the
YAML pinned LF (C5). R5 the release reads GitHub's run for its commit, after step 4 and before step 5
(C6). R6 the docs and headers say where the suites run (C7). R7 pushed, the first run read and
recorded (C8). C9 bounds the phase.

- **C1** - `.githooks/pre-push` runs `check-suite-docs.ps1 -PushGate` and holds no `-Strict` (grep
  counts 1 and 0; 0 CRLF pairs by `xxd`). `-PushGate` from the repo root exits 0 in under 120
  seconds, prints the 7a ran line `changelog: entry heading`, prints one line saying the suites run
  on GitHub, and prints no line matching `case\(s\)`. Control: in a scratch clone with the phase's
  patch applied and `CHANGELOG.md`'s current heading renamed, `-PushGate` exits non-zero and its
  output holds 7a's own text `has no ENTRY HEADING for marketplace version`; a push gate that
  skipped 7a still exits non-zero there (7b refuses the same mutation) but without that text, so the
  text is the discriminator. Unmeasured today: the switch does not exist.
- **C2** - Each of the twelve suite sections runs at `-Strict` and not at `-PushGate`: the verifier
  reads the guard enclosing each of the twelve `scripts/test-*.ps1` invocations and states, per
  suite, the condition it tests; each must be true under `-Strict` and false under `-PushGate`
  alone, and 7a's guard true under both. No fixed count of guard lines is required. Behavioural
  half: C1's run prints no `case(s)` line and C8's GitHub run prints twelve. Broken instrument: a
  guard reading `$Strict -or $PushGate` on a suite is true under `-PushGate`, and C1's run would
  then print that suite's `case(s)` line. Unmeasured today: the guards do not exist.
- **C3** - `.github/workflows/suites.yml` parsed with Python's `yaml` (6.0.3 present; it reads the
  key `on` as `True`) shows: a `push` trigger with `branches: [main]` and a `paths-ignore` list, a
  `workflow_dispatch` trigger, one job on `windows-latest` with `timeout-minutes` set, and a step
  running `scripts/check-suite-docs.ps1 -Strict` under Windows PowerShell (`shell: powershell` or
  `powershell.exe`). Control: the same parse of a copy with `workflow_dispatch` deleted prints it
  absent. Unmeasured today: the file does not exist.
- **C4** - The new section's ran line, at `-PushGate` and at `-CommitGate`, says the workflow's
  `paths-ignore` equals the records paths. In a scratch clone with the patch applied, each of three
  mutations makes `-PushGate` exit non-zero naming the difference: `progress/**` removed from the
  list; `scripts/**` added; the workflow file deleted. Broken instrument: a section that did not
  compare exits 0 on the first two. Unmeasured today: the section does not exist.
- **C5** - `git check-attr eol -- .github/workflows/suites.yml` prints `eol: lf`, and the file has 0
  CRLF pairs (`xxd -p | tr -d '\n' | grep -o 0d0a | wc -l`). Control: before the change it printed
  `eol: unspecified` (measured).
- **C6** - `keel-release.ps1` no longer runs `check-suite-docs.ps1`: `grep -n check-suite-docs
  scripts/keel-release.ps1` prints no line numbered after the header's closing `#>` (at HEAD it
  printed lines 156, 158 and 162, after `#>` at line 36, and line 23 inside the header). In a scratch
  clone whose `origin` is a scratch bare repo holding HEAD on `main`, at a marketplace version not
  tagged there, with a fake `gh` first on `PATH` that logs its arguments, the preview: (a) no run ->
  exit 6, naming `gh workflow run`; (b) run in progress -> exit 6; (c) run completed with failure ->
  exit 6, naming the run; (d) `gh` exits non-zero -> exit 6; (e) run completed with success -> exit
  0, printing the run it read. With the tag for that version created in the scratch origin and the
  fake answering success, the preview prints the run it read and then exits 5, which shows the read
  runs before step 5. The fake `gh`'s log shows the HEAD sha passed as the commit. Rows (a) and (e)
  differ only in the fake's answer, so (e) is the control for (a); a release that skipped the read
  exits 0 on (a). Unmeasured today: the read does not exist.
- **C7** - Every line of the shipped `CONTRIBUTING.md`, `.githooks/pre-push`, and the header
  comment blocks of `check-suite-docs.ps1` and `keel-release.ps1` that `grep -n -i -E
  'strict|pre-push|pushgate|suite|workflow'` prints, plus every line W96.1 adds or changes in those
  files (from `git diff -U0`), that states what a hook, a script, a switch or the workflow does, is
  true of the shipped files, each checked against the code it describes; closed-world over that
  extracted list. And over `tr '\n' ' ' < CONTRIBUTING.md`, the extended patterns `the pre-push
  runs +every +suite`, ``runs +`-Strict` +again +on +that +push`` and `pre-push runs +it +strict`,
  counted with `grep -o -E ... | wc -l`, each print 0 (each printed 1 at HEAD, measured with the same
  command). Broken instrument: an unflattened grep prints 0 at HEAD for a wrapped phrase.
- **C8** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed HEAD; the push's own output shows the push gate's ran lines and
  no `case(s)` line; `gh run list --workflow suites.yml --commit <pushed sha>` shows a run, and its
  conclusion is recorded in the delivery record (success, or failure with each failing section
  named). Control: `gh run list` printed nothing before the push (measured), so a run listed after
  it is this push's.
- **C9** - bounds the phase: no file under `plugins/` changes (`git diff --name-only` over the
  phase's commits lists none under `plugins/`; the same command lists the phase's own files, which
  shows it reads the commits), and the pre-commit passes on every commit made (its section 18
  refuses a record id in a product file).

### W96.2 requirements and checks

R1 every failure the runner showed, named with its cause (C1). R2 the suites pass there unweakened
(C2, C3). R3 the records-only skip observed (C4). R4 the release read observed against GitHub (C5).
C6 bounds it.

- **C1** - The act log lists every run of `suites.yml` from W96.1's push to W96.2's enact (`gh run
  list --workflow suites.yml --json databaseId,headSha,headBranch,conclusion`), and for each failing
  section in each, its cause and the change that answers it, or `none failed`; closed-world over
  that list. Broken instrument: a list built from memory misses a run the `gh` listing shows.
  Unmeasured today: no run exists.
- **C2** - For each of the twelve suites, the case count printed in the green `ci-trial` run of the
  commit W96.2 merges is at least the count a local `-Strict` run printed at W96.1's pushed commit
  (taken once, in the background, at W96.2's grounding), and every case a count lost or a line of a
  `scripts/test-*.ps1` file removed between those commits (`git diff` of `scripts/test-*.ps1`) is
  named in the act log with why; a lower count without that fails. Broken instrument: comparing two
  runs of the same commit, which a deleted case lowers equally. Unmeasured today: neither run
  exists.
- **C3** - `post-enact`, because `main` holds W96.2's change only after its push: the newest run on
  `main` of a commit whose paths outside the records paths equal `main`'s tip concludes `success`,
  and its log holds twelve suite ran lines, each `0 failure(s)`. Control: C1's listing shows the
  failing runs before it, so the instrument reads failures.
- **C4** - `post-enact`, because the skip shows only on a real push: a push holding only records
  paths, made after C5, has no run 10 minutes after (`gh run list --commit <sha>` prints none),
  while the code commit before it has one (the control, read by the same command).
- **C5** - `post-enact`: in a fresh clone of `origin` (branch `main`, clean, equal to the remote's
  `main`, which is C3's green commit), the release preview prints the line naming C3's run and then
  refuses at 5 (the tag `v0.97.0` exists; W96 bumps no version) or a later step, or exits 0; it does
  not refuse at 6. Broken instrument: a preview that skipped the read prints no run line before its
  refusal at 5.
- **C6** - bounds the phase: no file under `plugins/` changes (D10), and `ci-trial` is absent from
  `git ls-remote origin` after enact (the same command lists `main`, the control).

## Fixed checks - W96.0, planning W96

- **W96.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W96.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W96.0-C3** - Each check in the spec's section 5 is numbered `W96.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W96.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W96.0-C5** - Every Decision row opens with a who-decided label.
- **W96.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W96.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W96.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Plan review round 1, answered

1. Release order (step 5 before 6): D4 moves the GitHub read to right after step 4; W96.1-C6 shows it
   with a tagged version; W96.2-C5 restated for a clone on `main`.
2. A deleted case lowers both counts: W96.2-C2 compares with W96.1's commit and names every removed
   line.
3. C2 decided on a post-enact run: W96.2-C2 reads the `ci-trial` run of the commit merged.
4. 7b refuses the 7a control too: W96.1-C1's discriminator is 7a's message text.
5. Rigid guard count: W96.1-C2 reads each suite's guard, no count.
6. Untouched stale lines: W96.1-C7 extracts every line naming strict, pre-push, suite or workflow
   in the shipped files.
7. Commit-gate contradiction: D5 and section 2 say the commit gate gains D4's section.
8. Plugin-code failures: D10, a hand-back for a re-plan.
9. Charter and E3 scope lines: Changes 2 and 3.
10. D8 premature: D8 is now the planning session's proposal, named at the human gate.
11. D3 over-attributed: split into D3 (the operator's) and D9 (the planning session's reading).
12. Template columns, labels, goals: Changes 1.
13. Check forms: every W96.1 and W96.2 check carries a control with its output, a broken-instrument
    output, or unmeasured with a reason.
14. Trial-branch pushes before W96.2's human gate (escalated): put to the operator at W96.0's human
    gate, with the alternative of no push before that gate.
