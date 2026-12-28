# Reader B answers

Answered only from the six named files, plus three files reached by the stated exception (each
marked where used). Short names for the sources:

- **RP** = `plugins/keel-workflow/skills/keel-run-phase/SKILL.md`
- **ORCH** = `plugins/keel-workflow/skills/keel-orchestrator/SKILL.md`
- **UK** = `plugins/keel-workflow/skills/using-keel/SKILL.md`
- **PC** = `plugins/keel-project/skills/keel-project-context/SKILL.md`
- **DB** = `plugins/keel-workflow/skills/keel-orchestrator/templates/DECISION_BRIEF.md`
- **PPT** = `plugins/keel-workflow/skills/keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md`
- **SP** = `plugins/keel-workflow/skills/keel-orchestrator/references/shared-progress.md` (followed)
- **AR** = `plugins/keel-workflow/skills/keel-orchestrator/references/actor-recipes.md` (followed)
- **DEC** = `plugins/keel-workflow/skills/keel-orchestrator/references/decisions.md` (followed)

Note on headings: several heading lines in the sources hold a long dash. This file may not hold
that character, so each such heading is written here with a plain hyphen in its place (for example
`## Gate 1 - ground`). Nothing else in a heading is changed.

## Question 1

General rules for every gate:

- A phase is one phase with eight gates, then a hand back. (RP, `# Run one phase`)
- Every gate is recorded through the wrapper, and a gate is satisfied only when the artifact exists,
  the artifact conforms, and the verdict is recorded (charter P3). (RP, `# Run one phase`; repeated in
  ORCH, `## Step 4 - gate enforcement`)
- The wrapper is called as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  "${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/wrappers/keel-state.ps1" <command> ...`. (RP,
  `# Run one phase`)
- Artifacts go in the phase directory, `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\`. (RP,
  `# Run one phase`)
- The table of artifacts and verdicts: `ground` = `grounding.md`, `DONE`; `investigate` =
  `investigation.md`, `DONE | BLOCKED`; `plan` = `plan.md`, read by a fresh subagent,
  `APPROVED | REJECTED`; `implement` = `changes-<repo>.patch` per declared repo, or `act-log.md`,
  `DONE`; `verify` = `verify-report.md`, `PASS | FAIL | INCONCLUSIVE`; `human` = none, approval in the
  conversation, `APPROVED | REJECTED`; `enact` = `enact-record.md`, `DONE | N/A | DEFERRED`; `record` =
  `delivery-record.md`, `DONE`. What each must carry is at its gate. (RP, `# Run one phase`)
- Do not record a verdict before the artifact is written; do not skip a gate because the change is
  small or because the actor was not an agent; do not argue with an exit code, 96 means fix the
  artifact. (RP, `## Must not`)

A project that shares its progress:

- In a project with `"progress": "repo"` in `keel.json`, the phase directory is
  `progress\phases\W<n>.<p>\artifacts\` inside the project folder, committed with the project. (RP,
  `# Run one phase`)
- Scratch that is not an artifact (a verifier's fixtures, a copy of state) still goes under the
  `%USERPROFILE%` path, this machine's alone and never committed. (RP, `# Run one phase`)
- Every gate recorded there names this machine's person id as its author, so an unregistered machine
  is refused at exit 95 until it runs `join`. (RP, `# Run one phase`)
- A phase there is run only by its owner: anyone else's gate is refused at exit 88. (RP,
  `# Run one phase`)
- On an exit 88, at a hand-over, or for a successor phase (its `phase.json` says `continues`), read
  "When to hand a phase over" in `keel-orchestrator/references/shared-progress.md`. (RP,
  `# Run one phase`)
- Found by following that line under `# Run one phase` in RP: the owner records every gate, the
  `human` verdict included; the operator at the `human` gate is the owner. Exit 88 names the owner.
  If the owner cannot finish a started phase it is handed over, never run on by someone else. (SP,
  `### Resuming a project that shares its progress`, closing paragraphs)
- Found the same way: a successor phase starts at gate 1 like any other. Its predecessor's
  artifacts, under `progress\phases\<predecessor>\artifacts\`, are evidence to re-measure at
  grounding, never to inherit: a claim, a count or a verdict in them is re-taken, and a gate the
  predecessor passed is not passed for the successor. (SP,
  `### Resuming a project that shares its progress`, closing paragraphs)
- Found the same way: every phase has one owner, set when planned (`add-phase -Owner`, the planner
  by default). Exit 88 refuses `set-stage`, `set-waiting`, `clear-waiting`, `record-verdict`,
  `new-iteration` and `lift-cap` always, and `revise-phase` and `abandon -Phase` once the phase has
  left `planned`. Do not work around an 88: ask the owner or hand the phase over. `note-friction` and
  `open-question` stay open to anyone. While a phase is still `planned`, anyone may change its owner
  with `revise-phase -Owner`, revise it or abandon it. (SP,
  `### Resuming a project that shares its progress`)
- Found the same way: a hand-over is `hand-over -Phase W5.2 -To <person id> -Detail "<why>"`, used
  when the owner of a started phase cannot finish it; anyone may run it; it ends the phase as
  `handed-over`, which is finished (nothing more runs on it, it never reads as abandoned), and
  creates W5.2b owned by that person, at the same run order, starting at grounding. Commit and push
  at once. A planned phase is not handed over; its owner is changed. (SP,
  `### Resuming a project that shares its progress`)
- In such a project every gate artifact, `delivery-record.md` included, is read from
  `progress/phases/<id>/artifacts/` inside the project folder, committed and pulled with the
  project. (PC, `## How the documentation accumulates`)
- In such a project, read the verifier's report before committing it for a user folder path, a
  machine's name and an entry of this machine's private-names list; replace the start of such a path
  with `%USERPROFILE%`, take the name out, and say in the gate's record that you did. (RP,
  `## Gate 5 - verify`)

Gate `ground`:

- Re-measure what the phase depends on. The phase prompt's "what is already true" is a dated
  snapshot from planning and may have moved. (RP, `## Gate 1 - ground`)
- The prompt template says the same of that section: it is what the planning session measured, with
  its date; a snapshot, not a guarantee; the ground gate exists because it may have moved; re-measure
  anything you are about to depend on. Its slots are `Measured {{YYYY-MM-DD}} during planning:` and
  `Explicitly not checked then:`. (PPT, `## What is already true`)
- Everything else the prompt says is keel-produced material too (`## What this phase changes`,
  `## Checks this phase must pass`, `## Out of scope for this phase`, `## The enact step`), as are the
  spec's section 1, the previous phase's delivery record, any `record/` deliverable it points at, and
  an advisor's answer at gate 2; all are governed by "Material keel produced is re-measured before
  you act on it" in ORCH, which also covers gates 3, 5 and 6. (RP, `## Gate 1 - ground`)
- `grounding.md` needs two lines, and the wrapper refuses without them (exit 96): `Measured: <what
  you actually ran or opened, and what it returned>` and `Not read: <what you did not check, and why
  it did not matter>`. (RP, `## Gate 1 - ground`)
- Where what is re-derived is an enumerated surface, the re-derivation must differ from the source
  being checked in population as well as in pattern. (RP, `## Gate 1 - ground`)
- Re-take the prompt's instructions, not only its facts: for each command, path, count and check the
  prompt gives outside `## What is already true`, run it or open it before acting, and name under
  `Measured:` which ones were re-taken and what each returned; one not re-taken goes under
  `Not read:` with the reason. (RP, `## Gate 1 - ground`)
- Commands: `keel-state.ps1 set-stage -Phase W<n>.<p> -Stage grounding` and `keel-state.ps1
  record-verdict -Phase W<n>.<p> -Gate ground -Verdict DONE`. Verdict: `DONE` only. (RP,
  `## Gate 1 - ground`; table under `# Run one phase`)

Gate `investigate`:

- `investigation.md` must carry a `Positive control:` line (exit 96). (RP, `## Gate 2 - investigate`)
- Every absence claim needs a positive control: a second query proving the instrument would have
  found the thing had it been there (charter P7). (RP, `## Gate 2 - investigate`)
- When a dispatch close names paths, each is named in this gate's artifact. (RP,
  `## Gate 2 - investigate`)
- Verdict `DONE`, or `BLOCKED` if the phase genuinely cannot proceed. `BLOCKED` needs no artifact;
  if blocked on someone else, use the waiting state instead: `keel-state.ps1 set-waiting -Phase
  W<n>.<p> -WaitingOn "<name and role>" -ReviewOn <yyyy-MM-dd>`. (RP, `## Gate 2 - investigate`)

Gate `plan`:

- `plan.md` carries a `Changes:` section listing exactly what will change: files, documents, forms,
  accounts, money. (RP, `## Gate 3 - plan`)
- The section must enumerate and the check is structural: a `## Changes` heading is accepted as
  readily as a `Changes:` line, and so are the bold and bullet forms, but the section under it must
  carry a list, a table, sub-headings or a code block. Prose alone is refused, and `Changes: none`
  is the case it is refused for. (RP, `## Gate 3 - plan`)
- Each planning kind copies one fixed-check template into its `plan.md` (see Question 2). (RP,
  `## Before anything: what kind of phase is this?`)
- A plan reviewer dispatch close that names paths: each is named in `plan.md`. (RP,
  `### Then hand it to a fresh subagent - not to the operator`)
- The plan is read by a fresh subagent, which returns findings, not a verdict. The verdict is
  recorded once the review round closes: `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate plan
  -Verdict APPROVED`. Verdicts: `APPROVED | REJECTED`. (RP, `## Gate 3 - plan` and its sub-headings;
  table under `# Run one phase`)
- Implementation must not start before the plan gate's review round has closed and its verdict is
  recorded. (ORCH, `## Must NOT`; PPT, `## Do not`)

Gate `implement`, actor `agent`:

- Check the repos first with `keel-state.ps1 repos`. (RP, `### Actor `agent``)
- One patch per declared repo: `git -C <resolved path for that repo> diff > "<phase
  dir>/changes-<name>.patch"`. Each repo's path is resolved from the registry in `keel.json`: a
  relative path resolves from the project folder, and one marked `external` points at a repo the
  project references but does not own, whether the path is absolute or relative. The wrapper refuses
  if a declared repo has no patch (exit 96). (RP, `### Actor `agent``)
- On an external repo: never move it, never reorganise it, and preview every commit against it as
  a deploy would be. (RP, `### Actor `agent``)
- When the phase declares no repos, write `act-log.md` with `Done by: claude`, `Done on:
  <yyyy-MM-dd>` and `Produced: <each file you wrote, by path>`. If the phase did touch code, the
  repo belongs in the registry: `add-repo`, then `revise-phase -Repos`, and the patch is required
  again. (RP, `### Actor `agent``)
- A draft of text that leaves the project names no one and carries its `Proposed lines:` list
  beside it. (RP, `### Actor `agent``)
- Verdict: `DONE`. (RP, table under `# Run one phase`)

Gate `implement`, actor `self`:

- The session records what the human did; the artifact is `act-log.md` with `Done by:` and
  `Done on:` (exit 96 without them). (RP, `## Before anything: what kind of phase is this?` and
  `### Actor `self` or `external``)
- Found by following the line under `### Actor `self` or `external`` in RP: the act log is `Done by:
  <who - a name, not "the user">`, `Done on: <yyyy-MM-dd>`, `Evidence: <reference number / path /
  transaction hash / sender and date>`; both `Done by:` and `Done on:` are required (exit 96). (AR,
  `## The three actors`)
- Verdict: `DONE`. (RP, table under `# Run one phase`)

Gate `implement`, actor `external`:

- The session records what a third party delivered; the artifact is `act-log.md` naming them and
  the receipt date, carrying `Done by:` and `Done on:` (exit 96). (RP,
  `## Before anything: what kind of phase is this?` and `### Actor `self` or `external``)
- Found by following the same line: `Done by:` names the third party and `Done on:` dates receipt,
  not the date of asking; if they have not delivered, that is not a failure: set waiting and hand
  back. (AR, `## The three actors` and `### `external` - someone else does it`)
- Verdict: `DONE`. (RP, table under `# Run one phase`)

Gate `verify`:

- `verify-report.md` needs a row per check, matching `| W<n>.<p>-C<n> |` and carrying `run-by:`, and
  a `Positive control:` line (exit 96). The wrapper refuses only a check id with no attributed row
  anywhere in the file; attribute every row anyway. (RP, `## Gate 5 - verify`)
- Verdicts `PASS | FAIL | INCONCLUSIVE`, recorded with `keel-state.ps1 record-verdict -Phase
  W<n>.<p> -Gate verify -Verdict <PASS|FAIL|INCONCLUSIVE>`. `INCONCLUSIVE` is a legitimate verdict.
  (RP, `## Gate 5 - verify`)
- The report has an `Anything else I noticed` part, to which a check may send an item as deciding
  nothing. (RP, `## Gate 8 - record`)

Gate `human`:

- No artifact: approval in the conversation. Verdicts `APPROVED` or `REJECTED`. (RP, table under
  `# Run one phase`; `## Gate 6 - human`)
- What is presented is listed in Question 4.

Gate `enact`:

- `enact-record.md` must carry `Reversible:` and `Observable:` lines. (RP, `## Gate 7 - enact`)
- Both questions are answered before acting (charter P21): `keel-state.ps1 record-verdict -Phase
  W<n>.<p> -Gate enact -Verdict DONE -Reversible <none|partial|full> -Observable <yes|no>`. (RP,
  `## Gate 7 - enact`)
- Verdicts `DONE | N/A | DEFERRED`. No enactment in the phase: `-Verdict N/A`, no artifact needed.
  Irreversible and currently unobservable: the wrapper refuses `DONE` (exit 95); record `DEFERRED`
  and hold until the outcome can be read. (RP, `## Gate 7 - enact`; PPT, `## The enact step`)
- For a plan or replan phase the act is registering the approved rows in the state: answer
  `-Reversible partial -Observable yes` and record `DONE`, not `N/A`. (RP, `## Gate 7 - enact`)
- The text sent is the text approved at the human gate, and an operator's direction that lets one
  text name a person or credit a view is quoted in `enact-record.md`, beside the act. (RP,
  `## Gate 7 - enact`; ORCH,
  `## Text that leaves the project names no one, and marks what the session proposed`)
- Whether a preview is owed is decided by the two answers; `Reversible: none` always asks. Where
  one is owed, preview the exact thing (charter P6): the literal text of the form, the exact amount
  and destination, the exact commit and branch. A summary is not a preview. Uncertainty defaults to
  not acting, and uncertainty about the class resolves to `none`. (RP, `## Gate 7 - enact`)

Gate `record` and everything the delivery record must answer:

- `delivery-record.md` names the phase id in uppercase, the one index across every project. (RP,
  `## Gate 8 - record`)
- It carries one evidence reference per declared repo. (RP, `## Gate 8 - record`; also
  `### Actor `agent``)
- It gives four answers, owed by every phase in every project. (RP, `## Gate 8 - record`)
- `Docs impact`: the files under the project's docs root that this phase changed, or `none`. The
  label is those two words, as a line, a `## Docs impact` heading over the answer, or in bold.
  `none` is valid and expected, and the answer every time in a project with no `docs` key in
  `keel.json`; exit 96 refuses a missing answer only where that key is declared. (RP,
  `## Gate 8 - record`)
- The prompt template adds: write it as `Docs impact`, not `Docs-impact`; the example line is `Docs
  impact: none`; what is required is the statement, not an edit; a project with no docs root still
  owes the line and writes `none`. (PPT, `## The delivery record`)
- `Remaining phases`: whether the phases still pending in the workstream (scope, order, existence)
  still hold: `unchanged`, or one line naming what no longer holds; the last phase writes `no phases
  remain`. Same label forms; no exit code checks it. Where the answer is not `unchanged`, do not
  re-plan here: finish the record, register the re-plan (`add-phase -Kind replan`, `keel-orchestrator`
  Step 3.5) so that `status` names it, write no prompt for the next phase, and hand back. (RP,
  `## Gate 8 - record`)
- Every check the spec declared `post-enact`, by its `W<n>.<p>-C<n>` id, with the observation that
  settles it: the issue number, what the remote answered, the confirmation reference. `still
  INCONCLUSIVE` with a reason is a complete answer. No exit code checks this. (RP,
  `## Gate 8 - record`)
- Every item a check sent to the verify report's `Anything else I noticed` as deciding nothing: one
  line each, saying what was done or why nothing was. An answer that edits something the verifier
  read is a repair, and another verify round follows. (RP, `## Gate 8 - record`)
- The patch stays as gate 4 took it, because the enact commit moved `HEAD`; if a repair after
  verify really changed the work, re-take it and run another verify round. (RP,
  `## Gate 8 - record`)
- A re-plan's delivery record names each phase it held and the stage it resumes at, one line each,
  such as `W1.2 resumes at verifying`, read from `status` before this gate's verdict is recorded: the
  evidence for the re-plan's fixed check 4. (RP, `## Gate 8 - record`)
- Verdict: `keel-state.ps1 record-verdict -Phase W<n>.<p> -Gate record -Verdict DONE`. This marks
  the phase `delivered`, after which it cannot be revised (exit 90). (RP, `## Gate 8 - record`)
- The gate artifact `delivery-record.md` is not the `record/W<n>.<p>-delivery.md` write-up; outside
  a shared project it lives at
  `%USERPROFILE%\.keel\projects\<slug>\phases\<id>\delivery-record.md`, and its contents are appended
  to the workstream spec under `plan/` at close. (PC, `## How the documentation accumulates`)

The `description:` line of the skill (RP, before the first heading, in the front matter) states:

- "Executes exactly ONE phase of an existing keel workstream - reads the spec and the phase prompt
  (for a planning phase, which has no spec yet, its kind's fixed checks and its brief), grounds live
  before changing anything, does the work or records what the human or a third party did, then hands
  the result to a FRESH verifier subagent that independently checks every W<n>.<p>-C<n> and returns
  the results table."
- "Dispatched by keel-orchestrator only; never a session entry point, even on "implement phase
  W4.2" or "just make this change"."
- "The phase's ACTOR selects what evidence a check accepts - command output for agent, an artifact
  you point at for self, the received deliverable for external - and never which gates run."
- "Resolves FACTUAL unknowns by dispatching fresh advisor subagents with self-contained briefs and
  proceeds; STOPS and asks the human for anything about scope, cost, risk or irreversibility, and
  for anything that would contradict a recorded spec Decision."
- "Commits approved writes locally and reports; never pushes, files, signs or enacts on its own
  initiative."
- The front matter also gives `name: keel-run-phase`.

## Question 2

What the actor changes:

- The actor is read from `status` and determines what the session is about to do. (RP,
  `## Before anything: what kind of phase is this?`)
- `agent`: the session is doing the work; `implement` produces `changes-<repo>.patch` per declared
  repo, or `act-log.md` if the phase declares no repos. (RP,
  `## Before anything: what kind of phase is this?`)
- `self`: the session is recording what the human did; `implement` produces `act-log.md` with
  `Done by:` and `Done on:`. (RP, `## Before anything: what kind of phase is this?`)
- `external`: the session is recording what a third party delivered; `implement` produces
  `act-log.md` naming them and the receipt date. (RP,
  `## Before anything: what kind of phase is this?`)
- On a `self` or `external` phase the session is a scribe and a checker, not a doer: do not narrate
  the act as though you performed it, and do not record it as done until there is evidence. (RP,
  `## Before anything: what kind of phase is this?`; also `## Must not`: do not claim an act you did
  not perform)
- The actor selects what evidence a check accepts (command output for agent, an artifact you point
  at for self, the received deliverable for external) and never which gates run. (RP, front matter
  `description:`, before the first heading)
- The actor selects which evidence a check accepts, and nothing else; it must never add, remove or
  reorder a stage (charter P18). A `self` phase's checks are still artifact-plus-verdict; only the
  evidence differs. Writing "skip verify, the human did it themselves" is the pipeline forking:
  stop. (ORCH, `## Step 2 - load exactly one actor recipe per phase`)
- An `agent` phase's recipe is at gate 4 of `keel-run-phase`; read `references/actor-recipes.md`
  when the actor is `self` or `external`, or when a check names a surface (a web page, a mobile app,
  an API), and load the one recipe that matches. (ORCH,
  `## Step 2 - load exactly one actor recipe per phase`)
- On `self` and `external` phases the verifier checks the evidence of the act, and evidence it
  cannot inspect is `INCONCLUSIVE`. (RP, `## Gate 5 - verify`)
- A gate is not skipped because the actor was not an agent. (RP, `## Must not`)
- In the prompt template the actor appears in the header line (`**Actor:** {{agent / self /
  external}}`), and the "If this phase waits" section is only for `self` and `external` phases that
  depend on someone else. (PPT, `# W{{N}}.{{p}} - {{short name}}` and `## If this phase waits`)
- Found by following the line under `### Actor `self` or `external`` in RP: the actor selects two
  things only, what evidence a check accepts and what "verify independently" means when the hands
  were not the session's. (AR, `# Actor recipes`)

What a planning phase reads in the spec's place:

- Read the phase's kind too. A plan phase (`W<n>.0`) has no spec until its own implement step
  writes one, and a replan phase amends one: where the skill or a template it uses reads the spec
  for such a phase, read instead the fixed checks for its kind and the source its brief names, and
  give those to the plan reviewer and the verifier as the checks. (RP,
  `## Before anything: what kind of phase is this?`)
- Each planning kind copies one fixed-check template into its `plan.md` and its verifier brief, as
  that phase's checks, which nobody writes. (RP, `## Before anything: what kind of phase is this?`)
- A kind `plan` phase of a delivery workstream (`W<n>.0`) copies
  `keel-plan-workstream/templates/FIXED_CHECKS_PLAN.md`. (RP,
  `## Before anything: what kind of phase is this?`)
- A kind `replan` phase, in any workstream, copies
  `keel-plan-workstream/templates/FIXED_CHECKS_REPLAN.md`. (RP,
  `## Before anything: what kind of phase is this?`)
- A kind `plan` phase of a planning workstream copies
  `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, in place of the eight. (RP,
  `## Before anything: what kind of phase is this?`)
- A `deliver` phase copies none: its checks are the spec's. (RP,
  `## Before anything: what kind of phase is this?`)
- The description says the same: for a planning phase, which has no spec yet, its kind's fixed
  checks and its brief. (RP, front matter, before the first heading)
- The procedure a planning phase's gates follow is `keel-plan-workstream` (`keel-plan-epic` in a
  planning workstream that decomposes an epic), with its kind's fixed checks as its checks; for a
  re-plan, `keel-plan-workstream`'s amend mode. A planning phase runs the same eight gates. (ORCH,
  `## Step 0 - resume or start`, the `status` table)
- What the contents of the fixed-check templates are: not found (the six files name them but do not
  state them).

## Question 3

How any helper is started:

- With the Agent tool, as type `keel-workflow:keel-helper`, or the default type where that one is
  not offered. (RP, `## Gate 2 - investigate`)
- Its prompt is the brief's absolute path and a value for each slot, under the slot's own label,
  never the brief's text: the helper reads its brief itself, so the dispatching session does not
  take the brief in to fill it. (RP, `## Gate 2 - investigate`)
- The brief's scratch folder is `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`,
  which the close does not read. (RP, `## Gate 2 - investigate`)
- A helper loads no keel skill, so an obligation on a subagent reader travels in the brief. (ORCH,
  `## Material keel produced is re-measured before you act on it`)

The advisor:

- Factual unknowns go to a fresh advisor subagent (charter P5). Its brief comes from
  `templates/ADVISOR_BRIEF.md` and must be self-contained: paths, commands, the exact question, the
  output format, and the prohibition "do NOT load or invoke any keel-* skill". (RP,
  `## Gate 2 - investigate`)
- Its slots: the question; where to look; the scratch folder; the commands; the control you ran,
  its output, its output when the instrument is broken, and where it was run. (RP,
  `## Gate 2 - investigate`)
- What comes back: a summary and a path, never its whole investigation. (RP,
  `## Gate 2 - investigate`)
- Its answer is keel-produced material, re-measured before it is acted on. (RP,
  `## Gate 1 - ground`)
- Dispatch name: `"advisor <n>"`. (RP, `## Gate 2 - investigate`)
- On a re-plan from a meeting, the reading is dispatched from `templates/TRANSCRIPT_BRIEF.md`,
  bracketed like any other dispatch, as "When the change comes from a meeting" in
  `keel-plan-workstream/SKILL.md` says. (RP, `## Gate 2 - investigate`)

The plan reviewer:

- A fresh subagent that did not write `plan.md`, briefed from `templates/PLAN_REVIEW_BRIEF.md`, to
  read it against the spec's checks and the phase prompt (for a planning phase, against its kind's
  fixed checks and the source its brief names). (RP,
  `### Then hand it to a fresh subagent - not to the operator`;
  `## Before anything: what kind of phase is this?`)
- Its slots: the phase; the paths of `plan.md`, the spec and its section, the phase prompt,
  `grounding.md`, `investigation.md`, the charter or epic document and `keel-state.ps1`; the scratch
  folder; gate 2's control slots. (RP,
  `### Then hand it to a fresh subagent - not to the operator`)
- Bracketed with `dispatch-open -Phase W<n>.<p> -Name "plan reviewer round <n>"` and
  `dispatch-close`; a close that names paths is handled as gate 2 says, each named in `plan.md`.
  (RP, `### Then hand it to a fresh subagent - not to the operator`)
- What comes back: findings, not a verdict. It does not decide whether the plan proceeds, and a
  review that returns a verdict has failed. (RP,
  `### Then hand it to a fresh subagent - not to the operator`)
- The findings go back to the implementer as an iteration: `keel-state.ps1 new-iteration -Phase
  W<n>.<p> -Trigger plan -Detail "<what the review found>"`. Resolve them and rewrite the plan. Exit
  2 means the cap is reached: stop, set stage `escalated`, and hand the findings to the operator.
  The review shares the phase's iteration budget with the `verify` and `human` loops. (RP,
  `### Then hand it to a fresh subagent - not to the operator`)
- A plan that would contradict a recorded Decision is classed `escalate` by the plan reviewer.
  (ORCH, `## An earlier decision is a tradeoff to show, not a rule to enforce`)
- For a draft of text that leaves the project, the fresh plan reviewer is asked which lines of the
  draft name or credit a person, and which unsourced lines are missing from the `Proposed lines:`
  list. (ORCH, `## Text that leaves the project names no one, and marks what the session proposed`)
- Its report and the corrections it proposes are re-measured before being acted on; the obligation
  attaches to the correction proposed, and hardest where the session agrees. (ORCH,
  `## Material keel produced is re-measured before you act on it`)

The verifier:

- A fresh subagent that never saw the work being done (charter P5), briefed from
  `templates/VERIFIER_BRIEF.md` and bracketed with `dispatch-open -Phase W<n>.<p> -Name "verifier
  round <n>"` and `dispatch-close`. Its own report is not compared; a close naming any other path is
  handled as gate 2 says. (RP, `## Gate 5 - verify`)
- Its slots: the phase, the actor and the claim; the phase directory, the project folder and what
  changed; each check; gate 2's control slots; what a previous round confirmed, or `first round,
  nothing carried forward`; what a repair has touched since, or `no repair since the previous
  round`; the report's path. (RP, `## Gate 5 - verify`)
- Quote each check, never reword it, from the spec's phase row, or from `plan.md` in an express
  workstream: an amended check as amended, naming the row or note that amended it, and a
  `SUPERSEDED` one with its declaration, its line and the replacement. (RP, `## Gate 5 - verify`)
- A planning phase's verifier brief carries the copied fixed-check template as its checks. (RP,
  `## Before anything: what kind of phase is this?`)
- `VERIFIER_BRIEF.md` requires a slot naming the quantities and quotations a previous round
  confirmed, to be re-run and not inherited, filled on every brief, with a token of its own for a
  round that carried nothing; a slot arriving missing is something the verifier reports. (ORCH,
  `## Material keel produced is re-measured before you act on it`)
- What comes back: `verify-report.md`, with a row per check matching `| W<n>.<p>-C<n> |` carrying
  `run-by:`, and a `Positive control:` line (exit 96); the description calls it the results table.
  (RP, `## Gate 5 - verify`; front matter, before the first heading)
- The verifier's report with the corrections it proposes, and the session's own repair between
  rounds, are both re-measured material; only the carried-forward slot, filled on every brief, gives
  a reader the repair. The next verifier does not read the repair: it re-runs the check rows. (RP,
  `## Gate 5 - verify`; ORCH, `## Material keel produced is re-measured before you act on it`)
- The session must not verify its own work in its own context. (RP, `## Must not`; PPT, `## Do not`)

How a dispatch is bracketed:

- Run `dispatch-open` before handing the brief over, and `dispatch-close` with the same name when
  the helper returns: `keel-state.ps1 dispatch-open -Phase W<n>.<p> -Name "advisor <n>"` and
  `keel-state.ps1 dispatch-close -Phase W<n>.<p> -Name "advisor <n>"`. (RP,
  `## Gate 2 - investigate`)
- Gates 3 and 5 do the same around their helpers. A clean close prints nothing. (RP,
  `## Gate 2 - investigate`)

A path a close names:

- Name each one in the gate's artifact, and leave each file in place until the operator says what
  to do with it, because the session did not make it. (RP, `## Gate 2 - investigate`)
- The close knows only that a path changed while the helper was out, so if the session wrote one of
  those paths itself in that window, it says which. (RP, `## Gate 2 - investigate`)
- At the human gate every `dispatch-write` friction entry on the phase is presented with the change
  set: each path a helper's dispatch found written while it was out, with the file still in place,
  so the operator says what happens to it; `keel-state.ps1 status -Phase W<n>.<p>` prints the
  phase's friction. (RP, `## Gate 6 - human`)

What the dispatching session owes for a control it puts in a brief:

- Before handing a brief over (the advisor brief, the verifier brief at gate 5), run any positive
  control suggested in it, or label it unmeasured in the brief's own words. A control inside a brief
  carries the brief's authority and gets followed, so one that does not work returns INCONCLUSIVE on
  a phase that was fine. (RP, `## Gate 2 - investigate`)
- State what it printed, and what it prints when the instrument is broken. (RP,
  `## Gate 2 - investigate`; ORCH, `## A control varies the one thing that could make the claim wrong`)
- Say where it was run: beside each control, the folder it was run from, the commit that folder was
  at, and whether it was a working copy or a worktree. (RP, `## Gate 2 - investigate`)
- The control must vary the one thing that could make the claim wrong and hold everything else
  fixed; for a completeness claim the two readings must differ in population as well as pattern; an
  enumeration must be list-independent, derived from the structure of the source, with a name list
  only as a corroborating wider net. (ORCH,
  `## A control varies the one thing that could make the claim wrong`)

What is logged for a question the session resolves itself:

- `keel-state.ps1 open-question -Phase W<n>.<p> -Question "<what was unclear>" -Answer "<what you
  concluded and from what evidence>"`, for every auto-resolved question. These are re-surfaced at
  the human gate: the session may resolve facts itself, but the human sees every one before
  approving. (RP, `## Gate 2 - investigate`)
- At the human gate they appear as the advisor question ledger: every question resolved without
  asking, and on what basis. (RP, `## Gate 6 - human`)

A check that could not be run, or declared `post-enact`:

- A check that could not be run is recorded as not run, never passed or dropped; `INCONCLUSIVE` is
  a legitimate verdict. On `self` and `external` phases, evidence the verifier cannot inspect is
  `INCONCLUSIVE`. (RP, `## Gate 5 - verify`)
- A check the spec declared `post-enact` is `INCONCLUSIVE` by that declaration, with the spec's
  reason in the evidence cell, and is answered in the delivery record (gate 8). Never record it
  `PASS`, on any ground. (RP, `## Gate 5 - verify`)

## Question 4

What reaches the operator:

- Five classes: scope, cost, risk, irreversibility, and anything involving a person; and a
  contradiction with a recorded Decision (the spec's, its epic's or the project charter's). At
  `investigate` the session stops and asks in plain text; the same set applies at `plan`. (RP,
  `## Gate 2 - investigate`; `### What still reaches the operator`)
- A reviewer can decide whether a plan is internally consistent, whether a check can fail, whether
  a step is missing; it cannot decide whether the work is worth doing, what it may cost, what it
  commits somebody to, or whether an earlier decision still holds. (RP,
  `### What still reaches the operator`)
- Everything else (a missing file, a check that cannot fail, a step in the wrong order, a
  contradiction with a fact the spec records such as a path, a count or a step) goes to the
  implementer and never to the operator. (RP, `### What still reaches the operator`)
- The plan is handed to a fresh subagent, not to the operator; the `human` gate before `enact` is
  untouched, and is where the five classes legitimately land and where an irreversible act is
  authorised. (RP, `### Then hand it to a fresh subagent - not to the operator`;
  `### What still reaches the operator`)
- A decision is put to them as a tradeoff, not as a rule they must repeal. Showing it means four
  things: what was decided; who decided it; why, in the row's own reasoning; what keeping it costs
  now. One option is always keeping it. A decision contradiction reaches them at every gate
  (`investigate`, `plan`, and `verify` when a failed check enforces a decision they want changed); a
  fact contradiction does not. Where nothing suggests they want it changed, the question is short
  and recommends keeping it, and still goes to them. (RP, `## Gate 2 - investigate`; ORCH,
  `## An earlier decision is a tradeoff to show, not a rule to enforce`)
- Every question is written under "Asking the human - the question must be answerable without
  keel's vocabulary" in ORCH: plain text, one question at a time, never a multiple-choice control,
  with the five obligations, the fixed shape and the three marks, built from `DECISION_BRIEF.md`.
  (RP, `## Gate 2 - investigate`, `### What still reaches the operator`, `## Gate 6 - human`; ORCH,
  `## Asking the human - the question must be answerable without keel's vocabulary`)
- At the human gate, presented in one place: (1) the change set: the patches, or the act log and
  its evidence; (2) the verify report, including every `INCONCLUSIVE`; (3) the advisor question
  ledger; (4) any `SUPERSEDED` line this phase wrote, which check or control and what was measured;
  (5) the proposed lines, where the phase drafted text that leaves the project, its `Proposed
  lines:` list quoted word for word, `Proposed lines: none` included; (6) every `dispatch-write`
  friction entry on the phase. (RP, `## Gate 6 - human`)
- Every file in that presentation is named by its full path, as text. (RP, `## Gate 6 - human`;
  ORCH, `## Asking the human - the question must be answerable without keel's vocabulary`)
- Run `keel-state.ps1 status` before presenting, and put any warning about the phase's verify
  binding in front of the human with the change set, because the `human` gate's own comparison runs
  only when its verdict is recorded, which is after the approval it should inform. Then wait:
  `APPROVED` or `REJECTED`. (RP, `## Gate 6 - human`)
- Where the change set holds an outward act, the question names each act and asks for it by name:
  end with the acts in plain words, each with its target (such as "push these two commits to `main`
  on `origin`"), and ask which they approve. A reply that names the act approves that act; a bare
  yes to a question listing several things has at times been read by the harness as less, and the
  call recording the approval was refused. (RP, `## Gate 6 - human`)
- No preview says the text is sourced as a whole unless the list reads `Proposed lines: none` and a
  fresh reader has checked the draft against its sources. (ORCH,
  `## Text that leaves the project names no one, and marks what the session proposed`)
- At `enact`, an exact preview where one is owed; `Reversible: none` always asks; an act that is
  `partial` or `full`, `Observable: yes`, and inside the approved change set is performed and
  reported; all three conditions together, or the session asks. `"confirmEveryAct": true` keeps
  every act confirmed except a local commit under the commit rule. (RP, `## Gate 7 - enact`; ORCH,
  `## Whether to ask, or to act and report - reversibility decides`)
- A local commit of an approved or gate-required write in the project folder is made and reported,
  by short hash, subject and files; anything irreversible is always previewed and always confirmed;
  the session never pushes, files, signs, sends or deploys on its own initiative. (RP, `## Must not`;
  ORCH, `## Whether to ask, or to act and report - reversibility decides`)
- On reaching the iteration cap, the findings or feedback are handed to the operator. (RP,
  `### Then hand it to a fresh subagent - not to the operator`; `## Gate 5 - verify`)
- After delivery, the rendered whole shape of the project (see Question 5). (RP,
  `### Then render the whole shape`)
- If the phase needs more than its scope, that is a finding: stop and hand back for re-planning.
  (RP, `## Must not`; PPT, `## Do not`)

What follows a failure:

- On verify `FAIL`: `new-iteration -Trigger verify`. Exit 2 means the cap is reached: stop, set
  stage `escalated`, and hand the feedback to the human. (RP, `## Gate 5 - verify`)
- Every `new-iteration -Detail` states how many findings the round returned and whether any is in a
  measured fact, such as `4 findings, 1 in a measured fact: C3's count was taken before the last
  edit`: the cap's refusal prints each round's detail. (RP, `## Gate 5 - verify`; ORCH,
  `## Step 5 - loops`)
- The cap is raised only with `lift-cap`, for this phase and on the operator's own words. (RP,
  `## Gate 5 - verify`)
- The loop command covers a plan review returning findings, a verify fail, a human rejection and a
  refused enactment: `keel-state.ps1 new-iteration -Phase W<n>.<p> -Trigger
  <verify|human|enact|plan> -Detail "<what happened>"`. Exit 0: re-dispatch with the feedback as
  additional input. Exit 2 (`CAP-REACHED`): stop; nothing was incremented and nothing created; run
  `set-stage -Stage escalated` and hand the accumulated feedback to the human; the refusal prints
  every round's detail and any lift, oldest first, and those lines go in front of the human. (ORCH,
  `## Step 5 - loops`)
- The lift: `keel-state.ps1 lift-cap -Phase W<n>.<p> -Rounds <n> -Detail "<the operator's own
  words>"`, only on their words, never inferred from an earlier broader yes; the default cap and
  every other phase are unchanged; the wrapper cannot verify the words came from the operator. After
  a lift, issue the refused `new-iteration` again with the same `-Detail`; a phase set `escalated`
  resumes at its next `record-verdict`. (ORCH, `## Step 5 - loops`)
- A plan review's findings are an iteration with `-Trigger plan`, sharing the budget with the
  `verify` and `human` loops. (RP, `### Then hand it to a fresh subagent - not to the operator`)
- A check that fails because it enforces a decision the operator now wants changed is not the
  session's to repair, and a check or control measured wrong has a route of its own; both are under
  "An earlier decision is a tradeoff to show, not a rule to enforce" in ORCH. (RP,
  `## Gate 5 - verify`)
- Found by following the line "Four occasions are in `references/decisions.md`" under
  `## An earlier decision is a tradeoff to show, not a rule to enforce` in ORCH: when the operator
  amends a decision during a phase, a dated row is appended to the document holding it, labelled as
  theirs and naming the row it amends; in the same answer every check whose wording depended on the
  old decision gets its amended text, approved with the amendment before the next verify round; the
  amended check text goes as a dated row appended to the spec's Decisions, by check id and naming
  the decision row, or in an express workstream a dated note beside the check in `plan.md`; the
  phase table and section 5 are not rewritten; the running session carries on (not a re-plan, not
  amend mode). (DEC, `## An earlier decision is a tradeoff to show, not a rule to enforce`)
- Found the same way: a check or control measured wrong as a matter of fact, with no decision
  behind it, keeps its text and gains a dated `SUPERSEDED` line directly beneath its declaration,
  naming why and where the working replacement is (beneath the check in `plan.md` in an express
  workstream). It needs no operator approval, but a check is not wrong because it failed: the next
  verifier is given the declaration, the line and the replacement, runs the replacement and re-takes
  the measurement the line cites, and a line whose measurement does not hold is a `FAIL`. The line
  is shown to the operator at the `human` gate. (DEC,
  `## An earlier decision is a tradeoff to show, not a rule to enforce`)
- A verifier still fails a departure from a recorded decision that is not named and recorded as
  amended. (ORCH, `## An earlier decision is a tradeoff to show, not a rule to enforce`)
- `investigate` may record `BLOCKED`; blocked on someone else uses `set-waiting` with both
  `-WaitingOn` and `-ReviewOn` (both mandatory, exit 95 per ORCH). (RP, `## Gate 2 - investigate`;
  ORCH, `## Step 6 - waiting is a first-class state`)
- An irreversible and unobservable enactment is refused `DONE` at exit 95: record `DEFERRED` and
  hold. (RP, `## Gate 7 - enact`)
- Friction is recorded as it happens, whenever the human corrects the session, a document turns out
  stale, an absence claim needs a second attempt, or work is redone: `keel-state.ps1 note-friction
  -Phase W<n>.<p> -Kind <correction|rework|assertion|gap|stale-doc> -Detail "<what>"`. (RP,
  `## Throughout - record friction as it happens`)

What follows a repair:

- A repair after a PASS is followed by another verify round: if anything the verifier read (a
  deliverable, a patch, a record it checked) changes after it returned `PASS` or `INCONCLUSIVE`, run
  another round before the human gate. (RP, `## Gate 5 - verify`)
- The wrapper fingerprints what was verified; the `human`, `enact` and `record` gates and `status`
  warn when it has moved, and still record: the gates name up to ten paths, `status` the count and
  the first. (RP, `## Gate 5 - verify`)
- Not moves: the writes gates 6 to 8 require (the enact and delivery records, the commit, the spec
  line, the next prompt, a line-ending repair to a pinned file, the index rebuild, the handoff) and,
  usually, a version acknowledgement changing only `keelVersion` in `keel.json`. (RP,
  `## Gate 5 - verify`)
- Known to warn, in an incomplete list: a `keel.json` already differing at verify, a tree over the
  path cap, a `keel.json` reached through a declared repo. (RP, `## Gate 5 - verify`)
- The next verifier brief carries what a previous round confirmed and what a repair has touched
  since (or the two fixed tokens). (RP, `## Gate 5 - verify`)
- The session's own repair between verify rounds is re-measured material. (RP,
  `## Gate 5 - verify`; ORCH, `## Material keel produced is re-measured before you act on it`)
- At gate 8, an answer to an `Anything else I noticed` item that edits something the verifier read
  is a repair, and another verify round follows; and if a repair after verify really changed the
  work, re-take the patch and run another verify round. (RP, `## Gate 8 - record`)

## Question 5

The delivery record itself is covered under Question 1 (gate `record`). After it:

The next prompt:

- Planning wrote one prompt, this phase's; every later prompt is written at this gate. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`; ORCH,
  `## Step 3 - the pipeline`)
- Take the next runnable phase in this workstream by the spec's declared run order, never by phase
  number, and write its prompt from `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md` to
  `plan/prompts/W<n>.<p>-prompt.md`. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)
- A phase that already has a prompt, as a held phase does when a re-plan is delivered, gets none:
  the amended spec outranks it. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)
- Register it, or the next session is not told: `keel-state.ps1 revise-phase -Phase W<n>.<p>
  -PromptPath plan/prompts/W<n>.<p>-prompt.md`. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)
- Where `Remaining phases` is not `unchanged`, no prompt is written for the next phase; the re-plan
  is registered and the session hands back. (RP, `## Gate 8 - record`)
- The template is written for a fresh session that never saw the planning conversation and must be
  complete on its own (paths, commands, checks, what is out of scope); it must never say "as we
  discussed" or "the approach we agreed" or reference anything existing only in a conversation. Its
  sections: the header (project, workstream, actor, spec, run order position, due), `## Start here`,
  `## What this phase changes`, `## What is already true`, `## Checks this phase must pass`,
  `## Out of scope for this phase`, `## The enact step`, `## The delivery record`,
  `## If this phase waits`, `## Do not`. (PPT, before the first heading and each named heading)
- In the template, files are named by symbol, heading or unique string, never by line number
  (charter P8); checks are copied verbatim from the spec (the spec is right where they disagree),
  each with a positive control and what it printed, a broken-instrument output or `not established`,
  and `Run by:` agent or human decided at planning time; the enact step gives `What happens`,
  `Reversible`, `Observable`, or "none" (then the enact gate is recorded N/A); the delivery record
  section is fixed text. (PPT, `## What this phase changes`, `## Checks this phase must pass`,
  `## The enact step`, `## The delivery record`)

A freed phase:

- When this gate's `record-verdict` prints `<id>'s needs are met by this delivery, and it has no
  prompt`, write that phase's prompt now, from the same template, against what this phase produced,
  and register it with the command the line names. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)
- A planning phase (kind `plan`) gets no such line. (same heading)
- In a project that shares its progress, anyone may register the prompt of a phase still at
  `planned`, and only its owner once it has started (exit 88): then write the prompt and tell its
  owner. (same heading)

A last phase:

- Where there is no next phase, nothing is written, and the next event is close-out. Do not invent
  a phase (exit 94). (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)
- The last phase writes `no phases remain` under `Remaining phases`. (RP, `## Gate 8 - record`)
- In a planning workstream that decomposes an epic, while the ledger holds a `NOT-DECOMPOSED` area
  the operator means to take on, register the next session (`add-phase -Kind plan`, its brief
  pointing at the epic document) so that `status` names it. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)

What the spec gains:

- One line added to the spec's section 5 naming the delivery record's path; the plan above it is
  not rewritten. A planning workstream has no spec: the line goes under its epic document's ledger
  amendments, or, at the project root, nowhere. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)

The index:

- The prompt and that line stale the document index, so it is rebuilt in the same commit, in the
  order "Ending a session - write the handoff before you hand back" in ORCH states, staging the spec
  and the rebuilt `reference/INDEX.md` together. That commit, with this gate's other writes in the
  project folder, is made and reported. (RP,
  `### Write the next phase's prompt - this is where later prompts come from`)
- The order is write, repair, rebuild, commit together. Repair is the line-ending step, decided by
  counting bytes, done before the rebuild. Rebuild uses the command under "Rebuilding the index" in
  `keel-project-context`. Commit stages the handoff and the rebuilt `reference/INDEX.md` in one
  commit, because the checker reads the working tree, never the git index. (ORCH,
  `## Ending a session - write the handoff before you hand back`)
- The rebuild command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1" -Write`, run from the
  project folder; this is the one place the command is written with its path, and the path is never
  built by hand from another skill's location. (PC, `## Rebuilding the index`)

The render of the project's shape:

- The phase is delivered; before handing back, show the human where it sits. Run both verbs:
  `keel-state.ps1 tree` (the hierarchy, and each goal's stored status label) and `keel-state.ps1
  goal-coverage` (computed linkage: which workstreams claim which goal). (RP,
  `### Then render the whole shape`)
- Reconcile them and surface any disagreement instead of resolving it. `tree` prints the stored
  label, `[UNADDRESSED]`, or nothing once claimed; `goal-coverage` computes it from live links,
  `CLAIMED by 2: W3, W7`, or `UNADDRESSED (declared)`. Where they disagree, print both readings and
  say that they disagree; do not pick one. (same heading)
- The raw verb output is the input, not the deliverable: render an indented hierarchy (goals, then
  workstreams, then phases) with a status marker on every line, mark the phase just delivered, and
  expand every identifier where it first appears (a goal id with the goal's text, a phase id with
  its scope). (same heading)
- The whole shape every time, not the delta: every goal, workstream and phase, including those this
  phase did not touch. (same heading)

The handoff and the hand back:

- Before handing back, write the handoff, per "Ending a session - write the handoff before you hand
  back" in ORCH. (RP, `### Then render the whole shape`)
- `keel-state.ps1 handoff -Next "<what the next session should do>" -Detail "<the measurement that
  makes it next>"`, both mandatory (exit 95); written when `status` would not print a `brief:` line
  (printed only when the next item is a phase carrying a `promptPath`); a next item of `close W<n>`
  owes none; never hand-written; written last. (ORCH,
  `## Ending a session - write the handoff before you hand back`)
- One phase, then hand back to `keel-orchestrator`; no second phase is run. (RP, `## Must not`)

## Question 6

Actor `agent`:

- A check accepts command output pasted verbatim, a patch, a headless render or a live query, never
  a summary of one. (RP, `### Actor `agent``)
- `add-repo` registers each repo once, with its branch, and `record` demands an evidence reference
  for each declared repo, as `implement` demands a patch. (RP, `### Actor `agent``)
- With declared repos the phase produces one `changes-<repo>.patch` per declared repo, taken with
  `git -C <resolved path for that repo> diff > "<phase dir>/changes-<name>.patch"`; the wrapper
  refuses if a declared repo has no patch (exit 96). (RP, `### Actor `agent``;
  `## Before anything: what kind of phase is this?`)
- With no declared repos, its output is documents, records or a decision, and it writes
  `act-log.md` with `Done by: claude`, `Done on: <yyyy-MM-dd>` and `Produced: <each file you wrote,
  by path>`. If it did touch code: `add-repo`, then `revise-phase -Repos`, and the patch is required
  again. (RP, `### Actor `agent``)
- The description words it as "command output for agent". (RP, front matter, before the first
  heading)
- The `agent` recipe is at gate 4 of `keel-run-phase`. (ORCH,
  `## Step 2 - load exactly one actor recipe per phase`)

A phase touching several repos:

- It is defended by one patch per declared repo at `implement` (exit 96 if one is missing) and one
  evidence reference per declared repo in `delivery-record.md` at `record`. (RP, `### Actor
  `agent``; `## Gate 8 - record`)
- Each repo is registered once with its branch (`add-repo`) and checked before being touched with
  `keel-state.ps1 repos`, since a declared repo may have moved, be on the wrong branch or have a
  detached HEAD. An `external` repo is never moved or reorganised, and every commit against it is
  previewed as a deploy would be. (RP, `### Actor `agent``)
- Any further rule specific to several repos: not found.

Actor `self`:

- In the six files: the description gives "an artifact you point at for self"; `implement` produces
  `act-log.md` with `Done by:` and `Done on:` (exit 96); the verifier checks the evidence of the
  act, and evidence it cannot inspect is `INCONCLUSIVE`. (RP, front matter;
  `## Before anything: what kind of phase is this?`; `### Actor `self` or `external``;
  `## Gate 5 - verify`)
- Found by following the line under `### Actor `self` or `external`` in RP (and under
  `## Step 2 - load exactly one actor recipe per phase` in ORCH): the human acts; the session tells
  them exactly what to do and waits. The steps go in the conversation, never only in a file; each
  step is one action, followed by what the operator should see if it worked; steps are given up to
  the next point where the session needs something back, then it stops and waits; a run of actions
  with nothing to report back goes in one message; the test is that the operator can start without
  opening anything; files are named by full path. (AR, `## The three actors`)
- Found the same way: evidence a check accepts is an artifact the human points at, placed in the
  phase directory or cited by an identifier that can be looked up later: a confirmation or
  reference number; a filed document, or a path to one in the quarantine; a dated screenshot in the
  phase directory; a transaction hash; an email whose date and sender are recorded. (AR,
  `### `self` - you do it`)
- Found the same way: implement artifact is `act-log.md` with `Done by:` and `Done on:` (exit 96);
  verify: the fresh subagent cannot re-run the act, so it checks that the cited artifact exists,
  that it says what the check claims, and that its date is consistent; evidence that cannot be
  inspected is `INCONCLUSIVE`, never `PASS`. (AR, `### `self` - you do it`)

Actor `external`:

- In the six files: the description gives "the received deliverable for external"; `implement`
  produces `act-log.md` naming the third party and the receipt date; uninspectable evidence is
  `INCONCLUSIVE`. (RP, front matter; `## Before anything: what kind of phase is this?`;
  `## Gate 5 - verify`)
- Found by following the same lines: evidence a check accepts is the received deliverable itself,
  plus who sent it and when: a report, a signed document, an approval email, a filing
  acknowledgement. (AR, `### `external` - someone else does it`)
- Found the same way: implement artifact is `act-log.md` with `Done by:` naming the third party and
  `Done on:` dating receipt, not the date of asking; verify: the fresh subagent inspects the
  deliverable against the check, and a report of what the third party said is not evidence, their
  deliverable is. (AR, `### `external` - someone else does it`)
- Found the same way: it pairs with `waiting`: `keel-state.ps1 set-waiting -Phase W<n>.<p>
  -WaitingOn "<who and role>" -ReviewOn <yyyy-MM-dd>`, with both who and a review date demanded, so
  that `status` can print `CHASE:`. If they have not delivered, that is not a failure: set waiting
  and hand back. (AR, `### `external` - someone else does it`; `## The three actors`)

For every actor:

- The actor never adds, removes or reorders a stage (charter P18). (ORCH,
  `## Step 2 - load exactly one actor recipe per phase`)
- A check is not recorded as passed without naming the file or command that decided it. (PPT,
  `## Do not`)
- Found by following the ORCH line for a check that names a surface: by surface, a code repo takes
  whatever that repo declares (typecheck, unit tests, a build); anything deployed takes a probe
  reporting the running commit or version; a produced document takes a diff against the previous
  version and a check of the specific claim changed; a filing takes the receiving system's own
  confirmation; an on-chain action takes a transaction hash, confirmed, read back from an explorer
  or node; money moved takes the statement line, not the transfer screen; a third party's work
  takes the deliverable, dated, from a named sender. These are dated pointers, not guarantees. (AR,
  `## Verification recipes by surface`)

## Question 7

When it is filled, and what it is and is not:

- Fill it before rendering any question that reaches the operator. (DB, before the first heading;
  ORCH, `## Asking the human - the question must be answerable without keel's vocabulary`)
- It is a shape a question is built from, not a checklist to grade one against. Nothing enforces
  it. (DB, before the first heading)
- Fill every `{{...}}` and delete the comments. (DB, before the first heading)
- It is not used to decide whether to ask: reversibility settles that, and the file governs only
  how the question is written once owed. (DB, `## Do NOT`)

Title:

- The decision, in one line, in the operator's own words. (DB,
  `# {{the decision, in one line, in the operator's own words}}`)

Section 1:

- One sentence, before the options: what changes for them, depending on which option they pick.
  (DB, `## 1. AT STAKE - one sentence, before the options`)

Section 2:

- A table with columns `identifier` and `the words that replace it in the question`, one row per
  identifier (the sample rows show a signal id and a principle number); every identifier is
  expanded here and used expanded below; the right-hand column is the text that appears in the
  question in section 6. (DB,
  `## 2. PLAIN WORDS - every identifier, expanded here and used expanded below`)

Section 3:

- Three recap slots: what the project is for, in one sentence; what was tried, and by whom (the
  work this question is downstream of), in one or two sentences; what came back (the finding, the
  result, what makes a decision necessary now), in one or two sentences, with its measurement going
  in section 5. (DB, `## 3. WHAT THIS IS ABOUT - the work they did not watch`)
- The earlier decision this touches: what was decided, who decided it, why, and what keeping it
  costs now; or `none`. (same heading; ORCH,
  `## An earlier decision is a tradeoff to show, not a rule to enforce`, which says section 3
  carries the slot)
- Where the decision is about what a table, column, figure or file will hold: one or two of their
  own real instances worked through (in conversation only if the project has quarantine on); or
  `not a data-shape question`. (DB, `## 3. WHAT THIS IS ABOUT - the work they did not watch`)
- When the recap may be skipped: the three recap slots are skipped only when the question rests on
  nothing the operator has not seen; if unsure whether they have read something, they have not.
  (same heading)

Section 4:

- `**Reversible:** {{none / partial / full}} · **Observable:** {{yes / no}}`, the two values copied
  from the answers collected at the enact gate. (DB, `## 4. WHAT CANNOT BE UNDONE`)
- The sentence naming what cannot be taken back, in the words they are choosing between. If nothing
  is irreversible, say so and say how each option is undone. (same heading)

Section 5:

- Two to four options. Each is `### Option A - {{label, in plain words}}` (then B and so on), with:
  what happens if they pick it, in one or two sentences; `**Claims:**`, each claim worded as it
  appears in the question, followed by `->` and the command and its actual output, or the single
  word `UNMEASURED`; and `**Costs:**`, what it takes or what it gives up. (DB,
  `## 5. THE OPTIONS - each claim measured, or labelled unmeasured`)
- Where the recommendation stands in the brief: a `**Recommendation:**` line, which one and the
  single reason, at the end of section 5 after the last option. (same heading, under
  `### Option B - {{label, in plain words}}`)

Section 6:

- Order: the stake, the recap from section 3, irreversibility, the options with their claims, the
  recommendation, with the recommended option first. It is asked as plain text in the reply, as
  "Asking the human - the question must be answerable without keel's vocabulary" in ORCH defines.
  (DB, `## 6. THE QUESTION, ASSEMBLED`)
- The assembled text: a heading `# 🔶 {{the decision, in one line}}`; the stake in one bold
  sentence; the recap (what the work was, in plain language, for a reader who did not watch it);
  `⚠️ **{{what cannot be undone}}**` or `Nothing here is irreversible.`; `## The options`, with the
  recommended option first, set in a quote block and marked `✅`, each claim measured or labelled
  unmeasured, then the next options in bold with what each means; `## Why I recommend {{A}}`, one
  short paragraph; and a closing line `**Reply however you like** - pick one, name a different
  option, or ask about any of them.` (DB, `## 6. THE QUESTION, ASSEMBLED`)
- Where the recommendation stands in the question: the recommended option is first among the
  options and marked, and one short paragraph after the options says why. (DB,
  `## 6. THE QUESTION, ASSEMBLED`; ORCH,
  `## Asking the human - the question must be answerable without keel's vocabulary`)
- The same shape is fixed in ORCH, a blank line between each part: a heading naming the decision;
  one bolded sentence of stake; the recap; a line naming irreversibility, or saying plainly nothing
  is irreversible; the options, each set apart, the recommended one first and marked; one short
  paragraph of why; the invitation to reply in prose, on its own line. Three marks and no others: 🔶
  the heading of a question put to the operator, ✅ the recommended option, ⚠️ an act that cannot be
  undone. (ORCH, `## Asking the human - the question must be answerable without keel's vocabulary`)
- The recap is at most five short sentences, with no file names, version numbers, counts or process
  history; a measurement goes inside the option it supports; the worked instances and the earlier
  decision are two more lines, not counted in the five. (ORCH, same heading)

The "Do NOT" list forbids (DB, `## Do NOT`):

- Shipping the brief with a `{{...}}` left in it.
- Putting an identifier in section 6 that section 2 does not expand.
- Writing a claim in section 5 with neither a measurement nor the word UNMEASURED beside it.
- Answering section 3 with the phase id and the document paths: the reader needs what the work
  was.
- Restating the five obligations in a filled copy: they live in `keel-orchestrator/SKILL.md`.
- Using the brief to decide whether to ask: reversibility settles that; the file governs only how
  the question is written once owed.

# Part two: the four briefs

Each question below is answered from one file only. Short names:

- **ADV** = `plugins/keel-workflow/skills/keel-run-phase/templates/ADVISOR_BRIEF.md`
- **PRB** = `plugins/keel-workflow/skills/keel-run-phase/templates/PLAN_REVIEW_BRIEF.md`
- **TRB** = `plugins/keel-workflow/skills/keel-run-phase/templates/TRANSCRIPT_BRIEF.md`
- **VRB** = `plugins/keel-workflow/skills/keel-run-phase/templates/VERIFIER_BRIEF.md`

As in part one, a heading that holds a long dash in the source is written with a plain hyphen.

## Question 8

What an advisor must be given:

- The helper reads the brief file itself; its caller's message gives the value of each `{{...}}`
  under the label that stands before it. (ADV, before the first heading, the comment opening
  "ADVISOR BRIEF TEMPLATE. The helper reads this file itself")
- Its role: it answers one factual question about a project on this machine, and answers only what
  is asked. (ADV, before the first heading, "You are answering one factual question")
- The question: ONE question, answerable by looking; not "is this a good idea". (ADV,
  `## The question`)
- Where to look: absolute paths, naming files by symbol, heading or unique string, never by line
  number, which rots; given as a list of absolute paths into the project folder. (ADV,
  `## Where to look`)
- The scratch folder, `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`: the one place
  a scratch file of the advisor's may go; on this machine only, never under a project's `progress\`
  folder. (ADV, `## Where to look`)
- The commands it may run: exact commands, read-only; if a command needs a working directory, the
  brief says which. (ADV, `## Commands you may run`)
- The control already run by the session that wrote the brief: the control and its ACTUAL output,
  or `none suggested`, or the control plus the word `UNMEASURED` if it was proposed but never run.
  (ADV, `## What "I could not find it" requires`)
- What that control prints when the instrument is BROKEN: the output the same command gives when
  the thing it looks for is absent, or when the pattern is wrong, or `not established`. A control
  whose broken-case output is not stated has not been shown to discriminate (the brief points at "A
  control varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`).
  (ADV, `## What "I could not find it" requires`)
- Where that control was run: the folder, its commit, and working copy or worktree. If the advisor
  runs it somewhere else and it prints something different, it says where it ran it before calling
  the instrument broken. (ADV, `## What "I could not find it" requires`)

What an absence answer requires:

- If the answer is that something is absent, it must include a positive control: a second query,
  of the same kind, proving the instrument would have found the thing had it been there. The
  example: to report one month missing from a folder, list the folder and show that the months
  before and after it are returned by the same command; without that, "not found" may only mean
  "not searched". (ADV, `## What "I could not find it" requires`)
- An absence claim without a positive control is not an answer: the advisor says it could not
  establish it. (ADV, `## What "I could not find it" requires`)

What it must return:

- Exactly this format: `ANSWER:` one or two sentences; `EVIDENCE:` the command run and its ACTUAL
  output, or the file and the exact string matched; `CONTROL:` the positive control and its output
  if this is an absence claim, otherwise "n/a"; `CONFIDENCE: high | medium | low`; `UNKNOWN:`
  anything it could not establish, and what would establish it. (ADV, `## Return format`)
- Not its whole investigation: the format above. (ADV, `## Do NOT`)

What it must not do (ADV, `## Do NOT`):

- Do NOT load or invoke any `keel-*` skill: it is not running the workflow, it is answering a
  question for a session that is.
- Do not edit, create or delete anything; this is read-only. The one exception is a scratch file
  in the scratch folder named under "Where to look".
- Do not write to `%USERPROFILE%\.keel\`, except in that scratch folder, or run `keel-state.ps1`.
- The dispatching session compares the project folder, every repo it uses and the top level of the
  phase folder before and after the run, and a file written there, other than the report, can be
  recorded against the advisor by name.
- Do not answer a question that was not asked, however interesting.
- Do not guess: `UNKNOWN` is a real and useful answer.
- Do not include identifying personal information in the answer if the project has quarantine on:
  describe what was found without reproducing it. In such a project every control uses synthetic
  values, never a real identifier, account number, address or name, and no real identifying value
  is written anywhere outside the quarantine, the answer and any scratch file included.

## Question 9

Its role and what it is given:

- The helper reads the brief file itself; its caller's message gives the value of each `{{...}}`
  under the label that stands before it. (PRB, before the first heading, the comment opening "PLAN
  REVIEW BRIEF TEMPLATE. The helper reads this file itself")
- It reviews a plan for one phase of work, before that work starts. It did not write the plan and
  has no stake in it proceeding. Its job is to find what is wrong with it, and to return what it
  found, not to decide whether it goes ahead; someone else decides that. (PRB, before the first
  heading, "You are reviewing a plan for one phase of work")
- The slots: `Phase:` the phase id and short name; `The plan:` absolute path to `plan.md` in the
  phase directory; `The spec it must serve:` absolute path to the workstream spec, and the section
  to read; `The phase prompt it answers:` absolute path to the phase prompt, or `none - express
  workstream`; `Also written by the same session, for context:` the `grounding.md` and
  `investigation.md` paths; `Earlier decisions it may touch:` absolute path to the project's
  `CHARTER.md`, and to the epic document if the workstream sits under an epic, or none; `The wrapper
  source, for question 7:` absolute path to `keel-state.ps1`; `Scratch folder:`
  `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`, the one place a scratch file may
  go, to re-take a figure or try a command, on this machine only, never under a project's
  `progress\` folder. (PRB, `## What you are reading`)
- It reads the plan against the other three, and against the decisions named. Where the plan and
  the spec disagree, the spec is the authority and the disagreement is a finding; question 4 says
  which kind when the disagreement is with a recorded decision. (PRB, `## What you are reading`)
- The three control slots: the control already run by the session that wrote the brief (the control
  and its ACTUAL output, or `none suggested`, or the control plus the word `UNMEASURED`); what that
  control prints when the instrument is BROKEN (or `not established`); where that control was run
  (the folder, its commit, and working copy or worktree), with the instruction to say where it was
  re-run before calling the instrument broken. (PRB, `## Absence claims need a positive control`)

The ten numbered questions, each answered by looking, not by reasoning about what a plan like this
usually does (PRB, `## What to look for`):

- 1. Does every change the plan lists actually serve this phase's scope? A change that serves a
  different phase, or no phase, is scope expansion and is a finding.
- 2. Is anything the phase's scope requires missing from the plan? Compare against the spec's row
  for this phase and against the phase prompt, item by item.
- 3. Can each of the phase's numbered checks fail? A check that passes whatever the work produces
  is not a check. Say which check, and what would make it able to fail.
- 4. Does the plan contradict the spec, or a recorded Decision, in the spec or in a document named
  under "Earlier decisions it may touch"? Quote both sides and keep the two kinds apart. A
  contradiction with a fact the spec records (a path, a count, a step) is `defect`, and so is one
  with a check, unless the check was written from a recorded Decision. A contradiction with a
  recorded Decision is `escalate`: whether an earlier decision still holds is the operator's call,
  not the implementer's, so say what was decided, who decided it if the row says, and what keeping
  it would cost this plan. The reasoning is under "An earlier decision is a tradeoff to show, not a
  rule to enforce" in `keel-orchestrator/SKILL.md`; the question can be applied without reading it.
- 5. Is any step in an order that cannot work? One step needing the output of a later one; a
  measurement taken before the thing it measures exists.
- 6. Does the plan assert anything about live state that was not measured? A count, a version, a
  file's contents, a claim that something is absent. An absence claim with no positive control (a
  second query proving the instrument would have found the thing had it been there) is a finding
  every time (charter P7).
- 7. Would the plan's enact command run as written, and does each stored field a check names
  exist? Check both against the wrapper source or an observed record, not against the plan's own
  vocabulary: the command's verb and the parameters it requires, and a field read from a record or
  from a write in the source. A command the wrapper would refuse or a field nothing writes is
  `defect`; the first surfaces after the act has begun, the second after it has finished. Where the
  enact step runs no wrapper verb and no check names a stored field, there is nothing to report.
- 8. Where the phase drafts text to be published outside the project (a ticket, a card, a message,
  a signal, a pull request): does any line of the draft name a person, or credit a decision, wish,
  proposal, agreement or statement to anyone, by name or by a role? And is any line the drafter
  wrote with no source behind it missing from the draft's `Proposed lines:` list (a requirement, an
  acceptance criterion, a method, a date or a figure that no document, record or measurement
  supplies)? Each is `defect`; quote the line. Where the phase drafts no such text, there is nothing
  to report.
- 9. Do the checks, taken together, cover every demand the phase's row makes? Read the row's own
  sentences and list what each demands. Then read the spec's table of demands for this phase. A
  demand of the row that is missing from the table is `gap`, and so is a demand in the table with no
  check beside it that is not marked uncovered.
- 10. Where the plan holds a question for the operator, or the options of one, which claims inside
  the options were not measured? A claim about what a mechanism does, what a setting enforces or
  what a check would catch needs its command and output beside it, or the word `unmeasured` in the
  option's own words. Each claim with neither is `unmeasured`; quote it.

What is not its to decide (PRB, `## What is NOT yours to decide`):

- Five classes, and one kind of contradiction: flag them, do not resolve them, and do not let them
  decide the findings list.
- Scope: whether this work is the right work.
- Cost: whether it is worth what it will take.
- Risk: whether an acceptable amount of it is being taken.
- Irreversibility: whether an act that cannot be undone should happen.
- Anything involving a person: a commitment made on someone's behalf, a message sent to someone, a
  deadline that binds somebody.
- Whether an earlier decision still holds: a contradiction between the plan and a recorded Decision
  (question 4). Not the implementer's either: it goes to the operator as a tradeoff.
- These reach the operator, through the dispatching session. If one of them is what worries the
  reviewer, it returns it as a finding with `class: escalate` and says plainly why it is not its to
  decide. Everything else it finds is for the implementer.

What it returns (PRB, `## Return format`):

- A findings list and nothing else. One entry per finding: `FINDING <n>`, then `class:` `defect |
  gap | unmeasured | escalate`; `where:` the file and the heading or unique string it sits under,
  never a line number; `what:` one or two sentences, what is wrong; `why:` what goes wrong
  downstream if it ships as written.
- Then one closing line, exactly: `FINDINGS: <n>`.
- There is no verdict field, no overall line and no recommendation. It does not write "the plan
  looks sound", "safe to proceed", "approved" or any equivalent. With nothing to report it returns
  `FINDINGS: 0` and stops: that is a complete and expected answer (charter P16), not a thin one.

Every class a finding may take (PRB, `## Return format`, the table under "The classes:"):

- `defect`: the plan is wrong as written: it contradicts a fact the spec records (a path, a count,
  a step), or a step cannot work.
- `gap`: something required is absent: a change, a check, a measurement.
- `unmeasured`: a claim about live state with nothing behind it, or an absence claim with no
  positive control.
- `escalate`: one of the five classes above, or a contradiction with a recorded Decision; for the
  operator, not the implementer.

Its own absence claims:

- If any finding concludes something is not present in the plan, it runs a second query proving its
  instrument would have found it had it been there, and shows that output in `why:`. Without a
  control, a zero may only mean it did not search (charter P7). (PRB,
  `## Absence claims need a positive control`)

What it must not do (PRB, `## Do NOT`):

- Do NOT load or invoke any `keel-*` skill: it is reading one file for a session that is running
  the workflow.
- Do NOT return a verdict: not `PASS`, not `APPROVED`, not "this is ready". The findings list is
  the whole of the output, and adding a verdict is the one failure the brief exists to prevent.
- Do not edit, create or delete anything, the plan included; read-only. The one exception is a
  scratch file in the scratch folder named under "What you are reading".
- The dispatching session compares the project folder, every repo it uses and the top level of the
  phase folder before and after the run, and a file written there, other than the report, can be
  recorded against the reviewer by name.
- Do not write to `%USERPROFILE%\.keel\`, except in that scratch folder, or run a `keel-state.ps1`
  verb that writes. These forms write nothing and may be run to re-take a figure: `status` with no
  arguments, `tree`, `order` with no arguments, `signals` and `goal-coverage`. Not `status -Phase`
  or `status -Json`, which print the working session's own notes.
- Do not fix what is found: the reviewer reports, the implementer repairs.
- Do not return the whole reading: return the format above.
- Do not pad the list to look thorough: a padded finding costs an iteration out of a budget of
  three, shared with the verify and human loops.
- Do not soften a finding because the plan reads as carefully written: it was written by someone
  who could not see what the reviewer can.
- Do not include identifying personal information in a finding if the project has quarantine on:
  describe without reproducing. In such a project every control uses synthetic values, never a real
  identifier, account number, address or name, and no real identifying value is written anywhere
  outside the quarantine, the findings and any scratch file included.

## Question 10

What the brief is and what it is given:

- It is the prompt for a FRESH subagent that reads a meeting transcript against a fixed list of
  sources, for a re-plan that amends the plan from a meeting. Why a helper (charter P5): the session
  that will judge the reading should not also produce it, and the searches behind every cell happen
  in the child's context and die there. (TRB, before the first heading, the comment opening
  "TRANSCRIPT BRIEF TEMPLATE - the prompt for a FRESH subagent")
- The sources table is filled BEFORE dispatch, by the session, as "When the change comes from a
  meeting" in `keel-plan-workstream/SKILL.md` says: a source left off it is a source nobody checks.
  Every `{{...}}` is filled and the comments deleted; a brief with a gap is a brief that gets a
  guess. (TRB, before the first heading, same comment)
- The reader's role: it reads one meeting transcript and checks what was said in it against a fixed
  list of sources, reports what each source says about each item, and does not decide what the plan
  should become. (TRB, before the first heading, "You are reading one meeting transcript")
- The transcript: `Path:` the absolute path to the transcript, in the `meeting\` folder or the
  quarantine store; `Meeting date:` `yyyy-MM-dd`. (TRB, `## The transcript`)
- The sources: a table with columns `Source`, `Kind`, `Where it is, or how to read it`; the kinds
  shown are `code` (absolute path to the repo or the files), `tickets` (absolute path to an export,
  or a read-only command) and `records` (absolute paths to the spec, the charter and goals, the
  delivery records). The reading has one column per source, in this order. (TRB, `## The sources`)
- The plan items a row may touch: workstream and phase ids with their titles, goal ids with their
  text, and any date or figure the plan names, or `none listed`. (TRB, `## The plan items`)

What the reading holds (TRB, `## What to produce`):

- One row for every decision and every statement of fact said in the meeting, not only the ones a
  decision rests on. A statement of fact is anything said as true about the work, the product, the
  code, a date or a cost. When unsure whether something counts, it gets a row.
- Column `Timestamp`: the transcript's timestamp for the item, as the transcript writes it.
- Column `Kind`: `decision` or `statement of fact`.
- Column `What it says`: one sentence, close to the transcript's words.
- Column `Speaker`: who said it, as the transcript names them. A speaker is named here and nowhere
  else: the reading stays on this machine.
- Column `Plan item`: the item from the list that it touches, or `none`.
- One cell per source, in the sources table's order, each beginning with exactly one of: `agrees`,
  then the words read that agree, quoted, and where; `contradicts: "<quote>" (<where>)`, the
  source's own words copied exactly, and the file and heading, or the ticket's id; `says nothing`,
  then the search run or the files read, so it can be re-run; `could not check: <why>`, the source
  could not be read, and why.
- Every cell names what was read or the search run. No cell is left blank: a source not reached is
  `could not check`, with the reason.
- The reading is written to the given absolute path of `reading.md`, in the same `meeting\` folder
  or quarantine store as the transcript, as one markdown table with the columns above, in that
  order, then a line `Rows: <n>`.

What `says nothing` requires:

- It is a claim of absence, so it gets a positive control: search the same source by the same means
  for a term known to be there, and write that search and what it found into the cell after the
  reader's own. Without one, "says nothing" may only mean "not searched". (TRB,
  `## What "says nothing" requires`)

What is returned to the caller:

- The reading's path, its number of rows, and the timestamp of each row holding a `contradicts`
  cell. Not the reading itself, and not the searches. (TRB, `## Return to the caller`)

What the reader must not do (TRB, `## Do NOT`):

- Do NOT load or invoke any `keel-*` skill: it is reading a transcript for a session that is
  running the workflow.
- Do not edit, create or delete anything; read-only. The exceptions are the reading's path and a
  scratch file in the scratch folder `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`,
  which is on this machine only, never under a project's `progress\` folder.
- Do not write to `%USERPROFILE%\.keel\`, except in those two places, or run `keel-state.ps1`.
- The dispatching session compares the project folder, every repo it uses and the top level of the
  phase folder before and after the run, and a file written there, other than the reading, can be
  recorded against the reader by name.
- Do not propose changes to the plan, rank the items or say which matter: the session puts each one
  to the operator.
- Do not write a speaker's name anywhere but the reading's Speaker column, the return included.
- Do not treat a ticket as the truth about the plan: report what it says, as for any other source.
- Do not include identifying personal information in the return if the project has quarantine on:
  describe without reproducing. In such a project the transcript and the reading are in the
  quarantine store, every control uses synthetic values, never a real identifier, account number,
  address or name, and no real identifying value is written anywhere outside the quarantine, any
  scratch file included.

## Question 11

What the brief is:

- The helper reads the brief file itself; its caller's message gives the value of each `{{...}}`
  under the label that stands before it. (VRB, before the first heading, the comment opening
  "VERIFIER BRIEF TEMPLATE. The helper reads this file itself")
- The verifier independently verifies one phase of work. It did not do the work and has no stake
  in it passing. Its job is to find out whether each check actually holds, not to confirm that it
  does. (VRB, before the first heading, "You are independently verifying one phase of work")

Every slot the brief holds:

- `Phase:` the phase id and its short name. (VRB, `## What was supposed to happen`)
- `Actor:` `agent / self / external`, and who actually performed the work. (VRB,
  `## What was supposed to happen`)
- `Claimed:` one or two sentences: what the working session says it changed or achieved. (VRB,
  `## What was supposed to happen`)
- `Phase directory:` `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>`, or, in a project whose
  `keel.json` says `"progress": "repo"`, `<project folder>\progress\phases\W<n>.<p>\artifacts`,
  which is committed; any scratch of the verifier's goes in the scratch folder
  `%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\`, never under `progress\`. (VRB,
  `## Where the evidence is`)
- `Project folder:` the absolute path to the project folder. (VRB, `## Where the evidence is`)
- `Changed:` the patch files, or the act-log and what it points at; files named by symbol, heading
  or unique string, never by line number. (VRB, `## Where the evidence is`)
- Each check: its id (`W<n>.<p>-C<n>`), the assertion and the observable that decides it, `Run by:`
  `agent / human`, and the command or what artifact to inspect. Each is quoted from the spec or the
  approved plan, not reworded. (VRB, `## The checks`)
- `Control already run by the session that wrote this brief:` the control and its ACTUAL output, or
  `none suggested`, or the control plus the word `UNMEASURED` if it was proposed but never run.
  (VRB, `## Absence claims need a positive control`)
- `What that control prints when the instrument is BROKEN:` the output the same command gives when
  the thing it looks for is absent, or when the pattern is wrong, or `not established`; a control
  whose broken-case output is not stated has not been shown to discriminate. (VRB,
  `## Absence claims need a positive control`)
- `Where that control was run:` the folder, its commit, and working copy or worktree; if the
  verifier runs it somewhere else and it prints something different, it says where it ran it before
  calling the instrument broken. (VRB, `## Absence claims need a positive control`)
- What a previous round confirmed: REQUIRED, filled on every brief: every quantity and quotation a
  previous round of this phase confirmed, each with the command that produced it, or `first round,
  nothing carried forward` where there is none. (VRB,
  `## What a previous round already confirmed`)
- What a repair has touched: the parts of the deliverable a repair has touched since the previous
  round, or `no repair since the previous round`. Repair-induced regression belongs to no check
  row, which is why it is named there. (VRB, `## What a previous round already confirmed`)
- The report's path: `<phase dir>/verify-report.md`. (VRB, `## Write your report`)

What the verifier does with something a previous round confirmed:

- It takes each figure again itself, from the thing it describes: a number that arrives in that
  slot has not been checked by anyone but the session asking for the check. (VRB,
  `## What a previous round already confirmed`)
- If the section reached it MISSING rather than empty, it says so in its report: an omitted slot
  and one that says nothing was carried are different facts, and the verifier is the only reader
  who can tell them apart. (VRB, `## What a previous round already confirmed`)

A check that cannot fail, or that carries a SUPERSEDED line:

- Each check must be able to FAIL: if a check as written cannot fail, the verifier says so in its
  report. (VRB, `## The checks`)
- Where a check or control is given with a dated SUPERSEDED line and a replacement, it runs the
  replacement and re-takes the measurement the line cites: a line whose measurement does not hold
  is a `FAIL`. (VRB, `## The checks`)

How it checks, by actor (VRB, `## How to check, by actor`):

- Actor `agent`: re-run the checks itself; do not trust the working session's reported output;
  produce its own.
- Actor `self` or `external`: it cannot re-run the act, so it checks the evidence: does the cited
  artifact actually exist at the cited location; does it say what the check claims it says; is its
  date consistent with the claim; is the reference number / hash / sender real and readable.
- Evidence it cannot inspect makes the check `INCONCLUSIVE`, never `PASS`. A statement that a third
  party confirmed something is not evidence; that party's report is.

Absence claims:

- If any check concludes something is not present, the verifier must run a second query proving
  its instrument would have found it had it been there, and show that output too. Without a
  control, a zero may only mean it did not search (charter P7). (VRB,
  `## Absence claims need a positive control`)

Every required line of the report (VRB, `## Write your report`):

- It is written to `<phase dir>/verify-report.md`, in exactly the given shape. The state wrapper
  parses it and will REFUSE a verdict if a check id has no row carrying `run-by:` anywhere in the
  file, or if the file has no positive control. A recap table repeating ids an earlier table
  already attributed is not refused, but every row is attributed anyway.
- The title line: `# Verify report - W<n>.<p>` (the source writes a long dash where the hyphen
  stands here).
- The line `Positive control: <the control you ran and its actual output>`. The control must be
  real content, and the results table below it does not count as the control: a bare `Positive
  control:` line sitting directly above the table is refused at exit 96; the control goes on the
  label line, or in prose underneath it.
- The results table, with the header `| Check | Result | run-by: | Evidence |` and one row per
  check: the check id; the result, `PASS`, `FAIL` or `INCONCLUSIVE`; `run-by: agent` (the sample
  `INCONCLUSIVE` row shows `run-by:` followed by a dash); and the evidence: for a `PASS`, the
  command and its ACTUAL output, trimmed but not paraphrased; for a `FAIL`, what was got instead
  and what was expected; for an `INCONCLUSIVE`, why it could not be run and what would make it
  runnable.
- `## Overall`, then `<PASS | FAIL | INCONCLUSIVE>`, a dash, and one sentence.
- `## Anything else I noticed`: only things the verifier can cite; silence there is a correct and
  expected outcome.
- The overall rule: `PASS` only if every check passed; one `FAIL` makes it `FAIL`; any
  `INCONCLUSIVE` with no `FAIL` makes it `INCONCLUSIVE`.
- A defect that can be cited but falls outside the check rows may make the overall verdict `FAIL`
  on its own, and the report says which check row it belongs to, or that none does. The rows are
  the plan's guess at what could go wrong, not the boundary of what may be reported. It goes under
  `Anything else I noticed`, cited, and decides the verdict.
- Where the deliverable includes text to be published outside the project (a ticket, a card, a
  message, a signal's text, a pull request), the verifier reads it for two things whether or not a
  check row asks: a line that names a person, or credits a decision, wish, proposal, agreement or
  statement to anyone, by name or by a role; and a line written with no source behind it that is
  missing from the `Proposed lines:` list kept beside the draft. Each is reported under `Anything
  else I noticed`, quoting the line; either may decide the verdict.
- In a project that shares its progress, the report is committed with the project and may be read
  by anyone the project is shared with: every path is written from `%USERPROFILE%` or from the
  project folder, never from a user folder, and no machine is named.
- Where a check as written cannot fail, and where the previous-round slot arrived missing, the
  report says so. (VRB, `## The checks`; `## What a previous round already confirmed`)

What is returned to the caller:

- The report file path, the overall verdict, and the failing rows. Not the whole investigation.
  (VRB, `## Return to the caller`)

What the verifier must not do (VRB, `## Do NOT`):

- Do NOT load or invoke any `keel-*` skill.
- Do not fix anything: the verifier verifies, someone else repairs.
- Do not write anywhere except the report file and the scratch folder named under "Where the
  evidence is".
- The dispatching session compares the project folder, every repo it uses and the top level of the
  phase folder before and after the run, and a file written there, other than the report, can be
  recorded against the verifier by name.
- Do not run a `keel-state.ps1` verb that writes; the dispatching session records the verdict.
  These forms write nothing and may be run to re-take a figure: `status` with no arguments, `tree`,
  `order` with no arguments, `signals` and `goal-coverage`. Not `status -Phase` or `status -Json`,
  which print the working session's own notes.
- Do not mark a check `PASS` on reasoning: a check passes on an observation.
- Do not pad the report to look thorough: a short report where everything passed is the expected
  outcome (charter P16).
- Do not soften a `FAIL`: the verifier is the only independent look the change gets.
- If the project has quarantine on, every control uses synthetic values, never a real identifier,
  account number, address or name, and no real identifying value is written anywhere outside the
  quarantine, the report and any scratch file included. This overrides the instruction to show a
  command's actual output: where that output would carry such a value, report the command and the
  count, and describe the match without reproducing it.
