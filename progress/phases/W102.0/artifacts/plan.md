# W102.0 - plan

Plan W102, "Six open defects fixed in the repo scripts and the state tool", with the planning
procedure as the gates' guide. The operator chose the shape at the investigate gate (Q1, option A,
2026-12-08T09:44:14-05:00): two phases, W102.1 the scripts with no release, W102.2 the state tool and
one release; PowerShell 7 refused; four of five gate gaps closed; the resolve line reworded; no need
on other open work.

The spec as it will be written is drafted in full at
`~/.keel/projects/keel/phases/W102.0/scratch/W102-spec-draft.md`; the implement gate copies it,
with any repairs this review asks for, to the path below.

## Changes

1. **Create** `plan/workstreams/W102_six-open-defects-fixed.md`, from the draft: section 1 (measured
   at `2cb800d`, with Not read), section 2 (scope), section 3 (D1 to D13, each opening with a
   who-decided label; D1, D2, D4, D7 and D9 decided by the operator at Q1 and D12 at Q2, the rest proposed by the
   planning session), section 4 (two rows, W102.1 and W102.2, run order W102.1 then W102.2, next
   runnable W102.1), section 5 (each phase's requirement table and checks W102.1-C1 to C8 and
   W102.2-C1 to C9), sections 6 to 9.
2. **Write** `progress/phases/W102.0/artifacts/act-log.md` at implement (no repos declared, so no
   patch).
3. **At enact, after the human gate approves the spec**, register the two rows, scope cells verbatim
   from section 4, in single quotes:

   ```
   keel-state.ps1 add-phase -Phase W102.1 -Scope '<section 4 scope of W102.1>' -Actor agent -RunOrder 1 -Repos keel
   keel-state.ps1 add-phase -Phase W102.2 -Scope '<section 4 scope of W102.2>' -Actor agent -RunOrder 2 -Repos keel
   ```

   No `-Needs` (D9), no `-Due`, no `-Owner` (the planner owns them by default), no `-PromptPath` yet.
   Write `progress/phases/W102.0/artifacts/enact-record.md` with `Reversible: partial` and
   `Observable: yes` and the commands as run.
4. **At record**, write `progress/phases/W102.0/artifacts/delivery-record.md`; append it to the
   spec's section 5; write the next runnable phase's prompt, `plan/prompts/W102.1-prompt.md`, from the
   phase prompt template, and register it with `revise-phase -Phase W102.1 -PromptPath
   plan/prompts/W102.1-prompt.md`; write no prompt for W102.2.
5. **Then** repair line endings where a byte count shows any are owed, rebuild `reference/INDEX.md`,
   commit the spec, the prompt, the progress files and the index together, and push `main` at once
   (a project that shares its progress pushes an approved plan at once).

## Checks - the fixed checks of a planning phase, W102.0 planning W102

- **W102.0-C1** - Section 1's `Measured` heading names a date or a commit, and each item listed under it names the command it ran or the file it read and what that printed. A heading with no date or commit, a listed item that names no command or file or not what it printed, a figure, quotation or reading in a listed item that a reader re-takes and finds different, and an absence a listed item states that a reader finds present each fail this check. Anything else a reader would want backed - a phrase in a listed item that its command does not back, an absence stated without a positive control, a statement outside the list, true or not - is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W102.0-C2** - Every phase row has a scope, an actor, a unique run order, and the prose order matches it.
- **W102.0-C3** - Each check in the spec's section 5 is numbered `W102.<p>-C<n>`, says what decides it, and carries one of three forms: a positive control and what it printed, the output a broken instrument prints, or the word unmeasured with a reason. A check in section 5 without a number, without what decides it, or carrying none of the three forms fails this check. A carried form a reader judges too weak is noted under the verify report's `Anything else I noticed` and answered in the phase's delivery record; it does not decide the verdict, through this check or through the rule for defects outside the check rows.
- **W102.0-C4** - Every requirement row is covered by at least one check, and every check covers a row or says it bounds the phase.
- **W102.0-C5** - Every Decision row opens with a who-decided label.
- **W102.0-C6** - The workstream claims at least one goal (a planning workstream: none), and each claimed goal exists.
- **W102.0-C7** - The spec names the next runnable phase by its declared run order, so the record gate knows which one prompt to write.
- **W102.0-C8** - The rows to register equal the spec's phase table, both ways; answered again after enact, at record (declared post-enact for its second half).

## Order and risk

The spec is written at implement and verified before the human gate; nothing is registered before
the operator approves it. The two `add-phase` calls are reversible in part (a planned phase can be
revised or abandoned) and observable in `status` and `tree`.

## Plan review round 1 - 14 findings, and what changed

Iteration 1 (trigger plan). Each finding resting on a measurement was re-taken before it was applied
(`gate-probe3.ps1`; the gate's `$WriteIntoPlugins` list; `check-suite-docs.ps1`'s `param(` block and
its comment on section 6; `test-commit-gate.ps1`'s header; `keel-release.ps1`'s refusals and version
check; `add-repo`'s name check; `grep -n ConvertFrom-Json`), and each held. Applied to the draft:

1. `sed -i.bak` is already refused (exit 2 at `2cb800d`): dropped from W102.1-C1, D4 reworded.
2. D10 forbade the release's `plugin.json` bump: D10 now allows it; section 2 and W102.2-C8 match.
3. `keel-release.ps1` previews only after the push: its run moved to W102.2-C9 (post-enact); C6 reads
   the commit gate's changelog line, and section 1 records the release script's version check.
4. `test-commit-gate.ps1` cannot reach section 6 alone: new decision D11, a `-ParamShadowOnly`
   switch; W102.1-C3 shows its fixture provokes the defect with the `2cb800d` pattern instead of an
   `-AgainstValidator` run.
5. No read-only control rows: W102.1-C2 adds four reads expected at exit 0.
6. `apply` and `restore` missing: W102.1-C1 adds `git -C . apply` and `git -C . restore`.
7. The stale section 6 comment: W102.1-C6 now names the validator's section 6 comments, changed or not.
8. W102.1-C5's probe proved nothing about the suites: removed; the reading stays.
9. Refusal placement unchecked: W102.2-C1 adds a no-verb call and a parser read of the first statement.
10. W102.2-C3 tied to the old wording: now asserts no `(?i)\bopen\b` line, a "not closed" line, and no
    `gh` call through a recording fake.
11. A repo named `none`: D8 refuses `-Repos none` at 90 in such a project; W102.2-C4 adds a row.
12. Escalated, put to the operator below; answer recorded as D12.
13. "Ten" `ConvertFrom-Json` sites: five calls beside the two readers; section 1 and 2 corrected.
14. The absence in `test-commit-gate.ps1` now carries its control (9 lines for `section 13|section 7`).

## Put to the operator at the plan gate

### Q2 - the version numbers of the PowerShell 7 refusal (put 2026-12-08T10:04:24-05:00)

> # 🔶 Which version number the PowerShell 7 refusal ships under
>
> **This decides whether the next keel release is numbered as a small widening (0.100.0) or as a breaking change (1.0.0), now that a reviewer has pointed out the refusal you chose may count as breaking.**
>
> You approved the plan for W102 a few minutes ago, including the state tool refusing to run under PowerShell 7 and a release numbered keel-workflow 0.92.0 and marketplace 0.100.0. An independent reviewer of the spec draft raised one thing that is yours to settle: keel's own rules may class that refusal as a breaking change. `CONTRIBUTING.md` says a "tightened contract ... anything that could strand an in-flight project" is a major version, and the design charter's rule 24 says a tightening "ships with a migration and a cited failure, never on its own". Today a direct call from a PowerShell 7 prompt works, while quietly rewriting stored times; after the release it stops with an error. I numbered the release as a minor one, citing only the new `-Repos none`, and never put this question to you.
>
> What I measured: nothing in keel itself (its hooks, its GitHub checks, its test suites) runs the state tool under PowerShell 7, and its header has always said it is written for Windows PowerShell 5.1. A project in the middle of its work is not stranded: running the same command with `powershell.exe` works, and the refusal message will say so. The rule-24 "cited failure" exists: W99.4's verify report measured the stored times being rewritten under PowerShell 7.
>
> Nothing here is irreversible until the release is cut at the end of W102.2, which comes to you again at its own gate. This answer sets the numbers the spec plans for.
>
> ## The options
>
> > ✅ **A - Keep the minor numbers (0.92.0, 0.100.0), and ship the refusal with rule 24's two parts:** the changelog entry names it as a tightening, cites the measured failure, and gives the migration (run the command with `powershell.exe`, which the refusal message also prints).
>
> **B - Number it as a breaking change:** keel-workflow 1.0.0 and marketplace 1.0.0, with the same changelog wording. Keel's first 1.0, for a refusal of a host keel never supported.
>
> **C - Drop the refusal and repair PowerShell 7 instead** (option B from the earlier question: read times as text where PowerShell 7 supports it, refuse only older PowerShell 7). Nothing breaks, so minor numbers fit without argument, at the cost of more code and a mixed rule.
>
> ## Why I recommend A
>
> The refusal blocks a use keel never claimed to support, and no project is left unable to continue: the same command works with `powershell.exe`. Rule 24 asks for a migration and a cited failure, and both exist. A 1.0.0 would signal a break much bigger than this one.
>
> **Reply however you like:** pick A, B or C, or ask about any of it.

**Answer** (given 2026-12-08T10:08:09-05:00): "proceed with recommendation" - option A: keep 0.92.0 and
0.100.0, and the changelog entry names the refusal as a tightening, cites the W99.4 failure and gives
the migration (D12).

## Plan review round 2 - 8 findings, and what changed

Iteration 2 (trigger plan). Each finding was re-taken before it was applied, and each held.

1. The `pwsh` grep prints nine lines, not eight (re-run, `wc -l` 9): corrected in the draft's
   section 1 and in `investigation.md` (three places, the correction marked there).
2. The draft named another project on this machine, an entry of the private-names list: section 1 now
   says "two each declare one repo named after the project itself". `scratch/pn-sweep.py` (48 entries,
   case-insensitive substring, as section 16 matches) finds 0 hits in the draft, `plan.md`,
   `grounding.md`, `investigation.md` and the handoff; control, 1 hit in the draft as it stood before
   this round (`scratch/W102-spec-draft.before-r2.md`).
3. Section 18 refuses a phase id in `CHANGELOG.md`, so W102.2-C6 and D12 now ask the entry to cite the
   measured failure in general terms. Option A as put (quoted below) says "cites the measured failure",
   not the id, so the operator's answer stands unchanged.
4. Section 6 walks every `.ps1` on disk (`Get-ChildItem -Recurse`, line 1275): D5 now refuses only a
   script in git's index that does not parse, and skips and counts an untracked one; W102.1-C4 adds the
   untracked row.
5. `perl -pi` and `perl -pi.bak` reach `plugins/` unrefused (`review2/gate-probe-r2.ps1`, re-run here:
   `exit 0` both, `exit 2` for `perl -i -pe` and both `sed` controls). Folded in as D13 under the
   operator's standing rule that a related one-line defect is fixed in the workstream that finds it;
   W102.1-C1 and C2 gain the rows, the scope cell says five shapes, R12 added. D4 itself is unchanged.
   This reaches the operator at the human gate with the rest of the spec.
6. D8's refusal of `-Repos none` in a project declaring a repo named `none` was an uncited tightening:
   D8 now keeps that call as it is at `2cb800d` (it names that repo), and W102.2-C4's third row is a
   control that passes before and after. No charter P24 question remains.
7. The reviewer escalated the operator's name on the decision rows of a spec pushed to a public
   repository. Not put as a question: `SPEC_TEMPLATE.md`'s Decisions comment requires, in a project
   that shares its progress, the display name and person id of who answered; the same name is already
   in the tracked `progress/people/p-3f0f.json` and in every commit's author line, and the W101 spec
   carries a row in this form. Named at the human gate.
8. The new `pwsh` row would make `-Strict` need PowerShell 7: it now prints a line naming `pwsh` as not
   found and skips where it is absent, and W102.2-C1 requires its pass lines on this machine (pwsh
   7.6.10), so a skip fails the check. GitHub's runner is `windows-latest` (`suites.yml` line 30).
