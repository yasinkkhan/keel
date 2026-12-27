# Verify report - W109.1

This is verify round 2 of W109.1 and it replaces round 1's report, which stood in this file. It was
written by a fresh verifier that did not read round 1's report or reasoning. Every figure below was
taken by this verifier on 2026-12-27, from the working tree as it stood before the registration
step: the three new workstreams are not in the state yet, and the plan says so.

Positive control: `grep -ro -E 'keel-state\.ps1' plugins/*/skills --include=*.md | wc -l` printed `129`, and the same command with the pattern `keel-nosuch\.ps1` printed `0` (a broken instrument prints 0 for both). Three more controls, one per absence claim made below. (1) `tree` does print the node ids it holds: it printed a `W109 [workstream, planning]` line and a `W100 [workstream]` line, so the missing W110, W111 and W112 lines are absent from the state and not from the instrument. (2) The search for `$Parent` inside the `revise-workstream` arm of the state tool (its lines 7941 to 8037, `grep -o -E '\$Parent' | wc -l`) printed `0`; the same search for `$Title` over the same lines printed `4`, and for `$Parent` over the `add-workstream` arm (lines 7816 to 7940) printed `4`. (3) The search of the five changed documents for a path from a drive letter and a user folder (`grep -n -o -iE '[a-z]:[\\/]users|/c/users'`) printed `0`; the pattern `[a-z]:[\\/]users` over `scripts/*.ps1` printed `5`.

| Check | Result | run-by: | Evidence |
|---|---|---|---|
| W109.1-C1 | PASS | run-by: agent | Read the ledger, lines 84 to 91 of `plan/epics/E5_design-reassessed-other-models-voice.md`: eight rows. The four registered rows carry, in order, status `W100`, `W110`, `W111`, `W112`; goals `G2, G3` / `G1, G5` / `G2, G5` / `G1, G2, G4`; blocked-by `-` / `-` / `W100, W110` / `-`. Each done-means names something a reader could find false: row 1 a byte average ("averages 268 KB a session or less, against the six-session baseline of 402 KB"), a per-gate table and eleven resolutions; row 2 "the ported suites passing on all three" and "the old tool is removed from the repo"; row 3 "a fresh verifier's report states, gate by gate, whether the gate held"; row 4 seven listed behaviours. The three `NOT-DECOMPOSED` rows carry goals `G2, G3` / `G5` / `G5`, blocked-by `W100` / `W111` / `W110`, and the done-means cell "set when it is decomposed, at W109.2". The `EXCLUDED` row's Notes cell gives who decided, the date and the reason, and cites D11. Against the plan's table "The areas": the status, done-means and goals cells of all eight rows were cut from both files with `awk` and compared, `wc -l` 8 and 8, `diff` printed nothing, `diff_exit=0`. The area and blocked-by cells differ in wording only on all eight (`diff_exit=1`): the plan writes "nothing" where the epic writes "-", "W100 and W110" for "W100, W110", "area 1 (W100)" for "W100", "from area 1's cost per gate" for "from the first area's cost per gate", and brackets for a colon in row 8; no id, goal or need differs. Row 1's figures re-taken: 1313040 + 576599 + 522784 = 2412423; / 6 = 402070.5; x 2/3 = 268047.0. |
| W109.1-C2 | INCONCLUSIVE | run-by: agent | (a) `keel-state.ps1 goal-coverage` today, exit 0, whole output: `G1  CLAIMED by 4: W104, W105, W106, W107` / `G2  CLAIMED by 4: W96, W98, W100, W102` / `G3  CLAIMED by 7: W93, W97, W98, W99, W100, W101, W102` / `G4  CLAIMED by 3: W93, W95, W96` / `G5  CLAIMED by 3: W92, W94, W95` / `G6  UNADDRESSED (declared): No workstream in this fresh project serves it yet: the workstreams that served it are in the frozen private records, and new work claims it.` / `G7  CLAIMED by 5: W92, W94, W99, W104, W106`. No goal is `UNCLAIMED` and W100 is under G2 and G3; W110, W111 and W112 are under no goal because they are not registered. (b) The plan's commands give `-Goals G1,G5` to W110, `-Goals G2,G5` to W111 and `-Goals G1,G2,G4` to W112, and no command changes W100's goals; these equal the ledger's Goals cells, the manifest's Goals cells and the plan's C2 text, with no disagreement. Only the state is missing, so the check is not observable yet. |
| W109.1-C3 | INCONCLUSIVE | run-by: agent | (a) `keel-state.ps1 order` today, exit 0: `KEEL: order of keel - 5 unfinished workstream(s), 0 placed phase(s)` then `#1 W109 ... (E5) next item: W109.1`, `#2 W107 ... (E4) next item: W107.2`, `#3 W94 ... (E3) next item: W94.0`, `#4 W95 ... (E3) next item: waits on W94`, `#5 W100 ... (root) next item: W100.0` (titles cut here, as the tool cuts them). `tree` today prints no W111 line, so no `needs: W100, W110`. (b) The plan's last command is `order -Set W109,W100,W110,W111,W112,W107,W94,W95`: eight ids, the five unfinished today plus the three new, the sequence the plan's C3 text and its section "Order and needs proposed" give; the manifest's Order column gives W100 2, W110 3, W111 4, W112 5 and its closing sentence gives W109 first and W107, W94, W95 after, the same sequence. The W111 command carries `-Needs W100,W110`, equal to the ledger's blocked-by `W100, W110`, the manifest's `W100, W110` and D10; W110 and W112 carry no `-Needs`, equal to their `-` cells. `tree` prints needs today in the form the plan expects (`needs: W93, W94` on W95). The state tool declares the parameters the commands use (`$Title`, `$Scope`, `$Parent`, `$Goals`, `$Needs`, `$Kind`, `$Actor`, `$RunOrder`, `$Set`) and has an arm for each of the five verbs. Only the state is missing. |
| W109.1-C4 | INCONCLUSIVE | run-by: agent | (a) `tree` today, exit 0: under `E5 [epic] keel's design reassessed, then run on other AI models and by voice  -> G1,G2,G5` there is one node, `W109 [workstream, planning] Keel's design assessed, and the redesign, other-model and voice work planned  [PLANNED]  #1`. W100 is at the project root, between W99 and W101: `W100 [workstream] The skills sized to their readers, with the rules for checks and controls weighed in  -> G2,G3  [PLANNED]  #5`. So today three of the ledger's four tokens (W110, W111, W112) have no node, and W100's title is not yet the manifest's. No unfinished delivery workstream sits under E5 without a ledger row. (b) The four titles in the plan's `revise-workstream` and `add-workstream` commands were cut out and compared with the four names in the manifest (section 5 of the epic): `diff` printed nothing, `diff_exit=0`. The four titles: "What every session carries, cut down: the skills sized to their readers with the rules for checks and controls weighed in, lighter records, lean helpers, and each gate's cost measured"; "The state tool rewritten: cross-platform, in modules, short output, a structured interface assessed first"; "Keel's skills made tool-neutral, and OpenAI's Codex CLI supported by hand"; "Keel by voice: a bridge on the operator's computer, to Telegram and WhatsApp". Goals agree as under C2. The three new ones are added with `-Parent E5`; the ledger's W100 row says in its Notes that the node "sits at the project root ... not under E5", and W109 is no ledger row. Only the state is missing. |

## Overall
INCONCLUSIVE - C1 holds on the documents; C2, C3 and C4 read a state that the registration step has not written yet, and everything observable before it (the plan's eight commands, the plan's tables, and the epic's ledger, manifest and decisions) agrees.

## Anything else I noticed

- **A figure with no recorded measurement (belongs to no check row).** The epic's inventory says
  the state tool takes "about 0.68 s for its simplest call on this machine". The only other place
  the figure stands is `investigation.md` section 6, row "One writer of state", with "about 10.8 s
  for `status`". That section opens by saying its figures "are the ones in sections 1, 2 and 5 and
  in `grounding.md`"; a search for `0\.68` and `10\.8 s` over the phase folder, the epic and the
  scratch folder found those two lines and nothing else (control: the same search did print those
  two lines). So neither figure has a command or a run behind it in any file. I timed what I was
  allowed to run, once each: `goal-coverage` 5.63 s, `order` 5.79 s, `status` 12.39 s, each exit 0
  and each including the start of `powershell.exe`. The `status` figure is near the one quoted; the
  0.68 s one I could not reproduce with the commands open to me, and no ledger row or decision
  depends on it.
- **The manifest's sentence is true only after registration.** Section 5 says "Each workstream's
  name below is its title in the state, word for word". Today the state's title for W100 is the
  old one and W110 to W112 have no title. The sentence before it says the order is "as proposed",
  and this one does not.
- **Inventory figures re-taken, all agreeing.** Eleven `SKILL.md` files, 295445 bytes; twelve
  files under `templates` folders, 76528, plus `references/actor-recipes.md`, 7755, is 84283;
  `keel-state.ps1` 644749 bytes and 10824 lines; sixteen `scripts/test-*.ps1`, 1847787 bytes;
  twelve specs 614530; 31 prompts 424578; 16 handoffs 21811; `CLAUDE.md` with the two rule files
  30163; the state tool's name 129 times in 18 files (case-sensitive `grep -ro -E`); per-phase
  artifacts 46 phases, median 47443, largest 185639 (the total is now 2530104, above grounding's
  2482750, because this phase's own artifacts have grown since). From the advisor's `out.txt`,
  line 559 on: total 8264918; skill load 1313040 (15.9%); re-injection 576599 (7.0%); state tool
  alone 473994 and with a suite 48790, together 522784 (6.3%); suites 440073 (5.3%); other shell
  831916 (10.1%); the eight Read lines sum to 1387869 (16.8%); assistant 17.0%; system and hook
  18.5%; helper transcripts system and hook 30.6%.
- **Decisions.** All eleven Reasoning cells open with a label: D1, D2, D4, D5, D7, D9 and D11 with
  "Decided by the operator", D3, D6, D8 and D10 with "Proposed by the planning session", the same
  split as the plan's table. The operator's words quoted in D1, D2 and D9 are the same, character
  for character, as answers 1, 2 and 7 in the plan, and "proceed with recommendation" in D4, D5 and
  D7 matches answers 3 to 6. The same sentences also stand in the background the dispatching
  session passed to this verifier as the operator's own messages.
- **Header.** "4 of 7 areas decomposed" agrees with the ledger: four `W<n>` rows, three
  `NOT-DECOMPOSED`, one `EXCLUDED` not counted.
- **Titles against decisions.** No title to be registered claims something a Decision row leaves
  open: W110's ends "a structured interface assessed first", as D3 has it, and names no language.
- **The index.** `keel-index.ps1` with no `-Write`, run before this report was written, printed
  `KEEL-INDEX: INDEX.md is current (67 documents, inputs hash a00d6ba1452673e1).` and exited 0.
  `reference/INDEX.md` names the epic document and names no file under `progress/phases/W109.1`,
  so this report is not an indexed file.
- **The cited earlier order.** `record/W101/W101.1-triage.md` line 97 reads "#4 W94, #5 W95, #6
  W100", as D9 says, and holds all eleven report ids that `grounding.md` lists for W100.
- **Line endings.** The epic and `plan.md` hold no CRLF pair (`xxd -p <file> | tr -d '\n' | grep -o
  '0d0a' | wc -l` printed 0 for each; both are pinned `eol: lf`).
