# W107.1 - what was built and what each run showed

Built in a scratch clone of `24c8fb1` and copied into the repository once every part passed there; the 13 copied
files were then compared byte for byte with the clone's. The change is `changes-keel.patch`.

## Runs, 2026-12-26

| Run | Result |
|---|---|
| `test-dashboard.ps1`, its five parts at once | pages 135, list 47, talk 72, stop 31, home (new) 40 cases; 0 failures |
| `test-dashboard-runner.ps1`, six parts | 149 cases, 0 failures; 33 of them in the new part `texts` |
| `test-dashboard-sessions.ps1` | 119 cases, 0 failures |
| `test-dashboard-runner.ps1 -Mutations` | 21 runs, 0 not as expected: 15 planted defects each found, six unbroken parts clean |
| `test-dashboard-runner.ps1 -Live` (paid) | 26 cases, 0 failures; 0.11 dollars for the older rows and 0.08 for the new project |
| the suites as `v0.104.0` left them, on `v0.104.0` | page 135, 47, 72, 31; runner 116; session reader 119; 0 failures |
| `check-suite-docs.ps1` in the repository | clean |

Contrast over ten views in each of the five schemes: the least text is 5.07 to 1 and the least mark 3.10 to 1.

## The new suites against `v0.104.0`'s server and page

- **`home`, 40 cases, 34 failures.** The new rows that pass: `C1-control-no-order-is-the-tools-own`, a control, and
  the five `HARNESS` rows, which look at the suite itself.
- **`texts`, 33 cases, 32 failures.** The one that passes: `C14-control-an-item-is-told-what-it-was`, a control.
- **The older parts: six failures, all in rows this phase changed.** Page: `C6-case-start-only-where-offered`,
  `S11-case-start-only-where-offered` and `T1-case-start-only-where-offered`, which now want the two boxes too.
  Runner: `C9-case-every-route-is-walked`, `C9-case-each-route-refused` and `C9-control-all-right-is-accepted`, which
  now walk the two new routes.
- **Changed without a failure there:** the header's time for S7, 20 s to 40 s.

## Keel's own files, asked about in a session for a new project

Three paid runs each made the project. They asked for 8, 5 and 10 permissions: the state tool's and the index
script's commands, writing a file, and reading the charter template and the project-planning skill's templates,
which lie outside the session's folder. None was refused.
**What the phase did:** nothing was widened. The skill text says that several permissions are asked, and the operator
is told at the human gate. The rows run with Haiku, so a stronger model's count is not known.

## Paths a helper's close named

The plan reviewer's close named `plan.md`. The working session wrote it in that window.

## Repairs after verify round 1

- `SKILL.md`: the home list's order as the page draws it, a project's waiting sessions before its entries; and what
  each kind of session is told of starting again.
- `wrappers/keel-dashboard.ps1`, header only: a stopped session with no item says what it was doing under its box.
- `scripts/test-dashboard.ps1`: `Read-DhSettings` reads the settings file again when a read meets the server's write.

After them: the page suite's `home` 40 cases and the runner's `texts` 33 cases, 0 failures; `check-suite-docs.ps1` clean.

## Repairs after verify round 2, all of them wording

- `SKILL.md`: the dot of a gate whose verdict is now another session's is the faintest, not the palest, which was false
  in the dark schemes; and End says what happens to a session that does not stop by itself.
- `CHANGELOG.md`: the once faint text "stands out more", not "is darker", for the same reason.

Two timing rows older than this phase (`C11-case-overview-within-2-s-of-30-MB`, `C5-case-the-largest-holds-nothing-up`)
failed once for that verifier on a busy machine and passed alone. They are left as they are.

## After verify round 3

The cap was reached and the operator allowed up to two more rounds, for this phase only. Repairs, all in `SKILL.md`
and all wording: what the key guards, said in the description and under "The address and its key"; where the box for a
session with no phase is missing; that an item is refused "with the reason", since some reasons are the dashboard's own;
and that a new-project session asks before most commands unless the settings or the mode allow them.

## After verify round 4

- `wrappers/keel-dashboard.ps1`, header only: a line of the state tool, sent as it is, can name a path; what the page
  shows comes from the state tool for a project and from elsewhere for sessions; when a project is read again.
- `SKILL.md`: the key is made at each start, and printed only where the browser is not opened; what a session says is
  shown laid out. The header of `scripts/test-dashboard.ps1`: a request for data needs the key.
- `scripts/test-dashboard-runner.ps1`: the paid row `C6-case-live-what-was-asked` no longer fails when the model asks for
  something the suite refuses by its own limits; it names it. That verifier's run asked 13 permissions, 2 of them
  listings outside the scratch folder, which the suite refused, and the project was made all the same. So "none was
  refused" above is of this session's three runs alone.

The close of that verifier's dispatch named `SKILL.md` and `changes-keel.patch`. The working session wrote both, in a last
wording change made just after the dispatch was opened and before the verifier was started.

## After verify round 5, and GitHub's failed run

The close of round 5's dispatch named `wrappers/keel-dashboard.ps1` and `changes-keel.patch`. The working session wrote both, in a last
wording change of that script's header made just after the dispatch was opened and before the verifier was started.

Commit `ef049ac` was pushed to `main` on the operator's approval. GitHub's suites run 52041364434 for it failed nine rows, all of
`test-dashboard.ps1`'s part `home`, and nothing was released. The cause is in the suite: the made-up user folder `home-home`
stands twice in the path of a new project's transcript, 262 characters on the runner and 250 here, where Windows takes 260. With a
temporary folder as long as the runner's, the committed suite fails the same nine rows here; with the folder named `hh`, and `hn` for the
one of the server with no project, all 40 rows pass at that length. The change is those two names and a comment.
The operator allowed one more round for it. `changes-keel.patch` is now taken against `24c8fb1`, so it holds the whole phase.
