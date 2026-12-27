# W100.1 investigation

Taken 2026-12-27, at commit `a334d11`. The probes and the prototype named here are in
`%USERPROFILE%\.keel\projects\keel\phases\W100.1\scratch\`, on this machine only. Every probe prints keys,
record type names, sizes and true or false; none prints a line of a transcript.

## 1. What a transcript records

`probe1.py` and `probe2.py`, over four of the six baseline transcripts:

- A transcript holds more than messages. Beside `user`, `assistant`, `attachment` and `system` rows it holds
  `api-request-shape` (the system text and the tool definitions of a request), `api-request-blob` (one message
  of a request, by hash) and `api-request` (one request: the shape's hash and the hashes of the messages it
  sent, under `tail`). So the bytes of a request can be taken from the transcript, and need not be estimated
  from the rows before a response.
- A helper's transcript is `<session>/subagents/agent-<id>.jsonl`, and beside it `agent-<id>.meta.json` holds
  `toolUseId`, the id of the call in the main transcript that started it. A helper can therefore be placed at
  the gate of the response that started it.
- A compaction is a `system` row with subtype `compact_boundary`; its `compactMetadata` holds `preTokens` and
  `postTokens`. The rows after it, up to the next response, are attachments: five `compact_file_reference`
  rows, each marked `pathOnly`; two `invoked_skills` rows, the first with `skills` (name, path and content of
  each skill body) and the second with empty `skills` and one entry under `reloadTexts`; and the listings and
  instructions a session is given at its start (`instructions`, `skill_listing`, `deferred_tools_delta`,
  `mcp_instructions_delta`, `agent_listing_delta` and smaller ones).

## 2. What re-enters after a compaction

`probe3.py` and `probe4.py`, over the five compactions of W104.3, W104.5 and W105.1. Each test asks whether a
text is inside the messages of the first request after the boundary.

- Each skill body under `skills` is found there: 3 of 3 in both compactions of W104.3. In W104.5 and W105.1
  the bodies of 16,090 (or 16,097), 39,093 and 6,235 (or 6,221) bytes are found whole and the one of 60,114
  is not found whole, though its first 2,000 characters are. Why that one differs in those two sessions was
  not established.
- The body of 60,114 bytes belongs to a skill whose body loads as 97,154 bytes. The entry under `reloadTexts`
  is 97,154 (or 97,168) bytes; its first 2,000 characters are in the request and its last 2,000 are not, in
  all five. So after a compaction that skill's body comes back cut to 60,114 bytes, and the text past the
  cut does not come back unless the skill is loaded again.
- No earlier file read comes back. Of the Read results of 400 characters or more before each boundary (10,
  20, 7, 14 and 5 by `probe4.py`'s count), none has its middle 300 characters in the request. The five
  `compact_file_reference` rows carry a path of 41 to 100 bytes each and no content.

Positive control: the same containment test, in the same run, printed `True` for the largest string of each
of `instructions`, `skill_listing`, `deferred_tools_delta`, `mcp_instructions_delta` and `agent_listing_delta`,
and for every file reference's path, so a test that could find nothing would have printed `False` there. What
a broken test prints was seen once: on the fixture's first build every made-up text was padded with one
letter, and the test reported both earlier reads as re-entered; each text now has its own filler.

## 3. The prototype reproduces the committed figures

`keel-session-measure.py` in the scratch folder, run with `--phase` for each of the six and the repository's
prices file, exited 0 and printed:

| Phase | loaded | carried | state tool | compactions | skill file reads | main responses | responses | peak | dollars |
|---|---|---|---|---|---|---|---|---|---|
| W96.0 | 141,517 | 0 | 33,947 | 0 | 86,723 | 107 | 250 | 351,526 | 16.8756 |
| W98.1 | 141,427 | 0 | 43,215 | 0 | 0 | 164 | 473 | 452,137 | 35.2927 |
| W104.3 | 240,102 | 211,230 | 82,979 | 2 | 11,101 | 254 | 401 | 366,961 | 38.3177 |
| W108.1 | 179,947 | 0 | 132,186 | 0 | 0 | 45 | 69 | 358,179 | 10.8803 |
| W104.5 | 353,798 | 243,584 | 105,006 | 2 | 0 | 61 | 109 | 363,680 | 19.6242 |
| W105.1 | 256,249 | 121,785 | 125,451 | 1 | 0 | 49 | 87 | 357,743 | 18.7036 |

- The loaded, carried, state tool and compaction columns equal section 1 of the spec in all 24 cells. The
  W104.5 row holds the 61, 109 and 363,680 that W100.1-C3 names.
- The dashboard's record for each session (`total.cost` in
  `%USERPROFILE%\.keel\dashboard\sessions\keel\<session>.json`) reads 16.8756912, 35.2927196, 38.3176554,
  10.8802884, 19.6242056 and 18.7036067, with no unpriced response and no file gone. Each differs from the
  prototype's total by less than one hundredth of a cent, so all six can be compared at W100.1-C4.
- Every helper was placed by its starting call: `placed_with_no_starting_call=0` on all six.
- The prototype's average of the ledger total over all six prints 402,071; the spec gives 402,070. The sum is
  2,412,423, a sixth of which is 402,070.5: the script rounds half up and the spec cut the half off. The two
  averages D1 judges against are of skill text by kind of session, and neither is that figure.
- Two sessions read the skills' own files: W96.0 took in 86,723 bytes in 6 reads and W104.3 11,101 in 1. D1
  counts them, so the two averages it judges against are larger than the averages of skill bodies alone
  (154,297 and 475,583): the prototype prints 183,205 for the sessions with no compaction and 479,283 for
  those that compacted.

Positive control: the instrument that could have dropped rows is the parser. `ctx_measure.py` and the
dashboard's reader, two other instruments (one Python by another hand, one PowerShell), give 61 main and 109
responses for W104.5 and the six dollar totals above; a parser that dropped lines prints fewer than 61, and one
that counted a response once for each row it is written as prints more (the fixture holds 17 response rows
for 16 responses, and the prototype prints 16).

## 4. How the cost splits at the gates

The rule the spec gives is taken as: a response belongs to the gate named by the next `record-verdict` call
at or after it. Two things follow in the baseline and are reported, not corrected:

- Where a session recorded two verdicts from one response, or one straight after the other, the later gate
  owns no response or one. W108.1 shows 0 responses for investigate, implement and enact; W104.5 shows 0 for
  record.
- A verify verdict that failed is followed by repair and another verify verdict; the repair is counted in
  verify. W98.1 holds six verify verdict calls.

The nine rows sum to the main responses in all six (107, 164, 254, 45, 61, 49).

## 5. What a helper is started with, from the baseline

The prototype reads the first request of each helper transcript. For the 23 helpers of the six sessions:

- 21 were started as the skills start one today (the Agent tool, type `general-purpose`, no model named).
  Their first request holds 128,367 to 142,611 bytes: 3,212 of system text, 20 tool definitions of 49,013 to
  52,967 bytes, and 72,644 to 90,386 of messages, which is the brief plus what Claude Code adds to it. Their
  first response reports 47,559 to 53,245 tokens of context.
- 2, in W105.1, were of a type that is given 3 tools: 13,181 and 13,471 bytes, 4,671 and 4,684 tokens.
- A main session's first request is 176,317 to 197,111 bytes and 63,556 to 70,950 tokens.

So a helper's type changes what it starts with by a factor of ten, and the brief is a small part of it. Which
ways of starting one exist, and what each is given, is taken at the implement gate with a one-line brief
(section 6).

## 6. The ways of starting a helper that the phase will try

From the Agent tool's own listing in this session and `claude --help`:

1. The Agent tool, type `general-purpose`, no model named: the way the skills start one today.
2. The same with a smaller model named, to see whether the model changes the bytes.
3. The Agent tool with each other built-in type the session lists: `Explore`, `Plan`, `claude`.
4. The Agent tool with a plugin's agent type that declares a short tool list, as a stand-in for an agent
   definition keel could ship: `plugin-dev:plugin-validator` (Read, Grep, Glob, Bash) and
   `plugin-dev:skill-reviewer` (Read, Grep, Glob).
5. A separate `claude -p` process in an empty scratch folder: as it comes; with `--tools` naming three tools
   and `--strict-mcp-config`; and with `--bare`.

Not tried, and said so in the record: a fork, which inherits the whole conversation and could cost more than
the cap on one cache miss; a custom agent passed with `--agents`, which needs a session of its own to start
it and is what 4 stands in for.

Every probe names the smallest model, whose list price is 0.125 US dollars a million tokens written to the
cache under 100,000 tokens of prompt, so a start of 50,000 tokens costs under one cent; way 1 inherits this
session's model and is run once (about 30,000 tokens written at 10 dollars a million, 0.30). The script prices
each probe from its own transcript, and the phase stops probing before the sum reaches 1 dollar (D10).

## 7. The two controls the planning phase's verifier noted

- **W100.1-C1.** Run on the fixture built in scratch: `grep -o KEEL-MARKER-7Q session.jsonl | wc -l` printed
  3, the same count over the helper's transcript printed 0, and the same count over the prototype's output
  printed 0. A script that echoed a message, a command or a result would print 1 or more.
- **W100.1-C8.** As written it cannot tell at the verify gate: the phase's files are committed at the enact
  step, after verify, so `git diff --name-only <base commit> HEAD` compares a commit with itself and prints
  nothing for `plugins` and for `scripts record` alike. Run today, with nothing changed, both print nothing.
  The plan gives a replacement the verifier can run on the working tree and marks the declaration in the spec
  with a dated line; the original command is run after the commit and answered in the delivery record.

Positive control: section 3's control for the parser, section 2's for the containment test, and for the
gate split the fixture, whose responses before each verdict are fixed numbers (3, 1, 2, 2, 3, 1, 1, 1 and 2
after the record gate) that the prototype printed row for row; a split that dropped the responses after the
last verdict prints 14 where the fixture holds 16.

## Not established

- Why one carried skill body is not found whole in the next request in W104.5 and W105.1.
- Whether the request records (`api-request` and its two companions) are written by every version of Claude
  Code. All six baseline sessions and their 23 helpers hold them. Where a transcript holds none the script
  prints `not recorded` and the first response's context tokens alone.
- What a typed command that loads a skill with no Skill tool call writes; the script does not count it and
  says so in its header.
