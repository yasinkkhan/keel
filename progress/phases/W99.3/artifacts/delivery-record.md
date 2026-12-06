# Delivery record - W99.3

**Phase:** W99.3 - a project's end, and the patches a shared project commits
**Delivered:** 2026-12-06 · **Actor:** agent · **Repos:** keel

## What shipped

- New verb `conclude-project -Detail "<why>"`: sets the project's `status` to `concluded`, with
  `statusReason` and `statusSetAt`, in `state.json` for a project kept on this machine and in
  `progress/project.json` for one that shares its progress; `-Reopen -Detail "<why>"` sets `active`.
  No `-Detail` exits 95 and writes nothing. Running it again replaces the reason and the time and
  says what the status was before. No other verb is refused (D10).
- `status` in a concluded project: a `CONCLUDED <date>: <reason>` line right after the title, and a
  continuation line saying nothing is named next; no `next:`, `others:`, `unowned:`, `OVERDUE:` or
  `CHASE:` line. `list` appends `[concluded]` to a concluded project's row, reading
  `progress/project.json` for a shared project. The shared form (`New-SpForm`, `Read-SharedState`)
  carries the two new fields (D10).
- `share-progress` writes `progress/**/*.patch -text` into the project's `.gitattributes`, creating
  the file or adding the line in the file's own line endings, and restores the file if the verb
  fails; `status` in a shared project prints a `WARNING:` naming the line when `git check-attr text`
  for `progress/phases/W1.1/artifacts/changes-repo.patch` does not read `unset` (new
  `Get-SpPatchRuleLines`) (D11).
- The wrapper's help names the verb and the rule; the `list` comment that said the field "is written
  once" is rewritten.
- `scripts/test-shared-progress.ps1` groups END (13 rows) and PATCH (6 rows): 201 -> 220 cases.
  `scripts/test-ordered-plan.ps1` rows `END-ordered-*` (4 rows): 134 -> 138 cases.
- `CHANGELOG.md`: lines under the existing `## marketplace 0.99.0` entry, with three known limits (an
  older keel drops the two new fields; an existing shared project is warned, not rewritten; the
  rollback on a failed `share-progress` is untested). No version bump (D9).

## Evidence

- **keel:** commit `7e8a58d781872a30151bc98ff39cf0a5ee01fbe0` on `main`, pushed (`git ls-remote
  origin refs/heads/main` prints that sha); patch `progress/phases/W99.3/artifacts/changes-keel.patch`
  (taken at gate 4, before staging, with `git diff HEAD`); verify report
  `progress/phases/W99.3/artifacts/verify-report.md` (round 1); enact record `enact-record.md`.

## Checks

| Check | Result | Decided by |
|---|---|---|
| W99.3-C1 | PASS | verify round 1: both kinds of scratch project; concluded and reopened with reason and time; every call with no `-Detail` exit 95 with file bytes and a whole-tree hash unchanged |
| W99.3-C2 | PASS | verify round 1: line 2 `CONCLUDED 2026-12-06: ...`, no `next:`, `OVERDUE:` or `CHASE:` while concluded, all three again after `-Reopen`, in ordered, shared and unordered projects; `list` marks and unmarks |
| W99.3-C3 | PASS | verify round 1: the file created holding exactly the rule; the rule appended after `* text=auto`; a committed CRLF patch stores 3 of 3 pairs, 0 without the rule |
| W99.3-C4 | PASS | verify round 1: warning under `unspecified` and `auto`; none with the rule, with `*.patch -text`, or in this repo (`unset`) |
| W99.3-C5 | PASS | verify round 1: changed prose built from `git diff --cached -U0`, no false sentence |
| W99.3-C6 | PASS | verify round 1: 220 >= 201 and 138 >= 134, 0 failures, exit 0; commit gate `clean`; no inventory drift (the inventory lists no verbs) |
| W99.3-C7 | PASS (post-enact) | answered here, below |

**W99.3-C7 (declared `post-enact`, INCONCLUSIVE at verify by declaration), answered:** `git ls-remote
origin refs/heads/main` printed `7e8a58d781872a30151bc98ff39cf0a5ee01fbe0 refs/heads/main`, the
pushed commit. `gh run view 47667681215 --json headSha,status,conclusion,createdAt,updatedAt,jobs`
printed `7e8a58d781872a30151bc98ff39cf0a5ee01fbe0 completed success 2026-12-06T15:33:49Z
2026-12-06T16:21:00Z suites: success`. PASS. (A first `gh run watch` stopped on an HTTP 502 from
GitHub's API while the run was in progress; the reading above was taken after it completed.)

## SUPERSEDED lines this phase wrote

None.

## Items the verify report sent here

- `PLANNED-c2-control-base` in `scripts/test-ordered-plan.ps1` now reports "not run" at the default
  `-BaseRef HEAD`, since HEAD's wrapper already holds the planning window, so the row tests something
  only against an older base. Nothing more done: the operator accepted it at the human gate, and the
  row `PLANNED-c1-timing` is what shows the C1 rows of that group can fail. The W99.4 prompt carries
  the lesson for new control rows.
- The `Save-Commit` added in the PATCH group matched what the verifier saw. Nothing to do.

## Also done in this phase

- Plan review round 1 returned 6 findings (iteration 1 of 3), all resolved in the plan before the
  gate: the patch taken with `git diff HEAD` before staging; the CONCLUDED continuation line kept
  free of the hook's `OVERDUE:` and `CHASE:` tokens; the new fields read through `Get-Prop`, with a
  row for a `project.json` an older keel stripped; the stored-bytes row in the `text=auto` repo too;
  the three other suites baselined; `grounding.md` written after the baselines.
- Two test fixes folded in: the PATCH group commits a removed `.gitattributes` before reading
  `status`, since `git check-attr` falls back to the index's copy; `PLANNED-c2-control-base` reports
  "not run" when the baseline wrapper already holds the planning window, instead of failing whenever
  the working tree differs from a HEAD that ships it.
- Friction: the plan iteration above, and one comment-only wrapper edit made while the suites were
  calling the wrapper live (no behaviour changed; the verifier re-ran the suites on the final tree).

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: unchanged

W99.4's prompt is written at `plan/prompts/W99.4-prompt.md` and registered.
