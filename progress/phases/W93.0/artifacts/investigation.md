# W93.0 investigation - what the plan needs that grounding did not settle

## 1. How a re-filed signal's old record ends (put to the operator)

Grounding measured that `resolve-signal -As` takes only PROMOTED, REJECTED or UNREPRODUCIBLE, and that
the wrapper has no re-file or supersede route. E3 D4 requires live signals to be re-filed in new words,
so every live signal would leave an old record that none of the three verdicts describes truly.

Put to the operator 2026-12-02 as a plain-text question with three options: A, add a re-filed verdict
to keel first, in a phase of its own, released; B, close re-filed records as REJECTED with a note; C,
leave them open locally and close their old issues by hand. **Answer: A**, "proceed with
recommendation", 2026-12-02. This becomes W93 spec D1 and phase W93.1.

## 2. Where a re-filing is pushed before the destination moves

`signals-push` with no `-Id` sends every unpushed open signal on the machine (orchestrator skill,
"Push the one you meant"), and two pending items exist today: S0173, never pushed, and one sighting
on S0166 with no `commentUrl` (grounding). Both carry the old words. If the machine's destination
moved to the public repo before they were resolved, one unscoped push would send old text there.
`signals-push -Repo owner/name` overrides the destination for one call (wrapper help text, read in
grounding's verb list: "-Repo owner/name overrides for one call"). Conclusion: the judging phases push
each re-filing with `-Id <new id> -Repo yasinkkhan/keel`, and the destination moves to the public repo
(E3 D5) only at the last phase's enact step, after S0173 and S0166 are resolved. Logged as an
auto-resolved question.

## 3. Whether a fake gh exists to test a closing comment

`grep -l CloseIssue scripts/test-*.ps1` prints `scripts/test-outward-guard.ps1` and
`scripts/test-signal-judgement.ps1`; the latter's header describes groups that run "with its OWN fake
gh", one "which reads bodies from standard input", and writes a `gh.cmd` into a scratch folder. So a
check on the comment a re-filed close sends is runnable against a fake gh, as existing checks are.

## 4. How the 30 split into phases

30 judgements, each with a re-measurement, an operator question where a premise is refuted, a
new-words draft for each live one and an outward act per signal, are too many for one verify loop
under the iteration cap. Split by id into two batches of 15 (S0076 to S0138; S0139 to S0173), each
judged and enacted in its own phase, with the batch that holds S0166 and S0173 last, so the
destination switch follows their resolution.

## 5. Whether keel's own name may appear in a published report

`signals-name` shows project `keel` reported as `proj-b2d2d609`. Allowing the name is the operator's
decision, never a session's (orchestrator skill). It does not change the shape of the plan, so it is
recorded as an open question in the spec, put to the operator at W93.2's human gate before the first
re-filing is pushed.

Positive control: the grep for `supersed|refile|re-file` in grounding printed wrapper lines 2022,
4110 and 7510 (the words "supersedes" and "superseded", none a signal route), so the instrument finds
the word where it exists; the grep for `CloseIssue` in
section 3 printed the two suites, and `grep -n gh.cmd` over `scripts/test-signal-judgement.ps1` printed
lines 1151, 1575 and 2401 (repaired after verify round 2, which found "line 1151" alone), so the fake gh claim rests on a line read, not on the header alone.
