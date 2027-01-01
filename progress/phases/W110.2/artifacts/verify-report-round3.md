# Verify report — W110.2

Positive control: the lock-off copy of the new tool (`locks.enter` and `locks.assert_unchanged` emptied), run through the same race script as W110.2-C3 at offsets 0.80 and 0.01, printed `entries kept 31 of 40; missing ['old 5', 'new 6', 'old 7', 'old 8', 'old 9', 'old 10', 'old 11', 'old 12', 'new 13']; of these said so with exit 89: 7` and `LOST SILENTLY: 2`, so the script does see a lost write. Each other check's broken form is in its row.

Round 3. The section on the previous round was given. Every probe that writes ran with `USERPROFILE` set to a folder inside the round's scratch folder. Every probe that could send had the outward block set or a fake gh first on the path. Old tool: `keel-state.ps1` in the project, the same as in commit 9222838. New tool: the package as staged. `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | A clone with the forwarder at the old path and `suites-scratch.patch` applied: all eight suites exit 0. Rows run, new tool then old tool, from the suites' own last lines: concurrent-writes 27, 27; dispatch-check 51, 51; outward-guard 43, 46; items 67, 67; quarantine 7, 7; signal-judgement 364, 364; ordered-plan 194, 194; shared-progress 253, 253; `0 failure(s)` in all sixteen. The patch's edits are within the check as D14(c) and D15 have it: three outward-guard rows left out, `WT-c3-no-git-process` cut to its other half, the package copied in two suites, Python's folder kept on the emptied path. Broken, forwarder holding `exit 0` alone: every suite fails, exit codes shared-progress 6, concurrent-writes 6, the other six 1. |
| W110.2-C2 | PASS | run-by: agent | `old 48, new 48; in the old alone []; in the new alone []`; `answered 'unknown' or 'not built' with no options: []`; `made-up verb: 90 KEEL-STATE: Unknown command 'no-such-verb'. Run with no arguments for the verb list.` Broken: verb removed, `old 48, new 47; in the old alone ['answer-item']; in the new alone []`; verb added, `old 48, new 49; in the old alone []; in the new alone ['extra-verb']`. |
| W110.2-C3 | PASS | run-by: agent | 20 rounds a run, each run `entries kept 40 of 40; missing []; of these said so with exit 89: 0`, `LOST SILENTLY: 0`: an ordinary name (5 runs), `ΕΡΓΑΣΙΕΣ` (3 runs), a name starting `İ` (3 runs), and the state home in Windows' short form, `ALONGH~1` (2 runs). Three of the ordinary runs used release offsets at or near those at which the lock-off copy loses entries. With the old tool's lock held under each of the three names, both tools exit 89. With `USERPROFILE` in the short form and the old tool's lock held, the old tool, the new tool and the new tool through `forward.ps1` each exit 89, and a project under a short-form folder is stored by its long name by all three. Broken: the lock-off copy lost entries silently in 2 of its 10 runs, `LOST SILENTLY: 2` (offsets 0.80 and 0.01) and `LOST SILENTLY: 1` (0.55 and 0.01); at the other offsets it lost none silently. |
| W110.2-C4 | PASS | run-by: agent | `starts a program or a connection: ['proc.py:run subprocess.run']`. With `KEEL_OUTWARD=block`, six sending forms leave the fake gh's log at 0 bytes each. Broken: with a second call planted, `['proc.py:run subprocess.run', 'write_item.py:extra subprocess.run']`; with the block off the logs hold 879, 702, 255, 86, 85 and 281 bytes. |
| W110.2-C5 | PASS | run-by: agent | In each layout, old tool to `verify`, new tool to `delivered`, every command exit 0: `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True] \| delivered: True`. Broken: `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, `1 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | The six carried lines re-run on a share on both tools: all six still differ, and known limits 1 to 6 of the changelog name each; D14(b) approves them. Broken: the package as commit d75d2d7 holds it shows the same six differences. The wording of limits 4 and 7 has gaps, see the last section; what limit 7 leaves out in what is stored is judged under W110.2-C8. |
| W110.2-C8 | FAIL | run-by: agent | **My own cases found three differences in what is stored, on sound stored files, that no limit names; D14(a) fails each however rare.** They are in the next section. The script, last full run: `897 case(s): 805 on forms that read, 145 of them refusals; 92 where PowerShell itself raises`, `95 writing case(s) of 1178 command(s), 478 of them refused`, `0 difference(s)`, exit 0. Its first full run on the same package ended `1 difference(s)`, exit 1; that one is a false report by the script, explained below. `--projects`: `0 project(s) differ`, exit 0. An own story of two refused commands is reported: `the old tool refused every command, so nothing written was compared`. Broken: `--self-test` exits 0, its unchanged copy says `planted nothing; no difference`, and all 20 planted faults are reported. Round 2's eleven differences re-run first: none is left on a sound stored file. |

## Overall

FAIL — W110.2-C8 fails: on three kinds of input the new tool stores something where the old tool refuses and stores nothing.

## Differences in what is stored (each fails W110.2-C8)

1. **`share-progress` for a project on a network share, its state on the machine.** An ordinary command on a sound project, measured on both tools with the same environment.
   - old: exit 90, `'Microsoft.PowerShell.Core\FileSystem::\\...\one' is not a git work tree (git status exit 128). Shared progress travels with the project repo, so it needs one.` It stores nothing. (`...` stands for the share's path.)
   - new: exit 0, `Exported 'one' into its repo: 46 progress file(s) and 0 artifact(s) under progress/`. It writes those files and sets the state file on the machine aside.

   Limit 7 names `handoff`, `add-repo`, `ack-keel-version` and the recorded fingerprints as what differs in this layout, not `share-progress`, and D14(b) did not approve it. It matters more than the others: afterwards the project shares its progress, and the old tool, which stays in use, refuses the project's commands there. This is the same kind of gap as round 2's `ack-keel-version`.

2. **A date that holds a digit of another script.** `add-phase -Due` and `set-waiting -ReviewOn`, both layouts, for example `２026-04-30` with a full-width `２`.
   - old: exit 90, `-Due '２026-04-30' is not a real date.` It stores nothing.
   - new: exit 0, `Added phase W1.1 (actor: agent, order: 1).` It stores the text as typed.

   **After that the old tool's `status` and `status -Actionable` on the project exit 1**, `Exception calling "ParseExact" with "3" argument(s): "String was not recognized as a valid DateTime."` Cause: `stamps.exact_date` tests with `\d` and `strptime`, which both take any script's digits, where .NET's `ParseExact` takes 0 to 9 alone. Rare: a full-width digit comes from an East Asian keyboard in full-width mode.

3. **An id that holds a digit outside Unicode's first 65,536 characters**, such as the mathematical `𝟐` (U+1D7D0). `add-goal -Id G𝟐`, `add-workstream -Id W𝟐`, `add-phase -Phase W1.3𝟐`, both layouts.
   - old: exit 90, `is not a goal id`, `is not a workstream id`, `is not a phase id`. It stores nothing.
   - new: exit 0, and the goal, the workstream and the phase are stored.

   Cause: Python's `\d` takes such a digit as one character, and .NET sees two halves, neither a digit. Digits of other scripts inside the first 65,536 (full-width, Arabic, Sinhala) are taken by both tools alike in an id. Rare: nobody types one.

Two causes, then: `share-progress` on a share, and Python's wider idea of a digit.

## The comparison script reports a false difference at random

The first full run ended `1 difference(s)`, exit 1, in the case `progress shared`. The new tool had made the person id `p-00bf` at random, and `Mask` in `scripts/compare_state_writes.py` leaves every id that starts `p-00` as it is, taking it for one of the script's own. Shown apart: the mask turns `p-12bf` into `<person>` and leaves `p-00bf`; of the 65,536 ids that can be made it leaves 257. So the script fails about once in 256 for each id made in a run, with no fault in either tool. The second full run reported none. It is a defect in a file this change ships.

## Differences judged rarer than D11's bound

These are not in what is stored or sent, on a sound stored file.

- A state, signal or progress file that is read-only or hidden: both exit 1 and leave the same files; the old tool prints PowerShell's exception, the new one `KEEL-STATE: [Errno 13] Permission denied`. The same for an id so long that its file name cannot be made, with `[Errno 2]`. Rare: nothing in keel sets these files so or makes such ids.
- `signals` over a signal file holding `{}`: exit 1 in both, the same sentence with another prefix. Rare: only a hand edit makes one.
- A place in the order at the very end of what a decimal can hold, by hand edit: `add-workstream` exits 1 on the old tool with PowerShell's error and 90 on the new with a sentence. Neither stores. Rare: no command makes such a number.
- `repos` with a repo declared as `\\?\C:\...`: the old tool exits 1 part way, the new one prints it. Rare: nobody writes a repo path so, and 0.96.0 names that form for `-Path`.
- A stored time in a form no command writes (an offset past 14 hours, `+5:30`, `+05`, the year 1 or the last day of 9999): the two read it apart. Seen in the functions alone, not run through a command. One of these functions prepares the times `share-progress` exports, so there a hand-edited time could be stored differently. Rare: only a hand edit makes one. A time with a small `t` or `z`, or a line break at its end after a small `t`, is the case 0.96.0 names.
- `-Path <share>\project\..`: the old tool goes on and finds the project, exit 0; the new one exits 91, no project found. Rare: nobody names a project by its folder's parent. Limit 4 speaks of full stops in the path, but not of this result.

On damaged stored data, covered by D16:

- One goal stored as an object where the list belongs: `revise-goal` stores a list with the old tool and an object with the new. Shape: a value of another type in place of a list.
- A phase whose `gates` is a text: `share-progress` exports 39 files with the old tool and 38 with the new, and `status -Json` differs. Shape: a single value in place of an object.
- `iterations` or a lift that is the word `x`: exit 1 in both, different text around the same message.

Named by a known limit, so not counted: a project folder named `[x]` (0.96.0), and `add-goal -Path <share>\project\.` (limit 4: old 91, new stores).

## Anything else I noticed

- Limit 7 says of a project on a share that shares its progress that the PowerShell tool "refuses every command". `resolve`, `repos`, `list`, `signals`, `items`, `signals-name` and `init-project` exit 0 there, and `add-repo` ends with an error, exit 1. Limit 7's other statements, and limit 4 save the form above, are as measured.
- My own cases: 4,054 commands. 1,945 of them were random sequences over both layouts, and 458 ran on scratch copies of this machine's real projects, with no difference there but the one below. Beyond the differences listed in this report, what differed was PowerShell's own error text in another shape, which 0.96.0 names, and hashes and file times that no two runs share, such as the hash of a handoff that holds its own time.
- The claim that the new tool ends when the PowerShell that started it is killed holds: started by `forward.ps1` and waiting for a held lock, its Python was gone when looked for after the kill. Started without the forwarder, as a control, it stayed alive.
- The comparison script has no case for any of the three stored differences, so its `0 difference(s)` says nothing about them.
- `WT-c3-no-git-process` in the scratch suite expects 2 functions while its message still says "of 4".
- Compared with hashes taken at the start, no project file and not the git index had changed before this report was written. The real state home, scratch folders left out, holds the same files with the same sizes and times as at the start. The forwarder, as designed, keeps Python's compiled files in the user's own cache folder, so the suites and probes that ran it may have written there.
