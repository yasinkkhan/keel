# W103.1 - enact record

The act: register the four build workstreams of epic E4 in keel's state and place them, as approved
at the human gate on 2026-12-09T20:39:52-05:00 ("proceed with recommendation", option A: register,
place, copy the order into the epic, rebuild the index, commit, push and confirm).

Reversible: partial - a registered workstream can be re-ordered, re-planned or abandoned, and
`abandon -Ws` is one-way; the push that follows publishes the records to the public repo, where a
later commit can change them but not unpublish them.
Observable: yes - `order`, `goal-coverage` and `tree` print the result; the push is read back with
`git ls-remote origin refs/heads/main`.

## Commands run, from the keel project folder, one per call, each through `keel-state.ps1`

```
> add-workstream -Id W104 -Title "A read-only local web dashboard of every project's plan and what needs attention, read through the state tool" -Parent E4 -Goals G1,G7
KEEL: Added workstream W104 -> G1,G7, order #2.
KEEL:   Added its planning phase W104.0 (kind plan, run order 0); status names it until it is delivered.
KEEL:   Cleared UNADDRESSED on G1 - now claimed by W104 (charter P22).
EXIT=0
> add-workstream -Id W105 -Title "The dashboard shows each workstream's session history and each phase's cost at list price" -Parent E4 -Goals G1 -Needs W104
KEEL: Added workstream W105 -> G1, order #3, needs: W104.
KEEL:   Added its planning phase W105.0 (kind plan, run order 0); status names it until it is delivered.
EXIT=0
> add-workstream -Id W106 -Title "Phase sessions started, answered and reopened from the dashboard" -Parent E4 -Goals G1,G7 -Needs W104
KEEL: Added workstream W106 -> G1,G7, order #4, needs: W104.
KEEL:   Added its planning phase W106.0 (kind plan, run order 0); status names it until it is delivered.
EXIT=0
> add-workstream -Id W107 -Title "The dashboard's unbuilt items: project order, archive, a session with no phase, colour schemes" -Parent E4 -Goals G1 -Needs W106
KEEL: Added workstream W107 -> G1, order #5, needs: W106.
KEEL:   Added its planning phase W107.0 (kind plan, run order 0); status names it until it is delivered.
EXIT=0
> order -Id W104 -After W103
KEEL: Placed W104 at #2, after W103.
EXIT=0
> order -Id W105 -After W104
KEEL: Placed W105 at #3, after W104.
EXIT=0
> order -Id W106 -After W105
KEEL: Placed W106 at #4, after W105.
EXIT=0
> order -Id W107 -After W106
KEEL: Placed W107 at #5, after W106.
EXIT=0
> order
KEEL: order of keel - 8 unfinished workstream(s), 0 placed phase(s)
  #1   W103   The dashboard investigated and planned    (E4)    next item: W103.1
  #2   W104   A read-only local web dashboard of ev...  (E4)    next item: W104.0
  #3   W105   The dashboard shows each workstream's...  (E4)    next item: waits on W104
  #4   W106   Phase sessions started, answered and ...  (E4)    next item: waits on W104
  #5   W107   The dashboard's unbuilt items: projec...  (E4)    next item: waits on W106
  #6   W94    Keel developed from a second machine,...  (E3)    next item: W94.0
  #7   W95    The old records frozen and archived       (E3)    next item: waits on W94
  #8   W100   The skills sized to their readers, wi...  (root)  next item: W100.0
EXIT=0
> goal-coverage
G1  CLAIMED by 4: W104, W105, W106, W107
G2  CLAIMED by 4: W96, W98, W100, W102
G3  CLAIMED by 7: W93, W97, W98, W99, W100, W101, W102
G4  CLAIMED by 3: W93, W95, W96
G5  CLAIMED by 3: W92, W94, W95
G6  UNADDRESSED (declared): No workstream in this fresh project serves it yet: the workstreams that served it are in the frozen private records, and new work claims it.
G7  CLAIMED by 5: W92, W94, W99, W104, W106
EXIT=0
```

`tree` (exit 0) prints G1 with no UNADDRESSED label and G6 with it, and under E4: W103 [workstream,
planning] #1; W104 -> G1,G7 #2 with W104.0; W105 -> G1 #3 needs: W104 with W105.0; W106 -> G1,G7 #4
needs: W104 with W106.0; W107 -> G1 #5 needs: W106 with W107.0; each W<n>.0 kind:plan, planned,
owner Yasin Khan (p-3f0f).

The commit and push that follow are reported in the delivery record.
