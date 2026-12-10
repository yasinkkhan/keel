# W103.1 - delivery record

**W103.1** delivered 2026-12-09: the dashboard request (issue 48, issue 40 re-filed into it)
investigated against keel 0.100.0 and epic E4 decomposed into four build workstreams, registered,
placed, committed and pushed.

## What was done

- Investigation (`investigation.md`): the seven questions issue 48 says keel must work out, each
  measured; every feature of the copy marked keep, adapt or drop with a reason; six questions put to
  the operator and answered ("proceed with recommendation" each time): everything through the state
  tool (Q1); the whole shared project shown, Start only on one's own phases (Q2); quarantine
  projects shown with a badge (Q3); the home list is everything `status -Actionable` prints plus
  approvals and page sessions waiting (Q4); a third skill in keel-surfaces (Q5); the split W104 to
  W107 and the whole dashboard next (Q6).
- Epic document `plan/epics/E4_local-web-dashboard.md`: done-means, scope boundary, inventory,
  ledger of seven rows, manifest with a dated copy of `order`, decisions D1 to D11, open questions,
  session log.
- State (enact): W104 to W107 added under E4 with their planning phases W104.0 to W107.0, needs
  W105 -> W104, W106 -> W104, W107 -> W106, placed #2 to #5 after W103 (`enact-record.md`).
- Plan review: two rounds (5 and 7 findings), both repaired; verify: one round, PASS
  (`verify-report.md`).

## Evidence

- Commit `07b7178` "W103.1: epic E4 decomposed into W104 to W107, registered and placed", 38 files,
  pushed to `main`: `git push origin main` printed `d751606..07b7178  main -> main`, and `git
  ls-remote origin refs/heads/main` printed `07b7178cb20e87533da497d945a812dc366bf471`, equal to
  `git rev-parse HEAD`. The commit gate's private-names and user-path sections passed (38 staged
  paths read, 0 refused), and so did the push gate; the push changed records paths only, so the
  suites workflow does not run.
- The phase declares no repos, so no per-repo evidence is owed; the commit above is the project
  folder's own.

## The checks' post-enact halves (C2 to C4, declared in plan.md beneath each check)

- **W103.1-C2**, post-enact half: `goal-coverage` after the registrations printed `G1  CLAIMED by
  4: W104, W105, W106, W107`, `G7  CLAIMED by 5: W92, W94, W99, W104, W106`, `G6  UNADDRESSED
  (declared): ...`, and no goal UNCLAIMED; `tree` prints G1 with no UNADDRESSED label (G6 keeps
  it). Holds.
- **W103.1-C3**, post-enact half: `order` printed W104 #2, W105 #3 (waits on W104), W106 #4 (waits
  on W104), W107 #5 (waits on W106); `tree` printed `needs: W104` on W105 and W106 and `needs:
  W106` on W107. Holds.
- **W103.1-C4**, post-enact half: the ledger's workstream rows (W103, W104, W105, W106, W107) and
  `tree` under E4 (W103, W104, W105, W106, W107, and nothing else) agree both ways, with matching
  goals and needs; the manifest's dated copy is the `order` output pasted from the enact log
  (`enact-record.md`), line for line. Holds.

## The verify report's two notes

- "D6 states the order as the operator's decision, and section 4 names the next items; neither says
  it is a copy of `order`": D6 records what the operator decided, which is a decision and not a copy
  of the state; section 5 now holds the dated copy and says `order` is the authority. Nothing
  changed.
- "plan.md's revision-3 note says D11 (pinning) is withdrawn, using revision 2's numbering": true;
  the epic's D11 is the rule that the server writes only its own settings file, and the pinning
  question sits in the epic's section 7. plan.md is not edited after verify; this line is the
  correction.

## Docs impact

Docs impact: none

## Remaining phases

Remaining phases: no phases remain - W103 holds W103.1 only and the ledger has no NOT-DECOMPOSED
area; the next item is closing W103, then W104.0.

## Friction for the close-out

Five entries on the phase (`status -Phase W103.1`): two assertions corrected (`status -Json` exists
though the verb list omits it; six projects on disk, not five), two plan-review reworks, and one gap
in keel: `keel-plan-epic/templates/FIXED_CHECKS_PLANNING_WORKSTREAM.md` declares no post-enact half
for C2 to C4, which read state only the enact step writes.
