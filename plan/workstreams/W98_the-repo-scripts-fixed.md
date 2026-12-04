# W98 - The repo scripts fixed: test suites, validator and plugins gate

**Status: DELIVERED 2026-12-04 - closed out; every phase delivered.** · **Created:** 2026-12-03 · **Last updated:** 2026-12-04

**Parent:** project root
**Goals:** G2, G3
**Repos:** keel (the product: this repo's own top folder)
**Source:** the triage `record/W97/W97.1-triage.md`, section "Workstreams to register" (nine signals
confirmed for W98: S0175, S0184, S0185, S0186, S0187, S0188, S0189, S0195, S0200); planned at W98.0
**Related:** W96 - its close left the `actions/checkout@v4` follow-up for the next phase that
touches `.github/workflows/suites.yml` (D7). W99 - changes `scripts/keel-session-start.ps1` for
S0178, so S0189's repair stays out of that script (D4). W100 - the skill-text rules for checks and
controls; W98 changes no skill.

<!-- keel:phases W98.1,W98.2,W98.3 run=W98.1,W98.2,W98.3 -->

This spec is written for the public repo: it names no user folder, no machine and no other project
on this machine. A path under the user folder is written from `~`.

---

## 1. The finding

Nine defects in keel's own repo scripts, each confirmed against the code on 2026-12-03 by the
triage and re-measured here. Two are in the plugins gate, the repo-local hook that lets a session
change `plugins/` only after reading `DESIGN-CHARTER.md` in full: it counts a Read the harness
refused (S0185), and a shell read that shows the session only part of the charter (S0184). Three
are in the gate's suite (S0175, S0186, S0187), two in the outward-guard and signal suites (S0188,
S0189), and two in the validator's commit gate (S0195, S0200).

**Measured 2026-12-03, at 12c2368:**

- `git diff --quiet 2088336 HEAD -- plugins scripts .claude/settings.json CLAUDE.md
  DESIGN-CHARTER.md CONTRIBUTING.md CHANGELOG.md .gitattributes .githooks .github` exits 0, so the
  product is as the triage measured it at `2088336`; control: the same diff over `.claude/rules
  plan` exits 1.
- `keel-state.ps1 status`: exit 0, `next: W98.0 [plan]`; `order` prints #1 W98, #2 W99, #3 W94, #4
  W95 (waits on W94), #5 W100; `tree`: W98 at the project root claiming G2 and G3, no needs.
- **S0185, S0184 - a live hook probe.** A scratch folder with a `PreToolUse` and a `PostToolUse`
  hook on `Read|Bash` that log each payload, run with `claude -p ... --model haiku` (Claude Code
  2.1.331). Read of a 46947-byte copy of the charter: `PreToolUse` fired, then `PostToolUse` with
  `tool_response.file` holding the keys `content`, `filePath`, `numLines`, `startLine` and
  `totalLines`: `filePath` the absolute path read, `startLine` 1, `numLines` 714, `totalLines` 714,
  `content` 46947 characters (`grep -o '"filePath":"[^"]*"' payloads-run1.log | wc -l`: 3, one per
  `PostToolUse` Read).
  Read with `limit` 5: `PostToolUse` `numLines` 5, `totalLines` 714. Read of a 563364-byte file:
  "exceeds maximum allowed size (256KB)", `PreToolUse` fired and `PostToolUse` did not. Bash `cat`
  of the copy: the session saw "Output was too large (45.8KB) ... saved to a tool-results file";
  `PostToolUse` `stdout` was 30000 characters with `persistedOutputPath` set. A second run with no
  tool allowance, Read of a file outside the session's folder: "a permission error ... the file was
  not read", and the log held one `PreToolUse` Read line and no `PostToolUse`.
- **S0185** `.claude/settings.json` (read in full) registers `scripts/keel-plugins-gate.ps1` under
  `PreToolUse` only, matcher `Read|Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell`;
  `scripts/keel-plugins-gate.ps1` lines 350-353 write the marker in that call
  (`if ($readsCharter) { ... Set-Content -LiteralPath $marker ...`). With the probe above, a refused
  Read arms the gate today.
- **S0184** `scripts/keel-plugins-gate.ps1` `$CharterReadCommands` (lines 102-108) holds five exact
  commands, armed at line 246 where the payload's `cwd` resolves to the gate's root; `wc -c -l
  DESIGN-CHARTER.md`: 713 lines, 46947 bytes; the probe's Bash row shows a shell read stops at 30000
  characters.
- **S0175** `scripts/test-plugins-gate.ps1` `Write-SetComparison` (lines 855-867) prints IDENTICAL
  when both set differences are empty. Lifted out by its AST and called: both lists empty printed
  `  Failure sets are IDENTICAL: location changed no verdict.`, the same line as both `{a}`; `{a}`
  against `{b}` printed `FAILURE SETS DIFFER`.
- **S0186** the same file: row `cwd-relative` (`d = '.'`, lines 703-713) has no `-RunFrom`, and
  `Invoke-Case` line 183 runs the gate in the suite's own location unless one is given;
  `cwd-drive-relative` (lines 721-722) passes `-RunFrom $RootPath`.
- **S0187** the same file, lines 80-82: every run uses session `keel-gate-suite` and one marker
  file under `~/.keel/markers`. Two runs started at once: `test-plugins-gate: 176 case(s), working
  tree 6 failure(s).` exit 1, and `... 3 failure(s).` exit 1; the suite alone just before: `176
  case(s), working tree 0 failure(s).`, exit 0, 1m09s.
- **S0188** `grep -n UNCONTROLLED scripts/test-outward-guard.ps1`: comments 448, 492, 678 and rows
  451 (G1), 493 (G2), 679 (G7), 748 (G9); `grep -o UNCONTROLLED ... | wc -l`: 7. Header lines
  65-72: `ProgramFiles` set in the parent does not reach the child the wrapper runs in. A probe
  whose child process blinds `ProgramFiles`, `ProgramFiles(x86)`, `LOCALAPPDATA` and `PATH` inside
  itself and then runs `& <wrapper> signals-push -Id S0001` against a scratch home: exit 90,
  "KEEL-STATE: GitHub CLI not found. ..."; the same unblinded: exit 0, "KEEL: PREVIEW ONLY. ...".
  That probe ran the preview, which the guard does not cover. On the guarded paths the wrapper
  resolves `gh` before it asks the guard (among the lines `grep -n 'Resolve-Gh\|= Test-OutwardBlocked'`
  prints over the wrapper: `signals-push` 8464 then 8598, `adopt-signal` 8800 then 8808, the attach form 8953 then
  8976, `signals-relink` 9039 then 9063), and its comment at line 4703 says the guard runs "AFTER
  Resolve-Gh and Get-SignalsDestination have both succeeded". So on a guarded path a missing CLI
  refuses before the guard is reached, and the guard's message is the only text the four rows can
  meet. What the rows lack is a control showing their match (`$OgGhMissing = 'GitHub CLI not
  found'`, line 140) fires on the text the wrapper really prints.
- **S0189** `scripts/keel-session-start.ps1` lines 21-28 set `core.hooksPath` to `.githooks`
  whenever it is anything else. A scratch repo with a copy of the script and `core.hooksPath` =
  `other-hooks`: running it printed `keel: re-pointed core.hooksPath at .githooks`, and the value
  read `.githooks` after. `grep -l keel-session-start scripts/*.ps1` lists the script itself,
  `test-signal-judgement.ps1` (`Invoke-Hook`, line 305) and `test-ordered-plan.ps1` (`$utHook`,
  lines 113-115, the working tree's own hook; its `Invoke-Hook` line 1277 filters the re-pointed
  line out). `grep -n -i hookspath scripts/test-*.ps1`: two lines, a comment and that filter;
  neither suite saves or restores the value.
- **S0195** `scripts/check-suite-docs.ps1` section 7, staged limb (lines 1059-1080): any staged
  `plugins/*` path requires `CHANGELOG.md`, the plugin's `plugin.json` and
  `.claude-plugin/marketplace.json` staged (lines 1066, 1073, 1076). It reads no tag: `sed -n
  1059,1080p scripts/check-suite-docs.ps1 | grep -n -i -w -E 'tag|tags|describe'` prints nothing
  (exit 1); control, `grep -c -i -w -E 'tag|tags|describe' scripts/keel-release.ps1`: 20.
  `CONTRIBUTING.md` lines 38-39 ("the working tree is exactly one increment above it") and line 56
  ("Fold, don't stack. Compute the bump against the last committed version"); flattened, `grep -o
  -i 'last committed version' | wc -l`: 2. `git tag --list 'v*'`: 21 tags; `git describe --tags
  --abbrev=0 --match 'v*' HEAD`: `v0.98.0`; marketplace version `0.98.0`; `git ls-remote --tags
  origin 'v0.98*'`: `refs/tags/v0.98.0`.
- **S0200** the same file, section 13 (lines 1583-1687) lists files with `Get-StagedFiles` (line
  68, `git diff --cached --name-only`) at the commit gate and `git ls-files` (line 1629) elsewhere,
  and resolves pins with `Get-EolPinSet` (line 106, `git check-attr eol`), none with `-c
  core.quotePath=false`: `grep -n -i quotepath scripts/check-suite-docs.ps1` prints lines 153 (a
  comment) and 171 only, both in `Invoke-GitText` (line 162), which passes it and sets UTF-8
  decoding and is used by sections 16, 18 and 25 (lines 393, 584, 744). `Get-StagedFiles` is also section 7's list (line 1061), whose
  `-like 'plugins/*'` cannot match a quoted name. Re-taken in a scratch repo holding
  `.gitattributes` (`*.md text eol=lf`), `cafe.md` and `café.md`: `git ls-files` printed
  `"caf\303\251.md"`; `git check-attr eol` given that line printed `"\"caf\\303\\251.md\"": eol:
  unspecified`; `git -c core.quotePath=false ls-files` printed `café.md`, and `check-attr` with the
  same option on it printed `café.md: eol: lf`.
- **Suites**: twelve `scripts/test-*.ps1` (`ls scripts`); sections 16, 18 and 25 each run alone
  under a section-only switch, `-PrivateNamesOnly`, `-HistoryOnly`, `-UserPathsOnly`
  (`check-suite-docs.ps1` lines 16-20 and 862-875, their functions defined ahead of section 1), which
  a suite passes to a copy of the validator in a scratch repo (`grep -l -- "-PrivateNamesOnly\|-HistoryOnly\|-UserPathsOnly"
  scripts/test-*.ps1` lists `test-history-ids.ps1`, `test-private-names.ps1` and
  `test-signal-judgement.ps1`). Sections 7 and 13 run inline after section 1 (`grep -n "^# ---
  [0-9]"`: 1059, 1583) and have no such switch. No suite names either: `grep -n -i -E "section
  (7|13)\b" scripts/test-*.ps1` prints nothing (exit 1); control, the same with `(16|18)`, prints 15
  lines: `test-history-ids.ps1` 2 and 50, `test-private-names.ps1` 3 and 382, and
  `test-signal-judgement.ps1` 35, 1287, 1572, 1573, 1736, 1890, 2076, 2090, 2091, 2092 and 2995.
- **The suite count in prose**: `git grep -n -i -w twelve -- . ':!CHANGELOG.md' ':!progress'
  ':!plan' ':!record' ':!reference'` prints 21 lines. Sixteen count the suites: `.githooks/pre-push`
  2; `.github/workflows/suites.yml` 1; `CONTRIBUTING.md` 33, 101, 102, 109;
  `scripts/check-suite-docs.ps1` 13, 14, 2326, 2330, 2335, 2360, 2423, 2426;
  `scripts/keel-release.ps1` 21, 154. Five do not: `CHARTER.md` 82 (row C5, a dated decision),
  `keel-orchestrator/SKILL.md` 304 and `keel-plan-epic/SKILL.md` 27 (twelve-phase workstreams),
  `scripts/test-rule-hooks.ps1` 3 ("twelve rules"), `scripts/test-shared-progress.ps1` 1785 (a
  `$wsTwelve` variable).
- **The W96 follow-up**: `.github/workflows/suites.yml` line 35 `- uses: actions/checkout@v4`; `gh
  api repos/actions/checkout/releases/latest`: `v7.0.1`, 2026-07-20; the last green run (47143312997,
  `a387d0d`) carries "warning: Node.js 20 is deprecated. ... actions/checkout@v4".
- **Docs that name the gate**: `DESIGN-CHARTER.md` line 5 and `README.md` line 200 ("a repo-local
  `PreToolUse` gate"), `CONTRIBUTING.md` line 24, `CLAUDE.md` lines 19-35 (the Read route, the
  refused-Read limit, the five-command shell route); flattened `CLAUDE.md`, `grep -o ... | wc -l`:
  `came back refused` 1, `A shell read of the charter` 1. `check-suite-docs.ps1` section 8 requires
  a `PreToolUse` hook wired to the gate whose matcher names every tool it handles (lines 1188-1305).

**Not read:**

- Whether a harness other than Claude Code has a Read tool: the operator's option A (D1) was put to
  them with that marked unmeasured.
- The full bodies of `test-outward-guard.ps1`, `test-signal-judgement.ps1` and
  `test-ordered-plan.ps1` beyond the regions above: their fixtures are W98.2's subject.
- Whether `actions/checkout@v7` changes a default the suites rely on: W98.3's GitHub run answers it.
- The signal suite's run time: not measured; W98.2's checks run it in the background.

## 2. Scope decision - what this workstream does not repair

- **No file under `plugins/` changes** (D8), so no release, no version bump and no CHANGELOG entry.
  A repair found to need plugin code stops its phase for a re-plan.
- **`DESIGN-CHARTER.md` is not edited.** Its line 5, "A repo-local `PreToolUse` gate requires a
  marker proving it was read this session", stays true: the refusal stays in `PreToolUse`; only the
  arming moves.
- **`scripts/keel-session-start.ps1` is not edited** (D4); W99 owns its next change.
- **The other suites' isolation** beyond the two that run the session-start hook.
- **The wrapper resolves `gh` before it asks the outward guard** (section 1). Making the four absence
  rows meet the missing-CLI text on a guarded path would mean reordering plugin code (D8); W98.2
  gives them the control S0188 asks for instead.
- **`CHARTER.md` row C5** keeps "the twelve suites": a dated decision row, not a description of the
  tree.
- **Unverified, stated:** whether every harness has a Read tool (D1).

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-03 | The plugins gate arms only on a Read whose result carried the whole charter, read from the `PostToolUse` event (`tool_response.file`: the gate's own charter, `startLine` 1, `numLines` equal to `totalLines`). The five-command shell route is removed. The refusal stays in `PreToolUse`. | **Decided by the operator**, 2026-12-03, approving option A of the question put to them at W98.0's investigate gate ("A, proceed with recommendation"): "Only a whole Read counts (recommended). The shell route goes away. ... `CLAUDE.md` and the check's refusal message change to match." Rejected: B, keep the shell route and document it (leaves S0184 open); C, a shell route counted only when the whole output arrived (never arms at a 30000-character limit). The earlier design's reason for the shell route ("A gate that only recognises one way of reading is measuring which tool you used") was quoted in the question. |
| **D2** | 2026-12-03 | One script keeps both halves: `keel-plugins-gate.ps1` reads the payload's `hook_event_name`; under `PostToolUse` it only arms, and every other payload - `PreToolUse`, the field missing, or any other value - is scanned for a write into `plugins/` and refused without a marker, so an unlabelled write fails safe. `.claude/settings.json` registers it under both, `PostToolUse` on matcher `Read`, and `PreToolUse` without `Read`. `check-suite-docs.ps1` section 8 holds both wirings. | **Proposed by the planning session.** One file is the one authority for what "read the charter" means (charter P10); section 8 already exists to hold the wiring to the script (P11). |
| **D3** | 2026-12-03 | S0175, S0186 and S0187 are repaired in W98.1 with the gate, since that phase rewrites the gate suite's arming rows. S0186's lesson carries over: the shell `cwd` rows go with the shell route, and a Read row naming a relative path runs from the root of the gate under test. S0187: each run's session id and its two comparison sandbox names carry its process id. | **Proposed by the planning session.** |
| **D4** | 2026-12-03 | S0189 is repaired in the suites, not in the hook: `test-signal-judgement.ps1` and `test-ordered-plan.ps1` each read `core.hooksPath` before running the session-start hook and write back what they read (unset included) after. | **Proposed by the planning session.** The hook's repair is right in a real clone, and W99 changes the same script for S0178. The second suite was found at W98.0's plan step; the signal named one. |
| **D5** | 2026-12-03 | The commit gate measures a plugin's version bump from the last release: when HEAD's marketplace version has no `v<version>` tag (it is unreleased) and the plugin's version at HEAD differs from its version at the newest `v*` tag reachable from HEAD, a further change to that plugin needs no manifest staged again; `CHANGELOG.md` is still required. With no `v*` tag reachable, the rule is as today. `CONTRIBUTING.md`'s versioning lines say the same. | **Proposed by the planning session**, as the first repair S0195 names. Rejected: documenting a fold of the unpushed commits as the route (the signal's second repair), which keeps the extra step it reports. |
| **D6** | 2026-12-03 | A thirteenth suite, `scripts/test-commit-gate.ps1`, holds S0195's and S0200's rows, driving a copy of the validator in a scratch repo as the suites of sections 16 and 18 do; section 7's staged limb and section 13 move into functions ahead of section 1 with section-only switches (`-VersionBumpOnly`, `-LineEndingsOnly`) so the suite can run each alone, as `-HistoryOnly` does for section 18; a new `-Strict` section runs the suite; every product line that counts the suites is made true. | **Proposed by the planning session.** Sections 7 and 13 have no suite, and a repair with no row can come undone unseen (charter P11). Cost: 16 lines that say "twelve" change. |
| **D7** | 2026-12-03 | `suites.yml`'s checkout moves to `actions/checkout@v7`, in W98.3. | **Proposed by the planning session**, folding the follow-up W96's close left for "the next phase that touches `suites.yml`"; W98.3 edits that file's header line for D6. It serves none of the nine signals, so it is a scope call put to the operator at W98.0's human gate. If v7 cannot be made to pass on GitHub, W98.3 hands back for a re-plan of this row rather than pinning another major. |
| **D8** | 2026-12-03 | W98 changes no file under `plugins/` and `DESIGN-CHARTER.md` is not edited. | **Proposed by the planning session.** A plugin change ships a release, which is scope the operator decides. |
| **D9** | 2026-12-03 | Three phases, by the script each changes: W98.1 the gate and its suite, W98.2 the outward-guard and signal suites, W98.3 the validator and its new suite. Each pushes `main` at enact and reads GitHub's run of the suites for its commit. | **Proposed by the planning session.** Each phase ships alone; none needs another's output. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W98.1** | The plugins gate arms only on a Read whose result carried the whole charter, from the `PostToolUse` event, and no longer on a shell read; its suite asserts that, compares failure sets honestly, runs its relative-path row from the gate's root, and gives each run its own session | agent | keel | - | `scripts/keel-plugins-gate.ps1`, `.claude/settings.json`, `scripts/test-plugins-gate.ps1`, `scripts/check-suite-docs.ps1` (section 8), `CLAUDE.md`; the phase's act log and delivery record | push `main`; GitHub's run of the suites read |
| **W98.2** | The outward-guard suite gains an in-process control row showing the four absence rows' match fires on the missing-CLI text the wrapper really prints, and the UNCONTROLLED marks go; the signal and ordered-plan suites leave `core.hooksPath` as they found it | agent | keel | - | `scripts/test-outward-guard.ps1`, `scripts/test-signal-judgement.ps1`, `scripts/test-ordered-plan.ps1`; the phase's act log and delivery record | push `main`; GitHub's run of the suites read |
| **W98.3** | The commit gate measures a plugin's bump from the last release and lists non-ASCII names as they are; both can run alone under section-only switches; a thirteenth suite holds both; the suite count in prose made true; the workflow's checkout on a current major | agent | keel | - | `scripts/check-suite-docs.ps1` (sections 7, 13, a new suite section, the count lines), `scripts/test-commit-gate.ps1`, `CONTRIBUTING.md`, `.github/workflows/suites.yml`, `scripts/keel-release.ps1` (two comment lines), `.githooks/pre-push` (one comment line); the phase's act log and delivery record | push `main`; GitHub's run of the suites read |

**Run order: W98.1, W98.2, W98.3 - numeric.** No phase needs another's output; the gate goes first
because it guards every later plugin change in this repo. The next runnable phase is **W98.1**.

## 5. Phases in detail

### Phase W98.1 - the gate arms on a whole Read, and its suite is honest

Change `scripts/keel-plugins-gate.ps1` to read `hook_event_name`. It arms only when that is
`PostToolUse`, `tool_name` is `Read`, `tool_response.file.filePath` is rooted (a drive and a
separator, or a UNC start) and resolves to its own charter, `startLine` is 1 and `numLines` equals
`totalLines`; any other payload, a missing `tool_response` included, arms nothing. A `PostToolUse`
payload never refuses. Every other payload - `PreToolUse`, a missing `hook_event_name` or any other
value - is scanned for a write into `plugins/` and refused without a marker, as today, so an
unlabelled write is refused rather than waved through. Remove `$CharterReadCommands`, the shell
arming branch and the refusal's five-command paragraph; the refusal says only a whole Read arms the
gate. Register it in `.claude/settings.json` under `PostToolUse` on matcher `Read`, and drop `Read`
from its `PreToolUse` matcher (D2). Change `check-suite-docs.ps1` section 8 to require both
wirings. In `scripts/test-plugins-gate.ps1`: payloads carry `hook_event_name`; the arming rows
become `PostToolUse` rows with a `tool_response`; the shell arming rows and the shell `cwd` rows go,
and each of the five commands becomes a row that must not arm; a `PreToolUse` Read of the whole
charter must not arm; a write into `plugins/` with no `hook_event_name` and no marker is refused; a
relative Read path must not arm and runs from the root of the gate under test (D3);
`Write-SetComparison` prints a distinct line when both failure sets are empty; the session id and
the two comparison sandbox names carry the process id. Update `CLAUDE.md`'s "Before you change a
plugin" bullets: drop the refused-Read and shell-route bullets, and say a Read counts once the whole
file came back.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | The gate arms only on a `PostToolUse` Read whose result carried the whole charter | W98.1-C1, W98.1-C2 |
| R2 | A shell read no longer arms it | W98.1-C1 |
| R3 | A write with no `hook_event_name`, or any value but `PostToolUse`, is still scanned and refused without a marker | W98.1-C1 |
| R4 | The gate is wired under `PostToolUse` on `Read` | W98.1-C2, W98.1-C3 |
| R5 | `Read` leaves the gate's `PreToolUse` matcher | W98.1-C3 |
| R6 | Section 8 holds both wirings | W98.1-C3 |
| R7 | The suite asserts the new arming | W98.1-C1 |
| R8 | `Write-SetComparison` tells two empty failure sets from two equal ones | W98.1-C4 |
| R9 | The relative-path row runs from the root of the gate under test | W98.1-C5 |
| R10 | Each run has its own session and its own comparison sandboxes, so two runs at once do not collide | W98.1-C6 |
| R11 | `CLAUDE.md` and the refusal message say only a whole Read arms the gate | W98.1-C7 |
| R12 | Pushed, and GitHub's run of the suites for the commit read and recorded | W98.1-C9 |

W98.1-C8 covers no requirement: it bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W98.1-C1** - `env -u PSModulePath powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  scripts/test-plugins-gate.ps1 -AgainstHead` exits 0, prints `working tree 0 failure(s)`, and
  prints `FAILURE SETS DIFFER` with these rows among those failing only under the committed gate:
  the `PreToolUse` Read of the whole charter that must not arm, and each of the five shell commands
  that must not arm, run with `cwd` at the root. The verifier reads the suite and states, per row,
  the payload it sends and what it asserts, and confirms rows exist for: a whole `PostToolUse` Read
  that arms and lets a following write into `plugins/` through; `numLines` below `totalLines`;
  `startLine` 2; no `tool_response`; another folder's charter (each must not arm); and a write into
  `plugins/` with no `hook_event_name` and no marker (exit 2). Broken instrument: a gate still
  arming in `PreToolUse` passes the whole-Read row and fails the `PreToolUse` row, which is what the
  committed gate does; a suite whose payloads carried no `hook_event_name` would show the two gates
  agreeing on that row. Unmeasured today: the rows do not exist. (from D1, D3)
- **W98.1-C2** - Live, run by the verifier with the `claude` CLI: in a scratch clone of the
  repository with the phase's patch applied, `claude -p` (model `haiku`, `--output-format json`, Read
  allowed) asked to Read `DESIGN-CHARTER.md` whole leaves `~/.keel/markers/charter-<session id>.marker`
  for the session id the JSON reports; the same with an added `.claude/settings.local.json`
  `PreToolUse` hook on `Read` that exits 2 (so the harness refuses the Read) leaves no marker for
  that session. Control: the refused run in a scratch clone at `12c2368` (the committed gate) leaves
  a marker, which shows the instrument sees a `PreToolUse` arm. Unmeasured today: the patch does not
  exist. (from D1, D2)
- **W98.1-C3** - The shipped `.claude/settings.json`, parsed: the hook entry running
  `keel-plugins-gate.ps1` under `PreToolUse` has a matcher that does not name `Read` and names
  `Edit`, `Write`, `MultiEdit`, `NotebookEdit`, `Bash` and `PowerShell`; one under `PostToolUse` has
  matcher `Read`. Control: at `12c2368` the `PreToolUse` matcher read
  `Read|Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell` and there was no `PostToolUse` key
  (measured at W98.0). `check-suite-docs.ps1` run with neither `-CommitGate` nor `-Strict` in the
  patched tree prints section 8's ran line and no problem; in a scratch clone with the patch, each of
  (i) the `PostToolUse` entry removed, (ii) `Read` removed from its matcher, (iii) `Write` removed
  from the `PreToolUse` matcher makes it exit non-zero with a problem naming the gate's wiring.
  Broken instrument: a section reading only `PreToolUse` exits 0 on (i) and (ii). Unmeasured today:
  the section does not read `PostToolUse`. (from D2)
  **SUPERSEDED 2026-12-03 (W98.1, measured; no decision behind it), mutation (ii) only:** removing
  `Read` from the matcher `Read` leaves `""`, which Claude Code reads as match-all, so the gate is
  still invoked for Read and a correct section 8 reports it covered: in a scratch clone with the
  patch, (ii) as written exits 0 with `PostToolUse matcher '' covers 1 tool(s)`. The working
  replacement for (ii) is `Read` replaced in the `PostToolUse` matcher by `Edit`, which exits 1 with
  `The PostToolUse matcher for keel-plugins-gate.ps1 does not name: Read.`; (i) and (iii) stand as
  written (exit 1 each). Evidence: `progress/phases/W98.1/artifacts/c3-measurement.md`.
- **W98.1-C4** - The AST probe (lift `Write-SetComparison` out of the shipped suite and call it):
  both lists empty prints a line that is not `  Failure sets are IDENTICAL: location changed no
  verdict.` and says neither gate failed a case; both `{a}` prints that IDENTICAL line; `{a}`
  against `{b}` prints `FAILURE SETS DIFFER`. Broken output, measured at `12c2368`: both empty printed
  the IDENTICAL line. (S0175)
- **W98.1-C5** - The relative-path row passes `-RunFrom` with the root of the gate under test
  (read in the suite). A copy of the patched gate whose Read branch resolves a relative
  `file_path` with `GetFullPath` and no rooted test, named with `-AgainstGate`, fails that row
  whether the suite is started at the repository root or in `$env:TEMP`. Broken instrument: the same
  row without `-RunFrom`, started in `$env:TEMP`, passes against that copy (the shape S0186
  reports). Unmeasured today: the row does not exist. (from D3)
- **W98.1-C6** - Two plain runs of the shipped suite started at once both exit 0 with `working tree
  0 failure(s)`, and so do two `-AgainstHead` runs started at once; a marker file planted before them
  under another session's name is still there after. Broken output, measured at `12c2368`: two plain
  runs at once printed `6 failure(s)` and `3 failure(s)`, exit 1 each. (from D3)
- **W98.1-C7** - Closed-world over a list the verifier extracts: every line of the shipped
  `CLAUDE.md` section "Before you change a plugin", every line of the gate's header comment and
  refusal message, `CONTRIBUTING.md` line 24's sentence, `README.md`'s sentence naming the gate,
  `DESIGN-CHARTER.md` line 5's sentence, and every line W98.1 adds or changes in those files (`git
  diff -U0`), that states what the gate does, is true of the shipped gate. And: the refusal message
  (the here-string the gate writes to stderr) holds none of the five commands; flattened `CLAUDE.md`
  counts 0 for `came back refused` and for `A shell read of the charter` (1 and 1 at `12c2368`, the
  same command). Broken instrument: a phrase pattern that no longer matches prints 0 either way; each
  printed 1 at `12c2368`.
- **W98.1-C8** - Bounds the phase: `git diff HEAD --name-only` lists no path under `plugins/` and
  not `DESIGN-CHARTER.md`, and does list the phase's five product paths, which shows it reads the
  change; `check-suite-docs.ps1 -CommitGate` with exactly those paths staged exits 0. The commit
  half (over the phase's commit) is `post-enact`: the commit is made after the human gate.
  Unmeasured today: the change does not exist; broken instrument: a listing that read nothing would
  also list none of the five product paths, which this check requires. (from D8)
- **W98.1-C9** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and `gh run list --workflow suites.yml --commit <sha>`
  shows a run that concludes `success`, its log holding the gate suite's ran line with `0
  failure(s)`. Control: `gh run list --workflow suites.yml` listed a run for `12c2368` at W98.0, so
  the instrument lists runs by commit.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial (a later commit reverts it; what was pushed stays in history) ·
  **Observable:** yes (`git ls-remote`, `gh run list`)
**Waiting risk:** none
**Risk:** medium. A session open on this repo when the new script lands may keep the hook
registrations it loaded (unmeasured): its Reads would then reach the gate only under `PreToolUse`,
which no longer arms, so it could not change `plugins/` until it restarts. That fails safe. The
phase's own session changes no plugin file.
**Out of scope for this phase:** the charter's text; any file under `plugins/`.

### Phase W98.2 - the absence rows controlled, and the hooks setting left alone

In `scripts/test-outward-guard.ps1`, add a runner that starts a child `powershell.exe` which blinds
`ProgramFiles`, `ProgramFiles(x86)`, `LOCALAPPDATA` and `PATH` inside itself and runs the wrapper in
that same process, and one control row that runs a guarded verb through it and asserts, with the
same `$OgGhMissing` match and the same `-like` expression the four absence rows use, that the
missing-CLI text is printed. The four absence rows stay as they run today (the guard is reached only
once `gh` resolves, section 1); they are renamed without `UNCONTROLLED`, each comment says the
control row is what shows its match can fire, and the header's paragraph on the reason control says
what the control does and does not show. In `scripts/test-signal-judgement.ps1` and
`scripts/test-ordered-plan.ps1`, each `Invoke-Hook` reads `core.hooksPath` before running the hook
and writes back what it read (unset by `--unset`) after, in a `finally` (D4).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | A control row that produces the missing-CLI text in-process and matches it the way the four rows do | W98.2-C1, W98.2-C2 |
| R2 | The `UNCONTROLLED` names and comments go | W98.2-C1 |
| R3 | The header says what the control shows and what it does not | W98.2-C5 |
| R4 | The signal suite leaves `core.hooksPath` as it found it | W98.2-C3 |
| R5 | The ordered-plan suite does the same | W98.2-C3 |
| R6 | Pushed, and GitHub's run of the suites for the commit read and recorded | W98.2-C7 |

W98.2-C4 and W98.2-C6 cover no requirement: they bound the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W98.2-C1** - `grep -o UNCONTROLLED scripts/test-outward-guard.ps1 | wc -l` prints 0 (7 at
  `12c2368`, the same command); a full run of the suite reports the control row passed, and the
  verifier reads that the row's assertion uses `$OgGhMissing` with the same `-like` form as the four
  absence rows. Broken instrument: a runner that blinds only the parent, as `Invoke-Wrapper` does,
  prints no missing-CLI line, so the control row fails. Measured at W98.0: the in-process probe
  printed the line at exit 90 and the unblinded run did not. (S0188)
- **W98.2-C2** - The control discriminates the match: in a scratch copy of the patched suite whose
  `$OgGhMissing` is changed to text the wrapper never prints, the control row fails while the four
  absence rows still pass - the vacuous pass S0188 reports, now made visible. And in a scratch copy
  of the tree whose wrapper's guard message is changed to contain `GitHub CLI not found`, the four
  absence rows fail. The verifier states both mutations and the rows each run reported.
  Unmeasured today: the control row does not exist.
- **W98.2-C3** - In a scratch clone of the patched tree with `core.hooksPath` set to `other-hooks`,
  running `test-signal-judgement.ps1` there, then `test-ordered-plan.ps1`, each leaves `git config
  core.hooksPath` printing `other-hooks`; with the value unset before, `git config core.hooksPath`
  exits 1 after each. Broken output, measured at W98.0: the hook alone, run in a scratch repo set to
  `other-hooks`, printed `keel: re-pointed core.hooksPath at .githooks` and left `.githooks`. (from
  D4)
- **W98.2-C4** - Bounds the phase: the three suites each exit 0 with 0 failures in the patched
  tree, and each one's case count is at least its count at `12c2368`, any case removed named in the
  act log with why. Unmeasured today: the counts at `12c2368` are taken at W98.2's grounding. Broken
  instrument: comparing two runs of the patched tree, which a deleted case lowers equally.
- **W98.2-C5** - Closed-world over the comment and header lines W98.2 adds or changes in the three
  suites (`git diff -U0`), plus `test-outward-guard.ps1`'s header paragraph on the reason control:
  each line that states what a suite or the wrapper does is true of the shipped code; in particular
  no line says the four rows themselves can now reach the missing-CLI text. Broken instrument: a
  list built from memory misses a changed line the `git diff -U0` listing shows. Unmeasured today:
  the lines do not exist.
- **W98.2-C6** - Bounds the phase: `git diff HEAD --name-only` lists the three suite files and no
  other path outside the records folders (`progress/` holds the phase's own state); `check-suite-docs.ps1
  -CommitGate` with the three staged exits 0. The commit half is `post-enact`: the commit is made after
  the human gate. Unmeasured today: the change does not exist; the same listing at `12c2368` prints
  only `progress/` paths, so it reads the tree. (from D8)
- **W98.2-C7** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote
  origin refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success` with the outward-guard, signal and ordered-plan suites at 0 failures. Control: `gh run
  list --workflow suites.yml --commit 12c2368...` listed a run at W98.0, so the instrument lists runs
  by commit.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** low. The in-process runner must not leave the blinded environment in the suite's own
process.
**Out of scope for this phase:** `scripts/keel-session-start.ps1` (D4); the wrapper's order of `gh`
resolution and guard, which is plugin code (D8); the other suites.

### Phase W98.3 - the commit gate's version rule and file list, and their suite

In `scripts/check-suite-docs.ps1`: section 7's staged limb measures a plugin's bump from the last
release (D5); `Get-StagedFiles`, section 13's `ls-files` and `Get-EolPinSet` list and resolve with
`-c core.quotePath=false`, decoded as UTF-8 (through `Invoke-GitText` or its encoding handling), so
section 7 and section 13 see a non-ASCII name as it is. Section 7's staged limb and section 13 move
into functions defined ahead of section 1, each with a section-only switch like `-HistoryOnly`
(`-VersionBumpOnly`, run with `-CommitGate`; `-LineEndingsOnly`, run with or without it), so a
suite can run each alone against a scratch repo; an ordinary run calls them where they run today.
Add `scripts/test-commit-gate.ps1`, a suite following `CONTRIBUTING.md` "Writing a suite", driving a
copy of the validator under those switches in a scratch repo with tags, each row asserting the
section's own problem text; and a `-Strict` section that runs it and parses its summary line (D6).
Make the 16 lines that count the suites true. Rewrite `CONTRIBUTING.md`'s versioning lines to
measure the bump from the last release. Move `suites.yml`'s checkout to `actions/checkout@v7` (D7).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | A change to a plugin already bumped since the last release needs no second bump | W98.3-C1 |
| R2 | The old rule holds where the plugin is not bumped since the release, or no tag is reachable | W98.3-C1 |
| R3 | Section 13 checks a tracked or staged file whose name is not ASCII | W98.3-C2 |
| R4 | Section 7 sees a staged `plugins/` file whose name is not ASCII | W98.3-C2 |
| R5 | Sections 7 (staged limb) and 13 can run alone under section-only switches | W98.3-C1, W98.3-C2, W98.3-C3 |
| R6 | A suite holds these rows and runs at `-Strict` | W98.3-C3 |
| R7 | Every product line that counts the suites is true | W98.3-C4 |
| R8 | `CONTRIBUTING.md` says the bump is measured from the last release | W98.3-C5 |
| R9 | The workflow's checkout is `actions/checkout@v7` | W98.3-C6 |
| R10 | Pushed, and GitHub's run of the suites for the commit read and recorded | W98.3-C8 |

W98.3-C7 covers no requirement: it bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W98.3-C1** - The new suite's rows, each a staged change in a scratch repo with tags, run
  against a copy of the patched validator with `-CommitGate -VersionBumpOnly`, each asserting the
  presence or absence of section 7's own problem text (`is not staged. Every plugin change carries a
  version bump.`): (a) HEAD's marketplace version tagged (released), a plugin file changed with no
  manifest staged: that text present; (b) HEAD's marketplace version untagged and the plugin's
  version at HEAD above its version at the newest `v*` tag, a file of it changed with
  `CHANGELOG.md` staged and no manifest: no problem, exit 0; (c) as (b) with `CHANGELOG.md` not
  staged: the CHANGELOG problem text present; (d) as (b) but the change is to a plugin not bumped
  since the tag: the bump text present; (e) no `v*` tag reachable: the bump text present, as today.
  Rows (a) and (b) differ only in the tag and the bump, so each is the other's control. Broken
  output: the validator at `12c2368` has no `-VersionBumpOnly` switch and refuses (b) with the bump
  text (its line 1073); the verifier shows the latter by running `12c2368`'s section 7 limb on (b)'s
  fixture in a scratch copy of the whole tree. Unmeasured today: the suite does not exist. (from D5)
- **W98.3-C2** - Rows in the same suite, run with `-LineEndingsOnly`: a file named `café.md` (an
  accented letter), pinned `eol=lf` and carrying CRLF, is refused at `-CommitGate` when staged new
  and without it when tracked, the problem text naming `café.md` as written; the same with an ASCII
  name is refused both ways (the control). With `-CommitGate -VersionBumpOnly`, a staged
  `plugins/<name>/café.md` with no bump and the plugin released is refused with the bump text.
  Broken output, measured at W98.0 (section 1): `git ls-files` printed the name quoted and `git
  check-attr` resolved the quoted line to `unspecified`, which section 13 counts as skipped; the
  verifier shows the broken case by running `12c2368`'s whole validator without `-CommitGate` in a
  scratch copy of the tree holding the CRLF `café.md`: section 13's ran line counts it skipped and no
  problem names it. Unmeasured today: the suite does not exist.
- **W98.3-C3** - `scripts/test-commit-gate.ps1` exits 0 with 0 failures and prints a summary line
  `check-suite-docs -Strict` parses; it refuses to run unless its scratch home resolves under the
  temp folder, and a harness row proves its fixture's writes land there; it clears the hook's `GIT_`
  variables and points `HOME`, `GIT_CONFIG_GLOBAL` and `GIT_CONFIG_NOSYSTEM` away. `check-suite-docs.ps1
  -Strict` prints a ran line for it with its case count. The two switches are listed in the
  validator's header beside `-HistoryOnly`. Broken instrument: an unparseable summary line must be a
  problem, not a zero (as section 9 does for the gate suite); the verifier shows it by running the
  new section against a scratch copy of the suite whose summary line is reworded. Unmeasured today:
  the suite does not exist. (from D6)
- **W98.3-C4** - Closed-world over the 16 lines section 1 lists (the `-PushGate` skip line, line
  2330 at `12c2368`, among them), re-found in the shipped tree by the same `git grep -n -i -w twelve`
  plus a search for `thirteen` and for the counting phrases each line held: each states the number of
  suites truly, or no number. `CHARTER.md` row C5 is unchanged (`git diff HEAD -- CHARTER.md` empty).
  Broken instrument: a search for `twelve` alone misses a line reworded to a wrong number; the
  verifier reads each listed line rather than counting hits. Measured at W98.0: the same `grep`
  printed the 16 lines and five others. (from D6)
- **W98.3-C5** - Closed-world over the lines of `CONTRIBUTING.md` "The change process" and
  "Versioning" that state how a bump is computed (`grep -n -i -E 'bump|increment|fold|last
  committed|last release'` within those sections, plus every changed line from `git diff -U0`): each
  is true of the shipped section 7. Flattened `CONTRIBUTING.md`, `grep -o -i 'last committed version'
  | wc -l` prints 0 (2 at `12c2368`, the same command). Broken instrument: a pattern that no longer
  matches prints 0 either way; it printed 2 at `12c2368`. (from D5)
- **W98.3-C6** - `.github/workflows/suites.yml` holds `uses: actions/checkout@v7` and still
  `fetch-depth: 0`, and no `actions/checkout@v4` (`grep -c`: 1, 1, 0). Control: at `12c2368` the
  same `grep -c` for `actions/checkout@v4` printed 1. The annotation half is in W98.3-C8. (from D7)
- **W98.3-C7** - Bounds the phase: `git diff HEAD --name-only` (after `git add -N` of the new suite)
  lists no path under `plugins/`, not `DESIGN-CHARTER.md` and not `CHARTER.md`, and lists the
  phase's product paths; `check-suite-docs.ps1 -CommitGate` with them staged exits 0. The commit
  half is `post-enact`: the commit is made after the human gate. Unmeasured today: the change does
  not exist; broken instrument: a listing that read nothing would also list none of the phase's
  product paths, which this check requires. (from D8)
- **W98.3-C8** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote
  origin refs/heads/main` equals the pushed commit; GitHub's run of `suites.yml` for it concludes
  `success`, its log holding thirteen suite ran lines at 0 failures, and its job's annotations hold no
  "Node.js 20 is deprecated" line. Control: the run 47143312997 on `a387d0d` carries that annotation
  (read with `gh api .../check-runs/<job id>/annotations` at W98.0), so the instrument reads it.
  (from D6, D7)

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** medium. A checkout default that changed between v4 and v7 could fail the run on GitHub;
the phase then fixes the workflow for v7 in a follow-up commit, or, if v7 cannot be made to pass,
stops and hands back for a re-plan of D7 rather than pinning another major.
**Out of scope for this phase:** a release; any file under `plugins/`; `CHARTER.md`.

#### Delivery record - W98.0 (planning, delivered 2026-12-03)

This spec was written and approved, and W98.1, W98.2 and W98.3 registered as section 4 says, with
W98.1's prompt. Investigate: one question to the operator, answered with option A (D1). Plan review:
11 findings in one round, all answered; D7 put to the operator. Verify: round 1 FAIL on C1 (a count
and a partial quotation), repaired; round 2 C1-C7 PASS, C8's post-enact half PASS on the rows read
back. Human gate APPROVED 2026-12-03 ("A, proceed with recommendation"), the checkout move included.
Docs impact: none. Remaining phases: unchanged. Full record:
`progress/phases/W98.0/artifacts/delivery-record.md`.

#### Delivery record - W98.1 (delivered 2026-12-03)

Delivered as planned, at commit `7c8151e`, with two scope amendments the operator decided after
verify rounds 3 and 4: the gate also reads NotebookEdit's `notebook_path` (a notebook edit into
`plugins/` passed the old gate unread), and `CLAUDE.md` and the gate header describe the write scan
as a pattern match that misses some writes, its five newly found older holes filed as signal S0205
(local). Plan review: 4 findings, one of them a check that could not fail (C3 mutation (ii)),
answered by the SUPERSEDED line above. Verify: five rounds, the cap of 3 lifted twice on the
operator's words; rounds 1-4 each failed C7 only, on a sentence describing the gate more precisely
than it behaves; round 5 failed nothing. Human gate APPROVED 2026-12-03 ("A, approve"). Post-enact:
C8's commit half PASS, C9 PASS (run `47218125883` `success`, `gate suite: 168 case(s), 0
failure(s)`). Docs impact: none. Remaining phases: unchanged. Full record:
`progress/phases/W98.1/artifacts/delivery-record.md`.

#### Delivery record - W98.2 (delivered 2026-12-04)

Delivered as planned, at commit `ca7601d`. The outward-guard suite's control row runs signals-push
-Apply in a child that blinds gh inside itself and matches the missing-CLI text with the four rows'
own `-like` form (46 cases, was 45); the signal and ordered-plan suites put back the repo's local
`core.hooksPath` around the session-start hook. Plan review: 6 findings in one round, all taken.
Verify: round 1 failed C5 on one header sentence ("on every guarded path"), scoped to the four
rows' verbs; round 2 C1-C5 PASS. Human gate APPROVED 2026-12-04 ("proceed with recommendation").
Post-enact: C6's commit half PASS, C7 PASS (run `47319557961` `success`, the three suites at 46,
343 and 124 cases, 0 failures). Docs impact: none. Remaining phases: unchanged. Full record:
`progress/phases/W98.2/artifacts/delivery-record.md`.

#### Delivery record - W98.3 (delivered 2026-12-04)

Delivered as planned, at commit `3832f45`. Section 7's staged limb measures a plugin's bump from the
last release; the staged list, section 13's tracked list and the eol pins read non-ASCII names as
they are; both sections run alone under `-VersionBumpOnly` and `-LineEndingsOnly`; the thirteenth
suite, `scripts/test-commit-gate.ps1` (26 rows), runs at `-Strict` as section 28; the suite count in
prose made true; `actions/checkout@v7`. Plan review: 6 findings in one round, all taken (among them a
row for D5's released limb). Implement: five mutations and an old-rules copy run against the suite,
three differences from the predicted table answered in it. Verify: round 1 failed on one header
sentence (the validator before the switches ignores them; 18 of 26 rows fail against it), repaired;
round 2 C1-C6 PASS. Human gate APPROVED 2026-12-04 ("proceed with recommendation"). Post-enact: C7's
commit half PASS, C8 PASS (run `47374648027` `success`, 13 suite ran lines at 0 failures, commit gate
26, no annotations; the control run's job carries the Node.js 20 deprecation). Docs impact: none.
Remaining phases: no phases remain. Full record: `progress/phases/W98.3/artifacts/delivery-record.md`.

## 6. Out of scope

- **A shell route for arming** - not doing (D1).
- **Changes to `scripts/keel-session-start.ps1`** - W99 (D4).
- **Any plugin change or release** - not in W98 (D8).

## 7. Open questions

## 8. Process lessons

- **A sentence saying what a gate or a suite refuses is a claim over every input, so write it as
  narrow as the rows that test it.** In W98.1 the lines describing the plugins gate failed check C7
  in four verify rounds running: each repair narrowed the claim, and the next verifier found an input
  it still did not cover (a Read with a limit that returned the whole file, a NotebookEdit, `sed
  -ibak`). W98.2's outward-guard header and W98.3's suite header each failed one round the same way,
  and W98.2's repair scoped its sentence to the verbs its four rows run. (W98.1 friction 3, 4, 6 and
  8; W98.2 friction 4; W98.3 friction 3.)

## 9. Was it worth it

*Judged 2026-12-04 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goals W98 claims, G2 (work gets done and independently verified) and G3 (the system improves
from friction that actually happened); rung 1 is unavailable because the charter has no *Why this is
worth doing* section, and this broader standard is the weaker test.

**Did it achieve what it was for? Yes.** The nine defects the triage confirmed are repaired in the
scripts, and the checks keel runs on itself are the better for it: the plugins gate arms only on a
Read that returned the whole charter, four suite rows that could never fail now have a control, two
suites stop re-pointing the hooks setting, and the commit gate stops demanding a second version bump
and reads non-ASCII names. Re-taken at close-out with `gh run list --workflow suites.yml`, each
phase's push has a successful run on GitHub. The nine signals are still open in the queue, so the
record does not yet show them fixed; and the work found two more defects in the same scripts (S0205,
write-scan holes in the gate; S0206, filed at this close, a false refusal in the shadowing check).

**Is the order still right?** Yes: W99 (the state tool) next, then W94, W95 and W100, as placed.
What changed: S0205 and S0206 are repo-script defects with no workstream now that W98 is closed, and
the nine W98 signals need resolving with their issues closed, which is an outward act for the
operator to approve. Neither displaces W99. Nothing is proposed for dropping. G1 and G6 are still
claimed by no workstream.
