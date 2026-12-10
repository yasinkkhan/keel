<#
    test-ordered-plan.ps1 - the suite for the order between workstreams: 'order' on workstreams and
    on placed phases, the 'order' verb, needs on whole workstreams, the walk 'status' names next by,
    'tree's positions, and the same in a project that shares its progress through its repo; and for
    goals reworded with 'revise-goal'.

    Each simulated machine is passed to every keel as the machine code its scratch home holds, in
    place of a computer name, so a keel from before machine codes and this one recognise the same
    machine in a project that shares its progress (Get-HomeCode); test-shared-progress.ps1 is the
    suite for what a machine is named by.

    Runs in a scratch home ONLY. USERPROFILE and COMPUTERNAME are set for every wrapper call; HOME
    and GIT_CONFIG_GLOBAL point at an empty scratch file and GIT_CONFIG_NOSYSTEM is set, so no real
    git identity is read; KEEL_OUTWARD is 'block' throughout, except for the three REPORT-remote
    calls, which set it to 'allow' for their own call alone once the fixture's origin is shown to be
    a bare repository inside the scratch home. The suite refuses to start (exit 90)
    unless its scratch home resolves inside %TEMP%, and after the run the real state home must hold
    no project of this run.

    Groups, each case paired with a control that must print differently:
      WALK     an ordered workstream with no phases is 'plan W<n>', one with every phase finished
               'close W<n>'; two workstreams at one run order are named by the order, with no
               ambiguity warning; a placed phase runs at its own position, then the workstreams in
               order, then 'close', then the next; a workstream need holds it; an unplaced workstream
               is warned about and never named; tree prints positions. Controls: the same fixture
               with no order prints what the baseline wrapper prints, and today's line.
      VERB     'order' with no arguments, ordered and not; every placing call leaves the orders of
               unfinished items distinct; -Before rewrites one record; -Set's refusals and its
               omitted-placed refusal; add-workstream's place beside its epic; workstream -Needs and
               its refusals; an epic moved as a block.
      SHARED   a bare remote and two clones, two people (and a third who owns nothing): the new keys
               and only them; a shared order, a need with no file and a cycle through a workstream's
               needs after a merge, each with a control; next, others and unowned by the walk; the
               warning when a keel older than this one drops a key or makes a hand-over; any person
               places work, while a phase keeps its owner.
      KIND     planning and re-planning as phases: the record's Case 1 (a re-plan holds its workstream in
               a project with no order, writing nothing to the held phase), Case 2 and Case 4 line for
               line, what add-workstream creates (W<n>.0, -Express, -Kind planning, a project's first
               workstream, an epic first), tree's kinds, and in a shared project the kind fields, a
               planning phase's owner, a close-out owned by W<n>.0's owner, two open re-plans after a
               merge, and an older keel dropping a kind. Each beside a control.
      GOAL     'revise-goal' rewords a goal and keeps each replaced wording with its reason and date,
               read from status -Json; tree prints the current wording and '(reworded <date>)'; each
               refusal (90, 95, 98) leaves state.json's bytes unchanged beside a success on the same
               goal; a project that never rewords a goal prints and stores what the older keel does;
               in a shared project a goal file carries revisions only when held, and status, never
               tree, warns when an older keel drops them. Controls run the older keel of -GoalOldRef.
      PLANNED  a needed workstream's planning phase, and the phases created while it is undelivered,
               raise no revised-need warning on a workstream need or a phase need; a phase created
               before it existed or after it was delivered still does, and so does one in a
               workstream with no planning phase; each row's timing is read from the state file. The
               document of an epic above a phase's workstream, at any depth, is not named by the
               verify binding, while another epic's is. Controls: the baseline wrapper's warning, and
               the binding's moved count.
      END      a concluded ordered project, holding a phase due in the past and one waiting past its
               review date, prints CONCLUDED as its second line and no next:, OVERDUE: or CHASE:
               line, and one whose walk would name a derived item ('plan W1') prints no next:.
               Controls: before concluding the walk names W1.0; after -Reopen every line prints
               again, 'next: plan W1' included.
      HOOK     scripts/keel-session-start.ps1 beside the wrapper prints nothing for a clean ordered
               project, and the unplaced warning when there is one. status -Actionable prints
               nothing on a clean project, no next: line for a scope holding the words an old
               token filter matched, and a stale handoff with its STALE line (control: nothing
               while it is current); the hook forwards exactly what it prints and holds no -cmatch.
      REPOS    in a project kept on this machine, revise-phase -Repos none stores an empty list of
               repos and the phase's implement gate takes an act log with no patch (control: a
               phase still declaring the repo, with the same act log, is refused at 96 naming its
               patch); in a project that declares a repo named none, -Repos none stores ['none'].
      REPORT   status -Report agrees with status -Actionable, plain status and status -Json on
               eleven fixtures (no phases, unordered with every hold, ordered with an unplaced
               workstream, a tie, git with an origin, and five fixtures of the groups above, the
               shared one among them): entries and their kinds and ids (read here by tokens, not by
               the wrapper's pattern), the state, every unfinished phase's next or reasons, and next,
               others and unowned. Each reason kind on a phase built to carry it; the fallback reason
               never fires; the three refusals; the remote read once by plain status, never by
               -Report and once by -Report -Remote, by GIT_TRACE; a gate artifact accepted in the
               reported folder of a project kept here. Controls: a report altered in one part (an
               entry, its ids, an unfinished phase, next, others, unowned) is caught by name, and an
               unaltered one re-serialised is not; a need met clears its reason. Not covered: a
               merge clash on next and the shared folders, which test-shared-progress.ps1 covers.
      LIST     list -Json carries five projects (kept here, quarantined, concluded, shared, root
               deleted) with each field as set up, and status -Report agrees on each whose root
               exists. Control: plain list on the same home is not JSON and names the same five.

    Fixtures: a fixture's first add-workstream is made by the -OldRef keel unless it is made fresh, so
    that a project with no order exists to test (this wrapper orders a project at its first
    workstream); the KIND rows that test that rule use fresh fixtures.

    Modes, human-invoked and not on the push path:
      -AgainstWrapper <path>  every row against that wrapper copy, which must sit in a copy of the
                              repo's layout (its plugin folder and scripts/), as git archive makes.
      -RealProjects           read only: for every project under the real %USERPROFILE%\.keel\projects,
                              matched by name both ways with the folders found by their keel.json,
                              status -Path and tree -Path with the baseline wrapper and this one: exit
                              codes, lines and state.json SHA-256 before and after. Positive control: a
                              scratch project before and after one 'order -Set'.
    -BaseRef <rev> (default HEAD) is the wrapper the controls compare with; once this change is
    committed that compares the wrapper with itself, which the rows say, and every control also
    asserts today's line by its text. -OldRef <rev> (default v0.85.0) is a keel that predates the
    order, for the warning about a dropped key and for each fixture's first workstream; the suite refuses at
    90 if it knows 'order'. -GoalOldRef <rev> (default v0.87.0) is a keel that predates 'revise-goal',
    for GOAL's controls and its older writes; the suite refuses at 90 if it knows 'revise-goal'.

    Summary line, parsed by check-suite-docs.ps1 (a declared coupling):
      test-ordered-plan: <n> case(s), <n> failure(s)
    Exit codes: 0 no failures; 1 failures; 5 a breach of the real state home; 6 the harness failed;
    90 refused to start. Windows PowerShell 5.1, ASCII only.
#>

param(
    [string]$AgainstWrapper = '',
    [string]$BaseRef = 'HEAD',
    [string]$OldRef = 'v0.85.0',
    [string]$GoalOldRef = 'v0.87.0',
    [switch]$RealProjects,
    [switch]$Keep
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

# A child powershell.exe analyses every module again when it starts unless the module analysis
# cache it reads was saved whole, and a child that exits soon after its lookups saves none or
# only part of it: about 24 seconds a start on GitHub's runner, which lists 264 modules. So once
# per cache path, before any other child reads it, one child runs a few lookups and then waits
# 15 seconds, which saves the cache whole. Call it just after pointing
# $env:PSModuleAnalysisCachePath into the scratch root; it creates the cache file's folder first.
$script:ModuleCacheWarmed = ''
function Initialize-ScratchModuleCache {
    if ($script:ModuleCacheWarmed -eq $env:PSModuleAnalysisCachePath) { return }
    $script:ModuleCacheWarmed = $env:PSModuleAnalysisCachePath
    New-Item -ItemType Directory -Path (Split-Path -Parent $env:PSModuleAnalysisCachePath) -Force | Out-Null
    & (Join-Path $PSHOME 'powershell.exe') -NoProfile -Command 'Get-Command Missing-CommandXyz -ErrorAction SilentlyContinue | Out-Null; ConvertTo-Json @{a=1} | Out-Null; Get-FileHash -Path $PSHOME\powershell.exe | Out-Null; Start-Sleep -Seconds 15' | Out-Null
}

$nl = [string][char]10

function Stop-Suite {
    param([int]$Code, [string]$Message)
    [Console]::Error.WriteLine("test-ordered-plan: $Message")
    exit $Code
}

# ------------------------------------------------------------- the fence --
if ([string]::IsNullOrWhiteSpace($env:TEMP)) { Stop-Suite 90 'TEMP is not set, so the fence cannot be checked.' }
$tempFull = [System.IO.Path]::GetFullPath($env:TEMP).TrimEnd('\', '/')
$runTag = [guid]::NewGuid().ToString('N').Substring(0, 8)
$scratch = [System.IO.Path]::GetFullPath((Join-Path $tempFull ('keel-op-' + $runTag))).TrimEnd('\', '/')
if (-not $scratch.StartsWith($tempFull + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    Stop-Suite 90 'Refusing to run: the scratch home does not resolve inside the temp directory.'
}
if (Test-Path -LiteralPath $scratch) { Stop-Suite 90 'Refusing to run: the scratch home already exists.' }
New-Item -ItemType Directory -Path $scratch | Out-Null

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$wrapperRel = 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
$wtWrapper = Join-Path $repoRoot $wrapperRel
if (-not (Test-Path -LiteralPath $wtWrapper)) { Stop-Suite 90 'The working-tree wrapper was not found under plugins/.' }
$utWrapper = $wtWrapper
if ($AgainstWrapper) {
    if (-not (Test-Path -LiteralPath $AgainstWrapper)) { Stop-Suite 90 '-AgainstWrapper names no file.' }
    $utWrapper = (Resolve-Path -LiteralPath $AgainstWrapper).Path
}
# The session-start hook that sits beside the wrapper under test, in the same repo layout.
$utRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $utWrapper)))))
$utHook = Join-Path $utRoot 'scripts\keel-session-start.ps1'

$realEnv = @{}
foreach ($evName in @('USERPROFILE', 'COMPUTERNAME', 'HOME', 'GIT_CONFIG_GLOBAL', 'GIT_CONFIG_NOSYSTEM', 'KEEL_OUTWARD')) {
    $realEnv[$evName] = [Environment]::GetEnvironmentVariable($evName, 'Process')
}
$realStateHome = Join-Path (Join-Path $realEnv['USERPROFILE'] '.keel') 'projects'
$realProjectsBefore = @()
if (Test-Path -LiteralPath $realStateHome) { $realProjectsBefore = @(Get-ChildItem -LiteralPath $realStateHome -Directory | ForEach-Object { $_.Name }) }

$gitEmpty = Join-Path $scratch 'gitconfig-empty'
[System.IO.File]::WriteAllText($gitEmpty, '')
$env:HOME = $scratch
$env:GIT_CONFIG_GLOBAL = $gitEmpty
$env:GIT_CONFIG_NOSYSTEM = '1'
$env:KEEL_OUTWARD = 'block'

# ------------------------------------------------------------ results --
$script:CaseCount = 0
$script:FailCount = 0
$script:Added = @{}
function Add-Case {
    param([string]$CaseName, [bool]$Ok, [string]$Info)
    $script:CaseCount++
    $script:Added[$CaseName] = $true
    if ($Ok) { Write-Output "PASS  $CaseName - $Info" }
    else { $script:FailCount++; Write-Output "FAIL  $CaseName - $Info" }
}
function Set-RowsFailed {
    # A case whose setup was refused fails each of its rows not yet scored, with the reason, so a
    # wrapper without the feature scores failures instead of stopping the run.
    param([string[]]$FrNames, $FrError)
    $frMsg = if ($FrError -is [System.Management.Automation.ErrorRecord]) { $FrError.Exception.Message } else { [string]$FrError }
    foreach ($frN in $FrNames) { if (-not $script:Added.ContainsKey($frN)) { Add-Case $frN $false "setup or run failed: $frMsg" } }
}

# ------------------------------------------------------------ helpers --
function Get-Sha {
    param([byte[]]$ShaBytes)
    $shaAlg = [System.Security.Cryptography.SHA256]::Create()
    try { return (-join ($shaAlg.ComputeHash($ShaBytes) | ForEach-Object { $_.ToString('x2') })) }
    finally { $shaAlg.Dispose() }
}

function Invoke-K {
    # One wrapper call in its own powershell.exe, as one machine.
    param([string]$KHome, [string]$KMachine, [string[]]$KArgs, [string]$KWrapper = '')
    if (-not $KWrapper) { $KWrapper = $utWrapper }
    # With the user folder moved, a child's module analysis cache goes to this file in the scratch root.
    $env:PSModuleAnalysisCachePath = Join-Path $scratch 'ModuleAnalysisCache'
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $KHome
    $env:COMPUTERNAME = $KMachine
    $kPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = -1
    $kRaw = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $KWrapper @KArgs 2>&1
    $kCode = $LASTEXITCODE
    $ErrorActionPreference = $kPrior
    $kOut = New-Object System.Collections.Generic.List[string]
    $kErr = New-Object System.Collections.Generic.List[string]
    foreach ($kLine in @($kRaw)) {
        if ($kLine -is [System.Management.Automation.ErrorRecord]) { $kErr.Add($kLine.Exception.Message) } else { $kOut.Add("$kLine") }
    }
    return [pscustomobject]@{ Code = $kCode; Out = ($kOut -join $nl); Err = ($kErr -join $nl); Lines = $kOut.ToArray() }
}

function Invoke-G {
    param([string]$GDir, [string[]]$GArgs)
    $gPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = -1
    $gRaw = & git -C $GDir @GArgs 2>&1
    $gCode = $LASTEXITCODE
    $ErrorActionPreference = $gPrior
    $gText = (@($gRaw) | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) -join $nl
    return [pscustomobject]@{ Code = $gCode; Out = $gText }
}
function Assert-G {
    param([string]$GDir, [string[]]$GArgs)
    $agRes = Invoke-G $GDir $GArgs
    if ($agRes.Code -ne 0) { throw "git '$($GArgs[0])' exited $($agRes.Code): $($agRes.Out)" }
    return $agRes
}

# A fixture: one project folder and the home and machine that write it.
# A fixture's FIRST add-workstream is made by the keel of -OldRef, which predates the order, unless
# the fixture is -FxFresh: this wrapper orders a project at its first workstream and gives it a
# planning phase W<n>.0, so a project with no order can only be one whose first workstream an older
# keel added, which is how every real project here got its workstreams.
function New-Fx {
    param([string]$FxLabel, [string]$FxHome, [string]$FxMachine = 'KOP-M', [switch]$FxGit, [string]$FxUser = 'Order Person', [switch]$FxFresh)
    $fxDir = Join-Path $scratch "projects\$FxLabel$runTag"
    New-Item -ItemType Directory -Path $fxDir -Force | Out-Null
    $fxObj = [pscustomobject]@{ Dir = $fxDir; Home = $FxHome; Machine = $FxMachine; Slug = (Split-Path -Leaf $fxDir); Fresh = [bool]$FxFresh }
    $fxInit = @('init-project', '-Title', "fixture $FxLabel")
    if ($FxGit) {
        Assert-G $fxDir @('init', '-q', '-b', 'main') | Out-Null
        foreach ($fxC in @(@('user.name', $FxUser), @('user.email', 'suite@example.invalid'), @('pull.rebase', 'false'), @('core.autocrlf', 'false'))) { Assert-G $fxDir @('config', $fxC[0], $fxC[1]) | Out-Null }
    }
    else { $fxInit += '-NoGit' }
    Invoke-X $fxObj $fxInit -XMust | Out-Null
    Invoke-X $fxObj @('add-goal', '-Id', 'G1', '-Text', 'the goal') -XMust | Out-Null
    return $fxObj
}

function Test-HoldsWorkstream {
    # Whether a fixture's project already holds a workstream, read from its progress files when it
    # shares its progress and from its state file otherwise.
    param($HwFx)
    $hwNodes = Join-Path $HwFx.Dir 'progress\nodes'
    if (Test-Path -LiteralPath $hwNodes) { return @(Get-ChildItem -LiteralPath $hwNodes -Filter 'W*.json').Count -gt 0 }
    $hwState = Join-Path $HwFx.Home ".keel\projects\$($HwFx.Slug)\state.json"
    if (-not (Test-Path -LiteralPath $hwState)) { return $false }
    return @(([System.IO.File]::ReadAllText($hwState) | ConvertFrom-Json).nodes | Where-Object { $_.role -eq 'workstream' }).Count -gt 0
}

function Get-HomeCode {
    # The machine code a fixture's scratch home holds, made there on first need as the wrapper makes
    # one. Each simulated machine is passed to every keel as that code, in place of a computer name,
    # so a keel older than machine codes (which recognises a machine by its computer name) and this
    # one recognise the same machine: this suite runs both on one shared project, and the suite for
    # what a machine is named by is test-shared-progress.ps1, which keeps names and codes apart.
    param([string]$HcHome)
    $hcFile = Join-Path $HcHome '.keel\machine-code.txt'
    if (-not (Test-Path -LiteralPath $hcFile -PathType Leaf)) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $hcFile) -Force | Out-Null
        [System.IO.File]::WriteAllText($hcFile, 'm-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    }
    return ([System.IO.File]::ReadAllText($hcFile)).Trim()
}

function Invoke-X {
    # A wrapper call on a fixture; -XMust throws on a non-zero exit, which fails the case's rows.
    param($XFx, [string[]]$XArgs, [switch]$XMust, [string]$XWrapper = '')
    if (-not $XWrapper -and $XArgs[0] -eq 'add-workstream' -and -not ($XFx.PSObject.Properties['Fresh'] -and $XFx.Fresh) -and -not (Test-HoldsWorkstream $XFx)) { $XWrapper = $oldWrapper }
    $xRes = Invoke-K $XFx.Home (Get-HomeCode $XFx.Home) (@($XArgs) + @('-Path', $XFx.Dir)) $XWrapper
    if ($XMust -and $xRes.Code -ne 0) { throw "'$($XArgs[0])' exited $($xRes.Code): $($xRes.Err) $($xRes.Out)" }
    return $xRes
}

function Get-StateFile { param($SfFx) return (Join-Path $SfFx.Home ".keel\projects\$($SfFx.Slug)\state.json") }
function Get-StateSha { param($SsFx) return (Get-Sha ([System.IO.File]::ReadAllBytes((Get-StateFile $SsFx)))) }
function Read-StateObj { param($RsFx) return ([System.IO.File]::ReadAllText((Get-StateFile $RsFx)) | ConvertFrom-Json) }

function Test-Line {
    # Whether the output holds this exact line.
    param($TlRes, [string]$TlLine)
    foreach ($tlL in @($TlRes.Lines)) { if ($tlL -ceq $TlLine) { return $true } }
    return $false
}
function Test-LineRe {
    param($TrRes, [string]$TrPattern)
    foreach ($trL in @($TrRes.Lines)) { if ($trL -cmatch $TrPattern) { return $true } }
    return $false
}
function Get-NextLine {
    param($GnRes)
    foreach ($gnL in @($GnRes.Lines)) { if ($gnL -like 'KEEL:   next:*') { return $gnL } }
    return '(no next: line)'
}
function Get-Comparable {
    # The lines two wrappers are compared on: the version-drift warning, which any version bump
    # prints, left out.
    param($GcRes)
    return ((@($GcRes.Lines) | Where-Object { $_ -notmatch 'planned under keel|Check the CHANGELOG between them' }) -join $nl)
}

$GateVerdict = [ordered]@{ ground = 'DONE'; investigate = 'DONE'; plan = 'APPROVED'; implement = 'DONE'; verify = 'PASS'; human = 'APPROVED'; enact = 'N/A'; record = 'DONE' }
function Complete-Phase {
    # Delivers a phase through all eight gates, its artifacts written as the gates require.
    param($CpFx, [string]$CpPhase)
    $cpDir = Join-Path $CpFx.Home ".keel\projects\$($CpFx.Slug)\phases\$CpPhase"
    if (Test-Path -LiteralPath (Join-Path $CpFx.Dir 'progress')) { $cpDir = Join-Path $CpFx.Dir "progress\phases\$CpPhase\artifacts" }
    New-Item -ItemType Directory -Path $cpDir -Force | Out-Null
    $cpEnc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $cpDir 'grounding.md'), "Measured: fixture$($nl)$($nl)Not read: nothing else$nl", $cpEnc)
    [System.IO.File]::WriteAllText((Join-Path $cpDir 'investigation.md'), "Positive control: fixture$nl", $cpEnc)
    [System.IO.File]::WriteAllText((Join-Path $cpDir 'plan.md'), "## Changes$($nl)$($nl)- the fixture file$nl", $cpEnc)
    [System.IO.File]::WriteAllText((Join-Path $cpDir 'act-log.md'), "Done by: claude$($nl)Done on: 2026-01-01$($nl)Produced: the fixture file$nl", $cpEnc)
    [System.IO.File]::WriteAllText((Join-Path $cpDir 'verify-report.md'), "| $CpPhase-C1 | PASS | run-by: agent |$($nl)$($nl)Positive control: fixture$nl", $cpEnc)
    [System.IO.File]::WriteAllText((Join-Path $cpDir 'delivery-record.md'), "# $($CpPhase.ToUpper()) delivered$($nl)$($nl)Docs impact: none$($nl)$($nl)Remaining phases: unchanged$nl", $cpEnc)
    foreach ($cpG in @($GateVerdict.Keys)) {
        Invoke-X $CpFx @('record-verdict', '-Phase', $CpPhase, '-Gate', $cpG, '-Verdict', $GateVerdict[$cpG]) -XMust | Out-Null
    }
}

function Add-Ws {
    param($AwFx, [string]$AwId, [string]$AwTitle, [string]$AwParent = 'root', [string[]]$AwMore = @())
    Invoke-X $AwFx (@('add-workstream', '-Id', $AwId, '-Title', $AwTitle, '-Parent', $AwParent, '-Goals', 'G1') + @($AwMore)) -XMust | Out-Null
}
function Add-Ph {
    param($ApFx, [string]$ApId, [int]$ApOrder)
    Invoke-X $ApFx @('add-phase', '-Phase', $ApId, '-Scope', "phase $ApId", '-Actor', 'agent', '-RunOrder', "$ApOrder") -XMust | Out-Null
}

# The baseline and older wrappers, each in a copy of the repo's layout so it reads its own version.
function Get-RefWrapper {
    param([string]$RwRef, [string]$RwLabel)
    $rwDir = Join-Path $scratch "ref-$RwLabel"
    New-Item -ItemType Directory -Path $rwDir -Force | Out-Null
    $rwTar = Join-Path $scratch "ref-$RwLabel.tar"
    $rwRes = Invoke-G $repoRoot @('archive', '--format=tar', '-o', $rwTar, $RwRef, 'plugins/keel-workflow', 'scripts')
    if ($rwRes.Code -ne 0) { return $null }
    $rwPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    # The Windows tar, by its path: Git's own tar reads 'C:' in a path as a remote host.
    $rwTarExe = Join-Path $env:SystemRoot 'System32\tar.exe'
    if (Test-Path -LiteralPath $rwTarExe) { & $rwTarExe -xf $rwTar -C $rwDir 2>&1 | Out-Null }
    else { & tar --force-local -xf $rwTar -C $rwDir 2>&1 | Out-Null }
    $rwCode = $LASTEXITCODE
    $ErrorActionPreference = $rwPrior
    $rwW = Join-Path $rwDir $wrapperRel
    if ($rwCode -ne 0 -or -not (Test-Path -LiteralPath $rwW)) { return $null }
    return $rwW
}
$baseWrapper = Get-RefWrapper $BaseRef 'base'
if ($null -eq $baseWrapper) { Stop-Suite 90 "-BaseRef '$BaseRef' could not be extracted." }
$baseSame = (Get-Sha ([System.IO.File]::ReadAllBytes($baseWrapper))) -eq (Get-Sha ([System.IO.File]::ReadAllBytes($utWrapper)))
$baseNote = if ($baseSame) { ' (the baseline is this wrapper, so that half compares it with itself)' } else { '' }
$oldWrapper = Get-RefWrapper $OldRef 'old'
if ($null -eq $oldWrapper) { Stop-Suite 90 "-OldRef '$OldRef' could not be extracted." }
if ([System.IO.File]::ReadAllText($oldWrapper) -match "(?m)^'order' \{") { Stop-Suite 90 "-OldRef '$OldRef' already knows 'order', so it cannot stand for an older keel." }
$goalOldWrapper = Get-RefWrapper $GoalOldRef 'goalold'
if ($null -eq $goalOldWrapper) { Stop-Suite 90 "-GoalOldRef '$GoalOldRef' could not be extracted." }
if ([System.IO.File]::ReadAllText($goalOldWrapper) -match "(?m)^'revise-goal' \{") { Stop-Suite 90 "-GoalOldRef '$GoalOldRef' already knows 'revise-goal', so it cannot stand for an older keel." }


# ================================================================ main ==
$script:Harness = $null
try {
$hM = Join-Path $scratch 'homes\M'
New-Item -ItemType Directory -Path $hM -Force | Out-Null

if (-not $RealProjects) {
# ================================================================ WALK ==
# (a) an ordered workstream with no phases is 'plan W<n>'
$rows = @('WALK-a-plan', 'WALK-a-control')
try {
    $fa = New-Fx 'wa' $hM; Add-Ws $fa 'W1' 'Alpha'
    $fac = New-Fx 'wac' $hM; Add-Ws $fac 'W1' 'Alpha'
    Invoke-X $fa @('order', '-Set', 'W1') -XMust | Out-Null
    $sa = Invoke-X $fa @('status'); $sac = Invoke-X $fac @('status'); $sacB = Invoke-X $fac @('status') -XWrapper $baseWrapper
    Add-Case $rows[0] (Test-Line $sa 'KEEL:   next: plan W1  (Alpha - no phases yet)') "ordered: $(Get-NextLine $sa)"
    Add-Case $rows[1] ((-not (Test-LineRe $sac 'next: plan')) -and (Test-Line $sac 'KEEL:   No phases declared yet.') -and ((Get-Comparable $sac) -ceq (Get-Comparable $sacB)) -and ($sa.Out -cne $sac.Out)) "no order: prints No phases declared yet. and the baseline's lines$baseNote"
} catch { Set-RowsFailed $rows $_ }

# (b) an ordered workstream whose phases are all finished is 'close W<n>'
$rows = @('WALK-b-close', 'WALK-b-control')
try {
    $fb = New-Fx 'wb' $hM; Add-Ws $fb 'W1' 'Alpha'; Add-Ph $fb 'W1.1' 1; Complete-Phase $fb 'W1.1'
    $fbc = New-Fx 'wbc' $hM; Add-Ws $fbc 'W1' 'Alpha'; Add-Ph $fbc 'W1.1' 1; Complete-Phase $fbc 'W1.1'
    Invoke-X $fb @('order', '-Set', 'W1') -XMust | Out-Null
    $sb = Invoke-X $fb @('status'); $sbc = Invoke-X $fbc @('status'); $sbcB = Invoke-X $fbc @('status') -XWrapper $baseWrapper
    Add-Case $rows[0] (Test-Line $sb 'KEEL:   next: close W1  (Alpha - every phase finished)') "ordered: $(Get-NextLine $sb)"
    Add-Case $rows[1] ((Test-Line $sbc 'KEEL:   next: nothing pending.') -and ((Get-Comparable $sbc) -ceq (Get-Comparable $sbcB)) -and ($sb.Out -cne $sbc.Out)) "no order: $(Get-NextLine $sbc)$baseNote"
} catch { Set-RowsFailed $rows $_ }

# (c) two workstreams at run order 1, ordered the higher id first: no ambiguity
$rows = @('WALK-c-named', 'WALK-c-control')
try {
    $fc = New-Fx 'wc' $hM; Add-Ws $fc 'W1' 'Alpha'; Add-Ws $fc 'W2' 'Beta'; Add-Ph $fc 'W1.1' 1; Add-Ph $fc 'W2.1' 1
    $fcc = New-Fx 'wcc' $hM; Add-Ws $fcc 'W1' 'Alpha'; Add-Ws $fcc 'W2' 'Beta'; Add-Ph $fcc 'W1.1' 1; Add-Ph $fcc 'W2.1' 1
    Invoke-X $fc @('order', '-Set', 'W2,W1') -XMust | Out-Null
    $sc = Invoke-X $fc @('status'); $scc = Invoke-X $fcc @('status'); $sccB = Invoke-X $fcc @('status') -XWrapper $baseWrapper
    Add-Case $rows[0] ((Test-Line $sc 'KEEL:   next: W2.1  (phase W2.1)') -and -not (Test-LineRe $sc 'next is ambiguous')) "ordered W2,W1: $(Get-NextLine $sc)"
    Add-Case $rows[1] ((Test-LineRe $scc '^KEEL:   WARNING: next is ambiguous - 2 phases share the lowest run order 1, across 2 workstream\(s\)\.$') -and ((Get-Comparable $scc) -ceq (Get-Comparable $sccB))) "no order: the ambiguity warning, as the baseline prints it$baseNote"
} catch { Set-RowsFailed $rows $_ }

# (d) W2.1 placed at 1, W1 at 2, W2 at 3
$rows = @('WALK-d-placed-first', 'WALK-d-then-W1', 'WALK-d-then-close-W1', 'WALK-d-then-W2', 'WALK-d-control')
try {
    $fd = New-Fx 'wd' $hM; Add-Ws $fd 'W1' 'Alpha'; Add-Ws $fd 'W2' 'Beta'; Add-Ph $fd 'W1.1' 1; Add-Ph $fd 'W2.1' 1; Add-Ph $fd 'W2.2' 2
    $fdc = New-Fx 'wdc' $hM; Add-Ws $fdc 'W1' 'Alpha'; Add-Ws $fdc 'W2' 'Beta'; Add-Ph $fdc 'W1.1' 1; Add-Ph $fdc 'W2.1' 1; Add-Ph $fdc 'W2.2' 2
    Invoke-X $fd @('order', '-Set', 'W2.1,W1,W2') -XMust | Out-Null
    Invoke-X $fdc @('order', '-Set', 'W1,W2') -XMust | Out-Null
    $sd1 = Invoke-X $fd @('status')
    Add-Case $rows[0] (Test-Line $sd1 'KEEL:   next: W2.1  (phase W2.1)') "W2.1 placed first: $(Get-NextLine $sd1)"
    Complete-Phase $fd 'W2.1'
    $sd2 = Invoke-X $fd @('status')
    Add-Case $rows[1] (Test-Line $sd2 'KEEL:   next: W1.1  (phase W1.1)') "W2.1 delivered: $(Get-NextLine $sd2)"
    Complete-Phase $fd 'W1.1'
    $sd3 = Invoke-X $fd @('status')
    Add-Case $rows[2] (Test-Line $sd3 'KEEL:   next: close W1  (Alpha - every phase finished)') "W1.1 delivered: $(Get-NextLine $sd3)"
    Invoke-X $fd @('close', '-Ws', 'W1') -XMust | Out-Null
    $sd4 = Invoke-X $fd @('status')
    Add-Case $rows[3] (Test-Line $sd4 'KEEL:   next: W2.2  (phase W2.2)') "W1 closed: $(Get-NextLine $sd4)"
    $sdc = Invoke-X $fdc @('status')
    Add-Case $rows[4] ((Test-Line $sdc 'KEEL:   next: W1.1  (phase W1.1)') -and ($sdc.Out -cne $sd1.Out)) "W2.1 not placed is walked inside W2, after W1: $(Get-NextLine $sdc)"
} catch { Set-RowsFailed $rows $_ }

# (e) a workstream need holds it
$rows = @('WALK-e-waits', 'WALK-e-control')
try {
    $fe = New-Fx 'we' $hM; Add-Ws $fe 'W2' 'Beta'; Add-Ph $fe 'W2.1' 1; Add-Ws $fe 'W3' 'Gamma' 'root' @('-Needs', 'W2'); Add-Ph $fe 'W3.1' 1
    $fec = New-Fx 'wec' $hM; Add-Ws $fec 'W2' 'Beta'; Add-Ph $fec 'W2.1' 1; Add-Ws $fec 'W3' 'Gamma'; Add-Ph $fec 'W3.1' 1
    Invoke-X $fe @('order', '-Set', 'W3,W2') -XMust | Out-Null
    Invoke-X $fec @('order', '-Set', 'W3,W2') -XMust | Out-Null
    $se = Invoke-X $fe @('status'); $sec = Invoke-X $fec @('status')
    Add-Case $rows[0] ((Test-Line $se 'KEEL:   W3 waits on W2 (workstream PLANNED; open: W2.1 planned)') -and (Test-Line $se 'KEEL:   next: W2.1  (phase W2.1)')) "W3 first and needing W2: $(Get-NextLine $se)"
    Add-Case $rows[1] ((Test-Line $sec 'KEEL:   next: W3.1  (phase W3.1)') -and -not (Test-LineRe $sec 'waits on')) "no need: $(Get-NextLine $sec)"
} catch { Set-RowsFailed $rows $_ }

# (f) an unplaced workstream in an ordered project is warned about and never named
$rows = @('WALK-f-unplaced', 'WALK-f-control')
try {
    $ff = New-Fx 'wf' $hM; Add-Ws $ff 'W1' 'Alpha'; Add-Ws $ff 'W2' 'Beta'; Add-Ph $ff 'W1.1' 1; Add-Ph $ff 'W2.1' 1
    Invoke-X $ff @('set-waiting', '-Phase', 'W1.1', '-WaitingOn', 'Fixture Person', '-ReviewOn', '2099-01-01') -XMust | Out-Null
    Invoke-X $ff @('order', '-Id', 'W1', '-First') -XMust | Out-Null
    $sf = Invoke-X $ff @('status')
    Add-Case $rows[0] ((Test-Line $sf 'KEEL:   WARNING: 1 open workstream(s) have no place in the order: W2. Place each with: order -Id <id> -After <id>') -and -not (Test-LineRe $sf '^KEEL:   next: W2\.1')) "W2 unplaced: $(Get-NextLine $sf)"
    Invoke-X $ff @('order', '-Id', 'W2', '-After', 'W1') -XMust | Out-Null
    $sfc = Invoke-X $ff @('status')
    Add-Case $rows[1] ((-not (Test-LineRe $sfc 'have no place in the order')) -and (Test-Line $sfc 'KEEL:   next: W2.1  (phase W2.1)')) "once placed: $(Get-NextLine $sfc)"
} catch { Set-RowsFailed $rows $_ }

# (g) tree prints positions
$rows = @('WALK-g-tree', 'WALK-g-control')
try {
    $fg = New-Fx 'wg' $hM
    Invoke-X $fg @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'the first two workstreams') -XMust | Out-Null
    Add-Ws $fg 'W1' 'Alpha' 'E1'; Add-Ws $fg 'W2' 'Beta' 'E1'; Add-Ws $fg 'W3' 'Gamma'; Add-Ph $fg 'W2.1' 1
    $fgc = New-Fx 'wgc' $hM
    Invoke-X $fgc @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'the first two workstreams') -XMust | Out-Null
    Add-Ws $fgc 'W1' 'Alpha' 'E1'; Add-Ws $fgc 'W2' 'Beta' 'E1'; Add-Ws $fgc 'W3' 'Gamma'; Add-Ph $fgc 'W2.1' 1
    Invoke-X $fg @('order', '-Set', 'W1,W2.1,W2,W3') -XMust | Out-Null
    $tg = Invoke-X $fg @('tree'); $tgc = Invoke-X $fgc @('tree'); $tgcB = Invoke-X $fgc @('tree') -XWrapper $baseWrapper
    $tgOk = (Test-LineRe $tg 'W1 \[workstream\] Alpha  -> G1  \[PLANNED\]  #1$') -and (Test-LineRe $tg 'W2\.1 \[phase\] phase W2\.1  actor:agent  planned  #2$') -and
            (Test-LineRe $tg 'W2 \[workstream\] Beta  -> G1  \[PLANNED\]  #3$') -and (Test-LineRe $tg 'W3 \[workstream\] Gamma  -> G1  \[PLANNED\]  #4$') -and
            (Test-LineRe $tg 'groups: the first two workstreams   order: from #1$')
    Add-Case $rows[0] $tgOk 'tree: #1 W1, #2 W2.1, #3 W2, #4 W3, and E1 order: from #1'
    Add-Case $rows[1] ((-not (Test-LineRe $tgc '#\d+$')) -and ((Get-Comparable $tgc) -ceq (Get-Comparable $tgcB)) -and ($tg.Out -cne $tgc.Out)) "no order: no position on any line, and the baseline's tree$baseNote"
} catch { Set-RowsFailed $rows $_ }


# ================================================================ VERB ==
function Get-OpenOrders {
    # The orders of unfinished workstreams and phases in a state file, as text, and whether two share
    # one. A hashtable, so a single entry does not unroll.
    param($GoState)
    $goVals = New-Object System.Collections.Generic.List[decimal]
    foreach ($goN in @($GoState.nodes)) {
        if ($goN.role -ne 'workstream' -or @('DELIVERED', 'ABANDONED') -contains [string]$goN.status) { continue }
        if ($null -ne $goN.PSObject.Properties['order'] -and $null -ne $goN.order) { $goVals.Add([decimal]$goN.order) }
    }
    foreach ($goP in @($GoState.phases)) {
        if (@('delivered', 'abandoned', 'handed-over') -contains [string]$goP.stage) { continue }
        if ($null -ne $goP.PSObject.Properties['order'] -and $null -ne $goP.order) { $goVals.Add([decimal]$goP.order) }
    }
    $goDistinct = @($goVals | Sort-Object -Unique).Count -eq $goVals.Count
    return @{ Count = $goVals.Count; Distinct = $goDistinct; Text = (($goVals | ForEach-Object { [string]$_ }) -join ',') }
}
function Get-ItemSigs {
    # Every node and phase of a state file, serialised, by id.
    param($IsState)
    $isOut = @{}
    foreach ($isN in @($IsState.nodes)) { $isOut["n|$($isN.id)"] = ($isN | ConvertTo-Json -Depth 10 -Compress) }
    foreach ($isP in @($IsState.phases)) { $isOut["p|$($isP.id)"] = ($isP | ConvertTo-Json -Depth 10 -Compress) }
    return $isOut
}

# (a) order with no arguments
$rows = @('VERB-a-listing', 'VERB-a-unordered')
try {
    $va = New-Fx 'va' $hM
    Invoke-X $va @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'the first workstream') -XMust | Out-Null
    Add-Ws $va 'W1' 'Alpha' 'E1'; Add-Ws $va 'W2' 'Beta'; Add-Ph $va 'W1.1' 1; Add-Ph $va 'W2.1' 1; Add-Ph $va 'W2.2' 2
    $vau = New-Fx 'vau' $hM; Add-Ws $vau 'W1' 'Alpha'
    $vauSha = Get-StateSha $vau
    $oau = Invoke-X $vau @('order')
    Invoke-X $va @('order', '-Set', 'W1,W2.2,W2') -XMust | Out-Null
    $oa = Invoke-X $va @('order')
    $oaOk = ($oa.Code -eq 0) -and (Test-Line $oa "KEEL: order of $($va.Slug) - 2 unfinished workstream(s), 1 placed phase(s)") -and
            (Test-LineRe $oa '^  #1   W1     Alpha\s+\(E1\)\s+next item: W1\.1$') -and
            (Test-LineRe $oa '^  #2   W2\.2   phase W2\.2\s+\(W2\)\s+next item: W2\.2$') -and
            (Test-LineRe $oa '^  #3   W2     Beta\s+\(root\)\s+next item: W2\.1$')
    Add-Case $rows[0] $oaOk "exit $($oa.Code): the header and one line per position, with id, title, parent and next item"
    Add-Case $rows[1] (($oau.Code -eq 0) -and (Test-Line $oau "KEEL: order of $($vau.Slug) - nothing is placed, so status names next as it always has. Adopt an order with: order -Set <ids in order>") -and ((Get-StateSha $vau) -eq $vauSha) -and ($oau.Out -cne $oa.Out)) "exit $($oau.Code): says nothing is placed, state.json unchanged"
} catch { Set-RowsFailed $rows $_ }

# (b) every placing call leaves the orders of unfinished items distinct
$rows = @('VERB-b-set', 'VERB-b-add-workstream', 'VERB-b-before', 'VERB-b-after', 'VERB-b-first', 'VERB-b-last', 'VERB-b-control')
try {
    $vb = New-Fx 'vb' $hM
    foreach ($vbW in @('W1', 'W2', 'W3')) { Add-Ws $vb $vbW "ws $vbW" }
    $vbCalls = @(
        @{ Row = $rows[0]; Args = @('order', '-Set', 'W1,W2,W3') },
        @{ Row = $rows[1]; Args = @('add-workstream', '-Id', 'W4', '-Title', 'ws W4', '-Parent', 'root', '-Goals', 'G1') },
        @{ Row = $rows[2]; Args = @('order', '-Id', 'W4', '-Before', 'W2') },
        @{ Row = $rows[3]; Args = @('order', '-Id', 'W1', '-After', 'W4') },
        @{ Row = $rows[4]; Args = @('order', '-Id', 'W3', '-First') },
        @{ Row = $rows[5]; Args = @('order', '-Id', 'W2', '-Last') }
    )
    foreach ($vbC in $vbCalls) {
        $vbR = Invoke-X $vb $vbC.Args
        $vbO = Get-OpenOrders (Read-StateObj $vb)
        Add-Case $vbC.Row (($vbR.Code -eq 0) -and $vbO.Distinct -and $vbO.Count -eq 4 - [int]($vbC.Row -eq $rows[0])) "exit $($vbR.Code); orders $($vbO.Text), distinct: $($vbO.Distinct)"
    }
    # The control: the same instrument on a state with two equal orders reports them.
    $vbPlant = Read-StateObj $vb
    $vbPlant.nodes[0].order = $vbPlant.nodes[1].order
    $vbPO = Get-OpenOrders $vbPlant
    Add-Case $rows[6] (-not $vbPO.Distinct) "a planted copy with two equal orders: distinct $($vbPO.Distinct) ($($vbPO.Text))"
} catch { Set-RowsFailed $rows $_ }

# (c) -Before rewrites W3's record only
$rows = @('VERB-c-one-record', 'VERB-c-control')
try {
    $vc = New-Fx 'vc' $hM
    foreach ($vcW in @('W1', 'W2', 'W3')) { Add-Ws $vc $vcW "ws $vcW" }
    Add-Ph $vc 'W1.1' 1; Add-Ph $vc 'W2.1' 1; Add-Ph $vc 'W3.1' 1
    Invoke-X $vc @('order', '-Set', 'W1,W2,W3') -XMust | Out-Null
    $vcBefore = Get-ItemSigs (Read-StateObj $vc)
    Invoke-X $vc @('order', '-Id', 'W3', '-Before', 'W2') -XMust | Out-Null
    $vcAfter = Get-ItemSigs (Read-StateObj $vc)
    $vcMoved = @(@($vcBefore.Keys) | Where-Object { $vcBefore[$_] -cne $vcAfter[$_] })
    Add-Case $rows[0] (($vcMoved.Count -eq 1) -and ($vcMoved[0] -eq 'n|W3') -and (@($vcAfter.Keys).Count -eq @($vcBefore.Keys).Count)) "records changed: $($vcMoved -join ', ')"
    $vcS = Invoke-X $vc @('order')
    Add-Case $rows[1] (($vcBefore['n|W3'] -cne $vcAfter['n|W3']) -and (Test-LineRe $vcS '^  #2   W3 ')) "W3's record changed and W3 is now #2"
} catch { Set-RowsFailed $rows $_ }

# (d) -Set's refusals
$rows = @('VERB-d-unknown-94', 'VERB-d-twice-90', 'VERB-d-control', 'VERB-d-omitted-90', 'VERB-d-omitted-control')
try {
    $vd = New-Fx 'vd' $hM
    foreach ($vdW in @('W1', 'W2', 'W3')) { Add-Ws $vd $vdW "ws $vdW" }
    $vdSha = Get-StateSha $vd
    $vdU = Invoke-X $vd @('order', '-Set', 'W1,W9')
    Add-Case $rows[0] (($vdU.Code -eq 94) -and ((Get-StateSha $vd) -eq $vdSha)) "exit $($vdU.Code), state.json unchanged: $((Get-StateSha $vd) -eq $vdSha)"
    $vdT = Invoke-X $vd @('order', '-Set', 'W1,W2,W1')
    Add-Case $rows[1] (($vdT.Code -eq 90) -and ((Get-StateSha $vd) -eq $vdSha)) "exit $($vdT.Code), state.json unchanged: $((Get-StateSha $vd) -eq $vdSha)"
    $vdOk = Invoke-X $vd @('order', '-Set', 'W3,W1,W2')
    $vdL = Invoke-X $vd @('order')
    Add-Case $rows[2] (($vdOk.Code -eq 0) -and (Test-LineRe $vdL '^  #1   W3 ') -and (Test-LineRe $vdL '^  #2   W1 ') -and (Test-LineRe $vdL '^  #3   W2 ')) "exit $($vdOk.Code), printed back W3, W1, W2"
    $vdSha2 = Get-StateSha $vd
    $vdO = Invoke-X $vd @('order', '-Set', 'W1,W2')
    Add-Case $rows[3] (($vdO.Code -eq 90) -and ($vdO.Err -match 'Missing: W3') -and ((Get-StateSha $vd) -eq $vdSha2)) "exit $($vdO.Code), names W3, state.json unchanged"
    $vdOc = Invoke-X $vd @('order', '-Set', 'W1,W2,W3')
    Add-Case $rows[4] ($vdOc.Code -eq 0) "listing every placed item: exit $($vdOc.Code)"
} catch { Set-RowsFailed $rows $_ }

# (e) add-workstream's place: after the last under its epic, last at the root; none when unordered
$rows = @('VERB-e-beside-epic', 'VERB-e-root-last', 'VERB-e-empty-epic-last', 'VERB-e-control')
try {
    $ve = New-Fx 've' $hM
    Invoke-X $ve @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'the first two') -XMust | Out-Null
    Invoke-X $ve @('add-epic', '-Id', 'E2', '-Title', 'Epic two', '-Groups', 'nothing yet') -XMust | Out-Null
    Add-Ws $ve 'W1' 'ws W1' 'E1'; Add-Ws $ve 'W2' 'ws W2' 'E1'; Add-Ws $ve 'W3' 'ws W3'
    Invoke-X $ve @('order', '-Set', 'W1,W2,W3') -XMust | Out-Null
    Add-Ws $ve 'W4' 'ws W4' 'E1'
    $veL = Invoke-X $ve @('order')
    Add-Case $rows[0] ((Test-LineRe $veL '^  #3   W4 ') -and (Test-LineRe $veL '^  #4   W3 ')) 'W4 under E1 placed after W2, before W3'
    Add-Ws $ve 'W5' 'ws W5'
    $veL2 = Invoke-X $ve @('order')
    Add-Case $rows[1] (Test-LineRe $veL2 '^  #5   W5 ') 'W5 at the root placed last'
    Add-Ws $ve 'W6' 'ws W6' 'E2'
    $veL3 = Invoke-X $ve @('order')
    Add-Case $rows[2] (Test-LineRe $veL3 '^  #6   W6 ') 'W6 under an epic with nothing placed placed last'
    $vec = New-Fx 'vec' $hM; Add-Ws $vec 'W1' 'ws W1'; Add-Ph $vec 'W1.1' 1; Add-Ws $vec 'W2' 'ws W2'
    $vecN = @((Read-StateObj $vec).nodes | Where-Object { $_.id -eq 'W2' })[0]
    $vecS = Invoke-X $vec @('status'); $vecSB = Invoke-X $vec @('status') -XWrapper $baseWrapper
    Add-Case $rows[3] (($null -eq $vecN.PSObject.Properties['order']) -and ((Get-Comparable $vecS) -ceq (Get-Comparable $vecSB))) "no order: W2 has no order key and status is the baseline's$baseNote"
} catch { Set-RowsFailed $rows $_ }

# (f) workstream -Needs and its refusals
$rows = @('VERB-f-self-90', 'VERB-f-own-phase-90', 'VERB-f-cycle-90', 'VERB-f-unknown-94', 'VERB-f-control', 'VERB-f-none-clears')
try {
    $vf = New-Fx 'vf' $hM
    foreach ($vfW in @('W1', 'W2', 'W3')) { Add-Ws $vf $vfW "ws $vfW" }
    Add-Ph $vf 'W1.1' 1; Add-Ph $vf 'W2.1' 1; Add-Ph $vf 'W3.1' 1
    $vfSha = Get-StateSha $vf
    $vfS = Invoke-X $vf @('revise-workstream', '-Id', 'W1', '-Needs', 'W1')
    Add-Case $rows[0] (($vfS.Code -eq 90) -and ($vfS.Err -match 'cannot need itself') -and ((Get-StateSha $vf) -eq $vfSha)) "W1 needs W1: exit $($vfS.Code), nothing written"
    $vfP = Invoke-X $vf @('revise-workstream', '-Id', 'W1', '-Needs', 'W1.1')
    Add-Case $rows[1] (($vfP.Code -eq 90) -and ($vfP.Err -match 'cannot need its own phase') -and ((Get-StateSha $vf) -eq $vfSha)) "W1 needs its own W1.1: exit $($vfP.Code), nothing written"
    Invoke-X $vf @('revise-workstream', '-Id', 'W1', '-Needs', 'W2') -XMust | Out-Null
    $vfSha2 = Get-StateSha $vf
    $vfC = Invoke-X $vf @('revise-workstream', '-Id', 'W2', '-Needs', 'W1')
    Add-Case $rows[2] (($vfC.Code -eq 90) -and ($vfC.Err -match 'cycle') -and ((Get-StateSha $vf) -eq $vfSha2)) "W2 needs W1 while W1 needs W2: exit $($vfC.Code), nothing written"
    $vfU = Invoke-X $vf @('add-workstream', '-Id', 'W4', '-Title', 'ws W4', '-Parent', 'root', '-Goals', 'G1', '-Needs', 'W9')
    Add-Case $rows[3] (($vfU.Code -eq 94) -and ((Get-StateSha $vf) -eq $vfSha2)) "needs W9: exit $($vfU.Code), nothing written"
    $vfSt = Invoke-X $vf @('status')
    Add-Case $rows[4] (Test-Line $vfSt 'KEEL:   W1 waits on W2 (workstream PLANNED; open: W2.1 planned)') 'the valid need W1 -> W2 exited 0 and status prints its waits line'
    $vfN = Invoke-X $vf @('revise-workstream', '-Id', 'W1', '-Needs', 'none')
    $vfSt2 = Invoke-X $vf @('status')
    Add-Case $rows[5] (($vfN.Code -eq 0) -and -not (Test-LineRe $vfSt2 'waits on')) "-Needs none: exit $($vfN.Code), no waits line"
} catch { Set-RowsFailed $rows $_ }

# (g) an epic moved as a block
$rows = @('VERB-g-block', 'VERB-g-control')
try {
    $vg = New-Fx 'vg' $hM
    Invoke-X $vg @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'two workstreams') -XMust | Out-Null
    Add-Ws $vg 'W1' 'ws W1' 'E1'; Add-Ws $vg 'W2' 'ws W2' 'E1'; Add-Ws $vg 'W3' 'ws W3'; Add-Ws $vg 'W4' 'ws W4'; Add-Ph $vg 'W1.5' 5
    $vgc = New-Fx 'vgc' $hM
    Invoke-X $vgc @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'two workstreams') -XMust | Out-Null
    Add-Ws $vgc 'W1' 'ws W1' 'E1'; Add-Ws $vgc 'W2' 'ws W2' 'E1'; Add-Ws $vgc 'W3' 'ws W3'; Add-Ws $vgc 'W4' 'ws W4'; Add-Ph $vgc 'W1.5' 5
    Invoke-X $vg @('order', '-Set', 'W3,W1,W1.5,W2,W4') -XMust | Out-Null
    Invoke-X $vgc @('order', '-Set', 'W3,W1,W1.5,W2,W4') -XMust | Out-Null
    $vgB = Get-ItemSigs (Read-StateObj $vg)
    Invoke-X $vg @('order', '-Id', 'E1', '-Before', 'W3') -XMust | Out-Null
    $vgA = Get-ItemSigs (Read-StateObj $vg)
    $vgMoved = @(@($vgB.Keys) | Where-Object { $vgB[$_] -cne $vgA[$_] } | Sort-Object)
    $vgL = Invoke-X $vg @('order')
    $vgOk = (($vgMoved -join ',') -eq 'n|W1,n|W2') -and (Test-LineRe $vgL '^  #1   W1 ') -and (Test-LineRe $vgL '^  #2   W2 ') -and (Test-LineRe $vgL '^  #3   W3 ') -and (Test-LineRe $vgL '^  #4   W1\.5 ') -and (Test-LineRe $vgL '^  #5   W4 ')
    Add-Case $rows[0] $vgOk "moved: $($vgMoved -join ', '); W1, W2 before W3 in their order, W1.5 kept after W3"
    $vgcB = Get-ItemSigs (Read-StateObj $vgc)
    Invoke-X $vgc @('order', '-Id', 'W1', '-Before', 'W3') -XMust | Out-Null
    $vgcA = Get-ItemSigs (Read-StateObj $vgc)
    $vgcMoved = @(@($vgcB.Keys) | Where-Object { $vgcB[$_] -cne $vgcA[$_] })
    Add-Case $rows[1] (($vgcMoved -join ',') -eq 'n|W1') "order -Id W1 moves W1 alone: $($vgcMoved -join ', ')"
} catch { Set-RowsFailed $rows $_ }


# ============================================================== SHARED ==
function Save-Commit {
    param([string]$CDir, [string]$CMessage)
    Assert-G $CDir @('add', '-A') | Out-Null
    $cRes = Invoke-G $CDir @('-c', 'user.name=Suite Committer', 'commit', '-q', '-m', $CMessage)
    if ($cRes.Code -ne 0 -and $cRes.Out -notmatch 'nothing to commit') { throw "commit failed: $($cRes.Out)" }
}
function Save-Push { param([string]$SuDir, [string]$SuMsg) Save-Commit $SuDir $SuMsg; Assert-G $SuDir @('push', '-q') | Out-Null }
function Sync-Pair {
    # Both sides commit what they wrote; the second pushes first, the first merges it with plain git
    # pull and pushes, and the second pulls that back.
    param([string]$SyFirst, [string]$SySecond, [string]$SyMsg)
    Save-Commit $SyFirst "$SyMsg (first)"
    Save-Commit $SySecond "$SyMsg (second)"
    Assert-G $SySecond @('push', '-q') | Out-Null
    Assert-G $SyFirst @('pull', '-q', '--no-edit') | Out-Null
    Assert-G $SyFirst @('push', '-q') | Out-Null
    Assert-G $SySecond @('pull', '-q', '--no-edit') | Out-Null
}
function Get-Keys { param([string]$GkFile) return @(([System.IO.File]::ReadAllText($GkFile) | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $_.Name }) }
function Get-KeyDiff {
    param([string[]]$KdAfter, [string[]]$KdBefore)
    return (@($KdAfter | Where-Object { $KdBefore -notcontains $_ } | Sort-Object) -join ',')
}

$rows = @('SHARED-a-node-order', 'SHARED-a-node-needs', 'SHARED-a-phase-order', 'SHARED-a-control',
          'SHARED-c-next-A', 'SHARED-c-next-B', 'SHARED-c-control',
          'SHARED-b-clean-merge', 'SHARED-b-order-clash', 'SHARED-b-order-clash-control',
          'SHARED-b-need-no-file', 'SHARED-b-need-no-file-control', 'SHARED-b-cycle', 'SHARED-b-cycle-control',
          'SHARED-e-anyone-places', 'SHARED-e-control-88',
          'SHARED-d-old-drop', 'SHARED-d-control', 'SHARED-d-old-hand-over', 'SHARED-d-hand-over-control')
try {
    $sRemote = Join-Path $scratch 'sremote.git'
    New-Item -ItemType Directory -Path $sRemote -Force | Out-Null
    Assert-G $sRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $hA = Join-Path $scratch 'homes\A'; $hB = Join-Path $scratch 'homes\B'; $hC = Join-Path $scratch 'homes\C'
    foreach ($hX in @($hA, $hB, $hC)) { New-Item -ItemType Directory -Path $hX -Force | Out-Null }
    $sA = New-Fx 'sh' $hA 'KOP-A' -FxGit -FxUser 'Order A'
    Assert-G $sA.Dir @('remote', 'add', 'origin', $sRemote) | Out-Null
    Add-Ws $sA 'W1' 'One'; Add-Ws $sA 'W2' 'Two'; Add-Ws $sA 'W3' 'Three'
    Add-Ph $sA 'W1.1' 1
    Save-Commit $sA.Dir 'project'
    Invoke-X $sA @('share-progress') -XMust | Out-Null
    Save-Commit $sA.Dir 'shared'
    Assert-G $sA.Dir @('push', '-q', '-u', 'origin', 'main') | Out-Null
    $sBDir = Join-Path $scratch "cloneB\$($sA.Slug)"
    New-Item -ItemType Directory -Path (Join-Path $scratch 'cloneB') -Force | Out-Null
    Assert-G (Join-Path $scratch 'cloneB') @('clone', '-q', $sRemote, $sA.Slug) | Out-Null
    foreach ($sbc in @(@('user.name', 'Order B'), @('user.email', 'suite@example.invalid'), @('pull.rebase', 'false'), @('core.autocrlf', 'false'))) { Assert-G $sBDir @('config', $sbc[0], $sbc[1]) | Out-Null }
    $sB = [pscustomobject]@{ Dir = $sBDir; Home = $hB; Machine = 'KOP-B'; Slug = $sA.Slug }
    $sjB = Invoke-X $sB @('join') -XMust
    $pidB = if ($sjB.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { throw 'join on B printed no person id.' }
    Add-Ph $sB 'W2.1' 1
    Save-Push $sB.Dir 'B joins and plans'
    Assert-G $sA.Dir @('pull', '-q', '--no-edit') | Out-Null
    $pidA = [string](@(Get-ChildItem -LiteralPath (Join-Path $sA.Dir 'progress\people') -Filter '*.json' | ForEach-Object { [System.IO.File]::ReadAllText($_.FullName) | ConvertFrom-Json } | Where-Object { @($_.machines) -contains (Get-HomeCode $sA.Home) })[0].id)

    # ---- (c)'s control first, before anything is placed: next and others as the baseline prints them
    $sCtlA = Invoke-X $sA @('status'); $sCtlAB = Invoke-X $sA @('status') -XWrapper $baseWrapper
    $sCtlNext = @(@($sCtlA.Lines) | Where-Object { $_ -like 'KEEL:   next:*' -or $_ -like 'KEEL:   others:*' }) -join $nl
    $sCtlNextB = @(@($sCtlAB.Lines) | Where-Object { $_ -like 'KEEL:   next:*' -or $_ -like 'KEEL:   others:*' }) -join $nl

    # ---- (a) the new keys, and only them
    $kW1 = Join-Path $sA.Dir 'progress\nodes\W1.json'
    $kW2 = Join-Path $sA.Dir 'progress\nodes\W2.json'
    $kW3 = Join-Path $sA.Dir 'progress\nodes\W3.json'
    $k1Before = Get-Keys $kW1; $k2Before = Get-Keys $kW2; $k3Before = Get-Keys $kW3
    Invoke-X $sA @('order', '-Set', 'W1,W2,W3') -XMust | Out-Null
    $k1After = Get-Keys $kW1
    Invoke-X $sA @('revise-workstream', '-Id', 'W3', '-Needs', 'W2') -XMust | Out-Null
    $k3After = Get-Keys $kW3
    Invoke-X $sA @('add-phase', '-Phase', 'W1.2', '-Scope', 'phase W1.2', '-Actor', 'agent', '-RunOrder', '2') -XMust | Out-Null
    $kP = Join-Path $sA.Dir 'progress\phases\W1.2\phase.json'
    $kPBefore = Get-Keys $kP
    Invoke-X $sA @('order', '-Id', 'W1.2', '-Last') -XMust | Out-Null
    $kPAfter = Get-Keys $kP
    Add-Case $rows[0] ((Get-KeyDiff $k1After $k1Before) -eq 'order') "W1.json gained: $(Get-KeyDiff $k1After $k1Before)"
    Add-Case $rows[1] ((Get-KeyDiff $k3After $k3Before) -eq 'needs,order') "W3.json gained: $(Get-KeyDiff $k3After $k3Before)"
    Add-Case $rows[2] ((Get-KeyDiff $kPAfter $kPBefore) -eq 'order') "W1.2's phase.json gained: $(Get-KeyDiff $kPAfter $kPBefore)"
    Add-Case $rows[3] (((Get-KeyDiff $k2Before $k1Before) -eq '') -and ((Get-KeyDiff (Get-Keys $kW2) $k2Before) -eq 'order')) 'an unplaced node file holds the same keys as another, and W2 gained order alone'
    Invoke-X $sA @('revise-workstream', '-Id', 'W3', '-Needs', 'none') -XMust | Out-Null
    Save-Push $sA.Dir 'A places'
    Assert-G $sB.Dir @('pull', '-q', '--no-edit') | Out-Null

    # ---- (c) next, others and unowned by the walk
    $scA = Invoke-X $sA @('status'); $scB = Invoke-X $sB @('status')
    $scAOk = (Test-Line $scA 'KEEL:   next: W1.1  (phase W1.1)') -and (Test-Line $scA "KEEL:   others: Order B ($pidB): W2.1") -and (Test-Line $scA 'KEEL:   unowned: plan W3 (Three)')
    $scBOk = (Test-Line $scB 'KEEL:   next: W2.1  (phase W2.1)') -and (Test-Line $scB "KEEL:   others: Order A ($pidA): W1.1") -and (Test-Line $scB 'KEEL:   unowned: plan W3 (Three)')
    Add-Case $rows[4] $scAOk "A: $(Get-NextLine $scA)"
    Add-Case $rows[5] $scBOk "B: $(Get-NextLine $scB)"
    Add-Case $rows[6] (($sCtlNext -ceq $sCtlNextB) -and ($sCtlNext -cnotmatch 'unowned') -and ($scA.Out -cne $sCtlA.Out)) "no order: next and others as the baseline prints them$baseNote"

    # ---- (b) the read-time checks after a merge
    $sbClean = Invoke-X $sA @('status')
    Add-Case $rows[7] (-not (Test-LineRe $sbClean 'WARNING: after a merge')) 'a clean merge prints no after-a-merge line'
    Add-Ws $sA 'W4' 'Four'
    Add-Ws $sB 'W5' 'Five'
    # A wrapper that creates a planning phase W<n>.0 for a workstream placed in an ordered project has
    # made W4.0 and W5.0; each is abandoned, so the cycle below runs through the two workstreams alone,
    # as it does on a wrapper that makes none (this group also runs against such a wrapper).
    foreach ($sbZ in @(@($sA, 'W4.0'), @($sB, 'W5.0'))) {
        if (Test-Path -LiteralPath (Join-Path $sbZ[0].Dir "progress\phases\$($sbZ[1])")) { Invoke-X $sbZ[0] @('abandon', '-Phase', $sbZ[1], '-Detail', 'fixture: no planning phase here') -XMust | Out-Null }
    }
    Sync-Pair $sA.Dir $sB.Dir 'two workstreams placed last on both sides'
    $sbO = Invoke-X $sA @('status')
    Add-Case $rows[8] (Test-Line $sbO 'KEEL:   WARNING: after a merge, W4 and W5 share order 5, so neither is named as next. Move one with order -Id W5 -After W4.') 'W4 and W5 each placed at 5 on its side, after W1.2 at 4'
    Invoke-X $sB @('order', '-Id', 'W5', '-After', 'W4') -XMust | Out-Null
    Save-Push $sB.Dir 'B moves W5'
    Assert-G $sA.Dir @('pull', '-q', '--no-edit') | Out-Null
    $sbOc = Invoke-X $sA @('status')
    Add-Case $rows[9] (-not (Test-LineRe $sbOc 'share order')) 'once W5 is moved, no shared order'
    Add-Ws $sA 'W6' 'Six'
    Invoke-X $sA @('revise-workstream', '-Id', 'W2', '-Needs', 'W6') -XMust | Out-Null
    Assert-G $sA.Dir @('add', '--', 'progress/nodes/W2.json') | Out-Null
    Assert-G $sA.Dir @('-c', 'user.name=Suite Committer', 'commit', '-q', '-m', 'W2 needs W6, W6 left out') | Out-Null
    Assert-G $sA.Dir @('push', '-q') | Out-Null
    Assert-G $sB.Dir @('pull', '-q', '--no-edit') | Out-Null
    $sbN = Invoke-X $sB @('status')
    Add-Case $rows[10] (Test-Line $sbN 'KEEL:   WARNING: after a merge, workstream W2 needs W6, which has no file under progress/nodes/. Pull again, or have whoever wrote it commit and push that file.') 'a partial commit carried the need and not W6'
    Save-Push $sA.Dir 'the rest'
    Assert-G $sB.Dir @('pull', '-q', '--no-edit') | Out-Null
    $sbNc = Invoke-X $sB @('status')
    Add-Case $rows[11] (-not (Test-LineRe $sbNc 'which has no file under')) 'once W6 is pushed, no such line'
    Invoke-X $sA @('revise-workstream', '-Id', 'W4', '-Needs', 'W5') -XMust | Out-Null
    Invoke-X $sB @('revise-workstream', '-Id', 'W5', '-Needs', 'W4') -XMust | Out-Null
    $sbCyB = Invoke-X $sB @('status')
    Sync-Pair $sA.Dir $sB.Dir 'two needs, each valid alone'
    $sbCy = Invoke-X $sA @('status')
    Add-Case $rows[12] (Test-LineRe $sbCy '^KEEL:   WARNING: after a merge, W4 and W5 need each other in a cycle, so neither can be named as next\. Re-declare one workstream''s needs with revise-workstream -Id W4 -Needs <ids, or none>\.$') 'W4 needs W5 on one side, W5 needs W4 on the other'
    Add-Case $rows[13] (-not (Test-LineRe $sbCyB 'in a cycle')) 'before the merge, the one side alone shows no cycle'
    Invoke-X $sA @('revise-workstream', '-Id', 'W4', '-Needs', 'none') -XMust | Out-Null
    Invoke-X $sA @('revise-workstream', '-Id', 'W5', '-Needs', 'none') -XMust | Out-Null
    Save-Push $sA.Dir 'cycle cleared'
    Assert-G $sB.Dir @('pull', '-q', '--no-edit') | Out-Null

    # ---- (e) a person who owns nothing places work; a phase keeps its owner
    Invoke-X $sA @('set-stage', '-Phase', 'W1.2', '-Stage', 'grounding') -XMust | Out-Null
    Save-Push $sA.Dir 'A starts W1.2'
    $sC = [pscustomobject]@{ Dir = $sA.Dir; Home = $hC; Machine = 'KOP-C'; Slug = $sA.Slug }
    Invoke-X $sC @('join') -XMust | Out-Null
    $seP = Invoke-X $sC @('order', '-Id', 'W1.2', '-First')
    Add-Case $rows[14] ($seP.Code -eq 0) "C, owning nothing, moves A's started placed phase W1.2: exit $($seP.Code)"
    $seS = Invoke-X $sC @('set-stage', '-Phase', 'W1.2', '-Stage', 'investigating')
    Add-Case $rows[15] ($seS.Code -eq 88) "C sets W1.2's stage: exit $($seS.Code)"
    Save-Push $sA.Dir 'C joins and places'

    # ---- (d) a keel older than this one drops a key, or hands a placed phase over
    Invoke-X $sA @('add-goal', '-Id', 'G2', '-Text', 'another goal') -XWrapper $oldWrapper -XMust | Out-Null
    $sdC = Invoke-X $sA @('status')
    Add-Case $rows[17] (-not (Test-LineRe $sdC 'held order at an earlier commit')) 'an older keel writing a goal leaves every placed file intact: no warning'
    Invoke-X $sA @('revise-workstream', '-Id', 'W1', '-Title', 'One renamed') -XWrapper $oldWrapper -XMust | Out-Null
    $sdD = Invoke-X $sA @('status')
    Add-Case $rows[16] (Test-Line $sdD 'KEEL:   WARNING: progress/nodes/W1.json held order at an earlier commit and no longer does - a keel older than this one rewrote it. Place it again with: order -Id W1 -After <id>') 'an older keel renamed W1 and dropped its order'
    Save-Push $sA.Dir 'older keel'
    Add-Ph $sA 'W2.5' 5
    Invoke-X $sA @('order', '-Id', 'W2.5', '-Last') -XMust | Out-Null
    Invoke-X $sA @('set-stage', '-Phase', 'W2.5', '-Stage', 'grounding') -XMust | Out-Null
    Invoke-X $sA @('hand-over', '-Phase', 'W2.5', '-To', $pidB, '-Detail', 'fixture') -XMust | Out-Null
    $sdHc = Invoke-X $sA @('status')
    Add-Case $rows[19] ((-not (Test-LineRe $sdHc 'continues W2\.5, which held a place')) -and ($null -ne (Get-Content -Raw -LiteralPath (Join-Path $sA.Dir 'progress\phases\W2.5b\phase.json') | ConvertFrom-Json).PSObject.Properties['order'])) 'this keel hands W2.5 over and W2.5b keeps the place'
    Add-Ph $sA 'W2.6' 6
    Invoke-X $sA @('order', '-Id', 'W2.6', '-Last') -XMust | Out-Null
    Invoke-X $sA @('set-stage', '-Phase', 'W2.6', '-Stage', 'grounding') -XMust | Out-Null
    Invoke-X $sA @('hand-over', '-Phase', 'W2.6', '-To', $pidB, '-Detail', 'fixture') -XWrapper $oldWrapper -XMust | Out-Null
    $sdH = Invoke-X $sA @('status')
    Add-Case $rows[18] (Test-Line $sdH 'KEEL:   WARNING: W2.6b continues W2.6, which held a place in the order, but holds none itself - a keel older than this one handed it over. Place it again with: order -Id W2.6b -After <id>') 'an older keel handed W2.6 over without its place'
} catch { Set-RowsFailed $rows $_ }

# ================================================================ KIND ==
# Planning and re-planning as phases: the hold, the planning phase W<n>.0, -Express, a planning
# workstream, D27's first workstream, and the same in a project that shares its progress. Ids of ten
# or more are built at run time, because the history check refuses them as literals in this repo.
function Get-PhaseSig {
    # A phase's gates, iteration count and verify binding, serialised, from a state file.
    param($PsFx, [string]$PsId)
    $psP = @((Read-StateObj $PsFx).phases | Where-Object { $_.id -eq $PsId })[0]
    return (@($psP.gates | ConvertTo-Json -Depth 12 -Compress), [string]$psP.iterations) -join '|'
}
function Get-Phase { param($GpFx, [string]$GpId) return @((Read-StateObj $GpFx).phases | Where-Object { $_.id -eq $GpId })[0] }
function Get-Node { param($GnFx, [string]$GnId) return @((Read-StateObj $GnFx).nodes | Where-Object { $_.id -eq $GnId })[0] }
function Test-Has { param($ThObj, [string]$ThKey) return ($null -ne $ThObj -and $null -ne $ThObj.PSObject.Properties[$ThKey] -and $null -ne $ThObj.$ThKey) }
function Start-Verify {
    # Takes a phase through ground to implement and records verify INCONCLUSIVE, so it stays at
    # 'verifying' and carries a verify binding.
    param($SvFx, [string]$SvPhase)
    $svDir = Join-Path $SvFx.Home ".keel\projects\$($SvFx.Slug)\phases\$SvPhase"
    New-Item -ItemType Directory -Path $svDir -Force | Out-Null
    $svEnc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $svDir 'grounding.md'), "Measured: fixture$($nl)$($nl)Not read: nothing else$nl", $svEnc)
    [System.IO.File]::WriteAllText((Join-Path $svDir 'investigation.md'), "Positive control: fixture$nl", $svEnc)
    [System.IO.File]::WriteAllText((Join-Path $svDir 'plan.md'), "## Changes$($nl)$($nl)- the fixture file$nl", $svEnc)
    [System.IO.File]::WriteAllText((Join-Path $svDir 'act-log.md'), "Done by: Fixture Person$($nl)Done on: 2026-01-01$($nl)Evidence: fixture$nl", $svEnc)
    [System.IO.File]::WriteAllText((Join-Path $svDir 'verify-report.md'), "| $SvPhase-C1 | INCONCLUSIVE | run-by: agent |$($nl)$($nl)Positive control: fixture$nl", $svEnc)
    foreach ($svG in @('ground', 'investigate', 'plan', 'implement')) { Invoke-X $SvFx @('record-verdict', '-Phase', $SvPhase, '-Gate', $svG, '-Verdict', $GateVerdict[$svG]) -XMust | Out-Null }
    Invoke-X $SvFx @('record-verdict', '-Phase', $SvPhase, '-Gate', 'verify', '-Verdict', 'INCONCLUSIVE') -XMust | Out-Null
}

# ---- C6: the record's Case 1, a re-plan holding its workstream in a project with no order
$rows = @('KIND-c6-control-before', 'KIND-c6-binding-present', 'KIND-c6-block', 'KIND-c6-held-untouched-open', 'KIND-c6-resumes', 'KIND-c6-held-untouched-after')
try {
    $k1 = New-Fx 'k1' $hM; Add-Ws $k1 'W1' 'Team triage'
    Add-Ph $k1 'W1.1' 1
    Invoke-X $k1 @('add-phase', '-Phase', 'W1.2', '-Scope', 'Team triage: the board', '-Actor', 'self', '-RunOrder', '2') -XMust | Out-Null
    Invoke-X $k1 @('add-phase', '-Phase', 'W1.3', '-Scope', 'phase W1.3', '-Actor', 'agent', '-RunOrder', '3') -XMust | Out-Null
    Invoke-X $k1 @('add-phase', '-Phase', 'W1.4', '-Scope', 'phase W1.4', '-Actor', 'self', '-RunOrder', '4') -XMust | Out-Null
    Complete-Phase $k1 'W1.1'
    Start-Verify $k1 'W1.2'
    $k1s0 = Invoke-X $k1 @('status')
    Add-Case $rows[0] ((Test-Line $k1s0 'KEEL:   next: W1.2  (Team triage: the board)') -and -not (Test-LineRe $k1s0 'held')) "no re-plan: $(Get-NextLine $k1s0)"
    $k1p = Get-Phase $k1 'W1.2'
    Add-Case $rows[1] ((Test-Has $k1p.gates 'verify') -and (Test-Has $k1p.gates.verify 'binding') -and [string]$k1p.stage -eq 'verifying') "W1.2 at $($k1p.stage) with a verify binding: $(Test-Has $k1p.gates.verify 'binding')"
    $k1Sig0 = Get-PhaseSig $k1 'W1.2'
    New-Item -ItemType Directory -Path (Join-Path $k1.Dir 'plan\prompts') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $k1.Dir 'plan\prompts\W1.5-prompt.md'), "fixture$nl")
    Invoke-X $k1 @('add-phase', '-Phase', 'W1.5', '-Kind', 'replan', '-Scope', 'Re-plan W1: amend CHARTER.md and the W1 spec after the triage decisions', '-Actor', 'agent', '-RunOrder', '5', '-PromptPath', 'plan/prompts/W1.5-prompt.md') -XMust | Out-Null
    $k1s1 = Invoke-X $k1 @('status')
    $k1Want = @(
        '  W1.1      #1        agent     delivered      ',
        '  W1.2      #2        self      verifying      held by re-plan W1.5',
        '  W1.3      #3        agent     planned        held by re-plan W1.5',
        '  W1.4      #4        self      planned        held by re-plan W1.5',
        '  W1.5      #5        agent     planned        re-plan',
        '',
        'KEEL:   next: W1.5  [re-plan]  (Re-plan W1: amend CHARTER.md and the W1 spec after the triage decisions)',
        'KEEL:         brief: plan/prompts/W1.5-prompt.md',
        'KEEL:   W1.2 is held at verifying by re-plan W1.5; it resumes there once W1.5 is delivered.')
    $k1Lines = @($k1s1.Lines)
    $k1At = [array]::IndexOf($k1Lines, $k1Want[0])
    $k1Ok = $k1At -ge 0 -and ($k1At + $k1Want.Count) -le $k1Lines.Count
    if ($k1Ok) { for ($k1I = 0; $k1I -lt $k1Want.Count; $k1I++) { if ($k1Lines[$k1At + $k1I] -cne $k1Want[$k1I]) { $k1Ok = $false } } }
    Add-Case $rows[2] $k1Ok "the Case 1 block, line for line: $(Get-NextLine $k1s1)"
    Add-Case $rows[3] ((Get-PhaseSig $k1 'W1.2') -ceq $k1Sig0) 'W1.2 gates, iterations and binding unchanged while the re-plan is open'
    Complete-Phase $k1 'W1.5'
    $k1s2 = Invoke-X $k1 @('status')
    Add-Case $rows[4] ((Test-Line $k1s2 'KEEL:   next: W1.2  (Team triage: the board)') -and -not (Test-LineRe $k1s2 'held by re-plan') -and [string](Get-Phase $k1 'W1.2').stage -eq 'verifying') "re-plan delivered: $(Get-NextLine $k1s2)"
    Add-Case $rows[5] ((Get-PhaseSig $k1 'W1.2') -ceq $k1Sig0) 'W1.2 gates, iterations and binding unchanged after the re-plan is delivered'
} catch { Set-RowsFailed $rows $_ }

# ---- C7: the record's Case 2, a placed planning phase that needs another phase
$rows = @('KIND-c7-case2-before', 'KIND-c7-case2-after')
try {
    $k2 = New-Fx 'k2' $hM; Add-Ws $k2 'W1' 'Alpha'; Add-Ph $k2 'W1.1' 1; Add-Ph $k2 'W1.2' 2; Add-Ph $k2 'W1.3' 3
    Complete-Phase $k2 'W1.1'
    Invoke-X $k2 @('order', '-Set', 'W1') -XMust | Out-Null
    Add-Ws $k2 'W2' 'Beta'
    # A wrapper that creates no W2.0 gets one registered, so the rows below fail on their own lines.
    if ($null -eq (Get-Phase $k2 'W2.0')) { Invoke-X $k2 @('add-phase', '-Phase', 'W2.0', '-Kind', 'plan', '-Scope', 'Plan W2 - Beta', '-Actor', 'agent', '-RunOrder', '0') -XMust | Out-Null }
    Invoke-X $k2 @('order', '-Id', 'W2.0', '-Before', 'W1') -XMust | Out-Null
    Invoke-X $k2 @('revise-phase', '-Phase', 'W2.0', '-Needs', 'W1.2') -XMust | Out-Null
    $k2a = Invoke-X $k2 @('status')
    Add-Case $rows[0] ((Test-Line $k2a 'KEEL:   next: W1.2  (phase W1.2)') -and (Test-Line $k2a 'KEEL:   W2.0 waits on W1.2 (planned)')) "before W1.2 delivers: $(Get-NextLine $k2a)"
    Complete-Phase $k2 'W1.2'
    $k2b = Invoke-X $k2 @('status')
    Add-Case $rows[1] (Test-Line $k2b 'KEEL:   next: W2.0  [plan]  (Plan W2 - Beta)') "after: $(Get-NextLine $k2b)"
} catch { Set-RowsFailed $rows $_ }

# ---- C7: the record's Case 4, a placed phase, a planning workstream's re-plan, needs and close-outs
$rows = @('KIND-c7-case4-block', 'KIND-c7-case4-step1', 'KIND-c7-case4-step2-close', 'KIND-c7-case4-step3-replan', 'KIND-c7-case4-step4-close', 'KIND-c7-case4-step5')
try {
    $wX = @{}; foreach ($kN in 2..14) { $wX[$kN] = 'W' + [string]$kN }
    $k4 = New-Fx 'k4' $hM
    Add-Ws $k4 $wX[2] 'Two'
    foreach ($kN in 3..13) { Add-Ws $k4 $wX[$kN] ('ws ' + [string]$kN) }
    # A wrapper that knows no planning workstream refuses it with no -Goals; it is then added with a
    # goal, so the rows below fail on their own lines rather than on the setup.
    $k4Pl = Invoke-X $k4 @('add-workstream', '-Id', $wX[14], '-Title', 'The re-planning session', '-Parent', 'root', '-Kind', 'planning')
    if ($k4Pl.Code -ne 0) { Add-Ws $k4 $wX[14] 'The re-planning session' }
    Invoke-X $k4 @('add-phase', '-Phase', 'W2.1', '-Scope', 'Freeze the benchmark workload and the scoring rubric before any provider is read', '-Actor', 'agent', '-RunOrder', '1') -XMust | Out-Null
    Add-Ph $k4 'W2.2' 2
    foreach ($kP in 1..3) { Add-Ph $k4 ($wX[13] + '.' + [string]$kP) $kP }
    Invoke-X $k4 @('add-phase', '-Phase', ($wX[14] + '.1'), '-Kind', 'replan', '-Scope', 'Re-plan the order after the first workstreams', '-Actor', 'agent', '-RunOrder', '1') -XMust | Out-Null
    $k4Set = @('W2.1', $wX[13], $wX[14], 'W2', 'W3', 'W4', 'W5', $wX[10], 'W6', 'W7', 'W8', 'W9', $wX[11], $wX[12]) -join ','
    Invoke-X $k4 @('order', '-Set', $k4Set) -XMust | Out-Null
    Invoke-X $k4 @('revise-phase', '-Phase', ($wX[13] + '.1'), '-Needs', 'W2.1') -XMust | Out-Null
    Invoke-X $k4 @('revise-phase', '-Phase', ($wX[14] + '.1'), '-Needs', $wX[13]) -XMust | Out-Null
    Invoke-X $k4 @('revise-phase', '-Phase', 'W2.2', '-Needs', ($wX[13] + ',' + $wX[14])) -XMust | Out-Null
    $k4a = Invoke-X $k4 @('status')
    $k4Open13 = "open: $($wX[13]).1 planned; $($wX[13]).2 planned; $($wX[13]).3 planned"
    $k4Want = @(
        'KEEL:   next: W2.1  (Freeze the benchmark workload and the scoring rubric before any provider is read)',
        "KEEL:   $($wX[13]).1 waits on W2.1 (planned)",
        "KEEL:   $($wX[14]).1 waits on $($wX[13]) (workstream PLANNED; $k4Open13)",
        "KEEL:   W2.2 waits on $($wX[13]) (workstream PLANNED; $k4Open13)",
        "KEEL:   W2.2 waits on $($wX[14]) (workstream PLANNED; open: $($wX[14]).1 planned)")
    $k4L = @($k4a.Lines); $k4At = [array]::IndexOf($k4L, $k4Want[0])
    $k4Ok = $k4At -ge 0 -and ($k4At + $k4Want.Count) -le $k4L.Count -and -not (Test-LineRe $k4a 'next is ambiguous')
    if ($k4Ok) { for ($k4I = 0; $k4I -lt $k4Want.Count; $k4I++) { if ($k4L[$k4At + $k4I] -cne $k4Want[$k4I]) { $k4Ok = $false } } }
    Add-Case $rows[0] $k4Ok "the Case 4 block, line for line: $(Get-NextLine $k4a)"
    Complete-Phase $k4 'W2.1'
    $k4b = Invoke-X $k4 @('status')
    Add-Case $rows[1] (Test-Line $k4b "KEEL:   next: $($wX[13]).1  (phase $($wX[13]).1)") "W2.1 delivered: $(Get-NextLine $k4b)"
    foreach ($kP in 1..3) { Complete-Phase $k4 ($wX[13] + '.' + [string]$kP) }
    $k4c = Invoke-X $k4 @('status')
    Add-Case $rows[2] (Test-Line $k4c "KEEL:   next: close $($wX[13])  (ws 13 - every phase finished)") "its phases finished: $(Get-NextLine $k4c)"
    Invoke-X $k4 @('close', '-Ws', $wX[13]) -XMust | Out-Null
    $k4d = Invoke-X $k4 @('status')
    Add-Case $rows[3] (Test-Line $k4d "KEEL:   next: $($wX[14]).1  [re-plan]  (Re-plan the order after the first workstreams)") "closed: $(Get-NextLine $k4d)"
    Complete-Phase $k4 ($wX[14] + '.1')
    $k4e = Invoke-X $k4 @('status')
    Add-Case $rows[4] (Test-Line $k4e "KEEL:   next: close $($wX[14])  (The re-planning session - every phase finished)") "re-plan delivered: $(Get-NextLine $k4e)"
    Invoke-X $k4 @('close', '-Ws', $wX[14]) -XMust | Out-Null
    $k4f = Invoke-X $k4 @('status')
    Add-Case $rows[5] (Test-Line $k4f 'KEEL:   next: W2.2  (phase W2.2)') "planning workstream closed: $(Get-NextLine $k4f)"
} catch { Set-RowsFailed $rows $_ }

# ---- C7: what add-workstream creates
$rows = @('KIND-c7-first-placed', 'KIND-c7-first-named', 'KIND-c7-ordered-creates', 'KIND-c7-express-none', 'KIND-c7-planning-none',
          'KIND-c7-control-98', 'KIND-c7-unordered-none', 'KIND-c7-epic-first', 'KIND-c7-tree', 'KIND-c7-revise-ws-kind', 'KIND-c7-revise-ws-plan-phase')
try {
    $k7 = New-Fx 'k7' $hM -FxFresh
    Add-Ws $k7 'W1' 'Alpha'
    $k7n1 = Get-Node $k7 'W1'; $k7p0 = Get-Phase $k7 'W1.0'
    Add-Case $rows[0] ((Test-Has $k7n1 'order') -and [decimal]$k7n1.order -eq 1 -and $null -ne $k7p0 -and [string]$k7p0.kind -eq 'plan' -and [int]$k7p0.runOrder -eq 0) "a project's first workstream: order $(if (Test-Has $k7n1 'order') { $k7n1.order } else { 'none' }), W1.0 $(if ($null -ne $k7p0) { 'kind ' + $k7p0.kind } else { 'missing' })"
    $k7s = Invoke-X $k7 @('status')
    Add-Case $rows[1] (Test-Line $k7s 'KEEL:   next: W1.0  [plan]  (Plan W1 - Alpha)') "first: $(Get-NextLine $k7s)"
    Add-Ws $k7 'W2' 'Beta'
    $k7p20 = Get-Phase $k7 'W2.0'
    Add-Case $rows[2] ($null -ne $k7p20 -and [string]$k7p20.kind -eq 'plan' -and [string]$k7p20.scope -ceq 'Plan W2 - Beta') "an ordered project's next workstream: W2.0 $(if ($null -ne $k7p20) { $k7p20.scope } else { 'missing' })"
    $k7x = Invoke-X $k7 @('add-workstream', '-Id', 'W3', '-Title', 'Gamma', '-Parent', 'root', '-Goals', 'G1', '-Express')
    Add-Case $rows[3] ($k7x.Code -eq 0 -and $null -eq (Get-Phase $k7 'W3.0') -and (Test-Has (Get-Node $k7 'W3') 'order')) "-Express: exit $($k7x.Code), placed, and no W3.0"
    $k7pl = Invoke-X $k7 @('add-workstream', '-Id', 'W4', '-Title', 'Decompose', '-Parent', 'root', '-Kind', 'planning')
    $k7n4 = Get-Node $k7 'W4'
    Add-Case $rows[4] ($k7pl.Code -eq 0 -and $null -eq (Get-Phase $k7 'W4.0') -and $null -ne $k7n4 -and [string]$k7n4.kind -eq 'planning' -and @($k7n4.goals).Count -eq 0) "-Kind planning with no -Goals: exit $($k7pl.Code), no W4.0"
    $k798 = Invoke-X $k7 @('add-workstream', '-Id', 'W5', '-Title', 'No goal', '-Parent', 'root')
    Add-Case $rows[5] ($k798.Code -eq 98 -and $null -eq (Get-Node $k7 'W5')) "a delivery workstream with no -Goals: exit $($k798.Code)"
    $k7u = New-Fx 'k7u' $hM; Add-Ws $k7u 'W1' 'Alpha'; Add-Ws $k7u 'W2' 'Beta'
    $k7uS = Read-StateObj $k7u
    Add-Case $rows[6] (@($k7uS.phases).Count -eq 0 -and -not (Test-Has (Get-Node $k7u 'W2') 'order')) 'a project holding workstreams and no order: W2 gets no order and no W2.0'
    $k7e = New-Fx 'k7e' $hM -FxFresh
    Invoke-X $k7e @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'the first workstream') -XMust | Out-Null
    $k7eNoOrder = -not ((Get-Content -Raw -LiteralPath (Get-StateFile $k7e)) -match '"order"')
    Add-Ws $k7e 'W1' 'Alpha' 'E1'
    $k7e1 = Get-Node $k7e 'W1'
    Add-Case $rows[7] ($k7eNoOrder -and (Test-Has $k7e1 'order') -and [decimal]$k7e1.order -eq 1 -and $null -ne (Get-Phase $k7e 'W1.0')) "add-epic writes no order ($k7eNoOrder); the first workstream under it at 1 with W1.0"
    $k7t = Invoke-X $k7 @('tree')
    Add-Case $rows[8] ((Test-LineRe $k7t 'W1\.0 \[phase\] Plan W1 - Alpha  actor:agent  planned  kind:plan') -and (Test-LineRe $k7t 'W4 \[workstream, planning\] Decompose  \[PLANNED\]')) 'tree: kind:plan on W1.0, [workstream, planning] on W4'
    # revise-workstream -Kind on a workstream with no goal: a delivery workstream needs one (98), and
    # with -Goals it is set, its key kept as 'delivery'; on one goal, back to planning is refused (98).
    $k7r1 = Invoke-X $k7 @('revise-workstream', '-Id', 'W4', '-Kind', 'delivery')
    $k7r2 = Invoke-X $k7 @('revise-workstream', '-Id', 'W4', '-Kind', 'delivery', '-Goals', 'G1')
    $k7r3 = Invoke-X $k7 @('revise-workstream', '-Id', 'W4', '-Kind', 'planning')
    $k7n4b = Get-Node $k7 'W4'
    Add-Case $rows[9] ($k7r1.Code -eq 98 -and $k7r2.Code -eq 0 -and $k7r3.Code -eq 98 -and (Test-Has $k7n4b 'kind') -and [string]$k7n4b.kind -eq 'delivery' -and @($k7n4b.goals) -contains 'G1') "no goal, -Kind delivery: exit $($k7r1.Code); with -Goals G1: exit $($k7r2.Code); back to planning with a goal: exit $($k7r3.Code)"
    # A planning workstream holding a planning phase of another number than W<n>.0 is not made a
    # delivery workstream (93); the control is the row above, where one with no phases is.
    $k7p6 = Invoke-X $k7 @('add-workstream', '-Id', 'W6', '-Title', 'Plan six', '-Parent', 'root', '-Kind', 'planning')
    $k7p61 = Invoke-X $k7 @('add-phase', '-Phase', 'W6.1', '-Kind', 'plan', '-Scope', 'decompose six', '-Actor', 'agent', '-RunOrder', '1')
    $k7r6 = Invoke-X $k7 @('revise-workstream', '-Id', 'W6', '-Kind', 'delivery', '-Goals', 'G1')
    $k7n6 = Get-Node $k7 'W6'
    Add-Case $rows[10] ($k7p6.Code -eq 0 -and $k7p61.Code -eq 0 -and $k7r6.Code -eq 93 -and $null -ne $k7n6 -and (Test-Has $k7n6 'kind') -and [string]$k7n6.kind -eq 'planning') "planning W6 holding plan phase W6.1, -Kind delivery: exit $($k7r6.Code), W6 still planning"
} catch { Set-RowsFailed $rows $_ }

# ---- C8: the kinds in a project that shares its progress
$rows = @('KIND-c8-files', 'KIND-c8-owner-88', 'KIND-c8-owner-control', 'KIND-c8-close-next', 'KIND-c8-close-others', 'KIND-c8-unowned-control',
          'KIND-c8-replans-control', 'KIND-c8-replans-warning', 'KIND-c8-replans-later-unnamed', 'KIND-c8-drop-control', 'KIND-c8-drop-warning', 'KIND-c8-drop-restored',
          'KIND-c8-revise-default', 'KIND-c8-close-after-hand-over', 'KIND-c8-close-after-hand-over-others', 'KIND-c8-drop-ws-warning', 'KIND-c8-drop-ws-restored')
# Every step a wrapper without the kinds would refuse is made without -XMust, and the fixture takes
# the route such a wrapper allows, so against one each row fails on its own assertion.
function Read-JsonOrNull { param([string]$RjPath) if (Test-Path -LiteralPath $RjPath) { return ([System.IO.File]::ReadAllText($RjPath) | ConvertFrom-Json) } return $null }
try {
    $kRemote = Join-Path $scratch 'kremote.git'
    New-Item -ItemType Directory -Path $kRemote -Force | Out-Null
    Assert-G $kRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $kHA = Join-Path $scratch 'homes\KA'; $kHB = Join-Path $scratch 'homes\KB'
    foreach ($kHX in @($kHA, $kHB)) { New-Item -ItemType Directory -Path $kHX -Force | Out-Null }
    $kA = New-Fx 'ksh' $kHA 'KOK-A' -FxGit -FxUser 'Kind A' -FxFresh
    Assert-G $kA.Dir @('remote', 'add', 'origin', $kRemote) | Out-Null
    Add-Ws $kA 'W1' 'One'
    # W2 is to have no planning phase: -Express, or, on a wrapper that refuses -Express, plainly.
    $kX2 = Invoke-X $kA @('add-workstream', '-Id', 'W2', '-Title', 'Two', '-Parent', 'root', '-Goals', 'G1', '-Express')
    if ($kX2.Code -ne 0) { Add-Ws $kA 'W2' 'Two' }
    Add-Ph $kA 'W1.1' 1; Add-Ph $kA 'W2.1' 1
    Save-Commit $kA.Dir 'project'
    Invoke-X $kA @('share-progress') -XMust | Out-Null
    Save-Commit $kA.Dir 'shared'
    Assert-G $kA.Dir @('push', '-q', '-u', 'origin', 'main') | Out-Null
    $kBDir = Join-Path $scratch "kcloneB\$($kA.Slug)"
    New-Item -ItemType Directory -Path (Join-Path $scratch 'kcloneB') -Force | Out-Null
    Assert-G (Join-Path $scratch 'kcloneB') @('clone', '-q', $kRemote, $kA.Slug) | Out-Null
    foreach ($kbc in @(@('user.name', 'Kind B'), @('user.email', 'suite@example.invalid'), @('pull.rebase', 'false'), @('core.autocrlf', 'false'))) { Assert-G $kBDir @('config', $kbc[0], $kbc[1]) | Out-Null }
    $kB = [pscustomobject]@{ Dir = $kBDir; Home = $kHB; Machine = 'KOK-B'; Slug = $kA.Slug; Fresh = $true }
    Invoke-X $kB @('join') -XMust | Out-Null
    Save-Push $kB.Dir 'B joins'
    Assert-G $kA.Dir @('pull', '-q', '--no-edit') | Out-Null
    $kPeople = @(Get-ChildItem -LiteralPath (Join-Path $kA.Dir 'progress\people') -Filter '*.json' | ForEach-Object { [System.IO.File]::ReadAllText($_.FullName) | ConvertFrom-Json })
    $kPidA = [string](@($kPeople | Where-Object { @($_.machines) -contains (Get-HomeCode $kA.Home) })[0].id)
    $kPidB = [string](@($kPeople | Where-Object { @($_.machines) -contains (Get-HomeCode $kB.Home) })[0].id)

    # files carry kind
    Invoke-X $kA @('add-workstream', '-Id', 'W3', '-Title', 'Plan more', '-Parent', 'root', '-Kind', 'planning') | Out-Null
    $kN3 = Read-JsonOrNull (Join-Path $kA.Dir 'progress\nodes\W3.json')
    $kP10 = Read-JsonOrNull (Join-Path $kA.Dir 'progress\phases\W1.0\phase.json')
    $kN1 = Read-JsonOrNull (Join-Path $kA.Dir 'progress\nodes\W1.json')
    Add-Case $rows[0] ($null -ne $kN3 -and $null -ne $kP10 -and (Test-Has $kN3 'kind') -and [string]$kN3.kind -eq 'planning' -and (Test-Has $kP10 'kind') -and [string]$kP10.kind -eq 'plan' -and $null -eq $kN1.PSObject.Properties['kind']) 'W3.json kind planning, W1.0 phase.json kind plan, W1.json (delivery) no kind key'
    Save-Push $kA.Dir 'planning workstream'
    Assert-G $kB.Dir @('pull', '-q', '--no-edit') | Out-Null

    # a planning phase is owned like any phase
    $k88 = Invoke-X $kB @('set-stage', '-Phase', 'W1.0', '-Stage', 'grounding')
    Add-Case $rows[1] ($k88.Code -eq 88) "B starts A's W1.0: exit $($k88.Code)"
    $k0 = Invoke-X $kA @('set-stage', '-Phase', 'W1.0', '-Stage', 'grounding')
    Add-Case $rows[2] ($k0.Code -eq 0) "A starts its own W1.0: exit $($k0.Code)"

    # a derived close-out belongs to the owner of W<n>.0
    Add-Ws $kA 'W4' 'Four'
    if ($null -ne (Read-JsonOrNull (Join-Path $kA.Dir 'progress\phases\W4.0\phase.json'))) { Complete-Phase $kA 'W4.0' } else { Add-Ph $kA 'W4.1' 1; Complete-Phase $kA 'W4.1' }
    Invoke-X $kA @('order', '-Id', 'W4', '-First') -XMust | Out-Null
    Complete-Phase $kA 'W2.1'
    Invoke-X $kA @('order', '-Id', 'W2', '-After', 'W4') -XMust | Out-Null
    Save-Push $kA.Dir 'close-outs'
    Assert-G $kB.Dir @('pull', '-q', '--no-edit') | Out-Null
    $kSA = Invoke-X $kA @('status'); $kSB = Invoke-X $kB @('status')
    Add-Case $rows[3] (Test-Line $kSA 'KEEL:   next: close W4  (Four - every phase finished)') "A owns W4.0: $(Get-NextLine $kSA)"
    Add-Case $rows[4] ((Test-LineRe $kSB "^KEEL:   others: .*\($kPidA\): close W4") -and -not (Test-LineRe $kSB '^KEEL:   next: close W4')) "B sees it on others: $(@(@($kSB.Lines) | Where-Object { $_ -like 'KEEL:   others:*' }) -join ' ')"
    Add-Case $rows[5] ((Test-LineRe $kSA '^KEEL:   unowned: .*close W2 \(Two\)') -and (Test-LineRe $kSB '^KEEL:   unowned: .*close W2 \(Two\)') -and -not (Test-LineRe $kSA 'unowned: .*close W4')) 'W2 has no W2.0: its close-out is on unowned: in both clones'

    # two open re-plans of one workstream, one from each clone
    Invoke-X $kA @('add-phase', '-Phase', 'W1.5', '-Kind', 'replan', '-Scope', 're-plan from A', '-Actor', 'agent', '-RunOrder', '5') -XMust | Out-Null
    $kRA = Invoke-X $kA @('status')
    Add-Case $rows[6] (-not (Test-LineRe $kRA 'open re-plans of')) 'one re-plan: no warning'
    Start-Sleep -Seconds 2
    Invoke-X $kB @('add-phase', '-Phase', 'W1.6', '-Kind', 'replan', '-Scope', 're-plan from B', '-Actor', 'agent', '-RunOrder', '6') -XMust | Out-Null
    Sync-Pair $kA.Dir $kB.Dir 'two re-plans'
    $kRA2 = Invoke-X $kA @('status'); $kRB2 = Invoke-X $kB @('status')
    Add-Case $rows[7] (Test-Line $kRA2 'KEEL:   WARNING: after a merge, W1.5 and W1.6 are both open re-plans of W1, so W1.6, the later, is not named as next. Abandon one, or deliver W1.5 first.') 'merged: the warning names both'
    Add-Case $rows[8] ((-not (Test-LineRe $kRB2 '^KEEL:   next: W1\.6')) -and -not (Test-LineRe $kRA2 '^KEEL:   others: .*W1\.6')) "W1.6 named nowhere: B $(Get-NextLine $kRB2)"
    Invoke-X $kB @('abandon', '-Phase', 'W1.6', '-Detail', 'fixture: one re-plan stands') -XMust | Out-Null
    Save-Push $kB.Dir 'one re-plan stands'
    Assert-G $kA.Dir @('pull', '-q', '--no-edit') | Out-Null

    # a keel older than this one drops kind
    Invoke-X $kA @('add-goal', '-Id', 'G2', '-Text', 'another goal') -XWrapper $oldWrapper -XMust | Out-Null
    $kDC = Invoke-X $kA @('status')
    Add-Case $rows[9] (-not (Test-LineRe $kDC 'held kind')) 'an older keel writing a goal leaves every kind intact: no warning'
    Invoke-X $kA @('revise-phase', '-Phase', 'W1.5', '-Scope', 're-plan from A, renamed') -XWrapper $oldWrapper -XMust | Out-Null
    Save-Commit $kA.Dir 'older keel'
    $kDW = Invoke-X $kA @('status')
    Add-Case $rows[10] (Test-Line $kDW "KEEL:   WARNING: progress/phases/W1.5/phase.json held kind 'replan' at an earlier commit and no longer does - a keel older than this one rewrote it. Restore it with: revise-phase -Phase W1.5 -Kind replan") 'an older keel renamed W1.5 and dropped its kind'
    $kRs = Invoke-X $kA @('revise-phase', '-Phase', 'W1.5', '-Kind', 'replan')
    $kDR = Invoke-X $kA @('status')
    Add-Case $rows[11] ($kRs.Code -eq 0 -and -not (Test-LineRe $kDR 'held kind') -and (Test-LineRe $kDR 'W1\.1 .*held by re-plan W1\.5')) "revise-phase -Kind replan restores it: exit $($kRs.Code)"
    Save-Commit $kA.Dir 'kind restored'

    # this keel setting a kind back to the default is not read as an older keel's drop
    $kRd = Invoke-X $kA @('revise-phase', '-Phase', 'W1.5', '-Kind', 'deliver')
    Save-Commit $kA.Dir 'kind set to deliver'
    $kRdS = Invoke-X $kA @('status')
    $kP15 = Read-JsonOrNull (Join-Path $kA.Dir 'progress\phases\W1.5\phase.json')
    Add-Case $rows[12] ($kRd.Code -eq 0 -and -not (Test-LineRe $kRdS 'held kind') -and -not (Test-LineRe $kRdS 'held by re-plan') -and (Test-Has $kP15 'kind') -and [string]$kP15.kind -eq 'deliver') "revise-phase -Kind deliver: exit $($kRd.Code), no drop warning, W1.1 no longer held, the key kept as deliver"
    Save-Push $kA.Dir 'A done with W1.5'
    Assert-G $kB.Dir @('pull', '-q', '--no-edit') | Out-Null

    # a close-out follows its planning phase's hand-over
    Add-Ws $kA 'W6' 'Six'
    Invoke-X $kA @('set-stage', '-Phase', 'W6.0', '-Stage', 'grounding') | Out-Null
    Invoke-X $kA @('hand-over', '-Phase', 'W6.0', '-To', $kPidB, '-Detail', 'fixture: B finishes the planning') | Out-Null
    Save-Push $kA.Dir 'W6.0 handed over'
    Assert-G $kB.Dir @('pull', '-q', '--no-edit') | Out-Null
    if ($null -ne (Read-JsonOrNull (Join-Path $kB.Dir 'progress\phases\W6.0b\phase.json'))) { Complete-Phase $kB 'W6.0b' }
    Save-Push $kB.Dir 'B finishes W6.0b'
    Assert-G $kA.Dir @('pull', '-q', '--no-edit') | Out-Null
    $kHoB = Invoke-X $kB @('status'); $kHoA = Invoke-X $kA @('status')
    Add-Case $rows[13] (Test-Line $kHoB 'KEEL:   next: close W6  (Six - every phase finished)') "B finished the handed-over W6.0b: $(Get-NextLine $kHoB)"
    Add-Case $rows[14] ((Test-LineRe $kHoA "^KEEL:   others: .*\($kPidB\): close W6") -and -not (Test-LineRe $kHoA 'unowned: .*close W6')) "A sees it on B's others: $(@(@($kHoA.Lines) | Where-Object { $_ -like 'KEEL:   others:*' }) -join ' ')"

    # an older keel drops a planning workstream's kind, and the command the warning names restores it
    Invoke-X $kA @('revise-workstream', '-Id', 'W3', '-Title', 'Plan more, renamed') -XWrapper $oldWrapper | Out-Null
    Save-Commit $kA.Dir 'older keel renames W3'
    $kWs1 = Invoke-X $kA @('status')
    Add-Case $rows[15] (Test-Line $kWs1 "KEEL:   WARNING: progress/nodes/W3.json held kind 'planning' at an earlier commit and no longer does - a keel older than this one rewrote it. Restore it with: revise-workstream -Id W3 -Kind planning") 'an older keel renamed the planning workstream W3 and dropped its kind'
    $kWsR = Invoke-X $kA @('revise-workstream', '-Id', 'W3', '-Kind', 'planning')
    $kWs2 = Invoke-X $kA @('status')
    $kN3b = Read-JsonOrNull (Join-Path $kA.Dir 'progress\nodes\W3.json')
    Add-Case $rows[16] ($kWsR.Code -eq 0 -and -not (Test-LineRe $kWs2 'held kind') -and (Test-Has $kN3b 'kind') -and [string]$kN3b.kind -eq 'planning') "revise-workstream -Id W3 -Kind planning on a workstream with no goal: exit $($kWsR.Code), the warning gone"
} catch { Set-RowsFailed $rows $_ }

# ============================================================= PLANNED ==
# A needed workstream's planning phase and the rows it registers are the plan a need on the
# workstream was declared against, not a revision of it; and the document of an epic above a phase's
# workstream is exempt from the verify binding. Stamps are to the second, so each step that must land
# after a need sleeps past it, and the C1 rows assert that timing from the state file themselves.
$plRevRe = 'which was revised after the need was declared'
function Get-PlTicks {
    # A stored stamp as UTC ticks, or 0: a per-machine stamp carries no offset and reads as local.
    param($PtVal)
    if ($null -eq $PtVal) { return [long]0 }
    if ($PtVal -is [datetime]) { return ([DateTimeOffset]$PtVal).UtcTicks }
    $ptOut = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse([string]$PtVal, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeLocal, [ref]$ptOut)) { return $ptOut.UtcTicks }
    return [long]0
}
function Test-PlWarn {
    param($PwRes, [string]$PwWho, [string]$PwNeed)
    return (Test-LineRe $PwRes ('^KEEL:   WARNING: ' + [regex]::Escape($PwWho) + ' needs ' + [regex]::Escape($PwNeed) + ', ' + $plRevRe))
}

# ---- C1 and C2: the planning window, on a workstream need (W3) and a phase need (W4.1) at once
$rows = @('PLANNED-c1-plan-phase', 'PLANNED-c1-rows', 'PLANNED-c1-timing', 'PLANNED-c2-after', 'PLANNED-c2-noplan', 'PLANNED-c1-before-plan', 'PLANNED-c2-control-base')
try {
    $pl = New-Fx 'pl1' $hM -FxFresh
    Add-Ws $pl 'W1' 'Alpha'
    Invoke-X $pl @('add-workstream', '-Id', 'W2', '-Title', 'Beta', '-Parent', 'root', '-Goals', 'G1', '-Express') -XMust | Out-Null
    Add-Ws $pl 'W3' 'Gamma' 'root' @('-Needs', 'W2')
    Add-Ws $pl 'W4' 'Delta'
    Invoke-X $pl @('add-phase', '-Phase', 'W4.1', '-Scope', 'needs W2', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W2') -XMust | Out-Null
    Start-Sleep -Milliseconds 1200
    Invoke-X $pl @('add-phase', '-Phase', 'W2.0', '-Kind', 'plan', '-Scope', 'Plan W2 - Beta', '-Actor', 'agent', '-RunOrder', '0') -XMust | Out-Null
    $pl1 = Invoke-X $pl @('status')
    Start-Sleep -Milliseconds 1200
    Add-Ph $pl 'W2.1' 1
    $pl2 = Invoke-X $pl @('status')
    Add-Ph $pl 'W2.2' 2
    $pl3 = Invoke-X $pl @('status')
    Add-Case $rows[0] ((-not (Test-PlWarn $pl1 'W3' 'W2')) -and (-not (Test-PlWarn $pl1 'W4.1' 'W2'))) "after W2.0 is added: W3's warning $(Test-PlWarn $pl1 'W3' 'W2'), W4.1's $(Test-PlWarn $pl1 'W4.1' 'W2')"
    $plRowsWarn = @(@($pl2, $pl3) | Where-Object { (Test-PlWarn $_ 'W3' 'W2') -or (Test-PlWarn $_ 'W4.1' 'W2') }).Count
    Add-Case $rows[1] ($plRowsWarn -eq 0) "after W2.1 and after W2.2, statuses printing either warning: $plRowsWarn of 2"
    # The rows above can fail on a wrapper without the window only if each planning row was created
    # in a later second than both needs were declared: read it, so a row cannot pass on timing.
    $plSt = Read-StateObj $pl
    $plNeedAt = @()
    $plNeedAt += Get-PlTicks (@(@($plSt.nodes | Where-Object { $_.id -eq 'W3' })[0].needs)[0].at)
    $plNeedAt += Get-PlTicks (@(@($plSt.phases | Where-Object { $_.id -eq 'W4.1' })[0].needs)[0].at)
    $plLate = @()
    foreach ($plId in @('W2.0', 'W2.1', 'W2.2')) {
        $plC = Get-PlTicks @($plSt.phases | Where-Object { $_.id -eq $plId })[0].created
        if ($plC -le 0 -or @($plNeedAt | Where-Object { $_ -le 0 -or $_ -ge $plC }).Count -gt 0) { $plLate += $plId }
    }
    Add-Case $rows[2] ($plLate.Count -eq 0) "planning rows not created in a later second than both needs (so the rows above could not fail): $(if ($plLate.Count) { $plLate -join ', ' } else { 'none' })"
    # C2: once W2.0 is delivered, a phase added after it is a revision again.
    Complete-Phase $pl 'W2.0'
    Start-Sleep -Milliseconds 1200
    Add-Ph $pl 'W2.3' 3
    $pl4 = Invoke-X $pl @('status')
    Add-Case $rows[3] ((Test-PlWarn $pl4 'W3' 'W2') -and (Test-PlWarn $pl4 'W4.1' 'W2')) "W2.0 delivered, then W2.3 added: W3's warning $(Test-PlWarn $pl4 'W3' 'W2'), W4.1's $(Test-PlWarn $pl4 'W4.1' 'W2')"
    # C2: a needed workstream with no planning phase reads as before.
    Invoke-X $pl @('add-workstream', '-Id', 'W7', '-Title', 'Eta', '-Parent', 'root', '-Goals', 'G1', '-Express') -XMust | Out-Null
    Add-Ph $pl 'W7.1' 1
    Add-Ws $pl 'W8' 'Theta' 'root' @('-Needs', 'W7')
    Start-Sleep -Milliseconds 1200
    Add-Ph $pl 'W7.2' 2
    $pl5 = Invoke-X $pl @('status')
    Add-Case $rows[4] (Test-PlWarn $pl5 'W8' 'W7') "W7 has no planning phase; W7.2 added after W8's need: the warning $(Test-PlWarn $pl5 'W8' 'W7')"
    # A phase added after the need and before any planning phase is a revision, and a planning
    # phase registered later does not hide it, open or delivered.
    Invoke-X $pl @('add-workstream', '-Id', 'W5', '-Title', 'Epsilon', '-Parent', 'root', '-Goals', 'G1', '-Express') -XMust | Out-Null
    Add-Ws $pl 'W6' 'Zeta' 'root' @('-Needs', 'W5')
    Start-Sleep -Milliseconds 1200
    Add-Ph $pl 'W5.1' 1
    $pl6a = Invoke-X $pl @('status')
    Invoke-X $pl @('add-phase', '-Phase', 'W5.0', '-Kind', 'plan', '-Scope', 'Plan W5 - Epsilon', '-Actor', 'agent', '-RunOrder', '0') -XMust | Out-Null
    $pl6b = Invoke-X $pl @('status')
    Complete-Phase $pl 'W5.0'
    $pl6c = Invoke-X $pl @('status')
    Add-Case $rows[5] ((Test-PlWarn $pl6a 'W6' 'W5') -and (Test-PlWarn $pl6b 'W6' 'W5') -and (Test-PlWarn $pl6c 'W6' 'W5')) "W5.1 added after W6's need, before any planning phase: warned $(Test-PlWarn $pl6a 'W6' 'W5'); W5.0 then added: $(Test-PlWarn $pl6b 'W6' 'W5'); W5.0 delivered: $(Test-PlWarn $pl6c 'W6' 'W5')"
    # Control: the baseline wrapper warns as soon as W2.0 is added. A baseline that already holds
    # the planning window cannot stand for a wrapper without it, as when the working tree differs
    # from a HEAD that already ships it, so the control is not run there either.
    if ($baseSame) {
        Add-Case $rows[6] $true "not run$baseNote; the timing row above is what shows the C1 rows could fail"
    }
    elseif ([System.IO.File]::ReadAllText($baseWrapper) -cmatch '# THE PLANNING WINDOW\.') {
        Add-Case $rows[6] $true "not run (the baseline wrapper at -BaseRef '$BaseRef' already holds the planning window); the timing row above is what shows the C1 rows could fail"
    }
    else {
        $plb = New-Fx 'pl1b' $hM -FxFresh
        Invoke-X $plb @('add-workstream', '-Id', 'W1', '-Title', 'Alpha', '-Parent', 'root', '-Goals', 'G1') -XWrapper $baseWrapper -XMust | Out-Null
        Invoke-X $plb @('add-workstream', '-Id', 'W2', '-Title', 'Beta', '-Parent', 'root', '-Goals', 'G1', '-Express') -XWrapper $baseWrapper -XMust | Out-Null
        Invoke-X $plb @('add-workstream', '-Id', 'W3', '-Title', 'Gamma', '-Parent', 'root', '-Goals', 'G1', '-Needs', 'W2') -XWrapper $baseWrapper -XMust | Out-Null
        Start-Sleep -Milliseconds 1200
        Invoke-X $plb @('add-phase', '-Phase', 'W2.0', '-Kind', 'plan', '-Scope', 'Plan W2 - Beta', '-Actor', 'agent', '-RunOrder', '0') -XWrapper $baseWrapper -XMust | Out-Null
        $plbS = Invoke-X $plb @('status') -XWrapper $baseWrapper
        Add-Case $rows[6] (Test-PlWarn $plbS 'W3' 'W2') "the baseline wrapper, after W2.0 is added: the warning $(Test-PlWarn $plbS 'W3' 'W2')"
    }
} catch { Set-RowsFailed $rows $_ }

# ---- C5: the documents of the epics above a phase's workstream are exempt from the verify binding
$rows = @('PLANNED-c5-record', 'PLANNED-c5-status', 'PLANNED-c5-control')
try {
    $pe = New-Fx 'pl5' $hM -FxGit -FxFresh
    Invoke-X $pe @('add-epic', '-Id', 'E1', '-Title', 'Epic one', '-Groups', 'the nested epic and its workstream', '-Parent', 'root') -XMust | Out-Null
    Invoke-X $pe @('add-epic', '-Id', 'E3', '-Title', 'Epic three', '-Groups', 'the one workstream under test', '-Parent', 'E1') -XMust | Out-Null
    Invoke-X $pe @('add-epic', '-Id', 'E2', '-Title', 'Epic two', '-Groups', 'nothing the phase belongs to', '-Parent', 'root') -XMust | Out-Null
    Add-Ws $pe 'W1' 'Alpha' 'E3'
    Add-Ph $pe 'W1.1' 1
    $peDocs = [ordered]@{ E1 = 'plan\epics\E1_one.md'; E2 = 'plan\epics\E2_two.md'; E3 = 'plan\epics\E3_three.md' }
    New-Item -ItemType Directory -Path (Join-Path $pe.Dir 'plan\epics') -Force | Out-Null
    foreach ($peK in @($peDocs.Keys)) { [System.IO.File]::WriteAllText((Join-Path $pe.Dir $peDocs[$peK]), "# $peK$nl") }
    Assert-G $pe.Dir @('add', '-A') | Out-Null
    Assert-G $pe.Dir @('commit', '-q', '-m', 'epic documents') | Out-Null
    Start-Verify $pe 'W1.1'
    foreach ($peK in @($peDocs.Keys)) { [System.IO.File]::AppendAllText((Join-Path $pe.Dir $peDocs[$peK]), "- a ledger line$nl") }
    $peSt = Invoke-X $pe @('status')
    Invoke-X $pe @('record-verdict', '-Phase', 'W1.1', '-Gate', 'human', '-Verdict', 'APPROVED') -XMust | Out-Null
    Invoke-X $pe @('record-verdict', '-Phase', 'W1.1', '-Gate', 'enact', '-Verdict', 'N/A') -XMust | Out-Null
    $peDir = Join-Path $pe.Home ".keel\projects\$($pe.Slug)\phases\W1.1"
    [System.IO.File]::WriteAllText((Join-Path $peDir 'delivery-record.md'), "# W1.1 delivered$($nl)$($nl)Docs impact: none$($nl)$($nl)Remaining phases: unchanged$nl")
    $peRec = Invoke-X $pe @('record-verdict', '-Phase', 'W1.1', '-Gate', 'record', '-Verdict', 'DONE') -XMust
    $peE2 = Test-LineRe $peRec 'plan/epics/E2_two\.md'
    $peE1 = Test-LineRe $peRec 'plan/epics/E1_one\.md'
    $peE3 = Test-LineRe $peRec 'plan/epics/E3_three\.md'
    Add-Case $rows[0] ($peE2 -and -not $peE1 -and -not $peE3) "the record gate names E2's document (elsewhere): $peE2; E1's (above, two up): $peE1; E3's (above, the parent): $peE3"
    $peStE2 = Test-LineRe $peSt 'W1\.1 verify .*plan/epics/E2_two\.md'
    $peStCount = Test-LineRe $peSt 'W1\.1 verify .*: 1 path\(s\) moved since'
    Add-Case $rows[1] ($peStE2 -and $peStCount) "status before the record gate: one path moved, and it is E2's document: $($peStE2 -and $peStCount)"
    $peCtl = Test-LineRe $peRec "^KEEL: WARNING: W1\.1's verify INCONCLUSIVE .* 1 path\(s\) moved since:$"
    Add-Case $rows[2] $peCtl "the record gate's warning counts exactly one moved path, so the binding compared the project tree: $peCtl"
} catch { Set-RowsFailed $rows $_ }

# ================================================================ GOAL ==
function Get-GoalLine {
    # A goal's line in tree's output, or a marker when there is none.
    param($GlRes, [string]$GlId)
    foreach ($glL in @($GlRes.Lines)) { if ($glL -like "  $GlId  *") { return $glL } }
    return '(no goal line)'
}
function Get-JsonGoal {
    # A goal as 'status -Json' prints it: the state the wrapper read, from state.json or from
    # progress/goals in a project that shares its progress.
    param($JgFx, [string]$JgId)
    $jgRes = Invoke-X $JgFx @('status', '-Json')
    if ($jgRes.Code -ne 0) { return $null }
    $jgAt = $jgRes.Out.IndexOf('{')
    if ($jgAt -lt 0) { return $null }
    $jgObj = $null
    try { $jgObj = $jgRes.Out.Substring($jgAt) | ConvertFrom-Json } catch { $jgObj = $null }
    if ($null -eq $jgObj -or $null -eq $jgObj.PSObject.Properties['goals']) { return $null }
    foreach ($jgG in @($jgObj.goals)) { if ([string]$jgG.id -eq $JgId) { return $jgG } }
    return $null
}
function Get-RevList {
    param($RlGoal)
    if ($null -eq $RlGoal -or $null -eq $RlGoal.PSObject.Properties['revisions']) { return @() }
    return @(@($RlGoal.revisions) | Where-Object { $null -ne $_ })
}
$glToday = (Get-Date).ToString('yyyy-MM-dd')

# ---- C1: revise-goal rewords a goal and keeps each replaced wording
$rows = @('GOAL-c1-revise', 'GOAL-c1-stored', 'GOAL-c1-second', 'GOAL-c1-control')
try {
    $g1 = New-Fx 'gl' $hM
    Invoke-X $g1 @('add-goal', '-Id', 'G2', '-Text', 'alpha wording') -XMust | Out-Null
    $g1r = Invoke-X $g1 @('revise-goal', '-Id', 'G2', '-Text', 'beta wording', '-Detail', 'reason one')
    $g1Days = @($glToday, (Get-Date).ToString('yyyy-MM-dd'))
    $g1t = Invoke-X $g1 @('tree')
    $g1Line = Get-GoalLine $g1t 'G2'
    $g1LineOk = @($g1Days | Where-Object { $g1Line -ceq "  G2  beta wording  (reworded $_)" }).Count -gt 0
    Add-Case $rows[0] ($g1r.Code -eq 0 -and $g1LineOk -and $g1t.Out -notmatch 'alpha wording') "revise-goal exit $($g1r.Code); tree's G2 line: $g1Line"
    $g1j = Get-JsonGoal $g1 'G2'
    $g1Revs = @(Get-RevList $g1j)
    $g1Stored = ($null -ne $g1j) -and ([string]$g1j.text -ceq 'beta wording') -and ($g1Revs.Count -eq 1)
    if ($g1Stored) { $g1Stored = ([string]$g1Revs[0].text -ceq 'alpha wording') -and ([string]$g1Revs[0].reason -ceq 'reason one') -and ([string]$g1Revs[0].at -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}') }
    Add-Case $rows[1] $g1Stored "status -Json: G2 text '$(if ($null -ne $g1j) { $g1j.text })', $($g1Revs.Count) revision(s)"
    $g1r2 = Invoke-X $g1 @('revise-goal', '-Id', 'G2', '-Text', 'gamma wording', '-Detail', 'reason two')
    $g1Revs2 = @(Get-RevList (Get-JsonGoal $g1 'G2'))
    $g1t2 = Invoke-X $g1 @('tree')
    $g1Second = ($g1r2.Code -eq 0) -and ($g1Revs2.Count -eq 2) -and ((Get-GoalLine $g1t2 'G2') -like '  G2  gamma wording  (reworded *)')
    if ($g1Second) { $g1Second = ([string]$g1Revs2[0].text -ceq 'alpha wording') -and ([string]$g1Revs2[1].text -ceq 'beta wording') -and ([string]$g1Revs2[1].reason -ceq 'reason two') }
    Add-Case $rows[2] $g1Second "second revise-goal exit $($g1r2.Code); $($g1Revs2.Count) revision(s): $(@($g1Revs2 | ForEach-Object { $_.text }) -join ' then ')"
    # Control: the older keel, which has no such verb, on a fixture of its own; then this wrapper on it.
    $g1c = New-Fx 'glc' $hM
    Invoke-X $g1c @('add-goal', '-Id', 'G2', '-Text', 'alpha wording') -XMust | Out-Null
    $g1co = Invoke-X $g1c @('revise-goal', '-Id', 'G2', '-Text', 'beta wording', '-Detail', 'reason one') -XWrapper $goalOldWrapper
    $g1ct = Get-GoalLine (Invoke-X $g1c @('tree') -XWrapper $goalOldWrapper) 'G2'
    $g1cn = Invoke-X $g1c @('revise-goal', '-Id', 'G2', '-Text', 'beta wording', '-Detail', 'reason one')
    $g1cnt = Get-GoalLine (Invoke-X $g1c @('tree')) 'G2'
    Add-Case $rows[3] ($g1co.Code -eq 90 -and $g1ct -ceq '  G2  alpha wording' -and $g1cn.Code -eq 0 -and $g1cnt -like '  G2  beta wording  (reworded *)') "the older keel: exit $($g1co.Code), its tree '$g1ct'; this wrapper then: exit $($g1cn.Code), '$g1cnt'"
} catch { Set-RowsFailed $rows $_ }

# ---- C2: each refusal writes nothing, beside a success on the same store and goal
$rows = @('GOAL-c2-no-text-90', 'GOAL-c2-no-detail-95', 'GOAL-c2-unknown-98', 'GOAL-c2-bad-id-90', 'GOAL-c2-same-text-90')
try {
    $g2 = New-Fx 'glr' $hM
    Invoke-X $g2 @('add-goal', '-Id', 'G2', '-Text', 'wording 0') -XMust | Out-Null
    # The last refusal's arguments are built at its turn, from the wording the pairs left.
    $g2Cases = @(
        , @(90, @('revise-goal', '-Id', 'G2', '-Detail', 'a reason'))
        , @(95, @('revise-goal', '-Id', 'G2', '-Text', 'never written'))
        , @(98, @('revise-goal', '-Id', 'G9', '-Text', 'never written', '-Detail', 'a reason'))
        , @(90, @('revise-goal', '-Id', 'X1', '-Text', 'never written', '-Detail', 'a reason'))
        , @(90, $null)
    )
    $g2N = 0
    for ($g2I = 0; $g2I -lt $rows.Count; $g2I++) {
        $g2Want = [int]$g2Cases[$g2I][0]
        $g2Args = $g2Cases[$g2I][1]
        if ($null -eq $g2Args) { $g2Args = @('revise-goal', '-Id', 'G2', '-Text', "wording $g2N", '-Detail', 'a reason') }
        $g2Before = Get-StateSha $g2
        $g2Ref = Invoke-X $g2 $g2Args
        $g2Mid = Get-StateSha $g2
        $g2N++
        $g2Ok = Invoke-X $g2 @('revise-goal', '-Id', 'G2', '-Text', "wording $g2N", '-Detail', 'the pair')
        $g2After = Get-StateSha $g2
        Add-Case $rows[$g2I] ($g2Ref.Code -eq $g2Want -and $g2Mid -eq $g2Before -and $g2Ok.Code -eq 0 -and $g2After -ne $g2Mid) "refusal exit $($g2Ref.Code) (want $g2Want), state.json unchanged: $($g2Mid -eq $g2Before); the paired success exit $($g2Ok.Code), state.json moved: $($g2After -ne $g2Mid)"
    }
} catch { Set-RowsFailed $rows $_ }

# ---- C3: a project that never rewords a goal prints and stores what it did
$rows = @('GOAL-c3-unrevised', 'GOAL-c3-no-key')
try {
    $g3 = New-Fx 'glu' $hM
    Invoke-X $g3 @('add-goal', '-Id', 'G2', '-Text', 'second goal') -XMust | Out-Null
    Invoke-X $g3 @('set-goal-status', '-Id', 'G2', '-Status', 'UNADDRESSED', '-Detail', 'not yet') -XMust | Out-Null
    Add-Ws $g3 'W1' 'Alpha'
    Add-Ph $g3 'W1.1' 1
    $g3Same = $true
    $g3Notes = @()
    foreach ($g3V in @('tree', 'goal-coverage', 'status')) {
        $g3New = Invoke-X $g3 @($g3V)
        $g3Old = Invoke-X $g3 @($g3V) -XWrapper $goalOldWrapper
        $g3Eq = if ($g3V -eq 'status') { (Get-Comparable $g3New) -ceq (Get-Comparable $g3Old) } else { $g3New.Out -ceq $g3Old.Out }
        if (-not $g3Eq -or $g3New.Code -ne $g3Old.Code) { $g3Same = $false; $g3Notes += $g3V }
    }
    $g3KeyBefore = [System.IO.File]::ReadAllText((Get-StateFile $g3)) -match '"revisions"'
    $g3R = Invoke-X $g3 @('revise-goal', '-Id', 'G1', '-Text', 'the goal, reworded', '-Detail', 'suite')
    $g3KeyAfter = [System.IO.File]::ReadAllText((Get-StateFile $g3)) -match '"revisions"'
    $g3TNew = @((Invoke-X $g3 @('tree')).Lines)
    $g3TOld = @((Invoke-X $g3 @('tree') -XWrapper $goalOldWrapper).Lines)
    $g3Diff = @()
    if ($g3TNew.Count -eq $g3TOld.Count) {
        for ($g3I = 0; $g3I -lt $g3TNew.Count; $g3I++) { if ($g3TNew[$g3I] -cne $g3TOld[$g3I]) { $g3Diff += $g3TNew[$g3I] } }
    } else { $g3Diff = @("line counts $($g3TNew.Count) and $($g3TOld.Count)", 'differ') }
    $g3OnlyG1 = ($g3Diff.Count -eq 1) -and ($g3Diff[0] -like '  G1  the goal, reworded  (reworded *)')
    Add-Case $rows[0] ($g3Same -and $g3R.Code -eq 0 -and $g3OnlyG1) "never reworded, tree, goal-coverage and status print what the older keel prints$(if ($g3Notes.Count -gt 0) { ' except ' + ($g3Notes -join ', ') }); after one revise-goal $($g3Diff.Count) tree line(s) differ: $($g3Diff -join ' | ')"
    Add-Case $rows[1] ((-not $g3KeyBefore) -and $g3KeyAfter) "state.json holds a revisions key before the revise: $g3KeyBefore; after it: $g3KeyAfter"
} catch { Set-RowsFailed $rows $_ }

# ---- C4: a shared goal file carries revisions only when held, and an older keel's drop is warned of
$rows = @('GOAL-c4-file', 'GOAL-c4-drop-control', 'GOAL-c4-drop', 'GOAL-c4-tree-silent')
try {
    $gRemote = Join-Path $scratch 'gremote.git'
    New-Item -ItemType Directory -Path $gRemote -Force | Out-Null
    Assert-G $gRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $gHome = Join-Path $scratch 'homes\GA'
    New-Item -ItemType Directory -Path $gHome -Force | Out-Null
    $g4 = New-Fx 'gsh' $gHome 'KOG-A' -FxGit -FxUser 'Goal A'
    Assert-G $g4.Dir @('remote', 'add', 'origin', $gRemote) | Out-Null
    Invoke-X $g4 @('add-goal', '-Id', 'G2', '-Text', 'second goal') -XMust | Out-Null
    Add-Ws $g4 'W1' 'One'
    Save-Commit $g4.Dir 'project'
    Invoke-X $g4 @('share-progress') -XMust | Out-Null
    Save-Commit $g4.Dir 'shared'
    Assert-G $g4.Dir @('push', '-q', '-u', 'origin', 'main') | Out-Null
    $g4F1 = Join-Path $g4.Dir 'progress\goals\G1.json'
    $g4F2 = Join-Path $g4.Dir 'progress\goals\G2.json'
    $g4B2 = Get-Sha ([System.IO.File]::ReadAllBytes($g4F2))
    $g4R = Invoke-X $g4 @('revise-goal', '-Id', 'G1', '-Text', 'the goal, reworded', '-Detail', 'suite')
    $g4Revs = @(Get-RevList (Read-JsonOrNull $g4F1))
    $g4JRevs = @(Get-RevList (Get-JsonGoal $g4 'G1'))
    $g4Same2 = (Get-Sha ([System.IO.File]::ReadAllBytes($g4F2))) -eq $g4B2
    $g4FileOk = ($g4R.Code -eq 0) -and ($g4Revs.Count -eq 1) -and ($g4JRevs.Count -eq 1) -and $g4Same2
    if ($g4FileOk) { $g4FileOk = ([string]$g4Revs[0].text -ceq 'the goal') -and ([string]$g4JRevs[0].reason -ceq 'suite') }
    Add-Case $rows[0] $g4FileOk "revise-goal exit $($g4R.Code); G1.json $($g4Revs.Count) revision(s), status -Json $($g4JRevs.Count); G2.json unchanged: $g4Same2"
    Save-Commit $g4.Dir 'G1 reworded'
    $g4TreeBefore = Get-GoalLine (Invoke-X $g4 @('tree')) 'G1'
    # The older keel writes the goal never reworded: nothing to drop, and G1's file is left alone.
    Invoke-X $g4 @('set-goal-status', '-Id', 'G2', '-Status', 'UNADDRESSED', '-Detail', 'not yet') -XWrapper $goalOldWrapper -XMust | Out-Null
    Save-Commit $g4.Dir 'the older keel writes G2'
    $g4SC = Invoke-X $g4 @('status')
    $g4Keep1 = @(Get-RevList (Read-JsonOrNull $g4F1)).Count -eq 1
    Add-Case $rows[1] ((-not (Test-LineRe $g4SC 'held revisions')) -and $g4Keep1) "the older keel set G2's status: a held-revisions line: $(Test-LineRe $g4SC 'held revisions'); G1.json still holds its revision: $g4Keep1"
    # The older keel writes the reworded goal, and drops its list.
    Invoke-X $g4 @('set-goal-status', '-Id', 'G1', '-Status', 'OPEN') -XWrapper $goalOldWrapper -XMust | Out-Null
    Save-Commit $g4.Dir 'the older keel writes G1'
    $g4SD = Invoke-X $g4 @('status')
    $g4Want = 'KEEL:   WARNING: progress/goals/G1.json held revisions at an earlier commit and no longer does - a keel older than this one rewrote it. The earlier wordings are in: git log -p -- progress/goals/G1.json'
    Add-Case $rows[2] (Test-Line $g4SD $g4Want) "after the older keel set G1's status, held-revisions lines: $(@(@($g4SD.Lines) | Where-Object { $_ -like '*held revisions*' }).Count)"
    $g4T = Invoke-X $g4 @('tree')
    $g4TreeAfter = Get-GoalLine $g4T 'G1'
    Add-Case $rows[3] ((Test-Line $g4SD $g4Want) -and (-not (Test-LineRe $g4T 'held revisions')) -and ($g4TreeBefore -like '  G1  the goal, reworded  (reworded *)') -and ($g4TreeAfter -ceq '  G1  the goal, reworded')) "tree before the older write '$g4TreeBefore', after it '$g4TreeAfter'; tree prints no held-revisions line while status prints one"
} catch { Set-RowsFailed $rows $_ }

# ================================================================= END ==
# A concluded project names no next item in an ordered project too, where the walk names it: neither
# a phase nor a derived item ('plan W<n>'), and no OVERDUE: or CHASE: line. Reopened, all of them
# print again, which is what shows the absence was not a status that printed nothing.
function Get-CjCount {
    param($CcRes, [string]$CcPattern)
    return @(@($CcRes.Lines) | Where-Object { $_ -cmatch $CcPattern }).Count
}
$rows = @('END-ordered-concluded', 'END-ordered-reopened-CONTROL', 'END-ordered-derived', 'END-ordered-derived-reopened-CONTROL')
try {
    $cj = New-Fx 'cj' $hM -FxFresh
    Add-Ws $cj 'W1' 'Alpha'
    Invoke-X $cj @('add-phase', '-Phase', 'W1.1', '-Scope', 'overdue', '-Actor', 'agent', '-RunOrder', '1', '-Due', '2020-01-01') -XMust | Out-Null
    Invoke-X $cj @('add-phase', '-Phase', 'W1.2', '-Scope', 'waits', '-Actor', 'agent', '-RunOrder', '2') -XMust | Out-Null
    Invoke-X $cj @('set-waiting', '-Phase', 'W1.2', '-WaitingOn', 'the other team', '-ReviewOn', '2020-01-02') -XMust | Out-Null
    $cj0 = Invoke-X $cj @('status')
    Invoke-X $cj @('conclude-project', '-Detail', 'ordered and done') -XMust | Out-Null
    $cj1 = Invoke-X $cj @('status')
    $cj1Second = if (@($cj1.Lines).Count -gt 1) { $cj1.Lines[1] } else { '' }
    $cj1Abs = (Get-CjCount $cj1 '^KEEL:   next:') + (Get-CjCount $cj1 '^KEEL:   OVERDUE:') + (Get-CjCount $cj1 '^KEEL:   CHASE:')
    Add-Case $rows[0] (($cj1.Code -eq 0) -and ($cj1Second -cmatch '^KEEL:   CONCLUDED \d{4}-\d{2}-\d{2}: ordered and done$') -and ($cj1Abs -eq 0) -and (Test-Line $cj0 'KEEL:   next: W1.0  [plan]  (Plan W1 - Alpha)')) "ordered, concluded: exit $($cj1.Code); second line '$cj1Second'; next:, OVERDUE: and CHASE: lines $cj1Abs; before concluding the walk named: $(Get-NextLine $cj0)"
    Invoke-X $cj @('conclude-project', '-Reopen', '-Detail', 'more to do') -XMust | Out-Null
    $cj2 = Invoke-X $cj @('status')
    Add-Case $rows[1] (((Get-CjCount $cj2 '^KEEL:   CONCLUDED ') -eq 0) -and ((Get-CjCount $cj2 '^KEEL:   next:') -eq 1) -and ((Get-CjCount $cj2 '^KEEL:   OVERDUE:') -eq 1) -and ((Get-CjCount $cj2 '^KEEL:   CHASE:') -eq 1)) "reopened: CONCLUDED $(Get-CjCount $cj2 '^KEEL:   CONCLUDED '), next: $(Get-CjCount $cj2 '^KEEL:   next:'), OVERDUE: $(Get-CjCount $cj2 '^KEEL:   OVERDUE:'), CHASE: $(Get-CjCount $cj2 '^KEEL:   CHASE:')"
    # A walk whose next is a derived item: an express workstream with no phases is 'plan W1'.
    $cjd = New-Fx 'cjd' $hM -FxFresh
    Invoke-X $cjd @('add-workstream', '-Id', 'W1', '-Title', 'Alpha', '-Parent', 'root', '-Goals', 'G1', '-Express') -XMust | Out-Null
    Invoke-X $cjd @('conclude-project', '-Detail', 'nothing to plan') -XMust | Out-Null
    $cjd1 = Invoke-X $cjd @('status')
    Add-Case $rows[2] (($cjd1.Code -eq 0) -and ((Get-CjCount $cjd1 '^KEEL:   next:') -eq 0) -and ((Get-CjCount $cjd1 '^KEEL:   CONCLUDED ') -eq 1)) "a concluded project whose walk would name a derived item: exit $($cjd1.Code); next: lines $(Get-CjCount $cjd1 '^KEEL:   next:'); CONCLUDED lines $(Get-CjCount $cjd1 '^KEEL:   CONCLUDED ')"
    Invoke-X $cjd @('conclude-project', '-Reopen', '-Detail', 'planning after all') -XMust | Out-Null
    $cjd2 = Invoke-X $cjd @('status')
    Add-Case $rows[3] (Test-LineRe $cjd2 '^KEEL:   next: plan W1\b') "reopened, the walk names it again: $(Get-NextLine $cjd2)"
} catch { Set-RowsFailed $rows $_ }

# ================================================================ HOOK ==
# The hook sets its repo's core.hooksPath to .githooks whenever it reads anything else, so a run
# in a clone set to another value, or to none, would otherwise leave .githooks behind. Get reads
# the root's own (local) value - only where the root holds .git, the hook's own condition - and
# returns $null where there is no .git or the value cannot be read, and then nothing is put
# back. Restore reads it again and, only where it now differs, writes back what was read, or
# unsets it if it was unset; a restore that fails adds a failing case rather than throwing.
function Get-HooksPathSetting {
    param([string]$HpRoot)
    if (-not (Test-Path -LiteralPath (Join-Path $HpRoot '.git'))) { return $null }
    $hpPrior = $ErrorActionPreference
    $hpOut = $null
    $hpCode = 0
    try {
        $ErrorActionPreference = 'Continue'
        $hpOut = & git -C $HpRoot config --local core.hooksPath 2>$null
        $hpCode = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $hpPrior }
    # git config exits 0 with the value when it is set and 1 when it is unset; any other code
    # means it could not be read.
    if (($hpCode -ne 0) -and ($hpCode -ne 1)) { return $null }
    return [pscustomobject]@{ IsSet = ($hpCode -eq 0); Value = (@($hpOut) -join '') }
}

function Restore-HooksPathSetting {
    param([string]$HpRoot, $HpBefore)
    if ($null -eq $HpBefore) { return }
    $hpNow = Get-HooksPathSetting $HpRoot
    if (($null -ne $hpNow) -and ($hpNow.IsSet -eq $HpBefore.IsSet) -and ($hpNow.Value -ceq $HpBefore.Value)) { return }
    $hpPrior = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        if ($HpBefore.IsSet) { & git -C $HpRoot config --local core.hooksPath $HpBefore.Value 2>$null | Out-Null }
        else { & git -C $HpRoot config --local --unset core.hooksPath 2>$null | Out-Null }
    }
    finally { $ErrorActionPreference = $hpPrior }
    $hpAfter = Get-HooksPathSetting $HpRoot
    if (($null -eq $hpAfter) -or ($hpAfter.IsSet -ne $HpBefore.IsSet) -or ($hpAfter.Value -cne $HpBefore.Value)) {
        $hpWas = '(unset)'
        if ($HpBefore.IsSet) { $hpWas = "'$($HpBefore.Value)'" }
        $hpIs = '(could not be read)'
        if ($null -ne $hpAfter) {
            $hpIs = '(unset)'
            if ($hpAfter.IsSet) { $hpIs = "'$($hpAfter.Value)'" }
        }
        # Out-Host: Add-Case prints its line, and this runs inside Invoke-Hook, whose output is
        # the hook's lines.
        Add-Case 'HOOK-hooksPath-not-restored' $false "core.hooksPath in $HpRoot was $hpWas before the hook and is $hpIs after the restore" | Out-Host
    }
}

function Invoke-Hook {
    # The session-start hook beside the wrapper under test, run in the fixture's folder. The
    # local core.hooksPath of the hook's root is read first and, where it changed, put back
    # after (Get-HooksPathSetting, above).
    param($IhFx)
    if (-not (Test-Path -LiteralPath $utHook)) { throw 'no keel-session-start.ps1 beside the wrapper under test' }
    $ihHpBefore = Get-HooksPathSetting $utRoot
    $env:PSModuleAnalysisCachePath = Join-Path $scratch 'ModuleAnalysisCache'
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $IhFx.Home
    $env:COMPUTERNAME = Get-HomeCode $IhFx.Home
    $ihPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    Push-Location -LiteralPath $IhFx.Dir
    try { $ihRaw = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $utHook 2>$null }
    finally { Pop-Location; $ErrorActionPreference = $ihPrior; Restore-HooksPathSetting $utRoot $ihHpBefore }
    return @(@($ihRaw) | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) -and [string]$_ -notmatch 're-pointed core\.hooksPath' } | ForEach-Object { [string]$_ })
}
$rows = @('HOOK-clean-silent', 'HOOK-unplaced-control')
try {
    $hk = New-Fx 'hk' $hM; Add-Ws $hk 'W1' 'Alpha'; Add-Ph $hk 'W1.1' 1
    Invoke-X $hk @('order', '-Set', 'W1') -XMust | Out-Null
    $hkc = New-Fx 'hkc' $hM; Add-Ws $hkc 'W1' 'Alpha'; Add-Ph $hkc 'W1.1' 1; Add-Ws $hkc 'W2' 'Beta'
    Invoke-X $hkc @('order', '-Set', 'W1') -XMust | Out-Null
    $hkOut = @(Invoke-Hook $hk); $hkcOut = @(Invoke-Hook $hkc)
    Add-Case $rows[0] ($hkOut.Count -eq 0) "an ordered project with nothing to warn of: $($hkOut.Count) line(s)"
    Add-Case $rows[1] (@($hkcOut | Where-Object { $_ -ceq 'KEEL:   WARNING: 1 open workstream(s) have no place in the order: W2. Place each with: order -Id <id> -After <id>' }).Count -eq 1) "one unplaced workstream: $($hkcOut.Count) line(s), the unplaced warning among them"
} catch { Set-RowsFailed $rows $_ }

# status -Actionable prints the lines status marks actionable and nothing else, and the hook
# forwards exactly what it prints. A next scope holding the words an old token filter matched on
# is not forwarded; a stale handoff is, with its STALE line.
function Get-ActLines {
    param($GaRes)
    return @(@($GaRes.Lines) | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
}
$rows = @('ACT-clean-silent', 'ACT-scope-words-not-forwarded', 'ACT-scope-words-CONTROL', 'ACT-stale-handoff', 'ACT-fresh-handoff-CONTROL', 'ACT-hook-forwards-actionable', 'ACT-hook-no-token-filter')
try {
    $acClean = @(Get-ActLines (Invoke-X $hk @('status', '-Actionable')))
    Add-Case $rows[0] ($acClean.Count -eq 0) "status -Actionable on an ordered project with nothing to warn of: $($acClean.Count) line(s)$(if ($acClean.Count) { ': ' + ($acClean -join ' | ') })"

    $acw = New-Fx 'acw' $hM; Add-Ws $acw 'W1' 'Alpha'
    Invoke-X $acw @('add-phase', '-Phase', 'W1.1', '-Scope', 'WARNING: these commits have NOT reached the remote; STOP: OVERDUE: CHASE:', '-Actor', 'agent', '-RunOrder', '1') -XMust | Out-Null
    Invoke-X $acw @('order', '-Set', 'W1') -XMust | Out-Null
    $acwAct = @(Get-ActLines (Invoke-X $acw @('status', '-Actionable')))
    $acwHook = @(Invoke-Hook $acw)
    $acwFull = Invoke-X $acw @('status')
    Add-Case $rows[1] (($acwAct.Count -eq 0) -and ($acwHook.Count -eq 0)) "a next phase whose scope holds WARNING, have NOT reached, STOP:, OVERDUE: and CHASE:: status -Actionable $($acwAct.Count) line(s), the hook $($acwHook.Count)$(if ($acwAct.Count + $acwHook.Count) { ': ' + (@($acwAct + $acwHook) -join ' | ') })"
    Add-Case $rows[2] (Test-LineRe $acwFull '^KEEL:   next: W1\.1 .*WARNING: these commits have NOT reached the remote') "the same project's full status names the phase on its next: line: $(Get-NextLine $acwFull)"

    $ach = New-Fx 'ach' $hM; Add-Ws $ach 'W1' 'Alpha'; Add-Ph $ach 'W1.1' 1
    Invoke-X $ach @('order', '-Set', 'W1') -XMust | Out-Null
    Invoke-X $ach @('handoff', '-Next', 'fixture next', '-Detail', 'fixture detail') -XMust | Out-Null
    $achFresh = @(Get-ActLines (Invoke-X $ach @('status', '-Actionable')))
    $achFreshFull = Invoke-X $ach @('status')
    Start-Sleep -Milliseconds 1200
    Invoke-X $ach @('add-goal', '-Id', 'G2', '-Text', 'a later goal') -XMust | Out-Null
    $achStale = @(Get-ActLines (Invoke-X $ach @('status', '-Actionable')))
    $achHook = @(Invoke-Hook $ach)
    $achHas = (@($achStale | Where-Object { $_ -cmatch '^KEEL:   handoff: ' }).Count -eq 1) -and (@($achStale | Where-Object { $_ -cmatch '^KEEL:            STALE - written at state revision ' }).Count -eq 1)
    Add-Case $rows[3] $achHas "a handoff written before the state moved: status -Actionable prints the handoff line and its STALE line: $achHas; lines: $($achStale -join ' | ')"
    Add-Case $rows[4] (($achFresh.Count -eq 0) -and (Test-LineRe $achFreshFull '^KEEL:   handoff: ')) "the same handoff while current: status -Actionable $($achFresh.Count) line(s); full status names it: $(Test-LineRe $achFreshFull '^KEEL:   handoff: ')"

    $acPairs = @(@('unplaced', $hkcOut, @(Get-ActLines (Invoke-X $hkc @('status', '-Actionable')))), @('stale', $achHook, $achStale), @('scope', $acwHook, $acwAct))
    $acSame = $true; $acWhy = New-Object System.Collections.Generic.List[string]
    foreach ($acP in $acPairs) {
        $acA = @($acP[1]) -join "`n"; $acB = @($acP[2]) -join "`n"
        if ($acA -cne $acB) { $acSame = $false; $acWhy.Add("$($acP[0]): hook [$(@($acP[1]) -join ' | ')] status -Actionable [$(@($acP[2]) -join ' | ')]") }
    }
    Add-Case $rows[5] ($acSame -and (@($hkcOut).Count -gt 0) -and (@($achHook).Count -gt 0)) "the hook forwards exactly what status -Actionable prints, in three projects (two of them printing lines): $acSame$(if ($acWhy.Count) { '; ' + ($acWhy -join '; ') })"
    $acHookText = [System.IO.File]::ReadAllText($utHook)
    $acTok = ([regex]::Matches($acHookText, '-cmatch')).Count
    $acAct = ([regex]::Matches($acHookText, 'status -Actionable')).Count
    Add-Case $rows[6] (($acTok -eq 0) -and ($acAct -gt 0)) "keel-session-start.ps1 holds -cmatch $acTok time(s), and runs status -Actionable: $($acAct -gt 0)"
} catch { Set-RowsFailed $rows $_ }

# =============================================================== REPOS ==
# revise-phase -Repos none clears a phase's repos in a project kept on this machine, so its implement
# gate takes an act log; a phase still declaring the repo needs its patch; and in a project that
# declares a repo named none, -Repos none names that repo, as it did before.
function Write-RqArtifacts {
    # The artifacts up to implement, with an act log and no patch.
    param($RqFx, [string]$RqPhase)
    $rqDir = Join-Path $RqFx.Home ".keel\projects\$($RqFx.Slug)\phases\$RqPhase"
    New-Item -ItemType Directory -Path $rqDir -Force | Out-Null
    $rqEnc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $rqDir 'grounding.md'), "Measured: fixture$($nl)$($nl)Not read: nothing else$nl", $rqEnc)
    [System.IO.File]::WriteAllText((Join-Path $rqDir 'investigation.md'), "Positive control: fixture$nl", $rqEnc)
    [System.IO.File]::WriteAllText((Join-Path $rqDir 'plan.md'), "## Changes$($nl)$($nl)- the fixture file$nl", $rqEnc)
    [System.IO.File]::WriteAllText((Join-Path $rqDir 'act-log.md'), "Done by: claude$($nl)Done on: 2026-01-01$($nl)Produced: the fixture file$nl", $rqEnc)
    foreach ($rqG in @('ground', 'investigate', 'plan')) { Invoke-X $RqFx @('record-verdict', '-Phase', $RqPhase, '-Gate', $rqG, '-Verdict', $GateVerdict[$rqG]) -XMust | Out-Null }
}
$rows = @('REPOS-machine-none-clears', 'REPOS-machine-declared-CONTROL', 'REPOS-named-none-kept')
try {
    $rq = New-Fx 'rq' $hM
    Invoke-X $rq @('add-repo', '-Name', 'side', '-RepoPath', '.') -XMust | Out-Null
    Add-Ws $rq 'W1' 'Alpha'
    foreach ($rqP in @('W1.1', 'W1.2')) {
        $rqOrder = if ($rqP -eq 'W1.1') { '1' } else { '2' }
        Invoke-X $rq @('add-phase', '-Phase', $rqP, '-Scope', "phase $rqP", '-Actor', 'agent', '-RunOrder', $rqOrder, '-Repos', 'side') -XMust | Out-Null
    }
    $rqRev = Invoke-X $rq @('revise-phase', '-Phase', 'W1.1', '-Repos', 'none')
    $rqP1 = @((Read-StateObj $rq).phases | Where-Object { $_.id -eq 'W1.1' })[0]
    $rqHasKey = $null -ne $rqP1.PSObject.Properties['repos']
    # Wrapped whole: an if that yields an empty array assigns nothing, and .Count then throws.
    $rqStored = @(if ($rqHasKey) { $rqP1.repos } else { '(no key)' })
    Write-RqArtifacts $rq 'W1.1'
    $rqImp = Invoke-X $rq @('record-verdict', '-Phase', 'W1.1', '-Gate', 'implement', '-Verdict', 'DONE')
    Add-Case $rows[0] (($rqRev.Code -eq 0) -and $rqHasKey -and ($rqStored.Count -eq 0) -and ($rqImp.Code -eq 0)) "revise-phase -Repos none exit $($rqRev.Code); state.json repos key present: $rqHasKey, holding $($rqStored.Count) item(s)$(if ($rqStored.Count) { ': ' + ($rqStored -join ', ') }); implement with an act log and no patch exit $($rqImp.Code) $($rqImp.Err)"
    Write-RqArtifacts $rq 'W1.2'
    $rqCtl = Invoke-X $rq @('record-verdict', '-Phase', 'W1.2', '-Gate', 'implement', '-Verdict', 'DONE')
    Add-Case $rows[1] (($rqCtl.Code -eq 96) -and ($rqCtl.Err -match 'changes-<repo>\.patch')) "a phase still declaring side, with the same act log and no patch: implement exit $($rqCtl.Code), message names the declared repo's patch: $($rqCtl.Err -match 'changes-<repo>\.patch')"

    $rqn = New-Fx 'rqn' $hM
    foreach ($rqName in @('side', 'none')) { Invoke-X $rqn @('add-repo', '-Name', $rqName, '-RepoPath', '.') -XMust | Out-Null }
    Add-Ws $rqn 'W1' 'Alpha'
    Invoke-X $rqn @('add-phase', '-Phase', 'W1.1', '-Scope', 'phase W1.1', '-Actor', 'agent', '-RunOrder', '1', '-Repos', 'side') -XMust | Out-Null
    $rqnRev = Invoke-X $rqn @('revise-phase', '-Phase', 'W1.1', '-Repos', 'none')
    $rqnStored = @(@((Read-StateObj $rqn).phases | Where-Object { $_.id -eq 'W1.1' })[0].repos)
    Add-Case $rows[2] (($rqnRev.Code -eq 0) -and ($rqnStored.Count -eq 1) -and ([string]$rqnStored[0] -ceq 'none')) "a project declaring a repo named none: revise-phase -Repos none exit $($rqnRev.Code); repos now: [$($rqnStored -join ', ')]"
} catch { Set-RowsFailed $rows $_ }

# ============================================================== REPORT ==
# 'status -Report' is one JSON document that agrees with the text forms: its actionable entries are
# status -Actionable's lines, in order, each with one of the 37 kinds and the ids its text names; its
# state is status -Json's; every unfinished phase carries next or a reason from the closed list; its
# next, others and unowned are what plain status names. The ids are read here by tokens, not by the
# wrapper's pattern. Each comparison has a control that alters one part of a report and must differ.
$ZrKinds = @('concluded', 'worktree', 'keel-version-drift', 'merge-problem', 'order-key-dropped', 'patch-rule-missing',
    'person-computer-name', 'goals-unclaimed', 'phases-no-run-order', 'next-merge-clash', 'next-ambiguous', 'brief-missing',
    'phase-need-revised', 'phase-need-abandoned', 'phase-need-missing', 'escalated', 'overdue', 'chase', 'signals-open',
    'binding-uncomparable', 'binding-moved', 'dispatch-unreadable', 'dispatch-unclosed', 'dispatch-list-failed',
    'order-ws-unplaced', 'order-phase-orphaned', 'ws-need-revised', 'ws-need-abandoned', 'ws-need-missing',
    'unpushed-reading', 'remote-not-pulled', 'remote-behind', 'remote-not-checked', 'progress-uncommitted-unchecked',
    'progress-uncommitted', 'handoff-stale', 'items-received')
$ZrReasons = @('concluded', 'another-person', 'no-run-order', 'waiting', 'phase-need', 'workstream-need', 'replan-hold',
    'merge-clash', 'unplaced', 'tie', 'lower-first', 'unexplained')
$script:ZrReports = New-Object System.Collections.ArrayList
function Get-ZrTokens {
    # The plan ids a text names: split on every character outside letters, digits and the dot, a
    # trailing dot trimmed, each token matched whole; repeats dropped, first appearance kept.
    param([string]$GtText)
    $gtOut = New-Object System.Collections.Generic.List[string]
    foreach ($gtT in ($GtText -split '[^A-Za-z0-9.]+')) {
        $gtU = $gtT.TrimEnd('.')
        if ($gtU -cmatch '^(G[0-9]+|E[0-9]+|W[0-9]+(\.[0-9]+[a-z]?)?|S[0-9]{4}|I[0-9]{4})$' -and -not $gtOut.Contains($gtU)) { $gtOut.Add($gtU) }
    }
    return @($gtOut.ToArray())
}
function Compare-ZrReport {
    # Every way one report differs from the text forms printed beside it; none when it agrees.
    param([string]$CzRep, [string]$CzAct, [string]$CzPlain, [string]$CzJson)
    $czBad = New-Object System.Collections.Generic.List[string]
    $czR = $null
    try { $czR = $CzRep | ConvertFrom-Json } catch { $czR = $null }
    if ($null -eq $czR) { $czBad.Add('C1: the report does not parse'); return @($czBad.ToArray()) }
    $czJ = $CzJson | ConvertFrom-Json
    if ([string]$czR.state.project -cne [string]$czJ.project) { $czBad.Add("C1: state.project '$($czR.state.project)' is not '$($czJ.project)'") }
    if (((@($czR.state.phases) | ForEach-Object { [string]$_.id }) -join ',') -cne ((@($czJ.phases) | ForEach-Object { [string]$_.id }) -join ',')) { $czBad.Add("C1: the state's phase ids differ from status -Json's") }
    $czWant = @(($CzAct -split "`r?`n") | Where-Object { $_ -match '^KEEL: ' } | ForEach-Object { $_.Substring(6) })
    $czGot = @(@($czR.actionable) | ForEach-Object { @($_.lines) })
    if (($czWant -join "`n") -cne ($czGot -join "`n")) { $czBad.Add("C2: the entries' lines ($($czGot.Count)) are not status -Actionable's ($($czWant.Count))") }
    foreach ($czE in @($czR.actionable)) {
        if ($ZrKinds -cnotcontains [string]$czE.kind) { $czBad.Add("C2: kind '$($czE.kind)' is not one of the 37") }
        $czIds = @(Get-ZrTokens (@($czE.lines) -join "`n")) -join ','
        if ((@($czE.ids) -join ',') -cne $czIds) { $czBad.Add("C2: entry '$($czE.kind)' ids [$(@($czE.ids) -join ',')] are not [$czIds]") }
    }
    $czOpen = @(@($czJ.phases) | Where-Object { @('delivered', 'abandoned', 'handed-over') -notcontains [string]$_.stage } | ForEach-Object { [string]$_.id } | Sort-Object)
    $czUnf = @(@($czR.unfinished) | ForEach-Object { [string]$_.id } | Sort-Object)
    if (($czOpen -join ',') -cne ($czUnf -join ',')) { $czBad.Add("C4: unfinished [$($czUnf -join ',')] is not [$($czOpen -join ',')]") }
    if (@(@($czR.unfinished) | Where-Object { $_.next -eq $true }).Count -gt 1) { $czBad.Add('C4: more than one phase carries next') }
    foreach ($czP in @($czR.unfinished)) {
        if ($czP.next -eq $true) {
            if ($null -eq $czR.next -or [string]$czR.next.id -cne [string]$czP.id) { $czBad.Add("C4: $($czP.id) carries next, and next is not it") }
            continue
        }
        if (@($czP.reasons).Count -eq 0) { $czBad.Add("C4: $($czP.id) carries neither next nor a reason") }
        foreach ($czX in @($czP.reasons)) { if ($ZrReasons -cnotcontains [string]$czX.kind) { $czBad.Add("C4: $($czP.id) reason '$($czX.kind)' is not in the closed list") } }
    }
    $czLines = @($CzPlain -split "`r?`n")
    $czNl = @($czLines | Where-Object { $_ -match '^KEEL:   next: ' })
    if ($czNl.Count -eq 0 -or $czNl[0] -match '^KEEL:   next: (none named|nothing)') {
        if ($null -ne $czR.next) { $czBad.Add("C5: status names no next item, and the report's next is $($czR.next.id)") }
    }
    else {
        $czNid = @(Get-ZrTokens ($czNl[0] -replace '^KEEL:   next: ', ''))
        $czWantId = if ($czNid.Count -gt 0) { $czNid[0] } else { '' }
        $czGotId = if ($null -ne $czR.next) { [string]$czR.next.id } else { '(null)' }
        if ($czGotId -cne $czWantId) { $czBad.Add("C5: status names next '$czWantId', and the report's next is '$czGotId'") }
    }
    $czOl = @($czLines | Where-Object { $_ -match '^KEEL:   others: ' })
    $czOLine = if ($czOl.Count -gt 0) { @(Get-ZrTokens ($czOl[0] -replace '^KEEL:   others: ', '')) -join ',' } else { '' }
    $czOSeen = New-Object System.Collections.Generic.List[string]
    foreach ($czO in @($czR.others)) { foreach ($czI in @($czO.ids)) { if (-not $czOSeen.Contains([string]$czI)) { $czOSeen.Add([string]$czI) } } }
    if ($czOLine -cne ($czOSeen.ToArray() -join ',')) { $czBad.Add("C5: others ids [$($czOSeen.ToArray() -join ',')] are not the line's [$czOLine]") }
    if (($czOl.Count -gt 0) -ne (@($czR.others).Count -gt 0)) { $czBad.Add("C5: an others line: $($czOl.Count -gt 0); others in the report: $(@($czR.others).Count)") }
    $czUl = @($czLines | Where-Object { $_ -match '^KEEL:   unowned: ' })
    $czULine = if ($czUl.Count -gt 0) { @(Get-ZrTokens ($czUl[0] -replace '^KEEL:   unowned: ', '')) -join ',' } else { '' }
    $czURep = @(Get-ZrTokens ((@($czR.unowned) | ForEach-Object { [string]$_.text }) -join '; ')) -join ','
    if ($czULine -cne $czURep) { $czBad.Add("C5: unowned ids [$czURep] are not the line's [$czULine]") }
    foreach ($czU in @($czR.unowned)) { if (@(Get-ZrTokens ([string]$czU.text))[0] -cne [string]$czU.id) { $czBad.Add("C5: unowned item $($czU.id) does not lead its text") } }
    return @($czBad.ToArray())
}
function Test-ReportAgrees {
    # Runs status -Report -Remote (or takes -TaReport, for a control) beside status -Actionable,
    # plain status and status -Json on one fixture; every difference, none when they agree.
    param($TaFx, [string]$TaReport = '')
    $taRep = $TaReport
    if (-not $taRep) {
        $taRes = Invoke-X $TaFx @('status', '-Report', '-Remote')
        if ($taRes.Code -ne 0) { return @("C1: status -Report exited $($taRes.Code): $($taRes.Err)") }
        $taRep = $taRes.Out
        [void]$script:ZrReports.Add($taRep)
    }
    $taAct = (Invoke-X $TaFx @('status', '-Actionable')).Out
    $taPlain = (Invoke-X $TaFx @('status')).Out
    $taJson = (Invoke-X $TaFx @('status', '-Json')).Out
    return @(Compare-ZrReport $taRep $taAct $taPlain $taJson)
}
function Get-ZrReport {
    # One fixture's report, parsed, kept for the unexplained row.
    param($GzFx)
    $gzRes = Invoke-X $GzFx @('status', '-Report')
    if ($gzRes.Code -ne 0) { throw "status -Report exited $($gzRes.Code): $($gzRes.Err)" }
    [void]$script:ZrReports.Add($gzRes.Out)
    return ($gzRes.Out | ConvertFrom-Json)
}
function Test-ZrReason {
    # Whether one unfinished phase of a parsed report carries this reason, with exactly these ids.
    param($TzRep, [string]$TzId, [string]$TzKind, [string[]]$TzIds = @())
    $tzP = @(@($TzRep.unfinished) | Where-Object { [string]$_.id -ceq $TzId })
    if ($tzP.Count -ne 1) { return $false }
    foreach ($tzR in @($tzP[0].reasons)) {
        if ([string]$tzR.kind -ceq $TzKind -and ((@($tzR.ids) -join ',') -ceq ($TzIds -join ','))) { return $true }
    }
    return $false
}
function Get-ZrReasonText {
    param($GrRep, [string]$GrId)
    $grP = @(@($GrRep.unfinished) | Where-Object { [string]$_.id -ceq $GrId })
    if ($grP.Count -ne 1) { return "$GrId (not in unfinished)" }
    return "$GrId next=$($grP[0].next) " + ((@($grP[0].reasons) | ForEach-Object { "$($_.kind)[$(@($_.ids) -join ',')]" }) -join ' ')
}
function Edit-ZrReport {
    # A report's text with one part altered by the script block, re-serialised, for a control.
    param([string]$EzText, [scriptblock]$EzEdit)
    $ezObj = $EzText | ConvertFrom-Json
    & $EzEdit $ezObj
    return [string](ConvertTo-Json -InputObject $ezObj -Depth 40)
}

$rows = @('REPORT-agree-rpn', 'REPORT-agree-rpu', 'REPORT-agree-rpo', 'REPORT-agree-rpt', 'REPORT-agree-rpg', 'REPORT-agree-fa', 'REPORT-agree-fb',
    'REPORT-agree-fcc', 'REPORT-agree-fe', 'REPORT-agree-ach', 'REPORT-agree-sA', 'REPORT-shared-lines-present',
    'REPORT-agree-CONTROL-roundtrip', 'REPORT-agree-CONTROL-dropped', 'REPORT-agree-CONTROL-ids', 'REPORT-unfinished-CONTROL',
    'REPORT-next-CONTROL-close', 'REPORT-others-CONTROL', 'REPORT-unowned-CONTROL',
    'REPORT-reason-no-run-order', 'REPORT-reason-phase-need', 'REPORT-reason-replan-hold', 'REPORT-reason-waiting',
    'REPORT-reason-lower-first', 'REPORT-reason-workstream-need', 'REPORT-reason-unplaced', 'REPORT-reason-lower-first-ordered',
    'REPORT-reason-tie', 'REPORT-reason-lower-first-tie', 'REPORT-reason-another-person',
    'REPORT-refusals', 'REPORT-reason-CONTROL-need-met', 'REPORT-reason-concluded', 'REPORT-agree-rpo-concluded',
    'REPORT-reason-none-unexplained')
try {
    # rpn: no phases and no order, the early exit.
    $zrN = New-Fx 'rpn' $hM
    # rpu: unordered. A re-plan holding W1, a need, a phase with no run order, a wait, a need on
    # revised work, a dispatch left open and a stale handoff.
    $zrU = New-Fx 'rpu' $hM; Add-Ws $zrU 'W1' 'Alpha'; Add-Ws $zrU 'W2' 'Beta'
    Add-Ph $zrU 'W1.1' 1; Add-Ph $zrU 'W1.2' 2
    Invoke-X $zrU @('set-stage', '-Phase', 'W1.1', '-Stage', 'grounding') -XMust | Out-Null
    Invoke-X $zrU @('add-phase', '-Phase', 'W1.3', '-Kind', 'replan', '-Scope', 'phase W1.3', '-Actor', 'agent', '-RunOrder', '3') -XMust | Out-Null
    Add-Ph $zrU 'W2.1' 5
    Invoke-X $zrU @('add-phase', '-Phase', 'W2.2', '-Scope', 'phase W2.2', '-Actor', 'agent', '-RunOrder', '6', '-Needs', 'W2.1') -XMust | Out-Null
    Invoke-X $zrU @('add-phase', '-Phase', 'W2.3', '-Scope', 'phase W2.3', '-Actor', 'agent') -XMust | Out-Null
    Add-Ph $zrU 'W2.4' 8
    Invoke-X $zrU @('set-waiting', '-Phase', 'W2.4', '-WaitingOn', 'Fixture Person', '-ReviewOn', '2099-01-01') -XMust | Out-Null
    Start-Sleep -Milliseconds 1200
    Invoke-X $zrU @('revise-phase', '-Phase', 'W2.1', '-Scope', 'phase W2.1 revised') -XMust | Out-Null
    Invoke-X $zrU @('dispatch-open', '-Phase', 'W2.3', '-Name', 'left open') -XMust | Out-Null
    Invoke-X $zrU @('handoff', '-Next', 'fixture next', '-Detail', 'fixture detail') -XMust | Out-Null
    Start-Sleep -Milliseconds 1200
    Invoke-X $zrU @('add-goal', '-Id', 'G2', '-Text', 'a later goal') -XMust | Out-Null
    # rpo: built unordered (no W<n>.0 for W2 or W3), then W1 and W3 placed, W2 left unplaced.
    $zrO = New-Fx 'rpo' $hM; Add-Ws $zrO 'W1' 'Alpha'; Add-Ws $zrO 'W2' 'Beta'; Add-Ws $zrO 'W3' 'Gamma' 'root' @('-Needs', 'W1')
    Add-Ph $zrO 'W1.1' 1; Add-Ph $zrO 'W1.2' 2; Add-Ph $zrO 'W2.1' 1; Add-Ph $zrO 'W3.1' 1
    Invoke-X $zrO @('order', '-Set', 'W1,W3') -XMust | Out-Null
    # rpt: unordered, a tie on order 1 and a phase behind it.
    $zrT = New-Fx 'rpt' $hM; Add-Ws $zrT 'W1' 'Alpha'; Add-Ws $zrT 'W2' 'Beta'
    Add-Ph $zrT 'W1.1' 1; Add-Ph $zrT 'W1.2' 2; Add-Ph $zrT 'W2.1' 1
    # rpg: git, one commit pushed to a bare origin inside the scratch home.
    $zrG = New-Fx 'rpg' $hM -FxGit; Add-Ws $zrG 'W1' 'Alpha'; Add-Ph $zrG 'W1.1' 1
    $zrBare = Join-Path $scratch 'rpg-origin.git'
    New-Item -ItemType Directory -Path $zrBare -Force | Out-Null
    Assert-G $zrBare @('init', '-q', '--bare', '-b', 'main') | Out-Null
    Assert-G $zrG.Dir @('remote', 'add', 'origin', $zrBare) | Out-Null
    Save-Commit $zrG.Dir 'rpg'
    Assert-G $zrG.Dir @('push', '-q', '-u', 'origin', 'main') | Out-Null

    $zrAgree = @(@($zrN, 0), @($zrU, 1), @($zrO, 2), @($zrT, 3), @($zrG, 4), @($fa, 5), @($fb, 6), @($fcc, 7), @($fe, 8), @($ach, 9), @($sA, 10))
    foreach ($zrPair in $zrAgree) {
        $zrDiff = @(Test-ReportAgrees $zrPair[0])
        Add-Case $rows[$zrPair[1]] ($zrDiff.Count -eq 0) "$($zrPair[0].Slug): $(if ($zrDiff.Count -eq 0) { 'the report agrees with status, status -Actionable and status -Json' } else { $zrDiff -join ' | ' })"
    }
    $zrSPlain = Invoke-X $sA @('status')
    $zrSO = Test-LineRe $zrSPlain '^KEEL:   others: .+'
    $zrSU = Test-LineRe $zrSPlain '^KEEL:   unowned: .+'
    Add-Case $rows[11] ($zrSO -and $zrSU) "the shared fixture's plain status prints an others: line ($zrSO) and an unowned: line ($zrSU), so REPORT-agree-sA compared both"

    # Controls: one part of a report altered, and the comparison must name that part.
    $zrURep = (Invoke-X $zrU @('status', '-Report', '-Remote')).Out
    $zrRound = @(Test-ReportAgrees $zrU (Edit-ZrReport $zrURep { param($o) }))
    Add-Case $rows[12] ($zrRound.Count -eq 0) "rpu's report re-serialised unaltered still agrees, so the controls below differ by their alteration alone: $(if ($zrRound.Count) { $zrRound -join ' | ' } else { 'agrees' })"
    $zrDrop = @(Test-ReportAgrees $zrU (Edit-ZrReport $zrURep { param($o) $o.actionable = @(@($o.actionable) | Select-Object -Skip 1) }))
    Add-Case $rows[13] (@($zrDrop | Where-Object { $_ -like "C2: the entries' lines*" }).Count -eq 1) "rpu's report with its first entry removed: $($zrDrop -join ' | ')"
    $zrIdsEd = @(Test-ReportAgrees $zrU (Edit-ZrReport $zrURep { param($o) foreach ($e in @($o.actionable)) { if (@($e.ids).Count -gt 0) { $e.ids = @(); break } } }))
    Add-Case $rows[14] (@($zrIdsEd | Where-Object { $_ -like 'C2: entry *' }).Count -eq 1) "rpu's report with one entry's ids emptied: $($zrIdsEd -join ' | ')"
    $zrUnfEd = @(Test-ReportAgrees $zrU (Edit-ZrReport $zrURep { param($o) $o.unfinished = @(@($o.unfinished) | Select-Object -Skip 1) }))
    Add-Case $rows[15] (@($zrUnfEd | Where-Object { $_ -like 'C4: unfinished *' }).Count -eq 1) "rpu's report with one unfinished phase removed: $($zrUnfEd -join ' | ')"
    $zrBRep = (Invoke-X $fb @('status', '-Report', '-Remote')).Out
    $zrNextEd = @(Test-ReportAgrees $fb (Edit-ZrReport $zrBRep { param($o) $o.next = $null }))
    Add-Case $rows[16] (@($zrNextEd | Where-Object { $_ -like 'C5: status names next *' }).Count -eq 1) "the close fixture's report with next set to null: $($zrNextEd -join ' | ')"
    $zrSRep = (Invoke-X $sA @('status', '-Report', '-Remote')).Out
    $zrOEd = @(Test-ReportAgrees $sA (Edit-ZrReport $zrSRep { param($o) $o.others = @() }))
    Add-Case $rows[17] (@($zrOEd | Where-Object { $_ -like 'C5: others ids *' }).Count -eq 1) "the shared fixture's report with others emptied: $($zrOEd -join ' | ')"
    $zrUEd = @(Test-ReportAgrees $sA (Edit-ZrReport $zrSRep { param($o) $o.unowned = @() }))
    Add-Case $rows[18] (@($zrUEd | Where-Object { $_ -like 'C5: unowned ids *' }).Count -eq 1) "the shared fixture's report with unowned emptied: $($zrUEd -join ' | ')"

    # Reasons, one per kind.
    $zrUR = Get-ZrReport $zrU
    Add-Case $rows[19] (Test-ZrReason $zrUR 'W2.3' 'no-run-order') (Get-ZrReasonText $zrUR 'W2.3')
    Add-Case $rows[20] (Test-ZrReason $zrUR 'W2.2' 'phase-need' @('W2.1')) (Get-ZrReasonText $zrUR 'W2.2')
    Add-Case $rows[21] ((Test-ZrReason $zrUR 'W1.1' 'replan-hold' @('W1.3')) -and (Test-ZrReason $zrUR 'W1.2' 'replan-hold' @('W1.3'))) "$(Get-ZrReasonText $zrUR 'W1.1'); $(Get-ZrReasonText $zrUR 'W1.2')"
    Add-Case $rows[22] (Test-ZrReason $zrUR 'W2.4' 'waiting') (Get-ZrReasonText $zrUR 'W2.4')
    Add-Case $rows[23] ((Test-ZrReason $zrUR 'W2.1' 'lower-first' @('W1.3')) -and ([string]$zrUR.next.id -ceq 'W1.3')) "next $($zrUR.next.id); $(Get-ZrReasonText $zrUR 'W2.1')"
    $zrOR = Get-ZrReport $zrO
    Add-Case $rows[24] (Test-ZrReason $zrOR 'W3.1' 'workstream-need' @('W3', 'W1')) (Get-ZrReasonText $zrOR 'W3.1')
    Add-Case $rows[25] (Test-ZrReason $zrOR 'W2.1' 'unplaced' @('W2')) (Get-ZrReasonText $zrOR 'W2.1')
    Add-Case $rows[26] ((Test-ZrReason $zrOR 'W1.2' 'lower-first' @('W1.1')) -and ([string]$zrOR.next.id -ceq 'W1.1')) "next $($zrOR.next.id); $(Get-ZrReasonText $zrOR 'W1.2')"
    $zrTR = Get-ZrReport $zrT
    Add-Case $rows[27] ((Test-ZrReason $zrTR 'W1.1' 'tie' @('W2.1')) -and (Test-ZrReason $zrTR 'W2.1' 'tie' @('W1.1')) -and ($null -eq $zrTR.next)) "next null: $($null -eq $zrTR.next); $(Get-ZrReasonText $zrTR 'W1.1'); $(Get-ZrReasonText $zrTR 'W2.1')"
    Add-Case $rows[28] (Test-ZrReason $zrTR 'W1.2' 'lower-first' @('W1.1', 'W2.1')) (Get-ZrReasonText $zrTR 'W1.2')
    $zrSR = Get-ZrReport $sA
    $zrMine = [string](@(Get-ChildItem -LiteralPath (Join-Path $sA.Dir 'progress\people') -Filter '*.json' | ForEach-Object { [System.IO.File]::ReadAllText($_.FullName) | ConvertFrom-Json } | Where-Object { @($_.machines) -contains (Get-HomeCode $sA.Home) })[0].id)
    $zrTheirs = @(@($zrSR.unfinished) | Where-Object { [string]$_.owner -cne $zrMine })
    $zrNoAp = @($zrTheirs | Where-Object { -not (Test-ZrReason $zrSR ([string]$_.id) 'another-person') } | ForEach-Object { [string]$_.id })
    Add-Case $rows[29] (($zrTheirs.Count -gt 0) -and ($zrNoAp.Count -eq 0)) "$($zrTheirs.Count) unfinished phase(s) another person owns, $($zrNoAp.Count) without another-person$(if ($zrNoAp.Count) { ': ' + ($zrNoAp -join ', ') })"

    # The refusals: exit 90, nothing on stdout, the message on stderr; control: -Report alone.
    $zrRef = @(
        @(@('status', '-Report', '-Json'), 'status -Report cannot be combined with -Json'),
        @(@('status', '-Report', '-Actionable'), 'status -Report cannot be combined with -Actionable'),
        @(@('status', '-Remote'), '-Remote applies only to status -Report'))
    $zrRefOk = $true; $zrRefWhy = New-Object System.Collections.Generic.List[string]
    foreach ($zrRf in $zrRef) {
        $zrRfRes = Invoke-X $zrU $zrRf[0]
        $zrRfGood = ($zrRfRes.Code -eq 90) -and ([string]::IsNullOrWhiteSpace($zrRfRes.Out)) -and ($zrRfRes.Err.Contains($zrRf[1]))
        if (-not $zrRfGood) { $zrRefOk = $false }
        $zrRefWhy.Add("$($zrRf[0] -join ' '): exit $($zrRfRes.Code), stdout $($zrRfRes.Out.Length) char(s), message named: $($zrRfRes.Err.Contains($zrRf[1]))")
    }
    $zrRefCtl = Invoke-X $zrU @('status', '-Report')
    Add-Case $rows[30] ($zrRefOk -and ($zrRefCtl.Code -eq 0)) "$($zrRefWhy -join '; '); control status -Report exit $($zrRefCtl.Code)"

    # Control for the reasons: once W2.1 is delivered, W2.2 no longer carries phase-need.
    Invoke-X $zrU @('dispatch-close', '-Phase', 'W2.3', '-Name', 'left open') -XMust | Out-Null
    Complete-Phase $zrU 'W2.1'
    $zrUR2 = Get-ZrReport $zrU
    Add-Case $rows[31] ((Test-ZrReason $zrUR 'W2.2' 'phase-need' @('W2.1')) -and -not (Test-ZrReason $zrUR2 'W2.2' 'phase-need' @('W2.1'))) "after W2.1 is delivered: $(Get-ZrReasonText $zrUR2 'W2.2')"

    # A concluded project names no next item, and every unfinished phase says so.
    Invoke-X $zrO @('conclude-project', '-Detail', 'fixture') -XMust | Out-Null
    $zrOC = Get-ZrReport $zrO
    $zrNoCc = @(@($zrOC.unfinished) | Where-Object { -not (Test-ZrReason $zrOC ([string]$_.id) 'concluded') } | ForEach-Object { [string]$_.id })
    Add-Case $rows[32] (($null -eq $zrOC.next) -and (@($zrOC.unfinished).Count -gt 0) -and ($zrNoCc.Count -eq 0)) "next null: $($null -eq $zrOC.next); $(@($zrOC.unfinished).Count) unfinished, $($zrNoCc.Count) without concluded"
    $zrOCd = @(Test-ReportAgrees $zrO)
    Add-Case $rows[33] ($zrOCd.Count -eq 0) "$($zrO.Slug) concluded: $(if ($zrOCd.Count -eq 0) { 'agrees' } else { $zrOCd -join ' | ' })"

    # The fallback never fires, in any report this group took.
    $zrUnex = New-Object System.Collections.Generic.List[string]
    foreach ($zrTxt in $script:ZrReports) {
        $zrObj = $zrTxt | ConvertFrom-Json
        foreach ($zrP in @($zrObj.unfinished)) { foreach ($zrX in @($zrP.reasons)) { if ([string]$zrX.kind -ceq 'unexplained') { $zrUnex.Add("$($zrObj.project) $($zrP.id)") } } }
    }
    Add-Case $rows[34] (($script:ZrReports.Count -gt 0) -and ($zrUnex.Count -eq 0)) "$($script:ZrReports.Count) report(s), $($zrUnex.Count) unexplained$(if ($zrUnex.Count) { ': ' + ($zrUnex -join ', ') })"
} catch { Set-RowsFailed $rows $_ }

# The remote reading: plain status reads it once, status -Report not at all, -Report -Remote once.
# These three calls alone set KEEL_OUTWARD to allow, once the origin is a bare repository in scratch.
$rows = @('REPORT-remote-plain-CONTROL', 'REPORT-remote-off', 'REPORT-remote-on')
try {
    $zrBareFull = [System.IO.Path]::GetFullPath($zrBare)
    $zrIsBare = (Assert-G $zrBare @('rev-parse', '--is-bare-repository')).Out.Trim() -eq 'true'
    $zrOrigin = (Assert-G $zrG.Dir @('config', '--get', 'remote.origin.url')).Out.Trim()
    if (-not ($zrIsBare -and $zrBareFull.StartsWith($scratch + '\', [System.StringComparison]::OrdinalIgnoreCase) -and ([System.IO.Path]::GetFullPath($zrOrigin) -eq $zrBareFull))) {
        throw "the origin is not a bare repository inside the scratch home: $zrOrigin"
    }
    $zrCalls = @(@('plain', @('status')), @('off', @('status', '-Report')), @('on', @('status', '-Report', '-Remote')))
    $zrSeen = @{}
    foreach ($zrC in $zrCalls) {
        $zrTrace = Join-Path $scratch "rpg-trace-$($zrC[0]).txt"
        if (Test-Path -LiteralPath $zrTrace) { Remove-Item -LiteralPath $zrTrace -Force }
        $env:KEEL_OUTWARD = 'allow'
        $env:GIT_TRACE = $zrTrace
        try { $zrCRes = Invoke-X $zrG $zrC[1] }
        finally { $env:KEEL_OUTWARD = 'block'; Remove-Item Env:\GIT_TRACE -ErrorAction SilentlyContinue }
        $zrLs = 0
        if (Test-Path -LiteralPath $zrTrace) { $zrLs = ([regex]::Matches([System.IO.File]::ReadAllText($zrTrace), 'built-in: git ls-remote')).Count }
        $zrSeen[$zrC[0]] = [pscustomobject]@{ Code = $zrCRes.Code; Ls = $zrLs; Out = $zrCRes.Out }
    }
    Add-Case $rows[0] (($zrSeen['plain'].Code -eq 0) -and ($zrSeen['plain'].Ls -eq 1)) "plain status: exit $($zrSeen['plain'].Code), $($zrSeen['plain'].Ls) ls-remote call(s) traced"
    $zrOff = $zrSeen['off'].Out | ConvertFrom-Json
    Add-Case $rows[1] (($zrSeen['off'].Code -eq 0) -and ($zrSeen['off'].Ls -eq 0) -and ($zrOff.remote.asked -eq $false) -and ($zrOff.remote.read -eq $false)) "status -Report: exit $($zrSeen['off'].Code), $($zrSeen['off'].Ls) ls-remote call(s), remote.asked $($zrOff.remote.asked), remote.read $($zrOff.remote.read)"
    $zrOn = $zrSeen['on'].Out | ConvertFrom-Json
    Add-Case $rows[2] (($zrSeen['on'].Code -eq 0) -and ($zrSeen['on'].Ls -eq 1) -and ($zrOn.remote.asked -eq $true) -and ($zrOn.remote.read -eq $true)) "status -Report -Remote: exit $($zrSeen['on'].Code), $($zrSeen['on'].Ls) ls-remote call(s), remote.asked $($zrOn.remote.asked), remote.read $($zrOn.remote.read)"
} catch { Set-RowsFailed $rows $_ }

# The reported paths, in a project kept on this machine: a gate artifact written where the report
# says is accepted; one written where a shared project would keep it is not.
$rows = @('REPORT-paths-oneperson-CONTROL', 'REPORT-paths-oneperson')
try {
    $zrC1 = New-Fx 'rpc' $hM; Add-Ws $zrC1 'W1' 'Alpha'; Add-Ph $zrC1 'W1.1' 1; Add-Ph $zrC1 'W1.2' 2
    $zrCR = Get-ZrReport $zrC1
    $zrEnc = New-Object System.Text.UTF8Encoding($false)
    $zrGround = "Measured: fixture$($nl)$($nl)Not read: nothing else$nl"
    $zrWrong = Join-Path $zrC1.Dir 'progress\phases\W1.2\artifacts'
    New-Item -ItemType Directory -Path $zrWrong -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $zrWrong 'grounding.md'), $zrGround, $zrEnc)
    $zrCtl = Invoke-X $zrC1 @('record-verdict', '-Phase', 'W1.2', '-Gate', 'ground', '-Verdict', 'DONE')
    Add-Case $rows[0] ($zrCtl.Code -eq 96) "grounding.md written only into the shared shape's folder for W1.2: record-verdict exit $($zrCtl.Code)"
    $zrF = [string](@(@($zrCR.unfinished) | Where-Object { [string]$_.id -ceq 'W1.1' })[0].folder)
    New-Item -ItemType Directory -Path $zrF -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $zrF 'grounding.md'), $zrGround, $zrEnc)
    $zrOkV = Invoke-X $zrC1 @('record-verdict', '-Phase', 'W1.1', '-Gate', 'ground', '-Verdict', 'DONE')
    $zrCp = [string]$zrCR.changePath -eq (Get-StateFile $zrC1)
    Add-Case $rows[1] ($zrCp -and ($zrOkV.Code -eq 0)) "changePath is the state file: $zrCp; grounding.md written into W1.1's reported folder: record-verdict exit $($zrOkV.Code)"
} catch { Set-RowsFailed $rows $_ }

# ================================================================ LIST ==
# 'list -Json' carries each project the table lists, with the fields it reads; a report on each
# project whose root exists agrees with the text forms.
$rows = @('LIST-json', 'LIST-json-CONTROL', 'LIST-agree-lk', 'LIST-agree-lq', 'LIST-agree-lc', 'LIST-agree-ls')
try {
    $hL = Join-Path $scratch 'homes\L'
    New-Item -ItemType Directory -Path $hL -Force | Out-Null
    $zlK = New-Fx 'lk' $hL; Add-Ws $zlK 'W1' 'Alpha'; Add-Ph $zlK 'W1.1' 1; Add-Ph $zlK 'W1.2' 2; Complete-Phase $zlK 'W1.1'
    $zlQDir = Join-Path $scratch "projects\lq$runTag"
    New-Item -ItemType Directory -Path $zlQDir -Force | Out-Null
    $zlQ = [pscustomobject]@{ Dir = $zlQDir; Home = $hL; Machine = 'KOP-M'; Slug = "lq$runTag"; Fresh = $false }
    Invoke-X $zlQ @('init-project', '-Title', 'fixture lq', '-NoGit', '-Quarantine') -XMust | Out-Null
    Invoke-X $zlQ @('add-goal', '-Id', 'G1', '-Text', 'the goal') -XMust | Out-Null
    $zlC = New-Fx 'lc' $hL; Add-Ws $zlC 'W1' 'Alpha'; Add-Ph $zlC 'W1.1' 1
    Invoke-X $zlC @('conclude-project', '-Detail', 'fixture') -XMust | Out-Null
    $zlS = New-Fx 'ls' $hL 'KOP-M' -FxGit -FxUser 'List Person'; Add-Ws $zlS 'W1' 'Alpha'; Add-Ph $zlS 'W1.1' 1
    Save-Commit $zlS.Dir 'project'
    Invoke-X $zlS @('share-progress') -XMust | Out-Null
    Save-Commit $zlS.Dir 'shared'
    $zlD = New-Fx 'ld' $hL; Add-Ws $zlD 'W1' 'Alpha'; Add-Ph $zlD 'W1.1' 1
    Remove-Item -LiteralPath $zlD.Dir -Recurse -Force
    $zlRes = Invoke-K $hL (Get-HomeCode $hL) @('list', '-Json')
    $zlObj = $null
    try { $zlObj = $zlRes.Out | ConvertFrom-Json } catch { $zlObj = $null }
    $zlWant = @(
        @($zlK.Slug, $true, $false, $false, $false, 1, 2), @($zlQ.Slug, $true, $false, $false, $true, 0, 0),
        @($zlC.Slug, $true, $false, $true, $false, 0, 1), @($zlS.Slug, $true, $true, $false, $false, $null, $null),
        @($zlD.Slug, $false, $false, $false, $null, 0, 1))
    $zlBad = New-Object System.Collections.Generic.List[string]
    if ($null -eq $zlObj) { $zlBad.Add('does not parse') }
    else {
        foreach ($zlW in $zlWant) {
            $zlRow = @(@($zlObj.projects) | Where-Object { [string]$_.name -ceq $zlW[0] })
            if ($zlRow.Count -ne 1) { $zlBad.Add("$($zlW[0]): $($zlRow.Count) row(s)"); continue }
            $zlR = $zlRow[0]
            $zlGot = @($zlR.rootExists, $zlR.shared, $zlR.concluded, $zlR.quarantine, $zlR.delivered, $zlR.phases)
            for ($zlI = 0; $zlI -lt 6; $zlI++) {
                $zlE = $zlW[$zlI + 1]; $zlA = $zlGot[$zlI]
                $zlSame = if ($null -eq $zlE) { $null -eq $zlA } else { ($null -ne $zlA) -and ([string]$zlA -eq [string]$zlE) }
                if (-not $zlSame) { $zlBad.Add("$($zlW[0]) field $zlI is '$zlA', not '$zlE'") }
            }
        }
    }
    Add-Case $rows[0] (($zlRes.Code -eq 0) -and ($zlBad.Count -eq 0)) "list -Json exit $($zlRes.Code); $(if ($zlBad.Count) { $zlBad -join ' | ' } else { 'five projects, each field as set up' })"
    $zlPlain = Invoke-K $hL (Get-HomeCode $hL) @('list')
    $zlPlainJson = $true
    try { $null = $zlPlain.Out | ConvertFrom-Json } catch { $zlPlainJson = $false }
    $zlNamed = @($zlWant | Where-Object { $zlPlain.Out.Contains([string]$_[0]) }).Count
    Add-Case $rows[1] ((-not $zlPlainJson) -and ($zlNamed -eq 5)) "plain list parses as JSON: $zlPlainJson; names $zlNamed of the 5 projects"
    $zlAgree = @(@($zlK, 2), @($zlQ, 3), @($zlC, 4), @($zlS, 5))
    foreach ($zlPair in $zlAgree) {
        $zlDiff = @(Test-ReportAgrees $zlPair[0])
        Add-Case $rows[$zlPair[1]] ($zlDiff.Count -eq 0) "$($zlPair[0].Slug): $(if ($zlDiff.Count -eq 0) { 'agrees' } else { $zlDiff -join ' | ' })"
    }
} catch { Set-RowsFailed $rows $_ }

Write-Output 'NOT RUN  -RealProjects - human-invoked, read only over the real state home.'
}


# ======================================================== -RealProjects ==
if ($RealProjects) {
    Write-Output 'NOT RUN  WALK, VERB, SHARED, KIND, GOAL, HOOK, REPORT, LIST - -RealProjects runs the comparison alone.'
    $rpAllowed = 'planned under keel|Check the CHANGELOG between them|COULD NOT REACH|have NOT reached|is NOT on the remote|STALE - written at|was NOT checked'
    function Compare-Wrappers {
        # status and tree with the baseline wrapper, then this one: exit codes, lines (the allowed
        # ones set aside and quoted), and state.json's SHA-256 before and after.
        param([string]$CwHome, [string]$CwDir, [string]$CwState)
        $cwShaBefore = Get-Sha ([System.IO.File]::ReadAllBytes($CwState))
        $cwOut = New-Object System.Collections.Generic.List[string]
        $cwSame = $true
        foreach ($cwVerb in @('status', 'tree')) {
            $cwA = Invoke-K $CwHome $realEnv['COMPUTERNAME'] @($cwVerb, '-Path', $CwDir) $baseWrapper
            $cwB = Invoke-K $CwHome $realEnv['COMPUTERNAME'] @($cwVerb, '-Path', $CwDir) $utWrapper
            if ($cwA.Code -ne $cwB.Code) { $cwSame = $false; $cwOut.Add("$cwVerb exit $($cwA.Code) then $($cwB.Code)") }
            # The allowed lines leave both sides first, so the rest still line up and a line moved
            # out of place still counts; each allowed line one side printed and the other did not is
            # quoted.
            $cwAKeep = @(@($cwA.Lines) | Where-Object { $_ -notmatch $rpAllowed })
            $cwBKeep = @(@($cwB.Lines) | Where-Object { $_ -notmatch $rpAllowed })
            foreach ($cwD in @(Compare-Object -ReferenceObject @($cwAKeep) -DifferenceObject @($cwBKeep) -SyncWindow 0 -CaseSensitive)) {
                $cwSame = $false; $cwOut.Add("DIFFERS: $cwVerb $($cwD.SideIndicator) $($cwD.InputObject)")
            }
            $cwAAllowed = @(@($cwA.Lines) | Where-Object { $_ -match $rpAllowed })
            $cwBAllowed = @(@($cwB.Lines) | Where-Object { $_ -match $rpAllowed })
            foreach ($cwD in @(Compare-Object -ReferenceObject @($cwAAllowed) -DifferenceObject @($cwBAllowed) -CaseSensitive)) {
                $cwOut.Add("allowed: $cwVerb $($cwD.SideIndicator) $($cwD.InputObject)")
            }
        }
        $cwShaAfter = Get-Sha ([System.IO.File]::ReadAllBytes($CwState))
        if ($cwShaBefore -ne $cwShaAfter) { $cwSame = $false; $cwOut.Add('state.json SHA-256 moved') }
        return [pscustomobject]@{ Same = $cwSame; Notes = $cwOut.ToArray() }
    }
    $rpStates = @(Get-ChildItem -LiteralPath $realStateHome -Directory | Sort-Object Name)
    $rpRoot = Split-Path -Parent (Split-Path -Parent $repoRoot)
    $rpFolders = @{}
    foreach ($rpK in @(Get-ChildItem -LiteralPath (Split-Path -Parent $repoRoot) -Recurse -Depth 3 -Filter 'keel.json' -File -ErrorAction SilentlyContinue)) {
        $rpCfg = $null
        try { $rpCfg = [System.IO.File]::ReadAllText($rpK.FullName) | ConvertFrom-Json } catch { $rpCfg = $null }
        if ($null -eq $rpCfg -or $null -eq $rpCfg.PSObject.Properties['name']) { continue }
        $rpLeaf = Split-Path -Leaf $rpK.DirectoryName
        if (-not $rpFolders.ContainsKey($rpLeaf)) { $rpFolders[$rpLeaf] = $rpK.DirectoryName }
    }
    $rpNames = @($rpStates | ForEach-Object { $_.Name })
    $rpNoFolder = @($rpNames | Where-Object { -not $rpFolders.ContainsKey($_) })
    $rpNoState = @(@($rpFolders.Keys) | Where-Object { $rpNames -notcontains $_ } | Sort-Object)
    Add-Case 'REAL-census' ($rpNoFolder.Count -eq 0) "$($rpNames.Count) state folder(s): $($rpNames -join ', '); with no project folder: $($rpNoFolder -join ', '); folders with no state: $($rpNoState -join ', ')"
    foreach ($rpS in $rpStates) {
        if (-not $rpFolders.ContainsKey($rpS.Name)) { continue }
        $rpState = Join-Path $rpS.FullName 'state.json'
        if (-not (Test-Path -LiteralPath $rpState)) { Add-Case "REAL-$($rpS.Name)" $false 'no state.json'; continue }
        $rpCmp = Compare-Wrappers $realEnv['USERPROFILE'] $rpFolders[$rpS.Name] $rpState
        Add-Case "REAL-$($rpS.Name)" $rpCmp.Same ("$($rpFolders[$rpS.Name]); " + $(if ($rpCmp.Notes.Count -gt 0) { $rpCmp.Notes -join ' | ' } else { 'identical' }))
    }
    # The positive control: the same comparison on a scratch project after one 'order -Set'.
    $rpFx = New-Fx 'rp' $hM; Add-Ws $rpFx 'W1' 'Alpha'; Add-Ws $rpFx 'W2' 'Beta'; Add-Ph $rpFx 'W1.1' 1
    $rpBefore = Compare-Wrappers $hM $rpFx.Dir (Get-StateFile $rpFx)
    Invoke-X $rpFx @('order', '-Set', 'W2,W1') -XMust | Out-Null
    $rpAfter = Compare-Wrappers $hM $rpFx.Dir (Get-StateFile $rpFx)
    Add-Case 'REAL-control' ($rpBefore.Same -and -not $rpAfter.Same) "a scratch project compares equal before 'order -Set' ($($rpBefore.Same)) and differs after ($(-not $rpAfter.Same))"
}
}
catch {
    $script:Harness = $_
}
finally {
    foreach ($evName in @($realEnv.Keys)) { [Environment]::SetEnvironmentVariable($evName, $realEnv[$evName], 'Process') }
}

if ($null -ne $script:Harness) {
    Write-Output "test-ordered-plan: $($script:CaseCount) case(s), $($script:FailCount + 1) failure(s)"
    [Console]::Error.WriteLine("test-ordered-plan: the harness failed: $($script:Harness.Exception.Message)")
    exit 6
}

# The real state home must hold no project of this run.
$realProjectsAfter = @()
if (Test-Path -LiteralPath $realStateHome) { $realProjectsAfter = @(Get-ChildItem -LiteralPath $realStateHome -Directory | ForEach-Object { $_.Name }) }
$breach = @($realProjectsAfter | Where-Object { $realProjectsBefore -notcontains $_ -and $_ -like "*$runTag" })
if ($breach.Count -gt 0) {
    Write-Output "test-ordered-plan: $($script:CaseCount) case(s), $($script:FailCount + 1) failure(s)"
    [Console]::Error.WriteLine('test-ordered-plan: a project of this run appeared in the real state home.')
    exit 5
}
if (-not $Keep) { Remove-Item -LiteralPath $scratch -Recurse -Force -ErrorAction SilentlyContinue }

Write-Output "test-ordered-plan: $($script:CaseCount) case(s), $($script:FailCount) failure(s)"
if ($script:FailCount -gt 0) { exit 1 }
exit 0
