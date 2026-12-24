# W105.0 - enact record

Reversible: partial - each row can be revised or abandoned while it is still planned, but a
registered id is taken once pushed, and the push publishes these records on a public repository.
Observable: yes - `keel-state.ps1 tree` and `status` show the rows, and `git ls-remote origin
refs/heads/main` shows the push.

**The act:** the two rows of the W105 spec's section 4, approved by the operator at the human gate
(2026-12-24T10:50:31, "proceed with recommendation", to option A: approve as written), registered in
the state on 2026-12-24. Each scope was cut from its row in
`plan/workstreams/W105_session-history-and-cost.md` and passed as one argument:

```
keel-state.ps1 add-phase -Phase W105.1 -Scope <section 4 scope of W105.1> -Actor agent -RunOrder 1 -Repos keel
keel-state.ps1 add-phase -Phase W105.2 -Scope <section 4 scope of W105.2> -Actor agent -RunOrder 2 -Repos keel
```

Output of the two calls, whole:

```
KEEL: Added phase W105.1 (actor: agent, order: 1, owner: Yasin Khan (p-3f0f)).
EXIT=0
KEEL: Added phase W105.2 (actor: agent, order: 2, owner: Yasin Khan (p-3f0f)).
EXIT=0
```

Read back from each `progress/phases/W105.<p>/phase.json`: the stored scope equals the section 4 cell
(True for both), actor agent, run orders 1 and 2, repo `keel`, no due date and no needs.

The commit and push of the approved plan follow at the record gate, once the delivery record, the
W105.1 prompt and the index are written.
