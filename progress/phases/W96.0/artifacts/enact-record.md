# W96.0 - enact record

Reversible: partial - each row can be revised or abandoned while its phase is planned, and the repo
entry edited in `keel.json`; the registrations themselves stay in the progress history.
Observable: yes - `keel.json` and `progress/phases/<id>/phase.json` read back below.

Approved at the human gate 2026-12-01 ("proceed with recommendation", option 1: the plan as
written, with W96.2's `ci-trial` pushes and W96.0's commits going out with W96.1's push).

Acts, in order, each exit 0:

1. `keel-state.ps1 add-repo -Name keel -RepoPath . -Branch main -Detail "the product: this repo's
   own top folder"` printed `Declared repo 'keel' -> ...\keel\.`; `keel.json` now holds `repos.keel`
   with `path` `.`, `branch` `main`, `external` false.
2. `keel-state.ps1 add-phase -Phase W96.1 -Scope "<the section 4 scope cell>" -Actor agent
   -RunOrder 1 -Repos keel -PromptPath plan/prompts/W96.1-prompt.md` printed `Added phase W96.1
   (actor: agent, order: 1, owner: ... (p-3f0f))`.
3. `keel-state.ps1 add-phase -Phase W96.2 -Scope "<the section 4 scope cell>" -Actor agent
   -RunOrder 2 -Repos keel` printed `Added phase W96.2 (actor: agent, order: 2, owner: ...
   (p-3f0f))`.

Read back: `progress/phases/W96.1/phase.json` and `W96.2/phase.json` carry the scope cells of
section 4 word for word, actor `agent`, run orders 1 and 2, repos `["keel"]`, owner `p-3f0f`; W96.1's
`promptPath` is `plan/prompts/W96.1-prompt.md` and W96.2's is null (its prompt is written at
W96.1's record gate).

Not pushed (spec D8): the commits go out with W96.1's push.
