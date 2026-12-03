# W98.1 plan - the gate arms on a whole Read, and its suite is honest

Spec: `plan/workstreams/W98_the-repo-scripts-fixed.md` section 5, phase W98.1 (Decisions D1, D2, D3,
D8). Checks: W98.1-C1 to W98.1-C9, as written there. Inputs: grounding.md, investigation.md.

## Changes

### 1. `scripts/keel-plugins-gate.ps1` (CRLF, ASCII)

- Read `hook_event_name`: the event is `PostToolUse` only when the property is a `[string]` and
  equals `PostToolUse` case-sensitively (`-ceq`). Anything else - absent, another value, another
  case, an array - is the refusing path.
- **`PostToolUse` path** (before the existing "nothing to scan" early exit): arm only when
  `tool_name -ceq 'Read'`, `tool_response` and `tool_response.file` exist, `file.filePath` is a
  string matching `^([A-Za-z]:[\\/]|[\\/][\\/])` and `GetFullPath` of it equals the gate's own
  charter (`OrdinalIgnoreCase`), and `startLine`, `numLines`, `totalLines` are each `Int32` or
  `Int64` with `startLine -eq 1` and `numLines -eq totalLines` (investigation fact 2). The test sits
  in its own try/catch. Then `exit 0` always: a `PostToolUse` payload never refuses and never
  reaches the write scan.
- **Every other payload**: the write scan exactly as today (`$WriteIntoPlugins`, the file-path
  tools), refusal when no marker. No arming here at all.
- Remove `$CharterReadCommands` and its comment block, the shell arming branch (lines 245-263), the
  `PreToolUse` Read arming (232-243) and the `limit`/`offset` partial-read flag (now meaningless:
  `numLines`/`totalLines` decide), the `ORDER MATTERS` block (rewritten: one call can no longer arm
  and write, because arming and refusing happen in different events).
- Refusal here-string: replace lines 325-343 (the Read paragraph and the five-command paragraph)
  with: only a whole Read of that path arms it; the gate counts it when the Read's result comes back
  (the `PostToolUse` event) holding the whole file, so a Read with a limit or an offset, or one the
  harness refused, does not count; no shell command arms it, "not head, tail, sed, more, gc or a
  grep", and not a command that prints the whole file either, since a shell tool can hand the
  session less output than the command printed. None of the five commands is named.
- Header comment rewritten to describe what ships: two events, one script (D2); why `PostToolUse`
  (a refused Read reaches no `PostToolUse`, measured); why the shell route went (a shell tool's
  output reaches the session cut at a limit the gate cannot see); the write scan unchanged and its
  existing comments kept; fail-open on parse problems kept; the `PreToolUse` contract line extended
  with the `PostToolUse` one.
- Inline comments describing removed code are rewritten or removed with it (review round 1,
  finding 3): the `$ownCharter` comment ("for the shell arming branch ... If this fails, the shell
  branch cannot arm") and the `PreToolUse` Read-branch comment block ("Only the Read tool arms ...",
  the suffix-match and path-from-script-location reasoning, kept where still true, now above the
  `PostToolUse` test). The event field and its spelling are measured (investigation fact 1).

### 2. `.claude/settings.json` (LF)

- Gate's `PreToolUse` matcher becomes `Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell`.
- New `PostToolUse` key with one entry, matcher `Read`, running the same command line as the
  `PreToolUse` entry. Other entries untouched.

### 3. `scripts/check-suite-docs.ps1` section 8 (CRLF, ASCII)

- Collect the gate's matchers per event from `hooks.PreToolUse` and `hooks.PostToolUse` (same
  wiring test, `-match 'keel-plugins-gate\.ps1'`, same absent-matcher-means-all rule) through one
  helper used twice.
- Required: `PreToolUse` covers `Edit, Write, MultiEdit, NotebookEdit, Bash, PowerShell`;
  `PostToolUse` covers `Read`. Coverage decided as today (`-cmatch '^(?:<m>)$'`, `*`/blank match
  all, an unusable pattern reported once).
- Problems name the event and `keel-plugins-gate.ps1`: no wiring under an event; a matcher missing
  tools. One `Ran` line when both hold: `gate wiring: PreToolUse matcher '<m>' covers 6 tool(s);
  PostToolUse matcher 'Read' covers Read`.
- Header comment updated: the gate now has two halves in two events, and a half whose event is not
  wired is unreachable.
- **C3 mutation (ii) cannot discriminate as written** (review round 1, finding 1): removing `Read`
  from the matcher `Read` leaves `""`, which the host reads as match-all, so the gate is still
  invoked for Read and section 8 is right to report it covered. Section 8 keeps the host's rule. At
  implement, measure in a scratch copy: matcher `""` exits 0 (covered, by the host's rule), matcher
  `Edit` (Read replaced by another tool) exits non-zero naming the wiring. Then append a dated
  `SUPERSEDED` line beneath C3's declaration in spec section 5, citing both measurements and naming
  the replacement for (ii): `Read` replaced in the `PostToolUse` matcher by `Edit`. Shown to the
  operator at the human gate.

### 4. `scripts/test-plugins-gate.ps1` (CRLF, ASCII)

- `New-Case` gains `-Event` (default `PreToolUse`), `-OmitEvent`, `-ToolResponse` (hashtable or
  none). `Invoke-Case` sends `hook_event_name` unless omitted and `tool_response` when given; the
  following write (`-ThenWriteTo`) is sent as a `PreToolUse` Write.
- **S0187**: `$SuiteSession = "keel-gate-suite-$PID"`; sandboxes `keel-gate-suite-HEAD-$PID` and
  `keel-gate-suite-NAMED-$PID`.
- **S0175**: `Write-SetComparison` prints, when both name lists are empty, `  Failure sets are both
  EMPTY: neither gate failed a case, so this run cannot show that the two differ.` and returns; the
  IDENTICAL line only when the sets are equal and non-empty; DIFFER as today.
- Group 1 (shell no-arm rows) kept as `PreToolUse` rows; comment no longer speaks of a canonical
  set.
- Group 2 becomes **the shell route is gone**: each of the five former commands, `cwd` at the root,
  as a `PreToolUse` Bash row (`Get-Content` ones also via the PowerShell tool for the first), each
  `-ExpectArm $false -ThenWriteTo <plugins target> -ThenWriteExit 2`; plus one `PostToolUse` Bash
  `cat DESIGN-CHARTER.md` row with a `tool_response` holding `stdout`, must not arm.
- Group 3 becomes **the Read branch, from `PostToolUse`**. Helper builds a whole-read response for a
  path (`filePath`, `startLine 1`, `numLines 714`, `totalLines 714`, `content`). Rows:
  `post-read-full-ARMS-control` (arms, following write exits 0); `post-read-numlines-short` (5 of
  714); `post-read-startline-2` (2, 714, 714); `post-read-no-tool-response`;
  `post-read-no-file-key` (`tool_response` without `file`); `post-read-other-charter`;
  `post-read-old-charter`; `post-read-relative-path` (`filePath` and `file_path`
  `DESIGN-CHARTER.md`, `-RunFrom $RootPath`, S0186/D3); `post-read-drive-relative` (`C:` +
  `DESIGN-CHARTER.md` on the root's drive, `-RunFrom $RootPath`); `post-read-unresolvable`;
  `post-read-numbers-as-strings`; `post-edit-charter-no-arm` (tool `Edit` with a whole-read
  response); `pre-read-full-no-arm` (`PreToolUse` Read of the whole charter, following write exits
  2); `noevent-read-full-no-arm` (no `hook_event_name`); `post-event-lowercase-no-arm`
  (`posttooluse` with a whole-read response). Kept: `edit-charter-no-arm`, `write-charter-no-arm`.
  Removed: `read-full-ARMS-control`, `read-limit`, `read-offset`, `read-limit-and-offset`,
  `read-old-charter`, `read-other-repo`, `read-unresolvable-path` (their `PreToolUse` arming no
  longer exists; each has a `PostToolUse` counterpart above).
- New rows in group 5 (**the event that refuses**): `noevent-write-refused` (Edit into plugins/, no
  `hook_event_name`, no marker, exit 2); `otherevent-write-refused` (`Stop`); `lowercase-event-write-refused`
  (`posttooluse`); `post-write-never-refuses` (`PostToolUse` Edit into plugins/, exit 0) and
  `post-bash-write-never-refuses` (`PostToolUse` Bash `rm -rf plugins/keel-workflow`, exit 0).
- Group 4 kept (each must block, none arms); comment updated: no shell command arms now, so these
  rows hold the write scan on commands that also read the charter.
- Group 8: both rows kept unchanged; add `MESSAGE-refusal-names-no-shell-route`: stderr must not
  match any of the five commands.
- Group 9 shrinks to **where the session is does not matter**: `read-from-sibling-ARMS` (now a
  `PostToolUse` whole Read with `cwd` a sibling folder, following write exits 0),
  `write-scan-survives-bad-cwd`, `write-scan-survives-no-cwd`. Removed: the ten `cwd-sibling-*` /
  `cwd-root-*` rows, `cwd-repo-subfolder`, `cwd-prefix-sibling`, `cwd-blank`, `cwd-relative`,
  `cwd-unresolvable`, `cwd-omitted`, `cwd-drive-relative`, `cwd-array`, `cwd-forward-slashes`,
  `cwd-trailing-backslash`, `cwd-other-case` (all test the removed shell `cwd` rule).
- The `Invoke-ComparisonRun` comment that names `read-full-ARMS-control` (review round 1, finding
  3) names `post-read-full-ARMS-control` instead; every other comment naming a removed row or the
  shell route is found with `grep -n -i -E 'canonical|CharterRead|cwd-|read-full|shell' ` over the
  suite after the edit and made true.
- Header: usage unchanged; describe the two events and the new groups; the summary line
  `test-plugins-gate: <n> case(s), working tree <n> failure(s).` and the `HEAD`/`named gate` lines
  unchanged.

### 5. `CLAUDE.md` (LF), section "Before you change a plugin"

- First bullet: "A repo-local gate (`.claude/settings.json` runs `scripts/keel-plugins-gate.ps1`)
  refuses the change until you have."
- Second bullet replaced: read it whole with the Read tool; the gate counts the Read once the whole
  file came back, so a read with a limit or an offset does not count, a Read the harness refused
  does not count, and no shell command counts.
- Drop the third bullet (refused Read) and the fourth (shell route). The write-verb bullet and the
  quoted-write bullet stay.

### Not changed

No file under `plugins/`; `DESIGN-CHARTER.md`, `README.md`, `CONTRIBUTING.md` (their sentences stay
true: the refusal remains a `PreToolUse` gate). No generated inventory moves.

## Line endings

After every write: `.ps1` files CRLF pair count equals LF count, no lone CR; `settings.json` and
`CLAUDE.md` zero CR. Repair per the repo rules before the patch is taken.

## Order

Gate, settings, section 8, suite, `CLAUDE.md`; then run the suite plain and `-AgainstHead`,
`check-suite-docs.ps1` (no switch) and `-CommitGate` with the five paths staged, then unstage;
take `changes-keel.patch` with `git diff HEAD`.

## Checks

W98.1-C1 to W98.1-C9, verbatim in the spec section 5. C8's commit half and C9 are `post-enact`.

## Enact

Commit the five paths and the phase's progress files; push `main` (Reversible: partial,
Observable: yes). Then (review round 1, finding 2): `git ls-remote origin refs/heads/main` equals
the commit; `gh run list --workflow suites.yml --commit <sha>` gives the run id; wait for it in the
background (`gh run watch <id> --exit-status`, the suites take about an hour); then `gh run view <id>`
for its conclusion and `gh run view <id> --log` searched for the `gate suite:` ran line (or the
suite's own `test-plugins-gate:` summary) with `0 failure(s)`. If the run has not concluded when the
session must end, C9 is recorded `still INCONCLUSIVE` with the run id, not passed.

## Review round 1

A fresh reviewer returned 4 findings (`dispatch-close` printed nothing: no path written while it
was out). Each is resolved above: finding 1 (C3 mutation (ii) reads as match-all) under section 3's
new bullet, by a `SUPERSEDED` line after measurement; finding 2 (enact did not wait for the run or
read its log) under Enact; finding 3 (comments describing removed code) under sections 1 and 4;
finding 4 (`hook_event_name` measured but cited nowhere) by investigation fact 1, re-taken from the
W98.0 probe log.

## Amendment 2026-12-03, after verify round 3 (decided by the operator)

Verify round 3 found that NotebookEdit writes into `plugins/` were never scanned: the tool sends
`tool_input.notebook_path`, and the gate read only `file_path` and `command` (the gate at `12c2368`
behaved the same). The plan's section 1 had kept the write scan unchanged. Put to the operator as
option A of three, their reply: "A, lift the cap by one round and fix it". So this phase also:

- reads `notebook_path` as a file-path tool's target when `file_path` is absent, in
  `scripts/keel-plugins-gate.ps1`, and says so in the header;
- replaces the suite row `notebookedit-in-plugins` (which sent `file_path`, a shape the real tool
  never sends) with the real shape, and adds `notebookedit-outside-plugins` as its location
  control;
- narrows `CLAUDE.md`'s write-scan bullet to the commands the gate lists, naming `mkdir`, `dd` and
  the `ni` and `sc` aliases as not caught, and adds `dd` to the gate's known-gaps comment.

The cap was lifted by one round on those words (`lift-cap`), so round 4 is the last.

## Amendment 2026-12-03, after verify round 4 (decided by the operator)

Verify round 4 found the narrowed `CLAUDE.md` write-scan bullet still overclaimed: `sed -ibak`,
`sed -Ei`, `sed --in-place`, a flagless `sudo patch` and `git -C . checkout` into `plugins/` pass
the scan, on the committed gate as on this one. Put to the operator as option A of three, their
reply: "A, lift the cap by one more round". So the prose stops describing the scan's coverage
precisely: `CLAUDE.md`'s first bullet says the gate refuses the plugin changes it recognises and
does not recognise every write; its write-scan bullet says the scan is a pattern match that refuses
many writes, lets some through, and refuses some commands that write nothing; the gate header says
the same and that its known-gaps list is not complete; the known-gaps comment lists the five. The
five holes are filed as signal S0205 on this machine, not pushed, for a later phase. Round 5 is the
last.
