# W110.1 - grounding

Taken 2026-12-29 at commit 6656d39, on Windows 11 with Windows PowerShell 5.1.26100.

Measured: the lines below, each with what it returned.

| What | How | Returned |
|---|---|---|
| The old tool is the one the spec names | `git rev-parse 9222838:<path> HEAD:<path>` and `git hash-object <path>` | `a6ab54d86310e9047145e0440a6e900812e707d2`, three times |
| Its size | `wc -lc`; `grep -c '^function '`; an `awk` count of the arms after line 6073 | 10824 lines, 644749 bytes, 243 functions, 48 verb arms |
| The help lists the same 48 verbs | words of the help text compared with the arm names, `comm -23` | every arm name occurs in the help. The help also holds ordinary words, so this says nothing is missing from it, not that nothing is extra |
| The main switch | read | line 6074, inside a `try` whose `finally` releases the locks |
| The two state layouts | read, lines 830 to 2069 | as the prompt says: `state.json`, or one file per item under `progress/` through `Read-SharedState` (line 1283) |
| How processes start | `grep` for a call operator outside comments, then read | two call sites, lines 4531 and 4533, both inside `Invoke-Native` (line 4505). 26 lines call `Invoke-Native` |
| Where the outward block is asked | `grep` for `Test-OutwardBlocked` outside comments | nine call sites. Two are reached by reading: the remote reading in `status` (line 4734) and the visibility reading in a `signals-push` preview (line 5580). Two more refuse a `signals-relink` (lines 9648 and 9735) |
| Which arms write | every writing call listed by arm, then each arm with a reading form read whole | in `investigation.md` |
| Times | one run each, `KEEL_OUTWARD=block` | `status` 12.3 s, `tree` 6.8 s, `resolve` 0.7 s. The prompt's figures hold |
| Pythons here | `which -a`; each run with `-V` | 3.14 and 3.13 installed, `py` in the Windows folder, and `python3` only as the alias in the Windows apps folder. The prompt is right that the name alone proves nothing |
| Python 3.9 | `uv python install 3.9` into a scratch folder, no registry entry and nothing on the path | 3.9.25 runs. The prompt's open question is answered: the floor need not be raised for want of a copy |
| Line-ending pins | `git check-attr eol text` | `.py` is `lf`, `.ps1` is `crlf`; `.cmd` and a file with no extension are `auto`, so a shell launcher checked out on Windows could become CRLF and fail. It needs a pin |
| The names chosen for the new files are free | `grep -rIl` for `keel_state` and for `keel.cmd` in the repository | no file, both times |

Instructions of the prompt re-taken: the paths it names exist, except the new files it asks for; `status` names this
phase; the nine checks were compared with the spec's text and agree; `DESIGN-CHARTER.md` was read whole.

Not read: the bodies of the arms that only write (`add-*`, `revise-*`, `record-verdict`, `close`, `send` and the
others in `investigation.md`'s second list), because this phase ports none of them; the list of their writing calls
shows that each writes. The other projects' stored states, which check C5 opens in copies and reports as counts. The
eight old suites, which are W110.2's. The run time of GitHub's suites, which the enact step reads.
