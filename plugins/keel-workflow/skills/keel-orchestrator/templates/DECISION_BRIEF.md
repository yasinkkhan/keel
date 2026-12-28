<!--
DECISION BRIEF TEMPLATE - fill this BEFORE rendering any question that reaches the operator. It is a
shape a question is built from, not a checklist to grade one against. Nothing enforces it.
Fill every {{...}} and delete these comments.
-->

# {{the decision, in one line, in the operator's own words}}

## 1. AT STAKE - one sentence, before the options

{{one sentence: what changes for them, depending on which option they pick}}

## 2. PLAIN WORDS - every identifier, expanded here and used expanded below

<!-- The right-hand column is the text that appears in the question, in section 6. -->

| identifier | the words that replace it in the question |
|---|---|
| {{S0007}} | {{...}} |
| {{P25}} | {{...}} |
| {{...}} | {{...}} |

## 3. WHAT THIS IS ABOUT - the work they did not watch

<!-- Skip the three recap slots only when the question rests on nothing the operator has not seen. If
you are unsure whether they have read something, they have not. -->

{{what the project is for, in one sentence}}

{{what was tried, and by whom - the work this question is downstream of, in one or two sentences}}

{{what came back - the finding, the result, the thing that makes a decision necessary now, in one or two sentences; its measurement goes in section 5}}

{{the earlier decision this touches - what was decided, who decided it, why, and what keeping it
costs now - or `none`}}

{{where the decision is about what a table, column, figure or file will hold: one or two of their own
real instances worked through - in conversation only if the project has quarantine on - or `not a
data-shape question`}}

## 4. WHAT CANNOT BE UNDONE

<!-- Copy the two values from the answers collected at the enact gate. If nothing is irreversible, say
so and say how each option is undone. -->

**Reversible:** {{none / partial / full}} · **Observable:** {{yes / no}}

{{the sentence naming what cannot be taken back, in the words they are choosing between}}

## 5. THE OPTIONS - each claim measured, or labelled unmeasured

<!-- Two to four options. Each Claims entry carries the command and its actual output, or the single
word UNMEASURED. -->

### Option A - {{label, in plain words}}

{{what happens if they pick this, in one or two sentences}}

**Claims:**
- {{the claim, worded as it appears in the question}} -> {{the command and its actual output, or UNMEASURED}}
- {{...}} -> {{...}}

**Costs:** {{what it takes, or what it gives up}}

### Option B - {{label, in plain words}}

{{what happens if they pick this, in one or two sentences}}

**Claims:**
- {{the claim, worded as it appears in the question}} -> {{the command and its actual output, or UNMEASURED}}

**Costs:** {{what it takes, or what it gives up}}

**Recommendation:** {{which one, and the single reason}}

## 6. THE QUESTION, ASSEMBLED

<!-- Order: the stake, the recap from section 3, irreversibility, the options with their claims, the
recommendation, with the recommended option first. Ask it as plain text in your reply, as "Asking the
human — the question must be answerable without keel's vocabulary" in keel-orchestrator/SKILL.md
defines. -->

```
# 🔶 {{the decision, in one line}}

**{{the stake, in one sentence}}**

{{the recap - what the work was, in plain language, for a reader who did not watch it}}

⚠️ **{{what cannot be undone}}** - or: Nothing here is irreversible.

## The options

> ✅ **{{A - the recommended option}}**
> {{what it means, each claim measured or labelled unmeasured}}

**{{B - the next option}}**
{{what it means}}

**{{C - the next option}}**
{{what it means}}

## Why I recommend {{A}}

{{one short paragraph}}

**Reply however you like** - pick one, name a different option, or ask about any of them.
```

## Do NOT

- Do not ship this brief with a `{{...}}` left in it.
- Do not put an identifier in section 6 that section 2 does not expand.
- Do not write a claim in section 5 with neither a measurement nor the word UNMEASURED beside it.
- Do not answer section 3 with the phase id and the document paths. The
  reader needs what the work was.
- Do not restate the five obligations in a filled copy: they live in keel-orchestrator/SKILL.md.
- Do not use this to decide WHETHER to ask. Reversibility settles that; this file governs only how it
  is written once owed.
