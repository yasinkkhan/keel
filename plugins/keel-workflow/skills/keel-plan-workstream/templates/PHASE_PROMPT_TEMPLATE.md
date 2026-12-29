<!--
PHASE PROMPT TEMPLATE - fill and write to <project>/plan/prompts/W{{N}}.{{p}}-prompt.md
Written for a FRESH session that never saw the planning conversation: complete on its own (paths,
commands, checks, what is out of scope), never "as we discussed". Delete the comments.
-->

# W{{N}}.{{p}} — {{short name}}

**Project:** {{slug}} · **Workstream:** W{{N}} — {{title}} · **Actor:** {{agent / self / external}}
**Spec:** `plan/workstreams/W{{N}}_{{name}}.md` section 5, phase W{{N}}.{{p}}
**Run order position:** {{n}} of {{total}} · **Due:** {{date or —}}

---

## Start here

Do not start work from this file. Start from:

```
keel-state.ps1 status
```

If this phase is already past a stage, **do not re-run that stage** — its verdict is recorded and
the state file outranks anything written here.

## What this phase changes

<!-- Name files by symbol, heading or unique string, never by line number (charter P8); for a non-code
phase, the document, the portal, the form, the person. -->

## What is already true

<!-- What planning MEASURED, with its date: a snapshot, re-measured at the ground gate. -->

**Measured {{YYYY-MM-DD}} during planning:**

**Explicitly not checked then:**

## Checks this phase must pass

<!-- Copied verbatim from the spec. Where they disagree, the SPEC is right: say so. -->

- **W{{N}}.{{p}}-C1** — {{assertion, and the observable that decides it}}
  - Positive control: {{the query proving the instrument works, if this proves an absence, AND what
    it actually printed}}
  - Broken-instrument output: {{what that same query prints when the thing is absent or the pattern
    is wrong - or `not established`. See "A control varies the one thing that could make the claim
    wrong" in `keel-orchestrator/SKILL.md`.}}
  - Run by: {{agent / human — decided at planning time, not at verify time}}
- **W{{N}}.{{p}}-C2** — {{...}}

## Out of scope for this phase

<!--
What a reader might reasonably assume is included and is not. Where it went instead.
-->

## The enact step

<!-- The irreversible outward act, or "none" (the enact gate is then recorded N/A). -->

**What happens:** {{or "none"}}
**Reversible:** {{none / partial / full}}
**Observable:** {{yes / no}} — {{how you will see that it landed}}

<!-- Reversible none AND observable no: the wrapper refuses DONE (exit 95). Record DEFERRED and hold. -->

## The delivery record

<!-- Fixed text: leave it in every prompt. -->

`delivery-record.md` answers **`Docs impact`** (the files under the project's docs root that this
phase changed, or `none`) and **`Remaining phases`** (`unchanged`, or what no longer holds), as gate 8
of `keel-run-phase` states.

## If this phase waits

<!-- Only for `self` and `external` phases that depend on someone else. -->

**Waiting on:** {{who or what — a name and a role, never "them"}}
**Expected turnaround:** {{how long, and on what basis}}
**Review on:** {{YYYY-MM-DD}}

```
keel-state.ps1 set-waiting -Phase W{{N}}.{{p}} -WaitingOn "{{who}}" -ReviewOn {{YYYY-MM-DD}}
```

## Do not

- Start implementing before the plan gate is APPROVED: the fresh review's findings are resolved.
- Verify your own change in your own context: the verify gate needs a fresh subagent (charter P5).
- Commit, push, enact or write to a tracker beyond what "Whether to ask, or to act and report —
  reversibility decides" in `keel-orchestrator/SKILL.md` permits: a local commit of an approved or
  gate-required write is made and reported. Anything irreversible is previewed and confirmed.
- Expand scope. If the phase needs more, that is a finding: stop and hand back for re-planning.
- Record a check as passed without naming the file or command that decided it.
