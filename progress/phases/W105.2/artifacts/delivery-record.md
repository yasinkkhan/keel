# W105.2 - delivery record

**Phase:** W105.2, the list, the cost and the release, last of two phases of W105 (the dashboard shows each
workstream's session history and each phase's cost at list price). Delivered 2026-12-24.

**Evidence, repo `keel`:** commit `7978e97`, pushed to `main`; patch
`progress/phases/W105.2/artifacts/changes-keel.patch`. Released as marketplace 0.103.0, with keel-surfaces 0.7.0.

**W105.2-C13, declared `post-enact`: holds.** `git ls-remote origin` gives
`7978e977785845e23dd57113f22a399d3cf37ac3` for `main`, `release` and the tag `v0.103.0`. GitHub's suites run 51692241964 for
that commit concluded `success`: fifteen suites, 0 failures, the dashboard's at 175 cases and the reader's at 117.

**What it produced:** a project's page opens on one list: its sessions by day as cards, a Next marker, then every
unfinished phase in run order. The goals and plan fold below it, with a box of sessions per workstream and a cost per
phase. The server runs the session reader by itself, off its request loop. Rows: 14 new in the reader's suite, and a fourth
session in the page's, which `-Only list` runs alone (45 cases with the harness rows).

**How it went:** the plan review returned 8 findings, all answered. Verify passed C1 to C11 in all three rounds. Rounds 1
and 2 each failed C12 on two statements of `SKILL.md`; round 3 passed C12 too. All three iterations were used.

**The operator's approval (2026-12-24, "proceed with recommendation"):** the change and its release. They were shown one
departure from the spec: a card that recorded the `enact` gate says "sent something out" only for a verdict of `DONE`,
and otherwise "nothing to send out", "sending held back" or "enact step recorded", because the one wording would be untrue.

**What became of what W105.1 left:**

- *A fork's start, days and modes in two rare shapes:* fixed, with rows, also after the source is deleted.
- *A fork whose only own response is a `<synthetic>` note:* it now gets no record; a row holds it.
- *The script's header:* it now names the file names that are kept, and the fork rule with its remaining limit.
- *A command run inside a script file, or whose line was cut, is in no record:* stands; a known limit in the changelog.
- *The figure is a little under Claude Code's own:* the page says list price and not the amount billed.
- *`unlisted` and the ids passed:* the server passes every phase id of the report, delivered ones included.
- *The limit on session files, 90 days on this machine:* left at 90. The server records sessions only while it runs, so the
  limit still decides how long an unrecorded transcript waits. The setting is the operator's.

**Items the verify reports noted rather than failed:**

- *A child's uncaught error left an empty reason* (round 1): fixed, with a row.
- *A phase added after a reading waits for a transcript to move* (round 1): nothing done. D9 has the reader start only when
  one moved, and a session at work writes its transcript moments later.
- *A long uncaught error is cut at its first wrapped line* (round 2): nothing done; a message gives one line.
- *No row read the words of the note's sums* (round 2): `S6-case-sums-to-all-records` now does.
- *Two `-Only list` runs begun in the same second can take the same port* (round 3): nothing done. The repository's own check
  runs the suite once, and `-Only pages` beside `-Only list` does not clash.

**Not run by hand:** `scripts/check-suite-docs.ps1 -Strict`. GitHub's run holds its fifteen suites.

**Records on this machine:** trying the page on keel's own project wrote 45 records under
`%USERPROFILE%\.keel\dashboard\sessions\keel\`, as the server does from now on. They are not part of the repository.

Docs impact: none

Remaining phases: no phases remain
