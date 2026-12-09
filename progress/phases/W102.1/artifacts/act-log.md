# W102.1 act log

Done by: claude
Done on: 2026-12-08
Produced: `changes-keel.patch` (this folder; `git diff -- scripts .claude/rules`, 15 files), this log, and the
spec amendment committed before implement as `19cc570` (`plan/workstreams/W102_six-open-defects-fixed.md`
row D14, `reference/INDEX.md` rebuilt).

## Files changed (`git diff --name-only HEAD`, scripts and rules)

The list below is as implemented; the repair sections that follow change some of its counts, and
the round-6 repair adds a fifteenth file, `.claude/rules/powershell-scripts.md` (the section 6
sentence).

1. `scripts/keel-plugins-gate.ps1` - an added sed pattern and an added perl pattern beside the
   originals, which are unchanged; the git half of the git-or-patch limb now allows options between
   `git` and its verb; the known-gaps paragraph, the git paragraph, the "bare word is also narrowed"
   sentence and a new paragraph above `$WriteIntoPlugins`.
2. `scripts/test-plugins-gate.ps1` - Group 10: `$tenBlocked` (27 rows expecting exit 2, seven of
   them added in the repairs below) and `$tenAllowed` (22 rows expecting exit 0, three added).
3. `scripts/check-suite-docs.ps1` - `Invoke-ParamShadowCheck` (section 6's body, parameter names
   from the parser, a tracked script that does not parse refused), the `-ParamShadowOnly` switch, its
   header line and its section-alone block; section 6 now calls the function; the comment on the
   gate-wiring array's closing parenthesis rewritten; the `Invoke-GitText` comment names section 6;
   section 28's comment and both its Problem texts name section 6.
4. `scripts/test-commit-gate.ps1` - `Test-CgHasPrefix`; six section 6 rows and two `DIFFER-` rows;
   the header (three limbs, what it covers, the old rules, the coupling, the switches, which rows
   section 6's old body fails); the cache line before the move of `USERPROFILE`.
5. to 14. The cache line, `$env:PSModuleAnalysisCachePath = Join-Path <scratch root>
   'ModuleAnalysisCache'`, before every move of `USERPROFILE` into a scratch home, with a one-line
   comment at the first site: `test-concurrent-writes` (1 site), `test-dispatch-check` (1),
   `test-items` (1), `test-ordered-plan` (2), `test-private-names` (1), `test-quarantine` (1, its
   one-line `if` made a block), `test-rule-hooks` (1), `test-shared-progress` (2),
   `test-signal-judgement` (4: three `Set-EnvVar` and one `$env:`), `test-outward-guard` (2,
   `Set-EnvVar`). With `test-commit-gate`'s one: 17 sites in 11 files. Every root named in the plan
   was assigned at script scope before the site runs; none was substituted.

Nothing under `plugins/` changed; no release, version bump or CHANGELOG entry.

## Runs (each command's own exit code; output files under
`%USERPROFILE%\.keel\projects\keel\phases\W102.1\scratch\`)

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 207 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\scripts\keel-plugins-gate.ps1` (`git show 2cb800d:...`) | 0 | `named gate 19 failure(s).`, `FAILURE SETS DIFFER`, only under the named gate: the 19 new refusal rows of `$tenBlocked` |
| `test-commit-gate.ps1` | 0 | `test-commit-gate: 34 case(s), 0 failure(s).` |
| `test-commit-gate.ps1 -AgainstValidator <scratch>\old-section6\check-suite-docs.ps1` (built by `build-old-section6.ps1`: section 6's body at `2cb800d`, lines 1273-1298 there, put into `Invoke-ParamShadowCheck`) | 1 | `34 case(s), 6 failure(s).`: CASE-, CONTROL- and DIFFER- of `oneline-param` and of `tracked-unparsable` |
| `check-suite-docs.ps1 -ParamShadowOnly` | 0 | `param shadowing: 18 .ps1 file(s) with a param() block scanned, 2 records path(s) left alone, 0 untracked file(s) that do not parse skipped`, `clean` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` (ascii: 22 .ps1 files; history ids: 0 refused) |
| `test-concurrent-writes.ps1` | 0 | `27 case(s), 0 failure(s), 0 inconclusive` |
| `test-dispatch-check.ps1` | 0 | `51 case(s), 0 failure(s).` |
| `test-items.ps1` | 0 | `67 case(s), 0 failure(s).` |
| `test-ordered-plan.ps1` | 0 | `145 case(s), 0 failure(s)` |
| `test-private-names.ps1` | 0 | `77 case(s), 0 failure(s).` |
| `test-quarantine.ps1` | 0 | `7 case(s), 0 failure(s).` |
| `test-rule-hooks.ps1` | 0 | `99 case(s), 0 failure(s).` |
| `test-shared-progress.ps1` | 0 | `244 case(s), 0 failure(s), 0 inconclusive` |
| `test-signal-judgement.ps1` | 0 | `361 case(s), 0 failure(s).` |
| `test-outward-guard.ps1` | 0 | `46 case(s), 0 failure(s).` |

Line endings, after the last edit, for each of the 14 changed `.ps1` (pinned `eol=crlf`): line
feeds, CRLF pairs and carriage returns equal in every file (`tr -cd`, `xxd -p | grep -o 0d0a`).

## Repair after verify round 1 (iteration 3 of 3)

The verifier found W102.1-C6 false in two gate comments: they said the added sed and perl patterns
stop at a line break with no backslash before it, but the `\s` the flag must follow is itself a line
break, so a flag that starts the next line is matched. `nextline-probe.ps1` (scratch) measured, gate
at `2cb800d` then the live gate:

```
old 0  live 2  sed \ <NL> -ibak 's/a/b/' plugins/a
old 0  live 2  sed -n 1p a <NL> -ibak 's/a/b/' plugins/a
old 0  live 2  perl -ne 1 a <NL> -pi -e x plugins/a
old 0  live 0  sed -n 1p a <NL> foo -ibak plugins/a
old 0  live 0  sed -n 1p a <NL>  <NL> -ibak plugins/a
```

The first line is a real write (an unindented continuation), caught only because `\s` reaches the
line feed, so the pattern stays and the comments were corrected: the known-gaps paragraph now names a
flag two or more lines below the tool's name, or after another word on a later line; the paragraph
on the added patterns says a flag starting the next line is matched, why, and what it costs. Three
rows added to `$tenBlocked`: `sed-continued-unindented-ibak` (the write), `COST-flag-starts-next-line`
and `COST-cluster-in-sed-script` (the two over-blocks the comment names, pinned).

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 210 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\...` | 0 | `named gate 22 failure(s).`: the 19 rows above plus the three added |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |

Line endings of both files after the repair: line feeds, CRLF pairs and carriage returns equal
(351 in the gate, 1070 in the suite). `changes-keel.patch` rewritten after it.

## Repair after verify round 2 (iteration 4, the cap lifted by one round)

Verify round 2 (`verify-report-round2.md`) failed C6 and C7. The operator chose to allow one more
round and fix both ("proceed with recommendation", 2026-12-08; `lift-cap -Rounds 1`).

- **C6, the git half refused three reads.** The one-token option alternative also matched `-c` and
  `-C`, so their argument could be read as the verb, and `\b` after the verb matched before the `.`
  of a config key. Now `-C`, `-c` and the six long options that take an argument, written alone,
  are excluded from that alternative, and the verb must be followed by whitespace. The comment on
  the git half says so, and names the shape this releases that the original refused: a verb with no
  whitespace after it (`git checkout.sh plugins/x`, which git does not run as checkout).
- **C6, the continuation comment held for LF only.** What the flag must follow in the added sed and
  perl patterns is now `(?:\r?\n|\s)`, so an unindented continuation is caught with either line
  ending; the comment says LF or CRLF.
- **C7, the round-1 report held a full user-folder path** on its line beginning "All of these runs",
  which the commit check refuses (a user path, and a private-names entry inside it). The path's user
  folder is now written `%USERPROFILE%`; nothing else in the report changed. A case-folded count of
  every private-names entry over `progress/phases/W102.1` gave 0 hits, with a control file holding
  the list's first entry giving 1.
- Rows added: `sed-continued-crlf-unindented-ibak` (exit 2), `read-git-c-key-names-apply`,
  `read-git-c-key-names-checkout`, `read-git-C-dir-named-checkout` (exit 0).

`git-reads-probe2.ps1` (scratch), through the hook, gate at `2cb800d` then the live gate: all 15
write shapes `live 2` (git with `-C .`, `-c core.x=y`, `-C "my dir"`, mixed options, `--git-dir=x`,
`--git-dir x`, `--no-pager`, the four original forms, `bash -c` and `sh -c`, and the LF and CRLF
continuations); the eight reads (the three the verifier named, and `git --no-pager log -S checkout`,
`git -C . log`, `git log --grep restore`, `git -C restore log`, `git --work-tree apply status`, each
`... plugins/a`) all `old 0  live 0`; and `git checkout.sh plugins/a` printed `old 2  live 0`, the
release the comment names.

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 214 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\...` | 0 | `named gate 23 failure(s).`: the 22 above plus `sed-continued-crlf-unindented-ibak` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |

Line endings after the repair: equal counts of line feeds, CRLF pairs and carriage returns (356 in
the gate, 1074 in the suite); `verify-report-round1.md` holds no CRLF pair. `changes-keel.patch`
rewritten after it.

## Repair after verify round 3 (iteration 5, the cap lifted by a second round)

Verify round 3 (`verify-report-round3.md`) failed C6: the gate comment said the added perl pattern
refuses a cluster of perl's argument-free switches, and its class left out `-f`, `-g` and `-S`, so
`perl -fpi`, `-Spi` and `-gpi` on a plugins file passed (real writes; the gate at `2cb800d` passed
them too). The operator chose one more round ("proceed with recommendation", 2026-12-08;
`lift-cap -Rounds 1`).

- The perl class is now `a c f g h l n p s S t T u U v w W X` and the digits. The comment names
  exactly the letters each added pattern holds, which switches are left out and why (`-e -E -F -I
  -m -M -d -D -x -V` take an argument or other attached text; `-C`'s own letter list includes `i`),
  and that any letter outside the two lists is in neither pattern.
- The comment above `Invoke-ParamShadowCheck` said a file with parse errors "has no tree to read";
  the parser returns a tree, possibly partial. It now says the tree may be partial, so its
  parameters are not read from it and the file is never read as clean. Comment only.
- Rows added to `$tenBlocked`: `perl-bundle-fpi`, `perl-bundle-Spi`, `perl-bundle-gpi`.

`perl-flags-probe.ps1` (scratch), through the hook, gate at `2cb800d` then the live gate:
`perl -fpi`, `-Spi`, `-gpi` and `-wpi` each `old 0  live 2`; the reads `perl -Ci -ne`, `-0777 -ne`,
`-lne` and `-Mstrict -wnle` each `old 0  live 0`; `perl -vpi plugins/a` `old 0  live 2` (it prints
the version and writes nothing; `v` is one of the listed letters).

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 217 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\...` | 0 | `named gate 26 failure(s).`: the 23 above plus the three perl rows |
| `test-commit-gate.ps1` | 0 | `test-commit-gate: 34 case(s), 0 failure(s).` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |

Line endings after the repair: equal counts of line feeds, CRLF pairs and carriage returns (360 in
the gate, 1077 in the suite, 2718 in the validator). `changes-keel.patch` rewritten after it.

## Repair after verify round 4 (iteration 6, the cap lifted by a third round)

Verify round 4 (`verify-report-round4.md`) failed C6 on a gate comment saying the git half "cannot
match inside a filename" (`ls repo.git checkout plugins/a` and `cat bare.git restore plugins/a` are
refused, as at `2cb800d`), and noted that `--super-prefix` is rejected by this machine's git 2.48.1,
that `perl -Vpi` passes and is not among the known gaps, and that a PowerShell backtick continuation
passes. The operator chose one more round, with every changed comment sentence tested before it
("proceed with recommendation", 2026-12-08; `lift-cap -Rounds 1`). Comments only; no pattern and no
row changed.

- Gate, known gaps: names a flag on a later line unless it is the very first thing on the next line
  (indented on the next line, two or more lines below, or after another word), `perl -Vpi`, and a
  PowerShell backtick continuation.
- Gate, git paragraph: `git` inside a longer word is not matched; `git` ending a name followed by
  whitespace and a guarded verb is, as it was before.
- Gate, line-break paragraph: a flag that is the very first thing on the next line is matched; one
  indented on the next line is not.
- Gate, git options: `--super-prefix` is described as accepted by older git versions and rejected
  by newer ones.
- `test-plugins-gate.ps1`, Group 10's comment: the original patterns need ` -i` with no letter,
  digit or underscore after it (it had said "a token of its own", false of `-i.bak`); the
  over-block rows are described by what they guard, not as a history of earlier drafts.
- `test-commit-gate.ps1`: "those two switches" names them; the harness comment says no line of the
  validator copy starts with a closing parenthesis; the cache comment no longer states how the
  default cache path is derived.

### Claims tested before round 5

Every sentence the phase added or changed in a script comment was read against the code. Those a
payload can test were sent through the hook by `claims-probe.ps1` (scratch), the gate at `2cb800d`
then the live gate; all 34 printed `ok` (live exit as claimed):

| Claim | Want | Old | Live |
|---|---|---|---|
| known gap: flag two lines below | 0 | 0 | 0 |
| known gap: flag after another word on a later line | 0 | 0 | 0 |
| known gap: flag indented on the next line (sed, perl) | 0 | 0 | 0 |
| known gap: `perl -Vpi` | 0 | 0 | 0 |
| known gap: PowerShell backtick continuation | 0 | 0 | 0 |
| known gap: `sudo patch plugins/a` | 0 | 0 | 0 |
| `sed --i` refused; `sed --include` not | 2 / 0 | 0 / 0 | 2 / 0 |
| original `sed -i`, `perl -i.bak` still refused | 2 | 2 | 2 |
| `perl -0777 -pi` refused; `perl -Ilib -ne`, `perl -Ci -ne` reads | 2 / 0 / 0 | 0 / 0 / 0 | 2 / 0 / 0 |
| upper-case letters are not sed letters (`-Fi`) | 0 | 0 | 0 |
| continuation, unindented LF and CRLF, and indented | 2 | 0 | 2 |
| cost: flag first on the next line (sed LF, perl CRLF) | 2 | 0 | 2 |
| original pattern crosses lines (`grep -i`); added does not (`grep -iE`) | 2 / 0 | 2 / 0 | 2 / 0 |
| cost: cluster in sed script text | 2 | 0 | 2 |
| `ls repo.git checkout plugins/a` refused | 2 | 2 | 2 |
| `my-git-checkout`, `a.gitcheckout` not matched | 0 | 0 | 0 |
| `git -C .`, `--git-dir=x`, `--super-prefix x` before checkout | 2 | 0 | 2 |
| the three example reads | 0 | 0 | 0 |
| release: `git checkout.sh plugins/a` | 0 | 2 | 0 |
| original `git checkout HEAD -- plugins/a` | 2 | 2 | 2 |

Read against the code rather than sent: the gate applies each pattern with `-match`
(case-insensitive), in the loop over `$WriteIntoPlugins`; `git checkout.sh` printed `git:
'checkout.sh' is not a git command.`; the sed and perl letter lists were checked letter by letter
against GNU sed 4.9 and perl 5.38.2 by verify round 4.

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 217 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\...` | 0 | `named gate 26 failure(s).`, the same 26 rows |
| `test-commit-gate.ps1` | 0 | `test-commit-gate: 34 case(s), 0 failure(s).` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |

Line endings of all 14 changed `.ps1` after the repair: line feeds, CRLF pairs and carriage returns
equal in each. `changes-keel.patch` rewritten after it.

## Repair after verify round 5 (iteration 7, the cap lifted by a fourth round)

Verify round 5 (`verify-report-round5.md`) failed on a regression: `git checkout-index -f plugins/a`,
refused at `2cb800d`, passed the live gate, because the verb ended with `(?=\s)` (the round-2
repair) where the original `\b` matched before the hyphen. It also found two known-gap sentences
false: a flag suffixed `-i.bak` indented on the next line is refused by the original pattern, and a
flag first on the line after a PowerShell backtick continuation is refused. The operator chose one
more round ("proceed with recommendation", 2026-12-08; `lift-cap -Rounds 1`). `git help -a` lists
`apply`, `checkout`, `restore` and `checkout-index` as the subcommands starting with a guarded verb.

- Gate, git half: the verb ends with `\b`, as in the original alternatives, not `(?=\s)`. The
  escalation proposed `(?=[\s-])`; `\b` was chosen instead because it also keeps the original's
  refusal of a verb followed by a backtick continuation (`git checkout` then a backtick and a line
  break), which `(?=[\s-])` would release, and because with no option before the verb the git half
  is then the original one character for character, so nothing it refused can be released. The
  round-2 reads stay allowed because `-c` and `-C` now consume the next token, so a config key or a
  folder named like a verb never stands where the verb is matched. Cost: `git checkout.sh plugins/x`
  is refused again, as at `2cb800d`.
- Gate, git comment: the sentence naming the `checkout.sh` release is replaced by one saying the
  verb ends at a word boundary, that with no option the git half is the original one, and not to end
  the verb at whitespace because that releases `git checkout-index`.
- Gate, known gaps: the suffix gap names a suffix of a letter, digit or underscore (`-ibak`); a
  backtick continuation counts as no continuation, so a flag indented on the line after one passes.
- Gate, git options comment (round 5's minor point): the argument-taking options consume the next
  token, no longer "always": an argument starting with a hyphen is not taken, so the git half does
  not match then (`git -C -x checkout plugins/x` passes, as at `2cb800d`).
- `test-plugins-gate.ps1`, Group 10: `git-C-checkout-index` (exit 2, released at `2cb800d`) and
  `KEEP-git-checkout-index` (exit 2, refused at `2cb800d`, last); the header says the two KEEP- rows
  are the ones that do not fail under the old gate.

### Claims tested before round 6

`claims-probe.ps1` (scratch; the round-5 version kept as `claims-probe-r5.ps1`), through the hook,
the gate at `2cb800d` then the live gate: 51 rows, 51 `ok`, 0 `BAD`, counted from the output file
with `grep -c "^ok"` and `grep -c "^BAD"`. The 19 probe rows added (17) or changed (2: the backtick
row's label, and `git checkout.sh` now expected 2) for this round, some sharing a table line:

| Claim | Want | Old | Live |
|---|---|---|---|
| known gap: backtick continuation, flag indented on the next line | 0 | 0 | 0 |
| backtick continuation, flag first on the next line, refused | 2 | 0 | 2 |
| known gap: suffix of a digit (`-i1`), of an underscore (`-i_x`), indented next line | 0 | 0 | 0 |
| known gap: long (`--in-place`) and bundled (`-ni`) indented next line | 0 | 0 | 0 |
| `-i.bak`, `-i~` (sed) and `-i.bak` (perl) indented next line, refused | 2 | 2 | 2 |
| plain `-i` two lines below, refused | 2 | 2 | 2 |
| `git checkout.sh plugins/a`, refused as the original | 2 | 2 | 2 |
| `git checkout-index -f plugins/a`, refused as the original | 2 | 2 | 2 |
| `git -C . checkout-index -f plugins/a` | 2 | 0 | 2 |
| `git checkout`, a backtick and a line break, then `-- plugins/a` | 2 | 2 | 2 |
| `git apply-x plugins/a` | 2 | 2 | 2 |
| `git checkoutx plugins/a` | 0 | 0 | 0 |
| `git -C -x checkout plugins/a` (a hyphen argument is not taken) | 0 | 0 | 0 |
| `git -C "my dir" checkout plugins/a` | 2 | 0 | 2 |
| `git --work-tree w --no-pager checkout plugins/a` | 2 | 0 | 2 |

The other 32 rows are those of the round-4 table above, unchanged and `ok`.

A gate copy with the verb ending put back to `(?=\s)`, run as `-AgainstGate`: `named gate 2
failure(s).`, `git-C-checkout-index` and `KEEP-git-checkout-index`. A first attempt to build that
copy with `sed` made no change (the count of the mutated ending in the copy was 0), so its clean run
was discarded; the copy was rebuilt with a PowerShell string replace, which found the ending once.

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 219 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\...` | 0 | `named gate 27 failure(s).`: the 26 above plus `git-C-checkout-index` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |

Line endings after the repair: line feeds, CRLF pairs and carriage returns equal (371 in the gate,
1082 in the suite). The suite and the push check above were re-run after the last comment edit,
with the same summary lines. `changes-keel.patch` rewritten after it.

## Repair after verify round 6 (iteration 8, the cap lifted by a fifth round)

Verify round 6 (`verify-report-round6.md`) failed C6 on the section 6 sentence in
`.claude/rules/powershell-scripts.md`: a plain assignment whose value starts on the next line
(`$repos =`, then the value) is not refused, because the line pattern `=[^=]` needs a character after
the `=` on the same line. Pattern and sentence were both unchanged since `2cb800d`. It also noted a
new over-block not among the gate comment's named costs, `if ('sed' -in $list) { Get-Content
plugins/a }`. The operator chose one more round ("proceed with recommendation", 2026-12-08;
`lift-cap -Rounds 1`).

Before the change, every tracked `.ps1` (24, `git ls-files '*.ps1'`) was read line by line as section 6
reads it: 0 lines match `^\s*\$(\w+)\s*=\s*$`, and 39 match the control `^\s*\$(\w+)\s*=\s*@\($`, so
the wider pattern refuses nothing tracked today.

- `scripts/check-suite-docs.ps1`, section 6's line pattern: `=(?!=)` in place of `=[^=]`, with a
  two-line comment above it.
- `scripts/test-commit-gate.ps1`: `CASE-value-next-line-shadow-refused` (a multi-line block, then
  `$repos =` with its value on the next line: exit 1 and the FAIL line for line 4),
  `CONTROL-value-next-line-other-passes` (the same with `$other`: exit 0, clean) and their DIFFER-
  row; the header's coverage list and its limb table name them.
- `.claude/rules/powershell-scripts.md`, the section 6 sentence: refused only in a script that parses
  and lies outside the records paths, the value on that line or the next, a tracked script that does
  not parse refused; not seen: typed, compound, scope-qualified, braced, multiple and `foreach`
  assignments, an assignment after the start of a line, function parameters.
- `scripts/keel-plugins-gate.ps1`, the line-break paragraph: a third named cost, the name matched
  as a word anywhere, so `sed` or `perl` before an operator such as `-in`, `-is` or `-ilike` on the
  same line is read as the tool and its flag. `scripts/test-plugins-gate.ps1`:
  `COST-word-sed-then-in` in `$tenBlocked`, and Group 10's comment names three COST- rows.

### Claims tested before round 7

Every sentence in the C6 list was read against the code: the added comment lines outside the gate
(`git diff -U0 HEAD -- scripts .claude/rules`, 237 lines including headers and code lines, read whole),
the gate's comments, the `section 6|param\(|column 0` lines of `check-suite-docs.ps1`, and the rules
sentence. The comment naming the sections that use `Invoke-GitText` was mapped call by call: sections
6 (inside `Invoke-ParamShadowCheck`), 7, 13, 16, 18 and 25, plus the staged list, the eol pins and the
records helper, as it says.

`section6-claims-probe.ps1` (scratch): a scratch repository with a tracked `keel.json`, a copy of the
working-tree validator, and one fixture per claim run with `-ParamShadowOnly`. 19 rows, 19 `ok`:

| Claim | Want | Got |
|---|---|---|
| plain assignment, value on the line; on the next line; name in another case; after a one-line block | 1 | 1 |
| inside a function (the "zero tolerance" comment); a here-string line that starts so | 1 | 1 |
| typed, compound, scope-qualified, braced, multiple, `foreach`, after the start of a line | 0 | 0 |
| a function's parameter; a comment line; another name (control) | 0 | 0 |
| a records path (`progress/x.ps1`, `keel.json` tracked) | 0 | 0 |
| tracked script that does not parse; the same untracked | 1 / 0 | 1 / 0 |

`claims-probe.ps1` (the gate, through the hook, `2cb800d` then live): 56 rows, 56 `ok`, 0 `BAD`, the
51 above plus `if ('sed' -in $list)`, `if ('sed' -is [string])` and `if ('perl' -ilike 'p*')`, each
`old 0 live 2`, and two controls, `if ($t -is 'sed')` and `if ('sed' -eq $x)`, each `old 0 live 0`.

Section 6 under three validators, `test-commit-gate.ps1`:

| Validator | Exit | Summary line |
|---|---|---|
| working tree | 0 | `test-commit-gate: 37 case(s), 0 failure(s).` |
| `Invoke-ParamShadowCheck` body as section 6 stood at `2cb800d` (`build-old-section6.ps1`, rebuilt) | 1 | `37 case(s), 8 failure(s).`: the oneline-param and tracked-unparsable CASE-, CONTROL- and DIFFER- rows, and CASE- and DIFFER-value-next-line |
| working tree with only the line pattern put back to `=[^=]` (string replace, found once) | 1 | `37 case(s), 2 failure(s).`: CASE-value-next-line-shadow-refused and its DIFFER- row |

| Command | Exit | Summary line |
|---|---|---|
| `test-plugins-gate.ps1 -Quiet` | 0 | `test-plugins-gate: 220 case(s), working tree 0 failure(s).` |
| `test-plugins-gate.ps1 -Quiet -AgainstGate <scratch>\old-gate\...` | 0 | `named gate 28 failure(s).`: the 27 above plus `COST-word-sed-then-in` |
| `check-suite-docs.ps1 -ParamShadowOnly` | 0 | `param shadowing: 18 .ps1 file(s) with a param() block scanned, 2 records path(s) left alone, 0 untracked file(s) that do not parse skipped`, `clean` |
| `test-rule-hooks.ps1` (the rules file changed) | 0 | `test-rule-hooks: 99 case(s), 0 failure(s).` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |

Line endings after the repair: line feeds, CRLF pairs and carriage returns equal in the four changed
`.ps1` (374 gate, 1084 gate suite, 2720 validator, 642 commit-gate suite); the rules file holds no
carriage return. `changes-keel.patch` rewritten after it.

## Repair after verify round 7 (iteration 9, the cap lifted by a sixth round)

Verify round 7 (`verify-report-round7.md`) failed C6 on the rules sentence as rewritten in the
round-6 repair: its clause "refuses a tracked script that does not parse" stood outside the
qualifier naming the records paths, while section 6 sets a records path aside before parsing it, so
a tracked `progress/bad.ps1` that does not parse passes. The round-7 probe had tested the records
exemption for the assignment clause only. The operator chose one more round ("proceed with
recommendation", 2026-12-08; `lift-cap -Rounds 1`). No code changed.

- `.claude/rules/powershell-scripts.md`: the sentence now opens with the records paths set aside,
  and both refusals follow inside "in every other `.ps1`": a script git tracks that does not parse
  (an untracked one skipped, none refused when git cannot list what it tracks), and, in a script
  that parses, the assignment line. The list of what it does not see is unchanged.

`section6-claims-probe.ps1` (scratch), extended: 26 rows, 26 `ok`. Added: each of the two refusals
inside and outside a records path, tracked and untracked (a shadowing assignment: `scripts/` tracked
1, `progress/` tracked 0, `progress/` untracked 0; a script that does not parse: `scripts/` tracked
1, `scripts/` untracked 0, `progress/` tracked 0, `progress/` untracked 0, `plan/` tracked 0); and,
in a folder that is not a repository, a script that does not parse (0, ran line `... 1 file(s) that
do not parse skipped (git could not list tracked files, so none was refused for not parsing)`) and a
shadowing assignment (1).

| Command | Exit | Summary line |
|---|---|---|
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |
| `test-rule-hooks.ps1` | 0 | `test-rule-hooks: 99 case(s), 0 failure(s).` |

The rules file holds no carriage return. `changes-keel.patch` rewritten after it.

## Repair after verify round 8 (iteration 10, the cap lifted by a seventh round)

Verify round 8 (`verify-report-round8.md`) failed C6: the rules sentence and the comment above
`Invoke-ParamShadowCheck` said every tracked script outside the records paths that does not parse is
refused, while `Get-ChildItem -Filter '*.ps1' -Recurse` without `-Force` passes over a hidden file
and anything in a hidden folder; and under Windows PowerShell the filter also matches a `.ps1xml`
through its short 8.3 name, so a tracked `.ps1xml` whose text does not parse as PowerShell was
refused (new in this phase: before it, section 6 read such a file as text and found no param block).
It also noted that "its value on that line or the next" understated the check. The operator chose
one more round ("proceed with recommendation", 2026-12-08; `lift-cap -Rounds 1`).

- `scripts/check-suite-docs.ps1`, `Invoke-ParamShadowCheck`: a file whose extension is not `.ps1`
  is passed over before anything else, so it is neither parsed, refused nor counted. The comment
  above the function says so, and that hidden files and folders are passed over (no `-Force`).
- `scripts/test-commit-gate.ps1`: `KEEP-tracked-ps1xml-not-read` (a tracked `scripts/x.ps1xml`
  whose XML holds a script block left open; exit 0 and clean); the header's coverage list and limb
  table name it.
- `.claude/rules/powershell-scripts.md`: the sentence says section 6 passes over hidden files and
  folders, and the assignment clause reads "`$name =`, whatever follows the `=` other than a second
  `=`".

The first fixture for the new row was a plain XML type file. With the extension test removed, the
row still passed: the PowerShell 5.1 parser reports 0 errors on that XML (measured with
`ParseInput`), so the mutant read it and found nothing to refuse, and the row could not fail. The
fixture now holds `<Script>{ $this.Name</Script>`, on which the parser reports 2 errors. The
`*.ps1` filter matching `.ps1xml` was measured too: under PowerShell 5.1, recursive and not, it
returned the `.ps1xml`; under PowerShell 7 it did not; `dir /x` showed the short name `X0274~1.PS1`.

`test-commit-gate.ps1` under four validators:

| Validator | Exit | Summary line |
|---|---|---|
| working tree | 0 | `test-commit-gate: 38 case(s), 0 failure(s).` |
| `Invoke-ParamShadowCheck` body as at `2cb800d` (rebuilt) | 1 | `38 case(s), 8 failure(s).`, the same eight rows as before |
| only the line pattern put back to `=[^=]` | 1 | `38 case(s), 2 failure(s).`, CASE- and DIFFER-value-next-line |
| only the extension test removed (string replace, found once) | 1 | `38 case(s), 1 failure(s).`, `KEEP-tracked-ps1xml-not-read` (exit 1, `clean` missing) |

`section6-claims-probe.ps1`, extended: 32 rows, 32 `ok`. Added, each tracked: a hidden file that does
not parse (0), a hidden file with a shadowing assignment (0), a file in a hidden folder that does
not parse (0), a file in a dot folder that is not hidden that does not parse (1), a `.ps1xml` holding
script text that does not parse (0), and the same text as `.ps1` (1).

| Command | Exit | Summary line |
|---|---|---|
| `check-suite-docs.ps1 -ParamShadowOnly` | 0 | `param shadowing: 18 .ps1 file(s) with a param() block scanned, 2 records path(s) left alone, 0 untracked file(s) that do not parse skipped`, `clean` |
| `check-suite-docs.ps1 -PushGate` | 0 | `clean` |
| `test-rule-hooks.ps1` | 0 | `test-rule-hooks: 99 case(s), 0 failure(s).` |

Line endings: equal line feeds, CRLF pairs and carriage returns (2727 validator, 657 commit-gate
suite); the rules file holds no carriage return. `changes-keel.patch` rewritten after it.

## Departures from the plan

- The plan counted 207 cases for the gate suite; after the six repairs there are 220, thirteen rows
  over the plan's count: ten in `$tenBlocked`, three in `$tenAllowed`. The commit-gate suite has 38
  cases, four over the plan's 34, from the round-6 and round-8 repairs.
- The plan said no rules file changes, the section 6 sentence staying true. Round 6 showed it false
  for an assignment whose value starts on the next line (false at `2cb800d` too), so the phase
  changed `.claude/rules/powershell-scripts.md`, which C7 allows, and section 6's line test.
- The escalation after round 5 proposed ending the git verb with `(?=[\s-])`; it ends with `\b`, for
  the reason given in that repair section.

- `HARNESS-param-shadow-copy-runs` checks the start `  ran   param shadowing: ` rather than
  `... 1 .ps1 file(s)`: the old rules' pattern finds no param block in the validator copy (no line
  of it starts with a closing parenthesis), so it counts 0 there, and the row is meant to hold under
  the old rules.
- When git cannot list tracked files, section 6's ran line says `{2} file(s) that do not parse
  skipped` without the word "untracked", since the skipped files may include tracked ones, followed
  by the planned parenthesis. No row reaches that branch: the suite's scratch repository always
  answers `git ls-files`.
