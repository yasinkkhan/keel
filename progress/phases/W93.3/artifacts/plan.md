# W93.3 - plan

Phase W93.3: the other 15 open signals re-checked and moved, then this machine's signal destination
switched. Actor agent; no declared repo, so the implement gate's artifact is `act-log.md`. Grounded
at bfa5504 (`grounding.md`); verdicts and the operator's answer on S0140 in `investigation.md`.

## Verdicts this plan carries out

15 re-filed: S0139, S0140 (narrowed: operator, 2026-12-03 06:34 -05:00, "proceed with
recommendation"), S0141, S0144, S0161, S0162, S0163, S0164, S0165, S0166, S0169, S0170, S0171, S0172,
S0173. None PROMOTED, REJECTED or UNREPRODUCIBLE.

## Changes

1. **New file `record/W93/W93.3-judgement.md`**, in the shape of `record/W93/W93.2-judgement.md`:
   - a header naming the commit its measurements were taken at, bfa5504, how to re-take them, and the
     flattened search script (W93.2's `flat.py`, copied to this phase's machine-local scratch folder);
   - **the verdict table**: columns `Old signal | What was run or read, and what it printed | Verdict`
     (the header cell does not begin with S); exactly 15 rows, each beginning `| S<nnnn> |`, ids in
     numeric order; no other table in the document has a row starting `| S` (C1's `awk -F'|'`);
   - **the operator's answer** on S0140, quoted with its date and time (C3);
   - **one section per signal**, `### S<nnnn>`, then `Kind: <kind>` (the old record's kind), then four
     fenced blocks, each preceded by a marker `<!-- text S<nnnn> title|detail|evidence|resolution -->`:
     title (one line, at most 100 characters), detail, evidence, then the draft's `Proposed lines:`
     list; then the resolution text and its own `Proposed lines:` list (C6 pairs each list with the
     text above it). The blocks are the only source of every text the enact steps send;
   - **the enact steps**, in D8's order (below), naming the driver and each block it reads.
2. **New file `progress/phases/W93.3/artifacts/enact-driver.ps1`** (ASCII, PowerShell 5.1), a copy of
   W93.2's driver with: the document `record\W93\W93.3-judgement.md`; `-Phase W93.3`; the 15 ids as
   the re-filed list and no rejected list; the block count check 4 x 15 = 60; the `naming` step
   removed (the name `keel` is already allowed, `signals-name` printing `name allowed since
   2026-12-03T05:54:10`); `resolve` for S0173 run without `-CloseIssue` (it holds no issue); a new
   step `-Step target` that runs `signals-target -Repo yasinkkhan/keel` and refuses, writing nothing,
   unless every one of the 30 ids of W93 has a record in the store and none is OPEN, at least one
   record has phase W93.2 or W93.3, and every OPEN record with phase W93.2 or W93.3 and project `keel`
   holds an `issue` and an `issueUrl` whose repo part equals `yasinkkhan/keel` exactly; it prints
   each refusal's reason. A new parameter `-PreviewDir` (default the artifacts folder) says where
   `preview` saves its file, so a scratch run never writes into the tracked phase folder. A resolve
   step's output is searched for `NOT closed` and `NOT commented`; either makes the step exit 4, a
   stop. It calls the wrapper in-process with hashtable splatting, as W93.2's does. Written at
   implement, tested at implement in a scratch state home (below), shown at the human gate, run only
   at enact.
3. **Signal store, GitHub and `~/.keel/signals-target.txt` at enact** (not at implement): 15 new
   signals filed in project `keel` with `-Phase W93.3`, each pushed to `yasinkkhan/keel`; 15 old
   records resolved REFILED, 14 with `-CloseIssue` on `yasinkkhan/keel-records`, S0173 without; then
   `signals-target -Repo yasinkkhan/keel`.
4. **Phase artifacts** under `progress/phases/W93.3/artifacts/`: `act-log.md` (implement),
   `verify-report.md` (verifier), `enact-record.md`, `delivery-record.md`, and the 15 previews
   `push-preview-<new id>.txt` saved at enact. `enact-record.md` anchors the approved texts by the
   judgement document's git blob hash (`git hash-object record/W93/W93.3-judgement.md`) taken at the
   human gate and re-taken before the first enact step (they must be equal, or enact does not start),
   plus a SHA-256 per text; and it carries each act's output and exit code.
5. **At record:** no next prompt (W93.3 is the last phase); W93.3's delivery record appended to the
   spec's section 5 and the spec's status line updated; `reference/INDEX.md` rebuilt; local
   commit(s), reported. `delivery-record.md` answers `Docs impact: none`, `Remaining phases: no
   phases remain`, and each post-enact check C7, C8, C9 and C10 by id with the observation that
   settles it (or `still INCONCLUSIVE` with the reason); the next event is W93's close-out.

## How the drafts are written

- **New words** (C5): each detail and evidence is written fresh from this phase's measurement at
  bfa5504, never copied from the old record; C5's eight-word-run script (W93.2's `c5_runs.py`) is run
  by this session on every draft before the implement gate, and again by the verifier.
- **What a draft says:** the defect as it stands at bfa5504 - no earlier workstream or phase ids, no
  other project's name, no path outside this repo except `~/.keel/...` with the tilde. An instance on
  record may be described without its ids (as W93.2's drafts did: "Instance on record, <date>: ...").
  Evidence names files by repo-relative path and line, the command run and what it printed. S0140's
  draft states only what still stands (operator, question 1): a local run of the suite, alone or
  through `check-suite-docs.ps1 -Strict`, rewrites the clone's `core.hooksPath`; the release route is
  not claimed.
- **Names no person, credits nothing to anyone** (C6); a suggested repair is phrased as a possible
  shape and listed under `Proposed lines:`, with every other line that cites no source in the row.
- **ASCII only, no triple backtick** in any text; titles one line, at most 100 characters. The
  implement-gate self-check counts non-ASCII bytes and triple backticks in every text (requires 0)
  and checks each title's length.
- **Private names** (C4): W93.2's `c4_private.py` run over the document before the implement gate.
  S0163's old evidence names five other projects and a user folder; its draft names none.
- **Resolution texts:** one or two sentences: re-checked at bfa5504 on 2026-12-03 and still live (in
  short, with the line or count that shows it), carried on by a new report in new words in the public
  repository. The wrapper prefixes `Resolved as REFILED into S<nnnn> (<link>): ` on the closing
  comment; S0173's resolution is stored only (no issue, no comment).

## Test in a scratch state home (at implement)

`USERPROFILE` pointed at a scratch home under this phase's machine-local scratch folder, holding
copies of `machine-code.txt`, `project-codes.json`, `private-names.txt` and `signals-target.txt`, and
a `signals/` seeded with copies of the 30 old records of W93 and W93.2's 14 re-filings S0174 to
S0187, so scratch filings take S0188 upward (the ids enact will take, absent other filings) and the
target guard sees a full population. **What keeps the scratch run off GitHub:** `KEEL_OUTWARD=block`
set in the runner's process, which the wrapper's outward guard reads before any `gh` write
(`Test-OutwardBlocked`) - not a missing target file, since the driver passes `-Repo yasinkkhan/keel`
and `-Repo` overrides the file. A preview is local and not guarded. `push` is never run in scratch,
and `resolve` is run there only without `-CloseIssue`. Every preview is saved with `-PreviewDir`
pointing at the scratch folder, and the run ends with a listing of the artifacts folder showing no
`push-preview-*` file.

Steps: `file` for each of the 15; `preview` for each (each must print the match line and
`FINDINGS: 0`); `target` (expected: refused on the OPEN clause, scratch target file unchanged);
`resolve` of all 15 scratch old records REFILED into their scratch re-filings without `-CloseIssue`
(the driver run with a scratch-only switch `-NoClose` that drops `-CloseIssue`, used in no enact
step); `target` again (expected: refused on the issue clause, since the scratch re-filings hold no
issue; scratch target file unchanged); then a fake `issue` and `issueUrl` on
`yasinkkhan/keel` written into each scratch re-filing's scratch copy, and `target` a third time
(expected: runs, and the scratch home's `signals-target.txt` reads `yasinkkhan/keel`). A guard that
matched no record would pass the second run; the third shows the pass path. Output saved in the
scratch folder and summarised in `act-log.md`.

## The human gate

Shown in one place: the judgement document (every text in full, with its `Proposed lines:` list), the
driver and the exact sequence of driver steps, the scratch test's result, the verify report and the
question ledger. **Two questions, one at a time:** first approval of the 15 re-filings and their
resolution texts; then, as its own question (D4, prompt step 3), the destination switch - after which
every project on this machine sends its reports to the public repo. A draft the operator turns down
or asks to change is not filed: a human iteration, the draft rewritten, a verify round on the changed
document, put again. If the operator declines the switch, enact stops after the resolutions and the
delivery record says C10 is unmet.

## The enact order (D8)

Each step is one driver call, run in this order, its output and exit code appended to
`enact-record.md` before the next runs.

1. For each re-filed signal, in the table's order:
   a. **file**: `signal -Kind <kind> -Phase W93.3 -Title <title> -Detail <detail> -Evidence <evidence>`;
      read the new id it prints.
   b. **preview**: `signals-push -Id <new id> -Repo yasinkkhan/keel`, saved to
      `push-preview-<new id>.txt`; passing form: the three texts match, whitespace-normalised, and the
      preview prints `FINDINGS: 0`; stopping form: any mismatch, or `FINDINGS: <n>` with n above 0.
   c. **push**: `signals-push -Id <new id> -Repo yasinkkhan/keel -Apply`; read the issue number.
   d. **resolve**: `resolve-signal -Id <old id> -As REFILED -Into <new id> -Detail <resolution>
      -CloseIssue` (S0173: without `-CloseIssue`).
2. **target**: `signals-target -Repo yasinkkhan/keel`, last, only after the driver's own check that
   none of the 30 is OPEN and every W93.2 and W93.3 signal holds an issue.
3. Never `signals-push` without `-Id` (D4); nothing new is pushed to `yasinkkhan/keel-records` (D5):
   S0166's pending sighting is not posted, since only the new signal is pushed and it holds no
   sighting.

**On a stop at 1b, or any step exiting non-zero:** nothing further runs, the target step included.
The enact record states the step, the new signal's id if one was filed, and its old record (still
OPEN); the operator is shown the filed record and the preview and asked what happens to them. Two
routes are put: repair the cause and push (when the stored text equals the approved text and only
the push was held); or end the new record REJECTED without `-CloseIssue` and file again from the
approved text. **The second route's cost is said in the question:** the REJECTED record never holds
an issue, so C10's clause "every signal filed in W93.2 and W93.3 holds an issue" can then never be
met as written, and the delivery record says so; the driver's target guard reads only OPEN records,
so the switch itself can still run.

**A resolve step that does not finish its outward half:** the wrapper exits 0 and prints `NOT closed`
(the close or the comment failed) or `NOT commented on or closed` (the closing comment was held on an
outbound finding). The driver searches each resolve step's output for `NOT closed` and `NOT
commented` and exits 4 on either, and nothing further runs. For a failed close or comment the retry
is the same call. For a held comment, the finding and the comment text are shown to the operator,
whose answer alone can supply `-Clearance '<why it may be published>'`; until it is given, the old
issue stays open and C8 is unmet.

## Checks (copied from spec section 5, phase W93.3)

- **W93.3-C1** - verdict table: one row per id of the 15 by first cell, no other id in a first cell,
  each naming a command or file and what it printed, and one of the four verdicts; `awk -F'|'` over
  rows starting `| S`, compared with the list and with the store's records in that range.
- **W93.3-C2** - each row's measurement re-takes at bfa5504 as the row says.
- **W93.3-C3** - each row departing from its premise (S0140) quotes the operator's answer with date
  and time, earlier than `progress/phases/W93.3/gates/implement/*.json`'s `at`.
- **W93.3-C4** - private-names script: no entry, user folder path or machine name in the document.
- **W93.3-C5** - no eight-word run of an old detail in its draft.
- **W93.3-C6** - each draft and resolution text has its own `Proposed lines:` list; no unsourced line
  omitted; no person named or credited.
- **W93.3-C7** - post-enact: published titles, bodies and closing comments hold the approved text.
- **W93.3-C8** - post-enact: the 15 old records terminal (REFILED), issues CLOSED where held, each
  naming an OPEN new signal of project `keel` with an issue on `yasinkkhan/keel`.
- **W93.3-C9** - post-enact: S0173 still has no `issue`, S0166's fourth sighting still no
  `commentUrl`, both terminal; no issue created on `yasinkkhan/keel-records` on or after the enact
  date (`gh` exit 0).
- **W93.3-C10** - post-enact: `signals-target` prints `yasinkkhan/keel`; none of the 30 OPEN; every
  W93.2 and W93.3 signal holds an issue; `signals-target.txt`'s modification time later than the
  latest `resolvedAt` of the 30.

**How the repo clauses are read** (the instrument, the checks' text unchanged): `yasinkkhan/keel` is
a substring of `yasinkkhan/keel-records`, so every repo clause is an exact comparison - C10's first
clause by the trimmed content of `~/.keel/signals-target.txt` equal to `yasinkkhan/keel` (and the
bare `signals-target` line read in full), C8's and C10's issue clauses by the owner/name part of each
`issueUrl` (`github.com/<owner>/<name>/issues/<n>`) equal to `yasinkkhan/keel`. The verifier brief
says so.

## Risks

- Public text (high): C4, C5, C6 and the push findings check bound it; every text approved at the
  human gate before anything is filed.
- The destination switch reaches every project on this machine: after it, `signals-push` from any
  project previews against the public repo. The findings check and the preview still hold every
  report back until `-Apply`; the switch can be changed back with `signals-target -Repo` or `-Clear`.
- A push that succeeds and a resolve that fails leaves an old record OPEN; the driver's target step
  refuses while any of the 30 is OPEN, so the switch cannot run past it.

## Plan review round 1 - findings and what changed

One fresh reviewer, 8 findings (iteration 1, trigger plan). Every finding accepted:

1. *Scratch guard misdescribed: `-Repo` overrides the missing target file; the scratch home is not
   under TEMP* - re-taken: `Get-SignalsDestination` returns `-Repo` first, `Test-OutwardBlocked`
   blocks on `KEEL_OUTWARD=block` or a home under TEMP. The scratch runner sets `KEEL_OUTWARD=block`.
2. *Scratch previews land in the tracked phase folder* - the driver gains `-PreviewDir`; scratch
   previews go to scratch, and the artifacts folder is listed after the run.
3. *A held closing comment prints `NOT commented on or closed`, not `NOT closed`* - the driver stops
   on either; a held comment goes to the operator for `-Clearance`.
4. *The REJECTED recovery makes C10 unmeetable* - its cost is now stated in the question, and the
   target guard reads OPEN records only.
5. *Substring match in C8 and C10* - every repo clause is an exact comparison, stated above.
6. *Approved-text anchor uncommitted* - the anchor is the document's git blob hash, taken at the
   human gate and re-taken before enact.
7. *Target guard's issue clause untested* - the scratch test now runs target three times: OPEN
   refusal, issue refusal, pass.
8. *Delivery-record answers unnamed* - item 5 names `Docs impact`, `Remaining phases` and C7 to C10.
