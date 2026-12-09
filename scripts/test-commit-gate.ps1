<#
    test-commit-gate.ps1 - the verification suite for three limbs of check-suite-docs.ps1: section
    7's staged limb (a plugin change carries CHANGELOG.md and a version bump), section 13 (line
    terminators match the pin git resolves) and section 6 (no local is named like a parameter).

    WHAT IT COVERS. Each row stages or writes one change in a scratch repository and runs a copy of
    the validator on it, asserting the exit code and whole printed lines of the section's own text:

      - the version bump is measured from the last release. With HEAD's marketplace version tagged
        (released), a plugin change with no manifest staged is refused; with it untagged and the
        plugin's version at HEAD differing from its version at the newest v* tag reachable from
        HEAD, the same change passes with CHANGELOG.md staged, is refused without CHANGELOG.md, and
        is refused for a plugin not bumped since the tag; with no v* tag reachable it is refused, as
        the rule always was; a plugin added since the tag counts as bumped; and a plugin bumped
        after a release whose marketplace version is still the tagged one owes a bump
      - a staged file under plugins/ whose name holds an accented letter is seen as a plugin file
      - section 13 checks a file whose name holds an accented letter, staged at -CommitGate and
        tracked without it, and names it as written; the same with an ASCII name is the name control
      - section 6 reads a one-line param block as itself, so a later array whose closing
        parenthesis stands at column 0 does not make the lines above it parameters; still refuses
        a shadowing assignment after a one-line or a multi-line block, and one whose value starts
        on the next line; refuses a script git tracks that does not parse, while counting and
        skipping the same script untracked; and does not read a tracked .ps1xml

    HOW ITS ROWS ARE NAMED. "The old rules" are section 7's staged limb and section 13 as they
    stood before the release rule and the name handling, and section 6 as it stood before it read
    parameters from the parser (a pattern from a line-leading param( to the next line starting
    with a closing parenthesis), reached through the same switches. The validator from before
    -VersionBumpOnly and -LineEndingsOnly existed does not refuse them: its param block declares
    neither and takes an unknown switch without complaint, so it runs every one of its sections,
    which in the scratch repository refuse on problems no row is about. Against it, when this suite
    was written, 18 of the 26 rows failed and 8 passed - the harness scratch-home row, four KEEP-
    rows and the three NAME- rows, refusal rows whose problem lines that whole run prints too - so a
    run against that validator does not tell the rows apart, and the old rules are the comparison.
      CASE-     its verdict differs under the old rules; it must fail there
      CONTROL-  the same input as one CASE- row with the one thing changed that flips the verdict;
                each pair is emitted by one helper with a DIFFER- row asserting their exit codes
                differ (one zero, one not)
      KEEP-     behaviour the repair must not change; it passes under the old rules too
      NAME-     a CASE- row's input with an ASCII name; it shares the case's verdict
      HARNESS-  the suite reaches the mechanism

    WHICH ROWS EACH LIMB OWNS. A scratch copy of the validator with one limb undone, run with
    -AgainstValidator, failed these rows and no others when this suite was written:
      the release baseline always none   CASE-unreleased-bumped-plugin-change-passes, its CONTROL-
                                         and DIFFER- rows, CASE-unreleased-accented-plugin-file-seen-
                                         passes, CASE-unreleased-plugin-new-since-release-passes
      Get-StagedFiles without the name   CASE-released-accented-plugin-file-refused and its DIFFER-,
      handling                           CASE-unreleased-accented-plugin-file-seen-passes, and the
                                         CASE-, CONTROL- and DIFFER- rows of staged-accented-crlf
      section 13's tracked list without  the CASE-, CONTROL- and DIFFER- rows of tracked-accented-crlf
      the name handling
      Get-EolPinSet without the name     the CASE-, CONTROL- and DIFFER- rows of staged-accented-crlf
      handling                           and of tracked-accented-crlf
      the tag test removed               KEEP-released-version-plugin-differs-refused and
                                         CASE-released-accented-plugin-file-refused (its released ran
                                         line)
    The four name and baseline limbs undone together, with the version-bump ran line removed, are
    the old rules: every CASE- row failed, and every KEEP-, NAME- and HARNESS- row passed.
      section 6's body put back as it   the CASE-, CONTROL- and DIFFER- rows of oneline-param and
      stood before the parser           of tracked-unparsable, and the CASE- and DIFFER- rows of
                                        value-next-line; HARNESS-param-shadow-copy-runs,
                                        KEEP-multiline-param-shadow-refused and
                                        CONTROL-value-next-line-other-passes passed
      section 6's line pattern alone    CASE-value-next-line-shadow-refused and its DIFFER- row
      put back, needing a character
      after the =
      section 6's .ps1 extension test   KEEP-tracked-ps1xml-not-read
      removed

    WHAT IT DOES NOT COVER. An annotated tag (the fixture's tags are lightweight); a v* tag that is
    not on HEAD's history; a name git still quotes with core.quotePath=false (one holding a quote, a
    backslash or a control character); section 7's changelog limbs 7a, 7b and 7c; and -PushGate,
    which takes section 13's tracked path exactly as a run without -CommitGate does.

    HOW IT REACHES THE SECTIONS ALONE. The suite copies the validator into <scratch>\repo\scripts\
    (untracked, so neither list holds it) and runs that copy with -VersionBumpOnly (always with
    -CommitGate), -LineEndingsOnly or -ParamShadowOnly, each of which runs its section and the
    verdict only.
    -AgainstValidator <path> runs the same rows against another copy.

    A DECLARED COUPLING to the validator's wording: every row matches whole lines the validator
    prints, "  FAIL  " or "  ran   " and the section's own text, built here word for word, or the
    problem count; HARNESS-param-shadow-copy-runs matches the start of section 6's ran line. A change
    to that wording fails the rows that read it, which is the point: it is found, not read as clean.

    ISOLATION, VERIFIED BEFORE ANYTHING IS WRITTEN. The scratch root must resolve inside the system
    temp directory. USERPROFILE and HOME point at a home inside it, GIT_CONFIG_GLOBAL at an empty
    file there and GIT_CONFIG_NOSYSTEM is set, so no real git configuration (core.quotePath among
    it) reaches a row; the git variables a hook may export are cleared; a fake gh first on PATH
    exits 99 if anything calls it; and the suite refuses to run unless git resolves the scratch
    repository as its own top level. A harness row then proves the fixture's writes landed there.

    THE ACCENTED NAME IS BUILT AT RUN TIME from [char]0xE9, so this file stays ASCII. Each child
    call sets the console's output encoding to UTF-8 and restores it after, so the name the
    validator prints is read back as written.

    IT PRINTS NO PATH. Section 28 copies this suite's output into the validator's notes on a
    failure, and the scratch paths sit under the temp folder. A failure line carries the row name,
    the exit code and the validator lines it looked for.

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-commit-gate.ps1
      ... -AgainstValidator <path>   run the rows against another validator file
      ... -List                      print every row, passing ones included

    Exit 0 = every row behaved. Exit 1 = at least one did not.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [string]$AgainstValidator = '',
    [switch]$Quiet,
    [switch]$List
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# A child powershell.exe analyses every module again when it starts unless the module analysis
# cache it reads was saved whole, and a child that exits soon after its lookups saves none or
# only part of it: about 24 seconds a start on GitHub's runner, which lists 264 modules. So once
# per cache path, before any other child reads it, one child runs a few lookups and then waits
# 15 seconds, which saves the cache whole. Call it just after pointing
# $env:PSModuleAnalysisCachePath into the scratch root; it creates the cache file's folder first.
$script:CgModuleCacheWarmed = ''
function Initialize-ScratchModuleCache {
    if ($script:CgModuleCacheWarmed -eq $env:PSModuleAnalysisCachePath) { return }
    $script:CgModuleCacheWarmed = $env:PSModuleAnalysisCachePath
    New-Item -ItemType Directory -Path (Split-Path -Parent $env:PSModuleAnalysisCachePath) -Force | Out-Null
    & (Join-Path $PSHOME 'powershell.exe') -NoProfile -Command 'Get-Command Missing-CommandXyz -ErrorAction SilentlyContinue | Out-Null; ConvertTo-Json @{a=1} | Out-Null; Get-FileHash -Path $PSHOME\powershell.exe | Out-Null; Start-Sleep -Seconds 15' | Out-Null
}

# Every local in this file is Cg-prefixed, so none can collide with a parameter name.
$CgRepoRoot  = Split-Path -Parent $PSScriptRoot
$CgValidator = Join-Path $CgRepoRoot 'scripts\check-suite-docs.ps1'
if (-not [string]::IsNullOrWhiteSpace($AgainstValidator)) {
    $CgValidator = (Resolve-Path -LiteralPath $AgainstValidator).Path
}

$script:CgResults = @()

# Adds to a script-scope list and returns nothing.
function Add-Result {
    param([string]$CgName, [bool]$CgOk, [string]$CgWhy)
    $script:CgResults += [pscustomobject]@{ Name = $CgName; Ok = $CgOk; Why = $CgWhy }
}

# Every native call sets Continue and lets the EXIT CODE decide: git writes some success text to
# stderr, and under 'Stop' that would throw.
function Invoke-CgGit {
    param([string[]]$CgGitArgs)
    $CgPrev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $null = & git -C $script:CgRepo @CgGitArgs 2>$null
        $CgGitCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $CgPrev }
    if ($CgGitCode -ne 0) { throw "fixture: git $($CgGitArgs[0]) failed (exit $CgGitCode)" }
}

# Runs the validator copy with the given switches. Code -1 means it never reported an exit code.
function Invoke-CgCheck {
    param([string[]]$CgSwitches)
    $CgPrev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $CgEnc = $null
    try { $CgEnc = [Console]::OutputEncoding; [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { $CgEnc = $null }
    $CgLines = @()
    $CgCode = -1
    try {
        $CgLines = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script:CgCopy @CgSwitches 2>&1 |
                     ForEach-Object { $_.ToString() })
        $CgCode = $LASTEXITCODE
    }
    finally {
        if ($null -ne $CgEnc) { try { [Console]::OutputEncoding = $CgEnc } catch { } }
        $ErrorActionPreference = $CgPrev
    }
    return [pscustomobject]@{ Code = $CgCode; Lines = $CgLines }
}

function Test-CgHas {
    param($CgR, [string]$CgLine)
    foreach ($CgEach in @($CgR.Lines)) {
        if ([string]$CgEach -ceq $CgLine) { return $true }
    }
    return $false
}

# True when a line the validator printed starts with the given text, compared case-sensitively.
# For a row that must hold under the old rules too, where the rest of the line differs.
function Test-CgHasPrefix {
    param($CgR, [string]$CgPrefix)
    foreach ($CgEach in @($CgR.Lines)) {
        if (([string]$CgEach).StartsWith($CgPrefix, [System.StringComparison]::Ordinal)) { return $true }
    }
    return $false
}

# One row's verdict: the exit code (0, or the validator's 1 for problems found), every wanted line
# present and every unwanted line absent. A zero exit also wants the validator's 'clean' line.
function Measure-CgRow {
    param($CgR, [bool]$CgWantZero, [string[]]$CgWanted, [string[]]$CgUnwanted)
    $CgAllWanted = @($CgWanted)
    if ($CgWantZero) { $CgAllWanted += '  clean' }
    $CgMissing = @()
    foreach ($CgW in $CgAllWanted) { if (-not (Test-CgHas $CgR $CgW)) { $CgMissing += $CgW.Trim() } }
    $CgFound = @()
    foreach ($CgU in @($CgUnwanted)) { if (Test-CgHas $CgR $CgU) { $CgFound += $CgU.Trim() } }
    $CgCodeOk = $false
    if ($CgWantZero) { $CgCodeOk = ($CgR.Code -eq 0) } else { $CgCodeOk = ($CgR.Code -eq 1) }
    $CgWantText = '1'
    if ($CgWantZero) { $CgWantText = '0' }
    $CgWhy = "exit $($CgR.Code), wanted $CgWantText"
    if ($CgMissing.Count -gt 0) { $CgWhy += '; missing: ' + ($CgMissing -join ' | ') }
    if ($CgFound.Count -gt 0)   { $CgWhy += '; present but unwanted: ' + ($CgFound -join ' | ') }
    return [pscustomobject]@{ Ok = ($CgCodeOk -and $CgMissing.Count -eq 0 -and $CgFound.Count -eq 0); Why = $CgWhy; Code = $CgR.Code }
}

# A CASE- row, its CONTROL- row and the DIFFER- row asserting their exit codes differ, together.
function Add-CgPair {
    param([string]$CgCase, $CgCaseRow, [string]$CgControl, $CgControlRow)
    Add-Result $CgCase $CgCaseRow.Ok $CgCaseRow.Why
    Add-Result $CgControl $CgControlRow.Ok $CgControlRow.Why
    $CgDiffer = (($CgCaseRow.Code -eq 0) -ne ($CgControlRow.Code -eq 0)) -and ($CgCaseRow.Code -ne -1) -and ($CgControlRow.Code -ne -1)
    Add-Result ('DIFFER-' + $CgCase.Substring(5)) $CgDiffer "case exit $($CgCaseRow.Code), control exit $($CgControlRow.Code), wanted one zero and one not"
}

function Set-CgFile {
    param([string]$CgName, [string]$CgContent)
    $CgFull = Join-Path $script:CgRepo $CgName
    $CgDir = Split-Path -Parent $CgFull
    if (-not (Test-Path -LiteralPath $CgDir)) { New-Item -ItemType Directory -Path $CgDir -Force | Out-Null }
    [System.IO.File]::WriteAllText($CgFull, $CgContent, (New-Object System.Text.UTF8Encoding($false)))
}

function Remove-CgFile {
    param([string]$CgName)
    $CgFull = Join-Path $script:CgRepo $CgName
    if (Test-Path -LiteralPath $CgFull) { Remove-Item -LiteralPath $CgFull -Recurse -Force }
}

function Set-CgManifest {
    param([string]$CgPlugin, [string]$CgVersion)
    Set-CgFile "plugins/$CgPlugin/.claude-plugin/plugin.json" "{`n  `"name`": `"$CgPlugin`",`n  `"version`": `"$CgVersion`"`n}`n"
}

# The marketplace manifest: its own version and each plugin's, given as name=version pairs.
function Set-CgMarket {
    param([string]$CgVersion, [string[]]$CgPlugins)
    $CgEntries = @()
    foreach ($CgPair in $CgPlugins) {
        $CgBits = $CgPair.Split('=')
        $CgEntries += "    { `"name`": `"$($CgBits[0])`", `"version`": `"$($CgBits[1])`" }"
    }
    Set-CgFile '.claude-plugin/marketplace.json' ("{`n  `"name`": `"scratch`",`n  `"version`": `"$CgVersion`",`n  `"plugins`": [`n" + ($CgEntries -join ",`n") + "`n  ]`n}`n")
}

# Back to a named state: the index and every tracked file. Untracked files a row created are
# removed by that row, because git clean would also remove the validator copy.
function Reset-CgRepo {
    param([string]$CgTo)
    Invoke-CgGit @('reset', '-q', '--hard', $CgTo)
}

# ---------------------------------------------------------------------------
# The rows
# ---------------------------------------------------------------------------
function Invoke-Cases {
    $CgAcc = 'caf' + [string][char]0xE9 + '.md'
    $CgAscii = 'cafe.md'
    $CgBump = '-VersionBumpOnly'
    $CgGate = '-CommitGate'
    $CgEol = '-LineEndingsOnly'

    # The section's own text, word for word (see the coupling in the header).
    $CgBumpLine   = { param($n) "  FAIL  plugins/$n changed but plugins/$n/.claude-plugin/plugin.json is not staged. Every plugin change carries a version bump." }
    $CgMarketLine = { param($n) "  FAIL  plugins/$n changed but .claude-plugin/marketplace.json is not staged. The version lives in both." }
    $CgLogLine    = '  FAIL  plugins/** is staged but CHANGELOG.md is not. Docs move with the change.'
    $CgStagedRan  = { param($n, $m) "  ran   staged: $n path(s) staged, $m of them under plugins/" }
    $CgReleased   = "  ran   version bump: HEAD's marketplace version 1.0.0 is tagged v1.0.0 (released), so each changed plugin owes a bump"
    $CgMeasured   = { param($v, $list) "  ran   version bump: HEAD's marketplace version $v is not tagged; measured from v1.0.0, bumped since it and owing no manifest again: $list" }
    $CgNoTag      = "  ran   version bump: HEAD's marketplace version 1.1.0 is not tagged and no v* tag is reachable from HEAD, so each changed plugin owes a bump"
    $CgEolLine    = { param($n) "  FAIL  $n is pinned eol=lf and carries 2 carriage return(s) in the working tree. git normalises on read, so git status and git diff are both silent - repair it rather than committing a tree that differs from what the repo checks out." }
    $CgEolRan     = { param($c, $scope, $s) "  ran   line endings: $c $scope file(s) with an eol pin checked against it, $s skipped as unpinned, absent or binary" }
    $CgLf   = "line one`nline two`n"
    $CgCrlf = "line one`r`nline two`r`n"

    # --- the base: a released marketplace, tagged v1.0.0 -----------------------
    $script:CgTracked = @('.gitattributes', '.claude-plugin/marketplace.json', 'CHANGELOG.md', 'README.md',
                          'plugins/keel-a/.claude-plugin/plugin.json', 'plugins/keel-a/notes.md',
                          'plugins/keel-b/.claude-plugin/plugin.json', 'plugins/keel-b/notes.md')
    Set-CgFile '.gitattributes' "*.md text eol=lf`n*.json text eol=lf`n"
    Set-CgMarket '1.0.0' @('keel-a=0.1.0', 'keel-b=0.1.0')
    Set-CgFile 'CHANGELOG.md' "# changelog`n`n## marketplace 1.0.0`n"
    Set-CgFile 'README.md' "# readme`n"
    foreach ($CgP in @('keel-a', 'keel-b')) {
        Set-CgManifest $CgP '0.1.0'
        Set-CgFile "plugins/$CgP/notes.md" "# $CgP`n"
    }
    Invoke-CgGit (@('add', '--') + $script:CgTracked)
    Invoke-CgGit @('commit', '-q', '-m', 'release 1.0.0')
    Invoke-CgGit @('tag', 'v1.0.0')
    Invoke-CgGit @('branch', 'cg-released')

    # The pinned files among the tracked ones, counted from the list rather than written down.
    $CgPinned = @($script:CgTracked | Where-Object { $_ -like '*.md' -or $_ -like '*.json' }).Count
    $CgUnpinned = $script:CgTracked.Count - $CgPinned

    # --- HARNESS: the fixture's writes landed in the scratch home ----------------
    $CgPrev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $CgBaseSha = (@(& git -C $script:CgRepo rev-parse HEAD 2>$null) -join '').Trim()
    $null = & git -C $CgRepoRoot cat-file -e "$CgBaseSha^{commit}" 2>$null
    $CgInReal = $LASTEXITCODE
    $ErrorActionPreference = $CgPrev
    $CgHomeFull = (Get-Item -LiteralPath $env:USERPROFILE).FullName.TrimEnd('\', '/')
    $CgSep = [string][System.IO.Path]::DirectorySeparatorChar
    $CgUnder = $CgHomeFull.StartsWith("$($script:CgRootFull)$CgSep", [System.StringComparison]::OrdinalIgnoreCase)
    $CgMarketOnDisk = Test-Path -LiteralPath (Join-Path $script:CgRepo '.claude-plugin\marketplace.json') -PathType Leaf
    Add-Result 'HARNESS-scratch-writes-land-in-scratch-home' (($CgBaseSha -match '^[0-9a-f]{40}$') -and ($CgInReal -ne 0) -and $CgUnder -and $CgMarketOnDisk) `
               "base commit read: $($CgBaseSha -match '^[0-9a-f]{40}$'), absent from this repository: $($CgInReal -ne 0), USERPROFILE under the scratch root: $CgUnder, fixture file in the scratch repo: $CgMarketOnDisk"

    # --- HARNESS: each copy reaches its section ----------------------------------
    Set-CgFile 'README.md' "# readme`nchanged`n"
    Invoke-CgGit @('add', '--', 'README.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $true @((& $CgStagedRan 1 0)) @()
    Add-Result 'HARNESS-version-bump-copy-runs' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'

    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgEol)) $true @((& $CgEolRan $CgPinned 'tracked' $CgUnpinned)) @()
    Add-Result 'HARNESS-line-endings-copy-runs' $CgRow.Ok $CgRow.Why

    # --- released: HEAD's marketplace version is tagged ---------------------------
    Set-CgFile 'plugins/keel-a/notes.md' "# keel-a`nchanged`n"
    Set-CgFile 'CHANGELOG.md' "# changelog`n`nan entry`n`n## marketplace 1.0.0`n"
    Invoke-CgGit @('add', '--', 'plugins/keel-a/notes.md', 'CHANGELOG.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $false @((& $CgBumpLine 'keel-a'), (& $CgMarketLine 'keel-a')) @($CgLogLine)
    Add-Result 'KEEP-released-plugin-change-refused' $CgRow.Ok $CgRow.Why

    Set-CgManifest 'keel-a' '0.2.0'
    Set-CgMarket '1.1.0' @('keel-a=0.2.0', 'keel-b=0.1.0')
    Invoke-CgGit @('add', '--', 'plugins/keel-a/.claude-plugin/plugin.json', '.claude-plugin/marketplace.json')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $true @() @()
    Add-Result 'KEEP-released-bump-staged-passes' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'

    # An accented name under plugins/: refused with no bump, passing with both manifests staged.
    Set-CgFile "plugins/keel-a/$CgAcc" $CgLf
    Set-CgFile 'CHANGELOG.md' "# changelog`n`nan entry`n`n## marketplace 1.0.0`n"
    Invoke-CgGit @('add', '--', "plugins/keel-a/$CgAcc", 'CHANGELOG.md')
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $false @((& $CgBumpLine 'keel-a'), (& $CgMarketLine 'keel-a'), (& $CgStagedRan 2 1), $CgReleased) @()
    Set-CgManifest 'keel-a' '0.2.0'
    Set-CgMarket '1.1.0' @('keel-a=0.2.0', 'keel-b=0.1.0')
    Invoke-CgGit @('add', '--', 'plugins/keel-a/.claude-plugin/plugin.json', '.claude-plugin/marketplace.json')
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $true @() @()
    Add-CgPair 'CASE-released-accented-plugin-file-refused' $CgCase 'CONTROL-released-accented-plugin-file-bump-staged-passes' $CgCtl
    Reset-CgRepo 'cg-released'
    Remove-CgFile "plugins/keel-a/$CgAcc"

    Set-CgFile "plugins/keel-a/$CgAscii" $CgLf
    Set-CgFile 'CHANGELOG.md' "# changelog`n`nan entry`n`n## marketplace 1.0.0`n"
    Invoke-CgGit @('add', '--', "plugins/keel-a/$CgAscii", 'CHANGELOG.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $false @((& $CgBumpLine 'keel-a'), (& $CgMarketLine 'keel-a'), (& $CgStagedRan 2 1)) @()
    Add-Result 'NAME-released-ascii-plugin-file-refused' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'
    Remove-CgFile "plugins/keel-a/$CgAscii"

    # A plugin bumped after the release while the marketplace version stays the tagged one.
    Set-CgManifest 'keel-a' '0.2.0'
    Set-CgMarket '1.0.0' @('keel-a=0.2.0', 'keel-b=0.1.0')
    Invoke-CgGit @('add', '--', 'plugins/keel-a/.claude-plugin/plugin.json', '.claude-plugin/marketplace.json')
    Invoke-CgGit @('commit', '-q', '-m', 'bump keel-a under the tagged version')
    Set-CgFile 'plugins/keel-a/notes.md' "# keel-a`nchanged`n"
    Set-CgFile 'CHANGELOG.md' "# changelog`n`nan entry`n`n## marketplace 1.0.0`n"
    Invoke-CgGit @('add', '--', 'plugins/keel-a/notes.md', 'CHANGELOG.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $false @((& $CgBumpLine 'keel-a'), (& $CgMarketLine 'keel-a')) @()
    Add-Result 'KEEP-released-version-plugin-differs-refused' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'

    # --- unreleased: keel-a bumped since v1.0.0, marketplace 1.1.0 untagged --------
    Set-CgManifest 'keel-a' '0.2.0'
    Set-CgMarket '1.1.0' @('keel-a=0.2.0', 'keel-b=0.1.0')
    Set-CgFile 'CHANGELOG.md' "# changelog`n`n## marketplace 1.1.0`n`n## marketplace 1.0.0`n"
    Invoke-CgGit @('add', '--', 'plugins/keel-a/.claude-plugin/plugin.json', '.claude-plugin/marketplace.json', 'CHANGELOG.md')
    Invoke-CgGit @('commit', '-q', '-m', 'bump keel-a for 1.1.0')
    Invoke-CgGit @('branch', 'cg-bumped')
    $CgLogChanged = "# changelog`n`n## marketplace 1.1.0`n`nmore`n`n## marketplace 1.0.0`n"

    Set-CgFile 'plugins/keel-a/notes.md' "# keel-a`nchanged`n"
    Set-CgFile 'CHANGELOG.md' $CgLogChanged
    Invoke-CgGit @('add', '--', 'plugins/keel-a/notes.md', 'CHANGELOG.md')
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $true @((& $CgMeasured '1.1.0' 'keel-a')) @()
    Reset-CgRepo 'cg-bumped'
    Set-CgFile 'plugins/keel-b/notes.md' "# keel-b`nchanged`n"
    Set-CgFile 'CHANGELOG.md' $CgLogChanged
    Invoke-CgGit @('add', '--', 'plugins/keel-b/notes.md', 'CHANGELOG.md')
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $false @((& $CgBumpLine 'keel-b'), (& $CgMarketLine 'keel-b'), (& $CgMeasured '1.1.0' 'none')) @((& $CgBumpLine 'keel-a'), (& $CgMarketLine 'keel-a'))
    Add-CgPair 'CASE-unreleased-bumped-plugin-change-passes' $CgCase 'CONTROL-unreleased-unbumped-plugin-refused' $CgCtl
    Reset-CgRepo 'cg-bumped'

    Set-CgFile 'plugins/keel-a/notes.md' "# keel-a`nchanged`n"
    Invoke-CgGit @('add', '--', 'plugins/keel-a/notes.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $false @($CgLogLine) @()
    Add-Result 'KEEP-unreleased-no-changelog-refused' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-bumped'

    Invoke-CgGit @('tag', '-d', 'v1.0.0')
    Set-CgFile 'plugins/keel-a/notes.md' "# keel-a`nchanged`n"
    Set-CgFile 'CHANGELOG.md' $CgLogChanged
    Invoke-CgGit @('add', '--', 'plugins/keel-a/notes.md', 'CHANGELOG.md')
    $CgNoTagRun = Invoke-CgCheck @($CgGate, $CgBump)
    $CgRow = Measure-CgRow $CgNoTagRun $false @((& $CgBumpLine 'keel-a'), (& $CgMarketLine 'keel-a')) @()
    Add-Result 'KEEP-no-tag-reachable-refused' $CgRow.Ok $CgRow.Why
    # The same run's ran line, which the old rules never printed: a row of its own, so the KEEP-
    # row above asserts only what the old rules print too.
    $CgRow = Measure-CgRow $CgNoTagRun $false @($CgNoTag) @()
    Add-Result 'CASE-no-tag-reachable-says-why' $CgRow.Ok $CgRow.Why
    Invoke-CgGit @('tag', 'v1.0.0', 'cg-released')
    Reset-CgRepo 'cg-bumped'

    Set-CgFile "plugins/keel-a/$CgAcc" $CgLf
    Set-CgFile 'CHANGELOG.md' $CgLogChanged
    Invoke-CgGit @('add', '--', "plugins/keel-a/$CgAcc", 'CHANGELOG.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $true @((& $CgStagedRan 2 1), (& $CgMeasured '1.1.0' 'keel-a')) @()
    Add-Result 'CASE-unreleased-accented-plugin-file-seen-passes' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-bumped'
    Remove-CgFile "plugins/keel-a/$CgAcc"

    # A plugin added since the release: no plugin.json at the tag.
    Set-CgManifest 'keel-c' '0.1.0'
    Set-CgFile 'plugins/keel-c/notes.md' "# keel-c`n"
    Set-CgMarket '1.1.0' @('keel-a=0.2.0', 'keel-b=0.1.0', 'keel-c=0.1.0')
    Invoke-CgGit @('add', '--', 'plugins/keel-c/.claude-plugin/plugin.json', 'plugins/keel-c/notes.md', '.claude-plugin/marketplace.json')
    Invoke-CgGit @('commit', '-q', '-m', 'add keel-c')
    Set-CgFile 'plugins/keel-c/notes.md' "# keel-c`nchanged`n"
    Set-CgFile 'CHANGELOG.md' $CgLogChanged
    Invoke-CgGit @('add', '--', 'plugins/keel-c/notes.md', 'CHANGELOG.md')
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgBump)) $true @((& $CgMeasured '1.1.0' 'keel-c')) @()
    Add-Result 'CASE-unreleased-plugin-new-since-release-passes' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'
    Remove-CgFile 'plugins/keel-c'

    # --- section 13: staged, at -CommitGate ----------------------------------------
    Set-CgFile $CgAcc $CgCrlf
    Invoke-CgGit @('add', '--', $CgAcc)
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgEol)) $false @((& $CgEolLine $CgAcc), (& $CgEolRan 1 'staged' 0)) @()
    Reset-CgRepo 'cg-released'
    Set-CgFile $CgAcc $CgLf
    Invoke-CgGit @('add', '--', $CgAcc)
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgEol)) $true @((& $CgEolRan 1 'staged' 0)) @()
    Add-CgPair 'CASE-staged-accented-crlf-refused' $CgCase 'CONTROL-staged-accented-lf-passes' $CgCtl
    Reset-CgRepo 'cg-released'
    Remove-CgFile $CgAcc

    Set-CgFile $CgAscii $CgCrlf
    Invoke-CgGit @('add', '--', $CgAscii)
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgGate, $CgEol)) $false @((& $CgEolLine $CgAscii), (& $CgEolRan 1 'staged' 0)) @()
    Add-Result 'NAME-staged-ascii-crlf-refused' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'
    Remove-CgFile $CgAscii

    # --- section 13: tracked, without -CommitGate -----------------------------------
    Set-CgFile $CgAcc $CgLf
    Set-CgFile $CgAscii $CgLf
    Invoke-CgGit @('add', '--', $CgAcc, $CgAscii)
    Invoke-CgGit @('commit', '-q', '-m', 'two names')
    $CgPinned2 = $CgPinned + 2

    Set-CgFile $CgAcc $CgCrlf
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgEol)) $false @((& $CgEolLine $CgAcc), (& $CgEolRan $CgPinned2 'tracked' $CgUnpinned)) @((& $CgEolLine $CgAscii))
    Set-CgFile $CgAcc $CgLf
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgEol)) $true @((& $CgEolRan $CgPinned2 'tracked' $CgUnpinned)) @()
    Add-CgPair 'CASE-tracked-accented-crlf-refused' $CgCase 'CONTROL-tracked-accented-lf-passes' $CgCtl

    Set-CgFile $CgAscii $CgCrlf
    # The problem line only: the tracked ran line also counts the accented file, which would make
    # this row read the name handling it exists to stand apart from.
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgEol)) $false @((& $CgEolLine $CgAscii)) @((& $CgEolLine $CgAcc))
    Add-Result 'NAME-tracked-ascii-crlf-refused' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'

    # --- section 6: parameter names from the parser ---------------------------------
    # Each fixture is scripts/x.ps1, which section 6 names with a backslash. The untracked
    # validator copy is the one other script it scans.
    $CgShadow = '-ParamShadowOnly'
    $CgShadowFile = 'scripts/x.ps1'
    $CgShadowRan  = { param($n, $s) "  ran   param shadowing: $n .ps1 file(s) with a param() block scanned, 0 records path(s) left alone, $s untracked file(s) that do not parse skipped" }
    $CgShadowLine = "  FAIL  scripts\x.ps1 line 7: assigns to `$repos, which is also the name of the parameter `$Repos. PowerShell variable names are case-insensitive, so this IS the parameter and its type constraint applies - an object assigned here is silently stringified. Rename the local."
    $CgParseLine  = "  FAIL  scripts\x.ps1 does not parse: the PowerShell parser reports 1 error(s), the first at line 1. Section 6 reads a script's parameters from the parser, so it cannot check this one; a script git tracks must parse."
    $CgOneProblem = '  1 problem(s).'

    # The copy reaches section 6. The start of the ran line only, so the row holds under the old
    # rules too: their ran line ends after the records count, and their pattern finds no param
    # block in the validator copy, in which no line starts with a closing parenthesis.
    $CgShadowRun = Invoke-CgCheck @($CgShadow)
    $CgRow = Measure-CgRow $CgShadowRun $true @() @()
    $CgPrefixOk = Test-CgHasPrefix $CgShadowRun '  ran   param shadowing: '
    Add-Result 'HARNESS-param-shadow-copy-runs' ($CgRow.Ok -and $CgPrefixOk) ($CgRow.Why + "; ran line printed: $CgPrefixOk")

    # A one-line param block followed by an array whose closing parenthesis stands at column 0.
    # Read as text, the block ran to that parenthesis and took $a and $list for parameters.
    $CgOneLine = "param([string]`$Repos)`n`$a = 1`n`$list = @(`n    'x'`n)`n`$list = 2`n"
    Set-CgFile $CgShadowFile $CgOneLine
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $true @((& $CgShadowRan 2 0)) @()
    Set-CgFile $CgShadowFile ($CgOneLine + "`$repos = 1`n")
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $false @($CgShadowLine, $CgOneProblem) @()
    Add-CgPair 'CASE-oneline-param-no-shadow-passes' $CgCase 'CONTROL-oneline-param-shadow-refused' $CgCtl
    Remove-CgFile $CgShadowFile

    # A multi-line block and a shadowing assignment: refused under the old rules and the new. The
    # problem count only, since the FAIL line's wording differs between them.
    Set-CgFile $CgShadowFile "param(`n    [string]`$Repos`n)`n`$repos = 1`n"
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $false @($CgOneProblem) @()
    Add-Result 'KEEP-multiline-param-shadow-refused' $CgRow.Ok $CgRow.Why
    Remove-CgFile $CgShadowFile

    # A shadowing assignment whose value starts on the next line, after a multi-line block, so
    # only the line pattern differs under the old rules, which needed a character after the =.
    # The control assigns another name; it asserts the exit code and the clean line only, so it
    # holds under the old rules too, whose ran line differs.
    $CgNextLine = "param(`n    [string]`$Repos`n)`n`$NAME =`n    1`n"
    Set-CgFile $CgShadowFile $CgNextLine.Replace('NAME', 'repos')
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $false @($CgShadowLine.Replace(' line 7: ', ' line 4: '), $CgOneProblem) @()
    Set-CgFile $CgShadowFile $CgNextLine.Replace('NAME', 'other')
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $true @() @()
    Add-CgPair 'CASE-value-next-line-shadow-refused' $CgCase 'CONTROL-value-next-line-other-passes' $CgCtl
    Remove-CgFile $CgShadowFile

    # A script that does not parse: refused when git tracks it, counted and skipped when not.
    Set-CgFile $CgShadowFile "param([string]`$Repos`n"
    Invoke-CgGit @('add', '--', $CgShadowFile)
    $CgCase = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $false @($CgParseLine, $CgOneProblem) @()
    Reset-CgRepo 'cg-released'
    Set-CgFile $CgShadowFile "param([string]`$Repos`n"
    $CgCtl = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $true @((& $CgShadowRan 1 1)) @()
    Add-CgPair 'CASE-tracked-unparsable-refused' $CgCase 'CONTROL-untracked-unparsable-skipped' $CgCtl
    Remove-CgFile $CgShadowFile

    # A tracked .ps1xml, which the *.ps1 filter can match through its short 8.3 name: it is not a
    # script, so section 6 must not read it. Its XML holds a script block left open, which the
    # parser reports as errors, so a section 6 that read it would refuse it as a script that does
    # not parse. The exit code and the clean line only, so the row holds under the old rules too,
    # which read it as text and found no param block.
    $CgXmlFile = 'scripts/x.ps1xml'
    Set-CgFile $CgXmlFile "<?xml version=`"1.0`"?>`n<Types><Type><Name>x</Name><Script>{ `$this.Name</Script></Type></Types>`n"
    Invoke-CgGit @('add', '--', $CgXmlFile)
    $CgRow = Measure-CgRow (Invoke-CgCheck @($CgShadow)) $true @() @()
    Add-Result 'KEEP-tracked-ps1xml-not-read' $CgRow.Ok $CgRow.Why
    Reset-CgRepo 'cg-released'
    Remove-CgFile $CgXmlFile
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $CgValidator -PathType Leaf)) {
    [Console]::Error.WriteLine("test-commit-gate: the validator file to test does not exist.")
    exit 1
}

# Variables a git hook may export would point every scratch git call at the repository being
# committed or pushed. Clear them for this process and its children.
foreach ($CgVar in @('GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_OBJECT_DIRECTORY',
                     'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_COMMON_DIR', 'GIT_PREFIX', 'GIT_NAMESPACE')) {
    Remove-Item -LiteralPath "Env:\$CgVar" -ErrorAction SilentlyContinue
}

$CgTempBase = [System.IO.Path]::GetTempPath()
$CgTempRoot = Join-Path $CgTempBase ("keel-commit-gate-suite-" + [System.Guid]::NewGuid().ToString('N').Substring(0, 12))

# The scratch root must resolve INSIDE the system temp directory before anything is written.
$CgTempBaseFull = (Get-Item -LiteralPath $CgTempBase).FullName.TrimEnd('\', '/')
New-Item -ItemType Directory -Path $CgTempRoot -Force | Out-Null
$script:CgRootFull = (Get-Item -LiteralPath $CgTempRoot).FullName.TrimEnd('\', '/')
if (-not $script:CgRootFull.StartsWith("$CgTempBaseFull$([System.IO.Path]::DirectorySeparatorChar)", [System.StringComparison]::OrdinalIgnoreCase)) {
    [Console]::Error.WriteLine("test-commit-gate: refusing to run - scratch root does not resolve inside the temp directory.")
    exit 1
}

$script:CgRepo = Join-Path $script:CgRootFull 'repo'
$script:CgCopy = Join-Path $script:CgRepo 'scripts\check-suite-docs.ps1'
$CgHome = Join-Path $script:CgRootFull 'home'
$CgBin  = Join-Path $script:CgRootFull 'bin'

$CgFailed = 0
try {
    New-Item -ItemType Directory -Path (Join-Path $script:CgRepo 'scripts') -Force | Out-Null
    New-Item -ItemType Directory -Path $CgHome -Force | Out-Null
    New-Item -ItemType Directory -Path $CgBin -Force | Out-Null

    # The real home, global and system git configuration stay out of every row.
    $CgGitConfig = Join-Path $CgHome '.gitconfig'
    [System.IO.File]::WriteAllText($CgGitConfig, '', (New-Object System.Text.UTF8Encoding($false)))
    # With the user folder moved, a child's module analysis cache goes to this file in the scratch
    # root; set before the move, so every child started after it inherits it.
    $env:PSModuleAnalysisCachePath = Join-Path $script:CgRootFull 'ModuleAnalysisCache'
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $CgHome
    $env:HOME = $CgHome
    $env:GIT_CONFIG_GLOBAL = $CgGitConfig
    $env:GIT_CONFIG_NOSYSTEM = '1'

    # No row calls gh; one that did would meet this, not the real one.
    [System.IO.File]::WriteAllText((Join-Path $CgBin 'gh.cmd'),
        "@echo test-commit-gate: gh was called, which no row may do 1>&2`r`n@exit /b 99`r`n",
        (New-Object System.Text.ASCIIEncoding))
    $env:PATH = "$CgBin;$($env:PATH)"

    $CgPrev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $null = & git -c init.defaultBranch=main init -q $script:CgRepo 2>$null
    $CgInit = $LASTEXITCODE
    $CgTop = @(& git -C $script:CgRepo rev-parse --show-toplevel 2>$null)
    $ErrorActionPreference = $CgPrev
    if ($CgInit -ne 0) { throw "fixture: git init failed (exit $CgInit)" }

    # Refuse unless git sees the scratch repository as its own top level. Compared on the unique
    # tail of the path, because TEMP can be spelled in a short 8.3 form git reports in its long form.
    $CgTail = ((Split-Path -Leaf $script:CgRootFull) + '/repo')
    $CgTopText = ''
    if ($CgTop.Count -gt 0) { $CgTopText = ([string]$CgTop[0]).Replace('\', '/').TrimEnd('/') }
    if (-not $CgTopText.EndsWith($CgTail, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "fixture: git does not resolve the scratch repository as its own top level - refusing to run any row"
    }

    Invoke-CgGit @('config', 'user.email', 'suite@example.invalid')
    Invoke-CgGit @('config', 'user.name', 'commit gate suite')
    Invoke-CgGit @('config', 'core.autocrlf', 'false')
    Copy-Item -LiteralPath $CgValidator -Destination $script:CgCopy -Force

    Invoke-Cases

    if (-not $Quiet) { Write-Output ''; Write-Output "== commit gate limbs: $([System.IO.Path]::GetFileName($CgValidator))" }

    $CgHarnessOk = $true
    foreach ($CgResult in @($script:CgResults)) {
        if (-not $CgResult.Ok) {
            $CgFailed++
            if (-not $Quiet) { Write-Output ("  FAIL  {0,-60} {1}" -f $CgResult.Name, $CgResult.Why) }
            if ($CgResult.Name.StartsWith('HARNESS-')) { $CgHarnessOk = $false }
        }
        elseif ($List) { Write-Output ("  ok    {0,-60} {1}" -f $CgResult.Name, $CgResult.Why) }
    }
    if (-not $CgHarnessOk) {
        Write-Output ''
        Write-Output '  HARNESS ROW FAILED: the suite is not reaching the mechanism, or not in its scratch home.'
        Write-Output '  No other row in this run means anything.'
    }
}
catch {
    # Our own throws start 'fixture:' and carry no path; anything else is reported by its type
    # only, since a PowerShell error message usually quotes a scratch path.
    $CgFailed++
    $CgWhyText = $_.Exception.GetType().Name
    if ($_.Exception.Message.StartsWith('fixture:')) { $CgWhyText = $_.Exception.Message }
    Write-Output ("  FAIL  the suite could not finish: {0}" -f $CgWhyText)
}
finally {
    if (Test-Path -LiteralPath $CgTempRoot) {
        try { Remove-Item -LiteralPath $CgTempRoot -Recurse -Force -ErrorAction Stop } catch { }
    }
}

Write-Output ''
Write-Output ("test-commit-gate: {0} case(s), {1} failure(s)." -f @($script:CgResults).Count, $CgFailed)
if ($CgFailed -gt 0) { exit 1 }
exit 0
