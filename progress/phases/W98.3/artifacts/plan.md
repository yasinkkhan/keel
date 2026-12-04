# W98.3 - plan

Phase: the commit gate measures a plugin's bump from the last release and lists non-ASCII names as
they are; sections 7 (staged limb) and 13 run alone under section-only switches; a thirteenth suite
holds both and runs at `-Strict`; the suite count in prose made true; the workflow's checkout on
`actions/checkout@v7`. Spec section 5, phase W98.3; decisions D5-D8.

## Changes

### 1. `scripts/check-suite-docs.ps1`

1. **Header** (lines 12-21): `-PushGate` and `-Strict` say "thirteen suites"; two entries added
   beside `-HistoryOnly`:
   - `-VersionBumpOnly` - run section 7's staged limb and the verdict only, with `-CommitGate`;
     used by `scripts/test-commit-gate.ps1` against a scratch repository. The hooks never pass it.
   - `-LineEndingsOnly` - run section 13 and the verdict only, with or without `-CommitGate`; used
     by the same suite. The hooks never pass it.
   `param(...)` gains `[switch]$VersionBumpOnly, [switch]$LineEndingsOnly`.
2. **`Get-StagedFiles`** (line 67): lists through `Invoke-GitText @('diff', '--cached',
   '--name-only')`, so `core.quotePath=false` and UTF-8 decoding; on a non-zero git exit it returns
   an empty list, as its `catch` does today.
3. **`Get-EolPinSet`** (line 106): each batch's `check-attr eol` runs through `Invoke-GitText`; a
   non-zero exit returns `$null` ("git could not answer"), as a throw does today. The parse of each
   output line is unchanged.
4. **`Invoke-GitText`'s comment** (lines 146-147): names the staged list and section 13 among its
   users, beside the records helper and sections 16, 18 and 25.
5. **Section 7's staged limb becomes `Invoke-VersionBumpCheck`**, defined ahead of section 1 (after
   `Invoke-UserPathCheck`, before `Write-Verdict`), with its reasoning comment; section 7's place
   keeps its header and calls it under `if ($CommitGate)`. The body:
   - the staged list, the `plugins/*` filter and the existing ran line
     (`staged: <n> path(s) staged, <m> of them under plugins/`) as today; the CHANGELOG problem
     (line 1066 text) as today;
   - **the release baseline**, read once when a plugin change is staged, by a helper returning the
     tag or an empty string and setting a script-scope note: HEAD's marketplace version from `git
     show HEAD:.claude-plugin/marketplace.json`; if `git rev-parse -q --verify refs/tags/v<version>`
     finds the tag, the version is released and there is no baseline; otherwise the baseline is `git
     describe --tags --abbrev=0 --match 'v*' HEAD`, or none when that fails (no `v*` tag reachable,
     or no HEAD). All through `Invoke-GitText`;
   - for each touched plugin: with a baseline, its `version` at HEAD and at the baseline, each from
     `git show <ref>:plugins/<name>/.claude-plugin/plugin.json` (empty when absent or unparseable);
     the plugin counts as bumped since the release when its HEAD version is non-empty and differs
     from its baseline version (an absent baseline version included). A bumped plugin owes neither
     manifest; any other plugin owes both, with the two problem texts of lines 1073 and 1076
     unchanged word for word;
   - one further ran line whenever a plugin change is staged, saying which rule applied:
     `version bump: HEAD's marketplace version <v> is tagged v<v> (released), so each changed plugin
     owes a bump`, or `version bump: no v* tag reachable from HEAD, so each changed plugin owes a
     bump`, or `version bump: HEAD's marketplace version <v> is not tagged; measured from <tag>,
     bumped since it and owing no manifest again: <list or none>`. A HEAD with no readable
     marketplace version reads as no baseline, saying so.
6. **Section 13 becomes `Invoke-LineEndingCheck`**, defined ahead of section 1 beside the other,
   with its reasoning comment moved with it; section 13's place keeps its header and a pointer, and
   calls it at every gate as today. The tracked list (line 1662) comes from `Invoke-GitText
   @('ls-files')`, `$null` on a non-zero exit (the existing "could not list" problem); the staged list
   from `Get-StagedFiles` as today. Every other line of the body is unchanged.
7. **The two `-...Only` exits**, after `-UserPathsOnly`'s (line 872): `-VersionBumpOnly` calls
   `Invoke-VersionBumpCheck` under `-CommitGate`, or without it adds the problem `staged:
   -VersionBumpOnly runs section 7's staged limb, which reads only what is staged; pass -CommitGate
   with it. Nothing was checked.`; then `Write-Verdict`. `-LineEndingsOnly` calls
   `Invoke-LineEndingCheck`, then `Write-Verdict`.
8. **A new section 28**, after section 26 and before the `-PushGate` skip line: runs
   `scripts/test-commit-gate.ps1` at `-Strict` only, in section 26's exact shape: missing file a
   problem; non-zero exit a problem relaying the suite's lines; summary parsed with
   `'^test-commit-gate:\s+(\d+)\s+case\(s\),\s+(\d+)\s+failure\(s\)'`; an unparseable summary a
   problem, never a zero; the ran line `commit gate suite: <n> case(s), <m> failure(s)
   (scripts/test-commit-gate.ps1)`. Its comment names it the thirteenth sibling and declares the
   coupling to the suite's summary wording.
9. **The count lines**: the skip-line comment (2359) lists "The thirteen suite sections above (9,
   11, 14, 15, 17, 19, 20, 21, 22, 23, 24, 26 and 28)"; the skip ran line (2363) says "the thirteen
   suites"; section 27's comment and three problem texts (2368, 2393, 2456, 2459) say "the suites",
   with no number - a count is kept only in this file's header and beside the list it counts.

### 2. `scripts/test-commit-gate.ps1` (new, CRLF as `.gitattributes` pins `*.ps1`)

Follows `CONTRIBUTING.md` "Writing a suite" and the shape of `scripts/test-history-ids.ps1`.
Parameters `-AgainstValidator <path>`, `-Quiet`, `-List`; every local `Cg`-prefixed. ASCII only:
the accented letter is built from `[char]0xE9`. No record id appears in it.

- **Isolation:** scratch root under `[IO.Path]::GetTempPath()`, refused unless it resolves inside it;
  `USERPROFILE` and `HOME` set to `<root>\home`, `GIT_CONFIG_GLOBAL` to an empty file there,
  `GIT_CONFIG_NOSYSTEM=1`; the hook's `GIT_` variables cleared (the eight the history suite clears);
  a fake `gh.cmd` first on `PATH` that prints a refusal and exits 99; refuses unless git resolves the
  scratch repository as its own top level. The validator is copied, untracked, to
  `<root>\repo\scripts\check-suite-docs.ps1`; `core.autocrlf false` and no `core.quotePath` in the
  scratch repo, so git quotes a non-ASCII name as it does by default.
- **Child calls:** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <copy> <switches>`, with
  `[Console]::OutputEncoding` set to UTF-8 around the call and restored; output split into lines.
  Rows match a whole printed line (`  FAIL  <problem text>` or `  ran   <ran text>`), built from the
  section's own wording; a failing row prints the exit code and the lines it looked for.
- **Fixture:** `.gitattributes` (`*.md text eol=lf`, `*.json text eol=lf`); marketplace version
  `1.0.0` listing `keel-a` and `keel-b` at `0.1.0`; each plugin's `plugin.json` and `notes.md`;
  `CHANGELOG.md`; `README.md`. Committed and tagged `v1.0.0` (released). A second commit bumps `keel-a`
  to `0.2.0` (its `plugin.json` and the marketplace entry, marketplace version `1.1.0`, a CHANGELOG
  heading), untagged (unreleased). A branch marks each state for `reset --hard`.
- **Row names say which may pass on the old rules.** "The old rules" are section 7's staged limb and
  section 13 as they stand at `12c2368`, reached through the two new switches. The validator at
  `12c2368` itself has neither switch, so every row of this suite fails there on parameter binding,
  harness rows included, and that run separates nothing. Five prefixes:
  - `CASE-` - its verdict differs under the old rules; it must fail there.
  - `CONTROL-` - the same input as one `CASE-` row with the one thing changed that must flip the
    verdict (refused against exit 0). A `CASE-` row and its `CONTROL-` are emitted by one helper, with
    a third row, `DIFFER-<case>`, asserting their exit codes differ (one zero, one not). Only such
    pairs go through the helper.
  - `KEEP-` - behaviour the repair must not change; it passes under the old rules too.
  - `NAME-` - a `CASE-` row's input with an ASCII name in place of the accented one; it shares the
    case's verdict, on the old rules and the new, and is never paired.
  - `HARNESS-` - the suite reaches the mechanism.
- **Rows:**
  - `HARNESS-scratch-writes-land-in-scratch-home`: the scratch repo's top level is under the scratch
    root, `USERPROFILE` resolves under it, the base commit exists there and `git cat-file -e` of it
    in this repository fails.
  - `HARNESS-version-bump-copy-runs`: a staged README change, `-CommitGate -VersionBumpOnly`: exit 0
    and the ran line `staged: 1 path(s) staged, 0 of them under plugins/`.
  - `HARNESS-line-endings-copy-runs`: the base tree, `-LineEndingsOnly`: exit 0 and the tracked ran
    line with every tracked `.md` and `.json` file checked and `.gitattributes`, which no pin covers,
    skipped - both numbers counted from the fixture's own file list, never written as literals.
  - Released state (HEAD is the `v1.0.0` commit), `-CommitGate -VersionBumpOnly`:
    - (a) `KEEP-released-plugin-change-refused`: `keel-a/notes.md` and `CHANGELOG.md` staged:
      non-zero, both bump lines for `keel-a` (the texts at lines 1073 and 1076), no CHANGELOG line,
      the "released" ran line.
    - (f) `KEEP-released-bump-staged-passes`: the same with both manifests bumped and staged: exit 0.
    - `CASE-released-accented-plugin-file-refused`: a new `plugins/keel-a/café.md` and `CHANGELOG.md`
      staged: non-zero, both `keel-a` bump lines, and `staged: 2 path(s) staged, 1 of them under
      plugins/` (W98.3-C2's last sentence). Its `CONTROL-released-accented-plugin-file-bump-staged-passes`:
      the same file with both manifests bumped and staged: exit 0. Its
      `NAME-released-ascii-plugin-file-refused`: `cafe.md`, refused the same way.
    - `KEEP-released-version-plugin-differs-refused` (D5's released limb): from `v1.0.0`, a commit
      bumping `keel-a` to `0.2.0` in its `plugin.json` and its marketplace entry, with the marketplace
      version left at `1.0.0` (tagged, on HEAD's history, not HEAD); then `keel-a/notes.md` and
      `CHANGELOG.md` staged: non-zero, both `keel-a` bump lines, the "released" ran line. Without the
      tag test it would pass, since `keel-a` differs from the newest tag.
  - Unreleased state (a commit after `v1.0.0` bumps `keel-a` to `0.2.0`, marketplace `1.1.0`):
    - (b) `CASE-unreleased-bumped-plugin-change-passes`: `keel-a/notes.md` and `CHANGELOG.md` staged:
      exit 0, no `FAIL` line, the "measured from v1.0.0 ... keel-a" ran line. Its
      `CONTROL-unreleased-unbumped-plugin-refused` (d): `keel-b/notes.md` and `CHANGELOG.md` staged:
      non-zero, both `keel-b` bump lines, no `keel-a` line.
    - (c) `KEEP-unreleased-no-changelog-refused`: `keel-a/notes.md` alone: non-zero and the CHANGELOG
      line. It asserts nothing about bump lines, so it holds on either rule.
    - (e) `KEEP-no-tag-reachable-refused`: tag `v1.0.0` deleted, (b)'s staging: non-zero, both `keel-a`
      bump lines, the "no v* tag reachable" ran line; the tag restored after.
    - `CASE-unreleased-accented-plugin-file-seen-passes`: a new `plugins/keel-a/café.md` and
      `CHANGELOG.md` staged: exit 0 and `staged: 2 path(s) staged, 1 of them under plugins/` (the old
      rules print `0 of them`).
    - `CASE-unreleased-plugin-new-since-release-passes`: a committed `keel-c` (no `plugin.json` at the
      tag), its `notes.md` and `CHANGELOG.md` staged: exit 0.
  - `-LineEndingsOnly`:
    - `CASE-staged-accented-crlf-refused` (`-CommitGate`): `café.md` with CRLF staged new: the problem
      line naming `café.md` with `2 carriage return(s)`, and the ran line `1 staged file(s) ...
      checked ..., 0 skipped`. Its `CONTROL-staged-accented-lf-passes`: `café.md` with LF staged: exit
      0 and the same ran line. Its `NAME-staged-ascii-crlf-refused`: `cafe.md` with CRLF, refused.
    - `CASE-tracked-accented-crlf-refused` (no `-CommitGate`): `café.md` committed with LF, CRLF in the
      working tree: the problem line, and the tracked ran line with the fixture's pinned tracked files
      checked and `.gitattributes` skipped (both counted, as above; 1 skipped, never 0). Its
      `CONTROL-tracked-accented-lf-passes`: LF in the working tree: exit 0 and the same ran line. Its
      `NAME-tracked-ascii-crlf-refused`.
  - The summary line `test-commit-gate: <n> case(s), <m> failure(s).`; exit 0 only with 0 failures.
- **Which rows each mutation must fail**, predicted here and compared with the runs (Order, step 2);
  any difference is reported as found, never fitted:

  | Mutation of a scratch copy | Rows that must fail, and no others |
  |---|---|
  | M1 - the baseline helper always returns none | `CASE-unreleased-bumped-plugin-change-passes`, `DIFFER-unreleased-bumped-plugin-change-passes`, `CASE-unreleased-accented-plugin-file-seen-passes`, `CASE-unreleased-plugin-new-since-release-passes` |
  | M2 - `Get-StagedFiles` back to plain `git diff --cached --name-only` | `CASE-released-accented-plugin-file-refused`, `DIFFER-released-accented-plugin-file-refused`, `CASE-unreleased-accented-plugin-file-seen-passes`, `CASE-staged-accented-crlf-refused`, `CONTROL-staged-accented-lf-passes`, `DIFFER-staged-accented-crlf-refused` |
  | M3 - section 13's tracked list back to plain `git ls-files` | `CASE-tracked-accented-crlf-refused`, `CONTROL-tracked-accented-lf-passes`, `DIFFER-tracked-accented-crlf-refused` |
  | M4 - `Get-EolPinSet` back to plain `git check-attr` | the six rows of M2's and M3's line-ending pairs: `CASE-`, `CONTROL-` and `DIFFER-` of `staged-accented-crlf` and `tracked-accented-crlf` |
  | M5 - the tag test removed (a tagged HEAD version no longer means released) | `KEEP-released-version-plugin-differs-refused` |

  The table goes into the suite's header as what each limb's rows are, and into the patch notes.
- **Header:** what it covers, how it reaches the sections alone, isolation, and what it does not
  cover: an annotated tag, a `v*` tag not on HEAD's history, a name git still quotes under
  `core.quotePath=false` (a quote, a backslash or a control character), section 7's changelog
  limbs 7a-7c, and the push gate (section 13 takes the same tracked path at `-PushGate` and
  `-Strict`).

### 3. Prose that counts the suites, or states the bump rule

- `.githooks/pre-push` line 2: "every check except the suites, which run on GitHub (...)".
- `.github/workflows/suites.yml` line 1: "The suites under scripts/ (...)"; line 35:
  `- uses: actions/checkout@v7`, `fetch-depth: 0` kept.
- `scripts/keel-release.ps1` line 21 "(the suites, check-suite-docs.ps1" and line 154 "The suites
  take about an hour".
- `CONTRIBUTING.md`: lines 33, 101, 102, 109 drop the number ("the suites", "all the suites");
  step 4 (lines 29-31) says the bump is owed unless the plugin is already bumped since the last
  release while the marketplace version is not yet tagged (no "once per release", which claims more:
  a plugin bumped after a release under a still-tagged marketplace version owes another); lines 38-39 replaced by the rule as
  section 7 now applies it (measured from the newest `v*` tag; a plugin already bumped since it, while
  HEAD's marketplace version is untagged, needs no second bump and no manifest staged, CHANGELOG still
  staged; otherwise both manifests); line 56 "Fold, don't stack" computes the bump against the last
  release. No phrase "last committed version" remains.

### 4. Records (not product)

`changes-keel.patch` at gate 4, taken with the new suite added with `git add -N` so the patch
carries it; the wrapper's implement contract for an agent phase with a declared repo. The spec's
section 4 row also lists "the phase's act log" under "Answer lands", so an `act-log.md` is written
beside the patch too (`Done by: claude`, `Done on:`, `Produced:` naming every product file, and the
mutation runs with their results), which the wrapper accepts as an extra file.

## Order

1. Validator changes 1-9; run `-CommitGate` with nothing staged and `-PushGate` once to see the
   ordinary path unchanged in shape (every section's ran line present).
2. The suite; run it; then the five mutations M1-M5 of a scratch copy of the validator, each run
   through `-AgainstValidator`, compared row by row with the table under "Which rows each mutation
   must fail". The runs and any difference from the table go into `act-log.md` for the verifier; a
   difference is investigated and reported, never removed by weakening a row.
3. Section 28 and the count lines; CONTRIBUTING; workflow; release script; pre-push.
4. Byte checks: the new `.ps1` CRLF (CRLF pairs = LF count, no lone CR); every edited file's
   terminators against its pin; ASCII for every `.ps1`.
5. `check-suite-docs.ps1 -CommitGate` with the phase's product paths staged; then the patch.

## Checks

W98.3-C1 to W98.3-C8, verbatim in the spec's section 5 and the phase prompt; C7's commit half and C8
are `post-enact`. No check is amended by this plan.

## Risks

- Moving section 13 into a function could change a variable's scope: investigated, no variable it
  sets is read after it (investigation item 1).
- A GitHub runner whose console code page lacks `é`: the suite sets UTF-8 around each child call;
  answered by the run (W98.3-C8).
- `actions/checkout@v7` behaving differently: the GitHub run answers it; if it cannot be made to pass,
  hand back for a re-plan of D7 (spec).

## Plan review, round 1 (6 findings, all taken)

1. The tracked line-ending rows expected 0 skipped, where the fixture's `.gitattributes` is always
   skipped: they now assert the counted numbers, 1 skipped.
2. The mutation lists were incomplete (the pair rows, row (c) under M1, the staged control under
   M2): replaced by the table above, row by row, with M5 added; differences are reported, not fitted.
3. Name controls ran through the pair helper and shared their case's verdict, and the released
   accented case had no flipping control: rows renamed `CASE-`/`CONTROL-`/`KEEP-`/`NAME-`/`HARNESS-`,
   only true pairs through the helper, a bump-staged control added, and "the old rules" defined (the
   validator at `12c2368` has no switch, so it separates nothing).
4. D5's released limb decided no row: `KEEP-released-version-plugin-differs-refused` added, and M5.
5. CONTRIBUTING step 4's "once per release" claimed more than section 7: reworded to the rule itself.
6. The spec row lists an act log: `act-log.md` is written beside the patch.

## Verify round 1 (1 finding, in a measured fact)

The sentence above under "Row names say which may pass on the old rules" - that the validator at
`12c2368` fails every row "on parameter binding" - was never measured and is false: that validator's
`param()` block declares neither switch and takes an unknown one without complaint, running its
whole ordinary check. Re-taken 2026-12-04 by the suite with `-AgainstValidator` on
`git show 12c2368:scripts/check-suite-docs.ps1`: exit 1, 18 of 26 rows failed and 8 passed
(`HARNESS-scratch-writes-land-in-scratch-home`, `KEEP-released-plugin-change-refused`,
`NAME-released-ascii-plugin-file-refused`, `KEEP-released-version-plugin-differs-refused`,
`KEEP-unreleased-no-changelog-refused`, `KEEP-no-tag-reachable-refused`,
`NAME-staged-ascii-crlf-refused`, `NAME-tracked-ascii-crlf-refused`). The suite's header now says so;
the plan text above is left as written.
