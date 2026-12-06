# W99.4 - investigation

The facts the plan needs beyond grounding, each measured on this machine on 2026-12-06. The drafts
named here live in this machine's phase scratch folder (`dev/`), outside the repo; the repo's
scripts are unedited until the plan gate. Paths below are written relative to that scratch folder
or to the repo, never as a user folder.

Positive control: the same worktree experiment (section 1) run against the unedited repo wrapper
printed `project 'linkp'` and `linkp - exp`, the broken output, where the draft printed `mainp`; the
stamp census (section 3) run against the unedited wrapper printed `+09:00` and `Z` stamps in
`status`, where the draft printed neither; and the marked-site listing (section 4) found the eight
forms W99.0's census says the hook drops, among them `Write-UnpushedCommitsLine`'s, whose loop the
draft had lost and the listing's absence of it exposed (repaired before this was written).

## 1. A linked worktree (D13, S0193)

Instrument: `dev/exp-wt.ps1`, which builds a scratch git repo in `%TEMP%` with a scratch home, a
project with one workstream and phase and a declared repo `self` at `.`, commits it, runs
`share-progress`, commits again, adds a linked worktree with `git worktree add --detach`, and from
the worktree runs `resolve`, `repos`, `note-friction`, `git status --short` in both checkouts,
`status`, `status -Actionable` and `handoff`.

- **Unedited wrapper** (the repo's): `resolve` printed `project 'linkp' at '...\linkp'`; `status`'s
  header `linkp - exp`; the handoff file `Written: 2026-12-06T13:04:29` (bare) and
  `State revision: 2026-12-06T13:04:24-05:00`; `status -Actionable` exited 1 (no such parameter).
  The friction file landed in the worktree (`?? progress/phases/W1.1/friction/`), the main
  checkout's status was empty, and `repos` printed `...\linkp\.`: so the root half already holds,
  and only the name is wrong, as the spec's C2 says a repair must keep.
- **Draft wrapper**: `resolve` printed `project 'mainp' at '...\linkp'` and the line `this folder
  is a linked git worktree of the main checkout at '...\mainp': the project is 'mainp', the main
  checkout's, and what keel writes in the project folder lands in this copy.`; `repos` `...\linkp\.`;
  the friction file in the worktree only; `status`'s header `mainp - exp` with the worktree line
  under the root line; `status -Actionable` the worktree line and the uncommitted-files warning; the
  handoff `Written: 2026-12-06T17:59:03Z`, `State revision: 2026-12-06T17:58:56Z`.
- What the `.git` file holds: `gitdir: C:/.../mainp/.git/worktrees/linkp`, forward slashes, absolute;
  `GetFullPath` normalises it. A submodule's reads `gitdir: ../.git/modules/<name>` (relative), so
  the parent-leaf test (`worktrees`) is what tells them apart; a bare repository's worktree points
  into a folder not named `.git`, and is refused by the common-leaf test (out of scope, D13).

## 2. How `keel-index.ps1` records an entry (D13)

Read, lines 278-374: each entry is `### `<rel>`` then `<title>  (<bytes> bytes, modified
<yyyy-MM-dd>, sha <12 hex>)`, the sha the first 12 lowercase hex of the file's SHA-256. The inputs
hash at the top is over `rel:sha` lines only, so the date is not in it: keeping a recorded date
changes no hash, and the check mode (no flag) compares only that hash. The kept date is therefore
safe to take from the existing index whenever the sha for the same path is unchanged, which the run
re-measures from the file's bytes (P9: the date is re-checked against disk every run).

## 3. Stamps (D2, D14, S0183)

- **Census, a run of a different kind from W99.0's search**: `census/stamp-census.ps1` builds a
  machine-local and a shared fixture, rewrites every stored stamp to `+09:00` (state and signals) or
  `Z` (progress), and runs `status`, `status -Phase`, `tree`, `order`, `goal-coverage`, `signals`
  and `items`, keeping every line holding a stamp. Against the unedited wrapper (`census-before.txt`):
  `STALE - written at state revision 2026-12-06T12:06:21+09:00; state has since moved to
  2026-12-06T12:06:25.` and, shared, `1. [2026-12-06T12:06:41Z] q?`. Against the draft
  (`census-dev.txt`, 24 lines): every stamp line local and with no zone, e.g.
  `STALE - written at state revision 2026-12-06T03:57:26; state has since moved to
  2026-12-06T12:57:30.`
- **Writers**: `Now` is the one minting site (`grep -n "(Now)"` over the wrapper lists its
  callers); the progress writer converts through one function, `ConvertTo-SpValue`, which calls the
  stamp converter on every string, so the minted set (`$script:NowMade`) decides UTC for a new stamp
  and leaves a stored one as written.
- **The comparisons**: `Write-HandoffLine` compared the handoff's text stamp with `-ge` and judged
  STALE by `-ne` of two texts; `Write-SpHandoffLines` already compared instants; `clear-waiting`
  compared `Format-StateStamp` texts with `-gt`. Advisor 1 at W99.0 measured
  `'2026-12-04T11:00:00-05:00' -gt '2026-12-04T09:00:00-08:00'` True as text and False as instants.
- **The published lines**: `Format-IssueBody` printed `$($Sig.created)` and `Format-SightingComment`
  the sighting's `at`, as stored.
- **The one test that parses a stamp by exact form**: NEEDS-export's `ParseExact(..., 'yyyy-MM-ddTHH:mm:ss')`
  in `scripts/test-shared-progress.ps1`; the layout check there requires an offset (`$OffsetStamp`),
  and END-c1-shared-concluded expects one; `test-signal-judgement.ps1` builds its JUDGED and SEEN
  expected lines from the record's own `at`, so a local display moves them.

## 4. The lines `status` marks (D12, S0178)

Instrument: `grep -n "Say -Act"` over the draft wrapper, listed in full in `dev/act-sites.txt`
(52 print sites and one comment), read against W99.0 advisor 2's 73 status forms:

- Every form the hook passed: each `WARNING:` site in `status` and its helpers (binding, dispatch,
  order, workstream and phase needs, remote reading, uncommitted files, keel version, merge, order
  drop, patch rule, person, goal coverage, run order, ambiguous next), `STOP:` and its line,
  `OVERDUE:`, `CHASE:`, the three open-signal lines, and the unpushed reading's lines (`have NOT
  reached`, `COULD NOT REACH`, `is NOT on the remote`) through `Write-UnpushedCommitsLine`.
- The eight it dropped (advisor 2's forms 60, 61 and 64, the unpushed reading's git-not-found,
  outward-blocked and not-in-this-clone lines; 46, a need naming nothing on this copy, at both
  sites; 37, the missing brief; 49, the STALE line, with its handoff line, at both sites; 30, a next
  left unnamed by a merge; 69 to 71, items received).
- The three this workstream adds: both `CONCLUDED` lines, the patch-rule `WARNING:`, the worktree
  line.
- Read and left unmarked, to be answered in the delivery record: `note: next: is over everyone's
  phases ...` (informs about the shared view), `next: none named - the open work left has no place
  in the order` (the `WARNING:` lines above it are marked), `N/A census` (a census, not a finding),
  `waits on` a need that exists (the phase is simply held), the `-Phase` ledgers.

## 5. The hook today

Read, `scripts/keel-session-start.ps1` line 50: `-cmatch` over eight tokens. Run in this repo at
this session's start, it forwarded the uncommitted-files `WARNING:` and the open-signal line, and not
the `handoff:` / `STALE` pair `status` printed for the W99.0 handoff (status lines 33-34). The draft
hook runs `status -Actionable` and forwards every non-blank line.

## 6. `scripts/keel-release.ps1`

Read: it takes the version from `.claude-plugin/marketplace.json` (0.99.0, so `v0.99.0`), requires a
successful `suites.yml` run for HEAD's exact commit, refuses a tag that exists, and fast-forwards
`release`. No change needed. Consequence for the order of work: the release is cut from the code
commit itself, before the enact and delivery records are committed, since a records-only commit
starts no run and would leave HEAD without one.

## Questions resolved

Logged with `open-question` (re-surfaced at the human gate):

1. Whether `next: none named - the open work left has no place in the order` must be marked: no;
   the `WARNING:` lines that explain it are marked and print with it.
2. Whether the `CHANGELOG.md` 0.99.0 heading's date moves to the release day: yes, 2026-12-06, the
   day the release is cut.
3. Whether a stored offset stamp exported by `share-progress` is converted: no, a stored stamp
   with an offset is kept as written (D14: stored stamps stay); a bare one has no zone to keep and
   is written in UTC. **Corrected at plan review, round 1:** wrong. D14 exempts stamps already
   committed; a per-machine stamp never was, so the export, its first write into a committed file,
   puts every stamp in UTC. Logged again with the corrected answer.
