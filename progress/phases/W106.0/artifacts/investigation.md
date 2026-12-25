# W106.0 investigation

Both questions were put to the operator on 2026-12-24 and answered the same day.

Positive control: the search that finds no session file after a session closes finds it by the same match
while the session is open; the made-up flag shows what a refused flag prints, which none of the flags used did.

Advisor 1 (Claude Code's headless documentation) was dispatched and returned; the close named no path. Its
bracket was opened a few moments after the helper started. Two of its claims were taken again at the source:
the terms, and what happens to one session open twice.

## Settled without asking

- **Does W106 need another open workstream first?** No. It needs W104, which is delivered (E4 D6).

## Q1: a second session in a project that already has one working

Put 2026-12-24. Options: A, allowed after a warning that names the session already open (recommended); B,
refused; C, each session gets a copy of the project's folder of its own.

What bears on it: the state tool locks its own writes (`scripts/test-concurrent-writes.ps1`), and nothing
locks the project's other files. E4 keeps "several sessions side by side" from the copy, a mark made by the
planning session; its trial asks for two sessions in two projects, which every option allows.

Answer, Yasin Khan (p-3f0f), 2026-12-24, in full: "proceed with recommendation". That is option A.

As put, A also said: the page can spot sessions open in VS Code (three of keel's in the test, two of them
idle), and a clash is still possible once confirmed. The one session opened twice is refused in every option.

## Q2: whether Start also covers the steps that are not phases

Put 2026-12-24. `status` can name `close W<n>`, or `plan W<n>` for a workstream registered with no planning
phase, as next; neither is a phase, and E4's done-means for W106 speaks of phase sessions. Options: A, Start
is offered on whatever the project names as next, those two included (recommended); B, phases only.

Answer, Yasin Khan (p-3f0f), 2026-12-24, in full: "proceed with recommendation". That is option A.

Both answers are in E4 as D19 and D20.

## Found after the questions were put

- `Get-OrderWalk` and `Get-PhaseReasons` in `keel-state.ps1` were read: the report's `next` can be a phase, a
  close-out or a workstream to plan, and a phase that is not next carries reasons from a list of twelve kinds.
- The server puts two git settings meant for its own reads into its environment, which a session it starts
  would inherit. The spec takes them out (D13).
- A browser sends no Origin on a same-origin GET, which E4 D8 asks for on the session route, so that route is
  a POST (D11). Not measured here; W106.1-C9 decides it.

## Measured after plan review round 1

`p8.py`, `p9.ps1` and `p10.py`, with a `.out` for each part, in the same scratch folder.

- A session killed with its host in the middle of a turn went on for at least 45 s; in a Windows job object it ended
  in 0.1 s. The operator was told at Q1 only what each option does with a second session, so no answer rests on this.
- A waiting permission and a running tool leave different last records; a withdrawn request is named; a mode switch
  works; several choices and free words come back right.
- The review asked for the added instruction to be passed on a resume too. It is not seen there: a session keeps the
  one it was started with. The spec passes it at the start only.
- A server denied by name is not in the session's list.
