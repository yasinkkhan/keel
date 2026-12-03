# Delivery record - W97.0 (planning W97, delivered 2026-12-03)

W97.0 planned W97, "The open signals triaged: each judged against keel today, the live ones fixed or
planned": the spec `plan/workstreams/W97_open-signals-triaged.md`, one phase W97.1 registered, and
its prompt `plan/prompts/W97.1-prompt.md`. The operator chose the workstream's shape at the
investigate gate (option A, spec D1) and approved the plan at the human gate on 2026-12-03 ("Approve,
proceed with recommendation").

Evidence: `act-log.md` (no repos declared; the spec is the deliverable), `verify-report.md` (round 1,
fresh verifier), `enact-record.md`.

| Check | Result | run-by | Evidence |
|---|---|---|---|
| W97.0-C1 | PASS | agent (fresh verifier) | every Measured item re-taken the same (verify-report.md) |
| W97.0-C2 | PASS | agent (fresh verifier) | one phase row, run order and `keel:phases` agree |
| W97.0-C3 | PASS | agent (fresh verifier) | W97.1-C1..C10 numbered, each with a form; C1 and C4 controls re-run |
| W97.0-C4 | PASS | agent (fresh verifier) | R1..R11 each covered; all ten checks cover a row |
| W97.0-C5 | PASS | agent (fresh verifier) | D1 operator-decided, D2..D10 planning-session labels |
| W97.0-C6 | PASS | agent (fresh verifier) | G3 exists; `goal-coverage`: "G3 CLAIMED by 2: W93, W97" |
| W97.0-C7 | PASS | agent (fresh verifier) | "The next runnable phase is W97.1." |
| W97.0-C8 | PASS, post-enact half INCONCLUSIVE at verify | agent | first half PASS at verify; post-enact half answered below |

**W97.0-C8, post-enact half:** after enact, `progress/phases/W97.1/phase.json` holds W97.1, actor
agent, runOrder 1, promptPath `plan/prompts/W97.1-prompt.md`, no repos, due or needs, and a scope
equal to the spec's section 4 cell (Python comparison True, 524 characters each). The spec's table
holds exactly W97.1 and so does the state: the rows equal the table both ways. PASS.

**The verify report's `Anything else I noticed`, answered** (none decided the verdict; none is
repaired in the spec, since a repair after verify needs another round and none changes what W97.1
does):

1. The "105 files unfiltered" in section 1 is the `bf42249` diff's count; the `bfa5504` diff lists
   95. Recorded here and stated correctly in the W97.1 prompt's "What is already true".
2. Credits to the operator in D5, D9 and section 5: the spec is a project record, not text published
   outside the project, so the rule on published text does not govern it, and who decided what is
   what the records exist to hold. "Who filed every one" means the operator's sessions filed them,
   through W93.2 and W93.3. No change.
3. "The last plugin release, 0.90.0" names the keel-workflow plugin version; the marketplace release
   carrying it was 0.98.0. Stated both ways in the W97.1 prompt.
4. R2's "with its reason" names no cell in W97.1-C1: the W97.1 prompt tells the phase to put the
   reason in the verdict cell, which C1 reads.
5. D3 says "at the triage commit" where the outline said "at HEAD", and D9 drops "(this phase's
   friction 1)": the spec's wording is the more exact; the check texts are identical. No change.

**Plan review:** one round, 7 findings, each answered in `plan.md` under "Plan review round 1,
answered". **Questions resolved without asking:** 3, shown at the human gate. **Dispatch writes:**
none recorded.

Docs impact: none

Remaining phases: unchanged
