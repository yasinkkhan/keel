# W107.1 - investigation

**Date:** 2026-12-26 · **Commit:** `24c8fb1` · **Claude Code:** 2.1.357

## 1. The released suites pass on the released dashboard

W107.1-C9's control. A clone of this repository at the tag `v0.104.0`, its own suites against its own server, each part by
itself. Every part ended at exit 0:

| Suite and part | Cases | Failures | Seconds |
|---|---|---|---|
| `test-dashboard.ps1 -Only pages` | 135 | 0 | 662 |
| `... -Only list` | 47 | 0 | 361 |
| `... -Only talk` | 72 | 0 | 304 |
| `... -Only stop` | 31 | 0 | 94 |
| `test-dashboard-runner.ps1 -Only starts` | 21 | 0 | 93 |
| `... -Only reasons` | 5 | 0 | 151 |
| `... -Only talk` | 43 | 0 | 100 |
| `... -Only bounds` | 12 | 0 | 100 |
| `... -Only stops` | 35 | 0 | 109 |
| `test-dashboard-sessions.ps1` | 119 | 0 | 39 |

The page's four parts hold 285 cases and the runner's five 116.

## 2. Keel's setup finishes in a session like the page's, inside the cap

The question W107.1-C6 turns on, and the spec's D14 stop condition. Two sessions were started as the dashboard starts one
(`-p` with stream-json both ways, `--permission-prompt-tool stdio`, manual mode), with Haiku and `--max-budget-usd 0.50`,
each in a new empty folder, the first message being D6's words and a goal. Every request was allowed.

| | (a) the goal alone first, then keel's questions answered | (b) every answer in the first message |
|---|---|---|
| ended | with a project | with a project |
| cost, at list price | 0.031 dollars | 0.120 dollars |
| time | 76 s | 87 s |
| permission requests | 15 | 16 |
| in the folder that was named | `keel.json`, `CHARTER.md`, `.git`, `.gitignore`, `plan`, `record`, `reference` | the same |
| on `keel-state.ps1 list` | named, 0 of 1 phases | the same |
| in the session's own folder | `.remember`, left by another plugin | the same |

So D14's stop ("if a new project cannot be made within that, the phase stops and asks") is not met. In (b) the added
instruction's last sentence reached the operator: the session ended by saying to open the project from the dashboard's menu
and press Start beside its first item.

**Positive control:** before the answers were given no project folder existed in (a) (the probe had made only its parent);
and W107.0's probe with every request denied made nothing, so a project is made by the answers and the permissions and not
by the start.

Both probe projects, their state under `.keel`, their transcripts and their temporary files were removed by exact path; a
search of Claude Code's and keel's own lists for the probe's names afterwards exits 1.

## 3. Keel's own files are asked about, a handful of times

In manual mode a new-project session asked before it read keel's own files: in (a) the text of `keel-plan-project`, the
charter template, a search of the wrappers folder and `keel-state.ps1`; in (b) the charter template and a file search for
`keel-index.ps1`. It also asks for each state-tool command and each file it writes. One Allow answers each.

**Decided:** nothing is widened. The files stand outside the session's folder, which is why they are asked about.
`--add-dir <keel's plugins folder>` could stop the read requests, but it would let the session write there too in a mode
that accepts edits, for four presses saved. An operator who wants fewer picks a mode in the bar. This goes in the
human-gate presentation.

## 4. What the code decides about the design

- **The request loop is one thread**, and the start route's cap is 4096 bytes. A session with a typed text needs a route
  of its own with the reply's cap (29360128 bytes), so that the item route goes on naming an item and never a text.
- **`Get-KrTranscript` is the one place that makes a transcript's path**, from the project's root. For a new-project session
  the folder is worked out from the id, after the id's shape was checked, so the list in the settings file stays the
  only way in.
- **The list of projects is read again after 60 s** or when `KdListWanted` is set. `Update-KdTick` clears that flag when a
  reading ends, so a wish raised during a reading is lost. For a project made by a session to show at once, the end of a
  turn of a new-project session sets the flag, and the clearing at the end goes (the flag is cleared where the reading
  begins).
- **The menu is cleared and drawn at every poll**, so anything focused or dragged in it is lost every 2 s.
- **A project's page is cleared and drawn whenever its data moves**, the read times among them, so about once a minute. A
  box with a caret in it must stay in the document while the rest is drawn round it.
- **`opacity` in five rules makes text paler than its colour says.** With W107.1-C8 those rules use a colour.
- **Two marks have a colour that says something and is nearly the ground's:** `.gate` (a gate not reached) and
  `.dot[data-verdict=""]`, both in `--line`.

## 5. Not settled here

- The suites' time on GitHub's runner with the new rows: only the push shows it (W107.1-C12).
- A drag by touch: the page is used with a mouse and keys; pointer events cover touch in principle, no row checks it.
