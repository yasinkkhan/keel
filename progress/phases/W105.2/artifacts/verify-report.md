# Verify report - W105.2

Positive control: I put eleven defects of my own over checks C1 to C9 and C11 into two copies of the skill and ran
`scripts/test-dashboard.ps1 -Only list -AgainstServer <the copy>`. The first copy, nine defects, printed `45 case(s), 14 failure(s)`,
exit 1; each was caught: a session with no phase drawn as a card (`S1-case-cards-and-lines-by-day`), the peak given as the last
context (`S2-case-first-card-by-hand`), "started" left off (`S3-case-marker-owners-reasons`: `W2.1 at enacting: marked []`), a workstream
link that leaves the tree folded (`S4-case-workstream-link-opens-the-tree`), boxes open at first (`S5-case-boxes`: `W1 open [true]`), the
unpriced model not named (`S6-case-unpriced-named`: `$0.13 and  not priced`), the abandoned wording
(`S8-case-finished-with-no-session`), only a card's first phase matched (`S9-case-block-marks-its-cards`), and 200 for sessions never read
(`S11-case-sessions-route`: `403 200 404 200`). The second copy, two defects, printed `45 case(s), 2 failure(s)`, exit 1: a wrong sum in the
note's words (`S6-case-sums-to-all-records`, the row this repair changed) and 60 s cut to 20 s
(`S7-case-once-a-minute-when-moved`: `71.9 and 20.1 s apart`). On the present files the same command printed `45 case(s), 0 failure(s)`,
exit 0.

This is the third round, on the files after the second repair. "Own fixture" is a project of mine with an epic, a linked worktree outside
it and hand-worked figures, run through the real server, reader and headless Edge with a scratch `USERPROFILE`: `own.ps1`, `own.txt`,
`own2.ps1` and `own2.txt` in `%USERPROFILE%\.keel\projects\keel\phases\W105.2\scratch\verify3\`, where the other outputs quoted here are too.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W105.2-C1 | PASS | run-by: agent | Both S1 rows pass, a new session within 70 s among them. Own fixture: `session-line 03 ; card 01 ; card 02 ; no-session W3.1`, for sessions three, two and one days old and a phase finished today; 02 lay in the worktree's transcript folder. |
| W105.2-C2 | PASS | run-by: agent | The five S2 rows pass; I read what they compare: each card against its stored record, one card against text worked out by hand, and the verdicts of a gate recorded twice. The four enact wordings in `app.js` (`SENT`) are as the brief describes. |
| W105.2-C3 | PASS | run-by: agent | The three S3 rows pass, the moved phase among them. Own fixture: the order set was `#1 W3, #2 W4, #3 W1, #4 W2`, W5 added after it; ahead `W3.2 W3.3 W1.1 W1.2 W2.1 W5.1`. |
| W105.2-C4 | PASS | run-by: agent | The five S4 rows pass: list first and tree folded, click, Enter, Space and reload, a second project, a quarantined one, a workstream link. |
| W105.2-C5 | PASS | run-by: agent | Both S5 rows pass. Own fixture, one session in W1 and W2: `W1 0.6 / W2 0.2`, as worked out by hand, each box folded at first. |
| W105.2-C6 | PASS | run-by: agent | The four S6 rows pass, the unpriced control among them. Own fixture, priced by hand: W1.1 `0.6`, W2.1 `0.2`, own share `0.4`, total `1.2`; the note says `3 sessions, $1.20 in all; $0.40 of it belongs to no phase.` |
| W105.2-C7 | PASS | run-by: agent | The four S7 rows pass; they hold the 20 s stand-in, the 2 s limit, both state reads and the minute. Own fixture, reader runs: nothing moved for over 70 s `1 -> 1`; a transcript in the worktree's folder changed `1 -> 2`. |
| W105.2-C8 | PASS | run-by: agent | The S8 rows and their control pass; they hold the day, both wordings, "cost not known", every phase of the report in the list and none at `$0.00`. |
| W105.2-C9 | PASS | run-by: agent | The two S9 `-case-` rows and `S9-control-untouched-block-marks-none` pass. |
| W105.2-C10 | PASS | run-by: agent | Present files: sessions `117 case(s), 0 failure(s)`, pages `133 case(s), 0 failure(s)`, list `45 case(s), 0 failure(s)`, each exit 0. On my clone of `v0.102.0`: pages `133 case(s), 0 failure(s)`, exit 0; list reached its end with `45 case(s), 39 failure(s)`: the list's 38 `-case-` rows and `S8-control-now-with-a-record`. `C12-case-server-writes-nothing`, an older row, passed. That release's own suite on the clone: `133 case(s), 0 failure(s)`, exit 0. `act-log.md` says no row changed its result, and names the ones that now open the tree first. |
| W105.2-C11 | PASS | run-by: agent | The S11 rows and `C12-case-server-writes-nothing` pass. Own fixture: `/api/sessions` with no key, the key, an unknown project: `403/no-store 200/no-store 404/no-store`; the only files under the dashboard's folder were the 3 records. A search of `keel-dashboard.ps1` for file reads and writes finds two `ReadAllBytes` (lines 735 and 875, the document route and the static files) and no write. A search of `app.js` for `innerHTML`, `outerHTML`, `insertAdjacent`, `document.write`, `DOMParser` and `eval(` finds none (exit 1); control: `textContent` is on 8 lines. `git diff --stat v0.102.0 -- plugins/` names 7 files, none under `plugins/keel-workflow/`. |
| W105.2-C12 | PASS | run-by: agent | Both repaired statements hold. (1) Folded headings, own fixture, what each says against what it hides: tree `15`, 2 goals + 6 epics and workstreams + 7 phases; E1 `5`, 2 + 3; W1 `2`, W2 `1`, W3 `3`, W5 `1`, their phases; Goals `2`; sessions of W1 `2`, W2 `1`, W5 `1`, their cards. The sessions lines (4 in the tree) are in none of these counts, as the text says. (2) Reader runs: unrelated folder `1 -> 1`; a file that is no transcript `1 -> 1`; the worktree's folder `1 -> 2`; a folder whose name begins as the project's does `2 -> 3`, its session not on the page (`False`). I read the other statements of `SKILL.md`, its description and the changelog entry against `app.js`, `app.css`, the server and the reader, and found none that fails. The skill's commands for running the reader by hand, run as written with the paths filled in: `exit 0`, all 7 phases passed, `records 3`; a bad `-Phases`: `exit 2; folder made: False`. Versions read 0.7.0, 0.93.0 and 0.103.0. `scripts/check-suite-docs.ps1` without `-Strict`: `clean`, exit 0. Control on `v0.102.0`'s `SKILL.md`, without regard to case: cost `0`, lanes `2`. |
| W105.2-C13 | INCONCLUSIVE | run-by: - | `post-enact`: the tag, `release` and GitHub's run exist only after the push, and it can be run then. Now `git ls-remote origin` gives `v0.102.0` and `release` at `8e64854`, `main` at `18086e7`, and no `v0.103.0`. |

## Overall

INCONCLUSIVE - C1 to C12 pass, the two repaired statements among them; only C13 is open, because it can be run only after the push.

## Anything else I noticed

None of these decides the verdict.

- **Two runs of the suite started in the same second can take the same port.** I started two `-Only list` runs together, and one stopped after 3
  cases: `could not listen on http://127.0.0.1:47600/ ... conflicts with an existing registration on the machine`. Run again by
  itself it reached its end. `-Only pages` beside `-Only list`, the pair the suite is split for, ran together without it.
- `changes-keel.patch` equals `git diff` over `CHANGELOG.md`, `plugins` and `scripts` (`cmp` exit 0).
- Not re-taken: `act-log.md`'s rows on keel's own project (they need real transcripts), on the 33 defects, and on the reader as W105.1 left
  it; and `scripts/check-suite-docs.ps1 -Strict`.
