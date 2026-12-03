# W97.1 enact record

Reversible: none - S0204 is a public issue (#38 on `yasinkkhan/keel`), and S0203's local resolution ends that record once. The workstream registrations, the order and the 30 judgements are local and can be revised later.
Observable: yes - the store (`~/.keel/signals/`), `gh issue view 38 -R yasinkkhan/keel`, `keel-state.ps1 tree` and `order`.

**Approval:** the human gate put six acts, each by its exact command, at 2026-12-03 about 13:08 -05:00.
The reply, received 13:10 -05:00: "proceed with recommendation". The recommendation was to approve all
six. The human verdict was recorded APPROVED at 2026-12-03T13:10:28.

The acts, in spec D10's order, all run 2026-12-03 between 13:10 and 13:14 -05:00. Every command was
run as approved. The scratch scripts and logs named below are in the machine-local folder
`~/.keel/projects/keel/phases/W97.1/scratch/`.

1. **`signals-push -Id S0204`, then `signals-push -Id S0204 -Apply`.** The preview was re-run before
   applying and compared byte for byte with the preview shown at the human gate (`cmp
   push-preview.txt push-preview2.txt`, exit 0; "FINDINGS: 0"). Apply: exit 0, "S0204 -> issue #38
   https://github.com/yasinkkhan/keel/issues/38".
2. **Registration.** `tree` read first: no W98, W99 or W100. Then, via `enact-ws.ps1` (log
   `enact-ws.log`), each exit 0:
   - `add-workstream -Id W98 -Title 'The repo scripts fixed: test suites, validator and plugins gate' -Parent root -Goals G2,G3`: "Added workstream W98 -> G2,G3, order #4." and planning phase W98.0
   - `add-workstream -Id W99 -Title 'The state tool, its hooks and its hand-offs fixed' -Parent root -Goals G3,G7`: "Added workstream W99 -> G3,G7, order #5." and W99.0
   - `add-workstream -Id W100 -Title 'The skills sized to their readers, with the rules for checks and controls weighed in' -Parent root -Goals G2,G3`: "Added workstream W100 -> G2,G3, order #6." and W100.0
3. **Order**, each exit 0: `order -Id W98 -After W97` ("Placed W98 at #2"); `order -Id W99 -After
   W98` ("Placed W99 at #3"); `order -Id W100 -After W95` ("Placed W100 at #6").
4. **30 judgements**, the lines of `judge-cmds.txt` as shown at the gate (generated from the triage
   document's verdict cells), run one by one via `enact-judge.ps1` with each command passed encoded,
   so no quote or backtick was re-parsed (log `enact-judge.log`): 30 commands, 30 `EXIT=0`, each
   printing "judged CONFIRMED by W97.1. It STAYS OPEN". The form of each:
   `judge-signal -Id <id> -As CONFIRMED -Phase W97.1 -Detail 'Live at 2088336: <reason from the verdict table>. Fixed in W<n>.'`
5. **`resolve-signal -Id S0203 -As REJECTED -Detail 'Superseded before it was pushed by S0204, which
   carries the same defect with one evidence line corrected; never published.'`**, no `-CloseIssue`
   (S0203 had no issue): exit 0, "Signal S0203 -> REJECTED: ...".
6. **The push of the phase's commits** to `origin/main` runs after this record and the delivery
   record are committed, and is reported in the delivery record.

**Read back after the acts** (`c8_check.py`, `tree`, `order`):

- 30 records read (S0174 to S0202 and S0204): each OPEN, last judgement CONFIRMED, phase W97.1,
  detail equal to the approved text and naming W98, W99 or W100; 0 mismatches.
- S0203: state REJECTED, no issue, resolution equal to the approved text.
- Issue #38 (`gh issue view 38 -R yasinkkhan/keel --json title,body,state`): OPEN; its title holds
  the approved title; its body, whitespace-normalised, holds the approved detail and evidence.
- `tree`: W98 (G2, G3), W99 (G3, G7), W100 (G2, G3), each at the project root with its planning
  phase W<n>.0. `order`: W97, W98, W99, W94, W95, W100.
