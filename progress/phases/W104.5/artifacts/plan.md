# W104.5 - plan

## Changes

### 1. `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1`

- `Set-KdModel` sends each phase's stored `reviewOn` beside `waitingOn`.
- `Get-KdRef`: the name the page puts in an address. It is the project's name, or, where `list -Json`
  gives `quarantine` true or null, `q-` and the first 16 hex characters of the SHA-256 of a fixed
  label, the name and the root. It is computed in memory at each list reading (`Use-KdList`) and sent
  as `ref` in `/api/overview` and `/api/project`.
- `Find-KdProject`: `/api/project?name=` and `/api/doc?project=` take any project's name or its code,
  whichever of the two its `ref` is now, so an address keeps working while a quarantine reading comes
  and goes. A project's exact name wins. The checks on the document name and phase id stay before it.
- The header comment says so. No call that opens or writes a file is added.

### 2. `plugins/keel-surfaces/skills/keel-dashboard/web/`

- **Address (D17).** Every link and request uses `ref`. If the address holds a coded project's name (an
  old bookmark), the page replaces that history entry with the code (`history.replaceState`), and the
  other way when a project's reading shows no quarantine; the visit already made stays in the history,
  which D17 leaves alone. The fragment listener compares the address with `ref`, not the name. The key is also taken when only the fragment changes, so the address of a
  restarted server works in a tab already open.
- **Waiting (C1).** A phase line at stage `waiting` gets "waiting on <who>, check again <date>".
- **Folding (C2, C3).** The headings of Goals, of each epic and of each workstream become `<button>`
  elements with `aria-expanded`, when something is under them. Folding hides the list with `hidden` and
  leaves it in the page; a folded heading says "<n> hidden". Goals start folded, the rest open. The
  choice is kept in `localStorage` per project; for a coded project (`ref` differs from the name) in a
  variable of the page only. A stored entry of a project whose quarantine reads true is removed at the
  next overview, whether or not its page is open; an unreadable setting removes nothing. A redraw puts
  the folds back, and the heading's focus without scrolling.
- **Menu (C4).** A header button hides and shows the menu, with its choice in `localStorage`.
- **Next (C5).** Each id in `next`, `others` and `unowned` becomes a link: a phase's is its address; a
  workstream's unfolds the epics above it, scrolls its heading into view and focuses it (a heading with
  nothing to fold takes focus from the script alone), and changes no address.
- **Tint (C6).** Delivered and handed over: one tint; under way (every stage but planned, delivered,
  handed over and abandoned): another; planned and abandoned: none. The stage stays written on the line.
- **Narrow layout (C7).** A phase line's id and short name are grouped, and its marks are grouped. The
  tree is a CSS container; at 860 px or less each group takes a row of its own.
- **Side panel (C8).** A strip on its left edge drags, holding the width between 360 px and 80% of the
  window; the width is kept in `localStorage`. Esc closes an open panel and does nothing otherwise. The
  style sheet holds the same two limits, so a width kept from a wider window is cut to 80% of a
  narrower one at load and at a resize. The panel's 45% cap goes for a dragged width; its default
  stays 460 px, at most 45% of the window.

### 3. `scripts/test-dashboard.ps1`

- A third session with a fresh browser profile, holding the rows for C1 to C8 and C13, and one server
  restart on the same port. It builds a fixture of its own, flook, so no row rests on what the second
  session left: shared, two persons, ordered, with an epic; phases delivered, waiting, under way,
  planned and abandoned; a phase owned by the other person; and a workstream with no phase inside the
  epic, which the report lists under `unowned` as "plan W3". It also uses fquar, fone and fdone.
- fquar is never opened there by an address holding its name: only by the menu's link, by the link
  under "Next" and by the coded address read from the menu.
- The second session, whose profile already holds fquar's name, gets two rows: an address holding the
  name is replaced by the code with no history entry added, and a stored fold entry naming fquar is
  removed.
- Each new `-case-` row must fail on `v0.101.0`; a row that holds there is a `-control-`. A missing
  element makes a row fail and never stops the run, so the suite reaches its end on `v0.101.0`.
- Real key and pointer input through the DevTools protocol (`Input.dispatchKeyEvent`,
  `Input.dispatchMouseEvent`).
- The header's list of cases names the new rows.

### 4. Docs and release

- The W104 spec: a dated SUPERSEDED line under the two sentences of phase W104.5's text that D17 left
  behind ("is not changed here" of the address, "The server changes in one place").
- `SKILL.md` (description and body): folding, links, the collapsing menu, the panel, the code, and what
  the browser keeps. "It writes nothing" stays true of the server, and the text says so.
- `CHANGELOG.md`: `## marketplace 0.102.0`; `keel-surfaces` 0.6.0 in both manifests, marketplace 0.102.0;
  `README.md` and `ARCHITECTURE.html` rebuilt with `scripts/gen-suite-docs.ps1 -Write`.
- Enact, after the human gate: commit, push `main`, wait for GitHub's suites run, preview and apply
  `scripts/keel-release.ps1`, read `git ls-remote`.

## How each check is decided

| Check | Row or command |
|---|---|
| C1 | `L1-case-waiting-line` on flook's waiting phase against its report; control: after `clear-waiting` neither text is on the line |
| C2 | fresh profile state; each of the three heading kinds toggled by a click, Enter and Space, with the hidden count against the report; control: unfolded headings show no count |
| C3 | a fold kept across a state change that redraws and across a reload, a second project unchanged; for fquar, kept across a redraw, gone after a reload, and its name in neither storage; control: the same search finds flook's name |
| C4 | click, Enter and Space on the menu button, then a reload; control: open in a fresh profile |
| C5 | the links under "Next" of flook against `next`, `others` and `unowned`; a phase's opens its panel; a workstream's, its epic folded first, ends unfolded and in the window; control: concluded fdone shows no link |
| C6 | computed backgrounds of a delivered, an under-way, a planned and an abandoned line; the control removes the tint rules from the loaded stylesheet and expects the comparison to fail |
| C7 | `#project` set to 680 px and 1200 px and every line's boxes read; control: 1200 px, one row |
| C8 | a drag to a middle width, past each limit, a reload, a reload in a narrower window, Esc; control: Esc with no panel |
| C9 | the suite on the tree, and with `-AgainstServer` on `v0.101.0` |
| C10 | `git diff v0.101.0` of the server, the two searches re-run, `git diff --stat v0.101.0 -- plugins/keel-workflow` |
| C11 | read against the tree |
| C12 | post-enact |
| C13 | fquar's page and phase W1.1 opened by the menu, by "Next" and by the coded address, before and after the restart; after the browser closes, every file under the profile's `History*` and `Sessions` is searched for `fquar` in UTF-8 and UTF-16; control: the same search finds `fone`; the coded address opened after the restart, in the tab already open |

Row names carry a prefix of their own (`L1-` to `L13-`), because the suite's existing rows already use
`C1` to `C13` for the checks of the phases that wrote them.

## The charter's eleven questions

1. New thing where deepening would do? No: the skill, its page and its suite deepen. 2. A duplicated
fact? No: the page reads `reviewOn` from the report. 3. Something fast cached in a file? No; the
browser keeps only choices about the view. 4. A rule enforced by prose alone? No. 5. Enforcement
escalated? No. 6. A plugin hook? No. 7. A stage reached without its gates? No; the page is read-only.
8. An unmeasured claim? Each statement in the entry is re-taken before the commit. 9. A tightened
contract? No: both routes still take a name. 10. One project's signal as everyone's? The items come from
one downstream report and were placed by the epic's plan, which the user approved. 11. A solved problem
elsewhere? Folding uses the disclosure button pattern and the layout a container query, both standard.

## Risk

Low: read-only. A drag to 80% on a narrow window with the menu open leaves the middle column little
room; the menu can be collapsed.

## Plan review, round 1

13 findings. 1 (focus on a heading that does not fold), 5 to 10 (named address, switching codes, stored
entry, scroll, the fragment listener, the width at load): taken into section 2 and given rows where a
row can see them. 2, 3, 4 and 11 (fixtures lacking what the rows need; rows resting on another session's
leavings): the third session has a fixture of its own and lists how fquar is opened. 12 (a `-Part` mode
outside the spec): dropped. 13 (spec text D17 left out of date): SUPERSEDED lines, section 4.
