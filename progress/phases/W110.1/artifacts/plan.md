# W110.1 - plan

"The old tool" is `keel-state.ps1`, blob `a6ab54d8`. "The wrappers folder" is
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/`.

## Names

Both searches for the names were run again with a control. `git grep -lE` finds `keel_state` and `keel\.cmd` in no
tracked file; the same command finds `keel-state\.ps1` in 365.

| Thing | Path | Why this name |
|---|---|---|
| the package | `keel_state/` in the wrappers folder | an importable name, and no file in the repository holds it today |
| the launcher, shell | `keel`, no extension, in the wrappers folder | one short name, typed on every call after W110.5 |
| the launcher, Windows | `keel.cmd`, beside it | the same name; no file in the repository holds `keel.cmd` today |
| the forwarder | `keel_state/forward.ps1` | the spec puts it in the package's folder until W110.5 |
| the comparison script | `scripts/compare-state-tools.py` | given by the spec |

## Changes:

**New, in the package** (standard library only, no module over 1,500 lines). One module per subject; where a subject
outgrows its file it is split by subject, never by line count.

| Module | Holds |
|---|---|
| `main.py` | the entry the launchers start: puts the package's parent on the path, checks the Python version, calls `cli` |
| `cli.py` | the start-up order of the old tool, the table of verbs, the help text, and the refusal of forms not built yet |
| `options.py` | the parameter table and PowerShell's binding rules, `investigation.md` section 2 |
| `psrules.py` | what PowerShell does and Python does not: sorting, comparing, `-f` alignment, rounding |
| `psjson.py` | reading and printing JSON as Windows PowerShell 5.1 does |
| `out.py` | `Say`, `Fail`, the report capture of `status -Report`, and output in the console's code page |
| `proc.py` | the one function that starts a process, and the outward block |
| `paths.py` | the state home, finding the project from the working folder, linked worktrees, the project's configuration |
| `stamps.py` | times: parsing, UTC and local forms |
| `state.py`, `shared.py`, `merge.py` | the per-machine layout; the shared layout; the problems a merge leaves |
| `plan_items.py`, `needs.py`, `order.py` | goals, nodes and phases; what waits on what; the walk that names what is next |
| `binding.py` | whether what a verify verdict covered has moved; dispatches never closed |
| `remote.py`, `handoffs.py` | commits not pushed; the last handoff |
| `signals_store.py`, `outbound.py` | the signal and item stores; titles, bodies, project codes and private-name findings |
| `verbs_status.py`, `verbs_plan.py`, `verbs_projects.py`, `verbs_signals.py` | the verbs |
| `locks.py`, `files.py` | the same Windows mutex as the old tool, needed by the forms that take it; guarded writes, needed only for the two code files below |

**New, beside it:** the two launchers, the forwarder, and `scripts/compare-state-tools.py`.

**Changed:** `.gitattributes`, one pin so that the shell launcher `keel` stays LF and `*.cmd` CRLF on every machine
(a CRLF shell script does not start); `CHANGELOG.md`; `plugins/keel-workflow/.claude-plugin/plugin.json` 0.95.0 to
0.96.0; `.claude-plugin/marketplace.json` the same and the marketplace version 0.107.0 to 0.108.0; `README.md` and
`ARCHITECTURE.html` rebuilt by `scripts/gen-suite-docs.ps1 -Write`.

**Not changed:** the old tool, every skill, the hooks, the suites. No tag.

## Every verb and form that writes nothing

From `investigation.md` section 1. The new tool answers these and no others. `-Path <folder>`, the folder to start
from, goes with every form that finds a project: `resolve`, `repos`, `status`, `tree`, `goal-coverage`, `order` and
`items`.

1. no verb: the help text
2. `resolve`, `resolve -Json`
3. `list`, `list -Json`
4. `repos`
5. `status`, and with `-Phase`, `-Brief`, `-Actionable`, `-Json`, `-Report`, `-Report -Remote`
6. `tree`
7. `goal-coverage`
8. `order` with none of `-Set`, `-Id`, `-Before`, `-After`, `-First`, `-Last`
9. `signals`, and with `-Kind`, `-Project`, `-Id`, `-Cluster`, `-Brief`
10. `items`, `items -Id`
11. `signals-target` with neither `-Repo` nor `-Clear`
12. `signals-name` with none of `-Project`, `-Allow`, `-Clear`
13. `signals-push` without `-Apply`, with `-Id`, `-Repo`, `-Clearance`. It may create the machine's code and a
    project's code in the state home, as the old tool does (`investigation.md` section 1)
14. `signals-relink` without `-Apply`: the `-From` form and the `-Issue` form

**The refusals compared:** every refusal these forms can reach, by its exit code and text:

- for every verb that finds a project: no project (91), a `-Path` that does not exist (90), no stored state (91), and
  in the shared layout no `project.json` (91) and a progress file that cannot be read (90). `tree`, `goal-coverage`,
  `order` and `repos` are not known to have others of their own;
- for every verb but `signals-target`, `list` included: a malformed `-Repo` (90), refused before the verb runs;
- an unknown verb (90); a malformed and an undeclared phase (90, 94); the `-Report` combinations (90); a bad kind; a bad
  and an unknown signal or item id; no destination; no gh; a `-Clearance` with no id or no reason (90, 95); and the
  `signals-relink` refusals. The help has none.

The list is a floor: while porting, each `Fail` in a function these forms call gets a case, and the comparison script
prints the count of them.

**A verb or form that writes** exits 90 from the new tool with one line saying it is not built yet and that nothing
was written. W110.2 replaces that line. The comparison script runs each of the 35 writing verbs and each writing form of the
other five, such as `order -Set` and `signals-push -Apply`, and requires exit 90 and no stored byte changed.

## How each part is built

1. **Porting is by function, not by redesign.** Each old function gets one Python function with the same order of
   reads, so that a difference is found by reading the two side by side. The comments that say why a rule exists are
   shortened and kept.
2. **The launchers.** Each tries `python3`, `python` and, on Windows, `py -3`, and takes the first that runs a one-line
   version test with success. A name alone proves nothing, because Windows puts an alias called `python3` on the path
   where no Python is installed. With none, one line names version 3.9 and the exit is 90. Python is started with
   `-I -S` and `-X pycache_prefix`, pointing at a per-user cache folder outside the plugin and outside the state home.
3. **The forwarder** quotes each argument itself, finds Python by the same test, and starts it directly, because a
   `.cmd` file loses everything after a line break.
4. **One function starts every process.** The callers ask the outward block first and print the old messages; the
   function asks again and refuses with an error of its own, for gh and for the git commands that reach a remote.
5. **The comparison script** builds one fixture of each layout in a scratch folder, copies it twice, runs the old tool
   on one copy and the new on the other, and compares exit code, standard output, standard error and every stored byte.
   It replaces the two copies' paths, times within the run, and codes made during the run, and nothing else. It has
   four uses: the fixtures; `--projects`, the real projects in copies, which prints counts only; `--self-test`, the
   three planted faults; and `--new` and `--python`, which name another copy of the package or another Python.
6. The fixtures hold what a real store rarely has: old stamps with no offset, a waiting, an escalated, an abandoned
   and a handed-over phase, needs met and unmet, an open re-plan, a workstream out of the order, a stale handoff, a
   concluded project, merge leftovers in the shared layout, non-ASCII text, and signals in every state.
7. **The calls to git and gh are compared too.** Each fixture project is a git repository whose `origin` is a local bare
   repository, in these conditions: level with it, ahead, behind, a branch not there, and an origin that does not
   exist. A declared repo is on its branch, on another branch, on a detached HEAD, and missing. A fake gh first on the
   path answers `signals-push` and `signals-relink` from files (public, private, an error, a matching title, a
   different one) and logs its calls, and the two tools' logs are compared. The outward block switches itself on when
   the state home is under the temp folder, so these cases run with `KEEL_OUTWARD=allow`, and nothing they can reach is
   outside the machine: the script refuses to start them unless gh on the path is the fake and every `origin` is a
   local folder. A second set runs with the block on.
8. **The shell launcher's executable bit** is set when the file is staged (`git add --chmod=+x`), because this
   repository records no file modes from Windows, and Linux and macOS would refuse to run it. `git ls-files -s` must
   show 100755.

## Differences from the old tool, stated in advance

The first two are allowed by decision D9 of the spec, made by the operator on 2026-12-29 after this plan's review.

- **A command line PowerShell itself cannot bind** exits 1 in both. The old tool's text there is PowerShell's, with
  the script's own path, a position and a category, wrapped to the console. The new tool prints PowerShell's first
  sentence after `KEEL-STATE: `. The comparison for these lines is the exit code and that sentence.
- **`-?`** shows PowerShell's own help page in the old tool and the verb list in the new one.
- **The PowerShell 7 refusal** has no counterpart, since no PowerShell runs the new tool.

## How each check is run

| Check | Run by |
|---|---|
| C1 | `wc -l` over the package; an import of every module under `python -I -S`; the same with `import requests` planted in a copy |
| C2 | both launchers from a copied folder with a space in its path; a path of `C:\Windows\System32` alone, where `py`, `python` and `python3` are first shown not to be found (`C:\Windows` itself holds `py.exe`); `git status --short --ignored` before and after ten calls |
| C3 | the forwarder in a copy whose entry prints what `options.py` parsed; the plain forwarder on the same list |
| C4, C6, C9 | `scripts/compare-state-tools.py`, its `--self-test`, and `--python` with 3.9.25 |
| C5 | `scripts/compare-state-tools.py --projects`, `KEEL_OUTWARD=block` |
| C7 | `git hash-object`; a search under `plugins/` for `keel_state`, `keel.cmd` and `wrappers/keel` with no `-` after it, leaving out the package and the two launchers, `wrappers/keel` and `wrappers/keel.cmd`, which must name what they start; a name planted in a copy of a skill is found; the commit check on the staged change |
| the writing verbs and forms | `scripts/compare-state-tools.py`: exit 90 and no stored byte changed, for each |
| the executable bit | `git ls-files -s` on the staged launcher |
| C8 | a parse of the package's source with Python's `ast`; a fake gh that logs its calls |

Order of work: options, output, JSON and sorting first, each compared with PowerShell alone; then the two layouts;
then the comparison script; then the verbs, `status` last; then the launchers and the forwarder; then the release files.

## The charter's eleven questions

1. **A new thing where deepening would do?** Yes, by decision D1 of the spec: the old tool cannot run off Windows.
2. **A fact with two homes?** Yes, until W110.5: two programs hold one set of rules. The old one is frozen by check C7
   and the comparison script reports any difference between them.
3. **A cache in a file?** Yes: Python's compiled files, outside the plugin and the state home. Python checks each
   against its source on every run, so a stale one is never used.
4. **A rule held only by prose?** No.
5. **Enforcement raised without a cited failure?** The second outward check inside `proc.py` is one. The old tool's
   comment rejects it for want of a cited failure; the spec's check C8 asks for it. It changes no output.
6. **A plugin hook?** No.
7. **A stage reached without its gates?** No. The new tool cannot record a gate.
8. **An unmeasured claim about live state?** No; Linux and macOS are stated as not proven.
9. **A contract tightened for a project in flight?** No. No skill names the new tool.
10. **One project's signal treated as every project's?** No.
11. **Solved elsewhere?** Comparing an old and a new program on the same input is a known method for a rewrite, and is
    the one used.

## Not decided here

The review found one point for the operator, the wording for a command line PowerShell cannot read; they decided it
(D9 of the spec, which also amends W110.1-C4). The scope, the language and the push are in the approved spec. The
push to `main` is asked for at the human gate.
