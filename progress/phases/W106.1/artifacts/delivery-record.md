# W106.1 - delivery record

**Phase:** W106.1, the runner. Delivered 2026-12-25.

**Evidence, repo keel:** commit `f686a47` on `main`, and `changes-keel.patch` beside this record, taken before it.

**What it produced:** the dashboard's server starts, continues, answers, interrupts and ends Claude Code sessions, in
`keel-runner.ps1` beside `keel-dashboard.ps1`; nine guarded routes; the settings file; `pageSessions` in the overview and
`start` on each unfinished item of a project; the suite `scripts/test-dashboard-runner.ps1` (72 rows, and 12 paid ones
under `-Live`) and section 31 of `scripts/check-suite-docs.ps1`. `keel-surfaces` 0.8.0, marketplace 0.104.0, no release.
The page has no control for any of it until W106.2.

**The paid rows** (`-Live`, 2026-12-25, Haiku, `live-run.txt`), 12 of 12 passed:

| Row | What came back |
|---|---|
| a made-up flag is refused (control) | exit 1 |
| the choices are read | after 1 s |
| a start loads keel's entry skill | `keel-workflow:using-keel`, then the orchestrator, in a scratch keel project |
| a start reaches a result | success, 14 servers named |
| a permission is allowed | the file it asked to write was there |
| a question with several choices | "Town: Oslo; fruits: Apple, Plum." |
| a stop withdraws a waiting permission | the session then waited on a reply |
| the mode is switched | acceptEdits |
| a session resumed by id remembers | the word it was given |
| a permission left waiting ten minutes | still answered, after 610 s |
| a server killed in the middle of a turn | 2 processes before, none after |
| nothing left behind | nothing naming the scratch project in `.keel` or `.claude` |

Cost: 0.0494 dollars together (0.0218 the first session, 0.0134 the second, 0.0142 the second resumed), less the turn that
was killed, whose cost Claude Code did not report.

**A session in a plain terminal does leave a file in `.claude\sessions`**, with entrypoint `cli`, as one in an editor does
with `claude-vscode`. The server counted both (`real-reading.txt`; the verifier's second run agreed).

**What later phases should know:**

- **A denial's words can be taken for tool output.** Haiku, refused with "No. This is a test: do nothing more ...", wrote
  that the tool had returned that text instead of its result, and went on. The words arrive as the tool's result. So
  on the page, Stop and a reply are the sure way to change a session's course, and Deny refuses that one request.
- **The paid rows leave empty folders** at `%TEMP%\claude\<code>\<session id>\started`, one per session, which the suite does not
  clean (verifier's first note). Those of this run were removed by hand. W106.3, which changes the `-Live` rows,
  should clean them by session id.

**Items the verify report noted without deciding on them:** the empty folders are the point above. The second, a page suite run the
verifier's own cleanup had broken, was run again by the verifier and passed; nothing is owed.

**How it went:** plan review round 1 returned 10 findings, nine answered in the plan and one put to the operator. Verify round 1,
by a fresh verifier, passed all 17 checks. The operator approved on 2026-12-25 and decided that an unowned close-out or
workstream to plan stays refused on the page, recorded as D18 of the spec.

**GitHub's suites run** for `f686a47` had started and not ended when this was written; no check of this phase rests on it.
The page of the run: `gh run view 51812633886`.

**Added after delivery, 2026-12-25: GitHub's suites run failed, on a defect in what this phase shipped.** Run
51812633886 for `f686a47` ended in failure: fifteen suites passed and `scripts/test-dashboard-runner.ps1` did not. No
session starts on a machine where Windows gives no Documents folder. `Start-KrProcess` in `keel-runner.ps1` joins
`[Environment]::GetFolderPath('MyDocuments')` with the module folder's name, and that call answers an empty text when the
folder does not exist, as on GitHub's runner under the suite's scratch user folder. Reproduced here with the Music folder,
which gives the same empty text and the same message; the Documents folder of this machine exists, so no local run
showed it. The run's other failures in that suite look like consequences of no session starting, which is not proven.
Neither the plan review, the 72 rows nor the verifier could see it on this machine. The repair is the first item of
W106.2's prompt.

**Next phase's prompt:** `plan/prompts/W106.2-prompt.md`, registered with `revise-phase -Phase W106.2 -PromptPath
plan/prompts/W106.2-prompt.md`.

Docs impact: none

Remaining phases: unchanged
