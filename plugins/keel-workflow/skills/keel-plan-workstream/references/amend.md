Read before amending a workstream in flight: the procedure of a re-plan phase.

## Amend mode

When a workstream in flight turns out to be shaped wrong, you are dispatched in amend mode. **This
is normal and expected** — a session opening phase N reviewing what N-1 produced and concluding the
rest is wrong is the review working.

- **Append** a dated Decision row saying what changed, why, and who decided it.
- **Revise** the phase table and the declared run order.
- **Never rewrite** a delivered phase's plan text or its delivery record. The plan as written is the
  record of what was intended, and the difference is the useful part.
- **A delivered phase cannot be revised** (exit 90). If delivered work needs redoing, that is a
  **new phase** whose scope says what it supersedes. A description that is simply wrong takes
  `revise-phase -Correction`, a dated note beside the frozen scope.
- **A goal the amendment rewords changes in both places in the same act:** its row in the project's
  `CHARTER.md` and `keel-state.ps1 revise-goal -Id G<n> -Text "<new wording>" -Detail "<why>"`,
  which keeps the wording it replaces on the goal. Never change one without the other.

**What you are amending against is the spec's own section 1, which is a dated planning snapshot** —
governed by **"Material keel produced is re-measured before you act on it"** in
`keel-orchestrator/SKILL.md`.

Commit the amended spec, its index rebuild and any prompt written once the operator approves the
amendment, and report the commit, under "Whether to ask, or to act and report — reversibility
decides" in `keel-orchestrator/SKILL.md`.

**Amend mode is the procedure of a re-plan phase** (kind `replan`). Its outline is that phase's
plan, read by a fresh reviewer; the amended spec is its implement step; its fixed checks are run by
a fresh verifier; the revised state rows are its enact step, made once the operator approves at its
human gate. The session ends at that phase's record gate. It does not then run the held phase.

One decision amended by the operator inside a running phase is not amend mode: the running session
appends that row and carries on - see "An earlier decision is a tradeoff to show, not a rule to
enforce" in `keel-orchestrator/SKILL.md`.

**Before you hand back, write the handoff** — see "Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md`.

### The judgement amend mode exists for

The ask is usually *"do it properly, no shortcuts, no tech debt — without over-engineering."* Both
halves are real. Be concrete about which this is:

- *"Phase 1 hard-coded the account mapping; extracting it now costs one phase and stops three
  future phases copying it"* — debt repayment.
- *"While we are here, let us make it generic over every bank format"* — over-engineering.

**Name the call and let the human correct it.** That is what the amended Decision row is for.
