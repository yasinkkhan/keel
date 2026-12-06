# W99.3 - grounding

Taken 2026-12-06, on the working tree at `a29eddb` (W99.2's delivery commit), clean but for this
phase's own `progress/phases/W99.3/run.json`; `git ls-remote origin refs/heads/main` printed
`a29eddb753c7fc04f758465aa2fae232969c09cf`, so nothing unpushed.

Measured:

- **The prompt's anchors, re-taken** with `grep -n` over
  `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1` (10270 lines): `'init-project' {`
  5690; the shared form's `'project' { @('title', 'created', 'status') }` 820; the shared read
  `status = Get-Prop $spPs.Obj 'status' 'active'` 1209; `'share-progress' {` 5993; `'list' {` 6103,
  its comment "The field is written once - the literal 'active' in init-project" at 6147;
  `function Get-OrderDropLines` 3994. All as the prompt states. `grep -c "'concluded'"` printed 0
  and exited 1, and `grep -o concluded | wc -l` printed 0; the positive control for the same file
  and tool is every anchor above being found.
- **S0194's broken state, re-taken**: a loop reading `.status` from every
  `~/.keel/projects/*/state.json` printed `10 active`; the folder holds 11 projects, the eleventh
  being this one, which shares its progress and keeps only a `state.json.shared-*` snapshot.
- **S0199's broken state, re-taken in two scratch repos** (investigation, section 5): with
  `core.autocrlf true`, a 3-line CRLF patch under `progress/phases/W1.1/artifacts/` stored 0 CR LF
  pairs with no `.gitattributes`, and 3 under `progress/**/*.patch -text`. `git check-attr text`
  read `unspecified`, `auto` and `unset` for no attributes, `* text=auto` and the rule. This repo:
  `progress/phases/W99.2/artifacts/changes-keel.patch: text: unset`, from `.gitattributes` line 28,
  `*.patch -text`.
- **`gen-suite-docs.ps1` lists no verb**: `grep -o -iE "verb|init-project|set-goal-status|keel-state"`
  printed nothing, against 24 for `grep -o -i skill` in the same file.
- **Suite baselines on the unedited wrapper** (W99.3-C6's floor), each run to its end with its
  output kept under this machine's phase scratch folder, `baselines/`:
  - `test-shared-progress: 201 case(s), 0 failure(s), 0 inconclusive`, exit 0;
  - `test-ordered-plan: 134 case(s), 0 failure(s)`, exit 0;
  - `test-items: 67 case(s), 0 failure(s).`, exit 0;
  - `test-dispatch-check: 51 case(s), 0 failure(s).`, exit 0;
  - `test-concurrent-writes: 27 case(s), 0 failure(s), 0 inconclusive`, exit 0.
  The first two equal W99.2's verify-round figures quoted in the prompt. The last three were
  started after plan review round 1 asked for them, still before any wrapper edit.

Not read: the wrapper's other verb arms beyond `status`, `list`, `share-progress`,
`set-goal-status` and the shared-progress reader and form functions, because no other verb reads or
writes the project's `status`; the W99.4 prompt and its signals (out of scope); the suites other
than the five above, since only those call `share-progress` or build shared fixtures
(`grep -ln share-progress scripts/*.ps1`); GitHub's run of the previous push, which W99.2's record
already settled.
