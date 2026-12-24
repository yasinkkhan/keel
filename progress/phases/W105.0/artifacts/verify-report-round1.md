# Verify report - W105.0

Positive control: the folder search behind the C1 failure (`verify_ind4.py`, `probe4.py`'s own name encoding and case-insensitive match, run 2026-12-24 10:32 -05:00) finds keel's folder and counts its transcripts: `keel verdicts 268 folders matching 1 direct entries {'dir:other': 39, 'file:.jsonl': 43, 'dir:memory': 1} jsonl at any depth 161`. It also reports a folder as absent where there is none: `project1 verdicts 101 folders matching 0`.

Scripts named `verify_*.py` are mine, in `%USERPROFILE%\.keel\projects\keel\phases\W105.0\scratch\`. Projects other than keel are numbered, not named.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W105.0-C1 | FAIL | run-by: agent | The item "Four other projects have work and no transcripts" says "and no transcript folder". Two of the four have one. `verify_ind4.py`: `project2 verdicts 915 folders matching 1 direct entries {'dir:memory': 1} jsonl at any depth 0`; `project4 verdicts 176 folders matching 1 direct entries {'dir:memory': 1} jsonl at any depth 0`; `project1 verdicts 101 folders matching 0`; `project6 verdicts 55 folders matching 0`. Both folders were created in August 2026, before the probe. `probe4.py` prints `sessions 0` alike for a missing folder and one with no transcript, so it could not back the phrase. The item's other half holds: no transcript in any of the four, verdicts 101, 915, 176, 55, newest `2026-11-07T17:24:01`. Every other item held; see "C1, the other items" below. |
| W105.0-C2 | PASS | run-by: agent | Section 4 read, and `verify_ind2.py`: `W105.1 agent scope len 325`, `W105.2 agent scope len 276`. Marker: `<!-- keel:phases W105.1,W105.2 run=W105.1,W105.2 -->`. Prose: "**Run order: W105.1, W105.2**, numeric order". Two phases, two distinct places, same order in both. |
| W105.0-C3 | PASS | run-by: agent | `verify_ind2.py` lists C1 to C13 under each phase, all numbered `W105.<p>-C<n>`; each read and states what decides it. The form carried is "unmeasured", given once for all: "Every check below is unmeasured at W105.0, because the thing it checks is not built". See the noticed items for its weak spots. |
| W105.0-C4 | PASS | run-by: agent | `verify_ind2.py`: `W105.1 req rows 13 ... uncovered ['C13'] bounds ['C13'] ... covered but undefined set()`; `W105.2 req rows 12 ... uncovered ['C11'] bounds ['C11'] ... covered but undefined set()`. ("uncovered" is a check no requirement row names; both say "Bounds the phase".) Every requirement row names at least one check. |
| W105.0-C5 | PASS | run-by: agent | `verify_ind2.py` prints the opening of each row's Reasoning cell: D2 and D3 `**Decided by the operator**, Yasin Khan (p`; D1 and D4 to D14 `**Proposed by the planning session`. 14 of 14 labelled. |
| W105.0-C6 | PASS | run-by: agent | Spec: "**Goals:** G1". `CHARTER.md` line 56: `\| **G1** \| I can plan a large project with Claude and the plan survives sessions, compaction and months of gaps \|`. `keel-state.ps1 goal-coverage`: `G1  CLAIMED by 4: W104, W105, W106, W107`. |
| W105.0-C7 | PASS | run-by: agent | Spec section 4: "The next runnable phase is **W105.1**.", first in the declared run order. |
| W105.0-C8 | PASS | run-by: agent | Pre-enact half only. `plan.md` change 4 registers W105.1 (`-Actor agent -RunOrder 1 -Repos keel`) and W105.2 (`-Actor agent -RunOrder 2 -Repos keel`), scope "verbatim from section 4"; the spec's table holds those two rows and no other, same actor, order and repo, no due date. `verify_ind2.py`: `apostrophes 0` in both scopes, so the single quoting holds. `keel-state.ps1 tree` shows only W105.0 under W105 today. The post-enact half is owed in the delivery record. |

## Overall
FAIL - section 1 states that four projects have no transcript folder, and two of them have one, holding no transcripts.

## C1, the other items

- **Fixed-time figures.** `measure.py` and `measure5.py` re-run: exit 0 and identical to `measure.out` and `measure5.out`.
- **Second instrument, sharing no code** (`verify_ind.py`, `verify_ind2.py`): `files Counter({'nested': 116, 'top': 42}) records 61541 assistant 20441 ... distinct 10517 multi-file 0`; `cost first-record 868.89 sub 324.56`; `to phases 823.16, tail 18.09, none 27.63`; `overlaps 0`; `days Counter({1: 34, 2: 8})`; 301 of 305 `record-verdict` commands with a success line for the same phase and gate, 4 without; `without 9` for sessions with no stage-moving command; `subagent sessionId != folder 0 nested shape bad 0`.
- **The page.** `Set-KdModel` read whole: it copies `verdict`, not `at`, and carries `order` and `runOrder`. No match for `transcript`, `jsonl`, `.claude` or `session` in the script. The loop's comment reads "The loop: one thread."
- **The saved `report.json`.** 16 top-level keys, 40 phases, 264 gates with a verdict, no key named for a worktree, an author or a machine; `unfinished` is `['W100.0', 'W105.0', 'W106.0', 'W107.0', 'W94.0', 'W95.0']`. `keel-state.ps1 order` prints W105, W106, W107, W94, W95, W100. `git worktree list` prints one line, the main checkout.
- **W104.4.** `progress/closed/W104.json`: `W104.4 abandoned 0` gates.
- **Rates.** The pricing page gives Opus 5.6 and 5.5 as $4, $5, $8, $0.20 and $20.
- **Settings reference.** Default `30`; "runs the deletion as a background sweep"; "deletes transcripts without showing a message".
- **Checked only partly, being dated readings.** `probe4.py` now prints `oldest 30.1 days` and `cleanupPeriodDays = 90`; that the setting was unset when it first ran I could not re-take. `read-probe.ps1` now prints `MB 340.9` and `3951 ms` against the quoted 335.6 MB and 3,916 ms, in keeping with growth since.

## Anything else I noticed

- `measure.py` does not apply its cut to Claude Code's own cost records (its header comment says so; section 1's opening paragraph does not). If one of the 42 sessions is resumed, or the 43rd writes such a record, the `cost-state` lines will no longer match `measure.out`.
- C3's one blanket sentence is untrue of some controls, which can be run now: `git ls-remote origin` already prints `refs/tags/v0.102.0` (W105.1-C12, W105.2-C13), and `v0.102.0`'s `SKILL.md` already gives 0 lines matching `cost` (W105.2-C12). W105.1-C11 and W105.2-C10 have no sentence marked `Control`, though the same paragraph speaks of "the control each names".
- The record in section 5 also holds mode, effort, context used, compactions, how the session was started and gates. The operator's approved list (D2, E4 D17) is dates, phases, model, token counts and cost. None of the additions is conversation text, but D2 and D17 do not name them.
- The settings reference also says that, by default, sessions started or last continued in Claude Desktop or Cowork are kept past the limit. Section 1's "Transcripts are deleted" item does not mention it.
