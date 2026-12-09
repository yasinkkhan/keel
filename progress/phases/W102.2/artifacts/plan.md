# Plan - W102.2 (the state tool under PowerShell 7, the resolve line, clearing repos; the release)

Serves the spec's W102.2 block (`plan/workstreams/W102_six-open-defects-fixed.md`, section 5) and
decisions D1, D2, D3, D7, D8, D10, D12. Grounding: `grounding.md`; facts: `investigation.md`.
"The wrapper" is `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`.

## Changes

### 1. The wrapper

1. **The refusal (D2, D3), the first statement after `param(...)`**, inserted between the `param`
   block's closing `)` and `$ErrorActionPreference = 'Stop'`, with a comment above it:

   ```powershell
   # PowerShell 7 is refused here, before anything is read or written, whatever the verb. Its
   # ConvertFrom-Json hands a stored stamp over as a [datetime], so a write under it rewrote a
   # committed stamp in UTC. This stays the first statement of the script, so no verb runs
   # anything before it.
   if ($PSVersionTable.PSEdition -eq 'Core') {
       [Console]::Error.WriteLine("KEEL-STATE: keel-state.ps1 does not run under PowerShell 7 (this is PowerShell $($PSVersionTable.PSVersion)); it is written for Windows PowerShell 5.1. Nothing was read or written. Run the same command with powershell.exe: powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" <verb> ...")
       exit 90
   }
   ```

   The condition is `-eq 'Core'`, as D2 decides and D20 confirms (the operator's answer at this
   gate): PowerShell 7 is refused and nothing else is.
2. **The exit table (D3 as amended by D20):** the header line `90  bad argument, invalid id, or an
   attempt to change something immutable` becomes `90  bad argument, invalid id, an attempt to
   change something immutable, or a run under PowerShell 7` (wrapped to the table's width).
3. **The resolve line (D7):** in the `resolve-signal` arm, `Issue #$issueNum is still OPEN on
   GitHub. Re-run with -CloseIssue to close it, or close it by hand.` becomes `This command did not
   close issue #$issueNum and did not read its state on GitHub. Re-run with -CloseIssue to close it,
   or close it by hand.` (same `Say`, same two-space indent). No other line changes and no call is
   added.
4. **`revise-phase -Repos none` (D8):** in the `revise-phase` arm's `if ($Repos) { ... }`, after
   `$revNames = @(Split-Csv $Repos)`: when `$Repos.Trim() -eq 'none'` (case-insensitive, as
   `-Needs none` reads it) and `keel.json` declares no repo named `none` (read with
   `Read-ProjectConfig` and the same `-notcontains` test `Assert-ReposDeclared` uses), `$revNames`
   becomes `@()`. `Assert-ReposDeclared` (which returns at once on an empty list) and `Set-Prop $p
   'repos' $revNames` run as before, so the stored value is an empty list, the form `add-phase`
   without `-Repos` already stores. Nothing about which stages accept `-Repos` changes. A comment
   says why, in general terms.
5. **The help (D8):** one help line pair added after the `'revise-phase -Correction'` line:
   `'revise-phase -Repos <names|none>' replaces the repos a phase declares; none clears them, as
   -Needs none does, unless the project declares a repo named none, which it then names.`

### 2. The suites

1. **`scripts/test-shared-progress.ps1`**, two new groups after STAMP and before the modes, inside
   the block that runs with neither `-CodeOnly` nor `-FolderOnly`, and named in the header's group
   list:
   - **HOST.** One shared fixture built as STAMP builds its shared one (`New-Repo`, `init-project`,
     a goal, a workstream, `add-phase W1.1`, `share-progress`, committed); `phase.json`'s `created`
     set to `2026-03-04T05:06:07-05:00` with `Set-FixtureJson` and committed.
     - `HOST-pwsh-refused` (W102.2-C1): with `pwsh` found by `Get-Command pwsh -CommandType
       Application`, three calls inline, each `pwsh -NoProfile -ExecutionPolicy Bypass -File
       <wrapper> ...` under the fixture's home and machine (USERPROFILE, COMPUTERNAME set as
       `Invoke-K` sets them) and with `PSModuleAnalysisCachePath` pointed at a separate file in the
       scratch root, `ModuleAnalysisCache-pwsh` (investigation section 5): `revise-phase -Phase W1.1
       -Scope 'host, revised under pwsh'` exits 90, its output (stdout and stderr) names
       `powershell.exe`, `phase.json`'s SHA-256 is unchanged and `Get-WriteSnapshot` of the project
       and home is unchanged; `status -Path <dir>` exits 90; the wrapper with no arguments exits 90.
       Each of the three limbs also asserts the refusal's own message, not only the code (90 is
       shared by other refusals): the output holds `does not run under PowerShell 7` and
       `powershell.exe`.
       `-ExecutionPolicy Bypass` is added as every `powershell.exe` call in the suite has it, so a
       machine policy cannot stand between `pwsh` and the script.
       Without `pwsh`: a line `SKIP  HOST-pwsh-refused - pwsh was not found on PATH, so PowerShell 7
       was not run`, `$script:InconCount` incremented, no case counted, so `-Strict` keeps passing
       under 5.1 alone.
     - `HOST-powershell-CONTROL` (W102.2-C2): on the same fixture, first restored to its commit
       (`git checkout -- progress` in the fixture, then `phase.json`'s SHA-256 asserted equal to the
       committed one), so the control does not depend on what the `pwsh` calls did: `Invoke-K`
       (powershell.exe) runs the same `revise-phase -Phase W1.1` with a scope text of its own, `host,
       revised under powershell.exe`: exit 0, `created` reads `2026-03-04T05:06:07-05:00` and `scope`
       reads that text. Runs whether or not `pwsh` is found, after the `pwsh` calls, so both hosts run
       on one fixture. Under the wrapper at `2cb800d` the `pwsh` call rewrites `created`, the restore
       puts it back, and the control passes.
     - `HOST-refusal-first-statement` (C1's placement read): `ParseFile` on `$wtWrapper`; the end
       block's first statement is an `if` whose condition's text holds `PSEdition` and whose body's
       text holds `exit 90`, and the parse reports no errors. Under `-AgainstWrapper` at `2cb800d`
       it fails (that first statement is `$ErrorActionPreference = 'Stop'`).
   - **REPOS** (W102.2-C4, shared): on the same fixture, `add-repo -Name side -RepoPath .`, then
     `add-phase W1.2 -Repos side` and `add-phase W1.3 -Repos side`, committed.
     - `REPOS-shared-none-clears`: `revise-phase -Phase W1.2 -Repos none` exits 0;
       `progress/phases/W1.2/phase.json`'s `repos` is an array of 0 items (and the key is present);
       with `Write-Artifacts` and no repos (an `act-log.md`, no patch), the gates `ground`,
       `investigate`, `plan` through `Invoke-Gates`, then `implement` through `Invoke-K`, exits 0.
     - `REPOS-shared-declared-CONTROL`: W1.3, still declaring `side`, with the same artifacts (an
       act log, no patch): `implement` exits 96 and its message names `changes-<repo>.patch` (the
       declared-repo refusal, `needs at least one 'changes-<repo>.patch'`), not the missing phase
       folder or the act-log refusal. Shows the implement gate reads the stored list.
     `implement` goes through `Invoke-K`, not `Assert-K`, so under the old wrapper the case fails
     rather than stopping the suite.
2. **`scripts/test-ordered-plan.ps1`**, a new group REPOS after HOOK, before the `NOT RUN
   -RealProjects` line, its rows in `$rows` with `Set-RowsFailed` in its `catch`, named in the
   header's group list:
   - `REPOS-machine-none-clears` (W102.2-C4, machine-local): `New-Fx` (no git), `add-repo -Name
     side -RepoPath .`, a workstream, `add-phase W1.1 -Repos side`; `revise-phase -Phase W1.1 -Repos
     none` exits 0; `state.json`'s W1.1 `repos` is an empty array; with an act log and no patch,
     `ground`, `investigate`, `plan` then `implement` each exit 0.
   - `REPOS-machine-declared-CONTROL`: `add-phase W1.2 -Repos side`, the same artifacts, `implement`
     exits 96 with the declared-repo message (`changes-<repo>.patch`), as the shared control.
   - `REPOS-named-none-kept` (the third C4 row): a second fixture declaring `side` and a repo named
     `none` (both `-RepoPath .`), `add-phase W1.1 -Repos side`, `revise-phase -Phase W1.1 -Repos none`
     exits 0 and the stored `repos` is exactly `['none']`. Passes under the old wrapper too, as C4
     requires.
3. **`scripts/test-signal-judgement.ps1`**, group LINK, a new pair at the end of `Invoke-LinkCases`,
   with the header's "the link" paragraph extended by one clause:
   - `LINK8-resolve-without-closeissue` through `Add-Pair` (case, CONTROL, DISCRIMINATES; `LINK1`
     to `LINK7` are taken, read with `grep -o "Add-Pair 'LINK[0-9]*"`): case, a signal linked to
     `example/new` issue N (`Set-LinkedRecord`), `resolve-signal -As REJECTED -Detail 'resolved
     here only'` with no `-CloseIssue`: exit 0; a line naming `#N` matches
     `(?i)(not closed|did not close)`; no output line matches `(?i)\bopen\b`; the fake recorded no
     call, read as the **raw** log (`Get-GhLogLines`, every line, `repo view` included) holding the
     same number of lines before and after. Control, a second linked signal resolved the same way
     with `-CloseIssue`: exit 0; the raw log grew (by the visibility read `repo view ...`, the comment
     and the close), and `Get-NewLines` (which drops `repo view` lines) returns exactly the two
     lines `api --method POST repos/example/new/issues/<n>/comments ...` and `issue close <n> --repo
     example/new`. Discriminates: the two raw deltas differ.

### 3. The release (D1, D12)

1. `plugins/keel-workflow/.claude-plugin/plugin.json` `"version": "0.92.0"`.
2. `.claude-plugin/marketplace.json`: `"version": "0.100.0"`, `keel-workflow` `"version": "0.92.0"`.
3. `CHANGELOG.md`: a `## marketplace 0.100.0 - <date of the commit>` entry at the top, in the house
   form (a bold summary bullet for `keel-workflow` 0.92.0, the why, then a sub-bullet per change):
   the refusal under PowerShell 7 at exit 90 as a **tightening**, its measured failure in general
   terms (a write under PowerShell 7 rewrote a stamp already stored in a committed progress file
   into UTC, because PowerShell 7 reads a stamp as a date), and its migration (run the same command
   with `powershell.exe`, which the message prints); the resolve line; `revise-phase -Repos none`;
   and the suite rows. No workstream, phase or signal id (section 18).
4. `README.md` and `ARCHITECTURE.html` rebuilt with `scripts/gen-suite-docs.ps1 -Write`.

Nothing else changes. No file under `plugins/` other than the wrapper and `plugin.json` (D10).

## Order

1. Wrapper changes 1.1 to 1.5. 2. Suite rows. 3. Run the three suites (C8 counts), and the new rows
against a copy of the wrapper at `2cb800d` in the repo's layout (`git archive 2cb800d
plugins/keel-workflow scripts` into the scratch folder) with `-AgainstWrapper` - for the shared and
ordered suites the whole suite, for the signal suite `-LinkOnly` - to see the C1, C3 and the first
two C4 rows fail there and the third C4 row and the controls pass. 4. The release files and
`gen-suite-docs.ps1 -Write`. 5. `check-suite-docs.ps1 -CommitGate` with the phase's files staged. 6.
`changes-keel.patch` taken with `git diff HEAD` over the phase's paths.

## Checks

The spec's W102.2-C1 to W102.2-C9, unchanged (section 5 of the spec). C9 is `post-enact`. Two notes
the prompt makes, neither changing a check: `pwsh` here is 7.6.11, not 7.6.10; C9's control was
re-taken at grounding (`investigation.md` section 6).

## Enact

`scripts/keel-release.ps1` refuses an unclean tree (exit 2) and a HEAD with no green `suites.yml`
run of its own (exit 6), and a records-only commit starts no run. So the sequence keeps the tree
clean and HEAD on the code commit from the push to the cut:

1. After the human gate's approval is recorded, one commit holds the change and every record written
   so far (`progress/phases/W102.2/` and anything else the gates wrote), so the tree is clean; it is
   pushed to `main`. `git status --porcelain` is read empty before the push.
2. Nothing is recorded and nothing written in the project folder while GitHub's run goes (no gate,
   no friction, no dispatch).
3. The run is read with `gh run view <id> --json headSha,conclusion,createdAt,updatedAt`, and its
   log with `gh run view <id> --log`, searched for the `HOST-pwsh-refused` line: a `PASS` line
   means the runner has `pwsh` and ran the row, the `SKIP` line that it has none (C9's `pwsh` limb;
   the JSON fields cannot tell the two apart).
4. `git status --porcelain` empty again, then `scripts/keel-release.ps1` (preview, must exit 0 and
   name `v0.100.0`), and on the operator's word at that moment `scripts/keel-release.ps1 -Apply`.
5. Only then the enact record, the `enact` and `record` verdicts, the delivery record, the spec
   append, the index rebuild and the records commit and push.

Recorded `-Reversible partial -Observable yes`.

## Plan review round 1 (2026-12-09): 6 findings

1. The control depended on the case's write: it now restores the fixture first and uses its own
   scope text (HOST, above). 3. C9's `pwsh` limb is read from the run's log (Enact step 3). 4. The
   tree stays clean and HEAD on the code commit from the push to the cut (Enact). 5. The 90 and 96
   limbs assert their messages too (HOST, REPOS). 6. The pair is `LINK8`, and the raw and filtered
   log counts are named (LINK8, above).
2. **Escalated to the operator:** whether the refusal reads `PSEdition -eq 'Core'` (D2's words,
   decided by the operator) or `-ne 'Desktop'` (which also refuses a Windows PowerShell older than
   5.1, and makes D3's exit-table words exactly true). **Answered 2026-12-09: "A, refuse PowerShell
   7 only".** Recorded as D20 in the spec's Decisions, which also amends W102.2-C6's exit-table
   clause to "names a run under PowerShell 7". Items 1.1 and 1.2 above follow it; the
   `open-question` answer logged at investigate for `-ne 'Desktop'` is superseded by this.

## Checks as amended

W102.2-C6, by D20: "the wrapper's exit table line for 90 names a run under PowerShell 7" in place of
"names a host other than Windows PowerShell 5.1". Every other check is the spec's text unchanged.

## Risks

- A `pwsh` child sharing the 5.1 children's module analysis cache: avoided by its own path
  (investigation section 5). If GitHub's runner has `pwsh`, three `pwsh` starts are added to the run;
  their time is unmeasured until C9.
- A session that runs the wrapper from a PowerShell 7 prompt is now refused; the message names the
  command that works (the spec's Risk line).
