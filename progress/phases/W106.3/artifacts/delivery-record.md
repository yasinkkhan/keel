# W106.3 - delivery record

**Phase:** W106.3, after a stop, images, and the release. Delivered 2026-12-26 as keel 0.104.0.

**Evidence, repo keel:** commit `5149b5f` on `main`, tagged `v0.104.0`, and `changes-keel.patch` beside this record, taken before it.

**What it produced:** after the dashboard's server was stopped and started again, an item says what its session was doing, its panel
shows the earlier conversation, and Reopen goes on with it under its own id, or the reason stands there. Up to 20 images can be pasted
into a reply. The skill text and the changelog's 0.104.0 entry describe what ships. Suites: the runner's part `stops` (35 rows) and six
`-Live` rows; the page's part `-Only stop` (31 rows).

**W106.3-C10, declared `post-enact`: holds.** `git ls-remote origin` shows `main`, `release` and `v0.104.0` at
`5149b5fae04253ccda599711f000ebd1f5b96828`, and `v0.103.0` still at `7978e97`. GitHub's suites run 51953625898 for that commit concluded
`success` in 1 h 30 min of the 150 minutes allowed: sixteen suites, 0 failures, the page suite with 272 cases, the session reader's with 119
and the runner's with 116 among them.

**Facts the spec had otherwise, as measured on Claude Code 2.1.357:**

- **The last `last-prompt` record does not alone decide which branch a resumed session goes on from.** The rule that fits every measured
  transcript is in `investigation.md` and in the plan's "Review round 1"; the paid rows compare it with what the session remembers.
- **A `call-started` record is not written for every tool that runs.** One that only reads leaves none, so a session cut off during such a
  call reads as waiting for a permission. `SKILL.md` names this limit.

**Rows of the older parts this phase changed:** in the page suite `T4-control-a-session-of-the-last-server-said-gone`, now
`T4-control-a-session-never-listed-said-gone`; `T11-case-quarantined-by-its-code`; `S7-case-overview-beside-a-slow-reader` and
`S7-case-both-state-reads-beside-it`. In the runner suite the two rows that resume a session got a transcript, the rows on the reply's cap
the new cap, and `C9-case-every-route-is-walked` was added. Against `cb83a29` 26 of the 31 rows of `stop` fail and the other five are the
harness's own; no older row fails.

**What the paid rows cost:** 0.13083365 and 0.13171878 dollars for the two full runs that passed here, 0.09681076 and 0.06803706 for the
verifiers', and less for an earlier run that stopped at a fault of the suite and a shortened trial. A turn that is killed reports no cost.

**Items the verify report noted without deciding on them:**

1. The header of `scripts/test-dashboard.ps1` says of S7 "while the reader takes 20 s", where it is now 40 s: left, since the edit would have
   called for another verify round and changes nothing that runs. W107, which touches that suite next, can mend it.
2. From round 1: the comment "This server only reads" and the sentence on a refused image were mended, and S7 no longer depends on a quiet
   machine.

**What later work should know:**

- **A model is accepted only once the server has read Claude Code's list**, so a request sent right after a start that names one is refused.
  The page's "my settings" is not.
- **Claude Code leaves pasted images** in `%TEMP%\claude` after a session; nothing of keel removes them.
- **Nobody has used the page by hand yet**; that is W107's trial.

**How it went:** plan review round 1 returned 12 findings, all accepted. Verify round 1 failed C7 on two rows of the suites, none in the
product; round 2, by a fresh verifier, passed every check that could run before the push. The operator approved on 2026-12-26. What the probe
sessions left outside the repository was removed by exact id. A `memory` folder of that scratch project went with it, unread.

Docs impact: none

Remaining phases: no phases remain
