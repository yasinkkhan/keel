# test-signal-judgement.ps1 - the suite for the SIGNAL-RECORD write points.
#
# WHY THIS IS A SIBLING rather than more cases inside one of the suites that already run.
# Each existing suite's subject is a named surface: test-plugins-gate.ps1 has the charter
# gate's marker file, test-quarantine.ps1 has the three quarantine code points behind a
# per-project keel.json flag, and test-outward-guard.ps1 has the five process invocations
# that leave the machine. This suite's subject is what the signal RECORD holds and what the
# listing prints - a question none of the three asks. test-outward-guard.ps1 does exercise
# the signal verbs, but its rows on them assert which outward COMMAND was declined, not
# what the store then holds. judge-signal makes no process call at all, so a row for it
# inside a suite whose stated subject is outward invocations would have no outward
# dimension. One file answering two unrelated questions is the charter P10 error and its
# case count stops meaning one thing; section 14 of check-suite-docs.ps1 rests on the same
# argument.
#
# WHAT IT COVERS.
#
#   judge-signal   the append onto an OPEN signal, and NINE of its FIFTEEN refusals
#   resolve-signal the 'addresses' key persisted on a terminal PROMOTED resolution
#   signals        the JUDGED continuation lines and the terminal line's scope suffix, the
#                  review-date suffix and its two counts, and -Id's scoping and refusals
#   the hook       scripts/keel-session-start.ps1's parse of the counts line - RUN, not
#                  imitated: row P26 invokes the real file against the scratch store
#   the link       group LINK: a record's issue is its repo and number. adopt-signal takes the
#                  same number from another repo and refuses it from the same one;
#                  resolve-signal -CloseIssue acts on the record's own repo and refuses a -Repo
#                  naming another, writing nothing; signals-relink previews, re-points only the
#                  records whose title matches or that are named, and takes the store lock;
#                  resolve-signal without -CloseIssue says it did not close the issue, prints no
#                  line saying open and calls no gh. It
#                  runs with its OWN fake gh, one that ANSWERS - see that group's helpers.
#   publishing     group PUBLISH: signals-push and resolve-signal -CloseIssue check the exact
#                  text they would send for a private-names entry, this machine's name and a
#                  user folder path, hold a finding until -Clearance clears it for one signal,
#                  name a finding by place and never by text, say whether the destination is
#                  public, and publish a machine code; and the wrapper flags the list lines
#                  section 16 of check-suite-docs.ps1 flags. Its own fake gh, as LINK has.
#   the record     group RECORD: an issue's title is short, from -Title or the detail's first
#                  sentence, and the whole detail stays in the body; the title a push sends is
#                  stored and relink compares with it or with the old builder's; the release is
#                  stored beside the plugin version and shown in its own row; no push or close
#                  leaves a temp file, under a long or an 8.3 TEMP; signals-relink -Id -Issue
#                  attaches a known issue, with its refusals; 'signal -Id' records a sighting,
#                  with its refusals, and 'signals' lists it; signals-push posts it as a checked
#                  comment. A preview's | Filed | and | Seen | lines hold UTC with a Z, from an
#                  offset, a bare and a sighting stamp, and no body line an offset (rows ZONE).
#                  Its own fake gh, which reads bodies from standard input.
#   the project    group NAME: an issue body and a sighting's comment name their project by a code
#                  kept in the state home, proj- and eight hex, unless signals-name has allowed its
#                  name; one code per project, made without touching the project's folder or state;
#                  signals-name's listing, -Allow, -Clear and refusals; and a report whose only
#                  private name was its project line, held by the keel of -NameRef and not by this
#                  one. Its own copy of PUBLISH's fake gh.
#   re-filing      group REFILE: resolve-signal -As REFILED -Into <open signal> ends a signal,
#                  storing the signal it was re-filed as; every refusal of -Into writes nothing;
#                  -CloseIssue comments with the new signal's id and issue link, and refuses before
#                  calling gh while the new signal has no issue; a retry keeps the stored -Into;
#                  'signals' shows where it went. The old signal's last judgement is carried onto a
#                  new signal holding none, and not onto one holding its own. And any -CloseIssue
#                  whose comment or close GitHub refuses ends at 99, the resolution recorded, while
#                  a re-run closes at 0. RECORD's fake gh, with its own log.
#
# -AgainstWrapper <path> runs every row against another copy of keel-state.ps1, and -LinkOnly,
# -PublishOnly, -RecordOnly, -NameOnly and -RefileOnly run only the groups they name. They exist to show a row
# able to fail, by running it against a copy with one thing broken; none is on the push path, which
# runs this suite with no switches. -NameRef <rev> (default v0.95.0) is the older keel row PN7
# compares with, refused if it already knows signals-name. -List prints every row, not only the
# failures.
#
# THE REFUSAL COVERAGE IS STATED AS A FRACTION ON PURPOSE: how many refusal paths the verb
# has, and how many of them this suite exercises. judge-signal has FIFTEEN refusal paths
# and this suite exercises NINE - the -As enum, -Phase missing at 97, -Phase undeclared at
# 94, an unknown id at 94, a null parse at 96, a terminal signal at 90, a bad -Addresses at
# 90, the missing review date at 95, and a malformed review date at 90. UNCOVERED, and named
# rather than left to be discovered: -Id missing, -Id malformed, -As missing, -Detail
# missing, -Phase malformed, and no project resolved at 91. Each of those six is a one-line
# Require-Param, Assert-PhaseId or Resolve-ProjectOrFail shared with verbs that already
# ship, which is the reason they are lower value here.
#
# EVERY CASE IS PAIRED WITH A CONTROL THAT MUST BEHAVE DIFFERENTLY, and the pair is
# asserted together in a third row named -DISCRIMINATES. That third row is the point: a
# refusal that refuses everybody is indistinguishable from one that reads the field, and
# an assertion that something is absent is worthless unless the same instrument, on the
# same fixture, has been shown to find it when it is there. Where the case asserts a
# refusal the control provokes a SUCCESS from the same verb on the same store, so the
# refusal is shown to be selective rather than total.
#
# THE SCRATCH HOME IS ASSERTED, NEVER ASSUMED. The suite refuses to run unless its root
# resolves inside the system temp directory - the rule test-quarantine.ps1 already
# enforces - and a harness control then asserts that the record it writes really landed
# under that scratch home. A fixture whose home silently fell back to the real
# %USERPROFILE% would pass every row below while writing into the live signal store.
#
# Every local in this file is Sj-prefixed, because PowerShell variable names are
# case-insensitive: a local whose name matches a param() name IS that parameter, and two
# ordinary locals collide the same way.
#
# Add-Result appends to a script-scope list and returns NOTHING. A function that both
# writes output and returns a value hands the caller a two-element array, which is truthy.

param(
    [string]$AgainstWrapper = '',
    [switch]$LinkOnly,
    [switch]$PublishOnly,
    [switch]$RecordOnly,
    [switch]$NameOnly,
    [switch]$RefileOnly,
    [string]$NameRef = 'v0.95.0',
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
$script:SjModuleCacheWarmed = ''
function Initialize-ScratchModuleCache {
    if ($script:SjModuleCacheWarmed -eq $env:PSModuleAnalysisCachePath) { return }
    $script:SjModuleCacheWarmed = $env:PSModuleAnalysisCachePath
    New-Item -ItemType Directory -Path (Split-Path -Parent $env:PSModuleAnalysisCachePath) -Force | Out-Null
    & (Join-Path $PSHOME 'powershell.exe') -NoProfile -Command 'Get-Command Missing-CommandXyz -ErrorAction SilentlyContinue | Out-Null; ConvertTo-Json @{a=1} | Out-Null; Get-FileHash -Path $PSHOME\powershell.exe | Out-Null; Start-Sleep -Seconds 15' | Out-Null
}

$SjRepoRoot     = Split-Path -Parent $PSScriptRoot
$SjStateWrapper = Join-Path $SjRepoRoot 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
if ($AgainstWrapper -ne '') { $SjStateWrapper = (Resolve-Path -LiteralPath $AgainstWrapper).Path }
$SjHook         = Join-Path $SjRepoRoot 'scripts\keel-session-start.ps1'
$SjPwsh         = Join-Path $PSHOME 'powershell.exe'

# The literal strings this suite matches on. Kept here rather than inline so a wording
# change in the wrapper breaks every row at once and loudly, instead of one row quietly.
$SjJudgedLead   = '      JUDGED '
$SjLegendJudged = 'JUDGED = read and judged with NO terminal verdict'
$SjLegendVals   = 'DEPRIORITISED = judged real and consciously not scheduled'
$SjDetailA      = 'scratch judgement A - real and not scheduled'
$SjDetailB      = 'scratch judgement B - re-measured and still real'

# The review date on a judgement. FIXED LITERALS rather than offsets from Get-Date,
# so a row that breaks names the value it expected instead of one computed at run time.
# ONE ROW IS THE EXCEPTION, deliberately: P24 tests the boundary itself, and no fixed date
# can sit on a boundary that moves every day - a second past constant would leave a '-le'
# regressed to '-lt' exactly as invisible as this one does. P24 computes today and tomorrow
# at run time and says so beside it.
# PAST is far enough back that it reads DUE on any day this suite is ever run, and FUTURE
# far enough forward that no row starts failing on a date this file could not see coming.
# BAD matches ^\d{4}-\d{2}-\d{2}$ but is not a real date, so it reaches Assert-Date's
# SECOND Fail 90 path - the ParseExact one - rather than the cheap regex rejection.
$SjReviewPast   = '2020-01-01'
$SjReviewFuture = '2099-12-31'
$SjReviewBad    = '2026-13-45'
$SjLegendReview = "UNSCHEDULED = deprioritised with no return date"

$script:SjResults = @()

function Add-Result {
    param([string]$SjName, [bool]$SjOk, [string]$SjWhy)
    $script:SjResults += [pscustomobject]@{ Name = $SjName; Ok = $SjOk; Why = $SjWhy }
}

# Asserts a case, its control, and that the two DIFFER. Three rows from one call, so a
# pair can never be added with its discrimination row forgotten.
function Add-Pair {
    param(
        [string]$SjName,
        [bool]$SjCaseOk,   [string]$SjCaseWhy,
        [bool]$SjCtlOk,    [string]$SjCtlWhy,
        [bool]$SjDiffers,  [string]$SjDiffWhy
    )
    Add-Result "$SjName-case"    $SjCaseOk $SjCaseWhy
    Add-Result "$SjName-CONTROL" $SjCtlOk  $SjCtlWhy
    Add-Result "$SjName-DISCRIMINATES" $SjDiffers $SjDiffWhy
}

function Set-EnvVar {
    param([string]$SjName, $SjValue)
    if ($null -eq $SjValue) { Remove-Item -LiteralPath "Env:\$SjName" -ErrorAction SilentlyContinue }
    else { Set-Item -LiteralPath "Env:\$SjName" -Value $SjValue }
}

# A native tool's success text can arrive on stderr, and a bare 2>&1
# under 'Stop' turns that into a terminating error. Set Continue around the call and let
# the EXIT CODE decide.
function Invoke-Wrapper {
    param([string[]]$SjArgs, [string]$SjHome)

    $SjPrevProfile = $env:USERPROFILE
    $SjPrevPref    = $ErrorActionPreference

    $SjLines = @()
    $SjCode  = 0
    try {
        # With the user folder moved, a child's module analysis cache goes to this file in the scratch root.
        $env:PSModuleAnalysisCachePath = Join-Path $SjTempRoot 'ModuleAnalysisCache'
        Initialize-ScratchModuleCache
        Set-EnvVar 'USERPROFILE' $SjHome
        $ErrorActionPreference = 'Continue'
        $SjLines = & $SjPwsh -NoProfile -ExecutionPolicy Bypass -File $SjStateWrapper @SjArgs 2>&1 |
                   ForEach-Object { $_.ToString() }
        $SjCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $SjPrevPref
        Set-EnvVar 'USERPROFILE' $SjPrevProfile
    }

    return [pscustomobject]@{ Code = $SjCode; Text = (@($SjLines) -join "`n") }
}

# A stored stamp as the listing shows it: the local time of this machine, with no zone. A bare
# stamp is local already.
function Get-SjLocal {
    param($SjStamp)
    $SjText = [string]$SjStamp
    if ($SjText -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$') { return $SjText }
    return [DateTimeOffset]::Parse($SjText, [Globalization.CultureInfo]::InvariantCulture).ToLocalTime().ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
}

function Get-SignalPath {
    param([string]$SjHome, [string]$SjId)
    return (Join-Path (Join-Path (Join-Path $SjHome '.keel') 'signals') "$SjId.json")
}

function Get-SignalRecord {
    param([string]$SjHome, [string]$SjId)
    $SjPath = Get-SignalPath -SjHome $SjHome -SjId $SjId
    if (-not (Test-Path -LiteralPath $SjPath)) { throw "fixture signal record not found at $SjPath" }
    $SjRec = Get-Content -Raw -LiteralPath $SjPath | ConvertFrom-Json
    # An empty or truncated file parses to $null without throwing.
    if ($null -eq $SjRec) { throw "fixture signal record at $SjPath parsed to null" }
    return $SjRec
}

# Indexed rather than read off .Name: under Set-StrictMode, '.Properties.Name' throws on
# an object with no properties.
function Test-HasKey {
    param($SjObj, [string]$SjKey)
    if ($null -eq $SjObj) { return $false }
    return ($null -ne $SjObj.PSObject.Properties[$SjKey])
}

# The indented continuation lines that belong to one signal's row: everything after the
# row until the next unindented line. Continuation lines carry no signal id, so counting
# them globally cannot attribute a JUDGED line to a particular record - which is how a
# control asserting "this signal has no JUDGED line" can be written so that it searches
# for a string it could never find, and passes for the wrong reason.
#
# A one-element array unrolls through 'return', and there are TWO remedies; applying BOTH
# is itself a bug. `return ,$SjOut` wraps the array so a one-element result does not
# unroll; `@()` at the call site re-wraps whatever arrives. Doing both yields an array
# whose single element is an array, and `@()` does not flatten nested arrays. The
# followers then dump as the single string 'System.Object[]', `-contains` compares against
# the inner array and returns false, and the JUDGED count still comes back 1 - because
# `-like` against a COLLECTION filters rather than tests, so a match on any element reads
# as a match. A broken structure and a plausible number.
#
# So: return the array plainly and let the call site's @() do the one re-wrap.
function Get-RowFollowers {
    param([string[]]$SjLines, [string]$SjId)
    $SjOut  = @()
    $SjSeen = $false
    foreach ($SjL in $SjLines) {
        if ($SjSeen) {
            if ($SjL -like '      *') { $SjOut += $SjL } else { break }
        }
        elseif (($SjL -notlike '      *') -and ($SjL -like "*$SjId*")) { $SjSeen = $true }
    }
    return $SjOut
}

# PLANTS THE ONE SHAPE THE VERB CAN NO LONGER CREATE: a DEPRIORITISED judgement carrying
# no reviewOn. judge-signal refuses that at 95, so judgements written before the field
# existed cannot be reproduced through the wrapper - and they are the entire population
# the UNSCHEDULED rendering exists for. Written directly, exactly as P8 truncates a record
# directly.
#
# WITH A BOM, because that is what the records it emulates carry: a record written by the
# wrapper itself begins ef bb bf. The wrapper re-reads the record either way, so a planted
# record without one would pass while being byte-shaped unlike every record it stands in
# for; this is stated as a measurement rather than as an assurance for that reason.
#
# WITHOUT THIS, every assertion about UNSCHEDULED is an ABSENCE assertion, and a suite made
# only of those passes with the marker deleted outright.
function Remove-StoredReviewOn {
    param([string]$SjHome, [string]$SjId)
    $SjPath = Get-SignalPath -SjHome $SjHome -SjId $SjId
    $SjRec  = Get-Content -Raw -LiteralPath $SjPath | ConvertFrom-Json
    if ($null -eq $SjRec) { throw "record at $SjPath parsed to null" }
    $SjOut = @()
    foreach ($SjJ in @($SjRec.judgements)) {
        $SjKeep = [ordered]@{}
        foreach ($SjProp in $SjJ.PSObject.Properties) {
            if ($SjProp.Name -ne 'reviewOn') { $SjKeep[$SjProp.Name] = $SjProp.Value }
        }
        $SjOut += [pscustomobject]$SjKeep
    }
    $SjRec.judgements = $SjOut
    [System.IO.File]::WriteAllText($SjPath, ($SjRec | ConvertTo-Json -Depth 14), (New-Object System.Text.UTF8Encoding($true)))
}

# The two numbers the closing line carries, read back out of the verb's own output.
#
# THE PATTERN IS A SUPERSET OF THE HOOK'S, NOT THE SAME ONE, and the difference has a
# direction worth knowing: scripts/keel-session-start.ps1 matches only as far as DUE, so a
# wording change AFTER that word breaks these rows and not the hook, while one at or before
# it breaks both. The rows are therefore the stricter reader of the two, which is the useful
# way round - but they do not prove the hook still parses. Row P26 does that, by running the
# hook itself; these rows only read the same line more strictly.
function Get-ReviewCounts {
    param([string]$SjText)
    $SjDue = -1
    $SjUns = -1
    foreach ($SjL in @($SjText -split "`n")) {
        if ($SjL -match '(\d+)\s+deprioritised signal\(s\) DUE for review;\s+(\d+)\s+unscheduled') {
            $SjDue = [int]$Matches[1]
            $SjUns = [int]$Matches[2]
        }
    }
    return [pscustomobject]@{ Due = $SjDue; Unscheduled = $SjUns }
}

# THE HOOK RE-POINTS core.hooksPath, so Invoke-Hook puts it back. scripts/keel-session-start.ps1
# sets its repo's core.hooksPath to .githooks whenever it reads anything else, so a run of this
# suite in a clone set to another value, or to none, would otherwise leave .githooks behind.
# Get reads the repo's own (local) value before the hook runs - only where the root holds .git,
# the hook's own condition - and returns $null where there is no .git or the value cannot be
# read, and then nothing is put back. Restore reads it again and, only where it now differs,
# writes back what was read, or unsets it if it was unset. A restore that fails does not throw, since a throw here would end the run with no
# summary line: it adds a failing result instead.
function Get-HooksPathSetting {
    param([string]$SjRoot)
    if (-not (Test-Path -LiteralPath (Join-Path $SjRoot '.git'))) { return $null }
    $SjHpPref = $ErrorActionPreference
    $SjHpOut  = $null
    $SjHpCode = 0
    try {
        $ErrorActionPreference = 'Continue'
        $SjHpOut  = & git -C $SjRoot config --local core.hooksPath 2>$null
        $SjHpCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $SjHpPref }
    # git config exits 0 with the value when it is set and 1 when it is unset; any other code
    # means it could not be read.
    if (($SjHpCode -ne 0) -and ($SjHpCode -ne 1)) { return $null }
    return [pscustomobject]@{ IsSet = ($SjHpCode -eq 0); Value = (@($SjHpOut) -join '') }
}

function Restore-HooksPathSetting {
    param([string]$SjRoot, $SjBefore)
    if ($null -eq $SjBefore) { return }
    $SjHpNow = Get-HooksPathSetting -SjRoot $SjRoot
    if (($null -ne $SjHpNow) -and ($SjHpNow.IsSet -eq $SjBefore.IsSet) -and ($SjHpNow.Value -ceq $SjBefore.Value)) { return }
    $SjHpPref = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        if ($SjBefore.IsSet) { & git -C $SjRoot config --local core.hooksPath $SjBefore.Value 2>$null | Out-Null }
        else { & git -C $SjRoot config --local --unset core.hooksPath 2>$null | Out-Null }
    }
    finally { $ErrorActionPreference = $SjHpPref }
    $SjHpAfter = Get-HooksPathSetting -SjRoot $SjRoot
    if (($null -eq $SjHpAfter) -or ($SjHpAfter.IsSet -ne $SjBefore.IsSet) -or ($SjHpAfter.Value -cne $SjBefore.Value)) {
        $SjHpWas = '(unset)'
        if ($SjBefore.IsSet) { $SjHpWas = "'$($SjBefore.Value)'" }
        $SjHpIs = '(could not be read)'
        if ($null -ne $SjHpAfter) {
            $SjHpIs = '(unset)'
            if ($SjHpAfter.IsSet) { $SjHpIs = "'$($SjHpAfter.Value)'" }
        }
        Add-Result 'HOOK-hooksPath-not-restored' $false "core.hooksPath in $SjRoot was $SjHpWas before the hook and is $SjHpIs after the restore"
    }
}

# RUNS THE REAL HOOK, so a change to the hook's own pattern is exercised where it lives
# rather than through a copy of it kept here - a copy is exactly what would let the two
# drift apart unseen. Two things must be set for the hook to reach its signals section:
# USERPROFILE, which the hook's own child 'signals -Brief' inherits, exactly as
# Invoke-Wrapper sets it; and the PowerShell LOCATION, because the hook runs that section
# only when (Get-Location) is under its own repo root. With open signals planted in a
# scratch home, the hook run from the repo prints the scratch count, not the live store's;
# the same hook run from %TEMP% prints nothing.
#
# The hook first re-points this repo's core.hooksPath at .githooks when it reads anything
# else, and Invoke-Hook puts back the value it read before (Get-HooksPathSetting, above);
# then it runs 'status -Brief' and forwards the lines it treats as actionable. Get-HookCounts,
# below, reads only the signals line out of what the hook prints.
function Invoke-Hook {
    param([string]$SjHome)

    $SjPrevProfile = $env:USERPROFILE
    $SjPrevPref    = $ErrorActionPreference
    $SjHpBefore    = Get-HooksPathSetting -SjRoot $SjRepoRoot

    $SjLines = @()
    $SjCode  = 0
    Push-Location -LiteralPath $SjRepoRoot
    try {
        $env:PSModuleAnalysisCachePath = Join-Path $SjTempRoot 'ModuleAnalysisCache'
        Initialize-ScratchModuleCache
        Set-EnvVar 'USERPROFILE' $SjHome
        $ErrorActionPreference = 'Continue'
        $SjLines = & $SjPwsh -NoProfile -ExecutionPolicy Bypass -File $SjHook 2>&1 |
                   ForEach-Object { $_.ToString() }
        $SjCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $SjPrevPref
        Set-EnvVar 'USERPROFILE' $SjPrevProfile
        Pop-Location
        Restore-HooksPathSetting -SjRoot $SjRepoRoot -SjBefore $SjHpBefore
    }

    return [pscustomobject]@{ Code = $SjCode; Text = (@($SjLines) -join "`n") }
}

# The two numbers the hook PRINTS, read out of its one signals line. COUPLED TO THE HOOK'S
# OUTPUT WORDING, declared here: 'keel: <n> open signal(s) awaiting triage' with an optional
# ', <m> due for review' before the full stop. The hook appends the due suffix only when the
# number it parsed is above zero, so an absent suffix reads as 0 - which is also what a hook
# whose parse broke prints, and that is why P26's control has to be a reading where 0 is the
# TRUE answer, set against a case where it is not. -1 means no signals line at all.
function Get-HookCounts {
    param([string]$SjText)
    $SjOpen = -1
    $SjDue  = -1
    foreach ($SjL in @($SjText -split "`n")) {
        if ($SjL -match '^keel: (\d+) open signal\(s\) awaiting triage(, (\d+) due for review)?\.') {
            $SjOpen = [int]$Matches[1]
            $SjDue  = if ($Matches[3]) { [int]$Matches[3] } else { 0 }
        }
    }
    return [pscustomobject]@{ Open = $SjOpen; Due = $SjDue }
}

# The open count from 'signals -Brief', read with the hook's own open pattern.
function Get-BriefOpen {
    param([string]$SjText)
    $SjOpen = -1
    foreach ($SjL in @($SjText -split "`n")) {
        if ($SjL -match '(\d+)\s+open of\s+\d+\s+total') { $SjOpen = [int]$Matches[1] }
    }
    return $SjOpen
}

function New-Fixture {
    param([string]$SjRepo, [string]$SjHome)

    New-Item -ItemType Directory -Path $SjRepo -Force | Out-Null

    $SjInit = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'init-project', '-Title', 'signal judgement fixture', '-Path', $SjRepo, '-Tracker', 'none')
    if ($SjInit.Code -ne 0) { throw "fixture init-project failed (exit $($SjInit.Code)): $($SjInit.Text)" }

    foreach ($SjStep in @(
        @('add-goal',       '-Id', 'G1',     '-Text',  'fixture goal'),
        @('add-workstream', '-Id', 'W1',     '-Title', 'fixture workstream', '-Parent', 'root', '-Goals', 'G1'),
        @('add-phase',      '-Phase', 'W1.1', '-Scope', 'fixture phase', '-Actor', 'agent', '-RunOrder', '1')
    )) {
        $SjStepArgs = @($SjStep) + @('-Path', $SjRepo)
        $SjRes = Invoke-Wrapper -SjHome $SjHome -SjArgs $SjStepArgs
        if ($SjRes.Code -ne 0) { throw "fixture step '$($SjStep[0])' failed (exit $($SjRes.Code)): $($SjRes.Text)" }
    }
}

function New-Signal {
    param([string]$SjRepo, [string]$SjHome, [string]$SjDetail)

    $SjFiled = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'signal', '-Kind', 'gap', '-Phase', 'W1.1',
        '-Detail', $SjDetail,
        '-Evidence', 'scripts/test-signal-judgement.ps1 - fixture, no real defect',
        '-Path', $SjRepo)
    if ($SjFiled.Code -ne 0) { throw "fixture signal failed (exit $($SjFiled.Code)): $($SjFiled.Text)" }

    foreach ($SjLine in @($SjFiled.Text -split "`n")) {
        if ($SjLine -match 'Filed signal\s+(S\d{4})') { return $Matches[1] }
    }
    throw "could not read the filed signal id from: $($SjFiled.Text)"
}

# ---------------------------------------------------------------------------
# The cases
# ---------------------------------------------------------------------------
function Invoke-Cases {
    param([string]$SjTempRoot)

    $SjHome = Join-Path $SjTempRoot 'home'
    $SjRepo = Join-Path $SjTempRoot 'fixture-project'

    New-Fixture -SjRepo $SjRepo -SjHome $SjHome

    # =====================================================================
    # HARNESS CONTROLS - if either fails, nothing below means anything
    # =====================================================================
    $SjBase = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the judgement harness control'
    # -ReviewOn is MANDATORY on DEPRIORITISED, so the harness control carries one. Without
    # it this call refuses at 95 and every row below fails for a reason that has nothing to
    # do with what it is testing.
    $SjHarness = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjBase, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', $SjDetailA, '-Path', $SjRepo)
    Add-Result 'HARNESS-CONTROL-judge-signal-succeeds' `
               ($SjHarness.Code -eq 0) `
               "exit $($SjHarness.Code); wanted 0 judging a freshly filed OPEN scratch signal"

    # The record must have landed under the SCRATCH home, not the real one. A fixture
    # whose USERPROFILE override silently failed would pass every row below while
    # writing into the live signal store.
    $SjBasePath = Get-SignalPath -SjHome $SjHome -SjId $SjBase
    $SjHomeFull = (Get-Item -LiteralPath $SjHome).FullName.TrimEnd('\', '/')
    Add-Result 'HARNESS-CONTROL-store-is-sandboxed' `
               ((Test-Path -LiteralPath $SjBasePath) -and $SjBasePath.StartsWith("$SjHomeFull\", [System.StringComparison]::OrdinalIgnoreCase)) `
               "record path '$SjBasePath' must exist and resolve inside the scratch home '$SjHomeFull'"

    # =====================================================================
    # P1 - the append lands, and the signal STAYS OPEN
    # =====================================================================
    $SjP1Rec  = Get-SignalRecord -SjHome $SjHome -SjId $SjBase
    $SjUnjudged = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal deliberately never judged'
    $SjP1Ctl  = Get-SignalRecord -SjHome $SjHome -SjId $SjUnjudged

    $SjP1CaseOk = (Test-HasKey $SjP1Rec 'judgements') -and ($SjP1Rec.state -eq 'OPEN') -and (@($SjP1Rec.judgements).Count -eq 1)
    $SjP1CtlOk  = (-not (Test-HasKey $SjP1Ctl 'judgements')) -and ($SjP1Ctl.state -eq 'OPEN')
    Add-Pair 'P1-append-onto-open-signal' `
        $SjP1CaseOk "judged record must carry exactly 1 judgement and still be OPEN; state=$($SjP1Rec.state)" `
        $SjP1CtlOk  "unjudged record must carry NO judgements key and still be OPEN; state=$($SjP1Ctl.state)" `
        ((Test-HasKey $SjP1Rec 'judgements') -ne (Test-HasKey $SjP1Ctl 'judgements')) `
        'the judged and unjudged records must differ on the judgements key'

    # =====================================================================
    # P2 - the rendered line, matched against the LITERAL the design specifies
    # =====================================================================
    $SjJAt = $SjP1Rec.judgements[0].at
    # The review suffix is part of the literal. It is APPENDED after the phase
    # and any scope suffix and before the colon, so everything left of it is unchanged - and
    # this row is what proves that, because it is an exact-equality match and not a substring.
    $SjWantLine = "      JUDGED DEPRIORITISED $(Get-SjLocal $SjJAt) W1.1 review ${SjReviewFuture}: $SjDetailA"
    $SjList = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)

    # The control is the unjudged signal's own row: it must appear in the same listing,
    # from the same command, with no JUDGED line anywhere attributable to it. Counting
    # JUDGED lines is what makes that checkable - exactly one judgement exists.
    $SjJudgedLines = @(@($SjList.Text -split "`n") | Where-Object { $_ -like "$SjJudgedLead*" })
    Add-Pair 'P2-rendered-literal' `
        (($SjList.Code -eq 0) -and (@($SjList.Text -split "`n") -contains $SjWantLine)) `
        "listing (exit $($SjList.Code)) must contain the literal: $SjWantLine" `
        ((@(@($SjList.Text -split "`n") | Where-Object { $_ -like "*$SjUnjudged*" }).Count -ge 1) -and ($SjJudgedLines.Count -eq 1)) `
        "the unjudged signal must appear in the same listing, and exactly 1 JUDGED line must exist in total; found $($SjJudgedLines.Count)" `
        ($SjJudgedLines.Count -eq 1) `
        'a listing carrying one judged and one unjudged signal must print exactly one JUDGED line'

    # The two legend lines ship with the trail or a reader cannot decode it. The control
    # is a legend line that does NOT exist - and it names LAPSED, a time-derived verdict the
    # design forbids, so if a LAPSED legend ever appears this row is the thing that says so.
    # Without it, a -like test that is vacuously true would pass for the wrong reason.
    Add-Pair 'P2b-legend-lines' `
        (($SjList.Text -like "*$SjLegendJudged*") -and ($SjList.Text -like "*$SjLegendVals*") -and ($SjList.Text -like "*$SjLegendReview*")) `
        'all three trail legend lines must appear beneath the existing four - the third is for the review date' `
        (-not ($SjList.Text -like '*LAPSED = *')) `
        'a legend line for a forbidden time-derived verdict must NOT appear' `
        (($SjList.Text -like "*$SjLegendJudged*") -ne ($SjList.Text -like '*LAPSED = *')) `
        'the same instrument must find one legend string and not the other, or it proves nothing'

    # =====================================================================
    # P3 - it APPENDS rather than replaces (the single re-wrap, exercised)
    # =====================================================================
    $SjP3 = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjBase, '-Phase', 'W1.1', '-As', 'CONFIRMED',
        '-Detail', $SjDetailB, '-Path', $SjRepo)
    $SjP3Rec = Get-SignalRecord -SjHome $SjHome -SjId $SjBase
    $SjP3Trail = @($SjP3Rec.judgements)
    Add-Pair 'P3-second-judgement-appends' `
        (($SjP3.Code -eq 0) -and ($SjP3Trail.Count -eq 2) -and ($SjP3Trail[1].as -eq 'CONFIRMED')) `
        "exit $($SjP3.Code); a second judgement must make 2 entries, the newest CONFIRMED; got $($SjP3Trail.Count)" `
        ($SjP3Trail[0].detail -eq $SjDetailA) `
        'the FIRST judgement must survive the second unaltered - a scalar field would have overwritten it' `
        ($SjP3Trail[0].as -ne $SjP3Trail[1].as) `
        'the two stored entries must differ, proving append and not replace'

    # =====================================================================
    # P4 - the enum READS the value (a sunset verdict is refused; a real one is not)
    # =====================================================================
    $SjP4Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjUnjudged, '-Phase', 'W1.1', '-As', 'LAPSED',
        '-Detail', 'a time-derived verdict must be unexpressible', '-Path', $SjRepo)
    $SjP4Ctl = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjUnjudged, '-Phase', 'W1.1', '-As', 'CONFIRMED',
        '-Detail', 'the same call with a legal verdict', '-Path', $SjRepo)
    Add-Pair 'P4-as-enum-is-selective' `
        ($SjP4Case.Code -eq 90) "exit $($SjP4Case.Code); -As LAPSED must be refused at 90 (no time-derived verdict)" `
        ($SjP4Ctl.Code -eq 0)   "exit $($SjP4Ctl.Code); -As CONFIRMED must succeed on the same signal and store" `
        ($SjP4Case.Code -ne $SjP4Ctl.Code) `
        'the enum must refuse one value and accept another - a refusal that refuses everybody reads no field'

    # =====================================================================
    # P5 - a missing -Phase refuses at 97, not 90 and not 95
    # =====================================================================
    $SjP5Sig  = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the phase refusals'
    $SjP5Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP5Sig, '-As', 'CONFIRMED', '-Detail', 'no phase supplied', '-Path', $SjRepo)
    $SjP5Ctl  = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP5Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'phase supplied', '-Path', $SjRepo)
    Add-Pair 'P5-missing-phase-is-97' `
        ($SjP5Case.Code -eq 97) "exit $($SjP5Case.Code); a judgement with no author must refuse at 97, the code the 'signal' verb uses" `
        ($SjP5Ctl.Code -eq 0)   "exit $($SjP5Ctl.Code); the same call with -Phase must succeed" `
        ($SjP5Case.Code -ne $SjP5Ctl.Code) 'the refusal must turn on -Phase and nothing else'

    # =====================================================================
    # P6 - an UNDECLARED phase refuses at 94 (the phase is validated, not stored as text)
    # =====================================================================
    $SjP6Sig  = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the undeclared-phase refusal'
    $SjP6Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP6Sig, '-Phase', 'W9.9', '-As', 'CONFIRMED', '-Detail', 'undeclared phase', '-Path', $SjRepo)
    $SjP6Ctl  = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP6Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'declared phase', '-Path', $SjRepo)
    Add-Pair 'P6-undeclared-phase-is-94' `
        ($SjP6Case.Code -eq 94) "exit $($SjP6Case.Code); an undeclared phase must refuse at 94" `
        ($SjP6Ctl.Code -eq 0)   "exit $($SjP6Ctl.Code); the declared phase must succeed on the same signal" `
        ($SjP6Case.Code -ne $SjP6Ctl.Code) 'the refusal must read the phase table, not refuse every phase'

    # =====================================================================
    # P7 - an id with no record refuses at 94
    # =====================================================================
    $SjP7Sig  = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the unknown-id refusal'
    $SjP7Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', 'S9999', '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'no such signal', '-Path', $SjRepo)
    $SjP7Ctl  = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP7Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'a signal that exists', '-Path', $SjRepo)
    Add-Pair 'P7-unknown-id-is-94' `
        ($SjP7Case.Code -eq 94) "exit $($SjP7Case.Code); an id with no file in the store must refuse at 94" `
        ($SjP7Ctl.Code -eq 0)   "exit $($SjP7Ctl.Code); an id that does exist must succeed" `
        ($SjP7Case.Code -ne $SjP7Ctl.Code) 'the refusal must turn on the record existing'

    # =====================================================================
    # P8 - a record that parses to $null refuses at 96 (an empty file parses without throwing)
    # =====================================================================
    $SjP8Sig  = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the null-parse refusal'
    $SjP8Path = Get-SignalPath -SjHome $SjHome -SjId $SjP8Sig
    $SjP8Keep = Get-Content -Raw -LiteralPath $SjP8Path
    [System.IO.File]::WriteAllText($SjP8Path, '', (New-Object System.Text.UTF8Encoding($false)))
    $SjP8Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP8Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'empty file', '-Path', $SjRepo)
    [System.IO.File]::WriteAllText($SjP8Path, $SjP8Keep, (New-Object System.Text.UTF8Encoding($false)))
    $SjP8Ctl = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP8Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'file restored', '-Path', $SjRepo)
    Add-Pair 'P8-null-parse-is-96' `
        ($SjP8Case.Code -eq 96) "exit $($SjP8Case.Code); a zero-byte record must refuse at 96, not crash on a property access" `
        ($SjP8Ctl.Code -eq 0)   "exit $($SjP8Ctl.Code); the same id with its content restored must succeed" `
        ($SjP8Case.Code -ne $SjP8Ctl.Code) 'the refusal must turn on the file content, not on the id'

    # =====================================================================
    # P9 - a TERMINAL signal is refused at 90
    # =====================================================================
    $SjP9Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal resolved before judging'
    $SjP9Res = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'resolve-signal', '-Id', $SjP9Sig, '-As', 'REJECTED', '-Detail', 'scratch rejection', '-Path', $SjRepo)
    if ($SjP9Res.Code -ne 0) { throw "fixture resolve-signal failed (exit $($SjP9Res.Code)): $($SjP9Res.Text)" }
    $SjP9Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP9Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'judging a terminal signal', '-Path', $SjRepo)
    $SjP9Open = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal left open'
    $SjP9Ctl  = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP9Open, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'judging an open signal', '-Path', $SjRepo)
    Add-Pair 'P9-terminal-signal-is-90' `
        ($SjP9Case.Code -eq 90) "exit $($SjP9Case.Code); a signal with a terminal verdict must refuse at 90" `
        ($SjP9Ctl.Code -eq 0)   "exit $($SjP9Ctl.Code); an OPEN signal must be judged on the same store" `
        ($SjP9Case.Code -ne $SjP9Ctl.Code) 'the refusal must read the state, not refuse every signal'

    # =====================================================================
    # P10 - -Addresses is validated against the EXISTING constant
    # =====================================================================
    $SjP10Sig  = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the addresses refusal'
    $SjP10Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP10Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED',
        '-Detail', 'bad scope', '-Addresses', 'classwide', '-Path', $SjRepo)
    $SjP10Ctl = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP10Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED',
        '-Detail', 'good scope', '-Addresses', 'defect', '-Path', $SjRepo)
    $SjP10Rec = Get-SignalRecord -SjHome $SjHome -SjId $SjP10Sig
    Add-Pair 'P10-addresses-enum-is-selective' `
        ($SjP10Case.Code -eq 90) "exit $($SjP10Case.Code); a value outside defect|instance must refuse at 90" `
        (($SjP10Ctl.Code -eq 0) -and (Test-HasKey (@($SjP10Rec.judgements)[0]) 'addresses') -and ((@($SjP10Rec.judgements)[0]).addresses -eq 'defect')) `
        "exit $($SjP10Ctl.Code); -Addresses defect must succeed AND be stored on the entry" `
        ($SjP10Case.Code -ne $SjP10Ctl.Code) 'the refusal must read the value'

    # A judgement given no -Addresses must carry NO addresses key - the conditional write.
    # This is an ABSENCE claim, so its control is the same instrument, Test-HasKey, over a
    # judgement that DID supply -Addresses. Without that, a Test-HasKey that always
    # returned false would satisfy the case and prove nothing.
    Add-Pair 'P10b-addresses-omitted-writes-no-key' `
        (-not (Test-HasKey (@($SjP3Rec.judgements)[0]) 'addresses')) `
        'a judgement with no -Addresses must not carry an empty addresses key' `
        (Test-HasKey (@($SjP10Rec.judgements)[0]) 'addresses') `
        'the same instrument must FIND the key on a judgement that supplied -Addresses' `
        ((Test-HasKey (@($SjP3Rec.judgements)[0]) 'addresses') -ne (Test-HasKey (@($SjP10Rec.judgements)[0]) 'addresses')) `
        'the key must turn on whether -Addresses was supplied, not be absent from everything'

    # =====================================================================
    # P11 - resolve-signal PERSISTS the addresses answer
    # =====================================================================
    $SjP11Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal resolved as a defect fix'
    $SjP11Res = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'resolve-signal', '-Id', $SjP11Sig, '-As', 'PROMOTED', '-Addresses', 'defect',
        '-Detail', 'scratch promotion addressing the class', '-Path', $SjRepo)
    $SjP11Rec = Get-SignalRecord -SjHome $SjHome -SjId $SjP11Sig

    $SjP11CtlSig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal resolved as rejected'
    $SjP11CtlRes = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'resolve-signal', '-Id', $SjP11CtlSig, '-As', 'REJECTED', '-Detail', 'scratch rejection, no scope applies', '-Path', $SjRepo)
    $SjP11CtlRec = Get-SignalRecord -SjHome $SjHome -SjId $SjP11CtlSig

    Add-Pair 'P11-terminal-addresses-persisted' `
        (($SjP11Res.Code -eq 0) -and (Test-HasKey $SjP11Rec 'addresses') -and ($SjP11Rec.addresses -eq 'defect')) `
        "exit $($SjP11Res.Code); a PROMOTED -Addresses defect resolution must store addresses=defect" `
        (($SjP11CtlRes.Code -eq 0) -and (-not (Test-HasKey $SjP11CtlRec 'addresses'))) `
        "exit $($SjP11CtlRes.Code); a REJECTED resolution must store NO addresses key - an empty one is not a fact" `
        ((Test-HasKey $SjP11Rec 'addresses') -ne (Test-HasKey $SjP11CtlRec 'addresses')) `
        'the key must turn on the answer having been given'

    # And the listing must show the scope suffix on one and not the other. The
    # discrimination row compares the two terminal lines the fixture planted, computed
    # from the listing rather than asserted as a constant: exactly one of them may carry
    # a parenthesised scope. A hardcoded $true here would be a row that cannot fail,
    # which is the defect the third limb exists to catch.
    $SjList2 = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)
    $SjLines2 = @($SjList2.Text -split "`n")
    $SjP11PromLine = @($SjLines2 | Where-Object { $_ -like '      PROMOTED*scratch promotion addressing the class' })
    $SjP11RejLine  = @($SjLines2 | Where-Object { $_ -like '      REJECTED*scratch rejection, no scope applies' })
    $SjP11PromHasScope = ($SjP11PromLine.Count -eq 1) -and ($SjP11PromLine[0] -like '*(defect)*')
    $SjP11RejHasScope  = ($SjP11RejLine.Count -eq 1)  -and ($SjP11RejLine[0]  -like '*(*')
    Add-Pair 'P11b-terminal-line-scope-suffix' `
        (($SjP11PromLine.Count -eq 1) -and ($SjLines2 -contains '      PROMOTED (defect): scratch promotion addressing the class')) `
        "the terminal line must carry the scope suffix where the record has one; found $($SjP11PromLine.Count) matching line(s)" `
        (($SjP11RejLine.Count -eq 1) -and ($SjLines2 -contains '      REJECTED: scratch rejection, no scope applies')) `
        "a record with no addresses key must print the terminal line exactly as it always did; found $($SjP11RejLine.Count) matching line(s)" `
        ($SjP11PromHasScope -and (-not $SjP11RejHasScope)) `
        'exactly one of the two planted terminal lines may carry a parenthesised scope - both or neither is a failure'

    # =====================================================================
    # P12 - the trail SURVIVES the terminal verdict
    # =====================================================================
    $SjP12Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal judged then resolved'
    $SjP12J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP12Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'judged before being resolved', '-Path', $SjRepo)
    if ($SjP12J.Code -ne 0) { throw "fixture judge-signal failed (exit $($SjP12J.Code)): $($SjP12J.Text)" }
    $SjP12Rec = Get-SignalRecord -SjHome $SjHome -SjId $SjP12Sig
    $SjP12At  = @($SjP12Rec.judgements)[0].at
    $SjP12Res = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'resolve-signal', '-Id', $SjP12Sig, '-As', 'REJECTED', '-Detail', 'resolved after being judged', '-Path', $SjRepo)
    if ($SjP12Res.Code -ne 0) { throw "fixture resolve-signal failed (exit $($SjP12Res.Code)): $($SjP12Res.Text)" }

    # The control is P9's signal: resolved on the same store and NEVER judged. Both are
    # attributed by ROW rather than by searching the whole listing, because a JUDGED line
    # carries the JUDGEMENT's detail and never the resolution's - so a control that
    # searched JUDGED lines for a resolution's text could never match, and would report
    # the absence it was written to find whatever the wrapper did.
    $SjList3 = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)
    $SjLines3 = @($SjList3.Text -split "`n")
    $SjP12Want = "      JUDGED DEPRIORITISED $(Get-SjLocal $SjP12At) W1.1 review ${SjReviewFuture}: judged before being resolved"

    $SjP12Foll = @(Get-RowFollowers -SjLines $SjLines3 -SjId $SjP12Sig)
    $SjP9Foll  = @(Get-RowFollowers -SjLines $SjLines3 -SjId $SjP9Sig)
    $SjP12Judged = @($SjP12Foll | Where-Object { $_ -like "$SjJudgedLead*" }).Count
    $SjP9Judged  = @($SjP9Foll  | Where-Object { $_ -like "$SjJudgedLead*" }).Count

    Add-Pair 'P12-trail-survives-resolution' `
        (($SjP12Judged -eq 1) -and ($SjP12Foll -contains $SjP12Want) -and (@($SjP12Foll | Where-Object { $_ -like '      REJECTED:*' }).Count -eq 1)) `
        "a judgement made while the signal was open must still print after it resolves, above its terminal line; found $SjP12Judged JUDGED line(s) under row $SjP12Sig; followers=[$($SjP12Foll -join ' || ')]; wanted=[$SjP12Want]" `
        (($SjP9Foll.Count -ge 1) -and ($SjP9Judged -eq 0)) `
        "a signal resolved and never judged must print NO JUDGED line under its own row; found $($SjP9Foll.Count) continuation line(s), $SjP9Judged of them JUDGED" `
        ($SjP12Judged -ne $SjP9Judged) `
        'the two resolved signals must differ in how many JUDGED lines their rows carry - a global count could not tell them apart'

    # =====================================================================
    # P13 - DEPRIORITISED REQUIRES a return date; CONFIRMED does not
    #
    # The control is a SUCCESS from the same verb on the same store, because a refusal
    # that refuses everybody is indistinguishable from one that reads the field. It is
    # also the row that pins the ASYMMETRY: if -ReviewOn ever became mandatory on both
    # verdicts, the case would still pass and only this control would notice.
    # =====================================================================
    $SjP13Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the missing-date refusal'
    $SjP13Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP13Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-Detail', 'deprioritised with no return date', '-Path', $SjRepo)
    $SjP13Ctl = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP13Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED',
        '-Detail', 'confirmed with no return date', '-Path', $SjRepo)
    Add-Pair 'P13-deprioritised-needs-date' `
        ($SjP13Case.Code -eq 95) `
        "a DEPRIORITISED judgement with no -ReviewOn must refuse at 95; got $($SjP13Case.Code): $($SjP13Case.Text)" `
        ($SjP13Ctl.Code -eq 0) `
        "the SAME verb on the SAME signal must SUCCEED for CONFIRMED with no date; got $($SjP13Ctl.Code): $($SjP13Ctl.Text)" `
        ($SjP13Case.Code -ne $SjP13Ctl.Code) `
        'the two verdicts must be treated differently, or the refusal is not reading -As at all'

    # =====================================================================
    # P14 - the same verdict SUCCEEDS once a date is supplied
    #
    # P13 proves a refusal happens. This proves the refusal is about the DATE and not
    # about the verdict: same verb, same store, same DEPRIORITISED, one flag apart.
    # =====================================================================
    $SjP14Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the dated deprioritisation'
    $SjP14Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP14Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'deprioritised with a return date', '-Path', $SjRepo)
    $SjP14Ctl = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP14Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-Detail', 'deprioritised with a return date', '-Path', $SjRepo)
    Add-Pair 'P14-dated-deprioritisation-succeeds' `
        ($SjP14Case.Code -eq 0) `
        "a DEPRIORITISED judgement WITH -ReviewOn must succeed; got $($SjP14Case.Code): $($SjP14Case.Text)" `
        ($SjP14Ctl.Code -eq 95) `
        "the identical call WITHOUT the date must refuse at 95; got $($SjP14Ctl.Code)" `
        ($SjP14Case.Code -ne $SjP14Ctl.Code) `
        'one flag must be the whole difference between the two, or the refusal is reading something else'

    # =====================================================================
    # P15 - a malformed date is refused at 90, by Assert-Date, on EITHER verdict
    #
    # The value used is well-formed by SHAPE and impossible as a date, so it reaches
    # Assert-Date's ParseExact branch rather than its regex branch. 90 and not 95: a
    # supplied-but-wrong answer is not a missing one, and the two codes must not merge.
    # =====================================================================
    $SjP15Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the malformed-date refusal'
    $SjP15Case = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP15Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewBad, '-Detail', 'deprioritised with an impossible date', '-Path', $SjRepo)
    $SjP15Ctl = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP15Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'deprioritised with a real date', '-Path', $SjRepo)
    Add-Pair 'P15-malformed-date-refused' `
        ($SjP15Case.Code -eq 90) `
        "an impossible -ReviewOn must refuse at 90 via Assert-Date; got $($SjP15Case.Code): $($SjP15Case.Text)" `
        ($SjP15Ctl.Code -eq 0) `
        "a REAL date on the identical call must succeed; got $($SjP15Ctl.Code): $($SjP15Ctl.Text)" `
        ($SjP15Case.Code -ne $SjP15Ctl.Code) `
        'the date VALUE must be what decides, not the presence of the flag'

    # =====================================================================
    # P16 - the key is STORED, with the value passed, and absent when none was
    #
    # Decided by parsing the record field by field rather than by reading the listing,
    # because the listing is a rendering and this row is about what the store holds.
    # The control is a judgement written WITHOUT a date on the same store, so the
    # assertion is about the change and not about the parser.
    # =====================================================================
    $SjP16Rec  = Get-SignalRecord -SjHome $SjHome -SjId $SjP14Sig
    $SjP16Last = @($SjP16Rec.judgements)[-1]
    $SjP16CtlRec  = Get-SignalRecord -SjHome $SjHome -SjId $SjP13Sig
    $SjP16CtlLast = @($SjP16CtlRec.judgements)[-1]
    Add-Pair 'P16-reviewon-key-stored' `
        ((Test-HasKey $SjP16Last 'reviewOn') -and ($SjP16Last.reviewOn -eq $SjReviewFuture)) `
        "the stored judgement must carry reviewOn = $SjReviewFuture; hasKey=$(Test-HasKey $SjP16Last 'reviewOn')" `
        (-not (Test-HasKey $SjP16CtlLast 'reviewOn')) `
        'a judgement written with no date must carry NO reviewOn key - absent, not empty' `
        ((Test-HasKey $SjP16Last 'reviewOn') -ne (Test-HasKey $SjP16CtlLast 'reviewOn')) `
        'the dated and undated judgements must differ on the key itself'

    # =====================================================================
    # P17 - CONFIRMED PERMITS a date, and stores it when given one
    #
    # The date is optional here by design rather than refused, and this is the row that
    # holds that open. Its control is the same verb storing NO key when none is given.
    # =====================================================================
    $SjP17Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the optional date on CONFIRMED'
    $SjP17J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP17Sig, '-Phase', 'W1.1', '-As', 'CONFIRMED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'confirmed and scheduled', '-Path', $SjRepo)
    $SjP17Rec  = Get-SignalRecord -SjHome $SjHome -SjId $SjP17Sig
    $SjP17Last = @($SjP17Rec.judgements)[-1]
    Add-Pair 'P17-confirmed-date-optional' `
        (($SjP17J.Code -eq 0) -and (Test-HasKey $SjP17Last 'reviewOn') -and ($SjP17Last.reviewOn -eq $SjReviewFuture)) `
        "CONFIRMED must ACCEPT a date and store it; exit $($SjP17J.Code), hasKey=$(Test-HasKey $SjP17Last 'reviewOn')" `
        ((-not (Test-HasKey $SjP16CtlLast 'reviewOn')) -and ($SjP16CtlLast.as -eq 'CONFIRMED')) `
        'a CONFIRMED judgement given no date must succeed and store no key - the date is permitted, never required' `
        ((Test-HasKey $SjP17Last 'reviewOn') -ne (Test-HasKey $SjP16CtlLast 'reviewOn')) `
        'the two CONFIRMED judgements must differ on the key, or the optionality is not real'

    # =====================================================================
    # P26's CONTROL READING, taken HERE and not beside the case
    #
    # This is the last point in the fixture holding no past-dated judgement, so the true due
    # count is 0 - which is what makes it a control. A hook whose parse broke also prints no
    # due suffix, so this reading only discriminates when set against P26's case, taken at
    # the end of the fixture where the true count is at least 1. Nothing here writes to the
    # store.
    # =====================================================================
    $SjHookCtlOut   = Invoke-Hook -SjHome $SjHome
    $SjHookCtlBrief = (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text

    # =====================================================================
    # P18 - a date that has ARRIVED surfaces; one in the future does not
    #
    # This is the row that tests the DATE COMPARISON rather than merely that a line
    # printed. Attributed BY ROW with Get-RowFollowers, never against the joined
    # listing: the legend and the counts line both carry the literal DUE, so a
    # joined-string search would be true whatever any row rendered - the case could
    # not fail and the control could not pass.
    # =====================================================================
    $SjP18Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal whose review date has arrived'
    $SjP18J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP18Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewPast, '-Detail', 'deprioritised and now due', '-Path', $SjRepo)
    if ($SjP18J.Code -ne 0) { throw "fixture judge-signal (past date) failed (exit $($SjP18J.Code)): $($SjP18J.Text)" }

    $SjList4  = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)
    $SjLines4 = @($SjList4.Text -split "`n")
    $SjP18Foll = @(Get-RowFollowers -SjLines $SjLines4 -SjId $SjP18Sig)
    $SjP14Foll = @(Get-RowFollowers -SjLines $SjLines4 -SjId $SjP14Sig)
    $SjP18Due  = @($SjP18Foll | Where-Object { $_ -like "*review $SjReviewPast DUE*" }).Count
    $SjP14Due  = @($SjP14Foll | Where-Object { $_ -like '*DUE*' }).Count
    Add-Pair 'P18-arrived-date-surfaces' `
        (($SjP18Due -eq 1) -and (@($SjP18Foll | Where-Object { $_ -like "$SjJudgedLead*" }).Count -eq 1)) `
        "a judgement whose date has passed must render 'review $SjReviewPast DUE' on its OWN row; found $SjP18Due; followers=[$($SjP18Foll -join ' || ')]" `
        (($SjP14Foll.Count -ge 1) -and ($SjP14Due -eq 0)) `
        "a judgement dated $SjReviewFuture must render NO DUE on its own row; found $SjP14Due DUE marker(s) in $($SjP14Foll.Count) continuation line(s)" `
        ($SjP18Due -ne $SjP14Due) `
        'a past and a future date must render differently, or the row ignores the date entirely'

    # =====================================================================
    # P19 - a DEPRIORITISED judgement with NO date reads UNSCHEDULED
    #
    # Judgements written before the review date existed are exactly this shape, and the
    # design reads them as unscheduled rather than as due - so this row is what stops a
    # later change quietly reclassifying them. Row-attributed for the same reason as P18.
    #
    # THE CASE ASSERTS PRESENCE, NOT ABSENCE, and that is the whole point of the planting
    # step. With absence on both limbs, deleting the UNSCHEDULED marker from the wrapper
    # outright leaves the pair green. A marker no row demands to SEE is a marker no row
    # protects.
    # =====================================================================
    $SjP19Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal shaped like the eighteen that predate the field'
    $SjP19J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP19Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'deprioritised, date about to be stripped', '-Path', $SjRepo)
    if ($SjP19J.Code -ne 0) { throw "fixture judge-signal (P19) failed (exit $($SjP19J.Code)): $($SjP19J.Text)" }
    Remove-StoredReviewOn -SjHome $SjHome -SjId $SjP19Sig

    $SjList5  = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)
    $SjLines5 = @($SjList5.Text -split "`n")
    $SjP19Foll  = @(Get-RowFollowers -SjLines $SjLines5 -SjId $SjP19Sig)
    $SjP19Unsch = @($SjP19Foll | Where-Object { $_ -like '* UNSCHEDULED:*' }).Count
    $SjP14Foll5 = @(Get-RowFollowers -SjLines $SjLines5 -SjId $SjP14Sig)
    $SjP14Unsch = @($SjP14Foll5 | Where-Object { $_ -like '* UNSCHEDULED:*' }).Count
    Add-Pair 'P19-undated-deprioritisation-reads-unscheduled' `
        ($SjP19Unsch -eq 1) `
        "a DEPRIORITISED judgement with its date stripped must render UNSCHEDULED on its OWN row; found $SjP19Unsch; followers=[$($SjP19Foll -join ' || ')]" `
        (($SjP14Foll5.Count -ge 1) -and ($SjP14Unsch -eq 0)) `
        "a DEPRIORITISED judgement that KEPT its date must not render UNSCHEDULED; found $SjP14Unsch in $($SjP14Foll5.Count) continuation line(s)" `
        ($SjP19Unsch -ne $SjP14Unsch) `
        'the dated and the stripped judgement must render differently, or the marker is not reading the field'

    # =====================================================================
    # P21 - the two COUNTS track the store, and are not decoration
    #
    # Measured as a DELTA across one known act rather than as an absolute, so the row does
    # not have to know the whole fixture's composition and cannot rot as cases are added
    # above it. Planting one undated deprioritisation must move 'unscheduled' by exactly
    # one and leave 'due' where it was.
    #
    # WHY THIS EXISTS: with no row asserting a VALUE, replacing BOTH counts with the literal
    # string '0 ... ; 0 ...' leaves the suite green - and one of these two numbers is the one
    # scripts/keel-session-start.ps1 parses out of this same line, so the arithmetic behind
    # the operator's nudge would be unguarded. Get-ReviewCounts reads it with a pattern that
    # begins with the hook's and extends it.
    # =====================================================================
    $SjCountsBefore = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text
    $SjP21Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the unscheduled count delta'
    $SjP21J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP21Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'deprioritised for the count delta', '-Path', $SjRepo)
    if ($SjP21J.Code -ne 0) { throw "fixture judge-signal (P21) failed (exit $($SjP21J.Code)): $($SjP21J.Text)" }
    Remove-StoredReviewOn -SjHome $SjHome -SjId $SjP21Sig
    $SjCountsAfter = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text

    Add-Pair 'P21-counts-track-the-store' `
        (($SjCountsBefore.Unscheduled -ge 0) -and ($SjCountsAfter.Unscheduled -eq ($SjCountsBefore.Unscheduled + 1))) `
        "planting ONE undated deprioritisation must raise the unscheduled count by exactly 1; before=$($SjCountsBefore.Unscheduled) after=$($SjCountsAfter.Unscheduled)" `
        ($SjCountsAfter.Due -eq $SjCountsBefore.Due) `
        "the same act must leave the DUE count untouched - it is a different question; before=$($SjCountsBefore.Due) after=$($SjCountsAfter.Due)" `
        (($SjCountsAfter.Unscheduled - $SjCountsBefore.Unscheduled) -ne ($SjCountsAfter.Due - $SjCountsBefore.Due)) `
        'the two counts must move differently under one act, or they are not counting two different things'

    # And the DUE count must move on its own act, for the same reason. A past date is the
    # only thing that can raise it, and this is the number the session-start nudge prints.
    $SjP22Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal for the due count delta'
    $SjP22J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP22Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewPast, '-Detail', 'deprioritised and already due', '-Path', $SjRepo)
    if ($SjP22J.Code -ne 0) { throw "fixture judge-signal (P22) failed (exit $($SjP22J.Code)): $($SjP22J.Text)" }
    $SjCountsDue = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text

    Add-Pair 'P22-due-count-tracks-the-store' `
        ($SjCountsDue.Due -eq ($SjCountsAfter.Due + 1)) `
        "judging one signal with a PAST date must raise the due count by exactly 1; before=$($SjCountsAfter.Due) after=$($SjCountsDue.Due)" `
        ($SjCountsDue.Unscheduled -eq $SjCountsAfter.Unscheduled) `
        "that same act must leave the unscheduled count untouched; before=$($SjCountsAfter.Unscheduled) after=$($SjCountsDue.Unscheduled)" `
        (($SjCountsDue.Due - $SjCountsAfter.Due) -ne ($SjCountsDue.Unscheduled - $SjCountsAfter.Unscheduled)) `
        'a past-dated judgement must move due and not unscheduled, or the two states are the same state'

    # =====================================================================
    # P23 - the counts print in ALL THREE modes, with the same numbers
    #
    # WHY THIS EXISTS: if every count row reads 'signals -Brief', deleting the counts line
    # from the -Cluster branch, or from the full listing, leaves the suite green, and the
    # arithmetic is proved only through the machine-readable face.
    #
    # -Cluster IS THE MODE THAT MATTERS, and that is the whole reason the line is in all
    # three: it is the command scripts/keel-session-start.ps1 NAMES in its nudge. An
    # operator told that N deferrals are due follows that instruction and lands in the one
    # listing that could then show neither the count nor a single UNSCHEDULED marker. A
    # defect there is invisible to a reader, and to a suite that reads only -Brief.
    #
    # THE CONTROL VARIES THE MODE, not the store: the same three commands on the same store
    # must differ in how many JUDGED rows they print - the full listing has them, -Cluster
    # and -Brief do not. Without it, three identical readings would also be produced by a
    # verb that ignored the switches entirely.
    # =====================================================================
    $SjFullTxt = (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)).Text
    $SjClusTxt = (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Cluster', '-Path', $SjRepo)).Text
    $SjBrfTxt  = (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text

    $SjCFull = Get-ReviewCounts -SjText $SjFullTxt
    $SjCClus = Get-ReviewCounts -SjText $SjClusTxt
    $SjCBrf  = Get-ReviewCounts -SjText $SjBrfTxt

    $SjJudgedFull = @(@($SjFullTxt -split "`n") | Where-Object { $_ -like "$SjJudgedLead*" }).Count
    $SjJudgedClus = @(@($SjClusTxt -split "`n") | Where-Object { $_ -like "$SjJudgedLead*" }).Count
    $SjJudgedBrf  = @(@($SjBrfTxt  -split "`n") | Where-Object { $_ -like "$SjJudgedLead*" }).Count

    Add-Pair 'P23-counts-in-every-mode' `
        (($SjCFull.Due -ge 0) -and ($SjCClus.Due -ge 0) -and ($SjCBrf.Due -ge 0) -and
         ($SjCFull.Due -eq $SjCClus.Due) -and ($SjCFull.Due -eq $SjCBrf.Due) -and
         ($SjCFull.Unscheduled -eq $SjCClus.Unscheduled) -and ($SjCFull.Unscheduled -eq $SjCBrf.Unscheduled)) `
        "all three modes must carry the counts line with the SAME numbers; full=$($SjCFull.Due)/$($SjCFull.Unscheduled) cluster=$($SjCClus.Due)/$($SjCClus.Unscheduled) brief=$($SjCBrf.Due)/$($SjCBrf.Unscheduled) (-1 means the line was absent)" `
        (($SjJudgedFull -ge 1) -and ($SjJudgedClus -eq 0) -and ($SjJudgedBrf -eq 0)) `
        "the three modes must really be three modes: only the full listing prints JUDGED rows; full=$SjJudgedFull cluster=$SjJudgedClus brief=$SjJudgedBrf" `
        ($SjJudgedFull -ne $SjJudgedClus) `
        'the counts must agree across modes while the ROWS do not, or the switches are being ignored'

    # =====================================================================
    # P20 - -Brief prints the counts and NO rows
    #
    # This is the face scripts/keel-session-start.ps1 reads, and the reason it may be
    # run in every session in this repo: the full listing is hundreds of lines and the
    # hook needs two numbers. The control is the SAME command without -Brief on the
    # SAME store, which must print rows - so the row asserts suppression rather than
    # an empty store.
    # =====================================================================
    $SjBriefOut = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)
    $SjBriefRows = @(@($SjBriefOut.Text -split "`n") | Where-Object { $_ -match '^[!*< ]S\d{4}\b' }).Count
    $SjFullRows  = @($SjLines4 | Where-Object { $_ -match '^[!*< ]S\d{4}\b' }).Count
    $SjBriefHasCounts = ($SjBriefOut.Text -like '*deprioritised signal(s) DUE for review*')
    Add-Pair 'P20-brief-suppresses-rows' `
        (($SjBriefOut.Code -eq 0) -and ($SjBriefRows -eq 0) -and $SjBriefHasCounts) `
        "signals -Brief must exit 0, print the counts line and NO signal rows; exit $($SjBriefOut.Code), rows=$SjBriefRows, counts=$SjBriefHasCounts" `
        ($SjFullRows -ge 1) `
        "the same command WITHOUT -Brief on the same store must print rows; found $SjFullRows" `
        ($SjBriefRows -ne $SjFullRows) `
        'the two modes must differ in row count, or -Brief is suppressing nothing'

    # =====================================================================
    # P24 - the date comparison is INCLUSIVE: a review date of TODAY is due
    #
    # Every other past-date row uses 2020-01-01, so a '-le' in Get-ReviewState regressed to
    # '-lt' would delay every signal by one day and leave all of them green. That regression
    # fails this pair's case and discrimination rows.
    #
    # TODAY AND TOMORROW ARE COMPUTED AT RUN TIME, the one exception to the fixed-literal
    # rule above, and in the form the wrapper computes its own today (yyyy-MM-dd, local
    # date). A run that straddles midnight between the judge calls and the listing would
    # turn the control's tomorrow into today and fail the control; that is the cost of
    # testing a boundary that moves daily, and it is confined to this pair - the control
    # signal is resolved below, so no open signal dated tomorrow survives into P25 or P26.
    # =====================================================================
    $SjToday    = (Get-Date).ToString('yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture)
    $SjTomorrow = (Get-Date).AddDays(1).ToString('yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture)

    $SjP24Sig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal whose review date is today'
    $SjP24J = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP24Sig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjToday, '-Detail', 'deprioritised until today', '-Path', $SjRepo)
    if ($SjP24J.Code -ne 0) { throw "fixture judge-signal (P24 today) failed (exit $($SjP24J.Code)): $($SjP24J.Text)" }
    $SjP24CtlSig = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal whose review date is tomorrow'
    $SjP24CtlJ = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP24CtlSig, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjTomorrow, '-Detail', 'deprioritised until tomorrow', '-Path', $SjRepo)
    if ($SjP24CtlJ.Code -ne 0) { throw "fixture judge-signal (P24 tomorrow) failed (exit $($SjP24CtlJ.Code)): $($SjP24CtlJ.Text)" }

    $SjLines6     = @((Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)).Text -split "`n")
    $SjP24Foll    = @(Get-RowFollowers -SjLines $SjLines6 -SjId $SjP24Sig)
    $SjP24CtlFoll = @(Get-RowFollowers -SjLines $SjLines6 -SjId $SjP24CtlSig)
    $SjP24Due     = @($SjP24Foll    | Where-Object { $_ -like "*review $SjToday DUE*" }).Count
    $SjP24CtlDue  = @($SjP24CtlFoll | Where-Object { $_ -like '*DUE*' }).Count

    # Resolved NOW, locally - no -CloseIssue, so no network, the same call P9 makes - so that
    # a run crossing midnight cannot turn this signal due underneath P25's deltas or between
    # P26's two readings. A terminal signal is outside both counts.
    $SjP24Res = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'resolve-signal', '-Id', $SjP24CtlSig, '-As', 'REJECTED', '-Detail', 'P24 control retired', '-Path', $SjRepo)
    if ($SjP24Res.Code -ne 0) { throw "fixture resolve-signal (P24 control) failed (exit $($SjP24Res.Code)): $($SjP24Res.Text)" }

    Add-Pair 'P24-date-boundary-is-inclusive' `
        (($SjP24Due -eq 1) -and (@($SjP24Foll | Where-Object { $_ -like "$SjJudgedLead*" }).Count -eq 1)) `
        "a judgement dated TODAY ($SjToday) must render 'review $SjToday DUE' on its own row; found $SjP24Due; followers=[$($SjP24Foll -join ' || ')]" `
        (($SjP24CtlFoll.Count -ge 1) -and ($SjP24CtlDue -eq 0)) `
        "a judgement dated TOMORROW ($SjTomorrow) must render NO DUE on its own row; found $SjP24CtlDue in $($SjP24CtlFoll.Count) continuation line(s)" `
        ($SjP24Due -ne $SjP24CtlDue) `
        'today and tomorrow must render differently, or the comparison is not inclusive at the boundary'

    # =====================================================================
    # P25 - the per-signal count reads the LAST judgement, not the first
    #
    # Every other fixture signal carrying two judgements reads the same state on both
    # entries, so Get-SignalReviewState's $jgs[$jgs.Count - 1] replaced by $jgs[0] would
    # leave all of them green. Here the two entries of each trail read DIFFERENTLY, and the
    # two signals run in opposite orders.
    #
    # THE CONTROL REVERSES THE ORDER, holding the verb, the store and both dates fixed: X goes
    # future-then-past and must raise the due count by one; Y goes past-then-future and must
    # lower it by one. Reading the first judgement makes both deltas zero, and all three rows
    # fail. Both dates are the fixed literals, so midnight cannot move either.
    # =====================================================================
    $SjP25X = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal judged future then past'
    $SjP25XJ1 = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP25X, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'first judgement, future date', '-Path', $SjRepo)
    if ($SjP25XJ1.Code -ne 0) { throw "fixture judge-signal (P25 X first) failed (exit $($SjP25XJ1.Code)): $($SjP25XJ1.Text)" }
    $SjP25CA = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text
    $SjP25XJ2 = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP25X, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewPast, '-Detail', 'second judgement, past date', '-Path', $SjRepo)
    if ($SjP25XJ2.Code -ne 0) { throw "fixture judge-signal (P25 X second) failed (exit $($SjP25XJ2.Code)): $($SjP25XJ2.Text)" }
    $SjP25CB   = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text
    $SjP25XRec = Get-SignalRecord -SjHome $SjHome -SjId $SjP25X

    $SjP25Y = New-Signal -SjRepo $SjRepo -SjHome $SjHome -SjDetail 'scratch signal judged past then future'
    $SjP25YJ1 = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP25Y, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewPast, '-Detail', 'first judgement, past date', '-Path', $SjRepo)
    if ($SjP25YJ1.Code -ne 0) { throw "fixture judge-signal (P25 Y first) failed (exit $($SjP25YJ1.Code)): $($SjP25YJ1.Text)" }
    $SjP25CC = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text
    $SjP25YJ2 = Invoke-Wrapper -SjHome $SjHome -SjArgs @(
        'judge-signal', '-Id', $SjP25Y, '-Phase', 'W1.1', '-As', 'DEPRIORITISED',
        '-ReviewOn', $SjReviewFuture, '-Detail', 'second judgement, future date', '-Path', $SjRepo)
    if ($SjP25YJ2.Code -ne 0) { throw "fixture judge-signal (P25 Y second) failed (exit $($SjP25YJ2.Code)): $($SjP25YJ2.Text)" }
    $SjP25CD = Get-ReviewCounts -SjText (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text

    $SjP25DeltaX = $SjP25CB.Due - $SjP25CA.Due
    $SjP25DeltaY = $SjP25CD.Due - $SjP25CC.Due
    Add-Pair 'P25-count-reads-last-judgement' `
        (($SjP25CA.Due -ge 0) -and ($SjP25DeltaX -eq 1) -and (@($SjP25XRec.judgements).Count -eq 2)) `
        "re-judging a future-dated deferral with a PAST date must raise the due count by exactly 1; before=$($SjP25CA.Due) after=$($SjP25CB.Due), trail=$(@($SjP25XRec.judgements).Count)" `
        (($SjP25CC.Due -ge 0) -and ($SjP25DeltaY -eq -1)) `
        "re-judging a past-dated deferral with a FUTURE date must lower the due count by exactly 1; before=$($SjP25CC.Due) after=$($SjP25CD.Due)" `
        ($SjP25DeltaX -ne $SjP25DeltaY) `
        'the two orders must move the count in opposite directions, or the count is not reading the last judgement'

    # =====================================================================
    # P26 - the session-start hook still PARSES the wrapper's counts line
    #
    # The hook is RUN (Invoke-Hook), not imitated, so a change to its own pattern in
    # scripts/keel-session-start.ps1 fails here, and so does a change to the wrapper's
    # wording that the hook's pattern stops matching - the two sides of the one coupling.
    # 'deprioritised' spelled 'deprioritized' in the hook's pattern fails this pair's case
    # and discrimination rows; the control still passes.
    #
    # THE CONTROL IS THE READING TAKEN BEFORE P18, where the true due count is 0 and the hook
    # must print its open line with no due suffix. Against it, the case demands the hook
    # print the wrapper's non-zero number. Both readings also check the hook's OPEN number
    # against the wrapper's, which is the hook's other parse.
    # =====================================================================
    $SjHookOut   = Invoke-Hook -SjHome $SjHome
    $SjHookBrief = (Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Brief', '-Path', $SjRepo)).Text
    $SjHookC     = Get-HookCounts -SjText $SjHookOut.Text
    $SjHookW     = Get-ReviewCounts -SjText $SjHookBrief
    $SjHookWOpen = Get-BriefOpen -SjText $SjHookBrief

    $SjHookCtlC     = Get-HookCounts -SjText $SjHookCtlOut.Text
    $SjHookCtlW     = Get-ReviewCounts -SjText $SjHookCtlBrief
    $SjHookCtlWOpen = Get-BriefOpen -SjText $SjHookCtlBrief

    Add-Pair 'P26-hook-parses-the-due-count' `
        (($SjHookOut.Code -eq 0) -and ($SjHookW.Due -ge 1) -and ($SjHookC.Due -eq $SjHookW.Due) -and ($SjHookC.Open -ge 1) -and ($SjHookC.Open -eq $SjHookWOpen)) `
        "the hook must print the wrapper's due count ($($SjHookW.Due), at least 1) and open count ($SjHookWOpen); it printed due=$($SjHookC.Due) open=$($SjHookC.Open), exit $($SjHookOut.Code); output=[$($SjHookOut.Text)]" `
        (($SjHookCtlOut.Code -eq 0) -and ($SjHookCtlW.Due -eq 0) -and ($SjHookCtlC.Due -eq 0) -and ($SjHookCtlC.Open -ge 1) -and ($SjHookCtlC.Open -eq $SjHookCtlWOpen)) `
        "before any past date the wrapper's due count must be 0 and the hook must print its open line ($SjHookCtlWOpen) with no due suffix; wrapper due=$($SjHookCtlW.Due), hook due=$($SjHookCtlC.Due) open=$($SjHookCtlC.Open); output=[$($SjHookCtlOut.Text)]" `
        ($SjHookC.Due -ne $SjHookCtlC.Due) `
        'the hook must print different due numbers when the store holds different due counts, or it is not parsing the line'

    # =====================================================================
    # P27 - signals -Id SCOPES the listing to the one signal
    #
    # The control is the same verb on the same store with no -Id, which must print more than
    # one row - so the case asserts a filter rather than a store that happens to hold one
    # signal. Against a wrapper that ignores -Id, the case fails.
    # =====================================================================
    $SjP27Out     = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Id', $SjBase, '-Path', $SjRepo)
    $SjP27Rows    = @(@($SjP27Out.Text -split "`n") | Where-Object { $_ -match '^[!*< ]S\d{4}\b' })
    $SjP27All     = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Path', $SjRepo)
    $SjP27AllRows = @(@($SjP27All.Text -split "`n") | Where-Object { $_ -match '^[!*< ]S\d{4}\b' })
    Add-Pair 'P27-id-scopes-the-listing' `
        (($SjP27Out.Code -eq 0) -and ($SjP27Rows.Count -eq 1) -and ($SjP27Rows[0] -like "*$SjBase*")) `
        "signals -Id $SjBase must exit 0 and print exactly that one signal row; exit $($SjP27Out.Code), rows=$($SjP27Rows.Count)" `
        (($SjP27All.Code -eq 0) -and ($SjP27AllRows.Count -ge 2)) `
        "the same verb with no -Id on the same store must print more than one row; found $($SjP27AllRows.Count)" `
        ($SjP27Rows.Count -ne $SjP27AllRows.Count) `
        'the two calls must differ in row count, or -Id is being ignored'

    # =====================================================================
    # P28 - signals -Id REFUSES what is not a signal id, and what has no record
    #
    # The codes and messages mirror signals-push -Id: bad shape at 90, unknown id at 94.
    # The control is P27's SUCCESS from the same verb on the same store with a real id, so
    # the refusals are shown to read the value rather than refuse every -Id.
    # =====================================================================
    $SjP28Bad  = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Id', 'NOTANID', '-Path', $SjRepo)
    $SjP28None = Invoke-Wrapper -SjHome $SjHome -SjArgs @('signals', '-Id', 'S9999', '-Path', $SjRepo)
    Add-Pair 'P28-id-is-validated' `
        (($SjP28Bad.Code -eq 90) -and ($SjP28None.Code -eq 94)) `
        "signals -Id NOTANID must refuse at 90 and -Id S9999 at 94; got $($SjP28Bad.Code) and $($SjP28None.Code)" `
        ($SjP27Out.Code -eq 0) `
        "signals -Id with a real id on the same store must succeed; got $($SjP27Out.Code)" `
        (($SjP28Bad.Code -ne $SjP27Out.Code) -and ($SjP28None.Code -ne $SjP27Out.Code)) `
        'both refusals must differ from the success, or the verb refuses every -Id'
}

# ---------------------------------------------------------------------------
# The LINK group's helpers. A record's issue is its repo and number, read from the stored
# link; these rows need a gh that ANSWERS, which the outward suite's fake does not (it refuses
# everything, and that suite throws if a row reaches it). So this group writes its own fake:
# it logs every call, answers 'issue view <n> --repo <owner/name>' by typing a fixture file
# named <owner>_<name>_<n>.json and exits 1 when there is none, and answers 'issue close' and
# 'api' with exit 0. Every child of the group runs with it FIRST on PATH, where Resolve-Gh asks
# first, and with KEEL_OUTWARD=allow; every repo in the fixtures is under example/, and the
# harness row below proves the fake is what answered before any other row is read.
# ---------------------------------------------------------------------------
function New-AnsweringGh {
    param([string]$SjDir, [string]$SjLog, [string]$SjFix)
    New-Item -ItemType Directory -Path $SjDir -Force | Out-Null
    New-Item -ItemType Directory -Path $SjFix -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $SjDir 'gh.cmd') -Encoding ASCII -Value @(
        '@echo off',
        ('echo %*>>"' + $SjLog + '"'),
        'if "%1"=="issue" if "%2"=="view" goto view',
        'if "%1"=="issue" if "%2"=="close" exit /b 0',
        'if "%1"=="api" goto api',
        'exit /b 7',
        ':view',
        'set "SJREPO=%5"',
        'set "SJREPO=%SJREPO:/=_%"',
        ('if exist "' + $SjFix + '\%SJREPO%_%3.json" ( type "' + $SjFix + '\%SJREPO%_%3.json" & exit /b 0 )'),
        'echo fake gh: no such fixture 1>&2',
        'exit /b 1',
        ':api',
        'echo https://github.com/example/fake-comment',
        'exit /b 0')
}

# One fixture issue the fake answers for. ASCII only; the titles here are ASCII.
function Set-FixtureIssue {
    param([string]$SjFix, [string]$SjRepoSlug, [int]$SjNum, [string]$SjTitle)
    $SjObj = [ordered]@{ number = $SjNum; title = $SjTitle; state = 'OPEN'; url = "https://github.com/$SjRepoSlug/issues/$SjNum" }
    $SjName = ($SjRepoSlug -replace '/', '_') + '_' + $SjNum + '.json'
    Set-Content -LiteralPath (Join-Path $SjFix $SjName) -Encoding ASCII -Value ($SjObj | ConvertTo-Json -Compress)
}

function Invoke-WrapperGh {
    param([string[]]$SjArgs, [string]$SjHome, [string]$SjGhDir)
    $SjPrevPath = $env:PATH
    $SjPrevOut  = $env:KEEL_OUTWARD
    try {
        Set-EnvVar 'PATH' ($SjGhDir + ';' + $SjPrevPath)
        Set-EnvVar 'KEEL_OUTWARD' 'allow'
        return (Invoke-Wrapper -SjHome $SjHome -SjArgs $SjArgs)
    }
    finally {
        Set-EnvVar 'PATH' $SjPrevPath
        Set-EnvVar 'KEEL_OUTWARD' $SjPrevOut
    }
}

function Get-GhLogLines {
    param([string]$SjLog)
    if (-not (Test-Path -LiteralPath $SjLog)) { return @() }
    return @(Get-Content -LiteralPath $SjLog | ForEach-Object { ([string]$_).TrimEnd() })
}

# Writes an issue number and, unless the link is empty, a stored link onto a filed signal. The
# wrapper writes these only after a real GitHub call (signals-push, adopt-signal), so a suite
# that must not reach GitHub builds the precondition itself, in its own scratch store, as
# test-outward-guard.ps1's New-SignalWithIssue does.
function Set-LinkedRecord {
    param([string]$SjHome, [string]$SjId, [int]$SjNum, [string]$SjLink)
    $SjPath = Get-SignalPath -SjHome $SjHome -SjId $SjId
    $SjRec = Get-SignalRecord -SjHome $SjHome -SjId $SjId
    Add-Member -InputObject $SjRec -NotePropertyName 'issue' -NotePropertyValue $SjNum -Force
    $SjUrlValue = $null
    if ($SjLink -ne '') { $SjUrlValue = $SjLink }
    Add-Member -InputObject $SjRec -NotePropertyName 'issueUrl' -NotePropertyValue $SjUrlValue -Force
    Add-Member -InputObject $SjRec -NotePropertyName 'pushedAt' -NotePropertyValue '2026-01-01T00:00:00' -Force
    [System.IO.File]::WriteAllText($SjPath, ($SjRec | ConvertTo-Json -Depth 14), (New-Object System.Text.UTF8Encoding($false)))
}

function Get-FileSha {
    param([string]$SjPath)
    # .NET rather than Get-FileHash: that cmdlet is not always loaded in a powershell.exe started
    # from a hook or a tool shell, and a missing cmdlet would end the run.
    $SjAlg = [System.Security.Cryptography.SHA256]::Create()
    try { return (-join ($SjAlg.ComputeHash([System.IO.File]::ReadAllBytes($SjPath)) | ForEach-Object { $_.ToString('x2') })) }
    finally { $SjAlg.Dispose() }
}

# The names of the properties two parsed records disagree on, compared by their compressed JSON,
# over the properties either one has.
function Get-PropDiff {
    param($SjA, $SjB)
    $SjNames = @()
    foreach ($SjP in @($SjA.PSObject.Properties)) { if ($SjNames -notcontains $SjP.Name) { $SjNames += $SjP.Name } }
    foreach ($SjP in @($SjB.PSObject.Properties)) { if ($SjNames -notcontains $SjP.Name) { $SjNames += $SjP.Name } }
    $SjDiff = @()
    foreach ($SjN in $SjNames) {
        $SjVa = ''
        $SjVb = ''
        if ($null -ne $SjA.PSObject.Properties[$SjN]) { $SjVa = ConvertTo-Json -Compress -Depth 14 -InputObject $SjA.PSObject.Properties[$SjN].Value }
        else { $SjVa = '<absent>' }
        if ($null -ne $SjB.PSObject.Properties[$SjN]) { $SjVb = ConvertTo-Json -Compress -Depth 14 -InputObject $SjB.PSObject.Properties[$SjN].Value }
        else { $SjVb = '<absent>' }
        if ($SjVa -cne $SjVb) { $SjDiff += $SjN }
    }
    return $SjDiff
}

# The write lock's name for the scratch store, computed as the wrapper's Get-WriteLockName
# computes it and as scripts/test-concurrent-writes.ps1 computes it - a DECLARED coupling: if the
# wrapper's naming moves, LINK7's case stops holding the lock and fails, loudly.
function Get-StoreLockName {
    param([string]$SjHome)
    $SjStore = [System.IO.Path]::GetFullPath((Join-Path (Join-Path $SjHome '.keel') 'signals')).ToLowerInvariant()
    $SjAlg = [System.Security.Cryptography.SHA256]::Create()
    try { $SjHex = -join ($SjAlg.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($SjStore)) | ForEach-Object { $_.ToString('x2') }) }
    finally { $SjAlg.Dispose() }
    return ('Global\keel-write-' + $SjHex)
}

# The new lines a log gained since a count was taken.
# The visibility read signals-push and resolve-signal -CloseIssue make before they publish
# ('repo view <slug> ...') publishes nothing, and these rows count the acts, so it is left out
# unless -SjEvery asks for every line.
function Get-NewLines {
    param([string]$SjLog, [int]$SjSince, [switch]$SjEvery)
    $SjAll = @(Get-GhLogLines -SjLog $SjLog)
    if ($SjAll.Count -le $SjSince) { return @() }
    $SjNew = @($SjAll[$SjSince..($SjAll.Count - 1)])
    if ($SjEvery) { return $SjNew }
    return @($SjNew | Where-Object { -not $_.StartsWith('repo view ') })
}

# The one line of a relink listing that starts with a record's id.
function Get-RelinkRow {
    param([string]$SjText, [string]$SjId)
    foreach ($SjL in @($SjText -split "`n")) { if ($SjL.StartsWith("$SjId  ")) { return $SjL } }
    return ''
}

# ---------------------------------------------------------------------------
# GROUP LINK - a record's issue is its repo and number
#
# Its own scratch home and project, destination example/new. Each pair has its own records, so
# no row inherits a state an earlier row left: a resolved record would take the retry path, and a
# re-pointed one would leave the relink set. The numbers are held in variables and every id is
# parsed from the wrapper's output, because validator section 18 refuses record ids and
# issue-number phrases in product files.
# ---------------------------------------------------------------------------
function Invoke-LinkCases {
    param([string]$SjTempRoot)

    $SjLHome = Join-Path $SjTempRoot 'link-home'
    $SjLRepo = Join-Path $SjTempRoot 'link-project'
    $SjGhDir = Join-Path $SjTempRoot 'link-gh'
    $SjFix   = Join-Path $SjTempRoot 'link-fixtures'
    $SjLog   = Join-Path $SjTempRoot 'link-gh.log'
    New-AnsweringGh -SjDir $SjGhDir -SjLog $SjLog -SjFix $SjFix
    New-Fixture -SjRepo $SjLRepo -SjHome $SjLHome
    $SjTgt = Invoke-Wrapper -SjHome $SjLHome -SjArgs @('signals-target', '-Repo', 'example/new')
    if ($SjTgt.Code -ne 0) { throw "fixture signals-target failed (exit $($SjTgt.Code)): $($SjTgt.Text)" }
    $SjStoreDir = Join-Path (Join-Path $SjLHome '.keel') 'signals'
    $SjOldBase = 'https://github.com/example/old/issues/'
    $SjNewBase = 'https://github.com/example/new/issues/'
    $SjOthBase = 'https://github.com/example/other/issues/'

    # --- HARNESS: the answering fake is what gh resolves to ---------------------------------
    $SjHN = 40
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjHN -SjTitle 'harness fixture'
    $SjH = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'adopt-signal', '-Issue', "$SjHN", '-Repo', 'example/new', '-Project', 'link', '-Phase', 'W1.1', '-Kind', 'gap', '-Path', $SjLRepo)
    $SjHLog = @(Get-GhLogLines -SjLog $SjLog)
    Add-Result 'LINK-HARNESS-CONTROL-answering-gh-reached' `
        (($SjH.Code -eq 0) -and ($SjHLog -contains "issue view $SjHN --repo example/new --json number,title,state,url")) `
        "a fresh adopt through the answering fake must exit 0 and be logged; exit $($SjH.Code), log=[$($SjHLog -join ' || ')]"

    # --- LINK1: adopt refuses only the same repo and number ----------------------------------
    $SjN1 = 41
    $SjHeld = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link held on old'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjHeld -SjNum $SjN1 -SjLink ($SjOldBase + $SjN1)
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjN1 -SjTitle 'same number on another repo'
    $SjL1Case = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'adopt-signal', '-Issue', "$SjN1", '-Repo', 'example/new', '-Project', 'link', '-Phase', 'W1.1', '-Kind', 'gap', '-Path', $SjLRepo)
    $SjL1New = ''
    if ($SjL1Case.Text -match 'as (S\d{4}) \(') { $SjL1New = $Matches[1] }
    $SjL1NewUrl = ''
    $SjL1NewNum = 0
    if ($SjL1New -ne '') {
        $SjL1Rec = Get-SignalRecord -SjHome $SjLHome -SjId $SjL1New
        $SjL1NewUrl = [string]$SjL1Rec.issueUrl
        $SjL1NewNum = [int]$SjL1Rec.issue
    }
    $SjL1Files = @(Get-ChildItem -LiteralPath $SjStoreDir -Filter '*.json').Count
    $SjL1Log = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL1Ctl = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'adopt-signal', '-Issue', "$SjN1", '-Repo', 'example/old', '-Project', 'link', '-Phase', 'W1.1', '-Kind', 'gap', '-Path', $SjLRepo)
    $SjL1FilesAfter = @(Get-ChildItem -LiteralPath $SjStoreDir -Filter '*.json').Count
    $SjL1LogAfter = @(Get-GhLogLines -SjLog $SjLog).Count
    Add-Pair 'LINK1-adopt-compares-repo-and-number' `
        (($SjL1Case.Code -eq 0) -and ($SjL1NewUrl -eq ($SjNewBase + $SjN1)) -and ($SjL1NewNum -eq $SjN1)) `
        "adopting the number from example/new over a record holding it on example/old must exit 0 and store a link on example/new; exit $($SjL1Case.Code), id=$SjL1New, url=$SjL1NewUrl; output=[$($SjL1Case.Text)]" `
        (($SjL1Ctl.Code -eq 90) -and ($SjL1Ctl.Text -like "*$SjHeld*") -and ($SjL1FilesAfter -eq $SjL1Files) -and ($SjL1LogAfter -eq $SjL1Log)) `
        "adopting it from example/old, where the held record is, must refuse at 90 naming $SjHeld, add no file and call no gh; exit $($SjL1Ctl.Code), files $SjL1Files->$SjL1FilesAfter, log $SjL1Log->$SjL1LogAfter; output=[$($SjL1Ctl.Text)]" `
        ($SjL1Case.Code -ne $SjL1Ctl.Code) `
        'the same number from two repos must be answered differently, or the scan is not reading the repo'

    # --- LINK2: -CloseIssue acts on the record's own repo ------------------------------------
    $SjN2 = 42
    $SjL2Id = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link linked to other'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL2Id -SjNum $SjN2 -SjLink ($SjOthBase + $SjN2)
    $SjL2Since = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL2Case = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'resolve-signal', '-Id', $SjL2Id, '-As', 'REJECTED', '-Detail', 'x', '-CloseIssue', '-Path', $SjLRepo)
    $SjL2Lines = @(Get-NewLines -SjLog $SjLog -SjSince $SjL2Since)
    $SjN2c = 43
    $SjL2CtlId = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link with no link'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL2CtlId -SjNum $SjN2c -SjLink ''
    $SjL2CtlSince = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL2Ctl = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'resolve-signal', '-Id', $SjL2CtlId, '-As', 'REJECTED', '-Detail', 'x', '-CloseIssue', '-Path', $SjLRepo)
    $SjL2CtlLines = @(Get-NewLines -SjLog $SjLog -SjSince $SjL2CtlSince)
    $SjL2CaseOk = ($SjL2Case.Code -eq 0) -and ($SjL2Lines.Count -eq 2)
    if ($SjL2CaseOk) {
        $SjL2CaseOk = ($SjL2Lines[0] -like "api --method POST repos/example/other/issues/$SjN2/comments --input *") -and
            ($SjL2Lines[1] -ceq "issue close $SjN2 --repo example/other") -and
            (@($SjL2Lines | Where-Object { $_ -like '*example/new*' }).Count -eq 0)
    }
    $SjL2CtlOk = ($SjL2Ctl.Code -eq 0) -and ($SjL2CtlLines.Count -eq 2)
    if ($SjL2CtlOk) {
        $SjL2CtlOk = ($SjL2CtlLines[0] -like "api --method POST repos/example/new/issues/$SjN2c/comments --input *") -and
            ($SjL2CtlLines[1] -ceq "issue close $SjN2c --repo example/new")
    }
    Add-Pair 'LINK2-close-acts-on-the-records-repo' `
        $SjL2CaseOk `
        "a record linked to example/other, with the destination example/new, must comment on and close on example/other and nowhere else; exit $($SjL2Case.Code), lines=[$($SjL2Lines -join ' || ')]" `
        $SjL2CtlOk `
        "a record with no link must still comment on and close on the destination, example/new; exit $($SjL2Ctl.Code), lines=[$($SjL2CtlLines -join ' || ')]" `
        ((($SjL2Lines -join ' ') -like '*example/other*') -ne (($SjL2CtlLines -join ' ') -like '*example/other*')) `
        'the linked and the unlinked record must reach different repos, or the close is not reading the link'

    # --- LINK3: a -Repo that disagrees with the link is refused before anything happens -----
    $SjN3 = 44
    $SjL3Id = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link disagreeing repo'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL3Id -SjNum $SjN3 -SjLink ($SjOthBase + $SjN3)
    $SjL3Path = Get-SignalPath -SjHome $SjLHome -SjId $SjL3Id
    $SjL3Sha = Get-FileSha -SjPath $SjL3Path
    $SjL3Since = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL3Case = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'resolve-signal', '-Id', $SjL3Id, '-As', 'REJECTED', '-Detail', 'x', '-CloseIssue', '-Repo', 'example/new', '-Path', $SjLRepo)
    $SjL3CaseLines = @(Get-NewLines -SjLog $SjLog -SjSince $SjL3Since -SjEvery)
    $SjL3ShaAfter = Get-FileSha -SjPath $SjL3Path
    $SjL3CtlSince = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL3Ctl = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'resolve-signal', '-Id', $SjL3Id, '-As', 'REJECTED', '-Detail', 'x', '-CloseIssue', '-Repo', 'example/other', '-Path', $SjLRepo)
    $SjL3CtlLines = @(Get-NewLines -SjLog $SjLog -SjSince $SjL3CtlSince)
    $SjL3CtlOk = ($SjL3Ctl.Code -eq 0) -and ($SjL3CtlLines.Count -eq 2)
    if ($SjL3CtlOk) {
        $SjL3CtlOk = ($SjL3CtlLines[0] -like "api --method POST repos/example/other/issues/$SjN3/comments --input *") -and ($SjL3CtlLines[1] -ceq "issue close $SjN3 --repo example/other")
    }
    Add-Pair 'LINK3-disagreeing-repo-refused' `
        (($SjL3Case.Code -eq 90) -and ($SjL3Case.Text -like '*signals-relink -From example/other -Repo example/new*') -and ($SjL3CaseLines.Count -eq 0) -and ($SjL3ShaAfter -eq $SjL3Sha)) `
        "-Repo example/new on a record linked to example/other must refuse at 90 naming the relink command, call no gh and leave the record's bytes alone; exit $($SjL3Case.Code), new log lines=$($SjL3CaseLines.Count), sha same=$($SjL3ShaAfter -eq $SjL3Sha); output=[$($SjL3Case.Text)]" `
        $SjL3CtlOk `
        "-Repo example/other, which agrees with the record, must exit 0 and make both calls there; exit $($SjL3Ctl.Code), lines=[$($SjL3CtlLines -join ' || ')]" `
        ($SjL3Case.Code -ne $SjL3Ctl.Code) `
        'an agreeing and a disagreeing -Repo must be answered differently, or the check refuses every -Repo'

    # --- LINK4: a record with no link, or linked to the destination, closes as before -------
    # The expected lines are the ones the wrapper as it stood before this change logged for
    # records of exactly these two shapes, read from that wrapper's own run.
    $SjN4a = 45
    $SjN4b = 46
    $SjL4a = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link no link four'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL4a -SjNum $SjN4a -SjLink ''
    $SjL4b = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link on destination four'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL4b -SjNum $SjN4b -SjLink ($SjNewBase + $SjN4b)
    $SjL4Since = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL4Ra = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjL4a, '-As', 'REJECTED', '-Detail', 'x', '-CloseIssue', '-Path', $SjLRepo)
    $SjL4Rb = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjL4b, '-As', 'REJECTED', '-Detail', 'x', '-CloseIssue', '-Path', $SjLRepo)
    $SjL4Lines = @(Get-NewLines -SjLog $SjLog -SjSince $SjL4Since)
    $SjL4Want = @(
        "api --method POST repos/example/new/issues/$SjN4a/comments --input - --jq .html_url",
        "issue close $SjN4a --repo example/new",
        "api --method POST repos/example/new/issues/$SjN4b/comments --input - --jq .html_url",
        "issue close $SjN4b --repo example/new")
    $SjL4Same = ($SjL4Lines.Count -eq $SjL4Want.Count)
    if ($SjL4Same) { for ($SjI = 0; $SjI -lt $SjL4Want.Count; $SjI++) { if ($SjL4Lines[$SjI] -cne $SjL4Want[$SjI]) { $SjL4Same = $false } } }
    # The control: LINK2's record, compared with the destination shape for ITS number, must NOT
    # equal it - so this comparison can tell a record that moved from one that did not.
    $SjL4Dest2 = @(
        "api --method POST repos/example/new/issues/$SjN2/comments --input - --jq .html_url",
        "issue close $SjN2 --repo example/new")
    $SjL4CtlSame = ($SjL2Lines.Count -eq 2)
    if ($SjL4CtlSame) { $SjL4CtlSame = ($SjL2Lines[0] -ceq $SjL4Dest2[0]) -and ($SjL2Lines[1] -ceq $SjL4Dest2[1]) }
    Add-Pair 'LINK4-unlinked-and-destination-close-as-before' `
        (($SjL4Ra.Code -eq 0) -and ($SjL4Rb.Code -eq 0) -and $SjL4Same) `
        "both records must log exactly the destination lines the earlier wrapper logged; exits $($SjL4Ra.Code)/$($SjL4Rb.Code), got=[$($SjL4Lines -join ' || ')], want=[$($SjL4Want -join ' || ')]" `
        (-not $SjL4CtlSame) `
        "LINK2's record, linked to example/other, must NOT log the destination shape; got=[$($SjL2Lines -join ' || ')]" `
        ($SjL4Same -ne $SjL4CtlSame) `
        'the comparison must accept the unmoved records and reject the moved one, or it accepts everything'

    # --- LINK5: signals-relink previews, then re-points the matching records ----------------
    # Its records move from a repo of their own, example/moved, so the set the route finds is
    # exactly these three and no record an earlier pair left linked to example/old.
    $SjMovBase = 'https://github.com/example/moved/issues/'
    $SjN5 = @(51, 52, 53)
    $SjL5Ids = @()
    $SjL5Det = @('link relink alpha', 'link relink beta', 'link relink gamma')
    for ($SjI = 0; $SjI -lt 3; $SjI++) {
        $SjOneId = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail $SjL5Det[$SjI]
        Set-LinkedRecord -SjHome $SjLHome -SjId $SjOneId -SjNum $SjN5[$SjI] -SjLink ($SjMovBase + $SjN5[$SjI])
        $SjL5Ids += $SjOneId
    }
    $SjN5o = 54
    $SjL5Oth = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link relink other repo'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL5Oth -SjNum $SjN5o -SjLink ($SjOthBase + $SjN5o)
    # alpha matches exactly, beta's title there is signal-shaped and differs only after a shared
    # prefix (so a test reading only the '[signal:' prefix or a leading part would call it a match),
    # gamma matches once whitespace runs are collapsed. The other-repo record's number is answerable too, so a relink that ignored -From
    # would list it.
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjN5[0] -SjTitle '[signal:gap] link relink alpha'
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjN5[1] -SjTitle '[signal:gap] link relink beta, then edited'
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjN5[2] -SjTitle '[signal:gap]  link   relink gamma '
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjN5o -SjTitle '[signal:gap] link relink other repo'
    $SjL5All = @($SjL5Ids) + @($SjL5Oth)
    $SjL5Sha = @{}
    $SjL5Before = @{}
    foreach ($SjOneId in $SjL5All) {
        $SjL5Sha[$SjOneId] = Get-FileSha -SjPath (Get-SignalPath -SjHome $SjLHome -SjId $SjOneId)
        $SjL5Before[$SjOneId] = Get-SignalRecord -SjHome $SjLHome -SjId $SjOneId
    }
    $SjL5Since = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL5Prev = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-From', 'example/moved', '-Path', $SjLRepo)
    $SjL5PrevLines = @(Get-NewLines -SjLog $SjLog -SjSince $SjL5Since)
    $SjL5Marks = @('MATCH', 'MISMATCH', 'MATCH')
    $SjL5RowsOk = $true
    for ($SjI = 0; $SjI -lt 3; $SjI++) {
        $SjRow = Get-RelinkRow -SjText $SjL5Prev.Text -SjId $SjL5Ids[$SjI]
        $SjWantLead = "$($SjL5Ids[$SjI])  #$($SjN5[$SjI])  $SjMovBase$($SjN5[$SjI]) -> $SjNewBase$($SjN5[$SjI])  $($SjL5Marks[$SjI])"
        if (-not (($SjRow -ceq $SjWantLead) -or $SjRow.StartsWith("$SjWantLead  "))) { $SjL5RowsOk = $false }
    }
    $SjL5NoOther = (-not ($SjL5Prev.Text -like "*$SjL5Oth*")) -and ($SjL5Prev.Text -like '*3 record(s) link to issues on example/moved*')
    $SjL5HashSame = $true
    foreach ($SjOneId in $SjL5All) { if ((Get-FileSha -SjPath (Get-SignalPath -SjHome $SjLHome -SjId $SjOneId)) -ne $SjL5Sha[$SjOneId]) { $SjL5HashSame = $false } }
    # The route REACHES gh when the guard allows it: one read per old-repo record.
    $SjL5Reads = $true
    for ($SjI = 0; $SjI -lt 3; $SjI++) { if ($SjL5PrevLines -notcontains "issue view $($SjN5[$SjI]) --repo example/new --json number,title,state,url") { $SjL5Reads = $false } }
    $SjL5Apply = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-From', 'example/moved', '-Apply', '-Path', $SjLRepo)
    $SjL5Moved = $true
    foreach ($SjI in @(0, 2)) {
        $SjAfter = Get-SignalRecord -SjHome $SjLHome -SjId $SjL5Ids[$SjI]
        $SjDiff = @(Get-PropDiff $SjL5Before[$SjL5Ids[$SjI]] $SjAfter)
        if (($SjDiff.Count -ne 1) -or ($SjDiff[0] -ne 'issueUrl') -or ([string]$SjAfter.issueUrl -ne ($SjNewBase + $SjN5[$SjI]))) { $SjL5Moved = $false }
    }
    $SjL5BetaSame = ((Get-FileSha -SjPath (Get-SignalPath -SjHome $SjLHome -SjId $SjL5Ids[1])) -eq $SjL5Sha[$SjL5Ids[1]])
    $SjL5OthSame = ((Get-FileSha -SjPath (Get-SignalPath -SjHome $SjLHome -SjId $SjL5Oth)) -eq $SjL5Sha[$SjL5Oth])
    $SjL5AlphaSame = ((Get-FileSha -SjPath (Get-SignalPath -SjHome $SjLHome -SjId $SjL5Ids[0])) -eq $SjL5Sha[$SjL5Ids[0]])
    Add-Pair 'LINK5-relink-previews-then-repoints-matches' `
        (($SjL5Prev.Code -eq 0) -and $SjL5RowsOk -and $SjL5NoOther -and $SjL5HashSame -and $SjL5Reads -and ($SjL5Apply.Code -eq 0) -and $SjL5Moved) `
        "preview must exit 0, list the three old-repo records MATCH/MISMATCH/MATCH with old and new links, not list the other-repo record, change no file and read each once; -Apply must change alpha and gamma in issueUrl alone. preview exit=$($SjL5Prev.Code) rows=$SjL5RowsOk noOther=$SjL5NoOther hashSame=$SjL5HashSame reads=$SjL5Reads apply exit=$($SjL5Apply.Code) moved=$SjL5Moved; preview=[$($SjL5Prev.Text)]" `
        ($SjL5BetaSame -and $SjL5OthSame) `
        "the mismatching record and the other-repo record must keep their bytes after -Apply; beta same=$SjL5BetaSame, other same=$SjL5OthSame; apply=[$($SjL5Apply.Text)]" `
        ($SjL5AlphaSame -ne $SjL5BetaSame) `
        'a matching and a mismatching record must end differently, or the title test is not deciding'

    # --- LINK6: a mismatching record is re-pointed when named --------------------------------
    $SjL6Beta = $SjL5Ids[1]
    $SjL6Apply = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-From', 'example/moved', '-Id', $SjL6Beta, '-Apply', '-Path', $SjLRepo)
    $SjL6After = Get-SignalRecord -SjHome $SjLHome -SjId $SjL6Beta
    $SjL6Diff = @(Get-PropDiff $SjL5Before[$SjL6Beta] $SjL6After)
    $SjL6OthSame = ((Get-FileSha -SjPath (Get-SignalPath -SjHome $SjLHome -SjId $SjL5Oth)) -eq $SjL5Sha[$SjL5Oth])
    $SjL6Moved = ($SjL6Apply.Code -eq 0) -and ($SjL6Diff.Count -eq 1)
    if ($SjL6Moved) { $SjL6Moved = ($SjL6Diff[0] -eq 'issueUrl') -and ([string]$SjL6After.issueUrl -eq ($SjNewBase + $SjN5[1])) }
    Add-Pair 'LINK6-named-mismatch-repointed' `
        ($SjL6Moved -and $SjL6OthSame) `
        "-Apply -Id naming the mismatching record must change it in issueUrl alone, to example/new, and leave the other-repo record alone; exit $($SjL6Apply.Code), diff=[$($SjL6Diff -join ',')], url=$($SjL6After.issueUrl), other same=$SjL6OthSame; output=[$($SjL6Apply.Text)]" `
        $SjL5BetaSame `
        'without the name, the same record was left alone by the earlier -Apply' `
        ($SjL6Moved -ne (-not $SjL5BetaSame)) `
        'the named and the unnamed run must end differently for the same record, or -Id is not deciding'

    # --- LINK7: -Apply waits for the store lock, and writes once it is free -----------------
    $SjN7 = 57
    $SjL7Id = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link lock fixture'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL7Id -SjNum $SjN7 -SjLink ("https://github.com/example/lockold/issues/$SjN7")
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjN7 -SjTitle '[signal:gap] link lock fixture'
    $SjL7Path = Get-SignalPath -SjHome $SjLHome -SjId $SjL7Id
    $SjL7Sha = Get-FileSha -SjPath $SjL7Path
    $SjL7Mutex = [System.Threading.Mutex]::new($false, (Get-StoreLockName -SjHome $SjLHome))
    $SjL7Held = $SjL7Mutex.WaitOne([TimeSpan]::FromSeconds(5))
    $SjL7Case = $null
    try {
        $SjL7Case = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-From', 'example/lockold', '-Apply', '-Path', $SjLRepo)
    }
    finally {
        if ($SjL7Held) { $SjL7Mutex.ReleaseMutex() }
        $SjL7Mutex.Dispose()
    }
    $SjL7ShaCase = Get-FileSha -SjPath $SjL7Path
    $SjL7Ctl = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-From', 'example/lockold', '-Apply', '-Path', $SjLRepo)
    $SjL7ShaCtl = Get-FileSha -SjPath $SjL7Path
    $SjL7CtlUrl = [string](Get-SignalRecord -SjHome $SjLHome -SjId $SjL7Id).issueUrl
    Add-Pair 'LINK7-relink-takes-the-store-lock' `
        ($SjL7Held -and ($SjL7Case.Code -eq 89) -and ($SjL7ShaCase -eq $SjL7Sha)) `
        "with the store's lock held past the wait, -Apply must stop at 89 and write nothing; held=$SjL7Held exit $($SjL7Case.Code), sha same=$($SjL7ShaCase -eq $SjL7Sha); output=[$($SjL7Case.Text)]" `
        (($SjL7Ctl.Code -eq 0) -and ($SjL7ShaCtl -ne $SjL7Sha) -and ($SjL7CtlUrl -eq ($SjNewBase + $SjN7))) `
        "with the lock released, the same -Apply must exit 0 and re-point the record; exit $($SjL7Ctl.Code), url=$SjL7CtlUrl" `
        ($SjL7Case.Code -ne $SjL7Ctl.Code) `
        'a held and a free lock must be answered differently, or the arm is not taking the lock'

    # --- LINK8: a resolution without -CloseIssue says it did not close the issue, and calls nothing --
    # It reads nothing from GitHub, so it may assert no state of the issue: no line says open. The
    # case counts the RAW log (every call, 'repo view' included); the control, with -CloseIssue,
    # shows the fake records calls, and Get-NewLines (which drops 'repo view') gives its two.
    $SjN8 = 81
    $SjL8Id = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link resolved without a close'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL8Id -SjNum $SjN8 -SjLink ($SjNewBase + $SjN8)
    $SjL8Raw = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL8Case = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'resolve-signal', '-Id', $SjL8Id, '-As', 'REJECTED', '-Detail', 'resolved here only', '-Path', $SjLRepo)
    $SjL8RawAfter = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL8Lines = @($SjL8Case.Text -split "`n")
    $SjL8Named = @($SjL8Lines | Where-Object { ($_ -like "*#$SjN8*") -and ($_ -match '(?i)(not closed|did not close)') }).Count
    $SjL8Open = @($SjL8Lines | Where-Object { $_ -match '(?i)\bopen\b' })
    $SjN8c = 82
    $SjL8CtlId = New-Signal -SjRepo $SjLRepo -SjHome $SjLHome -SjDetail 'link resolved with a close'
    Set-LinkedRecord -SjHome $SjLHome -SjId $SjL8CtlId -SjNum $SjN8c -SjLink ($SjNewBase + $SjN8c)
    $SjL8CtlRaw = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL8Ctl = Invoke-WrapperGh -SjHome $SjLHome -SjGhDir $SjGhDir -SjArgs @(
        'resolve-signal', '-Id', $SjL8CtlId, '-As', 'REJECTED', '-Detail', 'resolved here only', '-CloseIssue', '-Path', $SjLRepo)
    $SjL8CtlRawAfter = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjL8CtlNew = @(Get-NewLines -SjLog $SjLog -SjSince $SjL8CtlRaw)
    $SjL8CtlOk = ($SjL8Ctl.Code -eq 0) -and ($SjL8CtlRawAfter -gt $SjL8CtlRaw) -and ($SjL8CtlNew.Count -eq 2)
    if ($SjL8CtlOk) {
        $SjL8CtlOk = ($SjL8CtlNew[0] -like "api --method POST repos/example/new/issues/$SjN8c/comments --input *") -and
            ($SjL8CtlNew[1] -ceq "issue close $SjN8c --repo example/new")
    }
    Add-Pair 'LINK8-resolve-without-closeissue' `
        (($SjL8Case.Code -eq 0) -and ($SjL8Named -eq 1) -and ($SjL8Open.Count -eq 0) -and ($SjL8RawAfter -eq $SjL8Raw)) `
        "without -CloseIssue the resolution must exit 0, say on the line naming #$SjN8 that it did not close it, print no line saying open, and call no gh; exit $($SjL8Case.Code), lines naming it as not closed $SjL8Named, lines matching open [$($SjL8Open -join ' || ')], raw log $SjL8Raw->$SjL8RawAfter; output=[$($SjL8Case.Text)]" `
        $SjL8CtlOk `
        "with -CloseIssue the same resolution must exit 0 and the fake must record the comment and the close; exit $($SjL8Ctl.Code), raw log $SjL8CtlRaw->$SjL8CtlRawAfter, new calls=[$($SjL8CtlNew -join ' || ')]" `
        (($SjL8RawAfter - $SjL8Raw) -ne ($SjL8CtlRawAfter - $SjL8CtlRaw)) `
        'a resolution with and without -CloseIssue must leave different traces in the raw log, or the log is not recording calls'
}

# ---------------------------------------------------------------------------
# GROUP PUBLISH - what a report is checked for before it leaves the machine
#
# signals-push and resolve-signal -CloseIssue check the exact text they would send for an entry of
# the private-names list, this machine's name and a user folder path; a finding holds the send
# until it is cleared for that one signal with -Clearance, and is named by place and list line,
# never by its text. Both say whether the destination is public, and a published body names the
# machine by a random code. This group runs on its OWN scratch home and project, with its own fake
# gh FIRST on PATH: it logs every call, answers 'repo view' with PUBLIC or PRIVATE when a mode file
# says so (and exits 1 otherwise), appends every body it is given - on standard input for '--input -',
# from the file otherwise - to a bodies file, and
# answers an issue POST with a number and a URL. Every child runs with a scratch COMPUTERNAME and,
# except the block limb, KEEL_OUTWARD=allow; the destination is example/pub.
#
# FIXTURE TERMS ARE ASSEMBLED AT RUN TIME, with a random suffix. This file sits under scripts/, and
# the product's own private-names and history checks read it, so a literal term here could match a
# real list or be refused as a record id. No row prints a term: a failure names the row and what
# it counted.
#
# PUB9 RUNS SECTION 16 ITSELF. It copies check-suite-docs.ps1 into the untracked scripts\ folder of
# a scratch git repo, as test-private-names.ps1 does, and compares the list lines section 16 flags
# in one file with the ones the wrapper flags in the same text. Git variables a hook may export are
# cleared around it, and it refuses unless git resolves the scratch repo as its own top level.
# ---------------------------------------------------------------------------
function New-PublishGh {
    param([string]$SjDir, [string]$SjLog, [string]$SjBodies, [string]$SjMode)
    New-Item -ItemType Directory -Path $SjDir -Force | Out-Null
    New-Item -ItemType Directory -Path $SjMode -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $SjDir 'gh.cmd') -Encoding ASCII -Value @(
        '@echo off',
        ('echo %*>>"' + $SjLog + '"'),
        'if "%1"=="repo" goto repo',
        'if "%1"=="api" goto api',
        'if "%1"=="issue" if "%2"=="close" exit /b 0',
        'exit /b 7',
        ':repo',
        ('if exist "' + $SjMode + '\public" ( echo PUBLIC& exit /b 0 )'),
        ('if exist "' + $SjMode + '\private" ( echo PRIVATE& exit /b 0 )'),
        'echo fake gh: no visibility fixture 1>&2',
        'exit /b 1',
        ':api',
        ('if "%6"=="-" ( findstr "^" >>"' + $SjBodies + '" & echo.>>"' + $SjBodies + '" & echo ----SJ-BODY-END---->>"' + $SjBodies + '" ) else if "%5"=="--input" ( type "%~6" >>"' + $SjBodies + '" & echo.>>"' + $SjBodies + '" & echo ----SJ-BODY-END---->>"' + $SjBodies + '" )'),
        'echo 101',
        'echo https://github.com/example/pub/issues/101',
        'exit /b 0')
}

function Set-PubMode {
    param([string]$SjMode, [string]$SjWord)
    foreach ($SjM in @('public', 'private')) {
        $SjF = Join-Path $SjMode $SjM
        if (Test-Path -LiteralPath $SjF) { Remove-Item -LiteralPath $SjF -Force }
    }
    if ($SjWord -ne '') { Set-Content -LiteralPath (Join-Path $SjMode $SjWord) -Encoding ASCII -Value 'x' }
}

function Invoke-WrapperPub {
    param([string[]]$SjArgs, [string]$SjHome, [string]$SjGhDir, [string]$SjMachine, [string]$SjOutward = 'allow')
    $SjPrevPath    = $env:PATH
    $SjPrevOut     = $env:KEEL_OUTWARD
    $SjPrevMachine = $env:COMPUTERNAME
    try {
        Set-EnvVar 'PATH' ($SjGhDir + ';' + $SjPrevPath)
        Set-EnvVar 'KEEL_OUTWARD' $SjOutward
        Set-EnvVar 'COMPUTERNAME' $SjMachine
        return (Invoke-Wrapper -SjHome $SjHome -SjArgs $SjArgs)
    }
    finally {
        Set-EnvVar 'PATH' $SjPrevPath
        Set-EnvVar 'KEEL_OUTWARD' $SjPrevOut
        Set-EnvVar 'COMPUTERNAME' $SjPrevMachine
    }
}

function New-PubSignal {
    param([string]$SjRepo, [string]$SjHome, [string]$SjGhDir, [string]$SjMachine, [string]$SjDetail)
    $SjFiled = Invoke-WrapperPub -SjHome $SjHome -SjGhDir $SjGhDir -SjMachine $SjMachine -SjArgs @(
        'signal', '-Kind', 'gap', '-Phase', 'W1.1', '-Detail', $SjDetail,
        '-Evidence', 'scripts/test-signal-judgement.ps1 - fixture, no real defect', '-Path', $SjRepo)
    if ($SjFiled.Code -ne 0) { throw "fixture signal failed (exit $($SjFiled.Code))" }
    foreach ($SjLine in @($SjFiled.Text -split "`n")) {
        if ($SjLine -match 'Filed signal\s+(S\d{4})') { return $Matches[1] }
    }
    throw 'could not read the filed signal id'
}

function Set-PubList {
    param([string]$SjHome, [string[]]$SjLines)
    $SjListFile = Join-Path (Join-Path $SjHome '.keel') 'private-names.txt'
    if ($null -eq $SjLines) {
        if (Test-Path -LiteralPath $SjListFile) { Remove-Item -LiteralPath $SjListFile -Force }
        return
    }
    [System.IO.File]::WriteAllText($SjListFile, (($SjLines -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
}

# A preview split into its per-signal sections: from a '--- <id>' line to that signal's FINDINGS
# line, the text the operator reads; the finding lines after it; and every other line.
function Get-PubSections {
    param([string]$SjText)
    $SjSec = @{}
    $SjRest = @()
    $SjCur = ''
    $SjInFind = $false
    foreach ($SjL in @($SjText -split "`n")) {
        $SjT = $SjL.TrimEnd("`r")
        if ($SjT -match '^--- (S\d{4}) ') {
            $SjCur = $Matches[1]
            $SjSec[$SjCur] = [pscustomobject]@{ Body = @(); Findings = @(); Count = -1 }
            $SjInFind = $false
            continue
        }
        if ($SjCur -ne '' -and -not $SjInFind -and $SjT -match '^FINDINGS: (\d+)') {
            $SjSec[$SjCur].Count = [int]$Matches[1]
            $SjInFind = $true
            continue
        }
        if ($SjInFind -and $SjT -match '^  (S\d{4})  ') { $SjSec[$SjCur].Findings += $SjT; continue }
        if ($SjInFind) { $SjCur = ''; $SjInFind = $false }
        if ($SjCur -ne '') { $SjSec[$SjCur].Body += $SjT } else { $SjRest += $SjT }
    }
    return [pscustomobject]@{ Sections = $SjSec; Rest = $SjRest }
}

# One finding line, parsed: its signal id, category, list line (0 for none) and places.
function Get-PubFinding {
    param([string]$SjLine)
    if ($SjLine -match '^  (S\d{4})  (.+?)(?:, list line (\d+))?: (.+)$') {
        $SjLl = 0
        if ($Matches[3]) { $SjLl = [int]$Matches[3] }
        return [pscustomobject]@{ Id = $Matches[1]; Category = $Matches[2]; ListLine = $SjLl; Places = $Matches[4] }
    }
    return $null
}

function Get-PubFindingsOf {
    param($SjParsed, [string]$SjId)
    if (-not $SjParsed.Sections.ContainsKey($SjId)) { return @() }
    return @($SjParsed.Sections[$SjId].Findings | ForEach-Object { Get-PubFinding $_ } | Where-Object { $null -ne $_ })
}

function Test-PubHas {
    param([string]$SjHay, [string]$SjNeedle)
    return ($SjHay.IndexOf($SjNeedle, [System.StringComparison]::OrdinalIgnoreCase) -ge 0)
}

function Get-PubLogCount {
    param([string]$SjLog, [string]$SjPrefix)
    return @(Get-GhLogLines -SjLog $SjLog | Where-Object { $_.StartsWith($SjPrefix) }).Count
}

function Get-PubShas {
    param([string]$SjHome, [string[]]$SjIds)
    $SjOut = @{}
    foreach ($SjI in $SjIds) { $SjOut[$SjI] = Get-FileSha -SjPath (Get-SignalPath -SjHome $SjHome -SjId $SjI) }
    return $SjOut
}

# The bodies the fake received, decoded from the JSON the wrapper wrote for gh.
function Get-PubBodies {
    param([string]$SjBodies)
    if (-not (Test-Path -LiteralPath $SjBodies)) { return @() }
    $SjOut = @()
    foreach ($SjChunk in ((Get-Content -Raw -LiteralPath $SjBodies) -split '----SJ-BODY-END----')) {
        if ($SjChunk.Trim() -eq '') { continue }
        $SjObj = $SjChunk.Trim() | ConvertFrom-Json
        if ($null -ne $SjObj) { $SjOut += $SjObj }
    }
    return $SjOut
}

function Invoke-PubGit {
    param([string]$SjRepoDir, [string[]]$SjGitArgs)
    $SjPrev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $null = & git -C $SjRepoDir @SjGitArgs 2>$null
        $SjGitCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $SjPrev }
    if ($SjGitCode -ne 0) { throw "fixture: git $($SjGitArgs[0]) failed (exit $SjGitCode)" }
}

# The list lines section 16 flags in a scratch repo holding one file with this text.
function Get-Section16Lines {
    param([string]$SjRoot, [string]$SjHome, [string]$SjTextLine)
    $SjGitVars = @('GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_OBJECT_DIRECTORY',
                   'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_COMMON_DIR', 'GIT_PREFIX', 'GIT_NAMESPACE')
    $SjSaved = @{}
    foreach ($SjV in $SjGitVars) {
        $SjSaved[$SjV] = [Environment]::GetEnvironmentVariable($SjV, 'Process')
        Remove-Item -LiteralPath "Env:\$SjV" -ErrorAction SilentlyContinue
    }
    $SjPrevProfile = $env:USERPROFILE
    try {
        $SjRepoDir = Join-Path $SjRoot ('pub9-repo-' + [System.Guid]::NewGuid().ToString('N').Substring(0, 6))
        New-Item -ItemType Directory -Path (Join-Path $SjRepoDir 'scripts') -Force | Out-Null
        $SjPrev = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        $null = & git -c init.defaultBranch=main init -q $SjRepoDir 2>$null
        $SjInit = $LASTEXITCODE
        $SjTop = @(& git -C $SjRepoDir rev-parse --show-toplevel 2>$null)
        $ErrorActionPreference = $SjPrev
        if ($SjInit -ne 0) { throw "fixture: git init failed (exit $SjInit)" }
        $SjTail = (Split-Path -Leaf $SjRepoDir)
        $SjTopText = ''
        if ($SjTop.Count -gt 0) { $SjTopText = ([string]$SjTop[0]).Replace('\', '/').TrimEnd('/') }
        if (-not $SjTopText.EndsWith($SjTail, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw 'fixture: git does not resolve the scratch repository as its own top level - refusing to run'
        }
        Invoke-PubGit $SjRepoDir @('config', 'user.email', 'suite@example.invalid')
        Invoke-PubGit $SjRepoDir @('config', 'user.name', 'signal judgement suite')
        Invoke-PubGit $SjRepoDir @('config', 'core.autocrlf', 'false')
        [System.IO.File]::WriteAllText((Join-Path $SjRepoDir 'text.txt'), ($SjTextLine + "`n"), (New-Object System.Text.UTF8Encoding($false)))
        Invoke-PubGit $SjRepoDir @('add', 'text.txt')
        Invoke-PubGit $SjRepoDir @('commit', '-q', '-m', 'fixture')
        $SjCopy = Join-Path $SjRepoDir 'scripts\check-suite-docs.ps1'
        Copy-Item -LiteralPath (Join-Path $SjRepoRoot 'scripts\check-suite-docs.ps1') -Destination $SjCopy -Force
        $env:PSModuleAnalysisCachePath = Join-Path $SjTempRoot 'ModuleAnalysisCache'
        Initialize-ScratchModuleCache
        $env:USERPROFILE = $SjHome
        $ErrorActionPreference = 'Continue'
        $SjOut = @(& $SjPwsh -NoProfile -ExecutionPolicy Bypass -File $SjCopy -PrivateNamesOnly 2>&1 | ForEach-Object { $_.ToString() })
        $ErrorActionPreference = $SjPrev
        $SjLines = @()
        foreach ($SjL in $SjOut) { if ($SjL -match 'holds the entry on list line (\d+) of') { $SjLines += [int]$Matches[1] } }
        return @($SjLines | Sort-Object -Unique)
    }
    finally {
        $env:USERPROFILE = $SjPrevProfile
        foreach ($SjV in $SjGitVars) { if ($null -ne $SjSaved[$SjV]) { Set-Item -LiteralPath "Env:\$SjV" -Value $SjSaved[$SjV] } }
    }
}

function Invoke-PublishCases {
    param([string]$SjTempRoot)

    $SjPHome  = Join-Path $SjTempRoot 'pub-home'
    $SjPHome2 = Join-Path $SjTempRoot 'pub-home-two'
    $SjPRepo  = Join-Path $SjTempRoot 'pub-project'
    $SjPRepo2 = Join-Path $SjTempRoot 'pub-project-two'
    $SjPGh    = Join-Path $SjTempRoot 'pub-gh'
    $SjPMode  = Join-Path $SjTempRoot 'pub-gh-mode'
    $SjPLog   = Join-Path $SjTempRoot 'pub-gh.log'
    $SjPBod   = Join-Path $SjTempRoot 'pub-gh-bodies.txt'
    New-PublishGh -SjDir $SjPGh -SjLog $SjPLog -SjBodies $SjPBod -SjMode $SjPMode
    New-Fixture -SjRepo $SjPRepo -SjHome $SjPHome
    New-Fixture -SjRepo $SjPRepo2 -SjHome $SjPHome2
    foreach ($SjH in @($SjPHome, $SjPHome2)) {
        $SjT = Invoke-Wrapper -SjHome $SjH -SjArgs @('signals-target', '-Repo', 'example/pub')
        if ($SjT.Code -ne 0) { throw "fixture signals-target failed (exit $($SjT.Code))" }
    }

    # The planted terms, assembled here so no literal of them is in this file.
    $SjSfx     = [System.Guid]::NewGuid().ToString('N').Substring(0, 6)
    $SjPlain   = 'qz' + 'plain' + $SjSfx
    $SjWordT   = 'Qz' + 'Word' + $SjSfx
    $SjNearT   = 'Qz' + 'Near' + $SjSfx
    $SjAbsent  = 'qz' + 'absent' + $SjSfx
    $SjMachine = 'QZ' + 'HOST-' + $SjSfx.ToUpper()
    $SjPathJ   = 'C:' + '\\' + 'Users' + '\\' + 'x'
    $SjList    = @('# fixture list', $SjPlain, ('word:' + $SjWordT), ('word:' + $SjNearT), $SjAbsent)
    Set-PubList -SjHome $SjPHome -SjLines $SjList
    $SjCatList = 'a private-names entry'
    $SjCatBad  = 'a private-names entry this check cannot read'
    $SjCatMach = "this machine's name"
    $SjCatPath = 'a user folder path'
    $SjVis     = 'Destination visibility:'
    $SjPubArgs   = @{ SjHome = $SjPHome; SjGhDir = $SjPGh; SjMachine = $SjMachine }

    # --- HARNESS: the fake is what gh resolves to ------------------------------------------
    $SjE = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail 'fixture detail with nothing to find'
    Set-PubMode -SjMode $SjPMode -SjWord 'public'
    $SjHLog = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'repo view '
    $SjHr = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    Add-Result 'PUB-HARNESS-CONTROL-fake-gh-answers' `
        (($SjHr.Code -eq 0) -and (Test-PubHas $SjHr.Text "$SjVis public (example/pub)") -and ((Get-PubLogCount -SjLog $SjPLog -SjPrefix 'repo view example/pub --json visibility') -eq ($SjHLog + 1))) `
        "a preview through the publish fake must exit 0, print the public line and log one visibility read; exit $($SjHr.Code)"

    # --- PUB1: one finding per planted detail, of the right category -----------------------
    $SjA = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + $SjPlain.ToUpper() + ' once')
    $SjB = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + $SjWordT + ' once')
    $SjC = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + $SjMachine.ToLower() + ' once')
    $SjD = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + $SjPathJ + ' once')
    $SjF = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding x' + $SjWordT + 'y once')
    $SjP1 = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Path', $SjPRepo)
    $SjP1Parsed = Get-PubSections -SjText $SjP1.Text
    $SjP1Want = @(@($SjA, $SjCatList), @($SjB, $SjCatList), @($SjC, $SjCatMach), @($SjD, $SjCatPath))
    $SjP1Ok = ($SjP1.Code -eq 0)
    $SjP1Why = @()
    foreach ($SjW in $SjP1Want) {
        $SjFs = @(Get-PubFindingsOf $SjP1Parsed $SjW[0])
        if (($SjFs.Count -ne 1) -or ($SjFs[0].Category -cne $SjW[1])) { $SjP1Ok = $false; $SjP1Why += "$($SjW[0]):$($SjFs.Count)" }
    }
    $SjP1CtlE = @(Get-PubFindingsOf $SjP1Parsed $SjE).Count
    $SjP1CtlF = @(Get-PubFindingsOf $SjP1Parsed $SjF).Count
    $SjP1CtlOk = ($SjP1Parsed.Sections.ContainsKey($SjE)) -and ($SjP1Parsed.Sections.ContainsKey($SjF)) -and ($SjP1CtlE -eq 0) -and ($SjP1CtlF -eq 0) -and ($SjP1Parsed.Sections[$SjE].Count -eq 0)
    Add-Pair 'PUB1-findings-by-category' `
        $SjP1Ok "each of the four planted signals must have exactly one finding of its category in the preview; exit $($SjP1.Code), off: [$($SjP1Why -join ' ')]" `
        $SjP1CtlOk "the clean signal and the one holding the word: entry inside a longer word must have none; clean $SjP1CtlE, longer word $SjP1CtlF" `
        ($SjP1Ok -and $SjP1CtlOk) 'a planted and an unplanted signal must be answered differently, or the check finds everything or nothing'

    # --- PUB1b: with no list, the list check says so and the other two still run ------------
    Set-PubList -SjHome $SjPHome -SjLines $null
    $SjP1b = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Path', $SjPRepo)
    $SjP1bParsed = Get-PubSections -SjText $SjP1b.Text
    Set-PubList -SjHome $SjPHome -SjLines $SjList
    $SjP1bCtl = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    $SjNotChecked = 'private names: NOT CHECKED'
    $SjP1bCaseOk = (Test-PubHas $SjP1b.Text $SjNotChecked) -and
        (@(Get-PubFindingsOf $SjP1bParsed $SjA).Count -eq 0) -and
        (@(Get-PubFindingsOf $SjP1bParsed $SjC | Where-Object { $_.Category -ceq $SjCatMach }).Count -eq 1) -and
        (@(Get-PubFindingsOf $SjP1bParsed $SjD | Where-Object { $_.Category -ceq $SjCatPath }).Count -eq 1)
    Add-Pair 'PUB1b-no-list' `
        $SjP1bCaseOk "with no list the preview must print the NOT CHECKED line, find no list entry, and still find the machine name and the path; exit $($SjP1b.Code)" `
        (($SjP1bCtl.Code -eq 0) -and -not (Test-PubHas $SjP1bCtl.Text $SjNotChecked)) "with the list in place there must be no NOT CHECKED line; exit $($SjP1bCtl.Code)" `
        ((Test-PubHas $SjP1b.Text $SjNotChecked) -ne (Test-PubHas $SjP1bCtl.Text $SjNotChecked)) 'a missing and a present list must be answered differently'

    # --- PUB1c: every other path form is a path; a near one is not ---------------------------
    $SjG  = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + 'C:' + '\' + 'Users' + '\' + 'x once')
    $SjH2 = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + 'C:' + '/' + 'Users' + '/' + 'x once')
    $SjI  = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + '/c/' + 'Users' + '/x once')
    $SjJ  = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail ('fixture detail holding ' + 'C:' + '\' + 'Usersx\y and D:\Program Files\x once')
    $SjP1c = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Path', $SjPRepo)
    $SjP1cParsed = Get-PubSections -SjText $SjP1c.Text
    $SjP1cOk = $true
    $SjP1cWhy = @()
    foreach ($SjX in @($SjG, $SjH2, $SjI)) {
        $SjFs = @(Get-PubFindingsOf $SjP1cParsed $SjX)
        if (($SjFs.Count -ne 1) -or ($SjFs[0].Category -cne $SjCatPath)) { $SjP1cOk = $false; $SjP1cWhy += "$($SjX):$($SjFs.Count)" }
    }
    $SjP1cCtl = @(Get-PubFindingsOf $SjP1cParsed $SjJ).Count
    $SjP1cCtlOk = ($SjP1cParsed.Sections.ContainsKey($SjJ) -and $SjP1cCtl -eq 0)
    Add-Pair 'PUB1c-every-path-form' `
        $SjP1cOk "the single-backslash, forward-slash and /c/ forms must each be exactly one user-path finding; off: [$($SjP1cWhy -join ' ')]" `
        $SjP1cCtlOk "a text whose Users is not a whole word, beside a path with no Users, must have none; got $SjP1cCtl" `
        ($SjP1cOk -and $SjP1cCtlOk) 'path forms and a near miss must be answered differently'
    foreach ($SjX in @($SjG, $SjH2, $SjI, $SjJ)) { Remove-Item -LiteralPath (Get-SignalPath -SjHome $SjPHome -SjId $SjX) -Force }

    # --- PUB1d: an entry the check cannot read is a finding, as section 16 refuses it -------
    Set-PubList -SjHome $SjPHome -SjLines ($SjList + @('qz"bad' + $SjSfx))
    $SjP1d = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    Set-PubList -SjHome $SjPHome -SjLines $SjList
    $SjP1dCtl = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    $SjP1dFs = @(Get-PubFindingsOf (Get-PubSections -SjText $SjP1d.Text) $SjE)
    $SjP1dCtlFs = @(Get-PubFindingsOf (Get-PubSections -SjText $SjP1dCtl.Text) $SjE)
    $SjP1dOk = ($SjP1dFs.Count -eq 1) -and ($SjP1dFs[0].Category -ceq $SjCatBad) -and ($SjP1dFs[0].ListLine -eq ($SjList.Count + 1))
    Add-Pair 'PUB1d-unreadable-entry' `
        $SjP1dOk "an entry holding a double quote must be a cannot-read finding naming its list line on a clean signal; got $($SjP1dFs.Count)" `
        ($SjP1dCtlFs.Count -eq 0) "with that line gone the same signal must have none; got $($SjP1dCtlFs.Count)" `
        ($SjP1dFs.Count -ne $SjP1dCtlFs.Count) 'a list with and without the unreadable line must be answered differently'

    # --- PUB3: the visibility line --------------------------------------------------------
    Set-PubMode -SjMode $SjPMode -SjWord 'public'
    $SjV1 = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    Set-PubMode -SjMode $SjPMode -SjWord 'private'
    $SjVPrivSince = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'repo view '
    $SjV2 = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    $SjVPrivDelta = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'repo view ') - $SjVPrivSince
    Set-PubMode -SjMode $SjPMode -SjWord ''
    $SjV3 = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    Set-PubMode -SjMode $SjPMode -SjWord 'private'
    $SjVBlockSince = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'repo view '
    $SjV4 = Invoke-WrapperPub @SjPubArgs -SjOutward 'block' -SjArgs @('signals-push', '-Id', $SjE, '-Path', $SjPRepo)
    $SjVBlockDelta = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'repo view ') - $SjVBlockSince
    $SjV3Ok = (Test-PubHas $SjV1.Text "$SjVis public") -and (Test-PubHas $SjV2.Text "$SjVis private") -and (Test-PubHas $SjV3.Text "$SjVis could not tell") -and
        (Test-PubHas $SjV4.Text "$SjVis could not tell") -and ($SjVBlockDelta -eq 0) -and ($SjV4.Code -eq 0)
    Add-Pair 'PUB3-visibility-line' `
        $SjV3Ok "PUBLIC, PRIVATE and a failed read must print public, private and could not tell, and KEEL_OUTWARD=block could not tell with no read logged; block log delta $SjVBlockDelta, block exit $($SjV4.Code)" `
        ($SjVPrivDelta -eq 1) "the allowed PRIVATE run must log exactly one visibility read; got $SjVPrivDelta" `
        ($SjVPrivDelta -ne $SjVBlockDelta) 'an allowed and a blocked run must differ in whether the read is made'

    # --- PUB4 (case): -Apply holds every signal while one has an uncleared finding ---------
    $SjAll = @($SjA, $SjB, $SjC, $SjD, $SjE, $SjF)
    $SjShas = Get-PubShas -SjHome $SjPHome -SjIds $SjAll
    $SjApiSince = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjP4 = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Path', $SjPRepo)
    $SjP4Api = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApiSince
    $SjShasAfter = Get-PubShas -SjHome $SjPHome -SjIds $SjAll
    $SjP4Same = $true
    foreach ($SjX in $SjAll) { if ($SjShas[$SjX] -ne $SjShasAfter[$SjX]) { $SjP4Same = $false } }
    $SjApiSince2 = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjP4b = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjE, '-Path', $SjPRepo)
    $SjP4bApi = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApiSince2
    $SjP4bRec = Get-SignalRecord -SjHome $SjPHome -SjId $SjE
    $SjP4bIssue = 0
    if (Test-HasKey $SjP4bRec 'issue') { $SjP4bIssue = [int]$SjP4bRec.issue }
    $SjP4CaseOk = ($SjP4.Code -eq 95) -and ($SjP4Api -eq 0) -and $SjP4Same -and (Test-PubHas $SjP4.Text $SjVis) -and
        ($SjP4b.Code -eq 0) -and ($SjP4bApi -eq 1) -and ($SjP4bIssue -eq 101) -and (Test-PubHas $SjP4b.Text $SjVis)
    $SjP4CaseWhy = "held -Apply exit $($SjP4.Code) (want 95), posts $SjP4Api (want 0), records unchanged $SjP4Same; -Apply -Id clean exit $($SjP4b.Code), posts $SjP4bApi (want 1), issue $SjP4bIssue"

    # --- PUB2: a finding never prints the text it found -------------------------------------
    $SjTerms = @($SjPlain, $SjWordT, $SjMachine, $SjPathJ)
    $SjRestText = (@($SjP1Parsed.Rest) + @($SjP1Parsed.Sections.Values | ForEach-Object { $_.Findings })) -join "`n"
    $SjInText = (@($SjP1Parsed.Sections.Values | ForEach-Object { $_.Body })) -join "`n"
    $SjP2Leak = @($SjTerms | Where-Object { (Test-PubHas $SjRestText $_) -or (Test-PubHas $SjP4.Text $_) }).Count
    $SjP2Shape = $true
    $SjP2Why = @()
    foreach ($SjW in $SjP1Want) {
        $SjSecW = $SjP1Parsed.Sections[$SjW[0]]
        $SjFs = @(Get-PubFindingsOf $SjP1Parsed $SjW[0])
        if ($SjFs.Count -ne 1) { $SjP2Shape = $false; continue }
        $SjBodyLines = @($SjSecW.Body)
        $SjBodyStart = [array]::IndexOf($SjBodyLines, 'BODY:')
        $SjBodyAt = -1
        for ($SjK = $SjBodyStart + 1; $SjK -lt $SjBodyLines.Count; $SjK++) {
            if ($SjBodyLines[$SjK] -like 'fixture detail holding*') { $SjBodyAt = $SjK - $SjBodyStart; break }
        }
        if (($SjFs[0].Id -ne $SjW[0]) -or ($SjFs[0].Places -cne "title, body line $SjBodyAt")) { $SjP2Shape = $false; $SjP2Why += "$($SjW[0]):[$($SjFs[0].Places)] want body line $SjBodyAt" }
    }
    $SjP2CtlIn = @($SjTerms | Where-Object { Test-PubHas $SjInText $_ }).Count
    Add-Pair 'PUB2-findings-never-print-the-text' `
        (($SjP2Leak -eq 0) -and $SjP2Shape) "no planted term may occur outside the per-signal text or in the held -Apply's output, and each finding must name its id and places; leaks $SjP2Leak, shape $SjP2Shape [$($SjP2Why -join ' ')]" `
        ($SjP2CtlIn -eq $SjTerms.Count) "every planted term must occur in the per-signal text, so the search can find one; found $SjP2CtlIn of $($SjTerms.Count)" `
        (($SjP2CtlIn -eq $SjTerms.Count) -and ($SjP2Leak -eq 0) -and $SjP2Shape) 'the same search must find every term inside the text and none outside it, beside findings that name their places'

    # --- PUB5: a clearance is for one signal, with a reason, and is recorded -------------
    $SjReason = 'fixture reason one, read by the operator'
    $SjOthers = @($SjB, $SjC, $SjD)
    $SjShas5 = Get-PubShas -SjHome $SjPHome -SjIds $SjOthers
    $SjApi5 = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjP5a = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjA, '-Clearance', $SjReason, '-Path', $SjPRepo)
    $SjApi5a = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApi5
    $SjP5Rec = Get-SignalRecord -SjHome $SjPHome -SjId $SjA
    $SjApi5b0 = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjP5b = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Clearance', $SjReason, '-Path', $SjPRepo)
    $SjP5c = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjB, '-Clearance', ' ', '-Path', $SjPRepo)
    $SjApi5bc = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApi5b0
    $SjShas5After = Get-PubShas -SjHome $SjPHome -SjIds $SjOthers
    $SjP5Same = $true
    foreach ($SjX in $SjOthers) { if ($SjShas5[$SjX] -ne $SjShas5After[$SjX]) { $SjP5Same = $false } }
    $SjP5Reason = ''
    if (Test-HasKey $SjP5Rec 'pushClearance') { $SjP5Reason = [string]$SjP5Rec.pushClearance.reason }
    Add-Pair 'PUB5-clearance-is-per-signal' `
        (($SjP5a.Code -eq 0) -and ($SjApi5a -eq 1) -and ($SjP5Reason -ceq $SjReason) -and ($SjP5b.Code -eq 90) -and ($SjP5c.Code -eq 95) -and ($SjApi5bc -eq 0)) `
        "a clearance with -Id and a reason must post once and record the reason; without -Id 90, with no reason 95, neither posting; exits $($SjP5a.Code)/$($SjP5b.Code)/$($SjP5c.Code), posts $SjApi5a then $SjApi5bc" `
        $SjP5Same 'the other planted records must be byte-unchanged' `
        (($SjP5Reason -ceq $SjReason) -and $SjP5Same) 'the cleared record must change and the others must not'

    # Clear and push the machine-name signal too, so one body the fake received carries the name.
    $SjP5d = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjC, '-Clearance', 'fixture reason two', '-Path', $SjPRepo)

    # --- PUB6: the Machine row is a code -------------------------------------------------
    $SjBodies1 = @(Get-PubBodies -SjBodies $SjPBod | Where-Object { Test-HasKey $_ 'title' })
    $null = New-PubSignal -SjRepo $SjPRepo2 -SjHome $SjPHome2 -SjGhDir $SjPGh -SjMachine $SjMachine -SjDetail 'fixture detail from the second home'
    $SjP6Two = Invoke-WrapperPub -SjHome $SjPHome2 -SjGhDir $SjPGh -SjMachine $SjMachine -SjArgs @('signals-push', '-Apply', '-Path', $SjPRepo2)
    $SjBodies2 = @(Get-PubBodies -SjBodies $SjPBod | Where-Object { Test-HasKey $_ 'title' })
    $SjCodes = @()
    foreach ($SjBo in $SjBodies2) {
        if ([string]$SjBo.body -match '(?m)^\| Machine \| (.+?) \|') { $SjCodes += $Matches[1] } else { $SjCodes += '' }
    }
    $SjCodes1 = @($SjCodes | Select-Object -First $SjBodies1.Count)
    $SjCodeTwo = ''
    if ($SjCodes.Count -gt $SjBodies1.Count) { $SjCodeTwo = $SjCodes[$SjCodes.Count - 1] }
    $SjP6Shape = (@($SjCodes | Where-Object { ($_ -cmatch '^m-[0-9a-f]{8}$') -and -not (Test-PubHas $_ $SjMachine) }).Count -eq $SjCodes.Count) -and ($SjCodes.Count -ge 4)
    $SjP6Same = (@($SjCodes1 | Sort-Object -Unique).Count -eq 1)
    $SjP6Diff = ($SjCodeTwo -ne '') -and ($SjCodes1.Count -gt 0) -and ($SjCodeTwo -ne $SjCodes1[0])
    $SjP6Names = $true
    foreach ($SjX in @($SjA, $SjC, $SjE)) { if ((Get-SignalRecord -SjHome $SjPHome -SjId $SjX).machine -cne $SjMachine) { $SjP6Names = $false } }
    $SjP6CtlHits = @($SjBodies2 | Where-Object { Test-PubHas ([string]$_.body) $SjMachine }).Count
    Add-Pair 'PUB6-machine-code' `
        ($SjP6Shape -and $SjP6Same -and $SjP6Diff -and $SjP6Names -and ($SjP5d.Code -eq 0) -and ($SjP6Two.Code -eq 0)) `
        "every Machine row must be m- and eight hex, never the machine name, one code per home and another from the second home, and each record must keep the name; rows $($SjCodes.Count), shape $SjP6Shape, same $SjP6Same, differs $SjP6Diff, names kept $SjP6Names, exits $($SjP5d.Code)/$($SjP6Two.Code)" `
        ($SjP6CtlHits -ge 1) "the same search over the same bodies must find the machine name in the cleared signal's text; found it in $SjP6CtlHits" `
        ($SjP6Shape -and ($SjP6CtlHits -ge 1)) 'the name must be findable in the bodies and absent from every Machine row'

    # --- PUB6b: a code file that holds no code is refused, not replaced --------------------
    $SjCodeFile = Join-Path (Join-Path $SjPHome2 '.keel') 'machine-code.txt'
    $null = New-PubSignal -SjRepo $SjPRepo2 -SjHome $SjPHome2 -SjGhDir $SjPGh -SjMachine $SjMachine -SjDetail 'fixture detail for the code file'
    [System.IO.File]::WriteAllText($SjCodeFile, '', (New-Object System.Text.UTF8Encoding($false)))
    $SjP6b = Invoke-WrapperPub -SjHome $SjPHome2 -SjGhDir $SjPGh -SjMachine $SjMachine -SjArgs @('signals-push', '-Path', $SjPRepo2)
    Remove-Item -LiteralPath $SjCodeFile -Force
    $SjP6bCtl = Invoke-WrapperPub -SjHome $SjPHome2 -SjGhDir $SjPGh -SjMachine $SjMachine -SjArgs @('signals-push', '-Path', $SjPRepo2)
    $SjP6bNew = ''
    if (Test-Path -LiteralPath $SjCodeFile) { $SjP6bNew = ([string](Get-Content -Raw -LiteralPath $SjCodeFile)).Trim() }
    Add-Pair 'PUB6b-bad-code-file-refused' `
        (($SjP6b.Code -eq 96) -and (Test-PubHas $SjP6b.Text 'machine-code.txt')) "an empty machine-code.txt must refuse the preview at 96 naming the file; exit $($SjP6b.Code)" `
        (($SjP6bCtl.Code -eq 0) -and ($SjP6bNew -cmatch '^m-[0-9a-f]{8}$')) "with it deleted the preview must exit 0 and leave a new code; exit $($SjP6bCtl.Code)" `
        ($SjP6b.Code -ne $SjP6bCtl.Code) 'an empty and a missing code file must be answered differently'

    # --- PUB7: the closing comment is checked ---------------------------------------------
    $SjK7 = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail 'fixture detail to resolve with a finding'
    $SjL7 = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail 'fixture detail to resolve cleanly'
    Set-LinkedRecord -SjHome $SjPHome -SjId $SjK7 -SjNum 71 -SjLink 'https://github.com/example/pub/issues/71'
    Set-LinkedRecord -SjHome $SjPHome -SjId $SjL7 -SjNum 72 -SjLink 'https://github.com/example/pub/issues/72'
    $SjResDetail = 'fixture resolution naming ' + $SjPlain
    $SjApi7 = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjClose7 = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'issue close '
    $SjR7a = Invoke-WrapperPub @SjPubArgs -SjArgs @('resolve-signal', '-Id', $SjK7, '-As', 'REJECTED', '-Detail', $SjResDetail, '-CloseIssue', '-Path', $SjPRepo)
    $SjR7aApi = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApi7
    $SjR7aClose = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'issue close ') - $SjClose7
    $SjR7aRec = Get-SignalRecord -SjHome $SjPHome -SjId $SjK7
    $SjR7b = Invoke-WrapperPub @SjPubArgs -SjArgs @('resolve-signal', '-Id', $SjK7, '-As', 'REJECTED', '-Detail', $SjResDetail, '-CloseIssue', '-Clearance', 'fixture reason three', '-Path', $SjPRepo)
    $SjR7bApi = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApi7 - $SjR7aApi
    $SjR7bClose = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'issue close ') - $SjClose7 - $SjR7aClose
    $SjR7bRec = Get-SignalRecord -SjHome $SjPHome -SjId $SjK7
    $SjR7Reason = ''
    if (Test-HasKey $SjR7bRec 'commentClearance') { $SjR7Reason = [string]$SjR7bRec.commentClearance.reason }
    $SjApi7c = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjClose7c = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'issue close '
    $SjR7c = Invoke-WrapperPub @SjPubArgs -SjArgs @('resolve-signal', '-Id', $SjL7, '-As', 'REJECTED', '-Detail', 'fixture clean resolution', '-CloseIssue', '-Path', $SjPRepo)
    $SjR7cApi = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApi7c
    $SjR7cClose = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'issue close ') - $SjClose7c
    $SjR7CaseOk = ($SjR7a.Code -eq 0) -and ($SjR7aRec.state -eq 'REJECTED') -and ($SjR7aApi -eq 0) -and ($SjR7aClose -eq 0) -and
        (Test-PubHas $SjR7a.Text '-Clearance') -and (Test-PubHas $SjR7a.Text $SjVis) -and
        ($SjR7b.Code -eq 0) -and ($SjR7bApi -eq 1) -and ($SjR7bClose -eq 1) -and ($SjR7Reason -ceq 'fixture reason three')
    Add-Pair 'PUB7-close-comment-checked' `
        $SjR7CaseOk "a resolution holding a list entry must be recorded with no comment and no close, naming -Clearance and the visibility line; then cleared, one comment and one close with the reason stored; first exit $($SjR7a.Code) posts $SjR7aApi closes $SjR7aClose, cleared exit $($SjR7b.Code) posts $SjR7bApi closes $SjR7bClose" `
        (($SjR7c.Code -eq 0) -and ($SjR7cApi -eq 1) -and ($SjR7cClose -eq 1)) "a clean resolution must comment and close on the first call; exit $($SjR7c.Code), posts $SjR7cApi, closes $SjR7cClose" `
        ($SjR7aApi -ne $SjR7cApi) 'a held and a clean comment must be answered differently'

    # --- PUB4 (control): with the planted signals removed, every remaining signal is sent ---
    foreach ($SjX in @($SjB, $SjD)) { Remove-Item -LiteralPath (Get-SignalPath -SjHome $SjPHome -SjId $SjX) -Force }
    $null = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail 'fixture detail clean two'
    $null = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail 'fixture detail clean three'
    $SjPending = @(Get-ChildItem -LiteralPath (Join-Path (Join-Path $SjPHome '.keel') 'signals') -Filter 'S*.json' | ForEach-Object {
        Get-Content -Raw -LiteralPath $_.FullName | ConvertFrom-Json } | Where-Object { ($_.state -eq 'OPEN') -and ((-not (Test-HasKey $_ 'issue')) -or ($null -eq $_.issue)) }).Count
    $SjApi4c = Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api '
    $SjP4c = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Apply', '-Path', $SjPRepo)
    $SjP4cApi = (Get-PubLogCount -SjLog $SjPLog -SjPrefix 'api ') - $SjApi4c
    Add-Pair 'PUB4-apply-holds' `
        $SjP4CaseOk $SjP4CaseWhy `
        (($SjP4c.Code -eq 0) -and ($SjP4cApi -eq $SjPending) -and ($SjPending -ge 3)) "with the planted signals removed, -Apply must exit 0 and post each of the $SjPending pending signals; exit $($SjP4c.Code), posts $SjP4cApi" `
        ($SjP4.Code -ne $SjP4c.Code) 'a store holding a finding and one without must be answered differently'

    # --- PUB9: the wrapper flags the list lines section 16 flags ----------------------------
    $SjText9  = 'start ' + $SjPlain.ToUpper() + ' mid ' + $SjWordT + ' and ' + $SjNearT.ToLower() + ' end'
    $SjText9b = 'start ' + $SjPlain.ToUpper() + ' mid ' + $SjWordT + ' and ' + $SjNearT + ' end'
    $SjS9  = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail $SjText9
    $SjS9b = New-PubSignal -SjRepo $SjPRepo @SjPubArgs -SjDetail $SjText9b
    $SjSec16  = @(Get-Section16Lines -SjRoot $SjTempRoot -SjHome $SjPHome -SjTextLine $SjText9)
    $SjSec16b = @(Get-Section16Lines -SjRoot $SjTempRoot -SjHome $SjPHome -SjTextLine $SjText9b)
    $SjW9  = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjS9, '-Path', $SjPRepo)
    $SjW9b = Invoke-WrapperPub @SjPubArgs -SjArgs @('signals-push', '-Id', $SjS9b, '-Path', $SjPRepo)
    $SjWr9  = @(Get-PubFindingsOf (Get-PubSections -SjText $SjW9.Text) $SjS9 | Where-Object { $_.Category -ceq $SjCatList } | ForEach-Object { $_.ListLine } | Sort-Object -Unique)
    $SjWr9b = @(Get-PubFindingsOf (Get-PubSections -SjText $SjW9b.Text) $SjS9b | Where-Object { $_.Category -ceq $SjCatList } | ForEach-Object { $_.ListLine } | Sort-Object -Unique)
    $SjS9Ok  = (($SjSec16 -join ',') -eq ($SjWr9 -join ',')) -and (($SjSec16 -join ',') -eq '2,3')
    $SjS9bOk = (($SjSec16b -join ',') -eq ($SjWr9b -join ',')) -and (($SjSec16b -join ',') -eq '2,3,4')
    Add-Pair 'PUB9-matches-section-16' `
        $SjS9Ok "section 16 and the wrapper must flag the same list lines, the plain and the first word: entry and not the near miss; section 16 [$($SjSec16 -join ',')], wrapper [$($SjWr9 -join ',')]" `
        $SjS9bOk "with the near miss in the entry's own case both must flag it too; section 16 [$($SjSec16b -join ',')], wrapper [$($SjWr9b -join ',')]" `
        ((($SjWr9 -join ',') -ne ($SjWr9b -join ',')) -and (($SjSec16 -join ',') -ne ($SjSec16b -join ','))) 'the wrapper and section 16 must each answer the near miss and the exact word differently'
}


# ---------------------------------------------------------------------------
# GROUP NAME - a published report names its project by a code unless its name is allowed
#
# signals-push's issue body and a sighting's comment name the project a report came from by a code
# kept in the state home (project-codes.json), proj- and eight lowercase hex characters, unless
# 'signals-name -Project <name> -Allow' has allowed that project's name; 'signals-name' lists the
# codes and allowances, and -Clear withdraws one. This group runs on its OWN scratch home, its own
# projects and its own copy of the publish fake (New-PublishGh), destination example/pub. Every
# project is a folder 'pn' plus a letter plus a random suffix, so no literal name is in this file.
#
# ROW PN7 RUNS AN OLDER KEEL: the keel of -NameRef (default v0.95.0, the release before project codes),
# extracted with git archive and the Windows tar, as test-shared-progress.ps1 extracts its older
# keels. It is refused if it already knows signals-name, since it then cannot stand for the older
# behaviour. Git variables a hook may export are cleared around the archive call.
# ---------------------------------------------------------------------------
function Get-NameRefWrapper {
    param([string]$SjNrRoot)
    $SjNrGitVars = @('GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_OBJECT_DIRECTORY',
                     'GIT_ALTERNATE_OBJECT_DIRECTORIES', 'GIT_COMMON_DIR', 'GIT_PREFIX', 'GIT_NAMESPACE')
    $SjNrSaved = @{}
    foreach ($SjNrV in $SjNrGitVars) {
        $SjNrSaved[$SjNrV] = [Environment]::GetEnvironmentVariable($SjNrV, 'Process')
        Remove-Item -LiteralPath "Env:\$SjNrV" -ErrorAction SilentlyContinue
    }
    $SjNrPrev = $ErrorActionPreference
    try {
        $SjNrDir = Join-Path $SjNrRoot 'name-ref'
        New-Item -ItemType Directory -Path $SjNrDir -Force | Out-Null
        $SjNrTar = Join-Path $SjNrRoot 'name-ref.tar'
        $ErrorActionPreference = 'Continue'
        $null = & git -C $SjRepoRoot archive --format=tar -o $SjNrTar $NameRef plugins/keel-workflow 2>$null
        $SjNrCode = $LASTEXITCODE
        if ($SjNrCode -ne 0) { throw "-NameRef '$NameRef' could not be archived (git exit $SjNrCode)" }
        & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $SjNrTar -C $SjNrDir 2>&1 | Out-Null
        $ErrorActionPreference = $SjNrPrev
        $SjNrW = Join-Path $SjNrDir 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
        if (-not (Test-Path -LiteralPath $SjNrW)) { throw "-NameRef '$NameRef' holds no wrapper" }
        if ([System.IO.File]::ReadAllText($SjNrW) -match 'signals-name') {
            throw "-NameRef '$NameRef' already knows signals-name, so it cannot stand for the keel before project codes"
        }
        return $SjNrW
    }
    finally {
        $ErrorActionPreference = $SjNrPrev
        foreach ($SjNrV in $SjNrGitVars) { if ($null -ne $SjNrSaved[$SjNrV]) { Set-Item -LiteralPath "Env:\$SjNrV" -Value $SjNrSaved[$SjNrV] } }
    }
}

# A project's entry in the scratch home's code store, or $null.
function Get-NameEntry {
    param([string]$SjNeHome, [string]$SjNeProject)
    $SjNeFile = Join-Path (Join-Path $SjNeHome '.keel') 'project-codes.json'
    if (-not (Test-Path -LiteralPath $SjNeFile)) { return $null }
    $SjNeObj = Get-Content -Raw -LiteralPath $SjNeFile | ConvertFrom-Json
    if ($null -eq $SjNeObj) { return $null }
    foreach ($SjNeE in @(Get-Prop2 $SjNeObj 'projects')) {
        if ([string](Get-Prop2 $SjNeE 'project') -eq $SjNeProject) { return $SjNeE }
    }
    return $null
}

function Get-NameCode {
    param([string]$SjNcHome, [string]$SjNcProject)
    $SjNcE = Get-NameEntry -SjNeHome $SjNcHome -SjNeProject $SjNcProject
    if ($null -eq $SjNcE) { return '' }
    return [string](Get-Prop2 $SjNcE 'code')
}

function Get-NameStoreSha {
    param([string]$SjNsHome)
    $SjNsFile = Join-Path (Join-Path $SjNsHome '.keel') 'project-codes.json'
    if (-not (Test-Path -LiteralPath $SjNsFile)) { return 'none' }
    return (Get-FileSha -SjPath $SjNsFile)
}

# The line after a preview's 'BODY:' line, or after its first 'COMMENT 1 ->' line, for one signal.
function Get-NameLineAfter {
    param([string]$SjNlText, [string]$SjNlId, [string]$SjNlLead)
    $SjNlParsed = Get-PubSections -SjText $SjNlText
    if (-not $SjNlParsed.Sections.ContainsKey($SjNlId)) { return '' }
    $SjNlBody = @($SjNlParsed.Sections[$SjNlId].Body)
    for ($SjNlK = 0; $SjNlK -lt ($SjNlBody.Count - 1); $SjNlK++) {
        if ($SjNlBody[$SjNlK].StartsWith($SjNlLead)) { return [string]$SjNlBody[$SjNlK + 1] }
    }
    return ''
}

# The first line of the last issue body the fake received.
function Get-NameSentFirst {
    param([string]$SjNfBodies)
    $SjNfAll = @(Get-PubBodies -SjBodies $SjNfBodies)
    if ($SjNfAll.Count -eq 0) { return '' }
    return ((([string](Get-Prop2 $SjNfAll[$SjNfAll.Count - 1] 'body')) -split "`n")[0]).TrimEnd("`r")
}

# Every file under a folder, as one string of relative path and hash per file.
function Get-NameTreeSha {
    param([string]$SjNtDir)
    $SjNtOut = @()
    foreach ($SjNtF in @(Get-ChildItem -LiteralPath $SjNtDir -Recurse -File -Force | Sort-Object FullName)) {
        $SjNtOut += ($SjNtF.FullName.Substring($SjNtDir.Length) + '|' + (Get-FileSha -SjPath $SjNtF.FullName))
    }
    return ($SjNtOut -join "`n")
}

function Invoke-NameCases {
    param([string]$SjTempRoot)

    $SjNmHome = Join-Path $SjTempRoot 'name-home'
    $SjNmGh   = Join-Path $SjTempRoot 'name-gh'
    $SjNmMode = Join-Path $SjTempRoot 'name-gh-mode'
    $SjNmLog  = Join-Path $SjTempRoot 'name-gh.log'
    $SjNmBod  = Join-Path $SjTempRoot 'name-gh-bodies.txt'
    New-PublishGh -SjDir $SjNmGh -SjLog $SjNmLog -SjBodies $SjNmBod -SjMode $SjNmMode
    Set-PubMode -SjMode $SjNmMode -SjWord 'private'
    $SjNmSfx = [System.Guid]::NewGuid().ToString('N').Substring(0, 6)
    $SjNmMachine = 'QZ' + 'NAMEHOST-' + $SjNmSfx.ToUpper()
    $SjNmArgs = @{ SjHome = $SjNmHome; SjGhDir = $SjNmGh; SjMachine = $SjNmMachine }
    $SjNmRepo = @{}
    $SjNmName = @{}
    foreach ($SjNmL in @('a', 'b', 'c', 'd', 'e', 'f')) {
        $SjNmName[$SjNmL] = 'pn' + $SjNmL + $SjNmSfx
        $SjNmRepo[$SjNmL] = Join-Path $SjTempRoot $SjNmName[$SjNmL]
        New-Fixture -SjRepo $SjNmRepo[$SjNmL] -SjHome $SjNmHome
    }
    $SjNmT = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-target', '-Repo', 'example/pub')
    if ($SjNmT.Code -ne 0) { throw "fixture signals-target failed (exit $($SjNmT.Code))" }
    $SjNmCodeRx = '^proj-[0-9a-f]{8}$'

    # --- HARNESS: each fixture project is known by its folder's name ------------------------
    $SjNmList = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('list')
    $SjNmFirst = @(@($SjNmList.Text -split "`n") | ForEach-Object { (([string]$_).Trim() -split '\s+')[0] })
    $SjNmKnown = @($SjNmName.Values | Where-Object { $SjNmFirst -contains $_ }).Count
    Add-Result 'PN-HARNESS-CONTROL-projects-known' (($SjNmList.Code -eq 0) -and ($SjNmKnown -eq 6)) "list must name each of the six fixture projects by its folder's name; exit $($SjNmList.Code), named $SjNmKnown"

    # --- PN1 (a): the issue body names a project not allowed by its code --------------------
    $SjNmA = $SjNmName['a']
    $SjNm1Id = New-PubSignal -SjRepo $SjNmRepo['a'] @SjNmArgs -SjDetail 'fixture detail for the project line'
    $SjNm1 = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm1Id, '-Path', $SjNmRepo['a'])
    $SjNm1Line = Get-NameLineAfter -SjNlText $SjNm1.Text -SjNlId $SjNm1Id -SjNlLead 'BODY:'
    $SjNm1Code = Get-NameCode -SjNcHome $SjNmHome -SjNcProject $SjNmA
    # The control previews the SAME signal once its project's name is allowed; the name is then
    # withdrawn and the signal sent, so the body sent can be compared with the case's preview.
    $SjNm1Allow = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmA, '-Allow')
    $SjNm1b = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm1Id, '-Path', $SjNmRepo['a'])
    $SjNm1bLine = Get-NameLineAfter -SjNlText $SjNm1b.Text -SjNlId $SjNm1Id -SjNlLead 'BODY:'
    $SjNm1Clear = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmA, '-Clear')
    $SjNm1Ap = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjNm1Id, '-Path', $SjNmRepo['a'])
    $SjNm1Sent = Get-NameSentFirst -SjNfBodies $SjNmBod
    $SjNm1Want = "**Signal $SjNm1Id** filed from project ``$SjNm1Code``, phase ``W1.1``."
    $SjNm1Ok = ($SjNm1.Code -eq 0) -and ($SjNm1Code -cmatch $SjNmCodeRx) -and ($SjNm1Line -ceq $SjNm1Want) -and
               -not (Test-PubHas $SjNm1Line $SjNmA) -and ($SjNm1Clear.Code -eq 0) -and ($SjNm1Ap.Code -eq 0) -and ($SjNm1Sent -ceq $SjNm1Line)
    $SjNm1bOk = ($SjNm1Allow.Code -eq 0) -and ($SjNm1bLine -ceq "**Signal $SjNm1Id** filed from project ``$SjNmA``, phase ``W1.1``.")
    Add-Pair 'PN1-body-names-the-project-by-its-code' `
        $SjNm1Ok "a project not allowed must preview 'filed from project <code>', proj- and eight hex, the store's code and not the name, and -Apply after -Clear must send that same first line; preview exit $($SjNm1.Code), code shape $($SjNm1Code -cmatch $SjNmCodeRx), line matches $($SjNm1Line -ceq $SjNm1Want), clear exit $($SjNm1Clear.Code), apply exit $($SjNm1Ap.Code), sent equal $($SjNm1Sent -ceq $SjNm1Line)" `
        $SjNm1bOk "after signals-name -Project <name> -Allow a preview of the same signal must name the project; allow exit $($SjNm1Allow.Code), line matches $($SjNm1bOk)" `
        ($SjNm1Ok -and $SjNm1bOk -and ($SjNm1Line -cne $SjNm1bLine)) 'an allowed and a not-allowed project must be named differently'

    # --- PN2 (b): one project's pushes carry one code, two projects two codes ----------------
    $SjNm2Codes = @()
    foreach ($SjNm2L in @('b', 'b', 'c')) {
        $SjNm2Id = New-PubSignal -SjRepo $SjNmRepo[$SjNm2L] @SjNmArgs -SjDetail 'fixture detail for one code per project'
        $SjNm2Ap = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjNm2Id, '-Path', $SjNmRepo[$SjNm2L])
        $SjNm2First = Get-NameSentFirst -SjNfBodies $SjNmBod
        $SjNm2Got = ''
        if (($SjNm2Ap.Code -eq 0) -and ($SjNm2First -match '^\*\*Signal S\d{4}\*\* filed from project `([^`]+)`')) { $SjNm2Got = $Matches[1] }
        $SjNm2Codes += $SjNm2Got
    }
    $SjNm2Same = ($SjNm2Codes[0] -cmatch $SjNmCodeRx) -and ($SjNm2Codes[0] -ceq $SjNm2Codes[1])
    $SjNm2Diff = ($SjNm2Codes[2] -cmatch $SjNmCodeRx) -and ($SjNm2Codes[2] -cne $SjNm2Codes[0])
    Add-Pair 'PN2-one-code-per-project' `
        $SjNm2Same "two pushes from one project must carry one code of the form; got shapes $($SjNm2Codes[0] -cmatch $SjNmCodeRx)/$($SjNm2Codes[1] -cmatch $SjNmCodeRx), equal $($SjNm2Codes[0] -ceq $SjNm2Codes[1])" `
        $SjNm2Diff "a push from a second project must carry a different code of the form; shape $($SjNm2Codes[2] -cmatch $SjNmCodeRx), differs $($SjNm2Codes[2] -cne $SjNm2Codes[0])" `
        ($SjNm2Same -and $SjNm2Diff) 'the code must follow the project'

    # --- PN3 (c): a code is made in the state home, never in a project folder or its state ----
    $SjNmD = $SjNmName['d']
    $SjNm3Id = New-PubSignal -SjRepo $SjNmRepo['d'] @SjNmArgs -SjDetail 'fixture detail for where a code is kept'
    $SjNm3State = Join-Path (Join-Path (Join-Path (Join-Path $SjNmHome '.keel') 'projects') $SjNmD) 'state.json'
    $SjNm3Before = Get-NameTreeSha -SjNtDir $SjNmRepo['d']
    $SjNm3StateBefore = Get-FileSha -SjPath $SjNm3State
    $SjNm3Had = Get-NameCode -SjNcHome $SjNmHome -SjNcProject $SjNmD
    $SjNm3 = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm3Id, '-Path', $SjNmRepo['d'])
    $SjNm3Line = Get-NameLineAfter -SjNlText $SjNm3.Text -SjNlId $SjNm3Id -SjNlLead 'BODY:'
    $SjNm3Code = Get-NameCode -SjNcHome $SjNmHome -SjNcProject $SjNmD
    $SjNm3Ok = ($SjNm3.Code -eq 0) -and ($SjNm3Had -eq '') -and ($SjNm3Code -cmatch $SjNmCodeRx) -and
               ($SjNm3Line -ceq "**Signal $SjNm3Id** filed from project ``$SjNm3Code``, phase ``W1.1``.") -and
               ((Get-NameTreeSha -SjNtDir $SjNmRepo['d']) -ceq $SjNm3Before) -and ((Get-FileSha -SjPath $SjNm3State) -ceq $SjNm3StateBefore)
    # The control: the same two instruments see a write that does change the project's state.
    $SjNm3Fr = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('note-friction', '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'fixture friction', '-Path', $SjNmRepo['d'])
    $SjNm3CtlOk = ($SjNm3Fr.Code -eq 0) -and ((Get-FileSha -SjPath $SjNm3State) -cne $SjNm3StateBefore)
    Add-Pair 'PN3-code-kept-in-the-state-home' `
        $SjNm3Ok "a preview making a project's first code must leave its folder and state.json byte-identical while the state home's store gains that code, the one the preview printed; exit $($SjNm3.Code), had a code before '$($SjNm3Had -ne '')', store code shape $($SjNm3Code -cmatch $SjNmCodeRx)" `
        $SjNm3CtlOk "a note-friction on the same project must move its state.json's hash; exit $($SjNm3Fr.Code)" `
        ($SjNm3Ok -and $SjNm3CtlOk) 'the hash must see a change to the state and see none from the code'

    # --- PN4 (d): signals-name lists codes and allowances; -Clear brings the code back -------
    $SjNmB = $SjNmName['b']
    $SjNm4CodeA = Get-NameCode -SjNcHome $SjNmHome -SjNcProject $SjNmA
    $SjNm4CodeB = Get-NameCode -SjNcHome $SjNmHome -SjNcProject $SjNmB
    $SjNm4Allow = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmA, '-Allow')
    $SjNm4L1 =Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name')
    $SjNm4L1Lines = @(@($SjNm4L1.Text -split "`n") | ForEach-Object { ([string]$_).TrimEnd("`r") })
    $SjNm4AAllowed = @($SjNm4L1Lines | Where-Object { $_ -cmatch ('^  ' + [regex]::Escape($SjNmA) + '\s+' + [regex]::Escape($SjNm4CodeA) + '\s+name allowed since ') }).Count
    $SjNm4BCode = @($SjNm4L1Lines | Where-Object { $_ -cmatch ('^  ' + [regex]::Escape($SjNmB) + '\s+' + [regex]::Escape($SjNm4CodeB) + '\s+code$') }).Count
    $SjNm4Ok = ($SjNm4Allow.Code -eq 0) -and ($SjNm4L1.Code -eq 0) -and ($SjNm4CodeA -cmatch $SjNmCodeRx) -and ($SjNm4CodeB -cmatch $SjNmCodeRx) -and ($SjNm4AAllowed -eq 1) -and ($SjNm4BCode -eq 1)
    $SjNm4Clr = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmA, '-Clear')
    $SjNm4L2 = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name')
    $SjNm4ACode = @(@($SjNm4L2.Text -split "`n") | ForEach-Object { ([string]$_).TrimEnd("`r") } | Where-Object { $_ -cmatch ('^  ' + [regex]::Escape($SjNmA) + '\s+' + [regex]::Escape($SjNm4CodeA) + '\s+code$') }).Count
    $SjNm4Id = New-PubSignal -SjRepo $SjNmRepo['a'] @SjNmArgs -SjDetail 'fixture detail after the name is withdrawn'
    $SjNm4Pv = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm4Id, '-Path', $SjNmRepo['a'])
    $SjNm4Line = Get-NameLineAfter -SjNlText $SjNm4Pv.Text -SjNlId $SjNm4Id -SjNlLead 'BODY:'
    $SjNm4CtlOk = ($SjNm4Clr.Code -eq 0) -and ($SjNm4L2.Code -eq 0) -and ($SjNm4ACode -eq 1) -and ($SjNm4Line -ceq "**Signal $SjNm4Id** filed from project ``$SjNm4CodeA``, phase ``W1.1``.")
    Add-Pair 'PN4-signals-name-lists-and-clears' `
        $SjNm4Ok "signals-name must list the allowed project with its code as 'name allowed since' and another with its code as 'code'; exit $($SjNm4L1.Code), allowed line $SjNm4AAllowed, code line $SjNm4BCode" `
        $SjNm4CtlOk "after -Clear the listing must show that project's same code as 'code' and its next preview must name it by that code; clear exit $($SjNm4Clr.Code), code line $SjNm4ACode, preview line matches $($SjNm4Line -ceq "**Signal $SjNm4Id** filed from project ``$SjNm4CodeA``, phase ``W1.1``.")" `
        ($SjNm4Ok -and $SjNm4CtlOk) 'one project must be listed differently before and after -Clear'

    # --- PN5 (e): signals-name's refusals write nothing, beside a success on the same store -----
    $SjNm5Before = Get-NameStoreSha -SjNsHome $SjNmHome
    $SjNm5Ok = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmB, '-Allow')
    $SjNm5After = Get-NameStoreSha -SjNsHome $SjNmHome
    $SjNm5Undo = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmB, '-Clear')
    $SjNm5CtlOk = ($SjNm5Ok.Code -eq 0) -and ($SjNm5After -ne $SjNm5Before) -and ($SjNm5Undo.Code -eq 0)
    $SjNm5CtlWhy = "signals-name -Project <known> -Allow must exit 0 and move the store's hash; exit $($SjNm5Ok.Code), moved $($SjNm5After -ne $SjNm5Before), undo exit $($SjNm5Undo.Code)"
    $SjNm5Unknown = 'pn' + 'zz' + $SjNmSfx
    $SjNm5Cases = @(
        @('unknown-project', @('signals-name', '-Project', $SjNm5Unknown, '-Allow'), 91, 'is known on this machine'),
        @('allow-and-clear', @('signals-name', '-Project', $SjNmB, '-Allow', '-Clear'), 90, 'not both'),
        @('project-alone',   @('signals-name', '-Project', $SjNmB), 90, '-Project needs -Allow'),
        @('allow-alone',     @('signals-name', '-Allow'), 90, 'act on one project'))
    foreach ($SjNm5C in $SjNm5Cases) {
        $SjNm5S0 = Get-NameStoreSha -SjNsHome $SjNmHome
        $SjNm5R = Invoke-Wrapper -SjHome $SjNmHome -SjArgs $SjNm5C[1]
        $SjNm5S1 = Get-NameStoreSha -SjNsHome $SjNmHome
        $SjNm5CaseOk = ($SjNm5R.Code -eq $SjNm5C[2]) -and (Test-PubHas $SjNm5R.Text $SjNm5C[3]) -and (Test-PubHas $SjNm5R.Text 'Nothing was changed') -and ($SjNm5S0 -ceq $SjNm5S1)
        Add-Pair ('PN5-refuses-' + $SjNm5C[0]) `
            $SjNm5CaseOk "must exit $($SjNm5C[2]) naming why and that nothing was changed, with the store's hash unchanged; exit $($SjNm5R.Code), message $((Test-PubHas $SjNm5R.Text $SjNm5C[3])), unchanged $($SjNm5S0 -ceq $SjNm5S1)" `
            $SjNm5CtlOk $SjNm5CtlWhy `
            ($SjNm5CaseOk -and $SjNm5CtlOk -and ($SjNm5R.Code -ne $SjNm5Ok.Code)) 'a refusal and a success on the same store must be answered differently'
    }

    # --- PN6 (f): a sighting's comment names its project the same way --------------------------
    $SjNmE = $SjNmName['e']
    $SjNm6Id = New-PubSignal -SjRepo $SjNmRepo['e'] @SjNmArgs -SjDetail 'fixture detail for the sighting line'
    $SjNm6Ap = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Apply', '-Id', $SjNm6Id, '-Path', $SjNmRepo['e'])
    $SjNm6Sg = Invoke-WrapperPub @SjNmArgs -SjArgs @('signal', '-Id', $SjNm6Id, '-Phase', 'W1.1', '-Detail', 'fixture sighting for the project line', '-Evidence', 'fixture', '-Path', $SjNmRepo['e'])
    $SjNm6Pv = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm6Id, '-Path', $SjNmRepo['e'])
    $SjNm6Line = Get-NameLineAfter -SjNlText $SjNm6Pv.Text -SjNlId $SjNm6Id -SjNlLead 'COMMENT 1 ->'
    $SjNm6Code = Get-NameCode -SjNcHome $SjNmHome -SjNcProject $SjNmE
    $SjNm6Ok = ($SjNm6Ap.Code -eq 0) -and ($SjNm6Sg.Code -eq 0) -and ($SjNm6Code -cmatch $SjNmCodeRx) -and
               ($SjNm6Line -ceq "**Signal $SjNm6Id seen again**, from project ``$SjNm6Code``, phase ``W1.1``.")
    $SjNm6Allow = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmE, '-Allow')
    $SjNm6Pv2 = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm6Id, '-Path', $SjNmRepo['e'])
    $SjNm6Line2 = Get-NameLineAfter -SjNlText $SjNm6Pv2.Text -SjNlId $SjNm6Id -SjNlLead 'COMMENT 1 ->'
    $SjNm6CtlOk = ($SjNm6Allow.Code -eq 0) -and ($SjNm6Line2 -ceq "**Signal $SjNm6Id seen again**, from project ``$SjNmE``, phase ``W1.1``.")
    $null = Invoke-Wrapper -SjHome $SjNmHome -SjArgs @('signals-name', '-Project', $SjNmE, '-Clear')
    Add-Pair 'PN6-sighting-names-the-project-by-its-code' `
        $SjNm6Ok "a sighting's comment from a project not allowed must read 'from project <code>' with the store's code; push exit $($SjNm6Ap.Code), sighting exit $($SjNm6Sg.Code), code shape $($SjNm6Code -cmatch $SjNmCodeRx), line matches $($SjNm6Ok)" `
        $SjNm6CtlOk "once its name is allowed the same comment must name it; allow exit $($SjNm6Allow.Code), line matches $SjNm6CtlOk" `
        ($SjNm6Ok -and $SjNm6CtlOk -and ($SjNm6Line -cne $SjNm6Line2)) 'an allowed and a not-allowed project must be named differently in a comment'

    # --- PN7 (g): a report whose only private name was its project line is no longer held -----
    $SjNmF = $SjNmName['f']
    $SjNm7Old = Get-NameRefWrapper -SjNrRoot $SjTempRoot
    Add-Result 'PN-HARNESS-CONTROL-older-keel-extracted' (Test-Path -LiteralPath $SjNm7Old) "the keel of -NameRef must extract to a wrapper that does not know signals-name"
    Set-PubList -SjHome $SjNmHome -SjLines @('# fixture list', $SjNmF)
    $SjNm7Id = New-PubSignal -SjRepo $SjNmRepo['f'] @SjNmArgs -SjDetail 'fixture detail that names nothing private'
    $SjNm7 = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm7Id, '-Path', $SjNmRepo['f'])
    $SjNm7Parsed = Get-PubSections -SjText $SjNm7.Text
    $SjNm7Count = -2
    if ($SjNm7Parsed.Sections.ContainsKey($SjNm7Id)) { $SjNm7Count = $SjNm7Parsed.Sections[$SjNm7Id].Count }
    $SjNm7Saved = $script:SjStateWrapper
    try {
        $script:SjStateWrapper = $SjNm7Old
        $SjNm7o = Invoke-WrapperPub @SjNmArgs -SjArgs @('signals-push', '-Id', $SjNm7Id, '-Path', $SjNmRepo['f'])
    }
    finally { $script:SjStateWrapper = $SjNm7Saved }
    $SjNm7oFs = @(Get-PubFindingsOf (Get-PubSections -SjText $SjNm7o.Text) $SjNm7Id | Where-Object { ($_.Category -ceq 'a private-names entry') -and ($_.ListLine -eq 2) -and ($_.Places -ceq 'body line 1') })
    Set-PubList -SjHome $SjNmHome -SjLines $null
    Add-Pair 'PN7-project-line-not-held' `
        (($SjNm7.Code -eq 0) -and ($SjNm7Count -eq 0)) "with the project's name on the list, this keel's preview of a report that names nothing private must show FINDINGS: 0; exit $($SjNm7.Code), findings $SjNm7Count" `
        (($SjNm7o.Code -eq 0) -and ($SjNm7oFs.Count -eq 1)) "the keel of -NameRef previewing the same report must hold exactly one list-entry finding, on body line 1, the project line; exit $($SjNm7o.Code), such findings $($SjNm7oFs.Count)" `
        (($SjNm7Count -eq 0) -and ($SjNm7oFs.Count -eq 1)) 'the project line must be what the older keel found and this one no longer sends'
}


# A property of a parsed record, or $null when it has none: under strict mode a missing property
# throws on a plain read.
function Get-Prop2 {
    param($SjObj, [string]$SjName)
    if ($null -eq $SjObj) { return $null }
    $SjP = $SjObj.PSObject.Properties[$SjName]
    if ($null -eq $SjP) { return $null }
    return $SjP.Value
}

# ---------------------------------------------------------------------------
# GROUP RECORD's helpers. What a signal record holds and what a push sends from it: the issue's
# short title, the release beside the plugin version, no temp file, attaching a known issue to a
# record, and a sighting of an open signal, listed and posted as a comment. Its own fake gh,
# FIRST on PATH, logs every call, answers 'repo view' with PRIVATE, answers 'issue view <n> --repo
# <owner/name>' from a fixture file as group LINK's does, appends every body it reads on standard
# input to a bodies file, refuses a body holding the word FAILME, and answers an issue POST with a
# number and a URL. It refuses 'issue close' while a file named closefail sits in its own folder,
# a test of the close verb alone, since 'api' is dispatched after that line and a comment must still
# be answered; no row but group REFILE's close-failure row creates it. Every child runs with
# KEEL_OUTWARD=allow; every repo is under example/.
# ---------------------------------------------------------------------------
function New-RecordGh {
    param([string]$SjDir, [string]$SjLog, [string]$SjFix, [string]$SjBodies)
    New-Item -ItemType Directory -Path $SjDir -Force | Out-Null
    New-Item -ItemType Directory -Path $SjFix -Force | Out-Null
    $SjCap = Join-Path $SjDir 'cap.txt'
    Set-Content -LiteralPath (Join-Path $SjDir 'gh.cmd') -Encoding ASCII -Value @(
        '@echo off',
        ('echo %*>>"' + $SjLog + '"'),
        'if "%1"=="repo" ( echo PRIVATE& exit /b 0 )',
        'if "%1"=="issue" if "%2"=="view" goto view',
        ('if "%1"=="issue" if "%2"=="close" if exist "' + $SjDir + '\closefail" ( echo fake gh: close refused 1>&2 & exit /b 1 )'),
        'if "%1"=="issue" if "%2"=="close" exit /b 0',
        'if "%1"=="api" goto api',
        'exit /b 7',
        ':view',
        'set "SJREPO=%5"',
        'set "SJREPO=%SJREPO:/=_%"',
        ('if exist "' + $SjFix + '\%SJREPO%_%3.json" ( type "' + $SjFix + '\%SJREPO%_%3.json" & exit /b 0 )'),
        'echo fake gh: no such fixture 1>&2',
        'exit /b 1',
        ':api',
        ('if "%6"=="-" ( findstr "^" >"' + $SjCap + '" ) else ( type nul >"' + $SjCap + '" )'),
        ('type "' + $SjCap + '" >>"' + $SjBodies + '"'),
        ('echo.>>"' + $SjBodies + '"'),
        ('echo ----SJ-BODY-END---->>"' + $SjBodies + '"'),
        ('findstr /c:"FAILME" "' + $SjCap + '" >nul && ( echo fake gh: refused 1>&2 & exit /b 1 )'),
        'if "%4"=="repos/example/rec/issues" goto created',
        'echo https://github.com/example/rec/issues/101-comment',
        'exit /b 0',
        ':created',
        'echo 101',
        'echo https://github.com/example/rec/issues/101',
        'exit /b 0')
}

# A child run of a wrapper - the one under test unless another is named - with the record fake
# first on PATH, KEEL_OUTWARD=allow, and TEMP and TMP moved when a folder is given.
function Invoke-WrapperRec {
    param([string[]]$SjArgs, [string]$SjHome, [string]$SjGhDir, [string]$SjWrapper = '', [string]$SjTemp = '')
    if ($SjWrapper -eq '') { $SjWrapper = $SjStateWrapper }
    $SjPrev = @{ PATH = $env:PATH; KEEL_OUTWARD = $env:KEEL_OUTWARD; USERPROFILE = $env:USERPROFILE; TEMP = $env:TEMP; TMP = $env:TMP }
    $SjPrevPref = $ErrorActionPreference
    $SjLines = @()
    $SjCode = 0
    try {
        Set-EnvVar 'PATH' ($SjGhDir + ';' + $SjPrev.PATH)
        Set-EnvVar 'KEEL_OUTWARD' 'allow'
        $env:PSModuleAnalysisCachePath = Join-Path $SjTempRoot 'ModuleAnalysisCache'
        Initialize-ScratchModuleCache
        Set-EnvVar 'USERPROFILE' $SjHome
        if ($SjTemp -ne '') { Set-EnvVar 'TEMP' $SjTemp; Set-EnvVar 'TMP' $SjTemp }
        $ErrorActionPreference = 'Continue'
        $SjLines = & $SjPwsh -NoProfile -ExecutionPolicy Bypass -File $SjWrapper @SjArgs 2>&1 | ForEach-Object { $_.ToString() }
        $SjCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $SjPrevPref
        foreach ($SjK in @('PATH', 'KEEL_OUTWARD', 'USERPROFILE', 'TEMP', 'TMP')) { Set-EnvVar $SjK $SjPrev[$SjK] }
    }
    return [pscustomobject]@{ Code = $SjCode; Text = (@($SjLines) -join "`n") }
}

# A scratch home and project of its own, destination example/rec, so no row's pending set holds
# another row's signals.
function New-RecHome {
    param([string]$SjRoot, [string]$SjName, [switch]$SjQuarantined)
    $SjHomeDir = Join-Path $SjRoot "$SjName-home"
    $SjProj = Join-Path $SjRoot "$SjName-project"
    if ($SjQuarantined) {
        New-Item -ItemType Directory -Path $SjProj -Force | Out-Null
        $SjQ = Invoke-Wrapper -SjHome $SjHomeDir -SjArgs @('init-project', '-Title', 'record quarantine fixture', '-Path', $SjProj, '-Tracker', 'none', '-Quarantine')
        if ($SjQ.Code -ne 0) { throw "fixture quarantined init-project failed (exit $($SjQ.Code)): $($SjQ.Text)" }
        foreach ($SjStep in @(@('add-goal', '-Id', 'G1', '-Text', 'fixture goal'),
                              @('add-workstream', '-Id', 'W1', '-Title', 'fixture workstream', '-Parent', 'root', '-Goals', 'G1'),
                              @('add-phase', '-Phase', 'W1.1', '-Scope', 'fixture phase', '-Actor', 'agent', '-RunOrder', '1'))) {
            $SjR = Invoke-Wrapper -SjHome $SjHomeDir -SjArgs (@($SjStep) + @('-Path', $SjProj))
            if ($SjR.Code -ne 0) { throw "fixture step '$($SjStep[0])' failed (exit $($SjR.Code)): $($SjR.Text)" }
        }
    }
    else { New-Fixture -SjRepo $SjProj -SjHome $SjHomeDir }
    $SjT = Invoke-Wrapper -SjHome $SjHomeDir -SjArgs @('signals-target', '-Repo', 'example/rec')
    if ($SjT.Code -ne 0) { throw "fixture signals-target failed (exit $($SjT.Code)): $($SjT.Text)" }
    return [pscustomobject]@{ Home = $SjHomeDir; Proj = $SjProj; Store = (Join-Path (Join-Path $SjHomeDir '.keel') 'signals') }
}

function New-RecSignal {
    param($SjFx, [string]$SjGhDir, [string]$SjDetail, [string[]]$SjExtra = @(), [string]$SjWrapper = '')
    $SjR = Invoke-WrapperRec -SjHome $SjFx.Home -SjGhDir $SjGhDir -SjWrapper $SjWrapper -SjArgs (@(
        'signal', '-Kind', 'gap', '-Phase', 'W1.1', '-Detail', $SjDetail,
        '-Evidence', 'scripts/test-signal-judgement.ps1 - fixture, no real defect', '-Path', $SjFx.Proj) + $SjExtra)
    if ($SjR.Code -ne 0) { throw "fixture signal failed (exit $($SjR.Code)): $($SjR.Text)" }
    foreach ($SjL in @($SjR.Text -split "`n")) { if ($SjL -match 'Filed signal\s+(S\d{4})') { return $Matches[1] } }
    throw "could not read the filed signal id from: $($SjR.Text)"
}

# One SHA-256 over every signal file in a store, in name order, so a refusal can be shown to have
# left the whole store byte-identical.
function Get-StoreSha {
    param([string]$SjStore)
    $SjParts = @()
    foreach ($SjF in @(Get-ChildItem -LiteralPath $SjStore -Filter 'S*.json' -File | Sort-Object Name)) { $SjParts += ($SjF.Name + '=' + (Get-FileSha -SjPath $SjF.FullName)) }
    return ($SjParts -join ';')
}

function Get-SectionTitle {
    param($SjParsed, [string]$SjId)
    if (-not $SjParsed.Sections.ContainsKey($SjId)) { return '<no section>' }
    foreach ($SjL in @($SjParsed.Sections[$SjId].Body)) { if ($SjL -match '^TITLE: (.*)$') { return $Matches[1] } }
    return '<no title>'
}

# The "What happened" text of one preview section: the lines between that heading's blank line and
# the blank line before "### Evidence".
function Get-SectionWhatHappened {
    param($SjParsed, [string]$SjId)
    if (-not $SjParsed.Sections.ContainsKey($SjId)) { return '<no section>' }
    $SjBody = @($SjParsed.Sections[$SjId].Body)
    $SjA = [array]::IndexOf($SjBody, '### What happened')
    $SjB = [array]::IndexOf($SjBody, '### Evidence')
    if ($SjA -lt 0 -or $SjB -lt ($SjA + 3)) { return '<no what happened>' }
    return (@($SjBody[($SjA + 2)..($SjB - 2)]) -join "`n")
}

function Get-OldTitle {
    param([string]$SjKind, [string]$SjDetail)
    $SjT = "[signal:$SjKind] $SjDetail"
    if ($SjT.Length -gt 240) { $SjT = $SjT.Substring(0, 237) + '...' }
    return $SjT
}

# A wrapper copy laid out as a directory source: <root>\.claude-plugin\marketplace.json two levels
# above the plugin root, or as an installed copy under <root>\plugins\cache\<marketplace>\... with
# the marketplace's manifest under <root>\plugins\marketplaces\<marketplace>.
function New-ReleaseLayout {
    param([string]$SjRoot, [string]$SjShape, [string]$SjManifest)
    $SjPj = Join-Path $SjRepoRoot 'plugins\keel-workflow\.claude-plugin\plugin.json'
    $SjVer = [string]((Get-Content -Raw -LiteralPath $SjPj | ConvertFrom-Json).version)
    if ($SjShape -eq 'dir') {
        $SjPlugin = Join-Path $SjRoot 'plugins\keel-workflow'
        $SjManDir = Join-Path $SjRoot '.claude-plugin'
    }
    else {
        $SjPlugin = Join-Path $SjRoot ('plugins\cache\recmk\keel-workflow\' + $SjVer)
        $SjManDir = Join-Path $SjRoot 'plugins\marketplaces\recmk\.claude-plugin'
    }
    $SjWrapDir = Join-Path $SjPlugin 'skills\keel-orchestrator\wrappers'
    New-Item -ItemType Directory -Path $SjWrapDir -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $SjPlugin '.claude-plugin') -Force | Out-Null
    New-Item -ItemType Directory -Path $SjManDir -Force | Out-Null
    Copy-Item -LiteralPath $SjPj -Destination (Join-Path $SjPlugin '.claude-plugin\plugin.json') -Force
    Copy-Item -LiteralPath $SjStateWrapper -Destination (Join-Path $SjWrapDir 'keel-state.ps1') -Force
    if ($SjManifest -ne '') {
        [System.IO.File]::WriteAllText((Join-Path $SjManDir 'marketplace.json'), $SjManifest, (New-Object System.Text.UTF8Encoding($false)))
    }
    return [pscustomobject]@{ Wrapper = (Join-Path $SjWrapDir 'keel-state.ps1'); Version = $SjVer; ManDir = $SjManDir }
}

function Get-KeelTempFiles {
    param([string]$SjDir)
    return @(Get-ChildItem -LiteralPath $SjDir -Filter 'keel-*' -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Name } | Sort-Object)
}

# Every line of a captured run, carriage returns trimmed.
function Get-RunLines {
    param([string]$SjText)
    return @(@($SjText -split "`n") | ForEach-Object { $_.TrimEnd("`r") })
}

# ---------------------------------------------------------------------------
# GROUP RECORD
# ---------------------------------------------------------------------------
function Invoke-RecordCases {
    param([string]$SjTempRoot)

    $SjRoot   = Join-Path $SjTempRoot 'rec'
    $SjGhDir  = Join-Path $SjRoot 'gh'
    $SjLog    = Join-Path $SjRoot 'gh.log'
    $SjFix    = Join-Path $SjRoot 'fixtures'
    $SjBodies = Join-Path $SjRoot 'bodies.txt'
    New-Item -ItemType Directory -Path $SjRoot -Force | Out-Null
    New-RecordGh -SjDir $SjGhDir -SjLog $SjLog -SjFix $SjFix -SjBodies $SjBodies
    $SjSfx = [System.Guid]::NewGuid().ToString('N').Substring(0, 6)

    # --- HARNESS: the record fake is what gh resolves to ------------------------------------
    $SjFx1 = New-RecHome -SjRoot $SjRoot -SjName 'titles'
    $SjLong = 'This first sentence of the fixture detail is deliberately long so that a title built from it is cut on a word boundary well before its end, and it runs on past two hundred and forty characters so that the old builder has to cut it as well, which is the point. A second sentence follows it.'
    $SjFirst = $SjLong.Substring(0, $SjLong.IndexOf('. A second') + 1)
    $SjUn = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail $SjLong
    $SjPlanted = "planted short title $SjSfx"
    $SjTi = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Titled fixture detail. More text.' -SjExtra @('-Title', $SjPlanted)
    $SjPv1 = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('signals-push')
    Add-Result 'REC-HARNESS-CONTROL-record-gh-reached' `
        (($SjPv1.Code -eq 0) -and (@(Get-GhLogLines -SjLog $SjLog) -contains 'repo view example/rec --json visibility --jq .visibility')) `
        "the preview must exit 0 and its visibility read must be logged by the record fake; exit $($SjPv1.Code)"
    $SjP1 = Get-PubSections -SjText $SjPv1.Text

    # --- REC1: the issue title is short ------------------------------------------------------
    $SjTitTi = Get-SectionTitle $SjP1 $SjTi
    $SjTitUn = Get-SectionTitle $SjP1 $SjUn
    Add-Pair 'REC1-titled-uses-the-title' `
        ($SjTitTi -ceq "[signal:gap] $SjPlanted") "a signal filed with -Title must preview '[signal:gap] <title>' exactly; got [$SjTitTi]" `
        (($SjTitUn -cne "[signal:gap] $SjPlanted") -and $SjTitUn.StartsWith('[signal:gap] ')) "the untitled signal in the same preview must not carry it; got [$SjTitUn]" `
        ($SjTitTi -cne $SjTitUn) 'the two titles must differ'
    $SjText1 = ''
    if ($SjTitUn.StartsWith('[signal:gap] ')) { $SjText1 = $SjTitUn.Substring(13) }
    $SjStem = $SjText1
    if ($SjStem.EndsWith('...')) { $SjStem = $SjStem.Substring(0, $SjStem.Length - 3) }
    $SjBoundOk = ($SjText1.Length -gt 0) -and ($SjText1.Length -le 80) -and $SjText1.EndsWith('...') -and
                 $SjFirst.StartsWith($SjStem) -and ($SjFirst.Length -gt $SjStem.Length) -and ($SjFirst[$SjStem.Length] -eq ' ')
    $SjOld1 = Get-OldTitle 'gap' $SjLong
    Add-Pair 'REC1-derived-title-is-bounded-on-a-word' `
        $SjBoundOk "with no -Title the title must be the first sentence's whole words, at most 80 characters with '...'; got [$SjText1] ($($SjText1.Length))" `
        (($SjOld1.Length -eq 240) -and ($SjTitUn -cne $SjOld1)) "the old 240-character title of the same detail must be 240 long and not what is previewed; old length $($SjOld1.Length)" `
        ($SjTitUn.Length -lt $SjOld1.Length) 'the previewed title must be shorter than the old one'
    $SjNoteUn = 0
    $SjNoteTi = 0
    if ($SjP1.Sections.ContainsKey($SjUn)) { $SjNoteUn = @($SjP1.Sections[$SjUn].Body | Where-Object { $_ -like "*(title taken from the detail's first sentence*" }).Count }
    if ($SjP1.Sections.ContainsKey($SjTi)) { $SjNoteTi = @($SjP1.Sections[$SjTi].Body | Where-Object { $_ -like "*(title taken from the detail's first sentence*" }).Count }
    Add-Pair 'REC1-derived-title-is-noted' `
        ($SjNoteUn -eq 1) "the untitled section must say once that its title came from the detail; got $SjNoteUn" `
        ($SjNoteTi -eq 0) "the titled section must not; got $SjNoteTi" `
        ($SjNoteUn -ne $SjNoteTi) 'the note must depend on whether a title is stored'
    $SjWhUn = Get-SectionWhatHappened $SjP1 $SjUn
    $SjWhTi = Get-SectionWhatHappened $SjP1 $SjTi
    Add-Pair 'REC1-body-keeps-the-whole-detail' `
        ($SjWhUn -ceq $SjLong) "the untitled body's What happened must equal the whole detail; got $($SjWhUn.Length) characters against $($SjLong.Length)" `
        ($SjWhTi -ceq 'Titled fixture detail. More text.') "the titled body's What happened must equal its own detail; got [$SjWhTi]" `
        ($SjWhUn -cne $SjWhTi) 'the two bodies must carry different details'
    $SjTiRec = Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjTi
    $SjUnRec = Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjUn
    Add-Pair 'REC1-title-is-stored' `
        (([string](Get-Prop2 $SjTiRec 'title')) -ceq $SjPlanted) "the record filed with -Title must store it as title; got [$(Get-Prop2 $SjTiRec 'title')]" `
        ($null -eq (Get-Prop2 $SjUnRec 'title')) "the record filed without one must store no title; got [$(Get-Prop2 $SjUnRec 'title')]" `
        (([string](Get-Prop2 $SjTiRec 'title')) -cne ([string](Get-Prop2 $SjUnRec 'title'))) 'the stored titles must differ'
    $SjCount0 = @(Get-ChildItem -LiteralPath $SjFx1.Store -Filter 'S*.json').Count
    $SjTooLong = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Kind', 'gap', '-Phase', 'W1.1', '-Detail', 'x', '-Evidence', 'y', '-Title', ('t' * 101), '-Path', $SjFx1.Proj)
    $SjCount1 = @(Get-ChildItem -LiteralPath $SjFx1.Store -Filter 'S*.json').Count
    $SjJustFits = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Kind', 'gap', '-Phase', 'W1.1', '-Detail', 'x', '-Evidence', 'y', '-Title', ('t' * 100), '-Path', $SjFx1.Proj)
    $SjCount2 = @(Get-ChildItem -LiteralPath $SjFx1.Store -Filter 'S*.json').Count
    Add-Pair 'REC1-title-over-100-refused' `
        (($SjTooLong.Code -eq 90) -and ($SjCount1 -eq $SjCount0)) "a 101-character -Title must exit 90 and file nothing; exit $($SjTooLong.Code), files $SjCount0 -> $SjCount1" `
        (($SjJustFits.Code -eq 0) -and ($SjCount2 -eq $SjCount1 + 1)) "a 100-character -Title must file one signal; exit $($SjJustFits.Code), files $SjCount1 -> $SjCount2" `
        ($SjTooLong.Code -ne $SjJustFits.Code) 'the two lengths must be answered differently'
    $SjAdN = 71
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/rec' -SjNum $SjAdN -SjTitle 'an issue filed elsewhere'
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/rec' -SjNum ($SjAdN + 1) -SjTitle 'another issue filed elsewhere'
    $SjAdTitle = "adopted short title $SjSfx"
    $SjAd = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('adopt-signal', '-Issue', "$SjAdN", '-Project', 'rec', '-Phase', 'W1.1', '-Kind', 'gap', '-Title', $SjAdTitle, '-Path', $SjFx1.Proj)
    $SjAdB = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('adopt-signal', '-Issue', "$($SjAdN + 1)", '-Project', 'rec', '-Phase', 'W1.1', '-Kind', 'gap', '-Path', $SjFx1.Proj)
    $SjAdLine = @(Get-RunLines $SjAd.Text | Where-Object { $_ -like 'TITLE: *' })
    $SjAdBLine = @(Get-RunLines $SjAdB.Text | Where-Object { $_ -like 'TITLE: *' })
    $SjAdLine0 = ''
    if ($SjAdLine.Count -gt 0) { $SjAdLine0 = $SjAdLine[0] }
    Add-Pair 'REC1-adopted-title' `
        (($SjAd.Code -eq 0) -and ($SjAdLine.Count -eq 1) -and ($SjAdLine0 -ceq "TITLE: [signal:gap] $SjAdTitle")) "adopt-signal -Title must print 'TITLE: [signal:gap] <title>' once; exit $($SjAd.Code), got [$($SjAdLine -join ' || ')]" `
        (($SjAdB.Code -eq 0) -and ($SjAdBLine.Count -eq 0)) "adopt-signal without -Title must print no TITLE line; exit $($SjAdB.Code), got $($SjAdBLine.Count)" `
        ($SjAdLine.Count -ne $SjAdBLine.Count) 'the TITLE line must depend on -Title'

    # --- REC2: the published title is stored, and relink compares with it --------------------
    $SjPushT = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply', '-Id', $SjTi)
    $SjIt = [string](Get-Prop2 (Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjTi) 'issueTitle')
    $SjUnRec2 = Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjUn
    Add-Pair 'REC2-issue-title-stored-at-push' `
        (($SjPushT.Code -eq 0) -and ($SjIt -ceq $SjTitTi)) "after a push the record's issueTitle must equal the previewed title; exit $($SjPushT.Code), stored [$SjIt]" `
        ($null -eq (Get-Prop2 $SjUnRec2 'issueTitle')) 'a record not pushed must hold no issueTitle' `
        ($SjIt -ne '') 'the pushed record must hold a value the unpushed one does not'
    # Records linked to example/old: the pushed one (its issueTitle kept), one with no issueTitle
    # whose issue carries the old builder's title, one whose issue's title is unrelated, and the
    # control - no issueTitle, its issue carrying the NEW builder's title, which the old-title
    # fallback must not accept.
    $SjRlA = $SjTi
    $SjRlNumA = 81
    Set-LinkedRecord -SjHome $SjFx1.Home -SjId $SjRlA -SjNum $SjRlNumA -SjLink ('https://github.com/example/old/issues/' + $SjRlNumA)
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjRlNumA -SjTitle $SjIt
    $SjRlB = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail $SjLong
    $SjRlNumB = 82
    Set-LinkedRecord -SjHome $SjFx1.Home -SjId $SjRlB -SjNum $SjRlNumB -SjLink ('https://github.com/example/old/issues/' + $SjRlNumB)
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjRlNumB -SjTitle $SjOld1
    $SjRlC = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Unrelated record detail. x'
    $SjRlNumC = 83
    Set-LinkedRecord -SjHome $SjFx1.Home -SjId $SjRlC -SjNum $SjRlNumC -SjLink ('https://github.com/example/old/issues/' + $SjRlNumC)
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjRlNumC -SjTitle 'a title nothing here built'
    $SjRlD = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail $SjLong
    $SjRlNumD = 84
    Set-LinkedRecord -SjHome $SjFx1.Home -SjId $SjRlD -SjNum $SjRlNumD -SjLink ('https://github.com/example/old/issues/' + $SjRlNumD)
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/new' -SjNum $SjRlNumD -SjTitle $SjTitUn
    $SjRl = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-From', 'example/old', '-Repo', 'example/new')
    $SjRowA = Get-RelinkRow -SjText $SjRl.Text -SjId $SjRlA
    $SjRowB = Get-RelinkRow -SjText $SjRl.Text -SjId $SjRlB
    $SjRowC = Get-RelinkRow -SjText $SjRl.Text -SjId $SjRlC
    $SjRowD = Get-RelinkRow -SjText $SjRl.Text -SjId $SjRlD
    Add-Pair 'REC2-relink-reads-the-stored-and-old-titles' `
        (($SjRowA -like '* MATCH*') -and ($SjRowB -like '* MATCH*') -and ($SjRowC -like '* MISMATCH*')) "the stored title and the old builder's title must each read MATCH, an unrelated one MISMATCH; rows [$SjRowA] [$SjRowB] [$SjRowC]" `
        ($SjRowD -like '* MISMATCH*') "a record with no issueTitle whose issue carries the NEW builder's title must read MISMATCH; row [$SjRowD]" `
        (($SjRowB -like '* MATCH*') -and ($SjRowD -like '* MISMATCH*')) 'the old-title fallback must be what matched, not any title'

    # --- REC3: the release beside the plugin version -----------------------------------------
    $SjFx3 = New-RecHome -SjRoot $SjRoot -SjName 'release'
    $SjPv = [string]((Get-Content -Raw -LiteralPath (Join-Path $SjRepoRoot 'plugins\keel-workflow\.claude-plugin\plugin.json') | ConvertFrom-Json).version)
    $SjRelA = '9.8.' + (Get-Random -Minimum 10 -Maximum 99)
    $SjRelB = '7.6.' + (Get-Random -Minimum 10 -Maximum 99)
    $SjManA   = '{"name":"keel","version":"' + $SjRelA + '","plugins":[{"name":"keel-workflow","version":"' + $SjPv + '"}]}'
    $SjManB   = '{"name":"keel","version":"' + $SjRelB + '","plugins":[{"name":"keel-workflow","version":"' + $SjPv + '"}]}'
    $SjManOff = '{"name":"keel","version":"' + $SjRelA + '","plugins":[{"name":"keel-workflow","version":"0.0.1"}]}'
    $SjLays = @(
        @('dir',  (New-ReleaseLayout -SjRoot (Join-Path $SjRoot 'lay-dir')  -SjShape 'dir'  -SjManifest $SjManA)),
        @('inst', (New-ReleaseLayout -SjRoot (Join-Path $SjRoot 'lay-inst') -SjShape 'inst' -SjManifest $SjManB)),
        @('off',  (New-ReleaseLayout -SjRoot (Join-Path $SjRoot 'lay-off')  -SjShape 'dir'  -SjManifest $SjManOff)),
        @('bad',  (New-ReleaseLayout -SjRoot (Join-Path $SjRoot 'lay-bad')  -SjShape 'dir'  -SjManifest '{ this is not json')),
        @('none', (New-ReleaseLayout -SjRoot (Join-Path $SjRoot 'lay-none') -SjShape 'inst' -SjManifest '')))
    $SjR3 = @{}
    foreach ($SjLay in $SjLays) {
        $SjR3Id = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail "Release fixture $($SjLay[0]). x" -SjWrapper $SjLay[1].Wrapper
        $SjR3[$SjLay[0]] = [pscustomobject]@{ Id = $SjR3Id; Release = [string](Get-Prop2 (Get-SignalRecord -SjHome $SjFx3.Home -SjId $SjR3Id) 'release') }
    }
    $SjPv3 = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Id', $SjR3['dir'].Id)
    $SjRows3 = @(Get-RunLines $SjPv3.Text | Where-Object { $_ -like '| keel*' })
    Add-Pair 'REC3-release-beside-a-directory-plugin' `
        (($SjR3['dir'].Release -ceq $SjRelA) -and ($SjRows3.Count -eq 2) -and ($SjRows3 -contains "| keel release | $SjRelA |") -and ($SjRows3 -contains "| keel-workflow plugin | $SjPv |")) "a manifest two levels above the plugin listing it at its version must be stored and shown in its own row; stored [$($SjR3['dir'].Release)], rows [$($SjRows3 -join ' || ')]" `
        ($SjR3['off'].Release -ceq 'unknown') "a manifest listing keel-workflow at another version must read unknown; stored [$($SjR3['off'].Release)]" `
        ($SjR3['dir'].Release -cne $SjR3['off'].Release) 'the plugin entry must decide'
    Add-Pair 'REC3-release-of-an-installed-copy' `
        ($SjR3['inst'].Release -ceq $SjRelB) "a cached plugin must read the marketplace's own manifest; stored [$($SjR3['inst'].Release)]" `
        ($SjR3['none'].Release -ceq 'unknown') "the same cached layout with no marketplace manifest must read unknown; stored [$($SjR3['none'].Release)]" `
        ($SjR3['inst'].Release -cne $SjR3['none'].Release) 'the marketplace manifest must be what was read'
    Add-Pair 'REC3-unreadable-manifest-is-unknown' `
        ($SjR3['bad'].Release -ceq 'unknown') "a manifest that does not parse must store unknown; stored [$($SjR3['bad'].Release)]" `
        ($SjR3['dir'].Release -ceq $SjRelA) 'the readable manifest in the same shape must store its version' `
        ($SjR3['bad'].Release -cne $SjR3['dir'].Release) 'parsing must decide'
    # A record written before releases were recorded: no 'release' key and an old plugin number.
    $SjOldId = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Old record fixture. x'
    $SjOldPath = Get-SignalPath -SjHome $SjFx3.Home -SjId $SjOldId
    $SjOldRec = Get-SignalRecord -SjHome $SjFx3.Home -SjId $SjOldId
    $SjOldRec.PSObject.Properties.Remove('release')
    $SjOldRec.keelVersion = '0.0.7'
    [System.IO.File]::WriteAllText($SjOldPath, ($SjOldRec | ConvertTo-Json -Depth 14), (New-Object System.Text.UTF8Encoding($false)))
    $SjPvOld = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Id', $SjOldId)
    $SjRowsOld = @(Get-RunLines $SjPvOld.Text | Where-Object { $_ -like '| keel*' })
    Add-Pair 'REC3-old-record-shows-plugin-and-not-recorded' `
        (($SjRowsOld.Count -eq 2) -and ($SjRowsOld -contains '| keel release | not recorded |') -and ($SjRowsOld -contains '| keel-workflow plugin | 0.0.7 |')) "a record with no release must show its stored number as the plugin's and the release as not recorded; rows [$($SjRowsOld -join ' || ')]" `
        (-not ($SjRows3 -contains '| keel release | not recorded |')) 'a record that stored a release must not show not recorded' `
        (($SjRowsOld -join '|') -cne ($SjRows3 -join '|')) 'the two previews must show different rows'
    $SjInitProj = Join-Path $SjRoot 'init-check'
    New-Item -ItemType Directory -Path $SjInitProj -Force | Out-Null
    $SjInit = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjWrapper $SjLays[0][1].Wrapper -SjArgs @('init-project', '-Title', 'init check', '-Path', $SjInitProj, '-Tracker', 'none')
    $SjKv = ''
    $SjKj = Join-Path $SjInitProj 'keel.json'
    if (Test-Path -LiteralPath $SjKj) { $SjKv = [string]((Get-Content -Raw -LiteralPath $SjKj | ConvertFrom-Json).keelVersion) }
    Add-Pair 'REC3-keel-json-keeps-the-plugin-version' `
        (($SjInit.Code -eq 0) -and ($SjKv -ceq $SjPv)) "init-project beside a planted release must still write the plugin's version to keel.json; exit $($SjInit.Code), keelVersion [$SjKv]" `
        ($SjKv -cne $SjRelA) 'keel.json must not hold the release' `
        ($SjPv -cne $SjRelA) 'the plugin version and the planted release differ'

    # --- REC4: no temp file is left by a push or a close -------------------------------------
    foreach ($SjForm in @('long', 'short')) {
        $SjFx4 = New-RecHome -SjRoot $SjRoot -SjName "temp-$SjForm"
        $SjTempLong = Join-Path $SjRoot "rec-scratch-temp-folder-$SjForm"
        New-Item -ItemType Directory -Path $SjTempLong -Force | Out-Null
        $SjTempUse = $SjTempLong
        $SjShortNote = ''
        if ($SjForm -eq 'short') {
            $SjTempUse = (New-Object -ComObject Scripting.FileSystemObject).GetFolder($SjTempLong).ShortPath
            $SjShortNote = " (TEMP given as $SjTempUse)"
        }
        $SjOk1 = New-RecSignal -SjFx $SjFx4 -SjGhDir $SjGhDir -SjDetail 'Push that the fake accepts. x'
        $SjBad1 = New-RecSignal -SjFx $SjFx4 -SjGhDir $SjGhDir -SjDetail 'Push that the fake refuses FAILME. x'
        $SjPush4 = Invoke-WrapperRec -SjHome $SjFx4.Home -SjGhDir $SjGhDir -SjTemp $SjTempUse -SjArgs @('signals-push', '-Apply')
        $SjLeft1 = @(Get-KeelTempFiles $SjTempLong)
        $SjClose4 = Invoke-WrapperRec -SjHome $SjFx4.Home -SjGhDir $SjGhDir -SjTemp $SjTempUse -SjArgs @('resolve-signal', '-Id', $SjOk1, '-As', 'REJECTED', '-Detail', 'fixture close', '-CloseIssue')
        $SjLeft2 = @(Get-KeelTempFiles $SjTempLong)
        $SjCtlDir = Join-Path $SjRoot "rec-listing-control-$SjForm"
        New-Item -ItemType Directory -Path $SjCtlDir -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $SjCtlDir 'keel-planted.json') -Value '{}' -Encoding ASCII
        $SjCtlList = @(Get-KeelTempFiles $SjCtlDir)
        $SjCaseOk = ($SjPush4.Code -eq 99) -and ($SjClose4.Code -eq 0) -and ($SjLeft1.Count -eq 0) -and ($SjLeft2.Count -eq 0) -and
                    ($null -ne (Get-Prop2 (Get-SignalRecord -SjHome $SjFx4.Home -SjId $SjOk1) 'issueCommentedAt')) -and
                    ($null -eq (Get-Prop2 (Get-SignalRecord -SjHome $SjFx4.Home -SjId $SjBad1) 'issue'))
        if ($SjForm -eq 'short' -and $SjTempUse -eq $SjTempLong) { $SjCaseOk = $false; $SjShortNote = ' - NO 8.3 ALIAS: the short form equals the long one, so this limb tested nothing' }
        $SjCtl0 = ''
        if ($SjCtlList.Count -gt 0) { $SjCtl0 = $SjCtlList[0] }
        Add-Pair "REC4-no-temp-file-$SjForm-path" `
            $SjCaseOk "a push of two signals, one refused, and a close must leave no keel-* file in TEMP$SjShortNote; push exit $($SjPush4.Code) (want 99), close exit $($SjClose4.Code), left after push [$($SjLeft1 -join ',')], after close [$($SjLeft2 -join ',')]" `
            (($SjCtlList.Count -eq 1) -and ($SjCtl0 -eq 'keel-planted.json')) "the same listing must name a keel-* file planted in a folder; got [$($SjCtlList -join ',')]" `
            ($SjCtlList.Count -ne $SjLeft2.Count) 'the listing must be able to see a file'
    }

    # --- REC5: attach a known issue to a record with none ------------------------------------
    $SjFx5 = New-RecHome -SjRoot $SjRoot -SjName 'attach'
    $SjAtA = New-RecSignal -SjFx $SjFx5 -SjGhDir $SjGhDir -SjDetail 'Attach fixture A. x'
    $SjPvA = Get-PubSections -SjText (Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Id', $SjAtA)).Text
    $SjTitA = Get-SectionTitle $SjPvA $SjAtA
    $SjNA = 61
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/rec' -SjNum $SjNA -SjTitle $SjTitA
    $SjShaA = Get-StoreSha $SjFx5.Store
    $SjAtPv = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-Id', $SjAtA, '-Issue', "$SjNA")
    $SjShaA2 = Get-StoreSha $SjFx5.Store
    $SjAtD = New-RecSignal -SjFx $SjFx5 -SjGhDir $SjGhDir -SjDetail 'Attach fixture D. x'
    $SjND = 64
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/rec' -SjNum $SjND -SjTitle 'an unrelated issue title'
    $SjAtDPv = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-Id', $SjAtD, '-Issue', "$SjND")
    Add-Pair 'REC5-attach-preview' `
        (($SjAtPv.Code -eq 0) -and ((Get-RelinkRow -SjText $SjAtPv.Text -SjId $SjAtA) -like '*attach*on example/rec  MATCH') -and ($SjShaA -eq $SjShaA2)) "a matching issue must preview MATCH and write nothing; exit $($SjAtPv.Code), row [$(Get-RelinkRow -SjText $SjAtPv.Text -SjId $SjAtA)]" `
        (($SjAtDPv.Code -eq 0) -and ((Get-RelinkRow -SjText $SjAtDPv.Text -SjId $SjAtD) -like '*attach*MISMATCH*')) "an unrelated title must preview MISMATCH; exit $($SjAtDPv.Code)" `
        ($SjAtPv.Text -notlike '*MISMATCH*') 'the comparison must read the titles'
    $SjAtAp = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-Id', $SjAtA, '-Issue', "$SjNA", '-Apply')
    $SjAtRec = Get-SignalRecord -SjHome $SjFx5.Home -SjId $SjAtA
    $SjAtOk = ($SjAtAp.Code -eq 0) -and ([string](Get-Prop2 $SjAtRec 'issue') -eq "$SjNA") -and ([string](Get-Prop2 $SjAtRec 'issueUrl') -ceq ('https://github.com/example/rec/issues/' + $SjNA))
    Add-Pair 'REC5-attach-apply' `
        $SjAtOk "-Apply must write the number and the link; exit $($SjAtAp.Code), issue [$(Get-Prop2 $SjAtRec 'issue')], url [$(Get-Prop2 $SjAtRec 'issueUrl')]" `
        ($null -eq (Get-Prop2 (Get-SignalRecord -SjHome $SjFx5.Home -SjId $SjAtD) 'issue')) 'the record only previewed must still hold no issue' `
        $SjAtOk 'apply and preview must differ'
    # The refusals, each against the same store, which must come out byte-identical.
    $SjAtB = New-RecSignal -SjFx $SjFx5 -SjGhDir $SjGhDir -SjDetail 'Attach fixture B. x'
    $SjAtC = New-RecSignal -SjFx $SjFx5 -SjGhDir $SjGhDir -SjDetail 'Attach fixture C. x'
    $SjRes = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjAtC, '-As', 'REJECTED', '-Detail', 'fixture')
    if ($SjRes.Code -ne 0) { throw "fixture resolve failed (exit $($SjRes.Code)): $($SjRes.Text)" }
    $SjNOther = 62
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/rec' -SjNum $SjNOther -SjTitle 'unused'
    $SjRefusals = @(
        @('already-linked', @('signals-relink', '-Id', $SjAtA, '-Issue', "$SjNOther", '-Apply'), 'already holds issue'),
        @('number-held', @('signals-relink', '-Id', $SjAtB, '-Issue', "$SjNA", '-Apply'), 'is already held here as signal'),
        @('not-open', @('signals-relink', '-Id', $SjAtC, '-Issue', "$SjNOther", '-Apply'), 'not OPEN'),
        @('mismatch-unacknowledged', @('signals-relink', '-Id', $SjAtD, '-Issue', "$SjND", '-Apply'), 'does not match'))
    foreach ($SjRf in $SjRefusals) {
        $SjB4 = Get-StoreSha $SjFx5.Store
        $SjRr = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs $SjRf[1]
        $SjAf = Get-StoreSha $SjFx5.Store
        Add-Pair "REC5-refuses-$($SjRf[0])" `
            (($SjRr.Code -ne 0) -and ($SjRr.Text -like "*$($SjRf[2])*") -and ($SjB4 -eq $SjAf)) "must exit nonzero naming '$($SjRf[2])' and leave the store byte-identical; exit $($SjRr.Code), unchanged $($SjB4 -eq $SjAf)" `
            ($SjAtAp.Code -eq 0) 'the same verb attached a matching record on this store' `
            ($SjRr.Code -ne $SjAtAp.Code) 'the refusal must be selective'
    }
    $SjAck = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-Id', $SjAtD, '-Issue', "$SjND", '-Apply', '-Detail', 'fixture: the operator read both titles')
    $SjDRec = Get-SignalRecord -SjHome $SjFx5.Home -SjId $SjAtD
    $SjDReason = [string](Get-Prop2 (Get-Prop2 $SjDRec 'attachReason') 'reason')
    Add-Pair 'REC5-mismatch-with-a-reason-attaches' `
        (($SjAck.Code -eq 0) -and ([string](Get-Prop2 $SjDRec 'issue') -eq "$SjND") -and ($SjDReason -ceq 'fixture: the operator read both titles')) "with -Detail the mismatch must attach and record the reason; exit $($SjAck.Code), reason [$SjDReason]" `
        ($null -eq (Get-Prop2 (Get-SignalRecord -SjHome $SjFx5.Home -SjId $SjAtB) 'issue')) 'a record refused above still holds no issue' `
        ($SjAck.Code -eq 0) 'the reason must decide'
    $SjAtE = New-RecSignal -SjFx $SjFx5 -SjGhDir $SjGhDir -SjDetail $SjLong
    $SjNE = 65
    Set-FixtureIssue -SjFix $SjFix -SjRepoSlug 'example/rec' -SjNum $SjNE -SjTitle (Get-OldTitle 'gap' $SjLong)
    $SjAtEPv = Invoke-WrapperRec -SjHome $SjFx5.Home -SjGhDir $SjGhDir -SjArgs @('signals-relink', '-Id', $SjAtE, '-Issue', "$SjNE")
    $SjRowE = Get-RelinkRow -SjText $SjAtEPv.Text -SjId $SjAtE
    Add-Pair 'REC5-attach-accepts-the-old-title' `
        ($SjRowE -like '*attach*  MATCH') "an unlinked record whose issue carries the old builder's title must preview MATCH; got [$SjRowE]" `
        ((Get-RelinkRow -SjText $SjAtDPv.Text -SjId $SjAtD) -like '*MISMATCH*') 'an unrelated title previewed MISMATCH above' `
        ($SjRowE -notlike '*MISMATCH*') 'the old title must be what matched'

    # --- REC6: a sighting of an open signal --------------------------------------------------
    $SjFx6 = New-RecHome -SjRoot $SjRoot -SjName 'sight'
    $SjO = New-RecSignal -SjFx $SjFx6 -SjGhDir $SjGhDir -SjDetail 'Open signal for sightings. x'
    $SjQuiet = New-RecSignal -SjFx $SjFx6 -SjGhDir $SjGhDir -SjDetail 'Open signal with no sighting. x'
    $SjN0 = @(Get-ChildItem -LiteralPath $SjFx6.Store -Filter 'S*.json').Count
    $SjSeenDetail = "seen again in a fixture $SjSfx"
    $SjSg = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjO, '-Phase', 'W1.1', '-Detail', $SjSeenDetail, '-Evidence', 'fixture evidence line', '-Path', $SjFx6.Proj)
    $SjN1 = @(Get-ChildItem -LiteralPath $SjFx6.Store -Filter 'S*.json').Count
    $SjSgList = @(Get-Prop2 (Get-SignalRecord -SjHome $SjFx6.Home -SjId $SjO) 'sightings')
    $SjSg0 = $null
    if ($SjSgList.Count -gt 0) { $SjSg0 = $SjSgList[0] }
    $SjSgOk = ($SjSg.Code -eq 0) -and ($SjN1 -eq $SjN0) -and ($SjSgList.Count -eq 1) -and ($null -ne $SjSg0) -and
              ([string](Get-Prop2 $SjSg0 'phase') -ceq 'W1.1') -and ([string](Get-Prop2 $SjSg0 'detail') -ceq $SjSeenDetail) -and
              ([string](Get-Prop2 $SjSg0 'evidence') -ceq 'fixture evidence line') -and ([string](Get-Prop2 $SjSg0 'project') -ne '') -and
              ([string](Get-Prop2 $SjSg0 'at') -match '^\d{4}-\d{2}-\d{2}T')
    $SjNew = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Kind', 'gap', '-Phase', 'W1.1', '-Detail', 'a new signal', '-Evidence', 'e', '-Path', $SjFx6.Proj)
    $SjN2 = @(Get-ChildItem -LiteralPath $SjFx6.Store -Filter 'S*.json').Count
    Add-Pair 'REC6-sighting-appended-not-filed' `
        $SjSgOk "signal -Id must append one sighting with phase, detail, evidence, project and time, and file nothing; exit $($SjSg.Code), files $SjN0 -> $SjN1, sightings $($SjSgList.Count)" `
        (($SjNew.Code -eq 0) -and ($SjN2 -eq $SjN1 + 1)) "the same verb without -Id must file one new signal; exit $($SjNew.Code), files $SjN1 -> $SjN2" `
        ($SjN1 -ne $SjN2) '-Id must decide between a sighting and a new signal'
    $SjResolved = New-RecSignal -SjFx $SjFx6 -SjGhDir $SjGhDir -SjDetail 'Signal to resolve. x'
    $SjRv = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjResolved, '-As', 'REJECTED', '-Detail', 'fixture')
    if ($SjRv.Code -ne 0) { throw "fixture resolve failed (exit $($SjRv.Code))" }
    $SjNoSuch = 'S' + ('9' * 4)
    $SjSgRefusals = @(
        @('no-phase', 97, @('signal', '-Id', $SjO, '-Detail', 'd', '-Evidence', 'e', '-Path', $SjFx6.Proj)),
        @('no-evidence', 97, @('signal', '-Id', $SjO, '-Phase', 'W1.1', '-Detail', 'd', '-Path', $SjFx6.Proj)),
        @('no-detail', 90, @('signal', '-Id', $SjO, '-Phase', 'W1.1', '-Evidence', 'e', '-Path', $SjFx6.Proj)),
        @('with-title', 90, @('signal', '-Id', $SjO, '-Phase', 'W1.1', '-Detail', 'd', '-Evidence', 'e', '-Title', 't', '-Path', $SjFx6.Proj)),
        @('unknown-id', 94, @('signal', '-Id', $SjNoSuch, '-Phase', 'W1.1', '-Detail', 'd', '-Evidence', 'e', '-Path', $SjFx6.Proj)),
        @('not-open', 90, @('signal', '-Id', $SjResolved, '-Phase', 'W1.1', '-Detail', 'd', '-Evidence', 'e', '-Path', $SjFx6.Proj)))
    foreach ($SjRf in $SjSgRefusals) {
        $SjB4 = Get-StoreSha $SjFx6.Store
        $SjRr = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs $SjRf[2]
        $SjAf = Get-StoreSha $SjFx6.Store
        Add-Pair "REC6-refuses-$($SjRf[0])" `
            (($SjRr.Code -eq $SjRf[1]) -and ($SjB4 -eq $SjAf)) "must exit $($SjRf[1]) and leave the store byte-identical; exit $($SjRr.Code), unchanged $($SjB4 -eq $SjAf)" `
            ($SjSg.Code -eq 0) 'the same verb recorded a sighting on this store' `
            ($SjRr.Code -ne $SjSg.Code) 'the refusal must be selective'
    }
    # Quarantine: from a quarantined project a sighting's evidence is a reference, on one line.
    $SjFxQ = New-RecHome -SjRoot $SjRoot -SjName 'sight-q' -SjQuarantined
    $SjOQ = New-RecSignal -SjFx $SjFxQ -SjGhDir $SjGhDir -SjDetail 'Open signal in a quarantined project. x'
    $SjB4 = Get-StoreSha $SjFxQ.Store
    $SjQm = Invoke-WrapperRec -SjHome $SjFxQ.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjOQ, '-Phase', 'W1.1', '-Detail', 'd', '-Evidence', "line one`nline two", '-Path', $SjFxQ.Proj)
    $SjAf = Get-StoreSha $SjFxQ.Store
    $SjQs = Invoke-WrapperRec -SjHome $SjFxQ.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjOQ, '-Phase', 'W1.1', '-Detail', 'd', '-Evidence', 'see a local path, one line', '-Path', $SjFxQ.Proj)
    Add-Pair 'REC6-quarantine-evidence-is-a-reference' `
        (($SjQm.Code -eq 97) -and ($SjB4 -eq $SjAf)) "multi-line evidence from a quarantined project must exit 97 writing nothing; exit $($SjQm.Code), unchanged $($SjB4 -eq $SjAf)" `
        ($SjQs.Code -eq 0) "one-line evidence from the same project must record the sighting; exit $($SjQs.Code)" `
        ($SjQm.Code -ne $SjQs.Code) 'the evidence shape must decide'
    $SjLs = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('signals')
    $SjLsId = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('signals', '-Id', $SjO)
    $SjWantSeen = "      SEEN $(Get-SjLocal (Get-Prop2 $SjSg0 'at')) $(Get-Prop2 $SjSg0 'project') W1.1: $SjSeenDetail"
    $SjSeenAll = @(Get-RunLines $SjLs.Text | Where-Object { $_ -ceq $SjWantSeen }).Count
    $SjSeenId = @(Get-RunLines $SjLsId.Text | Where-Object { $_ -ceq $SjWantSeen }).Count
    $SjQuietLs = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('signals', '-Id', $SjQuiet)
    $SjSeenQuiet = @(Get-RunLines $SjQuietLs.Text | Where-Object { $_ -cmatch '^      SEEN ' }).Count
    Add-Pair 'REC6-signals-lists-the-sighting' `
        (($SjSeenAll -eq 1) -and ($SjSeenId -eq 1)) "signals and signals -Id must each print the SEEN line with date, project, phase and detail once; got $SjSeenAll and $SjSeenId" `
        (($SjQuietLs.Code -eq 0) -and ($SjSeenQuiet -eq 0)) "a signal with no sighting must print no SEEN line; got $SjSeenQuiet" `
        ($SjSeenId -ne $SjSeenQuiet) 'the SEEN line must come from the record'

    # --- ZONE: a published report's times are in UTC with a Z -------------------------------
    # The issue body's | Filed | line and a sighting comment's | Seen | line carry UTC with a Z,
    # whatever form the record keeps: a created stamp with the local offset (as this keel writes
    # one), a bare one (as an older keel wrote it), and a sighting's at. No line of either body
    # names an offset, of any sign.
    $SjFxZ = New-RecHome -SjRoot $SjRoot -SjName 'zone'
    $SjZa = New-RecSignal -SjFx $SjFxZ -SjGhDir $SjGhDir -SjDetail 'Zone signal with an offset stamp. x'
    $SjZb = New-RecSignal -SjFx $SjFxZ -SjGhDir $SjGhDir -SjDetail 'Zone signal with a bare stamp. x'
    $SjZc = New-RecSignal -SjFx $SjFxZ -SjGhDir $SjGhDir -SjDetail 'Zone signal for a sighting. x'
    $SjZbPath = Get-SignalPath -SjHome $SjFxZ.Home -SjId $SjZb
    $SjZbRec = Get-SignalRecord -SjHome $SjFxZ.Home -SjId $SjZb
    $SjZbRec.created = '2026-11-03T08:09:10'
    [System.IO.File]::WriteAllText($SjZbPath, ($SjZbRec | ConvertTo-Json -Depth 32), (New-Object System.Text.UTF8Encoding($false)))
    $SjZcPush = Invoke-WrapperRec -SjHome $SjFxZ.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply', '-Id', $SjZc)
    if ($SjZcPush.Code -ne 0) { throw "fixture zone push failed (exit $($SjZcPush.Code)): $($SjZcPush.Text)" }
    $SjZcSg = Invoke-WrapperRec -SjHome $SjFxZ.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjZc, '-Phase', 'W1.1', '-Detail', 'the zone fixture sighting', '-Evidence', 'fixture', '-Path', $SjFxZ.Proj)
    if ($SjZcSg.Code -ne 0) { throw "fixture zone sighting failed (exit $($SjZcSg.Code)): $($SjZcSg.Text)" }
    $SjZaAt = [string](Get-Prop2 (Get-SignalRecord -SjHome $SjFxZ.Home -SjId $SjZa) 'created')
    $SjZcAt = [string](Get-Prop2 @(Get-Prop2 (Get-SignalRecord -SjHome $SjFxZ.Home -SjId $SjZc) 'sightings')[0] 'at')
    $SjZPv = Invoke-WrapperRec -SjHome $SjFxZ.Home -SjGhDir $SjGhDir -SjArgs @('signals-push')
    $SjZParsed = Get-PubSections -SjText $SjZPv.Text
    $SjZUtc = '[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z'
    $SjZWhy = New-Object System.Collections.Generic.List[string]
    $SjZOk = $true
    foreach ($SjZRow in @(@($SjZa, '| Filed |', $SjZaAt), @($SjZb, '| Filed |', '2026-11-03T08:09:10'), @($SjZc, '| Seen |', $SjZcAt))) {
        $SjZBody = @()
        if ($SjZParsed.Sections.ContainsKey($SjZRow[0])) { $SjZBody = @($SjZParsed.Sections[$SjZRow[0]].Body) }
        $SjZLine = [string](@($SjZBody | Where-Object { $_.StartsWith($SjZRow[1]) }) | Select-Object -First 1)
        $SjZWant = $SjZRow[1] + ' ' + [DateTimeOffset]::Parse($SjZRow[2], [Globalization.CultureInfo]::InvariantCulture).UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) + 'Z |'
        $SjZOff = @($SjZBody | Where-Object { $_ -match '[+-][0-9]{2}:[0-9]{2}' }).Count
        $SjZWhy.Add("$($SjZRow[0]) stored '$($SjZRow[2])': line '$SjZLine', wanted '$SjZWant', lines naming an offset $SjZOff of $($SjZBody.Count)")
        if (($SjZBody.Count -eq 0) -or ($SjZLine -cne $SjZWant) -or ($SjZLine -notmatch $SjZUtc) -or ($SjZOff -ne 0)) { $SjZOk = $false }
    }
    Add-Pair 'ZONE-published-times-in-utc' `
        (($SjZPv.Code -eq 0) -and $SjZOk) "each | Filed | and | Seen | line must hold the stored instant in UTC with a Z, and no body line an offset; exit $($SjZPv.Code); $($SjZWhy -join '; ')" `
        (($SjZaAt -match '[+-][0-9]{2}:[0-9]{2}$') -and ($SjZcAt -match '[+-][0-9]{2}:[0-9]{2}$')) "the records keep the local offset this keel writes: created '$SjZaAt', sighting '$SjZcAt'" `
        ($SjZaAt -notmatch 'Z$') 'what the body prints must differ from what the record stores'

    # --- REC7: signals-push posts a sighting as a comment ------------------------------------
    $SjFx7 = New-RecHome -SjRoot $SjRoot -SjName 'post'
    $SjP = New-RecSignal -SjFx $SjFx7 -SjGhDir $SjGhDir -SjDetail 'Pushed signal for comments. x'
    $SjPp = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply', '-Id', $SjP)
    if ($SjPp.Code -ne 0) { throw "fixture push failed (exit $($SjPp.Code)): $($SjPp.Text)" }
    $SjPNum = [string](Get-Prop2 (Get-SignalRecord -SjHome $SjFx7.Home -SjId $SjP) 'issue')
    $SjCtlLog0 = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjCtlNone = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply')
    $SjCtlPosts = @(Get-NewLines -SjLog $SjLog -SjSince $SjCtlLog0 | Where-Object { $_ -like 'api *' }).Count
    $SjSgP = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjP, '-Phase', 'W1.1', '-Detail', 'the comment fixture sighting', '-Evidence', 'fixture', '-Path', $SjFx7.Proj)
    # A sighting refused here is not thrown: the rows below then fail and name what they saw.
    $SjPv7 = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push')
    $SjCommentHead = @(Get-RunLines $SjPv7.Text | Where-Object { $_ -like "COMMENT 1 -> example/rec #$SjPNum (sighting recorded *" }).Count
    $SjLog7 = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjAp7 = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply')
    $SjNew7 = @(Get-NewLines -SjLog $SjLog -SjSince $SjLog7 | Where-Object { $_ -like 'api *' })
    $SjWantPost = "api --method POST repos/example/rec/issues/$SjPNum/comments --input - --jq .html_url"
    $SjSight7 = @(Get-Prop2 (Get-SignalRecord -SjHome $SjFx7.Home -SjId $SjP) 'sightings')
    $SjPosted = ($SjSight7.Count -eq 1) -and ($null -ne (Get-Prop2 $SjSight7[0] 'commentedAt'))
    $SjNew70 = ''
    if ($SjNew7.Count -gt 0) { $SjNew70 = $SjNew7[0] }
    $SjBodies7 = @(Get-PubBodies -SjBodies $SjBodies)
    $SjLastBody = ''
    if ($SjBodies7.Count -gt 0) { $SjLastBody = [string](Get-Prop2 $SjBodies7[$SjBodies7.Count - 1] 'body') }
    Add-Pair 'REC7-sighting-posted-once' `
        (($SjCommentHead -eq 1) -and ($SjAp7.Code -eq 0) -and ($SjNew7.Count -eq 1) -and ($SjNew70 -ceq $SjWantPost) -and $SjPosted -and ($SjLastBody -like '*the comment fixture sighting*')) "the preview must show one COMMENT section and -Apply must POST it once, carrying the sighting, and record it; preview comments $SjCommentHead, exit $($SjAp7.Code), posts [$($SjNew7 -join ' || ')], recorded $SjPosted" `
        (($SjCtlNone.Code -eq 0) -and ($SjCtlPosts -eq 0)) "with no sighting waiting the same -Apply must POST nothing; exit $($SjCtlNone.Code), posts $SjCtlPosts" `
        ($SjNew7.Count -ne $SjCtlPosts) 'the sighting must be what was posted'
    $SjLog7b = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjAgain = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply')
    $SjAgainPosts = @(Get-NewLines -SjLog $SjLog -SjSince $SjLog7b | Where-Object { $_ -like 'api *' }).Count
    Add-Pair 'REC7-posted-sighting-is-not-posted-again' `
        (($SjAgain.Code -eq 0) -and ($SjAgainPosts -eq 0)) "a second -Apply must POST nothing; exit $($SjAgain.Code), posts $SjAgainPosts" `
        ($SjNew7.Count -eq 1) 'the first -Apply posted one' `
        ($SjAgainPosts -ne $SjNew7.Count) 'the record of the post must decide'
    # A private-names entry in a sighting's detail: held, then cleared for that one signal.
    $SjTerm = 'zqx' + $SjSfx + 'term'
    Set-PubList -SjHome $SjFx7.Home -SjLines @('# fixture list', $SjTerm)
    $SjP2 = New-RecSignal -SjFx $SjFx7 -SjGhDir $SjGhDir -SjDetail 'Second pushed signal. x'
    $SjPp2 = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply', '-Id', $SjP2)
    if ($SjPp2.Code -ne 0) { throw "fixture push failed (exit $($SjPp2.Code))" }
    $SjSgH = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjP2, '-Phase', 'W1.1', '-Detail', "held sighting mentions $SjTerm here", '-Evidence', 'fixture', '-Path', $SjFx7.Proj)
    # A sighting refused here is not thrown: the rows below then fail and name what they saw.
    $SjPvH = Get-PubSections -SjText (Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push')).Text
    $SjFindH = @(Get-PubFindingsOf $SjPvH $SjP2 | Where-Object { $_.ListLine -eq 2 -and $_.Places -like '*comment 1 line*' })
    $SjLogH = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjHold = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply')
    $SjHoldPosts = @(Get-NewLines -SjLog $SjLog -SjSince $SjLogH | Where-Object { $_ -like 'api *' }).Count
    $SjClr = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply', '-Id', $SjP2, '-Clearance', 'fixture: the operator cleared it')
    $SjClrPosts = @(Get-NewLines -SjLog $SjLog -SjSince $SjLogH | Where-Object { $_ -like 'api *' }).Count
    $SjSightH = @(Get-Prop2 (Get-SignalRecord -SjHome $SjFx7.Home -SjId $SjP2) 'sightings')
    $SjClrReason = ''
    if ($SjSightH.Count -gt 0) { $SjClrReason = [string](Get-Prop2 (Get-Prop2 $SjSightH[0] 'clearance') 'reason') }
    Set-PubList -SjHome $SjFx7.Home -SjLines $null
    Add-Pair 'REC7-sighting-findings-hold-until-cleared' `
        (($SjFindH.Count -eq 1) -and ($SjHold.Code -eq 95) -and ($SjHoldPosts -eq 0)) "the preview must name the list entry in the comment, and -Apply must exit 95 posting nothing; findings $($SjFindH.Count), exit $($SjHold.Code), posts $SjHoldPosts" `
        (($SjClr.Code -eq 0) -and ($SjClrPosts -eq 1) -and ($SjClrReason -ceq 'fixture: the operator cleared it')) "-Apply -Id with -Clearance must post it once and record the reason; exit $($SjClr.Code), posts $SjClrPosts, reason [$SjClrReason]" `
        ($SjHold.Code -ne $SjClr.Code) 'the clearance must decide'
    # An unpushed signal with a sighting: the issue first, then the comment, in one run.
    $SjU = New-RecSignal -SjFx $SjFx7 -SjGhDir $SjGhDir -SjDetail 'Unpushed signal with a sighting. x'
    $SjSgU = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signal', '-Id', $SjU, '-Phase', 'W1.1', '-Detail', 'sighting before the push', '-Evidence', 'fixture', '-Path', $SjFx7.Proj)
    # A sighting refused here is not thrown: the rows below then fail and name what they saw.
    $SjLogU = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjApU = Invoke-WrapperRec -SjHome $SjFx7.Home -SjGhDir $SjGhDir -SjArgs @('signals-push', '-Apply', '-Id', $SjU)
    $SjNewU = @(Get-NewLines -SjLog $SjLog -SjSince $SjLogU | Where-Object { $_ -like 'api *' })
    $SjOrderOk = ($SjNewU.Count -eq 2) -and ($SjNewU[0] -ceq 'api --method POST repos/example/rec/issues --input - --jq .number,.html_url') -and
                 ($SjNewU[1] -ceq 'api --method POST repos/example/rec/issues/101/comments --input - --jq .html_url')
    Add-Pair 'REC7-unpushed-signal-created-then-commented' `
        (($SjApU.Code -eq 0) -and $SjOrderOk) "-Apply must POST the issue, then the comment on the number it returned; exit $($SjApU.Code), posts [$($SjNewU -join ' || ')]" `
        (($SjNew7.Count -eq 1) -and ($SjNew70 -like '*/comments *')) 'an already-pushed signal posted only its comment above' `
        ($SjNewU.Count -ne $SjNew7.Count) 'whether the signal has an issue must decide'
}

# ---------------------------------------------------------------------------
# GROUP REFILE - resolve-signal -As REFILED -Into <open signal>
#
# A signal re-filed in new words is ended as REFILED, naming the open signal that carries it on.
# Its own scratch homes, destination example/rec, and group RECORD's fake gh with a log and a
# bodies file of its own, so a row reads the exact closing comment sent. Every refusal row compares
# the SHA-256 of the whole store before and after, because a refusal asserted by its exit code alone
# passes a verb that wrote and then failed; and each refusal's text must name what refused it, so a
# copy of the wrapper that refuses the verdict itself at 90 cannot pass a row meant for -Into. Every
# id is parsed from the wrapper's output, every issue number is held in a variable, and the missing
# signal is the allowlisted fixture id S9999, because validator section 18 refuses record ids and
# issue-number phrases in product files. RF6 and RF7 test the exit code of a refused comment and a
# refused close, on any verdict; RF8 to RF10 the judgement a re-file carries.
# ---------------------------------------------------------------------------

# A signal's judgements as an array, empty when the record has none. Not @(Get-Prop2 ...): that
# wraps the $null a record without the key gives into a one-element array, which counts 1.
function Get-JudgementTrail {
    param([string]$SjHome, [string]$SjId)
    $SjJt = Get-Prop2 (Get-SignalRecord -SjHome $SjHome -SjId $SjId) 'judgements'
    if ($null -eq $SjJt) { return @() }
    return @($SjJt)
}

# A child run with the whole store's SHA-256 taken before and after it.
function Invoke-RefileRun {
    param($SjFx, [string]$SjGhDir, [string[]]$SjArgs)
    $SjBefore = Get-StoreSha -SjStore $SjFx.Store
    $SjR = Invoke-WrapperRec -SjHome $SjFx.Home -SjGhDir $SjGhDir -SjArgs $SjArgs
    $SjAfter = Get-StoreSha -SjStore $SjFx.Store
    return [pscustomobject]@{ Code = $SjR.Code; Text = $SjR.Text; Same = ($SjBefore -ceq $SjAfter) }
}

# Everything the fake gh has written to its bodies file so far, '' when it has written nothing.
function Get-RefileBodies {
    param([string]$SjBodies)
    if (-not (Test-Path -LiteralPath $SjBodies)) { return '' }
    $SjT = Get-Content -Raw -LiteralPath $SjBodies
    if ($null -eq $SjT) { return '' }
    return [string]$SjT
}

# What the bodies file gained after it was SjLen characters long.
function Get-RefileBodiesSince {
    param([string]$SjBodies, [int]$SjLen)
    $SjT = Get-RefileBodies -SjBodies $SjBodies
    if ($SjT.Length -le $SjLen) { return '' }
    return $SjT.Substring($SjLen)
}

function Invoke-RefileCases {
    param([string]$SjTempRoot)

    $SjRoot   = Join-Path $SjTempRoot 'refile'
    $SjGhDir  = Join-Path $SjRoot 'gh'
    $SjLog    = Join-Path $SjRoot 'gh.log'
    $SjFix    = Join-Path $SjRoot 'fixtures'
    $SjBodies = Join-Path $SjRoot 'bodies.txt'
    New-Item -ItemType Directory -Path $SjRoot -Force | Out-Null
    New-RecordGh -SjDir $SjGhDir -SjLog $SjLog -SjFix $SjFix -SjBodies $SjBodies

    # --- RF1: a REFILED resolution ends the record and names the signal it went to ----------
    $SjFx1 = New-RecHome -SjRoot $SjRoot -SjName 'refiled'
    $SjA = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture A, the old wording. x'
    $SjB = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture B, the new wording. x'
    $SjC = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture C, rejected. x'
    $SjR1 = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA, '-As', 'REFILED', '-Into', $SjB, '-Detail', 'x')
    $SjC1 = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjC, '-As', 'REJECTED', '-Detail', 'x')
    $SjRecA = Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjA
    $SjRecB = Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjB
    $SjRecC = Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjC
    $SjIntoA = [string](Get-Prop2 $SjRecA 'refiledInto')
    $SjIntoC = Get-Prop2 $SjRecC 'refiledInto'
    $SjCase1 = ($SjR1.Code -eq 0) -and ([string]$SjRecA.state -ceq 'REFILED') -and ([string](Get-Prop2 $SjRecA 'resolvedAs') -ceq 'REFILED') -and
               ([string](Get-Prop2 $SjRecA 'resolution') -ceq 'x') -and (-not [string]::IsNullOrWhiteSpace([string](Get-Prop2 $SjRecA 'resolvedAt'))) -and
               ($SjIntoA -ceq $SjB) -and ([string]$SjRecB.state -ceq 'OPEN')
    Add-Pair 'RF1-refiled-ends-and-names-the-new-signal' `
        $SjCase1 "REFILED -Into must exit 0 and store state and resolvedAs REFILED, resolution x, resolvedAt, refiledInto the new signal, the new signal still OPEN; exit $($SjR1.Code), state $($SjRecA.state), resolvedAs $(Get-Prop2 $SjRecA 'resolvedAs'), refiledInto [$SjIntoA], new signal $($SjRecB.state): $($SjR1.Text)" `
        (($SjC1.Code -eq 0) -and ([string]$SjRecC.state -ceq 'REJECTED') -and ($null -eq $SjIntoC)) "a REJECTED resolution must store no refiledInto; exit $($SjC1.Code), state $($SjRecC.state), refiledInto [$SjIntoC]" `
        ($SjIntoA -cne [string]$SjIntoC) 'the verdict must decide whether refiledInto is stored'

    # A lowercase -Into names the same record, since the store's file names ignore case; it must be
    # stored as the id is written everywhere else, in upper case.
    $SjA7 = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture A7, a lowercase -Into. x'
    $SjB7 = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture B7, named in lowercase. x'
    $SjLowB7 = $SjB7.ToLowerInvariant()
    $SjR7 = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA7, '-As', 'REFILED', '-Into', $SjLowB7, '-Detail', 'x')
    $SjInto7 = [string](Get-Prop2 (Get-SignalRecord -SjHome $SjFx1.Home -SjId $SjA7) 'refiledInto')
    Add-Pair 'RF1-lowercase-into-is-stored-upper-case' `
        (($SjR7.Code -eq 0) -and ($SjInto7 -ceq $SjB7)) "-Into given in lowercase must be stored as the upper-case id; exit $($SjR7.Code), refiledInto [$SjInto7], expected [$SjB7]" `
        ($SjLowB7 -cne $SjB7) "the id given must differ in case from the stored form, or the row tests nothing; given [$SjLowB7]" `
        ($SjInto7 -cne $SjLowB7) 'the stored value must not be the lowercase text given'

    # --- RF2: every refusal writes nothing ----------------------------------------------------
    # One OPEN victim takes every refusal, since none of them may write. Each control is the same
    # call without the one thing varied and must succeed: RF1's call where -Into is what varies,
    # and a call on a signal of its own where the verdict is.
    $SjV = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture victim, never resolved. x'
    $SjP = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture P, promoted. x'
    $SjU = New-RecSignal -SjFx $SjFx1 -SjGhDir $SjGhDir -SjDetail 'Refile fixture U, unreproducible. x'

    $SjNoInto = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'REFILED', '-Detail', 'x')
    Add-Pair 'RF2-refiled-without-into-refuses-95' `
        (($SjNoInto.Code -eq 95) -and $SjNoInto.Same -and ($SjNoInto.Text -like '*-Into*')) "REFILED with no -Into must exit 95 naming -Into and leave the store byte-identical; exit $($SjNoInto.Code), store unchanged $($SjNoInto.Same): $($SjNoInto.Text)" `
        ($SjR1.Code -eq 0) "the same call with -Into (RF1) must succeed; exit $($SjR1.Code)" `
        ($SjNoInto.Code -ne $SjR1.Code) '-Into must decide'

    $SjIntoProm = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'PROMOTED', '-Addresses', 'defect', '-Into', $SjB, '-Detail', 'x')
    $SjCtlProm  = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjP, '-As', 'PROMOTED', '-Addresses', 'defect', '-Detail', 'x')
    Add-Pair 'RF2-into-with-promoted-refuses-90' `
        (($SjIntoProm.Code -eq 90) -and $SjIntoProm.Same -and ($SjIntoProm.Text -like '*-Into*')) "-Into with PROMOTED must exit 90 naming -Into and write nothing; exit $($SjIntoProm.Code), store unchanged $($SjIntoProm.Same): $($SjIntoProm.Text)" `
        ($SjCtlProm.Code -eq 0) "PROMOTED without -Into must succeed; exit $($SjCtlProm.Code): $($SjCtlProm.Text)" `
        ($SjIntoProm.Code -ne $SjCtlProm.Code) '-Into must decide'

    $SjIntoRej = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'REJECTED', '-Into', $SjB, '-Detail', 'x')
    Add-Pair 'RF2-into-with-rejected-refuses-90' `
        (($SjIntoRej.Code -eq 90) -and $SjIntoRej.Same -and ($SjIntoRej.Text -like '*-Into*')) "-Into with REJECTED must exit 90 naming -Into and write nothing; exit $($SjIntoRej.Code), store unchanged $($SjIntoRej.Same): $($SjIntoRej.Text)" `
        ($SjC1.Code -eq 0) "REJECTED without -Into (RF1's control) must succeed; exit $($SjC1.Code)" `
        ($SjIntoRej.Code -ne $SjC1.Code) '-Into must decide'

    $SjIntoUnr = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'UNREPRODUCIBLE', '-Into', $SjB, '-Detail', 'x')
    $SjCtlUnr  = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjU, '-As', 'UNREPRODUCIBLE', '-Detail', 'x')
    Add-Pair 'RF2-into-with-unreproducible-refuses-90' `
        (($SjIntoUnr.Code -eq 90) -and $SjIntoUnr.Same -and ($SjIntoUnr.Text -like '*-Into*')) "-Into with UNREPRODUCIBLE must exit 90 naming -Into and write nothing; exit $($SjIntoUnr.Code), store unchanged $($SjIntoUnr.Same): $($SjIntoUnr.Text)" `
        ($SjCtlUnr.Code -eq 0) "UNREPRODUCIBLE without -Into must succeed; exit $($SjCtlUnr.Code): $($SjCtlUnr.Text)" `
        ($SjIntoUnr.Code -ne $SjCtlUnr.Code) '-Into must decide'

    $SjMissing = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'REFILED', '-Into', 'S9999', '-Detail', 'x')
    Add-Pair 'RF2-into-missing-signal-refuses-94' `
        (($SjMissing.Code -eq 94) -and $SjMissing.Same -and ($SjMissing.Text -like '*-Into*')) "-Into naming no record must exit 94 naming -Into and write nothing; exit $($SjMissing.Code), store unchanged $($SjMissing.Same): $($SjMissing.Text)" `
        ($SjR1.Code -eq 0) "-Into naming an open record (RF1) must succeed; exit $($SjR1.Code)" `
        ($SjMissing.Code -ne $SjR1.Code) 'whether the -Into record exists must decide'

    $SjSelf = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'REFILED', '-Into', $SjV, '-Detail', 'x')
    Add-Pair 'RF2-into-itself-refuses-90' `
        (($SjSelf.Code -eq 90) -and $SjSelf.Same -and ($SjSelf.Text -like '*-Into*')) "-Into naming the signal itself must exit 90 naming -Into and write nothing; exit $($SjSelf.Code), store unchanged $($SjSelf.Same): $($SjSelf.Text)" `
        ($SjR1.Code -eq 0) "-Into naming another signal (RF1) must succeed; exit $($SjR1.Code)" `
        ($SjSelf.Code -ne $SjR1.Code) 'whether -Into is the signal itself must decide'

    $SjNotOpen = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'REFILED', '-Into', $SjC, '-Detail', 'x')
    Add-Pair 'RF2-into-not-open-refuses-90' `
        (($SjNotOpen.Code -eq 90) -and $SjNotOpen.Same -and ($SjNotOpen.Text -like '*-Into*')) "-Into naming a REJECTED record must exit 90 naming -Into and write nothing; exit $($SjNotOpen.Code), store unchanged $($SjNotOpen.Same): $($SjNotOpen.Text)" `
        ($SjR1.Code -eq 0) "-Into naming an OPEN record (RF1) must succeed; exit $($SjR1.Code)" `
        ($SjNotOpen.Code -ne $SjR1.Code) 'whether the -Into record is OPEN must decide'

    $SjBadShape = Invoke-RefileRun -SjFx $SjFx1 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjV, '-As', 'REFILED', '-Into', 'not-an-id', '-Detail', 'x')
    Add-Pair 'RF2-into-malformed-refuses-90' `
        (($SjBadShape.Code -eq 90) -and $SjBadShape.Same -and ($SjBadShape.Text -like '*-Into*')) "-Into not shaped S<nnnn> must exit 90 naming -Into and write nothing; exit $($SjBadShape.Code), store unchanged $($SjBadShape.Same): $($SjBadShape.Text)" `
        ($SjR1.Code -eq 0) "-Into shaped as a signal id (RF1) must succeed; exit $($SjR1.Code)" `
        ($SjBadShape.Code -ne $SjR1.Code) 'the shape of -Into must decide'

    # --- RF3: -CloseIssue comments with the new signal and its link, or refuses before gh -----
    $SjFx3 = New-RecHome -SjRoot $SjRoot -SjName 'closing'
    $SjA2 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture A2, an old issue. x'
    $SjB2 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture B2, a new issue. x'
    $SjP2 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture P2, promoted and closed. x'
    $SjA3 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture A3, an old issue. x'
    $SjB3 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture B3, never pushed. x'
    # B2's issue sits on example/other, which is neither A2's repo nor the destination, as in real
    # use: a link built from the old issue's repo or from the destination would name example/rec.
    $SjNumA2 = 201
    $SjNumB2 = 202
    $SjNumP2 = 203
    $SjNumA3 = 204
    $SjUrlB2 = "https://github.com/example/other/issues/$SjNumB2"
    $SjWrongB2 = "example/rec/issues/$SjNumB2"
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjA2 -SjNum $SjNumA2 -SjLink "https://github.com/example/rec/issues/$SjNumA2"
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjB2 -SjNum $SjNumB2 -SjLink $SjUrlB2
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjP2 -SjNum $SjNumP2 -SjLink "https://github.com/example/rec/issues/$SjNumP2"
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjA3 -SjNum $SjNumA3 -SjLink "https://github.com/example/rec/issues/$SjNumA3"

    # The positive control first: an existing PROMOTED close, whose body the fake must capture.
    $SjLenP = (Get-RefileBodies -SjBodies $SjBodies).Length
    $SjRP = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjP2, '-As', 'PROMOTED', '-Addresses', 'defect', '-Detail', 'z', '-CloseIssue')
    $SjBodyP = Get-RefileBodiesSince -SjBodies $SjBodies -SjLen $SjLenP

    $SjLog3 = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjLen3 = (Get-RefileBodies -SjBodies $SjBodies).Length
    $SjR3 = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA2, '-As', 'REFILED', '-Into', $SjB2, '-Detail', 'y', '-CloseIssue')
    $SjNew3 = @(Get-NewLines -SjLog $SjLog -SjSince $SjLog3 -SjEvery)
    $SjBody3 = Get-RefileBodiesSince -SjBodies $SjBodies -SjLen $SjLen3
    $SjRecA2 = Get-SignalRecord -SjHome $SjFx3.Home -SjId $SjA2
    $SjClosed3 = $SjNew3 -contains "issue close $SjNumA2 --repo example/rec"
    $SjCase3 = ($SjR3.Code -eq 0) -and $SjBody3.Contains($SjB2) -and $SjBody3.Contains($SjUrlB2) -and (-not $SjBody3.Contains($SjWrongB2)) -and
               $SjBody3.Contains('Resolved as REFILED') -and $SjClosed3 -and ($null -ne (Get-Prop2 $SjRecA2 'issueClosedAt'))
    Add-Pair 'RF3-close-comment-names-the-new-signal-and-link' `
        $SjCase3 "REFILED -CloseIssue must post a comment holding the new signal's id and its own issue link on example/other, then close the old issue; exit $($SjR3.Code), closed $SjClosed3, issueClosedAt [$(Get-Prop2 $SjRecA2 'issueClosedAt')], body [$($SjBody3.Trim())]" `
        (($SjRP.Code -eq 0) -and $SjBodyP.Contains('Resolved as PROMOTED: z') -and (-not $SjBodyP.Contains(' into '))) "the fake must capture an existing PROMOTED close's body, which names no new signal; exit $($SjRP.Code), body [$($SjBodyP.Trim())]" `
        ($SjBody3.Contains($SjB2) -and (-not $SjBodyP.Contains($SjB2))) 'the verdict must decide whether the comment names a new signal'

    # The fallback: a new record holding an issue number and no stored link is linked on the repo
    # Get-SignalIssueRepo falls back to, the destination.
    $SjA6 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture A6, an old issue. x'
    $SjB6 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture B6, a number and no link. x'
    $SjNumA6 = 207
    $SjNumB6 = 208
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjA6 -SjNum $SjNumA6 -SjLink "https://github.com/example/rec/issues/$SjNumA6"
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjB6 -SjNum $SjNumB6 -SjLink ''
    $SjLen6 = (Get-RefileBodies -SjBodies $SjBodies).Length
    $SjR6 = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA6, '-As', 'REFILED', '-Into', $SjB6, '-Detail', 'v', '-CloseIssue')
    $SjBody6 = Get-RefileBodiesSince -SjBodies $SjBodies -SjLen $SjLen6
    $SjUrlB6 = "https://github.com/example/rec/issues/$SjNumB6"
    Add-Pair 'RF3-close-comment-link-falls-back-to-the-destination' `
        (($SjR6.Code -eq 0) -and $SjBody6.Contains($SjB6) -and $SjBody6.Contains($SjUrlB6)) "a new record with a number and no link must be linked on the destination, example/rec; exit $($SjR6.Code), body [$($SjBody6.Trim())]" `
        ($SjBody3.Contains('https://github.com/example/other/issues/')) "a new record with a stored link (B2 above) must be linked on its own repo; body [$($SjBody3.Trim())]" `
        ($SjBody6.Contains('example/rec/issues/') -ne $SjBody3.Contains("example/rec/issues/$SjNumB2")) 'the stored link must decide the repo'

    $SjLog4 = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjLen4 = (Get-RefileBodies -SjBodies $SjBodies).Length
    $SjNoIss = Invoke-RefileRun -SjFx $SjFx3 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA3, '-As', 'REFILED', '-Into', $SjB3, '-Detail', 'w', '-CloseIssue')
    $SjNew4 = @(Get-NewLines -SjLog $SjLog -SjSince $SjLog4 -SjEvery)
    $SjBody4 = Get-RefileBodiesSince -SjBodies $SjBodies -SjLen $SjLen4
    Add-Pair 'RF3-close-refuses-while-the-new-signal-has-no-issue' `
        (($SjNoIss.Code -eq 90) -and $SjNoIss.Same -and ($SjNew4.Count -eq 0) -and ($SjBody4 -eq '') -and ($SjNoIss.Text -like "*$SjB3*") -and ($SjNoIss.Text -like "*signals-push -Id $SjB3*")) "REFILED -CloseIssue into a signal with no issue must exit 90 naming it and signals-push -Id, write nothing and call gh not at all; exit $($SjNoIss.Code), store unchanged $($SjNoIss.Same), gh lines [$($SjNew4 -join ' || ')]: $($SjNoIss.Text)" `
        (($SjR3.Code -eq 0) -and ($SjNew3.Count -gt 0)) "the same call into a signal holding an issue (above) must reach gh; exit $($SjR3.Code), gh lines $($SjNew3.Count)" `
        ($SjNew4.Count -ne $SjNew3.Count) 'whether the new signal holds an issue must decide'

    # --- RF4: signals shows where a re-filed signal went, and the legend explains it ---------
    $SjL4 = Invoke-WrapperRec -SjHome $SjFx1.Home -SjGhDir $SjGhDir -SjArgs @('signals')
    $SjLines4 = Get-RunLines -SjText $SjL4.Text
    $SjFolA = @(Get-RowFollowers -SjLines $SjLines4 -SjId $SjA)
    $SjFolC = @(Get-RowFollowers -SjLines $SjLines4 -SjId $SjC)
    $SjTermA = @($SjFolA | Where-Object { $_.StartsWith("      REFILED into $($SjB): x") }).Count
    $SjLegend = @($SjLines4 | Where-Object { $_ -like '*REFILED into <id> =*' }).Count
    $SjTermC = @($SjFolC | Where-Object { $_.StartsWith('      REJECTED: x') }).Count
    $SjIntoOnC = @($SjFolC | Where-Object { $_ -like '* into *' }).Count
    Add-Pair 'RF4-signals-shows-the-new-signal-and-legend' `
        (($SjL4.Code -eq 0) -and ($SjTermA -eq 1) -and ($SjLegend -eq 1)) "the re-filed row must carry one line 'REFILED into <new id>: x' and the listing one legend line for REFILED; exit $($SjL4.Code), lines $SjTermA, legend $SjLegend, followers [$($SjFolA -join ' || ')]" `
        (($SjTermC -eq 1) -and ($SjIntoOnC -eq 0)) "the REJECTED row must carry 'REJECTED: x' and no 'into'; lines $SjTermC, into $SjIntoOnC, followers [$($SjFolC -join ' || ')]" `
        ($SjTermA -ne $SjIntoOnC) 'the stored refiledInto must decide what the terminal line says'

    # --- RF5: a retry re-attempts the close; it does not change where the signal went --------
    # FAILME in the detail makes the fake refuse the comment, so the resolution is written and the
    # issue stays open: the state a retry exists for. A refused comment is a GitHub call that failed,
    # so the first call and the matching retry both end at 99 (RF6 tests that exit on its own); the
    # retry naming another signal refuses at 90 before any call.
    $SjA5 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture A5, a retried close. x'
    $SjB5 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture B5, the new issue. x'
    $SjO5 = New-RecSignal -SjFx $SjFx3 -SjGhDir $SjGhDir -SjDetail 'Refile fixture O5, another open signal. x'
    $SjNumA5 = 205
    $SjNumB5 = 206
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjA5 -SjNum $SjNumA5 -SjLink "https://github.com/example/rec/issues/$SjNumA5"
    Set-LinkedRecord -SjHome $SjFx3.Home -SjId $SjB5 -SjNum $SjNumB5 -SjLink "https://github.com/example/rec/issues/$SjNumB5"
    $SjF5 = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA5, '-As', 'REFILED', '-Into', $SjB5, '-Detail', 'FAILME retry fixture', '-CloseIssue')
    $SjRecA5 = Get-SignalRecord -SjHome $SjFx3.Home -SjId $SjA5
    $SjLog5 = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjMis = Invoke-RefileRun -SjFx $SjFx3 -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA5, '-As', 'REFILED', '-Into', $SjO5, '-Detail', 'FAILME retry fixture', '-CloseIssue')
    $SjNew5 = @(Get-NewLines -SjLog $SjLog -SjSince $SjLog5 -SjEvery)
    $SjLog5b = @(Get-GhLogLines -SjLog $SjLog).Count
    $SjMat = Invoke-WrapperRec -SjHome $SjFx3.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjA5, '-As', 'REFILED', '-Into', $SjB5, '-Detail', 'FAILME retry fixture', '-CloseIssue')
    $SjNew5b = @(Get-NewLines -SjLog $SjLog -SjSince $SjLog5b -SjEvery)
    $SjApi5b = @($SjNew5b | Where-Object { $_ -like 'api *' }).Count
    $SjSetup5 = ($SjF5.Code -eq 99) -and ([string]$SjRecA5.state -ceq 'REFILED') -and ($null -eq (Get-Prop2 $SjRecA5 'issueClosedAt'))
    Add-Pair 'RF5-retry-into-another-signal-refuses-90' `
        ($SjSetup5 -and ($SjMis.Code -eq 90) -and $SjMis.Same -and ($SjNew5.Count -eq 0) -and ($SjMis.Text -like "*$SjB5*")) "after a refused comment (exit 99), a retry naming another signal must exit 90 naming the stored one, write nothing and call gh not at all; setup $SjSetup5 (exit $($SjF5.Code), state $($SjRecA5.state)), exit $($SjMis.Code), store unchanged $($SjMis.Same), gh lines $($SjNew5.Count): $($SjMis.Text)" `
        (($SjMat.Code -eq 99) -and ($SjApi5b -ge 1)) "a retry naming the stored signal must reach gh again, its comment refused again, exit 99; exit $($SjMat.Code), api lines $SjApi5b" `
        ($SjNew5.Count -ne $SjNew5b.Count) 'whether -Into matches the stored one must decide'

    # --- RF6: a closing comment GitHub refuses ends the verb at 99, the resolution recorded -----
    # The fake refuses a comment body holding FAILME. The control is the same verdict and call on a
    # signal whose detail is clean, which must close and end at 0.
    $SjFx6 = New-RecHome -SjRoot $SjRoot -SjName 'failing'
    $SjF6 = New-RecSignal -SjFx $SjFx6 -SjGhDir $SjGhDir -SjDetail 'Close fixture F6, a refused comment. x'
    $SjK6 = New-RecSignal -SjFx $SjFx6 -SjGhDir $SjGhDir -SjDetail 'Close fixture K6, a clean close. x'
    $SjNumF6 = 211
    $SjNumK6 = 212
    Set-LinkedRecord -SjHome $SjFx6.Home -SjId $SjF6 -SjNum $SjNumF6 -SjLink "https://github.com/example/rec/issues/$SjNumF6"
    Set-LinkedRecord -SjHome $SjFx6.Home -SjId $SjK6 -SjNum $SjNumK6 -SjLink "https://github.com/example/rec/issues/$SjNumK6"
    $SjR6f = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjF6, '-As', 'REJECTED', '-Detail', 'FAILME refused comment fixture', '-CloseIssue')
    $SjRec6f = Get-SignalRecord -SjHome $SjFx6.Home -SjId $SjF6
    $SjR6k = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjK6, '-As', 'REJECTED', '-Detail', 'clean close fixture', '-CloseIssue')
    $SjRec6k = Get-SignalRecord -SjHome $SjFx6.Home -SjId $SjK6
    $SjCase6 = ($SjR6f.Code -eq 99) -and ([string]$SjRec6f.state -ceq 'REJECTED') -and
               ($null -eq (Get-Prop2 $SjRec6f 'issueCommentedAt')) -and ($null -eq (Get-Prop2 $SjRec6f 'issueClosedAt')) -and
               ($SjR6f.Text -like '*NOT closed: the closing comment could not be posted*')
    Add-Pair 'RF6-refused-comment-exits-99-resolution-recorded' `
        $SjCase6 "a refused closing comment must exit 99 with state REJECTED, no issueCommentedAt, no issueClosedAt, and the NOT closed line; exit $($SjR6f.Code), state $($SjRec6f.state), issueCommentedAt [$(Get-Prop2 $SjRec6f 'issueCommentedAt')], issueClosedAt [$(Get-Prop2 $SjRec6f 'issueClosedAt')]: $($SjR6f.Text)" `
        (($SjR6k.Code -eq 0) -and ($null -ne (Get-Prop2 $SjRec6k 'issueClosedAt'))) "the same call with a clean detail must close and exit 0; exit $($SjR6k.Code), issueClosedAt [$(Get-Prop2 $SjRec6k 'issueClosedAt')]: $($SjR6k.Text)" `
        ($SjR6f.Code -ne $SjR6k.Code) 'whether the comment was refused must decide the exit code'

    # --- RF7: a close GitHub refuses after the comment ends at 99; a re-run closes at 0 -------
    # The flag file makes the fake refuse 'issue close' alone, so the comment posts and is recorded.
    $SjG7 = New-RecSignal -SjFx $SjFx6 -SjGhDir $SjGhDir -SjDetail 'Close fixture G7, a refused close. x'
    $SjNumG7 = 213
    Set-LinkedRecord -SjHome $SjFx6.Home -SjId $SjG7 -SjNum $SjNumG7 -SjLink "https://github.com/example/rec/issues/$SjNumG7"
    $SjFlag7 = Join-Path $SjGhDir 'closefail'
    Set-Content -LiteralPath $SjFlag7 -Encoding ASCII -Value 'x'
    try {
        $SjR7f = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjG7, '-As', 'REJECTED', '-Detail', 'refused close fixture', '-CloseIssue')
    }
    finally { Remove-Item -LiteralPath $SjFlag7 -Force -ErrorAction SilentlyContinue }
    $SjRec7f = Get-SignalRecord -SjHome $SjFx6.Home -SjId $SjG7
    $SjR7r = Invoke-WrapperRec -SjHome $SjFx6.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjG7, '-As', 'REJECTED', '-Detail', 'refused close fixture', '-CloseIssue')
    $SjRec7r = Get-SignalRecord -SjHome $SjFx6.Home -SjId $SjG7
    $SjCase7 = ($SjR7f.Code -eq 99) -and ($null -ne (Get-Prop2 $SjRec7f 'issueCommentedAt')) -and ($null -eq (Get-Prop2 $SjRec7f 'issueClosedAt')) -and
               ($SjR7f.Text -like '*NOT closed:*') -and ($SjR7f.Text -like '*The closing comment is posted*')
    Add-Pair 'RF7-refused-close-exits-99-and-a-rerun-closes' `
        $SjCase7 "a refused close after the comment must exit 99 with issueCommentedAt set, no issueClosedAt, and the NOT closed and comment-posted lines; exit $($SjR7f.Code), issueCommentedAt [$(Get-Prop2 $SjRec7f 'issueCommentedAt')], issueClosedAt [$(Get-Prop2 $SjRec7f 'issueClosedAt')]: $($SjR7f.Text)" `
        (($SjR7r.Code -eq 0) -and ($null -ne (Get-Prop2 $SjRec7r 'issueClosedAt'))) "the same command re-run with a fake that answers the close must exit 0 and set issueClosedAt; exit $($SjR7r.Code), issueClosedAt [$(Get-Prop2 $SjRec7r 'issueClosedAt')]: $($SjR7r.Text)" `
        ($SjR7f.Code -ne $SjR7r.Code) 'whether the close was refused must decide the exit code'

    # --- RF8: a re-filed signal's last judgement is carried onto a new signal that holds none --
    # A home of its own, so the due count reads only these signals. The return date is the day
    # before the run, computed here, so the carried judgement is DUE on whatever day this runs.
    $SjFx8 = New-RecHome -SjRoot $SjRoot -SjName 'carrying'
    $SjS1 = New-RecSignal -SjFx $SjFx8 -SjGhDir $SjGhDir -SjDetail 'Carry fixture S1, deprioritised then re-filed. x'
    $SjS2 = New-RecSignal -SjFx $SjFx8 -SjGhDir $SjGhDir -SjDetail 'Carry fixture S2, the new wording, unjudged. x'
    $SjYesterday = (Get-Date).AddDays(-1).ToString('yyyy-MM-dd')
    $SjJ8 = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('judge-signal', '-Id', $SjS1, '-Phase', 'W1.1', '-As', 'DEPRIORITISED', '-ReviewOn', $SjYesterday, '-Detail', 'carry fixture judgement', '-Path', $SjFx8.Proj)
    if ($SjJ8.Code -ne 0) { throw "fixture judge-signal failed (exit $($SjJ8.Code)): $($SjJ8.Text)" }
    $SjBefore8 = @(Get-JudgementTrail -SjHome $SjFx8.Home -SjId $SjS2).Count
    $SjJgS1 = @(Get-JudgementTrail -SjHome $SjFx8.Home -SjId $SjS1)
    $SjLastS1 = $SjJgS1[$SjJgS1.Count - 1]
    $SjR8 = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjS1, '-As', 'REFILED', '-Into', $SjS2, '-Detail', 'x')
    $SjJgS2 = @(Get-JudgementTrail -SjHome $SjFx8.Home -SjId $SjS2)
    $SjB8 = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('signals', '-Brief')
    $SjL8 = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('signals')
    $SjFol8 = @(Get-RowFollowers -SjLines (Get-RunLines -SjText $SjL8.Text) -SjId $SjS2)
    $SjCarriedLine8 = @($SjFol8 | Where-Object { ($_ -like '      JUDGED DEPRIORITISED *') -and ($_ -like "* DUE carried from $($SjS1):*") }).Count
    $SjCount8 = Get-ReviewCounts -SjText $SjB8.Text
    $SjOne8 = $null
    if ($SjJgS2.Count -eq 1) { $SjOne8 = $SjJgS2[0] }
    $SjCase8 = ($SjR8.Code -eq 0) -and ($SjJgS2.Count -eq 1) -and ($null -ne $SjOne8) -and
               ([string](Get-Prop2 $SjOne8 'as') -ceq [string](Get-Prop2 $SjLastS1 'as')) -and
               ([string](Get-Prop2 $SjOne8 'reviewOn') -ceq [string](Get-Prop2 $SjLastS1 'reviewOn')) -and
               ([string](Get-Prop2 $SjOne8 'detail') -ceq [string](Get-Prop2 $SjLastS1 'detail')) -and
               ([string](Get-Prop2 $SjOne8 'carriedFrom') -ceq $SjS1) -and
               ($SjR8.Text -like "*is carried onto $SjS2*") -and ($SjCount8.Due -eq 1) -and
               ($SjB8.Text -like '*1 deprioritised signal(s) DUE for review*') -and ($SjCarriedLine8 -eq 1)
    Add-Pair 'RF8-refile-carries-the-last-judgement-onto-an-unjudged-signal' `
        $SjCase8 "re-filing a DEPRIORITISED signal into one with no judgement must leave exactly one judgement on the new signal, verdict, return date and detail equal to the old one's, carriedFrom the old id, the verb saying carried, signals -Brief counting 1 DUE and the listing marking it carried; exit $($SjR8.Code), judgements $($SjJgS2.Count), carriedFrom [$(Get-Prop2 $SjOne8 'carriedFrom')], due $($SjCount8.Due), carried lines $SjCarriedLine8, followers [$($SjFol8 -join ' || ')]: $($SjR8.Text)" `
        ($SjBefore8 -eq 0) "the new signal must hold no judgement before the re-file, or the row tests nothing; judgements $SjBefore8" `
        ($SjBefore8 -ne $SjJgS2.Count) 'the re-file must decide whether the new signal holds a judgement'

    # --- RF9: nothing is carried onto a new signal that holds a judgement of its own ----------
    $SjS3 = New-RecSignal -SjFx $SjFx8 -SjGhDir $SjGhDir -SjDetail 'Carry fixture S3, deprioritised then re-filed. x'
    $SjS4 = New-RecSignal -SjFx $SjFx8 -SjGhDir $SjGhDir -SjDetail 'Carry fixture S4, the new wording, already judged. x'
    $SjJ9a = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('judge-signal', '-Id', $SjS3, '-Phase', 'W1.1', '-As', 'DEPRIORITISED', '-ReviewOn', $SjReviewPast, '-Detail', 'old judgement not carried', '-Path', $SjFx8.Proj)
    $SjJ9b = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('judge-signal', '-Id', $SjS4, '-Phase', 'W1.1', '-As', 'CONFIRMED', '-Detail', 'own judgement kept', '-Path', $SjFx8.Proj)
    if (($SjJ9a.Code -ne 0) -or ($SjJ9b.Code -ne 0)) { throw "fixture judge-signal failed (exits $($SjJ9a.Code), $($SjJ9b.Code)): $($SjJ9a.Text) $($SjJ9b.Text)" }
    $SjR9 = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjS3, '-As', 'REFILED', '-Into', $SjS4, '-Detail', 'x')
    $SjJgS4 = @(Get-JudgementTrail -SjHome $SjFx8.Home -SjId $SjS4)
    $SjOne9 = $null
    if ($SjJgS4.Count -eq 1) { $SjOne9 = $SjJgS4[0] }
    $SjCase9 = ($SjR9.Code -eq 0) -and ($SjJgS4.Count -eq 1) -and ($null -ne $SjOne9) -and
               ([string](Get-Prop2 $SjOne9 'as') -ceq 'CONFIRMED') -and ($null -eq (Get-Prop2 $SjOne9 'carriedFrom')) -and
               ($SjR9.Text -like "*NOT carried onto $($SjS4): $SjS4 holds 1 judgement(s) of its own*")
    Add-Pair 'RF9-refile-carries-nothing-onto-a-judged-signal' `
        $SjCase9 "re-filing into a signal that holds a judgement must leave it holding only its own, CONFIRMED and with no carriedFrom, the verb saying NOT carried because it holds its own; exit $($SjR9.Code), judgements $($SjJgS4.Count): $($SjR9.Text)" `
        ($SjR8.Text -like '*is carried onto*') "RF8's re-file into an unjudged signal must say carried; $($SjR8.Text)" `
        (($SjR9.Text -like '*is carried onto*') -ne ($SjR8.Text -like '*is carried onto*')) 'whether the new signal holds a judgement must decide what is carried'

    # --- RF10: an old signal with no judgement carries nothing, and says so -------------------
    $SjS5 = New-RecSignal -SjFx $SjFx8 -SjGhDir $SjGhDir -SjDetail 'Carry fixture S5, never judged, re-filed. x'
    $SjS6 = New-RecSignal -SjFx $SjFx8 -SjGhDir $SjGhDir -SjDetail 'Carry fixture S6, the new wording, unjudged. x'
    $SjR10 = Invoke-WrapperRec -SjHome $SjFx8.Home -SjGhDir $SjGhDir -SjArgs @('resolve-signal', '-Id', $SjS5, '-As', 'REFILED', '-Into', $SjS6, '-Detail', 'x')
    $SjJgS6 = @(Get-JudgementTrail -SjHome $SjFx8.Home -SjId $SjS6)
    Add-Pair 'RF10-refile-of-an-unjudged-signal-carries-nothing' `
        (($SjR10.Code -eq 0) -and ($SjJgS6.Count -eq 0) -and ($SjR10.Text -like "*No judgement to carry: $SjS5 holds none*")) "re-filing a signal with no judgement must leave the new signal with none and say there was nothing to carry; exit $($SjR10.Code), judgements $($SjJgS6.Count): $($SjR10.Text)" `
        ($SjJgS2.Count -eq 1) "RF8's new signal must hold the one carried judgement; judgements $($SjJgS2.Count)" `
        ($SjJgS6.Count -ne $SjJgS2.Count) 'whether the old signal holds a judgement must decide what is carried'
}

# ---------------------------------------------------------------------------
# Entry
# ---------------------------------------------------------------------------
$SjTempBase = [System.IO.Path]::GetTempPath()
$SjTempRoot = Join-Path $SjTempBase ("keel-judgement-suite-" + [System.Guid]::NewGuid().ToString('N').Substring(0, 12))

# The scratch home must resolve INSIDE the system temp directory before anything is
# written. A fixture built under the wrong root would file signals into the real store
# and resolve them there - and every row below would still be green, because the rows
# assert what the wrapper did and not where it did it. This is the rule
# test-quarantine.ps1 already enforces, applied to the store it protects.
$SjTempBaseFull = (Get-Item -LiteralPath $SjTempBase).FullName.TrimEnd('\', '/')
New-Item -ItemType Directory -Path $SjTempRoot -Force | Out-Null
$SjTempRootFull = (Get-Item -LiteralPath $SjTempRoot).FullName.TrimEnd('\', '/')
if (-not $SjTempRootFull.StartsWith("$SjTempBaseFull$([System.IO.Path]::DirectorySeparatorChar)", [System.StringComparison]::OrdinalIgnoreCase)) {
    [Console]::Error.WriteLine("test-signal-judgement: refusing to run - scratch root '$SjTempRootFull' does not resolve inside '$SjTempBaseFull'.")
    exit 1
}

$SjFailed = 0
$SjHarnessOk = $false
$SjSandboxOk = $false
try {
    # With no -...Only switch every group runs; with one or more, only those named.
    $SjOnly = $LinkOnly -or $PublishOnly -or $RecordOnly -or $NameOnly -or $RefileOnly
    if (-not $SjOnly) { Invoke-Cases -SjTempRoot $SjTempRoot }
    if ((-not $SjOnly) -or $LinkOnly) { Invoke-LinkCases -SjTempRoot $SjTempRoot }
    if ((-not $SjOnly) -or $PublishOnly) { Invoke-PublishCases -SjTempRoot $SjTempRoot }
    if ((-not $SjOnly) -or $RecordOnly) { Invoke-RecordCases -SjTempRoot $SjTempRoot }
    if ((-not $SjOnly) -or $NameOnly) { Invoke-NameCases -SjTempRoot $SjTempRoot }
    if ((-not $SjOnly) -or $RefileOnly) { Invoke-RefileCases -SjTempRoot $SjTempRoot }

    foreach ($SjResult in @($script:SjResults)) {
        if (-not $SjResult.Ok) {
            $SjFailed++
            Write-Output ("  FAIL  {0,-46} {1}" -f $SjResult.Name, $SjResult.Why)
        }
        elseif ($List) { Write-Output ("  ok    {0}" -f $SjResult.Name) }
        if ($SjResult.Name -eq 'HARNESS-CONTROL-judge-signal-succeeds') { $SjHarnessOk = $SjResult.Ok }
        if ($SjResult.Name -eq 'HARNESS-CONTROL-store-is-sandboxed')    { $SjSandboxOk = $SjResult.Ok }
    }

    if ($SjOnly) { $SjHarnessOk = $true; $SjSandboxOk = $true }
    if ($SjHarnessOk -ne $true) {
        Write-Output ''
        Write-Output '  HARNESS CONTROL FAILED: judge-signal did not succeed on a freshly filed OPEN scratch signal.'
        Write-Output '  The suite is not reaching the mechanism. No other row in this run means anything.'
    }
    if ($SjSandboxOk -ne $true) {
        Write-Output ''
        Write-Output '  HARNESS CONTROL FAILED: the scratch store did not resolve inside the temp scratch home.'
        Write-Output '  Rows below may have been measured against the REAL signal store.'
    }

    Write-Output ("  {0} case(s), {1} failure(s)." -f @($script:SjResults).Count, $SjFailed)
}
finally {
    # Best effort. A leftover fixture under TEMP is noise; a failure to remove it is not a
    # reason to report a green suite as red.
    if (Test-Path -LiteralPath $SjTempRoot) {
        try { Remove-Item -LiteralPath $SjTempRoot -Recurse -Force -ErrorAction Stop } catch { }
    }
}

Write-Output ''
Write-Output ("test-signal-judgement: {0} case(s), {1} failure(s)." -f @($script:SjResults).Count, $SjFailed)
if ($SjFailed -gt 0) { exit 1 }
exit 0
