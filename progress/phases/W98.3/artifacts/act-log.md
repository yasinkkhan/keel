# W98.3 - act log

Done by: claude
Done on: 2026-12-04

Produced (the product, all in `changes-keel.patch`, taken with `git diff HEAD --` over these six
paths while they were staged; the new suite is a new file in it):

- `scripts/check-suite-docs.ps1` - header lists `-VersionBumpOnly` and `-LineEndingsOnly` and says
  "thirteen suites"; `Get-StagedFiles` and `Get-EolPinSet` go through `Invoke-GitText`; section 7's
  staged limb is `Invoke-VersionBumpCheck` (with `Get-VbJsonVersion` and `Get-VbBaseline`), measuring
  the bump from the last release; section 13 is `Invoke-LineEndingCheck`, its tracked list through
  `Invoke-GitText`; both defined ahead of section 1 and called where their sections stand; the two
  `-...Only` exits; a new section 28 running `scripts/test-commit-gate.ps1` at `-Strict`; the skip
  line and its comment say thirteen and list section 28; section 27's comment and three problem
  texts say "the suites".
- `scripts/test-commit-gate.ps1` - the new suite, 26 rows, CRLF, ASCII.
- `CONTRIBUTING.md` - step 4, the versioning bullet in "The change process", "Fold, don't stack",
  and three lines that counted the suites (33, 101-102, 109).
- `.github/workflows/suites.yml` - line 1 drops the count; `actions/checkout@v7`, `fetch-depth: 0`
  kept.
- `.githooks/pre-push` line 2 and `scripts/keel-release.ps1` lines 21 and 154 drop the count.

## Runs made while implementing

- `check-suite-docs.ps1` patched, from the repo root: `-CommitGate` (nothing staged) exit 0;
  `-PushGate` exit 0 with `line endings: 319 tracked file(s) ... checked ..., 8 skipped`, the same
  figures the validator at HEAD printed in a copy run the same way (exit 0); `-LineEndingsOnly` exit 0,
  the one line-endings ran line; `-CommitGate -VersionBumpOnly` exit 0, `staged: 0 path(s) staged, 0
  of them under plugins/`; `-VersionBumpOnly` alone exit 1 with the "pass -CommitGate with it"
  problem. `git -c core.quotePath=false ls-files | LC_ALL=C grep -c '[^ -~]'`: 0, so no tracked name
  here is outside ASCII and the tracked counts could not move.
- With the six product paths staged: `check-suite-docs.ps1 -CommitGate` exit 0, `staged: 6 path(s)
  staged, 0 of them under plugins/`, `line endings: 6 staged file(s) ... checked ..., 0 skipped`,
  `history ids: 6 staged path(s) ... 0 line(s) or path(s) refused`, `clean`.
- Terminators against each pin (LF count, CRLF pairs counted as bytes, CR count): `CONTRIBUTING.md`
  lf 267/0/0, `.githooks/pre-push` lf 10/0/0, `.github/workflows/suites.yml` lf 44/0/0,
  `scripts/keel-release.ps1` crlf 258/258/258, `scripts/check-suite-docs.ps1` crlf 2663/2663/2663,
  `scripts/test-commit-gate.ps1` crlf 551/551/551.

## The suite against five mutations and the old rules

Each copy made by `mutate.py` (kept in this machine's phase scratch folder) from the final
validator, run with `scripts/test-commit-gate.ps1 -AgainstValidator <copy>`; the failing rows of
each run, whole:

- the patched validator: exit 0, `test-commit-gate: 26 case(s), 0 failure(s).`
- M1, the baseline always none: CASE-unreleased-bumped-plugin-change-passes,
  CONTROL-unreleased-unbumped-plugin-refused, DIFFER-unreleased-bumped-plugin-change-passes,
  CASE-unreleased-accented-plugin-file-seen-passes, CASE-unreleased-plugin-new-since-release-passes
  (5 of 26).
- M2, `Get-StagedFiles` back to plain `git diff --cached --name-only`:
  CASE-released-accented-plugin-file-refused, DIFFER-released-accented-plugin-file-refused,
  CASE-unreleased-accented-plugin-file-seen-passes, CASE-staged-accented-crlf-refused,
  CONTROL-staged-accented-lf-passes, DIFFER-staged-accented-crlf-refused (6 of 26).
- M3, section 13's tracked list back to plain `git ls-files`: CASE-tracked-accented-crlf-refused,
  CONTROL-tracked-accented-lf-passes, DIFFER-tracked-accented-crlf-refused (3 of 26).
- M4, `Get-EolPinSet` back to plain `git check-attr`: CASE-, CONTROL- and DIFFER- of
  staged-accented-crlf and of tracked-accented-crlf (6 of 26).
- M5, the tag test removed: CASE-released-accented-plugin-file-refused,
  KEEP-released-version-plugin-differs-refused (2 of 26).
- The old rules (M1 to M4 together, the version-bump ran line removed): every CASE- row (7) with
  the DIFFER- rows of the four pairs and the CONTROL- rows CONTROL-unreleased-unbumped-plugin-refused,
  CONTROL-staged-accented-lf-passes and CONTROL-tracked-accented-lf-passes (14 of 26); every KEEP-
  (5), NAME- (3) and HARNESS- (3) row passed.

**Against the plan's predicted table** (plan.md, "Which rows each mutation must fail"): three
differences, each found by the run and answered in the suite, none by loosening the case it was
about. (1) M1 also failed CONTROL-unreleased-unbumped-plugin-refused, which asserts the "measured
from v1.0.0 ... none" ran line that M1 never prints; kept, and the header table names it. (2) The
first M3 and M4 runs also failed NAME-tracked-ascii-crlf-refused, whose tracked ran line counted the
accented file too, so a NAME row read the name handling; the NAME row now asserts its problem line
only, and M3 and M4 then failed exactly the table's rows. (3) The KEEP rows first asserted the new
version-bump ran lines, which the old rules never print, so a KEEP row could not pass under them;
those assertions moved to CASE-released-accented-plugin-file-refused (the released line, which is
why M5 also fails it) and to a new row, CASE-no-tag-reachable-says-why, reading the no-tag run's ran
line. The suite went from 25 rows to 26.
