<#
    keel-dashboard.ps1 - keel's local dashboard.

    Serves a page on http://127.0.0.1:<port>/ that lists every project keel knows on this machine
    and one list of what needs the operator across them. A project's entries and its plan's state come from the state
    tool: 'list -Json' for the projects, and 'status -Path <root> -Report' for each project, which
    carries the lines 'status -Actionable' prints, each with its kind; its documents and its sessions
    are told below. It reads a project again when the write time of the path its report names has moved (checked
    every 2 s), and with its git remote ('status -Report -Remote') once a minute and when the page
    asks. It writes one file, its settings, which hold the order and the archive the page sets too, makes
    an empty folder for each session that is to make a new project, and opens the transcripts of the sessions it started and no
    other's (see STARTING SESSIONS and AFTER A STOP).

    STARTING SESSIONS. On a request that names an item, never a text, it starts a Claude Code session
    for what the project names as next, or for a phase that may start out of order; on one that carries
    the operator's own text, a session with no phase in a project's folder, or one for a new project in
    a folder of the dashboard's own. It starts none anywhere else. It passes what a session
    says and asks to the page, and takes replies, with images or without, answers, a stop, a change of mode and an end. It
    refuses every other item with the reasons the state tool gave, and a text that only names an item; asks for a confirm where the project
    is already open in a session, this page's or not; and never resumes a session that a running
    process holds. Its sessions end when it does, however it ends, so start it from a terminal and not
    from a Claude Code session. keel-runner.ps1 beside this script holds all of it, and its header says
    what is started, with which arguments and environment, and what %USERPROFILE%\.keel\dashboard\
    settings.json holds.

    AFTER A STOP. A session this dashboard started, and that runs no more, says what it was doing
    beside its item, or under its box where it has none, shows its earlier conversation and can be
    reopened under its own id. Both are read from the transcript Claude Code keeps of it. 'stoppedSessions' in /api/overview names such sessions and
    holds nothing they said; /api/session/stopped and /api/session/read, which take an id of the
    settings file's list, say the rest.

    THE SESSIONS. What each Claude Code session of a project did and cost comes from a script of its
    own, keel-sessions.ps1 beside this one, run as a child: one at a time for all projects, beside the
    state tool's reads and never on the request loop. That script reads the transcripts and writes its
    records under %USERPROFILE%\.keel\dashboard\sessions\. It starts for a project once after the
    server does, and then at most once a minute and only when a transcript moved: this server looks at
    the names, sizes and write times of the .jsonl files in the transcript folders whose names begin
    as the reader said the project's do. A run that failed is not tried again until one moves.

      -Port <n>          the port on 127.0.0.1 (default 47800)
      -NoBrowser         print the page's address, with its key, instead of opening a browser
      -StateTool <path>  the path of keel-state.ps1. Without it, the copy beside this plugin in a
                         clone of the keel repository is used if it exists; an installed copy keeps
                         each plugin in a folder of its own, so there it must be given.
      -SessionReader <path>  another session reader than keel-sessions.ps1 beside this script
      -Claude <path>     the claude.exe to start sessions with. Without it, the first one on the PATH,
                         else .local\bin\claude.exe in the user folder; with none, starts are refused.

    Exit 2: -Port, -StateTool, -SessionReader or -Claude cannot be used, or keel-runner.ps1 is missing. Exit 3: the listener could not start (the port is
    taken, say). Otherwise it runs until its process is stopped.

    THE GUARD. It listens on 127.0.0.1 alone. At each start it makes a 64-hex key, which reaches the
    page only in the address's fragment (#k=...), so it never travels in a request line or a log.
    Every /api/ request must carry the key in the X-Keel-Key header; a key in the query string is
    never read. A POST must also carry this server's own Origin and Content-Type application/json,
    and a body of at most 4096 bytes, but 28 MB for a reply and for /api/session/start-text, whose
    images are in it, 256 KB for an answer and 64 KB for /api/projects (413 over it).
    /api/refresh, /api/choices, /api/projects and the /api/session/ routes take a POST and nothing else; any other
    POST, and any method but GET, HEAD and POST, is 405. No response carries a CORS header. Every response
    but the two static files says Cache-Control: no-store; the static script and style carry no
    project data and are sent with no-cache.

    THE PROJECT PAGE. GET /api/project?name=<project> sends one project's plan as the page draws it:
    its goals, nodes and phases (each phase's recorded gate verdicts among them), the reasons each
    unfinished phase is or is not next, next, others, unowned, who this machine is and every person,
    all taken from that project's last 'status -Report'. The project's root, each phase's stored
    promptPath and the folders the report names stay in this process: the answer has no field for them. A
    line the state tool prints, an entry or an error among them, is sent as it is and can name a path.
    'sessions' in it holds a mark that changes with the session records, and why the last reading of
    them failed. GET /api/sessions?name=<project> sends the records themselves, as the reader printed
    them but for the transcript folder names; it is 404 until they have been read once.

    THE ORDER. /api/overview sends the projects in the order the operator gave them on the page, one not
    in it yet first, each with whether it is archived. /api/projects moves one before or after
    another, archives one or restores one. Both are choices of the page alone: they stand in the
    settings file, and nothing in a project or its state changes.

    THE NAME IN AN ADDRESS. A browser keeps the addresses it opens, so each project is sent with a
    'ref', the text the page puts in an address: the project's name, or, where 'list -Json' says its
    quarantine is on or could not be read, a code: 'q-' and 16 hex characters made from the name and
    the root. The code is made in memory at each reading of the list, so it is the same after a
    restart. Each route above takes a project's name or its code, whichever its ref is now; a
    project's exact name wins.

    DOCUMENTS. GET /api/doc?project=<project>&phase=<id>&doc=plan|prompt sends one document of one
    phase as text, and besides its own page files, its settings, Claude Code's files of open sessions
    and the transcripts of its own sessions, these two are the only files this server opens:
    'plan' is plan.md in the folder the project's last report names for that phase; 'prompt' is the
    phase's stored promptPath, read only when its full path lies inside the project's root. A request
    names a phase id and a document name, never a path: a document name other than the two is 400, a
    phase id holding anything but letters, digits and single dots between them is 400, and a project
    or phase the last report does not hold is 404, each refused before any file is touched.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

param(
    [int]$Port = 47800,
    [switch]$NoBrowser,
    [string]$StateTool = '',
    [string]$SessionReader = '',
    [string]$Claude = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

# Every local is Kd-prefixed: variable names ignore case, and a local named like a parameter IS
# that parameter.

if ($Port -lt 1024 -or $Port -gt 65535) {
    [Console]::Error.WriteLine("keel-dashboard: -Port must be between 1024 and 65535; got $Port.")
    exit 2
}

$KdTool = ''
if ([string]::IsNullOrWhiteSpace($StateTool)) {
    $kdSibling = Join-Path $PSScriptRoot '..\..\..\..\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
    if (Test-Path -LiteralPath $kdSibling -PathType Leaf) { $KdTool = (Resolve-Path -LiteralPath $kdSibling).Path }
    else {
        [Console]::Error.WriteLine('keel-dashboard: no -StateTool was given and no keel-state.ps1 sits beside this plugin, as it does in a clone of the keel repository. Pass -StateTool with the path of keel-state.ps1 this machine uses.')
        exit 2
    }
}
elseif (Test-Path -LiteralPath $StateTool -PathType Leaf) { $KdTool = (Resolve-Path -LiteralPath $StateTool).Path }
else {
    [Console]::Error.WriteLine("keel-dashboard: -StateTool '$StateTool' is not a file.")
    exit 2
}

$KdReader = $SessionReader
if ([string]::IsNullOrWhiteSpace($KdReader)) { $KdReader = Join-Path $PSScriptRoot 'keel-sessions.ps1' }
if (-not (Test-Path -LiteralPath $KdReader -PathType Leaf)) {
    [Console]::Error.WriteLine("keel-dashboard: the session reader '$KdReader' is not a file.")
    exit 2
}
$KdReader = (Resolve-Path -LiteralPath $KdReader).Path

$KdClaude = ''
if (-not [string]::IsNullOrWhiteSpace($Claude)) {
    if (-not (Test-Path -LiteralPath $Claude -PathType Leaf)) {
        [Console]::Error.WriteLine("keel-dashboard: -Claude '$Claude' is not a file.")
        exit 2
    }
    $KdClaude = (Resolve-Path -LiteralPath $Claude).Path
}
$KdRunner = Join-Path $PSScriptRoot 'keel-runner.ps1'
if (-not (Test-Path -LiteralPath $KdRunner -PathType Leaf)) {
    [Console]::Error.WriteLine("keel-dashboard: keel-runner.ps1 is missing beside this script.")
    exit 2
}

# The environment this server was given, for the sessions it starts: copied before the git settings
# below are added.
$KdGiven = @{}
foreach ($kdE in [Environment]::GetEnvironmentVariables().GetEnumerator()) { $KdGiven[[string]$kdE.Key] = [string]$kdE.Value }

$KdWeb = Join-Path (Split-Path -Parent $PSScriptRoot) 'web'
# The only files served, by request path. Nothing is served from a path built from a request.
$KdStatic = @{
    '/'           = @{ File = 'index.html'; Type = 'text/html; charset=utf-8';              Cache = 'no-store' }
    '/index.html' = @{ File = 'index.html'; Type = 'text/html; charset=utf-8';              Cache = 'no-store' }
    '/app.js'     = @{ File = 'app.js';     Type = 'application/javascript; charset=utf-8'; Cache = 'no-cache' }
    '/app.css'    = @{ File = 'app.css';    Type = 'text/css; charset=utf-8';               Cache = 'no-cache' }
}
$KdCsp = "default-src 'none'; script-src 'self'; style-src 'self'; connect-src 'self'; img-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'"
$KdBodyCap = 4096

# A state-tool child reading a shared project runs 'git status' and 'git diff HEAD', each of which
# may rewrite .git\index to refresh a stale stat. A reading must change no repository, so its children run with
# git's optional locks off, which stops the write 'git status' makes, and with diff.autoRefreshIndex
# false, which stops the one 'git diff' makes whatever the locks say. Both are set in this process's
# environment, which every child but a session inherits; the setting is added after any GIT_CONFIG_COUNT entries
# already there, never in place of them.
$env:GIT_OPTIONAL_LOCKS = '0'
$KdCfgN = 0
if (-not [int]::TryParse([string]$env:GIT_CONFIG_COUNT, [ref]$KdCfgN) -or $KdCfgN -lt 0) { $KdCfgN = 0 }
Set-Item -LiteralPath "Env:GIT_CONFIG_KEY_$KdCfgN" -Value 'diff.autoRefreshIndex'
Set-Item -LiteralPath "Env:GIT_CONFIG_VALUE_$KdCfgN" -Value 'false'
$env:GIT_CONFIG_COUNT = [string]($KdCfgN + 1)

# The kinds of entry only a reading of the remote prints. A local reading carries none of them, so
# these are kept from the last remote reading until the next one replaces them. A DECLARED coupling
# to the state tool's kind names: a renamed kind here drops its line at the next local reading, which
# the dashboard suite's remote rows catch.
$KdRemoteKinds = @('unpushed-reading', 'remote-not-pulled', 'remote-behind', 'remote-not-checked')
$KdRemoteTop = @('remote-not-pulled', 'remote-behind', 'remote-not-checked')

$kdRng = New-Object System.Security.Cryptography.RNGCryptoServiceProvider
$kdKeyBytes = New-Object byte[] 32
$kdRng.GetBytes($kdKeyBytes)
$KdKey = -join ($kdKeyBytes | ForEach-Object { $_.ToString('x2') })
$KdOrigin = "http://127.0.0.1:$Port"

$KdListener = New-Object System.Net.HttpListener
$KdListener.Prefixes.Add("http://127.0.0.1:$Port/")
$KdListener.IgnoreWriteExceptions = $true
try { $KdListener.Start() }
catch {
    [Console]::Error.WriteLine("keel-dashboard: could not listen on http://127.0.0.1:$Port/ ($($_.Exception.Message)). Is the port taken? Pass another with -Port.")
    exit 3
}

$KdUrl = "http://127.0.0.1:$Port/"
if ($NoBrowser) {
    [Console]::Out.WriteLine("keel-dashboard: open $KdUrl#k=$KdKey (process $PID; stop that process to stop the server)")
}
else {
    [Console]::Out.WriteLine("keel-dashboard: serving $KdUrl in the browser (process $PID; stop that process to stop the server)")
}
[Console]::Out.Flush()
if (-not $NoBrowser) {
    try { Start-Process -FilePath "$KdUrl#k=$KdKey" | Out-Null }
    catch { [Console]::Error.WriteLine("keel-dashboard: could not open a browser ($($_.Exception.Message)); restart with -NoBrowser to get the address.") }
}

# ---------------------------------------------------------------------------
# Reading through the state tool
# ---------------------------------------------------------------------------

# Single quotes, and the typographic quotes PowerShell also reads as single quotes, are doubled.
$KdQuoteChars = @([char]0x27, [char]0x2018, [char]0x2019, [char]0x201A, [char]0x201B)
function ConvertTo-KdQuoted {
    param([string]$KdText)
    $kdSb = New-Object System.Text.StringBuilder
    [void]$kdSb.Append("'")
    foreach ($kdCh in $KdText.ToCharArray()) {
        if ($KdQuoteChars -contains $kdCh) { [void]$kdSb.Append($kdCh) }
        [void]$kdSb.Append($kdCh)
    }
    [void]$kdSb.Append("'")
    return $kdSb.ToString()
}

# One child process running a script. $KdCall is the text after its path: the verb and the parameter
# names are written here, bare, and only values are quoted, because a quoted '-Path' is bound as a
# positional value and refused. The child sets its console output to UTF-8 first, since the state
# tool writes its report with Write-Output, which otherwise uses the console's code page.
function Start-KdRead {
    param([string]$KdScript, [string]$KdCall)
    $kdCmd = "[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding(`$false)`n" +
             "`$global:LASTEXITCODE = 0`n" +
             "& $(ConvertTo-KdQuoted $KdScript) $KdCall`n" +
             "exit `$LASTEXITCODE`n"
    $kdPsi = New-Object System.Diagnostics.ProcessStartInfo
    $kdPsi.FileName = Join-Path $PSHOME 'powershell.exe'
    $kdPsi.Arguments = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand ' + [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($kdCmd))
    $kdPsi.UseShellExecute = $false
    $kdPsi.RedirectStandardOutput = $true
    $kdPsi.RedirectStandardError = $true
    $kdPsi.CreateNoWindow = $true
    $kdPsi.StandardOutputEncoding = New-Object System.Text.UTF8Encoding($false)
    $kdPsi.StandardErrorEncoding = New-Object System.Text.UTF8Encoding($false)
    $kdProc = [System.Diagnostics.Process]::Start($kdPsi)
    return [pscustomobject]@{
        Proc    = $kdProc
        Out     = $kdProc.StandardOutput.ReadToEndAsync()
        Err     = $kdProc.StandardError.ReadToEndAsync()
        Started = [DateTime]::UtcNow
    }
}

# Finished: the exit code and both streams. Still running: $null. Over its limit: stopped, and an error.
function Get-KdReadResult {
    param($KdRun, [int]$KdLimit = 120, [string]$KdWhat = 'the state tool')
    if (-not $KdRun.Proc.HasExited) {
        if (([DateTime]::UtcNow - $KdRun.Started).TotalSeconds -lt $KdLimit) { return $null }
        try { $KdRun.Proc.Kill() } catch { }
        try { [void]$KdRun.Proc.WaitForExit(5000) } catch { }
        return [pscustomobject]@{ Code = -1; Out = ''; Err = "$KdWhat ran for over $KdLimit s and was stopped" }
    }
    $KdRun.Proc.WaitForExit()
    $kdCode = $KdRun.Proc.ExitCode
    $kdOut = $KdRun.Out.Result
    $kdErr = $KdRun.Err.Result
    $KdRun.Proc.Dispose()
    return [pscustomobject]@{ Code = $kdCode; Out = $kdOut; Err = $kdErr }
}

function Get-KdProp {
    param($KdObj, [string]$KdName, $KdDefault = $null)
    if ($null -eq $KdObj) { return $KdDefault }
    $kdP = $KdObj.PSObject.Properties[$KdName]
    if ($null -eq $kdP -or $null -eq $kdP.Value) { return $KdDefault }
    return $kdP.Value
}

# The first line a child wrote. PowerShell itself writes to a redirected error stream as XML: progress
# records, which are dropped, and an uncaught error's text, which is read out of it.
function Get-KdFirstLine {
    param([string]$KdText)
    if ([string]::IsNullOrWhiteSpace($KdText)) { return '' }
    $KdText = [regex]::Replace($KdText, '#< CLIXML\r?\n?', '')
    $KdText = [regex]::Replace($KdText, '<Objs [\s\S]*?</Objs>', {
            param($KdM)
            $kdErrs = -join @([regex]::Matches($KdM.Value, '<S S="Error">([^<]*)</S>') | ForEach-Object { $_.Groups[1].Value })
            [System.Net.WebUtility]::HtmlDecode(($kdErrs -replace '_x000D_', '' -replace '_x000A_', "`n"))
        })
    foreach ($kdL in ($KdText -split "`r?`n")) { if (-not [string]::IsNullOrWhiteSpace($kdL)) { return $kdL.Trim() } }
    return ''
}

# The change mark of a project: the largest write time of the path its report names and of
# everything under it. It reads write times alone, never a file's contents.
function Get-KdChangeMark {
    param([string]$KdPath)
    try {
        if ([System.IO.File]::Exists($KdPath)) { return [System.IO.File]::GetLastWriteTimeUtc($KdPath).Ticks }
        if (-not [System.IO.Directory]::Exists($KdPath)) { return [long]0 }
        $kdMax = [System.IO.Directory]::GetLastWriteTimeUtc($KdPath).Ticks
        foreach ($kdE in [System.IO.Directory]::EnumerateFileSystemEntries($KdPath, '*', [System.IO.SearchOption]::AllDirectories)) {
            $kdT = [System.IO.File]::GetLastWriteTimeUtc($kdE).Ticks
            if ($kdT -gt $kdMax) { $kdMax = $kdT }
        }
        return $kdMax
    }
    catch { return [long]-1 }
}

function New-KdProject {
    param([string]$KdName)
    return [pscustomobject]@{
        Name = $KdName; Root = ''; RootExists = $false; Shared = $false; Concluded = $false; Quarantine = $false
        Code = ''; Ref = $KdName
        Title = ''; Updated = ''; ChangePath = ''; MarkAtStart = [long]0; NextMarkCheck = [DateTime]::MinValue
        LocalEntries = @(); RemoteEntries = @(); Human = @()
        Model = $null; DocRoot = ''; Docs = $null
        LocalReadAt = $null; RemoteReadAt = $null; Error = $null
        Run = $null; RunRemote = $false; WantLocal = $false; WantRemote = $true
        LastRemoteStart = [DateTime]::MinValue
        SessText = ''; SessMark = ''; SessError = $null; SessHeads = @(); SessStamp = $null
        SessStart = [DateTime]::MinValue; SessNextCheck = [DateTime]::MinValue
        # The phase each session last moved, by the session's id, from the session records.
        SessLast = @{}
    }
}

$script:KdProjects = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
$script:KdOrder = @()
$script:KdListRun = $null
$script:KdListWanted = $true
$script:KdNextList = [DateTime]::MinValue
$script:KdListError = $null
# The list was read at least once, so an empty one means there is no project.
$script:KdListRead = $false
$KdMaxRuns = 2
# The one session reader running, and the project it reads.
$script:KdSessRun = $null
$script:KdSessFor = $null
$KdSessLimit = 600

# A project's code: the same at every start for one name and root, and it does not show the name.
function Get-KdCode {
    param([string]$KdName, [string]$KdRoot)
    $kdSha = [System.Security.Cryptography.SHA256]::Create()
    try { $kdHash = $kdSha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes("keel-dashboard address`n$KdName`n$KdRoot")) }
    finally { $kdSha.Dispose() }
    return 'q-' + (-join ($kdHash[0..7] | ForEach-Object { $_.ToString('x2') }))
}

# The project a request names, by its exact name or else by its code; $null when there is none.
function Find-KdProject {
    param([string]$KdGiven)
    if ([string]::IsNullOrEmpty($KdGiven)) { return $null }
    if ($script:KdProjects.ContainsKey($KdGiven)) { return $script:KdProjects[$KdGiven] }
    foreach ($kdP in @($script:KdProjects.Values)) { if ($kdP.Code -ne '' -and $kdP.Code -ceq $KdGiven) { return $kdP } }
    return $null
}

function Use-KdList {
    param($KdResult)
    $kdNow = [DateTime]::UtcNow
    $script:KdNextList = $kdNow.AddSeconds(60)
    $kdJ = $null
    if ($KdResult.Code -eq 0) { try { $kdJ = $KdResult.Out | ConvertFrom-Json } catch { $kdJ = $null } }
    if ($null -eq $kdJ -or $null -eq $kdJ.PSObject.Properties['projects']) {
        $script:KdListError = "list -Json failed (exit $($KdResult.Code)): $(Get-KdFirstLine ($KdResult.Err + "`n" + $KdResult.Out))"
        return
    }
    $script:KdListError = $null
    $kdNames = @()
    foreach ($kdItem in @($kdJ.projects)) {
        $kdName = [string](Get-KdProp $kdItem 'name' '')
        if ($kdName -eq '') { continue }
        $kdNames += $kdName
        if (-not $script:KdProjects.ContainsKey($kdName)) { $script:KdProjects[$kdName] = New-KdProject $kdName }
        $kdP = $script:KdProjects[$kdName]
        $kdP.Root = [string](Get-KdProp $kdItem 'root' '')
        $kdP.RootExists = [bool](Get-KdProp $kdItem 'rootExists' $false)
        $kdP.Shared = [bool](Get-KdProp $kdItem 'shared' $false)
        $kdP.Concluded = [bool](Get-KdProp $kdItem 'concluded' $false)
        # True, false, or null when the project's keel.json could not be read; only false is a name
        # that may stand in an address.
        $kdQuar = Get-KdProp $kdItem 'quarantine' $null
        $kdP.Quarantine = [bool]$kdQuar
        $kdP.Code = Get-KdCode $kdName $kdP.Root
        $kdP.Ref = $(if ($null -eq $kdQuar -or [bool]$kdQuar) { $kdP.Code } else { $kdName })
        if (-not $kdP.RootExists) {
            $kdP.LocalEntries = @(); $kdP.RemoteEntries = @(); $kdP.Human = @(); $kdP.ChangePath = ''
            $kdP.Model = $null; $kdP.DocRoot = ''; $kdP.Docs = $null
            $kdP.SessText = ''; $kdP.SessMark = ''; $kdP.SessError = $null; $kdP.SessStart = [DateTime]::MinValue
        }
    }
    foreach ($kdOld in @($script:KdProjects.Keys)) {
        if ($kdNames -notcontains $kdOld -and $null -eq $script:KdProjects[$kdOld].Run) { [void]$script:KdProjects.Remove($kdOld) }
    }
    $script:KdOrder = $kdNames
    $script:KdListRead = $true
}

function ConvertTo-KdEntry {
    param($KdA, [datetime]$KdAt)
    $kdKind = [string](Get-KdProp $KdA 'kind' '')
    return [pscustomobject]@{
        kind   = $kdKind
        lines  = @(@(Get-KdProp $KdA 'lines' @()) | ForEach-Object { [string]$_ })
        ids    = @(@(Get-KdProp $KdA 'ids' @()) | ForEach-Object { [string]$_ })
        remote = ($KdRemoteKinds -contains $kdKind)
        readAt = $KdAt.ToString('o')
    }
}

function Use-KdReport {
    param($KdP, $KdResult, [bool]$KdWasRemote)
    $kdNow = [DateTime]::UtcNow
    $kdJ = $null
    if ($KdResult.Code -eq 0) { try { $kdJ = $KdResult.Out | ConvertFrom-Json } catch { $kdJ = $null } }
    if ($null -eq $kdJ -or $null -eq $kdJ.PSObject.Properties['actionable']) {
        $KdP.Error = "the state tool exited $($KdResult.Code): $(Get-KdFirstLine ($KdResult.Err + "`n" + $KdResult.Out))"
        return
    }
    $kdState = Get-KdProp $kdJ 'state' $null
    $KdP.Title = [string](Get-KdProp $kdState 'title' '')
    $KdP.Updated = [string](Get-KdProp $kdState 'updated' '')
    $KdP.ChangePath = [string](Get-KdProp $kdJ 'changePath' '')
    $kdEntries = @(@($kdJ.actionable) | Where-Object { $null -ne $_ } | ForEach-Object { ConvertTo-KdEntry $_ $kdNow })
    $KdP.LocalEntries = @($kdEntries | Where-Object { -not $_.remote })
    if ($KdWasRemote) {
        $KdP.RemoteEntries = @($kdEntries | Where-Object { $_.remote })
        $KdP.RemoteReadAt = $kdNow
    }
    $KdP.LocalReadAt = $kdNow
    $kdNodes = @(Get-KdProp $kdState 'nodes' @())
    $kdPhases = @(Get-KdProp $kdState 'phases' @())
    $kdHuman = @()
    foreach ($kdU in @(Get-KdProp $kdJ 'unfinished' @())) {
        if ([string](Get-KdProp $kdU 'stage' '') -ne 'awaiting-human') { continue }
        $kdId = [string](Get-KdProp $kdU 'id' '')
        $kdWs = [string](Get-KdProp $kdU 'ws' '')
        $kdNode = @($kdNodes | Where-Object { $null -ne $_ -and [string](Get-KdProp $_ 'id' '') -eq $kdWs })
        $kdPh = @($kdPhases | Where-Object { $null -ne $_ -and [string](Get-KdProp $_ 'id' '') -eq $kdId })
        $kdHuman += [pscustomobject]@{
            id      = $kdId
            ws      = $kdWs
            wsTitle = $(if ($kdNode.Count -gt 0) { [string](Get-KdProp $kdNode[0] 'title' '') } else { '' })
            scope   = $(if ($kdPh.Count -gt 0) { [string](Get-KdProp $kdPh[0] 'scope' '') } else { '' })
        }
    }
    $KdP.Human = $kdHuman
    Set-KdModel $KdP $kdJ $kdState
    $KdP.Error = $null
}

# The eight gates, in the order a phase passes them.
$KdGateNames = @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')

# The ids of a list of needs: each one a string, or an object holding 'id'.
function Get-KdIdList {
    param($KdList)
    $kdOut = @()
    foreach ($kdX in @($KdList)) {
        if ($null -eq $kdX) { continue }
        if ($kdX -is [string]) { if ($kdX -ne '') { $kdOut += $kdX }; continue }
        $kdI = [string](Get-KdProp $kdX 'id' '')
        if ($kdI -ne '') { $kdOut += $kdI }
    }
    return $kdOut
}

# One project's plan as the page draws it, from its last report alone. The paths the document route
# needs (the root, each phase's folder and stored promptPath) are kept beside it and never sent.
function Set-KdModel {
    param($KdP, $KdJ, $KdState)
    $kdGoals = @(foreach ($kdG in @(Get-KdProp $KdState 'goals' @())) {
        if ($null -eq $kdG) { continue }
        [ordered]@{ id = [string](Get-KdProp $kdG 'id' ''); text = [string](Get-KdProp $kdG 'text' ''); status = [string](Get-KdProp $kdG 'status' '') }
    })
    $kdNodes = @(foreach ($kdN in @(Get-KdProp $KdState 'nodes' @())) {
        if ($null -eq $kdN) { continue }
        [ordered]@{
            id = [string](Get-KdProp $kdN 'id' ''); role = [string](Get-KdProp $kdN 'role' ''); kind = [string](Get-KdProp $kdN 'kind' '')
            parent = [string](Get-KdProp $kdN 'parent' ''); title = [string](Get-KdProp $kdN 'title' ''); status = [string](Get-KdProp $kdN 'status' '')
            groups = [string](Get-KdProp $kdN 'groups' ''); order = (Get-KdProp $kdN 'order' $null)
            goals = @(@(Get-KdProp $kdN 'goals' @()) | Where-Object { $null -ne $_ } | ForEach-Object { [string]$_ })
            needs = @(Get-KdIdList (Get-KdProp $kdN 'needs' @()))
        }
    })
    $kdDocs = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
    $kdFolders = Get-KdProp $KdJ 'folders' $null
    $kdPhases = @(foreach ($kdPh in @(Get-KdProp $KdState 'phases' @())) {
        if ($null -eq $kdPh) { continue }
        $kdId = [string](Get-KdProp $kdPh 'id' '')
        $kdGates = Get-KdProp $kdPh 'gates' $null
        $kdV = [ordered]@{}
        $kdVAt = [ordered]@{}
        foreach ($kdGn in $KdGateNames) {
            $kdE = Get-KdProp $kdGates $kdGn $null
            $kdV[$kdGn] = $(if ($null -ne $kdE) { [string](Get-KdProp $kdE 'verdict' '') } else { '' })
            $kdVAt[$kdGn] = $(if ($null -ne $kdE) { [string](Get-KdProp $kdE 'at' '') } else { '' })
        }
        $kdPrompt = [string](Get-KdProp $kdPh 'promptPath' '')
        $kdDocs[$kdId] = [pscustomobject]@{ Folder = [string](Get-KdProp $kdFolders $kdId ''); Prompt = $kdPrompt }
        [ordered]@{
            id = $kdId; ws = [string](Get-KdProp $kdPh 'ws' ''); scope = [string](Get-KdProp $kdPh 'scope' '')
            actor = [string](Get-KdProp $kdPh 'actor' ''); kind = [string](Get-KdProp $kdPh 'kind' '')
            runOrder = (Get-KdProp $kdPh 'runOrder' $null); order = (Get-KdProp $kdPh 'order' $null)
            stage = [string](Get-KdProp $kdPh 'stage' ''); owner = [string](Get-KdProp $kdPh 'owner' '')
            continues = [string](Get-KdProp $kdPh 'continues' ''); handedOverTo = [string](Get-KdProp $kdPh 'handedOverTo' '')
            waitingOn = [string](Get-KdProp $kdPh 'waitingOn' ''); reviewOn = [string](Get-KdProp $kdPh 'reviewOn' ''); due = [string](Get-KdProp $kdPh 'due' '')
            needs = @(Get-KdIdList (Get-KdProp $kdPh 'needs' @())); hasPrompt = ($kdPrompt -ne ''); verdicts = $kdV
            verdictAt = $kdVAt
        }
    })
    $kdUnfinished = @(foreach ($kdU in @(Get-KdProp $KdJ 'unfinished' @())) {
        if ($null -eq $kdU) { continue }
        [ordered]@{
            id = [string](Get-KdProp $kdU 'id' ''); next = [bool](Get-KdProp $kdU 'next' $false)
            reasons = @(foreach ($kdR in @(Get-KdProp $kdU 'reasons' @())) {
                if ($null -eq $kdR) { continue }
                [ordered]@{ kind = [string](Get-KdProp $kdR 'kind' ''); ids = @(@(Get-KdProp $kdR 'ids' @()) | Where-Object { $null -ne $_ } | ForEach-Object { [string]$_ }) }
            })
        }
    })
    $kdNext = Get-KdProp $KdJ 'next' $null
    $kdMe = Get-KdProp $KdJ 'me' $null
    $KdP.Model = [ordered]@{
        me = $(if ($null -ne $kdMe) { [ordered]@{ id = [string](Get-KdProp $kdMe 'id' ''); name = [string](Get-KdProp $kdMe 'name' '') } } else { $null })
        people = @(foreach ($kdPe in @(Get-KdProp $KdJ 'people' @())) { if ($null -ne $kdPe) { [ordered]@{ id = [string](Get-KdProp $kdPe 'id' ''); name = [string](Get-KdProp $kdPe 'name' '') } } })
        next = $(if ($null -ne $kdNext) { [ordered]@{ kind = [string](Get-KdProp $kdNext 'kind' ''); id = [string](Get-KdProp $kdNext 'id' '') } } else { $null })
        others = @(foreach ($kdO in @(Get-KdProp $KdJ 'others' @())) {
            if ($null -eq $kdO) { continue }
            [ordered]@{ person = [string](Get-KdProp $kdO 'person' ''); name = [string](Get-KdProp $kdO 'name' ''); text = [string](Get-KdProp $kdO 'text' '')
                        ids = @(@(Get-KdProp $kdO 'ids' @()) | Where-Object { $null -ne $_ } | ForEach-Object { [string]$_ }) }
        })
        unowned = @(foreach ($kdW in @(Get-KdProp $KdJ 'unowned' @())) {
            if ($null -eq $kdW) { continue }
            [ordered]@{ kind = [string](Get-KdProp $kdW 'kind' ''); id = [string](Get-KdProp $kdW 'id' ''); text = [string](Get-KdProp $kdW 'text' '') }
        })
        goals = $kdGoals; nodes = $kdNodes; phases = $kdPhases; unfinished = $kdUnfinished
    }
    $KdP.DocRoot = [string](Get-KdProp $KdJ 'root' '')
    $KdP.Docs = $kdDocs
}

# ---------------------------------------------------------------------------
# Reading the sessions
# ---------------------------------------------------------------------------
Add-Type -AssemblyName System.Web.Extensions
$KdSer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$KdSer.MaxJsonLength = [int]::MaxValue

# The name Claude Code gives the transcript folder of a working directory, as the reader makes it.
function Get-KdHead {
    param([string]$KdFolder)
    $kdH = [System.IO.Path]::GetFullPath($KdFolder).TrimEnd('\', '/') -replace '[^A-Za-z0-9]', '-'
    if ($kdH.Length -gt 200) { $kdH = $kdH.Substring(0, 200) }
    return $kdH
}

# Each transcript file, a subagent's too, in the folders whose names begin with one of the heads: its
# path, and its size and write time. Names, sizes and times alone; no file is opened. $null when a
# folder could not be listed.
function Get-KdStamp {
    param([string[]]$KdHeads)
    $kdMap = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([System.StringComparer]::OrdinalIgnoreCase)
    try {
        $kdBase = New-Object System.IO.DirectoryInfo (Join-Path $env:USERPROFILE '.claude\projects')
        if (-not $kdBase.Exists) { return $kdMap }
        foreach ($kdDir in $kdBase.GetDirectories()) {
            $kdIn = $false
            foreach ($kdH in $KdHeads) { if ($kdDir.Name.StartsWith($kdH, [System.StringComparison]::OrdinalIgnoreCase)) { $kdIn = $true; break } }
            if (-not $kdIn) { continue }
            foreach ($kdF in $kdDir.EnumerateFiles('*.jsonl', [System.IO.SearchOption]::AllDirectories)) { $kdMap[$kdF.FullName] = "$($kdF.Length)|$($kdF.LastWriteTimeUtc.Ticks)" }
        }
        return $kdMap
    }
    catch { return $null }
}

# Did a transcript move since the last reading began? A listing that failed says no.
function Test-KdMoved {
    param($KdP)
    $kdNew = Get-KdStamp $KdP.SessHeads
    if ($null -eq $kdNew) { return $false }
    if ($null -eq $KdP.SessStamp -or $kdNew.Count -ne $KdP.SessStamp.Count) { return $true }
    foreach ($kdK in $kdNew.Keys) { if (-not $KdP.SessStamp.ContainsKey($kdK) -or $KdP.SessStamp[$kdK] -ne $kdNew[$kdK]) { return $true } }
    return $false
}

# The reader finished. A failure keeps the records of the reading before it; the page is told the exit
# code alone, since the reader's own message can hold a path, and that goes to this server's error stream.
function Use-KdSessions {
    param($KdP, $KdResult)
    $kdDoc = $null
    if ($KdResult.Code -eq 0) { try { $kdDoc = $KdSer.DeserializeObject($KdResult.Out) } catch { $kdDoc = $null } }
    if ($kdDoc -isnot [System.Collections.IDictionary] -or -not $kdDoc.ContainsKey('records')) {
        $KdP.SessError = $(if ($KdResult.Code -eq -1) { $KdResult.Err } elseif ($KdResult.Code -eq 0) { 'the session reader printed no records' } else { "the session reader exited $($KdResult.Code)" })
        [Console]::Error.WriteLine("keel-dashboard: $($KdP.SessError): $(Get-KdFirstLine $KdResult.Err)")
        return
    }
    # A head the reader named first: its files as they stood when the reading began, so that one
    # written since is read again.
    $kdHeads = @(@($kdDoc['heads']) | Where-Object { $_ } | ForEach-Object { [string]$_ })
    $kdAdded = @($kdHeads | Where-Object { $KdP.SessHeads -notcontains $_ })
    if ($kdAdded.Count -gt 0 -and $null -ne $KdP.SessStamp) {
        $kdMore = Get-KdStamp $kdAdded
        if ($null -ne $kdMore) {
            foreach ($kdK in $kdMore.Keys) {
                if ($KdP.SessStamp.ContainsKey($kdK)) { continue }
                $KdP.SessStamp[$kdK] = $(if ([long]($kdMore[$kdK].Split('|')[1]) -lt $KdP.SessStart.Ticks) { $kdMore[$kdK] } else { 'written since' })
            }
        }
    }
    if ($kdHeads.Count -gt 0) { $KdP.SessHeads = $kdHeads }
    [void]$kdDoc.Remove('heads')
    [void]$kdDoc.Remove('read')
    $kdLast = @{}
    foreach ($kdR in @($kdDoc['records'])) {
        if ($kdR -isnot [System.Collections.IDictionary]) { continue }
        foreach ($kdC in @($kdR['commands'])) { if ($kdC -is [System.Collections.IDictionary] -and [string]$kdC['id'] -ne '') { $kdLast[[string]$kdR['session']] = [string]$kdC['id'] } }
    }
    $KdP.SessLast = $kdLast
    $kdText = $KdSer.Serialize($kdDoc)
    $kdSha = [System.Security.Cryptography.SHA256]::Create()
    try { $kdHash = $kdSha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($kdText)) } finally { $kdSha.Dispose() }
    $KdP.SessText = $kdText
    $KdP.SessMark = -join ($kdHash[0..7] | ForEach-Object { $_.ToString('x2') })
    $KdP.SessError = $null
}

# Takes the running reader's answer, or starts it for the project that has waited longest.
function Update-KdSessions {
    if ($null -ne $script:KdSessRun) {
        $kdRes = Get-KdReadResult $script:KdSessRun $KdSessLimit 'the session reader'
        if ($null -eq $kdRes) { return }
        $kdP = $script:KdSessFor
        $script:KdSessRun = $null
        $script:KdSessFor = $null
        if ($kdP.RootExists) { Use-KdSessions $kdP $kdRes }
        return
    }
    foreach ($kdP in @($script:KdProjects.Values | Sort-Object SessStart)) {
        if (-not $kdP.RootExists -or $null -eq $kdP.Model) { continue }
        $kdIds = @($kdP.Model.phases | ForEach-Object { $_.id } | Where-Object { $_ -cmatch '^W[0-9]+\.[0-9]+[a-z]*$' })
        if ($kdIds.Count -eq 0) { continue }
        $kdNow = [DateTime]::UtcNow
        if ($kdP.SessStart -ne [DateTime]::MinValue) {
            if (($kdNow - $kdP.SessStart).TotalSeconds -lt 60 -or $kdNow -lt $kdP.SessNextCheck) { continue }
            $kdP.SessNextCheck = $kdNow.AddSeconds(3)
            if (-not (Test-KdMoved $kdP)) { continue }
        }
        if ($kdP.SessHeads.Count -eq 0) { $kdP.SessHeads = @(Get-KdHead $kdP.Root) }
        $kdP.SessStart = $kdNow
        $kdP.SessStamp = Get-KdStamp $kdP.SessHeads
        $script:KdSessFor = $kdP
        $script:KdSessRun = Start-KdRead $KdReader ('-Project ' + (ConvertTo-KdQuoted $kdP.Name) + ' -Root ' + (ConvertTo-KdQuoted $kdP.Root) + ' -Phases ' + (ConvertTo-KdQuoted ($kdIds -join ',')))
        return
    }
}

function Update-KdTick {
    $kdNow = [DateTime]::UtcNow

    if ($null -ne $script:KdListRun) {
        $kdRes = Get-KdReadResult $script:KdListRun
        if ($null -ne $kdRes) { $script:KdListRun = $null; Use-KdList $kdRes }
    }
    elseif ($script:KdListWanted -or $kdNow -ge $script:KdNextList) {
        $script:KdListWanted = $false
        $script:KdListRun = Start-KdRead $KdTool 'list -Json'
    }

    $kdRunning = 0
    foreach ($kdP in @($script:KdProjects.Values)) {
        if ($null -eq $kdP.Run) { continue }
        $kdRes = Get-KdReadResult $kdP.Run
        if ($null -eq $kdRes) { $kdRunning++; continue }
        $kdWasRemote = $kdP.RunRemote
        $kdHadPath = ($kdP.ChangePath -ne '')
        $kdP.Run = $null
        Use-KdReport $kdP $kdRes $kdWasRemote
        # The first report names the change path, so no mark was taken when it began; take it now,
        # or the next check would see a change that never happened and read the project again.
        if (-not $kdHadPath -and $kdP.ChangePath -ne '') { $kdP.MarkAtStart = Get-KdChangeMark $kdP.ChangePath }
    }

    foreach ($kdName in @($script:KdOrder)) {
        if (-not $script:KdProjects.ContainsKey($kdName)) { continue }
        $kdP = $script:KdProjects[$kdName]
        if (-not $kdP.RootExists -or $null -ne $kdP.Run) { continue }
        if ($kdP.ChangePath -ne '' -and $kdNow -ge $kdP.NextMarkCheck) {
            $kdP.NextMarkCheck = $kdNow.AddSeconds(2)
            if ((Get-KdChangeMark $kdP.ChangePath) -ne $kdP.MarkAtStart) { $kdP.WantLocal = $true }
        }
        if (($kdNow - $kdP.LastRemoteStart).TotalSeconds -ge 60) { $kdP.WantRemote = $true }
    }

    foreach ($kdName in @($script:KdOrder)) {
        if ($kdRunning -ge $KdMaxRuns) { break }
        if (-not $script:KdProjects.ContainsKey($kdName)) { continue }
        $kdP = $script:KdProjects[$kdName]
        if (-not $kdP.RootExists -or $null -ne $kdP.Run) { continue }
        if (-not ($kdP.WantRemote -or $kdP.WantLocal)) { continue }
        $kdRemote = $kdP.WantRemote
        # A remote reading is a whole report, so it answers a pending change too.
        $kdP.WantRemote = $false
        $kdP.WantLocal = $false
        if ($kdP.ChangePath -ne '') { $kdP.MarkAtStart = Get-KdChangeMark $kdP.ChangePath }
        $kdCall = 'status -Path ' + (ConvertTo-KdQuoted $kdP.Root) + ' -Report'
        if ($kdRemote) { $kdCall += ' -Remote'; $kdP.LastRemoteStart = [DateTime]::UtcNow }
        $kdP.RunRemote = $kdRemote
        $kdP.Run = Start-KdRead $KdTool $kdCall
        $kdRunning++
    }

    Update-KdSessions
}

. $KdRunner

# ---------------------------------------------------------------------------
# Answering requests
# ---------------------------------------------------------------------------

function Get-KdIso { param($KdAt) if ($null -eq $KdAt) { return $null }; return ([datetime]$KdAt).ToString('o') }

# A project's entries as the page shows them: the remote lines status prints first, then the local
# entries, then the other remote lines.
function Get-KdEntries {
    param($KdP)
    $kdTop = @($KdP.RemoteEntries | Where-Object { $KdRemoteTop -contains $_.kind })
    $kdBottom = @($KdP.RemoteEntries | Where-Object { $KdRemoteTop -notcontains $_.kind })
    return @(@($kdTop) + @($KdP.LocalEntries) + @($kdBottom))
}

function Get-KdProjectJson {
    param($KdP)
    $kdEntries = @(Get-KdEntries $KdP)
    Set-KrStarts $KdP
    $kdDoc = [ordered]@{
        name         = $KdP.Name
        ref          = $KdP.Ref
        title        = $KdP.Title
        rootExists   = $KdP.RootExists
        shared       = $KdP.Shared
        concluded    = $KdP.Concluded
        quarantine   = $KdP.Quarantine
        updated      = $KdP.Updated
        read         = ($null -ne $KdP.Model)
        box          = (Get-KrBox $KdP)
        entries      = $kdEntries
        localReadAt  = (Get-KdIso $KdP.LocalReadAt)
        remoteReadAt = (Get-KdIso $KdP.RemoteReadAt)
        error        = $KdP.Error
        model        = $KdP.Model
        sessions     = [ordered]@{ mark = $KdP.SessMark; error = $KdP.SessError }
        at           = [DateTime]::UtcNow.ToString('o')
    }
    return [string](ConvertTo-Json -InputObject $kdDoc -Depth 12 -Compress)
}

# GET /api/doc: one document of one phase, named by a phase id and a document name, never a path.
function Send-KdDoc {
    param($KdCtx)
    $kdQ = $KdCtx.Request.QueryString
    $kdName = [string]$kdQ['project']
    $kdPhase = [string]$kdQ['phase']
    $kdDocName = [string]$kdQ['doc']
    if ($kdDocName -cne 'plan' -and $kdDocName -cne 'prompt') { Send-KdText $KdCtx 400 'doc must be plan or prompt'; return }
    if ($kdPhase -cnotmatch '^[A-Za-z0-9]+(\.[A-Za-z0-9]+)*$') { Send-KdText $KdCtx 400 'phase must be a phase id'; return }
    $kdP = Find-KdProject $kdName
    if ($null -eq $kdP) { Send-KdText $KdCtx 404 'no such project'; return }
    if ($null -eq $kdP.Docs -or -not $kdP.Docs.ContainsKey($kdPhase)) { Send-KdText $KdCtx 404 'no such phase in the last report'; return }
    $kdD = $kdP.Docs[$kdPhase]
    $kdFile = ''
    if ($kdDocName -ceq 'plan') {
        if ($kdD.Folder -ne '') { $kdFile = Join-Path $kdD.Folder 'plan.md' }
    }
    elseif ($kdD.Prompt -ne '') {
        if ($kdP.DocRoot -eq '') { Send-KdText $KdCtx 404 'the project root is not known'; return }
        try {
            $kdRootFull = [System.IO.Path]::GetFullPath($kdP.DocRoot).TrimEnd('\', '/') + '\'
            $kdFull = if ([System.IO.Path]::IsPathRooted($kdD.Prompt)) { [System.IO.Path]::GetFullPath($kdD.Prompt) } else { [System.IO.Path]::GetFullPath((Join-Path $kdP.DocRoot $kdD.Prompt)) }
        }
        catch { Send-KdText $KdCtx 404 'the stored prompt path cannot be read'; return }
        if (-not $kdFull.StartsWith($kdRootFull, [System.StringComparison]::OrdinalIgnoreCase)) { Send-KdText $KdCtx 404 'the stored prompt path is outside the project'; return }
        $kdFile = $kdFull
    }
    $kdOut = [ordered]@{ project = $kdName; phase = $kdPhase; doc = $kdDocName; exists = $false; truncated = $false; text = '' }
    if ($kdFile -ne '' -and [System.IO.File]::Exists($kdFile)) {
        $kdBytes = [System.IO.File]::ReadAllBytes($kdFile)
        $kdLen = $kdBytes.Length
        if ($kdLen -gt 1048576) { $kdLen = 1048576; $kdOut.truncated = $true }
        $kdOut.exists = $true
        $kdOut.text = (New-Object System.Text.UTF8Encoding($false)).GetString($kdBytes, 0, $kdLen)
    }
    Send-KdJson $KdCtx 200 ([string](ConvertTo-Json -InputObject $kdOut -Depth 3 -Compress))
}

function Get-KdOverviewJson {
    $kdItems = @()
    $kdSet = $(if ($KrHostError -ne '') { [pscustomobject]@{ Error = $KrHostError; Doc = $null } } else { Read-KrSettings })
    $kdArchived = @(Get-KrArchived $kdSet.Doc)
    foreach ($kdName in @(Get-KrOrder $kdSet.Doc)) {
        if ($script:KdOrder -cnotcontains $kdName -or -not $script:KdProjects.ContainsKey($kdName)) { continue }
        $kdP = $script:KdProjects[$kdName]
        $kdEntries = @(Get-KdEntries $kdP)
        $kdItems += [ordered]@{
            name         = $kdP.Name
            ref          = $kdP.Ref
            title        = $kdP.Title
            archived     = ($kdArchived -ccontains $kdP.Name)
            rootExists   = $kdP.RootExists
            shared       = $kdP.Shared
            concluded    = $kdP.Concluded
            quarantine   = $kdP.Quarantine
            updated      = $kdP.Updated
            count        = $kdEntries.Count
            entries      = $kdEntries
            human        = @(foreach ($kdH in @($kdP.Human)) {
                if ($null -eq $kdH) { continue }
                [ordered]@{ id = $kdH.id; ws = $kdH.ws; wsTitle = $kdH.wsTitle; scope = $kdH.scope; start = (Get-KrStart $kdP $kdH.id) }
            })
            localReadAt  = (Get-KdIso $kdP.LocalReadAt)
            remoteReadAt = (Get-KdIso $kdP.RemoteReadAt)
            reading      = ($null -ne $kdP.Run)
            error        = $kdP.Error
        }
    }
    $kdDoc = [ordered]@{ projects = $kdItems; listed = $script:KdListRead; listError = $script:KdListError; pageSessions = @(Get-KrOverview); stoppedSessions = @($script:KrStopped); settingsError = $kdSet.Error; at = [DateTime]::UtcNow.ToString('o') }
    return [string](ConvertTo-Json -InputObject $kdDoc -Depth 10 -Compress)
}

function Send-KdResponse {
    param($KdCtx, [int]$KdCode, [string]$KdType, [byte[]]$KdBody, [string]$KdCache = 'no-store', [switch]$KdHtml)
    $kdRes = $KdCtx.Response
    $kdRes.StatusCode = $KdCode
    $kdRes.Headers['X-Content-Type-Options'] = 'nosniff'
    $kdRes.Headers['Referrer-Policy'] = 'no-referrer'
    $kdRes.Headers['Cache-Control'] = $KdCache
    if ($KdHtml) { $kdRes.Headers['Content-Security-Policy'] = $KdCsp }
    if ($KdCode -eq 405) { $kdRes.Headers['Allow'] = 'GET, HEAD, POST' }
    $kdRes.ContentType = $KdType
    if ($null -eq $KdBody) { $KdBody = New-Object byte[] 0 }
    $kdRes.ContentLength64 = $KdBody.Length
    if ($KdCtx.Request.HttpMethod -ne 'HEAD' -and $KdBody.Length -gt 0) { $kdRes.OutputStream.Write($KdBody, 0, $KdBody.Length) }
    $kdRes.Close()
}

function Send-KdText {
    param($KdCtx, [int]$KdCode, [string]$KdText)
    Send-KdResponse $KdCtx $KdCode 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes($KdText + "`n"))
}

function Send-KdJson {
    param($KdCtx, [int]$KdCode, [string]$KdJson)
    Send-KdResponse $KdCtx $KdCode 'application/json; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes($KdJson))
}

# Compared in fixed time, so the answer's timing says nothing about how much of a guess was right.
function Test-KdKey {
    param([string]$KdGiven)
    if ($null -eq $KdGiven -or $KdGiven.Length -ne $KdKey.Length) { return $false }
    $kdDiff = 0
    for ($kdI = 0; $kdI -lt $KdKey.Length; $kdI++) { $kdDiff = $kdDiff -bor ([int]$KdGiven[$kdI] -bxor [int]$KdKey[$kdI]) }
    return ($kdDiff -eq 0)
}

# The body, or $null when it is over the cap: at most one byte past the cap is ever read.
function Read-KdBody {
    param($KdReq, [int]$KdCap)
    if ($KdReq.ContentLength64 -gt $KdCap) { return $null }
    $kdBuf = New-Object byte[] ($(if ($KdReq.ContentLength64 -ge 0) { $KdReq.ContentLength64 } else { $KdCap }) + 1)
    $kdTotal = 0
    $kdStream = $KdReq.InputStream
    while ($kdTotal -lt $kdBuf.Length) {
        $kdN = $kdStream.Read($kdBuf, $kdTotal, $kdBuf.Length - $kdTotal)
        if ($kdN -le 0) { break }
        $kdTotal += $kdN
    }
    if ($kdTotal -gt $KdCap) { return $null }
    return [System.Text.Encoding]::UTF8.GetString($kdBuf, 0, $kdTotal)
}

# The guard of every POST route, after the key: the method, the Origin, the type and the cap. The
# body's text, or $null once a refusal was sent.
function Read-KdPost {
    param($KdCtx, [int]$KdCap)
    $kdReq = $KdCtx.Request
    if ($kdReq.HttpMethod -ne 'POST') { Send-KdText $KdCtx 405 'method not allowed'; return $null }
    if ([string]$kdReq.Headers['Origin'] -cne $KdOrigin) { Send-KdText $KdCtx 403 'forbidden: wrong origin'; return $null }
    if ((([string]$kdReq.ContentType -split ';')[0]).Trim() -ne 'application/json') { Send-KdText $KdCtx 403 'forbidden: the body must be application/json'; return $null }
    $kdBody = Read-KdBody $kdReq $KdCap
    if ($null -eq $kdBody) { Send-KdText $KdCtx 413 "the body is over $KdCap bytes"; return $null }
    return $kdBody
}

function Invoke-KdRequest {
    param($KdCtx)
    $kdReq = $KdCtx.Request
    $kdMethod = $kdReq.HttpMethod
    $kdPath = $kdReq.Url.AbsolutePath

    if ($kdMethod -ne 'GET' -and $kdMethod -ne 'HEAD' -and $kdMethod -ne 'POST') { Send-KdText $KdCtx 405 'method not allowed'; return }
    if ($kdMethod -eq 'POST' -and $kdPath -ne '/api/refresh' -and -not $KrRoutes.ContainsKey($kdPath)) { Send-KdText $KdCtx 405 'method not allowed'; return }

    if ($kdPath.StartsWith('/api/')) {
        if (-not (Test-KdKey ([string]$kdReq.Headers['X-Keel-Key']))) { Send-KdText $KdCtx 403 'forbidden: the key is missing or wrong'; return }
        if ($kdPath -eq '/api/refresh') {
            $kdBody = Read-KdPost $KdCtx $KdBodyCap
            if ($null -eq $kdBody) { return }
            $kdObj = $null
            try { $kdObj = $kdBody | ConvertFrom-Json } catch { $kdObj = $null }
            if ($null -eq $kdObj -or $kdObj -isnot [System.Management.Automation.PSCustomObject]) { Send-KdText $KdCtx 400 'the body must be a JSON object'; return }
            $kdQueued = 0
            foreach ($kdP in @($script:KdProjects.Values)) {
                if ($kdP.RootExists) { $kdP.WantRemote = $true; $kdQueued++ }
            }
            $script:KdListWanted = $true
            Send-KdJson $KdCtx 200 ('{"queued":' + $kdQueued + '}')
            return
        }
        if ($KrRoutes.ContainsKey($kdPath)) {
            $kdBody = Read-KdPost $KdCtx $KrRoutes[$kdPath]
            if ($null -ne $kdBody) { Invoke-KrRoute $KdCtx $kdPath.ToLowerInvariant() $kdBody }
            return
        }
        if ($kdPath -eq '/api/overview') { Send-KdJson $KdCtx 200 (Get-KdOverviewJson); return }
        if ($kdPath -eq '/api/project') {
            $kdP = Find-KdProject ([string]$kdReq.QueryString['name'])
            if ($null -eq $kdP) { Send-KdText $KdCtx 404 'no such project'; return }
            Send-KdJson $KdCtx 200 (Get-KdProjectJson $kdP)
            return
        }
        if ($kdPath -eq '/api/sessions') {
            $kdP = Find-KdProject ([string]$kdReq.QueryString['name'])
            if ($null -eq $kdP) { Send-KdText $KdCtx 404 'no such project'; return }
            if ($kdP.SessText -eq '') { Send-KdText $KdCtx 404 'the sessions have not been read yet'; return }
            Send-KdJson $KdCtx 200 $kdP.SessText
            return
        }
        if ($kdPath -eq '/api/doc') { Send-KdDoc $KdCtx; return }
        Send-KdText $KdCtx 404 'not found'
        return
    }

    if ($KdStatic.ContainsKey($kdPath)) {
        $kdS = $KdStatic[$kdPath]
        $kdFile = Join-Path $KdWeb $kdS.File
        if (-not (Test-Path -LiteralPath $kdFile -PathType Leaf)) { Send-KdText $KdCtx 404 'not found'; return }
        $kdBytes = [System.IO.File]::ReadAllBytes($kdFile)
        Send-KdResponse $KdCtx 200 $kdS.Type $kdBytes $kdS.Cache -KdHtml:($kdS.File -eq 'index.html')
        return
    }
    Send-KdText $KdCtx 404 'not found'
}

# ---------------------------------------------------------------------------
# The loop: one thread. It waits up to 200 ms for a request, answers it from memory, then ticks. While
# a session's output is left to read it does not wait.
# ---------------------------------------------------------------------------
$kdCtxTask = $KdListener.GetContextAsync()
while ($KdListener.IsListening) {
    try {
        if ($kdCtxTask.Wait($(if ($script:KrBusy) { 0 } else { 200 }))) {
            $kdCtx = $kdCtxTask.Result
            $kdCtxTask = $KdListener.GetContextAsync()
            try { Invoke-KdRequest $kdCtx }
            catch {
                [Console]::Error.WriteLine("keel-dashboard: a request failed: $($_.Exception.Message)")
                try { $kdCtx.Response.Abort() } catch { }
            }
        }
        Update-KrSessions
        Update-KrStopped
        Update-KdTick
    }
    catch {
        [Console]::Error.WriteLine("keel-dashboard: $($_.Exception.Message)")
        Start-Sleep -Milliseconds 200
    }
}
