# W98.1 grounding - the gate arms on a whole Read, and its suite is honest

**Date:** 2026-12-03 · **HEAD:** `89093ca` (equals `origin/main` by `git ls-remote origin refs/heads/main`)

Measured: `keel-state.ps1 status` exit 0, `next: W98.1`, brief `plan/prompts/W98.1-prompt.md`; W98.1
at `planned`, owner p-3f0f, actor agent. `git diff --quiet 12c2368 HEAD -- scripts .claude/settings.json
CLAUDE.md DESIGN-CHARTER.md CONTRIBUTING.md README.md` exit 0: every product file this phase reads
or changes is byte-for-byte what planning measured at `12c2368`, so the spec's section 1 line
numbers stand. Read in full with the Read tool: `scripts/keel-plugins-gate.ps1` (358 lines;
`$CharterReadCommands` lines 102-108, shell arming branch 245-263, refusal here-string 300-346 with
the five-command paragraph 328-343, marker write 350-354, Read arming 232-243 in the same
`PreToolUse` call), `.claude/settings.json` (43 lines; gate under `PreToolUse` matcher
`Read|Edit|Write|MultiEdit|NotebookEdit|Bash|PowerShell`, no `PostToolUse` key),
`scripts/test-plugins-gate.ps1` (926 lines, in two Reads 1-766 and 766-927: `$SuiteSession =
'keel-gate-suite'` line 80, `cwd-relative` row 707 with no `-RunFrom`, `cwd-drive-relative` 721-722
with `-RunFrom $RootPath`, `Write-SetComparison` 855-867 printing IDENTICAL when both differences are
empty, sandbox names `keel-gate-suite-HEAD` 893 and `keel-gate-suite-NAMED` 903, the summary line
912), `scripts/check-suite-docs.ps1` section 8 (1188-1305: reads only `hooks.PreToolUse`,
`$GateRequiredTools` includes `Read`, one `Ran` line) and section 9 (1307-1375: parses
`^test-plugins-gate:\s+(\d+)\s+case\(s\),\s+working tree\s+(\d+)\s+failure\(s\)`, `-Strict` only).
`scripts/test-rule-hooks.ps1` lines 119-140: `Get-HookScripts` reads `PreToolUse` entries only;
rows `harness-wt-wires-write` and `harness-wt-wires-bash` (273-274) expect the gate selected for
Write and Bash, which the new `PreToolUse` matcher keeps. `scripts/gen-suite-docs.ps1`: no line
names `settings.json`, `PostToolUse` or the gate (`grep -n -i`), so the generated inventories do not
move. `grep -rn -l 'CharterReadCommands\|keel-gate-suite'` over `*.ps1 *.md *.yml` outside the records
paths: only the gate and its suite. Flattened `CLAUDE.md` (`tr '\n' ' ' | grep -o ... | wc -l`, no
`-i`): `came back refused` 1, `A shell read of the charter` 1. Docs naming the gate:
`CONTRIBUTING.md` 24 ("The repo-local `PreToolUse` gate blocks `plugins/**` edits without it"),
`README.md` 200 and `DESIGN-CHARTER.md` 5 ("a repo-local `PreToolUse` gate"): each stays true,
since the refusal stays in `PreToolUse`. Line-ending pins (`git check-attr eol`): the three `.ps1`
crlf, `.claude/settings.json` and `CLAUDE.md` lf; byte counts now (`xxd -p | grep -o 0d0a | wc -l`
against `tr -cd '\n' | wc -c`): gate 358/358, suite 926/926, validator 2448/2448 (all CRLF),
settings 0/43, `CLAUDE.md` 0/77 (LF). Tools: `claude` 2.1.331, `gh` 2.98.0. The gate suite at
baseline was started in the background (result recorded in investigation.md).

Not read: `DESIGN-CHARTER.md` (this phase changes no file under `plugins/` and does not edit the
charter, D8, so the gate does not need arming and the charter's text is not an input to the change;
its line 5 was read by grep). Groups 1 and 4-7 of the suite beyond confirming they send `PreToolUse`
shaped payloads with no `hook_event_name` today (they assert the write scan, which this phase does
not change). Whether a session already open keeps its loaded hook registrations (the spec's Risk
line; not this phase's to measure). The rest of `check-suite-docs.ps1` beyond sections 8 and 9 (the
commit gate is run whole at C8).
