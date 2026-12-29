# Reader A2 - answers

Each item ends with where it was read: the file, named from its skill's folder, and the heading it
stands under, quoted as written. Headings are quoted with the file's own punctuation.

## Part 1 - a session planning a workstream (a planning phase)

Files opened beyond the nine given: none. The occasion in this part is a planning phase, and no line
in the nine files sends a planning session to a further file on that occasion alone.
`keel-plan-workstream/SKILL.md` names `references/amend.md` and `references/meeting.md`, each for a
re-plan, which this part is not.

### Question 1 - What is re-measured before a spec is written?

From `keel-plan-workstream/SKILL.md`:

1. The skill refuses to plan without live re-measurement of every factual premise of the ask.
   (`keel-plan-workstream/SKILL.md`, before the first heading, the `description:` line)
2. Refuse to plan from the ask alone: re-measure every factual premise, now.
   (`keel-plan-workstream/SKILL.md`, "## Step 1 — ground before you plan")
3. Where the ask says a file is broken: open it. (same file, "## Step 1 — ground before you plan")
4. Where the ask says something is missing (the example is "the 2023 statements are missing"): look
   in the folder, and list a year you know is there, which is a positive control (charter P7).
   (same file, "## Step 1 — ground before you plan")
5. That control varies the source and holds the instrument, which is right for a claim about
   contents; for a claim about reachability the instrument must vary, see "A control varies the one
   thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`.
   (same file, "## Step 1 — ground before you plan")
6. Where the ask cites a figure from a document: re-derive it.
   (same file, "## Step 1 — ground before you plan")
7. Where the ask is a signal, its filed text is one of those documents: re-measure it against the
   thing it describes before you quote it, and record what you got.
   (same file, "## Step 1 — ground before you plan")
8. A signal can be wrong about its own subject. (same file, "## Step 1 — ground before you plan")
9. A factual claim about a primary source that you write first, one that was nobody's premise, is
   measured against that source before the spec is written, and recorded in section 1 as a premise
   would be. (same file, "## Step 1 — ground before you plan")
10. A prior phase's delivery record, and what the spec says of it, stand on the same footing as a
    signal's filed text: see "Material keel produced is re-measured before you act on it" in
    `keel-orchestrator/SKILL.md`. (same file, "## Step 1 — ground before you plan")
11. Write what you measured, and what you did not read, into section 1.
    (same file, "## Step 1 — ground before you plan")
12. A premise you could not check is recorded as unchecked, not dropped.
    (same file, "## Step 1 — ground before you plan")
13. When a re-measurement refutes the filed premise, ask the person who filed it, before the
    judgement document is written and not at the enact preview.
    (same file, "## Step 1 — ground before you plan")
14. A refutation is evidence about the words, not about the defect they were reaching for: the filer
    knows how often it happened, in which other project, and why it was worth filing.
    (same file, "## Step 1 — ground before you plan")
15. Every signal record names the project and the machine it was filed from.
    (same file, "## Step 1 — ground before you plan")
16. Put the refutation to the filer and record their answer in the verdict as evidence, beside the
    measurement, whether or not it moves the verdict.
    (same file, "## Step 1 — ground before you plan")
17. Where the filer is not reachable, say so in the verdict.
    (same file, "## Step 1 — ground before you plan")
18. Ask as "Asking the human — the question must be answerable without keel's vocabulary" in
    `keel-orchestrator/SKILL.md` says. (same file, "## Step 1 — ground before you plan")
19. If grounding contradicts the ask, stop and say so: that is worth more than a spec built on the
    original premise. (same file, "## Step 1 — ground before you plan")
20. Then look for work this needs: run `tree` and list the workstreams still open, those serving the
    same goal first. (same file, "## Step 1 — ground before you plan")
21. In a project that shares its progress, name whose the open workstreams are, by the `owner:` on
    their unfinished phases. (same file, "## Step 1 — ground before you plan")
22. Ask the operator whether the new work needs any of them delivered first: keel records a need
    someone declared and never guesses one. (same file, "## Step 1 — ground before you plan")
23. Each need goes on the first phase that needs it (`add-phase -Needs`, Step 5).
    (same file, "## Step 1 — ground before you plan")
24. A need that holds the whole workstream, its planning included, goes on the workstream
    (`revise-workstream -Needs`). (same file, "## Step 1 — ground before you plan")
25. A workstream that needs another's output can still be planned now, in outline: its first phase
    carries the need, and that phase's prompt is written after the needed work delivers, by the
    session that delivers it (`keel-run-phase` gate 8, "Write the next phase's prompt";
    `keel-close-workstream` Step 1). (same file, "## Step 1 — ground before you plan")
26. The workstream number is measured, not counted: run `keel-state.ps1 tree` and take the highest
    workstream number on disk + 1; numbers get skipped, so "count + 1" is wrong.
    (same file, "## Step 2 — number it")
27. Register the workstream before writing the spec, so the number in the filename is the real one:
    `keel-state.ps1 add-workstream -Id W<n> -Title "<title>" -Parent <E<n>|root> -Goals G1[,G2]`.
    (same file, "## Step 2 — number it")
28. In a project that has placed its workstreams the workstream is already registered, with its
    planning phase `W<n>.0`, before this skill runs as that phase's procedure; do not register it
    again. (same file, "## Step 2 — number it")
29. `-Goals` is mandatory (exit 98). (same file, "## Step 2 — number it")
30. If you cannot name a goal this serves, you have found something important: either the goal is
    missing from the charter, or this work should not be happening yet.
    (same file, "## Step 2 — number it")
31. Which of the two it is, is the operator's call, not yours: put it to them with what the charter's
    goals say and what this work would add, see "An earlier decision is a tradeoff to show, not a
    rule to enforce" in `keel-orchestrator/SKILL.md`. (same file, "## Step 2 — number it")
32. Must not plan without grounding: no spec ships whose section 1 is recalled rather than measured.
    (same file, "## Must not")

From the other files:

33. Before you act on a claim in any keel-produced report or document, re-take that claim from the
    thing it describes, over the population the source stated: a quantity, a quotation, an
    attribution or an identifier is re-measured, never carried forward.
    (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
34. A re-measurement carries a positive control of its own and inherits none (charter P7).
    (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
35. It bites on checkable claims, not whole reports: a quantity, a quotation, an attribution or an
    identifier; reasoning, judgement and a recommendation are not re-measured.
    (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
36. Three classes are read at three moments: a phase prompt's prose outside
    `## What is already true` (at `keel-run-phase` gate 1); a fresh subagent's report and the
    corrections it proposes (plan reviewer at gate 3, verifier at gate 5); the author's own repair
    between verify rounds.
    (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
37. It attaches to the correction a reviewer proposes, not to the defect it refutes, and hardest
    where you agree.
    (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
38. Where the reader is a subagent, the obligation travels in the brief; `VERIFIER_BRIEF.md` requires
    a slot naming what a previous round confirmed, to be re-run and not inherited.
    (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
39. The `handoff:` line names a document, and its stamp dates that document without checking it:
    re-measure its claims before acting. (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
40. Before planning or running anything, dispatch `keel-project-context`, the mandatory, read-only
    grounding step; skip it only for a resume where `status` already tells you everything you need.
    (`keel-orchestrator/SKILL.md`, "## Step 0.6 — ground in what the project already knows")
41. It answers "what does this project know" and never "what is true now": phase state, waiting,
    overdue and delivery come from `status`, never from a document, and a disagreement between a
    document and the state file is the finding (charter P10).
    (`keel-orchestrator/SKILL.md`, "## Step 0.6 — ground in what the project already knows")
42. A document says what was true when written, never what is true now; "does that file still say
    that" is answered by measuring it now.
    (`keel-project-context/SKILL.md`, "## The one rule that makes this trustworthy")
43. Always read `keel.json` and the `CHARTER.md` sections headed What this is, What "done" means,
    Scope boundary and Goals, cited by heading and not by number.
    (`keel-project-context/SKILL.md`, "## Tier 0 — always read, every time")
44. Run `keel-index.ps1` before quoting the index, every session: exit 0 use it, exit 1 stale or
    missing so rebuild with `-Write`, exit 91 no project here.
    (`keel-project-context/SKILL.md`, "## Tier 1 — the index, verified before use")
45. For anything outside keel's own bookkeeping, go and look, and every claim of absence carries a
    positive control. (`keel-project-context/SKILL.md`, "## Tier 2 — live measurement")
46. Write what you actually read and what you did not (`Measured:` and `Not read:`); an inventory
    whose gaps are unstated reads as complete.
    (`keel-project-context/SKILL.md`, "## What good grounding looks like")
47. In a planning phase run as a phase, gate 1 re-measures what the phase depends on and writes
    `grounding.md` with a `Measured:` line and a `Not read:` line, refused without them at exit 96;
    then `set-stage -Stage grounding` and `record-verdict -Gate ground -Verdict DONE`.
    (`keel-run-phase/SKILL.md`, "## Gate 1 — ground")
48. Re-take the prompt's instructions, not only its facts: each command, path, count and check
    outside `## What is already true` is run or opened and named under `Measured:`, or goes under
    `Not read:` with the reason. (`keel-run-phase/SKILL.md`, "## Gate 1 — ground")
49. Where what you re-derive is an enumerated surface, the re-derivation must differ from the source
    in population as well as in pattern. (`keel-run-phase/SKILL.md`, "## Gate 1 — ground")
50. `investigation.md` must carry a `Positive control:` line (exit 96), and every absence claim needs
    a positive control (charter P7). (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
51. Section 1 of the spec lists each premise under **Measured**, one item each, with the command it
    ran or the file it read and what that printed; an absence carries its control; a `Measured`
    date and a `Not read:` slot stand in it.
    (`keel-plan-workstream/templates/SPEC_TEMPLATE.md`, "## 1. The finding")
52. Fixed check C1: section 1's `Measured` heading names a date or a commit, and each item names the
    command or file and what it printed; a missing date or commit, an item naming none, a figure,
    quotation or reading re-taken and found different, and an absence found present each fail it.
    (`keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`, "# Fixed checks - W{{N}}.0, planning W{{N}}")

### Question 2 - What does the spec hold?

From `keel-plan-workstream/SKILL.md`:

1. The skill turns an intent or tracker card into a workstream spec plus the next runnable phase's
   prompt, and writes the spec to `plan/workstreams/W<n>_name.md`.
   (`keel-plan-workstream/SKILL.md`, before the first heading, the `description:` line)
2. Every phase gets a declared actor (agent / self / external), numbered checks that must each be
   able to fail, and a declared run order.
   (`keel-plan-workstream/SKILL.md`, before the first heading, the `description:` line)
3. A workstream is independently deliverable: when its phases are done, something is finished and
   could be handed over. (same file, "# Plan a workstream")
4. A workstream contains only phases, never other workstreams (charter P17).
   (same file, "# Plan a workstream")
5. The spec is written from `templates/SPEC_TEMPLATE.md`, to `plan/workstreams/W<n>_name.md`.
   (same file, "## Step 3 — write the spec")
6. Section numbering and order are fixed: readers navigate by number, and prompts cite
   "§5 Phase W4.2". (same file, "## Step 3 — write the spec")
7. Section 1, The finding: what is wrong or wanted, measured, with the date.
   (same file, "## Step 3 — write the spec")
8. Every absence claim in section 1 carries its positive control.
   (same file, "## Step 3 — write the spec")
9. Section 2, Scope decision: what this workstream deliberately does not repair, argued.
   (same file, "## Step 3 — write the spec")
10. An exclusion the operator could plausibly want done is put to them before section 2 records it.
    (same file, "## Step 3 — write the spec")
11. Section 3, Decisions: `D1..Dn`; amendments are appended as new dated rows, never edits.
    (same file, "## Step 3 — write the spec")
12. Each Decision row says who decided it, with the label `SPEC_TEMPLATE.md`'s Decisions comment
    names. (same file, "## Step 3 — write the spec")
13. A row that would rule out an option the operator could plausibly want is put to them before it
    is written. (same file, "## Step 3 — write the spec")
14. In a project that shares its progress (`"progress": "repo"` in `keel.json`) the label names which
    operator: the display name and person id from `progress/people/<id>.json` of the person who
    answered. (same file, "## Step 3 — write the spec")
15. Section 4, Phase table: each phase independently deliverable, each with an actor, each naming
    where its answer lands (`SPEC_TEMPLATE.md` defines the column), because a check can only be
    written against a named artifact. (same file, "## Step 3 — write the spec")
16. A spec written before the answer-lands column existed stays valid.
    (same file, "## Step 3 — write the spec")
17. Section 5, Phases in detail: where the checks live. (same file, "## Step 3 — write the spec")
18. Both asks of the operator (the exclusion and the ruling-out row) follow "An earlier decision is
    a tradeoff to show, not a rule to enforce" in `keel-orchestrator/SKILL.md`.
    (same file, "## Step 3 — write the spec")
19. The heading "## Step 4 — phases, actors, and checks" carries no sentence of its own; its rules
    stand under its four sub-headings, and Step 6 names it as what requires the phase table, the
    declared run order and every numbered check to be in the spec.
    (same file, "## Step 4 — phases, actors, and checks")
20. For each phase ask whose hands: the actor is a planning decision.
    (same file, "### The actor is a planning decision, not a detail")
21. Actor `agent`: when Claude can do it and verify it; evidence is command output and patches.
    (same file, "### The actor is a planning decision, not a detail")
22. Actor `self`: when only you can (a portal, a signature, a phone call, moving money); evidence is
    an artifact you point at. (same file, "### The actor is a planning decision, not a detail")
23. Actor `external`: when someone else does it (accountant, auditor, counsel, exchange); evidence is
    the received deliverable; expect long `waiting`.
    (same file, "### The actor is a planning decision, not a detail")
24. Do not plan a project as though it were all `agent` work: the real blockers (the KYC submission,
    the audit, the signature) are phases; give them numbers, actors and due dates, or they are not
    tracked and they are what holds the workstream up.
    (same file, "### The actor is a planning decision, not a detail")
25. Whether to bring in a third party is the operator's call: before planning an `external` phase
    that would engage and pay someone, or a Decision that rules out doing it themselves, ask them,
    or cite the charter row where they already said.
    (same file, "### The actor is a planning decision, not a detail")
26. Sequence for turnaround, not for tidiness: an `external` phase with a three-week turnaround
    usually runs first, because its waiting time overlaps everything else.
    (same file, "### The actor is a planning decision, not a detail")
27. The rules for one check do not ask whether the checks, taken together, cover what the phase was
    asked to produce: a phase can pass every check while its record omits half of what its row
    demanded. (same file, "### The check set covers what the row demands")
28. Enumerate what the phase's row demands the phase produce, and map each demand to the check that
    decides it. (same file, "### The check set covers what the row demands")
29. The enumeration comes from the row's own sentences: its line in the section 4 phase table
    together with the whole of its section 5 block, not only the block's opening description.
    (same file, "### The check set covers what the row demands")
30. Where the two state different demands, that difference is a finding.
    (same file, "### The check set covers what the row demands")
31. The enumeration never comes from the shape of the deliverable you expect: a check set derived
    from the author's output cannot find what the author omitted.
    (same file, "### The check set covers what the row demands")
32. Write the mapping into the phase's section 5 block, in the slot `SPEC_TEMPLATE.md` carries for
    it. (same file, "### The check set covers what the row demands")
33. A demand with no check is written in as `uncovered`, with one line saying why that is
    acceptable; it is never deleted and never folded into a neighbouring row.
    (same file, "### The check set covers what the row demands")
34. A constraint is not a requirement, on either side of the table: constraints such as "Edits no
    file under `plugins/`" bound how the phase works and name nothing it produces; leave them out of
    the enumeration, and record the check that enforces one as covering no requirement.
    (same file, "### The check set covers what the row demands")
35. The count is over what the row demands, never over the checks: more demands than checks is an
    ordinary shape, and every check being mapped is not evidence that every demand is covered.
    (same file, "### The check set covers what the row demands")
36. Enumerate at the grain the row itself uses: where the row introduces a list, after a colon or as
    a run of comma-separated items, each item is one demand and the sentence introducing them is
    not one. (same file, "### The check set covers what the row demands")
37. Where the grain is arguable, take the finer reading.
    (same file, "### The check set covers what the row demands")
38. Run order is stated explicitly in the phase table, with the reason when it is not numeric order.
    (same file, "### Run order is declared, never inferred")
39. The wrapper enforces run-order uniqueness per workstream (exit 92), setting aside only a
    `handed-over` phase, whose successor takes its order.
    (same file, "### Run order is declared, never inferred")
40. The spec stays whole and up front: the phase table, the declared run order and every numbered
    check, as Step 4 requires. (same file, "## Step 6 — the next phase's prompt, and only that one")
41. Must not write a phase with no actor, or default everything to `agent`. (same file, "## Must not")
42. Must not infer run order from phase numbers. (same file, "## Must not")
43. Must not edit a Decision row: append. (same file, "## Must not")
44. Must not plan a child workstream of another workstream: that is an epic (charter P17).
    (same file, "## Must not")

From the other files:

45. The spec's header holds Status, Created, Last updated, Parent, Goals, Repos, Source and Related,
    and the machine-read line `<!-- keel:phases ... run=... -->`, which is kept: `phases` lists every
    declared phase except the planning phase `W<n>.0`, and `run` must agree with the `-RunOrder`
    values in state. (`keel-plan-workstream/templates/SPEC_TEMPLATE.md`, before the first heading and
    "# W{{N}} — {{Title}}")
46. Section 2 also holds anything you decided not to verify, and each exclusion points at a tracker
    card, a later workstream, or "not doing", and says who decided it.
    (`SPEC_TEMPLATE.md`, "## 2. Scope decision — what this workstream does not repair")
47. Only the human may change a decision; each Reasoning cell opens with **Decided by the operator**
    (say which way, and date it) or **Proposed by the planning session**; the table's columns are
    ID, Date, Decision, Reasoning. (`SPEC_TEMPLATE.md`, "## 3. Decisions")
48. The phase table's columns are Phase, Scope, Actor, Repos, Due, Answer lands, Enact step, with a
    `Run order:` line and its why; delivered phases are marked as they land.
    (`SPEC_TEMPLATE.md`, "## 4. Phase table")
49. A phase block holds its description (files named by symbol, heading or unique string, never by
    line number), the requirements table (`#`, Requirement, Covered by), Actor, Checks, Repos, Due,
    Enact with Reversible and Observable, Waiting risk, Risk, Out of scope for this phase, and later
    one line naming its delivery record's path. (`SPEC_TEMPLATE.md`, "## 5. Phases in detail" and
    "### Phase W{{N}}.{{p}} — {{short name}}")
50. Sections 6 to 9 are Out of scope (whole-workstream exclusions, where each went and who decided),
    Open questions (struck through and dated, not deleted), Process lessons, and Was it worth it
    (empty at planning time, written once at close-out).
    (`SPEC_TEMPLATE.md`, "## 6. Out of scope", "## 7. Open questions", "## 8. Process lessons",
    "## 9. Was it worth it")
51. Fixed checks on the spec: C2 every phase row has a scope, an actor, a unique run order, and the
    prose order matches it; C4 every requirement row is covered by at least one check, and every
    check covers a row or says it bounds the phase; C5 every Decision row opens with a who-decided
    label; C6 the workstream claims at least one goal and each claimed goal exists; C7 the spec
    names the next runnable phase by its declared run order.
    (`FIXED_CHECKS_PLAN.md`, "# Fixed checks - W{{N}}.0, planning W{{N}}")
52. From the spec the orchestrator takes the Decisions table, the phase table and the declared run
    order, which is stated in prose and is often not numeric order.
    (`keel-orchestrator/SKILL.md`, "## Step 1 — the plan is the intent; the state is the record")
53. Every Decision row written from here on opens its Reasoning cell with one of the two labels; an
    older row carries neither and stays valid.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce")

### Question 3 - What makes a check able to fail?

From `keel-plan-workstream/SKILL.md`:

1. Each phase gets numbered checks, `W<n>.<p>-C1`, `-C2`, and so on.
   (`keel-plan-workstream/SKILL.md`, "### Checks that can fail")
2. Each must be falsifiable and name the observable that decides it.
   (same file, "### Checks that can fail")
3. A check written from a recorded Decision, goal or scope exclusion names it, as `(from D3)` beside
   the check, so that when the operator amends that decision the checks it carries are found in the
   same answer. (same file, "### Checks that can fail")
4. Bad example: "the ledger is correct". Good example: every transaction in the bank CSV appears
   exactly once in the ledger, checked by row count and by summing debits against the bank's own
   year-end total, with a positive control in which a deliberately duplicated row is detected by
   the same query. (same file, "### Checks that can fail")
5. If it proves an absence, name the positive control. (same file, "### Checks that can fail")
6. A check decided by a text search must match text that cannot be there unless the deliverable is.
   (same file, "### Checks that can fail")
7. A keyword can land in a heading or in the rationale the change itself added, so hits prove the
   file was edited, not that it says the right thing; a control that finds nothing at HEAD proves
   only that the text is new. (same file, "### Checks that can fail")
8. The control that counts discriminates against a plausible wrong implementation, not against the
   empty one. (same file, "### Checks that can fail")
9. If a human must run it, say so here, at planning time, not at verify time.
   (same file, "### Checks that can fail")
10. A check nobody can run is not a check: say what would make it runnable, or drop it and record in
    section 2 that this is unverified. (same file, "### Checks that can fail")
11. A check whose evidence the `enact` gate produces cannot be decided at `verify`, which runs
    earlier; that evidence belongs in the delivery record, written after the act.
    (same file, "### Checks that can fail")
12. The one exception is a declaration: where the evidence cannot exist earlier (the issue number a
    filing returns, a remote that answers only once the push has landed), the check stays in the
    list, declared `post-enact` with the reason written beside it, at planning time.
    (same file, "### Checks that can fail")
13. At `verify` a `post-enact` check is recorded `INCONCLUSIVE` by that declaration, and the delivery
    record answers it. (same file, "### Checks that can fail")
14. A phase carrying one still comes back `INCONCLUSIVE` overall, so declare the check that cannot
    be moved, and move the one that can. (same file, "### Checks that can fail")
15. A control must exercise the same pattern as the claim it supports: a control proving the search
    ran leaves untested whether the pattern could match. (same file, "### Checks that can fail")
16. The text-search rule governs the check's pattern; this one the control's; what a control must
    vary is in "A control varies the one thing that could make the claim wrong" in
    `keel-orchestrator/SKILL.md`. (same file, "### Checks that can fail")
17. A check asserting a literal must be run against the drafted deliverable text before the `plan`
    gate is recorded, and matched whitespace-flattened: reasoning that the string is there is not
    matching it, and hard-wrapping puts line breaks inside the phrase.
    (same file, "### Checks that can fail")
18. A check must state the procedure that decides it, and the `plan` gate asks whether that
    procedure could reach a violation of what the check's own prose forbids, not merely whether it
    could return FAIL, including any hazard in running it. (same file, "### Checks that can fail")
19. A check's assertion must describe the state the fix produces, never the mechanism the fix
    removes: a check written against the defect's own machinery cannot pass once the fix removes it,
    and the criterion then gets quietly restated in the verifier's brief, after the `plan` gate
    closed on the original wording. (same file, "### Checks that can fail")
20. Two checks in one phase must be satisfiable together, and the `plan` gate tests that by naming
    one artifact that would satisfy both; if no single deliverable satisfies both, one of them is
    wrong now, not at `verify`. (same file, "### Checks that can fail")
21. That is distinct from the pairing the control rule endorses, where two checks demand opposite
    verdicts from one command over different inputs. (same file, "### Checks that can fail")
22. A completeness check over a population defined by a judgement and graded by a fresh reader is
    written closed-world, or the `plan` gate names how it could reach PASS.
    (same file, "### Checks that can fail")
23. Closed-world means every member of a named list is answered, and a miss a reader finds is
    recorded and answered, not failed; tightening the definition does not repair it.
    (same file, "### Checks that can fail")
24. A check whose scope spans more than one file, whether it names them, points at a directory or
    globs, is run against each of them before the `plan` gate is recorded, and its per-file counts
    are written into the check. (same file, "### Checks that can fail")
25. A non-zero total is satisfiable by one file; where a file returns zero, decide at planning time
    whether the pattern is wrong or that file was never going to carry the text.
    (same file, "### Checks that can fail")
26. When a phase ships prose that asserts facts about the change (a delivery record, a cover letter,
    a release note), one check covers those assertions, and it names which ones: name the claims,
    not the document. (same file, "### Checks that can fail")
27. "The entry is accurate" cannot fail; "each of the three quantities in the entry matches the
    output of the command cited beside it" can. (same file, "### Checks that can fail")
28. A check over a document's factual claims is scoped by the class of claim it covers, never by
    what the author chose to quote, mark or list, and its instrument extracts the subject from the
    published artifact rather than from a list kept beside it; state the class, such as "every
    sentence asserting shipped behaviour". (same file, "### Checks that can fail")
29. A check or a control names a fixed commit or a tag, never `HEAD` or a branch, because a check is
    written at planning and run phases later, after the repository has moved.
    (same file, "### Checks that can fail")
30. Where a check has to read what the phase produces, it says so in words, such as "the working
    tree at verify", and its control is taken on something the phase itself creates.
    (same file, "### Checks that can fail")
31. A check over what a document says leaves that document out of the files it searches, and says
    so: a search that includes the document finds the document's own sentence.
    (same file, "### Checks that can fail")
32. A control that depends on the working tree, the index or the current branch says so, and says
    what ends that state; prefer a control over something the phase creates itself.
    (same file, "### Checks that can fail")
33. The phase that uses a marked control runs it again at its ground gate and does not rely on the
    output the spec states. (same file, "### Checks that can fail")
34. A check written after seeing results cannot fail; an amendment the operator makes to a decision,
    carrying the checks written from it, is not a check rewritten after seeing results.
    (same file, "## Step 6 — the next phase's prompt, and only that one")
35. Must not write a check that cannot fail: "Looks right" is not a check. (same file, "## Must not")
36. A check can only be written against a named artifact, which is why each phase names where its
    answer lands. (same file, "## Step 3 — write the spec")

From the other files:

37. A control must vary the one thing that could make the claim wrong, and hold everything else
    fixed. (`keel-orchestrator/SKILL.md`, "## A control varies the one thing that could make the claim wrong")
38. State what the control printed, and what it prints when the instrument is broken.
    (`keel-orchestrator/SKILL.md`, "## A control varies the one thing that could make the claim wrong")
39. Where the claim is that a set is complete, the two readings must differ in population as well as
    in pattern. (`keel-orchestrator/SKILL.md`, "## A control varies the one thing that could make the claim wrong")
40. Where the claim enumerates a set, the enumeration must be list-independent, derived from the
    structure of the source, with a name list only as a corroborating wider net.
    (`keel-orchestrator/SKILL.md`, "## A control varies the one thing that could make the claim wrong")
41. The spec's check slot: a falsifiable assertion with the observable that decides it; the positive
    control run and what it printed written, or `unmeasured` beside it; a human-run check said so
    there; `(from D3)` where written from a Decision, goal or scope exclusion.
    (`SPEC_TEMPLATE.md`, "### Phase W{{N}}.{{p}} — {{short name}}")
42. A `post-enact` check carries its reason inline and is recorded INCONCLUSIVE at verify, never
    PASS. (`SPEC_TEMPLATE.md`, "### Phase W{{N}}.{{p}} — {{short name}}"; `keel-run-phase/SKILL.md`,
    "## Gate 5 — verify")
43. Fixed check C3: each check in section 5 is numbered `W<n>.<p>-C<n>`, says what decides it, and
    carries one of three forms: a positive control and what it printed, the output a broken
    instrument prints, or the word unmeasured with a reason; the verifier runs the stated controls
    (ten where there are more than ten) and a stated output the command does not print fails,
    unless the control is marked as depending on a state that has since ended.
    (`FIXED_CHECKS_PLAN.md`, "# Fixed checks - W{{N}}.0, planning W{{N}}")
44. In the prompt each check carries Positive control, Broken-instrument output (or
    `not established`) and Run by, decided at planning time.
    (`keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md`, "## Checks this phase must pass")
45. A check or control measured wrong, with no decision behind it, keeps its text and gains a dated
    `SUPERSEDED` line; a check is not wrong because it failed.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce")
46. `INCONCLUSIVE` is a legitimate verdict: a check that could not be run is recorded as not run,
    never passed or dropped. (`keel-run-phase/SKILL.md`, "## Gate 5 — verify")

### Question 4 - What happens once the spec is approved?

From `keel-plan-workstream/SKILL.md`:

1. The human approves the spec before the prompt is written.
   (`keel-plan-workstream/SKILL.md`, before the first heading, the `description:` line)
2. The skill writes the next runnable phase's prompt, and only that one, to
   `plan/prompts/W<n>.<p>-prompt.md`; every later prompt is written by `keel-run-phase` as its
   predecessor delivers. (same file, before the first heading, the `description:` line)
3. The rows are registered at the planning phase's enact step, after the operator has approved them
   at its human gate together with the spec. (same file, "## Step 5 — register the phases")
4. That approval is the one confirmation; do not ask again.
   (same file, "## Step 5 — register the phases")
5. The command: `keel-state.ps1 add-phase -Phase W<n>.<p> -Scope "<scope>" -Actor
   <agent|self|external> -RunOrder <int> [-Repos <csv>] [-Due <yyyy-MM-dd>] [-PromptPath
   plan/prompts/W<n>.<p>-prompt.md] [-Needs <ids>]`. (same file, "## Step 5 — register the phases")
6. `-Needs` takes the phases (`W4.2`) or whole workstreams (`W4`) the operator said this phase needs
   delivered first, from Step 1; `status` does not name the phase as next until they are.
   (same file, "## Step 5 — register the phases")
7. A preference for what runs first inside this workstream is a run order, not a need.
   (same file, "## Step 5 — register the phases")
8. Never auto-apply: a mis-parse of a spec that lands in the state file outranks the conversation.
   (same file, "## Step 5 — register the phases")
9. `-Due` only where a date is real: an invented one trains you to ignore the `OVERDUE:` line.
   (same file, "## Step 5 — register the phases")
10. In every git project the approved plan is committed locally and reported, under "Whether to ask,
    or to act and report — reversibility decides" in `keel-orchestrator/SKILL.md`.
    (same file, "## Step 5 — register the phases")
11. In a project that shares its progress through its repo it is also pushed at once, and the push
    reported, not previewed: the spec, the registered workstream and phases under `progress/`, and
    the prompt once Step 6 writes it. (same file, "## Step 5 — register the phases")
12. A workstream or phase number is taken by whoever pushes it first; one taken twice is a git
    conflict at the second pull, and the later planner renumbers.
    (same file, "## Step 5 — register the phases")
13. The wrapper never pushes; this step does. (same file, "## Step 5 — register the phases")
14. In such a project, each phase is planned with an owner: `add-phase -Owner <person id>`, the
    planner when it is left out. (same file, "## Step 5 — register the phases")
15. Only the owner may run the phase (exit 88), so name the person who will.
    (same file, "## Step 5 — register the phases")
16. Work two people would share is planned as two phases, one each.
    (same file, "## Step 5 — register the phases")
17. A hand-over's successor is committed and pushed at once too, by whoever ran `hand-over`: until
    then its new owner cannot see it. (same file, "## Step 5 — register the phases")
18. Only after the human approves the spec, write exactly one phase prompt, the next runnable
    phase's by the declared run order, from `templates/PHASE_PROMPT_TEMPLATE.md`, to
    `plan/prompts/W<n>.<p>-prompt.md`.
    (same file, "## Step 6 — the next phase's prompt, and only that one")
19. Every later phase's prompt is written by `keel-run-phase` at its `record` gate, when the phase
    before it delivers, and registered with `keel-state.ps1 revise-phase -PromptPath`.
    (same file, "## Step 6 — the next phase's prompt, and only that one")
20. A prompt is a brief for a fresh session and commits nobody to anything.
    (same file, "## Step 6 — the next phase's prompt, and only that one")
21. A phase prompt is written for a fresh session that has never seen this conversation: it names
    paths, commands and checks, and never says "as we discussed".
    (same file, "## Step 6 — the next phase's prompt, and only that one")
22. The spec and the prompt stale the document index: rebuild it in the same commit.
    (same file, "## Step 6 — the next phase's prompt, and only that one")
23. The order and the staging rule are in "Ending a session — write the handoff before you hand
    back" in `keel-orchestrator/SKILL.md`; the command is under "Rebuilding the index" in
    `keel-project-context`. (same file, "## Step 6 — the next phase's prompt, and only that one")
24. This session makes that commit once the operator has approved the spec and the prompt is
    written, and reports it. (same file, "## Step 6 — the next phase's prompt, and only that one")
25. Must not generate the phase prompt before the human approves the spec, or generate more than the
    one. (same file, "## Must not")
26. Must not implement anything: this skill ends at the one prompt. (same file, "## Must not")

From the other files:

27. Never auto-apply `add-phase`; a spec planned with no planning phase (in a project that has not
    adopted an order) still has its rows shown and confirmed once.
    (`keel-orchestrator/SKILL.md`, "## Step 1 — the plan is the intent; the state is the record")
28. Planning writes one prompt, not one per phase: do not ask the planner for the rest, and do not
    treat a phase with no `promptPath` yet as a planning omission.
    (`keel-orchestrator/SKILL.md`, "## Step 3 — the pipeline")
29. In an ordered project the rows are registered at the planning phase's enact step and the next
    phase's prompt is written at its record gate.
    (`keel-orchestrator/SKILL.md`, "## Step 3 — the pipeline")
30. For a plan or replan phase the enact act is registering the approved rows in the state: answer
    `-Reversible partial -Observable yes` and record `DONE`, not `N/A`.
    (`keel-run-phase/SKILL.md`, "## Gate 7 — enact")
31. At the human gate the change set, the verify report, the question ledger, any `SUPERSEDED` line,
    the proposed lines and every `dispatch-write` friction entry are presented in one place, files
    named by full path, after running `status`; the verdict is `APPROVED` or `REJECTED`.
    (`keel-run-phase/SKILL.md`, "## Gate 6 — human")
32. At the record gate `delivery-record.md` is written, the next runnable phase's prompt is written
    from `PHASE_PROMPT_TEMPLATE.md` and registered with `revise-phase -PromptPath`, one line naming
    the delivery record's path is added to the spec's section 5, the index is rebuilt in the same
    commit, the whole shape is rendered from `tree` and `goal-coverage`, and the handoff is written.
    (`keel-run-phase/SKILL.md`, "## Gate 8 — record", "### Write the next phase's prompt — this is
    where later prompts come from", "### Then render the whole shape")
33. Fixed check C8: the rows to register equal the spec's phase table, both ways; answered again
    after enact, at record (declared post-enact for its second half).
    (`FIXED_CHECKS_PLAN.md`, "# Fixed checks - W{{N}}.0, planning W{{N}}")
34. A local commit of an approved write is performed and reported in every git project: staged by
    path, never `git add -A`, `git add .` or `git add -u`; never `--no-verify`; never amended; the
    message a subject line, a blank line, then the body; reported by short hash, subject and files.
    (`keel-orchestrator/SKILL.md`, "## Whether to ask, or to act and report — reversibility decides")
35. A commit made under that rule is not pushed by it; a project that shares its progress still
    commits and pushes an approved plan at once.
    (`keel-orchestrator/SKILL.md`, "## Whether to ask, or to act and report — reversibility decides")
36. The one order for the index: write, repair, rebuild, commit together.
    (`keel-orchestrator/SKILL.md`, "## Ending a session — write the handoff before you hand back")
37. The rebuild command is `keel-index.ps1 -Write`, run from the project folder.
    (`keel-project-context/SKILL.md`, "## Rebuilding the index")
38. The prompt's sections: Start here, What this phase changes, What is already true, Checks this
    phase must pass (copied verbatim from the spec; where they disagree the spec is right), Out of
    scope for this phase, The enact step, The delivery record (fixed text), If this phase waits,
    Do not. (`PHASE_PROMPT_TEMPLATE.md`, each of those headings)

### Question 5 - What does a re-plan do? (as the planning session of Part 1)

From `keel-plan-workstream/SKILL.md`:

1. The skill also amends a workstream in flight that proves shaped wrong.
   (`keel-plan-workstream/SKILL.md`, before the first heading, the `description:` line)
2. A re-plan phase (kind `replan`) follows `references/amend.md`: read it before amending a
   workstream in flight. (same file, "## Amend mode")
3. One decision the operator amends inside a running phase is not amend mode.
   (same file, "## Amend mode")
4. A re-plan whose change comes from a meeting transcript follows `references/meeting.md`: read it
   before the transcript is read. (same file, "### When the change comes from a meeting")
5. Neither the transcript nor its reading enters a tracked folder.
   (same file, "### When the change comes from a meeting")
6. In amend mode the same prompt rule holds: write the next runnable phase's prompt if it does not
   already have one, and no others.
   (same file, "## Step 6 — the next phase's prompt, and only that one")
7. The spec and the prompt stale the document index: rebuild it in the same commit, in amend mode
   too. (same file, "## Step 6 — the next phase's prompt, and only that one")
8. Amendments to Decisions are appended as new dated rows, never edits.
   (same file, "## Step 3 — write the spec")
9. Must not edit a Decision row: append. (same file, "## Must not")

From the other files:

10. A re-plan is a phase: register it in the workstream it re-plans with `add-phase -Kind replan`.
    (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
11. While it is open every other unfinished phase of that workstream is held.
    (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
12. The session that delivers the re-plan ends at its record gate and does not then run a held
    phase. (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
13. Read `references/replanning.md` before registering a re-plan, placing work in the order
    (`keel-state.ps1 order`), or correcting a delivered phase.
    (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
14. `next: W1.5  [re-plan]  (...)`: a re-plan, holding every other unfinished phase of its
    workstream; dispatch `keel-run-phase` for it, with `keel-plan-workstream`'s amend mode as the
    procedure. (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
15. `re-plan` at the end of a phase's row marks a planning phase: the same eight gates, with its
    kind's fixed checks. (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
16. `W1.2 is held at verifying by re-plan W1.5`: do not run the held phase; run the re-plan; nothing
    was written to the held phase, it is named again at that stage once the re-plan is delivered,
    and its next gate reads the amended spec.
    (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
17. One amended decision is not a re-plan and not amend mode: the running session carries on.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce")
18. A replan phase amends a spec; where the skill or a template reads the spec for such a phase,
    read instead the fixed checks for its kind and the source its brief names, and give those to
    the plan reviewer and the verifier as the checks.
    (`keel-run-phase/SKILL.md`, "## Before anything: what kind of phase is this?")
19. A kind `replan` phase, in any workstream, copies
    `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md` into its `plan.md` and its verifier
    brief as its checks, which nobody writes.
    (`keel-run-phase/SKILL.md`, "## Before anything: what kind of phase is this?")
20. On a re-plan from a meeting, the reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`,
    bracketed like any other dispatch. (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
21. For a replan phase the enact act is registering the approved rows in the state: answer
    `-Reversible partial -Observable yes` and record `DONE`, not `N/A`.
    (`keel-run-phase/SKILL.md`, "## Gate 7 — enact")
22. Where a delivery record's `Remaining phases` answer is not `unchanged`, do not re-plan there:
    finish the record, register the re-plan (`add-phase -Kind replan`), write no prompt for the
    next phase, and hand back. (`keel-run-phase/SKILL.md`, "## Gate 8 — record")
23. A re-plan's delivery record names each phase it held and the stage it resumes at, one line each,
    such as `W1.2 resumes at verifying`, read from `status` before the record verdict: the evidence
    for the re-plan's fixed check 4. (`keel-run-phase/SKILL.md`, "## Gate 8 — record")
24. A held phase that already has a prompt gets none when a re-plan is delivered: the amended spec
    outranks it. (`keel-run-phase/SKILL.md`, "### Write the next phase's prompt — this is where
    later prompts come from")
25. If a phase needs more than its scope, that is a finding: stop and hand back for re-planning.
    (`keel-run-phase/SKILL.md`, "## Must not"; `PHASE_PROMPT_TEMPLATE.md`, "## Do not")

What the nine files do not answer in this part: the steps of amend mode itself. They are in
`references/amend.md`, which a planning session that is not amending is not sent to open.

## Part 2 - a session re-planning a workstream already in flight (a re-plan phase)

Files opened beyond the nine given, and the line that sent me:

- `keel-plan-workstream/references/amend.md`. Sent by `keel-plan-workstream/SKILL.md`,
  "## Amend mode": "A re-plan phase (kind `replan`) follows `references/amend.md`: read it before
  amending a workstream in flight."
- `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`. Sent by `keel-run-phase/SKILL.md`,
  "## Before anything: what kind of phase is this?": "a kind `replan` phase, in any workstream,
  copies `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`" into its `plan.md` and its
  verifier brief. A session cannot copy it without opening it.

Not opened, and why: `keel-orchestrator/references/replanning.md` is to be read "before registering
a re-plan, placing work in the order, or correcting a delivered phase"; this part's re-plan phase is
already registered, so that occasion is not this one. `keel-orchestrator/references/decisions.md` is
to be read when one of its four occasions arises, and the part does not say one has.
`references/meeting.md` is for a change that comes from a meeting transcript, which this part does
not state. What those files say is therefore not answered here.

### Question 5 again, in full - What does a re-plan do?

From `keel-plan-workstream/SKILL.md`:

1. The skill also amends a workstream in flight that proves shaped wrong.
   (`keel-plan-workstream/SKILL.md`, before the first heading, the `description:` line)
2. A re-plan phase (kind `replan`) follows `references/amend.md`: read it before amending a
   workstream in flight. (same file, "## Amend mode")
3. One decision the operator amends inside a running phase is not amend mode.
   (same file, "## Amend mode")
4. A re-plan whose change comes from a meeting transcript follows `references/meeting.md`: read it
   before the transcript is read. (same file, "### When the change comes from a meeting")
5. Neither the transcript nor its reading enters a tracked folder.
   (same file, "### When the change comes from a meeting")
6. In amend mode the same prompt rule holds: write the next runnable phase's prompt if it does not
   already have one, and no others.
   (same file, "## Step 6 — the next phase's prompt, and only that one")
7. The spec and the prompt stale the document index: rebuild it in the same commit, in amend mode
   too. (same file, "## Step 6 — the next phase's prompt, and only that one")
8. The order and the staging rule for that rebuild are in "Ending a session — write the handoff
   before you hand back" in `keel-orchestrator/SKILL.md`; the command is under "Rebuilding the
   index" in `keel-project-context`.
   (same file, "## Step 6 — the next phase's prompt, and only that one")
9. The spec stays whole and up front: the phase table, the declared run order and every numbered
   check. (same file, "## Step 6 — the next phase's prompt, and only that one")
10. An amendment the operator makes to a decision, carrying the checks written from it, is not a
    check rewritten after seeing results.
    (same file, "## Step 6 — the next phase's prompt, and only that one")
11. Amendments to Decisions are appended as new dated rows, never edits; each row says who decided
    it. (same file, "## Step 3 — write the spec")
12. A check written from a recorded Decision, goal or scope exclusion names it, as `(from D3)`, so
    that when the operator amends that decision the checks it carries are found in the same answer.
    (same file, "### Checks that can fail")
13. A prior phase's delivery record, and what the spec says of it, stand on the same footing as a
    signal's filed text, and are re-measured before being acted on.
    (same file, "## Step 1 — ground before you plan")
14. Run order is declared in the phase table, with the reason when it is not numeric order, and the
    wrapper enforces uniqueness per workstream (exit 92), setting aside only a `handed-over` phase.
    (same file, "### Run order is declared, never inferred")
15. The rows are registered at the planning phase's enact step, after the operator has approved
    them at its human gate together with the spec; that approval is the one confirmation; never
    auto-apply. (same file, "## Step 5 — register the phases")
16. Must not edit a Decision row: append. (same file, "## Must not")
17. Must not implement anything. (same file, "## Must not")
18. Must not generate more than the one prompt, or generate it before the human approves.
    (same file, "## Must not")

From `keel-plan-workstream/references/amend.md`:

19. The file is read before amending a workstream in flight: it is the procedure of a re-plan phase.
    (`keel-plan-workstream/references/amend.md`, before the first heading)
20. When a workstream in flight turns out to be shaped wrong, you are dispatched in amend mode.
    (`keel-plan-workstream/references/amend.md`, "## Amend mode")
21. This is normal and expected: a session opening phase N reviewing what N-1 produced and
    concluding the rest is wrong is the review working. (same file, "## Amend mode")
22. Append a dated Decision row saying what changed, why, and who decided it.
    (same file, "## Amend mode")
23. Revise the phase table and the declared run order. (same file, "## Amend mode")
24. Never rewrite a delivered phase's plan text or its delivery record: the plan as written is the
    record of what was intended, and the difference is the useful part. (same file, "## Amend mode")
25. A delivered phase cannot be revised (exit 90). (same file, "## Amend mode")
26. If delivered work needs redoing, that is a new phase whose scope says what it supersedes.
    (same file, "## Amend mode")
27. A description that is simply wrong takes `revise-phase -Correction`, a dated note beside the
    frozen scope. (same file, "## Amend mode")
28. A goal the amendment rewords changes in both places in the same act: its row in the project's
    `CHARTER.md` and `keel-state.ps1 revise-goal -Id G<n> -Text "<new wording>" -Detail "<why>"`,
    which keeps the wording it replaces on the goal. (same file, "## Amend mode")
29. Never change one of those two places without the other. (same file, "## Amend mode")
30. What you are amending against is the spec's own section 1, which is a dated planning snapshot,
    governed by "Material keel produced is re-measured before you act on it" in
    `keel-orchestrator/SKILL.md`. (same file, "## Amend mode")
31. Commit the amended spec, its index rebuild and any prompt written once the operator approves
    the amendment, and report the commit, under "Whether to ask, or to act and report —
    reversibility decides" in `keel-orchestrator/SKILL.md`. (same file, "## Amend mode")
32. Amend mode is the procedure of a re-plan phase (kind `replan`). (same file, "## Amend mode")
33. Its outline is that phase's plan, read by a fresh reviewer. (same file, "## Amend mode")
34. The amended spec is its implement step. (same file, "## Amend mode")
35. Its fixed checks are run by a fresh verifier. (same file, "## Amend mode")
36. The revised state rows are its enact step, made once the operator approves at its human gate.
    (same file, "## Amend mode")
37. The session ends at that phase's record gate. (same file, "## Amend mode")
38. It does not then run the held phase. (same file, "## Amend mode")
39. One decision amended by the operator inside a running phase is not amend mode: the running
    session appends that row and carries on, see "An earlier decision is a tradeoff to show, not a
    rule to enforce" in `keel-orchestrator/SKILL.md`. (same file, "## Amend mode")
40. Before you hand back, write the handoff, see "Ending a session — write the handoff before you
    hand back" in `keel-orchestrator/SKILL.md`. (same file, "## Amend mode")
41. The ask is usually "do it properly, no shortcuts, no tech debt, without over-engineering"; both
    halves are real; be concrete about which this is.
    (same file, "### The judgement amend mode exists for")
42. Debt repayment, by the file's example: an earlier phase hard-coded the account mapping, and
    extracting it now costs one phase and stops three future phases copying it.
    (same file, "### The judgement amend mode exists for")
43. Over-engineering, by the file's example: "While we are here, let us make it generic over every
    bank format". (same file, "### The judgement amend mode exists for")
44. Name the call and let the human correct it: that is what the amended Decision row is for.
    (same file, "### The judgement amend mode exists for")

From `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`:

45. These are the checks of a re-plan phase, which re-plans its workstream while every other
    unfinished phase of it is held. (`FIXED_CHECKS_REPLAN.md`, before the first heading)
46. Nobody writes them: `keel-run-phase` copies them into the phase's `plan.md` and into its
    verifier brief, as that phase's checks. (`FIXED_CHECKS_REPLAN.md`, before the first heading)
47. The procedure the gates follow is `keel-plan-workstream`'s amend mode.
    (`FIXED_CHECKS_REPLAN.md`, before the first heading)
48. The eight gates run as for any phase (charter P2).
    (`FIXED_CHECKS_REPLAN.md`, before the first heading)
49. Check 5 is answered twice: against the amended spec at verify, and again after the enact step
    has made the state changes, in the delivery record (its second half is post-enact).
    (`FIXED_CHECKS_REPLAN.md`, before the first heading)
50. Fill `{{N}}` and `{{p}}`, keep the wording, and delete the comments.
    (`FIXED_CHECKS_REPLAN.md`, before the first heading)
51. C1: every amendment is an appended, dated, labelled row and nothing above it is rewritten (the
    spec's diff against the commit before the phase adds lines only, outside the phase table).
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")
52. C2: no delivered phase's plan text or delivery record changes.
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")
53. C3: every check written from an amended decision has its amended text recorded by check id.
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")
54. C4: each held phase is named with the stage it resumes at, and no held phase's prompt is
    rewritten (the amended spec outranks it).
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")
55. C5: the rows to revise equal the amended table, both ways (post-enact half answered at record).
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")
56. C6: run orders stay unique.
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")
57. C7: the next runnable phase after the re-plan is named by declared run order.
    (`FIXED_CHECKS_REPLAN.md`, "# Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}")

From the other given files:

58. A re-plan is a phase: register it in the workstream it re-plans with `add-phase -Kind replan`.
    (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
59. While it is open every other unfinished phase of that workstream is held.
    (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
60. The session that delivers the re-plan ends at its record gate and does not then run a held
    phase. (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
61. Read `references/replanning.md` before registering a re-plan, placing work in the order
    (`keel-state.ps1 order`), or correcting a delivered phase.
    (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning mid-workstream)")
62. `next: W1.5  [re-plan]  (...)`: a re-plan, holding every other unfinished phase of its
    workstream; `keel-run-phase` is dispatched for it, with `keel-plan-workstream`'s amend mode as
    the procedure. (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
63. `re-plan` at the end of a phase's row marks a planning phase: the same eight gates, with its
    kind's fixed checks. (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
64. `W1.2 is held at verifying by re-plan W1.5`: do not run the held phase; run the re-plan.
    (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
65. Nothing was written to the held phase: it is named again at that stage once the re-plan is
    delivered, and its next gate reads the amended spec.
    (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
66. In `tree`, `kind:replan` marks the re-plan phase.
    (`keel-orchestrator/SKILL.md`, "## Step 0 — resume or start")
67. One amended decision is not a re-plan and not amend mode: the running session carries on.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce")
68. When the operator amends a recorded decision, a dated row is appended, and every check written
    from the old decision gets its amended text in the same answer.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce")
69. Decisions are amended by appending a dated row, never by editing one, and a session never sets
    a decision aside on its own judgement.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce")
70. Every Decision row written opens its Reasoning cell with **Decided by the operator** or
    **Proposed by the planning session**.
    (`keel-orchestrator/SKILL.md`, "## An earlier decision is a tradeoff to show, not a rule to enforce";
    `SPEC_TEMPLATE.md`, "## 3. Decisions")
71. Only the human may change a decision. (`SPEC_TEMPLATE.md`, "## 3. Decisions")
72. A replan phase amends a spec; where the skill or a template reads the spec for such a phase,
    read instead the fixed checks for its kind and the source its brief names, and give those to
    the plan reviewer and the verifier as the checks.
    (`keel-run-phase/SKILL.md`, "## Before anything: what kind of phase is this?")
73. A kind `replan` phase, in any workstream, copies `FIXED_CHECKS_REPLAN.md` into its `plan.md` and
    its verifier brief. (`keel-run-phase/SKILL.md`, "## Before anything: what kind of phase is this?")
74. The re-plan runs the eight gates with their artifacts: `grounding.md`, `investigation.md`,
    `plan.md` read by a fresh subagent, a patch per declared repo or `act-log.md`,
    `verify-report.md`, approval in the conversation, `enact-record.md`, `delivery-record.md`.
    (`keel-run-phase/SKILL.md`, "# Run one phase")
75. For a replan phase the enact act is registering the approved rows in the state: answer
    `-Reversible partial -Observable yes` and record `DONE`, not `N/A`.
    (`keel-run-phase/SKILL.md`, "## Gate 7 — enact")
76. A re-plan's delivery record names each phase it held and the stage it resumes at, one line each,
    such as `W1.2 resumes at verifying`, read from `status` before the record verdict is recorded:
    the evidence for the re-plan's fixed check 4. (`keel-run-phase/SKILL.md`, "## Gate 8 — record")
77. Where a delivery record's `Remaining phases` answer is not `unchanged`, the delivering session
    does not re-plan there: it finishes the record, registers the re-plan (`add-phase -Kind
    replan`), writes no prompt for the next phase, and hands back.
    (`keel-run-phase/SKILL.md`, "## Gate 8 — record")
78. A held phase that already has a prompt gets none when a re-plan is delivered: the amended spec
    outranks it. (`keel-run-phase/SKILL.md`, "### Write the next phase's prompt — this is where
    later prompts come from")
79. On a re-plan from a meeting, the reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`,
    bracketed like any other dispatch. (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
80. A phase that needs more than its scope stops and hands back for re-planning.
    (`keel-run-phase/SKILL.md`, "## Must not"; `PHASE_PROMPT_TEMPLATE.md`, "## Do not")
81. The handoff is written with `keel-state.ps1 handoff -Next ... -Detail ...`, last, then the index
    is rebuilt and both are committed together: write, repair, rebuild, commit together; none is
    owed where `status` would print a `brief:` line.
    (`keel-orchestrator/SKILL.md`, "## Ending a session — write the handoff before you hand back")
82. When the spec's delivered phase ships, one line is added below it naming its delivery record's
    path, and the plan above it is not rewritten.
    (`SPEC_TEMPLATE.md`, "### Phase W{{N}}.{{p}} — {{short name}}")

## Part 3 - the same re-planning session, with the change coming from a meeting transcript

Files opened beyond those of Part 2, and the line that sent me:

- `keel-plan-workstream/references/meeting.md`. Sent by `keel-plan-workstream/SKILL.md`,
  "### When the change comes from a meeting": "A re-plan whose change comes from a meeting transcript
  follows `references/meeting.md`: read it before the transcript is read."
- `keel-run-phase/templates/TRANSCRIPT_BRIEF.md`. Sent by `meeting.md` step 4, "Fill
  `keel-run-phase/templates/TRANSCRIPT_BRIEF.md` and hand it to a fresh helper at the re-plan's gate
  2", and by `keel-run-phase/SKILL.md`, "## Gate 2 — investigate": "On a re-plan from a meeting, the
  reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`". A tension I note and do not resolve:
  the same gate 2 section says a helper's prompt is the brief's path and a value for each slot,
  "never the brief's text: the helper reads its brief itself, so do not take it in to fill it". The
  given files list an advisor's slots but not the transcript brief's, so I opened it to learn them.

Not opened: `keel-orchestrator/references/replanning.md`. `meeting.md` says where the re-plan is
registered is in `keel-orchestrator` Step 3.5, but this session's re-plan is already registered; it
would be the occasion only if an approved change places work in the order with `keel-state.ps1
order`, which the part does not state.

### Question 5, added for this occasion - what the meeting brings

Everything in Part 2 still holds. The items below are added.

From `keel-plan-workstream/SKILL.md`:

1. A re-plan whose change comes from a meeting transcript follows `references/meeting.md`: read it
   before the transcript is read.
   (`keel-plan-workstream/SKILL.md`, "### When the change comes from a meeting")
2. Neither the transcript nor its reading enters a tracked folder.
   (`keel-plan-workstream/SKILL.md`, "### When the change comes from a meeting")

From `keel-plan-workstream/references/meeting.md`:

3. The file is read before a re-plan reads a meeting transcript.
   (`keel-plan-workstream/references/meeting.md`, before the first heading)
4. A meeting can change the plan: its scope, a date, a goal, the order, or something keel holds no
   field for, such as a budget.
   (`keel-plan-workstream/references/meeting.md`, "### When the change comes from a meeting")
5. When the operator hands over a transcript and asks for the plan to be amended from it, read it
   in a re-plan phase by the file's steps. (same file, "### When the change comes from a meeting")
6. The reading happens at that phase's gate 2, and each approved change is landed at the gates
   where amend mode lands any change. (same file, "### When the change comes from a meeting")
7. Where that re-plan is registered is in `keel-orchestrator` Step 3.5.
   (same file, "### When the change comes from a meeting")
8. Step 1: keep the transcript and its reading on this machine.
   (same file, "### When the change comes from a meeting")
9. Copy the transcript into a `meeting\` folder of the re-plan's machine-local phase folder,
   `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\meeting\`, never under a project's
   `progress\` folder, and have the reading written there too.
   (same file, "### When the change comes from a meeting")
10. In a project with quarantine on, keep both under `%USERPROFILE%\.keel\quarantine\<project>\`
    instead. (same file, "### When the change comes from a meeting")
11. Never put either in a tracked folder: the transcript names everyone in the room, and the
    reading says who said what. (same file, "### When the change comes from a meeting")
12. Step 2: list the sources before the helper runs, checking every meeting against three kinds.
    (same file, "### When the change comes from a meeting")
13. The code: the code the meeting is about, each repo `keel.json` registers, and the project
    folder's own code. (same file, "### When the change comes from a meeting")
14. The tickets: the project's tracker, as `tracker` in `keel.json` declares it, and any ticket
    system the operator points at for this meeting.
    (same file, "### When the change comes from a meeting")
15. Ask the operator which ticket systems the meeting concerns if they have not said.
    (same file, "### When the change comes from a meeting")
16. Hand the tickets to the helper as an export file put in the `meeting\` folder, or as a
    read-only command it may run. (same file, "### When the change comes from a meeting")
17. List a ticket source that neither reaches anyway, so its cells say `could not check` with the
    reason. (same file, "### When the change comes from a meeting")
18. The project's own records: the spec, the charter and goals, and the delivery records of the
    work the meeting is about. (same file, "### When the change comes from a meeting")
19. Write the list into the brief: the request will usually name only the transcript, and a source
    left off the list is one the reading never checks.
    (same file, "### When the change comes from a meeting")
20. Step 3: read tickets as claims to check, never as the plan's truth.
    (same file, "### When the change comes from a meeting")
21. A ticket that contradicts what the meeting was told is a finding to put to the operator; it
    does not amend the plan by itself. (same file, "### When the change comes from a meeting")
22. A ticket that agrees does not outrank the project's own records (charter P10).
    (same file, "### When the change comes from a meeting")
23. Step 4: dispatch the reading: fill `keel-run-phase/templates/TRANSCRIPT_BRIEF.md` and hand it
    to a fresh helper at the re-plan's gate 2, between `dispatch-open -Phase W<n>.<p> -Name
    "transcript reader"` and `dispatch-close` with the same name.
    (same file, "### When the change comes from a meeting")
24. The helper returns one row for every decision and every statement of fact said in the meeting,
    with one cell per source. (same file, "### When the change comes from a meeting")
25. Step 5: re-take every cell you act on, of every value.
    (same file, "### When the change comes from a meeting")
26. Re-read the quote of each `agrees` and `contradicts` cell at its source.
    (same file, "### When the change comes from a meeting")
27. Re-run the search a `says nothing` cell names, with a positive control.
    (same file, "### When the change comes from a meeting")
28. Try each `could not check` source yourself. (same file, "### When the change comes from a meeting")
29. A false `says nothing` passes any check that reads only the `contradicts` cells, see "Material
    keel produced is re-measured before you act on it" in `keel-orchestrator/SKILL.md`.
    (same file, "### When the change comes from a meeting")
30. Step 6: put each proposed change to the operator, contradictions first, as "Asking the human"
    in `keel-orchestrator/SKILL.md` describes. (same file, "### When the change comes from a meeting")
31. Land each approved change by a route that exists, at the re-plan's own gates as amend mode
    lands any change. (same file, "### When the change comes from a meeting")
32. The amended spec (scope, phases, checks, run order) is its implement step.
    (same file, "### When the change comes from a meeting")
33. The state writes (`revise-goal`, `revise-phase -Due`, `order`, `add-workstream` for new work)
    are its enact step, once the operator approves at its human gate, never at gate 2.
    (same file, "### When the change comes from a meeting")
34. Record a change keel holds no field for, such as a budget, as a dated Decision row in the spec
    or the charter. (same file, "### When the change comes from a meeting")
35. Label every row this route writes as any Decision row is labelled: decided by the operator, who
    approved it when it was put to them, with the date of that approval, and never by who proposed
    it in the meeting. (same file, "### When the change comes from a meeting")
36. Never register a second re-plan of the workstream this re-plan belongs to: the wrapper refuses
    it, and the change belongs in this one. (same file, "### When the change comes from a meeting")
37. Step 7: cite the meeting by its date and the transcript's timestamp, never by who attended or
    who said what, in every committed record: a Decision row, the spec, the delivery record, the
    handoff. (same file, "### When the change comes from a meeting")
38. Who said what stays in the reading on this machine, and text that leaves the project names no
    one, see "Text that leaves the project names no one, and marks what the session proposed" in
    `keel-orchestrator/SKILL.md`. (same file, "### When the change comes from a meeting")

From `keel-run-phase/templates/TRANSCRIPT_BRIEF.md`:

39. It is the prompt for a fresh subagent that reads a meeting transcript against a fixed list of
    sources, for a re-plan that amends the plan from a meeting.
    (`keel-run-phase/templates/TRANSCRIPT_BRIEF.md`, before the first heading)
40. Why a helper (charter P5): the session that will judge the reading should not also produce it,
    and the searches behind every cell happen in the child's context and die there.
    (`TRANSCRIPT_BRIEF.md`, before the first heading)
41. The sources table is filled before dispatch, by the session: a source left off it is a source
    nobody checks. (`TRANSCRIPT_BRIEF.md`, before the first heading)
42. Fill every `{{...}}` and delete the comments: a brief with a gap is a brief that gets a guess.
    (`TRANSCRIPT_BRIEF.md`, before the first heading)
43. The helper reads one transcript, checks what was said against the fixed list of sources,
    reports what each source says about each item, and does not decide what the plan should become.
    (`TRANSCRIPT_BRIEF.md`, before the first heading)
44. Slot: the transcript's absolute path, in the `meeting\` folder or the quarantine store.
    (`TRANSCRIPT_BRIEF.md`, "## The transcript")
45. Slot: the meeting date, `yyyy-MM-dd`. (`TRANSCRIPT_BRIEF.md`, "## The transcript")
46. Slot: the sources table, one column of the reading per source, in the table's order, with
    columns Source, Kind, and Where it is or how to read it.
    (`TRANSCRIPT_BRIEF.md`, "## The sources")
47. A `code` source is given by the absolute path to the repo or the files.
    (`TRANSCRIPT_BRIEF.md`, "## The sources")
48. A `tickets` source is given by the absolute path to an export, or the read-only command.
    (`TRANSCRIPT_BRIEF.md`, "## The sources")
49. A `records` source is given by the absolute paths to the spec, the charter and goals, the
    delivery records. (`TRANSCRIPT_BRIEF.md`, "## The sources")
50. Slot: the plan items a row may touch: workstream and phase ids with their titles, goal ids with
    their text, and any date or figure the plan names, or `none listed`.
    (`TRANSCRIPT_BRIEF.md`, "## The plan items")
51. The helper writes one row for every decision and every statement of fact said in the meeting,
    not only the ones a decision rests on. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
52. A statement of fact is anything said as true about the work, the product, the code, a date or a
    cost; when unsure whether something counts, it gets a row.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
53. Column Timestamp: the transcript's timestamp for the item, as the transcript writes it.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
54. Column Kind: `decision` or `statement of fact`. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
55. Column What it says: one sentence, close to the transcript's words.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
56. Column Speaker: who said it, as the transcript names them; a speaker is named there and nowhere
    else, because the reading stays on this machine. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
57. Column Plan item: the item from the list that it touches, or `none`.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
58. One cell per source, in the sources table's order, each beginning with exactly one of four
    labels. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
59. Label `agrees`: then the words read that agree, quoted, and where.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
60. Label `contradicts: "<quote>" (<where>)`: the source's own words copied exactly, and the file
    and heading, or the ticket's id. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
61. Label `says nothing`: then the search run or the files read, so it can be re-run.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
62. Label `could not check: <why>`: the source could not be read, and why.
    (`TRANSCRIPT_BRIEF.md`, "## What to produce")
63. Every cell names what was read or the search run, and no cell is left blank: a source not got
    to is `could not check`, with the reason. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
64. Slot: the absolute path to `reading.md`, in the same `meeting\` folder or quarantine store as
    the transcript; the reading is one markdown table with those columns in that order, then a line
    `Rows: <n>`. (`TRANSCRIPT_BRIEF.md`, "## What to produce")
65. `says nothing` is a claim of absence, so it carries a positive control: the same source searched
    by the same means for a term known to be there, with that search and what it found written into
    the cell; without one it may only mean "not searched".
    (`TRANSCRIPT_BRIEF.md`, "## What "says nothing" requires")
66. The helper returns the reading's path, its number of rows, and the timestamp of each row holding
    a `contradicts` cell; not the reading itself, and not its searches.
    (`TRANSCRIPT_BRIEF.md`, "## Return to the caller")
67. The helper does not load or invoke any `keel-*` skill. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
68. The helper does not edit, create or delete anything, except the reading's path and a scratch
    file in the scratch folder, a slot filled with
    `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`, which is on this machine only,
    never under a project's `progress\` folder. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
69. The helper does not write to `%USERPROFILE%\.keel\`, except in those two places, or run
    `keel-state.ps1`. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
70. The dispatching session compares the project folder, every repo it uses and the top level of
    the phase folder before and after the helper runs, and a file written there, other than the
    reading, can be recorded against the helper by name. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
71. The helper does not propose changes to the plan, rank the items or say which matter: the
    session puts each one to the operator. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
72. The helper does not write a speaker's name anywhere but the reading's Speaker column, its
    return included. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
73. The helper does not treat a ticket as the truth about the plan: it reports what it says, as for
    any other source. (`TRANSCRIPT_BRIEF.md`, "## Do NOT")
74. With quarantine on, the helper's return includes no identifying personal information; the
    transcript and the reading are in the quarantine store; every control uses synthetic values,
    never a real identifier, account number, address or name; and no real identifying value is
    written anywhere outside the quarantine, any scratch file included.
    (`TRANSCRIPT_BRIEF.md`, "## Do NOT")

From the given files, on this occasion:

75. On a re-plan from a meeting, the reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`,
    bracketed like any other dispatch, as "When the change comes from a meeting" in
    `keel-plan-workstream/SKILL.md` says. (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
76. A helper is started with the Agent tool, as type `keel-workflow:keel-helper`, or the default
    type where that one is not offered; its prompt is the brief's absolute path and a value for
    each slot, under the slot's own label, never the brief's text.
    (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
77. Bracket every dispatch: `dispatch-open` before the brief is handed over, and `dispatch-close`
    with the same name when the helper returns. (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
78. When a close names paths, name each one in the gate's artifact, and leave each file in place
    until the operator says what to do with it; a clean close prints nothing.
    (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
79. Every `dispatch-write` friction entry on the phase is presented with the change set at the
    human gate. (`keel-run-phase/SKILL.md`, "## Gate 6 — human")
80. A fresh subagent's report and the corrections it proposes are keel-produced material: each
    checkable claim acted on is re-taken from the thing it describes, with a positive control of
    its own. (`keel-orchestrator/SKILL.md`, "## Material keel produced is re-measured before you act on it")
81. STOP and ask the human, in plain text, for anything about scope, cost, risk, irreversibility,
    or a person, and for anything that would contradict a recorded Decision.
    (`keel-run-phase/SKILL.md`, "## Gate 2 — investigate")
82. Each question put to the operator is one question at a time, as plain text, with every
    identifier expanded, the stake first, irreversibility named, and each claim measured or
    labelled unmeasured, built from `DECISION_BRIEF.md`.
    (`keel-orchestrator/SKILL.md`, "## Asking the human — the question must be answerable without
    keel's vocabulary")
83. Text that a phase publishes outside the project names no one and attributes no decision, wish,
    proposal, agreement or statement to anyone; the project's own records and commit messages are
    not governed by that rule. (`keel-orchestrator/SKILL.md`, "## Text that leaves the project names
    no one, and marks what the session proposed")
84. With `quarantine` true in `keel.json`, every document is treated as potentially identifying
    until proven otherwise, and redacted at extraction (charter P23).
    (`using-keel/SKILL.md`, "## Step 2 — read `keel.json` before anything else")
85. Work is placed in the order with `keel-state.ps1 order`, and `references/replanning.md` is read
    before doing so. (`keel-orchestrator/SKILL.md`, "## Step 3.5 — the plan changed (re-planning
    mid-workstream)")

What the files do not answer: what the wrapper prints when it refuses a second re-plan (no exit
code is given for it in the files read), and the forms of the `order` verb, which are in
`keel-orchestrator/references/replanning.md`, not opened.

## Part 4 - the lines before the first heading of `keel-plan-workstream/SKILL.md`

No further file was opened for this part. The lines before the first heading are a front-matter
block between two `---` marker lines, holding two fields, `name:` and `description:`, then a blank
line. The markers and the blank line state nothing. Every item below was read in
`keel-plan-workstream/SKILL.md`, before the first heading; items 2 to 14 are in the `description:`
line, in its order.

1. The `name:` line: the skill is named `keel-plan-workstream`.
2. It turns an intent or tracker card into a keel workstream spec plus the prompt of the NEXT
   runnable phase.
3. It writes that prompt and only that one.
4. Every later prompt is written by `keel-run-phase` as its predecessor delivers.
5. It writes `plan/workstreams/W<n>_name.md`.
6. It writes `plan/prompts/W<n>.<p>-prompt.md`.
7. It is dispatched by `keel-orchestrator` only.
8. It is never a session entry point, even on "plan this", "write me a spec" or "break this into
   phases".
9. It also amends a workstream in flight that proves shaped wrong.
10. It refuses to plan without live re-measurement of every factual premise of the ask.
11. Every phase gets a declared actor (agent / self / external).
12. Every phase gets numbered checks that must each be able to fail.
13. Every phase gets a declared run order.
14. The human approves the spec before the prompt is written.
