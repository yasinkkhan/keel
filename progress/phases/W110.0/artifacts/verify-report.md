# Verify report - W110.0

Positive control: the instruments behind the absence claims were each shown to find something. In `README.md`, `GETTING-STARTED.md` and `CONTRIBUTING.md` at 9222838, `grep -ic python` prints 0, 0, 0 and the same command for `powershell` prints 2, 8, 7. `git ls-remote origin refs/tags/v99.99.99` prints nothing at exit 0, and the same command for `refs/tags/v0.107.0` prints one line. The script comparing the spec's phase table with the `add-phase` commands prints `equal True`, and `False` once one scope is altered.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.0-C1 | PASS | run-by: agent | The heading names 2026-12-29 and commit 9222838. All 12 items re-taken. Tool: 10824 lines, 644749 bytes; 243 functions. Verbs in the help: 48, equal to `verbs.txt`. The eight suites: 795, 537, 702, 2120, 949, 441, 3480, 3585. Parser hits only in outward-guard and shared-progress, lock name only in concurrent-writes, items and signal-judgement. Both `Copy-Item` places copy the one tool file. `shape.py`: 1177 calls, 1926 verbs, 472 with more than one, 801280 command bytes, 86570 launcher bytes, 2536329 result bytes, over 65 transcripts (66 less the one it leaves out). `$KsAccepted` has 12 entries. The session-start hook matches the open count in the text of `signals -Brief`. The workflow has one job, `runs-on: windows-latest`. Bytes: `tree` 21811, help 10227, `signals` 639494, `signals -Cluster` 654; `status` 4969 against 4598, which the item says moves. Timings by run: `resolve` 738 to 750 ms, `status` 12336 ms, `tree` 6396 to 6615 ms (four runs), Python 109 to 111 ms. `wsl.exe -l` says it is not installed. |
| W110.0-C2 | PASS | run-by: agent | Five table rows, each with a scope and actor `agent`; `-RunOrder` 1, 2, 3, 4, 5 in `plan.md`; the spec's `keel:phases` marker and its **Run order** line both give W110.1 to W110.5 in that order. |
| W110.0-C3 | PASS | run-by: agent | 31 checks in section 5, all numbered, all saying what decides them, all with a `Broken instrument:` form (listed by script, then read). The controls that state an output already obtainable were run, five: W110.5-C2 (the old tool: `tree` 21811 and help 10227 bytes as stated, `status` 4969 today, `tree` over 6 s; each over its limit), W110.5-C3 (53 files, not zero), W110.5-C6 (`python` 0, 0, 0), W110.5-C7 (nothing printed), W110.5-C8 (today's reader on a synthetic transcript: `args [('record-verdict', 'W1.1', 'plan')]`, the other three ways `[]`). Also W110.1-C7's search: 30 files under `plugins/` name `keel-state.ps1`, 10 of them a `SKILL.md`. The rest need the new tool, or a later phase's fixture or fault. |
| W110.0-C4 | PASS | run-by: agent | All 29 requirement rows (8, 4, 6, 4, 7) name at least one check. Checks in no row: W110.1-C7, W110.2-C6 and W110.3-C4 say they bound the phase; W110.2-C5 says it covers R1. |
| W110.0-C5 | PASS | run-by: agent | D1 and D2 open `**Decided by the operator**`; D3 to D8 open `**Proposed by the planning session`. |
| W110.0-C6 | PASS | run-by: agent | The spec claims G1 and G5; both are in `CHARTER.md`, and `goal-coverage` lists W110 under each. |
| W110.0-C7 | PASS | run-by: agent | "**The next runnable phase is W110.1.**", first in the declared run order. |
| W110.0-C8 | PASS | run-by: agent | First half only: scope, actor and repos of the five commands equal the five table rows both ways, backticks removed (`equal True`). The second half is post-enact and was not checked: no row is registered yet. |

## Overall
PASS - every check holds on re-measurement; W110.0-C8's second half remains to be answered at record.

## Anything else I noticed

- W110.5-C2 mixes two ways of counting. Its 21,811 bytes for `tree` count the CRLF line ends the tool prints; its 9,673 counts LF only. The same shortened listing with CRLF is 9,725 bytes. Both are under the 10,500 limit.
- W110.5-C2 says the old tool fails each limit. No old-tool figure is given for the `signals` limit on the signal suite's fixture, and I did not measure one.
- The section 1 item on the dashboard gives its options as `-Phase`, `-Gate` and `-Ws`. The reader also reads `-Id` on `add-workstream`, `-Path`, and shortened names such as `-Ph` and `-Ga`. W110.5's port of that reader should not take the three as the whole list.
- W110.2-C5 says it covers R1, but the R1 row of W110.2 does not list it.
