# W109.1 grounding

Taken 2026-12-27 at commit `f6f626c` (local `main` equal to `origin/main` by `git ls-remote`), keel
release 0.105.0, keel-workflow 0.93.0.

## The ask, as the operator gave it

Assess keel's underlying design (the gates, how much context is kept and passed between sessions),
judge whether it still makes sense or should be redesigned, with token efficiency an explicit aim;
then two new features: support for AI models other than Claude (Claude the default; Grok, Gemini,
ChatGPT and open-source models allowed), and use by voice from a phone, with keel running elsewhere
on the subscription account and audio sent back when something needs attention. Order asked for:
optimising and debt removal first, then the features.

## What was measured

Measured: `keel-state.ps1 status`, `order` and `tree` (exit 0 each): 5 unfinished workstreams after
this session's registration, in the order W109, W107, W94, W95, W100; W107.2 is the operator's own
trial of the dashboard; W100 ("The skills sized to their readers, with the rules for checks and
controls weighed in") is planned, unstarted, and holds eleven confirmed reports by
`record/W101/W101.1-triage.md` (S0174, S0176, S0177, S0179, S0180, S0181, S0182, S0190, S0202, S0207,
S0209). Sizes by `wc -c`: the eleven `SKILL.md` files total 295,445 bytes, of which
`keel-orchestrator/SKILL.md` is 97,944, `keel-plan-workstream` 43,405, `keel-run-phase` 40,064 and
`keel-close-workstream` 26,872; the twelve templates and one reference file total 84,283
(corrected after verify round 1; first written as thirteen and 84,282);
`DESIGN-CHARTER.md` is 46,947, `CONTRIBUTING.md` 17,785, `CLAUDE.md` with the two rule files 30,163.
`keel-state.ps1` is 644,749 bytes and 10,824 lines, one file; the sixteen `scripts/test-*.ps1`
suites total about 1.85 MB. Per-phase artifacts under `progress/phases/*/artifacts`: 46 phases,
2,482,750 bytes of markdown, median 47,443 per phase, largest 185,639. Plan documents: 12 specs
totalling 614,530 bytes, 31 phase prompts totalling 424,578 bytes, 16 handoffs totalling 21,811.
Session cost records under `%USERPROFILE%\.keel\dashboard\sessions\keel` (48 records, read by a
script that printed totals only): list-price total 984.35 US dollars, main sessions 625.48,
subagents 358.87 (36 percent); tokens: cache reads 2,054.0 million, cache writes 57.1 million, output
10.05 million, fresh input 22,618; cache reads are 96.8 percent of all tokens; median session cost
19.28; median peak context 364 thousand tokens; 16 of 48 sessions compacted at least once, 31
compactions in all; the 37 sessions that recorded six or more gates have a median cost of 21.26 and
a median of 262 model responses. The wrapper refuses PowerShell 7 (`$PSVersionTable.PSEdition -eq
'Core'` exits before anything is read). The dashboard runner starts Claude with `claude.exe -p
--input-format stream-json --output-format stream-json --permission-prompt-tool stdio`, and the
dashboard server listens on `127.0.0.1` alone behind a per-start key. Repo hooks in
`.claude/settings.json`: three `PreToolUse` commands, one `PostToolUse`, one `SessionStart`; no
plugin ships a hook file (`find plugins -name hooks.json` returned nothing; control: the same `find`
for `plugin.json` returned three).

Not read: the session transcripts themselves, so what fills a 364-thousand-token context (skill
text, tool output, subagent reports) is not yet known, and is put to an advisor at the next gate;
the state of other AI coding tools and of remote or voice access to Claude Code as of this date,
which this session cannot know from memory and puts to advisors; the frozen private records before
2026-12-01, which hold keel's earlier cost and design history and which nothing reads any more; the
other keel projects on this machine, whose session records were not opened, so every figure above is
keel's own work on keel.
