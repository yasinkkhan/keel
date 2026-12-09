# W102.3 - plan: re-plan W102 to add the repair of GitHub's suites run

**Phase:** W102.3, kind `replan`, actor `agent`, repos `keel`. **Procedure:** `keel-plan-workstream`
amend mode. **Spec amended:** `plan/workstreams/W102_six-open-defects-fixed.md`.

## What the re-plan decides

W102.1 delivered with its check W102.1-C8 failed: GitHub's run of `suites.yml` for `362760c` was
cancelled at the 150-minute limit twice, where the twelve successful runs before it on `main` took 39
to 63 minutes (investigation, section 2). W102.2 cannot pass its own W102.2-C9, which needs a
passing run, until that is repaired. The operator chose on 2026-12-09 to repair it in a phase of its
own with the same gates as any other (option A against B, a quick revert, and C, W102.2 first).

The amendment adds one delivery phase, **W102.4**, at run order 4, and moves **W102.2** from run
order 2 to 5, scope unchanged. W102.4 finds what is slow on GitHub's runner by timing there, from a
temporary branch dispatched with `gh workflow run suites.yml --ref <branch>`, repairs it, proves the
repair with a run of the repaired tree on that branch, then pushes `main` and reads `main`'s run.
The judgement this re-plan makes is how much to ask of W102.4: it is held to diagnose before it
repairs (the cause is suspected, not proven) and to prove the repair on GitHub's runner before
`main` - not to redesign the workflow, add per-suite timing to `main`'s run, or raise the timeout.
Those would be scope this repair does not need.

## Changes

1. **`plan/workstreams/W102_six-open-defects-fixed.md`**, by inserted and appended lines only. No
   existing line changes: not the status line (line 3), not the `keel:phases` comment (line 14), not
   the original phase table or its run-order paragraph, not any earlier Decision row, phase block or
   delivery record.
   - o. One line inserted directly below line 14, a second `keel:phases` comment carrying the
     amended phases and order, marked as the amendment, so the marker the spec template calls
     machine-read agrees with the registered run orders (no script reads either line - grounding):
     `<!-- keel:phases W102.1,W102.4,W102.2 run=W102.1,W102.4,W102.2 - amended 2026-12-09 by re-plan W102.3 (D15 to D19); the line above is the plan as first written -->`.
     Like the first, it lists delivery phases only (W102.0 and W102.3 are planning phases).
   - a. Five Decision rows, D15 to D19, inserted directly below D14 at the end of section 3's table
     (text in "Drafted spec text", A).
   - b. An amended phase table and run-order paragraph, appended at the end of section 4, below the
     paragraph beginning "The scope cells hold no backtick" (text B).
   - c. W102.4's phase block, appended at the end of section 5, below W102.1's delivery record and
     above `## 6. Out of scope` (text C).
2. **State rows, at the enact step** (after the operator's approval at the human gate), in this
   order:
   - `revise-phase -Phase W102.2 -RunOrder 5` (frees nothing needed, but keeps 2 unused; done first
     so the add below never meets a clash);
   - `add-phase -Phase W102.4 -Scope '<W102.4 scope cell, verbatim from text B>' -Actor agent
     -RunOrder 4 -Repos keel -Owner p-3f0f`.
   No `-Needs`, no `-Due`, no `-PromptPath` (the prompt is written at the record gate, then registered
   with `revise-phase -Phase W102.4 -PromptPath plan/prompts/W102.4-prompt.md`).
3. **At the record gate:** `plan/prompts/W102.4-prompt.md` written from
   `PHASE_PROMPT_TEMPLATE.md` and registered; W102.2 gets no prompt (it is not next, and it has
   none - its prompt is written when W102.4 delivers); W102.3's delivery record appended to the spec
   below W102.4's block; `reference/INDEX.md` rebuilt; one commit, then push `main` (records paths
   only, so no suites run starts).
4. **Phase artifacts** under `progress/phases/W102.3/artifacts/`: this plan, the patch
   `changes-keel.patch` (the spec diff), `verify-report.md`, `enact-record.md`,
   `delivery-record.md`.

Nothing under `scripts/`, `.github/` or `plugins/` changes in this phase.

## The amended table (rows to register), for fixed check C5

| Phase | Run order | Kind | Actor | Repos | State action |
|---|---|---|---|---|---|
| W102.1 | 1 | deliver | agent | keel | none (delivered) |
| W102.3 | 3 | replan | agent | keel | none (this phase) |
| W102.4 | 4 | deliver | agent | keel | `add-phase` |
| W102.2 | 5 | deliver | agent | keel | `revise-phase -RunOrder 5` (from 2) |

W102.0 (kind plan, order 0, delivered) is untouched. The scope registered for W102.4 must equal the
Scope cell in text B character for character; W102.2's stored scope does not change.

## Held phases

W102.2 is held by this re-plan at stage `planned` (status: "held by re-plan W102.3"); it resumes at
`planned`, its prompt unwritten. No held phase has a prompt to rewrite.

## Drafted spec text

### A. Decision rows, inserted below D14

~~~
| **D15** | 2026-12-09 | Amends D1. W102.1 is delivered with W102.1-C8 recorded as failed, and the timeout of GitHub's run of `suites.yml` is repaired in a delivery phase of its own, W102.4, which runs the same eight gates as any phase, with a fresh plan reviewer and a fresh verifier; W102.2 runs after it. W102 now has three delivery phases. Checks written from D1: W102.1-C7 is delivered and unchanged; **W102.2-C6** and **W102.2-C8** keep their text, since neither depends on the number of phases (C6 names the versions and the changelog entry; C8 the paths W102.2 may touch, measured against W102.2's own HEAD, after W102.4's commit). | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option A of the question put while recording W102.1 ("proceed with recommendation"). Rejected there: B, removing the cache lines at once outside the process; C, running W102.2 first, whose own W102.2-C9 needs a passing run. |
| **D16** | 2026-12-09 | W102.4 measures before it repairs, on GitHub's runner: from a temporary branch whose `suites.yml` is changed to print timings, dispatched with `gh workflow run suites.yml --ref <branch>`. The repaired tree is then run the same way, with `main`'s `suites.yml` unchanged, before anything reaches `main`. The temporary branch is deleted before W102.4's verify. Each push of that branch, and each dispatch, is shown to the operator as the exact commit, branch and command and made on their word at the time: it comes before W102.4's own human gate, so no earlier approval covers it. A push starts no run on `main` and the branch can be deleted, but a run's log stays public after it is. | **Proposed by the planning session.** The cause is suspected, not proven: this machine does not reproduce the slowdown (a suite took 138.9 seconds before the cache lines and 139.2 after), and the cancelled logs name no slow suite: attempt 1 of run 48199308846 printed nothing in its 150 minutes, and attempt 2 printed, 88 minutes in, the output of `test-concurrent-writes` ending `27 case(s), 1 failure(s)` (its row `PAUSED-KILLED-within-the-wait`, 17177 ms against a 10000 ms wait), then nothing for 61 minutes until the cancellation. W102.1's delivery record says neither log names a suite, which holds for attempt 1 only. Precedent: run 46886633676, dispatched on a temporary branch on 2026-12-02 and since deleted. |
| **D17** | 2026-12-09 | A repair that removes the module analysis cache lines from the suites, or moves the cache out of each suite's scratch root, amends D14 and is put to the operator, with W102.4's measurement from GitHub, before it is made. A repair that keeps the cache in the scratch root leaves D14 and D6 standing. A cause found in plugin code, or one whose repair needs a path outside `scripts/` and `.claude/rules/` (the workflow file included), stops W102.4 for a re-plan; D10 stands. So does a diagnosis that finds no cause in the repository, for example the `362760c` tree passing on the runner within 75 minutes when dispatched: W102.4 then records what it measured and hands back, since with no change outside the records paths a push to `main` starts no run for W102.4-C7 to read. A suite row that fails on the runner, as `test-concurrent-writes`' timing row did in attempt 2 of run 48199308846, is inside W102.4 where its repair lies under `scripts/`; a row's bound or expected result is not loosened to make it pass without putting that to the operator first. | **Proposed by the planning session.** D14 was decided by the operator on 2026-12-08 as the repair for the stray cache folder S0212 reported; whether the lines stop that folder was never reproduced (section 2), so removing them gives up a repair whose effect is unmeasured, and whether that trade is worth it is theirs. Raising `timeout-minutes` or changing the workflow would hide the slowdown rather than repair it. |
| **D18** | 2026-12-09 | "Its usual time" is a `suites.yml` run that concludes `success` with no more than 75 minutes from its creation to its last update, as `gh run view <id> --json createdAt,updatedAt` reports them. | **Proposed by the planning session.** The twelve successful `push` runs on `main` before `362760c` took 39 to 63 minutes; 75 leaves twelve minutes over the slowest and is half the 150-minute limit. |
| **D19** | 2026-12-09 | Run order: W102.4 at 4, W102.2 moved from 2 to 5; W102.3, the re-plan, holds 3. No phase declares a need on another: W102.2 could start before W102.4 delivers, and only its W102.2-C9 waits on a passing run, so the order alone puts it after. | **Proposed by the planning session.** Run orders are unique per workstream, and 2 sits below the re-plan's 3. |
~~~

### B. Appended at the end of section 4

~~~
#### Phase table as amended by re-plan W102.3, 2026-12-09 (D15 to D19)

The table above is the plan as first written and is not rewritten. From 2026-12-09 the phases are:

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W102.1** | Delivered 2026-12-09, with W102.1-C8 failed; scope as in the table above | agent | keel | - | as above | done |
| **W102.3** | Re-plan W102: add a phase that gets GitHub's suites run on main passing again (it times out since 362760c), ordered ahead of W102.2 | agent | keel | - | this spec, by inserted and appended lines only; the phase's records | register W102.4 and move W102.2 in the state; push `main` |
| **W102.4** | GitHub runs of suites.yml on main conclude success within 75 minutes again: what is slow on the GitHub runner found by timing there, from a temporary branch run by workflow_dispatch; the cause repaired and the repaired tree run there first; then pushed to main and the run read; the temporary branch deleted | agent | keel | - | the suites and scripts the cause lies in, under `scripts/` (and `.claude/rules/` if a rule describes them); the phase's investigation, act log and delivery record | push `main`; GitHub's run of the suites read |
| **W102.2** | Unchanged; scope as in the table above | agent | keel | - | as above | as above |

**Run order as amended: W102.1 (1, delivered), W102.3 (3, this re-plan), W102.4 (4), W102.2 (5)** -
not numeric: W102.4 runs before W102.2 because W102.2-C9 needs GitHub's run to pass (D15, D19). The
next runnable phase after W102.3 is **W102.4**.
~~~

### C. Appended at the end of section 5, above `## 6. Out of scope`

~~~
### Phase W102.4 - GitHub's run of the suites passing again (added by re-plan W102.3, 2026-12-09)

Since `362760c`, GitHub's run of `suites.yml` on `main` is cancelled at its 150-minute limit
(W102.1's delivery record above). The suspected cause, unproven, is the line each of the eleven
suites gained in W102.1 (D6, D14): with `PSModuleAnalysisCachePath` pointed into the scratch root, a
child `powershell.exe` writes no cache there and analyses the modules again each time it starts
(measured here at 2.00 to 3.96 seconds a start, against 0.69 to 0.91 with the default cache). This
machine lists 92 modules and runs the strict suites in 3784 seconds; what GitHub's image holds was
not measured. On GitHub, attempt 1 of the cancelled run 48199308846 printed nothing; attempt 2 printed,
88 minutes in, `test-concurrent-writes` failing its timing row `PAUSED-KILLED-within-the-wait` (17177 ms
against a 10000 ms wait), then nothing for 61 minutes until it was cancelled.

W102.4 first measures on GitHub's runner (D16): a temporary branch whose `suites.yml` prints timings,
dispatched with `gh workflow run suites.yml --ref <branch>`. What it times is the phase's choice; the
least that settles the cause is a child `powershell.exe` start with and without the scratch cache and
the runner's module count, and, if that does not explain the time, each suite's start and end. Then
it repairs the cause where it lies under `scripts/`. If the repair removes the cache lines or moves
the cache out of the scratch root, it is put to the operator first (D17). A cause outside `scripts/`
and `.claude/rules/`, or no cause in the repository at all, stops the phase for a re-plan with what
it measured (D17). The repaired tree is run on
the branch with `main`'s `suites.yml` unchanged and must pass within 75 minutes (D18) before it is
pushed to `main`; the branch is deleted before verify. No file under `plugins/` changes, so no
release (D10).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | What is slow or stuck on GitHub's runner, found by timing there | W102.4-C1 |
| R2 | The timing done from a temporary branch run by workflow_dispatch | W102.4-C1 |
| R3 | The cause repaired | W102.4-C2, W102.4-C3 |
| R4 | The repaired tree run on GitHub's runner before `main` | W102.4-C2 |
| R5 | Pushed to `main`, and GitHub's run read concluding `success` within 75 minutes | W102.4-C7 |
| R6 | The temporary branch deleted | W102.4-C5 |
| R7 | The prose the phase ships is true | W102.4-C6 |

W102.4-C4 and W102.4-C5's path bound constrain the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W102.4-C1** - `progress/phases/W102.4/artifacts/investigation.md` names the id of each
  `workflow_dispatch` run of `suites.yml` the diagnosis used and quotes, from each run's log, the
  timing lines the conclusion rests on. The verifier runs `gh run view <id> --json
  event,headBranch,conclusion` for each id and confirms `event` is `workflow_dispatch` and the head
  branch is not `main`, then runs `gh run view <id> --log`, finds every quoted line in it, and finds
  a line naming a Windows runner image (`Image: windows-`), under whatever step name the log gives
  it. Read at W102.3: run 47955005147's log (2026-12-08) prints one such line, `Image:
  windows-2025-vs2026`, under the step name `UNKNOWN STEP`; run 46886633676's (2026-12-02) prints
  it under `Set up job`. A quotation from a local run, or from a run on `main`,
  fails it. Broken-instrument output: `gh run view` of an id that does not exist exits non-zero, and
  a line absent from the log is not found by a search over it. (from D16)
- **W102.4-C2** - A `workflow_dispatch` run of `suites.yml` on the temporary branch concludes
  `success` within 75 minutes (D18), read with `gh run view <id> --json
  event,headSha,conclusion,createdAt,updatedAt`, and its head commit is the working tree the verifier
  is given: `git diff <headSha> --name-only` (that commit against the working tree, run in the
  project folder, with `git status --porcelain` listing no untracked path outside the records paths)
  lists records paths only, so nothing under `scripts/`, `.claude/rules/` or `.github/` differs
  between what ran on GitHub and what W102.4 will commit. Broken-instrument output: run 48199308846,
  for `362760c`, reads `cancelled` after 150 minutes per attempt, which fails it; a run dispatched on
  a branch whose `suites.yml` still carries the timing edit, or before a later repair, makes `git
  diff <headSha> --name-only` list that file, which fails it. (from D16, D18)
- **W102.4-C3** - Either D14 stands or it is amended on the record, read from the working tree. The
  verifier lists the suites holding the cache line (`grep -l PSModuleAnalysisCachePath
  scripts/test-*.ps1`). If that list contains all eleven files that hold it at `362760c` (more is
  allowed), the verifier reads every listed suite and confirms D14 as it states it: the cache path
  is set, as an environment variable of the suite's own process and under its scratch root, at or
  before every line that moves `USERPROFILE`. Otherwise, or if any listed suite's cache path leaves
  its scratch root, the spec carries a Decision row below D19, dated 2026-12-09 or later, that amends
  D14 and is labelled decided by the operator. Broken-instrument output: a suite with its line
  removed and no such row fails it; at `2cb800d` the `grep -l` lists no file. (from D14, D17)
- **W102.4-C4** - Every suite the phase changes exits 0 with 0 failures here, with a case count at
  least its count at W102.4's grounding; `check-suite-docs.ps1 -CommitGate` with the phase's files
  staged exits 0. Broken instrument: a suite that skips rows also reports 0 failures, so the case
  counts are compared. Unmeasured today: the change does not exist.
- **W102.4-C5** - Bounds the phase: `git diff HEAD --name-only` and `git status --porcelain` in the
  project folder at verify list no path outside `scripts/`, `.claude/rules/` and the records paths,
  and none under `plugins/` or `.github/`; and, at verify, `git ls-remote origin 'refs/heads/*'` lists no
  branch but `main` and `release`. Broken-instrument output: at `be35e0c` the `ls-remote` lists
  exactly `main` and `release`, so a left temporary branch adds a line and fails it. (from D10, D16,
  D17)
- **W102.4-C6** - Closed-world over a named list: every comment line the phase adds or changes in
  `scripts/` and every line it changes in `.claude/rules/` (`git diff -U0`), and each timing, run id
  and cause the delivery record states. Each is true of the shipped code, or matches the run log or
  command cited beside it. A miss a reader finds outside that list is noted and answered in the
  delivery record. Broken instrument: a list built from memory misses a changed line `git diff -U0`
  shows. Unmeasured today: the prose does not exist.
- **W102.4-C7** - `post-enact`, because nothing reaches `main` before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success` within 75 minutes (D18), read with `gh run view <id> --json
  headSha,conclusion,createdAt,updatedAt`. Control, run at W102.3: `gh run list --workflow
  suites.yml` printed the twelve successful runs and the cancelled 48199308846, so the instrument
  reads runs and their times; a commit with no run prints no row for it.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** a GitHub run takes up to an hour each time; three runs (diagnosis, the repaired
tree, `main`) is the least.
**Risk:** low to medium. A repair that removes the cache lines gives up S0212's repair, whose effect
on the stray folder was never reproduced, which is why D17 puts it to the operator. A diagnosis that times only the suspected cause can miss
a second one; C2's run of the whole repaired tree on GitHub bounds it.
**Out of scope for this phase:** changing `suites.yml` on `main` or its `timeout-minutes` (D17);
per-suite timing in `main`'s run; any file under `plugins/` (D10); W102.2's work.
~~~

## Fixed checks - W102.3, re-planning W102

Copied from `plugins/keel-workflow/skills/keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`:

- **W102.3-C1** - every amendment is an appended, dated, labelled row and nothing above it is rewritten (the spec's diff against the commit before the phase adds lines only, outside the phase table);
- **W102.3-C2** - no delivered phase's plan text or delivery record changes;
- **W102.3-C3** - every check written from an amended decision has its amended text recorded by check id;
- **W102.3-C4** - each held phase is named with the stage it resumes at, and no held phase's prompt is rewritten (the amended spec outranks it);
- **W102.3-C5** - the rows to revise equal the amended table, both ways (post-enact half answered at record);
- **W102.3-C6** - run orders stay unique;
- **W102.3-C7** - the next runnable phase after the re-plan is named by declared run order.

How each is decided here: C1 by `git diff --no-renames be35e0c -- <spec>` showing only `+` lines
(no `-` line) and none inside the original section 4 table; C2 by the same diff touching no line of
W102.1's block, the W102.0 or W102.1 delivery record, and by `git diff be35e0c --
progress/phases/W102.0 progress/phases/W102.1` printing nothing; C3 by D15 naming W102.2-C6 and
W102.2-C8 (the checks tagged `from D1` that are not delivered) with their text kept, and D17 naming
no check (it amends nothing yet); C4 by the delivery record's line "W102.2 resumes at planned" and
W102.2 having no prompt (`phase.json` `promptPath` null, no `plan/prompts/W102.2-prompt.md`); C5 by
the table above against text B and, after enact, against `status` and each `phase.json`; C6 by the
orders 0, 1, 2->5, 3, 4 being distinct; C7 by text B naming W102.4 and, after enact, `status` naming
W102.4 once W102.3 is delivered (the half after delivery answered in the delivery record).

## Plan review round 1 - 8 findings, how each was answered

1. W102.4-C2, C3, C5 named W102.4's commit, which exists only after its enact. **Repaired:** each
   now reads the working tree at verify (`git diff HEAD`, `git status --porcelain`, `grep -l` over
   `scripts/`), and C2 compares the dispatched run's head commit with that working tree.
2. C1 looked for `Set up job` lines; current logs give the image line the step name `UNKNOWN STEP`.
   **Re-taken:** run 47955005147's log holds one `Image: windows-` line, under `UNKNOWN STEP`.
   **Repaired:** C1 looks for the image line under any step name.
3. C3's "dated after D15" refused a same-day amendment, and its branches left a twelfth suite
   undefined. **Repaired:** "below D19, dated 2026-12-09 or later"; the first branch is "contains all
   eleven (more is allowed)", the second is everything else.
4. D17 and the Risk line said removing the lines brings the stray folder back; section 2 says that
   was never reproduced. **Repaired:** both now say removal gives up a repair whose effect is
   unmeasured.
5. Text B's table lacked the W102.3 row the plan's table has. **Repaired:** B gains a W102.3 row,
   its scope the stored one verbatim.
6. No exit when the diagnosis finds no cause in the repository. **Repaired:** D17 and the phase
   block stop W102.4 for a re-plan in that case, with what it measured.
7. The `keel:phases` comment would disagree with the registered orders. **Repaired:** Changes 1.o
   inserts a second, marked comment below it; the first stays as written (C1).
8. (escalate) D16 pre-approved branch pushes that do not exist yet. **Answered without a new
   decision:** D16 now says each branch push and dispatch is shown as the exact commit, branch and
   command and made on the operator's word at the time, which is what the reversibility rule already
   requires for an act outside an approved change set. Named again at the human gate.

## Put to the operator at the human gate

Two lines in the amendment are the planning session's proposals with consequences outside the
repository's files, and are named in the question at the human gate: the 75-minute bound (D18), and
that W102.4 pushes a temporary branch to the public repository and dispatches runs on it, each push
previewed and confirmed when it is made (D16).

## Verify round 1 - overall FAIL on one finding outside the check rows, how it was answered

The seven checks passed (C5's post-enact half declared). The verifier found D16's reasoning false:
it said neither cancelled log names a suite, copied from W102.1's delivery record. **Re-taken:**
`gh run view 48199308846 --attempt 1 --log` prints the step's `check-suite-docs` line at 00:48:43
and then only the cancellation at 03:18:36; the default log (attempt 2) prints, at 06:00:00, 88
minutes after the step's first line, the output of `test-concurrent-writes` ending with its row
`PAUSED-KILLED-within-the-wait` failing (17177 ms against a 10000 ms wait) and `27 case(s), 1
failure(s)`, then nothing until the cancellation at 07:01:47. **Repaired:** D16's reasoning states
both attempts and that W102.1's record holds for attempt 1 only; W102.4's block states the same; D17
puts a suite row that fails on the runner inside W102.4 where its repair lies under `scripts/`, and
forbids loosening a row's bound or expected result without putting it to the operator. The minor
finding (D17 said a push with no change under `scripts/` starts no run, where only a records-only
push starts none) is repaired to "no change outside the records paths".
