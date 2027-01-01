# Verify report — W110.2

Positive control: the lock-off copy of the new tool (`locks.enter` and `locks.assert_unchanged` emptied), run through the same race script as W110.2-C3 at offsets 0.42 and 0.004, printed `entries kept 36 of 40; missing ['old 2', 'new 4', 'old 7', 'old 10']; of these said so with exit 89: 2` and `LOST SILENTLY: 2`, so the script does see a lost write. For the differences under W110.2-C8 the control is the old tool on both sides: the ten stories that show the first one gave `90 command(s), 90 exit 0 on the old tool, 0 differ`. Each other check's broken form is in its row.

Round 4. The section on the previous round was given. Every probe that writes ran with `USERPROFILE` set to a folder inside the round's scratch folder, or, for the one probe about a missing `USERPROFILE`, on a temporary drive letter that stood for such a folder. Every probe that could send had the outward block set or a fake gh first on the path. The old tool equals commit 9222838's, line endings aside. `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | A clone with the forwarder at the old path and `suites-scratch.patch` applied: all eight suites exit 0. Rows run, new tool then old tool, from the suites' own last lines: concurrent-writes 27, 27; dispatch-check 51, 51; outward-guard 43, 46; items 67, 67; quarantine 7, 7; signal-judgement 364, 364; ordered-plan 194, 194; shared-progress 253, 253; `0 failure(s)` in all sixteen. The patch's edits are within the check as D14(c) and D15 have it. Broken, forwarder holding `exit 0` alone: every suite fails, exit codes shared-progress 6, concurrent-writes 6, the other six 1. |
| W110.2-C2 | PASS | run-by: agent | `old 48, new 48; in the old alone []; in the new alone []`; `answered 'unknown' or 'not built' with no options: []`; `made-up verb: 90 KEEL-STATE: Unknown command 'no-such-verb'. Run with no arguments for the verb list.` Broken: verb removed, `old 48, new 47; in the old alone ['answer-item']; in the new alone []`; verb added, `old 48, new 49; in the old alone []; in the new alone ['extra-verb']`. |
| W110.2-C3 | PASS | run-by: agent | 20 rounds a run, seven runs, each `entries kept 40 of 40; missing []; of these said so with exit 89: 0`, `LOST SILENTLY: 0`: an ordinary name (4 runs, two of them at the offsets where the lock-off copy loses entries), `ΕΡΓΑΣΙΕΣ`, `İstanbul`, and the state home in Windows' short form, `ALONGH~1`. Broken, the lock-off copy in nine runs: `LOST SILENTLY: 2` at 0.42 and 0.004, `LOST SILENTLY: 1` at 0.35 and 0.006; in the other seven nothing was lost silently, though two of them lost 9 and 5 entries that the old tool refused at exit 89. |
| W110.2-C4 | PASS | run-by: agent | `starts a program or a connection: ['proc.py:run subprocess.run']`. With `KEEL_OUTWARD=block`, six sending forms leave the fake gh's log at 0 bytes each. Broken: with a second call planted, `['proc.py:run subprocess.run', 'write_item.py:extra subprocess.run']`; with the block off the logs hold 879, 702, 255, 86, 85 and 281 bytes. |
| W110.2-C5 | PASS | run-by: agent | In each layout, old tool to `verify`, new tool to `delivered`, every command exit 0: `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True] \| delivered: True`. Broken: `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0; the index's hash was the same after it. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, `1 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | The six carried lines re-run on a share on both tools: all six still differ, limits 1 to 6 name each, and D14(b) approves them. The new wording of limits 4 and 7 is true as measured: see the last section. Broken: the package as commit d75d2d7 holds it shows the same six differences. |
| W110.2-C8 | FAIL | run-by: agent | **My own cases found differences in what is stored, on sound stored files, that no limit names; D14(a) fails each however rare.** They are in the next section. The script itself: `897 case(s): 805 on forms that read, 145 of them refusals; 92 where PowerShell itself raises`, `100 writing case(s) of 1309 command(s), 548 of them refused`, `0 difference(s)`, exit 0, 1,502 s. `--projects`: `0 project(s) differ`, exit 0. An own story of two refused commands is reported: `the old tool refused every command, so nothing written was compared`. Broken: `--self-test` exits 0, 24 lines start `ok: planted`, the first `planted nothing; no difference`, and each of the other 23 names its planted fault. |

## Overall

FAIL — W110.2-C8 fails: the two tools store different bytes when a file is renamed in letter case alone, and in three rarer situations; the other seven checks pass.

## Differences in what is stored (each fails W110.2-C8)

1. **A file renamed in letter case alone, and edited, while a phase is checked or a helper is out.** Ordinary input: someone renames `tool.md` to `Tool.md` and changes it. Where a name stands in both readings in two cases, each tool keeps one of the two, and not always the same one.
   - `dispatch-close` stores this friction note and prints the same words. Old: `1 path(s) written while it was out: (project): src/tool.md (changed)`. New: `... (project): src/Tool.md (changed)`.
   - `record-verdict -Gate human` stores the list of what moved since the verify gate. Old: `(project):src/tool.md (changed)`. New: `(project):src/Tool.md (changed)`. `status` then names the two differently too.
   - It is the same for an artifact in the phase's folder (`phase folder: notes.md` against `Notes.md`) and for a path under `Produced:` (`ignored/x.txt` against `Ignored/X.txt`).
   - Seen in 3 of 10 stories with one untracked file renamed among 1 to 14, and in 4 of 4 with artifacts renamed. In 4 stories with a tracked file renamed by `git mv` the tools agreed. Two files in one folder whose names differ only in how the `é` is written show it too.
   - Cause: the old tool sorts the names in the order its hash tables list them, and its sort does not keep the order of equal names. The new one sorts them in the order they were put in: `sort_unique(before.keys() + now.keys())`, twice in `binding.py` and twice in `binding_write.py`. In a scratch copy with `nethash.listed` around each of the four pairs, the same stories gave `0 differ`.
2. **No `USERPROFILE` in the environment, or an empty one.** `init-project -Title t -NoGit`:
   - old: exit 1, `Cannot bind argument to parameter 'Path' because it is null.` (or `an empty string`). It stores nothing.
   - new: exit 0, `state:  \.keel\projects\proj\state.json`. It makes a state home at the top of whatever drive the command runs on, and later commands on that drive use it.

   Rare: Windows always sets the variable; a service, a scheduled job or a program that starts the tool with an environment of its own may not. It is the one case here that is unsafe and not only different: progress is kept in a place nobody looks. Cause: `paths.USER_HOME` takes `""` for a missing variable.
3. **No `COMPUTERNAME` in the environment.** `signal` and `adopt-signal` store `"machine": null` with the old tool and `"machine": ""` with the new. Rare, for the same reason.
4. **Two files of one id in a shared project**, such as `goals/G1 - Copy.json` beside `goals/G1.json`, as a copy made in Explorer leaves them. After `revise-goal -Id G1 -Text n`, the next command that writes anything puts the old wording back into `G1.json` with the old tool, and leaves the new wording with the new tool. The same with `nodes/W1 - Copy.json` and `nodes/E1 - Copy.json`. The new tool's answer is the better one: the old one loses an edit. No command makes such a copy, and D16 does not name it, so as written D14(a) fails it. Whether it counts as damaged data is for the operator to say. The verdict does not rest on it.

## The forwarder inside a PowerShell session

`forward.ps1` at the old path was given the same lines as the old tool, typed inside a session (`& <path> ...`) and not through `powershell.exe -File`. Nothing calls the forwarder yet, so this is listed apart; it decides nothing by itself here, but it does before the switch.

- `add-goal -Id G27 -Text a,b`, and `note-friction ... -Detail one, two`: PowerShell refuses the line with the old tool and nothing is stored. Through the forwarder it exits 0 and the goal or the note is stored, the list's parts joined by a blank. `-Goals G1,G2` without quotes is refused by both, in different words and with exit 98 from the new one.
- `conclude-project -Detail d -Reopen:$true`: the old tool reopens the project, exit 0; through the forwarder exit 1, nothing stored. `-Reopen:$false` and `-NoGit:$false` likewise.
- `add-phase ... -RunOrder 1kb`: 1024 with the old tool, exit 1 through the forwarder. Rare.

`investigation.md` of W110.1 says `-Json:$false` "is refused with exit 1 either way"; inside a session the old tool takes this form for a switch. The known limits name none of these.

## Differences judged rarer than D11's bound

No new one that is neither stored nor sent. Those round 3 listed under this heading were not run again one by one, save `-Path <share>\project\..`, which limit 4 now names.

The remainder left by the repair of times (eight or more figures behind the second's point, under a millionth of a second) reaches nothing stored on a sound file as far as I could find: no command writes such a time, and with such times put by hand into a shared project's goal, phase and run files, ten commands stored and printed the same with both tools.

## Anything else I noticed

- **Limits 4 and 7 are worded truly.** Measured on a share in both layouts: `share-progress` is refused by both, exit 90; with the state on the machine the old tool exits 1 on `handoff`, `add-repo` and `ack-keel-version`, and says at the verify gate and `dispatch-open` that it could not read; in a shared project `resolve`, `repos`, `list`, `items`, `signals`, `signals-name` and `init-project` exit 0 there, `add-repo` exits 1, and the commands that read the progress exit 90. `-Path \\server\share\project\..` finds the project with the old tool and exits 91 with the new.
- Round 3's three stored differences are repaired: the script now has cases for each, and its self-test reports the fault when each is put back.
- My own cases: 2,483 commands through both tools, apart from the repeats and controls. No difference was found in: gate artifacts in eleven encodings and line endings, a project in a subfolder of a larger repository, nineteen states of a git repository (no commit yet, a merge under way, a broken index or HEAD, nested repositories, odd file names), no git on the path, no temp folder, a `TZ` variable, nine forms of `.gitattributes` at an export with hidden and read-only artifacts, shared files left with conflict marks, with a newer keel's keys, without their run or phase file or in another letter case, copies in the signal and item stores, and device names as handoff and dispatch names. Three more differences were hashes of files that hold their own time, and one was a file time of the probe's own fixture.
- The comparison script has no case for any difference listed above, so its `0 difference(s)` says nothing about them.
- `WT-c3-no-git-process` in the scratch suite expects 2 functions while its message still says "of 4".
- The changelog entry names no person and credits no decision to anyone.
- `scripts/__pycache__/` holds one compiled file of the comparison script. It was there before this round began; it is untracked, and would go into a commit made with `git add -A`.
- Compared with hashes taken at the start, no project file and not the git index had changed before this report was written. The forwarder ran with its compiled files going to the user's own cache folder, as designed.
