# W99 - The state tool, its hooks and its hand-offs fixed

**Status: DELIVERED 2026-12-06 - closed out; every phase delivered.** · **Created:** 2026-12-04 · **Last updated:** 2026-12-06

**Parent:** project root
**Goals:** G3, G7
**Repos:** keel (the product: this repo's own top folder)
**Source:** the triage `record/W97/W97.1-triage.md`, section "Workstreams to register" (twelve
signals confirmed for W99: S0178, S0183, S0191, S0192, S0193, S0194, S0196, S0197, S0198, S0199,
S0201, S0204); planned at W99.0
**Related:** W98 - closed 2026-12-04; it left `scripts/keel-session-start.ps1` to W99 (W98's D4).
W94 - keel developed from a second machine; W95's need on W94 is the next live case of S0196, and
S0183 and S0193 matter most once a second machine and background worktrees are in use. W100 - the
skill-text rules, later in the order; W99 changes three skills' text for S0192, and W100 inherits it.

<!-- keel:phases W99.1,W99.2,W99.3,W99.4 run=W99.1,W99.2,W99.3,W99.4 -->

This spec is written for the public repo: it names no user folder, no machine and no other project
on this machine. A path under the user folder is written from `~`.

---

## 1. The finding

Twelve defects in the state tool, `keel-state.ps1` (here "the wrapper",
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`), and in what it hands to
other tools: the session-start hook, the document index, git and the release notes. Each was filed
as a signal, re-checked against keel on 2026-12-03 and confirmed for this workstream by the triage.
Re-measured at W99.0 before planning; the full records are
`progress/phases/W99.0/artifacts/grounding.md` and `investigation.md`.

**Measured 2026-12-04, at b59fc7a:**

- **The code is what the signals measured.** `git diff --quiet <c> HEAD -- plugins CHANGELOG.md
  .gitattributes scripts/keel-session-start.ps1` exits 0 for `bf42249`, `bfa5504` and `2088336`, the
  commits the twelve signals were measured at. Control: `git diff --quiet 2088336 HEAD -- scripts`
  exits 1 (W98 changed `scripts/`). So every line number a signal cites holds; those the plan uses
  are re-read below.
- The twelve records (`~/.keel/signals/<id>.json`, a Python loop): issues 13, 18, 26, 27, 28, 29, 31,
  32, 33, 34, 36, 38 on the public repo; each holds one judgement, W97.1's CONFIRMED naming W99.
  `keel-state.ps1 signals -Brief`: "32 open of 206 total; 2 open signal(s) not yet pushed." and "0
  deprioritised signal(s) DUE for review; 0 unscheduled (no return date)."
- **S0178** `scripts/keel-session-start.ps1` line 50 forwards a `status -Brief` line when it
  `-cmatch`es `'WARNING|STOP:|OVERDUE:|CHASE:|open signal|have NOT reached|COULD NOT REACH|is NOT on
  the remote'`, anywhere in the line. A census of the `status` arm's print calls and their helpers,
  taken from the code at W99.0: 73 line forms, 72 under `-Brief`; the pattern passes 30 and drops
  43. Eight dropped forms report something to act on: `git NOT FOUND on PATH`, `Outward acts are
  blocked`, `the remote 'origin' holds <sha> ... not in this clone`, `<id> waits on <id>, which names
  no phase or workstream`, `brief: <path> (MISSING ...)`, the handoff `STALE` line, `next: none named
  - ... after a merge`, and `N item(s) received and not yet answered`. About sixteen dropped forms
  carry free text (a scope, a title, a waitingOn, a person's name, a path; the count moves by one with
  whether a branch name is counted). `printf` of `next: W5.1 (fix the WARNING
  text)`, a `STALE - written at state revision x` line and a `W95 waits on W94 (x)` line through
  `grep -cE` with the pattern printed `1`: the `next:` line. `find plugins -path '*hooks*' -type f |
  wc -l`: 0, so keel ships no plugin hook and this one is repo-local; control, `find . -path
  './.githooks*' -type f | wc -l`: 2.
- **S0183** wrapper line 292 `function Now      { (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss') }`;
  `grep -n -E '\(Now\)|= Now$' <wrapper> | wc -l`: 56 call sites; `grep -n zzz`: line 766 only, in
  `Add-SpOffset`. `Get-SpInstant` reads a bare and an offset stamp alike (`[DateTimeOffset]::TryParse`
  after `Add-SpOffset`). A census of stamp readers at W99.0 found one that breaks on an offset:
  `scripts/test-shared-progress.ps1` line 2456 (case NEEDS-export) parses a need's `at` with
  `[datetime]::ParseExact(..., 'yyyy-MM-ddTHH:mm:ss', ...)`. Two readers compare stamps as text:
  `Write-HandoffLine` (`$Matches[1] -ge $hoStamp`) and `clear-waiting`'s choice of the latest gate
  (`Format-StateStamp ... -gt`); under Windows PowerShell 5.1, `'2026-12-04T11:00:00-05:00' -gt
  '2026-12-04T09:00:00-08:00'` is True as text and False as instants. Two readers publish: the issue
  body's `| Filed | $($Sig.created) |` (line 5291) and the sighting comment's `| Seen | ... |` (5327).
  Committed stamps already carry the offset: `Add-SpOffset` adds it on the way into `progress/`, this
  repo is public (`gh repo view --json visibility`: `PUBLIC`), and `git grep -l -E
  'T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}' -- progress plan/handoffs | wc -l` prints 63 of
  the 189 files `git ls-files progress plan/handoffs | wc -l` lists.
- **S0191** wrapper `resolve-signal` arm: lines 9865 and 9878 print `Issue #$issueNum NOT closed`
  after a failed comment and a failed close; line 9888 `exit 0` is the arm's last line. The wrapper's
  exit table (line 39) gives 99 to "an outward act did not complete". `grep -n "NOT closed"` over
  `test-signal-judgement.ps1` and `test-outward-guard.ps1`: no line, so no row reaches either
  failure. Control: `grep -o -i CloseIssue` over the same two: 27 and 7.
- **S0192** `plugins/keel-workflow/skills/keel-plan-workstream/SKILL.md` lines 79-80: "its first
  phase carries the need, and that phase's prompt is written after the needed work delivers, against
  what it actually produced." `keel-run-phase/SKILL.md` line 545 takes "the **next runnable phase in
  this workstream**"; `grep -n -i prompt keel-close-workstream/SKILL.md`: line 190 only, about
  `-Apply`. The wrapper prints `brief:` only inside `if ($briefPath)` (lines 6386-6399), so a phase
  whose need is met and which has no prompt is named with no brief; `close` (8148-8166) prints only
  `<ws> closed. Run keel-close-workstream to route its friction.`
- **S0193** wrapper `Resolve-Project` line 637 `Slug = (Split-Path -Leaf $dir)`; `keel-index.ps1`
  line 112 the same, line 310 `modified = $File.LastWriteTime.ToString('yyyy-MM-dd')`; its check
  compares only the inputs hash. `grep -n -i -E "worktree|git-common-dir|common-dir"` over the
  wrapper exits 1, and over the plugins' markdown too; control, a machine-local note on worktree
  sessions in this repo: 13 matching lines. Probe in a scratch worktree of this repo at `b59fc7a`
  (removed after): `resolve` printed `project 'wt-probe'`; `status` exited 0 with the header `wt-probe
  - keel - the tooling itself`, since this project's state is in `progress/` inside the copy; `git
  rev-parse --git-dir` printed `.git/worktrees/wt-probe` under the main `.git`, and
  `--git-common-dir` the main `.git`.
- **S0194** wrapper line 5670 writes `status = 'active'` in `init-project`; the `list` arm's comment
  says the field "is written once ... and by no other verb". A shared project keeps it in
  `progress/project.json`, read at line 1209 (`Get-Prop $spPs.Obj 'status' 'active'`), form fields
  `title, created, status` (line 820). No verb changes it: `grep -n -E "status *= *'active'|'concluded'"`
  over the wrapper prints line 5670 only, so no line writes `'concluded'`; the same command's hit on
  5670 is its control.
- **S0196** wrapper `Get-NeedState`: "A phase added since the need counts as a revision; a
  hand-over's successor does not" is the one exception. `keel-state.ps1 status`: `W95 waits on W94
  (workstream PLANNED; open: W94.0 planned, ...)`, so W94's planning rows will be the next live case.
- **S0197** wrapper `Test-BindExempt` exempts `reference/INDEX.md`, `plan/handoffs/*.md`,
  `plan/workstreams/<ws>_*.md`, `plan/prompts/<ws>.*-prompt.md` and `progress/*`, and no
  `plan/epics/` path. Every non-zero `bindingCheck` in `progress/closed/*.json` (Python walk): W93's
  record gate, 2026-12-02T11:47:13-05:00, `(project):plan/epics/E3_one-public-repo.md (new since
  PASS)`; W96 five and W98 two, none naming an epic document.
- **S0198** `CHANGELOG.md` marketplace 0.92.0 entry, "**Known limits, not a complete list.**" (line
  304): no case of a file created and deleted while the helper is out. `CHANGELOG.md` flattened and
  lower-cased (`tr '\n' ' ' | tr -s ' ' | tr 'A-Z' 'a-z'`), then `grep -o <phrase> | wc -l`:
  `created and removed` 0, `created and deleted` 0, `removes it` 0; control `known limits` 6.
- **S0199** `grep -n -i gitattributes <wrapper>`: one line, 9647, a comment; `share-progress` names
  no `.gitattributes`. Scratch repo on this machine (`core.autocrlf` true from the system config):
  a patch under `progress/phases/W1.1/artifacts/` with 3 CR LF pairs stored 0 with no
  `.gitattributes`, 0 under `* text=auto`, and 3 with `progress/** -text` added; `git check-attr
  text` printed `text: unspecified`, `text: auto` and `text: unset` in the three. The defect is wider than filed: no
  `.gitattributes` at all strips the carriage returns on such a machine.
- **S0201** `CHANGELOG.md` line 121, 0.96.0 entry: "one kept waiting more than 10 seconds refuses at
  89, writing nothing." `Get-ProjectPublicName` (lines 5104-5121) takes the code lock once per
  project per run, saving a code where there is none.
- **S0204** wrapper line 9752 writes `refiledInto` on the old record only; the due and unscheduled
  counts (9355-9356) read each open signal's own last judgement (`Get-SignalReviewState`, line
  4127). Every W99 record holds W97.1's judgement, so no open signal depends on a carried one today.
- Releases: `git describe --tags --abbrev=0 --match 'v*'`: `v0.98.0`; `keel-workflow` 0.90.0,
  `keel-project` 0.4.9, marketplace 0.98.0. `gh run list --workflow suites.yml --limit 2`: W98.3's
  and W98.2's runs, `completed success`, 39m and 57m.
- `tree` and `order`: W99 at the project root, claiming G3 and G7, #1 in the order ahead of W94, W95
  (waits on W94) and W100; one person owns every open phase.

**Not read:**

- How a machine-local project behaves in a linked worktree today: no such project has one (a loop
  over the 10 machine-local states' roots found 5 that exist, each with a `.git` folder and none a
  `.git` file); S0193's instance of 2026-11-21 says `status` exits 91, and W99.4-C1 runs it.
- Whether the handoff `STALE` comparison misreads where Windows PowerShell 5.1 and PowerShell 7 both
  write: the wrapper runs under 5.1 (its line 5), and `grep -rln pwsh scripts .githooks .github
  .claude/settings.json` finds two files, `scripts/check-suite-docs.ps1` and `suites.yml`, each a
  comment saying the hooks run 5.1; control, the same over the wrapper finds its line 5. W99.4-C14
  compares instants, which settles it either way.
- A records tree kept in a declared repo other than the project folder, the second half of S0197's
  report (section 2).
- The suites' bodies beyond the rows named: they are the implementing phases' subject.

## 2. Scope decision - what this workstream does not repair

- **S0205 and S0206** (the plugins gate's write scan misses five shell writes; the validator's
  section 6 misreads a one-line parameter block) stay out, for the next triage (D1).
- **S0197's declared-repo half.** Keel's planning skills write the spec, prompts, handoffs, index and
  epic documents in the project folder (`keel-plan-workstream`'s description: "in the project
  folder"); the one instance with records in a declared repo was keel's own move on 2026-12-01. The
  binding's other warnings found in `progress/closed/` (`keel.json`, a phase folder's investigation
  and verify reports, `suites.yml`) were filed as no signal and are not taken (D8).
- **No backfill of carried judgements** onto the 29 records re-filed on 2026-12-03; W97.1 judged
  each of them CONFIRMED since (D4).
- **The dispatch comparison is not changed**; its known limits are corrected (D5).
- **A concluded project refuses no verb** (D10), and an older keel's rewrite of
  `progress/project.json` drops the conclusion's reason and time without a warning (W99.3's Risk).
- **`.gitattributes` in a project already sharing its progress** is not rewritten; `status` reports
  it (D11).
- **Stored stamps are not rewritten** (D2, D14), and the 63 tracked files already carrying the
  offset stay in this repo's history.
- **`DESIGN-CHARTER.md` is not edited.** A worktree's project name is still derived, never stored
  (P20).
- **Unverified, stated:** the mixed-host `STALE` comparison (section 1, Not read).

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-04 | S0205 and S0206 stay out of W99 and wait for the next triage. | **Decided by the operator**, 2026-12-04, by leaving uncorrected the assumption stated in the question put at W99.0's investigate gate ("They wait for the next triage. Say if you'd rather fold them into W99 as an extra phase.", copied in `progress/phases/W99.0/artifacts/investigation.md`, section 7) and answering "proceed with recommendation". Both are `scripts/` defects, W98's area, with no judgement yet. |
| **D2** | 2026-12-04 | Every new stamp keel writes carries its UTC offset (`Now` formats `yyyy-MM-ddTHH:mm:sszzz`); stored stamps stay as written and every reader takes both forms; the issue body's `Filed` line and the sighting comment's `Seen` line publish the time converted to UTC with a `Z`. | **Decided by the operator**, 2026-12-04, approving option A of the question put at W99.0's investigate gate ("proceed with recommendation"): "Publish those two times in UTC (recommended). Keel keeps the zone on this machine, and the two published lines convert to UTC". Extended by D14. Rejected: B, publish the offset (reveals the filer's zone); C, the date only (two reports of one day cannot be ordered); D, leave S0183 unfixed. |
| **D3** | 2026-12-04 | `resolve-signal -CloseIssue` exits 99 when the closing comment's `POST` or the `gh issue close` call fails, after recording the resolution and printing the retry line as today. Its four other `NOT closed` paths, where no GitHub call is made (no destination chosen, `gh` not resolved, the outward guard blocked it, the closing comment held for uncleared findings, whose line reads `NOT commented on or closed`), keep exit 0 and their lines. | **Proposed by the planning session.** The wrapper's own exit table gives 99 to an outward act that did not complete, and `signals-push` and `signals-relink` already use it for a failed call; exit 0 after a failed call contradicts the table, so this repairs a defect rather than tightening a contract (P24). S0191 names the two failed calls; the four paths that make none were left at exit 0 on purpose (the guard branch's comment says so), and the outward-guard suite pins two of them. |
| **D4** | 2026-12-04 | `resolve-signal -As REFILED -Into <id>` copies the old record's last judgement onto the new record when the new record holds none, unchanged and marked `carriedFrom: <old id>`; it copies nothing onto a record that holds one, and says which it did. No backfill. | **Proposed by the planning session**, the first repair S0204 names. Rejected: having the counts read through a REFILED record to its successor, which puts one signal's review state in two records (P10). |
| **D5** | 2026-12-04 | S0198 and S0201 are answered in the 0.99.0 `CHANGELOG.md` entry: the exit-89 sentence corrected, and the create-and-delete case added to the dispatch comparison's known limits. The comparison and the helper briefs are unchanged. | **Proposed by the planning session.** The changelog is where both lists of known limits live. A sentence in the briefs telling a helper that a file it removes goes unseen would invite the act; a hook recording every subagent write is a new hook (P14) whose input was never measured. |
| **D6** | 2026-12-04 | In `Get-NeedState`, a phase of the needed workstream created while that workstream's planning phase (kind `plan`) is undelivered, and the planning phase itself, do not count as revising it; a phase created after it is delivered still does; a workstream with no planning phase reads as today. | **Proposed by the planning session**, the first repair S0196 names. The phases registered at a planning phase's enact are the plan the need was declared against. |
| **D7** | 2026-12-04 | `record-verdict -Gate record` and `close` print one line for each waiting phase whose needs that delivery completes, which has no prompt and which is not a planning phase (kind `plan`, whose brief is a handoff by design), naming it and `revise-phase -PromptPath`; `keel-run-phase` gate 8 and `keel-close-workstream` say the session that sees the line writes that prompt, from the phase prompt template, against what the delivered work produced; `keel-plan-workstream`'s held-phase sentence points at them. | **Proposed by the planning session.** The session that delivers the needed work holds what the prompt must describe, as the record gate already does for the next phase in its own workstream. Rejected: `status` naming the missing prompt to the session about to run the phase, which would write its own brief. |
| **D8** | 2026-12-04 | `Test-BindExempt` exempts the documents of the epics above the phase's workstream (`plan/epics/<E>_*.md`); another epic's document still warns. The declared-repo half of S0197 is not taken. | **Proposed by the planning session**, the first repair S0197 names; the declared-repo half for the reason in section 2. |
| **D9** | 2026-12-04 | Four phases, W99.1 to W99.4, each pushing `main` at enact and reading GitHub's run of the suites. One release, cut at W99.4's enact: `keel-workflow` 0.91.0 and the marketplace 0.99.0, bumped at W99.1 and folded after it; `keel-project` 0.4.10, bumped at W99.4, its first change since `v0.98.0`. | **Proposed by the planning session.** A minor bump, since W99 adds a verb and a switch (`CONTRIBUTING.md`, "Versioning"). Each phase's push already gets its own GitHub run, so a release per phase would cost no extra run; one release saves three release confirmations (each always asked, since a release reaches every installed copy that updates) and three updates on every installed copy. The cost is that the fixes reach installed copies only when W99 ends. |
| **D10** | 2026-12-04 | A new verb, `conclude-project -Detail "<why>"`, sets the project's `status` to `concluded` with `statusReason` and `statusSetAt` (the names a goal's status uses), in `state.json` or `progress/project.json`; `-Reopen -Detail` sets `active`. A concluded project's `status` opens with `CONCLUDED <date>: <reason>`, names no next item and prints no `OVERDUE:` or `CHASE:`; `list` marks it. No verb is refused. | **Proposed by the planning session**, S0194's repair. Charter question 1 (P12): a new verb, deepening a field that exists and is written by nothing else; no other verb absorbs it. Refusing writes would add a rule nothing has yet failed (P13). |
| **D11** | 2026-12-04 | `share-progress` writes `progress/**/*.patch -text` into the project's `.gitattributes`; `status` in a shared project warns when `git check-attr text` for a patch path under `progress/phases/` does not read `unset`. | **Proposed by the planning session.** Section 1's scratch measurement: no `.gitattributes` at all strips the carriage returns where `core.autocrlf` is on, so a warning keyed on `text=auto` would miss the commonest case. Scoped to patches, so a project's other progress files keep their line-ending rules. |
| **D12** | 2026-12-04 | `status` gains `-Actionable`, printing only lines marked actionable at their print site, each with its continuation lines, and nothing on a clean project; `keel-session-start.ps1` runs it and forwards what it prints, dropping its token list. | **Proposed by the planning session**, the first repair S0178 names: the wrapper decides once, at the line it prints, what is worth a nudge (P10). Charter question 1: a switch on an existing verb. Rejected: an anchored token list in the hook (two homes kept in step by a test) and a validator comparison (it would need a parser of the wrapper's print calls). |
| **D13** | 2026-12-04 | A folder whose `.git` is a file naming `<common git dir>/worktrees/<name>` is a linked worktree: the wrapper and `keel-index.ps1` take the project's name from the main checkout's folder, keep the root at the worktree, run no git to find out, and say so in `resolve` and `status`. `keel-index.ps1 -Write` keeps an entry's recorded date when its hash is unchanged. | **Proposed by the planning session**, the first repair S0193 names. Writes then land in the copy being edited, with the project's own name. A relative repo path in `keel.json` resolves from the worktree, so `repos` and a phase's patch read the copy being edited, which is intended. Rejected: taking the name from `keel.json`'s `name`, which would change how every project resolves, and `init-project`'s refusal message says "A project's name comes from its folder's name". |
| **D14** | 2026-12-04 | From W99.4 on, every stamp keel writes into a committed file (a shared project's progress files and every handoff) is in UTC with a `Z`; stamps kept only on this machine carry the local offset (D2); `status`, `tree` and the other displays show a stamp in local time; stamps already committed stay as written. | **Decided by the operator**, 2026-12-04, approving option A of the question put at W99.0's plan gate ("proceed with recommendation"): "Extend your decision: from now on, committed progress files and handoffs also write times in UTC (recommended). ... I'd do that conversion, inside W99.4." Asked because plan review found this repo public and 63 of 189 tracked progress and handoff files already carrying the offset. Rejected: B, keep D2 as it stood (the zone stays in every new progress file); C, drop the stamp fix. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W99.1** | resolve-signal -CloseIssue exits 99 when its comment or close fails; a re-filed signal carries its last judgement to a successor that has none; the changelog corrects two known limits; the release's version bumps | agent | keel | - | the wrapper (`resolve-signal`), `scripts/test-signal-judgement.ps1`, `CHANGELOG.md`, the two manifests, `README.md`, `ARCHITECTURE.html`; the phase's act log and delivery record | push `main`; GitHub's run of the suites read |
| **W99.2** | A needed workstream's planning rows stop raising the revised-need warning; a delivery that frees a phase with no prompt names it, and the skills say who writes that prompt; the epic document above a workstream is exempt from the verify binding | agent | keel | - | the wrapper (`Get-NeedState`, `record-verdict`, `close`, `Test-BindExempt`), `keel-run-phase`, `keel-close-workstream` and `keel-plan-workstream` `SKILL.md`, `scripts/test-ordered-plan.ps1`, `scripts/test-shared-progress.ps1`, `CHANGELOG.md`; the phase's act log and delivery record | push `main`; GitHub's run of the suites read |
| **W99.3** | A verb records a project as concluded or reopens it, and status and list say so; share-progress writes a rule keeping committed patches binary, and status warns where git would treat them as text | agent | keel | - | the wrapper (`conclude-project`, `status`, `list`, `share-progress`), `scripts/test-shared-progress.ps1`, `scripts/test-ordered-plan.ps1`, `CHANGELOG.md`, the inventories; the phase's act log and delivery record | push `main`; GitHub's run of the suites read |
| **W99.4** | The project resolved from a linked git worktree is the main checkout's, in the wrapper and the index, which keeps unchanged entries' dates; every new stamp carries its offset, committed and published stamps in UTC, compared as instants and shown in local time; the session-start hook forwards what status marks actionable; the release cut | agent | keel | - | the wrapper (`Resolve-Project`, `Now`, the issue and sighting bodies, `status -Actionable`), `keel-index.ps1`, `scripts/keel-session-start.ps1`, the three suites named in its block, `CHANGELOG.md`, the `keel-project` manifests, the inventories; the phase's act log and delivery record | push `main`; GitHub's run read; the release cut on the operator's word |

**Run order: W99.1, W99.2, W99.3, W99.4 - numeric.** No phase needs another's output, with one
exception that fixes the last place: W99.4 marks the two `status` lines W99.3 adds (`CONCLUDED` and
the patch-rule `WARNING:`), and cuts the release that ships all four. W99.1 goes first because it opens the release's version bump. The next
runnable phase is **W99.1**.

## 5. Phases in detail

### Phase W99.1 - signal records and their issues, and two release notes corrected

In the wrapper's `resolve-signal` arm: with `-CloseIssue`, when the closing comment or the close
fails, the arm still records the local resolution and prints the retry line it prints today, and
then exits 99, the code the wrapper's own exit table gives to "an outward act did not complete", as
`signals-push` and `signals-relink` already do; the four `NOT closed` paths that make no GitHub call
keep exit 0 (S0191, D3). With `-As REFILED -Into <new id>`, when
the new record holds no judgement, the old record's last judgement is copied onto it, unchanged in
verdict, return date and text, marked `carriedFrom: <old id>`, so `signals` lists it and its due and
unscheduled counts read it; when the new record already holds a judgement nothing is copied, and the
line the verb prints says which happened (S0204, D4). The new `CHANGELOG.md` entry carries two
corrections to earlier entries' known limits: a refusal at exit 89 on the project-code lock can follow
a code already saved for another project in the same run, and its message names what was written
(S0201); and the dispatch comparison does not see a file a helper creates and deletes before it
returns (S0198, D5). The phase opens the release: `keel-workflow` 0.91.0, marketplace 0.99.0, both
generated inventories rebuilt (D9). Rows in `scripts/test-signal-judgement.ps1`.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | `-CloseIssue` exits 99 when the closing comment fails, the resolution recorded | W99.1-C1 |
| R1a | The four paths that make no GitHub call keep exit 0 | W99.1-C3 |
| R2 | `-CloseIssue` exits 99 when the close fails after the comment, and a re-run still closes it | W99.1-C2 |
| R3 | A close that succeeds still exits 0 | W99.1-C3 |
| R4 | `-As REFILED` copies the old record's last judgement onto a new record that holds none, marked with the old id | W99.1-C4 |
| R5 | The carried judgement is counted: a passed return date is DUE again | W99.1-C4 |
| R6 | Nothing is copied onto a new record that already holds a judgement, and the verb says so | W99.1-C5 |
| R7 | The changelog corrects the exit-89 sentence | W99.1-C6 |
| R8 | The changelog lists a file created and deleted while a helper is out as a known limit of the dispatch comparison | W99.1-C6 |
| R9 | The version bump and inventories for the release | W99.1-C8 |
| R9a | The prose the phase ships (changelog entry, wrapper help and comments) is true of the code | W99.1-C7 |
| R10 | Pushed, and GitHub's run of the suites for the commit read and recorded | W99.1-C9 |

W99.1-C8 also bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W99.1-C1** - A new row in `test-signal-judgement.ps1`, with a fake `gh` that fails the comment
  `POST`: `resolve-signal <id> -As REJECTED -Detail <text> -CloseIssue` exits 99; the record's `state`
  reads `REJECTED` (the `-As` value; the wrapper's verdicts are PROMOTED, REJECTED, UNREPRODUCIBLE and
  REFILED), with no `issueCommentedAt` and no `issueClosedAt`; the output holds `NOT closed:
  the closing comment could not be posted`. Broken output, read from the code at `b59fc7a`: the arm's
  one exit after a resolution is `exit 0` (line 9888), so the same row reads exit 0. Unmeasured as a
  run today: no row reaches either failure (`grep -n "NOT closed"` over the signal and outward-guard
  suites: no line). (S0191, from D3)
  - **SUPERSEDED 2026-12-04, at W99.1's investigation:** "no row reaches either failure" is wrong.
    REFILE row RF5 passes `-Detail 'FAILME retry fixture' -CloseIssue`, which group RECORD's fake
    `gh` refuses on the comment `POST`, and asserts exit 0 on that call and on its retry; the
    baseline run at W99.1's grounding passed it. The grep searched the suites for the wrapper's
    output text, which a row need not quote. **Replacement:** the verifier runs the C1 row (RF6) and
    the C2 row (RF7) against the wrapper as it was at `b59fc7a` (`git show b59fc7a:<wrapper path>`
    into a scratch folder, then `test-signal-judgement.ps1 -RefileOnly -AgainstWrapper <that copy>`),
    and each fails there on its exit-code assertion while passing against the shipped wrapper.
    Measurement: `progress/phases/W99.1/artifacts/investigation.md`, section 1.
- **W99.1-C2** - A second row, with a fake `gh` that answers the comment and fails `issue close`:
  exit 99, `issueCommentedAt` set, no `issueClosedAt`, output holds `NOT closed:` and `The closing
  comment is posted`; the same command re-run with a `gh` that answers both exits 0 and sets
  `issueClosedAt`. Broken output: as C1, exit 0. Unmeasured as a run today, as C1. (S0191, from D3)
- **W99.1-C3** - Every existing `-CloseIssue` row in the signal and outward-guard suites still
  passes and still reads exit 0 where it read it at `b59fc7a`, the outward-guard rows for a blocked
  `resolve-signal` among them; the verifier lists them by name. And the four paths that make no
  GitHub call (no destination, `gh` not resolved, guard blocked, comment held for findings) each still
  exit 0 with their line (`NOT closed`, or `NOT commented on or closed` for the held comment), each shown by a row or read in the code. Broken instrument: a
  suite run that skips those rows reports 0 failures too, so the rows are named; a repair that sets 99
  on every `NOT closed` line fails the four. (S0191, from D3)
  - **SUPERSEDED 2026-12-04, at W99.1's investigation:** "still reads exit 0 where it read it at
    `b59fc7a`" does not hold for REFILE row RF5, whose first call and matching retry meet a refused
    comment and read 99 under D3. **Replacement:** RF5 requires 99 on those two calls and still
    requires its middle call (a retry naming another signal) to refuse at 90, writing nothing and
    calling `gh` not at all; every other `-CloseIssue` row in the two suites is held to exit 0 as
    written. Measurement: `progress/phases/W99.1/artifacts/investigation.md`, section 1.
- **W99.1-C4** - In a scratch store: S1 OPEN with one judgement DEPRIORITISED, return date the day
  before the run; S2 OPEN with none. `resolve-signal S1 -As REFILED -Into S2 -Detail <text>` leaves
  S2 with exactly one judgement whose verdict, return date and detail equal S1's last and whose
  `carriedFrom` is `S1`; `signals -Brief` prints `1 deprioritised signal(s) DUE for review`. Broken
  output, measured 2026-12-03 and recorded in S0204: with 18 re-filed predecessors ending DEPRIORITISED
  with dates, `signals -Cluster` printed `0 deprioritised signal(s) DUE for review; 0 unscheduled`.
  (S0204, from D4)
- **W99.1-C5** - The same with S2 already holding one judgement: after the re-file S2 holds that
  one judgement only, and the verb's output says the old judgement was not carried because the new
  record has its own. Broken instrument: a copy that always appends leaves S2 with two. Unmeasured
  today: the row does not exist. (S0204, from D4)
- **W99.1-C6** - In the new `CHANGELOG.md` entry, the text above `## marketplace 0.98.0`: one
  sentence names exit 89 and says a refusal can follow a project code already saved in the same run;
  one sentence says the dispatch comparison does not see a file created and deleted while the helper
  is out. Read by the verifier against `Get-ProjectPublicName` and the `dispatch-close` arm. The
  0.96.0 and 0.92.0 entries are unchanged: `git diff` of `CHANGELOG.md` adds lines only above the
  0.98.0 heading. Broken instrument: a search for `89` over the whole file finds the 0.96.0 entry's
  sentence ending "refuses at 89, writing nothing.", the sentence being corrected, so the check reads
  the new entry only. (S0201, S0198, from D5)
- **W99.1-C7** - Closed-world over the prose the phase ships: the new `CHANGELOG.md` entry, and the
  wrapper comment and help lines the phase adds or changes (`git diff -U0`). Each sentence asserting
  shipped behaviour is true of the shipped code; a miss a reader finds outside that list is noted and
  answered in the delivery record. Broken instrument: a list built from memory misses a changed line
  the `git diff -U0` listing shows. Unmeasured today: the prose does not exist.
- **W99.1-C8** - Bounds the phase: `keel-workflow` is 0.91.0 in its `plugin.json` and in
  `.claude-plugin/marketplace.json`, the marketplace 0.99.0; `gen-suite-docs.ps1` (no `-Write`)
  reports no drift; the signal and outward-guard suites exit 0 with 0 failures and case counts at
  least their counts at `b59fc7a`; `check-suite-docs.ps1 -CommitGate` with the phase's files staged
  exits 0; `git diff HEAD --name-only` lists no path outside the wrapper, the signal suite,
  `CHANGELOG.md`, the two manifests, `README.md`, `ARCHITECTURE.html` and the records folders.
  Unmeasured today: the change does not exist; the counts at `b59fc7a` are taken at W99.1's
  grounding. (from D9)
- **W99.1-C9** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote
  origin refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success`. Control, run at W99.0: `gh run list --workflow suites.yml --limit 2` printed W98.3's
  and W98.2's runs, each `completed success` on `main`, so the instrument reads runs; a commit with no
  run prints no row for it.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** low. A caller that reads `-CloseIssue`'s exit code now sees 99 where it saw 0 on a failure;
the skills tell a session to read the printed lines and re-run, which is unchanged.
**Out of scope for this phase:** backfilling judgements onto the 29 records re-filed on 2026-12-03,
every one of which W97.1 judged CONFIRMED with no return date (D4); the dispatch comparison itself
(D5).

### Phase W99.2 - needs, held prompts and the epic ledger

Three repairs in how the plan's state reads its own writes. **S0196:** in `Get-NeedState`, a phase
of the needed workstream registered while that workstream's planning phase (kind `plan`, its
`W<n>.0`) is not yet delivered, and that planning phase itself, no longer count as revising the
workstream; a phase registered after the planning phase is delivered still does, and a workstream
with no planning phase reads as today (D6). **S0192:** the verbs that meet a need, `record-verdict
-Gate record` for a phase and `close` for a workstream, print one line for each waiting phase whose
needs this delivery completes, which has no prompt and which is not a planning phase, naming the phase and the `revise-phase
-PromptPath` that registers one; `keel-run-phase` gate 8 and `keel-close-workstream` say the session
that sees the line writes that prompt there, against what the delivered work produced, and
`keel-plan-workstream`'s sentence on a held phase's prompt points at them (D7). **S0197:**
`Test-BindExempt` exempts the documents of the epics above the phase's workstream, `plan/epics/<E>_*.md`,
which keel's planning skills tell a record gate to append to (D8). Rows in
`scripts/test-ordered-plan.ps1` and `scripts/test-shared-progress.ps1`.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | A phase registered while the needed workstream's planning phase is undelivered raises no revised-need warning | W99.2-C1 |
| R2 | The planning phase itself raises none | W99.2-C1 |
| R3 | A phase registered after that planning phase is delivered still raises it | W99.2-C2 |
| R4 | A needed workstream with no planning phase reads as today | W99.2-C2 |
| R5 | A record gate that completes a promptless phase's needs names it and the command | W99.2-C3 |
| R6 | A `close` that completes them does the same | W99.2-C3 |
| R6a | A freed planning phase gets no such line | W99.2-C3 |
| R7 | `keel-run-phase` gate 8 says the prompt is written there | W99.2-C4 |
| R8 | `keel-close-workstream` says the same | W99.2-C4 |
| R9 | `keel-plan-workstream`'s held-phase sentence points at them | W99.2-C4 |
| R10 | The document of an epic above the phase's workstream is exempt from the verify binding | W99.2-C5 |
| R11 | Another epic's document still warns | W99.2-C5 |
| R12 | The changelog entry says what changed | W99.2-C6 |
| R13 | Pushed, and GitHub's run of the suites for the commit read and recorded | W99.2-C8 |

W99.2-C7 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W99.2-C1** - In a scratch ordered project, the need declared before the planning phase exists:
  W2 registered with no phases (`add-workstream -Express`); W3 declares `-Needs W2`; then `add-phase
  -Phase W2.0 -Kind plan`, and `add-phase` W2.1 and W2.2 while W2.0 is undelivered. After each of
  the three registrations `status` prints no `WARNING: W3 needs W2, which was revised after the need
  was declared`. Broken output: the same sequence at `b59fc7a` prints that warning after the first
  `add-phase`, since W2.0's `created` is later than the need's `at`, as S0196's evidence records for
  commit `73a6740` and two earlier planning phases. Unmeasured as a run today: the row does not
  exist, and that `add-phase -Kind plan` is accepted on a workstream registered `-Express` is read
  from the orchestrator's route for `next: plan W5`, not run. (S0196, from D6)
- **W99.2-C2** - Continuing C1: W2.0 recorded `delivered`, then `add-phase W2.3`: the warning
  prints. And a workstream W4 with no planning phase, needed by W5, gaining a phase after the need:
  the warning prints, as at `b59fc7a`. Broken instrument: an exemption that drops the `created`
  comparison altogether passes C1 and fails both halves here. (S0196, from D6)
- **W99.2-C3** - In a scratch project, W6.1 needs W7.1 (a phase) and has no prompt: recording W7.1's
  `record` gate prints a line naming W6.1 and `revise-phase -Phase W6.1 -PromptPath`. W8.1 needs
  workstream W9 and has no prompt: `close -Ws W9` prints the same for W8.1. A waiting phase that has
  a prompt, one with a second need still unmet, and a planning phase W11.0 (kind `plan`) whose
  workstream W11 needs W9, get no line, the last being the shape of W95 waiting on W94 in this
  project. Broken output, read from the code:
  the `close` arm prints only `<ws> closed. Run keel-close-workstream to route its friction.` and
  the record gate prints no line naming another phase. Unmeasured as a run today. (S0192, from D7)
- **W99.2-C4** - Each of the three skills carries the step at the place named: `keel-run-phase`
  under "Write the next phase's prompt", `keel-close-workstream` at its close step, and
  `keel-plan-workstream` in the sentence that today ends "that phase's prompt is written after the
  needed work delivers, against what it actually produced." Read by the verifier for the obligation
  itself: who writes the prompt, when, from which template, registered how. Broken instrument: a
  keyword search for `prompt` matches line 190 of `keel-close-workstream` today, a line about
  `-Apply`, so the check reads the passage, not the word. (S0192, from D7)
- **W99.2-C5** - In a scratch project with epic E1 holding workstream W10, and epic E2 elsewhere:
  after W10.1's verify PASS, an appended line in `plan/epics/E1_<name>.md` is not named by the
  binding at the `record` gate, while an appended line in `plan/epics/E2_<name>.md` is. Broken
  output, measured in this repo: W93.0's record gate on 2026-12-02 recorded `bindingCheck` count 1,
  moved `(project):plan/epics/E3_one-public-repo.md (new since PASS)` (`progress/closed/W93.json`).
  (S0197, from D8)
- **W99.2-C6** - Closed-world over the prose the phase ships: its `CHANGELOG.md` lines under the
  0.99.0 entry, the three skill passages, and the wrapper lines it adds or changes (`git diff -U0`):
  each sentence asserting shipped behaviour is true of the shipped code. Broken instrument: a list
  built from memory misses a changed line. Unmeasured today: the prose does not exist.
- **W99.2-C7** - Bounds the phase: the ordered-plan and shared-progress suites exit 0 with 0
  failures and case counts at least their counts at W99.2's grounding; `check-suite-docs.ps1
  -CommitGate` with the phase's files staged exits 0, with no manifest staged (the release's bump is
  already in, D9); `gen-suite-docs.ps1` reports no drift. Unmeasured today: the change does not
  exist, and the case counts are taken at W99.2's grounding. Broken instrument: comparing two runs of
  the patched tree, which a deleted case lowers equally, so the counts are compared with grounding's.
- **W99.2-C8** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success`. Control: as W99.1-C9.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** medium. `Get-NeedState` is read by `status`, `tree` and the order walk; an exemption read
too wide hides a real revision.
**Out of scope for this phase:** the binding exemptions in a declared repo's tree (section 2); a
held phase's prompt written by the wrapper itself, which writes no prose (D7).

### Phase W99.3 - a project's end, and the patches a shared project commits

**S0194:** a new verb, `conclude-project -Detail "<why>"`, records that a project is over: the
project's `status` becomes `concluded`, with the reason and the time beside it, in `state.json` for
a project kept on this machine and in `progress/project.json` for one that shares its progress.
`conclude-project -Reopen -Detail "<why>"` sets it back to `active`. While a project is concluded,
`status` opens with a `CONCLUDED <date>: <reason>` line, names no next item and prints no `OVERDUE:`
or `CHASE:` line; `list` marks it `concluded`. No other verb is refused (D10). **S0199:**
`share-progress` writes the rule `progress/**/*.patch -text` into the project's `.gitattributes`,
creating the file or adding the line, among the changes it already leaves for review; and `status`,
in a project that shares its progress, warns when `git check-attr text` for a patch path under
`progress/phases/` does not read `unset`, naming the line to add (D11). Rows in
`scripts/test-shared-progress.ps1` and `scripts/test-ordered-plan.ps1`.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | A verb records a project as concluded, with a reason, in either kind of state | W99.3-C1 |
| R2 | The same verb reopens it | W99.3-C1 |
| R3 | `status` in a concluded project says so first, names no next item, prints no `OVERDUE:` or `CHASE:` | W99.3-C2 |
| R4 | `list` marks a concluded project | W99.3-C2 |
| R5 | `share-progress` writes the patch rule into `.gitattributes` | W99.3-C3 |
| R6 | `status` warns in a shared project whose progress patches git would treat as text | W99.3-C4 |
| R7 | The wrapper's help and the changelog entry name the verb and the rule | W99.3-C5 |
| R8 | Pushed, and GitHub's run of the suites for the commit read and recorded | W99.3-C7 |

W99.3-C6 bounds the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W99.3-C1** - In a scratch project kept on this machine and a scratch project sharing its
  progress: `conclude-project -Detail <text>` exits 0 and the project's `status` reads `concluded`,
  with the reason and a time, in `state.json` and in `progress/project.json` respectively; `-Reopen
  -Detail <text>` sets `active`; `conclude-project` with no `-Detail` exits 95 and writes nothing.
  Broken output, measured at W99.0 by a loop over `~/.keel/projects/*/state.json`: all 10 read
  `status` `active`, and the wrapper's verb arms hold no verb that changes it (section 1). (S0194,
  from D10)
- **W99.3-C2** - In the concluded scratch project, holding a pending phase with a past due date and
  a waiting phase whose review date has passed: `status` prints `CONCLUDED` on its first line after
  the header, no `next:` naming an item, no `OVERDUE:` and no `CHASE:`; after `-Reopen` all three
  print again. `list` prints `concluded` on that project's row and not on an active one. Broken
  instrument: a status that prints nothing at all for the project passes the absence half, so the
  `CONCLUDED` line and the reopen half are required. Unmeasured today. (S0194, from D10)
- **W99.3-C3** - In a scratch repo with no `.gitattributes`, `share-progress` leaves a
  `.gitattributes` holding `progress/**/*.patch -text`, and in one that already holds `* text=auto`,
  it adds the line and keeps the other; after committing a CRLF patch under
  `progress/phases/<id>/artifacts/`, the stored blob holds the same count of CR LF pairs as the file.
  Broken output, measured at W99.0 in a scratch repo on this machine (`core.autocrlf` true from the
  system config, unset globally): a committed patch with 3 CR LF pairs in the file stored 0 with no
  `.gitattributes` and 0 under `* text=auto`, and 3 with `progress/** -text` added. (S0199, from
  D11)
- **W99.3-C4** - In a scratch shared project with no `.gitattributes`, and in one whose
  `.gitattributes` holds `* text=auto` only, `status` prints a `WARNING:` naming the patch rule; with
  the rule present it prints none. In this repo, where
  `*.patch -text` already covers the path, it prints none. Broken instrument: a warning keyed on the
  file's text rather than on `git check-attr` misses this repo's `*.patch -text`, so the third case
  is required; and a warning keyed on empty output never fires, so the no-rule case is required too.
  Measured at W99.0: `git check-attr text` printed `text: auto` under `* text=auto`, `text: unset`
  under the `-text` rule, and `text: unspecified` with no `.gitattributes`. (S0199, from D11)
- **W99.3-C5** - Closed-world over the prose the phase ships: the wrapper's verb list and help for
  `conclude-project`, its comments, the `list` comment that today says the field "is written once",
  and the phase's `CHANGELOG.md` lines (`git diff -U0`): each sentence asserting shipped behaviour is
  true of the shipped code. Broken instrument: a list built from memory misses a changed line.
  Unmeasured today: the prose does not exist.
- **W99.3-C6** - Bounds the phase: the shared-progress and ordered-plan suites exit 0 with 0
  failures and case counts at least their counts at W99.3's grounding; `check-suite-docs.ps1
  -CommitGate` with the phase's files staged exits 0; `gen-suite-docs.ps1` reports no drift (the
  inventory lists the new verb if it lists verbs). Unmeasured today: the change does not exist, and
  the case counts are taken at W99.3's grounding. Broken instrument: comparing two runs of the patched
  tree, which a deleted case lowers equally, so the counts are compared with grounding's.
- **W99.3-C7** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success`. Control: as W99.1-C9.

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit.
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** medium. An older keel that rewrites `progress/project.json` keeps only `title`, `created`
and `status` (its form), so `concluded` survives and `statusReason` and `statusSetAt` are dropped,
with no warning: the dropped-field warning reads only `order`, `needs`, `kind` and `revisions` under
`progress/nodes`, `progress/phases` and `progress/goals` (`Get-OrderDropLines`). Accepted: the
state `concluded` survives, and the reason and time are informative (section 2).
**Out of scope for this phase:** refusing writes in a concluded project (D10); rewriting
`.gitattributes` in a project already sharing its progress, which `status` reports instead (D11).

### Phase W99.4 - worktrees, stamps and the session hook; the release

Three repairs in how keel meets the machine it runs on, then the release that ships W99. **S0193:**
`Resolve-Project` in the wrapper and its twin in `keel-index.ps1` recognise a linked git worktree,
whose `.git` is a file naming `<common git dir>/worktrees/<name>`, without running git; there the
project's name is the main checkout's folder name, the root stays the worktree (so a relative repo
path in `keel.json` resolves from the copy being edited), and `resolve` and `status` say it is a
linked worktree of that checkout. `keel-index.ps1 -Write` keeps an entry's recorded date when its
hash equals the hash the existing index records for it (D13). **S0183:** `Now` writes every new
stamp kept on this machine with its local UTC offset (D2), and every stamp written into a committed
file, a shared project's progress files and every handoff, in UTC with a `Z` (D14); stored stamps
stay as written; every reader takes all three forms, and the two that compare stamps as text
(`Write-HandoffLine`'s `-ge` on the state revision, and `clear-waiting`'s choice of the latest gate)
compare them as instants; the displays (`status`, `tree` and the rest that print a stamp) show local
time; the one test that parses the bare form is fixed; an issue body's `Filed` line and a sighting
comment's `Seen` line publish the time in UTC with a `Z` (D2). **S0178:** `status` gains
`-Actionable`, which prints only the lines its print sites mark as something to act on (each with
its continuation lines), and nothing on a clean project; `scripts/keel-session-start.ps1` runs it
and forwards every line it prints, in place of its token list (D12). Then `keel-project` is bumped
(its first change since `v0.98.0`), the 0.99.0 `CHANGELOG.md` entry is completed, and the release is
cut with `scripts/keel-release.ps1` once GitHub's run of the suites for the pushed commit has
succeeded (D9). Rows in `scripts/test-shared-progress.ps1`, `scripts/test-ordered-plan.ps1` and
`scripts/test-signal-judgement.ps1`.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | From a linked worktree the wrapper resolves the main checkout's project, root at the worktree | W99.4-C1, W99.4-C2 |
| R2 | `resolve` and `status` say the folder is a linked worktree of the main checkout | W99.4-C1 |
| R3 | A relative repo path resolves from the worktree | W99.4-C2 |
| R4 | An ordinary checkout, and a submodule, resolve as today | W99.4-C3 |
| R5 | The index generator takes the same name from a worktree | W99.4-C4 |
| R6 | An unchanged document keeps its recorded date in a rebuild | W99.4-C4 |
| R7 | Every new stamp kept on this machine carries its local offset | W99.4-C5 |
| R8 | Every new stamp written into a committed file is in UTC with a `Z` | W99.4-C5 |
| R9 | Stored stamps are left as written, and every form is read | W99.4-C5, W99.4-C7 |
| R10 | The two text comparisons of stamps compare instants | W99.4-C14 |
| R11 | The displays show stamps in local time | W99.4-C15 |
| R12 | The two published times are in UTC | W99.4-C6 |
| R13 | `status -Actionable` prints only marked lines, and nothing on a clean project | W99.4-C8 |
| R14 | Every finding the hook forwards today, the eight actionable forms it drops, and the lines W99.3 and W99.4 add are marked | W99.4-C9 |
| R15 | The hook forwards what `-Actionable` prints and holds no token list | W99.4-C8 |
| R16 | `keel-project` bumped; the changelog entry and inventories complete | W99.4-C11 |
| R16a | The prose the phase ships (the whole 0.99.0 entry, help and comments) is true of the code | W99.4-C10 |
| R17 | Pushed, and GitHub's run of the suites for the commit read and recorded | W99.4-C12 |
| R18 | The release cut: `release` and the tag `v0.99.0` at the pushed commit | W99.4-C13 |

W99.4-C7 and W99.4-C11 also bound the phase.

**Actor:** agent

**Checks - each must be able to fail:**

- **W99.4-C1** - In a scratch git repo holding a machine-local scratch project, and a linked
  worktree of it made with `git worktree add`: from the worktree, `resolve` prints the main
  checkout's project name and a line saying the folder is a linked worktree of the main checkout;
  `status` exits 0, reads the same state as from the main checkout, and says the same. Broken
  output, measured at W99.0 in a worktree of this repo: `resolve` printed `project 'wt-probe'` and
  `status`'s header read `wt-probe - keel - the tooling itself`; in a machine-local project `status`
  exits 91 (S0193's instance of 2026-11-21). (S0193, from D13)
- **W99.4-C2** - The same with a scratch project that shares its progress: from its worktree, a
  `note-friction` write lands under the worktree's `progress/` (`git -C <worktree> status --short`
  lists the new file) and not the main checkout's (`git -C <main> status --short` prints nothing
  new), and the worktree's `status` header names the main checkout's project. `repos` from the
  worktree resolves the project's `.` repo to the worktree's folder. Broken instrument: a repair
  that resolves the worktree to the main checkout's root passes the name half and fails both other
  halves. Unmeasured today. (S0193, from D13)
- **W99.4-C3** - An ordinary checkout resolves as at `b59fc7a` (`resolve` output equal); a folder
  whose `.git` file names `../.git/modules/<x>`, as a submodule's does, is not taken for a worktree.
  And no `git` process is started by `resolve` in an ordinary checkout: the wrapper's
  `Resolve-Project` holds no call to `git` (read). Broken instrument: a detection that treats every
  `.git` file as a worktree takes the submodule. Unmeasured today. (from D13)
- **W99.4-C4** - From a fresh linked worktree of this repo at the phase's commit, `keel-index.ps1
  -Write` leaves `reference/INDEX.md` byte-identical to the main checkout's (`cmp` exits 0): same
  title, same dates. Broken output, read from the code at `b59fc7a`: `keel-index.ps1` takes the slug
  from the folder's name and dates each entry by `LastWriteTime`, which a fresh worktree sets to the
  checkout time; measured 2026-11-21 in the old records folder (the title became the worktree's name
  and every date moved), not re-run here. (S0193, from D13)
- **W99.4-C5** - In a scratch machine-local project, a new gate entry, a new signal's `created`
  and a need's `at` each match `^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}$`;
  in a scratch shared project, a new gate entry file under `progress/`, and in either project a
  handoff's `Written:` and `State revision:` lines, each match
  `^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$`; a state file holding bare stamps,
  read and written back by a verb, keeps them bare, and a committed progress file holding a
  `-05:00` stamp, rewritten by a verb that changes another field, keeps that stamp as written.
  Broken output, measured at W99.0: `Now` is `(Get-Date).ToString('yyyy-MM-ddTHH:mm:ss')`, so every
  machine-local stamp reads bare; `Add-SpOffset` adds the local offset on the way into `progress/`,
  so 63 of 189 tracked progress and handoff files carry `-05:00`-form stamps. (S0183, from D2, D14)
- **W99.4-C6** - `signals-push` preview of a scratch signal created with an offset stamp, of one
  with a bare stamp, and of a sighting: each `| Filed |` and `| Seen |` line holds a stamp ending `Z`,
  and no line of either body matches `[+-][0-9]{2}:[0-9]{2}`. Broken instrument: a search for
  `-05:00` alone misses a `+` offset and any other zone, so the pattern is general. Measured at
  W99.0: the two lines print `$($Sig.created)` and the sighting's `at` as stored. (S0183, from D2)
- **W99.4-C7** - Bounds the phase: every suite exits 0 with 0 failures and its case count at least
  its count at W99.4's grounding, NEEDS-export in `test-shared-progress.ps1` among the passes. Broken
  output, from W99.0's investigation: with an offset `at`, NEEDS-export's `ParseExact` throws
  `FormatException`, so a phase that changes `Now` and not the test fails here. (from D2)
- **W99.4-C8** - In `test-ordered-plan.ps1`, rows running `status -Actionable` beside the real hook:
  a clean ordered project prints nothing; a project whose next phase's scope holds `WARNING` prints
  no `next:` line; a project with a stale handoff prints the `STALE` line; the hook forwards exactly
  the lines `-Actionable` printed; `keel-session-start.ps1` holds no `-cmatch` over status lines.
  Broken output, measured at W99.0: the hook's pattern matched a `next:` line whose scope held
  `WARNING` and did not match the `STALE` line. (S0178, from D12)
- **W99.4-C9** - Closed-world over a named list: every form W99.0's census found the hook passing
  (each `WARNING:`, `STOP:`, `OVERDUE:`, `CHASE:`, `COULD NOT REACH`, `is NOT on the remote`, `have
  NOT reached` and `open signal` form), the eight it drops that report something to act on (listed in
  section 1), and the three lines this workstream adds to `status` (W99.3's `CONCLUDED` line and its
  patch-rule `WARNING:`, and W99.4's linked-worktree line) are each marked at their print site, and a
  reader finds no unmarked site among them. A form a reader finds outside that list is noted and
  answered in the delivery record. Broken instrument: a list built from the hook's pattern misses the
  eight dropped forms and the linked-worktree line. Unmeasured today: no site is marked. (S0178,
  from D12)
- **W99.4-C10** - Closed-world over the prose the phase ships: the 0.99.0 `CHANGELOG.md` entry as a
  whole, the wrapper's help for `-Actionable` and its comments, the hook's comments and the
  `keel-index.ps1` comments the phase adds or changes (`git diff -U0`): each sentence asserting
  shipped behaviour is true of the shipped code. Broken instrument: a list built from memory misses a
  changed line. Unmeasured today: the prose does not exist.
- **W99.4-C11** - Bounds the phase: `keel-project` is 0.4.10 in its `plugin.json` and in
  `.claude-plugin/marketplace.json`; `keel-workflow` stays 0.91.0 and the marketplace 0.99.0;
  `gen-suite-docs.ps1` reports no drift; `check-suite-docs.ps1 -CommitGate` with the phase's files
  staged exits 0. Unmeasured today: the bump does not exist until W99.4. Broken instrument: a
  generator run with `-Write` rewrites the inventories instead of reporting drift, so it is run
  without. (from D9)
- **W99.4-C12** - `post-enact`, because nothing reaches GitHub before the push: `git ls-remote origin
  refs/heads/main` equals the pushed commit, and GitHub's run of `suites.yml` for it concludes
  `success`. Control: as W99.1-C9.
- **W99.4-C13** - `post-enact`, because the release is the phase's last act: `git ls-remote origin
  refs/heads/main refs/heads/release refs/tags/v0.99.0` prints one sha three times. Control, run at
  W99.0: `git ls-remote origin refs/tags/v0.98.0 refs/heads/release` printed `79f8f24...` for both,
  so the instrument reads a tag and the branch; a tag not yet pushed prints no line. (from D9)
- **W99.4-C14** - A handoff written at state revision `2026-12-04T17:00:00Z` reads current against
  a live revision `2026-12-04T12:00:00-05:00` (the same instant) and `STALE` against
  `2026-12-04T12:00:01-05:00`; and `clear-waiting` picks, of two gate entries stamped
  `2026-11-01T01:45:00-04:00` and `2026-11-01T01:15:00-05:00` (across the change back from daylight
  saving, the second the later instant by 30 minutes, though its text sorts first), the second as the latest. Broken output, from W99.0's
  investigation (advisor 1's probe under Windows PowerShell 5.1): `'2026-12-04T11:00:00-05:00' -gt
  '2026-12-04T09:00:00-08:00'` printed True as text and False as instants, so a text comparison
  misorders stamps whose offsets differ. (S0183, from D2)
- **W99.4-C15** - `status` and `tree` in a scratch shared project whose progress holds a stamp
  `2026-12-04T17:05:20Z` print it as the local time of this machine (for `-05:00`,
  `2026-12-04T12:05:20` or the display's local form), not with a `Z`. Broken instrument: a display
  that prints the stored text passes a check that reads only that a time is printed, so the value is
  compared. Unmeasured today. (S0183, from D14)

**Repos:** keel
**Due:** -
**Enact:** commit and push `main`; read GitHub's run of `suites.yml` for the commit; preview the
release and, on the operator's word, cut it.
  **Reversible:** none (the release reaches every installed copy that updates) · **Observable:** yes
**Waiting risk:** GitHub's run takes about an hour; the release waits for it.
**Risk:** medium. `Resolve-Project` runs on every command, so a detection error reaches every verb;
the stamp change reaches every file keel writes.
**Out of scope for this phase:** rewriting stored stamps (D2, D14); the hook's `core.hooksPath`
self-heal, which W98 kept (W98's D4); git worktrees of a bare repo.

#### Delivery record - W99.0 (planning, delivered 2026-12-04)

Everything above this heading is the plan as written. W99.0 planned this workstream: the spec, the
four rows (W99.1-W99.4) registered at its enact and pushed as `9b8b411`, and W99.1's prompt. Plan
review returned 18 findings, one escalated to the operator (D14); verify round 1 failed on two
check-form defects, repaired; round 2 INCONCLUSIVE, C8's post-enact half by declaration, answered
PASS in the record. Full record: `progress/phases/W99.0/artifacts/delivery-record.md`.

#### Delivery record - W99.1 (delivered 2026-12-04)

`resolve-signal -CloseIssue` exits 99 on a failed comment or close (D3); a re-file carries the old
signal's last judgement to a new signal holding none, marked `carriedFrom` (D4); the 0.99.0
changelog entry carries both known-limit corrections (D5); `keel-workflow` 0.91.0, marketplace 0.99.0
(D9). Pushed as `40a6007`; GitHub's run of the suites `47416811129` concluded success. Plan review
returned 3 findings; verify round 1 failed C7 on one comment, repaired; round 2 INCONCLUSIVE, C9 by
declaration, answered PASS in the record. Two dated SUPERSEDED lines above, under C1 and C3, because
REFILE row RF5 already reached a refused comment. Full record:
`progress/phases/W99.1/artifacts/delivery-record.md`.

#### Delivery record - W99.2 (delivered 2026-12-04)

A needed workstream's planning phase, and the phases created inside its window, no longer count as
revising it (D6); `record-verdict -Gate record` and `close` name each phase they free that has no
prompt and is not a planning phase, and three skills say the delivering session writes that prompt
(D7); the documents of the epics above a phase's workstream are exempt from the verify binding (D8).
Suites 124 -> 134 and 196 -> 201 cases. Pushed as `6080360`; GitHub's run of the suites
`47449126201` concluded success. Plan review returned 6 findings, resolved in the plan (D7 read as
the spec's R6a and C3 read it, which covers a workstream's own need; the window gained an opening
bound); verify round 1 INCONCLUSIVE with one changelog sentence overclaiming test coverage,
repaired; round 2 INCONCLUSIVE, C8 by declaration, answered PASS in the record. Full record:
`progress/phases/W99.2/artifacts/delivery-record.md`.

#### Delivery record - W99.3 (delivered 2026-12-06)

`conclude-project -Detail` records a project as concluded with a reason and a time, per machine or
in `progress/project.json`, and `-Reopen` sets it active; while concluded, `status` opens with a
`CONCLUDED` line, names no next item and prints no `OVERDUE:` or `CHASE:`, and `list` marks the row
(D10). `share-progress` writes `progress/**/*.patch -text` into `.gitattributes`, and `status` in a
shared project warns when `git check-attr` does not read `unset` (D11). Suites 201 -> 220 and
134 -> 138 cases. Pushed as `7e8a58d`; GitHub's run of the suites `47667681215` concluded success.
Plan review returned 6 findings, resolved in the plan; verify round 1 INCONCLUSIVE, C7 by
declaration, answered PASS in the record. Two test fixes folded in: a PATCH fixture commits a removed
`.gitattributes`, and `PLANNED-c2-control-base` reports not run against a baseline that already
holds the planning window. Full record: `progress/phases/W99.3/artifacts/delivery-record.md`.

#### Delivery record - W99.4 (delivered 2026-12-06)

A linked worktree resolves as its main checkout's project, read from the `.git` file with no git
process, its root kept at the worktree, and `resolve` and `status` say so; `keel-index.ps1` takes
the same name and keeps an unchanged entry's recorded date (keel-project 0.4.10) (D13). `Now`
writes the local offset; a stamp written into a committed file, an export's included, is in UTC
with a `Z`; stored stamps are kept as written, compared as instants and shown in local time (D2,
D14). `status -Actionable` prints only the lines marked at their print site, and the session-start
hook forwards each (D12). Suites 220 -> 244, 138 -> 145 and 358 -> 361 cases. Pushed as `411f560`;
GitHub's run `47716945365` concluded success; released as `v0.99.0`, `main`, `release` and the tag at
one sha (D9). Plan review returned 7 findings, one escalated and resolved by keeping D14; verify
round 1 FAIL on a bare stored stamp rewritten, repaired in the code; round 2 INCONCLUSIVE, C12 and
C13 by declaration, answered PASS in the record. Under PowerShell 7 a stored stamp is still
rewritten in UTC, left for triage. Full record: `progress/phases/W99.4/artifacts/delivery-record.md`.

## 6. Out of scope

- S0205 and S0206: the next triage of keel's open signals (D1, decided by the operator).
- The rest of section 2's list, each with its decision: no backfill (D4), the dispatch comparison
  (D5), refusing writes in a concluded project (D10), rewriting an existing shared project's
  `.gitattributes` (D11), rewriting stored stamps (D2), the declared-repo half of S0197 and the
  binding warnings no signal reported (D8). Proposed by the planning session except where marked.

## 7. Open questions

None at planning time.

## 8. Process lessons

- **A claim inside an option put to the operator is measured over every place the option reaches,
  not only the one that prompted the question.** W99.0's investigate question offered option A as
  keeping the time zone on this machine. That was true of the issue bodies it was measured on, and
  false of the public repo's committed progress and handoff files, 63 of 189 of which already held
  the offset; plan review found it, and D14 was a second question put to the operator. (W99.0
  friction 2.)
- **Take a phase's baseline suite counts at ground, before the plan names them.** W99.2's and
  W99.3's plans each quoted baseline figures not yet taken, and a plan-review round flagged it each
  time. (W99.2 friction 1; W99.3 friction 1.)

## 9. Was it worth it

*Judged 2026-12-06 at close-out.* **Standard used:** rung 2, the charter's *What "done" means* with
the goals W99 claims, G3 (the system improves from friction that actually happened) and G7 (several
people can work on one keel project without losing or overwriting each other's work); rung 1 is
unavailable because the charter has no *Why this is worth doing* section, and this broader standard
is the weaker test.

**Did it achieve what it was for? Yes.** The twelve defects the triage confirmed were filed from
friction in real sessions, and each is answered: ten by a change to the wrapper, the index or the
session-start hook, and two (S0198, S0201) by corrected known limits in the changelog, as D5
decided. Re-taken at close-out: `gh run list --workflow suites.yml` shows a successful run for each
of the four phase pushes (47416811129, 47449126201, 47667681215, 47716945365), and `git ls-remote`
shows `release` and `v0.99.0` at `411f560`, so the fixes have reached installed copies that update.
For G7, a worktree now resolves as its main checkout's project and committed stamps are in UTC, which
is what a second machine (W94) needs. The twelve signals are still open in the queue, and the work
found two more defects (S0207, a verify report can commit a user path; S0208, PowerShell 7 rewrites
stored stamps), filed at this close.

**Is the order still right?** Yes: W94 (keel from a second machine) next, then W95 and W100, as
placed; the header's *Related* line names W94 as where the worktree and stamp fixes matter most, and
they have shipped before it. What changed: S0205 to S0208 are four repo or wrapper defects with no workstream, and the
twelve W99 signals (and W98's nine) need resolving with their issues closed, an outward act for the
operator to approve. Neither displaces W94. Nothing is proposed for dropping. G1 and G6 are still
claimed by no workstream.
