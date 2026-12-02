# W96.0 - investigation

Taken 2026-12-01. The facts the plan needs that grounding did not settle. No advisor was dispatched:
each question below was answerable by one command or one documentation page, run here.

## 1. Does the push that changes the hook run the changed hook?

Scratch repo under `$TEMP/w96-hooktest` (bare remote plus a work clone, `core.hooksPath` = `hooks`):
first push with a `pre-push` printing `HOOK-OLD`, then the hook edited to print `HOOK-NEW`,
committed, and pushed. The pushes printed `HOOK-OLD` and then `HOOK-NEW`, exit 0. So git runs the
hook file in the working tree at push time, and the push carrying W96's hook change runs the new,
fast hook: W96's first push does not pay the hour.

Positive control: the first push printed `HOOK-OLD`, proving the instrument shows which hook ran; a
broken instrument (hook not run at all) would print neither word.

## 2. How long do the checks a push keeps take?

`check-suite-docs.ps1` with neither `-CommitGate` nor `-Strict` runs every section but 7a and the
twelve suites, over every tracked file: 18 seconds, exit 0, `clean` (grounding). 7a is one regex
pass over `CHANGELOG.md`. So a push gate of "everything but the twelve suites" costs seconds.

## 3. Can GitHub run the suites, and at what cost?

The repo is public with Actions enabled and no workflow yet (grounding). GitHub's docs: standard
hosted runners are free and unlimited on public repositories, and `windows-latest` gives a public
repo a 4-CPU, 16 GB machine. Whether the suites pass there is unmeasured until a workflow runs; the
plan makes that the first observation, after the first push, and a phase of its own to make them
pass.

## 4. How does GitHub skip a records-only push, and where can that skip miss?

GitHub's workflow syntax docs (searched today; the page found is the Enterprise Server 3.21 copy of
the workflow syntax reference): with `paths-ignore`, a push runs the workflow when at least one
changed file falls outside the ignored patterns. Two limits: when the push's diff holds more than
300 files and no matching file is among the first 300, the workflow does not run; a push of more
than 1,000 commits always runs it. So `paths-ignore` can skip a large push that did change code.

Consequence for the plan: the release check must not trust "the last run was green". It reads the
run for the release commit itself (`gh run list --commit <sha> --workflow <file>`; `gh` 2.98.0
offers `--commit`, `--workflow`, `--branch`, `--json`, read from `gh run list --help`), and the
workflow also takes `workflow_dispatch`, so a release commit with no run (a records-only tip, or a
skipped large push) gets one by `gh workflow run` before the release is cut.

## 5. One authority for the records paths

The records paths are defined once, in `check-suite-docs.ps1` (`$script:RecordsFiles`,
`$script:RecordsFolders`, the declared docs root). A workflow's `paths-ignore` list would be a second
copy (charter P10). The plan answers it with a check in `check-suite-docs.ps1` that reads the
workflow file and refuses unless its `paths-ignore` list equals the records paths, so the copy is
mechanically held to the one authority (charter P11). Measured in grounding: `keel.json` declares no
docs root today.

## 6. Line endings of a new YAML file

`git check-attr eol` on `.github/workflows/suites.yml` printed `eol: unspecified`; section 13
skips unpinned files. The plan pins `*.yml` to `lf` in `.gitattributes`.

## 7. Absences claimed, with controls

- No workflow exists: `gh api repos/yasinkkhan/keel/actions/workflows` printed `"total_count":0`;
  control: the same `gh api` family answered `actions/permissions` with `"enabled":true`, so the API
  was reached and answering.
- No `.github` folder: `ls .github` exit 2; control: the same `ls` listed `.githooks`.

Positive control: section 1's first push printed `HOOK-OLD`, and section 7's two controls, each
naming what it printed.

## Correction, 2026-12-01, after verify round 1

Section 4's limit is GitHub Enterprise Server's. The github.com workflow syntax reference, read with
`curl` the same day, says 3,000 files, not 300: "If the generated diff contains more than 3,000
files and the files the workflow filter matches are not in the first 3,000 returned by the filter,
the workflow will **not** run." The conclusion stands: the skip can miss a large push that changed
code, so the release reads the run for its own commit. The spec carries the github.com figure.
