# W101.1 - grounding

Taken 2026-12-08 at keel commit `016ae64` (`main`, clean, level with `origin/main` after a fetch).
"Wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`. Scratch is
`~/.keel/projects/keel/phases/W101.1/scratch/`.

Measured:

- `keel-state.ps1 status` (exit 0): next `W101.1`, brief `plan/prompts/W101.1-prompt.md`; "13 open
  signal(s) filed from this project and not yet triaged in keel; all pushed as GitHub issues"; W95
  waits on W94; the W101.0 handoff is marked STALE (written at revision 2026-12-07T21:56:01).
- `tree`, `order`, `goal-coverage` (each exit 0): order #1 W101, #2 W94 (E3), #3 W95 (E3, waits on
  W94), #4 W100 (root). W94, W95 and W100 each hold only their planning phase, planned. G1 and G6
  UNADDRESSED in both readings; the only epic is E3. The next free workstream number is W102 and the
  next free epic number E4 (highest held: W101, E3).
- A Python loop over `~/.keel/signals/*.json` on field `state`: 208 files; PROMOTED 154, REFILED 29,
  OPEN 13, REJECTED 10, UNREPRODUCIBLE 2; highest id S0208. The 13 OPEN, all project `keel`, with
  their issues on `yasinkkhan/keel`: S0174 #9, S0176 #11, S0177 #12, S0179 #14, S0180 #15, S0181 #16,
  S0182 #17, S0190 #25, S0202 #37 (all `gap`, each one judgement, CONFIRMED, phase W97.1, detail
  naming W100); S0205 #44 gap, S0206 #45 refusal, S0207 #46 gap, S0208 #47 gap (no judgement). The
  planning snapshot's figures all hold.
- `gh issue view <n> -R yasinkkhan/keel --json number,title,body,comments,state,createdAt` for 39,
  40, 41, 42, 43, 48, each exit 0, saved in scratch: all OPEN, 0 comments, machine `m-d023b52b`,
  project `proj-1daabc06`. Bold first lines and table kinds: #39 S0034 W3.27 friction; #40 S0035 W4.5
  gap; #41 S0033 W3.4 wrong-doc; #42 S0036 W6.2 gap; #43 S0037 W6.9 gap; #48 S0039 W10.2 gap.
- `git diff --no-renames --name-only 2088336 HEAD -- plugins scripts`: 17 files (unchanged from the
  planning snapshot). Marketplace 0.99.0; keel-workflow 0.91.0.
- The nine W100 signals re-taken (detail in `investigation.md`): every figure W97.1 recorded still
  holds at `016ae64`; two template paths (SPEC_TEMPLATE.md, PLAN_REVIEW_BRIEF.md) are unchanged since
  `2088336` (`git diff --quiet`, exit 0; control on `keel-run-phase/SKILL.md`, exit 1).
- The ten others re-taken (detail in `investigation.md`): S0205 five of five gate gaps still pass;
  S0206 regex still at line 1279 and still over-reads; S0207, S0208, #41, #42 and #43 each as filed,
  with #42's suite count now 10, not 9; #39's first suggested direction is already in
  `DECISION_BRIEF.md` (present since the import); #40/#48: no dashboard anywhere in the product.
- The two earlier rules the dashboard question must quote: `CHARTER.md` section 2, "the default
  answer to a new thing is no", added in `76ac9f7` (2026-12-01) and carried from the frozen charter,
  where it cites design charter P12 ("New plugin, new skill, new script, new state field, new node
  role: default REJECT"); `DESIGN-CHARTER.md` P25, "`gap` and `friction` wait for a second project or
  an argued exception". Neither carries a decided-by label. The frozen charter's row P8 (2026-11-10,
  decided by the operator) says "The shared progress files are designed so that a dashboard can be
  generated from them."

Not read:

- The other machine's own records for the six signals and the downstream copy's dashboard source:
  #48 says the source is not public; the issue text is what keel receives.
- Comments on the issues: each of the six has 0, and keel reads no comment back.
- Whether a fix for any live defect is small or large: the receiving work's planning measures that.
- The full design charter: this phase changes nothing under `plugins/`, and only P12 and P25 are
  cited, each read in full.
