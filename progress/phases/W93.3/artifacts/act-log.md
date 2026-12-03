# W93.3 - act log (implement)

Done by: claude
Done on: 2026-12-03
Produced:
- `record/W93/W93.3-judgement.md` - the verdict table (15 rows), the operator's answer on S0140, and
  60 marked text blocks: title, detail, evidence and resolution for each of the 15 re-filed
  signals, each evidence and resolution block followed by its own `Proposed lines:` list; then the
  enact steps.
- `progress/phases/W93.3/artifacts/enact-driver.ps1` - ASCII, CRLF (its pin), reads the marked blocks
  and runs one enact step per call (`file`, `preview`, `push`, `resolve`, `target`), calling the
  wrapper in-process with hashtable splatting; `-PreviewDir` for scratch runs; `-NoClose` for
  scratch runs only.

Nothing was filed, pushed or resolved: the real signal store (187 files before and after), both
GitHub repos and `~/.keel/signals-target.txt` are untouched until enact.

## Self-checks run before this gate

- Structure (`selfcheck.py` in the machine-local phase scratch): 60 blocks; each of the 15 ids has
  title, detail, evidence and resolution; titles one line, 69 to 99 characters; no triple backtick
  inside a block; 0 non-ASCII bytes and 0 CR bytes in the document; each evidence and resolution
  block followed by a `Proposed lines:` list.
- C1 instrument: `awk -F'|' '/^\| S/'` over the document prints 15 rows whose first cells are the 15
  ids in order (the header cell reads `Old signal`).
- C4 (`c4_private.py`): 48 list entries checked, 0 hits; no user folder path; no machine name. The
  same script on `grounding.md`: 0 hits.
- C5 (`c5_runs.py`, eight-word runs of each old `detail` against that signal's whole section): first
  run 304 shared runs over 13 sections (repair sentences close to the old ones, quoted source text
  the old details also quoted, recorded instances in the old words); rewritten; second run 5 (S0162,
  S0169); rewritten; final run 0 in all 15 sections.

## Driver test in a scratch state home

`scratch-run.ps1` in the machine-local phase scratch: `USERPROFILE` pointed at a scratch home holding
copies of `machine-code.txt`, `project-codes.json`, `private-names.txt`, `signals-target.txt`, the 30
old records and W93.2's 14 re-filings; `KEEL_OUTWARD=block` in the process. Output in
`scratch-run-out.txt` there.

- `file` for each of the 15: exit 0, scratch ids S0188 to S0202.
- `preview -PreviewDir <scratch>` for each: exit 0, "preview MATCHES" and `FINDINGS: 0`, 15 of 15.
- `target` 1: exit 5, "30 reason(s)" (the 15 old records of this batch OPEN, and the 15 OPEN scratch
  re-filings holding no issue); scratch target file still `yasinkkhan/keel-records`. It read the 30
  ids and 29 records of phase W93.2 or W93.3 (14 + 15).
- `resolve -NoClose` for each: exit 0, 15 of 15.
- `target` 2: exit 5, 15 refusal lines, each "S01xx (phase W93.3) holds no issue"; scratch target
  file unchanged.
- Fake `issue` and `issueUrl` on `yasinkkhan/keel` written into the 15 scratch re-filings' scratch
  copies; `target` 3: exit 0, the wrapper printed "Report destination set: yasinkkhan/keel", and the
  scratch target file read `yasinkkhan/keel`.
- Artifacts folder after the run: 0 `push-preview-*` files; 15 in the scratch previews folder.
- `git status --porcelain` before and after: identical.

**One defect the scratch run found, repaired before this gate:** the first run's resolve of S0144
stopped at exit 4, because its own resolution text, echoed back by the wrapper, holds the words
"NOT closed". The driver now matches only the wrapper's own lines (`Issue #<n> NOT closed|commented`
at the start of a line), and, when `-CloseIssue` was given, requires one `Closed issue #<n> on
<repo>` line. The second run is the one summarised above.

**Stop path:** `stop-test.ps1` restored scratch S0139 to OPEN and ran `resolve -Id S0139 -NewId
S0188` with `-CloseIssue` under `KEEL_OUTWARD=block`; the wrapper printed `Issue #148 NOT closed:
Outward acts are blocked ...` and the driver exited 4. The real S0139 stayed OPEN.

An earlier draft of the scratch runner splatted an array into the driver, which binds `-Step` as a
value; it was refused at parameter binding before any step ran, and the runner was changed to
hashtable splatting.

## The judgement document's blob hash

`git hash-object record/W93/W93.3-judgement.md` at this gate: `57748a00abe3333e977c87add367c3d3c1a7dd4e`.

## Repair after verify round 1 (FAIL; iteration 2, trigger verify)

Applied to `record/W93/W93.3-judgement.md`:

- S0169 (C2): the 0.92.0 entry is lines 287-328; row and evidence now say so, with the dispatch
  bullet at 293-315 and the known limits from 304.
- S0140 (C6): the GitHub fresh-checkout sentence is now sourced: row and evidence cite
  `.github/workflows/suites.yml` line 35, `- uses: actions/checkout@v4`.
- S0164 (C6): "nothing reads the last release tag" is now measured: `grep -n -w -i -E` with the
  alternation of tag, tags and describe over `scripts/check-suite-docs.ps1` and `.githooks/pre-commit`
  printed no line (exit 1); control, the same over `scripts/keel-release.ps1`, printed lines 2, 26
  and 32. In the row and the evidence.
- S0141: "many gates" now "other gates, three of them on 2026-12-02 and 2026-12-03", as its evidence
  says.
- S0166: "every such planning phase warns" now "a planning phase that writes that line after verify
  is warned"; "fires on every correct run" now "fires on correct runs"; the evidence says five
  phases warned and a sixth did not, and that the 2026-12-01 instance was one warning naming five
  paths.
- S0163: title, detail and evidence no longer say "its owner"; a project "no longer worked on".
- S0139: "an empty folder" now "a folder that does not exist" (detail and evidence).
- S0173: the teaching search now reads `git grep -l -i teaching bfa5504 -- plan record` (exit 1),
  which holds whatever this document now contains.
- Three table cells (S0162, S0163, S0164) give their grep alternations in words, so no cell holds a
  pipe inside code.

Applied to `enact-driver.ps1`: the `push` step now refuses, sending nothing, unless `-NewId` is an
OPEN record of phase W93.3 and project `keel`, holding no issue, whose stored title equals the
approved title of `-Id`, with a saved preview in `-PreviewDir` holding the approved detail and
evidence and `FINDINGS: 0`.

Re-run after the repair: `selfcheck.py` 60 blocks, 0 non-ASCII, 0 CR, S0163 title 82 characters;
C1 awk 15 rows; C4 48 entries 0 hits; C5 0 shared runs in all 15 sections. Scratch run (same set-up):
15 filed (S0188 to S0202), 15 previews MATCH with `FINDINGS: 0`; `push -Id S0139 -NewId S0174`
refused by the driver at exit 2 (wrong phase, already holds issue #9, title not S0139's approved
title, no saved preview); `push` with the right id but no preview in the artifacts folder refused at
exit 2; `push` with the right id and preview passed the driver and was declined by the outward guard
at exit 90, the scratch record still holding no issue; target 1 exit 5 (30 reasons), 15 resolves
exit 0, target 2 exit 5 (15 "holds no issue"), target 3 exit 0 and the scratch target file
`yasinkkhan/keel`; 0 previews in the artifacts folder; `git status --porcelain` unchanged; real
store 187 files. Stop test: exit 4.

Blob hash after the repair: `778ae911412d7eb4ddcd7fa77a4fe08e77e087df`.

## Repair after verify round 2 (FAIL; iteration 3, trigger verify)

Applied to `record/W93/W93.3-judgement.md` only (the driver is unchanged):

- S0164 (C2): the control over `scripts/keel-release.ps1` prints 20 lines, not three - the round-1
  repair had read it through `head -3`. Row and evidence now say "20 lines, the first three 2, 26
  and 32", and the absence is taken over `.githooks/pre-push` too (still no line, exit 1).
- C6: unsourced sentences added, verbatim, to their drafts' `Proposed lines:` lists - S0169 (what is
  lost), S0164 (the intended comparison), S0165 (right once under way; wrong while planned), S0173
  (every skill read in full), and, on this session's own reading of every draft, S0139, S0140,
  S0144, S0161, S0162 (two), S0163 (two), S0166 and S0170. A script confirmed every quoted line is
  verbatim in its draft.
- S0166 (outside the rows): the detail no longer says the record gate asks every planning phase
  under an epic for the ledger pointer. It names the two writes keel asks for: the pointer a
  planning workstream's phase appends (`keel-run-phase/SKILL.md` lines 572-574), and a dated ledger
  amendment when a plan changes how an epic area reads (`keel-plan-epic/SKILL.md` lines 179-181).
  The W93.0 instance is described as that amendment (commit `f1ab938`). Row, evidence and
  resolution follow.

Re-run: `selfcheck.py` 60 blocks, 0 non-ASCII, 0 CR; C1 awk 15 rows; no pipe inside a code span in
a table row; C4 48 entries 0 hits; C5 0 shared runs in all 15 sections; scratch run as before (15
filed and matched, push guard exit 2, 2 and 90, target 5, 5, 0; 0 previews in the artifacts folder;
`git status --porcelain` unchanged; real store 187 files).

Blob hash after the repair: `70227d32715b36971789ba1da0bd45c70ea19c73`.


## Repair after verify round 3 (FAIL; cap reached; operator lifted it by two rounds, 2026-12-03 08:21, "B"; iteration 4)

Applied to `record/W93/W93.3-judgement.md` only (the driver is unchanged):

- S0171 (C2): row and evidence give the whole `git ls-files` output, three lines (`.gitattributes`,
  `cafe.md`, the quoted name); the evidence names all three staged files.
- S0173 (C2): the evidence lists all 10 SKILL.md files and the total; the row says "10 files, the
  largest keel-orchestrator at 1264, total 4028". Its last evidence line now states what the frozen
  records' decisions say (history removed from the product, each rule keeps a sentence or two of
  reason), and the row cites them (`W67_...md` lines 149-150, D3 and D4).
- S0165 and S0166 evidence: no internal work or phase id - the commit message is described, and the
  record gate entry is named by `progress/phases/<id>/gates/record/*.json`. A scan of the 60 blocks
  for `W<n>` or `E<n>` ids prints none. The rows keep the exact paths.
- S0169: row and evidence say the known limits are named "among others" and add the two they had
  left out (a project with no git tree; the verifier's own report).
- S0172: the detail says the first body for each project takes the lock and later bodies reuse the
  result; the evidence cites the cache at line 5108; "no line naming 89" now "no line naming exit 89
  or the code lock (line 43 names the version 0.89.0)", in row and evidence.
- S0141: the refusal reason is the one the old record gives (the reply read as consent the session
  gave on the operator's behalf).
- On this session's own audit of every evidence block for an output listed in part: none left (each
  list is whole, or says "the first three" or "among others").

Re-run: `selfcheck.py` 60 blocks, 0 non-ASCII, 0 CR; 30 `Proposed lines:` lists, no duplicate entry,
every quoted line verbatim in its section's texts (`fix9.py`); C1 awk 15 rows; C4 48 entries 0 hits;
C5 0 shared runs in all 15 sections; scratch run: 15 filed and matched with `FINDINGS: 0`, push guard
exit 2, 2 and 90, target 5, 5, 0, 0 previews in the artifacts folder, `git status --porcelain`
unchanged, real store 187 files.

Blob hash after the repair: `9f772465bdff5b1954178e7302f3230fec358748`.
