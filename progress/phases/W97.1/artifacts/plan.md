# W97.1 plan - the open signals triaged

Phase W97.1 of W97 (spec `plan/workstreams/W97_open-signals-triaged.md` section 5; prompt
`plan/prompts/W97.1-prompt.md`). Actor agent, no repo: the change is to the signal store, the state,
one public issue and one records document. Measured at keel commit `2088336`; the triage document
names the commit it measured at (D3).

The operator's answer at the investigate gate (`investigation.md`, 2026-12-03T12:17:43-05:00, "A,
proceed with recommendation") settles: three fix workstreams, not five areas; the order scripts,
state tool, W94, W95, skill text; all 30 signals CONFIRMED, so the 18 earlier deferral dates are
replaced (shown beside each, D5); no signal resolved, so no issue is closed.

**Departure from the spec, named:** section 1 and the prompt group the signals into five areas. The
operator chose three, which regroups four signals (S0195 into scripts, S0201 into the state tool,
S0190 and S0202 into skill text) and merges the plugins gate into scripts. D1 already makes the areas
the operator's choice ("one fix workstream for each area the operator chooses"), so no Decision row is
contradicted; the regrouping is recorded in the triage document's operator answers and its area
column names the three areas.

## Changes

1. **The signal store, at implement:** one new signal filed locally (D9):

   ```
   keel-state.ps1 signal -Phase W97.1 -Kind gap -Title "<title>" -Detail "<detail>" -Evidence "<evidence>"
   ```

   Title, detail and evidence as drafted in the triage document (section "The new signal"), the
   detail and evidence passed from files written with the Write tool as `-Detail "$(cat <file>)"`
   (the files sit in the machine-local scratch folder, not in the project). Title at most 100
   characters (wrapper `$TitleParamMaxChars = 100`). Its id (expected S0203: 202 files, highest
   S0202) is read from the verb's output and written into the document. It stays local until enact.

   **Readback, straight after filing:** a Python read of the new store record compares its `title`,
   `detail` and `evidence` with the three draft files, after normalising line endings to LF and
   trimming the trailing newline `$(cat)` drops; any other difference (a quote, a backslash, a
   character lost between Git Bash and `powershell.exe -File`) stops the phase before the document
   is written. **If the text must change after filing** (a verify finding or a change at the human
   gate): the wrapper has no verb that edits a filed signal (no `revise-`, `amend-`, `edit-` or
   `retitle-signal` arm), so the unpushed record is ended locally with `resolve-signal -Id <id> -As
   REJECTED -Detail "superseded before it was pushed by <new id>, whose text was changed at
   <gate>"`, with no `-CloseIssue` (it has no issue), the corrected text is filed as a new signal,
   read back the same way, the document's id is changed to the new one, and another verify round
   follows (D8). Never a hand edit of the store.

2. **`record/W97/W97.1-triage.md`, at implement** (D7), holding in this order:
   - the commit measured at (`2088336`, or HEAD at writing if it has moved only in records paths,
     re-checked with the D3 diff) and the D3 diff with its control;
   - `## Verdict table`: 30 rows, first cell the signal id (S0174 to S0202 and the new one), then
     area (one of three), measurement (the command or file read and what it printed), earlier
     deferral (verdict, return date and phase of the predecessor's last judgement, or `none`), and
     verdict with reason (`CONFIRMED - fixed in W<n>: <reason>`);
   - `## Workstreams to register`: W98, W99, W100, each with id, title, goals, signals and place in
     the order (ids re-measured with `tree` at the human gate, D10);
   - `## Operator answers`: the investigate answer quoted with its time, and what it settles for each
     of the 18 deferrals and for the regrouping; no table row there starts `| S`;
   - `## The new signal`: title, detail, evidence, each with its `Proposed lines:` list;
   - `## Resolution texts`: none this phase (no signal resolved), stated as such;
   - `## Counts`: verdicts by kind, signals by area, workstreams proposed, each re-counted from the
     table.

3. **Phase artifacts** under `progress/phases/W97.1/artifacts/`: this plan; `act-log.md` (Done by:
   claude, Produced: the triage document and the signal record); `verify-report.md` by the fresh
   verifier; `enact-record.md`; `delivery-record.md`. Plus the spec's section 5 append, the index
   rebuild and the handoff at the record gate.

4. **The state and GitHub, at enact, in D10's order, only after the human gate approves each exact
   command:**
   1. `signals-push -Id <new id>` (preview saved under the scratch folder and compared with the
      approved title, detail and evidence), then `signals-push -Id <new id> -Apply`. Reversible:
      none (a public issue).
   2. `add-workstream -Id W98 -Title "..." -Parent root -Goals G2,G3`; `add-workstream -Id W99
      -Title "..." -Parent root -Goals G3,G7`; `add-workstream -Id W100 -Title "..." -Parent root
      -Goals G2,G3`. Each creates its planning phase W<n>.0 and, the project being ordered, is
      placed after the last item (wrapper add-workstream, no parent: after the last order).
      `add-workstream` stores the `-Id` it is given or refuses with exit 90 ("Node ... already
      exists"); it never assigns another id. So the stop rule is: `tree` is read immediately before
      the first `add-workstream` and must show no W98, W99 or W100; and **any non-zero exit from an
      `add-workstream` or `order` stops the enact before the first judgement**, with what was
      written reported.
   3. `order -Id W98 -After W97`; `order -Id W99 -After W98`; `order -Id W100 -After W95`. Result:
      W97, W98, W99, W94, W95, W100.
   4. 30 x `judge-signal -Id <id> -As CONFIRMED -Phase W97.1 -Detail "<reason>; fixed in W<n>"`, the
      detail naming the workstream id. No `-ReviewOn`.
   5. No `resolve-signal`: none this phase.

   Goals: G2 (work independently verified) for the scripts and skill-text workstreams, whose
   signals are about checks and suites; G3 (the system improves from friction) for all three; G7
   (several people on one project) for the state tool, whose signals include worktrees, shared
   patches and offsets. The goals are shown at the human gate for approval with the commands.

## How each check is met

- C1: the table holds exactly the 30 ids; instrument the spec's `awk`, against the check's list and
  against the store's OPEN set at grounding plus the new id.
- C2: each measurement cell names a re-takeable command or file and its output at the named commit;
  most rest on the D3 diff (exit 0) plus a quoted line, five on live readings re-run at grounding.
- C3: the one operator answer, quoted with `2026-12-03T12:17:43-05:00`, earlier than the implement
  gate's `at`; it covers the areas, the order, the 18 deferrals and the regrouping. The question as
  put is copied word for word in `investigation.md`, so what the answer approved can be read there.
  No row departs from its filed premise; S0197's moved evidence path is a fact about its evidence,
  noted in its row (the question did not mention it).
- C4: the 18 rows carry the predecessor's last judgement as read by the Python loop at grounding.
- C5: every row is CONFIRMED and names W98, W99 or W100, each listing it; no DEPRIORITISED row.
- C6: a scratch script, matching as `Get-PnMatcher` does, run over the document before the verify
  dispatch, with its control.
- C7: the new signal's three texts each carry a `Proposed lines:` list; no resolution text exists.
  Before the verify dispatch the drafter does both other halves itself, and the document shows them:
  (a) each line of the title, detail and evidence is paired with its source (a wrapper line range, a
  store reading, a command and its output), and every line with none is quoted in the list (the
  suggested repair at least); (b) a search of the three texts, `grep -n -i -w -E
  "operator|user|owner|reviewer|manager|maintainer|approv[a-z]*|decided|wanted|asked|agreed|said|he|she|they"`,
  prints no line, with a control: the same command over a scratch line "the operator approved the
  dates" prints it. The draft states a deferral as a verdict with a date ("judged DEPRIORITISED with a
  return date"), never as anyone's approval.
- C8, C9: post-enact, answered in the delivery record.
- C10: the counts section is re-counted from the table with `awk` before verify.

## Risks

- A public report naming something private: C6 plus the push's own findings check.
- A workstream id taken between preview and enact: `add-workstream` refuses at 90, and any non-zero
  exit stops the enact before the first judgement (Changes 4.2).
- A person named or credited in the public report: the C7 self-check (a), (b) before verify, then
  the verifier.
- The filed signal's text drifting from the approved draft: the readback after filing, the
  supersede route in Changes 1, and the preview comparison before `-Apply`.

## Plan review

Round 1 (fresh reviewer, 4 findings) answered in this version: the readback and supersede route
(Changes 1); the stop rule rewritten on exit codes (Changes 4.2); C7's sourcing and no-person halves
planned; the investigate question copied word for word into `investigation.md`, where a wrong claim
that it mentioned S0197's moved evidence path is corrected. A bracket named "plan reviewer round 2"
was opened and closed with no reviewer dispatched between (the repairs above answer each finding
directly, and a second round would spend a second iteration of the three this phase shares with
verify and the human gate); the verifier reads this plan's repairs at gate 5.
