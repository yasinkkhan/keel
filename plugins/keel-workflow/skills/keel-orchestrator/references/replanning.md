Read before registering a re-plan, placing work in the order, or correcting a delivered phase.

## Step 3.5 — the plan changed (re-planning mid-workstream)

**This is normal and expected, not a failure.** A session opening phase N reviews what N-1 actually
produced and concludes the remaining phases are shaped wrong. **Finding that out is the review
working.**

**Recognise it as its own event.** When the user asks to restructure remaining work, that session
becomes a **re-planning session** and stops being an implementation session. Say so explicitly.

**A re-plan is a phase.** Register it in the workstream it re-plans: `keel-state.ps1
add-phase -Phase W<n>.<next> -Kind replan -Scope "<what is re-planned and why>" -Actor
agent -RunOrder <next> -PromptPath plan/prompts/W<n>.<next>-prompt.md`. A re-plan of the project's
order or of an epic, which no one workstream holds, is registered the same way in a planning
workstream (`add-workstream -Kind planning`). While it is open, every other unfinished phase of that
workstream is held where it is, and `status` names the re-plan. Dispatch `keel-run-phase` for it,
with `keel-plan-workstream` in amend mode as the procedure its gates follow; a fresh plan reviewer
reads the amendment and a fresh verifier runs the re-plan's fixed checks. **The session that
delivers the re-plan ends at its record gate and does not then run the held phase**, for the reason
this rule always had: the re-planning context is full of the argument for the new shape, and an
implementer holding it reads its own plan generously. When the re-plan is delivered, the held phases
are named again at the stages they were at, against the amended spec.

**One decision amended by the operator inside a running phase is not this event:** the running
session appends the dated row, with the amended checks it carries, and continues the phase - see "An
earlier decision is a tradeoff to show, not a rule to enforce".

**A re-plan from a meeting is registered by what the meeting reaches.** A meeting that plainly
concerns one workstream is read in a re-plan of that workstream, which holds its other phases, as
above. A meeting that reaches several workstreams, a goal or the order, or whose reach is not known
until its transcript is read, is read in a re-plan registered in a planning workstream
(`add-workstream -Kind planning`); the workstreams it reads about are not held. In a project that
has placed its workstreams (`keel-state.ps1 order` prints them), move it first with `keel-state.ps1
order -Id <planning workstream> -First`, so that `status` names it next. In a project with no order,
do not run that command, since it would place that one workstream alone and leave the rest unplaced:
register the re-plan and name it in the session's handoff. How the transcript is read is "When the
change comes from a meeting" under `keel-plan-workstream`'s amend mode.

**Run orders are unique per workstream and the wrapper enforces it (exit 92).** To insert between
two phases, move the later one out of the way first. Two phases sharing an order *within* a
workstream would make "what runs next" arbitrary, which is why the wrapper refuses it outright.
The one exception is a hand-over's successor, which takes the order of the phase it continues: a
`handed-over` phase is finished and is set aside when orders are compared.

**Across workstreams the same order is legal and `status` says so.** Two workstreams may each hold a
phase at order 1; the state file has no way to express which workstream runs first, so when the
lowest runnable tier holds more than one phase `status` prints `WARNING: next is ambiguous` with the
candidates instead of naming one. That order lives in the project's own files — declare it there and
read it from there. In a project that has placed its workstreams, that order is the state's:
`keel-state.ps1 order` prints it and places work in it, and the warning does not appear.

**The order between workstreams is the state's once a project places them.** `keel-state.ps1
order` prints it. Its forms:

```
keel-state.ps1 order                                    # the order: each place, its item, and what it would name next
keel-state.ps1 order -Set W3,W1,W2.4,W2                 # place many at once, in this order; must list every unfinished item already placed
keel-state.ps1 order -Id W5 -After W3                   # move one: -Before <id>, -After <id>, -First or -Last
keel-state.ps1 order -Id W2.4 -Before W1                # a phase placed on its own runs at that place, not inside its workstream
keel-state.ps1 order -Id E2 -After W3                   # an epic id moves its unfinished workstreams as one block, keeping their order
```

A project with no order adopts one with a single `order -Set`, in a session of its own (it is how a
project's declared order moves into the state). Moving one item rewrites no other record. The order
is preference and needs are dependency: what genuinely cannot start before other work is a need
(`add-workstream -Needs`, `revise-workstream -Needs`, `add-phase -Needs`), and the order only
says what runs first among work that could. Order belongs to no one, so in a shared project anyone
may place work, while a phase keeps its owner.

**A delivered phase cannot be revised (exit 90),** deliberately: its record cites evidence that
exists and checks that were run. If delivered work needs redoing, that is a **new phase** whose
scope says what it supersedes and why. Its description can still be corrected: `revise-phase -Phase
W<n>.<p> -Correction "<text>"` appends a dated note that `tree` and `status -Phase` print beside the
frozen scope, and changes nothing else.
