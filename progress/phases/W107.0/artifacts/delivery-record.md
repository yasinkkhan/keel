# W107.0 - delivery record

**Phase:** W107.0, planning workstream W107 (the dashboard's last items, then the whole dashboard in use), kind plan.
Delivered 2026-12-26.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W107_the-dashboards-last-items.md` (the spec), D21 to D24 in `plan/epics/E4_local-web-dashboard.md`, C6
in `CHARTER.md`, `plan/prompts/W107.1-prompt.md`, and the artifacts under `progress/phases/W107.0/artifacts/`. The commit
that carries them is pushed to `main` after this record is written; its hash is in the session's hand-back.

**What it produced:** a spec with two phases in numeric run order - W107.1, the five items built and released together as
marketplace 0.105.0, and W107.2, the operator's regular use of the whole dashboard - with 16 decisions and 18 checks.

**The operator's answers:** the trial stays last (E4 D21); a session with no phase starts only in a keel project (E4 D22);
the home page gets a New project button (E4 D23), which the session first advised against; keel is planned as fewer, fuller
builds (charter C6); and, at the human gate, the trial runs from this repository's own `plugins` folder (spec D15), which
is thereby decided by the operator and recorded as E4 D24.

**W107.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both ways.
`progress/phases/` holds W107.1 and W107.2 besides W107.0 and no other phase of W107, and section 4 lists those two. Each
stored scope equals its cell, and actor, run order and repo are as it says.

**Items the last verify report noted rather than failed**, both answered in W107.1's prompt and not in the spec, whose text
they do not contradict:

1. A project that is concluded and in which this machine is no one's: the second decides, so no session with no phase is
   offered there.
2. A project not read yet: the box is not offered until it is read, with that reason, as for every other start.

**How it went:** plan review round 1 returned 10 findings, all accepted. Verify round 1 failed on one contradiction with
E4 D2 outside the check rows, with C1 to C7 passed; round 2, by another fresh verifier, passed them all again. When the
first verifier's dispatch was closed, two paths had changed, `plan.md` and the spec: both were this session's own repairs,
begun after the verifier had reported.

**Measured on the way, for later work:** Claude Code started by a program runs a folder's own hook without asking; and
keel's setup of a new project begins in a folder with no project, asking permission for keel's own files there.

Docs impact: none

Remaining phases: unchanged
