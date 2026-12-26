# W107.0 - enact record

Reversible: partial - each row can be revised or abandoned while it is still planned, but a registered id is taken once
pushed, and the push publishes these records on a public repository.
Observable: yes - `keel-state.ps1 tree` and `status` show the rows, and `git ls-remote origin refs/heads/main` shows the
push.

**The act:** the two rows of the W107 spec's section 4, approved by the operator at the human gate on 2026-12-26
("approved, run the trial from this repository, proceed with recommendation"), registered the same day with `add-phase`.
Each scope was cut from its row by a script and passed as one argument: W107.1 with actor agent, run order 1 and repo
`keel`; W107.2 with actor self and run order 2.

Each printed `KEEL: Added phase W107.<p> (actor: <actor>, order: <p>, owner: Yasin Khan (p-3f0f)).` at exit 0. Read back
from each `progress/phases/W107.<p>/phase.json`, the stored scope equals the section 4 cell, and actor, order and repo are
as given.

The commit and push of the approved plan follow at the record gate.
