# W97.0 grounding - planning W97, the open signals triaged

Brief: the handoff `plan/handoffs/p-3f0f-run-w97-0-plan-the-triage-of-keel-s-open-signals.md`
("re-measure the open set first, judge each against keel as it stands that day, and plan the live
ones into fixes; the planning phase decides whether that is one workstream or needs an epic"), and
W93 section 9, which names this triage as possibly the highest-value next thing.

Measured: 2026-12-03, keel at `803e831` (HEAD of `main`, `git log -1`), from the repo root:

- `keel-state.ps1 status` (exit 0): next is `W97.0 [plan]`, no brief line; W95 waits on W94; "29
  open signal(s) filed from this project and not yet triaged in keel; all pushed as GitHub issues".
  No STALE mark on the handoff, no version warning, no escalation, no unpushed commits reported.
- `keel-state.ps1 signals -Cluster` (exit 0): wrong-doc 1, gap 26, friction 2, all from project
  `keel`; "0 deprioritised signal(s) DUE for review; 0 unscheduled (no return date)".
- The signal store `~/.keel/signals/*.json`, read with a Python loop over every file (202 files),
  field `state`: PROMOTED 133, REFILED 29, OPEN 29, REJECTED 9, UNREPRODUCIBLE 2. The 29 OPEN are
  S0174 to S0202, every one project `keel`, phase W93.2 (S0174 to S0187) or W93.3 (S0188 to S0202),
  created 2026-12-03, each holding an issue, #9 to #37 in id order. Kinds: wrong-doc S0201; friction
  S0187, S0196; gap the other 26. (A first loop read the field `status`, which no record has, and
  printed every record as None: an instrument failure, caught because it disagreed with `status`'s
  29; the field list of S0175 named `state`.)
- Second instrument for the open set: `gh issue list -R yasinkkhan/keel --state open` printed 29
  numbers, 9 to 37, the same set as the 29 stored `issue` values; `--state all` counts 37.
- Every one of the 29 is a re-filing: the 29 REFILED records' `refiledInto` fields name exactly
  S0174 to S0202, one each (S0076 -> S0174 ... S0173 -> S0202). So every open signal was judged live
  by W93.2 (`record/W93/W93.2-judgement.md`, "Measured at: keel commit `bf42249`") or W93.3
  (`record/W93/W93.3-judgement.md`, "Measured at: keel commit `bfa5504`") on 2026-12-02 or
  2026-12-03.
- What changed in the product since those measurements: `git merge-base --is-ancestor 79f8f24
  bf42249` succeeds, so both judgements post-date the last plugin release (0.90.0). `git diff
  --no-renames --name-only bf42249 HEAD`, with the records paths (`progress/ plan/ record/
  reference/`) filtered out, prints one file, `.claude/rules/shell-and-measurement.md` (grep exit 0);
  the unfiltered list holds 105 files (the control that the diff lists files at all). The same for
  `bfa5504..HEAD`: the same one file. `git log --since=2026-12-01 -- plugins scripts` prints two
  commits, `79f8f24` (0.90.0) and `c2fd2dd` (pushes and GitHub suites), both before `bf42249`.
- Earlier triage, read from the predecessor (REFILED) records' `judgements`: 18 of the 29 (S0174 to
  S0191) had been DEPRIORITISED by earlier triage phases, with review dates 2026-12-07 for 7 (S0175,
  S0186, S0187, S0188, S0189, S0190, S0191), 2027-01-25 for 9 (S0174, S0176 to S0183) and 2027-02-22
  for 2 (S0184, S0185); the last judgement of each was at W61.1 (2026-10-25), W64.1 (2026-10-30) or
  W72.1 (2026-11-09). The other 11 (S0192 to S0202) were never judged. The 29 new records each hold
  0 judgements, which is why `signals -Cluster` reports 0 due and 0 unscheduled: the re-filing
  carried no review date across.
- `judge-signal` in the wrapper `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`,
  read: `-As` is CONFIRMED or DEPRIORITISED (`Assert-Enum`), `-Phase` required (97), `-ReviewOn`
  required for DEPRIORITISED (95); it prints "It STAYS OPEN" and "no issue is closed". The printed
  meanings: "CONFIRMED = judged real and still queued"; "DEPRIORITISED = judged real and consciously
  not scheduled".
- `tree`: W97 under the project root, goal G3, no needs, with only W97.0. Open beside it: W94 (E3,
  G5, G7) and W95 (E3, G4, G5, needs W93 and W94), each with only its planning phase, owned by Yasin
  Khan (p-3f0f). `order`: #1 W97, #2 W94, #3 W95. G1 and G6 are stored `[UNADDRESSED]`.
- `CHARTER.md` sections 1 to 4 and 6, read whole: scope boundary says a project files a signal and
  keel triages it here; decisions C1 to C5 bind nothing on triage.
- `keel-index.ps1` (exit 0): "INDEX.md is current (18 documents)".
- `git check-attr eol` on `progress/phases/W97.0/artifacts/grounding.md` and on a
  `plan/workstreams/W97_*.md` path: `lf` for both.

Not read:

- Whether each defect still stands at HEAD, signal by signal. That is the triage W97 plans, not its
  planning; what the plan needs is that the product files have not moved since W93's measurements,
  which the diff above settles.
- Each signal's full detail. Titles were read for all 29; details are W97's input.
- The frozen old records' triage documents (`record/W61.1-queue-triaged.md`,
  `record/W72.1-signal-triage.md`), which hold the earlier deferral arguments. Their verdicts and
  dates were read from the predecessor records instead; the arguments are evidence for the triage
  phase to re-take, not for this plan.
- Whether any published issue was commented on since filing: comments are never read back (the
  orchestrator says so), and nothing in this plan turns on it.
