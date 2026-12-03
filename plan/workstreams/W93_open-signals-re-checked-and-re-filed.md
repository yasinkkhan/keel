# W93 - Open signals re-checked and the live ones re-filed

**Status: DELIVERED 2026-12-03 - closed out; every phase delivered.** · **Created:** 2026-12-02 · **Last updated:** 2026-12-03

**Parent:** E3
**Goals:** G3, G4
**Repos:** keel
**Source:** E3 ledger row 5 (`plan/epics/E3_one-public-repo.md`) with E3 D4 and D5, and the handoff
`plan/handoffs/p-3f0f-run-w93-0-plan-w93-the-open-signals-re-checked-a.md`; planned at W93.0.
**Related:** W92 - started keel's fresh project in this repo, which W93 needs; W95 - archives the old
records repo, and waits on W93 so every old issue is closed while that repo is writable.

<!-- keel:phases W93.1,W93.2,W93.3 run=W93.1,W93.2,W93.3 -->

---

## 1. The finding

Keel has 30 open signals about itself, every one filed from keel's old records project on this
machine and every pushed one an issue on the old private repo `yasinkkhan/keel-records`. E3 D4
decided that each is re-checked against the keel of the day: a fixed or unwanted one is resolved with
its reason, and a live one is re-filed in the public repo `yasinkkhan/keel` in new words, each act
previewed and confirmed. E3 D5 decided that this machine's signal destination becomes the public
repo. Measuring for the plan found that keel has no way to record a re-filing: closing a signal
accepts only fixed, declined or not reproducible, so every live signal would leave an old record
that none of the three describes. W93 adds that route first, then judges and moves the 30 in two
batches.

**Measured 2026-12-02, at e947c0c:**

- `keel-state.ps1 status` (exit 0): next was `W93.0 [plan]`; W95 waits on W93 and W94; "30 open
  signal(s) filed from this project and not yet triaged in keel; 1 NOT yet pushed".
- A Python loop over every file of the signal store `~/.keel/signals/*.json` (173 files) printed the
  state counts PROMOTED 133, OPEN 30, REJECTED 8, UNREPRODUCIBLE 2. The 30 OPEN: S0076, S0084, S0094,
  S0097, S0100, S0102, S0109, S0110, S0119, S0130, S0134, S0135, S0136, S0137, S0138, S0139, S0140,
  S0141, S0144, S0161, S0162, S0163, S0164, S0165, S0166, S0169, S0170, S0171, S0172, S0173; every
  one with project `keel` and filed from this machine; created 2026-08-30 to 2026-11-29 under keel
  0.43.0 to 0.88.0; 26 of kind gap, 2 wrong-doc (S0137, S0172), 2 friction (S0138, S0165).
- E3 row 5 counts 26; that count is E3 section 3's of 2026-11-26. The four created since are S0170
  to S0173 (2026-11-28 and 2026-11-29).
- The same loop: 29 of the 30 hold an `issue` on `yasinkkhan/keel-records`; S0173 holds none
  (`issue` and `pushedAt` null). `gh issue list -R yasinkkhan/keel-records --state open` printed 29
  numbers, 78 85 95 98 101 103 110 111 120 140 144 145 146 147 148 149 150 153 154 156 157 158 159
  160 161 164 165 166 167, the same set as the 29 stored `issue` values.
- Sightings, from the same loop: S0165 holds 1, posted (`commentUrl` set); S0166 holds 4, three
  posted and one with no `commentUrl`.
- `gh repo view yasinkkhan/keel-records --json visibility,isArchived,viewerPermission`: PRIVATE,
  not archived, ADMIN. The same for `yasinkkhan/keel`: PUBLIC, not archived, ADMIN. `gh issue list -R
  yasinkkhan/keel --state all` printed 8 issues, #1 to #8, all CLOSED.
- `keel-state.ps1 signals-target` printed "Report destination: yasinkkhan/keel-records".
- `keel-state.ps1 signals-name` printed project `keel` with code `proj-b2d2d609`, reported by code;
  `~/.keel/project-codes.json` holds `"nameAllowed": false, "allowedAt": null` for it.
- The wrapper `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`, read:
  `resolve-signal` refuses any `-As` but PROMOTED, REJECTED or UNREPRODUCIBLE (`Assert-Enum`), and
  with `-CloseIssue` posts the comment `Resolved as <verdict>: <resolution>` (`$commentBody`);
  `judge-signal` records CONFIRMED or DEPRIORITISED and keeps a signal OPEN. `grep -n -iE
  "supersed|refile|re-file"` over the wrapper printed three lines: 2022 and 7510, each "a NEW phase
  whose scope says what it supersedes" (about delivered phases), and 4110, "the superseded dateless
  entry" (a comment about judgements). None is a signal route, so no re-file route exists; the three
  hits show the pattern finds the word where it is.
- `keel-state.ps1 signals` printed the summary line `30 open of 173 total`, and PROMOTED records in
  two forms, 82 `PROMOTED:` and 51 `PROMOTED (defect):` (`grep -o -E "^ +[A-Z ]*PROMOTED[^:]{0,30}:"`
  over its saved output, piped to `sort | uniq -c`; the pattern is anchored at the line start, since
  three resolutions themselves begin `PROMOTED:` and an unanchored count of `PROMOTED:` prints 85).
- `grep -l CloseIssue scripts/test-*.ps1` printed `scripts/test-outward-guard.ps1` and
  `scripts/test-signal-judgement.ps1`; the latter writes a fake `gh.cmd` into a scratch folder and
  its header names a fake gh "which reads bodies from standard input".
- `grep -rn UNREPRODUCIBLE plugins scripts` over `.md` and `.ps1` files printed 3 lines, all in the
  wrapper: no skill text lists the verdict set.
- A gate entry, `progress/phases/W93.0/gates/ground/*.json`, read: it holds `"at":
  "2026-12-02T10:47:31-05:00"`, a time with its offset.
- Each open signal's detail, read from the store: 420 to 3572 characters; every subject is keel
  itself; some name other projects on this machine (S0163 names five), which is why a re-filing is
  written in new words.

**Not read:**

- Whether each defect still stands: the work of W93.2 and W93.3.
- The four newer signals against the private-names list. Every re-filing is written in new words
  and checked against the list (W93.2-C4, W93.3-C4) and by the push's findings check.
- What the 8 closed issues on the public repo are: closed, and no local record W93 judges.

## 2. Scope decision - what this workstream does not repair

- **The live defects themselves.** A live signal is re-filed, not fixed; it is triaged later in
  keel like any signal.
- **`judge-signal` and `adopt-signal`**, and any stored record migrated. W93.1 adds one verdict to
  `resolve-signal` and changes no existing invocation.
- **The public repo's eight closed issues**, and signals filed by any other project (none is open).
- **Not verified:** that a re-filing reads clearly to someone on the public repo, beyond the text
  checks of W93.2 and W93.3.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-02 | Keel gains a re-filed verdict before any signal is re-filed (W93.1), shipped in a release: `resolve-signal -As REFILED -Into S<nnnn>` ends the old record naming the signal it was re-filed as, and with `-CloseIssue` closes its old issue with a comment pointing at the new one. | **Decided by the operator**, 2026-12-02, approving option A put to them on this point at W93.0's investigate gate ("proceed with recommendation"). Rejected: closing re-filed records as REJECTED with a note, which would read as declined; leaving them open locally and closing their issues by hand, which leaves two open records per live defect and a close keel does not record. The name and parameter, `REFILED` and `-Into`, are the planning session's proposal. |
| **D2** | 2026-12-02 | W93 covers all 30 open signals, not the 26 of E3 row 5. | **Decided by the operator**, 2026-12-02, approving option A put to them on this point at W93.0's plan gate ("proceed with recommendation"). Rejected: keeping to the 26, which would leave four signals needing a second move before the old repo is archived. |
| **D3** | 2026-12-02 | The 30 are judged in two phases of 15, split by id (S0076 to S0138; S0139 to S0173); each re-checks its batch, writes a judgement document and enacts its own resolutions and re-filings. | **Proposed by the planning session.** 30 judgements and 30 outward acts in one verify loop risk the iteration cap; S0166 and S0173 fall in the second batch, which D4 relies on. |
| **D4** | 2026-12-02 | Each re-filing is pushed with `signals-push -Id <new id> -Repo yasinkkhan/keel`; the machine's destination moves to `yasinkkhan/keel` (E3 D5) at W93.3's enact step, after all 30 are resolved; no `signals-push` in W93 runs without `-Id`. | **Proposed by the planning session.** Until then an unscoped push could send S0173 or S0166's pending sighting, both in old words, to the public repo. |
| **D5** | 2026-12-02 | Nothing new is pushed to `yasinkkhan/keel-records`: S0173 is never pushed there and S0166's pending sighting is not posted; the only writes there are closing comments and closes. | **Proposed by the planning session.** The old repo is to be frozen and archived (W95). |
| **D6** | 2026-12-02 | Each judging phase writes `record/W93/W93.<p>-judgement.md`: a verdict table whose first cell in each row is the signal judged (other ids may appear in later cells), every re-filing draft (title, detail, evidence) and every resolution text, each with a `Proposed lines:` list beside it quoting every line of it that cites no source in the row's measurement (`Proposed lines: none` when every line does). | **Proposed by the planning session.** |
| **D7** | 2026-12-02 | A signal whose defect is fixed is resolved PROMOTED with `-Addresses defect` naming the change; one only partly fixed, or fixed in one instance, is live and re-filed. Unwanted is REJECTED and not reproducible is UNREPRODUCIBLE, each with its reason. | **Proposed by the planning session.** Follows E3 D4 and the wrapper's rule that an instance fix leaves the defect open. |
| **D8** | 2026-12-02 | Every outward act in W93.2 and W93.3 is previewed by its exact text at the phase's human gate: for each resolution the exact `resolve-signal` command with its `-Detail` text; for each re-filing the exact `signal` command with its title, detail and evidence. A draft the operator turns down is never filed. At enact, in this order: the operator's answer on naming the project is applied; then for each re-filing the signal is filed, its `signals-push -Id <id> -Repo yasinkkhan/keel` preview is saved to the phase folder and compared with the approved title, detail and evidence, it is pushed with `-Apply` only on a match, and its old record is resolved REFILED with `-CloseIssue`; resolutions of the other verdicts follow. The enact record carries the approved texts, and the published texts are compared with them after the act. | **Proposed by the planning session.** `resolve-signal` has no preview mode and `signals-push` previews only a signal already filed; E3 D4 requires each act previewed and confirmed. The closing comment of a REFILED resolution names the new issue's link, which exists only after the push, so what is approved for it is its `-Detail` text and the comment's form as W93.1 ships it. |
| **D9** | 2026-12-02 | W93.1 keeps R2's refusal of `-Into` with PROMOTED, REJECTED or UNREPRODUCIBLE (exit 90, writing nothing), though `resolve-signal` accepts and drops `-Into` there today, and ships as a minor release (`keel-workflow` 0.90.0). Amends section 2's "changes no existing invocation" and section 5's "unchanged (charter P24)" for that one invocation only; checks W93.1-C2 and C5 stand as written. | **Decided by the operator**, 2026-12-02, approving option 1 put to them on this point at W93.1's plan gate ("proceed with recommendation"), after the plan reviewer classed the refusal a tightening under charter P24, which CONTRIBUTING calls major. Rejected: dropping the refusal, which leaves a mistyped verdict with `-Into` resolving the wrong way silently; a major release, which overstates refusing a value no caller in the repo passes (0 by `git grep` at 73a6740, control 22). Precedent: `keel-workflow` 0.89.0 shipped a new refusal of `init-project` as a minor release. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W93.1** | Keel gains a re-filed verdict: resolve-signal -As REFILED -Into S<nnnn> ends an open signal naming the open signal it was re-filed as, with its resolution and time recorded, and with -CloseIssue closes its issue with a comment naming the new signal and its issue; shipped in a keel release | agent | keel | - | the wrapper keel-state.ps1, scripts/test-signal-judgement.ps1, the CHANGELOG entry and the release | push to main; release (tags, release branch) |
| **W93.2** | The first 15 open signals (S0076 to S0138) re-checked against keel as it stands that day; each resolved with its reason and its old issue closed, or re-filed in new words into the public repo and its old record ended as re-filed; each act previewed and confirmed | agent | - | - | record/W93/W93.2-judgement.md; the signal store; issues on both repos | resolutions and issue closes on yasinkkhan/keel-records; new signals pushed to yasinkkhan/keel |
| **W93.3** | The other 15 open signals (S0139 to S0173) the same way; then the signal destination of this machine set to the public repo | agent | - | - | record/W93/W93.3-judgement.md; the signal store; issues on both repos; ~/.keel/signals-target.txt | as W93.2, then signals-target -Repo yasinkkhan/keel |

**Run order: W93.1, W93.2, W93.3, numeric.** W93.1 first, because both judging phases end old
records as re-filed, which needs its verdict released; W93.3 last, because it holds S0166 and S0173,
whose resolution must precede the destination switch (D4). **The next runnable phase is W93.1.**

The scope cells hold no backtick and no apostrophe, so each is registered verbatim, in single quotes,
by `add-phase -Scope`.

## 5. Phases in detail

### Phase W93.1 - the re-filed verdict

`resolve-signal` gains a fourth verdict, `REFILED`, taken with `-Into S<nnnn>`, the signal the old one
was re-filed as. It ends the old record as the other verdicts do (state, `resolvedAs`, `resolution`,
`resolvedAt`) and adds a field naming the new signal. With `-CloseIssue` it closes the old issue with
a comment naming the new signal and its issue link, and it refuses, writing nothing and calling gh
not at all, while the new signal has no issue. `signals` shows where a re-filed signal went, and its
legend explains the verdict. The three existing verdicts, their retry guard and every stored record
are unchanged (charter P24). Shipped as a keel release, with its suites passing on GitHub.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | resolve-signal -As REFILED -Into <id> ends an open signal, recording REFILED, the signal it was re-filed as, its resolution text and its resolution time | W93.1-C1 |
| R2 | -Into is required with REFILED and refused with the other verdicts; an -Into naming no signal, the signal itself, or a signal not OPEN is refused, writing nothing | W93.1-C2 |
| R3 | with -CloseIssue, the old issue is closed with a comment naming the new signal and its issue link; refused, writing nothing and calling gh not at all, when the new signal has no issue yet | W93.1-C3 |
| R4 | signals shows a re-filed signal with the signal it went to, and its legend explains the verdict | W93.1-C4 |
| R5 | existing invocations and stored records unchanged | W93.1-C5 |
| R6 | shipped in a keel release whose suites pass on GitHub | W93.1-C6, W93.1-C7 |
| R7 | the CHANGELOG entry's claims about the verdict are true | W93.1-C8 |

**Actor:** agent

**Checks - each must be able to fail** (each suite row in a scratch state home, as the existing groups
of `scripts/test-signal-judgement.ps1` run):

- **W93.1-C1** - New rows file two scratch signals A and B, run `resolve-signal -Id A -As REFILED
  -Into B -Detail x`, and assert exit 0, A's record `state` and `resolvedAs` REFILED, `resolution`
  `x`, `resolvedAt` set, a field holding B's id, and B still OPEN. Positive control: the same rows
  run against the wrapper at the commit before W93.1 fail, since `Assert-Enum` there refuses REFILED.
  Unmeasured until W93.1 writes the rows; the control's expected failure rests on the `Assert-Enum`
  line read at W93.0 (section 1). (from D1)
- **W93.1-C2** - Rows assert refusals, each with A's record bytes unchanged (hash before and after):
  REFILED with no `-Into` (exit 95); `-Into` with PROMOTED, REJECTED or UNREPRODUCIBLE (90); `-Into`
  naming a missing signal (94), A itself (90), or a signal not OPEN (90). Broken-instrument output: a
  row asserting only the exit code passes a write-then-fail; the hash comparison is what fails it.
  Unmeasured until written.
- **W93.1-C3** - With the suite's fake gh that reads bodies from standard input, `resolve-signal -Id
  A -As REFILED -Into B -CloseIssue` where B holds an issue sends a close and a comment whose body
  holds B's id and B's issue URL; where B holds no issue it refuses, writes nothing, and the fake's
  call log stays empty. Positive control: the fake gh's log records the body of an existing PROMOTED
  close, so the instrument captures comments. Unmeasured until written.
- **W93.1-C4** - `signals` output for a REFILED record holds the verdict and B's id on that record's
  lines, and a legend line naming REFILED is printed; asserted on rendered text, not exit code.
  Broken-instrument output: a row asserting only the exit code passes with no REFILED line at all;
  the text match fails that. Unmeasured until written.
- **W93.1-C5** - The full local run of `scripts/test-signal-judgement.ps1` reports 0 failures, with a
  case count at least the count before W93.1 plus the new rows; the new wrapper's `signals` run
  against this machine's real store exits 0 and prints the same summary line as the old wrapper's
  (at W93.0: `30 open of 173 total`); and a Python loop over `~/.keel/signals/*.json` prints the
  per-state counts re-taken at W93.1 grounding (at W93.0: PROMOTED 133, OPEN 30, REJECTED 8,
  UNREPRODUCIBLE 2). Broken-instrument output: a suite that stopped running rows reports fewer cases,
  which the count comparison fails; a loop pointed at the wrong folder prints an empty count.
- **W93.1-C6** - `scripts/check-suite-docs.ps1` exits 0 on the commit: plugin and marketplace
  versions moved, CHANGELOG entry, both inventories rebuilt. Positive control: the same check exits
  non-zero on a scratch copy with the CHANGELOG entry removed. Unmeasured until W93.1.
- **W93.1-C7** - GitHub's suites run for the pushed commit succeeds, and `scripts/keel-release.ps1`
  reads it and publishes the release. `post-enact`: the run exists only after the push, and the
  release is the enact act. Unmeasured until then; its evidence is the run's conclusion and the
  release tag, read with `gh run list` and `git ls-remote --tags origin`.
- **W93.1-C8** - Each claim the CHANGELOG entry makes about the verdict (its name, `-Into`, each
  refusal and its exit code, the closing comment's content) matches a row of C1 to C4 that exercises
  it; a claim with no such row fails. Broken-instrument output: a claim matched against the entry's
  own wording instead of a suite row always passes, so the verifier names the row for each claim.
  Unmeasured until the entry is written.

**Repos:** keel
**Due:** -
**Enact:** commit and push to `main`, then `scripts/keel-release.ps1` (tags and the `release` branch).
  **Reversible:** partial (a release can be superseded, not unsent) · **Observable:** yes (`git
  ls-remote`, `gh run list`)
**Waiting risk:** none; GitHub's run takes minutes.
**Risk:** medium: a change to the one verb that ends signals; a wrong guard could let a second call
overwrite a terminal record, which C2 and the existing retry rows test.
**Out of scope for this phase:** `judge-signal`, `adopt-signal`, any migration of stored records, any
change to the three existing verdicts.

### Phase W93.2 - the first 15 signals judged and moved

Each of S0076 to S0138 is re-checked against keel as it stands that day: what the signal says is
measured against the code or text it describes. A refuted premise is put to the operator, who filed
every one of the 30, before the judgement document is written. The document (D6) holds a verdict per
signal, a re-filing draft in new words for each live one and a resolution text for each, with their
`Proposed lines:` lists. At the human gate every act is shown by its exact text (D8), with the open
question of section 7. At enact the acts run in D8's order: resolutions close their old issues on
`yasinkkhan/keel-records`, re-filings are filed and pushed to `yasinkkhan/keel`, and their old records
end REFILED.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | each of the 15 signals S0076, S0084, S0094, S0097, S0100, S0102, S0109, S0110, S0119, S0130, S0134, S0135, S0136, S0137, S0138 re-checked against keel as it stands that day, naming what was run or read and what it returned | W93.2-C1, W93.2-C2 |
| R2 | each given one verdict: fixed (PROMOTED, naming the change), unwanted (REJECTED), not reproducible (UNREPRODUCIBLE), or live (re-filed) | W93.2-C1 |
| R3 | each refuted premise put to the operator before the judgement document is written, the answer recorded | W93.2-C3 |
| R4 | each live signal's re-filing drafted in new words: title, detail, evidence, with no private-names entry, no user folder path, no machine name | W93.2-C4, W93.2-C5 |
| R5 | each re-filing draft and each resolution text names no person, credits nothing to anyone, and carries a Proposed lines: list quoting every line that cites no source | W93.2-C6 |
| R6 | each act previewed by its exact text and confirmed; the published title, body and closing comment equal to the approved text | W93.2-C7 |
| R7 | each resolution recorded and its old issue closed; each live signal filed anew from the fresh project, pushed to yasinkkhan/keel, and its old record ended REFILED into it with its old issue closed | W93.2-C8 |
| R8 | the operator's answer on naming the project in reports, applied before the first re-filing is filed | W93.2-C9 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W93.2-C1** - The judgement document's verdict table holds exactly one row for each of the 15 ids,
  taking each row's first cell only, and no row whose first cell is another signal; each row names a
  command or file and what it printed, and one of the four verdicts. Instrument: the first cell of
  each table row, read with `awk -F'|'` on rows starting `| S`, compared with this check's list, and
  separately with the store's records in that id range (a second instrument). Positive control, run
  at W93.0: `grep -o -E "S[0-9]{4}"` over W93.0's `plan.md`, piped to `sort -u | wc -l`, printed 30;
  as a negative control, the same over E3, which holds none, printed 0. Closed world: a judgement a reader disputes is noted and
  answered, not failed, unless its stated measurement re-takes differently (C2). (from D6)
- **W93.2-C2** - Each row's measurement, re-taken by the verifier at the commit the document names,
  prints what the row says; a figure or quotation that re-takes differently fails. Broken-instrument
  output: a re-take at another commit can print a different figure for a correct row, which is why
  the commit is named. Unmeasured until W93.2.
- **W93.2-C3** - Each row whose verdict departs from the signal's filed premise quotes the operator's
  answer with the date and time it was given, and that time is earlier than the `at` time of the
  phase's implement gate entry (`progress/phases/W93.2/gates/implement/*.json`), recorded once the
  document is written. Broken-instrument output: compared by date alone, a same-day order cannot be
  told either way; the comparison is by time. Unmeasured until W93.2.
- **W93.2-C4** - A script reading `~/.keel/private-names.txt` finds no entry, case-folded, in the
  judgement document, nor a user folder path (the Users folder followed by a name, in either slash
  form, case-folded), nor this machine's name. Positive control: the same script run on a
  machine-local scratch file holding one list entry prints a hit. Unmeasured until W93.2.
- **W93.2-C5** - No run of eight consecutive words of an old signal's detail (case-folded,
  whitespace-normalised) appears in the re-filing drafted for it. Instrument: a script comparing the
  eight-word runs of each old record's `detail` in the store with its draft. Positive control: the
  same script run on a scratch draft that copies one sentence of the old detail reports it.
  Unmeasured until W93.2.
- **W93.2-C6** - Each re-filing draft and each resolution text has its own `Proposed lines:` list
  beside it (`Proposed lines: none` counts); the verifier reads every line of each against its row's
  measurement, and a line citing no source that the list omits fails, as does any line naming a
  person or crediting a decision, wish or statement to anyone. Closed world over the drafts and
  resolution texts: each is answered. Broken-instrument output: counting `Proposed lines:` markers
  without pairing each to its draft passes markers that sit elsewhere; the verifier pairs them.
  Unmeasured until W93.2. (from D6)
- **W93.2-C7** - The enact record carries, for each act, the exact text approved at the human gate
  and the saved `signals-push` preview of each re-filing; and after the act each new issue's title
  and body on `yasinkkhan/keel` (`gh issue view <n> -R yasinkkhan/keel --json title,body`) hold the
  approved title, detail and evidence, whitespace-normalised, and each closing comment on
  `yasinkkhan/keel-records` (`gh issue view <n> -R yasinkkhan/keel-records --comments`) holds the
  approved resolution text and, for a REFILED one, the new signal's id and issue link in the form
  W93.1 ships. `post-enact`: the published texts exist only after the act. Broken-instrument output:
  a comparison against the stored record instead of the approved text would pass text changed
  between approval and filing. (from D8)
- **W93.2-C8** - After enact, each of the 15 old records is no longer OPEN, with the verdict its row
  gave; each holding an issue has it CLOSED (`gh issue view <n> -R yasinkkhan/keel-records --json
  state`); each REFILED one names a new signal that is OPEN, project `keel`, with an issue on
  `yasinkkhan/keel`; every signal filed in W93.2 holds an issue; `signals-target` still prints
  `yasinkkhan/keel-records`. `post-enact`: the resolutions, closes and pushes are the enact acts.
  Broken-instrument output: a store read that matched no file prints no rows, which reads as nothing
  open; the verifier counts the 15 rows read. (from D4)
- **W93.2-C9** - The enact record quotes the operator's answer on naming the project in reports;
  `signals-name`'s line for `keel` reads `code` if the answer kept the code, or the name-allowed form
  if it allowed the name, and `nameAllowed` in `~/.keel/project-codes.json` agrees; if the name was
  allowed, its `allowedAt` is earlier than the `created` time of every signal filed in W93.2.
  `post-enact`: the answer is applied at enact. Broken-instrument output: a check looking only for the
  word `keel` in `signals-name` passes under either answer; the third column decides it. (from D8)

**Repos:** -
**Due:** -
**Enact:** in D8's order: the naming answer applied; each re-filing filed, its preview saved and
compared, pushed to `yasinkkhan/keel`, then its old record resolved REFILED with `-CloseIssue`; each
other resolution with `-CloseIssue` on `yasinkkhan/keel-records`.
  **Reversible:** none (a signal ends once; a public issue cannot be unpublished) · **Observable:**
  yes (`gh issue view`, the store)
**Waiting risk:** the operator's answers on refuted premises and at the human gate.
**Risk:** high: public text; a private name or a wrong re-filing is published for good. C4 to C7
bound it.
**Out of scope for this phase:** fixing any live defect; the destination switch (W93.3); S0139 to
S0173.

### Phase W93.3 - the other 15 signals judged and moved, and the destination switched

As W93.2, for S0139 to S0173, with its own judgement document. S0173 was never pushed, so it is
resolved with no issue to close, and S0166's pending sighting is not posted (D5). Once every one of
the 30 is resolved and every signal filed in W93 is pushed, this machine's signal destination is set
to `yasinkkhan/keel` (E3 D5, D4).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | each of the 15 signals S0139, S0140, S0141, S0144, S0161, S0162, S0163, S0164, S0165, S0166, S0169, S0170, S0171, S0172, S0173 re-checked against keel as it stands that day, naming what was run or read and what it returned | W93.3-C1, W93.3-C2 |
| R2 | each given one verdict: fixed (PROMOTED, naming the change), unwanted (REJECTED), not reproducible (UNREPRODUCIBLE), or live (re-filed) | W93.3-C1 |
| R3 | each refuted premise put to the operator before the judgement document is written, the answer recorded | W93.3-C3 |
| R4 | each live signal's re-filing drafted in new words: title, detail, evidence, with no private-names entry, no user folder path, no machine name | W93.3-C4, W93.3-C5 |
| R5 | each re-filing draft and each resolution text names no person, credits nothing to anyone, and carries a Proposed lines: list quoting every line that cites no source | W93.3-C6 |
| R6 | each act previewed by its exact text and confirmed; the published title, body and closing comment equal to the approved text | W93.3-C7 |
| R7 | each resolution recorded and its old issue closed where it has one; each live signal filed anew, pushed to yasinkkhan/keel, and its old record ended REFILED into it | W93.3-C8 |
| R8 | S0173 resolved with no push to the old repo; S0166's pending sighting not posted there | W93.3-C9 |
| R9 | the signal destination of this machine set to yasinkkhan/keel after every one of the 30 is resolved and every signal filed in W93 is pushed | W93.3-C10 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W93.3-C1** - As W93.2-C1, over this phase's 15 ids and `record/W93/W93.3-judgement.md`: one row
  per id by first cell, no other signal in a first cell, each row naming a command or file and what
  it printed and one of the four verdicts; the same two instruments. Positive control, run at
  W93.0: `grep -o -E "S[0-9]{4}"` over W93.0's `plan.md`, piped to `sort -u | wc -l`, printed 30;
  as a negative control, over E3 it printed 0. Closed world as W93.2-C1. (from D6)
- **W93.3-C2** - Each row's measurement, re-taken by the verifier at the commit the document names,
  prints what the row says; a figure or quotation that re-takes differently fails. Broken-instrument
  output: a re-take at another commit can differ for a correct row. Unmeasured until W93.3.
- **W93.3-C3** - Each row whose verdict departs from the filed premise quotes the operator's answer
  with its date and time, earlier than the `at` time of `progress/phases/W93.3/gates/implement/*.json`.
  Broken-instrument output: a date-only comparison cannot order a same-day pair. Unmeasured until
  W93.3.
- **W93.3-C4** - The private-names script of W93.2-C4 finds no entry, user folder path or machine
  name in `record/W93/W93.3-judgement.md`. Positive control: the same script on a machine-local
  scratch file holding one list entry prints a hit. Unmeasured until W93.3.
- **W93.3-C5** - The eight-word-run script of W93.2-C5 finds no run of an old signal's detail in its
  re-filing draft. Positive control: a scratch draft copying one old sentence is reported. Unmeasured
  until W93.3.
- **W93.3-C6** - As W93.2-C6 over this phase's drafts and resolution texts: each has its own
  `Proposed lines:` list, no unsourced line is omitted from it, and no line names a person or credits
  anything to anyone. Closed world. Broken-instrument output: unpaired marker counting passes markers
  that sit elsewhere. Unmeasured until W93.3. (from D6)
- **W93.3-C7** - As W93.2-C7: each published title, body and closing comment holds the approved
  text, read with `gh issue view <n> -R yasinkkhan/keel --json title,body` and `gh issue view <n> -R
  yasinkkhan/keel-records --comments`, whitespace-normalised. `post-enact`: the published texts exist
  only after the act. Broken-instrument output: a comparison against the stored record instead of the
  approved text passes changed text. (from D8)
- **W93.3-C8** - After enact, each of the 15 old records is no longer OPEN, with the verdict its row
  gave; each holding an issue has it CLOSED (`gh issue view <n> -R yasinkkhan/keel-records --json
  state`); each REFILED one names a new signal that is OPEN, project `keel`, with an issue on
  `yasinkkhan/keel`. `post-enact`: the resolutions, closes and pushes are the enact acts.
  Broken-instrument output: a store read that matched no file prints no rows; the verifier counts the
  15 rows read.
- **W93.3-C9** - After enact, S0173 still has no `issue` and S0166's sighting that had no
  `commentUrl` still has none, while both records are terminal; `gh issue list -R
  yasinkkhan/keel-records --state all --json number,createdAt` shows no issue created on or after
  W93.3's enact date. `post-enact`: the resolutions are enact acts. Broken-instrument output: a failed
  `gh` call prints nothing, which reads as no new issue; the verifier checks its exit code is 0.
  (from D5)
- **W93.3-C10** - After enact, `signals-target` prints `yasinkkhan/keel`; the store holds no OPEN
  record among the 30 ids; every signal filed in W93.2 and W93.3 holds an issue; and the modification
  time of `~/.keel/signals-target.txt` is later than the latest `resolvedAt` of the 30 (W93.1 writes
  `resolvedAt` for REFILED). `post-enact`: the switch is the last enact act. Broken-instrument output:
  a switch made before the last resolution reads clean on the first three clauses; the time
  comparison fails it. (from D4)

**Repos:** -
**Due:** -
**Enact:** as W93.2 for its batch, in D8's order (S0173 resolved without `-CloseIssue`, having no
issue), then `signals-target -Repo yasinkkhan/keel`.
  **Reversible:** none, as W93.2 (the destination itself can be changed back) · **Observable:** yes
**Waiting risk:** as W93.2.
**Risk:** high, as W93.2, plus the destination switch, after which every project on this machine
reports to the public repo (E3 D5), guarded by the push preview and findings check.
**Out of scope for this phase:** fixing any live defect; S0076 to S0138; any other project's signals.

#### Delivery record - W93.0 (planning, delivered 2026-12-02)

This spec was written and approved, and phases W93.1, W93.2 and W93.3 registered as section 4 says.
Operator answers at investigate (D1) and at plan (D2). Plan review: two rounds, 11 findings each,
all answered, one escalated (D2). Verify: round 1 FAIL on one section 1 reading, repaired; round 2
PASS; two artifact lines repaired after it; round 3 PASS on all eight fixed checks; the post-enact
half of the eighth PASS on the rows read back. Human gate APPROVED 2026-12-02 ("proceed with
recommendation"). Docs impact: none. Remaining phases: unchanged. Full record:
`progress/phases/W93.0/artifacts/delivery-record.md`.

#### Delivery record - W93.1 (the re-filed verdict, delivered 2026-12-02)

`resolve-signal -As REFILED -Into S<nnnn>` shipped in `keel-workflow` 0.90.0, marketplace 0.98.0:
commit 79f8f24 on `main`, tag `v0.98.0` and `release` on the same sha, GitHub run 46991566581
`success`. Operator answer at plan (D9: the `-Into` refusal on the other verdicts kept, minor
release). Plan review: one round, 5 findings, all answered. Verify: round 1 C1-C6 and C8 PASS, C7
post-enact, one finding outside the rows (a lowercase `-Into` stored lowercase), repaired; round 2
the same, nothing outside the rows. Human gate APPROVED 2026-12-02 ("proceed with recommendation").
C7 PASS after enact. Suite 298 -> 343 cases, 0 failures. Docs impact: none. Remaining phases:
unchanged. Full record: `progress/phases/W93.1/artifacts/delivery-record.md`.

#### Delivery record - W93.2 (the first 15 signals judged and moved, delivered 2026-12-03)

S0076 to S0138 judged at bf42249 in `record/W93/W93.2-judgement.md`: 14 live, re-filed as S0174 to
S0187 (issues #9 to #22 on `yasinkkhan/keel`), their old records ended REFILED and old issues closed;
S0137 REJECTED, issue #154 closed. Operator answers: at investigate (S0084 re-filed, S0137 declined),
after the plan gate (S0102, S0130, S0136 re-filed narrowed; S0102's part later found to rest on a
wrong reading - its template line predates the signal - so it was re-filed whole, the operator told at
the human gate), the naming question (the name `keel` allowed in reports) and approval at the human
gate, 2026-12-03 ("proceed with recommendation"). Plan review: one round, 5 findings, all answered.
Verify: round 1 FAIL (5 findings, 3 in measured facts), round 2 FAIL (1, a dating from this repo's
root commit), round 3 INCONCLUSIVE with C1 to C6 PASS and C7 to C9 post-enact; the cap was reached
with no round to spare. C7, C8, C9 PASS after enact. Docs impact: none. Remaining phases: unchanged.
Full record: `progress/phases/W93.2/artifacts/delivery-record.md`.

#### Delivery record - W93.3 (the other 15 signals judged and moved, the destination switched, delivered 2026-12-03)

S0139 to S0173 judged at bfa5504 in `record/W93/W93.3-judgement.md`: all 15 live, re-filed as S0188
to S0202 (issues #23 to #37 on `yasinkkhan/keel`), their old records ended REFILED and the 14 old
issues closed; S0173, never pushed, resolved with no issue. Then this machine's signal destination
set to `yasinkkhan/keel`. Operator answers: at investigate (S0140 re-filed narrowed: the release no
longer runs the suites), the cap lifted by two rounds after verify round 3 ("B"), approval of the
texts and of the switch at the human gate, 2026-12-03 ("proceed with recommendation", each). Plan
review: one round, 8 findings, all answered. Verify: rounds 1 to 3 FAIL (each on a measured figure
or an unlisted unsourced line, a different one each round), round 4 INCONCLUSIVE with C1 to C6 PASS
and C7 to C10 post-enact. C7, C8, C9, C10 PASS after enact. Docs impact: none. Remaining phases: no
phases remain. Full record: `progress/phases/W93.3/artifacts/delivery-record.md`.

## 6. Out of scope

- **Fixing the live defects**: each re-filed signal is triaged later in keel, as any signal is.
- **Archiving the old repo**: W95, which waits on W93.
- **`actions/checkout@v4` on a deprecated Node.js** in `.github/workflows/suites.yml`, the follow-up
  the W93.0 handoff names: no W93 phase touches that file. Proposed by the planning session; put to
  the operator at W93.0's human gate whether to fold it into W93.1, the next code change and release.

## 7. Open questions

- Whether published reports from this machine may name the project `keel` by name instead of the
  code `proj-b2d2d609` (`signals-name -Project keel -Allow`). The operator's decision, put at W93.2's
  human gate, before the first re-filing is filed.

## 8. Process lessons

- **A checker reused from an earlier phase brings its blind spot with it, and its control can share
  the blind spot.** W93.3 reused W93.2's private-names script, which searched for each list entry
  literally, so an entry in the list's whole-word form (a `word:` prefix) could never match; its
  positive control passed only because the control file held the prefix itself. The round-4
  verifier's own script covered those entries. A reused checker's control is written again for every
  form the input can take. (W93.3 friction 7.)

## 9. Was it worth it

*Judged 2026-12-03 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goals W93 claims, G3 (the system improves from friction that actually happened) and G4 (nothing
sensitive leaves this machine by accident); rung 1 is unavailable because the charter has no *Why this
is worth doing* section.

**Did it achieve what it was for? Yes.** All 30 open signals were re-checked against the keel of the
day: 29 resolved as re-filed into new public issues written in new words (the store's resolution
lines, `^      REFILED`, count 29), one declined, and this machine's report destination now reads
`yasinkkhan/keel`. G4 is served directly: nothing from the old private repo was copied out, and every
public text passed a findings check and a fresh verifier first. G3 is served only as a precondition:
the 29 defects are filed where they can now be triaged, and none of them is fixed yet. The cost was
high for moving tickets: W93.3 took four verify rounds and a lifted iteration cap, every failure a
partly quoted measurement in published evidence.

**Is the order still right?** What changed: the old repo's issues are all closed, so W95 (archive it)
waits only on W94, and 29 public signals now wait for triage with no workstream that triages them.
The highest-value next thing may be that triage rather than W94, since G3 is only met once friction
turns into fixes; G1 and G6 are also still unaddressed. Nothing is dropped here; whether triage goes
ahead of W94 is a re-planning question for a fresh session.
