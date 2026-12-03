# W98.1 investigation

## Facts the plan needs

1. **The `PostToolUse` Read payload's shape.** Measured at W98.0 by a live probe (spec section 1):
   `tool_response.file` carries `filePath` (absolute), `startLine`, `numLines`, `totalLines`,
   `content`; a whole Read gave 1/714/714, a `limit` 5 Read 1/5/714; a Read the harness refused, an
   oversize Read and a Read denied for permission reached no `PostToolUse` at all. Every payload
   carried `session_id` and `cwd`. **`hook_event_name`**, which the spec does not record, re-taken
   this session from that probe's log, `~/.keel/projects/keel/phases/W98.0/scratch/probe/payloads-run1.log`:
   `grep -o '"hook_event_name":"[^"]*"' payloads-run1.log | sort | uniq -c` printed
   `4 "hook_event_name":"PostToolUse"` and `5 "hook_event_name":"PreToolUse"`; control,
   `grep -o '"session_id":"[^"]*"' payloads-run1.log | wc -l` printed `9`, so every one of the nine
   payloads carried the field, spelled with that case; `grep -o '"numLines":[0-9]*'` printed
   `"numLines":11`, `"numLines":714`, `"numLines":5` (JSON integers, unquoted). The plan reviewer
   found the same counts. The gate file is unchanged since (grounding.md), and the CLI is
   the same version (2.1.331), so the probe is not re-run here; the live check C2 re-measures it
   against the patched gate.
2. **How the gate will see those numbers.** Windows PowerShell 5.1 `ConvertFrom-Json`, measured
   this session on `{"a":714,"b":"714","c":1.0,"d":5000000000,"e":true}`: `a System.Int32`,
   `b System.String`, `c System.Decimal`, `d System.Int64`, `e System.Boolean`. So the arming test
   accepts only `Int32` or `Int64` for the three line numbers; a string, a decimal, a boolean or a
   missing key arms nothing (the safe direction).
3. **Nothing else reads the names this phase removes or renames.** `grep -rn -l
   'CharterReadCommands\|keel-gate-suite'` over `*.ps1 *.md *.yml` outside `progress plan record
   reference` lists `scripts/keel-plugins-gate.ps1` and `scripts/test-plugins-gate.ps1` only.
4. **Nothing else depends on `Read` in the gate's `PreToolUse` matcher.** `test-rule-hooks.ps1`
   selects scripts per tool from `PreToolUse` entries and asserts only the Write and Bash selections
   (lines 273-274); the generated inventories do not read `settings.json` (grounding.md).
5. **The suite's own summary line and the two `Write-Output` lines section 9 parses** stay exactly
   as they are; only the case count moves.
6. **The suite at baseline**: see "Baseline run" below.

## Baseline run

Started in the background at grounding: `env -u PSModulePath powershell.exe -NoProfile
-ExecutionPolicy Bypass -File scripts/test-plugins-gate.ps1 -Quiet`, output to
`~/.keel/projects/keel/phases/W98.1/scratch/baseline.txt`.

The whole output, two lines: `test-plugins-gate: 176 case(s), working tree 0 failure(s).` and
`EXIT=0` (the suite's own exit code, echoed after it). Same as planning measured at `12c2368`.

## Decisions resolved without asking (logged with `open-question`)

- Section 8 does not refuse a `PreToolUse` wiring that still names `Read`: such a wiring costs one
  process per Read and changes no verdict, since the patched gate arms nothing and refuses nothing
  for a Read in `PreToolUse`. The spec's C3 checks the shipped matcher by parsing it; section 8's
  job (D2) is that both halves are reachable.
- The refusal message keeps the phrase `not head, tail, sed, more, gc or a grep`, now as part of a
  sentence saying no shell command arms the gate. Group 8's `MESSAGE-refusal-renders-clean` row
  asserts that phrase and the absence of a TAB (the backtick trap), so the row keeps its meaning
  unchanged, and the message names none of the five commands.
- The rows that existed only for the shell route's `cwd` test (group 9's root and sibling pairs,
  the folder-shape rows) go, per D3; the rows that check the write scan survives a bad or missing
  `cwd` stay, since `cwd` still arrives on every payload.

Positive control: the grep in fact 3 is the same command that lists the two files known to hold
those names (it printed exactly those two paths), so a broken pattern would have printed nothing
rather than two; the type probe in fact 2 printed a distinct type for the string `"714"` against
the number `714`, so it can tell the cases the arming test separates.
