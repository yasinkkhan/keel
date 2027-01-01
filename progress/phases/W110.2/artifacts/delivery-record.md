# Delivery record - W110.2

**Phase:** W110.2, the writing half of the new state tool, of workstream W110 (the state tool rewritten:
cross-platform, in modules, short output). Actor agent. Delivered 2027-01-01.

**Evidence, repo keel:** commit `ff93f15`, "keel-workflow 0.97.0: the writing half of the second state tool, in Python",
49 files, with the records commit `ad9f19b` above it, both on `origin`. The change is byte for byte
`progress/phases/W110.2/artifacts/changes-keel.patch`, the patch the ninth verify round read. GitHub's suites run
53185170788 for `ad9f19b` had started and not ended when this was written; it tests the old tool, which did not change.

**What it produced:**

- The package `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel_state/`: 44 Python files, 10,635 lines, the
  longest 941. It has every verb the old tool has, and stores the same bytes under the same lock.
- `scripts/compare-state-tools.py` compares writing too, with its cases in `scripts/compare_state_writes.py`: 897 cases,
  116 writing cases of 1,408 commands, 0 differences; `--self-test` finds all 33 faults it plants.
- `keel_state/forward.ps1`, which the eight old suites pass through. Nothing calls it; it has known faults and the
  changelog says not to use it yet.
- `keel-workflow` 0.97.0 and marketplace 0.109.0: the changelog entry with the known limits, the manifests and both
  inventories. The old tool is unchanged and stays the one in use. No tag and no release (decision D6).

**The operator's answers,** each to a question on that point:

1. 2026-12-31: decision D14, what kind of difference fails, the limits on a network share, a fourth row set aside and the
   added check W110.2-C8.
2. 2026-12-31: decision D15, Python's folder kept on the path one old suite empties.
3. 2026-12-31: decision D16, damaged stored data is a known limit.
4. 2026-12-31: up to two more verify rounds.
5. 2027-01-01: decision D17, ordinary dates whatever region Windows is set to.
6. 2027-01-01: decisions D18 to D21, one at a time, each with one more round: rare harmless differences are listed;
   `forward.ps1` repaired and checked briefly; the Python tool finished now and that script redesigned in W110.5; the
   list of its faults need not be complete.
7. 2027-01-01, at the human gate: the change, with the differences and faults listed, and the pushes to `main` on
   `origin`.

**How it went:** the plan review returned 10 findings in one round. Verify ran nine rounds, the limit raised by six in
five lifts on the operator's words. Rounds 1 to 8 failed: round 1 on W110.2-C1, C3 and C8, round 2 on C3 and C8, and every later one on C8 alone.
Rounds 1 to 5 found differences in what is stored, each rarer than the last; rounds 6 to 8 found faults in `forward.ps1`
and in the text about it. Round 9 passed: it ran C6 and the text on `forward.ps1`, and carried the other results from
rounds 6, 7 and 8 after showing that nothing else in the product had changed.

**Items the last verify report noted as deciding nothing,** each answered:

1. Fault 5 in the changelog is worded a little wide: after `| Select-Object -First 1` a refused command keeps its right
   exit code, and only one that prints a line ends with -1. Left: the script is redesigned in W110.5 and the text goes
   with it.
2. Faults the changelog's list leaves out: a refusal stops a calling script that runs with `$ErrorActionPreference`
   `Stop` and `2>$null`; `-Path` on a drive made in that session is refused; `%NAME%` in a text after a dropped `--%` is
   replaced. Left, as D21 has it, and shown at the human gate. The redesign of W110.5 should try each.
3. The untracked `scripts/__pycache__/` is Python's compiled copy of the comparison script, made by running it. It is not
   committed.

**Known and left:**

- Rarer differences in what is stored, shown at the human gate: names such as `com¹.txt` and `nul` followed by a blank; an
  empty or relative `TEMP`; two folders whose names differ only as `ß` and `SS` do. In what is answered: `status` naming a handoff called
  `con.md`, exit 1 or 90 for an impossible `USERPROFILE`, a UTF-16 console, and a project made on a share by a path ending
  in `\.`, which is named after its folder where the old tool names it `.`.
- Two files of one id in a shared project: the last by file name is the one compared, as in the old tool.
- Neither the package nor the shell launcher has run on Linux or macOS: W110.3.
- A probe of the implementing session reached the real GitHub: three commands for a made-up repository, each answered with
  exit 1, and nothing was seen to be created. The comparison script now refuses a case that changes `PATHEXT`. Recorded as
  friction and told to the operator.
- An earlier probe made a stray project in this machine's state home; it was removed. Recorded as friction.
- The checker of round 5 ran one probe with the outward block off; its fake gh logs were empty. The checker of round 8 ran
  the new tool once with the real user folder; it printed the list of verbs, and no changed file was found.
- One dispatch named a path, `plan.md`, which the working session itself wrote while the checker of round 4 was out.
- The two questions resolved without asking were shown at the human gate.
- Signal S0219, on the old tool dropping an edit that changes only letter case or an accent's form, is filed on this
  machine and not pushed: the push is the operator's own decision.

**For the redesign of the forwarder (W110.5-C9).** One trial, not built on: the words joined by the character `\x1f`, as
UTF-8 in base64, piped to Python's standard input, arrived unchanged for 200,000 characters, a backslash before a line
feed, `--%`, a NUL, quotation marks, accents and an empty text. Use `$global:LASTEXITCODE` throughout.

Docs impact: none

Remaining phases: the scope, order and existence of W110.3 and W110.4 hold. W110.5 has grown, already in the spec under
D20 and D21: requirement R8 and check W110.5-C9, the forwarder redesigned before it takes the old path. W110.5-C5 limits
that script to 100 lines and it has 107 today, so the redesign has to meet both. No re-plan is owed.

W110.3 is next. Its prompt is `plan/prompts/W110.3-prompt.md`.
