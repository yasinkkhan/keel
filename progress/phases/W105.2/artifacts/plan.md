# W105.2 plan

What is built, file by file. The checks are the spec's W105.2-C1 to C13; the decisions named are the
spec's section 3. Round 2: the eight findings of the first review are answered in it.

## Changes

### 1. `wrappers/keel-sessions.ps1` (the reader; three fixes W105.1 left, two printed fields)

- **A fork's start (left by W105.1).** The end of a fork's copy is found from two sources, not one: the
  sessions that own a copied response, as now, and every transcript in the project's folders created earlier
  that begins with the same first prompt (a copy keeps its lines' ids). The last copied response or copied
  prompt, whichever is later, ends the copy. A prompt counts as copied only when its id is in one of those
  transcripts and its time is before this session's first own main response. A transcript with something
  copied and no response of its own still gives no record.
- **The stored start is kept.** A session already recorded with a later start than a line of its transcript
  keeps that start, whichever of its sources is still there, and whether or not a copied response exists.
- **A `<synthetic>` note of no tokens is not a response of the fork's own**, so a fork holding only that gets
  no record.
- **Printed:** `rates: {source, read}` from the rate file, and `heads`, the transcript folder names (encoded,
  as Claude Code names them) of the project's root and its linked worktrees. The record's shape is the same,
  but `KsFormat` becomes 2, so that a store made by hand with the reader already on `main` is read again under
  the new rules. A stored record that the new rules give no record for is left on the disk and not printed.
- **Header:** `source` holds the name, size and time of each file; the fork rule and its remaining limit (the
  first transcript deleted before the fork was first read) say prompts as well as responses; the two printed
  fields are named.

### 2. `wrappers/keel-dashboard.ps1` (the server)

- `-SessionReader <path>`: another reader than `keel-sessions.ps1` beside it; exit 2 when it is not a file.
- `Start-KdRead` takes the script to run; `Get-KdReadResult` takes a limit and a name for its message. The
  state tool keeps 120 s; the reader gets 600 s, since a first run on a large project took 53 s.
- **One reader at a time (D9)**, in a slot of its own beside the two state-tool runs. It starts for a
  project when its folder exists, its report holds a phase, and either it has not run since the server
  started, or at least 60 s passed since its last start and the stamp moved. The project whose last start
  is oldest goes first. The stamp is the name, size and write time of each `.jsonl` file, subagents'
  included, in the transcript folders whose names begin with one of the project's `heads`; it is taken
  just before the start, so a line written while the reader runs moves it again. Before a first run the
  server knows one head, which it makes from the project's folder by the same rule; when the reader names
  a head the server did not have, the files there are added as they stood at the start, one written since
  counting as moved. It is looked at every 3 s, and only once 60 s have passed since the last start: about
  40 ms for keel's 334 files. The server reads names, sizes and times there and opens no transcript.
- The reader is passed `-Project`, `-Root` and `-Phases`, every phase id of the report, delivered included.
- After a failure it is not started again until a transcript moves; the page shows "the session reader exited
  N" and the first line of its error goes to the server's own error stream, never to the page, since that line
  can hold a path.
- `GET /api/sessions?name=<project or code>`: the reader's document without `heads` and `read`; key needed,
  `no-store`; 404 for an unknown project and for one not read yet. `/api/project` gains `sessions: {mark,
  error}` and, on each phase, `verdictAt`, the time of each gate's verdict. The page asks for the sessions
  only when the mark (a short hash of the document) changed.
- Header: the option, the route, the reader and that the server itself opens no transcript and writes no file;
  that the reader it starts writes its records is said beside it.

### 3. `web/app.js` and `web/app.css` (the page)

- **Order:** head, "Needs you", the list `#list` in a scroll box of its own, a "Goals and plan" heading that
  folds the tree (closed at first, kept per project as the other folds are), the tree, the lanes (D3).
- **The list:** a note first (list price and not the amount billed; the rates' source and date; the total;
  how much belongs to no phase; that only this machine's sessions are counted; any session kept at older
  rates; any session the reader could not read). Then a heading per day, oldest first, by each record's
  first day. Under it a card per session that ran a stage-moving command on a phase (the seven of D5), one
  line per session that ran none, and one line per finished phase that no session here worked on, on the
  local day of its last verdict (D7): "no session of this phase is on this machine", or, where a record
  names it only by a command that changed the plan, "no session worked on this phase here"; cost not
  known. A phase abandoned with no verdict stands on a line of its own just before the marker, "abandoned
  before it started"; one finished with no usable date stands there too, "finished on a day not known".
  While nothing has been read the list says so, and no phase then claims to have no session.
- **The marker** holds the next items the page showed under "Next" until now, with the same links. After
  it every unfinished phase, sorted by its own order or its workstream's (none last), run order, id; each
  with its stage, owner, reasons, gates and cost as on a tree line; one past `planned` is marked "started"
  beside its stage, and the line of this person's next item, and of each other person's, carries the mark
  the tree gives it.
- **A card:** times, duration, days when more than one, each phase a link with a dot per gate recorded,
  marks, mode, model, effort, context last and peak and compactions, no percentage, cost, and a native
  `<details>` with responses, tokens, unpriced models, how it was started, the subagents' share, the
  rates' source and date.
- **Verdicts (D6):** a dot carries the report's verdict only for the last recording of that gate of that phase
  among all records, and only when the report's time for it is from 2 s before to 10 minutes after the
  command's. Otherwise it is a dot with no verdict and a title saying the gate was recorded here.
- **Marks:** for a recorded `enact`, "sent something out" when the matching verdict is `DONE`, "nothing to
  send out" for `N/A`, "sending held back" for `DEFERRED`, and "enact step recorded" when no verdict
  matches. The spec has the first wording for all four; for the others it would be untrue, so this is
  shown at the human gate. "set up next" when it ran `add-phase` or `add-workstream`; "changed the plan"
  when it recorded the `record` gate of a re-plan phase. A session line carries the same marks.
- **Cost text:** a phase no record holds reads "cost not known", planned ones too (D7); responses with no
  rate read "and n responses of <model> not priced".
- **The tree:** each phase line gets its cost; each workstream with phases gets a box of its sessions, folded
  at first, whose total is the sum of its phases' costs (D12). A link to a workstream opens the tree first.
- **Choosing:** a click on a lane block, or its "n sessions" button, marks the cards that touched its
  phase and scrolls to the first; a click on a card, or its button, marks its blocks; again clears. A
  block with no card has no button and marks none.
- **Redraws keep** the list's scroll, the open details, what is chosen, the focus and the window's place. The
  list places itself on the marker and the latest day until the reader scrolls it.
- Text goes in with `textContent`; no control's words match "start"; `index.html` is unchanged.

### 4. `scripts/test-dashboard-sessions.ps1`

Rows for a fork of a fork whose middle held only a prompt, a fork of a session that held only prompts,
both also after the source has gone, the middle deleted while the first remains, a fork with only a
`<synthetic>` note, a store holding what the earlier reader wrote for both kinds of fork, and the printed
`rates` and `heads`. Each is run against the reader as it is now, first, and must fail there.

### 5. `scripts/test-dashboard.ps1`

- A fourth session, `Invoke-DhListCases`, with a project, transcripts and a stand-in reader of its own; rows
  for W105.2-C1 to C9 and C11. The stand-in logs each call, can wait a set time, then runs the real reader.
- `-Only pages|list` runs the first three sessions or the fourth, so that the two parts can run side by side;
  without it everything runs, as `scripts/check-suite-docs.ps1` runs it.
- The write watch allows the reader's records folder and nothing else. Rows of the first three sessions
  that the folded tree moved open it first; each is named in the act log for C10.

### 6. Text and release files

`SKILL.md` (description, the page, the records, what the server and the reader write), `CHANGELOG.md`
(the `## marketplace 0.103.0` entry), the skill's line in `.claude-plugin/marketplace.json` and `plugin.json`
where it describes the page, and `README.md` and `ARCHITECTURE.html` rebuilt by
`scripts/gen-suite-docs.ps1 -Write`. Versions already read 0.7.0 and 0.103.0 and do not move.

## Order of work

1. Reader rows, run against the present reader (must fail); reader fixes; suite green.
2. Server, page, styles; then the page suite's fourth session, with single defects put in to see rows fail.
3. The page suite against the `v0.102.0` copy (C10), beside the current one, two at a time.
4. The server over keel's own records in a browser, read by count and money alone.
5. Text, inventories, `scripts/check-suite-docs.ps1`, the patch.

## The enact step

Push to `main`; wait for GitHub's suites on that commit; `scripts/keel-release.ps1`, preview then `-Apply`,
for the tag `v0.103.0` and `release`. Reversible: partial. Observable: yes.

## The charter's questions

The answers are in the act log beside the change: no gate, exit code or state field of the state tool changes;
no contract tightens; the page and server stay read-only; the one new write is the reader's, already shipped
and bounded by D2 and D16.

## Limits accepted

- A linked worktree made after the last reading is noticed when another transcript moves or the server
  restarts, since only the reader asks git.
- A sibling folder whose name begins with the project's can move the stamp: at most one needless run a
  minute.
- The page's text on a gate is only as good as the command the reader saw; a gate recorded from inside a
  script shows no dot (the spec's section 2 and the reader's header).
