# W101.0 grounding - planning W101, the open signals triaged again

Brief: the handoff `plan/handoffs/p-3f0f-run-w101-0-plan-w101-the-triage-of-keel-s-open-s.md`
(run W101.0: plan the triage of keel's open signals against keel 0.99.0, the way W97 triaged them;
the operator's stated priority of 2026-12-07 is the web dashboard request, which they want weighed
first, while the triage points out existing issues that make more sense to fix before it).

Measured: 2026-12-07 (local), keel at `05d2eaf` (HEAD of `main`, `git log --oneline -1`), from the
repo root:

- `keel-state.ps1 status` (exit 0): next `W101.0 [plan]`, no brief line; W95 waits on W94; the
  handoff named, not marked STALE; "13 open signal(s) filed from this project and not yet triaged in
  keel; all pushed as GitHub issues". No version warning, escalation or unpushed-commit line.
- `keel-state.ps1 signals -Cluster` (exit 0): refusal 1, gap 12, all from project `keel`; "0
  deprioritised signal(s) DUE for review; 0 unscheduled (no return date)".
- The signal store, a Python loop over `~/.keel/signals/*.json` (208 files) on field `state`:
  PROMOTED 154, REFILED 29, OPEN 13, REJECTED 10, UNREPRODUCIBLE 2. The 13 OPEN, all project `keel`:
  S0174 (#9), S0176 (#11), S0177 (#12), S0179 (#14), S0180 (#15), S0181 (#16), S0182 (#17), S0190
  (#25), S0202 (#37), each with a last judgement CONFIRMED at W97.1 (the nine W100 holds); and S0205
  (#44, gap, phase W98.1), S0206 (#45, refusal, W98.1), S0207 (#46, gap, W99.1), S0208 (#47, gap,
  W99.4), each with no judgement.
- Second instrument for the open set, `gh issue list -R yasinkkhan/keel --state open --limit 100`:
  19 issues, #9, #11, #12, #14, #15, #16, #17, #25, #37, #39 to #48. The 13 stored issue numbers are
  among them; the other six, #39 to #43 and #48, are not in this store. **This departs from the
  handoff**, which counted 18 issues ending at #47: #48 was created 2026-12-08T02:54:11Z, two minutes
  before the handoff was written (02:56:32Z), and the handoff does not name it.
- The six issues not in this store, read with `gh issue view <n> --json ...` (0 comments each), all
  filed from one other machine, `m-d023b52b`, project code `proj-1daabc06` (a work copy of keel), at
  keel release 0.94.0 or 0.97.0:
  - #39, S0034 there, friction, phase W3.27: the "Asking the human" obligation 4 (measure a claim
    inside an option or label it unmeasured) failed three times in one workstream while loaded.
  - #40, S0035 there, gap, W4.5, filed 2026-12-03: "see a project's progress as a live diagram, and
    start its next session from it" - a read-only local page drawing a project as a block flow
    diagram; starting a session from a block left to explore.
  - #41, S0033 there, wrong-doc, W3.4: `resolve-signal` without `-CloseIssue` says the issue "is still
    OPEN on GitHub" without reading it.
  - #42, S0036 there, gap, W6.2: suites that move USERPROFILE set no `PSModuleAnalysisCachePath`.
  - #43, S0037 there, gap, W6.9: `revise-phase -Repos` cannot clear a phase's declared repos.
  - #48, S0039 there, gap, phase W10.2, filed 2026-12-07T21:52:24 (that machine's local time):
    "keel has no dashboard: a local web page for the plan, what needs you, and sessions started from
    it". It is the full brief for the same request as #40: the downstream copy's dashboard after
    eleven releases and two rounds of real use (server and security model, routes, menu and
    needs-attention list, tree and lanes views, side panel, story view, cost, sessions started and
    driven from the page, unbuilt items wanted in keel, questions keel must answer for itself, rules
    that held, lessons), and it asks for "a keel workstream whose first phase only investigates",
    then slices. So the dashboard request is two signals from one project, #40 and #48.
- Spot checks at HEAD that each non-W100 premise still stands (the triage re-takes each properly):
  `grep -n -i 'still OPEN on GitHub'` over the wrapper prints line 10323 (#41); no `-Repos <..|none>`
  help line, while `revise-phase -Needs <ids|none>` is at line 5769 (#43); `git grep -l
  PSModuleAnalysisCachePath` exit 1, no file, and `git grep -l -E '\$env:USERPROFILE\s*=' --
  'scripts/test-*.ps1' | wc -l` prints 10, where #42 said 9 (#42); `(?ms)^param\((.*?)^\)` at
  `scripts/check-suite-docs.ps1` line 1279 (S0206); `VERIFIER_BRIEF.md` flattened with `tr '\n' ' '`,
  `grep -oiE 'user +(folder|path)|private|redact|committed'` prints `committed` once and nothing
  else (S0207); `function ConvertTo-SpStamp` at wrapper line 915 and no `DateKind` (S0208). Control:
  `grep -c 'function Split-Csv'` over the wrapper prints 1.
- What moved since W97.1 judged the nine W100 signals (at `2088336`): `git diff --no-renames
  --name-only 2088336 HEAD -- plugins scripts` lists 17 files, among them
  `keel-close-workstream/SKILL.md`, `keel-plan-workstream/SKILL.md`, `keel-run-phase/SKILL.md` and
  the wrapper; so those nine are re-taken against the moved files, not shown unchanged.
- The release: `git tag --points-at 411f560` prints `v0.99.0` (2026-12-06); marketplace.json version
  0.99.0, keel-workflow 0.91.0, keel-project 0.4.10, keel-surfaces 0.4.0.
- `keel-state.ps1 signals-target` (exit 0): "Report destination: yasinkkhan/keel". The wrapper's help
  says `adopt-signal` brings an issue filed by another keel instance into this store so `signals`
  and `resolve-signal` work on it.
- `tree` and `goal-coverage` (exit 0 each): W101 at the project root, goal G3, holding only W101.0;
  open beside it W94 (E3, G5, G7, `#2`), W95 (E3, G4, G5, needs W93 and W94, `#3`) and W100 (root,
  G2, G3, `#4`), each holding only its planning phase, owned by Yasin Khan (p-3f0f). G1 and G6
  stored and computed UNADDRESSED, so the two readings agree. `order`: #1 W101, #2 W94, #3 W95, #4
  W100.
- `CHARTER.md` sections 1 to 4 and 6, read: section 2 says keel "grows by deepening what exists, and
  the default answer to a new thing is no"; decisions C1 to C5 say nothing about triage or a
  dashboard. `DESIGN-CHARTER.md` lines 638-639 (P25): "`gap` and `friction` wait for a second
  project or an argued exception".
- `grep -rli dashboard plan/ record/ reference/ CHARTER.md plugins/` prints only the W101.0 handoff:
  no plan, record or plugin mentions a dashboard. Control: `grep -rli worktree plan/` prints three
  files. **Correction, 2026-12-07 after plan review round 1:** that figure was read through `head -3`;
  re-run whole, the command prints seven files. `ls plugins/keel-surfaces/skills/`: `keel-documents`, `keel-tracker`.
- `keel-index.ps1` (exit 0): "INDEX.md is current (34 documents ...)". `git check-attr eol` on a
  path under `progress/phases/W101.0/artifacts/`, `plan/workstreams/` and `record/W101/`: `lf`.

Not read:

- Whether each of the 19 signals' defects stands at HEAD in full: that is the triage W101 plans. The
  spot checks above only show that no premise this plan rests on has visibly gone.
- The six other-machine issues' records on that machine: they are not on this one; `adopt-signal`
  brings each issue into this store, and the issue text is what keel receives.
- The downstream copy's dashboard source: #48 says it is not public, and the issue text is all a
  keel session can read.
- W94's, W95's and W100's handoffs in detail: only their place in the order and their goals matter
  to where W101's verdicts send work.
