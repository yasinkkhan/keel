# W110.2 - grounding

Taken 2026-12-31 at commit 69c867b, on Windows 11 with Windows PowerShell 5.1 and Python 3.14.0.

Measured: the lines below, each with what it returned.

| What | How | Returned |
|---|---|---|
| This copy holds what the remote holds | `git ls-remote origin refs/heads/main`, `git rev-parse HEAD`, `git status --short` | the same commit twice, `69c867bc5bdecd46ac7863bce6750f7b95ad429b`, and a clean tree |
| The phase | `keel-state.ps1 status` | names W110.2 as next, no unpushed commit |
| The old tool is the one the spec names | `git hash-object` on `keel-state.ps1` | `a6ab54d86310e9047145e0440a6e900812e707d2`, as the prompt says; 10,824 lines |
| The package | `wc -l keel_state/*.py`, then each file read | 29 files, 5,998 lines, the longest `psrules.py` at 556. As the prompt says |
| What the package still lacks | `cli.py` read | `WRITES` names 35 verbs that always write; five verbs in `READS` list options that make a call write. All of them exit 90 through `_not_built` |
| The index of documents | `keel-index.ps1` | current, exit 0 |
| The old tool's writing functions and its 48 arms | read whole, comments left out, from a stripped copy | in `investigation.md` |
| The modes the push check runs the suites in | `scripts/check-suite-docs.ps1` read at each suite's section, and the head of `test-concurrent-writes.ps1` | no switches. `-Shared`, `-AgainstHead` and `-OldRef` are for a person to run |
| The six differences on a share | `## Carried to the next phase` in W110.1's `verify-report.md`, read | six entries, each with its line, what each tool prints and the cause |

Instructions of the prompt re-taken: every path it names exists; the seven checks were compared with the spec's text
and agree; `DESIGN-CHARTER.md` was read whole. Its count of 941 comparison cases and 47 refusal cases, and the rows
each old suite runs on the old tool, are being re-taken while this is written; the numbers go in `investigation.md`.

Not read: the skills that call the old tool, because none changes here; the four suites of `scripts/` that do not run
the state tool; the state of other projects on this machine, which no check of this phase opens; how Linux and macOS
behave, which is W110.3.
