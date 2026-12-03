# W98.0 - plan

Planning phase for W98, "The repo scripts fixed: test suites, validator and plugins gate". Kind
`plan`; its checks are the eight fixed checks below. The brief is the handoff
`plan/handoffs/p-3f0f-run-w98-0-plan-w98-the-repo-scripts-fixed-test-s.md` and the triage record
`record/W97/W97.1-triage.md`, section "Workstreams to register". The operator's answer at the
investigate gate (option A, the gate arms only on a whole Read) is in `investigation.md`, section 7.

**The spec's full draft is the outline of this plan**, kept on this machine until the plan gate
closes: `~/.keel/projects/keel/phases/W98.0/scratch/W98_the-repo-scripts-fixed.md`. It is copied
unchanged in substance into `plan/workstreams/` at the implement step, with the plan review's
findings answered.

## Changes

1. **`plan/workstreams/W98_the-repo-scripts-fixed.md`** (new): the spec, from `SPEC_TEMPLATE.md`,
   sections 1-9 in the template's order and columns, as drafted at the path above. Written for the
   public repo: no user folder, no machine, no private name; paths under the user folder from `~`.
2. **State, at enact** (after the operator approves at the human gate), owner `p-3f0f` by default,
   no `-Needs` (the operator let stand that W98 waits on no other workstream), no `-Due`:
   - `keel-state.ps1 add-phase -Phase W98.1 -Scope "<row W98.1 scope>" -Actor agent -RunOrder 1 -Repos keel`
   - `keel-state.ps1 add-phase -Phase W98.2 -Scope "<row W98.2 scope>" -Actor agent -RunOrder 2 -Repos keel`
   - `keel-state.ps1 add-phase -Phase W98.3 -Scope "<row W98.3 scope>" -Actor agent -RunOrder 3 -Repos keel`
   The repo `keel` is already registered (`keel.json` `repos.keel`, path `.`).
3. **`plan/prompts/W98.1-prompt.md`** (new), at the record gate, from `PHASE_PROMPT_TEMPLATE.md`,
   registered with `revise-phase -PromptPath`; W98.2's and W98.3's prompts are written at their
   predecessors' record gates.
4. **`progress/phases/W98.0/artifacts/`**: grounding, investigation, plan, act log, verify report,
   enact record, delivery record; the spec's section 5 gains the delivery pointer; `reference/INDEX.md`
   rebuilt; a handoff only if `status` prints no brief.
5. **Commits and push**: the spec and artifacts after verify, the state rows, prompt, delivery
   record and index at the record gate; each committed locally and reported. Pushed at once
   (`keel-plan-workstream` Step 5: a project that shares its progress pushes an approved plan); a
   records-only push runs the quick checks only.

No product file changes in this phase.

## Fixed checks - W98.0, planning W98

- **W98.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W98.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W98.0-C3** - Each check in the spec's section 5 is numbered `W98.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W98.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W98.0-C5** - Every Decision row opens with a who-decided label.
- **W98.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W98.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W98.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## How the plan meets them

- C1: section 1's heading is `**Measured 2026-12-03, at 12c2368:**`; every item names its command
  or file and its output, taken from `grounding.md` and `investigation.md` (sections 1-4a).
- C2: three rows, W98.1-W98.3, actor `agent`, run orders 1, 2, 3; the run-order line says
  numeric.
- C3, C4: each phase block carries its requirement table and its checks, each check with a control
  and what it printed, a broken-instrument output, or `Unmeasured today` with the reason.
- C5: D1 opens "Decided by the operator", D2-D9 "Proposed by the planning session".
- C6: G2 and G3, both in `CHARTER.md` and in `tree`.
- C7: section 4: "The next runnable phase is **W98.1**."
- C8: the three `add-phase` rows above against section 4's table; read back with `status` after
  enact.

## Plan review round 1 - 11 findings, how each is answered

Reviewer report received 2026-12-03; iteration 1 of 3 recorded (trigger `plan`). Each fact a
finding relied on was re-taken before it was acted on.

1. *(defect)* The wrapper resolves `gh` before the outward guard, so blinded absence rows could never
   pass. Re-taken: `grep -n 'Resolve-Gh\|= Test-OutwardBlocked'` over the wrapper prints
   `signals-push` 8464/8598, `adopt-signal` 8800/8808, attach 8953/8976, `signals-relink`
   9039/9063. **Taken**: W98.2 now adds one in-process control row that proves the rows' match fires
   on the real text (the signal's own repair); the four rows stay as they run; section 1 records
   the order; section 2 excludes reordering plugin code (D8); W98.2-C2 now mutates the match and the
   guard message.
2. *(defect)* W98.2-C6's exact list breaks on `progress/.../run.json`. **Taken**: it now lists the
   three suites and no other path outside the records folders.
3. *(defect)* Sections 7 and 13 cannot run alone. Re-taken: `-PrivateNamesOnly`, `-HistoryOnly`,
   `-UserPathsOnly` at lines 16-20 and 862-875; sections 7 (1059) and 13 (1583) inline. **Taken**:
   W98.3 moves both into functions ahead of section 1 with `-VersionBumpOnly` and
   `-LineEndingsOnly`; every row asserts the section's own problem text; D6 and R5 say so.
4. *(defect)* `-PushGate` names no suite. **Taken**: the clause is gone from W98.3-C3; the skip line
   (2330) is one of W98.3-C4's 16 lines.
5. *(defect)* Five checks carried no form. **Taken**: W98.1-C8, W98.2-C4, W98.2-C5, W98.2-C6 and
   W98.3-C7 each carry `Unmeasured today` with the reason and a broken-instrument statement.
6. *(defect)* Three post-enact checks covered no requirement. **Taken**: each phase gains a
   requirement row "Pushed, and GitHub's run of the suites for the commit read and recorded",
   covered by W98.1-C9, W98.2-C7 and W98.3-C8.
7. *(gap)* No answer for a write with no `hook_event_name`. **Taken**: the gate arms only under
   `PostToolUse` and scans and refuses every other payload, field missing included (D2, W98.1
   opening, R3); W98.1-C1 adds a row for it.
8. *(gap)* Comparison sandboxes collide between runs. Re-taken: lines 893 and 903 pass fixed
   `SandboxName`s. **Taken**: they carry the process id (D3, R10); W98.1-C6 also runs two
   `-AgainstHead` runs at once.
9. *(gap)* `Read` leaving the `PreToolUse` matcher was unchecked. **Taken**: R5 and W98.1-C3, with
   the matcher at `12c2368` as control (re-taken by parsing `.claude/settings.json`).
10. *(unmeasured)* Four claims named no command. **Taken**: section 1 now carries each with its
    command, output and control (the section 7/13 suite search and its 16/18 control, the tag-word
    search over section 7 and its control in `keel-release.ps1`, the `quotePath` lines, the
    `filePath` key in the probe log).
11. *(escalate)* D7 serves none of the nine signals, and the Risk line contradicted W98.3-C6.
    **The contradiction is taken**: a v7 that cannot pass now hands W98.3 back for a re-plan of D7.
    **The scope call goes to the operator** at the human gate, with D7 marked there as outside the
    nine signals.

## Verify round 1 - FAIL on C1, two findings, repaired

Iteration 2 of 3 recorded (trigger `verify`). Both findings re-taken before acting on them: the
suite-count lines are 16, not 15 (`git grep -n -i -w twelve` outside the records folders and
`CHANGELOG.md` prints 21 lines; the investigation's extension filter had skipped
`.githooks/pre-push` line 2), and the `(16|18)` control prints 15 lines, now quoted whole. The
spec's section 1, D6, W98.3's opening, its answer-lands cell and W98.3-C4 now say 16 and name the
hook. The four noted items are repaired too: section 8 is cited as 1188-1305; the Resolve-Gh grep is
quoted as "among the lines" it prints; the switch users are listed by `grep -l` (three suites); and
the question is copied word for word into `investigation.md` section 7, with D1's quotation matched
to it.

## Put to the operator at the human gate

D2-D9 are the planning session's proposals and are shown as such, with what each rules out: D5's
rejected alternative (folding unpushed commits), D6's cost (a thirteenth suite and 16 lines of
prose), D7's fold of W96's follow-up, D9's three-phase split.
