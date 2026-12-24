# W105.0 grounding

Taken 2026-12-24 on this machine, at commit `a9fd927`. The instruments are `probe1.py` to `probe4.py`
and `read-probe.ps1` in `%USERPROFILE%\.keel\projects\keel\phases\W105.0\scratch\`. They print counts,
dates and money only, never a line of a session.

Measured: the state, the sources and the transcripts, as listed below.

**State.** `keel-state.ps1 status` exits 0: 40 phases, next is W105.0. `order` gives W105, W106, W107,
W94, W95, W100. `keel-index.ps1` exits 0 (54 documents). The release in the tree is marketplace
0.102.0, keel-surfaces 0.6.0, keel-workflow 0.93.0.

**Sources read.** `CHARTER.md`; `plan/epics/E4_local-web-dashboard.md` whole; the body and the comment
of issue 48; `SPEC_TEMPLATE.md`; the W104 spec; W104.0's grounding and plan; the dashboard's server
script, `app.js`, `app.css`, `index.html` and `SKILL.md`.

**What the page has today.** The server is one loop on one thread: it waits 200 ms for a request, then
does its own upkeep. Slow reads run as child processes, at most two at a time. The project page shows
a head, "Needs you", "Next", the tree, the lanes and a side panel. The page's model keeps each gate's
verdict and drops its time. It holds nothing about sessions. `status -Report` gives each phase the
newest verdict per gate with its time, and no author or machine; `progress/closed/<ws>.json` holds
every verdict with both.

**Keel's own transcripts** (`probe1`, `probe2`): 159 files, 43 sessions and 116 subagent files,
335.0 MB, 97,631 lines, none unreadable. Every subagent file sits in its parent session's `subagents`
folder and carries the parent's session id. 10,526 distinct responses over 20,476 records, so a
response is written more than once and must be counted once. No response is in two files. Every
response carries its model; the user records carry the mode, the assistant records the effort. 18
records mark a compaction, with the token count before and after.

**Cost** (`probe3`, with the prices on Anthropic's pricing page as fetched the same day): $872.05 at
list price over keel's sessions, $324.56 of it in subagent files. $824.08 falls to a phase when each
response goes to the first stage-moving command at or after it, $20.34 comes after a session's last
such command, and $27.63 is in sessions with none.

**Against a second instrument.** Claude Code writes its own running cost into 42 of the sessions.
Ours equals it or is a few percent under on most (23.01 and 23.01; 35.29 and 36.00; 77.72 and 81.34).
Two differ otherwise: 37.25 against 0.00, and 10.88 against 10.39. The cause of either is not known.

**Tying a verdict to its session.** 301 verdicts in the closed files, all from this machine. Matching
by the `record-verdict` command in the transcript, and matching by the nearest record in time, each
found one session for all 301 and the two agreed on all 301. No two sessions here overlap in time, so
this data cannot show which of the two methods holds when sessions run side by side.

**Reading time** (`read-probe.ps1`, Windows PowerShell 5.1): 2,048 ms to read all 335.6 MB, 3,916 ms
to read it and parse the assistant lines. The largest file is 13.7 MB.

**How long transcripts last** (`probe4`, and Claude Code's settings reference fetched the same day).
Claude Code deletes a transcript once it is older than `cleanupPeriodDays`, by default 30, in a
background sweep that shows no message; subagent files go with their parent. The setting is not set
here, in the user's settings or in keel's two. The machine holds 297 session transcripts and the
oldest is 30.1 days old. Of keel's 43, 30 are over 15 days old. Six registered projects have a folder
that still exists. Keel's 264 newest verdicts all fall inside its transcripts' span. Four of the other
five hold 1,247 verdicts (101, 915, 176 and 55), the newest dated 2026-11-07, and no transcript at
all; the fifth has no phases. The control for that absence is keel itself, found by the same match.
All transcripts on the machine come to 2,229.5 MB in 1,085 files.

Epic E4 did not know this. Its W105 rows assume the session history is there to read.

Not read: the text of any message in a transcript, because no figure here needs it; the transcripts of
other projects beyond a count and their dates, because the format does not change by project; the
downstream copy's source, which is not public; `DESIGN-CHARTER.md`, because this phase changes no
plugin file.
