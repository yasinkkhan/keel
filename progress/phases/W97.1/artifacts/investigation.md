# W97.1 investigation - the 29 open signals re-checked

Taken 2026-12-03 at keel commit `2088336`. Grounding (`grounding.md`) holds the store, issue and order
readings this rests on.

## How each signal was re-checked (spec D3)

Every file the 29 signals' evidence cites lies under the paths of one diff: `git diff --quiet <c> HEAD
-- plugins scripts .claude/settings.json CLAUDE.md DESIGN-CHARTER.md CONTRIBUTING.md CHANGELOG.md
.gitattributes .githooks .github` exits 0 for `bf42249` (S0174 to S0187) and for `bfa5504` (S0188 to
S0202). So each measurement W93 took of a file still stands byte for byte. Measurements resting on live
state were re-run (grounding: S0178, S0183, S0194, S0196, S0197).

Positive control: the same diff over `.claude/rules/shell-and-measurement.md`, the one product file
changed since (by `a387d0d`), exits 1 for both commits, so the instrument reports a change when there
is one; a broken instrument (wrong commit or a path outside the tree) would exit 0 or 128 here too.
A second, independent instrument: nine cited lines read at HEAD with `sed -n` print what the evidence
quotes: wrapper 9865, 9878, 9888 (S0191), 292 and 637 (S0183, S0193), 3257-3259 (S0196), 2439-2451
holding no epic row (S0197, `grep -i epic` exit 1); `scripts/test-plugins-gate.ps1` 80-82, 707,
855-861 (S0175, S0186, S0187); `scripts/check-suite-docs.ps1` 1629 (S0200); `CHANGELOG.md` 121
(S0201).

## Each signal: does its premise stand at HEAD?

| Signal | Area (spec section 1) | Re-check | Premise |
|---|---|---|---|
| S0174 | rules for checks | D3 diff over `plugins` (bf42249) exit 0 | stands |
| S0175 | suites and validator | D3 diff; lines 855-861 read | stands |
| S0176 | rules for checks | D3 diff over `plugins` exit 0 | stands |
| S0177 | rules for checks | D3 diff over `plugins` exit 0 | stands |
| S0178 | wrapper and hooks | live `status -Brief` filtered by hook line 50: `next:` kept for "open signals", STALE handoff dropped | stands, seen again today |
| S0179 | rules for checks | D3 diff over `plugins` exit 0 | stands |
| S0180 | rules for checks | D3 diff over `plugins` exit 0 | stands |
| S0181 | rules for checks | D3 diff over `plugins` exit 0 | stands |
| S0182 | rules for checks | D3 diff over `plugins scripts` exit 0 | stands |
| S0183 | wrapper and hooks | line 292 read; store stamps today carry no offset, gate entry `at` does | stands |
| S0184 | plugins gate | D3 diff over `scripts DESIGN-CHARTER.md` exit 0 | stands |
| S0185 | plugins gate | D3 diff over `scripts .claude/settings.json CLAUDE.md` exit 0 | stands |
| S0186 | suites and validator | D3 diff; line 707 read | stands |
| S0187 | suites and validator | D3 diff; lines 80-82 read | stands |
| S0188 | suites and validator | D3 diff over `scripts` (bfa5504) exit 0 | stands |
| S0189 | suites and validator | D3 diff over `scripts .github` exit 0 | stands |
| S0190 | process and docs | D3 diff over `plugins` exit 0 | stands |
| S0191 | wrapper and hooks | D3 diff; lines 9865, 9878, 9888 read | stands |
| S0192 | wrapper and hooks | D3 diff over `plugins` exit 0 | stands |
| S0193 | wrapper and hooks | D3 diff; line 637 read | stands |
| S0194 | wrapper and hooks | live grep exit 1; 10 `state.json` files read `active`, and this project's `state.json.shared-2026-12-01` too (corrected after verify round 1, which found "10 of 11" wrong) | stands |
| S0195 | process and docs | D3 diff over `scripts CONTRIBUTING.md .githooks` exit 0 | stands |
| S0196 | wrapper and hooks | D3 diff; lines 3257-3259 read; `73a6740` message re-read | stands |
| S0197 | wrapper and hooks | D3 diff; lines 2439-2451 hold no epic row; instance now in `progress/closed/W93.json` line 230 | stands; its evidence path moved |
| S0198 | wrapper and hooks | D3 diff over `CHANGELOG.md` exit 0 | stands |
| S0199 | wrapper and hooks | D3 diff over `plugins .gitattributes` exit 0 | stands |
| S0200 | suites and validator | D3 diff; line 1629 read | stands |
| S0201 | process and docs | D3 diff; `CHANGELOG.md` 121 read | stands |
| S0202 | process and docs | D3 diff over `plugins` exit 0; 1264 and 4028 rest on unchanged files | stands |

No premise is refuted. One evidence path moved (S0197), with its instance intact.

## The new signal (spec D9), drafted for the public repo

The defect: `resolve-signal -As REFILED` copies no judgement to the new record, and the due and
unscheduled counts read only open signals, so the 18 earlier return dates no longer bring anything
back. Measured: the `resolve-signal` arm (wrapper lines 9510-9892) holds 0 occurrences of
`judgement|reviewOn` (`grep -o -i -E`), lines 9118-9509 hold 41; lines 9355-9356 compute the counts
over `$open`; `signals -Cluster` prints "0 deprioritised signal(s) DUE for review; 0 unscheduled (no
return date)." Area: the wrapper. The draft text and its `Proposed lines:` list go into the triage
document; it is filed locally at the implement step.

## Grouping found while re-checking (for the operator's choice)

- Three of the six suite signals (S0175, S0186, S0187) sit in `scripts/test-plugins-gate.ps1`, the
  plugins gate's own suite, so the gate pair (S0184, S0185) and the suite pair are one file family.
- S0195 is a change to `scripts/check-suite-docs.ps1` section 7 (the validator) and `CONTRIBUTING.md`.
- S0201 is one sentence in `CHANGELOG.md` about the wrapper's lock.
- S0174, S0176, S0177, S0179, S0180, S0181, S0182 and S0190 each ask for more text in a skill or a
  brief; S0202 asks for the skills to be weighed against their readers and trimmed (orchestrator
  1264 lines, all ten SKILL.md 4028).

## Questions put to the operator (spec D8)

Put in one question at 2026-12-03 about 12:10 -05:00: no premise refuted; the five areas regrouped into three, each signal listed in plain words with
its earlier return date; options A (three workstreams: scripts, then the state tool, then W94 and W95,
then skill text; all 30 confirmed and the 18 earlier dates replaced), B (state tool after the trial),
C (skill text set aside again with a date), D (the five original areas); closing any single signal
offered.

### The question as it was put (copied word for word from the conversation)

> I've re-checked all 29 open defect reports. Before I write the triage document I need one decision from you.
>
> ## Which fix work to queue, and in what order
>
> **This decides which of keel's 30 known defects get a queued piece of fix work now, and where that work sits relative to the second-machine trial.**
>
> **Recap.** Keel files a report whenever it finds a defect in itself, and each report is published as an issue on the public keel repo. All 29 open reports were checked against today's code, and every one still holds. None of keel's code has changed since they were filed. Earlier triages had set many of them aside until a date, but moving them to the public repo lost those dates. That loss is a defect too, so this phase files one new report for it. That makes 30.
>
> **Nothing you answer here is irreversible.** Queuing work and marking reports can be undone locally. The public acts come later, and I'll show you each one exactly before it happens. Under my recommendation the only public act is publishing the one new report. No issue gets closed.
>
> **The three groups I'd use.** The plan had five groups. I've folded them into three, because two of the small groups share files with bigger ones. Bracketed dates are the earlier "set aside until" dates being replaced.
>
> *Group 1: keel's own scripts (the test suites, the commit/push validator, the plugins gate). 9 reports:*
> - The plugins-gate test suite says "nothing changed" even when neither side failed anything (S0175) [2026-12-07]
> - One gate-suite row only works if the suite starts in the repo root (S0186) [2026-12-07]
> - Two gate-suite runs at once share one marker file and report false failures (S0187) [2026-12-07]
> - Four outward-guard test rows can never fail. A way to give them a real control was found (S0188) [2026-12-07]
> - Running the signal suite quietly resets the git-hooks setting of whatever clone it runs in (S0189) [2026-12-07]
> - The validator's line-ending check skips files whose names have accented letters (S0200)
> - The commit check forces a second version bump on a fix to a version that's committed but not yet released (S0195)
> - The plugins gate counts a shell read of the charter as a full read, though the shell shows only part of it (S0184) [2027-02-22]
> - The plugins gate counts a read of the charter that was then refused (S0185) [2027-02-22]
>
> *Group 2: the state tool, its hooks and hand-offs. 12 reports:*
> - Closing a report's issue says it worked even when the GitHub close failed (S0191) [2026-12-07]
> - A git worktree, which background sessions use, is taken for a different project (S0193)
> - In a shared project, committed patch files can lose their Windows line endings in every clone (S0199)
> - The "files moved since verification" warning fires on an epic-ledger line keel itself asks for (S0197)
> - The "a needed workstream was revised" warning fires while that workstream is only being planned (S0196)
> - The session-start hook filters status lines with a word list nothing ties to the tool. It happened again at this session's start (S0178) [2027-01-25]
> - Report times are stored with no time-zone offset (S0183) [2027-01-25]
> - A finished project can't be marked finished, so status keeps naming its work (S0194)
> - Nothing writes the brief for a phase that waited on another workstream (S0192)
> - The check for files a helper wrote misses a file created and deleted while the helper was running (S0198)
> - One changelog sentence about a lock timeout claims more than is true (S0201)
> - New: moving a report to the public repo drops its earlier "set aside until" date
>
> *Group 3: skill text (rules for checks and controls, and how long the skills are). 9 reports:*
> - A control that passed for its author can fail where the verifier runs it (S0174) [2027-01-25]
> - No rule says a check must name a fixed commit rather than the moving HEAD (S0176) [2027-01-25]
> - A check on a document can search a set of files that includes that document (S0177) [2027-01-25]
> - Nothing re-runs the output a spec says a control printed (S0179) [2027-01-25]
> - A control that relies on uncommitted files stops working once they're committed (S0180) [2027-01-25]
> - The plan reviewer isn't asked whether the checks cover every demand (S0181) [2027-01-25]
> - A phase brief's instructions are enforced by nothing but prose (S0182) [2027-01-25]
> - No skill says which reply the permission system accepts as approval of an outward act (S0190) [2026-12-07]
> - Check what the earlier history clean-up removed that actually taught something, and trim the skills (the main skill is 1264 lines, all ten total 4028) (S0202)
>
> Earlier triage sessions in the old private records set those dates. I haven't read their reasoning.
>
> **Options:**
>
> **A. Three workstreams, ordered: group 1, group 2, then the trial, then group 3.** All 30 reports get marked "confirmed, being fixed", and the 18 old dates are replaced. The order would be: scripts, then state tool, then W94 (the planned trial of developing keel from a second machine), then W95 (archiving the old private records, which waits on W94), then skill text.
>
> **B. Same three, but group 2 after the trial.** The trial starts one workstream sooner, but it runs on the tool with the worktree, shared-patch and time-zone defects still in it.
>
> **C. Queue only groups 1 and 2, as in A, and set group 3 aside again.** Its 9 reports get a new return date: their old dates, or one you name. The queue is shorter, and the skill-size question stays open.
>
> **D. The plan's original five groups:** suites; gate; state tool; check rules; process and docs. That's five workstreams.
>
> You can also close any single report as not wanted. Its issue would then be closed publicly, which can't be undone.
>
> **Why A.** Group 1 is small and protects every later change, since a test that can't fail lets defects through. Group 2 holds the defects a second machine is most likely to hit: worktrees, shared patches and time zones. That last point is my judgement, not measured. Group 3 goes last because it adds rules to skills that its own last item says are already too long. Doing both together lets one piece of work weigh them against each other, and the trial's findings can join it.
>
> Reply however suits you: pick one, change one, or ask about any line.

A first copy left out the opening sentence above, unsaid; a verifier found it and it is restored. The heading carried the marker glyph the orchestrator's layout rule gives a question, and option A
carried the recommended-option mark; both are left out of this copy because this file is
committed to a public repository and the glyphs carry no content. The question did not mention
S0197's moved evidence path: the summary above that says it was "noted" was wrong, and the
premise-refuted line ("every one still holds") is what the operator saw. The S0197 row records the
moved path as a fact about the evidence, not as a departure from its premise.

**Answer, given 2026-12-03T12:17:37-05:00** (the session log's stamp of the reply, `17:17:37Z`; the clock read when it was handled printed 12:17:43)**:** "A, proceed
with recommendation".

What it settles:

- Areas: three workstreams. Scripts (S0175, S0184, S0185, S0186, S0187, S0188, S0189, S0195, S0200);
  the state tool, its hooks and hand-offs (S0178, S0183, S0191, S0192, S0193, S0194, S0196, S0197,
  S0198, S0199, S0201, and the new signal); skill text (S0174, S0176, S0177, S0179, S0180, S0181,
  S0182, S0190, S0202).
- Order: scripts, state tool, W94, W95, skill text.
- Each of the 18 earlier deferrals (S0174 to S0191) is replaced by CONFIRMED, shown beside it: its
  date does not stand.
- No signal resolved, so no issue closed; the one public act is the new signal's push.
- S0197's moved evidence path is noted in its row; its premise stands.
