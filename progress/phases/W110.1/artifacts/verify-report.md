# Verify report — W110.1

Positive control: my own 264 cases on the length of a name, run on a copy of the package whose repaired line counts characters again: 74 of 264 differ; the same cases on the same copy with the line as delivered: 0 of 264. For the comparison script, `--self-test`: `planted nothing; no difference`, then a difference for each of four planted faults, exit 0. The control the brief gives for the script (`4 difference(s)`) does not hold; see "The control in the brief" below.

Ninth and final round, in the scope D13 sets. All runs: the project folder, commit 6656d39 with the change staged. `git diff --cached` equals `changes-keel.patch` byte for byte. `git status --short --ignored` is the same before and after, taken before this report was written.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.1-C1 | PASS | run-by: agent | `wc -l`: the longest module is `psrules.py`, 556 lines; 5998 in all. Import under `python -I -S`: `28 imported (main.py aside); outside the standard library: []`, exit 0. With `import requests` planted in a copy: `ModuleNotFoundError: No module named 'requests'`, exit 1. |
| W110.1-C2 | PASS | run-by: agent | From a copy and a project whose paths each hold a space: `keel resolve` in Git Bash, `keel.cmd resolve` from PowerShell, `forward.ps1 resolve` and the old tool, each exit 0, the four texts of one hash. With only `C:\Windows\System32` on the path, all three starters exit 90 with `KEEL-STATE: keel's state tool needs Python 3.9 or newer, and none was found on the path. Install it and run this again.`; with Python visible, exit 0. After ten calls in the project folder, five by each launcher, all exit 0, `git status --short --ignored -- plugins` is unchanged. |
| W110.1-C3 | PASS | run-by: agent | A copy whose entry writes what `options.py` bound: `3 of 32 changed: "-" "--" "--%"`, none of them named by the check and all three declared in the changelog. `-Phase:W1.1`, `-phase` and `-Pha` each bound `Phase` = `W1.1`. The plain `$args` forwarder: `12 of 32 changed`. |
| W110.1-C4 | PASS | run-by: agent | As D13 amends it. The script, exit 0: `941 case(s): 802 on forms that read, 152 of them refusals; 92 where PowerShell itself raises; 47 writing form(s) refused by the new tool`, `0 difference(s)`. The repaired count: `cases 264 {"('same', 0)": 264}`; no wrong count found. The 14 entries of the plan's list cover every reading verb the old tool's help names. |
| W110.1-C5 | PASS | run-by: agent | `--projects`, exit 0: `11 project(s) listed; 5 left out because the folder is not there`; `compared: 5 with progress on this machine, 5 of them exit 0 on all four verbs; 1 with progress in the repo, 1 of them exit 0 on all four`; `0 project(s) differ`. |
| W110.1-C6 | PASS | run-by: agent | `--self-test`, exit 0, five lines starting `ok:`: `planted nothing; no difference`; an exit code, `old 94, new 90`; one word, `CLAIMED by` against `CLAIMED for`; a message cut short, `message: old ...`; one stored byte, `stored bytes differ: home\.keel\machine-code.txt`. |
| W110.1-C7 | PASS | run-by: agent | The old tool in the working copy, in the index and at 9222838: `a6ab54d86310e9047145e0440a6e900812e707d2`, all three. A search of the 51 tracked files under `plugins/`, the package and its two launchers aside, for `keel_state`, `keel.cmd` and `wrappers/keel` finds none. It finds a name planted in a copy of a `SKILL.md`, and a search of the same files for `keel-state.ps1` finds 30 files. `scripts/check-suite-docs.ps1`, with `-CommitGate` and without: `clean`, exit 0, both ways. |
| W110.1-C8 | PASS | run-by: agent | A parse with `ast`: `subprocess` is imported and used in `proc.py` alone and called only in `run`; no `os.system`, `os.popen`, `os.exec*` or `os.spawn*`. An `os.system`, `os.popen`, `os.execv`, `os.spawnl` and `import subprocess as q` planted in a copy are all found. Calls to the fake gh with the block on: 0, 0 and 0 for `signals-push`, `signals-relink -From` and `signals-relink -Issue`; with it off: 2, 3 and 1. |
| W110.1-C9 | PASS | run-by: agent | `--python` naming Python 3.9.25, exit 0: the same two lines as C4's run, `0 difference(s)`. The modules import under it, exit 0. A `match` statement fails under it, `SyntaxError: invalid syntax`, and runs under the machine's newer Python. |

## Overall
PASS — all nine checks hold, and the repaired count of a name's length agrees with the old tool in every case tried.

## Anything else I noticed

### Decides the verdict

**The repaired line: holds.** `full_or_none` in `psrules.py` now counts as Windows does.

- 232 `Produced:` pieces: names of 253 to 258 units with 1, 3 or 20 of each of eleven kinds of character (two emoji, a flag, a family, a skin tone, a heart, a check mark, a rare Chinese character, a letter outside the basic range, a private one, a letter with a separate accent). Also at the start of the name, in backticks, before a full stop, in the middle of a path, before `/../`, in a list, on a full path, on a share, and with broken UTF-8.
- 16 repo paths of 254 to 257 units in a shared project whose binding cannot be compared, by `status` and `repos`: the other user of the line, `_safe_text`.
- The limit is where Windows has it: with three emoji, a name of 255 units is taken by both tools and one of 256 is left out by both. Round 8's own failing cases agree now too.

### Noted, and does not decide the verdict

**The control in the brief is a false one, and the case added to the script does not test the repair.** Certain, the same on every run.

- The brief's control: `--only "status in alpha"` with `--new` on a copy that counts characters again, `4 difference(s)`. I get the 4 as well, but each is `running keel 0.96.0` against `running keel unknown`: a copy of `keel_state` alone cannot find the plugin's version. A copy of the package **as delivered**, placed the same way, gives the same 4.
- With the copy inside a copy of the plugin's folders, so that it finds its version, the old count gives `0 difference(s)`; so does a package with no length test at all. The whole script on the old count: 941 cases, `0 difference(s)`, exit 0.
- Likely cause, read from the source: the three long pieces in the fixture's act log lie in a project folder whose tree is bound, and `_produced` leaves out a piece such a tree covers. A phase whose binding has no tree shows the difference; my 264 cases use one.
- What it means: the package is right, but the script would not notice if this line, or the length test itself, were broken later. It belongs to no check row: C6 asks for three other faults, and they are found. D13 does not make it a failure. It is worth a repair in the next phase.
- `--new <folder>` on a bare copy of `keel_state` always shows these version lines; a control run that way needs a run on an unchanged copy beside it.

## Carried to the next phase

Round 8's six entries, each run again: all six still differ, in the same way. No new one was found. In each, `\\server\share\project` was this machine's own share, `\\localhost\C$\...`.

1. **`status` in a project on a share, where its branch is ahead of its remote.** Working folder `\\server\share\project`.
   - Old: says nothing of it. New: `2 commit(s) on 'main' have NOT reached the remote 'origin' (...), read live from git ls-remote. They exist only on this machine.`
   - Likely for anyone who keeps a project on a share. The new answer is the right one.
   - Cause: the old tool hands git the long form of the folder, and git cannot read it. The changelog names this cause's effect on `repos` only.
2. **`status` in a project on a share that has a handoff**, `status -Report` too.
   - Old: `handoff: \\server\share\project\plan\handoffs\now.md`. New: `handoff: plan\handoffs\now.md`.
   - Likely, wherever there is a handoff there.
   - Cause: the old tool cuts the root off the path, and its root has the long form.
3. **`status` in a project on a share, with a phase whose act log has a `Produced:` line.**
   - Old: `W1.1 verify PASS no longer matches what it verified: 2 path(s) moved`. New: `3 path(s) moved`; the first path named can differ too.
   - Likely where such a phase is open.
   - Cause: PowerShell refuses the long form as a path, so the old tool leaves out every relative `Produced:` piece there.
4. **`resolve -Path \\server\share\project\.`**, and `\.\`, `\src\..`, `\src\..\`.
   - Old: `project '.' at '...\project\.'`, or `project '..'`. New: `project 'project' at '...\project'`, with a `\` at the end where one was typed.
   - Unlikely: a full path to a share with dots in it. The new answer is the right one.
   - Cause: PowerShell does not tidy the dots in such a path, and the old tool takes the last part as the project's name.
5. **`resolve -Path \\server\share\project/`**, a slash at the end.
   - Old: the root ends in `/`. New: it ends in `\`.
   - Unlikely. Cause: PowerShell keeps the slash as typed.
6. **`resolve -Path \`**, and `/`, with the working folder on a share.
   - Old: exit 90, `-Path '\' does not exist.` New: exit 91, `No keel project found by walking up from '\'.`
   - Unlikely. Cause: Windows reads `\` there as the share's own top, and PowerShell finds nothing.

## Differences judged rarer

Round 8's entries in its order, every one run again. "Named" says whether the changelog's known limits hold it.

1. **A project folder whose name holds square brackets**, such as `site [1]`: `status`, `resolve` and `tree` inside it. Still differs: old exit 91, new exit 0 with the project. Reason: the old tool refuses the first command there, so nobody has a working project in one. Named: yes.
2. **A `-Path` on a drive that is no disk**, `HKCU:\`, `env:`, `HKLM:\SOFTWARE`. Still differs: old 91, new 90. Reason: a project is a folder. Named: yes.
3. **`-Path \\?\<folder>`**: `resolve` and `status`. Still differs: exit 0 in both, the root in another form, and the handoff's path whole in the old and short in the new. Reason: programmers' notation that no skill gives. Named: yes.
4. **`-Path ...`** (three dots). No difference, as in rounds 7 and 8.
5. **A non-breaking blank between an option and its value**, `status -phase<U+00A0>W1.1`. Still differs: exit 1 in both, another name in the message. Reason: the code and the sentence are the same. Named: yes.
6. **An option name with a digit or mark of another script**, `-²: ٠a`. Still differs: exit 1 in both, another name in the message. Reason: nobody types these. Named: yes.
7. **A stamp in small letters**, in a handoff or in a gate under `progress/`. Still differs: `status` and `status -Report` pass over the handoff; `status -Report` shows the older `REJECTED` where the old tool shows `APPROVED`. Reason: the tool writes every stamp in capitals. Named: yes, both.
8. **A whole file wrapped in a list**, `[ {...} ]`. Still differs: a shared project's `keel.json`, old 0, new 91; `repos` lists in the old and declares none in the new; `state.json`, old 0, new 1. Reason: nobody wraps the file. Named: yes.
9. **A `state.json` that holds only `[]`, a number or a text.** Still differs: exit 1 in both, another message. Reason: only the tool writes this file. Named: yes.
10. **A repo's `path` that is a list of two**: `repos`. Still differs: old 1, new 0. Reason: one repo has one path. Named: yes.
11. **An item whose `id` is null or empty.** Still differs in the same places: `tree` with such an epic (null, in `state.json`: old 0, new 1 after 3 MB; empty: exit 1 in both, another message), and `status -Report` with such a phase. Reason: a merge does not write `null` or `""`, and no command stores either. Named: yes.
12. **A repo path with a name of more than 255 characters.** No longer differs, the emoji case that decided round 8 included.
13. **`-Path FileSystem::<folder>`**: `resolve` old 0, new 90. Still differs. Reason: PowerShell's inner notation. Since the old tool prints that form for a project on a share, a person could copy it from there. Named: yes.
14. **`-OutBuffer 1`, and `-OutVariable` with `true`, `?` or `global:`**: `tree`. Still differs: less text; exit 1, 1 and 2 against 0. Reason: PowerShell's own options, which no skill gives. Named: yes.
15. **JSON no command writes**, as a title in `state.json`: `"\/Date(0)\/"`, a key `__type`, a key `PSObject`, a list 101 deep, `-0E02`. Each still differs. `1e-29`, also named, agrees. Reason: only the tool writes the file. Named: yes, each.
16. **A project on a network share, D12(a)'s limits.** The changelog's sentences are true as built: the root is the plain path where the old tool prints `Microsoft.PowerShell.Core\FileSystem::` before it; `repos` names the branch where the old one says `unknown` (or `branch: could not be determined` where none is declared); in a shared project `status`, `tree`, `order` and `goal-coverage` are exit 0 against 90. They do not cover entries 1 to 6 of the list above.
17. **A stored root that is no folder**, `env:`, `HKLM:\SOFTWARE` or `Microsoft.PowerShell.Core\Registry::HKEY_LOCAL_MACHINE\SOFTWARE`: `list` marks it `[PATH MISSING]` in the new tool and not in the old. Still differs. Reason: a project's root is a folder. Named: only by the general sentence.
18. **A repo path that goes through a name of 300 characters and back**, `xxx.../..`: `repos` finds it in the old and says `MISSING` in the new. Still differs. Reason: nobody writes one. Named: only by the general sentence.
19. **A `Produced:` path of 40,000 characters** in all, no name over 255: the old tool leaves it out, the new one takes it as a missing file. Still differs. 6 names of 200 characters agree. Reason: nobody writes one. Named: only by the general sentence.

`-?` was not run again; D9 allows its difference. The writing forms are refused as not built, as planned.
