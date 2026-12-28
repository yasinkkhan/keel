Read when a decision is amended, a check is measured wrong, or planning would rule an option out.

## An earlier decision is a tradeoff to show, not a rule to enforce

**Changing one is a short dated amendment, and it carries its checks.** When the operator amends a
recorded decision during a phase, the session appends a dated row to the document that holds it -
spec, charter or epic - labelled as theirs and naming the row it amends; the old row stays as the
record of why the work went the way it did. **In the same answer**, it names every check in the phase
whose wording depended on the old decision and gives each one's amended text, and the operator
approves those with the amendment, before the next verify round. A check written from a recorded
decision names it where the check is written, which is how the amendment finds them. A check left
enforcing a decision the operator has just changed fails the phase for the wrong reason. This is not
rewriting a check after seeing its result: the trigger is the operator's amendment, and it is dated
and attributed. The amended check text goes
where the checks live, whichever document holds the decision: a dated row appended to the spec's
Decisions, by check id and naming the decision row it follows from, or, in an express workstream, a
dated note beside the check in `plan.md`. The phase table and section 5 are not rewritten, and from
then on the amended text is the one a verifier is given. The spec stays the authority over the phase
prompt, as always.

**This is not re-planning, and it is not amend mode.** One decision amended inside a running phase is
appended by the running session, which then carries on. "Step 3.5" in `SKILL.md` and `keel-plan-workstream`'s
amend mode are for reshaping the remaining phases, in a session of their own. Where an amendment does
reshape them, the phase finishes, its delivery record says so under `Remaining phases`, and the
re-plan happens there.

**A check or control measured wrong, with no decision behind it, keeps its text and gains a line.**
Where a phase measures a check or control declared in spec section 5 to be wrong as a matter of fact -
a control that cannot discriminate, a check that should have been declared `post-enact` - the running
session appends a dated `SUPERSEDED` line directly beneath its declaration, naming why and where the
working replacement is. Nothing else in the declaration changes: the wrong text stays as the record,
which is why this does not break "The phase table and section 5 are not rewritten" above, and a
later reader meets the correction where they meet the error. In an express workstream the line goes beneath the check in
`plan.md`. A fact needs no approval from the operator, because it is measured and not chosen, but **a
check is not wrong because it failed**, so the next verifier is given the declaration, the line and
the replacement, runs the replacement and re-takes the measurement the line cites, and a line whose
measurement does not hold is a `FAIL`. The line is also shown to the operator at the `human` gate. A
check written from a recorded decision still takes the amendment route above.

**Planning asks before it rules out.** A planning session about to write a Decision row, a scope
exclusion or an `EXCLUDED` ledger row that removes an option the operator could plausibly want - a
cheaper, faster or do-it-yourself route, engaging or not engaging a paid third party, a decision
carried in from another project - puts it to them as a tradeoff first, and writes the row with their
answer and the label it earns. A default a skill tells the planner to apply before asking - against
a second project, for a third party as a phase - is a recommendation they hear, not an answer reached
for them. Where the charter already records their standing preference on the point, cite that row
instead of asking again. A preference they want every workstream to respect belongs in the charter's
Decisions, once - not in a new setting.
