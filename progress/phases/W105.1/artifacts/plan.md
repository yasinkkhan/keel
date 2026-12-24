# W105.1 plan - the session reader

Serves `plan/workstreams/W105_session-history-and-cost.md` section 5, phase W105.1, R1 to R13. The
checks are the spec's W105.1-C1 to C13, unchanged.

## Changes

| # | File | What changes |
|---|---|---|
| 1 | `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-sessions.ps1` | new: the reader |
| 2 | `plugins/keel-surfaces/skills/keel-dashboard/prices.json` | new: the dated rates |
| 3 | `plugins/keel-surfaces/skills/keel-dashboard/SKILL.md` | a section on running the reader by hand, with the command that builds the full phase list, and what it keeps. The spec's phase table does not list this file for W105.1; it is added because section 5 says the reader runs by hand, and a short phase list gives a wrong split. The skill's description speaks of the server and stays true |
| 4 | `scripts/test-dashboard-sessions.ps1` | new: the suite |
| 5 | `scripts/check-suite-docs.ps1` | section 30 runs the suite under `-Strict`; "fourteen" becomes "fifteen" where it counts the suites |
| 6 | `CHANGELOG.md` | the `## marketplace 0.103.0` entry, `keel-surfaces` 0.7.0, saying the page does not show the records yet |
| 7 | `plugins/keel-surfaces/.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` | keel-surfaces 0.7.0, marketplace 0.103.0 |
| 8 | `README.md`, `ARCHITECTURE.html` | rebuilt with `gen-suite-docs.ps1 -Write` |

Nothing under `plugins/keel-workflow/`, `web/` or in `keel-dashboard.ps1` changes.

## The reader

`keel-sessions.ps1 -Project <name> -Root <folder> -Phases <id,id,...> [-Prices <file>]
[-TimeZone <id>]`. Exit 0 with one
JSON document on stdout; exit 2 with a message for a bad argument (a project name that is not a plain
name, no usable phase id, an unreadable price file). `-Phases` is one comma-separated string, since `-File` cannot
bind a list. `-TimeZone` is the zone whose midnight divides days, the machine's own by default; the suite
names one, so its day rows can fail on a machine set to UTC.

1. **Which sessions.** The project's places are its root and git's linked worktrees of it. Candidate
   transcript folders are those whose name begins with a place's encoded path. A session belongs when the
   first working directory in its own transcript is a place or below one, compared as full paths with a
   closing separator.
2. **What is read again.** The record keeps the sizes and times of the files it was made from and a hash of
   the rates, the phase ids and the reader's format. All equal: the record stands. When the
   session's own transcript is gone, the record stands for good. A session whose own transcript is there is
   read from the files that are there; a subagent file that has gone since is counted in the record
   (`filesGone`), because its cost leaves the figure.
3. **Reading.** Files are opened shared, line by line; a line that is not JSON is counted in the record.
   A response is one message id with request id.
4. **Whose response (D14).** The stored record holds one 12-character hash per response counted, because
   nothing in a fork's transcript marks a copy. **D2 and D15 do not name these hashes, so they are put to
   the operator at the human gate as an addition to what they approved.** A response already counted in another session's stored record is that one's.
   Between sessions read in the same run, the one whose transcript file was created first has it.
5. **Commands (D5, D6).** As investigation section 3. Main thread only. An accepted command naming an id
   that is not in `-Phases` is counted in the record (`unlisted`), so a short list shows.
6. **Days and context.** Days are divided at local midnight. The context figure, the peak and the models
   leave out `<synthetic>` records, which are Claude Code's own notes with no tokens; so do the counts.
7. **The split.** Each response goes to the first accepted stage-moving command at or after its first
   record, else to the project's share. Sums are kept in decimal, so parts add up exactly.
8. **Rates.** By model (a trailing `-yyyymmdd` dropped), speed and prompt size. Anything else is
   counted under its model as unpriced: an unknown model or speed, a service tier other than standard, an
   inference region other than global (none given, or `not_available`, is the standard price: models before
   4.6 have no region), cache writes whose two kinds do not add up. A web search made by
   the server is priced per search.
9. **No text.** Every value copied from a transcript passes one test, a short run of letters, digits and
   `. _ - < > [ ] : @`; anything else is written as `other`. Unread text is never kept.
10. **Writing.** To a temporary file beside the record, then replaced, and only when the content differs.
   Nothing is ever deleted but the reader's own temporary file. The printed document leaves out the
   hashes and file stamps.

Known limits, stated in the script's header: a session run in a worktree removed before the reader saw
it; a command whose printed line was cut or redirected, or run from inside a script file (17 of
keel's 709 accepted lines answer a call that does not hold the verb, 11 of them `add-phase`; some are logs
being read, and the two cannot be told apart); a subagent file that has gone; a session that changed folder and drove
another project without `-Path`; requests Claude Code makes that no transcript records, so the cost is a
little under the whole.

## How each check is decided

- **C1 to C4, C6 to C9 and C10's unpriced half:** rows of the suite, each case beside its control, over
  made-up transcripts in a scratch home. C2's rows assert `entrypoint`. Fixture transcripts use the key
  names `schema.py` listed. C5's fork fixture is two files with the shape investigation section 1
  measured, a later response in each. A day row crosses local midnight and not UTC's, in a named zone. A row
  puts free text in the copied fields (model, mode, effort, `entrypoint`), and one ends a session on a
  `<synthetic>` record.
- **C5 on keel's own transcripts:** keel's transcript folder is copied once to the scratch folder under a scratch home;
  `second.py` there, in Python and written without the reader's code, counts the copy, and the reader is
  run on the same copy. Tokens by kind and cost must be equal; `second.py --every-record` must differ. **The copy is
  deleted as soon as the figures are taken**, by this session and by the verifier, since it holds whole
  conversations.
- **C10's rates:** `prices.json` compared with the page fetched on the day by the verifier.
- **C11:** the suite takes `-AgainstReader <path>`; four copies of the reader, each broken in one place,
  must fail in the rows named for that rule and in no harness row, and an unbroken copy must pass.
  A copy that does not run at all proves nothing.
- **C12, C13:** the manifests, the tags and `git diff --stat v0.102.0`.

## Order

Reader and prices, then the suite, then the mutations and `second.py`, then the docs and versions, then the
patch, then a fresh verifier. After approval: commit, push to `main` with no tag, read `main` back from the
remote, then read GitHub's run of the suites for that commit. A failure there is answered by a follow-up
commit before the phase is recorded as delivered.

## Plan review, round 1

Twelve findings, all answered above: the hashes (1, to the operator at the human gate), the frozen
record (2), local midnight (3), the no-text row (4), the rows a broken copy must fail (5), the copy of the
transcripts (6), commands in script files (7), the phase list (8), the region of older models (9),
`<synthetic>` records (10), GitHub's run (11), `SKILL.md` (12).

The close of that review's dispatch named three paths written while the reviewer was out: `grounding.md`,
`investigation.md` and `plan.md`, all in this folder. All three were the working session's own edits in
that time; the reviewer wrote only to the scratch folder.

## Verify round 1, and the repairs

Round 1 passed all thirteen checks and noted four things, all repaired, each with rows in the suite:

- A fork whose copy ends on a prompt with no response took its start, a day and a mode from the first
  session. The copy now ends at its last line: the last copied response, or a later prompt the first session's
  transcript holds too. Once that transcript is gone, the start already recorded stands.
- A fork opened and left with no response of its own gets no record.
- Claude Code's own `<synthetic>` notes, which use no tokens, are no longer counted as responses, nor as unpriced.
  `second.py` leaves them out too.
- `-Path`, `-Phase` and `-Gate` are read when cut short, as the state tool takes them.

The changelog now also names the file names, sizes and times a record keeps.

## The charter's eleven questions

1. A new thing? Yes: a script and a data file, inside an existing skill. The spec's D9 decided a script of
   its own, and nothing existing reads transcripts.
2. Duplicates a fact? The rates have their home on the pricing page; the file is a dated copy that names
   its source, since the reader must work offline and old sessions keep the rates they were priced at.
3. Caches something fast? Yes, the rates and the session records; both dated, and the record is the only
   copy once the transcript is gone, which is the operator's D2.
4, 5, 6, 7. No.
8. An unmeasured claim? No: the figures come from the transcripts, and what they leave out is stated.
9, 10. No.
11. Solved elsewhere? Token-cost readers of these transcripts exist, but none ties a response to a keel
   phase, and keel ships no third-party code.

## Outward text

`CHANGELOG.md` and `SKILL.md` are product files in this repository; no ticket, message or signal is drafted.
