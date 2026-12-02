# W92 - Keel's fresh project starts in the product

**Status: DELIVERED 2026-12-01.** · **Created:** 2026-11-30 · **Last updated:** 2026-12-01

**Parent:** E3
**Goals:** G5, G7
**Repos:** keel (the product) in W92.1 and W92.2; W92.3 declares none and writes the old records
folder and `~/.keel`
**Source:** E3 ledger row 4 (`plan/epics/E3_one-public-repo.md`); planned at W92.0, 2026-11-30
**Related:** W89 - put keel's project at the product's top and taught the validator to set its
records paths aside. W90 - shared progress names machines and projects by code, so the fresh
project's progress can be public. W91 - the working rules the product now holds. W93, W94, W95 -
carried into the fresh project by W92.2 and run there.

<!-- keel:phases W92.1,W92.2,W92.3 run=W92.1,W92.2,W92.3 -->

This spec is written to be copied into the public product unchanged (D10): it names no user folder,
no machine and no other project on this machine. A path under the user folder is written from `~`.
From the product, the old records folder is `../keel-records/keel`.

---

## 1. The finding

E3 ledger row 4 asks that, from a product checkout, `keel-state.ps1 status` resolves a fresh project
`keel` whose progress is shared through the repo, with the seven goals word for word, a short new
charter whose first decision is one public repo, E3's ledger and decisions rewritten into the fresh
records without private names, and E3's unfinished workstreams carried over; that the old folder no
longer resolves to `keel`, every write the old state needs landing before that; and that this
machine's local pointers name the product.

Planning found one thing the ask did not say: as keel stands, starting a project in the product
would silently destroy the old records. Keel names a project's state folder after the leaf of the
project's folder, both folders end in `keel`, and `init-project` overwrites an existing state with no
warning. So W92 first fixes that in keel (D1), then starts the fresh project beside the old one with
the old state set aside for the few commands that create it, and switches the old folder off last,
from inside the fresh project.

**Measured 2026-11-30, keel-records `19c0509`, product `8c2bc2d` (keel 0.96.0), both equal to
`git ls-remote origin refs/heads/main`:**

- **The slug rule.** `keel-state.ps1`, function `Resolve-Project`: the slug is `Split-Path -Leaf` of
  the folder holding the nearest `keel.json`; `Get-StatePath` is `~/.keel/projects/<slug>/state.json`.
  A project whose `keel.json` says `"progress": "repo"` reads `progress/` and never `state.json`, and
  its `~/.keel/projects/<slug>/phases/<id>/` is per-machine scratch (function `Get-PhaseDir`).
- **`init-project` overwrites a same-leaf project's state.** Its arm takes the slug from the folder's
  leaf, refuses only an existing `keel.json` (`Fail 90 "'$cfgPath' already exists. A project is
  initialised once..."`) and an enclosing project, writes `keel.json` itself, then writes `state.json`
  through `Write-GuardedJson`, whose unchanged check skips a path never read. A scratch probe
  (`USERPROFILE` pointed into `%TEMP%`), probe E1: `init-project` in `e1\a\keel`, `add-goal G1`, then
  `init-project` in `e1\b\keel`, all exit 0; `status` from `e1\a\keel` then printed `keel - Project B`
  and `goals: 0`, and `state.json` held title `Project B`, root `...\e1\b\keel`, 0 goals. Control:
  `init-project` in `e1\c\other`, a different leaf, left the `keel` state's title at `Project B`.
- **The two can live side by side with the old state set aside.** Probe E2 (this machine's
  `machine-code.txt` copied into the scratch home): the per-machine `state.json` renamed
  `state.json.hold`; in a git repo `e2\product\keel`, `init-project`, `add-goal G1`, commit,
  `share-progress` (exit 0, `3 progress file(s)`); the hold renamed back. `status` from
  `e2\records\keel` printed `keel - Old records`, `goals: 1`; from `e2\product\keel`,
  `keel - Fresh product project`, `goals: 1`. The state folder then held `state.json` and
  `state.json.shared-2026-11-30`.
- **A folder with no `keel.json` resolves nothing.** Probe E4: with `e2\records\keel\keel.json`
  removed, `status` there exited 91 (`No keel project here`), while `status` from the product folder
  still read at exit 0. Probe E3: a folder renamed `keel-old` with its state folder renamed to match
  still resolved and took a write (`add-goal G2`, exit 0).
- **`share-progress`** (its arm): needs a clean work tree, `git config user.name`, and no `progress/`
  yet; writes `progress/`, sets `"progress": "repo"` in `keel.json`, renames this machine's
  `state.json` to `state.json.shared-<date>`. `git config user.name` is set in the product.
- **`close` stores no reason.** Its arm sets only `status = 'DELIVERED'` and `closedAt`; `abandon`
  stores `-Detail` as `abandonedReason`.
- **Which state `list` reads.** Function `Read-KnownProject` reads `state.json` when present and only
  otherwise `state.json.shared-*`.
- **Signals are keyed by project name.** `~/.keel/signals/` holds 173 records (`ls | wc -l`), 121 of
  them with `"project": "keel"` (`grep -l '"project": *"keel"' ~/.keel/signals/*.json | wc -l`; a
  count of occurrences reads higher, because a sighting repeats the field). The `resolve-signal` arm opens `~/.keel/signals/<id>.json` with no project
  resolution, so W93 needs neither folder to resolve.
- **The old state.** `~/.keel/projects/keel/` holds `state.json` and 206 phase folders, workstream
  prefixes W21 to W95 (198M by `du -sh`). The phase folders of W93.0, W94.0 and W95.0 are empty
  (`ls` of each printed nothing).
- **The old folder's pre-commit.** `.githooks/pre-commit` here runs the product's `keel-index.ps1`
  and refuses on any non-zero exit; `keel-index.ps1` exits 91 with `No keel project found by walking
  up from ...` when no `keel.json` is found.
- **Goal texts.** `tree` prints the seven goals as the old state holds them. Against `CHARTER.md`
  section 4 here, the words are the same and the punctuation differs: every charter row ends with a
  full stop and no `tree` line does; the state's G1 has no comma before "and months"; G2 has a
  hyphen where the charter has a dash; G6 has no bold and a colon where the charter has a dash.
- **The product holds no records yet.** `ls -a` at the product's top: no `keel.json`, `CHARTER.md`,
  `plan/`, `record/`, `reference/` or `progress/`. `check-suite-docs.ps1` sets the records paths aside
  once the index holds a `keel.json` (its "records paths" block) and runs its index check only when
  `keel.json` exists. Its section 25 refuses a user folder path in three spellings: after a drive
  letter and a colon, after a POSIX drive folder (`/c/`), and the encoded form with two hyphens
  (its comment "WHAT IT REFUSES" and the pattern beside it).
- **The product's untracked pointer.** The product's `CLAUDE.local.md` says a session working on keel
  starts in `../keel-records/keel`.
- **Memory notes.** `~/.claude/projects/<the old folder, encoded>/memory/` holds 9 notes
  besides its `MEMORY.md` index; `~/.claude/projects/<the product folder, encoded>/memory/` holds 7
  besides its `MEMORY.md`, lacking
  `repl-text-readers-normalise-line-endings.md` and `worktree-sessions-in-keel-records.md` (`ls`).
- **Hooks.** The product's `.claude/settings.json` runs the plugins gate, the rule hints, the script
  rules and session start from `${CLAUDE_PROJECT_DIR}/scripts/`. This folder's `.claude/settings.json`
  runs the gate and session start through `../../keel/scripts/`.
- **Session start.** `scripts/keel-session-start.ps1`, function `Test-SessionOnKeel`: the open-signal
  line shows inside the product's tree, or where the nearest `keel.json` declares a repo resolving to
  the product.
- **The sed rule.** Re-taken in this shell (Git Bash, GNU sed): on `a|b`, `sed -n 's/[|]/X/p'` and
  `sed -n 's/|/X/p'` each print `aXb`; `sed -n 's/\|/X/p'` prints `Xa|b` (an empty alternation,
  matching at the start); `sed -n 's/[\][|]/X/p'` prints nothing. On `a\|b`, `sed -n 's/[\][|]/X/p'`
  prints `aXb`. So an escaped pipe is alternation, a literal pipe is `|` or `[|]`, and the two
  characters `\|` are `[\][|]`. W91's handoff said "match a literal pipe with `[\][|]`", which is
  wrong; W91 spec section 8's lesson is about matching the text `\|`.
  `grep -n -i sed .claude/rules/shell-and-measurement.md` in the product prints 9 lines at exit 0
  (line endings, `\r$` anchors, `sed -i`, and words containing "sed"), none about a pipe or
  alternation.
- **Suites that call `init-project`.** `grep -c init-project scripts/test-*.ps1` in the product:
  eight suites, 33 matching lines, some of them messages or comments rather than calls (17 in `test-shared-progress.ps1`, 6 in `test-signal-judgement.ps1`, 3
  in `test-quarantine.ps1`, 2 each in `test-items.ps1` and `test-outward-guard.ps1`, 1 each in three
  more).
- **Open work.** `keel-state.ps1 order`: #1 W92, #2 W93, #3 W94, #4 W95, #5 W73. `tree`: W73's only
  unfinished phase is W73.5 (actor self, `implementing`); W93 to W95 each hold only their planning
  phase. `goal-coverage`: G1 to G7 all claimed.
- **Shared progress writes the project folder's full path.** In the binding a passed verify stores
  (`keel-state.ps1`, the binding builder: `$bdTrees += [pscustomobject]@{ name = $BindProjectTree;
  dir = $bdRoot }`, and `dir = $bdTreeDir` for each declared repo), each tree's `dir` is a full path,
  and in a project that shares its progress that binding is written into
  `progress/phases/<id>/gates/verify/`. A scratch probe written by W92.0's fourth verify round (a
  shared project in a scratch home, `record-verdict` from ground to a verify `PASS`), in the run taken
  for this spec at W92.0's sixth iteration: `progress/` held 16 files, 11 of them JSON (`find`);
  `grep -rl Users progress` printed one path, the verify entry, which holds it in its `dir` field;
  control: the same search for the probe's person id printed 11 paths, every JSON file, so the search
  reads the whole tree. The
  product's `check-suite-docs.ps1 -CommitGate -UserPathsOnly` on that file in a scratch repo exited 1
  with `holds a user folder path`, also with `keel.json` staged; with `dir` replaced by a placeholder
  it exited 0. So no phase could be committed in a public shared project as keel stands.
- **Versions.** `git show HEAD:plugins/keel-workflow/.claude-plugin/plugin.json` in the product:
  `0.88.0`; `.claude-plugin/marketplace.json`: `0.96.0`; latest tag `v0.96.0`.
- **The name `keel-records` is publishable.** The product tracks `scripts/test-plugins-gate.ps1`,
  which holds `keel-records-sibling`, and the product's push check reads every tracked file against
  the private-names list; so no entry of that list is a substring of `keel-records`.

**Not read:**

- The old phase artifacts and `state.json` beyond the fields above: under E3 D1 nothing is copied from
  them except the goal texts and E3.
- Each open signal's text: W93's work.
- `keel-index.ps1` and `keel-plugins-gate.ps1` beyond the lines quoted: whether they behave once the
  product holds a `keel.json` is W92.2's check, not a premise here.
- Copies of either repo on other machines: outside E3 (E1 D9).
- Whether any suite reuses a leaf name inside one scratch home: W92.1-C5 runs every suite.

## 2. Scope decision - what this workstream does not repair

- **W93's, W94's and W95's work.** They are carried into the fresh project as registered workstreams
  with their planning phases, and nothing more.
- **Nothing is deleted** (E3 D9). The old `keel.json` is renamed, not removed (D7); the old state is
  moved to `~/.keel/frozen/keel-records/`, not removed (D8). W95 decides the archive.
- **A shared project beside a same-leaf per-machine project** still shares one per-machine scratch
  folder and one `list` row with it. W92.1 refuses only the overwrite (D6); the sharing is stated here
  as a limit and not repaired.
- **Copies on other machines** (E1 D9).
- **The old records' content** beyond the goal texts, E3's document and this spec.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-11-30 | Keel first refuses an `init-project` that would overwrite another project's state (W92.1, a release). The fresh project is then started beside the old one, with the old `state.json` set aside for its start and share and put back after (W92.2). The cut-over runs last, from inside the fresh project (W92.3). | **Decided by the operator**, 2026-11-30, approving option A put to them at W92.0's investigate gate ("proceed with recommendation"). Rejected: B, the same steps without the fix, filing the overwrite as a signal; C, renaming the old folder and its state folder to `keel-old`, which moves the folder every session opens in and the notes tied to its name. |
| **D2** | 2026-11-30 | Ids continue. W92 to W95 keep their numbers in the fresh project, new work starts at W96, and the fresh charter says in one line that earlier work is in the frozen private records. | **Decided by the operator**, 2026-11-30, approving option A put to them at W92.0's investigate gate ("proceed with recommendation"). Rejected: B, new work restarting at W1, and C, everything renumbered from W1; both make one id name two pieces of work on this machine. |
| **D3** | 2026-11-30 | The fresh project holds: `keel.json` (made by `init-project`, which writes empty `repos` and no docs root, as the project is the repo; `share-progress` adds `"progress": "repo"`); `CHARTER.md`, at most 8000 bytes, its sections what keel is, what done means, scope, goals and decisions, its first Decision row one public repo, and D2's line; E3's document rewritten with no private-names entry and no user folder path; this spec; goals G1 to G7 (D5); epic E3; W92, registered with `-Express` so that no W92.0 is made, holding W92.3; W93, W94 and W95 with their planning phases; needs W93 and W94 on W92, W95 on W93 and W94; the order W92, W93, W94, W95. | **Proposed by the planning session.** E3 ledger row 4 and E3 D8 give the content; the rest is what the wrapper needs to hold it. |
| **D4** | 2026-11-30 | The old state's last writes. At W92.2's enact: W73.5 abandoned with `-Detail` naming W94 and W73 closed (E3 D7); W92.3, W93.0, W93, W94.0, W94, W95.0 and W95 abandoned with `-Detail` naming the fresh project. After W92.2's record verdict, in the same session: `close -Ws W92`, the old project's handoff naming the fresh project, its index rebuild and commit. `close` stores no reason, so the pointer to the fresh project is written in W92.2's delivery record and in the E3 ledger amendment. | **Proposed by the planning session.** E3 ledger row 4 asks every write the old state needs to land before the old folder stops resolving; this lists them and puts each where the wrapper can take it. |
| **D5** | 2026-11-30 | A goal's text is the old state's registered text, byte for byte (what `tree` prints), in both the fresh state and the fresh charter's goals table. | **Proposed by the planning session.** The old state and `CHARTER.md` section 4 hold the same words with different punctuation (section 1); one wording in both places keeps one authority, and E3 D8's "word for word" holds on the words. |
| **D6** | 2026-11-30 | `init-project` refuses only when the slug's `state.json` exists. A slug folder holding only `state.json.shared-*` is not refused. | **Proposed by the planning session.** The overwrite is the data loss; a shared project beside a same-leaf per-machine one loses nothing (probe E2) and is stated as a limit in section 2. |
| **D7** | 2026-11-30 | The old folder stops being a project by `git mv keel.json keel.json.frozen`. Its `.githooks/pre-commit` is changed in the same commit to pass when the folder holds no `keel.json`, since its index check then has no project to read. Never `--no-verify`. | **Proposed by the planning session.** A rename stops the resolve walk (probe E4) and deletes nothing (E3 D9); the hook would otherwise refuse the commit at 91 (section 1). |
| **D8** | 2026-11-30 | W92.3 moves `~/.keel/projects/keel/state.json` and the phase folders on the list W92.2 writes in its step 1, except the four whose ids the fresh project also holds (W92.3, W93.0, W94.0, W95.0), to `~/.keel/frozen/keel-records/`, byte for byte. Those four stay, since the fresh project uses them; W92.2's step 1 moves any old file in them into the frozen copy's folder of the same name, before `share-progress` could copy it into `progress/`. It leaves `state.json.shared-*` and anything the fresh project has made. | **Proposed by the planning session.** `list` reads `state.json` before `state.json.shared-*` (section 1), so the old file must go for `list` to show the fresh project. `add-phase` makes a phase's folder when it registers it (`Ensure-Dir (Get-PhaseDir ...)` after `Write-State`), and a shared project's dispatch readings live in that per-machine folder (`Get-DispatchDir`), so the old registration of W92.3 has already made the folder W92.3 will use; moving it would take W92.3's own readings. Measured by verify round 2 of W92.0 with a scratch probe. |
| **D9** | 2026-11-30 | W92's close-out runs in the fresh project after W92.3. The friction recorded on W92.0 to W92.2 is in the old state, so W92.2's record session writes it out (`status -Phase` for each of the three) as `friction-export.txt` in the old W92.2 phase folder before the move, and files from the old project any signal it warrants. The close-out reads that file for its lessons, which it writes in general terms. | **Proposed by the planning session.** The fresh state holds only W92.3, so the close-out cannot read the earlier phases' friction through the wrapper, nor cite them in a signal. |
| **D10** | 2026-11-30 | From W92.2's enact on, the product's copy of this spec is the authority. This copy gets W92.2's delivery record and a closing line naming the product copy, and is not written again. | **Proposed by the planning session.** One authority per fact (charter P10). |
| **D11** | 2026-11-30 | W92.1 also stops shared progress writing a full path: in a project that shares its progress, the verify binding stores each tree's folder relative to the project folder (the project's own tree as `.`), never as a full path, and resolves it when it compares; a binding already holding a full path still compares as before (charter P24). Same release as the refusal. | **Decided by the operator**, 2026-11-30, approving option A put to them after W92.0's fourth verify round ("proceed with recommendation"). Rejected: B, a separate phase and release before W92.2; C, a signal for later with W92 paused, since the fresh project cannot commit a phase without it. |
| **D12** | 2026-12-01 | In the fresh project, goals G1, G2 and G6, which none of W92 to W95 claims, are marked `UNADDRESSED` with a reason (charter P22). Amends W92.2-C1, written from D5, to read: "Each of the seven goal lines `tree` prints from the product, with any trailing `  [UNADDRESSED]` mark removed, equals, byte for byte, the line `tree` prints for the same id from this folder (taken before the cut-over), and each row of the product `CHARTER.md`'s goals table carries the same text; the mark appears on G1, G2 and G6 and on no other goal. Control: the same comparison run on a copy with one character changed reports that goal." | **Decided by the operator**, 2026-12-01, approving option A put to them at W92.2's plan gate ("proceed with recommendation"). Plan review found that the fresh project would otherwise start with three goals neither claimed nor marked, against P22, and that marking them adds the mark to their `tree` lines, which C1 as written compared whole. The goal texts stay byte for byte (D5). Rejected: B, leaving them unmarked with the warning standing; C, a carried workstream claiming a goal it does not serve. |
| **D13** | 2026-12-01 | W92.3-C9's handoff clause, written from D4, is amended to read: "the old folder's `git log --name-only` holds, in or after the commit carrying the spec append of W92.2's delivery record, a commit adding a file under `plan/handoffs/` whose `## Next` names the product, with `reference/INDEX.md` in the same commit, and that handoff's `Written:` stamp is later than W92.2's `record` verdict time in the old state". The rest of C9 stands. | **Decided by the operator**, 2026-12-01, approving option A put to them at W92.3's plan gate ("proceed with recommendation"). Measured at W92.3's investigate gate: one commit in the old records repo, `f7a61eb`, carries both the spec append and the handoff with `reference/INDEX.md`; the handoff is stamped `Written: 2026-12-01T18:47:52`, after W92.2's record verdict at 18:47:13. D4 asks for the handoff, its index rebuild and a commit, not a separate commit; C9 as written predicted a commit shape. Rejected: B, keeping the clause, which fails unless the handoff is re-committed after the fact; C, recording C9 failed. |
| **D14** | 2026-12-01 | W92.3 pushes the product once, at enact, carrying D13 and D14, the index and W92.3's progress through enact. The record gate's commit (the delivery record, the section 5 append, the index, the record verdict) is local and reaches `main` with the next push, W96's. Amends, for W92.3, the section 4 row's enact column and section 5's "committed and pushed in the product at enact and at the record gate". W92.3-C8's last clause is amended to read: "and `git ls-remote` shows W92.3's enact commit on the product's `main` (`post-enact`); the record commit passes its own pre-commit and goes out with the next push". | **Decided by the operator**, 2026-12-01, approving option 1 put to them during W92.3's plan gate ("proceed with recommendation"). Measured then: every push to the product runs the pre-push `check-suite-docs.ps1 -Strict`, twelve suites and 1,284 cases, about an hour, whatever the push changes; W92.2 pushed twice and ran it twice, the second time on a push holding only records. W96, placed next, makes records-only pushes skip the suites and moves the slow suites to checks on GitHub. Rejected: two pushes as planned; pausing W92.3 for W96 first, which costs the same wait. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W92.1** | `init-project` refuses at 90, writing nothing, when the folder's leaf names a project whose `state.json` is on this machine, its message naming that project's root and saying to rename the folder (D6); in a project that shares its progress, the verify binding stores tree folders relative to the project, not as full paths, and older full-path bindings still compare (D11); suite cases and controls run at `-Strict`; the sed rule in the product's `.claude/rules/shell-and-measurement.md`; `CHANGELOG.md`, both versions, both inventories; release | agent | keel | - | the product: `keel-state.ps1`, a suite, the rules file, `CHANGELOG.md`, the two manifests, `README.md`, `ARCHITECTURE.html` | push to `main` and release |
| **W92.2** | The fresh project started in the product (D1, D3, D5): the old `state.json` hashed and set aside, `init-project`, the goals, E3, W92 with W92.3, W93 to W95, needs, order; `CHARTER.md`, E3's document and this spec written in; index; local commit; `share-progress`; the old state put back and hashed again; local commit. Enact: push; the old state's last writes (D4). Record gate: the W92.3 prompt written in the product and registered in the fresh project, the delivery record appended to both spec copies (D10), committed and pushed in the product; then D4's after-record writes and D9's export | agent | keel | - | the product's top folder and `progress/`; the old state | push to public `main`; the old state's terminal writes |
| **W92.3** | Run in the fresh project: the old folder's `keel.json` renamed and its pre-commit changed (D7); the old state moved (D8); this machine's local pointers name the product, from a closed list of four: the product's memory notes (the two missing ones added, adapted to the product), the old folder's memory notes (a note that keel work is in the product), the product's `CLAUDE.local.md` (keel's records are here), the old folder's `.claude/settings.json` hooks (pointing at the product's scripts) | agent | none | - | `act-log.md`: the old folder, `~/.keel`, the four pointers | commit and push in the old records repo (private); W92.3's progress files committed and pushed in the product |

**Run order: W92.1, W92.2, W92.3, which is numeric.** W92.2 needs W92.1, because it starts the fresh
project under the release carrying the refusal. W92.3 needs W92.2 in this project; in the fresh
project W92.3 is registered by W92.2 with no need, since W92.2 does not exist there.

## 5. Phases in detail

### Phase W92.1 - keel refuses a same-name start, shared progress stops writing full paths, and the sed rule

`init-project` stops overwriting. Before it writes anything, it checks whether
`~/.keel/projects/<leaf>/state.json` exists, and if so exits 90 having written nothing, naming the
root stored in that state and saying that a project's name comes from its folder's name, so the new
folder must be renamed. This is a tightening of a public verb (charter P24); it touches only a new
project's first command, so no project in flight changes. In a project that shares its progress,
the binding a passed verify stores names each tree's folder relative to the project folder (`.` for
the project itself, the `keel.json` path for a declared repo) and resolves it against the project
folder when it compares, so no full path reaches `progress/` (D11); a binding written by an older
keel, holding a full path, still compares as it did. A per-machine project's binding, kept in its
own `state.json` on this machine, may stay as it is. The sed rule goes into the product's
`.claude/rules/shell-and-measurement.md` as the three facts in section 1, worded as that file's other
rules are. Docs move with the change: a `CHANGELOG.md` entry with no record id, keel-workflow and the
marketplace each one increment above `HEAD`, both inventories regenerated, then a release.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | `init-project` exits 90 when the leaf's `state.json` exists | W92.1-C1 |
| R2 | ... writing nothing | W92.1-C1 |
| R3 | ... its message naming the existing root and saying to rename the folder | W92.1-C1 |
| R4 | a suite case and control, run at `-Strict` | W92.1-C2 |
| R5 | the sed rule in `.claude/rules/shell-and-measurement.md` | W92.1-C3 |
| R6 | `CHANGELOG.md`, both versions, both inventories | W92.1-C4 |
| R7 | release | W92.1-C6 |
| R8 | in a shared project, the verify binding stores tree folders relative to the project, never a full path | W92.1-C7 |
| R9 | ... and still compares a binding an older keel wrote with full paths | W92.1-C8 |
| R10 | suite cases and controls for R8 and R9, run at `-Strict` | W92.1-C7, W92.1-C8 |

W92.1-C5 bounds the phase (every suite still passes) and covers no requirement.

**Actor:** agent

**Checks - each must be able to fail:**

- **W92.1-C1** - In a scratch home inside `%TEMP%`: `init-project` in `a\keel`, `add-goal G1`, then
  `init-project` in `b\keel`. The second exits 90; the first project's `state.json` SHA-256 is
  unchanged; `b\keel\keel.json` does not exist; the message contains the first project's root and
  the word `rename`. Control: `init-project` in `c\other` exits 0. Broken case, measured 2026-11-30
  against HEAD's wrapper (probe E1, section 1): the second call exits 0 and the first state's title
  becomes `Project B`. (from D6)
- **W92.1-C2** - The rows for C1 and its control are in a suite that `check-suite-docs.ps1 -Strict`
  runs, and run against HEAD's wrapper (the suite's `-AgainstWrapper` or equivalent) the case row
  fails while the control row passes. Broken case: a suite whose case row passes against HEAD's
  wrapper is not testing the refusal; HEAD's wrapper exits 0 on the second call (probe E1).
- **W92.1-C3** - `.claude/rules/shell-and-measurement.md` states that an escaped pipe is alternation,
  that a literal pipe is `|` or `[|]`, and that the two characters `\|` are `[\][|]`; and each part,
  re-run on `a|b` and `a\|b` as in section 1, prints what section 1 records (`aXb`, `aXb`, `Xa|b`,
  nothing; `aXb`). Broken case, measured 2026-11-30: the handoff's wording, a literal pipe matched by
  `[\][|]`, prints nothing on `a|b`.
- **W92.1-C4** - The `CHANGELOG.md` entry says what changed and why with no record id; keel-workflow's
  `plugin.json` and its marketplace entry each read one increment above
  `git show HEAD:<path>`; `check-suite-docs.ps1 -CommitGate` exits 0 on the staged change. Broken
  case: the validator refuses a missing entry or a version not moved (its sections on docs and
  versions), which is why the commit gate decides this.
- **W92.1-C5** - `check-suite-docs.ps1 -Strict` exits 0 with every suite's summary line parsed. This
  is where a suite that runs `init-project` twice under one leaf in one scratch home would fail (33
  matching lines, section 1). Bounds the phase. Broken case: `-Strict` reports an unparseable or failing
  suite summary as a problem, not a zero.
- **W92.1-C6** - `post-enact`: `git ls-remote` shows `main`, `release` and the new tag at one commit.
  Its evidence exists only once the push and release have happened.
- **W92.1-C7** - In a suite run by `-Strict`: a shared project in a scratch home (a git repo, then
  `share-progress`), one phase recorded from ground to a verify `PASS`; no file under its
  `progress/` holds the scratch home's path (searched for the word `Users` and for the scratch
  root's own path), and the verify entry's project tree `dir` is `.`. Control in the same group: a
  file changed after verify makes the `human` gate print its moved-binding warning naming that file,
  so the relative folder still resolves; with nothing changed it prints no warning. Broken case,
  measured 2026-11-30 against HEAD's wrapper (section 1, the shared-progress full path item): the
  verify entry's `dir` holds the full path, and the case row fails. (from D11)
- **W92.1-C8** - In the same suite: a shared project whose verify entry was written by HEAD's wrapper
  (`dir` a full path) is then read by the new wrapper; its `human` gate exits 0, and prints the
  moved-binding warning exactly when a file changed after verify. Unmeasured: the old-entry fixture
  is built in W92.1; the row must be shown able to fail by running it once with the comparison of a
  full path disabled in a copy of the wrapper. (from D11)

**Repos:** keel
**Due:** -
**Enact:** push to `main`, release (`scripts/keel-release.ps1`).
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - the refusal could catch a suite fixture that reuses a leaf, and a relative binding
folder resolved against the wrong root would make the moved-binding warning fire on every gate or
never; C5, C7 and C8 find each.
**Out of scope for this phase:** the shared-and-per-machine sharing of one scratch folder (section 2);
any other verb.

#### Delivery record - W92.1 (delivered 2026-12-01)

keel 0.97.0 (`keel-workflow` 0.89.0), product commit `12504ad`, on the public `main`, `release` and
tag `v0.97.0` (`git ls-remote`: all three `12504ad6874303dac...`). `init-project` refuses at 90,
writing nothing, when the folder leaf's `state.json` exists, naming that project's root and saying to
rename the folder (D6). In a project that shares its progress the verify binding stores tree folders
relative to the project, resolves them against the project folder, and still compares an older
full-path binding (D11). Two further writers of a full path into `progress/` were found and fixed in
the same change, shown to the operator at the human gate: `share-progress` exports an existing
binding in the relative form, and stored binding error texts have their paths cleaned. Suite
`test-shared-progress.ps1` gains LEAF (3 rows) and RELDIR (10 rows), now 196 cases; the `sed` rule is
in `.claude/rules/shell-and-measurement.md`. Plan review: 7 findings, resolved in one iteration. One
verify round, C1 to C5, C7 and C8 PASS, C6 post-enact, answered after the release: PASS. Human gate
APPROVED 2026-12-01 ("proceed with recommendation"). One cosmetic help-comment indent left
unrepaired, stated. Docs impact: none. Remaining phases: unchanged. Full record: the phase folder's
`delivery-record.md`.

### Phase W92.2 - the fresh project starts in the product

The work runs in the product and in the old state, in this order:

1. Write down the list of phase folders under `~/.keel/projects/keel/phases/` (for D8), the files
   in each of W92.3, W93.0, W94.0 and W95.0 (the four ids the fresh project will also hold), and the
   SHA-256 of `~/.keel/projects/keel/state.json`. Move any file found in those four into
   `~/.keel/frozen/keel-records/phases/<id>/`, so that `share-progress` in step 6, which copies every
   file in a fresh phase's per-machine folder into `progress/`, publishes nothing of the old records.
2. Rename that `state.json` to `state.json.hold`.
3. In the product: `init-project -Title "keel - the tooling itself"`; `add-goal` G1 to G7 with the old state's texts (D5); `add-epic E3`;
   `add-workstream -Id W92 -Express` and `add-phase -Phase W92.3` (scope, actor and run order as in
   section 4, no need); `add-workstream` W93, W94, W95 with their needs; `order` as D3 says. Every
   title and scope is taken from E3's ledger as rewritten for the product, never copied unread from
   the old state, whose scopes can name other projects on this machine (W73.5's does).
4. Write `CHARTER.md` (D3), E3's document as `plan/epics/E3_one-public-repo.md` (ledger rows 1 to 7
   with their status, decisions D1 to D12, reworded where a sentence names something private), and
   this spec as `plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md`; build
   `reference/INDEX.md` with `keel-index.ps1 -Write`.
5. Commit locally (the commit check must pass; `share-progress` refuses a dirty tree).
6. `share-progress`; commit `progress/` and `keel.json` locally.
7. Rename `state.json.hold` back to `state.json` and take its SHA-256 again.

Nothing is pushed before the human gate. The patch is `git diff <base>..HEAD` over the local
commits. At enact: push `main`, then the old state's enact-part writes (D4), from this folder. At the
record gate: the W92.3 prompt in the product's `plan/prompts/`, registered with `revise-phase
-PromptPath` from the product; the delivery record appended to both spec copies (D10); committed and
pushed in the product. Then, in this folder: D4's after-record writes and D9's export.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the old `state.json` set aside and put back unchanged | W92.2-C3 |
| R1a | nothing of the old records copied into `progress/` by `share-progress` | W92.2-C3 |
| R2 | the fresh project resolves as `keel` from the product, its progress shared through the repo | W92.2-C2 |
| R3 | the seven goals, word for word, in state and charter (D5) | W92.2-C1 |
| R4 | E3, W92 with W92.3, W93 to W95, needs, order | W92.2-C2 |
| R5 | a short charter, first decision one public repo, D2's line | W92.2-C4 |
| R6 | E3's ledger and decisions rewritten into the fresh records | W92.2-C6 |
| R7 | no private-names entry and no user folder path in the fresh records | W92.2-C5 |
| R8 | this spec copied in | W92.2-C6 |
| R9 | pushed to `main` | W92.2-C7 |
| R10 | the old state's last writes (D4) | W92.2-C7 (enact part); W92.3-C9 (the after-record part, which follows W92.2's record verdict and so can only be checked by the next phase) |
| R11 | the W92.3 prompt registered in the fresh project | W92.3-C9 (written at W92.2's record gate, after W92.2's checks have run) |

**Actor:** agent

**Checks - each must be able to fail:**

- **W92.2-C1** - Each of the seven goal lines `tree` prints from the product equals, byte for byte,
  the line `tree` prints for the same id from this folder (taken before the cut-over), and each row
  of the product `CHARTER.md`'s goals table carries the same text. Control: the same comparison run
  on a copy with one character changed reports that goal. Unmeasured until W92.2 builds its
  comparison; it must print a mismatch on the changed copy before it is trusted. (from D5)
- **W92.2-C2** - The product's `keel.json` says `"name": "keel"` and `"progress": "repo"`; `status`
  from the product prints `KEEL: keel` and `goals: 7`; `tree` from the product prints E3, W92 holding
  W92.3 and no W92.0, and W93, W94, W95 each with its `W<n>.0` and its `needs:`; `order` prints W92,
  W93, W94, W95 in that order. Broken case, measured 2026-11-30: from the product today `status` exits
  91 (no `keel.json`). (from D3)
- **W92.2-C3** - The SHA-256 of the old `state.json` taken in step 1 equals the one taken in step 7,
  and `status` from this folder exits 0 and prints the same `phases:` figure it printed before step
  1; each file step 1 listed in the four shared-id folders is under
  `~/.keel/frozen/keel-records/phases/<id>/` and not in the original folder; and `share-progress`
  printed `0 artifact(s)`. Broken case: a hash taken after any wrapper write to the old state differs
  (every write moves `updated`); a file left in a shared-id folder is copied by `share-progress`,
  which then prints `1 artifact(s)` (measured by verify round 3 of W92.0 with a planted file in a
  scratch home). (from D1, D8)
- **W92.2-C4** - The product's `CHARTER.md` is at most 8000 bytes; its first Decision row's Decision
  cell says keel is one public repo; it carries a sentence saying earlier work is in the frozen
  private records. Unmeasured: the file does not exist yet; the byte count is `wc -c`, the rest a read
  of the named row and a search for `frozen`, with a control search for a word known present. (from
  D2, D3)
- **W92.2-C5** - `check-suite-docs.ps1 -CommitGate` on the product's local commits printed, for its
  private-names section, a ran line and not `NOT CHECKED`, and refused nothing; its user-path section
  refused nothing. Broken case: with no list the section prints `NOT CHECKED - no list at ...` and
  passes, which this check refuses to accept. (from E3 D10)
- **W92.2-C6** - The product's `plan/epics/E3_one-public-repo.md` holds ledger rows 1 to 7 and
  Decision rows D1 to D12, and the product's `plan/workstreams/W92_keel-fresh-project-starts-in-the-product.md`
  holds this spec's sections 1 to 7. Decided by counting, between the ledger heading and the next
  `## ` heading only, the rows that open `| 1 |` to `| 7 |`, the rows that open `| **D1**` to
  `| **D12**`, and `## 1.` to `## 7.` headings in the spec copy. Control, measured 2026-11-30 on this
  folder's E3 document: `awk '/^## 4. Decomposition ledger/{f=1} /^## 5/{f=0} f && /^\| [1-7] \|/'`
  printed 7 rows, and `grep -c '^| \*\*D[0-9]*\*\*'` printed 12; counted over the whole file the
  row pattern prints 14, because the manifest table repeats the numbers. The product's files do not
  exist yet.
- **W92.2-C7** - `post-enact`: `git ls-remote` shows the pushed commit on `main`; `tree` from this
  folder shows W73.5, W92.3 and W93 to W95 abandoned and W73 delivered. Its evidence is made by the
  enact step.

**Repos:** keel
**Due:** -
**Enact:** push to the product's public `main`; the old state's enact-part writes (D4).
  **Reversible:** partial (the push can be followed by a commit, but is published; the abandons are
  terminal) · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - while the old state is aside the old folder does not read it. Between steps 2 and
3 it exits 91; from step 3 until `share-progress` renames it in step 6, it reads the fresh project's
per-machine `state.json` (both slugs are `keel`; measured by verify round 2 of W92.0, which printed
`keel - Fresh product project` from the old folder in that window). So no wrapper call is made from
the old folder between steps 2 and 7, and a failure in that window is repaired by putting the hold
back before anything else; the hash in C3 says whether it came back whole.
**Out of scope for this phase:** switching the old folder off (W92.3); the open signals (W93).

#### Delivery record - W92.2 (delivered 2026-12-01)

Keel's fresh project is in the product, on the public `main` (`76ac9f7` the project, records and
index; `91d2122` its shared progress; `git ls-remote`: `main` at `91d2122...`). It holds G1 to G7
with the old state's texts, G1, G2 and G6 marked `UNADDRESSED` (D12); E3; W92 holding W92.3; W93,
W94 and W95 with their planning phases and needs; order W92, W93, W94, W95. The old `state.json` was
set aside for the start and put back unchanged (the same SHA-256 at steps 1 and 7); the four
shared-id folders were empty, and `share-progress` copied `0 artifact(s)`. A pre-flight of steps 3
to 6 on a scratch clone passed both commit hooks first. Plan review: 6 findings in one round,
resolved, one of them put to the operator (D12). One verify round: C1 to C6 PASS, C7 post-enact,
answered after the enact: PASS. Human gate APPROVED 2026-12-01 ("proceed with recommendation").
Enact: the push (pre-push `-Strict` clean), then in the old state W73.5 abandoned pointing at W94,
W73 closed, and W92.3, W93.0, W94.0, W95.0, W93, W94 and W95 abandoned naming the fresh project; W92
closed there after this record (D4). Docs impact: none. Remaining phases: unchanged. Full record:
the old W92.2 phase folder's `delivery-record.md`, in the frozen private records once W92.3 moves
them.

### Phase W92.3 - the old folder switched off, run in the fresh project

Run from the product, in the fresh project. The old folder's `keel.json` is renamed to
`keel.json.frozen` and its `.githooks/pre-commit` changed to pass when no `keel.json` is present
(D7). The old state and the phase folders on W92.2's list, except W92.3, W93.0, W94.0 and W95.0,
move to `~/.keel/frozen/keel-records/` (D8). Just before the move, after the old state's last write
(D4's after-record writes, made at the end of W92.2), the SHA-256 of the old `state.json` is taken
and written in `act-log.md`. The four local pointers on the closed list name the product. At enact
the rename and the hook change are committed and pushed in the old records repo. W92.3 runs in a
project that shares its progress, so its gate artifacts are written under the product's
`progress/phases/W92.3/artifacts/`, a public folder: they name files from `~` and from the product,
never by a user folder path, and they are committed and pushed in the product at enact and at the
record gate.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the old folder no longer resolves to `keel` | W92.3-C1 |
| R2 | no session-start line from the old folder | W92.3-C2 |
| R3 | the old state moved out of the projects home (D8), nothing deleted | W92.3-C3 |
| R4 | `list` shows the fresh project | W92.3-C4 |
| R5 | the product's memory notes name the product | W92.3-C5 |
| R6 | the old folder's memory notes say keel work is in the product | W92.3-C5 |
| R7 | the product's `CLAUDE.local.md` names the product as where keel work happens | W92.3-C5 |
| R8 | the old folder's hooks point at the product's scripts (already true at planning, section 1; kept true) | W92.3-C5 |
| R9 | the old folder's change committed through its hook and pushed | W92.3-C6, W92.3-C7 |
| R10 | W92.3's own artifacts in the product's `progress/` carry no private-names entry or user folder path, and are pushed | W92.3-C8 |

W92.3-C9 covers no requirement of W92.3: it covers W92.2's R10 (after-record part) and R11, which
land after W92.2's own checks have run.

**Actor:** agent

**Checks - each must be able to fail:**

- **W92.3-C1** - `keel-state.ps1 status` run in the old folder exits 91; run in the product it exits
  0. Broken case, measured 2026-11-30: in the old folder today it exits 0 (`KEEL: keel - keel - the
  tooling itself`). (from D7)
- **W92.3-C2** - `keel-session-start.ps1` run with the old folder as its working directory prints no
  line beginning `keel:`; run from the product it prints its `keel:` open-signal line. Unmeasured
  until the rename; the control (from the product) must print the line, or the check is not run.
- **W92.3-C3** - `~/.keel/frozen/keel-records/state.json` has the SHA-256 that W92.3's `act-log.md`
  records as taken just before the move; `~/.keel/projects/keel/` holds no `state.json`; every folder
  on W92.2's list other than W92.3, W93.0, W94.0 and W95.0 is under
  `~/.keel/frozen/keel-records/phases/` and not under `~/.keel/projects/keel/phases/`. Broken case: a
  copy instead of a move leaves `state.json` and the old folders in place, which the second and third
  clauses refuse; a hash taken any earlier, before the old state's last writes, differs (verify round
  3 of W92.0 measured a hash moving after one `abandon` in a scratch home); a move that also took the
  four would take W92.3's own dispatch folder, which `dispatch-open` then re-creates. (from D8)
- **W92.3-C4** - `keel-state.ps1 list` prints the `keel` row in its shared form (`shared: its
  progress is in its repo`). Broken case, measured 2026-11-30 by reading `Read-KnownProject`: while
  `state.json` is present the row prints `<n>/<m> phases delivered`. (from D8)
- **W92.3-C5** - Closed list of four: the product's memory folder holds 9 notes besides `MEMORY.md`,
  which carries one line for each; the two added notes name the product folder, not the old one, as
  where keel work happens; the old folder's memory folder holds a note, listed in its `MEMORY.md`,
  saying keel work is in the product; the product's `CLAUDE.local.md` no longer says a session starts
  in `../keel-records/keel`; the old folder's `.claude/settings.json` hook commands each reference
  `../../keel/scripts/`. Decided by `ls` counts and a search of each file. Controls, measured
  2026-11-30: the product's memory folder holds 7 notes besides `MEMORY.md` today (`ls`), so the
  count can fail; the product's `CLAUDE.local.md` today contains `../keel-records/keel`, so the
  search finds it when present. The settings clause is already true (section 1) and guards against
  W92.3 breaking it; its broken case is a hook command naming any other scripts folder.
- **W92.3-C6** - The commit in the old folder carrying the rename and the hook change was made with
  its hooks active (no `--no-verify`, `core.hooksPath` unchanged) and exited 0. Broken case, read
  from source 2026-11-30: with the hook unchanged, `keel-index.ps1` exits 91 and the hook refuses.
  (from D7)
- **W92.3-C7** - `post-enact`: `git ls-remote` on the old records repo shows the commit on `main`. Its
  evidence exists only once the push has happened.
- **W92.3-C8** - Each file W92.3 commits under the product's `progress/` passes the product's commit
  check: its private-names section printed a ran line, not `NOT CHECKED`, and refused nothing, and its
  user-path section refused nothing; and `git ls-remote` shows the commit on the product's `main`
  (this last clause `post-enact`, since the push is the enact step). Broken case: with no list the
  private-names section prints `NOT CHECKED - no list at ...` and passes, which this check refuses.
- **W92.3-C9** - W92.2's after-record writes and its prompt landed: in
  `~/.keel/frozen/keel-records/state.json` (read as JSON), node W92 has status `DELIVERED`, node W73
  `DELIVERED`, phases W73.5 and W92.3 and nodes W93, W94 and W95 carry an `abandonedReason`; the old
  folder's `git log --name-only` holds, after the commit carrying W92.2's delivery record, a commit
  adding a file under `plan/handoffs/` whose `## Next` names the product, with `reference/INDEX.md`
  in the same commit; `~/.keel/frozen/keel-records/phases/W92.2/friction-export.txt` exists (D9);
  and `status` from the product, run before W92.3 is delivered, prints a `brief:` line naming
  `plan/prompts/W92.3-prompt.md`. Controls, measured 2026-11-30: in today's old `state.json`, node
  W92 is not `DELIVERED` and W73.5 has no `abandonedReason`, so the read can fail; and `status` here
  today prints no `brief:` line (W92.0 has no prompt), so the search finds the line only when one is
  printed. The handoff and export clauses are unmeasured: neither file can exist before W92.2's
  record gate; each is a listing that fails when the file is absent. (from D4, D9)

**Repos:** none (`act-log.md`, naming each file and the commit hash)
**Due:** -
**Enact:** commit and push in the old records repo (private); commit and push W92.3's progress files
in the product (public).
  **Reversible:** partial · **Observable:** yes
**Waiting risk:** none
**Risk:** low - each step is a rename or a move, undone by its reverse.
**Out of scope for this phase:** the frozen note and the archive (W95); the open signals (W93).

#### Delivery record - W92.3 (delivered 2026-12-01)

The old records folder is no longer a keel project: `keel.json` renamed `keel.json.frozen`, its
pre-commit passing with one line when no `keel.json` is present (`bac154a`, through the hook, pushed
to its private `main`). The old state and 205 old phase folders are under
`~/.keel/frozen/keel-records/`, byte for byte (8033 files, one SHA-256 manifest before and after;
the state's hash taken just before the move and equal after). This machine's four pointers name the
product. D13 and D14 above were decided by the operator at the plan gate. Plan review: 8 findings
in one round, one escalated (D13). One verify round: C1 to C6 and C9 PASS, C7 and C8 post-enact,
answered after the enact: PASS (old repo `main` at `bac154a`; product `main` at `a6c8589`, its
pre-push `-Strict` 19:32:54 to 20:29:57, clean). Human gate APPROVED 2026-12-01 ("proceed with
recommendation"). The record commit goes out with the next push (D14). Docs impact: none. Remaining
phases: no phases remain. Full record: `progress/phases/W92.3/artifacts/delivery-record.md`.

## 6. Out of scope

- **The open signals** go to W93, the second machine to W94, the archive to W95 (E3 ledger).
- **Deletion of anything** (E3 D9, decided by the operator 2026-11-26).
- **Outside pull requests, checks on GitHub, templates and a security policy** (E3 D3, decided by the
  operator 2026-11-26).

## 7. Open questions

- ~~Whether the fresh project's ids continue or restart.~~ Answered 2026-11-30 at W92.0: continue (D2).
- ~~How the old folder stops resolving, and the order of W92's last steps.~~ Answered 2026-11-30 at
  W92.0: D1, D4, D7.

## 8. Process lessons

- **A plan that moves state between projects is rehearsed in a scratch home before verify, not
  reasoned through.** W92.0 reasoned about what the wrapper would do and took five verify rounds;
  three of them failed on a design defect outside the check rows, each found by a verifier's scratch
  probe of the wrapper's real behaviour: `add-phase` creates the phase folder, so D8's move would
  take W92.3's own; old-state writes scheduled after the hash moved it; shared progress wrote the
  project folder's full path. W92.2 rehearsed its whole sequence in a scratch home first and passed
  with one plan-review round and no failed verify. (W92.0 friction 5 to 8, read from the frozen
  export, D9.)
- **A check written for a later phase states the outcome it needs, not the shape that phase will
  give it.** W92.3-C9, written at W92.0, predicted a separate handoff commit; W92.2's record session
  made one commit holding both, and the check needed an operator amendment (D13) over a guess about
  commit shape. (W92.3 friction 2.)

## 9. Was it worth it

*Judged 2026-12-01 at close-out, against the charter's section on what "done" means and the goals W92
claims, G5 and G7: the charter has no "Why this is worth doing" section, so the first rung of the
ladder was unavailable, and this broader standard is the weaker test.*

**Did it achieve what it was for?** Yes. Keel's own project now runs from the product and shares
its progress through the repo (G7): `resolve` from the product finds `keel` (exit 0), the old folder
no longer resolves (exit 91, re-taken at close-out), and W92.3 ran its eight gates through the shared
progress. For G5 the gain is indirect: a clone of the product now carries keel's plans and records,
and the defects found on the way (a same-name start replacing another project's state, full paths
in shared progress) were fixed in W92.1 before anyone else could meet them.

**Is the declared order still right?** W96 ahead of W93 is right: every push currently runs about an
hour of suites, and W93, W94 and W95 each end in pushes. W93 and W94 are unblocked by this close. One
thing to re-judge in W95's planning: the old records are already frozen under `~/.keel/frozen/` by
W92.3, so W95 may shrink to the archive alone. Nothing is proposed for dropping now.
