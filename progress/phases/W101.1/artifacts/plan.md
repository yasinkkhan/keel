# W101.1 - plan

The investigate gate was first recorded at 2026-12-08T11:33:38Z after Q1 (answered 06:15:26-05:00)
and Q2 (answered 06:33:20-05:00). Plan review round 1 found a premise departure no question covered;
the investigation was reopened, Q3 put and answered (06:55:54-05:00), and the gate re-recorded at
2026-12-08T11:55:58Z, the entry C3 compares against (every answer precedes it). This plan writes the
triage document from those answers and the re-measurements, then previews the enact commands.

Round 1 findings and their answers: (1) ids re-measured at the human gate, item 3a below; (2) enact
record, published-text comparison and delivery record, items 3b to 3d below; (3) the moved figures,
answered by Q3 and written into each row.

## Changes

1. **`record/W101/W101.1-triage.md`** (new), in this section order:
   - header naming the commit measured at (`016ae64`) and how measurements were taken (the D3 rule:
     `git diff --quiet 2088336 016ae64 -- <path>` exit 0 for an unchanged file, re-run otherwise);
   - `## The dashboard request` first: the verdict (epic E4 with planning workstream W103; issue 40
     folded into issue 48), the two earlier rules, the argued exception, the size, the goals;
   - `## Verdict table`: 19 rows, first cell the signal id (S0174, S0176, S0177, S0179, S0180, S0181,
     S0182, S0190, S0202, S0205, S0206, S0207, S0208, and S0209 to S0214 for issues 39, 40, 41, 42,
     43, 48), then issue, area, measurement with what it printed, earlier judgement (for the nine:
     CONFIRMED, W97.1, W100; others `none`), verdict with reason and, for CONFIRMED gap or friction,
     the argued exception;
   - `## Work to register`: W102, E4, W103 (with W103.1), each with id, title, goals, parent, signals,
     place in the order;
   - `## Questions put to the operator`: Q1, Q2 and Q3 word for word with the put and answer times,
     copied from `investigation.md`, and both investigate gate entries' times;
   - `## Adoptions`: the six issues with expected ids and the exact `adopt-signal` commands;
   - `## Resolution texts`: the one resolution (S0210 REFILED into S0214) with its `Proposed lines:`
     list;
   - `## Counts`: verdicts by kind, signals by area, work proposed. No table outside the verdict table
     has a row starting `| S`.
2. **`progress/phases/W101.1/artifacts/act-log.md`** (gate 4, no repos): `Done by: claude`, the date,
   the file produced.
3. **Enact (gate 7, after the human gate approves each exact command)**: exactly the commands under
   `## Enact commands` below, in D9's order (adoptions, registrations and order, judgements, the one
   resolution), each step stopping before the next if an id the wrapper assigns differs from the one
   previewed. The triage document carries the same block. Nothing outside the project's state, the
   local signal store and issue 40 changes.
   - **3a. At the human gate, before presenting:** re-measure the highest signal id in the store (a
     Python max over `~/.keel/signals/*.json`) and the highest workstream and epic ids (`tree`); if the
     highest is not S0208, W101 and E3, rewrite the expected ids, the commands and the document, and
     run another verify round before enact.
   - **3b. `progress/phases/W101.1/artifacts/enact-record.md`**: `Reversible: none`, `Observable:
     yes`, each approved command as run, its exit code and the id or line it printed.
   - **3c. After the resolution:** `gh issue view 40 -R yasinkkhan/keel --json state,comments`; the
     last comment's text is compared, after the wrapper's prefix, with the approved `-Detail`
     character for character, and the result written in the enact record.
   - **3d. `progress/phases/W101.1/artifacts/delivery-record.md`**: the phase id, `Docs impact:
     none`, `Remaining phases: no phases remain`, the post-enact checks C8, C9 and C11 each answered
     with its observation, and the verifier's noted items answered; then the spec section 5 append,
     the index rebuild and the handoff (status will print no brief for W102.0 or W103.1).

## Checks

The spec's W101.1-C1 to C12, unchanged. C8, C9 and C11 are post-enact and are recorded
INCONCLUSIVE at verify by their declaration, answered in the delivery record.

## Out of scope

No file under `plugins/` or `scripts/`; no planning of W102, E4 or W103 beyond registering them; no
change to W94, W95 or W100 beyond their place in the order and the signals accepted into W100.

## Enact commands

Each line runs as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1 <verb> ...` from the project folder, the arguments single-quoted as shown (no argument holds an apostrophe).

**Step 1 - adoptions (D2), in issue order; stop if an assigned id differs:**

```
adopt-signal -Project 'proj-1daabc06' -Phase 'W3.27' -Kind 'friction' -Issue 39 -Id 'S0034' -Name 'm-d023b52b'    # expect S0209
adopt-signal -Project 'proj-1daabc06' -Phase 'W4.5' -Kind 'gap' -Issue 40 -Id 'S0035' -Name 'm-d023b52b'          # expect S0210
adopt-signal -Project 'proj-1daabc06' -Phase 'W3.4' -Kind 'wrong-doc' -Issue 41 -Id 'S0033' -Name 'm-d023b52b'    # expect S0211
adopt-signal -Project 'proj-1daabc06' -Phase 'W6.2' -Kind 'gap' -Issue 42 -Id 'S0036' -Name 'm-d023b52b'          # expect S0212
adopt-signal -Project 'proj-1daabc06' -Phase 'W6.9' -Kind 'gap' -Issue 43 -Id 'S0037' -Name 'm-d023b52b'          # expect S0213
adopt-signal -Project 'proj-1daabc06' -Phase 'W10.2' -Kind 'gap' -Issue 48 -Id 'S0039' -Name 'm-d023b52b'         # expect S0214
```

**Step 2 - registrations and order (D7); stop if an id differs:**

```
add-workstream -Id 'W102' -Title 'Six open defects fixed in the repo scripts and the state tool' -Parent 'root' -Goals 'G2,G3'
add-epic -Id 'E4' -Title 'keel has a local web dashboard' -Groups 'the dashboard investigation and the build workstreams it decides: a read-only page of the plan, the session history and cost, sessions started from the page, and the items the copy never built' -Goals 'G1,G7' -Parent 'root'
add-workstream -Id 'W103' -Title 'The dashboard investigated and planned' -Parent 'E4' -Kind 'planning'
add-phase -Phase 'W103.1' -Kind 'plan' -Scope 'Investigate the dashboard request (issue 48, with issue 40 re-filed into it): measure the keel state of one-person and shared projects, mark each feature of the copy keep, adapt or drop with a reason, put the open questions to the operator, then decompose epic E4 into its build workstreams' -Actor 'agent' -RunOrder 1
order -Id 'W102' -After 'W101'
order -Id 'E4' -After 'W102'
order                                                                                                               # expect W101, W102, W103, W94, W95, W100
```

**Step 3 - judgements (D4), all `-As 'CONFIRMED' -Phase 'W101.1'`:**

```
judge-signal -Id 'S0174' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: no skill names the context a control is run in, so a control can pass for its author and fail for the verifier (answerer 0 in three skills, positive control 4 in each). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0176' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: no rule says which git reference a check or control may name (immutable 0, commit sha 0 in keel-plan-workstream SKILL.md). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0177' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: no rule keeps the document a content check examines out of the files it searches (flat artifact under test 0, excludes the artifact 0). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0179' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: the output a spec says a control printed is re-taken by no reader (SPEC_TEMPLATE.md and PLAN_REVIEW_BRIEF.md unchanged since 2088336). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0180' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: no rule covers a control that worked when taken and stops discriminating once the work is committed (working tree once in keel-plan-workstream SKILL.md, line 299, inside a worked example). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0181' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: no plan reviewer question asks whether the checks cover every demand of the phase row (PLAN_REVIEW_BRIEF.md unchanged since 2088336, still Eight questions). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0182' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: the instructions of a phase prompt outside its snapshot are re-measured only by prose (wrapper lines 6744 and 2618 handle the prompt path only). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0190' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: no skill says which reply a harness takes as approval of an outward act (flat auto mode 0, reply form 0). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0202' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: nothing has checked what the history clean-up removed that taught, or weighed the skills against their readers (keel-orchestrator SKILL.md 1264 lines, 4056 over 10 skills). Stays in W100, as W97.1 placed it.'
judge-signal -Id 'S0205' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: five shell writes into plugins/ (sed -ibak, sed -Ei, sed --in-place, sudo patch, git -C . checkout) pass the plugins gate with exit 0; control sed -i exits 2. Fixed in W102.'
judge-signal -Id 'S0206' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: the section 6 pattern at scripts/check-suite-docs.ps1 line 1279 reads Repos,a,list as parameters for a one-line param block followed by a column-0 parenthesis; the multi-line control reads Repos. Fixed in W102.'
judge-signal -Id 'S0207' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: VERIFIER_BRIEF.md says the shared phase folder is committed and nothing about what a committed report may quote (user folder, private, redact: no match). Fixed in W100, as template text.'
judge-signal -Id 'S0208' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: the wrapper has no DateKind and no PowerShell edition check, and ConvertTo-SpStamp is still at line 915; not re-probed under pwsh. Fixed in W102.'
judge-signal -Id 'S0209' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: the plan review brief asks nothing about unmeasured claims inside options (option: no match); the decision brief slot the issue suggests first already exists. Fixed in W100.'
judge-signal -Id 'S0211' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: wrapper line 10323 says the issue is still OPEN on GitHub from the branch without -CloseIssue, reading nothing from GitHub. Fixed in W102.'
judge-signal -Id 'S0212' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: PSModuleAnalysisCachePath is in no file under plugins or scripts, and 10 suites assign USERPROFILE (the issue said 9). Fixed in W102.'
judge-signal -Id 'S0213' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Live at 016ae64: revise-phase -Repos has no none form (wrapper lines 7890 to 7894; the help offers none only for -Needs). Fixed in W102.'
judge-signal -Id 'S0214' -As 'CONFIRMED' -Phase 'W101.1' -Detail 'Accepted as epic E4, keel has a local web dashboard, whose planning workstream W103 investigates first, as the issue asks; issue 40 (S0210) is re-filed into this one.'
```

**Step 4 - the one resolution (D4), closing issue 40:**

```
resolve-signal -Id 'S0210' -As 'REFILED' -Into 'S0214' -Detail 'Re-filed into S0214: issue 48 carries the same request, a local web dashboard for keel projects, in full, with its design, its unbuilt items and its lessons. The request is accepted as epic E4, keel has a local web dashboard, whose first planning workstream, W103, investigates it. It is tracked on issue 48 from here.' -CloseIssue
```
