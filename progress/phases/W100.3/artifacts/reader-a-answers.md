# Reader A: answers from the six instruction files

How to read this file:

- Every item ends with its source in square brackets: the file, as a path from `plugins/`, and the heading line the text stands under.
- Several heading lines in the source files hold a long dash. This file may not hold that character, so each such heading is written here with a spaced hyphen ( - ) in its place. Nothing else in a heading line is changed.
- "not found" means the files read do not state it.
- Files read: the six named files, and three files reached by following a line that says when to read them: `plugins/keel-workflow/skills/using-keel/references/no-project.md`, `plugins/keel-workflow/skills/keel-orchestrator/references/decisions.md` and `plugins/keel-workflow/skills/keel-orchestrator/references/new-work.md`. Each use of one is marked "found by following".
- No command was run, so the line endings of this file were not measured after it was written.

## Question 1

What are the gates, in order?

- Eight gates, in this order: `ground` -> `investigate` -> `plan` -> `implement` -> `verify` -> `human` -> `enact` -> `record`. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 3 - the pipeline"]
- The pipeline is identical for every project and every actor, and is run per phase in declared run order. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 3 - the pipeline"]
- Three of the gates use a fresh subagent: `investigate` uses fresh advisor subagents (factual questions), `plan` uses a fresh plan-review subagent (findings, not a verdict), `verify` uses a fresh verifier subagent. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 3 - the pipeline"]
- "One phase. Eight gates. Then hand back." The gate table lists the same eight in the same order: `ground`, `investigate`, `plan`, `implement`, `verify`, `human`, `enact`, `record`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- The gate sections are numbered in that order: Gate 1 ground, Gate 2 investigate, Gate 3 plan, Gate 4 implement, Gate 5 verify, Gate 6 human, Gate 7 enact, Gate 8 record. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, headings "## Gate 1 - ground" through "## Gate 8 - record"]
- A planning phase (marked `plan` or `re-plan` at the end of its row) runs the same eight gates, with its kind's fixed checks. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]
- Express or full workstream, the work runs the same eight gates; size decides how much artifact, never how many checks. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0.5 - express or full workstream? (fresh starts only)"]
- The actor never adds, removes or reorders a stage. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 2 - load exactly one actor recipe per phase"]

**The `description:` line of `keel-run-phase` (asked for alongside questions 17 and 20), from the frontmatter before the first heading of plugins/keel-workflow/skills/keel-run-phase/SKILL.md. It states:**

- It executes exactly ONE phase of an existing keel workstream.
- It reads the spec and the phase prompt (for a planning phase, which has no spec yet, its kind's fixed checks and its brief), grounds live before changing anything, does the work or records what the human or a third party did, then hands the result to a FRESH verifier subagent that independently checks every `W<n>.<p>-C<n>` and returns the results table.
- It is dispatched by keel-orchestrator only; never a session entry point, even on "implement phase W4.2" or "just make this change".
- The phase's ACTOR selects what evidence a check accepts (command output for agent, an artifact you point at for self, the received deliverable for external) and never which gates run.
- It resolves FACTUAL unknowns by dispatching fresh advisor subagents with self-contained briefs and proceeds.
- It STOPS and asks the human for anything about scope, cost, risk or irreversibility, and for anything that would contradict a recorded spec Decision.
- It commits approved writes locally and reports; it never pushes, files, signs or enacts on its own initiative.

## Question 2

What satisfies a gate?

- A gate is satisfied only when the artifact exists, the artifact conforms, and the verdict is recorded (charter P3). Every gate is recorded through the wrapper. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- The same three conditions: the artifact exists, the artifact conforms, and the verdict is recorded. The table of each gate's artifact and verdicts is under `# Run one phase` in `keel-run-phase/SKILL.md`. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 4 - gate enforcement"]
- A gate has not happened without its artifact on disk, that artifact conforming, AND a recorded verdict, and the state file outranks the conversation. State is written ONLY through `wrappers/keel-state.ps1`. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, before the first heading (the `description:` line)]
- Exit 96 means the artifact does not conform; the answer is to fix the artifact. If the wrapper refuses, fix the input and never argue with an exit code (charter P4). [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "# keel orchestrator"]
- The `human` gate has no artifact: approval in the conversation. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- A `BLOCKED` verdict at `investigate` needs no artifact. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- An `N/A` verdict at `enact` (no enactment in this phase) needs no artifact. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- Must not record a verdict before the artifact is written; must not skip a gate because the change is small or because the actor was not an agent. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Must not"]
- Must not skip a gate because the change is small: trivial means a briefer artifact, never no artifact. Must not mark anything delivered that the wrapper has not recorded: if it is not in the state file, it did not happen. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Must NOT"]
- Do not re-run a stage whose verdict is already recorded; when the state file and the conversation disagree, the state file is right. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]
- A `self` phase's checks are still artifact-plus-verdict; only the evidence differs. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 2 - load exactly one actor recipe per phase"]
- Where artifacts go: the phase directory `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\`; in a project with `"progress": "repo"` in `keel.json`, `progress\phases\W<n>.<p>\artifacts\` inside the project folder, committed with the project. There, every gate recorded names this machine's person id as its author, so an unregistered machine is refused at exit 95 until it runs `join`, and a phase is run only by its owner: anyone else's gate is refused at exit 88. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]

## Question 3

What must each gate's artifact carry?

Gate `ground`:

- Artifact `grounding.md`; verdict `DONE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- It needs two lines, and the wrapper refuses without them (exit 96): `Measured: <what you actually ran or opened, and what it returned>` and `Not read: <what you did not check, and why it did not matter>`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 1 - ground"]
- For each command, path, count and check the prompt gives outside `## What is already true`, run it or open it before acting on it, and name under `Measured:` which ones were re-taken and what each returned; an instruction not re-taken goes under `Not read:` with the reason. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 1 - ground"]
- Where what is re-derived is an enumerated surface, the re-derivation must differ from the source being checked in population as well as in pattern. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 1 - ground"]
- Recorded with `keel-state.ps1 set-stage -Phase W<n>.<p> -Stage grounding` and `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate ground -Verdict DONE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 1 - ground"]
- Good grounding writes what was actually read and what was not: an inventory whose gaps are unstated reads as complete; say what was skipped and why. [plugins/keel-project/skills/keel-project-context/SKILL.md, "## What good grounding looks like"]

Gate `investigate`:

- Artifact `investigation.md`; verdicts `DONE | BLOCKED`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- It must carry a `Positive control:` line (exit 96). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- Every absence claim needs a positive control: a second query proving the instrument would have found the thing had it been there (charter P7). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- When a dispatch close names paths, each one is named in this gate's artifact (and each file is left in place until the operator says what to do with it); a path the session itself wrote in that window is said to be so. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- `BLOCKED` needs no artifact. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]

Gate `plan`:

- Artifact `plan.md`, read by a fresh subagent; verdicts `APPROVED | REJECTED`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- It carries a `Changes:` section listing exactly what will change: files, documents, forms, accounts, money. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 3 - plan"]
- The section must enumerate, and the check is structural: a `## Changes` heading is accepted as readily as a `Changes:` line, and so are the bold and bullet forms, but the section under it has to carry a list, a table, sub-headings or a code block. Prose alone is refused, and `Changes: none` is the case it is refused for. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 3 - plan"]
- The exit code of that refusal: not found at the plan gate (the general statement is that exit 96 means the artifact does not conform [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "# keel orchestrator"]).
- A planning phase copies one fixed-check template into its `plan.md` (and its verifier brief) as that phase's checks: kind `plan` of a delivery workstream copies `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`; kind `replan` copies `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`; kind `plan` of a planning workstream copies `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, in place of the eight. A `deliver` phase copies none: its checks are the spec's. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Before anything: what kind of phase is this?"]
- A plan reviewer's dispatch close that names paths: each is named in `plan.md`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Then hand it to a fresh subagent - not to the operator"]
- In an express workstream the checks are quoted from `plan.md`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- Recorded once the review round closes: `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate plan -Verdict APPROVED`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### What still reaches the operator"]

Gate `implement`:

- Artifact `changes-<repo>.patch` per declared repo, or `act-log.md`; verdict `DONE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- By actor: `agent` produces `changes-<repo>.patch` per declared repo, or `act-log.md` if the phase declares no repos; `self` produces `act-log.md` with `Done by:` and `Done on:`; `external` produces `act-log.md` naming the third party and the receipt date. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Before anything: what kind of phase is this?"]
- Actor `agent`: one patch per declared repo, taken with `git -C <resolved path for that repo> diff > "<phase dir>/changes-<name>.patch"`; the wrapper refuses if a declared repo has no patch (exit 96). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `agent`"]
- Actor `agent`, no repos declared: `act-log.md` with three lines, `Done by: claude`, `Done on: <yyyy-MM-dd>`, `Produced: <each file you wrote, by path>`. Name what was produced. If the phase did touch code, the repo belongs in the registry (`add-repo`, then `revise-phase -Repos`) and the patch is required again. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `agent`"]
- Actor `self` or `external`: `act-log.md` must carry `Done by:` and `Done on:` (exit 96). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `self` or `external`"]

Gate `verify`:

- Artifact `verify-report.md`; verdicts `PASS | FAIL | INCONCLUSIVE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- It needs a row per check, matching `| W<n>.<p>-C<n> |` and carrying `run-by:`, and a `Positive control:` line (exit 96). The wrapper refuses only a check id with no attributed row anywhere in the file; attribute every row anyway. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- A check that could not be run is recorded as not run, never passed or dropped. A check the spec declared `post-enact` is `INCONCLUSIVE` by that declaration, with the spec's reason in the evidence cell; never record it `PASS`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- The report has a part named `Anything else I noticed`, whose items the delivery record answers. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- In a project that shares its progress, the report is read before it is committed for a user folder path, a machine's name and an entry of the machine's private-names list; the start of such a path is replaced with `%USERPROFILE%`, the name is taken out, and the gate's record says so. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- Recorded with `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate verify -Verdict <PASS|FAIL|INCONCLUSIVE>`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]

Gate `human`:

- No artifact: approval in the conversation; verdicts `APPROVED | REJECTED`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- What is presented in one place: (1) the change set (the patches, or the act log and its evidence); (2) the verify report, including every `INCONCLUSIVE`; (3) the advisor question ledger; (4) any `SUPERSEDED` line this phase wrote; (5) the proposed lines, quoted word for word, `Proposed lines: none` included; (6) every `dispatch-write` friction entry on the phase. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 6 - human"]
- Exit code for this gate: not found.

Gate `enact`:

- Artifact `enact-record.md`; verdicts `DONE | N/A | DEFERRED`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- `enact-record.md` must carry `Reversible:` and `Observable:` lines. The exit code for a missing line: not found. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- Both questions are answered before acting: `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate enact -Verdict DONE -Reversible <none|partial|full> -Observable <yes|no>`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- No enactment in this phase: `-Verdict N/A`, no artifact needed. Irreversible AND currently unobservable: the wrapper refuses `DONE` (exit 95); record `DEFERRED` and hold until the outcome can be read. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- For a plan or replan phase the act is registering the approved rows in the state: answer `-Reversible partial -Observable yes` and record `DONE`, not `N/A`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- An operator's direction that lets one text name a person or credit a view is quoted in `enact-record.md`, beside the act. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- The phase prompt states the same refusal: if reversible=none AND observable=no, the wrapper refuses a DONE verdict (exit 95); record DEFERRED. If there is no enact step the prompt says "none" and the enact gate is recorded N/A. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## The enact step"]

Gate `record`:

- Artifact `delivery-record.md`; verdict `DONE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- It names the phase id in uppercase, carries one evidence reference per declared repo, and gives four answers owed by every phase in every project. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- Answer 1, `Docs impact`: the files under the project's docs root that this phase changed, or `none`. The label is those two words, as a line, a `## Docs impact` heading over the answer, or in bold. `none` is valid and expected, and is the answer every time in a project with no `docs` key in `keel.json`; exit 96 refuses a missing answer only where that key is declared. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- Answer 2, `Remaining phases`: whether the phases still pending in this workstream (scope, order, existence) still hold: `unchanged`, or one line naming what no longer holds; the last phase writes `no phases remain`. The same label forms; no exit code checks it. Where the answer is not `unchanged`, do not re-plan here: finish the record, register the re-plan (`add-phase -Kind replan`), write no prompt for the next phase, and hand back. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- Answer 3: every check the spec declared `post-enact`, by its `W<n>.<p>-C<n>` id, with the observation that settles it (the issue number, what the remote answered, the confirmation reference). `still INCONCLUSIVE` with a reason is a complete answer. No exit code checks this. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- Answer 4: every item a check sent to the verify report's `Anything else I noticed` as deciding nothing: one line each, saying what was done or why nothing was. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- A re-plan's delivery record names each phase it held and the stage it resumes at, one line each, such as `W1.2 resumes at verifying`, read from `status` before this gate's verdict is recorded. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- Recorded with `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate record -Verdict DONE`; this marks the phase `delivered`, after which it cannot be revised (exit 90). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- `record` demands an evidence reference for each declared repo, as `implement` demands a patch. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `agent`"]
- The phase prompt's fixed text: `delivery-record.md` must answer `Docs impact`, written as those two words (`Docs impact`, not `Docs-impact`), with the files under the docs root this phase changed or the single word `none`, for example `Docs impact: none`; a `## Docs impact` heading with the answer under it counts, and so does the bold form; a project with no docs root still owes the line and writes `none`; the wrapper refuses a missing answer at exit 96 only where the `docs` key is declared. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## The delivery record"]
- The gate artifact `delivery-record.md` is not the project-folder write-up `record/W<n>.<p>-delivery.md`; the gate artifact is at `%USERPROFILE%\.keel\projects\<slug>\phases\<id>\delivery-record.md`, or under `progress/phases/<id>/artifacts/` in a project that shares its progress. [plugins/keel-project/skills/keel-project-context/SKILL.md, "## How the documentation accumulates"]

## Question 4

When is an outward act performed and reported instead of asked for?

- The `enact` gate collects two answers before the act, `-Reversible none|partial|full` and `-Observable yes|no`; they decide whether an outward act is asked for, or performed and reported. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- `Reversible: none`: always ask, with no exception, pre-authorisation or confirmation inferred from an earlier broader yes: a signal resolution, a filing, a signed agreement, a broadcast transaction, a closed issue. If unsure which class an act is in, it is this one. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- `Reversible: partial` or `full`, and `Observable: yes`, and the act is inside a change set the human already approved at the `plan` and `human` gates: perform it and report it, in the detail the preview would have carried. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- Where a stage has neither gate, as the close-out is: it meets the third condition instead by the act being a local write inside the project's own folder that the session reports before it hands back; a signals push and a tracker projection are not local writes. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- All three conditions together, or you ask. Reversible but unobservable asks. So does an act outside what was approved: a file nobody was shown, an extra commit, scope added along the way. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- A local commit of an approved write is performed and reported, in every git project (`"git": true` in `keel.json`); it is the operator's standing request. (Details under Question 16.) [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- Pushes are unchanged: a commit made under the commit rule is not pushed by it. A project that shares its progress still commits and pushes an approved plan at once; every other push is previewed, or performed and reported under the three conditions. A phase's own change in a declared repo, the files its patch carries, stays that phase's enact step, even where that repo is the project folder. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- This decides whether to ask, never how: "Asking the human" governs every question. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- `"confirmEveryAct": true` in `keel.json` keeps the old behaviour, every act confirmed, except a local commit made under the commit rule. It is honoured by this prose and nothing else, and a typo in the field fails silently. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- Whether a preview is owed at all is decided by the two answers; `Reversible: none` always asks. Where one is owed, preview the exact thing before it happens (charter P6): the literal text of the form, the exact amount and destination, the exact commit and branch. A preview that summarises is not a preview. Uncertainty defaults to not acting, and uncertainty about which class an act falls into resolves to `none`, which asks. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- For a plan or replan phase the act is registering the approved rows in the state: `-Reversible partial -Observable yes`, recorded `DONE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- The rows are registered at the planning phase's enact step, after the operator approved them at its human gate together with the spec; that approval is the one confirmation, so do not ask again. Never auto-apply `add-phase`. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 1 - the plan is the intent; the state is the record"]
- The commit of a handoff and rebuilt index is performed and reported, not previewed. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Ending a session - write the handoff before you hand back"]
- Must not commit, push, enact, or write to a tracker on your own initiative beyond what the section permits to perform and report; everything irreversible is previewed in its exact final form and confirmed (charter P6). [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Must NOT"]
- Must not commit, push, file, sign, send or deploy on your own initiative beyond what the reversibility rule permits; anything irreversible is always previewed and always confirmed. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Must not"]
- The phase prompt repeats it: do not commit, push, enact, or write to a tracker without an exact preview and explicit confirmation, beyond what that section permits; a local commit of an approved or gate-required write in the project folder is made and reported, not previewed; anything irreversible is always previewed and always confirmed. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## Do not"]
- No session runs these three unprompted: `signals-push -Apply`, `signals-target -Repo` and `signals-name -Allow`; each is the operator's decision. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "### Signals cross machines; improvements cross back"]
- The decision brief template is not used to decide WHETHER to ask: reversibility settles that. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## Do NOT"]

## Question 5

What must a question to the operator do, what shape does it take, and what are the three marks?

- Every identifier keel generates (`S0007`, `P25`, `D4`, `W4.2`, a gate name such as `enact`, `exit 90`) is jargon to the person asked, and an answer to a question written in it is not consent. This applies to every question any keel skill puts to the human, and hardest to `keel-run-phase`'s `human` gate. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Asking the human - the question must be answerable without keel's vocabulary"]
- The form: a plain-text question, and a reply in whatever shape they like. Ask in the ordinary reply, never as a multiple-choice control: one question at a time, its options written out as text, and an explicit invitation to reply in prose, including to ask about an option instead of choosing one. [same file, same heading]
- Five things a reply may be, all answers: a choice; a choice with a caveat; a question about one option; a rejection of every option; a different option they name. Answer a question back and re-ask. Never read a reply that picks nothing as consent, and never re-ask the same question unchanged. [same file, same heading]
- Obligation 1: expand every identifier on first mention, inside that question (signal ids, charter principle numbers, decision ids, workstream and phase ids, gate names, exit codes); not in a linked file and not earlier in the conversation. [same file, same heading]
- Obligation 2: lead with what is at stake, in one sentence, before the options. [same file, same heading]
- Obligation 3: name irreversibility in the question itself, in the words the human is choosing between, not only in a preview attached to it. [same file, same heading]
- Obligation 4: measure a factual claim before putting it inside an option, or label it unmeasured there (what a mechanism does, what a setting enforces, what a check would catch): run it, or write *unmeasured* in the option's own words. [same file, same heading]
- Obligation 5: say what the work was, in plain language, before the options, whenever the question rests on records the human has not read: what the project is for, what was tried, what came back. At most five short sentences, with no file names, version numbers, counts or process history; a measurement goes inside the option it supports. Two more lines when they apply, not counted in the five: where the decision is about what a table, column, figure or file will hold, one or two real instances worked through, their own rows (under quarantine, in the conversation only, never in a tracked file); and where the question touches an earlier decision, that decision. [same file, same heading]
- The shape is fixed, in this order, a blank line between each: a heading naming the decision; one bolded sentence of stake; the recap; a line naming irreversibility, or saying plainly that nothing here is irreversible; the options, each set apart from its neighbours, the recommended one first and marked; one short paragraph saying why it is recommended; the invitation to reply in prose, on its own line. [same file, same heading]
- Three marks, each with one job, and no others: 🔶 the heading of a question put to the operator, ✅ the recommended option, ⚠️ an act that cannot be undone. [same file, same heading]
- A file is named by its full path, as text, in everything a session writes to the operator (a question, a step, the change set at the `human` gate, a hand-back or report); never a link to a place outside the project folder, which can open nothing and raise no error. [same file, same heading]
- Build the question from the template: fill `${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/templates/DECISION_BRIEF.md` before rendering any question that reaches the operator. Nothing enforces this. [same file, same heading]
- Where the question touches an earlier decision it shows four things in plain words: what was decided; who decided it; why, in the row's own reasoning; what keeping it costs now. Then the options, one of which is always keeping it. Where a row does not say who decided it, say so and do not guess. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## An earlier decision is a tradeoff to show, not a rule to enforce"]
- The template: a shape a question is built from, not a checklist to grade one against; fill every `{{...}}`. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, before the first heading]
- Template section 1: one sentence, before the options, of what changes for them depending on which option they pick. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## 1. AT STAKE - one sentence, before the options"]
- Template section 2: a table of each identifier and the words that replace it in the question. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## 2. PLAIN WORDS - every identifier, expanded here and used expanded below"]
- Template section 3: what the project is for (one sentence); what was tried and by whom (one or two sentences); what came back (one or two sentences, its measurement in section 5); the earlier decision this touches (what was decided, who decided it, why, what keeping it costs now) or `none`; one or two of their own real instances where the decision is about what a table, column, figure or file will hold (in conversation only if the project has quarantine on) or `not a data-shape question`. Skip the three recap slots only when the question rests on nothing the operator has not seen; if unsure whether they have read something, they have not. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## 3. WHAT THIS IS ABOUT - the work they did not watch"]
- Template section 4: `Reversible:` (none / partial / full) and `Observable:` (yes / no), copied from the answers collected at the enact gate, and the sentence naming what cannot be taken back in the words they are choosing between; if nothing is irreversible, say so and say how each option is undone. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## 4. WHAT CANNOT BE UNDONE"]
- Template section 5: two to four options; each has a label in plain words, what happens if they pick it (one or two sentences), `Claims:` each with the command and its actual output or the single word UNMEASURED, and `Costs:`; then `Recommendation:` which one and the single reason. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## 5. THE OPTIONS - each claim measured, or labelled unmeasured"]
- Template section 6, the assembled question: order is the stake, the recap, irreversibility, the options with their claims, the recommendation, with the recommended option first; asked as plain text in the reply. Rendered as: a heading `# 🔶 {{the decision, in one line}}`; the stake in bold; the recap; `⚠️ **{{what cannot be undone}}**` or "Nothing here is irreversible."; `## The options` with the recommended one first as a quoted block marked ✅; `## Why I recommend {{A}}` with one short paragraph; and the line "**Reply however you like** - pick one, name a different option, or ask about any of them." [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## 6. THE QUESTION, ASSEMBLED"]
- Template prohibitions: do not ship the brief with a `{{...}}` left in it; no identifier in section 6 that section 2 does not expand; no claim in section 5 with neither a measurement nor the word UNMEASURED; do not answer section 3 with the phase id and the document paths; do not restate the five obligations in a filled copy; do not use it to decide WHETHER to ask. [plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md, "## Do NOT"]
- At the human gate, where the change set holds an outward act, the question names each act and asks for it by name: end the question with the acts in plain words, each with its target, such as "push these two commits to `main` on `origin`", and ask the operator to say which they approve. A reply that names the act approves that act. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 6 - human"]
- STOP and ask the human, in plain text, for anything about scope, cost, risk, irreversibility, or a person, and for anything that would contradict a recorded Decision; put a decision to them as a tradeoff, not as a rule they must repeal. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- An express-or-full question is put as a plain-text question carrying a recommendation, not an open question ("Recommend, do not interrogate"). Found by following the line under "## Step 0.4 - what SIZE of thing is this?" in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md. [plugins/keel-workflow/skills/keel-orchestrator/references/new-work.md, "## Step 0.5 - express or full workstream? (fresh starts only)"]

## Question 6

What happens when `new-iteration` exits 2?

- Exit 2 is `CAP-REACHED`: STOP. Nothing was incremented and nothing was created. Run `set-stage -Stage escalated` and hand the accumulated feedback to the human. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 5 - loops"]
- The cap is the script's verdict, not the session's memory of how many times it has looped. The refusal prints every round's detail and any lift, oldest first; put those lines in front of the human. [same file, same heading]
- Every `-Detail` states how many findings the round returned and whether any of them is in a measured fact rather than in prose about one, so the details show the human the trend when they decide. [same file, same heading]
- Exit 0, by contrast: re-dispatch with the feedback as additional input. [same file, same heading]
- The operator can lift the cap for one phase, on the record: `keel-state.ps1 lift-cap -Phase W<n>.<p> -Rounds <n> -Detail "<the operator's own words>"`. Only on their words, and only when they have said it, never inferred from an earlier, broader yes. The default cap and every other phase are unchanged. The wrapper cannot verify that the words came from the operator; it is honoured by prose and nothing else; the lift is dated and visible in the next refusal. [same file, same heading]
- After a lift, issue the refused `new-iteration` again with the same `-Detail`, because the refusal recorded nothing; a phase set `escalated` resumes at its next `record-verdict`. [same file, same heading]
- At the plan gate: exit 2 means the cap is reached: stop, set stage `escalated`, and hand the findings to the operator. The review shares the phase's iteration budget with the `verify` and `human` loops. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Then hand it to a fresh subagent - not to the operator"]
- At the verify gate, on `FAIL`: `new-iteration -Trigger verify`; exit 2 means the cap is reached: stop, set stage `escalated`, and hand the feedback to the human. Example detail: `4 findings, 1 in a measured fact: C3's count was taken before the last edit`. The cap is raised only with `lift-cap`, for this phase and on the operator's own words. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- On a later resume, `status` prints `STOP: N phase(s) escalated`: a prior session hit the iteration cap; tell the human before anything else; do not retry. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]
- The number the cap is set at: not found.

## Question 7

What must a wait record?

- The command: `keel-state.ps1 set-waiting -Phase W<n>.<p> -WaitingOn "<who or what>" -ReviewOn <yyyy-MM-dd>`, used when a phase cannot proceed because someone else has it. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 6 - waiting is a first-class state"]
- Both `-WaitingOn` and `-ReviewOn` are mandatory (exit 95). "them" is not a name, and a wait with no review date is an abandoned phase wearing a status (charter P19). [same file, same heading]
- `status` surfaces waits whose review date has arrived under `CHASE:`. `clear-waiting` when it unblocks. Do not use `waiting` for work simply not started. [same file, same heading]
- At the investigate gate: if the phase is blocked on someone else, use the waiting state instead of `BLOCKED`: `keel-state.ps1 set-waiting -Phase W<n>.<p> -WaitingOn "<name and role>" -ReviewOn <yyyy-MM-dd>`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- In a phase prompt (only for `self` and `external` phases that depend on someone else): `Waiting on:` who or what, a name and a role, never "them"; `Expected turnaround:` how long, and on what basis; `Review on:` a date as YYYY-MM-DD; and the `set-waiting` command. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## If this phase waits"]
- `OVERDUE:` / `CHASE:` in `status` mean a deadline passed, or a wait is due for review. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]

## Question 8

What goes to the operator and not to the implementer?

- Five classes reach the operator: scope, cost, risk, irreversibility, and anything involving a person; and a contradiction with a recorded Decision reaches them too. A reviewer can decide whether a plan is internally consistent, whether a check can fail, whether a step is missing; it cannot decide whether the work is worth doing, what it may cost, what it commits somebody to, or whether an earlier decision still holds. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### What still reaches the operator"]
- Everything else (a missing file, a check that cannot fail, a step in the wrong order, a contradiction with a fact the spec records: a path, a count, a step) goes to the implementer and never to them. [same file, same heading]
- The `human` gate before `enact` is untouched: that is where those five classes legitimately land and where an irreversible act is authorised. [same file, same heading]
- At investigate: STOP and ask the human for anything about scope, cost, risk, irreversibility, or a person, and for anything that would contradict a recorded Decision (the spec's, its epic's or the project charter's); those are not facts to look up. Factual unknowns go to a fresh advisor subagent. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- A decision contradiction reaches the operator at every gate; a fact contradiction does not. A plan, a finding or a request that would contradict a recorded Decision goes to the operator: at `investigate`, at `plan` (a plan reviewer classes it `escalate`), and at `verify` when a failed check is enforcing a decision they want changed. One that contradicts a fact the spec records goes to the implementer: a fact is measured, not chosen. A check counts as a fact unless it was written from a recorded Decision. When nothing suggests they want the decision changed, the question is short and recommends keeping it; it still goes to them. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## An earlier decision is a tradeoff to show, not a rule to enforce"]
- A session never sets a decision aside on its own judgement; a fact contradiction is still the implementer's. [same file, same heading]
- The plan reviewer's findings go back to the implementer as an iteration, not to the operator; the plan is handed to a fresh subagent, not to the operator. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Then hand it to a fresh subagent - not to the operator"]
- A check that fails because it enforces a decision the operator now wants changed is not the implementer's to repair. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- At the cap (exit 2) the accumulated findings or feedback go to the operator. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Then hand it to a fresh subagent - not to the operator" and "## Gate 5 - verify"]
- Files a dispatch close names are left in place until the operator says what to do with them. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- Every auto-resolved question is logged with `open-question` and re-surfaced at the human gate: the session may resolve facts itself, but the human sees every one before approving. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- The plan is read by a fresh subagent, not ratified by the human. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Must NOT"]
- Operator's own decisions: `signals-push -Apply`, `signals-target -Repo`, `signals-name -Allow`. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "### Signals cross machines; improvements cross back"]
- A fact (a check or control measured wrong, with no decision behind it) needs no approval from the operator, though its `SUPERSEDED` line is shown to them at the `human` gate. Found by following the line under "## An earlier decision is a tradeoff to show, not a rule to enforce" in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md. [plugins/keel-workflow/skills/keel-orchestrator/references/decisions.md, "## An earlier decision is a tradeoff to show, not a rule to enforce"]

## Question 9

What does a helper's brief hold, and how is a helper's dispatch opened and closed?

- An advisor's brief comes from `templates/ADVISOR_BRIEF.md` and must be self-contained: paths, commands, the exact question, the output format, and the prohibition "do NOT load or invoke any keel-* skill". The advisor returns a summary and a path, never its whole investigation. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- How any helper is started: with the Agent tool, as type `keel-workflow:keel-helper`, or the default type where that one is not offered. Its prompt is the brief's absolute path and a value for each slot, under the slot's own label, never the brief's text: the helper reads its brief itself, so the session does not take it in to fill it. [same file, same heading]
- An advisor's slots: the question; where to look; the scratch folder; the commands; the control you ran, its output, its output when the instrument is broken, and where it was run. [same file, same heading]
- On a re-plan from a meeting, the reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`, bracketed like any other dispatch. [same file, same heading]
- Bracket every dispatch: run `dispatch-open` before handing the brief over, and `dispatch-close` with the same name when the helper returns: `keel-state.ps1 dispatch-open -Phase W<n>.<p> -Name "advisor <n>"` and `keel-state.ps1 dispatch-close -Phase W<n>.<p> -Name "advisor <n>"`. [same file, same heading]
- Fill the brief's scratch folder, `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`, which the close does not read. [same file, same heading]
- When a close names paths, name each one in the gate's artifact and leave each file in place until the operator says what to do with it. The close knows only that a path changed while the helper was out, so a path the session wrote itself in that window is said to be so. Gates 3 and 5 do the same around their helpers. A clean close prints nothing. [same file, same heading]
- The dispatching session owes a control for any it proposes: before handing a brief over (advisor brief, verifier brief), run any positive control suggested in it, or label it unmeasured in the brief's own words; state what it printed and what it prints when the instrument is broken. [same file, same heading]
- Say where the control was run: beside each control a brief carries, the folder it was run from, the commit that folder was at, and whether it was a working copy or a worktree. [same file, same heading]
- Plan reviewer: briefed from `templates/PLAN_REVIEW_BRIEF.md`; its slots: the phase; the paths of `plan.md`, the spec and its section, the phase prompt, `grounding.md`, `investigation.md`, the charter or epic document and `keel-state.ps1`; the scratch folder; gate 2's control slots. Bracketed with `dispatch-open -Phase W<n>.<p> -Name "plan reviewer round <n>"` and `dispatch-close`. It returns findings, not a verdict. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Then hand it to a fresh subagent - not to the operator"]
- Verifier: briefed from `templates/VERIFIER_BRIEF.md` and bracketed with `dispatch-open -Phase W<n>.<p> -Name "verifier round <n>"` and `dispatch-close`. Its own report is not compared; a close naming any other path is handled as gate 2 says. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- Verifier's slots: the phase, the actor and the claim; the phase directory, the project folder and what changed; each check; gate 2's control slots; what a previous round confirmed, or `first round, nothing carried forward`; what a repair has touched since, or `no repair since the previous round`; the report's path. Quote each check, never reword it, from the spec's phase row, or from `plan.md` in an express workstream: an amended check as amended, naming the row or note that amended it, and a `SUPERSEDED` one with its declaration, its line and the replacement. [same file, same heading]
- Where the reader is a subagent, the re-measurement obligation travels in the brief, because a helper loads no keel skill. `VERIFIER_BRIEF.md` requires a slot naming the quantities and quotations a previous round confirmed, to be re-run and not inherited, filled on every brief, with a token of its own for a round that carried nothing: a slot arriving missing is something the verifier reports. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Material keel produced is re-measured before you act on it"]
- A planning phase copies its kind's fixed-check template into its verifier brief, and gives the fixed checks and the source its brief names to the plan reviewer and the verifier as the checks. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Before anything: what kind of phase is this?"]
- The fresh plan reviewer is asked which lines of an outbound draft name or credit a person, and which unsourced lines are missing from the `Proposed lines:` list. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Text that leaves the project names no one, and marks what the session proposed"]
- Every `dispatch-write` friction entry on the phase is presented at the human gate: each path a helper's dispatch found written while it was out, with the file still in place. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 6 - human"]
- Scratch that is not an artifact (a verifier's fixtures, a copy of state) goes under the `%USERPROFILE%` path, this machine's alone and never committed. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "# Run one phase"]
- The full text of the brief templates themselves (`ADVISOR_BRIEF.md`, `PLAN_REVIEW_BRIEF.md`, `VERIFIER_BRIEF.md`, `TRANSCRIPT_BRIEF.md`): not read, because the files tell the session not to take a brief in; nothing beyond the items above is stated in the files read.

## Question 10

What are the rules for a control?

- Rule 1: a control must vary the one thing that could make the claim wrong, and hold everything else fixed. The rule in `keel-plan-workstream/SKILL.md` (a control must exercise the same pattern as the claim it supports) fixes what is held constant; this names what must move. Varying the wrong thing is the ordinary failure: an absence-of-access claim controlled by the same tool against a different source, or one spelling controlled by the same spelling in a different file, returns agreeing numbers that are wrong together. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## A control varies the one thing that could make the claim wrong"]
- Rule 2: state what the control printed, and what it prints when the instrument is broken. A control whose broken-case output is not stated has not been shown to discriminate; one whose output is not stated at all has not been shown to have been run. [same file, same heading]
- Rule 3: where the claim is that a set is complete, the two readings must differ in population as well as in pattern. A file filter, a directory, a glob, an extension or a shared vocabulary is one instrument wearing two names. [same file, same heading]
- Rule 4: where the claim enumerates a set, the enumeration must be list-independent: derive the set from the structure of the source (its headings, its own vocabulary, the tree itself) and use a name list only as a corroborating wider net, never as the instrument. A list carried in from a spec, a brief or a previous session reproduces whatever that list already missed. [same file, same heading]
- A re-measurement carries a positive control of its own and inherits none: the control behind the original figure was run against a tree that has since moved (charter P7). [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Material keel produced is re-measured before you act on it"]
- Every absence claim needs a positive control: a second query proving the instrument would have found the thing had it been there (charter P7). `investigation.md` must carry a `Positive control:` line (exit 96). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 2 - investigate"]
- The dispatching session owes a control for any it proposes: run it before handing the brief over, or label it unmeasured in the brief's own words; a control that does not work returns INCONCLUSIVE on a phase that was fine. State what it printed and what it prints when the instrument is broken. [same file, same heading]
- Say where the control was run: the folder, the commit that folder was at, and whether it was a working copy or a worktree. [same file, same heading]
- `verify-report.md` needs a `Positive control:` line (exit 96). [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- At ground, where what is re-derived is an enumerated surface, the re-derivation must differ from the source in population as well as in pattern. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 1 - ground"]
- In a phase prompt each check carries: `Positive control:` the query proving the instrument works, if this proves an absence, AND what it actually printed; `Broken-instrument output:` what that same query prints when the thing is absent or the pattern is wrong, or `not established`; `Run by:` agent / human, decided at planning time, not at verify time. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## Checks this phase must pass"]
- Every claim of absence carries a positive control: a second query proving the instrument would have found the thing had it been there (charter P7). [plugins/keel-project/skills/keel-project-context/SKILL.md, "## Tier 2 - live measurement"]
- A one-line change still gets grounding, a positive control, an independent verify and a delivery record. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## What routes here"]
- A control measured wrong, with no decision behind it, keeps its text and gains a dated `SUPERSEDED` line. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## An earlier decision is a tradeoff to show, not a rule to enforce"]

## Question 11

How does a session end?

- A session that ends while work remains writes a handoff through the wrapper before it hands back: `keel-state.ps1 handoff -Next "<what the next session should do>" -Detail "<the measurement that makes it next>"`. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Ending a session - write the handoff before you hand back"]
- Write one when `status` would not print a `brief:` line, which it prints only when the next item is a phase carrying a `promptPath`. One exception: a next item of `close W<n>` owes no handoff. [same file, same heading]
- The table: next item a phase with a prompt (any kind): `brief:` printed, no handoff. A phase with no prompt (an express workstream's phase, or a planning phase registered without one): not printed, handoff yes. `close W<n>`: not printed, no handoff (its input is the workstream's own records). Nothing named (an unordered project with nothing pending, or every item waiting): not printed, handoff yes. [same file, same heading]
- Both arguments are mandatory (exit 95); `-Detail` is what makes `-Next` arguable. [same file, same heading]
- At the `using-keel` Step 3 boundary, pass `-Path`: the working directory is not the project there. [same file, same heading]
- Never hand-write one: the verb stamps the file with the state revision, and `status` marks it `STALE` once the state moves past it. [same file, same heading]
- Write it last: every recorded verdict advances the state revision. The same `-Next` overwrites the same file. [same file, same heading]
- Then rebuild the document index, and commit both together, at every boundary, the session that creates a project included: the handoff is under `plan/handoffs/`, which the index covers. One order and no other: write -> repair -> rebuild -> commit together. [same file, same heading]
- Repair is the line-ending step: where the tool that wrote a file and the project's `.gitattributes` disagree, normalise the file before the rebuild (a repair after it stales the index again); decide whether anything is owed by counting bytes, never by matching a pattern against lines. [same file, same heading]
- Rebuild with the command under "Rebuilding the index" in `keel-project-context`, the only place it is written; load that skill first if this session has not. [same file, same heading]
- Commit together: stage the handoff and the rebuilt `reference/INDEX.md` in one commit (the checker reads the working tree, never the git index, so a rebuild not staged commits a stale index). The commit is performed and reported, not previewed. [same file, same heading]
- This section is that order's only full statement; where a skill that spells the steps out for its own case disagrees, this section is right. [same file, same heading]
- The rebuild command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1" -Write`, run from the project folder whenever documents change, and always at close-out. [plugins/keel-project/skills/keel-project-context/SKILL.md, "## Rebuilding the index"]
- Within a phase, before handing back: the next phase's prompt is written and registered, one line is added to the spec's section 5, the index is rebuilt in the same commit (staging the spec and the rebuilt `reference/INDEX.md` together), and the commit is made and reported. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Write the next phase's prompt - this is where later prompts come from"]
- Then the whole shape is rendered (both `tree` and `goal-coverage`), and before handing back the handoff is written. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Then render the whole shape"]
- One phase, then hand back to `keel-orchestrator`; never run a second phase. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Must not"]
- The session that delivers a re-plan ends at its record gate and does not then run a held phase. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 3.5 - the plan changed (re-planning mid-workstream)"]
- `next: close W5`: dispatch `keel-close-workstream`; no handoff is owed for it. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]
- A commits-not-on-the-remote line: push it, or say in the handoff why not. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]
- At the no-project boundary the handoff verb needs `-Path`. Found by following the line under "## Step 3 - no project here" in plugins/keel-workflow/skills/using-keel/SKILL.md. [plugins/keel-workflow/skills/using-keel/references/no-project.md, "## Step 3 - no project here"]

## Question 12

What may text that leaves the project not hold?

- Text that a phase or keel itself publishes outside the project names no one, and does not say who decided, wanted, proposed, agreed or said anything. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Text that leaves the project names no one, and marks what the session proposed"]
- What counts as published: signal text (a signal's title, detail and evidence, a sighting's detail and evidence, a resolution's text; the wrapper publishes each verbatim and adds no person text of its own); tracker cards (title, description and checklist, as `keel-tracker` composes them); a phase's outbound drafts (a ticket or a description on another team's tracker, an email or a message, a document handed to someone outside the project); pull request text (title and body). [same file, same heading]
- Not published, and not governed: the project's own records (state, specs, Decision rows, delivery records, handoffs, the charter, the friction and question ledgers) and commit messages, which go on saying who decided what. [same file, same heading]
- The rule: no person's name. No attribution of a decision, wish, proposal, agreement or statement to anyone, by name or by a role that stands for a person ("the operator", "the manager", "a reviewer"), the operator's own words included. A decision is stated as the decision ("the default is X", never "the operator decided X"); a quotation, where needed, carries no speaker. A field that exists to hold a person, an assignee or a reporter, is untouched. [same file, same heading]
- The one exception: the operator's direction for one particular text, that a person be named or a view credited in it, in that text alone. Their words are quoted in the phase's `enact-record.md`, beside the act, or, for a signal or a resolution sent from a close-out or a triage (no enact record), in the hand-back that reports the push or the close. [same file, same heading]
- Published text already written is not rewritten: issues, comments and local signal records stay. [same file, same heading]
- Marking what the session proposed: a draft carries, beside it and never inside it, a list headed `Proposed lines:` quoting word for word each line the session wrote with no source behind it (no document, record, transcript, code or measurement it can point at). The likeliest: a requirement, an acceptance criterion, a recommended method, a date or figure not taken from a source. A draft with no such line carries `Proposed lines: none`. [same file, same heading]
- No preview says the text is sourced as a whole, in any words, unless the list reads `Proposed lines: none` and a fresh reader has checked the draft against its sources. The human-gate preview quotes the list word for word as its fifth item. [same file, same heading]
- The who-decided label is for the project's own records: text that leaves the project names no one. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## An earlier decision is a tradeoff to show, not a rule to enforce"]
- A draft of text that leaves the project (a ticket, a message, a document for someone outside it) names no one and carries its `Proposed lines:` list beside it. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `agent`"]
- The text sent is the text approved at the human gate. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 7 - enact"]
- Related, on committed artifacts in a shared project rather than published text: the verifier's report is read before commit for a user folder path, a machine's name and an entry of the machine's private-names list. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- Related, on quarantine: do not repeat identifying detail out of a quarantined project; describe what a document establishes without reproducing the identifiers in it (charter P23). [plugins/keel-project/skills/keel-project-context/SKILL.md, "## Must not"]

## Question 13

What is re-taken from material keel itself wrote?

- Before acting on a claim in any keel-produced report or document, one a later session reads or one this same session reads a round later, re-take that claim from the thing it describes, over the population the source stated: a quantity, a quotation, an attribution or an identifier is re-measured, never carried forward. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Material keel produced is re-measured before you act on it"]
- A re-measurement carries a positive control of its own and inherits none. [same file, same heading]
- It bites on checkable claims, not whole reports: a quantity, a quotation, an attribution (which file, which section, whose words) or an identifier (an id, a hash, a version, an issue number), each of which a command can answer. Reasoning, judgement and a recommendation are not re-measured. [same file, same heading]
- Three classes, read at three moments: a phase prompt's prose outside `## What is already true` (what the phase changes, its checks, its out-of-scope list, its enact step), read at `keel-run-phase` gate 1; a fresh subagent's report and the corrections it proposes (a plan reviewer's at gate 3, a verifier's at gate 5); the author's own repair between verify rounds, which the next verifier does not read: it re-runs the check rows. [same file, same heading]
- It attaches to the correction a reviewer proposes, not to the defect it refutes: a refutation arrives measured; a proposed replacement often arrives asserted, and that one is the session's to re-take. It attaches hardest where the session agrees: the correction about to be applied without argument is the one to re-take. [same file, same heading]
- Where the reader is a subagent, the obligation travels in the brief (the `VERIFIER_BRIEF.md` slot). [same file, same heading]
- The `handoff:` line names a document, and its stamp dates that document without checking it: re-measure its claims before acting. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 0 - resume or start"]
- At ground: re-measure what the phase depends on; the prompt's "what is already true" is a dated snapshot from planning and may have moved. Everything else the prompt says is keel-produced material too (`## What this phase changes`, `## Checks this phase must pass`, `## Out of scope for this phase`, `## The enact step`), and so are the spec's section 1, the previous phase's delivery record, any `record/` deliverable it points at, and an advisor's answer at gate 2. The rule covers gates 3, 5 and 6 as well. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 1 - ground"]
- Re-take the prompt's instructions, not only its facts: each command, path, count and check the prompt gives outside `## What is already true` is run or opened before acting on it and named under `Measured:`; one not re-taken goes under `Not read:` with the reason. [same file, same heading]
- At verify, two classes meet: the verifier's report with the corrections it proposes, and the session's own repair between rounds, which only the carried-forward slot, filled on every brief, gives a reader. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- The phase prompt's own words: what planning measured is a snapshot, not a guarantee; re-measure anything about to be depended on. Checks copied into the prompt that disagree with the spec: the spec is right and the prompt is stale; say so and do not resolve it silently. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## What is already true" and "## Checks this phase must pass"]
- A document says what was true when written, never what is true now; a live question is measured now. [plugins/keel-project/skills/keel-project-context/SKILL.md, "## The one rule that makes this trustworthy"]

## Question 14

What does the actor change?

- The phase's actor selects which evidence a check accepts, and nothing else. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 2 - load exactly one actor recipe per phase"]
- An `agent` phase's recipe is at gate 4 of `keel-run-phase`. Read `references/actor-recipes.md` when the actor is `self` or `external`, or when a check names a surface (a web page, a mobile app, an API), and load the one recipe that matches. [same file, same heading]
- The actor must never add, remove, or reorder a stage (charter P18). A `self` phase's checks are still artifact-plus-verdict; only the evidence differs. Writing "skip verify, the human did it themselves" is the pipeline forking: stop. [same file, same heading]
- The actor recipe selects which evidence a check accepts and never forks the pipeline. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, before the first heading (the `description:` line)]
- The actor selects what evidence a check accepts (command output for agent, an artifact you point at for self, the received deliverable for external) and never which gates run. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, before the first heading (the `description:` line)]
- The actor is read from `status`. `agent`: the session is doing the work, and implement produces `changes-<repo>.patch` per declared repo, or `act-log.md` if the phase declares no repos. `self`: the session is recording what the human did; `act-log.md` with `Done by:` and `Done on:`. `external`: recording what a third party delivered; `act-log.md` naming them and the receipt date. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Before anything: what kind of phase is this?"]
- On a `self` or `external` phase the session is a scribe and a checker, not a doer: do not narrate the act as though performed, and do not record it as done until there is evidence. [same file, same heading]
- An `agent` check accepts command output pasted verbatim, a patch, a headless render or a live query, never a summary of one. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `agent`"]
- `self` or `external`: the human or the third party acts; the session does not. Read `keel-orchestrator/references/actor-recipes.md`, under `## The three actors`, for how the steps are given and what evidence counts. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `self` or `external`"]
- On `self` and `external` phases the verifier checks the evidence of the act, and evidence it cannot inspect is `INCONCLUSIVE`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- Must not skip a gate because the actor was not an agent; must not claim an act not performed. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Must not"]
- The pipeline is identical for every project and every actor. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 3 - the pipeline"]
- The actor is declared in the prompt header (`Actor: agent / self / external`) and on `add-phase -Actor <actor>`; the wait block of a prompt is only for `self` and `external` phases. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "# W{{N}}.{{p}} - {{short name}}" and "## If this phase waits"; plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Step 1 - the plan is the intent; the state is the record"]
- The contents of `references/actor-recipes.md`: not opened.

## Question 15

What does a repair after a passed verify require?

- A repair after a PASS is followed by another verify round. If anything the verifier read (a deliverable, a patch, a record it checked) changes after it returned `PASS` or `INCONCLUSIVE`, run another round before the human gate. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- The wrapper fingerprints what was verified, and the `human`, `enact` and `record` gates and `status` warn when it has moved, and still record: the gates name up to ten paths, `status` the count and the first. [same file, same heading]
- Not moves: the writes gates 6 to 8 require (the enact and delivery records, the commit, the spec line, the next prompt, a line-ending repair to a pinned file, the index rebuild, the handoff) and, usually, a version acknowledgement changing only `keelVersion` in `keel.json`. [same file, same heading]
- Known to warn, in an incomplete list: a `keel.json` already differing at verify, a tree over the path cap, a `keel.json` reached through a declared repo. [same file, same heading]
- The next verifier brief's slots say what a previous round confirmed (or `first round, nothing carried forward`) and what a repair has touched since (or `no repair since the previous round`). [same file, same heading]
- The session's own repair between rounds is keel-produced material that the next verifier does not read (it re-runs the check rows), so it is re-measured. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Material keel produced is re-measured before you act on it"]
- Run `keel-state.ps1 status` before presenting at the human gate, and put any warning about this phase's verify binding in front of the human with the change set: the `human` gate's own comparison runs only when its verdict is recorded, which is after the approval it should inform. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 6 - human"]
- At record: an answer to an `Anything else I noticed` item that edits something the verifier read is a repair, and another verify round follows. The patch stays as gate 4 took it (the enact commit moved `HEAD`, so taking it again would read as a move); if a repair after verify really changed the work, re-take it and run another verify round. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 8 - record"]
- A failed verify that needs a repair goes through `new-iteration -Trigger verify`, with the detail stating the count of findings and whether any is in a measured fact. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]

## Question 16

How is a local commit made?

- A local commit of an approved write is performed and reported, in every git project (`"git": true` in `keel.json`): commit locally, in the project folder's own repo, each write made there that the operator approved (a spec, a prompt, an epic ledger, a charter, goals, a decision row) or that a passed gate or a close-out requires (a delivery record, a spec line, the next prompt, a handoff, a line-ending repair, an index rebuild, a close-out's stamp and sections, a `reference/` note). [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Whether to ask, or to act and report - reversibility decides"]
- Commit each step's writes together once the step is complete and the index is rebuilt, and report each commit by its short hash, its subject and its files. This is the operator's standing request; a session's own default of committing only when asked does not override it. [same file, same heading]
- How it is made: stage by path only the files this session wrote, never with `git add -A`, `git add .` or `git add -u`. A path that held uncommitted changes before this session wrote it is left uncommitted and named in the report, as is anything else left uncommitted. Never pass `--no-verify`; never amend or rewrite a commit. A commit the project's hook refuses is fixed at its cause and made again, or reported as not made. The message is a subject line, a blank line, then the body. [same file, same heading]
- A commit made under this rule is not pushed by it. [same file, same heading]
- `"confirmEveryAct": true` does not stop a local commit made under the commit rule. [same file, same heading]
- The handoff and the rebuilt `reference/INDEX.md` are staged in one commit, in the order write -> repair -> rebuild -> commit together; performed and reported, not previewed. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Ending a session - write the handoff before you hand back"]
- A local commit of an approved or gate-required write is not on the session's own initiative. [plugins/keel-workflow/skills/keel-orchestrator/SKILL.md, "## Must NOT"]
- At record: the spec and the rebuilt `reference/INDEX.md` are staged together; make that commit, with the gate's other writes in the project folder, and report it. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Write the next phase's prompt - this is where later prompts come from"]
- On an external repo: preview every commit against it exactly as a deploy would be previewed. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "### Actor `agent`"]
- `git` in `keel.json` says whether the project's folder is a repo, and decides whether "commit" is even a step. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Step 2 - read `keel.json` before anything else"]
- A local commit of an approved or gate-required write in the project folder is made and reported, not previewed. [plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md, "## Do not"; plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Must not"]

## Question 17

How does a session find out where it is, and what does it read first?

The `description:` line of `using-keel` (frontmatter, before the first heading of plugins/keel-workflow/skills/using-keel/SKILL.md) states:

- It activates keel: the REQUIRED, ALWAYS-FIRST entry point for ANY work inside a keel project folder (any folder with a keel.json at or above it), however small.
- Invoke it BEFORE reading files, asking questions, or calling any other keel-* skill whenever the request touches a project at all: a named workstream ("W4", "phase W4.2"), a tracker card, OR a bare request like "fix this", "what should I do next", "chase the accountant", "add a screen", "file the return", "start a new project".
- Small, obvious and one-line tasks route through here TOO; that is the point, not an exception.
- What must never happen is a bare verb reaching a stage skill directly: keel-plan-project, keel-plan-epic, keel-plan-workstream, keel-run-phase and keel-close-workstream are not entry points, because a stage reached directly is a stage reached without its gates.
- Only a pure question about how keel itself works, with no work requested, is answered read-only instead.

Answer:

- Keel runs planning and delivery for every keel project on this machine; a project is any folder with a `keel.json`. The session is not here to do the work: it establishes where it is and hands off. [plugins/keel-workflow/skills/using-keel/SKILL.md, "# Using keel"]
- It runs `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/wrappers/keel-state.ps1" resolve`. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Step 1 - where am I?"]
- The active project is derived from the working directory (charter P20): the wrapper walks up to the nearest `keel.json`. Never ask the user which project this is when a command can answer it, and never carry a project name forward from earlier in the conversation. [same file, same heading]
- Exit 0, a project: inside a project, go to Step 2. Exit 91, no project: not in a project folder, go to Step 3. [same file, same heading]
- It reads `keel.json` before anything else. It carries the per-project choices: `git` (whether the folder is a repo; decides whether "commit" is even a step); `tracker` (`none` / `trello` / `jira` / `github`; decides whether there is a projection to update; the tracker is never read back as truth, charter P10: the files are the authority); `quarantine` (whether the project has sensitive material under `%USERPROFILE%\.keel\quarantine\<project>\`; if true, treat every document as potentially identifying until proven otherwise, and redact at extraction, charter P23); `progress` (if `"repo"`, the project shares its progress through its own repo, under `progress/`, charter P15; what a fresh clone needs first is in `keel-orchestrator/references/shared-progress.md`). [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Step 2 - read `keel.json` before anything else"]
- Then it dispatches `keel-orchestrator`, which owns everything from there: classification, the plan tree, dispatching stages, and refusing to advance when a gate is not satisfied. [same file, same heading]
- Do not assume the project from the conversation: the working directory is the answer. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Must not"]

## Question 18

What does a session do when no project resolves?

- Exit 91 does not mean no project exists: the resolve walk goes up, never down. Read `references/no-project.md` before deciding anything, and do not create a project to be helpful. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Step 3 - no project here"]

The following items were found by following the line under "## Step 3 - no project here" in plugins/keel-workflow/skills/using-keel/SKILL.md, and all stand in plugins/keel-workflow/skills/using-keel/references/no-project.md under "## Step 3 - no project here" (its first line, before that heading, says: read when `keel-state.ps1 resolve` exits 91, before deciding anything):

- Sitting in the projects root itself finds nothing, even though every project is a folder directly beneath it; that is correct and deliberate (a projects root with its own `keel.json` would make every project nest inside it).
- Before deciding anything, ask keel what it knows: `keel-state.ps1 list`.
- Case 1, the user is starting something new and `list` shows nothing matching: dispatch `keel-orchestrator`, which routes to `keel-plan-project`, the one skill allowed to run outside a project folder, because it creates the folder.
- Case 2, the user means a project that already exists (they name it, or `list` shows an obvious match): say which folder it is and ask them to reopen the session there. Do not silently drive it with `-Path` from the parent: every verb accepts `-Path`, so it would appear to work, and then a session that forgets it writes nothing and reports 91 with no explanation. The folder is the selection (charter P20).
- If they explicitly want to continue from the parent anyway, that is their call: pass `-Path` on every wrapper call and say once that this is being done.
- Before handing back, write the handoff; this is the one boundary where the project is not the working directory, so the verb needs `-Path`.
- Case 3, the user is just asking a question, or is in an unrelated directory: say where the session is, say no project resolved, and ask, not guess. Do not create a project to be helpful: a project folder is a commitment and `keel.json` is written once.

## Question 19

What routes through this skill, and what must it never do?

- Everything that touches a project routes here, including, and especially, the small things; examples given: "fix the importer", "what should I work on", "close out W4". [plugins/keel-workflow/skills/using-keel/SKILL.md, "## What routes here"]
- Size never decides whether keel runs, only how much artifact it produces. A one-line change still gets grounding, a positive control, an independent verify and a delivery record. Small changes are where unmeasured assumptions ship. [same file, same heading]
- What does not route here: a pure question about how keel itself works ("what are the gate names", "what does exit 93 mean") is answered read-only from `CLAUDE.md`, `DESIGN-CHARTER.md` and the wrapper's own help. No dispatch, no state written. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## What does NOT route here"]
- Must not dispatch a stage skill directly: `keel-run-phase`, `keel-plan-*` and `keel-close-workstream` are reached only through `keel-orchestrator`, even when the user's words match one exactly (charter P1). [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Must not"]
- Must not start work here: not one file read for the task itself, not one edit. Resolve, read `keel.json`, dispatch. [same file, same heading]
- Must not edit `plugins/**` from a project session: if keel itself is wrong, that is a signal (charter P25), filed through the wrapper. [same file, same heading]
- Must not assume the project from the conversation: the working directory is the answer. [same file, same heading]
- Never ask the user which project this is when a command can answer it; never carry a project name forward from earlier in the conversation. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Step 1 - where am I?"]
- Do not create a project to be helpful. [plugins/keel-workflow/skills/using-keel/SKILL.md, "## Step 3 - no project here"]
- The session is not here to do the work; it establishes where it is and hands off. [plugins/keel-workflow/skills/using-keel/SKILL.md, "# Using keel"]
- From the description line: everything inside a keel project folder routes here first, however small; a bare verb must never reach a stage skill directly (`keel-plan-project`, `keel-plan-epic`, `keel-plan-workstream`, `keel-run-phase`, `keel-close-workstream` are not entry points). [plugins/keel-workflow/skills/using-keel/SKILL.md, before the first heading]

## Question 20

What does a session do with each line `status` prints?

The `description:` line of `keel-orchestrator` (frontmatter, before the first heading of plugins/keel-workflow/skills/keel-orchestrator/SKILL.md) states:

- It is the dispatcher and gate-keeper for all keel project work, invoked by using-keel, or directly on "resume W4", "start phase W4.2", or a handed-over tracker card.
- It is the ONLY skill that dispatches stages; keel-plan-project, keel-plan-epic, keel-plan-workstream, keel-run-phase and keel-close-workstream are never session entry points, even when the user's words match them.
- It owns the durable per-project state under `%USERPROFILE%\.keel`, written ONLY through `wrappers/keel-state.ps1`; a gate has not happened without its artifact on disk, that artifact conforming, AND a recorded verdict, and the state file outranks the conversation.
- It classifies an ask as project / epic / workstream / phase before doing anything, and reads the workstream spec for its phase table and DECLARED run order, which is never inferred from phase numbers.
- It loads one actor recipe that selects which evidence a check accepts and never forks the pipeline.

Answer. Every item below stands in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md under "## Step 0 - resume or start" unless another heading is named:

- The command is `keel-state.ps1 status`. Exit 91: no project resolved; read `references/new-work.md`. Exit 0: read every line; `status` is the resume mechanism, and the lines must not be skipped.
- `WARNING: planned under keel X, running keel Y`: contracts may have moved. Read keel's `CHANGELOG.md` between the two versions, then answer `ack-keel-version -Detail "<what you checked>"` before advancing any phase. (Also read `references/signals.md` on this warning. ["### Signals cross machines; improvements cross back"])
- `WARNING: N goal(s) with no workstream`: a coverage gap. Surface it; do not plan around it.
- `WARNING: N pending phase(s) have no declared run order`: the wrapper does not guess what runs next, and neither does the session.
- `WARNING: next is ambiguous`: runnable phases share the lowest run order in different workstreams of a project that has placed none. Run what the project's declared order between workstreams says, never a candidate picked by eye; `order -Set`, in a session of its own, moves that order into the state.
- `STOP: N phase(s) escalated`: a prior session hit the iteration cap. Tell the human before anything else. Do not retry.
- `OVERDUE:` / `CHASE:`: a deadline passed, or a wait is due for review. (Acting on `CHASE:` waits is often the highest-value thing in a session. ["## Step 6 - waiting is a first-class state"])
- `N/A census: N gate(s) waived`: how much has been skipped.
- `N open signal(s)`: filed here and not yet triaged. The line also says how many are not yet pushed, which the open count does not tell; `signals` shows each one's issue number.
- `N item(s) received and not yet answered:`: another project on this machine sent this one work. Read `references/items.md` and answer each.
- `N item(s) sent and not yet answered:`: nothing to do; `items` shows each answer once given.
- `N commit(s) on '<branch>' have NOT reached the remote 'origin'`: work only on this machine, read live from `git ls-remote`, never from the `origin/*` ref. Push it, or say in the handoff why not. A sister line reports a branch not on the remote.
- `COULD NOT REACH the remote 'origin'`: the reading did not happen; that is not "nothing to report". Silence means the remote was reached, or the project has no `origin`, is not a repo, has no commits, or is on a detached HEAD.
- `WARNING: the remote 'origin' holds work this copy has not pulled` / `WARNING: this copy is N commit(s) behind 'origin'`: a shared project. Pull, then run `status` again, before acting: every other line may be out of date.
- `WARNING: N progress file(s) written here are not committed`: a shared project: commit and push it once the work is consistent.
- `others:` and `owner: <name> (<id>)` on a phase line: a shared project. `next:` is the session's own: the first item in the order that it owns. A phase named for someone else is theirs; do not run it.
- `unowned:`: a shared project: a close-out or a legacy workstream's planning, owned by nobody; whoever takes one says so.
- `your last handoff:`: a shared project: the session's own newest handoff, when someone else's is newer. `handoff:` names the newest by time, with its author.
- `WARNING: after a merge, ...`, `WARNING: person <id> ... lists N machine(s) by computer name`, `handed-over -> W5.2b`, or `WARNING: <file> held order at an earlier commit`: a shared project, after a merge, a hand-over or a write by an older keel. Read `references/shared-progress.md` before acting.
- `W5.3 waits on W4.1 (...)`, or `W3 waits on W2 (...)`: it is never named as next, or run, until what it needs is delivered. Run other work, or ask the owner the line names.
- `WARNING: W5.3 needs W4.1, which was revised after the need was declared`: read what changed, check the need still holds, then re-declare it (`revise-phase -Needs` or `revise-workstream -Needs`).
- `WARNING: W5.3 needs W4.1, which was abandoned, so the need can never be met`: it waits until its needs are re-declared without it. Decide with the operator whether the work still makes sense.
- `next: W5.0  [plan]  (...)`: a planning phase. Dispatch `keel-run-phase` for it, with `keel-plan-workstream` as the procedure its gates follow (`keel-plan-epic` in a planning workstream that decomposes an epic) and its kind's fixed checks as its checks.
- `next: W1.5  [re-plan]  (...)`: a re-plan, holding every other unfinished phase of its workstream. Dispatch `keel-run-phase` for it, with `keel-plan-workstream`'s amend mode as the procedure.
- `plan` or `re-plan` at the end of a phase's row: a planning phase: the same eight gates, with its kind's fixed checks. A row with neither mark is a delivery phase.
- `W1.2 is held at verifying by re-plan W1.5`: do not run the held phase; run the re-plan. Nothing was written to it: it is named again at that stage once the re-plan is delivered, and its next gate reads the amended spec.
- `next: plan W5  (... no phases yet)`: plan W5 as a full workstream, or register its planning phase (`add-phase -Phase W5.0 -Kind plan`) and run that.
- `next: close W5  (... every phase finished)`: dispatch `keel-close-workstream`; no handoff is owed for it. In a shared project it belongs to the owner of `W5.0`.
- `WARNING: ... no place in the order`, `... sit under a closed workstream`, or `next: none named`: open work the order does not reach. Place it with `order -Id <id> -After <id>`, or abandon it; `references/replanning.md` has the forms.
- In `tree`: `#<n>`, `order: from #<n>`, `needs: <ids>`, `kind:plan`, `kind:replan`, `[workstream, planning]`: an item's place in the order, what a workstream needs first, and a planning phase or workstream.
- The `handoff:` line names a document, and its stamp dates that document without checking it: re-measure its claims before acting.
- Do not re-run a stage whose verdict is already recorded; when the state file and the conversation disagree, the state file is right.
- In a project whose `keel.json` says `"progress": "repo"`, read `references/shared-progress.md` when `status` prints a line the table sends there, on an exit 88 (the phase is its owner's: do not work around it) or at a hand-over, and again after a compaction if the occasion is still live. ["### Resuming a project that shares its progress"]
- Read `references/items.md` when `status` lists an item received. ["### Work for another project is sent, never written there"]
- Read `references/new-work.md` when the session is given an ask that `status` does not name. ["## Step 0.4 - what SIZE of thing is this?"]
- A `brief:` line is printed only when the next item is a phase carrying a `promptPath`; `status` marks a handoff `STALE` once the state moves past it. ["## Ending a session - write the handoff before you hand back"]
- The actor of a phase is read from `status`. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Before anything: what kind of phase is this?"]
- The contents of `references/items.md`, `references/shared-progress.md`, `references/replanning.md` and `references/signals.md`: not opened.

## Question 21

What must a question to the operator do, and what shape does it take? (from `keel-orchestrator/SKILL.md`)

Every item stands in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md under "## Asking the human - the question must be answerable without keel's vocabulary" unless another heading is named:

- It must be answerable without keel's vocabulary: every identifier keel generates (`S0007`, `P25`, `D4`, `W4.2`, a gate name such as `enact`, `exit 90`) is jargon to the person asked, and an answer to a question written in it is not consent. Applies to every question any keel skill puts to the human, hardest to the `human` gate of `keel-run-phase`.
- The form: a plain-text question in the ordinary reply, never a multiple-choice control; one question at a time; options written out as text; an explicit invitation to reply in prose, including to ask about an option instead of choosing one.
- Five things a reply may be, all answers: a choice; a choice with a caveat; a question about one option; a rejection of every option; a different option they name. Answer a question back and re-ask. Never read a reply that picks nothing as consent; never re-ask the same question unchanged.
- Five obligations, each checkable against the question as rendered: (1) expand every identifier on first mention, inside that question: signal ids, charter principle numbers, decision ids, workstream and phase ids, gate names, exit codes; not in a linked file, not earlier in the conversation; (2) lead with what is at stake, in one sentence, before the options; (3) name irreversibility in the question itself, in the words being chosen between, not only in an attached preview; (4) measure a factual claim before putting it inside an option, or label it unmeasured there, in the option's own words; (5) say what the work was, in plain language, before the options, whenever the question rests on records the human has not read: what the project is for, what was tried, what came back; at most five short sentences, no file names, version numbers, counts or process history; a measurement goes inside the option it supports; two more lines when they apply, not counted in the five (one or two real instances worked through where the decision is about what a table, column, figure or file will hold, in the conversation only under quarantine and never in a tracked file; and the earlier decision the question touches).
- The fixed shape, in order, a blank line between each: a heading naming the decision; one bolded sentence of stake; the recap; a line naming irreversibility, or saying plainly that nothing here is irreversible; the options, each set apart, the recommended one first and marked; one short paragraph saying why it is recommended; the invitation to reply in prose, on its own line.
- Three marks, each with one job, and no others: 🔶 the heading of a question put to the operator, ✅ the recommended option, ⚠️ an act that cannot be undone.
- A file is named by its full path, as text, in everything written to the operator; never a link to a place outside the project folder.
- Build the question from the template `${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/templates/DECISION_BRIEF.md`, filled before rendering any question that reaches the operator. Nothing enforces this.
- Where it touches an earlier decision, it shows what was decided, who decided it, why (in the row's own reasoning) and what keeping it costs now, then the options, one of which is always keeping it; `DECISION_BRIEF.md` section 3 carries the slot. ["## An earlier decision is a tradeoff to show, not a rule to enforce"]
- Reversibility decides whether to ask, never how: this section governs every question. ["## Whether to ask, or to act and report - reversibility decides"]

## Question 22

What does a session do when an earlier decision stands in the way, or a check turns out wrong?

Every item in this first group stands in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md under "## An earlier decision is a tradeoff to show, not a rule to enforce":

- An earlier decision is a reason that was good when it was written, plus what keeping it costs now. When it collides with what the operator wants now, show them both and ask. Do not enforce it against them, and do not set it aside without them.
- That covers a charter line, a spec or epic Decision row, a project's definition of done, a goal, a scope exclusion, a check written from any of these, and a default a planning session reached for.
- Showing it means four things, in the question itself and in plain words: what was decided; who decided it; why, in the row's own reasoning; and what keeping it costs now, against what they are asking for. Then the options, one of which is always keeping it.
- Who decided is part of the record: every Decision row written from here on opens its Reasoning cell with one of two labels. "Decided by the operator": they chose it on this specific point, in their own words or by approving text put to them on that point; say which, and date it. "Proposed by the planning session": a session wrote it and the operator approved the spec, charter or epic as a whole. An older row carries neither and stays valid; where a row does not say who decided it, say so in the question and do not guess. The label is for the project's own records.
- A decision contradiction reaches the operator at every gate (at `investigate`, at `plan` where a plan reviewer classes it `escalate`, and at `verify` when a failed check is enforcing a decision they want changed); a fact contradiction goes to the implementer. A check counts as a fact unless it was written from a recorded Decision. When nothing suggests they want the decision changed, the question is short and recommends keeping it; it still goes to them.
- Four occasions are in `references/decisions.md`, read when one arises: the operator amends a recorded decision during a phase (a dated row is appended, and every check written from the old decision gets its amended text in the same answer); one amended decision is not a re-plan and not amend mode (the running session carries on); a check or control is measured wrong, with no decision behind it (it keeps its text and gains a dated `SUPERSEDED` line; a check is not wrong because it failed); a planning session is about to rule out an option the operator could want (it asks first).
- What does not change: decisions are amended by appending a dated row, never by editing one. A verifier still fails a departure from a recorded decision that is not named and recorded as amended. A session never sets a decision aside on its own judgement. A fact contradiction is still the implementer's.

The following items were found by following the line "Four occasions are in `references/decisions.md`. Read it when one arises" under that same heading, and stand in plugins/keel-workflow/skills/keel-orchestrator/references/decisions.md under "## An earlier decision is a tradeoff to show, not a rule to enforce":

- Amending: the session appends a dated row to the document that holds the decision (spec, charter or epic), labelled as the operator's and naming the row it amends; the old row stays.
- In the same answer it names every check in the phase whose wording depended on the old decision and gives each one's amended text; the operator approves those with the amendment, before the next verify round. A check written from a recorded decision names it where the check is written.
- This is not rewriting a check after seeing its result: the trigger is the operator's amendment, dated and attributed.
- Where the amended check text goes: a dated row appended to the spec's Decisions, by check id and naming the decision row it follows from, or, in an express workstream, a dated note beside the check in `plan.md`. The phase table and section 5 are not rewritten; from then on the amended text is the one a verifier is given. The spec stays the authority over the phase prompt.
- Not re-planning and not amend mode: the running session appends and carries on. Where an amendment does reshape the remaining phases, the phase finishes, its delivery record says so under `Remaining phases`, and the re-plan happens there.
- A check or control declared in spec section 5 that is measured wrong as a matter of fact (a control that cannot discriminate, a check that should have been declared `post-enact`): the running session appends a dated `SUPERSEDED` line directly beneath its declaration, naming why and where the working replacement is. Nothing else in the declaration changes. In an express workstream the line goes beneath the check in `plan.md`.
- A fact needs no approval from the operator, but a check is not wrong because it failed: the next verifier is given the declaration, the line and the replacement, runs the replacement and re-takes the measurement the line cites, and a line whose measurement does not hold is a `FAIL`. The line is also shown to the operator at the `human` gate. A check written from a recorded decision still takes the amendment route.
- Planning asks before it rules out: a planning session about to write a Decision row, a scope exclusion or an `EXCLUDED` ledger row that removes an option the operator could plausibly want (a cheaper, faster or do-it-yourself route, engaging or not engaging a paid third party, a decision carried in from another project) puts it to them as a tradeoff first, and writes the row with their answer and the label it earns. A default a skill tells the planner to apply before asking is a recommendation they hear. Where the charter already records their standing preference, cite that row instead of asking again. A preference for every workstream belongs in the charter's Decisions, once.

Also:

- A check that fails because it enforces a decision the operator now wants changed is not the session's to repair, and a check or control measured wrong has a route of its own. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 5 - verify"]
- Any `SUPERSEDED` line the phase wrote is presented at the human gate: which check or control, and what was measured. [plugins/keel-workflow/skills/keel-run-phase/SKILL.md, "## Gate 6 - human"]

## Question 23

What may text that leaves the project not hold? (from `keel-orchestrator/SKILL.md`)

Every item stands in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md under "## Text that leaves the project names no one, and marks what the session proposed" unless another heading is named:

- Text a phase or keel itself publishes outside the project names no one, and does not say who decided, wanted, proposed, agreed or said anything. A draft of such text carries, beside it, a list of every line the session wrote with no source behind it.
- Published, each leaving the project as written: signal text (a signal's title, detail and evidence, a sighting's detail and evidence, a resolution's text; published verbatim by the wrapper, which adds no person text of its own); tracker cards (title, description, checklist, as `keel-tracker` composes them); a phase's outbound drafts (a ticket or description on another team's tracker, an email or a message, a document handed to someone outside the project); pull request text (title and body).
- Not published and not governed: the project's own records (state, specs, Decision rows, delivery records, handoffs, the charter, the friction and question ledgers) and commit messages.
- It may not hold: a person's name; an attribution of a decision, wish, proposal, agreement or statement to anyone, by name or by a role that stands for a person ("the operator", "the manager", "a reviewer"), the operator's own words included; a speaker on a quotation. A decision is stated as the decision ("the default is X", never "the operator decided X").
- A field that exists to hold a person, an assignee or a reporter, is untouched.
- The one exception: the operator's direction for one particular text, in that text alone; their words are quoted in the phase's `enact-record.md`, beside the act, or, for a signal or resolution sent from a close-out or a triage, in the hand-back that reports the push or the close.
- Published text already written is not rewritten.
- The `Proposed lines:` list sits beside the draft, never inside it, quoting word for word each line written with no source (no document, record, transcript, code or measurement); likeliest are a requirement, an acceptance criterion, a recommended method, a date or figure not taken from a source; `Proposed lines: none` where there is none.
- The fresh plan reviewer is asked which lines name or credit a person and which unsourced lines are missing from the list; the human-gate preview quotes the list word for word as its fifth item; no preview says the text is sourced as a whole unless the list reads `Proposed lines: none` and a fresh reader has checked the draft against its sources.
- The who-decided label is for the project's own records: text that leaves the project names no one. ["## An earlier decision is a tradeoff to show, not a rule to enforce"]
- Real instances shown in a question under quarantine stay in the conversation only, never in a tracked file. ["## Asking the human - the question must be answerable without keel's vocabulary"]

## Question 24

What is re-taken from material keel itself wrote, and how is a control built? (from `keel-orchestrator/SKILL.md`)

Re-taken, every item under "## Material keel produced is re-measured before you act on it" in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md unless another heading is named:

- Before acting on a claim in any keel-produced report or document (one a later session reads, or one this same session reads a round later), re-take that claim from the thing it describes, over the population the source stated: a quantity, a quotation, an attribution or an identifier is re-measured, never carried forward.
- A re-measurement carries a positive control of its own and inherits none (charter P7).
- It bites on checkable claims, not whole reports: a quantity, a quotation, an attribution (which file, which section, whose words) or an identifier (an id, a hash, a version, an issue number). Reasoning, judgement and a recommendation are not re-measured.
- Three classes at three moments: a phase prompt's prose outside `## What is already true` (at `keel-run-phase` gate 1); a fresh subagent's report and the corrections it proposes (plan reviewer at gate 3, verifier at gate 5); the author's own repair between verify rounds.
- It attaches to the correction a reviewer proposes, not the defect it refutes; and hardest where the session agrees.
- Where the reader is a subagent, the obligation travels in the brief; `VERIFIER_BRIEF.md` requires a slot naming the quantities and quotations a previous round confirmed, to be re-run and not inherited, filled on every brief, with a token of its own for a round that carried nothing; a missing slot is something the verifier reports.
- The `handoff:` line's document is re-measured before acting on it. ["## Step 0 - resume or start"]

How a control is built, every item under "## A control varies the one thing that could make the claim wrong" in the same file:

- 1. It varies the one thing that could make the claim wrong, and holds everything else fixed (the rule in `keel-plan-workstream/SKILL.md`, that a control must exercise the same pattern as the claim it supports, fixes what is held constant; this names what must move).
- 2. State what the control printed, and what it prints when the instrument is broken.
- 3. Where the claim is that a set is complete, the two readings must differ in population as well as in pattern; a file filter, a directory, a glob, an extension or a shared vocabulary is one instrument wearing two names.
- 4. Where the claim enumerates a set, the enumeration must be list-independent: derive the set from the structure of the source (its headings, its own vocabulary, the tree itself) and use a name list only as a corroborating wider net, never as the instrument.

## Question 25

When is an outward act performed and reported, and how is a local commit made? (from `keel-orchestrator/SKILL.md`)

Every item stands in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md under "## Whether to ask, or to act and report - reversibility decides" unless another heading is named:

- The `enact` gate collects `-Reversible none|partial|full` and `-Observable yes|no` before the act; they decide.
- `Reversible: none`: always ask, with no exception, pre-authorisation or confirmation inferred from an earlier broader yes (a signal resolution, a filing, a signed agreement, a broadcast transaction, a closed issue). Unsure which class: it is this one.
- Performed and reported when all three hold: `Reversible: partial` or `full`; `Observable: yes`; and the act is inside a change set the human already approved at the `plan` and `human` gates. Reported in the detail the preview would have carried.
- A stage with neither gate, as the close-out is, meets the third condition by the act being a local write inside the project's own folder that the session reports before it hands back; a signals push and a tracker projection are not local writes.
- All three together, or ask. Reversible but unobservable asks. So does an act outside what was approved: a file nobody was shown, an extra commit, scope added along the way.
- Local commit: performed and reported in every git project (`"git": true` in `keel.json`), in the project folder's own repo, for each write the operator approved (a spec, a prompt, an epic ledger, a charter, goals, a decision row) or that a passed gate or a close-out requires (a delivery record, a spec line, the next prompt, a handoff, a line-ending repair, an index rebuild, a close-out's stamp and sections, a `reference/` note). Commit each step's writes together once the step is complete and the index is rebuilt; report each commit by its short hash, its subject and its files. The operator's standing request.
- How: stage by path only the files this session wrote, never `git add -A`, `git add .` or `git add -u`. A path that held uncommitted changes before this session wrote it is left uncommitted and named in the report, as is anything else left uncommitted. Never `--no-verify`; never amend or rewrite a commit. A commit the project's hook refuses is fixed at its cause and made again, or reported as not made. The message is a subject line, a blank line, then the body.
- Pushes are unchanged: a commit under this rule is not pushed by it; a shared-progress project still commits and pushes an approved plan at once; every other push is previewed, or performed and reported under the three conditions; a phase's own change in a declared repo stays that phase's enact step, even where that repo is the project folder.
- `"confirmEveryAct": true` in `keel.json`: every act confirmed, except a local commit made under the commit rule; honoured by prose only; a typo in the field fails silently.
- The handoff and rebuilt index commit is performed and reported, not previewed. ["## Ending a session - write the handoff before you hand back"]
- No commit, push, enactment or tracker write on the session's own initiative beyond this; everything irreversible is previewed in its exact final form and confirmed (charter P6). ["## Must NOT"]
- `signals-push -Apply`, `signals-target -Repo` and `signals-name -Allow` are never run unprompted. ["### Signals cross machines; improvements cross back"]
- `add-phase` is never auto-applied; rows are registered at the planning phase's enact step after approval at its human gate, the one confirmation; a spec planned with no planning phase still has its rows shown and confirmed once. ["## Step 1 - the plan is the intent; the state is the record"]

## Question 26

What ends a loop, a wait and a session? Include what the actor selects, the order of the gates, how many prompts planning writes, and what satisfies a gate. (from `keel-orchestrator/SKILL.md`)

Every item stands in plugins/keel-workflow/skills/keel-orchestrator/SKILL.md under the heading named:

- A loop starts when a plan review returns findings, verify fails, the human rejects, or an enactment is refused: `keel-state.ps1 new-iteration -Phase W<n>.<p> -Trigger <verify|human|enact|plan> -Detail "<what happened>"`. Every `-Detail` states how many findings the round returned and whether any is in a measured fact. ["## Step 5 - loops"]
- A loop continues on exit 0 (re-dispatch with the feedback as additional input) and ends on exit 2 (`CAP-REACHED`): STOP; nothing was incremented or created; run `set-stage -Stage escalated`; hand the accumulated feedback, with the printed round details and any lift, oldest first, to the human. The cap is the script's verdict, not memory. ["## Step 5 - loops"]
- The cap is lifted for one phase only by `keel-state.ps1 lift-cap -Phase W<n>.<p> -Rounds <n> -Detail "<the operator's own words>"`, on their words; after a lift the refused `new-iteration` is issued again with the same `-Detail`; a phase set `escalated` resumes at its next `record-verdict`. ["## Step 5 - loops"]
- A wait is set with `keel-state.ps1 set-waiting -Phase W<n>.<p> -WaitingOn "<who or what>" -ReviewOn <yyyy-MM-dd>`, both mandatory (exit 95); "them" is not a name; a wait with no review date is an abandoned phase wearing a status (charter P19). ["## Step 6 - waiting is a first-class state"]
- A wait ends with `clear-waiting` when it unblocks; `status` surfaces a wait whose review date has arrived under `CHASE:`. Do not use `waiting` for work not started. ["## Step 6 - waiting is a first-class state"]
- A phase that waits on another's delivery is never named as next, or run, until what it needs is delivered. ["## Step 0 - resume or start"]
- A session that ends while work remains writes a handoff through the wrapper before handing back: `keel-state.ps1 handoff -Next "<...>" -Detail "<...>"`, both mandatory (exit 95); written when `status` would not print a `brief:` line; `close W<n>` owes none; `-Path` at the `using-keel` Step 3 boundary; never hand-written; written last. Then: write -> repair -> rebuild -> commit together (handoff and rebuilt `reference/INDEX.md` in one commit, performed and reported). ["## Ending a session - write the handoff before you hand back"]
- The session that delivers a re-plan ends at its record gate and does not then run a held phase. ["## Step 3.5 - the plan changed (re-planning mid-workstream)"]
- `keel-run-phase` is dispatched for one phase at a time; when it returns, move to the next by declared order. ["## Step 3 - the pipeline"]
- What the actor selects: which evidence a check accepts, and nothing else; it never adds, removes or reorders a stage (charter P18); one actor recipe is loaded per phase (`references/actor-recipes.md` when the actor is `self` or `external`, or when a check names a surface; the `agent` recipe is at gate 4 of `keel-run-phase`). ["## Step 2 - load exactly one actor recipe per phase"]
- The order of the gates: `ground -> investigate -> plan -> implement -> verify -> human -> enact -> record`, identical for every project and every actor, run per phase in declared run order (never inferred from phase numbers). ["## Step 3 - the pipeline"; "## Must NOT"]
- How many prompts planning writes: one, not one per phase. Every later phase's prompt is written by `keel-run-phase` at its `record` gate, when the phase before it delivers, and registered with `keel-state.ps1 revise-phase -PromptPath`. Do not ask the planner for the rest, and do not treat a phase with no `promptPath` yet as a planning omission. ["## Step 3 - the pipeline"]
- What satisfies a gate: the artifact exists, the artifact conforms, and the verdict is recorded; the table of each gate's artifact and verdicts is under `# Run one phase` in `keel-run-phase/SKILL.md`. ["## Step 4 - gate enforcement"]
- Implementation does not start before the plan gate's review round has closed and its verdict is recorded. ["## Must NOT"]
- Friction is recorded as it happens with `keel-state.ps1 note-friction -Phase W<n>.<p> -Kind <correction|rework|assertion|gap|stale-doc> -Detail "<what>"`. ["## Step 7 - record friction as it happens"]
- The number the iteration cap is set at: not found.
