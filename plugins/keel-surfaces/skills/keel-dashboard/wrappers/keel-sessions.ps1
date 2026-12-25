<#
    keel-sessions.ps1 - one small record per Claude Code session of a keel project.

    WHAT IT DOES. Claude Code keeps a transcript of each session and deletes it after a while. This
    script reads the transcripts that belong to one project and keeps, for each session, one JSON
    record under %USERPROFILE%\.keel\dashboard\sessions\<project>\, outside every project. The
    record outlives the transcript. It then prints all the project's records as one JSON document.

      powershell.exe -NoProfile -ExecutionPolicy Bypass -File keel-sessions.ps1 `
          -Project <name> -Root <project folder> -Phases <id,id,...> [-Prices <file>] [-TimeZone <id>]

    -Phases is every phase id the project has, closed workstreams' included, as ONE comma-separated
    string (powershell.exe -File does not bind a list). Cost is split by those ids, so a short list
    gives a wrong split; a record counts the commands that named an id not listed ('unlisted').
    -Prices is another rate file than the prices.json beside the wrappers folder. -TimeZone is the
    zone whose midnight divides days; the machine's own by default.

    Exit 0 = printed. Exit 2 = a bad argument or an unusable rate file, nothing written.

    A RECORD HOLDS: session, start, end, days (local dates holding a message), entrypoint, commands
    (verb, id, gate, at), models, subagentModels, modes, efforts, context (last, peak,
    compactions), total and its split - main, subagents, one entry per phase and the project's own
    share - each with responses, tokens by kind, cost in dollars at list price and the responses
    that have no rate, by model; ratesRead (the date of the rates), unlisted, unreadableLines and
    filesGone. tokens.cacheWrite is all cache writes; cacheWrite1h is the part kept one hour.

    The stored file also holds, and the printed document leaves out: 'counted', a short hash of the
    ids of each response counted, and 'source', the name, size and time of each file it was made from.

    THE PRINTED DOCUMENT also holds: rates (the rate file's source and date), heads (the names, as
    Claude Code writes them, that the project's transcript folders begin with: its own and each linked
    worktree's), read (how many sessions this run read) and problems.

    THE RULES.
      - A session belongs to the project when the first working directory in its transcript is the
        project's folder, one below it, or a linked worktree of it. A transcript folder's name only
        picks candidates.
      - A response is counted once, by message id and request id, however many lines or transcripts
        hold it. A forked session's transcript starts with a copy of the earlier session, same ids
        and times, with nothing marking the copy; a copied response stays with the session already
        recorded as having it, else with the one whose transcript file was created first. That is
        what 'counted' is for: it still holds after the first transcript is deleted.
      - A forked session's times, days and modes are those of the lines after its copy. The copy ends
        at the last copied response or copied prompt, whichever is later. A prompt is copied when an
        earlier-made transcript that has one of the copied responses, or begins with the same prompt,
        holds its id. A fork left with no response of its own gets no record.
      - A record's start is never moved back by a later reading, whatever has been deleted since.
      - A response goes to the phase of the first accepted stage-moving command its session's main
        thread ran at or after it, and to the project's own share when there is none.
      - A command counts when the state tool's own line in its result says it was accepted, the
        command holds the verb, and it is not aimed at another folder with -Path.
      - No text of a session is kept: each value copied from a transcript passes Get-KsWord.
      - Claude Code's own '<synthetic>' notes, which use no tokens, are not responses.
      - A session is read again, whole, only when its files, the rates, the phase list or these rules
        ('format') changed. A record whose transcript is gone is never changed and never deleted; one
        these rules would no longer make is left on the disk and not printed.

    NOT COVERED, each a known limit:
      - Claude Code pays for some requests no transcript records a response for (a compaction's
        summary among them), so the cost here is a little under its own figure.
      - A command run from inside a script file, or whose printed line was cut or sent to a file.
      - A command that changed folder first and so drove another project without -Path.
      - A session in a linked worktree outside the project that was removed before it was recorded.
      - Where a copy ends on a prompt with no response after it, and the transcript it was copied from
        was deleted before the fork was first recorded: the fork's start is then that prompt's.
      - A subagent's file that has gone while its session's transcript is still here: its cost
        leaves the figure when the session is next read, and 'filesGone' says how many there were.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [string]$Project = '',
    [string]$Root = '',
    [string]$Phases = '',
    [string]$Prices = '',
    [string]$TimeZone = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

# Every script-level local is Ks-prefixed: names ignore case, and a local named like a parameter IS it.
# It goes up when a rule changes what a record says, so that stored records are made again.
$KsFormat = 2
$KsUtf8 = New-Object System.Text.UTF8Encoding($false)
$KsOrdinal = [System.StringComparison]::Ordinal
$KsNoCase = [System.StringComparison]::OrdinalIgnoreCase

function Stop-KsRun {
    param([string]$KsMessage)
    [Console]::Error.WriteLine("keel-sessions: $KsMessage")
    exit 2
}

Add-Type -AssemblyName System.Web.Extensions
$KsJson = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$KsJson.MaxJsonLength = [int]::MaxValue
$KsJson.RecursionLimit = 500
$KsSha = [System.Security.Cryptography.SHA256]::Create()

function Get-KsHash {
    param([string]$KsText, [int]$KsLength)
    $kshBytes = $KsSha.ComputeHash($KsUtf8.GetBytes($KsText))
    return [BitConverter]::ToString($kshBytes).Replace('-', '').ToLowerInvariant().Substring(0, $KsLength)
}

# The one door for a value copied from a transcript: a short run of plain characters, or 'other'.
$KsWordPattern = New-Object System.Text.RegularExpressions.Regex('^[A-Za-z0-9._<>\[\]:@-]{1,64}$')
function Get-KsWord {
    param($KsValue)
    if ($KsValue -is [string] -and $KsWordPattern.IsMatch($KsValue)) { return $KsValue }
    return 'other'
}

# ---------------------------------------------------------------------------
# Arguments
# ---------------------------------------------------------------------------
if ($Project -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { Stop-KsRun '-Project must be a plain name: letters, digits, dot, dash and underscore.' }
if ([string]::IsNullOrWhiteSpace($Root) -or -not [System.IO.Path]::IsPathRooted($Root)) { Stop-KsRun '-Root must be the full path of the project folder.' }
$KsRootFull = [System.IO.Path]::GetFullPath($Root).TrimEnd('\', '/')

$KsKnown = @{}
foreach ($KsId in $Phases.Split(',')) {
    $KsId = $KsId.Trim().ToUpperInvariant()
    if ($KsId -match '^W[0-9]+\.[0-9]+[A-Z]*$') {
        $KsShown = $KsId.Substring(0, 1) + $KsId.Substring(1).ToLowerInvariant()
        $KsKnown[$KsShown] = $true
        $KsKnown[$KsShown.Split('.')[0]] = $true
    }
    elseif ($KsId -match '^W[0-9]+$') { $KsKnown[$KsId] = $true }
    elseif ($KsId -ne '') { Stop-KsRun "-Phases holds '$KsId', which is not a phase id such as W4.2." }
}
if ($KsKnown.Count -eq 0) { Stop-KsRun '-Phases must hold the project''s phase ids, separated by commas.' }

if ($TimeZone -eq '') { $KsZone = [TimeZoneInfo]::Local }
else {
    try { $KsZone = [TimeZoneInfo]::FindSystemTimeZoneById($TimeZone) }
    catch { Stop-KsRun "-TimeZone '$TimeZone' is not a time zone this machine knows." }
}

# ---------------------------------------------------------------------------
# Rates
# ---------------------------------------------------------------------------
$KsPricePath = $Prices
if ($KsPricePath -eq '') { $KsPricePath = Join-Path (Split-Path -Parent $PSScriptRoot) 'prices.json' }
$KsPriceText = ''
$KsRates = @{}
$KsRatesRead = ''
$KsRatesSource = ''
$KsSearchPrice = [decimal]0
try {
    $KsPriceText = [System.IO.File]::ReadAllText($KsPricePath)
    $KsPriceDoc = $KsJson.DeserializeObject($KsPriceText)
    $KsRatesRead = [string]$KsPriceDoc['read']
    $KsRatesSource = [string]$KsPriceDoc['source']
    if ($KsRatesRead -notmatch '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') { throw 'it has no date read' }
    $KsSearchPrice = [decimal]$KsPriceDoc['webSearchPerThousand'] / 1000
    foreach ($KsRow in @($KsPriceDoc['rates'])) {
        $KsRate = @{ Speed = [string]$KsRow['speed']; Over = [long]0; UpTo = [long]::MaxValue }
        if ($KsRow.ContainsKey('promptOver')) { $KsRate.Over = [long]$KsRow['promptOver'] }
        if ($KsRow.ContainsKey('promptUpTo')) { $KsRate.UpTo = [long]$KsRow['promptUpTo'] }
        foreach ($KsKind in 'input', 'cacheWrite5m', 'cacheWrite1h', 'cacheRead', 'output') {
            if ($null -eq $KsRow[$KsKind]) { throw "a rate has no '$KsKind'" }
            $KsRate[$KsKind] = [decimal]$KsRow[$KsKind] / 1000000
        }
        $KsModel = [string]$KsRow['model']
        if (-not $KsRates.ContainsKey($KsModel)) { $KsRates[$KsModel] = @() }
        $KsRates[$KsModel] += $KsRate
    }
    if ($KsRates.Count -eq 0) { throw 'it holds no rate' }
}
catch { Stop-KsRun "the rate file '$KsPricePath' cannot be used: $($_.Exception.Message)" }

# What a record depends on beside its transcript files.
$KsInputs = Get-KsHash (@($KsFormat, $KsPriceText, $KsZone.Id, ((@($KsKnown.Keys) | Sort-Object) -join ',')) -join "`n") 16

# The rate of one response, or $null when the file has none for its model, speed, size or place.
function Get-KsRate {
    param([string]$KsModelName, $KsUsage, [long]$KsPrompt, [long]$KsWriteAll, [long]$KsWrite5, [long]$KsWrite60)
    $ksrRows = $KsRates[($KsModelName -replace '-[0-9]{8}$', '')]
    if ($null -eq $ksrRows) { return $null }
    if ($KsWrite5 + $KsWrite60 -ne $KsWriteAll) { return $null }
    $ksrGeo = [string]$KsUsage['inference_geo']
    if ($ksrGeo -ne '' -and $ksrGeo -ne 'global' -and $ksrGeo -ne 'not_available') { return $null }
    $ksrTier = [string]$KsUsage['service_tier']
    if ($ksrTier -ne '' -and $ksrTier -ne 'standard') { return $null }
    $ksrSpeed = [string]$KsUsage['speed']
    if ($ksrSpeed -eq '') { $ksrSpeed = 'standard' }
    foreach ($ksrRow in $ksrRows) {
        if ($ksrRow.Speed -eq $ksrSpeed -and $KsPrompt -gt $ksrRow.Over -and $KsPrompt -le $ksrRow.UpTo) { return $ksrRow }
        if ($ksrRow.Speed -eq $ksrSpeed -and $KsPrompt -eq 0 -and $ksrRow.Over -eq 0) { return $ksrRow }
    }
    return $null
}

# ---------------------------------------------------------------------------
# Whose sessions: the project's places
# ---------------------------------------------------------------------------
# The linked worktrees of the project, from git: none when the folder is no repository, or is a
# linked worktree itself. A project below its repository's top is at the same place in each.
function Get-KsWorktree {
    $kswOut = @()
    if (-not (Test-Path -LiteralPath $KsRootFull -PathType Container)) { return $kswOut }
    if ($null -eq (Get-Command git -CommandType Application -ErrorAction SilentlyContinue)) { return $kswOut }
    $kswPrior = $ErrorActionPreference
    $kswEncoding = [Console]::OutputEncoding
    try {
        $ErrorActionPreference = 'Continue'
        [Console]::OutputEncoding = $KsUtf8
        $kswPrefix = & git -C $KsRootFull rev-parse --show-prefix 2>$null
        if ($LASTEXITCODE -ne 0) { return $kswOut }
        $kswTop = & git -C $KsRootFull rev-parse --show-toplevel 2>$null
        if ($LASTEXITCODE -ne 0) { return $kswOut }
        $kswLines = @(& git -C $KsRootFull worktree list --porcelain 2>$null)
        if ($LASTEXITCODE -ne 0) { return $kswOut }
    }
    finally {
        [Console]::OutputEncoding = $kswEncoding
        $ErrorActionPreference = $kswPrior
    }
    $kswTrees = @($kswLines | Where-Object { "$_".StartsWith('worktree ', $KsOrdinal) } | ForEach-Object { "$_".Substring(9) })
    if ($kswTrees.Count -lt 2) { return $kswOut }
    if (-not [string]::Equals([System.IO.Path]::GetFullPath($kswTrees[0]), [System.IO.Path]::GetFullPath("$kswTop"), $KsNoCase)) { return $kswOut }
    for ($kswI = 1; $kswI -lt $kswTrees.Count; $kswI++) {
        $kswOut += [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($kswTrees[$kswI], "$kswPrefix")).TrimEnd('\', '/')
    }
    return $kswOut
}

$KsPlaces = @($KsRootFull) + @(Get-KsWorktree)

# Is a folder one of the project's places, or below one? Compared as full paths with a closing
# separator, so a sibling whose name starts with the project's is outside.
function Test-KsInside {
    param([string]$KsFolder)
    try { $kstFull = [System.IO.Path]::GetFullPath($KsFolder).TrimEnd('\', '/') + '\' }
    catch { return $false }
    foreach ($kstPlace in $KsPlaces) {
        if ($kstFull.StartsWith($kstPlace + '\', $KsNoCase)) { return $true }
    }
    return $false
}

# ---------------------------------------------------------------------------
# The state tool's commands
# ---------------------------------------------------------------------------
# Verb -> the line keel-state.ps1 prints when it accepted it. A DECLARED coupling to that script's
# wording, taken so that a command which was refused, or never ran, does not count. Group 1 is the
# id, group 2 a gate. The first seven move a stage and carry cost; the rest change the plan.
$KsIdText = '(W[0-9]+(?:\.[0-9]+[a-z]*)?)'
$KsMoving = @('record-verdict', 'set-stage', 'new-iteration', 'set-waiting', 'clear-waiting', 'hand-over', 'lift-cap')
$KsAccepted = [ordered]@{
    'record-verdict' = "$KsIdText gate '([a-z]+)' = [A-Z/]+"
    'set-stage'      = "$KsIdText -> [a-z-]+[ \t\r]*$"
    'new-iteration'  = "$KsIdText iteration [0-9]+ of "
    'set-waiting'    = "$KsIdText is waiting on '"
    'clear-waiting'  = "$KsIdText is no longer waiting;"
    'hand-over'      = "$KsIdText handed over to "
    'lift-cap'       = "$KsIdText cap lifted by "
    'add-phase'      = "Added phase $KsIdText \("
    'revise-phase'   = "(?:Revised|Correction appended to) $KsIdText\."
    'abandon'        = "$KsIdText abandoned: "
    'add-workstream' = "Added (?:planning )?workstream $KsIdText\b"
    'close'          = "$KsIdText closed\. "
}
$KsLinePatterns = [ordered]@{}
foreach ($KsVerb in $KsAccepted.Keys) {
    $KsLinePatterns[$KsVerb] = New-Object System.Text.RegularExpressions.Regex(('^KEEL: ' + $KsAccepted[$KsVerb]), 'Multiline')
}
$KsVerbPattern = New-Object System.Text.RegularExpressions.Regex(('(?<![\w-])(?:' + (@($KsAccepted.Keys) -join '|') + ')(?![\w-])'), 'IgnoreCase')

# A command line cut into words and statements, by shell. Not a full parser: enough to tell which
# words are arguments of which call, with quotes, line continuations and comments respected.
$KsBashWords = New-Object System.Text.RegularExpressions.Regex('(?<cont>\\\r?\n)|(?<sep>\r?\n|;|&&?|\|\|?)|(?<note>#[^\n]*)|(?<word>(?>''[^'']*''|"(?>\\[\s\S]|[^"\\])*"|\\[\s\S]|[^\s;&|''"\\])+)')
$KsPwshWords = New-Object System.Text.RegularExpressions.Regex('(?<cont>`\r?\n)|(?<sep>\r?\n|;|&&?|\|\|?)|(?<note>#[^\n]*)|(?<word>(?>''[^'']*''|"(?>`[\s\S]|[^"`])*"|`[\s\S]|[^\s;&|''"`])+)')
$KsBashBody = New-Object System.Text.RegularExpressions.Regex('<<-?[ \t]*([''"]?)([A-Za-z_]\w*)\1([^\n]*)\n(?:[\s\S]*?\n)?[ \t]*\2[ \t]*(?=\r?\n|$)')
$KsPwshBody = New-Object System.Text.RegularExpressions.Regex('@([''"])[ \t]*\r?\n(?:[\s\S]*?\r?\n)?\1@')

# The state-tool calls a command holds, in order: verb, id, gate and path, each $null when it is a
# variable. A call named inside a quoted word (a nested shell) is found too.
function Get-KsCall {
    param([string]$KsCommand, [bool]$KsIsBash, [int]$KsDepth)
    $kscCalls = @()
    if ($KsIsBash) { $kscText = $KsBashBody.Replace($KsCommand, ' $3'); $kscWords = $KsBashWords }
    else { $kscText = $KsPwshBody.Replace($KsCommand, " '' "); $kscWords = $KsPwshWords }
    $kscLine = @()
    $kscNested = @()
    $kscMatches = @($kscWords.Matches($kscText)) + @($null)
    foreach ($kscM in $kscMatches) {
        if ($null -ne $kscM -and $kscM.Groups['word'].Success) {
            $kscRaw = $kscM.Value
            $kscOpen = $kscRaw -replace "'[^']*'", ''
            $kscPlain = ($kscRaw -replace '["'']', '')
            $kscLine += , @($kscPlain, $kscOpen.Contains('$'))
            if ($KsDepth -lt 2 -and $kscRaw.IndexOfAny([char[]]@('"', "'")) -ge 0 -and $kscPlain.Contains(' ') -and $KsVerbPattern.IsMatch($kscPlain)) {
                $kscNested += $kscRaw.Trim('"', "'")
            }
            continue
        }
        if ($null -ne $kscM -and -not $kscM.Groups['sep'].Success) { continue }
        # A statement ended: find its verb, then the arguments after it.
        for ($kscI = 0; $kscI -lt $kscLine.Count; $kscI++) {
            $kscVerb = $kscLine[$kscI][0].ToLowerInvariant()
            if (-not $KsAccepted.Contains($kscVerb)) { continue }
            $kscCall = @{ Verb = $kscVerb; Id = $null; HasId = $false; Gate = $null; Path = $null; HasPath = $false }
            for ($kscJ = $kscI + 1; $kscJ -lt $kscLine.Count; $kscJ++) {
                $kscName = $kscLine[$kscJ][0]
                $kscValue = $null
                $kscVar = $false
                if ($kscName -match '^-([A-Za-z]+):(.+)$') { $kscName = '-' + $Matches[1]; $kscValue = $Matches[2]; $kscVar = $kscLine[$kscJ][1] }
                elseif ($kscJ + 1 -lt $kscLine.Count) { $kscValue = $kscLine[$kscJ + 1][0]; $kscVar = $kscLine[$kscJ + 1][1] }
                if ($null -eq $kscValue) { continue }
                # The state tool takes a name cut short, so -Pat and -Phas are read too.
                if ($kscName -match '^-Pa(th?)?$') { $kscCall.HasPath = $true; if (-not $kscVar) { $kscCall.Path = $kscValue.TrimEnd(')', '}') } }
                elseif ($kscName -match '^-Ga(te?)?$') { if (-not $kscVar) { $kscCall.Gate = $kscValue.TrimEnd(')', '}').ToLowerInvariant() } }
                elseif ($kscName -match '^-Ph(a|as|ase)?$' -or $kscName -eq '-Ws' -or ($kscName -eq '-Id' -and $kscVerb -eq 'add-workstream')) {
                    $kscCall.HasId = $true
                    if (-not $kscVar) { $kscCall.Id = $kscValue.TrimEnd(')', '}') }
                }
            }
            if ($kscCall.HasId) { $kscCalls += $kscCall }
            break
        }
        $kscLine = @()
    }
    foreach ($kscInner in $kscNested) { $kscCalls += @(Get-KsCall $kscInner $KsIsBash ($KsDepth + 1)) }
    return $kscCalls
}

# Is a call aimed at this project? Without -Path, yes. With one, only when it can be resolved to one
# of the project's places or below; a variable cannot, so it is not counted.
function Test-KsAimedHere {
    param($KsCall, [string]$KsFolderAt)
    if (-not $KsCall.HasPath) { return $true }
    if ($null -eq $KsCall.Path) { return $false }
    $ksaPath = $KsCall.Path
    if ($ksaPath -match '^/([A-Za-z])(/.*)?$') { $ksaPath = $Matches[1] + ':/' + "$($Matches[2])".TrimStart('/') }
    try { return (Test-KsInside ([System.IO.Path]::Combine($KsFolderAt, $ksaPath))) }
    catch { return $false }
}

# The accepted commands of one tool call: the state tool's lines in its result, each tied to a call
# in the command that names the same verb, id and gate. A call aimed elsewhere takes its line first,
# so that no other call can be given it.
function Get-KsAcceptedCommand {
    param([string]$KsCommand, [bool]$KsIsBash, [string]$KsFolderAt, [string]$KsResult)
    $ksgLines = @()
    foreach ($ksgVerb in $KsLinePatterns.Keys) {
        foreach ($ksgM in $KsLinePatterns[$ksgVerb].Matches($KsResult)) {
            $ksgGate = $null
            if ($ksgVerb -eq 'record-verdict') { $ksgGate = $ksgM.Groups[2].Value }
            $ksgLines += @{ Verb = $ksgVerb; Id = $ksgM.Groups[1].Value; Gate = $ksgGate; At = $ksgM.Index; Used = $false; Mine = $false }
        }
    }
    if ($ksgLines.Count -eq 0) { return @() }
    $ksgCalls = @(Get-KsCall $KsCommand $KsIsBash 0)
    foreach ($ksgCall in $ksgCalls) {
        $ksgCall['Here'] = Test-KsAimedHere $ksgCall $KsFolderAt
        $ksgCall['Exact'] = ($null -ne $ksgCall.Id) -and ($ksgCall.Verb -ne 'record-verdict' -or $null -ne $ksgCall.Gate)
    }
    foreach ($ksgPass in @(@($true, $false), @($true, $true), @($false, $false), @($false, $true))) {
        foreach ($ksgCall in $ksgCalls) {
            if ($ksgCall.Exact -ne $ksgPass[0] -or $ksgCall.Here -ne $ksgPass[1]) { continue }
            foreach ($ksgLine in ($ksgLines | Sort-Object { $_.At })) {
                if ($ksgLine.Used -or $ksgLine.Verb -ne $ksgCall.Verb) { continue }
                if ($null -ne $ksgCall.Id -and $ksgCall.Id -ne $ksgLine.Id) { continue }
                if ($null -ne $ksgCall.Gate -and $null -ne $ksgLine.Gate -and $ksgCall.Gate -ne $ksgLine.Gate) { continue }
                $ksgLine.Used = $true
                $ksgLine.Mine = $ksgCall.Here
                if ($ksgCall.Exact) { break }
            }
        }
    }
    return @($ksgLines | Where-Object { $_.Mine } | Sort-Object { $_.At })
}

# ---------------------------------------------------------------------------
# Reading one session
# ---------------------------------------------------------------------------
# A transcript time as yyyy-MM-ddTHH:mm:ss.fffZ, so that times compare as text; '' when it is none.
function Get-KsTime {
    param($KsStamp)
    if ($KsStamp -isnot [string]) { return '' }
    if ($KsStamp.Length -eq 24 -and $KsStamp[23] -eq 'Z' -and $KsStamp[19] -eq '.' -and $KsStamp[10] -eq 'T') { return $KsStamp }
    $kstmOut = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse($KsStamp, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeUniversal, [ref]$kstmOut)) {
        return $kstmOut.UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ss.fff', [Globalization.CultureInfo]::InvariantCulture) + 'Z'
    }
    return ''
}

$KsDayCache = @{}
function Get-KsDay {
    param([string]$KsTimeText)
    $ksdMinute = $KsTimeText.Substring(0, 16)
    if (-not $KsDayCache.ContainsKey($ksdMinute)) {
        $ksdUtc = [DateTime]::SpecifyKind([DateTime]::ParseExact($ksdMinute, 'yyyy-MM-ddTHH:mm', [Globalization.CultureInfo]::InvariantCulture), 'Utc')
        $KsDayCache[$ksdMinute] = [TimeZoneInfo]::ConvertTimeFromUtc($ksdUtc, $KsZone).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    }
    return $KsDayCache[$ksdMinute]
}

function Open-KsReader {
    param([string]$KsFile)
    $ksoStream = New-Object System.IO.FileStream($KsFile, 'Open', 'Read', 'ReadWrite, Delete')
    return (New-Object System.IO.StreamReader($ksoStream, $KsUtf8))
}

# The ids of every line of a transcript.
function Get-KsLineId {
    param([string]$KsFile)
    $kslOut = New-Object 'System.Collections.Generic.HashSet[string]'
    $kslReader = Open-KsReader $KsFile
    try {
        while ($null -ne ($kslLine = $kslReader.ReadLine())) {
            if (-not $kslLine.Contains('"uuid"')) { continue }
            try { $kslRow = $KsJson.DeserializeObject($kslLine) } catch { continue }
            if ($kslRow -is [System.Collections.IDictionary] -and $kslRow['uuid'] -is [string]) { [void]$kslOut.Add($kslRow['uuid']) }
        }
    }
    finally { $kslReader.Dispose() }
    return , $kslOut
}

# The id of a transcript's first prompt in the main thread, '' when it has none. A fork's copy keeps it.
$KsFirstPrompts = @{}
function Get-KsFirstPrompt {
    param([string]$KsFile)
    if ($KsFirstPrompts.ContainsKey($KsFile)) { return $KsFirstPrompts[$KsFile] }
    $ksnFound = ''
    $ksnReader = Open-KsReader $KsFile
    try {
        while ($ksnFound -eq '' -and $null -ne ($ksnLine = $ksnReader.ReadLine())) {
            if (-not $ksnLine.Contains('"user"')) { continue }
            try { $ksnRow = $KsJson.DeserializeObject($ksnLine) } catch { continue }
            if ($ksnRow -isnot [System.Collections.IDictionary] -or $ksnRow['type'] -ne 'user' -or $ksnRow['isSidechain'] -eq $true) { continue }
            if ($ksnRow['uuid'] -is [string] -and (Get-KsTime $ksnRow['timestamp']) -ne '') { $ksnFound = $ksnRow['uuid'] }
        }
    }
    finally { $ksnReader.Dispose() }
    $KsFirstPrompts[$KsFile] = $ksnFound
    return $ksnFound
}

# The first working directory a transcript names, '' when it names none.
function Get-KsFirstFolder {
    param([string]$KsFile)
    $ksfReader = Open-KsReader $KsFile
    try {
        while ($null -ne ($ksfLine = $ksfReader.ReadLine())) {
            if (-not $ksfLine.Contains('"cwd"')) { continue }
            try { $ksfRow = $KsJson.DeserializeObject($ksfLine) } catch { continue }
            if ($ksfRow -is [System.Collections.IDictionary] -and $ksfRow['cwd'] -is [string] -and $ksfRow['cwd'] -ne '') { return $ksfRow['cwd'] }
        }
    }
    finally { $ksfReader.Dispose() }
    return ''
}

function Read-KsFile {
    param([string]$KsFile, [bool]$KsIsMain, $KsInto)
    $ksiReader = Open-KsReader $KsFile
    $ksiPending = @{}
    try {
        while ($null -ne ($ksiLine = $ksiReader.ReadLine())) {
            if ($ksiLine.Length -eq 0) { continue }
            if (-not ($ksiLine.Contains('"assistant"') -or $ksiLine.Contains('"user"') -or $ksiLine.Contains('compact_boundary'))) {
                # Not a line this script uses; still counted when it is not a whole JSON object.
                if (-not ($ksiLine[0] -eq '{' -and $ksiLine[$ksiLine.Length - 1] -eq '}')) { $KsInto.Bad++ }
                continue
            }
            try { $ksiRow = $KsJson.DeserializeObject($ksiLine) } catch { $KsInto.Bad++; continue }
            if ($ksiRow -isnot [System.Collections.IDictionary]) { $KsInto.Bad++; continue }
            $ksiType = $ksiRow['type']
            if ($ksiType -ne 'assistant' -and $ksiType -ne 'user' -and $ksiType -ne 'system') { continue }
            $ksiTime = Get-KsTime $ksiRow['timestamp']
            if ($ksiTime -eq '') { continue }
            $ksiMain = $KsIsMain -and ($ksiRow['isSidechain'] -ne $true)
            if ($ksiType -eq 'system') {
                if ($ksiMain -and $ksiRow['subtype'] -eq 'compact_boundary') { $KsInto.Compactions.Add($ksiTime) }
                continue
            }
            $KsInto.Times.Add($ksiTime)
            if ($ksiMain -and $ksiType -eq 'user' -and $ksiRow['uuid'] -is [string]) { $KsInto.Prompts.Add(@($ksiTime, $ksiRow['uuid'])) }
            if ($ksiMain -and $null -ne $ksiRow['entrypoint']) {
                $ksiEntry = Get-KsWord $ksiRow['entrypoint']
                if ($KsInto.Entries.Count -eq 0 -or $KsInto.Entries[$KsInto.Entries.Count - 1][1] -cne $ksiEntry) { $KsInto.Entries.Add(@($ksiTime, $ksiEntry)) }
            }
            $ksiMessage = $ksiRow['message']
            if ($ksiMessage -isnot [System.Collections.IDictionary]) { continue }

            if ($ksiType -eq 'user') {
                if ($ksiMain -and $null -ne $ksiRow['permissionMode']) { $KsInto.Modes.Add(@($ksiTime, (Get-KsWord $ksiRow['permissionMode']))) }
                if ($ksiPending.Count -eq 0 -or $ksiMessage['content'] -isnot [array]) { continue }
                foreach ($ksiBlock in $ksiMessage['content']) {
                    if ($ksiBlock -isnot [System.Collections.IDictionary] -or $ksiBlock['type'] -ne 'tool_result') { continue }
                    $ksiCall = $ksiPending["$($ksiBlock['tool_use_id'])"]
                    if ($null -eq $ksiCall) { continue }
                    $ksiPending.Remove("$($ksiBlock['tool_use_id'])")
                    $ksiText = $ksiBlock['content']
                    if ($ksiText -is [array]) {
                        $ksiText = (@($ksiText | Where-Object { $_ -is [System.Collections.IDictionary] -and $_['text'] -is [string] } | ForEach-Object { $_['text'] }) -join "`n")
                    }
                    if ($ksiText -isnot [string] -or -not $ksiText.Contains('KEEL: ')) { continue }
                    foreach ($ksiDone in @(Get-KsAcceptedCommand $ksiCall.Command $ksiCall.Bash $ksiCall.Folder $ksiText)) {
                        $KsInto.Commands.Add(@{ Verb = $ksiDone.Verb; Id = $ksiDone.Id; Gate = $ksiDone.Gate; At = $ksiCall.At; Key = $ksiCall.Key })
                    }
                }
                continue
            }

            # An assistant record: one response is written as several, each with the whole usage.
            $ksiKey = "$($ksiMessage['id'])|$($ksiRow['requestId'])"
            if ($ksiKey -eq '|') { $ksiKey = "$($ksiRow['uuid'])" }
            $ksiHash = Get-KsKeyHash $ksiKey
            if (-not $KsInto.Responses.Contains($ksiHash)) {
                $KsInto.Responses[$ksiHash] = @{ At = $ksiTime; Last = $ksiTime; Main = $ksiMain; Model = (Get-KsWord $ksiMessage['model']); Effort = $ksiRow['effort']; Usage = $ksiMessage['usage'] }
            }
            elseif ([string]::CompareOrdinal($ksiTime, $KsInto.Responses[$ksiHash].Last) -gt 0) { $KsInto.Responses[$ksiHash].Last = $ksiTime }
            if (-not $ksiMain -or $ksiMessage['content'] -isnot [array]) { continue }
            foreach ($ksiBlock in $ksiMessage['content']) {
                if ($ksiBlock -isnot [System.Collections.IDictionary] -or $ksiBlock['type'] -ne 'tool_use') { continue }
                if ($ksiBlock['name'] -ne 'Bash' -and $ksiBlock['name'] -ne 'PowerShell') { continue }
                if ($ksiBlock['input'] -isnot [System.Collections.IDictionary]) { continue }
                $ksiCommand = $ksiBlock['input']['command']
                if ($ksiCommand -isnot [string] -or -not $KsVerbPattern.IsMatch($ksiCommand)) { continue }
                $ksiPending["$($ksiBlock['id'])"] = @{ Command = $ksiCommand; Bash = ($ksiBlock['name'] -eq 'Bash'); Folder = "$($ksiRow['cwd'])"; At = $ksiTime; Key = $ksiHash }
            }
        }
    }
    finally { $ksiReader.Dispose() }
}

$KsKeyCache = New-Object 'System.Collections.Generic.Dictionary[string,string]'
function Get-KsKeyHash {
    param([string]$KsKey)
    if (-not $KsKeyCache.ContainsKey($KsKey)) { $KsKeyCache[$KsKey] = Get-KsHash $KsKey 12 }
    return $KsKeyCache[$KsKey]
}

# ---------------------------------------------------------------------------
# One record
# ---------------------------------------------------------------------------
function New-KsBucket {
    return @{ Responses = 0; Input = [long]0; Read = [long]0; Write = [long]0; Write60 = [long]0; Output = [long]0; Cost = [decimal]0; Unpriced = @{} }
}

function ConvertTo-KsBucket {
    param($KsBucket)
    return [ordered]@{
        responses = $KsBucket.Responses
        tokens    = [ordered]@{ input = $KsBucket.Input; cacheRead = $KsBucket.Read; cacheWrite = $KsBucket.Write; cacheWrite1h = $KsBucket.Write60; output = $KsBucket.Output }
        cost      = $KsBucket.Cost
        unpriced  = @(@($KsBucket.Unpriced.Keys) | Sort-Object | ForEach-Object { [ordered]@{ model = $_; responses = $KsBucket.Unpriced[$_] } })
    }
}

# Claude Code's own note, written as a response of a model it calls '<synthetic>' that used no tokens.
function Test-KsNote {
    param($KsResponse)
    if ($KsResponse.Model -ne '<synthetic>') { return $false }
    $kseUse = $KsResponse.Usage
    if ($kseUse -isnot [System.Collections.IDictionary]) { return $true }
    return ([long]$kseUse['input_tokens'] + [long]$kseUse['cache_read_input_tokens'] + [long]$kseUse['cache_creation_input_tokens'] + [long]$kseUse['output_tokens'] -eq 0)
}

function ConvertTo-KsRecord {
    param([string]$KsSession, $KsRead, $KsOwner, $KsFiles, $KsGone)

    # A copy at the head of a forked session's transcript is another session's work: this one starts
    # after the last copied line. That is the last copied response, or a later prompt whose id is in
    # the transcript it was copied from; and never before the start already recorded, which is all
    # that is left to go by once that transcript is gone.
    $kscCopied = ''
    $kscFrom = @{}
    $kscOwn = $false
    $kscOwnAt = ''
    foreach ($kscHash in $KsRead.Responses.Keys) {
        $kscResp = $KsRead.Responses[$kscHash]
        if ($KsOwner[$kscHash] -eq $KsSession) {
            if (Test-KsNote $kscResp) { continue }
            $kscOwn = $true
            if ($kscResp.Main -and ($kscOwnAt -eq '' -or [string]::CompareOrdinal($kscResp.At, $kscOwnAt) -lt 0)) { $kscOwnAt = $kscResp.At }
            continue
        }
        if (-not $kscResp.Main) { continue }
        $kscFrom[$KsOwner[$kscHash]] = $true
        if ([string]::CompareOrdinal($kscResp.Last, $kscCopied) -gt 0) { $kscCopied = $kscResp.Last }
    }
    # An earlier-made transcript with the same first prompt can be the source too: one that held only
    # prompts, or a fork left on a prompt, owns no copied response.
    if ($KsRead.Prompts.Count -gt 0 -and $KsWhere.ContainsKey($KsSession)) {
        $kscMine = $KsWhere[$KsSession]
        foreach ($kscOther in @($KsWhere.Keys)) {
            if ($kscOther -eq $KsSession -or $kscFrom.ContainsKey($kscOther)) { continue }
            $kscMade = $KsWhere[$kscOther].Created
            if ($kscMade -gt $kscMine.Created -or ($kscMade -eq $kscMine.Created -and [string]::CompareOrdinal($kscOther, $KsSession) -gt 0)) { continue }
            if ((Get-KsFirstPrompt $KsWhere[$kscOther].Path) -ceq $KsRead.Prompts[0][1]) { $kscFrom[$kscOther] = $true }
        }
    }
    foreach ($kscOther in $kscFrom.Keys) {
        if (-not $KsWhere.ContainsKey($kscOther)) { continue }
        $kscIds = Get-KsLineId $KsWhere[$kscOther].Path
        foreach ($kscP in $KsRead.Prompts) {
            if (-not $kscIds.Contains($kscP[1]) -or [string]::CompareOrdinal($kscP[0], $kscCopied) -le 0) { continue }
            if ($kscOwnAt -eq '' -or [string]::CompareOrdinal($kscP[0], $kscOwnAt) -lt 0) { $kscCopied = $kscP[0] }
        }
    }
    if ($kscCopied -ne '' -and -not $kscOwn) { return $null }
    if ($KsStored.ContainsKey($KsSession)) {
        $kscWas = [string]$KsStored[$KsSession]['start']
        foreach ($kscT in $KsRead.Times) { if ([string]::CompareOrdinal($kscT, $kscWas) -lt 0 -and [string]::CompareOrdinal($kscT, $kscCopied) -gt 0) { $kscCopied = $kscT } }
    }
    $kscTimes = @($KsRead.Times | Where-Object { [string]::CompareOrdinal($_, $kscCopied) -gt 0 })
    if ($kscTimes.Count -eq 0) { return $null }
    $kscStart = $kscTimes[0]
    $kscEnd = $kscTimes[0]
    $kscDays = @{}
    foreach ($kscT in $kscTimes) {
        if ([string]::CompareOrdinal($kscT, $kscStart) -lt 0) { $kscStart = $kscT }
        if ([string]::CompareOrdinal($kscT, $kscEnd) -gt 0) { $kscEnd = $kscT }
        $kscDays[(Get-KsDay $kscT)] = $true
    }
    $kscEntry = ''
    foreach ($kscE in $KsRead.Entries) {
        if ($kscEntry -eq '' -or [string]::CompareOrdinal($kscE[0], $kscStart) -le 0) { $kscEntry = $kscE[1] }
    }

    # The commands, in time order. Sort-Object is not stable in 5.1, so the position breaks a tie.
    $kscCommands = @()
    $kscMoves = @()
    $kscUnlisted = 0
    $kscN = 0
    foreach ($kscC in $KsRead.Commands) {
        $kscN++
        if ($KsOwner[$kscC.Key] -ne $KsSession) { continue }
        if (-not $KsKnown.ContainsKey($kscC.Id)) { $kscUnlisted++; continue }
        $kscCommands += [pscustomobject]@{ Verb = $kscC.Verb; Id = $kscC.Id; Gate = $kscC.Gate; At = $kscC.At; N = $kscN }
    }
    $kscCommands = @($kscCommands | Sort-Object At, N)
    $kscMoves = @($kscCommands | Where-Object { $KsMoving -contains $_.Verb })

    $kscMain = New-KsBucket
    $kscSub = New-KsBucket
    $kscShares = @{}
    $kscModels = @{}
    $kscSubModels = @{}
    $kscEfforts = @{}
    $kscLastAt = ''
    $kscLast = [long]0
    $kscPeak = [long]0
    $kscCounted = New-Object System.Collections.Generic.List[string]
    foreach ($kscHash in $KsRead.Responses.Keys) {
        if ($KsOwner[$kscHash] -ne $KsSession) { continue }
        $kscCounted.Add($kscHash)
        $kscResp = $KsRead.Responses[$kscHash]
        $kscUse = $kscResp.Usage
        if ($kscUse -isnot [System.Collections.IDictionary]) { $kscUse = @{} }
        $kscIn = [long]$kscUse['input_tokens']
        $kscRd = [long]$kscUse['cache_read_input_tokens']
        $kscWr = [long]$kscUse['cache_creation_input_tokens']
        $kscOut = [long]$kscUse['output_tokens']
        $kscW5 = [long]0
        $kscW60 = [long]0
        if ($kscUse['cache_creation'] -is [System.Collections.IDictionary]) {
            $kscW5 = [long]$kscUse['cache_creation']['ephemeral_5m_input_tokens']
            $kscW60 = [long]$kscUse['cache_creation']['ephemeral_1h_input_tokens']
        }
        $kscPrompt = $kscIn + $kscRd + $kscWr
        if (Test-KsNote $kscResp) { continue }
        $kscCost = [decimal]0
        $kscRate = Get-KsRate $kscResp.Model $kscUse $kscPrompt $kscWr $kscW5 $kscW60
        if ($null -ne $kscRate) {
            $kscCost = $kscIn * $kscRate.input + $kscRd * $kscRate.cacheRead + $kscW5 * $kscRate.cacheWrite5m + $kscW60 * $kscRate.cacheWrite1h + $kscOut * $kscRate.output
            if ($kscUse['server_tool_use'] -is [System.Collections.IDictionary]) { $kscCost += [long]$kscUse['server_tool_use']['web_search_requests'] * $KsSearchPrice }
        }

        if ($kscResp.Main) {
            $kscModels[$kscResp.Model] = $true
            if ($null -ne $kscResp.Effort) { $kscEfforts[(Get-KsWord $kscResp.Effort)] = $true }
            if ($kscPrompt -gt $kscPeak) { $kscPeak = $kscPrompt }
            if ([string]::CompareOrdinal($kscResp.At, $kscLastAt) -ge 0) { $kscLastAt = $kscResp.At; $kscLast = $kscPrompt }
        }
        else { $kscSubModels[$kscResp.Model] = $true }

        $kscTo = ''
        foreach ($kscMove in $kscMoves) {
            if ([string]::CompareOrdinal($kscMove.At, $kscResp.At) -ge 0) { $kscTo = $kscMove.Id; break }
        }
        if (-not $kscShares.ContainsKey($kscTo)) { $kscShares[$kscTo] = @{ Main = (New-KsBucket); Sub = (New-KsBucket) } }
        if ($kscResp.Main) { $kscTargets = @($kscMain, $kscShares[$kscTo].Main) } else { $kscTargets = @($kscSub, $kscShares[$kscTo].Sub) }
        foreach ($kscB in $kscTargets) {
            $kscB.Responses++
            $kscB.Input += $kscIn; $kscB.Read += $kscRd; $kscB.Write += $kscWr; $kscB.Write60 += $kscW60; $kscB.Output += $kscOut
            $kscB.Cost += $kscCost
            if ($null -eq $kscRate) { $kscB.Unpriced[$kscResp.Model] = 1 + [int]$kscB.Unpriced[$kscResp.Model] }
        }
    }

    $kscTotal = New-KsBucket
    foreach ($kscB in @($kscMain, $kscSub)) {
        foreach ($kscK in 'Responses', 'Input', 'Read', 'Write', 'Write60', 'Output', 'Cost') { $kscTotal[$kscK] += $kscB[$kscK] }
        foreach ($kscK in @($kscB.Unpriced.Keys)) { $kscTotal.Unpriced[$kscK] = [int]$kscTotal.Unpriced[$kscK] + $kscB.Unpriced[$kscK] }
    }
    if (-not $kscShares.ContainsKey('')) { $kscShares[''] = @{ Main = (New-KsBucket); Sub = (New-KsBucket) } }
    $kscPhases = @(@($kscShares.Keys) | Where-Object { $_ -ne '' } | Sort-Object | ForEach-Object {
            [ordered]@{ id = $_; main = (ConvertTo-KsBucket $kscShares[$_].Main); subagents = (ConvertTo-KsBucket $kscShares[$_].Sub) }
        })
    $kscModes = @{}
    foreach ($kscM in $KsRead.Modes) { if ([string]::CompareOrdinal($kscM[0], $kscCopied) -gt 0) { $kscModes[$kscM[1]] = $true } }

    return [ordered]@{
        format          = $KsFormat
        session         = $KsSession
        start           = $kscStart
        end             = $kscEnd
        days            = @(@($kscDays.Keys) | Sort-Object)
        entrypoint      = $kscEntry
        commands        = @($kscCommands | ForEach-Object { [ordered]@{ verb = $_.Verb; id = $_.Id; gate = $_.Gate; at = $_.At } })
        models          = @(@($kscModels.Keys) | Sort-Object)
        subagentModels  = @(@($kscSubModels.Keys) | Sort-Object)
        modes           = @(@($kscModes.Keys) | Sort-Object)
        efforts         = @(@($kscEfforts.Keys) | Sort-Object)
        context         = [ordered]@{ last = $kscLast; peak = $kscPeak; compactions = @($KsRead.Compactions | Where-Object { [string]::CompareOrdinal($_, $kscCopied) -gt 0 }).Count }
        total           = (ConvertTo-KsBucket $kscTotal)
        main            = (ConvertTo-KsBucket $kscMain)
        subagents       = (ConvertTo-KsBucket $kscSub)
        phases          = $kscPhases
        project         = [ordered]@{ main = (ConvertTo-KsBucket $kscShares[''].Main); subagents = (ConvertTo-KsBucket $kscShares[''].Sub) }
        ratesRead       = $KsRatesRead
        unlisted        = $kscUnlisted
        unreadableLines = $KsRead.Bad
        filesGone       = @($KsGone).Count
        counted         = @($kscCounted)
        source          = [ordered]@{ inputs = $KsInputs; files = @($KsFiles); gone = @($KsGone) }
    }
}

# ---------------------------------------------------------------------------
# The run
# ---------------------------------------------------------------------------
$KsStore = Join-Path $env:USERPROFILE ('.keel\dashboard\sessions\' + $Project)
$KsProblems = @()

# What is already recorded, and which response each record counted.
$KsStored = @{}
$KsOwned = New-Object 'System.Collections.Generic.Dictionary[string,string]'
if (Test-Path -LiteralPath $KsStore -PathType Container) {
    foreach ($KsFileItem in @(Get-ChildItem -LiteralPath $KsStore -File -Filter '*.json' | Sort-Object Name)) {
        $KsDoc = $null
        try { $KsDoc = $KsJson.DeserializeObject([System.IO.File]::ReadAllText($KsFileItem.FullName)) } catch { $KsDoc = $null }
        if ($KsDoc -isnot [System.Collections.IDictionary] -or $KsDoc['session'] -ne $KsFileItem.BaseName -or $KsDoc['source'] -isnot [System.Collections.IDictionary]) {
            $KsProblems += "record $(Get-KsWord $KsFileItem.BaseName) could not be read"
            continue
        }
        $KsStored[$KsFileItem.BaseName] = $KsDoc
        foreach ($KsHashText in @($KsDoc['counted'])) { $KsOwned["$KsHashText"] = $KsFileItem.BaseName }
    }
}

# The transcripts to read: a candidate folder's sessions that belong, and have changed or are new.
$KsTranscripts = Join-Path $env:USERPROFILE '.claude\projects'
$KsWork = @()
$KsWhere = @{}
$KsHeads = @($KsPlaces | ForEach-Object {
        $KsHead = $_ -replace '[^A-Za-z0-9]', '-'
        if ($KsHead.Length -gt 200) { $KsHead = $KsHead.Substring(0, 200) }
        $KsHead
    })
if (Test-Path -LiteralPath $KsTranscripts -PathType Container) {
    foreach ($KsDir in @(Get-ChildItem -LiteralPath $KsTranscripts -Directory | Sort-Object Name)) {
        if (@($KsHeads | Where-Object { $KsDir.Name.StartsWith($_, $KsNoCase) }).Count -eq 0) { continue }
        foreach ($KsMainFile in @(Get-ChildItem -LiteralPath $KsDir.FullName -File -Filter '*.jsonl' | Sort-Object Name)) {
            $KsSid = $KsMainFile.BaseName
            if ($KsSid -notmatch '^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$') { continue }
            $KsWhere[$KsSid] = @{ Path = $KsMainFile.FullName; Created = $KsMainFile.CreationTimeUtc.Ticks }
            try {
                $KsAgents = @()
                $KsAgentDir = Join-Path $KsDir.FullName ($KsSid + '\subagents')
                if (Test-Path -LiteralPath $KsAgentDir -PathType Container) {
                    $KsAgents = @(Get-ChildItem -LiteralPath $KsAgentDir -Recurse -File -Filter '*.jsonl' | Sort-Object FullName)
                }
                $KsStamps = @(@($KsMainFile) + $KsAgents | ForEach-Object { '{0}|{1}|{2}' -f $_.Name, $_.Length, $_.LastWriteTimeUtc.Ticks })
                $KsPrior = $KsStored[$KsSid]
                $KsLost = @()
                if ($null -ne $KsPrior) {
                    if ($KsPrior['source']['inputs'] -eq $KsInputs -and ((@($KsPrior['source']['files']) -join "`n") -ceq ($KsStamps -join "`n"))) { continue }
                    $KsNames = @($KsAgents | ForEach-Object { $_.Name })
                    $KsLost = @(@($KsPrior['source']['files'] | Select-Object -Skip 1 | ForEach-Object { "$_".Split('|')[0] }) + @($KsPrior['source']['gone']) |
                        Where-Object { $_ -and $KsNames -notcontains $_ } | Sort-Object -Unique)
                }
                elseif (-not (Test-KsInside (Get-KsFirstFolder $KsMainFile.FullName))) { continue }

                $KsParsed = @{
                    Bad = 0; Responses = [ordered]@{}; Prompts = (New-Object System.Collections.Generic.List[object])
                    Times = (New-Object System.Collections.Generic.List[string]); Compactions = (New-Object System.Collections.Generic.List[string])
                    Entries = (New-Object System.Collections.Generic.List[object]); Modes = (New-Object System.Collections.Generic.List[object]); Commands = (New-Object System.Collections.Generic.List[object])
                }
                Read-KsFile $KsMainFile.FullName $true $KsParsed
                foreach ($KsAgent in $KsAgents) { Read-KsFile $KsAgent.FullName $false $KsParsed }
                # A session opened and never written to holds no message, and gets no record.
                if ($KsParsed.Times.Count -eq 0) { continue }
                $KsWork += [pscustomobject]@{ Session = $KsSid; Created = $KsMainFile.CreationTimeUtc.Ticks; Parsed = $KsParsed; Stamps = $KsStamps; Lost = $KsLost }
            }
            catch { $KsProblems += "session $KsSid could not be read: $($_.Exception.GetType().Name)" }
        }
    }
}

# Whose response is it: a stored record's first, then the earliest-made transcript's.
$KsWork = @($KsWork | Sort-Object Created, Session)
foreach ($KsJob in $KsWork) {
    foreach ($KsHashText in $KsJob.Parsed.Responses.Keys) {
        if (-not $KsOwned.ContainsKey($KsHashText)) { $KsOwned[$KsHashText] = $KsJob.Session }
    }
}

if ($KsWork.Count -gt 0) { New-Item -ItemType Directory -Path $KsStore -Force | Out-Null }
$KsWritten = 0
foreach ($KsJob in $KsWork) {
    $KsTarget = Join-Path $KsStore ($KsJob.Session + '.json')
    $KsTemp = Join-Path $KsStore ($KsJob.Session + '.' + $PID + '.tmp')
    try {
        $KsMade = ConvertTo-KsRecord $KsJob.Session $KsJob.Parsed $KsOwned $KsJob.Stamps $KsJob.Lost
        if ($null -eq $KsMade) { [void]$KsStored.Remove($KsJob.Session); continue }
        $KsNewText = (ConvertTo-Json -InputObject $KsMade -Depth 8 -Compress) + "`n"
        [System.IO.File]::WriteAllText($KsTemp, $KsNewText, $KsUtf8)
        if (Test-Path -LiteralPath $KsTarget) { [System.IO.File]::Replace($KsTemp, $KsTarget, [NullString]::Value) }
        else { [System.IO.File]::Move($KsTemp, $KsTarget) }
        $KsStored[$KsJob.Session] = $KsJson.DeserializeObject($KsNewText)
        $KsWritten++
    }
    catch { $KsProblems += "record $($KsJob.Session) could not be written: $($_.Exception.GetType().Name)" }
    finally { if (Test-Path -LiteralPath $KsTemp) { Remove-Item -LiteralPath $KsTemp -Force } }
}

$KsPrinted = @()
foreach ($KsDoc in @($KsStored.Values | Sort-Object { $_['start'] }, { $_['session'] })) {
    [void]$KsDoc.Remove('counted')
    [void]$KsDoc.Remove('source')
    $KsPrinted += $KsDoc
}
[Console]::Out.WriteLine((ConvertTo-Json -InputObject ([ordered]@{ project = $Project; read = $KsWritten; rates = [ordered]@{ source = $KsRatesSource; read = $KsRatesRead }; heads = @($KsHeads); problems = @($KsProblems); records = @($KsPrinted) }) -Depth 9 -Compress))
exit 0
