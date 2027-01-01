# Verify report — W110.2

Positive control: each line was run on both tools on worlds of its own and every stored file compared. A line both tools must treat alike, `add-goal -Id G50 -Text plain`, came back `SAME old 0, new 0`; a line known to differ, 40,000 characters, came back `exit 0 90`, stored by the old tool alone. For "nothing calls `forward.ps1`", the same kind of search for `keel-state.ps1` over the same folders finds its callers.

Round 8, the brief closing round of D20(c). The section on the previous round was given. HEAD is 69c867b; `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte; the old tool equals commit 9222838's. Every probe that writes ran with `USERPROFILE` inside the round's scratch folder and `KEEL_OUTWARD=block`; `PATHEXT` was not touched. Before this report was written, the index's hash, `git status` and the hash of every project file were the same as at the start, the git-ignored `.remember/` folder of another tool aside. One slip of mine is named at the end.

**The carry holds.** `changes-round7.patch` and `changes-keel.patch`, each applied to its own clone of HEAD, give 1,006 indexed files each. `git ls-files -s` of the two differs in one file, `CHANGELOG.md`, and there only in the item on `forward.ps1`: its first two lines reworded, eight lines added. The first clone equals the one round 7 kept for itself, the second equals the project's index.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | Not run again, as D20(c) allows; the carry above holds. Round 7's result, from verify-report-round7.md, on the same `forward.ps1`: all eight suites exit 0 with `0 failure(s)`; concurrent-writes 27, dispatch-check 51, outward-guard 43, items 67, quarantine 7, signal-judgement 364, ordered-plan 194, shared-progress 253; the old tool 27, 51, 46, 67, 7, 364, 194, 253. Broken, a forwarder holding `exit 0` alone: every suite fails. |
| W110.2-C2 | PASS | run-by: agent | Not run again, as D20(c) allows; the carry above holds. Round 6's result, from verify-report-round6.md: `old 48, new 48; in the old alone []; in the new alone []`; `made-up verb: 90`; broken, a verb removed and a verb added each showed. |
| W110.2-C3 | PASS | run-by: agent | Not run again, as D20(c) allows; the carry above holds. Round 6's result, from verify-report-round6.md: seven runs of 20 rounds, each `entries kept 40 of 40; missing []`, `LOST SILENTLY: 0`; broken, the lock-off copy, `LOST SILENTLY: 1`. |
| W110.2-C4 | PASS | run-by: agent | Not run again, as D20(c) allows; the carry above holds. Round 6's result, from verify-report-round6.md: `starts a program or a connection: ['proc.py:run subprocess.run']`; with the block on, six sending forms left the fake gh's log at 0 bytes each; broken, the planted second call was named, and with the block off the logs were not empty. |
| W110.2-C5 | PASS | run-by: agent | Not run again, as D20(c) allows; the carry above holds. Round 6's result, from verify-report-round6.md: in each layout `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True]`, `delivered: True`; broken, `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | Run this round. `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0, `49 path(s) staged, 43 of them under plugins/`; the index's hash was the same after it. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged and put back: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, a second FAIL that the newest entry is headed 0.108.0 where marketplace.json claims 0.109.0, `2 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | Not run again, as D20(c) allows; the carry above holds, and the changelog's limits 1 to 7 are not among the lines changed. Round 6's result, from verify-report-round6.md: all six carried lines still differ, limits 1 to 6 name each, and D14(b) approves them; broken, the package of commit d75d2d7 shows the same six. |
| W110.2-C8 | FAIL | run-by: agent | Point 4 holds: nothing calls `forward.ps1`. Point 1 does not: listed fault 3 understates what the script does with the word `--%`. It names one silent command and a condition for it; the loss needs no such condition, it happens in five other forms tried, and in one form the script writes another option's value over a stored scope with exit 0. See the next section. The comparison script's figures are carried from verify-report-round6.md and were not run again, as D20(c) allows: `0 difference(s)` over 1,408 commands in 116 writing cases; `--self-test` reported all 33 planted faults. |

## Overall

FAIL — W110.2-C8 fails on the changelog's fault 3 alone, which leaves out most of a silent loss; the product is unchanged since round 7 but for that text, W110.2-C6 passes, and the other checks' results stand.

## The defect that fails W110.2-C8: fault 3 is understated

The text: "The word `--%` alone is dropped by PowerShell. Most such commands are then refused; `revise-phase` with another option beside `-Scope:'--%'` answers as if it had stored the scope."

Word for word it holds: most such commands are refused (26 of the 42 lines of my list that hold the word, 12 silent, 4 the same in both), and the named one answers so. But it reads as the one exception, and it is not. Each line typed in a session, on fresh worlds:

| Line | Old tool | Forwarder |
|---|---|---|
| `revise-phase -Phase W1.1 -Scope:'--%'`, no other option | scope stored as `--%` | `Revised W1.1.`, exit 0, scope not stored |
| `revise-phase -Phase W1.1 -Scope '--%' -Due 2027-09-01` | refuses the line, nothing written | `Revised W1.1.`, exit 0; **the stored scope `Scope of W1.1` is replaced by `2027-09-01`**, and no due date is stored |
| the same with `-PromptPath a.md` in place of `-Due` | refuses the line | exit 0, the scope is now `a.md` |
| `revise-phase` or `add-phase` with `-PromptPath:'--%'` last | stored | exit 0, no path stored |
| `revise-workstream -Id W1 -Goals G1 -Title:'--%'` | stored | `Revised workstream W1.`, exit 0, title not stored |
| `signal ... -Title:'--%'` | stored | `Filed signal`, exit 0, no title |
| `open-question ... -Answer:'--%'` | stored as answered | exit 0, `Logged an open question`, no answer |
| `add-goal -Id G50 -Text real '--%'` | refuses the line | `Added goal G50.`, exit 0 |

Why it fails: D20(a) let the script's faults stand on the condition that the changelog lists them, so the list is what the operator approves. A stored scope overwritten by another option's value is the worst thing this script was seen to do, and the list does not hint at it. Round 7 had already reported the last row; the others are from this round. The input itself is very rare, nothing calls the script, and the changelog says not to use it: whoever holds that against a fail should know that no sentence is false as written.

What would make it true, for example: "The word `--%` alone is dropped by PowerShell. Most such commands are then refused. Some are not: they answer as if they had stored the text, or store the next option's value in its place, as `revise-phase -Scope '--%' -Due <date>` does."

## The rest of the changelog's item, measured

Each of these holds.

- **Where it finds the package**: `tree` from the package's folder and from the folder above gives the old tool's output, 1,119 bytes, the same. Control: with no package beside it, exit 2.
- **PowerShell 7** (7.6.11): exit 90 and the old tool's words, the script's own name and path aside; nothing stored.
- **The kill**, with the real `forward.ps1` and `watch.py` and a stand-in tool holding a lock: two seconds after PowerShell was killed no Python was left and the lock was free. Control, the process not named: one Python left, the lock held.
- **Typed in a session**: `-Reopen:$true`, `-RunOrder 1kb` (stored as 1024) and `-Text '--'` are the same in both. `-Text a,b`: both refuse, the forwarder with exit 1.
- **Length and NUL**: 32,000 plain characters and 16,000 quotation marks are stored; 40,000 and 17,000, and a text with a NUL, are refused with exit 90. The old tool stores all five. The exact limit was measured in round 7 and not again.
- **`2>&1`**: the forwarder's refusal arrives as `ErrorRecord: KEEL-STATE: Goal 'G1' already exists.`; the old tool's goes past the pipe.
- **Fault 1**: in a function and in a script started with `&`, `$LASTEXITCODE = 0`: old `NOT saved`, `after: 94` and `after: 90`; forwarder `saved`, `after: 0`. With `$null` or 7 and a good command: old stores it, forwarder exit 90, not stored. Control, a function with no such variable: exit 90 in both.
- **Fault 2**: `see C:\temp\` and a line feed is stored with one backslash at the end by the old tool, two by the forwarder, exit 0, in a session and by `-File`. Control, with a carriage return before the line feed: the same in both.
- **Fault 4**: after a title with é, α and 中, `$o = & <tool> tree` held the characters 8212 233 233 945 20013 from the old tool and 233 233 945 from the forwarder; with the console at UTF-8 both gave all five. What is stored is the same.

**Nothing calls `forward.ps1`.** Outside the plan and the records, the name stands in `CHANGELOG.md`, in a comment of `keel.cmd` and in two comments of the package (`options.py`, `watch.py`). The launchers `keel` and `keel.cmd` start `main.py` themselves, and a search for the word `forward` in the plugins, scripts, hooks and workflows finds no other use.

## Anything else I noticed

- **Round 7's other findings that the text leaves out.** After `| Select-Object -First 1` the exit code is -1 though the command was stored (measured again: old none, forwarder -1). With `$ErrorActionPreference='Stop'` and `2>$null` a refusal stops the script (measured again: old `after: 90`, forwarder ends with 1). `-Path K:\` on a drive made in that session is refused with exit 90 (measured again). After a dropped `--%`, `%NAME%` in a later text is replaced (not run again). The first misreports a success as a failure and deserves a line in the list; the others lose nothing silently. I would not fail the check on these alone.
- That `-OutVariable` sets nothing is among the limits of 0.96.0, which the entry says stand.
- The reworded first lines credit nothing to anyone and name no person.
- An untracked `scripts/__pycache__/` is in the project. It was there before this round's first command.
- **A slip of mine.** To read the verb list I ran the project's own copy of the new tool once with no arguments, without setting `USERPROFILE` to the scratch folder, which the brief forbids. It printed the list, exit 0; I found no file changed in the top two levels of the state home in that minute, and did not look deeper. It also left a `__pycache__` folder of 43 files in the package's folder, which was not there at the start; I removed that folder and nothing else.
