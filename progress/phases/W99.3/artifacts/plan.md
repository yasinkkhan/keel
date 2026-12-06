# W99.3 - plan

Spec: `plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md`, section 5, phase
W99.3; decisions D10, D11, D9. Grounding and investigation in this folder. No version bump (D9):
`keel-workflow` 0.91.0 and the marketplace 0.99.0 are already in, so this phase adds lines under the
existing `## marketplace 0.99.0` entry.

Plan review round 1 returned 6 findings (an empty patch taken after staging; the continuation
line's wording against the session-start hook; a project file an older keel stripped; the CRLF row
in the `* text=auto` repo; baselines of the three other suites; grounding not yet written); each is
resolved below where it is marked "finding <n>". Nothing in it reached the operator's classes.

## Changes

1. **`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`**
   - **param block.** A new `[switch]$Reopen`, for `conclude-project`. The name was searched for
     without regard to case over the wrapper and occurs nowhere (investigation, section 1).
   - **New verb `conclude-project` (D10, S0194).** Placed after `set-goal-status`'s neighbour,
     beside the project verbs. `-Detail` is required: empty or absent fails 95 before any read for
     write, so nothing is written. Then `Read-State -ForWrite`, set the project's `status` to
     `concluded` (or `active` with `-Reopen`), `statusReason` to `-Detail` and `statusSetAt` to
     `(Now)` - the names a goal's status uses - and `Write-State`. Concluding a concluded project
     again, or reopening an active one, is allowed and replaces the reason and the time; the line
     printed says what it was before. No other verb reads the field to refuse (D10). Exit 0.
   - **Shared progress form (`New-SpForm`, kind `project`).** `statusReason` and `statusSetAt` are
     written into `progress/project.json` only when the state holds a value for them, so a project
     never concluded writes the bytes it wrote before (the same rule as a goal's `revisions`). The
     stamp is given its offset by `ConvertTo-SpValue`, as every stamp in a progress file is.
   - **Shared progress read (`Read-SharedState`).** The object it returns gains `statusReason` and
     `statusSetAt` only when `project.json` holds them, so a project never concluded reads as
     before (its `status -Json` gains no key).
   - **`status`.** After the first line (`<project> - <title>`): when the state's `status` is
     `concluded`, print `CONCLUDED <yyyy-MM-dd of statusSetAt>: <statusReason>` and one continuation
     line, `Nothing is named next, and no overdue phase or due review is reported, while it is
     concluded. Reopen it with: conclude-project -Reopen -Detail '<why>'`. That wording holds none
     of the tokens `scripts/keel-session-start.ps1` forwards on (its case-sensitive `-cmatch` line:
     `WARNING`, `STOP:`, `OVERDUE:`, `CHASE:`, `open signal`, `have NOT reached`, `COULD NOT REACH`,
     `is NOT on the remote`), so the hook forwards neither line today (marking them is W99.4's,
     per the spec's run-order note); the verifier re-measures the wording against that line (plan
     review round 1, finding 2). `statusReason` and `statusSetAt` are read with `Get-Prop`, so a
     `project.json` an older keel rewrote, holding `status: concluded` and neither field (the
     spec's accepted Risk), prints `CONCLUDED ?: (no reason recorded)` under strict mode rather
     than throwing (finding 3); a suite row covers it. While concluded: the whole `next:` chain prints nothing (an empty first branch
     ahead of it, so the walk and its warnings still run), and so its `brief:`, `questions:` and
     `friction:` lines; the `others:` and `unowned:` lines are not printed; `OVERDUE:` and `CHASE:`
     are not printed. Everything else prints as before. The comment above the first line, "No
     [active] bracket closes this line ... the field has one possible value", is rewritten to say
     the field is `active` unless `conclude-project` set `concluded`, which prints its own line.
   - **`status`, a project that shares its progress (D11, S0199).** A new function,
     `Get-SpPatchRuleLines`, runs `git -C <root> check-attr text -- progress/phases/W1.1/artifacts/changes-repo.patch`
     (a probe path: `check-attr` reads attributes for a path that need not exist, so one call
     answers for every patch the layout writes there) and returns one line when the value read is
     anything but `unset`: `git would store this project's committed patches as text: 'git
     check-attr text' reads '<value>' for <probe>, so where core.autocrlf is on a patch is
     committed with its carriage returns stripped. Add this line to the .gitattributes in the
     project's top folder: progress/**/*.patch -text`. Nothing when git is not found, the call
     fails or the output does not parse (status fails open, as its remote reading does). Printed
     as `WARNING:` in the shared block beside the dropped-field warnings. The rule text is one
     constant, `$SpPatchRule = 'progress/**/*.patch -text'`, used here and by `share-progress`.
   - **`share-progress` (D11).** After the progress files and artifacts are written and before
     `keel.json` is changed: read `<root>/.gitattributes` if it exists (its bytes kept for a
     rollback); if no line of it, trimmed, equals the rule, write it back with the rule appended -
     a newline first when the file does not end in one, in the file's own line ending (CRLF when
     it holds one, else LF), UTF-8 with no byte-order mark added - or create it holding the rule
     and an LF. The `finally` that removes `progress/` on a failure also puts `.gitattributes` back
     (its old bytes, or deletes it if it did not exist). The closing lines say which happened
     (`.gitattributes now holds ...` or `already held ...`) and the review line names
     `.gitattributes` beside `progress/` and `keel.json`. The refusals above it are unchanged and
     still come before any write.
   - **`list`.** A project kept on this machine is marked `   [concluded]` at the end of its row
     when its state's `status` is `concluded`. A project that shares its progress is marked the
     same way from `<root>/progress/project.json` (read with `Read-Json`, in a `try`; no mark when
     it cannot be read), since the row's state today is the frozen `state.json.shared-*` snapshot,
     which never sees a later conclusion (investigation, section 3). The comment "NO project-level
     'status' column here ... The field is written once - the literal 'active' in init-project -
     and by no other verb" is rewritten: the field is written by `init-project` and
     `conclude-project`, and a concluded project carries a marker rather than a column, so an
     active row stays as it was. The first token of a row is still the project name.
   - **Verb list and help.** `conclude-project` joins the `Project:` line; two help lines say what
     it does and that it refuses nothing else; the `share-progress` help lines say it writes the
     patch rule into `.gitattributes` and `status` warns where git would treat a progress patch as
     text.

2. **`scripts/test-shared-progress.ps1`**
   - Header: two new groups described, END and PATCH.
   - `$KindFields` layout check: kind `project` may carry `statusReason` and `statusSetAt`, the
     second a stamp with an offset.
   - **Group END (W99.3-C1, C2):** a per-machine project and a shared one (with a second person
     joined from a second home, owning one phase), each holding a pending phase due `2020-01-01`
     and a phase waiting with review date `2020-01-02`. Rows: `conclude-project -Detail` exits 0
     and `state.json` / `progress/project.json` read `concluded` with the reason and a stamp (the
     shared one with an offset); with no `-Detail` it exits 95 and the write snapshot (state.json
     SHA, progress tree hash, git status) is unchanged; `status` prints `CONCLUDED <date>: <reason>`
     as its second line, no `next:`, `others:`, `OVERDUE:` or `CHASE:` line; `list` marks both
     concluded rows and not an active third project's row; `-Reopen -Detail` sets `active` and
     then `status` prints `next:`, `others:`, `OVERDUE:` and `CHASE:` again, with no `CONCLUDED`
     line, and `list` drops both marks; the concluded shared project's progress files pass the
     layout check. One more row: the shared project concluded again, then `progress/project.json`
     rewritten by the suite to drop `statusReason` and `statusSetAt` (as an older keel's form
     does): `status` exits 0 and prints `CONCLUDED ?: (no reason recorded)` second, with no
     `next:` line. The status rows assert line starts (`^KEEL:   next:`, `^KEEL:   OVERDUE:`,
     `^KEEL:   CHASE:`, `^KEEL:   others:`), never an unanchored token, and a separate row
     asserts that no line of a concluded project's `status` matches the session-start hook's
     `-cmatch` pattern, read from `scripts/keel-session-start.ps1` at run time.
   - **Group PATCH (W99.3-C3, C4):** `share-progress` in a repo with no `.gitattributes` leaves one
     holding exactly the rule line; in one holding `* text=auto` (committed) it keeps that line
     first and adds the rule; with `core.autocrlf true` set in both repos, a CRLF patch of 3
     lines committed under `progress/phases/W1.1/artifacts/` stores 3 CR LF pairs in each (the
     `* text=auto` repo is the case the spec measured as storing 0, finding 4), and two control
     repos with `core.autocrlf true`, one with no `.gitattributes` and one with `* text=auto` only,
     store 0 (so the instrument can fail here). `status` in a shared project: with `.gitattributes` removed and committed, and with it
     holding `* text=auto` only, prints a `WARNING:` naming `progress/**/*.patch -text`; with the
     rule, and with `*.patch -text` only (this repo's form), prints none.

3. **`scripts/test-ordered-plan.ps1`**
   - Header: group END described.
   - **Group END (W99.3-C2 in an ordered project):** a fresh per-machine fixture, ordered by its
     first workstream, with a phase due `2020-01-01` and a phase waiting with review `2020-01-02`;
     concluded, `status` prints `CONCLUDED` as its second line and no `next:`, `OVERDUE:` or
     `CHASE:`; reopened, all three print again. A second fixture whose walk names a derived item
     (`plan W1`, an express workstream with no phases): concluded, no `next:` line; reopened,
     `next: plan W1`.

4. **`CHANGELOG.md`**: under `## marketplace 0.99.0`, the bold lead gains the two changes, and
   bullets for `conclude-project`, `status`, `list`, `share-progress`, the patch-rule warning and
   the two suites' groups, with known limits (an older keel rewriting `project.json` drops
   `statusReason` and `statusSetAt`; a project already sharing its progress is warned, not
   rewritten; the probe path stands for every patch under `progress/phases/`).

5. **Inventories**: `README.md` and `ARCHITECTURE.html` regenerated with `scripts/gen-suite-docs.ps1
   -Write` only if it reports drift; the generator names no verb (investigation, section 4).

6. **Phase artifacts**: this folder's `grounding.md`, `investigation.md`, `plan.md`,
   `changes-keel.patch`, `verify-report.md`, `enact-record.md`, `delivery-record.md`.

## Order of work

1. Baseline runs on the unedited wrapper, all five suites that call `share-progress`
   (`test-shared-progress.ps1` and `test-ordered-plan.ps1`, started at grounding; `test-items.ps1`,
   `test-dispatch-check.ps1` and `test-concurrent-writes.ps1`, started after plan review round 1,
   finding 5), each finished and its summary line recorded in `grounding.md` before the first
   wrapper edit. The two counts W99.3-C6 compares against are those (finding 6).
2. Wrapper edits; then the two suites' new rows; then all five suites again, since a new `WARNING:`
   line in shared status or a new `.gitattributes` could move a row; a failure is compared with
   that suite's baseline.
3. `CHANGELOG.md`; `gen-suite-docs.ps1` drift check.
4. Patch taken with `git diff HEAD -- <the phase's product files>` into `changes-keel.patch`,
   before anything is staged (finding 1).
5. `check-suite-docs.ps1 -CommitGate` with the phase's files staged, after the patch is taken.

## Checks

W99.3-C1 to C7 as the spec's section 5 states them; C7 is `post-enact`.

## Risks and what is not done

- An older keel rewriting `progress/project.json` drops `statusReason` and `statusSetAt` with no
  warning (spec Risk, accepted; out of scope).
- A project already sharing its progress is not rewritten; `status` warns (D11).
- No verb refuses in a concluded project (D10).
- The rollback of `.gitattributes` on a failed export is not exercised by a suite row: a failure
  inside the export's `try` is not reachable from a fixture without a fault injection the suite
  does not have. Stated in the delivery record.
