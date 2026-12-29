# W110.0 plan

The spec `plan/workstreams/W110_the-state-tool-rewritten.md` is this phase's deliverable. It is drafted before
the plan gate so that the reviewer reads the real text.

## Changes

- `plan/workstreams/W110_the-state-tool-rewritten.md`: new, the spec of W110 (five phases).
- The state, after the operator's approval: five phase rows, by the commands below.
- `plan/prompts/W110.1-prompt.md`: new, the first build phase's prompt, written after the approval.
- `reference/INDEX.md`: rebuilt.
- This phase's records under `progress/phases/W110.0/`.
- One local commit of the above, then a push to `main`, as a project that shares its progress does with an
  approved plan.

No file under `plugins/` or `scripts/` changes.

## The rows to register

```
add-phase -Phase W110.1 -Scope "The new tool's foundation and its reading half: the Python package in modules, the launcher for Windows, Linux and macOS, the forwarding script, both state layouts read, the calls to git and gh with the outward block, every verb and form that only reads, and a script that compares old and new" -Actor agent -RunOrder 1 -Repos keel
add-phase -Phase W110.2 -Scope "The writing half: every verb that changes state, signals, items or keel.json, the locks, what is sent through git and gh, and the eight old suites passing against the new tool on Windows" -Actor agent -RunOrder 2 -Repos keel
add-phase -Phase W110.3 -Scope "The five smaller suites ported to Python (concurrent-writes, dispatch-check, items, outward-guard, quarantine), and GitHub running them on Windows, Linux and macOS" -Actor agent -RunOrder 3 -Repos keel
add-phase -Phase W110.4 -Scope "The three larger suites ported to Python (ordered-plan, shared-progress, signal-judgement), passing on the same three systems" -Actor agent -RunOrder 4 -Repos keel
add-phase -Phase W110.5 -Scope "Structured input and output on every verb, short output by default, every caller switched, the old program and its eight PowerShell suites removed, the documents corrected, and the release" -Actor agent -RunOrder 5 -Repos keel
```

## Fixed checks - W110.0, planning W110

- **W110.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W110.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W110.0-C3** - Each check in the spec's section 5 is numbered `W110.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows. Where a check carries a positive control and what it printed, the verifier runs the control, and the output the spec states must be what it prints. Where a spec holds more than ten such controls the verifier runs ten and names them. A stated output the command does not print fails this check, unless the control is marked as depending on a state that has since ended.
- **W110.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W110.0-C5** - Every Decision row opens with a who-decided label.
- **W110.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W110.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W110.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).
