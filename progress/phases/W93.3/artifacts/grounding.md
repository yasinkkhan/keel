# W93.3 - grounding

Taken 2026-12-03 at keel commit `bfa5504` (`main`, clean), keel-workflow 0.90.0, marketplace 0.98.0.

Measured:

- `keel-state.ps1 status` (exit 0): next W93.3, brief `plan/prompts/W93.3-prompt.md`; W95 waits on
  W93 and W94; "29 open signal(s) ... 1 NOT yet pushed". `tree` (exit 0): W93.0 to W93.2 delivered,
  W93.3 planned, owner p-3f0f.
- The signal store, a Python loop over `~/.keel/signals/*.json`: 187 records, PROMOTED 133, OPEN 29,
  REFILED 14, REJECTED 9, UNREPRODUCIBLE 2 - the prompt's snapshot holds. This phase's 15 are all
  OPEN; issues on `yasinkkhan/keel-records`: S0139 148, S0140 149, S0141 150, S0144 153, S0161 156,
  S0162 157, S0163 159, S0164 158, S0165 160, S0166 161, S0169 164, S0170 165, S0171 166, S0172 167;
  S0173 none. Kinds: 12 gap, S0165 friction, S0172 wrong-doc. Sightings: S0165 1 (posted), S0166 4
  (three with `commentUrl`, the fourth null). `~/.keel/signals-target.txt`: `yasinkkhan/keel-records`.
- Each of the 15 records read whole (title, detail, evidence, judgements, sightings) with a scratch
  dump script. Then each premise against the code at `bfa5504`:
  - S0139: `grep -n UNCONTROLLED scripts/test-outward-guard.ps1` printed 7 lines: three comments
    (448, 492, 678) and four rows, G1 451, G2 493, G7 679, G9 748, each `...-does-NOT-claim-gh-missing-UNCONTROLLED`.
    The header (lines 65-72) still gives the ground that `ProgramFiles` does not reach a child
    process; `Invoke-Wrapper` (lines 175-225) sets the variables in the suite and starts the wrapper
    as a child (`& $OgPwsh -NoProfile ... -File $OgStateWrapper`).
  - S0140: `scripts/keel-session-start.ps1` lines 16 and 22-27 unchanged in substance (re-points
    `core.hooksPath` at `.githooks` in the repo above its own folder); `scripts/test-signal-judgement.ps1`
    line 111 sets `$SjHook` to that script and line 317 runs it; `grep -n -i hookspath` over
    `scripts/test-*.ps1` and the validator: no save or restore (one comment, line 303, and one output
    filter in `test-ordered-plan.ps1` line 1277). `check-suite-docs.ps1` line 1786 runs the suite at
    `-Strict` only. `scripts/keel-release.ps1` no longer runs `-Strict`: its header, lines 21-24,
    reads GitHub's run of the suites, and its push runs the pre-push hook's `-PushGate` (line 37);
    `grep -n check-suite-docs scripts/keel-release.ps1` printed lines 21 and 37 only, both comments.
  - S0141: flattened search of the 23 `plugins/**/*.md` files (W93.2's `flat.py`, copied to this
    phase's scratch folder): `auto mode` 0, `auto-mode` 0, `name the acts` 0, `naming the acts` 0,
    `permission` 0, `form of reply` 0, `reply form` 0, `harness` 1 (actor-recipes.md, unrelated);
    control `positive control` 36 in 14 files.
  - S0144: the wrapper's `resolve-signal` arm (opens line 9510): a failed comment prints `NOT closed:
    the closing comment could not be posted` (line 9865), a failed close prints `NOT closed:` and the
    retry hint (9878-9879), and the arm ends `exit 0` (9888); `exit 99` appears at 8742 (signals-push)
    and 9113 (signals-relink); the header's line 39 reads `99  an outward act did not complete`.
  - S0161: `keel-plan-workstream/SKILL.md` lines 79-80: "its first phase carries the need, and that
    phase's prompt is written after the needed work delivers, against what it actually produced";
    Step 6 (line 427) writes the next runnable phase's prompt only; `keel-run-phase` gate 8 writes
    the next runnable phase in its own workstream; `grep -n -i prompt` over `keel-close-workstream/SKILL.md`:
    one line, 190, unrelated. Flattened search: `needs are met` 0, `now runnable` 0, `missing prompt` 0;
    `phase with no prompt` 2 hits, both `keel-orchestrator/SKILL.md`'s handoff table, which owes a
    handoff where the next item is a phase with no prompt.
  - S0162: the wrapper's `Resolve-Project` (line 620) returns `Slug = (Split-Path -Leaf $dir)` for the
    first folder holding `keel.json`; `grep -n -i -E "worktree|git-common-dir|common-dir"` over the
    wrapper: no line (exit 1); `keel-project/skills/keel-project-context/wrappers/keel-index.ps1`
    line 112 takes `Slug = (Split-Path -Leaf $dir)` and line 310 dates an entry by `LastWriteTime`;
    `grep -rn -i worktree plugins --include=*.md`: none.
  - S0163: the wrapper's verb list (no-argument run) holds no verb that concludes a project; `grep -n
    -i -E "concluded|conclude-project|close-project|archive-project|retire"` over it: none (exit 1);
    its comment at lines 6058-6063: the project-level `status` field is written once, `'active'` in
    `init-project`, "and by no other verb".
  - S0164: `check-suite-docs.ps1` section 7 (lines 1059-1080), at the commit gate: a staged
    `plugins/<p>` path requires that plugin's `plugin.json` and `marketplace.json` staged;
    `CONTRIBUTING.md` lines 38-39 and 56: the working tree is one increment above the last
    committed version ("Fold, don't stack"). Nothing compares against the last release tag.
  - S0165: the wrapper's need reader (lines 3256-3259): "A phase added since the need counts as a
    revision; a hand-over's successor does not" - no exception for a workstream still being
    planned. Instance in this project: commit `73a6740` (2026-12-02), "W95 needs re-declared after W93
    gained its phases", the need unchanged.
  - S0166: `Test-BindExempt` (wrapper line 2439) exempts `reference/INDEX.md`, `plan/handoffs/*.md`,
    `plan/workstreams/<ws>_*.md`, `plan/prompts/<ws>.*-prompt.md` and `progress/*` only. Instance in
    this project: `progress/phases/W93.0/gates/record/*.json` holds `bindingCheck` count 1, moved
    `(project):plan/epics/E3_one-public-repo.md (new since PASS)`, at 2026-12-02T11:47:13-05:00.
  - S0169: `CHANGELOG.md` 0.92.0 entry, its "Known limits, not a complete list" (line 304 on): names
    ignored files, line-ending-only changes, deep or hidden phase-folder files, commits of changes
    already there, the 2000-path cap, `progress/`; a flattened, lower-cased search of `CHANGELOG.md`:
    `created and removed` 0, `removes it` 0, `leaves no trace` 0, `within the window` 0, control
    `known limits` 6.
  - S0170: `grep -n -i gitattributes` over the wrapper: one line, 9647, a comment; the wrapper neither
    reads nor writes `.gitattributes`. This repo's own `.gitattributes` line 28: `*.patch -text`.
  - S0171: `check-suite-docs.ps1` section 13 lists with `git -C $RepoRoot ls-files` (line 1629), and
    at the commit gate with `Get-StagedFiles` (line 68: `git -C $RepoRoot diff --cached --name-only`),
    neither with `core.quotePath=false`, which the helper at line 171 uses. Reproduced in a scratch
    repo (machine-local scratch folder): `git ls-files` printed `"caf\303\251.md"`; `git check-attr eol`
    on that line printed `eol: unspecified`; `git -c core.quotePath=false ls-files` printed the name.
  - S0172: `CHANGELOG.md` line 121, in the 0.96.0 entry (lines 86-122): "one kept waiting more than 10
    seconds refuses at 89, writing nothing."; the 0.97.0 and 0.98.0 entries hold no correction (no
    line naming 89 or the code lock); `Get-ProjectPublicName` (wrapper line 5104) takes and releases
    the code-store lock once per project name, and may save a new code each time; the issue body
    calls it at 5286 and the sighting body at 5322; `Fail 89` at 518 appends `$(Get-WrittenNote)`.
  - S0173: `wc -l plugins/*/skills/*/SKILL.md`: keel-orchestrator 1264, total 4028 - the figures the
    signal gives; in the frozen records repo, `plan/workstreams/W91_...md` lines 155-156 and 532 leave
    the teaching-example question to this signal, outside W91. No later record takes it up (`grep -rl
    -i teaching plan record` in this repo: none).

Not read:

- Any live reproduction of S0139, S0140, S0144, S0162, S0165, S0166 or S0169 beyond the code and the
  two instances in this project's own records named above: each verdict rests on the code that
  produces the behaviour, and none of the 15 claims a behaviour the code reading cannot settle except
  S0141, whose harness behaviour is intermittent by its own account and cannot be produced on demand.
- The 14 signals S0174 to S0187 and W93.2's 15: not this phase's.
- Whether the 15 issues on `yasinkkhan/keel-records` are still open: read at investigate, with `gh`.
- The private-names list's entries, beyond running W93.2's checker script, which this phase reuses.
