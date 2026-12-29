<!--
SPEC TEMPLATE - fill and write to <project>/plan/workstreams/W{{N}}_name.md
Section numbering and order are fixed. Delete each comment as you fill its section.
-->

# W{{N}} — {{Title}}

**Status: PLANNED — no phase delivered yet.** · **Created:** {{YYYY-MM-DD}} · **Last updated:** {{YYYY-MM-DD}}

**Parent:** {{E<n>, or "project root"}}
**Goals:** {{G1, G2}}
**Repos:** {{repos/<name>, or "none - this workstream produces no code"}}
**Source:** {{tracker card, epic ledger row, or the conversation that started it}}
**Related:** {{W<n> — one line on how}}

<!-- keel:phases {{W4.1,W4.2,W4.3}} run={{W4.2,W4.1,W4.3}} -->
<!--
   Keep this line: it is machine-read. `phases` lists every declared phase except the planning phase
   `W<n>.0`; `run` is the order they run in, which must agree with the -RunOrder values in state.
-->

---

## 1. The finding

<!--
What is wrong or wanted, measured and dated, for a reader who was not in the planning session. List
each premise under **Measured**, one item each, with the command it ran or the file it read and what
that printed (check C1 of FIXED_CHECKS_PLAN.md reads that list); an absence carries its control.
-->

**Measured {{YYYY-MM-DD}}:**

**Not read:**

## 2. Scope decision — what this workstream does not repair

<!--
The boundary, argued: point excluded work at a tracker card, a later workstream, or "not doing". An
exclusion the operator could plausibly want is put to them before it is written here, and says who
decided it ("An earlier decision is a tradeoff to show, not a rule to enforce" in
keel-orchestrator/SKILL.md). Anything you decided NOT to verify goes here too.
-->

## 3. Decisions

<!--
D1..Dn. Amendments are APPENDED AS NEW DATED ROWS, never edits; only the human may change a decision.
Open each Reasoning cell with one of two labels: **Decided by the operator** (they chose it on this
specific point - in their own words, or by approving text put to them on that point; say which, and
date it) or **Proposed by the planning session** (approved with the spec as a whole). See "An earlier
decision is a tradeoff to show, not a rule to enforce" in keel-orchestrator/SKILL.md.
-->

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | {{YYYY-MM-DD}} | {{decision}} | {{Decided by the operator / Proposed by the planning session}} {{why, including what was rejected and on what evidence}} |

## 4. Phase table

<!--
Each phase independently deliverable. ACTOR decides what evidence its checks accept; ANSWER LANDS
names the file or record its output is written to, which its checks are written against; ENACT says
whether it ends in an irreversible outward act. Mark delivered phases as they land.
-->

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W{{N}}.1** | {{scope}} | {{agent/self/external}} | {{repos/x, or —}} | {{date or —}} | {{the file or record this phase's output is written to}} | {{what irreversible thing happens, or "none"}} |
| **W{{N}}.2** | {{scope}} | {{...}} | {{...}} | {{...}} | {{...}} | {{...}} |

**Run order: {{W4.2, W4.1, W4.3 — and why}}.**

<!-- Say WHY when it is not numeric order. -->

## 5. Phases in detail

### Phase W{{N}}.{{p}} — {{short name}}

{{What happens and why. Name files by symbol, heading or unique string, never by line number (charter P8).}}

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | {{one thing this phase's row demands the phase produce}} | W{{N}}.{{p}}-C1 |
| R2 | {{...}} | **uncovered** — {{why that is acceptable}} |

<!-- Filled as "The check set covers what the row demands" in keel-plan-workstream/SKILL.md says. -->

**Actor:** {{agent / self / external}}{{ — and if external, who}}

**Checks — each must be able to fail:**

- **W{{N}}.{{p}}-C1** — {{a falsifiable assertion, with the observable that decides it. If it proves
  an absence, name the positive control.
  Run that control and write what it printed, or write `unmeasured` beside it — see "A control
  varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`.
  If a human must run it, say so HERE rather than at verify
  time. If it was written from a recorded Decision, goal or scope exclusion, name it, as
  `(from D3)`, so an amendment to that decision finds the checks it carries.}}
- **W{{N}}.{{p}}-C2** — {{...}}

<!--
A check whose evidence only the enact act can produce stays in the list, declared `post-enact` with
the reason inline; it is recorded INCONCLUSIVE at verify, never PASS, and the delivery record answers it:

- **W{{N}}.{{p}}-C2** — {{the assertion}} `post-enact`: {{why its evidence cannot exist until the act
  has happened}}
-->

**Repos:** {{repos/<name>, or —}}
**Due:** {{date, or — . Only if the date is real; an invented one trains you to ignore OVERDUE.}}
**Enact:** {{what irreversible outward act ends this phase, or "none".}}
  **Reversible:** {{none / partial / full}} · **Observable:** {{yes / no — and if no, what would make it observable}}
**Waiting risk:** {{who could block this and for how long, or "none"}}
**Risk:** {{low / medium / high — and what specifically could go wrong}}
**Out of scope for this phase:** {{what a reader might reasonably assume is included and is not}}

<!--
When the phase ships, add one line below naming its delivery record's path. Do not rewrite the plan
above it.

#### Delivered {{YYYY-MM-DD}} — {{one line}}

Delivery record: `{{the path of the phase's delivery-record.md}}`
-->

## 6. Out of scope

<!-- Whole-workstream exclusions, each with where it went instead and who decided it; one the operator
could plausibly want is put to them first. -->

## 7. Open questions

<!--
Unresolved at planning time. Strike through and date them as they are answered, rather than
deleting - a struck question records that it was considered.
-->

## 8. Process lessons

<!--
Usually empty at planning time; filled during the work and at close-out. Lessons about HOW the work
went, not what it produced. A lesson with no citable moment from THIS workstream does not belong
here (charter P16).
-->

## 9. Was it worth it

<!--
Empty at planning time. Written ONCE at close-out, by keel-close-workstream Step 9: did this achieve
what it was for, judged against the charter's "How the benefit is recognised" (NO is an acceptable
answer), and is the declared order still right. No estimate, no score, no number.
-->
