# W103.1 - plan (revision 3, after plan review round 2)

Phase W103.1, kind plan, in planning workstream W103 under epic E4. Procedure: `keel-plan-epic`.
The decomposition rests on six questions put to the operator at the investigate gate and answered
2026-12-09 (`investigation.md`, Q1 to Q6, each "proceed with recommendation"). This plan writes the
epic document, registers the four build workstreams the operator approved, places them, completes
the epic's manifest from the state, and commits and pushes, since keel shares its progress through
its repo.

Revision 2 answered plan review round 1's five findings: the "never writes" boundary became a
planning-session decision, not credited to the operator (finding 1); D2 carries the whole of option A
as approved (2); every unmeasured item but one has an owning workstream, the copy's source having
none since it is not public, and the count is gone (3); every ledger row carries a done-means, goals
and blocked-by, and the template's Notes column is kept (4); the manifest's copy and the index
rebuild are ordered after the enact, and C2 to C4 are split into the half verify can run and the half
only the enact makes runnable (5).

Revision 3 answers plan review round 2's seven findings: the three phase artifacts held entries of
this machine's private-names list and user folder paths, which the commit check refuses; they are
redacted (project names withheld, paths written from `%USERPROFILE%` or the project folder) and the
commit step now runs that check's matching first (finding 1); C2's halves are re-worded so each can
fail (2); C4's pre-enact half names W103 as set aside (3); every "decided by the operator" in the
scope boundary and the ledger names the person (4); the manifest holds no order of its own, only the
dated copy written after the enact (5); D11 (pinning `.js` and `.css` line endings) is withdrawn from
the epic's decisions and left to W104's planning as an open question, so the epic proposes no new
refusal ahead of a cited failure (6); the revision note above is corrected (7).

## Checks (fixed, copied from `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md`)

- **W103.1-C1** - every area has a done-means, goals and a blocked-by;
- **W103.1-C2** - every goal is claimed or declared UNADDRESSED;
  SUPERSEDED in part 2026-12-09: C2 reads the state, and the state gains W104 to W107 only at the
  enact step, after verify. Pre-enact half (verify): every goal id in the planned `-Goals` of W104
  to W107 exists in the state (G1, G7), G1, today declared UNADDRESSED, is named by at least one
  planned `add-workstream`, and every other goal is CLAIMED or declared UNADDRESSED in today's
  `goal-coverage`. Post-enact half (answered at record): `goal-coverage` prints G1 as CLAIMED with
  W104, W105, W106 and W107 among its claimants, G7 with W104 and W106 among its claimants, G6 still
  UNADDRESSED (declared), no goal UNCLAIMED; and `tree` prints G1 without its UNADDRESSED label.
- **W103.1-C3** - every registered area has an order and its needs;
  SUPERSEDED in part 2026-12-09, same reason. Pre-enact half: each planned `add-workstream` and
  `order` command gives W104 to W107 a place and the `-Needs` the ledger names, and the wrapper
  would accept each as written. Post-enact half (record): `order` and `tree` print each with its
  place and its needs.
- **W103.1-C4** - the ledger and the state agree both ways.
  SUPERSEDED in part 2026-12-09, same reason. Pre-enact half: the ledger's rows whose token names a
  workstream not yet registered (W104 to W107) and the planned `add-workstream` commands agree both
  ways (ids, areas, goals, needs); the row for W103, already registered, is set aside here and checked
  against `tree` (W103 under E4, a planning workstream); the EXCLUDED rows have no command. Post-enact
  half (record): every ledger row with a workstream token and `tree` under E4 agree both ways, and the
  manifest's dated copy equals `order`'s output.

(The template declares no post-enact half for C2 to C4; recorded as friction, kind gap, on this
phase. The replacement text sits beneath each declaration; the declarations are unchanged.)

## Changes

### 1. New file `plan/epics/E4_local-web-dashboard.md` (LF), from `EPIC_TEMPLATE.md`

- **Header**: "Status: PLANNING - 4 of 4 build areas decomposed", created and last updated
  2026-12-09; Groups line copied word for word from the state's E4 node; Parent: project root; Goals
  served: G1, G7; Source: issue 48 (issue 40 re-filed into it), accepted at W101.1
  (`record/W101/W101.1-triage.md`, Q1), investigated at W103.1.
- **1. What done means**: one command on this machine gives a local page, bound to 127.0.0.1 and
  opened with a per-start key, that shows every project's plan (tree and lanes) and one list of what
  needs the operator, everything read through the state tool; shows each workstream's session
  history and each phase's list-price cost; starts, answers and reopens phase sessions; offers the
  four unbuilt items; each slice released with a real-use phase. Not part of done: section 2.
- **2. Scope boundary**: out are budgets and caps, a pause control, commenting on plan text and
  stages driven by buttons (never planned by the copy either), and the copy's phase type handing work
  to an outside per-ticket pipeline (keel has none): both decided by the operator, Yasin Khan
  (p-3f0f), at Q6, approving the split that listed them as left out. Archiving is a page-only hide,
  distinct from `conclude-project` (decided by the operator, Yasin Khan (p-3f0f), Q6). The rule that the server writes only its own settings file is
  D11, proposed by this session, not an exclusion the operator was asked about.
- **3. Inventory**: measured 2026-12-09 by W103.1's grounding and four advisors: the two state
  shapes and their one loader; `status -Json` (4.95 s on keel, 1.18 s on the 126-phase project) and
  `status` (9.2 s on keel with its remote reading); the kinds of line `status -Actionable` prints;
  the per-person lines; the reasons a phase is not next; quarantine (3 of the 6 projects on disk);
  the `keel-surfaces` shape; the commit check's file rules (ASCII on `.ps1` only; `.js` and `.css`
  unpinned); transcript keys; `claude` 2.1.331 flags; the keep/adapt/drop table, summarised, with a
  pointer to `progress/phases/W103.1/artifacts/investigation.md` for the full table. **Not
  enumerated**, each with its owner: the copy's source (not public; its figures are the issue's,
  owner none); whether `--permission-prompt-tool stdio` works on 2.1.331 (W106); what entrypoint a
  page-started session's transcript carries, which reopening depends on (W106); whether the browser
  honours no-store (W104); how long a change takes to reach the page end to end (W104); transcripts
  from other machines in a shared project, which this machine never holds (W105).
- **4. Ledger**, template columns kept (Area, Status, Goals, Blocked by, Notes), and a line of
  "Done means" under the table for each row, so every row carries all three:

  | Area | Status | Goals | Blocked by | Notes |
  |---|---|---|---|---|
  | The investigation and decomposition | `W103` | none (a planning workstream declares none) | none | this phase, W103.1 |
  | Read-only dashboard | `W104` | G1, G7 | none | first build; changes the state tool too |
  | Session history and cost | `W105` | G1 | W104 | needs W104's server and page |
  | Sessions from the page | `W106` | G1, G7 | W104 | needs W104's server and readiness |
  | The items the copy never built | `W107` | G1 | W106 | a session with no phase uses W106's runner |
  | Budgets, caps, pause, plan comments, button-driven stages | `EXCLUDED` | none | none | never planned by the copy; decided by the operator, Yasin Khan (p-3f0f), Q6 |
  | Hand-off phase type to an outside ticket pipeline | `EXCLUDED` | none | none | keel has no such phase type; decided by the operator, Yasin Khan (p-3f0f), Q6 |

  Done means, one line each: W103, this document written and W104 to W107 registered and placed;
  W104, the state tool reports what needs the operator and why each phase is or is not next as
  data, and a released page serves the menu, home list, tree, lanes and side panel behind the
  guard, with a free headless-browser suite passing and a real-use phase recorded; W105, a released
  page shows each workstream's sessions by day and each phase's list-price cost from this machine's
  transcripts, with real use recorded; W106, a released page starts, resumes and reopens phase
  sessions and answers their permission prompts and questions, paid rows only under `-Live`, with
  real use of two sessions in two projects at once recorded; W107, a released page offers
  drag-and-drop project order, a page-only archive, a session with no phase and colour schemes,
  with real use recorded; each EXCLUDED row, nothing is built.

  Then "Decomposed 4 of 4 build areas"; next item close W103, then W104.0.
- **5. Manifest**: W104 to W107 with goals, finishes independently (W104 yes; W105 and W106 no,
  need W104; W107 no, needs W106), blocked by, mostly which actor (agent, ending with a `self`
  real-use phase). It holds no order column of its own: after the enact (change 4, step 1) a dated
  copy of `keel-state.ps1 order`'s output is written under it, said to be a copy of `order` on that
  date, as the template asks of a project that places its workstreams. Until then the section says
  the order is the state's and is copied in after registration.
- **6. Decisions** D1 to D11:
  - D1 to D6, each "**Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-09, approving option
    A put to them on this point ("proceed with recommendation")", with what was rejected:
    - D1 (Q1): everything through the state tool: the page asks it for state, and it reports as
      data what needs the operator and why each phase is or is not next; the page checks write
      times every 2 s and asks again only on a change. Rejected: B the copy's own reader of files;
      C state through the tool, holds worked out on the page.
    - D2 (Q2): the whole shared project shown with each phase's owner; this person's next marked and
      each other person's next named; Start offered only on this person's own phases, others showing
      "owned by <name>"; on a machine no person is registered for, everything shown, no Start
      offered, and the page says why. Rejected: own phases only; Start on any phase.
    - D3 (Q3): projects with quarantine on shown like any other with a quarantine badge; the page
      never opens the quarantine folder; it tells the browser not to keep copies. Rejected: plan
      only; left off the page.
    - D4 (Q4): the home list holds every line `status -Actionable` prints, as the state tool reports
      it, plus phases waiting at the human gate and page sessions waiting on an answer; the two
      GitHub readings at most once a minute and on a button. Rejected: the copy's five only; no
      GitHub readings.
    - D5 (Q5): a third skill in keel-surfaces, with its server script and web folder. Rejected: a
      new plugin; inside keel-workflow.
    - D6 (Q6): the split W104 to W107 with its needs, archive page-only, the two exclusions, and the
      order W103, W104, W105, W106, W107, W94, W95, W100. Rejected: read-only first then the older
      work; the older work first.
  - D7 to D11, each "**Proposed by the planning session**", with the source:
    - D7: every build workstream ships as its own release and ends with a `self` phase of real use
      (issue 48's rule and lesson).
    - D8: the copy's guard kept whole: loopback only, a per-start key in the URL fragment, Origin
      plus token header plus `application/json` on every POST and on the session route, body caps,
      405 on other methods, no CORS, message text never parsed as HTML (issue 48, "Server and
      security model").
    - D9: the free suite drives headless Edge with a stand-in `claude.exe` under a scratch
      `USERPROFILE` and runs with the other suites; paid rows only under `-Live`, fenced (issue 48,
      "Rules that held").
    - D10: the copy's lessons carried into every build workstream's planning: no raw sockets; drive a
      new headless tab, not the first; a flaky row repaired only once its rate is measured before
      and after; stop the server by its process; no figure a release does not need in its prose
      (issue 48, "Lessons").
    - D11: the server writes only its own settings file, outside every project, temp file then
      replace; it never writes a project's state, a transcript or a project folder. Sessions it
      starts are Claude sessions and write as any session does (issue 48, "Rules that held"; charter
      P15, state written only through `keel-state.ps1`).
- **7. Open questions**: the five unmeasured items under section 3 that have an owner, each naming
  it: permission prompts over stdio (W106), page sessions' entrypoint (W106), no-store (W104),
  end-to-end change time (W104), other machines' transcripts (W105). And one for W104's planning:
  `.js` and `.css` have no line-ending pin in `.gitattributes` (measured: `git check-attr eol` reads
  `unspecified` for both), so the commit check's line-ending section skips them; whether to pin them
  is a change to what that check refuses, to be put to the operator then against charter P13.
- **8. Session log**: 2026-12-09, W103.1: inventory, six questions put and answered, 4 of 4 build
  areas decomposed; left open: section 7.

### 2. Line endings, before verify

`plan/epics/*.md` is pinned `lf`; after writing, count CRLF pairs as bytes (`xxd -p <file> | tr -d
'\n' | grep -o '0d0a' | wc -l` must print 0) and repair with `sed -i 's/\r$//'` if not.

### 3. State, through the wrapper, at the enact step (after the human gate)

From the keel project folder, each as `powershell.exe -NoProfile -ExecutionPolicy Bypass
-File "plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1" <verb ...>`, one
command per call, reading each exit code before the next:

```
add-workstream -Id W104 -Title "A read-only local web dashboard of every project's plan and what needs attention, read through the state tool" -Parent E4 -Goals G1,G7
add-workstream -Id W105 -Title "The dashboard shows each workstream's session history and each phase's cost at list price" -Parent E4 -Goals G1 -Needs W104
add-workstream -Id W106 -Title "Phase sessions started, answered and reopened from the dashboard" -Parent E4 -Goals G1,G7 -Needs W104
add-workstream -Id W107 -Title "The dashboard's unbuilt items: project order, archive, a session with no phase, colour schemes" -Parent E4 -Goals G1 -Needs W106
order -Id W104 -After W103
order -Id W105 -After W104
order -Id W106 -After W105
order -Id W107 -After W106
order
goal-coverage
tree
```

`-Goals` and `-Needs` each take one value or a comma-separated list; passed through `-File`, a
comma list arrives as one string, which the wrapper splits itself (its `Split-Csv`), so `G1,G7` is
one argument. Each `add-workstream` here creates the workstream's planning phase `W<n>.0` and places
the workstream after its epic's last; the explicit `order` moves make the sequence independent of
that default. Claiming G1 clears its stored UNADDRESSED label; G6 stays UNADDRESSED as declared.
Owner of each `W<n>.0`: p-3f0f, the default.

Then `enact-record.md` with `Reversible: partial` and `Observable: yes` and each command's output,
and `record-verdict -Gate enact -Verdict DONE -Reversible partial -Observable yes`.

### 4. After the enact, in this order (write, repair, rebuild, commit)

1. Append to the epic's section 5 the dated copy of the `order` output from change 3.
2. Count the epic's CRLF pairs as in change 2; repair if any.
3. Rebuild the index: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
   plugins/keel-project/skills/keel-project-context/wrappers/keel-index.ps1 -Write`.
4. Stage by path (below), then run `scripts/check-suite-docs.ps1 -PrivateNamesOnly` and, separately,
   `-UserPathsOnly`: they read the paths git lists (measured 2026-12-09, before staging: 401 tracked
   paths, both clean, the untracked W103.1 artifacts not among them), so they read the new files only
   once staged. Fix any finding at its cause and re-stage; the commit gate runs both again.
5. Commit: the epic file, `reference/INDEX.md`, and every file under `progress/` the
   registrations and this phase wrote (`git status --porcelain -- progress plan reference` lists
   them; nothing else is staged), subject line, blank line, body, with the attribution line; push
   to `main` at once, as `keel-plan-epic` requires for a shared project; confirm with `git ls-remote
   origin refs/heads/main`. A push changing only records paths runs no suites on GitHub.

The record gate's own writes (delivery record, the pointer appended under the epic's ledger, the
handoff if owed) follow in a second commit, after another index rebuild.

## What is not changed

No plugin file, no script, no charter. No phase of W104 to W107 is planned here: each `W<n>.0`
plans its workstream when the order reaches it.

## Risks

- `add-workstream`'s default placement could differ from its help text; the explicit `order` moves
  and the printed `order` settle it, and C3's post-enact half reads it.
- Section 18 of the commit check refuses record ids in product files; every file changed here is
  under the records paths (`plan/`, `progress/`, `reference/`).

## 9. Was it worth it

Judged 2026-12-09 at the close of W103.

**Did it achieve what it was for?** Yes. The standard is the charter's *What "done" means* (rung 2):
the charter has no *Why this is worth doing* section, and a planning workstream claims no goals, so
W103 is judged against what it planned, the epic's done-means for W103: the epic document written,
and W104 to W107 registered and placed. `tree` and `order`, re-run at the close, show all four under
E4, placed #1 to #4, with W105 and W106 needing W104 and W107 needing W106. It is a weaker test
than a value statement would give: no dashboard exists yet, and whether one is worth having is
judged at W104's close.

**Is the order still right?** Yes. What changed since it was declared: two signals filed at this
close, one of which (the verb list never naming `status -Json`) is a gap in the very form W104 reads
every project through, so W104.0 should weigh folding that one-line fix in. The highest-value next
thing is still W104.0. Nothing is proposed for dropping on today's evidence; W94, W95 and W100 sit
after the dashboard by the operator's own choice at Q6 of W103.1.
