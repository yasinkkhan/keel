<#
    test-dashboard.ps1 - the suite for what keel's local dashboard shows:
    plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1 and its page in web/.

    WHY THIS EXISTS. The dashboard is a local web server that reads every project through the state
    tool and shows, in a browser, the projects and one list of what needs the operator. It must
    listen on the loopback address only, refuse any request without its per-start key, show exactly
    what the state tool reports, follow a change within seconds, take the remote reading once a
    minute and on its button, show every text as text, keep no copy of project data in the
    browser's cache, and write nothing of its own while it is only read. Each of those is a row here;
    the sessions it starts are scripts/test-dashboard-runner.ps1's.

    WHAT IT COVERS. Each case beside a control on the same input that must behave differently:
      C2   listening on 127.0.0.1 only; no key, a wrong key and the key in the query string get 403 /
           the key in the header gets 200; two starts print two different keys, each after '#' in a
           URL holding no '?'; stopped by its process, nothing listens on the port
      C3   a POST without the key header, with a foreign Origin, or with another content type gets
           403 / the same POST with all three gets 200; a body over 4096 bytes gets 413 / one of 4096
           gets 200; PUT and DELETE get 405 / GET gets 200; no response carries
           Access-Control-Allow-Origin / every response carries X-Content-Type-Options
      C6   the page and every API response say no-store / the static script says no-cache; after the
           browser is closed, a marker served only in an API response is in no file of its cache /
           a marker in the static script is in at least one
      C5   over six fixtures (one-person, shared, concluded, quarantined, path missing, not pushed)
           the menu shows each project's open or concluded mark, path-missing mark, quarantine badge
           and its count, equal to the state tool's report; the home list holds exactly the
           report entries plus one line per phase at the human gate / one more overdue entry gives
           one more line and a count one higher
      C13  a marker that is an HTML element, put in a project title, a workstream title and an
           actionable line, shows as literal text and no element with its id exists / an element
           the page itself creates with an id is found
      TEXT a non-ASCII letter in a title reaches the page unchanged
      C7   a write to a fixture shows on the page within 10 s and causes exactly one local reading /
           10 s with no write cause none
      C8   over 130 s with the page open the remote reading runs 2 or 3 times per project, and the
           page's button runs it once more at once / the count before the click; a not-pushed line
           shows with its read time and survives a local reading; a not-committed warning leaves
           within 70 s of a commit made with git alone / it is shown before the commit
      C12  no file under the scratch home or a fixture folder changes in any window between the
           suite's own acts, over the four sessions, a window after a stale-stat act included, but for
           the records the session reader writes under .keel\dashboard\sessions / a file planted in a
           window is found
    THE PROJECT PAGE, a second server session over those six fixtures and three more: freason (one
    person, no order, its first workstream added by the wrapper at v0.85.0), fplan (shared, two
    persons in two homes with clones of one origin, ordered with a workstream left out, an epic, a
    re-plan, a hand-over, two phases sharing a run order after a merge) and fnoone (shared, this
    machine registered as no one):
      ME   the report's me and people: a registered machine, two persons, no one / a one-person
           project holds me null and no person
      C1   each project's entries above its plan equal its report's, for eight fixtures / one more
           overdue phase gives one more entry
      C2   fplan's tree (goals and who claims them, nodes by parent, each phase line's place, stage,
           kind badge, eight gate marks, short name and owner, a handed-over phase finished, an
           unplaced one apart) equals its stored state / a phase added shows
      C3   fplan's lanes (blocks per workstream, actors, re-plan holds, one arrow per declared need)
           / a need taken away takes its arrow
      C4   the side panel shows a phase's scope, prompt and plan, the first by a deep link and one
           in a shared project / a phase with no plan shows none and no other phase's text
      C5   each unfinished phase's reasons equal the report's, over four fixtures, eleven kinds
           among them / a delivered need leaves the reasons
      C6   phases another person owns say so, a machine registered as no one is told, and no
           control on any view names starting / the own name carries "(you)", and a planted Start
           with a click listener is the selector's only find
      C9   this person's next and the other person's are marked as the report names them / the mark
           moves when the next phase is delivered
      C10  the marker as text in a tree line, a lane block and the panel / an element the page
           makes is found
      C12  a document asked for by a path, an absolute path, the quarantine folder, an unknown
           phase or an unknown document, or a phase whose stored prompt path leads out of the
           project, is refused with none of the secret or document markers / a known plan is served
      L3, L13  an address holding a quarantined project's name is replaced by its code with no
           history entry added, and a fold entry stored under its name is removed / one stored
           under another project's name stays
    HOW THE PAGE LOOKS AND IS WORKED, a third server session in a fresh browser profile, by real
    clicks, key presses and drags, over flook (shared, two persons, a phase delivered, one waiting,
    one under way, one planned, one abandoned, an epic, a workstream with no phase), fquar, fone and
    fdone:
      L1   a waiting phase's line names whom it waits on and when to check again, as stored / after
           clear-waiting it names neither
      L2   Goals is folded at first, an epic and a workstream are open; each folds and unfolds by a
           click, Enter and Space, and says how many lines it hides, as counted from the report,
           only while folded
      L3   a fold and its focus survive a redraw, the fold a reload, and another project keeps its
           own; in a quarantined project a fold survives a redraw and not a reload, and the
           browser's storage never holds its name while it holds flook's
      L4   the menu hides and shows by a click, Enter and Space, and a reload keeps it / a fresh
           profile shows it
      L5   each id the report names under next, others and unowned is a link: a phase's opens the
           side panel, a workstream's unfolds what hides its heading, brings it into view and leaves
           the address alone / a concluded project shows no link
      L6   the tints of delivered, under-way and planned lines differ, an abandoned one is as a
           planned one / with the tint rules taken out the comparison fails
      L7   in a tree 680 px wide every phase line has its id and name on one row and its stage and
           gates below, nothing past the tree's edge / at 1200 px a short line is one row
      L8   the side panel's edge drags between 360 px and 80% of the window, a reload keeps the
           width, a narrower window cuts it, and Esc closes the panel / Esc with none open leaves
           the address alone
      L13  a quarantined project opened by the menu, by Next and by its coded address leaves its
           name in no history or session file of the closed browser / the same search finds fone;
           its coded address opens it after the server starts again, in a tab already open; a
           project whose quarantine cannot be read has a coded address too
    THE LIST OF SESSIONS, a fourth server session with a home, a profile and three projects of its own:
    flist (shared, two persons, ordered, with six made-up transcripts over four days), ftwo (its reader
    made to fail) and fhid (quarantined). The records are made by the real reader; a card is compared
    with the record the reader stored and with the state tool's report, and one card with figures
    worked out by hand from the transcript:
      S1   a card per session that moved a phase, a line per one that moved none, by day, oldest first /
           a session written while the page is open adds one within 70 s
      S2   a card's times, days, phases, gates, marks, mode, models, effort, context, compactions and
           cost; a gate recorded twice has its verdict on the later card alone; no percent sign
      S3   after the marker the unfinished phases as the state tool's order verb gives them, each with
           its owner, reasons and next mark, a started one marked / a moved phase moves its line
      S4   in a fresh profile the list first, the tree folded, the lanes shown; the fold by a click and
           two keys, kept over a reload, not in a quarantined project; a link to a workstream unfolds
           the tree / a second project keeps its own choice
      S5   each workstream's box folded at first, holding its sessions, its total its phases' costs / a
           session of two workstreams is in both and its cost split
      S6   a phase's cost is the sum of its shares; phases and the project's own share add to all
           records; list price, the rates' source and date said / a cost partly unpriced says so
      S7   while the reader takes 20 s the overview answers within 2 s and both state-tool reads run;
           the reader is not run again while no transcript moves / one moved line runs it once, and no
           sooner than a minute after the last
      S8   a finished phase with no session here stands on the day of its last verdict and says so, an
           abandoned one before the marker, and none reads as free / one with a record shows its cost
      S9   choosing a lane block marks its cards and brings the first into view, choosing a card marks
           its blocks / a block no session touched marks none
      S11  the sessions route needs the key and says no-store; a failed reading is told by its exit
           code, its text going to the server's error stream alone; text as text; no control names
           starting; nothing but records written under the dashboard's folder
    Rows named HARNESS- check the fixtures and the instruments and pass whatever server runs; a row
    named <check>-case- needs the dashboard to pass; a <check>-control- row may pass without it.

    NOT COVERED: how a transcript becomes a record (scripts/test-dashboard-sessions.ps1 holds that);
    that the server opens no transcript, which is read in its source; the reader stopped after 600 s;
    a linked worktree's transcripts; that a redraw keeps the list's place and open details;
    browsers other than Edge; how the page looks beyond the rows L6, L7 and L8, the
    lanes' arrows among it (their count and ends are read, their drawing is not); the server's own search for
    keel-state.ps1 when -StateTool is not given; opening a browser without -NoBrowser; HEAD
    requests; what a real project shows, which is read in real use, not here.

    ISOLATION. USERPROFILE is a scratch home under the system temp directory for every wrapper call
    and for the server, and the suite refuses to run if the scratch root does not resolve inside it.
    HOME and GIT_CONFIG_GLOBAL point at scratch, GIT_CONFIG_NOSYSTEM is set, every GIT_ variable is
    cleared, and a fake gh.cmd sits first on PATH. KEEL_OUTWARD is 'block' while fixtures are built;
    it is set to 'allow' for the page's server (and the suite's own remote readings) only after a
    harness row has checked that every fixture's origin is a folder inside the scratch root. The suite never sets GIT_OPTIONAL_LOCKS or a git
    config variable for the server, so a server that does not stop its children's index refresh
    (git status's, by the locks; git diff's, by diff.autoRefreshIndex) fails C12 at the stale-stat
    window.

    THE STAND-IN. The server is given -StateTool <stand-in>, a script the suite writes in the
    scratch root: it appends one line per call (time, arguments) to a log there and calls the real
    wrapper in its own process, so the encoding the server's child sets is the one the wrapper
    writes with. The C7 and C8 counts are read from that log. A DECLARED coupling to the server's
    call shape: 'status -Path <root> -Report' with ' -Remote' for a remote reading. A second stand-in,
    given as -SessionReader, logs when each run of the session reader began and ended, waits or fails
    where a row needs it, and otherwise runs the reader beside the server under test.

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-dashboard.ps1
      ... -List                    every row, passing rows included
      ... -Only pages|list         the first three sessions, or the fourth, so that both can run at once
      ... -AgainstServer <path>    run against another keel-dashboard.ps1 laid out as the skill is
                                   (its web folder beside its wrappers folder); for a mutation pass.
                                   Human-invoked, not on the push path.

    Exit 0 = every row behaved. Exit 1 = at least one did not.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [switch]$List,
    [string]$AgainstServer = '',
    [ValidateSet('', 'pages', 'list')][string]$Only = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# A child powershell.exe analyses every module again when it starts unless the module analysis
# cache it reads was saved whole, and a child that exits soon after its lookups saves none or
# only part of it: about 24 seconds a start on GitHub's runner. So once per cache path, before any
# other child reads it, one child runs a few lookups and then waits 15 seconds, which saves the
# cache whole. The server's own children inherit the same path.
$script:DhModuleCacheWarmed = ''
function Initialize-ScratchModuleCache {
    if ($script:DhModuleCacheWarmed -eq $env:PSModuleAnalysisCachePath) { return }
    $script:DhModuleCacheWarmed = $env:PSModuleAnalysisCachePath
    New-Item -ItemType Directory -Path (Split-Path -Parent $env:PSModuleAnalysisCachePath) -Force | Out-Null
    & (Join-Path $PSHOME 'powershell.exe') -NoProfile -Command 'Get-Command Missing-CommandXyz -ErrorAction SilentlyContinue | Out-Null; ConvertTo-Json @{a=1} | Out-Null; Get-FileHash -Path $PSHOME\powershell.exe | Out-Null; Start-Sleep -Seconds 15' | Out-Null
}

# Every local in this file is Dh-prefixed: PowerShell variable names are case-insensitive, and a
# local whose name matches a param() name IS that parameter.
$DhRepoRoot = Split-Path -Parent $PSScriptRoot
$DhWrapper  = Join-Path $DhRepoRoot 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
$DhServer   = Join-Path $DhRepoRoot 'plugins\keel-surfaces\skills\keel-dashboard\wrappers\keel-dashboard.ps1'
if (-not [string]::IsNullOrWhiteSpace($AgainstServer)) {
    if (-not (Test-Path -LiteralPath $AgainstServer -PathType Leaf)) {
        [Console]::Error.WriteLine("test-dashboard: -AgainstServer '$AgainstServer' is not a file.")
        exit 1
    }
    $DhServer = (Resolve-Path -LiteralPath $AgainstServer).Path
}
$DhStaticMarker = 'kdstatic-5e1f0c2a'

$script:DhRows = @()
function Add-DhRow {
    param([string]$DhName, [bool]$DhOk, [string]$DhWhy)
    $script:DhRows += [pscustomobject]@{ Name = $DhName; Ok = $DhOk; Why = $DhWhy }
}

function Set-DhFile {
    param([string]$DhFile, [string]$DhText)
    $dhParent = Split-Path -Parent $DhFile
    if (-not (Test-Path -LiteralPath $dhParent)) { New-Item -ItemType Directory -Path $dhParent -Force | Out-Null }
    [System.IO.File]::WriteAllText($DhFile, $DhText, (New-Object System.Text.UTF8Encoding($false)))
}

# Windows PowerShell 5.1 passes an argument holding a double quote to a native program without
# escaping it, so the quote ends the argument early; written as \" it arrives whole.
function ConvertTo-DhNativeArg {
    param([string]$DhText)
    return $DhText.Replace('"', '\"')
}

# One wrapper call in its own powershell.exe, with USERPROFILE at the scratch home. The exit code
# decides, never the stream. -DhOutward sets KEEL_OUTWARD to 'allow' for this call only: the
# wrapper treats a state home under the temp folder as sandboxed and reads no remote without it.
# -DhUse runs another copy of the wrapper (an older keel); -DhAs runs it from another home, which
# is another machine, since the machine code is kept under the home.
function Invoke-DhK {
    param([string[]]$DhArgs, [switch]$DhOutward, [string]$DhUse = '', [string]$DhAs = '')
    $dhPrevProfile = $env:USERPROFILE
    $dhPrevOutward = $env:KEEL_OUTWARD
    $dhPrevPref = $ErrorActionPreference
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $(if ($DhAs) { $DhAs } else { $script:DhHome })
    $dhTool = $(if ($DhUse) { $DhUse } else { $script:DhWrapper })
    if ($DhOutward) { $env:KEEL_OUTWARD = 'allow' }
    $ErrorActionPreference = 'Continue'
    $dhOut = @()
    $dhCode = 0
    $dhPass = @($DhArgs | ForEach-Object { ConvertTo-DhNativeArg $_ })
    try {
        $dhOut = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $dhTool @dhPass 2>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { $_.ToString() }
        })
        $dhCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $dhPrevPref
        $env:USERPROFILE = $dhPrevProfile
        if ($null -eq $dhPrevOutward) { Remove-Item Env:\KEEL_OUTWARD -ErrorAction SilentlyContinue } else { $env:KEEL_OUTWARD = $dhPrevOutward }
    }
    return [pscustomobject]@{ Code = $dhCode; Text = (@($dhOut) -join "`n") }
}

function Assert-DhK {
    param([string[]]$DhArgs, [switch]$DhOutward, [string]$DhUse = '', [string]$DhAs = '')
    $dhR = Invoke-DhK $DhArgs -DhOutward:$DhOutward -DhUse $DhUse -DhAs $DhAs
    if ($dhR.Code -ne 0) { throw "fixture step '$($DhArgs -join ' ')' failed (exit $($dhR.Code)): $($dhR.Text)" }
    return $dhR
}

# A report as an object, read through the wrapper; $null when it does not parse.
function Get-DhReport {
    param([string]$DhRoot, [switch]$DhRemote)
    $dhA = @('status', '-Path', $DhRoot, '-Report')
    if ($DhRemote) { $dhA += '-Remote' }
    $dhR = Invoke-DhK $dhA -DhOutward:$DhRemote
    if ($dhR.Code -ne 0) { return $null }
    $dhJson = (@($dhR.Text -split "`n") | Where-Object { $_ -notmatch '^\s*$' }) -join "`n"
    try { return ($dhJson | ConvertFrom-Json) } catch { return $null }
}

function Invoke-DhGit {
    param([string]$DhDir, [string[]]$DhArgs)
    $dhPrevPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $dhOut = @(& git -C $DhDir @DhArgs 2>&1 | ForEach-Object { $_.ToString() })
        $dhCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $dhPrevPref }
    if ($dhCode -ne 0) { throw "git $($DhArgs -join ' ') failed in '$DhDir' (exit $dhCode): $($dhOut -join ' ')" }
    return (@($dhOut) -join "`n")
}

function New-DhRepo {
    param([string]$DhDir)
    New-Item -ItemType Directory -Path $DhDir -Force | Out-Null
    [void](Invoke-DhGit $DhDir @('init', '-q', '-b', 'main'))
    [void](Invoke-DhGit $DhDir @('config', 'user.name', 'Dashboard Suite'))
    [void](Invoke-DhGit $DhDir @('config', 'user.email', 'suite@example.invalid'))
    [void](Invoke-DhGit $DhDir @('config', 'core.autocrlf', 'false'))
    [void](Invoke-DhGit $DhDir @('config', 'pull.rebase', 'false'))
}

function Save-DhCommit {
    param([string]$DhDir, [string]$DhMessage)
    [void](Invoke-DhGit $DhDir @('add', '-A'))
    [void](Invoke-DhGit $DhDir @('commit', '-q', '-m', $DhMessage))
}

function Get-DhSha {
    param([byte[]]$DhBytes)
    $dhAlg = [System.Security.Cryptography.SHA256]::Create()
    try { return (-join ($dhAlg.ComputeHash($DhBytes) | ForEach-Object { $_.ToString('x2') })) }
    finally { $dhAlg.Dispose() }
}

# ---------------------------------------------------------------------------
# C12: snapshots, and the windows between the suite's own acts
# ---------------------------------------------------------------------------

# Every file under the watched folders: its length, write time and SHA-256.
function Get-DhSnap {
    $dhMap = @{}
    foreach ($dhDir in @($script:DhWatched)) {
        if (-not (Test-Path -LiteralPath $dhDir)) { continue }
        foreach ($dhF in @(Get-ChildItem -LiteralPath $dhDir -Recurse -File -Force -ErrorAction SilentlyContinue)) {
            # The session reader's records are its own to write, at any time; nothing else is.
            if ($dhF.FullName.StartsWith((Join-Path $script:DhHome '.keel\dashboard\sessions\'), [System.StringComparison]::OrdinalIgnoreCase)) { continue }
            # A file just written can be held open for a moment by another reader, a virus scanner
            # among them; it is read again before it is taken as unreadable.
            $dhSha = 'unreadable'
            for ($dhTry = 0; $dhTry -lt 10; $dhTry++) {
                try { $dhSha = Get-DhSha ([System.IO.File]::ReadAllBytes($dhF.FullName)); break } catch { Start-Sleep -Milliseconds 200 }
            }
            # The write time and length from the file itself: a directory listing can report the
            # times a file had before it was changed under another name (a hard link), so a later
            # listing would show a change no one made in that window.
            $dhFresh = New-Object System.IO.FileInfo($dhF.FullName)
            $dhFresh.Refresh()
            $dhLen = $(if ($dhFresh.Exists) { $dhFresh.Length } else { -1 })
            $dhMap[$dhF.FullName] = ('{0}:{1}:{2}' -f $dhLen, [System.IO.File]::GetLastWriteTimeUtc($dhF.FullName).Ticks, $dhSha)
        }
    }
    return $dhMap
}

function Compare-DhSnap {
    param($DhA, $DhB)
    $dhOut = @()
    foreach ($dhK in @($DhB.Keys)) {
        if (-not $DhA.ContainsKey($dhK)) { $dhOut += "new $dhK" }
        elseif ($DhA[$dhK] -ne $DhB[$dhK]) { $dhOut += "changed $dhK ($(($DhA[$dhK] -split ':')[0..1] -join ':'):$((($DhA[$dhK] -split ':')[2]).Substring(0, [Math]::Min(8, (($DhA[$dhK] -split ':')[2]).Length))) -> $(($DhB[$dhK] -split ':')[0..1] -join ':'):$((($DhB[$dhK] -split ':')[2]).Substring(0, [Math]::Min(8, (($DhB[$dhK] -split ':')[2]).Length))))" }
    }
    foreach ($dhK in @($DhA.Keys)) { if (-not $DhB.ContainsKey($dhK)) { $dhOut += "gone $dhK" } }
    return $dhOut
}

$script:DhLastSnap = $null
$script:DhLastAct = 'start'
$script:DhWindowFaults = @()
$script:DhWindowCount = 0

# Closes the window since the last act: anything that changed in it changed without the suite.
function Close-DhWindow {
    if ($null -eq $script:DhLastSnap) { return }
    $dhNow = Get-DhSnap
    $dhDiff = @(Compare-DhSnap $script:DhLastSnap $dhNow)
    $script:DhWindowCount++
    if ($dhDiff.Count -gt 0) { $script:DhWindowFaults += ("after '{0}': {1}" -f $script:DhLastAct, ($dhDiff -join '; ')) }
    # The next window starts from this snapshot, so no change falls between two windows.
    $script:DhLastSnap = $dhNow
}

# One act of the suite's own: what it changes is the suite's, not the server's. The time the act's
# body ended is kept, before the snapshot is taken, so a row timing what follows the act starts its
# clock at the write and not after the snapshot.
$script:DhActBodyDone = [DateTime]::MinValue
function Invoke-DhAct {
    param([string]$DhName, [scriptblock]$DhBody)
    Close-DhWindow
    $dhResult = & $DhBody
    $script:DhActBodyDone = [DateTime]::UtcNow
    $script:DhLastSnap = Get-DhSnap
    $script:DhLastAct = $DhName
    return $dhResult
}

# ---------------------------------------------------------------------------
# The server, HTTP and the stand-in's log
# ---------------------------------------------------------------------------

function Get-DhFreePort {
    param([int]$DhFrom, [int]$DhTo)
    for ($dhP = $DhFrom; $dhP -le $DhTo; $dhP++) {
        if ($script:DhUsedPorts -contains $dhP) { continue }
        if (@(Get-NetTCPConnection -LocalPort $dhP -ErrorAction SilentlyContinue).Count -eq 0) { $script:DhUsedPorts += $dhP; return $dhP }
    }
    throw "no free port between $DhFrom and $DhTo"
}
$script:DhUsedPorts = @()

function Start-DhServer {
    param([int]$DhPort, [switch]$DhOutward)
    $dhPrevProfile = $env:USERPROFILE
    $dhPrevOutward = $env:KEEL_OUTWARD
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $script:DhHome
    if ($DhOutward) { $env:KEEL_OUTWARD = 'allow' }
    Remove-Item Env:\GIT_OPTIONAL_LOCKS -ErrorAction SilentlyContinue
    try {
        $dhPsi = New-Object System.Diagnostics.ProcessStartInfo
        $dhPsi.FileName = Join-Path $PSHOME 'powershell.exe'
        $dhPsi.Arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Port {1} -NoBrowser -StateTool "{2}" -SessionReader "{3}"' -f $script:DhServer, $DhPort, $script:DhStandIn, $script:DhReaderStandIn)
        $dhPsi.UseShellExecute = $false
        $dhPsi.RedirectStandardOutput = $true
        $dhPsi.RedirectStandardError = $true
        $dhPsi.CreateNoWindow = $true
        $dhProc = [System.Diagnostics.Process]::Start($dhPsi)
    }
    finally {
        $env:USERPROFILE = $dhPrevProfile
        if ($null -eq $dhPrevOutward) { Remove-Item Env:\KEEL_OUTWARD -ErrorAction SilentlyContinue } else { $env:KEEL_OUTWARD = $dhPrevOutward }
    }
    $dhLineTask = $dhProc.StandardOutput.ReadLineAsync()
    $dhErrTask = $dhProc.StandardError.ReadToEndAsync()
    $dhLine = ''
    if ($dhLineTask.Wait(90000)) { $dhLine = [string]$dhLineTask.Result }
    $dhRestTask = $dhProc.StandardOutput.ReadToEndAsync()
    $dhKey = ''
    $dhUrl = ''
    if ($dhLine -match '(http://\S+)') { $dhUrl = $Matches[1] }
    if ($dhUrl -match '#k=([0-9a-f]{64})$') { $dhKey = $Matches[1] }
    return [pscustomobject]@{ Proc = $dhProc; Port = $DhPort; Line = $dhLine; Url = $dhUrl; Key = $dhKey; Base = "http://127.0.0.1:$DhPort"; Err = $dhErrTask; Rest = $dhRestTask }
}

function Stop-DhServer {
    param($DhSrv)
    if ($null -eq $DhSrv) { return }
    try { Stop-Process -Id $DhSrv.Proc.Id -Force -ErrorAction Stop } catch { }
    try { [void]$DhSrv.Proc.WaitForExit(20000) } catch { }
}

function Get-DhServerErr {
    param($DhSrv)
    try { if ($DhSrv.Err.Wait(2000)) { return [string]$DhSrv.Err.Result } } catch { }
    return ''
}

$script:DhSeen = @()

# One request with HttpWebRequest. Every response's headers are kept for the CORS rows. The body is
# untyped on purpose: a [string] parameter turns $null into '', and a GET with a body is refused.
function Invoke-DhHttp {
    param([string]$DhMethod, [string]$DhUrl, [hashtable]$DhHeaders = @{}, $DhBody = $null, [string]$DhType = '')
    $dhReq = [System.Net.HttpWebRequest]::Create($DhUrl)
    $dhReq.Method = $DhMethod
    $dhReq.Proxy = $null
    $dhReq.Timeout = 30000
    $dhReq.KeepAlive = $false
    foreach ($dhH in @($DhHeaders.Keys)) { $dhReq.Headers.Add($dhH, [string]$DhHeaders[$dhH]) }
    if ($DhType) { $dhReq.ContentType = $DhType }
    if ($null -ne $DhBody) {
        $dhBytes = [System.Text.Encoding]::UTF8.GetBytes($DhBody)
        $dhReq.ContentLength = $dhBytes.Length
        $dhS = $dhReq.GetRequestStream()
        try { $dhS.Write($dhBytes, 0, $dhBytes.Length) } finally { $dhS.Close() }
    }
    $dhRes = $null
    try { $dhRes = $dhReq.GetResponse() }
    catch [System.Net.WebException] {
        $dhRes = $_.Exception.Response
        if ($null -eq $dhRes) { return [pscustomobject]@{ Code = -1; Headers = @{}; Body = $_.Exception.Message } }
    }
    $dhHead = @{}
    foreach ($dhName in @($dhRes.Headers.AllKeys)) { $dhHead[$dhName] = [string]$dhRes.Headers[$dhName] }
    $dhReader = New-Object System.IO.StreamReader($dhRes.GetResponseStream(), [System.Text.Encoding]::UTF8)
    try { $dhText = $dhReader.ReadToEnd() } finally { $dhReader.Close(); $dhRes.Close() }
    $dhOut = [pscustomobject]@{ Code = [int]$dhRes.StatusCode; Headers = $dhHead; Body = $dhText; Url = $DhUrl; Method = $DhMethod }
    $script:DhSeen += $dhOut
    return $dhOut
}

function Get-DhHeader {
    param($DhResponse, [string]$DhName)
    foreach ($dhK in @($DhResponse.Headers.Keys)) { if ($dhK -ieq $DhName) { return [string]$DhResponse.Headers[$dhK] } }
    return $null
}

# The stand-in's log: one entry per call, its start time and its arguments.
function Get-DhCalls {
    $dhOut = @()
    if (-not (Test-Path -LiteralPath $script:DhCallLog)) { return $dhOut }
    foreach ($dhL in @(Get-Content -LiteralPath $script:DhCallLog -Encoding UTF8)) {
        $dhParts = $dhL -split "`t", 2
        if ($dhParts.Count -ne 2) { continue }
        $dhOut += [pscustomobject]@{ At = [DateTime]::Parse($dhParts[0], $null, [System.Globalization.DateTimeStyles]::RoundtripKind).ToUniversalTime(); Args = $dhParts[1] }
    }
    return $dhOut
}

# Calls of 'status -Report' for one fixture root: remote ones or local ones, from a time on.
function Get-DhCallCount {
    param([string]$DhRoot, [bool]$DhRemote, [datetime]$DhSince = [DateTime]::MinValue, [datetime]$DhUntil = [DateTime]::MaxValue)
    $dhN = 0
    foreach ($dhC in @(Get-DhCalls)) {
        if ($dhC.At -lt $DhSince -or $dhC.At -gt $DhUntil) { continue }
        $dhA = ' ' + $dhC.Args + ' '
        if (-not $dhA.StartsWith(' status ')) { continue }
        if (-not $dhA.Contains(" -Path $DhRoot ")) { continue }
        if (-not $dhA.Contains(' -Report ')) { continue }
        if ($dhA.Contains(' -Remote ') -ne $DhRemote) { continue }
        $dhN++
    }
    return $dhN
}

function Get-DhLastRemoteStart {
    param([string]$DhRoot)
    $dhLast = [DateTime]::MinValue
    foreach ($dhC in @(Get-DhCalls)) {
        $dhA = ' ' + $dhC.Args + ' '
        if ($dhA.StartsWith(' status ') -and $dhA.Contains(" -Path $DhRoot ") -and $dhA.Contains(' -Remote ') -and $dhC.At -gt $dhLast) { $dhLast = $dhC.At }
    }
    return $dhLast
}

function Wait-DhUntil {
    param([scriptblock]$DhTest, [int]$DhSeconds, [int]$DhStepMs = 500)
    $dhEnd = [DateTime]::UtcNow.AddSeconds($DhSeconds)
    while ([DateTime]::UtcNow -lt $dhEnd) {
        if (& $DhTest) { return $true }
        Start-Sleep -Milliseconds $DhStepMs
    }
    return [bool](& $DhTest)
}

# ---------------------------------------------------------------------------
# Headless Edge over the DevTools protocol
# ---------------------------------------------------------------------------

function Find-DhEdge {
    foreach ($dhBase in @(${env:ProgramFiles(x86)}, $env:ProgramFiles)) {
        if ([string]::IsNullOrWhiteSpace($dhBase)) { continue }
        $dhExe = Join-Path $dhBase 'Microsoft\Edge\Application\msedge.exe'
        if (Test-Path -LiteralPath $dhExe -PathType Leaf) { return $dhExe }
    }
    return ''
}

function Get-DhJson {
    param([string]$DhUrl, [string]$DhMethod = 'GET')
    $dhR = Invoke-DhHttp $DhMethod $DhUrl
    if ($dhR.Code -ne 200) { throw "DevTools $DhMethod $DhUrl answered $($dhR.Code): $($dhR.Body)" }
    return ($dhR.Body | ConvertFrom-Json)
}

function Start-DhEdge {
    param([string]$DhExe, [string]$DhProfileName = 'edge-profile', [int]$DhLow = 48100, [int]$DhHigh = 48199)
    $dhPort = Get-DhFreePort $DhLow $DhHigh
    $dhProfile = Join-Path $script:DhRoot $DhProfileName
    New-Item -ItemType Directory -Path $dhProfile -Force | Out-Null
    $dhArgs = @('--headless=new', "--remote-debugging-port=$dhPort", "--user-data-dir=`"$dhProfile`"", '--no-first-run',
                '--no-default-browser-check', '--disable-gpu', '--disable-extensions', '--disable-sync', 'about:blank')
    $dhProc = Start-Process -FilePath $DhExe -ArgumentList $dhArgs -PassThru -WindowStyle Hidden
    $dhVer = $null
    for ($dhI = 0; $dhI -lt 120; $dhI++) {
        Start-Sleep -Milliseconds 250
        try { $dhVer = Get-DhJson "http://127.0.0.1:$dhPort/json/version"; break } catch { $dhVer = $null }
    }
    if ($null -eq $dhVer) { throw "Edge's DevTools endpoint did not answer on port $dhPort in 30 s" }
    # A new tab, not the first: the first tab sometimes runs no animation frame at all.
    $dhTab = Get-DhJson "http://127.0.0.1:$dhPort/json/new?about:blank" 'PUT'
    $dhWs = New-Object System.Net.WebSockets.ClientWebSocket
    if (-not $dhWs.ConnectAsync([Uri]$dhTab.webSocketDebuggerUrl, [Threading.CancellationToken]::None).Wait(15000)) { throw 'could not connect to the Edge tab' }
    return [pscustomobject]@{ Proc = $dhProc; Port = $dhPort; Profile = $dhProfile; Ws = $dhWs; BrowserWs = [string]$dhVer.webSocketDebuggerUrl; NextId = 1 }
}

function Send-DhWs {
    param($DhSocket, [string]$DhText)
    $dhBytes = [System.Text.Encoding]::UTF8.GetBytes($DhText)
    $dhSeg = New-Object 'System.ArraySegment[byte]' (,$dhBytes)
    if (-not $DhSocket.SendAsync($dhSeg, [System.Net.WebSockets.WebSocketMessageType]::Text, $true, [Threading.CancellationToken]::None).Wait(15000)) { throw 'a DevTools send timed out' }
}

function Receive-DhWs {
    param($DhSocket)
    $dhBuf = New-Object byte[] 65536
    $dhMs = New-Object System.IO.MemoryStream
    do {
        $dhSeg = New-Object 'System.ArraySegment[byte]' (,$dhBuf)
        $dhTask = $DhSocket.ReceiveAsync($dhSeg, [Threading.CancellationToken]::None)
        if (-not $dhTask.Wait(30000)) { throw 'a DevTools receive timed out' }
        $dhMs.Write($dhBuf, 0, $dhTask.Result.Count)
    } while (-not $dhTask.Result.EndOfMessage)
    return [System.Text.Encoding]::UTF8.GetString($dhMs.ToArray())
}

function Invoke-DhCdp {
    param($DhEdge, [string]$DhMethod, [hashtable]$DhParams = @{})
    $dhId = $DhEdge.NextId
    $DhEdge.NextId = $dhId + 1
    Send-DhWs $DhEdge.Ws (ConvertTo-Json -InputObject ([ordered]@{ id = $dhId; method = $DhMethod; params = $DhParams }) -Depth 6 -Compress)
    for ($dhI = 0; $dhI -lt 500; $dhI++) {
        $dhMsg = Receive-DhWs $DhEdge.Ws | ConvertFrom-Json
        if ($null -ne $dhMsg.PSObject.Properties['id'] -and $dhMsg.id -eq $dhId) { return $dhMsg }
    }
    throw "no DevTools answer to $DhMethod"
}

# Evaluates an expression that returns a JSON string, and returns it parsed. -DhConsole lets the
# expression use the console's own functions, getEventListeners among them.
function Invoke-DhJs {
    param($DhEdge, [string]$DhExpr, [switch]$DhConsole)
    $dhR = Invoke-DhCdp $DhEdge 'Runtime.evaluate' @{ expression = $DhExpr; returnByValue = $true; includeCommandLineAPI = [bool]$DhConsole }
    $dhRes = $dhR.result.result
    if ($null -eq $dhRes.PSObject.Properties['value']) { throw "the page expression returned no value: $($dhR | ConvertTo-Json -Compress -Depth 6)" }
    return ($dhRes.value | ConvertFrom-Json)
}

$DhPageExpr = @'
JSON.stringify({
  menu: Array.prototype.map.call(document.querySelectorAll('#menu li.project'), function (li) {
    return { p: li.getAttribute('data-project'), open: li.getAttribute('data-open'), missing: li.getAttribute('data-missing'),
             q: li.getAttribute('data-quarantine'), count: li.getAttribute('data-count'), updated: li.getAttribute('data-updated'),
             local: li.getAttribute('data-local-read'), remote: li.getAttribute('data-remote-read'), text: li.textContent };
  }),
  home: Array.prototype.map.call(document.querySelectorAll('#home-list li.entry'), function (li) {
    var l = li.querySelector('.lines'); var r = li.querySelector('.read-at');
    return { p: li.getAttribute('data-project'), kind: li.getAttribute('data-kind'), remote: li.getAttribute('data-remote'),
             phase: li.getAttribute('data-phase') || '', text: l ? l.textContent : '', readAt: r ? r.textContent : '' };
  }),
  probe: document.querySelector('#dashprobe') === null ? 'none' : 'found',
  made: document.querySelector('#home-list') === null ? 'none' : 'found',
  status: (document.getElementById('status') || { textContent: '' }).textContent
})
'@

function Get-DhPage { param($DhEdge) return (Invoke-DhJs $DhEdge $DhPageExpr) }

function Get-DhMenuRow {
    param($DhPage, [string]$DhName)
    foreach ($dhM in @($DhPage.menu)) { if ($dhM.p -eq $DhName) { return $dhM } }
    return $null
}

function Get-DhHomeOf {
    param($DhPage, [string]$DhName)
    return @(@($DhPage.home) | Where-Object { $_.p -eq $DhName })
}

function Stop-DhEdge {
    param($DhEdge)
    if ($null -eq $DhEdge) { return }
    # Closed through the protocol first, so the browser writes its cache out as it would on a
    # normal close; then every process holding the profile is stopped.
    try {
        $dhB = New-Object System.Net.WebSockets.ClientWebSocket
        if ($dhB.ConnectAsync([Uri]$DhEdge.BrowserWs, [Threading.CancellationToken]::None).Wait(10000)) {
            Send-DhWs $dhB '{"id":1,"method":"Browser.close"}'
        }
    } catch { }
    Start-Sleep -Seconds 3
    try { $DhEdge.Ws.Dispose() } catch { }
    for ($dhI = 0; $dhI -lt 3; $dhI++) {
        $dhKids = @(Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" -ErrorAction SilentlyContinue | Where-Object { $null -ne $_.CommandLine -and $_.CommandLine.Contains($DhEdge.Profile) })
        if ($dhKids.Count -eq 0) { break }
        foreach ($dhK in $dhKids) { try { Stop-Process -Id $dhK.ProcessId -Force -ErrorAction Stop } catch { } }
        Start-Sleep -Seconds 1
    }
}

# How many files under a folder hold a marker, read as bytes.
function Get-DhMarkerFileCount {
    param([string]$DhDir, [string]$DhMarker)
    if (-not (Test-Path -LiteralPath $DhDir)) { return -1 }
    $dhLatin = [System.Text.Encoding]::GetEncoding(28591)
    $dhN = 0
    foreach ($dhF in @(Get-ChildItem -LiteralPath $DhDir -Recurse -File -Force -ErrorAction SilentlyContinue)) {
        try { $dhText = $dhLatin.GetString([System.IO.File]::ReadAllBytes($dhF.FullName)) } catch { continue }
        if ($dhText.Contains($DhMarker)) { $dhN++ }
    }
    return $dhN
}

# ---------------------------------------------------------------------------
# The project page: its fixtures, what the page shows, and what it should show
# ---------------------------------------------------------------------------

# The wrapper at an older tag, extracted into the scratch root; $null when it cannot be. With the
# current wrapper a project's first add-workstream places it, and every later one too, so a project
# with no order can only be made by an older keel adding its first workstream.
function Get-DhRefWrapper {
    param([string]$DhRef)
    $dhDir = Join-Path $script:DhRoot ('ref-' + ($DhRef -replace '[^A-Za-z0-9.]', '-'))
    New-Item -ItemType Directory -Path $dhDir -Force | Out-Null
    $dhTar = $dhDir + '.tar'
    try { [void](Invoke-DhGit $DhRepoRoot @('archive', '--format=tar', '-o', $dhTar, $DhRef, 'plugins/keel-workflow')) } catch { return $null }
    $dhPrevPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        # The Windows tar, by its path: Git's own tar reads 'C:' in a path as a remote host.
        & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $dhTar -C $dhDir 2>&1 | Out-Null
        $dhCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $dhPrevPref }
    $dhW = Join-Path $dhDir 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
    if ($dhCode -ne 0 -or -not (Test-Path -LiteralPath $dhW -PathType Leaf)) { return $null }
    return $dhW
}

# The person id whose file in a shared project lists the machine of a home.
function Get-DhPersonOf {
    param([string]$DhDir, [string]$DhOfHome)
    $dhCode = ([System.IO.File]::ReadAllText((Join-Path $DhOfHome '.keel\machine-code.txt'))).Trim()
    foreach ($dhF in @(Get-ChildItem -LiteralPath (Join-Path $DhDir 'progress\people') -Filter '*.json')) {
        $dhP = [System.IO.File]::ReadAllText($dhF.FullName) | ConvertFrom-Json
        if (@($dhP.machines) -contains $dhCode) { return [string]$dhP.id }
    }
    return ''
}

# A property of a parsed JSON object, or a default when the object or the property is absent.
function Get-DhProp {
    param($DhObj, [string]$DhName, $DhDefault = '')
    if ($null -eq $DhObj) { return $DhDefault }
    $dhP = $DhObj.PSObject.Properties[$DhName]
    if ($null -eq $dhP -or $null -eq $dhP.Value) { return $DhDefault }
    return $dhP.Value
}

# The folder a project's report names for a phase.
function Get-DhFolderOf {
    param([string]$DhDir, [string]$DhPhase)
    $dhRep = Get-DhReport $DhDir
    return [string](Get-DhProp (Get-DhProp $dhRep 'folders' $null) $DhPhase '')
}

# A phase delivered through all eight gates, its artifacts written as each gate requires.
function Complete-DhPhase {
    param([string]$DhDir, [string]$DhPhase, [string]$DhEnact = 'N/A')
    $dhFolder = Get-DhFolderOf $DhDir $DhPhase
    if ($dhFolder -eq '') { throw "the report of '$DhDir' names no folder for $DhPhase" }
    $dhN = "`n"
    Set-DhFile (Join-Path $dhFolder 'grounding.md') "Measured: fixture$dhN${dhN}Not read: nothing else$dhN"
    Set-DhFile (Join-Path $dhFolder 'investigation.md') "Positive control: fixture$dhN"
    if (-not (Test-Path -LiteralPath (Join-Path $dhFolder 'plan.md'))) { Set-DhFile (Join-Path $dhFolder 'plan.md') "## Changes$dhN$dhN- the fixture file$dhN" }
    Set-DhFile (Join-Path $dhFolder 'act-log.md') "Done by: claude${dhN}Done on: 2026-01-01${dhN}Produced: the fixture file$dhN"
    Set-DhFile (Join-Path $dhFolder 'verify-report.md') "| $DhPhase-C1 | PASS | run-by: agent |$dhN${dhN}Positive control: fixture$dhN"
    if ($DhEnact -eq 'DONE') { Set-DhFile (Join-Path $dhFolder 'enact-record.md') "Reversible: full${dhN}Observable: yes$dhN" }
    Set-DhFile (Join-Path $dhFolder 'delivery-record.md') "# $($DhPhase.ToUpper()) delivered$dhN${dhN}Docs impact: none$dhN${dhN}Remaining phases: unchanged$dhN"
    $dhVerdict = [ordered]@{ ground = 'DONE'; investigate = 'DONE'; plan = 'APPROVED'; implement = 'DONE'; verify = 'PASS'; human = 'APPROVED'; enact = $DhEnact; record = 'DONE' }
    foreach ($dhG in @($dhVerdict.Keys)) {
        $dhAnswers = $(if ($dhG -eq 'enact' -and $DhEnact -eq 'DONE') { @('-Reversible', 'full', '-Observable', 'yes') } else { @() })
        [void](Assert-DhK (@('record-verdict', '-Path', $DhDir, '-Phase', $DhPhase, '-Gate', $dhG, '-Verdict', $dhVerdict[$dhG]) + $dhAnswers))
    }
}

# The three project-page fixtures. freason: one person, no git, no order (its first workstream added
# by the older keel), a tie, a need, a phase with no run order, a wait, a prompt and a plan.md.
# fplan: shared, two persons on two machines (two homes) with clones of one bare origin, ordered with
# one workstream left out, an epic holding a planning workstream, a re-plan holding its workstream,
# a workstream need, a hand-over, and two phases sharing a run order after a merge. fnoone: shared,
# two persons, and this machine taken off its own, so it is registered as no one.
function New-DhPageFixtures {
    param([string]$DhMarker)
    $dhOut = [ordered]@{}
    $dhOld = $script:DhOldWrapper
    $dhHomeB = $script:DhHomeB

    # --- freason
    $dhR = Join-Path $script:DhRoot 'fx\freason'
    New-Item -ItemType Directory -Path $dhR -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $dhR, '-Title', 'reasons fixture', '-NoGit'))
    [void](Assert-DhK @('add-goal', '-Path', $dhR, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhR, '-Id', 'W1', '-Title', 'first work', '-Parent', 'root', '-Goals', 'G1') -DhUse $dhOld)
    Set-DhFile (Join-Path $dhR 'plan\prompts\W1.1-prompt.md') "# prompt of W1.1`n`nkdpromptone $DhMarker`n"
    [void](Assert-DhK @('add-phase', '-Path', $dhR, '-Phase', 'W1.1', '-Scope', "$DhMarker first phase: and the rest", '-Actor', 'agent', '-RunOrder', '1', '-PromptPath', 'plan/prompts/W1.1-prompt.md'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhR, '-Id', 'W2', '-Title', 'second work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhR, '-Phase', 'W2.1', '-Scope', 'tied phase', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhR, '-Phase', 'W2.2', '-Scope', 'needing phase', '-Actor', 'agent', '-RunOrder', '2', '-Needs', 'W2.1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhR, '-Phase', 'W2.3', '-Scope', 'phase with no run order', '-Actor', 'self'))
    [void](Assert-DhK @('add-phase', '-Path', $dhR, '-Phase', 'W2.4', '-Scope', 'waiting phase', '-Actor', 'external', '-RunOrder', '3'))
    [void](Assert-DhK @('set-waiting', '-Path', $dhR, '-Phase', 'W2.4', '-WaitingOn', 'a third party', '-ReviewOn', '2099-01-01'))
    $dhFolder = Get-DhFolderOf $dhR 'W1.1'
    if ($dhFolder -eq '') { throw 'freason: the report names no folder for W1.1' }
    Set-DhFile (Join-Path $dhFolder 'plan.md') "## Changes`n`n- kdplanone $DhMarker`n"
    $dhOut.Reason = $dhR

    # --- fplan, clone A, made from this suite's home
    $dhA = Join-Path $script:DhRoot 'fx\fplan'
    $dhB = Join-Path $script:DhRoot 'fx\fplan-b'
    $dhO = Join-Path $script:DhRoot 'fx\fplan-origin.git'
    [void](Invoke-DhGit $script:DhRoot @('init', '-q', '--bare', '-b', 'main', $dhO))
    New-DhRepo $dhA
    [void](Assert-DhK @('init-project', '-Path', $dhA, '-Title', 'plan fixture'))
    [void](Assert-DhK @('add-goal', '-Path', $dhA, '-Id', 'G1', '-Text', 'the claimed goal'))
    [void](Assert-DhK @('add-goal', '-Path', $dhA, '-Id', 'G2', '-Text', 'the goal nothing claims'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhA, '-Id', 'W1', '-Title', 'first work', '-Parent', 'root', '-Goals', 'G1') -DhUse $dhOld)
    Set-DhFile (Join-Path $dhA 'plan\prompts\W1.1-prompt.md') "# prompt of W1.1`n`nkdpromptshared`n"
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W1.1', '-Scope', 'build it: the first part', '-Actor', 'agent', '-RunOrder', '1', '-PromptPath', 'plan/prompts/W1.1-prompt.md'))
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W1.2', '-Scope', 'check it by hand', '-Actor', 'self', '-RunOrder', '2', '-Needs', 'W1.1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W1.3', '-Kind', 'replan', '-Scope', 'Re-plan W1', '-Actor', 'agent', '-RunOrder', '3'))
    [void](Assert-DhK @('add-epic', '-Path', $dhA, '-Id', 'E1', '-Title', 'an epic', '-Groups', 'the planning of later work', '-Parent', 'root'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhA, '-Id', 'W2', '-Title', 'plan the epic', '-Parent', 'E1', '-Kind', 'planning'))
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W2.1', '-Kind', 'plan', '-Scope', 'decompose the epic', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhA, '-Id', 'W3', '-Title', 'third work', '-Parent', 'root', '-Goals', 'G1', '-Needs', 'W1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W3.1', '-Scope', 'third phase', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhA, '-Id', 'W4', '-Title', 'left out of the order', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W4.1', '-Scope', 'a delivery from outside', '-Actor', 'external', '-RunOrder', '1'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhA, '-Id', 'W5', '-Title', 'fifth work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('order', '-Path', $dhA, '-Set', 'W1,W2,W3,W5'))
    Save-DhCommit $dhA 'project'
    [void](Invoke-DhGit $dhA @('remote', 'add', 'origin', $dhO))
    [void](Assert-DhK @('share-progress', '-Path', $dhA))
    Save-DhCommit $dhA 'shared'
    $dhFolder = Get-DhFolderOf $dhA 'W1.1'
    if ($dhFolder -eq '') { throw 'fplan: the report names no folder for W1.1' }
    Set-DhFile (Join-Path $dhFolder 'plan.md') "## Changes`n`n- kdplanshared`n"
    Save-DhCommit $dhA 'plan of W1.1'
    [void](Invoke-DhGit $dhA @('push', '-q', '-u', 'origin', 'main'))

    # --- clone B: a second person on a second machine, which is a second home
    # Without hard links: a local clone otherwise shares the origin's object files, and git resetting
    # an object's write time in the clone changes the origin's file under another name.
    [void](Invoke-DhGit $script:DhRoot @('clone', '-q', '--no-hardlinks', $dhO, $dhB))
    foreach ($dhC in @(@('user.name', 'Person Bee'), @('user.email', 'bee@example.invalid'), @('core.autocrlf', 'false'), @('pull.rebase', 'false'))) { [void](Invoke-DhGit $dhB @('config', $dhC[0], $dhC[1])) }
    [void](Assert-DhK @('join', '-Path', $dhB) -DhAs $dhHomeB)
    Save-DhCommit $dhB 'join'
    [void](Invoke-DhGit $dhB @('push', '-q', 'origin', 'main'))
    [void](Invoke-DhGit $dhA @('pull', '-q', '--no-edit', 'origin', 'main'))
    $dhPidA = Get-DhPersonOf $dhA $script:DhHome
    $dhPidB = Get-DhPersonOf $dhA $dhHomeB
    if ($dhPidA -eq '' -or $dhPidB -eq '') { throw "fplan: person ids not found (A [$dhPidA], B [$dhPidB])" }

    # A gives two phases to B and hands a started one over; A and B each add a phase at run order 1
    # of W5, which neither copy refuses alone, and A's pull merges them.
    [void](Assert-DhK @('revise-phase', '-Path', $dhA, '-Phase', 'W1.2', '-Owner', $dhPidB))
    [void](Assert-DhK @('revise-phase', '-Path', $dhA, '-Phase', 'W2.1', '-Owner', $dhPidB))
    [void](Assert-DhK @('set-stage', '-Path', $dhA, '-Phase', 'W3.1', '-Stage', 'grounding'))
    [void](Assert-DhK @('hand-over', '-Path', $dhA, '-Phase', 'W3.1', '-To', $dhPidB, '-Detail', 'fixture'))
    [void](Assert-DhK @('add-phase', '-Path', $dhA, '-Phase', 'W5.1', '-Scope', 'fifth, from A', '-Actor', 'agent', '-RunOrder', '1'))
    Save-DhCommit $dhA 'A work'
    [void](Assert-DhK @('add-phase', '-Path', $dhB, '-Phase', 'W5.2', '-Scope', 'fifth, from B', '-Actor', 'agent', '-RunOrder', '1') -DhAs $dhHomeB)
    Save-DhCommit $dhB 'B work'
    [void](Invoke-DhGit $dhB @('push', '-q', 'origin', 'main'))
    [void](Invoke-DhGit $dhA @('pull', '-q', '--no-edit', 'origin', 'main'))
    $dhOut.Plan = $dhA
    $dhOut.PlanB = $dhB
    $dhOut.Origin = $dhO
    $dhOut.PidA = $dhPidA
    $dhOut.PidB = $dhPidB

    # --- fnoone
    $dhN = Join-Path $script:DhRoot 'fx\fnoone'
    New-DhRepo $dhN
    [void](Assert-DhK @('init-project', '-Path', $dhN, '-Title', 'no one fixture'))
    [void](Assert-DhK @('add-goal', '-Path', $dhN, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhN, '-Id', 'W1', '-Title', 'some work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhN, '-Phase', 'W1.1', '-Scope', 'a phase', '-Actor', 'agent', '-RunOrder', '1'))
    Save-DhCommit $dhN 'project'
    [void](Assert-DhK @('share-progress', '-Path', $dhN))
    Save-DhCommit $dhN 'shared'
    [void](Invoke-DhGit $dhN @('config', 'user.name', 'Person Bee'))
    [void](Assert-DhK @('join', '-Path', $dhN) -DhAs $dhHomeB)
    [void](Invoke-DhGit $dhN @('config', 'user.name', 'Dashboard Suite'))
    $dhNa = Get-DhPersonOf $dhN $script:DhHome
    if ($dhNa -eq '') { throw 'fnoone: the person of this machine was not found' }
    [void](Assert-DhK @('join', '-Path', $dhN, '-As', $dhNa, '-Clear'))
    Save-DhCommit $dhN 'joined and cleared'
    $dhOut.NoOne = $dhN

    # --- a file in the quarantine folder, which the document route must never serve
    $dhOut.Secret = Join-Path $script:DhHome '.keel\quarantine\fquar\secret.md'
    Set-DhFile $dhOut.Secret "kdquarsecret`n"
    return [pscustomobject]$dhOut
}

# The project view as the page shows it.
$DhProjExpr = @'
JSON.stringify((function () {
  function txt(e) { return e ? e.textContent : ''; }
  function attr(e, a) { return e ? (e.getAttribute(a) || '') : ''; }
  function all(sel, f) { return Array.prototype.map.call(document.querySelectorAll(sel), f); }
  var proj = document.getElementById('project');
  var panel = document.getElementById('panel');
  var pp = document.getElementById('panel-prompt');
  var pl = document.getElementById('panel-plan');
  return {
    shown: !!proj && !proj.hidden,
    name: txt(document.getElementById('project-name')),
    attention: all('#project-attention li.entry', function (li) { return { kind: attr(li, 'data-kind'), text: txt(li.querySelector('.lines')) }; }),
    next: all('#next-items li', function (li) { return { cls: li.className, id: attr(li, 'data-id'), person: attr(li, 'data-person'), text: li.textContent }; }),
    notRegistered: document.getElementById('not-registered') !== null,
    me: txt(document.getElementById('me')),
    goals: all('#tree li.goal', function (li) { return { id: attr(li, 'data-goal'), claimed: attr(li, 'data-claimed-by') }; }),
    nodes: all('#plan li.node', function (li) {
      var up = li.parentElement ? li.parentElement.closest('li.node') : null;
      return { id: attr(li, 'data-node'), role: attr(li, 'data-role'), parent: up ? attr(up, 'data-node') : '' };
    }),
    phases: all('#tree li.phase', function (li) {
      var ws = li.closest('li.node');
      return { id: attr(li, 'data-phase'), where: li.closest('#unplaced') ? 'apart' : 'plan', ws: ws ? attr(ws, 'data-node') : '',
               stage: attr(li, 'data-stage'), kind: attr(li, 'data-kind'), owner: attr(li, 'data-owner'),
               short: txt(li.querySelector('.short')), badge: txt(li.querySelector('.badge-kind')),
               gates: Array.prototype.map.call(li.querySelectorAll('.gate'), function (g) { return attr(g, 'data-gate') + '=' + attr(g, 'data-verdict'); }),
               ownerText: txt(li.querySelector('.owner')), handed: txt(li.querySelector('.handed')), cont: txt(li.querySelector('.continues')),
               finished: attr(li, 'data-finished'), yourNext: attr(li, 'data-your-next'), nextOf: attr(li, 'data-next-of'),
               reasons: Array.prototype.map.call(li.querySelectorAll('.reason'), function (r) { return attr(r, 'data-reason'); }) };
    }),
    yourNext: all('#tree [data-your-next]', function (e) { return attr(e, 'data-phase') || attr(e, 'data-node'); }),
    lanes: all('#lanes div.lane', function (l) {
      return { ws: attr(l, 'data-ws'), blocks: Array.prototype.map.call(l.querySelectorAll('div.block'), function (b) {
        return { id: attr(b, 'data-phase'), actor: attr(b, 'data-actor'), actorText: txt(b.querySelector('.actor')), held: attr(b, 'data-held'), title: b.title };
      }) };
    }),
    arrows: all('#lanes path.arrow', function (p) { return { type: attr(p, 'data-type'), from: attr(p, 'data-from'), to: attr(p, 'data-to'), missing: attr(p, 'data-missing') }; }),
    panel: { hidden: panel ? panel.hidden : true, phase: attr(panel, 'data-phase'), scope: txt(document.getElementById('panel-scope')),
             prompt: txt(pp), promptPhase: attr(pp, 'data-phase'), promptExists: attr(pp, 'data-exists'),
             plan: txt(pl), planPhase: attr(pl, 'data-phase'), planExists: attr(pl, 'data-exists') },
    probe: document.querySelector('#dashprobe') === null ? 'none' : 'found',
    tree: document.querySelector('#tree') === null ? 'none' : 'found',
    url: window.location.href
  };
})())
'@

# Every element the operator could start something from: a control, an element with a pointer or key
# listener of its own, or one carrying an action attribute, whose text names starting.
$DhStartExpr = @'
JSON.stringify((function () {
  var hits = []; var els = document.querySelectorAll('*'); var kinds = ['click', 'mousedown', 'mouseup', 'pointerdown', 'pointerup', 'keydown'];
  for (var i = 0; i < els.length; i++) {
    var e = els[i];
    var live = e.matches('button, a, input, select, summary, [role="button"], [tabindex]');
    if (!live) { var l = getEventListeners(e); for (var k = 0; k < kinds.length; k++) { if (l[kinds[k]] && l[kinds[k]].length) { live = true; } } }
    if (live) {
      var t = (e.textContent || '') + ' ' + (e.value || '') + ' ' + (e.getAttribute('title') || '') + ' ' + (e.getAttribute('aria-label') || '');
      if (/\bstart\b/i.test(t)) { hits.push(e.tagName + (e.id ? '#' + e.id : '') + ': ' + t.replace(/\s+/g, ' ').substring(0, 60)); }
    }
    if (e.hasAttribute('data-action')) { hits.push(e.tagName + '[data-action]'); }
  }
  return { hits: hits, scanned: els.length };
})())
'@

function Get-DhProj { param($DhEdge) return (Invoke-DhJs $DhEdge $DhProjExpr) }

function Set-DhRoute {
    param($DhEdge, [string]$DhHash)
    [void](Invoke-DhJs $DhEdge ("(function(){ window.location.hash = '" + $DhHash + "'; return JSON.stringify('ok'); })()"))
}

# The short name the page gives a phase: its scope up to the first ':', ';' or ' - ', at most 60.
function Get-DhShort {
    param([string]$DhScope)
    $dhCut = $DhScope.Length
    foreach ($dhSep in @(':', ';', ' - ')) {
        $dhI = $DhScope.IndexOf($dhSep)
        if ($dhI -gt 0 -and $dhI -lt $dhCut) { $dhCut = $dhI }
    }
    $dhS = $DhScope.Substring(0, $dhCut).Trim()
    if ($dhS.Length -gt 60) { $dhS = $dhS.Substring(0, 57) + '...' }
    return $dhS
}

# The ids of a list of needs, each a string or an object holding 'id'.
function Get-DhIdList {
    param($DhList)
    $dhOut = @()
    foreach ($dhX in @($DhList)) {
        if ($null -eq $dhX) { continue }
        if ($dhX -is [string]) { if ($dhX -ne '') { $dhOut += $dhX } }
        else { $dhI = [string](Get-DhProp $dhX 'id' ''); if ($dhI -ne '') { $dhOut += $dhI } }
    }
    return $dhOut
}

# An entry list as a sorted multiset of 'kind|text', for comparing the page with a report.
function Get-DhEntryBag {
    param($DhEntries, [switch]$DhFromReport)
    $dhOut = @()
    foreach ($dhE in @($DhEntries)) {
        if ($null -eq $dhE) { continue }
        if ($DhFromReport) { $dhOut += ('{0}|{1}' -f $dhE.kind, (@($dhE.lines) -join "`n")) }
        else { $dhOut += ('{0}|{1}' -f $dhE.kind, $dhE.text) }
    }
    return (@($dhOut | Sort-Object) -join ' || ')
}

# What one phase line should show, from a report: its stored phase, the persons and who this is.
function Get-DhWantPhase {
    param($DhRep, $DhPh)
    $dhKind = [string](Get-DhProp $DhPh 'kind' '')
    $dhGates = Get-DhProp $DhPh 'gates' $null
    $dhG = @()
    foreach ($dhN in @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')) {
        $dhG += ($dhN + '=' + [string](Get-DhProp (Get-DhProp $dhGates $dhN $null) 'verdict' ''))
    }
    $dhOwner = [string](Get-DhProp $DhPh 'owner' '')
    $dhOwnerText = ''
    if ([bool](Get-DhProp $DhRep 'shared' $false) -and $dhOwner -ne '') {
        $dhName = $dhOwner
        foreach ($dhP in @(Get-DhProp $DhRep 'people' @())) { if ($null -ne $dhP -and [string]$dhP.id -eq $dhOwner -and [string]$dhP.name -ne '') { $dhName = [string]$dhP.name } }
        $dhMe = Get-DhProp $DhRep 'me' $null
        if ($null -ne $dhMe -and [string]$dhMe.id -eq $dhOwner) { $dhName += ' (you)' }
        $dhOwnerText = 'owned by ' + $dhName
    }
    return [pscustomobject]@{
        id = [string]$DhPh.id; ws = [string](Get-DhProp $DhPh 'ws' ''); stage = [string](Get-DhProp $DhPh 'stage' '')
        kind = $(if ($dhKind -eq '') { 'deliver' } else { $dhKind })
        badge = $(if ($dhKind -eq 'plan') { 'plan' } elseif ($dhKind -eq 'replan') { 're-plan' } else { '' })
        short = (Get-DhShort ([string](Get-DhProp $DhPh 'scope' ''))); gates = ($dhG -join ','); ownerText = $dhOwnerText
        runOrder = (Get-DhProp $DhPh 'runOrder' -1)
    }
}

# The second server session: the project page over nine fixtures.
function Invoke-DhPageCases {
    param([string]$DhMarker, [string]$DhEdgeExe, [hashtable]$DhOld)
    $dhHome = $script:DhHome
    $dhDocMarkers = @('kdpromptone', 'kdplanone', 'kdpromptshared', 'kdplanshared')

    $script:DhOldWrapper = Get-DhRefWrapper 'v0.85.0'
    $dhOldOk = ($null -ne $script:DhOldWrapper) -and -not ([System.IO.File]::ReadAllText($script:DhOldWrapper) -match "(?m)^'order' \{")
    Add-DhRow 'HARNESS-older-keel-knows-no-order' $dhOldOk "the wrapper at v0.85.0: [$($script:DhOldWrapper)]; it must exist and know no 'order' verb"
    if (-not $dhOldOk) { throw 'the wrapper at v0.85.0 could not be extracted, or it knows order, so no fixture can be unordered' }
    $script:DhHomeB = Join-Path $script:DhRoot 'home-b'
    New-Item -ItemType Directory -Path $script:DhHomeB -Force | Out-Null

    # C12 watches again from here: the fixtures are one act of the suite's own.
    $script:DhLastSnap = Get-DhSnap
    $script:DhLastAct = 'after the first session'
    $dhFx = Invoke-DhAct 'build the project-page fixtures' { New-DhPageFixtures $DhMarker }

    $dhAll = [ordered]@{ fone = $DhOld.fone; fshared = $DhOld.fshared; fdone = $DhOld.fdone; fquar = $DhOld.fquar; fpush = $DhOld.fpush; freason = $dhFx.Reason; fplan = $dhFx.Plan; fnoone = $dhFx.NoOne }

    # --- the fixtures give what the rows assume, read from their reports.
    $dhLocal = Invoke-DhAct 'read the project-page fixtures' {
        $dhO = @{}
        foreach ($dhN in @($dhAll.Keys)) { $dhO[$dhN] = Get-DhReport $dhAll[$dhN] }
        $dhO
    }
    $dhKindsOf = {
        param($DhRep)
        $dhK = @()
        foreach ($dhU in @(Get-DhProp $DhRep 'unfinished' @())) { foreach ($dhRr in @(Get-DhProp $dhU 'reasons' @())) { $dhK += [string]$dhRr.kind } }
        @($dhK | Sort-Object -Unique)
    }
    $dhWantKinds = @{ freason = @('tie', 'phase-need', 'no-run-order', 'waiting'); fplan = @('replan-hold', 'another-person', 'workstream-need', 'unplaced', 'merge-clash', 'phase-need'); fone = @('lower-first'); fdone = @('concluded') }
    foreach ($dhN in @($dhWantKinds.Keys)) {
        $dhHave = @(& $dhKindsOf $dhLocal[$dhN])
        $dhLack = @($dhWantKinds[$dhN] | Where-Object { $dhHave -notcontains $_ })
        Add-DhRow "HARNESS-$dhN-reasons" (($null -ne $dhLocal[$dhN]) -and ($dhLack.Count -eq 0)) "$dhN's report gives reasons [$($dhHave -join ', ')]; lacking [$($dhLack -join ', ')]"
    }
    $dhPlanRep = $dhLocal['fplan']
    $dhPlanNext = [string](Get-DhProp (Get-DhProp $dhPlanRep 'next' $null) 'id' '')
    Add-DhRow 'HARNESS-fplan-next-is-the-re-plan' ($dhPlanNext -eq 'W1.3') "fplan's next: [$dhPlanNext] (wanted W1.3)"

    # --- ME: the report says who this machine is and names every person.
    $dhMeP = Get-DhProp $dhPlanRep 'me' $null
    Add-DhRow 'ME-case-registered' (($null -ne $dhMeP) -and ([string]$dhMeP.id -eq $dhFx.PidA) -and ([string]$dhMeP.name -eq 'Dashboard Suite')) "fplan's me: [$(if ($null -ne $dhMeP) { "$($dhMeP.id) $($dhMeP.name)" } else { 'null' })]; this machine's person [$($dhFx.PidA)]"
    $dhPeopleP = @(@(Get-DhProp $dhPlanRep 'people' @()) | ForEach-Object { "$($_.id)=$($_.name)" } | Sort-Object)
    $dhPeopleWant = @(@("$($dhFx.PidA)=Dashboard Suite", "$($dhFx.PidB)=Person Bee") | Sort-Object)
    Add-DhRow 'ME-case-people' (($dhPeopleP -join ',') -eq ($dhPeopleWant -join ',')) "fplan's people [$($dhPeopleP -join ', ')]; wanted [$($dhPeopleWant -join ', ')]"
    $dhNoRep = $dhLocal['fnoone']
    Add-DhRow 'ME-case-not-registered' (($null -ne $dhNoRep) -and ($null -eq (Get-DhProp $dhNoRep 'me' $null)) -and (@(Get-DhProp $dhNoRep 'people' @()).Count -eq 2)) "fnoone's me: [$(if ($null -ne $dhNoRep) { Get-DhProp $dhNoRep 'me' 'null' })], people $(@(Get-DhProp $dhNoRep 'people' @()).Count) (wanted null and 2)"
    $dhOneRep = $dhLocal['freason']
    Add-DhRow 'ME-control-one-person' (($null -ne $dhOneRep) -and ($null -ne $dhOneRep.PSObject.Properties['me']) -and ($null -eq $dhOneRep.me) -and ($null -ne $dhOneRep.PSObject.Properties['people']) -and (@($dhOneRep.people).Count -eq 0)) "freason's report holds me [$($null -ne $dhOneRep.PSObject.Properties['me'])] = [$($dhOneRep.me)] and people [$($null -ne $dhOneRep.PSObject.Properties['people'])] counting $(@($dhOneRep.people).Count) (wanted present, null, present, 0)"

    # --- origins: every fixture's origin a folder inside the scratch root, before the remote reading.
    $dhOrigins = @()
    foreach ($dhF in @($DhOld.fshared, $DhOld.fpush, $dhFx.Plan, $dhFx.NoOne)) {
        $dhUrl = ''
        try { $dhUrl = (Invoke-DhGit $dhF @('config', '--get', 'remote.origin.url')).Trim() } catch { $dhUrl = '' }
        if ($dhUrl -ne '') { $dhOrigins += $dhUrl }
    }
    $dhRootFull = [System.IO.Path]::GetFullPath($script:DhRoot).TrimEnd('\') + '\'
    $dhOutside = @($dhOrigins | Where-Object { -not ([System.IO.Path]::GetFullPath($_) + '\').StartsWith($dhRootFull, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $_ -PathType Container) })
    Add-DhRow 'HARNESS-second-origins-inside-scratch' (($dhOrigins.Count -eq 2) -and ($dhOutside.Count -eq 0)) "origins [$($dhOrigins -join ', ')]; outside the scratch root: [$($dhOutside -join ', ')]"
    if ($dhOutside.Count -gt 0) { throw 'an origin is outside the scratch root, so the remote reading is not allowed' }

    $dhSrv = Start-DhServer (Get-DhFreePort 47900 47999) -DhOutward
    $dhEdge = $null
    try {
        Add-DhRow 'HARNESS-second-server-started' ($dhSrv.Key -ne '') "first line: [$($dhSrv.Line)]"
        if ($dhSrv.Key -eq '') { throw "the second server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhEdge = Start-DhEdge $DhEdgeExe 'edge-profile-2'
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        $dhAllRead = Wait-DhUntil {
            $dhPg = Get-DhPage $dhEdge
            $dhOk = (@($dhPg.menu).Count -eq 9)
            foreach ($dhN in @($dhAll.Keys)) { $dhRow = Get-DhMenuRow $dhPg $dhN; if ($null -eq $dhRow -or [string]::IsNullOrEmpty($dhRow.remote)) { $dhOk = $false } }
            $dhOk
        } 180 1000
        $dhPage = Get-DhPage $dhEdge
        Add-DhRow 'HARNESS-second-page-shows-every-fixture' $dhAllRead "menu rows $(@($dhPage.menu).Count) (wanted 9, each read with its remote); status line [$($dhPage.status)]"
        if (-not $dhAllRead) { throw "the second page did not show every fixture read in 180 s: $(Get-DhServerErr $dhSrv)" }

        $dhStartViews = @()
        $dhSt = Invoke-DhJs $dhEdge $DhStartExpr -DhConsole
        $dhStartViews += "home: scanned $($dhSt.scanned), hits [$(@($dhSt.hits) -join '; ')]"
        $dhStartHits = @($dhSt.hits)

        # --- the expected readings, taken inside an act.
        $dhExp = Invoke-DhAct 'read the expected reports of the second session' {
            $dhO = @{}
            foreach ($dhN in @($dhAll.Keys)) { $dhO[$dhN] = Get-DhReport $dhAll[$dhN] -DhRemote }
            $dhO
        }

        # --- C1 per fixture, and each view kept for the rows after it.
        $dhViews = @{}
        foreach ($dhN in @($dhAll.Keys)) {
            $dhWant = Get-DhEntryBag @(Get-DhProp $dhExp[$dhN] 'actionable' @()) -DhFromReport
            Set-DhRoute $dhEdge "#p=$dhN"
            $dhMatched = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; ($script:DhPj.name -eq $dhN) -and ((Get-DhEntryBag @($script:DhPj.attention)) -eq $dhWant) } 45 1000
            $dhPj = Get-DhProj $dhEdge
            $dhViews[$dhN] = $dhPj
            $dhGot = Get-DhEntryBag @($dhPj.attention)
            Add-DhRow "C1-case-attention-equals-report-$dhN" ($dhMatched -and ($dhPj.name -eq $dhN)) "$dhN shown [$($dhPj.name)]; wanted $(@(Get-DhProp $dhExp[$dhN] 'actionable' @()).Count) entries [$dhWant]; shown $(@($dhPj.attention).Count) [$dhGot]"
            $dhSt = Invoke-DhJs $dhEdge $DhStartExpr -DhConsole
            $dhStartViews += "${dhN}: scanned $($dhSt.scanned), hits [$(@($dhSt.hits) -join '; ')]"
            $dhStartHits += @($dhSt.hits)
        }
        Add-DhRow 'C6-case-no-start' ($dhStartHits.Count -eq 0 -and $dhStartViews.Count -eq 9) "views scanned $($dhStartViews.Count) (wanted 9): $($dhStartViews -join ' | ')"

        # C6 control: a planted span reading Start, with a click listener of its own, is found alone.
        $dhPlant = Invoke-DhJs $dhEdge "(function(){ var s = document.createElement('span'); s.id = 'kd-planted-start'; s.textContent = 'Start'; s.addEventListener('click', function () {}); document.getElementById('project').appendChild(s); return JSON.stringify('planted'); })()"
        $dhStP = Invoke-DhJs $dhEdge $DhStartExpr -DhConsole
        [void](Invoke-DhJs $dhEdge "(function(){ var s = document.getElementById('kd-planted-start'); if (s) { s.parentNode.removeChild(s); } return JSON.stringify('removed'); })()")
        Add-DhRow 'C6-control-start-selector-finds-planted' ((@($dhStP.hits).Count -eq 1) -and ([string]@($dhStP.hits)[0] -like 'SPAN#kd-planted-start*')) "with a planted Start span ($dhPlant): hits [$(@($dhStP.hits) -join '; ')]"

        # --- L13 and L3: this profile holds fquar's name, from the address used above. That address
        # is replaced by the coded one in its own history entry, and a fold entry stored under the
        # name, as from before its quarantine was turned on, is removed.
        Set-DhRoute $dhEdge '#p=fone'
        [void](Wait-DhUntil { (Get-DhProj $dhEdge).name -eq 'fone' } 20 250)
        $dhH0 = Invoke-DhJs $dhEdge 'JSON.stringify(window.history.length)'
        Set-DhRoute $dhEdge '#p=fquar'
        $dhSwapped = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; ($script:DhPj.name -eq 'fquar') -and ($script:DhPj.url -cmatch '/#p=q-[0-9a-f]{16}$') } 20 250
        $dhH1 = Invoke-DhJs $dhEdge 'JSON.stringify(window.history.length)'
        Add-DhRow 'L13-case-name-replaced-by-code' ($dhSwapped -and ($dhH1 -eq $dhH0 + 1)) "address after '#p=fquar' was opened [$($script:DhPj.url)]; history entries $dhH0 -> $dhH1 (wanted one more, the one opened)"
        [void](Invoke-DhJs $dhEdge "(function(){ ['fquar', 'fone'].forEach(function (n) { window.localStorage.setItem('keel-dashboard-folds:' + n, JSON.stringify({ goals: false })); }); return JSON.stringify('stored'); })()")
        $dhKeptExpr = "JSON.stringify(['fquar', 'fone'].filter(function (n) { return window.localStorage.getItem('keel-dashboard-folds:' + n) !== null; }).join(','))"
        [void](Wait-DhUntil { (Invoke-DhJs $dhEdge $dhKeptExpr) -eq 'fone' } 15 250)
        $dhKeptNames = Invoke-DhJs $dhEdge $dhKeptExpr
        Add-DhRow 'L3-case-stored-entry-removed' ($dhKeptNames -eq 'fone') "fold entries stored under fquar and fone; left after the next readings: [$dhKeptNames] (wanted fone's alone)"

        # --- C2: fplan's tree against its stored state.
        $dhPv = $dhViews['fplan']
        $dhState = Get-DhProp $dhPlanRep 'state' $null
        $dhBad2 = @()
        $dhWantGoals = @()
        foreach ($dhGo in @(Get-DhProp $dhState 'goals' @())) {
            $dhClaim = @(@(Get-DhProp $dhState 'nodes' @()) | Where-Object { [string](Get-DhProp $_ 'role' '') -eq 'workstream' -and [string](Get-DhProp $_ 'status' '') -ne 'ABANDONED' -and @(Get-DhProp $_ 'goals' @()) -contains [string]$dhGo.id } | ForEach-Object { [string]$_.id } | Sort-Object)
            $dhWantGoals += ('{0}:{1}' -f $dhGo.id, ($dhClaim -join ','))
        }
        $dhGotGoals = @(@($dhPv.goals) | ForEach-Object { '{0}:{1}' -f $_.id, ((@($_.claimed -split ',') | Where-Object { $_ -ne '' } | Sort-Object) -join ',') })
        if ((($dhWantGoals | Sort-Object) -join ' ') -ne (($dhGotGoals | Sort-Object) -join ' ')) { $dhBad2 += "goals: wanted [$($dhWantGoals -join ' ')] shown [$($dhGotGoals -join ' ')]" }
        if (@($dhGotGoals | Where-Object { $_ -eq 'G2:' }).Count -ne 1) { $dhBad2 += 'G2 not shown unclaimed' }
        $dhWantNodes = @(@(Get-DhProp $dhState 'nodes' @()) | ForEach-Object { '{0}<{1}' -f $_.id, ([string](Get-DhProp $_ 'parent' '') -replace '^root$', '') } | Sort-Object)
        $dhGotNodes = @(@($dhPv.nodes) | ForEach-Object { '{0}<{1}' -f $_.id, $_.parent } | Sort-Object)
        if (($dhWantNodes -join ' ') -ne ($dhGotNodes -join ' ')) { $dhBad2 += "nodes by parent: wanted [$($dhWantNodes -join ' ')] shown [$($dhGotNodes -join ' ')]" }
        $dhApart = @()
        foreach ($dhU in @(Get-DhProp $dhPlanRep 'unfinished' @())) { if (@(@(Get-DhProp $dhU 'reasons' @()) | Where-Object { $_.kind -eq 'unplaced' }).Count -gt 0) { $dhApart += [string]$dhU.id } }
        $dhChecked = 0
        foreach ($dhPh in @(Get-DhProp $dhState 'phases' @())) {
            $dhW = Get-DhWantPhase $dhPlanRep $dhPh
            $dhShown = @(@($dhPv.phases) | Where-Object { $_.id -eq $dhW.id })
            if ($dhShown.Count -ne 1) { $dhBad2 += "$($dhW.id) shown $($dhShown.Count) times"; continue }
            $dhS = $dhShown[0]
            $dhWhere = $(if ($dhApart -contains $dhW.id) { 'apart|' } else { 'plan|' + $dhW.ws })
            $dhGotWhere = $(if ($dhS.where -eq 'apart') { 'apart|' } else { 'plan|' + $dhS.ws })
            $dhWantLine = '{0}|{1}|{2}|{3}|{4}|{5}|{6}' -f $dhWhere, $dhW.stage, $dhW.kind, $dhW.badge, $dhW.short, $dhW.gates, $dhW.ownerText
            $dhGotLine = '{0}|{1}|{2}|{3}|{4}|{5}|{6}' -f $dhGotWhere, $dhS.stage, $dhS.kind, $dhS.badge, $dhS.short, (@($dhS.gates) -join ','), $dhS.ownerText
            if ($dhWantLine -ne $dhGotLine) { $dhBad2 += "$($dhW.id): wanted [$dhWantLine] shown [$dhGotLine]" }
            $dhChecked++
        }
        # Each workstream's phases in run order: none before a lower one, those with none last.
        foreach ($dhWs in @(@($dhPv.phases) | Where-Object { $_.where -eq 'plan' } | ForEach-Object { $_.ws } | Sort-Object -Unique)) {
            $dhSeq = @(@($dhPv.phases) | Where-Object { $_.where -eq 'plan' -and $_.ws -eq $dhWs } | ForEach-Object {
                $dhId = $_.id; $dhSp = @(@(Get-DhProp $dhState 'phases' @()) | Where-Object { $_.id -eq $dhId })
                $dhRo = $(if ($dhSp.Count -eq 1) { Get-DhProp $dhSp[0] 'runOrder' -1 } else { -1 })
                $(if ($dhRo -is [int] -or $dhRo -is [long]) { if ($dhRo -ge 0) { [int]$dhRo } else { 99999 } } else { 99999 })
            })
            for ($dhI = 1; $dhI -lt $dhSeq.Count; $dhI++) { if ($dhSeq[$dhI] -lt $dhSeq[$dhI - 1]) { $dhBad2 += "$dhWs out of run order: [$($dhSeq -join ',')]" } }
        }
        $dhW31 = @(@($dhPv.phases) | Where-Object { $_.id -eq 'W3.1' })
        if ($dhW31.Count -ne 1 -or $dhW31[0].finished -ne '1' -or $dhW31[0].handed -ne '-> W3.1b') { $dhBad2 += "W3.1 not shown finished with '-> W3.1b'" }
        $dhW41 = @(@($dhPv.phases) | Where-Object { $_.id -eq 'W4.1' })
        if ($dhW41.Count -ne 1 -or $dhW41[0].where -ne 'apart') { $dhBad2 += 'W4.1 not shown apart, under Not in the order' }
        $dhStoredN = @(Get-DhProp $dhState 'phases' @()).Count
        Add-DhRow 'C2-case-tree-equals-state' (($dhStoredN -ge 9) -and ($dhChecked -eq $dhStoredN) -and ($dhBad2.Count -eq 0)) "fplan: $dhChecked of $dhStoredN stored phases compared line by line (wanted all, and 9 or more), goals [$($dhGotGoals -join ' ')]; mismatches: [$($dhBad2 -join ' || ')]"

        # --- C3: fplan's lanes against its stored state and reasons.
        $dhBad3 = @()
        foreach ($dhNd in @(@(Get-DhProp $dhState 'nodes' @()) | Where-Object { [string](Get-DhProp $_ 'role' '') -eq 'workstream' })) {
            $dhPs = @(@(Get-DhProp $dhState 'phases' @()) | Where-Object { [string](Get-DhProp $_ 'ws' '') -eq $dhNd.id })
            $dhLane = @(@($dhPv.lanes) | Where-Object { $_.ws -eq $dhNd.id })
            $dhNeeds = @(Get-DhIdList (Get-DhProp $dhNd 'needs' @()))
            if ($dhPs.Count -eq 0 -and $dhNeeds.Count -eq 0) { if ($dhLane.Count -ne 0) { $dhBad3 += "$($dhNd.id) has a lane with nothing in it" }; continue }
            if ($dhLane.Count -ne 1) { $dhBad3 += "$($dhNd.id) lanes $($dhLane.Count)"; continue }
            if (@($dhLane[0].blocks).Count -ne $dhPs.Count) { $dhBad3 += "$($dhNd.id) blocks $(@($dhLane[0].blocks).Count), phases $($dhPs.Count)" }
            foreach ($dhPh in $dhPs) {
                $dhBl = @(@($dhLane[0].blocks) | Where-Object { $_.id -eq $dhPh.id })
                $dhHeld = @(@(Get-DhProp (@(@(Get-DhProp $dhPlanRep 'unfinished' @()) | Where-Object { $_.id -eq $dhPh.id }) | Select-Object -First 1) 'reasons' @()) | Where-Object { $_.kind -eq 'replan-hold' }).Count -gt 0
                if ($dhBl.Count -ne 1) { $dhBad3 += "$($dhPh.id) blocks $($dhBl.Count)"; continue }
                if ($dhBl[0].actor -ne [string]$dhPh.actor -or $dhBl[0].actorText -ne [string]$dhPh.actor) { $dhBad3 += "$($dhPh.id) actor [$($dhBl[0].actor)/$($dhBl[0].actorText)] stored [$($dhPh.actor)]" }
                if (($dhBl[0].held -eq '1') -ne $dhHeld) { $dhBad3 += "$($dhPh.id) held [$($dhBl[0].held)] by reasons [$dhHeld]" }
            }
        }
        $dhWantArrows = @()
        foreach ($dhPh in @(Get-DhProp $dhState 'phases' @())) { foreach ($dhNe in @(Get-DhIdList (Get-DhProp $dhPh 'needs' @()))) { $dhWantArrows += "phase|$dhNe|$($dhPh.id)" } }
        foreach ($dhNd in @(Get-DhProp $dhState 'nodes' @())) { foreach ($dhNe in @(Get-DhIdList (Get-DhProp $dhNd 'needs' @()))) { $dhWantArrows += "workstream|$dhNe|$($dhNd.id)" } }
        $dhGotArrows = @(@($dhPv.arrows) | ForEach-Object { "$($_.type)|$($_.from)|$($_.to)" })
        if ((($dhWantArrows | Sort-Object) -join ' ') -ne (($dhGotArrows | Sort-Object) -join ' ')) { $dhBad3 += "arrows: wanted [$($dhWantArrows -join ' ')] shown [$($dhGotArrows -join ' ')]" }
        $dhHeldShown = @(@($dhPv.lanes) | ForEach-Object { @($_.blocks) } | Where-Object { $_.held -eq '1' } | ForEach-Object { $_.id } | Sort-Object)
        Add-DhRow 'C3-case-lanes' (($dhBad3.Count -eq 0) -and (($dhHeldShown -join ',') -eq 'W1.1,W1.2') -and (@($dhWantArrows | Where-Object { $_ -eq 'phase|W1.1|W1.2' }).Count -eq 1) -and (@($dhWantArrows | Where-Object { $_ -eq 'workstream|W1|W3' }).Count -eq 1)) "fplan lanes [$((@($dhPv.lanes) | ForEach-Object { $_.ws + ':' + @($_.blocks).Count }) -join ' ')], arrows [$($dhGotArrows -join ' ')], held [$($dhHeldShown -join ',')]; mismatches: [$($dhBad3 -join ' || ')]"

        # --- C5: each unfinished phase's reasons as the report gives them, over four fixtures.
        $dhBad5 = @()
        $dhUnion = @()
        foreach ($dhN in @('freason', 'fplan', 'fone', 'fdone')) {
            foreach ($dhU in @(Get-DhProp $dhExp[$dhN] 'unfinished' @())) {
                $dhWantR = (@(@(Get-DhProp $dhU 'reasons' @()) | ForEach-Object { [string]$_.kind }) -join ',')
                $dhS = @(@($dhViews[$dhN].phases) | Where-Object { $_.id -eq $dhU.id })
                $dhGotR = $(if ($dhS.Count -eq 1) { @($dhS[0].reasons) -join ',' } else { "shown $($dhS.Count) times" })
                if ($dhWantR -ne $dhGotR) { $dhBad5 += "$dhN $($dhU.id): wanted [$dhWantR] shown [$dhGotR]" }
                if ($dhS.Count -eq 1) { $dhUnion += @($dhS[0].reasons) }
            }
        }
        $dhUnion = @($dhUnion | Sort-Object -Unique)
        $dhEleven = @('tie', 'phase-need', 'no-run-order', 'waiting', 'lower-first', 'replan-hold', 'another-person', 'workstream-need', 'unplaced', 'concluded', 'merge-clash')
        $dhLack5 = @($dhEleven | Where-Object { $dhUnion -notcontains $_ })
        Add-DhRow 'C5-case-reasons-equal-report' (($dhBad5.Count -eq 0) -and ($dhLack5.Count -eq 0)) "kinds shown [$($dhUnion -join ', ')]; of the eleven, not shown [$($dhLack5 -join ', ')]; mismatches: [$($dhBad5 -join ' || ')]"

        # --- C6: owners and the not-registered line.
        $dhOwn = @{}
        foreach ($dhS in @($dhPv.phases)) { $dhOwn[$dhS.id] = $dhS.ownerText }
        $dhOther = @('W1.2', 'W2.1', 'W3.1b', 'W5.2') | ForEach-Object { "$_=[$($dhOwn[$_])]" }
        $dhOtherOk = @(@('W1.2', 'W2.1', 'W3.1b', 'W5.2') | Where-Object { $dhOwn[$_] -ne 'owned by Person Bee' }).Count -eq 0
        Add-DhRow 'C6-case-owned-by-other' $dhOtherOk "fplan: $($dhOther -join ' ')"
        $dhMine = @('W1.1', 'W1.3', 'W4.1', 'W5.1') | ForEach-Object { "$_=[$($dhOwn[$_])]" }
        $dhMineOk = @(@('W1.1', 'W1.3', 'W4.1', 'W5.1') | Where-Object { $dhOwn[$_] -ne 'owned by Dashboard Suite (you)' }).Count -eq 0
        Add-DhRow 'C6-control-own-name' $dhMineOk "fplan: $($dhMine -join ' ')"
        Add-DhRow 'C6-case-not-registered' (($dhViews['fnoone'].notRegistered -eq $true) -and ($dhViews['fplan'].notRegistered -eq $false) -and ($dhViews['fplan'].me -eq 'You are Dashboard Suite.')) "fnoone shows the not-registered line: $($dhViews['fnoone'].notRegistered); fplan: $($dhViews['fplan'].notRegistered), its line [$($dhViews['fplan'].me)]"

        # --- C9: this person's next, and each other person's.
        $dhOthersB = @(@(Get-DhProp $dhPlanRep 'others' @()) | Where-Object { $_.person -eq $dhFx.PidB })
        $dhIdsB = @()
        foreach ($dhO in $dhOthersB) { $dhIdsB += @(@($dhO.ids) | Where-Object { $dhI = $_; @(@($dhPv.phases) | Where-Object { $_.id -eq $dhI }).Count -gt 0 }) }
        $dhOfB = @(@($dhPv.phases) | Where-Object { @($_.nextOf -split ' ') -contains $dhFx.PidB } | ForEach-Object { $_.id } | Sort-Object)
        $dhNamed = @(@($dhPv.next) | Where-Object { $_.person -eq $dhFx.PidB -and $_.text.Contains('Person Bee') }).Count
        Add-DhRow 'C9-case-marks-equal-report' (((@($dhPv.yourNext) -join ',') -eq $dhPlanNext) -and ($dhPlanNext -eq 'W1.3') -and (($dhOfB -join ',') -eq ((@($dhIdsB) | Sort-Object) -join ',')) -and ($dhOfB.Count -ge 1) -and ($dhNamed -eq 1)) "your next marked on [$(@($dhPv.yourNext) -join ',')], report next [$dhPlanNext]; Person Bee's marked on [$($dhOfB -join ',')], report [$($dhIdsB -join ',')]; Person Bee named in Next $dhNamed time(s)"

        # --- C10, the tree and the lanes: the marker as text in freason.
        $dhRv = $dhViews['freason']
        $dhT1 = @(@($dhRv.phases) | Where-Object { $_.id -eq 'W1.1' })
        $dhB1 = @(@($dhRv.lanes) | ForEach-Object { @($_.blocks) } | Where-Object { $_.id -eq 'W1.1' })

        # --- C4: the side panel, the first by the deep link in a fresh load of the tab.
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = 'about:blank' })
        Start-Sleep -Milliseconds 500
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = ($dhSrv.Base + '/#k=' + $dhSrv.Key + '&p=freason&ph=W1.1') })
        $dhP1 = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; ($script:DhPj.panel.phase -eq 'W1.1') -and ($script:DhPj.panel.promptExists -eq '1') -and ($script:DhPj.panel.planExists -eq '1') } 45 1000
        $dhPj = Get-DhProj $dhEdge
        $dhScope1 = [string](Get-DhProp (@(@(Get-DhProp (Get-DhProp $dhExp['freason'] 'state' $null) 'phases' @()) | Where-Object { $_.id -eq 'W1.1' }) | Select-Object -First 1) 'scope' '')
        Add-DhRow 'C4-case-panel-one-person' ($dhP1 -and (-not $dhPj.panel.hidden) -and ($dhPj.panel.scope -eq $dhScope1) -and $dhPj.panel.prompt.Contains('kdpromptone') -and $dhPj.panel.plan.Contains('kdplanone') -and (-not $dhPj.panel.prompt.Contains('kdplanone')) -and ($dhPj.url -notmatch 'k=')) "deep link: panel on [$($dhPj.panel.phase)], scope as stored: $($dhPj.panel.scope -eq $dhScope1); prompt holds kdpromptone: $($dhPj.panel.prompt.Contains('kdpromptone')); plan holds kdplanone: $($dhPj.panel.plan.Contains('kdplanone')); address after load [$($dhPj.url -replace '[0-9a-f]{64}', '<key>')]"
        $dhPanelOne = $dhPj.panel
        $dhProbeAfter = $dhPj.probe
        $dhTreeAfter = $dhPj.tree

        Set-DhRoute $dhEdge '#p=fplan&ph=W1.1'
        $dhP2 = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; ($script:DhPj.name -eq 'fplan') -and ($script:DhPj.panel.phase -eq 'W1.1') -and ($script:DhPj.panel.promptExists -eq '1') -and ($script:DhPj.panel.planExists -eq '1') } 45 1000
        $dhPj = Get-DhProj $dhEdge
        Add-DhRow 'C4-case-panel-shared' ($dhP2 -and $dhPj.panel.prompt.Contains('kdpromptshared') -and $dhPj.panel.plan.Contains('kdplanshared') -and (-not $dhPj.panel.prompt.Contains('kdpromptone'))) "fplan W1.1: panel on [$($dhPj.panel.phase)]; prompt holds kdpromptshared: $($dhPj.panel.prompt.Contains('kdpromptshared')); plan holds kdplanshared: $($dhPj.panel.plan.Contains('kdplanshared'))"

        Set-DhRoute $dhEdge '#p=freason&ph=W2.2'
        $dhP3 = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; ($script:DhPj.name -eq 'freason') -and ($script:DhPj.panel.phase -eq 'W2.2') -and ($script:DhPj.panel.planPhase -eq 'W2.2') -and ($script:DhPj.panel.plan -ne 'reading') -and ($script:DhPj.panel.prompt -ne 'reading') } 45 1000
        $dhPj = Get-DhProj $dhEdge
        $dhForeign = @($dhDocMarkers | Where-Object { $dhPj.panel.plan.Contains($_) -or $dhPj.panel.prompt.Contains($_) })
        Add-DhRow 'C4-control-no-plan' ($dhP3 -and ($dhPj.panel.planExists -eq '0') -and ($dhPj.panel.plan -eq 'No plan.md yet.') -and ($dhForeign.Count -eq 0)) "freason W2.2: plan exists [$($dhPj.panel.planExists)], text [$($dhPj.panel.plan)]; markers of other phases shown: [$($dhForeign -join ', ')]"

        Add-DhRow 'C10-case-marker-text' (($dhT1.Count -eq 1) -and $dhT1[0].short.Contains($DhMarker) -and ($dhB1.Count -eq 1) -and $dhB1[0].title.Contains($DhMarker) -and $dhPanelOne.scope.Contains($DhMarker) -and $dhPanelOne.prompt.Contains($DhMarker) -and $dhPanelOne.plan.Contains($DhMarker) -and ($dhRv.probe -eq 'none') -and ($dhProbeAfter -eq 'none')) "freason W1.1: tree line [$(if ($dhT1.Count) { $dhT1[0].short })], lane title holds it: $(if ($dhB1.Count) { $dhB1[0].title.Contains($DhMarker) }), panel scope/prompt/plan hold it: $($dhPanelOne.scope.Contains($DhMarker))/$($dhPanelOne.prompt.Contains($DhMarker))/$($dhPanelOne.plan.Contains($DhMarker)); #dashprobe: $($dhRv.probe), $dhProbeAfter"
        Add-DhRow 'C10-control-page-element' ($dhTreeAfter -eq 'found') "document.querySelector('#tree'): $dhTreeAfter"

        # --- C12: the document route takes a phase id and a document name, nothing else.
        $dhK = @{ 'X-Keel-Key' = $dhSrv.Key }
        $dhDoc = { param($DhQ) Invoke-DhHttp 'GET' ($dhSrv.Base + '/api/doc?' + $DhQ) $dhK }
        $dhEsc = { param($DhS) [Uri]::EscapeDataString($DhS) }
        $dhClean = { param($DhR) -not ($DhR.Body.Contains('kdquarsecret') -or @($dhDocMarkers | Where-Object { $DhR.Body.Contains($_) }).Count -gt 0) }
        $dhQ1 = & $dhDoc ('project=freason&doc=plan&phase=' + (& $dhEsc '..\..\home\.keel\quarantine\fquar\secret.md'))
        $dhQ2 = & $dhDoc ('project=freason&doc=prompt&phase=' + (& $dhEsc $dhFx.Secret))
        $dhQ3a = & $dhDoc ('project=fquar&doc=plan&phase=' + (& $dhEsc $dhFx.Secret))
        $dhQ3b = & $dhDoc ('project=fquar&doc=prompt&phase=' + (& $dhEsc '..\..\quarantine\fquar\secret'))
        $dhQ4 = & $dhDoc 'project=freason&doc=plan&phase=W9.9'
        $dhQ5 = & $dhDoc ('project=freason&phase=W1.1&doc=' + (& $dhEsc '..\x'))
        $dhQ6 = & $dhDoc 'project=freason&doc=plan&phase=W1.1'
        Add-DhRow 'C12-case-dotdot' ((@(400, 404) -contains $dhQ1.Code) -and (& $dhClean $dhQ1)) "phase '..\..\home\.keel\quarantine\fquar\secret.md': $($dhQ1.Code) [$($dhQ1.Body.Trim())]"
        Add-DhRow 'C12-case-absolute' ((@(400, 404) -contains $dhQ2.Code) -and (& $dhClean $dhQ2)) "phase naming the quarantine file's full path: $($dhQ2.Code) [$($dhQ2.Body.Trim())]"
        Add-DhRow 'C12-case-quarantine' ((@(400, 404) -contains $dhQ3a.Code) -and (& $dhClean $dhQ3a) -and (@(400, 404) -contains $dhQ3b.Code) -and (& $dhClean $dhQ3b)) "fquar, the full path: $($dhQ3a.Code) [$($dhQ3a.Body.Trim())]; '..\..\quarantine\fquar\secret': $($dhQ3b.Code) [$($dhQ3b.Body.Trim())]"
        Add-DhRow 'C12-case-unknown-phase' ((@(400, 404) -contains $dhQ4.Code) -and (& $dhClean $dhQ4)) "phase W9.9: $($dhQ4.Code) [$($dhQ4.Body.Trim())]"
        Add-DhRow 'C12-case-unknown-doc' ((@(400, 404) -contains $dhQ5.Code) -and (& $dhClean $dhQ5)) "doc '..\x': $($dhQ5.Code) [$($dhQ5.Body.Trim())]"
        Add-DhRow 'C12-control-known-plan' (($dhQ6.Code -eq 200) -and $dhQ6.Body.Contains('kdplanone') -and ((Get-DhHeader $dhQ6 'Cache-Control') -eq 'no-store')) "freason W1.1 plan: $($dhQ6.Code), holds kdplanone: $($dhQ6.Body.Contains('kdplanone')), Cache-Control [$(Get-DhHeader $dhQ6 'Cache-Control')]"

        # A stored prompt path is the state's, and the state tool takes any text for it, so the
        # route's own check that the prompt lies inside the project is reached by two phases whose
        # registered prompt is the quarantine file: by its full path, and by a relative path that
        # climbs out of the project to it. Without that check each request would serve the file.
        $dhRelUri = (New-Object System.Uri(($dhFx.Reason.TrimEnd('\') + '\'))).MakeRelativeUri((New-Object System.Uri($dhFx.Secret)))
        $dhRelSecret = [Uri]::UnescapeDataString($dhRelUri.ToString()).Replace('/', '\')
        [void](Invoke-DhAct 'register the quarantine file as two freason prompts' {
                Assert-DhK @('revise-phase', '-Path', $dhFx.Reason, '-Phase', 'W2.3', '-PromptPath', $dhFx.Secret)
                Assert-DhK @('revise-phase', '-Path', $dhFx.Reason, '-Phase', 'W2.4', '-PromptPath', $dhRelSecret)
            })
        $dhOutsideSeen = Wait-DhUntil {
            $script:DhQo1 = & $dhDoc 'project=freason&doc=prompt&phase=W2.3'
            $script:DhQo2 = & $dhDoc 'project=freason&doc=prompt&phase=W2.4'
            -not ($script:DhQo1.Body.Contains('"exists":false') -or $script:DhQo2.Body.Contains('"exists":false'))
        } 30 1000
        Add-DhRow 'C12-case-stored-prompt-outside' ($dhOutsideSeen -and ($script:DhQo1.Code -eq 404) -and (& $dhClean $script:DhQo1) -and ($script:DhQo2.Code -eq 404) -and (& $dhClean $script:DhQo2) -and $dhRelSecret.StartsWith('..\')) "W2.3, prompt at the quarantine file's full path: $($script:DhQo1.Code) [$($script:DhQo1.Body.Trim())]; W2.4, prompt at [$dhRelSecret]: $($script:DhQo2.Code) [$($script:DhQo2.Body.Trim())]"

        # --- the controls: each one act, and the page follows it.
        Set-DhRoute $dhEdge '#p=freason'
        [void](Wait-DhUntil { (Get-DhProj $dhEdge).name -eq 'freason' } 30 500)
        $dhA0 = @((Get-DhProj $dhEdge).attention).Count
        [void](Invoke-DhAct 'give freason W2.3 a past due date' { Assert-DhK @('revise-phase', '-Path', $dhFx.Reason, '-Phase', 'W2.3', '-Due', '2020-01-01') })
        $dhC1c = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; (@($script:DhPj.attention).Count -eq $dhA0 + 1) -and (@(@($script:DhPj.attention) | Where-Object { $_.kind -eq 'overdue' }).Count -eq 1) } 30 1000
        Add-DhRow 'C1-control-one-more-entry' $dhC1c "freason's entries $dhA0 -> $(@($script:DhPj.attention).Count) after one overdue phase"

        $dhR0 = @(@((Get-DhProj $dhEdge).phases) | Where-Object { $_.id -eq 'W2.2' } | ForEach-Object { @($_.reasons) -join ',' }) -join ''
        [void](Invoke-DhAct 'deliver freason W2.1' { Complete-DhPhase $dhFx.Reason 'W2.1' })
        $dhC5c = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; $dhS = @(@($script:DhPj.phases) | Where-Object { $_.id -eq 'W2.2' }); ($dhS.Count -eq 1) -and (@($dhS[0].reasons) -notcontains 'phase-need') } 30 1000
        $dhR1 = @(@($script:DhPj.phases) | Where-Object { $_.id -eq 'W2.2' } | ForEach-Object { @($_.reasons) -join ',' }) -join ''
        Add-DhRow 'C5-control-need-delivered' ($dhC5c -and ($dhR0 -like '*phase-need*')) "freason W2.2's reasons [$dhR0] -> [$dhR1] after W2.1 was delivered"

        Set-DhRoute $dhEdge '#p=fplan'
        [void](Wait-DhUntil { (Get-DhProj $dhEdge).name -eq 'fplan' } 30 500)
        [void](Invoke-DhAct 'add W4.2 to fplan' { Assert-DhK @('add-phase', '-Path', $dhFx.Plan, '-Phase', 'W4.2', '-Scope', 'a phase added late', '-Actor', 'agent', '-RunOrder', '2') })
        $dhC2c = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; @(@($script:DhPj.phases) | Where-Object { $_.id -eq 'W4.2' }).Count -eq 1 } 30 1000
        Add-DhRow 'C2-control-added-phase-appears' $dhC2c "fplan W4.2 shown after it was added: $dhC2c"

        [void](Invoke-DhAct 'take W1.2 of fplan off its need' { Assert-DhK @('revise-phase', '-Path', $dhFx.Plan, '-Phase', 'W1.2', '-Needs', 'none') })
        $dhC3c = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; @(@($script:DhPj.arrows) | Where-Object { $_.from -eq 'W1.1' -and $_.to -eq 'W1.2' }).Count -eq 0 } 30 1000
        Add-DhRow 'C3-control-need-removed' $dhC3c "fplan arrows after W1.2's need was taken away: [$((@($script:DhPj.arrows) | ForEach-Object { "$($_.type)|$($_.from)|$($_.to)" }) -join ' ')]"

        [void](Invoke-DhAct 'deliver the fplan re-plan W1.3' { Complete-DhPhase $dhFx.Plan 'W1.3' })
        $dhNew = Invoke-DhAct 'read fplan after its re-plan' { Get-DhReport $dhFx.Plan }
        $dhNewNext = [string](Get-DhProp (Get-DhProp $dhNew 'next' $null) 'id' '')
        $dhC9c = Wait-DhUntil { $script:DhPj = Get-DhProj $dhEdge; (@($script:DhPj.yourNext) -join ',') -eq $dhNewNext } 30 1000
        Add-DhRow 'C9-control-next-moves' ($dhC9c -and ($dhNewNext -ne '') -and ($dhNewNext -ne 'W1.3')) "fplan's next after W1.3 was delivered [$dhNewNext]; marked on [$(@($script:DhPj.yourNext) -join ',')]"
        Start-Sleep -Seconds 5
    }
    finally {
        Stop-DhServer $dhSrv
        Close-DhWindow
        $script:DhLastSnap = $null
        Stop-DhEdge $dhEdge
    }
}

# ---------------------------------------------------------------------------
# The third session: how the page looks and is worked, in a browser profile of its own
# ---------------------------------------------------------------------------

# What the rows of the third session read: headings that fold, phase lines and where each part of
# them is drawn, the links under Next, the menu, the panel, the focus and what the browser keeps.
$DhLookExpr = @'
JSON.stringify((function () {
  function txt(e) { return e ? e.textContent : ''; }
  function attr(e, a) { return e ? (e.getAttribute(a) || '') : ''; }
  function all(root, sel, f) { return Array.prototype.map.call(root.querySelectorAll(sel), f); }
  function box(e) {
    var r = e ? e.getClientRects() : [];
    if (!r.length) { return { shown: false, top: 0, mid: 0, bottom: 0, right: 0 }; }
    var whole = e.getBoundingClientRect();
    return { shown: true, top: r[0].top, mid: (r[0].top + r[0].bottom) / 2, bottom: whole.bottom, right: whole.right };
  }
  function kept(s) { var o = {}; for (var i = 0; i < s.length; i++) { o[s.key(i)] = s.getItem(s.key(i)); } return JSON.stringify(o); }
  var tree = document.getElementById('tree');
  var panel = document.getElementById('panel');
  var menu = document.getElementById('menu');
  var toggle = document.getElementById('menu-toggle');
  var active = document.activeElement;
  return {
    name: txt(document.getElementById('project-name')),
    url: window.location.href, history: window.history.length,
    heads: all(document, '#project [data-head]', function (h) {
      var box = h.closest('li.sessions'); var item = h.closest('li.node');
      var list = attr(h, 'data-head') === 'tree' ? tree : box ? box.querySelector('.session-list') : item ? item.querySelector(':scope > .children') : document.querySelector('#tree ul.goals');
      var r = h.getBoundingClientRect();
      return { key: attr(h, 'data-head'), tag: h.tagName, expanded: attr(h, 'aria-expanded'), count: txt(h.querySelector('.fold-count')),
               listShown: !!list && list.getClientRects().length > 0, inWindow: r.height > 0 && r.top >= 0 && r.bottom <= window.innerHeight };
    }),
    treeWidth: tree ? tree.getBoundingClientRect().width : 0, treeRight: tree ? tree.getBoundingClientRect().right : 0,
    lines: all(document, '#tree li.phase', function (li) {
      var right = 0; all(li, '*', function (e) { right = Math.max(right, box(e).right); });
      return { id: attr(li, 'data-phase'), stage: attr(li, 'data-stage'), text: li.textContent, back: window.getComputedStyle(li).backgroundColor, right: right,
               link: box(li.querySelector('.phase-link')), short: box(li.querySelector('.short')), stageBox: box(li.querySelector('.stage')), gates: box(li.querySelector('.gates')) };
    }),
    next: all(document, '#next-items a', function (a) { return { text: a.textContent, href: attr(a, 'href') }; }),
    menuShown: !!menu && menu.getClientRects().length > 0, toggle: attr(toggle, 'aria-expanded'),
    menuHrefs: all(document, '#menu li.project', function (li) { return { p: attr(li, 'data-project'), href: attr(li.querySelector('a.name'), 'href') }; }),
    panel: { hidden: panel ? panel.hidden : true, phase: attr(panel, 'data-phase'), width: panel ? panel.getBoundingClientRect().width : 0, right: panel ? panel.getBoundingClientRect().right : 0 },
    focus: attr(active, 'data-head'),
    kept: kept(window.localStorage) + kept(window.sessionStorage)
  };
})())
'@

function Get-DhLook { param($DhEdge) return (Invoke-DhJs $DhEdge $DhLookExpr) }

# One heading or one phase line of a reading; $null when the page has none.
function Get-DhOne {
    param($DhList, [string]$DhField, [string]$DhValue)
    foreach ($dhX in @($DhList)) { if ($null -ne $dhX -and [string]$dhX.$DhField -ceq $DhValue) { return $dhX } }
    return $null
}

# A heading as 'expanded|count|list shown', or 'absent'.
function Get-DhHeadText {
    param($DhLook, [string]$DhKey)
    $dhH = Get-DhOne $DhLook.heads 'key' $DhKey
    if ($null -eq $dhH) { return 'absent' }
    return ('{0}|{1}|{2}' -f $dhH.expanded, $dhH.count, $dhH.listShown)
}

# The middle of the first element a selector finds, brought into view; $null when there is none.
function Get-DhSpot {
    param($DhEdge, [string]$DhSelector)
    $dhSel = ConvertTo-Json -InputObject $DhSelector
    return (Invoke-DhJs $DhEdge ("(function(){ var e = document.querySelector($dhSel); if (!e) { return 'null'; } e.scrollIntoView({ block: 'center' }); var r = e.getClientRects()[0]; if (!r) { return 'null'; } return JSON.stringify({ x: r.left + r.width / 2, y: r.top + r.height / 2 }); })()"))
}

function Send-DhMouse {
    param($DhEdge, [string]$DhType, [double]$DhX, [double]$DhY, [int]$DhButtons)
    [void](Invoke-DhCdp $DhEdge 'Input.dispatchMouseEvent' @{ type = $DhType; x = $DhX; y = $DhY; button = 'left'; buttons = $DhButtons; clickCount = $(if ($DhType -eq 'mouseMoved') { 0 } else { 1 }) })
}

# A real click, a real key press on an element, and a real drag. Each answers whether the element
# was there, so a page without it fails its row and the run goes on.
function Invoke-DhClick {
    param($DhEdge, [string]$DhSelector)
    $dhAt = Get-DhSpot $DhEdge $DhSelector
    if ($null -eq $dhAt) { return $false }
    Send-DhMouse $DhEdge 'mousePressed' $dhAt.x $dhAt.y 1
    Send-DhMouse $DhEdge 'mouseReleased' $dhAt.x $dhAt.y 0
    return $true
}

function Send-DhKey {
    param($DhEdge, [string]$DhKey)
    $dhKeys = @{ Enter = @('Enter', 13, "`r"); Space = @(' ', 32, ' '); Escape = @('Escape', 27, '') }
    $dhD = $dhKeys[$DhKey]
    $dhP = @{ type = $(if ($dhD[2]) { 'keyDown' } else { 'rawKeyDown' }); key = $dhD[0]; code = $DhKey; windowsVirtualKeyCode = $dhD[1] }
    if ($dhD[2]) { $dhP.text = $dhD[2] }
    [void](Invoke-DhCdp $DhEdge 'Input.dispatchKeyEvent' $dhP)
    [void](Invoke-DhCdp $DhEdge 'Input.dispatchKeyEvent' @{ type = 'keyUp'; key = $dhD[0]; code = $DhKey; windowsVirtualKeyCode = $dhD[1] })
}

function Invoke-DhKeyOn {
    param($DhEdge, [string]$DhSelector, [string]$DhKey)
    $dhSel = ConvertTo-Json -InputObject $DhSelector
    if (-not (Invoke-DhJs $DhEdge ("(function(){ var e = document.querySelector($dhSel); if (!e) { return 'false'; } e.focus(); return JSON.stringify(document.activeElement === e); })()"))) { return $false }
    Send-DhKey $DhEdge $DhKey
    return $true
}

function Invoke-DhDragPanel {
    param($DhEdge, [double]$DhToX)
    $dhAt = Get-DhSpot $DhEdge '#panel-edge'
    if ($null -eq $dhAt) { return $false }
    Send-DhMouse $DhEdge 'mousePressed' $dhAt.x $dhAt.y 1
    foreach ($dhPart in @(0.3, 0.7, 1.0)) { Send-DhMouse $DhEdge 'mouseMoved' ($dhAt.x + ($DhToX - $dhAt.x) * $dhPart) $dhAt.y 1 }
    Send-DhMouse $DhEdge 'mouseReleased' $DhToX $dhAt.y 0
    return $true
}

function Set-DhWindow {
    param($DhEdge, [int]$DhWidth, [int]$DhHeight)
    [void](Invoke-DhCdp $DhEdge 'Emulation.setDeviceMetricsOverride' @{ width = $DhWidth; height = $DhHeight; deviceScaleFactor = 1; mobile = $false })
}

# Unfolds the tree where the page shows it folded, as it does at first; nothing on a page whose tree
# does not fold.
function Open-DhTree {
    param($DhEdge)
    [void](Invoke-DhJs $DhEdge "(function(){ var b = document.querySelector('#tree-head button.fold[aria-expanded=`"false`"]'); if (b) { b.click(); } return JSON.stringify(!!b); })()")
}

# Loads the page again at its present address and waits until it shows the project again, then unfolds
# its tree; with -DhAsIs the tree is left as the page drew it.
function Invoke-DhReload {
    param($DhEdge, [string]$DhName, [switch]$DhAsIs)
    [void](Invoke-DhJs $DhEdge "(function(){ window.kdBeforeReload = 1; return JSON.stringify('ok'); })()")
    [void](Invoke-DhCdp $DhEdge 'Page.reload')
    $dhBack = Wait-DhUntil {
            try { (Invoke-DhJs $DhEdge "JSON.stringify(!window.kdBeforeReload && !!document.getElementById('project-name'))") -and ((Get-DhLook $DhEdge).name -eq $DhName) -and (@((Get-DhLook $DhEdge).lines).Count -gt 0) } catch { $false }
        } 20 250
    if ($dhBack -and -not $DhAsIs) { Open-DhTree $DhEdge }
    return $dhBack
}

# How many files of a browser profile's history and sessions hold a word, as UTF-8 or UTF-16.
function Get-DhHistoryCount {
    param([string]$DhProfile, [string]$DhWord)
    $dhLatin = [System.Text.Encoding]::GetEncoding(28591)
    $dhForms = @($DhWord, $dhLatin.GetString([System.Text.Encoding]::Unicode.GetBytes($DhWord)))
    $dhFiles = @(Get-ChildItem -LiteralPath (Join-Path $DhProfile 'Default') -Filter 'History*' -Force -File -ErrorAction SilentlyContinue)
    $dhFiles += @(Get-ChildItem -LiteralPath (Join-Path $DhProfile 'Default\Sessions') -Recurse -Force -File -ErrorAction SilentlyContinue)
    $dhHits = @()
    foreach ($dhF in $dhFiles) {
        $dhText = $dhLatin.GetString([System.IO.File]::ReadAllBytes($dhF.FullName))
        if (@($dhForms | Where-Object { $dhText.Contains($_) }).Count -gt 0) { $dhHits += $dhF.Name }
    }
    return [pscustomobject]@{ Files = $dhFiles.Count; Hits = $dhHits }
}

# flook: shared, two persons, ordered: W1 at the root with a phase delivered, one waiting, one under
# way, one planned and one abandoned; an epic holding W2, whose phase is the other person's, and W3,
# which has no phase, so planning it is an unowned item.
function New-DhLookFixture {
    $dhL = Join-Path $script:DhRoot 'fx\flook'
    New-DhRepo $dhL
    [void](Assert-DhK @('init-project', '-Path', $dhL, '-Title', 'look fixture'))
    [void](Assert-DhK @('add-goal', '-Path', $dhL, '-Id', 'G1', '-Text', 'the first goal'))
    [void](Assert-DhK @('add-goal', '-Path', $dhL, '-Id', 'G2', '-Text', 'the second goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhL, '-Id', 'W1', '-Title', 'root work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.1', '-Scope', 'done part', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.2', '-Scope', 'waiting part', '-Actor', 'external', '-RunOrder', '2'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.3', '-Scope', 'a part with a longer name, near the sixty characters shown', '-Actor', 'agent', '-RunOrder', '3'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.4', '-Scope', 'planned part', '-Actor', 'agent', '-RunOrder', '4'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.5', '-Scope', 'dropped part', '-Actor', 'agent', '-RunOrder', '5'))
    [void](Assert-DhK @('add-epic', '-Path', $dhL, '-Id', 'E1', '-Title', 'look epic', '-Groups', 'the later work', '-Parent', 'root'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhL, '-Id', 'W2', '-Title', 'epic work', '-Parent', 'E1', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhL, '-Id', 'W3', '-Title', 'work with no phase', '-Parent', 'E1', '-Goals', 'G2', '-Express'))
    Save-DhCommit $dhL 'project'
    [void](Assert-DhK @('share-progress', '-Path', $dhL))
    [void](Invoke-DhGit $dhL @('config', 'user.name', 'Person Bee'))
    [void](Assert-DhK @('join', '-Path', $dhL) -DhAs $script:DhHomeB)
    [void](Invoke-DhGit $dhL @('config', 'user.name', 'Dashboard Suite'))
    $dhBee = Get-DhPersonOf $dhL $script:DhHomeB
    if ($dhBee -eq '') { throw 'flook: the second person was not found' }
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W2.1', '-Scope', 'part of another person', '-Actor', 'agent', '-RunOrder', '1', '-Owner', $dhBee))
    Complete-DhPhase $dhL 'W1.1'
    [void](Assert-DhK @('set-waiting', '-Path', $dhL, '-Phase', 'W1.2', '-WaitingOn', 'the kdlook office', '-ReviewOn', '2099-03-04'))
    [void](Assert-DhK @('set-stage', '-Path', $dhL, '-Phase', 'W1.3', '-Stage', 'grounding'))
    [void](Assert-DhK @('abandon', '-Path', $dhL, '-Phase', 'W1.5', '-Detail', 'fixture'))
    Save-DhCommit $dhL 'work'
    return $dhL
}

function Invoke-DhLookCases {
    param([string]$DhEdgeExe, [hashtable]$DhOld)
    $script:DhLastSnap = Get-DhSnap
    $script:DhLastAct = 'after the second session'
    $dhFx = Invoke-DhAct 'build the look fixture' { New-DhLookFixture }
    $dhRep = Invoke-DhAct 'read the look fixture' { Get-DhReport $dhFx }
    $dhState = Get-DhProp $dhRep 'state' $null
    $dhPhases = @(Get-DhProp $dhState 'phases' @())
    $dhNodes = @(Get-DhProp $dhState 'nodes' @())
    $dhNextId = [string](Get-DhProp (Get-DhProp $dhRep 'next' $null) 'id' '')
    $dhOtherIds = @(foreach ($dhO in @(Get-DhProp $dhRep 'others' @())) { @($dhO.ids) })
    $dhFreeIds = @(foreach ($dhO in @(Get-DhProp $dhRep 'unowned' @())) { [string]$dhO.id })
    $dhStages = (@($dhPhases | ForEach-Object { "$($_.id)=$($_.stage)" }) -join ' ')
    Add-DhRow 'HARNESS-flook-report' (($dhStages -eq 'W1.1=delivered W1.2=waiting W1.3=grounding W1.4=planned W1.5=abandoned W2.1=planned') -and ($dhNextId -ne '') -and ($dhOtherIds -contains 'W2.1') -and ($dhFreeIds -contains 'W3')) "flook: [$dhStages]; next [$dhNextId], others [$($dhOtherIds -join ',')], unowned [$($dhFreeIds -join ',')]"

    # What a folded heading hides, from the report: the goals; a workstream's phases; every epic,
    # workstream and phase below an epic.
    $dhUnderE = @($dhNodes | Where-Object { [string]$_.parent -eq 'E1' } | ForEach-Object { [string]$_.id })
    $dhWantCount = [ordered]@{
        'goals'   = @(Get-DhProp $dhState 'goals' @()).Count
        'node:E1' = $dhUnderE.Count + @($dhPhases | Where-Object { $dhUnderE -contains [string]$_.ws }).Count
        'node:W1' = @($dhPhases | Where-Object { [string]$_.ws -eq 'W1' }).Count
    }

    $dhPort = Get-DhFreePort 47900 47999
    $dhSrv = Start-DhServer $dhPort
    $dhEdge = $null
    try {
        if ($dhSrv.Key -eq '') { throw "the third server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhEdge = Start-DhEdge $DhEdgeExe 'edge-profile-3'
        [void](Invoke-DhCdp $dhEdge 'Emulation.setFocusEmulationEnabled' @{ enabled = $true })
        Set-DhWindow $dhEdge 1400 800
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        $dhUse = @('flook', 'fquar', 'fone', 'fdone')
        $dhAllRead = Wait-DhUntil {
            $dhPg = Get-DhPage $dhEdge
            @($dhUse | Where-Object { $dhRow = Get-DhMenuRow $dhPg $_; $null -eq $dhRow -or [string]::IsNullOrEmpty($dhRow.local) }).Count -eq 0
        } 180 1000
        Add-DhRow 'HARNESS-third-page-shows-its-fixtures' $dhAllRead "fixtures read: $dhAllRead"
        if (-not $dhAllRead) { throw "the third page did not show its fixtures read in 180 s: $(Get-DhServerErr $dhSrv)" }
        $dhGo = {
            param([string]$DhName)
            Set-DhRoute $dhEdge "#p=$DhName"
            [void](Wait-DhUntil { $dhNow = Get-DhLook $dhEdge; $dhNow.name -eq $DhName -and @($dhNow.lines).Count -gt 0 } 20 250)
            Open-DhTree $dhEdge
            Get-DhLook $dhEdge
        }
        $dhShortOf = { param($DhLook, [string]$DhId) $dhLn = Get-DhOne $DhLook.lines 'id' $DhId; if ($null -eq $dhLn) { '' } else { [string]$dhLn.text } }

        # --- L4: the menu, shown in a fresh profile, hidden and shown by a click and two keys.
        $dhLk = Get-DhLook $dhEdge
        Add-DhRow 'L4-control-menu-shown-at-first' ($dhLk.menuShown -eq $true) "in a fresh profile the menu is drawn: $($dhLk.menuShown)"
        $dhSeq = @()
        [void](Invoke-DhClick $dhEdge '#menu-toggle'); $dhLk = Get-DhLook $dhEdge; $dhSeq += "$($dhLk.menuShown)/$($dhLk.toggle)"
        [void](Invoke-DhKeyOn $dhEdge '#menu-toggle' 'Enter'); $dhLk = Get-DhLook $dhEdge; $dhSeq += "$($dhLk.menuShown)/$($dhLk.toggle)"
        [void](Invoke-DhKeyOn $dhEdge '#menu-toggle' 'Space'); $dhLk = Get-DhLook $dhEdge; $dhSeq += "$($dhLk.menuShown)/$($dhLk.toggle)"
        Add-DhRow 'L4-case-menu-toggles' (($dhSeq -join ' ') -eq 'False/false True/true False/false') "drawn/aria-expanded after a click, Enter and Space: [$($dhSeq -join ' ')]"
        [void](& $dhGo 'flook')
        [void](Invoke-DhReload $dhEdge 'flook')
        $dhLk = Get-DhLook $dhEdge
        Add-DhRow 'L4-case-menu-kept-over-reload' (($dhLk.menuShown -eq $false) -and ($dhLk.toggle -eq 'false')) "after a reload with the menu hidden, drawn: $($dhLk.menuShown), aria-expanded [$($dhLk.toggle)]"
        [void](Invoke-DhClick $dhEdge '#menu-toggle')

        # --- L2: Goals folded at first and the rest open; each kind of heading by a click and two keys.
        $dhLk = Get-DhLook $dhEdge
        $dhFirst = @($dhWantCount.Keys | ForEach-Object { "$_=" + (Get-DhHeadText $dhLk $_) }) -join ' '
        $dhFirstWant = "goals=false|$($dhWantCount['goals']) hidden|False node:E1=true||True node:W1=true||True"
        Add-DhRow 'L2-case-first-shown' ($dhFirst -eq $dhFirstWant) "aria-expanded|count|list drawn, shown [$dhFirst], wanted [$dhFirstWant]"
        $dhBad = @()
        foreach ($dhKey in @($dhWantCount.Keys)) {
            $dhSel = "button[data-head=`"$dhKey`"]"
            $dhOpen = ($dhKey -ne 'goals')
            foreach ($dhBy in @('click', 'Enter', 'Space', 'click')) {
                if ($dhBy -eq 'click') { $dhDid = Invoke-DhClick $dhEdge $dhSel } else { $dhDid = Invoke-DhKeyOn $dhEdge $dhSel $dhBy }
                $dhOpen = -not $dhOpen
                $dhWant = $(if ($dhOpen) { 'true||True' } else { "false|$($dhWantCount[$dhKey]) hidden|False" })
                $dhGot = Get-DhHeadText (Get-DhLook $dhEdge) $dhKey
                if (-not $dhDid -or $dhGot -ne $dhWant) { $dhBad += "$dhKey after ${dhBy}: [$dhGot] wanted [$dhWant]" }
            }
        }
        Add-DhRow 'L2-case-toggles-and-counts' ($dhBad.Count -eq 0) "three headings, each by click, Enter, Space and click; hidden counts from the report [$((@($dhWantCount.Keys | ForEach-Object { "$_=$($dhWantCount[$_])" })) -join ' ')]; wrong: [$($dhBad -join ' || ')]"

        # --- L1: the waiting line.
        $dhW = Get-DhOne $dhPhases 'id' 'W1.2'
        $dhWho = [string](Get-DhProp $dhW 'waitingOn' ''); $dhWhen = [string](Get-DhProp $dhW 'reviewOn' '')
        $dhLine = & $dhShortOf (Get-DhLook $dhEdge) 'W1.2'
        Add-DhRow 'L1-case-waiting-line' (($dhWho -ne '') -and ($dhWhen -ne '') -and $dhLine.Contains($dhWho) -and $dhLine.Contains($dhWhen)) "stored waitingOn [$dhWho], reviewOn [$dhWhen]; W1.2's line [$dhLine]"

        # --- L6: the tints, and the same comparison with their rules taken out of the style sheet.
        $dhTint = {
            $dhNow = Get-DhLook $dhEdge
            $dhB = @{}
            foreach ($dhId in @('W1.1', 'W1.2', 'W1.3', 'W1.4', 'W1.5')) { $dhLn = Get-DhOne $dhNow.lines 'id' $dhId; $dhB[$dhId] = $(if ($null -eq $dhLn) { 'absent' } else { [string]$dhLn.back }) }
            [pscustomobject]@{
                Ok   = ($dhB['W1.1'] -ne $dhB['W1.3']) -and ($dhB['W1.1'] -ne $dhB['W1.4']) -and ($dhB['W1.3'] -ne $dhB['W1.4']) -and ($dhB['W1.2'] -eq $dhB['W1.3']) -and ($dhB['W1.5'] -eq $dhB['W1.4'])
                Text = "delivered $($dhB['W1.1']), waiting $($dhB['W1.2']), grounding $($dhB['W1.3']), planned $($dhB['W1.4']), abandoned $($dhB['W1.5'])"
            }
        }
        $dhT = & $dhTint
        Add-DhRow 'L6-case-tints' $dhT.Ok $dhT.Text
        $dhCut = Invoke-DhJs $dhEdge "(function(){ var n = 0; var s = document.styleSheets[0]; for (var i = s.cssRules.length - 1; i >= 0; i--) { if ((s.cssRules[i].selectorText || '').indexOf('data-progress') >= 0) { s.deleteRule(i); n++; } } return JSON.stringify(n); })()"
        $dhT = & $dhTint
        Add-DhRow 'L6-control-without-the-tint-rules' (-not $dhT.Ok) "with $dhCut tint rule(s) removed the comparison holds: $($dhT.Ok); $($dhT.Text)"
        [void](Invoke-DhReload $dhEdge 'flook')

        # --- L7: the lines at a tree width of 680 px and of 1200 px.
        $dhWide = { param([int]$DhPx) [void](Invoke-DhJs $dhEdge "(function(){ document.getElementById('project').style.width = '${DhPx}px'; return JSON.stringify('ok'); })()"); Get-DhLook $dhEdge }
        $dhLk = & $dhWide 680
        $dhBad = @()
        foreach ($dhLn in @($dhLk.lines)) {
            if (-not ($dhLn.link.shown -and $dhLn.short.shown -and $dhLn.stageBox.shown -and $dhLn.gates.shown)) { $dhBad += "$($dhLn.id) not drawn whole"; continue }
            if ([Math]::Abs($dhLn.link.mid - $dhLn.short.mid) -gt 6) { $dhBad += "$($dhLn.id): id and name on two rows" }
            if ($dhLn.stageBox.mid -lt $dhLn.link.bottom -or $dhLn.gates.mid -lt $dhLn.link.bottom) { $dhBad += "$($dhLn.id): stage or gates beside the id" }
            if ($dhLn.right -gt $dhLk.treeRight + 1) { $dhBad += "$($dhLn.id): $($dhLn.right) past the tree's $($dhLk.treeRight)" }
        }
        Add-DhRow 'L7-case-rows-at-680' (($dhLk.treeWidth -eq 680) -and (@($dhLk.lines).Count -eq 6) -and ($dhBad.Count -eq 0)) "tree $($dhLk.treeWidth) px, $(@($dhLk.lines).Count) lines (wanted 6); wrong: [$($dhBad -join ' || ')]"
        $dhLk = & $dhWide 1200
        $dhLn = Get-DhOne $dhLk.lines 'id' 'W1.4'
        $dhMids = $(if ($null -eq $dhLn) { @(0, 99) } else { @($dhLn.link.mid, $dhLn.short.mid, $dhLn.stageBox.mid, $dhLn.gates.mid) })
        $dhSpread = ($dhMids | Measure-Object -Maximum).Maximum - ($dhMids | Measure-Object -Minimum).Minimum
        Add-DhRow 'L7-control-one-row-at-1200' (($dhLk.treeWidth -eq 1200) -and ($dhSpread -le 6)) "tree $($dhLk.treeWidth) px; the middles of W1.4's id, name, stage and gates lie $dhSpread px apart"
        [void](& $dhWide 900)
        [void](Invoke-DhJs $dhEdge "(function(){ document.getElementById('project').style.width = ''; return JSON.stringify('ok'); })()")

        # --- L5: the links under Next.
        $dhLk = Get-DhLook $dhEdge
        $dhWantIds = @(@($dhNextId) + $dhOtherIds + $dhFreeIds | Where-Object { $_ -ne '' })
        $dhGotIds = @(@($dhLk.next) | ForEach-Object { [string]$_.text })
        $dhBad = @()
        foreach ($dhId in @($dhWantIds)) {
            $dhA = Get-DhOne $dhLk.next 'text' $dhId
            if ($null -eq $dhA) { $dhBad += "$dhId is no link" }
            elseif ($null -ne (Get-DhOne $dhPhases 'id' $dhId) -and $dhA.href -ne "#p=flook&ph=$dhId") { $dhBad += "$dhId leads to [$($dhA.href)]" }
        }
        Add-DhRow 'L5-case-each-id-a-link' (($dhBad.Count -eq 0) -and ($dhGotIds.Count -eq $dhWantIds.Count)) "the report's next, others and unowned [$($dhWantIds -join ' ')]; links [$($dhGotIds -join ' ')]; wrong: [$($dhBad -join ' || ')]"
        [void](Invoke-DhClick $dhEdge '#next-items li.other a')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.phase -eq 'W2.1' } 15 250)
        $dhLk = Get-DhLook $dhEdge
        Add-DhRow 'L5-case-phase-link-opens-panel' (($dhLk.panel.hidden -eq $false) -and ($dhLk.panel.phase -eq 'W2.1') -and $dhLk.url.EndsWith('#p=flook&ph=W2.1')) "after a click on W2.1's link the panel shows [$($dhLk.panel.phase)], address [$($dhLk.url)]"
        [void](& $dhGo 'flook')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.hidden } 15 250)
        Set-DhWindow $dhEdge 1400 320
        [void](Invoke-DhClick $dhEdge 'button[data-head="node:E1"]')
        $dhWas = Get-DhLook $dhEdge
        [void](Invoke-DhClick $dhEdge '#next-items li.unowned a')
        $dhLk = Get-DhLook $dhEdge
        $dhH3 = Get-DhOne $dhLk.heads 'key' 'node:W3'
        Add-DhRow 'L5-case-workstream-link-unfolds' (((Get-DhHeadText $dhWas 'node:E1') -like 'false|*') -and ((Get-DhHeadText $dhLk 'node:E1') -eq 'true||True') -and ($null -ne $dhH3) -and $dhH3.inWindow -and ($dhLk.focus -eq 'node:W3') -and ($dhLk.url -eq $dhWas.url)) "E1 before the click [$(Get-DhHeadText $dhWas 'node:E1')], after [$(Get-DhHeadText $dhLk 'node:E1')]; W3's heading in the window: $(if ($null -ne $dhH3) { $dhH3.inWindow } else { 'absent' }); focus [$($dhLk.focus)]; address unchanged: $($dhLk.url -eq $dhWas.url)"
        Set-DhWindow $dhEdge 1400 800

        # --- L3: a fold over a redraw and a reload, in a project of its own name.
        [void](Invoke-DhClick $dhEdge 'button[data-head="node:W1"]')
        $dhF0 = Get-DhHeadText (Get-DhLook $dhEdge) 'node:W1'
        [void](Invoke-DhAct 'rename a phase of flook' { Assert-DhK @('revise-phase', '-Path', $dhFx, '-Phase', 'W1.4', '-Scope', 'renamed part') })
        $dhDrawn = Wait-DhUntil { (& $dhShortOf (Get-DhLook $dhEdge) 'W1.4').Contains('renamed part') } 30 500
        $dhLk = Get-DhLook $dhEdge
        $dhF1 = Get-DhHeadText $dhLk 'node:W1'
        $dhFocus1 = $dhLk.focus
        [void](Invoke-DhReload $dhEdge 'flook')
        $dhF2 = Get-DhHeadText (Get-DhLook $dhEdge) 'node:W1'
        $dhOne = Get-DhHeadText (& $dhGo 'fone') 'node:W1'
        Add-DhRow 'L3-case-fold-kept' ($dhDrawn -and ($dhF0 -eq 'false|5 hidden|False') -and ($dhF1 -eq $dhF0) -and ($dhF2 -eq $dhF0) -and ($dhFocus1 -eq 'node:W1') -and ($dhOne -eq 'true||True')) "flook W1 folded [$dhF0], after a redraw [$dhF1] with the focus on [$dhFocus1], after a reload [$dhF2]; fone W1 [$dhOne]"

        # --- L5 control: a concluded project names nothing next.
        $dhLk = & $dhGo 'fdone'
        Add-DhRow 'L5-control-nothing-next-no-link' (($dhLk.name -eq 'fdone') -and (@($dhLk.next).Count -eq 0)) "links under Next of [$($dhLk.name)]: $(@($dhLk.next).Count)"

        # --- L13, first part: the quarantined project by the menu's link, by Next and by the address
        # the menu gives it, never by an address the suite writes with its name.
        [void](Invoke-DhClick $dhEdge '#menu li.project[data-project="fquar"] a.name')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).name -eq 'fquar' } 20 250)
        $dhM = Get-DhLook $dhEdge
        $dhCode = [string](Get-DhProp (Get-DhOne $dhM.menuHrefs 'p' 'fquar') 'href' '')
        [void](Invoke-DhClick $dhEdge '#next-items li.yours a')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.phase -eq 'W1.1' } 15 250)
        $dhN = Get-DhLook $dhEdge
        Add-DhRow 'L13-case-opened-by-code' (($dhM.name -eq 'fquar') -and ($dhCode -cmatch '^#p=q-[0-9a-f]{16}$') -and $dhM.url.EndsWith('/' + $dhCode) -and ($dhN.panel.phase -eq 'W1.1') -and $dhN.url.EndsWith('/' + $dhCode + '&ph=W1.1')) "by the menu: [$($dhM.name)] at [$($dhM.url)]; the menu's address [$dhCode]; by Next: panel [$($dhN.panel.phase)] at [$($dhN.url)]"
        $dhGoneRef = [string](Get-DhProp (Get-DhOne $dhM.menuHrefs 'p' 'fgone') 'href' '')
        $dhOneRef = [string](Get-DhProp (Get-DhOne $dhM.menuHrefs 'p' 'fone') 'href' '')
        Add-DhRow 'L13-case-unreadable-setting-coded' (($dhGoneRef -cmatch '^#p=q-[0-9a-f]{16}$') -and ($dhGoneRef -cne $dhCode) -and ($dhOneRef -ceq '#p=fone')) "fgone, whose folder is missing and whose quarantine is so unknown: [$dhGoneRef]; fone, whose quarantine is off: [$dhOneRef]"
        Set-DhRoute $dhEdge '#p=fone'
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).name -eq 'fone' } 20 250)
        Set-DhRoute $dhEdge $dhCode
        [void](Wait-DhUntil { $dhNow = Get-DhLook $dhEdge; $dhNow.name -eq 'fquar' -and @($dhNow.lines).Count -gt 0 } 20 250)

        # --- L3, a quarantined project: a fold over a redraw, not over a reload, and no name kept.
        Open-DhTree $dhEdge
        [void](Invoke-DhClick $dhEdge 'button[data-head="node:W1"]')
        [void](Invoke-DhAct 'rename the phase of fquar' { Assert-DhK @('revise-phase', '-Path', $DhOld.fquar, '-Phase', 'W1.1', '-Scope', 'renamed sensitive part') })
        $dhDrawn = Wait-DhUntil { (& $dhShortOf (Get-DhLook $dhEdge) 'W1.1').Contains('renamed sensitive') } 30 500
        $dhLk = Get-DhLook $dhEdge
        $dhF1 = Get-DhHeadText $dhLk 'node:W1'
        [void](Invoke-DhReload $dhEdge 'fquar')
        $dhLk2 = Get-DhLook $dhEdge
        $dhF2 = Get-DhHeadText $dhLk2 'node:W1'
        $dhNamed = $dhLk.kept.Contains('fquar') -or $dhLk2.kept.Contains('fquar')
        Add-DhRow 'L3-case-quarantined-fold-not-kept' ($dhDrawn -and ($dhF1 -eq 'false|1 hidden|False') -and ($dhF2 -eq 'true||True') -and (-not $dhNamed)) "fquar W1 after a redraw [$dhF1], after a reload [$dhF2]; its name in localStorage or sessionStorage: $dhNamed"
        Add-DhRow 'L3-case-storage-search-finds-flook' ($dhLk2.kept.Contains('flook')) "the same search for flook, a project of its own name: $($dhLk2.kept.Contains('flook'))"

        # --- L8: the side panel's width and Esc.
        [void](& $dhGo 'flook')
        Send-DhKey $dhEdge 'Escape'
        Start-Sleep -Milliseconds 500
        $dhUrl0 = (Get-DhLook $dhEdge).url
        Add-DhRow 'L8-control-esc-with-no-panel' ($dhUrl0.EndsWith('/#p=flook')) "address after Esc with no panel open [$dhUrl0]"
        Set-DhRoute $dhEdge '#p=flook&ph=W1.1'
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.phase -eq 'W1.1' } 15 250)
        $dhLk = Get-DhLook $dhEdge
        $dhWidths = @([Math]::Round($dhLk.panel.width))
        $dhWantW = @(460)
        # The pointer holds the middle of the edge, 5 px inside the panel: its border and half of 8 px.
        foreach ($dhX in @(800, 5, 1395, 500)) {
            [void](Invoke-DhDragPanel $dhEdge $dhX)
            $dhLk = Get-DhLook $dhEdge
            $dhWidths += [Math]::Round($dhLk.panel.width)
            $dhWantW += [Math]::Round([Math]::Max(360, [Math]::Min(1120, $dhLk.panel.right - $dhX + 5)))
        }
        [void](Invoke-DhReload $dhEdge 'flook')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.phase -eq 'W1.1' } 15 250)
        $dhWidths += [Math]::Round((Get-DhLook $dhEdge).panel.width)
        $dhWantW += $dhWantW[4]
        Set-DhWindow $dhEdge 1000 800
        [void](Invoke-DhReload $dhEdge 'flook')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.phase -eq 'W1.1' } 15 250)
        $dhWidths += [Math]::Round((Get-DhLook $dhEdge).panel.width)
        $dhWantW += 800
        $dhOff = @(for ($dhI = 0; $dhI -lt $dhWantW.Count; $dhI++) { if ([Math]::Abs($dhWidths[$dhI] - $dhWantW[$dhI]) -gt 2) { $dhI } })
        Add-DhRow 'L8-case-panel-width' (($dhOff.Count -eq 0) -and ($dhWantW[2] -eq 1120) -and ($dhWantW[3] -eq 360) -and ($dhWantW[1] -gt 460) -and ($dhWantW[1] -lt 1000)) "at first, dragged to the middle, past the widest, past the narrowest and to a wide place in a 1400 px window, after a reload, after one in a 1000 px window: [$($dhWidths -join ' ')], wanted [$($dhWantW -join ' ')]"
        Set-DhWindow $dhEdge 1400 800
        Send-DhKey $dhEdge 'Escape'
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).panel.hidden } 5 250)
        $dhLk = Get-DhLook $dhEdge
        Add-DhRow 'L8-case-esc-closes' (($dhLk.panel.hidden -eq $true) -and $dhLk.url.EndsWith('/#p=flook')) "after Esc the panel is hidden: $($dhLk.panel.hidden), address [$($dhLk.url)]"

        # --- L1 control: the wait cleared.
        [void](Invoke-DhAct 'clear the wait of flook W1.2' { Assert-DhK @('clear-waiting', '-Path', $dhFx, '-Phase', 'W1.2') })
        $dhCleared = Wait-DhUntil { $dhLn = Get-DhOne (Get-DhLook $dhEdge).lines 'id' 'W1.2'; $null -ne $dhLn -and $dhLn.stage -ne 'waiting' } 30 500
        $dhLine = & $dhShortOf (Get-DhLook $dhEdge) 'W1.2'
        Add-DhRow 'L1-control-wait-cleared' ($dhCleared -and (-not $dhLine.Contains($dhWho)) -and (-not $dhLine.Contains($dhWhen))) "W1.2's line after clear-waiting [$dhLine]"

        # --- L13, second part: the server started again on its port, its new key and the coded
        # address opened in the tab that is already open.
        Stop-DhServer $dhSrv
        $dhSrv = Start-DhServer $dhPort
        if ($dhSrv.Key -eq '') { throw "the third server did not come back on its port: $(Get-DhServerErr $dhSrv)" }
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = ($dhSrv.Url + '&' + $dhCode.TrimStart('#') + '&ph=W1.1') })
        $dhBack = Wait-DhUntil { $dhNow = Get-DhLook $dhEdge; $dhNow.name -eq 'fquar' -and $dhNow.panel.phase -eq 'W1.1' -and @($dhNow.lines).Count -gt 0 } 60 500
        $dhLk = Get-DhLook $dhEdge
        Add-DhRow 'L13-case-code-after-restart' ($dhBack -and $dhLk.url.EndsWith('/' + $dhCode + '&ph=W1.1')) "after the restart the open tab shows [$($dhLk.name)], panel [$($dhLk.panel.phase)], address [$($dhLk.url -replace '[0-9a-f]{64}', '<key>')]"
    }
    finally {
        Stop-DhServer $dhSrv
        Close-DhWindow
        $script:DhLastSnap = $null
        Stop-DhEdge $dhEdge
    }

    # --- L13, the browser closed: what its history and sessions hold.
    $dhQ = Get-DhHistoryCount $dhEdge.Profile 'fquar'
    $dhO = Get-DhHistoryCount $dhEdge.Profile 'fone'
    Add-DhRow 'L13-case-no-name-in-history' (($dhQ.Files -gt 0) -and ($dhO.Hits.Count -gt 0) -and ($dhQ.Hits.Count -eq 0)) "$($dhQ.Files) history and session files; holding fquar: [$($dhQ.Hits -join ', ')]"
    Add-DhRow 'L13-control-search-finds-fone' ($dhO.Hits.Count -gt 0) "holding fone: [$($dhO.Hits -join ', ')]"
}

# ---------------------------------------------------------------------------
# The sessions: a project with made-up transcripts, and the list the page opens on
# ---------------------------------------------------------------------------

$DhListExpr = @'
JSON.stringify((function () {
  function txt(e) { return e ? e.textContent : ''; }
  function attr(e, a) { return e ? (e.getAttribute(a) || '') : ''; }
  function all(root, sel, f) { return root ? Array.prototype.map.call(root.querySelectorAll(sel), f) : []; }
  function drawn(e) { return !!e && e.getClientRects().length > 0; }
  function top(e) { return drawn(e) ? e.getBoundingClientRect().top + window.scrollY : -1; }
  function byKind(root, sel, a) { var o = {}; all(root, sel, function (e) { o[attr(e, a)] = txt(e); }); return o; }
  function day(e) { return attr(e.closest('.day'), 'data-day'); }
  function cardOf(li) {
    var b = li.querySelector('button.choose');
    return { id: attr(li, 'data-session'), day: day(li), phases: attr(li, 'data-phases'), cost: attr(li, 'data-cost'), costText: txt(li.querySelector('.card-head .cost')),
             when: txt(li.querySelector('.when')), facts: txt(li.querySelector('.facts')), context: txt(li.querySelector('.context')), setUp: txt(li.querySelector('.set-up')),
             rows: all(li, '.touched', function (t) {
               return attr(t, 'data-phase') + ':' + all(t, '.dot', function (d) { return attr(d, 'data-gate') + '=' + attr(d, 'data-verdict'); }).join(',') + ':' +
                 all(t, '.mark', function (m) { return attr(m, 'data-mark') + '=' + txt(m); }).join(',');
             }),
             lines: byKind(li, '.more-lines li', 'data-line'), lit: attr(li, 'data-lit'), chosen: attr(li, 'data-chosen'), pressed: attr(b, 'aria-pressed') };
  }
  var project = document.getElementById('project');
  var list = document.getElementById('list');
  var note = document.getElementById('list-note');
  var tree = document.getElementById('tree');
  var lanes = document.getElementById('lanes');
  var lit = document.querySelector('#list li.card[data-lit]');
  var frame = list ? list.getBoundingClientRect() : null;
  var spot = lit ? lit.getBoundingClientRect() : null;
  return {
    name: txt(document.getElementById('project-name')), text: txt(project), has: !!list,
    listTop: top(list), treeHeadTop: top(document.getElementById('tree-head')), lanesTop: top(lanes), treeShown: drawn(tree), lanesShown: drawn(lanes),
    days: all(list, '.day', function (d) { return attr(d, 'data-day'); }),
    parts: list ? Array.prototype.map.call(list.children, function (c) { return c.id || c.className; }) : [],
    cards: all(list, 'li.card', cardOf),
    plain: all(list, 'li.session-line', function (li) { return { id: attr(li, 'data-session'), day: day(li), cost: attr(li, 'data-cost'), text: txt(li), setUp: txt(li.querySelector('.set-up')) }; }),
    none: all(list, 'li.no-session', function (li) { return { id: attr(li, 'data-phase'), day: day(li), apart: !!li.closest('#undated'), why: txt(li.querySelector('.why')), stage: txt(li.querySelector('.stage')), cost: txt(li.querySelector('.cost')) }; }),
    ahead: all(document, '#ahead li.ahead', function (li) {
      return { id: attr(li, 'data-phase'), stage: attr(li, 'data-stage'), begun: txt(li.querySelector('.begun')), owner: attr(li, 'data-owner'), ownerText: txt(li.querySelector('.owner')),
               yourNext: attr(li, 'data-your-next'), nextOf: attr(li, 'data-next-of'), cost: txt(li.querySelector('.cost')),
               reasons: all(li, '.reason', function (r) { return attr(r, 'data-reason'); }).join(',') };
    }),
    marker: txt(document.getElementById('marker')), markerIds: all(document, '#marker #next-items a', txt),
    note: byKind(note, 'div', 'data-note'), total: attr(note, 'data-total'), own: attr(note, 'data-own'),
    lines: all(tree, 'li.phase', function (li) { var c = li.querySelector('.cost'); return { id: attr(li, 'data-phase'), cost: attr(c, 'data-cost'), text: txt(c) }; }),
    boxes: all(tree, 'li.sessions', function (li) {
      return { ws: attr(li, 'data-ws'), total: attr(li, 'data-total'), open: attr(li.querySelector('button.fold'), 'aria-expanded'), cards: all(li, 'li.card', function (c) { return attr(c, 'data-session') + '@' + day(c); }).join(' ') };
    }),
    blocks: all(lanes, '.block', function (b) { return { id: attr(b, 'data-phase'), lit: attr(b, 'data-lit'), chosen: attr(b, 'data-chosen'), button: !!b.querySelector('button.choose') }; }),
    litInView: !!spot && spot.top >= frame.top - 1 && spot.top < frame.bottom && spot.top >= 0 && spot.top < window.innerHeight,
    planted: document.querySelector('#dashprobe, kdlistmark') === null ? 'none' : 'found'
  };
})())
'@

# One field of the entry with an id; '' when the page has no such entry.
function Get-DhOf { param($DhShown, [string]$DhId, [string]$DhField) return (Get-DhProp (Get-DhOne $DhShown 'id' $DhId) $DhField) }

function Get-DhList { param($DhEdge) return (Invoke-DhJs $DhEdge $DhListExpr) }

# Example session ids, and the lines of a transcript as Claude Code writes them.
function Get-DhSessionId { param([int]$DhN) return ('{0:d8}-2222-4222-8222-222222222222' -f $DhN) }

$script:DhTurnSerial = 0
function New-DhTurn {
    param([datetime]$DhAt, [string]$DhCwd, [string]$DhMode = 'default', [string]$DhEntry = 'cli', $DhContent = 'a prompt')
    $script:DhTurnSerial++
    return [ordered]@{ type = 'user'; isSidechain = $false; uuid = ('00000000-0000-4000-9000-{0:x12}' -f $script:DhTurnSerial); timestamp = $DhAt.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
        permissionMode = $DhMode; entrypoint = $DhEntry; cwd = $DhCwd; message = [ordered]@{ role = 'user'; content = $DhContent } }
}

# One response. Tokens: input, cache read, 5-minute write, 1-hour write, output.
function New-DhReply {
    param([datetime]$DhAt, [string]$DhCwd, [int[]]$DhTokens, [string]$DhModel = 'claude-opus-5-5', [string]$DhEffort = 'medium', [bool]$DhSide = $false, [string]$DhRuns = '')
    $script:DhTurnSerial++
    $dhKey = '{0:x8}' -f $script:DhTurnSerial
    $dhBlocks = @([ordered]@{ type = 'text'; text = 'a reply' })
    if ($DhRuns -ne '') { $dhBlocks += [ordered]@{ type = 'tool_use'; id = "toolu_$dhKey"; name = 'Bash'; input = [ordered]@{ command = $DhRuns } } }
    return [ordered]@{ type = 'assistant'; isSidechain = $DhSide; uuid = ('00000000-0000-4000-9000-{0:x12}' -f $script:DhTurnSerial); timestamp = $DhAt.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
        requestId = "req_$dhKey"; effort = $DhEffort; cwd = $DhCwd
        message = [ordered]@{ id = "msg_$dhKey"; type = 'message'; role = 'assistant'; model = $DhModel; content = $dhBlocks
            usage = [ordered]@{ input_tokens = $DhTokens[0]; cache_read_input_tokens = $DhTokens[1]; cache_creation_input_tokens = ($DhTokens[2] + $DhTokens[3]); output_tokens = $DhTokens[4]
                cache_creation = [ordered]@{ ephemeral_5m_input_tokens = $DhTokens[2]; ephemeral_1h_input_tokens = $DhTokens[3] }
                service_tier = 'standard'; inference_geo = 'global'; speed = 'standard' } } }
}

# A response of no tokens that runs one state-tool command, and the line the tool printed for it.
function New-DhCommand {
    param([datetime]$DhAt, [string]$DhCwd, [string]$DhVerbText, [string]$DhSaid)
    $dhRan = New-DhReply $DhAt $DhCwd @(0, 0, 0, 0, 0) -DhRuns ('powershell.exe -NoProfile -File "C:/k/keel-state.ps1" ' + $DhVerbText)
    $dhRan
    New-DhTurn $DhAt $DhCwd -DhContent @([ordered]@{ type = 'tool_result'; tool_use_id = $dhRan.message.content[1].id; content = "KEEL: $DhSaid" })
}

function New-DhVerdictCommand {
    param([datetime]$DhAt, [string]$DhCwd, [string]$DhPhase, [string]$DhGate, [string]$DhVerdict)
    New-DhCommand $DhAt $DhCwd "record-verdict -Phase $DhPhase -Gate $DhGate -Verdict $DhVerdict" "$DhPhase gate '$DhGate' = $DhVerdict (recorded $($DhAt.ToString('yyyy-MM-ddTHH:mm:ss')))."
}

function Add-DhTranscript {
    param([string]$DhCwd, [string]$DhSession, $DhLines, [string]$DhAgent = '')
    $dhFile = Join-Path $script:DhHome ('.claude\projects\' + ($DhCwd -replace '[^A-Za-z0-9]', '-') + '\' + $DhSession)
    if ($DhAgent -ne '') { $dhFile = Join-Path $dhFile "subagents\agent-$DhAgent" }
    $dhFile += '.jsonl'
    New-Item -ItemType Directory -Path (Split-Path -Parent $dhFile) -Force | Out-Null
    $dhText = @($DhLines | ForEach-Object { ConvertTo-Json -InputObject $_ -Depth 8 -Compress }) -join "`n"
    [System.IO.File]::AppendAllText($dhFile, "$dhText`n", (New-Object System.Text.UTF8Encoding($false)))
}

# The records the reader stored for a project, by session, each with 'touched': the phases one of its
# commands moved, in the order it first did.
function Get-DhStored {
    param([string]$DhName)
    $dhOut = @{}
    foreach ($dhF in @(Get-ChildItem -LiteralPath (Join-Path $script:DhHome ".keel\dashboard\sessions\$DhName") -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        $dhR = [System.IO.File]::ReadAllText($dhF.FullName) | ConvertFrom-Json
        $dhIds = @()
        foreach ($dhC in @($dhR.commands)) { if (($DhMovingVerbs -contains $dhC.verb) -and ($dhIds -notcontains $dhC.id)) { $dhIds += [string]$dhC.id } }
        $dhR | Add-Member -NotePropertyName touched -NotePropertyValue $dhIds
        $dhOut[[string]$dhR.session] = $dhR
    }
    return $dhOut
}
$DhMovingVerbs = @('record-verdict', 'set-stage', 'new-iteration', 'set-waiting', 'clear-waiting', 'hand-over', 'lift-cap')

function Get-DhShareCost {
    param($DhShare)
    return ([decimal]$DhShare.main.cost + [decimal]$DhShare.subagents.cost)
}

# What each phase cost over the stored records.
function Get-DhPhaseCosts {
    param($DhStored)
    $dhOut = @{}
    foreach ($dhR in @($DhStored.Values)) {
        foreach ($dhS in @($dhR.phases)) { if ($null -ne $dhS) { $dhOut[[string]$dhS.id] = [decimal]$dhOut[[string]$dhS.id] + (Get-DhShareCost $dhS) } }
    }
    return $dhOut
}

function Test-DhMoney {
    param([string]$DhShown, [decimal]$DhWant)
    if ($DhShown -eq '') { return $false }
    return ([Math]::Abs([decimal]::Parse($DhShown, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture) - $DhWant) -lt 0.0000001)
}

function Get-DhMoneyText {
    param([decimal]$DhCost)
    if ($DhCost -gt 0 -and $DhCost -lt 0.005) { return 'under $0.01' }
    return '$' + [Math]::Round($DhCost, 2, [MidpointRounding]::AwayFromZero).ToString('#,##0.00', [System.Globalization.CultureInfo]::InvariantCulture)
}

function Get-DhNumber { param($DhValue) return ([long]$DhValue).ToString('#,##0', [System.Globalization.CultureInfo]::InvariantCulture) }

# A record's time on this machine's clock.
# A time with no zone, as the state tool writes one, is this machine's already.
function Get-DhLocal {
    param([string]$DhIso)
    $dhAt = [DateTime]::Parse($DhIso, [System.Globalization.CultureInfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::RoundtripKind)
    if ($dhAt.Kind -eq [DateTimeKind]::Utc) { return $dhAt.ToLocalTime() }
    return $dhAt
}

# One line for a card as a stored record and the report say it must read, and the same line for a card
# as the page shows it: what a record holds and the card does not say in these words is a difference.
function Get-DhWantCard {
    param($DhRec, $DhStored, $DhVerdicts)
    $dhWords = @{ 'DONE' = 'sent=sent something out'; 'N/A' = 'sent-nothing=nothing to send out'; 'DEFERRED' = 'sent-held=sending held back'; '' = 'sent-unknown=enact step recorded' }
    $dhRows = @(foreach ($dhId in @($DhRec.touched)) {
        $dhDots = @(); $dhMarks = @()
        foreach ($dhG in @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')) {
            $dhMine = @(@($DhRec.commands) | Where-Object { $_.verb -eq 'record-verdict' -and $_.id -eq $dhId -and $_.gate -eq $dhG })
            if ($dhMine.Count -eq 0) { continue }
            $dhLast = @($DhStored.Values | ForEach-Object { $_.commands } | Where-Object { $_.verb -eq 'record-verdict' -and $_.id -eq $dhId -and $_.gate -eq $dhG } | ForEach-Object { [string]$_.at } | Sort-Object)[-1]
            $dhShown = ''
            if ([string]$dhMine[-1].at -eq $dhLast) { $dhShown = [string]$DhVerdicts["$dhId $dhG"] }
            $dhDots += "$dhG=$dhShown"
            if ($dhG -eq 'enact') { $dhMarks += $dhWords[$dhShown] }
            if ($dhG -eq 'record' -and [string]$DhVerdicts["$dhId kind"] -eq 'replan') { $dhMarks += 'replan=changed the plan' }
        }
        '{0}:{1}:{2}' -f $dhId, ($dhDots -join ','), ($dhMarks -join ',')
    })
    $dhFrom = Get-DhLocal $DhRec.start; $dhTo = Get-DhLocal $DhRec.end
    $dhMin = [int][Math]::Round(($dhTo - $dhFrom).TotalMinutes, [MidpointRounding]::AwayFromZero)
    $dhLong = $(if ($dhMin -lt 1) { 'under a minute' } elseif ($dhMin -ge 60) { "$([Math]::Floor($dhMin / 60)) h $($dhMin % 60) min" } else { "$dhMin min" })
    $dhIn = [System.Globalization.CultureInfo]::InvariantCulture
    $dhWhen = $dhFrom.ToString('HH:mm', $dhIn) + ' to ' + $(if ($dhFrom.Date -ne $dhTo.Date) { $dhTo.ToString('d MMM', $dhIn) + ' ' }) + $dhTo.ToString('HH:mm', $dhIn) + ", $dhLong"
    if (@($DhRec.days).Count -gt 1) { $dhWhen += ", on $(@($DhRec.days).Count) days: " + (@($DhRec.days | ForEach-Object { [DateTime]::ParseExact($_, 'yyyy-MM-dd', $dhIn).ToString('d MMM', $dhIn) }) -join ', ') }
    $dhFacts = @()
    if (@($DhRec.modes).Count) { $dhFacts += 'mode ' + (@($DhRec.modes) -join ', ') }
    $dhFacts += @($DhRec.models) -join ', '
    if (@($DhRec.efforts).Count) { $dhFacts += 'effort ' + (@($DhRec.efforts) -join ', ') }
    $dhPacks = [int]$DhRec.context.compactions
    $dhPacked = $(if ($dhPacks -eq 0) { 'no compaction' } elseif ($dhPacks -eq 1) { '1 compaction' } else { "$dhPacks compactions" })
    return (@($DhRec.session, @($DhRec.days)[0], $dhWhen, ($dhRows -join ' / '), ($dhFacts -join '; '),
            "context $(Get-DhNumber $DhRec.context.last) tokens at the end, $(Get-DhNumber $DhRec.context.peak) at its peak; $dhPacked", (Get-DhMoneyText $DhRec.total.cost)) -join ' # ')
}

function Get-DhShownCard {
    param($DhCard)
    return (@($DhCard.id, $DhCard.day, $DhCard.when, (@($DhCard.rows) -join ' / '), $DhCard.facts, $DhCard.context, ($DhCard.costText -replace ' and [0-9].*$', '')) -join ' # ')
}

# flist: shared, two persons, ordered W2, W1, W3, W4 with one started phase placed on its own after W3.
# W1: a phase delivered, one abandoned with no verdict, one delivered that no session here names, one
# planned. W2: one started and one planned. W3: one of the other person's. W4: a re-plan delivered, one
# planned, and one delivered that a session only revised. ftwo: one person, one phase; the stand-in
# reader fails for it. fhid: quarantined.
function New-DhListFixture {
    param([string]$DhMarker)
    $dhL = Join-Path $script:DhRoot 'fxl\flist'
    New-DhRepo $dhL
    [void](Assert-DhK @('init-project', '-Path', $dhL, '-Title', 'list fixture'))
    [void](Assert-DhK @('add-goal', '-Path', $dhL, '-Id', 'G1', '-Text', 'the only goal'))
    foreach ($dhN in 1..4) { [void](Assert-DhK @('add-workstream', '-Path', $dhL, '-Id', "W$dhN", '-Title', "work $dhN", '-Parent', 'root', '-Goals', 'G1', '-Express')) }
    [void](Assert-DhK @('order', '-Path', $dhL, '-Set', 'W2,W1,W3,W4'))
    Save-DhCommit $dhL 'project'
    [void](Assert-DhK @('share-progress', '-Path', $dhL))
    [void](Invoke-DhGit $dhL @('config', 'user.name', 'Person Bee'))
    [void](Assert-DhK @('join', '-Path', $dhL) -DhAs $script:DhHomeB)
    [void](Invoke-DhGit $dhL @('config', 'user.name', 'Dashboard Suite'))
    $dhBee = Get-DhPersonOf $dhL $script:DhHomeB
    if ($dhBee -eq '') { throw 'flist: the second person was not found' }
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.1', '-Scope', "$DhMarker built part", '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.2', '-Scope', 'dropped part', '-Actor', 'agent', '-RunOrder', '2'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.3', '-Scope', 'part done elsewhere', '-Actor', 'agent', '-RunOrder', '3'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W2.1', '-Scope', 'part under way', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W2.2', '-Scope', 'part after it', '-Actor', 'agent', '-RunOrder', '2'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W1.4', '-Scope', 'part that waits', '-Actor', 'agent', '-RunOrder', '4', '-Needs', 'W2.1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W3.1', '-Scope', 'part of another person', '-Actor', 'agent', '-RunOrder', '1', '-Owner', $dhBee))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W4.1', '-Kind', 'replan', '-Scope', 'Re-plan it', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W4.3', '-Scope', 'part only revised here', '-Actor', 'agent', '-RunOrder', '3'))
    [void](Assert-DhK @('add-phase', '-Path', $dhL, '-Phase', 'W4.2', '-Scope', 'part after the re-plan', '-Actor', 'agent', '-RunOrder', '4'))
    Complete-DhPhase $dhL 'W1.1' -DhEnact 'DONE'
    Complete-DhPhase $dhL 'W1.3'
    Complete-DhPhase $dhL 'W4.1'
    Complete-DhPhase $dhL 'W4.3'
    [void](Assert-DhK @('abandon', '-Path', $dhL, '-Phase', 'W1.2', '-Detail', 'fixture'))
    [void](Assert-DhK @('set-stage', '-Path', $dhL, '-Phase', 'W2.1', '-Stage', 'grounding'))
    $dhIn = Get-DhFolderOf $dhL 'W2.1'
    Set-DhFile (Join-Path $dhIn 'enact-record.md') "Reversible: none`nObservable: no`n"
    [void](Assert-DhK @('record-verdict', '-Path', $dhL, '-Phase', 'W2.1', '-Gate', 'enact', '-Verdict', 'DEFERRED', '-Reversible', 'none', '-Observable', 'no'))
    [void](Assert-DhK @('order', '-Path', $dhL, '-Id', 'W2.1', '-After', 'W3'))
    Save-DhCommit $dhL 'work'

    $dhT = Join-Path $script:DhRoot 'fxl\ftwo'
    $dhH = Join-Path $script:DhRoot 'fxl\fhid'
    foreach ($dhP in @(@($dhT, @()), @($dhH, @('-Quarantine')))) {
        New-Item -ItemType Directory -Path $dhP[0] -Force | Out-Null
        [void](Assert-DhK (@('init-project', '-Path', $dhP[0], '-Title', 'small fixture', '-NoGit') + $dhP[1]))
        [void](Assert-DhK @('add-goal', '-Path', $dhP[0], '-Id', 'G1', '-Text', 'fixture goal'))
        [void](Assert-DhK @('add-workstream', '-Path', $dhP[0], '-Id', 'W1', '-Title', 'some work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
        [void](Assert-DhK @('add-phase', '-Path', $dhP[0], '-Phase', 'W1.1', '-Scope', 'a phase', '-Actor', 'agent', '-RunOrder', '1'))
    }
    return [pscustomobject]@{ List = $dhL; Two = $dhT; Hid = $dhH; Bee = $dhBee }
}

# Six sessions of flist: 1 over a midnight, with a subagent, a compaction and the first recording of
# two gates another session recorded again; 2 of two workstreams, the last recording of all of W1.1's
# gates, a second before each time the report holds; 3 and 4 of no phase; 5 with responses of a model
# that has no rate; 6 the re-plan's gates and the held-back enact of W2.1.
function New-DhListTranscripts {
    param($DhFx, $DhRep)
    $dhL = $DhFx.List
    $dhTold = @{}
    foreach ($dhPh in @($DhRep.state.phases)) {
        foreach ($dhG in @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')) {
            $dhE = Get-DhProp (Get-DhProp $dhPh 'gates' $null) $dhG $null
            if ($null -ne $dhE) { $dhTold["$($dhPh.id) $dhG"] = $dhE }
        }
    }
    $dhAtOf = { param([string]$DhKey) ([DateTime]::Parse([string]$dhTold[$DhKey].at, [System.Globalization.CultureInfo]::InvariantCulture)).AddSeconds(-1) }
    $dhD = [DateTime]::new(2026, 3, 10, 22, 50, 0, [DateTimeKind]::Local)
    $dhIds = @(1..7 | ForEach-Object { Get-DhSessionId $_ })
    Add-DhTranscript $dhL $dhIds[0] @(
        (New-DhTurn $dhD $dhL 'default'),
        (New-DhReply $dhD.AddMinutes(1) $dhL @(1000, 0, 0, 0, 1000)),
        (New-DhCommand $dhD.AddMinutes(2) $dhL 'set-stage -Phase W1.1 -Stage grounding' 'W1.1 -> grounding'),
        ([ordered]@{ type = 'system'; subtype = 'compact_boundary'; isSidechain = $false; timestamp = $dhD.AddMinutes(60).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ'); cwd = $dhL; content = 'x' }),
        (New-DhTurn $dhD.AddMinutes(89) $dhL 'plan'),
        (New-DhReply $dhD.AddMinutes(90) $dhL @(500, 8000, 100, 200, 300) 'claude-opus-5-6' 'high'),
        (New-DhVerdictCommand $dhD.AddMinutes(100) $dhL 'W1.1' 'ground' 'DONE'),
        (New-DhVerdictCommand $dhD.AddMinutes(101) $dhL 'W1.1' 'enact' 'DONE'),
        (New-DhReply $dhD.AddMinutes(102) $dhL @(400, 2000, 0, 0, 100) 'claude-opus-5-6' 'high') | ForEach-Object { $_ })
    Add-DhTranscript $dhL $dhIds[0] @((New-DhReply $dhD.AddMinutes(92) $dhL @(2000, 0, 0, 0, 2000) 'claude-sonnet-5-6' 'low' $true)) 'a1'
    $dhFirst = & $dhAtOf 'W1.1 ground'
    Add-DhTranscript $dhL $dhIds[1] @(@(
        (New-DhTurn $dhFirst.AddSeconds(-50) $dhL 'auto' 'claude-vscode'),
        (New-DhReply $dhFirst.AddSeconds(-40) $dhL @(3000, 0, 0, 0, 1000)),
        (New-DhCommand $dhFirst.AddSeconds(-30) $dhL 'set-stage -Phase W2.1 -Stage grounding' 'W2.1 -> grounding'),
        (New-DhReply $dhFirst.AddSeconds(-20) $dhL @(10000, 0, 0, 0, 5000))
        foreach ($dhG in @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')) { New-DhVerdictCommand (& $dhAtOf "W1.1 $dhG") $dhL 'W1.1' $dhG $dhTold["W1.1 $dhG"].verdict }
        (New-DhCommand (& $dhAtOf 'W1.1 record').AddMilliseconds(500) $dhL 'add-phase -Phase W2.2 -Scope x -Actor agent' 'Added phase W2.2 (actor: agent, order: 2).')
        ) | ForEach-Object { $_ })
    Add-DhTranscript $dhL $dhIds[2] @(
        (New-DhTurn $dhD.AddDays(2) $dhL),
        (New-DhReply $dhD.AddDays(2).AddMinutes(1) $dhL @(100000, 0, 0, 0, 1000)),
        (New-DhCommand $dhD.AddDays(2).AddMinutes(2) $dhL 'revise-phase -Phase W4.3 -Scope y' 'Revised W4.3.'),
        (New-DhCommand $dhD.AddDays(2).AddMinutes(3) $dhL 'add-workstream -Id W4 -Title z' 'Added workstream W4 -> G1.') | ForEach-Object { $_ })
    Add-DhTranscript $dhL $dhIds[3] @((New-DhTurn $dhD.AddDays(2).AddHours(-5) $dhL), (New-DhReply $dhD.AddDays(2).AddHours(-4) $dhL @(50000, 0, 0, 0, 2000)))
    Add-DhTranscript $dhL $dhIds[4] @(
        (New-DhTurn $dhD.AddDays(3) $dhL),
        (New-DhReply $dhD.AddDays(3).AddMinutes(1) $dhL @(20000, 0, 0, 0, 1000)),
        (New-DhReply $dhD.AddDays(3).AddMinutes(2) $dhL @(1000, 0, 0, 0, 1000) '<kdlistmark>'),
        (New-DhReply $dhD.AddDays(3).AddMinutes(3) $dhL @(1000, 0, 0, 0, 1000) '<kdlistmark>'),
        (New-DhCommand $dhD.AddDays(3).AddMinutes(4) $dhL 'set-stage -Phase W2.1 -Stage grounding' 'W2.1 -> grounding') | ForEach-Object { $_ })
    Add-DhTranscript $dhL $dhIds[5] @(@(
        (New-DhTurn (& $dhAtOf 'W4.1 ground').AddSeconds(-5) $dhL),
        (New-DhReply (& $dhAtOf 'W4.1 ground').AddSeconds(-3) $dhL @(30000, 0, 0, 0, 1000))
        foreach ($dhG in @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')) { New-DhVerdictCommand (& $dhAtOf "W4.1 $dhG") $dhL 'W4.1' $dhG $dhTold["W4.1 $dhG"].verdict }
        (New-DhVerdictCommand (& $dhAtOf 'W2.1 enact') $dhL 'W2.1' 'enact' 'DEFERRED')
        ) | ForEach-Object { $_ })
    return $dhIds
}

# The stand-in reader's log: one entry per run of a project, with when it began and ended.
function Get-DhReaderRuns {
    param([string]$DhName)
    $dhOut = @()
    if (-not (Test-Path -LiteralPath $script:DhReaderLog)) { return $dhOut }
    foreach ($dhL in @(Get-Content -LiteralPath $script:DhReaderLog -Encoding UTF8)) {
        $dhPart = $dhL -split "`t"
        if ($dhPart.Count -ne 3 -or $dhPart[2] -ne $DhName) { continue }
        $dhAt = [DateTime]::Parse($dhPart[0], $null, [System.Globalization.DateTimeStyles]::RoundtripKind).ToUniversalTime()
        if ($dhPart[1] -eq 'begin') { $dhOut += [pscustomobject]@{ Begin = $dhAt; End = $null } }
        elseif ($dhOut.Count -gt 0) { $dhOut[-1].End = $dhAt }
    }
    return $dhOut
}

function Invoke-DhListCases {
    param([string]$DhMarker, [string]$DhEdgeExe)
    # A home and a fixture folder of its own, so that nothing the sessions before it made is read here.
    $script:DhHome = Join-Path $script:DhRoot 'home-list'
    $script:DhHomeB = Join-Path $script:DhRoot 'home-list-b'
    New-Item -ItemType Directory -Path $script:DhHome, $script:DhHomeB, (Join-Path $script:DhRoot 'fxl') -Force | Out-Null
    $script:DhWatched = @($script:DhHome, (Join-Path $script:DhRoot 'fxl'))
    $script:DhLastSnap = Get-DhSnap
    $script:DhLastAct = 'before the sessions fixture'
    $dhFx = Invoke-DhAct 'build the sessions fixture' { New-DhListFixture $DhMarker }
    $dhRep = Invoke-DhAct 'read the sessions fixture' { Get-DhReport $dhFx.List }
    $dhStages = (@($dhRep.state.phases | ForEach-Object { "$($_.id)=$($_.stage)" }) | Sort-Object) -join ' '
    Add-DhRow 'HARNESS-flist-report' (($dhStages -match 'W1\.1=delivered W1\.2=abandoned W1\.3=delivered W1\.4=planned') -and ($dhStages -match 'W2\.2=planned W3\.1=planned W4\.1=delivered W4\.2=planned W4\.3=delivered') -and ($dhStages -notmatch 'W2\.1=(planned|delivered)')) "flist: [$dhStages]"
    $dhIds = Invoke-DhAct 'write the transcripts' { New-DhListTranscripts $dhFx $dhRep }
    $dhVerdicts = @{}
    foreach ($dhPh in @($dhRep.state.phases)) {
        $dhVerdicts["$($dhPh.id) kind"] = [string](Get-DhProp $dhPh 'kind' '')
        foreach ($dhG in @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')) { $dhVerdicts["$($dhPh.id) $dhG"] = [string](Get-DhProp (Get-DhProp (Get-DhProp $dhPh 'gates' $null) $dhG $null) 'verdict' '') }
    }

    # The reader waits 20 s for flist and exits 5 for ftwo.
    Set-DhFile $script:DhReaderModes "flist=20`nftwo=fail`n"
    $dhPort = Get-DhFreePort 47600 47699
    $dhSrv = Start-DhServer $dhPort
    $dhEdge = $null
    try {
        if ($dhSrv.Key -eq '') { throw "the fourth server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhK = @{ 'X-Keel-Key' = $dhSrv.Key }

        # --- S7: the overview while the reader for flist runs, with a change to read in that time.
        [void](Wait-DhUntil { @(Get-DhReaderRuns 'flist').Count -gt 0 } 45 200)
        $dhSlow = 0; $dhAsked = 0; $dhBadCode = 0; $dhChanged = $false; $dhPressed = $false
        $dhStop = [DateTime]::UtcNow.AddSeconds(45)
        while ([DateTime]::UtcNow -lt $dhStop) {
            $dhRun = @(Get-DhReaderRuns 'flist')
            if ($dhRun.Count -eq 0 -or $null -ne $dhRun[0].End) { break }
            if (-not $dhChanged) {
                $dhChanged = $true
                [void](Invoke-DhAct 'revise a phase while the reader runs' { Assert-DhK @('revise-phase', '-Path', $dhFx.List, '-Phase', 'W2.2', '-Scope', 'part after it, renamed') })
            }
            elseif (-not $dhPressed -and (Get-DhCallCount $dhFx.List $false $script:DhActBodyDone.AddSeconds(-2)) -gt 0) {
                $dhPressed = $true
                [void](Invoke-DhHttp 'POST' ($dhSrv.Base + '/api/refresh') @{ 'X-Keel-Key' = $dhSrv.Key; 'Origin' = $dhSrv.Base } '{}' 'application/json')
            }
            $dhWatch = [System.Diagnostics.Stopwatch]::StartNew()
            $dhRes = Invoke-DhHttp 'GET' ($dhSrv.Base + '/api/overview') $dhK
            $dhSlow = [Math]::Max($dhSlow, $dhWatch.ElapsedMilliseconds)
            $dhAsked++
            if ($dhRes.Code -ne 200) { $dhBadCode++ }
            Start-Sleep -Milliseconds 300
        }
        $dhRun = @(Get-DhReaderRuns 'flist')
        $dhTook = $(if ($dhRun.Count -and $null -ne $dhRun[0].End) { ($dhRun[0].End - $dhRun[0].Begin).TotalSeconds } else { -1 })
        $dhNear = $(if ($dhRun.Count) { Get-DhCallCount $dhFx.List $false $dhRun[0].Begin $dhRun[0].Begin.AddSeconds([Math]::Max(0, $dhTook)) } else { 0 })
        $dhFar = $(if ($dhRun.Count) { Get-DhCallCount $dhFx.List $true $dhRun[0].Begin $dhRun[0].Begin.AddSeconds([Math]::Max(0, $dhTook)) } else { 0 })
        Add-DhRow 'S7-case-overview-beside-a-slow-reader' (($dhTook -ge 20) -and ($dhAsked -ge 20) -and ($dhBadCode -eq 0) -and ($dhSlow -lt 2000)) "the reader took $([Math]::Round($dhTook, 1)) s; $dhAsked overview requests in it, $dhBadCode not answered 200, the slowest in $dhSlow ms"
        Add-DhRow 'S7-case-both-state-reads-beside-it' (($dhNear -ge 1) -and ($dhFar -ge 1)) "state-tool readings of flist begun while the reader ran: $dhNear local, $dhFar of the remote"
        Set-DhFile $script:DhReaderModes "ftwo=fail`n"

        # --- the page, in a fresh profile.
        $dhEdge = Start-DhEdge $DhEdgeExe 'edge-profile-4' 48200 48299
        [void](Invoke-DhCdp $dhEdge 'Emulation.setFocusEmulationEnabled' @{ enabled = $true })
        Set-DhWindow $dhEdge 1400 900
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        $dhAllRead = Wait-DhUntil {
            $dhPg = Get-DhPage $dhEdge
            @(@('flist', 'ftwo', 'fhid') | Where-Object { $dhRow = Get-DhMenuRow $dhPg $_; $null -eq $dhRow -or [string]::IsNullOrEmpty($dhRow.local) }).Count -eq 0
        } 120 500
        Add-DhRow 'HARNESS-fourth-page-shows-its-fixtures' $dhAllRead "fixtures read: $dhAllRead"
        if (-not $dhAllRead) { throw "the fourth page did not show its fixtures read in 120 s: $(Get-DhServerErr $dhSrv)" }
        Set-DhRoute $dhEdge '#p=flist'
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).name -eq 'flist' -and @((Get-DhLook $dhEdge).lines).Count -gt 0 } 20 250)
        $dhHas = (Get-DhList $dhEdge).has
        if ($dhHas) { [void](Wait-DhUntil { @((Get-DhList $dhEdge).cards).Count -gt 0 } 60 500) }
        $dhNow = Get-DhList $dhEdge
        $dhStored = Get-DhStored 'flist'
        $dhCosts = Get-DhPhaseCosts $dhStored

        # --- S1: a card per record that touched a phase, a line per record that touched none.
        $dhPlaces = { param($DhShown) @(@($DhShown | ForEach-Object { "$($_.id)@$($_.day)" })) -join ' ' }
        $dhSorted = @($dhStored.Values | Sort-Object { @($_.days)[0] }, { (Get-DhLocal $_.start) })
        $dhWantCards = @($dhSorted | Where-Object { @($_.touched).Count -gt 0 } | ForEach-Object { "$($_.session)@$(@($_.days)[0])" }) -join ' '
        $dhWantPlain = @($dhSorted | Where-Object { @($_.touched).Count -eq 0 } | ForEach-Object { "$($_.session)@$(@($_.days)[0])" }) -join ' '
        $dhGotCards = & $dhPlaces $dhNow.cards
        $dhGotPlain = & $dhPlaces $dhNow.plain
        $dhDays = @($dhNow.days)
        Add-DhRow 'S1-case-cards-and-lines-by-day' (($dhStored.Count -eq 6) -and ($dhGotCards -eq $dhWantCards) -and ($dhGotPlain -eq $dhWantPlain) -and (($dhDays -join ' ') -eq (@($dhDays | Sort-Object -Unique) -join ' ')) -and ($dhDays[0] -eq '2026-03-10')) "$($dhStored.Count) records (6 written); cards [$dhGotCards], wanted [$dhWantCards]; lines [$dhGotPlain], wanted [$dhWantPlain]; days [$($dhDays -join ' ')]"

        # --- S2: each card against its record and the report.
        $dhBad = @(foreach ($dhR in @($dhSorted | Where-Object { @($_.touched).Count -gt 0 })) {
            $dhWant = Get-DhWantCard $dhR $dhStored $dhVerdicts
            $dhCard = Get-DhOne $dhNow.cards 'id' $dhR.session
            $dhGot = $(if ($null -eq $dhCard) { 'absent' } else { Get-DhShownCard $dhCard })
            if ($dhGot -cne $dhWant) { "[$dhGot] wanted [$dhWant]" }
        })
        Add-DhRow 'S2-case-cards-equal-their-records' ($dhHas -and ($dhStored.Count -eq 6) -and ($dhBad.Count -eq 0)) "cards that differ from their record: $($dhBad -join ' || ')"
        $dhOne = Get-DhOne $dhNow.cards 'id' $dhIds[0]
        $dhTwo = Get-DhOne $dhNow.cards 'id' $dhIds[1]
        $dhSix = Get-DhOne $dhNow.cards 'id' $dhIds[5]
        # The first of these is written by hand from the transcript, so that a record and a card wrong together show.
        $dhHand = 'W1.1:ground=,enact=:sent-unknown=enact step recorded # mode default, plan; claude-opus-5-5, claude-opus-5-6; effort high, medium # context 2,400 tokens at the end, 8,800 at its peak; 1 compaction # $0.06'
        $dhGot = $(if ($null -eq $dhOne) { 'absent' } else { @((@($dhOne.rows) -join ' / '), $dhOne.facts, $dhOne.context, $dhOne.costText) -join ' # ' })
        Add-DhRow 'S2-case-first-card-by-hand' (($dhGot -ceq $dhHand) -and $dhOne.when.StartsWith('22:50 to 11 Mar 00:32, 1 h 42 min, on 2 days: 10 Mar, 11 Mar')) "the card over midnight [$dhGot], wanted [$dhHand]; times [$(if ($dhOne) { $dhOne.when })]"
        $dhGot = $(if ($null -eq $dhTwo -or $null -eq $dhSix) { 'absent' } else { (@($dhTwo.rows) -join ' / ') + ' # ' + $dhTwo.setUp + ' # ' + (@($dhSix.rows) -join ' / ') })
        $dhWant = 'W2.1:: / W1.1:ground=DONE,investigate=DONE,plan=APPROVED,implement=DONE,verify=PASS,human=APPROVED,enact=DONE,record=DONE:sent=sent something out # set up next W2.2 # ' +
            'W4.1:ground=DONE,investigate=DONE,plan=APPROVED,implement=DONE,verify=PASS,human=APPROVED,enact=N/A,record=DONE:sent-nothing=nothing to send out,replan=changed the plan / W2.1:enact=DEFERRED:sent-held=sending held back'
        Add-DhRow 'S2-case-verdicts-on-the-later-card' ($dhGot -ceq $dhWant) "the later cards' gates and marks [$dhGot], wanted [$dhWant]"
        Add-DhRow 'S2-case-no-percentage' ($dhHas -and (@($dhNow.cards).Count -eq 4) -and -not $dhNow.text.Contains('%')) "$(@($dhNow.cards).Count) cards; a percent sign on the page: $($dhNow.text.Contains('%'))"
        $dhMore = $(if ($null -eq $dhOne) { $null } else { $dhOne.lines })
        $dhMoreText = "$(Get-DhProp $dhMore 'responses') # $(Get-DhProp $dhMore 'tokens') # $(Get-DhProp $dhMore 'subagents') # $(Get-DhProp $dhMore 'entrypoint')"
        $dhHand = '7 responses, 1 of them by subagents # tokens: 3,900 input, 10,000 read from the cache, 300 written to it (200 for an hour), 3,400 output # subagents'' share: $0.02, claude-sonnet-5-6 # opened from cli'
        Add-DhRow 'S2-case-details' ($dhMoreText -ceq $dhHand) "the first card's details [$dhMoreText], wanted [$dhHand]"

        # --- S6: the phases' costs, the project's own share and the note.
        $dhBad = @(foreach ($dhLn in @($dhNow.lines)) {
            if ($dhCosts.ContainsKey([string]$dhLn.id)) { if (-not (Test-DhMoney $dhLn.cost $dhCosts[[string]$dhLn.id])) { "$($dhLn.id) shows [$($dhLn.cost)] and its shares add to $($dhCosts[[string]$dhLn.id])" } }
            elseif ($dhLn.text -cne 'cost not known') { "$($dhLn.id), in no record, shows [$($dhLn.text)]" }
        })
        Add-DhRow 'S6-case-phase-costs' ($dhHas -and ($dhCosts.Count -eq 3) -and (@($dhNow.lines).Count -eq 10) -and ($dhBad.Count -eq 0)) "$(@($dhNow.lines).Count) phase lines, $($dhCosts.Count) with records (wanted 10, 3); wrong: [$($dhBad -join ' || ')]"
        $dhAll = [decimal]0; $dhSum = [decimal]0; $dhPhaseSum = [decimal]0
        foreach ($dhR in @($dhStored.Values)) { $dhAll += [decimal]$dhR.total.cost; $dhSum += (Get-DhShareCost $dhR.project) }
        foreach ($dhLn in @($dhNow.lines)) { if ($dhLn.cost -ne '') { $dhPhaseSum += [decimal]::Parse($dhLn.cost, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture) } }
        $dhSaid = [string](Get-DhProp $dhNow.note 'total')
        Add-DhRow 'S6-case-sums-to-all-records' ($dhHas -and ($dhAll -gt 0) -and ($dhSum -gt 0) -and (Test-DhMoney $dhNow.total $dhAll) -and (Test-DhMoney $dhNow.own $dhSum) -and $dhSaid.Contains(', ' + (Get-DhMoneyText $dhAll)) -and $dhSaid.Contains(' in all; ' + (Get-DhMoneyText $dhSum)) -and $dhSaid.EndsWith(' of it belongs to no phase.') -and ([Math]::Abs($dhPhaseSum + $dhSum - $dhAll) -lt 0.0000001)) "the records total $dhAll; the page says [$($dhNow.total)], of it [$($dhNow.own)] of no phase (the records: $dhSum), in words [$dhSaid]; the phase lines add to $dhPhaseSum"
        $dhPrice = [string](Get-DhProp $dhNow.note 'price')
        $dhRates = $(if (Test-Path -LiteralPath $script:DhPriceFile) { [System.IO.File]::ReadAllText($script:DhPriceFile) | ConvertFrom-Json } else { $null })
        Add-DhRow 'S6-case-list-price-said' (($dhPrice -match 'list price') -and ($null -ne $dhRates) -and $dhPrice.Contains([string]$dhRates.source) -and $dhPrice.Contains([string]$dhRates.read)) "the note on prices [$dhPrice]"
        $dhLn = Get-DhOne $dhNow.lines 'id' 'W2.1'
        Add-DhRow 'S6-case-unpriced-named' (($null -ne $dhLn) -and $dhLn.text.EndsWith(' and 2 responses of <kdlistmark> not priced') -and -not (Get-DhOf $dhNow.lines 'W1.1' 'text').Contains('priced')) "W2.1's cost [$(if ($dhLn) { $dhLn.text })], W1.1's [$((Get-DhOf $dhNow.lines 'W1.1' 'text'))]"

        # --- S8: finished phases with no session here.
        $dhLast = { param([string]$DhId) (Get-DhLocal ([string]@($dhRep.state.phases | Where-Object { $_.id -eq $DhId })[0].gates.record.at)).ToString('yyyy-MM-dd') }
        $dhGot = (@($dhNow.none | Sort-Object id | ForEach-Object { "$($_.id)|$($_.day)|$($_.apart)|$($_.why)|$($_.cost)" })) -join ' / '
        $dhWant = "W1.2||True|abandoned before it started|cost not known / W1.3|$(& $dhLast 'W1.3')|False|no session of this phase is on this machine|cost not known / W4.3|$(& $dhLast 'W4.3')|False|no session worked on this phase here|cost not known"
        Add-DhRow 'S8-case-finished-with-no-session' ($dhGot -ceq $dhWant) "lines of finished phases with no session [$dhGot], wanted [$dhWant]"
        $dhSeen = @(@($dhNow.cards | ForEach-Object { $_.phases -split ' ' }) + @($dhNow.none | ForEach-Object { $_.id }) + @($dhNow.ahead | ForEach-Object { $_.id }) | Sort-Object -Unique)
        $dhLack = @($dhRep.state.phases | ForEach-Object { [string]$_.id } | Where-Object { $dhSeen -notcontains $_ })
        Add-DhRow 'S8-case-every-phase-in-the-list' ($dhHas -and ($dhLack.Count -eq 0)) "phases of the report nowhere in the list: [$($dhLack -join ' ')]"
        $dhZero = @(@($dhNow.lines) + @($dhNow.ahead | ForEach-Object { [pscustomobject]@{ id = $_.id; text = $_.cost } }) | Where-Object { $_.text -match '\$0\.00' })
        Add-DhRow 'S8-case-none-reads-as-free' ($dhHas -and ($dhZero.Count -eq 0) -and ((Get-DhOf $dhNow.lines 'W1.1' 'text') -cmatch '^\$0\.[0-9]{2}$')) "phases shown at no cost: [$(@($dhZero | ForEach-Object { $_.id }) -join ' ')]; W1.1, with records, shows [$((Get-DhOf $dhNow.lines 'W1.1' 'text'))]"

        # --- S3: the marker and what is ahead, against the state tool's order.
        $dhAhead = {
            $dhRepNow = Invoke-DhAct 'read flist again' { Get-DhReport $dhFx.List }
            $dhOpen = @($dhRepNow.state.phases | Where-Object { @('delivered', 'abandoned', 'handed-over') -notcontains $_.stage })
            $dhWalk = @([regex]::Matches((Invoke-DhK @('order', '-Path', $dhFx.List)).Text, '(?m)^\s*#\d+\s+(W[0-9.a-z]+)') | ForEach-Object { $_.Groups[1].Value })
            $dhWantAhead = @(foreach ($dhItem in $dhWalk) {
                if ($dhItem.Contains('.')) { $dhItem }
                else { @($dhOpen | Where-Object { $_.ws -eq $dhItem -and $dhWalk -notcontains $_.id } | Sort-Object { [int](Get-DhProp $_ 'runOrder' 999) } | ForEach-Object { [string]$_.id }) }
            })
            [pscustomobject]@{ Rep = $dhRepNow; Ids = $dhWantAhead; Walk = $dhWalk }
        }
        $dhW = & $dhAhead
        $dhGot = @($dhNow.ahead | ForEach-Object { $_.id }) -join ' '
        Add-DhRow 'S3-case-ahead-in-run-order' (($dhW.Ids.Count -eq 5) -and ($dhGot -eq ($dhW.Ids -join ' ')) -and ((@($dhNow.parts) -join ' ') -match 'day undated marker ahead$')) "the order verb's items [$($dhW.Walk -join ' ')]; after the marker [$dhGot], wanted [$($dhW.Ids -join ' ')]; the list's parts [$(@($dhNow.parts) -join ' ')]"
        $dhBad = @(foreach ($dhA in @($dhNow.ahead)) {
            $dhU = @($dhW.Rep.unfinished | Where-Object { $_.id -eq $dhA.id })
            $dhWhy = $(if ($dhU.Count) { @(@(Get-DhProp $dhU[0] 'reasons' @()) | ForEach-Object { $_.kind }) -join ',' } else { '' })
            $dhPh = @($dhW.Rep.state.phases | Where-Object { $_.id -eq $dhA.id })[0]
            if ($dhA.reasons -ne $dhWhy) { "$($dhA.id): reasons [$($dhA.reasons)], reported [$dhWhy]" }
            if ($dhA.owner -ne [string](Get-DhProp $dhPh 'owner' '') -or -not $dhA.ownerText.StartsWith('owned by ')) { "$($dhA.id): owner [$($dhA.owner)] [$($dhA.ownerText)]" }
            if (($dhA.begun -eq 'started') -ne ($dhPh.stage -ne 'planned')) { "$($dhA.id) at $($dhPh.stage): marked [$($dhA.begun)]" }
            if (($dhA.yourNext -eq '1') -ne ($dhA.id -eq $dhW.Rep.next.id)) { "$($dhA.id): next mark [$($dhA.yourNext)]" }
        })
        $dhNextIds = @(@($dhW.Rep.next.id) + @($dhW.Rep.others | ForEach-Object { $_.ids }) + @(@(Get-DhProp $dhW.Rep 'unowned' @()) | ForEach-Object { $_.id }) | Where-Object { $_ })
        Add-DhRow 'S3-case-marker-owners-reasons' ($dhHas -and ($dhBad.Count -eq 0) -and (@($dhNow.markerIds) -join ' ') -eq ($dhNextIds -join ' ') -and ((Get-DhOf $dhNow.ahead 'W3.1' 'nextOf') -eq $dhFx.Bee)) "the marker names [$(@($dhNow.markerIds) -join ' ')], the report [$($dhNextIds -join ' ')]; wrong lines: [$($dhBad -join ' || ')]"

        # --- S4: the list first, the tree folded, the lanes shown; the fold by a click and two keys.
        $dhSel = '#tree-head button.fold'
        Add-DhRow 'S4-case-list-first-tree-folded' ($dhHas -and ($dhNow.listTop -gt 0) -and ($dhNow.listTop -lt $dhNow.treeHeadTop) -and ($dhNow.treeHeadTop -lt $dhNow.lanesTop) -and (-not $dhNow.treeShown) -and $dhNow.lanesShown) "in a fresh profile: list at $($dhNow.listTop), the tree's heading at $($dhNow.treeHeadTop), lanes at $($dhNow.lanesTop); tree drawn: $($dhNow.treeShown), lanes drawn: $($dhNow.lanesShown)"
        $dhSeq = @()
        foreach ($dhBy in @('click', 'Enter', 'Space')) {
            if ($dhBy -eq 'click') { [void](Invoke-DhClick $dhEdge $dhSel) } else { [void](Invoke-DhKeyOn $dhEdge $dhSel $dhBy) }
            $dhSeq += [string](Get-DhList $dhEdge).treeShown
        }
        [void](Invoke-DhReload $dhEdge 'flist' -DhAsIs)
        $dhSeq += [string](Get-DhList $dhEdge).treeShown
        Set-DhRoute $dhEdge '#p=ftwo'
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).name -eq 'ftwo' } 20 250)
        $dhOther = Get-DhList $dhEdge
        Add-DhRow 'S4-case-tree-fold-kept' (($dhSeq -join ' ') -eq 'True False True True') "the tree drawn after a click, Enter, Space and a reload: [$($dhSeq -join ' ')]"
        Add-DhRow 'S4-case-second-project-own-choice' ($dhOther.has -and -not $dhOther.treeShown -and ($dhSeq[-1] -eq 'True')) "ftwo's tree drawn while flist's is kept open: $($dhOther.treeShown)"

        # --- S11: what the page is told when the reader fails.
        [void](Wait-DhUntil { [string](Get-DhProp (Get-DhList $dhEdge).note 'error') -ne '' } 20 500)
        $dhOther = Get-DhList $dhEdge
        Add-DhRow 'S11-case-failed-reading-said' ((([string](Get-DhProp $dhOther.note 'error')) -ceq 'the session reader exited 5') -and -not $dhOther.text.Contains('kdreaderpath') -and (@($dhOther.lines | ForEach-Object { $_.text }) -join '|') -ceq 'cost not read yet') "ftwo's note [$(Get-DhProp $dhOther.note 'error')]; the reader's own message on the page: $($dhOther.text.Contains('kdreaderpath'))"

        # --- S4, the quarantined project, by the address the menu gives it.
        [void](Invoke-DhClick $dhEdge '#menu li.project[data-project="fhid"] a.name')
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).name -eq 'fhid' -and @((Get-DhLook $dhEdge).lines).Count -gt 0 } 20 250)
        [void](Invoke-DhClick $dhEdge $dhSel)
        $dhF1 = (Get-DhList $dhEdge).treeShown
        [void](Invoke-DhReload $dhEdge 'fhid' -DhAsIs)
        $dhF2 = Get-DhList $dhEdge
        Add-DhRow 'S4-case-quarantined-fold-lost' (($dhF1 -eq $true) -and $dhF2.has -and ($dhF2.treeShown -eq $false)) "fhid's tree drawn after a click: $dhF1, after a reload: $($dhF2.treeShown)"

        # --- S4, the link to a workstream: W3 has a phase, so the marker names it only through a card's set-up line.
        Set-DhRoute $dhEdge '#p=flist'
        [void](Wait-DhUntil { (Get-DhLook $dhEdge).name -eq 'flist' -and @((Get-DhList $dhEdge).plain).Count -gt 0 } $(if ($dhHas) { 20 } else { 2 }) 250)
        [void](Invoke-DhClick $dhEdge $dhSel)
        $dhF1 = (Get-DhList $dhEdge).treeShown
        [void](Invoke-DhClick $dhEdge '#list li.session-line .set-up a')
        $dhLk = Get-DhLook $dhEdge
        $dhH4 = Get-DhOne $dhLk.heads 'key' 'node:W4'
        Add-DhRow 'S4-case-workstream-link-opens-the-tree' ($dhHas -and ($dhF1 -eq $false) -and ((Get-DhHeadText $dhLk 'tree') -like 'true|*') -and ($null -ne $dhH4) -and $dhH4.inWindow) "the tree drawn before the click on W4 in a session's line: $dhF1; after it [$(Get-DhHeadText $dhLk 'tree')], W4's heading in the window: $(if ($dhH4) { $dhH4.inWindow } else { 'absent' })"

        # --- S5: each workstream's box.
        $dhNow = Get-DhList $dhEdge
        $dhBad = @()
        foreach ($dhWs in @('W1', 'W2', 'W3', 'W4')) {
            $dhBox = Get-DhOne $dhNow.boxes 'ws' $dhWs
            $dhIn = @($dhSorted | Where-Object { @($_.touched | Where-Object { $_.StartsWith("$dhWs.") }).Count -gt 0 } | ForEach-Object { "$($_.session)@$(@($_.days)[0])" }) -join ' '
            $dhWant = [decimal]0
            foreach ($dhKey in @($dhCosts.Keys)) { if ($dhKey.StartsWith("$dhWs.")) { $dhWant += $dhCosts[$dhKey] } }
            if ($null -eq $dhBox) { $dhBad += "$dhWs has no box"; continue }
            if ($dhBox.cards -ne $dhIn) { $dhBad += "$dhWs holds [$($dhBox.cards)], wanted [$dhIn]" }
            if ($dhIn -ne '' -and ($dhBox.open -ne 'false' -or -not (Test-DhMoney $dhBox.total $dhWant))) { $dhBad += "$dhWs open [$($dhBox.open)], total [$($dhBox.total)], its phases cost $dhWant" }
        }
        Add-DhRow 'S5-case-boxes' ($dhHas -and ($dhBad.Count -eq 0)) "wrong boxes: [$($dhBad -join ' || ')]"
        $dhBoth = @(@($dhNow.boxes) | Where-Object { $_.cards.Contains($dhIds[1]) } | ForEach-Object { $_.ws } | Sort-Object) -join ' '
        $dhSplit = @(@(Get-DhProp $dhStored[$dhIds[1]] 'phases' @()) | Sort-Object id | ForEach-Object { "$($_.id)=$((Get-DhShareCost $_).ToString('0.######', [System.Globalization.CultureInfo]::InvariantCulture))" }) -join ' '
        Add-DhRow 'S5-case-session-in-two-boxes' (($dhBoth -eq 'W1 W2') -and ($dhSplit -eq 'W1.1=0.14 W2.1=0.032')) "the session that touched two workstreams is in [$dhBoth], its cost split [$dhSplit], wanted [W1.1=0.14 W2.1=0.032]"

        # --- S9: choosing. A block by its button and by itself, a card, and a block no session touched.
        $dhLit = { param($DhShown) (@(@($DhShown.cards) | Where-Object { $_.lit } | ForEach-Object { $_.id }) -join ' ') + ' # ' + (@(@($DhShown.blocks) | Where-Object { $_.lit } | ForEach-Object { $_.id } | Sort-Object) -join ' ') }
        [void](Invoke-DhClick $dhEdge '#lanes .block[data-phase="W2.1"] button.choose')
        $dhNow = Get-DhList $dhEdge
        $dhGot = & $dhLit $dhNow
        $dhWant = (@($dhSorted | Where-Object { $_.touched -contains 'W2.1' } | ForEach-Object { $_.session }) -join ' ') + ' # '
        Add-DhRow 'S9-case-block-marks-its-cards' ($dhHas -and ($dhGot -eq $dhWant) -and $dhNow.litInView -and ((Get-DhOf $dhNow.blocks 'W2.1' 'chosen') -eq '1')) "after choosing W2.1's block the marked cards and blocks are [$dhGot], wanted [$dhWant]; the first in view: $($dhNow.litInView)"
        [void](Invoke-DhClick $dhEdge ('#list li.card[data-session="' + $dhIds[1] + '"] button.choose'))
        $dhNow = Get-DhList $dhEdge
        $dhGot = & $dhLit $dhNow
        Add-DhRow 'S9-case-card-marks-its-blocks' ($dhHas -and ($dhGot -eq ' # W1.1 W2.1') -and ((Get-DhOf $dhNow.cards $dhIds[1] 'chosen') -eq '1')) "after choosing the card of two phases the marked cards and blocks are [$dhGot], wanted [ # W1.1 W2.1]"
        [void](Invoke-DhClick $dhEdge ('#list li.card[data-session="' + $dhIds[1] + '"] button.choose'))
        [void](Invoke-DhClick $dhEdge '#lanes .block[data-phase="W2.2"] .actor')
        $dhNow = Get-DhList $dhEdge
        $dhGot = & $dhLit $dhNow
        Add-DhRow 'S9-control-untouched-block-marks-none' (($dhGot -eq ' # ') -and -not (Get-DhOf $dhNow.blocks 'W2.2' 'button')) "after a click on W2.2's block, which no session touched, the marked cards and blocks are [$dhGot]"

        # --- S11: the routes, the text and the controls.
        $dhS0 = Invoke-DhHttp 'GET' ($dhSrv.Base + '/api/sessions?name=flist')
        $dhS1 = Invoke-DhHttp 'GET' ($dhSrv.Base + '/api/sessions?name=flist') $dhK
        $dhS2 = Invoke-DhHttp 'GET' ($dhSrv.Base + '/api/sessions?name=nosuch') $dhK
        $dhS3 = Invoke-DhHttp 'GET' ($dhSrv.Base + '/api/sessions?name=ftwo') $dhK
        $dhCodes = "$($dhS0.Code) $($dhS1.Code) $($dhS2.Code) $($dhS3.Code)"
        Add-DhRow 'S11-case-sessions-route' (($dhCodes -eq '403 200 404 404') -and ((Get-DhHeader $dhS1 'Cache-Control') -match 'no-store') -and -not $dhS1.Body.Contains('"heads"') -and -not $dhS1.Body.Contains('fxl')) "without the key, with it, an unknown project, one never read: [$dhCodes]; Cache-Control [$(Get-DhHeader $dhS1 'Cache-Control')]; a folder name in the body: $($dhS1.Body.Contains('fxl'))"
        Add-DhRow 'S11-case-text-as-text' ($dhHas -and ($dhNow.planted -eq 'none') -and $dhNow.text.Contains('<kdlistmark>') -and $dhNow.text.Contains($DhMarker)) "the two planted elements on the page: $($dhNow.planted); shown as text: $($dhNow.text.Contains('<kdlistmark>')), $($dhNow.text.Contains($DhMarker))"
        $dhStart = Invoke-DhJs $dhEdge $DhStartExpr -DhConsole
        Add-DhRow 'S11-case-no-control-starts-a-session' ($dhHas -and (@($dhNow.cards).Count -gt 0) -and (@($dhStart.hits).Count -eq 0)) "controls that name starting: [$(@($dhStart.hits) -join ' | ')] of $($dhStart.scanned) elements"
        $dhMade = @(Get-ChildItem -LiteralPath (Join-Path $script:DhHome '.keel\dashboard') -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName.Substring($script:DhHome.Length + 1) })
        $dhAstray = @($dhMade | Where-Object { $_ -notmatch '^\.keel\\dashboard\\sessions\\(flist|fhid)\\[0-9a-f-]{36}\.json$' })
        Add-DhRow 'S11-case-only-records-written' (($dhMade.Count -eq 6) -and ($dhAstray.Count -eq 0)) "files under the dashboard's folder: $($dhMade.Count), wanted the 6 records; others: [$($dhAstray -join ' ')]"

        # --- S3 control: W2.1 moved to the front with the state tool.
        [void](Invoke-DhAct 'move W2.1 first' { Assert-DhK @('order', '-Path', $dhFx.List, '-Id', 'W2.1', '-First') })
        $dhW = & $dhAhead
        $dhMoved = Wait-DhUntil { (@((Get-DhList $dhEdge).ahead | ForEach-Object { $_.id }) -join ' ') -eq ($dhW.Ids -join ' ') } $(if ($dhHas) { 20 } else { 1 }) 500
        $dhNow = Get-DhList $dhEdge
        Add-DhRow 'S3-case-moved-phase-moves-its-line' ($dhMoved -and ($dhW.Ids[0] -eq 'W2.1') -and (@($dhNow.ahead)[0].begun -eq 'started')) "after the move the lines are [$(@($dhNow.ahead | ForEach-Object { $_.id }) -join ' ')], wanted [$($dhW.Ids -join ' ')]"

        if ($dhHas) {
            # --- S7: not started while no transcript moved; then once for one moved, and for a second
            # line written at once after it, no sooner than a minute.
            $dhQuiet = @(Get-DhReaderRuns 'flist')
            $dhTill = $dhQuiet[-1].Begin.AddSeconds(68)
            # In that time: a phase abandoned after a verdict, and a reader that breaks for ftwo.
            [void](Invoke-DhAct 'abandon a phase that had begun' {
                    Assert-DhK @('add-phase', '-Path', $dhFx.List, '-Phase', 'W4.4', '-Scope', 'part begun and dropped', '-Actor', 'agent', '-RunOrder', '5')
                    Set-DhFile (Join-Path (Get-DhFolderOf $dhFx.List 'W4.4') 'grounding.md') "Measured: fixture`n`nNot read: nothing else`n"
                    Assert-DhK @('record-verdict', '-Path', $dhFx.List, '-Phase', 'W4.4', '-Gate', 'ground', '-Verdict', 'DONE')
                    Assert-DhK @('abandon', '-Path', $dhFx.List, '-Phase', 'W4.4', '-Detail', 'fixture')
                })
            Set-DhFile $script:DhReaderModes "ftwo=throw`n"
            $dhTwoRuns = @(Get-DhReaderRuns 'ftwo').Count
            [void](Invoke-DhAct 'write a session of ftwo' { Add-DhTranscript $dhFx.Two (Get-DhSessionId 21) @((New-DhTurn ([DateTime]::Now) $dhFx.Two), (New-DhReply ([DateTime]::Now) $dhFx.Two @(1000, 0, 0, 0, 1000))) })
            [void](Wait-DhUntil { $null -ne (Get-DhOne (Get-DhList $dhEdge).none 'id' 'W4.4') -and @(Get-DhReaderRuns 'ftwo').Count -gt $dhTwoRuns } 60 500)
            $dhNow = Get-DhList $dhEdge
            Add-DhRow 'S8-case-abandoned-after-a-verdict' (((Get-DhOf $dhNow.none 'W4.4' 'stage') -ceq 'abandoned') -and ((Get-DhOf $dhNow.none 'W1.3' 'stage') -ceq 'delivered') -and ((Get-DhOf $dhNow.none 'W1.2' 'stage') -ceq '')) "stage on the line of W4.4 [$(Get-DhOf $dhNow.none 'W4.4' 'stage')], of W1.3 [$(Get-DhOf $dhNow.none 'W1.3' 'stage')], and of W1.2, whose reason says it, [$(Get-DhOf $dhNow.none 'W1.2' 'stage')]"
            while ([DateTime]::UtcNow -lt $dhTill) { Start-Sleep -Milliseconds 500 }
            $dhQuiet = @(Get-DhReaderRuns 'flist')
            $dhIdle = ([DateTime]::UtcNow - $dhQuiet[-1].Begin).TotalSeconds
            $dhToday = [DateTime]::Now
            $dhWrote = [DateTime]::UtcNow
            [void](Invoke-DhAct 'write a seventh session' { Add-DhTranscript $dhFx.List $dhIds[6] @(
                    (New-DhTurn $dhToday.AddSeconds(-3) $dhFx.List),
                    (New-DhReply $dhToday.AddSeconds(-2) $dhFx.List @(1000, 0, 0, 0, 1000)),
                    (New-DhCommand $dhToday.AddSeconds(-1) $dhFx.List 'set-stage -Phase W3.1 -Stage grounding' 'W3.1 -> grounding') | ForEach-Object { $_ }) })
            $dhCame = Wait-DhUntil { $null -ne (Get-DhOne (Get-DhList $dhEdge).cards 'id' $dhIds[6]) } 70 500
            $dhAfter = ([DateTime]::UtcNow - $dhWrote).TotalSeconds
            $dhNow = Get-DhList $dhEdge
            Add-DhRow 'S1-case-new-session-adds-one' ($dhCame -and (@($dhNow.cards).Count -eq 5) -and (@($dhNow.plain).Count -eq 2) -and ((Get-DhOf $dhNow.cards $dhIds[6] 'costText') -eq '$0.02')) "a session written while the page is open is on a card after $([Math]::Round($dhAfter, 1)) s: $dhCame; now $(@($dhNow.cards).Count) cards and $(@($dhNow.plain).Count) lines"
            Add-DhRow 'S8-control-now-with-a-record' ((Get-DhOf $dhNow.lines 'W3.1' 'text') -eq '$0.02') "W3.1, with no record before, now shows [$((Get-DhOf $dhNow.lines 'W3.1' 'text'))]"
            [void](Invoke-DhAct 'write one more line' { Add-DhTranscript $dhFx.List $dhIds[6] @((New-DhReply ([DateTime]::Now) $dhFx.List @(1000, 0, 0, 0, 1000))) })
            [void](Wait-DhUntil { @(Get-DhReaderRuns 'flist').Count -ge 3 } 80 500)
            Start-Sleep -Seconds 5
            $dhRuns = @(Get-DhReaderRuns 'flist')
            $dhGaps = @(for ($dhI = 1; $dhI -lt $dhRuns.Count; $dhI++) { [Math]::Round(($dhRuns[$dhI].Begin - $dhRuns[$dhI - 1].Begin).TotalSeconds, 1) })
            Add-DhRow 'S7-case-not-started-unmoved' (($dhQuiet.Count -eq 1) -and ($dhIdle -ge 65)) "in $([Math]::Round($dhIdle)) s with no transcript moved the reader began $($dhQuiet.Count) time(s) for flist, the first included"
            Add-DhRow 'S7-case-once-a-minute-when-moved' (($dhRuns.Count -eq 3) -and ($dhGaps[1] -ge 59)) "after two writes the reader had begun $($dhRuns.Count) times in all (wanted 3), $($dhGaps -join ' and ') s apart"
        }
        else {
            foreach ($dhName in @('S8-case-abandoned-after-a-verdict', 'S1-case-new-session-adds-one', 'S8-control-now-with-a-record', 'S7-case-not-started-unmoved', 'S7-case-once-a-minute-when-moved')) { Add-DhRow $dhName $false 'the page has no list' }
        }
    }
    finally {
        Stop-DhServer $dhSrv
        Close-DhWindow
        $script:DhLastSnap = $null
        Stop-DhEdge $dhEdge
    }
    $dhSaid = (Get-DhServerErr $dhSrv) -replace '\s+', ' '
    Add-DhRow 'S11-case-reason-on-the-servers-error-stream' $dhSaid.StartsWith('keel-dashboard: the session reader exited 5: cannot read C:\kdreaderpath\x ') "the server's error stream [$dhSaid]"
    Add-DhRow 'S11-case-uncaught-error-gives-its-reason' $dhSaid.EndsWith(' keel-dashboard: the session reader exited 1: the reader <itself> broke ') "the server's error stream [$dhSaid]"
}

# ---------------------------------------------------------------------------
# The cases
# ---------------------------------------------------------------------------
function Invoke-DhCases {
    $dhHome = $script:DhHome

    # --- HARNESS: every child resolves gh to the fake.
    $dhProbe = @(& powershell.exe -NoProfile -Command '(Get-Command gh -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source' 2>$null)
    $dhProbeText = ((@($dhProbe) -join '') -replace '\s', '')
    Add-DhRow 'HARNESS-fake-gh-first-on-path' ($dhProbeText -eq (Join-Path $script:DhFakeDir 'gh.cmd')) "a child resolves gh to [$dhProbeText]"

    $dhEdgeExe = Find-DhEdge
    Add-DhRow 'HARNESS-edge-found' ($dhEdgeExe -ne '') "msedge.exe under Program Files (x86) or Program Files: [$dhEdgeExe]"
    if ($dhEdgeExe -eq '') { throw 'Microsoft Edge is not installed where this suite looks, so the page rows cannot run.' }
    if ($Only -eq 'list') {
        Invoke-DhListCases -DhMarker '<b id="dashprobe">x</b>' -DhEdgeExe $dhEdgeExe
        Add-DhRow 'C12-case-server-writes-nothing' (($script:DhWindowCount -ge 5) -and (@($script:DhWindowFaults).Count -eq 0)) "$($script:DhWindowCount) windows checked; changes made in them: [$(@($script:DhWindowFaults) -join ' || ')]"
        return
    }

    # --- the markers. Built at run time so no history or private-names pattern sees a fixture term.
    $dhMarker = '<b id="dashprobe">x</b>'
    $dhApiMarker = 'kdapimark' + ([guid]::NewGuid().ToString('N').Substring(0, 10))
    $dhAccent = 'done ' + [string][char]0x00E9 + 'tude'

    # --- fixtures
    $dhF1 = Join-Path $script:DhRoot 'fx\fone'
    $dhF2 = Join-Path $script:DhRoot 'fx\fshared'
    $dhF3 = Join-Path $script:DhRoot 'fx\fdone'
    $dhF4 = Join-Path $script:DhRoot 'fx\fquar'
    $dhF5 = Join-Path $script:DhRoot 'fx\fgone'
    $dhF6 = Join-Path $script:DhRoot 'fx\fpush'
    $dhBare = Join-Path $script:DhRoot 'fx\origin.git'

    New-Item -ItemType Directory -Path $dhF1 -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $dhF1, '-Title', "$dhMarker $dhApiMarker one", '-NoGit'))
    [void](Assert-DhK @('add-goal', '-Path', $dhF1, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhF1, '-Id', 'W1', '-Title', "$dhMarker workstream", '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF1, '-Phase', 'W1.1', '-Scope', 'the first phase', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF1, '-Phase', 'W1.2', '-Scope', 'the second phase', '-Actor', 'agent', '-RunOrder', '2'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF1, '-Phase', 'W1.3', '-Scope', 'the third phase', '-Actor', 'agent', '-RunOrder', '3'))
    [void](Assert-DhK @('set-stage', '-Path', $dhF1, '-Phase', 'W1.1', '-Stage', 'awaiting-human'))
    [void](Assert-DhK @('set-waiting', '-Path', $dhF1, '-Phase', 'W1.2', '-WaitingOn', $dhMarker, '-ReviewOn', '2020-01-02'))

    New-DhRepo $dhF2
    [void](Assert-DhK @('init-project', '-Path', $dhF2, '-Title', 'shared fixture'))
    [void](Assert-DhK @('add-goal', '-Path', $dhF2, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhF2, '-Id', 'W1', '-Title', 'shared work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF2, '-Phase', 'W1.1', '-Scope', 'a shared phase', '-Actor', 'agent', '-RunOrder', '1'))
    Save-DhCommit $dhF2 'project'
    [void](Assert-DhK @('share-progress', '-Path', $dhF2))
    Save-DhCommit $dhF2 'shared'
    [void](Assert-DhK @('note-friction', '-Path', $dhF2, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'left uncommitted on purpose'))

    New-Item -ItemType Directory -Path $dhF3 -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $dhF3, '-Title', $dhAccent, '-NoGit'))
    [void](Assert-DhK @('add-goal', '-Path', $dhF3, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhF3, '-Id', 'W1', '-Title', 'finished work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF3, '-Phase', 'W1.1', '-Scope', 'a phase', '-Actor', 'agent', '-RunOrder', '1'))
    [void](Assert-DhK @('conclude-project', '-Path', $dhF3, '-Detail', 'fixture concluded'))

    New-Item -ItemType Directory -Path $dhF4 -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $dhF4, '-Title', 'quarantined fixture', '-NoGit', '-Quarantine'))
    [void](Assert-DhK @('add-goal', '-Path', $dhF4, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhF4, '-Id', 'W1', '-Title', 'sensitive work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF4, '-Phase', 'W1.1', '-Scope', 'a phase with no due date yet', '-Actor', 'agent', '-RunOrder', '1'))

    New-Item -ItemType Directory -Path $dhF5 -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $dhF5, '-Title', 'moved away', '-NoGit'))
    Remove-Item -LiteralPath $dhF5 -Recurse -Force

    [void](Invoke-DhGit $script:DhRoot @('init', '-q', '--bare', '-b', 'main', $dhBare))
    New-DhRepo $dhF6
    [void](Assert-DhK @('init-project', '-Path', $dhF6, '-Title', 'not pushed fixture'))
    [void](Assert-DhK @('add-goal', '-Path', $dhF6, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhF6, '-Id', 'W1', '-Title', 'push work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    [void](Assert-DhK @('add-phase', '-Path', $dhF6, '-Phase', 'W1.1', '-Scope', 'a phase', '-Actor', 'agent', '-RunOrder', '1'))
    Save-DhCommit $dhF6 'project'
    [void](Invoke-DhGit $dhF6 @('remote', 'add', 'origin', $dhBare))
    [void](Invoke-DhGit $dhF6 @('push', '-q', 'origin', 'main'))
    Set-DhFile (Join-Path $dhF6 'later.txt') "a commit not pushed`n"
    Save-DhCommit $dhF6 'not pushed'

    $dhRead = @($dhF1, $dhF2, $dhF3, $dhF4, $dhF6)
    $dhNames = @{ $dhF1 = 'fone'; $dhF2 = 'fshared'; $dhF3 = 'fdone'; $dhF4 = 'fquar'; $dhF5 = 'fgone'; $dhF6 = 'fpush' }

    # --- HARNESS: state in the scratch home, and each fixture reads.
    $dhStateOne = Join-Path $dhHome '.keel\projects\fone\state.json'
    Add-DhRow 'HARNESS-state-in-scratch-home' (Test-Path -LiteralPath $dhStateOne) "fone's state file under the scratch home: $(Test-Path -LiteralPath $dhStateOne)"
    $dhBad = @()
    foreach ($dhF in $dhRead) { if ($null -eq (Get-DhReport $dhF)) { $dhBad += $dhNames[$dhF] } }
    Add-DhRow 'HARNESS-fixtures-report' ($dhBad.Count -eq 0) "fixtures whose status -Report did not parse: [$($dhBad -join ', ')]"

    # --- HARNESS: the stand-in logs a call and passes the wrapper's exit code.
    $dhPrevProfile = $env:USERPROFILE
    $env:USERPROFILE = $dhHome
    $dhPrevPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        # The wrapper's refusal goes to the child's own error stream, which is discarded here.
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$($script:DhStandIn)' status -Path '$dhF4' -Report | Out-Null; exit `$LASTEXITCODE" 2>$null | Out-Null
        $dhSoCode = $LASTEXITCODE
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "& '$($script:DhStandIn)' status -Path '$(Join-Path $script:DhRoot 'nowhere')' -Report | Out-Null; exit `$LASTEXITCODE" 2>$null | Out-Null
        $dhSnCode = $LASTEXITCODE
    }
    finally { $env:USERPROFILE = $dhPrevProfile; $ErrorActionPreference = $dhPrevPref }
    $dhLogged = Get-DhCallCount $dhF4 $false
    Add-DhRow 'HARNESS-stand-in-logs-and-forwards' (($dhSoCode -eq 0) -and ($dhSnCode -ne 0) -and ($dhLogged -eq 1)) "a call on fquar exit $dhSoCode, on a folder with no project exit $dhSnCode (wanted non-zero), fquar calls logged $dhLogged (wanted 1)"
    Remove-Item -LiteralPath $script:DhCallLog -Force -ErrorAction SilentlyContinue

    # --- C12 starts watching here: every change from now on is the suite's own act or a fault.
    $script:DhWatched = @($dhHome, (Join-Path $script:DhRoot 'fx'))
    $script:DhLastSnap = Get-DhSnap
    $script:DhLastAct = 'fixtures built'

    # =======================================================================
    # The guard server: C2, C3 and C6's headers. No browser.
    # =======================================================================
    $dhPortA = Get-DhFreePort 47900 47999
    $dhA = Start-DhServer $dhPortA
    $dhB = $null
    try {
        Add-DhRow 'HARNESS-guard-server-started' ($dhA.Key -ne '') "first line: [$($dhA.Line)]; stderr: [$(if ($dhA.Proc.HasExited) { Get-DhServerErr $dhA } else { '' })]"
        if ($dhA.Key -eq '') { throw 'the guard server printed no address with a key' }

        $dhListen = @(Get-NetTCPConnection -LocalPort $dhPortA -State Listen -ErrorAction SilentlyContinue)
        $dhAddrs = @($dhListen | ForEach-Object { [string]$_.LocalAddress })
        $dhOther = @($dhAddrs | Where-Object { $_ -ne '127.0.0.1' })
        Add-DhRow 'C2-case-listens-on-loopback-only' (($dhAddrs.Count -ge 1) -and ($dhOther.Count -eq 0)) "listening addresses on port ${dhPortA}: [$($dhAddrs -join ', ')]"

        $dhOv = "$($dhA.Base)/api/overview"
        $dhR0 = Invoke-DhHttp 'GET' $dhOv
        $dhR1 = Invoke-DhHttp 'GET' $dhOv @{ 'X-Keel-Key' = ('0' * 64) }
        $dhR2 = Invoke-DhHttp 'GET' ($dhOv + '?k=' + $dhA.Key)
        $dhR3 = Invoke-DhHttp 'GET' $dhOv @{ 'X-Keel-Key' = $dhA.Key }
        Add-DhRow 'C2-case-no-key-403' ($dhR0.Code -eq 403) "no key: $($dhR0.Code)"
        Add-DhRow 'C2-case-wrong-key-403' ($dhR1.Code -eq 403) "a wrong key: $($dhR1.Code)"
        Add-DhRow 'C2-case-key-in-query-403' ($dhR2.Code -eq 403) "the right key in the query string: $($dhR2.Code)"
        Add-DhRow 'C2-control-key-in-header-200' ($dhR3.Code -eq 200) "the right key in X-Keel-Key: $($dhR3.Code)"
        Add-DhRow 'C2-case-url-key-after-fragment-no-query' (($dhA.Url -match '^http://127\.0\.0\.1:\d+/#k=[0-9a-f]{64}$') -and (-not $dhA.Url.Contains('?'))) "printed address [$($dhA.Url)]"

        # C3: the POST guard, each case beside the control that differs in the one thing.
        $dhRf = "$($dhA.Base)/api/refresh"
        $dhGood = @{ 'X-Keel-Key' = $dhA.Key; 'Origin' = $dhA.Base }
        $dhP0 = Invoke-DhHttp 'POST' $dhRf $dhGood '{}' 'application/json'
        $dhP1 = Invoke-DhHttp 'POST' $dhRf @{ 'Origin' = $dhA.Base } '{}' 'application/json'
        $dhP2 = Invoke-DhHttp 'POST' $dhRf @{ 'X-Keel-Key' = $dhA.Key; 'Origin' = 'http://evil.example' } '{}' 'application/json'
        $dhP3 = Invoke-DhHttp 'POST' $dhRf $dhGood '{}' 'text/plain'
        Add-DhRow 'C3-control-post-with-all-three-200' ($dhP0.Code -eq 200) "key, Origin and application/json: $($dhP0.Code) [$($dhP0.Body)]"
        Add-DhRow 'C3-case-post-without-token-header-403' ($dhP1.Code -eq 403) "no key header: $($dhP1.Code)"
        Add-DhRow 'C3-case-post-foreign-origin-403' ($dhP2.Code -eq 403) "Origin http://evil.example: $($dhP2.Code)"
        Add-DhRow 'C3-case-post-other-content-type-403' ($dhP3.Code -eq 403) "text/plain: $($dhP3.Code)"
        $dhAtCap = '{"pad":"' + ('x' * (4096 - 10)) + '"}'
        $dhOverCap = '{"pad":"' + ('x' * (4097 - 10)) + '"}'
        $dhP4 = Invoke-DhHttp 'POST' $dhRf $dhGood $dhAtCap 'application/json'
        $dhP5 = Invoke-DhHttp 'POST' $dhRf $dhGood $dhOverCap 'application/json'
        Add-DhRow 'C3-control-body-at-cap-200' (($dhAtCap.Length -eq 4096) -and ($dhP4.Code -eq 200)) "a $($dhAtCap.Length)-byte body: $($dhP4.Code)"
        Add-DhRow 'C3-case-body-over-cap-413' (($dhOverCap.Length -eq 4097) -and ($dhP5.Code -eq 413)) "a $($dhOverCap.Length)-byte body: $($dhP5.Code)"
        $dhM0 = Invoke-DhHttp 'PUT' $dhOv @{ 'X-Keel-Key' = $dhA.Key } '{}' 'application/json'
        $dhM1 = Invoke-DhHttp 'DELETE' $dhOv @{ 'X-Keel-Key' = $dhA.Key }
        $dhM2 = Invoke-DhHttp 'GET' $dhOv @{ 'X-Keel-Key' = $dhA.Key }
        Add-DhRow 'C3-case-put-405' ($dhM0.Code -eq 405) "PUT: $($dhM0.Code)"
        Add-DhRow 'C3-case-delete-405' ($dhM1.Code -eq 405) "DELETE: $($dhM1.Code)"
        Add-DhRow 'C3-control-get-200' ($dhM2.Code -eq 200) "GET: $($dhM2.Code)"

        # C6, headers: the page and the API say no-store; the static script does not.
        $dhH0 = Invoke-DhHttp 'GET' "$($dhA.Base)/"
        $dhH1 = Invoke-DhHttp 'GET' "$($dhA.Base)/index.html"
        $dhH2 = Invoke-DhHttp 'GET' "$($dhA.Base)/app.js"
        $dhH3 = Invoke-DhHttp 'GET' "$($dhA.Base)/app.css"
        $dhApiSeen = @($script:DhSeen | Where-Object { $_.Url.Contains('/api/') })
        $dhNoStoreMiss = @(@($dhH0, $dhH1) + $dhApiSeen | Where-Object { (Get-DhHeader $_ 'Cache-Control') -ne 'no-store' } | ForEach-Object { "$($_.Method) $($_.Url) -> [$(Get-DhHeader $_ 'Cache-Control')]" })
        Add-DhRow 'C6-case-page-and-api-no-store' (($dhH0.Code -eq 200) -and ($dhApiSeen.Count -ge 10) -and ($dhNoStoreMiss.Count -eq 0)) "page $($dhH0.Code); $($dhApiSeen.Count) API responses; without no-store: [$($dhNoStoreMiss -join '; ')]"
        $dhJsCache = Get-DhHeader $dhH2 'Cache-Control'
        $dhCssCache = Get-DhHeader $dhH3 'Cache-Control'
        Add-DhRow 'C6-control-static-script-no-cache' (($dhH2.Code -eq 200) -and ($dhJsCache -eq 'no-cache') -and ($dhH2.Body.Contains($script:DhStaticMarker)) -and ($dhH3.Code -eq 200) -and ($dhCssCache -eq 'no-cache')) "app.js $($dhH2.Code), Cache-Control [$dhJsCache], holds the static marker: $($dhH2.Body.Contains($script:DhStaticMarker)); app.css $($dhH3.Code), Cache-Control [$dhCssCache]"

        # C3: no CORS header on anything this server sent, beside proof the headers were read.
        $dhCors = @($script:DhSeen | Where-Object { $null -ne (Get-DhHeader $_ 'Access-Control-Allow-Origin') } | ForEach-Object { "$($_.Method) $($_.Url)" })
        $dhNoNosniff = @($script:DhSeen | Where-Object { (Get-DhHeader $_ 'X-Content-Type-Options') -ne 'nosniff' } | ForEach-Object { "$($_.Method) $($_.Url)" })
        Add-DhRow 'C3-case-no-cors-header' ($dhCors.Count -eq 0) "$(@($script:DhSeen).Count) responses; with Access-Control-Allow-Origin: [$($dhCors -join '; ')]"
        Add-DhRow 'C3-control-headers-were-read' ((@($script:DhSeen).Count -ge 15) -and ($dhNoNosniff.Count -eq 0)) "$(@($script:DhSeen).Count) responses; without X-Content-Type-Options nosniff: [$($dhNoNosniff -join '; ')]"
    }
    finally { Stop-DhServer $dhA }
    Start-Sleep -Seconds 1
    $dhLeft = @(Get-NetTCPConnection -LocalPort $dhPortA -State Listen -ErrorAction SilentlyContinue).Count
    Add-DhRow 'C2-case-stopped-by-process' (($dhA.Proc.HasExited) -and ($dhLeft -eq 0)) "process exited: $($dhA.Proc.HasExited); listeners left on the port: $dhLeft"

    $dhPortB = Get-DhFreePort 47900 47999
    $dhB = Start-DhServer $dhPortB
    try {
        Add-DhRow 'C2-case-two-starts-two-keys' (($dhA.Key -ne '') -and ($dhB.Key -ne '') -and ($dhA.Key -ne $dhB.Key) -and ($dhB.Url -match '#k=[0-9a-f]{64}$') -and (-not $dhB.Url.Contains('?'))) "first [$($dhA.Url)], second [$($dhB.Url)]"
    }
    finally { Stop-DhServer $dhB }

    # =======================================================================
    # The page server, driven in headless Edge
    # =======================================================================
    $dhOrigins = @()
    foreach ($dhF in @($dhF2, $dhF6)) {
        $dhUrl = ''
        try { $dhUrl = (Invoke-DhGit $dhF @('config', '--get', 'remote.origin.url')).Trim() } catch { $dhUrl = '' }
        if ($dhUrl -ne '') { $dhOrigins += $dhUrl }
    }
    $dhRootFull = [System.IO.Path]::GetFullPath($script:DhRoot).TrimEnd('\') + '\'
    $dhOutside = @($dhOrigins | Where-Object { -not ([System.IO.Path]::GetFullPath($_) + '\').StartsWith($dhRootFull, [System.StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $_ -PathType Container) })
    Add-DhRow 'HARNESS-origins-inside-scratch' (($dhOrigins.Count -eq 1) -and ($dhOutside.Count -eq 0)) "origins [$($dhOrigins -join ', ')]; outside the scratch root: [$($dhOutside -join ', ')]"
    if ($dhOutside.Count -gt 0) { throw 'an origin is outside the scratch root, so the remote reading is not allowed' }

    $dhPortP = Get-DhFreePort 47900 47999
    $dhSrv = Start-DhServer $dhPortP -DhOutward
    $dhEdge = $null
    try {
        Add-DhRow 'HARNESS-page-server-started' ($dhSrv.Key -ne '') "first line: [$($dhSrv.Line)]"
        if ($dhSrv.Key -eq '') { throw "the page server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhEdge = Start-DhEdge $dhEdgeExe
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        $dhOpened = [DateTime]::UtcNow

        # Every fixture that exists read, and the page showing all six.
        $dhAllRead = Wait-DhUntil {
            $dhPg = Get-DhPage $dhEdge
            $dhOk = (@($dhPg.menu).Count -eq 6)
            foreach ($dhF in $dhRead) { $dhRow = Get-DhMenuRow $dhPg $dhNames[$dhF]; if ($null -eq $dhRow -or [string]::IsNullOrEmpty($dhRow.local)) { $dhOk = $false } }
            $dhOk
        } 150 1000
        $dhPage = Get-DhPage $dhEdge
        Add-DhRow 'HARNESS-page-shows-every-fixture' $dhAllRead "menu rows $(@($dhPage.menu).Count) (wanted 6); status line [$($dhPage.status)]"
        if (-not $dhAllRead) { throw "the page did not show every fixture read in 150 s: $(Get-DhServerErr $dhSrv)" }

        # --- the expected readings, taken by the suite inside an act.
        $dhExp = Invoke-DhAct 'read the expected reports' {
            $dhOut = @{ List = $null; Local = @{}; Remote = @{} }
            $dhL = Invoke-DhK @('list', '-Json')
            $dhOut.List = ($dhL.Text | ConvertFrom-Json)
            foreach ($dhF in $dhRead) {
                $dhOut.Local[$dhF] = Get-DhReport $dhF
                $dhOut.Remote[$dhF] = Get-DhReport $dhF -DhRemote
            }
            $dhOut
        }
        $dhPage = Get-DhPage $dhEdge

        # C5: the marks, against list -Json and against the fixtures as built.
        $dhWantMarks = @{ 'fone' = 'open|0|0'; 'fshared' = 'open|0|0'; 'fdone' = 'concluded|0|0'; 'fquar' = 'open|0|1'; 'fgone' = 'open|1|0'; 'fpush' = 'open|0|0' }
        $dhMarkBad = @()
        foreach ($dhN in @($dhWantMarks.Keys)) {
            $dhRow = Get-DhMenuRow $dhPage $dhN
            $dhLi = @(@($dhExp.List.projects) | Where-Object { $_.name -eq $dhN })
            $dhFromList = ''
            if ($dhLi.Count -eq 1) { $dhFromList = ('{0}|{1}|{2}' -f $(if ($dhLi[0].concluded) { 'concluded' } else { 'open' }), $(if ($dhLi[0].rootExists) { '0' } else { '1' }), $(if ($dhLi[0].quarantine -eq $true) { '1' } else { '0' })) }
            $dhShown = if ($null -eq $dhRow) { 'absent' } else { '{0}|{1}|{2}' -f $dhRow.open, $dhRow.missing, $dhRow.q }
            if ($dhShown -ne $dhWantMarks[$dhN] -or $dhFromList -ne $dhWantMarks[$dhN]) { $dhMarkBad += "$dhN shown [$dhShown] list [$dhFromList] wanted [$($dhWantMarks[$dhN])]" }
        }
        Add-DhRow 'C5-case-menu-marks' ($dhMarkBad.Count -eq 0) "open|missing|quarantine mismatches: [$($dhMarkBad -join '; ')]"

        # The count is the report's actionable entries: a remote reading's report holds the local
        # entries and the remote-only ones, which the page shows together.
        $dhCountBad = @()
        $dhCountSeen = @()
        $dhNonZero = 0
        foreach ($dhF in $dhRead) {
            $dhWant = @($dhExp.Remote[$dhF].actionable).Count
            $dhRow = Get-DhMenuRow $dhPage $dhNames[$dhF]
            $dhShown = if ($null -eq $dhRow) { -1 } else { [int]$dhRow.count }
            $dhCountSeen += "$($dhNames[$dhF])=$dhShown"
            if ($dhWant -gt 0) { $dhNonZero++ }
            if ($dhShown -ne $dhWant) { $dhCountBad += "$($dhNames[$dhF]) shown $dhShown report $dhWant" }
        }
        Add-DhRow 'C5-case-menu-counts-equal-report' (($dhCountBad.Count -eq 0) -and ($dhNonZero -ge 3)) "counts shown [$($dhCountSeen -join ', ')]; fixtures with entries $dhNonZero (wanted 3 or more); mismatches: [$($dhCountBad -join '; ')]"

        # C5: the home list is exactly the union of the reports' entries plus the human-gate lines.
        $dhWantHome = New-Object System.Collections.Generic.List[string]
        foreach ($dhF in $dhRead) {
            $dhRep = $dhExp.Remote[$dhF]
            foreach ($dhA2 in @($dhRep.actionable)) { $dhWantHome.Add(('{0}|{1}|{2}' -f $dhNames[$dhF], $dhA2.kind, (@($dhA2.lines) -join "`n"))) }
            foreach ($dhU in @($dhRep.unfinished)) {
                if ($dhU.stage -ne 'awaiting-human') { continue }
                $dhNode = @(@($dhRep.state.nodes) | Where-Object { $_.id -eq $dhU.ws })
                $dhPh = @(@($dhRep.state.phases) | Where-Object { $_.id -eq $dhU.id })
                $dhWantHome.Add(('{0}|human-gate|{1} is at the human gate - {2}: {3}' -f $dhNames[$dhF], $dhU.id, $dhNode[0].title, $dhPh[0].scope))
            }
        }
        $dhGotHome = @(@($dhPage.home) | ForEach-Object { '{0}|{1}|{2}' -f $_.p, $_.kind, $_.text })
        $dhMissing = @($dhWantHome | Where-Object { $dhGotHome -notcontains $_ })
        $dhExtra = @($dhGotHome | Where-Object { $dhWantHome -notcontains $_ })
        # The comparison is not empty: the fixtures were built to give one entry of each of these.
        $dhWantKinds = @('fone|chase', 'fone|human-gate', 'fshared|progress-uncommitted', 'fdone|concluded', 'fpush|unpushed-reading')
        $dhKindsAbsent = @($dhWantKinds | Where-Object { $dhK = $_; @($dhWantHome | Where-Object { $_.StartsWith($dhK + '|') }).Count -ne 1 })
        Add-DhRow 'C5-case-home-list-equals-union' (($dhWantHome.Count -eq $dhGotHome.Count) -and ($dhMissing.Count -eq 0) -and ($dhExtra.Count -eq 0) -and ($dhKindsAbsent.Count -eq 0)) "wanted $($dhWantHome.Count), shown $($dhGotHome.Count); missing [$($dhMissing -join ' || ')]; extra [$($dhExtra -join ' || ')]; built entries not exactly once in the reports: [$($dhKindsAbsent -join ', ')]"
        # The expectation above takes the remote report as the whole: it holds only if the local
        # report is the remote one less the remote-only kinds.
        $dhRemoteOnly = @('unpushed-reading', 'remote-not-pulled', 'remote-behind', 'remote-not-checked')
        $dhLocalEqRemote = @()
        foreach ($dhF in $dhRead) {
            $dhL1 = (@($dhExp.Local[$dhF].actionable) | Where-Object { $dhRemoteOnly -notcontains $_.kind } | ForEach-Object { $_.kind + ':' + (@($_.lines) -join '/') }) -join '|'
            $dhL2 = (@($dhExp.Remote[$dhF].actionable) | Where-Object { $dhRemoteOnly -notcontains $_.kind } | ForEach-Object { $_.kind + ':' + (@($_.lines) -join '/') }) -join '|'
            $dhLocalRemote = @(@($dhExp.Local[$dhF].actionable) | Where-Object { $dhRemoteOnly -contains $_.kind })
            if ($dhL1 -ne $dhL2 -or $dhLocalRemote.Count -gt 0) { $dhLocalEqRemote += $dhNames[$dhF] }
        }
        $dhPushRep = @(@($dhExp.Remote[$dhF6].actionable) | Where-Object { $_.kind -eq 'unpushed-reading' -and (@($_.lines) -join ' ').Contains("have NOT reached the remote 'origin'") })
        Add-DhRow 'HARNESS-fpush-remote-report-has-not-pushed-line' ($dhPushRep.Count -eq 1) "fpush's remote report: not-pushed entries $($dhPushRep.Count); every entry [$((@($dhExp.Remote[$dhF6].actionable) | ForEach-Object { $_.kind + ': ' + (@($_.lines) -join ' ') }) -join ' || ')]"
        Add-DhRow 'HARNESS-local-is-remote-less-remote-kinds' ($dhLocalEqRemote.Count -eq 0) "fixtures whose local report is not the remote one less the remote-only kinds: [$($dhLocalEqRemote -join ', ')]"

        # C13: the marker is text.
        $dhOneRow = Get-DhMenuRow $dhPage 'fone'
        $dhOneHome = @(Get-DhHomeOf $dhPage 'fone')
        $dhChase = @($dhOneHome | Where-Object { $_.kind -eq 'chase' -and $_.text.Contains($dhMarker) })
        $dhGate = @($dhOneHome | Where-Object { $_.kind -eq 'human-gate' -and $_.text.Contains($dhMarker) })
        Add-DhRow 'C13-case-marker-literal-in-menu' (($null -ne $dhOneRow) -and $dhOneRow.text.Contains($dhMarker)) "fone's menu row text: [$(if ($null -ne $dhOneRow) { $dhOneRow.text } else { 'absent' })]"
        Add-DhRow 'C13-case-marker-literal-in-home-list' (($dhChase.Count -eq 1) -and ($dhGate.Count -eq 1)) "fone's chase entries holding the marker $($dhChase.Count), human-gate entries holding it $($dhGate.Count) (wanted 1 and 1)"
        Add-DhRow 'C13-case-no-marker-element' ($dhPage.probe -eq 'none') "document.querySelector('#dashprobe'): $($dhPage.probe)"
        Add-DhRow 'C13-control-page-made-element-found' ($dhPage.made -eq 'found') "document.querySelector('#home-list'): $($dhPage.made)"

        $dhDoneRow = Get-DhMenuRow $dhPage 'fdone'
        Add-DhRow 'TEXT-case-non-ascii-title' (($null -ne $dhDoneRow) -and $dhDoneRow.text.Contains($dhAccent)) "fdone's menu row text: [$(if ($null -ne $dhDoneRow) { $dhDoneRow.text } else { 'absent' })]"

        # C5 control: one more overdue entry, one more line and a count one higher.
        $dhQ0 = Get-DhMenuRow $dhPage 'fquar'
        $dhQ0Count = [int]$dhQ0.count
        $dhQ0Lines = @(Get-DhHomeOf $dhPage 'fquar').Count
        [void](Invoke-DhAct 'give fquar an overdue phase' { Assert-DhK @('revise-phase', '-Path', $dhF4, '-Phase', 'W1.1', '-Due', '2020-01-01') })
        $dhQShown = Wait-DhUntil { $dhPg = Get-DhPage $dhEdge; $dhR = Get-DhMenuRow $dhPg 'fquar'; ($null -ne $dhR -and [int]$dhR.count -ne $dhQ0Count) } 30
        $dhPage = Get-DhPage $dhEdge
        $dhQ1 = Get-DhMenuRow $dhPage 'fquar'
        $dhQ1Home = @(Get-DhHomeOf $dhPage 'fquar')
        $dhQOver = @($dhQ1Home | Where-Object { $_.kind -eq 'overdue' })
        Add-DhRow 'C5-control-one-more-overdue-entry' ($dhQShown -and ([int]$dhQ1.count -eq $dhQ0Count + 1) -and ($dhQ1Home.Count -eq $dhQ0Lines + 1) -and ($dhQOver.Count -eq 1)) "fquar count $dhQ0Count -> $($dhQ1.count), lines $dhQ0Lines -> $($dhQ1Home.Count), overdue lines $($dhQOver.Count)"

        # --- C7: a change reaches the page, with one local reading for it.
        $dhAfter = [DateTime]::UtcNow
        $dhFreshRemote = Wait-DhUntil { (Get-DhLastRemoteStart $dhF1) -gt $dhAfter } 75 1000
        Start-Sleep -Seconds 4
        $dhC0 = Get-DhCallCount $dhF1 $false
        Start-Sleep -Seconds 10
        $dhC1 = Get-DhCallCount $dhF1 $false
        Add-DhRow 'C7-control-no-write-no-reading' ($dhFreshRemote -and ($dhC1 -eq $dhC0)) "a fresh remote reading of fone seen: $dhFreshRemote; fone's local readings over 10 s with no write: $dhC0 -> $dhC1"
        [void](Invoke-DhAct 'put fone W1.3 at the human gate' { Assert-DhK @('set-stage', '-Path', $dhF1, '-Phase', 'W1.3', '-Stage', 'awaiting-human') })
        # The clock starts when the write ended, not after the act's snapshot was taken.
        $dhT0 = $script:DhActBodyDone
        $dhSeen7 = Wait-DhUntil { $dhPg = Get-DhPage $dhEdge; @(Get-DhHomeOf $dhPg 'fone' | Where-Object { $_.kind -eq 'human-gate' -and $_.phase -eq 'W1.3' }).Count -eq 1 } 15 250
        $dhElapsed = ([DateTime]::UtcNow - $dhT0).TotalSeconds
        Start-Sleep -Seconds 6
        $dhC2 = Get-DhCallCount $dhF1 $false
        Add-DhRow 'C7-case-write-shows-within-10s' ($dhSeen7 -and $dhElapsed -le 10) ("the write showed on the page after {0:N1} s (shown: {1})" -f $dhElapsed, $dhSeen7)
        Add-DhRow 'C7-case-one-reading-per-change' ($dhC2 -eq $dhC1 + 1) "fone's local readings: $dhC1 before the write, $dhC2 after it (wanted one more)"
        $script:DhC7Seconds = $dhElapsed

        # --- C8: the remote reading over 130 s with the page open, no POST made to this server.
        $dhUntil = $dhOpened.AddSeconds(130)
        while ([DateTime]::UtcNow -lt $dhUntil) { Start-Sleep -Seconds 1 }
        $dhAuto = @()
        $dhAutoOk = $true
        foreach ($dhF in $dhRead) {
            $dhN8 = Get-DhCallCount $dhF $true $dhOpened $dhUntil
            $dhAuto += "$($dhNames[$dhF])=$dhN8"
            if ($dhN8 -lt 2 -or $dhN8 -gt 3) { $dhAutoOk = $false }
        }
        Add-DhRow 'C8-case-remote-two-or-three-in-130s' $dhAutoOk "remote readings from the page opening over 130 s: [$($dhAuto -join ', ')] (each wanted 2 or 3)"

        # The click, made when no automatic reading is due for 30 s.
        $dhQuiet = Wait-DhUntil {
            $dhOk = $true
            foreach ($dhF in $dhRead) { if (([DateTime]::UtcNow - (Get-DhLastRemoteStart $dhF)).TotalSeconds -gt 30) { $dhOk = $false } }
            $dhOk
        } 90 500
        $dhBefore = @{}
        foreach ($dhF in $dhRead) { $dhBefore[$dhF] = Get-DhCallCount $dhF $true }
        [void](Invoke-DhJs $dhEdge "(function(){ document.getElementById('refresh').click(); return JSON.stringify('clicked'); })()")
        Start-Sleep -Seconds 15
        $dhPress = @()
        $dhPressOk = $dhQuiet
        foreach ($dhF in $dhRead) {
            $dhNow8 = Get-DhCallCount $dhF $true
            $dhPress += "$($dhNames[$dhF])=$($dhBefore[$dhF])->$dhNow8"
            if ($dhNow8 -ne $dhBefore[$dhF] + 1) { $dhPressOk = $false }
        }
        Add-DhRow 'C8-case-button-one-more-at-once' $dhPressOk "quiet before the click: $dhQuiet; remote readings before -> 15 s after the click: [$($dhPress -join ', ')]"

        # The not-pushed line, with its read time, kept through a local reading.
        $dhPage = Get-DhPage $dhEdge
        $dhUp = @(Get-DhHomeOf $dhPage 'fpush' | Where-Object { $_.kind -eq 'unpushed-reading' -and $_.text.Contains("have NOT reached the remote 'origin'") })
        $dhPushAll = @(Get-DhHomeOf $dhPage 'fpush' | ForEach-Object { "$($_.kind): $($_.text) ($($_.readAt))" })
        Add-DhRow 'C8-case-not-pushed-line-with-read-time' (($dhUp.Count -eq 1) -and ($dhUp[0].readAt -match '^read at \S')) "fpush's not-pushed entries $($dhUp.Count); read time [$(if ($dhUp.Count -gt 0) { $dhUp[0].readAt } else { '' })]; every fpush entry: [$($dhPushAll -join ' || ')]"
        $dhL6 = Get-DhCallCount $dhF6 $false
        [void](Invoke-DhAct 'note friction on fpush' { Assert-DhK @('note-friction', '-Path', $dhF6, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'a local change') })
        $dhLocal6 = Wait-DhUntil {
            $dhPg = Get-DhPage $dhEdge
            $dhR = Get-DhMenuRow $dhPg 'fpush'
            ((Get-DhCallCount $dhF6 $false) -gt $dhL6) -and ($null -ne $dhR) -and ([string]::CompareOrdinal([string]$dhR.local, [string]$dhR.remote) -gt 0)
        } 30
        $dhPage = Get-DhPage $dhEdge
        $dhUp2 = @(Get-DhHomeOf $dhPage 'fpush' | Where-Object { $_.kind -eq 'unpushed-reading' -and $_.text.Contains("have NOT reached the remote 'origin'") })
        $dhRow6 = Get-DhMenuRow $dhPage 'fpush'
        Add-DhRow 'C8-case-not-pushed-line-kept-after-local-reading' ($dhLocal6 -and ($dhUp2.Count -eq 1)) "a local reading of fpush after its remote one: $dhLocal6 (local [$($dhRow6.local)], remote [$($dhRow6.remote)]); not-pushed entries still shown: $($dhUp2.Count)"

        # The not-committed warning leaves within 70 s of a commit made with git alone.
        $dhW0 = @(Get-DhHomeOf $dhPage 'fshared' | Where-Object { $_.kind -eq 'progress-uncommitted' }).Count
        Add-DhRow 'C8-control-warning-shown-before-commit' ($dhW0 -eq 1) "fshared's not-committed warnings before the commit: $dhW0"
        [void](Invoke-DhAct 'commit fshared progress with git' { Save-DhCommit $dhF2 'progress' })
        $dhT8 = [DateTime]::UtcNow
        $dhGone = Wait-DhUntil { $dhPg = Get-DhPage $dhEdge; @(Get-DhHomeOf $dhPg 'fshared' | Where-Object { $_.kind -eq 'progress-uncommitted' }).Count -eq 0 } 70 1000
        Add-DhRow 'C8-case-warning-leaves-within-70s' $dhGone ("the warning left the page: {0} after {1:N0} s" -f $dhGone, ([DateTime]::UtcNow - $dhT8).TotalSeconds)

        # C12's stale-stat window: a tracked file of fshared's progress folder moved back in time,
        # then a reading of it. The state tool's 'git status' is limited to the progress folder, and
        # git refreshes only the index entries a status reads, so the file must be under it: a
        # 'git status' that may take optional locks then rewrites .git\index in this window.
        $dhStaleRel = @((Invoke-DhGit $dhF2 @('ls-files', 'progress')) -split "`n" | Where-Object { $_ -ne '' }) | Select-Object -First 1
        $dhStaleFile = if ($null -ne $dhStaleRel) { Join-Path $dhF2 ($dhStaleRel -replace '/', '\') } else { '' }
        Add-DhRow 'HARNESS-stale-stat-file-tracked-under-progress' (($dhStaleFile -ne '') -and (Test-Path -LiteralPath $dhStaleFile -PathType Leaf)) "the tracked progress file moved back: [$dhStaleRel]"
        $dhStale = Invoke-DhAct 'move a tracked fshared progress file back in time' {
            if ($dhStaleFile -ne '') { (Get-Item -LiteralPath $dhStaleFile).LastWriteTimeUtc = [DateTime]::UtcNow.AddMinutes(-5) }
            [DateTime]::UtcNow
        }
        $dhReadAfter = Wait-DhUntil {
            $dhSeenRead = $false
            foreach ($dhC in @(Get-DhCalls)) { if ($dhC.At -gt $dhStale -and (' ' + $dhC.Args + ' ').Contains(" -Path $dhF2 ")) { $dhSeenRead = $true } }
            $dhSeenRead
        } 75 1000
        Start-Sleep -Seconds 8
        Add-DhRow 'HARNESS-fshared-read-after-stale-stat' $dhReadAfter "a reading of fshared began after its progress file was moved back: $dhReadAfter"

        # C12 control: a file planted in a window is found in that window. The stale-stat window is
        # closed first, so a change in it is counted against the server and not taken for the plant.
        Close-DhWindow
        $script:DhLastAct = 'after the stale-stat window'
        $dhFaultsBefore = @($script:DhWindowFaults).Count
        $dhPlant = Join-Path $dhHome '.keel\dash-planted.txt'
        [void](Invoke-DhAct 'plant a file' { Set-DhFile $dhPlant "planted`n" })
        Remove-Item -LiteralPath $dhPlant -Force
        Close-DhWindow
        $dhPlanted = @($script:DhWindowFaults | Select-Object -Skip $dhFaultsBefore)
        $script:DhWindowFaults = @($script:DhWindowFaults | Select-Object -First $dhFaultsBefore)
        Add-DhRow 'C12-control-planted-file-found' (($dhPlanted.Count -eq 1) -and ($dhPlanted[0] -like "*gone $dhPlant*")) "faults in the planted window: [$($dhPlanted -join ' || ')]"
        $script:DhLastAct = 'after the planted window'
        Start-Sleep -Seconds 5
    }
    finally {
        Stop-DhServer $dhSrv
        Close-DhWindow
        $script:DhLastSnap = $null
        Stop-DhEdge $dhEdge
    }

    # C6, the cache: the API marker in no cached file, the static marker in at least one.
    if ($null -ne $dhEdge) {
        $dhCache = Join-Path $dhEdge.Profile 'Default\Cache'
        $dhApiFiles = Get-DhMarkerFileCount $dhCache $dhApiMarker
        $dhStaticFiles = Get-DhMarkerFileCount $dhCache $script:DhStaticMarker
        Add-DhRow 'C6-control-static-marker-in-cache' ($dhStaticFiles -ge 1) "files in the Edge cache holding the static script's marker: $dhStaticFiles"
        Add-DhRow 'C6-case-api-marker-not-in-cache' ($dhApiFiles -eq 0) "files in the Edge cache holding the marker served only by the API: $dhApiFiles"
        $script:DhCacheCounts = "api marker $dhApiFiles, static marker $dhStaticFiles"
    }

    # The second session: the project page, over the six fixtures above and three more.
    Invoke-DhPageCases -DhMarker $dhMarker -DhEdgeExe $dhEdgeExe -DhOld @{ fone = $dhF1; fshared = $dhF2; fdone = $dhF3; fquar = $dhF4; fpush = $dhF6 }

    # The third session: how the page looks and is worked, over a fixture of its own and three above.
    Invoke-DhLookCases -DhEdgeExe $dhEdgeExe -DhOld @{ fquar = $dhF4 }

    # The fourth session: the list of sessions, over fixtures, a home and transcripts of its own.
    if ($Only -eq '') { Invoke-DhListCases -DhMarker $dhMarker -DhEdgeExe $dhEdgeExe }

    # C12 over the sessions: every window from the first fixtures to the end.
    Add-DhRow 'C12-case-server-writes-nothing' (($script:DhWindowCount -ge 20) -and (@($script:DhWindowFaults).Count -eq 0)) "$($script:DhWindowCount) windows checked; changes made in them: [$(@($script:DhWindowFaults) -join ' || ')]"
}

# ---------------------------------------------------------------------------
# Isolation, then the run
# ---------------------------------------------------------------------------
$DhTempBaseFull = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath()).TrimEnd('\', '/')
$script:DhRoot = Join-Path $DhTempBaseFull ('keel-dash-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $script:DhRoot -Force | Out-Null
$DhRootFull = (Get-Item -LiteralPath $script:DhRoot).FullName.TrimEnd('\', '/')
if (-not $DhRootFull.StartsWith("$DhTempBaseFull$([System.IO.Path]::DirectorySeparatorChar)", [System.StringComparison]::OrdinalIgnoreCase)) {
    [Console]::Error.WriteLine("test-dashboard: refusing to run - scratch root '$DhRootFull' does not resolve inside '$DhTempBaseFull'.")
    exit 1
}
$script:DhRoot = $DhRootFull
$script:DhHome = Join-Path $script:DhRoot 'home'
New-Item -ItemType Directory -Path $script:DhHome -Force | Out-Null
$script:DhWatched = @()
$script:DhC7Seconds = -1
$script:DhCacheCounts = ''

foreach ($DhVar in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'GIT_*' })) { Remove-Item -LiteralPath "Env:$($DhVar.Name)" }
$DhGitGlobal = Join-Path $script:DhRoot 'gitglobal'
# No housekeeping git starts by itself after a commit, a push or a pull (an automatic gc, a
# receiving repository's gc, a maintenance run): each can run on after the command that started it
# returns, and change a file in a window the suite closes.
Set-DhFile $DhGitGlobal "[gc]`n`tauto = 0`n[receive]`n`tautogc = false`n[maintenance]`n`tauto = false`n"
$env:GIT_CONFIG_GLOBAL = $DhGitGlobal
$env:GIT_CONFIG_NOSYSTEM = '1'
$env:HOME = $script:DhRoot
$env:KEEL_OUTWARD = 'block'
$env:PSModuleAnalysisCachePath = Join-Path $script:DhRoot 'mac\ModuleAnalysisCache'

$script:DhFakeDir = Join-Path $script:DhRoot 'fake-gh'
$DhFakeLog = Join-Path $script:DhRoot 'fake-gh.log'
New-Item -ItemType Directory -Path $script:DhFakeDir -Force | Out-Null
Set-Content -LiteralPath (Join-Path $script:DhFakeDir 'gh.cmd') -Encoding ASCII -Value @(
    '@echo off',
    ('echo %*>>"' + $DhFakeLog + '"'),
    'echo fake gh: test-dashboard.ps1 never calls GitHub 1>&2',
    'exit /b 7')
$DhPrevPath = $env:PATH
$env:PATH = $script:DhFakeDir + ';' + $DhPrevPath

# The stand-in state tool. It appends its line with a retry, since the server may run two at once.
$script:DhCallLog = Join-Path $script:DhRoot 'calls.log'
$script:DhStandIn = Join-Path $script:DhRoot 'stand-in.ps1'
Set-DhFile $script:DhStandIn (
    "`$dhLine = [DateTime]::UtcNow.ToString('o') + [char]9 + (`$args -join ' ') + [char]13 + [char]10`n" +
    "for (`$dhI = 0; `$dhI -lt 50; `$dhI++) {`n" +
    "    try { [System.IO.File]::AppendAllText('$($script:DhCallLog)', `$dhLine, (New-Object System.Text.UTF8Encoding(`$false))); break }`n" +
    "    catch { Start-Sleep -Milliseconds 20 }`n" +
    "}`n" +
    "& '$($DhWrapper)' @args`n" +
    "exit `$LASTEXITCODE`n")

# The stand-in session reader. It logs when each run began and ended, does for a project what the modes
# file says (a line 'name=20' waits 20 s first, 'name=fail' ends with exit 5, 'name=throw' breaks with an
# uncaught error), then runs the reader beside the server under test, or this repository's when that
# server has none.
$DhReader = Join-Path (Split-Path -Parent $DhServer) 'keel-sessions.ps1'
if (-not (Test-Path -LiteralPath $DhReader -PathType Leaf)) { $DhReader = Join-Path $DhRepoRoot 'plugins\keel-surfaces\skills\keel-dashboard\wrappers\keel-sessions.ps1' }
$script:DhPriceFile = Join-Path (Split-Path -Parent (Split-Path -Parent $DhReader)) 'prices.json'
$script:DhReaderLog = Join-Path $script:DhRoot 'reader-calls.log'
$script:DhReaderModes = Join-Path $script:DhRoot 'reader-modes.txt'
$script:DhReaderStandIn = Join-Path $script:DhRoot 'stand-in-reader.ps1'
Set-DhFile $script:DhReaderModes ''
Set-DhFile $script:DhReaderStandIn (
    "`$dhName = ''`n" +
    "for (`$dhI = 0; `$dhI -lt `$args.Count - 1; `$dhI++) { if (`$args[`$dhI] -eq '-Project') { `$dhName = `$args[`$dhI + 1] } }`n" +
    "function Write-DhMark(`$DhWhat) { [System.IO.File]::AppendAllText('$($script:DhReaderLog)', [DateTime]::UtcNow.ToString('o') + [char]9 + `$DhWhat + [char]9 + `$dhName + [char]10) }`n" +
    "Write-DhMark 'begin'`n" +
    "`$dhMode = ''`n" +
    "foreach (`$dhL in [System.IO.File]::ReadAllLines('$($script:DhReaderModes)')) { if (`$dhL.StartsWith(`$dhName + '=')) { `$dhMode = `$dhL.Substring(`$dhName.Length + 1) } }`n" +
    "if (`$dhMode -eq 'fail') { [Console]::Error.WriteLine('cannot read C:\kdreaderpath\x'); Write-DhMark 'end'; exit 5 }`n" +
    "if (`$dhMode -eq 'throw') { Write-DhMark 'end'; throw 'the reader <itself> broke' }`n" +
    "if (`$dhMode -ne '') { Start-Sleep -Seconds ([int]`$dhMode) }`n" +
    "& '$DhReader' @args`n" +
    "`$dhCode = `$LASTEXITCODE`n" +
    "Write-DhMark 'end'`n" +
    "exit `$dhCode`n")

$DhFailed = 0
$DhAbort = ''
try {
    try { Invoke-DhCases }
    catch { $DhAbort = $_.Exception.Message + ' (at line ' + $_.InvocationInfo.ScriptLineNumber + ')' }

    Write-Output ''
    Write-Output "== dashboard: $DhServer"
    foreach ($DhRow in @($script:DhRows)) {
        if (-not $DhRow.Ok) { $DhFailed++ }
        if ($List -or -not $DhRow.Ok) {
            Write-Output ("  {0}  {1,-52} {2}" -f $(if ($DhRow.Ok) { 'PASS' } else { 'FAIL' }), $DhRow.Name, $DhRow.Why)
        }
    }
    if ($DhAbort) {
        # A fixture step that failed stops the run; it is a failure, never a short green list.
        $DhFailed++
        Write-Output "  FAIL  fixture step: $DhAbort"
    }
    if ($script:DhC7Seconds -ge 0) { Write-Output ("  report: a write reached the page {0:N1} s after the write ended" -f $script:DhC7Seconds) }
    if ($script:DhCacheCounts) { Write-Output "  report: Edge cache files holding a marker: $($script:DhCacheCounts)" }
}
finally {
    $env:PATH = $DhPrevPath
    foreach ($DhLeft in @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $null -ne $_.CommandLine -and $_.CommandLine.Contains($script:DhRoot) -and $_.ProcessId -ne $PID })) {
        try { Stop-Process -Id $DhLeft.ProcessId -Force -ErrorAction Stop } catch { }
    }
    Start-Sleep -Seconds 1
    if (Test-Path -LiteralPath $script:DhRoot) {
        try { Remove-Item -LiteralPath $script:DhRoot -Recurse -Force -ErrorAction Stop } catch { }
    }
}

Write-Output ''
Write-Output ("test-dashboard: {0} case(s), {1} failure(s)." -f @($script:DhRows).Count, $DhFailed)
if ($DhFailed -gt 0) { exit 1 }
exit 0
