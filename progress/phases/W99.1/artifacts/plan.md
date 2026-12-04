# W99.1 - plan

Spec: `plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md`, section 5, phase
W99.1; decisions D3, D4, D5, D9. Grounding and investigation in this folder.

## Changes

1. **`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`**
   - `resolve-signal` arm, exit code (D3): a local `$rsCallFailed = $false` set before the
     `-CloseIssue` block; set `$true` in the comment `POST` failure branch (`if ($res.Code -ne 0)`,
     the `NOT closed: the closing comment could not be posted` line) and in the close failure branch
     (the `else` printing `NOT closed: $($res.Text)` and `The closing comment is posted.`). The arm's
     last line becomes `if ($rsCallFailed) { exit 99 }` then `exit 0`. The four no-call paths (no
     destination, gh not resolved, guard blocked, comment held for findings) never set it. Printed
     lines unchanged. A comment above the flag says why (the exit table's 99; `signals-push` and
     `signals-relink` do the same) and that the four no-call paths stay at 0.
   - `resolve-signal` arm, carried judgement (D4): `Save-ReadSha $rsIntoPath` before the existing
     `Read-Json $rsIntoPath`; in the terminal-write `else` branch, after `Write-GuardedJson $sp
     $sig` and the `->` line, when `$rsInto -ne ''`:
     - old record's judgements empty: print `  No judgement to carry: <old> holds none.`
     - new record's judgements non-empty: print `  <old>'s last judgement is NOT carried onto <new>:
       <new> holds <n> judgement(s) of its own.`
     - otherwise: copy every key of the old record's last judgement into an ordered map, append
       `carriedFrom = <old id>`, set the new record's `judgements` to that one entry,
       `Write-GuardedJson $rsIntoPath $rsIntoSig`, print `  <old>'s last judgement (<as>[, review
       <date>]) is carried onto <new>, marked carriedFrom <old>, so <new>'s review state reads it.`
     Not on a retry (the `$isRetry` branch never reaches this) and not on an instance fix.
   - `signals` row rendering: the `JUDGED` line gains a ` carried from <id>` suffix after the review
     suffix, only when the judgement stores `carriedFrom`; every judgement without it renders as
     before.
   - Help text, the two `resolve-signal` lines under the signals help: the REFILED line adds that the
     old signal's last judgement is carried onto a new signal holding none; the `-CloseIssue` line
     (or a new line beside it) says a comment or close that fails exits 99 after the resolution is
     recorded.
2. **`scripts/test-signal-judgement.ps1`**
   - `New-RecordGh`: one line directly before `'if "%1"=="issue" if "%2"=="close" exit /b 0'`,
     testing the close itself: `'if "%1"=="issue" if "%2"=="close" if exist "<dir>\closefail" exit
     /b 1'` (the gh folder, `$SjDir`). Conditioned on the close verb because the fake's `api`
     dispatch comes after the close line, so an unconditional flag line would fail the comment POST
     too (plan review round 1). Comment updated to say so. No flag file, no change for any existing
     row.
   - RF5: `$SjSetup5` requires `$SjF5.Code -eq 99` and the control `$SjMat.Code -eq 99`, messages
     updated (the D3 change applied to the one row that reached a failed comment; investigation
     section 1).
   - New rows in group REFILE (header comments at the file top and the group top updated):
     - **RF6 (C1)**: a REJECTED signal with an issue, detail holding FAILME, `-CloseIssue`: exit 99,
       `state` REJECTED, no `issueCommentedAt`, no `issueClosedAt`, output holds `NOT closed: the
       closing comment could not be posted`. Control: the same call on a second signal with a clean
       detail exits 0 and sets `issueClosedAt`. Discriminates on the exit code.
     - **RF7 (C2)**: flag file set; a REJECTED signal with an issue, clean detail: exit 99,
       `issueCommentedAt` set, no `issueClosedAt`, output holds `NOT closed:` and `The closing
       comment is posted`; flag removed, the same command re-run: exit 0, `issueClosedAt` set.
       Discriminates on the two exits.
     - **RF8 (C4)**: a fresh home; S1 judged DEPRIORITISED with `-ReviewOn` the day before the run;
       S2 with none. `resolve-signal S1 -As REFILED -Into S2 -Detail x`: S2 holds exactly one
       judgement, `as`, `reviewOn` and `detail` equal S1's last, `carriedFrom` S1; output says
       carried; `signals -Brief` prints `1 deprioritised signal(s) DUE for review`; `signals` lists
       S2's JUDGED line with `carried from S1`. Control: S2's judgement count read before the
       re-file is 0. Discriminates on S2's count.
     - **RF9 (C5)**: S3 judged DEPRIORITISED (past date), S4 judged CONFIRMED; re-file S3 into S4:
       S4 holds one judgement, `as` CONFIRMED, no `carriedFrom`; output says NOT carried because S4
       holds its own. Control: RF8's output says carried. Discriminates on the output.
     - **RF10**: S5 with no judgement re-filed into S6 with none: S6 holds no judgements, output says
       nothing to carry. Control: RF8's S2 holds one. Discriminates on the count.
3. **`CHANGELOG.md`**: a new entry `## marketplace 0.99.0 - 2026-12-04` above `## marketplace 0.98.0`,
   for `keel-workflow` 0.91.0: the exit 99, the carried judgement and its listing suffix, the two
   suite changes (RF5 and the new rows, the fake's flag), and **Corrections to earlier entries'
   known limits**: the exit-89 sentence (a refusal can follow a project code saved for another
   project in the same run, and its message names what was written) and the dispatch comparison's
   unseen case (a file created and deleted while the helper is out). No signal id, no issue number
   (validator section 18). The 0.96.0 and 0.92.0 entries untouched.
4. **`plugins/keel-workflow/.claude-plugin/plugin.json`** 0.90.0 -> 0.91.0;
   **`.claude-plugin/marketplace.json`** marketplace 0.98.0 -> 0.99.0 and `keel-workflow` 0.90.0 ->
   0.91.0 (D9).
5. **`README.md`, `ARCHITECTURE.html`**: `scripts/gen-suite-docs.ps1 -Write`.
6. **The spec**, `plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md` section 5:
   two dated `SUPERSEDED` lines, each naming investigation section 1 as where the measurement is.
   - Beneath **C1**: its sentence "Unmeasured as a run today: no row reaches either failure (`grep
     -n "NOT closed"` ...)" is wrong: REFILE row RF5 reaches the failed comment and asserts exit 0,
     and the baseline run at this phase's grounding passes it. **Replacement:** the verifier runs the
     new C1 row (RF6) and C2 row (RF7) against the wrapper as it was at `b59fc7a` (`git show
     b59fc7a:<wrapper path>` into the scratch folder, then `test-signal-judgement.ps1 -RefileOnly
     -AgainstWrapper <that copy>`), and each must FAIL there on its exit-code assertion (exit 0
     where 99 is required) while passing against the shipped wrapper. That run is the measured
     broken output; the grep for output text is not used.
   - Beneath **C3**: its "still reads exit 0 where it read it at `b59fc7a`" does not hold for RF5,
     whose setup and control call reach a refused comment and read 99 under D3. **Replacement:** RF5
     requires 99 on those two calls and still requires its middle call (a retry naming another
     signal) to refuse at 90 writing nothing; every other `-CloseIssue` row named in C3 is held to
     exit 0 as written.

7. **`reference/INDEX.md`**, rebuilt with `plugins/keel-project/skills/keel-project-context/wrappers/
   keel-index.ps1 -Write` after change 6, because the spec is an input of the index and
   `check-suite-docs.ps1` section 10 refuses a stale one.

Records written by the gates: this folder's artifacts.

## The eleven questions (`DESIGN-CHARTER.md`, "Applying this")

1. New thing (P12)? A record field, `carriedFrom`, on a judgement. Deepens the judgement trail and
   `refiledInto` already there; nothing else holds where a judgement came from. No verb, switch,
   gate or skill.
2. Duplicates a fact (P10)? The carried judgement copies the old one's verdict, date and text onto
   a second record. Yes, stated: D4 chose this over a count that reads through REFILED to the
   successor (one signal's review state in two records); the copy is marked with its origin, and the
   old record is terminal, so only the copy is read for review state.
3. Caches something fast (P9)? No.
4. Rule enforced only by prose (P4)? No: the exit code is the enforcement this repairs.
5. Escalates enforcement without a cited failure (P13)? No escalation; S0191 and S0204 are the
   cited failures.
6. Plugin hook (P14)? No.
7. A stage without its gates (P1, P3)? No.
8. Unmeasured claim about live state (P7)? The changelog's two sentences are read against the code
   (investigation section 5); C6 and C7 re-read them.
9. Tightens a contract an in-flight project satisfies (P24)? The exit code moves 0 -> 99 for a
   failed call only; the wrapper's own table already assigns 99 there, and no caller reads the code
   (investigation section 4). A record written before carries no `carriedFrom` and renders as
   before. Minor bump.
10. One project's signal as every project's (P25)? These are defects in keel's own wrapper, triaged
    CONFIRMED in keel (W97.1).
11. Known solved problem? Exit codes for a partial outward failure follow the wrapper's own table
    and its two siblings.

## Checks (spec section 5, W99.1-C1 to C9, copied by reference; the spec is the authority)

C1 and C3 carry the SUPERSEDED lines of change 6 once written; the verifier is given the
declaration, the line and the replacement. C9 is `post-enact`.

## Order of work

Wrapper, suite, run `-RefileOnly`, then the full signal and outward-guard suites; changelog;
manifests; `gen-suite-docs.ps1 -Write`; spec lines; line-ending byte check of every written file
against its pin; `keel-index.ps1 -Write` (change 7); stage the phase's files by path;
`check-suite-docs.ps1 -CommitGate`, which is then a reading of the tree to be committed. Any write
after that run (a repair) is followed by the rebuild and the gate run again.

## Risk

Low. A caller reading the exit code sees 99 where it saw 0 on a failed call. A copy that throws
mid-write after the old record is written leaves the old record REFILED and the new one without the
carried judgement, and a retry does not re-try the carry; the verb prints which outcome happened, so
a missing line is visible.
