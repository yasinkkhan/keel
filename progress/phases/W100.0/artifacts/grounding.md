# W100.0 grounding

Taken 2026-12-27 on this machine, at commit `acea803`, working tree clean.

Measured: the state, the brief this phase was handed, the eleven reports W100 holds and the sizes the trimming
starts from, as listed below.

**State.** `keel-state.ps1 status` exits 0 and names W100.0 next (kind plan, no prompt, owner p-3f0f). `order`
prints W109, W100, W110, W111, W112, W107, W94, W95. `tree` shows W100 at the project root claiming G2 and G3,
both of which exist among the seven goals; W111 needs W100 and W110, and W109.2 needs W100 and W111.

**The brief.** The hand-off names epic E5 (`plan/epics/E5_design-reassessed-other-models-voice.md`: ledger row
W100, D1 and D8) and `progress/phases/W109.1/artifacts/investigation.md`, sections 1 and 6. Both were read whole.

**The baseline, re-derived.** Section 1 of that investigation gives, over six whole-phase sessions, skill bodies
loaded 1,313,040 bytes, skill bodies carried across a compaction 576,599 and state tool output 522,784. Their sum
is 2,412,423, which over six sessions is 402,070 a session: the ledger's 402 KB. Two thirds of it is 268,047: the
ledger's 268 KB. The advisor's own output, `out.txt`, and its script, `ctx_measure.py` (17,653 bytes), are still in
`%USERPROFILE%\.keel\projects\keel\phases\W109.1\scratch\`, and `out.txt` lists the six sessions by phase: W96.0,
W98.1, W104.3, W108.1, W104.5, W105.1, each with `transcript_exists=True`.

**The transcripts are kept 90 days.** `%USERPROFILE%\.claude\settings.json` holds the key `cleanupPeriodDays` with
the value 90 (one key read, by a script that printed nothing else). The project's transcript folder holds 55
`.jsonl` files, the oldest last written 2026-11-24.

**Sizes on disk** (`wc -c`): the eleven `SKILL.md` files total 295,445 bytes: `keel-orchestrator` 97,944,
`keel-plan-workstream` 43,405, `keel-run-phase` 40,064, `keel-close-workstream` 26,872, `keel-dashboard` 21,549,
`keel-plan-project` 18,329, `keel-project-context` 16,806, `keel-plan-epic` 11,248, `using-keel` 7,064,
`keel-tracker` 6,573, `keel-documents` 5,591. The twelve templates and one reference file total 84,283. The three
skill bodies every phase session loads today (`using-keel`, `keel-orchestrator`, `keel-run-phase`) total 145,072;
with `keel-plan-workstream`, as a planning phase loads them, 188,477. The eleven `description:` lines total 11,083
bytes (872, 1,520, 887, 901, 949, 940, 976, 844, 1,136, 1,094, 964), and they are listed in every session.

**The eleven reports, each re-measured at `acea803`.** `keel-state.ps1 signals` prints no final verdict
line (PROMOTED or REJECTED) for any of the eleven: ten carry the mark `*` and S0209 the mark `<`, which a report
filed on another machine keeps whether or not it is resolved (corrected after plan review round 1, which found
the first wording, that the listing marks all eleven open, false for S0209). No file
under `plugins/keel-workflow/skills/` other than the state tool changed since `016ae64`, the commit W101.1 judged
them at (`git diff --stat 016ae64 HEAD -- plugins/*/skills` lists only the dashboard's files and
`keel-state.ps1`).

| Report | What it says is missing | Re-measured |
|---|---|---|
| S0174 | no skill names the place a control is run in | `grep -o -i answerer \| wc -l` over the orchestrator, run-phase and plan-workstream skills: 0, 0, 0; control `positive control`: 4, 4, 4 |
| S0176 | no rule says which git reference a check may name | `immutable` 0, `commit sha` 0 in the plan-workstream skill (`grep -o -i`); control `HEAD` (`grep -o`): 5 |
| S0177 | no rule keeps a checked document out of the files its check searches | flattened skills, templates and reference, `grep -o -iE`: `artifact +under +test` 0, `excludes +the +artifact` 0; control `positive +control`: 36 |
| S0179 | the output a spec states for a control is re-taken by no reader | `SPEC_TEMPLATE.md` line 137 still reads "Run that control and write what it printed"; `PLAN_REVIEW_BRIEF.md` line 42 still opens "Eight questions." |
| S0180 | no rule covers a control that stops telling cases apart once the work is committed | `grep -n -i "working tree"` over the plan-workstream skill: line 299 only, inside a worked example |
| S0181 | no plan reviewer question reads the checks against the row's demands | `PLAN_REVIEW_BRIEF.md`: 170 lines, "Eight questions." at line 42 |
| S0182 | a prompt's instructions outside its snapshot are re-measured only by prose | the state tool names the prompt only as a path: `brief: $briefPath` at lines 6992 and 6997, and the `plan/prompts/` pattern at line 2670 |
| S0190 | no skill says which reply a harness takes as approval of an outward act | flattened, as S0177: `auto +mode` 0, `reply +form` 0 |
| S0202 | the skills were never weighed against their readers, nor the clean-up's removals read | `wc -l` of the orchestrator skill: 1,264; all `SKILL.md` files: 4,333 lines over 11 files (4,056 over 10 at W101.1; the dashboard's skill is new) |
| S0207 | the verifier brief does not say what a committed report may quote | flattened `VERIFIER_BRIEF.md`, `grep -oiE 'user +(folder\|path)\|private\|redact\|committed\|positive +control'`: `committed` 1, `positive control` 4, the rest 0 |
| S0209 | no reviewer is asked about unmeasured claims inside a question's options | `grep -n -i option PLAN_REVIEW_BRIEF.md`: exit 1; control `grep -c -i unmeasured`: 3 lines |

**Scripts that read skill files.** `git grep -o "SKILL\.md"` over `scripts`, `.githooks`, `.github` and the
wrappers: `scripts/gen-suite-docs.ps1` 2, `scripts/test-history-ids.ps1` 2, `scripts/test-plugins-gate.ps1` 3.

**Other facts.** No Python file is tracked (`git ls-files '*.py' | wc -l`: 0); `python --version` prints 3.14.0.
No plugin ships an agent definition (`git ls-files 'plugins/*/agents/*' | wc -l`: 0). The sibling folder
`keel-records` exists and is not a git repository (`git -C` on it: "not a git repository"), so the history of the
plugins before the import commit was not found there.

**What the records say to weigh.** E5 D1: trim first, then measure the gates, the eight gates unchanged until then.
E5 D8: W100 keeps its number, its reports and its place. The ledger: the threshold is the planning session's
proposal, which this planning may tighten and may not loosen without the operator. E5 D10: the operator was asked
whether any area needs open work first and named none. Charter C6: fewer, fuller builds, tested in use at the end.
Design charter P12 (the default answer to a new skill is no), P13 (a rule climbs a rung only on a cited failure),
P14 (every skill description is in every session) and P24 (a change must not strand a project in flight).

Not read: the six transcripts themselves, whose figures are taken from the committed investigation and re-derived
only as sums; the full text of report S0209 on GitHub, which `signals` lists by title and W101.1's triage row
summarises; where the plugins' history before the import commit is kept, beyond the one folder looked in; the
state tool's source beyond the three lines named; the suites; what Claude Code keeps across a compaction and what
it gives a helper at start, which the first phase of the workstream measures.
