# W102.1 investigation

Three questions grounding left open: does a candidate pattern set refuse exactly the shapes D4 and
D13 name while keeping the reads; what does a parser-based section 6 read over this repository; and
where in each suite the cache variable has to be set. No advisor was dispatched: each is answered by
a probe run here, in `~/.keel/projects/keel/phases/W102.1/scratch/`.

## 1. The gate's patterns

`pattern-probe.ps1` applies the six `$WriteIntoPlugins` patterns at `2cb800d` ("old") and a
candidate set ("new") to 39 command texts, with `-match` exactly as the gate does (case-insensitive).
Only three patterns differ:

- sed: `'\bsed\b[^|;&]*?\s(?:-[A-Za-z]*i|--i)[^|;&]*?plugins[\\/]'` - a short-flag cluster ending in
  `i` (with or without letters before it, any suffix after), or a long option starting `--i`. GNU
  sed has one long option starting with `i`, `--in-place`, and accepts any unambiguous prefix of it,
  so `--i` covers `--in-place`, `--in-place=<suffix>` and the abbreviations.
- perl: `'\bperl\b[^|;&]*?\s-(?-i:[acnpstuwlTUWX0-9]*i)[^|;&]*?plugins[\\/]'` - a cluster of perl's
  switches that take no argument, ending in a lower-case `i`. Restricted, because perl's `-M` and
  `-I` take an attached argument that often holds an `i` (`-MList::Util`, `-Ilib`), and a cluster of
  any letters would refuse those reads. Case-sensitive for the same reason: the gate matches
  case-insensitively, so `-i\b` today also matches `-I`.
- git: `\bgit(?:\s+-[^\s|;&]+(?:\s+(?:"[^"]*"|'[^']*'|[^\s"'|;&-][^\s|;&]*))?)*\s+(?:apply|checkout|restore)\b`
  - `git`, then any number of options (a token starting `-`, optionally followed by one argument,
  quoted or not, that does not start with `-`), then the verb. The verb must still be the first
  token after the options, so `git log -S checkout` stays a read.

Printed (whole output in the session; the lines that decide):

```
old 0  new 2  sed -ibak / sed -Ei / sed -ni / sed --in-place / sed --in-place=.bak / sed --in   (each 's/a/b/' plugins/a)
old 0  new 2  git -C . checkout / git -c core.x=y checkout / git -C . apply / git -C . restore  (each plugins/a)
old 0  new 2  git -C "my dir" checkout / git --no-pager restore / git -C . -c a=b apply        (each plugins/a)
old 0  new 2  perl -pi -e 's/a/b/' plugins/a / perl -pi.bak -e 's/a/b/' plugins/a
old 2  new 2  sed -i, sed -i.bak, sed -E -i, perl -i -pe, git apply x.diff, git checkout HEAD --, git restore, bash -c "git apply d"
old 0  new 0  sed -n 1,50p, sed -E 's/a/b/', git -C . diff, git -C . log, perl -ne 'print',
              perl -MList::Util -ne 'print', perl -Ilib -ne 'print', git log -S checkout,
              git -C checkoutdir diff, git show HEAD:plugins/a, sed -e 's/x/y/', sudo patch
old 2  new 0  perl -I lib -ne 'print' plugins/a
```

**Positive control:** the same probe printed `old 2` for the four shapes the gate at `2cb800d`
already refuses (`sed -i`, `sed -i.bak`, `sed -E -i`, `perl -i -pe`) and `old 0` for the eleven D4
and D13 shapes, the same verdicts `gate-probe3.ps1` and `gate-probe-r2.ps1` recorded at W102.0
through the real hook, so the probe reads the patterns as the gate does. Broken-instrument case: a
probe that never matched would print `old 0  new 0` on every line, including the four `old 2` rows.

**Two findings beyond the spec's list**, each logged as an auto-resolved question:

- `perl -I lib -ne 'print' plugins/a` (a read, with a space after `-I`) is refused today, because
  the case-insensitive `-i\b` matches `-I`; the case-sensitive cluster releases it. That is a read
  the gate refused for a false reason, so releasing it is what D13's "a perl read stays allowed"
  asks; it gets a row expecting exit 0, and `perl -MList::Util -ne 'print' plugins/a` gets one too, so
  a later widening of the cluster to any letter fails a row.
- `sed --in 's/a/b/' plugins/a`, an abbreviation GNU sed accepts for `--in-place`, is the same
  option D4 names; `--i` covers it at no cost, and it gets a row expecting exit 2.

**A cost, stated.** The sed and perl limbs keep the gate's deliberate rule that the span after the
command does not stop at a line break. A cluster ending in `i` on a later line of the same command
(`grep -ri foo plugins/x` on the line after a `sed`) is refused; today a bare `-i` there already is,
and the new pattern adds clusters such as `-ri` and `-in`. The refusal message already says how to
split such a command.

## 2. Section 6 read by the parser

`section6-probe.ps1 -Root <repo>` walks every `.ps1` as section 6 does (records paths set aside),
reads each file's parameter names both ways, and applies section 6's unchanged line test to the
parser's names. Printed, whole:

```
DIFF plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1
   regex : actionable,...,promptpath,psboundparameters,quarantine,...,ws
   parser: actionable,...,promptpath,quarantine,...,ws
DIFF scripts/check-suite-docs.ps1
   regex :
   parser: commitgate,historyonly,lineendingsonly,privatenamesonly,pushgate,strict,userpathsonly,versionbumponly
DIFF scripts/gen-suite-docs.ps1
   regex :
   parser: write
DIFF scripts/keel-release.ps1
   regex :
   parser: apply
regex-scanned=15 parser-scanned=18 parse-errors tracked=0 untracked=0
```

(The regex lines are shortened here where they repeat the parser's names; the session holds them
whole.) So the parser scans three files the pattern missed - their `param(` blocks close on the line
that holds the last parameter, never with a `)` at column 0 - and reads one name fewer in the
wrapper, where the pattern ran past the block's end. No line in any of the 18 files raises a
shadowing problem under the parser's names, and none of the tracked scripts fails to parse.

**Positive control:** the probe's regex half printed `regex-scanned=15`, the count section 6 itself
printed at grounding, so the probe walks the same population. The parser half is controlled by the
`check-suite-docs.ps1` line it printed (eight switches, as its `param(` at lines 30 and 31 declares).

## 3. Where each suite sets the cache variable

From grounding: four suites move `USERPROFILE` in their main run (test-commit-gate,
test-concurrent-writes, test-rule-hooks, test-signal-judgement) and the rest inside a helper that
runs a child. In file order the first assignment in a helper comes before the main run, so a single
line in the main run would be "before" in execution and "after" in file order. Setting the variable
on the line before every move into a scratch home in the suite's own process meets both readings:
twelve sites (two each in test-ordered-plan and test-shared-progress). The value is a file directly
under the suite's script-scope scratch root, not under a home, so no home's listing changes. The
move inside test-items' writer-child here-string is not one of them: that child is a separate
process started from the suite, and inherits the variable the suite has already set.

## Questions resolved without asking (logged with open-question)

1. The perl limb restricted to argument-free switches and made case-sensitive; `perl -I lib` released.
2. `--i` for sed, covering `--in` and every abbreviation of `--in-place`.
3. The cache set beside every move into a scratch home, to a file under the scratch root.
4. Section 6's `Ran` line gains a third count, untracked files that do not parse; nothing parses that
   line (`git grep -n -i 'param shadowing'` finds only records files and the line itself).

Nothing here touches scope, cost, risk, a person or a recorded Decision, so nothing is put to the
operator at this gate.
