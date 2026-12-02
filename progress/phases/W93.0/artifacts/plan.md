# W93.0 - plan

Planning phase for W93, "Open signals re-checked and the live ones re-filed". Kind `plan`; its checks
are the eight fixed checks below. The brief is the handoff
`plan/handoffs/p-3f0f-run-w93-0-plan-w93-the-open-signals-re-checked-a.md` and E3 ledger row 5 with
E3 D4 and D5 (`plan/epics/E3_one-public-repo.md`). The operator's two answers this plan rests on are
recorded in `investigation.md` section 1 and under D1 and D2 below.

Revised after plan review rounds 1 and 2 (11 findings each; how each is answered is listed at the
end).

## Changes

1. **`plan/workstreams/W93_open-signals-re-checked-and-re-filed.md`** (new): the spec, from
   `SPEC_TEMPLATE.md`, sections 1-9 in the template's order and columns, holding the outline below,
   with every section 5 field of the template filled for each phase. Header: `Parent: E3`,
   `Goals: G3, G4`, `Repos: keel`, and the line
   `<!-- keel:phases W93.1,W93.2,W93.3 run=W93.1,W93.2,W93.3 -->`. Written for the public repo: no
   private-names entry, no user folder path, no machine name; signals described by id and subject,
   never by the other projects they name.
2. **State, at enact** (after the operator approves at the human gate), three rows, owner the
   planner by default (`p-3f0f`, the only person), no `-Due`, no `-Needs` (W93's need on W92 is met;
   the phases' order is a run order). Each `-Scope` is the phase table's scope cell verbatim, passed
   in single quotes from Git Bash. The cells are written with no backtick (PowerShell's escape
   character) and no apostrophe (it would end a single-quoted string), so the stored scope equals the
   cell character for character:
   - `keel-state.ps1 add-phase -Phase W93.1 -Scope '<W93.1 scope>' -Actor agent -RunOrder 1 -Repos keel -PromptPath plan/prompts/W93.1-prompt.md`
   - `keel-state.ps1 add-phase -Phase W93.2 -Scope '<W93.2 scope>' -Actor agent -RunOrder 2`
   - `keel-state.ps1 add-phase -Phase W93.3 -Scope '<W93.3 scope>' -Actor agent -RunOrder 3`
   W93.2 and W93.3 declare no repos: their output is a judgement document and signal acts, so their
   implement gate takes `act-log.md`.
3. **`plan/prompts/W93.1-prompt.md`** (new), at the record gate, from `PHASE_PROMPT_TEMPLATE.md`;
   its path is registered by `-PromptPath` at `add-phase` above.
4. **`plan/epics/E3_one-public-repo.md`**: at the record gate, one dated line appended under section
   4's "Ledger amendments": W93.0 planned W93 as three phases; row 5 is read as covering all 30 open
   signals, by the operator's decision (spec D2); the pointer to this phase's delivery record. No
   existing text is edited.
5. **`progress/phases/W93.0/artifacts/`**: this phase's artifacts (grounding, investigation, plan,
   act log, verify report, enact record, delivery record), and `reference/INDEX.md` rebuilt.
6. **Commits and push**: the spec and artifacts after verify; the state rows (`progress/`), prompt,
   E3 line, delivery record, handoff and index at the record gate; each committed locally and
   reported, then pushed to `origin main` and reported, since this project shares its progress
   through its repo and an approved plan is pushed at once. A records-only push runs no suites
   (W96).

## The spec's outline

### Section 1 (the finding)

From `grounding.md` and `investigation.md`, each listed item with its command or file and what it
printed: 30 OPEN signals in the store (the ids listed); 29 with open issues on
`yasinkkhan/keel-records`, the set compared two ways; S0173 unpushed; one unpushed sighting on S0166;
the destination still the old repo; both repos' visibility and archive state; the `keel` project code
and its `nameAllowed: false` in `~/.keel/project-codes.json`; the three resolve verdicts and no
re-file route, with the control; the closing comment's form, `Resolved as <verdict>: <resolution>`
(wrapper `resolve-signal`, `$commentBody`); the fake gh in `scripts/test-signal-judgement.ps1`; a
gate entry's file under `progress/phases/<id>/gates/<gate>/` carrying an `at` time with its offset.
Not read: whether each defect stands (the work W93 plans), the four newer signals against the
private-names list, the eight closed public issues.

### Decisions (dated 2026-12-02)

- **D1** - Keel gains a re-filed verdict before any signal is re-filed (W93.1), shipped in a release:
  `resolve-signal -As REFILED -Into S<nnnn>` ends the old record naming the signal it was re-filed
  as, and with `-CloseIssue` closes its old issue with a comment pointing at the new one.
  **Decided by the operator**, 2026-12-02, approving option A put to them on this point at W93.0's
  investigate gate ("proceed with recommendation"). Rejected: closing re-filed records as REJECTED
  with a note (the record would read declined), and leaving them open locally while their issues are
  closed by hand (two open records per live defect, and a close keel does not record). The verdict's
  name and parameter, `REFILED` and `-Into`, are the planning session's proposal.
- **D2** - W93 covers all 30 open signals, not the 26 of E3 row 5. **Decided by the operator**,
  2026-12-02, approving option A put to them on this point at W93.0's plan gate ("proceed with
  recommendation"), after plan review flagged it. Rejected: keeping to the 26, which would leave four
  signals needing a second move before the old repo is archived.
- **D3** - The 30 are judged in two phases of 15, split by id (S0076 to S0138; S0139 to S0173); each
  phase re-checks its batch, writes a judgement document, and enacts its own resolutions and
  re-filings. **Proposed by the planning session.** 30 judgements and 30 outward acts in one verify
  loop risk the iteration cap; S0166 and S0173 fall in the second batch, which D4 relies on.
- **D4** - Each re-filing is pushed with `signals-push -Id <new id> -Repo yasinkkhan/keel`; the
  machine's destination moves to `yasinkkhan/keel` (E3 D5) at W93.3's enact step, after all 30 are
  resolved, and no `signals-push` in W93 runs without `-Id`. **Proposed by the planning session.**
  Until then an unscoped push could send S0173 or S0166's pending sighting, both in old words, to the
  public repo.
- **D5** - Nothing new is pushed to `yasinkkhan/keel-records`: S0173 is never pushed there and
  S0166's pending sighting is not posted; the only writes there are closing comments and closes.
  **Proposed by the planning session.** The old repo is to be frozen and archived (W95).
- **D6** - Each judging phase writes its judgement document to `record/W93/W93.<p>-judgement.md`,
  holding a verdict table whose first cell in each row is the signal judged (other ids may appear in
  later cells), every re-filing draft (title, detail, evidence) and every resolution text, each with
  a `Proposed lines:` list beside it quoting every line of it that cites no source in the row's
  measurement (`Proposed lines: none` when every line does). **Proposed by the planning session.**
- **D7** - A signal whose defect is fixed is resolved PROMOTED with `-Addresses defect` naming the
  change; one only partly fixed, or fixed in one instance, is live and re-filed. Unwanted is REJECTED
  and not reproducible is UNREPRODUCIBLE, each with its reason. **Proposed by the planning session.**
  Follows E3 D4 and the wrapper's rule that an instance fix leaves the defect open.
- **D8** - Every outward act in W93.2 and W93.3 is previewed by its exact text at the phase's human
  gate: for each resolution the exact `resolve-signal` command with its `-Detail` text; for each
  re-filing the exact `signal` command with its title, detail and evidence. A draft the operator
  turns down is never filed. At enact, in this order: the operator's answer on naming the project is
  applied first; then for each re-filing the signal is filed, its `signals-push -Id <id> -Repo
  yasinkkhan/keel` preview is run and saved to the phase folder and compared with the approved
  title, detail and evidence, and only on a match is it pushed with `-Apply`; then its old record is
  resolved REFILED with `-CloseIssue`; resolutions of the other verdicts follow. The enact record
  carries the approved texts, and the published texts are compared with them after the act.
  **Proposed by the planning session.** `resolve-signal` has no preview mode and `signals-push`
  previews only a signal already filed; E3 D4 requires each act previewed and confirmed. The closing
  comment of a REFILED resolution names the new issue's link, which exists only after the push, so
  what is approved for it is its `-Detail` text and the comment's form as W93.1 ships it.

### Section 2 (scope)

Not repaired by W93: the defects the live signals describe (re-filed, not fixed); `judge-signal` and
`adopt-signal`; any stored record migrated; the public repo's eight closed issues; signals filed by
other projects (none open today, grounding). Not verified: that a re-filing reads clearly to someone
on the public repo, beyond the text checks.

### Section 6 (out of scope)

- Fixing the live defects: each re-filed signal is triaged later in keel, as any signal is.
- Archiving the old repo: W95.
- `actions/checkout@v4` on a deprecated Node.js in `.github/workflows/suites.yml`, the follow-up the
  W93.0 handoff names: no W93 phase touches that file. Put to the operator at the human gate whether
  to fold it into W93.1, the next code change and release.

### Section 7 (open questions)

- Whether published reports from this machine may name the project `keel` by name instead of the
  code `proj-b2d2d609` (`signals-name -Project keel -Allow`). The operator's decision, put at W93.2's
  human gate, before the first re-filing is pushed.

### Phase table (scope cells without backticks)

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| W93.1 | Keel gains a re-filed verdict: resolve-signal -As REFILED -Into S<nnnn> ends an open signal naming the open signal it was re-filed as, with its resolution and time recorded, and with -CloseIssue closes its issue with a comment naming the new signal and its issue; shipped in a keel release | agent | keel | - | the wrapper keel-state.ps1, scripts/test-signal-judgement.ps1, the CHANGELOG entry and the release | push to main; release (tags, release branch) |
| W93.2 | The first 15 open signals (S0076 to S0138) re-checked against keel as it stands that day; each resolved with its reason and its old issue closed, or re-filed in new words into the public repo and its old record ended as re-filed; each act previewed and confirmed | agent | - | - | record/W93/W93.2-judgement.md; the signal store; issues on both repos | resolutions and issue closes on yasinkkhan/keel-records; new signals pushed to yasinkkhan/keel |
| W93.3 | The other 15 open signals (S0139 to S0173) the same way; then the signal destination of this machine set to the public repo | agent | - | - | record/W93/W93.3-judgement.md; the signal store; issues on both repos; ~/.keel/signals-target.txt | as W93.2, then signals-target -Repo yasinkkhan/keel |

Run order: W93.1, W93.2, W93.3, numeric. W93.1 first because both judging phases end old records as
re-filed, which needs its verdict released; W93.3 last because it holds S0166 and S0173, whose
resolution must precede the destination switch (D4). The next runnable phase is W93.1.

### W93.1 (section 5 block)

Requirements:

| # | Requirement | Covered by |
|---|---|---|
| R1 | resolve-signal -As REFILED -Into <id> ends an open signal, recording REFILED, the signal it was re-filed as, its resolution text and its resolution time | C1 |
| R2 | -Into is required with REFILED and refused with the other verdicts; an -Into naming no signal, the signal itself, or a signal not OPEN is refused, writing nothing | C2 |
| R3 | with -CloseIssue, the old issue is closed with a comment naming the new signal and its issue link; refused, writing nothing and calling gh not at all, when the new signal has no issue yet | C3 |
| R4 | signals shows a re-filed signal with the signal it went to, and its legend explains the verdict | C4 |
| R5 | existing invocations and stored records unchanged | C5 |
| R6 | shipped in a keel release whose suites pass on GitHub | C6, C7 |
| R7 | the CHANGELOG entry's claims about the verdict are true | C8 |

Checks (each suite row in a scratch state home, as the existing groups of
`scripts/test-signal-judgement.ps1` run):

- **W93.1-C1** - New rows file two scratch signals A and B, run `resolve-signal -Id A -As REFILED
  -Into B -Detail x`, and assert exit 0, A's record `state` and `resolvedAs` REFILED, `resolution`
  `x`, `resolvedAt` set, a field holding B's id, and B still OPEN. Positive control: the same rows run against the wrapper at the
  commit before W93.1 fail, since `Assert-Enum` there refuses REFILED. Unmeasured until W93.1 writes
  the rows; the control's expected failure rests on the `Assert-Enum` line read at W93.0 grounding.
- **W93.1-C2** - Rows assert refusals, each with A's record bytes unchanged (hash before and after):
  REFILED with no `-Into` (exit 95); `-Into` with PROMOTED, REJECTED or UNREPRODUCIBLE (90); `-Into`
  naming a missing signal (94), A itself (90), or a signal not OPEN (90). Broken-instrument output: a
  row asserting only the exit code passes a write-then-fail; the hash comparison is what fails it.
  Unmeasured until written.
- **W93.1-C3** - With the suite's fake gh that reads bodies from standard input, `resolve-signal -Id
  A -As REFILED -Into B -CloseIssue` where B holds an issue sends a close and a comment whose body
  holds B's id and B's issue URL; where B holds no issue it refuses, writes nothing and the fake's
  call log stays empty. Positive control: the fake gh's log records the body of an existing PROMOTED
  close, so the instrument captures comments. Unmeasured until written.
- **W93.1-C4** - `signals` output for a REFILED record holds the verdict and B's id on that record's
  lines, and a legend line naming REFILED is printed; asserted on rendered text, not exit code.
  Broken-instrument output: a row that asserted only the exit code would print PASS with no REFILED
  line at all; the text match fails that. Unmeasured until written.
- **W93.1-C5** - The full local run of `scripts/test-signal-judgement.ps1` reports 0 failures, with a
  case count at least the count before W93.1 plus the new rows; and the new wrapper's `signals` run
  against this machine's real store exits 0 and prints the same summary line as the old wrapper's
  (at W93.0: `30 open of 173 total`), while a Python loop over `~/.keel/signals/*.json` prints the
  per-state counts re-taken at W93.1 grounding (at W93.0: PROMOTED 133, OPEN 30, REJECTED 8,
  UNREPRODUCIBLE 2). Broken-instrument output: a suite that stopped running rows reports fewer cases,
  which the count comparison fails; a loop pointed at the wrong folder prints an empty count.
- **W93.1-C6** - `scripts/check-suite-docs.ps1` exits 0 on the commit: plugin and marketplace
  versions moved, CHANGELOG entry, both inventories rebuilt. Positive control: the same check exits
  non-zero on a scratch copy with the CHANGELOG entry removed. Unmeasured until W93.1.
- **W93.1-C7** - GitHub's suites run for the pushed commit succeeds, and `scripts/keel-release.ps1`
  reads it and publishes the release. `post-enact`: the run exists only after the push, and the
  release is the enact act. Unmeasured until then: its evidence is the run's conclusion and the
  release tag, read with `gh run list` and `git ls-remote --tags origin`.
- **W93.1-C8** - Each claim the CHANGELOG entry makes about the verdict (its name, `-Into`, each
  refusal and its exit code, the closing comment's content) matches a row of C1 to C4 that exercises
  it; a claim with no such row fails. Broken-instrument output: a claim matched against the
  entry's own wording instead of a suite row would always pass; the verifier names the row for each
  claim. Unmeasured until the entry is written.

**Repos:** keel · **Due:** - · **Enact:** commit and push to `main`, then `scripts/keel-release.ps1`
(tags and the `release` branch). **Reversible:** partial (a release can be superseded, not unsent) ·
**Observable:** yes (`git ls-remote`, `gh run list`). **Waiting risk:** none; GitHub's run takes
minutes. **Risk:** medium: a change to the one verb that ends signals; a wrong guard could let a
second call overwrite a terminal record, which C2 and the existing retry rows test. **Out of scope:**
`judge-signal`, `adopt-signal`, any migration of stored records, any change to the three existing
verdicts.

### W93.2 (section 5 block)

Requirements:

| # | Requirement | Covered by |
|---|---|---|
| R1 | each of the 15 signals S0076, S0084, S0094, S0097, S0100, S0102, S0109, S0110, S0119, S0130, S0134, S0135, S0136, S0137, S0138 re-checked against keel as it stands that day, naming what was run or read and what it returned | C1, C2 |
| R2 | each given one verdict: fixed (PROMOTED, naming the change), unwanted (REJECTED), not reproducible (UNREPRODUCIBLE), or live (re-filed) | C1 |
| R3 | each refuted premise put to the operator before the judgement document is written, the answer recorded | C3 |
| R4 | each live signal's re-filing drafted in new words: title, detail, evidence, with no private-names entry, no user folder path, no machine name | C4, C5 |
| R5 | each re-filing draft and each resolution text names no person, credits nothing to anyone, and carries a Proposed lines: list quoting every line that cites no source | C6 |
| R6 | each act previewed by its exact text and confirmed; the published title, body and closing comment equal to the approved text | C7 |
| R7 | each resolution recorded and its old issue closed; each live signal filed anew from the fresh project, pushed to yasinkkhan/keel, and its old record ended REFILED into it with its old issue closed | C8 |
| R8 | the operator's answer on naming the project in reports, applied before the first re-filing is filed | C9 |

Checks:

- **W93.2-C1** - The judgement document's verdict table holds exactly one row for each of the 15 ids,
  taking each row's first cell only, and no row whose first cell is another signal; each row names a
  command or file and what it printed, and one of the four verdicts. Instrument: the first cell of
  each table row, read with `awk -F'|'` on rows starting `| S`, compared with this check's list, and
  separately with the store's records in that id range (a second instrument). Positive control, run
  at W93.0: `grep -o -E "S[0-9]{4}"` over W93.0's `plan.md`, piped to `sort -u | wc -l`, printed 30,
  and over E3, which holds none, printed 0, so the id pattern finds ids where they are. Closed world:
  a judgement a reader disputes is noted and answered, not failed, unless its stated measurement
  re-takes differently (C2).
- **W93.2-C2** - Each row's measurement, re-taken by the verifier at the commit the document names,
  prints what the row says; a figure or quotation that re-takes differently fails. Broken-instrument
  output: a re-take at another commit can print a different figure for a correct row, which is why
  the commit is named. Unmeasured until W93.2.
- **W93.2-C3** - Each row whose verdict departs from the signal's filed premise quotes the operator's
  answer with the date and time it was given, and that time is earlier than the `at` time of the
  phase's implement gate entry (`progress/phases/W93.2/gates/implement/*.json`), the gate recorded
  once the document is written. Broken-instrument output: compared by date alone, a same-day order
  cannot be told either way; the comparison is by time. Unmeasured until W93.2.
- **W93.2-C4** - A script reading `~/.keel/private-names.txt` finds no entry, case-folded, in the
  judgement document, nor a user folder path (`C:\Users\` or `/c/Users/`, case-folded), nor this
  machine's name. Positive control: the same script run on a machine-local scratch file holding one
  list entry prints a hit. Unmeasured until W93.2.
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
  Unmeasured until W93.2.
- **W93.2-C7** - The enact record carries, for each act, the exact text approved at the human gate
  and the saved `signals-push` preview of each re-filing; and after the act: each new issue's title
  and body on `yasinkkhan/keel` (`gh issue view <n> -R yasinkkhan/keel --json title,body`) hold the
  approved title, detail and evidence, whitespace-normalised; each closing comment on
  `yasinkkhan/keel-records` (`gh issue view <n> -R yasinkkhan/keel-records --comments`) holds the
  approved resolution text, and for a REFILED one the new signal's id and issue link, in the form
  W93.1 ships. `post-enact`: the published texts exist only after the act. Broken-instrument output:
  a comparison against the stored record instead of the approved text would pass text changed
  between approval and filing.
- **W93.2-C8** - After enact, each of the 15 old records is no longer OPEN, with the verdict its row
  gave; each holding an issue has it CLOSED (`gh issue view <n> -R yasinkkhan/keel-records --json
  state`); each REFILED one names a new signal that is OPEN, project `keel`, with an issue on
  `yasinkkhan/keel`; every signal filed in W93.2 holds an issue; `signals-target` still prints
  `yasinkkhan/keel-records`. `post-enact`: the resolutions, closes and pushes are the enact acts.
  Broken-instrument output: a store read that matched no file prints no rows, which reads as nothing
  open; the verifier counts the 15 rows read.
- **W93.2-C9** - The enact record quotes the operator's answer on naming the project in reports;
  `signals-name`'s line for `keel` reads `code` if the answer kept the code, or the name-allowed form
  if it allowed the name, and `nameAllowed` in `~/.keel/project-codes.json` agrees; if the name was
  allowed, its `allowedAt` is earlier than the `created` time of every signal filed in W93.2.
  `post-enact`: the answer is applied at enact. Broken-instrument output: a check looking only for the
  word `keel` in `signals-name` passes under either answer; the third column decides it.

**Repos:** - · **Due:** - · **Enact:** in D8's order: the naming answer applied; each re-filing filed,
its preview saved and compared, pushed to `yasinkkhan/keel`, then its old record resolved REFILED with
`-CloseIssue`; each other resolution with `-CloseIssue` on `yasinkkhan/keel-records`.
**Reversible:** none (a signal ends once; a public issue cannot be unpublished) · **Observable:** yes
(`gh issue view`, the store). **Waiting risk:** the operator's answers on refuted premises and at the
human gate. **Risk:** high: public text; a private name or a wrong re-filing is published for good.
C4 to C7 bound it. **Out of scope:** fixing any live defect; the destination switch (W93.3); S0139 to
S0173.

### W93.3 (section 5 block)

Requirements:

| # | Requirement | Covered by |
|---|---|---|
| R1 | each of the 15 signals S0139, S0140, S0141, S0144, S0161, S0162, S0163, S0164, S0165, S0166, S0169, S0170, S0171, S0172, S0173 re-checked against keel as it stands that day, naming what was run or read and what it returned | C1, C2 |
| R2 | each given one verdict: fixed (PROMOTED, naming the change), unwanted (REJECTED), not reproducible (UNREPRODUCIBLE), or live (re-filed) | C1 |
| R3 | each refuted premise put to the operator before the judgement document is written, the answer recorded | C3 |
| R4 | each live signal's re-filing drafted in new words: title, detail, evidence, with no private-names entry, no user folder path, no machine name | C4, C5 |
| R5 | each re-filing draft and each resolution text names no person, credits nothing to anyone, and carries a Proposed lines: list quoting every line that cites no source | C6 |
| R6 | each act previewed by its exact text and confirmed; the published title, body and closing comment equal to the approved text | C7 |
| R7 | each resolution recorded and its old issue closed where it has one; each live signal filed anew, pushed to yasinkkhan/keel, and its old record ended REFILED into it | C8 |
| R8 | S0173 resolved with no push to the old repo; S0166's pending sighting not posted there | C9 |
| R9 | the signal destination of this machine set to yasinkkhan/keel after every one of the 30 is resolved and every signal filed in W93 is pushed | C10 |

Checks:

- **W93.3-C1** - As W93.2-C1, over this phase's 15 ids and `record/W93/W93.3-judgement.md`: one row
  per id by first cell, no other signal in a first cell, each row naming a command or file and what
  it printed and one of the four verdicts; the same two instruments. Positive control, run at
  W93.0: `grep -o -E "S[0-9]{4}"` over W93.0's `plan.md`, piped to `sort -u | wc -l`, printed 30;
  over E3 it printed 0. Closed world as W93.2-C1.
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
  that sit elsewhere. Unmeasured until W93.3.
- **W93.3-C7** - As W93.2-C7: each published title, body and closing comment holds the approved
  text, read with `gh issue view <n> -R yasinkkhan/keel --json title,body` and `gh issue view <n> -R
  yasinkkhan/keel-records --comments`, whitespace-normalised. `post-enact`: the published texts exist
  only after the act. Broken-instrument output: a comparison against the stored record instead of the
  approved text passes changed text.
- **W93.3-C8** - After enact, each of the 15 old records is no longer OPEN, with the verdict its row
  gave; each holding an issue has it CLOSED (`gh issue view <n> -R yasinkkhan/keel-records --json
  state`); each REFILED one names a new signal that is OPEN, project `keel`, with an issue on
  `yasinkkhan/keel`. `post-enact`. Broken-instrument output: a store read that matched no file prints
  no rows; the verifier counts the 15 rows read.
- **W93.3-C9** - After enact, S0173 still has no `issue` and S0166's sighting that had no
  `commentUrl` still has none, while both records are terminal; `gh issue list -R
  yasinkkhan/keel-records --state all --json number,createdAt` shows no issue created on or after
  W93.3's enact date. `post-enact`. Broken-instrument output: a failed `gh` call prints nothing, which
  reads as no new issue; the verifier checks its exit code is 0.
- **W93.3-C10** - After enact, `signals-target` prints `yasinkkhan/keel`; the store holds no OPEN
  record among the 30 ids; every signal filed in W93.2 and W93.3 holds an issue; and the modification
  time of `~/.keel/signals-target.txt` is later than the latest `resolvedAt` of the 30 (W93.1 writes
  `resolvedAt` for REFILED). `post-enact`. Broken-instrument output: a switch made before the last
  resolution reads clean on the first three clauses; the time comparison fails it.

**Repos:** - · **Due:** - · **Enact:** as W93.2 for its batch, in D8's order (S0173 resolved without
`-CloseIssue`, having no issue), then `signals-target -Repo yasinkkhan/keel`. **Reversible:** none,
as W93.2 (the destination itself can be changed back) · **Observable:** yes. **Waiting risk:** as
W93.2. **Risk:** high, as W93.2, plus the destination switch, after which every project on this
machine reports to the public repo (E3 D5), guarded by the push preview and findings check. **Out of
scope:** fixing any live defect; S0076 to S0138; any other project's signals.

## Fixed checks - W93.0, planning W93

- **W93.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W93.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W93.0-C3** - Each check in the spec's section 5 is numbered `W93.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W93.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W93.0-C5** - Every Decision row opens with a who-decided label.
- **W93.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W93.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W93.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Plan review round 1, answered

1. Nine checks lacked a C3 form: each now carries a broken-instrument output or `unmeasured` with a reason.
2. W93.3 written by reference: written out in full, R1 to R9 and C1 to C9, numbered on its own.
3. W93.2-C1's control named E3, which holds no ids (re-taken: 0 in E3, 30 in this plan): the control now states both outputs.
4. No check on preview-and-confirm: D8 added, and C6 in W93.2 and W93.3 compares each published text with the approved text.
5. Closing comments unreviewed: D6 puts every closing-comment text in the judgement document, and C5 covers them.
6. Order requirements checked by end state: W93.2-C8 compares the human gate's time with each push; W93.3-C9 compares the destination file's time with the last resolution.
7. Date granularity: C3 in both phases compares times, not dates.
8. `signals-name` check unable to fail: W93.2-C8 reads the third column and `nameAllowed`.
9. Backticks in the scope: scope cells written without backticks and passed in single quotes.
10. 26 or 30: put to the operator; all 30, decided by the operator (D2).
11. Section 5 fields missing: each phase block now carries Repos, Due, Enact with Reversible and Observable, Waiting risk, Risk and Out of scope.

## Plan review round 2, answered

1. Apostrophes in two scope cells: the cells are reworded with no apostrophe, and Changes item 2 says the cells hold neither a backtick nor an apostrophe.
2. `signals-push` previews only a filed signal: D8 now approves the exact `signal` command and text at the human gate, files a re-filing only at enact, and compares its saved preview with the approved text before `-Apply`; a refused draft is never filed. C8 and C10 require every signal filed in W93 to hold an issue.
3. The REFILED closing comment's link is unknown at the human gate: D8 approves its `-Detail` text and the form W93.1 ships; C7 checks the comment holds the approved text plus the new id and link.
4. Naming answer ordered after the pushes: D8 applies it first at enact; W93.2-C9 compares `allowedAt` with each new signal's `created`.
5. C3 read a commit that does not exist at verify: C3 now compares the answer's time with the implement gate entry's `at`.
6. C1 failed rows citing related ids: D6 fixes the first cell as the signal judged, and C1 reads first cells only.
7. `signals` prints no per-verdict counts (re-taken: 82 `PROMOTED:` and 51 `PROMOTED (defect):`): W93.1-C5 compares the summary line and takes per-state counts from a loop over the store.
8. `gh` without `-R`: every `gh issue` command names its repo.
9. `resolvedAt` not asked of W93.1: R1, C1 and the W93.1 scope cell now require the resolution text and time.
10. `Proposed lines:` content unstated: D6 defines it, and C6 has the verifier read every line against the row's measurement.
11. New words and titles unchecked: C5 (eight-word runs) checks new words; C7 compares titles and bodies with the approved text.
