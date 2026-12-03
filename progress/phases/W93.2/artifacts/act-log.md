# W93.2 - act log (implement)

Done by: claude
Done on: 2026-12-02
Produced:
- `record/W93/W93.2-judgement.md` - the verdict table (15 rows), the operator's two answers, and 57
  marked text blocks: title, detail, evidence and resolution for each of the 14 re-filed signals,
  and the resolution for S0137, each draft and resolution text followed by its own
  `Proposed lines:` list; then the enact steps.
- `progress/phases/W93.2/artifacts/enact-driver.ps1` - ASCII, CRLF (its pin), reads the marked blocks
  and runs one enact step per call, calling the wrapper in-process with hashtable splatting.

Nothing was filed, pushed or resolved: the signal store and both GitHub repos are untouched until
enact.

## Self-checks run before this gate

- Structure (`selfcheck.py` in the machine-local phase scratch): 57 blocks; every re-filed id has
  title, detail, evidence and resolution, S0137 resolution only; titles one line, 67 to 96
  characters; no triple backtick inside a block; 0 non-ASCII bytes and 0 CR bytes in the document;
  each evidence and resolution block followed by a `Proposed lines:` list.
- C1 instrument: `awk -F'|' '/^\| S/'` over the document prints 15 rows whose first cells are the 15
  ids, in order (the header cell reads `Old signal`, so it does not start with S).
- C4 (`c4_private.py`): 48 list entries checked, 0 hits; no user folder path; no machine name.
- C5 (`c5_runs.py`, eight-word runs of each old `detail` against that signal's whole section): first
  run 80 shared runs (quoted source lines and rule text the old details also quoted, a repair
  sentence close to an old one, a recorded instance); rewritten; final run 0 in all 15 sections.
- Driver, in a scratch state home (`USERPROFILE` pointed at a machine-local folder holding copies of
  `machine-code.txt`, `project-codes.json`, `private-names.txt`, `signals-target.txt` and an empty
  `signals/`): `-Step file -Id S0084` filed scratch S0001 (exit 0); `-Step preview -Id S0084 -NewId
  S0001` printed `FINDINGS: 0` and "preview MATCHES" (exit 0); with one word of the scratch record's
  detail changed, the same step printed "preview does not match the approved text: detail. STOP."
  (exit 3); `-Step resolve -Id S9999` was refused (exit 2). The scratch previews were moved out of
  the phase folder; the repo's tracked files and the real store were not touched (`git status
  --porcelain` unchanged apart from this phase's own folder and `record/`).
- A first driver draft splatted an array, which passes `-Kind` as a value rather than a parameter
  name; the sandbox run refused it (exit 1) and the driver was changed to hashtable splatting before
  the run above.

## Repair after verify round 1 (FAIL; iteration 2, trigger verify)

Applied to `record/W93/W93.2-judgement.md` only (the driver is unchanged):

- S0110: the grep does print one line, 74 (question 8, about drafted text); the row, evidence and
  resolution now say so, and the row writes the alternation in words rather than with escaped pipes.
- S0136: the loop is at lines 710-713 (row and evidence).
- S0134: 46947 is bytes; the detail and resolution say bytes, with 46757 characters (Python `len`)
  beside it in the detail, row and evidence.
- S0100: "no check compares" replaced by what the suites do test (rows HOOK-clean-silent,
  HOOK-unplaced-control, P26) and what none does; the quoted next: line no longer carries old ids.
- S0084: the unmeasured sentence about the earlier fix removed from the resolution.
- S0102: "for each check" narrowed to "for each check that proves an absence".
- S0076: evidence now names the orchestrator's "author's own context" sentence and why it is not
  about the verifier's context.

Self-checks re-run after the repair: 57 blocks, 0 non-ASCII, C1 awk 15 rows, C4 48 entries 0 hits,
C5 0 shared runs in all 15 sections.

## Repair after verify round 2 (FAIL; iteration 3, trigger verify)

Applied to `record/W93/W93.2-judgement.md` only (the driver is unchanged):

- S0102: "added in keel 0.76.0, commit ac343d1" was wrong - ac343d1 is this repository's root
  commit, and the frozen records repository's history shows the template line added at d3abb28 on
  2026-09-06, the day before the signal was filed. The row now says so and gives the verdict as
  live, re-filed; the detail drops "now"; the evidence drops the provenance; the resolution states
  the whole premise and names the one later addition (fixed check C3, added at 44e0c7b on
  2026-11-24, by form only). The operator's answers section records that question 2's S0102 part
  rested on that wrong reading.
- S0094: row and evidence no longer call the HEAD lines worked examples only; they sit inside other
  rules or their examples.
- S0119: detail and evidence now say the wrapper stores a prompt path and prints it as the brief line
  (line 6392), and name the prompts folder only at line 2448.

Self-checks re-run: 57 blocks, 0 non-ASCII, C1 15 ids in order, C4 48 entries 0 hits, C5 0 shared
runs in all 15 sections.
