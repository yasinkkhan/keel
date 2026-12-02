# E3 - keel is one public repo, built as a product

**Status: PLANNING - 7 of 7 areas decomposed.** · **Created:** 2026-11-26 · **Last updated:** 2026-12-02

**Groups:** the product changes one public repo needs, the working rules rewritten for the public repo, and the move of keel's own plans and records into it from a fresh start
**Parent:** project root
**Goals served:** G3, G4, G5, G7
**Source:** W86.0's investigate gate, 2026-11-26, where the operator chose one public repo (E1 D12), and
W88.1, which decomposed it. The measurements are in W88.1's `grounding.md` and `investigation.md` and in
W86.0's, in the frozen private records.

---

## 1. What "done" means for this epic

A fresh clone of `yasinkkhan/keel` on another Windows machine is enough to develop keel and to run
keel's own phases (keel is Windows only for now, E1 D4). Keel's plans, records, progress and live open
signals live in that repo; nothing in it names the operator's other projects or carries a user folder
path; the old private records are frozen and archived, and nothing reads them.

**Not part of done:** taking outside pull requests, checks on GitHub, issue and pull request templates,
and a security policy (D3). Deleting the old records (D9).
Amended 2026-12-01 (D13): the suites run as checks on GitHub after a push that changes code; the
rest stands.

## 2. Scope boundary

- **Outside contributions and product polish** go to a later epic: whether pull requests are taken, and
  the checks on GitHub, templates and security policy that would come with it (D3).
  Amended 2026-12-01 (D13): the suites run as checks on GitHub after a push that changes code; the
  rest stands.
- **Nothing is deleted.** The old records are frozen and kept (D9); a deletion would be its own later
  decision on its own confirmation.
- **Copies held on other machines** stay outside, as E1 D9 already said.
- **The other ten projects on this machine** change only in where their signals go (D5) and in how a
  published signal names them (D6). Nothing else of theirs is touched.

## 3. Inventory - what exists that this must account for

**Measured 2026-11-26, by W86.0 and W88.1** (keel-records at `967d6ac`, product at `c6db48f`, keel
0.94.0), each figure with its source in those phases' `grounding.md` and `investigation.md`:

- **The dependency runs one way.** No tracked product file depends on keel-records: a grep of the
  product's whole working tree found only a test fixture's folder name among tracked files, plus ignored
  local-only files (`CLAUDE.local.md`, `.remember/`). This folder reaches the product through relative
  paths in `.claude/settings.json` and `.githooks/pre-commit`.
- **Keel's progress is per machine.** `~/.keel/projects/keel/state.json` is about 2.8 MB, with 192 phase
  folders. Under D1 none of it is copied; it is the record that stays frozen.
- **Installs follow the `release` branch**, and a release fast-forwards `release` to `main`
  (`CONTRIBUTING.md`, `scripts/keel-release.ps1`), so anything in `main` ships to every install (D2).
  Whether an install clones the whole repo was not measured.
- **The working rules** are this folder's `CLAUDE.md`, 113776 bytes and 896 lines, about 80 percent of
  it the nineteen traps, holding 227 record ids. The product's validator refuses record ids in every
  product file (section 18), so the rules are rewritten, not copied (area 3).
- **The product assumes it is not a keel project** in at least two places: its `CLAUDE.md` ("It is not
  itself a keel project") and `scripts/check-suite-docs.ps1`, which skips the index check for a repo
  with no `keel.json`. That is a lower bound, not an inventory (area 1).
- **Shared progress names the computer.** `keel-state.ps1` writes `$env:COMPUTERNAME` into progress
  files, a person file's machine list and an authored handoff, while a published signal names the
  machine by a code (area 2).
- **A published signal names its project.** Its body opens "filed from project `<project>`", and every
  other project's name on this machine is on the private-names list, so the findings check would hold
  every one of their signals (D6, area 2).
- **The validator does not refuse a user folder path** unless the private-names list holds it, and with
  no list it prints `NOT CHECKED` and passes. 627 of 1401 old phase `.md` files carry the user folder
  path (D10, areas 1 and 6).
- **The state folder is named after the project folder's leaf**, and both the product checkout and this
  folder end in `keel`, so a project started in the product would resolve to the old state (area 4).
- **26 open signals**, every open one on this machine, all pushed as issues to `yasinkkhan/keel-records`,
  this machine's signal destination. Every one of the local records matches the private-names list.
- **Open work in this project:** W73.5, the operator's two-machine trial on another project, at
  `implementing` (D7). Nothing else is open outside E3.
- **The product has no `.github/`, `SECURITY.md` or code of conduct**, and `CONTRIBUTING.md` says outside
  pull requests are not taken (D3).
- **Local-only pieces:** the product's ignored `CLAUDE.local.md` pointer, `~/.keel/private-names.txt`,
  the Claude Code memory notes for this folder and the user-level `~/.claude/CLAUDE.md`.
- **Goals:** all seven, G1 to G7, are claimed; none of the seven goal lines matches the private-names
  list, while the current `CHARTER.md` as a whole does (D8).

**Not enumerated:**

- The old phase artifacts' content: under D1 nothing is copied from them.
- The nineteen traps sentence by sentence, rule against history: area 3 grounds that.
- Each open signal's text: area 5 reads them.
- Every product site that assumes the old layout or that the product is not a keel project, beyond the
  two found; the gate's and session-start's path assumptions; `keel-index.ps1`'s roots. Areas 1 and 4
  ground their own surfaces.
- How large an install becomes once records live in `main`.

## 4. Decomposition ledger

| # | Area | Status | Done means | Goals | Blocked by |
|---|---|---|---|---|---|
| 1 | The product holds its own records | `W89` | A released keel in which a records folder inside the product checkout passes the commit and push checks while holding keel's record ids, and the checks still refuse a private-names entry there and also refuse a user folder path in the records and progress folders; the product's `CLAUDE.md` and validator no longer say it is not a keel project; projects in flight keep working (charter P24). | G5, G4 | Nothing |
| 2 | Machines and projects named by code in shared progress and published signals | `W90` | A released keel whose shared progress writes the machine code, never `$env:COMPUTERNAME`, into progress files, person files and authored handoffs, with an already shared project migrated and still working; and whose published signals and their comments name the project by a code unless the user allows the name (D6). | G4, G7 | Nothing |
| 3 | Working rules rewritten for the public repo | `W91` | Every standing rule and every rule inside the nineteen traps of this folder's `CLAUDE.md` is either in the product, in general terms with no record id or dated measurement, or listed as dropped with its reason; the product's commit and push checks pass on the result. | G5, G3 | 1 (the rules describe the layout it settles) |
| 4 | Keel's fresh project starts in the product | `W92` | From a product checkout, `keel-state.ps1 status` resolves a fresh project `keel` whose progress is shared through the repo, with the seven goals word for word, a short new charter whose first decision is one public repo, E3's ledger and decisions rewritten into the fresh records without private names, and E3's unfinished workstreams carried over. The old folder no longer resolves to `keel` (both folders' leaf name is `keel`, which names the state folder), so no wrapper call or session-start line from it reaches the fresh project, and every write the old state needs (W73.5 closed pointing at area 6, this workstream's own gates) lands before that. This machine's local pointers (memory notes, `CLAUDE.local.md`, hooks) name the product. | G5, G7 | 1, 2, 3 |
| 5 | Open signals re-checked and the live ones re-filed | `W93` | Each of the 26 open signals is re-checked against the keel of that day and either resolved with its reason, its old issue closed while the old GitHub repo is still writable, or re-filed from the fresh project into the public repo in new words, each re-filing previewed and confirmed; this machine's signal destination is the public repo. | G3, G4 | 4 |
| 6 | Keel developed from a second machine, with the trial's exercises | `W94` | On a second Windows machine the operator controls, holding its own copy of the private-names list before any record is written there (the commit check prints that it checked, not `NOT CHECKED`), a fresh clone of the public repo, joined as its own person, runs at least one phase of keel's own work, and the deliberate exercises of W73's design (two registered machines, a hand-over, a merge of both machines' progress) are run on keel's progress and recorded. | G5, G7 | 4 |
| 7 | The old records frozen and archived | `W95` | The old records folder carries a frozen note at its top, nothing on this machine reads it, and its GitHub repo is archived read-only; nothing is deleted. | G4, G5 | 5, 6 |

The rows are the delivery workstreams under E3. W88, the planning workstream that wrote this ledger,
also sits under E3 and appears in section 5; it is not an area.

**Decomposed 7 of 7.** Every area is a registered workstream with its planning phase `W<n>.0`, and
`status` names the next one. Nothing is left `NOT-DECOMPOSED`, so W88's next event is its close-out.

**Ledger amendments**

- 2026-11-27: W88.1 delivered and registered all seven rows; its delivery record is in the frozen
  private records.
- 2026-11-27: row 1's Done means is read as amended by D11 (released only if a plugin file changes;
  the user-path refusal over the whole repo). W89.0 planned W89 as two phases, W89.1 and W89.2; its
  delivery record is in the frozen private records.
- 2026-11-28: row 2's Done means is read as amended by D12 (the move over shown on a test project).
  W90.0 planned W90 as two phases, W90.1 (shared progress) and W90.2 (published signals); its
  delivery record is in the frozen private records.
- 2026-11-29: W91.0 planned W91 as three phases: W91.1 lists every rule with its home, W91.2 builds
  the checks and hooks the approved list assigns, W91.3 writes the text; its delivery record is in
  the frozen private records.
- 2026-11-30: W92.0 planned W92 as three phases: W92.1 makes keel refuse an `init-project` that would
  overwrite a same-named project's state and stops shared progress writing full paths (a release);
  W92.2 starts the fresh project in the product beside the old one; W92.3, run in the fresh project,
  switches the old folder off. Row 4's Done means is read with W92 spec D7 (the old `keel.json`
  renamed, not removed, under D9) and D8 (the old state moved, not deleted); its delivery record is
  in the frozen private records.
- 2026-12-01: W92.2 carried this document from the frozen private records into keel's fresh project
  in this repo, with E3, W92 (holding W92.3) and W93 to W95 registered here. It is unchanged except
  that pointers into the old records now say so, rather than giving the old phase folders' paths.
  W88 to W91 and the first three phases of W92 are delivered there and are not registered here.
- 2026-12-02: W93.0 planned W93 as three phases: W93.1 adds a re-filed verdict to keel (a
  release), W93.2 and W93.3 each re-check 15 open signals and resolve or re-file them, and W93.3
  then moves this machine's signal destination to the public repo. Row 5 is read as covering all 30
  open signals, not 26, by the operator's decision (W93 spec D2); its delivery record is
  `progress/phases/W93.0/artifacts/delivery-record.md`.

## 5. Workstream manifest

As planned 2026-11-27; checked against `keel-state.ps1 order` after registration.

| Order | Workstream | Goals | Finishes independently? | Blocked by | Mostly which actor? |
|---|---|---|---|---|---|
| 1 | **W88** Plan epic E3 (planning) | - | yes | - | agent |
| 2 | **W89** The product holds its own records | G5, G4 | yes | - | agent |
| 3 | **W90** Machines and projects named by code | G4, G7 | yes | - | agent |
| 4 | **W91** Working rules rewritten | G5, G3 | no - needs W89 | W89 | agent |
| 5 | **W92** Fresh project starts in the product | G5, G7 | no | W89, W90, W91 | agent |
| 6 | **W93** Open signals re-checked and re-filed | G3, G4 | no | W92 | agent |
| 7 | **W94** Keel from a second machine | G5, G7 | no | W92 | self |
| 8 | **W95** Old records frozen and archived | G4, G5 | no | W93, W94 | agent |
| 9 | **W73** (outside E3) Several people on one project | G7 | - | - | self |

W89 and W90 may swap, and so may W93 and W94: those are preferences. Blocked-by is a real dependency.
W94 is mostly the operator's own work on another machine, the long-turnaround one, and can start as soon
as W92 is delivered. W73 holds only W73.5, which W92 closes pointing at W94 (D7).

## 6. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-11-26 | One public repo holds keel's product and its own plans, records and progress, started fresh. The old records are frozen privately; the move reads them once to carry the rules, goals and open reports across in new words, and once it is finished nothing reads them. Restates E1 D12 and D13. | **Decided by the operator**, 2026-11-26, in their own words (E1 D12): "A, but this needs to be planned and implemented as cleanly as possible, as if I'm going to turn Keel into a product." The reading during the move, 2026-11-27, by approving text put to them on that point (E1 D13). Rejected: records in a private repo beside the public one, which the operator called "tech debt of sorts". |
| **D2** | 2026-11-26 | Keel's records live in a folder in `main` and ship with every release. | **Decided by the operator**, 2026-11-26, approving option A put to them on this point ("proceed with recommendation"). Rejected: a folder in `main` left out of releases (new release machinery to build and test), and a records-only branch (two checkouts again). Cost kept: every install carries the records. |
| **D3** | 2026-11-26 | Outside pull requests are not taken; a later epic decides. Checks on GitHub, issue and pull request templates and a security policy go to that later epic too. | **Decided by the operator**, 2026-11-26, in their own word "C" on pull requests. The move of the other three to the later epic was put to them as a stated reading of that answer and was not corrected. Rejected: opening pull requests at the end of E3 with those checks (A), or from the start (B). |
| **D4** | 2026-11-26 | Each open signal is re-checked against the keel of the day; fixed or unwanted ones are resolved with their reason, and live ones re-filed in the public repo in new words, each previewed and confirmed. | **Decided by the operator**, 2026-11-26, approving option A ("proceed with recommendation"). Rejected: re-filing all 26 and judging later, and leaving all 26 in the archive. |
| **D5** | 2026-11-26 | This machine's signal destination becomes the public keel repo, for every project on it, guarded by the existing preview and findings check. | **Decided by the operator**, 2026-11-26, approving option A ("proceed with recommendation"). Rejected: a private reports-only repo, and no destination. Cost kept: the protection is the private-names list plus the operator's read of each preview. |
| **D6** | 2026-11-26 | A published signal names its project by a code unless the user allows the name. | **Decided by the operator**, 2026-11-26, approving option A of a question raised by W88.1's plan review ("proceed with recommendation"): without it every signal from the other projects would be held, since each body names its project. Rejected: clearing each by hand, which publishes the name, and keeping the other projects' signals local. |
| **D7** | 2026-11-26 | The open two-machine trial is folded into E3 and run on keel itself from a second machine (W94); W73.5 is closed in the old records pointing there. | **Decided by the operator**, 2026-11-26, approving option A ("proceed with recommendation"). Rejected: re-registering the trial on its original project unnamed, and finishing it in the old records first. |
| **D8** | 2026-11-26 | The fresh project keeps the seven goals word for word with the same numbers, and a short new charter whose first decision is one public repo. | **Decided by the operator**, 2026-11-26, approving option A ("proceed with recommendation"). Rejected: rewriting the goals for a product, and copying the current charter without its private entries. |
| **D9** | 2026-11-26 | The old records are frozen and kept: a frozen note at the top, the GitHub repo archived read-only, no deletion planned; any later deletion is its own decision on its own confirmation. | **Decided by the operator**, 2026-11-26, approving option A ("proceed with recommendation"). Rejected: deleting at the end of E3, and keeping only a local zip. |
| **D10** | 2026-11-27 | Public records never carry a private-names entry or a user folder path. The commit and push checks refuse both (area 1 adds the path), and every machine that writes keel's records holds the list (area 6). | **Proposed by the planning session.** Follows from D1 and from the measurement that every other project's name on this machine is on the list; the path rule from W88.1's plan review. |
| **D11** | 2026-11-27 | Ledger row 1 is amended in two places. W89 is done on `main` and pushed, and cuts a release only if a plugin file changes. Its user-path refusal covers the whole repo (every file's content and path, and unpushed commit messages), not only the records and progress folders. | **Decided by the operator**, 2026-11-27, approving two options put to them on these points at W89.0 ("proceed with recommendation", each time). A release moves the marketplace version, which moves with plugin content, and W89 changes no plugin; the whole-repo refusal matches section 1's "nothing in it ... carries a user folder path" and needs no product change today. Rejected: a marketplace bump and release with no plugin change; the refusal over the records and progress folders only. |
| **D12** | 2026-11-28 | Ledger row 2's "with an already shared project migrated and still working" is met by W90.1's automated move-over rows: a project shared by keel 0.94.0, then written to by the new keel, whose person file moves from the computer's name to its code while work goes on. No project on this machine shares its progress. | **Decided by the operator**, 2026-11-28, approving option A of a question put to them at W90.0's plan gate ("proceed with recommendation"). Rejected: a phase on the work machine upgrading a real shared project there, which would hold W90 and W92 until it ran; sharing one of this machine's projects first, which keel has no command to undo. |
| **D13** | 2026-12-01 | Amends D3 for checks on GitHub: they come forward from the later epic into W96, which sits at the project root. The twelve suites run on GitHub after a push to `main` that changes code, a records-only push runs none, and a release waits for GitHub's result. Outside pull requests, issue and pull request templates and a security policy stay with the later epic. | **Decided by the operator**, 2026-12-01, approving option 1 put to them on this point during W92.3's plan gate ("proceed with recommendation"), whose text said the work "would amend D3 as your decision". D3 deferred the checks as part of the package for outside contributions; push speed, an hour per push, was never weighed there. The sentence on what stays with the later epic is the planning session's reading (W96 spec D9). Recorded as charter C5. |

## 7. Open questions

- ~~Whether the fresh project's ids continue from the old ones or restart at W1; settled at W92's
  planning. Recommended there: continue, so no id means two things on this machine.~~ Answered
  2026-11-30 at W92.0: continue, decided by the operator; W92 spec D2.
- ~~How the old folder stops resolving to `keel`, and the order of W92's last steps; W92's
  planning.~~ Answered 2026-11-30 at W92.0: the old `keel.json` renamed from inside the fresh project
  after every old-state write, decided by the operator (W92 spec D1) with D4 and D7.
- ~~The records folder's name and place inside the product; W89's planning.~~ Answered 2026-11-27 at
  W89.0: the product's top folder is keel's project (`keel.json`, `CHARTER.md`, `plan/`, `record/`,
  `reference/` and `progress/` at the top of the repo), decided by the operator; W89 spec D1.
- ~~Whether a person file's display name (from `git config user.name`) is acceptable in public progress;
  W90's planning, with the operator.~~ Answered 2026-11-28 at W90.0: yes, no change, decided by the
  operator, since every commit the person makes already carries that name; W90 spec D8.

## 8. Session log

| Date | Covered | Left open |
|---|---|---|
| 2026-11-27 | W88.1: inventory; seven operator questions and two from plan review answered; seven areas decomposed as W89 to W95 | Each child's phases, planned at its own `W<n>.0`; section 7 |
