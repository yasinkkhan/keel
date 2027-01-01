# W110.2 - plan

The writing half of the state tool in Python: every verb the old tool has, storing the same bytes under the same
lock, so that either tool can go on where the other stopped. The old tool stays the one in use.

## Changes

### The package `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel_state/`

| File | Change |
|---|---|
| `shared.py` | the read keeps what a write needs: each file's text, author, place, the raw entries, what is folded |
| `shared_write.py` (new) | the forms of each progress file, entry names, the write of only what changed, the fold of a finished workstream, person files |
| `state.py` | `read_state(..., for_write=True)`: lock, merge warnings, the writer's identity; `write_state` for both layouts |
| `binding.py`, `binding_write.py` (new) | taking the fingerprint at verify, the lines the later gates print, the snapshot of a dispatch |
| `contracts.py` (new) | what each gate's artifact must hold |
| `write_plan.py` (new) | add-goal, set-goal-status, revise-goal, add-epic, revise-epic, add-workstream, revise-workstream, order with a move, close, conclude-project |
| `write_phase.py` (new) | add-phase, revise-phase, set-stage, set-waiting, clear-waiting, abandon, hand-over, new-iteration, lift-cap, note-friction, open-question |
| `write_gate.py` (new) | record-verdict, dispatch-open, dispatch-close |
| `write_project.py` (new) | init-project, add-repo, join, share-progress, ack-keel-version, handoff |
| `write_signal.py` (new) | signal, adopt-signal, judge-signal, resolve-signal, signals-target, signals-name |
| `send_signal.py` (new) | signals-push -Apply, signals-relink with its writes; the gh calls of adopt-signal and resolve-signal -CloseIssue |
| `write_item.py` (new) | send, answer-item |
| `files.py`, `outbound.py`, `stores.py`, `order.py`, `needs.py`, `psjson.py`, `options.py` | the helpers these share: machine and project codes, order between two places, payloads, the unknown-option rules the writers need |
| `cli.py` | one verb table; `WRITES` and `_not_built` go |
| `main.py`, `forward.ps1` | section 2 of `investigation.md`: the package beside the forwarder, the refusal of PowerShell 7, the watch on the parent |

**As built, beyond the table:** `rules.py` (the refusals several verbs share), `nethash.py` and `netdecimal.py` (the order
PowerShell lists a table in, and its decimal numbers in the order between two places), `watch.py` (the watch on the
parent). `out.py` no longer ends in a trace when the program reading its output has gone.

File names may change where a module grows past one subject; none passes 1,500 lines. No new dependency.

### `scripts/compare-state-tools.py`

- The 47 refusal cases go. Writing cases take their place: each is a sequence of commands run by each tool on its own
  fresh copy of a scratch home and project, in both layouts; after every command the exit code, both outputs and every stored
  file are compared, with times and random ids masked in a way that keeps their form and which ones are equal.
- What a fake gh received is compared too, its standard input included.
- The act log pieces of over 255 characters move to a phase whose binding has no tree: one of 256 letters, one of 252
  letters and 3 emoji. Shown by two faulty copies of the package, whose `full_or_none` in `psrules.py` counts with
  `len`, or does not count: the case must fail on each, and pass on an unchanged copy run beside them.
- `--self-test` gains one planted fault for each group of writing verbs, a changed stored byte among them.

- As built: the writing cases are a file of their own, `scripts/compare_state_writes.py`; a case in which the old tool
  refuses everything counts as a difference; `--trace` writes down what each command answered.

### Release files

- `CHANGELOG.md`: the entry, with the known limits by name.
- `plugins/keel-workflow/.claude-plugin/plugin.json` 0.96.0 to 0.97.0; `.claude-plugin/marketplace.json` the same and
  0.108.0 to 0.109.0; `README.md` and `ARCHITECTURE.html` rebuilt by `scripts/gen-suite-docs.ps1 -Write`. No tag.

### In the phase folder

`suites-scratch.patch`: the edits made to the scratch copy of the suites.

Not changed: `keel-state.ps1`, every suite in `scripts/`, every skill.

## Rows set aside in W110.2-C1, and what asserts the same

| Suite | Row | Asserted instead by |
|---|---|---|
| outward-guard | `G0-ast-outward-count-equals-declared` | W110.2-C4's parse: one use of `subprocess`, in `proc.run`, with the block in it |
| outward-guard | `G0-CONTROL-filter-discriminates` | the planted second use of `subprocess` in W110.2-C4's broken instrument |
| outward-guard | `G1-CONTROL-gh-missing-text-matched-in-process` | the comparison script's case with no gh, extended with `signals-push -Apply`. **Not strictly inside the check's words**: question 3 below |
| shared-progress | `WT-c3-no-git-process` | a comparison case: `resolve` in a linked work tree with a recording git first on the path, which records nothing; its control is `status`, which records calls. The row's other half, the same two functions in `keel-index.ps1`, still runs: the scratch suite's edit takes only the state tool out of the row, and expects 2 functions in place of 4 |

The outward-guard suite empties the path to hide gh, which hides Python too: its edit puts Python's folder back on that
path. Nothing it asserts changes.

`HOST-refusal-first-statement` is kept. The two copies of the tool's file in shared-progress and signal-judgement
copy the package with it.

## How each check is run

- **C1** A clone with tags in the scratch folder, this change's files over it, the forwarder over `keel-state.ps1`.
  The eight suites run side by side, at most four at a time. Rows are counted by result line on each tool and the two
  numbers recorded. Broken: the forwarder replaced by one that exits 0 and prints nothing; each suite must fail.
- **C2** The arms of the old switch are read with PowerShell's parser, the new table by importing `cli`. Each verb is
  run with no options, and one made up. Broken: a copy with a verb removed and one with a verb added.
- **C3** Twenty rounds: two processes, each waiting on one named event, then one `note-friction` on each tool, on one
  phase; entries counted in the file. Broken: a copy with `locks.enter` and `locks.assert_unchanged` emptied.
- **C4** The parse W110.1-C8 used, over the whole package; then each sending form with `KEEL_OUTWARD=block` and a
  recording gh first on the path: `signals-push -Apply` for a new issue and for a sighting's comment,
  `signals-relink -From` and `-Id -Issue`, `adopt-signal`, `resolve-signal -CloseIssue` (its comment and its close). The
  set is taken from the old source: every call its outward guard stands before. Broken, both halves: a planted second
  call is found by the parse; and with the block off, the same line on the same fixture does call the fake.
- **C5** For each layout, the old tool runs the gates to `verify` and the new one the rest; then `status` of both.
  Broken: one stored byte changed.
- **C6** `scripts/check-suite-docs.ps1` on the staged change; then with `CHANGELOG.md` unstaged.
- **C7** The six lines on a share of this machine, on both tools; each named in the changelog. Broken: the package at
  commit d75d2d7.
- **Stored bytes (D7)** No check of the spec runs the comparison script, though it is the main evidence that the bytes
  are the same. Proposed as an added check, W110.2-C8: the script reports 0 differences over its writing cases, and
  each fault its self-test plants in a writing verb is reported. Until the operator answers, the implement step holds
  itself to it all the same.

## Order of work

1. `shared.py`, `shared_write.py`, `state.py`; 2. the plan, phase and gate verbs; 3. projects and handoffs; 4. signals
and items; 5. the forwarder; 6. the comparison script; it is run as each group lands; 7. the old suites on the
scratch copy; 8. release files; 9. the questions below to the operator; 10. the verify round.

Only scratch homes are used. The new tool never runs against the state home of this machine.

## For the operator, before the first verify round

1. Whether the six differences on a share stand as known limits, each named with its own cause (`investigation.md`,
   section 5). One of them is an exit code: 91 where the old tool gives 90. A seventh was found while building: on a share
   the old tool fails at `handoff` and `add-repo` and records no fingerprint at verify or `dispatch-open`; the new one does
   all four. It is asked about with them.
2. The bound for the writing half. **As D11 stands**, any difference that no keel command and nobody working normally could
   meet is a known limit, whatever its kind. **Proposed, stricter than D11 in one way**: a difference in what is stored or
   sent fails however rare it is; everything else stays as D11 has it, the fresh verifier judging which are rare and the
   operator seeing each. It would amend D11 with a dated row.
3. That `G1-CONTROL-gh-missing-text-matched-in-process` may be set aside, though it runs in a child PowerShell and not in the
   suite's own process, which is what the check says.
4. The added check W110.2-C8 above.

No answer changes a verb's code. A "no" to 1 changes reading code and the changelog; to 3, one scratch suite. So the work
does not wait for them, and the verify round does.

`init-project` on a share is no longer a question: it stores what the old tool stores, as D7 says. The plain form was
measured and costs something (`investigation.md`, section 5).

The push is asked for at the human gate.

**Answered 2026-12-31:** the operator took the proposal on all four. Recorded as decision D14 of the spec, with W110.2-C8
added to its checks. No code changed for it.

## The plan review, round 1

Ten findings, all taken. 1, 6, 7: the questions above, reworded. 2, 3, 5: the rows and checks above. 4: W110.2-C8. 8, 9:
`investigation.md` section 5, corrected and measured. 10: the questions now say what each answer would change.

## The charter's eleven questions

1. **A new thing where deepening would do?** Yes, by decision D1 of the spec.
2. **A fact with two homes?** Yes, until W110.5: two programs hold one set of rules. The comparison script reports any
   difference.
3. **A cache in a file?** Only Python's compiled files, as W110.1 left them, checked against their source on each run.
4. **A rule held only by prose?** No.
5. **Enforcement raised without a cited failure?** No. The refusals are the old tool's.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** No. The new tool records a gate only under the old tool's contracts, which
   the old suites test.
8. **An unmeasured claim about live state?** No; Linux and macOS are stated as not proven.
9. **A contract tightened for a project in flight?** No. W110.2-C5 takes one across from tool to tool.
10. **One project's signal treated as every project's?** No.
11. **Solved elsewhere?** Comparing an old and a new program on the same input is a known method for a rewrite, and is
    the one used.

## What the implementer ran before the verify round

The old suites in the clone, the forwarder at the old path. The last column is each suite with a forwarder that prints
nothing and exits 0.

| Suite | Rows on the old tool | Rows on the new | Failed | Exit with the empty forwarder |
|---|---|---|---|---|
| concurrent-writes | 27 | 27 | 0 | 6 |
| dispatch-check | 51 | 51 | 0 | 1 |
| outward-guard | 46 | 43, three set aside | 0 | 1 |
| items | 67 | 67 | 0 | 1 |
| quarantine | 7 | 7 | 0 | 1 |
| signal-judgement | 364 | 364 | 0 | 1 |
| ordered-plan | 194 | 194 | 0 | 1 |
| shared-progress | 253 | 253, one with its state-tool half set aside | 0 | 6 |

`out.py` changed after those runs (see "As built"). The comparison script ran on the final files: `897 case(s)`,
`52 writing case(s) of 847 command(s)`, `0 difference(s)`; `--projects`: `0 project(s) differ`; `--self-test`: exit 0.

## The repairs after verify round 1

Round 1 failed on W110.2-C1, C3 and C8, nine findings. Each was measured again on both tools before it was repaired.

- **Letters and words.** `psrules.py` asks Windows for both, as .NET does: `lower`, `upper` and their `_local` forms for
  a path, a lock and a file name; `eq`, `ceq` and the key of a `Table` for a text. Measured against PowerShell: every
  character of the basic plane for the four folds, and 15,216 pairs of texts for `-eq`, `-ceq`, `-contains` and both hash
  tables, 0 different. So an edit from `Strasse` to `Straße` is dropped as the old tool drops it.
- **File names.** The handoff's and the dispatch record's keep the letters the old tool keeps.
- **Numbers and times in a file edited by hand**: 17 digits, .NET's rounding of a long decimal, a time PowerShell stored
  as `\/Date(ms)\/`, and the name `__type`, which .NET takes out. 1,626 texts compared.
- **`keel.json` as a list or a bare value**, its `repos` too.
- **The comparison script**: 24 more writing cases for these, one of them a held lock in each of four oddly named
  folders, which counts only if the old tool is kept out; three more planted faults; the self-test's copies now have the
  file the release is read from, without which its unchanged copy differed.
- **The changelog**: the seventh limit on a share says what the old tool refuses there in a project that shares its
  progress, and the words Windows calls equal are named.

The cases the checker wrote were run again on the repaired package. What still differs in them: PowerShell's own errors
(D9, D10), a project folder named in brackets (a limit named with 0.96.0), three lines judged rarer in the report, and
hashes of files that hold a path or a time of their own run.

The eight old suites ran again on the repaired files: 27, 51, 43, 67, 7, 364, 194 and 253 rows, 0 failed.

The comparison script on the repaired files: `897 case(s)`, `76 writing case(s) of 1080 command(s)`, `0 difference(s)`,
1,012 s; `--self-test`: exit 0, 18 faults reported, 294 s. The id one new case gives a workstream was changed after that
run, and its two stories run again: 0 differ.

The outward-guard suite's third kind of edit, Python's folder kept on the emptied path, is allowed by decision D15.

## The repairs after verify round 2

Round 2 failed on W110.2-C3 and C8, eleven findings and two kinds of damaged data. All were measured again on both tools
first.

- **A folder in Windows' short form** (`MYLONG~1`): `full` writes it out as .NET's `GetFullPath` does, so the lock, the
  project's name, the stored `root`, the handoff and a helper's trees are the old tool's.
- **An issue's title**: cut by Windows' count of characters, at the last blank as Windows finds one, and `(no detail)` for
  a text that shows nothing.
- **A label in a gate's artifact** ends where .NET ends a word.
- **Numbers and bytes by hand**: `netdecimal.py` reads a double as .NET Framework does, `netint.py` (new) casts to a whole
  number as `[int]` does, and bytes that are no UTF-8 give .NET's marks.
- **Names every PowerShell object has** (`PSObject`, `Equals`): refused as a repo's name, and as a key where the old tool
  refuses them.
- **A list where a single value belongs** is read as PowerShell hands one on: one entry is that entry, none is nothing.
- **On a share**, `init-project` stores a path with dots or slashes in it as it was given. The changelog's limits 4 and 7
  are completed (`..` within a path; `ack-keel-version`).
- **The comparison script**: new writing cases for each of these, and two more planted faults, one for the short form.

Decision D16, taken on 2026-12-31 before the next round: the limit on damaged stored data covers writing. What is known to
differ there after the repairs: a list inside the list of goals or workstreams, an object as a run order, an empty list as
a phase's workstream or a goal's text. Also known, and under limit 4: `init-project -Path` on a share with a full stop
alone at the end (`\\server\share\project\.`) makes a project named `.` in the PowerShell tool and `project` in this one.

The comparison script on the final files: `897 case(s)`, `95 writing case(s) of 1178 command(s)`, `0 difference(s)`, 1,076 s;
`--self-test`: exit 0, 20 faults reported, 301 s. The first full run of this round found one difference the repairs had
made (`repos` where `keel.json` holds a list in a list); it was repaired, and the full run above is after it. The self-test
ran before that repair.

20 rounds of W110.2-C3 with an ordinary name, a folder in Greek capitals and a home in the short form: 40 of 40
entries kept each time, 0 lost silently.

The eight old suites on the repaired files: 27, 51, 43, 67, 7, 364, 194 and 253 rows, 0 failed. `paths.py` got its last repair
while they ran, so the longest two ran partly on the version before it.

## The repairs after verify round 3

Round 3 failed on W110.2-C8 alone: three differences in what is stored, from two causes, and three remarks. The operator
allowed up to two more rounds on 2026-12-31. The differences were measured again on both tools first.

- **`share-progress` on a network share** is refused as the old tool refuses it, with its words and exit 90. To see
  whether another verb has the same cause, 89 of the writing stories were run with the project on a share. With the state
  on the machine, what differed is what limit 7 names (`handoff`, `add-repo`, `ack-keel-version`, the fingerprints); in a
  project that shares its progress the old tool could not read the progress, as limit 7 now says.
- **Digits.** Every pattern that stands for one of the old tool's takes the digits .NET's `\d` takes, 370 characters in 37
  scripts, read off .NET itself. A date and a number are read from 0 to 9 alone.
- **Times.** The same functions of both tools were given 945 forms of a time. After the repair 29 differ, each with
  eight figures behind the second's point, by less than a millionth of a second. A time with a small `t` or `z` is now
  read as the old tool reads it.
- **The comparison script** keeps the fixtures' own person ids by name, so a made one is always masked. New: five writing
  cases (digits in two layouts, digits in dates and numbers, times by hand, a project on a share) and three planted faults.
- **The changelog's limits 4 and 7** are worded as measured.

To find more of the same kind before the next round, each of 56 odd values (blanks, marks nothing shows, digits and quotes of
other scripts, dates near the edge, line breaks) was given to each text option of the verbs that write, in both layouts:
7,440 commands, both tools each. Two kinds of difference:

- `-Needs` with a part that Windows takes for no text, such as `W4,` and a byte order mark: the new tool refused it and the
  old one stored `W4`. Repaired in `needs.py`, with a new command in the comparison script's cases.
- PowerShell's own message on `-RunOrder` leaves out a non-breaking blank, which 0.96.0's limits name.

A case stops at its first difference, so the values after one were not run there; for `-Needs` and `-RunOrder` they were run afterwards, with no difference.

Run on the final files, 2026-12-31:

- The comparison script: `897 case(s)`, `100 writing case(s) of 1309 command(s), 548 of them refused`, `0 difference(s)`,
  exit 0, 1,276 s. `--self-test`: exit 0, all 23 planted faults reported, 327 s.
- The eight old suites on the new tool: exit 0 each. `ordered-plan` and `shared-progress` ran on the final files; the other
  six ran before the last repair in `needs.py`, which changed only how `-Needs` is read.
- W110.2-C2, C3 (an ordinary name, 40 of 40 kept, 0 lost silently), C4 and C5 in both layouts hold. C3 with a folder in
  Greek capitals ran before that repair and held; the home in the short form was not run again after round 2's.

## The repairs after verify round 4

Round 4 failed on W110.2-C8 alone: four differences in what is stored, and, listed apart, three in how `forward.ps1` takes
values typed inside a PowerShell session. All were measured again on both tools first.

- **Names in two letter cases.** Wherever the old tool sorts names it took from a hash table, the new one now puts them in
  that table's own order first (`nethash.in_order`, `nethash.all_names`), so it keeps the same one of two names. Used in
  `binding.py`, `binding_write.py`, `contracts.py`, `merge.py` and `needs.py`. In a shared project the old tool does not
  agree with itself: run against itself, 6 of 10 runs differed, since ids made in the run steer the order. The comparison
  script's case is therefore for a project on one machine, and the changelog names it.
- **No `USERPROFILE`, or an empty one.** Every command is refused, exit 1, with PowerShell's words. Each other variable the
  old tool reads was then taken away and emptied in turn. Also repaired: `gh`'s install places, a missing `PATHEXT`.
- **No `COMPUTERNAME`** is stored as nothing. One that is set and empty PowerShell reads as nothing the first time and as an
  empty text after; it is left, and the changelog names it.
- **Two files of one id** in a shared project: the last by file name is the one a write is compared with, as in the old tool.
  This copies a habit that loses an edit: after `revise-goal`, the next write puts the old wording back. D14(a) asks for it.
- **`forward.ps1`** tells the tool which words were values of another type (`$true`, `1kb`), and refuses a list. 61 lines
  typed in a session were run on both: 15 differ. 14 are lines PowerShell refuses and the new tool refuses too, with exit 1
  where the session keeps the exit code it had, and nothing stored by either; one is how PowerShell wraps a program's
  error text under `2>&1`.
- **The comparison script**: cases for files renamed in letter case, two files of one id, no user folder, an empty one and no
  computer name; four more planted faults; person ids made in a run are taken from the new person files, so that one which
  looks like a fixture's is no false difference; a case that changes `PATHEXT` is refused, for the reason below.

**A probe of this round reached the real GitHub.** Taking `PATHEXT` away hid the fake gh, a `.cmd` file, and the new tool
found the real one under Program Files. Three commands called it for a made-up repository, `octo/private`; gh answered each with
exit 1, one of them HTTP 404. Nothing was seen to be created, and the text was the fixture's own. The probe was stopped and
is not run again.

`dispatch-close` for the round named `plan.md`: the implementing session wrote that change itself while the verifier was out.

To find more of the same kind before the next round, the implementing session ran stories of its own through both tools:

- Random sequences of commands, 90 of 40 to 45 commands on four projects, 3,747 commands. 7 stories stopped at a stored hash of a
  file that holds its own time; no other difference.
- 17 git settings, one at a time, in two projects (359 commands with the hidden files below), a linked worktree, a folder junction, paths
  past 260 characters, read-only and hidden files: no difference in what is stored, printed on success or answered as exit code.
- **A file another program holds open for writing.** .NET refuses to read or write it and Python does not, so the new tool
  stored where the old one refused, and took a fingerprint where the old one stored an error. Repaired: `psrules.py` opens files as .NET
  does (`read_bytes`, `write_bytes`, `content_bytes`), used wherever the old tool calls `[IO.File]`. Two new cases and a planted fault.
- **The language and calendar Windows is set to.** `ToLower` and `ToUpper` in Turkish and Azerbaijani now give .NET's letters. The
  calendar is not copied, by decision D17 of 2027-01-01, and the changelog names it.

Run on the final files, 2026-12-31:

- The comparison script: `897 case(s)`, `111 writing case(s) of 1382 command(s), 563 of them refused`, `0 difference(s)`, exit 0,
  1,200 s. `--self-test`: exit 0, all 28 planted faults reported, 363 s. Its first run failed: a fault's place had moved with the
  repair, and a file stayed open where a case stopped early. Both were mended in the script after the full run; they change
  nothing in a run with no difference.
- The eight old suites on the new tool: exit 0 each, with 27, 51, 43, 67, 7, 364, 194 and 253 rows and 0 failures.
- W110.2-C2, C3 (an ordinary name, 40 of 40 kept, 0 lost silently), C4, and C5 in both layouts hold.

## The repairs after verify round 5

Round 5 failed on W110.2-C8 alone: four differences in what is stored, and, listed apart, six in how `forward.ps1` takes words
typed inside a PowerShell session. The operator amended the bound (D18 of the spec) and allowed one more check. The first three were
seen on both tools before the repair. The fourth was not run as the verifier ran it: the rule behind it was compared with .NET's own
answer on 35 pairs of folders, and a case in the comparison script stores such a folder.

- **A name of a device, such as `aux.txt`.** `Test-Path` answers that no such file is there, when the name, or the name without its last
  ending, is CON, PRN, AUX, NUL, COM1 to COM9 or LPT1 to LPT9. `psrules.exists` and `psrules.is_file` now answer the same, a device is
  refused when it is read, and `share-progress` stops at such an artifact.
- **A read-only file a command deletes.** `psrules.delete_file` and `psrules.delete_folder` clear the mark first, at the five places the
  old tool calls `Remove-Item -Force`.
- **A `USERPROFILE` on no drive.** `psrules.env_folder` refuses it in `Join-Path`'s words, as it does a missing one.
- **A folder that differs in the case of an accented letter.** `binding_write._relative` follows `MakeRelativeUri`, which takes plain
  letters alone for the same in either case. On the 35 pairs two differ: a name ending in a full stop and a name holding a colon. The
  paths it is given hold neither, for both tools resolve them first.
- **`forward.ps1`** tells the tool which words that start with a dash were texts in quotes, and passes on `[switch]`, `$null` and
  `[char]` values as what they are. Of 80 lines typed in a session 17 differ, none in what is stored: 14 as listed after round 4, one
  `2>&1`, and two where the old tool refuses an option's name given as a text (`'-Id'`, or an array of texts put on the line with `@`).
  Not repaired: `-Text -- x`, and a session whose location is the registry.
- **The comparison script**: five cases more (read-only files deleted, files and an artifact by a device's name, a user folder on no
  drive, a tree in a folder of another letter case) and a planted fault for each.

Left as it is, and shown to the operator with the change set: `status` names a handoff whose whole name is a device's, such as
`plan/handoffs/con.md`, which the old tool passes over; a `USERPROFILE` no path can be made of (`C:\no:body`, `C:/nobody|x`) or on
another kind of drive (`env:x`) is refused by both, with exit 1 by the old tool and 90 by the new one at `init-project`; with `TEMP` set
to such a text the old tool does not run at all.

**Found while testing: how `forward.ps1` finds Python.** In the first run of the old suites on the repaired files three of the eight
failed, shared-progress, signal-judgement and ordered-plan, each after one call that never reached the tool: Python answered
`can't open file` with the path of `python3.exe` from Windows' app folder, or exited 0 having done nothing. That `python3.exe` belongs to
Python's own install manager and starts the real Python as another program. 2,900 calls of it by hand, six or eight side by side, all
worked, so the cause inside it is not known. `forward.ps1` already asked `py` for the path of the real Python and started that; it
now asks every name, checks that the answer is a file, and goes through the names a second time. Tried with the manager's name alone, `py`
alone, nothing, a batch file, one that says nothing, one that fails once, and a virtual environment in a folder with other letters.

Run on the final files, 2027-01-01:

- The comparison script: `897 case(s)`, `116 writing case(s) of 1408 command(s), 567 of them refused`, `0 difference(s)`, exit 0,
  1,263 s. `--self-test`: exit 0, all 33 planted faults reported, 431 s, run before the last edit, which touched `forward.ps1` alone.
- The eight old suites on the new tool: exit 0 each, with 27, 51, 43, 67, 7, 364, 194 and 253 rows and 0 failures.
- W110.2-C2, C3 (40 of 40 kept, 0 lost silently), C4, and C5 in both layouts hold. The 80 typed lines: 17 differ, as above.

## The repair after verify round 6

Round 6 failed on W110.2-C8 for one fault, in `forward.ps1` alone: when Windows did not start Python, the script printed PowerShell's error
and ended with the exit code left by the search for Python, which is 0, so a text was lost and the command reported success. Seen again
by the implementing session with a text of 40,000 characters typed in a session. The operator chose the repair and one short check
(D19 of the spec).

- `$LASTEXITCODE` is cleared before the tool is started. A start Windows refuses is caught, told in a `KEEL-STATE:` line that says that
  nothing was read or written, and ends with exit 90; so does a run that leaves no exit code.
- A text that holds a NUL character is refused the same way, since Windows would cut the line there.
- The length limit itself stays, and the changelog names it.
- No Python file of the package and neither comparison script changed.

Run on the final files, 2027-01-01: the eight old suites through the repaired script, exit 0 each, with 27, 51, 43, 67, 7, 364, 194 and
253 rows and 0 failures. Of the 80 lines typed in a session the same 17 differ as after round 5.

## After verify round 7

Round 7 failed on W110.2-C8 for three older faults of `forward.ps1`; the implementing session saw each on both tools. The operator chose to
finish the Python tool now and to have the script redesigned before the switch (D20 of the spec, with the new check W110.5-C9). In the
product only the changelog's text on that script changed: it says not to use it yet and lists four known faults. A trial for
the redesign: the words sent through standard input as base64 arrived unchanged, a text of 200,000 characters, one ending in a
backslash and a line feed, `--%` alone, a NUL, quotes, accents and an empty text among them.

## After verify round 8

Round 8 failed on W110.2-C8 for one line of the changelog's list of `forward.ps1`'s faults, which named one silent case of a dropped `--%`
where there are several. Seen again by the implementing session: `revise-phase -Phase W1.1 -Scope '--%' -Due 2027-09-01` is refused by
the old tool and, through the script, stores `2027-09-01` as the scope. The operator had the line corrected, a fifth fault added and
the list marked as possibly incomplete (D21 of the spec). Nothing else in the product changed.
