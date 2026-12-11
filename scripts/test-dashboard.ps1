<#
    test-dashboard.ps1 - the suite for keel's read-only local dashboard:
    plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1 and its page in web/.

    WHY THIS EXISTS. The dashboard is a local web server that reads every project through the state
    tool and shows, in a browser, the projects and one list of what needs the operator. It must
    listen on the loopback address only, refuse any request without its per-start key, show exactly
    what the state tool reports, follow a change within seconds, take the remote reading once a
    minute and on its button, show every text as text, keep no copy of project data in the
    browser's cache, and write nothing. Each of those is a row here.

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
           suite's own acts, a window after a stale-stat act included / a file planted in a window
           is found
    Rows named HARNESS- check the fixtures and the instruments and pass whatever server runs; a row
    named <check>-case- needs the dashboard to pass; a <check>-control- row may pass without it.

    NOT COVERED: browsers other than Edge, and how the page looks at any width; the server's own
    search for keel-state.ps1 when -StateTool is not given; opening a browser without -NoBrowser;
    HEAD requests; what a real project shows, which is read in real use, not here.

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
    call shape: 'status -Path <root> -Report' with ' -Remote' for a remote reading.

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-dashboard.ps1
      ... -List                    every row, passing rows included
      ... -AgainstServer <path>    run against another keel-dashboard.ps1 laid out as the skill is
                                   (its web folder beside its wrappers folder); for a mutation pass.
                                   Human-invoked, not on the push path.

    Exit 0 = every row behaved. Exit 1 = at least one did not.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [switch]$List,
    [string]$AgainstServer = ''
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
function Invoke-DhK {
    param([string[]]$DhArgs, [switch]$DhOutward)
    $dhPrevProfile = $env:USERPROFILE
    $dhPrevOutward = $env:KEEL_OUTWARD
    $dhPrevPref = $ErrorActionPreference
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $script:DhHome
    if ($DhOutward) { $env:KEEL_OUTWARD = 'allow' }
    $ErrorActionPreference = 'Continue'
    $dhOut = @()
    $dhCode = 0
    $dhPass = @($DhArgs | ForEach-Object { ConvertTo-DhNativeArg $_ })
    try {
        $dhOut = @(& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script:DhWrapper @dhPass 2>&1 | ForEach-Object {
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
    param([string[]]$DhArgs, [switch]$DhOutward)
    $dhR = Invoke-DhK $DhArgs -DhOutward:$DhOutward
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
            $dhSha = ''
            try { $dhSha = Get-DhSha ([System.IO.File]::ReadAllBytes($dhF.FullName)) } catch { $dhSha = 'unreadable' }
            $dhMap[$dhF.FullName] = ('{0}:{1}:{2}' -f $dhF.Length, $dhF.LastWriteTimeUtc.Ticks, $dhSha)
        }
    }
    return $dhMap
}

function Compare-DhSnap {
    param($DhA, $DhB)
    $dhOut = @()
    foreach ($dhK in @($DhB.Keys)) {
        if (-not $DhA.ContainsKey($dhK)) { $dhOut += "new $dhK" }
        elseif ($DhA[$dhK] -ne $DhB[$dhK]) { $dhOut += "changed $dhK" }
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

# One act of the suite's own: what it changes is the suite's, not the server's.
function Invoke-DhAct {
    param([string]$DhName, [scriptblock]$DhBody)
    Close-DhWindow
    $dhResult = & $DhBody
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
        $dhPsi.Arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Port {1} -NoBrowser -StateTool "{2}"' -f $script:DhServer, $DhPort, $script:DhStandIn)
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
    param([string]$DhExe)
    $dhPort = Get-DhFreePort 48100 48199
    $dhProfile = Join-Path $script:DhRoot 'edge-profile'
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

# Evaluates an expression that returns a JSON string, and returns it parsed.
function Invoke-DhJs {
    param($DhEdge, [string]$DhExpr)
    $dhR = Invoke-DhCdp $DhEdge 'Runtime.evaluate' @{ expression = $DhExpr; returnByValue = $true }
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
        $dhT0 = [DateTime]::UtcNow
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

    Add-DhRow 'C12-case-server-writes-nothing' (($script:DhWindowCount -ge 8) -and (@($script:DhWindowFaults).Count -eq 0)) "$($script:DhWindowCount) windows checked; changes made in them: [$(@($script:DhWindowFaults) -join ' || ')]"

    # C6, the cache: the API marker in no cached file, the static marker in at least one.
    if ($null -ne $dhEdge) {
        $dhCache = Join-Path $dhEdge.Profile 'Default\Cache'
        $dhApiFiles = Get-DhMarkerFileCount $dhCache $dhApiMarker
        $dhStaticFiles = Get-DhMarkerFileCount $dhCache $script:DhStaticMarker
        Add-DhRow 'C6-control-static-marker-in-cache' ($dhStaticFiles -ge 1) "files in the Edge cache holding the static script's marker: $dhStaticFiles"
        Add-DhRow 'C6-case-api-marker-not-in-cache' ($dhApiFiles -eq 0) "files in the Edge cache holding the marker served only by the API: $dhApiFiles"
        $script:DhCacheCounts = "api marker $dhApiFiles, static marker $dhStaticFiles"
    }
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
Set-DhFile $DhGitGlobal ''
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
    if ($script:DhC7Seconds -ge 0) { Write-Output ("  report: a write reached the page after {0:N1} s" -f $script:DhC7Seconds) }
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
