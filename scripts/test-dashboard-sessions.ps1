<#
    test-dashboard-sessions.ps1 - the suite for the dashboard's session reader:
    plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-sessions.ps1 and its prices.json.

    WHY THIS EXISTS. The reader turns Claude Code's transcripts into one small record per session,
    and the record outlives the transcript, so a wrong figure in it can never be taken again. Each
    rule it follows is a row here, over made-up transcripts whose right answer is known.

    WHAT IT COVERS. Each case beside a control on the same input that must behave differently:
      C1   the records are the sessions whose first working directory is the project's root, a folder
           below it or a linked worktree outside it / a sibling folder whose name begins with the
           project's, and a transcript lying in the project's own folder from elsewhere, give none
      C2   start, end, days, models, modes, efforts and entrypoint, for a session that crosses local
           midnight and not UTC's, and changes model / a second with other values, which crosses
           UTC's midnight and not the local one. Days are read in a named time zone
      C3   each of the twelve commands, once accepted, with its id, gate and time, in several ways of
           writing a call; an add-phase moves no cost / a refused command, one aimed elsewhere by
           -Path, one naming an unlisted phase, a printed log and a subagent's are not there
      C4   the context is the last main response's, the peak and the compactions are the fixture's /
           a larger subagent response, a larger one before a compaction and a closing <synthetic>
           record leave it alone, and that record is no response and not unpriced
      C5   a response written three times is counted once; a forked session's copied response counts
           once in the project, before and after the first transcript is deleted, and the fork's own
           record starts after the copy, a copied prompt with no response included / the later
           response of each is counted in its own; a fork left with no response of its own gives none
           The rows named chain are forks whose copy ends on a prompt no copied response follows: of a
           fork that held only that prompt, and of a session that held only prompts, each again after
           its source has gone and over a store the reader's first version wrote; and a fork holding
           only a <synthetic> note / the sessions they were copied from keep their own start
      C6   in every record the split adds up; responses before, between and after two commands go to
           the first phase, the second and the project / a session whose command stands elsewhere
           moves its cost with it
      C7   a marker in a message, a reply, a command, a tool result, a title, a subagent's prompt and
           in each field the reader copies is in no record and not in the output / the same search
           finds each in the transcripts
      C8   a run changes only files under the scratch home's .keel\dashboard\sessions / a file
           planted elsewhere is found
      C9   with its transcript gone a record stays byte for byte and is printed, also after a price
           change, which prices the others again / a session deleted before it was recorded is absent
      C10  prices.json names a source and a date; an unknown model, speed or region is counted by
           model as unpriced and adds nothing; a long prompt takes the long-prompt rate / the same
           response with a known model adds its cost
      C11  of two sessions in one project at the same time, each record holds the phase its own session
           moved and that session's cost / their commands exchanged, the phases change places
      PRINT the printed document names the rates' source and date and the transcript folder names of
           the project and its linked worktree
      ARGS a bad project name, no phase and an unusable price file exit 2 and write nothing
      READ a line that is not JSON is counted; an unchanged session is not read again; a subagent's
           file that has gone is counted
    Rows named HARNESS- check the fixtures and the instruments and pass whatever reader runs; a row
    named <check>-case- needs the reader to be right; a <check>-control- row may pass without it.

    NOT COVERED: real transcripts (their shape is Claude Code's and can change; the fixtures use the
    key names it had when this was written); the rates themselves, which only the pricing page can
    settle; two readers at once; a project folder with a very long path.

    ISOLATION. USERPROFILE is a scratch home under the system temp directory for every run of the
    reader, and the suite refuses to run if the scratch root does not resolve inside it. HOME and
    GIT_CONFIG_GLOBAL point at scratch, GIT_CONFIG_NOSYSTEM is set and every GIT_ variable is
    cleared. Neither the reader nor the suite calls GitHub or keel-state.ps1. The state tool's
    accepted lines are written into the fixtures by hand; a row compares each with the line's own
    text in keel-state.ps1, so a changed wording there fails here.

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-dashboard-sessions.ps1
      ... -List                    every row, passing rows included
      ... -AgainstReader <path>    run against another keel-sessions.ps1 laid out as the skill is
                                   (prices.json beside its wrappers folder); for a mutation pass.

    Exit 0 = every row behaved. Exit 1 = at least one did not.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [switch]$List,
    [string]$AgainstReader = ''
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Every local in this file is Ds-prefixed: names ignore case, and a local named like a parameter IS it.
$DsRepoRoot = Split-Path -Parent $PSScriptRoot
$DsStateTool = Join-Path $DsRepoRoot 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
$DsReader = Join-Path $DsRepoRoot 'plugins\keel-surfaces\skills\keel-dashboard\wrappers\keel-sessions.ps1'
if ($AgainstReader -ne '') {
    if (-not (Test-Path -LiteralPath $AgainstReader -PathType Leaf)) {
        [Console]::Error.WriteLine("test-dashboard-sessions: -AgainstReader '$AgainstReader' is not a file.")
        exit 1
    }
    $DsReader = (Resolve-Path -LiteralPath $AgainstReader).Path
}
$DsPriceFile = Join-Path (Split-Path -Parent (Split-Path -Parent $DsReader)) 'prices.json'
$DsUtf8 = New-Object System.Text.UTF8Encoding($false)
$DsZone = 'Tokyo Standard Time'     # nine hours ahead of UTC all year

$script:DsRows = @()
function Add-DsRow {
    param([string]$DsName, [bool]$DsOk, [string]$DsWhy)
    $script:DsRows += [pscustomobject]@{ Name = $DsName; Ok = $DsOk; Why = $DsWhy }
}

function Test-DsEqual {
    param([string]$DsName, $DsGot, $DsWant)
    $dsqGot = @($DsGot) -join ' | '
    $dsqWant = @($DsWant) -join ' | '
    Add-DsRow $DsName ($dsqGot -ceq $dsqWant) "got [$dsqGot], want [$dsqWant]"
}

# ---------------------------------------------------------------------------
# Transcripts
# ---------------------------------------------------------------------------
# Example ids are built at run time: the history check refuses a written one in a tracked file.
function Get-DsId { param([string]$DsRest) return ('W' + $DsRest) }

$script:DsSerial = 0
function New-DsUuid {
    $script:DsSerial++
    return ('00000000-0000-4000-8000-{0:x12}' -f $script:DsSerial)
}

function New-DsUser {
    param([string]$DsAt, [string]$DsCwd, [string]$DsText = 'a prompt', [string]$DsMode = 'default', [string]$DsEntry = 'cli', [bool]$DsSide = $false)
    return [ordered]@{ type = 'user'; isSidechain = $DsSide; uuid = (New-DsUuid); timestamp = $DsAt; permissionMode = $DsMode; entrypoint = $DsEntry; cwd = $DsCwd
        message = [ordered]@{ role = 'user'; content = $DsText } }
}

# One response. Tokens: input, cache read, 5-minute write, 1-hour write, output.
function New-DsReply {
    param([string]$DsAt, [string]$DsCwd, [string]$DsKey, [int[]]$DsTokens, [string]$DsModel = 'claude-opus-5-5', [string]$DsEffort = 'medium',
        [bool]$DsSide = $false, [string]$DsSpeed = 'standard', [string]$DsGeo = 'global', [string]$DsEntry = 'cli', [string]$DsText = 'a reply', $DsCall = $null)
    $dsrBlocks = @([ordered]@{ type = 'text'; text = $DsText })
    if ($null -ne $DsCall) { $dsrBlocks += [ordered]@{ type = 'tool_use'; id = $DsCall.Id; name = $DsCall.Tool; input = [ordered]@{ command = $DsCall.Command } } }
    return [ordered]@{ type = 'assistant'; isSidechain = $DsSide; uuid = (New-DsUuid); timestamp = $DsAt; requestId = "req_$DsKey"; effort = $DsEffort; entrypoint = $DsEntry; cwd = $DsCwd
        message = [ordered]@{ id = "msg_$DsKey"; type = 'message'; role = 'assistant'; model = $DsModel; content = $dsrBlocks
            usage = [ordered]@{ input_tokens = $DsTokens[0]; cache_read_input_tokens = $DsTokens[1]; cache_creation_input_tokens = ($DsTokens[2] + $DsTokens[3]); output_tokens = $DsTokens[4]
                cache_creation = [ordered]@{ ephemeral_5m_input_tokens = $DsTokens[2]; ephemeral_1h_input_tokens = $DsTokens[3] }
                service_tier = 'standard'; inference_geo = $DsGeo; speed = $DsSpeed } } }
}

# A response of no tokens that runs one command, and the command's result.
function New-DsRun {
    param([string]$DsAt, [string]$DsCwd, [string]$DsKey, [string]$DsCommand, [string]$DsResult, [string]$DsTool = 'Bash', [bool]$DsSide = $false)
    $dsuCall = @{ Id = "toolu_$DsKey"; Tool = $DsTool; Command = $DsCommand }
    New-DsReply $DsAt $DsCwd $DsKey @(0, 0, 0, 0, 0) -DsCall $dsuCall -DsSide $DsSide
    [ordered]@{ type = 'user'; isSidechain = $DsSide; uuid = (New-DsUuid); timestamp = $DsAt; cwd = $DsCwd
        message = [ordered]@{ role = 'user'; content = @([ordered]@{ type = 'tool_result'; tool_use_id = "toolu_$DsKey"; content = $DsResult }) } }
}

function Get-DsEncoded { param([string]$DsFolder) return ($DsFolder -replace '[^A-Za-z0-9]', '-') }

function Get-DsTranscript {
    param([string]$DsFolder, [string]$DsSession, [string]$DsAgent = '')
    $dstDir = Join-Path $script:DsHome ('.claude\projects\' + (Get-DsEncoded $DsFolder))
    if ($DsAgent -ne '') { return (Join-Path $dstDir "$DsSession\subagents\agent-$DsAgent.jsonl") }
    return (Join-Path $dstDir "$DsSession.jsonl")
}

function Write-DsTranscript {
    param([string]$DsFile, $DsLines)
    New-Item -ItemType Directory -Path (Split-Path -Parent $DsFile) -Force | Out-Null
    $dswText = @($DsLines | ForEach-Object { if ($_ -is [string]) { $_ } else { ConvertTo-Json -InputObject $_ -Depth 8 -Compress } }) -join "`n"
    [System.IO.File]::AppendAllText($DsFile, "$dswText`n", $DsUtf8)
}

function Get-DsSession { param([int]$DsN) return ('{0:d8}-1111-4111-8111-111111111111' -f $DsN) }

# ---------------------------------------------------------------------------
# Running the reader
# ---------------------------------------------------------------------------
function Invoke-DsReader {
    param([string]$DsProject = 'fix', [string]$DsPhases = $script:DsPhaseList, [string]$DsPrices = '')
    $dsvArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $DsReader, '-Project', $DsProject, '-Root', $script:DsProj, '-TimeZone', $DsZone)
    if ($DsPhases -ne '') { $dsvArgs += @('-Phases', $DsPhases) }
    if ($DsPrices -ne '') { $dsvArgs += @('-Prices', $DsPrices) }
    $dsvErr = Join-Path $script:DsRoot 'reader.err'
    $dsvHome = $env:USERPROFILE
    $dsvPrior = $ErrorActionPreference
    try {
        $env:USERPROFILE = $script:DsHome
        $ErrorActionPreference = 'Continue'
        $dsvOut = @(& powershell.exe @dsvArgs 2>$dsvErr) -join "`n"
        $dsvCode = $LASTEXITCODE
    }
    finally { $env:USERPROFILE = $dsvHome; $ErrorActionPreference = $dsvPrior }
    $dsvDoc = $null
    if ($dsvCode -eq 0) { try { $dsvDoc = ConvertFrom-Json $dsvOut } catch { $dsvDoc = $null } }
    return [pscustomobject]@{ Code = $dsvCode; Text = $dsvOut; Doc = $dsvDoc; Err = ([System.IO.File]::ReadAllText($dsvErr) -replace '\s+', ' ') }
}

function Get-DsRecord {
    param($DsRun, [string]$DsSession)
    if ($null -eq $DsRun.Doc) { return $null }
    $dsgHit = @($DsRun.Doc.records | Where-Object { $_.session -eq $DsSession })
    if ($dsgHit.Count -eq 1) { return $dsgHit[0] }
    return $null
}

# Every file under the scratch home and the fixture folders, with a hash of its bytes.
function Get-DsSnapshot {
    $dssMap = @{}
    foreach ($dssRoot in @($script:DsHome, $script:DsProj, $script:DsTree, $script:DsSibling)) {
        foreach ($dssFile in @(Get-ChildItem -LiteralPath $dssRoot -Recurse -File -Force)) { $dssMap[$dssFile.FullName] = (Get-FileHash -LiteralPath $dssFile.FullName -Algorithm SHA256).Hash }
    }
    return $dssMap
}

function Get-DsChanges {
    param($DsBefore, $DsAfter)
    $dscOut = @()
    foreach ($dscKey in @($DsAfter.Keys)) { if (-not $DsBefore.ContainsKey($dscKey) -or $DsBefore[$dscKey] -ne $DsAfter[$dscKey]) { $dscOut += $dscKey } }
    foreach ($dscKey in @($DsBefore.Keys)) { if (-not $DsAfter.ContainsKey($dscKey)) { $dscOut += $dscKey } }
    return @($dscOut | Sort-Object)
}

function Get-DsCost { param($DsRecord) if ($null -eq $DsRecord) { return 'no record' } return ([decimal]$DsRecord.total.cost).ToString('0.######', [Globalization.CultureInfo]::InvariantCulture) }

function Get-DsShare {
    param($DsRecord)
    if ($null -eq $DsRecord) { return 'no record' }
    $dshOut = @($DsRecord.phases | ForEach-Object { '{0}={1}' -f $_.id, ([decimal]$_.main.cost + [decimal]$_.subagents.cost).ToString('0.######', [Globalization.CultureInfo]::InvariantCulture) })
    $dshOut += 'project={0}' -f ([decimal]$DsRecord.project.main.cost + [decimal]$DsRecord.project.subagents.cost).ToString('0.######', [Globalization.CultureInfo]::InvariantCulture)
    return ($dshOut -join ' ')
}

function Get-DsProjectCost {
    param($DsRun, [string[]]$DsSessions)
    $dspSum = [decimal]0
    foreach ($dspS in $DsSessions) { $dspR = Get-DsRecord $DsRun $dspS; if ($null -ne $dspR) { $dspSum += [decimal]$dspR.total.cost } }
    return $dspSum.ToString('0.######', [Globalization.CultureInfo]::InvariantCulture)
}

# ---------------------------------------------------------------------------
# The cases
# ---------------------------------------------------------------------------
function Invoke-DsCases {
    $dsP = $script:DsProj
    $dsOneA = Get-DsId '1.1'; $dsOneB = Get-DsId '1.2'; $dsTwo = Get-DsId '2'; $dsTwoA = Get-DsId '2.0'; $dsNone = Get-DsId '99.1'
    $script:DsPhaseList = "$dsOneA,$dsOneB,$dsTwoA"
    # 1,000 input and 1,000 output tokens of Opus 5.5: 0.004 + 0.02 dollars. Costs differ by scale.
    $dsMs = 'dsmark-'

    # A git repository with a linked worktree outside its root.
    foreach ($dsGit in @(@('init', '-q', $dsP), @('-C', $dsP, 'commit', '-q', '--allow-empty', '-m', 'first'), @('-C', $dsP, 'worktree', 'add', '-q', $script:DsTree, '-b', 'side'))) {
        $dsPrior = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        & git @dsGit 2>$null | Out-Null
        $dsCode = $LASTEXITCODE
        $ErrorActionPreference = $dsPrior
        if ($dsCode -ne 0) { throw "git $($dsGit -join ' ') exited $dsCode" }
    }
    $dsTop = (& git -C $dsP rev-parse --show-toplevel)
    Add-DsRow 'HARNESS-git-in-scratch' ([System.IO.Path]::GetFullPath($dsTop) -eq $dsP) "the fixture repository's top level is $dsTop"

    # 1: the root; crosses local midnight (15:00 UTC in this zone) and changes model, mode, effort.
    $dsS1 = Get-DsSession 1
    Write-DsTranscript (Get-DsTranscript $dsP $dsS1) @(
        (New-DsUser '2026-03-10T14:50:00.000Z' $dsP 'a prompt' 'default' 'cli'),
        (New-DsReply '2026-03-10T14:51:00.000Z' $dsP 's1a' @(1000, 0, 0, 0, 1000) 'claude-opus-5-5' 'medium'),
        (New-DsUser '2026-03-10T15:19:00.000Z' $dsP 'a prompt' 'plan' 'cli'),
        (New-DsReply '2026-03-10T15:20:00.000Z' $dsP 's1b' @(1000, 0, 0, 0, 1000) 'claude-opus-5-6' 'high'))
    # 2: a folder below the root; crosses UTC's midnight only.
    $dsS2 = Get-DsSession 2
    $dsSub = Join-Path $dsP 'sub'
    Write-DsTranscript (Get-DsTranscript $dsSub $dsS2) @(
        (New-DsUser '2026-03-12T23:50:00.000Z' $dsSub 'a prompt' 'auto' 'claude-vscode'),
        (New-DsReply '2026-03-13T00:10:00.000Z' $dsSub 's2a' @(1000, 0, 0, 0, 1000) 'claude-sonnet-5-6' 'low' -DsEntry 'claude-vscode'))
    # 3: the linked worktree. 4: the sibling whose name begins with the project's. 5: the project's
    # own transcript folder, from elsewhere.
    $dsS3 = Get-DsSession 3; $dsS4 = Get-DsSession 4; $dsS5 = Get-DsSession 5
    foreach ($dsPlace in @(@($script:DsTree, $dsS3, $script:DsTree), @($script:DsSibling, $dsS4, $script:DsSibling), @($dsP, $dsS5, $script:DsSibling))) {
        Write-DsTranscript (Get-DsTranscript $dsPlace[0] $dsPlace[1]) @(
            (New-DsUser '2026-03-14T01:00:00.000Z' $dsPlace[2]),
            (New-DsReply '2026-03-14T01:01:00.000Z' $dsPlace[2] "p$($dsPlace[1].Substring(7, 1))" @(1000, 0, 0, 0, 1000)))
    }

    # 6: the commands. Each entry: verb, id, gate, tool, command, the state tool's line, in the record.
    $dsK = 'powershell.exe -NoProfile -File "C:/k/keel-state.ps1"'
    $dsQ = [string][char]39
    $dsCmds = @(
        @('add-workstream', $dsTwo, '', 'Bash', "$dsK add-workstream -Id $dsTwo -Title `"a; b`" -Goals G1", "KEEL: Added workstream $dsTwo -> G1.", $true),
        @('add-phase', $dsOneB, '', 'Bash', "ks() { $dsK `"`$@`"; }`nks add-phase -Phase $dsOneB -Scope ${dsQ}it; runs | here${dsQ} -Actor agent", "KEEL: Added phase $dsOneB (actor: agent, order: 2).", $true),
        @('revise-phase', $dsOneB, '', 'PowerShell', "& `$w revise-phase -PromptPath a.md ```n  -Phase $dsOneB", "KEEL: Revised $dsOneB.", $true),
        @('set-stage', $dsOneA, '', 'Bash', "$dsK set-stage -Phase $dsOneA -Stage grounding", "KEEL: $dsOneA -> grounding", $true),
        @('record-verdict', $dsOneA, 'ground', 'PowerShell', "powershell.exe -File `"k.ps1`" record-verdict -Phase:$dsOneA -Gate ground -Verdict DONE", "KEEL: $dsOneA gate 'ground' = DONE (recorded 2026-03-15T10:00:00).", $true),
        @('record-verdict', $dsOneA, 'plan', 'Bash', "cat > n.txt <<'EOF'`nit isn't done`nEOF`nfor p in $dsOneA; do $dsK record-verdict -Phase `$p -Gate plan -Verdict APPROVED; done", "KEEL: $dsOneA gate 'plan' = APPROVED (recorded 2026-03-15T10:01:00).", $true),
        @('new-iteration', $dsOneA, '', 'Bash', "$dsK new-iteration -Phase $dsOneA -Trigger verify -Detail `"see -Path C:/away`"", "KEEL: $dsOneA iteration 1 of 3 (trigger: verify).", $true),
        @('set-waiting', $dsOneA, '', 'Bash', "$dsK set-waiting -Phase $dsOneA -WaitingOn Sam -ReviewOn 2026-04-01 -Path .", "KEEL: $dsOneA is waiting on 'Sam', review 2026-04-01.", $true),
        @('clear-waiting', $dsOneA, '', 'Bash', "out=`"`$($dsK clear-waiting -Phase $dsOneA)`"; echo `"`$out`"", "KEEL: $dsOneA is no longer waiting; stage planned, no gate recorded yet.", $true),
        @('lift-cap', $dsOneA, '', 'Bash', "$dsK lift-cap -Phase $dsOneA -Rounds 1 -Detail x", "KEEL: $dsOneA cap lifted by 1 round(s) on the record: cap 4 (3 plus 1 lifted), 3 used.", $true),
        @('hand-over', $dsOneA, '', 'Bash', "$dsK hand-over -Phase $dsOneA -To p-0000 -Detail x", "KEEL: $dsOneA handed over to Sam (p-0000): it goes on.", $true),
        @('abandon', $dsOneB, '', 'Bash', "$dsK abandon -Phase $dsOneB -Detail x", "KEEL: $dsOneB abandoned: x", $true),
        @('close', $dsTwo, '', 'Bash', "$dsK close -Ws $dsTwo", "KEEL: $dsTwo closed. Run keel-close-workstream to route its friction.", $true),
        # The controls, each with a line that would be taken if its rule were not there.
        @('refused', $dsOneA, '', 'Bash', "$dsK set-stage -Phase $dsOneA -Stage nowhere", "KEEL: refused (exit 90): not a stage", $false),
        @('elsewhere', $dsOneA, '', 'Bash', "$dsK set-stage -Phase $dsOneA -Stage planning -Path C:/away/other", "KEEL: $dsOneA -> planning", $false),
        @('unlisted', $dsNone, '', 'Bash', "$dsK set-stage -Phase $dsNone -Stage planning", "KEEL: $dsNone -> planning", $false),
        @('log', $dsOneA, '', 'Bash', 'cat run.log # set-stage', "KEEL: $dsOneA -> verifying", $false),
        @('short-path', $dsOneA, '', 'Bash', "$dsK set-stage -Phase $dsOneA -Stage planning -Pat C:/away/other", "KEEL: $dsOneA -> planning", $false))
    $dsS6 = Get-DsSession 6
    $dsLines = @((New-DsUser '2026-03-15T00:59:00.000Z' $dsP))
    $dsWant = @()
    for ($dsI = 0; $dsI -lt $dsCmds.Count; $dsI++) {
        $dsC = $dsCmds[$dsI]
        $dsAt = '2026-03-15T01:{0:d2}:00.000Z' -f $dsI
        # Before the first plan-changing command stands a response that costs something.
        if ($dsI -eq 1) { $dsLines += New-DsReply '2026-03-15T01:00:30.000Z' $dsP 's6cost' @(1000, 0, 0, 0, 1000) }
        $dsLines += @(New-DsRun $dsAt $dsP "s6c$dsI" $dsC[4] $dsC[5] $dsC[3])
        if ($dsC[6]) { $dsWant += "$($dsC[0]) $($dsC[1]) $($dsC[2]) $dsAt" }
    }
    Write-DsTranscript (Get-DsTranscript $dsP $dsS6) $dsLines
    Write-DsTranscript (Get-DsTranscript $dsP $dsS6 'a6') @((New-DsRun '2026-03-15T01:40:00.000Z' $dsP 's6sub' "$dsK set-stage -Phase $dsOneB -Stage planning" "KEEL: $dsOneB -> planning" 'Bash' $true))
    # Each fixture line's fixed part is in the state tool's own source.
    $dsState = [System.IO.File]::ReadAllText($DsStateTool)
    $dsParts = @('Say "Added workstream $Id -> ', 'Say "Added phase $Phase (actor: ', 'Say "Revised $Phase."', 'Say "$Phase -> $Stage"', 'Say "$Phase gate ''$Gate'' = $Verdict (recorded ', 'Say "$Phase iteration ',
        'Say "$Phase is waiting on ''', 'Say "$Phase is no longer waiting; stage ', 'Say "$Phase cap lifted by ', 'Say "$Phase handed over to ', 'Say "$Phase abandoned: ', 'Say "$Ws closed. Run ')
    $dsMissing = @($dsParts | Where-Object { -not $dsState.Contains($_) })
    Add-DsRow 'HARNESS-state-tool-lines' ($dsMissing.Count -eq 0) "fixture lines whose wording keel-state.ps1 no longer has: [$($dsMissing -join ' | ')]"

    # 7: the context. 9,000 tokens, a compaction, 5,000, then 3,000 and a closing synthetic record.
    $dsS7 = Get-DsSession 7
    Write-DsTranscript (Get-DsTranscript $dsP $dsS7) @(
        (New-DsUser '2026-03-16T01:00:00.000Z' $dsP),
        (New-DsReply '2026-03-16T01:01:00.000Z' $dsP 's7a' @(1000, 5000, 1000, 2000, 10)),
        ([ordered]@{ type = 'system'; subtype = 'compact_boundary'; isSidechain = $false; timestamp = '2026-03-16T01:02:00.000Z'; cwd = $dsP; content = 'x' }),
        (New-DsReply '2026-03-16T01:03:00.000Z' $dsP 's7b' @(1000, 4000, 0, 0, 10)),
        (New-DsReply '2026-03-16T01:04:00.000Z' $dsP 's7c' @(1000, 1500, 200, 300, 10)),
        (New-DsReply '2026-03-16T01:05:00.000Z' $dsP 's7d' @(0, 0, 0, 0, 0) '<synthetic>'))
    Write-DsTranscript (Get-DsTranscript $dsP $dsS7 'a7') @((New-DsReply '2026-03-16T01:04:30.000Z' $dsP 's7sub' @(50000, 0, 0, 0, 10) -DsSide $true))

    # 8: one response, written three times.
    $dsS8 = Get-DsSession 8
    Write-DsTranscript (Get-DsTranscript $dsP $dsS8) @((New-DsUser '2026-03-17T01:00:00.000Z' $dsP),
        (New-DsReply '2026-03-17T01:01:00.000Z' $dsP 's8a' @(1000, 0, 0, 0, 1000)), (New-DsReply '2026-03-17T01:01:01.000Z' $dsP 's8a' @(1000, 0, 0, 0, 1000)), (New-DsReply '2026-03-17T01:01:02.000Z' $dsP 's8a' @(1000, 0, 0, 0, 1000)))

    # 9 and 10: a session and its fork, in the shape a real fork was measured to have: the fork opens
    # with the first one's lines, same ids and times, and nothing marks them. Each then goes on.
    $dsS9 = Get-DsSession 9
    $dsShared = @((New-DsUser '2026-03-18T01:00:00.000Z' $dsP), (New-DsReply '2026-03-18T01:01:00.000Z' $dsP 's9a' @(100000, 0, 0, 0, 0)))
    $dsShared += @(New-DsRun '2026-03-18T01:02:00.000Z' $dsP 's9run' "$dsK set-stage -Phase $dsOneA -Stage planning" "KEEL: $dsOneA -> planning")
    $dsNine = Get-DsTranscript $dsP $dsS9
    # The fork's name sorts first, so that only the file's age can give the copy to the first session.
    $dsS10 = '00000000-1111-4111-8111-111111111111'
    $dsTen = Get-DsTranscript $dsP $dsS10
    Write-DsTranscript $dsNine $dsShared
    Write-DsTranscript $dsTen $dsShared
    Write-DsTranscript $dsNine @((New-DsUser '2026-03-18T05:00:00.000Z' $dsP), (New-DsReply '2026-03-18T05:01:00.000Z' $dsP 's9b' @(10000, 0, 0, 0, 0)))
    Write-DsTranscript $dsTen @((New-DsUser '2026-03-18T03:00:00.000Z' $dsP), (New-DsReply '2026-03-18T03:01:00.000Z' $dsP 's10b' @(1000, 0, 0, 0, 0)))
    [System.IO.File]::SetCreationTimeUtc($dsNine, [DateTime]::new(2026, 3, 18, 1, 0, 0, [DateTimeKind]::Utc))
    [System.IO.File]::SetCreationTimeUtc($dsTen, [DateTime]::new(2026, 3, 18, 3, 0, 0, [DateTimeKind]::Utc))

    # 20, 21 and 22: a session whose last line is a prompt with no response, in another mode; a fork
    # of it two days later; and a fork left with no response of its own.
    $dsS20 = Get-DsSession 20; $dsS21 = Get-DsSession 21; $dsS22 = Get-DsSession 22
    $dsShared = @((New-DsUser '2026-03-26T01:00:00.000Z' $dsP), (New-DsReply '2026-03-26T01:01:00.000Z' $dsP 's20a' @(1000, 0, 0, 0, 0)), (New-DsUser '2026-03-26T01:05:00.000Z' $dsP 'a prompt' 'plan'))
    $dsHour = 1
    foreach ($dsTwin in $dsS20, $dsS21, $dsS22) {
        Write-DsTranscript (Get-DsTranscript $dsP $dsTwin) $dsShared
        [System.IO.File]::SetCreationTimeUtc((Get-DsTranscript $dsP $dsTwin), [DateTime]::new(2026, 3, 26, $dsHour, 0, 0, [DateTimeKind]::Utc))
        $dsHour++
    }
    Write-DsTranscript (Get-DsTranscript $dsP $dsS21) @((New-DsUser '2026-03-28T01:00:00.000Z' $dsP), (New-DsReply '2026-03-28T01:01:00.000Z' $dsP 's21a' @(1000, 0, 0, 0, 0)))

    # 11 and 12: the split. Input tokens 1,000, 10,000 and 100,000 at 4 dollars a million, and a
    # subagent's 1,000,000 between the commands. In 12 the first command stands one response later.
    $dsS11 = Get-DsSession 11; $dsS12 = Get-DsSession 12
    foreach ($dsSplit in @(@($dsS11, '2026-03-19T01:01:30.000Z', 'x'), @($dsS12, '2026-03-19T01:02:15.000Z', 'y'))) {
        $dsT = $dsSplit[2]
        $dsRows1 = @((New-DsUser '2026-03-19T01:00:00.000Z' $dsP), (New-DsReply '2026-03-19T01:01:00.000Z' $dsP "$($dsT)a" @(1000, 0, 0, 0, 0)))
        $dsFirst = @(New-DsRun $dsSplit[1] $dsP "$($dsT)r1" "$dsK set-stage -Phase $dsOneA -Stage planning" "KEEL: $dsOneA -> planning")
        $dsMid = @((New-DsReply '2026-03-19T01:02:00.000Z' $dsP "$($dsT)b" @(10000, 0, 0, 0, 0)))
        if ($dsT -eq 'x') { $dsRows1 += $dsFirst + $dsMid } else { $dsRows1 += $dsMid + $dsFirst }
        $dsRows1 += @(New-DsRun '2026-03-19T01:03:00.000Z' $dsP "$($dsT)r2" "$dsK record-verdict -Phase $dsOneB -Gate ground -Verdict DONE" "KEEL: $dsOneB gate 'ground' = DONE (recorded 2026-03-19T10:03:00).")
        $dsRows1 += New-DsReply '2026-03-19T01:04:00.000Z' $dsP "$($dsT)c" @(100000, 0, 0, 0, 0)
        Write-DsTranscript (Get-DsTranscript $dsP $dsSplit[0]) $dsRows1
        Write-DsTranscript (Get-DsTranscript $dsP $dsSplit[0] "a$dsT") @((New-DsReply '2026-03-19T01:02:30.000Z' $dsP "$($dsT)s" @(1000000, 0, 0, 0, 0) -DsSide $true))
    }

    # 13: markers, in text and in every field the reader copies.
    $dsS13 = Get-DsSession 13
    $dsM1 = New-DsUser '2026-03-20T01:00:00.000Z' $dsP "$($dsMs)message" "$($dsMs)mode text" "$($dsMs)entry text"
    $dsM2 = New-DsReply '2026-03-20T01:01:00.000Z' $dsP 's13a' @(1, 0, 0, 0, 1) "$($dsMs)model text" "$($dsMs)effort text" -DsText "$($dsMs)reply"
    Write-DsTranscript (Get-DsTranscript $dsP $dsS13) (@($dsM1, $dsM2, ([ordered]@{ type = 'ai-title'; aiTitle = "$($dsMs)title"; sessionId = $dsS13 })) +
        @(New-DsRun '2026-03-20T01:02:00.000Z' $dsP 's13b' "$dsK set-stage -Phase $dsOneA -Stage planning # $($dsMs)command" "KEEL: $dsOneA -> planning`n$($dsMs)result"))
    Write-DsTranscript (Get-DsTranscript $dsP $dsS13 'a13') @((New-DsUser '2026-03-20T01:01:30.000Z' $dsP "$($dsMs)subprompt" -DsSide $true))
    $dsMarks = @('message', 'mode', 'entry', 'model', 'effort', 'reply', 'title', 'command', 'result', 'subprompt' | ForEach-Object { "$dsMs$_" })

    # 14: its transcript goes after the first run. 15: rates; a line that is not JSON; a subagent.
    $dsS14 = Get-DsSession 14; $dsS15 = Get-DsSession 15
    Write-DsTranscript (Get-DsTranscript $dsP $dsS14) @((New-DsUser '2026-03-21T01:00:00.000Z' $dsP), (New-DsReply '2026-03-21T01:01:00.000Z' $dsP 's14a' @(1000, 0, 0, 0, 1000)))
    Write-DsTranscript (Get-DsTranscript $dsP $dsS15) @((New-DsUser '2026-03-22T01:00:00.000Z' $dsP),
        (New-DsReply '2026-03-22T01:01:00.000Z' $dsP 's15a' @(1000000, 0, 0, 0, 0) 'claude-unheard-9'),
        (New-DsReply '2026-03-22T01:02:00.000Z' $dsP 's15b' @(1000000, 0, 0, 0, 0) -DsSpeed 'warp'),
        (New-DsReply '2026-03-22T01:03:00.000Z' $dsP 's15c' @(1000000, 0, 0, 0, 0) -DsGeo 'us'),
        '{"type":"assistant","timestamp":"2026-03-22T01:0')
    Write-DsTranscript (Get-DsTranscript $dsP $dsS15 'a15') @((New-DsReply '2026-03-22T01:04:00.000Z' $dsP 's15d' @(1, 0, 0, 0, 0) -DsSide $true))
    # 16: each priced kind of token, an older-style dated model name, and Haiku on both sides of its
    # prompt limit.
    $dsS16 = Get-DsSession 16
    Write-DsTranscript (Get-DsTranscript $dsP $dsS16) @((New-DsUser '2026-03-23T01:00:00.000Z' $dsP),
        (New-DsReply '2026-03-23T01:01:00.000Z' $dsP 's16a' @(1000000, 0, 0, 0, 0)),
        (New-DsReply '2026-03-23T01:02:00.000Z' $dsP 's16b' @(0, 1000000, 0, 0, 0)),
        (New-DsReply '2026-03-23T01:03:00.000Z' $dsP 's16c' @(0, 0, 1000000, 0, 0)),
        (New-DsReply '2026-03-23T01:04:00.000Z' $dsP 's16d' @(0, 0, 0, 1000000, 0)),
        (New-DsReply '2026-03-23T01:05:00.000Z' $dsP 's16e' @(0, 0, 0, 0, 1000000)))
    $dsS17 = Get-DsSession 17
    Write-DsTranscript (Get-DsTranscript $dsP $dsS17) @((New-DsUser '2026-03-24T01:00:00.000Z' $dsP),
        (New-DsReply '2026-03-24T01:01:00.000Z' $dsP 's17a' @(100000, 0, 0, 0, 0) 'claude-haiku-5-5'),
        (New-DsReply '2026-03-24T01:02:00.000Z' $dsP 's17b' @(100001, 0, 0, 0, 0) 'claude-haiku-5-5-20261001'))

    # ---- the first run ----
    $dsBefore = Get-DsSnapshot
    $dsRun1 = Invoke-DsReader
    $dsAfter = Get-DsSnapshot
    $dsStore = Join-Path $script:DsHome '.keel\dashboard\sessions\fix'
    Add-DsRow 'HARNESS-reader-ran' ($dsRun1.Code -eq 0 -and $null -ne $dsRun1.Doc) "exit $($dsRun1.Code); $($dsRun1.Err)"
    if ($null -eq $dsRun1.Doc) { throw 'the reader printed no JSON document, so nothing else can be read' }
    Add-DsRow 'HARNESS-records-in-scratch' (@(Get-ChildItem -LiteralPath $dsStore -File -ErrorAction SilentlyContinue).Count -gt 0) "record files under $dsStore"
    Test-DsEqual 'HARNESS-no-problem-reported' @($dsRun1.Doc.problems) @()

    $dsGot = @($dsRun1.Doc.records | ForEach-Object { $_.session })
    $dsAll = @($dsS1, $dsS2, $dsS3, $dsS6, $dsS7, $dsS8, $dsS9, $dsS10, $dsS11, $dsS12, $dsS13, $dsS14, $dsS15, $dsS16, $dsS17, $dsS20, $dsS21)
    Test-DsEqual 'C1-case-records-are-the-projects-sessions' ($dsGot | Sort-Object) ($dsAll | Sort-Object)
    Add-DsRow 'C1-case-sibling-gives-none' ($dsGot -notcontains $dsS4) "the sibling folder's session is recorded: $($dsGot -contains $dsS4)"
    Add-DsRow 'C1-case-stray-transcript-gives-none' ($dsGot -notcontains $dsS5) "a session from elsewhere in the project's transcript folder is recorded: $($dsGot -contains $dsS5)"
    Add-DsRow 'C1-control-sibling-is-a-candidate' ((Get-DsEncoded $script:DsSibling).StartsWith((Get-DsEncoded $dsP))) 'the sibling transcript folder name begins with the project''s'
    Test-DsEqual 'C1-case-one-file-per-record' (@(Get-ChildItem -LiteralPath $dsStore -File | ForEach-Object { $_.Name }) | Sort-Object) ($dsAll | ForEach-Object { "$_.json" } | Sort-Object)

    foreach ($dsExpect in @(
            @('C2-case-', $dsS1, '2026-03-10T14:50:00.000Z', '2026-03-10T15:20:00.000Z', '2026-03-10,2026-03-11', 'claude-opus-5-5,claude-opus-5-6', 'default,plan', 'high,medium', 'cli'),
            @('C2-case-other-values-', $dsS2, '2026-03-12T23:50:00.000Z', '2026-03-13T00:10:00.000Z', '2026-03-13', 'claude-sonnet-5-6', 'auto', 'low', 'claude-vscode'))) {
        $dsR = Get-DsRecord $dsRun1 $dsExpect[1]
        Test-DsEqual "$($dsExpect[0])start" $dsR.start $dsExpect[2]
        Test-DsEqual "$($dsExpect[0])end" $dsR.end $dsExpect[3]
        Test-DsEqual "$($dsExpect[0])days" (@($dsR.days) -join ',') $dsExpect[4]
        Test-DsEqual "$($dsExpect[0])models" (@($dsR.models) -join ',') $dsExpect[5]
        Test-DsEqual "$($dsExpect[0])modes" (@($dsR.modes) -join ',') $dsExpect[6]
        Test-DsEqual "$($dsExpect[0])efforts" (@($dsR.efforts) -join ',') $dsExpect[7]
        Test-DsEqual "$($dsExpect[0])entrypoint" $dsR.entrypoint $dsExpect[8]
    }

    $dsR6 = Get-DsRecord $dsRun1 $dsS6
    $dsSeen = @($dsR6.commands | ForEach-Object { "$($_.verb) $($_.id) $($_.gate) $($_.at)" })
    foreach ($dsLine in $dsWant) { Add-DsRow "C3-case-$($dsLine.Split(' ')[0])$(if ($dsLine.Split(' ')[2]) { '-' + $dsLine.Split(' ')[2] })" (@($dsSeen | Where-Object { $_ -ceq $dsLine }).Count -eq 1) "want once [$dsLine]" }
    foreach ($dsNot in @(@('refused', 13), @('aimed-elsewhere', 14), @('unlisted-phase', 15), @('printed-log', 16), @('aimed-elsewhere-cut-short', 17), @('subagent', 40))) {
        $dsAt = '2026-03-15T01:{0:d2}:00.000Z' -f $dsNot[1]
        $dsHits = @($dsR6.commands | Where-Object { $_.at -eq $dsAt })
        Add-DsRow "C3-case-$($dsNot[0])-is-not-there" ($dsHits.Count -eq 0) "commands recorded at $($dsAt): $($dsHits.Count)"
    }
    Test-DsEqual 'C3-case-nothing-else' $dsSeen.Count $dsWant.Count
    Test-DsEqual 'C3-case-unlisted-counted' $dsR6.unlisted 1
    # Its one priced response stands before add-phase and revise-phase of one phase and set-stage of another.
    Test-DsEqual 'C3-case-add-phase-moves-no-cost' (Get-DsShare $dsR6) "$dsOneA=0.024 project=0"

    $dsR7 = Get-DsRecord $dsRun1 $dsS7
    Test-DsEqual 'C4-case-last-context' $dsR7.context.last 3000
    Test-DsEqual 'C4-case-peak' $dsR7.context.peak 9000
    Test-DsEqual 'C4-case-compactions' $dsR7.context.compactions 1
    Test-DsEqual 'C4-case-synthetic-is-no-response' "$($dsR7.total.responses) $(@($dsR7.total.unpriced).Count)" '4 0'
    Test-DsEqual 'C4-control-no-compaction' (Get-DsRecord $dsRun1 $dsS1).context.compactions 0

    Test-DsEqual 'C5-case-written-three-times-counts-once' "$((Get-DsRecord $dsRun1 $dsS8).total.responses) $(Get-DsCost (Get-DsRecord $dsRun1 $dsS8))" '1 0.024'
    Test-DsEqual 'C5-case-fork-total-counts-the-copy-once' (Get-DsProjectCost $dsRun1 @($dsS9, $dsS10)) '0.444'
    Test-DsEqual 'C5-case-first-session-keeps-the-copied' (Get-DsCost (Get-DsRecord $dsRun1 $dsS9)) '0.44'
    $dsR10 = Get-DsRecord $dsRun1 $dsS10
    Test-DsEqual 'C5-case-fork-has-its-own-only' "$(Get-DsCost $dsR10) $($dsR10.start) commands $(@($dsR10.commands).Count)" '0.004 2026-03-18T03:00:00.000Z commands 0'

    $dsWantFork = '2026-03-28T01:00:00.000Z 2026-03-28 default 0.004'
    $dsR = Get-DsRecord $dsRun1 $dsS21
    Test-DsEqual 'C5-case-fork-starts-after-a-copied-prompt' "$($dsR.start) $(@($dsR.days) -join ',') $(@($dsR.modes) -join ',') $(Get-DsCost $dsR)" $dsWantFork
    $dsR = Get-DsRecord $dsRun1 $dsS20
    Test-DsEqual 'C5-control-first-session-has-that-prompt' "$($dsR.end) $(@($dsR.modes) -join ',')" '2026-03-26T01:05:00.000Z default,plan'
    Add-DsRow 'C5-case-fork-with-no-response-of-its-own' ($dsGot -notcontains $dsS22) "it has a record: $($dsGot -contains $dsS22)"

    Test-DsEqual 'C6-case-split' (Get-DsShare (Get-DsRecord $dsRun1 $dsS11)) "$dsOneA=0.004 $dsOneB=4.04 project=0.4"
    Test-DsEqual 'C6-control-moved-command-moves-cost' (Get-DsShare (Get-DsRecord $dsRun1 $dsS12)) "$dsOneA=0.044 $dsOneB=4 project=0.4"
    $dsOff = @()
    foreach ($dsR in @($dsRun1.Doc.records)) {
        foreach ($dsKind in 'cost', 'responses') {
            $dsParts2 = [decimal]$dsR.project.main.$dsKind + [decimal]$dsR.project.subagents.$dsKind
            foreach ($dsPh in @($dsR.phases)) { $dsParts2 += [decimal]$dsPh.main.$dsKind + [decimal]$dsPh.subagents.$dsKind }
            if ($dsParts2 -ne [decimal]$dsR.total.$dsKind -or ([decimal]$dsR.main.$dsKind + [decimal]$dsR.subagents.$dsKind) -ne [decimal]$dsR.total.$dsKind) { $dsOff += "$($dsR.session.Substring(0, 8)) $dsKind" }
        }
    }
    Add-DsRow 'C6-case-every-split-adds-up' ($dsOff.Count -eq 0 -and @($dsRun1.Doc.records).Count -gt 0) "records whose parts do not make their total: [$($dsOff -join ', ')]"

    $dsKept = $dsRun1.Text
    foreach ($dsFile in @(Get-ChildItem -LiteralPath $dsStore -File)) { $dsKept += [System.IO.File]::ReadAllText($dsFile.FullName) }
    $dsHeld = ''
    foreach ($dsFile in @(Get-ChildItem -LiteralPath (Join-Path $script:DsHome '.claude') -Recurse -File)) { $dsHeld += [System.IO.File]::ReadAllText($dsFile.FullName) }
    foreach ($dsMark in $dsMarks) {
        Add-DsRow "C7-case-$($dsMark.Substring($dsMs.Length))-not-kept" (-not $dsKept.Contains($dsMark)) "in a record or the output: $($dsKept.Contains($dsMark))"
        Add-DsRow "C7-control-$($dsMark.Substring($dsMs.Length))-in-transcript" ($dsHeld.Contains($dsMark)) "in a transcript: $($dsHeld.Contains($dsMark))"
    }

    $dsChanged = @(Get-DsChanges $dsBefore $dsAfter)
    $dsOut = @($dsChanged | Where-Object { -not $_.StartsWith("$dsStore\", [System.StringComparison]::OrdinalIgnoreCase) })
    Add-DsRow 'C8-case-only-records-written' ($dsOut.Count -eq 0 -and $dsChanged.Count -gt 0) "$($dsChanged.Count) file(s) changed; outside the records folder: [$($dsOut -join ' | ')]"
    $dsPlant = Join-Path $dsP 'planted.txt'
    [System.IO.File]::WriteAllText($dsPlant, 'x')
    Test-DsEqual 'C8-control-planted-file-found' (Get-DsChanges $dsAfter (Get-DsSnapshot)) $dsPlant
    Remove-Item -LiteralPath $dsPlant

    $dsR15 = Get-DsRecord $dsRun1 $dsS15
    Test-DsEqual 'C10-case-unpriced-counted-by-model' (@($dsR15.total.unpriced | ForEach-Object { "$($_.model) $($_.responses)" }) -join ', ') 'claude-opus-5-5 2, claude-unheard-9 1'
    Test-DsEqual 'C10-case-unpriced-adds-nothing' (Get-DsCost $dsR15) '0.000004'
    Test-DsEqual 'C10-control-known-model-adds-its-cost' "$(Get-DsCost (Get-DsRecord $dsRun1 $dsS16)) unpriced $(@((Get-DsRecord $dsRun1 $dsS16).total.unpriced).Count)" '37.2 unpriced 0'
    Test-DsEqual 'C10-case-long-prompt-rate' (Get-DsCost (Get-DsRecord $dsRun1 $dsS17)) '0.060001'
    $dsPrices = ConvertFrom-Json ([System.IO.File]::ReadAllText($DsPriceFile))
    Add-DsRow 'C10-case-prices-name-source-and-date' ("$($dsPrices.source)" -like 'https://*pricing' -and "$($dsPrices.read)" -match '^\d{4}-\d{2}-\d{2}$' -and $dsR15.ratesRead -eq $dsPrices.read) "source $($dsPrices.source), read $($dsPrices.read), record says $($dsR15.ratesRead)"
    Test-DsEqual 'READ-case-broken-line-counted' "$($dsR15.unreadableLines) $((Get-DsRecord $dsRun1 $dsS1).unreadableLines)" '1 0'

    # ---- the second run: two transcripts gone, one that was never recorded, the fork goes on ----
    $dsGoneFile = Join-Path $dsStore "$dsS14.json"
    $dsNineFile = Join-Path $dsStore "$dsS9.json"
    $dsGoneHash = (Get-FileHash -LiteralPath $dsGoneFile).Hash
    $dsNineHash = (Get-FileHash -LiteralPath $dsNineFile).Hash
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsS14)
    Remove-Item -LiteralPath $dsNine
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsS15 'a15')
    $dsS18 = Get-DsSession 18
    Write-DsTranscript (Get-DsTranscript $dsP $dsS18) @((New-DsUser '2026-03-25T01:00:00.000Z' $dsP))
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsS18)
    Write-DsTranscript $dsTen @((New-DsReply '2026-03-18T03:02:00.000Z' $dsP 's10c' @(1000, 0, 0, 0, 0)))
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsS20)
    Write-DsTranscript (Get-DsTranscript $dsP $dsS21) @((New-DsReply '2026-03-28T01:02:00.000Z' $dsP 's21b' @(1000, 0, 0, 0, 0)))
    $dsRun2 = Invoke-DsReader
    Test-DsEqual 'READ-case-only-changed-sessions-read' $dsRun2.Doc.read 3
    Add-DsRow 'C5-case-that-fork-after-deletion' ($null -eq (Get-DsRecord $dsRun2 $dsS22)) "it has a record: $($null -ne (Get-DsRecord $dsRun2 $dsS22))"
    $dsR = Get-DsRecord $dsRun2 $dsS21
    Test-DsEqual 'C5-case-fork-start-kept-after-deletion' "$($dsR.start) $(@($dsR.days) -join ',') $(@($dsR.modes) -join ',') $(Get-DsCost $dsR)" '2026-03-28T01:00:00.000Z 2026-03-28 default 0.008'
    Test-DsEqual 'READ-case-gone-subagent-file-counted' "$((Get-DsRecord $dsRun2 $dsS15).filesGone) $((Get-DsRecord $dsRun1 $dsS15).filesGone)" '1 0'
    Test-DsEqual 'C5-case-fork-total-after-first-is-deleted' (Get-DsProjectCost $dsRun2 @($dsS9, $dsS10)) '0.448'
    Test-DsEqual 'C9-case-record-unchanged' "$((Get-FileHash -LiteralPath $dsGoneFile).Hash -eq $dsGoneHash) $((Get-FileHash -LiteralPath $dsNineFile).Hash -eq $dsNineHash)" 'True True'
    Test-DsEqual 'C9-case-still-printed' (Get-DsCost (Get-DsRecord $dsRun2 $dsS14)) '0.024'
    Add-DsRow 'C9-control-never-recorded-is-absent' ($null -eq (Get-DsRecord $dsRun2 $dsS18)) 'a session deleted before any run has no record'

    # ---- the third run: every rate doubled, and a later date ----
    $dsNewPrices = Join-Path $script:DsRoot 'prices2.json'
    foreach ($dsRate in @($dsPrices.rates)) { foreach ($dsKind in 'input', 'cacheWrite5m', 'cacheWrite1h', 'cacheRead', 'output') { $dsRate.$dsKind = 2 * [decimal]$dsRate.$dsKind } }
    $dsPrices.read = '2027-01-02'
    [System.IO.File]::WriteAllText($dsNewPrices, (ConvertTo-Json $dsPrices -Depth 6), $DsUtf8)
    $dsRun3 = Invoke-DsReader -DsPrices $dsNewPrices
    $dsR = Get-DsRecord $dsRun3 $dsS1
    Test-DsEqual 'C9-case-priced-again' "$(Get-DsCost $dsR) $($dsR.ratesRead)" '0.096 2027-01-02'
    $dsR = Get-DsRecord $dsRun3 $dsS14
    Test-DsEqual 'C9-case-gone-keeps-cost-and-date' "$(Get-DsCost $dsR) $($dsR.ratesRead) $((Get-FileHash -LiteralPath $dsGoneFile).Hash -eq $dsGoneHash)" "0.024 $((Get-DsRecord $dsRun1 $dsS14).ratesRead) True"

    # ---- bad arguments ----
    $dsBefore = Get-DsSnapshot
    foreach ($dsBad in @(@('project-name', '..\away', $script:DsPhaseList, '', '-Project must be a plain name'), @('no-phases', 'fix', '', '', '-Phases must hold'), @('price-file', 'fix', $script:DsPhaseList, (Join-Path $script:DsRoot 'none.json'), 'cannot be used'))) {
        $dsBadRun = Invoke-DsReader -DsProject $dsBad[1] -DsPhases $dsBad[2] -DsPrices $dsBad[3]
        Add-DsRow "ARGS-case-$($dsBad[0])" ($dsBadRun.Code -eq 2 -and $dsBadRun.Err.Contains($dsBad[4])) "exit $($dsBadRun.Code); $($dsBadRun.Err)"
    }
    Test-DsEqual 'ARGS-case-nothing-written' (Get-DsChanges $dsBefore (Get-DsSnapshot)) @()

    # ---- what is printed beside the records ----
    $dsPrices = ConvertFrom-Json ([System.IO.File]::ReadAllText($DsPriceFile))
    Test-DsEqual 'PRINT-case-rates' "$(Get-DsField $dsRun1.Doc 'rates' 'source') $(Get-DsField $dsRun1.Doc 'rates' 'read')" "$($dsPrices.source) $($dsPrices.read)"
    Test-DsEqual 'PRINT-case-rates-of-another-file' (Get-DsField $dsRun3.Doc 'rates' 'read') '2027-01-02'
    Test-DsEqual 'PRINT-case-heads' (@(Get-DsField $dsRun1.Doc 'heads' '') | Sort-Object) (@((Get-DsEncoded $dsP), (Get-DsEncoded $script:DsTree)) | Sort-Object)
}

# A field of a printed document, '' when it has none.
function Get-DsField {
    param($DsDoc, [string]$DsName, [string]$DsInner)
    $dsfAt = $DsDoc.PSObject.Properties[$DsName]
    if ($null -eq $dsfAt) { return '' }
    if ($DsInner -eq '') { return $dsfAt.Value }
    $dsfIn = $dsfAt.Value.PSObject.Properties[$DsInner]
    if ($null -eq $dsfIn) { return '' }
    return $dsfIn.Value
}

# One line of what a record says of its session's beginning.
function Get-DsBegin {
    param($DsRun, [string]$DsSession)
    $dsbR = Get-DsRecord $DsRun $DsSession
    if ($null -eq $dsbR) { return 'no record' }
    return "$($dsbR.start) $(@($dsbR.days) -join ',') $(Get-DsCost $dsbR)"
}

# Forks whose copy ends on a prompt, in a project folder of their own.
function Invoke-DsForkCases {
    $script:DsProj = Join-Path $script:DsRoot 'forks'
    New-Item -ItemType Directory -Path $script:DsProj -Force | Out-Null
    $dsP = $script:DsProj
    $dsPhase = Get-DsId '1.1'
    $script:DsPhaseList = $dsPhase

    # First, middle, last: the middle holds the first's lines and one prompt never answered. The last
    # is a fork of the middle. The other chain's first session holds only a prompt.
    $dsFirst = Get-DsSession 23; $dsMiddle = Get-DsSession 24; $dsLast = Get-DsSession 25
    $dsOnly = Get-DsSession 26; $dsAfterOnly = Get-DsSession 27
    $dsWhole = Get-DsSession 28; $dsNote = Get-DsSession 29; $dsQuiet = Get-DsSession 30
    $dsHead = @((New-DsUser '2026-04-01T01:00:00.000Z' $dsP), (New-DsReply '2026-04-01T01:01:00.000Z' $dsP 'f1' @(1000, 0, 0, 0, 0)))
    $dsAsked = @(New-DsUser '2026-04-02T01:00:00.000Z' $dsP)
    $dsAlone = @(New-DsUser '2026-04-05T01:00:00.000Z' $dsP)
    $dsBase = @((New-DsUser '2026-04-08T01:00:00.000Z' $dsP), (New-DsReply '2026-04-08T01:01:00.000Z' $dsP 'f5' @(1000, 0, 0, 0, 0)))
    $dsPlan = @(
        @($dsFirst, $dsHead), @($dsMiddle, ($dsHead + $dsAsked)),
        @($dsLast, ($dsHead + $dsAsked + @((New-DsUser '2026-04-04T01:00:00.000Z' $dsP), (New-DsReply '2026-04-04T01:01:00.000Z' $dsP 'f2' @(1000, 0, 0, 0, 0))))),
        @($dsOnly, $dsAlone),
        @($dsAfterOnly, ($dsAlone + @((New-DsUser '2026-04-07T01:00:00.000Z' $dsP), (New-DsReply '2026-04-07T01:01:00.000Z' $dsP 'f3' @(1000, 0, 0, 0, 0))))),
        @($dsWhole, $dsBase),
        @($dsNote, ($dsBase + @((New-DsUser '2026-04-09T01:00:00.000Z' $dsP), (New-DsReply '2026-04-09T01:01:00.000Z' $dsP 'f6' @(0, 0, 0, 0, 0) '<synthetic>')))),
        @($dsQuiet, @($dsAlone + @(New-DsUser '2026-04-10T01:00:00.000Z' $dsP))))
    $dsHour = 1
    foreach ($dsOne in $dsPlan) {
        $dsFile = Get-DsTranscript $dsP $dsOne[0]
        Write-DsTranscript $dsFile $dsOne[1]
        [System.IO.File]::SetCreationTimeUtc($dsFile, [DateTime]::new(2026, 4, 11, $dsHour, 0, 0, [DateTimeKind]::Utc))
        $dsHour++
    }
    $dsWantLast = '2026-04-04T01:00:00.000Z 2026-04-04 0.004'
    $dsWantAfter = '2026-04-07T01:00:00.000Z 2026-04-07 0.004'
    $dsRunA = Invoke-DsReader -DsProject 'forks'
    if ($null -eq $dsRunA.Doc) { throw 'the reader printed no JSON document for the forks' }
    Test-DsEqual 'C5-case-chain-fork-of-a-fork' (Get-DsBegin $dsRunA $dsLast) $dsWantLast
    Test-DsEqual 'C5-case-chain-fork-of-prompts-only' (Get-DsBegin $dsRunA $dsAfterOnly) $dsWantAfter
    Test-DsEqual 'C5-case-chain-only-a-note' (Get-DsBegin $dsRunA $dsNote) 'no record'
    Test-DsEqual 'C5-case-chain-only-prompts-of-its-own' (Get-DsBegin $dsRunA $dsQuiet) 'no record'
    Test-DsEqual 'C5-control-chain-the-sources' "$(Get-DsBegin $dsRunA $dsFirst); $(Get-DsBegin $dsRunA $dsMiddle); $(Get-DsBegin $dsRunA $dsOnly); $(Get-DsBegin $dsRunA $dsWhole)" '2026-04-01T01:00:00.000Z 2026-04-01 0.004; no record; 2026-04-05T01:00:00.000Z 2026-04-05 0; 2026-04-08T01:00:00.000Z 2026-04-08 0.004'

    # The store as the reader's first version left it for both forks and for the note: the start of the
    # copied prompt, and the mark of its own rules (format 1). The transcripts have not moved.
    $dsStore = Join-Path $script:DsHome '.keel\dashboard\sessions\forks'
    $dsSha = [System.Security.Cryptography.SHA256]::Create()
    $dsIds = @($dsPhase, $dsPhase.Split('.')[0] | Sort-Object) -join ','
    $dsOldMark = @('1', [System.IO.File]::ReadAllText($DsPriceFile), $DsZone, $dsIds) -join "`n"
    $dsOldMark = [BitConverter]::ToString($dsSha.ComputeHash($DsUtf8.GetBytes($dsOldMark))).Replace('-', '').ToLowerInvariant().Substring(0, 16)
    $dsStampOf = { param($DsPath) $dsItem = Get-Item -LiteralPath $DsPath; '{0}|{1}|{2}' -f $dsItem.Name, $dsItem.Length, $dsItem.LastWriteTimeUtc.Ticks }
    foreach ($dsOld in @(@($dsLast, '2026-04-02T01:00:00.000Z'), @($dsAfterOnly, '2026-04-05T01:00:00.000Z'), @($dsNote, '2026-04-09T01:00:00.000Z'))) {
        $dsBody = Join-Path $dsStore "$($dsOld[0]).json"
        if (-not (Test-Path -LiteralPath $dsBody)) { [System.IO.File]::Copy((Join-Path $dsStore "$dsWhole.json"), $dsBody) }
        $dsDoc = ConvertFrom-Json ([System.IO.File]::ReadAllText($dsBody))
        $dsDoc.session = $dsOld[0]; $dsDoc.format = 1; $dsDoc.start = $dsOld[1]; $dsDoc.days = @($dsOld[1].Substring(0, 10))
        if ($dsOld[0] -eq $dsNote) { $dsDoc.counted = @() }
        $dsDoc.source.inputs = $dsOldMark
        $dsDoc.source.files = @(& $dsStampOf (Get-DsTranscript $dsP $dsOld[0]))
        [System.IO.File]::WriteAllText($dsBody, (ConvertTo-Json $dsDoc -Depth 9 -Compress), $DsUtf8)
    }
    $dsNoteFile = Join-Path $dsStore "$dsNote.json"
    $dsNoteHash = (Get-FileHash -LiteralPath $dsNoteFile).Hash
    $dsRunB = Invoke-DsReader -DsProject 'forks'
    Test-DsEqual 'C5-case-chain-old-store-read-again' "$(Get-DsBegin $dsRunB $dsLast); $(Get-DsBegin $dsRunB $dsAfterOnly)" "$dsWantLast; $dsWantAfter"
    Test-DsEqual 'C5-case-chain-old-note-not-printed' "$(Get-DsBegin $dsRunB $dsNote); file kept $((Test-Path -LiteralPath $dsNoteFile) -and (Get-FileHash -LiteralPath $dsNoteFile).Hash -eq $dsNoteHash)" 'no record; file kept True'
    Test-DsEqual 'HARNESS-old-store-mark' "$($dsOldMark.Length) $(@($dsRunB.Doc.problems).Count)" '16 0'

    # The middle goes while the first remains, and the session of prompts goes; both forks go on.
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsMiddle)
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsOnly)
    Write-DsTranscript (Get-DsTranscript $dsP $dsLast) @((New-DsReply '2026-04-04T01:02:00.000Z' $dsP 'f7' @(1000, 0, 0, 0, 0)))
    Write-DsTranscript (Get-DsTranscript $dsP $dsAfterOnly) @((New-DsReply '2026-04-07T01:02:00.000Z' $dsP 'f8' @(1000, 0, 0, 0, 0)))
    $dsRunC = Invoke-DsReader -DsProject 'forks'
    Test-DsEqual 'C5-case-chain-middle-gone' (Get-DsBegin $dsRunC $dsLast) ($dsWantLast -replace '0\.004$', '0.008')
    Test-DsEqual 'C5-case-chain-prompts-only-gone' (Get-DsBegin $dsRunC $dsAfterOnly) ($dsWantAfter -replace '0\.004$', '0.008')
    # Then the first goes too.
    Remove-Item -LiteralPath (Get-DsTranscript $dsP $dsFirst)
    Write-DsTranscript (Get-DsTranscript $dsP $dsLast) @((New-DsReply '2026-04-04T01:03:00.000Z' $dsP 'f9' @(1000, 0, 0, 0, 0)))
    $dsRunD = Invoke-DsReader -DsProject 'forks'
    Test-DsEqual 'C5-case-chain-all-gone' (Get-DsBegin $dsRunD $dsLast) ($dsWantLast -replace '0\.004$', '0.012')
}

# Two sessions of one project at the same time, each moving a phase of its own and its lines between the
# other's; then the same two with their commands exchanged.
function Invoke-DsSideCases {
    $dsOneA = Get-DsId '1.1'; $dsOneB = Get-DsId '1.2'
    $script:DsPhaseList = "$dsOneA,$dsOneB"
    $dsLeft = Get-DsSession 31; $dsRight = Get-DsSession 32
    foreach ($dsTurn in @(@('beside', $dsOneA, $dsOneB, 'g'), @('exchanged', $dsOneB, $dsOneA, 'h'))) {
        $script:DsProj = Join-Path $script:DsRoot $dsTurn[0]
        New-Item -ItemType Directory -Path $script:DsProj -Force | Out-Null
        $dsP = $script:DsProj
        # Input tokens at 4 dollars a million: 1,000 then 100,000 on the left, 10,000 then 50,000 on the right.
        $dsMinute = 0
        foreach ($dsOne in @(@($dsLeft, $dsTurn[1], 1000, 100000, 'l'), @($dsRight, $dsTurn[2], 10000, 50000, 'r'))) {
            $dsKey = $dsTurn[3] + $dsOne[4]
            $dsLines = @((New-DsUser "2026-04-20T01:0$($dsMinute):00.000Z" $dsP), (New-DsReply "2026-04-20T01:0$($dsMinute + 2):00.000Z" $dsP "$($dsKey)1" @($dsOne[2], 0, 0, 0, 0)))
            $dsLines += @(New-DsRun "2026-04-20T01:0$($dsMinute + 4):00.000Z" $dsP "$($dsKey)2" "powershell.exe -File keel-state.ps1 set-stage -Phase $($dsOne[1]) -Stage planning" "KEEL: $($dsOne[1]) -> planning")
            $dsLines += New-DsReply "2026-04-20T01:0$($dsMinute + 6):00.000Z" $dsP "$($dsKey)3" @($dsOne[3], 0, 0, 0, 0)
            Write-DsTranscript (Get-DsTranscript $dsP $dsOne[0]) $dsLines
            $dsMinute++
        }
        $dsRun = Invoke-DsReader -DsProject $dsTurn[0]
        $dsSaid = @(foreach ($dsS in $dsLeft, $dsRight) { $dsR = Get-DsRecord $dsRun $dsS; "$(Get-DsShare $dsR) moved $(@($dsR.commands | ForEach-Object { $_.id }) -join ',')" }) -join '; '
        Test-DsEqual $(if ($dsTurn[0] -ceq 'beside') { 'C11-case-each-its-own' } else { 'C11-control-commands-exchanged' }) $dsSaid "$($dsTurn[1])=0.004 project=0.4 moved $($dsTurn[1]); $($dsTurn[2])=0.04 project=0.2 moved $($dsTurn[2])"
    }
}

# ---------------------------------------------------------------------------
# Isolation, then the run
# ---------------------------------------------------------------------------
$DsTempBase = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath()).TrimEnd('\', '/')
$DsRootPath = Join-Path $DsTempBase ('keel-sess-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $DsRootPath -Force | Out-Null
$script:DsRoot = (Get-Item -LiteralPath $DsRootPath).FullName.TrimEnd('\', '/')
if (-not $script:DsRoot.StartsWith("$DsTempBase\", [System.StringComparison]::OrdinalIgnoreCase)) {
    [Console]::Error.WriteLine("test-dashboard-sessions: refusing to run - scratch root '$($script:DsRoot)' does not resolve inside '$DsTempBase'.")
    exit 1
}
$script:DsHome = Join-Path $script:DsRoot 'home'
$script:DsProj = Join-Path $script:DsRoot 'proj'
$script:DsTree = Join-Path $script:DsRoot 'side-tree'
$script:DsSibling = Join-Path $script:DsRoot 'proj-other'
$script:DsPhaseList = ''
foreach ($DsMake in $script:DsHome, $script:DsProj, (Join-Path $script:DsProj 'sub'), $script:DsSibling) { New-Item -ItemType Directory -Path $DsMake -Force | Out-Null }

foreach ($DsVar in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'GIT_*' })) { Remove-Item -LiteralPath "Env:$($DsVar.Name)" }
$DsGitGlobal = Join-Path $script:DsRoot 'gitglobal'
[System.IO.File]::WriteAllText($DsGitGlobal, "[user]`n`tname = fixture`n`temail = fixture@example.invalid`n[gc]`n`tauto = 0`n[maintenance]`n`tauto = false`n", $DsUtf8)
$env:GIT_CONFIG_GLOBAL = $DsGitGlobal
$env:GIT_CONFIG_NOSYSTEM = '1'
$env:HOME = $script:DsRoot

# One child fills the module analysis cache and waits for it to be saved whole, or each later child
# start costs about 24 seconds on GitHub's runner.
$env:PSModuleAnalysisCachePath = Join-Path $script:DsRoot 'mac\ModuleAnalysisCache'
New-Item -ItemType Directory -Path (Split-Path -Parent $env:PSModuleAnalysisCachePath) -Force | Out-Null
& (Join-Path $PSHOME 'powershell.exe') -NoProfile -Command 'Get-Command Missing-CommandXyz -ErrorAction SilentlyContinue | Out-Null; ConvertTo-Json @{a=1} | Out-Null; Get-FileHash -Path $PSHOME\powershell.exe | Out-Null; Start-Sleep -Seconds 15' | Out-Null

$DsFailed = 0
$DsAbort = ''
try {
    try { Invoke-DsCases; Invoke-DsForkCases; Invoke-DsSideCases }
    catch { $DsAbort = $_.Exception.Message + ' (at line ' + $_.InvocationInfo.ScriptLineNumber + ')' }

    Write-Output ''
    Write-Output "== session reader: $DsReader"
    foreach ($DsRow in @($script:DsRows)) {
        if (-not $DsRow.Ok) { $DsFailed++ }
        if ($List -or -not $DsRow.Ok) { Write-Output ("  {0}  {1,-48} {2}" -f $(if ($DsRow.Ok) { 'PASS' } else { 'FAIL' }), $DsRow.Name, $DsRow.Why) }
    }
    if ($DsAbort) {
        # A step that failed stops the run; it is a failure, never a short green list.
        $DsFailed++
        Write-Output "  FAIL  fixture step: $DsAbort"
    }
}
finally {
    if (Test-Path -LiteralPath $script:DsRoot) {
        try { Remove-Item -LiteralPath $script:DsRoot -Recurse -Force -ErrorAction Stop } catch { }
    }
}

Write-Output ''
Write-Output ("test-dashboard-sessions: {0} case(s), {1} failure(s)." -f @($script:DsRows).Count, $DsFailed)
if ($DsFailed -gt 0) { exit 1 }
exit 0
