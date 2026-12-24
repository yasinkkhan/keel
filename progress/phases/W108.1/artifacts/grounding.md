# W108.1 - grounding

Re-plan of epic E4 from the second report on issue 48. Measured 2026-12-23 at commit `3669e71`,
equal to `git ls-remote origin refs/heads/main`.

Measured:

- **The report.** `gh api repos/yasinkkhan/keel/issues/comments?since=2026-12-12T00:00:00Z` printed
  one comment, on issue 48, recorded as a further sighting of that signal. It was read whole: its
  "Gained since this issue", "Items this issue listed as not built yet" and "Learned" lists. No issue
  numbered above 52 exists (`gh issue list --state all`, filtered to numbers over 52, printed none).
- **The plan it lands in.** `plan/epics/E4_local-web-dashboard.md` read whole; the spec
  `plan/workstreams/W104_read-only-local-web-dashboard.md` sections 2 to 4, 6, 7 and, in section 5,
  W104.3's and W104.4's blocks. E4 D7 (each build workstream ships as its own release and ends with a
  real-use phase) and W104 D1 and D7 are rows the planning sessions proposed. `status` names W104.4,
  `planned`, as next; W105 and W106 need W104, W107 needs W106.
- **The page as built.** `web/app.js`, `web/app.css`, `web/index.html` and
  `wrappers/keel-dashboard.ps1` read. The waiting reason draws the word "waiting" alone; the server
  sends `waitingOn`, which nothing draws, and does not send `reviewOn`. The entries under "Next" are
  text, not links. Goals, epics, workstreams and the menu do not fold.
- **Marked keep at W103.1 and absent from the page:** folding with remembered state, tint by progress,
  the side panel's drag to resize, Esc to close it, and the narrow-width layout. In `web/`,
  `grep -nE` for `@container|container-type`, `keydown|Escape` and `localStorage` each printed
  nothing, and `resize` printed only the window listener that redraws arrows; the same command for
  `data-stage` printed two lines and for `phase-link` two, so it reads these files.
- **Versions.** marketplace 0.101.0, keel-workflow 0.93.0, keel-project 0.4.10, keel-surfaces 0.5.0;
  newest tag `v0.101.0`.
- **The state tool.** Its `abandon` arm accepts a `planned` phase with `-Detail`; `revise-workstream`
  takes `-Title` while no phase beneath is delivered (W107 has none) and `-Needs` while open.

Not read:

- The downstream copy's source: it is not public, so what it built is the report's word.
- W104's delivery records before W104.3's last part, and the suite beyond its header and the start of
  its page cases: this phase changes no product file; W104.5 grounds on them.
- `DESIGN-CHARTER.md`: nothing under `plugins/` changes here. W104.5 must read it.
