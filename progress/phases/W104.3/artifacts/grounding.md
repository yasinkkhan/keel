# W104.3 - grounding

Phase: W104.3, the project page and the release (workstream W104, the read-only local dashboard).
Taken 2026-12-13 at keel commit `fd4e507`, on `main`, clean but for this phase's own `run.json`.

Measured: the prompt's "What is already true", re-taken, item by item, and the data the page is
built from, read from a live `status -Report` of keel:

- `git log --oneline -3` prints `fd4e507`, `0f34195`, `420151d`; `git ls-remote origin
  refs/tags/v0.101.0 refs/heads/release refs/heads/main` prints `main` at `fd4e507...` and `release`
  at `5af246f...`, and no `v0.101.0` line; `git tag --sort=-v:refname` puts `v0.100.0` first. As the
  prompt says, with `main` now at the W104.2 delivery commit.
- Versions (`grep -n '"version"'` over the four manifests): `keel-workflow` 0.93.0, `keel-project`
  0.4.10, `keel-surfaces` 0.5.0, marketplace 0.101.0, and the marketplace's plugin entries the same.
  `grep -n -m3 '^## ' CHANGELOG.md` prints `## marketplace 0.101.0 - 2026-12-10` at line 7, then
  0.100.0 and 0.99.0. As the prompt says.
- `wc -l` over the skill: `SKILL.md` 73, `keel-dashboard.ps1` 532, `web/index.html` 23,
  `web/app.js` 173, `web/app.css` 130; `scripts/test-dashboard.ps1` 1103. As the prompt says.
  `grep -c "Add-DhRow '"` over the suite prints 56 lines adding rows (each row one line).
- The server (read whole): routes `GET /api/overview`, `POST /api/refresh`, any other `/api/` 404,
  the key in `X-Keel-Key`; `Use-KdReport` keeps only title, updated, changePath, the actionable
  entries and the awaiting-human phases. The git settings for children (`GIT_OPTIONAL_LOCKS=0`,
  `diff.autoRefreshIndex=false` through `GIT_CONFIG_COUNT`) are where the prompt says.
- The suite (read whole): fixtures `fone`, `fshared`, `fdone`, `fquar`, `fgone`, `fpush`; the
  stand-in state tool and its call log; `Invoke-DhAct` takes the snapshot after the act's body
  (`$script:DhLastSnap = Get-DhSnap` follows `& $DhBody`), and C7's clock `$dhT0` is taken after
  `Invoke-DhAct` returns, so the fold-in the prompt names is still owed.
- `msedge.exe` exists at `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe` (`ls`).
- `CONTRIBUTING.md` "Releasing": `scripts/keel-release.ps1` previews, refuses unless GitHub's run
  for the exact `main` commit succeeded, and `-Apply` pushes `release` and the tag atomically.
- `keel-state.ps1 status -Report` in keel (exit 0, 623841 bytes, saved to this phase's scratch
  `report.json`): top-level keys `report, project, root, shared, changePath, remote, actionable,
  next, nextLine, others, unowned, unfinished, folders, state`. `next` is `{kind: phase, id:
  W104.3}`; `unfinished` holds 8 phases, each with `id, ws, stage, owner, next, reasons, folder`;
  `folders` maps every phase id to its folder. The stored state's keys are `schema, project, root,
  title, created, updated, plannedUnder, status, goals, nodes, phases, versionAcks`; node fields
  include `role, kind, parent, goals, needs, order, title, groups, status`; phase fields include
  `ws, scope, actor, kind, runOrder, stage, gates, owner, needs, continues, promptPath`.
- **The report names no person for this machine.** Its object is built in `Write-StatusReport`
  (wrapper) from exactly the keys above; `others` carries `person, name, text, ids` for each OTHER
  person with pending work. Over keel's report, the registered person's name (read from
  `progress/people/p-3f0f.json`, `grep -o -F <name> | wc -l`) occurs once, inside a handoff line's
  text; the same count over plain `status` output prints 15 (the control: the instrument finds the
  name where the owner fields print it). The "this machine is not registered" note is a plain `Say`,
  not `-Act`, so no report entry carries it (wrapper, `$stMine` block in the `status` arm).

Not read: GitHub's run for `fd4e507` (a records-only commit; the release needs a run for the
release commit, which does not exist yet); the other suites' bodies beyond the rows the prompt
names (this phase changes the dashboard suite only, unless the person gap below changes that);
how long the dashboard suite takes alone (the prompt's own "not checked"); how the tree renders at
keel's size (measured at implement, by hand).
