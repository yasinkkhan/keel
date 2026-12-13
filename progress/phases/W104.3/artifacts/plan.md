# W104.3 plan - the project page and the release

Phase W104.3 of W104 (a read-only local web dashboard). The spec is
`plan/workstreams/W104_read-only-local-web-dashboard.md`, section 5, phase W104.3, amended by D14
(decided by the operator at this phase's investigate gate, 2026-12-13: `status -Report` gains `me`
and `people`). Its checks W104.3-C1 to W104.3-C12 are the checks, and this plan answers each. Facts
it rests on are in `grounding.md` and `investigation.md` beside it.

## Changes

### 1. The state tool: `me` and `people` in `status -Report` (D14)

`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`:

- `Write-StatusReport` gains two parameters and two fields, written after `unowned` and before
  `unfinished`:
  - `me`: in a project that shares its progress and where `Get-SpMe` finds exactly one person for
    this machine, `{ id, name }` of that person; otherwise `null` (a one-person project, a machine
    no person file lists, or one two list).
  - `people`: in a project that shares its progress, every person file's `{ id, name }`, sorted by
    id (from `$script:SpCtx[<slug>].People`, which the arm already loaded); otherwise `[]`. No
    machine codes are carried.
- Both call sites pass them: the early exit for a project with no phases and no order, and the end
  of the arm. `$stMe` is set before both (the shared block above the early exit).
- The verb list's `status -Report` sentence names the two fields ("who this machine is and every
  person"). No line `status` or `status -Actionable` prints changes.
- No new parameter, no new verb, no change to `status -Json` or `list -Json`.

### 2. The server, `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1`

- `Use-KdReport` keeps, besides what it keeps now, a project model built from the report and
  nothing else: `shared`, `concluded` (from `state.status`), `me`, `people`, `next`, `others`,
  `unowned`, the goals (`id, text, status`), the nodes (`id, role, kind, parent, goals, needs ids,
  order, title, status, groups`), the phases (`id, ws, scope, actor, kind, runOrder, stage, owner,
  needs ids, continues, waitingOn, due, hasPrompt`, and `verdicts`: each of the eight gates' recorded
  verdict, read from the stored state's gate entries), and `unfinished` (`id, next, reasons`). It
  keeps the report's `root`, each phase's `promptPath` and the `folders` map on the server only, for
  the document route; they are never sent to the page.
- `GET /api/project?name=<project>`: that project's model and its merged actionable entries (the
  same remote-top + local + remote-bottom merge `/api/overview` sends), `Cache-Control: no-store`,
  the key required as on every `/api/` path. An unknown or missing name is 404; a project whose
  root is missing or not yet read answers with what it has and `read: false`.
- `GET /api/doc?project=<name>&phase=<id>&doc=<plan|prompt>`: the text of one document of one
  phase, as JSON `{ project, phase, doc, exists, text }`, `no-store`, the key required.
  - `doc` other than `plan` or `prompt`: 400. `phase` not matching `^[A-Za-z0-9]+(\.[A-Za-z0-9]+)*$`
    (so no `\`, `/`, `:` or `..`): 400. `project` unknown, or `phase` not a phase of that project's
    last report: 404.
  - `plan`: the file `plan.md` in the folder the report's `folders` names for that phase, and no
    other. `prompt`: the phase's stored `promptPath`, relative to the project's root or absolute,
    refused (404) unless its full path lies inside the project's root (full paths compared with a
    trailing separator); a phase with no `promptPath` answers `exists: false`. Measured 2026-12-13
    over the six projects on this machine whose root exists (scratch `prompt-paths.ps1`, reading each
    with `status -Json`): 183 stored prompt paths, 0 absolute, 183 relative; the absolute form is
    still served when it lies inside the root, so D10's "at its stored promptPath" holds either way.
  - A missing file answers 200 with `exists: false` and empty text. A file over 1 MiB answers its
    first 1 MiB and `truncated: true`. Read with `[System.IO.File]::ReadAllBytes` as UTF-8.
  - These two are the only files the server opens besides its own three static files.
- The comment block at the top names both routes and the two document reads.

### 3. The page, `plugins/keel-surfaces/skills/keel-dashboard/web/`

`app.js`, `app.css`, `index.html`. Every text from a project goes in with `textContent` or
`createTextNode`; SVG with `createElementNS`; no `innerHTML`, `outerHTML`, `insertAdjacentHTML` or
`document.write` anywhere.

- **Routing by fragment.** `#p=<project>` opens the project view; `#p=<project>&ph=<phase>` opens it
  with the side panel on that phase (the deep link). The key is read from `k=` anywhere in the
  fragment, kept in session storage, and the fragment is rewritten without it, keeping `p` and `ph`.
  No fragment: the home view, as today. A menu name links to `#p=<name>`; the header title links home.
  `hashchange` re-renders. While the project view is open the page polls `/api/project` every 2 s
  (and `/api/overview` for the menu, as today).
- **Project view (`#project`)**, top to bottom:
  - the project's name and title; for a shared project where `me` is null, the line "This machine is
    not registered as a person in this project, so the next item shown is the whole project's."
    (`#not-registered`); for a shared project with `me`, "You are <name>." (`#me`);
  - **Needs you** (`ul#project-attention`, one `li.entry` per merged actionable entry, with
    `data-kind`, the remote read time as on the home list) (R1);
  - **Next** (`#next-items`): this person's next item marked "your next" (or "next" in a one-person
    project or when `me` is null), and one line per `others` entry: "<name>: <text>" with
    `data-person`; `unowned` items listed as such (R9);
  - **The tree (`#tree`)** (R2 to R4, R7, R8): **Goals**: one `li.goal[data-goal]` per goal with its
    text, status and the workstreams that claim it (`data-claimed-by`, ids joined by commas; a
    workstream claims a goal when it lists it and is not ABANDONED), "no workstream" when none.
    **Plan**: nodes nested by `parent` (root first; children of a node in ascending `order`, nodes
    with no order after, by id); each epic `li.node[data-node][data-role=epic]` with its groups line;
    each workstream `li.node[data-role=workstream]` with its kind badge "planning" when planning,
    its status, its needs, and its phases in run order (`runOrder` ascending, none last, then id).
    Each phase line `li.phase[data-phase]` carries `data-stage`, `data-kind` and `data-owner`, and
    shows: the id (a link opening the panel), a short name (`.short`: the scope up to its first `:`,
    `;` or ` - `, cut at 60 characters with an ellipsis), the stage, a kind badge (`.badge-kind`,
    "plan" or "re-plan"), eight gate marks (`.gate[data-gate][data-verdict]`, in gate order, the
    verdict's first letter or a dot), the owner (`.owner`: "owned by <name>" from `people`, the id
    when no name is known, "(you)" after this person's own; in a one-person project no owner), the
    "your next" / "next for <name>" marks (`data-your-next`, `data-next-of`), and each reason from
    `unfinished` as `.reason[data-reason]` ("needs W1.1", "held by re-plan W1.3", "waiting",
    "another person's", ...). A handed-over phase is shown finished (`data-finished=1`) with "->
    <successor>"; its successor shows "continues <id>". **Apart** (`#unplaced`): each unfinished
    phase whose reasons include `unplaced`, listed under "Not in the order", and not repeated in the
    plan.
  - **The lanes (`#lanes`)** (R5): one `div.lane[data-ws]` per workstream that holds phases or
    declares needs, in the tree's order; one `div.block[data-phase][data-actor]` per phase in run
    order, with the actor mark (`.actor`: "agent", "self", "external") and, for a phase whose reasons
    include `replan-hold`, `data-held=1` and "held by re-plan <id>". An SVG layer
    (`svg#arrows`) holds one `path.arrow[data-from][data-to][data-type]` per declared need: type
    `phase` for each id in a phase's `needs` (to the phase's block, from the needed phase's block or,
    for a workstream id, its lane), type `workstream` for each id in a workstream's `needs` (lane to
    lane). An arrow whose end is not on the page is kept with `data-missing=1` and drawn as a stub,
    so the count always equals the declared needs.
  - **Side panel (`aside#panel`)** (R6): opened by a phase id link or the deep link; shows the id,
    the full scope (`#panel-scope`), the prompt (`#panel-prompt`, `pre`, `data-exists`) and the plan
    (`#panel-plan`, `pre`, `data-exists`), each "No prompt file." / "No plan.md yet." when it does
    not exist, fetched from `/api/doc` each time the panel opens; a link to the phase
    (`a#panel-link`, `#p=<project>&ph=<phase>`) and a close button. A panel opened for one phase never
    shows another's text: each fetch is tagged with the phase id and a reply for any other is dropped.
  - **No Start.** Nothing on the page starts, stops or answers anything (R8). Every listener is
    attached to the one element it serves (no delegation from a container), so the suite can find
    every clickable element. The suite's selector, run with `Runtime.evaluate` and
    `includeCommandLineAPI: true`: every element that is `button, a, input, select, summary,
    [role="button"], [tabindex]`, or for which `getEventListeners` lists a `click`, `mousedown`,
    `mouseup`, `pointerdown`, `pointerup` or `keydown` listener, and whose text, value, title or
    `aria-label` matches `/\bstart\b/i`; plus every `[data-action]`. It must return nothing.
- `app.css`: layout for the view, the tree, the lanes (horizontal blocks, `position: relative`
  container under the SVG), the panel (fixed at the right), the badges and marks.
- `index.html`: an `aside#panel` and a `section#project` beside the home list; the header title as a
  link home. No inline script or style (the CSP allows none).

### 4. The suite, `scripts/test-dashboard.ps1`

- **The C7 clock (fold-in).** `Invoke-DhAct` sets `$script:DhActBodyDone = [DateTime]::UtcNow`
  straight after `& $DhBody` and before `Get-DhSnap`; C7's `$dhT0` is that time. The report line says
  which clock.
- **Rows of the first server session stay as they are**, so W104.2's 56 rows run unchanged against
  the same six fixtures. The row `C12-case-server-writes-nothing` moves to the end, after the second
  session, so it covers both.
- **An older wrapper, for unordered fixtures.** With the current wrapper the first `add-workstream`
  of a project places it, and every later one too, so no fixture built by it can be unordered (plan
  review round 1). The suite therefore extracts the wrapper at tag `v0.85.0` (`git archive`, the
  Windows `tar`, as `Get-RefWrapper` in `scripts/test-ordered-plan.ps1` does, refusing to run if that
  copy knows `order`) and runs a fixture's FIRST `add-workstream` through it; later workstreams, added
  by the current wrapper to a project that holds one and places nothing, stay unplaced until an
  `order -Set` places some. `Invoke-DhK` gains `-DhWrapper` and `-DhHome` (a second scratch home is a
  second machine, since `machine-code.txt` lives under it). GitHub's checkout fetches every tag
  (`fetch-depth: 0` in `.github/workflows/suites.yml`).
- **New fixtures, built after the first session's server and Edge stop, in one act** (so C12's
  windows see them as the suite's own). Every `add-workstream` passes `-Express`, so no `W<n>.0`
  appears unasked; each fixture's reasons are asserted by a HARNESS row from its report before any
  page row reads it, so a fixture that does not give what the rows assume fails loudly there.
  - `freason`, one-person, no git, unordered (first workstream through the old wrapper, nothing ever
    placed): W1 (G1) W1.1 order 1 with scope, prompt and `plan.md` holding the D13 marker and markers
    `kdpromptone`/`kdplanone` (prompt at `plan/prompts/W1.1-prompt.md`, registered with `revise-phase
    -PromptPath`; `plan.md` in the folder its report names); W2 (G1) W2.1 order 1 (a tie with W1.1),
    W2.2 order 2 `-Needs W2.1`, W2.3 with no run order, W2.4 order 3 waiting (`set-waiting`).
    Expected reasons: tie, phase-need, no-run-order, waiting, lower-first.
  - `fplan`, shared, git, two persons, two clones of one bare origin (`fx\fplan-origin.git`, inside
    the scratch root), ordered with one workstream left out. In clone A (`fx\fplan`, home A): goals
    G1 and G2 (G2 claimed by nothing); W1 (G1, through the old wrapper) W1.1 (agent, order 1, prompt
    and `plan.md` with markers `kdpromptshared`/`kdplanshared`), W1.2 (self, order 2, `-Needs W1.1`),
    W1.3 (`-Kind replan`, order 3); epic E1 (`add-epic -Groups`), under it planning workstream W2
    (`-Kind planning`, no goals) with W2.1 `-Kind plan`; W3 (G1, `-Needs W1`) W3.1 (agent, order 1);
    W4 (G1) W4.1 (external, order 1); W5 (G1) with no phase yet; `order -Set W1,W2,W3,W5` (W4 left
    unplaced). Commit, `share-progress`, write W1.1's `plan.md` in its shared folder, commit, push.
    Clone B (`fx\fplan-b`, home B, `git config user.name 'Person Bee'`): `join`, commit, push; A
    pulls. From A: `revise-phase -Owner <B>` on W1.2 and W2.1, `set-stage W3.1 grounding`,
    `hand-over -Phase W3.1 -To <B> -Detail fixture` (W3.1b), `add-phase W5.1 -RunOrder 1`, commit
    (not pushed). B pulls the earlier push, adds W5.2 `-RunOrder 1`, commits, pushes; A pulls with
    `--no-edit` (a merge): W5.1 and W5.2 now share run order 1, which the wrapper would refuse from one
    writer (exit 92). Expected reasons, from A: replan-hold (W1.1, W1.2), phase-need (W1.2),
    another-person (B's), workstream-need (W3.1b), unplaced (W4.1), merge-clash (W5.1, W5.2),
    lower-first; `next` W1.3 (A's re-plan); `others` B. Person names 'Dashboard Suite' (A, the repo's
    name at share time) and 'Person Bee'.
  - `fnoone`, shared, git, no origin: one workstream and phase; B joins from home B in the same
    folder (repo name set to 'Person Bee' for it, then back); A runs `join -As <A> -Clear`, so this
    machine is registered as no one and its `me` is null.
  - The C12 quarantine file: `<scratch home>\.keel\quarantine\fquar\secret.md` holding marker
    `kdquarsecret`, written in the same act.
  - A HARNESS row checks that fplan's origin, like fshared's and fpush's, is a folder inside the
    scratch root before the second server starts with `KEEL_OUTWARD=allow`.
- **A second page server and Edge**, started after the fixtures; it shows nine projects. Rows:
  - `ME-case-registered` (fplan's report: `me.id` is A's person id, `me.name` 'Dashboard Suite'),
    `ME-case-people` (fplan's `people` names both persons with their names), `ME-case-not-registered`
    (fnoone: `me` null, `people` two), `ME-control-one-person` (freason: `me` null, `people` empty).
  - `C1-case-attention-equals-report` for each of the eight readable fixtures, navigating to
    `#p=<name>` and comparing the multiset of `kind|text` in `#project-attention` with the remote
    report's actionable entries; `C1-control-one-more-entry` (freason given an overdue due date: one
    more line).
  - `C2-case-tree-equals-state` (fplan): goals (ids, claimed-by sets, G2 unclaimed), nodes by parent,
    phases per workstream in run order, each line's id, short name (recomputed in the suite by the
    same rule), stage, kind badge, eight verdicts and owner name equal to the report's stored state
    and `people`; W3.1 finished with "-> W3.1b"; W4.1 in `#unplaced` and not in the plan;
    `C2-control-added-phase-appears` (`add-phase W4.2` on fplan, as an act, appears).
  - `C3-case-lanes` (fplan): block count per lane equals the workstream's phase count, arrow set
    `type|from|to` equals the declared needs (W1.2 <- W1.1 phase; W3 <- W1 workstream), actor marks
    equal actors, W1.1 and W1.2 `data-held=1`; `C3-control-need-removed` (`revise-phase W1.2 -Needs
    none`, an act: the arrow goes).
  - `C4-case-panel-one-person` (deep link `#k=<key>&p=freason&ph=W1.1` in the tab: panel shows the
    scope, `kdpromptone` and `kdplanone`), `C4-case-panel-shared` (fplan W1.1: `kdpromptshared`,
    `kdplanshared`), `C4-control-no-plan` (freason W2.2: `#panel-plan` `data-exists=0`, its text
    holds no marker of another phase).
  - `C5-case-reasons-equal-report` over freason, fplan and fone (and fdone, whose phase carries
    `concluded`): every unfinished phase's `.reason` kinds equal the report's; the union of kinds seen
    holds at least the eleven W104.1-C4's rows produce from fixtures: tie, phase-need, no-run-order,
    waiting, lower-first, replan-hold, another-person, workstream-need, unplaced, concluded and
    merge-clash (`unexplained`, which those rows reach only by editing a report, is not required). `C5-control-need-delivered` (Complete-Phase on freason
    W2.1, an act: W2.2 loses `phase-need` on the page).
  - `C6-case-owned-by-other` (fplan: W1.2, W2.1, W3.1b show "owned by Person Bee"),
    `C6-control-own-name` (W1.1, W1.3 show "owned by Dashboard Suite (you)"),
    `C6-case-not-registered` (fnoone: `#not-registered` present; fplan: absent),
    `C6-case-no-start` (the selector above returns nothing on the home view and on each project view
    the rows visit), `C6-control-start-selector-finds-planted` (the suite plants, in the live page, a
    `span` reading "Start" with a click listener attached by `addEventListener`, runs the same
    selector, expects exactly that one element, then removes it).
  - `C9-case-marks-equal-report` (fplan: `data-your-next` lines = {W1.3} = `next.id`; `data-next-of`
    lines for B = the `others` entry's ids that are on the page, W2.1, and "Person Bee" named in
    `#next-items`); `C9-control-next-moves` (Complete-Phase on fplan W1.3, an act: the mark moves to
    the report's new `next.id`, which is not W1.3).
  - `C10-case-marker-text` (freason W1.1: the marker as literal text in the tree line, the lane
    block's title and the panel's scope, prompt and plan; `#dashprobe` null),
    `C10-control-page-element` (`#tree` found).
  - `C12-case-dotdot`, `C12-case-absolute`, `C12-case-quarantine` (phase naming the quarantine
    file's full path, and `..\..\quarantine\fquar\secret` relative), `C12-case-unknown-phase`
    (`W9.9`), `C12-case-unknown-doc` (`doc=..\x`): each 400 or 404, no body holding `kdquarsecret`
    or any of the four document markers; `C12-control-known-plan` (freason W1.1 `plan`: 200, body
    holds `kdplanone`).
- The header comment's coverage list names the new rows; NOT COVERED gains "the look of the lanes'
  arrows (drawn, not measured)".

### 5. The release chore

- `CHANGELOG.md`, the unreleased `## marketplace 0.101.0 - 2026-12-10` entry: its date becomes the
  release day; the `keel-workflow` 0.93.0 bullet gains a sentence on `me` and `people`; the
  `keel-surfaces` 0.5.0 bullet gains the project page (view, tree, lanes, panel, document route).
  Fold, don't stack: no new heading, no version moves (they already read 0.93.0, 0.5.0, 0.101.0).
  No figure the release does not need.
- `scripts/gen-suite-docs.ps1 -Write` rebuilds `README.md` and `ARCHITECTURE.html` if they move
  (they print versions, which do not move; the run reports drift or none).
- No record id in any product file (section 18).

### 6. The enact step, in this order

1. Commit the phase's change set on `main` (the patch's files; CHANGELOG dated the day of this
   commit) and push it to `origin`. Reversible: partial; observable: yes; approved at the human
   gate, so performed and reported.
2. Wait for GitHub's suites run for that exact commit (`gh run list --commit <sha>`, then `gh run
   watch`); about 83 minutes on W104.2's push. A failed run stops the release: the delivery record
   says so and a repair phase is registered.
3. `scripts/keel-release.ps1` (preview: it refuses unless the tree is clean, `main` is on the
   remote, that run succeeded, `v0.101.0` exists nowhere and `release` fast-forwards), then
   `scripts/keel-release.ps1 -Apply`: one push moves `release` to the commit and tags it `v0.101.0`.
   Reversible: partial (a tag can be deleted, but an installed copy may already have updated);
   observable: yes. Approved at the human gate with the exact commands shown there.
4. `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.101.0`: all three at the
   release commit. This is W104.3-C8's reading, taken BEFORE any records commit is pushed, since a
   records push moves `main` past the release commit.
5. The CHANGELOG heading keeps the date of the release commit, even if the release is cut the next
   day: a later date would need a new commit and a new run.

### 7. Records

- The spec's D14 row (written at investigate) and, at record, the delivery record appended to
  section 5; the W104.4 prompt written and registered; `reference/INDEX.md` rebuilt; one records
  commit, pushed after step 4 above.
- The delivery record answers `Docs impact: none` (keel declares no docs root) and `Remaining
  phases`; W104.3-C8 from step 4 and the run; C7's time from the moved clock beside W104.2's 3.7 s;
  each item the verify report notes.

## How each check is answered

| Check | Answered by |
|---|---|
| W104.3-C1 | `C1-case-attention-equals-report` per fixture; control `C1-control-one-more-entry` |
| W104.3-C2 | `C2-case-tree-equals-state`; control `C2-control-added-phase-appears` |
| W104.3-C3 | `C3-case-lanes`; control `C3-control-need-removed` |
| W104.3-C4 | `C4-case-panel-one-person`, `C4-case-panel-shared` (the first by deep link); control `C4-control-no-plan` |
| W104.3-C5 | `C5-case-reasons-equal-report`; control `C5-control-need-delivered` |
| W104.3-C6 | `C6-case-owned-by-other`, `C6-case-not-registered`, `C6-case-no-start`; control `C6-control-own-name` |
| W104.3-C7 | CHANGELOG entry and the four manifests' versions, re-taken by the verifier |
| W104.3-C8 | post-enact: `git ls-remote` and GitHub's run, in the delivery record |
| W104.3-C9 | `C9-case-marks-equal-report`; control `C9-control-next-moves` |
| W104.3-C10 | `C10-case-marker-text`; the `web/` search for the four HTML-writing calls re-run; control `C10-control-page-element` |
| W104.3-C11 | W104.2-C4's search re-run over the final server and `web/`, per-file counts and every hit quoted, the control over the wrapper |
| W104.3-C12 | the five `C12-case-` rows; control `C12-control-known-plan` |

## Decisions made here (technical, within the spec)

- The project model is built on the server from the report, so the page never receives `root`,
  `promptPath` or `folders` (paths stay off the wire), and keel's 600 KB report becomes a model of a
  few tens of KB.
- The document route keys on a phase id that must be a phase of the last report; the path is never
  built from the request. Both checks (format, then membership) refuse before any file is touched.
- A tree with nodes nested by parent and the lanes on one page, not two tabs: one view the suite
  reads with one expression.
- The second server session keeps W104.2's rows byte-for-byte on their six fixtures, so a W104.3
  change cannot move their timings (C7, C8) by adding projects to the window they count.

## The charter's eleven questions

1. New thing? No new skill, script or verb: two report fields, two routes, a view in the existing
   page, rows in the existing suite.
2. Duplicates a fact? No: the page derives nothing the report already decides (holds, unplaced,
   next come from `unfinished`/`next`); goal claiming is recomputed for display from the one rule
   `Test-WsClaiming` states, said so in a comment.
3. Caches fast knowledge? No: the model is rebuilt from every report.
4. Prose-only rule? No.
5. Escalates enforcement? No.
6. Plugin hook? No.
7. A stage without its gates? No: the page starts nothing.
8. Unmeasured live claim? The rows measure each.
9. Tightens a contract? No: the report gains fields; nothing is removed or narrowed.
10. One project's signal as everyone's? No signal is acted on.
11. Solved outside keel? A read-only status page over a JSON source; done here with no library, as
    D8 decided.

## Order of work

1. Wrapper fields, then `keel-state.ps1` parse check and the ME rows run by hand on a scratch
   fixture.
2. Server routes, then the page, then the suite; the suite run alone until clean.
3. Mutation pass against copies of the server and page (the doc route's guards, the owner text, the
   reasons, `innerHTML` in the tree, a "Start" span with a click listener added to the project
   view), each expected to fail its row. The suite's `-AgainstServer` copy carries its own `web/`, so
   a page mutant is a copy of the skill folder with one file changed.
4. `check-suite-docs.ps1 -Strict` (the wrapper changed, so every suite runs).
5. CHANGELOG, `gen-suite-docs.ps1 -Write`, the patch.

## Plan review, round 1

A fresh reviewer returned 6 findings, 1 in a measured fact. Each, and what changed:

1. defect - the fixtures cannot be unordered with the current wrapper (its first `add-workstream`
   places the workstream), so `order -Set` leaving W4 out is refused and `tie` cannot occur; also
   `hand-over` needs `-Detail`. Resolved: the first `add-workstream` of `freason` and `fplan` goes
   through the wrapper at `v0.85.0`, as `scripts/test-ordered-plan.ps1` does; every `add-workstream`
   passes `-Express`; `hand-over` passes `-Detail`; a HARNESS row asserts each new fixture's reasons
   before any page row reads them. `investigation.md` section 2's first bullet carries a correction.
2. gap - `merge-clash` was missing from C5's kinds. Resolved: `fplan` gets a real merge clash (two
   clones of one bare origin each add a phase to W5 at run order 1), and C5's required union names
   eleven kinds.
3. gap - no enact step. Resolved: section 6, with the C8 reading taken before any records push and
   the CHANGELOG date pinned to the release commit's day.
4. gap - the delivery record's `Docs impact` and the C7 comparison. Resolved: section 7.
5. gap - the no-Start search could not be shown to fail. Resolved: listeners attached per element,
   the selector reads `getEventListeners`, a control row plants a "Start" span and expects the
   selector to find it, and the mutation pass adds one.
6. unmeasured - absolute `promptPath`. Resolved: measured over the six readable projects (0 of 183
   absolute), and the route now serves an absolute path that lies inside the root.
