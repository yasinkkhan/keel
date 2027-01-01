# Verify report — W110.2

Positive control: each line was run on both tools on fresh worlds of its own and what each stored was compared. A line both must treat alike, `add-goal -Id G50 -Text plain`, came back `SAME old 0, new 0`, stored by both; a line known to differ, `add-goal -Id G201` with a text ending in a backslash and a line feed, came back `DIFF`, one backslash stored by the old tool and two by the forwarder. So the probe sees a difference, and the forwarder is the copy under test.

Round 9, the last, brief closing round, as D21 bounds it. The section on the previous round was given. HEAD is 69c867b; `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte; the old tool equals commit 9222838's. Every run of either tool had `USERPROFILE` inside the round's scratch folder and `KEEL_OUTWARD=block`; `PATHEXT` was not touched. Before this report was written, the index's hash, `git status` and the hash of every project file were the same as at the start, the git-ignored `.remember/` folder of another tool not looked at.

**The carry holds.** `changes-round8.patch` and `changes-keel.patch`, each applied to its own clone of HEAD, give 1,006 indexed files each. `git ls-files -s` of the two differs in one file, `CHANGELOG.md`, and there only in the item on `forward.ps1`: a line break moved, the sentence that opens the list, fault 3, and the new fault 5. The first clone's list equals that of the clone round 8 kept, the second's equals the project's index.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | Not run again, as D21 allows; the carry above holds. Round 7's result, from verify-report-round7.md, on the same `forward.ps1`: all eight suites exit 0 with `0 failure(s)`; concurrent-writes 27, dispatch-check 51, outward-guard 43, items 67, quarantine 7, signal-judgement 364, ordered-plan 194, shared-progress 253; the old tool 27, 51, 46, 67, 7, 364, 194, 253. Broken, a forwarder holding `exit 0` alone: every suite fails. |
| W110.2-C2 | PASS | run-by: agent | Not run again, as D21 allows; the carry above holds. Round 6's result, from verify-report-round6.md: `old 48, new 48; in the old alone []; in the new alone []`; `made-up verb: 90`; broken, a verb removed and a verb added each showed. |
| W110.2-C3 | PASS | run-by: agent | Not run again, as D21 allows; the carry above holds. Round 6's result, from verify-report-round6.md: seven runs of 20 rounds, each `entries kept 40 of 40; missing []`, `LOST SILENTLY: 0`; broken, the lock-off copy, `LOST SILENTLY: 1`. |
| W110.2-C4 | PASS | run-by: agent | Not run again, as D21 allows; the carry above holds. Round 6's result, from verify-report-round6.md: `starts a program or a connection: ['proc.py:run subprocess.run']`; with the block on, six sending forms left the fake gh's log at 0 bytes each; broken, the planted second call was named, and with the block off the logs were not empty. |
| W110.2-C5 | PASS | run-by: agent | Not run again, as D21 allows; the carry above holds. Round 6's result, from verify-report-round6.md: in each layout `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True]`, `delivered: True`; broken, `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | Run this round. `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0, `49 path(s) staged, 43 of them under plugins/`; the index's hash was the same after it. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged and put back: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, a second FAIL that the newest entry is headed 0.108.0 where marketplace.json claims 0.109.0, `2 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | Not run again, as D21 allows; the carry above holds, and the changelog's limits 1 to 7 are not among the lines changed. Round 6's result, from verify-report-round6.md: all six carried lines still differ, limits 1 to 6 name each, and D14(b) approves them; broken, the package of commit d75d2d7 shows the same six differences. |
| W110.2-C8 | PASS | run-by: agent | Run this round: faults 3 and 5 of the changelog's list, and faults 1 and 2 again, all true on both tools; see the next section. Carried, not run again, as D21 allows: the comparison script's figures from verify-report-round6.md, `0 difference(s)` over 1,408 commands in 116 writing cases, and `--self-test` reporting all 33 planted faults; from verify-report-round8.md, that nothing calls `forward.ps1`, and its measurements of the sentences that stand unchanged. |

## Overall

PASS — what the changelog says of `forward.ps1` holds, nothing else in the product changed since round 8, and W110.2-C6 passes; the other checks' results are carried.

## The changelog's text on `forward.ps1`, measured

Each line stood in a script file run by `powershell.exe -File`, the tool called with `&`.

**Fault 3, as now worded, holds.** Of 16 lines that hold the word `--%` alone, written in quotes, the forwarder refused 9, answered 6 as if all was well, and did the same as the old tool in 1. The six:

| Line | Old tool | Forwarder |
|---|---|---|
| `revise-phase -Phase W1.1 -Scope '--%' -Due 2027-09-01` | refuses the line, nothing written | `KEEL: Revised W1.1.`, exit 0; stored scope `2027-09-01`, no due date |
| the same with `-PromptPath a.md` in place of `-Due` | refuses the line, nothing written | `KEEL: Revised W1.1.`, exit 0; stored scope `a.md` |
| `revise-phase -Phase W1.1 -Scope:'--%'` | scope stored as `--%` | `KEEL: Revised W1.1.`, exit 0; scope unchanged |
| the same with `-Due 2027-09-01` before it | both stored | `KEEL: Revised W1.1.`, exit 0; the date stored, the scope not |
| `open-question ... -Answer:'--%'` | stored as the answer | exit 0, `Logged an open question`, no answer stored |
| `add-goal -Id G50 -Text real '--%'` | refuses the line, nothing written | exit 0, the goal stored as `real` |

Controls: `--%` inside a longer text is stored alike by both; a real scope with `-Due` is stored alike by both.

**Fault 5 holds.** 18 commands that succeed, each followed by `| Select-Object -First 1`: `$LASTEXITCODE` is -1 after the forwarder in all 18, and is not set by the old tool. 16 of them write (`add-goal`, `revise-phase`, `note-friction`, `handoff`, `add-phase`, `open-question`, `signal`, `revise-goal`, `abandon`, `new-iteration`, `conclude-project`): all were stored, and the project's state file is the same as the old tool's, times aside. Controls: without the pipe, 0 in both; with `-First 5` on a one-line answer, 0 in both.

**Faults 1 and 2, taken again, hold.** With `$LASTEXITCODE = 0` in the calling function a refused command gives `NOT saved`, `after: 94` from the old tool and `saved`, `after: 0` from the forwarder; with `$null` or 7 a good command is stored by the old tool and refused with exit 90 by the forwarder. The text ending in a backslash and a line feed is stored with the backslash twice, exit 0, in a session and by `-File`; with a carriage return before the line feed both store the same. Also taken again and true: `-RunOrder 1kb`, `-Text '--'`, and `-Text a,b` refused with exit 1.

**The sentence that opens the list** ("These are known, and there may be more") is true: see the next section. Fault 4 and the item's other sentences stand as round 8 measured them and were not run again.

## Anything else I noticed

- **Fault 5 is worded a little wide.** A command the tool refuses prints nothing to the pipe, so after `| Select-Object -First 1` its exit code is right: 90 in both tools for a goal that exists. The -1 comes only when a line of output arrives and ends the pipe. I do not hold that against the text: it describes what goes wrong, and here nothing does.
- Faults the list leaves out, which D21 says do not fail the check, all from round 8's report and not run again: with `$ErrorActionPreference='Stop'` and `2>$null` a refusal stops the calling script with exit 1; `-Path` on a drive made in that session is refused with exit 90. Round 7 reported one more: after a dropped `--%`, `%NAME%` in a later text is replaced.
- An untracked `scripts/__pycache__/` is in the project. It was there before this round's first command.
