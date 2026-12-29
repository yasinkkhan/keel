---
name: keel-plan-workstream
description: Turns an intent or tracker card into a keel workstream spec plus the NEXT runnable phase's prompt, and only that one: every later prompt is written by keel-run-phase as its predecessor delivers. Writes plan/workstreams/W<n>_name.md and plan/prompts/W<n>.<p>-prompt.md. Dispatched by keel-orchestrator only - never a session entry point, even on "plan this", "write me a spec" or "break this into phases". Also amends a workstream in flight that proves shaped wrong. Refuses to plan without live re-measurement of every factual premise of the ask. Every phase gets a declared actor (agent / self / external), numbered checks that must each be able to fail, and a declared run order. The human approves the spec before the prompt is written.
---

# Plan a workstream

A workstream is **independently deliverable**: when its phases are done, something is finished and
could be handed over. It contains only phases, never other workstreams (charter P17).

## Step 1 — ground before you plan

**Refuse to plan from the ask alone.** Re-measure every factual premise, now:

- The ask says a file is broken: open it.
- The ask says "the 2023 statements are missing": look in the folder, and list a year you know *is*
  there (charter P7, a positive control). That control varies the **source** and holds the
  **instrument**, right for a claim about contents; for a claim about **reachability** the
  instrument must vary: see "A control varies the one thing that could make the claim wrong" in
  `keel-orchestrator/SKILL.md`.
- The ask cites a figure from a document: re-derive it.
- **The ask is a signal**: its filed text is one of those documents. Re-measure it against the
  thing it describes before you quote it, and record what you got. A signal can be wrong about its
  own subject.

**A factual claim about a primary source that you write first**, one that was nobody's premise, is
measured against that source before the spec is written, and recorded in §1 as a premise would be.

**A prior phase's delivery record, and what the spec says of it, stand on the same footing as a
signal's filed text**: see "Material keel produced is re-measured before you act on it" in
`keel-orchestrator/SKILL.md`.

Write what you measured, and **what you did not read**, into §1. A premise you could not check is
recorded as unchecked, not dropped.

**When a re-measurement refutes the filed premise, ask the person who filed it, before the
judgement document is written and not at the enact preview.** A refutation is evidence about the
*words*, not about the *defect* they were reaching for: the filer knows how often it happened, in
which other project, and why it was worth filing. Every signal record names the project and the
machine it was filed from. Put the refutation to them and record their answer in the verdict as
evidence, beside the measurement, whether or not it moves the verdict. Where the filer is not
reachable, say so in the verdict. Ask as "Asking the human — the question must be answerable
without keel's vocabulary" in `keel-orchestrator/SKILL.md` says.

If grounding contradicts the ask, **stop and say so**: that is worth more than a spec built on the
original premise.

**Then look for work this needs.** Run `tree` and list the workstreams still open, those serving the
same goal first; in a project that shares its progress, name whose they are, by the `owner:` on
their unfinished phases. Ask the operator whether the new work needs any of them delivered first:
keel records a need someone declared and never guesses one. Each need goes on the **first phase
that needs it** (`add-phase -Needs`, Step 5); one that holds the whole workstream, its planning
included, goes on the workstream (`revise-workstream -Needs`). A workstream that needs another's
output can still be planned now, in outline: its first phase carries the need, and that phase's
prompt is written after the needed work delivers, by the session that delivers it (`keel-run-phase`
gate 8, "Write the next phase's prompt"; `keel-close-workstream` Step 1).

## Step 2 — number it

```
keel-state.ps1 tree
```

Highest workstream number on disk + 1. **Measure it** — numbers get skipped, so "count + 1" is
wrong. Register it before writing the spec, so the number in the filename is the real one:

```
keel-state.ps1 add-workstream -Id W<n> -Title "<title>" -Parent <E<n>|root> -Goals G1[,G2]
```

In a project that has placed its workstreams the workstream is already registered, with its planning
phase `W<n>.0`, before this skill runs as that phase's procedure; do not register it again.

`-Goals` is mandatory (exit 98). If you cannot name a goal this serves, you have found something
important: either the goal is missing from the charter, or this work should not be happening yet.

**Which of the two it is, is the operator's call, not yours:** put it to them with what the charter's
goals say and what this work would add - see "An earlier decision is a tradeoff to show, not a rule
to enforce" in `keel-orchestrator/SKILL.md`.

## Step 3 — write the spec

From `templates/SPEC_TEMPLATE.md`, to `plan/workstreams/W<n>_name.md`. Section numbering and order
are fixed: readers navigate by number, and prompts cite "§5 Phase W4.2".

- **§1 The finding.** What is wrong or wanted, measured, with the date. Every absence claim carries
  its positive control.
- **§2 Scope decision.** What this workstream deliberately does *not* repair, argued. An exclusion
  the operator could plausibly want done is put to them before §2 records it.
- **§3 Decisions.** `D1..Dn`. Amendments are **appended as new dated rows, never edits**. Each row
  says who decided it, with the label `SPEC_TEMPLATE.md`'s Decisions comment names, and a row that
  would rule out an option the operator could plausibly want is put to them before it is written.
  In a project that shares its progress (`"progress": "repo"` in `keel.json`) the label names which
  operator: *Decided by the operator, Person A (p-1a2b)*, the display name and person id from
  `progress/people/<id>.json` of the person who answered.
- **§4 Phase table.** Each phase independently deliverable, each with an **actor**, each naming
  where its answer lands (`SPEC_TEMPLATE.md` defines the column): a check can only be written
  against a named artifact. A spec written before the column existed stays valid.
- **§5 Phases in detail.** Where the checks live.

Both asks of the operator follow "An earlier decision is a tradeoff to show, not a rule to enforce"
in `keel-orchestrator/SKILL.md`.

## Step 4 — phases, actors, and checks

### The actor is a planning decision, not a detail

For each phase ask: **whose hands?**

| Actor | When | What it changes |
|---|---|---|
| `agent` | Claude can do it and verify it | Evidence is command output and patches |
| `self` | Only you can — a portal, a signature, a phone call, moving money | Evidence is an artifact you point at |
| `external` | Someone else does it — accountant, auditor, counsel, exchange | Evidence is the received deliverable; expect long `waiting` |

**Do not plan a project as though it were all `agent` work.** The real blockers (the KYC
submission, the audit, the signature) are phases: give them numbers, actors and due dates, or they
are not tracked and they are what holds the workstream up.

**Whether to bring in a third party is the operator's call:** before planning an `external` phase
that would engage and pay someone, or a Decision that rules out doing it themselves, ask them, or
cite the charter row where they already said: see "An earlier decision is a tradeoff to show, not a
rule to enforce" in `keel-orchestrator/SKILL.md`.

**Sequence for turnaround, not for tidiness.** An `external` phase with a three-week turnaround
usually runs *first*, because its waiting time overlaps everything else.

### Checks that can fail

Each phase gets numbered checks, `W<n>.<p>-C1`, `-C2`, ... Each must be **falsifiable** and name
**the observable that decides it**.

**A check written from a recorded Decision, goal or scope exclusion names it**, as `(from D3)`
beside the check, so that when the operator amends that decision the checks it carries are found in
the same answer: see "An earlier decision is a tradeoff to show, not a rule to enforce" in
`keel-orchestrator/SKILL.md`.

> **Bad** — `W4.2-C1` — the ledger is correct.
> **Good** — `W4.2-C1` — every transaction in the 2023 bank CSV appears exactly once in
> `ledger.xlsx`; checked by row count and by summing debits, both compared against the bank's own
> year-end total. Positive control: a deliberately duplicated row is detected by the same query.

Rules:

- **If it proves an absence, name the positive control.**
- **A check decided by a text search must match text that cannot be there unless the deliverable
  is.** A keyword can land in a heading or in the rationale the change itself added, so hits prove
  the file was edited, not that it says the right thing; and a control that finds nothing at HEAD
  proves only that the text is **new**. The control that counts discriminates against a plausible
  *wrong* implementation, not against the empty one.
- **If a human must run it, say so here**, at planning time, not at verify time.
- **A check nobody can run is not a check.** Say what would make it runnable, or drop it and record
  in §2 that this is unverified.
- **A check whose evidence the `enact` gate produces cannot be decided at `verify`, which runs
  earlier.** That evidence belongs in the **delivery record**, written after the act. The one
  exception is a declaration: where the evidence cannot exist earlier (the issue number a filing
  returns, a remote that answers only once the push has landed), the check stays in the list,
  declared `post-enact` **with the reason written beside it, at planning time**. At `verify` it is
  recorded `INCONCLUSIVE` by that declaration, and the delivery record answers it. A phase carrying
  one still comes back `INCONCLUSIVE` overall, so declare the check that cannot be moved, and move
  the one that can.
- **A control must exercise the same pattern as the claim it supports.** A control proving the
  search *ran* leaves untested whether the pattern *could* match. The text-search rule governs the
  **check's** pattern; this one the **control's**. What a control must *vary* is in "A control
  varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`.
- **A check asserting a literal must be run against the drafted deliverable text before the `plan`
  gate is recorded, and matched whitespace-flattened.** Reasoning that the string is there is not
  matching it, and hard-wrapping puts line breaks inside the phrase.
- **A check must state the procedure that decides it, and the `plan` gate asks whether that
  procedure could reach a violation of what the check's own prose forbids**, not merely whether it
  could return FAIL, including any hazard in running it.
- **A check's assertion must describe the state the fix produces, never the mechanism the fix
  removes.** A check written against the defect's own machinery cannot pass once the fix removes
  it, and the criterion then gets quietly restated in the verifier's brief, after the `plan` gate
  closed on the original wording.
- **Two checks in one phase must be satisfiable together, and the `plan` gate tests that by naming
  one artifact that would satisfy both.** If no single deliverable satisfies both, one of them is
  wrong now, not at `verify`. Distinct from the pairing the control rule endorses, where two checks
  demand opposite verdicts from one command over *different* inputs.
- **A completeness check over a population defined by a judgement and graded by a fresh reader is
  written closed-world, or the `plan` gate names how it could reach PASS.** Where membership is a
  reading call, "nothing meeting this definition is left unlisted" gives an independent reader no
  point to stop. Closed-world means every member of a named list is answered, and a miss a reader
  finds is recorded and answered, not failed. Tightening the definition does not repair it.
- **A check whose scope spans more than one file — whether it names them, points at a directory or
  globs — is run against each of them before the `plan` gate is recorded, and its per-file counts
  are written into the check.** A non-zero total is satisfiable by one file, and a directory or a
  glob hides that better than a list. Where a file returns zero, decide at planning time whether
  the pattern is wrong or that file was never going to carry the text. The procedure rule asks
  whether a violation could be detected at all; this one asks where the procedure was pointed.
- **When a phase ships prose that asserts facts about the change, one check covers those assertions,
  and it names which ones.** A delivery record, a cover letter, a release note makes claims no
  numbered check reaches. Name the claims, not the document: "the entry is accurate" cannot fail;
  "each of the three quantities in the entry matches the output of the command cited beside it" can.
- **A check over a document's factual claims is scoped by the CLASS of claim it covers — never by
  what the author chose to quote, mark or list — and its instrument extracts the subject from the
  published artifact rather than from a list kept beside it.** State the class, such as "every
  sentence asserting shipped behaviour", so the checked set and the published set cannot diverge.
- **A check or a control names a fixed commit or a tag, never `HEAD` or a branch.** A check is
  written at planning and run phases later, after the repository has moved, so `HEAD` then names a
  tree its author never measured. Where a check has to read what the phase produces, it says so in
  words, such as "the working tree at verify", and its control is taken on something the phase
  itself creates.
- **A check over what a document says leaves that document out of the files it searches, and says
  so.** A search that includes the document finds the document's own sentence, so the check passes
  whatever the document says, and most cleanly on a sentence that was made up.
- **A control that depends on the working tree, the index or the current branch says so, and says
  what ends that state.** Such a control worked when it was taken and stops telling the cases apart
  once the state ends, for example when the file it relied on being untracked is committed. Prefer
  a control over something the phase creates itself. The phase that uses a marked control runs it
  again at its ground gate and does not rely on the output the spec states.

### The check set covers what the row demands

The rules above govern whether one check can fail. None asks whether the checks, taken together,
cover what the phase was asked to **produce**: a phase can pass every check while its record omits
half of what its row demanded.

**Enumerate what the phase's row demands the phase produce, and map each demand to the check that
decides it.** The enumeration comes from the row's own sentences: its line in the section 4 phase
table together with the whole of its section 5 block, not only the block's opening description.
Where the two state different demands, that difference is a finding. It never comes from the shape
of the deliverable you expect: a check set derived from the author's output cannot find what the
author omitted. Write the mapping into the phase's section 5 block, in the slot `SPEC_TEMPLATE.md`
carries for it.

Four rules about that table:

- **A demand with no check is written in as `uncovered`, with one line saying why that is
  acceptable.** It is never deleted and never folded into a neighbouring row.
- **A constraint is not a requirement, on either side of the table.** "Edits no file under
  `plugins/`", "touches only these files": these bound how the phase works and name nothing it
  produces. Leave them out of the enumeration, and record the check that enforces one as covering
  no requirement.
- **The count is over what the row demands, never over the checks.** More demands than checks is an
  ordinary shape, and every check being mapped is not evidence that every demand is covered.
- **Enumerate at the grain the row itself uses.** Where the row introduces a list, after a colon or
  as a run of comma-separated items, each item is one demand and the sentence introducing them is
  not one: "design the guard: what detects it, what each verb does, what the message says" demands
  three things. Where the grain is arguable, take the finer reading.

### Run order is declared, never inferred

State it explicitly in the phase table, and say why when it is not numeric order. The wrapper
enforces uniqueness per workstream (exit 92), setting aside only a `handed-over` phase, whose
successor takes its order.

## Step 5 — register the phases

The rows are registered at the planning phase's enact step, after the operator has approved them at
its human gate together with the spec. That approval is the one confirmation; do not ask again.

```
keel-state.ps1 add-phase -Phase W<n>.<p> -Scope "<scope>" -Actor <agent|self|external> -RunOrder <int> `
    [-Repos <csv>] [-Due <yyyy-MM-dd>] [-PromptPath plan/prompts/W<n>.<p>-prompt.md] [-Needs <ids>]
```

`-Needs` takes the phases (`W4.2`) or whole workstreams (`W4`) the operator said this phase needs
delivered first, from Step 1; `status` does not name the phase as next until they are. A preference
for what runs first inside this workstream is a run order, not a need.

**Never auto-apply.** A mis-parse of a spec that lands in the state file outranks the conversation.

`-Due` only where a date is real: an invented one trains you to ignore the `OVERDUE:` line.

**In every git project the approved plan is committed locally and reported**, under "Whether to
ask, or to act and report — reversibility decides" in `keel-orchestrator/SKILL.md`. **In a project
that shares its progress through its repo it is also pushed at once**, and the push reported, not
previewed: the spec, the registered workstream and phases under `progress/`, and the prompt once
Step 6 writes it. A workstream or phase number is taken by whoever pushes it first; one taken twice
is a git conflict at the second pull, and the later planner renumbers. The wrapper never pushes;
this step does.

**In such a project, each phase is planned with an owner**: `add-phase -Owner <person id>`, the
planner when it is left out. Only the owner may run the phase (exit 88), so name the person who
will. **Work two people would share is planned as two phases**, one each. **A hand-over's successor
is committed and pushed at once too**, by whoever ran `hand-over`: until then its new owner cannot
see it.

## Step 6 — the next phase's prompt, and only that one

**Only after the human approves the spec.** Write **exactly one** phase prompt, the **next runnable
phase's** by the declared run order, from `templates/PHASE_PROMPT_TEMPLATE.md`, to
`plan/prompts/W<n>.<p>-prompt.md`.

**Every later phase's prompt is written by `keel-run-phase` at its `record` gate**, when the phase
before it delivers, and registered with `keel-state.ps1 revise-phase -PromptPath`.

**The spec stays whole and up front**: the phase table, the declared run order and every numbered
check, as Step 4 requires. A check written after seeing results cannot fail; a prompt is a brief
for a fresh session and commits nobody to anything. An amendment the operator makes to a decision,
carrying the checks written from it, is not a check rewritten after seeing results: see "An earlier
decision is a tradeoff to show, not a rule to enforce" in `keel-orchestrator/SKILL.md`.

A phase prompt is written for a **fresh session that has never seen this conversation**. It names
paths, commands and checks. It never says "as we discussed".

**In amend mode the same rule holds:** write the next runnable phase's prompt if it does not already
have one, and no others.

**The spec and the prompt stale the document index: rebuild it in the same commit**, in amend mode
too. The order and the staging rule are in "Ending a session — write the handoff before you hand
back" in `keel-orchestrator/SKILL.md`; the command is under "Rebuilding the index" in
`keel-project-context`. This session makes that commit once the operator has approved the spec and
the prompt is written, and reports it.

## Amend mode

A re-plan phase (kind `replan`) follows `references/amend.md`: read it before amending a workstream
in flight. One decision the operator amends inside a running phase is not amend mode.

### When the change comes from a meeting

A re-plan whose change comes from a meeting transcript follows `references/meeting.md`: read it
before the transcript is read. Neither the transcript nor its reading enters a tracked folder.

## Must not

- **Plan without grounding.** No spec ships whose §1 is recalled rather than measured.
- **Generate the phase prompt before the human approves the spec** — or generate more than the one.
- **Write a phase with no actor**, or default everything to `agent`.
- **Write a check that cannot fail.** "Looks right" is not a check.
- **Infer run order from phase numbers.**
- **Edit a Decision row.** Append.
- **Implement anything.** This skill ends at the one prompt.
- **Plan a child workstream of another workstream.** That is an epic (charter P17).
