# W102.0 - investigation

Facts the plan needs that grounding did not settle, measured 2026-12-08 at `2cb800d`. Scratch
scripts are in `~/.keel/projects/keel/phases/W102.0/scratch/`. No advisor was dispatched: each
question below was answered by one or two commands run here.

## 1. Does anything in keel run the wrapper under PowerShell 7?

This decides what refusing PowerShell 7 (one of S0208's two suggested repairs) would break.

- `grep -n -i -E 'shell|pwsh|powershell' .github/workflows/suites.yml`: line 41 `shell: powershell`
  and line 43 `powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/check-suite-docs.ps1
  -Strict`; lines 38 and 39 a comment that the job runs Windows PowerShell 5.1 as the git hooks do.
- `grep -n -i pwsh scripts/*.ps1 .githooks/* .claude/settings.json`: nine lines in three files (corrected from "eight" at plan review round 2; the nine line numbers listed below were always nine).
  `scripts/check-suite-docs.ps1` line 10 is a comment ("powershell.exe -NoProfile, which is 5.1, not
  pwsh 7.x"); `scripts/test-outward-guard.ps1` (lines 149, 225, 288) and
  `scripts/test-signal-judgement.ps1` (lines 117, 183, 384, 1841, 2523) name variables `$OgPwsh` and
  `$SjPwsh`, each `Join-Path $PSHOME 'powershell.exe'`, so they start `powershell.exe`.
- **Positive control:** the same grep matched those nine lines, so it reads these files; a file
  calling `pwsh` would have matched the same way. No line starts `pwsh`.
- What it leaves open: a session that runs the wrapper directly from a PowerShell 7 prompt (this
  machine's Claude Code PowerShell tool is `pwsh` 7.6.10) reaches it under pwsh. Keel's skills and
  hooks name `powershell.exe` every time.

## 2. Is `ConvertFrom-Json -DateKind String` a repair on every PowerShell 7?

- `stamp-probe.ps1`: under `pwsh` 7.6.10, `DateKind parameter present: True` and both stamps parse
  as `DateTime`; under `powershell.exe` 5.1, the parameter is absent and both parse as `String`.
- Only one PowerShell 7 is installed here, so which earlier PowerShell 7 releases lack `-DateKind` is
  **unmeasured**. A repair that uses it where present must decide what an older PowerShell 7 does;
  either refusing there or a pre-pass that keeps stamps as strings.

## 3. Does a child started with the user folder moved get an empty app-data folder (S0212)?

- `powershell.exe -NoProfile -Command "$env:USERPROFILE='<a scratch folder under %TEMP%>'; &
  powershell.exe -NoProfile -Command '[Environment]::GetFolderPath(''LocalApplicationData'') + ''|'''"`
  printed `|` alone: the folder came back empty.
- **Positive control:** the same `GetFolderPath` call with the user folder unmoved printed a length
  of 28. So the instrument returns a path when there is one, and the empty result is the moved
  folder's doing. Whether setting `PSModuleAnalysisCachePath` stops the stray folder is unmeasured
  (issue 42 says five fresh runs left nothing, so the write is conditional); the phase that adds it
  measures what it can.

## 4. Is one of S0205's five shapes released on purpose?

- `scripts/test-plugins-gate.ps1` lines 549 to 573: a comment headed "THIS ROW PINS A SHAPE THE NOUN
  RULE DELIBERATELY RELEASES" and the row `CONTROL-patch-wordprefix-flagless` (`sudo patch
  plugins/a`), expecting exit 0. The comment's table: `sudo patch`, `env patch`, `xargs patch` with
  no flag are allowed now and were refused before the noun rule; with a flag or an input redirect
  they are still refused. The noun rule exists so that prose naming "the patch" beside a path under
  `plugins/` is not refused (rows `patch-noun-same-line`, `patch-noun-later-line`).
- `git log -S 'CONTROL-patch-wordprefix-flagless' -- scripts/test-plugins-gate.ps1`: `ac343d1
  2026-11-05 keel 0.76.0`, the import commit, so the decision predates this repository's history and
  its record is in the private records repository; this repository does not say who decided it.
- So closing S0205's fifth shape reverses a deliberate tradeoff: it would refuse some prose that
  names a patch after an ordinary word, or need a narrower rule. Put to the operator (section 7).
- `grep -o 'CONTROL-' scripts/test-plugins-gate.ps1 | wc -l`: 61 occurrences, against the signal's
  "about fifty control rows".

## 5. How large a release, and which version

- `CONTRIBUTING.md` "Versioning": patch for a fix with no contract change, minor for a widened
  contract, major for a tightened one. `revise-phase -Repos none` widens a verb (minor). A rewording
  of S0211's line is a patch. S0208: reading stamps as strings is a fix (patch); refusing PowerShell 7
  refuses a host the wrapper's header already excludes, which a reader could still call a tightening.
- The marketplace is 0.99.0, so the next minor is 0.100.0. **Unmeasured:** whether
  `scripts/keel-release.ps1` and the commit gate handle a three-digit minor; the releasing phase
  measures it.
- W98 D8 (a phase changing nothing under `plugins/` ships no release) and W99 D9 (one release cut at
  the last phase) are the two precedents.

## 6. Exit code for a refusal of PowerShell 7

- The wrapper's exit table (header lines 20 to 39): 90 is "bad argument, invalid id, or an attempt to
  change something immutable"; no code names an unsupported host. The plan for the phase that fixes
  S0208 chooses one, if refusal is chosen.

## 7. Put to the operator

The shape of W102 (how many phases, which release), S0208's repair, S0205's fifth shape, S0211's
repair, and whether W102 needs other open work first. Question and answer below, with times.

Positive control: section 1's grep matched nine lines in three files, so a `pwsh` call would have
shown; section 3's control printed a path length of 28 where the moved folder printed nothing.

### Q1 - the shape of W102 (put 2026-12-08T09:40:02-05:00)

> # 🔶 How W102 fixes the six defects
>
> **This decides how the six fixes are split into sessions, whether keel ships a new release for them, and how three of them are repaired.**
>
> W102 fixes six defects in keel that this morning's triage confirmed.
>
> Three are in the repo's own scripts, which only matter when keel is developed in this folder:
> - The plugins gate, the check that stops a session changing keel's plugin files before it has read the design charter, misses five kinds of shell write.
> - The commit check misreads a parameter list written on one line and raises false refusals.
> - Ten test suites can leave a stray cache folder in the working folder.
>
> Three are in the state tool, which ships to every machine that installs keel:
> - Run under PowerShell 7, it rewrites times already stored in shared progress files.
> - It tells you an issue is "still OPEN on GitHub" without asking GitHub.
> - Once a phase names a repo, nothing can clear it.
>
> Nothing here is irreversible. Approving this registers the phases, and a later re-plan can change them. The release itself comes to you separately, at its own gate, before it goes out.
>
> ## The plan I propose
>
> > ✅ **A - Two sessions, one release, these repairs:**
> >
> > - **W102.1, the three script fixes, no release.** The scripts aren't part of what users install, so nothing ships.
> > - **W102.2, the three state-tool fixes, then one release:** keel-workflow 0.92.0, marketplace 0.100.0. I haven't checked whether the release script copes with a three-digit version number; W102.2 checks it.
> > - **PowerShell 7:** the state tool refuses to run under PowerShell 7 and names `powershell.exe`, the Windows PowerShell 5.1 it is written for. I checked: nothing in keel (its hooks, its GitHub checks, its test suites) runs it under PowerShell 7. The cost: a session that calls it straight from a PowerShell 7 prompt gets stopped. Today that call works, and quietly rewrites stored times.
> > - **The plugins gate:** close four of the five gaps, and keep one allowed on purpose. An earlier choice lets through a `patch` command that follows an ordinary word and has no flag (`sudo patch plugins/a`), so that a sentence mentioning "the patch" next to a plugin path isn't refused. The gate's test file says so and keeps a test case in place for it. This repository doesn't record who made that choice, because it predates the repository's history. Keeping it costs one form of write: it still gets past the gate without the charter being read.
> > - **The "still OPEN" message:** reworded to say this command didn't close the issue. No new call to GitHub.
> > - **Nothing else first:** none of the other open work needs to finish before W102. That covers the dashboard investigation, keel from a second machine, archiving the old records and the skill-text rules.
>
> **B - The same, but repair PowerShell 7 instead of refusing it.** Times are read as text where PowerShell 7 supports that, and only older PowerShell 7 versions are refused. Version 7.6 on this machine supports it; I haven't checked older versions. This is more code and a mixed rule, but a direct call from PowerShell 7 keeps working.
>
> **C - The same, but close the fifth gate gap too.** The gate is narrowed so that `sudo patch plugins/a` is refused but a sentence that mentions a patch still gets through. This reverses the earlier choice above, needs a narrower rule designed and tested, and risks new false refusals.
>
> You can also change any single item on its own: three sessions instead of two, the message asking GitHub, or no release. Say which.
>
> ## Why I recommend A
>
> The state tool's header already says it's written for Windows PowerShell 5.1. Refusing PowerShell 7 makes the tool enforce what it already says, guards against the other differences between the two versions too, and breaks no keel workflow. Keeping the patch exception holds an earlier, deliberate tradeoff in place, and the four gaps it closes are the common ways of editing a file in place. Splitting the sessions into scripts and state tool matches what ships and what doesn't.
>
> **Reply however you like:** accept A, pick B or C, change any item, or ask about any of it.

**Answer** (given 2026-12-08T09:44:14-05:00): "proceed with recommendation" - option A: two phases, W102.1 the three script fixes with no release, W102.2 the three state-tool fixes and one release (keel-workflow 0.92.0, marketplace 0.100.0); the state tool refuses PowerShell 7 naming powershell.exe; four of the five gate gaps closed and the flagless patch after an ordinary word kept allowed; the "still OPEN" line reworded with no GitHub call; no need on other open work.
