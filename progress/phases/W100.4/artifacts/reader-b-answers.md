# Reader B - answers

Each item ends with where it was read: the file, named from its skill's folder, and the heading it
stands under, quoted as written. Some headings hold a long dash; it is kept there only because a
heading is quoted as written. `before the first heading` covers a `description:` line and a
template's opening comment.

No file beyond the ones listed for a part was opened. Where a listed file points at a further file
for an occasion, the item says so and says the further file was not read.

## Part 1 - a session decomposing an epic

### About `keel-plan-epic/SKILL.md`

#### 1. How is an epic decomposed across sessions?

How the skill is reached:

1. The skill is the epic level: it decomposes work too large for one workstream into several.
   (`keel-plan-epic/SKILL.md`, before the first heading)
2. It is dispatched by `keel-orchestrator` only and is never a session entry point.
   (`keel-plan-epic/SKILL.md`, before the first heading)
3. It is used when an ask spans independently deliverable areas, each a reasonable workstream alone;
   the examples given are "reconstruct five years of books", "ship a self-custody wallet" and
   "migrate off X". (`keel-plan-epic/SKILL.md`, before the first heading)
4. A stage skill (`keel-plan-*`, `keel-run-phase`, `keel-close-workstream`) is never an entry point;
   `using-keel` is the always-first entry point and it dispatches `keel-orchestrator`.
   (`using-keel/SKILL.md`, before the first heading; and "Step 2 — read `keel.json` before anything else")
5. A stage skill is reached only through `keel-orchestrator`, even when the user's words match one
   exactly (charter P1). (`using-keel/SKILL.md`, "Must not")
6. `keel-orchestrator` is the only skill that dispatches stages; `keel-plan-epic` is named among the
   skills that are never session entry points. (`keel-orchestrator/SKILL.md`, before the first heading)
7. An ask that `status` does not name is sized (a project, an epic, a workstream or a phase) by
   `references/new-work.md`, which says which skill runs. That file is not in this part's list and
   was not read in this part, so how an ask is judged to be an epic there is not answered by this
   part's files beyond items 12 to 15 below.
   (`keel-orchestrator/SKILL.md`, "Step 0.4 — what SIZE of thing is this?")
8. When `status` prints `next: W5.0  [plan]  (...)`, it is a planning phase: `keel-run-phase` is
   dispatched for it, with `keel-plan-epic` as the procedure its gates follow in a planning
   workstream that decomposes an epic, and its kind's fixed checks as its checks.
   (`keel-orchestrator/SKILL.md`, "Step 0 — resume or start")
9. A row ending in `plan` or `re-plan` is a planning phase: the same eight gates, with its kind's
   fixed checks. (`keel-orchestrator/SKILL.md`, "Step 0 — resume or start")
10. In `tree`, `kind:plan` and `[workstream, planning]` mark a planning phase or workstream.
    (`keel-orchestrator/SKILL.md`, "Step 0 — resume or start")
11. Before planning or running anything, `keel-project-context` is dispatched as the mandatory,
    read-only grounding step; it is skipped only for a resume where `status` already tells
    everything needed. (`keel-orchestrator/SKILL.md`, "Step 0.6 — ground in what the project already knows")

What an epic is, and whether the work is one:

12. An epic is a container, and containers nest as deep as the project needs (charter P17): project,
    then epic (a decomposition record plus a manifest), an epic may contain epics at any depth, then
    workstream (a spec plus phases, independently deliverable), then phase (one sitting, eight
    gates). (`keel-plan-epic/SKILL.md`, "Plan an epic")
13. Every epic must state in one line what it groups, not what it is called; an epic whose "groups"
    line restates its title is refused by the wrapper with exit 93.
    (`keel-plan-epic/SKILL.md`, "Plan an epic")
14. It is an epic when the work contains independently deliverable areas: pieces that could be
    finished on different days, in a different order, each a reasonable workstream on its own.
    (`keel-plan-epic/SKILL.md`, "Is this actually an epic?")
15. It is not an epic when it is one thing with many steps; a twelve-phase workstream is fine, and
    splitting it because the number is large adds a rung carrying no information. The test is not
    size but "would a reasonable person plan these separately?".
    (`keel-plan-epic/SKILL.md`, "Is this actually an epic?")

Session 1:

16. Session 1 is inventory, not decomposition: something nobody has enumerated cannot be decomposed.
    (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
17. Ground before decomposing and measure rather than recall (charter P7): read the project's
    `CHARTER.md` under *What is already true*, then go and look at the folder, the statements, the
    repos, whatever the project is made of.
    (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
18. The inventory is written into the epic document as a ledger of areas, every one marked
    `NOT-DECOMPOSED`. (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
19. That list, complete and unsplit, is a legitimate end to session 1; it is the most valuable
    artifact of the epic, and an area missing from it silently never gets built.
    (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
20. Say what was not enumerated: an inventory whose gaps are unstated reads as complete.
    (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
21. An inventory read twice by one vocabulary has been read once; the rule pointed at is "A control
    varies the one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`, whose
    third sentence governs a claim that a set is complete.
    (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
22. That third rule: where the claim is that a set is complete, the two readings must differ in
    population as well as in pattern; a file filter, a directory, a glob, an extension or a shared
    vocabulary is one instrument wearing two names.
    (`keel-orchestrator/SKILL.md`, "A control varies the one thing that could make the claim wrong")
23. The fourth rule there: an enumeration must be list-independent, derived from the structure of
    the source (its headings, its own vocabulary, the tree itself), with a name list only as a
    corroborating wider net.
    (`keel-orchestrator/SKILL.md`, "A control varies the one thing that could make the claim wrong")
24. List the work already open in the project too: run `tree` and name the workstreams still open,
    those serving the same goals first. (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
25. In a project that shares its progress, say whose those open workstreams are, by the `owner:` on
    their unfinished phases. (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
26. Ask the operator whether any area needs one of them delivered first, and record the answer as
    that area's blocked by. (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")

Resuming in later sessions:

27. Planning an epic spans sessions: the skill writes `plan/epics/E<n>_name.md` with a decomposition
    ledger, so a later session sees which areas are still `NOT-DECOMPOSED` and resumes there.
    (`keel-plan-epic/SKILL.md`, before the first heading)
28. Each area carries exactly one status token, greppable on purpose: `NOT-DECOMPOSED`, `W<n>`,
    `E<n>` or `EXCLUDED`. (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
29. In a project that has placed its workstreams, the resume mechanism is `status`: each
    decomposition session is a phase of the epic's planning workstream, each registered area is a
    workstream in the order, and the next session is named there.
    (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
30. There the ledger stays the record of the reasoning and of every area's status token, and is kept
    accurate. (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
31. In a project with no order, a later session reads the ledger and continues from the first
    `NOT-DECOMPOSED` row. (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
32. The template says the same: the ledger in section 4 is the load-bearing part and the resume
    point; a later session continues from the first `NOT-DECOMPOSED` row, and in a project that has
    placed its workstreams `status` names the next session instead.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading; and "4. Decomposition ledger")
33. The session log records what each planning session covered and why it stopped where it did,
    which is what makes an epic resumable across months.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "8. Session log")
34. Under the ledger a line says how many of the areas are decomposed, what the next session should
    pick up and why this one stopped here.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
35. Where a planning workstream decomposes an epic and there is no next phase, while the ledger holds
    a `NOT-DECOMPOSED` area the operator means to take on, the next session is registered
    (`add-phase -Kind plan`, its brief pointing at the epic document) so that `status` names it.
    (`keel-run-phase/SKILL.md`, "Write the next phase's prompt — this is where later prompts come from")
36. A planning workstream has no spec: the line naming the delivery record's path goes under its epic
    document's ledger amendments, or, at the project root, nowhere.
    (`keel-run-phase/SKILL.md`, "Write the next phase's prompt — this is where later prompts come from")

Each decomposition session, area by area:

37. For each area taken on this session: state what "done" means for it, in one or two sentences,
    falsifiable. (`keel-plan-epic/SKILL.md`, "Decomposing an area")
38. Name which goals it serves: at least one, and say so when it serves two; that linkage is what
    makes coverage a query (charter P22). (`keel-plan-epic/SKILL.md`, "Decomposing an area")
39. Say whether it can finish independently, and what it is blocked by: an area or open workstream it
    cannot start without. That becomes a declared need on the workstream at registration
    (`add-workstream -Needs`), or on a phase when only one of its phases needs it.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
40. Allocate the number: highest on disk + 1, measured; numbers get skipped, so "count + 1" is wrong.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
41. Register it and place it at the planning phase's enact step, once the operator has approved the
    rows at its human gate, which is the one confirmation.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
42. Command: `keel-state.ps1 add-epic -Id E<n> -Title "<title>" -Parent <E<n>|root> -Groups "<what it groups>" [-Goals G1,G2]`.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
43. Command: `keel-state.ps1 add-workstream -Id W<n> -Title "<title>" -Parent E<n> -Goals G1[,G2] [-Needs <ids>]`.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
44. Command: `keel-state.ps1 order -Id W<n> -After <id>`.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
45. `-Goals` is mandatory on a delivery workstream (exit 98); a planning workstream declares none
    (charter P22). An epic may carry goals too, but coverage reads workstreams.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
46. In a project that shares its progress through its repo (`"progress": "repo"` in `keel.json`), a
    "Decided by the operator" label in the ledger or a Decision row names which person answered, by
    the display name and person id from `progress/people/<id>.json`.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
47. In such a project, once the operator approves what was registered, commit and push it at once,
    the ledger and the new nodes under `progress/`, and report both without a preview: an epic or
    workstream number is taken by whoever pushes it first, and one taken twice is a git conflict at
    the second pull. The wrapper never pushes; this step does.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
48. Then stop. Do not plan the area's phases: `keel-plan-workstream` writes the spec and the one
    prompt when that workstream is picked up, against the world as it is then.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
49. For a plan phase the enact act is registering the approved rows in the state: answer
    `-Reversible partial -Observable yes` and record `DONE`, not `N/A`.
    (`keel-run-phase/SKILL.md`, "Gate 7 — enact")
50. In an ordered project the direction through the orchestrator is: `add-workstream` (creates
    `W<n>.0`) plus `order`, then `keel-run-phase` for `W<n>.0`, with rows registered at its enact
    step and the next phase's prompt at its record gate.
    (`keel-orchestrator/SKILL.md`, "Step 3 — the pipeline")
51. A plan phase has no spec until its own implement step writes one: where `keel-run-phase` or a
    template it uses reads the spec for such a phase, the fixed checks for its kind and the source
    its brief names are read instead, and given to the plan reviewer and the verifier as the checks.
    (`keel-run-phase/SKILL.md`, "Before anything: what kind of phase is this?")
52. A kind `plan` phase of a planning workstream copies
    `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md` into its `plan.md` and its
    verifier brief, in place of the eight.
    (`keel-run-phase/SKILL.md`, "Before anything: what kind of phase is this?")
53. One phase is run, then the session hands back to `keel-orchestrator`; a second phase is not run.
    (`keel-run-phase/SKILL.md`, "Must not")

Order and dependencies:

54. Record both declared order (the sequence intended) and blocked by (a real dependency, where the
    second genuinely cannot start), because they are different.
    (`keel-plan-epic/SKILL.md`, "Order and dependencies")
55. "Everything needs the bank statements" is a dependency; "Do 2021 before 2022" is a preference.
    A preference marked as a dependency freezes a sequence that could have flexed; a dependency
    marked as a preference produces a workstream that cannot start when its turn comes.
    (`keel-plan-epic/SKILL.md`, "Order and dependencies")
56. Order and blocked-by go into the state when an area is registered: `add-workstream`, then
    `order -Id W<n> -After <id>`, with `-Needs` for what it is blocked by.
    (`keel-plan-epic/SKILL.md`, "Order and dependencies")
57. The ledger keeps the reasoning for the order and the dependencies; the sequence itself is the
    state's, and `keel-state.ps1 order` prints it. A ledger that also lists the order says it is a
    copy of `order`'s output on a date. (`keel-plan-epic/SKILL.md`, "Order and dependencies")

Ending each session:

58. Before stopping, run `keel-state.ps1 goal-coverage` and `keel-state.ps1 tree` (detail under
    question 2). (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
59. The ledger stales the document index, so it is rebuilt in the same commit; the order and staging
    rule are in `keel-orchestrator`'s "Ending a session" section and the command is under
    "Rebuilding the index" in `keel-project-context`.
    (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
60. A session that ends while work remains writes a handoff through the wrapper before it hands back
    (`keel-state.ps1 handoff -Next "..." -Detail "..."`), when `status` would not print a `brief:`
    line; a next item that is a phase with a prompt needs none, a phase with no prompt (a planning
    phase registered without one is named) needs one, `close W<n>` owes none, and nothing named
    needs one. (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back")
61. The one order at every boundary: write, repair (line endings, decided by counting bytes),
    rebuild, commit together. (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back")

#### 2. What is recorded for each area, and what is checked before stopping?

Recorded for each area:

1. Exactly one status token. (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
2. `NOT-DECOMPOSED`: identified, not yet turned into a workstream.
   (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
3. `W<n>`: decomposed, that workstream owns it.
   (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
4. `E<n>`: grew into a sub-epic of its own.
   (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
5. `EXCLUDED`: deliberately out of scope, with the reason and who decided it beside it; an exclusion
   the operator could want back is put to them first.
   (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
6. In session 1 every area is recorded as `NOT-DECOMPOSED`.
   (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
7. What "done" means for the area, one or two sentences, falsifiable.
   (`keel-plan-epic/SKILL.md`, "Decomposing an area")
8. Which goals it serves, at least one, saying so when two.
   (`keel-plan-epic/SKILL.md`, "Decomposing an area")
9. Whether it can finish independently. (`keel-plan-epic/SKILL.md`, "Decomposing an area")
10. What it is blocked by: an area or open workstream it cannot start without, which becomes a
    declared need (`add-workstream -Needs`, or on a phase when only one phase needs it).
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
11. The operator's answer on whether the area needs an open workstream delivered first, recorded as
    its blocked by. (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
12. Its number, highest on disk + 1, measured. (`keel-plan-epic/SKILL.md`, "Decomposing an area")
13. Its registration in the state: `add-epic` (with `-Id`, `-Title`, `-Parent`, `-Groups`, optional
    `-Goals`) or `add-workstream` (with `-Id`, `-Title`, `-Parent`, `-Goals`, optional `-Needs`).
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
14. Its place in the order: `order -Id W<n> -After <id>`.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area"; and "Order and dependencies")
15. Both declared order and blocked by are recorded, as different things; the reasoning for each is
    kept in the ledger and the sequence in the state.
    (`keel-plan-epic/SKILL.md`, "Order and dependencies")
16. If the ledger also lists the order, it says it is a copy of `order`'s output on a date.
    (`keel-plan-epic/SKILL.md`, "Order and dependencies")
17. In a shared-progress project, a "Decided by the operator" label in the ledger names which person
    answered, by display name and person id. (`keel-plan-epic/SKILL.md`, "Decomposing an area")
18. The ledger row's columns: Area, Status, Goals, Blocked by, Notes; one row per area.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
19. For an `EXCLUDED` row the Notes hold why it is out, where it went instead, and who decided it.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
20. For an area with a number, a manifest row: Order, Workstream, Goals, Finishes independently?,
    Blocked by, Mostly which actor?. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "5. Workstream manifest")
21. A delivered workstream's ledger row is not rewritten; the amendment is appended, as with a spec
    Decision. (`keel-plan-epic/SKILL.md`, "Must not")
22. An area is not marked decomposed without a number. (`keel-plan-epic/SKILL.md`, "Must not")

Checked before stopping:

23. Run `keel-state.ps1 goal-coverage`. (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
24. Run `keel-state.ps1 tree`. (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
25. `goal-coverage` is the one that matters: a goal still reporting `UNCLAIMED` after a decomposition
    session is either an area missed or a goal that belongs to a different epic, and the session
    says which. (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
26. A goal genuinely not addressed yet is declared, not left silent:
    `keel-state.ps1 set-goal-status -Id G<n> -Status UNADDRESSED -Detail "<why nothing claims it yet>"`.
    (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
27. The reason is required; leaving it `UNCLAIMED` puts a warning on every future session that
    nobody can clear. (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
28. The ledger stales the document index: `plan/epics/` is inside a root `keel-index.ps1` scans, so
    `reference/INDEX.md` is wrong until rebuilt, in the same commit; in a project whose commit gate
    checks the index, the commit is refused until then.
    (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
29. The order and staging rule are followed from `keel-orchestrator`'s "Ending a session" section;
    the rebuild command is under "Rebuilding the index" in `keel-project-context`.
    (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
30. The rebuild command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1" -Write`,
    run from the project folder; the path is never built by hand from another skill's location.
    (`keel-project-context/SKILL.md`, "Rebuilding the index")
31. The index check without `-Write` exits 0 when `reference/INDEX.md` matches disk, 1 when stale or
    missing (rebuild with `-Write`), 91 when no project is here.
    (`keel-project-context/SKILL.md`, "Tier 1 — the index, verified before use")
32. In every git project the ledger and the rebuilt index are committed locally once the operator
    approves them, and the commit reported; a project that shares its progress also pushes it.
    (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
33. How that commit is made: stage by path only the files this session wrote, never `git add -A`,
    `git add .` or `git add -u`; never `--no-verify`; never amend or rewrite; report each commit by
    short hash, subject and files; an epic ledger is named among the approved writes.
    (`keel-orchestrator/SKILL.md`, "Whether to ask, or to act and report — reversibility decides")
34. Stage the rebuilt `reference/INDEX.md` in the same commit: the checker reads the working tree,
    never the git index. (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back")
35. The phase's fixed checks, which the verifier checks: C1 every area has a done-means, goals and a
    blocked-by; C2 every goal is claimed or declared UNADDRESSED; C3 every registered area has an
    order and its needs; C4 the ledger and the state agree both ways.
    (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, "Fixed checks - W{{N}}.{{p}}, a planning workstream's phase")
36. The ledger is not left stale: it is the record of the reasoning and of every area's status
    token, and in a project with no order the only record of what is left.
    (`keel-plan-epic/SKILL.md`, "Must not")
37. At the record gate, `tree` and `goal-coverage` are both run and reconciled, and a disagreement
    between the stored label and the computed linkage is surfaced with both readings, not resolved.
    (`keel-run-phase/SKILL.md`, "Then render the whole shape")

#### 3. What does this skill refuse to do?

1. It plans no workstream's phases, which is `keel-plan-workstream`'s job.
   (`keel-plan-epic/SKILL.md`, before the first heading)
2. It never implements. (`keel-plan-epic/SKILL.md`, before the first heading)
3. It is never a session entry point. (`keel-plan-epic/SKILL.md`, before the first heading)
4. Plan any phases: that is `keel-plan-workstream`, later, per workstream.
   (`keel-plan-epic/SKILL.md`, "What this skill does not do")
5. Implement anything. (`keel-plan-epic/SKILL.md`, "What this skill does not do")
6. Create a tracker card per unstarted area: the epic document is the record, and cards for work
   nobody has started are noise on a board. (`keel-plan-epic/SKILL.md`, "What this skill does not do")
7. Estimate: if asked, it gives a workstream count and says what would change it; if a time or cost
   estimate is wanted anyway, it says that keel's design charter declines estimation and why (its
   practice table, row 6) and asks whether a rough one is wanted regardless.
   (`keel-plan-epic/SKILL.md`, "What this skill does not do")
8. Decompose before the inventory is grounded, or carry a figure from a document unmeasured.
   (`keel-plan-epic/SKILL.md`, "Must not")
9. Mark an area decomposed without a number. (`keel-plan-epic/SKILL.md`, "Must not")
10. Plan a child's phases here. (`keel-plan-epic/SKILL.md`, "Must not")
11. Write a `-Groups` line that restates the title; the wrapper refuses it.
    (`keel-plan-epic/SKILL.md`, "Must not")
12. The exit code of that refusal is 93. (`keel-plan-epic/SKILL.md`, "Plan an epic")
13. Nest deeper than the work is: each rung must earn its "groups" line; three deep with three real
    groupings is fine, three deep to look organised is not. (`keel-plan-epic/SKILL.md`, "Must not")
14. Leave the ledger stale. (`keel-plan-epic/SKILL.md`, "Must not")
15. Rewrite a delivered workstream's ledger row; the amendment is appended.
    (`keel-plan-epic/SKILL.md`, "Must not")
16. Split one thing with many steps into epics because the number is large.
    (`keel-plan-epic/SKILL.md`, "Is this actually an epic?")
17. Decompose in session 1: something nobody has enumerated cannot be decomposed.
    (`keel-plan-epic/SKILL.md`, "Session 1 — inventory, not decomposition")
18. Go on after registering an area: "Then stop. Do not plan its phases".
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
19. Register a delivery workstream without `-Goals`: the wrapper exits 98.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
20. Register before the operator has approved the rows at the planning phase's human gate.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
21. Write an exclusion the operator could want back without putting it to them first.
    (`keel-plan-epic/SKILL.md`, "The ledger is the resume mechanism")
22. Leave an unaddressed goal silent as `UNCLAIMED` instead of declaring it.
    (`keel-plan-epic/SKILL.md`, "Checking your work before you stop")
23. Mark a preference as a dependency, or a dependency as a preference.
    (`keel-plan-epic/SKILL.md`, "Order and dependencies")
24. The wrapper never pushes; in a shared-progress project the push is this skill's own step.
    (`keel-plan-epic/SKILL.md`, "Decomposing an area")
25. The epic document it writes is not a spec: it carries no phases and no checks, and its manifest
    lists no phases. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading; and "5. Workstream manifest")

### About `keel-plan-epic/templates/EPIC_TEMPLATE.md`

#### 1. What does an epic document hold?

1. It is filled and written to `<project>/plan/epics/E{{N}}_name.md`.
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading)
2. An epic is a decomposition record and a manifest; it is not a spec and carries no phases and no
   checks, which belong to the child workstreams.
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading)
3. The ledger in section 4 is the load-bearing part; a later planning session resumes from it.
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading)
4. The tokens are kept exact: `NOT-DECOMPOSED` / `W<n>` / `E<n>` / `EXCLUDED`.
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading)
5. The template's comments are deleted as it is filled.
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, before the first heading)
6. A title line, `# E{{N}} — {{Title}}`, with slots `{{N}}` and `{{Title}}`.
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "E{{N}} — {{Title}}")
7. A status line: `Status: PLANNING — {{x}} of {{y}} areas decomposed.`, with `Created:` and
   `Last updated:` dates (`{{YYYY-MM-DD}}`).
   (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "E{{N}} — {{Title}}")
8. `Groups:` one line saying what the epic groups, not its title restated; the wrapper refuses a
   groups line equal to the title. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "E{{N}} — {{Title}}")
9. `Parent:` `E<n>`, or "project root". (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "E{{N}} — {{Title}}")
10. `Goals served:` such as G1, G2. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "E{{N}} — {{Title}}")
11. `Source:` the conversation, tracker card or charter section that started it.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "E{{N}} — {{Title}}")
12. Section 1, what "done" means for the epic: concrete and falsifiable, naming what is explicitly
    not part of done, so a reader gets the shape in one paragraph.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "1. What "done" means for this epic")
13. Section 2, the scope boundary: what the epic does not include, argued; excluded work is pointed
    at a workstream, a later epic, or "not doing".
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "2. Scope boundary")
14. An exclusion the operator could plausibly want is put to them before it is written there, and
    says who decided it. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "2. Scope boundary")
15. Section 3, the inventory of what exists that the epic must account for: measured, with the date
    and the source; for anything phrased as "all X", go and look, do not recall.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "3. Inventory — what exists that this must account for")
16. Its two labels: `Measured {{YYYY-MM-DD}}, by {{how}}:` and `Not enumerated:`; what was not
    enumerated is stated (charter P7).
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "3. Inventory — what exists that this must account for")
17. Section 4, the decomposition ledger, the resume point: one row per area and exactly one status
    token per row. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
18. The four tokens as the template defines them: `NOT-DECOMPOSED` identified, not yet a workstream;
    `W<n>` decomposed, that workstream owns it; `E<n>` grew into a sub-epic; `EXCLUDED` deliberately
    out, reason and who decided it in Notes, asked first if they could want it.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
19. The ledger's columns: Area, Status, Goals, Blocked by, Notes, with three example rows (a `W{{n}}`
    row, a `NOT-DECOMPOSED` row blocked by another area, an `EXCLUDED` row whose Notes say why it is
    out, where it went instead and who decided it).
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
20. A closing line: `Decomposed {{x}} of {{y}}.` and what the next session should pick up, and why
    this one stopped here. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
21. A later session continues from the first `NOT-DECOMPOSED` row; in a project that has placed its
    workstreams, `status` names the next session instead and the table keeps the reasoning and each
    area's token. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "4. Decomposition ledger")
22. Section 5, the workstream manifest: only rows that have a number.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "5. Workstream manifest")
23. Its columns: Order, Workstream, Goals, Finishes independently?, Blocked by, Mostly which actor?.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "5. Workstream manifest")
24. Declared order is the sequence intended, and in a project that has placed its workstreams the
    column is a dated copy of `keel-state.ps1 order`'s output; "blocked by" is a real dependency,
    and the two are not conflated. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "5. Workstream manifest")
25. Phases are not listed there: they are planned per workstream, when it is picked up, against the
    world as it is then. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "5. Workstream manifest")
26. The actor column is a planning hint, not a contract (the actor is declared per phase); an epic
    whose workstreams are mostly `external` will spend most of its life waiting, so the
    long-turnaround ones are started first.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "5. Workstream manifest")
27. Section 6, decisions: `E1..En`, epic-level only, decisions that bind several workstreams; a
    decision inside one workstream belongs in that workstream's spec.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "6. Decisions")
28. Amendments are appended as dated rows, never edits.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "6. Decisions")
29. Each Reasoning cell opens with one of two labels: "Decided by the operator" (chosen on this
    specific point, in their own words or by approving text put to them on that point; say which,
    and date it) or "Proposed by the planning session" (approved with the epic as a whole).
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "6. Decisions")
30. A row that would rule out an option they could plausibly want is put to them before it is
    written; rows written before the label existed stay valid.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "6. Decisions")
31. The decisions table's columns: ID, Date, Decision, Reasoning (why, including what was rejected).
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "6. Decisions")
32. Section 7, open questions: struck through and dated as answered, rather than deleted.
    (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "7. Open questions")
33. Section 8, the session log: what each planning session covered and why it stopped where it did;
    columns Date, Covered, Left open; the example first row is an inventory of `{{n}}` areas with
    nothing decomposed yet. (`keel-plan-epic/templates/EPIC_TEMPLATE.md`, "8. Session log")
34. For a planning workstream, which has no spec, the line naming a delivery record's path goes
    under the epic document's ledger amendments.
    (`keel-run-phase/SKILL.md`, "Write the next phase's prompt — this is where later prompts come from")
35. The planning workstream's epic document is its record.
    (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)

### About `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`

#### 1. What are the fixed checks of a planning workstream's phase?

1. `W{{N}}.{{p}}-C1`: every area has a done-means, goals and a blocked-by.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, "Fixed checks - W{{N}}.{{p}}, a planning workstream's phase")
2. `W{{N}}.{{p}}-C2`: every goal is claimed or declared UNADDRESSED.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, "Fixed checks - W{{N}}.{{p}}, a planning workstream's phase")
3. `W{{N}}.{{p}}-C3`: every registered area has an order and its needs.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, "Fixed checks - W{{N}}.{{p}}, a planning workstream's phase")
4. `W{{N}}.{{p}}-C4`: the ledger and the state agree both ways.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, "Fixed checks - W{{N}}.{{p}}, a planning workstream's phase")
5. They are the checks of a phase of a planning workstream that decomposes an epic: kind plan, with
   `keel-plan-epic` as the procedure its gates follow.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)
6. A planning workstream has no spec; its epic document is its record.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)
7. There are four, in place of the eight of kind plan.
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)
8. Nobody writes them: `keel-run-phase` copies them into the phase's `plan.md` and into its verifier
   brief. (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)
9. They are drawn from `keel-plan-epic`'s "Decomposing an area" steps and from the two commands its
   "Checking your work before you stop" section runs (`goal-coverage`, `tree`).
   (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)
10. Slots: fill `{{N}}` and `{{p}}`, keep the wording, and delete the comments.
    (`keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`, before the first heading)
11. `keel-run-phase` says the same: a kind `plan` phase of a planning workstream copies this
    template into its `plan.md` and its verifier brief, in place of the eight; a `deliver` phase
    copies none. (`keel-run-phase/SKILL.md`, "Before anything: what kind of phase is this?")
12. For such a phase the fixed checks are given to the plan reviewer and the verifier as the checks.
    (`keel-run-phase/SKILL.md`, "Before anything: what kind of phase is this?")
13. The orchestrator dispatches the phase with its kind's fixed checks as its checks.
    (`keel-orchestrator/SKILL.md`, "Step 0 — resume or start")
14. The verify report needs a row per check, matching `| W<n>.<p>-C<n> |` and carrying `run-by:`,
    and a `Positive control:` line (exit 96).
    (`keel-run-phase/SKILL.md`, "Gate 5 — verify")

## Part 2 - a session creating a new project

The files of this part were read after Part 1 above was written down. Nothing here is drawn from
`keel-run-phase` or the `keel-plan-epic` files, which are not in this part's list.

### About `keel-plan-project/SKILL.md`

#### 1. What does creating a project settle?

How the skill is reached:

1. The skill creates a new keel project: its folder, its `keel.json`, its `CHARTER.md` and its
   goals. (`keel-plan-project/SKILL.md`, before the first heading)
2. It is the only keel skill that runs outside a project folder, which it creates.
   (`keel-plan-project/SKILL.md`, before the first heading)
3. It is dispatched by `keel-orchestrator` only and is never a session entry point.
   (`keel-plan-project/SKILL.md`, before the first heading)
4. It is used when an ask has no project to belong to yet; the examples are "I want to sort out my
   tax returns" and "I need to handle the house sale".
   (`keel-plan-project/SKILL.md`, before the first heading)
5. It settles the three per-project choices (git, tracker, quarantine) and writes the goals all
   later work must claim. (`keel-plan-project/SKILL.md`, before the first heading)
6. A project is a folder with a `keel.json` at its root, and everything in it; the skill creates one
   and stops. (`keel-plan-project/SKILL.md`, "Plan a new project")
7. "Done" for the skill: a folder, a `keel.json`, a `CHARTER.md` with goals and a scope boundary,
   and registered goals in state; no decomposition.
   (`keel-plan-project/SKILL.md`, "Plan a new project")
8. `keel-state.ps1 resolve` exiting 91 means no project resolved from the working directory; it
   does not mean no project exists, because the walk goes up, never down. `references/no-project.md`
   is read before deciding anything. (`using-keel/SKILL.md`, "Step 1 — where am I?"; and "Step 3 — no project here")
9. On exit 91, run `keel-state.ps1 list` to ask keel what it knows.
   (`using-keel/references/no-project.md`, "Step 3 — no project here")
10. Where the user is starting something new and `list` shows nothing matching, `keel-orchestrator`
    is dispatched and routes to `keel-plan-project`, the one skill allowed to run outside a project
    folder because it creates the folder.
    (`using-keel/references/no-project.md`, "Step 3 — no project here")
11. Where the user means a project that already exists, say which folder it is and ask them to
    reopen the session there; do not silently drive it with `-Path` from the parent. If they
    explicitly want to continue from the parent, pass `-Path` on every wrapper call and say so once.
    (`using-keel/references/no-project.md`, "Step 3 — no project here")
12. Where the user is just asking a question or is in an unrelated directory: say where you are, say
    no project resolved, and ask; do not create a project to be helpful, since a project folder is a
    commitment and `keel.json` is written once.
    (`using-keel/references/no-project.md`, "Step 3 — no project here")
13. In the orchestrator, `status` exiting 91 means no project resolved, and sends the session to
    `references/new-work.md`. (`keel-orchestrator/SKILL.md`, "Step 0 — resume or start")
14. In the sizing table, an ask for which no project folder exists yet is the **project** level and
    routes to `keel-plan-project`; the test is what the ask contains, never how big it feels.
    (`keel-orchestrator/references/new-work.md`, "Step 0.4 — what SIZE of thing is this?")

Whether it is a new project at all:

15. Check first with `keel-state.ps1 list`; there are two failure modes in opposite directions.
    (`keel-plan-project/SKILL.md`, "Step 1 — is this actually a new project?")
16. If it already exists, this is work in that project: hand back to `keel-orchestrator` with the
    path and let it resolve normally. (`keel-plan-project/SKILL.md`, "Step 1 — is this actually a new project?")
17. If it is a piece of an existing project, it is not a project: a second project means a second
    `keel.json`, a second set of goals and a boundary to maintain. Recommend against it (charter
    P12) and put the choice to the operator with what a second project would cost and buy; the
    default is the recommendation, not the answer.
    (`keel-plan-project/SKILL.md`, "Step 1 — is this actually a new project?")
18. A project is warranted when it has its own goals: its own definition of done that the existing
    projects do not share. (`keel-plan-project/SKILL.md`, "Step 1 — is this actually a new project?")

The three choices:

19. The three choices are asked once, go into `keel.json`, and every later session reads them before
    anything else. (`keel-plan-project/SKILL.md`, "Step 2 — the three choices, asked once")
20. They are asked in plain text, with a recommendation, not as an open question, under "Asking the
    human — the question must be answerable without keel's vocabulary" in
    `keel-orchestrator/SKILL.md`. (`keel-plan-project/SKILL.md`, "Step 2 — the three choices, asked once")
21. `git`, whether the folder is a repo: choose git when the project produces code, documents or
    anything whose history matters, or the plan's own evolution should be auditable; choose no git
    when it is mostly errands and third-party correspondence, or the folder would only hold pointers
    to material elsewhere. (`keel-plan-project/SKILL.md`, "`git` — is this folder a repo?")
22. Recommend git: the self-improvement loop reads what changed, and without history it reads
    nothing. (`keel-plan-project/SKILL.md`, "`git` — is this folder a repo?")
23. `tracker` is one of `none`, `trello`, `jira`, `github`; the files are always the authority
    (charter P10) and a tracker is a projection, never read back as truth.
    (`keel-plan-project/SKILL.md`, "`tracker` — `none` / `trello` / `jira` / `github`")
24. `none` fits anything sensitive or a project small enough to hold in the plan tree, and is the
    safe default; `trello` fits at-a-glance status on a phone, with a flat model so deep trees
    flatten; `jira` fits genuinely many items, with a heavy field model; `github` fits when the
    project's repos are on GitHub and one place is wanted.
    (`keel-plan-project/SKILL.md`, "`tracker` — `none` / `trello` / `jira` / `github`")
25. Recommend `none` for a first project and add a tracker when one is wanted; an unused board is a
    second authority that rots. (`keel-plan-project/SKILL.md`, "`tracker` — `none` / `trello` / `jira` / `github`")
26. `quarantine`, whether the project carries sensitive material: financial documents, government
    identifiers, health information, keys, seed phrases, anything about a named third party.
    (`keel-plan-project/SKILL.md`, "`quarantine` — does this project carry sensitive material?")
27. If in doubt, yes. It creates `%USERPROFILE%\.keel\quarantine\<project>\`, outside every repo,
    and commits the project to redaction at extraction (charter P23).
    (`keel-plan-project/SKILL.md`, "`quarantine` — does this project carry sensitive material?")
28. The three choices are not guessed, quarantine least of all: a wrong `no` is unrecoverable and a
    wrong `yes` costs an unused directory. (`keel-plan-project/SKILL.md`, "Must not")
29. What each key then does in later sessions: `git` decides whether "commit" is even a step;
    `tracker` decides whether there is a projection to update; `quarantine` true means every
    document is treated as potentially identifying and redacted at extraction; `progress` set to
    `"repo"` means the project shares its progress under `progress/`.
    (`using-keel/SKILL.md`, "Step 2 — read `keel.json` before anything else")
30. `keel.json` (git, tracker, quarantine) is read every time by the grounding skill, and
    `quarantine: true` changes what may be repeated back.
    (`keel-project-context/SKILL.md`, "Tier 0 — always read, every time")

Sharing progress, which is not settled here:

31. A project starts with its progress on this machine, under `%USERPROFILE%\.keel\`. One that
    several people will work on can later move it into its own repo under `progress/` with
    `keel-state.ps1 share-progress`, run once by the person whose machine holds the state, then
    reviewed and committed; each other person runs `join` in their clone. It is written into
    `keel.json` as `"progress": "repo"`; absent means this machine.
    (`keel-plan-project/SKILL.md`, "Later, not now: sharing the project's progress")
32. It is not offered here and is not one of the three choices; it is mentioned only if the human
    says others will work on the project. It needs `git` on, and a project with `quarantine` on
    cannot share its progress (`share-progress` refuses), so a yes to quarantine is also a no to
    sharing, and the human hears that when both come up.
    (`keel-plan-project/SKILL.md`, "Later, not now: sharing the project's progress")

Where it goes, and creating it:

33. Where it goes is derived, then asked: if a project resolves from the working directory, its
    parent is the projects root and new projects are siblings of it, never nested; if nothing
    resolves, ask, do not guess and do not name a default. There is no configured root.
    (`keel-plan-project/SKILL.md`, "Step 3 — create it")
34. The exact folder path and the exact `keel.json` are previewed before writing (charter P6):
    creating a project is not inside any change set already approved, so the act-and-report
    carve-out does not reach it. (`keel-plan-project/SKILL.md`, "Step 3 — create it")
35. The folder is made first if it is not there: `New-Item -ItemType Directory -Path "<parent>\<slug>"`.
    `init-project` writes `keel.json` into a folder that already exists and refuses one that does
    not (exit 90). (`keel-plan-project/SKILL.md`, "Step 3 — create it")
36. Command: `keel-state.ps1 init-project -Path "<parent>\<slug>" -Title "<Title>" -Tracker <kind> [-NoGit] [-Quarantine]`.
    (`keel-plan-project/SKILL.md`, "Step 3 — create it")
37. The slug is the folder name, lowercase and hyphenated; it becomes the project's identity in
    state, in signals and in every record, chosen once and not renamed.
    (`keel-plan-project/SKILL.md`, "Step 3 — create it")
38. The wrapper refuses (exit 93) a folder that would nest inside an existing project: projects are
    siblings (charter P20). (`keel-plan-project/SKILL.md`, "Step 3 — create it")
39. The rest of the folder structure: `keel.json` (written by the wrapper), `CHARTER.md` (from
    `templates/PROJECT_CHARTER_TEMPLATE.md`), `plan\epics\` (decomposition ledgers),
    `plan\workstreams\` (specs), `plan\prompts\` (one per phase), `record\` (delivery records),
    `reference\` (slow project knowledge and the generated `INDEX.md`), `repos\` (only if the
    project produces code), `private\` (gitignored scratch, only if git is on).
    (`keel-plan-project/SKILL.md`, "Step 3 — create it")
40. If `git` is on: `git init`, and a `.gitignore` that excludes `private/`; the first commit is made
    later, at Step 6. (`keel-plan-project/SKILL.md`, "Step 3 — create it")

Repos and the index:

41. A project may span several repos, which need not live inside its folder; each is declared by a
    logical name, which becomes part of `changes-<name>.patch`, with its branch:
    `keel-state.ps1 add-repo -Name <name> -RepoPath <path> -Branch <branch> [-Detail "..."]`.
    (`keel-plan-project/SKILL.md`, "Step 3b — declare the repos, if there are any")
42. A relative path staying inside the folder means a repo the project creates and owns; an absolute
    path, or a relative one leaving the folder, means external: referenced, never moved.
    (`keel-plan-project/SKILL.md`, "Step 3b — declare the repos, if there are any")
43. Never move or copy an existing repo into the project folder to satisfy the layout; nothing is
    written to an external repo without a preview.
    (`keel-plan-project/SKILL.md`, "Step 3b — declare the repos, if there are any")
44. `keel-state.ps1 repos` reports, measured live, a branch mismatch, a detached HEAD, a missing path
    or a directory that is not a repo; a phase may only declare a registered repo (exit 94 on an
    unknown name). (`keel-plan-project/SKILL.md`, "Step 3b — declare the repos, if there are any")
45. Then the document index is built with the command under "Rebuilding the index" in
    `keel-project-context`, loading that skill first if needed; it indexes `CHARTER.md`, every plan
    and record document and everything under `reference/`, by heading; `repos/` and `private/` are
    excluded and the quarantine is never touched.
    (`keel-plan-project/SKILL.md`, "Step 3b — declare the repos, if there are any")
46. That command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1" -Write`,
    run from the project folder. (`keel-project-context/SKILL.md`, "Rebuilding the index")

Prohibitions that bear on creating:

47. Do not create a project to be helpful: a `keel.json` is written once and the slug is permanent;
    ambiguity defaults to asking. (`keel-plan-project/SKILL.md`, "Must not")
48. Do not put sensitive material in the project folder while deciding whether it is sensitive.
    (`keel-plan-project/SKILL.md`, "Must not")

#### 2. What goes into the charter and the state?

The charter:

1. `CHARTER.md` is filled from the template; three sections carry the weight.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
2. What done means: concrete and falsifiable ("Sort out my taxes" is not done-able; "all five
   outstanding returns filed and accepted, and a monthly routine that stops this recurring" is).
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
3. It is the operator's standard, so the charter says whose words it is in; when new work collides
   with it, the collision is put to them, and the work is not refused on its strength.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
4. The value statement, all three parts asked for by name and each written into the charter.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
5. Part one, who benefits and how, concretely: a named person or role and the difference it makes;
   not "users", and not "me, later".
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
6. Part two, how the benefit is recognised: what would be observably different if this worked,
   checkable without re-reading the plan.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
7. Part three, what would make abandoning this the right call: the abandonment condition.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
8. Two of the three are not accepted; "Nothing would make abandoning this right" is an answer and is
   written down with its reason.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes"; and "Must not")
9. Ask; do not draft it for them. The human answers the three questions once, at intake, and
   close-out reads them back after delivery. Keel researches and validates nothing here; whether to
   research the project's own subject is the operator's call, and a plan that would rule research
   out asks them first.
   (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
10. The scope boundary: what the project does not cover, argued; excluded work is pointed at another
    project or at "not doing", never left implied.
    (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
11. An exclusion the operator could plausibly want back is theirs to make: ask before writing it; a
    preference they want every workstream to respect is recorded once, in the charter's Decisions,
    labelled as theirs.
    (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
12. Each ask of the operator there follows "An earlier decision is a tradeoff to show, not a rule to
    enforce" in `keel-orchestrator/SKILL.md`.
    (`keel-plan-project/SKILL.md`, "Step 4 — the charter: what "done" means, why it is worth doing, and what it excludes")
13. The goals: each goal's row in `CHARTER.md` says what it means, and state holds the same wording.
    (`keel-plan-project/SKILL.md`, "Step 5 — goals")
14. Every Decision row written opens its Reasoning cell with "Decided by the operator" (on this
    specific point, in their own words or by approving text put to them on it; say which, and date
    it) or "Proposed by the planning session" (approved with the charter as a whole, which is all a
    blanket approval earns). (`keel-orchestrator/SKILL.md`, "An earlier decision is a tradeoff to show, not a rule to enforce")
15. A decision is amended by appending a dated row, never by editing one.
    (`keel-orchestrator/SKILL.md`, "An earlier decision is a tradeoff to show, not a rule to enforce")
16. The charter sections the grounding skill reads every time are those headed *What this is*, *What
    "done" means*, *Scope boundary* and *Goals*, cited by heading and not by number.
    (`keel-project-context/SKILL.md`, "Tier 0 — always read, every time")
17. The full list of what the charter document holds is under the template question below.

The state:

18. `keel.json`, written by the wrapper's `init-project`, with the title, the tracker kind, and
    `-NoGit` and `-Quarantine` where chosen. (`keel-plan-project/SKILL.md`, "Step 3 — create it")
19. The slug, as the project's identity in state, in signals and in every record.
    (`keel-plan-project/SKILL.md`, "Step 3 — create it")
20. Each declared repo, by logical name, path and branch (`add-repo`).
    (`keel-plan-project/SKILL.md`, "Step 3b — declare the repos, if there are any")
21. Each goal: `keel-state.ps1 add-goal -Id G1 -Text "<what is true when this is done>"`.
    (`keel-plan-project/SKILL.md`, "Step 5 — goals")
22. Goals are flat and cross-cutting (charter P22), not a level of the tree; any workstream can claim
    several. (`keel-plan-project/SKILL.md`, "Step 5 — goals")
23. Each goal is written as a state of the world, not an activity; a goal that reads like a task is
    a workstream that has not found its goal yet.
    (`keel-plan-project/SKILL.md`, "Step 5 — goals"; and "Must not")
24. Three to five goals is usually right: one means the project is a workstream, ten means the
    boundary in Step 4 is not doing its job. (`keel-plan-project/SKILL.md`, "Step 5 — goals")
25. Then `keel-state.ps1 goal-coverage` is run to check that coverage is askable; every goal reports
    `UNCLAIMED` at this point, which is correct. (`keel-plan-project/SKILL.md`, "Step 5 — goals")
26. A goal deliberately not being worked yet is declared:
    `keel-state.ps1 set-goal-status -Id G3 -Status UNADDRESSED -Detail "<why nothing claims it yet>"`.
    The reason is required (exit 95). (`keel-plan-project/SKILL.md`, "Step 5 — goals")
27. `-Status OPEN` puts it back when a workstream is ready to claim it; the wrapper refuses
    `UNADDRESSED` on a goal a workstream already points at; the status is not for a goal simply
    forgotten. (`keel-plan-project/SKILL.md`, "Step 5 — goals")
28. When a goal's wording changes later, both copies change in the same act: the row in `CHARTER.md`
    and `keel-state.ps1 revise-goal -Id G2 -Text "<the new wording>" -Detail "<the decision that reworded it>"`.
    (`keel-plan-project/SKILL.md`, "Step 5 — goals")
29. `revise-goal` keeps the wording it replaces on the goal, with the reason and the date, refuses
    without a reason (exit 95), and `tree` then marks the goal `(reworded <date>)`.
    (`keel-plan-project/SKILL.md`, "Step 5 — goals")
30. The first planning work, registered and placed at Step 6: a planning workstream
    (`add-workstream -Kind planning` with its first phase) or the first workstream
    (`add-workstream`, which creates its `W<n>.0`), each with a brief that points at `CHARTER.md`.
    (`keel-plan-project/SKILL.md`, "Step 6 — stop")
31. The state is written only through the wrapper `keel-state.ps1`, and the state file outranks the
    conversation. (`keel-orchestrator/SKILL.md`, before the first heading)
32. The charter carries no epics, workstreams or phases: those live in the plan tree and in state.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, before the first heading)
33. The charter's goals must match what is registered with `add-goal`; state is the authority for
    which are claimed, the charter for what they mean.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "5. Goals")

#### 3. How does the first session end?

1. The skill stops, and says plainly what exists and what does not; the example names the project
   created, its goals, value statement and scope boundary, that nothing is decomposed yet, and the
   planning workstream registered with its first phase, which `status` names.
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
2. A first session that ends here is complete work (charter P16).
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
3. It does not go on into decomposition while the context is warm: decomposition done in the same
   breath as goal-setting tends to reproduce the goals as epics, one for one.
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
4. Before handing back, the first planning work is registered, then, if `git` is on, the project's
   first commit is made. (`keel-plan-project/SKILL.md`, "Step 6 — stop")
5. With the operator's agreement on what comes first, it is registered and placed: a planning
   workstream to decompose the project (`add-workstream -Kind planning` with its first phase), or
   the first workstream (`add-workstream`, which creates its `W<n>.0`).
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
6. Each is given a brief that points at `CHARTER.md`, so that `status` names the next session.
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
7. A handoff is owed only if nothing is registered. (`keel-plan-project/SKILL.md`, "Step 6 — stop")
8. The operator is shown the charter and the goals as written and asked to approve both.
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
9. Once they have, the files this session wrote are staged by path: `keel.json`, `.gitignore`,
   `CHARTER.md`, the handoff if one was owed, `reference/INDEX.md`, and anything else this session
   put under `plan/` or `reference/`, with `private/` kept out by the `.gitignore`.
   (`keel-plan-project/SKILL.md`, "Step 6 — stop")
10. The commit is reported, under "Whether to ask, or to act and report — reversibility decides" in
    `keel-orchestrator/SKILL.md`. (`keel-plan-project/SKILL.md`, "Step 6 — stop")
11. Until they approve, nothing is committed, and the hand-back says so.
    (`keel-plan-project/SKILL.md`, "Step 6 — stop")
12. Must not: decompose; only the first planning work Step 6 names is registered, and none of it is
    planned here. (`keel-plan-project/SKILL.md`, "Must not")
13. Must not: commit before the operator has approved the charter and goals, or commit a file this
    session did not write. (`keel-plan-project/SKILL.md`, "Must not")
14. The skill does not decompose or plan a phase; decomposing is `keel-plan-epic`'s job, in a later
    session. (`keel-plan-project/SKILL.md`, before the first heading; and "Plan a new project")
15. The first commit is deferred from Step 3 to here: it is performed and reported, not previewed.
    (`keel-plan-project/SKILL.md`, "Step 3 — create it")
16. How the commit is made: stage by path only the files this session wrote, never `git add -A`,
    `git add .` or `git add -u`; a path that held uncommitted changes before the session wrote it is
    left uncommitted and named in the report; never `--no-verify`; never amend or rewrite; a commit
    the project's hook refuses is fixed at its cause and made again, or reported as not made; the
    message is a subject line, a blank line, then the body; it is reported by short hash, subject
    and files. (`keel-orchestrator/SKILL.md`, "Whether to ask, or to act and report — reversibility decides")
17. A charter and goals are named among the approved writes that are committed locally; such a
    commit is not pushed by that rule.
    (`keel-orchestrator/SKILL.md`, "Whether to ask, or to act and report — reversibility decides")
18. The handoff verb, where one is owed: `keel-state.ps1 handoff -Next "<what the next session should do>" -Detail "<the measurement that makes it next>"`;
    both arguments are mandatory (exit 95); never hand-written; written last.
    (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back")
19. The orchestrator's table says a handoff is owed when `status` would not print a `brief:` line,
    which it prints only when the next item is a phase carrying a `promptPath`; it lists a planning
    phase registered without a prompt as owing one. `keel-plan-project` says a handoff is owed only
    if nothing is registered. The files of this part do not say whether the brief given at Step 6
    is a `promptPath`, so which of the two applies to a registered first phase is not settled by
    them. (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back"; `keel-plan-project/SKILL.md`, "Step 6 — stop")
20. At the `using-keel` Step 3 boundary the handoff verb is passed `-Path`, because the working
    directory is not the project there.
    (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back"; `using-keel/references/no-project.md`, "Step 3 — no project here")
21. The document index is rebuilt and committed together with the handoff at every boundary, the
    session that creates a project included, in one order: write, repair, rebuild, commit together.
    (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back")
22. Repair is the line-ending step, decided by counting bytes; the rebuild command is under
    "Rebuilding the index" in `keel-project-context`; the rebuilt `reference/INDEX.md` is staged in
    the same commit because the checker reads the working tree.
    (`keel-orchestrator/SKILL.md`, "Ending a session — write the handoff before you hand back")
23. The approval question is asked in plain text, one question at a time, with an invitation to
    reply in prose, never as a multiple-choice control, and built from `DECISION_BRIEF.md`.
    (`keel-orchestrator/SKILL.md`, "Asking the human — the question must be answerable without keel's vocabulary")
24. The brief template is filled before rendering any question that reaches the operator, with no
    `{{...}}` left in it; nothing enforces it.
    (`keel-orchestrator/templates/DECISION_BRIEF.md`, before the first heading; and "Do NOT")
25. In a later session, the planning work registered here is what `status` names: an epic-level ask
    is a planning workstream with `keel-plan-epic` as the procedure, and planning an epic spans
    sessions, decomposes and stops.
    (`keel-orchestrator/references/new-work.md`, "Step 0.4 — what SIZE of thing is this?")

### About `keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`

#### 1. What does a project charter hold?

1. It is filled and written to `<project>/CHARTER.md`.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, before the first heading)
2. It is the project's own charter, not keel's, and answers: what is this, when is it done, what is
   deliberately outside it, and what is being aimed at.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, before the first heading)
3. It carries no epics, workstreams or phases; those live in the plan tree and in state.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, before the first heading)
4. The template's comments are deleted as it is filled.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, before the first heading)
5. The title, `# {{Project Title}}`.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "{{Project Title}}")
6. `Created:` and `Last updated:` dates (`{{YYYY-MM-DD}}`).
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "{{Project Title}}")
7. `Folder:` the absolute path to the project folder.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "{{Project Title}}")
8. `Config:` `keel.json`, with git yes/no, tracker none/trello/jira/github, quarantine yes/no.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "{{Project Title}}")
9. Section 1, what this is: two or three sentences a stranger could read; the situation, and why it
   needs a project rather than an afternoon.
   (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "1. What this is")
10. Section 2, what "done" means: concrete and falsifiable, so that someone else could look at the
    world and say yes or no, with a bad and a good example.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "2. What "done" means")
11. If that section cannot be written, the project is not ready to plan, it is ready to investigate.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "2. What "done" means")
12. It is written in the operator's words, or says that the planning session drafted it and they
    approved it; when later work collides with it, it is put to them as a tradeoff and changed by an
    appended Decision in section 9.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "2. What "done" means")
13. Section 3, why this is worth doing: the value statement, the one section where the ask itself is
    examined; all three parts, two of three is not this section.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
14. It is answered once, at intake, deliberately not re-tested every phase (the design charter's P13
    is cited on ceremony), and close-out reads it back after delivery.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
15. Keel does not research or validate the three answers; whether to research the project's own
    subject is a separate question, also the operator's.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
16. Label `Who benefits, and how:` a named person or role and the concrete difference it makes; not
    "users", not "me, later"; with a bad and a good example.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
17. Label `How the benefit is recognised:` what would be observably different if this worked,
    checkable without re-reading the plan; with a bad and a good example.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
18. Label `What would make abandoning this the right call:` the abandonment condition, a fact that
    could be discovered or a date that could be reached after which continuing is the wrong choice;
    the part that does the work and the part that gets dropped; with a bad and a good example.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
19. If the honest answer is "nothing would make abandoning this right", that is written down with
    its reason. (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "3. Why this is worth doing")
20. Section 4, the scope boundary, what the project does not cover: argued, not listed; for each
    exclusion, where it went instead (another project, a later one, or "not doing").
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "4. Scope boundary — what this project does NOT cover")
21. An exclusion the operator could plausibly want is put to them before it is written there, and
    says who decided it.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "4. Scope boundary — what this project does NOT cover")
22. Section 5, goals: flat, cross-cutting, stated as states of the world, not activities; any
    workstream may claim several; three to five is usually right, one means a workstream, ten means
    section 4 is not working.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "5. Goals")
23. The goals must match what is registered with `keel-state.ps1 add-goal`; state is the authority
    for which are claimed, the charter for what they mean.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "5. Goals")
24. When a goal's wording changes, its row changes and `keel-state.ps1 revise-goal` is run in the
    same act, with the reason. (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "5. Goals")
25. The goals table's columns: ID, True when this project is done; rows G1, G2, G3, each a state of
    the world. (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "5. Goals")
26. Section 6, what is already true: measured, with the date and how; the starting position (what
    exists, what has been done, what the current mess is); labels `Measured {{YYYY-MM-DD}}:` and
    `Not checked:`, stating what was not checked (charter P7).
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "6. What is already true")
27. Section 7, constraints and deadlines: hard dates, statutory or contractual, and who imposes
    them, distinguishing DEADLINE (externally imposed, with a consequence) from TARGET
    (self-imposed, moveable); phase-level dates go on the phase (`-Due`).
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "7. Constraints and deadlines")
28. Its columns: Date, What, Deadline or target, Consequence of missing.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "7. Constraints and deadlines")
29. Section 8, counterparties: everyone outside this machine whose action the project depends on,
    and what they owe; they become `external` actors on phases and the reason `waiting` exists.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "8. Counterparties")
30. Whether to engage and pay one is the operator's call, asked with what each route costs before it
    is written there, saying who decided it.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "8. Counterparties")
31. No identifying detail is recorded there if the project has quarantine on: a role and a first
    name is enough (charter P23).
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "8. Counterparties")
32. Its columns: Who, Role, What this project needs from them, Typical turnaround.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "8. Counterparties")
33. Section 9, decisions: `P1..Pn`, project-level only, decisions that bind more than one
    workstream; a decision inside one workstream belongs in that workstream's spec.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "9. Decisions")
34. Amendments are appended as new dated rows, never edits.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "9. Decisions")
35. Each Reasoning cell opens with "Decided by the operator" (on this specific point, in their own
    words or by approving text put to them on it; say which, and date it) or "Proposed by the
    planning session" (approved with the charter as a whole).
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "9. Decisions")
36. A row that would rule out an option they could plausibly want is put to them before it is
    written; a preference they want every workstream to respect (the examples: no paid
    professionals, no software built) belongs there once, labelled as theirs; rows written before
    the label existed stay valid.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "9. Decisions")
37. The decisions table's columns: ID, Date, Decision, Reasoning (why, including what was rejected).
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "9. Decisions")
38. Section 10, open questions: struck through and dated as answered, rather than deleted.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "10. Open questions")
39. Section 11, the session log: what each planning session covered, where the last one stopped and
    why; columns Date, Covered, Left open; the example first row is the charter, scope boundary and
    `{{n}}` goals registered, with nothing decomposed yet.
    (`keel-plan-project/templates/PROJECT_CHARTER_TEMPLATE.md`, "11. Session log")
