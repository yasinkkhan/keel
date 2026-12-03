# W93.2 enact driver. Runs ONE enact step per call, reading every text from the marked blocks of
# record/W93/W93.2-judgement.md, and calls the keel-state wrapper in-process, so a text holding a
# dollar sign or a quote reaches the wrapper intact with no shell quoting.
#
#   -Step naming   [-AllowName]              allow the project's name in reports, or do nothing
#   -Step file     -Id <old id>              file the re-filing; prints the new id
#   -Step preview  -Id <old id> -NewId <id>  save the push preview and compare it with the blocks
#   -Step push     -Id <old id> -NewId <id>  push the new signal to yasinkkhan/keel
#   -Step resolve  -Id <old id> [-NewId <id>] resolve the old record with -CloseIssue
#
# Exit 0 when the step's wrapper call exits 0 (and, for preview, the comparison passes); otherwise
# the wrapper's code, or 3 for a failed comparison, or 2 for a refused argument.
param(
    [Parameter(Mandatory = $true)][ValidateSet('naming', 'file', 'preview', 'push', 'resolve')][string]$Step,
    [string]$Id = '',
    [string]$NewId = '',
    [switch]$AllowName
)
$ErrorActionPreference = 'Stop'

$ArtDir   = $PSScriptRoot
$RepoDir  = (Resolve-Path (Join-Path $ArtDir '..\..\..\..')).Path
$Doc      = Join-Path $RepoDir 'record\W93\W93.2-judgement.md'
$Wrapper  = Join-Path $RepoDir 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
$Target   = 'yasinkkhan/keel'
$Refiled  = @('S0076', 'S0084', 'S0094', 'S0097', 'S0100', 'S0102', 'S0109', 'S0110', 'S0119', 'S0130', 'S0134', 'S0135', 'S0136', 'S0138')
$Rejected = @('S0137')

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
if (-not $texts.ContainsKey('S0137.resolution')) { Stop-Driver 2 'block S0137.resolution is missing' }
if ($texts.Count -ne (4 * $Refiled.Count + 1)) { Stop-Driver 2 "expected $(4 * $Refiled.Count + 1) blocks, found $($texts.Count)" }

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

if ($Step -ne 'naming') {
    if ($Id -notmatch '^S\d{4}$') { Stop-Driver 2 "-Id '$Id' is not a signal id" }
    if (($Refiled -notcontains $Id) -and ($Rejected -notcontains $Id)) { Stop-Driver 2 "-Id $Id is not one of this phase's 15" }
    if ($Step -ne 'resolve' -and $Step -ne 'file' -and $NewId -notmatch '^S\d{4}$') { Stop-Driver 2 "-NewId is required for $Step" }
    if ($Step -ne 'resolve' -and $Rejected -contains $Id) { Stop-Driver 2 "$Id is resolved REJECTED and has no re-filing" }
}

switch ($Step) {
    'naming' {
        if (-not $AllowName) { Write-Output 'DRIVER: naming answer keeps the code; nothing run.'; exit 0 }
        $r = Invoke-Wrapper 'signals-name' @{ Project = 'keel'; Allow = $true }
    }
    'file' {
        $r = Invoke-Wrapper 'signal' @{ Kind = $kinds[$Id]; Phase = 'W93.2'; Title = $texts["$Id.title"];
                                       Detail = $texts["$Id.detail"]; Evidence = $texts["$Id.evidence"] }
        $filed = ($r.Out -join "`n") -match 'Filed signal (S\d{4})'
        if ($filed) { Write-Output "DRIVER: $Id re-filed as $($Matches[1])" }
    }
    'preview' {
        $r = Invoke-Wrapper 'signals-push' @{ Id = $NewId; Repo = $Target }
        $previewFile = Join-Path $ArtDir "push-preview-$NewId.txt"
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
        $r = Invoke-Wrapper 'signals-push' @{ Id = $NewId; Repo = $Target; Apply = $true }
    }
    'resolve' {
        if ($Rejected -contains $Id) {
            $r = Invoke-Wrapper 'resolve-signal' @{ Id = $Id; As = 'REJECTED'; Detail = $texts["$Id.resolution"]; CloseIssue = $true }
        }
        else {
            if ($NewId -notmatch '^S\d{4}$') { Stop-Driver 2 "-NewId is required to resolve $Id as REFILED" }
            $r = Invoke-Wrapper 'resolve-signal' @{ Id = $Id; As = 'REFILED'; Into = $NewId; Detail = $texts["$Id.resolution"]; CloseIssue = $true }
        }
    }
}
$r.Out | ForEach-Object { Write-Output $_ }
Write-Output "DRIVER: step $Step $Id $NewId - wrapper exit $($r.Code)"
exit $r.Code
