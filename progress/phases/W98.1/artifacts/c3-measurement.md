# W98.1 - the measurement behind C3's SUPERSEDED line

**Taken 2026-12-03, at implement**, in a scratch clone (`git clone --local` of the repo at `89093ca`)
with the patched `scripts/check-suite-docs.ps1`, `scripts/keel-plugins-gate.ps1` and
`.claude/settings.json` copied in. A driver (`~/.keel/projects/keel/phases/W98.1/scratch/c3-mutate.ps1`)
mutates the clone's `.claude/settings.json` one way at a time, runs `check-suite-docs.ps1` with no
switch, and prints the exit code and every line naming the gate or its wiring; it restores the file
after. Its whole output, verbatim:

```
== unmutated: exit 0
     ran   gate wiring: PreToolUse matcher 'Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell' covers 6 tool(s); PostToolUse matcher 'Read' covers 1 tool(s)
== (i) PostToolUse entry removed: exit 1
     FAIL  No PostToolUse hook in .claude/settings.json is wired to scripts/keel-plugins-gate.ps1. The gate's PostToolUse half (Read) is never invoked.
== (ii) as written: Read removed, matcher empty: exit 0
     ran   gate wiring: PreToolUse matcher 'Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell' covers 6 tool(s); PostToolUse matcher '' covers 1 tool(s)
== (ii) replacement: Read replaced by Edit: exit 1
     FAIL  The PostToolUse matcher for keel-plugins-gate.ps1 does not name: Read. The gate handles those tools in that event but will never be invoked for them, so its code for them is unreachable. Matcher is 'Edit'.
== (iii) Write removed from PreToolUse: exit 1
     FAIL  The PreToolUse matcher for keel-plugins-gate.ps1 does not name: Write. The gate handles those tools in that event but will never be invoked for them, so its code for them is unreachable. Matcher is 'Edit|MultiEdit|NotebookEdit|Bash|PowerShell'.
```

(i) was made by renaming the `PostToolUse` key, so the event has no entry. Why (ii) as written
exits 0, and should: section 8 keeps the host's rule that an empty matcher matches every tool (its
comment cites Claude Code's hooks reference), so with matcher `""` the gate is still invoked for
Read. A section 8 that reported `""` as missing Read would be reporting a gate as unreachable when
the host does reach it.
