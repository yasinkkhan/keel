# Reader C: what is written into the spec when a phase delivers

Source: `plugins/keel-workflow/skills/keel-run-phase/SKILL.md`, read whole, and nothing else.
Quotations are word for word, with the file's line wrapping joined into one line. Any long dash
below is inside a quotation or a quoted heading.

## Answer

**Written into the spec:** one line, added to the spec's section 5, naming the path of the
delivery record. The file states nothing else as written into the spec at delivery.

**Not written or not changed:** the plan above that line is not rewritten.

**A workstream with no spec (a planning workstream):** the line goes under its epic document's
ledger amendments instead. At the project root it goes nowhere.

## The sentences relied on

Heading: `## Gate 8 — record`, sub-heading
`### Write the next phase's prompt — this is where later prompts come from`.

> **Then add one line to the spec's section 5 naming the delivery record's path**, and do not rewrite the plan above it. A planning workstream has no spec: the line goes under its epic document's ledger amendments, or, at the project root, nowhere.

Same sub-heading, on what follows from that line (the index rebuild and the commit):

> **The prompt and that line stale the document index, so rebuild it in the same commit**, in the order "Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md` states, staging the spec and the rebuilt `reference/INDEX.md` together.

## Related statements, for completeness

- Heading `## Gate 5 — verify`: the spec line is listed among the writes that do not count as a
  change to what was verified. The sentence: "Not moves: the writes gates 6 to 8 require (the
  enact and delivery records, the commit, the spec line, the next prompt, a line-ending repair to
  a pinned file, the index rebuild, the handoff) and, usually, a version acknowledgement changing
  only `keelVersion` in `keel.json`."
- Heading `## Gate 8 — record`, the `Remaining phases` bullet: where the remaining phases no
  longer hold, the file says "do not re-plan here", so the spec is not amended at this gate; a
  re-plan phase is registered instead.

## What the file does not say

- It does not give the wording or format of the line, only that it names the delivery record's
  path.
- It does not say what section 5 of the spec is called or what else it holds.
- It does not say the spec's phase table, status or checks are updated at delivery; no such
  write is stated.
- The next phase's prompt is written at the same gate, but to `plan/prompts/W<n>.<p>-prompt.md`,
  not into the spec.
