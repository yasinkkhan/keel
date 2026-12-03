# W98.0 - enact record

Reversible: partial - each registered phase can be revised (`revise-phase`) or abandoned while it is
planned; the registration itself stays in the state history.
Observable: yes - `keel-state.ps1 status` and `tree` list the registered phases with their scope,
actor, run order and repos.

**The act:** the three rows of the W98 spec's section 4 registered in the state, as approved at the
human gate on 2026-12-03 ("A, proceed with recommendation", read at 14:26 -05:00, option A: approve as
written, including the checkout move). Run from
`~/.keel/projects/keel/phases/W98.0/scratch/register-rows.ps1`, each scope copied from section 4:

- `add-phase -Phase W98.1 -Actor agent -RunOrder 1 -Repos keel -Scope "<section 4, W98.1>"`
- `add-phase -Phase W98.2 -Actor agent -RunOrder 2 -Repos keel -Scope "<section 4, W98.2>"`
- `add-phase -Phase W98.3 -Actor agent -RunOrder 3 -Repos keel -Scope "<section 4, W98.3>"`

No `-Needs` (W98 waits on no other workstream, the assumption put to the operator at investigate and
left standing); no `-Due`; owner the planner by default (`p-3f0f`). Each call's exit code is recorded
below.

**Result:**

- `W98.1 add-phase exit=0` - "Added phase W98.1 (actor: agent, order: 1, owner: Yasin Khan (p-3f0f))."
- `W98.2 add-phase exit=0` - "Added phase W98.2 (actor: agent, order: 2, owner: Yasin Khan (p-3f0f))."
- `W98.3 add-phase exit=0` - "Added phase W98.3 (actor: agent, order: 3, owner: Yasin Khan (p-3f0f))."

Read back from `progress/phases/W98.<p>/phase.json` with a Python loop: run orders 1, 2, 3; actor
`agent`; repos `['keel']`; owner `p-3f0f`; each scope equal to its section 4 cell. `tree` lists W98.1,
W98.2 and W98.3 `planned` under W98.
