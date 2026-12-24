# W105.1 grounding

Taken 2026-12-24 on this machine, at commit `7d4ace5`. Instruments of this phase are in
`%USERPROFILE%\.keel\projects\keel\phases\W105.1\scratch\` ("the scratch folder"); they print counts,
key names, ids, dates and money, never a line of a session.

Measured: the prompt's "What is already true" and what the reader depends on, as listed below.

**The planning figures.** `measure.py` from W105.0, run again, printed the same output byte for byte.
`measure5.py` printed one line differently: its count of session folders is 44 where it was 43, the
line W105.0's delivery record says will move; every other line is the same.

**The product.** `git diff --stat v0.102.0 -- plugins scripts` prints nothing: both are unchanged since
the release. `git ls-remote origin refs/tags/v0.102.0 refs/tags/v0.103.0` prints one line, `v0.102.0` at
`8e64854`. The manifests read marketplace 0.102.0, keel-surfaces 0.6.0, keel-workflow 0.93.0.
`main` here and on the remote is `7d4ace5`. The document index is current (56 documents).

**The transcripts' shape** (`schema.py`, over keel's folder: 163 transcript files, 119 of them under
`<session>/subagents/`):

- 10,605 distinct responses; the records of one response always carry the same usage (0 of 10,605
  differ), so which of them is counted does not matter.
- Every response carries `speed` (`standard`), `service_tier` (`standard`), `inference_geo` (`global`) and
  `effort`, except 59 from `<synthetic>`, which carry none. None used the server's web search.
- The mode a prompt was given in is `permissionMode` on the `user` records that are prompts (392).
- A compaction is a `system` record with subtype `compact_boundary` (20).
- `isSidechain` is false on every main-file record and true on every subagent-file record.

**The state tool's accepted lines**, read from `keel-state.ps1` where each verb prints its success, and
counted in keel's main threads (`cmds.py`): 709 accepted lines; 692 answer a command that holds the
verb. The other 17 come from commands that do not hold it (a script file, or a log being read). 4
`add-phase` lines answer a command whose phase id is a variable. No accepted line was printed with the
session outside keel's folder.

**The rates.** The pricing page, fetched today: Opus 5.6 and 5.5 as the spec's section 1 says. It also
gives fast-mode prices for some models, a higher price for Haiku 5.5 above 100,000 prompt tokens, 1.1
times for US-only inference, half price for batch, and 10 dollars per 1,000 web searches. It says there
is no higher price for long prompts on 4.6 and later models other than Haiku 5.5. The model ids are
from the models overview and deprecations pages, fetched today.

**The checker.** `scripts/check-suite-docs.ps1` runs fourteen suites, the last in its section 29, and
says "fourteen" of the suites in four lines that a fifteenth makes wrong.

Not read: the text of any message; other projects' transcripts; the parts of `keel-state.ps1` away from
the twelve verbs' success lines and its parameters; the body of `test-dashboard.ps1`'s rows, since this
phase changes neither the server nor the page.
