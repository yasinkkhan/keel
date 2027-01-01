# Verify report — W110.2

Positive control: the lock-off copy of the new tool (`locks.enter` and `locks.assert_unchanged` emptied), run through the same race script as W110.2-C3 at offsets 0.35 and 0.006, printed `entries kept 34 of 40; missing ['old 0', 'new 1', 'old 2', 'old 5', 'old 6', 'old 7']; of these said so with exit 89: 3` and `LOST SILENTLY: 3`, so the script does see a lost write. Each other check's broken form is in its row.

Round 5. The section on the previous round was given. HEAD is 69c867b, and `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte. The old tool equals commit 9222838's, line endings aside. Every probe that writes ran with `USERPROFILE` inside the round's scratch folder, or, where the value itself was under test, set to a path that does not exist. Before this report was written, the hash of every project file, the index's hash and `git status` were the same as at the start.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | A clone with the forwarder at the old path and `suites-scratch.patch` applied: all eight suites exit 0. Rows run, new tool then old tool, from the suites' own last lines: concurrent-writes 27, 27; dispatch-check 51, 51; outward-guard 43, 46; items 67, 67; quarantine 7, 7; signal-judgement 364, 364; ordered-plan 194, 194; shared-progress 253, 253; `0 failure(s)` in all sixteen. The patch's edits are within the check as D14(c) and D15 have it. Broken, forwarder holding `exit 0` alone: every suite fails, exit codes shared-progress 6, concurrent-writes 6, the other six 1. |
| W110.2-C2 | PASS | run-by: agent | `old 48, new 48; in the old alone []; in the new alone []`; `answered 'unknown' or 'not built' with no options: []`; `made-up verb: 90 KEEL-STATE: Unknown command 'no-such-verb'. Run with no arguments for the verb list.` Broken: verb removed, `old 48, new 47; in the old alone ['answer-item']; in the new alone []`; verb added, `old 48, new 49; in the old alone []; in the new alone ['extra-verb']`. |
| W110.2-C3 | PASS | run-by: agent | 20 rounds a run, seven runs, each `entries kept 40 of 40; missing []; of these said so with exit 89: 0`, `LOST SILENTLY: 0`: an ordinary name (4 runs), `ΕΡΓΑΣΙΕΣ`, `İstanbul`, and the state home in Windows' short form, `ALONGH~1`. Broken, the lock-off copy in nine runs: `LOST SILENTLY: 3` at 0.35 and 0.006, `LOST SILENTLY: 1` at 0.40 and 0.01 (the lock-on run at those last offsets kept 40 of 40); the other seven lost nothing. |
| W110.2-C4 | PASS | run-by: agent | `starts a program or a connection: ['proc.py:run subprocess.run']`. With `KEEL_OUTWARD=block`, six sending forms leave the fake gh's log at 0 bytes each. Broken: with a second call planted, `['proc.py:run subprocess.run', 'write_item.py:extra subprocess.run']`; with the block off the logs hold 879, 702, 255, 86, 85 and 281 bytes. |
| W110.2-C5 | PASS | run-by: agent | In each layout, old tool to `verify`, new tool to `delivered`, every command exit 0: `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True] \| delivered: True`. Broken: `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0; the index's hash was the same after it. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, `1 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | The six carried lines re-run on a share on both tools: all six still differ, limits 1 to 6 name each, and D14(b) approves them. Broken: the package as commit d75d2d7 holds it shows the same six differences. |
| W110.2-C8 | FAIL | run-by: agent | **My own cases found differences in what is stored, on sound stored files, that no limit names; D14(a) fails each however rare.** They are in the next section. The script itself, on the final files: `897 case(s): 805 on forms that read, 145 of them refusals; 92 where PowerShell itself raises`, `111 writing case(s) of 1382 command(s), 563 of them refused`, `0 difference(s)`, exit 0, 1449 s. `--projects`: `0 project(s) differ`, exit 0. An own story of two refused commands is reported: `the old tool refused every command, so nothing written was compared`. Broken: `--self-test` exits 0 in 446 s, all 29 lines start `ok: planted`, the first being `planted nothing; no difference` and the other 28 a planted fault that was reported. |

## Overall

FAIL — W110.2-C8 fails: the two tools store different things when a project holds a file with a device-like name such as `aux.txt`, and in three rarer situations; the other seven checks pass.

## Differences in what is stored (each fails W110.2-C8)

1. **A file with a device-like name among the project's changed files**: run with `aux.txt`, `nul.txt` and `COM1`. This is the most ordinary of the four: on this Windows 11, `aux.txt`, `nul.txt`, `con.md`, `com1.log` and `prn.c` can be made by an ordinary write.
   - `record-verdict -Gate verify`: both exit 0. The old tool stores the fingerprint of what was checked. The new one stores none and prints `its binding could not be taken: git hash-object failed in '<project>' (exit 128, 0 of 1 hashed): fatal: could not open 'aux.txt' for reading: No such file or directory`.
   - So with the new tool nothing later can say that the checked files moved. `dispatch-open` stores a record without its readings in the same way, and `dispatch-close`, `record-verdict -Gate human` and `status` then say that they cannot compare.
   - `share-progress` with an artifact called `aux.txt`: old exit 1, `Copy-Item : Cannot find path`, nothing exported; new exit 0, the project exported.
   - An artifact named exactly `nul` goes the other way: the old tool cannot take the fingerprint and the new one does. Rarer, since only a long-form path can make that file.
   - Cause: `psrules.is_file` and `exists` ask Python, which says such a file is there. The old tool's `Test-Path -PathType Leaf` says it is not, and the old tool then counts the file as deleted and never gives it to git.
2. **A read-only file that a command deletes.** With the file's read-only mark set:
   - `dispatch-close` on a read-only dispatch record: old exit 0, record removed; new exit 1, `[WinError 5] Access is denied`, record kept. The next `dispatch-open` of that name is refused by the new tool (exit 90), and `status` goes on warning of it.
   - `signals-target -Clear` on a read-only `signals-target.txt`: old exit 0, destination cleared; new exit 1, and the destination stays chosen. The user asked for reports to stop and they would not, though the command does say that it failed.
   - `share-progress` that fails near its end (`state.json` or `keel.json` held by another program) with a read-only artifact: the old tool takes back all it had copied; the new one leaves `progress/phases/W1.1/artifacts/plan.md` behind.
   - Cause: `os.remove` in `write_gate.py` (line 165) and `write_signal.py` (line 241), and `shutil.rmtree(folder, ignore_errors=True)` in `write_project.py` (line 367), where the old tool removes such files all the same. In a shared project, read-only files removed by `abandon` gave no difference.
   - Rare: keel never sets the mark; a backup, a copy from read-only media or a person can.
3. **`USERPROFILE` on a drive that is not there, or written in quotes.** `init-project -Title t -NoGit`: both exit 1, but the new tool leaves a `keel.json` in the project folder and the old one stores nothing. Other commands exit 91 or 90 where the old one exits 1, and `list` exits 0 with `No keel projects yet.` where the old one exits 1. This is the neighbour of round 4's missing `USERPROFILE`: `paths.assert_home` looks only for a missing or empty value. Rare, but a home on a network drive that is not connected would do it.
4. **An accented folder typed in another letter case for a repository that is later no longer declared there.** The project is in `CafÉ\one`, the repository was added as `...\café\lib`, and its path in `keel.json` was changed to `../moved` after the verify gate. `share-progress` stores the tree's folder as `..\..\café\lib` with the old tool and `..\lib` with the new. Control, a folder of plain letters: `..\lib` with both. Cause: `binding_write.shared_dir` uses `os.path.relpath`, which folds accented letters, where the old tool's `MakeRelativeUri` does not. Very rare, and the new tool's answer is the better one.

The comparison script has no case for any of these, so its `0 difference(s)` says nothing about them.

## For the operator to judge

- **`TEMP` set to a path Windows cannot hold (`a|b`).** Windows PowerShell then refuses to run the old tool at all (`Cannot dot-source this command because it was defined in a different language mode`, exit 1), while the new one works and stores. The old tool gives no answer of its own to compare with. The verdict does not rest on it.

## The forwarder inside a PowerShell session

Lines typed in a session (`& <path> ...`), not through `powershell.exe -File`. Nothing calls the forwarder yet, so this decides nothing here; it does matter before the switch. Of 46 lines like round 4's, 10 print as different, all of them what the changelog already says: lists are refused with exit 1, and `2>&1` wraps the error text. Among 73 further lines these differ and no limit names them:

- `-Reopen:([switch]$true)`: the old tool reopens the project; through the forwarder exit 1.
- `conclude-project ... -Reopen:$null`: the old tool concludes; through the forwarder exit 1.
- `-RunOrder ([char]'7')`: 55 is stored by the old tool, 7 through the forwarder.
- A quoted text that looks like an option, `-Text '--'`, `-Text '-Id'` or `-Text '-Title:x'`: stored by the old tool; through the forwarder exit 1. The likeliest of these to be met.
- An array splatted onto the line (`& <path> @a`): the old tool fails and stores nothing; through the forwarder the command works.
- After `Set-Location HKCU:\`, `status`: old exit 91; the forwarder reads the process's own folder and exits 0.

## Differences judged rarer than D11's bound

None that is neither stored nor sent, apart from the exit codes of other commands under point 3. Where another program holds a file, the two tools' refusals differ in PowerShell's own wrapping of the message, which D9 and D10 exempt.

## Anything else I noticed

- My own cases ran 1,740 commands through both tools (1,038 on read-only and held files, 527 on environment variables, folder letter case, forms of `add-repo` and files with old dates, 99 on device names, 76 under console code pages 65001 and 1252). Beyond the differences above, the lines that printed as different came from my probe: hashes of files that hold their own path or time, and person ids.
- **A slip of mine against the brief.** The run that varied environment variables had the outward block off, with a fake gh first on the path and `PATHEXT` untouched; the brief asks for the block to stay on. Nothing was sent: all ten `signals-push -Apply` lines were refused before sending, and all 142 fake gh logs are 0 bytes.
- **Not checked.** One probe was denied by the session's automatic permission check. It would have, among other things, unset `KEEL_OUTWARD` for a push, tried more values of `TEMP`, and put the state home on a network share. I did not run those parts another way, so a state home on a share and other `TEMP` values are untested. I also did not measure the wording of limits 4 and 7 again this round; round 4 reported it true.
- An untracked `scripts/__pycache__/compare-state-tools.cpython-314.pyc` is in the project. It was there before this round's first command.
