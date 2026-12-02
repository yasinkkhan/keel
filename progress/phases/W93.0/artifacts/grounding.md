# W93.0 grounding - planning W93, open signals re-checked and the live ones re-filed

Brief: the handoff `plan/handoffs/p-3f0f-run-w93-0-plan-w93-the-open-signals-re-checked-a.md` and E3
ledger row 5 (`plan/epics/E3_one-public-repo.md`), with E3 decisions D4 (each open signal re-checked;
fixed or unwanted ones resolved with their reason, live ones re-filed in the public repo in new words,
each previewed and confirmed) and D5 (this machine's signal destination becomes the public keel repo).

Measured: 2026-12-02, keel at `e947c0c` (HEAD of `main`, `git log -1`), from the repo root:

- `keel-state.ps1 status` (exit 0): next is `W93.0 [plan]`; W95 waits on W93 and W94; "30 open
  signal(s) filed from this project and not yet triaged in keel; 1 NOT yet pushed". No STALE mark on
  the handoff, no version warning, no escalation.
- The signal store `~/.keel/signals/*.json`, read with a Python loop over every file (173 files):
  state counts PROMOTED 133, OPEN 30, REJECTED 8, UNREPRODUCIBLE 2. The 30 OPEN, every one with
  project `keel` (the old records' project, whose name the fresh project reuses):
  S0076, S0084, S0094, S0097, S0100, S0102, S0109, S0110, S0119, S0130, S0134, S0135, S0136, S0137,
  S0138, S0139, S0140, S0141, S0144, S0161, S0162, S0163, S0164, S0165, S0166, S0169, S0170, S0171,
  S0172, S0173. Filed 2026-08-30 (S0076) to 2026-11-29 (S0172, S0173), under keel 0.43.0 to 0.88.0.
  Kinds: 26 gap, 2 wrong-doc (S0137, S0172), 2 friction (S0138, S0165).
- E3 row 5 says 26 open signals; that count was taken 2026-11-26 (E3 section 3). Re-taken: 30. The
  four filed since are S0170, S0171, S0172, S0173 (created 2026-11-28 and 2026-11-29); S0169 was
  created 2026-11-26.
- Issues: 29 of the 30 hold an issue on `yasinkkhan/keel-records` (`issueUrl`); S0173 holds none
  (`issue` null, `pushedAt` null), the one not yet pushed. `gh issue list -R yasinkkhan/keel-records
  --state open` prints 29 numbers: 78 85 95 98 101 103 110 111 120 140 144 145 146 147 148 149 150 153
  154 156 157 158 159 160 161 164 165 166 167, the same set as the 29 local `issue` values (second
  instrument: the store loop, read independently).
- Sightings: S0165 holds 1 sighting, posted (`commentUrl` set); S0166 holds 4, three posted and one
  with no `commentUrl`, so one unpushed sighting.
- `gh repo view yasinkkhan/keel-records`: PRIVATE, isArchived false, viewerPermission ADMIN, issues
  enabled - still writable, as row 5 needs for closing old issues. `gh repo view yasinkkhan/keel`:
  PUBLIC, isArchived false, ADMIN, issues enabled. `gh issue list -R yasinkkhan/keel --state all`: 8
  issues, #1 to #8, all CLOSED, created 2026-11-13 to 2026-11-20.
- `keel-state.ps1 signals-target`: "Report destination: yasinkkhan/keel-records". D5's switch to the
  public repo has not happened.
- `keel-state.ps1 signals-name`: project `keel` has code `proj-b2d2d609`, name not allowed, so a
  report pushed from the fresh project says it was filed from that code.
- Each open signal's detail, read in full length and first 260 characters per signal from the store:
  lengths 420 to 3572 characters. Every subject is keel itself (rules for checks and controls, the
  plugins gate, test suites, the wrapper's verbs, a comment, a changelog line, a harness interaction).
  Some name other projects on this machine (S0163 names five), which is why the re-filing is in new
  words (E3 section 3: every local record matches the private-names list; not re-taken here).
- The resolution verbs, read in the wrapper (`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`,
  verbs `resolve-signal` and `judge-signal`): `resolve-signal -As` accepts only PROMOTED, REJECTED,
  UNREPRODUCIBLE (`Assert-Enum`); `judge-signal -As` records CONFIRMED or DEPRIORITISED and keeps the
  signal OPEN. A grep of the wrapper for `supersed|refile|re-file` (`-iE`) finds no re-file or
  supersede route for signals; positive control: the same grep prints three lines, 2022 and 7510
  ("a NEW phase whose scope says what it supersedes") and 4110 ("the superseded dateless entry"),
  none a signal route, so the pattern matches when the word is there. (Repaired after verify round
  1, which found this item first written as "prints line 2022" alone.)
- `git check-attr eol` on `progress/phases/W93.0/artifacts/grounding.md` and on a
  `plan/workstreams/W93_*.md` path: `lf` for both.
- `tree`: W93 is registered under E3, goals G3 and G4, needs W92 (delivered 2026-12-01), with only
  its planning phase W93.0. Open workstreams beside it: W94 (G5, G7) and W95 (G4, G5, needs W93 and
  W94), each with only its planning phase, all owned by Yasin Khan (p-3f0f). W93 needs nothing else
  open; W95 needs W93.
- Prior word on how a re-filing closes its old record: a grep (`-iE "re-?fil"`) over `plan/`,
  `CHARTER.md` and `reference/` in this repo finds only the handoff's line (the control: it found
  that line); in the frozen old state's phase folders, W88.1's investigation and plan state the
  operator's choice (option A) and no mechanism.

Not read:

- Whether each signal's defect still stands in today's keel. That is the work W93 plans, not its
  planning; the plan only needs the population and the mechanics.
- Each signal's full text against the private-names list: E3 section 3 measured every record
  matching it on 2026-11-26; whether the four newer ones do was not taken, and it does not change the
  plan, since every re-filing is written in new words and checked by the push's findings check.
- What the 8 closed issues on the public repo are: they are closed and belong to no local record
  W93 judges.
- The frozen old records beyond the W88.1 lines above.
