Done by: claude
Done on: 2026-12-03
Produced:
- `record/W97/W97.1-triage.md` - the triage document (spec D7): 30 verdict rows, three workstreams to
  register, the operator's answer with its time, the new signal's text with its `Proposed lines:`
  lists, no resolution texts, the counts.
- Signal `S0203` in the machine-local signal store (`~/.keel/signals/S0203.json`): kind gap, phase
  W97.1, project keel, OPEN, no issue. Filed with `keel-state.ps1 signal -Phase W97.1 -Kind gap
  -Title ... -Detail ... -Evidence ...`, run in-process by a scratch script reading the three draft
  files, exit 0, "Filed signal S0203 (gap) from keel W97.1. Evidence mode: literal." Read back from
  the store straight after: title 91, detail 837 and evidence 856 characters, each EQUAL to its draft
  (line endings normalised to LF, trailing newline trimmed).

- Repair after verify round 2 (2026-12-03): signal `S0204` filed the same way (exit 0, "Filed signal
  S0204 (gap) from keel W97.1. Evidence mode: literal."), with the same title and detail and an
  evidence whose second line (of six, the only one changed) corrects the control's range (the `judge-signal` arm,
  lines 9118-9314: 33; the `resolve-signal` arm ends at 9889). Read back: title 91, detail 837,
  evidence 865 characters, each EQUAL to its draft; S0203's stored evidence compared with the same
  draft prints DIFFER, as it should. S0203 is left OPEN, unpushed, no issue; the triage document's
  verdict table now names S0204, and S0203 is to be ended locally at enact on approval.

No repo is declared for this phase, so no patch is taken. Nothing is pushed, registered or judged
yet: those are the enact acts, after the human gate.

Checks run before verify, with their controls (the scripts are in the machine-local scratch folder
`~/.keel/projects/keel/phases/W97.1/scratch/`):
- C6: `c6_check.py` (matching as the wrapper's `Get-PnMatcher` does; 48 usable list entries, 39 plain
  and 9 `word:`) over the triage document, `investigation.md` and `plan.md`: 0 hits each. Control:
  a scratch file with one plain entry in swapped case and one `word:` entry as a whole word: 2 hits;
  the same `word:` entry inside a longer word: 0.
- C7 no-person search over the three draft texts: no line; control line printed.
- C1 and C10: the spec's `awk` over the verdict table prints 30 ids, each counted once; areas 9, 12,
  9; verdicts CONFIRMED 30; workstream ids named W98 9, W99 12, W100 9 - equal to the Counts section.
