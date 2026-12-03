# Delivery record - W98.1 (the gate arms on a whole Read, and its suite is honest)

**Delivered:** 2026-12-03 · **Commit:** `7c8151e` on `main`, pushed (`git ls-remote origin
refs/heads/main` = `7c8151ed2a00e5d2140601c43d2323d887a9fdc2`)

## What changed

- `scripts/keel-plugins-gate.ps1`: arms only under `PostToolUse`, on a Read whose `tool_response.file`
  is a rooted path to the gate's own charter with `startLine` 1 and `numLines` equal to `totalLines`
  (integers), judged from the result alone; the five-command shell route and the `PreToolUse` Read
  arming are gone; every payload not exactly `PostToolUse` is scanned and refused without a marker;
  a `PostToolUse` payload never refuses; `tool_input.notebook_path` is read when `file_path` is
  absent (operator amendment after verify round 3). Header and refusal message rewritten; the write
  scan is described as a pattern match that misses some writes (operator amendment after round 4).
- `.claude/settings.json`: gate under `PostToolUse` on `Read`; `Read` dropped from its `PreToolUse`
  matcher.
- `scripts/check-suite-docs.ps1` section 8: requires both wirings, per event.
- `scripts/test-plugins-gate.ps1`: 168 cases; `hook_event_name` on every payload; `PostToolUse` Read
  rows; the five former commands as must-not-arm rows; per-process session and sandboxes (S0187);
  a distinct line for two empty failure sets (S0175); the relative-path row run from the gate's root
  (S0186); NotebookEdit rows in the real payload shape.
- `CLAUDE.md` "Before you change a plugin": a Read counts once the whole file came back; the write
  scan is a pattern match that refuses many writes and lets some through.
- Records: a dated SUPERSEDED line under W98.1-C3 in the spec (mutation (ii) could not fail; see
  `c3-measurement.md`), `reference/INDEX.md` rebuilt.

## Evidence per declared repo

- **keel:** `progress/phases/W98.1/artifacts/changes-keel.patch` (the five product files as verified
  in round 5), commit `7c8151e`.

## Verify

Five rounds (cap 3, lifted twice on the operator's words). Rounds 1-4 each failed W98.1-C7 only, on a
line describing the gate (reports `verify-report-round1.md` to `-round4.md`); round 5
(`verify-report.md`) failed nothing: C1-C7 PASS, C8 and C9 INCONCLUSIVE by their `post-enact`
declaration. After round 5, the five reports' user-folder paths were rewritten as `%USERPROFILE%`
so the commit gate's private-name and user-path sections would pass; that is the only change after
the verdict, and it touched no deliverable (the wrapper's verify-binding warning at the enact gate
names exactly those five report files).

## Post-enact checks

- **W98.1-C8, commit half:** PASS. `git show --name-only --format= 7c8151e`: 42 paths; `grep -c
  '^plugins/'` 0, `grep -c '^DESIGN-CHARTER.md$'` 0, and all five product paths listed
  (`.claude/settings.json`, `CLAUDE.md`, `scripts/check-suite-docs.ps1`,
  `scripts/keel-plugins-gate.ps1`, `scripts/test-plugins-gate.ps1`). Control: the same count on
  `79f8f24`, a commit known to change plugin files, prints 2. The pre-commit hook ran
  `check-suite-docs.ps1 -CommitGate` on this commit and passed (after the user-path rewrite above).
- **W98.1-C9:** PASS. `git ls-remote origin refs/heads/main` =
  `7c8151ed2a00e5d2140601c43d2323d887a9fdc2`, the pushed commit. `gh run list --workflow suites.yml
  --commit 7c8151ed...` listed run `47218125883`; `gh run watch 47218125883 --exit-status` exited 0;
  `gh run view 47218125883 --json status,conclusion,headSha,jobs`: `completed`, `success`, head
  `7c8151ed...`, job `suites` `success`. Its log (`gh run view 47218125883 --log`) holds the ran line
  `gate suite: 168 case(s), 0 failure(s) (scripts/test-plugins-gate.ps1)`.

## Items the verify reports noted as deciding nothing

From round 5's "Anything else I noticed", each answered:

1. The header says a Read "refused for want of permission" reaches `PreToolUse`; a Read blocked by
   a `permissions.deny` rule reaches no hook event at all. Not changed (any edit after round 5
   needed another round past the cap); the gate does not arm on either. Left for a later phase.
2. The known-gaps list names a flagless `sudo patch` but not `env patch` or `xargs patch`. Not
   changed here; signal S0205's text covers "a flagless patch after a leading word such as sudo or
   env", and the list says it is not complete.
3. `CONTRIBUTING.md` line 24 says, unqualified, that the gate "blocks `plugins/**` edits". Outside
   this phase's patch; left for the S0205 repair, which touches the same claim.
4. The refusal message says command substitution loses "one byte", the trailing newline; it strips
   every trailing newline. Unchanged from HEAD; left for a later phase.

Round 4 also noted that a NotebookEdit payload carrying both `file_path` (outside `plugins/`) and
`notebook_path` (inside) exits 0; the harness rejected that shape live (`InputValidationError`), so it
cannot occur. No action.

## Signals filed

- **S0205** (local, not pushed): five older write-scan holes (`sed -ibak`, `sed -Ei`, `sed --in-place`,
  a flagless patch after a leading word, `git -C <dir> checkout`), each letting a write into
  `plugins/` through with no charter read, on the committed gate as on this one.

Docs impact: none

Remaining phases: unchanged
