# W109.1 plan - decompose epic E5

Written 2026-12-27; rewritten the same day after plan review round 1 (11 findings) and three
further answers from the operator. W109.1 is a kind `plan` phase of the planning workstream W109,
under epic E5 ("keel's design reassessed, then run on other AI models and by voice"). It has no spec
and no phase prompt: its brief is the operator's ask, recorded in `grounding.md`, and its record
will be the epic document. The measurements it rests on, and the keep, adapt or drop mark of each
part of the design, are in `grounding.md` and `investigation.md` (section 6) beside this file.

Two dispatch closes named `investigation.md` in this phase folder as written while a helper was out
(advisor 2, plan reviewer round 1). This session wrote it both times: first when the file was
created, then when section 6 was added. No helper wrote it.

## Fixed checks - W109.1, a planning workstream's phase

- **W109.1-C1** - every area has a done-means, goals and a blocked-by;
- **W109.1-C2** - every goal is claimed or declared UNADDRESSED;
- **W109.1-C3** - every registered area has an order and its needs;
- **W109.1-C4** - the ledger and the state agree both ways.

## What the operator decided on 2026-12-27

Seven questions were put to the operator, Yasin Khan (p-3f0f), one at a time, each with its options
and a recommendation. Their answers, in their own words:

1. How far the redesign may go: "trim first, measure the gates, then decide on them" (option A,
   whose text said the planned W100 folds into the trimming).
2. Whether the state tool runs beyond Windows: after asking which language would be best and what a
   rewrite buys over running on PowerShell 7, "I'm sold when you said structured interface, I think I want the
   re-write. In the most optimal, properly structured way." (option C, in place of the recommended option A).
3. Which other AI tools, how deeply: "proceed with recommendation" (option A: one tool first,
   OpenAI's Codex CLI, to the by-hand depth, keel's skills made tool-neutral, a real phase run
   through it and checked by a fresh verifier, more decided from the result). The question showed
   charter decision C6 (fewer, fuller builds) beside the options.
4. Which voice route: "proceed with recommendation" (option A: a keel voice bridge, Telegram first,
   built so WhatsApp can be added). The question carried one default proposed by this session and
   not overruled: an act that cannot be undone is never approved by voice.
5. What the bridge may send (asked after the plan review): "proceed with recommendation" (option A:
   the actual question for a project without quarantine; for a project with quarantine on, only a
   notice that a project named by its code needs the operator, and no spoken content taken in for
   it; speech recognition and speech output on the operator's computer only; each project off until
   switched on; the voice workstream claims goal G4).
6. Whether WhatsApp is built in from the start (asked after the plan review, with charter decision
   C6 shown): "proceed with recommendation" (option A: Telegram and WhatsApp in the one voice
   workstream, one trial of the whole at the end).
7. The order, and whether anything waits on work already open (asked after the plan review, with
   the order chosen on 2026-12-08 shown): "I don't want to wait for my dashboard trial, I'd rather
   have these features built first and then trial the entire solution as one cohesive piece." The
   question asked them to name any dependency on W94, W95 or the trial that had been missed; they
   named none.

## The areas

Eight areas. Four are registered as workstreams by this phase, three wait for a result and stay
`NOT-DECOMPOSED`, and one is excluded.

| # | Area | Status | Done means | Goals | Blocked by |
|---|---|---|---|---|---|
| 1 | What every session carries, cut down: skills split so a session loads only the part it needs, lighter specs and records, helpers started lean, the eleven confirmed reports W100 already holds, and each gate's cost measured | `W100` | Over three whole-phase sessions run after it ships, keel's own text entering the main conversation (skill bodies, loaded and carried across a compaction, plus state tool output, measured as `investigation.md` section 1 measured them) averages 268 KB a session or less, against the six-session baseline of 402 KB; a table of cost per gate exists for those three sessions; each of the eleven reports is resolved | G2, G3 | nothing |
| 2 | The state tool rewritten: one cross-platform program in modules, short output by default, the structured interface assessed first, the same behaviour the suites hold today, and no project in flight stranded | `W110` | Every command the tool has today gives the same result from the new tool on Windows, Linux and macOS, shown by the ported suites passing on all three; a project planned under the old tool carries on under the new one with nothing re-entered; the old tool is removed from the repo | G1, G5 | nothing |
| 3 | Other AI tools, first step: keel's skills made tool-neutral and OpenAI's Codex CLI supported to the by-hand depth | `W111` | In Codex CLI on Windows, one real phase of a scratch keel project is taken through all eight gates with keel's skills, helpers and hooks, and a fresh verifier's report states, gate by gate, whether the gate held | G2, G5 | W100 and W110 |
| 4 | Voice: a bridge on the operator's computer, with Telegram and WhatsApp as destinations | `W112` | A voice note sent to a private bot starts or continues the right work in the right project through the dashboard's runner; when a session needs the operator a voice note with its question arrives and a spoken or typed reply answers it; a project with quarantine on sends only a notice naming it by its code and takes no spoken content in; no audio or text leaves the computer for a hosted speech service; a project the operator has not switched on sends nothing; an act that cannot be undone is announced by voice and approved only typed or at a screen; on WhatsApp the same holds inside its 24-hour window and a text notice is sent outside it | G1, G2, G4 | nothing |
| 5 | The gates and the session shape reconsidered, from area 1's cost per gate | `NOT-DECOMPOSED` | set when it is decomposed, at W109.2 | G2, G3 | area 1 (W100) |
| 6 | More AI tools and deeper support: Google's Antigravity CLI, xAI's Grok Build, opencode and local models; sessions driven from the dashboard; another model as reviewer or verifier | `NOT-DECOMPOSED` | set when it is decomposed, at W109.2 | G5 | area 3 (W111) |
| 7 | The rest of keel's PowerShell: the index script, the dashboard server and runner, the repo's hooks, commit check and suites | `NOT-DECOMPOSED` | set when it is decomposed, at W109.2 | G5 | area 2 (W110) |
| 8 | Claude's own phone app as a second way in (a front door for sessions started by Remote Control) | `EXCLUDED` | - | - | - |

- The baseline in row 1 is taken from `investigation.md` section 1: skill bodies loaded 1,313,040
  bytes, carried across a compaction 576,599, state tool output 522,784 (alone 473,994, with a suite
  48,790), over six sessions, which is 2,412,423 bytes or 402,071 a session; a third lower is
  268,047. (Corrected after verify round 1, which found the 48,790 left out.) The threshold, a third lower, is this session's proposal;
  W100's own planning may tighten it and may not loosen it without the operator.
- Rows 5 to 7 are `NOT-DECOMPOSED`: the procedure asks for a done-means of each area taken on in a
  session, and these are not taken on until the result each waits for exists. Their cells say so.
- Row 8 is excluded on the operator's answer to question 4: they chose the bridge alone (option A)
  where the bridge with the front door (option D) was offered beside it.
- WhatsApp is inside row 4, on the operator's answer to question 6, and is not a row of its own.
- The assessment itself is not an area of work to come: it is this phase's own output, in
  `investigation.md`, and the epic's session log says so.

Not enumerated: what the other keel projects on this machine cost, since only keel's own sessions
were read; the frozen private records; any AI tool other than the five advisor 2 read.

## Order and needs proposed

Order today (`keel-state.ps1 order`, 2026-12-27): W109, W107, W94, W95, W100.

Proposed, on the operator's answer to question 7: W109, W100, W110, W111, W112, W107, W94, W95.

- W100, W110, W111 and W112 run first, in the operator's stated order: debt removal, then the
  features.
- W107's one open phase, W107.2, is the operator's trial of the dashboard. On their answer it moves
  behind the features and gains a need on W112, so that `status` does not name it until the voice
  workstream is delivered. Whether W112's own closing trial and W107.2 become one phase is for
  W112's planning.
- W94 and W95 follow the trial. This is this session's reading of the operator's answer, which
  chose the features first and did not name W94 or W95; it amends the order they chose on
  2026-12-08 (`record/W101/W101.1-triage.md`, option A), which had W94 and W95 ahead of W100. It is
  shown again at the human gate.
- Needs. W111 needs W100 and W110: W111's whole content is rewording the skills that W100
  restructures, and the commands those skills name are the ones W110 replaces (the state tool is
  named 129 times across 18 skill and template files, plan review round 1, re-taken below). W110
  needs nothing: its edits to the skills are confined to the lines that name commands, so it can
  run before or after W100, and its place after W100 is order, not need. W112 needs nothing: it
  calls the dashboard's runner as it stands.
- W109.2, a second planning phase of W109, is registered needing W100 and W111 (and so W110, which
  W111 needs), to decide areas 5, 6 and 7 from their results.

Re-taken by this session: `grep -ro -E 'keel-state\.ps1' plugins/*/skills --include=*.md | wc -l`
printed 129; control, the same command with the pattern `keel-nosuch\.ps1`, printed 0.

## The epic's decisions, as they will be written

| ID | Decision | Who decided |
|---|---|---|
| D1 | Trim what every session carries first, measure each gate's cost, and decide on the gates only then. The eight gates stay until that decision. | Decided by the operator, question 1, in their own words |
| D2 | The state tool is rewritten, cross-platform and properly structured, in place of staying on Windows or being made to run on PowerShell 7. | Decided by the operator, question 2, in their own words |
| D3 | The rewrite is planned in Python with the standard library only, and assesses a structured interface before anything else; W110's planning confirms both against the machines keel is used on. | Proposed by the planning session; told to the operator on 2026-12-27, who raised no objection |
| D4 | Other AI tools start with one, OpenAI's Codex CLI, to the by-hand depth, with keel's skills made tool-neutral and a verifier-checked run of a real phase; more tools and deeper support are decided from that result. | Decided by the operator, question 3, approving option A with charter decision C6 shown |
| D5 | Voice is a bridge on the operator's computer with Telegram and WhatsApp as destinations, built in one workstream and trialled once. | Decided by the operator, questions 4 and 6, approving option A of each |
| D6 | An act that cannot be undone is never approved by voice: it is announced by voice and approved typed or at a screen. | Proposed by the planning session inside question 4, and not overruled |
| D7 | The bridge sends a session's actual question only for a project without quarantine; a project with quarantine on sends a bare notice naming it by code and takes no spoken content in; speech runs on the operator's computer only; every project is off until switched on. | Decided by the operator, question 5, approving option A |
| D8 | W100 is the trimming workstream. It keeps its number, its eleven reports and its place at the project root, and its title is widened. | Proposed by the planning session, following D1, whose option text said W100 folds in |
| D9 | E5's four workstreams run first; the dashboard trial (W107.2) follows them, so the whole is trialled as one piece; W94 and W95 follow the trial. Amends the order of 2026-12-08. | Decided by the operator, question 7, in their own words; the place of W94 and W95 is the planning session's reading |
| D10 | W111 needs W100 and W110. No other need is declared, on W94, W95 or the trial or between the rest. | Proposed by the planning session; the operator was asked to name any other and named none |
| D11 | Claude's own phone app as a second way in is left out. | Decided by the operator, question 4, choosing option A over option D |

The epic's "done" is the four registered rows' done-means holding together, with areas 5 to 7
decided. Its scope boundary: nothing here changes a keel project other than keel; the gates do not
change in this epic until area 5 is decided; no tool beyond Codex CLI is supported until area 6 is.

## Changes

1. `plan/epics/E5_design-reassessed-other-models-voice.md` - new: the epic document, from
   `plugins/keel-workflow/skills/keel-plan-epic/templates/EPIC_TEMPLATE.md`, holding the ledger, the
   manifest, decisions D1 to D11 as above, the open question (which of ChatGPT, Gemini and Grok the
   operator pays for) and the session log.
2. `reference/INDEX.md` - rebuilt once, after the epic document is written.
3. `progress/phases/W109.1/artifacts/act-log.md` - new: `Done by: claude`, the date, and the files
   produced.
4. State, written only through `keel-state.ps1` at the enact step, after the operator approves the
   rows at the human gate, in this order:

   ```
   revise-workstream -Id W100 -Title "What every session carries, cut down: the skills sized to their readers with the rules for checks and controls weighed in, lighter records, lean helpers, and each gate's cost measured"
   revise-phase -Phase W100.0 -Scope "Plan W100 - What every session carries, cut down: the skills sized to their readers with the rules for checks and controls weighed in, lighter records, lean helpers, and each gate's cost measured"
   add-workstream -Id W110 -Title "The state tool rewritten: cross-platform, in modules, short output, a structured interface assessed first" -Parent E5 -Goals G1,G5
   add-workstream -Id W111 -Title "Keel's skills made tool-neutral, and OpenAI's Codex CLI supported by hand" -Parent E5 -Goals G2,G5 -Needs W100,W110
   add-workstream -Id W112 -Title "Keel by voice: a bridge on the operator's computer, to Telegram and WhatsApp" -Parent E5 -Goals G1,G2,G4
   add-phase -Phase W109.2 -Kind plan -Scope "Decide the three areas of epic E5 that waited for a result: the gates and session shape, from W100's cost per gate; more AI tools and deeper support, from W111's verified run; and the rest of keel's PowerShell, from W110's rewrite" -Actor agent -RunOrder 2 -Needs W100,W111
   revise-phase -Phase W107.2 -Needs W112
   order -Set W109,W100,W110,W111,W112,W107,W94,W95
   ```

   `add-workstream` creates each new workstream's planning phase (W110.0, W111.0, W112.0) and
   places it; `order -Set` then states the whole order. W100 stays at the project root, where it
   was registered on 2026-12-03, because no verb changes a workstream's parent; the ledger says so
   in W100's row. The epic's goals in the state stay G1, G2 and G5.
5. At the record gate, in this order: `delivery-record.md` in the phase folder; one line in the epic
   document's session log pointing at it; a handoff under `plan/handoffs/` if `status` names a next
   item with no brief; then `reference/INDEX.md` rebuilt, after the last of those writes; then one
   commit of all of them.

Nothing under `plugins/` or `scripts/` changes in this phase.

## How each check is met and how it could fail

- **C1.** In the epic document's ledger, each of the four registered rows (W100, W110, W111, W112)
  has a done-means that names an observable outcome a reader could find false (row 1 a byte
  threshold, a table and eleven resolutions; row 2 suites passing on three systems and a removed
  file; row 3 a verifier's gate-by-gate report; row 4 the behaviours listed), at least one goal, and
  a blocked-by. The three `NOT-DECOMPOSED` rows each have goals and a blocked-by, and a done-means
  cell that says it is set at decomposition; the `EXCLUDED` row has its reason and who decided. It
  fails if a registered row's done-means is empty or names nothing observable, or any row lacks a
  goal or a blocked-by it should have.
- **C2.** After enact, `keel-state.ps1 goal-coverage` lists W110 under G1 and G5, W111 under G2 and
  G5, W112 under G1, G2 and G4, and W100 still under G2 and G3, each as its ledger row says, and
  prints no goal `UNCLAIMED` (G6 stays declared UNADDRESSED). It fails if a new workstream is
  missing from a goal its row names, or listed under one it does not.
- **C3.** After enact, `keel-state.ps1 order` prints W109, W100, W110, W111, W112, W107, W94, W95 in
  that sequence, and `tree` prints `needs: W100, W110` on W111. It fails if a registered area has no
  place, a different place, or W111 lacks either need.
- **C4.** Both ways. Every `W<n>` token in the ledger is a delivery workstream in `tree` whose title
  is the one the epic's manifest gives for it, word for word, and whose goals are the ledger's. And every unfinished delivery workstream under E5 in `tree` is a ledger
  row. Two things are stated and are not exceptions to hide: W109 is E5's planning workstream, which
  plans areas and is not one, so it is no ledger row; and W100's node sits at the project root, not
  under E5, which the ledger's row for it says in words. It fails on a title or goals mismatch, a
  ledger token with no node, or a delivery workstream under E5 with no row.

C2, C3 and C4 read the state after the enact step. A verifier before enact checks them against the
commands in Changes item 4, and reports them as not yet observable in the state; the delivery record
answers each from the live state.

## Numbers allocated

Highest workstream node on disk is W109 (`ls progress/nodes`, 2026-12-27), so the new ones are
W110, W111 and W112. Highest epic is E5.
