# W107.1 - delivery record

**Phase:** W107.1, the dashboard's five last items built and released together. Delivered 2026-12-27 as keel 0.105.0.

**Evidence, repo keel:** commits `ef049ac` and `6dc4208` on `main`, the second tagged `v0.105.0`, and `changes-keel.patch` beside this record, which holds
both and was taken before the second.

**What it produced:** projects are ordered by a grip or the arrow keys and archived on the page alone; a project's page starts a session
with no phase; the home page's New project button starts one that runs keel's setup in a folder of the dashboard's own; five colour schemes,
or the computer's. The skill text and the changelog's 0.105.0 entry describe what ships. Suites: the runner's part `texts` (33 rows) and,
under `-Live`, its part `project`; the page's part `home` (40 rows).

**W107.1-C12, declared `post-enact`: holds.** `git ls-remote origin` shows `main`, `release` and `v0.105.0` at
`6dc4208d428ccc8964efc1e9c19b31d0c7917346`, and `v0.104.0` still at `5149b5f`. GitHub's suites run 52061668854 for that commit concluded
`success` in 1 h 45 min of the 150 minutes allowed: sixteen suites, 0 failures, the page suite with 308 cases, the session reader's with 119
and the runner's with 149 among them. That is 15 minutes more than for 0.104.0, so 45 are left for what later work adds.

**Keel's own files, asked about in a session for a new project:** nothing was widened. The runs asked 5 to 13 permissions, with the Haiku
model; the operator was told so before the approval.

**Older rows this phase changed,** each named in `build-notes.md` with what it shows against `v0.104.0`: in the page suite
`C6-case-start-only-where-offered`, `S11-case-start-only-where-offered` and `T1-case-start-only-where-offered`, and the header's time for S7,
now 40 s; in the runner suite `C9-case-every-route-is-walked`, `C9-case-each-route-refused` and `C9-control-all-right-is-accepted`, the list
of allowed writes and process starts, and the paid row `C6-case-live-what-was-asked`, which names a request the suite refuses and no longer
fails on it.

**Items the verify reports of rounds 5 and 6 noted without deciding on them:**

1. The suite's own filter, `Test-DrMay`, refuses any command holding `push`, a harmless `Push-Location` included, so one paid run's project had no
   document index. Left: it is in the test alone, the project was made and startable, and an edit would have called for another verify round. That
   session also said an earlier try at the index had failed; the cause is not known. W107.2's prompt has the session look for the index in
   the project the operator makes.
2. The skill's description says a project's page "opens on its Claude Code sessions by day", though its entries and the new box stand above that
   list. Left: the skill's body gives the order rightly, and the phrase names the main list.
3. Windows' path limit is in the server too: from a user folder of 67 characters or more a new-project session's transcript is said to be gone
   while it is there. Left: under `C:\Users\` that takes a folder name of 58 characters, and a Windows account name has at most 20. For an item's
   session, or one with no phase, the limit comes where user folder and project folder together have 199 characters, as at `v0.104.0`.
4. The suite's comment says Windows takes 260 characters; that counts the closing null, so a path of 260 fails already. Left: the lengths
   it gives are right.
5. The runner suite's part `texts` reaches 250 characters on GitHub's runner, and would fail from a temporary folder of 44 characters, where the
   runner's has 39. Left: it passes there. A longer name in either suite's folders is to be counted first.

**Paths a helper's close named,** all written by the working session itself and all left in place, as the operator was told at the human gate: the plan
reviewer's, `plan.md`; the round 4 verifier's, `SKILL.md` and `changes-keel.patch`; the round 5
verifier's, `wrappers/keel-dashboard.ps1` and
`changes-keel.patch`, in a last wording change of that script's header made after the dispatch was opened and before the verifier was started.

**What later work should know:**

- Two older timing rows, `C11-case-overview-within-2-s-of-30-MB` and `C5-case-the-largest-holds-nothing-up`, failed once on a busy machine and
  passed alone.
- That a new-project session keeps the project out of its own folder is an instruction to a model, not a lock.
- The operator's dashboard and this repository's `plugins/` are the same files: nothing there may change while W107.2 is open.

**How it went:** plan review round 1 returned 7 findings, all accepted. Verify rounds 1 to 4 each failed on C10 alone, over sentences in the skill
text or a script's header, several of them older than this phase; no round found a fault in what the dashboard does. The cap was reached after round 3
and the operator allowed two more. Round 5 found no failing row, and the operator approved the release on 2026-12-26. GitHub's suites run
52041364434 for `ef049ac` then failed nine rows of the page suite, from one cause in the suite: a path too long for Windows on the runner alone.
The operator allowed one more round, and round 6, by a fresh verifier, reproduced the failure and passed the repair.

Docs impact: none

Remaining phases: unchanged
