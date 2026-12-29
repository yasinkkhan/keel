# Reader C - answers

Short names for the files cited: CW = `keel-close-workstream/SKILL.md`; ORCH = `keel-orchestrator/SKILL.md`;
UK = `using-keel/SKILL.md`; PC = `keel-project-context/SKILL.md`; SIG = `keel-orchestrator/references/signals.md`;
DB = `keel-dashboard/SKILL.md`; SS = `keel-dashboard/references/server-sessions.md`;
DOC = `keel-documents/SKILL.md`; TR = `keel-tracker/SKILL.md`.
A heading is quoted as written in the file, so a quoted heading can hold a long dash that is the file's own.

## Part 1 - closing a workstream

One more file opened: `keel-orchestrator/references/signals.md`. Sent there by ORCH, under
"### Signals cross machines; improvements cross back" ("Every other rule for a signal is in
`references/signals.md`: read it before filing, pushing, adopting, relinking or resolving one") and by CW,
under "### Filing is local; pushing is a separate, deliberate act" ("Read
`keel-orchestrator/references/signals.md` before a push").
Named but not opened, because its occasion did not arise in answering: `references/documentation.md`
(PC, "## How the documentation accumulates": read before writing or judging a page under a docs root),
`keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md` and `keel-run-phase/SKILL.md` (CW, "## Step 1").

### Question 1 - what a close-out reads, and where each friction item goes

What it reads:

1. The close-out is dispatched by `keel-orchestrator` only, at workstream close; never a session entry point. (CW, before the first heading; UK, "## Must not"; ORCH, before the first heading)
2. `status` line `next: close W5 (... every phase finished)` is what sends a session to dispatch `keel-close-workstream`; no handoff is owed for it; in a shared project it belongs to the owner of `W5.0`. (ORCH, "## Step 0 — resume or start")
3. First command: `keel-state.ps1 close -Ws W<n>`. The wrapper refuses with exit 90 while any phase is neither delivered nor abandoned, and names them; then say which phases remain and hand back. (CW, "## Step 1 — is it actually closeable?")
4. A workstream that never ran takes `abandon -Ws W<n> -Detail "<reason>"`, because `close` can only record `DELIVERED`. (CW, "## Step 1 — is it actually closeable?")
5. For each freed phase `close` prints `<id>'s needs are met by this delivery, and it has no prompt`; this session writes that prompt before the close's own writes are committed, from `keel-plan-workstream/templates/PHASE_PROMPT_TEMPLATE.md`, to `plan/prompts/<id>-prompt.md`, registered with `keel-state.ps1 revise-phase -Phase <id> -PromptPath plan/prompts/<id>-prompt.md`; the rest of the rule is under "Write the next phase's prompt" in `keel-run-phase/SKILL.md`, gate 8. (CW, "## Step 1 — is it actually closeable?")
6. It reads the friction log, not the conversation: `keel-state.ps1 status -Phase W<n>.<p>`, run for every phase in the workstream being closed. (CW, "## Step 2 — read the friction log, not the conversation")
7. The ledger is per phase; the command prints each item with its kind, its timestamp and its detail. (CW, "## Step 2 — read the friction log, not the conversation")
8. Plain `status` carries only a friction count for the next runnable phase: a pointer, not the evidence; at close-out no phase of the workstream is the next runnable one, so `-Phase` is the form that reaches the entries. (CW, "## Step 2 — read the friction log, not the conversation")
9. The entries were recorded during the work, with timestamps, by `note-friction`; that is the evidence base. (CW, "## Step 2 — read the friction log, not the conversation")
10. The recording command is `keel-state.ps1 note-friction -Phase W<n>.<p> -Kind <correction|rework|assertion|gap|stale-doc> -Detail "<what>"`; it is the entire evidence base for `keel-close-workstream`, and reconstructing it afterwards does not work. (ORCH, "## Step 7 — record friction as it happens")
11. Prohibition: do not reconstruct friction from the conversation. (CW, "## Step 2 — read the friction log, not the conversation"; also CW, before the first heading)
12. An empty friction log is a finding in itself: usually the work went smoothly, or nobody recorded anything; say which you think it was; do not invent entries. (CW, "## Step 2 — read the friction log, not the conversation")
13. In a project with `"progress": "repo"` in `keel.json` the ledger is everyone's: each entry is a file under `progress/` naming its author by a person id, and `progress/people/<id>.json` gives the name. Pull before reading it. Route every person's friction, and say whose an item was where it matters to the route. (CW, "## Step 2 — read the friction log, not the conversation")
14. The phase's gate artifacts and the two ledgers (`grounding.md`, `investigation.md`, `plan.md`, `act-log.md`, `enact-record.md`, the friction ledger, the open-question ledger) are keel-produced records, governed by "Material keel produced is re-measured before you act on it". (CW, "## Step 2 — read the friction log, not the conversation")
15. That rule: before acting on a claim in a keel-produced report or document, re-take it from the thing it describes, over the population the source stated; a quantity, a quotation, an attribution or an identifier is re-measured, never carried forward; reasoning, judgement and a recommendation are not. (ORCH, "## Material keel produced is re-measured before you act on it")
16. A re-measurement carries a positive control of its own and inherits none. (ORCH, "## Material keel produced is re-measured before you act on it")
17. It reads `keel.json`: quarantine (checked before composing a signal's evidence), tracker (whether there is a projection), progress. (CW, "### If this project has `quarantine` on, evidence is BY REFERENCE ONLY", "## Step 6 — the tracker projection", "## Step 2 — read the friction log, not the conversation"; UK, "## Step 2 — read `keel.json` before anything else")
18. It reads `keel-state.ps1 signals`, to find an open signal seen again. (CW, "## Step 4 — signals: the only route that leaves the project")
19. It reads `keel-orchestrator/references/signals.md` before a push (ORCH adds: before filing). (CW, "### Filing is local; pushing is a separate, deliberate act"; ORCH, "### Signals cross machines; improvements cross back")
20. It reads `keel-state.ps1 goal-coverage`. (CW, "## Step 8 — check goal coverage before you finish")
21. It reads the charter, by heading: *Why this is worth doing* (with **How the benefit is recognised**), *What "done" means*, *Goals*. (CW, "## Step 9 — Was it worth it, and is the order still right")
22. It reads the spec's section 1 and every delivery record its section 5 names, as dated keel-produced documents to be re-measured. (CW, "## Step 9 — Was it worth it, and is the order still right")
23. It reads `keel-state.ps1 tree`. (CW, "## Step 10 — render the whole shape before you hand back")
24. It loads `keel-project-context` for the index rebuild command if the session has not. (CW, "## Step 7 — rebuild the document index"; PC, "## Rebuilding the index")

Where each item goes:

25. Every friction item goes to exactly one destination, not two; a fact with two homes will disagree with itself (charter P10). (CW, "## Step 3 — route each item to exactly ONE home"; CW, "## Must not": "Route one item to two homes")
26. The workstream spec: a lesson about how this work went; lands in §8 Process lessons. (CW, "## Step 3 — route each item to exactly ONE home")
27. The project charter: it changes what "done" means, or the scope boundary; lands in `CHARTER.md` as an appended dated Decision saying who decided it. (CW, "## Step 3 — route each item to exactly ONE home")
28. Who decided is one of two labels opening the Reasoning cell, "Decided by the operator" (say which way, and date it) or "Proposed by the planning session"; decisions are amended by appending a dated row, never by editing one. (ORCH, "## An earlier decision is a tradeoff to show, not a rule to enforce")
29. The project's docs page: how a component, subsystem or recurring process this project owns actually works and why; lands on the owning page under the declared docs root, rewritten in place; never the behaviour of keel itself. (CW, "## Step 3 — route each item to exactly ONE home")
30. The project's `reference/`: slow knowledge about something the project deals with and does not own (a portal's quirk, a counterparty's turnaround, a format gotcha); lands in a file in `reference/`, a new dated note; never the behaviour of keel itself. (CW, "## Step 3 — route each item to exactly ONE home")
31. A signal: a defect or gap in keel itself; lands in the queue, via the wrapper. (CW, "## Step 3 — route each item to exactly ONE home")
32. Dropped: no citable moment from this workstream; lands nowhere, silently. (CW, "## Step 3 — route each item to exactly ONE home")
33. The dropped row is the most common; a finding with no citable moment is dropped without mentioning it; do not list what was considered and rejected. (CW, "## Step 3 — route each item to exactly ONE home"; CW, "## Must not": "Propose something with no citable moment"; CW, before the first heading)
34. Most closes should propose nothing; that is the expected outcome (charter P16). (CW, "# Close a workstream")
35. Prose a phase shipped into the repository beside its change (a CHANGELOG entry, a script comment, a row in the repo's working rules) is keel-produced material; a friction item about one routes like any other, and it is re-measured. (CW, "## Step 3 — route each item to exactly ONE home")
36. A project with no declared docs root has nowhere to land the docs-page row: that is a finding, not a re-route. Name the item, say the project has no docs root, leave declaring one to the human; do not send it to `reference/`. (CW, "## Step 3 — route each item to exactly ONE home")
37. An express workstream has no spec: a process lesson routes to the delivered phase's `plan.md`, appended at the end under its own heading, rewriting nothing above it; the other five rows are unaffected. (CW, "## Step 3 — route each item to exactly ONE home")
38. Reference or docs page: the test is "if this became false tomorrow, would someone here owe an edit?" Yes is a docs page; no is `reference/`. (CW, "### Choosing between \"reference\" and a docs page")
39. A `reference/` file makes a dated promise; a page promises to be true today and carries a freshness obligation. (CW, "### Choosing between \"reference\" and a docs page")
40. `keel-project-context`'s "What a current-state page may say" is the authority for what may go on a page, including the earlier question whether a lookup already answers the fact, in which case it belongs on neither. (CW, "### Choosing between \"reference\" and a docs page"; PC, "## What a current-state page may say"; PC, "## Must not")
41. Reference or signal: the test is "is this true about this project, or about keel?" About a project, keel must not change; about keel, the project must not change it. (CW, "### Choosing between \"reference\" and \"signal\"")
42. Example given: a wrapper refusing to record a wait is a signal, kind `refusal`; a portal's logout time is `reference/`. (CW, "### Choosing between \"reference\" and \"signal\"")
43. Process lessons are appended to §8 only if they have a citable moment; do not rewrite any phase's plan text or delivery record. (CW, "## Step 5 — stamp the spec"; CW, "## Must not": "Rewrite a delivered phase's record")
44. Anything that landed in `reference/`, and every delivery record of the workstream, is made findable by the index rebuild. (CW, "## Step 7 — rebuild the document index")
45. A local, reversible, observable write inside the project's own folder (stamping the spec, appending §8 or §9, a `reference/` note) is performed and reported, not asked for. (CW, "## Must not"; ORCH, "## Whether to ask, or to act and report — reversibility decides")
46. Never edit `plugins/**`; file a signal. (CW, "## Must not"; UK, "## Must not"; ORCH, "## Must NOT")
47. The files do not say what a docs root declaration looks like; they send to `references/documentation.md` for that. (PC, "## How the documentation accumulates")

### Question 2 - how a signal is filed from a close-out

1. A project session never edits `plugins/**` (charter P25); the charter gate blocks it, and the queue is the sanctioned path. (CW, "## Step 4 — signals: the only route that leaves the project")
2. Command: `keel-state.ps1 signal -Phase W<n>.<p> -Kind <unsafe|refusal|wrong-doc|gap|friction> -Title "<the issue title, ten words or so>" -Detail "<what>" -Evidence "<the command and its actual output, or a path>"`. (CW, "## Step 4 — signals: the only route that leaves the project")
3. The wrapper is called as `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/wrappers/keel-state.ps1" <command> ...`; if it refuses, fix the input. (ORCH, "# keel orchestrator")
4. `-Title` is the title the report's issue will carry: one a triager can read at a glance; the whole detail goes in the issue's body; without `-Title` the title is cut from the detail's first sentence. (CW, "## Step 4 — signals: the only route that leaves the project")
5. A signal's title, detail and evidence are published as written, so they name no one and credit no one. (CW, "## Step 4 — signals: the only route that leaves the project"; SIG, "### Signals cross machines; improvements cross back")
6. Published-text rule: no person's name; no attribution of a decision, wish, proposal, agreement or statement to anyone, by name or by role ("the operator", "the manager", "a reviewer"); a decision is stated as the decision; a quotation carries no speaker. (ORCH, "## Text that leaves the project names no one, and marks what the session proposed")
7. The wrapper publishes signal text (title, detail, evidence, a sighting's detail and evidence, a resolution's text) verbatim and adds no person text of its own. (ORCH, "## Text that leaves the project names no one, and marks what the session proposed")
8. One exception: the operator's direction for one particular text; for a signal or resolution sent from a close-out, which has no enact record, their words are quoted in the hand-back that reports the push or the close. (ORCH, "## Text that leaves the project names no one, and marks what the session proposed")
9. A draft of published text carries beside it a list headed `Proposed lines:` quoting each line written with no source behind it, or `Proposed lines: none`. (ORCH, "## Text that leaves the project names no one, and marks what the session proposed")
10. An open signal seen again is recorded on that signal, not filed twice: find it with `keel-state.ps1 signals`, then `keel-state.ps1 signal -Id <open signal id> -Phase W<n>.<p> -Detail "<what happened this time>" -Evidence "<the command and its actual output, or a path>"`. (CW, "## Step 4 — signals: the only route that leaves the project"; SIG, "### Signals cross machines; improvements cross back")
11. That appends a dated sighting, under the same evidence rules, and the next `signals-push` posts it as a comment on the signal's issue; `signals` lists it under the signal. (CW, "## Step 4 — signals: the only route that leaves the project"; SIG, "### Signals cross machines; improvements cross back")
12. A second record of one defect splits its evidence across two issues; a sighting from another project is the second project the `n=2` kinds wait for. (CW, "## Step 4 — signals: the only route that leaves the project")
13. A defect seen again after its signal was resolved is a new signal. (CW, "## Step 4 — signals: the only route that leaves the project")
14. Both `-Phase` and `-Evidence` are mandatory (exit 97); a signal cites the moment it came from; wishes are not signals. (CW, "## Step 4 — signals: the only route that leaves the project"; CW, "## Must not")
15. Kind `unsafe`: something outward-facing nearly happened without a preview, or a quarantine rule nearly leaked; acts at n=1. (CW, "## Step 4 — signals: the only route that leaves the project")
16. Kind `refusal`: the wrapper refused something legitimate; acts at n=1. (CW, "## Step 4 — signals: the only route that leaves the project")
17. Kind `wrong-doc`: a keel skill or reference asserted something false; n=1 if reproduced. (CW, "## Step 4 — signals: the only route that leaves the project")
18. Kind `gap`: no gate, verb or recipe existed for something real that happened; n=2. (CW, "## Step 4 — signals: the only route that leaves the project")
19. Kind `friction`: it worked, but cost far more turns than it should have; n=2. (CW, "## Step 4 — signals: the only route that leaves the project")
20. Evidence must be reproducible, not a paraphrase: `exit 95 from set-waiting, message pasted` is evidence, "The wrapper was annoying" is not. (CW, "## Step 4 — signals: the only route that leaves the project")
21. With `quarantine` on, evidence is by reference only: a local path plus a short description, on one line, never pasted content; the wrapper refuses content with exit 97. (CW, "### If this project has `quarantine` on, evidence is BY REFERENCE ONLY"; SIG, "### Signals cross machines; improvements cross back")
22. Check `keel.json` before composing the evidence, not after the wrapper rejects it. (CW, "### If this project has `quarantine` on, evidence is BY REFERENCE ONLY")
23. Do not file anything containing identifying personal information if the project has quarantine on. (CW, "## Must not")
24. Filing writes a signal on this machine only, where it stays with no destination chosen: say so in the hand-back. (CW, "### Filing is local; pushing is a separate, deliberate act")
25. In a shared project a filed signal still stays on this machine until it is pushed, whoever's friction it came from. (CW, "## Step 2 — read the friction log, not the conversation")
26. `keel-state.ps1 signals-push` previews the push: show the human and wait (charter P6); never run `-Apply` unprompted. (CW, "### Filing is local; pushing is a separate, deliberate act"; SIG, "### Signals cross machines; improvements cross back")
27. Read `keel-orchestrator/references/signals.md` before a push; ORCH says before filing too. (CW, "### Filing is local; pushing is a separate, deliberate act"; ORCH, "### Signals cross machines; improvements cross back")
28. Filing a signal does not change keel and must not be described as if it did. (CW, "### Filing is local; pushing is a separate, deliberate act")
29. No session runs these three unprompted: `signals-push -Apply`, `signals-target -Repo`, `signals-name -Allow`; each is the operator's decision. (ORCH, "### Signals cross machines; improvements cross back"; SIG, "### Signals cross machines; improvements cross back")
30. The signals push is an outward act, previewed in its exact final form and waited on every time; it is not a local write. (CW, "## Must not"; CW, before the first heading; ORCH, "## Whether to ask, or to act and report — reversibility decides")
31. A signal is filed locally, then pushed as a GitHub issue on the repo this machine has chosen, by an explicit, preview-gated step (charter P26); the fix returns as a pull request. (SIG, "### Signals cross machines; improvements cross back")
32. Commands listed there: `signals-target`; `signals-target -Repo owner/name` (`-Clear` removes); `signals-push` (preview: the exact issue title and body); `signals-push -Apply`; `signals-push -Id <id>` (one signal); `signals-name`; `signals-name -Project <name> -Allow` (`-Clear` withdraws). (SIG, "### Signals cross machines; improvements cross back")
33. With no destination chosen nothing is sent: `signals-push` refuses at exit 90 naming `signals-target`, and `status` says the signals stay on this machine. (SIG, "### Signals cross machines; improvements cross back")
34. Push the one you meant: without `-Id` the pending set is every unpushed open signal on the machine, across every project; `-Id` exits 94 on an unknown id and 90 on a malformed or non-OPEN id or one already pushed with no sighting waiting. (SIG, "### Signals cross machines; improvements cross back")
35. The preview lists `FINDINGS` per signal (a private-names entry, the machine's name, a user folder path) and whether the destination is `public`, `private` or `could not tell`; `-Apply` refuses at exit 95 while a finding is uncleared; `-Clearance "<why>"` with `-Id` clears one signal, and the reason is the operator's answer. (SIG, "### Signals cross machines; improvements cross back")
36. A published report names its project by a code (`proj-` and eight hex characters) unless the name is allowed, and the machine by a random code. (SIG, "### Signals cross machines; improvements cross back")
37. A merged fix does not reach this machine by itself; it arrives with the next release and a new session. (SIG, "### Signals cross machines; improvements cross back")
38. `status` reports `N open signal(s)` and how many are not yet pushed; `signals` shows each one's issue number. (ORCH, "## Step 0 — resume or start")

### Question 3 - what is judged and reported before the hand-back

1. Goal coverage: run `keel-state.ps1 goal-coverage`; a goal reporting `UNCLAIMED` is worth one sentence (the next workstream's job, or quietly unaddressed); do not fix it here, make it visible (charter P22). (CW, "## Step 8 — check goal coverage before you finish")
2. Whether the work was worth doing is asked once per workstream, here, never per phase. (CW, "## Step 9 — Was it worth it, and is the order still right")
3. The spec's section 1 and the delivery records its section 5 names are re-measured before worth is judged against a figure from them. (CW, "## Step 9 — Was it worth it, and is the order still right")
4. Judged, first: did this achieve what it was for, against a standard written before the work; say which one was used; do not invent a criterion at close or lower the bar to what was delivered. (CW, "## Step 9 — Was it worth it, and is the order still right"; CW, "## Must not")
5. The standard is found by a ladder, in order, stopping at the first rung present; cite headings, never section numbers (charter P8). (CW, "## Step 9 — Was it worth it, and is the order still right")
6. Rung 1: `CHARTER.md` section *Why this is worth doing*, specifically **How the benefit is recognised**. (CW, "## Step 9 — Was it worth it, and is the order still right")
7. Rung 2: `CHARTER.md` section *What "done" means*, with the goal text of the goals this workstream claims per `goal-coverage`; with no *Goals* section, judge against *What "done" means* alone and say so; it is a broader, weaker standard, which is said out loud; a planning workstream claims no goals and is judged against what it planned, by rung 1 or *What "done" means* alone. (CW, "## Step 9 — Was it worth it, and is the order still right")
8. Rung 3: neither is available; record that the project has no pre-work standard and answer "not judgeable"; do not construct one. (CW, "## Step 9 — Was it worth it, and is the order still right")
9. State the rung used, and why the one above it was unavailable, in one sentence, in the text written at the end of the step. (CW, "## Step 9 — Was it worth it, and is the order still right")
10. "No" is an acceptable answer; record it with what was expected and what was observed. (CW, "## Step 9 — Was it worth it, and is the order still right")
11. Judged, second: is the declared order still right: what changed since it was declared; what is the highest-value next thing; what should be dropped. (CW, "## Step 9 — Was it worth it, and is the order still right")
12. The step decides nothing: a change of order is a re-planning event through `keel-orchestrator`'s "Step 3.5 — the plan changed", in a fresh session (a replan phase in the workstream, or in a planning workstream for the project's order or an epic); do not reorder anything from here. (CW, "## Step 9 — Was it worth it, and is the order still right"; CW, "## Must not")
13. Both answers are written into the spec's `## 9. Was it worth it`, appended if the spec predates it; make the write and say what was written; two or three sentences per question, a dated judgement. (CW, "## Step 9 — Was it worth it, and is the order still right")
14. Express or planning workstream: both answers go to the last delivered phase's `plan.md`, appended at the end under a `## 9. Was it worth it` heading, nothing above rewritten; make it and say what was written. (CW, "## Step 9 — Was it worth it, and is the order still right")
15. No estimate, no score, no number. (CW, "## Step 9 — Was it worth it, and is the order still right")
16. The whole shape is shown: reuse the `goal-coverage` output and add `keel-state.ps1 tree`. (CW, "## Step 10 — render the whole shape before you hand back")
17. Both readings are printed and any disagreement named, not resolved: `tree` prints the stored label (`[UNADDRESSED]` or nothing), `goal-coverage` computes it (`CLAIMED by 2: W3, W7`, `UNADDRESSED (declared)`); a stored `[UNADDRESSED]` on a claimed goal is drift (charter P10). (CW, "## Step 10 — render the whole shape before you hand back")
18. Format: an indented hierarchy of goals, workstreams, phases, a status marker on every line, the closed workstream marked in place, every identifier expanded where it first appears. (CW, "## Step 10 — render the whole shape before you hand back")
19. The whole shape every time, not the delta: every goal, workstream and phase, untouched ones included. (CW, "## Step 10 — render the whole shape before you hand back")
20. Three numbers in one line, every close: items considered, routed, dropped; a hand-back without them is incomplete. Example: `Friction: 28 considered, 4 routed, 24 dropped.` (CW, "### And say how much you dropped")
21. Considered is every friction entry read from the per-phase ledgers in Step 2, and no other; routed is what landed in one of the five destinations; dropped is the rest; the three must add up, and a line where they do not is itself the finding. (CW, "### And say how much you dropped")
22. Do not list the dropped ones. (CW, "### And say how much you dropped")
23. The numbers measure what was recorded: `0 considered` is read as a finding, and the session says whether it thinks the work went smoothly or nobody recorded. (CW, "### And say how much you dropped"; CW, "## Step 2 — read the friction log, not the conversation")
24. Reported: that a filed signal is local and has no destination chosen. (CW, "### Filing is local; pushing is a separate, deliberate act")
25. Reported: an item with no docs root to land on, named, with the statement that the project has no docs root. (CW, "## Step 3 — route each item to exactly ONE home")
26. Reported where it applies: the operator's words directing that a person be named in a signal or resolution. (ORCH, "## Text that leaves the project names no one, and marks what the session proposed")
27. The spec is stamped: status line set to delivered, with the date; a no-op for an express or planning workstream, with nothing to say and no spec created. (CW, "## Step 5 — stamp the spec")
28. Tracker: if `keel.json` names one, the exact final text and destination are previewed and confirmation waited for; uncertainty defaults to SKIP; `none` means nothing to do and nothing to say; nothing is read back from it. (CW, "## Step 6 — the tracker projection")
29. The document index is rebuilt with the command under "Rebuilding the index" in `keel-project-context`. (CW, "## Step 7 — rebuild the document index"; PC, "## Rebuilding the index")
30. Before handing back, the handoff is written: `keel-state.ps1 handoff -Next "<...>" -Detail "<...>"`, both mandatory (exit 95), written last, never hand-written; owed when `status` would not print a `brief:` line. (CW, "### And say how much you dropped"; ORCH, "## Ending a session — write the handoff before you hand back")
31. Order: write, repair (line endings, by counting bytes), rebuild, commit together. (ORCH, "## Ending a session — write the handoff before you hand back")
32. The close-out's writes are committed together once the handoff is written and the index rebuilt after it: the stamped spec, its §8 and §9, any `reference/` note, the handoff and `reference/INDEX.md`, staged by path and reported; an express or planning workstream stages its phase's `plan.md` only in a project that shares its progress. (CW, "### And say how much you dropped")
33. Each commit is reported by its short hash, its subject and its files; never `git add -A`, `git add .` or `git add -u`; a path with earlier uncommitted changes is left and named; never `--no-verify`, never amend. (ORCH, "## Whether to ask, or to act and report — reversibility decides")
34. The close-out does not push its commit. (CW, "## Must not"; ORCH, "## Whether to ask, or to act and report — reversibility decides")
35. A file is named by its full path, as text, in a hand-back or report. (ORCH, "## Asking the human — the question must be answerable without keel's vocabulary")
36. Do not pad: "6 considered, 0 routed, 6 dropped; W4 stamped delivered" is complete work. (CW, "## Must not")
37. If `close` refused in Step 1, what is reported is which phases remain. (CW, "## Step 1 — is it actually closeable?")

## Part 2 - the dashboard

One more file opened: `keel-dashboard/references/server-sessions.md`. Sent there by DB, under
"## Sessions the server starts" ("In `references/server-sessions.md`, read when asked about such a session")
and under "## The record of each session" ("read when asked about a session's record or its cost").
Question 3 asks about both.

### Question 1 - how the dashboard is started, reached and stopped

1. Used when the operator asks to "open the dashboard" or "show keel in the browser". (DB, before the first heading)
2. Windows only. (DB, before the first heading)
3. Start command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/keel-dashboard/wrappers/keel-dashboard.ps1" -StateTool "<path of keel-state.ps1>" -NoBrowser`. (DB, "## Start it")
4. `-StateTool` is the path of the `keel-state.ps1` this session already calls (the wrapper path `keel-orchestrator` gives); without it the server looks beside its own plugin in a keel clone, and exits 2 naming `-StateTool` when it is not there. (DB, "## Start it")
5. `-NoBrowser` prints the address instead of opening it; leave it out when the operator is at this machine and wants the page opened in their default browser. (DB, "## Start it")
6. `-Port <n>` picks another port; the default is 47800. Exit 3: the port could not be used (another program holds it, or a dashboard is already running there). (DB, "## Start it")
7. `-Claude <path>` names the `claude.exe` to start sessions with; without it the first one on the `PATH`, then `.local\bin\claude.exe` in the user folder. (DB, "## Start it")
8. Where to run it, for a server that is to start sessions: give the operator the command, paths filled in, to run in a terminal of their own, since one started from a Claude Code session can end when that session does, and its sessions with it. (DB, "## Start it"; DB, before the first heading: "it is started from a terminal")
9. To read the page alone: run it from here in the background; it runs until stopped, so a foreground call never returns. (DB, "## Start it")
10. The first line the server prints is the address: `keel-dashboard: open http://127.0.0.1:47800/#k=<64 hex characters> (process <pid>; stop that process to stop the server)`. (DB, "## The address and its key")
11. Give the operator the whole address. (DB, "## The address and its key")
12. The key after `#k=` is made fresh at each start; the page keeps it for that browser tab only. (DB, "## The address and its key")
13. Without the key the page opens but shows no project, since every request for data is refused. (DB, "## The address and its key")
14. Without `-NoBrowser` the line names the address without the key, because the browser was opened with it. (DB, "## The address and its key")
15. It listens on 127.0.0.1 only and gives project data only with a key made at each start. (DB, before the first heading)
16. Prohibition: do not share the address; the key is the only thing between another program on this machine and the readings, and is made for the operator alone. (DB, "## Must not")
17. Addresses inside the page: a project's page opens from its name in the menu; a phase at `#p=<project>&ph=<phase>`; a session at `#p=<project>&s=<session id>`, or `#s=<session id>` for a new project. (DB, "# The dashboard")
18. A project with `quarantine` on, or whose setting cannot be read, is named in its address by a code, `#p=q-<16 hex characters>`, the same at every start; an address typed with that project's name still opens it. (DB, "## Working the page")
19. Stop: `Stop-Process -Id <pid>`, with the process id from the first line. (DB, "## Stop it")
20. Stopping ends every session the server started. (DB, "## Stop it"; DB, "## Sessions the server starts"; DB, before the first heading)
21. If the first line is lost, find the server by its command line: `Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*keel-dashboard.ps1*' } | Select-Object ProcessId, CommandLine`. (DB, "## Stop it")
22. Once stopped nothing listens on the port; an open page shows the failed fetch in its status line and keeps the last reading it had. (DB, "## Stop it")
23. Closing the server's terminal also ends every session it started, at once and in the middle of a turn; work already in files stays. (SS, "## Sessions the server starts")

### Question 2 - what the page shows

1. For every keel project on this machine: what the state tool reports and what its Claude Code sessions did and cost. (DB, "# The dashboard")
2. The menu: one row per project: name and title, open or concluded, `[PATH MISSING]` when its folder is gone, a `quarantine` badge, how many entries need the operator, when it was last read; in the operator's order; archived ones folded away at the end. (DB, "# The dashboard")
3. The New project button, above the home list; with no project on this machine it is what the home page shows. (DB, "# The dashboard")
4. The home list, project by project: each session of this dashboard that waits for the operator, then the project's entries as the state tool prints them, a not-pushed or not-pulled line with the time the remote was read, then each phase waiting at the human gate with its workstream's title and its scope; a waiting new-project session comes first; an archived project is labelled so. (DB, "# The dashboard")
5. A project's page: its entries, a box to start a session with no phase, then one list: its sessions by day, a **Next** marker naming who is next and each other person's next, and every unfinished phase in run order. (DB, "# The dashboard")
6. Below that list: the goals and the plan as a tree, folded at first (each phase with short name, stage, whom it waits on and when to check again, gate verdicts, cost, owner, the reasons it is or is not next; each workstream with its sessions); the workstreams as lanes with an arrow for each declared need; a side panel with a phase's scope, prompt and plan. (DB, "# The dashboard")
7. A session, in the same side panel. (DB, "# The dashboard")
8. A card is a session that moved a phase (recorded a gate or changed a stage, a wait, an iteration, a cap or an owner): its times, each phase moved with a dot per gate recorded, what it sent out or set up next, its mode, models and effort, context used and cost; **Details** gives responses and tokens. A session that moved no phase is one line. (DB, "## The list of sessions")
9. A dot has the colour of the verdict the state tool holds where this session was the last to record it: green for done, passed or approved; red for failed, rejected or blocked; gray for not applicable, deferred or inconclusive; the faintest dot is a gate whose verdict now is not from this session; the tooltip says which. (DB, "## The list of sessions")
10. A finished phase no session here worked on is a line on the day of its last verdict; one abandoned before it started is a line above the marker; its cost reads "cost not known". (DB, "## The list of sessions")
11. Every cost is at list price, not the amount billed; the note above the list gives the total, how much belongs to no phase, and the rates' source and date; a response with no rate is counted beside the cost, by model; only this machine's sessions are counted. (DB, "## The list of sessions")
12. A response's cost is counted to the first phase the session moved at or after it; what a session did after its last command belongs to no phase until it moves one. (DB, "## The list of sessions")
13. Folding: the tree, Goals, each epic, each workstream with something under it and each workstream's sessions fold by a click, Enter or Space; a folded one says how many it hides; the tree, Goals and the sessions are folded at first. (DB, "## Working the page")
14. Lanes: choose a phase by its **sessions** button or its block and the sessions that moved it are marked; choose a session by **Mark in the lanes** or its card and its phases' blocks are marked; the same again clears it. (DB, "## Working the page")
15. Each id under **Next** is a link: a phase's opens its side panel, a workstream's goes to its heading in the tree. (DB, "## Working the page")
16. Order the projects by dragging the grip or Up and Down; the home list follows; a project the order does not hold yet stands first. (DB, "## Working the page")
17. **Archive** moves a project to the folded **Archived** part; **Restore** puts it back; nothing in the project changes; its entries stay on the home list labelled "archived". (DB, "## Working the page")
18. Colours: "as this computer", or Light, Paper, Dark, Midnight or Forest. (DB, "## Working the page")
19. **Hide projects** and **Show projects** for the menu. (DB, "## Working the page")
20. The side panel widens by dragging its left edge, between 360 px and 80% of the window; Esc or **Close** closes it. (DB, "## Working the page")
21. Tints: a delivered or handed-over phase green, one under way (waiting included) yellow, planned or abandoned none; the stage is written on every such line. (DB, "## Working the page")
22. Freshness: a project is read again within seconds of a change to its state; each remote once a minute, and all at once on **Read remotes now**; a project's sessions once after start, then at most once a minute and only when a transcript changed; the first reading of a project can take a minute. (DB, "## Working the page")
23. Every text is shown as text, never as HTML; what a session says is laid out with its headings, lists and code. (DB, "## Working the page")
24. What the browser keeps: the addresses in its history; in local storage the page's own choices (menu shown, side panel width, colour scheme, folded headings per project); the order and the archive are in the server's settings file; nothing a session said or was sent is in an address or kept by the browser. (DB, "## Working the page")
25. A quarantined project's folds last only until the page closes or is reloaded; names already in a browser's history are not removed. (DB, "## Working the page")
26. The page is a reading of the state tool: do not edit what it shows by hand to change the page; change the state through the wrapper, in the project's own session. (DB, "## Must not")
27. An unfinished item has **Start**, or **Continue** where work has begun, wherever the server would start it, and the reason where it would not; the bar at the top holds the mode, model and effort the next start uses ("my settings" leaves each to Claude Code's settings). (SS, "## Sessions the server starts")
28. Under each of the two boxes stand its sessions: the open ones, and the five newest that are over. (SS, "## Sessions the server starts")
29. In a session's panel: a permission with **Allow** and **Deny**; a question with its choices and a box for one's own words; **Stop**, **End**, **Close**; **Proceed with recommendation**; pasted images shown small with **Remove**; the cache line; the cost as Claude Code reports it, at list price. (SS, "## Sessions the server starts")
30. After a stop and a restart, a stopped session's item says "stopped while waiting on you" (with the first line of its last message, the question it asked or the tool it asked to use, or that its turn had been stopped) or "stopped mid-work"; **Reopen** is offered, or the reason it cannot be reopened. (SS, "## Sessions the server starts")

### Question 3 - what holds for a session the server starts, and for its record

The session:

1. The page starts Claude Code sessions: for what a project names as next, on the operator's own text, or to make a new keel project; and carries the conversation. (DB, before the first heading)
2. What can start: of a project's items, the phase, close-out or workstream to plan that it names as next, and a phase that is only later in the order or tied; any other item is refused, with the reason. A session with no phase or for a new project starts no planned work, so none of those reasons holds it. (SS, "## Sessions the server starts")
3. Session with no phase, on a project's page: sends the text and any pasted images as they are, in that project's folder; a concluded project has it too; where the folder is missing, the project could not be read, or it shares its progress and lists this machine as no one's, the page gives that reason instead. (SS, "## Sessions the server starts")
4. New project, on the home page: a session that sets up a keel project, asks what it needs and where the project is to go, and makes it there; the project is in the menu within a minute, with Start beside its next item; the session runs in an empty folder of its own and does none of the project's work; expect several permissions. (SS, "## Sessions the server starts")
5. Where it runs: in the project's folder, or in the empty folder made for it, `%USERPROFILE%\.keel\dashboard\new-project\<session id>\`; none in any other folder; the server deletes that folder only when the session could not start. (SS, "## Sessions the server starts")
6. What it is told: for an item the server writes the first message, `start phase <id>`, `resume <id>`, `close out <workstream>` or `plan <workstream>`, so keel's gates run as in any session; with no phase, the operator's text; for a new project that text after `Start a new keel project. What I want to get done: `. (SS, "## Sessions the server starts")
7. A text that is only one of the four item messages is refused in both boxes. (SS, "## Sessions the server starts")
8. Each session is told that it runs in this page; one on an item or with no phase is told how the operator starts it again; one for a new project, that the operator goes on from the menu. (SS, "## Sessions the server starts")
9. A project already open in a session (this server's, an editor's or a terminal's) starts another only after a warning that names it and a confirm; a session a running process holds is never opened a second time. (SS, "## Sessions the server starts")
10. They end with the server: stopping it or closing its terminal ends every session it started, at once and mid-turn; work already in files stays. (SS, "## Sessions the server starts"; DB, "## Sessions the server starts"; DB, "## Stop it")
11. They use the account Claude Code is signed in with, and cost what any session costs. (SS, "## Sessions the server starts")
12. The server never changes a project's state itself; a session it starts does, through keel's gates. (DB, "## Working the page")
13. The server writes one file, its settings, and makes one empty folder for each new-project session: no state file, no project file, no log, no cache. (DB, "## Working the page")
14. The settings file, `%USERPROFILE%\.keel\dashboard\settings.json`: the last mode, model and effort, the order of the projects and the archived ones, and one line per session started (id, project, item, which of the four messages, the time; `plain` with no phase; `new` and no project for a new project); no text of a session, nor what started one. (SS, "## Sessions the server starts")
15. A settings file that cannot be read is left as it is, and nothing starts and no project is moved or archived until it is mended or removed. (SS, "## Sessions the server starts")
16. To keep an MCP server out of these sessions, add `"denyServers": ["<name>"]` to that file by hand. (SS, "## Sessions the server starts")
17. The server opens the transcripts of the sessions it started and of no other, to say what a stopped one was doing and show its conversation; what it reads is kept in memory only. (DB, "## Working the page")
18. Claude Code keeps the images it is sent in `%TEMP%\claude\<code>\<session id>\images\` and leaves them there. (SS, "## Sessions the server starts")
19. Panel rules: Enter sends, Shift+Enter a new line; a message sent while the session works is read when it gets to it; **Proceed with recommendation** is there only while the session waits for a reply. (SS, "## Sessions the server starts")
20. Deny refuses that one request and does not steer; to steer, press **Stop** and reply. Nothing is sent to a question until every question has an answer. (SS, "## Sessions the server starts")
21. **Stop** ends the turn and the session goes on; **End** ends the session with no second question, forced after ten seconds; **Close**, or closing the page, ends nothing; unsent text and images are lost when the page closes. (SS, "## Sessions the server starts")
22. Images: at most 20 per message, each PNG, JPEG, GIF or WebP, at most 10 MB each and 20 MB together; no text needed except for a new project; none while a question is open. (SS, "## Sessions the server starts")
23. Cache: one hour after the last response on a Claude subscription within its usage, five minutes otherwise; until a response says, the page takes five minutes and says so. (SS, "## Sessions the server starts")
24. After a stop, **Reopen** goes on with that session under its own id, in the bar's mode, model and effort; nothing is sent to it; a session ended with **End** can be reopened the same way; the same warning comes first where another session is open; only sessions in the settings file are looked at, and beside an item stands only its newest one. (SS, "## Sessions the server starts")
25. Known limit: a session cut off during a read-only tool call is said to have asked for that tool. (SS, "## Sessions the server starts")

The record:

26. A record holds no text of a session: no message, reply, title, command or result. (DB, "## The record of each session"; DB, before the first heading; SS, "## The record of each session")
27. The script that keeps the records is `${CLAUDE_PLUGIN_ROOT}/skills/keel-dashboard/wrappers/keel-sessions.ps1`; the session reader writes its records and only those. (DB, "## The record of each session"; DB, "## Working the page")
28. Why: Claude Code deletes a transcript after a while; the record outlives it. (SS, "## The record of each session")
29. The server runs the script by itself for every project that has a phase, so a session is recorded when the dashboard runs while its transcript is still there. (SS, "## The record of each session")
30. By hand, in the project's folder (PowerShell): read `status -Report` as JSON, join every phase id, then run `keel-sessions.ps1 -Project $state.project -Root $state.root -Phases $phases`. (SS, "## The record of each session")
31. `-Phases` must hold every phase of the project, delivered ones included, or the cost split is wrong. (SS, "## The record of each session")
32. The script prints every record as one JSON document; exit 2 names a bad argument, and nothing is written. (SS, "## The record of each session")
33. What a record holds: the session's times and days, how it was started, the accepted state-tool commands it ran (verb, phase, gate, time), its models, modes and efforts, context used, tokens, and cost at list price split by phase and by main thread and subagents. (SS, "## The record of each session")
34. It also keeps, and does not print, a short hash of the ids of each response counted (so a forked session's copies are not counted twice) and the name, size and time of each file read. (SS, "## The record of each session")
35. Where: `%USERPROFILE%\.keel\dashboard\sessions\<project>\`, one file per session, on this machine only; the script never deletes one. (SS, "## The record of each session")
36. Rates are in `prices.json` in the skill's folder, with source and date; a response with no rate is counted as unpriced, by model, and adds nothing; when rates change, sessions whose transcript is still there are priced again, the others keep their cost and date. (SS, "## The record of each session")
37. The cost is a little under Claude Code's own figure, which includes requests no transcript records; the script's header lists what else it cannot see. (SS, "## The record of each session")

## Part 3 - a document outside the project folder

No further file opened in this part. DOC names `keel-project-context` for the index rebuild command
("load that skill first if this session has not"); that file was already read in Part 1.

### Question 1 - how an external document is read for a project

1. The skill grounds a project in documents that live outside its folder: Google Drive files, exported statements, PDFs. (DOC, before the first heading)
2. It is dispatched by `keel-orchestrator` or `keel-plan-workstream` when a premise depends on a document nobody has read. (DOC, before the first heading)
3. Read-only: nothing is ever written back to Drive or any external store. (DOC, "# External documents"; DOC, "## Must not")
4. Read `keel.json` first; quarantine decides everything that follows. (DOC, "## Step 1 — quarantine decides everything that follows")
5. With `quarantine: false`: ordinary documents; read them, quote what matters, cite by document name and heading. (DOC, "### `quarantine: false`")
6. Load the deferred MCP tools by exact name: `ToolSearch: select:mcp__claude_ai_Google_Drive__search_files,mcp__claude_ai_Google_Drive__read_file_content,mcp__claude_ai_Google_Drive__get_file_metadata,mcp__claude_ai_Google_Drive__list_recent_files`. (DOC, "## Step 2 — load the tools")
7. If the connector is unavailable, say so and stop; do not describe what the document probably contains; an unread document is an unknown, and recording it as one is correct work. (DOC, "## Step 2 — load the tools"; DOC, "## Must not": "Describe a document you could not open")
8. Local files need no MCP; read them directly. (DOC, "## Step 2 — load the tools")
9. Find before reading; searching is cheap, reading a 200-page PDF into context is not. (DOC, "## Step 3 — find before you read")
10. First, search by name and date range to find candidates. (DOC, "## Step 3 — find before you read")
11. Second, read metadata (name, modified date, size, owner) to choose. (DOC, "## Step 3 — find before you read")
12. Third, read the file, and only the part needed. (DOC, "## Step 3 — find before you read"; DOC, "## Must not": "Read a whole document when a section answers the question")
13. For a large document, say which part was read. (DOC, "## Step 3 — find before you read")
14. Every extraction is recorded, with what was read and what was not (see question 3). (DOC, "## Step 4 — record the extraction"; DOC, before the first heading)

### Question 2 - what changes when the project has quarantine on

1. Redaction happens at extraction, not at rendering (charter P23). (DOC, "### `quarantine: true`"; DOC, "## Must not": "Redact at render time")
2. Wrong order: read the document, put it in the project, redact when reporting. Right order: read the document, extract only what the project needs, already redacted; the raw document never enters the project folder. (DOC, "### `quarantine: true`")
3. Reason: redacting at render time leaves an unredacted fact in a file, and files get committed, copied and pasted; redacting at extraction means the unredacted version never exists downstream. (DOC, "### `quarantine: true`")
4. The raw document lives in `%USERPROFILE%\.keel\quarantine\<project>\`, outside every git repo; a download goes there. (DOC, "### `quarantine: true`")
5. It never goes in the project folder, not even temporarily, not even in `private/`. (DOC, "### `quarantine: true`"; DOC, "## Must not")
6. The raw document never enters the project folder or a git repo. (DOC, before the first heading)
7. An extraction is useful, checkable and carries no identifier; the example keeps the raw statement line in quarantine and puts into the project a summary with `Source: quarantine/tax-returns/2023-statements.pdf`. (DOC, "### `quarantine: true`")
8. If the extraction cannot be made useful without the identifier, that is a finding: say so and let the human decide. (DOC, "### `quarantine: true`")
9. The record's `Extracted:` line holds the facts redacted at extraction, and its `Source:` line can name a quarantine path. (DOC, "## Step 4 — record the extraction")
10. Do not quote identifiers out of a quarantined project into chat, a signal, a tracker card or a committed file. (DOC, "## Must not")

### Question 3 - what an extraction records, and what an absence needs

1. Every extraction produces a written record, either in the phase's `grounding.md` or as a file in the project's `reference/`. (DOC, "## Step 4 — record the extraction")
2. `Source:` the document name, modified date, and where from: Drive folder, local path or quarantine path. (DOC, "## Step 4 — record the extraction")
3. `Read:` which parts: pages, sections, sheets. (DOC, "## Step 4 — record the extraction")
4. `Not read:` what was skipped, and why it does not bear on this. (DOC, "## Step 4 — record the extraction")
5. `Extracted:` the facts, redacted at extraction if quarantine is on. (DOC, "## Step 4 — record the extraction")
6. `Not read:` is not a formality: an inventory whose gaps are unstated reads as complete, and a gap is a premise nobody will check (charter P7). (DOC, "## Step 4 — record the extraction")
7. If the extraction lands in `reference/`, rebuild the index with the command under "Rebuilding the index" in `keel-project-context`, loading that skill first if the session has not; only that skill can give the path to `keel-index.ps1`. (DOC, "## Step 4 — record the extraction")
8. A document that could not be opened is recorded as unread, an unknown. (DOC, "## Step 2 — load the tools"; DOC, "## Must not")
9. An absence claim needs a positive control: show that the same search does find a category known to be present. (DOC, "## Absence claims need a positive control"; DOC, "## Must not": "Claim an absence without a positive control")
10. Without it, "not found" may only mean "not searched properly": a scanned PDF with no text layer returns nothing for every query. (DOC, "## Absence claims need a positive control")

## Part 4 - projecting a plan onto a tracker

No further file opened in this part. TR points at two sections of `keel-orchestrator/SKILL.md` by name
("Text that leaves the project names no one, and marks what the session proposed", and "Whether to ask, or
to act and report — reversibility decides") without saying when to read that file. Answered from TR
alone, so what those two sections hold is not given here: TR itself does not state it.

### Question 1 - what is projected onto a tracker, and what never is

1. The skill projects a project's plan onto its chosen tracker (Trello, Jira or GitHub Projects) and reads it for triage. (TR, before the first heading)
2. It is dispatched by `keel-orchestrator` or `keel-close-workstream`; the tracker is declared in `keel.json`, never guessed. (TR, before the first heading)
3. The files are the authority and the tracker is a projection (charter P10); nothing is decided on a board; the tracker exists for seeing where a project stands without opening a laptop. (TR, "# Tracker projection")
4. Which tracker is read from `keel.json`: `"tracker": { "kind": "none|trello|jira|github", "ref": "<board id / project key / project number>" }`. (TR, "## Step 1 — which tracker, if any")
5. `kind: none`: nothing to do; say so in one line and stop; it is the default and common case; do not offer to set one up unless asked. (TR, "## Step 1 — which tracker, if any")
6. `ref` null with a kind set: the board is not created yet; offer to create it, previewing the exact name, and write the `ref` back into `keel.json` once it exists; never guess a board from a name that looks right. (TR, "## Step 1 — which tracker, if any")
7. The projection is lossy on purpose, because keel's tree is deeper than any tracker's model. (TR, "## Step 3 — what gets projected")
8. A project: a board in Trello, a project in Jira, a project in GitHub Projects. (TR, "## Step 3 — what gets projected")
9. An epic, at any depth: a label or nothing in Trello, an epic in Jira, a field value in GitHub Projects. (TR, "## Step 3 — what gets projected")
10. A workstream: a card in Trello, a story in Jira, an item in GitHub Projects. (TR, "## Step 3 — what gets projected")
11. A phase: a checklist item on that card in Trello, a subtask in Jira, a sub-issue or a checklist in GitHub Projects. (TR, "## Step 3 — what gets projected")
12. A goal: nothing, in all three. Goals are not projected; goal coverage is answered by `keel-state.ps1 goal-coverage`. (TR, "## Step 3 — what gets projected"; TR, "## Must not": "Project goals")
13. Deep epic nesting flattens; say so when it does; do not invent a hierarchy the tracker cannot hold. (TR, "## Step 3 — what gets projected"; TR, "## Must not": "Invent hierarchy")
14. Never projected under `quarantine: true`: anything identifying: account numbers, names of individuals, amounts, or anything lifted from a quarantined document. A card may say "W1.1 - retrieve three missing 2023 statements". (TR, "## Quarantine"; TR, "## Must not"; TR, before the first heading)
15. Never in a card's text: a person's name. A stored wait's "who" is projected as a role, such as `the accountant`, or left out. (TR, "## Step 4 — every write is previewed")
16. Never: a board, list or card the human did not ask for. (TR, "## Must not")
17. Never a pasted long spec summary on Trello: link to the file, since `desc` is capped. (TR, "## Measured API limits")

### Question 2 - how a card is written and read

1. The MCP tools are deferred; load them by exact name before any call. (TR, "## Step 2 — load the tools")
2. Trello ToolSearch query: `select:mcp__claude_ai_Trello__trelloReadBoard,mcp__claude_ai_Trello__trelloWriteCard,mcp__claude_ai_Trello__trelloReadList,mcp__claude_ai_Trello__trelloWriteList,mcp__claude_ai_Trello__trelloSearch`. (TR, "## Step 2 — load the tools")
3. Jira and GitHub: search by keyword; do not assume a tool name that has not appeared in a listing. (TR, "## Step 2 — load the tools")
4. If the tools are not available (the connector is not authorised in this session), say so and stop; do not describe what would have been done as though it happened. (TR, "## Step 2 — load the tools"; TR, "## Must not": "Claim a write happened")
5. Every write is previewed: show the exact final text and the exact destination (board, list, position) and wait for explicit confirmation (charter P6). (TR, "## Step 4 — every write is previewed"; TR, before the first heading)
6. A preview that summarises is not a preview. (TR, "## Step 4 — every write is previewed")
7. The preview's shape in the example: a `CREATE card on board "<board>" -> list "<list>"` line, then `Title:` and `Desc:`, the description carrying `Goals:`, `Spec:` with the spec's path, and `Phases:` with each phase's actor, wait and review date. (TR, "## Step 4 — every write is previewed")
8. Card text names no one: a wait's "who" is a role or left out; where the card has a field that exists to hold a person, such as an assignee, the name goes in that field, never in the text. (TR, "## Step 4 — every write is previewed")
9. The rest of a card's text follows "Text that leaves the project names no one, and marks what the session proposed" in `keel-orchestrator/SKILL.md`. (TR, "## Step 4 — every write is previewed")
10. Uncertainty defaults to SKIP, never CREATE; "I'll make these and you can delete the wrong ones" is the failure the rule exists for. (TR, "## Step 4 — every write is previewed"; TR, before the first heading)
11. Under quarantine, redaction happens as the card is composed, not as it is reviewed (charter P23); a tracker is a cloud SaaS and a card cannot be unsent. (TR, "## Quarantine")
12. A write needs an exact preview and explicit confirmation, beyond what "Whether to ask, or to act and report — reversibility decides" in `keel-orchestrator/SKILL.md` permits to be performed and reported. (TR, "## Must not")
13. Reading is safe and needs no confirmation; it is useful for "what did I write on that card" and for spotting drift between the projection and the files. (TR, "## Reading the tracker")
14. Report drift; do not silently fix it. A card that disagrees with the spec is a finding: the projection is stale, or someone edited the board expecting it to be authoritative; say which you think it is and let the human decide (charter P10). (TR, "## Reading the tracker")
15. A card is never read back as truth: a card's title, list or description does not say what a phase is, what its scope says, or whether it is delivered; phase state comes from `keel-state.ps1 status`, scope from the spec. (TR, "# Tracker projection"; TR, "## Must not": "Read a card as truth")
16. Trello specifics that shape a write: the MCP has no comment action; `desc` is capped at 2048 characters and a longer one is silently truncated, so link to the file. (TR, "## Measured API limits")
17. Jira specifics: creating an issue needs the project's field metadata; discover it, do not assume field ids. (TR, "## Measured API limits")
18. GitHub Projects specifics: it requires the Projects toolset, a separate scope from repo access. (TR, "## Measured API limits")

### Question 3 - what limits and prohibitions apply

Limits:

1. The limits are dated 2026-08-17; re-check before relying on one, since the file holds slow knowledge and these move. (TR, "## Measured API limits")
2. Trello, free plan: 10 boards per Workspace (unlimited Workspaces), unlimited cards, 250 automation runs a month. (TR, "## Measured API limits")
3. Trello: the MCP has no comment action. (TR, "## Measured API limits")
4. Trello: `desc` is capped at 2048 characters; a long spec summary is silently truncated, so link to the file. (TR, "## Measured API limits")
5. Jira, free plan: unlimited projects and issues, 10 users, 2 GB storage. (TR, "## Measured API limits")
6. Jira: creating an issue needs the project's field metadata; discover it. (TR, "## Measured API limits")
7. GitHub Projects: 50,000 items per project. (TR, "## Measured API limits")
8. GitHub Projects: requires the Projects toolset, a separate scope from repo access. (TR, "## Measured API limits")
9. The tracker's model is shallower than keel's tree: deep epic nesting flattens and goals have no place. (TR, "## Step 3 — what gets projected")

Prohibitions:

10. Do not read a card as truth. (TR, "## Must not"; TR, "# Tracker projection")
11. Do not write without an exact preview and explicit confirmation, beyond what the named section of `keel-orchestrator/SKILL.md` permits. (TR, "## Must not")
12. Do not project a quarantined project's identifying detail. (TR, "## Must not"; TR, "## Quarantine")
13. Do not create a board, list or card the human did not ask for. (TR, "## Must not")
14. Do not project goals. (TR, "## Must not")
15. Do not invent hierarchy the tracker cannot represent. (TR, "## Must not")
16. Do not claim a write happened when the MCP tools were unavailable. (TR, "## Must not")
17. Never guess the tracker, or a board from a name that looks right. (TR, before the first heading; TR, "## Step 1 — which tracker, if any")
18. Do not offer to set a tracker up unless asked, when the kind is `none`. (TR, "## Step 1 — which tracker, if any")
19. Do not assume a tool name that has not appeared in a listing. (TR, "## Step 2 — load the tools")
20. Do not preview by summary. (TR, "## Step 4 — every write is previewed")
21. Do not put a person's name in a card's text. (TR, "## Step 4 — every write is previewed")
22. Do not create under uncertainty: SKIP. (TR, "## Step 4 — every write is previewed")
23. Do not silently fix drift. (TR, "## Reading the tracker")
24. Do not decide anything on a board. (TR, "# Tracker projection")
25. Do not redact a card at review time: redact as it is composed. (TR, "## Quarantine")
