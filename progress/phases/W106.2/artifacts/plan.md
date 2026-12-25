# W106.2 plan

The checks are the spec's W106.2-C1 to C11; "D<n>" is a decision in its section 3.

## Changes

### 1. `web/index.html`, `web/app.js`, `web/app.css`

- **Controls.** An "act box" for an item stands: on the first line under Next and on each other person's and unowned item
  there; on every unfinished phase's line in the list, the tree and "Not in the order"; at the tree's heading of a
  workstream the server lists in `derived`; and in the side panel. It holds **Start** (`how` is start, plan or close) or
  **Continue** (resume) exactly where `start.can` is true, whatever comes first said beside it; else the reasons, those
  already on the line not said twice. **Open session**, with the session's status, where a page session has the item (the
  newest live one, else the newest); both stand together, since the server would start another after its warning.
  **done in session** where a page session's item is finished: a phase in a finished stage; a workstream to close that is
  DELIVERED; a workstream to plan that now has phases. The lanes and the home list's human-gate lines get none: the spec
  names what is next and phase lines.
- **Starting.** A press sends item, project ref and the bar's three choices. A 200 opens the session's address. A refusal's
  text stands in the box that was pressed, and in no other box of the same item. `open` draws the warning there: each open
  session with where it runs, since when and what it works on, then **Start anyway** (`confirm: true`) and **Leave it**. While
  one start is on its way every start button is disabled. The boxes are filled apart from the project's redraw, so a warning survives it.
- **Choices bar**, above the project, outside its redraw: mode, model, effort, each with "my settings" first. Asked for when a
  project is first shown, not on the home view, and again each second while the server says `asking`. A change is saved at the
  server at once. A model change keeps the effort only if that model has it. A start pressed while `asking` waits for the list;
  where it failed, the bar says why and offers "my settings" alone.
- **Address**: `#p=<ref>&s=<session id>`; `s` and `ph` exclude each other. Every place that builds a route carries it.
- **Session panel**, in the side panel's place and width, `100vh` less the page's top bar, the phase's part hidden. Kept as
  one piece per session for as long as the page is open, so typed text and scroll survive a switch. Reads `/api/session/read` with
  `since` every 0.7 s while open, every 2 s when a reply is waited on; stops at `ended`. Its parts:
  - head: item, project, quarantine badge, status in words, mode select (what the server reports, not what was asked), model,
    effort chosen, context of window, cost, cache line, MCP servers in a fold whose heading counts those not connected;
  - log, append-only by event number: `sent`, `text` (markdown built as elements: headings, bold, code, fenced code, nested
    lists, tables; anything else as written), `inserted` folded, a tool call as one fold whose line names the tool and its first input,
    with its result, what a subagent did inside its tool call's fold, what was left out by its count; `permission`,
    `question`, `mode`, a failed `result`, `note`, `compacted`, `resumed`, `ended` with its error;
  - permission card: what it is for, the whole input, Allow, Deny with a box for words, and a line saying that Deny refuses this
    one request and does not steer the session;
  - question card: each question with its options (one or several) and a text box of its own. While it waits the reply box answers the
    first question that has no answer, naming it, and the last answer sends them all;
  - an answered card says what was answered; a withdrawn one is taken out and a line says so;
  - the message that waits is marked: the oldest request, or the last text when a reply is waited on. A link to it shows
    only while it is out of view;
  - reply box: grows to 40% of the panel, Enter sends, Shift+Enter breaks, not while an input method composes; an empty one
    sends nothing; a failed send keeps the text. **Proceed with recommendation** only at status `reply`. **Stop** while a turn runs, **End**
    while not ended. Close, Esc and another address end nothing.
- **Cache line**: warm until, or cold since, the last response plus the time the session's own responses asked for (section 1 of the
  investigation), "one hour" or "five minutes"; with none known, five minutes "assumed". The source is in the script's comment and in `SKILL.md`.
- **Home list and menu**: one line per page session at permission, question or reply with a link to it, and one more in the
  project's count; the page asks at once after an answer.
- Comments at the top of `app.js` brought up to date. Conversation text goes into no address and no storage.

### 2. `wrappers/keel-runner.ps1`, one small change with rows in its suite

- The session answer gains `cacheSeconds`: 3600 or 300 from the last main response that wrote for one hour or five minutes, else
  null. `lastResponseAt` moves with the main conversation's responses only.
- `scripts/test-dashboard-runner.ps1`: two words for the stand-in, `cache 1h|5m` and `side` (a subagent's response), and rows for both
  fields, each beside a control. Markdown needs no word: the stand-in echoes line breaks.

### 3. `scripts/test-dashboard.ps1`

- The stand-in for `claude.exe`, its source taken from the runner suite, compiled once and passed as `-Claude` to every server whose
  file has that parameter. A HARNESS row counts the servers started with it, and one that every Claude Code started from this
  suite's servers was the stand-in (its run files against the sessions).
- Rows this phase changes, each because the page now starts sessions: `C6-case-no-start` becomes `C6-case-start-only-where-offered` (over
  the nine views, every control naming a start is an act box's, and the boxes equal the server's `start`, place by place);
  `C6-control-start-selector-finds-planted` counts the planted one among them; `S11-case-no-control-starts-a-session` becomes
  `S11-case-start-only-where-offered`. No other old row changes.
- `-Only talk`, a fifth server session with a home, a profile, ports and fixtures of its own (a project with an open item each way, a second,
  a quarantined one, one whose next is a close-out, one whose next is a plan), and rows named `T<n>-` for C1 to C9 and C11, each `-case-`
  beside its `-control-`. It goes on to its end on a server without these routes: each step that needs one fails its row and is passed over.
- C9's transcripts are read by the real reader, two overlapping sessions, then with their commands exchanged.

### 4. Text

- `CHANGELOG.md` `## marketplace 0.104.0`: the sentence that the page has no control goes, and what the page does is added.
- `SKILL.md`: the description, "The page does not call them yet", the address, what the browser keeps, how to work the panel, the cache
  time and its source, `scripts` header text. `README.md` and `ARCHITECTURE.html` rebuilt.
- No version moves (D16). No tag.

## Order

1, 2 and 3 together, since a page that asks for choices would start the installed Claude Code from a suite that passes no stand-in: the
suite's `-Claude` goes in first. Then 4, the suites, and the run against `v0.103.0`.

## The charter's eleven questions

1. **A new thing?** Two: the session panel and the act box. The panel could not be the phase's side panel, which shows two files; it takes
   that panel's place, width and closing. No new file, dependency or build step.
2. **A duplicated fact?** Whether an item may start is the server's answer, shown, never worked out on the page. The reasons' words are in the
   page and in the runner's refusals, as W106.1 left them; the page adds words for the seven kinds the runner added.
3. **Something fast cached in a file?** No. The choices are kept by the server, as W106.1 built it.
4. **A rule enforced only by prose?** No new rule. That typed text and conversation text are not stored is held by suite rows.
5. **Enforcement escalated without a cited failure?** None escalated.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** No: a start sends the server's own message, which keel's skills take through their gates. The page
   sends an item, never text. A reply is the operator's own words, as in a terminal; "Proceed with recommendation" is there only when
   the session waits, is pressed by the operator, and sends just those words.
8. **An unmeasured claim about live state?** The cache line is a probability and says "probably"; its time is read from the session, or said to be assumed.
9. **A contract tightened?** No. `lastResponseAt` and the added field belong to a route not yet released.
10. **One project's signal taken as every project's?** The work comes from E4 and issue 48. Another person's items stay refused.
11. **Solved elsewhere?** Yes, by editors' own Claude Code panels, which know nothing of a keel project's order, holds and owners. A
    markdown library is refused for one reason: the page has no dependency, and building the few kinds as elements keeps text from ever being parsed as HTML.

**How it could be wrong unseen:** the look of the panel is judged by a browser suite and measurements, not by a person, until W107's trial.

## Review round 1

A fresh reader returned five findings. All are accepted, and where this section and the text above differ, this section holds.

1. **A finished item had no place for its session.** Act boxes stand too on finished phases' lines in the tree and on every
   workstream heading there. On those they show only **Open session** or **done in session**, and nothing where no page session has the item.
2. **"done in session" means its own session finished it.** It is read from the session records the page already loads. A phase: the page
   session's own record holds `record-verdict` for gate `record` on that phase, and the phase is `delivered` (`abandoned` and
   `handed-over` do not count). A close-out: a `close` of that workstream by that session, and the workstream is DELIVERED. A plan: an
   `add-phase` by that session in that workstream. Records are read at most once a minute; until then the link stays "Open session".
   Control in the suite: a phase delivered from outside its session does not read "done in session".
3. **Every place that shows an unfinished item** takes in the lanes and the home list's human-gate lines, so both get an act box.
   `/api/overview` gains `start` on each `human` entry, computed as `/api/project` computes it. The choices bar then stands on the home
   list as well, and is asked for when the page loads. Lines quoted from the state tool and the history's cards are not places that show an item.
4. **The transcript half of C9 passes on `v0.103.0` in a page suite**, so those rows stand in `scripts/test-dashboard-sessions.ps1`,
   the reader's own suite: two overlapping sessions, each with only its own phase and its own cost; control: their commands exchanged
   exchanges the records. The page suite keeps the half about two sessions run from the page.
5. **Choices could be lost.** A start sent while the server's list is not read starts with "my settings" and no longer overwrites
   the saved choices (a change in `keel-runner.ps1` with a row and a control in its suite); the bar says so. The page asks again
   every two seconds until the list is read, after a refusal `not-offered`, and after it takes a new key.

## Notes added while implementing, 2026-12-25

1. **A defect W106.1 shipped is repaired here**, as this phase's prompt was changed to ask (commit 3e60c6c). `Start-KrProcess` called
   `Join-Path` on the Documents folder's path, which is empty where there is none, so no session started there. The user's module folder is
   now taken out of `PSModulePath` only when that text is not empty. Read on GitHub's runner with a user folder that has no Documents:
   Windows PowerShell then puts no folder of the user's in `PSModulePath`. The row `C1-case-no-documents-folder` runs a copy of
   the server that gets the empty text, so it fails on the old code on any machine; it was run on the old code and did (409, `not-started`).
   The runner suite was run on GitHub from a temporary branch holding `keel-runner.ps1`, `keel-dashboard.ps1`, that suite, a changelog line and
   a workflow cut to it: run 51824162066 found a second place, the suite's own row on the module path, with the same call; run 51825261798
   passed, 80 cases, 0 failures. Nothing else was behind it. The branch is deleted.
2. **Two old rows changed, not three.** `C6-control-start-selector-finds-planted` kept its name and its expectation.
3. **The reader suite's rows are `C11-`**, the next free number there.
4. **Verify round 1 failed C11**: Edge keeps what is typed in a form field in its own files (the session file; its form data in
   `Web Data`), an answer that was sent among it, and `autocomplete="off"` stops only the first. The three boxes to write in are now
   editable elements that are no form fields (`textBox` in `app.js`). The page suite lets text stand 8 s in each box, sent and not sent, and
   searches the closed browser's files in one-byte and two-byte form; on the page before the repair that row fails (deny 1, own 1,
   sent 1, left 2 files), after it none holds any, while a planted title is found in 3. Two gaps the same round named are closed:
   the word on each control is compared with the server's `how`, and the mark on a waiting question and reply has a row.
5. **Verify round 2 failed C5**: text pasted at the end of a box and ending in a line break reached the session with one line break too many
   or too few, and an undo did not bring back an emptied box. Both came in with the repair of note 4. `textBox` now reads its content as its lines
   are seen; text that ends in a line break and is pasted or dropped is put in by the page, as text; and the hint goes by a class instead of the box
   being cleared. The same keys were given to the box and to a plain text area in headless Edge: 837 sequences of typing, pasting, deleting and moving, 0
   different. What is left different from a text area: a paste that ends in a line break takes two undos. Rows `T6-case-pasted-text-as-given` and
   `T6-case-undo-brings-an-emptied-box-back` both fail on the page as round 2 read it.
