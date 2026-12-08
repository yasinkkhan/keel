# W102.0 enact record

Reversible: partial - each registered phase can be revised or abandoned while it is planned, but the
registrations stay in the state's history.
Observable: yes - `progress/phases/W102.1/phase.json`, `progress/phases/W102.2/phase.json`,
`keel-state.ps1 tree` and `status`.

Approved at the human gate on 2026-12-08T11:33:06 (the operator: "proceed with recommendation",
option A: approve as it stands, the `perl` fix (D13) included).

The act, the approved commands from `plan.md` "Changes" item 3, run from Git Bash at the repo root,
written out in full as run (the verifier asked for the literal text):

```
keel-state.ps1 add-phase -Phase W102.1 -Scope 'The plugins gate refuses five more shapes of shell write into plugins/ and keeps its deliberate release of a flagless patch after an ordinary word; section 6 of the commit check takes parameter names from the PowerShell parser; the ten suites that move the user folder keep their module analysis cache inside their scratch root' -Actor agent -RunOrder 1 -Repos keel
keel-state.ps1 add-phase -Phase W102.2 -Scope 'The state tool refuses to run under PowerShell 7 and names powershell.exe; resolve-signal without -CloseIssue no longer says an issue is still open; revise-phase -Repos none clears the repos a phase declares; the release cut, keel-workflow 0.92.0 and marketplace 0.100.0' -Actor agent -RunOrder 2 -Repos keel
```

Output: `KEEL: Added phase W102.1 (actor: agent, order: 1, owner: Yasin Khan (p-3f0f)).` (exit 0) and
`KEEL: Added phase W102.2 (actor: agent, order: 2, owner: Yasin Khan (p-3f0f)).` (exit 0).

After the act, a Python read of each `phase.json` against the scope cell extracted from the spec's
section 4 by `awk` into `scratch/scope-1.txt` and `scratch/scope-2.txt`: W102.1 scope equal True,
actor agent, runOrder 1, repos `['keel']`, kind absent (deliver); W102.2 scope equal True, actor
agent, runOrder 2, repos `['keel']`, kind absent.
