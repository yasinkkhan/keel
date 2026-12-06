# W99.4 - plan

Spec: `plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md`, section 5, phase
W99.4; decisions D2, D9, D12, D13, D14. Grounding and investigation in this folder. `keel-workflow`
stays 0.91.0 and the marketplace 0.99.0, both not yet released, so the wrapper's changes go under
the existing `## marketplace 0.99.0` entry; `keel-project` goes to 0.4.10 for `keel-index.ps1`.

The phase is large (three repairs and the release) but not split: the three repairs share the
wrapper's `status` arm and its stamp helpers, and every one of them is drafted and measured in
scratch already (investigation, sections 1 to 4). The release is the last act and waits for the
operator's word.

## Changes

1. **`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`** (CRLF, kept CRLF)
   - **Worktree (D13).** A new `Get-WorktreeMain`: reads the folder's `.git` when it is a file,
     takes `gitdir: <path>`, resolves it, and returns the main checkout (the parent of the `.git`
     folder above `worktrees/<name>`) only when the parent leaf is `worktrees` and the common leaf is
     `.git`; else `$null`. No git process. `Resolve-Project` names the project by the main
     checkout's leaf there, keeps the root at the worktree, and returns `Worktree`. A new
     `Get-WorktreeLine`; `resolve` prints it and adds `worktreeOf` to `-Json`; `status` prints it
     beneath its root line, marked actionable. The function's comment names its copy in
     `keel-index.ps1`.
   - **Stamps (D2, D14).** `Now` returns `yyyy-MM-ddTHH:mm:sszzz` and records each stamp it makes
     in `$script:NowMade`. New helpers `Get-StampInstant` (bare, offset, Z, a [datetime]),
     `ConvertTo-UtcStamp`, `Format-LocalStamp`, `Format-LocalDate`. `Add-SpOffset` becomes
     `ConvertTo-SpStamp`: a stamp this run made or a [datetime] goes to UTC with a Z; any other
     stamp read from a progress file, bare or not, is returned as written (amended at verify round
     1, which found a bare stamp in a committed file rewritten, against D2 and D14's "stored stamps
     stay as written"; row `STAMP-c5-bare-progress-kept`). While `share-progress` exports a
     per-machine state (`$script:SpUtcAll`), every stamp goes to UTC, bare or with an offset: a stamp kept only on this machine was never committed, so the export is its
     first write into a committed file, which D14 puts in UTC. `Get-SpInstant` reads through
     `Get-StampInstant`. The handoff verb writes `Written:` and `State revision:` in UTC with a Z.
     The issue body's `| Filed |` line and the sighting comment's `| Seen |` line go through
     `ConvertTo-UtcStamp`.
   - **Instants.** `Write-HandoffLine` picks the newest handoff and judges STALE by instant;
     `Write-SpHandoffLines` judges STALE by instant; `clear-waiting` takes the latest gate by
     `Get-SpTicks`.
   - **Local display.** Every printed stored stamp through `Format-LocalStamp` or
     `Format-LocalDate`: `status` (STALE lines, revised needs, binding and dispatch times, `-Phase`
     ledgers, the CONCLUDED date), `tree` (correction, close, abandon, reword dates), `signals`
     (INSTANCE FIXED, JUDGED, SEEN), `signals-name`, `items`, `record-verdict`, `handoff`,
     `dispatch-open`, `dispatch-close`, the cap history, and the refusal messages naming a time.
     `dispatch-close` keeps the entry's `at` as the stamp and shows the local form in its text.
   - **`status -Actionable` (D12).** A `[switch]$Actionable`; `Say -Act` marks a line; with the
     switch every unmarked `Say` and the phase table's `Write-Output` lines are suppressed. Marked:
     the forms of the closed list in W99.4-C9 (investigation, section 3, lists each site).
   - Help text: three lines on `-Actionable`, the worktree and stamps.
2. **`plugins/keel-project/skills/keel-project-context/wrappers/keel-index.ps1`** (CRLF, kept CRLF)
   - The same `Get-WorktreeMain`; `Resolve-Project` takes the main checkout's leaf as the slug.
   - Before `-Json` and `-Write`, the existing `reference/INDEX.md` is parsed for `### `path`` and
     `(N bytes, modified D, sha H)`; an entry whose sha is the recorded sha for the same path keeps
     the recorded date.
3. **`scripts/keel-session-start.ps1`** (CRLF, kept CRLF): runs `status -Actionable` and forwards
   every non-blank line; the `-cmatch` word list and its comment go; the header and the signals
   comment are reworded to match.
4. **`scripts/test-shared-progress.ps1`**: the layout rule accepts a Z stamp; NEEDS-export compares
   the need's stamp as an instant; END-c1-shared-concluded expects UTC; END-c2-hook-quiet becomes
   END-c2-actionable; new groups WT (C1 to C4) and STAMP (C5, C14, C15); header text. STAMP holds
   `STAMP-c5-export-utc` (a per-machine state with offset stamps, exported: every stamp in the
   progress files in UTC, none with an offset) and `STAMP-c15-status-progress-local` (C15's stamp
   `2026-12-04T17:05:20Z` as a need's `at` in a progress `phase.json`, shown by `status` in local
   time), beside the handoff and `tree` rows. `WT-c4-index-identical` is C4 in a scratch repo, a
   fixture beside the check, not the check itself (see Checks).
5. **`scripts/test-ordered-plan.ps1`**: seven ACT rows after the HOOK rows (C8); header text.
6. **`scripts/test-signal-judgement.ps1`**: rows ZONE (C6); the JUDGED and SEEN expected lines in
   local time; header text.
7. **`CHANGELOG.md`**: the 0.99.0 entry, dated 2026-12-06: the `keel-workflow` 0.91.0 lead and its
   reasons gain the three repairs; six sub-bullets (worktree, stamps, instants, local display,
   `-Actionable`, suites) and the known limits; the CONCLUDED bullet and its END suite line
   corrected (the hook now forwards those lines); new bullets for `keel-project` 0.4.10 and
   `scripts/keel-session-start.ps1`.
8. **Versions**: `plugins/keel-project/.claude-plugin/plugin.json` and
   `.claude-plugin/marketplace.json` `keel-project` 0.4.9 to 0.4.10. Nothing else.
9. **Inventories**: `README.md` and `ARCHITECTURE.html` with `scripts/gen-suite-docs.ps1 -Write`.
10. **Phase progress**: this folder's artifacts (`grounding.md`, `investigation.md`, `plan.md`,
    `changes-keel.patch`, `verify-report.md`, `enact-record.md`, `delivery-record.md`) and every file
    the wrapper writes under `progress/phases/W99.4/` (`run.json`, `gates/`, `questions/`,
    `friction/`, and any other folder a verb adds), committed in two commits (Order of work, step 7).

## Order of work

1. Grounding suite runs on the unedited repo (done; `grounding.md`).
2. Copy the drafted scripts from this machine's phase scratch `dev/` into the repo; confirm CRLF
   counts equal line counts and no non-ASCII byte, per file.
3. Run the three changed suites, then all thirteen; each must exit 0 with its count at least its
   grounding count. Re-run the stamp census against the repo wrapper.
4. CHANGELOG, versions, `gen-suite-docs.ps1 -Write`, then `gen-suite-docs.ps1` without `-Write`
   (no drift).
5. Patch with `git diff HEAD -- <product files>` into `changes-keel.patch` before anything is staged.
6. `check-suite-docs.ps1 -CommitGate` with the phase's files staged.
7. Verify (fresh verifier), then the human gate. `keel-release.ps1` refuses a tree with any changed
   or untracked path (exit 2) and a HEAD that is not the remote's main (exit 4), and a records-only
   commit starts no GitHub run, so the release is cut from the code commit with nothing written
   between:
   1. The code commit: the product files, the inventories and everything under
      `progress/phases/W99.4/` as it stands after the human gate. `git status --porcelain` empty.
   2. Push main; `gh run list --workflow suites.yml --commit <sha>`, then `gh run watch` to
      `success`.
   3. `keel-release.ps1` preview, shown to the operator; `-Apply` only on their word. No wrapper
      verb runs between step 1 and here, so the tree stays clean.
   4. At once, before anything else is committed: `git ls-remote origin refs/heads/main
      refs/heads/release refs/tags/v0.99.0` (C13: one sha three times) and the run's conclusion for
      main (C12), both written into `enact-record.md`.
   5. Only then `record-verdict -Gate enact`, so the enact gate is recorded after the act and never
      in the code commit; C4 re-run as written from a fresh worktree at the code commit; the
      delivery record, `-Gate record`, the spec append, the index rebuild, the handoff, and the
      records commit, pushed. That commit moves main past `release`, which C13's reading in step 4
      precedes.

## Checks

W99.4-C1 to C15 as the spec's section 5 states them; C12 and C13 are `post-enact`.

C4 names "a fresh linked worktree of this repo at the phase's commit", and that commit does not
exist until enact. At verify the verifier runs C4 from a fresh linked worktree at HEAD with
`changes-keel.patch` applied (the content the code commit will hold for every file `keel-index.ps1`
reads; the records are not in the index's input until the record gate), against the main checkout's
`reference/INDEX.md`, with `cmp`, and says in its evidence that it ran on the patch, not on the
commit. After the code commit, C4 is re-run as written from a worktree at that commit, and the
delivery record quotes it. The suite row `WT-c4-index-identical` is a fixture beside the check.

C15 maps to `STAMP-c15-status-progress-local` (the stamp in a progress file, as the check says),
with `STAMP-c15-status-local` (the same stamp in a committed handoff) and `STAMP-c15-tree-local`
beside it.

## Charter questions (DESIGN-CHARTER.md, "Applying this")

1. New thing where deepening would do? One switch (`-Actionable`) on an existing verb, and helpers
   inside the wrapper; no new verb, file or artifact. No.
2. Duplicates a fact with a home? It removes one: the hook's word list duplicated which lines
   matter; the mark now sits at each print site. `Get-WorktreeMain` is copied into `keel-index.ps1`,
   because the two scripts share no module; each copy names the other. Yes, stated.
3. Caches something fast in a file? The index keeps a recorded date only while the file's sha is
   unchanged, which the same run re-measures. No.
4. A rule enforced only by prose? No; each rule is in code and a suite row.
5. Escalates enforcement without a cited failure? No escalation: the hook still never blocks.
6. Adds a plugin hook? No; it changes the repo's session-start script.
7. Lets a stage be reached without its gates? No.
8. Unmeasured claim about live state? The CHANGELOG states behaviour the suites measure; C10 reads it.
9. Tightens a contract an in-flight project satisfies? No: stored stamps stay as written and every
   reader accepts bare, offset and Z (C5); the layout rule widens to accept Z. An export writes new
   committed files, so its stamps in UTC rewrite nothing stored.
10. Acts on one project's signal as every project's? The three signals are keel's own defects, in
    the tool every project runs; nothing is project-specific.
11. Known solved problem outside keel? ISO 8601 with a zone, and UTC for exchanged data, is the
    standard practice this adopts; git itself records a linked worktree in the `.git` file read here.

## Risks and what is not done

- A project whose `keel.json` sits below the top of a worktree is named by its folder (spec scope).
- The lines left unmarked by C9's list, found by reading, are noted in the delivery record.
- The release is irreversible and waits for the operator's word (D9).

## Plan review

Round 1 (fresh reviewer, dispatch "plan reviewer round 1"; the close named no path) returned 7
findings, recorded as iteration 1 (trigger plan), each resolved here and in the drafts:

1. (escalate) An export kept a stored offset stamp in committed files, which D14 forbids: a
   per-machine stamp was never committed. Resolved by following D14, which needs no decision
   changed: `share-progress` puts every stamp into UTC (Changes 1), row `STAMP-c5-export-utc`, the
   CHANGELOG's known limit removed and a sentence added. The investigation's third logged question
   answered the other way; a correcting question is logged.
2. (defect) The enact order did not keep the tree clean for `keel-release.ps1`, nor say when enact
   is recorded or C13 read. Resolved in Order of work, step 7.
3. (defect) C4 names the phase's commit, absent at verify. Resolved in Checks.
4. (gap) C15's row put the stamp in a handoff, not in progress. Row
   `STAMP-c15-status-progress-local` added.
5. (defect) The CHANGELOG's hook bullet ran into the next bullet. Newline restored.
6. (defect) The CHANGELOG said no `next:` line is marked, and its list missed the `waits on` line
   naming nothing. Both sentences corrected against the dev wrapper's `Say -Act` sites.
7. (defect) The wrapper's `Get-WorktreeMain` did not name its copy. A comment line added.

The scratch files the reviewer wrote are in its own scratch folder, `review-1/` (`cl.diff`,
`tsj.diff`, `tsp.diff`, `wrapper.diff`), left in place.
