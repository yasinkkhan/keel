# W98.2 - investigation

**Phase:** W98.2 - the absence rows controlled, and the hooks setting left alone
**Date:** 2026-12-03, at `736ec82`

Grounding settled every premise the prompt states. Two facts the plan needs were not settled by it:
whether a runner of the shape the spec names works from inside the suite's PowerShell (how the
child is started and how its arguments travel), and what the hooks-path restore must read and write
to put back exactly what the hook changes.

## 1. The in-process runner works, started with `-Command`

A prototype, `~/.keel/projects/keel/phases/W98.2/scratch/proto-runner.ps1`, builds a scratch home
under `%TEMP%` with one fixture project, one pending signal and a destination
(`example/fixture-target`), then starts `$PSHOME\powershell.exe -NoProfile -ExecutionPolicy Bypass
-Command <text>`, where the text sets `PATH`, `ProgramFiles`, `ProgramFiles(x86)` and
`LOCALAPPDATA` to an empty folder **inside the child** and then runs `& '<wrapper>' signals-push
-Apply -Path '<repo>'; exit $LASTEXITCODE` in that same process. `KEEL_OUTWARD` is left unset, so
the outward guard is engaged (the home is under `%TEMP%`) and stays the backstop if the blinding
ever failed.

- **Blinded:** exit 90, `KEEL-STATE: GitHub CLI not found. Looked on PATH and in the standard
  install locations. Install it, or pass -Repo and push by hand.`
- **Unblinded** (the same, with the four assignments left out): exit 90, `KEEL-STATE: Outward acts
  are blocked: ... gh WAS found and a destination WAS chosen ... Would have run: gh api --method
  POST repos/example/fixture-target/issues. ...` - the guard's message, and no gh was run.
- **The parent is untouched:** after each run the prototype printed the parent's `ProgramFiles` as
  `C:\Program Files` and its `PATH` with 43 entries; the blinding exists only in the child.

**Positive control:** the unblinded run, which differs from the blinded run by the four assignments
alone, prints the guard's message and not the missing-CLI line, so the line comes from the
blinding. The header of `scripts/test-outward-guard.ps1` (lines 65-72) records the broken case: the
same four variables set in the parent (as `Invoke-Wrapper` does) do not reach the child, so a child
started that way finds gh under Program Files.

**Two start-up forms that failed, so the plan does not use them:** `-EncodedCommand`, and
`-EncodedCommand` with `-OutputFormat Text`, each printed `Cannot process the XML from the 'Error'
stream of '...powershell.exe': Data at the root level is invalid.` and no wrapper text (exit 90
read, text lost). `-Command` with the statements joined by `; ` and every non-switch argument
single-quoted (a `'` doubled) printed the wrapper's own lines both ways.

## 2. Which message the control reaches, and what it can and cannot show

All four missing-CLI refusals in the wrapper begin with the same sentence, `GitHub CLI not found.`
(`grep -n 'GitHub CLI not found' plugins/.../keel-state.ps1`: lines 8466 signals-push, 8802
adopt-signal, 8955 the attach form of signals-relink, 9041 signals-relink, and 9780, a comment).
`$OgGhMissing` is `GitHub CLI not found` (suite line 140). So the control, run on signals-push
-Apply, shows that the string and the `-like "*$OgGhMissing*"` form the four rows use match the text
the wrapper really prints when gh is missing.

It cannot show that any of the four rows can reach that text. On every guarded path the wrapper
checks the destination, then resolves gh, then asks the guard (signals-push 8462, 8464, 8598;
adopt-signal 8798, 8800, 8808; attach 8951, 8953, 8976; relink 9024, 9039, 9063), so with gh missing
the verb refuses before the guard is reached, and the four rows run with gh resolving to the
suite's fake. What their absence assertion can still catch is a guard message that came to contain
the string; spec check W98.2-C2's second mutation is the run that shows it.

## 3. The hooks-path restore: what to read and write

`scripts/keel-session-start.ps1` lines 22-27: only when `<root>\.git` exists, it reads `git -C
<root> config core.hooksPath` (every scope) and, if that is not `.githooks`, writes `git -C <root>
config core.hooksPath .githooks`, which lands in the repo's own (local) config, and prints `keel:
re-pointed core.hooksPath at .githooks`. `<root>` is the hook's own parent folder.

- `test-signal-judgement.ps1` runs `$SjHook = <repo root>\scripts\keel-session-start.ps1` (line
  111), so the root it changes is `$SjRepoRoot` (line 108).
- `test-ordered-plan.ps1` runs `$utHook`, the hook beside the wrapper under test (lines 113-115),
  so the root is `$utRoot`: the repo root by default, a `git archive` copy with no `.git` under
  `-AgainstWrapper` (its header, "a copy of the repo's layout ... as git archive makes").

So the restore reads and writes the **local** value (`git -C <root> config --local core.hooksPath`)
of the same root, only where `<root>\.git` exists, as the hook does. Reading the local value rather
than every scope puts back exactly what the hook overwrote, whatever a global config holds.
Measured in a scratch repo under `/tmp`: `git -C r config --local core.hooksPath` exits 1 when
unset and prints nothing; set to `other-hooks`, it prints `other-hooks` at exit 0; `--unset` exits
0, and a second `--unset` exits 5; in a plain folder that is not a repo it exits 128 with `fatal:
--local can only be used inside a git repository`. So a write back is made only when the value after
differs from the one read (which also avoids the exit 5), and an unset value is put back with
`--unset`.

## 4. The baseline runs grounding started

The local runs of the unpatched tree at `736ec82` (the three suites byte-identical to `12c2368`),
started at grounding, each read from its own captured output and exit file:

- `test-outward-guard: 45 case(s), 0 failure(s).`, exit 0
- `test-signal-judgement: 343 case(s), 0 failure(s).`, exit 0
- `test-ordered-plan: 124 case(s), 0 failure(s)`, exit 0

They agree with GitHub's run for `12c2368` (grounding): 45, 343, 124.

## Questions resolved without asking

Logged with `open-question`:

1. Why `-Command` and not `-EncodedCommand` for the child - section 1.
2. Whether the restore reads the local value or every scope - section 3.
