# W98.0 - investigation

Taken 2026-12-03 at `12c2368`. Grounding re-measured every signal's premise against the code; this
gate settles the facts the repairs rest on that grounding could not: what Claude Code's hooks
actually see for a Read (S0184, S0185), whether the missing-CLI text is reachable for the outward
guard's absence rows (S0188), and what a release tag gives the version check (S0195).

## 1. What the hooks see: a live probe

A scratch folder on this machine (`~/.keel/projects/keel/phases/W98.0/scratch/probe/`, never
committed) with its own `.claude/settings.json`: a `PreToolUse` and a `PostToolUse` hook, both on
matcher `Read|Bash`, each running `log-hook.ps1`, which appends the payload it receives to
`payloads.log` and exits 0; and a `permissions.deny` rule `Read(./denied.md)`. Fixtures: `small.md`
(10 lines, 131 bytes), `big.md` (a copy of `DESIGN-CHARTER.md`, 46947 bytes), `huge.md` (the charter
twelve times, 563364 bytes), `denied.md`. Run 1: `claude -p "<six calls>" --model haiku
--allowedTools "Read" "Bash(cat:*)"` (Claude Code 2.1.331), exit 0, nine payloads logged, read back
with a Python loop:

| Call | What the session got | PreToolUse | PostToolUse, and its `tool_response` |
|---|---|---|---|
| Read `small.md` | ok, 10 lines | fired | fired: `file.startLine` 1, `numLines` 11, `totalLines` 11, `content` 131 characters |
| Read `denied.md` (deny rule) | refused | **did not fire** | did not fire |
| Read `big.md`, no limit | ok, whole | fired | fired: `startLine` 1, `numLines` 714, `totalLines` 714, `content` 46947 characters |
| Read `huge.md`, no limit | error: "exceeds maximum allowed size (256KB)" | fired | **did not fire** |
| Read `big.md`, limit 5 | ok, lines 1-5 | fired | fired: `startLine` 1, `numLines` 5, `totalLines` 714 |
| Bash `cat big.md` | "Output was too large (45.8KB), so it was saved to a tool-results file", a preview | fired | fired: `stdout` 30000 characters, `persistedOutputPath` set |

Run 2, the refusal S0185 describes: no `--allowedTools`, default permission mode, one call, Read
`../outside.md` (outside the session's folder). The session got "a permission error ... so the file
was not read"; one payload logged, **PreToolUse** Read, and no PostToolUse.

So:

- A Read the harness refuses for want of permission reaches `PreToolUse` and never `PostToolUse`.
  The gate arms in `PreToolUse` today, which is S0185 exactly, re-produced live.
- `PostToolUse` fires only for a Read that returned, and its payload says how much returned:
  `startLine` 1 and `numLines` equal to `totalLines` is the whole file; a limit shows as
  `numLines` below `totalLines`; an oversize file never reaches it.
- A shell read of the charter cannot deliver it whole: the Bash tool's stdout stops at 30000
  characters and the session sees a preview and a saved file. S0184 holds, re-produced live.
- Every payload carries `session_id` and `cwd`, as the gate reads them today.

**Positive control:** the logger is shown to record a payload by the five `PreToolUse` lines and
four `PostToolUse` lines of run 1; the two absences ("did not fire") come from the same log in the
same run, beside a fired line for the neighbouring call, so a logger that recorded nothing would
have shown no lines at all rather than a gap at those two calls. Run 2's single PreToolUse line is
the control for its missing PostToolUse line.

## 2. The missing-CLI text is reachable in-process (S0188)

`git diff --quiet bfa5504 HEAD -- plugins scripts` exits 0, so the suite and the wrapper are as the
signal measured them. Re-taken anyway, with a probe script on this machine
(`~/.keel/projects/keel/phases/W98.0/scratch/probe-gh-missing.ps1`): a scratch home, a fixture
project with one signal, a destination set; then a child `powershell.exe -Command` that sets
`USERPROFILE`, `KEEL_OUTWARD=block`, and - in the blinded run only - `ProgramFiles`,
`ProgramFiles(x86)` and `LOCALAPPDATA` to an empty folder and drops every `PATH` entry naming GitHub
CLI, all **inside itself**, then runs `& <wrapper> signals-push -Id S0001` in that same process.

- Blinded: exit 90, "KEEL-STATE: GitHub CLI not found. Looked on PATH and in the standard install
  locations. ..."
- Unblinded, otherwise identical: exit 0, "KEEL: PREVIEW ONLY. 1 signal(s) would become issues on
  example-owner/example-repo. ..."

**Positive control:** the unblinded run, differing in the blinding alone, does not print the
missing-CLI line, so the line comes from the blinding; the blinded run is in turn the control the
four rows lack.

## 3. Release tags (S0195)

`git tag --list 'v*'`: 21 tags, newest by version `v0.98.0`; `git describe --tags --abbrev=0
--match 'v*' HEAD` prints `v0.98.0`; the marketplace version at HEAD is `0.98.0`; `git ls-remote
--tags origin 'v0.98*'` prints `refs/tags/v0.98.0`. So "the last released version" is readable from
the tag `v<marketplace version>` and from the newest reachable `v*` tag, both locally. A fresh clone
fetches tags by default; GitHub's checkout fetches them only with `fetch-depth: 0`, which
`suites.yml` sets (W96.2).

**Positive control:** `git describe` names `v0.98.0`, a tag the remote also lists, so the local
read reaches real tags; a clone with no tags would make it exit non-zero (`fatal: No names found`),
the case the repair must fall back on.

## 4. Where the remaining repairs go

- **S0175, S0186, S0187** are in `scripts/test-plugins-gate.ps1`, the suite the gate repair
  rewrites anyway, so they ride with it.
- **S0189**: the hook's re-pointing is right in a real clone (`CLAUDE.md`: the SessionStart hook
  points `core.hooksPath` at `.githooks`), and W99 changes the same script's token filter (S0178).
  The repair goes in the suites: each `Invoke-Hook` reads the setting before and writes it back
  after - in `test-signal-judgement.ps1`, and in `test-ordered-plan.ps1`, which runs the same hook
  (section 4a).
- **S0195** changes a commit-gate rule and **S0200** a commit-gate list; neither has a suite today
  (no `scripts/test-*.ps1` header names section 7 or 13), while sections 16 and 18 each have one
  that drives a copy of the validator in a scratch repo. A suite of that shape for sections 7 and 13
  is the regression home for both.
- No W98 signal touches `plugins/`, so W98 needs no release, no version bump and no CHANGELOG entry
  (`CONTRIBUTING.md`: "The README and this file are read from `main` and are not plugin content, so
  a change to them alone needs no release"; the same holds for `scripts/`, `CLAUDE.md` and
  `.claude/`).

## 4a. Measured at the plan step, after the question (the checks' controls)

Taken 2026-12-03 at `12c2368`, so the spec's checks carry measured broken-instrument outputs:

- **S0175**: a probe that lifts `Write-SetComparison` out of `scripts/test-plugins-gate.ps1` by its
  AST and calls it (`~/.keel/projects/keel/phases/W98.0/scratch/probe-setcompare.ps1`): both lists
  empty printed `  Failure sets are IDENTICAL: location changed no verdict.`; both `{a}` printed the
  same line; `{a}` against `{b}` printed `  FAILURE SETS DIFFER: ...` and both names.
- **S0187**: two runs of `scripts/test-plugins-gate.ps1 -Quiet` started at once, each
  `env -u PSModulePath`: `test-plugins-gate: 176 case(s), working tree 6 failure(s).` exit 1, and
  `... 3 failure(s).` exit 1; run alone just before: 0 failures, exit 0.
- **S0189**: a scratch repo holding a copy of `scripts/keel-session-start.ps1`, `core.hooksPath`
  set to `other-hooks`; the script run there printed `keel: re-pointed core.hooksPath at .githooks`
  and `git config core.hooksPath` then printed `.githooks`. **A second suite runs the same hook**:
  `grep -l keel-session-start scripts/*.ps1` lists `keel-session-start.ps1`,
  `test-ordered-plan.ps1` and `test-signal-judgement.ps1`; `test-ordered-plan.ps1` lines 113-115
  build `$utHook` from the working tree's wrapper, so it runs the clone's own hook, and its
  `Invoke-Hook` (line 1277) filters the `re-pointed core.hooksPath` line out of what it reads, so a
  re-pointing there is not even visible. Control for the listing: the same `grep -l` lists
  `keel-session-start.ps1` itself.
- **The follow-up**: `gh api repos/actions/checkout/releases/latest`: `v7.0.1`, published
  2026-07-20. The last green run of `suites.yml` (47143312997, on `a387d0d`) carries one annotation:
  "warning: Node.js 20 is deprecated. The following actions target Node.js 20 but are being forced to
  run on Node.js 24: actions/checkout@v4."
- **The suite count in prose**: `grep -rn -i -w twelve` over `*.md`, `*.ps1` and `*.yml` outside
  the records folders and `CHANGELOG.md` prints 15 lines that count the suites (corrected at verify
  round 1: that filter skipped `.githooks/pre-push` line 2, which has no extension, so the true
  count is 16; see the spec, section 1) -
  `.github/workflows/suites.yml` 1; `CONTRIBUTING.md` 33, 101, 102, 109; `scripts/check-suite-docs.ps1`
  13, 14, 2326, 2330, 2335, 2360, 2423, 2426; `scripts/keel-release.ps1` 21, 154 - and five that do
  not (two skill lines on twelve-phase workstreams, `test-rule-hooks.ps1` line 3 "twelve rules", a
  `$wsTwelve` variable, and `CHARTER.md` row C5, a dated decision). A new suite makes the 15 false.
- **Baselines for absence checks**, each over the file flattened (`tr '\n' ' ' | tr -s ' '`) and
  counted with `grep -o ... | wc -l`: `CLAUDE.md` `came back refused` 1 and `A shell read of the
  charter` 1; `CONTRIBUTING.md` `last committed version` (with `-i`) 2; `grep -o UNCONTROLLED
  scripts/test-outward-guard.ps1 | wc -l` 7.

## 5. Advisors

None dispatched: every question above was answered by a command run in this session.

## 6. Questions resolved without asking

Logged with `open-question` and listed again at the human gate.

1. Does `PostToolUse` see a refused Read? No (run 2).
2. Can a shell read deliver the charter whole? No (run 1, Bash row).
3. Is the missing-CLI text reachable for a control? Yes, in-process (section 2).
4. Where does S0189's repair go? In the suite, so W99's edit of the same script does not collide.

## 7. Put to the operator

The shell route's removal: S0184's repair takes away a way sessions arm the gate today, which an
earlier design kept on purpose (the gate's header: "A gate that only recognises one way of reading
is measuring which tool you used, not whether you read it"). Asked in plain text at this gate, at
about 13:37 -05:00 on 2026-12-03.

**The question as put, in short:** what the check is for and what the live test showed (a shell read
stops at 30,000 characters; a refused Read counts today); nothing irreversible; three options: **A**
(recommended) only a whole Read counts, the shell route goes, `CLAUDE.md` and the refusal message
change, a session must use the Read tool, which is always there in Claude Code (whether every other
harness has one: unmeasured); **B** keep the shell route and document its limit, leaving one of the
nine defects unfixed; **C** keep a shell route counted only when the whole output reached the
session, which with a 30,000-character limit below the charter's size never counts today. The
earlier design's reason for the shell route was quoted. It also stated, as an assumption to
correct, that W98 waits on none of the other open workstreams (W99, W94, W95, W100).

**The question as it was put, word for word** (added after verify round 1, so D1's quotation can be
checked against a record):

> ## 🔶 How a session proves it read the design charter
>
> **This decides whether the safety check on plugin edits keeps accepting a way of "reading" the charter that, measured today, never shows the whole charter.**
>
> What this is: before a session may change anything under `plugins/` (keel's product code), a repo-local check makes it read `DESIGN-CHARTER.md` (keel's design rules, 46,947 bytes) in full. Today the check accepts two ways: the Read tool, or one of five exact shell commands such as `cat DESIGN-CHARTER.md`. I'm planning W98, the workstream that fixes nine confirmed defects in keel's repo scripts. Two of those defects are in this check. I ran a live test with a throwaway Claude session. It showed that a shell read stops at 30,000 characters (the session sees only a short preview), and that the check counts a Read as done even when the harness refused it. The fix for the refused-Read defect is clear: count a Read only after the whole file has come back. The open part is what happens to the shell route.
>
> Nothing here is irreversible. It's a code change in this repo, and a later commit can revert it.
>
> ✅ **A. Only a whole Read counts (recommended).** The shell route goes away. A Read counts only once the harness reports the whole file came back. `CLAUDE.md` and the check's refusal message change to match. The cost is that a session must use the Read tool. It is always there in Claude Code; whether every other harness has one is *unmeasured*.
>
> **B. Keep the shell route and document its limit.** Less change, but one of the nine defects stays unfixed, though last session's triage recorded it as "fixed in W98".
>
> **C. Keep a shell route, counting it only when the whole output reached the session.** Measured: the shell output limit (30,000 characters) is below the charter's size, so this would never count today. It behaves like A, with more code to maintain.
>
> Why A: the check exists to make sure the session has *seen* the rules. The shell route can't deliver them whole, so keeping it keeps a hole. An earlier design kept the shell route on purpose ("a gate that only recognises one way of reading is measuring which tool you used"), and that's the trade I'm asking you to make or refuse.
>
> One thing I'm assuming rather than asking: W98 waits on none of the other open workstreams (W99, W94, W95, W100). It's first in the order and shares no files with them. Say so if that's wrong.
>
> Reply however suits you: a letter, a caveat, or a question about any option.

**Answer, 2026-12-03, read at 13:39 -05:00:** "A, proceed with recommendation".

What it settles: option A, so the gate arms only on a Read whose result carried the whole charter
and the five-command shell route is removed; and W98 declares no need on another workstream (the
assumption stood uncorrected).
