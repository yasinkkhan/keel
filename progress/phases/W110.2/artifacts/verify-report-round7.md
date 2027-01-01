# Verify report — W110.2

Positive control: the session probe used for W110.2-C8 (one line typed in a session to the old tool and to the forwarder, then exit code, output and every stored file compared) was given a text both tools are known to treat differently, 40,000 characters, and reported it: `exit 0 90`, old stored, new not. The word probe was given 1,200 random lines and named 10 that arrived changed, all from two causes below. Each other check's broken form is in its row.

Round 7, a short round under D19. The section on the previous round was given. HEAD is 69c867b; `git diff --cached --no-renames` equals `changes-keel.patch` byte for byte; the old tool equals commit 9222838's. Every probe that writes ran with `USERPROFILE` inside the round's scratch folder; my own probes ran with `KEEL_OUTWARD=block`, and `PATHEXT` was not touched. Before this report was written, the hash of every project file, the index's hash and `git status` were the same as at the start.

**The carry holds.** `changes-round6.patch` and `changes-keel.patch`, each applied to its own clone of HEAD, give 1,006 indexed files each; `git ls-files -s` of the two differs in two lines only, `CHANGELOG.md` and `keel_state/forward.ps1`. The second clone's index equals the project's. `changes-round6.patch` is also byte for byte the staged change round 6 kept for itself. So no Python file of the package and neither comparison script has changed.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W110.2-C1 | PASS | run-by: agent | A clone with the staged forwarder at the old path and `suites-scratch.patch` applied, nothing else edited: all eight suites exit 0. Cases, from the suites' own last lines, all with `0 failure(s)`: concurrent-writes 27, dispatch-check 51, outward-guard 43, items 67, quarantine 7, signal-judgement 364, ordered-plan 194, shared-progress 253. The old tool's numbers are carried from round 6, since it has not changed: 27, 51, 46, 67, 7, 364, 194, 253. Broken, a forwarder holding `exit 0` alone, run this round: every suite fails, exit codes shared-progress 6, concurrent-writes 6, the other six 1. |
| W110.2-C2 | PASS | run-by: agent | Not run again, as D19 allows; the carry above holds. Round 6's result, from verify-report-round6.md: `old 48, new 48; in the old alone []; in the new alone []`; `made-up verb: 90`; broken, a verb removed and a verb added each showed. |
| W110.2-C3 | PASS | run-by: agent | Not run again, as D19 allows; the carry above holds. Round 6's result, from verify-report-round6.md: seven runs of 20 rounds, each `entries kept 40 of 40; missing []`, `LOST SILENTLY: 0`; broken, the lock-off copy, `LOST SILENTLY: 1`. |
| W110.2-C4 | PASS | run-by: agent | Not run again, as D19 allows; the carry above holds. Round 6's result, from verify-report-round6.md: `starts a program or a connection: ['proc.py:run subprocess.run']`; with the block on, six sending forms left the fake gh's log at 0 bytes each; broken, the planted second call was named, and with the block off the logs held 879, 702, 255, 86, 85 and 281 bytes. |
| W110.2-C5 | PASS | run-by: agent | Not run again, as D19 allows; the carry above holds. Round 6's result, from verify-report-round6.md: in each layout `the same answers of both, status, -Json, -Phase, tree: [True, True, True, True]`, `delivered: True`; broken, `control, one stored byte changed: differs`. |
| W110.2-C6 | PASS | run-by: agent | `scripts/check-suite-docs.ps1 -CommitGate` on the staged change in the project, before this report was written: `clean`, exit 0, `49 path(s) staged, 43 of them under plugins/`; the index's hash was the same after it. In a clone holding the whole change: `clean`, exit 0. Broken, in that clone, with `CHANGELOG.md` unstaged and put back: `FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.`, a second FAIL that the newest entry is headed 0.108.0 where marketplace.json claims 0.109.0, `2 problem(s).`, exit 1. |
| W110.2-C7 | PASS | run-by: agent | Not run again, as D19 allows; the carry above holds, and the changelog's limits 1 to 7 are not among the lines changed since. Round 6's result, from verify-report-round6.md: all six carried lines still differ, limits 1 to 6 name each, and D14(b) approves them; broken, the package of commit d75d2d7 shows the same six. |
| W110.2-C8 | FAIL | run-by: agent | For `forward.ps1` alone, as D19 has it. The repair itself holds, but **(1)** a command the tool refused ends with exit 0 when the calling script or function has set `$LASTEXITCODE = 0`: old `NOT saved`, `after: 94`; forwarder `saved`, `after: 0`; **(2)** a text that ends in a backslash and a line feed is stored with the backslash doubled, exit 0, by `-File` and in a session; **(3)** the word `--%` is dropped, which in one form loses a text with exit 0. See the next section. The rest of C8 is carried from verify-report-round6.md and was not run again, as D19 allows: `0 difference(s)` over 1,408 commands in 116 writing cases; `--self-test` reported all 33 planted faults. |

## Overall

FAIL — W110.2-C8 fails on `forward.ps1`: it can still turn a refusal into exit 0, and it can change or drop a text while reporting success. The other seven checks pass, five of them carried from round 6.

## The defects that fail W110.2-C8

None was made by the last repair: round 6's forwarder has the same lines for all three. Each was measured on both tools, on a scratch project.

**1. A refused command ends with exit 0 when the caller has its own `$LASTEXITCODE`.** The script ends with `exit $LASTEXITCODE`, and `Find-StatePython` tests `$LASTEXITCODE -ne 0`. Both read the nearest variable of that name. PowerShell stores a program's exit code in the global one, but a function or a script started with `&` that has written `$LASTEXITCODE = 0` has a variable of its own, and the forwarder sees that one.

| Typed in a session | Old tool | Forwarder |
|---|---|---|
| `function save($d) { $LASTEXITCODE = 0; & <tool> note-friction -Phase W9.9 -Kind gap -Detail $d; if ($?) { 'saved' } else { 'NOT saved' } }; save 'a note'; "after: $LASTEXITCODE"` | `NOT saved`, `after: 94` | `saved`, `after: 0` |
| a script file started with `&` whose first line is `$LASTEXITCODE = 0`, the same command | `failed`, `after: 94` | `done`, `after: 0` |
| the same kind of function, `add-goal` with an id already there | `ok=False`, exit 90 | `ok=True`, exit 0 |
| the caller's own variable holds 7, or `$null`, and the command is good | stored, exit 0 | not stored, exit 90, and a false message that no Python was found |
| control: `$LASTEXITCODE = 0` at the top of a script started with `-File` | exit 90 | exit 90 |

The refusal's text still goes to the error stream. Why it fails: D19 asks that a command the script could not hand on "never ends with exit 0", this is the same loss round 6 failed on, and setting `$LASTEXITCODE = 0` before a call is, in my judgement, an ordinary habit in scripts; no script of keel does it (one sets `$global:LASTEXITCODE`, which is harmless here). Reading and writing `$global:LASTEXITCODE` throughout looks like the whole cure; I did not try it.

**2. A text that ends in a backslash and a line feed is changed.** `ConvertTo-NativeArgument` doubles the backslashes at the end with the pattern `(\\+)$`, and in .NET `$` also matches before a last line feed. So backslashes that are not at the end are doubled, and Python reads them as they stand.

| Text, `\n` for a line feed | Old tool stores | Forwarder stores |
|---|---|---|
| `see C:\temp\` + `\n`, in a session | one backslash at the end | two |
| the same by `powershell.exe -File` | one | two |
| `two\\` + `\n` | two | four |
| a file whose last line is `The build folder moved to C:\build\out\`, read with `Get-Content -Raw` and given to `note-friction` | one | two |
| controls: ending in a carriage return and a line feed, in two line feeds, or with the backslash before a line feed inside the text | as given | as given |

Exit 0, and nothing is said. Why it fails: it changes a stored text silently, and a person can meet it, with any file saved with plain line feeds whose last line ends in a folder's path. It is uncommon. `\z` in place of `$` would end the match at the real end.

**3. The word `--%` alone is dropped.** PowerShell takes it as its own mark when it starts a program, even out of a list of words.

- Silent: `revise-phase -Phase W1.1 -Due 2027-09-01 -Scope:'--%'` answers `Revised W1.1.` with exit 0 in both; the old tool stores the scope `--%`, the forwarder leaves the old scope.
- Silent: `add-goal -Id G207 -Text real '--%'` is refused by the old tool and stored by the forwarder.
- Told: `add-goal -Text '--%'`, `note-friction -Detail '--%'` and `conclude-project -Detail '--%'` are stored by the old tool and refused by the forwarder, mostly with exit 1.
- After such a word, `%NAME%` in a later text is replaced by that variable's value. Seen in what the tool receives; I found no command line where it is then stored and the old tool takes the line.

Alone I would call this too rare to meet. It is counted because D18 fails a silent loss however rare, and the script could refuse the word as it refuses a NUL. A `--%` inside a longer text is passed whole.

## What holds

- **The repair.** The longest line, tried one character at a time through a stand-in tool: 32,543 plain characters arrive whole with exit 0 and 32,544 to 32,555 are refused with exit 90; with quotation marks alone 16,270 arrive and 16,271 to 16,282 are refused. None of the lengths tried was cut. The changelog's "about 32,700 characters, in which a quotation mark counts twice" is the whole line and is true.
- **A Python that is no program**: exit 90, `ok=False` and the `KEEL-STATE:` line, by `-File` and in a session, plain, in strict mode, with `$ErrorActionPreference` at `Stop` and at `SilentlyContinue`, under `2>&1`, and with the caller's own `$LASTEXITCODE = 0`.
- **A NUL**: refused with exit 90, in strict mode too.
- **Words passed on.** 1,350 random lines in a session and 240 by `-File`, made of quotes, backslashes, blanks of many scripts, line breaks, control characters and wildcards. 12 differ, every one from point 2 or 3.
- **130 lines typed in a session to both tools.** Among those that agree: half an emoji, numbers such as `007`, `1.10` and `1e3`, dates, lists that are no array, objects, a session moved to another folder or to a drive of its own, and input piped in.

## Other differences, which do not fail the bound

For the operator to judge, each with my reason. In none is a command reported as done when it was not.

1. `-Path K:\` where `K:` is a drive made in that session with `New-PSDrive`: the old tool finds the project, the forwarder refuses with exit 90. Rare, and told.
2. An option's value that is a list object and not an array, whose text starts with a dash: refused with exit 1. Rare, and told.
3. `$o = & <tool> tree` in a session whose console is not UTF-8: letters the console's code page lacks are lost in `$o`, where the old tool keeps them. What is stored is right, and with the console at UTF-8 both agree. A person could meet this one when reading a captured answer, not when writing. The changelog does not name it.
4. `-OutVariable o` stays empty. No skill uses it.
5. With `$ErrorActionPreference='Stop'` and `2>$null`, a refusal raises an error in the session where the old tool sets the exit code. It is the `2>&1` limit in another form; the changelog names only `2>&1`.
6. After `| Select-Object -First 1` the exit code is -1 where the old tool leaves none. The commands tried were stored by both.

## Anything else I noticed

- The eight suites passing says nothing of the three defects: no suite calls the tool from a function with its own `$LASTEXITCODE`, and none gives such a text.
- The changelog says of the forwarder's texts only what is refused, and the comment at the top of `forward.ps1` says it passes on "each argument as it came". Defects 2 and 3 make that untrue for two kinds of text.
- The changelog entry names no person and credits no decision to anyone.
- An untracked `scripts/__pycache__/` is in the project. It was there before this round's first command.
