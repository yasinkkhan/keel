# W104.3 - delivery record

**Phase:** W104.3, workstream W104 (a read-only local web dashboard of every project's plan and what
needs attention, read through the state tool), kind deliver. Delivered 2026-12-13.

**Evidence (repo `keel`):** `changes-keel.patch` in this folder, carried by commit `bb55023`
("W104.3: the project page and the release"), pushed to `main` on `origin` and released as `v0.101.0`.
`git ls-remote origin refs/heads/main refs/heads/release refs/tags/v0.101.0` printed, after the
release:

```
bb55023e452ac189435f5c58c2b4b3606c7fbcdd	refs/heads/main
bb55023e452ac189435f5c58c2b4b3606c7fbcdd	refs/heads/release
bb55023e452ac189435f5c58c2b4b3606c7fbcdd	refs/tags/v0.101.0
```

Before the act it printed `main` at `fd4e507...`, `release` at `5af246f...` and no `v0.101.0`, as
`enact-record.md` records.

**What it produced:** in `plugins/keel-surfaces/skills/keel-dashboard/`, a page per project:
`wrappers/keel-dashboard.ps1` builds a model from each `status -Report` (`Set-KdModel`: me, people,
next, others, unowned, goals, nodes, phases with their gate verdicts, unfinished with reasons) and
serves it at `/api/project`, and serves `/api/doc` (`Send-KdDoc`), which takes a phase id and the
name `plan` or `prompt` only: a document name other than those two and a phase id not of the form
`W1.2` get 400; an unknown project, a phase not in the last report and a stored prompt path outside
the project folder get 404; a file is read up to 1 MiB. `web/app.js`, `web/index.html` and
`web/app.css` render the entries that need the operator, the tree (goals, then the plan's nodes, each
phase with its stage, kind badge, gate marks, owner, hand-over and reasons), the lanes with their need
arrows, and the side panel, opened by `#p=<project>&ph=<phase>`, every text put in with
`textContent`. `keel-state.ps1`'s `status -Report` gains `me` and `people` (decision D14, the
operator's, 2026-12-13), with no text form changed. `scripts/test-dashboard.ps1` gains a second
server session over eight scratch projects (103 cases in all). `SKILL.md` names the project page.
`CHANGELOG.md`'s `## marketplace 0.101.0 - 2026-12-13` entry covers W104.1 to W104.3.

**How it went:** grounding found that the report named no person for this machine, which checks C6
and C9 need; the operator chose to widen the report in this phase (D14, "proceed with
recommendation"). Plan review round 1 returned 6 findings, 1 in a measured fact (the fixtures could
not be left unordered with the current state tool, so one is built with the v0.85.0 tool); each was
resolved in `plan.md`. The suite's first runs failed two new rows for the suite's own reasons: C2 asked
for 10 phase lines where its fixture holds 9, and C12's write watch saw object files of a fixture's
bare origin change write time, because a local clone hard-links them and git re-touches an object it
writes again; C2 now compares every stored phase, the clones are made with `--no-hardlinks` and the
snapshot reads each file's own length and write time. A mutation pass (below) caught each of its five
mutants. `check-suite-docs.ps1 -Strict` ran clean over the fourteen suites (dashboard 102 cases,
0 failures). Verify round 1 returned INCONCLUSIVE with no FAIL (`verify-report-round1.md`) and noted
that no row reached the route's check on a stored prompt path, and that the CHANGELOG said "nine"
projects where eight pages are read; a row `C12-case-stored-prompt-outside` was added and caught a
mutant without that check, and the sentence now reads eight. Verify round 2 returned INCONCLUSIVE
with no FAIL (`verify-report.md`): eleven rows PASS and C8 INCONCLUSIVE by its post-enact
declaration. The human gate approved on 2026-12-13 ("proceed with recommendation", the
recommendation being "A. Approve: I do steps 1 to 4 and report each result").

**W104.3-C8, post-enact:** answered - PASS. The ls-remote above shows the tag and both branches at the
release commit `bb55023e452ac189435f5c58c2b4b3606c7fbcdd`. GitHub's suites run 49136652490 for that
commit concluded `success` (job `suites`: `success`), created 2026-12-13T16:50:59Z and updated
18:10:29Z, about 80 minutes; its log holds `dashboard suite: 103 case(s), 0 failure(s)` and ends
`clean`. `scripts/keel-release.ps1` previewed `git push --atomic origin HEAD:refs/heads/release
HEAD:refs/tags/v0.101.0`, and `-Apply` pushed it (`5af246f..bb55023 HEAD -> release`, `[new tag]
HEAD -> v0.101.0`).

**W104.3-C7, the time beside W104.2's 3.7 s:** a write to fixture `fone` reached the page 3.8 s
after the write ended (this session's run of 102 cases), 4.1 s (this session's run of 103 cases),
3.6 s (verifier round 1) and 3.8 s (verifier round 2). The clock now starts when the act's body ends,
before the act's snapshot of the watched folders, as the W104.3 prompt asked, so these include the
snapshot time W104.2's 3.7 s left out.

**The mutation pass** (`-AgainstServer`, each mutant a copy of the skill with one change; this
session's mutants in its scratch, the verifiers' under
`%USERPROFILE%\.keel\projects\keel\phases\W104.3\scratch\`):

| Mutant | Rows that failed |
|---|---|
| m1, the document route's guards removed | C12-case-dotdot, -absolute, -quarantine, -unknown-phase |
| m2, "(you)" dropped from the owner text | C2's case, C6-control-own-name |
| m3, merge-clash reasons hidden | C5-case |
| m4, `.short` set with `innerHTML` | C10-case (`#dashprobe` found) |
| m5, a Start span with a click listener | C6-case-no-start and its planted-Start control |
| m6, only the stored-prompt-path check removed | C12-case-stored-prompt-outside (both prompts served the quarantine marker, 200) |
| verifier round 1: workstream arrows and others' next marks removed | C3-case-lanes, C9-case-marks-equal-report |
| verifier round 2: the stored-prompt-path check removed | C12-case-stored-prompt-outside |

**W104.3-C11, the per-file counts** of W104.2-C4's search, as verifier round 2 took them, final
against HEAD `fd4e507`: `wrappers/keel-dashboard.ps1` 11 against 5, `web/app.js` 14 against 5,
`web/app.css` 2 against 1, `web/index.html` 0 against 0; every new hit a gate verdict read from the
report's stored state, the quarantine field from `list -Json`, a comment or a style.

**Items the verify reports noted rather than failed:**
- Round 1, no row reached `Send-KdDoc`'s check that a stored prompt path lies inside the project:
  repaired. The state tool takes any text for `-PromptPath`, so the check is reachable in real use;
  row `C12-case-stored-prompt-outside` registers the quarantine test file as two prompts and expects
  404 with no marker, and it fails on a copy without the check (m6 and the round 2 verifier's mutant).
- Round 1, the CHANGELOG's "nine scratch projects": repaired to "the page of each of eight scratch
  projects"; nine are registered, and the ninth's folder is deleted, so it has no report and no page.
- Round 1, the nine Start scans run before any side panel is opened: nothing done. The panel holds no
  control (`index.html`'s `aside#panel` is text, a link to the phase and a close button), and the
  verifier's search of `app.js` and `index.html` for `start` found only a comment and the status
  text `starting`.
- Round 1, `C3-control-need-removed` alone cannot catch missing workstream arrows: nothing done; the
  control shows a removed phase need removes its arrow, as C3 asks, and `C3-case-lanes` compares every
  arrow, workstream ones included, which the verifier's mutant confirmed.
- Round 2, whether the new row disturbs the rows after it: nothing to do. Every later control and the
  write-watch row (21 windows, no change) passed in the verifier's runs; a stored prompt path adds an
  actionable line only for a phase that is next, and W2.3 and W2.4 are never next.
- Round 2, `changes-keel.patch` is byte-identical to `git diff HEAD` at that time (135047 bytes): no
  action.

**Next phase's prompt:** `plan/prompts/W104.4-prompt.md`, written from the phase prompt template and
registered with `revise-phase -Phase W104.4 -PromptPath plan/prompts/W104.4-prompt.md`. It notes that
`keel-surfaces` reads 0.5.0 both before and after this phase, so W104.4-C1's version line alone does
not show the project page is present.

Docs impact: none

Remaining phases: unchanged
