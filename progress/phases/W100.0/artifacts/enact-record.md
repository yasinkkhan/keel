# W100.0 - enact record

Reversible: partial
Observable: yes

The act: the five rows of the spec's section 4 were registered in keel's state with `keel-state.ps1 add-phase`,
after the operator approved the spec at the human gate on 2026-12-27 ("approve as written"). Each scope was cut
from its cell of section 4 by a script and passed as one argument.

What the wrapper printed, each at exit 0:

```
KEEL: Added phase W100.1 (actor: agent, order: 1, owner: Yasin Khan (p-3f0f)).
KEEL: Added phase W100.2 (actor: agent, order: 2, owner: Yasin Khan (p-3f0f)).
KEEL: Added phase W100.3 (actor: agent, order: 3, owner: Yasin Khan (p-3f0f)).
KEEL: Added phase W100.4 (actor: agent, order: 4, owner: Yasin Khan (p-3f0f)).
KEEL: Added phase W100.5 (actor: agent, order: 5, owner: Yasin Khan (p-3f0f), needs: W110).
```

Partial, because a planned row can be revised or abandoned but its registration stays in the project's history.
Observable, because `keel-state.ps1 tree` prints the five rows under W100.
