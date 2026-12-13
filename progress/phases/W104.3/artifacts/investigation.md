# W104.3 - investigation

## 1. What the project page can read, and what it cannot

The page's only source is `status -Report` (D10). Grounding read keel's report (scratch
`report.json`); the facts the plan needs, from it and from the wrapper's `Write-StatusReport` and
`Get-PhaseReasons`:

- **Tree and lanes**: `state.goals` (`id, text, status`), `state.nodes` (`id, role, kind, parent,
  goals, needs, order, title, status, groups`), `state.phases` (`id, ws, scope, actor, kind, runOrder,
  stage, gates.<gate>.verdict, owner, needs, continues, promptPath, waitingOn, due`). A workstream
  claims its goals unless ABANDONED (`Test-WsClaiming`); a planning workstream declares none.
- **Reasons**: `unfinished[]` carries `id, ws, stage, owner, next, reasons[{kind, ids}], folder`, from
  the closed list `concluded, another-person, no-run-order, waiting, phase-need, workstream-need,
  replan-hold, merge-clash, unplaced, tie, lower-first, unexplained` (`Get-PhaseReasons`). A re-plan
  hold and an unplaced phase are read from those reasons; the page computes neither.
- **Next items**: `next` (`{kind, id}`, kind `phase`, `plan` or `close`), `others[]` (`person, name,
  text, ids`), `unowned[]`.
- **Documents**: `folders` maps every phase id to its folder, built by `Get-PhaseDir` for either
  storage shape; the prompt is at `promptPath`, relative to `root`.
- **Who this machine is: not carried** (grounding: the registered person's name occurs once in keel's
  report, inside a handoff line, and 15 times in plain `status`; the not-registered note is a plain
  `Say`). Put to the operator; answered below.

## 2. Fixture recipes, from the suites that already build them

- An unplaced phase: workstreams built with no order (`-Express`, no `W<n>.0`), then `order -Set`
  naming some of them; the rest are unplaced (`scripts/test-ordered-plan.ps1`, fixture `rpo`, row
  `REPORT-reason-unplaced`).
  CORRECTION 2026-12-13 (plan review round 1): `-Express` does not leave a workstream unplaced. With
  the current wrapper the first `add-workstream` of a project places it, and later ones follow;
  `rpo` stays unordered because `test-ordered-plan.ps1`'s `Invoke-X` runs a fixture's first
  `add-workstream` through the wrapper at `v0.85.0`. The plan does the same.
- A re-plan hold: `add-phase -Kind replan` in a workstream with other unfinished phases (`rpu`).
- A tie and no run order: two workstreams' phases at order 1, and `add-phase` without `-RunOrder`
  (`rpt`, `rpu`).
- Delivering a phase in a fixture: `Complete-Phase` in `scripts/test-ordered-plan.ps1` writes the
  eight gates' artifacts (in `progress\phases\<id>\artifacts\` for a shared project) and records
  each verdict from `$GateVerdict` (`enact = N/A`).
- Two persons: a second scratch `USERPROFILE` is a second machine (`machine-code.txt` lives under
  it); `join -Path <dir>` from it adds a person named from the repo's `git config user.name`
  (`'join'` arm, and its exit-95 refusal when the name is unset), so the suite sets a different
  `user.name` before the second join. `join -As <id> -Clear` takes this machine off a person, which
  leaves it registered as no one (verb list). `hand-over -Phase X -To <person id> -Detail <why>`
  ends a started phase and creates `Xb` (verb list).

## 3. Questions put to the operator

**Q1 (2026-12-13), the person gap.** Options: A, add `me` and `people` to `status -Report` in this
phase (recommended); B, a separate phase that widens the report first; C, weaken C6 and C9. The
operator answered "proceed with recommendation": A. Recorded as spec decision D14, dated and
labelled as theirs; C6 and C9 keep their wording.

## 4. Auto-resolved questions (each logged with open-question)

- Whether a `gates` hit in W104.3-C11's re-run search is a forbidden read: the page shows gate
  marks from the report's stored state (D10 allows gate status from the report), so the new hits are
  reads of a report field, never a file; each is quoted in the verify report.
- Where the deep link carries the key: the page reads `k=` from anywhere in the fragment
  (`(?:^#|&)k=`), so a link `#k=<key>&p=<project>&ph=<phase>` opens the panel in a fresh tab; inside
  a tab the key is kept in session storage and the link `#p=<project>&ph=<phase>` suffices.

Positive control: the person-name count that read 1 in keel's report read 15 over plain `status` in
the same project at the same time, so the fixed-string search finds the name where it is printed;
the reason-kind list above was read from `Get-PhaseReasons`'s own `[ordered]@{ kind = ... }` lines,
and the twelve kinds match the comment heading that function.
