# W104.0 - enact record

Reversible: partial - each row can be revised or abandoned while it is still planned, but a
registered id is taken once pushed, and the push publishes these records on a public repository.
Observable: yes - `keel-state.ps1 tree` and `status` show the rows, and `git ls-remote origin
refs/heads/main` shows the push.

**The act:** the four rows of the W104 spec's section 4, approved by the operator at the human gate
(2026-12-10T06:03:51, "A, proceed with recommendation"), registered in the state on 2026-12-10.

The scope cells were extracted from section 4 of
`plan/workstreams/W104_read-only-local-web-dashboard.md` into scratch `scopes-final.txt` (4 lines,
no apostrophe, no non-ASCII byte) and passed from that file by
`%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\enact-add-phases.ps1`, so that no quote in a
scope crossed a native command line. The calls it made, each with its scope from that file:

```
keel-state.ps1 add-phase -Phase W104.1 -Scope <section 4 scope of W104.1> -Actor agent -RunOrder 1 -Repos keel
keel-state.ps1 add-phase -Phase W104.2 -Scope <section 4 scope of W104.2> -Actor agent -RunOrder 2 -Repos keel
keel-state.ps1 add-phase -Phase W104.3 -Scope <section 4 scope of W104.3> -Actor agent -RunOrder 3 -Repos keel
keel-state.ps1 add-phase -Phase W104.4 -Scope <section 4 scope of W104.4> -Actor self -RunOrder 4
```

Output, whole:

```
KEEL: Added phase W104.1 (actor: agent, order: 1, owner: Yasin Khan (p-3f0f)).
W104.1 EXIT=0
KEEL: Added phase W104.2 (actor: agent, order: 2, owner: Yasin Khan (p-3f0f)).
W104.2 EXIT=0
KEEL: Added phase W104.3 (actor: agent, order: 3, owner: Yasin Khan (p-3f0f)).
W104.3 EXIT=0
KEEL: Added phase W104.4 (actor: self, order: 4, owner: Yasin Khan (p-3f0f)).
W104.4 EXIT=0
SCRIPT_EXIT=0
```

Read back from each `progress/phases/W104.<p>/phase.json`: the stored scope equals the section 4 cell
(case-sensitive comparison, True for all four); actors agent, agent, agent, self; run orders 1 to 4;
repos `keel` for W104.1 to W104.3 and none for W104.4. No `-Needs`, `-Due`, `-Owner` or
`-PromptPath` was passed, as the plan said.

The commit and push of the approved plan follow at the record gate, once the delivery record, the
W104.1 prompt and the index are written.
