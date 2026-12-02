# W93.0 - enact record

Reversible: partial - each row can be revised or abandoned while its phase is planned; the
registrations themselves stay in the progress history.
Observable: yes - `progress/phases/<id>/phase.json` read back below.

Approved at the human gate 2026-12-02 ("proceed with recommendation": the plan as written; the
`actions/checkout@v4` follow-up left out of W93, as recommended).

Acts, in order, each exit 0. Each `-Scope` was the spec's section 4 scope cell, extracted from the
committed spec by a Python regex over its table rows and passed as one argument list (no shell
quoting):

1. `keel-state.ps1 add-phase -Phase W93.1 -Scope '<the W93.1 cell>' -Actor agent -RunOrder 1 -Repos
   keel -PromptPath plan/prompts/W93.1-prompt.md` printed `Added phase W93.1 (actor: agent, order: 1,
   owner: Yasin Khan (p-3f0f)).`
2. `keel-state.ps1 add-phase -Phase W93.2 -Scope '<the W93.2 cell>' -Actor agent -RunOrder 2`
   printed `Added phase W93.2 (actor: agent, order: 2, owner: Yasin Khan (p-3f0f)).`
3. `keel-state.ps1 add-phase -Phase W93.3 -Scope '<the W93.3 cell>' -Actor agent -RunOrder 3`
   printed `Added phase W93.3 (actor: agent, order: 3, owner: Yasin Khan (p-3f0f)).`

Read back with a Python loop over `progress/phases/W93.<p>/phase.json`: each `scope` equals its
section 4 cell (True for all three); actor `agent`; run orders 1, 2, 3; repos `["keel"]`, `[]`, `[]`;
W93.1's `promptPath` `plan/prompts/W93.1-prompt.md`, the others null (written at each predecessor's
record gate); owner `p-3f0f` for all three.
