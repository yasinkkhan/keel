# W93.2 - investigation

Taken 2026-12-02 at bf42249. Every measurement cited here is listed, with what it printed, in
`grounding.md` beside this file. This file turns those readings into one verdict per signal, under
spec D7: fixed is PROMOTED (`-Addresses defect`), unwanted is REJECTED, not reproducible is
UNREPRODUCIBLE, live is re-filed; a signal only partly fixed, or fixed in one instance, is live.

## Verdicts proposed

| Signal | Filed premise, in short | Re-measured at bf42249 | Verdict proposed |
|---|---|---|---|
| S0076 | a control the author ran and passed can fail in the verifier's context (face B; face A shipped in 0.47.0) | no rule about the answerer's context: `answerer` 0 in all 23 plugin `.md` files | live: re-file face B |
| S0084 | the gate suite's IDENTICAL line prints for two empty failure sets (instance B; instance A fixed in W47.1) | `test-plugins-gate.ps1` 860-861 unchanged | live: re-file instance B - but see question 1 |
| S0094 | nothing says a control naming a git reference names an immutable one | `immutable`, `commit sha`, `moving reference` 0 | live: re-file |
| S0097 | nothing says a content check's population excludes the artifact it checks | `contains the artifact`, `excludes the artifact`, `artifact under test`, `population it searches` 0 | live: re-file |
| S0100 | the session-start hook's hard-coded filter and the wrapper's status wording drift with no check | filter still hard-coded at line 50; no shared token list; no check compares them; today it forwards `next:` only because a scope says `open signals` | live: re-file |
| S0102 | nothing compares a control's stated output with what its instrument can print | SPEC_TEMPLATE now asks the planner to run a control and write what it printed (0.76.0), and the plan phase's fixed check C3 checks that form; nothing re-takes it | live, partly fixed (D7): re-file the remainder |
| S0109 | a control whose discriminating half is transient repository state stops discriminating once the pipeline commits | `transient` 0; no rule | live: re-file |
| S0110 | the plan review brief asks no question reading the check set against the row's demands | eight questions, none does; `demand`, `check set`, `requirement`, `uncovered`, `mapping`, `enumerat` absent from the brief | live: re-file |
| S0119 | a phase prompt's prose outside "What is already true" is read by nothing mechanical | no script reads a prompt's content; the wrapper names a prompt path only to exempt it from the verify binding | live: re-file |
| S0130 | stored timestamps carry no zone or offset | shared `progress/` files now carry the offset (`Add-SpOffset`); `function Now` is unchanged, used 53 times, and the signal store's newest record has no offset | live, partly fixed (D7): re-file the remainder |
| S0134 | a shell read of the charter arms the gate though the harness shows only part of it | charter 46947 characters; exact shell reads still arm; this harness truncates shell output above 30000 | live: re-file |
| S0135 | a refused Read of the charter arms the gate | marker written at `PreToolUse`, before the permission decision; `CLAUDE.md` documents it as a working limit | live: re-file |
| S0136 | Group 9 row `cwd-relative` has no `-RunFrom`, so it cannot fail | unchanged at line 707 | live: re-file |
| S0137 | a wrapper comment says the session-start hook is registered once; it is registered in two repos | comment unchanged and past-tense ("When measured"); the second registration is in the frozen records folder, where nothing runs | REJECTED proposed - see question 1 |
| S0138 | two concurrent gate-suite runs share one marker file | `$SuiteSession` still fixed at line 80 | live: re-file |

Count: 15 rows. Proposed: 14 re-filed (S0076, S0084, S0094, S0097, S0100, S0102, S0109, S0110,
S0119, S0130, S0134, S0135, S0136, S0138) and 1 REJECTED (S0137). Question 1 can move S0084 or
S0137; the split is recorded below once the operator answers.

## Where a verdict meets a recorded decision

- **S0084's own record carries a sunset**, written at W52.2 (2026-09-07, proposed by that session):
  "if instance B is still live at the close of the next workstream that changes
  plugins/keel-workflow, this signal is REJECTED then, on this reasoning, with no fresh argument
  required." Instance B is live and many keel-workflow workstreams have closed since. Three later
  judgements (W57.1, W60.1, W72.1) re-judged it DEPRIORITISED rather than applying the sunset, and
  W72.1 grouped its one-line guard with S0136 and S0138 for one repair. Re-filing departs from the
  sunset; REJECTED departs from the three later judgements. Put to the operator.
- **S0137 REJECTED departs from the filed premise** (which asks for the comment to be corrected).
  C3 requires the operator's answer, timed before the implement gate. Put to the operator.

## Advisors

None dispatched: every reading above is a direct file read or count in this repo or the signal
store, taken by this session and listed in `grounding.md`.

Positive control: each absence above was taken with an instrument shown to find a known-present
term in the same files - `positive control` 36 hits in 14 of the 23 plugin `.md` files under the
flattened search, 4 in each of the three skills under `grep -o -i`; `Say` 290 in the wrapper beside
`brieftoken` 0; `keel-plugins-gate` 5 in `check-suite-docs.ps1` beside `keel-session-start` 0;
`verify-report` in 6 scripts beside 0 scripts reading a prompt; `questions` on line 42 of the plan
review brief beside no line matching the demand pattern. Broken-instrument output: a search that
failed to open its files prints 0 for the control too, which none of these did.

## Operator answers

- **Question 1** (S0084 and S0137: re-file or decline), put at this gate with four options, A
  recommended: re-file S0084, decline S0137. Answer, given 2026-12-02 at 19:06 (-05:00; the hook
  stamped the message `[19:06 SAPST]`, read back as 2026-12-02T19:06:47-0500 by `date` on receipt):
  "proceed with recommendation". So S0084 is re-filed, its sunset set aside, and S0137 is REJECTED.

- **Question 2** (S0102, S0130, S0136: premises partly refuted - re-file narrowed), put after the plan
  gate, before any draft was written, with three options, A recommended: re-file all three stating
  only what still stands. Answer, given 2026-12-02 at 19:30 (-05:00; hook stamp `[19:30 SAPST]`, read
  back as 2026-12-02T19:30:27-0500 by `date` on receipt): "proceed with recommendation". The S0136
  narrowing rests on reading `scripts/test-plugins-gate.ps1` (the gate runs in the suite's own folder
  unless `-RunFrom` is given, line 183; `RootPath` is the root of the gate under test, lines 263-277;
  `check-suite-docs.ps1` runs the suite from its own folder, line 1334), not on a run against a
  weakened gate.

Split, final: 14 re-filed (S0076, S0084, S0094, S0097, S0100, S0102, S0109, S0110, S0119, S0130,
S0134, S0135, S0136, S0138) and 1 REJECTED (S0137); none PROMOTED or UNREPRODUCIBLE.
