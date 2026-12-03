# W97.0 - plan

Planning phase for W97, "The open signals triaged: each judged against keel today, the live ones
fixed or planned". Kind `plan`; its checks are the eight fixed checks at the end. The brief is the
handoff `plan/handoffs/p-3f0f-run-w97-0-plan-the-triage-of-keel-s-open-signals.md`. The operator's
answer this plan rests on is recorded in `investigation.md` ("Put to the operator") and under D1.

Revised after plan review round 1 (7 findings; how each is answered is listed at the end).

## Changes

1. **`plan/workstreams/W97_open-signals-triaged.md`** (new): the spec, from `SPEC_TEMPLATE.md`,
   sections 1-9 in the template's order and columns, holding the outline below, with every section
   5 field of the template filled. Header: `Parent: project root`, `Goals: G3`, `Repos: none - this
   workstream produces no code`, and the line `<!-- keel:phases W97.1 run=W97.1 -->`. Written for
   the public repo: no private-names entry, no user folder path, no machine name; signals named by id
   and subject.
2. **State, at enact** (after the operator approves at the human gate), one row, owner the planner
   by default (`p-3f0f`, the only person), no `-Due`, no `-Needs`, no `-Repos`. `-Scope` is the
   phase table's scope cell verbatim, passed in single quotes from Git Bash; the cell holds no
   backtick and no apostrophe:
   - `keel-state.ps1 add-phase -Phase W97.1 -Scope '<W97.1 scope>' -Actor agent -RunOrder 1 -PromptPath plan/prompts/W97.1-prompt.md`
3. **`plan/prompts/W97.1-prompt.md`** (new, at the record gate): the one prompt, for W97.1, from
   `PHASE_PROMPT_TEMPLATE.md`; registered by the `-PromptPath` above.
4. **`reference/INDEX.md`**: rebuilt with `keel-index.ps1 -Write` after the spec and the prompt are
   written, in the order write, repair, rebuild, commit.
5. **This phase's artifacts** under `progress/phases/W97.0/artifacts/`, and the commit and push of
   the approved plan (a project that shares its progress pushes an approved plan at once).

## The spec's outline

### Section 1 (the finding)

Keel has 29 open signals about itself, S0174 to S0202, every one a re-filing made on 2026-12-03 by
W93, of an older signal that W93 judged still live in measurements taken at `bf42249` (2026-12-02)
and `bfa5504` (2026-12-03). None has been triaged: no verdict says which to fix, in what order, or
which to set aside. 18 of their predecessors had been deferred by earlier triages with return dates,
and the re-filing carried none of those dates across, so `status` shows none. W97 triages the 29 in
one phase, with one more signal it files for that lost-dates defect, and turns the verdicts into
queued work: one fix workstream per area the operator chooses.

Measured 2026-12-03 at `803e831`, each item with its command and output as `grounding.md` and
`investigation.md` record them:

- `keel-state.ps1 status` (exit 0): next `W97.0 [plan]`; "29 open signal(s) ... all pushed as GitHub
  issues".
- `keel-state.ps1 signals -Cluster`: wrong-doc 1, gap 26, friction 2; "0 deprioritised signal(s) DUE
  for review; 0 unscheduled".
- A Python loop over `~/.keel/signals/*.json` (202 files) on field `state`: PROMOTED 133, REFILED 29,
  OPEN 29, REJECTED 9, UNREPRODUCIBLE 2; the 29 OPEN are S0174 to S0202, project `keel`, `created`
  2026-12-03, issues #9 to #37. (A first loop on a field `status`, which no record holds, printed
  every record as None and was discarded.)
- `gh issue list -R yasinkkhan/keel --state open`: 29 numbers, 9 to 37, the stored set.
- The same loop: the 29 REFILED records' `refiledInto` name S0174 to S0202, one each.
- `git merge-base --is-ancestor 79f8f24 bf42249` succeeds; `git diff --no-renames --name-only
  bf42249 HEAD` and `bfa5504 HEAD`, records paths filtered out, each print one file,
  `.claude/rules/shell-and-measurement.md` (105 files unfiltered).
- The predecessors' last `judgements` entry: 18 DEPRIORITISED (S0174 to S0191), review 2026-12-07
  for 7, 2027-01-25 for 9, 2027-02-22 for 2, by W61.1, W64.1 or W72.1; none for S0192 to S0202; the 29
  open records hold 0 judgements each.
- The wrapper, read: `judge-signal -As` is CONFIRMED or DEPRIORITISED, `-Phase` required, `-ReviewOn`
  required for DEPRIORITISED; the `resolve-signal` arm reads no `$Phase` (`grep -o -i '\$Phase'` over
  it prints 0, over the `judge-signal` arm 5).
- The five areas by each signal's filed text (investigation section 1), with the surfaces each names
  spot-checked by `grep -o -F <token> <file> | wc -l` (for example `Write-SetComparison` 3 in
  `scripts/test-plugins-gate.ps1`); control `NoSuchToken_zz9` 0; `grep -o -i worktree` prints 0 over
  the wrapper, the skills and the rules, and 15 over a note about worktrees; S0202's figures 1264 and
  4028 re-taken by `wc -l`.
- `tree` and `order`: W97 at the root, goal G3, only W97.0; order W97, W94, W95.

Not read: whether each defect stands at HEAD (W97.1's work; the product files are unchanged since
W93 measured them); each signal's evidence field; the frozen records' triage documents; comments on
the public issues.

### Section 2 (scope)

- **The fixes themselves.** Each area the operator chooses gets its own workstream, planned by its
  own planning phase; W97 fixes nothing. (from D1)
- **Re-filing.** No signal is re-filed; the 29 are already in the public repo in new words.
- **Not verified:** that the area each signal is put in is the best home for its fix; the area
  workstream's own planning re-measures that.

### Section 3 (decisions, dated 2026-12-03)

- **D1** - W97 triages first; its last act registers one fix workstream for each area the operator
  chooses, placed in the order the operator picks, each planned on its own later. *Decided by the
  operator, Yasin Khan (p-3f0f), 2026-12-03, approving option A put to them on this point at W97.0's
  investigate gate ("A, proceed with recommendation").* Rejected: fixing the six test-script defects
  inside W97 (B); one long workstream with the fixes as later phases after a re-plan (C); triage only
  (D).
- **D2** - The signals are triaged in one phase, not batches. *Proposed by the planning session.*
  W93 split 30 in two because each live one needed public text in new words; here the public text
  is one new report (D9) and any resolution's closing comment, and a confirmation or deferral is a
  local judgement that closes nothing.
- **D3** - A W93 measurement of a file still byte-identical at HEAD is re-taken by showing it
  unchanged (`git diff --quiet <W93 commit> <triage commit> -- <path>`, exit 0); a measurement of a
  file that moved, of the store or of GitHub is re-run. The triage document names the commit it
  measured at. *Proposed by the planning session.* Keeps the re-measurement obligation at a diff per
  file.
- **D4** - Verdicts and the verbs that record them: fix now is `judge-signal -As CONFIRMED -Phase
  W97.1` whose `-Detail` names the area workstream by id; defer is `judge-signal -As DEPRIORITISED
  -Phase W97.1 -ReviewOn <date>`; fixed is `resolve-signal -As PROMOTED -Addresses defect
  -CloseIssue`; unwanted is `resolve-signal -As REJECTED -CloseIssue`; not reproducible is
  `resolve-signal -As UNREPRODUCIBLE -CloseIssue`. `resolve-signal` records no phase, so the triage
  document is the record of which phase resolved a signal. *Proposed by the planning session.* An
  instance fix leaves the defect live (the wrapper's rule).
- **D5** - Each of the 18 earlier deferrals is shown beside the new verdict, with its verdict, date
  and the phase that made it, read from the predecessor record; it is neither carried forward by
  default nor dropped. *Proposed by the planning session.* They were the operator's earlier approvals
  (one order approved 2026-10-25), so they are shown as tradeoffs (D8 says when).
- **D6** - The fix workstreams are registered at the project root, not under an epic, each with
  `add-workstream -Id W<n> -Title <title> -Parent root -Goals <goals>`, which creates its planning
  phase W<n>.0, then placed with `order -Id`; W94 and W95 keep their order relative to each other.
  *Proposed by the planning session.* Each area is one workstream, and an epic over them would group
  them without adding a decision or a ledger anyone reads.
- **D7** - W97.1 writes `record/W97/W97.1-triage.md`: under the heading `## Verdict table`, one row
  per signal whose first cell is the signal judged, then its area, its measurement, its earlier
  deferral if any, and its verdict; under `## Workstreams to register`, one entry per workstream
  (its id, title, goals, signals, place in the order); the operator's answers with their times; the
  new report's title, detail and evidence and each resolution text, each with a `Proposed lines:`
  list beside it; and a summary of counts. No table outside `## Verdict table` has a row starting
  `| S`. *Proposed by the planning session.*
- **D8** - The operator's choices are put to them before the triage document is written, at W97.1's
  investigate gate, with any refuted premise: which areas get a workstream now and their place
  relative to W94, and for each of the 18 earlier deferrals whether its date stands. A live signal
  whose area is not chosen is judged DEPRIORITISED with a return date, or declined if the operator
  says so. The human gate then approves the exact commands; a change made there edits the document,
  and another verify round follows before enact. *Proposed by the planning session.* Keeps every
  choice the document records ahead of the verify that checks it.
- **D9** - W97.1 files one new signal for the defect that re-filing a signal carries none of the old
  record's judgements to the new one (this phase's friction 1), written for the public repo, and
  triages it with the 29. It is filed locally at W97.1's implement step, so its id is in the
  document, and pushed at enact with `signals-push -Id <id>`, its preview compared with the approved
  text first. *Proposed by the planning session,* following the operator's standing preference that a
  related defect is folded into the work at hand rather than queued.
- **D10** - Every act in W97.1 is previewed by its exact command at the human gate: the new report's
  push, each `add-workstream` and `order` with the id measured by `tree` at the gate, each
  `judge-signal` and `resolve-signal` with its `-Detail`. At enact, in this order: the new report
  pushed; the workstreams registered and placed, stopping before any judgement if an id the wrapper
  assigns differs from the one previewed; the judgements, naming the registered ids; then the
  resolutions with `-CloseIssue`. The enact record carries the approved commands, and each published
  text is compared with its approved text after the act. *Proposed by the planning session.*
  `resolve-signal` has no preview mode, a closed issue cannot be reopened by keel, and a judgement
  should name a workstream that exists.

### Section 6 (out of scope)

- **Fixing any defect**: the area workstreams. *Decided by the operator* (D1).
- **W94 and W95**: unchanged, apart from where the new workstreams are placed relative to W94.
  *Proposed by the planning session.*
- **Re-filing any signal again**: the 29 are already public in new words. *Proposed by the planning
  session.*

### Section 7 (open questions)

- Which areas get a workstream now, their order relative to W94, and whether each earlier deferral
  date stands: the operator's, at W97.1's investigate gate (D8).

### Phase table (scope cell without backticks or apostrophes)

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W97.1** | All 29 open signals (S0174 to S0202), and one new signal for the review dates lost in re-filing, re-checked against keel as it stands that day and triaged: each fixed, declined or not reproducible one resolved with its reason and its issue closed; each live one judged confirmed, naming the area workstream that will fix it, or deprioritised with a return date, beside its earlier deferral; one fix workstream registered per area the operator chooses, placed in the order the operator picks; each act previewed and confirmed | agent | - | - | record/W97/W97.1-triage.md; the signal store; issues on yasinkkhan/keel; the state (new workstreams and the order) | the new signal pushed; add-workstream and order; judgements; resolutions closing their issues on yasinkkhan/keel |

**Run order: W97.1, the only phase. The next runnable phase is W97.1.**

### W97.1 (section 5 block)

Each of S0174 to S0202 is re-checked against keel as it stands that day (D3) and triaged, with one
new signal filed for the lost review dates (D9). At the investigate gate a refuted premise, the
choice of areas and their order, and each earlier deferral are put to the operator (D8), who filed
every one, before the triage document is written. The document (D7) holds a verdict per signal with
its area and, for the 18 deferred before, the earlier verdict and date (D5); the workstreams to
register; the new report's text and each resolution text with their `Proposed lines:` lists. At the
human gate every act is shown by its exact command (D10). At enact the acts run in D10's order.

The requirements, enumerated:

| # | Requirement | Covered by |
|---|---|---|
| R1 | each of the 29 signals S0174 to S0202, and the new signal, re-checked against keel as it stands that day, naming what was run or read and what it returned | W97.1-C1, W97.1-C2 |
| R2 | each given one verdict with its reason: confirmed, deprioritised, fixed, declined or not reproducible | W97.1-C1 |
| R3 | each refuted premise, the choice of areas and order, and each earlier deferral put to the operator before the triage document is written, the answers recorded | W97.1-C3 |
| R4 | each earlier deferral shown beside the new verdict | W97.1-C4 |
| R5 | each confirmed one names the area workstream that will fix it; each deprioritised one carries a return date | W97.1-C5, W97.1-C8 |
| R6 | one new signal filed for the review dates lost in re-filing, written for the public repo | W97.1-C6, W97.1-C7, W97.1-C8 |
| R7 | the new report and each resolution text name no person, credit nothing to anyone, carry a Proposed lines list, and hold no private name | W97.1-C6, W97.1-C7 |
| R8 | each act previewed by its exact command and confirmed; each published text equal to its approved text | W97.1-C8 |
| R9 | each fixed, declined or not reproducible signal resolved and its issue closed; each live one judged as its row says | W97.1-C8 |
| R10 | one fix workstream registered per area the operator chooses, placed in the order the operator picks | W97.1-C9 |
| R11 | the triage document's counts are true of its table | W97.1-C10 |

Actor: agent.

Checks - each must be able to fail:

- **W97.1-C1** - The triage document's `## Verdict table` holds exactly one row for each of the 29
  ids and for the signal W97.1 filed (named in the document; in the store with phase W97.1), and no
  row for any other signal; each row names a command or file and what it printed, an area, and one of
  the five verdicts. Instrument: `awk -F'|' '/^## /{v=($0 ~ /^## Verdict/)} v && /^\| S[0-9]/{gsub(/
  /,"",$2); print $2}'` over the document, piped to `sort | uniq -c`: every id counted once, the set
  compared with this check's list and separately with the store's OPEN records at W97.1's grounding
  plus the new one (a second instrument). Positive control, run at W97.0: over
  `record/W93/W93.3-judgement.md` (whose table heading is `## Verdict table`) it printed 15 ids, each
  counted 1; over a scratch copy of that file with the S0140 row repeated directly below itself, inside
  the table section, it printed `2 S0140`; over a copy with that row appended at the end of the file,
  under a later heading, no id was counted twice; over `plan/epics/E3_one-public-repo.md` it printed
  nothing. Closed world: a
  judgement a reader disputes is noted and answered, not failed, unless its stated measurement
  re-takes differently (C2). (from D7)
- **W97.1-C2** - Each row's measurement, re-taken by the verifier at the commit the document names,
  prints what the row says; for a row resting on an unchanged file, `git diff --quiet <W93 commit>
  <that commit> -- <path>` exits 0. A figure or quotation that re-takes differently fails.
  Broken-instrument output: a diff run against HEAD instead of the named commit can show a change
  made after the document was written, which is why the commit is named. Unmeasured until W97.1.
  (from D3)
- **W97.1-C3** - The document quotes the operator's answers, each with the date and time it was
  given, on: each row whose verdict is fixed, declined or not reproducible, or whose measurement
  departs from the signal's filed premise; the areas chosen and their order; and each of the 18
  earlier deferrals. Each time is earlier than the `at` time of the phase's implement gate entry
  (`progress/phases/W97.1/gates/implement/*.json`). Broken-instrument output: compared by date alone,
  a same-day order cannot be told either way; the comparison is by time, both read with their
  offset. Unmeasured until W97.1. (from D8)
- **W97.1-C4** - Each of the 18 signals S0174 to S0191 shows, beside its new verdict, the earlier
  verdict, return date and phase of its predecessor's last judgement, and these equal the predecessor
  record's. Closed world over those 18. Instrument: a Python read of each REFILED record whose
  `refiledInto` is the row's signal, taking its last `judgements` entry (`as`, `reviewOn`, `phase`).
  Positive control, run at W97.0: that read printed DEPRIORITISED for all 18, with W61.1, W64.1 or
  W72.1 and the dates 2026-12-07 (7), 2027-01-25 (9) and 2027-02-22 (2), and printed no judgement for
  S0192 to S0202. (from D5)
- **W97.1-C5** - Each CONFIRMED row names, by id, a workstream under `## Workstreams to register`, and
  that entry names the row's signal; each DEPRIORITISED row carries a return date in `yyyy-MM-dd`
  later than the document's date. Broken-instrument output: matching by a word shared with a
  workstream's title passes a row naming a workstream not on the list; the match is by id.
  Unmeasured until W97.1. (from D4, D7)
- **W97.1-C6** - A script reading `~/.keel/private-names.txt` finds no entry in the triage document,
  nor a user folder path (the Users folder followed by a name, in either slash form, case-folded),
  nor this machine's name. Each entry is matched as the wrapper's own matcher (`Get-PnMatcher`) does:
  a plain entry anywhere, in any case; a `word:` entry as a whole word, with case. The list held 68
  lines at W97.0 (`grep -c` per form: 9 `word:`, 20 comments, the rest plain). Positive control: the
  script run on a machine-local scratch file holding one plain entry in another case and one `word:`
  entry as a whole word prints two hits, and the same `word:` entry inside a longer word prints none.
  Unmeasured until W97.1.
- **W97.1-C7** - The new report's title, detail and evidence, and each resolution text, has its own
  `Proposed lines:` list beside it (`Proposed lines: none` counts); the verifier reads every line of
  each against its row's measurement, and a line citing no source that the list omits fails, as does
  any line naming a person or crediting a decision, wish or statement to anyone. Closed world over
  those texts: each is answered. Broken-instrument output: counting `Proposed lines:` markers without
  pairing each to its text passes markers that sit elsewhere; the verifier pairs them. Unmeasured
  until W97.1.
- **W97.1-C8** - After enact: the new signal holds an issue on `yasinkkhan/keel` whose title and body
  (`gh issue view <n> -R yasinkkhan/keel --json title,body`) hold the approved title, detail and
  evidence, whitespace-normalised; each record reads as its row says, a CONFIRMED or DEPRIORITISED one
  still OPEN with a last judgement of that verdict, phase W97.1, its return date, and for CONFIRMED a
  detail naming the id of a workstream registered under C9; a resolved one in the resolved state with
  its issue CLOSED (`--json state`) and a last comment holding the approved resolution text
  (`--comments`); the enact record carries each approved command. `post-enact`: the push,
  judgements, resolutions and closes are the enact acts. Broken-instrument output: a store read that
  matched no file prints no rows, which reads as nothing changed; the verifier counts the 30 records
  read. (from D4, D9, D10)
- **W97.1-C9** - After enact: each workstream the operator approved is in `tree` at the project
  root with the approved id, title and goals and a planning phase W<n>.0, every goal it names exists,
  and `order` lists the approved workstreams and W94 and W95 in the approved order. `post-enact`: the
  registration is the enact act. Broken-instrument output: a check reading only `tree` passes a
  workstream registered but left unplaced; `order` is read as well. (from D1, D6)
- **W97.1-C10** - Each count the triage document states (verdicts by kind, signals by area,
  workstreams proposed) equals the count taken from its own verdict table and list, re-counted by the
  verifier with `awk` over the table. Broken-instrument output: a count taken from the summary
  instead of the table agrees with itself. Unmeasured until W97.1.

Repos: -. Due: -. Enact: in D10's order: the new signal pushed; `add-workstream` and `order` for each
approved area; judgements; resolutions with `-CloseIssue` on `yasinkkhan/keel`. Reversible: none (a
public issue cannot be unpublished; a resolution ends a signal once) · Observable: yes (the store,
`gh issue view`, `tree`, `order`). Waiting risk: the operator's answers at the investigate gate and at
the human gate. Risk: medium: a mis-triaged live defect closed publicly, which C3 and C8 bound; a
workstream registered with a wrong goal, which C9 bounds; a private name in the new public report,
which C6 and the push's own findings check bound. Out of scope: planning or fixing any area;
re-filing; W94 and W95 beyond their place in the order.

## Fixed checks - W97.0, planning W97

- **W97.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W97.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W97.0-C3** - Each check in the spec's section 5 is numbered `W97.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W97.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W97.0-C5** - Every Decision row opens with a who-decided label.
- **W97.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W97.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W97.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Plan review round 1, answered

1. Workstream ids previewed before they exist (defect): D10 now registers the workstreams before
   the judgements, previews each id as measured by `tree` at the human gate, and stops before any
   judgement if the wrapper assigns a different id; C8 checks each stored CONFIRMED detail names a
   registered id.
2. Area and deferral choices left until after verify (gap): D8 puts them to the operator at W97.1's
   investigate gate, says what a live signal whose area is not chosen becomes, and requires another
   verify round after any change at the human gate; C3 covers those answers.
3. `resolve-signal` reads no `-Phase` (defect, re-taken: 0 over its arm, 5 over `judge-signal`'s):
   D4 now gives `-Phase` to `judge-signal` only and makes the triage document the record of which
   phase resolved a signal; section 1 carries the measurement.
4. Re-filing date (defect, re-taken from the store's `created`): section 1 now says the re-filings
   were made on 2026-12-03, from measurements at `bf42249` and `bfa5504`.
5. C6's case rule contradicted the `word:` form (defect, re-read in `Get-PnMatcher`): C6 now matches
   as that function does, and its control includes a `word:` entry inside a longer word, which must
   not hit.
6. An exclusion written before it was put to the operator (defect): the lost-dates defect is no
   longer excluded; D9 folds it into W97.1, following the operator's standing preference, and section
   6's rows each carry a who-decided label.
7. C1's control could not see a duplicate (gap): C1 now reads only rows under `## Verdict table` and
   counts each id with `uniq -c`; the control printed 15 ids counted 1 over W93.3's document and `2
   S0140` over a scratch copy with that row repeated inside the table (a first copy appended the row
   at the end of the file, outside the table, where the scoped reader rightly did not count it).
