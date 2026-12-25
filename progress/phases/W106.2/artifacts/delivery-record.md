# W106.2 - delivery record

**Phase:** W106.2, the page. Delivered 2026-12-25.

**Evidence, repo keel:** commit `cb83a29` on `main`, and `changes-keel.patch` beside this record, taken before it.

**What it produced:** the dashboard's page starts and continues Claude Code sessions and carries their conversation: Start or
Continue, or the reason, at every place that shows an unfinished item; the choices bar; the session panel with permissions,
questions, replies, stop and end, at an address of its own; a line on the home list for each session that waits. On the server,
`start` on the human-gate entries of the overview, `cacheSeconds` in a session's reading, and choices kept only when the list was read.
Suites: the page's new part `-Only talk` (72 rows), two rows for the reader, eight more for the runner. No version moved, no release.

**The defect W106.1 shipped is repaired:** a session starts where Windows gives no Documents folder. The runner suite passed on
GitHub from a temporary branch, 80 cases, 0 failures (run 51825261798); the branch is deleted.

**What later phases should know:**

- **A box to write to a session in must not be a form field.** Edge keeps what is typed in one in its own files (the session file; its form
  data in `Web Data`), text that was sent among it; `autocomplete="off"` stops only the first. The three boxes are `textBox` in `app.js`, an
  editable element that is no form field and behaves as a text area. It takes over the paste and drop of text that ends in a line break.
  Text put in some other way must go through it too.
- **Differences from a text area that are left:** a paste that ends in a line break takes two undos; Ctrl+Backspace on a line holding only a
  space takes the line break before it too. The plan's "837 sequences, 0 different" did not try that key; the verifier found it.
- **A held press on a project's name in the menu can be lost**, because the menu is built anew every 2 s. `v0.103.0` does the same.
- **No real Claude Code session was started from the page**, only the stand-in. The paid rows of the runner suite did not run in this phase.

**Items the verify report noted without deciding on them:**

1. The Ctrl+Backspace difference: left, since the box shows what it sends. Named above.
2. Two undos for such a paste: left, no check forbids it. Named above.
3. `T11-case-quarantined-by-its-code` failed once, in a probe run of the verifier's: left as it is, since an edit of the suite would have
   called for another verify round. W106.3's prompt asks for the row to press again until the project's page is there.

**How it went:** plan review round 1 returned 5 findings, all answered. Verify round 1 failed C11 (the browser kept typed text), round 2
failed C5 (pasted text ending in a line break) with a fault the first repair brought in, and round 3, each by a fresh verifier, passed all
11 checks. The three iterations were used. The operator approved on 2026-12-25.

**GitHub's suites run** for `cb83a29` had not ended when this was written; no check of this phase rests on it. The page's suites had not
run there with this change before.

**Added after delivery, 2026-12-25: that run passed.** Run 51849487339 for `cb83a29` concluded `success` in 1 h 43 min, of the 150 minutes the
workflow allows: all sixteen suites, 0 failures, the page suite with 245 cases and the runner suite with 80 among them.

**Next phase's prompt:** `plan/prompts/W106.3-prompt.md`, registered with `revise-phase -Phase W106.3 -PromptPath
plan/prompts/W106.3-prompt.md`.

Docs impact: none

Remaining phases: unchanged
