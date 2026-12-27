# Delivery record - W100.1

**Phase:** W100.1, the instrument and the figures before, of workstream W100 (what every session carries, cut
down). Actor agent. Delivered 2026-12-27.

**Evidence, repo keel:** commit `00df2ac` on `main`, "W100.1: a script that measures what a session carries, and
the figures before", pushed; `git ls-remote origin refs/heads/main` answered
`00df2ac348e16657c63c862f4ec7f1ae7ff34bb8`. The patch taken at the implement gate and re-taken after each repair
is `progress/phases/W100.1/artifacts/changes-keel.patch`.

**What it produced:**

- `scripts/keel-session-measure.py`, Python, standard library only. It reads Claude Code session transcripts and
  prints numbers, phase ids and fixed labels: the skill text and the ledger total a session took in, the cost of
  each gate, what comes back after a compaction, and what a helper is started with. `--phase <id>` finds the
  session that ran a phase whole; `--after <time>` lists the whole-phase sessions started since.
- Its fixture, `scripts/keel-session-measure-fixture/`, four files, with `sizes.txt` stating the expected output.
- `record/W100/W100.1-before.md`, in four sections.
- Two pins in `.gitattributes` (`.py` and `.jsonl` to LF), two dated SUPERSEDED lines in the spec under
  W100.1-C2 and W100.1-C8, and the index rebuilt.

**The figures later phases stand on** (all in the record):

- The two averages decision D1 judges against: 183,205 bytes of skill text for the three sessions with no
  compaction, 479,283 for the three that compacted.
- The loaded, carried, state tool and compaction figures of all six sessions equal section 1 of the spec, 24 of
  24 cells. The all-sessions ledger average prints as 402,071 where the spec gives 402,070: the exact mean ends in
  .5, cut off there and rounded up here.
- The six sessions cost 10.8803 to 38.3177 US dollars, each within 0.0001 of the dashboard's own figure.
- After each of the five compactions the orchestrator skill's body came back at 60,114 bytes of about 97,000,
  ending in a note that points at reading the skill's file; no earlier file read came back, only five paths.
- A helper of the default type starts at about 130,000 bytes and 48,000 tokens whatever its brief; a type with
  fewer tools starts at a third of that; the same start cost 0.4854 dollars on the session's model and 0.0061 on
  the small one. The ten probes cost 0.5219 dollars, under the 1 dollar of decision D10.

**The operator's answer:** at the human gate, 2026-12-27, "approve as it stands", on the change set, the verify
report with its nine noted items, the five questions settled without asking, and the two SUPERSEDED lines.

**W100.1-C8, the form that could only be run after the commit:** answered. `git diff --name-only a334d11 HEAD --
plugins` printed nothing. Positive control: the same command over `scripts record` listed six paths: the record,
the four fixture files and the script.

**How it went:** plan review round 1 returned 6 findings, 2 in a measured fact, all repaired in plan revision 2;
one of them, attachment type names printed against decision D9, was resolved by keeping D9 (the script prints
names from a fixed list only) and was shown to the operator. Verify round 1 failed with all nine rows passing: the
script printed a compaction's two token fields as the transcript gave them. Round 2 failed the same way on one
sentence of the record, about the note a cut skill body ends in. Round 3 passed. That used the phase's three
iterations. Each dispatch's close named only paths this session wrote itself (the patch, the record and the index,
re-taken just before round 3 was started).

**Items the verify report noted rather than failed,** each answered. Nothing the verifier read was changed after
its pass, so none of these is repaired here; each is carried to W100.2's prompt as a caveat on the record.

1. A phase id pattern that ignores case lets one non-ASCII character (the Kelvin sign) print as a phase id's
   letter. Not changed: it needs a made-up transcript, and the character is one letter. For W110, which rewrites
   the tooling this script's patterns follow.
2. A lone surrogate escape makes a whole transcript unreadable, exit 4 with the fixed message. Not changed: the
   failure is closed and says so.
3. `--phase` given the same phase twice measures it twice. Not changed; a usage note.
4. The record says the ground gate "holds the session's start and its skill loads"; 5 of 29 skill loads come
   after the first ground verdict. Not changed; W100.2 is told not to read it as "no later gate loads a skill".
5. Section 4 says "in bytes of JSON" of the first request; only the tool definitions are JSON, the system text and
   messages are counted as strings. Not changed; the figures are as the script prints them.
6. The gloss of "after record" as the handoff, the commit and the report holds for the commit in 6 of 6 sessions
   and for a handoff in 3 of 6. Not changed.
7. "Messages that the brief is not part of" is loose: the brief is among the messages, 25 bytes of them. Not
   changed; the point it makes, that the brief does not set the size, stands.
8. The script's dollars for probes 8 and 9 are about 0.0002 under Claude Code's own figure for each. Not changed;
   the cap is unaffected on either figure.
9. The body found 55 bytes short in the three four-body compactions is the 60,114-byte orchestrator body, which
   the record says was not looked into. Carried to W100.2 as a finding.

The verifier also listed statements it could not test: the `claude -p` probes' command-line flags, "not sent
until a reload" beyond the next request, the 90-day deletion of transcripts, that no brief changes a helper's
start (an inference from one-line briefs), that the record's cells were copied by script, and the cause of the
`--bare` failure, which the record itself marks unmeasured.

Docs impact: none

Remaining phases: unchanged

A note for W100.2, which does not change its scope: its check W100.2-C8 is written in the same form as
W100.1-C8 and will meet the same fact, that at verify the commit does not exist yet.
