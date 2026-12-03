# W97.0 investigation - the facts the plan needs

Measured 2026-12-03 at `803e831`, from the repo root.

## 1. The 29 open signals, grouped by the part of keel each names

Each signal's detail was read in full from the store (`~/.keel/signals/<id>.json`, field `detail`).
The grouping is by the file or text each detail names as the place of the defect; it is the filed
text's own claim, not a re-judgement of whether the defect stands (that is the triage W97 plans).

| Area | Signals | What the fix touches, by the filed text |
|---|---|---|
| A. Test suites and the validator | S0175, S0186, S0187, S0188, S0189, S0200 (6) | `scripts/test-plugins-gate.ps1`, `scripts/test-outward-guard.ps1`, `scripts/test-signal-judgement.ps1`, `scripts/check-suite-docs.ps1` section 13; each with a one-shape repair proposed |
| B. The plugins gate | S0184, S0185 (2) | `scripts/keel-plugins-gate.ps1` and the hook that runs it; how the charter read is counted |
| C. The wrapper, its hooks and its hand-offs | S0178, S0183, S0191, S0192, S0193, S0194, S0196, S0197, S0198, S0199 (10) | `keel-state.ps1` verbs (`resolve-signal` exit code, stamps, needs warning, verify binding, dispatch-close, worktree resolution, a concluded project), `scripts/keel-session-start.ps1`, `keel-index.ps1`, and the skills' prompt hand-off for a waiting phase; several need a plugin release |
| D. Rules for checks and controls | S0174, S0176, S0177, S0179, S0180, S0181, S0182 (7) | skill prose and templates in `keel-plan-workstream`, `keel-run-phase` and the briefs; three have no designed repair (S0174, S0182 say so; S0180 offers two) |
| E. Process, release and docs | S0190, S0195, S0201, S0202 (4) | the human-gate question (S0190), the version-bump rule in `check-suite-docs.ps1` and `CONTRIBUTING.md` (S0195), one CHANGELOG sentence (S0201), and an audit of what the history clean-up removed plus skill size (S0202, the largest single item) |

6 + 2 + 10 + 7 + 4 = 29, the open set of grounding.

Spot checks that each named surface exists at HEAD, by `grep -o -F <token> <file> | wc -l`:
`Write-SetComparison` in `scripts/test-plugins-gate.ps1` 3; `keel-gate-suite` there 3;
`cwd-relative` there 1; `UNCONTROLLED` in `scripts/test-outward-guard.ps1` 7; `keel-session-start`
in `scripts/test-signal-judgement.ps1` 7; `quotePath` in `scripts/check-suite-docs.ps1` 2;
`DESIGN-CHARTER` in `scripts/keel-plugins-gate.ps1` 25; `status` in `scripts/keel-session-start.ps1`
7; `NOT closed` in the wrapper 5; `dispatch-close` in the wrapper 7. S0202's two figures re-take
exactly: `wc -l` of `keel-orchestrator/SKILL.md` prints 1264, and `cat plugins/*/skills/*/SKILL.md |
wc -l` prints 4028.

Positive control: the same loop's last token, `NoSuchToken_zz9`, prints 0 in
`scripts/test-plugins-gate.ps1`, so the loop does not print a count for a token that is absent; and
for the one absence used below, `grep -o -i worktree` prints 0 over the wrapper, 0 over
`plugins/*/skills/*/SKILL.md` and 0 over `CLAUDE.md` and `.claude/rules/*.md`, while the same command
over the memory note `worktree-sessions-in-the-keel-repo.md`, which is about worktrees, prints 15.
So S0193's "no skill mentions worktrees" holds at HEAD.

## 2. Whether the triage must re-measure every defect from scratch

All 29 were judged live by W93.2 at `bf42249` or W93.3 at `bfa5504`, and the only non-records file
changed since either commit is `.claude/rules/shell-and-measurement.md` (grounding). A measurement
that W93 took of a file still byte-identical at HEAD is re-taken by showing the file unchanged
(`git diff --quiet <commit> HEAD -- <path>`, exit 0); one taken of the rules file, or of the store or
GitHub, is re-run. That keeps the obligation that material keel produced is re-measured before it
is acted on, at the cost of a diff per file rather than a fresh sweep per signal.

## 3. What earlier triage decided about these defects

From the predecessor records' `judgements` (grounding): 18 were DEPRIORITISED by earlier triage
phases, the last at W61.1 (2026-10-25), W64.1 (2026-10-30) or W72.1 (2026-11-09); 7 were due back
2026-12-07, 9 on 2027-01-25 and 2 on 2027-02-22. The 2027-01-25 group is mostly area D: one
judgement text reads "the family the 2027-01-25 batch (W61 D5) exists to read together". Those
dates are earlier decisions; the triage shows each beside its new verdict rather than either
enforcing or dropping it. The re-filing carried none of them to the new records, so `status` shows
no deferral today (friction 1 of this phase).

## 4. How the wrapper records a triage verdict

`judge-signal -As CONFIRMED|DEPRIORITISED -Phase <id> -Detail <text> [-ReviewOn <date>]` keeps the
signal OPEN and closes no issue; `-ReviewOn` is required for DEPRIORITISED. `resolve-signal` ends a
signal as PROMOTED, REJECTED, UNREPRODUCIBLE or REFILED, and with `-CloseIssue` comments on and closes
its public issue, which cannot be taken back.

## Questions resolved without asking

Logged with `open-question`: the open set and its two instruments; that no product file moved since
W93's judgements; the area of each signal by its filed text.

## Put to the operator

The shape of W97, put at this gate on 2026-12-03 as four options with the earlier deferral dates
shown: A, triage first, then one fix workstream per area the operator chooses, in the order they
pick (recommended); B, as A with the six test-script fixes done inside W97; C, one long workstream
with the fixes as later phases after a re-plan; D, triage only.

Answer, 2026-12-03 11:16 (the operator's words): "A, proceed with recommendation". Recorded as
spec D1.
