# W99.0 - investigation

Taken 2026-12-04 at `b59fc7a`. Settles what grounding left unread (its `Not read:` list) and what the
spec's design rests on. Two advisors were dispatched, each bracketed by `dispatch-open` and
`dispatch-close`; both closes printed nothing. Their full lists stay on this machine:
`~/.keel/projects/keel/phases/W99.0/scratch/advisor1-stamp-readers.md` and
`~/.keel/projects/keel/phases/W99.0/scratch/advisor2-status-lines.md`. Every advisor figure below
that the plan acts on was re-taken by this session, as each item says.

## 1. The status lines and the session-start hook (S0178)

Advisor 2 enumerated the line forms from the `status` arm's own `Say` and `Write-Output` calls and
the helpers it calls: 73 forms, 72 printed under `-Brief` (the `goals:` count line is the one inside
`if (-not $Brief)`, line 6262, re-read). The hook's pattern passes 30 and drops 43. Dropped forms
that report something to act on: `git NOT FOUND on PATH` (4389), `Outward acts are blocked` (4432),
`the remote 'origin' holds <sha> ... not in this clone` (4486), `<id> waits on <id>, which names no
phase or workstream` (6528), `brief: <path> (MISSING ...)` (6399), the handoff `STALE` line (4594,
4641), `next: none named - ... after a merge` (6363) and `N item(s) received and not yet answered`
(5471). Forms carrying free text from the plan (a scope, a title, a waitingOn, a name, a path): 16
of the dropped forms, which a token inside that text gets forwarded.

Re-taken: `printf` of three lines, `next: W5.1 (fix the WARNING text)`, `STALE - written at state
revision x` and `W95 waits on W94 (x)`, piped to `grep -cE` with the hook's pattern: `1`, the `next:`
line. Positive control: the same pattern matched the live `WARNING: 1 progress file(s) ...` line of
today's `status -Brief` (grounding).

What it means for the plan: an unanchored token list both drops findings and forwards free text. The
repair proposed (D12) moves the choice of what is actionable into the wrapper, at each print site.

## 2. Stamp readers (S0183)

Advisor 1, over the wrapper, `keel-index.ps1`, `scripts/` and plugin markdown: `Now` has 56 call
sites, not 53 (`grep -o '(Now)' | wc -l` prints 53; three bare `= Now` assignments at 3234, 3749 and
8009 are missed by it; re-taken: `grep -n -E '\(Now\)|= Now$' <wrapper> | wc -l` prints 56). One site
breaks on an offset stamp: `scripts/test-shared-progress.ps1` line 2456 (case NEEDS-export)
`[datetime]::ParseExact($neAt, 'yyyy-MM-ddTHH:mm:ss', ...)` on a need's `at`, written by `$rnAt =
Now` (re-read with `sed -n 2456p`). The handoff `STALE` comparison (`$hoStamp -ne $hoLive`, 4593)
breaks only where pwsh 7 and Windows PowerShell 5.1 mix; the wrapper is documented as 5.1 (line 5).
`Get-SpInstant` and `Get-SpTicks` read both forms (its probe: `[DateTimeOffset]::TryParse` returned
True for the offset form; `ParseExact` with the bare format threw `FormatException`). 19 sites print
differently. **Two of those go outward**: the issue body's `| Filed | $($Sig.created) |` (5291) and
the sighting comment's `| Seen | ... |` (5327), re-read with `sed -n`. With an offset on every stamp,
each published report and sighting would carry the filer's UTC offset, which narrows where the
filer is. That is put to the operator (section 7).

Positive control for "no plugin markdown states a stamp's form": the advisor's `grep -rnE
"yyyy-MM-ddT|HH:mm:ss|..." plugins --include=*.md` exited 1, and the same instrument over
`--include=*.ps1` found the wrapper's format strings at 292, 762, 764, 766 and 4279.

## 3. Linked worktrees (S0193)

Probe, this session: `git worktree add --detach <scratch>/wt-probe HEAD` (exit 0), then from it the
wrapper's `resolve` printed `project 'wt-probe' at '<scratch>\wt-probe'` and `status` exited 0 with
the header `wt-probe - keel - the tooling itself`: this project's state is in `progress/` inside the
copy, so it reads, under the wrong name. `git rev-parse --git-dir` printed
`.../keel/.git/worktrees/wt-probe` and `--git-common-dir` printed `.../keel/.git`; in the main
checkout both print `.git`. The worktree was removed (`git worktree remove`, exit 0; `git worktree
list` shows the main checkout only). In a project kept on this machine, `status` exits 91 from a
worktree (S0193's instance of 2026-11-21, not re-run: no such project has a worktree). Names: every
`keel.json` on this machine that exists (5 of the 10 machine-local projects; the other 5 have moved
or gone) holds `name` equal to its folder's name, read with a Python loop over each state's `root`.

`keel-index.ps1`'s check compares only the inputs hash (`rel:hash` per document, `Get-InputsHash`),
not the title or the dates, so the check passes in a worktree; a `-Write` there retitles the index
and moves every date to the checkout time.

Design consequence (D13): detect a linked worktree without spawning git (its `.git` is a file whose
`gitdir:` names `<common>/worktrees/<name>`), take the slug from the main checkout's folder name, keep
the root at the worktree, and say so in `resolve` and `status`.

## 4. Committed patches and line endings (S0199)

Scratch repo on this machine, `git config core.autocrlf`: `true` from `--system`, unset in
`--global`. A file `progress/phases/W1.1/artifacts/changes-x.patch` with 3 CR LF pairs (counted with
`xxd -p | tr -d '\n' | grep -o 0d0a | wc -l`):

| `.gitattributes` | stored blob CR LF pairs | `git check-attr text` |
|---|---|---|
| none | 0 | `-a` printed nothing; `git check-attr text` prints `text: unspecified` (plan review round 1, scratch repo) |
| `* text=auto` | 0 | `text: auto` |
| `* text=auto` and `progress/** -text` | 3 | `text: unset` |

So the signal's premise is wider than filed: on a machine where Git for Windows sets `core.autocrlf`,
no `.gitattributes` at all is enough to strip the carriage returns. Not a refutation: the filed defect
stands and is larger. `init-project` cannot start a shared project (no `progress` in its arm), so
`share-progress` is the one place a rule can be written; a project made shared any other way is
reached by a `status` warning keyed on `git check-attr` reading `unset`.

## 5. A project's status field (S0194)

Advisor 2: machine-local, `state.json`'s `status`, written once by `init-project` (5670); shared,
`progress/project.json`, read by `Read-SharedState` (1209, `Get-Prop $spPs.Obj 'status' 'active'`,
re-read), its form `title, created, status` (820). No reader acts on the value; `status -Json` dumps
it, and `test-shared-progress.ps1` line 592 checks the file's key set. Positive control for "no other
reader": the advisor's `grep -nE "\.status\b"` exited 1 while `grep -nE "\.stage\b"` found line 6044.

## 6. Held prompts, needs, the binding (S0192, S0196, S0197)

- `brief:` prints only inside `if ($briefPath)`, `$briefPath = Get-Prop $runnable[0] 'promptPath'
  ''` (6386-6399, re-read with `grep -n 'brief:'`: 6392, 6399), so a phase whose need is met and
  which has no prompt is named with no brief.
- `close` (8148-8166, read): sets the workstream `DELIVERED` and prints one line; nothing names a
  phase whose need it meets. `record-verdict -Gate record` sets `delivered` at 7792.
- The binding: every non-zero `bindingCheck` in `progress/closed/*.json` (Python walk): W93 one, the
  epic document (2026-12-02T11:47:13-05:00); W96 five (`keel.json` twice, the phase folder's
  `investigation.md`, `suites.yml`); W98 two, each naming five phase-folder verify reports. Only the
  W93 entry is S0197's; the others are noted, not taken (section 2 of the spec).
- Which suites exercise each area (`grep -o -i <word> | wc -l` per suite): `-Needs` in
  test-ordered-plan 23 and test-shared-progress 39; `REFILED` in test-signal-judgement 43;
  `CloseIssue` in test-signal-judgement 27 and test-outward-guard 7; binding words in
  test-shared-progress 14 and test-ordered-plan 8; `worktree` 0 in every suite; `NOT closed` 0 in the
  signal and outward-guard suites (so no row reaches a failed close today). Control: the same loop
  printed non-zero counts for the words above, so it reads each file.

## 7. Put to the operator

Positive control: each absence above carries its own control in its section.

Two questions were put, at the investigate gate and at the plan gate. The first was drafted into this
file before it was shown, and the text shown in the conversation was then reworded; plan review round
1 found the quotation in D1 did not match the draft. Both questions are copied below as they were
shown in the conversation, which is what the operator answered.

### Question 1, at the investigate gate

**The question as it was put, word for word:**

> ## 🔶 What time a public bug report shows
>
> **This decides whether keel's public bug reports start showing your time zone.**
>
> **What this is about:** one of the twelve defects is that keel writes times with no time zone, for example `2026-12-04T12:17:23`. Two times taken across a daylight-saving change, or on two machines, then can't be compared reliably. The fix is to write the zone on every new time, as `2026-12-04T12:17:23-05:00`. A helper checked every place that reads those times. Nothing in keel breaks except one test. But two of those places are text keel publishes. When it files a defect report as a public GitHub issue, the issue says when the report was filed, and a follow-up comment says when it was seen again. With the fix as written, both would show your UTC offset (today `-05:00`), which narrows down where you are. Today they show a local clock time with no zone.
>
> **Can it be undone?** Nothing is irreversible yet. But once a report is published with a zone in it, the zone stays visible in the issue's history even if the issue is edited.
>
> ✅ **A. Publish those two times in UTC (recommended).** Keel keeps the zone on this machine, and the two published lines convert to UTC, for example `2026-12-04T17:17:23Z`. Readers can still compare times exactly, and nothing about your zone leaves the machine.
>
> **B. Publish the time as stored, zone included.** This is the simplest option and tells a reader the most. It shows your UTC offset on every report from now on.
>
> **C. Publish the date only**, for example `2026-12-04`. This reveals the least, but a reader can no longer put two reports from the same day in order.
>
> **D. Leave this defect unfixed for now.** Times stay without a zone everywhere, and the comparison problem stays.
>
> **Why A:** the defect is about comparing times, and UTC fixes that without publishing anything new. Keel already puts a random code in place of this machine's name in public reports, for the same reason.
>
> **One thing I'm assuming rather than asking:** two newer defect reports stay out of W99. Both were filed during W98 and neither is published yet. One is that the plugins guard's write scan misses five shell commands. The other is that the commit check misreads a parameter block written on one line. Both are in the repo's scripts, the area W98 just closed, not in the state tool. They wait for the next triage. Say if you'd rather fold them into W99 as an extra phase.
>
> Reply however suits you: a letter, a caveat, or a question about any option.

**Answer, 2026-12-04, read at 12:29 -05:00:** "proceed with recommendation".

What it settles: option A, so every new stamp keel writes carries its UTC offset, and the two
published lines (an issue body's `Filed` and a sighting comment's `Seen`) show the time converted to
UTC with a `Z` (D2). And the assumption stood uncorrected: S0205 and S0206 stay out of W99 and wait
for the next triage (D1).

### Question 2, at the plan gate

Plan review round 1 escalated one finding: this repo is public (`gh repo view --json visibility`:
`PUBLIC`), and `git grep -l -E 'T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}' -- progress
plan/handoffs | wc -l` prints 63 of the 189 files `git ls-files progress plan/handoffs | wc -l`
lists (re-taken by this session; the same search over `record plan/workstreams CHANGELOG.md`: 5). So
option A's "nothing about your zone leaves the machine" held for issue bodies only.

**The question as it was put, word for word:**

> ## 🔶 Your time zone is already public in this repo
>
> **This decides whether keel stops publishing your UTC offset in the records it commits, not only in bug reports.**
>
> **What happened:** last question, I said option A meant "nothing about your zone leaves the machine." That's true for the bug reports keel files as GitHub issues. It's false for this repo. Since keel's own records moved into this public repo on 2026-12-01, keel has written times in the progress files it commits with your offset, for example `2026-12-04T12:05:20-05:00`. 63 of the 189 tracked files under `progress/` and `plan/handoffs/` carry one today, plus 5 more in records and specs. W99 didn't cause this. It's how shared progress has always written times. W99's stamp fix as planned would add the offset to one more line in each handoff, and that line already sits beside one that has it. I should have checked committed files before writing the option. I've logged that as friction.
>
> **Can it be undone?** The 63 files are already in public git history. None of the options below removes them, and I'm not proposing a history rewrite.
>
> ✅ **A. Extend your decision: from now on, committed progress files and handoffs also write times in UTC (recommended).** New writes say `2026-12-04T17:05:20Z`. Bug reports stay in UTC as decided. Keel already reads every form, so nothing breaks. This adds a contained piece of work to W99's last phase (W99.4, the same functions as the stamp fix). It protects anyone else who shares a keel project through a public repo, and stops adding to what's already out there for you. The cost is that `status` would show some times in UTC unless I also convert them back to local time for display. I'd do that conversion, inside W99.4.
>
> **B. Keep the decision as it stands, and record the gap.** Bug reports in UTC, and committed files keep their offsets as today. No extra work. Your zone stays in every new progress file.
>
> **C. Go back on the stamp fix altogether** (your earlier option D). Bug reports keep today's local clock time, with no zone. Committed files keep their offsets regardless, since that's existing behaviour.
>
> **Why A:** you chose A last time to keep your zone private. B honours that only for issues, and this repo is where the zone actually leaks. A's extra work sits inside the phase that already changes these functions.
>
> Reply however suits you: a letter, a caveat, or a question about any option.

**Answer, 2026-12-04, read at 12:50 -05:00:** "proceed with recommendation".

What it settles: option A, so from W99.4 on, every stamp keel writes into a committed file (a shared
project's progress files and a handoff) is in UTC with a `Z`, `status` and the other displays show
times in local time, and stamps already committed stay as written (D14).
