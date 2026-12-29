This file holds why each rule of this skill stands at the rung it does: the failure that earned it, told
so that a reader can recognise the mistake when it comes in another form, and what would move the rule
up. No session reads it while a phase runs. A session that proposes to change one of these rules reads
that rule's entry here first, and a close-out reads it when it judges whether a rule earned its place.

## Step 1 — ground before you plan

**A signal's filed text is re-measured, and so is a claim the spec writes first.**
*Both obligations come from one spec, whose §1 carried two false claims about an earlier phase that
arrived by different routes. One appeared nowhere in the signal it was planned from - the spec wrote
it first - and the phase's preserved verify reports contradicted it. The other was in the signal
verbatim and was carried across unchecked: the signal was wrong about its own subject. Both survived
to close-out, where a step that exists for other reasons corrected them, and that step would not
have run at all had the workstream been express.*

**Why the enact preview is the wrong place to find this out.** By then the judgement document is
written, independently verified and expensive to change, and the session holding it has just spent
several rounds establishing that it is right — which is the worst possible moment to hear the one
thing no instrument in the phase could have measured. *In one judging phase, four signals were put to
the operator for the first time at the enact preview, after the judgement document was written and
verified, and two of the four verdicts were overturned there, on evidence no instrument in that phase
could have reached.*

### Checks that can fail

One entry for each rule that has one, under the rule's opening words.

**A check decided by a text search must match text that cannot be there unless the deliverable is.**
*A check once asserted that a three-part convention existed and decided it by a keyword grep - zero
at HEAD, one in the tree. The single hit was a word inside the new section's own rationale
paragraph, so the check would have passed identically had none of the three obligations it claimed
to verify ever been written.*

**A check whose evidence the `enact` gate produces cannot be decided at `verify`.**
*A check once asserted that a signal was no longer OPEN and that a GitHub issue was closed, both
outcomes of the enact gate, and the fresh verifier returned INCONCLUSIVE for structural reasons with
nothing wrong with the work. That is the cost: the verify verdict stops discriminating, because a
clean phase and a genuinely uncertain one come back with the same word.*

**A control must exercise the same pattern as the claim it supports.**
*A suite's comparison mode once scored two byte-identical copies of the code under test as different
- 0 failures against 1 - so the control meant to prove the suite detects a change passed a change of
nothing at all. Its paired check, demanding the opposite verdict from the same command, is what
stopped the first being satisfiable by deleting the mode.*

**A check asserting a literal is run against the drafted deliverable text, whitespace-flattened.**
*A check once obeyed the text-search rule exactly - it chose a token that could not exist
unless the deliverable did - and still could never pass: it demanded one form of a verb where the
prose in the same plan document used another, wrapped across a line break. Neither the word nor the
break was visible to the session that wrote both, because the `plan` gate reviews the check list and
the deliverable text as separate objects. It cost a full fresh-verifier round trip and one of the
phase's few permitted iterations.*

**A check must state the procedure that decides it.**
*A check once forbade "a new state field" but decided it by diffing the `param()` block and the
skill inventory, structurally blind to a new `keel.json` key - the exact question that phase had to
adjudicate; the fresh verifier stated the check as written would have returned PASS even had that
key been the violation. Every instance of this in that workstream was found by the verifier and none
by the drafting session. The hazard half: another check required temporarily editing the file that
held the change under verification, where the ordinary `git checkout --` revert would have destroyed
it.*

**A check's assertion describes the state the fix produces, never the mechanism the fix removes.**
*A check once demanded that a `-Detail` value containing embedded double quotes "reaches `gh` as one
intact argument", where the fix's entire point was that the value stops travelling as an argument
and travels in an `--input` file instead. It was made decidable only by a clarifying note added to
the verifier's brief, which the verifier flagged unprompted as load-bearing rather than decorative.*

**Two checks in one phase must be satisfiable together.**
*One check once required a template at `HEAD` to be refused by a new contract, while another
required every existing verify report across three projects to keep conforming. The template used
the same shape as the reports, so the only rule that refused the template refused some of the
delivered reports too. A decision dropped the first check's limb mid-phase, after the check list had
already been approved.*

**A completeness check over a population defined by a judgement is written closed-world.**
*A check once asked for every site instructing a reader how to treat a recorded decision and failed
all its verify rounds. The re-plan wrote a tighter definition and kept the shape, and failed all its
rounds too. Both phases were abandoned at the cap. The closed-world version - every site in a given
list answered with a block to ship or a no-change reason - passed.*

**A check whose scope spans more than one file is run against each of them.**
*A check once ran a keyword search across `plugins/` and required 0 hits at `HEAD` and more than 0
in the working tree. The change was about three files, a skill and two brief templates, and the line
it added to the templates matched none of the check's alternations. The verifier measured hits only
in the skill and 0 at `HEAD` - exactly the result the check demanded - and noted that the check
would have passed on a change that left both templates untouched. One number for `plugins/` could
not show that two of the three files returned zero.*

**When a phase ships prose that asserts facts about the change, one check covers those assertions.**
*One phase ran fresh-verifier rounds until its cap. Every round passed every check, and every round
still found a factual defect in the prose that phase shipped - a different one each time, from a
misattributed citation to one quantity given as two different numbers. Each round before the last
consumed an iteration, so the entire cap was spent on findings no check produced, and what the last
round found could not be re-verified at all: with the cap gone it was surfaced to the operator
rather than fixed and re-run. The prose in question there was a changelog entry; in a project that
ships no releases it is whatever that phase hands over, which is why the rule names the
kind of text and not the file.*

**A check over a document's factual claims is scoped by the class of claim it covers.**
*A check once required every sentence a document quoted as shipped text to match the committed file,
and was implemented over spans the author wrapped in markers. It was recorded PASS in every one of
that phase's verify rounds - the last matching every marked span, with its controls returning zero -
while the document was wrong in all of them. Every defect was found by a fresh reader and none by
any check row, and one of them sat INSIDE a marked span, escaping because the hand-maintained list
beside the document had been trimmed to a form that did match.*

### The check set covers what the row demands

*One phase's row demanded an enumeration and a set of design answers, and was given five checks, one
of which was a constraint on how the phase worked rather than on what it produced. Several of the
demanded answers were covered by nothing, and a record omitting them would have passed every
numbered check while handing the implementing phase a foundation wrong in exactly the places its own
guard and its whole test suite were then built on. Found by that phase's fresh plan reviewer, and by
no check.*

## Step 6 — the next phase's prompt, and only that one

**Why one.** In one measured workstream six prompts were written at planning time; after exactly
**one** phase delivered, **five** of the six had been rewritten or abandoned and two more added. The single prompt that was never touched survived because it had already been consumed before
anything could invalidate it. A brief written before its inputs exist necessarily asserts things
about artifacts that do not yet exist.
