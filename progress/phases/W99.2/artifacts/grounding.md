# W99.2 - grounding

Taken 2026-12-04 at `7325e9e` (`main`), before any change. The working-tree changes are this
phase's own `progress/phases/W99.2/` files. Brief: `plan/prompts/W99.2-prompt.md`; spec
`plan/workstreams/W99_the-state-tool-its-hooks-and-hand-offs-fixed.md` section 5, phase W99.2.
`DESIGN-CHARTER.md` read in full this session with the Read tool.

Measured:

- `keel-state.ps1 status`: exit 0, `next: W99.2` with `brief: plan/prompts/W99.2-prompt.md`; no
  unpushed or behind warning; `W95 waits on W94 (workstream PLANNED; open: W94.0 planned, owned by
  ...)`, the live shape the prompt names; the W99.0 handoff marked STALE (a brief exists, so none is
  owed).
- **The product is what W99.1 left.** `git diff --quiet 40a6007 HEAD -- plugins scripts
  CHANGELOG.md` exits 0; control `git diff --quiet b59fc7a HEAD -- scripts` exits 1 (W99.1 changed
  `test-signal-judgement.ps1`). `git log --oneline 40a6007..HEAD`: `7325e9e` only, a records commit.
  `git ls-remote origin refs/heads/main` equals `git rev-parse HEAD`, `7325e9e5...`.
- Wrapper anchors re-read with the Read tool at `7325e9e` (10155 lines): `function Test-BindExempt`
  2439 (exempts `reference/INDEX.md`, `plan/handoffs/*.md`, `plan/workstreams/<ws>_*.md`,
  `plan/prompts/<ws>.*-prompt.md`, `progress/*`; no `plan/epics/`); `function Get-NeedState` 3238,
  its comment "A phase added since the need counts as a revision; a hand-over's successor does not"
  at 3257-3258; `'record-verdict' {` 7673, record-gate branches at 7794 and 7820; `'close' {` 8151,
  its one line `$Ws closed. Run keel-close-workstream to route its friction.` at 8168. These match
  the prompt's anchors.
- Skills: `keel-plan-workstream/SKILL.md` lines 79-80 end "that phase's prompt is written after the
  needed work delivers, against what it actually produced."; `keel-run-phase/SKILL.md` line 545
  "Take the **next runnable phase in this workstream, by the spec's declared run order**";
  `grep -n -i prompt keel-close-workstream/SKILL.md` prints line 190 only, about `-Apply`.
- C5's broken output: `progress/closed/W93.json` holds a record-gate `bindingCheck` with count 1 and
  `(project):plan/epics/E3_one-public-repo.md (new since PASS)`, at 2026-12-02T11:47:13-05:00;
  `progress/nodes/W93.json` names `E3` as parent.
- **Baseline suite counts, for W99.2-C7**, at this commit (product = `40a6007`), each run whole from
  the unchanged tree, outputs under this machine's scratch folder for the phase, quoted whole in the
  addendum below when they finish. No product file is edited until both have finished, because each
  suite calls the working-tree wrapper live.

Not read:

- The bodies of the two suites beyond the NEEDS, KIND and BIND groups and their helpers: the new
  rows are added beside those, and C7 bounds the rest by case count and failures.
- `keel-index.ps1`, `keel-session-start.ps1` and the other suites: no change here reaches them (the
  new lines are printed by `record-verdict` and `close`, which the session-start hook does not run).
- The live project's W94 and W95 beyond `status`: W94.0 has not run, so nothing of its rows exists to
  read.

## Addendum - baseline counts

Both runs started at grounding from the unchanged tree at `7325e9e` and finished before the wrapper
was edited. The two suites, the three skills and `CHANGELOG.md` were edited after the ordered-plan run
had finished and while the shared-progress run was in its last groups: that suite had parsed its own
script at start, and it reads no skill or changelog (`grep -n -i "SKILL.md\|CHANGELOG"` over it
prints nothing), so only the wrapper, which each call reads live, had to wait. Summary lines, quoted whole, with the exit code each run's capture
recorded:

- `scripts/test-ordered-plan.ps1`: `test-ordered-plan: 124 case(s), 0 failure(s)` - `EXIT=0`.
- `scripts/test-shared-progress.ps1`: `test-shared-progress: 196 case(s), 0 failure(s), 0
  inconclusive` - `EXIT=0`.

`grep -c '^FAIL'` over both captures: 0 and 0. These are W99.2-C7's floors: 124 and 196.
