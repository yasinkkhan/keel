# Reader A - answers

How to read the source marks. Each item ends with its source in square brackets: the file, then the
heading it stands under, quoted as written (a dash inside a quoted heading is the file's own). Short
names for the files:

- PW = `keel-plan-workstream/SKILL.md`
- PC = `keel-project-context/SKILL.md`
- DOC = `keel-project-context/references/documentation.md`
- SPEC = `keel-plan-workstream/templates/SPEC_TEMPLATE.md`
- FCP = `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`
- PPT = `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md`

One file beyond the nine given was opened in Part 1: DOC. The line that sent me is in PC under
"How the documentation accumulates": "Which writer puts what where, and how a docs root is declared,
is in `references/documentation.md`: read it before writing or judging a page under a project's docs
root", and the section "What a current-state page may say" says "In `references/documentation.md`,
read on the same occasion." I opened it for the question about what a docs page may say. Items taken
from it are marked DOC, so they can be told apart from what PC itself says.

Files PW names and that I did not open in Part 1: `references/amend.md` (PW says a re-plan phase
reads it before amending a workstream in flight; in Part 1 I am a planning phase, not a re-plan) and
`references/meeting.md` (read before a meeting transcript is read; no meeting is in play).

# Part 1

## About `keel-plan-workstream/SKILL.md`

### 1. What is re-measured before a spec is written?

1. The skill refuses to plan without live re-measurement of every factual premise of the ask. [PW, before the first heading (the `description:` line)]
2. Refuse to plan from the ask alone: re-measure every factual premise, now. [PW, "Step 1 — ground before you plan"]
3. Where the ask says a file is broken: open it. [PW, "Step 1 — ground before you plan"]
4. Where the ask says something is missing (the example is "the 2023 statements are missing"): look in the folder, and list a year you know is there, as a positive control (charter P7). [PW, "Step 1 — ground before you plan"]
5. That control varies the source and holds the instrument, which is right for a claim about contents; for a claim about reachability the instrument must vary; see "A control varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`. [PW, "Step 1 — ground before you plan"]
6. Where the ask cites a figure from a document: re-derive it. [PW, "Step 1 — ground before you plan"]
7. Where the ask is a signal: its filed text is one of those documents; re-measure it against the thing it describes before quoting it, and record what you got. A signal can be wrong about its own subject. [PW, "Step 1 — ground before you plan"]
8. A factual claim about a primary source that the planner writes first, one that was nobody's premise, is measured against that source before the spec is written, and recorded in section 1 as a premise would be. [PW, "Step 1 — ground before you plan"]
9. A prior phase's delivery record, and what the spec says of it, stand on the same footing as a signal's filed text; see "Material keel produced is re-measured before you act on it" in `keel-orchestrator/SKILL.md`. [PW, "Step 1 — ground before you plan"]
10. Write what you measured, and what you did not read, into section 1. [PW, "Step 1 — ground before you plan"]
11. A premise you could not check is recorded as unchecked, not dropped. [PW, "Step 1 — ground before you plan"]
12. When a re-measurement refutes the filed premise, ask the person who filed it, before the judgement document is written and not at the enact preview. [PW, "Step 1 — ground before you plan"]
13. The reason given: a refutation is evidence about the words, not about the defect they were reaching for; the filer knows how often it happened, in which other project, and why it was worth filing. [PW, "Step 1 — ground before you plan"]
14. Every signal record names the project and the machine it was filed from (how the filer is found). [PW, "Step 1 — ground before you plan"]
15. Put the refutation to the filer and record their answer in the verdict as evidence, beside the measurement, whether or not it moves the verdict. [PW, "Step 1 — ground before you plan"]
16. Where the filer is not reachable, say so in the verdict. [PW, "Step 1 — ground before you plan"]
17. That question is asked as "Asking the human — the question must be answerable without keel's vocabulary" in `keel-orchestrator/SKILL.md` says. [PW, "Step 1 — ground before you plan"]
18. If grounding contradicts the ask, stop and say so: that is worth more than a spec built on the original premise. [PW, "Step 1 — ground before you plan"]
19. Then look for work this needs: run `tree` and list the workstreams still open, those serving the same goal first. [PW, "Step 1 — ground before you plan"]
20. In a project that shares its progress, name whose they are, by the `owner:` on their unfinished phases. [PW, "Step 1 — ground before you plan"]
21. Ask the operator whether the new work needs any of them delivered first: keel records a need someone declared and never guesses one. [PW, "Step 1 — ground before you plan"]
22. Each need goes on the first phase that needs it (`add-phase -Needs`, Step 5); one that holds the whole workstream, its planning included, goes on the workstream (`revise-workstream -Needs`). [PW, "Step 1 — ground before you plan"]
23. A workstream that needs another's output can still be planned now, in outline: its first phase carries the need, and that phase's prompt is written after the needed work delivers, by the session that delivers it (`keel-run-phase` gate 8, "Write the next phase's prompt"; `keel-close-workstream` Step 1). [PW, "Step 1 — ground before you plan"]
24. The workstream number is measured too, before the spec is written: run `keel-state.ps1 tree`; the number is the highest workstream number on disk plus 1; "Measure it", because numbers get skipped, so "count + 1" is wrong. [PW, "Step 2 — number it"]
25. Register it before writing the spec, so the number in the filename is the real one: `keel-state.ps1 add-workstream -Id W<n> -Title "<title>" -Parent <E<n>|root> -Goals G1[,G2]`. [PW, "Step 2 — number it"]
26. In a project that has placed its workstreams the workstream is already registered, with its planning phase `W<n>.0`, before this skill runs as that phase's procedure; do not register it again. [PW, "Step 2 — number it"]
27. `-Goals` is mandatory (exit 98). If no goal can be named, either the goal is missing from the charter or the work should not be happening yet. [PW, "Step 2 — number it"]
28. Which of the two it is, is the operator's call: put it to them with what the charter's goals say and what this work would add; see "An earlier decision is a tradeoff to show, not a rule to enforce" in `keel-orchestrator/SKILL.md`. [PW, "Step 2 — number it"]
29. Section 1 (The finding) holds what is wrong or wanted, measured, with the date, and every absence claim carries its positive control. [PW, "Step 3 — write the spec"]
30. Prohibition: do not plan without grounding; no spec ships whose section 1 is recalled rather than measured. [PW, "Must not"]

Not answered by the file: it gives no command for the re-measurements themselves beyond `tree`; each is "open it", "look", "re-derive it".

### 2. What does the spec hold?

1. The skill turns an intent or tracker card into a workstream spec plus the next runnable phase's prompt, and writes `plan/workstreams/W<n>_name.md` and `plan/prompts/W<n>.<p>-prompt.md`. [PW, before the first heading (the `description:` line)]
2. Every phase gets a declared actor (agent / self / external), numbered checks that must each be able to fail, and a declared run order. [PW, before the first heading (the `description:` line)]
3. A workstream is independently deliverable: when its phases are done, something is finished and could be handed over. It contains only phases, never other workstreams (charter P17). [PW, "Plan a workstream"]
4. The spec is written from `templates/SPEC_TEMPLATE.md`, to `plan/workstreams/W<n>_name.md`. [PW, "Step 3 — write the spec"]
5. Section numbering and order are fixed: readers navigate by number, and prompts cite "§5 Phase W4.2". [PW, "Step 3 — write the spec"]
6. Section 1, The finding: what is wrong or wanted, measured, with the date; every absence claim carries its positive control. [PW, "Step 3 — write the spec"]
7. Section 1 also holds what was measured and what was not read, with a premise that could not be checked recorded as unchecked. [PW, "Step 1 — ground before you plan"]
8. Section 2, Scope decision: what this workstream deliberately does not repair, argued. An exclusion the operator could plausibly want done is put to them before section 2 records it. [PW, "Step 3 — write the spec"]
9. Section 2 also records, for a check nobody can run that was dropped, that this is unverified. [PW, "Checks that can fail"]
10. Section 3, Decisions: `D1..Dn`. Amendments are appended as new dated rows, never edits. [PW, "Step 3 — write the spec"]
11. Each Decision row says who decided it, with the label `SPEC_TEMPLATE.md`'s Decisions comment names. [PW, "Step 3 — write the spec"]
12. A Decision row that would rule out an option the operator could plausibly want is put to them before it is written. [PW, "Step 3 — write the spec"]
13. In a project that shares its progress (`"progress": "repo"` in `keel.json`) the label names which operator: "Decided by the operator", followed by the display name and person id from `progress/people/<id>.json` of the person who answered. [PW, "Step 3 — write the spec"]
14. Section 4, Phase table: each phase independently deliverable, each with an actor, each naming where its answer lands (`SPEC_TEMPLATE.md` defines the column): a check can only be written against a named artifact. [PW, "Step 3 — write the spec"]
15. A spec written before that column existed stays valid. [PW, "Step 3 — write the spec"]
16. Section 5, Phases in detail: where the checks live. [PW, "Step 3 — write the spec"]
17. Both asks of the operator (the exclusion and the decision row) follow "An earlier decision is a tradeoff to show, not a rule to enforce" in `keel-orchestrator/SKILL.md`. [PW, "Step 3 — write the spec"]
18. An actor for each phase, one of `agent` (Claude can do it and verify it; evidence is command output and patches), `self` (only the human can: a portal, a signature, a phone call, moving money; evidence is an artifact you point at), `external` (someone else does it; evidence is the received deliverable; expect long `waiting`). [PW, "The actor is a planning decision, not a detail"]
19. The real blockers (a KYC submission, an audit, a signature) are phases with numbers, actors and due dates; do not plan a project as though it were all `agent` work. [PW, "The actor is a planning decision, not a detail"]
20. Whether to bring in a third party is the operator's call: before planning an `external` phase that would engage and pay someone, or a Decision that rules out doing it themselves, ask them, or cite the charter row where they already said. [PW, "The actor is a planning decision, not a detail"]
21. Sequence for turnaround, not for tidiness: an `external` phase with a three-week turnaround usually runs first. [PW, "The actor is a planning decision, not a detail"]
22. Each phase's numbered checks, `W<n>.<p>-C1`, `-C2`, ..., each falsifiable and naming the observable that decides it. [PW, "Checks that can fail"]
23. Beside a check written from a recorded Decision, goal or scope exclusion, its source, as `(from D3)`. [PW, "Checks that can fail"]
24. For a check that proves an absence, the named positive control. [PW, "Checks that can fail"]
25. Where a human must run a check, the spec says so, at planning time. [PW, "Checks that can fail"]
26. A `post-enact` declaration on a check whose evidence cannot exist before the enact act, with the reason written beside it, at planning time. [PW, "Checks that can fail"]
27. Each check's stated procedure that decides it. [PW, "Checks that can fail"]
28. For a check whose scope spans more than one file, its per-file counts, written into the check. [PW, "Checks that can fail"]
29. A fixed commit or a tag in each check or control, never `HEAD` or a branch; or words such as "the working tree at verify" where the check reads what the phase produces. [PW, "Checks that can fail"]
30. A check over what a document says states that it leaves that document out of the files it searches. [PW, "Checks that can fail"]
31. A control that depends on the working tree, the index or the current branch says so, and says what ends that state. [PW, "Checks that can fail"]
32. Where a phase ships prose asserting facts about the change, one check that covers those assertions and names which ones. [PW, "Checks that can fail"]
33. In each phase's section 5 block, in the slot `SPEC_TEMPLATE.md` carries for it, the mapping of each thing the phase's row demands the phase produce to the check that decides it. [PW, "The check set covers what the row demands"]
34. In that mapping, a demand with no check is written in as `uncovered`, with one line saying why that is acceptable; never deleted, never folded into a neighbouring row. [PW, "The check set covers what the row demands"]
35. In that mapping, a constraint is left out of the enumeration, and the check that enforces one is recorded as covering no requirement. [PW, "The check set covers what the row demands"]
36. The run order, stated explicitly in the phase table, with the reason when it is not numeric order; the wrapper enforces uniqueness per workstream (exit 92), setting aside only a `handed-over` phase, whose successor takes its order. [PW, "Run order is declared, never inferred"]
37. A due date only where a date is real (`-Due`): an invented one trains you to ignore the `OVERDUE:` line. [PW, "Step 5 — register the phases"]
38. The spec stays whole and up front: the phase table, the declared run order and every numbered check, as Step 4 requires. [PW, "Step 6 — the next phase's prompt, and only that one"]
39. Prohibitions on its content: no phase with no actor, and not everything defaulted to `agent`; no check that cannot fail; run order not inferred from phase numbers; a Decision row is never edited, only appended to; no child workstream of another workstream (that is an epic, charter P17). [PW, "Must not"]

### 3. What makes a check able to fail?

1. Numbered checks must each be able to fail. [PW, before the first heading (the `description:` line)]
2. Each check must be falsifiable and name the observable that decides it. [PW, "Checks that can fail"]
3. The bad example: "the ledger is correct". The good example: every transaction in the bank CSV appears exactly once in the ledger file, checked by row count and by summing debits, both compared against the bank's own year-end total, with a positive control (a deliberately duplicated row is detected by the same query). [PW, "Checks that can fail"]
4. A check written from a recorded Decision, goal or scope exclusion names it, as `(from D3)`, so that when the operator amends that decision the checks it carries are found in the same answer. [PW, "Checks that can fail"]
5. If it proves an absence, name the positive control. [PW, "Checks that can fail"]
6. A check decided by a text search must match text that cannot be there unless the deliverable is. A keyword can land in a heading or in the rationale the change itself added, so hits prove the file was edited, not that it says the right thing. [PW, "Checks that can fail"]
7. A control that finds nothing at HEAD proves only that the text is new; the control that counts discriminates against a plausible wrong implementation, not against the empty one. [PW, "Checks that can fail"]
8. If a human must run it, say so in the spec, at planning time, not at verify time. [PW, "Checks that can fail"]
9. A check nobody can run is not a check: say what would make it runnable, or drop it and record in section 2 that this is unverified. [PW, "Checks that can fail"]
10. A check whose evidence the `enact` gate produces cannot be decided at `verify`, which runs earlier; that evidence belongs in the delivery record, written after the act. [PW, "Checks that can fail"]
11. The one exception is a declaration: where the evidence cannot exist earlier (the issue number a filing returns, a remote that answers only once the push has landed), the check stays in the list, declared `post-enact` with the reason written beside it, at planning time. [PW, "Checks that can fail"]
12. At `verify` a `post-enact` check is recorded `INCONCLUSIVE` by that declaration, and the delivery record answers it. A phase carrying one still comes back `INCONCLUSIVE` overall, so declare the check that cannot be moved, and move the one that can. [PW, "Checks that can fail"]
13. A control must exercise the same pattern as the claim it supports: a control proving the search ran leaves untested whether the pattern could match. The text-search rule governs the check's pattern; this one the control's. What a control must vary is in "A control varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`. [PW, "Checks that can fail"]
14. A check asserting a literal must be run against the drafted deliverable text before the `plan` gate is recorded, and matched whitespace-flattened: reasoning that the string is there is not matching it, and hard-wrapping puts line breaks inside the phrase. [PW, "Checks that can fail"]
15. A check must state the procedure that decides it, and the `plan` gate asks whether that procedure could reach a violation of what the check's own prose forbids, not merely whether it could return FAIL, including any hazard in running it. [PW, "Checks that can fail"]
16. A check's assertion must describe the state the fix produces, never the mechanism the fix removes: a check written against the defect's own machinery cannot pass once the fix removes it, and the criterion then gets quietly restated in the verifier's brief, after the `plan` gate closed on the original wording. [PW, "Checks that can fail"]
17. Two checks in one phase must be satisfiable together, and the `plan` gate tests that by naming one artifact that would satisfy both; if no single deliverable satisfies both, one is wrong now, not at `verify`. This is distinct from the pairing the control rule endorses, where two checks demand opposite verdicts from one command over different inputs. [PW, "Checks that can fail"]
18. A completeness check over a population defined by a judgement and graded by a fresh reader is written closed-world, or the `plan` gate names how it could reach PASS. Where membership is a reading call, "nothing meeting this definition is left unlisted" gives an independent reader no point to stop. [PW, "Checks that can fail"]
19. Closed-world means every member of a named list is answered, and a miss a reader finds is recorded and answered, not failed. Tightening the definition does not repair it. [PW, "Checks that can fail"]
20. A check whose scope spans more than one file (named, a directory, or a glob) is run against each of them before the `plan` gate is recorded, and its per-file counts are written into the check. A non-zero total is satisfiable by one file, and a directory or glob hides that better than a list. [PW, "Checks that can fail"]
21. Where a file returns zero, decide at planning time whether the pattern is wrong or that file was never going to carry the text. The procedure rule asks whether a violation could be detected at all; this one asks where the procedure was pointed. [PW, "Checks that can fail"]
22. When a phase ships prose that asserts facts about the change (a delivery record, a cover letter, a release note), one check covers those assertions and names which ones. Name the claims, not the document: "the entry is accurate" cannot fail; "each of the three quantities in the entry matches the output of the command cited beside it" can. [PW, "Checks that can fail"]
23. A check over a document's factual claims is scoped by the class of claim it covers, never by what the author chose to quote, mark or list, and its instrument extracts the subject from the published artifact, not from a list kept beside it. State the class, such as "every sentence asserting shipped behaviour", so the checked set and the published set cannot diverge. [PW, "Checks that can fail"]
24. A check or a control names a fixed commit or a tag, never `HEAD` or a branch: a check is written at planning and run phases later, after the repository has moved, so `HEAD` then names a tree its author never measured. [PW, "Checks that can fail"]
25. Where a check has to read what the phase produces, it says so in words, such as "the working tree at verify", and its control is taken on something the phase itself creates. [PW, "Checks that can fail"]
26. A check over what a document says leaves that document out of the files it searches, and says so: a search that includes the document finds the document's own sentence, so the check passes whatever the document says, and most cleanly on a sentence that was made up. [PW, "Checks that can fail"]
27. A control that depends on the working tree, the index or the current branch says so, and says what ends that state; such a control stops telling the cases apart once the state ends (for example when the file it relied on being untracked is committed). Prefer a control over something the phase creates itself. [PW, "Checks that can fail"]
28. The phase that uses a marked control runs it again at its ground gate and does not rely on the output the spec states. [PW, "Checks that can fail"]
29. A check can only be written against a named artifact (why the phase table names where each answer lands). [PW, "Step 3 — write the spec"]
30. The rules above govern whether one check can fail; none asks whether the checks together cover what the phase was asked to produce. A check set derived from the author's output cannot find what the author omitted. [PW, "The check set covers what the row demands"]
31. A check written after seeing results cannot fail (why every numbered check is in the spec up front). An amendment the operator makes to a decision, carrying the checks written from it, is not a check rewritten after seeing results. [PW, "Step 6 — the next phase's prompt, and only that one"]
32. Prohibition: do not write a check that cannot fail. "Looks right" is not a check. [PW, "Must not"]

### 4. What happens once the spec is approved?

1. The human approves the spec before the prompt is written. [PW, before the first heading (the `description:` line)]
2. The rows are registered at the planning phase's enact step, after the operator has approved them at its human gate together with the spec. [PW, "Step 5 — register the phases"]
3. That approval is the one confirmation; do not ask again. [PW, "Step 5 — register the phases"]
4. The command: `keel-state.ps1 add-phase -Phase W<n>.<p> -Scope "<scope>" -Actor <agent|self|external> -RunOrder <int> [-Repos <csv>] [-Due <yyyy-MM-dd>] [-PromptPath plan/prompts/W<n>.<p>-prompt.md] [-Needs <ids>]`. [PW, "Step 5 — register the phases"]
5. `-Needs` takes the phases (`W4.2`) or whole workstreams (`W4`) the operator said this phase needs delivered first, from Step 1; `status` does not name the phase as next until they are. [PW, "Step 5 — register the phases"]
6. A preference for what runs first inside this workstream is a run order, not a need. [PW, "Step 5 — register the phases"]
7. Never auto-apply: a mis-parse of a spec that lands in the state file outranks the conversation. [PW, "Step 5 — register the phases"]
8. `-Due` only where a date is real: an invented one trains you to ignore the `OVERDUE:` line. [PW, "Step 5 — register the phases"]
9. In every git project the approved plan is committed locally and reported, under "Whether to ask, or to act and report — reversibility decides" in `keel-orchestrator/SKILL.md`. [PW, "Step 5 — register the phases"]
10. In a project that shares its progress through its repo it is also pushed at once, and the push reported, not previewed: the spec, the registered workstream and phases under `progress/`, and the prompt once Step 6 writes it. [PW, "Step 5 — register the phases"]
11. A workstream or phase number is taken by whoever pushes it first; one taken twice is a git conflict at the second pull, and the later planner renumbers. [PW, "Step 5 — register the phases"]
12. The wrapper never pushes; this step does. [PW, "Step 5 — register the phases"]
13. In such a project each phase is planned with an owner: `add-phase -Owner <person id>`, the planner when it is left out. Only the owner may run the phase (exit 88), so name the person who will. [PW, "Step 5 — register the phases"]
14. Work two people would share is planned as two phases, one each. [PW, "Step 5 — register the phases"]
15. A hand-over's successor is committed and pushed at once too, by whoever ran `hand-over`: until then its new owner cannot see it. [PW, "Step 5 — register the phases"]
16. Only after the human approves the spec: write exactly one phase prompt, the next runnable phase's by the declared run order, from `templates/PHASE_PROMPT_TEMPLATE.md`, to `plan/prompts/W<n>.<p>-prompt.md`. [PW, "Step 6 — the next phase's prompt, and only that one"]
17. Every later phase's prompt is written by `keel-run-phase` at its `record` gate, when the phase before it delivers, and registered with `keel-state.ps1 revise-phase -PromptPath`. [PW, "Step 6 — the next phase's prompt, and only that one"; also the `description:` line, before the first heading]
18. The spec stays whole and up front: the phase table, the declared run order and every numbered check. A prompt is a brief for a fresh session and commits nobody to anything. [PW, "Step 6 — the next phase's prompt, and only that one"]
19. A phase prompt is written for a fresh session that has never seen this conversation. It names paths, commands and checks. It never says "as we discussed". [PW, "Step 6 — the next phase's prompt, and only that one"]
20. In amend mode the same rule holds: write the next runnable phase's prompt if it does not already have one, and no others. [PW, "Step 6 — the next phase's prompt, and only that one"]
21. The spec and the prompt stale the document index: rebuild it in the same commit, in amend mode too. The order and the staging rule are in "Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md`; the command is under "Rebuilding the index" in `keel-project-context`. [PW, "Step 6 — the next phase's prompt, and only that one"]
22. This session makes that commit once the operator has approved the spec and the prompt is written, and reports it. [PW, "Step 6 — the next phase's prompt, and only that one"]
23. A phase that needs another workstream's output gets its prompt after the needed work delivers, by the session that delivers it. [PW, "Step 1 — ground before you plan"]
24. Prohibition: do not generate the phase prompt before the human approves the spec, or generate more than the one. [PW, "Must not"]
25. Prohibition: do not implement anything. This skill ends at the one prompt. [PW, "Must not"]

### 5. What does a re-plan do?

What PW itself says, which is all a planning-phase session reads:

1. The skill also amends a workstream in flight that proves shaped wrong. [PW, before the first heading (the `description:` line)]
2. A re-plan phase (kind `replan`) follows `references/amend.md`: read it before amending a workstream in flight. [PW, "Amend mode"]
3. One decision the operator amends inside a running phase is not amend mode. [PW, "Amend mode"]
4. A re-plan whose change comes from a meeting transcript follows `references/meeting.md`: read it before the transcript is read. [PW, "When the change comes from a meeting"]
5. Neither the transcript nor its reading enters a tracked folder. [PW, "When the change comes from a meeting"]
6. In amend mode the one-prompt rule holds: write the next runnable phase's prompt if it does not already have one, and no others. [PW, "Step 6 — the next phase's prompt, and only that one"]
7. In amend mode too, the spec and the prompt stale the document index, which is rebuilt in the same commit. [PW, "Step 6 — the next phase's prompt, and only that one"]
8. Decisions are amended by appending new dated rows, never by editing a row. [PW, "Step 3 — write the spec"; "Must not"]
9. An amendment the operator makes to a decision, carrying the checks written from it, is not a check rewritten after seeing results. [PW, "Step 6 — the next phase's prompt, and only that one"]

PW does not say what the steps of a re-plan are; it sends a re-plan session to `references/amend.md`. I did not open that file in Part 1, because here I am a planning phase and the line says to read it "before amending a workstream in flight". See the supplement in Part 2.

## About `keel-project-context/SKILL.md`

### 1. What does grounding read, and from where?

1. The skill is the grounding router for the active project, resolved from the working directory. [PC, before the first heading (the `description:` line)]
2. It is the read-only way to answer "what does this project already know": its goals, what the charter decided, which workstream covers an area, what a delivery record or a reference file says. [PC, before the first heading (the `description:` line)]
3. It is the mandatory grounding step before planning or running a phase, and serves read-only questions about a project. [PC, before the first heading (the `description:` line)]
4. It is how a session finds the relevant part of a project's documents without reading all of them; it does not do work. [PC, "Project context"]
5. The one rule: a document says what was true when written, never what is true now. [PC, "The one rule that makes this trustworthy"]
6. Goals, what was decided, why something is out of scope: answered from documents. [PC, "The one rule that makes this trustworthy"]
7. What phase is next, what is waiting and on whom, what is overdue, whether a workstream is delivered: answered from `keel-state.ps1 status`, never a document. [PC, "The one rule that makes this trustworthy"]
8. Whether a file still says something, whether a balance is still a value: measure it now. [PC, "The one rule that makes this trustworthy"]
9. A spec's phase table is the plan; `status` is the record. When they disagree, that disagreement is the finding, surfaced and not resolved in favour of whichever was read last (charter P10). [PC, "The one rule that makes this trustworthy"]
10. Always read, every time: `keel.json` - git, tracker, quarantine. These change how every other skill behaves, and `quarantine: true` changes what may be repeated back. [PC, "Tier 0 — always read, every time"]
11. Always read, every time: `CHARTER.md` - the sections headed "What this is", "What "done" means", "Scope boundary" and "Goals". [PC, "Tier 0 — always read, every time"]
12. Those sections are cited by heading and not by number, because charters written at different times number them differently and a range would silently exclude one (P8). [PC, "Tier 0 — always read, every time"]
13. That is the whole always-on cost; everything else is fetched on demand. [PC, "Tier 0 — always read, every time"]
14. The index, `reference/INDEX.md`, verified before use with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1"`. [PC, "Tier 1 — the index, verified before use"]
15. Exit `0`: `reference/INDEX.md` matches disk; use it. [PC, "Tier 1 — the index, verified before use"]
16. Exit `1`: stale or missing; rebuild with `-Write`, then use it. [PC, "Tier 1 — the index, verified before use"]
17. Exit `91`: no project here; you are outside a project folder. [PC, "Tier 1 — the index, verified before use"]
18. Run this before quoting the index, every session (charter P11); the check costs one command. [PC, "Tier 1 — the index, verified before use"]
19. The index lists every document with its headings, never line numbers (P8). Grep it for the right document and section, then read only that section. [PC, "Tier 1 — the index, verified before use"]
20. The example: grep `INDEX.md` for a word; it names a file under `plan/workstreams/` and its headings; read `## 1. The finding` from that file alone. [PC, "Tier 1 — the index, verified before use"]
21. When the question is about now: `keel-state.ps1 status` (what is delivered, in flight, waiting, overdue). [PC, "Tier 2 — live measurement"]
22. `keel-state.ps1 tree` (the shape: goals, epics, workstreams, phases). [PC, "Tier 2 — live measurement"]
23. `keel-state.ps1 goal-coverage` (which goals nothing is pointing at). [PC, "Tier 2 — live measurement"]
24. `keel-state.ps1` is the state wrapper in the keel-workflow plugin; its full path is the one `using-keel` and `keel-orchestrator` give; a session that has loaded neither loads `using-keel` to get it. [PC, "Tier 2 — live measurement"]
25. For anything outside keel's own bookkeeping (a file's contents, a balance, a deployed version): go and look. [PC, "Tier 2 — live measurement"]
26. Every claim of absence carries a positive control: a second query proving the instrument would have found the thing had it been there (charter P7). [PC, "Tier 2 — live measurement"]
27. Grounding is written as two labels, `Measured:` (what was actually read, such as charter sections by heading, a spec section, what `status` shows) and `Not read:` (what was skipped and why). [PC, "What good grounding looks like"]
28. An inventory whose gaps are unstated reads as complete: say what you skipped and why. [PC, "What good grounding looks like"]
29. Prohibition: do not read everything; the tiers exist so a session spends its context on the work. [PC, "Must not"]
30. Prohibition: do not quote the index without verifying it; exit 1 means rebuild first. [PC, "Must not"; also "never quotes a stale one" in the `description:` line]
31. Prohibition: do not answer a live-state question from a document; status, waiting, overdue and delivery come from `status`. [PC, "Must not"]
32. Prohibition: do not cite a line number; headings and unique strings only (P8). [PC, "Must not"]
33. Prohibition: do not repeat identifying detail out of a quarantined project (charter P23). [PC, "Must not"]
34. From DOC, opened as said above: in a project that shares its progress through its repo, every gate artifact, `delivery-record.md` included, is read from `progress/phases/<id>/artifacts/` inside the project folder; the other files under `progress/` are state, read through `keel-state.ps1 status` and `tree`, never by opening them; `progress/` is outside the roots the index covers, so it is never in `reference/INDEX.md`. Otherwise the gate artifact `delivery-record.md` is at `%USERPROFILE%\.keel\projects\<slug>\phases\<id>\delivery-record.md`, and the spec names its path in one line. [DOC, "How the documentation accumulates"]

### 2. How is the index rebuilt?

1. The command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1" -Write`. [PC, "Rebuilding the index"]
2. Run it from the project folder. [PC, "Rebuilding the index"]
3. Run it whenever documents change, and always at close-out. [PC, "Rebuilding the index"]
4. This is the one place keel writes the rebuild command with its path, and every other skill points here. [PC, "Rebuilding the index"]
5. `keel-index.ps1` ships in this plugin, and a skill's text can carry the path of its own plugin only. [PC, "Rebuilding the index"]
6. A session sent here by another skill loads this one to get the command. [PC, "Rebuilding the index"]
7. Never build the path by hand from another skill's location: in an installed copy that path does not exist. [PC, "Rebuilding the index"]
8. The same script with no `-Write` is the check; on its exit `1` (stale or missing) rebuild with `-Write`, then use the index. [PC, "Tier 1 — the index, verified before use"]
9. Exit `0` means the index matches disk (nothing to rebuild); exit `91` means no project here. [PC, "Tier 1 — the index, verified before use"]
10. Prohibition: do not quote the index without verifying it; exit 1 means rebuild first. [PC, "Must not"]
11. From DOC: rebuild the index whenever documents change, and always at close-out, with the command under "Rebuilding the index" in `keel-project-context/SKILL.md`. [DOC, "How the documentation accumulates"]
12. From DOC: indexing writes every page title and every H2/H3 heading into `reference/INDEX.md`; files under a declared docs root classify as kind `docs`. [DOC, "How the documentation accumulates"]

Not answered by PC: what the script does inside, and the order of repair, rebuild and commit (that order is stated in `keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back": write, repair, rebuild, commit together, staging the rebuilt `reference/INDEX.md` in the same commit).

### 3. What may a docs page say, and what must this skill never do?

What a docs page may say:

1. Which writer puts what where, and how a docs root is declared, is in `references/documentation.md`: read it before writing or judging a page under a project's docs root. [PC, "How the documentation accumulates"]
2. What a current-state page may say is in `references/documentation.md`, read on the same occasion. [PC, "What a current-state page may say"]
3. A page may not assert anything a lookup answers. [PC, "What a current-state page may say"]
4. Do not assert on a docs page anything a lookup answers: name the command, or say where to look (P9, P10). [PC, "Must not"]
5. A page is a document, and a document says what was true when written, never what is true now. [PC, "The one rule that makes this trustworthy"]
6. From DOC: a declared docs root holds standing description: how a component, a subsystem or a recurring process actually works, and why it is shaped that way; knowledge that is expensive to re-derive, changes slowly, and that no command can produce. [DOC, "What a current-state page may say"]
7. From DOC: when the thing it describes changes, the page is rewritten in place; that is what makes it current-state. [DOC, "What a current-state page may say"]
8. From DOC: a page is not exempt from the one rule of `keel-project-context/SKILL.md`; a docs root adds an obligation on someone to rewrite the page when it stops being true; a reader still never treats a page as the answer to a live question. [DOC, "What a current-state page may say"]
9. From DOC: the rule as a test: a page may not assert anything a lookup answers. Where a keel command answers it, the page names that command instead of the answer; where the answer comes from opening the thing itself, the page says where to look. [DOC, "What a current-state page may say"]
10. From DOC: applied as a yes/no question, never a matter of degree: is this the current value of something, obtainable by running or opening something right now? If so the sentence is forbidden, however slowly it changes and however convenient. What survives is mechanism and rationale. [DOC, "What a current-state page may say"]
11. From DOC: what is next, delivered, waiting and on whom, overdue: `keel-state.ps1 status`. [DOC, "What a current-state page may say"]
12. From DOC: the shape of the project (goals, epics, workstreams, phases): `keel-state.ps1 tree`. [DOC, "What a current-state page may say"]
13. From DOC: how many goals there are and which are claimed: `keel-state.ps1 goal-coverage`. [DOC, "What a current-state page may say"]
14. From DOC: what a file, a balance or a deployed version currently holds: going and looking. [DOC, "What a current-state page may say"]
15. From DOC: the worked violation: a sentence saying which workstream a piece of work is and that it is delivered is forbidden twice (`status` answers one, `tree` the other); a sentence saying what its output feeds is what a page is for. The repair removes the claim, it does not soften it: a vaguer claim about the project's shape is still forbidden. [DOC, "What a current-state page may say"]
16. From DOC: the near miss: a mechanism ("reconciles ... by summing debits") belongs on a page; a measurement ("currently reconciles to within ...") belongs nowhere but in the act of measuring it. [DOC, "What a current-state page may say"]
17. From DOC: a page and a `reference/` file differ in how they age: a `reference/` file says what was true when written and stays correct; a page that is only true as of the day it was written is a wrong one; so a page carries a freshness obligation and a `reference/` file does not. [DOC, "What a current-state page may say"]
18. From DOC: the test with one question: if this became false tomorrow, would someone here owe an edit? A page describes what the project itself is or does; a `reference/` file records something found out about the world outside the project's control, and when it changes a new note is written. [DOC, "What a current-state page may say"]
19. From DOC: the two questions run in order, so there are three destinations: first, whether a fact may be written down at all (if a lookup answers it, it may not); only what survives reaches the second, which chooses between a page and a `reference/` file. [DOC, "What a current-state page may say"]
20. From DOC: the docs root is optional and declared, never assumed: `"docs": "docs"` in `keel.json`, a path relative to the project root; absent is the default and means no doc set (charter P24). [DOC, "How the documentation accumulates"]
21. From DOC: the root is resolved to a real directory and checked as a canonical path. Refused at exit 90: a path that does not exist; one naming a file; a junction or symlink; one that is absolute, escapes the project, or resolves to the project root; one that resolves to or inside an already-indexed root; one that resolves to or inside a never-indexed folder such as `private` or `repos`. [DOC, "How the documentation accumulates"]
22. From DOC: a project with `quarantine` on may not declare a docs root at all (charter P23). [DOC, "How the documentation accumulates"]
23. From DOC: who writes what: `keel-plan-project` writes `CHARTER.md`; `keel-plan-epic` writes `plan/epics/E<n>_*.md`; `keel-plan-workstream` writes `plan/workstreams/W<n>_*.md`; the phase session, by hand, writes `record/W<n>.<p>-*.md`; the operator, by hand, writes the declared docs root (what the project currently is); `keel-close-workstream` writes `reference/*.md`. No keel verb writes under `record/`. Documentation is not written as a separate task. [DOC, "How the documentation accumulates"]
24. From DOC: do not confuse `record/W<n>.<p>-delivery.md` with the `record` gate's artifact `delivery-record.md`: two different files, both legitimate. [DOC, "How the documentation accumulates"]

What this skill must never do:

25. Never plans, edits or enacts. [PC, before the first heading (the `description:` line); "Must not": "Plan, edit, or enact. This skill is read-only. Hand back to `keel-orchestrator`."]
26. Never answers a live-state question from a document; status, waiting, overdue and delivery come from `status`. [PC, before the first heading (the `description:` line); "Must not"]
27. Never quotes a stale index: do not quote the index without verifying it; exit 1 means rebuild first. [PC, before the first heading (the `description:` line); "Must not"]
28. Does not read everything. [PC, "Must not"]
29. Does not repeat identifying detail out of a quarantined project (charter P23). [PC, "Must not"]
30. Does not cite a line number; headings and unique strings only (P8). [PC, "Must not"]
31. Does not resolve a spec-vs-state disagreement silently; surface it, it is a finding. [PC, "Must not"; "The one rule that makes this trustworthy"]
32. Does not assert on a docs page anything a lookup answers. [PC, "Must not"]
33. It does not do work. [PC, "Project context"]
34. Never build the index script's path by hand from another skill's location. [PC, "Rebuilding the index"]

## About `keel-plan-workstream/templates/SPEC_TEMPLATE.md`

### 1. What does a spec written from this template hold?

1. It is written to `<project>/plan/workstreams/W{{N}}_name.md`; section numbering and order are fixed; each comment is deleted as its section is filled. [SPEC, before the first heading]
2. A title: `# W{{N}} — {{Title}}`. [SPEC, "W{{N}} — {{Title}}" (the title heading itself)]
3. A status line, "Status: PLANNED — no phase delivered yet.", with slots `Created` and `Last updated` (dates). [SPEC, "W{{N}} — {{Title}}"]
4. `Parent:` an epic id or "project root". [SPEC, "W{{N}} — {{Title}}"]
5. `Goals:` goal ids. [SPEC, "W{{N}} — {{Title}}"]
6. `Repos:` `repos/<name>`, or "none - this workstream produces no code". [SPEC, "W{{N}} — {{Title}}"]
7. `Source:` a tracker card, epic ledger row, or the conversation that started it. [SPEC, "W{{N}} — {{Title}}"]
8. `Related:` another workstream, with one line on how. [SPEC, "W{{N}} — {{Title}}"]
9. A machine-read line, `<!-- keel:phases {{...}} run={{...}} -->`, which is kept: `phases` lists every declared phase except the planning phase `W<n>.0`; `run` is the order they run in, which must agree with the `-RunOrder` values in state. [SPEC, "W{{N}} — {{Title}}"]
10. Section 1, "The finding": what is wrong or wanted, measured and dated, for a reader who was not in the planning session. [SPEC, "1. The finding"]
11. Under `Measured {{YYYY-MM-DD}}:` each premise, one item each, with the command it ran or the file it read and what that printed (check C1 of `FIXED_CHECKS_PLAN.md` reads that list); an absence carries its control. [SPEC, "1. The finding"]
12. A `Not read:` label. [SPEC, "1. The finding"]
13. Section 2: the boundary, argued; excluded work is pointed at a tracker card, a later workstream, or "not doing". [SPEC, "2. Scope decision — what this workstream does not repair"]
14. An exclusion the operator could plausibly want is put to them before it is written there, and says who decided it. [SPEC, "2. Scope decision — what this workstream does not repair"]
15. Anything the planner decided not to verify goes there too. [SPEC, "2. Scope decision — what this workstream does not repair"]
16. Section 3: Decisions `D1..Dn` in a table with columns ID, Date, Decision, Reasoning. [SPEC, "3. Decisions"]
17. Amendments are appended as new dated rows, never edits; only the human may change a decision. [SPEC, "3. Decisions"]
18. Each Reasoning cell opens with one of two labels: "Decided by the operator" (they chose it on this specific point, in their own words or by approving text put to them on that point; say which, and date it) or "Proposed by the planning session" (approved with the spec as a whole); then why, including what was rejected and on what evidence. [SPEC, "3. Decisions"]
19. Section 4: a phase table with columns Phase, Scope, Actor, Repos, Due, Answer lands, Enact step; each phase independently deliverable. [SPEC, "4. Phase table"]
20. Actor decides what evidence its checks accept. [SPEC, "4. Phase table"]
21. Answer lands names the file or record the phase's output is written to, which its checks are written against. [SPEC, "4. Phase table"]
22. Enact step says whether the phase ends in an irreversible outward act (what irreversible thing happens, or "none"). [SPEC, "4. Phase table"]
23. Delivered phases are marked as they land. [SPEC, "4. Phase table"]
24. A `Run order:` line naming the order and why; say why when it is not numeric order. [SPEC, "4. Phase table"]
25. Section 5: one block per phase, headed `### Phase W{{N}}.{{p}} — {{short name}}`, with what happens and why, naming files by symbol, heading or unique string, never by line number (charter P8). [SPEC, "Phase W{{N}}.{{p}} — {{short name}}", under "5. Phases in detail"]
26. In that block, "The requirements this phase is asked to produce, enumerated": a table with columns #, Requirement, Covered by; rows `R1`, `R2`; each row one thing the phase's row demands the phase produce; covered by a check id, or "uncovered" with why that is acceptable; filled as "The check set covers what the row demands" in `keel-plan-workstream/SKILL.md` says. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
27. `Actor:` agent / self / external, and if external, who. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
28. "Checks — each must be able to fail": checks numbered `W{{N}}.{{p}}-C1`, `-C2`, each a falsifiable assertion with the observable that decides it. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
29. If a check proves an absence, it names the positive control; run that control and write what it printed, or write `unmeasured` beside it. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
30. If a human must run a check, it says so here, not at verify time. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
31. If a check was written from a recorded Decision, goal or scope exclusion, it names it, as `(from D3)`, so an amendment to that decision finds the checks it carries. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
32. A check whose evidence only the enact act can produce stays in the list, declared `post-enact` with the reason inline (why its evidence cannot exist until the act has happened); it is recorded INCONCLUSIVE at verify, never PASS, and the delivery record answers it. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
33. `Repos:` for the phase. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
34. `Due:` a date or a dash, only if the date is real; an invented one trains you to ignore OVERDUE. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
35. `Enact:` what irreversible outward act ends this phase, or "none". [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
36. `Reversible:` none / partial / full, and `Observable:` yes / no, and if no, what would make it observable. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
37. `Waiting risk:` who could block this and for how long, or "none". [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
38. `Risk:` low / medium / high, and what specifically could go wrong. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
39. `Out of scope for this phase:` what a reader might reasonably assume is included and is not. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
40. When the phase ships, one line is added below naming its delivery record's path, under `#### Delivered {{YYYY-MM-DD}} — {{one line}}`, as "Delivery record:" and the path; the plan above it is not rewritten. [SPEC, "Phase W{{N}}.{{p}} — {{short name}}"]
41. Section 6: whole-workstream exclusions, each with where it went instead and who decided it; one the operator could plausibly want is put to them first. [SPEC, "6. Out of scope"]
42. Section 7: questions unresolved at planning time; struck through and dated as answered, not deleted. [SPEC, "7. Open questions"]
43. Section 8: usually empty at planning time; filled during the work and at close-out; lessons about how the work went, not what it produced; a lesson with no citable moment from this workstream does not belong (charter P16). [SPEC, "8. Process lessons"]
44. Section 9: empty at planning time; written once at close-out, by `keel-close-workstream` Step 9: did this achieve what it was for, judged against the charter's "How the benefit is recognised" (no is an acceptable answer), and is the declared order still right. No estimate, no score, no number. [SPEC, "9. Was it worth it"]

## About `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`

### 1. What are a planning phase's fixed checks?

1. They are the checks of a planning phase `W{{N}}.0`, which plans workstream `W{{N}}` (kind plan). [FCP, before the first heading]
2. Nobody writes them: `keel-run-phase` copies them into the phase's `plan.md` and its verifier brief, in place of a spec's section 5, which does not exist until this phase writes it. [FCP, before the first heading]
3. Check 8 is answered twice: against the spec at verify, and after the enact step has registered the rows, in the delivery record. [FCP, before the first heading]
4. C1 and C3 are closed-world (the rule of `keel-plan-workstream` beginning "A completeness check over a population defined by a judgement"): C1 grades the items listed under section 1's Measured heading, C3 the checks in section 5. [FCP, before the first heading]
5. Each of those two fails on what its first sentence requires and is missing, on a wrong figure, on an absence found present, and C3 on a stated control output the command does not print. [FCP, before the first heading]
6. Anything else a reader finds is noted in the verify report, answered in the delivery record, and decides nothing. [FCP, before the first heading]
7. To use the template: fill `{{N}}`, keep the wording, delete the comments. [FCP, before the first heading]
8. The heading: "Fixed checks - W{{N}}.0, planning W{{N}}". [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
9. `W{{N}}.0-C1`: section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
10. C1 fails on: a heading with no date or commit; a listed item that names no command or file, or not what it printed; a figure, quotation or reading in a listed item that a reader re-takes and finds different; an absence a listed item states that a reader finds present. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
11. C1 does not fail on anything else a reader would want backed (a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not): that is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
12. `W{{N}}.0-C2`: every phase row has a scope, an actor, a unique run order, and the prose order matches it. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
13. `W{{N}}.0-C3`: each check in the spec's section 5 is numbered `W{{N}}.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
14. C3 fails on a check in section 5 without a number, without what decides it, or carrying none of the three forms. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
15. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
16. Where a check carries a positive control and what it printed, the verifier runs the control, and the output the spec states must be what it prints. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
17. Where a spec holds more than ten such controls the verifier runs ten and names them. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
18. A stated output the command does not print fails C3, unless the control is marked as depending on a state that has since ended. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
19. `W{{N}}.0-C4`: every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
20. `W{{N}}.0-C5`: every Decision row opens with a who-decided label. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
21. `W{{N}}.0-C6`: the workstream claims at least one goal (a planning workstream: none), and each claimed goal exists. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
22. `W{{N}}.0-C7`: the spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
23. `W{{N}}.0-C8`: the rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half). [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"]
24. There are eight, C1 to C8. [FCP, "Fixed checks - W{{N}}.0, planning W{{N}}"; `keel-run-phase/SKILL.md`, "Before anything: what kind of phase is this?" calls them "the eight"]

## About `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md`

### 1. What does a phase prompt hold?

1. It is written to `<project>/plan/prompts/W{{N}}.{{p}}-prompt.md`. [PPT, before the first heading]
2. It is written for a fresh session that never saw the planning conversation: complete on its own (paths, commands, checks, what is out of scope), never "as we discussed"; the comments are deleted. [PPT, before the first heading]
3. A title: `# W{{N}}.{{p}} — {{short name}}`. [PPT, "W{{N}}.{{p}} — {{short name}}"]
4. `Project:` the slug. [PPT, "W{{N}}.{{p}} — {{short name}}"]
5. `Workstream:` its id and title. [PPT, "W{{N}}.{{p}} — {{short name}}"]
6. `Actor:` agent / self / external. [PPT, "W{{N}}.{{p}} — {{short name}}"]
7. `Spec:` `plan/workstreams/W{{N}}_{{name}}.md` section 5, phase `W{{N}}.{{p}}`. [PPT, "W{{N}}.{{p}} — {{short name}}"]
8. `Run order position:` n of total. [PPT, "W{{N}}.{{p}} — {{short name}}"]
9. `Due:` a date or a dash. [PPT, "W{{N}}.{{p}} — {{short name}}"]
10. Do not start work from this file; start from `keel-state.ps1 status`. [PPT, "Start here"]
11. If this phase is already past a stage, do not re-run that stage: its verdict is recorded and the state file outranks anything written here. [PPT, "Start here"]
12. What the phase changes, naming files by symbol, heading or unique string, never by line number (charter P8); for a non-code phase, the document, the portal, the form, the person. [PPT, "What this phase changes"]
13. What planning measured, with its date: a snapshot, re-measured at the ground gate; under the label `Measured {{YYYY-MM-DD}} during planning:`. [PPT, "What is already true"]
14. The label `Explicitly not checked then:`. [PPT, "What is already true"]
15. The checks, copied verbatim from the spec; where they disagree, the spec is right: say so. [PPT, "Checks this phase must pass"]
16. Each check `W{{N}}.{{p}}-C1`, `-C2`: the assertion and the observable that decides it. [PPT, "Checks this phase must pass"]
17. `Positive control:` the query proving the instrument works, if the check proves an absence, and what it actually printed. [PPT, "Checks this phase must pass"]
18. `Broken-instrument output:` what that same query prints when the thing is absent or the pattern is wrong, or `not established`; see "A control varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`. [PPT, "Checks this phase must pass"]
19. `Run by:` agent / human, decided at planning time, not at verify time. [PPT, "Checks this phase must pass"]
20. What a reader might reasonably assume is included and is not, and where it went instead. [PPT, "Out of scope for this phase"]
21. The irreversible outward act, or "none" (the enact gate is then recorded N/A), under `What happens:`. [PPT, "The enact step"]
22. `Reversible:` none / partial / full. [PPT, "The enact step"]
23. `Observable:` yes / no, and how you will see that it landed. [PPT, "The enact step"]
24. Reversible none and observable no: the wrapper refuses DONE (exit 95); record DEFERRED and hold. [PPT, "The enact step"]
25. Fixed text, left in every prompt: `delivery-record.md` answers `Docs impact` (the files under the project's docs root that this phase changed, or `none`) and `Remaining phases` (`unchanged`, or what no longer holds), as gate 8 of `keel-run-phase` states. [PPT, "The delivery record"]
26. Only for `self` and `external` phases that depend on someone else: `Waiting on:` who or what, a name and a role, never "them". [PPT, "If this phase waits"]
27. `Expected turnaround:` how long, and on what basis. [PPT, "If this phase waits"]
28. `Review on:` a date. [PPT, "If this phase waits"]
29. The command `keel-state.ps1 set-waiting -Phase W{{N}}.{{p}} -WaitingOn "{{who}}" -ReviewOn {{YYYY-MM-DD}}`. [PPT, "If this phase waits"]
30. Do not start implementing before the plan gate is APPROVED: the fresh review's findings are resolved. [PPT, "Do not"]
31. Do not verify your own change in your own context: the verify gate needs a fresh subagent (charter P5). [PPT, "Do not"]
32. Do not commit, push, enact or write to a tracker beyond what "Whether to ask, or to act and report — reversibility decides" in `keel-orchestrator/SKILL.md` permits: a local commit of an approved or gate-required write is made and reported; anything irreversible is previewed and confirmed. [PPT, "Do not"]
33. Do not expand scope: if the phase needs more, that is a finding; stop and hand back for re-planning. [PPT, "Do not"]
34. Do not record a check as passed without naming the file or command that decided it. [PPT, "Do not"]

# Part 2

Not yet written: Part 1 above was finished and written down before the Part 2 file was read.

The line above was true when Part 1 was written. What follows was added after the Part 2 file was
read.

Short names added for Part 2:

- FCR = `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`
- AMEND = `keel-plan-workstream/references/amend.md`

One more file was opened in Part 2: AMEND. The line that sent me is in PW under "Amend mode": "A
re-plan phase (kind `replan`) follows `references/amend.md`: read it before amending a workstream in
flight." In Part 2 I am that session. `references/meeting.md` was not opened: no meeting transcript
is in play.

## About `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`

### 1. What are a re-plan's fixed checks?

1. They are the checks of a re-plan phase `W{{N}}.{{p}}` (kind replan), which re-plans workstream `W{{N}}` while every other unfinished phase of it is held. [FCR, before the first heading]
2. Nobody writes them: `keel-run-phase` copies them into the phase's `plan.md` and into its verifier brief, as that phase's checks. [FCR, before the first heading]
3. The procedure the gates follow is the amend mode of `keel-plan-workstream`. [FCR, before the first heading]
4. The eight gates run as for any phase (charter P2). [FCR, before the first heading]
5. Check 5 is answered twice: against the amended spec at verify, and again after the enact step has made the state changes, in the delivery record (its second half is post-enact). [FCR, before the first heading]
6. To use the template: fill `{{N}}` and `{{p}}`, keep the wording, delete the comments. [FCR, before the first heading]
7. The heading: "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}". [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
8. `W{{N}}.{{p}}-C1`: every amendment is an appended, dated, labelled row and nothing above it is rewritten (the diff of the spec against the commit before the phase adds lines only, outside the phase table). [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
9. `W{{N}}.{{p}}-C2`: no delivered phase's plan text or delivery record changes. [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
10. `W{{N}}.{{p}}-C3`: every check written from an amended decision has its amended text recorded by check id. [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
11. `W{{N}}.{{p}}-C4`: each held phase is named with the stage it resumes at, and no held phase's prompt is rewritten (the amended spec outranks it). [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
12. `W{{N}}.{{p}}-C5`: the rows to revise equal the amended table, both ways (post-enact half answered at record). [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
13. `W{{N}}.{{p}}-C6`: run orders stay unique. [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
14. `W{{N}}.{{p}}-C7`: the next runnable phase after the re-plan is named by declared run order. [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
15. There are seven, C1 to C7. [FCR, "Fixed checks - W{{N}}.{{p}}, re-planning W{{N}}"]
16. From a Part 1 file, bearing on check 4: a re-plan's delivery record names each phase it held and the stage it resumes at, one line each, such as `W1.2 resumes at verifying`, read from `status` before the record gate's verdict is recorded: the evidence for the re-plan's fixed check 4. [`keel-run-phase/SKILL.md`, "Gate 8 — record"]
17. From a Part 1 file: a kind `replan` phase, in any workstream, copies `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md` into its `plan.md` and its verifier brief; where the skill or a template reads the spec for such a phase, read instead the fixed checks for its kind and the source its brief names, and give those to the plan reviewer and the verifier as the checks. [`keel-run-phase/SKILL.md`, "Before anything: what kind of phase is this?"]

Not answered by FCR: how each check is decided beyond the parenthesis on C1 (no command, no control, no exit code is given), and what label a row carries in C1.

## Supplement to Part 1, `keel-plan-workstream/SKILL.md` question 5 (What does a re-plan do?)

Added in Part 2, from AMEND, which a re-plan session is sent to. These items are not in PW itself.

S1. The planner is dispatched in amend mode when a workstream in flight turns out to be shaped wrong; this is normal and expected: a session opening a phase, reviewing what the one before produced and concluding the rest is wrong, is the review working. [AMEND, "Amend mode"]
S2. Append a dated Decision row saying what changed, why, and who decided it. [AMEND, "Amend mode"]
S3. Revise the phase table and the declared run order. [AMEND, "Amend mode"]
S4. Never rewrite a delivered phase's plan text or its delivery record: the plan as written is the record of what was intended, and the difference is the useful part. [AMEND, "Amend mode"]
S5. A delivered phase cannot be revised (exit 90). If delivered work needs redoing, that is a new phase whose scope says what it supersedes. [AMEND, "Amend mode"]
S6. A description that is simply wrong takes `revise-phase -Correction`, a dated note beside the frozen scope. [AMEND, "Amend mode"]
S7. A goal the amendment rewords changes in both places in the same act: its row in the project's `CHARTER.md` and `keel-state.ps1 revise-goal -Id G<n> -Text "<new wording>" -Detail "<why>"`, which keeps the wording it replaces on the goal. Never change one without the other. [AMEND, "Amend mode"]
S8. What is amended against is the spec's own section 1, a dated planning snapshot, governed by "Material keel produced is re-measured before you act on it" in `keel-orchestrator/SKILL.md`. [AMEND, "Amend mode"]
S9. Commit the amended spec, its index rebuild and any prompt written once the operator approves the amendment, and report the commit, under "Whether to ask, or to act and report — reversibility decides" in `keel-orchestrator/SKILL.md`. [AMEND, "Amend mode"]
S10. Amend mode is the procedure of a re-plan phase (kind `replan`): its outline is that phase's plan, read by a fresh reviewer. [AMEND, "Amend mode"]
S11. The amended spec is its implement step. [AMEND, "Amend mode"]
S12. Its fixed checks are run by a fresh verifier. [AMEND, "Amend mode"]
S13. The revised state rows are its enact step, made once the operator approves at its human gate. [AMEND, "Amend mode"]
S14. The session ends at that phase's record gate. It does not then run the held phase. [AMEND, "Amend mode"]
S15. One decision amended by the operator inside a running phase is not amend mode: the running session appends that row and carries on. [AMEND, "Amend mode"]
S16. Before handing back, write the handoff; see "Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md`. [AMEND, "Amend mode"]
S17. The judgement amend mode exists for: the ask is usually to do it properly, with no shortcuts and no tech debt, without over-engineering; both halves are real; be concrete about which this is (extracting a hard-coded mapping at the cost of one phase, stopping three future phases copying it, is debt repayment; making it generic over every format "while we are here" is over-engineering). [AMEND, "The judgement amend mode exists for"]
S18. Name the call and let the human correct it: that is what the amended Decision row is for. [AMEND, "The judgement amend mode exists for"]
S19. AMEND opens: "Read before amending a workstream in flight: the procedure of a re-plan phase." [AMEND, before the first heading]
