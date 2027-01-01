# Verify report — W110.2

Positive control: the lock-off copy of the new tool (`locks.enter` and `locks.assert_unchanged` emptied), run through the same race script as W110.2-C3 at offsets 0.70 and 0.01, printed `entries kept 28 of 40; missing ['old 4', 'old 6', 'old 8', 'old 9', 'old 10', 'old 12', 'old 13', 'old 14', 'old 16', 'old 17', 'old 18', 'old 19']; of these said so with exit 89: 11` and `LOST SILENTLY: 1`, so the script does see a lost write. Each other check's broken form is in its row.

Round 6. The section on the previous round was given. HEAD is 69c867b, and `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte. The old tool equals commit 9222838's (`git diff` prints nothing). Every probe that writes ran with `USERPROFILE` inside the round's scratch folder, or, where the value itself was under test, set to a path that does not exist. Before this report was written, the hash of every project file, the index's hash and `git status` were the same as at the start.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | A clone with the forwarder at the old path and `suites-scratch.patch` applied: all eight suites exit 0. Rows run, new tool then old tool, from the suites' own last lines: concurrent-writes 27, 27; dispatch-check 51, 51; outward-guard 43, 46; items 67, 67; quarantine 7, 7; signal-judgement 364, 364; ordered-plan 194, 194; shared-progress 253, 253; `0 failure(s)` in all sixteen. The patch's edits are within the check as D14(c) and D15 have it. Broken, a forwarder holding `exit 0` alone: every suite fails, exit codes shared-progress 6, concurrent-writes 6, the other six 1. |
| W110.2-C2 | PASS | run-by: agent | `old 48, new 48; in the old alone []; in the new alone []`; `answered 'unknown' or 'not built' with no options: []`; `made-up verb: 90 KEEL-STATE: Unknown command 'no-such-verb'. Run with no arguments for the verb list.` Broken: verb removed, `old 48, new 47; in the old alone ['answer-item']; in the new alone []`; verb added, `old 48, new 49; in the old alone []; in the new alone ['extra-verb']`. |
| W110.2-C3 | PASS | run-by: agent | 20 rounds a run, seven runs, each `entries kept 40 of 40; missing []; of these said so with exit 89: 0`, `LOST SILENTLY: 0`: an ordinary name (4 runs), `ΕΡΓΑΣΙΕΣ`, `İstanbul`, and the state home in Windows' short form, `ALONGH~1`. Broken, the lock-off copy in nine runs: `LOST SILENTLY: 1` at 0.70 and 0.01; three other runs lost 2, 13 and 1 entries, each refused with exit 89; the remaining five lost nothing. |
| W110.2-C4 | PASS | run-by: agent | `starts a program or a connection: ['proc.py:run subprocess.run']`. With `KEEL_OUTWARD=block`, six sending forms leave the fake gh's log at 0 bytes each. Broken: with a second call planted, `['proc.py:run subprocess.run', 'write_item.py:extra subprocess.run']`; with the block off the logs hold 879, 702, 255, 86, 85 and 281 bytes. |
| W110.2-C5 | PASS | run-by: agent | In each layout, old tool to `verify`, new tool to `delivered`, every command exit 0: `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True] \| delivered: True`. Broken: `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0; the index's hash was the same after it. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged and put back: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, and a second FAIL that the newest entry is headed 0.108.0 where marketplace.json says 0.109.0; `2 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | The six carried lines re-run on a share on both tools: all six still differ, limits 1 to 6 name each, and D14(b) approves them. Broken: the package as commit d75d2d7 holds it shows the same six differences. |
| W110.2-C8 | FAIL | run-by: agent | **Through `forward.ps1`, a command that could not be run exits 0 with nothing stored, where the old tool stores it.** A command line of 32,700 characters, given by `powershell.exe -File`: old `exit 0, stored True`; forwarder at the old path `exit 0, stored False`. See the next section for the cause, the reach and why it fails the check. The rest of the check holds. The script, on the final files: `897 case(s): 805 on forms that read, 145 of them refusals; 92 where PowerShell itself raises`, `116 writing case(s) of 1408 command(s), 567 of them refused`, `0 difference(s)`, exit 0, 1479 s. Broken: `--self-test` exits 0 in 486 s, all 34 lines start `ok: planted`, the first `planted nothing; no difference` and the other 33 a planted fault that was reported. |

## Overall

FAIL — W110.2-C8 fails on one defect, in `forward.ps1`: when Python cannot be started, the command reports success and its text is lost. The other seven checks pass, and the Python package itself showed no difference that fails the bound.

## The defect that fails W110.2-C8

**What happens.** `forward.ps1` ends with `& $fwExe @fwWords` and `exit $LASTEXITCODE`. If Windows refuses to start the program, PowerShell prints an error and goes on, and `$LASTEXITCODE` still holds the 0 left by `Find-StatePython`, which had just asked Python for its path. So the script exits 0 and nothing was done.

Measured, `add-goal` on a scratch project:

| How it was given | Old tool | Forwarder at the old path |
|---|---|---|
| `-File`, a line of 32,700, 32,740 and 32,765 characters | exit 0, stored | exit 0, **not stored** |
| in a session (`& <path> ...`), a text of about 27,000 characters, `"key": "value", ` over and over | exit 0, stored | exit 0, **not stored** |
| in a session, a text of 40,000 plain characters | exit 0, stored | exit 0, **not stored** |
| `-File` and in a session, the Python found cannot be started (a stand-in names a file that is no program) | not run | exit 0, **nothing done** |
| control: 1,000 to 32,300 plain characters, and two texts of 20,000 and 24,000 with quotes, both ways | exit 0, stored | exit 0, stored |

The only sign is an error on the error stream: `Program 'python.exe' failed to run: The filename or extension is too long`.

**Two causes meet.** Windows allows a command line of about 32,767 characters. The old tool takes any length inside a session, and by `-File` a line almost that long; the forwarder's own line to Python is longer than the one it was given. That limit alone would be a rare refusal. The exit code of 0 is what makes it a loss: a script, a hook or a session that reads the exit code takes the note, signal or handoff as stored.

**Why it fails.** D18 fails a difference, however rare, "if the new tool loses or misplaces data". It is rare: few people give a text of 27,000 characters. The changelog says of this file that it passes the line on "with each argument whole" and can stand at the old path, and no known limit names a length.

**What could be held against this.** Nothing calls the forwarder before the switch, and rounds 4 and 5 listed its differences apart without letting them decide. Those were refusals or changed values, seen and told; this one is reported as success. If the operator holds that the forwarder is outside W110.2-C8 until the switch, the row would pass on everything else in it, and this would be a defect to repair before W110.5.

## Differences in what is stored that do not fail the bound

For the operator to judge, each with my reason.

1. **A file named `com¹`, `com²`, `com³`, `lpt¹`, `lpt²` or `lpt³`, with a raised digit, with or without an ending.** Seen with `com¹.txt` and `lpt³`; `Test-Path` also denies `com²`.
   - `com¹.txt`: the old tool counts it as deleted, the new one records its real fingerprint and sees it change. The new answer is the better one.
   - `lpt³` without an ending: the new tool hands it to git, git cannot read it, and the verify gate is recorded without its fingerprint; the tool says so at that gate and at each later one. The old tool records the fingerprint.
   - As an artifact: `share-progress` exits 1 with the old tool and exports with the new.
   - Reason: I had to make these files through Windows' long form of a path, and nobody names a file so. Where the reading is missing nothing stored is lost, and the tool says that it was not taken.
2. **A file named `nul` with a blank after it.** The old tool cannot take the fingerprint, the new one can. Reason: only the long form of a path makes such a file.
3. **`TEMP` and `TMP` empty.** The old tool breaks in places: `signal`, and `add-goal` in a shared project, exit 1 and store nothing, and it leaves folders with odd names in the project. The new one works and stores. Reason: Windows always sets both, and the old tool's answer is a failure.
4. **`TEMP` a relative path.** The old tool leaves a folder of that name in the project, the new one does not. Reason: as above.
5. **A text holding a NUL character, typed in a session** (``"a`0b"``). The old tool stores it whole; through the forwarder the text ends at the NUL, exit 0, and options after it on the line are lost (then exit 90 if one was needed). Reason: no keyboard, editor or skill puts one there. It does cut a text without saying so, and the same repair could refuse it.
6. **Two folders whose names Windows takes for the same word**, such as `ß` and `SS`, in a shared project. For a tree in the second while the project is in the first, the old tool stores `.`, the project itself, and the new one `..\SS`. Seen in the one function that works out the stored folder, not run through a command. Reason: it takes two such folders side by side, and the new tool's answer is the right one.

## Differences that are neither stored nor sent

- `status` does not name a handoff called `aux.md`, `con.md`, `com1.md` or `prn.md` with the old tool, and names it with the new; stated in `plan.md`. Rare: `handoff -Next aux` or the like makes one.
- With the session's console set to UTF-16 (`[Console]::OutputEncoding=[Text.Encoding]::Unicode`) the forwarder says that no Python was found and exits 90. Rare: nobody sets a console so.
- Typed in a session, 73 lines of round 5's and 74 new ones. Apart from the long texts and the NUL above, what differs is an exit code of 1 for lines PowerShell refuses, which the changelog names, and a session whose location is the registry, which `plan.md` names. A `try { } catch` round a line PowerShell refuses catches nothing through the forwarder, since a script that exits raises no error. Round 5's quoted texts, `[switch]`, `$null` and `[char]` now agree.
- A `USERPROFILE` of blanks, or with a blank at its end: `init-project` exits 1 in both with another message, and leaves the same files.

## The repairs since round 5

All hold, in my own cases as well as in the script's.

- **How the forwarder finds Python.** 29 arrangements, 25 meant to work and 3 meant to be refused, came out as meant, and the awkward text was stored whole: two Python versions, the install manager's names alone, the `py` launcher alone, batch files (one that prints a line first, one that writes errors, one that fails the first time), virtual environments in folders with accents, brackets, a percent sign and Chinese letters, a wrong `PYTHONHOME`, functions named `python3`, strict mode, and a session that stops at errors. The 29th is the UTF-16 console above.
- **The script's own 116 writing cases, through the forwarder in place of `main.py`:** 1,408 commands, no difference in exit code, printed answer or stored bytes.
- **Folders made relative:** 3,000 random pairs against the old function, 154 differ: 121 hold a name ending in a full stop and 32 a path that is the top of a drive or share, in a form the tools do not pass on, and one is point 6 above.
- **Names of devices:** 230 names against `Test-Path`, 16 differ: 15 with a raised digit, and `nul` with a blank after it.
- **Files marked read-only, hidden or system, or all three**, at `dispatch-close`, `signals-target -Clear`, a stopped `share-progress` and `abandon`: no difference.

## Anything else I noticed

- **Either tool taking over from the other, at every step.** The script's 116 writing cases again, one copy run by the old tool alone and the other by a tool drawn at random for each command: 1,408 commands, no difference in exit code, printed answer or stored bytes.
- My other cases, 3,021 commands through both tools: 36 random stories of git edits, commits, branches and stashes between the gates; texts of about 17,000 characters; a plan of 80 more workstreams and 400 more phases; project folders with odd names; held files; changed environments. Beyond what is listed above, what printed as different came from my probe: hashes of files that hold their own time or path, and the folder in PowerShell's own error text.
- **Round 5's two unchecked points.** A state home on a network share: 51 commands in both layouts, the verify gate and `share-progress` among them, no difference. Six other values of `TEMP`: the two differences above and no other. Both ran with `KEEL_OUTWARD=block`, and `PATHEXT` was not touched.
- `compare-state-tools.py --projects`, on copies of this machine's projects: 6 compared, `0 project(s) differ`, exit 0.
- The changelog entry names no person and credits no decision to anyone.
- An untracked `scripts/__pycache__/` is in the project. It was there before this round's first command.
- Not checked: the wording of limits 4 and 7 was not measured again beyond C7's lines; round 4 reported it true.
