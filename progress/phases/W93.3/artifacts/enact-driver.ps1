# W93.3 enact driver. Runs ONE enact step per call, reading every text from the marked blocks of
# record/W93/W93.3-judgement.md, and calls the keel-state wrapper in-process, so a text holding a
# dollar sign or a quote reaches the wrapper intact with no shell quoting.
#
#   -Step file     -Id <old id>              file the re-filing; prints the new id
#   -Step preview  -Id <old id> -NewId <id>  save the push preview and compare it with the blocks
#   -Step push     -Id <old id> -NewId <id>  push the new signal to yasinkkhan/keel, only when it is
#                                            this phase's unpushed re-filing of -Id with a passing
#                                            preview saved in -PreviewDir
#   -Step resolve  -Id <old id> -NewId <id>  resolve the old record REFILED (with -CloseIssue,
#                                            except S0173, which holds no issue)
#   -Step target                             check the 30 and the re-filings, then switch the
#                                            destination to yasinkkhan/keel
#
#   -PreviewDir <folder>  where preview saves push-preview-<id>.txt (default: this folder)
#   -NoClose              scratch tests only: resolve without -CloseIssue. No enact step uses it.
#
# Exit 0 when the step's wrapper call exits 0 (and, for preview, the comparison passes); otherwise
# the wrapper's code, or 3 for a failed comparison, 4 for a resolve whose outward half did not
# finish, 5 for a refused target check, or 2 for a refused argument.
param(
    [Parameter(Mandatory = $true)][ValidateSet('file', 'preview', 'push', 'resolve', 'target')][string]$Step,
    [string]$Id = '',
    [string]$NewId = '',
    [string]$PreviewDir = '',
    [switch]$NoClose
)
$ErrorActionPreference = 'Stop'

$ArtDir   = $PSScriptRoot
$RepoDir  = (Resolve-Path (Join-Path $ArtDir '..\..\..\..')).Path
$Doc      = Join-Path $RepoDir 'record\W93\W93.3-judgement.md'
$Wrapper  = Join-Path $RepoDir 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
$Target   = 'yasinkkhan/keel'
$PhaseId  = 'W93.3'
$Refiled  = @('S0139', 'S0140', 'S0141', 'S0144', 'S0161', 'S0162', 'S0163', 'S0164', 'S0165', 'S0166',
              'S0169', 'S0170', 'S0171', 'S0172', 'S0173')
$NoIssue  = @('S0173')
$All30    = @('S0076', 'S0084', 'S0094', 'S0097', 'S0100', 'S0102', 'S0109', 'S0110', 'S0119', 'S0130',
              'S0134', 'S0135', 'S0136', 'S0137', 'S0138') + $Refiled
if ([string]::IsNullOrWhiteSpace($PreviewDir)) { $PreviewDir = $ArtDir }

function Stop-Driver { param([int]$Code, [string]$Message) [Console]::Error.WriteLine("DRIVER: $Message"); exit $Code }

# --- read the document's blocks ---------------------------------------------------------------
$raw = [System.IO.File]::ReadAllText($Doc, [System.Text.Encoding]::UTF8) -replace "`r`n", "`n"
$texts = @{}
$pattern = '(?s)<!-- text (S\d{4}) (title|detail|evidence|resolution) -->\n```\n(.*?)\n```\n'
foreach ($m in [regex]::Matches($raw, $pattern)) {
    $key = $m.Groups[1].Value + '.' + $m.Groups[2].Value
    if ($texts.ContainsKey($key)) { Stop-Driver 2 "block $key appears twice" }
    $texts[$key] = $m.Groups[3].Value
}
$kinds = @{}
foreach ($m in [regex]::Matches($raw, '(?m)^### (S\d{4})\n\nKind: (\w[\w-]*)$')) { $kinds[$m.Groups[1].Value] = $m.Groups[2].Value }
foreach ($s in $Refiled) {
    foreach ($f in @('title', 'detail', 'evidence', 'resolution')) {
        if (-not $texts.ContainsKey("$s.$f")) { Stop-Driver 2 "block $s.$f is missing" }
    }
    if (-not $kinds.ContainsKey($s)) { Stop-Driver 2 "kind for $s is missing" }
}
if ($texts.Count -ne (4 * $Refiled.Count)) { Stop-Driver 2 "expected $(4 * $Refiled.Count) blocks, found $($texts.Count)" }

function Invoke-Wrapper {
    param([string]$Verb, [hashtable]$Named)
    Push-Location -LiteralPath $RepoDir
    $prior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $global:LASTEXITCODE = 0
        $out = @(& $Wrapper $Verb @Named 2>&1 | ForEach-Object { "$_" })
        $code = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $prior; Pop-Location }
    return [pscustomobject]@{ Out = $out; Code = $code }
}
function Get-Flat { param([string]$Text) return (($Text -replace '\s+', ' ').Trim()) }
function Get-UrlRepo {
    param([string]$Url)
    if ($Url -match '^https://github\.com/([^/]+/[^/]+)/issues/\d+$') { return $Matches[1] }
    return ''
}

if ($Step -ne 'target') {
    if ($Id -notmatch '^S\d{4}$') { Stop-Driver 2 "-Id '$Id' is not a signal id" }
    if ($Refiled -notcontains $Id) { Stop-Driver 2 "-Id $Id is not one of this phase's 15" }
    if ($Step -ne 'file' -and $NewId -notmatch '^S\d{4}$') { Stop-Driver 2 "-NewId is required for $Step" }
}

switch ($Step) {
    'file' {
        $r = Invoke-Wrapper 'signal' @{ Kind = $kinds[$Id]; Phase = $PhaseId; Title = $texts["$Id.title"];
                                       Detail = $texts["$Id.detail"]; Evidence = $texts["$Id.evidence"] }
        $filed = ($r.Out -join "`n") -match 'Filed signal (S\d{4})'
        if ($filed) { Write-Output "DRIVER: $Id re-filed as $($Matches[1])" }
    }
    'preview' {
        $r = Invoke-Wrapper 'signals-push' @{ Id = $NewId; Repo = $Target }
        if (-not (Test-Path -LiteralPath $PreviewDir)) { Stop-Driver 2 "-PreviewDir '$PreviewDir' does not exist" }
        $previewFile = Join-Path $PreviewDir "push-preview-$NewId.txt"
        [System.IO.File]::WriteAllText($previewFile, (($r.Out -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
        $all = Get-Flat ($r.Out -join "`n")
        $problems = @()
        if ($all.IndexOf((Get-Flat ("TITLE: [signal:" + $kinds[$Id] + "] " + $texts["$Id.title"])), [StringComparison]::Ordinal) -lt 0) { $problems += 'title' }
        if ($all.IndexOf((Get-Flat $texts["$Id.detail"]), [StringComparison]::Ordinal) -lt 0) { $problems += 'detail' }
        if ($all.IndexOf((Get-Flat $texts["$Id.evidence"]), [StringComparison]::Ordinal) -lt 0) { $problems += 'evidence' }
        if (-not ($r.Out | Where-Object { $_ -match '^\s*FINDINGS: 0\s*$' })) { $problems += 'FINDINGS is not 0' }
        if ($r.Out | Where-Object { $_ -match '^\s*FINDINGS: [1-9]' }) { $problems += 'a FINDINGS line holds findings' }
        $r.Out | ForEach-Object { Write-Output $_ }
        Write-Output "DRIVER: preview saved to $previewFile"
        if ($r.Code -ne 0) { Stop-Driver $r.Code "signals-push preview exited $($r.Code)" }
        if ($problems.Count -gt 0) { Stop-Driver 3 ("preview does not match the approved text: " + ($problems -join ', ') + '. STOP.') }
        Write-Output "DRIVER: preview MATCHES the approved title, detail and evidence; FINDINGS: 0."
        exit 0
    }
    'push' {
        # -NewId must be this phase's re-filing of -Id, still unpushed, with a passing preview saved:
        # a mistyped -NewId naming another open signal would otherwise be published.
        $newPath = Join-Path (Join-Path (Join-Path $env:USERPROFILE '.keel') 'signals') "$NewId.json"
        if (-not (Test-Path -LiteralPath $newPath)) { Stop-Driver 2 "-NewId $NewId has no record" }
        $newRec = Get-Content -LiteralPath $newPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -eq $newRec) { Stop-Driver 2 "-NewId $NewId is unreadable" }
        $pushProblems = @()
        if ([string]$newRec.phase -ne $PhaseId) { $pushProblems += "its phase is '$($newRec.phase)', not $PhaseId" }
        if ([string]$newRec.project -ne 'keel') { $pushProblems += "its project is '$($newRec.project)', not keel" }
        if ([string]$newRec.state -ne 'OPEN') { $pushProblems += "it is $($newRec.state), not OPEN" }
        $newIssue = $newRec.PSObject.Properties['issue']
        if ($null -ne $newIssue -and $null -ne $newIssue.Value -and "$($newIssue.Value)" -ne '') { $pushProblems += "it already holds issue #$($newIssue.Value)" }
        $newTitle = $newRec.PSObject.Properties['title']
        if ($null -eq $newTitle -or [string]$newTitle.Value -cne $texts["$Id.title"]) { $pushProblems += "its title is not the approved title of $Id" }
        $savedPreview = Join-Path $PreviewDir "push-preview-$NewId.txt"
        if (-not (Test-Path -LiteralPath $savedPreview)) { $pushProblems += "no saved preview $savedPreview" }
        else {
            $saved = Get-Flat ([System.IO.File]::ReadAllText($savedPreview, [System.Text.Encoding]::UTF8))
            foreach ($f in @('detail', 'evidence')) {
                if ($saved.IndexOf((Get-Flat $texts["$Id.$f"]), [StringComparison]::Ordinal) -lt 0) { $pushProblems += "the saved preview does not hold the approved $f" }
            }
            if ($saved.IndexOf('FINDINGS: 0', [StringComparison]::Ordinal) -lt 0) { $pushProblems += 'the saved preview has no FINDINGS: 0' }
        }
        if ($pushProblems.Count -gt 0) { Stop-Driver 2 ("push refused for $NewId as the re-filing of ${Id}: " + ($pushProblems -join '; ') + '. Nothing was sent.') }
        $r = Invoke-Wrapper 'signals-push' @{ Id = $NewId; Repo = $Target; Apply = $true }
    }
    'resolve' {
        $named = @{ Id = $Id; As = 'REFILED'; Into = $NewId; Detail = $texts["$Id.resolution"] }
        if (($NoIssue -notcontains $Id) -and -not $NoClose) { $named['CloseIssue'] = $true }
        $r = Invoke-Wrapper 'resolve-signal' $named
        $r.Out | ForEach-Object { Write-Output $_ }
        Write-Output "DRIVER: step resolve $Id $NewId - wrapper exit $($r.Code)"
        if ($r.Code -ne 0) { exit $r.Code }
        # Read the wrapper's own issue lines only: a resolution text echoed back can hold the same
        # words (S0144's does), so the match is anchored at the start of a line.
        $notDone = @($r.Out | Where-Object { $_ -match '^\s*(KEEL:\s+)?Issue #\d+ NOT (closed|commented)' })
        if ($notDone.Count -gt 0) {
            Stop-Driver 4 "the resolution is recorded but its issue was NOT commented on or closed (see above). STOP."
        }
        if ($named.ContainsKey('CloseIssue')) {
            $closed = @($r.Out | Where-Object { $_ -match '^\s*(KEEL:\s+)?Closed issue #\d+ on ' })
            if ($closed.Count -ne 1) {
                Stop-Driver 4 "-CloseIssue was given but no 'Closed issue #<n> on <repo>' line came back (see above). STOP."
            }
        }
        exit 0
    }
    'target' {
        $sigDir = Join-Path (Join-Path $env:USERPROFILE '.keel') 'signals'
        $refusals = @()
        foreach ($s in $All30) {
            $p = Join-Path $sigDir "$s.json"
            if (-not (Test-Path -LiteralPath $p)) { $refusals += "$s has no record"; continue }
            $rec = Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -eq $rec) { $refusals += "$s is unreadable"; continue }
            if ([string]$rec.state -eq 'OPEN') { $refusals += "$s is still OPEN" }
        }
        $filedHere = 0
        foreach ($f in @(Get-ChildItem -LiteralPath $sigDir -Filter 'S*.json')) {
            $rec = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -eq $rec) { continue }
            $ph = [string]$rec.phase
            if ($ph -ne 'W93.2' -and $ph -ne 'W93.3') { continue }
            if ([string]$rec.project -ne 'keel') { continue }
            $filedHere++
            if ([string]$rec.state -ne 'OPEN') { continue }
            $issueProp = $rec.PSObject.Properties['issue']
            $urlProp   = $rec.PSObject.Properties['issueUrl']
            $hasIssue  = ($null -ne $issueProp) -and ($null -ne $issueProp.Value) -and ("$($issueProp.Value)" -ne '')
            $urlRepo   = if ($null -ne $urlProp -and $null -ne $urlProp.Value) { Get-UrlRepo ([string]$urlProp.Value) } else { '' }
            if (-not $hasIssue) { $refusals += "$($rec.id) (phase $ph) holds no issue" }
            elseif ($urlRepo -cne $Target) { $refusals += "$($rec.id) (phase $ph) holds an issue on '$urlRepo', not $Target" }
        }
        if ($filedHere -eq 0) { $refusals += 'no record has phase W93.2 or W93.3, so the issue check would check nothing' }
        Write-Output "DRIVER: target check read the 30 ids and $filedHere record(s) of phase W93.2 or W93.3."
        if ($refusals.Count -gt 0) {
            $refusals | ForEach-Object { Write-Output "DRIVER: REFUSED - $_" }
            Stop-Driver 5 "target check refused ($($refusals.Count) reason(s)); the destination was not changed."
        }
        $r = Invoke-Wrapper 'signals-target' @{ Repo = $Target }
    }
}
$r.Out | ForEach-Object { Write-Output $_ }
Write-Output "DRIVER: step $Step $Id $NewId - wrapper exit $($r.Code)"
exit $r.Code
