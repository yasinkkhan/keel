# W98.3 - investigation

## What the plan needs that grounding did not settle

1. **Can sections 7 (staged limb) and 13 move into functions without changing what an ordinary run
   does?** Every variable they use is read only inside them. Measured with `grep -n -o -i -E
   '[$]<name>([^A-Za-z0-9_]|$)' scripts/check-suite-docs.ps1 | cut -d: -f1 | sort -un` for each of
   their variables: `staged` 1061-1075, `pluginChanges` 1062-1069, `touchedPlugins` 1069-1070,
   `manifestRel` 1071-1073, `tp` 1070-1076 (all inside section 7's limb, 1059-1080); `eolPaths`,
   `eolScope`, `eolPins`, `eolChecked`, `eolSkipped`, `full`, `pin`, `cr`, `lf`, `crlf`, `nul` all
   within 1655-1718 (section 13); `bytes` also at 953-955 and `rel` also at 950-1052, both in
   sections 4-6, which assign their own value before reading it. No line after 1718 reads any of
   them, so made function locals, nothing later changes. `Get-StagedFiles` is called at 1061 and
   1659 only; `Get-EolPinSet` at 1670 only.

2. **What git prints for a non-ASCII name, and what PowerShell 5.1 then holds.** A probe
   (`scratchpad/probe1.ps1`, run from Git Bash through `powershell.exe -NoProfile`, console encoding
   `IBM437`) in a scratch repo with `GIT_CONFIG_NOSYSTEM=1`, an empty `GIT_CONFIG_GLOBAL`,
   `.gitattributes` `*.md text eol=lf` and `café.md` staged (the name built from `[char]0xE9`):
   - `git diff --cached --name-only`, default: `"caf\303\251.md"` - the quoted form the staged limb
     and section 13 hold today.
   - `git -c core.quotePath=false diff --cached --name-only`, decoded at the default code page: a
     string of length 8 - the UTF-8 bytes read as two IBM437 characters, not the file's name.
   - the same with `[Console]::OutputEncoding` set to UTF-8 without a BOM around the call: length 7,
     `-ceq` the name built in the script: `True`.
   - `git -c core.quotePath=false check-attr eol -- <name>` under the same encoding: `café.md: eol:
     lf`, so `Get-EolPinSet` resolves the pin once it holds the real name and decodes as UTF-8.
   So both halves are needed - `core.quotePath=false` and UTF-8 decoding - which is what
   `Invoke-GitText` (lines 162-181) already does. `Get-StagedFiles`, section 13's `ls-files` and
   `Get-EolPinSet` go through it.

3. **Does a suite reading the validator child's output see the name as written?** The same probe ran
   a child `powershell.exe -File` that writes `name: café.md` and captured it: with the parent's
   encoding left at IBM437, `-ceq` the expected string: `True`; with the parent set to UTF-8 around the
   call: `True`. The child shares the console, and IBM437 holds `é`, so it round-trips. The suite sets
   UTF-8 around each child call as well, so a runner whose code page lacks the letter still matches;
   if the name ever came back changed, the row fails, which is the honest outcome. Not measured: the
   GitHub runner's console code page (its run answers it, W98.3-C8).

4. **How "the newest `v*` tag reachable from HEAD" and "HEAD's marketplace version has no tag" are
   read.** `git describe --tags --abbrev=0 --match 'v*' HEAD` printed `v0.98.0` here (grounding),
   the instrument `keel-release.ps1` already uses for the same notion; an unreleased version is one
   for which `git rev-parse -q --verify refs/tags/v<version>` finds nothing. The plugin's version at
   each ref is read with `git show <ref>:plugins/<name>/.claude-plugin/plugin.json`, the same reading
   `CONTRIBUTING.md` line 38 gives a person. In this repo today each plugin's version at HEAD equals
   its version at `v0.98.0` (grounding), and HEAD's version `0.98.0` is tagged, so the new rule
   changes no outcome here until a release is bumped and not yet cut.

## Questions resolved without asking (logged with `open-question`)

- Does "needs no manifest staged again" lift the marketplace requirement (line 1076) as well as the
  plugin's own `plugin.json` (line 1073)? Yes: W98.3-C1 row (b) requires "no problem, exit 0", which
  the marketplace problem alone would break, and D5 says "no manifest". Both are lifted together, and
  only together.
- A plugin with no `plugin.json` at the tag (added since the release): its version at HEAD differs
  from its version at the tag (none), so it reads as bumped since the release, as D5's words say. A
  plugin with no `plugin.json` at HEAD (added in this commit) has no version to compare and keeps
  today's rule.
- `-VersionBumpOnly` without `-CommitGate`: the staged limb runs only at the commit gate, so the
  switch alone adds a problem saying so, rather than printing a verdict for a check that did not
  run (a silent skip reads as clean).

## Positive control

Positive control: the probe's default `git diff --cached --name-only` printed the quoted
`"caf\303\251.md"`, so the same instrument that printed the bare `café.md` under
`core.quotePath=false` does show the broken form when it is there; and the length-8 reading at the
default code page against length 7 under UTF-8 shows the decoding half discriminates too. For item 1,
`bytes` and `rel` returned lines outside the two sections (953-955, 950-1052), so the per-variable
search does find a use outside a section when there is one.
