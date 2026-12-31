# Delivery record - W110.1

**Phase:** W110.1, the new state tool's foundation and its reading half, of workstream W110 (the state tool
rewritten: cross-platform, in modules, short output). Actor agent. Delivered 2026-12-30.

**Evidence, repo keel:** commit `d75d2d7`, "keel-workflow 0.96.0: the reading half of a second state tool, in Python",
39 files, with the records commit `4909995` above it, both on `origin`. The change is byte for byte
`progress/phases/W110.1/artifacts/changes-keel.patch`, the patch the ninth verify round read. GitHub's suites run
52884170060 for `4909995` ended `success` on its first attempt.

**What it produced:**

- The package `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel_state/`: 29 Python files, 5,998 lines, the
  longest 556, in the standard library of Python 3.9 or newer. It answers every verb and form that only reads, and
  refuses each that writes with exit 90.
- Two launchers beside it, `keel` and `keel.cmd`, and `keel_state/forward.ps1`, which no file calls yet.
- `scripts/compare-state-tools.py`: 941 cases, 0 differences, under the machine's own Python and under 3.9.25.
- `keel-workflow` 0.96.0 and marketplace 0.108.0: the changelog entry with the known limits, the manifests and both
  inventories. The old tool is unchanged and stays the one in use. No tag and no release (decision D6).

**The operator's answers,** each to a question on that point, each "proceed with recommendation":

1. 2026-12-29: decision D9, a command line PowerShell refuses gets its first sentence and exit 1.
2. 2026-12-29: decision D10, an error PowerShell raises over damaged stored data gets its whole message and exit 1.
3. 2026-12-29, "allow up to two more rounds" added: the round limit raised by two.
4. 2026-12-30: decision D11, a difference nobody working normally meets is a known limit; one more round.
5. 2026-12-30: all six findings of round 6 repaired, and one round of fixed scope.
6. 2026-12-30: decision D12, the network-share limits, the closing round's scope, and the list carried to W110.2.
7. 2026-12-30: decision D13, the last round's scope.
8. 2026-12-30, at the human gate: the change, with every rarer difference listed, and both pushes to `main` on
   `origin`.

**How it went:** the plan review returned 9 findings in one round. Verify ran nine rounds against a limit of three,
raised by six in five lifts on the operator's words. Rounds 1 to 8 failed, all on W110.1-C4 at the last; "no
difference" had no stated bound, and each round found rarer input than the one before until D11 to D13 gave it one.
Round 9 passed all nine checks.

**Items the last verify report noted as deciding nothing,** each answered:

1. The control stated in the ninth brief was false: its 4 differences came from a version number missing in a bare
   copy of the package. The operator had been told that the case catches the fault, and was corrected at the human
   gate. Recorded as friction.
2. The act log pieces of over 255 characters in the comparison script's fixture do not reach the line they were
   added for, so the script would not notice if that line broke. Not repaired here, since a change would have needed
   another round; the repair is in the prompt of W110.2.
3. The six differences under `## Carried to the next phase`, all on a network share: W110.2-C7 settles each.
4. The nineteen entries under `## Differences judged rarer`: 4 and 12 no longer differ. 1 to 3, 5 to 11 and 13 to 16
   are named in the changelog's known limits. 17 to 19 are covered by its general sentence only. All were shown at
   the human gate; nothing more is done.

**Known and left:**

- In one early run under heavy load, 8 of 60 random command lines came through `forward.ps1` changed. It was never
  reproduced, and the cause is not known. W110.2 puts that script at the old path in a scratch copy and runs the
  eight suites through it, which exercises it far more.
- Neither the package nor the shell launcher has run on Linux or macOS: W110.3.
- The helper of round 4 deleted entries in the machine's temp folder that it had not made. The operator was told
  then. Later briefs gave each helper one folder and forbade deleting outside it.
- One dispatch named paths: 28 compiled Python files under `keel_state/__pycache__/`, made and deleted by the working
  session itself while the verifier of round 6 was out. Shown at the human gate.
- The three questions resolved without asking were shown at the human gate.

Docs impact: none

Remaining phases: unchanged

W110.2 is next. Its prompt is `plan/prompts/W110.2-prompt.md`; it gained check W110.2-C7 under decision D12.
