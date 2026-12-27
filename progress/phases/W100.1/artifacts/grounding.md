# W100.1 grounding

Taken 2026-12-27 on this machine, at commit `a334d11`, working tree clean, `main` equal to `origin/main`
(`git ls-remote origin refs/heads/main` printed `a334d11`).

Measured: the state, the prompt's snapshot, the baseline figures and the two scripts they came from, the prices
file, the dashboard's session record, and what the commit check requires of the new files, as listed below.

**State.** `keel-state.ps1 status` exits 0 and names W100.1 next, with the brief
`plan/prompts/W100.1-prompt.md`; actor agent, owner p-3f0f, stage planned. No warning names this copy as behind
the remote, and no line reports unpushed commits. The hand-off `status` names is marked stale; it was written
for W100.0, which is delivered, so it is not followed.

**The prompt against the spec.** The prompt's block for this phase and its nine checks were read beside section
5 of `plan/workstreams/W100_what-every-session-carries-cut-down.md`. They agree; the spec is the authority.

**The baseline figures reproduce.** `ctx_measure.py` in
`%USERPROFILE%\.keel\projects\keel\phases\W109.1\scratch\`, run again today, wrote output that `cmp` finds
identical to `out.txt` beside it (exit 0), so the six transcripts are unchanged since the figures were taken.
From that output, for skill bodies loaded, carried, and the two state tool rows summed: W96.0 141,517, 0,
33,947; W98.1 141,427, 0, 43,215; W104.3 240,102, 211,230, 82,979; W108.1 179,947, 0, 132,186; W104.5 353,798,
243,584, 105,006; W105.1 256,249, 121,785, 125,451; compactions 0, 0, 2, 0, 2, 1. These are the figures section
1 of the spec gives. For W104.5 it printed main 61, sum 109 and `ctx_max=363680`, the three figures W100.1-C3
names.

**Every one of the six still splits at its gates.** `gate_probe.py` in
`%USERPROFILE%\.keel\projects\keel\phases\W100.0\scratch\` exited 0 and printed, for ground, investigate, plan,
implement, verify, human, enact, record: W96.0 1, 1, 1, 1, 2, 1, 1, 1; W98.1 1, 1, 1, 1, 6, 1, 1, 1; W104.3 1,
1, 1, 1, 2, 1, 1, 1; W108.1 1, 1, 1, 2, 2, 1, 1, 1; W104.5 1, 1, 1, 2, 1, 1, 1, 1; W105.1 1, 1, 1, 2, 1, 1, 1,
1; with `unparsed 0` and `other 0` on each of the six lines. A pattern that could not match prints eight zeros.

**The retention setting.** A script that prints only whether the key `cleanupPeriodDays` in
`%USERPROFILE%\.claude\settings.json` equals 90 printed `True`. The oldest baseline session started 2026-12-02.

**Python and tracked files.** `python --version` printed `Python 3.14.0`; `git ls-files '*.py' | wc -l` printed
0. Control: `ls scripts | wc -l` printed 23, all `.ps1`.

**The prices file** is `plugins/keel-surfaces/skills/keel-dashboard/prices.json`: 21 rate rows, US dollars per
million tokens, each with `input`, `cacheWrite5m`, `cacheWrite1h`, `cacheRead` and `output`; one model has two
rows split by prompt size (`promptUpTo`, `promptOver`); `webSearchPerThousand` is 10.

**The dashboard holds a cost for a baseline session.** `%USERPROFILE%\.keel\dashboard\sessions\keel\` holds 48
records. The one for W104.5's session has `total.cost`, `main.cost` and `subagents.cost`, with `total.responses`
109, `main.responses` 61 and `context.peak` 363,680. The other five records were not opened at this gate; the
investigation opens them.

**What the commit check requires of the new files** (`scripts/check-suite-docs.ps1`, read at its section
headers and in sections 4, 13 and 18):

- Section 18 refuses, in every tracked file outside the records paths, a workstream or phase id numbered 10 or
  more, a signal id, an issue number and a dated measurement. So the script and its fixture use a placeholder
  phase id with a single-digit workstream, and the fixture's sizes file carries no dated line.
- Sections 16 and 25 refuse a private name and a user folder path. The fixture's paths start at a made-up
  folder.
- Section 4 reads `.ps1` files only, so it does not require a `.py` file to be ASCII. The script is written
  ASCII anyway.
- Section 13 compares each file's terminators with its `eol` pin. `git check-attr eol` prints `unspecified`
  for a `.py` and a `.jsonl` path and `lf` for `.txt`, `.md` and `.json`. `core.autocrlf` is `true` here, so an
  unpinned text file is checked out with CRLF.
- Section 3's generated inventories are of the plugins; `scripts/gen-suite-docs.ps1` has no line that lists
  the files under `scripts/`, so a new script does not stale them. Unmeasured until the check is run on the
  tree with the new files in it; W100.1-C9 decides it.

Not read: the bodies of the six transcripts beyond what the two scripts count; the five other dashboard
records; `CONTRIBUTING.md` beyond its section headers and the lines naming a suite (this phase's spec asks for
a fixture and not a suite); the suites; sections of `check-suite-docs.ps1` other than those named. None of these
changes what the phase depends on, and the investigation reads what the plan needs from the first two.
