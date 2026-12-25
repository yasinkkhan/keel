# W105.2 act log

Done by: claude
Done on: 2026-12-24
Produced: `changes-keel.patch` beside this file, over the files below.

| File | What changed |
|---|---|
| `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-sessions.ps1` | the three things W105.1 left: a fork's start, the stored start, a fork holding only a `<synthetic>` note; prints `rates` and `heads` |
| `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1` | runs the reader off the request loop, `/api/sessions`, `verdictAt`, `-SessionReader`; a child's error read past PowerShell's own XML |
| `plugins/keel-surfaces/skills/keel-dashboard/web/app.js`, `web/app.css` | the list, the marker, the cards, the folded tree, the boxes, the costs, choosing |
| `plugins/keel-surfaces/skills/keel-dashboard/SKILL.md`, `CHANGELOG.md` | the page and the reader as they now are, inside the `0.103.0` entry |
| `scripts/test-dashboard-sessions.ps1` | 14 more rows |
| `scripts/test-dashboard.ps1` | a fourth session of rows S1 to S9 and S11, `-Only pages|list` |

`README.md`, `ARCHITECTURE.html` and both manifests did not change: `gen-suite-docs.ps1 -Write` found
them current, and the versions were raised by W105.1.

## What was run

| Run | Result |
|---|---|
| `test-dashboard-sessions.ps1` with the new rows, on the reader as W105.1 left it | 117 cases, 12 failures, each a new row |
| the same, on the reader as it is now | 117 cases, 0 failures |
| `test-dashboard.ps1 -Only list` and `-Only pages`, side by side, on the files as they are now | list 45 cases, 0 failures, exit 0; pages 133 cases, 0 failures, exit 0 |
| the same two, `-AgainstServer` the `v0.102.0` copy of the skill | pages 133 cases, 0 failures; list 45 cases, 39 failures: all 38 `-case-` rows of the list and one control |
| `v0.102.0`'s own suite on that copy | 133 cases, 0 failures, exit 0 |
| `-Only list` against five copies holding single defects, 33 in all | 15, 15, 10, 13 and 5 failures; every `-case-` row of the list but one failed on at least one. The one is `S8-case-every-phase-in-the-list`, which fails on the `v0.102.0` copy. Taken before the repair below, on 43 cases |
| the page over keel's own project, read by counts and money | 45 sessions: 36 cards, 9 lines; 283 dots, every one with a verdict; no percent sign; nothing past the window's edge |

**Rows changed because the tree now starts folded (C10): none changed its result or its wording.** The
third session's rows now unfold the tree before they read it (`Open-DhTree`, which does nothing on a
page whose tree does not fold), so L2, L3, L5, L6 and L7 run that step first; the reading behind them takes
headings from the whole project view, since the tree's own heading stands outside the tree. All 133
rows of the first three sessions pass on the `v0.102.0` copy.

## What came up while building

- PowerShell writes its progress records as XML to a redirected error stream before a script's own
  text, so the first line of a child's error could read `#< CLIXML`. The server skipped to that line for
  the state tool's errors too, since W104. Fixed in one place, with a row for the reader's case.
- On the real page the badges broke inside a word, because the parts of a line stand with no space
  between them. Each part is now a box of its own.

## The repair after the first verify round

The first verifier failed W105.2-C12 on two statements of `SKILL.md`, and noted two things that decided nothing.

- **What a gray dot means.** The text now names all four colours: a gray dot is a verdict of not applicable, deferred or
  inconclusive, and the palest one a gate whose verdict now is not from this session.
- **"The stage is written on every line."** A phase abandoned after a verdict, with no session here, had no stage on its
  line. The page now writes it on every such line whose reason does not already say it. Row
  `S8-case-abandoned-after-a-verdict`.
- **The tints.** Re-reading the text against the styles found one more: the line of a finished phase with no session has no
  tint. The text now says which lines have one.
- **A child's uncaught error left an empty reason.** `Get-KdFirstLine` now reads the text out of PowerShell's XML. Row
  `S11-case-uncaught-error-gives-its-reason`.
- **A phase added after a reading waits for a transcript to move.** Left as it is: the spec's D9 has the reader start only
  when one moved, and a session at work writes its transcript moments later.

`-Only list` against the files as the first round read them: 45 cases, 2 failures, the two new rows.

## The repair after the second verify round

The second verifier failed W105.2-C12 on two more statements of `SKILL.md`, and noted two things that decided nothing.

- **"A folded one says how many lines it hides."** The count leaves out the line of sessions this phase put under a
  workstream. The count stays, since it is of goals, epics, workstreams and phases, and rows that `v0.102.0` passes hold
  its figures; the text and two comments in `app.js` now say what is counted.
- **When sessions are read again.** The text now says that a transcript in a folder whose name begins as the project's own
  do counts too, as `plan.md` accepts under "Limits accepted".
- **No row read the words of the note's sums.** `S6-case-sums-to-all-records` now does; it fails on a copy whose sentence gives
  another sum.
- **A long uncaught error is cut at its first wrapped line.** Left as it is: a message gives one line.

## The charter's eleven questions

1. **A new thing where deepening would do?** The list deepens the project page; the reader was already shipped. One
   new route and one new option on the server.
2. **A fact with two homes?** No. A verdict is always the state tool's; the record holds which command ran. The
   server keeps the printed records in memory.
3. **Caches something fast in a file?** No. The one file kept is the reader's record, which outlives its source.
4. **A rule enforced only by prose?** No new rule. What the page must do is held by the suite's rows.
5. **Escalates enforcement without a cited failure?** No.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** No. The page has no control that starts or changes anything (row S11).
8. **An unmeasured claim about live state?** No. What is not known reads as not known: a cost, a day, a verdict
   from elsewhere.
9. **Tightens a contract?** No. Nothing under `plugins/keel-workflow/` changes. The reader's stored format goes from 1
   to 2; no release has carried format 1.
10. **One project's signal as every project's?** No. The operator chose the page's order and the costs for the
    dashboard as a whole (the spec's D3).
11. **A solved problem outside keel?** Pricing a transcript is; tying a cost to a phase by the state tool's own accepted
    command is keel's alone. The page uses the browser's own controls and no library.
