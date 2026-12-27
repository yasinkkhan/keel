# W109.1 enact record

Reversible: partial
Observable: yes

The act: registering the rows the operator approved at the human gate on 2026-12-27 ("approve as
shown"). Partly reversible: a workstream that never runs can be abandoned, a title, a scope and a
need can be revised again, and the order can be set again, but a registered number stays used.
Observable with `keel-state.ps1 order`, `tree` and `goal-coverage`.

What ran, each at exit 0, in this order:

1. `revise-workstream -Id W100 -Title` with the widened title.
2. `revise-phase -Phase W100.0 -Scope` with "Plan W100 - " and that title.
3. `add-workstream -Id W110 ... -Parent E5 -Goals G1,G5`: placed, and its planning phase W110.0
   created.
4. `add-workstream -Id W111 ... -Parent E5 -Goals G2,G5 -Needs W100,W110`: placed, W111.0 created.
5. `add-workstream -Id W112 ... -Parent E5 -Goals G1,G2,G4`: placed, W112.0 created.
6. `add-phase -Phase W109.2 -Kind plan ... -RunOrder 2 -Needs W100,W111`.
7. `revise-phase -Phase W107.2 -Needs W112`.
8. `order -Set W109,W100,W110,W111,W112,W107,W94,W95`.

The first attempt at commands 3 to 8 failed and wrote nothing: this session passed them through a
PowerShell helper function that split each comma-separated list into separate arguments, so
PowerShell refused commands 3, 4, 5, 6 and 8 before the state tool ran (exit 1, "A positional
parameter cannot be found"), and command 7 was refused by the state tool at exit 94 because W112 did
not exist yet. `order` and `goal-coverage`, read straight after, showed the state unchanged apart
from commands 1 and 2. The six were run again with each list quoted as one string, and each exited 0.

What the state shows afterwards:

- `order`: #1 W109, #2 W100, #3 W110, #4 W111 (waits on W100, W110), #5 W112, #6 W107 (W107.2 waits
  on W112), #7 W94, #8 W95.
- `goal-coverage`: G1 claimed by W104, W105, W106, W107, W110, W112; G2 by W96, W98, W100, W102,
  W111, W112; G3 by W93, W97, W98, W99, W100, W101, W102; G4 by W93, W95, W96, W112; G5 by W92, W94,
  W95, W110, W111; G6 UNADDRESSED (declared); G7 by W92, W94, W99, W104, W106.
- `tree`: W110, W111 and W112 under E5 with the titles the epic's manifest gives, W111 with
  `needs: W100, W110`; W100 at the project root with the widened title; W109.2 under W109.
