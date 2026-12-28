---
name: keel-run-phase
description: Executes exactly ONE phase of an existing keel workstream - reads the spec and the phase prompt (for a planning phase, which has no spec yet, its kind's fixed checks and its brief), grounds live before changing anything, does the work or records what the human or a third party did, then hands the result to a FRESH verifier subagent that independently checks every W<n>.<p>-C<n> and returns the results table. Dispatched by keel-orchestrator only; never a session entry point, even on "implement phase W4.2" or "just make this change". The phase's ACTOR selects what evidence a check accepts - command output for agent, an artifact you point at for self, the received deliverable for external - and never which gates run. Resolves FACTUAL unknowns by dispatching fresh advisor subagents with self-contained briefs and proceeds; STOPS and asks the human for anything about scope, cost, risk or irreversibility, and for anything that would contradict a recorded spec Decision. Commits approved writes locally and reports; never pushes, files, signs or enacts on its own initiative.
---
# Run one phase

One phase. Eight gates. Then hand back.

Every gate is recorded through the wrapper, and a gate is satisfied only when **the artifact
exists**, **the artifact conforms**, and **the verdict is recorded** (charter P3).

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  "${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/wrappers/keel-state.ps1" <command> ...
```

Artifacts go in the phase directory: `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\`.

**In a project that shares its progress through its repo** (`"progress": "repo"` in `keel.json`), the
phase directory is `progress\phases\W<n>.<p>\artifacts\` inside the project folder, committed with the
project. Scratch that is not an artifact (a verifier's fixtures, a copy of state) still goes under the
`%USERPROFILE%` path above, this machine's alone and never committed. Every gate recorded there names
this machine's person id as its author, so an unregistered machine is refused at exit 95 until it runs
`join`. **A phase there is run only by its owner**: anyone else's gate is refused at exit 88. On an exit
88, at a hand-over, or for a successor phase (its `phase.json` says `continues`), read "When to hand a
phase over" in `keel-orchestrator/references/shared-progress.md`.

**Each gate's artifact in the phase directory, and its verdicts.** What each must carry is at its
gate.

| Gate | Artifact | Verdicts |
|---|---|---|
| `ground` | `grounding.md` | `DONE` |
| `investigate` | `investigation.md` | `DONE \| BLOCKED` |
| `plan` | `plan.md`, read by a fresh subagent | `APPROVED \| REJECTED` |
| `implement` | `changes-<repo>.patch` per declared repo, or `act-log.md` | `DONE` |
| `verify` | `verify-report.md` | `PASS \| FAIL \| INCONCLUSIVE` |
| `human` | none: approval in the conversation | `APPROVED \| REJECTED` |
| `enact` | `enact-record.md` | `DONE \| N/A \| DEFERRED` |
| `record` | `delivery-record.md` | `DONE` |

## Before anything: what kind of phase is this?

Read the phase's **actor** from `status`. It determines what you are about to do:

| Actor | You are | The `implement` gate produces |
|---|---|---|
| `agent` | doing the work | `changes-<repo>.patch` per declared repo — or `act-log.md`, if the phase declares no repos |
| `self` | **recording what the human did** | `act-log.md` with `Done by:` and `Done on:` |
| `external` | **recording what a third party delivered** | `act-log.md` naming them and the receipt date |

Read its **kind** too. A plan phase (`W<n>.0`) has no spec until its own implement step writes one,
and a replan phase amends one: where this skill or a template it uses reads the spec for such a
phase, read instead the fixed checks for its kind and the source its brief names, and give those to
the plan reviewer and the verifier as the checks.

**Each planning kind copies one fixed-check template into its `plan.md` and its verifier brief**, as
that phase's checks, which nobody writes: a kind `plan` phase of a delivery workstream (`W<n>.0`)
copies `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`; a kind `replan` phase, in any
workstream, copies `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`; a kind `plan` phase of a
planning workstream copies `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, in place
of the eight. A `deliver` phase copies none: its checks are the spec's.

**On a `self` or `external` phase you are a scribe and a checker, not a doer.** Do not narrate the
act as though you performed it, and do not record it as done until there is evidence.

---

## Gate 1 — ground

Re-measure what this phase depends on. The phase prompt's "what is already true" is a **dated
snapshot from planning** and may have moved.

**Everything else the prompt says is keel-produced material too** — `## What this phase changes`,
`## Checks this phase must pass`, `## Out of scope for this phase`, `## The enact step` — and so are
the spec's section 1, the previous phase's delivery record, any `record/` deliverable it points you
at, and an advisor's answer at gate 2. All of them are governed by **"Material keel produced is re-measured
before you act on it"** in `keel-orchestrator/SKILL.md`, which covers gates 3, 5 and 6 of this skill
as well.

Write `grounding.md`. It needs two lines, and the wrapper refuses without them (exit 96):

```
Measured: <what you actually ran or opened, and what it returned>
Not read: <what you did not check, and why it did not matter>
```

**Where what you re-derive is an enumerated surface, the re-derivation must differ from the source
you are checking in population as well as in pattern** — see "A control varies the one thing that
could make the claim wrong" in `keel-orchestrator/SKILL.md`.

**Re-take the prompt's instructions, not only its facts.** For each command, path, count and check the
prompt gives outside `## What is already true`, run it or open it before you act on it, and name under
`Measured:` which ones you re-took and what each returned. An instruction you did not re-take goes under
`Not read:` with the reason.

```
keel-state.ps1 set-stage -Phase W<n>.<p> -Stage grounding
keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate ground -Verdict DONE
```

## Gate 2 — investigate

Establish the facts the plan needs that grounding did not settle. Write `investigation.md`, which
must carry a `Positive control:` line (exit 96).

**Every absence claim needs a positive control** — a second query proving the instrument would have
found the thing had it been there (charter P7).

**Factual unknowns → dispatch a fresh advisor subagent** (charter P5). Its brief comes from
`templates/ADVISOR_BRIEF.md` and must be self-contained: paths, commands, the exact question, the
output format, and the prohibition *do NOT load or invoke any keel-* skill*. It returns a summary
and a path, never its whole investigation.

**How any helper is started.** With the Agent tool, as type `keel-workflow:keel-helper`, or the default
type where that one is not offered. Its prompt is the brief's absolute path and a value for each slot,
under the slot's own label, never the brief's text: the helper reads its brief itself, so do not take it
in to fill it. An advisor's slots: the question; where to look; the scratch folder; the commands; the
control you ran, its output, its output when the instrument is broken, and where it was run.

**On a re-plan from a meeting, the reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`**,
bracketed like any other dispatch, as "When the change comes from a meeting" in
`keel-plan-workstream/SKILL.md` says.

**Bracket every dispatch.** Run `dispatch-open` before you hand the brief over, and `dispatch-close`
with the same name when the helper returns:

```
keel-state.ps1 dispatch-open  -Phase W<n>.<p> -Name "advisor <n>"
keel-state.ps1 dispatch-close -Phase W<n>.<p> -Name "advisor <n>"
```

Fill the brief's scratch folder, `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`,
which the close does not read. **When a close names paths, name each one in this gate's artifact, and
leave each file in place until the operator says what to do with it**, because you did not make it.
The close knows only that a path changed while the helper was out, so if you wrote one of those
paths yourself in that window, say which. Gates 3 and 5 do the same around their helpers. A clean
close prints nothing.

**The dispatching session owes a control too, for any it proposes.** Before you hand a brief over —
the advisor brief here, the verifier brief at gate 5 — run any positive control you suggest in it,
or label it unmeasured in the brief's own words. A control that arrives inside a brief carries the
brief's authority and gets followed rather than questioned, so one that does not work returns
INCONCLUSIVE on a phase that was fine.

**Running it is not the whole obligation: state what it printed, and what it prints when the
instrument is broken** — see "A control varies the one thing that could make the claim wrong" in
`keel-orchestrator/SKILL.md`.

**Say where the control was run.** Beside each control a brief carries, name the folder it was run from,
the commit that folder was at, and whether it was a working copy or a worktree. A control can print one
thing there and another where the helper runs it, and without the place the helper cannot tell a changed
place from a broken instrument.

**Log every question you auto-resolve:**

```
keel-state.ps1 open-question -Phase W<n>.<p> -Question "<what was unclear>" -Answer "<what you concluded and from what evidence>"
```

These are re-surfaced at the human gate. That is the deal: you may resolve facts yourself, but the
human sees every one before approving.

**STOP and ask the human** - in plain text - for anything about **scope, cost, risk,
irreversibility, or a person**, and for anything that would contradict a recorded Decision - the
spec's, its epic's or the project charter's. Those are not facts to look up. Put a decision to them
as a tradeoff, not as a rule they must repeal - see "An earlier decision is a tradeoff to show, not a
rule to enforce" in `keel-orchestrator/SKILL.md`.

Write that question under **"Asking the human — the question must be answerable without keel's
vocabulary"** in `keel-orchestrator/SKILL.md`, the skill that dispatched this one.

Verdict `DONE`, or `BLOCKED` if the phase genuinely cannot proceed. `BLOCKED` needs no artifact —
but if it is blocked *on someone else*, use the waiting state instead:

```
keel-state.ps1 set-waiting -Phase W<n>.<p> -WaitingOn "<name and role>" -ReviewOn <yyyy-MM-dd>
```

## Gate 3 — plan

Write `plan.md` with a `Changes:` section listing exactly what will change — files, documents,
forms, accounts, money.

**The section must enumerate, and the check is structural.** A `## Changes` heading is accepted as
readily as a `Changes:` line, and so are the bold and bullet forms — but the section under it has to
carry a list, a table, sub-headings or a code block. Prose alone is refused, and `Changes: none` is
the case it is refused for.

### Then hand it to a fresh subagent — not to the operator

Dispatch a **fresh subagent** that did not write `plan.md`, briefed from
`templates/PLAN_REVIEW_BRIEF.md`, to read it against the spec's checks and the phase prompt. Its slots:
the phase; the paths of `plan.md`, the spec and its section, the phase prompt, `grounding.md`,
`investigation.md`, the charter or epic document and `keel-state.ps1`; the scratch folder; gate 2's
control slots. Bracket it with `dispatch-open -Phase W<n>.<p> -Name "plan reviewer round <n>"` and
`dispatch-close`; a close that names paths is handled as gate 2 says, each named in `plan.md`.

**It returns findings, not a verdict.** It does not decide whether the plan proceeds, and
a review that returns a verdict has failed.

**The findings go back to the implementer** — you — as an iteration:

```
keel-state.ps1 new-iteration -Phase W<n>.<p> -Trigger plan -Detail "<what the review found>"
```

Resolve them and rewrite the plan. **Exit 2 means the cap is reached: stop**, set stage `escalated`,
and hand the findings to the operator. The review shares the phase's iteration budget with
the `verify` and `human` loops.

### What still reaches the operator

Five classes: **scope, cost, risk, irreversibility, and anything involving a person.** The same set
`investigate` reserves for them, applied one gate later - and, as there, **a contradiction with a
recorded Decision** reaches them too. A reviewer can decide whether a plan is
internally consistent, whether a check can fail, whether a step is missing. It cannot decide whether
the work is worth doing, what it may cost, what it commits somebody to, or whether an earlier
decision still holds - see "An earlier decision is a tradeoff to show, not a rule to enforce" in
`keel-orchestrator/SKILL.md`.

Ask in plain text, under **"Asking the human — the question must be answerable without
keel's vocabulary"** in `keel-orchestrator/SKILL.md`.

Everything else - a missing file, a check that cannot fail, a step in the wrong order, a
contradiction with a fact the spec records (a path, a count, a step) - goes to the implementer and
never to them.

**The `human` gate before `enact` is untouched.** That is where those five classes legitimately land
and where an irreversible act is authorised.

Record the verdict once the review round closes:

```
keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate plan -Verdict APPROVED
```

## Gate 4 — implement

### Actor `agent`

**Check the repos before you touch them** — a declared repo may have moved, be on the wrong branch,
or have a detached HEAD since planning:

```
keel-state.ps1 repos
```

Then do the work and produce **one patch per declared repo**. Resolve each repo's path from the
registry in `keel.json`: a relative path resolves from the project folder, and one marked `external`
points at a repo this project references but does not own, whether that path is absolute or relative:

```
git -C <resolved path for that repo> diff > "<phase dir>/changes-<name>.patch"
```

The wrapper refuses if a declared repo has no patch (exit 96).

**On an external repo, tread carefully.** Never move it, never reorganise it, and preview every
commit against it exactly as you would a deploy.

**When the phase declares no repos**, its output is documents, records or a decision rather than
code, and there is no patch to take. Write `act-log.md` instead — the same artifact and the same
`Done by:` / `Done on:` contract the other actors use, with `Done by: claude`:

```
Done by: claude
Done on: <yyyy-MM-dd>
Produced: <each file you wrote, by path>
```

Name what you produced. If the phase *did* touch code, the repo belongs in the registry: `add-repo`,
then `revise-phase -Repos`, and the patch is required again.

**An `agent` check accepts** command output pasted verbatim, a patch, a headless render or a live query,
never a summary of one. `add-repo` registers each repo once, with its branch, and `record` demands an
evidence reference for each declared repo, as `implement` demands a patch.

**A draft of text that leaves the project** - a ticket, a message, a document for someone outside
it - names no one and carries its `Proposed lines:` list beside it: see "Text that leaves the project names no one, and marks what the session proposed" in
`keel-orchestrator/SKILL.md`.

### Actor `self` or `external`

**The human or the third party acts. You do not.** Read
`keel-orchestrator/references/actor-recipes.md`, under `## The three actors`, for how the steps are
given and what evidence counts. When it is done, write `act-log.md`, which must carry `Done by:` and
`Done on:` (exit 96).

## Gate 5 — verify

**A fresh subagent that never saw the work being done** (charter P5), briefed from
`templates/VERIFIER_BRIEF.md` and bracketed with `dispatch-open -Phase W<n>.<p> -Name "verifier round
<n>"` and `dispatch-close`. Its own report is not compared; a close naming any other path is handled as
gate 2 says.

**Its slots:** the phase, the actor and the claim; the phase directory, the project folder and what
changed; each check; gate 2's control slots; what a previous round confirmed, or `first round, nothing
carried forward`; what a repair has touched since, or `no repair since the previous round`; the report's
path. **Quote each check, never reword it**, from the spec's phase row, or from `plan.md` in an express
workstream: an amended check as amended, naming the row or note that amended it, and a `SUPERSEDED` one
with its declaration, its line and the replacement.

**Two classes of keel-produced material meet here**, both under "Material keel produced is re-measured
before you act on it" in `keel-orchestrator/SKILL.md`: the verifier's report with the corrections it
proposes, and your own repair between rounds, which only the carried-forward slot, filled on every brief, gives a reader.

`verify-report.md` needs a row per check, matching `| W<n>.<p>-C<n> |` and carrying `run-by:`, and a
`Positive control:` line (exit 96). The wrapper refuses only a check id with no attributed row anywhere
in the file; attribute every row anyway.

**In a project that shares its progress, read the verifier's report before you commit it** for a user
folder path, a machine's name and an entry of this machine's private-names list. Replace the start of
such a path with `%USERPROFILE%`, take the name out, and say in the gate's record that you did.

**`INCONCLUSIVE` is a legitimate verdict.** A check that could not be run is recorded as not run, never
passed or dropped. On `self` and `external` phases the verifier checks the evidence of the act,
and evidence it cannot inspect is `INCONCLUSIVE`.

**A check the spec declared `post-enact` is `INCONCLUSIVE` by that declaration**, with the spec's reason
in the evidence cell, and is answered in the delivery record (gate 8). **Never record it `PASS`**, on any
ground.

**A repair after a PASS is followed by another verify round.** If anything the verifier read (a
deliverable, a patch, a record it checked) changes after it returned `PASS` or `INCONCLUSIVE`, run
another round before the human gate. The wrapper fingerprints what was verified, and the `human`, `enact`
and `record` gates and `status` warn when it has moved, and still record: the gates name up to ten
paths, `status` the count and the first. Not moves: the writes gates 6 to 8 require (the enact and
delivery records, the commit, the spec line, the next prompt, a line-ending repair to a pinned file, the
index rebuild, the handoff) and, usually, a version acknowledgement changing only `keelVersion` in
`keel.json`. Known to warn, in an incomplete list: a `keel.json` already differing at verify, a
tree over the path cap, a `keel.json` reached through a declared repo.

```
keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate verify -Verdict <PASS|FAIL|INCONCLUSIVE>
```

On `FAIL`: `new-iteration -Trigger verify`. **Exit 2 means the cap is reached: stop**, set stage
`escalated`, and hand the feedback to the human. **Every `new-iteration -Detail` states how
many findings the round returned and whether any is in a measured fact**, such as `4 findings, 1 in a
measured fact: C3's count was taken before the last edit`: the cap's refusal prints each round's detail.
The cap is raised only with `lift-cap`, for this phase and on the operator's own words
(`keel-orchestrator/SKILL.md`, Step 5).

**A check that fails because it enforces a decision the operator now wants changed is not yours to
repair**, and a check or control measured wrong has a route of its own: both are under "An earlier
decision is a tradeoff to show, not a rule to enforce" in `keel-orchestrator/SKILL.md`.

## Gate 6 — human

Present, in one place:

1. **The change set** — the patches, or the act log and its evidence.
2. **The verify report**, including every `INCONCLUSIVE`.
3. **The advisor question ledger** — every question you resolved without asking, and on what basis.
4. **Any `SUPERSEDED` line this phase wrote** - which check or control, and what was measured.
5. **The proposed lines**, where the phase drafted text that leaves the project - its
   `Proposed lines:` list quoted word for word, `Proposed lines: none` included; see "Text that leaves the project names no one, and marks what the session proposed" in `keel-orchestrator/SKILL.md`.
6. **Every `dispatch-write` friction entry on the phase**, presented with the change set: each path
   a helper's dispatch found written while it was out, with the file still in place, so the operator
   says what happens to it. `keel-state.ps1 status -Phase W<n>.<p>` prints the phase's friction.

Name every file in that presentation by its full path, as **"A file is named by its full path, as
text"** in `keel-orchestrator/SKILL.md` says.

Run `keel-state.ps1 status` before presenting, and put any warning about this phase's verify binding
in front of the human with the change set: the `human` gate's own
comparison runs only when its verdict is recorded, which is after the approval it should inform.

Then wait. `APPROVED` or `REJECTED`.

**This is the question keel gets wrong.** Write it under **"Asking the human — the question must be
answerable without keel's vocabulary"** in `keel-orchestrator/SKILL.md`, the skill that dispatched
this one — an approval given without understanding is the failure that produced this rule.

**Where the change set holds an outward act, the question names each act and asks for it by name.** End
the question with the acts in plain words, each with its target, such as "push these two commits to
`main` on `origin`", and ask the operator to say which they approve. A reply that names the act approves
that act. A bare yes to a question that listed several things has at times been read by the harness the
session runs in as less than that, and the call that records the approval was refused.

## Gate 7 — enact

**The irreversible outward act.** Filing, signing, sending funds, publishing, broadcasting,
deploying, pushing. For a plan or replan phase the act is registering the approved rows in the
state: answer `-Reversible partial -Observable yes` and record `DONE`, not `N/A`.

Answer both questions **before** acting (charter P21):

```
keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate enact -Verdict DONE -Reversible <none|partial|full> -Observable <yes|no>
```

`enact-record.md` must carry `Reversible:` and `Observable:` lines.

- **No enactment in this phase** → `-Verdict N/A`. No artifact needed.
- **Irreversible AND currently unobservable** → the wrapper refuses `DONE` (exit 95). Record
  `DEFERRED` and hold until the outcome can be read. That is the gate working.

**The text sent is the text approved at the human gate, and an operator's direction that lets one
text name a person or credit a view is quoted in `enact-record.md`, beside the act** - see
"Text that leaves the project names no one, and marks what the session proposed" in `keel-orchestrator/SKILL.md`.

**Whether a preview is owed at all is decided by the two answers above** — see "Whether to ask, or
to act and report — reversibility decides" in `keel-orchestrator/SKILL.md`, which is where that rule
is stated. `Reversible: none` always asks.

Where one **is** owed, **preview the exact thing before it happens** (charter P6) — the literal text
of the form, the exact amount and destination, the exact commit and branch. A preview that
summarises is not a preview. Uncertainty defaults to *not* acting, and uncertainty about which class
an act falls into resolves to `none`, which asks.

## Gate 8 — record

Write `delivery-record.md`. It names the phase id **in uppercase**, the one index across every project,
carries one evidence reference per declared repo, and gives four answers, owed by every phase in every
project:

- **`Docs impact`**: the files under the project's docs root that this phase changed, or `none`. The
  label is those two words, as a line, a `## Docs impact` heading over the answer, or in bold. `none` is
  valid and expected, and the answer every time in a project with no `docs` key in `keel.json`; exit 96
  refuses a missing answer only where that key is declared.
- **`Remaining phases`**: whether the phases still pending in this workstream (scope, order, existence)
  still hold: `unchanged`, or one line naming what no longer holds; the last phase writes `no phases
  remain`. The same label forms; no exit code checks it. **Where the answer is not `unchanged`, do not
  re-plan here:** finish the record, register the re-plan (`add-phase -Kind replan`, `keel-orchestrator`
  Step 3.5) so that `status` names it, write no prompt for the next phase, and hand back.
- **Every check the spec declared `post-enact`**, by its `W<n>.<p>-C<n>` id, with the observation that
  settles it: the issue number, what the remote answered, the confirmation reference. `still
  INCONCLUSIVE` with a reason is a complete answer. No exit code checks this.
- **Every item a check sent to the verify report's `Anything else I noticed` as deciding nothing**: one
  line each, saying what was done or why nothing was. An answer that edits something the verifier read
  is a repair, and another verify round follows (gate 5).

**The patch stays as gate 4 took it**: the enact commit moved `HEAD`, so taking it again would read as a
move. If a repair after verify really changed the work, re-take it and run another verify round.

**A re-plan's delivery record names each phase it held and the stage it resumes at**, one line each,
such as `W1.2 resumes at verifying`, read from `status` before this gate's verdict is recorded: the
evidence for the re-plan's fixed check 4.

```
keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate record -Verdict DONE
```

This marks the phase `delivered`, after which it cannot be revised (exit 90).

### Write the next phase's prompt — this is where later prompts come from

Planning wrote one prompt, this phase's. Every later prompt is written here.

Take the **next runnable phase in this workstream by the spec's declared run order**, never by phase
number, and write its prompt from `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md` to
`plan/prompts/W<n>.<p>-prompt.md`. A phase that already has a prompt, as a held phase does when a
re-plan is delivered, gets none: the amended spec outranks it. Then register it, or the next session is
not told:

```
keel-state.ps1 revise-phase -Phase W<n>.<p> -PromptPath plan/prompts/W<n>.<p>-prompt.md
```

**A phase this delivery freed gets its prompt here too.** When this gate's `record-verdict` prints
`<id>'s needs are met by this delivery, and it has no prompt`, write that phase's prompt now, from the
same template, against what this phase produced, and register it with the command the line
names. A planning phase (kind `plan`) gets no such line. In a project that shares its progress anyone
may register the prompt of a phase still at `planned`, and only its owner once it has started (exit 88):
then write the prompt and tell its owner.

**Where there is no next phase, nothing is written**, and the next event is close-out. Do not invent a
phase (exit 94). In a planning workstream that decomposes an epic, while the ledger holds a
`NOT-DECOMPOSED` area the operator means to take on, register the next session (`add-phase -Kind plan`,
its brief pointing at the epic document) so that `status` names it.

**Then add one line to the spec's section 5 naming the delivery record's path**, and do not rewrite the
plan above it. A planning workstream has no spec: the line goes under its epic document's ledger
amendments, or, at the project root, nowhere.

**The prompt and that line stale the document index, so rebuild it in the same commit**, in the order
"Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md` states,
staging the spec and the rebuilt `reference/INDEX.md` together. Make that commit, with this gate's other
writes in the project folder, and report it.

### Then render the whole shape

The phase is delivered. **Before you hand back, show the human where it sits.**

Run **both** verbs — neither alone is the answer:

```
keel-state.ps1 tree            # the hierarchy, and each goal's STORED status label
keel-state.ps1 goal-coverage   # COMPUTED linkage: which workstreams claim which goal
```

**Reconcile them, and surface any disagreement instead of resolving it.** `tree` prints the label
stored on a goal — `[UNADDRESSED]`, or nothing at all once it is claimed. `goal-coverage` computes
the same judgement from live workstream links — `CLAIMED by 2: W3, W7`, or `UNADDRESSED (declared)`.
Where they disagree, print **both** readings and say that they disagree; do not pick one.

**The raw verb output is the input, not the deliverable.** Render it as an indented hierarchy —
goals, then workstreams, then phases — with a status marker on every line, and **mark the phase you
just delivered** so the reader finds it without counting. Expand every identifier where it first
appears: a goal id with the goal's text, a phase id with its scope.

**The whole shape, every time — not the delta.** Every goal, every workstream, every phase,
including the ones this phase did not touch.

**Before you hand back, write the handoff** — see "Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md`.

## Throughout — record friction as it happens

```
keel-state.ps1 note-friction -Phase W<n>.<p> -Kind <correction|rework|assertion|gap|stale-doc> -Detail "<what>"
```

Whenever the human corrects you, a document turns out stale, an absence claim needs a second
attempt, or work is redone.

## Must not

- **Run a second phase.** One phase, then hand back to `keel-orchestrator`.
- **Verify your own work in your own context.**
- **Record a verdict before the artifact is written.**
- **Skip a gate because the change is small**, or because the actor was not an agent.
- **Claim an act you did not perform.** On `self` and `external` phases you are recording, not doing.
- **Commit, push, file, sign, send or deploy on your own initiative** — beyond what the
  reversibility rule in `keel-orchestrator/SKILL.md` permits you to perform and report. A local
  commit of an approved or gate-required write in the project folder is the operator's standing
  request, made and reported under "Whether to ask, or to act and report — reversibility decides"
  there. Anything irreversible is always previewed and always confirmed.
- **Expand scope.** If the phase needs more than its scope, that is a finding — stop and hand back
  for re-planning.
- **Argue with an exit code.** 96 means fix the artifact.
- **Edit `plugins/**`.** If keel is wrong, file a signal (charter P25).
