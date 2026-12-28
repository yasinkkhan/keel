This file holds why each rule of this skill stands at the rung it does: the failure that earned it, told
so that a reader can recognise the mistake when it comes in another form, and what would move the rule
up. No session reads it while a phase runs. A session that proposes to change one of these rules reads
that rule's entry here first, and a close-out reads it when it judges whether a rule earned its place.

## Asking the human — the question must be answerable without keel's vocabulary

Keel is built to keep the **agent** oriented and assumes the human is oriented as a side effect.
They are not. Every identifier this system generates — `S0007`, `P25`, `D4`, `W4.2`, a gate name
like `enact`, `exit 90` — is jargon to the person being asked, and an answer to a question written
in it is not consent to anything in particular.

Charter P6 already requires an **exact** preview and says a preview that summarises is not a
preview. That constrains *fidelity*. It says nothing about *comprehension*, and the two are not the
same: a human can be shown the literal text of a terminal, irreversible act, say "yes", and say
afterwards that they had no idea what it meant. This section is the other half of P6.

**A question keel asks is frequently the last gate before something irreversible**, which is exactly
where a reader who does not follow it must be able to say so and get an answer — rather than having
to abandon the mechanism in order to ask. A menu makes the cheapest possible response a pick. Prose
makes it a sentence.

**Why the fifth obligation exists.** A `self` phase whose whole job was a human judgement over two
records the human had never read put its question with **all four** of the obligations above
satisfied: every identifier expanded on first mention, the stake in one sentence before the options,
irreversibility named in the option text, every unmeasured claim labelled *unmeasured* in the
option's own words. The operator replied that they did not understand it, and asked to be assumed
confused about what was currently happening. **Nothing was wrong with the wording.** The second
attempt supplied what the first had left out —
what the project is for, what the idea under test was, what the two prior phases did, and only then
what came back — and was answered in one round. **A perfect expansion does not survive this
defect**, which is exactly why obligations 1 to 4 cannot reach it: they govern the words, and what
was missing was the thing the words were about. It bites hardest on a `self` or `external` phase,
where by construction the human is being asked to act on records they did not produce — but it is
not scoped to those, because an `agent` phase's `human` gate is where an irreversible act gets
authorised and the operator did not watch that work either.

**Why the fourth obligation exists.** The human was once offered three ways for a project to keep
the old always-confirm behaviour. One was put to them
as a *"real, mechanical switch"* with *"the strongest guarantee"* of the three, and they chose it on
that basis. It was measured only afterwards, and the guarantee does not exist: `Test-Contract`
returns immediately for the `human` gate, which is artifact-free by design; `$GateOrder` is read in
exactly one place, a membership test on the gate name, so nothing requires a `human` verdict to exist
before `enact` is recorded; and `confirmEveryAct` appears nowhere in the wrapper at all. Nothing in
it can observe whether a confirmation happened, and an `APPROVED` it never saw is indistinguishable
from one it did. That `keel.json` key is prose-enforced exactly like a charter line, which is why
"Whether to ask, or to act and report — reversibility decides" below already says so in its own
words. Charter P6 constrains the **fidelity** of a preview to the act; it says nothing about the
truth of the reasoning offered alongside it, and obligations 1 to 3 govern only how a question is
rendered. **A false guarantee passes all three of them and still decides the answer.** That is the
gap this one closes, and it is why the obligation is not satisfied by writing the claim more clearly.

**What this does not change: the question still carries a recommendation.** The requirement below,
and in `keel-plan-project`, stands unaltered. The defect this repairs is comprehension, not
decisiveness — a convention that turned questions open-ended would trade one defect for another and
leave the human with more to read and less to go on.

**Where the recommendation goes, settled.** The recommended option is placed first among the options
and is marked where the eye lands, not merely positioned there — first-in-a-dense-block is not
findable. That is what the two sentences in this suite mean together: this section's
requirement that the recommended option be written ahead of the others, and section 6's closing
recommendation, describe the same shape from two ends and neither excludes the other.

**What this does not change.** It adds no sixth obligation and weakens none of the five; obligation
5's recap is carried into the shape above rather than displaced by it. It does not reintroduce a
control the operator answers by picking: the reply is still prose, the standing invitation to
question an option instead of selecting one is untouched, and a question that is beautifully laid
out and cannot be argued with is the failure this section was written for.

**Why this is prose and not an exit code, and what the next rung turned out to be.** Charter P13's
ladder is nudge -> skill prose -> wrapper exit code -> hook, and a rule climbs one rung only after
failing at its current one with the failure cited.

**The prose rung has failed once, and the rung above it is a template.** A phase put two planning
options to the operator in keel's own vocabulary, a role name and a hazard named only by a number in
a list the operator had not read, expanding none of it inside the question. The operator had to ask
for each to be explained. Both were answered in one round once expanded, so the cost was two
turns rather than a wrong decision, but it was a violation of obligation 1 above, and that is the
citation P13 requires. The rung taken is a **template a question is built from**, not a second
statement of the obligations to grade one against:

**Violations and reasons the section named:**

1. *Violation:* an option reading "Resolve S0007 as PROMOTED under P25".
2. *Violation:* a question whose first words are the first option, or whose header is a bare identifier.
3. *Violation:* "Close the issue and resolve the signal?" for a call that can never be made again.
- *Why:* a question once met all five obligations and was still unanswerable because its recap was too long; re-asked with its file names, version numbers, counts and process history taken out, it was answered in one round.
- *Why the first:* a question can meet all five obligations and still be unanswerable because it describes a file's columns in the abstract; one such question, re-asked with two of the operator's own rows worked through, was answered in one round.

**From `templates/DECISION_BRIEF.md`**, its eight comments, in order:

DECISION BRIEF TEMPLATE - fill this BEFORE rendering any question that reaches the operator.

WHAT IT IS. A shape a question is built from. It is NOT a checklist to grade a question against
afterwards: the five obligations already exist as prose, in the section "Asking the human
— the question must be answerable without keel's vocabulary" in keel-orchestrator/SKILL.md, and a
second statement of them here would duplicate a fact that already has a home. This file states no
obligation. It gives each one a slot, and section 6 is what the slots produce.

WHY IT EXISTS. Charter P13's ladder is nudge -> skill prose -> wrapper exit code -> hook, and a
rule climbs a rung only after failing at its current one with the failure cited. The four
obligations that existed when this file was written lived at rung two and were observed failing
there: a phase put two planning options to the operator in keel's own vocabulary, and the operator
had to ask twice for them in plain language. This is the rung above - still prose, but a shape
rather than a rule.

WHY THE SECTIONS ARE IN THIS ORDER, which is NOT the obligations' numbering. Obligation 2 says the
stake leads, so the stake is section 1. Obligation 1 is section 2 because the expansions have to
exist before the options can be written in them. Obligation 5 is section 3 for the same reason one
step further on: the recap has to be WRITTEN in those expansions, and it has to come before the
options it exists to make judgeable. Obligation 3 is section 4. Obligation 4 is a property of each
option, so it lives inside section 5 rather than in a section of its own - a separate "claims"
section would be a checklist, which is the one thing this file must not be. Do not "fix" the order.

WHY THIS FILE DOES NOT CARRY THE SUBAGENT PROHIBITION. Each of the three files in
keel-run-phase/templates/ forbids its reader to load or invoke a keel skill, because each becomes a
prompt handed to a fresh subagent. This one is filled by the orchestrator and read by the OPERATOR.
There is no subagent to prohibit anything, and the absence is deliberate rather than an omission -
said here because the filename carries the word "brief" and the three files that share it are all
subagent prompts.

NOTHING ENFORCES THIS FILE. No exit code reads it and no hook sees it. Under P13 the rung above
stays out of reach until this one is observed failing too.

Fill every {{...}} and delete these comments.

Obligation 2. The reader needs a frame to judge the options against; without one, correct options
are still unanswerable. Write the sentence itself, exactly as they will read it - not a topic, and
not a restatement of the title. It says what is different for them depending on which they pick.

A question whose first words are the first option has no frame. So does one whose header is a bare
identifier.

Obligation 1. Signal ids, charter principle numbers, decision ids, workstream and phase ids, gate
names, exit codes - every one of them is jargon to the person being asked, and an answer to a
question written in it is not consent to anything in particular.

The right-hand column is the text that ACTUALLY APPEARS in section 6. Not a gloss for you; the
replacement. Expansion belongs inside the question, never in a linked file and never earlier in the
conversation.

An identifier with no right-hand column does not appear in the question at all.

Obligation 5. They did not do this work and have usually not read the records the question rests on.
What is missing at that point is not a WORD - obligations 1 and 2 already handle words - it is the
frame the words are about. A question can satisfy every other section here and still be
unanswerable.

Three things, in plain language, in this order: what this project is FOR, what was being tried,
and what came back. Written in the expansions from section 2, which is why this section sits after
it. It goes BEFORE the options in section 6, never inside them.

Together the three slots are bounded by obligation 5, which says how long they may be and what they
leave out; read the bound there rather than here.

Why: a question once satisfied all four of the other obligations, and the operator replied that
they did not understand and asked to be assumed confused about what was currently happening. The
second attempt supplied exactly the three things below and was answered in one round.

Skip it only when the question rests on nothing they have not seen - a choice about the next hour's
work, made from a conversation they are in. If you are unsure whether they have read something, they
have not.

Two further lines follow the three, each answered or marked as not applying: the earlier decision
this question touches, and, for a question about what a table, column, figure or file will hold, a
worked instance. Both are covered by obligation 5; the earlier-decision
line is shaped by "An earlier decision is a tradeoff to show, not a rule to enforce" in
keel-orchestrator/SKILL.md.

Obligation 3. Irreversibility is named in the words they are choosing between, not only in a preview
attached to the question. "Close the issue and resolve the signal?" does not say that the call can
never be made again.

The two values below already exist - they are the answers collected at the enact gate before the
act (charter P21). Copy them; do not re-derive them, and do not soften them because the softer
answer is the one that avoids asking.

If nothing here is irreversible, say so and say how each option is undone. That is a real answer.

Obligation 4. A claim about what a mechanism does, what a setting enforces, or what a check would
catch is not part of the rendering - it is the REASON they pick that option, and it is the one part
of the question they cannot check for themselves. Run it, or write UNMEASURED in the option's own words.
An option honestly weakened is the correct outcome, and a claim you decline to check is not a
selling point you are entitled to keep.

This obligation carries its own cited failure: an option was once offered as a "real,
mechanical switch" with "the strongest guarantee" of three, chosen on that basis, and measured only
afterwards - the guarantee did not exist.

Two to four options. Each Claims entry carries either the command AND ITS ACTUAL OUTPUT, or the
single word UNMEASURED. Nothing in between.

The recommendation stays. keel-orchestrator/SKILL.md is explicit that the question still carries
one, and that a convention turning questions open-ended "would trade one defect for another and
leave the human with more to read and less to go on". It is a bold label inside this section rather
than a heading of its own, because it is a statement about the options.

The literal text put to the operator, built from 1 to 5 above. This is the artifact the five
sections exist to produce, and it is what makes this file a shape rather than a list.

Order: the stake sentence, then the recap from section 3, then irreversibility if section 4 named
any, then the options with their claims, then the recommendation. Every identifier appearing here
comes from section 2's right-hand column.

Then ask it - as plain text in your reply, the recommended option first, in the form the section
"Asking the human" in keel-orchestrator/SKILL.md defines.

Fill the shape below. It is this order rendered: the layout clause in that same section states the
contract, and the shape is what meeting it looks like rather than a second statement of it
(charter P10). The clause is where the marks and the blank lines are specified; read it there.

## An earlier decision is a tradeoff to show, not a rule to enforce

**The rung, and the failures behind it.** This is skill prose, charter P13's second rung, earned by
two failures in two projects. In one, a choice the operator made collided with an earlier charter
line and spec decision that the question put to them had not shown, and verify rounds kept failing
until the phase escalated at the cap. In the other, a planner's caution was written as a Decision
forbidding the cheaper route, and the operator overrode it repeatedly. Nothing mechanical can see
whether a question showed the decision it touched - that is text in
a conversation, which no tool call carries - so no exit code is proposed, as with `confirmEveryAct`.

**The cost, stated.** A plan that drifts from a decision by accident, which an implementer used to
conform back silently, now costs one short question. And this is one more standing obligation in the
longest skill in the suite. Every other site points here, and the reasoning for treating a decision
this way, with its cited failures, lives only here. A pointing site may carry one line of what
applies there, beside the pointer, and no more; the templates carry the label's wording and the
plan-review brief its own routing, because a form being filled and a subagent cannot follow a
pointer. A later change to this rule finds those lines by searching for this heading.

## Text that leaves the project names no one, and marks what the session proposed

**The rung.** This is skill prose, charter P13's second rung, and no exit code enforces it. Nothing
mechanical reads a draft, a proposals list or a preview, and the signal push's findings check
matches the entries of one machine's private-names list, its name and user folder paths, not
names or attributions in general.
What would move it up is a cited failure of this prose.

## Material keel produced is re-measured before you act on it

Keel measures what it sends out, and without this section it would measure nothing that comes back.
`keel-plan-workstream` Step 1 obliges a planner to re-measure the ask, a signal's filed text
included. `keel-run-phase` gate 1 obliges a phase to re-measure one named section of its own prompt.
Gate 2 obliges a dispatcher to run the controls it puts *into* a brief. Three obligations, two of
them inbound and both narrowly scoped — one to the ask a spec is planned from and the spec written
out of it, one to a single named section of a phase prompt — and everything else keel writes travels
forward unmeasured.

**The rung.** This is skill prose - charter P13's second rung, and the first that can express the
rule at all. Failures that arrived while this section was in a session's context are why
`VERIFIER_BRIEF.md`'s carried-forward slot is required rather than offered, filled on every brief,
with an absent slot something the verifier reports.

**Making the slot required is not a climb up the ladder.** A template shipped inside a skill and
pasted into a subagent prompt by that skill's own instructions **is** skill prose, so the requirement
is a strengthening within rung 2: a session that drops the slot is refused by nothing. What it changes
is who can see the omission - charter P5's fresh reader, the one party independent of the author, is
told the slot must be there. Describing that as a climb would advertise a guarantee it does not buy,
which is what the charter's own fourth question to a proposer - *does it add a rule enforced only by
prose?* - exists to surface. It does, and this paragraph says so out loud rather than smoothing it
over.

**Rung 3 stays declined, on two measurements.**
Nothing mechanical reads the brief: no script in keel names `VERIFIER_BRIEF` at all, against
seven references to `verify-report.md` in the one wrapper that does handle it. And the nearest
implementable form — an exit code requiring `verify-report.md` to name what it carried forward — is a
contract check added to a gate that already has recorded verdicts in every project, which P24 names
in its own *Violation looks like*. A `PreToolUse` block is declined because the act it would fire on
is *the absence of a field in text pasted into a subagent prompt*, which no tool call carries and no
hook can see. **What would move it up is a further failure from a phase whose session had this
section in context - and the rung it would move to is still not an exit code**, because neither
measurement above changes with one more failure.

**The cost, stated rather than smoothed over.** This is a fourth standing obligation inside the
longest skill in the suite. The mitigation is that it is stated here once and pointed at from the
gates where the material is actually read: every pointer cites this heading and not one of them
repeats the rule.

A report carries reasoning, judgement and a recommendation, and no command settles any of the three; a
rule demanding all of it be re-measured demands the impossible, and charter P13's **Why** says what
happens to a rule like that.

**Not quantities alone:** the failures behind this rule include wrong attributions, an altered quotation
and wrong identifiers, and a quantities-only version is blind to all of them.

The exposure is concentrated in the quantities attached to findings the author **accepts**, and is
lowest where the author argues back — so a rule read as *re-measure a reviewer's corrections* is obeyed
hardest exactly where it is least needed.

## A control varies the one thing that could make the claim wrong

**What this adds to what keel already had.** Charter P7 requires a positive control for every
absence claim, and the rule above it in `keel-plan-workstream/SKILL.md` governs what a control must
hold constant. Every rule keel had asks whether the pattern **matched**. None asked whether it could
have **missed** — and a control proving the search ran, or matching an instance of a form already
known about, satisfies P7 honestly while leaving the half that actually fails untested.

**Six failure shapes, one root, and they split across four gates in two skills.** The **form** is not
varied: a pattern matches one spelling while the target has another. The **instrument** is not
varied: an absence-of-access claim is controlled with the same tool against a different source, when
the only thing that could falsify it is a different tool against the same source. The **broken case**
is not varied: a control run once, in the author's own context, can be structurally unable to fail.
The **enumerating instrument** is not varied: a brief names the pattern that enumerates a surface and
the ground gate re-runs that same pattern, reproducing its blind spot exactly. Nothing is varied,
because the control is never run at all. The **set** is not derived: a fixed list of names is scored
against the source instead of the set being extracted from it, so a member nobody had already listed
cannot be found and the confident number that comes back is internally consistent. That last is one
step earlier than the enumerating-instrument shape and not a repeat of it: there an enumerating
pattern a brief named is re-run, where here nothing is enumerated at all, so no variation of
instrument could have helped.

**The evidence is the phase that designed this rule, which reproduced the defect four times while
doing so.** Its first two instruments shared no pattern, agreed exactly, and were both wrong —
because they shared a **file filter**. Corrected for population, three instruments agreed; a fresh
advisor told deliberately not to use them found four more files, one of which never uses the word
*control* at all and is the clearest statement of this defect in the repo. A quotation check then
returned zero against a quotation that was correct, because the sentence sits inside a comment block
and flattening left the markers standing inside the phrase. A fourth count was wrong because it
tested **fragments** of a quote rather than the sentence each row stated, and a fragment short
enough not to straddle a wrap reads clean while its sentence does not. All four produced agreeing,
internally consistent numbers. None raised anything.

**Where this is read.** It is stated here once and pointed at from the gates where a control is run
or a surface enumerated: every pointer cites this heading and not one of them repeats the rule.

**The rung.** This is skill prose - charter P13's second rung. Rule 4 answers a report from another
project, filed while rules 1 to 3 were in that session's context, carrying two failures a day apart.
**Rule 4 is a fourth rule at the same rung, not a climb**: the nearest implementable exit code would
have the wrapper judge whether a control discriminates, which means parsing prose it does not parse,
and adding a contract check to gates that already have recorded verdicts is what P24 names in its own
*Violation looks like*. **What would move it up is a failure that rule 4 itself did not prevent.**

**The cost, stated rather than smoothed over.** This is a fifth standing obligation inside the
longest skill in the suite. It is paid because the alternative is not less text but the same text
restated at every site that points here, which is the duplication P10 exists to prevent: restated
copies drift apart and then contradict each other.

## Whether to ask, or to act and report — reversibility decides

Keel already collects the two answers this needs, at the `enact` gate, **before** the act (P21):
`-Reversible none|partial|full` and `-Observable yes|no`. Written into the record and never read,
they would leave every outward act confirmed at the same weight - a `git commit` to the operator's
own repo gated exactly as hard as a signal resolution that can never be taken back. In one measured
session **half the confirmations decided nothing**, and the operator then asked for a commit and push
to go ahead without a preview. That is P13's own **Why** - ceremony routed around, and
it does not stop at the ceremony.

## Ending a session — write the handoff before you hand back

**Why.** Keel forces a fresh session at every one of these boundaries by design and supplies an
artifact at exactly one of them. At the rest the operator carries the context in their head, and a
hand-written note kept to fill the gap goes out of date with nothing to say so. Once the state names
planning, re-plans and close-outs, the boundaries the table still lists are the ones where it
cannot.

**This section is that order's only home**, and everywhere else points here for it. Two things may
still sit elsewhere, and neither is a second home: a skill may spell the steps out **for its own
case** — `keel-run-phase` does, at the `record` gate, in that gate's own nouns — and a repo's
working rules may pin **where the repair goes** without stating the rest of the sequence, which is
the one thing a reader of those rules needs. Both are *applying* this order, not declaring one, and
where any of them disagrees with this section, this section is right. What must not exist is a
second **full** statement of the sequence: two of them drift apart, and the order ends up
contradicting itself.
