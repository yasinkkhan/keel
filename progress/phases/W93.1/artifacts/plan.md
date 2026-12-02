# W93.1 plan - keel gains a re-filed verdict

Spec: `plan/workstreams/W93_open-signals-re-checked-and-re-filed.md` section 5, phase W93.1. Checks
W93.1-C1 to C8 as the spec states them; this plan names how each is met.

## Changes

### 1. `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`

- **param block, `[string]$Into`**: its comment also names `resolve-signal -As REFILED -Into
  S<nnnn>`, the open signal the old one was re-filed as.
- **verb `'resolve-signal' {`**:
  - `Assert-Enum` on `-As` gains `REFILED`.
  - Before the store lock (nothing read or written yet): with REFILED, `-Into` missing refuses 95
    (a mandatory answer not supplied, the `-Addresses` precedent); `-Into` not shaped `S<nnnn>`
    refuses 90; `-Into` equal to `-Id` refuses 90. With any other verdict, a non-blank `-Into`
    refuses 90.
  - After the retry guard, still before any write: `-Into` naming no record refuses 94; on a first
    resolution, `-Into` naming a record not OPEN refuses 90; on a retry (record already REFILED,
    `-CloseIssue`), an `-Into` other than the stored `refiledInto` refuses 90 (a retry re-attempts
    the close; it does not change where the signal went); with `-CloseIssue`, an `-Into` record
    holding no issue refuses 90, telling the caller to push it first with `signals-push -Id`, so gh
    is never called and the old issue never points at nothing.
  - The terminal write adds `refiledInto` (the new signal's id) for REFILED only, beside `state`,
    `resolvedAs`, `resolution`, `resolvedAt`.
  - The closing comment for REFILED reads `Resolved as REFILED into <new id> (<new issue link>):
    <resolution>`; the other verdicts keep `Resolved as <verdict>: <resolution>` unchanged. The link
    is the new record's `issueUrl`, else `https://github.com/<repo>/issues/<n>` with the repo from
    `Get-SignalIssueRepo`.
  - A comment at the change saying why a fourth value is right here where `judge-signal`'s comment
    declined one: REFILED ends a signal, so it sits beside three verdicts that end one and asserts
    nothing the code does not do.
- **verb `'signals' {`**: the terminal line of a record carrying `refiledInto` reads
  `      REFILED into <id>: <resolution>` (read through `Get-Prop` with a default, so every stored
  record prints what it printed); one legend line is added: `REFILED into <id> = ended because the
  defect was re-filed as the signal named, which carries it on`.
- **no-argument help block**: two lines naming `resolve-signal -As REFILED -Into S<nnnn>`, its
  `-CloseIssue` comment and its refusal while the new signal has no issue.

### 2. `scripts/test-signal-judgement.ps1`

New group REFILE (`Invoke-RefileCases`), a new switch `-RefileOnly` to run it alone, its header
lines, and the entry calling it. Each row in its own scratch home (`New-RecHome`), with group
RECORD's fake gh (`New-RecordGh`, own log and bodies files). Ids parsed from output; the missing
signal is `S9999` (allowlisted in section 18 as a fixture meaning no record).

- **RF1 (C1)**: A REFILED into B with `-Detail x`: exit 0, A `state` and `resolvedAs` REFILED,
  `resolution` x, `resolvedAt` set, `refiledInto` = B, B still OPEN. Control: C REJECTED, no
  `refiledInto`. Discriminates on `refiledInto`.
- **RF2 (C2)**: each refusal against an OPEN victim, asserting exit code and the whole store's
  SHA-256 unchanged (`Get-StoreSha`) and the victim still OPEN: REFILED with no `-Into` (95);
  `-Into` with PROMOTED (+`-Addresses defect`), REJECTED, UNREPRODUCIBLE (90 each); `-Into` S9999
  (94); `-Into` the victim itself (90); `-Into` a REJECTED record (90); `-Into` malformed (90).
  Each paired with the same call minus the one varied thing, which succeeds.
- **RF3 (C3)**: A2 (issue on example/rec, the destination) REFILED into B2 (issue on
  **example/other**, a repo that is neither A2's nor the destination, as in real use where the old
  issue is on one repo and the new one on another) with `-CloseIssue`: exit 0, the comment body
  logged holds B2's id and `https://github.com/example/other/issues/<B2's number>`, and holds no
  `example/rec/issues/<B2's number>`, `issue close <A2's number> --repo example/rec` logged, A2
  `issueClosedAt` set. Positive control: a PROMOTED `-CloseIssue` on P2 logs a body `Resolved as
  PROMOTED: ...` holding no `into`. The fallback: A6 REFILED into B6, which holds an issue number
  and no stored link, logs a body holding `https://github.com/example/rec/issues/<B6's number>` (the
  destination, as `Get-SignalIssueRepo` falls back); control, B2's body above names example/other.
  Then A3 (issue) REFILED into B3 (no issue) with `-CloseIssue`: exit 90, store SHA unchanged, gh
  log gains no line at all (every line counted, `repo view` included); control, the RF3 call above
  gained lines.
- **RF4 (C4)**: `signals` in RF1's home: A's row's followers (`Get-RowFollowers`) hold a line
  starting `      REFILED into <B>: x`, and a legend line holds `REFILED into <id> =`; control,
  C's followers hold `      REJECTED: x` and no `into`. Asserted on text.
- **RF5 (retry)**: A5 (issue) REFILED into B5 (issue) with `-CloseIssue` and a detail holding
  FAILME, so the comment fails and the issue stays open; a retry naming another open signal refuses
  90, store SHA unchanged, no gh line; the retry naming B5 reaches gh (an `api` line logged).

### 3. Release chore (`CONTRIBUTING.md`)

- `CHANGELOG.md`: entry `## marketplace 0.98.0 - <date>`, `keel-workflow` 0.90.0 (minor: a widened
  contract, a new verdict), each claim about the verdict naming behaviour a REFILE row exercises
  (C8), no record id (section 18).
- `plugins/keel-workflow/.claude-plugin/plugin.json` 0.89.0 -> 0.90.0; `.claude-plugin/marketplace.json`
  keel-workflow 0.90.0 and marketplace 0.97.0 -> 0.98.0.
- `README.md` and `ARCHITECTURE.html` rebuilt with `scripts/gen-suite-docs.ps1 -Write`.

### 4. Records (project folder, not the patch)

This phase's artifacts under `progress/phases/W93.1/artifacts/`; at record, the spec append, the
W93.2 prompt and `reference/INDEX.md` rebuilt.

## Enact (after the human gate approves)

`scripts/keel-release.ps1` refuses at 2 on a working tree that is not clean (untracked files
included) and at 6 when HEAD has no successful suites run; this phase's own records sit in the same
tree, and a records-only commit on top of the code gets no run (`.github/workflows/suites.yml`
ignores `progress/**`). So, in this order:

1. Repair line endings by byte count; run `scripts/check-suite-docs.ps1` (C6).
2. One commit holding the code change, the release chore **and** every progress file written so far
   for W93.1 (artifacts, gates, questions, friction, run.json), staged by path. Its HEAD changes
   non-records paths, so the push gets a suites run.
3. Record the enact verdict's precondition answers (`-Reversible partial -Observable yes`), then push
   `main` (`env -u PSModulePath`, pre-push quick checks); settle with `git ls-remote origin
   refs/heads/main`.
4. Wait for that commit's run: `gh run list --workflow suites.yml --commit <sha>`, then
   `gh run watch <id> --exit-status`.
5. In a fresh clone of `origin` under the phase's scratch folder (clean tree, HEAD = the code
   commit), run `scripts/keel-release.ps1` (preview), show the preview, then `-Apply` from that clone.
   Its pre-push quick checks run there; the clone has no `progress` writes of its own.
6. Confirm: `git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.98.0`, all three
   the same sha (C7).
7. The enact and record writes land in a later records-only commit, which gets no run and needs none.

## How each check is met

| Check | Met by |
|---|---|
| C1 | RF1 rows; control: `-RefileOnly -AgainstWrapper <wrapper at 73a6740>` fails them |
| C2 | RF2 rows, store SHA compared |
| C3 | RF3 rows on the record fake's log and bodies |
| C4 | RF4 rows on rendered text |
| C5 | full suite: 0 failures, case count >= baseline + new rows; real-store `signals` summary line old vs new; Python per-state counts |
| C6 | `scripts/check-suite-docs.ps1` exit 0; control on a scratch copy without the CHANGELOG entry |
| C7 | post-enact: GitHub run and release tag, in the delivery record |
| C8 | verifier maps each CHANGELOG claim to a REFILE row |

## Charter, the eleven questions (P12 to P25)

1. New thing where deepening would do? No: a fourth value on an existing verb, an existing
   parameter reused, one new stored field. The new field is the minimum to record where it went.
2. Duplicates a fact? No: `refiledInto` is stored once, on the old record.
3. Caches something fast? No.
4. Rule enforced only by prose? No: every refusal is an exit code.
5. Escalates enforcement without a cited failure? The 90 on `-Into` with another verdict refuses a
   value the verb drops today (Q1), so a silently dropped answer is not read as an accepted one, the
   precedent the `-Addresses` refusal states. It is a tightening of an invocation that exits 0
   today, with no cited failure behind it: put to the operator (plan review round 1, finding 3),
   with the version bump it implies.
6. Plugin hook? No.
7. Lets a stage be reached without its gates? No.
8. Unmeasured live-state claim? No: readers enumerated (investigation Q2).
9. Tightens a contract an in-flight project satisfies? Only the `-Into` refusal on non-REFILED
   verdicts: no caller in this repo passes it (0 by `git grep`, control 22, investigation Q1, as
   corrected), calls typed in other sessions are not countable, and no stored record changes. Put to
   the operator with question 5.
10. Acts on one project's signal as every project's? No signal is acted on.
11. Known solved problem outside keel? Issue trackers mark a duplicate or moved issue and link the
    successor (GitHub's "closed as duplicate of"); this follows that shape inside keel's own store,
    and the closing comment carries the link because keel closes through the API.

## Plan review

Round 1 (fresh reviewer, 5 findings): F1 (gap) no enact section, and the release refuses at 2 and
6 with this phase's records in the tree: taken, "Enact" above. F2 (defect) RF3 put both issues on
one repo, so a link built from the old issue's repo would pass: taken, B2 on example/other and a
fallback row. F3 (escalate) the `-Into` refusal on the other verdicts is a tightening under charter
P24, and CONTRIBUTING calls a tightened contract major: to the operator. F4 (unmeasured)
investigation Q1's instrument could not see `-Into` after an `n`: re-taken with `git grep`, still 0
(control 22), corrected in place. F5 (escalate) the new issue's link carries the repo owner's
GitHub login in every REFILED closing comment: the link is what D1 (decided by the operator) asks
for; shown to the operator.

## Risks

A wrong guard could let a second call overwrite a terminal record; RF2 and RF5 assert the store
SHA unchanged on every refusal, and the existing retry rows still run.

## Operator answer (plan gate, 2026-12-02)

Finding 3: the operator approved option 1, "proceed with recommendation": keep the refusal of
`-Into` with the other three verdicts and ship as a minor release, `keel-workflow` 0.90.0. Recorded
as decision D9 in the spec's section 3. Finding 5 (the login inside the new issue's link) goes to
the operator with the change set at the human gate.
