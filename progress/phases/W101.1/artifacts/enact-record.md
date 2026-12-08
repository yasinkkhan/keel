# W101.1 - enact record

Reversible: none - a resolution ends a signal once, issue 40 is closed in public, and no verb removes an adopted record.
Observable: yes - the store, `gh issue view 40 -R yasinkkhan/keel --json state,comments`, `tree` and `order`.

Approved at the human gate 2026-12-08T08:08:39-05:00 ("proceed with recommendation"). Run 2026-12-08
from the project folder, each as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1 <verb> ...`, in D9's order. Every
command exited 0, and every id the wrapper assigned equalled the one previewed.

## The approved commands, as run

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

## What each step printed

- Step 1: "Adopted issue #39 as S0209 (friction) ...", #40 as S0210 (gap), #41 as S0211 (wrong-doc),
  #42 as S0212 (gap), #43 as S0213 (gap), #48 as S0214 (gap); each "The issue is OPEN on
  yasinkkhan/keel."; 6 x EXIT=0.
- Step 2: "Added workstream W102 -> G2,G3, order #5." with "Added its planning phase W102.0";
  "Added epic E4 under 'root'."; "Added planning workstream W103, order #6."; "Added phase W103.1
  (actor: agent, order: 1, ..., kind: plan)."; "Placed W102 at #2, after W101."; "Placed E4's
  workstream(s) W103 at #3, after W102."; `order`: #1 W101, #2 W102, #3 W103, #4 W94, #5 W95, #6 W100.
- Step 3: 18 x "Signal S<nnnn> judged CONFIRMED by W101.1. It STAYS OPEN: ...", 18 x EXIT=0.
- Step 4: "Signal S0210 -> REFILED into S0214: ..."; "Destination visibility: public
  (yasinkkhan/keel)."; "Closed issue #40 on yasinkkhan/keel."; EXIT=0.

## The published text compared with the approved text

`gh issue view 40 -R yasinkkhan/keel --json state,comments`: state CLOSED, 1 comment, reading
"Resolved as REFILED into S0214 (https://github.com/yasinkkhan/keel/issues/48): " followed by the
approved `-Detail`. A Python test of the approved text as a substring of the comment body printed
`True`: the published text equals the approved text after the wrapper's prefix.

## Read back after the acts

A Python read of the 19 records (scratch `postcheck.py`, 19 records read): the 18 judged ones OPEN,
last judgement CONFIRMED, phase W101.1, no reviewOn, detail naming the work their row names; S0210
REFILED, refiledInto S0214, issueClosedAt 2026-12-08T08:11:34-05:00. The six adopted records each hold
their issue with an issueUrl on `yasinkkhan/keel`, the kind, origin id, machine, project and phase of
their issue, and each issue number is held once on that repo. `tree`: W102 (G2,G3) holding W102.0;
E4 (G1,G7) holding planning workstream W103, which holds W103.1, kind plan.
