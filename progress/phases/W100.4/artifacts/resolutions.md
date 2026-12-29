# W100.4 - the five resolution texts, as drafted

Each text below is what `resolve-signal -Detail` would publish on the report's GitHub issue when the
report is resolved, after the release of marketplace 0.107.0. Each is published as written, so each names
no one and credits no one. Beside each stands its `Proposed lines:` list: every line the session wrote
with no source behind it. The verifier of round 1 read the five against the built files in the worktree,
the changelog entry and the spec: no line names or credits a person, and three sentences had no source in
those files. Two of them are the session's own and are now listed as proposed, under S0176 and S0177. The
third, in S0202, is sourced in the layout record (`record/W100/W100.2-layout.md`, section 1, which weighs
every section of the skills and templates against its reader), which the verifier was not asked to read
for this; it is not listed as proposed. No text here is claimed to be sourced as a whole.

Nothing here has been sent. Each resolution closes an issue and cannot be undone, and each is asked for
by name at the human gate.

## S0176 (issue 11) - a check that names `HEAD` or a branch

```
Answered in keel-workflow 0.95.0 (marketplace 0.107.0). keel-plan-workstream/SKILL.md, under "Checks that can fail", now holds this rule for writing a check: a check or a control names a fixed commit or a tag, never HEAD or a branch. A check is written at planning and run phases later, after the repository has moved, so HEAD then names a tree its author never measured. Where a check has to read what the phase produces, it says so in words, such as "the working tree at verify", and its control is taken on something the phase itself creates. This is a rule in prose for the session that plans: nothing refuses a spec whose check names HEAD.
```

Proposed lines:

- "This is a rule in prose for the session that plans: nothing refuses a spec whose check names HEAD."

## S0177 (issue 12) - a content check that searches its own document

```
Answered in keel-workflow 0.95.0 (marketplace 0.107.0). keel-plan-workstream/SKILL.md, under "Checks that can fail", now holds this rule for writing a check: a check over what a document says leaves that document out of the files it searches, and says so. A search that includes the document finds the document's own sentence, so the check passes whatever the document says. This is a rule in prose for the session that plans: nothing refuses a spec whose check searches its own document.
```

Proposed lines:

- "This is a rule in prose for the session that plans: nothing refuses a spec whose check searches its own document."

## S0179 (issue 14) - the output a spec states for a control is re-taken by no one

```
Answered in keel-workflow 0.95.0 (marketplace 0.107.0). The third fixed check of a planning phase, in keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md, now has the verifier run the controls a spec states: where a check carries a positive control and what it printed, the verifier runs the control, and the output the spec states must be what it prints. Where a spec holds more than ten such controls the verifier runs ten and names them. A stated output the command does not print fails the check, unless the control is marked as depending on a state that has since ended. This reaches planning phases run after the release; a spec already delivered is not checked again.
```

Proposed lines: none

## S0180 (issue 15) - a control that depends on a passing state

```
Answered in keel-workflow 0.95.0 (marketplace 0.107.0). keel-plan-workstream/SKILL.md, under "Checks that can fail", now holds this rule for writing a check: a control that depends on the working tree, the index or the current branch says so, and says what ends that state. Such a control worked when it was taken and stops telling the cases apart once the state ends, for example when the file it relied on being untracked is committed. The rule prefers a control over something the phase creates itself, and the phase that uses a marked control runs it again at its ground gate and does not rely on the output the spec states. Under the fixed check that runs a spec's stated controls, a stated output the command does not print fails the check unless the control is marked as depending on a state that has since ended.
```

Proposed lines: none

## S0202 (issue 37) - what the clean-up removed, and the skills weighed against their readers

```
Answered in part, in keel-workflow 0.94.0 and 0.95.0 (marketplace 0.106.0 and 0.107.0).

The second half of this report, that the skills were never weighed against what their readers need, is answered. Every section of the eleven skills and their templates was weighed against the session that reads it and the occasion it is read on, and the skills were rebuilt from that: text a session needs only on an occasion moved to files under references/, each read when a line in the skill's body says so, and a planning session's four skill bodies now total 92,668 bytes. The passages that teach a reader to recognise a mistake when it comes in another form were kept: three files hold them with the rule each one earned, keel-orchestrator/references/rationale.md, keel-run-phase/references/rationale.md and keel-plan-workstream/references/rationale.md. Each file's own opening says a session that proposes to change a rule reads that rule's entry first; no line of a skill names these files.

The first half, whether the earlier clean-up threw out passages that taught, is not answered and will not be: the text that clean-up removed is in records that are frozen and no longer read, so it was not compared with what the skills hold now.
```

Proposed lines: none
