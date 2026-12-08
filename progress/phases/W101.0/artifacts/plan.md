# W101.0 - plan

Planning phase for W101, "The open signals triaged again: each judged against keel 0.99.0, the
dashboard request weighed first". Kind `plan`; its checks are the eight fixed checks at the end. The
brief is the handoff `plan/handoffs/p-3f0f-run-w101-0-plan-w101-the-triage-of-keel-s-open-s.md`. The
operator's answer this plan rests on (option A, 2026-12-07T22:12-05:00) is recorded in
`investigation.md` under "The operator's answer" and becomes D1.

Revised after plan review round 1 (13 findings; how each is answered is listed at the end).

## Changes

1. **`plan/workstreams/W101_open-signals-triaged-again.md`** (new): the spec, from
   `SPEC_TEMPLATE.md`, sections 1-9 in the template's order, holding the draft below, with every
   section 5 field of the template filled. Header, every line the template carries: the `Status:`,
   `Created:` and `Last updated:` line (PLANNED, 2026-12-07), `Parent: project root`, `Goals: G3`,
   `Repos: none - this workstream produces no code`, `Source:` (the W101.0 handoff, and #40 and #48),
   `Related:` (W97, which judged the nine W100 signals; W100, W94 and W95, the open work the triage
   may send fixes to or place work among), and the line `<!-- keel:phases W101.1 run=W101.1 -->`. Written
   for the public repo: no private-names entry, no user folder path, no machine name; signals named by
   id, issue number and subject.
2. **State, at enact** (after the operator approves at the human gate), one row, owner the planner by
   default (`p-3f0f`, the only person), no `-Due`, no `-Needs`, no `-Repos`. `-Scope` is the section 4
   scope cell verbatim, passed in single quotes from Git Bash; the cell holds no backtick and no
   apostrophe:
   - `keel-state.ps1 add-phase -Phase W101.1 -Scope '<W101.1 scope cell>' -Actor agent -RunOrder 1 -PromptPath plan/prompts/W101.1-prompt.md`
3. **`plan/prompts/W101.1-prompt.md`** (new, at the record gate): the one prompt, for W101.1, from
   `PHASE_PROMPT_TEMPLATE.md`; registered by the `-PromptPath` above.
4. **`reference/INDEX.md`**: rebuilt with `keel-index.ps1 -Write` after the spec and the prompt are
   written, in the order write, repair, rebuild, commit.
5. **This phase's artifacts** under `progress/phases/W101.0/artifacts/` (grounding, investigation,
   this plan, act log, verify report, enact and delivery records), and the commit and push of the
   approved plan: a project that shares its progress pushes an approved plan at once.

## The spec, drafted

### Section 1 - the finding

Keel has 19 open reports about itself on `yasinkkhan/keel`. Nine (S0174, S0176, S0177, S0179, S0180,
S0181, S0182, S0190, S0202) were judged CONFIRMED by W97.1 at `2088336` and wait for W100, the skill
text workstream, which is not yet planned; the files they concern have moved since. Four (S0205 to
S0208) were filed here during W98 and W99 and never judged. Six (issues #39 to #43 and #48) were filed
from another machine's work copy of keel and are not in this machine's store at all. Two of those six,
#40 and #48, are one request: a local web dashboard for keel's projects, which the operator has said
is the signal they most want weighed first, while the triage points out any existing defects that
make more sense to fix before it. W101 triages all 19 in one phase, the dashboard first, and turns the
verdicts into queued work.

**Measured 2026-12-07 at `05d2eaf`**, each item as `grounding.md` and `investigation.md` record it:

- `keel-state.ps1 status` (exit 0): next `W101.0 [plan]`; "13 open signal(s) filed from this project
  and not yet triaged in keel; all pushed as GitHub issues".
- `keel-state.ps1 signals -Cluster` (exit 0): refusal 1, gap 12; "0 deprioritised signal(s) DUE for
  review; 0 unscheduled (no return date)".
- A Python loop over `~/.keel/signals/*.json` (208 files) on field `state`: PROMOTED 154, REFILED 29,
  OPEN 13, REJECTED 10, UNREPRODUCIBLE 2. The 13 OPEN, all project `keel`: the nine above, each with
  a last judgement CONFIRMED at W97.1; S0205 (#44, gap), S0206 (#45, refusal), S0207 (#46, gap),
  S0208 (#47, gap), each with no judgement.
- `gh issue list -R yasinkkhan/keel --state open --limit 100`: 19 issues, #9, #11, #12, #14, #15, #16,
  #17, #25, #37, #39 to #48. The handoff counted 18 ending at #47 and named the dashboard request as
  #40 alone; #48 was created 2026-12-08T02:54:11Z, two minutes before the handoff was written, and is
  the fuller brief for the same request. The handoff is the stale side on both points.
- `gh issue view <n> -R yasinkkhan/keel` for #39 to #43 and #48 (0 comments each): all filed from
  machine `m-d023b52b`, project code `proj-1daabc06`. #39 friction ("Asking the human" obligation 4
  failed three times while loaded); #40 gap (a live diagram of a project's progress, starting its next
  session from it); #41 wrong-doc (`resolve-signal` says an issue is still OPEN without reading it);
  #42 gap (suites that move USERPROFILE set no `PSModuleAnalysisCachePath`); #43 gap (`revise-phase
  -Repos` cannot clear a phase's repos); #48 gap, the full dashboard brief, which asks for a
  workstream that investigates first and then four slices.
- A Python read of every record's `issue` for 39, 40, 41, 42, 43 and 48: one record each, S0035 to
  S0039 and S0044, all PROMOTED with an `issueUrl` on `yasinkkhan/keel-records`, the old repo's
  issues of the same numbers. Positive control: issue 44 is held twice, S0040 on keel-records and
  S0205 on keel. The `adopt-signal` arm of the wrapper refuses a second record for one issue by repo
  and number, so adopting the six from `yasinkkhan/keel` is not refused. The highest local id is
  S0208.
- Spot checks at HEAD (the triage re-takes each):
  - #41: `grep -n -i 'still OPEN on GitHub'` over the wrapper prints one line, 10323.
  - #43: the wrapper's help has `revise-phase -Needs <ids|none>` and no `-Repos` form with `none`.
  - #42: `git grep -l PSModuleAnalysisCachePath` prints nothing, exit 1; control, `git grep -l
    'function Split-Csv'` prints the wrapper's path, exit 0. `git grep -l -E
    '\$env:USERPROFILE\s*=' -- 'scripts/test-*.ps1' | wc -l` prints 10, where #42 said 9.
  - S0206: `grep -n -F '(?ms)^param'` over `scripts/check-suite-docs.ps1` prints line 1279.
  - S0207: `VERIFIER_BRIEF.md` flattened with `tr '\n' ' '`, then `grep -oiE 'user +(folder|path)|
    private|redact|committed|absolute path[^}]*'`, prints `committed` once and `absolute path to the
    project folder` once (a placeholder the dispatching session fills), and nothing for the other
    three: the brief hands the verifier an absolute path and says nothing about what a committed
    report may quote.
  - S0208: `grep -n 'function ConvertTo-SpStamp'` prints line 915; `grep -n -i DateKind` prints
    nothing, exit 1, over the same file in which the first grep matched.
- `git diff --no-renames --name-only 2088336 HEAD -- plugins scripts`: 17 files, among them
  `keel-plan-workstream/SKILL.md`, `keel-run-phase/SKILL.md`, `keel-close-workstream/SKILL.md` and
  the wrapper.
- `git tag --points-at 411f560`: `v0.99.0`; marketplace version 0.99.0.
- `CHARTER.md` section 2: keel "grows by deepening what exists, and the default answer to a new thing
  is no". `DESIGN-CHARTER.md` P25: "`gap` and `friction` wait for a second project or an argued
  exception".
- `grep -rli dashboard plan/ record/ reference/ CHARTER.md plugins/`: only the W101.0 handoff.
  Control: `grep -rli worktree plan/` prints seven files.
- The nine W100 signals' judgements, a Python read of each record: one judgement each, CONFIRMED,
  phase W97.1, at 2026-12-03T13:12 to 13:13, each detail naming W100; W97's delivery record says the
  operator chose that placement at W97.1's investigate gate (2026-12-03T12:17:37-05:00).
- `tree`, `goal-coverage`, `order`: W101 at the root, G3, holding W101.0; open beside it W94, W95 and
  W100, each holding only its planning phase; order #1 W101, #2 W94, #3 W95, #4 W100; G1 and G6
  UNADDRESSED in both readings. `add-epic` exists (`-Id`, `-Title`, `-Groups` required); the only
  epic is E3.

**Not read:**

- Whether each defect stands at HEAD in full: W101.1's work.
- The six other-machine signals' records on that machine, and the work copy's dashboard source,
  which #48 says is not public: the issue text is what keel receives.
- Comments on the issues: keel never reads comments back, and each of the six has none.

### Section 2 - what this workstream does not repair

- **The fixes and the dashboard itself.** Each piece of work the operator chooses gets its own
  workstream or epic, planned by its own planning phase; W101 builds and fixes nothing (D1).
- **Re-filing in new words.** No signal is re-filed for its wording; REFILED is used only where one
  open signal already carries another's defect (D4).
- **Not verified:** that the area each signal is put in is the best home for its fix; the receiving
  work's planning re-measures that.

### Section 3 - decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| D1 | 2026-12-07 | W101 is one triage phase, W101.1, which judges all 19 open signals, puts the dashboard request to the operator first, and registers the work the operator chooses, in the order the operator picks. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-07, approving option A put to them on this point at W101.0's investigate gate ("A, proceed with recommendation"). Rejected: the dashboard judged alone in a session of its own first (B); the dashboard planned directly without a triage verdict (C). |
| D2 | 2026-12-07 | The six issues filed from another machine are brought into this store as the first act of W101.1's enact step, after the human gate has approved each exact command: `adopt-signal -Project <the issue's project code> -Phase <the issue's phase> -Kind <the issue's kind> -Issue <n> -Id <the issue's signal id> -Name <the issue's machine code>`, in issue-number order, the project, phase and id read from the issue's bold first line and the kind and machine from its table. The triage document names each by issue number and by the local id it is expected to receive (the next free ids after the highest held at the human gate, re-measured there); if an id the wrapper assigns differs, enact stops before any other act. | **Proposed by the planning session.** A verdict can be recorded only on a local record, and no verb removes one, so adoption is an unremovable write and waits for the gate that approves exact commands. |
| D3 | 2026-12-07 | Every signal is re-measured at the commit the triage document names. A W97.1 measurement of a file unchanged since `2088336` is re-taken by showing it unchanged (`git diff --quiet 2088336 <triage commit> -- <path>`, exit 0); one of a file that moved, of the store or of GitHub is re-run. | **Proposed by the planning session.** As W97 D3, against the commit W97.1 measured at. |
| D4 | 2026-12-07 | Verdicts and their verbs: fix later is `judge-signal -As CONFIRMED -Phase W101.1`, its `-Detail` naming the receiving workstream or epic by id; defer is `judge-signal -As DEPRIORITISED -Phase W101.1 -ReviewOn <date>`; fixed is `resolve-signal -As PROMOTED -Addresses defect -CloseIssue`; unwanted is `resolve-signal -As REJECTED -CloseIssue`; not reproducible is `resolve-signal -As UNREPRODUCIBLE -CloseIssue`; carried by another open signal is `resolve-signal -As REFILED -Into <id> -CloseIssue`. | **Proposed by the planning session.** As W97 D4, with REFILED, which the wrapper has had since W93.1, for a request filed twice (#40 and #48). |
| D5 | 2026-12-07 | The dashboard request is put to the operator first at W101.1's investigate gate, as a question of its own, and answered before any other question is put. The question shows the two earlier rules it runs into (P25's wait for a second project or an argued exception, and the project charter's "the default answer to a new thing is no"), with what each says, who decided it or that the record does not say, and what keeping it costs now; the request's size, from #48's own suggested start; the open defects and open workstreams that would make sense to fix or deliver before it, each with its reason, or that none would; which goal it would serve, or that none does; and its options: register it now (as an epic with a planning workstream, or as one workstream whose first phase investigates), defer it with a return date, or decline it, and, if registered, how #40 and #48 are recorded (both confirmed, or #40 re-filed into #48). | **Proposed by the planning session**, carrying the operator's stated priority (the handoff, 2026-12-07) and the rule that an earlier decision is shown as a tradeoff, not enforced. |
| D6 | 2026-12-07 | Once the dashboard is answered, the rest are put at the same gate, before the investigate gate is recorded and before the triage document is written: each refuted premise, and where each live signal's fix goes - an existing open workstream (W100 for skill text, or another) or a new fix workstream - with the order of the work registered relative to W94, W95 and W100. For each of the nine signals W97.1 placed in W100, the question shows that placement (the operator's choice at W97.1, 2026-12-03) beside the proposed one, and a move out of W100 is put to the operator as a change to it (D11). A live signal whose fix the operator does not place now is judged DEPRIORITISED with a return date, or declined if the operator says so. The human gate then approves the exact commands; a change made there edits the document, and another verify round follows before enact. | **Proposed by the planning session.** As W97 D8: every choice the document records is made before the verify that checks it. |
| D7 | 2026-12-07 | New work is registered at the project root unless the operator chooses an epic: a workstream with `add-workstream -Id W<n> -Title <title> -Parent root -Goals <goals>`, which creates its planning phase; an epic with `add-epic -Id E<n> -Title <title> -Groups <what it groups> -Goals <goals>` (the goals named, since `-Goals` is optional there), a planning workstream under it with `add-workstream -Id W<n> -Title <title> -Parent E<n> -Kind planning`, which gets no W<n>.0, and that workstream's first planning phase with `add-phase -Phase W<n>.1 -Kind plan -Scope <scope> -Actor agent -RunOrder 1`; each placed with `order -Id <id>` and one of `-Before <id>`, `-After <id>`, `-First` or `-Last`. Work accepted into an existing workstream needs no registration: its CONFIRMED detail names it. | **Proposed by the planning session.** A planning workstream declares no goal and goal-coverage counts only workstreams, so on the epic route the goal the dashboard serves is carried by the epic's `-Goals`. |
| D8 | 2026-12-07 | W101.1 writes `record/W101/W101.1-triage.md`: the dashboard section first; under `## Verdict table`, one row per signal whose first cell is the signal judged, then its issue, its area, its measurement and its verdict; under `## Work to register`, one entry per workstream or epic (its id, title, goals, parent, signals, place in the order); under `## Questions put to the operator`, each question as put, word for word, with the date and time it was put, and the operator's answer with the date and time it was given; under `## Adoptions`, the six issues with the expected local ids; each resolution text with a `Proposed lines:` list beside it; and a summary of counts. No table outside `## Verdict table` has a row starting `\| S`. | **Proposed by the planning session.** As W97 D7. |
| D9 | 2026-12-07 | Every act at enact is previewed by its exact command at the human gate. At enact, in this order: the six adoptions (D2); the work registered and placed; each step stopping before the next if an id the wrapper assigns differs from the one previewed; the judgements, naming the registered ids; then the resolutions with `-CloseIssue`. The enact record carries the approved commands, and each published text is compared with its approved text after the act. | **Proposed by the planning session.** As W97 D10: `resolve-signal` has no preview mode, a closed issue cannot be reopened by keel, and a judgement should name a signal and work that exist. |
| D10 | 2026-12-07 | P25's rule that a `gap` or `friction` signal waits for a second project or an argued exception is applied to every gap and friction signal in the triage, not to the dashboard alone: each such signal judged CONFIRMED carries, in its verdict cell, the argued exception it is confirmed on (for a defect in keel found by keel's own work, what it breaks and where it was seen), and the dashboard question shows the rule as a tradeoff (D5). | **Proposed by the planning session.** One rule read two ways in one triage would be inconsistent; 17 of the 19 are gap or friction, all from one project each. |
| D11 | 2026-12-07 | Each of the nine signals W97.1 judged CONFIRMED into W100 shows, beside its new verdict, that earlier judgement (verdict, phase, the workstream it named), read from the record; it is neither carried forward by default nor dropped. | **Proposed by the planning session.** As W97 D5 for earlier deferrals: the placement was the operator's choice, so a change to it is shown. |

### Section 4 - phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W101.1** | All 19 open signals re-checked against keel as it stands that day and triaged, the six filed from another machine (issues 39 to 43 and 48) included and brought into this store: the dashboard request (issues 40 and 48) put to the operator first, with the earlier rules it runs into, its size and the open defects worth fixing before it; each fixed, declined, re-filed or not reproducible one resolved with its reason and its issue closed; each live one judged confirmed, naming the work that will fix it, or deprioritised with a return date; the work the operator chooses registered and placed in the order the operator picks; each act previewed and confirmed | agent | - | - | record/W101/W101.1-triage.md; the signal store; issues on yasinkkhan/keel; the state (new work and the order) | adopt-signal for the six; add-epic, add-workstream, add-phase and order; judgements; resolutions closing their issues on yasinkkhan/keel |

**Run order: W101.1, the only phase. The next runnable phase is W101.1.**

The scope cell holds no backtick and no apostrophe, so it is registered verbatim, in single quotes,
by `add-phase -Scope`.

### Section 5 - phase W101.1, the open signals triaged again

Each of the 19 signals is re-checked against keel as it stands that day (D3); the six other-machine
ones are read from their issues. At the investigate gate the dashboard is put to the operator first,
as a question of its own (D5), then the rest (D6), before the gate is recorded and the triage document
written. The document (D8) holds the dashboard section, a verdict per signal with the argued exception
of each confirmed gap or friction (D10) and, for the nine in W100, their earlier placement (D11), the
work to register, the adoptions, the questions and answers with their times, and each resolution text
with its `Proposed lines:` list. At the human gate every act is shown by its exact command (D9); at
enact the six are adopted first (D2), then the acts run in D9's order.

**Requirements, enumerated** (from the section 4 row and this block):

| # | Requirement | Covered by |
|---|---|---|
| R1 | the six other-machine issues brought into this store, each record matching its issue | W101.1-C11 |
| R2 | each of the 19 signals re-checked against keel as it stands that day, naming what was run or read and what it returned | W101.1-C1, W101.1-C2 |
| R3 | each given one verdict with its reason: confirmed, deprioritised, fixed, declined, re-filed or not reproducible | W101.1-C1 |
| R4 | the dashboard request put to the operator first | W101.1-C3 |
| R5 | with the earlier rules it runs into | W101.1-C4 |
| R6 | with its size | W101.1-C4 |
| R7 | with the open defects worth fixing before it | W101.1-C4 |
| R8 | the rest put to the operator before the document is written, the answers recorded with their times | W101.1-C3 |
| R9 | each confirmed one names the work that will fix it; each deprioritised one carries a return date | W101.1-C5, W101.1-C8 |
| R10 | each confirmed gap or friction signal carries its argued exception | W101.1-C1 |
| R11 | the nine signals placed in W100 show that earlier placement beside the new verdict | W101.1-C12 |
| R12 | each resolution text names no person, credits nothing to anyone, carries a Proposed lines list, and holds no private name | W101.1-C6, W101.1-C7 |
| R13 | each act previewed by its exact command and confirmed; each published text equal to its approved text | W101.1-C8 |
| R14 | each fixed, declined, re-filed or not reproducible signal resolved and its issue closed; each live one judged as its row says | W101.1-C8 |
| R15 | the work the operator chooses registered and placed in the order the operator picks | W101.1-C9 |
| R16 | the document's counts true of its table | W101.1-C10 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W101.1-C1** - The triage document's `## Verdict table` holds exactly one row for each of the 13
  signals open at W101.0 (S0174, S0176, S0177, S0179, S0180, S0181, S0182, S0190, S0202, S0205, S0206,
  S0207, S0208) and one for each of the six issues 39, 40, 41, 42, 43 and 48, under the local id it is
  expected to receive (D2), and no row for any other signal; each row names its issue, a command or
  file and what it printed, an area, and one of the six verdicts, and a CONFIRMED row for a gap or
  friction signal states its argued exception. Instrument: `awk -F'|' '/^## /{v=($0 ~ /^## Verdict/)}
  v && /^\| S[0-9]/{gsub(/ /,"",$2); print $2}'` over the document, piped to `sort | uniq -c`: every id
  counted once, the set compared with this check's list; and, as a second instrument, the issue
  column compared with the store's OPEN records' issues at W101.1's grounding plus 39 to 43 and 48.
  Positive control, run at W101.0: over `record/W97/W97.1-triage.md` it printed 30 ids, each counted
  1; over a scratch copy with the S0175 row repeated directly below itself it printed `2 S0175`; over
  a copy with that row appended at the end of the file, under the later heading `## Counts`, no id was
  counted twice; over `plan/epics/E3_one-public-repo.md` it printed nothing. Closed world: a verdict or
  an argued exception a reader disputes is noted and answered, not failed, unless its stated
  measurement re-takes differently (C2); a confirmed gap or friction row with no exception fails.
  (from D8, D10)
- **W101.1-C2** - Each row's measurement, re-taken by the verifier at the commit the document names,
  prints what the row says; for a row resting on an unchanged file, `git diff --quiet 2088336 <that
  commit> -- <path>` exits 0. A figure or quotation that re-takes differently fails. Broken-instrument
  output: a diff run against HEAD instead of the named commit can show a change made after the
  document was written, which is why the commit is named. Unmeasured until W101.1. (from D3)
- **W101.1-C3** - Under `## Questions put to the operator` the document carries, word for word, each
  question put at the investigate gate with the date and time it was put, and the operator's answer
  with the date and time it was given, covering: the dashboard request; each row whose verdict is
  fixed, declined, re-filed or not reproducible, or whose measurement departs from the signal's filed
  premise; and where each live signal's fix goes and the order. The dashboard question's answer is
  earlier than the time every other question was put, and every answer is earlier than the `at` time
  of the phase's investigate gate entry (`progress/phases/W101.1/gates/investigate/*.json`), all
  compared as instants with their offsets. Broken-instrument output: compared by date alone, a
  same-day order cannot be told either way; and a dashboard question merely written first in the
  document passes a position test while asked last, which is why the times decide. Unmeasured until
  W101.1. (from D5, D6)
- **W101.1-C4** - The dashboard question as put holds, whitespace-flattened, the quotations
  `wait for a second project or an argued exception` and `the default answer to a new thing is no`;
  says for each who decided it or that the record does not say, and what keeping it costs now; states
  the request's size from #48's suggested start; names each open defect or open workstream offered as
  worth doing first with its reason, or says that none is; and names the goal it would serve or says
  that none does. Closed world over those five elements, each read by the verifier; a missing element
  fails, a weak one is noted and answered. Broken-instrument output: a keyword search for "P25" or
  "charter" passes a question that names a rule without quoting what it says; the two quotations are
  matched literally. Unmeasured until W101.1. (from D5)
- **W101.1-C5** - Each CONFIRMED row names, by id, either an entry under `## Work to register` that
  names the row's signal, or an open workstream in `tree` at the document's commit; each
  DEPRIORITISED row carries a return date in `yyyy-MM-dd` later than the document's date. Broken-
  instrument output: matching by a word shared with a title passes a row naming work not on the list
  or in `tree`; the match is by id. Unmeasured until W101.1. (from D4, D7, D8)
- **W101.1-C6** - A script reading `~/.keel/private-names.txt` finds no entry in the triage document,
  nor a user folder path (the Users folder followed by a name, in either slash form, case-folded), nor
  this machine's name. Each entry is matched as the wrapper's own matcher (`Get-PnMatcher`) does: a
  plain entry anywhere, in any case; a `word:` entry as a whole word, with case. Positive control: the
  script run on a machine-local scratch file holding one plain entry in another case and one `word:`
  entry as a whole word prints two hits, and the same `word:` entry inside a longer word prints none.
  Unmeasured until W101.1.
- **W101.1-C7** - Each resolution text has its own `Proposed lines:` list beside it (`Proposed lines:
  none` counts); the verifier reads every line of each against its row's measurement, and a line
  citing no source that the list omits fails, as does any line naming a person or crediting a
  decision, wish or statement to anyone. Closed world over those texts. Broken-instrument output:
  counting `Proposed lines:` markers without pairing each to its text passes markers that sit
  elsewhere; the verifier pairs them. Unmeasured until W101.1.
- **W101.1-C8** - After enact: each of the 19 records reads as its row says - a CONFIRMED or
  DEPRIORITISED one still OPEN with a last judgement whose `as` is that verdict, `phase` W101.1, its
  `reviewOn`, and for CONFIRMED a `detail` naming the id its row names; a resolved one with
  `resolvedAs` its verdict, a REFILED one with `refiledInto` its `-Into` id, its issue CLOSED (`gh
  issue view <n> -R yasinkkhan/keel --json state`) and a last comment holding the approved resolution
  text (`--comments`); the enact record carries each approved command. `post-enact`: the judgements,
  resolutions and closes are the enact acts. Broken-instrument output: a store read that matched no
  file prints no rows, which reads as nothing changed; the verifier counts the 19 records read.
  (from D4, D9)
- **W101.1-C9** - After enact: each workstream or epic the operator approved is in `tree` with the
  approved id, title, parent and goals; a delivery workstream holds its planning phase W<n>.0; on the
  epic route the epic carries at least one goal and its planning workstream holds the planning phase
  W<n>.1 with kind plan; and `order` lists the approved work and W94, W95 and W100 in the approved
  order. `post-enact`: the registration is the enact act. Broken-instrument output: a check reading
  only `tree` passes work registered but left unplaced, and one reading only the epic line passes a
  planning workstream holding no phase; `order` and the workstream's phase lines are read as well.
  (from D1, D7)
- **W101.1-C10** - Each count the triage document states (verdicts by kind, signals by area, work
  proposed) equals the count taken from its own verdict table and list, re-counted by the verifier
  with `awk` over the table. Broken-instrument output: a count taken from the summary instead of the
  table agrees with itself. Unmeasured until W101.1.
- **W101.1-C11** - After enact: each of the six adopted records holds `issue` 39, 40, 41, 42, 43 or 48
  with an `issueUrl` on `yasinkkhan/keel` and the local id the document expected; its `kind` and
  `origin.machine` equal the Kind and Machine in the issue's table, and its `origin.id`,
  `origin.project` and `origin.phase` equal the signal id, project and phase in the issue's bold first
  line (`gh issue view <n> -R yasinkkhan/keel --json body`); each issue number is held once on that
  repo. `post-enact`: adoption is the first enact act (D2). Broken-instrument output: matching by
  issue number alone passes a record whose `issueUrl` is on `yasinkkhan/keel-records`, where S0035 to
  S0039 and S0044 hold the same numbers; the repo in `issueUrl` is compared as well. (from D2)
- **W101.1-C12** - Each of the nine signals S0174, S0176, S0177, S0179, S0180, S0181, S0182, S0190
  and S0202 shows, beside its new verdict, its earlier judgement - verdict, phase and the workstream it
  named - and these equal the record's last judgement before W101.1's. Closed world over those nine.
  Instrument: a Python read of each record's `judgements`, taking the last entry whose `phase` is not
  W101.1 (`as`, `phase`, and whether `detail` names W100). Positive control, run at W101.0: that read
  printed, for all nine, one judgement, CONFIRMED, phase W97.1, its detail naming W100; a broken read
  (a wrong field name) prints None for every value. (from D11)

**Repos:** - · **Due:** -
**Enact:** in D9's order: `adopt-signal` for the six; `add-epic`, `add-workstream`, `add-phase` and
`order` for the approved work; judgements; resolutions with `-CloseIssue` on `yasinkkhan/keel`.
  **Reversible:** none (a resolution ends a signal once; a closed issue is public; no verb removes an
  adopted record) · **Observable:** yes (the store, `gh issue view`, `tree`, `order`)
**Waiting risk:** the operator's answers at the investigate gate and at the human gate.
**Risk:** medium: a live defect mis-triaged and closed publicly, which C3 and C8 bound; the dashboard
registered serving no goal, which C4 (the question names the goal) and C9 (the epic or workstream
carries the approved goals, at least one on the epic route) bound; a private name in a resolution
comment, which C6 and the close's own findings check bound.
**Out of scope for this phase:** planning or building the dashboard; planning or fixing any defect;
re-filing for wording; W94, W95 and W100 beyond their place in the order and what is accepted into
them.

### Sections 6 to 9

- **6. Out of scope:** the dashboard and every fix (D1, decided by the operator); W94, W95 and W100
  apart from their place and what they accept (proposed by the planning session).
- **7. Open questions:** the dashboard's verdict and shape, where each live fix goes, and the order:
  the operator's, at W101.1's investigate gate (D5, D6).
- **8. Process lessons** and **9. Was it worth it:** empty until close-out.

## Fixed checks - W101.0, planning W101

- **W101.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W101.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W101.0-C3** - Each check in the spec's section 5 is numbered `W101.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W101.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W101.0-C5** - Every Decision row opens with a who-decided label.
- **W101.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W101.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W101.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Plan review round 1 - how each finding is answered

1. Worktree control said three files: it was read through `head -3`; re-run whole, it prints seven.
   Section 1 now says seven, and grounding.md carries a correction line.
2. The VERIFIER_BRIEF reading: re-taken with the pattern stated and the absolute-path placeholder
   added to it; section 1 now says the brief hands the verifier an absolute path. The pattern behind
   "10 suites" is now written out.
3. The `git grep -l PSModuleAnalysisCachePath` absence now carries a same-instrument control
   (`git grep -l 'function Split-Csv'`, exit 0).
4. C3 now times every answer against the investigate gate entry, not the implement gate.
5. Dashboard-first is decided by times (its answer earlier than every other question was put), under
   the named heading `## Questions put to the operator` (D8); the position test and the "adopted id"
   alternative are gone.
6. D7's epic route now registers the planning workstream's first phase (`add-phase -Kind plan`), and
   names `order`'s placement switch; C9 checks the planning workstream holds that phase.
7. C9's "every goal exists" clause, which the wrapper already refuses, is replaced by: the epic
   carries at least one goal; the Risk line now credits only what C4 and C9 check.
8. (escalate) P25 for every gap and friction signal: answered in the plan rather than put to the
   operator, since applying the rule uniformly contradicts no recorded decision. D10 applies it to all
   17, each confirmed one carrying its argued exception, checked by C1.
9. The nine W100 placements: D11, R11 and C12 show each earlier judgement beside the new verdict,
   and D6 puts a move out of W100 to the operator as a change to their own choice.
10. (escalate) Adoption before the human gate: answered by moving adoption to the first enact act
    (D2, D9), after the human gate approves each exact command, with a stop if an assigned id differs;
    C11 is now post-enact.
11. C11 now reads the origin id, project and phase from the issue's bold first line and the kind and
    machine from its table; D2 passes `-Name <machine code>`.
12. Section 1 now says the handoff named the dashboard as #40 alone and is the stale side.
13. Changes item 1 now lists every header line the template carries, Status, Source and Related
    included.
