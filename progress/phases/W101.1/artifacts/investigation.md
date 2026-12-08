# W101.1 - investigation

Measured 2026-12-08 at keel commit `016ae64`. "Wrapper" is
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`; `S` is
`plugins/keel-workflow/skills`; "Flat" is `cat $(find plugins -name '*.md') | tr '\n' ' ' | tr -s ' '
| tr 'A-Z' 'a-z'` (23 files) searched with `grep -o '<phrase>' | wc -l`. Scratch is
`~/.keel/projects/keel/phases/W101.1/scratch/`.

## Re-measurements, one per signal

The nine W97.1 placed in W100 (W97.1's row measurement first, then the re-take):

- **S0174** (#9): `grep -o -i answerer | wc -l` over `S/keel-orchestrator/SKILL.md`,
  `S/keel-run-phase/SKILL.md`, `S/keel-plan-workstream/SKILL.md`: 0, 0, 0; control `grep -o -i
  'positive control'` over the same: 4, 4, 4. Two of the three files moved since `2088336`, so
  re-run: unchanged result. Live.
- **S0176** (#11): `grep -o -i immutable` and `grep -o -i 'commit sha'` over
  `S/keel-plan-workstream/SKILL.md`: 0 and 0 (file moved; re-run). Live.
- **S0177** (#12): Flat `artifact under test` 0, `excludes the artifact` 0; control `positive
  control` 36. Live.
- **S0179** (#14): `git diff --quiet 2088336 016ae64 --
  S/keel-plan-workstream/templates/SPEC_TEMPLATE.md S/keel-run-phase/templates/PLAN_REVIEW_BRIEF.md`
  exit 0 (control: the same over `S/keel-run-phase/SKILL.md` exit 1); SPEC_TEMPLATE.md line 137 still
  "Run that control and write what it printed, or write `unmeasured` beside it", PLAN_REVIEW_BRIEF.md
  line 42 still "Eight questions." Live.
- **S0180** (#15): `grep -n -i "working tree"` over `S/keel-plan-workstream/SKILL.md`: line 299 only
  (was 295), inside the same worked example (lines 298 to 302 read). Live.
- **S0181** (#16): PLAN_REVIEW_BRIEF.md unchanged (the S0179 diff); line 42 "Eight questions." Live.
- **S0182** (#17): wrapper line 6744 `Say "        brief: $briefPath"` (was 6392) and line 2618
  `if ($bdR -like "plan/prompts/$BdWs.*-prompt.md") { return $true }` (was 2448); keel-run-phase gate
  1 still states the re-measure of the rest of the prompt as prose only. Live.
- **S0190** (#25): Flat `auto mode` 0, `reply form` 0 (control 36). Live.
- **S0202** (#37): `wc -l < S/keel-orchestrator/SKILL.md`: 1264; `cat plugins/*/skills/*/SKILL.md |
  wc -l`: 4056 over 10 files (was 4028). Live.

The four filed here and never judged:

- **S0205** (#44, gap): `scratch/gate-probe.ps1` sends six PreToolUse Bash payloads to
  `scripts/keel-plugins-gate.ps1` under a fresh session id: `sed -ibak`, `sed -Ei`, `sed
  --in-place`, `sudo patch`, `git -C . checkout` each into `plugins/a` exit 0; control `sed -i 's/a/b/'
  plugins/a` exit 2. All five gaps live.
- **S0206** (#45, refusal): `grep -n -F '(?ms)^param' scripts/check-suite-docs.ps1`: line 1279;
  `grep -n -i ParamBlock` exit 1. `scratch/param-probe.ps1` applies the line's own pattern: a one-line
  param block followed by a column-0 `)` reads names `Repos,a,list`; the multi-line control reads
  `Repos`. Live.
- **S0207** (#46, gap): `tr '\n' ' ' < S/keel-run-phase/templates/VERIFIER_BRIEF.md | grep -oiE
  'user +(folder|path)|private|redact|committed|absolute path[^}]*'`: `committed`, `absolute path to
  the project folder`; the same over `S/keel-run-phase/SKILL.md` for `user +(folder|path)|private[-
  ]names|redact`: nothing; control `positive +control` over the brief: 4. Live.
- **S0208** (#47, gap): wrapper `grep -n 'function ConvertTo-SpStamp'`: line 915; `grep -n -i
  DateKind`: exit 1; `grep -n -iE 'PSEdition|PSVersionTable'`: exit 1 (nothing refuses PowerShell 7).
  `pwsh` is installed at `/c/Program Files/PowerShell/7/pwsh`. Live, not re-probed under pwsh.

The six from another machine (expected local ids: the next free after S0208, in issue order):

- **#39 -> S0209** (friction): the obligation the issue names still reads at `S/keel-orchestrator/
  SKILL.md` ("Measure a factual claim before you put it inside an option"). Its first suggested
  direction, a slot making each option's claim carry its command or UNMEASURED, already exists:
  `S/keel-orchestrator/templates/DECISION_BRIEF.md` line 156 `{{the claim, worded as it appears in
  the question}} -> {{the command and its actual output, or UNMEASURED}}`, first appearing at the
  import `ac343d1` (`git log -S`), so it was there when the three failures happened. Its second,
  the plan reviewer asked about claims inside options: `grep -n -i option
  S/keel-run-phase/templates/PLAN_REVIEW_BRIEF.md` exit 1. Live, premise partly departs (direction 1
  exists).
- **#40 -> S0210** (gap) and **#48 -> S0214** (gap): `grep -rli dashboard plugins/ scripts/
  CHARTER.md DESIGN-CHARTER.md` exit 1; control `grep -rli tracker plugins/ | wc -l`: 16.
  `ls plugins/keel-surfaces/skills`: `keel-documents`, `keel-tracker`. One request, #48 the full brief.
- **#41 -> S0211** (wrong-doc): wrapper line 10323 `Say "  Issue #$issueNum is still OPEN on GitHub.
  Re-run with -CloseIssue to close it, or close it by hand."`, in the `else` of the `-CloseIssue`
  block (lines 10312 to 10324 read); no GitHub read on that branch. Live.
- **#42 -> S0212** (gap): `git grep -l PSModuleAnalysisCachePath -- plugins scripts` exit 1; control
  `git grep -l 'function Split-Csv' -- plugins scripts` prints the wrapper alone, exit 0 (corrected after verify round 1:
  without the path limit it prints five paths, the wrapper among them). `git grep -l -E
  '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1' | wc -l`: 10 (the issue said 9; the tenth is
  `scripts/test-commit-gate.ps1`). Live, count departs.
- **#43 -> S0213** (gap): wrapper lines 7890 to 7894 `if ($Repos) { $revNames = @(Split-Csv $Repos);
  Assert-ReposDeclared ...; Set-Prop $p 'repos' $revNames }`; help line 5769 offers `revise-phase
  -Needs <ids|none>` and no `-Repos none`. Live.

## The two earlier rules the dashboard runs into

- `DESIGN-CHARTER.md` P25 (line 638): "`gap` and `friction` wait for a second project or an argued
  exception". No decided-by label.
- `CHARTER.md` section 2 (line 33): "the default answer to a new thing is no", added in `76ac9f7`
  (2026-12-01); the frozen charter's same sentence cites P12, and `DESIGN-CHARTER.md` P12 (line 401)
  reads "New plugin, new skill, new script, new state field, new node role: default REJECT". CHARTER.md
  as a whole was approved by the operator (row C2, 2026-11-26); this sentence has no label of its own.
- The frozen charter (`~/Projects/keel-records/keel/CHARTER.md`) row P8, 2026-11-10, decided by the
  operator: "The shared progress files are designed so that a dashboard can be generated from them."

Positive control: every absence above was paired with a search that matched in the same file or
tree: `positive control` 4, 4, 4 beside `answerer` 0; Flat `positive control` 36 beside each Flat
zero; `sed -i` refused (exit 2) beside the five passes; the multi-line param block reading only
`Repos`; `positive +control` 4 in the verifier brief; `ConvertTo-SpStamp` at 915 in the file where
`DateKind` is absent; `function Split-Csv` found where `PSModuleAnalysisCachePath` is not; `tracker`
16 where `dashboard` is 0. A broken instrument would print zero on the control as well.

## Questions put to the operator

### Q1 - the dashboard (put 2026-12-08T05:54:01-05:00)

> # 🔶 What to do with the request for a keel dashboard
>
> **Whether keel takes on a local web dashboard now, later or never decides what the next large piece of keel work is.**
>
> Keel plans and runs projects with Claude Code, and today you can only see a project's plan and progress as text in the terminal. On another machine, a work copy of keel built its own local web page. It draws every project's plan, lists what needs the person running it, and starts Claude sessions from a click. It went through eleven releases and two rounds of real use. Two reports from that copy reached keel's public issue list: issue 40, a short first request, and issue 48, the full design with its lessons. Issue 48 asks keel to investigate first and then build. Nothing in keel today mentions a dashboard.
>
> **Two earlier rules stand in the way. Each is a tradeoff, not a wall:**
>
> - **Design charter rule 25** ("a project reports; it does not legislate") says a report of something missing or of friction must "wait for a second project or an argued exception".
>   - *Who decided:* the record does not say. The design charter's rules carry no decided-by label.
>   - *Why:* one project's session sees one case and has not read keel's design.
>   - *What keeping it costs:* this request comes from one project, so it waits until another project asks.
>   - The exception I would put on record: the dashboard has already been built and used through eleven releases. Also, keel's earlier charter recorded your decision of 2026-11-10 on sharing progress through the repo. Its text says the shared progress files are "designed so that a dashboard can be generated from them".
> - **The project charter, section 2**, says keel "grows by deepening what exists, and the default answer to a new thing is no". This comes from design charter rule 12, which names a new plugin, skill or script as a default reject.
>   - *Who decided:* the record does not say for this sentence. You approved the charter as a whole on 2026-11-26.
>   - *Why:* every added skill competes with the others for attention in every session.
>   - *What keeping it costs:* a dashboard is a new skill, a new server script and a new web page, so the rule turns it down unless something that already exists can hold it. The nearest home is the plugin that already copies a project's plan onto a tracker board (keel-surfaces). It would hold the dashboard as a third skill.
>
> **Its size**, from issue 48's own suggested plan:
> - First, one phase that only investigates. It measures how keel stores progress for one-person and shared projects, marks each of the copy's features as keep, adapt or drop, and puts open questions to you.
> - Then four build slices, each shipped as its own release:
>   1. A read-only page with the project list and the plan, drawn both as a tree and as lanes.
>   2. The history of sessions and their cost.
>   3. Starting and answering sessions from the page.
>   4. The items the copy never built.
> - Issue 48 also asks for a real-use phase after each build.
>
> By the issue's own figures (unmeasured here, because the copy's source is not public), the copy took eleven releases, a 653-line server and a page of about 900 lines, with a suite of 211 test cases. That is several workstreams, larger than any piece of work open now.
>
> **Open work worth doing before it, each with its reason:**
>
> - **Issue 42** (test suites that move the user folder leave a PowerShell cache file in the working folder): the dashboard's own suite would run under a moved user folder, as issue 48 asks, and would inherit the leak. Small.
> - **Issue 45** (the commit check misreads a parameter block written on one line and raises false refusals): the dashboard's server is a new script with a parameter block, which is the shape that trips it. Small.
> - **Optionally, workstream W100** (the skills sized to their readers, with keel's rules for checks and controls; nine open reports wait for it): a build this size leans on suites with negative controls, which is where those rules bite. But W100 also resizes every skill and is large itself, so waiting for it delays the dashboard a long way.
> - **Not needed first:** workstream W94 (keel developed from a second machine), workstream W95 (the old records frozen and archived) and the other open reports. None of them touches what the dashboard reads or builds.
>
> **The goal it would serve:** goal G1, "I can plan a large project with Claude and the plan survives sessions, compaction and months of gaps", which no open work serves today. For shared projects it would also serve goal G7: several people working on one keel project without losing each other's work. That pairing is my judgement, not a measurement.
>
> ⚠️ **Nothing is done until you approve the exact commands at the end of this phase. After that, closing an issue is public and cannot be taken back:** declining closes issues 40 and 48; folding issue 40 into 48 closes issue 40.
>
> ## The options
>
> > ✅ **A - Register it now as an epic**: a group of workstreams for the dashboard, serving G1 and G7, starting with one planning workstream whose first phase is issue 48's investigation. The build slices become workstreams only after that investigation and your answers to it. I'll ask where it goes among the other work in the next question, with the other placements.
>
> **B - Register it now as one workstream.** Its planning phase does the investigation and then plans every slice as a phase of that one workstream. Simpler, but one workstream for four releases is long, and the investigation may show the slices should ship separately.
>
> **C - Defer it**: record both reports as seen but not scheduled, with a return date (I would suggest 2027-01-15), and register nothing now.
>
> **D - Decline it**: close both issues with the reason that keel stays terminal-only.
>
> **And, with A or B:** ✅ issue 40 is recorded as folded into issue 48 (issue 48 is the same request written in full, and two open reports for one request would be judged twice). Or both stay open and are recorded side by side.
>
> ## Why I recommend A
>
> The request has been built and used for real, your earlier decision on shared progress anticipated it, and it gives G1 its first piece of work in this project. An epic that starts with the investigation lets the investigation decide the slices, instead of committing to four workstreams now.
>
> **Reply however you like** - pick one, name a different option, or ask about any of them.

**Answer** (given 2026-12-08T06:15:26-05:00): "proceed with recommendation" - option A, an epic whose first
planning workstream investigates, and issue 40 folded into issue 48 (recorded REFILED into the
local id issue 48 receives).

### Q2 - where the other fixes go, and the order (put 2026-12-08T06:16:46-05:00)

> # 🔶 Where the fixes for the other open reports go, and in what order
>
> **This decides which repairs keel makes next, and whether they come before or after the dashboard investigation you just chose.**
>
> I re-checked the other 17 open reports against keel as it is today, and every one still describes a real problem. Two of them say something that has since moved, and neither changes that:
>
> - **Issue 42** says nine test suites move the user folder. There are now ten: a suite added in workstream W98 (the repo scripts fixed) is the tenth. The cache setting the issue asks for is still in none of them.
> - **Issue 39** reports that a rule for questions put to you ("measure a factual claim before you put it inside an option") failed three times in another project while the rule was loaded. It suggests two fixes. The first, a slot in keel's question template that makes each option's claim carry its measurement or the word unmeasured, already exists and was there when the failures happened. The second, asking the fresh plan reviewer to look for unmeasured claims inside options, does not exist. So the report stands on the second fix and on the failures themselves.
>
> **The earlier decision this touches:** on 2026-12-03 you chose to place nine reports about keel's rules for checks and controls in workstream W100 (the skills sized to their readers). I propose keeping all nine there, unchanged.
>
> **Design charter rule 25 again:** every report of something missing or of friction that I confirm needs an argued exception to "wait for a second project". The one-line reason for each is in the table.
>
> | Report (issue) | What is wrong | Proposed home | The exception argued |
> |---|---|---|---|
> | Nine reports: 9, 11, 12, 14, 15, 16, 17, 25, 37 | gaps in the rules for checks and controls, and the size of the skills | W100, unchanged | as judged on 2026-12-03: each was found in keel's own work |
> | 39 | the plan reviewer is not asked about unmeasured claims inside options | W100 (it is skill text) | three cited failures with the rule loaded, which is the evidence keel's rules need before one is strengthened |
> | 46 | the verifier's template does not say that a report it writes into a shared project's committed folder must not quote a user folder path | W100 (it is template text) | a private path reached a commit in keel's own work and was caught only by keel's own commit check; a shared project without that check would publish it (goal G4, nothing sensitive leaves this machine) |
> | 44 | five kinds of shell write into the plugin folder pass the gate meant to stop them | new workstream W102 | a live session changed a file in the plugin folder without the reading the gate demands |
> | 45 | the commit check misreads a parameter block written on one line and raises false refusals | W102 | a false refusal acts on one case; no exception needed |
> | 42 | suites that move the user folder leave a cache file in the working folder | W102 | seen six times in another copy, it leaves a stray file in a public repo's working folder, and the dashboard's suite would inherit it |
> | 41 | the signal tool says an issue is still open on GitHub without asking GitHub | W102 | a wrong message; no exception needed |
> | 43 | a phase's declared repos cannot be cleared once set | W102 | it forced a workaround in a real re-plan, and the same command already accepts "none" for a phase's needs |
> | 47 | under PowerShell 7, an unrelated write rewrites the times already stored in shared progress files | W102 | it contradicts what keel 0.99.0's changelog promises, and churns commits in a project shared between machines running the two PowerShell versions (goal G7, several people on one project) |
>
> **The new work, as it would be registered:**
>
> - **W102 - "Six open defects fixed in the repo scripts and the state tool"**: one workstream at the top level, serving goals G2 (work gets done and independently verified) and G3 (the system improves from friction that actually happened), with its own planning phase.
> - **E4 - "keel has a local web dashboard"**: an epic at the top level, serving goals G1 and G7, grouping the dashboard's investigation and the build slices it decides. Inside it, **W103 - "The dashboard investigated and planned"**, whose first phase is issue 48's investigation.
>
> Nothing here is irreversible: the homes and the order can be changed later, with keel's order command or a re-plan. The fixes stay open until their work is done, and the only issue closed at the end of this phase is issue 40, as you chose.
>
> ## The order (today: this triage, then W94, W95, W100)
>
> > ✅ **A - Fixes first, then the dashboard**: this triage, W102 (the six fixes), W103 (the dashboard investigation), W94 (keel developed from a second machine), W95 (the old records frozen and archived), W100.
>
> **B - Dashboard first**: this triage, W103, W102, W94, W95, W100. The investigation only reads and builds nothing, so the fixes could still land before the first build slice.
>
> **C - Keep today's order and add the new work at the end**: this triage, W94, W95, W100, W102, W103.
>
> Any single report can instead go to a different home, or be deferred with a return date. Name it and where.
>
> ## Why I recommend A
>
> Two of the six fixes sit in the dashboard's path, all six are small, and doing them first still brings the dashboard ahead of the longer work.
>
> **Reply however you like** - accept the table and pick an order, change any row, or ask about any of it.

**Answer** (given 2026-12-08T06:33:20-05:00): "proceed with recommendation" - the table as proposed (the nine in W100
unchanged; issues 39 and 46 into W100; issues 41, 42, 43, 44, 45 and 47 into a new workstream W102;
the dashboard as epic E4 holding planning workstream W103) and order A: W101, W102, W103, W94, W95,
W100.


### Q3 - figures moved in the filed reports (put 2026-12-08T06:46:06-05:00, after plan review round 1 found the gap; the investigate gate is re-recorded after the answer)

> # 🔶 Figures that moved in the reports since they were filed
>
> **This settles whether the reports whose quoted figures have moved keep the verdicts you approved a moment ago.**
>
> Every report quotes figures from keel as it stood the day it was filed: line numbers in a file, and sometimes a count. The reviewer found that I had put only two of those moves to you (issues 42 and 39), and a sweep found the rest. They are below. In each case the problem the report describes is still there, word for word, only at a different place or size:
>
> | Report (issue) | Filed figure | Figure today |
> |---|---|---|
> | 37 - the skills are large and read in full | all skill files together: 4028 lines; the largest, the orchestrator skill: 1264 | together 4056 lines; the orchestrator skill still 1264 (the run-phase skill 649 to 663, the plan-workstream skill 580 to 584, the close-workstream skill 417 to 427) |
> | 11 - no rule says which git reference a check may name | the lines naming HEAD in the plan-workstream skill: 192, 194, 267, 294, 297 | the same five lines, each moved down four: 196, 198, 271, 298, 301, still inside other rules and their examples |
> | 15 - a control that stops working once the work is committed | "working tree" once, line 295, inside a worked example | once, line 299, inside the same example |
> | 17 - a phase prompt's instructions are checked only by prose | the state tool's lines 6392 and 2448 | the same two lines, now 6744 and 2618 |
> | 41 - the signal tool says an issue is still open without asking GitHub | the state tool's line 9291 | the same line, now 10323 |
> | 43 - a phase's repos cannot be cleared | the state tool's lines 7626 to 7630, its help at line 5588 | the same code at 7890 to 7894, the help at 5769 |
>
> Three more quote figures that have not moved: issue 14 (the spec template's lines 136 to 137), issue 16 (the plan reviewer's template, 170 lines, "Eight questions." at line 42) and issue 45 (the commit check's line 1279).
>
> Nothing here is irreversible: the figures go into the triage record and the judgement text beside each report, and nothing is published for these reports.
>
> ## The options
>
> > ✅ **A - Keep every verdict as approved**, with today's figures written into each report's row and judgement beside the filed ones.
>
> **B - Treat one or more as changed enough to look at again.** Name which, and I will defer it with a return date instead.
>
> ## Why I recommend A
>
> Each figure moved because unrelated text was added above it, or, for issue 37, because the skills grew. Growth makes that report's point stronger, not weaker.
>
> **Reply however you like** - accept, name a report to look at again, or ask about any row.

**Answer** (given 2026-12-08T06:55:54-05:00): "proceed with recommendation" - option A, every verdict kept as approved, with
today's figures written beside the filed ones.
