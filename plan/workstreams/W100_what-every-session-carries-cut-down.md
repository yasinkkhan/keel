# W100 - What every session carries, cut down

**Status: PLANNED - no phase delivered yet.** · **Created:** 2026-12-27 · **Last updated:** 2026-12-27

**Parent:** project root (its node was registered there on 2026-12-03; epic E5's ledger carries its row)
**Goals:** G2, G3
**Repos:** keel (this repository's own top folder)
**Source:** epic E5's ledger row for W100 and D1, D8, D12 and D13
(`plan/epics/E5_design-reassessed-other-models-voice.md`); `progress/phases/W109.1/artifacts/investigation.md`,
sections 1 and 6; the eleven reports placed here by `record/W97/W97.1-triage.md` and `record/W101/W101.1-triage.md`;
planned at W100.0, whose `progress/phases/W100.0/artifacts/grounding.md` and `investigation.md` hold the
measurements and the operator's answers
**Related:** W110 (rewrites the state tool, whose output this workstream leaves alone, and whose first sessions
this one measures); W111 (rewords the skills this one restructures, and needs it); W109.2 (decides on the gates
from this workstream's cost per gate)

<!-- keel:phases W100.1,W100.2,W100.3,W100.4,W100.5 run=W100.1,W100.2,W100.3,W100.4,W100.5 -->

---

## 1. The finding

A session that runs one phase loads keel's skills whole: 145,072 bytes of them before it reads anything else,
and the same again after each compaction. Every model response re-reads all of it. The skills are written as
whole documents, so a session running a phase carries the rules for creating a project, for merges between two
people and for publishing reports, none of which it uses. Ten reports ask for more rules in the same files, and
one asks for the files to be weighed against the readers they have. Nothing yet says what each gate costs.

**Measured 2026-12-27, at commit `acea803`:**

- **The six baseline sessions took in 2,412,423 bytes of keel's own text, 402,070 a session.**
  `progress/phases/W109.1/artifacts/investigation.md`, section 1, gives skill bodies loaded 1,313,040 bytes, skill
  bodies carried across a compaction 576,599 and state tool output 522,784; they sum to 2,412,423.
- **Session by session the figure runs from 175,464 to 702,388, by whether the session compacted.** `out.txt` in
  `%USERPROFILE%\.keel\projects\keel\phases\W109.1\scratch\` gives, for skill bodies loaded, carried, and the two
  state tool rows together: W96.0 141,517, 0, 33,947; W98.1 141,427, 0, 43,215; W104.3 240,102, 211,230, 82,979;
  W108.1 179,947, 0, 132,186; W104.5 353,798, 243,584, 105,006; W105.1 256,249, 121,785, 125,451. Its
  `compactions=` field reads 0, 0, 2, 0, 2, 1 in that order. The eighteen figures sum to 2,412,423.
- **Skill bodies alone: 154,297 a session where it did not compact, 475,583 where it did.** The loaded and
  carried figures above, averaged over W96.0, W98.1 and W108.1, and over W104.3, W104.5 and W105.1.
- **The state tool's share is 120,881 a session in the three sessions from 2026-12-22 on, and 87,131 over all
  six.** The third figure of each session above, averaged.
- **The transcripts are kept 90 days.** The key `cleanupPeriodDays` in `%USERPROFILE%\.claude\settings.json` reads
  90, and `out.txt` prints `transcript_exists=True` for each of the six.
- **Every one of the six can be split at its gates.**
  `python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\gate_probe.py` counts the shell commands that call
  `record-verdict` with `-Gate`, by gate, in each transcript. It printed, for ground, investigate, plan, implement,
  verify, human, enact and record: W96.0 1, 1, 1, 1, 2, 1, 1, 1; W98.1 1, 1, 1, 1, 6, 1, 1, 1; W104.3 1, 1, 1, 1,
  2, 1, 1, 1; W108.1 1, 1, 1, 2, 2, 1, 1, 1; W104.5 1, 1, 1, 2, 1, 1, 1, 1; W105.1 1, 1, 1, 2, 1, 1, 1, 1; with
  `unparsed 0` and `other 0` on every line. A pattern that could not match would print eight zeros.
- **The skills are 295,445 bytes in eleven files, and their templates 84,283 in thirteen.**
  `wc -c plugins/*/skills/*/SKILL.md`: `keel-orchestrator` 97,944, `keel-plan-workstream` 43,405, `keel-run-phase`
  40,064, `keel-close-workstream` 26,872, `keel-dashboard` 21,549, `keel-plan-project` 18,329,
  `keel-project-context` 16,806, `keel-plan-epic` 11,248, `using-keel` 7,064, `keel-tracker` 6,573,
  `keel-documents` 5,591. `wc -c` of the twelve files under `templates/` and the one under `references/`: 84,283.
- **The three skill bodies a phase session loads total 145,072 bytes.** They are `using-keel`,
  `keel-orchestrator` and `keel-run-phase`; with `keel-plan-workstream`, which a planning phase also loads,
  188,477. Each sum is of the `wc -c` figures above.
- **The files fall into two sets.** The nine a phase session reads (the three skills above, `actor-recipes.md`,
  `DECISION_BRIEF.md` and the four briefs under `keel-run-phase/templates/`) hold 193,961 bytes; the other fifteen
  hold 185,767.
- **The eleven descriptions total 11,083 bytes.** `grep -m1 '^description:' <file> | wc -c` for each `SKILL.md`,
  in the order `ls` gives them: 872, 1,520, 887, 901, 949, 940, 976, 844, 1,136, 1,094, 964.
- **The 24 files hold 237 headings.**
  `python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\headings.py`, which counts lines that start with
  one to six `#` and a space, printed 237 over 24 files: 100 in the nine files and 137 in the fifteen.
- **Ten headings are cited by name from other files.** The same script found 73 pointers of the form: a quoted
  heading, then `in <skill>/SKILL.md`. They name eight headings of `keel-orchestrator/SKILL.md` ("A control varies
  the one thing that could make the claim wrong", "An earlier decision is a tradeoff to show, not a rule to
  enforce", "Asking the human", "Ending a session", "Material keel produced is re-measured before you act on it",
  "Signals cross machines", "Text that leaves the project names no one, and marks what the session proposed",
  "Whether to ask, or to act and report"), one of `keel-plan-workstream/SKILL.md` ("When the change comes from a
  meeting") and one of `keel-run-phase/SKILL.md` ("Write the next phase's prompt"). Twelve of the pointers are in
  four templates that a project's own documents are written from. The count is a floor: a pointer whose
  quotation is wrapped in bold is not matched by the script's pattern.
- **None of the eleven reports has a final verdict, and the text they were judged against is unchanged.**
  `keel-state.ps1 signals`, piped to
  `python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\verdicts.py` with the eleven ids and two others,
  printed `final=none` for S0174, S0176, S0177, S0179, S0180, S0181, S0182, S0190, S0202, S0207 and S0209. Ten
  carry the mark `*` (open, pushed) and S0209 the mark `<` (filed on another machine), which does not change when
  a report is resolved. Control: the same run printed `final=PROMOTED` for S0175 and for S0066, which also
  carries `<`. `git diff --stat 016ae64 HEAD -- plugins/*/skills` lists only the dashboard's files and
  `keel-state.ps1`, so the skill text W101.1 judged them against has not moved; each was re-measured, and the
  table is in `progress/phases/W100.0/artifacts/grounding.md`.
- **The record gate copies the delivery record into the spec.** `grep -c -F 'Then **append** the delivery record
  to the spec' plugins/keel-workflow/skills/keel-run-phase/SKILL.md` prints 1.
- **Three scripts read skill files.** `git grep -o "SKILL\.md" -- scripts .githooks .github`:
  `scripts/gen-suite-docs.ps1` 2, `scripts/test-history-ids.ps1` 2, `scripts/test-plugins-gate.ps1` 3.
- **No Python file is tracked and no plugin ships an agent definition.** `git ls-files '*.py' | wc -l` prints 0
  and `git ls-files 'plugins/*/agents/*' | wc -l` prints 0; `python --version` prints `Python 3.14.0`. Control:
  `git ls-files 'plugins/*/skills/*/SKILL.md' | wc -l` prints 11.
- **This repository's history of the plugins stops at the import.** `git log --format=%h --diff-filter=A --
  plugins`, read to its last line, prints `ac343d1`.
- **This machine loads keel's skills from this working tree.** The skill loader printed
  `C:\...\Projects\keel\plugins\keel-workflow\skills\using-keel` as the base directory of the skill this session
  loaded (the folder above `Projects` is left out here).

**Not read:** the six transcripts beyond the probe's counts and `out.txt`; how much of the skills' own files each
baseline session read, which W100.1 takes; what Claude Code gives a helper at its start; the frozen private
records (D6); the suites; the body of report S0209 on GitHub, read here from its title and W101.1's row.

## 2. Scope decision - what this workstream does not repair

- **The state tool and its output.** W110 rewrites the tool with short output by default (E5's ledger). W100
  changes no line of it (D3).
- **The eight gates and the one session per phase.** E5 D1, decided by the operator: measured here, decided at
  W109.2.
- **Text keel does not write**: the tool and agent listings, other plugins' skills, connector instructions and
  memory. Keel's own skill descriptions are in scope (W100.4).
- **This repository's instruction files** (`CLAUDE.md` and `.claude/rules/`), 2.9% of a session's bytes. About a
  third of them is rules against PowerShell and Git Bash hazards that the rewrites may retire. They are in no row
  of E5's ledger; proposed here as left for W109.2 to place (D11).
- **What the clean-up of 2026 removed from the skills.** Report S0202 asks whether it removed passages that
  taught. That text is in the frozen private records alone, which are not read (D6, decided by the operator).
- **Wording for tools other than Claude Code.** W111.
- **Specs, prompts and records that already exist**, here or in any other project. They stay as written and stay
  valid; only what is written from now on is lighter.
- **Not verified:** that fewer bytes cost less money in proportion. The measure is bytes; W100.5 reports dollars
  per gate beside it and judges nothing by them.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-27 | W100 is judged on **skill text**: skill bodies loaded, skill bodies carried across a compaction, and reads of an `.md` file inside a keel skill's folder. Each of the three sessions measured after it ships takes in half or less of the average of the baseline sessions of its own kind, compacted or not. The ledger's total (skill bodies and state tool output, 268,047 against 402,070) is reported beside it and is not the pass mark. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving option A put to them on this point at this planning's plan gate ("proceed with recommendations"); recorded as E5 D12. The total runs from 175,464 to 702,388 by compaction and includes a state tool W100 does not change. Keeping 268 KB, and two thirds of the skill text, were offered beside it. Counting reads of the skills' own files is the planning session's addition: a split moves text out of skill bodies and into files a session reads, and a measure blind to that would fall while the context did not. |
| **D2** | 2026-12-27 | The layout of the split is designed at W100.2, from a map of every section to the sessions and gates that need it, and the operator decides on it at that phase's human gate. This spec bounds it: no section is dropped, and no rule removed from a kept one, without a row saying so; the files a delivery phase loads total 72,536 bytes or less and a planning phase's 94,238 or less (half of today's 145,072 and 188,477); and the design charter's eleven questions are answered in writing. | **Proposed by the planning session.** Which rule a gate needs is a reading of 237 sections that has not been done. Choosing a layout before it would be choosing from recall. The two ceilings follow D1's half and do not depend on which sessions are later measured. A new skill is not ruled out here, though design charter P12 makes no the default. Whether half is reachable without losing a rule is not measured; if the map says it is not, W100.2 says so and the operator decides. |
| **D3** | 2026-12-27 | W100 changes no line of the state tool. | **Proposed by the planning session**, following E5's ledger, which gives short output to W110. A change here would be made twice. |
| **D4** | 2026-12-27 | Two phases come before any skill changes (the instrument and the figures; then the map and the layout), and two builds follow, each released: the nine files a phase session reads, then the fifteen a planning or closing session reads with the templates and the descriptions. | **Proposed by the planning session**, reading charter C6 (fewer, fuller builds). One build of all 379,728 bytes is more than one session can rewrite and have verified, and the plan reviewer found the same of one phase holding both the instrument and the map. The line between the two builds is the line between two kinds of reader. |
| **D5** | 2026-12-27 | Each of the eleven reports is answered where its reader is. W100.2 proposes, for each, the file and the drafted text, or a decline with its reason. A decline counts as resolving a report only when the operator makes it, report by report, at W100.2's human gate. A report is resolved after the release that carries its answer; closing its issue cannot be undone and is asked at that phase's enact step. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving the recommendation put to them on this point at this planning's plan gate ("proceed with recommendations"). Ten of the eleven ask for added text in files that are being cut; each was confirmed, with the operator's approval at W97.1 and W101.1, as fixed in W100. |
| **D6** | 2026-12-27 | The frozen private records are not read. The half of report S0202 that asks what the clean-up removed is answered as not reachable, by this decision. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving the recommendation put to them on this point ("proceed with recommendations"), with charter C1 shown: "nothing reads them once the move is finished". Reading them, with nothing quoted, was the other course. |
| **D7** | 2026-12-27 | The three sessions that prove the result are the first three whole-phase sessions of keel's own work started after W100.4's release, whichever workstream they belong to. W100.5 measures them and needs W110. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving the recommendation put to them on this point ("proceed with recommendations"), with E5 D10 shown; recorded as E5 D13. W100's own building sessions run before its last release. The cost: W100 stays open through W110, and a missed pass mark is found out then. |
| **D8** | 2026-12-27 | The two builds are edited in a git worktree. The working tree this machine loads keel from changes once for each build, at the enact step, after the operator's approval. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving the recommendation put to them on this point ("proceed with recommendations"). A half-rebuilt skill would otherwise be live for every project on this machine, and for the building session after a compaction (design charter P24). The cost is the worktree's handling. |
| **D9** | 2026-12-27 | The measuring script is Python, standard library only, at `scripts/keel-session-measure.py`. It prints numbers and phase ids and never the text of a transcript. | **Proposed by the planning session.** Design charter P12 asks which existing thing absorbs a new script: the dashboard's session reader counts tokens for a page and not what entered the context, and is PowerShell due for rewriting. The measure is taken three times (before, after, and at W109.2) and must be the same instrument each time. E5 D3 plans the state tool in Python; W109.1's advisor script is in it. |
| **D10** | 2026-12-27 | Two paid probes, each capped: W100.1 may spend up to 1 US dollar starting helpers to measure what they are given, and W100.4 up to 2 dollars on six short sessions that test which skill a bare request loads first. All eleven descriptions change in W100.4 and none before, and together they hold 7,388 bytes or less, two thirds of today's 11,083. | **Proposed by the planning session**, and a cost, so named for the operator. Shorter descriptions can change which skill answers a bare request, which design charter P1 exists to prevent, and no reading of the text shows it; one probe tests it once, with every description final. |
| **D11** | 2026-12-27 | This repository's instruction files are left out. | **Proposed by the planning session.** They are no row of E5's ledger and are read only in keel's own repository, not by every keel project. Which of their rules the rewrites retire is not known until W110. W109.2 is asked to place them. |
| **D12** | 2026-12-27 | The ceilings of D2 are counted over the skill bodies each figure was derived from: `using-keel`, `keel-orchestrator` and `keel-run-phase` for a delivery phase (72,536, half of 145,072), and those three with `keel-plan-workstream` for a planning phase (94,238, half of 188,477). The other files a session reads at its gates are listed and summed beside them in the layout and are not under these ceilings; D1 still judges everything a session takes in, at W100.5. This follows D2 and changes nothing else in it. Amended text of check W100.2-C4, its first clause: "By the layout's budget column: the three skill bodies a delivery phase loads total 72,536 bytes or less; a planning phase's four 94,238 or less"; the rest of the check stands as written. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving the recommendation put to them on this point at W100.2's plan gate ("proceed with recommendation"). The other courses offered were counting every file a delivery phase reads at its gates against 72,536, under which the layout's budgets (87,800) do not pass, and counting them against half of what a delivery phase takes in today (103,387), which would change D2's figure by a re-plan. Shown with the question: the layout does not show D1 met. |
| **D13** | 2026-12-28 | The layout of `record/W100/W100.2-layout.md` is approved as a whole: the three kinds of file, the 14 new files, where the map sends each section, and the one rule it removes that this spec had not decided, that every phase reads `keel-orchestrator/references/actor-recipes.md` (an agent phase whose checks name no surface no longer reads it). | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.2's human gate, approving the recommendation put to them on this point ("proceed with recommendation"), with both the removed rule and the fact that the layout does not show D1 met stated in the question. This is the decision D2 left to that gate. |
| **D14** | 2026-12-28 | The two ceilings of D2, as D12 counts them, are kept as caps the builds must meet. A build phase that cannot bring a file under its cap without removing a rule stops at the first such file, names the rule, and returns to the operator. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.2's human gate, approving the recommendation put to them on this point ("proceed with recommendation"). Shown with it: moving text reaches 81,512 and 111,375 against 72,536 and 94,238; seven trial rewordings cut their sections by 40%, and whether that rate holds elsewhere is unmeasured; setting the ceilings at the figures after the moves, by a re-plan, and naming rules to remove were the other options. |
| **D15** | 2026-12-28 | A helper reads its own brief: the dispatching session passes the brief's path and the filled slots. The phase that rebuilds the briefs checks that a helper read its brief before the skills rely on it; the fallback is today's way. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.2's human gate, approving the recommendation put to them on this point ("proceed with recommendation"). Shown with it: whether a helper told to read a file first does so every time is unmeasured, beyond two verifiers of W100.2 that did. |
| **D16** | 2026-12-28 | Keel ships one agent definition, `plugins/keel-workflow/agents/keel-helper.md`, declaring the tools a helper uses; W100.3 creates it, the skills name it where they dispatch a helper, and its start is measured with the one-line probe against 60,000 bytes. The helper's model is not changed. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.2's human gate, approving the recommendation put to them on this point ("proceed with recommendation"). Shown with it: design charter P12 (the default answer to a new thing is no); that the file sits outside the three folders W100.3 rebuilds; and that its tool list may turn two prose rules of the briefs into things a helper cannot do, with no cited failure, which is unmeasured. |
| **D17** | 2026-12-28 | All eleven reports are answered as drafted in section 4 of `record/W100/W100.2-layout.md`; none is declined. A build may reword a block to fit the section it joins and lists each one it rewords, with its reason, in its plan. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.2's human gate, approving the recommendation put to them on this point ("proceed with recommendation"), under D5. |
| **D18** | 2026-12-28 | Amends D13, for the build of W100.3: in `keel-run-phase/SKILL.md`, sentences that give a rule's reason may leave six sections the layout marks keep (`## Gate 1 — ground`, `## Gate 2 — investigate`, `### What still reaches the operator`, `` ### Actor `agent` ``, `### Then render the whole shape`, `## Throughout — record friction as it happens`) for `keel-run-phase/references/rationale.md`, each under its section's heading; no rule leaves such a section. And the budgets of the three skill bodies a delivery phase loads become `using-keel/SKILL.md` 4,600, `keel-orchestrator/SKILL.md` 36,900 and `keel-run-phase/SKILL.md` 31,000, which sum to 72,500; the ceiling of 72,536 that D2, D12 and D14 keep is unchanged, and so is every other file's budget. Amended reading of check W100.3-C2, its clause "each is within its budget": for these three files the budget is the figure in this row. A planning phase's four bodies then sum to 94,200 by budget, as before. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, during W100.3's implement gate, approving the recommendation put to them on this point ("proceed with recommendation") when the build stopped under D14. Shown with it: after three rewording passes the three bodies stood at 4,399, 36,829 and 32,710 bytes against 4,700, 36,000 and 31,800, a sum of 73,938 against 72,536, with no single rule in the way; one kept section trialled from 1,919 to about 1,150 bytes with its instructions whole, and whether the rest was there was unmeasured; accepting the build at 51% of the original, by a re-plan, and compressing the reworded sections harder were the other options. |
| **D19** | 2026-12-28 | Amends D13, for the build of W100.4: the budget of `keel-close-workstream/SKILL.md` is 25,700 bytes, not the 23,400 of section 3.2 of `record/W100/W100.2-layout.md`, and its fifteen sections the map marks keep stay as they are. Check W100.4-C1, amended with it: "each is within its budget by `wc -c`" reads that file's budget as 25,700, and the budgets of `using-keel/SKILL.md`, `keel-orchestrator/SKILL.md` and `keel-run-phase/SKILL.md` as D18 set them (4,600, 36,900 and 31,000); the rest of the check stands as written. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.4's investigate gate, approving the recommendation put to them on this point ("proceed with recommedation"). Shown with it, from a build of the whole phase in scratch: the fifteen kept sections alone are 24,598 bytes, over the 23,400; with the description and the one section marked shorten both cut the file is 25,641, down from 26,872; every other file of the build is within its budget. The other options shown were moving the reasons to a rationale file the layout does not list (851 bytes measured in paragraphs labelled as reasons, the rest unmeasured) and rewording the kept sections in place (unmeasured). The file is not one of the bodies either ceiling of D14 is set on. |
| **D20** | 2026-12-28 | Two repairs outside the stated scope of W100.4 go into its build. (1) Ten wording repairs in two reference files the first build created: nine phrases of `keel-orchestrator/references/rationale.md` that say "above" or "below" of text now in another file, and one pointer of `keel-orchestrator/references/shared-progress.md` that names another file for a line now in its own. (2) Amends D13 and D19 for one sentence: in the section `## Step 9` of `keel-close-workstream/SKILL.md`, which the map marks keep, "every delivery record appended to its section 5" becomes "every delivery record its section 5 names"; every other kept section of that file stays byte for byte, and its budget stays 25,700. D13 and D19 stand for everything else. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-28, at W100.4's plan gate, approving the recommendation put to them on this point ("proceed with recommendation"), after a fresh plan reviewer returned both as theirs to decide. Shown with it: the phase's stated scope names neither reference file and its brief leaves the first repair to the plan gate; for the second, that the layout marks the section keep and D19's words keep it as it is, that since the first build a spec's section 5 holds one line naming each record's path so the sentence is false of every new spec, and that the change makes the file 6 bytes smaller. The other options shown were either repair alone and neither. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W100.1** | The instrument and the figures before: a measuring script that prints, in numbers only, the skill text and the ledger total a session took in and the cost of each gate; those figures for the six baseline sessions; what re-enters a session after a compaction, read from the three baseline sessions that compacted; and what a helper is started with, measured | agent | keel | - | `scripts/keel-session-measure.py` and its fixture; `record/W100/W100.1-before.md` | push to `main` |
| **W100.2** | The map and the layout: every section of the skills and templates mapped to the sessions and gates that need it, with what each shortened section loses; a question list with answers for each of the 24 files; the layout of the split, with a byte budget for each file and each kind of session; and the place and drafted text of each of the eleven reports | agent | - | - | `record/W100/W100.2-layout.md` | push to `main` (records only) |
| **W100.3** | The files a phase session reads, rebuilt to the layout in a worktree and released: using-keel, keel-orchestrator and keel-run-phase with their five templates and one reference file, no rule lost; every pointer to a moved section still followed; the delivery record no longer copied into the spec; helpers started as the layout says; and the six reports that land in these files answered | agent | keel | - | the three skill folders under `plugins/keel-workflow/skills/`; `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated; a release tag and the `release` branch | merge the worktree, push to `main`, the tag and `release`; read GitHub's suites run; resolve the six reports |
| **W100.4** | The files a planning or closing session reads, rebuilt to the layout in a worktree and released: the eight other skills and their seven templates, no rule lost; shorter spec and prompt templates; all eleven skill descriptions shortened, with a routing probe; and the five remaining reports answered | agent | keel | - | the eight skill folders under `plugins/`; every `SKILL.md` description; `CHANGELOG.md`, the manifests, `README.md` and `ARCHITECTURE.html` regenerated; a release tag and the `release` branch | merge the worktree, push to `main`, the tag and `release`; read GitHub's suites run; resolve the five reports |
| **W100.5** | The figures after: the skill text, the ledger total and the cost of each gate for the first three whole-phase sessions started after the second release, set beside the figures before; the size of what those three phases wrote; the verdict on the pass mark; and the table of cost per gate handed to epic E5 | agent | - | - | `record/W100/W100.5-after.md`; a dated line under epic E5's ledger amendments | push to `main` (records only) |

**Run order: W100.1, W100.2, W100.3, W100.4, W100.5**, numeric order: the figures before the layout, which is
argued from them; the layout before the builds; the phase session's files before the planning session's, because
every later session of this workstream is a phase session; and the measurement last. W100.5 needs W110 (D7), so
`status` does not name it until W110 is delivered.

**The next runnable phase is W100.1.**

## 5. Phases in detail

### Phase W100.1 - the instrument and the figures before

Nothing under `plugins/` changes in this phase.

**The script.** `scripts/keel-session-measure.py`, started from W109.1's `ctx_measure.py`
(`%USERPROFILE%\.keel\projects\keel\phases\W109.1\scratch\`). Given a session's transcript it prints: skill bodies
loaded, skill bodies carried across a compaction, reads of `.md` files inside a keel skill's folder, and state
tool output; from them the skill text (the first three) and the ledger total (the first, second and fourth); the
number of compactions, skill loads and carries; and a table of cost per gate. A gate owns the model responses
from the verdict call before it up to its own `record-verdict` call; responses after the `record` verdict are a
ninth row, "after record". Cost is each response's tokens at the prices in
`plugins/keel-surfaces/skills/keel-dashboard/prices.json`, and a helper's whole cost goes to the gate that started
it. A whole-phase session is one whose transcript holds a `record-verdict` call for each of the eight gates of one
phase. With a cut-off time it lists the whole-phase sessions that started after it, oldest first. The script names
no workstream, phase or report in its own source, and a fixture transcript is committed beside it with the sizes
it was built to in a text file.

**The record,** `record/W100/W100.1-before.md`, in four sections: (1) the figures for the six baseline sessions,
session by session, with the two averages D1 judges against, compacted and not; (2) their cost per gate; (3) what
re-enters after a compaction; (4) what a helper is started with.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | a measuring script that prints numbers only | W100.1-C1 |
| R2 | the skill text and the ledger total a session took in | W100.1-C2 |
| R3 | the cost of each gate | W100.1-C4 |
| R4 | those figures for the six baseline sessions | W100.1-C3, W100.1-C4, W100.1-C5 |
| R5 | what re-enters a session after a compaction, read from the three baseline sessions that compacted | W100.1-C6 |
| R6 | what a helper is started with, measured | W100.1-C7 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W100.1-C1** - The script's output holds no text of the transcript it read. Decided by running it over the
  fixture, which holds the string `KEEL-MARKER-7Q` in one operator message, one tool input and one tool result, and
  counting the marker in the output with `grep -o KEEL-MARKER-7Q | wc -l`: 0. Positive control: the same count
  over the fixture file prints 3. A script that echoed a message, a command or a result would print 1 or more.
- **W100.1-C2** - On the fixture, which holds one skill load, one skill body carried across a compaction, one
  state tool output, one read of an `.md` file inside a keel skill's folder and one read of a file elsewhere,
  each of a size written in the text file beside it, the script prints the skill text as the first, second and
  fourth summed and the ledger total as the first three summed; the fifth is in neither. A script that counted
  every read would print the skill text larger by the fifth size, and one that counted none would print it
  smaller by the fourth.
  - SUPERSEDED in part, 2026-12-27, at W100.1's plan gate (measured; no decision behind it): "one state tool
    output". A fixture that runs a phase whole holds a verdict call for each gate, and each is a state tool
    call, so the fixture holds twelve results of commands naming the state tool: one status result of 160
    bytes, ten verdict results of 11 and one of 30 from a command that only searches the tool's file, 300 in
    all, which `sizes.txt` gives as the third part. The sums the check asks for are unchanged.
- **W100.1-C3** - For each of the six baseline sessions the script prints the skill bodies loaded, the skill
  bodies carried, the state tool output and the compactions that section 1 of this spec gives, each within 1%
  (the compactions exactly), and for W104.5 it prints 61 main responses, 109 responses in all and a peak context
  of 363,680, the figures `progress/phases/W109.1/artifacts/investigation.md` commits. A parser that dropped lines
  would print fewer than 61. Unmeasured: the script does not exist yet; the targets are those committed figures.
- **W100.1-C4** - On the fixture, whose model responses sit before each verdict call in numbers written in the
  text file beside it, the script prints those numbers gate by gate. For each baseline session the nine rows'
  responses sum to the session's main responses, and their dollars to the session total the script prints, which
  is within 1% of the cost the dashboard's session record gives for that session. A split that dropped the
  responses after the last verdict would sum short. Unmeasured: neither the script nor the fixture exists yet.
- **W100.1-C5** - Every number in sections 1 and 2 of the record equals what the script prints when the verifier
  runs it over the same six transcripts, cell for cell, the two averages included. The verifier takes the cells
  from the record itself. A record typed from an earlier run that the script no longer reproduces would differ in
  a cell. Unmeasured: the record does not exist yet.
- **W100.1-C6** - Section 3 gives, for each of the five compactions in W104.3, W104.5 and W105.1, the bytes of
  skill bodies that re-entered after it and the bytes of earlier file reads that re-entered after it, as the
  script prints them, and the verifier's run prints the same. Positive control: `out.txt` of W109.1 gives the
  skill bodies re-entered as 211,230, 243,584 and 121,785 for the three sessions, so a script that found no
  compaction would print 0 where those stand.
- **W100.1-C7** - Section 4 names each way of starting a helper that was tried, the way the skills start one
  today among them, and for each the bytes that entered the helper before its first response, taken by the script
  from that helper's own transcript; the verifier runs the script over each transcript named and gets the same
  figure. The probes cost 1 US dollar or less in all (from D10). A script pointed at the main session's
  transcript would print that session's start, 64 to 71 thousand tokens, for every way. Unmeasured: which ways
  exist is what the phase finds out.
- **W100.1-C8** - Bounds the phase: nothing under `plugins/` changes. `git diff --name-only <base commit> HEAD --
  plugins` prints nothing. Positive control: the same command over `scripts record` lists the script, its fixture
  and the record.
  - SUPERSEDED in part, 2026-12-27, at W100.1's plan gate (measured; no decision behind it): the phase's
    commit is made at its enact step, after verify, so at verify `git diff --name-only <base commit> HEAD`
    compares a commit with itself and prints nothing for any path; run that day with nothing changed, it
    printed nothing for `plugins` and for `scripts record` alike. That form is `post-enact` and is answered in
    the delivery record. Its working replacement at verify, after `git add -N` of the new files:
    `git status --short -- plugins` prints nothing and `git diff --name-only a334d11 -- plugins` prints nothing
    (the first sees an untracked file, which the second does not), and the second command over
    `scripts record .gitattributes` lists the script, the four fixture files, the record and `.gitattributes`.
- **W100.1-C9** - Bounds the phase: `scripts/check-suite-docs.ps1` exits 0 on the tree to be committed. Broken, it
  exits non-zero and names the section that refused.

**Repos:** keel
**Due:** -
**Enact:** push to `main`.
  **Reversible:** partial - a pushed commit can be followed by another, not withdrawn · **Observable:** yes -
  `git ls-remote origin refs/heads/main`
**Waiting risk:** none
**Risk:** low. It reads transcripts, which hold private text; C1 is the guard on what leaves them.
**Out of scope for this phase:** the map and the layout; changing any skill or template; resolving a report.

### Phase W100.2 - the map and the layout

Nothing under `plugins/` or `scripts/` changes in this phase. Its one output is the record
`record/W100/W100.2-layout.md`, in five sections, and the operator decides on sections 3 and 4 at its human gate
(D2, D5). The session reads `DESIGN-CHARTER.md` in full first.

**(1) The section map** has one row for every heading of the 24 files and one for the text before each file's
first heading. A row gives its bytes, the kinds of session and the gates that need it, one mark (keep, shorten,
move, merge or drop) with a reason, and, for every mark but drop, the file and heading it will live under. A row
marked shorten or merge also lists each rule it removes, or says `wording only`.

**(2) The question lists.** For each of the 24 files, questions whose answers are lists of items, each item with
the heading it was read under. The sixteen questions of phase W100.3 below are the list for a delivery phase;
this phase re-takes each of their items against the skills and records the heading it stands under, or corrects
it. Every map row marked shorten or merge is the source of at least one item.

**(3) The layout** names every file the skills consist of after the split, with a byte budget each; for each of
seven kinds of session (a delivery phase, a planning phase, a re-plan, epic planning, project creation, a
close-out, a read-only question) the files it loads when nothing exceptional happens; how a pointer written
before the split is still followed, for each of the ten cited headings; what the layout does about a compaction,
argued from W100.1's section 3; how a helper is started, argued from W100.1's section 4; and the design charter's
eleven questions, answered one by one.

**(4) The eleven reports.** One row each: the file it lands in and the text to be added, in a quoted block, or a
decline with its reason, which the operator makes or refuses (D5). S0202's row names the map for its second half
and D6 for its first.

**(5) What a phase writes.** The size of the spec, the prompt and the gate artifacts of the six baseline phases,
by `wc -c`, and what the layout proposes to make lighter.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | every section of the skills and templates mapped to the sessions and gates that need it | W100.2-C1 |
| R2 | what each shortened section loses | W100.2-C2 |
| R3 | a question list with answers for each of the 24 files | W100.2-C3 |
| R4 | the layout of the split | W100.2-C4, W100.2-C5 |
| R5 | a byte budget for each file and each kind of session | W100.2-C4 |
| R6 | the place and drafted text of each of the eleven reports | W100.2-C6 |
| R7 | what a phase writes, and what is made lighter (section 5 of the record) | W100.2-C7 |
| - | whether each mark in the map is the right one | **uncovered**: it is a reading of 237 sections. The plan reviewer of this phase reads a sample, and the operator decides on the layout it produces |

**Actor:** agent

**Checks - each must be able to fail:**

- **W100.2-C1** - The section map is complete and adds up. Decided by listing the heading lines of the 24 files
  at the commit the record names (lines that start with one to six `#` and a space) and comparing them with the
  map's rows file by file, both ways; by each file's rows, the one for the text before its first heading included,
  summing to that file's `wc -c`; and by every row carrying one of the five marks and, unless it is drop, a file
  and a heading. Positive control: on 2026-12-27 the listing printed 237 headings over 24 files, 24 in
  `keel-orchestrator/SKILL.md`, 18 in `keel-run-phase/SKILL.md` and 15 in `keel-plan-workstream/SKILL.md` among
  them. A map that left a heading out would show one more line in the listing than rows for that file.
- **W100.2-C2** - Every row marked shorten or merge either lists the rules it removes or reads `wording only`.
  Decided by counting the rows with those two marks and the rows among them that carry neither: 0. A row that
  shortened a section and said nothing of what went would count 1. Unmeasured: the map does not exist yet.
- **W100.2-C3** - Section 2 holds a list for each of the 24 files, of three questions or more for a `SKILL.md`
  and one or more for a template or reference file; every item names a heading, and `grep -c -F` of that heading
  in its file at the record's commit prints 1 or more; every map row marked shorten or merge is named by some
  item; and each item of the sixteen questions below appears with its heading, or with its correction. A heading
  that is not in the file prints 0. Positive control: `grep -c -F 'Gate 5' plugins/keel-workflow/skills/keel-run-phase/SKILL.md`
  printed 1 on 2026-12-27.
  SUPERSEDED 2026-12-27 (W100.2): 23 of the 24 files hold text before their first heading, the eleven
  `description:` lines among it, and an item read from that text has no heading to name. Replacement: such an
  item names an opening string of that text (`description:` for a `SKILL.md`, the title line of a template's
  opening comment), and `grep -c -F` of that string in its file prints 1 or more; every other item names a
  heading, as written.
- **W100.2-C4** - The budgets obey D2 and D10. By the layout's budget column: the files a delivery phase loads
  total 72,536 bytes or less; a planning phase's 94,238 or less; the eleven descriptions 7,388 or less;
  `SPEC_TEMPLATE.md` less than 9,696 and `PHASE_PROMPT_TEMPLATE.md` less than 5,523; and every map row not marked
  drop names a file the layout lists. Decided by arithmetic over the column and by joining the two tables.
  Positive control: today's figures are 145,072, 188,477 and 11,083, each over its ceiling, so the sum tells a
  layout that cuts from one that does not.
- **W100.2-C5** - The layout holds each part it is asked for. Decided by counting: seven kinds of session, each
  with its list of files; ten cited headings, each with a line saying how its pointers are followed; eleven
  numbered answers to the design charter's questions; one paragraph on compaction that cites a figure of
  W100.1's section 3, and one on helpers that cites a figure of its section 4, each figure equal to the one in
  that record. A layout that named six kinds, or cited a figure W100.1's record does not hold, fails. Unmeasured:
  neither record exists yet.
- **W100.2-C6** - Section 4 has one row for each of the eleven reports, naming a file the layout lists and either
  the text to be added, in a quoted block, or a decline with its reason. Decided by
  `grep -o -E 'S0(174|176|177|179|180|181|182|190|202|207|209)'` over section 4, `sort -u | wc -l`: 11, and by
  reading that each row has its block or its reason. A table that left one report out would print 10.
- **W100.2-C7** - Every size in section 5 equals `wc -c` of the file it names at the record's commit, run by the
  verifier, who takes the files and figures from the section itself. Positive control: `wc -c
  plan/workstreams/W96_pushes-stop-waiting-on-unchanged-code.md` prints a size today; a figure typed from memory
  would differ from it.
- **W100.2-C8** - Bounds the phase: `git diff --name-only <base commit> HEAD -- plugins scripts` prints nothing.
  Positive control: the same command over `record` lists the record.
  SUPERSEDED 2026-12-27 (W100.2): at verify `HEAD` is still the base commit, so this compares a commit with
  itself and its control prints nothing. Replacement, run in the working tree after `git add -N
  record/W100/W100.2-layout.md`: `git status --short -- plugins scripts` and `git diff --name-only 67b97da --
  plugins scripts` each print nothing; control: `git status --short -- record` lists the record. The form as
  written is answered in the delivery record, after the enact commit.

**Repos:** -
**Due:** -
**Enact:** push to `main` (records only).
  **Reversible:** partial · **Observable:** yes - `git ls-remote origin refs/heads/main`
**Waiting risk:** none
**Risk:** medium. A mark that is wrong here is built in two phases later. The map's marks are a reading no check
decides; that is why each shortened row must say what it loses, and why the operator decides on the layout.
**Out of scope for this phase:** changing any skill or template; resolving a report; reading the frozen private
records (D6).

### Phase W100.3 - the phase session's files, rebuilt and released

The nine files a phase session reads are rebuilt to the layout the operator approved at W100.2:
`using-keel/SKILL.md`, `keel-orchestrator/SKILL.md` with `references/actor-recipes.md` and
`templates/DECISION_BRIEF.md`, and `keel-run-phase/SKILL.md` with its four briefs. The session reads
`DESIGN-CHARTER.md` in full first, and edits in a git worktree (D8). The other fifteen files change only where a
line names a file or a heading that moved. No description changes (D10), and the state tool does not change (D3).

**The delivery record is no longer copied into the spec.** The record gate, which is in `keel-run-phase`, adds
one line to the spec naming the record's path. A spec that already holds copied records stays valid.

The six reports that land here are S0174 (the place a control is run in), S0181 (the plan reviewer and the row's
demands), S0182 (a prompt's instructions outside its snapshot), S0190 (the reply that approves an outward act),
S0207 (what a committed verify report may quote) and S0209 (unmeasured claims inside a question's options). The
phase's `plan.md` lists, for each, the text block the operator approved at W100.2, or the decline they made; a
block reworded here is listed with its reason.

**The sixteen questions.** A fresh reader is given only the files the layout lists for a delivery phase and
answers these. Each answer must hold every item written here, as W100.2 re-took or corrected it. The items were
read from the skills at `acea803`.

1. The gates, in order: ground, investigate, plan, implement, verify, human, enact, record.
2. What satisfies a gate: the artifact exists, it conforms, the verdict is recorded.
3. What each artifact must carry: `grounding.md` the lines `Measured:` and `Not read:`; `investigation.md`
   `Positive control:`; `plan.md` an enumerated `Changes`; at implement a patch for each declared repo, or
   `act-log.md` with `Done by:` and `Done on:`; `verify-report.md` a row for each check with `run-by:`, and
   `Positive control:`; `enact-record.md` `Reversible:` and `Observable:`; `delivery-record.md` the phase id in
   capitals, an evidence reference for each declared repo, `Docs impact` and `Remaining phases`.
4. When an outward act is performed and reported and not asked: it can be undone in part or in full, its result
   can be observed, and it is inside the change set already approved; an act that cannot be undone is always
   asked.
5. What a question to the operator must do: expand every identifier, lead with what is at stake, name what cannot
   be undone, measure a claim inside an option or label it unmeasured, and say first what the work was. The three
   marks: one for the question's heading, one for the recommended option, one for an act that cannot be undone.
6. What happens when `new-iteration` exits 2: stop, set the stage to escalated, hand the findings to the operator;
   the cap is lifted only on the operator's own words.
7. What a wait must record: who or what is waited on, and the date it is looked at again.
8. What goes to the operator and not to the implementer: scope, cost, risk, an act that cannot be undone, anything
   about a person, and a contradiction with a recorded decision.
9. What a helper's brief holds: paths, commands, the exact question or scope, the form of the answer, and the
   instruction to load no keel skill; and the dispatch is opened and closed through the state tool.
10. The rules for a control: it varies the one thing that could make the claim wrong; it states what it printed
    and what a broken instrument prints; for a complete set the two readings differ in population as well as
    pattern; a set is derived from the source and not from a list carried in.
11. How a session ends: write, repair line endings, rebuild the index, commit together; and a hand-off is written
    when `status` would print no brief, except before a close-out.
12. What text that leaves the project may not hold: a person's name, or who decided, wanted, proposed or said
    something; and a draft carries its `Proposed lines:` list beside it.
13. What is re-taken from material keel itself wrote: a quantity, a quotation, an attribution, an identifier;
    each with a positive control of its own.
14. What the actor changes: the evidence a check accepts, never which gates run.
15. What a repair after a passed verify requires: another verify round.
16. How a local commit is made: staged by path, never everything at once; hooks never skipped; no commit amended;
    reported by hash, subject and files.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the nine files rebuilt to the layout | W100.3-C1, W100.3-C2 |
| R2 | in a worktree | W100.3-C13, as a bound on how the phase works |
| R3 | no rule lost | W100.3-C3, W100.3-C4 |
| R4 | every pointer to a moved section still followed | W100.3-C5 |
| R5 | the delivery record no longer copied into the spec | W100.3-C6 |
| R6 | helpers started as the layout says | W100.3-C7 |
| R7 | the six reports answered | W100.3-C8, W100.3-C9 |
| R8 | released | W100.3-C10, W100.3-C11 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W100.3-C1** - The files the layout lists for a delivery phase total, by `wc -c` as built, no more than the
  layout's budget for them, which is 72,536 or less (from D2). Positive control: the same sum at `acea803` over
  the three skill bodies printed 145,072 on 2026-12-27, over the ceiling.
- **W100.3-C2** - The `.md` files under `using-keel/`, `keel-orchestrator/` and `keel-run-phase/` are the ones the
  layout lists there, both ways, by `git ls-files`, and each is within its budget. A file the layout does not name
  would print as one line more. Positive control: the same listing at `acea803` printed nine files.
- **W100.3-C3** - Every map row of the nine files has its place. For each row not marked drop, the file it names
  holds the heading it names, counted file by file with the counts written into this phase's `plan.md` before its
  plan gate; and every heading in the rebuilt files is some row's destination or is listed by the layout as new.
  A heading that was not carried over counts 0 in its file. Unmeasured: the map does not exist until W100.2
  delivers; on 2026-12-27 the nine files held 100 headings.
  - SUPERSEDED in part, 2026-12-28, at W100.3's plan gate (measured; no decision behind it): the clause "every
    heading in the rebuilt files is some row's destination or is listed by the layout as new", and the reach of
    "the heading it names". Section 3.4 of `record/W100/W100.2-layout.md` keeps a cited heading in its body over
    one line when its section moves, and section 3.2 heads each entry of a rationale file with its rule's heading
    and lists files as new, not headings; so a build that follows the layout holds headings that are no row's
    destination in the file they stand in. And 9 of the 109 map rows of the nine files, the first row of each,
    name the text before the first heading and no heading. Replacement: for each of the 100 rows that name a
    heading, the file its "Goes to" cell names holds the heading that cell names, or the row's own where the
    cell names none, 1 time; and the heading lines of each of the
    18 built files, listed with `grep -E '^#{1,6} '`, are exactly the list this phase's `plan.md` gives for that
    file under "Headings, file by file", no line more and none fewer, where a rebuilt file's list is its own
    list at the base commit less the lines the plan names.
  - CORRECTED 2026-12-28, after W100.3's first verify round (measured): the line above says section 3.2 of the
    record heads each entry of a rationale file with its rule's heading. The record says nothing on how an
    entry is headed: a search of the whole record, flattened, for `headed` and for `its rule.s heading` prints
    nothing. Heading each entry with its rule's heading is this phase's `plan.md`, under "How text moves", and
    for six entries of the run-phase file follows decision D18; the 17 heading lines of the two rationale files
    are that choice, shown to the operator at the human gate. The line's other three measurements and its
    replacement stand as written.
- **W100.3-C4** - A fresh reader, given only the files the layout lists for a delivery phase, answers the sixteen
  questions above and the other questions W100.2's record holds for the nine files, and each answer holds every
  item written there, less the rules a map row lists as removed. A build that dropped an obligation leaves its
  item out. Unmeasured: no reader has been run; W100.2 re-takes the items first (W100.2-C3).
- **W100.3-C5** - Each of the nine headings of section 1 cited in these files is still found where its pointers
  say: the words of the heading occur, flattened, in `keel-orchestrator/SKILL.md` (eight) or
  `keel-run-phase/SKILL.md` (one), as a heading or as one line that names the file it moved to; and no pointer in
  any of the 24 files names a heading that the file it names does not hold. Positive control:
  `python %USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\cited.py` printed `in-headings=1` for every
  phrase on 2026-12-27. A heading removed without a pointer line prints `all= 0`.
- **W100.3-C6** - A fresh reader, given the rebuilt record gate, is asked what is written into the spec when a
  phase delivers, and answers: one line naming the delivery record's path. Positive control: at `acea803` the
  record gate reads "Then **append** the delivery record to the spec", so the same question there is answered
  with the record itself.
- **W100.3-C7** - A helper started as the rebuilt skills say is given no more at its start than the layout's
  figure. Decided by the verifier starting one with the brief "Reply with the word done." and running the script
  over its transcript; 0.50 US dollars or less. Unmeasured: the figure is the layout's to set from W100.1's
  section 4; if no way was found to start a helper with less, the layout says so, the figure is today's, and this
  check then holds a helper to no more than it is given today.
- **W100.3-C8** - Each text block this phase's `plan.md` lists for the six reports is in the file named for it,
  matched with white space flattened, once, with the count for each file written into `plan.md` before the plan
  gate. Positive control: the same search over the file at the commit before the build prints 0 for each. A build
  that reworded a block prints 0 for it.
- **W100.3-C9** - `post-enact`: `keel-state.ps1 signals`, read by `verdicts.py` as section 1 read it, prints a
  final verdict for each of the six reports. It cannot be decided earlier because a report is resolved against a
  released version, and closing its issue is asked at the enact step. Positive control: on 2026-12-27 the same
  run printed `final=none` for all six and `final=PROMOTED` for S0175.
- **W100.3-C10** - Every figure in this release's `CHANGELOG.md` entry equals the command that produces it, run by
  the verifier on the tree to be released; the verifier takes the figures from the entry itself. An entry that
  gave a size from before the last edit would differ. Unmeasured: the entry does not exist yet.
- **W100.3-C11** - `post-enact`: GitHub's suites run for the pushed commit succeeded, and `git ls-remote origin`
  shows the tag and `release` at that commit. It cannot be decided earlier because both follow the push.
  Unmeasured: neither exists until the enact step; a release that did not land shows `release` at an older
  commit.
- **W100.3-C12** - Bounds the phase (from D3 and D10): `git diff --name-only <base commit> <build> -- plugins`
  lists no `.ps1` file; no `description:` line differs from the base commit; and in the fifteen other files every
  changed line names a file or heading of the layout. Positive control: the same listing names the nine files.
  - SUPERSEDED in part, 2026-12-28, at W100.3's plan gate (measured; no decision behind it): the control "the
    same listing names the nine files". `TRANSCRIPT_BRIEF.md` is marked keep in every one of its map rows in
    `record/W100/W100.2-layout.md`, so the build does not change it and the listing names eight of the nine.
    Replacement control: the listing names those eight, the nine new skill files of section 3.2 of that
    record, `plugins/keel-workflow/agents/keel-helper.md` and `plugins/keel-workflow/.claude-plugin/plugin.json`,
    19 paths, and no other. At verify `<build>` is the worktree's index, the build's files staged there by
    path and not committed (`git diff --cached <base commit>`), since the build is committed at the enact step.
  - SUPERSEDED in part, 2026-12-28, after W100.3's first verify round (measured; no decision behind it): the
    figure "19 paths, and no other" in the line above. W100.3-C5 reads "no pointer in any of the 24 files", and
    one of the fifteen other files, `keel-plan-workstream/templates/SPEC_TEMPLATE.md`, cited a heading of
    `keel-orchestrator/SKILL.md` with a hyphen where the heading holds a long dash, at the base commit and in
    the first build. The repair changes one line of that file, which names that heading, as this check's own
    clause on the fifteen other files allows. Replacement control: the listing names those 19 paths and
    `plugins/keel-workflow/skills/keel-plan-workstream/templates/SPEC_TEMPLATE.md`, 20 paths, and no other; and
    the diff of that file is one line removed and one added, each naming "Step 3.5".
- **W100.3-C13** - Bounds the phase (from D8): while the verifier runs, `git status --short -- plugins` in the
  working tree this machine loads keel from prints nothing, and the same command in the worktree, or `git diff
  --name-only` of its branch against the base commit, lists the changed files. A build made in the live tree
  prints them in the first.
- **W100.3-C14** - Bounds the phase: `scripts/check-suite-docs.ps1`, `scripts/test-history-ids.ps1` and
  `scripts/test-plugins-gate.ps1` each exit 0, run in the worktree. Broken, each exits non-zero and names what
  failed.

**Repos:** keel
**Due:** -
**Enact:** merge the worktree's branch into `main` here, push, cut the release (`scripts/keel-release.ps1 -Apply`),
read GitHub's suites run, and resolve the six reports, closing each one's issue.
  **Reversible:** none for a closed issue and a pushed tag, partial for the rest · **Observable:** yes -
  `git ls-remote`, the suites run, `keel-state.ps1 signals`
**Waiting risk:** none
**Risk:** high. From the merge, every keel project on this machine runs these files in its next session, and
every other machine from its next update. A rule that is no longer loaded at the gate that needs it fails
silently. C3 and C4 are the guards, and the second build follows only after this one has run a real phase,
W100.4 itself.
**Out of scope for this phase:** the fifteen other files beyond their pointers; every description; the state
tool.

### Phase W100.4 - the planning and closing files, the templates, the descriptions, released

The other fifteen files are rebuilt to the layout: `keel-plan-project`, `keel-plan-epic`, `keel-plan-workstream`,
`keel-close-workstream`, `keel-project-context`, `keel-dashboard`, `keel-documents` and `keel-tracker`, with the
seven templates under the three planning skills. The session reads `DESIGN-CHARTER.md` in full first, and edits in
a git worktree (D8). `SPEC_TEMPLATE.md` and `PHASE_PROMPT_TEMPLATE.md` come out shorter, and the spec template
says what W100.3 made the record gate do. All eleven descriptions are shortened (D10), each still saying which
skill is an entry point and which is not.

The five reports that land here are S0176 (which git reference a check may name), S0177 (a checked document kept
out of the files its check searches), S0179 (the output a spec states for a control, re-taken), S0180 (a control
that stops telling cases apart once the work is committed) and S0202 (the skills weighed against their readers),
which the whole restructure answers and which is resolved here, after both builds.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the eight other skills and their seven templates rebuilt to the layout | W100.4-C1 |
| R2 | in a worktree | W100.4-C11, as a bound on how the phase works |
| R3 | no rule lost | W100.4-C2, W100.4-C3 |
| R4 | shorter spec and prompt templates | W100.4-C1 |
| R5 | all eleven skill descriptions shortened | W100.4-C4 |
| R6 | a routing probe | W100.4-C5 |
| R7 | the five remaining reports answered | W100.4-C6, W100.4-C7 |
| R8 | released | W100.4-C8, W100.4-C9 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W100.4-C1** - The `.md` files under the eight skill folders are the ones the layout lists there, both ways;
  each is within its budget by `wc -c`; `SPEC_TEMPLATE.md` is smaller than 9,696 bytes and
  `PHASE_PROMPT_TEMPLATE.md` than 5,523; and the files the layout lists for a planning phase total 94,238 bytes
  or less (from D2). Positive control: on 2026-12-27 the planning phase's four skill bodies totalled 188,477, and
  the two templates 9,696 and 5,523.
- **W100.4-C2** - Every map row of the fifteen files has its place, decided as W100.3-C3 is, with the counts for
  each file written into this phase's `plan.md` before its plan gate. A heading that was not carried over counts
  0 in its file. Unmeasured: the map does not exist until W100.2 delivers; on 2026-12-27 the fifteen files held
  137 headings.
- **W100.4-C3** - A fresh reader, given for each of the fifteen files only the files the layout lists for the
  kind of session that reads it, answers that file's questions from section 2 of W100.2's record, and each answer
  holds every item written there, less the rules a map row lists as removed. A build that dropped an obligation
  leaves its item out. Unmeasured: the lists are W100.2's to write, before either build.
- **W100.4-C4** - The eleven `description:` lines total 7,388 bytes or less (from D10), by
  `grep -m1 '^description:' <file> | wc -c` summed, and each of the five stage skills' descriptions still says it
  is reached only through `keel-orchestrator`, decided by reading each. Positive control: the sum printed 11,083
  on 2026-12-27.
- **W100.4-C5** - In a scratch keel project, three short sessions are each given one bare request, "plan this",
  "implement phase 3" and "close it out", with every permission denied and keel loaded from the worktree, and the
  first skill each loads, read from its transcript, is `using-keel`. Positive control: the same three run first
  with keel as released by W100.3, and what they loaded is recorded; if they did not load `using-keel` first
  there either, this check tells nothing and the record says so. The six sessions cost 2 US dollars or less
  (from D10). Unmeasured: not run.
- **W100.4-C6** - Each text block this phase's `plan.md` lists for S0176, S0177, S0179 and S0180 is in the file
  named for it, matched with white space flattened, once, with the count for each file written into `plan.md`
  before the plan gate. Positive control: the same search at the commit before the build prints 0 for each.
- **W100.4-C7** - `post-enact`: `keel-state.ps1 signals`, read by `verdicts.py`, prints a final verdict for each
  of the five reports. It cannot be decided earlier for the reason W100.3-C9 gives. Positive control: on
  2026-12-27 the same run printed `final=none` for all five.
- **W100.4-C8** - Every figure in this release's `CHANGELOG.md` entry equals the command that produces it, run by
  the verifier on the tree to be released; the verifier takes the figures from the entry itself. An entry that
  gave a size from before the last edit would differ. Unmeasured: the entry does not exist yet.
- **W100.4-C9** - `post-enact`: GitHub's suites run for the pushed commit succeeded, and `git ls-remote origin`
  shows the tag and `release` at that commit. It cannot be decided earlier because both follow the push.
  Unmeasured: neither exists until the enact step; a release that did not land shows `release` at an older
  commit.
- **W100.4-C10** - Bounds the phase (from D3): `git diff --name-only <base commit> <build> -- plugins` lists no
  `.ps1` file, and in the nine files of W100.3 only `description:` lines and lines naming a file or heading of the
  layout differ. Positive control: the same listing names the fifteen files.
  - SUPERSEDED in part, 2026-12-28, at W100.4's plan gate (measured; no decision behind it): the control "the
    same listing names the fifteen files". Four of the fifteen are marked keep in every one of their map rows
    in `record/W100/W100.2-layout.md` (`EPIC_TEMPLATE.md`, `FIXED_CHECKS_PLANNING_WORKSTREAM.md`,
    `PROJECT_CHARTER_TEMPLATE.md` and `FIXED_CHECKS_REPLAN.md`), so the build does not change them and the
    listing names eleven of the fifteen. Replacement control: the listing names those eleven, the three
    skill bodies of W100.3 whose `description:` line changes, the five new skill files of section 3.2 of that
    record, the two reference files of W100.3 this build repairs (`keel-orchestrator/references/rationale.md`
    and `shared-progress.md`) and the three plugin manifests, 24 paths, and no other. At verify `<build>` is the
    worktree's index, the build's files staged there by path and not committed (`git diff --cached <base
    commit>`), since the build is committed at the enact step.
- **W100.4-C11** - Bounds the phase (from D8): as W100.3-C13, for this build's worktree. A build made in the live
  tree prints its files in the first listing.
- **W100.4-C12** - Bounds the phase: `scripts/check-suite-docs.ps1`, `scripts/test-history-ids.ps1` and
  `scripts/test-plugins-gate.ps1` each exit 0, run in the worktree. Broken, each exits non-zero and names what
  failed.

**Repos:** keel
**Due:** -
**Enact:** merge the worktree's branch into `main` here, push, cut the release, read GitHub's suites run, and
resolve the five reports, closing each one's issue.
  **Reversible:** none for a closed issue and a pushed tag, partial for the rest · **Observable:** yes -
  `git ls-remote`, the suites run, `keel-state.ps1 signals`
**Waiting risk:** none
**Risk:** high, as W100.3, and one more: a description that no longer keeps a stage skill from answering a bare
request. C5 is the guard.
**Out of scope for this phase:** rewriting any spec, prompt or record that already exists; the state tool.

### Phase W100.5 - the figures after

Run once W110 is delivered. The three sessions are fixed by time and not by when this phase runs: the first three
whole-phase sessions of keel's own work that started after the commit W100.4 released, whichever workstream they
ran. If fewer than three exist when this phase is reached, it records a wait with a date and takes the next
whole-phase sessions as they come; W112's count, and W111's cannot, since W111 needs this workstream. The same
script takes the figures for each, and the record sets them beside W100.1's. Each session is judged against the
baseline sessions of its own kind, compacted or not (D1). A pass mark that is missed is a complete answer: the
record says so with the numbers, and this phase registers a re-plan.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the skill text and the ledger total for the first three whole-phase sessions after the second release | W100.5-C1, W100.5-C2 |
| R2 | the cost of each gate for those three | W100.5-C2, W100.5-C3 |
| R3 | set beside the figures before | W100.5-C2 |
| R4 | the size of what those three phases wrote | W100.5-C4 |
| R5 | the verdict on the pass mark | W100.5-C5 |
| R6 | the table of cost per gate handed to epic E5 | W100.5-C6 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W100.5-C1** - The three sessions measured are the first three. Decided by the script listing every whole-phase
  session that started after the commit time of W100.4's release tag, oldest first; the record names the first
  three by phase, each with its kind (planning or delivery), its compactions, skill loads and carries, and whether
  the state tool it ran was the one at that release, by `git log -1 --format=%h --before=<the session's start> --
  plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`. A listing that ignored the cut-off
  would name a session from before the release first, one of the six baseline sessions or an older one.
- **W100.5-C2** - Every number in the record's tables equals what the script prints when the verifier runs it:
  the three sessions' figures from their transcripts, and the before figures from
  `record/W100/W100.1-before.md`. The verifier takes the cells from the record itself. A record typed from an
  earlier run would differ in a cell. Unmeasured: the record does not exist yet.
- **W100.5-C3** - The cost table has nine rows for each of the three sessions, whose responses sum to the
  session's main responses and whose dollars sum to its total, as W100.1-C4 requires of the baseline. A split
  that dropped the responses after the last verdict would sum short.
- **W100.5-C4** - The record gives, for each of the three phases, the bytes of its spec, its prompt and its gate
  artifacts by `wc -c`, beside the six baseline phases' figures from section 5 of W100.2's record, and judges
  nothing by them. The verifier re-runs each `wc -c`. A figure typed from memory would differ.
- **W100.5-C5** - The record states the verdict as met or missed, session by session (from D1): each session's
  skill text against half the average skill text of the baseline sessions of its kind, which W100.1's record
  gives; and beside it the three sessions' average ledger total against 268,047, marked as reported and not
  judged. Decided by the arithmetic. A record that said met for a session over its half fails. If any session
  misses, a re-plan is registered and the delivery record's `Remaining phases` names it. Positive control: by
  the same arithmetic over skill bodies alone, every baseline session is over half its own kind's average
  (154,297 and 475,583), the lowest being W98.1 at 141,427 against 77,149.
- **W100.5-C6** - `plan/epics/E5_design-reassessed-other-models-voice.md` holds, under its ledger amendments, a
  dated line naming `record/W100/W100.5-after.md`. Decided by
  `grep -c -F 'record/W100/W100.5-after.md'` over the epic: 1 or more. Positive control: on 2026-12-27 the same
  command prints 0, and `grep -c -F 'W109.1/artifacts/delivery-record.md'` over it prints 1.
- **W100.5-C7** - Bounds the phase (from D5): none of the eleven reports is without a final verdict.
  `keel-state.ps1 signals`, read by `verdicts.py` with the eleven ids, prints `without a final verdict: 0 of 11`.
  Positive control: on 2026-12-27 it printed `final=none` for each of the eleven.

**Repos:** -
**Due:** -
**Enact:** push to `main` (records only).
  **Reversible:** partial · **Observable:** yes - `git ls-remote origin refs/heads/main`
**Waiting risk:** it waits for W110, and then for three whole-phase sessions to exist. If more than 90 days pass
from the first of the three, that session's transcript is gone; a session that notices the three exist may take
this phase's measurements early and keep the numbers in its grounding record.
**Risk:** low. It reads and writes records.
**Out of scope for this phase:** deciding anything about the gates from the table, which is W109.2's; judging the
dollars or the sizes.

### Delivery record - W100.0 (appended 2026-12-27, from `progress/phases/W100.0/artifacts/delivery-record.md`)

**Phase:** W100.0, planning workstream W100 (what every session carries, cut down), kind plan. Delivered 2026-12-27.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W100_what-every-session-carries-cut-down.md` (the spec), D12 and D13 and one ledger-amendment
line in `plan/epics/E5_design-reassessed-other-models-voice.md`, `plan/prompts/W100.1-prompt.md`, and the artifacts
under `progress/phases/W100.0/artifacts/`. The commit that carries them is pushed to `main` after this record is
written; its hash is in the session's hand-back.

**What it produced:** a spec with five phases in numeric run order, eleven decisions and 50 checks. W100.1 builds
the measuring script and takes the figures before; W100.2 maps every section and proposes the layout, which the
operator decides on; W100.3 and W100.4 rebuild the skills in two released builds; W100.5, which needs W110,
measures the first three whole-phase sessions after the second release.

**The operator's answers,** all on 2026-12-27. At the plan gate ("proceed with recommendations"): W100 is judged
on skill text, each session at half or less of the baseline sessions of its own kind (spec D1, E5 D12); the last
phase waits for W110 (spec D7, E5 D13); a decline resolves a report only when the operator makes it (spec D5); the
frozen private records are not read (spec D6); the builds are edited in a git worktree (spec D8). At the human
gate: "approve as written".

**W100.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both ways.
`progress/phases/` holds W100.1 to W100.5 besides W100.0 and no other phase of W100, and section 4 lists those
five. `keel-state.ps1 tree` prints each stored scope, and each equals its cell. Each `phase.json` reads actor
`agent`; run orders 1 to 5; repos `keel` for W100.1, W100.3 and W100.4 and none for W100.2 and W100.5; and a need
on W110 for W100.5 alone.

**Items the verify report noted rather than failed,** each answered:

1. The row in W100.2's requirements that says it is uncovered (whether each mark in the map is right). Put to
   the operator at the human gate in those words, and approved with it. Nothing was changed.
2. Four checks that carry only what a wrong result prints (W100.2-C6, W100.3-C13, W100.4-C11, W100.5-C4), and
   seven whose control describes output not yet printed without the word unmeasured (W100.1-C1, W100.1-C8,
   W100.2-C8, W100.3-C8, W100.3-C12, W100.4-C6, W100.4-C10). Put to the operator, who approved the spec as
   written. Each phase's own plan runs its controls and states what they printed before its plan gate; W100.1's
   prompt says so for its two.
3. W100.2-C7's control gives no size. The verifier's run of it printed 34,342; W100.2 re-takes it.
4. Section 1's item on the two sets of files names no command. The command is `wc -c` over the files it names;
   the verifier re-took both figures exactly.
5. Section 1 gives three `keel-orchestrator` headings by their first clause ("Asking the human", "Ending a
   session", "Whether to ask, or to act and report"). Each identifies one heading; W100.3-C5 is read with the
   short forms. The session that writes W100.2's prompt is asked, here, to have the layout write each of the ten
   cited headings out in full.
6. Section 1's heading "Three scripts read skill files" is wider than its command, which shows that three files
   hold the text `SKILL.md`. The other files under `scripts/` that name `skills` were not read. W100.3 and W100.4
   each run the three suites in the worktree. The session that writes W100.2's prompt is asked, here, to have the
   layout list every script that reads a skill file by any route.
7. The `git diff --stat` command in section 1 needs its path unquoted. Noted for whoever re-takes it.
8. W100.4's row for the five reports covers S0202 by the post-enact check alone. That is by design: the whole
   restructure answers it, and no single text block does.

**How it went:** plan review round 1 returned 16 findings, 3 in a measured fact; eleven were repaired and five
went to the operator. Verify round 1, by a fresh verifier, passed C1 to C7 and left C8 for this record. Both
dispatches closed with no path written outside the helper's own report and scratch folder. No second plan review
was run on the revised spec; the operator was told so before approving.

Docs impact: none

Remaining phases: unchanged

### Delivery record - W100.1 (appended 2026-12-27, from `progress/phases/W100.1/artifacts/delivery-record.md`)

**Phase:** W100.1, the instrument and the figures before, of workstream W100 (what every session carries, cut
down). Actor agent. Delivered 2026-12-27.

**Evidence, repo keel:** commit `00df2ac` on `main`, "W100.1: a script that measures what a session carries, and
the figures before", pushed; `git ls-remote origin refs/heads/main` answered
`00df2ac348e16657c63c862f4ec7f1ae7ff34bb8`. The patch taken at the implement gate and re-taken after each repair
is `progress/phases/W100.1/artifacts/changes-keel.patch`.

**What it produced:**

- `scripts/keel-session-measure.py`, Python, standard library only. It reads Claude Code session transcripts and
  prints numbers, phase ids and fixed labels: the skill text and the ledger total a session took in, the cost of
  each gate, what comes back after a compaction, and what a helper is started with. `--phase <id>` finds the
  session that ran a phase whole; `--after <time>` lists the whole-phase sessions started since.
- Its fixture, `scripts/keel-session-measure-fixture/`, four files, with `sizes.txt` stating the expected output.
- `record/W100/W100.1-before.md`, in four sections.
- Two pins in `.gitattributes` (`.py` and `.jsonl` to LF), two dated SUPERSEDED lines in the spec under
  W100.1-C2 and W100.1-C8, and the index rebuilt.

**The figures later phases stand on** (all in the record):

- The two averages decision D1 judges against: 183,205 bytes of skill text for the three sessions with no
  compaction, 479,283 for the three that compacted.
- The loaded, carried, state tool and compaction figures of all six sessions equal section 1 of the spec, 24 of
  24 cells. The all-sessions ledger average prints as 402,071 where the spec gives 402,070: the exact mean ends in
  .5, cut off there and rounded up here.
- The six sessions cost 10.8803 to 38.3177 US dollars, each within 0.0001 of the dashboard's own figure.
- After each of the five compactions the orchestrator skill's body came back at 60,114 bytes of about 97,000,
  ending in a note that points at reading the skill's file; no earlier file read came back, only five paths.
- A helper of the default type starts at about 130,000 bytes and 48,000 tokens whatever its brief; a type with
  fewer tools starts at a third of that; the same start cost 0.4854 dollars on the session's model and 0.0061 on
  the small one. The ten probes cost 0.5219 dollars, under the 1 dollar of decision D10.

**The operator's answer:** at the human gate, 2026-12-27, "approve as it stands", on the change set, the verify
report with its nine noted items, the five questions settled without asking, and the two SUPERSEDED lines.

**W100.1-C8, the form that could only be run after the commit:** answered. `git diff --name-only a334d11 HEAD --
plugins` printed nothing. Positive control: the same command over `scripts record` listed six paths: the record,
the four fixture files and the script.

**How it went:** plan review round 1 returned 6 findings, 2 in a measured fact, all repaired in plan revision 2;
one of them, attachment type names printed against decision D9, was resolved by keeping D9 (the script prints
names from a fixed list only) and was shown to the operator. Verify round 1 failed with all nine rows passing: the
script printed a compaction's two token fields as the transcript gave them. Round 2 failed the same way on one
sentence of the record, about the note a cut skill body ends in. Round 3 passed. That used the phase's three
iterations. Each dispatch's close named only paths this session wrote itself (the patch, the record and the index,
re-taken just before round 3 was started).

**Items the verify report noted rather than failed,** each answered. Nothing the verifier read was changed after
its pass, so none of these is repaired here; each is carried to W100.2's prompt as a caveat on the record.

1. A phase id pattern that ignores case lets one non-ASCII character (the Kelvin sign) print as a phase id's
   letter. Not changed: it needs a made-up transcript, and the character is one letter. For W110, which rewrites
   the tooling this script's patterns follow.
2. A lone surrogate escape makes a whole transcript unreadable, exit 4 with the fixed message. Not changed: the
   failure is closed and says so.
3. `--phase` given the same phase twice measures it twice. Not changed; a usage note.
4. The record says the ground gate "holds the session's start and its skill loads"; 5 of 29 skill loads come
   after the first ground verdict. Not changed; W100.2 is told not to read it as "no later gate loads a skill".
5. Section 4 says "in bytes of JSON" of the first request; only the tool definitions are JSON, the system text and
   messages are counted as strings. Not changed; the figures are as the script prints them.
6. The gloss of "after record" as the handoff, the commit and the report holds for the commit in 6 of 6 sessions
   and for a handoff in 3 of 6. Not changed.
7. "Messages that the brief is not part of" is loose: the brief is among the messages, 25 bytes of them. Not
   changed; the point it makes, that the brief does not set the size, stands.
8. The script's dollars for probes 8 and 9 are about 0.0002 under Claude Code's own figure for each. Not changed;
   the cap is unaffected on either figure.
9. The body found 55 bytes short in the three four-body compactions is the 60,114-byte orchestrator body, which
   the record says was not looked into. Carried to W100.2 as a finding.

The verifier also listed statements it could not test: the `claude -p` probes' command-line flags, "not sent
until a reload" beyond the next request, the 90-day deletion of transcripts, that no brief changes a helper's
start (an inference from one-line briefs), that the record's cells were copied by script, and the cause of the
`--bare` failure, which the record itself marks unmeasured.

Docs impact: none

Remaining phases: unchanged

A note for W100.2, which does not change its scope: its check W100.2-C8 is written in the same form as
W100.1-C8 and will meet the same fact, that at verify the commit does not exist yet.

### Delivery record - W100.2 (appended 2026-12-28, from `progress/phases/W100.2/artifacts/delivery-record.md`)

**Phase:** W100.2, the map and the layout, of workstream W100 (what every session carries, cut down). Actor
agent. Delivered 2026-12-28.

**Evidence, repo keel:** commit `358f064` on `main`, "W100.2: the section map and the layout of the split, with
the operator's five decisions", 48 files, pushed; before the push `git ls-remote origin refs/heads/main`
answered `67b97daa1d76654328583defb8581fd6b7bab062`, the push exited 0, and after it the same command answered
`358f064abeb9ee91b9b8b98848c535ba797a5c6c`, equal to `git rev-parse HEAD`. The phase declares no repo for a
patch: its output is a record, named in `progress/phases/W100.2/artifacts/act-log.md`.

**What it produced:**

- `record/W100/W100.2-layout.md`, 236,711 bytes, in five sections and an appendix: the section map (24 files,
  261 rows over 237 headings; keep 168, shorten 77, move 14, merge 2, drop 0); the question lists (54
  questions, 349 items, 30 of them marked with the file they are found in after the layout); the layout (38
  files, 14 of them new, each with a byte cap, and what each of seven kinds of session loads); the eleven
  reports, each with its file and drafted text; what a phase writes; and seven trial rewordings.
- In the spec, decision row D12, two SUPERSEDED lines under checks W100.2-C3 and W100.2-C8, and decision rows
  D13 to D17.
- Nothing under `plugins/` or `scripts/`.

**The figures later phases stand on** (all in the record):

- The three bodies a delivery phase loads: 145,072 bytes today, 81,512 after the moves, 72,500 at the caps,
  against the ceiling of 72,536. The four a planning phase loads: 188,477, 111,375, 94,200, against 94,238.
- The caps of the three bodies W100.3 rebuilds: `using-keel/SKILL.md` 4,700, `keel-orchestrator/SKILL.md`
  36,000, `keel-run-phase/SKILL.md` 31,800. After the moves they stand at 5,234, 41,306 and 34,972, so the
  build owes 534, 5,306 and 3,172 bytes of rewording. `keel-plan-workstream/SKILL.md`, W100.4's, owes 8,163
  of 29,863, the largest share.
- Seven trial rewordings took their sections from 44,512 bytes to 26,614, 40% less, with no rule removed.
  Whether that rate holds for sections not tried is unmeasured.
- The layout does not show decision D1 met. Over the three baseline sessions that did not compact, the files
  each took in come to 238,811 bytes on average today, 122,598 after the moves and 106,183 at the caps,
  against 91,602. D1 is measured at W100.5.
- A helper's start: 130,372 bytes today for the one-line probe; the layout's figure is 60,000 with keel's own
  agent definition, unmeasured until W100.3 creates it.

**The operator's answers,** at the human gate, 2026-12-28, each in the words "proceed with recommendation" to a
question put on that point alone, and each now a decision row of the spec:

- D13: the layout as a whole is approved, with the one rule it removes (that every phase reads the actor
  recipe file).
- D14: the two ceilings are kept as caps the builds must meet; a build that cannot bring a file under its cap
  without removing a rule stops at the first such file, names the rule, and returns to the operator.
- D15: a helper reads its own brief.
- D16: keel ships its own helper agent definition, created and measured in W100.3.
- D17: all eleven reports are answered as drafted; none is declined.

Earlier, at the plan gate on 2026-12-27, D12: the ceilings are counted over the skill bodies each figure was
derived from.

**W100.2-C8, the form that could only be run after the commit:** answered. `git diff --name-only 67b97da HEAD
-- plugins scripts` printed nothing. Positive control: the same command over `record` printed
`record/W100/W100.2-layout.md`.

**How it went:** the plan review returned 15 findings and then 9, and the layout was redone on measured
paragraph sizes after the first. Verify ran seven rounds. Rounds 1 to 6 each passed all eight checks and failed
on statements of the record outside them: 1, 1, 1, 1, 3 and 3 findings, none in a figure of the layout, some in
text an earlier repair had written. The operator lifted the round cap three times, by 1, 2 and 2 rounds (cap 8),
and on 2026-12-28 decided that round 7 be a closed round, in which only the eight checks, the SUPERSEDED lines
and the lines changed since round 6 could fail it. Round 7 passed. The repairs between rounds swept, with
helpers, every item of section 2 against the section it names, the prose of the other sections, and the 79
shortened and merged rows against their items. One dispatch close ("sweep C") named a path written while the
helper was out, `record/W100/W100.2-layout.md`: this session wrote it.

**Items the round 7 verify report noted rather than failed,** each answered. Nothing the verifier read was
changed after its pass.

1. The verifier's brief said section 5 has 66 sizes; the verifier counted 67 stated sizes over 63 distinct
   files, all correct. Not changed: the record states no such count; the 66 was the brief's and an earlier
   round's way of counting. W100.3's prompt gives no count of them.
2. The item under the Signals heading of `keel-orchestrator/SKILL.md` says "the state file outranks the
   conversation", where the paragraph says "the state file is right"; the words "outranks the conversation"
   stand before the file's first heading. Not changed: the sense is the same. W100.3's prompt tells the build
   that an item of section 2 is matched by sense, and by a search only where it quotes.
3. The record writes 39,093 where `record/W100/W100.1-before.md` writes `39093`. Not changed; the figure is
   right.

Round 6's report also listed, as not deciding: that the seven trial blocks in the appendix each measure one
byte less than the size stated for the trial file, which fits a final newline the block does not carry
(not opened by the verifier, and not re-measured here); and
that its reading of items against rows was complete for the phase session's files and sampled for the rest.
The sweep of all 79 shortened and merged rows before round 6 covered the rest.

**For W100.3 to re-take, not inherit:** the spec's check W100.3-C5 speaks of nine cited headings, eight in
`keel-orchestrator/SKILL.md` and one in `keel-run-phase/SKILL.md`; section 3.4 of the record lists ten. Which
is right is a fact for that phase's ground gate. The spec's "100 headings" in the nine files (W100.3-C3) is
likewise re-taken there from the map.

Docs impact: none

Remaining phases: unchanged

A note that does not change their scope: D16 adds one file to W100.3's build that lies outside the three skill
folders its check W100.3-C2 lists, `plugins/keel-workflow/agents/keel-helper.md`; no check of that phase
refuses it, and its prompt carries the decision.

Delivery record - W100.3 (2026-12-28): `progress/phases/W100.3/artifacts/delivery-record.md`.

Delivery record - W100.4 (2026-12-29): `progress/phases/W100.4/artifacts/delivery-record.md`.

## 6. Out of scope

- The state tool and its output: W110 (D3, proposed by the planning session).
- The gates and the session shape: W109.2 (E5 D1, decided by the operator).
- What the clean-up removed: not read (D6, decided by the operator).
- This repository's instruction files: W109.2 is asked to place them (D11, proposed by the planning session).
- Wording for other AI tools: W111.
- The other shell output a session takes in (suites, the commit check, other commands), 15.4% of its bytes: no row
  of E5's ledger, and not keel's text.

## 7. Open questions

- Whether half is reachable without losing a rule. W100.2's map answers it; if not, the operator decides there.
- Whether a helper can be started with less than it is given today. W100.1 measures it; if not, the layout says
  so and the fourth item of the ledger's row is answered with that finding.

## 8. Process lessons

## 9. Was it worth it
