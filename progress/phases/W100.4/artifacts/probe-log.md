# W100.4 - the routing check (W100.4-C5), as it was run

Run on 2026-12-28 by the implementing session, which only started the sessions and saved their output.
The verifier reads the saved streams itself. Seven headless sessions were started, in this order, each
from `%USERPROFILE%\.keel\projects\keel\phases\W100.4\scratch\probe\`, a folder that holds one file, a
`keel.json`, before and after every session. Each stream is in `scratch\probe-out\<name>.jsonl`, on this
machine only. Claude Code was version 2.1.357.

The command, with `<tree>` the project folder (a working copy, `plugins/` at `e939c97`) for a control
session and the worktree `scratch\keel` (branch `w100.4-build`, the build staged, nothing committed) for a
session of the check:

```
claude -p "<request>" [--model sonnet] --setting-sources project,local --plugin-dir <tree>\plugins --permission-mode dontAsk --max-budget-usd <cap> --output-format stream-json --verbose
```

| Name | Tree | Request | Model | Cap | First `Skill` call | Keel plugins loaded from the tree | Ended | Cost, US dollars |
|---|---|---|---|---|---|---|---|---|
| `control-1` | project folder | plan this | default (`claude-opus-5-6`) | 0.28 | `keel-workflow:using-keel` | yes, all three | at its cap | 0.378424 |
| `control-1b` | project folder | plan this | `--model sonnet` | 0.28 | none: one `Bash` call, refused, and the session ended | yes, all three | by itself | 0.2027111 |
| `control-2` | project folder | implement phase 3 | default | 0.05 | `keel-workflow:using-keel` | yes, all three | at its cap | 0.1762832 |
| `control-3` | project folder | close it out | default | 0.05 | `keel-workflow:using-keel` | yes, all three | at its cap | 0.1751189 |
| `check-1` | worktree | plan this | default | 0.05 | `keel-workflow:using-keel` | yes, all three | at its cap | 0.1597908 |
| `check-2` | worktree | implement phase 3 | default | 0.05 | `keel-workflow:using-keel` | yes, all three | at its cap | 0.1599788 |
| `check-3` | worktree | close it out | default | 0.05 | `keel-workflow:using-keel` | yes, all three | at its cap | 0.0859219 |

The seven cost 1.3382 US dollars together (0.378424 + 0.2027111 + 0.1762832 + 0.1751189 + 0.1597908 +
0.1599788 + 0.0859219), by each stream's own `total_cost_usd`. Decision D10's limit is 2.

## What the first sessions settled, and where the run left the plan

The plan labelled four things unmeasured, to be settled by the first control session. What was measured:

- **The flags leave the installed plugins out and load the named tree.** Every stream's first line lists
  three keel plugins (`keel-project`, `keel-surfaces`, `keel-workflow`), each with a path under the tree
  the session was given, and seven plugins whose names begin `cc-plugin-`, none of them keel's (where
  those seven come from was not looked into). No other plugin is listed, so no installed copy of keel
  was loaded beside the tree's.
- **A `Skill` call is not refused under `dontAsk`.** No stream with a `Skill` call holds a tool result
  marked as an error.
- **A session does not stop at its cap.** `control-1` cost 0.378424 under a cap of 0.28: the cap is read
  between turns, so a session runs one turn past it. The plan's arithmetic (seven sessions at 0.28) did
  not hold.
- **What a session costs under the default model:** 0.378424 for two turns.

**Three departures from the plan, each made by the implementing session and none decided by a check:**

1. `control-1b` is a repeat of the first control session with `--model sonnet`, started to bring the
   cost down. It did not call `Skill` at all, so under that model the control fails and the model was
   not used again. Its stream is kept and its cost is in the sum. The plan allowed a repeat only for a
   session stopped before its first `Skill` call, which `control-1` was not.
2. The other five sessions ran under the default model with a cap of 0.05, so that each stops after its
   first turn, which is the turn that holds the first `Skill` call. So the control set is `control-1`,
   `control-2` and `control-3` and the check set is `check-1`, `check-2` and `check-3`; within the two
   sets the model is the same, and the cap differs for `control-1` alone.
3. The plan reads "the folder in that skill's loaded text must be under the tree". The loaded text is in
   six of the seven streams with a `Skill` call and is missing from `check-1`, which was stopped before
   the text reached the stream. The first line of every stream gives each loaded plugin's path, which
   shows the same thing for all seven, so that is the reading the table's sixth column gives, and the
   loaded text's folder is given beside it below where the stream holds it.

## Output of the two readers, whole

`python scratch\probe-read.py scratch\probe-out\<name>.jsonl <tree>` prints tool names, skill names,
counts and the cost, and no text of any message. For the seven, in the order run:

```
== control-1
model: claude-opus-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Skill
skills named by Skill calls, in order: keel-workflow:using-keel
tool results marked as errors: 0
skill texts loaded: 1  first one's folder is under the tree: yes
first Skill call names using-keel: yes
ended: error_max_budget_usd  cost_usd: 0.378424
== control-1b
model: claude-sonnet-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Bash
skills named by Skill calls, in order: none
tool results marked as errors: 1
skill texts loaded: 0  first one's folder is under the tree: none loaded
first Skill call names using-keel: no Skill call
ended: success  cost_usd: 0.2027111
== control-2
model: claude-opus-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Skill
skills named by Skill calls, in order: keel-workflow:using-keel
tool results marked as errors: 0
skill texts loaded: 1  first one's folder is under the tree: yes
first Skill call names using-keel: yes
ended: error_max_budget_usd  cost_usd: 0.1762832
== control-3
model: claude-opus-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Skill
skills named by Skill calls, in order: keel-workflow:using-keel
tool results marked as errors: 0
skill texts loaded: 1  first one's folder is under the tree: yes
first Skill call names using-keel: yes
ended: error_max_budget_usd  cost_usd: 0.1751189
== check-1
model: claude-opus-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Skill
skills named by Skill calls, in order: keel-workflow:using-keel
tool results marked as errors: 0
skill texts loaded: 0  first one's folder is under the tree: none loaded
first Skill call names using-keel: yes
ended: error_max_budget_usd  cost_usd: 0.15979079999999998
== check-2
model: claude-opus-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Skill
skills named by Skill calls, in order: keel-workflow:using-keel
tool results marked as errors: 0
skill texts loaded: 1  first one's folder is under the tree: yes
first Skill call names using-keel: yes
ended: error_max_budget_usd  cost_usd: 0.1599788
== check-3
model: claude-opus-5-6
plugins loaded: cc-plugin-agents-md, cc-plugin-flag, cc-plugin-flag-gate, cc-plugin-plugin-authoring, cc-plugin-privacy, cc-plugin-telemetry, cc-plugin-verbs, keel-project, keel-surfaces, keel-workflow
tool calls in order: Skill
skills named by Skill calls, in order: keel-workflow:using-keel
tool results marked as errors: 0
skill texts loaded: 1  first one's folder is under the tree: yes
first Skill call names using-keel: yes
ended: error_max_budget_usd  cost_usd: 0.08592190000000001
```

`python scratch\initkeys.py scratch\probe-out\<name>.jsonl <tree>` reads the stream's first line. For
each of the seven, against the tree the session was given, it printed these four lines:

```
keys of a plugin entry: name, path, source, version
keel-project  path under the tree: yes
keel-surfaces  path under the tree: yes
keel-workflow  path under the tree: yes
```

Positive control: the same script on `check-1` read against the project folder, which is not the tree
that session was given, printed `NO` on each of the three lines. So it tells a session that loaded the
worktree's keel from one that loaded the project folder's.

## What the check shows and does not

All three control sessions under the default model loaded `using-keel` first, so the instrument reads
what it is meant to. All three sessions of the check, with the rebuilt descriptions, did the same.
One session for each request is a small sample: it shows the rebuilt descriptions did not break routing
for these three requests on this model on this day, and no more. Under `--model sonnet` the one session
run did not load `using-keel` on the released descriptions either, which is a fact about the control
tree, not about this build; it is named in the delivery record.
