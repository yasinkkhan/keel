# W102.4 investigation - 2026-12-09

## The question

Why GitHub's run of `suites.yml` on `main` is cancelled at 150 minutes since `362760c`, where the
runs before it took 39 to 63 minutes; and what repair, under `scripts/`, brings it back.

## The run the diagnosis used

One `workflow_dispatch` run of `suites.yml` on the temporary branch `ci-timing`:

- **Run 48301076043**, head `a507a67` (`672a098`, whose `scripts/` are those of `362760c`, plus a
  timing `suites.yml`, `.github/ci-probe.ps1` and `.github/ci-suite.ps1` on the branch only).
  Pushed and dispatched on the operator's word ("A, push and start the run", 2026-12-09).
  `gh run view 48301076043 --json event,headBranch,headSha,status,conclusion,createdAt,updatedAt`:
  `event` `workflow_dispatch`, `headBranch` `ci-timing`, `conclusion` `cancelled` (cancelled by this
  session once the timings below settled the cause, as the question put to the operator said it might
  be), created 12:23:27Z, updated 12:52:04Z.
- Two jobs: `probe` (the cache probe, concluded `success`) and `suites` (each suite as its own step,
  in the order `check-suite-docs.ps1 -Strict` runs them; three finished before the cancellation).
- The log is saved as
  `~/.keel/projects/keel/phases/W102.4/scratch/run-48301076043.log` (`gh run view 48301076043 --log`,
  exit 0). Every line quoted below was taken from that output, after the job, step and timestamp
  columns.

The runner image, from the log (both jobs, step `Set up job`):

```
Image: windows-2025-vs2026
```

## What the run measured

### The probe: every child start costs about 24 seconds unless its cache is whole

```
PROBE modules available (Get-Module -ListAvailable): 264
PROBE default cache at start: absent
PROBE A default run 1: 25.64s exit=0
PROBE default cache after A: exists, 293640 bytes
PROBE C moved, empty scratch cache, run 1: 24.66s exit=0
PROBE C scratch cache after its runs: exists, 293640 bytes
PROBE E warming child (discovery, then 15 s wait): 39.81s exit=0
PROBE E scratch cache after the warming child: exists, 1678137 bytes
PROBE E moved, warmed scratch cache, run 1: 0.55s exit=0
PROBE E moved, warmed scratch cache, run 1 wrapper verb list: 0.92s exit=0
```

The rest of the probe's 45 `PROBE` lines (same log) say the same: conditions A (default cache), B
(user folder moved, no variable: the suites before `362760c`), C (moved, variable pointed into an
empty scratch folder: the suites now) and D (moved, scratch file seeded with a copy of the 293640-byte
default cache) each took 22.94 to 25.68 seconds a child start, for a command-discovery child and for
the wrapper's verb list alike. Only E, whose cache file was first written by one child that looked up
a missing command and then waited 15 seconds, brought a start to 0.54 to 0.55 seconds (wrapper 0.87
to 0.92). The runner lists 264 modules (this machine 92), 103 of them under
`C:\Modules\az_15.6.1`.

So on GitHub's runner a child `powershell.exe` analyses the modules again on every start (about 24
seconds) unless the cache it reads was saved whole, and the short-lived children the suites start
save it only in part (293640 bytes, against 1678137 written by the waiting child), so the next child
pays again.

### The suites: the ones that point the cache into scratch run many times slower there

From the `suites` job, the `SUITE` lines `.github/ci-suite.ps1` prints:

```
SUITE test-plugins-gate end 2026-12-09T12:25:09Z exit=0 seconds=85
SUITE test-quarantine end 2026-12-09T12:30:11Z exit=0 seconds=301
SUITE test-outward-guard end 2026-12-09T12:51:33Z exit=0 seconds=1,281
```

and their summary lines `test-plugins-gate: 220 case(s), working tree 0 failure(s).`,
`test-quarantine: 7 case(s), 0 failure(s).`, `test-outward-guard: 46 case(s), 0 failure(s).`.
`test-signal-judgement` started at 12:51:33Z and was cancelled.

`test-plugins-gate` holds no cache line. `test-quarantine` (1 line) and `test-outward-guard` (2) do.
Here, at the same scripts: `test-quarantine` 20 seconds (`powershell.exe -NoProfile -ExecutionPolicy
Bypass -File scripts/test-quarantine.ps1`, exit 0, `7 case(s), 0 failure(s).`), against 301 on the
runner, fifteen times as long; `test-outward-guard`'s time here is in the baseline below. At that rate the eleven suites holding the line cannot finish in 150 minutes, which is what
both attempts of run 48199308846 show.

## The cause, and what is not measured about it

**Cause:** each suite now points every child's module analysis cache at a fresh file in its own
scratch root (D6, D14). No child the suites start saves that file whole, so on GitHub's runner,
with 264 modules, every child start re-analyses them, about 24 seconds each, for every wrapper call
in eleven suites. The suites' slowness is in the 24-second child start, measured in the probe on the
same runner, and in the suite times above.

**The repair this points to keeps the cache where D14 puts it.** Before each suite's first child
reads the scratch cache, one child that looks up a missing command and then waits 15 seconds writes
it whole (condition E: 0.55-second starts after it, on the runner). That leaves the cache path, its
scratch root and every line D14 describes as they are, so D14 and D6 stand and D17 does not require
an operator decision on it.

**Not measured, and stated as such:**

- Why the runs before `362760c` were fast. The probe's condition B (the old shape) was as slow as C
  on this run, because no process in the probe had saved a whole default cache. The likely account,
  unmeasured: before `362760c` the children read the default cache, which some longer-lived process
  in the real run (the `check-suite-docs` process itself is one) saved whole, and since `362760c`
  each suite reads a fresh scratch file that nothing saves whole. The repair does not depend on it;
  W102.4-C2's run of the whole repaired tree under `main`'s unchanged `suites.yml` is what settles
  whether the repair is enough.
- The exact rule by which PowerShell 5.1 decides when to save the cache. What is measured: children
  living about 24 seconds saved 293640 bytes; one that waited 15 seconds after its lookup saved
  1678137 bytes; here, children living about 2 seconds saved nothing (local probe below).
- Whether `test-concurrent-writes`' timing row `PAUSED-KILLED-within-the-wait` passes on the runner
  once starts are fast. Its failure in attempt 2 of run 48199308846 (17177 ms against a 10000 ms
  wait) is consistent with a 24-second child start; W102.4-C2's run answers it.
- The other ten suites' times on the runner under the current tree (the run was cancelled after
  three); the three finished, and the probe, settle the cause.

## Local control

The same probe, `~/.keel/projects/keel/phases/W102.4/scratch/cache-probe.ps1`, run here before the
push (`probe-local.txt` beside it, exit 0, 54 seconds): 92 modules; A 0.64 to 0.68 s; B 1.87 to
2.02 s; C 1.89 to 2.17 s, `C scratch cache after its runs: absent`; D 0.39 to 0.44 s; warming child
16.92 s, then `E scratch cache after the warming child: exists, 72088 bytes` and E 0.39 to 0.40 s.
So here too a warmed scratch cache is the fast case and the empty one is not, at a twelfth of the
runner's cost per start, which is why this machine never showed the slowdown.

Positive control: the instruments here are the probe's timer and file check, and the log search.
The probe discriminates in both directions on the same run: E's 0.55-second starts and A to D's
24-second starts came from the same stopwatch on the same runner, and the file check reported
`absent` for C here and `exists, 293640 bytes` for C there, so it reads both states. The log search
found all 45 `PROBE` lines and all three `SUITE ... end` lines in `run-48301076043.log`
(`grep -a -c 'PROBE '` printed 45); a line the run never printed, such as
`SUITE test-signal-judgement end`, is found by the same search zero times, since that suite was
cancelled before it ended.

## Case counts at grounding (for W102.4-C4)

Taken by running the eleven suites at `672a098` here, in the worktree of branch `ci-timing`, whose
`scripts/` equal `672a098`'s (`~/.keel/projects/keel/phases/W102.4/scratch/run-suites.ps1`, output
`baseline-672a098.txt` beside it). That run was still going when this file was written; its counts
are recorded in `plan.md`, under "Case counts at grounding".

## Questions resolved without asking

Logged with `open-question` on W102.4: whether the repair needs D17's operator decision (no: the
cache stays in the scratch root), and whether to cancel the diagnosis run early (yes: the operator's
approval of option A named it).
