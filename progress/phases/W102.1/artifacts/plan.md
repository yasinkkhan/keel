# W102.1 plan - the plugins gate, section 6 and the suites' cache

Serves spec `plan/workstreams/W102_six-open-defects-fixed.md` section 5, phase W102.1 (D4, D5, D6,
D11, D13; bounded by D1, D10). Facts behind each change: `grounding.md` and `investigation.md` in
this folder. No file under `plugins/` changes; no release, version bump or CHANGELOG entry.

**Revision 3**, after plan review rounds 1 (8 findings) and 2 (6 findings); how each was answered is
under "Review round 1, answered" and "Review round 2, answered" at the end. The gate patterns below
were probed through the hook itself, a PreToolUse payload on stdin to a mirrored gate copy with no
charter read, by `~/.keel/projects/keel/phases/W102.1/scratch/hook-probe3.ps1` (61 commands, the
gate at `2cb800d` beside the revised copy).

## Changes

### 1. `scripts/keel-plugins-gate.ps1` (D4, D13)

**The two existing sed and perl patterns are kept exactly as they are, and a new pattern is added
beside each**; the git half of the git-or-patch limb is replaced. So nothing the gate at `2cb800d`
refuses stops being refused, and every new refusal comes from a new pattern whose reach is bounded.

| Limb | At `2cb800d` | After |
|---|---|---|
| sed | `'\bsed\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]'` | that line unchanged, and after it `'\bsed\b(?:[^|;&\r\n]|\\\r?\n)*?\s(?-i:-[bnrsuzE]*i|--i(?:n(?:-(?:p(?:l(?:a(?:c(?:e)?)?)?)?)?)?)?(?![\w-]))[^|;&]*?plugins[\\/]'` |
| perl | `'\bperl\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]'` | that line unchanged, and after it `'\bperl\b(?:[^|;&\r\n]|\\\r?\n)*?\s-(?-i:[acnpstuwlTUWX0-9]*i)[^|;&]*?plugins[\\/]'` |
| git half of the git-or-patch limb | `\b(?:git\s+apply|git\s+checkout|git\s+restore)\b` | `\bgit(?:\s+(?:-[Cc]|--(?:git-dir|work-tree|namespace|config-env|super-prefix|attr-source))\s+(?:"[^"]*"|''[^'']*''|[^\s"''|;&-][^\s|;&]*)|\s+-[^\s|;&]+)*\s+(?:apply|checkout|restore)\b` (in the file's single-quoted string, hence the doubled quotes) |

What each new pattern matches:

- **sed:** on the **same command line as `sed`** (no line break between them, unless the line break
  follows a backslash, which continues the line), a cluster of sed's argument-free short flags `b`,
  `n`, `r`, `s`, `u`, `z`, `E` ending in a lower-case `i` with any suffix after it (`-ibak`, `-Ei`,
  `-ni`, `-zi`, `-nri`), or `--in-place` or any prefix of it down to `--i`, ending at a space, `=` or
  the end (so `--include` and `--ignore-...` are not matched). The flag is matched case-sensitively,
  `(?-i:...)`, because the gate applies every pattern with case-insensitive `-match`.
- **perl:** on the same command line as `perl`, a cluster of perl's argument-free switches (`a`, `c`,
  `n`, `p`, `s`, `t`, `u`, `w`, `l`, `T`, `U`, `W`, `X`, digits) ending in a lower-case `i`
  (`-pi`, `-pi.bak`, `-pie`, `-spi`, `-api`, `-0777 -pi`). `-M` and `-I` take an attached argument
  and are not in the class, so `-MList::Util` and `-Ilib` are reads.
- **git:** any number of options between `git` and the verb. Only git's global options that take a
  separate argument (`-C`, `-c`, `--git-dir`, `--work-tree`, `--namespace`, `--config-env`,
  `--super-prefix`, `--attr-source`) consume the token after them; every other option token (such as
  `--no-pager`) consumes nothing. So the verb must be the first token that is neither an option nor
  such an argument: `git --no-pager log -S checkout` and `git log -S checkout` stay reads.

**Why the same-line restriction.** The old patterns let the span after `sed` run across line breaks,
deliberately (the comment above the list: a line break is usually a continuation). Round 2 measured
what that costs a cluster pattern: `grep -iE`, `grep -in` or `$x -is [string]` on a later line of a
command that starts with a `sed` read was refused. The new patterns stop at a line break that is not a
backslash continuation; the old ones keep their reach, so `grep -i` on a later line is refused exactly
as at `2cb800d` and no more.

The patch half of the git-or-patch limb, its lookbehinds and the character class `[^|;&]` are
unchanged, so `CONTROL-patch-wordprefix-flagless` (`sudo patch plugins/a`) stays at exit 0 (D4).

Comments in the gate brought in line:

- the known-gaps paragraph above `$WriteIntoPlugins` drops `sed -ibak`, `sed -Ei`, `sed --in-place`
  and `git -C <dir> checkout` (now refused) and keeps the rest;
- the paragraph beginning "The three git alternatives are two-token forms" is rewritten: the git
  half now allows options between `git` and its verb, needs whitespace after `git`, and still cannot
  match inside a filename;
- the sentence "THE BARE WORD IS ALSO NARROWED, and only that alternative; the git branch and the
  character class are untouched" is reworded so it is plainly about the noun rule's own change, not
  a statement that the git branch has never changed;
- a new paragraph above the list says what the two added patterns and the git half match, why the
  added patterns stop at a line break that is not a backslash continuation while the old ones do
  not, why their flag tokens are case-sensitive and restricted to argument-free flags, and which git
  options take an argument. Cost stated there: a `-i<suffix>` cluster inside a sed script's own text
  on the `sed` line (`sed -n 's/x -in y//p' plugins/a`) is refused.

### 2. `scripts/test-plugins-gate.ps1` (D4, D13)

A new **Group 10**, in `New-CaseSet` before the loop that stamps each row's folder, with a comment
saying what it pins, that each new refusal row fails against the gate at `2cb800d`, and that the
over-block rows are the measured ways the first two drafts of this repair went wrong:

- exit 2, one row each (20). New refusals (19): `sed -ibak`, `sed -Ei`, `sed -ni`, `sed -zi`,
  `sed -ui`, `sed -nri`, `sed --in-place`, `sed --in-place=.bak`, `sed --in` (each `'s/a/b/'
  plugins/a`); `sed` then a backslash line break then `  -ibak 's/a/b/' plugins/a`;
  `git -C . checkout plugins/a`, `git -c core.x=y checkout plugins/a`, `git -C . apply plugins/a`,
  `git -C . restore plugins/a`, `git --no-pager restore plugins/a`; `perl -pi -e 's/a/b/' plugins/a`,
  `perl -pi.bak -e 's/a/b/' plugins/a`, `perl -spi -e 's/a/b/' plugins/a`,
  `perl -api -e 's/a/b/' plugins/a`. Kept refusal (1): `sed -n 1,20p plan.md` then, on the next line,
  `grep -i foo plugins/` (refused at `2cb800d` by the old pattern; pins that the old pattern stays);
- exit 0, one row each (19). Reads: `sed -n 1,50p plugins/a`, `sed -E 's/a/b/' plugins/a`,
  `git -C . diff plugins/a`, `git -C . log plugins/a`, `perl -ne 'print' plugins/a`,
  `perl -MList::Util -ne 'print' plugins/a`, `perl -Ilib -ne 'print' plugins/a`,
  `git --no-pager log -S checkout -- plugins/a`, `git --no-pager log --grep restore -- plugins/a`.
  Over-block rows, each a read on a later line of a command starting with a `sed` or `perl` read
  (10): the wrapper call `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  "plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1" status` after
  `sed -n 1,20p plan.md`, and after `perl -ne 'print' plan.md`; `grep -rn --include='*.md' foo
  plugins/`; `git diff --ignore-all-space plugins/a`; `Get-Content -Tail 5 plugins/a` (after perl);
  `Get-ChildItem -Include *.md plugins/a`; `grep -iE foo plugins/keel-workflow/a.md`;
  `grep -in foo plugins/keel-workflow/a.md`; `grep -ri foo plugins/`;
  `if ($x -is [string]) { Get-Content plugins/a }`.

`hook-probe3.ps1` printed, through the hook, `old 0  new 2` for each of the 19 new refusals,
`old 2  new 2` for the kept one, and `old 0  new 0` for each of the 19 reads. Case count after:
168 + 39 = 207. No existing row is edited or removed.

### 3. `scripts/check-suite-docs.ps1` (D5, D11)

- Section 6's body moves into a function, `Invoke-ParamShadowCheck`, defined ahead of section 1 with
  the other section-alone functions; section 6's heading and reasoning stay where they are and call
  it. Its locals take an `sh` prefix (none of the validator's parameter names begins with `sh`).
- Inside it: one `Invoke-GitText @('ls-files')` call gives the tracked set (forward-slash paths,
  compared case-insensitively). For each `.ps1` not on a records path:
  `[System.Management.Automation.Language.Parser]::ParseFile`. Parse errors: a tracked file is a
  Problem, `<rel> does not parse: the PowerShell parser reports <n> error(s), the first at line <l>.
  Section 6 reads a script's parameters from the parser, so it cannot check this one; a script git
  tracks must parse.`; an untracked file is counted and skipped; if git could not list tracked
  files, D5 is followed as written: nothing is refused for parse errors, each such file is counted
  as skipped, and the `Ran` line adds `(git could not list tracked files, so none was refused for
  not parsing)`. No errors and no
  `ParamBlock`: skipped as today. Otherwise the names are the `ParamBlock`'s parameters' variable
  names; the line test that refuses (`'^\s*\$(\w+)\s*=[^=]'`, comment lines skipped) is unchanged.
- The Problem for a shadowing line names the parameter as declared as well as the local as written:
  `<rel> line <n>: assigns to $<local>, which is also the name of the parameter $<Param>. ...` with
  the rest of today's sentence. Nothing reads that text (`git grep -n 'also a parameter name'` finds
  only the line that prints it).
- The `Ran` line becomes `param shadowing: {0} .ps1 file(s) with a param() block scanned, {1}
  records path(s) left alone, {2} untracked file(s) that do not parse skipped`.
- A new switch `-ParamShadowOnly` in the `param(` block, documented in the header beside
  `-LineEndingsOnly`, and an `if ($ParamShadowOnly) { Invoke-ParamShadowCheck; Write-Verdict }`
  beside the other section-alone blocks.
- The comment beginning "The array's closing parenthesis stays off column 0" is rewritten: section 6
  reads parameters from the parser, so where that parenthesis stands no longer matters to it.
- Section 6's reasoning comment gains: the names come from the parser, and a tracked script that
  does not parse is refused rather than read as clean.
- Section 28's reasoning comment, and its two Problem texts ("Sections 7 and 13 ship with the suite
  that re-checks them", "Section 7's staged limb or section 13 does not behave as specified"), add
  section 6.

### 4. `scripts/test-commit-gate.ps1` (D5, D11)

New rows, run on the validator copy with `-ParamShadowOnly`, each writing its fixture under
`scripts/` in the scratch repository and removing it after; the expected `Ran` counts are computed
from the files present (the untracked validator copy is one scanned file). Section 6 names a file
with backslashes (`scripts\x.ps1`), as it does today.

| Row | Fixture | Wants |
|---|---|---|
| `HARNESS-param-shadow-copy-runs` | none | exit 0, `clean`, and a line beginning `  Ran param shadowing: 1 .ps1 file(s)` (a prefix check through a small helper, so the row holds under the old rules too, whose Ran line has no skipped count) |
| `CASE-oneline-param-no-shadow-passes` | `param([string]$Repos)`, `$a = 1`, `$list = @(`, `    'x'`, `)` at column 0, `$list = 2` | exit 0, `clean`, Ran line with 2 scanned |
| `CONTROL-oneline-param-shadow-refused` (paired through `Add-CgPair`, which adds `DIFFER-oneline-param-no-shadow-passes`) | the same with a line-start `$repos = 1` added | exit 1, the one shadowing FAIL line naming `$repos` and the parameter `$Repos`, and `1 problem(s).` |
| `KEEP-multiline-param-shadow-refused` | `param(` / `    [string]$Repos` / `)` / `$repos = 1` | exit 1 and `  1 problem(s).` only, so it passes under the old rules and the new (the FAIL line's wording differs between them) |
| `CASE-tracked-unparsable-refused` (paired through `Add-CgPair`, adding `DIFFER-tracked-unparsable-refused`) | `param([string]$Repos` with no `)`, `git add`ed | exit 1, the does-not-parse FAIL line naming the file |
| `CONTROL-untracked-unparsable-skipped` | the same file, not added | exit 0, `clean`, Ran line with `1 untracked file(s) that do not parse skipped` |

Results added: 6 rows + 2 `DIFFER-` = 8; case count after 26 + 8 = 34. The header: the opening line
says three limbs (section 6 added); "WHAT IT COVERS" gains section 6; "HOW ITS ROWS ARE NAMED"
extends "the old rules" to section 6 as it stood at `2cb800d`, reached through the same switch;
"HOW IT REACHES THE SECTIONS ALONE" gains `-ParamShadowOnly`; "WHICH ROWS EACH LIMB OWNS" gains a
line naming the rows that fail with section 6's `2cb800d` body put back into a copy (measured at
implement, with `-AgainstValidator` on such a copy, and stated only as measured).

### 5. The suites that move the user folder (D6)

On the line before each move of `USERPROFILE` into a scratch home in the suite's own process,
whether written `$env:USERPROFILE = ...` or `Set-EnvVar 'USERPROFILE' ...`, one line
`$env:PSModuleAnalysisCachePath = Join-Path <root> 'ModuleAnalysisCache'`, `<root>` the suite's
script-scope scratch root:

| Suite | Sites (at `2cb800d`) | `<root>` |
|---|---|---|
| test-commit-gate | main, 486 | `$script:CgRootFull` |
| test-concurrent-writes | main, 564 | `$scratchFull` |
| test-dispatch-check | `Invoke-DcK`, 108 | `$DcRoot` |
| test-items | `Invoke-ItK`, 100 | `$ItRoot` |
| test-ordered-plan | `Invoke-K`, 178; `Invoke-Hook`, 1506 | `$scratch` |
| test-private-names | `Invoke-PnCheck`, 122 | `$PnTempRootFull` |
| test-quarantine | `Invoke-Wrapper`, 91 (inside its `if` block, beside the move) | `$TqTempRoot` |
| test-rule-hooks | main, 266 | `$Scratch` |
| test-shared-progress | `Invoke-K`, 407; main, 791 | `$scratch` |
| test-signal-judgement | `Set-EnvVar` at 181 (`Invoke-Wrapper`), 382 and 2520 (`Invoke-WrapperRec`); `$env:` at 1839 | `$SjTempRoot` |
| test-outward-guard (D14) | `Set-EnvVar` at 205 (`Invoke-Wrapper`) and 285 | `$OgTempRoot` (script scope, line 880) |

Seventeen sites in eleven files. The sites were enumerated twice: `\$env:USERPROFILE\s*=`, and every
line naming `USERPROFILE` through `Set-`, `Env:` or `Environment` (`git grep -n -i 'USERPROFILE'`
filtered), which found the `Set-EnvVar` moves the first instrument cannot see, in
test-signal-judgement and test-outward-guard. The operator added test-outward-guard at this gate;
the spec records it as D14, which also amends W102.1-C5's text. A one-line comment at the first
site in each file says why.
Each root is checked at implement to be assigned before the site runs; where one is not, the
nearest scratch path that is is used and named in the act log.

### 6. Records

In `progress/phases/W102.1/artifacts/`: `changes-keel.patch` at implement, and `act-log.md` beside
it, since the spec's "Answer lands" names an act log (it lists each file changed, each suite run and
its summary line); `verify-report.md`; `enact-record.md`; and `delivery-record.md`, carrying
`Docs impact: none`, `Remaining phases`, C8's post-push answer and an answer to each item the verify
report notes. The spec's D14 row, written at this gate and not yet committed, is committed with
`reference/INDEX.md` rebuilt before implement starts, and is on the enact commit's path list either
way. No rules file changes: `.claude/rules/powershell-scripts.md`'s sentence on section 6
stays true (it names the top-level `param(` block and the line test, both unchanged).

## Checks (spec section 5 ids; the spec's text governs)

W102.1-C1 to C7 are run by a fresh verifier; C8 is `post-enact` and recorded INCONCLUSIVE at verify.

- **C1** - Group 10's twenty exit-2 rows, passing on the shipped gate: the nineteen new refusals
  (the shapes the check names, `sed -ni`, `-zi`, `-ui`, `-nri`, `--in`, the continued line,
  `git -C . apply`, `git -C . restore`, `git --no-pager restore`, and perl's `-pi.bak`, `-spi`,
  `-api`) fail under `-AgainstGate` on `git show 2cb800d:scripts/keel-plugins-gate.ps1`; the kept
  refusal (`grep -i foo plugins/` on the line after a sed read) passes there too.
- **C2** - Group 10's nineteen exit-0 rows; `test-plugins-gate.ps1` exit 0, 207 cases >= 168 + 30;
  the three patch rows among the passing. A widened pattern that catches a read fails one of them:
  the ten over-block rows, each a later-line read after a sed or perl read, are the measured form of
  that. The existing 168 rows already pass against the planned gate (a copy at
  `scratch\hp3-new`, `-AgainstGate`, 0 failures on both gates).
- **C3** - the CASE/CONTROL one-line pair and the KEEP multi-line row; the CONTROL row's FAIL line
  names the parameter `$Repos`.
- **C4** - the tracked/untracked unparsable pair; `check-suite-docs.ps1` over the repo prints its
  `param shadowing` line with no problem, over 18 files (investigation section 2).
- **C5**, as amended by D14 - the sites in the table; `git grep -l PSModuleAnalysisCachePath --
  'scripts/test-*.ps1'` gives the ten files of the `USERPROFILE` grep plus test-outward-guard, and
  each of the eleven sets the variable before every move into a scratch home.
- **C6** - every comment changed or added above, the section 6 comments the grep prints, section 28's
  prose, and the rules sentence.
- **C7**, its path list widened by D14 to include `scripts/test-outward-guard.ps1` - `git diff HEAD
  --name-only` stays inside the list; `test-commit-gate.ps1` exit 0;
  `check-suite-docs.ps1 -CommitGate` with the phase's files staged exits 0.
- **C8** - after the push: `git ls-remote origin refs/heads/main` and GitHub's `suites.yml` run.

Before verify, this session also runs each changed suite once (each must exit 0 with 0 failures),
since `-Strict` on GitHub runs them all.

## Order

0. Commit the spec's D14 row with the index rebuilt.
1. Gate and its rows; run `test-plugins-gate.ps1` and the `-AgainstGate` comparison.
2. Section 6 function, message, switch and comments, section 28's prose; its rows; run
   `test-commit-gate.ps1`, then the limb-undone comparison for the header line.
3. The suites; run each.
4. Count line-ending bytes on every changed `.ps1` (CRLF pin), repair any that went LF.
5. `git diff > changes-keel.patch` into the phase folder, and `act-log.md`.

## The enact step

Commit the phase's files by path and push `main`; read GitHub's run of `suites.yml` for that commit.
Reversible: partial. Observable: yes.

## Review round 1, answered

1. **sed limb over-blocks reads** (defect, measured): flag tokens made case-sensitive and restricted
   to each tool's argument-free flags; `--i` restricted to prefixes of `--in-place`; nine over-block
   rows added, each `new 0` in `pattern-probe2.ps1`, including the reviewer's wrapper-after-sed case.
2. **test-signal-judgement's `Set-EnvVar` moves** (defect, measured): sites 181, 382 and 2520 added;
   the enumeration now uses a second instrument.
3. **test-outward-guard** (escalate): put to the operator, who chose to add it ("proceed with
   recommendation", 2026-12-08); spec D14 records it and amends W102.1-C5.
4. **Case count** (defect): 34, not 35.
5. **Stale prose about the commit-gate suite** (gap): section 28's comment and Problem texts, the
   suite's opening line and its "old rules" definition added to the changes.
6. **"the git branch ... untouched"** (gap): reworded.
7. **C3's "naming Repos"** (defect): the Problem names the declared parameter too, so the row asserts
   `$Repos` in the line.
8. **Act log and delivery record** (defect): both scheduled under Records.

## Review round 2, answered

1. **The cluster patterns crossed line breaks** (defect, measured): `grep -iE`, `grep -in` and `-is`
   on a later line were refused. The old sed and perl patterns stay as they are; the added patterns
   stop at a line break, allowing only a backslash continuation. Later-line rows for `grep -iE`,
   `grep -in`, `grep -ri` and `-is` added among the ten over-block rows, each `new 0` in
   `hook-probe3.ps1`, and a kept-refusal row pins that `grep -i` on a later line is still refused.
2. **`--no-pager` absorbed the git verb** (defect, measured): only `-C`, `-c` and the named long
   options take an argument in the git half; any other option is one token. Rows for
   `git --no-pager restore` (refused) and `git --no-pager log -S checkout` and `--grep restore`
   (allowed) added.
3. **Missing flags** (gap): sed `b`, `u`, `z` and perl `a`, `s` and the other argument-free flags
   added to the classes, with rows.
4. **KEEP and HARNESS rows failed under the old rules** (defect): the KEEP row asserts exit 1 and the
   problem count only; the HARNESS row checks a prefix of the Ran line.
5. **The spec's D14 row was uncommitted and off the commit list** (defect): committed with the index
   rebuilt as step 0 of the order, and on the enact path list.
6. **The git-failure fallback contradicted D5** (escalate, as the reviewer put it): resolved by
   conforming to D5 rather than asking, since D5 states the rule: a file whose tracking git cannot
   report is skipped and the `Ran` line says so; nothing is refused on that ground.

All 61 commands of `hook-probe3.ps1` behave as planned against a gate copy carrying these patterns
(`scratch\hp3-new`), which parses with 0 errors, and the existing 168 rows pass against it.
