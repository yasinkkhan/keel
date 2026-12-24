# Verify report - W105.0

Positive control: the transcript search that finds none for four projects (`verify_ind4.py`, re-run 2026-12-24 10:35 -05:00) finds keel's with the same match: `keel verdicts 269 folders matching 1 direct entries {'dir:other': 39, 'file:.jsonl': 43, 'dir:memory': 1} jsonl at any depth 162`. For the word search, `git show v0.102.0:plugins/keel-surfaces/skills/keel-dashboard/SKILL.md`: `cost lines: 0 occ: 0`, `lanes lines: 2 occ: 2`; the same search on a path that does not exist prints `fatal: path ... does not exist` and `0`.

Scripts named `verify2_*.py` are this round's, in `%USERPROFILE%\.keel\projects\keel\phases\W105.0\scratch\`. Projects other than keel are numbered, not named.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W105.0-C1 | PASS | run-by: agent | Heading: "Measured 2026-12-24, at keel commit `a9fd927`"; `git log -1 a9fd927`: `a9fd927 2026-12-24 06:53:57 -0500`. All 16 items name a command or a file and what it gave, and none re-took differently. `measure.py` and `measure5.py` re-run: `rc 0`, byte-identical to `measure.out` and `measure5.out`. The item that failed round 1 now says "no transcript", and holds: `project1 verdicts 101 ... jsonl at any depth 0`, `project2 verdicts 915 ... 0`, `project4 verdicts 176 ... 0`, `project6 verdicts 55 ... 0`. Item by item under "C1, the items", with the two readings checked only in part. |
| W105.0-C2 | PASS | run-by: agent | Table parsed: `W105.1 325 agent keel`, `W105.2 276 agent keel` (scope length, actor, repo). Marker: `<!-- keel:phases W105.1,W105.2 run=W105.1,W105.2 -->`. Prose: "**Run order: W105.1, W105.2**, numeric order". Two phases, two distinct places, one order. |
| W105.0-C3 | PASS | run-by: agent | Parsed: W105.1-C1 to C13 and W105.2-C1 to C13, all numbered, each with a `Control` or `Controls` sentence; each read, and each says what decides it. Form carried: "Every check below is unmeasured at W105.0, because the thing it checks is not built". The three that also state a printed control re-ran the same: `git ls-remote origin refs/tags/v0.102.0 refs/tags/v0.103.0` printed the one line `8e648545b99f42da1f0915485af08628e89aed65 refs/tags/v0.102.0` (W105.1-C12, W105.2-C13); `cost` 0 and `lanes` 2 (W105.2-C12). |
| W105.0-C4 | PASS | run-by: agent | W105.1: `13 empty [] checks not in rows {'W105.1-C13'} undefined set()`; W105.2: `12 empty [] checks not in rows {'W105.2-C11'} undefined set()`. Both unlisted checks open "Bounds the phase". |
| W105.0-C5 | PASS | run-by: agent | Opening of each Reasoning cell: D2 and D3 `**Decided by the operator**, Yasin Khan (p-3f`; D1 and D4 to D15 `**Proposed by the planning session`. 15 of 15. |
| W105.0-C6 | PASS | run-by: agent | Spec: "**Goals:** G1". `CHARTER.md` line 56 holds `**G1**`, "I can plan a large project with Claude and the plan survives sessions, compaction and months of gaps". `keel-state.ps1 goal-coverage`: `G1  CLAIMED by 4: W104, W105, W106, W107`. |
| W105.0-C7 | PASS | run-by: agent | Section 4: "The next runnable phase is **W105.1**.", the first in the declared run order. |
| W105.0-C8 | PASS | run-by: agent | Pre-enact half only. `plan.md` change 4 registers W105.1 (`-Actor agent -RunOrder 1 -Repos keel`) and W105.2 (`-Actor agent -RunOrder 2 -Repos keel`), each scope "verbatim from section 4"; the table holds those two rows and no other, with the same actor, order and repo and no due date. Neither scope holds an apostrophe, so the single quotes hold. `keel-state.ps1 tree` lists only W105.0 under W105 now. The other half is owed in the delivery record. |

## Overall
PASS - all eight checks hold, C8 for its pre-enact half; the item that failed round 1 is now true.

## C1, the items

- **Sessions, responses, cost** (`verify2_ind.py`, `verify2_attr.py`, own code): `'records': 61541, 'assistant': 20441 ... 'top files': 42 ... 'sub files': 116`, `distinct 10517 two files 0`, no unreadable line; `total 868.89 sub 324.56`; `{'phase': 823.16, 'tail': 18.09, 'none': 27.63} with -Path 1 sessions without 9 of 42`; `overlaps 0`; `sessions with a cost-state 42`; `<synthetic>` on 59 records. Subagent files all `<sid>/subagents/agent-<id>.jsonl`, `sessionId differs from folder 0`. The five quoted pairs of ours against Claude Code's own cost are in the re-run of `measure.py`.
- **Verdicts and commands.** `verify2_cmds.py`: `closed verdicts 301`; `'commands': 305, 'ok': 301, 'not ok': 4`. My first matching tied 298 of the 301 to one session, the nearest record agreeing; my parser had missed the other 3, and `verify2_three.py` finds for each the command, with the success line, in the session of the nearest record.
- **Folders.** First working directory: keel's folder `{'root': 43}` now (42 at the cut), the second `{'other': 44}`; two folder names begin with keel's.
- **The page.** `Set-KdModel` read whole: it copies `verdict`, not `at`, and carries `order` and `runOrder`. No match in the script for `transcript`, `jsonl`, `.claude` or `session`; control `verdict` matches 3 lines. Line 724: "The loop: one thread." No plugin or script file differs from `v0.102.0`.
- **The saved report.** 16 top-level keys; 40 phases; 264 gates with a verdict, whose keys include no author or machine; `['W100.0', 'W105.0', 'W106.0', 'W107.0', 'W94.0', 'W95.0']`; no key named for a worktree. `keel-state.ps1 order`: W105, W106, W107, W94, W95, W100. `git worktree list`: the main checkout alone. `progress/closed/W104.json`: `('W104.4', 'abandoned', 0)`.
- **Live pages, by `curl`.** Pricing: Opus 5.6 and 5.5 at `$4`, `$5`, `$8`, `$0.20`, `$20`. Settings reference: default `30`, "a background sweep", "without showing a message", and desktop sessions kept "past this period".
- **Checked only in part, being dated readings.** Probe 4 prints `oldest 30.1 days` and the newest verdict of the four as `2026-11-07T17:24:01`, but `cleanupPeriodDays = 90`: that the setting was unset at the first run I could not re-take. `read-probe.ps1` now prints `MB 343.8` and `4080 ms` against the quoted 335.6 MB and 3,916 ms, in keeping with growth since. Probe 5 still prints 29.2 MB for the largest session.

## Anything else I noticed

- No check covers how a session was started. Section 5 puts `entrypoint` in the record and D15 names it, but W105.1's requirement rows and C2 (start, end, days, models, modes, efforts) do not.
- The spec does not say whose midnight divides days. `measure5.py` uses the machine's local time, giving the quoted 34 sessions on one day and 8 on two; by UTC, `verify2_ind.py` gives 32 and 10. W105.1-C2 ("crosses midnight") and the page's day headings depend on it.
- Section 1's opening says `measure5.py` leaves out every record after the cut and prints the same figures when run again. It counts files and their sizes before applying the cut: `measure5.out` reads `sessions 43 first cwd {'root': 42}`. A new session, or growth of the largest one, will change that line; no quoted figure rests on its session count.
- Section 5 says three controls could be run at planning. A fourth looks runnable: W105.2-C10's, the `v0.102.0` suite on the `v0.102.0` copy, since both are at that tag. The spec does not say it was left out or why.
- "The report names no worktree" is true of its fields. Its free text (friction, questions, a scope) uses the word 10 times, once naming a scratch worktree since removed.
