This file holds why each rule of this skill stands at the rung it does: the failure that earned it, told
so that a reader can recognise the mistake when it comes in another form, and what would move the rule
up. No session reads it while a phase runs. A session that proposes to change one of these rules reads
that rule's entry here first, and a close-out reads it when it judges whether a rule earned its place.

## Gate 1 — ground

`Not read:` is not a formality. An inventory whose gaps are unstated reads as complete. Re-running
the pattern a prompt or a brief names reproduces its blind spot exactly, and hands back the
agreement as though it were corroboration.

## Gate 2 — investigate

"I searched and it's not there" without one is the single most common way this system has been
wrong.

### Then hand it to a fresh subagent — not to the operator

The plan is the one artifact in this pipeline that nothing independent reads. Dispatch a **fresh
subagent** that did not write `plan.md`, briefed from `templates/PLAN_REVIEW_BRIEF.md`, to read it
against the spec's checks and the phase prompt.

**It returns findings, not a verdict** — an issues list. It does not decide whether the plan
proceeds, and a review that returns a verdict is this gate's failure mode rather than its purpose:
the ratification would have moved to a subagent and nothing would have changed except who signs it.

### What still reaches the operator

What ends here is the ratification of a *technical plan*, not both approvals.

### Actor `agent`

That is the multi-repo trap: two of three repos get committed and the record cites a change that
does not exist in the third. It has its own remote, its own CI and its own conventions, and
something other than this project depends on it. A phase whose only evidence is that something
happened is the case the `record` gate then has nothing to point at. This route exists because
without it an agent phase in a repo-less project could not satisfy the gate at all — it is not a way
around the patch.

## Gate 5 — verify

**A fresh subagent that never saw the work being done** (charter P5). Brief from
`templates/VERIFIER_BRIEF.md`. The author's context is full of the reasoning that produced the
change, including the rationalisations; a verifier that inherits them inherits the blind spot.

**Never record such a check `PASS`.** Not on the strength of the declaration, not because the act is
planned, not conditionally on the enactment succeeding, and not because every other check passed.
The declaration says where the answer will come from; it never supplies the answer. A `PASS` here
tells the next reader the check was run when nothing was run, which turns a mechanism for honest
uncertainty into a mechanism for shipping unrun checks — the one failure this rule exists to
prevent. `INCONCLUSIVE` is the honest verdict and it is also the correct one.

## Gate 8 — record

**`none` is a valid answer and the expected one.** What is required is the *statement*, not an edit.
Most phases legitimately change no document, so a rule demanding an edit would refuse correct work
and train the author to fabricate a cosmetic one.

**`unchanged` is a valid answer and the expected one.** Most phases move nothing about the ones
after them, and under charter P16 a record saying so is complete work. What is required is the
*statement*, not a re-plan — a rule that demanded a change would manufacture churn, which is the
half of the manual loop this port deliberately left behind.

**A phase with nothing after it still owes the line, and writes `no phases remain`.** The last
phase of a workstream is the obvious case to exempt, and exempting it is how a line becomes
optional everywhere. `no phases remain` is an answer, not an exemption.

**Nothing refuses a missing answer, and that is deliberate.** Unlike `Docs impact`, this line is
checked by no exit code anywhere; it is owed by this rule alone. Charter P13's ladder starts a new
rule at prose and climbs only on a cited failure, and this one has never run. Write it anyway.

**No exit code guards this one either.** Nothing refuses a missing `post-enact` answer, at `record`
or anywhere else: the wrapper would have to read the project's spec to know which checks were
declared, a coupling it does not have. This rule is prose at one site, on the rung charter P13 starts
every new rule at. Write it anyway — the phase that finally has one is the wrong place to be asked
for the first time.

### Write the next phase's prompt — this is where later prompts come from

**Planning wrote exactly one prompt, and it was this phase's.** Every later phase's prompt is written
here, now, by the session that has just seen what this phase actually found — that is the whole of
the just-in-time flow, and skipping it leaves the next session with nothing to read.

**Registration is not bookkeeping.** `status` prints a `brief:` line at exactly one boundary — the
next phase is named **and** it carries a `promptPath` — so a prompt written and never registered is
a prompt the next session is not told about, and the boundary silently becomes one that owes a
handoff instead.

### Then render the whole shape

They did not watch the work, so a summary of what changed gives them nothing to hang it on. The two
can drift apart, and do. Two authorities disagreeing is itself the finding (charter P10, one
authority per fact), and the stale side is usually the stored label — which is exactly why quietly
preferring it would be the wrong repair. Someone who does not know what `G3` or `W7.2` stands for
must still be able to read it. A delta tells a reader who was already oriented what moved; this
render is for the reader who was not.

## Throughout — record friction as it happens

Seconds now; the entire evidence base for close-out later. Reconstructing it afterwards does not
work — the conversation will have compacted.
