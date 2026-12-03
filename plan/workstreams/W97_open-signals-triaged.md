# W97 - The open signals triaged: each judged against keel today, the live ones fixed or planned

**Status: DELIVERED 2026-12-03 - closed out; every phase delivered.** · **Created:** 2026-12-03 · **Last updated:** 2026-12-03

**Parent:** project root
**Goals:** G3
**Repos:** none - this workstream produces no code
**Source:** the handoff `plan/handoffs/p-3f0f-run-w97-0-plan-the-triage-of-keel-s-open-signals.md`
and W93 section 9, which named this triage as possibly the highest-value next thing; planned at W97.0.
**Related:** W93 - re-filed the 29 signals this workstream triages; W94 and W95 - placed after W97,
and the fix workstreams W97 registers are placed among them.

<!-- keel:phases W97.1 run=W97.1 -->

---

## 1. The finding

Keel has 29 open signals about itself, S0174 to S0202, every one a re-filing made on 2026-12-03 by
W93, of an older signal that W93 judged still live in measurements taken at `bf42249` (2026-12-02)
and `bfa5504` (2026-12-03). None has been triaged: no verdict says which to fix, in what order, or
which to set aside. 18 of their predecessors had been deferred by earlier triages with return dates,
and the re-filing carried none of those dates across, so `status` shows none. W97 triages the 29 in
one phase, with one more signal it files for that lost-dates defect, and turns the verdicts into
queued work: one fix workstream per area the operator chooses.

**Measured 2026-12-03, at `803e831`:**

- `keel-state.ps1 status` (exit 0): next `W97.0 [plan]`; "29 open signal(s) filed from this project
  and not yet triaged in keel; all pushed as GitHub issues".
- `keel-state.ps1 signals -Cluster` (exit 0): wrong-doc 1, gap 26, friction 2; "0 deprioritised
  signal(s) DUE for review; 0 unscheduled (no return date)".
- A Python loop over `~/.keel/signals/*.json` (202 files) on field `state`: PROMOTED 133, REFILED 29,
  OPEN 29, REJECTED 9, UNREPRODUCIBLE 2. The 29 OPEN are S0174 to S0202, every one project `keel`,
  `created` 2026-12-03, holding issues #9 to #37 in id order. (A first loop on a field `status`, which
  no record holds, printed every record as None and was discarded.)
- `gh issue list -R yasinkkhan/keel --state open`: 29 numbers, 9 to 37, the same set as the stored
  `issue` values.
- The same loop: the 29 REFILED records' `refiledInto` fields name S0174 to S0202, one each.
- `git merge-base --is-ancestor 79f8f24 bf42249` succeeds (both W93 judgements post-date the last
  plugin release, 0.90.0); `git diff --no-renames --name-only bf42249 HEAD` and the same from
  `bfa5504`, with the records paths `progress/ plan/ record/ reference/` filtered out, each print one
  file, `.claude/rules/shell-and-measurement.md` (105 files unfiltered).
- The predecessors' last `judgements` entry, read with a Python loop: 18 DEPRIORITISED (S0174 to
  S0191), with review dates 2026-12-07 for 7 (S0175, S0186 to S0191), 2027-01-25 for 9 (S0174, S0176
  to S0183) and 2027-02-22 for 2 (S0184, S0185), made by W61.1, W64.1 or W72.1; no judgement for S0192
  to S0202; the 29 open records hold 0 judgements each.
- The wrapper `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`, read:
  `judge-signal -As` accepts CONFIRMED or DEPRIORITISED, requires `-Phase` (97) and, for
  DEPRIORITISED, `-ReviewOn` (95), and prints "It STAYS OPEN"; the `resolve-signal` arm reads no
  `$Phase` (`grep -o -i '\$Phase'` over it prints 0, over the `judge-signal` arm 5).
- Each open signal's detail, read in full from the store, groups by the part of keel it names into
  five areas: test suites and the validator 6 (S0175, S0186, S0187, S0188, S0189, S0200); the
  plugins gate 2 (S0184, S0185); the wrapper, its hooks and its hand-offs 10 (S0178, S0183, S0191,
  S0192, S0193, S0194, S0196, S0197, S0198, S0199); rules for checks and controls 7 (S0174, S0176,
  S0177, S0179, S0180, S0181, S0182); process, release and docs 4 (S0190, S0195, S0201, S0202). The
  surfaces they name exist at HEAD by `grep -o -F <token> <file> | wc -l`, for example
  `Write-SetComparison` 3 in `scripts/test-plugins-gate.ps1` and `UNCONTROLLED` 7 in
  `scripts/test-outward-guard.ps1`; control: `NoSuchToken_zz9` prints 0.
- `grep -o -i worktree` prints 0 over the wrapper, 0 over `plugins/*/skills/*/SKILL.md` and 0 over
  `CLAUDE.md` and `.claude/rules/*.md`; the positive control, the same command over a machine-local
  note about worktrees, prints 15. S0202's two figures re-take: `wc -l` of
  `plugins/keel-workflow/skills/keel-orchestrator/SKILL.md` prints 1264, and `cat
  plugins/*/skills/*/SKILL.md | wc -l` prints 4028.
- `keel-state.ps1 tree` and `order`: W97 at the project root, goal G3, holding only W97.0; the order
  is W97, W94, W95.

**Not read:**

- Whether each defect stands at HEAD: W97.1's work. The product files are unchanged since W93
  measured them, which D3 relies on.
- Each signal's evidence field, and the frozen records' triage documents that argued the earlier
  deferrals; W97.1 reads what it needs.
- Comments on the public issues: keel never reads comments back, and nothing here turns on them.

## 2. Scope decision - what this workstream does not repair

- **The fixes themselves.** Each area the operator chooses gets its own workstream, planned by its
  own planning phase; W97 fixes nothing (D1).
- **Re-filing.** No signal is re-filed; the 29 are already in the public repo in new words.
- **Not verified:** that the area each signal is put in is the best home for its fix; the area
  workstream's own planning re-measures that.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-03 | W97 triages first; its last act registers one fix workstream for each area the operator chooses, placed in the order the operator picks, each planned on its own later. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-03, approving option A put to them on this point at W97.0's investigate gate ("A, proceed with recommendation"). Rejected: fixing the six test-script defects inside W97 (B); one long workstream with the fixes as later phases after a re-plan (C); triage only (D). |
| **D2** | 2026-12-03 | The signals are triaged in one phase, not in batches. | **Proposed by the planning session.** W93 split 30 in two because each live one needed public text in new words; here the public text is one new report (D9) and any resolution's closing comment, and a confirmation or deferral is a local judgement that closes nothing. |
| **D3** | 2026-12-03 | A W93 measurement of a file still byte-identical at the triage commit is re-taken by showing it unchanged (`git diff --quiet <W93 commit> <triage commit> -- <path>`, exit 0); a measurement of a file that moved, of the store or of GitHub is re-run. The triage document names the commit it measured at. | **Proposed by the planning session.** Keeps the obligation to re-measure keel-produced material before acting on it, at the cost of a diff per file. |
| **D4** | 2026-12-03 | Verdicts and the verbs that record them: fix now is `judge-signal -As CONFIRMED -Phase W97.1` whose `-Detail` names the area workstream by id; defer is `judge-signal -As DEPRIORITISED -Phase W97.1 -ReviewOn <date>`; fixed is `resolve-signal -As PROMOTED -Addresses defect -CloseIssue`; unwanted is `resolve-signal -As REJECTED -CloseIssue`; not reproducible is `resolve-signal -As UNREPRODUCIBLE -CloseIssue`. `resolve-signal` records no phase, so the triage document is the record of which phase resolved a signal. | **Proposed by the planning session.** An instance fix leaves the defect live (the wrapper's rule). |
| **D5** | 2026-12-03 | Each of the 18 earlier deferrals is shown beside the new verdict, with its verdict, date and the phase that made it, read from the predecessor record; it is neither carried forward by default nor dropped. | **Proposed by the planning session.** They were the operator's earlier approvals (one order approved 2026-10-25), so they are shown as tradeoffs; D8 says when. |
| **D6** | 2026-12-03 | The fix workstreams are registered at the project root, not under an epic, each with `add-workstream -Id W<n> -Title <title> -Parent root -Goals <goals>`, which creates its planning phase W<n>.0, then placed with `order -Id`; W94 and W95 keep their order relative to each other. | **Proposed by the planning session.** Each area is one workstream, and an epic over them would group them without adding a decision or a ledger anyone reads. |
| **D7** | 2026-12-03 | W97.1 writes `record/W97/W97.1-triage.md`: under the heading `## Verdict table`, one row per signal whose first cell is the signal judged, then its area, its measurement, its earlier deferral if any, and its verdict; under `## Workstreams to register`, one entry per workstream (its id, title, goals, signals, place in the order); the operator's answers with their times; the new report's title, detail and evidence and each resolution text, each with a `Proposed lines:` list beside it; and a summary of counts. No table outside `## Verdict table` has a row starting `\| S`. | **Proposed by the planning session.** |
| **D8** | 2026-12-03 | The operator's choices are put to them before the triage document is written, at W97.1's investigate gate, with any refuted premise: which areas get a workstream now and their place relative to W94, and for each of the 18 earlier deferrals whether its date stands. A live signal whose area is not chosen is judged DEPRIORITISED with a return date, or declined if the operator says so. The human gate then approves the exact commands; a change made there edits the document, and another verify round follows before enact. | **Proposed by the planning session.** Keeps every choice the document records ahead of the verify that checks it. |
| **D9** | 2026-12-03 | W97.1 files one new signal for the defect that re-filing a signal carries none of the old record's judgements to the new one, written for the public repo, and triages it with the 29. It is filed locally at W97.1's implement step, so its id is in the document, and pushed at enact with `signals-push -Id <id>`, its preview compared with the approved text first. | **Proposed by the planning session**, following the operator's standing preference that a related defect is folded into the work at hand rather than queued. |
| **D10** | 2026-12-03 | Every act in W97.1 is previewed by its exact command at the human gate: the new report's push, each `add-workstream` and `order` with the id measured by `tree` at the gate, each `judge-signal` and `resolve-signal` with its `-Detail`. At enact, in this order: the new report pushed; the workstreams registered and placed, stopping before any judgement if an id the wrapper assigns differs from the one previewed; the judgements, naming the registered ids; then the resolutions with `-CloseIssue`. The enact record carries the approved commands, and each published text is compared with its approved text after the act. | **Proposed by the planning session.** `resolve-signal` has no preview mode, a closed issue cannot be reopened by keel, and a judgement should name a workstream that exists. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W97.1** | All 29 open signals (S0174 to S0202), and one new signal for the review dates lost in re-filing, re-checked against keel as it stands that day and triaged: each fixed, declined or not reproducible one resolved with its reason and its issue closed; each live one judged confirmed, naming the area workstream that will fix it, or deprioritised with a return date, beside its earlier deferral; one fix workstream registered per area the operator chooses, placed in the order the operator picks; each act previewed and confirmed | agent | - | - | record/W97/W97.1-triage.md; the signal store; issues on yasinkkhan/keel; the state (new workstreams and the order) | the new signal pushed; add-workstream and order; judgements; resolutions closing their issues on yasinkkhan/keel |

**Run order: W97.1, the only phase. The next runnable phase is W97.1.**

The scope cell holds no backtick and no apostrophe, so it is registered verbatim, in single quotes,
by `add-phase -Scope`.

## 5. Phases in detail

### Phase W97.1 - the open signals triaged

Each of S0174 to S0202 is re-checked against keel as it stands that day (D3) and triaged, with one
new signal filed for the lost review dates (D9). At the investigate gate a refuted premise, the
choice of areas and their order, and each earlier deferral are put to the operator (D8), who filed
every one, before the triage document is written. The document (D7) holds a verdict per signal with
its area and, for the 18 deferred before, the earlier verdict and date (D5); the workstreams to
register; the new report's text and each resolution text with their `Proposed lines:` lists. At the
human gate every act is shown by its exact command (D10). At enact the acts run in D10's order.

**The requirements this phase is asked to produce, enumerated:**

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

**Actor:** agent

**Checks - each must be able to fail:**

- **W97.1-C1** - The triage document's `## Verdict table` holds exactly one row for each of the 29
  ids and for the signal W97.1 filed (named in the document; in the store with phase W97.1), and no
  row for any other signal; each row names a command or file and what it printed, an area, and one of
  the five verdicts. Instrument: `awk -F'|' '/^## /{v=($0 ~ /^## Verdict/)} v && /^\| S[0-9]/{gsub(/
  /,"",$2); print $2}'` over the document, piped to `sort | uniq -c`: every id counted once, the set
  compared with this check's list and separately with the store's OPEN records at W97.1's grounding
  plus the new one (a second instrument). Positive control, run at W97.0: over
  `record/W93/W93.3-judgement.md` (whose table heading is `## Verdict table`) it printed 15 ids, each
  counted 1; over a scratch copy of that file with the S0140 row repeated directly below itself,
  inside the table section, it printed `2 S0140`; over a copy with that row appended at the end of the
  file, under a later heading, no id was counted twice; over `plan/epics/E3_one-public-repo.md` it
  printed nothing. Closed world: a judgement a reader disputes is noted and answered, not failed,
  unless its stated measurement re-takes differently (C2). (from D7)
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

**Repos:** -
**Due:** -
**Enact:** in D10's order: the new signal pushed with `signals-push -Id`; `add-workstream` and
`order` for each approved area; judgements; resolutions with `-CloseIssue` on `yasinkkhan/keel`.
  **Reversible:** none (a public issue cannot be unpublished; a resolution ends a signal once) ·
  **Observable:** yes (the store, `gh issue view`, `tree`, `order`)
**Waiting risk:** the operator's answers at the investigate gate and at the human gate.
**Risk:** medium: a live defect mis-triaged and closed publicly, which C3 and C8 bound; a workstream
registered with a wrong goal, which C9 bounds; a private name in the new public report, which C6 and
the push's own findings check bound.
**Out of scope for this phase:** planning or fixing any area; re-filing; W94 and W95 beyond their
place in the order.

#### Delivery record - W97.0 (planning, delivered 2026-12-03)

Everything above this heading is the plan as written; nothing in it was rewritten. What follows is
what happened.

W97.0 wrote this spec, registered W97.1 and wrote its prompt `plan/prompts/W97.1-prompt.md`. The
operator chose the shape at the investigate gate (D1) and approved the plan at the human gate on
2026-12-03. One plan review round (7 findings, answered before the spec was written) and one fresh
verify round: W97.0-C1 to C8 PASS, C8's post-enact half then answered after enact (the registered
row equals the section 4 row, scope compared character for character). The verifier's five notes are
answered in the delivery record, `progress/phases/W97.0/artifacts/delivery-record.md`: section 1's
105 files is the `bf42249` diff's count (the `bfa5504` diff lists 95), and 0.90.0 is the
keel-workflow plugin version whose marketplace release was 0.98.0; R2's reason goes in the verdict
cell that W97.1-C1 reads. Docs impact: none. Remaining phases: unchanged.

#### Delivery record - W97.1 (delivered 2026-12-03)

All 29 open signals were found live at `2088336` and judged CONFIRMED, with S0204 filed and published
as issue #38 for the review dates lost in re-filing. The triage is in `record/W97/W97.1-triage.md`.
The operator chose option A at the investigate gate (2026-12-03T12:17:37-05:00): three fix
workstreams instead of section 1's five areas, registered and placed at enact. W98 is the repo
scripts (9 signals), W99 the state tool (12), W100 skill text (9); the order is W97, W98, W99, W94,
W95, W100. The 18 earlier deferrals were shown and replaced, and no issue was closed. One plan review
round (4 findings). Three verify rounds, the phase's whole budget: round 1 FAIL on one live count,
round 2 FAIL on one public evidence line, which left S0203 superseded by S0204 and ended locally,
round 3 with no check failed. C8 and C9 PASS after enact. The full record is
`progress/phases/W97.1/artifacts/delivery-record.md`. Docs impact: none. Remaining phases: no phases
remain.

## 6. Out of scope

- **Fixing any defect**: the area workstreams W97.1 registers. **Decided by the operator** (D1).
- **W94 and W95**: unchanged, apart from where the new workstreams are placed relative to W94.
  **Proposed by the planning session.**
- **Re-filing any signal again**: the 29 are already public in new words. **Proposed by the planning
  session.**

## 7. Open questions

- Which areas get a workstream now, their order relative to W94, and whether each earlier deferral
  date stands: the operator's, at W97.1's investigate gate (D8).

## 8. Process lessons

- **A claim about what was put to the operator is checked against the question's own text, so that
  text goes on disk when the question is asked.** W97.1's investigation and one of its auto-resolved
  questions said a moved evidence path had been shown to the operator; the question as put did not
  mention it, and only the plan reviewer, finding the question's wording nowhere on disk, caught the
  claim. The question was then copied word for word into the investigation. (W97.1 friction 2.)

## 9. Was it worth it

*Judged 2026-12-03 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goal W97 claims, G3 (the system improves from friction that actually happened); rung 1 is
unavailable because the charter has no *Why this is worth doing* section.

**Did it achieve what it was for? Yes, as a precondition.** Every open signal was re-checked against
keel as it stood and found live, the defect in re-filing that lost 18 earlier review dates was filed
publicly as a signal of its own, and all 30 now name the workstream that will fix them: W98 (repo
scripts), W99 (the state tool) and W100 (skill text), placed in the order the operator chose. G3 is
still met only once those fixes ship; W97 fixed nothing, by design (D1). The triage deferred nothing,
so the ranking lives entirely in the order of the three workstreams. Every verify failure was in a
figure in the records or in published evidence, none in a verdict.

**Is the order still right?** What changed: the whole defect backlog is now sorted into three
workstreams, so nothing about keel's open defects is unplanned. The highest-value next thing is still
W98, as ordered: the smallest area, and its scripts are the checks the other two fixes will run
through. Nothing is proposed for dropping. G1 (plans survive sessions and gaps) and G6 (the ask
examined and the result judged) are still claimed by no workstream, as at W93's close; whether a
workstream should take them is a re-planning question for a fresh session.
