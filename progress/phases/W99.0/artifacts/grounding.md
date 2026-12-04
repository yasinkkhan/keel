# W99.0 - grounding

Taken 2026-12-04, from the product at `b59fc7a` (`main`, equal to the remote's `main` by
`git ls-remote origin refs/heads/main`, which printed `b59fc7a...` for `refs/heads/main`), before any
change. The only working-tree change is `progress/phases/W99.0/run.json`, written by this phase's
`set-stage`. Planning phase: the brief is the handoff
`plan/handoffs/p-3f0f-run-w99-0-plan-w99-the-state-tool-its-hooks-and.md` and the triage record
`record/W97/W97.1-triage.md`, section "Workstreams to register"; there is no spec yet and no prompt.

Measured:

- `keel-state.ps1 status`: exit 0, `next: W99.0 [plan]`; W94.0, W95.0, W100.0 planned; W95 waits on
  W94; `handoff:` names the W99.0 handoff; 32 open signals, 2 not pushed. `order`: #1 W99, #2 W94,
  #3 W95 (waits on W94), #4 W100. `tree`: W99 at the project root, claims G3 and G7, no needs; one
  person, `p-3f0f`, owns every open phase. `goal-coverage`: G3 claimed by W93, W97, W98, W99, W100;
  G7 by W92, W94, W99; G1 and G6 UNADDRESSED (declared), matching `tree`'s labels. `CHARTER.md`
  lines 58 and 62 hold G3 and G7.
- The triage record's W99 bullet: "Goals: G3, G7. Signals (12): S0178, S0183, S0191, S0192, S0193,
  S0194, S0196, S0197, S0198, S0199, S0201, S0204. Place: after W98, before W94." Each of the twelve
  rows reads `CONFIRMED - fixed in W99`.
- **The plugin code is byte-identical to what every W99 signal measured.** `git diff --quiet <c>
  HEAD -- plugins CHANGELOG.md .gitattributes scripts/keel-session-start.ps1` exits 0 for `bf42249`
  (where S0178 and S0183 were measured), `bfa5504` (S0191-S0201) and `2088336` (S0204). Control: `git
  diff --quiet 2088336 HEAD -- scripts` exits 1 (W98 changed thirteen files under `scripts/`,
  `.claude/settings.json`, `.githooks/`, `.github/`, `CLAUDE.md` and `CONTRIBUTING.md`, listed by `git
  diff --stat 2088336 HEAD` over the product paths). So every wrapper, skill and CHANGELOG line number
  a signal cites holds at `b59fc7a`; the ones the plan relies on are re-read below.
- The twelve signal records (`~/.keel/signals/<id>.json`, read with a Python loop): issues 13, 18,
  26, 27, 28, 29, 31, 32, 33, 34, 36, 38 on `yasinkkhan/keel`; each holds one judgement, the W97.1
  CONFIRMED naming W99. Kinds: gap (S0178, S0183, S0191, S0192, S0193, S0194, S0197, S0198, S0199,
  S0204), friction (S0196), wrong-doc (S0201).
- `wc -l`: wrapper `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1` 10098;
  `scripts/keel-session-start.ps1` 132; `plugins/keel-project/skills/keel-project-context/wrappers/keel-index.ps1`
  443; `CHANGELOG.md` 1038. The wrapper's switch has 71 lines matching
  `grep -c -E "^\s*'[a-z][a-z-]*'\s*\{"` (verb arms and inner switch arms).
- **S0178** `scripts/keel-session-start.ps1` line 50: `if ($line -cmatch
  'WARNING|STOP:|OVERDUE:|CHASE:|open signal|have NOT reached|COULD NOT REACH|is NOT on the remote')
  { $out += $line }`; the pattern is unanchored, matched anywhere in the line. Live: `status -Brief`
  (exit 0) printed, among others, `next: W99.0 [plan] (Plan W99 - ...)`, `W95 waits on W94 (...)`,
  `handoff: ...` and `STALE - written at state revision ...`; by that pattern the WARNING line and the
  open-signal line pass, and the `waits on`, `handoff:` and `STALE` lines do not. The suites that run
  the real hook: `scripts/test-ordered-plan.ps1` (`$utHook`, rows named HOOK) and
  `scripts/test-signal-judgement.ps1` (`$SjHook`); `grep -n keel-session-start .claude/settings.json`:
  line 48, the SessionStart registration. `find plugins -path '*hooks*' -type f`: nothing, so keel
  ships no plugin hook and this is a repo-local hook.
- **S0183** wrapper line 292 `function Now      { (Get-Date).ToString('yyyy-MM-ddTHH:mm:ss') }`;
  `grep -o '(Now)' <wrapper> | wc -l`: 53; `grep -n zzz`: line 766 only, inside `Add-SpOffset`
  (lines 760-767). `Get-SpInstant` (from line 772) passes a value through `Add-SpOffset` and then
  `[DateTimeOffset]::TryParse`, so it reads a bare stamp and an offset stamp alike; `$SpStampPattern`
  (line 747) is `^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$`, the bare form only.
- **S0191** wrapper `resolve-signal` arm (opens at 9510): line 9865 `Say "  Issue #$issueNum NOT
  closed: the closing comment could not be posted - $($res.Text)"`, 9878 `Say "  Issue #$issueNum NOT
  closed: $($res.Text)"`, 9888 `exit 0`, the arm's last line before its closing brace at 9889.
- **S0192** `plugins/keel-workflow/skills/keel-plan-workstream/SKILL.md` lines 79-80: "its first
  phase carries the need, and that phase's prompt is written after the needed work delivers, against
  what it actually produced." `keel-run-phase/SKILL.md` line 545 ("Take the **next runnable phase in
  this workstream**") and line 560 ("nothing is written"); `grep -n -i prompt
  keel-close-workstream/SKILL.md`: line 190 only, about `-Apply`.
- **S0193** wrapper `Resolve-Project` (from line 620), line 637 `Slug       = (Split-Path -Leaf
  $dir)`; line 5636, init-project's refusal: "A project's name comes from its folder's name".
  `keel-index.ps1` line 112 `return [pscustomobject]@{ Slug = (Split-Path -Leaf $dir); Root = $dir }`
  and line 310 `modified = $File.LastWriteTime.ToString('yyyy-MM-dd')`. `grep -n -i -E
  "worktree|git-common-dir|common-dir" <wrapper>`: exit 1; `grep -rn -i worktree plugins
  --include=*.md`: exit 1. Control: `grep -c -i worktree` over this machine's memory note on worktree
  sessions in this repo: 13. `git worktree list`: the main checkout only.
- **S0194** wrapper line 5670 `status         = 'active'` in init-project; the `list` arm's comment
  (lines 6058-6063) says the field "is written once - the literal 'active' in init-project - and by
  no other verb". The verb list (71 arm lines above) holds no verb that concludes a project.
- **S0196** wrapper `Get-NeedState`: the comment "A phase added since the need counts as a revision;
  a hand-over's successor does not" and the line after it set `Revised` for any phase whose `created`
  is later than the need's `at`, unless it `continues` another; no other exception. Live instance
  waiting: W95 needs W94, and W94.0 is planned, so W94's planning rows will raise it.
- **S0197** wrapper `Test-BindExempt` (from line 2439): exempts `reference/INDEX.md`,
  `plan/handoffs/*.md`, `plan/workstreams/<ws>_*.md`, `plan/prompts/<ws>.*-prompt.md` and
  `progress/*`; no `plan/epics/` row. `keel-run-phase/SKILL.md` "A planning workstream has no spec:
  append a one-line pointer to the delivery record under its epic document's ledger amendments
  instead."; `keel-plan-epic/SKILL.md` lines 179 ("**Leave the ledger stale.**") and 181 ("Append the
  amendment, same as a spec Decision.").
- **S0198** `CHANGELOG.md` marketplace 0.92.0 entry: "**Known limits, not a complete list.**" (line
  304) lists git-ignored files, line-ending-only and case-only changes, files below the phase
  folder's top level or hidden there, commits of changes already present, a project with no git tree,
  the 2000-path cap, `progress/` and the verifier's own report; no case of a file created and
  removed while the helper is out.
- **S0199** `grep -n -i gitattributes <wrapper>`: one line, 9647, a comment about a line-ending
  defect; the `share-progress` arm (5905-6005) names no `.gitattributes`. This repo's
  `.gitattributes` line 28 `*.patch -text`, lines 25-27 its reason.
- **S0201** `CHANGELOG.md` line 121, marketplace 0.96.0 entry: "one kept waiting more than 10
  seconds refuses at 89, writing nothing." Wrapper `Get-ProjectPublicName` (lines 5103-5121): a
  cached answer per project per run (line 5108), else `Enter-ProjectCodeLock`, read, a save when the
  project has no entry, `Exit-ProjectCodeLock`.
- **S0204** wrapper line 9752 `if ($rsInto -ne '') { Set-Prop $sig 'refiledInto' $rsInto }`, on the
  old record only; lines 9355-9356 take `$jgDue` and `$jgUnsched` from `$open`;
  `Get-SignalReviewState` (line 4127) reads the signal's own last judgement and returns '' when it
  has none. Live: `signals -Brief`: "32 open of 206 total; 2 open signal(s) not yet pushed." and "0
  deprioritised signal(s) DUE for review; 0 unscheduled (no return date)."; every W99 record holds the
  W97.1 judgement, so no open signal today depends on a carried judgement.
- Releases: `git tag --sort=-creatordate`: `v0.98.0` newest; `.claude-plugin/marketplace.json`
  0.98.0; `keel-workflow` 0.90.0, `keel-project` 0.4.9, `keel-surfaces` 0.4.0. `keel.json`
  `keelVersion` 0.90.0. `CONTRIBUTING.md` "The change process" step 4 and "Fold, don't stack": a
  plugin change carries a `CHANGELOG.md` entry and one bump per release.
- Signals outside W99's list: S0205 (the plugins gate's write scan misses five shell writes) and
  S0206 (the validator's section 6 reads past a one-line param block), both filed by W98.1, OPEN,
  unpushed, no judgement; both are `scripts/` defects, the area W98 closed.
- Work this could need: the open workstreams are W94 (second machine), W95 (old records frozen,
  needs W94) and W100 (skill text), all `p-3f0f`'s. W99 is first in the order and needs none of them
  to start. W100 will rewrite skill text, and S0192 touches `keel-plan-workstream` and
  `keel-run-phase` prose; W99 runs first, so W100 inherits whatever W99 writes.

Not read:

- The full `status` arm (6185-6705) and every line form it can print: S0178's repair needs that
  population, and it is enumerated at investigate from the code, not from one live run.
- Every reader of a `Now` stamp across the wrapper, `scripts/` and `keel-index.ps1`: S0183's
  widening rests on none of them breaking on an offset stamp, which is measured at investigate.
- How the wrapper behaves in a linked worktree of this repo today: S0193's instance was measured in
  the old records folder on 2026-11-21; it is re-taken at investigate with a scratch worktree.
- What git does to a CRLF patch under this machine's settings with no `.gitattributes`: S0199's
  repair choice rests on it, and it is measured at investigate in a scratch repo.
- Where a shared project keeps its project-level `status` field: S0194's verb must write it there;
  read at investigate.
- The other eleven suites beyond the two that run the hook: they are the implementing phases'
  subject.
