# W93.2 - plan

Phase W93.2: the first 15 open signals re-checked and moved. Actor agent; no declared repo, so the
implement gate's artifact is `act-log.md`. Grounded at bf42249 (`grounding.md`); verdicts and the
operator's answer on S0084 and S0137 in `investigation.md`.

## Verdicts this plan carries out

14 re-filed: S0076, S0084, S0094, S0097, S0100, S0102, S0109, S0110, S0119, S0130, S0134, S0135,
S0136, S0138. 1 REJECTED: S0137 (operator, 2026-12-02 19:06 -05:00, "proceed with recommendation").
None PROMOTED or UNREPRODUCIBLE.

## Changes

1. **New file `record/W93/W93.2-judgement.md`** (the record folder does not exist yet; this creates
   `record/` and `record/W93/`). Its sections, in order:
   - a header naming the commit its measurements were taken at, bf42249, and how to re-take them;
   - **the verdict table**: columns `Signal | What was run or read, and what it printed | Verdict`;
     exactly 15 rows, each beginning `| S<nnnn> |`, ids in numeric order; no other table in the
     document has a row starting `| S` (C1's `awk -F'|'` instrument);
   - **the operator's answer** on S0084 and S0137, quoted with its date and time (C3);
   - **one section per signal**, `### S<nnnn>`, holding for a re-filed signal: the draft's kind, title
     (one line, at most 100 characters, the wrapper's `-Title` limit), detail and evidence, then its
     `Proposed lines:` list; then the resolution text for the old record, then its own
     `Proposed lines:` list; for S0137 only the resolution text and its list (C6 pairs each list with
     the text above it). **Each text sits in its own fenced block preceded by a marker line**
     `<!-- text S<nnnn> title|detail|evidence|resolution -->`, so the document is the single source of
     every text: the enact driver reads the texts from these blocks and from nowhere else;
   - **the exact commands** for enact, in D8's order (below), naming the driver and each block it reads.
2. **New file `progress/phases/W93.2/artifacts/enact-driver.ps1`** (ASCII, PowerShell 5.1): reads the
   marked blocks from the judgement document, refuses unless all 15 ids carry their expected blocks,
   and runs one step at a time by argument (`-Step naming|file|preview|push|resolve -Id <old id>`),
   calling the wrapper in-process (`& $wrapper signal -Detail $text ...`), so a text holding `$`, `'`
   or `"` reaches the wrapper intact with no shell quoting. Each step prints the wrapper's output and
   its exit code; nothing runs a second step on its own. Written at implement, shown at the human gate,
   run only at enact.
3. **Signal store and GitHub at enact** (not at implement): 14 new signals filed in project `keel`
   with `-Phase W93.2`, each pushed to `yasinkkhan/keel`; 14 old records resolved REFILED and 1
   REJECTED, each with `-CloseIssue` on `yasinkkhan/keel-records`; the naming answer applied, if it
   allows the name (`~/.keel/project-codes.json`).
4. **Phase artifacts** under `progress/phases/W93.2/artifacts/`: `act-log.md` (implement),
   `verify-report.md` (verifier), `enact-record.md` carrying the operator's naming answer quoted with
   its time, the approved texts (by reference to the judgement document at the commit approved, plus
   a hash of each text), each act's output, and the 14 saved push previews `push-preview-<new id>.txt`
   beside it, `delivery-record.md`.
5. **At record:** `plan/prompts/W93.3-prompt.md` written and registered; W93.2's delivery record
   appended to the spec's section 5; `reference/INDEX.md` rebuilt; local commit(s), reported.

## How the drafts are written

- **New words** (C5): each detail and evidence is written fresh from this phase's own measurement at
  bf42249, never copied from the old record; C5's eight-word-run script is run by this session on
  every draft before the implement gate, and again by the verifier.
- **What a draft says:** the defect as it stands at bf42249 only - no history of the old
  record, no earlier workstream or phase ids, no other project's name, no path outside this repo
  except `~/.keel/...` written with the tilde. Evidence names files by repo-relative path and line,
  the command run and what it printed, at bf42249. Kind is the old record's kind.
- **Names no person, credits nothing to anyone** (C6, orchestrator "Text that leaves the project");
  a recommended shape is phrased as a possible shape and listed under `Proposed lines:`.
- **ASCII only, and no triple backtick** in any text: the issue body wraps evidence in a fenced
  block, and the judgement document fences each text. Quoting characters (`$`, `'`, `"`) are allowed,
  so evidence can quote the source lines it measured exactly; the driver passes texts in-process, so
  no shell quoting touches them. The implement-gate self-check counts non-ASCII bytes and triple
  backticks in every text and requires 0, and checks each title is one line of at most 100 characters.
- **Private names** (C4): this session runs the private-names script over the document before the
  implement gate; the verifier runs it again.
- **Resolution texts:** REFILED: one line naming why it is re-filed (still live at bf42249, in short)
  and that the new report carries it on; the wrapper adds `Resolved as REFILED into S<nnnn> (<link>):`
  before it. REJECTED (S0137): the reason, in plain words.

## The human gate

Shown in one place: the judgement document (every text in full, with its `Proposed lines:` list),
the driver and the exact sequence of driver steps, the verify report, the question ledger. **Two
questions are put there, one at a time:** first the spec section 7 question - whether published
reports may name the project `keel` instead of its code `proj-b2d2d609` (`signals-name -Project keel
-Allow`), the code kept unless the operator allows the name; then approval of the texts and acts. A
draft the operator turns down, or asks to change, is not filed: the human loop takes an iteration
(`new-iteration -Trigger human`), the draft is rewritten or the verdict changed, a verify round runs
on the changed document, and it is put again. No old record is left without an approved verdict when
enact starts. The naming answer is quoted with its time in `enact-record.md` (C9).

## The enact order (D8), as the document's command list will state it

Each step is one driver call, run by this session in this order, its output and exit code appended to
`enact-record.md` before the next runs.

1. The naming answer: if the name is allowed, `keel-state.ps1 signals-name -Project keel -Allow`;
   otherwise nothing is run. Before any `signal` is filed (C9).
2. For each re-filed signal, in the table's order:
   a. **file**: `signal -Kind <kind> -Phase W93.2 -Title <title> -Detail <detail> -Evidence <evidence>`,
      the three texts read from the document's blocks (filed in this project, resolved from the
      working directory); read the new id it prints.
   b. **preview**: `signals-push -Id <new id> -Repo yasinkkhan/keel`, output saved to
      `push-preview-<new id>.txt`; the driver compares the previewed title, detail and evidence with
      the document's blocks, whitespace-normalised. **Passing form:** the three match and the preview
      prints `FINDINGS: 0`. **Stopping form:** any mismatch, or a line `FINDINGS: <n> - HELD ...`
      with n above 0.
   c. **push**: `signals-push -Id <new id> -Repo yasinkkhan/keel -Apply`; read the issue number.
   d. **resolve**: `resolve-signal -Id <old id> -As REFILED -Into <new id> -Detail <resolution> -CloseIssue`
      (no `-Repo`: the old record's stored link names `yasinkkhan/keel-records`).
3. `resolve-signal -Id S0137 -As REJECTED -Detail <resolution> -CloseIssue`.
4. Never `signals-push` without `-Id` (D4); nothing new is pushed to `yasinkkhan/keel-records` (D5);
   `signals-target` is not touched (it stays `yasinkkhan/keel-records` until W93.3).

**On a stop at 2b, or any step exiting non-zero:** nothing further runs. The enact record states the
step, the new signal's id if one was filed, and its old record (still OPEN). The operator is shown
the filed record and the preview and asked what happens to them; the options put are: repair the
cause and push it (when the stored text equals the approved text and only the push was held), or end
the new record with `resolve-signal -Id <new id> -As REJECTED -Detail <reason>` (no `-CloseIssue`:
it holds no issue) and file again from the approved text. Until then C8's clauses "each of the 15 old
records is no longer OPEN" and "every signal filed in W93.2 holds an issue" stay unmet, and the
delivery record says so; an unpushed new signal is never left in place across the W93.3 destination
switch, since W93.3's own C10 requires every W93.2 signal to hold an issue.

The new ids are not known until each `signal` runs, so the approved sequence writes them as
`<new id for S0076>` and so on; the enact record names each as filed.

## Checks (copied from spec section 5, phase W93.2)

- **W93.2-C1** - verdict table: one row per id of the 15 by first cell, no other id in a first cell,
  each naming a command or file and what it printed, and one of the four verdicts; instruments
  `awk -F'|'` over rows starting `| S`, compared with the list and with the store's records in that
  range. Positive control as the spec states.
- **W93.2-C2** - each row's measurement re-takes at bf42249 as the row says.
- **W93.2-C3** - each row departing from its premise (S0137; and S0084, whose verdict departs from its
  record's sunset) quotes the operator's answer with date and time, earlier than the implement gate
  entry's `at`.
- **W93.2-C4** - private-names script: no list entry, user folder path or machine name in the document;
  control on a scratch file with one entry.
- **W93.2-C5** - no eight-word run of an old detail in its draft; control on a scratch draft copying
  one old sentence.
- **W93.2-C6** - each draft and resolution text has its own `Proposed lines:` list; no unsourced line
  omitted; no person named or credited.
- **W93.2-C7** - post-enact: published title, body and closing comments hold the approved text.
- **W93.2-C8** - post-enact: the 15 old records terminal with their verdicts and issues CLOSED; each
  REFILED one names an OPEN new signal, project `keel`, with an issue on `yasinkkhan/keel`; every
  signal filed in W93.2 holds an issue; `signals-target` still prints `yasinkkhan/keel-records`.
- **W93.2-C9** - post-enact: the naming answer quoted and applied; `allowedAt` before every new
  signal's `created` if allowed.

## Risks

- Public text (high): C4, C5, C6 and the push findings check bound it; every text is approved at the
  human gate before anything is filed.
- A push that succeeds and a resolve that fails leaves a new issue whose old record is still OPEN; the
  retry is the same `resolve-signal` with the same `-Into` (W93.1 retry rule). The enact record
  states where it stopped.
- S0084, S0136 and S0138 concern one test file; each is re-filed separately, keeping the one-to-one
  link between old and new records.

## Plan review round 1 - findings and what changed

One fresh reviewer, 5 findings (iteration 1, trigger plan). Every finding accepted:

1. *No rule for a stop at the preview, or a draft turned down; C8 clause dropped* - added "The human
   gate" (a turned-down draft takes a human iteration and is never filed) and "On a stop at 2b";
   C8's copy restored with "every signal filed in W93.2 holds an issue".
2. *"checked for FINDINGS" matches every preview* - re-taken: `Write-OutboundFindings` prints
   `FINDINGS: 0` or `FINDINGS: <n> - <state>`; step 2b now names the passing and stopping forms.
3. *The no-quote rule contradicts quoting printed source* - the character rule is dropped; texts pass
   in-process through `enact-driver.ps1`, reading the document's marked blocks, so `$`, `'` and `"`
   need no escaping; ASCII-only and no triple backtick remain.
4. *Naming question not placed nor recorded* - "The human gate" puts it first; `enact-record.md`
   quotes the answer with its time.
5. *S0136 line 706 is 707* - re-taken (`grep -n cwd-relative` on the tree and on `git show bf42249:`
   both print 707); grounding and investigation corrected; friction noted.
