# W100.1 - plan (revision 2, after plan review round 1)

Build the measuring script and its fixture, take the figures before for the six baseline sessions, read what
re-enters after their five compactions, and measure what a helper is started with. The checks are the spec's
nine (`plan/workstreams/W100_what-every-session-carries-cut-down.md`, section 5, phase W100.1), copied into
the prompt (`plan/prompts/W100.1-prompt.md`). Base commit: `a334d11`.

The script is already written as a prototype, because the investigation needed it to find out whether the
spec's targets could be met at all: `%USERPROFILE%\.keel\projects\keel\phases\W100.1\scratch\keel-session-measure.py`
(revised after the review; the implement gate copies it and states its size), with the fixture's generator
`make_fixture.py` and the fixture it wrote under `fx\` beside it. What they printed is in `investigation.md`,
sections 3 and 7.

## What changed since revision 1

A fresh plan reviewer read revision 1 and returned 6 findings, 2 of them in a measured fact. It also re-took
the figures of the plan and the investigation and found them to reproduce. Its dispatch closed clean: no path
outside its report and the scratch folder changed while it was out. It left two probes of its own in the
scratch folder, `review-probe.py` and `review-probe2.py`, which print numbers only.

| # | Finding | Answer in revision 2 |
|---|---|---|
| 1 | The replacement for W100.1-C8 used `git diff`, which does not list an untracked file, so a new file under `plugins/` would pass | The replacement also requires `git status --short -- plugins` to print nothing (the SUPERSEDED line below) |
| 2 | What a helper took in of skill text and state tool output was measured and then dropped, unsaid | The script prints it on a line of its own, `in_helpers_not_counted`, and its header says the six figures are of the main transcript. The record's section 1 gives the line for each session |
| 3 | Printing attachment type names copied from the transcript contradicts spec decision D9 (numbers and phase ids, never the text of a transcript) | The decision is kept: the script prints a type name only from a list held in its source and sums every other type under `other`; a phase id must be `W`, digits, a dot, digits and at most one letter. No string of a transcript reaches the output, so nothing is left for the operator to decide; it is shown at the human gate |
| 4 | The state tool and verdict matchers test whether a command names the thing, not whether it runs it; the gate table ignored `-Phase` | The ledger's figure keeps the earlier definition, so that it stays comparable with the epic's 402,070, and the script prints beside it the part whose result holds a line the tool itself prints. The table is split only at verdict calls of phases run whole, or naming no phase. `--after` prints how many transcripts held any verdict call. The header says the three patterns change with the tool |
| 5 | The dearest probe was estimated at 0.30 US dollars from warm starts; a cold one writes 47,557 to 53,243 tokens | Estimate corrected to 0.55; it is run last and only if the sum so far leaves room for it |
| 6 | Why one carried body is not whole in the next request was left open, and the record would have stated bytes as re-entered beside a line saying one was not found | The script prints the bytes of each body's longest start found in the next request, and the record's section 3 gives both figures. The reviewer measured the cause: the body comes back less its final 55 characters |

## Changes

| # | File | Change |
|---|---|---|
| 1 | `scripts/keel-session-measure.py` | New. The prototype, copied. Python, standard library only, ASCII, LF. |
| 2 | `scripts/keel-session-measure-fixture/session.jsonl` | New. The made-up transcript: 48 rows, one phase run whole under the placeholder id `W4.2`. |
| 3 | `scripts/keel-session-measure-fixture/session/subagents/agent-a1.jsonl` | New. The made-up helper's transcript: 6 rows. |
| 4 | `scripts/keel-session-measure-fixture/session/subagents/agent-a1.meta.json` | New. Names the call that started the helper. |
| 5 | `scripts/keel-session-measure-fixture/sizes.txt` | New. The sizes the fixture was built to, and the lines the script prints for them. |
| 6 | `.gitattributes` | Two lines added: `*.py text eol=lf` and `*.jsonl text eol=lf`, with a comment. Both types are unpinned today and `core.autocrlf` is on. |
| 7 | `record/W100/W100.1-before.md` | New. The record, in the four sections the spec names. |
| 8 | `plan/workstreams/W100_what-every-session-carries-cut-down.md` | Two dated `SUPERSEDED` lines, one beneath W100.1-C2 and one beneath W100.1-C8 (text below). Nothing else in section 5 changes. At the record gate, the delivery record is appended. |
| 9 | `progress/phases/W100.1/artifacts/` | This phase's gate artifacts, and `changes-keel.patch`. |
| 10 | `plan/prompts/W100.2-prompt.md`, `reference/INDEX.md` | At the record gate: the next phase's prompt, and the index rebuilt. |

Nothing under `plugins/` changes. No money moves beyond the probes below, capped at 1 US dollar by spec
decision D10. No account, form or person is involved.

## What the script does, where the spec leaves a choice

1. **Skill bodies loaded** counts every result of the Skill tool and the body the harness adds after it;
   **carried** counts the `skills` field of each `invoked_skills` row, names and paths included. Both as the
   earlier script counted them, which is why the 24 cells of the spec's section 1 are reproduced exactly.
2. **Text held for reload** (`reloadTexts`) is printed as its own figure and is in neither sum: the
   investigation found its end absent from the request that follows.
3. **Skill file reads** are results of the Read tool on a path matching a folder named `using-keel` or
   `keel-<name>` under `skills`, ending `.md`. A shell command that prints such a file is not seen; the script's
   header says so.
4. **State tool output** is the result of a shell command matching `keel-state\.(?:ps1|py)`, which `--state-tool`
   replaces. W110 may rename the tool; W100.5 then passes the new pattern. A command that only reads or searches
   the tool's file matches too, so the figure is a ceiling. It is kept because it is the definition the epic's
   402,070 was taken with; beside it the script prints the part whose result holds a line starting `KEEL:`.
5. **A response** is one message id and request id, as the dashboard's reader keys it; Claude Code's own
   zero-token notes are left out.
6. **The gate of a response** is the gate named by the next `record-verdict` call at or after it. Responses
   after the record gate's last verdict call are the row `after record`. A session with no verdict call (a
   helper's own transcript, a probe) prints one row, `no verdict`. Where the session ran a phase whole, only the
   verdict calls of such phases, and those naming no phase, split the table.
7. **A helper** is placed at the gate of the response whose call started it, by the `toolUseId` in its
   `.meta.json`; one with no such call is placed after the last response and counted in
   `placed_with_no_starting_call`. The six figures of item 1 to 4 are of the main transcript, which is what the
   session itself took in; what its helpers took in of the same four kinds is printed on one line,
   `in_helpers_not_counted`, and is in neither sum.
8. **Dollars** use the dashboard reader's rule for choosing a rate row. Each row is rounded to four places and
   the total is the sum of the rows as printed, so the rows always sum to the total the script prints.
9. **What a session or a helper started with** is the first request its transcript records: the bytes of its
   system text, its tool definitions and its messages, with the context tokens its first response reports.
10. **After each compaction** it prints the tokens before and after, the bytes of skill bodies attached again
    and how many of them are whole in the next request, the text held for reload, the file references and their
    path bytes, how many earlier Read results of 400 characters or more have their middle 300 characters in the
    next request and their bytes, the summary's bytes, and the bytes of every other attachment by its type name.
    Beside the bytes attached again it prints the bytes of each body's longest start that is in the next
    request, so a body that came back cut is seen. A request's sizes are whole only where it keeps no message
    from before (`messages_kept_from_before=0`), which holds for a first request and the first after a
    compaction, the only two the script reads.
11. **Averages** are printed when more than one session is measured: over the sessions with no compaction, over
    those that compacted, and over all, rounded half up.
12. **`--after <time>`** lists the whole-phase sessions that started after it, oldest first; **`--phase <id>`**
    finds the session that ran a phase whole. The source names no workstream, phase or report: the phase id in
    the fixture is the placeholder the product's examples use.
13. **What it prints** is numbers, times, phase ids of the form `W`, digits, a dot, digits and at most one
    letter, the name of the file it was given, and words held in its own source: the gate names and a list of
    25 attachment type names. An attachment of any other type is summed under `other` (spec decision D9).

## Steps, in order

1. Copy the prototype and the fixture into `scripts/` (changes 1 to 5), add the two pins (6), and `git add -N`
   the new files so that git lists them.
2. Repair line endings if a byte count shows any are owed, then run the script over the fixture and compare
   its output with `sizes.txt` line by line.
3. Run the script with `--phase` for each of the six baseline phases; keep the output in the scratch folder.
4. Run the helper probes (below), probes 2 to 10 first and probe 1 last, pricing each from its transcript with
   the script before the next; stop before the sum reaches 1 dollar.
5. Write the record (7) from the script's output, each cell copied from it by a scratch script and not typed.
6. Append the two `SUPERSEDED` lines to the spec (8).
7. Run `scripts/check-suite-docs.ps1` on the tree and take `changes-keel.patch`.

## The helper probes

Each is given the one-line brief "Reply with the word done." and nothing else. For each the record gives the
way, the transcript's path, and the script's `first request` line for it.

| # | Way | Model |
|---|---|---|
| 1 | Agent tool, type `general-purpose`, no model named: the way the skills start a helper today | this session's |
| 2 | Agent tool, type `general-purpose` | smallest |
| 3 | Agent tool, type `Explore` | smallest |
| 4 | Agent tool, type `Plan` | smallest |
| 5 | Agent tool, type `claude` | smallest |
| 6 | Agent tool, type `plugin-dev:plugin-validator` (four tools declared) | smallest |
| 7 | Agent tool, type `plugin-dev:skill-reviewer` (three tools declared) | smallest |
| 8 | `claude -p` in an empty scratch folder, as it comes | smallest |
| 9 | `claude -p` with `--tools Read Grep Glob --strict-mcp-config` | smallest |
| 10 | `claude -p --bare` | smallest |

Estimated before running: probe 1 about 0.55 US dollars (a cold start writes 47,557 to 53,243 tokens to the
cache, by the reviewer's count over the baseline helpers, at 10 dollars a million), each of the others under
0.02. Probe 1 is run last, once, and only if the sum of the others leaves 0.60 under the cap. Unmeasured: the estimate; the script's dollar line for each probe is
the measurement. If a probe cannot be started (a type that refuses the model, `--bare` with no credential), the
record says so and gives no figure for it. Each `claude -p` probe is run with `--max-budget-usd 0.10`.

Not tried, and named in the record as not tried: a fork, which carries the whole conversation; an agent
definition passed with `--agents`.

## The record's four sections

1. **The figures.** One row a session: skill bodies loaded, carried, skill file reads, state tool output, skill
   text, ledger total, compactions, skill loads, carries; then the script's three average lines. The two
   averages D1 judges against are the skill text of the sessions with no compaction and of those that
   compacted.
2. **Cost per gate.** For each session its nine rows as the script prints them, and its total beside the
   dashboard's `total.cost`. With two notes: what the split does where verdicts were recorded together, and
   that a repair after a failed verify counts in verify.
3. **After a compaction.** One row for each of the five compactions, from the script's compaction lines: the
   bytes of skill bodies attached again and the bytes of them found in the next request, the text held for
   reload, the file references, the earlier file reads re-entered. Then what follows for the layout: one skill
   body comes back cut to 60,114 bytes of 97,154, and no file read comes back.
4. **What a helper is started with.** The 23 baseline helpers by type, then the probes, one row each.

Every figure in sections 1 to 3 is a cell of the script's output over the six transcripts. The record names
the command that produced them and says which run they are from.

## How each check is decided at verify

- **W100.1-C1** - `python scripts/keel-session-measure.py scripts/keel-session-measure-fixture/session.jsonl |
  grep -o KEEL-MARKER-7Q | wc -l` prints 0; the same count over `session.jsonl` prints 3. Run in scratch
  today: 3 and 0 (`investigation.md`, section 7).
- **W100.1-C2** - The same run prints `skill_text=2100` and `ledger_total=2000`; `sizes.txt` gives the five
  parts as 1000, 700, 300, 400 and 900. Counting every read gives 3000, counting none 1700.
- **W100.1-C3** - `--phase` for each of the six: loaded, carried, state tool and compactions against section 1
  of the spec; W104.5's 61, 109 and 363,680.
- **W100.1-C4** - The fixture's nine rows against `sizes.txt` (3, 1, 2, 2, 3, 1, 1, 1, 2); for each baseline
  session the rows' sum against `main_responses`, and the total against `total.cost` in that session's
  dashboard record, within 1%.
- **W100.1-C5** - Each cell of the record's sections 1 and 2 against the verifier's own run.
- **W100.1-C6** - Each row of section 3 against the verifier's own run; the three sessions' sums of skill
  bodies re-entered against 211,230, 243,584 and 121,785.
- **W100.1-C7** - The script over each transcript section 4 names; the probes' dollars summed.
- **W100.1-C8** - By its replacement below.
- **W100.1-C9** - `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/check-suite-docs.ps1` exits 0
  with the new files listed by git (`git add -N`).

## The two SUPERSEDED lines

Beneath W100.1-C2 in the spec:

> SUPERSEDED in part, 2026-12-27, at W100.1's plan gate (measured; no decision behind it): "one state tool
> output". A fixture that runs a phase whole holds a verdict call for each gate, and each is a state tool
> call, so the fixture holds twelve results of commands naming the state tool: one status result of 160
> bytes, ten verdict results of 11 and one of 30 from a command that only searches the tool's file, 300 in
> all, which `sizes.txt` gives as the third part. The sums the check asks for are unchanged.

Beneath W100.1-C8 in the spec:

> SUPERSEDED in part, 2026-12-27, at W100.1's plan gate (measured; no decision behind it): the phase's
> commit is made at its enact step, after verify, so at verify `git diff --name-only <base commit> HEAD`
> compares a commit with itself and prints nothing for any path; run that day with nothing changed, it
> printed nothing for `plugins` and for `scripts record` alike. That form is `post-enact` and is answered in
> the delivery record. Its working replacement at verify, after `git add -N` of the new files:
> `git status --short -- plugins` prints nothing and `git diff --name-only a334d11 -- plugins` prints nothing
> (the first sees an untracked file, which the second does not), and the second command over
> `scripts record .gitattributes` lists the script, the four fixture files, the record and `.gitattributes`.

## Risks

- **Private text.** The script reads transcripts. C1 guards its output; the record holds figures, phase ids
  and paths written from `%USERPROFILE%`, and names a transcript by its session and helper ids only. The folder
  Claude Code keeps this project's transcripts in is named after a user folder, so the record writes it as
  `<the project's transcripts folder>` and says how the script finds it.
- **The probes spend money**, up to the cap the spec already holds. Probe 1 is the dearest and is run once.
- **A `claude -p` probe starts a new Claude Code session on this account.** It runs in an empty scratch folder
  with a budget flag, takes one line of input and is given no permission to write.
