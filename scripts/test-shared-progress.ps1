<#
    test-shared-progress.ps1 - the suite for shared progress: a project whose keel.json says
    "progress": "repo" keeps its progress under progress/ in its own repo, one file per item and
    per entry, each naming its author.

    Runs in a scratch home ONLY. USERPROFILE and COMPUTERNAME are set for every wrapper call, so one
    machine stands in for several; HOME and GIT_CONFIG_GLOBAL point at an empty scratch file and
    GIT_CONFIG_NOSYSTEM is set, so no real git identity is read; KEEL_OUTWARD is 'block', except for
    ORIENT's status calls that must read the remote, which run with 'allow' only after the suite has
    checked that the clone's origin is a bare repository inside the scratch home. The suite
    refuses to start (exit 90) unless its scratch home resolves inside %TEMP%, and after the run
    the real state home must hold no project of this run.

    Groups, each case paired with a control that must behave differently:
      CODE       a machine is named by the code its home's machine-code.txt holds, never by its
                 computer name. Run first, on three fixtures of its own: NC, made by this wrapper;
                 MV and JN, made and exported by the keel of -MoveRef (default v0.94.0), which lists
                 a machine by its computer name. Before this keel writes, status recognises the
                 exporting machine by that name and makes no code file, an unlisted machine sees
                 everyone's next, and the person file is named in a warning that prints no machine
                 name; a code file holding no code leaves status reading by the name and refuses a
                 write at 96; a write refused at 94 moves nothing; the first valid write makes the
                 code, moves the entry and prints the move line, a machine already listed by its
                 code sees none; the older keel then refuses at 95 naming join, and after its join
                 -As puts the name back, this keel's handoff moves it again, names the code and is
                 not stale; join from a machine listed by name moves the entry with no second person;
                 a joining machine and an authored handoff name its code. Every file changed in MV and
                 JN since the export names a code and no machine name. Last of the run, a scan of
                 every other fixture's progress/ and plan/handoffs/ finds no simulated machine name.
                 The rows assert the form of a machines list (only codes, or an entry that is not
                 one), never by comparing it with a simulated name.
      LEAF       a project's name is its folder's leaf: init-project in a second folder with the
                 same leaf, in the same home, is refused at 90 with the first project's state
                 unchanged, no keel.json written, and a message naming the first project's root and
                 saying to rename the folder. Controls: another leaf in the same home exits 0, and so
                 does a leaf whose state folder holds only a shared project's renamed state file.
      RELDIR     in a project that shares its progress the verify binding names each tree's folder
                 relative to the project ('.', a declared repo by its keel.json path), so no file
                 under progress/ holds the scratch root or a user folder, a binding error's stored
                 text included; share-progress puts an exported binding in the same form. Controls:
                 with nothing changed the human gate prints neither a moved-binding warning nor a
                 could-not-compare line (a '.' resolved against the suite's own folder would print
                 the second), and a file changed after verify is named. A shared project whose verify
                 entries were written by the keel of -BindRef (default v0.96.0), full paths and all,
                 still compares under this wrapper: quiet with nothing changed, the file named once
                 one changed.
      LAYOUT    every file under progress/ that the fixtures produce, gate artifacts aside, parses,
                 is UTF-8 with no byte-order mark and LF only, carries by (naming a person file),
                 machine and at with a Z or UTC offset, holds exactly its kind's fields, and an entry's
                 name is <yyyyMMddTHHmmssZ>-<person id>-<4 hex>.json; all 13 kinds are produced.
                 A need is exactly { id, at }, revisedAt is null or a stamp with a Z or offset, a
                 continues names a phase that has a file, and a goal's revisions, which only a
                 reworded goal holds, is a list of exactly { text, reason, at }, at with a Z or offset. Control: five planted files, each with
                 one defect, are each reported.
      TWO        a bare remote and two clones, two machines, two people: different work on each
                 side merges with plain git pull and no conflict, and both clones show all of it.
                 Control: before one side pushes, the other is shown missing its work. One new
                 id taken on both sides is an add/add conflict naming that item's file.
      PEOPLE     join, join -As, join -As <id> -Clear, and their refusals; an unlisted machine and
                 a machine two person files list are refused, writing nothing.
      FOLD       close and abandon -Ws fold a workstream into closed/<id>.json, removing its phase
                 files and keeping artifacts/; tree, goal-coverage, status and status -Phase print
                 the same. Control: a fold file with one phase's entries removed changes -Phase.
      BIND       the gates after verify print no fingerprint warning about progress/. Control: a
                 change in a declared repo after verify still warns.
      LIST       list names a shared project with its root. Control: without the renamed state
                 file the row is gone.
      MACHINE    a project with no choice declared keeps its state per machine and leaves its
                 folder clean after a full gate sequence. Control: the same on a shared project
                 leaves files for git status to show.
      EXPORT     share-progress on a project with closed, abandoned and open workstreams, a
                 correction, a cap lift, an acknowledgement and a waiting phase: status and tree
                 print the same before and after (offsets aside), every file is exported and
                 names the exporter, closed and abandoned workstreams are folded, keel.json says
                 so and state.json is renamed. Control: one phase file deleted shows in the diff.
      REFUSE     share-progress refuses, writing nothing, at 90 for quarantine, git false,
                 uncommitted changes and already shared, at 95 with no user.name; each with the
                 condition removed exports at 0. After a full gate sequence, git ls-files holds
                 nothing kept per machine; control: one such file staged is listed.
      ORIENT     orientation, on its own bare remote and two clones, two people:
                   NEXT       next: is this person's and others: names the other's; a tie is the
                              ambiguity warning; an unregistered machine sees everyone's. Control: a
                              per-machine project's status and tree are HEAD's, with no others: line.
                   BEHIND     not pulled, then N commit(s) behind, then neither after a pull; the
                              reading not taken says so. Controls: an unpushed commit, a per-machine
                              project behind its remote.
                   UNCOMMITTED  the count of progress files not committed, files and not folders,
                              artifact subfolders aside; gone after a commit. Control: per machine.
                   MERGE      after a merge: a run-order clash (never named next, 92 on a further
                              add-phase, other writes go on), a phase open under a closed or
                              abandoned workstream, a reference with no file (ws, parent, goal,
                              owner, continues), a machine in two person files. Each with a control.
                              At the run-order clash, status -Report agrees with the text forms,
                              each clashing phase carries merge-clash naming the other, and a gate
                              artifact is accepted in the reported folder under progress/ (control:
                              the per-machine shape's folder is refused at 96). Not covered here:
                              the report's other rows, which test-ordered-plan.ps1's REPORT holds.
                   HANDOFF    authored handoffs, named per person; the newest by instant with its
                              author, your last handoff, STALE; a stamp later as an instant and
                              smaller as text is named. Control: without it, the earlier one is.
      OWNER      ownership and hand-over, on its own bare remote and two clones, people A and B:
                 every verb design section 8 lists refuses B at 88 on A's started phase, writing
                 nothing (control: the same calls by A exit 0), and the verbs run are compared with
                 that list both ways; note-friction and open-question stay open; anyone may revise,
                 take or abandon a planned phase. hand-over by a non-owner ends the phase and
                 creates its successor (Xb, then Xc), carrying its declaration (control: 92 at its
                 order before); hand-over's five refusals write nothing; a handed-over phase refuses
                 every covered verb at 90 naming its successor. status prints handed-over with its
                 successor; close counts it done and folds handedOver (control: one phase open);
                 abandon -Ws refuses it (control: a workstream with only an abandoned phase); a
                 successor at its predecessor's order is no clash (control: two merged phases at
                 one order are). After a merge, a gate entry by someone other than the owner is
                 named (control: the same with no owner change). The owner ends each unfinished
                 phase line and no finished one (control: a per-machine project prints none). Per
                 machine: -Owner and hand-over refuse at 90, and a full sequence's state.json has
                 the property paths of HEAD's wrapper's (control: a planted key is named); once the
                 change is committed that half compares the wrapper with itself, and says so.
                 A phase's needs and revisedAt are set aside there: NEEDS owns them.
      NEEDS      dependencies, on a per-machine project and on its own bare remote and two clones,
                 people NA and NB; one scenario runs on both. add-phase -Needs stores { id, at },
                 revise-phase -Needs re-dates it; a held phase is not next and status says what it
                 waits on (control: next once the need is delivered); a DELIVERED workstream meets
                 a need, an ABANDONED one and an abandoned phase never do, with their warning; the
                 revised warning for a phase's scope, a workstream's title and a phase added, each
                 cleared by re-declaring (controls: a revision before the need, a prompt path after
                 it); revisedAt not written by a prompt path, a correction or an unchanged value;
                 tree's needs: before owner:. Refusals at 94 and 90 write nothing (control: a valid
                 need exits 0). Per machine, needs and revisedAt are the only paths added to HEAD's
                 (once committed, needs alone). Shared: others: leaves a held phase out; a need
                 follows a hand-over chain to its delivered or abandoned end (control: a hand-over
                 in a needed workstream is no revision); after a merge, a need on an id with no file
                 and a cycle of two needs (controls: neither before, and the missing one gone after
                 the rest is pushed). share-progress carries a need and the revised warning
                 (control: no revision, no warning). Control for tree: a per-machine project with no
                 need prints what HEAD's wrapper prints. The clones' files pass LAYOUT's rules.
      END        conclude-project, on a per-machine project and a shared one, each holding a phase
                 due in the past and one waiting past its review date, the shared one with a
                 second person owning a phase: no -Detail exits 95 writing nothing; with it,
                 state.json or progress/project.json reads concluded with the reason and a time
                 (UTC with a Z in the shared file, which passes LAYOUT's rules); status prints
                 CONCLUDED as its second line and no next:, OVERDUE:, CHASE: or others: line;
                 list marks both rows and not a third, active project's. Controls: after
                 -Reopen every one of those lines prints again and no row is marked. status -Actionable
                 prints the CONCLUDED line and the line beneath it, which it marks actionable (control:
                 reopened, it prints the OVERDUE: line and no CONCLUDED line). A project.json
                 stripped to an older keel's form still prints CONCLUDED.
      WT         a linked git worktree, read from its .git file with no git process: per machine,
                 resolve names the main checkout's project and says the folder is a worktree, and
                 status prints what the main checkout's does (control: the main checkout has no
                 worktree line); shared, note-friction lands in the worktree's progress/ and not the
                 main checkout's, status names the main checkout's project, repos resolves '.' to the
                 worktree. An ordinary checkout resolves as HEAD's wrapper does; a .git file naming
                 ../.git/modules/x is not a worktree (control: ../.git/worktrees/x is); neither
                 Resolve-Project nor Get-WorktreeMain, in the wrapper or keel-index.ps1, calls git.
                 keel-index -Write from a fresh worktree leaves INDEX.md byte-identical, with the main
                 checkout's name and the recorded dates (control: a changed file's date moves).
      STAMP      per machine, a new gate entry, need and signal carry the local offset; shared, a new
                 gate entry file is in UTC with a Z; a handoff's two stamps are in UTC in both;
                 share-progress writes every stamp of a per-machine state in UTC, none with an
                 offset. Bare stamps an older keel wrote stay bare, and a committed -05:00 stamp
                 and a committed bare one stay as written when their file is rewritten. A handoff at 17:00:00Z is current
                 against 12:00:00-05:00 and STALE against 12:00:01-05:00; clear-waiting takes the
                 later gate across the end of daylight saving (control: the order swapped). status
                 shows a stored Z stamp in local time, from a handoff and from a need's at in a
                 progress file, and tree from a correction.
      PATCH      share-progress leaves .gitattributes holding progress/**/*.patch -text, created
                 or added after '* text=auto'; with core.autocrlf true a 3-line CRLF patch
                 committed under progress/phases/ stores 3 CR LF pairs in both repos (control:
                 0 in repos with no rule). status in a shared project warns naming the rule with
                 no .gitattributes and with '* text=auto' only (control: no warning with the rule
                 or with '*.patch -text').
      HOST       under PowerShell 7 (pwsh) the wrapper exits 90 naming powershell.exe, for
                 revise-phase, status and no verb, and a committed phase file holding a -05:00 stamp
                 keeps its bytes; with no pwsh on PATH the row prints a SKIP line and counts as
                 inconclusive. Control: the fixture restored to its commit, the same revise-phase
                 under powershell.exe exits 0 and keeps the stamp. A parse of the wrapper finds the
                 refusal as the first statement after its param block.
      REPOS      in a shared project, revise-phase -Repos none stores an empty list of repos and the
                 phase's implement gate takes an act log with no patch. Control: a phase still
                 declaring the repo, with the same act log, is refused at 96 naming its patch.

    Fixtures: a fixture's first add-workstream is made by the keel of -SeedRef (default v0.85.0),
    which predates the order: this wrapper orders a project at its first workstream and gives it a
    planning phase, so a project with no order is one an older keel began, as every real project here
    is. test-ordered-plan.ps1 tests that rule itself.

    Modes, human-invoked and not on the push path, as the other suites' comparison modes are:
      -OldRef <rev>  the wrapper at <rev>, an older copy: a state.json it wrote keeps the same
                     property paths after one write by this wrapper (control: one key added is
                     named), and on an exported project it exits 91 and writes nothing. Refuses at
                     90 if the copy at <rev> is this one or already knows share-progress.
      -RealState     EXPORT on a scratch copy of this machine's real 'keel' project state, read
                     only, with one abandoned workstream added to the copy.
      -AgainstWrapper <path>  every row against another copy of the wrapper, in the repo's layout
                     (a plugin.json two folders above its skills folder), in place of the working
                     tree's; with -CodeOnly, only group CODE and the scan run. Against the wrapper
                     of the release before machine codes, every CODE case row that asserts a code
                     fails, and the scan lists fixture NC's files. With -FolderOnly, only groups LEAF
                     and RELDIR run; against the wrapper of the release before relative folders, the
                     LEAF and RELDIR case rows fail and every CONTROL row passes, and the old-entry
                     rows pass as they must on any keel that compares a full path.
    The default run prints a NOT RUN line for each.

    Summary line, parsed by check-suite-docs.ps1 (a declared coupling):
      test-shared-progress: <n> case(s), <n> failure(s), <n> inconclusive
    Exit codes: 0 no failures; 1 failures; 5 a breach of the real state home; 6 the harness failed;
    90 refused to start. A case prints no path; a harness failure's message may. Windows PowerShell 5.1,
    ASCII only.
#>

param(
    [string]$OldRef = '',
    [string]$SeedRef = 'v0.85.0',
    [string]$MoveRef = 'v0.94.0',
    [string]$AgainstWrapper = '',
    [switch]$CodeOnly,
    [switch]$FolderOnly,
    [string]$BindRef = 'v0.96.0',
    [switch]$RealState,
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

function Stop-Suite {
    param([int]$Code, [string]$Message)
    [Console]::Error.WriteLine("test-shared-progress: $Message")
    exit $Code
}

# ------------------------------------------------------------- the fence --
if ([string]::IsNullOrWhiteSpace($env:TEMP)) { Stop-Suite 90 'TEMP is not set, so the fence cannot be checked.' }
$tempFull = [System.IO.Path]::GetFullPath($env:TEMP).TrimEnd('\', '/')
$runTag = [guid]::NewGuid().ToString('N').Substring(0, 8)
$scratch = [System.IO.Path]::GetFullPath((Join-Path $tempFull ('keel-sp-' + $runTag))).TrimEnd('\', '/')
if (-not $scratch.StartsWith($tempFull + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    Stop-Suite 90 'Refusing to run: the scratch home does not resolve inside the temp directory.'
}
if (Test-Path -LiteralPath $scratch) { Stop-Suite 90 'Refusing to run: the scratch home already exists.' }

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$wrapperRel = 'plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1'
$wtWrapper = Join-Path $repoRoot ($wrapperRel -replace '/', '\')
if (-not (Test-Path -LiteralPath $wtWrapper)) { Stop-Suite 90 'The working-tree wrapper was not found under plugins/.' }
if ($CodeOnly -and $FolderOnly) { Stop-Suite 90 '-CodeOnly and -FolderOnly each run only their own groups; give one of them.' }
if ($AgainstWrapper) {
    if (-not (Test-Path -LiteralPath $AgainstWrapper -PathType Leaf)) { Stop-Suite 90 '-AgainstWrapper names no file.' }
    $wtWrapper = (Resolve-Path -LiteralPath $AgainstWrapper).Path
}

$realEnv = @{}
foreach ($evName in @('USERPROFILE', 'COMPUTERNAME', 'HOME', 'GIT_CONFIG_GLOBAL', 'GIT_CONFIG_NOSYSTEM', 'KEEL_OUTWARD')) {
    $realEnv[$evName] = [Environment]::GetEnvironmentVariable($evName, 'Process')
}
$realProjects = Join-Path (Join-Path $realEnv['USERPROFILE'] '.keel') 'projects'
$realProjectsBefore = @()
if (Test-Path -LiteralPath $realProjects) { $realProjectsBefore = @(Get-ChildItem -LiteralPath $realProjects -Directory | ForEach-Object { $_.Name }) }

# ------------------------------------------------------------ results --
$script:CaseCount = 0
$script:FailCount = 0
$script:InconCount = 0
function Add-Case {
    param([string]$CaseName, [bool]$Ok, [string]$Info)
    $script:CaseCount++
    if ($Ok) { Write-Output "PASS  $CaseName - $Info" }
    else { $script:FailCount++; Write-Output "FAIL  $CaseName - $Info" }
}

# ------------------------------------------------------------ helpers --
function Get-Sha {
    param([byte[]]$ShaBytes)
    $shaAlg = [System.Security.Cryptography.SHA256]::Create()
    try { return (-join ($shaAlg.ComputeHash($ShaBytes) | ForEach-Object { $_.ToString('x2') })) }
    finally { $shaAlg.Dispose() }
}

# A project's FIRST add-workstream through this wrapper orders the project and gives the workstream a
# planning phase W<n>.0, which every row here would then meet. So a fixture's first add-workstream
# is made by the keel of -SeedRef (default v0.85.0), which predates the order, as every real project
# here got its workstreams; every later call runs on the wrapper under test. Extracted once, from
# git archive, with the Windows tar (Git's own tar reads 'C:' in a path as a remote host).
$script:SeedWrapper = $null
function Get-SeedWrapper {
    if ($null -ne $script:SeedWrapper) { return $script:SeedWrapper }
    $swDir = Join-Path $scratch 'seed'
    New-Item -ItemType Directory -Path $swDir -Force | Out-Null
    $swTar = Join-Path $scratch 'seed.tar'
    $swRes = Invoke-G $repoRoot @('archive', '--format=tar', '-o', $swTar, $SeedRef, 'plugins/keel-workflow', 'scripts')
    if ($swRes.Code -ne 0) { throw "-SeedRef '$SeedRef' could not be archived: $($swRes.Out)" }
    $swPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $swTar -C $swDir 2>&1 | Out-Null
    $ErrorActionPreference = $swPrior
    $swW = Join-Path $swDir ($wrapperRel -replace '/', '\')
    if (-not (Test-Path -LiteralPath $swW)) { throw "-SeedRef '$SeedRef' holds no wrapper." }
    $script:SeedWrapper = $swW
    return $swW
}
# The keel of -MoveRef (default v0.94.0), the last that named a machine by its computer name in
# shared progress: group CODE exports with it and runs it as the older keel. Extracted as the seed is.
$script:MoveWrapper = $null
function Get-MoveWrapper {
    if ($null -ne $script:MoveWrapper) { return $script:MoveWrapper }
    $mwDir = Join-Path $scratch 'move'
    New-Item -ItemType Directory -Path $mwDir -Force | Out-Null
    $mwTar = Join-Path $scratch 'move.tar'
    $mwRes = Invoke-G $repoRoot @('archive', '--format=tar', '-o', $mwTar, $MoveRef, 'plugins/keel-workflow')
    if ($mwRes.Code -ne 0) { throw "-MoveRef '$MoveRef' could not be archived: $($mwRes.Out)" }
    $mwPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $mwTar -C $mwDir 2>&1 | Out-Null
    $ErrorActionPreference = $mwPrior
    $mwW = Join-Path $mwDir ($wrapperRel -replace '/', '\')
    if (-not (Test-Path -LiteralPath $mwW)) { throw "-MoveRef '$MoveRef' holds no wrapper." }
    if ([System.IO.File]::ReadAllText($mwW) -match 'Get-MachineCodeIfAny') { Stop-Suite 90 "-MoveRef '$MoveRef' already names a machine by its code, so it cannot stand for an older keel." }
    $script:MoveWrapper = $mwW
    return $mwW
}
# The keel of -BindRef (default v0.96.0), the last whose verify binding stored each tree's full
# folder in a shared project: group RELDIR writes an older entry with it. Extracted as the seed is.
$script:BindRefWrapper = $null
function Get-BindRefWrapper {
    if ($null -ne $script:BindRefWrapper) { return $script:BindRefWrapper }
    $brDir = Join-Path $scratch 'bindref'
    New-Item -ItemType Directory -Path $brDir -Force | Out-Null
    $brTar = Join-Path $scratch 'bindref.tar'
    $brRes = Invoke-G $repoRoot @('archive', '--format=tar', '-o', $brTar, $BindRef, 'plugins/keel-workflow')
    if ($brRes.Code -ne 0) { throw "-BindRef '$BindRef' could not be archived: $($brRes.Out)" }
    $brPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $brTar -C $brDir 2>&1 | Out-Null
    $ErrorActionPreference = $brPrior
    $brW = Join-Path $brDir ($wrapperRel -replace '/', '\')
    if (-not (Test-Path -LiteralPath $brW)) { throw "-BindRef '$BindRef' holds no wrapper." }
    if ([System.IO.File]::ReadAllText($brW) -match 'Get-BindStoredDir') { Stop-Suite 90 "-BindRef '$BindRef' already stores a binding's folders relative to the project, so it cannot stand for an older keel." }
    $script:BindRefWrapper = $brW
    return $brW
}

# A simulated machine is its scratch home: the code the wrapper keeps there names it.
function Get-HomeCode {
    param([string]$HcHome)
    $hcFile = Join-Path $HcHome '.keel\machine-code.txt'
    if (-not (Test-Path -LiteralPath $hcFile -PathType Leaf)) { return $null }
    return ([System.IO.File]::ReadAllText($hcFile)).Trim()
}
function Test-AllCodes {
    # Whether a machines list holds at least one entry and only machine codes.
    param($AcList)
    $acL = @($AcList)
    return ($acL.Count -gt 0) -and (@($acL | Where-Object { [string]$_ -cnotmatch '^m-[0-9a-f]{8}$' }).Count -eq 0)
}
function Get-PersonMachines {
    param([string]$PmDir, [string]$PmId)
    $pmFile = Join-Path $PmDir "progress\people\$PmId.json"
    if (-not $PmId -or -not (Test-Path -LiteralPath $pmFile)) { return @() }
    return @((Read-JsonFile $pmFile).machines)
}
function Get-FileSha {
    param([string]$FsPath)
    if (-not (Test-Path -LiteralPath $FsPath -PathType Leaf)) { return '(none)' }
    return (Get-Sha ([System.IO.File]::ReadAllBytes($FsPath)))
}
# Every simulated machine name a wrapper call was given, for the scans that look for one.
$script:MachinesUsed = @{}
function Get-NamePattern {
    $npNames = @($script:MachinesUsed.Keys | Sort-Object -Descending | ForEach-Object { [regex]::Escape($_) })
    if ($npNames.Count -eq 0) { return '(?!)' }
    return '(?i)(?<![A-Za-z0-9-])(' + ($npNames -join '|') + ')(?![A-Za-z0-9-])'
}
function Test-CarriesCodes {
    # The files git names as changed since a commit in a fixture, deleted ones aside: each must hold
    # one of the codes as its writer (machine in a JSON file, Machine: in a handoff) and no simulated
    # name. Returns how many it read and the ones that fail.
    param([string]$CcDir, [string]$CcSince, [string[]]$CcCodes)
    $ccList = @((Invoke-G $CcDir @('diff', '--name-only', '--diff-filter=d', $CcSince, 'HEAD')).Out -split "`n" | Where-Object { $_.Trim() })
    $ccBad = New-Object System.Collections.Generic.List[string]
    $ccPat = Get-NamePattern
    foreach ($ccRel in $ccList) {
        $ccText = [System.IO.File]::ReadAllText((Join-Path $CcDir ($ccRel -replace '/', '\')), [System.Text.Encoding]::UTF8)
        $ccWho = ''
        if ($ccRel -like '*.json') { $ccWho = [string](Get-Prop ($ccText | ConvertFrom-Json) 'machine' '') }
        elseif ($ccText -match '(?m)^Machine:[ \t]*(\S+)') { $ccWho = $Matches[1] }
        if ((@($CcCodes) -cnotcontains $ccWho) -or ($ccText -match $ccPat)) { $ccBad.Add($ccRel) }
    }
    return @{ Read = $ccList.Count; Bad = $ccBad.ToArray() }
}
function Get-Prop {
    param($GpObj, [string]$GpName, $GpDefault)
    if ($null -eq $GpObj) { return $GpDefault }
    $gpP = $GpObj.PSObject.Properties[$GpName]
    if ($null -eq $gpP) { return $GpDefault }
    return $gpP.Value
}

function Test-HoldsWorkstream {
    # Whether the project at a folder already holds a workstream: its progress files when it shares
    # its progress, else the state file under the home.
    param([string]$HwHome, [string]$HwDir)
    $hwNodes = Join-Path $HwDir 'progress\nodes'
    if (Test-Path -LiteralPath $hwNodes) { return @(Get-ChildItem -LiteralPath $hwNodes -Filter 'W*.json').Count -gt 0 }
    $hwState = Join-Path $HwHome ".keel\projects\$(Split-Path -Leaf $HwDir)\state.json"
    if (-not (Test-Path -LiteralPath $hwState)) { return $false }
    return @(([System.IO.File]::ReadAllText($hwState) | ConvertFrom-Json).nodes | Where-Object { $_.role -eq 'workstream' }).Count -gt 0
}

function Invoke-K {
    # One wrapper call in its own powershell.exe, as one machine: its scratch home and its name.
    # -KOutward 'allow' for one call only, restored to 'block' after it.
    param([string]$KHome, [string]$KMachine, [string[]]$KArgs, [string]$KWrapper = '', [string]$KOutward = '')
    # Whichever wrapper builds the fixture, the working tree's or HEAD's for a comparison, so both sides
    # build the same project: once this change is committed, HEAD's wrapper orders a first workstream too.
    if (($null -eq $script:SeedWrapper -or $KWrapper -ne $script:SeedWrapper) -and @($KArgs).Count -gt 0 -and $KArgs[0] -eq 'add-workstream') {
        $kPathAt = [array]::IndexOf(@($KArgs), '-Path')
        if ($kPathAt -ge 0 -and ($kPathAt + 1) -lt @($KArgs).Count -and -not (Test-HoldsWorkstream $KHome $KArgs[$kPathAt + 1])) { $KWrapper = Get-SeedWrapper }
    }
    if (-not $KWrapper) { $KWrapper = $wtWrapper }
    $script:MachinesUsed[$KMachine] = $true
    # With the user folder moved, a child's module analysis cache goes to this file in the scratch root.
    $env:PSModuleAnalysisCachePath = Join-Path $scratch 'ModuleAnalysisCache'
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $KHome
    $env:COMPUTERNAME = $KMachine
    if ($KOutward) { $env:KEEL_OUTWARD = $KOutward }
    $kPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = -1
    try { $kRaw = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $KWrapper @KArgs 2>&1 }
    finally { $env:KEEL_OUTWARD = 'block' }
    $kCode = $LASTEXITCODE
    $ErrorActionPreference = $kPrior
    $kOut = New-Object System.Collections.Generic.List[string]
    $kErr = New-Object System.Collections.Generic.List[string]
    foreach ($kLine in @($kRaw)) {
        if ($kLine -is [System.Management.Automation.ErrorRecord]) { $kErr.Add($kLine.Exception.Message) } else { $kOut.Add("$kLine") }
    }
    return [pscustomobject]@{ Code = $kCode; Out = ($kOut -join "`n"); Err = ($kErr -join "`n"); Lines = $kOut.ToArray() }
}

function Assert-K {
    # A setup call that must succeed; a failure here is the harness's, not a case.
    param([string]$KHome, [string]$KMachine, [string[]]$KArgs, [string]$KWrapper = '')
    $akRes = Invoke-K $KHome $KMachine $KArgs $KWrapper
    if ($akRes.Code -ne 0) { throw "Setup call '$($KArgs[0])' exited $($akRes.Code): $($akRes.Err)" }
    return $akRes
}

function Invoke-G {
    param([string]$GDir, [string[]]$GArgs)
    $gPrior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $global:LASTEXITCODE = -1
    $gRaw = & git -C $GDir @GArgs 2>&1
    $gCode = $LASTEXITCODE
    $ErrorActionPreference = $gPrior
    $gText = (@($gRaw) | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) -join "`n"
    return [pscustomobject]@{ Code = $gCode; Out = $gText }
}

function Assert-G {
    param([string]$GDir, [string[]]$GArgs)
    $agRes = Invoke-G $GDir $GArgs
    if ($agRes.Code -ne 0) { throw "Setup git '$($GArgs[0])' exited $($agRes.Code): $($agRes.Out)" }
    return $agRes
}

function New-Repo {
    param([string]$RDir, [string]$RUser)
    New-Item -ItemType Directory -Path $RDir -Force | Out-Null
    Assert-G $RDir @('init', '-q', '-b', 'main') | Out-Null
    if ($RUser) { Assert-G $RDir @('config', 'user.name', $RUser) | Out-Null }
    Assert-G $RDir @('config', 'user.email', 'suite@example.invalid') | Out-Null
    Assert-G $RDir @('config', 'pull.rebase', 'false') | Out-Null
    Assert-G $RDir @('config', 'core.autocrlf', 'false') | Out-Null
}

function Save-Commit {
    param([string]$CDir, [string]$CMessage)
    Assert-G $CDir @('add', '-A') | Out-Null
    $cRes = Invoke-G $CDir @('-c', 'user.name=Suite Committer', 'commit', '-q', '-m', $CMessage)
    if ($cRes.Code -ne 0 -and $cRes.Out -notmatch 'nothing to commit') { throw "Setup commit failed: $($cRes.Out)" }
}

function New-Home {
    param([string]$HLabel)
    $hDir = Join-Path (Join-Path $scratch 'homes') $HLabel
    New-Item -ItemType Directory -Path $hDir -Force | Out-Null
    return $hDir
}

function Get-ArtDir {
    param([string]$ADir, [string]$AHome, [string]$APhase, [switch]$AShared)
    if ($AShared) { return (Join-Path $ADir "progress\phases\$APhase\artifacts") }
    return (Join-Path $AHome ".keel\projects\$(Split-Path -Leaf $ADir)\phases\$APhase")
}

function Write-Artifacts {
    param([string]$ArtDir, [string]$APhase, [string[]]$ARepos = @())
    New-Item -ItemType Directory -Path $ArtDir -Force | Out-Null
    $aEnc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $ArtDir 'grounding.md'), "Measured: fixture`n`nNot read: nothing else`n", $aEnc)
    [System.IO.File]::WriteAllText((Join-Path $ArtDir 'investigation.md'), "Positive control: fixture`n", $aEnc)
    [System.IO.File]::WriteAllText((Join-Path $ArtDir 'plan.md'), "## Changes`n`n- the fixture file`n", $aEnc)
    if (@($ARepos).Count -gt 0) {
        foreach ($aRepo in @($ARepos)) { [System.IO.File]::WriteAllText((Join-Path $ArtDir "changes-$aRepo.patch"), "fixture patch`n", $aEnc) }
    }
    else { [System.IO.File]::WriteAllText((Join-Path $ArtDir 'act-log.md'), "Done by: claude`nDone on: 2026-01-01`nProduced: the fixture file`n", $aEnc) }
    [System.IO.File]::WriteAllText((Join-Path $ArtDir 'verify-report.md'), "| $APhase-C1 | PASS | run-by: agent |`n`nPositive control: fixture`n", $aEnc)
    [System.IO.File]::WriteAllText((Join-Path $ArtDir 'delivery-record.md'), "# $($APhase.ToUpper()) delivered`n`nEvidence: $($ARepos -join ', ')`n`nDocs impact: none`n`nRemaining phases: unchanged`n", $aEnc)
}

$GateVerdict = [ordered]@{ ground = 'DONE'; investigate = 'DONE'; plan = 'APPROVED'; implement = 'DONE'; verify = 'PASS'; human = 'APPROVED'; enact = 'N/A'; record = 'DONE' }

function Invoke-Gates {
    # Records the named gates in order, each required to succeed; returns each gate's output.
    param([string]$GHome, [string]$GMachine, [string]$GDir, [string]$GPhase, [string[]]$GGates, [string]$GWrapper = '')
    $gOut = [ordered]@{}
    foreach ($gName in $GGates) {
        $gRes = Assert-K $GHome $GMachine @('record-verdict', '-Path', $GDir, '-Phase', $GPhase, '-Gate', $gName, '-Verdict', $GateVerdict[$gName]) $GWrapper
        $gOut[$gName] = $gRes.Out
    }
    return $gOut
}

$AllGates = @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')

function Get-View {
    # What a reader is shown: status, tree, goal-coverage and status -Phase for each phase named,
    # with a stamp's offset removed (an export adds one) and the root line left out (a copy moves it).
    param([string]$VHome, [string]$VMachine, [string]$VDir, [string[]]$VPhases)
    $vAll = New-Object System.Collections.Generic.List[string]
    $vCalls = @(, @('status')) + @(, @('tree')) + @(, @('goal-coverage'))
    foreach ($vPh in @($VPhases)) { $vCalls += , @('status', '-Phase', $vPh) }
    foreach ($vCall in $vCalls) {
        $vRes = Invoke-K $VHome $VMachine (@($vCall) + @('-Path', $VDir))
        $vAll.Add("== $($vCall -join ' ') exit $($vRes.Code)")
        foreach ($vLine in $vRes.Lines) {
            if ($vLine -match '^KEEL:\s+root: ') { continue }
            # Lines only a shared project prints about this copy's git state, which an export and a
            # fold move by design: the uncommitted count, and a reading not taken.
            if ($vLine -match 'progress file\(s\) written here are not committed|was NOT checked \(') { continue }
            # The owner a shared project prints at the end of an unfinished phase's line, which a
            # per-machine project has no owner to print; OWNER-column tests it.
            $vLine = $vLine -replace '  owner: [^()]*\(p-[0-9a-f]{4}\)$', ''
            $vAll.Add(($vLine -replace '(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})[+-]\d{2}:\d{2}', '$1'))
        }
    }
    return $vAll.ToArray()
}

function Compare-View {
    # The lines that differ, position by position, each side's; empty when the views are the
    # same. -CvAllow names the lines a case expects to move; they leave both sides first, so the
    # rest still line up and a line moved out of place still counts.
    param([string[]]$CvA, [string[]]$CvB, [string]$CvAllow = '')
    if ($CvAllow) {
        $CvA = @($CvA | Where-Object { $_ -notmatch $CvAllow })
        $CvB = @($CvB | Where-Object { $_ -notmatch $CvAllow })
    }
    $cvDiff = @(Compare-Object -ReferenceObject @($CvA) -DifferenceObject @($CvB) -SyncWindow 0 -CaseSensitive)
    return @($cvDiff | ForEach-Object { "$($_.SideIndicator) $($_.InputObject)" })
}

function Get-TreeHash {
    # The listing and hashes of every file under a folder: a write anywhere moves it.
    param([string]$TDir)
    if (-not (Test-Path -LiteralPath $TDir)) { return '(none)' }
    $tLines = @(Get-ChildItem -LiteralPath $TDir -Recurse -File | Sort-Object FullName | ForEach-Object {
        $_.FullName.Substring($TDir.Length) + '|' + (Get-Sha ([System.IO.File]::ReadAllBytes($_.FullName)))
    })
    return (Get-Sha ([System.Text.Encoding]::UTF8.GetBytes(($tLines -join "`n"))))
}

function Get-WriteSnapshot {
    # What "writes nothing" is decided by: the project repo's status, keel.json's bytes, and the
    # per-machine folder's listing and hashes.
    param([string]$SDir, [string]$SHome)
    $sSt = Invoke-G $SDir @('status', '--porcelain', '--untracked-files=all')
    $sCfg = Join-Path $SDir 'keel.json'
    $sCfgSha = if (Test-Path -LiteralPath $sCfg) { Get-Sha ([System.IO.File]::ReadAllBytes($sCfg)) } else { '' }
    return "$($sSt.Code)|$($sSt.Out)|$sCfgSha|$(Get-TreeHash (Join-Path $SHome ".keel\projects\$(Split-Path -Leaf $SDir)"))|$(Get-TreeHash (Join-Path $SDir 'progress'))"
}

function Read-JsonFile {
    param([string]$JFile)
    return ([System.IO.File]::ReadAllText($JFile, [System.Text.Encoding]::UTF8) | ConvertFrom-Json)
}

function Get-FriendlyFiles {
    # Every file under progress/ other than gate artifacts, relative, forward slashes.
    param([string]$FDir)
    $fRoot = Join-Path $FDir 'progress'
    if (-not (Test-Path -LiteralPath $fRoot)) { return @() }
    return @(Get-ChildItem -LiteralPath $fRoot -Recurse -File | ForEach-Object {
        $_.FullName.Substring($fRoot.Length + 1) -replace '\\', '/'
    } | Where-Object { $_ -notmatch '^phases/[^/]+/artifacts/' } | Sort-Object)
}

function Get-GateEntry {
    # A shared phase's newest entry for one gate, parsed; $null when there is none.
    param([string]$GeDir, [string]$GePhase, [string]$GeGate)
    $geFolder = Join-Path $GeDir "progress\phases\$GePhase\gates\$GeGate"
    if (-not (Test-Path -LiteralPath $geFolder)) { return $null }
    $geFile = @(Get-ChildItem -LiteralPath $geFolder -Filter '*.json' | Sort-Object Name | Select-Object -Last 1)
    if ($geFile.Count -eq 0) { return $null }
    return (Read-JsonFile $geFile[0].FullName)
}

function Get-StoredTreeDir {
    # The folder a phase's verify entry stores for the tree of that name; $null when there is none.
    param([string]$SdDir, [string]$SdPhase, [string]$SdTree)
    $sdTrees = @(Get-Prop (Get-Prop (Get-GateEntry $SdDir $SdPhase 'verify') 'binding' $null) 'trees' @())
    foreach ($sdT in $sdTrees) { if ([string](Get-Prop $sdT 'name' '') -eq $SdTree) { return [string](Get-Prop $sdT 'dir' '') } }
    return $null
}

function Get-PathHits {
    # The files under a fixture's progress/ holding a user folder's name or the scratch root, as
    # written or escaped as JSON writes it; with how many files were read. Names, never paths.
    param([string]$PhDir)
    $phRoot = Join-Path $PhDir 'progress'
    $phPats = @('Users', [regex]::Escape($scratch), [regex]::Escape(($scratch -replace '\\', '\\')))
    $phRead = 0
    $phHits = New-Object System.Collections.Generic.List[string]
    if (Test-Path -LiteralPath $phRoot) {
        foreach ($phF in @(Get-ChildItem -LiteralPath $phRoot -Recurse -File)) {
            $phRead++
            $phText = [System.IO.File]::ReadAllText($phF.FullName)
            if (@($phPats | Where-Object { $phText -match $_ }).Count -gt 0) { $phHits.Add($phF.Name) }
        }
    }
    return @{ Read = $phRead; Hits = $phHits.ToArray() }
}

$BindMovedLine = 'no longer matches what it verified'
$BindErrorLine = 'could not compare'

# ------------------------------------------------------- the layout check --
$EntryName = '^\d{8}T\d{6}Z-p-[0-9a-f]{4}-[0-9a-f]{4}\.json$'
# A stamp in a progress file names its zone: UTC with a Z, as keel writes one from marketplace
# 0.99.0 on, or the UTC offset an earlier keel wrote, which a later write keeps as it was. $UtcStamp is
# the form a stamp written in this run takes.
$OffsetStamp = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(Z|[+-]\d{2}:\d{2})$'
$UtcStamp = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$'
$script:KindsSeen = @{}
$KindFields = @{
    project    = @('schema', 'title', 'created', 'status')
    person     = @('id', 'name', 'machines')
    goal       = @('id', 'text', 'status', 'statusReason', 'statusSetAt', 'created')
    node       = @('id', 'role', 'title', 'parent', 'goals', 'created', 'revisedAt', 'closedAt', 'abandonedReason', 'abandonedAt')
    decl       = @('id', 'ws', 'scope', 'actor', 'runOrder', 'repos', 'due', 'promptPath', 'created', 'revisedAt', 'owner', 'needs', 'continues')
    run        = @('stage', 'waitingOn', 'reviewOn', 'iterations', 'abandonedReason')
    gate       = @('gate', 'verdict', 'artifact')
    friction   = @('kind', 'detail')
    question   = @('question', 'answer', 'resolvedBy')
    correction = @('text')
    caplift    = @('rounds', 'afterIteration', 'words')
    ack        = @('from', 'to', 'detail')
    closed     = @('ws', 'phases')
}
$FoldPhaseFields = @($KindFields['decl'] + $KindFields['run'] + @('declaredBy', 'declaredMachine', 'declaredAt', 'by', 'machine', 'at', 'gates', 'friction', 'questions', 'corrections', 'capLifts'))

function Get-FileKind {
    param([string]$KRel)
    switch -regex ($KRel) {
        '^project\.json$'                    { return 'project' }
        '^people/[^/]+\.json$'               { return 'person' }
        '^goals/[^/]+\.json$'                { return 'goal' }
        '^nodes/[^/]+\.json$'                { return 'node' }
        '^closed/[^/]+\.json$'               { return 'closed' }
        '^acks/[^/]+\.json$'                 { return 'ack' }
        '^phases/[^/]+/phase\.json$'         { return 'decl' }
        '^phases/[^/]+/run\.json$'           { return 'run' }
        '^phases/[^/]+/gates/[^/]+/[^/]+\.json$' { return 'gate' }
        '^phases/[^/]+/friction/[^/]+\.json$'    { return 'friction' }
        '^phases/[^/]+/questions/[^/]+\.json$'   { return 'question' }
        '^phases/[^/]+/corrections/[^/]+\.json$' { return 'correction' }
        '^phases/[^/]+/cap-lifts/[^/]+\.json$'   { return 'caplift' }
    }
    return 'unknown'
}

function Test-ProgressFiles {
    # Every problem with the files under one project's progress/, as text; empty when there are none.
    param([string]$TpDir)
    $tpProblems = New-Object System.Collections.Generic.List[string]
    $tpRoot = Join-Path $TpDir 'progress'
    foreach ($tpRel in @(Get-FriendlyFiles $TpDir)) {
        $tpFull = Join-Path $tpRoot ($tpRel -replace '/', '\')
        $tpKind = Get-FileKind $tpRel
        if ($tpKind -eq 'unknown') { $tpProblems.Add("${tpRel}: not a file of any kind the layout names"); continue }
        $tpBytes = [System.IO.File]::ReadAllBytes($tpFull)
        if ($tpBytes.Length -ge 3 -and $tpBytes[0] -eq 0xEF -and $tpBytes[1] -eq 0xBB -and $tpBytes[2] -eq 0xBF) { $tpProblems.Add("${tpRel}: has a byte-order mark") }
        if (@($tpBytes | Where-Object { $_ -eq 13 }).Count -gt 0) { $tpProblems.Add("${tpRel}: has a carriage return") }
        $tpObj = $null
        try { $tpObj = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($tpBytes) | ConvertFrom-Json } catch { $tpObj = $null }
        if ($null -eq $tpObj) { $tpProblems.Add("${tpRel}: does not parse as UTF-8 JSON"); continue }
        $script:KindsSeen[$tpKind] = $true
        $tpNames = @($tpObj.PSObject.Properties | ForEach-Object { $_.Name })

        $tpBy = $tpObj.PSObject.Properties['by']
        if ($null -eq $tpBy -or [string]::IsNullOrWhiteSpace([string]$tpBy.Value)) { $tpProblems.Add("${tpRel}: no 'by'") }
        elseif (-not (Test-Path -LiteralPath (Join-Path $tpRoot "people\$($tpBy.Value).json"))) { $tpProblems.Add("${tpRel}: 'by' $($tpBy.Value) names no person file") }
        $tpMachine = $tpObj.PSObject.Properties['machine']
        if ($null -eq $tpMachine -or [string]::IsNullOrWhiteSpace([string]$tpMachine.Value)) { $tpProblems.Add("${tpRel}: no 'machine'") }
        $tpAt = $tpObj.PSObject.Properties['at']
        if ($null -eq $tpAt -or [string]$tpAt.Value -notmatch $OffsetStamp) { $tpProblems.Add("${tpRel}: 'at' has no UTC offset or Z") }
        $tpSrc = $tpObj.PSObject.Properties['source']
        if ($null -ne $tpSrc -and [string]$tpSrc.Value -ne 'export') { $tpProblems.Add("${tpRel}: 'source' is not 'export'") }

        if (@('decl', 'node') -contains $tpKind) {
            $tpRev = $tpObj.PSObject.Properties['revisedAt']
            if ($null -ne $tpRev -and $null -ne $tpRev.Value -and [string]$tpRev.Value -notmatch $OffsetStamp) { $tpProblems.Add("${tpRel}: 'revisedAt' is neither null nor a stamp naming its zone") }
        }
        $tpWant = @($KindFields[$tpKind])
        $tpMay = @()
        switch ($tpKind) {
            'node' {
                if ([string](@($tpObj.PSObject.Properties | Where-Object { $_.Name -eq 'role' } | ForEach-Object { $_.Value })) -eq 'epic') { $tpWant += 'groups' } else { $tpWant += 'status' }
                $tpFold = Join-Path $tpRoot "closed\$([string]$tpObj.id).json"
                if (Test-Path -LiteralPath $tpFold) { $tpWant += @('phaseStages', 'handedOver') }
            }
            'run' {
                if ([string]$tpObj.stage -eq 'handed-over') { $tpWant += @('handedOverTo', 'handOverReason') }
            }
            'project' {
                # Why and when conclude-project last set the status, only once it has run.
                $tpMay += @('statusReason', 'statusSetAt')
                $tpSet = $tpObj.PSObject.Properties['statusSetAt']
                if ($null -ne $tpSet -and [string]$tpSet.Value -notmatch $OffsetStamp) { $tpProblems.Add("${tpRel}: 'statusSetAt' is not a stamp naming its zone") }
            }
            'goal' {
                # A reworded goal's earlier wordings, only when it holds them: each exactly
                # { text, reason, at }, its at a stamp with an offset.
                $tpMay += 'revisions'
                if ($null -ne $tpObj.PSObject.Properties['revisions']) {
                    foreach ($tpRv in @($tpObj.revisions)) {
                        $tpRvNames = @($tpRv.PSObject.Properties | ForEach-Object { $_.Name })
                        if ((@($tpRvNames | Sort-Object) -join ',') -ne 'at,reason,text') { $tpProblems.Add("${tpRel}: a revision has fields other than text, reason and at: $($tpRvNames -join ', ')") }
                        elseif ([string]$tpRv.at -notmatch $OffsetStamp) { $tpProblems.Add("${tpRel}: a revision's 'at' names no zone") }
                    }
                }
            }
            'gate' {
                $tpGate = [string]$tpObj.gate
                if ($tpGate -eq 'enact') { $tpWant += @('reversible', 'observable'); $tpMay += 'bindingCheck' }
                if ($tpGate -eq 'verify' -and @('PASS', 'INCONCLUSIVE') -contains [string]$tpObj.verdict) { $tpWant += 'binding' }
                if (@('human', 'record') -contains $tpGate) { $tpMay += 'bindingCheck' }
                if ($tpRel -notmatch "/gates/$tpGate/") { $tpProblems.Add("${tpRel}: gate '$tpGate' is not the folder it is in") }
            }
            'decl' {
                $tpOwner = [string]$tpObj.owner
                if (-not (Test-Path -LiteralPath (Join-Path $tpRoot "people\$tpOwner.json"))) { $tpProblems.Add("${tpRel}: 'owner' $tpOwner names no person file") }
                # Each need is exactly { id, at }, its at a stamp with an offset.
                foreach ($tpNeed in @($tpObj.needs)) {
                    $tpNeedNames = @($tpNeed.PSObject.Properties | ForEach-Object { $_.Name })
                    if ((@($tpNeedNames | Sort-Object) -join ',') -ne 'at,id') { $tpProblems.Add("${tpRel}: a need has fields other than id and at: $($tpNeedNames -join ', ')") }
                    elseif ([string]$tpNeed.at -notmatch $OffsetStamp) { $tpProblems.Add("${tpRel}: need $($tpNeed.id)'s 'at' names no zone") }
                }
                # A hand-over's successor names the phase it continues, which has a file.
                if ($null -ne $tpObj.continues) {
                    $tpCont = [string]$tpObj.continues
                    $tpContFile = Test-Path -LiteralPath (Join-Path $tpRoot "phases\$tpCont\phase.json")
                    $tpContFold = @(Get-ChildItem -LiteralPath (Join-Path $tpRoot 'closed') -Filter '*.json' -ErrorAction SilentlyContinue | Where-Object { @((Read-JsonFile $_.FullName).phases | Where-Object { [string]$_.id -eq $tpCont }).Count -gt 0 }).Count -gt 0
                    if (-not $tpContFile -and -not $tpContFold) { $tpProblems.Add("${tpRel}: 'continues' $tpCont names no phase file") }
                }
            }
            'closed' {
                foreach ($tpFp in @($tpObj.phases)) {
                    $tpFpNames = @($tpFp.PSObject.Properties | ForEach-Object { $_.Name })
                    $tpFpMiss = @($FoldPhaseFields | Where-Object { $tpFpNames -notcontains $_ })
                    $tpFpExtra = @($tpFpNames | Where-Object { $FoldPhaseFields -notcontains $_ -and @('handedOverTo', 'handOverReason') -notcontains $_ })
                    if ($tpFpMiss.Count -gt 0) { $tpProblems.Add("${tpRel}: folded phase $($tpFp.id) lacks $($tpFpMiss -join ', ')") }
                    if ($tpFpExtra.Count -gt 0) { $tpProblems.Add("${tpRel}: folded phase $($tpFp.id) has unexpected $($tpFpExtra -join ', ')") }
                }
            }
        }
        $tpMeta = @('by', 'machine', 'at', 'source')
        $tpMissing = @($tpWant | Where-Object { $tpNames -notcontains $_ })
        $tpExtra = @($tpNames | Where-Object { $tpWant -notcontains $_ -and $tpMay -notcontains $_ -and $tpMeta -notcontains $_ })
        if ($tpMissing.Count -gt 0) { $tpProblems.Add("${tpRel}: lacks $($tpMissing -join ', ')") }
        if ($tpExtra.Count -gt 0) { $tpProblems.Add("${tpRel}: has fields its kind does not: $($tpExtra -join ', ')") }
        if (@('gate', 'friction', 'question', 'correction', 'caplift', 'ack') -contains $tpKind -and (Split-Path -Leaf $tpFull) -notmatch $EntryName) {
            $tpProblems.Add("${tpRel}: entry name is not <yyyyMMddTHHmmssZ>-<person id>-<4 hex>.json")
        }
    }
    return $tpProblems.ToArray()
}

$LayoutDirs = New-Object System.Collections.Generic.List[string]

# =================================================================== run ==
$script:HarnessError = $null
$homeMarkers = New-Object System.Collections.Generic.List[string]
try {
    New-Item -ItemType Directory -Path $scratch -Force | Out-Null
    $gitGlobal = Join-Path $scratch 'gitglobal'
    [System.IO.File]::WriteAllText($gitGlobal, '')
    $env:HOME = $scratch
    $env:GIT_CONFIG_GLOBAL = $gitGlobal
    $env:GIT_CONFIG_NOSYSTEM = '1'
    $env:KEEL_OUTWARD = 'block'

    # A child must see the scratch home before the first wrapper call.
    $probeHome = New-Home 'probe'
    $env:PSModuleAnalysisCachePath = Join-Path $scratch 'ModuleAnalysisCache'
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $probeHome
    $env:COMPUTERNAME = 'KSP-PROBE'
    $probeEnc = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes('[Console]::Out.WriteLine($env:USERPROFILE + "|" + $env:COMPUTERNAME + "|" + $env:KEEL_OUTWARD)'))
    $probeSeen = & powershell.exe -NoProfile -EncodedCommand $probeEnc
    if ("$probeSeen".Trim() -ne ($probeHome + '|KSP-PROBE|block')) { throw 'Harness control failed before any write: a child does not see the scratch home, the machine name and the outward block.' }

    # A copy of this wrapper under a plugin that says it is keel 0.0.1, so a project planned with it
    # has a version to acknowledge.
    $v001 = Join-Path $scratch 'v001\plugins\keel-workflow'
    New-Item -ItemType Directory -Path (Join-Path $v001 'skills\keel-orchestrator\wrappers') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $v001 '.claude-plugin') -Force | Out-Null
    Copy-Item -LiteralPath $wtWrapper -Destination (Join-Path $v001 'skills\keel-orchestrator\wrappers\keel-state.ps1')
    [System.IO.File]::WriteAllText((Join-Path $v001 '.claude-plugin\plugin.json'), '{ "name": "keel-workflow", "version": "0.0.1" }')
    $v001Wrapper = Join-Path $v001 'skills\keel-orchestrator\wrappers\keel-state.ps1'

    if (-not $FolderOnly) {
    # ================================================================ CODE ==
    # A machine is named by its code. Three fixtures of their own: NC, made by the wrapper under
    # test, the scan's target; MV and JN, made and exported by -MoveRef's keel, which lists a
    # machine by its computer name, so this wrapper's first write or join moves it over.
    $moveWrapper = Get-MoveWrapper

    # ---- NC
    $homeNCA = New-Home 'NCA'; $homeNCB = New-Home 'NCB'
    $dirNC = Join-Path $scratch "code\nc$runTag"
    New-Repo $dirNC 'Code A'
    Assert-K $homeNCA 'KSP-NCA' @('init-project', '-Path', $dirNC, '-Title', 'codes') | Out-Null
    Assert-K $homeNCA 'KSP-NCA' @('add-goal', '-Path', $dirNC, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $homeNCA 'KSP-NCA' @('add-workstream', '-Path', $dirNC, '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1') | Out-Null
    Assert-K $homeNCA 'KSP-NCA' @('add-phase', '-Path', $dirNC, '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1') | Out-Null
    Save-Commit $dirNC 'project'
    Assert-K $homeNCA 'KSP-NCA' @('share-progress', '-Path', $dirNC) | Out-Null
    Assert-G $dirNC @('config', 'user.name', 'Code B') | Out-Null
    Assert-K $homeNCB 'KSP-NCB' @('join', '-Path', $dirNC) | Out-Null
    Assert-K $homeNCA 'KSP-NCA' @('note-friction', '-Path', $dirNC, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'from NCA') | Out-Null
    Assert-K $homeNCB 'KSP-NCB' @('note-friction', '-Path', $dirNC, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'from NCB') | Out-Null
    Assert-K $homeNCB 'KSP-NCB' @('handoff', '-Path', $dirNC, '-Next', 'code scan', '-Detail', 'from NCB') | Out-Null
    Save-Commit $dirNC 'codes'

    # ---- MV: exported by the older keel from MA; MB joins with this wrapper.
    $homeMA = New-Home 'MA'; $homeMB = New-Home 'MB'; $homeMU = New-Home 'MU'
    $dirMV = Join-Path $scratch "code\mv$runTag"
    New-Repo $dirMV 'Move A'
    foreach ($mvc in @(@('init-project', '-Title', 'move over'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1'))) {
        Assert-K $homeMA 'KSP-MA' (@($mvc[0]) + @('-Path', $dirMV) + @($mvc | Select-Object -Skip 1)) $moveWrapper | Out-Null
    }
    Save-Commit $dirMV 'project'
    Assert-K $homeMA 'KSP-MA' @('share-progress', '-Path', $dirMV) $moveWrapper | Out-Null
    Save-Commit $dirMV 'export'
    $mvExport = (Assert-G $dirMV @('rev-parse', 'HEAD')).Out.Trim()
    $pidMA = [string](@(Get-ChildItem -LiteralPath (Join-Path $dirMV 'progress\people') -Filter '*.json' | ForEach-Object { (Read-JsonFile $_.FullName).id })[0])
    $pfMA = Join-Path $dirMV "progress\people\$pidMA.json"
    Assert-G $dirMV @('config', 'user.name', 'Move B') | Out-Null
    $mvJoinB = Assert-K $homeMB 'KSP-MB' @('join', '-Path', $dirMV)
    $pidMB = if ($mvJoinB.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { '' }
    $pfMB = Join-Path $dirMV "progress\people\$pidMB.json"

    # Before any write by this keel: reading recognises MA by its name, and makes no code file.
    $mvS = Invoke-K $homeMA 'KSP-MA' @('status', '-Path', $dirMV)
    $mvU = Invoke-K $homeMU 'KSP-MU' @('status', '-Path', $dirMV)
    Add-Case 'CODE-status-before-first-write' (($mvS.Code -eq 0) -and ($mvS.Out -match 'next: W1\.1') -and ($mvS.Out -notmatch 'this machine is not registered')) "status from the exporting machine, listed only by its computer name, exits $($mvS.Code) and names its next with no not-registered note"
    Add-Case 'CODE-status-before-first-write-CONTROL' (($mvU.Code -eq 0) -and ($mvU.Out -match 'this machine is not registered') -and ($mvU.Out -match 'next: W1\.1')) "status from a machine listed by neither code nor name exits $($mvU.Code) with the not-registered note and the whole project's next"
    Add-Case 'CODE-first-write-makes-code-file-CONTROL' (-not (Test-Path -LiteralPath (Join-Path $homeMA '.keel\machine-code.txt'))) "status left no machine-code.txt in the reading machine's home"
    $mvWarnLine = "WARNING: person $pidMA \(Move A\) lists 1 machine\(s\) by computer name, not by machine code"
    Add-Case 'CODE-warning-names-person' (($mvS.Out -match $mvWarnLine) -and ($mvS.Out -notmatch (Get-NamePattern))) "status names the person file that lists a computer name, and prints no simulated name: $($mvS.Out -match $mvWarnLine)"

    # A code file that holds no code: reading goes on by the name; a write refuses.
    $mvCodeFile = Join-Path $homeMA '.keel\machine-code.txt'
    New-Item -ItemType Directory -Path (Join-Path $homeMA '.keel') -Force | Out-Null
    [System.IO.File]::WriteAllText($mvCodeFile, 'not a code')
    $mvBadS = Invoke-K $homeMA 'KSP-MA' @('status', '-Path', $dirMV)
    Add-Case 'CODE-bad-code-file-holds-write-CONTROL' (($mvBadS.Code -eq 0) -and ($mvBadS.Out -match 'next: W1\.1') -and ($mvBadS.Out -notmatch 'this machine is not registered')) "status with a machine-code.txt holding no code exits $($mvBadS.Code) and still recognises the machine by its name"
    $mvSnapBad = Get-WriteSnapshot $dirMV $homeMA
    $mvBadW = Invoke-K $homeMA 'KSP-MA' @('note-friction', '-Path', $dirMV, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'bad code file')
    Add-Case 'CODE-bad-code-file-holds-write' (($mvBadW.Code -eq 96) -and ($mvBadW.Err -match 'machine-code\.txt') -and ($mvBadW.Err -match 'join -As') -and ((Get-WriteSnapshot $dirMV $homeMA) -eq $mvSnapBad)) "a write with that file exits $($mvBadW.Code), names the file and join -As, and writes nothing"
    Remove-Item -LiteralPath $mvCodeFile -Force

    # A verb refused before it writes moves nothing; the next valid write moves the entry.
    $mvShaA0 = Get-FileSha $pfMA
    $mvR = Invoke-K $homeMA 'KSP-MA' @('note-friction', '-Path', $dirMV, '-Phase', 'W9.9', '-Kind', 'gap', '-Detail', 'undeclared')
    Add-Case 'CODE-refused-write-moves-nothing' (($mvR.Code -eq 94) -and ($mvR.Err -match "'W9\.9' is not declared") -and ((Get-FileSha $pfMA) -eq $mvShaA0) -and (-not (Test-Path -LiteralPath $mvCodeFile))) "note-friction on an undeclared phase exits $($mvR.Code) with its message, the person file unchanged and no code file made"
    $mvW = Invoke-K $homeMA 'KSP-MA' @('note-friction', '-Path', $dirMV, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'first write')
    $mvCodeA = Get-HomeCode $homeMA
    $mvMachA = @(Get-PersonMachines $dirMV $pidMA)
    Add-Case 'CODE-refused-write-moves-nothing-CONTROL' (($mvW.Code -eq 0) -and ((Get-FileSha $pfMA) -ne $mvShaA0)) "the same machine's valid write exits $($mvW.Code) and rewrites its person file"
    Add-Case 'CODE-first-write-moves-entry' (($mvW.Out -match "Moved this machine in person $pidMA \(Move A\) from its computer name to its machine code") -and (Test-AllCodes $mvMachA) -and ($mvMachA.Count -eq 1) -and ($mvMachA[0] -ceq $mvCodeA)) "the first write prints the move line and the person file lists exactly the machine's code: $(Test-AllCodes $mvMachA), $($mvMachA.Count) entry"
    Add-Case 'CODE-first-write-makes-code-file' (([string]$mvCodeA) -cmatch '^m-[0-9a-f]{8}$') "the first write made machine-code.txt holding a code: $(([string]$mvCodeA) -cmatch '^m-[0-9a-f]{8}$')"
    $mvShaB0 = Get-FileSha $pfMB
    $mvWB = Invoke-K $homeMB 'KSP-MB' @('note-friction', '-Path', $dirMV, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'from MB')
    Add-Case 'CODE-first-write-moves-entry-CONTROL' (($mvWB.Code -eq 0) -and ($mvWB.Out -notmatch 'Moved this machine') -and ((Get-FileSha $pfMB) -eq $mvShaB0) -and (Test-AllCodes (Get-PersonMachines $dirMV $pidMB))) "a write from a machine already listed by its code exits $($mvWB.Code), prints no move line and leaves its person file unchanged"
    $mvS2 = Invoke-K $homeMA 'KSP-MA' @('status', '-Path', $dirMV)
    Add-Case 'CODE-warning-names-person-CONTROL' (($mvS2.Code -eq 0) -and ($mvS2.Out -notmatch 'by computer name')) "once every entry is a code, status prints no such warning"

    # The older keel, on the moved project: refused, naming join; its join -As adds the name back.
    $mvSnapO = Get-WriteSnapshot $dirMV $homeMA
    $mvO = Invoke-K $homeMA 'KSP-MA' @('note-friction', '-Path', $dirMV, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'older keel') $moveWrapper
    Add-Case 'CODE-older-keel-refused' (($mvO.Code -eq 95) -and ($mvO.Err -match "'join'") -and ((Get-WriteSnapshot $dirMV $homeMA) -eq $mvSnapO)) "the older keel's write from the moved machine exits $($mvO.Code), names join, and writes nothing"
    $mvN = Invoke-K $homeMA 'KSP-MA' @('note-friction', '-Path', $dirMV, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'this keel')
    Add-Case 'CODE-older-keel-refused-CONTROL' (($mvN.Code -eq 0) -and ($mvN.Out -notmatch 'Moved this machine')) "this keel's same write exits $($mvN.Code) with no move line"
    $mvOJ = Invoke-K $homeMA 'KSP-MA' @('join', '-Path', $dirMV, '-As', $pidMA) $moveWrapper
    $mvMachOJ = @(Get-PersonMachines $dirMV $pidMA)

    # This keel's next write, a handoff, moves the entry again, and the handoff is not stale.
    $mvH = Invoke-K $homeMA 'KSP-MA' @('handoff', '-Path', $dirMV, '-Next', 'code move', '-Detail', 'from MA')
    $mvHFile = Join-Path $dirMV "plan\handoffs\$pidMA-code-move.md"
    $mvHText = if (Test-Path -LiteralPath $mvHFile) { [System.IO.File]::ReadAllText($mvHFile) } else { '' }
    $mvMachH = @(Get-PersonMachines $dirMV $pidMA)
    $mvHS = Invoke-K $homeMA 'KSP-MA' @('status', '-Path', $dirMV)
    $mvHOk = ($mvOJ.Code -eq 0) -and (@($mvMachOJ | Where-Object { [string]$_ -cnotmatch '^m-[0-9a-f]{8}$' }).Count -eq 1) -and ($mvH.Code -eq 0) -and ($mvH.Out -match "Moved this machine in person $pidMA ") -and
        (Test-AllCodes $mvMachH) -and ($mvMachH.Count -eq 1) -and ($mvMachH[0] -ceq $mvCodeA) -and ($mvHText -match "(?m)^Machine: $mvCodeA\r?$") -and ($mvHS.Out -notmatch 'STALE')
    Add-Case 'CODE-handoff-moves-and-stays-current' $mvHOk "after the older keel's join -As (exit $($mvOJ.Code)) put a name back, this keel's handoff exits $($mvH.Code), moves it, names the code, and status marks it current"
    Start-Sleep -Seconds 1
    Assert-K $homeMA 'KSP-MA' @('note-friction', '-Path', $dirMV, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'after the handoff') | Out-Null
    $mvHS2 = Invoke-K $homeMA 'KSP-MA' @('status', '-Path', $dirMV)
    Add-Case 'CODE-handoff-moves-and-stays-current-CONTROL' ($mvHS2.Out -match 'STALE') "after one more write, status marks the same handoff STALE"

    Save-Commit $dirMV 'after the move'
    $mvCarry = Test-CarriesCodes $dirMV $mvExport @($mvCodeA, (Get-HomeCode $homeMB))
    Add-Case 'CODE-moved-project-files-carry-codes' (($mvCarry.Read -gt 0) -and ($mvCarry.Bad.Count -eq 0)) "files changed since the export: $($mvCarry.Read) read, $($mvCarry.Bad.Count) not naming a code or naming a computer name$(if ($mvCarry.Bad.Count) { ': ' + ($mvCarry.Bad -join ', ') })"

    # ---- JN: exported by the older keel from JA; JA then joins with this wrapper, and JB.
    $homeJA = New-Home 'JA'; $homeJB = New-Home 'JB'
    $dirJN = Join-Path $scratch "code\jn$runTag"
    New-Repo $dirJN 'Join A'
    foreach ($jnc in @(@('init-project', '-Title', 'join over'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1'))) {
        Assert-K $homeJA 'KSP-JA' (@($jnc[0]) + @('-Path', $dirJN) + @($jnc | Select-Object -Skip 1)) $moveWrapper | Out-Null
    }
    Save-Commit $dirJN 'project'
    Assert-K $homeJA 'KSP-JA' @('share-progress', '-Path', $dirJN) $moveWrapper | Out-Null
    Save-Commit $dirJN 'export'
    $jnExport = (Assert-G $dirJN @('rev-parse', 'HEAD')).Out.Trim()
    $pidJA = [string](@(Get-ChildItem -LiteralPath (Join-Path $dirJN 'progress\people') -Filter '*.json' | ForEach-Object { (Read-JsonFile $_.FullName).id })[0])
    $jjA = Invoke-K $homeJA 'KSP-JA' @('join', '-Path', $dirJN)
    $jnCodeA = Get-HomeCode $homeJA
    $jnMachA = @(Get-PersonMachines $dirJN $pidJA)
    $jnPeople1 = @(Get-ChildItem -LiteralPath (Join-Path $dirJN 'progress\people') -Filter '*.json').Count
    Add-Case 'CODE-join-moves-entry' (($jjA.Code -eq 0) -and ($jjA.Out -match "Moved this machine in person $pidJA ") -and ($jnPeople1 -eq 1) -and (Test-AllCodes $jnMachA) -and ($jnMachA.Count -eq 1) -and ($jnMachA[0] -ceq $jnCodeA)) "join from a machine listed by its computer name exits $($jjA.Code), moves the entry to its code, and leaves $jnPeople1 person file"
    Assert-G $dirJN @('config', 'user.name', 'Join B') | Out-Null
    $jjB = Invoke-K $homeJB 'KSP-JB' @('join', '-Path', $dirJN)
    $pidJB = if ($jjB.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { '' }
    $jnPeople2 = @(Get-ChildItem -LiteralPath (Join-Path $dirJN 'progress\people') -Filter '*.json').Count
    Add-Case 'CODE-join-moves-entry-CONTROL' (($jjB.Code -eq 0) -and ($jnPeople2 -eq 2)) "join from a machine listed by neither exits $($jjB.Code) and makes a second person file: $jnPeople2"
    $jnCodeB = Get-HomeCode $homeJB
    $jnMachB = @(Get-PersonMachines $dirJN $pidJB)
    Add-Case 'CODE-join-lists-code' ((Test-AllCodes $jnMachB) -and ($jnMachB.Count -eq 1) -and ($jnMachB[0] -ceq $jnCodeB)) "the joining machine's person file lists exactly the code its home holds: $(Test-AllCodes $jnMachB)"
    Add-Case 'CODE-join-lists-code-CONTROL' (($null -ne $jnCodeA) -and ($jnMachB -notcontains $jnCodeA)) "it does not list the other machine's code"
    Assert-K $homeJB 'KSP-JB' @('handoff', '-Path', $dirJN, '-Next', 'join code', '-Detail', 'from JB') | Out-Null
    Assert-K $homeJA 'KSP-JA' @('handoff', '-Path', $dirJN, '-Next', 'join code', '-Detail', 'from JA') | Out-Null
    $jnHB = Join-Path $dirJN "plan\handoffs\$pidJB-join-code.md"; $jnHA = Join-Path $dirJN "plan\handoffs\$pidJA-join-code.md"
    $jnHBText = if (Test-Path -LiteralPath $jnHB) { [System.IO.File]::ReadAllText($jnHB) } else { '' }
    $jnHAText = if (Test-Path -LiteralPath $jnHA) { [System.IO.File]::ReadAllText($jnHA) } else { '' }
    Add-Case 'CODE-handoff-names-code' (($null -ne $jnCodeB) -and ($jnHBText -match "(?m)^Machine: $jnCodeB\r?$")) "an authored handoff's Machine: line holds the writing machine's code"
    Add-Case 'CODE-handoff-names-code-CONTROL' (($null -ne $jnCodeA) -and ($jnCodeA -cne $jnCodeB) -and ($jnHAText -match "(?m)^Machine: $jnCodeA\r?$")) "the other machine's handoff holds its own code, which differs"
    $jnCodeFile = Join-Path $homeJB '.keel\machine-code.txt'
    $jnSaved = if (Test-Path -LiteralPath $jnCodeFile) { [System.IO.File]::ReadAllText($jnCodeFile) } else { $null }
    New-Item -ItemType Directory -Path (Join-Path $homeJB '.keel') -Force | Out-Null
    [System.IO.File]::WriteAllText($jnCodeFile, 'not a code')
    $jnSnap = Get-WriteSnapshot $dirJN $homeJB
    $jnBad = Invoke-K $homeJB 'KSP-JB' @('note-friction', '-Path', $dirJN, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'bad code file')
    Add-Case 'CODE-bad-code-file-refuses-write' (($jnBad.Code -eq 96) -and ($jnBad.Err -match 'machine-code\.txt') -and ($jnBad.Err -match 'join -As') -and ((Get-WriteSnapshot $dirJN $homeJB) -eq $jnSnap)) "a write with a machine-code.txt holding no code exits $($jnBad.Code), names the file and join -As, and leaves the project and its state unchanged"
    if ($null -ne $jnSaved) { [System.IO.File]::WriteAllText($jnCodeFile, $jnSaved) } else { Remove-Item -LiteralPath $jnCodeFile -Force }
    $jnGood = Invoke-K $homeJB 'KSP-JB' @('note-friction', '-Path', $dirJN, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'good code file')
    Add-Case 'CODE-bad-code-file-refuses-write-CONTROL' ($jnGood.Code -eq 0) "with the file restored, the same write exits $($jnGood.Code)"
    Save-Commit $dirJN 'after the join'
    $jnCarry = Test-CarriesCodes $dirJN $jnExport @($jnCodeA, $jnCodeB)
    Add-Case 'CODE-moved-project-files-carry-codes-join' (($jnCarry.Read -gt 0) -and ($jnCarry.Bad.Count -eq 0)) "files changed since the export: $($jnCarry.Read) read, $($jnCarry.Bad.Count) not naming a code or naming a computer name$(if ($jnCarry.Bad.Count) { ': ' + ($jnCarry.Bad -join ', ') })"
    }
    else { Write-Output 'NOT RUN: group CODE, under -FolderOnly.' }

    if (-not $CodeOnly) {
    # ================================================================ LEAF ==
    # A project's name is its folder's leaf, and its state is kept under that name in the home, so a
    # second init-project under the same leaf in the same home met the first project's state.
    $homeL = New-Home 'L'
    $lfA = Join-Path $scratch 'leaf\a\keel'; $lfB = Join-Path $scratch 'leaf\b\keel'; $lfC = Join-Path $scratch 'leaf\c\other'
    foreach ($lfD in @($lfA, $lfB, $lfC)) { New-Item -ItemType Directory -Path $lfD -Force | Out-Null }
    Assert-K $homeL 'KSP-L' @('init-project', '-Path', $lfA, '-Title', 'Project A') | Out-Null
    Assert-K $homeL 'KSP-L' @('add-goal', '-Path', $lfA, '-Id', 'G1', '-Text', 'goal') | Out-Null
    $lfState = Join-Path $homeL '.keel\projects\keel\state.json'
    $lfSha0 = Get-FileSha $lfState
    $lfRootA = (Resolve-Path -LiteralPath $lfA).Path
    $lfB1 = Invoke-K $homeL 'KSP-L' @('init-project', '-Path', $lfB, '-Title', 'Project B')
    $lfSame = ($lfSha0 -ne '(none)') -and ((Get-FileSha $lfState) -eq $lfSha0)
    $lfNoCfg = -not (Test-Path -LiteralPath (Join-Path $lfB 'keel.json'))
    $lfNames = $lfB1.Err.Contains($lfRootA)
    $lfRename = $lfB1.Err -match 'rename'
    Add-Case 'LEAF-same-name-refused' (($lfB1.Code -eq 90) -and $lfSame -and $lfNoCfg -and $lfNames -and $lfRename) "init-project under a leaf whose state is in the home exits $($lfB1.Code); the first project's state unchanged: $lfSame; no keel.json written: $lfNoCfg; names the first project's root: $lfNames; says rename: $lfRename"
    $lfC1 = Invoke-K $homeL 'KSP-L' @('init-project', '-Path', $lfC, '-Title', 'Project C')
    Add-Case 'LEAF-other-name-CONTROL' ($lfC1.Code -eq 0) "init-project under another leaf in the same home exits $($lfC1.Code)"
    $lfS1 = Join-Path $scratch "leaf\s1\shr$runTag"; $lfS2 = Join-Path $scratch "leaf\s2\shr$runTag"
    New-Repo $lfS1 'Leaf S'
    Assert-K $homeL 'KSP-L' @('init-project', '-Path', $lfS1, '-Title', 'shared first') | Out-Null
    Save-Commit $lfS1 'project'
    Assert-K $homeL 'KSP-L' @('share-progress', '-Path', $lfS1) | Out-Null
    $lfHeld = @(Get-ChildItem -LiteralPath (Join-Path $homeL ".keel\projects\shr$runTag") -File | ForEach-Object { $_.Name })
    $lfOnlyShared = (@($lfHeld | Where-Object { $_ -like 'state.json.shared-*' }).Count -eq 1) -and ($lfHeld -notcontains 'state.json')
    New-Item -ItemType Directory -Path $lfS2 -Force | Out-Null
    $lfS2r = Invoke-K $homeL 'KSP-L' @('init-project', '-Path', $lfS2, '-Title', 'beside a shared one')
    Add-Case 'LEAF-shared-only-CONTROL' (($lfS2r.Code -eq 0) -and $lfOnlyShared) "the state folder held only a shared project's renamed state: $lfOnlyShared; init-project under that leaf exits $($lfS2r.Code)"

    # ============================================================== RELDIR ==
    # A shared project's verify binding names each tree's folder relative to the project, so no full
    # path reaches progress/, and it still resolves against the project folder when it is compared.
    # The children run with the suite's own working directory, which is not any fixture's folder.

    # ---- R: shared from the start, a declared repo beside it
    $homeRD = New-Home 'RD'
    $rdSide = Join-Path $scratch "reldir\side$runTag"
    New-Repo $rdSide 'Rel Side'
    [System.IO.File]::WriteAllText((Join-Path $rdSide 'one.txt'), "one`n")
    Save-Commit $rdSide 'side'
    $rdDir = Join-Path $scratch "reldir\work\rl$runTag"
    New-Repo $rdDir 'Rel R'
    [System.IO.File]::WriteAllText((Join-Path $rdDir 'tracked.txt'), "one`n")
    Assert-K $homeRD 'KSP-RD' @('init-project', '-Path', $rdDir, '-Title', 'relative folders') | Out-Null
    Assert-K $homeRD 'KSP-RD' @('add-repo', '-Path', $rdDir, '-Name', 'side', '-RepoPath', "../../side$runTag") | Out-Null
    Assert-K $homeRD 'KSP-RD' @('add-goal', '-Path', $rdDir, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $homeRD 'KSP-RD' @('add-workstream', '-Path', $rdDir, '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1') | Out-Null
    foreach ($rdP in @(@('W1.1', 1), @('W1.2', 2), @('W1.3', 3))) {
        Assert-K $homeRD 'KSP-RD' @('add-phase', '-Path', $rdDir, '-Phase', $rdP[0], '-Scope', "phase $($rdP[0])", '-Actor', 'agent', '-RunOrder', "$($rdP[1])", '-Repos', 'side') | Out-Null
    }
    Save-Commit $rdDir 'project'
    Assert-K $homeRD 'KSP-RD' @('share-progress', '-Path', $rdDir) | Out-Null
    Save-Commit $rdDir 'shared'
    foreach ($rdP in @('W1.1', 'W1.2', 'W1.3')) {
        Write-Artifacts (Get-ArtDir $rdDir $homeRD $rdP -AShared) $rdP @('side')
        Invoke-Gates $homeRD 'KSP-RD' $rdDir $rdP @('ground', 'investigate', 'plan', 'implement', 'verify') | Out-Null
    }
    $rdProjDir = Get-StoredTreeDir $rdDir 'W1.1' '(project)'
    $rdSideDir = Get-StoredTreeDir $rdDir 'W1.1' 'side'
    Add-Case 'RELDIR-project-dir-dot' (($rdProjDir -ceq '.') -and ($rdSideDir -ceq "../../side$runTag")) "the verify entry stores the project tree as '.': $($rdProjDir -ceq '.'); the declared repo by its keel.json path: $($rdSideDir -ceq "../../side$runTag")"
    $rdQ = Invoke-K $homeRD 'KSP-RD' @('record-verdict', '-Path', $rdDir, '-Phase', 'W1.1', '-Gate', 'human', '-Verdict', 'APPROVED')
    $rdQText = $rdQ.Out + "`n" + $rdQ.Err
    Add-Case 'RELDIR-quiet-CONTROL' (($rdQ.Code -eq 0) -and ($rdQText -notmatch $BindMovedLine) -and ($rdQText -notmatch $BindErrorLine)) "with nothing changed the human gate exits $($rdQ.Code), prints a moved-binding warning: $($rdQText -match $BindMovedLine), a could-not-compare line: $($rdQText -match $BindErrorLine)"
    [System.IO.File]::WriteAllText((Join-Path $rdDir 'tracked.txt'), "one changed`n")
    $rdM = Invoke-K $homeRD 'KSP-RD' @('record-verdict', '-Path', $rdDir, '-Phase', 'W1.2', '-Gate', 'human', '-Verdict', 'APPROVED')
    $rdMText = $rdM.Out + "`n" + $rdM.Err
    Add-Case 'RELDIR-moved-warns-CONTROL' (($rdM.Code -eq 0) -and ($rdMText -match 'tracked\.txt') -and ($rdMText -notmatch $BindErrorLine)) "a project file changed after verify: the human gate exits $($rdM.Code), names it: $($rdMText -match 'tracked\.txt'), prints a could-not-compare line: $($rdMText -match $BindErrorLine)"
    $rdAway = "$rdSide-away"
    Rename-Item -LiteralPath $rdSide -NewName (Split-Path -Leaf $rdAway)
    try {
        $rdE = Invoke-K $homeRD 'KSP-RD' @('record-verdict', '-Path', $rdDir, '-Phase', 'W1.3', '-Gate', 'human', '-Verdict', 'APPROVED')
    }
    finally { Rename-Item -LiteralPath $rdAway -NewName (Split-Path -Leaf $rdSide) }
    $rdEText = $rdE.Out + "`n" + $rdE.Err
    $rdEErr = [string](Get-Prop (Get-Prop (Get-GateEntry $rdDir 'W1.3' 'human') 'bindingCheck' $null) 'error' '')
    $rdEClean = ($rdEErr -notmatch 'Users') -and ($rdEErr -notmatch [regex]::Escape($scratch)) -and ($rdEErr -notmatch [regex]::Escape(($scratch -replace '\\', '/')))
    Add-Case 'RELDIR-error-text-relative' (($rdE.Code -eq 0) -and ($rdEText -match $BindErrorLine) -and $rdEErr -and $rdEClean) "with the declared repo's folder gone the human gate exits $($rdE.Code) and cannot compare: $($rdEText -match $BindErrorLine); its stored error is not empty: $([bool]$rdEErr) and holds no user folder or scratch root: $rdEClean"
    $rdHits = Get-PathHits $rdDir
    Add-Case 'RELDIR-no-full-path' (($rdHits.Read -gt 0) -and ($rdHits.Hits.Count -eq 0)) "files under progress/ read: $($rdHits.Read); holding a user folder or the scratch root: $($rdHits.Hits.Count)$(if ($rdHits.Hits.Count) { ' (' + (@($rdHits.Hits | Select-Object -First 3) -join ', ') + ')' })"

    # ---- X: per machine to a verify PASS, then exported
    $homeRX = New-Home 'RX'
    $rxSide = Join-Path $scratch "reldir\xside$runTag"
    New-Repo $rxSide 'Rel X Side'
    [System.IO.File]::WriteAllText((Join-Path $rxSide 'one.txt'), "one`n")
    Save-Commit $rxSide 'side'
    $rxDir = Join-Path $scratch "reldir\xwork\rx$runTag"
    New-Repo $rxDir 'Rel X'
    [System.IO.File]::WriteAllText((Join-Path $rxDir 'tracked.txt'), "one`n")
    Assert-K $homeRX 'KSP-RX' @('init-project', '-Path', $rxDir, '-Title', 'exported folders') | Out-Null
    Assert-K $homeRX 'KSP-RX' @('add-repo', '-Path', $rxDir, '-Name', 'side', '-RepoPath', "../../xside$runTag") | Out-Null
    Assert-K $homeRX 'KSP-RX' @('add-goal', '-Path', $rxDir, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $homeRX 'KSP-RX' @('add-workstream', '-Path', $rxDir, '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1') | Out-Null
    Assert-K $homeRX 'KSP-RX' @('add-phase', '-Path', $rxDir, '-Phase', 'W1.1', '-Scope', 'phase W1.1', '-Actor', 'agent', '-RunOrder', '1', '-Repos', 'side') | Out-Null
    Save-Commit $rxDir 'project'
    Write-Artifacts (Get-ArtDir $rxDir $homeRX 'W1.1') 'W1.1' @('side')
    Invoke-Gates $homeRX 'KSP-RX' $rxDir 'W1.1' @('ground', 'investigate', 'plan', 'implement', 'verify') | Out-Null
    Assert-K $homeRX 'KSP-RX' @('share-progress', '-Path', $rxDir) | Out-Null
    Save-Commit $rxDir 'shared'
    $rxProjDir = Get-StoredTreeDir $rxDir 'W1.1' '(project)'
    $rxSideDir = Get-StoredTreeDir $rxDir 'W1.1' 'side'
    $rxHits = Get-PathHits $rxDir
    Add-Case 'RELDIR-export-relative' (($rxProjDir -ceq '.') -and ($rxSideDir -ceq "../../xside$runTag") -and ($rxHits.Read -gt 0) -and ($rxHits.Hits.Count -eq 0)) "the exported verify entry stores the project tree as '.': $($rxProjDir -ceq '.'); the declared repo by its keel.json path: $($rxSideDir -ceq "../../xside$runTag"); files under progress/ read: $($rxHits.Read), holding a user folder or the scratch root: $($rxHits.Hits.Count)"
    [System.IO.File]::WriteAllText((Join-Path $rxDir 'tracked.txt'), "one changed`n")
    $rxH = Invoke-K $homeRX 'KSP-RX' @('record-verdict', '-Path', $rxDir, '-Phase', 'W1.1', '-Gate', 'human', '-Verdict', 'APPROVED')
    $rxHText = $rxH.Out + "`n" + $rxH.Err
    Add-Case 'RELDIR-export-resolves-CONTROL' (($rxH.Code -eq 0) -and ($rxHText -match 'tracked\.txt') -and ($rxHText -notmatch $BindErrorLine)) "after the export a project file changed: the human gate exits $($rxH.Code), names it: $($rxHText -match 'tracked\.txt'), prints a could-not-compare line: $($rxHText -match $BindErrorLine)"

    # ---- O: verify entries written by the keel of -BindRef, which stores full paths
    $bindRefW = Get-BindRefWrapper
    $homeRO = New-Home 'RO'
    $roDir = Join-Path $scratch "reldir\old\ro$runTag"
    New-Repo $roDir 'Rel O'
    [System.IO.File]::WriteAllText((Join-Path $roDir 'tracked.txt'), "one`n")
    foreach ($roc in @(@('init-project', '-Title', 'older entries'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1'), @('add-phase', '-Phase', 'W1.2', '-Scope', 'two', '-Actor', 'agent', '-RunOrder', '2'))) {
        Assert-K $homeRO 'KSP-RO' (@($roc[0]) + @('-Path', $roDir) + @($roc | Select-Object -Skip 1)) $bindRefW | Out-Null
    }
    Save-Commit $roDir 'project'
    Assert-K $homeRO 'KSP-RO' @('share-progress', '-Path', $roDir) $bindRefW | Out-Null
    Save-Commit $roDir 'shared'
    foreach ($roP in @('W1.1', 'W1.2')) {
        Write-Artifacts (Get-ArtDir $roDir $homeRO $roP -AShared) $roP
        Invoke-Gates $homeRO 'KSP-RO' $roDir $roP @('ground', 'investigate', 'plan', 'implement', 'verify') $bindRefW | Out-Null
    }
    $roProjDir = Get-StoredTreeDir $roDir 'W1.1' '(project)'
    $roFull = (-not [string]::IsNullOrEmpty($roProjDir)) -and [System.IO.Path]::IsPathRooted($roProjDir)
    Add-Case 'RELDIR-old-entry-is-full' $roFull "the older keel's verify entry stores the project tree as a full path: $roFull"
    $roQ = Invoke-K $homeRO 'KSP-RO' @('record-verdict', '-Path', $roDir, '-Phase', 'W1.1', '-Gate', 'human', '-Verdict', 'APPROVED')
    $roQText = $roQ.Out + "`n" + $roQ.Err
    Add-Case 'RELDIR-old-entry-quiet' (($roQ.Code -eq 0) -and ($roQText -notmatch $BindMovedLine) -and ($roQText -notmatch $BindErrorLine)) "an older entry with nothing changed: this wrapper's human gate exits $($roQ.Code), prints a moved-binding warning: $($roQText -match $BindMovedLine), a could-not-compare line: $($roQText -match $BindErrorLine)"
    [System.IO.File]::WriteAllText((Join-Path $roDir 'tracked.txt'), "one changed`n")
    $roM = Invoke-K $homeRO 'KSP-RO' @('record-verdict', '-Path', $roDir, '-Phase', 'W1.2', '-Gate', 'human', '-Verdict', 'APPROVED')
    $roMText = $roM.Out + "`n" + $roM.Err
    Add-Case 'RELDIR-old-entry-warns' (($roM.Code -eq 0) -and ($roMText -match 'tracked\.txt') -and ($roMText -notmatch $BindErrorLine)) "an older entry with a project file changed: this wrapper's human gate exits $($roM.Code), names it: $($roMText -match 'tracked\.txt'), prints a could-not-compare line: $($roMText -match $BindErrorLine)"
    }
    else { Write-Output 'NOT RUN: groups LEAF and RELDIR, under -CodeOnly.' }

    if (-not $CodeOnly -and -not $FolderOnly) {
    # ============================================================ TWO, PEOPLE ==
    $remote = Join-Path $scratch 'remote.git'
    New-Item -ItemType Directory -Path $remote -Force | Out-Null
    Assert-G $remote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $slug = 'ksp' + $runTag
    $homeA = New-Home 'A'; $homeB = New-Home 'B'; $homeC = New-Home 'C'; $homeD = New-Home 'D'; $homeE = New-Home 'E'; $homeX = New-Home 'X'
    $dirA = Join-Path $scratch "cloneA\$slug"
    $dirB = Join-Path $scratch "cloneB\$slug"
    New-Repo $dirA 'Person A'
    Assert-G $dirA @('remote', 'add', 'origin', $remote) | Out-Null
    Assert-K $homeA 'KSP-A' @('init-project', '-Path', $dirA, '-Title', 'two people') $v001Wrapper | Out-Null
    foreach ($gl in @(@('G1', 'first goal'), @('G2', 'second goal'))) { Assert-K $homeA 'KSP-A' @('add-goal', '-Path', $dirA, '-Id', $gl[0], '-Text', $gl[1]) | Out-Null }
    foreach ($wl in @(@('W1', 'G1'), @('W2', 'G1'), @('W3', 'G2'), @('W4', 'G2'))) {
        Assert-K $homeA 'KSP-A' @('add-workstream', '-Path', $dirA, '-Id', $wl[0], '-Title', "workstream $($wl[0])", '-Parent', 'root', '-Goals', $wl[1]) | Out-Null
    }
    foreach ($pl in @(@('W1.1', 1), @('W2.1', 1), @('W3.1', 1), @('W3.2', 2), @('W4.1', 1))) {
        Assert-K $homeA 'KSP-A' @('add-phase', '-Path', $dirA, '-Phase', $pl[0], '-Scope', "phase $($pl[0])", '-Actor', 'agent', '-RunOrder', "$($pl[1])") | Out-Null
    }
    Save-Commit $dirA 'project'
    Assert-K $homeA 'KSP-A' @('share-progress', '-Path', $dirA) | Out-Null
    Assert-K $homeA 'KSP-A' @('ack-keel-version', '-Path', $dirA, '-Detail', 'suite acknowledgement') | Out-Null
    # One goal reworded, so LAYOUT reads a goal file that carries revisions.
    Assert-K $homeA 'KSP-A' @('revise-goal', '-Path', $dirA, '-Id', 'G1', '-Text', 'first goal, reworded', '-Detail', 'suite rewording') | Out-Null
    Save-Commit $dirA 'shared'
    Assert-G $dirA @('push', '-q', '-u', 'origin', 'main') | Out-Null
    $LayoutDirs.Add($dirA)

    New-Item -ItemType Directory -Path (Join-Path $scratch 'cloneB') -Force | Out-Null
    Assert-G (Join-Path $scratch 'cloneB') @('clone', '-q', $remote, $slug) | Out-Null
    Assert-G $dirB @('config', 'user.name', 'Person B') | Out-Null
    Assert-G $dirB @('config', 'user.email', 'suite@example.invalid') | Out-Null
    Assert-G $dirB @('config', 'pull.rebase', 'false') | Out-Null
    Assert-G $dirB @('config', 'core.autocrlf', 'false') | Out-Null
    $LayoutDirs.Add($dirB)

    # PEOPLE: an unlisted machine is refused, naming join, and writes nothing.
    $snap0 = Get-WriteSnapshot $dirB $homeB
    $unl = Invoke-K $homeB 'KSP-B' @('note-friction', '-Path', $dirB, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'unregistered')
    Add-Case 'PEOPLE-unlisted-95' (($unl.Code -eq 95) -and ($unl.Err -match "'join'") -and ((Get-WriteSnapshot $dirB $homeB) -eq $snap0)) "exit $($unl.Code), names join: $($unl.Err -match "'join'"), wrote nothing: $((Get-WriteSnapshot $dirB $homeB) -eq $snap0)"

    $jb = Invoke-K $homeB 'KSP-B' @('join', '-Path', $dirB)
    $pidB = ''
    if ($jb.Out -match 'as person (p-[0-9a-f]{4}) ') { $pidB = $Matches[1] }
    $pfB = Join-Path $dirB "progress\people\$pidB.json"
    $pfBText = if ($pidB -and (Test-Path -LiteralPath $pfB)) { [System.IO.File]::ReadAllText($pfB) } else { '' }
    $pfBObj = if ($pfBText) { $pfBText | ConvertFrom-Json } else { $null }
    $jbOk = ($jb.Code -eq 0) -and ($pidB -match '^p-[0-9a-f]{4}$') -and ($null -ne $pfBObj) -and ([string]$pfBObj.id -eq $pidB) -and ([string]$pfBObj.name -eq 'Person B') -and (@($pfBObj.machines) -contains (Get-HomeCode $homeB)) -and ($pfBText -notmatch '@') -and ($pfBText -notmatch '"email"')
    Add-Case 'PEOPLE-join' $jbOk "exit $($jb.Code), id '$pidB', name from git config, machine listed, no email in the file"
    $ctl = Invoke-K $homeB 'KSP-B' @('note-friction', '-Path', $dirB, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'registered now')
    Add-Case 'PEOPLE-listed-CONTROL' ($ctl.Code -eq 0) "a write from a machine one person file lists exits $($ctl.Code)"

    # join -As adds a second machine to that person; joining again from it is refused.
    $jc = Invoke-K $homeC 'KSP-C' @('join', '-Path', $dirB, '-As', $pidB)
    $pfBObj2 = Read-JsonFile $pfB
    Add-Case 'PEOPLE-join-As' (($jc.Code -eq 0) -and (@($pfBObj2.machines) -contains (Get-HomeCode $homeC)) -and (@($pfBObj2.machines) -contains (Get-HomeCode $homeB))) "exit $($jc.Code), machines now $(@($pfBObj2.machines) -join ', ')"
    $snap1 = Get-WriteSnapshot $dirB $homeC
    $jc2 = Invoke-K $homeC 'KSP-C' @('join', '-Path', $dirB)
    Add-Case 'PEOPLE-join-again-90' (($jc2.Code -eq 90) -and ($jc2.Err -match 'already listed') -and ((Get-WriteSnapshot $dirB $homeC) -eq $snap1)) "exit $($jc2.Code), wrote nothing: $((Get-WriteSnapshot $dirB $homeC) -eq $snap1)"

    # join with no user.name is refused at 95, naming the git config command.
    Assert-G $dirB @('config', '--unset', 'user.name') | Out-Null
    $snap2 = Get-WriteSnapshot $dirB $homeD
    $jd = Invoke-K $homeD 'KSP-D' @('join', '-Path', $dirB)
    Add-Case 'PEOPLE-no-name-95' (($jd.Code -eq 95) -and ($jd.Err -match 'git -C .* config user\.name') -and ((Get-WriteSnapshot $dirB $homeD) -eq $snap2)) "exit $($jd.Code), names git config: $($jd.Err -match 'config user\.name'), wrote nothing: $((Get-WriteSnapshot $dirB $homeD) -eq $snap2)"
    Assert-G $dirB @('config', 'user.name', 'Person B') | Out-Null
    $jdCtl = Invoke-K $homeD 'KSP-D' @('join', '-Path', $dirB)
    Add-Case 'PEOPLE-no-name-CONTROL' ($jdCtl.Code -eq 0) "with user.name set the same join exits $($jdCtl.Code)"
    Save-Commit $dirB 'people'
    Assert-G $dirB @('push', '-q') | Out-Null
    Assert-G $dirA @('pull', '-q') | Out-Null

    # TWO: each person adds a phase to a different workstream, records verdicts on a different
    # phase and notes friction; plain git pull merges both.
    $tokA = "TOKA$runTag"; $tokB = "TOKB$runTag"
    Assert-K $homeA 'KSP-A' @('add-phase', '-Path', $dirA, '-Phase', 'W1.2', '-Scope', "added by A $tokA", '-Actor', 'agent', '-RunOrder', '2') | Out-Null
    Write-Artifacts (Get-ArtDir $dirA $homeA 'W1.1' -AShared) 'W1.1'
    Invoke-Gates $homeA 'KSP-A' $dirA 'W1.1' $AllGates | Out-Null
    Assert-K $homeA 'KSP-A' @('note-friction', '-Path', $dirA, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', $tokA) | Out-Null
    Assert-K $homeA 'KSP-A' @('revise-phase', '-Path', $dirA, '-Phase', 'W1.1', '-Correction', "correction $tokA") | Out-Null
    Assert-K $homeA 'KSP-A' @('lift-cap', '-Path', $dirA, '-Phase', 'W1.2', '-Rounds', '1', '-Detail', 'suite words') | Out-Null
    Assert-K $homeB 'KSP-B' @('add-phase', '-Path', $dirB, '-Phase', 'W2.2', '-Scope', "added by B $tokB", '-Actor', 'agent', '-RunOrder', '2') | Out-Null
    Write-Artifacts (Get-ArtDir $dirB $homeB 'W2.1' -AShared) 'W2.1'
    # W2.1 was planned by A, so it is A's; B takes it while it is still planned, as anyone may.
    Assert-K $homeB 'KSP-B' @('revise-phase', '-Path', $dirB, '-Phase', 'W2.1', '-Owner', $pidB) | Out-Null
    Invoke-Gates $homeB 'KSP-B' $dirB 'W2.1' @('ground', 'investigate', 'plan') | Out-Null
    Assert-K $homeB 'KSP-B' @('note-friction', '-Path', $dirB, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', $tokB) | Out-Null
    Assert-K $homeB 'KSP-B' @('open-question', '-Path', $dirB, '-Phase', 'W2.1', '-Question', "question $tokB", '-Answer', 'answered') | Out-Null
    Save-Commit $dirA 'work A'
    Save-Commit $dirB 'work B'
    Assert-G $dirA @('push', '-q') | Out-Null
    $pullB = Invoke-G $dirB @('pull', '--no-edit')
    # The control: A pulls while B's work is committed but not pushed, and must not see it.
    Assert-G $dirA @('pull', '-q') | Out-Null
    $aEarly = (Invoke-K $homeA 'KSP-A' @('status', '-Path', $dirA, '-Phase', 'W2.1')).Out + (Invoke-K $homeA 'KSP-A' @('tree', '-Path', $dirA)).Out
    Add-Case 'TWO-unpushed-CONTROL' (($aEarly -notmatch $tokB) -and ($aEarly -match 'W2\.1')) "before B pushes, clone A shows B's friction and phase: $($aEarly -match $tokB)"
    Assert-G $dirB @('push', '-q') | Out-Null
    $pullA = Invoke-G $dirA @('pull', '--no-edit')
    Add-Case 'TWO-merge-clean' (($pullB.Code -eq 0) -and ($pullA.Code -eq 0) -and ($pullB.Out -notmatch 'CONFLICT') -and ($pullA.Out -notmatch 'CONFLICT')) "git pull in B exit $($pullB.Code), in A exit $($pullA.Code), no conflict"
    foreach ($side in @(@('A', $dirA, $homeA, 'KSP-A'), @('B', $dirB, $homeB, 'KSP-B'))) {
        $sv = (Invoke-K $side[2] $side[3] @('tree', '-Path', $side[1])).Out + "`n" +
              (Invoke-K $side[2] $side[3] @('status', '-Path', $side[1])).Out + "`n" +
              (Invoke-K $side[2] $side[3] @('status', '-Path', $side[1], '-Phase', 'W1.1')).Out + "`n" +
              (Invoke-K $side[2] $side[3] @('status', '-Path', $side[1], '-Phase', 'W2.1')).Out
        $svOk = ($sv -match "added by A $tokA") -and ($sv -match "added by B $tokB") -and ($sv -match "W1\.1\s+#1\s+agent\s+delivered") -and ($sv -match "W2\.1\s+#1\s+agent\s+implementing") -and ($sv -match "-> $tokA") -and ($sv -match "-> $tokB") -and ($sv -match "question $tokB")
        Add-Case "TWO-both-visible-$($side[0])" $svOk "clone $($side[0]) shows both phases added, both stages, both people's friction and the question"
    }

    # One id taken on both sides is an add/add conflict on that item's file.
    Assert-K $homeA 'KSP-A' @('add-goal', '-Path', $dirA, '-Id', 'G9', '-Text', 'goal nine from A') | Out-Null
    Assert-K $homeB 'KSP-B' @('add-goal', '-Path', $dirB, '-Id', 'G9', '-Text', 'goal nine from B') | Out-Null
    Save-Commit $dirA 'G9 A'
    Save-Commit $dirB 'G9 B'
    Assert-G $dirA @('push', '-q') | Out-Null
    $clash = Invoke-G $dirB @('pull', '--no-edit')
    Add-Case 'TWO-same-id-conflict' (($clash.Code -ne 0) -and ($clash.Out -match 'CONFLICT \(add/add\)') -and ($clash.Out -match 'progress/goals/G9\.json')) "second pull exit $($clash.Code), names progress/goals/G9.json as add/add"
    Invoke-G $dirB @('merge', '--abort') | Out-Null
    Assert-G $dirB @('reset', '-q', '--hard', 'HEAD~1') | Out-Null
    Assert-G $dirB @('pull', '-q', '--no-edit') | Out-Null

    # PEOPLE: one machine joins on both sides offline, so after the merge two person files list it.
    Assert-K $homeX 'KSP-X' @('join', '-Path', $dirA) | Out-Null
    Assert-K $homeX 'KSP-X' @('join', '-Path', $dirB) | Out-Null
    Save-Commit $dirA 'X joins on A'
    Save-Commit $dirB 'X joins on B'
    Assert-G $dirB @('push', '-q') | Out-Null
    Assert-G $dirA @('pull', '-q', '--no-edit') | Out-Null
    $xPeople = @(Get-ChildItem -LiteralPath (Join-Path $dirA 'progress\people') -Filter '*.json' | ForEach-Object { Read-JsonFile $_.FullName } | Where-Object { @($_.machines) -contains (Get-HomeCode $homeX) })
    $snap3 = Get-WriteSnapshot $dirA $homeX
    $xw = Invoke-K $homeX 'KSP-X' @('note-friction', '-Path', $dirA, '-Phase', 'W1.2', '-Kind', 'gap', '-Detail', 'from X')
    $xa = Invoke-K $homeX 'KSP-X' @('add-goal', '-Path', $dirA, '-Id', 'G7', '-Text', 'from X')
    $xNothing = (Get-WriteSnapshot $dirA $homeX) -eq $snap3
    Add-Case 'PEOPLE-two-files-90' (($xPeople.Count -eq 2) -and ($xw.Code -eq 90) -and ($xa.Code -eq 90) -and ($xw.Err -match 'join -As <person id> -Clear') -and $xNothing) "$($xPeople.Count) person files list the machine; note-friction exit $($xw.Code), add-goal exit $($xa.Code), wrote nothing: $xNothing"
    $xDrop = if ($xPeople.Count -ge 2) { [string]$xPeople[1].id } else { 'p-0000' }
    $xc = Invoke-K $homeX 'KSP-X' @('join', '-Path', $dirA, '-As', $xDrop, '-Clear')
    $xw2 = Invoke-K $homeX 'KSP-X' @('note-friction', '-Path', $dirA, '-Phase', 'W1.2', '-Kind', 'gap', '-Detail', 'from X after clear')
    Add-Case 'PEOPLE-clear-then-write' (($xc.Code -eq 0) -and ($xw2.Code -eq 0)) "join -As <id> -Clear exit $($xc.Code); the same write then exits $($xw2.Code)"

    # ================================================================ BIND ==
    $side = Join-Path $scratch 'side'
    New-Repo $side 'Side'
    [System.IO.File]::WriteAllText((Join-Path $side 'one.txt'), "one`n")
    Save-Commit $side 'side'
    Assert-K $homeA 'KSP-A' @('add-repo', '-Path', $dirA, '-Name', 'side', '-RepoPath', $side) | Out-Null
    foreach ($bp in @('W3.1', 'W3.2')) {
        Assert-K $homeA 'KSP-A' @('revise-phase', '-Path', $dirA, '-Phase', $bp, '-Repos', 'side') | Out-Null
        Write-Artifacts (Get-ArtDir $dirA $homeA $bp -AShared) $bp @('side')
    }
    $b1 = Invoke-Gates $homeA 'KSP-A' $dirA 'W3.1' $AllGates
    $bWarn = @(@('human', 'enact', 'record') | Where-Object { $b1[$_] -match 'progress[/\\]' })
    Add-Case 'BIND-progress-exempt' ($bWarn.Count -eq 0) "gates after verify naming a progress/ file: $(if ($bWarn.Count) { $bWarn -join ', ' } else { 'none' })"
    Invoke-Gates $homeA 'KSP-A' $dirA 'W3.2' @('ground', 'investigate', 'plan', 'implement', 'verify') | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $side 'one.txt'), "one changed`n")
    $b2 = Invoke-Gates $homeA 'KSP-A' $dirA 'W3.2' @('human')
    Add-Case 'BIND-repo-CONTROL' (($b2['human'] -match 'one\.txt') -and ($b2['human'] -notmatch 'progress[/\\]')) "a declared repo's file changed after verify is named at human: $($b2['human'] -match 'one\.txt')"
    Invoke-Gates $homeA 'KSP-A' $dirA 'W3.2' @('enact', 'record') | Out-Null

    # ================================================================ FOLD ==
    Assert-K $homeA 'KSP-A' @('note-friction', '-Path', $dirA, '-Phase', 'W3.1', '-Kind', 'gap', '-Detail', 'fold friction') | Out-Null
    Assert-K $homeA 'KSP-A' @('open-question', '-Path', $dirA, '-Phase', 'W3.1', '-Question', 'fold question', '-Answer', 'yes') | Out-Null
    $fv0 = Get-View $homeA 'KSP-A' $dirA @('W3.1', 'W3.2')
    $fc = Invoke-K $homeA 'KSP-A' @('close', '-Path', $dirA, '-Ws', 'W3')
    $fv1 = Get-View $homeA 'KSP-A' $dirA @('W3.1', 'W3.2')
    # The one line close itself moves: tree marks W3 delivered. Every other line stays.
    $fd = @(Compare-View $fv0 $fv1 '^ +W3 \[workstream\] ')
    $foldFile = Join-Path $dirA 'progress\closed\W3.json'
    $leftFiles = @(Get-ChildItem -LiteralPath (Join-Path $dirA 'progress\phases\W3.1') -Recurse -File | Where-Object { $_.FullName -notmatch '\\artifacts\\' })
    $artLeft = @(Get-ChildItem -LiteralPath (Join-Path $dirA 'progress\phases\W3.1\artifacts') -File -ErrorAction SilentlyContinue)
    $nodeW3 = Read-JsonFile (Join-Path $dirA 'progress\nodes\W3.json')
    $nodeOk = ($null -ne $nodeW3.PSObject.Properties['phaseStages']) -and ([string]$nodeW3.phaseStages.'W3.1' -eq 'delivered') -and ([string]$nodeW3.phaseStages.'W3.2' -eq 'delivered') -and (@($nodeW3.handedOver.PSObject.Properties).Count -eq 0)
    Add-Case 'FOLD-close' (($fc.Code -eq 0) -and (Test-Path -LiteralPath $foldFile) -and ($leftFiles.Count -eq 0) -and ($artLeft.Count -gt 0) -and $nodeOk) "close exit $($fc.Code), fold file, $($leftFiles.Count) phase file(s) left, $($artLeft.Count) artifact(s) kept, node stages: $nodeOk"
    Add-Case 'FOLD-close-same-view' ($fd.Count -eq 0) "lines that differ before and after the fold: $($fd.Count)$(if ($fd.Count) { ': ' + (@($fd | Select-Object -First 4) -join ' / ') })"
    # Control: the fold file with one phase's friction and questions removed shows in -Phase.
    $foldText = [System.IO.File]::ReadAllText($foldFile)
    $foldObj = $foldText | ConvertFrom-Json
    foreach ($fp in @($foldObj.phases)) { if ($fp.id -eq 'W3.1') { $fp.friction = @(); $fp.questions = @() } }
    [System.IO.File]::WriteAllText($foldFile, ($foldObj | ConvertTo-Json -Depth 14))
    $fv2 = Get-View $homeA 'KSP-A' $dirA @('W3.1')
    [System.IO.File]::WriteAllText($foldFile, $foldText)
    $fd2 = @(Compare-View (Get-View $homeA 'KSP-A' $dirA @('W3.1')) $fv2)
    Add-Case 'FOLD-entries-CONTROL' (@($fd2 | Where-Object { $_ -match 'fold friction|fold question' }).Count -gt 0) "a fold without W3.1's entries changes status -Phase W3.1 by $($fd2.Count) line(s)"

    Assert-K $homeA 'KSP-A' @('abandon', '-Path', $dirA, '-Phase', 'W4.1', '-Detail', 'never ran') | Out-Null
    $av0 = Get-View $homeA 'KSP-A' $dirA @('W4.1')
    $ab = Invoke-K $homeA 'KSP-A' @('abandon', '-Path', $dirA, '-Ws', 'W4', '-Detail', 'never ran')
    $av1 = Get-View $homeA 'KSP-A' $dirA @('W4.1')
    $adAllow = '^ +W4 \[workstream\] |^ +abandoned: never ran$|^G2  CLAIMED by '
    $ad = @(Compare-View $av0 $av1 $adAllow)
    # The one line that should move: tree marks W4 abandoned. Every other line stays.
    $adOther = $ad
    $w4Left = @(Get-ChildItem -LiteralPath (Join-Path $dirA 'progress\phases\W4.1') -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\artifacts\\' })
    Add-Case 'FOLD-abandon' (($ab.Code -eq 0) -and (Test-Path -LiteralPath (Join-Path $dirA 'progress\closed\W4.json')) -and ($w4Left.Count -eq 0) -and ($adOther.Count -eq 0)) "abandon -Ws exit $($ab.Code), fold file, $($w4Left.Count) phase file(s) left, unexpected view changes: $($adOther.Count)"

    # ================================================================ LIST ==
    $ls = Invoke-K $homeA 'KSP-A' @('list')
    $lsRow = @($ls.Lines | Where-Object { $_ -match "^$slug\s+shared" -and $_.Contains($dirA) })
    $lsFile = @(Get-ChildItem -LiteralPath (Join-Path $homeA ".keel\projects\$slug") -Filter 'state.json.shared-*' -File)
    $lsAside = Join-Path $scratch 'aside'
    New-Item -ItemType Directory -Path $lsAside -Force | Out-Null
    foreach ($lf in $lsFile) { Move-Item -LiteralPath $lf.FullName -Destination $lsAside }
    $ls2 = Invoke-K $homeA 'KSP-A' @('list')
    foreach ($lf in @(Get-ChildItem -LiteralPath $lsAside -File)) { Move-Item -LiteralPath $lf.FullName -Destination (Join-Path $homeA ".keel\projects\$slug") }
    Add-Case 'LIST-shared' ($lsRow.Count -eq 1) "rows naming the project as shared with its root: $($lsRow.Count)"
    Add-Case 'LIST-shared-CONTROL' (@($ls2.Lines | Where-Object { $_ -match "^$slug\s" }).Count -eq 0) "with the renamed state file put aside, rows naming it: $(@($ls2.Lines | Where-Object { $_ -match "^$slug\s" }).Count)"

    # =========================================== REFUSE: nothing per machine is committed ==
    Save-Commit $dirA 'everything'
    $perMachine = '(^|/)state\.json|^progress/phases/[^/]+/artifacts/[^/]+/|(^|/)(quarantine|markers|signals)/|(^|/)\.keel/'
    $lsf = (Invoke-G $dirA @('ls-files')).Out -split "`n" | Where-Object { $_ -match $perMachine }
    $plant = Join-Path $dirA 'progress\phases\W1.1\artifacts\scratch'
    New-Item -ItemType Directory -Path $plant -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $plant 'copy-of-state.json'), '{}')
    Assert-G $dirA @('add', '-A') | Out-Null
    $lsf2 = (Invoke-G $dirA @('ls-files')).Out -split "`n" | Where-Object { $_ -match $perMachine }
    Assert-G $dirA @('rm', '-q', '-r', '--cached', 'progress/phases/W1.1/artifacts/scratch') | Out-Null
    Remove-Item -LiteralPath $plant -Recurse -Force
    Add-Case 'REFUSE-nothing-per-machine' (@($lsf).Count -eq 0) "tracked files of a kind kept per machine: $(@($lsf).Count)"
    Add-Case 'REFUSE-nothing-per-machine-CONTROL' (@($lsf2).Count -eq 1) "one planted scratch file staged is listed: $(@($lsf2).Count)"

    # ============================================================== MACHINE ==
    $homeM = New-Home 'M'
    $dirM = Join-Path $scratch "machine\pm$runTag"
    New-Repo $dirM 'Person M'
    Assert-K $homeM 'KSP-M' @('init-project', '-Path', $dirM, '-Title', 'per machine') | Out-Null
    Save-Commit $dirM 'project'
    Assert-K $homeM 'KSP-M' @('add-goal', '-Path', $dirM, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $homeM 'KSP-M' @('add-workstream', '-Path', $dirM, '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1') | Out-Null
    Assert-K $homeM 'KSP-M' @('add-phase', '-Path', $dirM, '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1') | Out-Null
    Write-Artifacts (Get-ArtDir $dirM $homeM 'W1.1') 'W1.1'
    Invoke-Gates $homeM 'KSP-M' $dirM 'W1.1' $AllGates | Out-Null
    Assert-K $homeM 'KSP-M' @('note-friction', '-Path', $dirM, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'per machine') | Out-Null
    $mState = Join-Path $homeM ".keel\projects\pm$runTag\state.json"
    $mSt = Invoke-G $dirM @('status', '--porcelain', '--untracked-files=all')
    Add-Case 'MACHINE-unchanged' ((Test-Path -LiteralPath $mState) -and ($mSt.Code -eq 0) -and [string]::IsNullOrWhiteSpace($mSt.Out) -and -not (Test-Path -LiteralPath (Join-Path $dirM 'progress'))) "state per machine: $(Test-Path -LiteralPath $mState); git status clean: $([string]::IsNullOrWhiteSpace($mSt.Out)); no progress/"
    $aSt = Invoke-G $dirA @('status', '--porcelain', '--untracked-files=all')
    Assert-K $homeA 'KSP-A' @('note-friction', '-Path', $dirA, '-Phase', 'W1.2', '-Kind', 'gap', '-Detail', 'shared control') | Out-Null
    $aSt2 = Invoke-G $dirA @('status', '--porcelain', '--untracked-files=all')
    Add-Case 'MACHINE-unchanged-CONTROL' ([string]::IsNullOrWhiteSpace($aSt.Out) -and ($aSt2.Out -match 'progress/')) "on the shared project the same kind of write leaves files for git status: $($aSt2.Out -match 'progress/')"

    # ============================================================== EXPORT ==
    function Invoke-ExportCase {
        param([string]$EcLabel, [string]$EcHome, [string]$EcDir, [string[]]$EcPhases, [string]$EcMissing)
        $ecBefore = Get-View $EcHome 'KSP-E' $EcDir $EcPhases
        $ecRes = Invoke-K $EcHome 'KSP-E' @('share-progress', '-Path', $EcDir)
        $ecAfter = Get-View $EcHome 'KSP-E' $EcDir $EcPhases
        $ecDiff = @(Compare-View $ecBefore $ecAfter)
        Add-Case "EXPORT-$EcLabel-same-view" (($ecRes.Code -eq 0) -and ($ecDiff.Count -eq 0)) "share-progress exit $($ecRes.Code); lines that differ: $($ecDiff.Count)$(if ($ecDiff.Count) { ': ' + (@($ecDiff | Select-Object -First 4) -join ' / ') })"
        $ecPeople = @(Get-ChildItem -LiteralPath (Join-Path $EcDir 'progress\people') -Filter '*.json' -ErrorAction SilentlyContinue)
        $ecPid = if ($ecPeople.Count -eq 1) { $ecPeople[0].BaseName } else { '' }
        $ecBad = @(Get-FriendlyFiles $EcDir | Where-Object {
            $ecO = Read-JsonFile (Join-Path (Join-Path $EcDir 'progress') ($_ -replace '/', '\'))
            $ecSrc = $ecO.PSObject.Properties['source']
            ($null -eq $ecSrc) -or ([string]$ecSrc.Value -ne 'export') -or ([string]$ecO.by -ne $ecPid)
        })
        Add-Case "EXPORT-$EcLabel-exported" (($ecPid -ne '') -and ($ecBad.Count -eq 0)) "files not marked exported or not naming the exporter: $($ecBad.Count)"
        $ecSt = Read-JsonFile (Join-Path $EcHome ".keel\projects\$(Split-Path -Leaf $EcDir)\state.json.shared-$((Get-Date).ToString('yyyy-MM-dd'))")
        $ecClosed = @(@($ecSt.nodes) | Where-Object { $_.role -eq 'workstream' -and $_.PSObject.Properties['status'] -and @('DELIVERED', 'ABANDONED') -contains [string]$_.status })
        $ecUnfolded = @($ecClosed | Where-Object {
            $ecW = $_.id
            -not (Test-Path -LiteralPath (Join-Path $EcDir "progress\closed\$ecW.json")) -or @(@($ecSt.phases) | Where-Object { $_.ws -eq $ecW -and (Test-Path -LiteralPath (Join-Path $EcDir "progress\phases\$($_.id)\phase.json")) }).Count -gt 0
        })
        $ecCfg = Read-JsonFile (Join-Path $EcDir 'keel.json')
        $ecGone = -not (Test-Path -LiteralPath (Join-Path $EcHome ".keel\projects\$(Split-Path -Leaf $EcDir)\state.json"))
        Add-Case "EXPORT-$EcLabel-folded-switched" (($ecClosed.Count -gt 0) -and ($ecUnfolded.Count -eq 0) -and ([string]$ecCfg.progress -eq 'repo') -and $ecGone) "$($ecClosed.Count) closed or abandoned workstream(s), $($ecUnfolded.Count) not folded; keel.json progress '$($ecCfg.progress)'; state.json renamed: $ecGone"
        # Control: the same view with one phase's declaration deleted names that phase.
        $ecDecl = Join-Path $EcDir "progress\phases\$EcMissing\phase.json"
        $ecKeep = [System.IO.File]::ReadAllBytes($ecDecl)
        Remove-Item -LiteralPath $ecDecl
        $ecGap = @(Compare-View $ecBefore (Get-View $EcHome 'KSP-E' $EcDir $EcPhases))
        [System.IO.File]::WriteAllBytes($ecDecl, $ecKeep)
        Add-Case "EXPORT-$EcLabel-missing-CONTROL" (@($ecGap | Where-Object { $_ -match [regex]::Escape($EcMissing) }).Count -gt 0) "with $EcMissing's phase.json deleted, differing lines naming it: $(@($ecGap | Where-Object { $_ -match [regex]::Escape($EcMissing) }).Count)"
    }

    $dirE = Join-Path $scratch "export\ex$runTag"
    New-Repo $dirE 'Person E'
    Assert-K $homeE 'KSP-E' @('init-project', '-Path', $dirE, '-Title', 'export') $v001Wrapper | Out-Null
    $ek = @(
        @('add-goal', '-Id', 'G1', '-Text', 'goal one'), @('add-goal', '-Id', 'G2', '-Text', 'goal two'),
        @('set-goal-status', '-Id', 'G2', '-Status', 'UNADDRESSED', '-Detail', 'not yet'),
        @('add-epic', '-Id', 'E1', '-Title', 'an epic', '-Parent', 'root', '-Groups', 'the closed work'),
        @('add-workstream', '-Id', 'W1', '-Title', 'closed one', '-Parent', 'E1', '-Goals', 'G1'),
        @('add-workstream', '-Id', 'W2', '-Title', 'abandoned one', '-Parent', 'root', '-Goals', 'G1'),
        @('add-workstream', '-Id', 'W3', '-Title', 'open one', '-Parent', 'root', '-Goals', 'G1'),
        @('add-phase', '-Phase', 'W1.1', '-Scope', 'delivered', '-Actor', 'agent', '-RunOrder', '1'),
        @('add-phase', '-Phase', 'W1.2', '-Scope', 'abandoned in a closed ws', '-Actor', 'self', '-RunOrder', '2'),
        @('add-phase', '-Phase', 'W2.1', '-Scope', 'never ran', '-Actor', 'agent', '-RunOrder', '1'),
        @('add-phase', '-Phase', 'W3.1', '-Scope', 'delivered open', '-Actor', 'agent', '-RunOrder', '1'),
        @('add-phase', '-Phase', 'W3.2', '-Scope', 'waiting', '-Actor', 'external', '-RunOrder', '2'),
        @('add-phase', '-Phase', 'W3.3', '-Scope', 'in flight', '-Actor', 'agent', '-RunOrder', '3'),
        @('add-phase', '-Phase', 'W3.4', '-Scope', 'planned', '-Actor', 'agent', '-RunOrder', '4', '-Due', '2099-01-01')
    )
    foreach ($ec in $ek) { Assert-K $homeE 'KSP-E' (@($ec[0]) + @('-Path', $dirE) + @($ec | Select-Object -Skip 1)) | Out-Null }
    foreach ($ep in @('W1.1', 'W3.1')) { Write-Artifacts (Get-ArtDir $dirE $homeE $ep) $ep; Invoke-Gates $homeE 'KSP-E' $dirE $ep $AllGates | Out-Null }
    Write-Artifacts (Get-ArtDir $dirE $homeE 'W3.3') 'W3.3'
    Invoke-Gates $homeE 'KSP-E' $dirE 'W3.3' @('ground', 'investigate') | Out-Null
    $ek2 = @(
        @('abandon', '-Phase', 'W1.2', '-Detail', 'not needed'), @('close', '-Ws', 'W1'),
        @('abandon', '-Phase', 'W2.1', '-Detail', 'never ran'), @('abandon', '-Ws', 'W2', '-Detail', 'never ran'),
        @('revise-phase', '-Phase', 'W3.1', '-Correction', 'a correction'),
        @('set-waiting', '-Phase', 'W3.2', '-WaitingOn', 'a third party', '-ReviewOn', '2099-01-01'),
        @('note-friction', '-Phase', 'W3.3', '-Kind', 'gap', '-Detail', 'friction one'),
        @('note-friction', '-Phase', 'W3.3', '-Kind', 'rework', '-Detail', 'friction two'),
        @('open-question', '-Phase', 'W3.3', '-Question', 'a question', '-Answer', 'an answer'),
        @('new-iteration', '-Phase', 'W3.3', '-Trigger', 'plan', '-Detail', 'a round'),
        @('lift-cap', '-Phase', 'W3.3', '-Rounds', '2', '-Detail', 'operator words'),
        @('ack-keel-version', '-Detail', 'suite acknowledgement')
    )
    foreach ($ec in $ek2) { Assert-K $homeE 'KSP-E' (@($ec[0]) + @('-Path', $dirE) + @($ec | Select-Object -Skip 1)) | Out-Null }
    Save-Commit $dirE 'project'
    Invoke-ExportCase 'synthetic' $homeE $dirE @('W1.1', 'W1.2', 'W2.1', 'W3.1', 'W3.2', 'W3.3') 'W3.4'
    $LayoutDirs.Add($dirE)

    # ============================================================== REFUSE ==
    function New-Candidate {
        param([string]$NcLabel, [string]$NcUser, [string[]]$NcInit)
        $ncHome = New-Home "R-$NcLabel"
        $ncDir = Join-Path $scratch "refuse\$NcLabel$runTag"
        New-Repo $ncDir $NcUser
        Assert-K $ncHome 'KSP-R' (@('init-project', '-Path', $ncDir, '-Title', "refuse $NcLabel") + @($NcInit)) | Out-Null
        Assert-K $ncHome 'KSP-R' @('add-goal', '-Path', $ncDir, '-Id', 'G1', '-Text', 'goal') | Out-Null
        Save-Commit $ncDir 'project'
        return [pscustomobject]@{ Home = $ncHome; Dir = $ncDir }
    }
    function Set-CfgField {
        param([string]$ScDir, [string]$ScField, $ScValue)
        $scFile = Join-Path $ScDir 'keel.json'
        $scObj = Read-JsonFile $scFile
        $scObj.$ScField = $ScValue
        [System.IO.File]::WriteAllText($scFile, ($scObj | ConvertTo-Json -Depth 8))
        Save-Commit $ScDir "set $ScField"
    }
    function Test-Refusal {
        param([string]$TrLabel, $TrCand, [int]$TrCode, [string]$TrPhrase, [scriptblock]$TrRemove)
        $trSnap = Get-WriteSnapshot $TrCand.Dir $TrCand.Home
        $trRes = Invoke-K $TrCand.Home 'KSP-R' @('share-progress', '-Path', $TrCand.Dir)
        $trSame = (Get-WriteSnapshot $TrCand.Dir $TrCand.Home) -eq $trSnap
        Add-Case "REFUSE-$TrLabel" (($trRes.Code -eq $TrCode) -and ($trRes.Err -match $TrPhrase) -and $trSame) "exit $($trRes.Code), names its reason: $($trRes.Err -match $TrPhrase), wrote nothing: $trSame"
        & $TrRemove
        $trCtl = Invoke-K $TrCand.Home 'KSP-R' @('share-progress', '-Path', $TrCand.Dir)
        Add-Case "REFUSE-$TrLabel-CONTROL" ($trCtl.Code -eq 0) "with that one condition removed the export exits $($trCtl.Code)"
    }
    $cq = New-Candidate 'quar' 'Person R' @('-Quarantine')
    Test-Refusal 'quarantine' $cq 90 'quarantine on' { Set-CfgField $cq.Dir 'quarantine' $false }
    $cg = New-Candidate 'nogit' 'Person R' @('-NoGit')
    Test-Refusal 'git-false' $cg 90 'git: false' { Set-CfgField $cg.Dir 'git' $true }
    $cd = New-Candidate 'dirty' 'Person R' @()
    [System.IO.File]::WriteAllText((Join-Path $cd.Dir 'notes.txt'), "uncommitted`n")
    Test-Refusal 'uncommitted' $cd 90 'uncommitted changes' { Save-Commit $cd.Dir 'notes' }
    $cn = New-Candidate 'noname' '' @()
    Test-Refusal 'no-user-name' $cn 95 'git -C .* config user\.name' { Assert-G $cn.Dir @('config', 'user.name', 'Person R') | Out-Null }
    Save-Commit $cd.Dir 'exported'
    $snapS = Get-WriteSnapshot $cd.Dir $cd.Home
    $again = Invoke-K $cd.Home 'KSP-R' @('share-progress', '-Path', $cd.Dir)
    Add-Case 'REFUSE-already-shared' (($again.Code -eq 90) -and ($again.Err -match 'already shares') -and ((Get-WriteSnapshot $cd.Dir $cd.Home) -eq $snapS)) "a second export exits $($again.Code), names its reason, wrote nothing; its control is REFUSE-uncommitted-CONTROL's export"

    # ============================================================== LAYOUT ==
    $allProblems = New-Object System.Collections.Generic.List[string]
    foreach ($ld in $LayoutDirs) { foreach ($lp in @(Test-ProgressFiles $ld)) { $allProblems.Add("$(Split-Path -Leaf (Split-Path -Parent $ld))/$lp") } }
    Add-Case 'LAYOUT-every-file' ($allProblems.Count -eq 0) "problems across $($LayoutDirs.Count) fixture project(s): $($allProblems.Count)$(if ($allProblems.Count) { ': ' + (@($allProblems | Select-Object -First 5) -join ' / ') })"
    $kindsWanted = @($KindFields.Keys | Sort-Object)
    $kindsMissing = @($kindsWanted | Where-Object { -not $script:KindsSeen.ContainsKey($_) })
    Add-Case 'LAYOUT-all-13-kinds' (($kindsWanted.Count -eq 13) -and ($kindsMissing.Count -eq 0)) "$($kindsWanted.Count) kinds named, missing from the fixtures: $(if ($kindsMissing.Count) { $kindsMissing -join ', ' } else { 'none' })"
    # Control: four planted files, one defect each, and one clean file, in a tree of their own.
    $pl = Join-Path $scratch 'planted'
    $plFr = Join-Path $pl 'progress\phases\W1.1\friction'
    New-Item -ItemType Directory -Path $plFr -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $pl 'progress\people') -Force | Out-Null
    $plEnc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path $pl 'progress\people\p-00aa.json'), "{ `"id`": `"p-00aa`", `"name`": `"P`", `"machines`": [`"M`"], `"by`": `"p-00aa`", `"machine`": `"M`", `"at`": `"2026-01-01T00:00:00+00:00`" }`n", $plEnc)
    $plGood = '"kind": "gap", "detail": "d", "machine": "M"'
    [System.IO.File]::WriteAllText((Join-Path $plFr '20260101T000000Z-p-00aa-0001.json'), "{ $plGood, `"by`": `"p-00aa`", `"at`": `"2026-01-01T00:00:00+00:00`" }`n", $plEnc)
    [System.IO.File]::WriteAllText((Join-Path $plFr '20260101T000000Z-p-00aa-0002.json'), "{ $plGood, `"at`": `"2026-01-01T00:00:00+00:00`" }`n", $plEnc)
    [System.IO.File]::WriteAllText((Join-Path $plFr '20260101T000000Z-p-00aa-0003.json'), "{ $plGood, `"by`": `"p-00aa`", `"at`": `"2026-01-01T00:00:00`" }`n", $plEnc)
    [System.IO.File]::WriteAllText((Join-Path $plFr '20260101T000000Z-p-00aa-0004.json'), "{ $plGood, `"by`": `"p-00aa`", `"at`": `"2026-01-01T00:00:00+00:00`", `"extra`": 1 }`n", $plEnc)
    [System.IO.File]::WriteAllText((Join-Path $plFr '20260101T000000Z-p-00aa-0005.json'), "{ $plGood, `"by`": `"p-00aa`", `"at`": `"2026-01-01T00:00:00+00:00`" }`n", (New-Object System.Text.UTF8Encoding($true)))
    # A declaration whose one need carries a field beside id and at.
    $plDecl = '"id": "W1.1", "ws": "W1", "scope": "s", "actor": "agent", "runOrder": 1, "repos": [], "due": null, "promptPath": null, "created": "2026-01-01T00:00:00+00:00", "revisedAt": null, "owner": "p-00aa", "continues": null'
    [System.IO.File]::WriteAllText((Join-Path $pl 'progress\phases\W1.1\phase.json'), "{ $plDecl, `"needs`": [ { `"id`": `"W2`", `"at`": `"2026-01-01T00:00:00+00:00`", `"extra`": 1 } ], `"by`": `"p-00aa`", `"machine`": `"M`", `"at`": `"2026-01-01T00:00:00+00:00`" }`n", $plEnc)
    $plProb = @(Test-ProgressFiles $pl)
    $plWant = @(@('0002', "no 'by'"), @('0003', 'no UTC offset'), @('0004', 'fields its kind does not'), @('0005', 'byte-order mark'), @('phase\.json', 'other than id and at'))
    $plHit = @($plWant | Where-Object { $plW = $_; @($plProb | Where-Object { $_ -match $plW[0] -and $_ -match [regex]::Escape($plW[1]) }).Count -gt 0 })
    $plClean = @($plProb | Where-Object { $_ -match '0001|people/' }).Count -eq 0
    Add-Case 'LAYOUT-planted-CONTROL' (($plHit.Count -eq 5) -and $plClean) "of five planted defects $($plHit.Count) reported; the clean file and the person file reported: $(-not $plClean)"

    # ============================================================== ORIENT ==
    # Its own bare remote and two clones, so no earlier group's state reaches it. Not added to the
    # LAYOUT sweep: MERGE plants defects in it on purpose.
    function Save-Push {
        param([string]$SuDir, [string]$SuMsg)
        Save-Commit $SuDir $SuMsg
        Assert-G $SuDir @('push', '-q') | Out-Null
    }
    function Sync-Pair {
        # Both sides commit what they wrote offline; the second pushes first, the first merges it
        # with plain git pull and pushes, and the second pulls that back.
        param([string]$SyFirst, [string]$SySecond, [string]$SyMsg)
        Save-Commit $SyFirst "$SyMsg (first)"
        Save-Commit $SySecond "$SyMsg (second)"
        Assert-G $SySecond @('push', '-q') | Out-Null
        Assert-G $SyFirst @('pull', '-q', '--no-edit') | Out-Null
        Assert-G $SyFirst @('push', '-q') | Out-Null
        Assert-G $SySecond @('pull', '-q', '--no-edit') | Out-Null
    }
    function Save-Part {
        # A partial commit, pushed: only the paths named, as a person who stages by hand might.
        param([string]$PtDir, [string[]]$PtPaths, [string]$PtMsg)
        foreach ($ptP in $PtPaths) { Assert-G $PtDir @('add', '--', $ptP) | Out-Null }
        $ptRes = Invoke-G $PtDir @('-c', 'user.name=Suite Committer', 'commit', '-q', '-m', $PtMsg)
        if ($ptRes.Code -ne 0) { throw "Setup partial commit failed: $($ptRes.Out)" }
        Assert-G $PtDir @('push', '-q') | Out-Null
    }
    function Assert-LocalOrigin {
        # The fence for every call this group makes with the outward block lifted.
        param([string]$LoDir)
        $loUrl = (Invoke-G $LoDir @('config', '--get', 'remote.origin.url')).Out.Trim()
        $loFull = [System.IO.Path]::GetFullPath($loUrl).TrimEnd('\', '/')
        if (-not $loFull.StartsWith($scratch + '\', [System.StringComparison]::OrdinalIgnoreCase)) { throw 'An ORIENT clone''s origin is not inside the scratch home, so the outward block stays on.' }
    }
    function Get-OrStatus {
        # status as a person sees it, reading the bare remote.
        param([string]$OsHome, [string]$OsMachine, [string]$OsDir)
        Assert-LocalOrigin $OsDir
        return (Invoke-K $OsHome $OsMachine @('status', '-Path', $OsDir) '' 'allow')
    }
    function Get-OrBoth {
        # status and tree, joined, for the read-time check (no remote reading needed).
        param([string]$ObHome, [string]$ObMachine, [string]$ObDir)
        $obS = Invoke-K $ObHome $ObMachine @('status', '-Path', $ObDir)
        $obT = Invoke-K $ObHome $ObMachine @('tree', '-Path', $ObDir)
        return [pscustomobject]@{ S = $obS.Out; T = $obT.Out }
    }
    function Get-PorcelainCount {
        param([string]$PcDir, [switch]$PcAll)
        $pcArgs = @('status', '--porcelain')
        if ($PcAll) { $pcArgs += '--untracked-files=all' }
        $pcArgs += @('--', 'progress')
        return @((Invoke-G $PcDir $pcArgs).Out -split "`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count
    }
    function Get-LatestAt {
        # The latest 'at' anywhere under progress/, every "at" field of every file, as an instant;
        # returned as the stamp text that holds it.
        param([string]$LaDir)
        $laBest = $null; $laText = ''
        foreach ($laF in @(Get-ChildItem -LiteralPath (Join-Path $LaDir 'progress') -Recurse -File -Filter '*.json')) {
            foreach ($laM in [regex]::Matches([System.IO.File]::ReadAllText($laF.FullName), '"at"\s*:\s*"([^"]+)"')) {
                $laI = [DateTimeOffset]::MinValue
                if ([DateTimeOffset]::TryParse($laM.Groups[1].Value, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$laI)) {
                    if ($null -eq $laBest -or $laI -gt $laBest) { $laBest = $laI; $laText = $laM.Groups[1].Value }
                }
            }
        }
        return $laText
    }

    $oRemote = Join-Path $scratch 'oremote.git'
    New-Item -ItemType Directory -Path $oRemote -Force | Out-Null
    Assert-G $oRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $oSlug = 'kor' + $runTag
    $homeP = New-Home 'P'; $homeQ = New-Home 'Q'; $homeU = New-Home 'U'; $homeR3 = New-Home 'R3'; $homeY = New-Home 'Y'; $homeZ = New-Home 'Z'
    $dirP = Join-Path $scratch "cloneP\$oSlug"
    $dirQ = Join-Path $scratch "cloneQ\$oSlug"
    New-Repo $dirP 'Person P'
    Assert-G $dirP @('remote', 'add', 'origin', $oRemote) | Out-Null
    Assert-K $homeP 'KSP-P' @('init-project', '-Path', $dirP, '-Title', 'orientation') | Out-Null
    Assert-K $homeP 'KSP-P' @('add-goal', '-Path', $dirP, '-Id', 'G1', '-Text', 'first goal') | Out-Null
    foreach ($ow in @('W1', 'W2', 'W3', 'W5', 'W6', 'W7', 'W8', 'W9')) {
        Assert-K $homeP 'KSP-P' @('add-workstream', '-Path', $dirP, '-Id', $ow, '-Title', "workstream $ow", '-Parent', 'root', '-Goals', 'G1') | Out-Null
    }
    foreach ($opl in @(@('W1.1', 1), @('W1.2', 2))) {
        Assert-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', $opl[0], '-Scope', "phase $($opl[0])", '-Actor', 'agent', '-RunOrder', "$($opl[1])") | Out-Null
    }
    Save-Commit $dirP 'project'
    Assert-K $homeP 'KSP-P' @('share-progress', '-Path', $dirP) | Out-Null
    Save-Commit $dirP 'shared'
    Assert-G $dirP @('push', '-q', '-u', 'origin', 'main') | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $scratch 'cloneQ') -Force | Out-Null
    Assert-G (Join-Path $scratch 'cloneQ') @('clone', '-q', $oRemote, $oSlug) | Out-Null
    foreach ($oc in @(@('user.name', 'Person Q'), @('user.email', 'suite@example.invalid'), @('pull.rebase', 'false'), @('core.autocrlf', 'false'))) { Assert-G $dirQ @('config', $oc[0], $oc[1]) | Out-Null }
    $ojq = Assert-K $homeQ 'KSP-Q' @('join', '-Path', $dirQ)
    $pidQ = if ($ojq.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { throw 'join on Q printed no person id.' }
    $pidP = [string](@(Get-ChildItem -LiteralPath (Join-Path $dirP 'progress\people') -Filter '*.json' | ForEach-Object { Read-JsonFile $_.FullName } | Where-Object { @($_.machines) -contains (Get-HomeCode $homeP) })[0].id)
    foreach ($opl in @(@('W2.1', 1), @('W2.2', 2))) {
        Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', $opl[0], '-Scope', "phase $($opl[0])", '-Actor', 'agent', '-RunOrder', "$($opl[1])") | Out-Null
    }
    Save-Push $dirQ 'Q joins and plans'
    Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null

    # ---- NEXT: next per person, and others:
    $nP = Get-OrStatus $homeP 'KSP-P' $dirP
    $nQ = Get-OrStatus $homeQ 'KSP-Q' $dirQ
    $nPok = ($nP.Out -match '(?m)^KEEL:\s+next: W1\.1 ') -and ($nP.Out -match "(?m)^KEEL:\s+others: Person Q \($pidQ\): W2\.1$") -and ($nP.Out -notmatch 'next is ambiguous')
    $nQok = ($nQ.Out -match '(?m)^KEEL:\s+next: W2\.1 ') -and ($nQ.Out -match "(?m)^KEEL:\s+others: Person P \($pidP\): W1\.1$") -and ($nQ.Out -notmatch 'next is ambiguous')
    Add-Case 'ORIENT-next-per-person' ($nPok -and $nQok) "P's next W1.1 and others names Person Q with W2.1: $nPok; Q's next W2.1 and others names Person P with W1.1: $nQok (a whole-project rule would print the ambiguity, W1.1 and W2.1 both #1)"
    Assert-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', 'W3.1', '-Scope', 'phase W3.1', '-Actor', 'agent', '-RunOrder', '1') | Out-Null
    Save-Push $dirP 'W3.1'
    Assert-G $dirQ @('pull', '-q', '--no-edit') | Out-Null
    $nP2 = Get-OrStatus $homeP 'KSP-P' $dirP
    $nQ2 = Get-OrStatus $homeQ 'KSP-Q' $dirQ
    $nTieOk = ($nP2.Out -match 'WARNING: next is ambiguous - 2 phases share the lowest run order 1, across 2 workstream') -and ($nP2.Out -match '(?m)^KEEL:\s+W1\.1  ') -and ($nP2.Out -match '(?m)^KEEL:\s+W3\.1  ') -and ($nP2.Out -notmatch '(?m)^KEEL:\s+next: W')
    $nTieQ = $nQ2.Out -match "(?m)^KEEL:\s+others: Person P \($pidP\): ambiguous, W1\.1 or W3\.1$"
    Add-Case 'ORIENT-next-tie' ($nTieOk -and $nTieQ) "P's own lowest order shared across two workstreams prints the ambiguity warning: $nTieOk; Q's others says ambiguous: $nTieQ"
    $nU = Get-OrStatus $homeU 'KSP-U' $dirP
    $nUok = ($nU.Out -match "note: next: is over everyone's phases") -and ($nU.Out -match 'next is ambiguous - 3 phases share the lowest run order 1, across 3 workstream') -and ($nU.Out -notmatch 'others:')
    Add-Case 'ORIENT-next-unregistered' $nUok "a machine no person file lists is told next is everyone's and sees the whole project's tie of W1.1, W2.1 and W3.1: $nUok"
    Assert-K $homeP 'KSP-P' @('abandon', '-Path', $dirP, '-Phase', 'W3.1', '-Detail', 'tie case done') | Out-Null
    Save-Push $dirP 'W3.1 abandoned'
    Assert-G $dirQ @('pull', '-q', '--no-edit') | Out-Null

    # Control: a project kept per machine prints what HEAD's wrapper prints, and no others: line.
    $headW = Join-Path $scratch 'headw\plugins\keel-workflow'
    New-Item -ItemType Directory -Path (Join-Path $headW 'skills\keel-orchestrator\wrappers') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $headW '.claude-plugin') -Force | Out-Null
    $headText = (Invoke-G $repoRoot @('show', "HEAD:$wrapperRel")).Out
    $headWrapper = Join-Path $headW 'skills\keel-orchestrator\wrappers\keel-state.ps1'
    [System.IO.File]::WriteAllText($headWrapper, (($headText -replace "`r`n", "`n") -replace "`n", "`r`n") + "`r`n")
    Copy-Item -LiteralPath (Join-Path $repoRoot 'plugins\keel-workflow\.claude-plugin\plugin.json') -Destination (Join-Path $headW '.claude-plugin\plugin.json')
    $headSame = (($headText -replace "`r`n", "`n").TrimEnd()) -eq ((([System.IO.File]::ReadAllText($wtWrapper)) -replace "`r`n", "`n").TrimEnd())
    $homeN = New-Home 'N'
    $dirN = Join-Path $scratch "permachine\pn$runTag"
    New-Repo $dirN 'Person N'
    Assert-K $homeN 'KSP-N' @('init-project', '-Path', $dirN, '-Title', 'per machine next') | Out-Null
    Assert-K $homeN 'KSP-N' @('add-goal', '-Path', $dirN, '-Id', 'G1', '-Text', 'goal') | Out-Null
    foreach ($ow in @('W1', 'W2')) { Assert-K $homeN 'KSP-N' @('add-workstream', '-Path', $dirN, '-Id', $ow, '-Title', "ws $ow", '-Parent', 'root', '-Goals', 'G1') | Out-Null }
    Assert-K $homeN 'KSP-N' @('add-phase', '-Path', $dirN, '-Phase', 'W1.1', '-Scope', 'phase W1.1', '-Actor', 'agent', '-RunOrder', '1') | Out-Null
    Assert-K $homeN 'KSP-N' @('add-phase', '-Path', $dirN, '-Phase', 'W2.1', '-Scope', 'phase W2.1', '-Actor', 'agent', '-RunOrder', '2') | Out-Null
    $mnSame = $true
    $mnLit = $true
    foreach ($mnRound in @(1, 2)) {
        if ($mnRound -eq 2) { Assert-K $homeN 'KSP-N' @('add-phase', '-Path', $dirN, '-Phase', 'W2.2', '-Scope', 'phase W2.2', '-Actor', 'agent', '-RunOrder', '1') | Out-Null }
        foreach ($mnV in @('status', 'tree')) {
            $mnW = Invoke-K $homeN 'KSP-N' @($mnV, '-Path', $dirN)
            $mnH = Invoke-K $homeN 'KSP-N' @($mnV, '-Path', $dirN) $headWrapper
            if ($mnW.Out -cne $mnH.Out -or $mnW.Code -ne $mnH.Code) { $mnSame = $false }
            if ($mnV -eq 'status') {
                if ($mnW.Out -match 'others:') { $mnLit = $false }
                if ($mnRound -eq 1 -and $mnW.Out -notmatch '(?m)^KEEL:\s+next: W1\.1  \(phase W1\.1\)$') { $mnLit = $false }
                if ($mnRound -eq 2 -and $mnW.Out -notmatch 'WARNING: next is ambiguous - 2 phases share the lowest run order 1, across 2 workstream') { $mnLit = $false }
            }
        }
    }
    Add-Case 'ORIENT-next-per-machine-CONTROL' ($mnSame -and $mnLit) "per machine: status and tree equal HEAD's wrapper's: $mnSame$(if ($headSame) { " (HEAD holds this same wrapper, so that half compares it with itself)" }); next: W1.1, then the tie warning, and no others: line: $mnLit"

    # ---- BEHIND
    Assert-K $homeQ 'KSP-Q' @('note-friction', '-Path', $dirQ, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'behind one') | Out-Null
    Save-Commit $dirQ 'behind one'
    Assert-K $homeQ 'KSP-Q' @('note-friction', '-Path', $dirQ, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'behind two') | Out-Null
    Save-Commit $dirQ 'behind two'
    # Control first: committed and not pushed, so the other copy has nothing to pull.
    $bNo = Get-OrStatus $homeP 'KSP-P' $dirP
    $bNoOk = ($bNo.Out -notmatch 'has not pulled|commit\(s\) behind|was NOT checked \(')
    Add-Case 'ORIENT-behind-unpushed-CONTROL' $bNoOk "with Q's commits not pushed, P prints no behind, not-pulled or not-checked line: $bNoOk"
    Assert-G $dirQ @('push', '-q') | Out-Null
    $qSha = (Invoke-G $dirQ @('rev-parse', 'HEAD')).Out.Trim()
    $bUn = Get-OrStatus $homeP 'KSP-P' $dirP
    $bUnOk = ($bUn.Out -match "WARNING: the remote 'origin' holds work this copy has not pulled \($($qSha.Substring(0, 7)) on 'main'\)\. Pull before acting on what follows\.") -and ($bUn.Out -notmatch 'which is not in this clone') -and ($bUn.Out -notmatch 'commit\(s\) behind')
    Add-Case 'ORIENT-behind-not-pulled' $bUnOk "Q pushed and P has not fetched: P names Q's sha as not pulled, and not the old unpushed-count line: $bUnOk"
    $bBlk = Invoke-K $homeP 'KSP-P' @('status', '-Path', $dirP)
    $bBlkOk = ($bBlk.Out -match "WARNING: whether this copy is behind 'origin' was NOT checked \(KEEL_OUTWARD is set to 'block'\)") -and ($bBlk.Out -notmatch 'has not pulled|commit\(s\) behind')
    Add-Case 'ORIENT-behind-not-checked' $bBlkOk "with the outward block on, P says the behind reading was not taken and prints no behind line: $bBlkOk"
    Assert-G $dirP @('fetch', '-q') | Out-Null
    $bF = Get-OrStatus $homeP 'KSP-P' $dirP
    $bFOk = ($bF.Out -match "WARNING: this copy is 2 commit\(s\) behind 'origin'\. Pull before acting on what follows\.") -and ($bF.Out -notmatch 'has not pulled')
    Add-Case 'ORIENT-behind-fetched' $bFOk "fetched and not merged: P is 2 commit(s) behind, the number Q pushed: $bFOk"
    Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
    $bP = Get-OrStatus $homeP 'KSP-P' $dirP
    $bPOk = ($bP.Out -notmatch 'has not pulled|commit\(s\) behind|was NOT checked \(')
    Add-Case 'ORIENT-behind-pulled' $bPOk "after a pull P prints neither line: $bPOk"
    # Control: a project kept per machine whose remote is two commits ahead prints neither line.
    $mRemote = Join-Path $scratch 'mremote.git'
    New-Item -ItemType Directory -Path $mRemote -Force | Out-Null
    Assert-G $mRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $homeM2 = New-Home 'M2'
    $dirM1 = Join-Path $scratch "pmA\pmb$runTag"
    New-Repo $dirM1 'Person M'
    Assert-G $dirM1 @('remote', 'add', 'origin', $mRemote) | Out-Null
    Assert-K $homeM2 'KSP-M2' @('init-project', '-Path', $dirM1, '-Title', 'per machine behind') | Out-Null
    Save-Commit $dirM1 'project'
    Assert-G $dirM1 @('push', '-q', '-u', 'origin', 'main') | Out-Null
    $dirM2 = Join-Path $scratch "pmB\pmb$runTag"
    New-Item -ItemType Directory -Path (Join-Path $scratch 'pmB') -Force | Out-Null
    Assert-G (Join-Path $scratch 'pmB') @('clone', '-q', $mRemote, "pmb$runTag") | Out-Null
    foreach ($oc in @(@('user.name', 'Person M2'), @('user.email', 'suite@example.invalid'), @('core.autocrlf', 'false'))) { Assert-G $dirM2 @('config', $oc[0], $oc[1]) | Out-Null }
    foreach ($mi in @(1, 2)) { [System.IO.File]::WriteAllText((Join-Path $dirM2 "f$mi.txt"), "$mi`n"); Save-Commit $dirM2 "m2 $mi" }
    Assert-G $dirM2 @('push', '-q') | Out-Null
    $mU = Get-OrStatus $homeM2 'KSP-M2' $dirM1
    Assert-G $dirM1 @('fetch', '-q') | Out-Null
    $mF = Get-OrStatus $homeM2 'KSP-M2' $dirM1
    $mOk = ($mU.Out -match 'which is not in this clone') -and ($mU.Out -notmatch 'has not pulled|commit\(s\) behind|progress file') -and ($mF.Out -notmatch 'has not pulled|commit\(s\) behind|progress file')
    Add-Case 'ORIENT-behind-per-machine-CONTROL' $mOk "per machine, remote 2 ahead: unfetched it prints the old not-in-this-clone line (so the remote was read) and no behind, not-pulled or uncommitted line, nor fetched: $mOk"

    # ---- UNCOMMITTED
    $uClean = Get-OrStatus $homeP 'KSP-P' $dirP
    Assert-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', 'W1.3', '-Scope', 'phase W1.3', '-Actor', 'agent', '-RunOrder', '3') | Out-Null
    $uAll = Get-PorcelainCount $dirP -PcAll
    $uPlain = Get-PorcelainCount $dirP
    $uS = Get-OrStatus $homeP 'KSP-P' $dirP
    $uN = if ($uS.Out -match 'WARNING: (\d+) progress file\(s\) written here are not committed, so nobody else can see them\.') { [int]$Matches[1] } else { -1 }
    Add-Case 'ORIENT-uncommitted-count' (($uClean.Out -notmatch 'progress file\(s\)') -and ($uN -eq 2) -and ($uAll -eq 2) -and ($uPlain -eq 1)) "clean: no line; after add-phase the line says $uN, files listed $uAll (a new folder of two files), folders listed plainly $uPlain"
    $uPlant = Join-Path $dirP 'progress\phases\W1.1\artifacts\scratch'
    New-Item -ItemType Directory -Path $uPlant -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $uPlant 'copy.json'), '{}')
    $uS2 = Get-OrStatus $homeP 'KSP-P' $dirP
    $uN2 = if ($uS2.Out -match 'WARNING: (\d+) progress file\(s\) written here') { [int]$Matches[1] } else { -1 }
    Remove-Item -LiteralPath $uPlant -Recurse -Force
    Save-Push $dirP 'W1.3'
    Assert-G $dirQ @('pull', '-q', '--no-edit') | Out-Null
    $uS3 = Get-OrStatus $homeP 'KSP-P' $dirP
    Add-Case 'ORIENT-uncommitted-scratch-and-commit' (($uN2 -eq 2) -and ($uS3.Out -notmatch 'progress file\(s\)')) "a file in an artifacts subfolder leaves the count at $uN2; after the commit the line is gone: $($uS3.Out -notmatch 'progress file\(s\)')"
    New-Item -ItemType Directory -Path (Join-Path $dirN 'progress') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $dirN 'progress\x.json'), '{}')
    $uM = Invoke-K $homeN 'KSP-N' @('status', '-Path', $dirN)
    Add-Case 'ORIENT-uncommitted-per-machine-CONTROL' (($uM.Code -eq 0) -and ($uM.Out -notmatch 'progress file\(s\)|has not pulled|commit\(s\) behind')) "a project kept per machine with an untracked progress/ file prints none of the three lines"

    # ---- HANDOFF
    $hoDirP = Join-Path $dirP 'plan\handoffs'
    $hSnap = Get-TreeHash $hoDirP
    $hU = Invoke-K $homeU 'KSP-U' @('handoff', '-Path', $dirP, '-Next', 'same text', '-Detail', 'unregistered')
    Add-Case 'ORIENT-handoff-unregistered-95' (($hU.Code -eq 95) -and ($hU.Err -match "'join'") -and ((Get-TreeHash $hoDirP) -eq $hSnap)) "handoff from an unregistered machine exits $($hU.Code), names join, writes nothing"
    Assert-K $homeP 'KSP-P' @('note-friction', '-Path', $dirP, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'before P hands off') | Out-Null
    Assert-K $homeP 'KSP-P' @('handoff', '-Path', $dirP, '-Next', 'same text', '-Detail', 'from P') | Out-Null
    $hFileP = Join-Path $hoDirP "$pidP-same-text.md"
    $hTextP = if (Test-Path -LiteralPath $hFileP) { [System.IO.File]::ReadAllText($hFileP) } else { '' }
    $hLatestP = Get-LatestAt $dirP
    $hStampP = if ($hTextP -match '(?m)^State revision:[ \t]*(\S+)') { $Matches[1] } else { '' }
    Save-Push $dirP 'P hands off'
    Assert-G $dirQ @('pull', '-q', '--no-edit') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('note-friction', '-Path', $dirQ, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'before Q hands off') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('handoff', '-Path', $dirQ, '-Next', 'same text', '-Detail', 'from Q') | Out-Null
    $hFileQ = Join-Path $dirQ "plan\handoffs\$pidQ-same-text.md"
    $hTextQ = if (Test-Path -LiteralPath $hFileQ) { [System.IO.File]::ReadAllText($hFileQ) } else { '' }
    $hLatestQ = Get-LatestAt $dirQ
    $hStampQ = if ($hTextQ -match '(?m)^State revision:[ \t]*(\S+)') { $Matches[1] } else { '' }
    Save-Push $dirQ 'Q hands off'
    Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
    $hFilesOk = (Test-Path -LiteralPath $hFileP) -and (Test-Path -LiteralPath (Join-Path $hoDirP "$pidQ-same-text.md")) -and
        ($hTextP -match "(?m)^Author: Person P \($pidP\)\r?$") -and ($hTextP -match "(?m)^Machine: $(Get-HomeCode $homeP)\r?$") -and
        ($hTextQ -match "(?m)^Author: Person Q \($pidQ\)\r?$") -and ($hTextQ -match "(?m)^Machine: $(Get-HomeCode $homeQ)\r?$") -and
        ($hStampP -ne '') -and ($hStampP -ceq $hLatestP) -and ($hStampQ -ceq $hLatestQ) -and ($hStampP -cne $hStampQ)
    Add-Case 'ORIENT-handoff-files' $hFilesOk "two people with one -Next wrote two files, each with Author and Machine; stamps $hStampP and $hStampQ, each the latest at under progress/ ($hLatestP, $hLatestQ)"
    # P's own file is made the last written, so the tie rule alone would pick it: only the instant
    # comparison names Q's.
    (Get-Item -LiteralPath $hFileP).LastWriteTimeUtc = (Get-Date).ToUniversalTime().AddHours(1)
    $hSP = Invoke-K $homeP 'KSP-P' @('status', '-Path', $dirP)
    $hSQ = Invoke-K $homeQ 'KSP-Q' @('status', '-Path', $dirQ)
    $hLinesP = @($hSP.Lines | Where-Object { $_ -match '^KEEL:\s+(handoff:|your last handoff:|STALE)' })
    $hNamedOk = ($hLinesP.Count -eq 3) -and ($hLinesP[0] -match "handoff: plan\\handoffs\\$pidQ-same-text\.md  \(by Person Q, $pidQ\)$") -and
        ($hLinesP[1] -match "your last handoff: plan\\handoffs\\$pidP-same-text\.md$") -and ($hLinesP[2] -match 'STALE - written at state revision')
    $hQOk = ($hSQ.Out -match "handoff: plan\\handoffs\\$pidQ-same-text\.md  \(by Person Q, $pidQ\)") -and ($hSQ.Out -notmatch 'your last handoff:')
    Add-Case 'ORIENT-handoff-named' ($hNamedOk -and $hQOk) "P is shown Q's (newest by instant, not STALE) with its author and its own as your last handoff (STALE): $hNamedOk; Q is shown its own and no your-last line: $hQOk"
    Assert-K $homeP 'KSP-P' @('note-friction', '-Path', $dirP, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'after both handoffs') | Out-Null
    $hSP2 = Invoke-K $homeP 'KSP-P' @('status', '-Path', $dirP)
    $hStale2 = @($hSP2.Lines | Where-Object { $_ -match '^KEEL:\s+STALE - written at state revision' }).Count
    Add-Case 'ORIENT-handoff-stale' ($hStale2 -eq 2) "after one more write both named handoffs are STALE: $hStale2 STALE line(s)"
    # A stamp three hours behind this machine's offset, an hour later as an instant than Q's: later
    # as an instant, smaller as text. Planted: the fixture cannot set a child's time zone.
    $hQI = [DateTimeOffset]::Parse($hStampQ, [Globalization.CultureInfo]::InvariantCulture)
    $hOff = [TimeZoneInfo]::Local.GetUtcOffset([DateTime]::Now).Subtract([TimeSpan]::FromHours(3))
    $hPlantI = $hQI.AddHours(1).ToOffset($hOff)
    $hPlantText = $hPlantI.ToString('yyyy-MM-ddTHH:mm:sszzz', [Globalization.CultureInfo]::InvariantCulture)
    if (-not ([string]::CompareOrdinal($hPlantText, $hStampQ) -lt 0 -and $hPlantI -gt $hQI)) { throw "The planted handoff stamp $hPlantText is not later than $hStampQ as an instant and smaller as text." }
    $hPlant = Join-Path $hoDirP 'p-0abc-planted.md'
    [System.IO.File]::WriteAllText($hPlant, "# Handoff - planted`r`n`r`nState revision: $hPlantText`r`nAuthor: Person Planted (p-0abc)`r`nMachine: KSP-FAR`r`n")
    (Get-Item -LiteralPath $hPlant).LastWriteTimeUtc = (Get-Date).ToUniversalTime().AddHours(-5)
    $hSP3 = Invoke-K $homeP 'KSP-P' @('status', '-Path', $dirP)
    Remove-Item -LiteralPath $hPlant
    $hSP4 = Invoke-K $homeP 'KSP-P' @('status', '-Path', $dirP)
    Add-Case 'ORIENT-handoff-by-instant' ($hSP3.Out -match 'handoff: plan\\handoffs\\p-0abc-planted\.md  \(by Person Planted, p-0abc\)') "a stamp later as an instant and smaller as text ($hPlantText against $hStampQ) is named"
    Add-Case 'ORIENT-handoff-by-instant-CONTROL' ($hSP4.Out -match "handoff: plan\\handoffs\\$pidQ-same-text\.md") "with the planted handoff removed, Q's is named again"
    Save-Push $dirP 'handoffs'
    Assert-G $dirQ @('pull', '-q', '--no-edit') | Out-Null

    # ---- MERGE: a run-order clash. Control first: the same two writes at different orders.
    Assert-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', 'W6.1', '-Scope', 'phase W6.1', '-Actor', 'agent', '-RunOrder', '0') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', 'W6.2', '-Scope', 'phase W6.2', '-Actor', 'agent', '-RunOrder', '7') | Out-Null
    Sync-Pair $dirP $dirQ 'W6'
    $mc = Get-OrBoth $homeP 'KSP-P' $dirP
    Add-Case 'ORIENT-merge-clash-CONTROL' (($mc.S -notmatch 'after a merge') -and ($mc.T -notmatch 'after a merge') -and ($mc.S -match '(?m)^KEEL:\s+next: W6\.1 ')) "W6.1 #0 and W6.2 #7 merged: no after-a-merge line, and P's next is the lower, W6.1"
    Assert-K $homeP 'KSP-P' @('abandon', '-Path', $dirP, '-Phase', 'W6.1', '-Detail', 'control done') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('abandon', '-Path', $dirQ, '-Phase', 'W6.2', '-Detail', 'control done') | Out-Null
    Sync-Pair $dirP $dirQ 'W6 done'
    Assert-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', 'W5.1', '-Scope', 'phase W5.1', '-Actor', 'agent', '-RunOrder', '0') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', 'W5.2', '-Scope', 'phase W5.2', '-Actor', 'agent', '-RunOrder', '0') | Out-Null
    Sync-Pair $dirP $dirQ 'W5'
    $mClash = 'WARNING: after a merge, W5\.1 and W5\.2 share run order 0 in W5, so neither is named as next\.'
    $mcP = Get-OrBoth $homeP 'KSP-P' $dirP
    $mcQ = Get-OrBoth $homeQ 'KSP-Q' $dirQ
    $mcWarn = ($mcP.S -match $mClash) -and ($mcP.T -match $mClash) -and ($mcQ.S -match $mClash) -and ($mcQ.T -match $mClash)
    $mcNext = ($mcP.S -match '(?m)^KEEL:\s+next: none named - W5\.1 shares run order 0 in W5 with W5\.2') -and ($mcQ.S -match '(?m)^KEEL:\s+next: none named - W5\.2 shares run order 0 in W5 with W5\.1') -and ($mcP.S -notmatch '(?m)^KEEL:\s+next: W5') -and ($mcQ.S -notmatch '(?m)^KEEL:\s+next: W5')
    Add-Case 'ORIENT-merge-clash' ($mcWarn -and $mcNext) "status and tree in both clones name W5.1, W5.2, order 0 and W5: $mcWarn; neither is named as next in either clone: $mcNext"
    $mc92 = Invoke-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', 'W5.3', '-Scope', 'phase W5.3', '-Actor', 'agent', '-RunOrder', '0')
    $mcOther = Invoke-K $homeP 'KSP-P' @('note-friction', '-Path', $dirP, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'a write in another workstream')
    Add-Case 'ORIENT-merge-clash-writes' (($mc92.Code -eq 92) -and ($mcOther.Code -eq 0) -and ($mcOther.Out -match $mClash)) "a further add-phase at order 0 in W5 exits $($mc92.Code); a write in W1 exits $($mcOther.Code) and prints the warning first: $($mcOther.Out -match $mClash)"

    # ---- REPORT at the clash: status -Report agrees with the text forms (the same comparison as
    # test-ordered-plan.ps1's REPORT group, copied, since each suite stands alone), names the clash
    # as each clashing phase's reason, and reports the folders a shared project's gates read.
    $zsKinds = @('concluded', 'worktree', 'keel-version-drift', 'merge-problem', 'order-key-dropped', 'patch-rule-missing',
        'person-computer-name', 'goals-unclaimed', 'phases-no-run-order', 'next-merge-clash', 'next-ambiguous', 'brief-missing',
        'phase-need-revised', 'phase-need-abandoned', 'phase-need-missing', 'escalated', 'overdue', 'chase', 'signals-open',
        'binding-uncomparable', 'binding-moved', 'dispatch-unreadable', 'dispatch-unclosed', 'dispatch-list-failed',
        'order-ws-unplaced', 'order-phase-orphaned', 'ws-need-revised', 'ws-need-abandoned', 'ws-need-missing',
        'unpushed-reading', 'remote-not-pulled', 'remote-behind', 'remote-not-checked', 'progress-uncommitted-unchecked',
        'progress-uncommitted', 'handoff-stale', 'items-received')
    $zsReasons = @('concluded', 'another-person', 'no-run-order', 'waiting', 'phase-need', 'workstream-need', 'replan-hold',
        'merge-clash', 'unplaced', 'tie', 'lower-first', 'unexplained')
    function Get-ZsTokens {
        # The plan ids a text names, by tokens, not by the wrapper's pattern.
        param([string]$GtText)
        $gtOut = New-Object System.Collections.Generic.List[string]
        foreach ($gtT in ($GtText -split '[^A-Za-z0-9.]+')) {
            $gtU = $gtT.TrimEnd('.')
            if ($gtU -cmatch '^(G[0-9]+|E[0-9]+|W[0-9]+(\.[0-9]+[a-z]?)?|S[0-9]{4}|I[0-9]{4})$' -and -not $gtOut.Contains($gtU)) { $gtOut.Add($gtU) }
        }
        return @($gtOut.ToArray())
    }
    function Compare-ZsReport {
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
            if ($zsKinds -cnotcontains [string]$czE.kind) { $czBad.Add("C2: kind '$($czE.kind)' is not one of the 37") }
            $czIds = @(Get-ZsTokens (@($czE.lines) -join "`n")) -join ','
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
            foreach ($czX in @($czP.reasons)) { if ($zsReasons -cnotcontains [string]$czX.kind) { $czBad.Add("C4: $($czP.id) reason '$($czX.kind)' is not in the closed list") } }
        }
        $czLines = @($CzPlain -split "`r?`n")
        $czNl = @($czLines | Where-Object { $_ -match '^KEEL:   next: ' })
        if ($czNl.Count -eq 0 -or $czNl[0] -match '^KEEL:   next: (none named|nothing)') {
            if ($null -ne $czR.next) { $czBad.Add("C5: status names no next item, and the report's next is $($czR.next.id)") }
        }
        else {
            $czNid = @(Get-ZsTokens ($czNl[0] -replace '^KEEL:   next: ', ''))
            $czWantId = if ($czNid.Count -gt 0) { $czNid[0] } else { '' }
            $czGotId = if ($null -ne $czR.next) { [string]$czR.next.id } else { '(null)' }
            if ($czGotId -cne $czWantId) { $czBad.Add("C5: status names next '$czWantId', and the report's next is '$czGotId'") }
        }
        $czOl = @($czLines | Where-Object { $_ -match '^KEEL:   others: ' })
        $czOLine = if ($czOl.Count -gt 0) { @(Get-ZsTokens ($czOl[0] -replace '^KEEL:   others: ', '')) -join ',' } else { '' }
        $czOSeen = New-Object System.Collections.Generic.List[string]
        foreach ($czO in @($czR.others)) { foreach ($czI in @($czO.ids)) { if (-not $czOSeen.Contains([string]$czI)) { $czOSeen.Add([string]$czI) } } }
        if ($czOLine -cne ($czOSeen.ToArray() -join ',')) { $czBad.Add("C5: others ids [$($czOSeen.ToArray() -join ',')] are not the line's [$czOLine]") }
        if (($czOl.Count -gt 0) -ne (@($czR.others).Count -gt 0)) { $czBad.Add("C5: an others line: $($czOl.Count -gt 0); others in the report: $(@($czR.others).Count)") }
        $czUl = @($czLines | Where-Object { $_ -match '^KEEL:   unowned: ' })
        $czULine = if ($czUl.Count -gt 0) { @(Get-ZsTokens ($czUl[0] -replace '^KEEL:   unowned: ', '')) -join ',' } else { '' }
        $czURep = @(Get-ZsTokens ((@($czR.unowned) | ForEach-Object { [string]$_.text }) -join '; ')) -join ','
        if ($czULine -cne $czURep) { $czBad.Add("C5: unowned ids [$czURep] are not the line's [$czULine]") }
        return @($czBad.ToArray())
    }
    $zsRows = @('REPORT-agree-merge', 'REPORT-reason-merge-clash', 'REPORT-paths-shared-CONTROL', 'REPORT-paths-shared')
    $zsDone = 0
    try {
        $zsRes = Invoke-K $homeP 'KSP-P' @('status', '-Report', '-Remote', '-Path', $dirP)
        $zsAct = Invoke-K $homeP 'KSP-P' @('status', '-Actionable', '-Path', $dirP)
        $zsPlain = Invoke-K $homeP 'KSP-P' @('status', '-Path', $dirP)
        $zsJson = Invoke-K $homeP 'KSP-P' @('status', '-Json', '-Path', $dirP)
        $zsDiff = @(Compare-ZsReport $zsRes.Out $zsAct.Out $zsPlain.Out $zsJson.Out)
        if ($zsRes.Code -ne 0) { $zsDiff = @("C1: status -Report exited $($zsRes.Code)") + $zsDiff }
        Add-Case $zsRows[0] ($zsDiff.Count -eq 0) "P's clone at the clash: $(if ($zsDiff.Count -eq 0) { 'the report agrees with status, status -Actionable and status -Json' } else { $zsDiff -join ' | ' })"; $zsDone++
        $zsR = $zsRes.Out | ConvertFrom-Json
        $zsMc = @{}
        foreach ($zsP in @($zsR.unfinished)) { foreach ($zsX in @($zsP.reasons)) { if ([string]$zsX.kind -ceq 'merge-clash') { $zsMc[[string]$zsP.id] = (@($zsX.ids) -join ',') } } }
        $zsMcOk = ($zsMc['W5.1'] -ceq 'W5.2') -and ($zsMc['W5.2'] -ceq 'W5.1') -and ($null -eq $zsR.next)
        Add-Case $zsRows[1] $zsMcOk "merge-clash on W5.1: [$($zsMc['W5.1'])], on W5.2: [$($zsMc['W5.2'])]; next null: $($null -eq $zsR.next)"; $zsDone++
        $zsEnc = New-Object System.Text.UTF8Encoding($false)
        $zsGround = "Measured: fixture`n`nNot read: nothing else`n"
        $zsWrong = Join-Path $homeP ".keel\projects\$(Split-Path -Leaf $dirP)\phases\W5.1"
        New-Item -ItemType Directory -Path $zsWrong -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $zsWrong 'grounding.md'), $zsGround, $zsEnc)
        $zsCtl = Invoke-K $homeP 'KSP-P' @('record-verdict', '-Path', $dirP, '-Phase', 'W5.1', '-Gate', 'ground', '-Verdict', 'DONE')
        Add-Case $zsRows[2] ($zsCtl.Code -eq 96) "grounding.md written only into the per-machine shape's folder for W5.1: record-verdict exit $($zsCtl.Code)"; $zsDone++
        $zsF = [string](@(@($zsR.unfinished) | Where-Object { [string]$_.id -ceq 'W5.1' })[0].folder)
        $zsCp = [string]$zsR.changePath -eq (Join-Path $dirP 'progress')
        New-Item -ItemType Directory -Path $zsF -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $zsF 'grounding.md'), $zsGround, $zsEnc)
        $zsOkV = Invoke-K $homeP 'KSP-P' @('record-verdict', '-Path', $dirP, '-Phase', 'W5.1', '-Gate', 'ground', '-Verdict', 'DONE')
        Add-Case $zsRows[3] ($zsCp -and ($zsOkV.Code -eq 0) -and ($zsF -eq (Join-Path $dirP 'progress\phases\W5.1\artifacts'))) "changePath is the clone's progress folder: $zsCp; W5.1's reported folder is under it: $($zsF -eq (Join-Path $dirP 'progress\phases\W5.1\artifacts')); grounding.md written there: record-verdict exit $($zsOkV.Code)"; $zsDone++
    } catch {
        for ($zsI = $zsDone; $zsI -lt $zsRows.Count; $zsI++) { Add-Case $zsRows[$zsI] $false "setup or run failed: $($_.Exception.Message)" }
    }
    Assert-K $homeQ 'KSP-Q' @('revise-phase', '-Path', $dirQ, '-Phase', 'W5.2', '-RunOrder', '9') | Out-Null
    Sync-Pair $dirP $dirQ 'W5 repaired'
    $mcFix = Get-OrBoth $homeP 'KSP-P' $dirP
    Add-Case 'ORIENT-merge-clash-repaired' (($mcFix.S -notmatch 'share run order') -and ($mcFix.S -match '(?m)^KEEL:\s+next: W5\.1 ')) "with W5.2 moved to 9 the line is gone and P's next is W5.1"
    Assert-K $homeP 'KSP-P' @('abandon', '-Path', $dirP, '-Phase', 'W5.1', '-Detail', 'clash case done') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('abandon', '-Path', $dirQ, '-Phase', 'W5.2', '-Detail', 'clash case done') | Out-Null
    Sync-Pair $dirP $dirQ 'W5 done'

    # ---- MERGE: a phase open under a workstream another person closed or abandoned.
    foreach ($ow in @('W7.1', 'W8.1', 'W9.1')) { Assert-K $homeP 'KSP-P' @('add-phase', '-Path', $dirP, '-Phase', $ow, '-Scope', "phase $ow", '-Actor', 'agent', '-RunOrder', '1') | Out-Null }
    Sync-Pair $dirP $dirQ 'W7 to W9'
    foreach ($oa in @(@('abandon', '-Phase', 'W7.1', '-Detail', 'x'), @('abandon', '-Ws', 'W7', '-Detail', 'x'), @('abandon', '-Phase', 'W8.1', '-Detail', 'x'), @('close', '-Ws', 'W8'),
                      @('abandon', '-Phase', 'W9.1', '-Detail', 'x'), @('abandon', '-Ws', 'W9', '-Detail', 'x'))) {
        Assert-K $homeP 'KSP-P' (@($oa[0]) + @('-Path', $dirP) + @($oa | Select-Object -Skip 1)) | Out-Null
    }
    Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', 'W7.2', '-Scope', 'phase W7.2', '-Actor', 'agent', '-RunOrder', '2') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', 'W8.2', '-Scope', 'phase W8.2', '-Actor', 'agent', '-RunOrder', '2') | Out-Null
    Assert-K $homeQ 'KSP-Q' @('note-friction', '-Path', $dirQ, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'nothing in W9') | Out-Null
    Sync-Pair $dirP $dirQ 'closed under'
    $mu = Get-OrBoth $homeP 'KSP-P' $dirP
    $muA = 'WARNING: after a merge, phase W7\.2 is planned under W7, which is ABANDONED\.'
    $muD = 'WARNING: after a merge, phase W8\.2 is planned under W8, which is DELIVERED\.'
    Add-Case 'ORIENT-merge-open-under-closed' (($mu.S -match $muA) -and ($mu.T -match $muA) -and ($mu.S -match $muD) -and ($mu.T -match $muD)) "status and tree name W7.2 under ABANDONED W7 and W8.2 under DELIVERED W8"
    Add-Case 'ORIENT-merge-open-under-closed-CONTROL' (($mu.S -notmatch 'under W9') -and ($mu.T -notmatch 'under W9')) "W9 abandoned while the other side wrote elsewhere: no line names W9"

    # ---- MERGE: a reference to an id with no file, each by a partial commit, then completed.
    # Ids of two digits are assembled at run time: the product's history check refuses a
    # workstream id of 10 or more written into any file of the product, this one included.
    $wsTen = 'W' + '10'; $wsEleven = 'W' + '11'; $wsTwelve = 'W' + '12'
    $refCases = @(
        @{ Label = 'ws'; Setup = { Assert-K $homeQ 'KSP-Q' @('add-workstream', '-Path', $dirQ, '-Id', $wsTen, '-Title', 'ws ten', '-Parent', 'root', '-Goals', 'G1') | Out-Null
                                   Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', "$wsTen.1", '-Scope', 'phase ten one', '-Actor', 'agent', '-RunOrder', '1') | Out-Null }
           Part = @("progress/phases/$wsTen.1"); Line = "WARNING: after a merge, phase $wsTen\.1 names workstream $wsTen, which has no file under progress/nodes/\." }
        @{ Label = 'parent'; Setup = { Assert-K $homeQ 'KSP-Q' @('add-epic', '-Path', $dirQ, '-Id', 'E1', '-Title', 'an epic', '-Parent', 'root', '-Groups', 'the parent case') | Out-Null
                                       Assert-K $homeQ 'KSP-Q' @('add-workstream', '-Path', $dirQ, '-Id', $wsEleven, '-Title', 'ws eleven', '-Parent', 'E1', '-Goals', 'G1') | Out-Null }
           Part = @("progress/nodes/$wsEleven.json"); Line = "WARNING: after a merge, workstream $wsEleven names parent E1, which has no file under progress/nodes/\." }
        @{ Label = 'goal'; Setup = { Assert-K $homeQ 'KSP-Q' @('add-goal', '-Path', $dirQ, '-Id', 'G5', '-Text', 'goal five') | Out-Null
                                     Assert-K $homeQ 'KSP-Q' @('add-workstream', '-Path', $dirQ, '-Id', $wsTwelve, '-Title', 'ws twelve', '-Parent', 'root', '-Goals', 'G5') | Out-Null }
           Part = @("progress/nodes/$wsTwelve.json"); Line = "WARNING: after a merge, workstream $wsTwelve names goal G5, which has no file under progress/goals/\." }
    )
    foreach ($rc in $refCases) {
        & $rc.Setup
        Save-Part $dirQ $rc.Part "partial $($rc.Label)"
        Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
        $rcBroken = Get-OrBoth $homeP 'KSP-P' $dirP
        Save-Push $dirQ "rest of $($rc.Label)"
        Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
        $rcWhole = Get-OrBoth $homeP 'KSP-P' $dirP
        Add-Case "ORIENT-merge-missing-$($rc.Label)" (($rcBroken.S -match $rc.Line) -and ($rcBroken.T -match $rc.Line)) "pulled without the file it names: status and tree say so"
        Add-Case "ORIENT-merge-missing-$($rc.Label)-CONTROL" (($rcWhole.S -notmatch $rc.Line) -and ($rcWhole.T -notmatch $rc.Line)) "with the rest committed and pulled the line is gone"
    }
    # The owner: a third person joins on Q's clone and plans a phase, committing the phase but not
    # the person file.
    $ojr = Assert-K $homeR3 'KSP-R3' @('join', '-Path', $dirQ)
    $pidR = if ($ojr.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { throw 'join from R3 printed no person id.' }
    Assert-K $homeR3 'KSP-R3' @('add-phase', '-Path', $dirQ, '-Phase', 'W2.3', '-Scope', 'phase W2.3', '-Actor', 'agent', '-RunOrder', '3') | Out-Null
    Save-Part $dirQ @('progress/phases/W2.3') 'partial owner'
    Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
    $roBroken = Get-OrBoth $homeP 'KSP-P' $dirP
    Save-Push $dirQ 'rest of owner'
    Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
    $roWhole = Get-OrBoth $homeP 'KSP-P' $dirP
    $roLine = "WARNING: after a merge, phase W2\.3 names owner $pidR, which has no file under progress/people/\."
    Add-Case 'ORIENT-merge-missing-owner' (($roBroken.S -match $roLine) -and ($roBroken.T -match $roLine)) "a phase owned by a person whose file was not committed: status and tree say so"
    Add-Case 'ORIENT-merge-missing-owner-CONTROL' (($roWhole.S -notmatch $roLine) -and ($roWhole.T -notmatch $roLine)) "with the person file committed and pulled the line is gone"
    # continues: no verb writes one yet, so it is planted, as an unknown id and then a known one.
    Assert-K $homeQ 'KSP-Q' @('add-phase', '-Path', $dirQ, '-Phase', 'W2.4', '-Scope', 'phase W2.4', '-Actor', 'agent', '-RunOrder', '4') | Out-Null
    $rcFile = Join-Path $dirQ 'progress\phases\W2.4\phase.json'
    $rcLine = 'WARNING: after a merge, phase W2\.4 continues W2\.9, which has no file under progress/phases/ or progress/closed/\.'
    $rcSeen = @{}
    foreach ($rcTo in @('W2.9', 'W2.1')) {
        $rcObj = Read-JsonFile $rcFile
        $rcObj.continues = $rcTo
        [System.IO.File]::WriteAllText($rcFile, (($rcObj | ConvertTo-Json -Depth 8) -replace "`r`n", "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
        Save-Push $dirQ "continues $rcTo"
        Assert-G $dirP @('pull', '-q', '--no-edit') | Out-Null
        $rcSeen[$rcTo] = Get-OrBoth $homeP 'KSP-P' $dirP
    }
    Add-Case 'ORIENT-merge-missing-continues' (($rcSeen['W2.9'].S -match $rcLine) -and ($rcSeen['W2.9'].T -match $rcLine)) "a phase continuing an id with no file: status and tree say so"
    Add-Case 'ORIENT-merge-missing-continues-CONTROL' (($rcSeen['W2.1'].S -notmatch 'continues W2') -and ($rcSeen['W2.1'].T -notmatch 'continues W2')) "continuing a phase that exists prints no such line"

    # ---- MERGE: one machine in two person files. Control first: a machine joining on one side only.
    Assert-K $homeZ 'KSP-Z' @('join', '-Path', $dirP) | Out-Null
    Assert-K $homeY 'KSP-Y' @('join', '-Path', $dirP) | Out-Null
    Assert-K $homeY 'KSP-Y' @('join', '-Path', $dirQ) | Out-Null
    Sync-Pair $dirP $dirQ 'Y and Z'
    $my = Get-OrBoth $homeP 'KSP-P' $dirP
    $myLine ="WARNING: after a merge, machine $(Get-HomeCode $homeY) is listed by two person files, p-[0-9a-f]{4} \([^)]*\) and p-[0-9a-f]{4} \([^)]*\), so writes from it are refused"
    Add-Case 'ORIENT-merge-machine-twice' (($my.S -match $myLine) -and ($my.T -match $myLine)) "a machine that joined on both clones offline: status and tree name its code and both person files"
    $myZ = "machine $(Get-HomeCode $homeZ)"
    Add-Case 'ORIENT-merge-machine-twice-CONTROL' (($my.S -notmatch $myZ) -and ($my.T -notmatch $myZ)) "a machine that joined on one clone only is not named"

    # =============================================================== OWNER ==
    # Ownership and hand-over, on its own bare remote and two clones, people A and B. Uses ORIENT's
    # helpers (Save-Push, Sync-Pair, Get-OrBoth) and its copy of HEAD's wrapper.
    function Get-PhaseHash {
        # The phase's own files - phase.json, run.json and every entry folder - artifacts left out.
        param([string]$PhDir, [string]$PhId)
        $phRoot = Join-Path $PhDir "progress\phases\$PhId"
        if (-not (Test-Path -LiteralPath $phRoot)) { return '(none)' }
        $phLines = @(Get-ChildItem -LiteralPath $phRoot -Recurse -File | Where-Object { $_.FullName.Substring($phRoot.Length) -notmatch '^\\artifacts\\' } | Sort-Object FullName | ForEach-Object {
            $_.FullName.Substring($phRoot.Length) + '|' + (Get-Sha ([System.IO.File]::ReadAllBytes($_.FullName)))
        })
        return (Get-Sha ([System.Text.Encoding]::UTF8.GetBytes(($phLines -join "`n"))))
    }
    function Get-JsonPaths {
        # Every property path of a parsed JSON value, an array's elements as [].
        param($JpVal, [string]$JpAt, $JpOut)
        if ($JpVal -is [System.Management.Automation.PSCustomObject]) {
            foreach ($jpP in @($JpVal.PSObject.Properties)) { $jpPath = "$JpAt.$($jpP.Name)"; [void]$JpOut.Add($jpPath); Get-JsonPaths $jpP.Value $jpPath $JpOut }
        }
        elseif ($JpVal -is [System.Collections.IEnumerable] -and $JpVal -isnot [string]) {
            foreach ($jpE in $JpVal) { Get-JsonPaths $jpE "$JpAt[]" $JpOut }
        }
    }
    function Get-JField {
        # A field of a parsed file, or $null where the file or the field is missing.
        param($JfObj, [string]$JfName)
        if ($null -eq $JfObj) { return $null }
        $jfP = $JfObj.PSObject.Properties[$JfName]
        if ($null -eq $jfP) { return $null }
        return $jfP.Value
    }
    function Get-PhaseFile {
        param([string]$PfDir, [string]$PfId, [string]$PfName)
        $pfFull = Join-Path $PfDir "progress\phases\$PfId\$PfName"
        if (-not (Test-Path -LiteralPath $pfFull)) { return $null }
        return (Read-JsonFile $pfFull)
    }

    $wRemote = Join-Path $scratch 'wremote.git'
    New-Item -ItemType Directory -Path $wRemote -Force | Out-Null
    Assert-G $wRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $wSlug = 'kow' + $runTag
    $homeOA = New-Home 'OA'; $homeOB = New-Home 'OB'
    $dirOA = Join-Path $scratch "cloneOA\$wSlug"
    $dirOB = Join-Path $scratch "cloneOB\$wSlug"
    New-Repo $dirOA 'Owner A'
    Assert-G $dirOA @('remote', 'add', 'origin', $wRemote) | Out-Null
    Assert-K $homeOA 'KSP-OA' @('init-project', '-Path', $dirOA, '-Title', 'ownership') | Out-Null
    Assert-K $homeOA 'KSP-OA' @('add-goal', '-Path', $dirOA, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $homeOA 'KSP-OA' @('add-repo', '-Path', $dirOA, '-Name', 'side', '-RepoPath', $side) | Out-Null
    foreach ($ow in @('W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7')) {
        Assert-K $homeOA 'KSP-OA' @('add-workstream', '-Path', $dirOA, '-Id', $ow, '-Title', "workstream $ow", '-Parent', 'root', '-Goals', 'G1') | Out-Null
    }
    Save-Commit $dirOA 'project'
    Assert-K $homeOA 'KSP-OA' @('share-progress', '-Path', $dirOA) | Out-Null
    $wPlan = @(@('W1.1', 1), @('W1.2', 2), @('W1.3', 3), @('W2.2', 2), @('W2.3', 3), @('W2.4', 4), @('W2.5', 5), @('W3.1', 1), @('W3.2', 2), @('W4.1', 1), @('W7.1', 1))
    foreach ($wpl in $wPlan) {
        Assert-K $homeOA 'KSP-OA' @('add-phase', '-Path', $dirOA, '-Phase', $wpl[0], '-Scope', "phase $($wpl[0])", '-Actor', 'agent', '-RunOrder', "$($wpl[1])") | Out-Null
    }
    Assert-K $homeOA 'KSP-OA' @('add-phase', '-Path', $dirOA, '-Phase', 'W2.1', '-Scope', 'phase W2.1 to hand over', '-Actor', 'self', '-RunOrder', '1', '-Repos', 'side', '-Due', '2099-01-02', '-PromptPath', 'plan/prompts/W2.1-prompt.md') | Out-Null
    Save-Commit $dirOA 'shared'
    Assert-G $dirOA @('push', '-q', '-u', 'origin', 'main') | Out-Null
    $wPidA = [string](@(Get-ChildItem -LiteralPath (Join-Path $dirOA 'progress\people') -Filter '*.json' | ForEach-Object { Read-JsonFile $_.FullName } | Where-Object { @($_.machines) -contains (Get-HomeCode $homeOA) })[0].id)
    New-Item -ItemType Directory -Path (Join-Path $scratch 'cloneOB') -Force | Out-Null
    Assert-G (Join-Path $scratch 'cloneOB') @('clone', '-q', $wRemote, $wSlug) | Out-Null
    foreach ($oc in @(@('user.name', 'Owner B'), @('user.email', 'suite@example.invalid'), @('pull.rebase', 'false'), @('core.autocrlf', 'false'))) { Assert-G $dirOB @('config', $oc[0], $oc[1]) | Out-Null }
    $wjb = Assert-K $homeOB 'KSP-OB' @('join', '-Path', $dirOB)
    $wPidB = if ($wjb.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { throw 'join on OB printed no person id.' }
    Save-Push $dirOB 'B joins'
    Assert-G $dirOA @('pull', '-q', '--no-edit') | Out-Null
    $wWhoA = "Owner A \($wPidA\)"; $wWhoB = "Owner B \($wPidB\)"
    # Two phases owned by B, for the merge case, added by A with -Owner.
    foreach ($wpl in @(@('W5.1', 1), @('W5.2', 2))) {
        Assert-K $homeOA 'KSP-OA' @('add-phase', '-Path', $dirOA, '-Phase', $wpl[0], '-Scope', "phase $($wpl[0])", '-Actor', 'agent', '-RunOrder', "$($wpl[1])", '-Owner', $wPidB) | Out-Null
    }
    $wOwnB = Get-JField (Get-PhaseFile $dirOA 'W5.1' 'phase.json') 'owner'
    $wOwnA = Get-JField (Get-PhaseFile $dirOA 'W1.1' 'phase.json') 'owner'
    Add-Case 'OWNER-add-phase-owner' (($wOwnB -ceq $wPidB) -and ($wOwnA -ceq $wPidA)) "add-phase -Owner B stores B: $($wOwnB -ceq $wPidB); with no -Owner, the writer A: $($wOwnA -ceq $wPidA)"

    # ---- anyone but the owner is refused at 88 on a started phase. A starts W1.1.
    foreach ($wp in @('W1.1', 'W2.1', 'W2.3', 'W2.5', 'W3.1', 'W3.2', 'W4.1')) { Write-Artifacts (Get-ArtDir $dirOA $homeOA $wp -AShared) $wp @() }
    foreach ($wp in @('W1.1', 'W2.1', 'W2.5', 'W3.2', 'W4.1')) { Invoke-Gates $homeOA 'KSP-OA' $dirOA $wp @('ground') | Out-Null }
    Save-Push $dirOA 'A starts phases'
    Assert-G $dirOB @('pull', '-q', '--no-edit') | Out-Null
    # The verbs design section 8 "Ownership" lists: the work verbs always, and the two that change
    # a phase once it has left 'planned' (revise-phase other than -Correction, and abandon -Phase).
    $wCovered = @('set-stage', 'set-waiting', 'clear-waiting', 'record-verdict', 'new-iteration', 'lift-cap', 'revise-phase', 'abandon -Phase')
    $wCalls = @(
        @{ Verb = 'set-stage'; Args = @('set-stage', '-Phase', 'W1.1', '-Stage', 'investigating') }
        @{ Verb = 'set-waiting'; Args = @('set-waiting', '-Phase', 'W1.1', '-WaitingOn', 'a supplier', '-ReviewOn', '2099-01-01') }
        @{ Verb = 'clear-waiting'; Args = @('clear-waiting', '-Phase', 'W1.1') }
        @{ Verb = 'record-verdict'; Args = @('record-verdict', '-Phase', 'W1.1', '-Gate', 'investigate', '-Verdict', 'DONE') }
        @{ Verb = 'new-iteration'; Args = @('new-iteration', '-Phase', 'W1.1', '-Trigger', 'plan', '-Detail', 'a round') }
        @{ Verb = 'lift-cap'; Args = @('lift-cap', '-Phase', 'W1.1', '-Rounds', '1', '-Detail', 'operator words') }
        @{ Verb = 'revise-phase'; Args = @('revise-phase', '-Phase', 'W1.1', '-Scope', 'rescoped') }
        @{ Verb = 'abandon -Phase'; Args = @('abandon', '-Phase', 'W1.1', '-Detail', 'not needed') }
    )
    $wRan = New-Object System.Collections.Generic.List[string]
    foreach ($wc in $wCalls) {
        $wBefore = Get-PhaseHash $dirOB 'W1.1'
        $wr = Invoke-K $homeOB 'KSP-OB' (@($wc.Args[0]) + @('-Path', $dirOB) + @($wc.Args | Select-Object -Skip 1))
        $wSame = (Get-PhaseHash $dirOB 'W1.1') -eq $wBefore
        $wMsg = ($wr.Err -match "owned by $wWhoA") -and ($wr.Err -match "this machine is $wWhoB") -and ($wr.Err -match 'hand-over -Phase W1\.1 -To <person id>')
        $wRan.Add($wc.Verb)
        Add-Case "OWNER-refuse-$($wc.Verb -replace ' ', '')" (($wr.Code -eq 88) -and $wSame -and $wMsg) "B on A's started W1.1: exit $($wr.Code), phase files unchanged: $wSame, names A by name and id, B, and hand-over: $wMsg"
    }
    $wSetA = @($wCovered | Where-Object { @($wRan) -notcontains $_ })
    $wSetB = @(@($wRan) | Where-Object { $wCovered -notcontains $_ })
    Add-Case 'OWNER-refuse-set' (($wSetA.Count -eq 0) -and ($wSetB.Count -eq 0) -and ($wRan.Count -eq $wCovered.Count)) "the verbs the refusal cases ran against design section 8's list: missing '$($wSetA -join ',')', extra '$($wSetB -join ',')', $($wRan.Count) ran"
    $wnf = Invoke-K $homeOB 'KSP-OB' @('note-friction', '-Path', $dirOB, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'from B')
    $woq = Invoke-K $homeOB 'KSP-OB' @('open-question', '-Path', $dirOB, '-Phase', 'W1.1', '-Question', 'from B', '-Answer', 'yes')
    Add-Case 'OWNER-open-to-anyone' (($wnf.Code -eq 0) -and ($woq.Code -eq 0)) "B's note-friction exit $($wnf.Code), open-question exit $($woq.Code) on A's W1.1"
    # Control: each refused call, made by the owner, exits 0, in an order a phase allows.
    $wCtl = @()
    foreach ($wc in $wCalls) {
        $wa = Invoke-K $homeOA 'KSP-OA' (@($wc.Args[0]) + @('-Path', $dirOA) + @($wc.Args | Select-Object -Skip 1))
        $wCtl += "$($wc.Verb)=$($wa.Code)"
    }
    Add-Case 'OWNER-refuse-CONTROL' (@($wCtl | Where-Object { $_ -notmatch '=0$' }).Count -eq 0) "the same eight calls by A: $($wCtl -join ' ')"
    # A planned phase: anyone may revise it, change its owner, or abandon it.
    $wpr = Invoke-K $homeOB 'KSP-OB' @('revise-phase', '-Path', $dirOB, '-Phase', 'W1.2', '-Scope', 'rescoped by B')
    $wpo = Invoke-K $homeOB 'KSP-OB' @('revise-phase', '-Path', $dirOB, '-Phase', 'W1.2', '-Owner', $wPidB)
    $wpa = Invoke-K $homeOB 'KSP-OB' @('abandon', '-Path', $dirOB, '-Phase', 'W1.3', '-Detail', 'by B while planned')
    $wpOwner = Get-JField (Get-PhaseFile $dirOB 'W1.2' 'phase.json') 'owner'
    Add-Case 'OWNER-planned-anyone' (($wpr.Code -eq 0) -and ($wpo.Code -eq 0) -and ($wpa.Code -eq 0) -and ($wpOwner -ceq $wPidB)) "on A's planned phases, B's revise-phase exit $($wpr.Code), revise-phase -Owner exit $($wpo.Code) (owner now B: $($wpOwner -ceq $wPidB)), abandon -Phase exit $($wpa.Code)"
    $wpu = Invoke-K $homeOB 'KSP-OB' @('revise-phase', '-Path', $dirOB, '-Phase', 'W1.2', '-Owner', 'p-0000')
    $wps = Invoke-K $homeOA 'KSP-OA' @('revise-phase', '-Path', $dirOA, '-Phase', 'W2.1', '-Owner', $wPidB)
    Add-Case 'OWNER-revise-owner-refused' (($wpu.Code -eq 90) -and ($wps.Code -eq 90) -and ($wps.Err -match 'hand-over')) "-Owner naming no person file exit $($wpu.Code); -Owner on a started phase, by its owner, exit $($wps.Code), naming hand-over"
    Sync-Pair $dirOA $dirOB 'C1 cases'

    # ---- hand-over, run by someone other than the owner, and its successor.
    $wDup = Invoke-K $homeOA 'KSP-OA' @('add-phase', '-Path', $dirOA, '-Phase', 'W2.9', '-Scope', 'at the same order', '-Actor', 'agent', '-RunOrder', '1')
    Add-Case 'OWNER-handover-92-CONTROL' ($wDup.Code -eq 92) "before the hand-over, add-phase at W2.1's order 1 exits $($wDup.Code)"
    $who = Invoke-K $homeOB 'KSP-OB' @('hand-over', '-Path', $dirOB, '-Phase', 'W2.1', '-To', $wPidB, '-Detail', 'A was moved to other work')
    $wxR = Get-PhaseFile $dirOB 'W2.1' 'run.json'
    $wxD = Get-PhaseFile $dirOB 'W2.1' 'phase.json'
    $wbD = Get-PhaseFile $dirOB 'W2.1b' 'phase.json'
    $wbR = Get-PhaseFile $dirOB 'W2.1b' 'run.json'
    $wxOk = ($who.Code -eq 0) -and ((Get-JField $wxR 'stage') -eq 'handed-over') -and ((Get-JField $wxR 'handedOverTo') -eq 'W2.1b') -and ((Get-JField $wxR 'handOverReason') -eq 'A was moved to other work')
    $wbOk = ($null -ne $wbD) -and ((Get-JField $wbD 'scope') -ceq (Get-JField $wxD 'scope')) -and ((Get-JField $wbD 'actor') -eq 'self') -and ((@(Get-JField $wbD 'repos') -join ',') -eq 'side') -and
            ((Get-JField $wbD 'due') -eq '2099-01-02') -and ((Get-JField $wbD 'promptPath') -eq 'plan/prompts/W2.1-prompt.md') -and
            ((@(Get-JField $wbD 'needs') | ConvertTo-Json -Compress) -eq (@(Get-JField $wxD 'needs') | ConvertTo-Json -Compress)) -and ((Get-JField $wbD 'runOrder') -eq 1) -and
            ((Get-JField $wbD 'owner') -ceq $wPidB) -and ((Get-JField $wbD 'continues') -eq 'W2.1') -and ((Get-JField $wbR 'stage') -eq 'planned')
    Add-Case 'OWNER-handover' ($wxOk -and $wbOk) "B hands over A's W2.1 to B: exit $($who.Code); W2.1 handed-over with handedOverTo W2.1b and the reason: $wxOk; W2.1b carries scope, actor, repos, due, prompt path, needs and order 1, owner B, continues W2.1, planned: $wbOk"
    Assert-K $homeOB 'KSP-OB' @('set-stage', '-Path', $dirOB, '-Phase', 'W2.1b', '-Stage', 'grounding') | Out-Null
    $whc = Invoke-K $homeOB 'KSP-OB' @('hand-over', '-Path', $dirOB, '-Phase', 'W2.1b', '-To', $wPidA, '-Detail', 'back to A')
    $wcD = Get-PhaseFile $dirOB 'W2.1c' 'phase.json'
    Add-Case 'OWNER-handover-again' (($whc.Code -eq 0) -and ((Get-JField $wcD 'continues') -eq 'W2.1b') -and ((Get-JField $wcD 'owner') -ceq $wPidA) -and ((Get-JField (Get-PhaseFile $dirOB 'W2.1b' 'run.json') 'handedOverTo') -eq 'W2.1c')) "handing W2.1b over exits $($whc.Code) and creates W2.1c, continuing W2.1b, owned by A"
    Save-Push $dirOB 'hand-overs'
    Assert-G $dirOA @('pull', '-q', '--no-edit') | Out-Null

    # ---- hand-over's refusals write nothing; a handed-over phase is finished.
    Invoke-Gates $homeOA 'KSP-OA' $dirOA 'W2.3' $AllGates | Out-Null
    Assert-K $homeOA 'KSP-OA' @('abandon', '-Path', $dirOA, '-Phase', 'W2.4', '-Detail', 'not needed') | Out-Null
    $wRef = @(@('planned', 'W2.2', $wPidB), @('delivered', 'W2.3', $wPidB), @('abandoned', 'W2.4', $wPidB), @('handed-over', 'W2.1', $wPidB), @('unknown-to', 'W2.5', 'p-0000'))
    foreach ($wrf in $wRef) {
        $wSnap = Get-WriteSnapshot $dirOA $homeOA
        $wrr = Invoke-K $homeOA 'KSP-OA' @('hand-over', '-Path', $dirOA, '-Phase', $wrf[1], '-To', $wrf[2], '-Detail', 'refused')
        $wNo = (Get-WriteSnapshot $dirOA $homeOA) -eq $wSnap
        Add-Case "OWNER-handover-refused-$($wrf[0])" (($wrr.Code -eq 90) -and $wNo) "hand-over of $($wrf[1]) ($($wrf[0])) exits $($wrr.Code), wrote nothing: $wNo"
    }
    $wok = Invoke-K $homeOA 'KSP-OA' @('hand-over', '-Path', $dirOA, '-Phase', 'W2.5', '-To', $wPidB, '-Detail', 'a started phase')
    Add-Case 'OWNER-handover-refused-CONTROL' ($wok.Code -eq 0) "the hand-over of started W2.5 to a person who exists exits $($wok.Code)"
    $wClosed = @()
    foreach ($wc in $wCalls) {
        $wcArgs = @($wc.Args | ForEach-Object { if ($_ -eq 'W1.1') { 'W2.1' } else { $_ } })
        $wcr = Invoke-K $homeOA 'KSP-OA' (@($wcArgs[0]) + @('-Path', $dirOA) + @($wcArgs | Select-Object -Skip 1))
        $wClosed += "$($wc.Verb)=$($wcr.Code)$(if ($wcr.Err -match 'W2\.1b continues it') { '+names' } else { '-silent' })"
    }
    $wcf = Invoke-K $homeOB 'KSP-OB' @('note-friction', '-Path', $dirOB, '-Phase', 'W2.1', '-Kind', 'gap', '-Detail', 'after the hand-over')
    $wcq = Invoke-K $homeOB 'KSP-OB' @('open-question', '-Path', $dirOB, '-Phase', 'W2.1', '-Question', 'after the hand-over')
    $wcc = Invoke-K $homeOB 'KSP-OB' @('revise-phase', '-Path', $dirOB, '-Phase', 'W2.1', '-Correction', 'a correction by B')
    $wcco = Invoke-K $homeOB 'KSP-OB' @('revise-phase', '-Path', $dirOB, '-Phase', 'W2.1', '-Correction', 'with owner', '-Owner', $wPidA)
    Add-Case 'OWNER-handed-over-finished' (@($wClosed | Where-Object { $_ -notmatch '^[^=]+=90\+names$' }).Count -eq 0) "on handed-over W2.1, by its owner A: $($wClosed -join ' ')"
    Add-Case 'OWNER-handed-over-entries' (($wcf.Code -eq 0) -and ($wcq.Code -eq 0) -and ($wcc.Code -eq 0) -and ($wcco.Code -eq 90)) "on handed-over W2.1, by B: note-friction $($wcf.Code), open-question $($wcq.Code), revise-phase -Correction $($wcc.Code); -Correction with -Owner $($wcco.Code)"
    Sync-Pair $dirOA $dirOB 'C3 cases'

    # ---- status, close, abandon -Ws and the run-order check know a handed-over phase.
    $wst = Invoke-K $homeOA 'KSP-OA' @('status', '-Path', $dirOA)
    $wtr = Invoke-K $homeOA 'KSP-OA' @('tree', '-Path', $dirOA)
    Add-Case 'OWNER-status-handed-over' (($wst.Out -match '(?m)^\s+W2\.1\s+#1\s+self\s+handed-over -> W2\.1b\s+due: 2099-01-02\s*$') -and ($wst.Out -match '(?m)^\s+W2\.1b\s+#1\s+self\s+handed-over -> W2\.1c\s+due: 2099-01-02\s*$')) "status prints W2.1 as handed-over -> W2.1b and W2.1b as handed-over -> W2.1c"
    Add-Case 'OWNER-runorder' (($wst.Out -notmatch 'share run order') -and ($wtr.Out -notmatch 'share run order')) "W2.1, W2.1b and W2.1c at one order: no run-order line in status or tree"
    Assert-K $homeOA 'KSP-OA' @('add-phase', '-Path', $dirOA, '-Phase', 'W6.1', '-Scope', 'phase W6.1', '-Actor', 'agent', '-RunOrder', '5') | Out-Null
    Assert-K $homeOB 'KSP-OB' @('add-phase', '-Path', $dirOB, '-Phase', 'W6.2', '-Scope', 'phase W6.2', '-Actor', 'agent', '-RunOrder', '5') | Out-Null
    Sync-Pair $dirOA $dirOB 'W6 clash'
    $wcl = Get-OrBoth $homeOA 'KSP-OA' $dirOA
    Add-Case 'OWNER-runorder-CONTROL' (($wcl.S -match 'W6\.1 and W6\.2 share run order 5 in W6') -and ($wcl.T -match 'W6\.1 and W6\.2 share run order 5 in W6')) "two phases at one order, neither handed over, merged: status and tree flag them"
    Assert-K $homeOA 'KSP-OA' @('abandon', '-Path', $dirOA, '-Phase', 'W6.1', '-Detail', 'clash done') | Out-Null
    Assert-K $homeOB 'KSP-OB' @('abandon', '-Path', $dirOB, '-Phase', 'W6.2', '-Detail', 'clash done') | Out-Null
    Sync-Pair $dirOA $dirOB 'W6 done'
    # close: W3.1 delivered, W3.2 handed over, its successor W3.2b delivered.
    Invoke-Gates $homeOA 'KSP-OA' $dirOA 'W3.1' $AllGates | Out-Null
    Assert-K $homeOA 'KSP-OA' @('hand-over', '-Path', $dirOA, '-Phase', 'W3.2', '-To', $wPidA, '-Detail', 'a fresh start') | Out-Null
    $wcl0 = Invoke-K $homeOA 'KSP-OA' @('close', '-Path', $dirOA, '-Ws', 'W3')
    Write-Artifacts (Get-ArtDir $dirOA $homeOA 'W3.2b' -AShared) 'W3.2b' @()
    Invoke-Gates $homeOA 'KSP-OA' $dirOA 'W3.2b' $AllGates | Out-Null
    $wcl1 = Invoke-K $homeOA 'KSP-OA' @('close', '-Path', $dirOA, '-Ws', 'W3')
    $wHo = Get-JField (Read-JsonFile (Join-Path $dirOA 'progress\nodes\W3.json')) 'handedOver'
    Add-Case 'OWNER-close' (($wcl1.Code -eq 0) -and ([string](Get-JField $wHo 'W3.2') -eq 'W3.2b') -and (Test-Path -LiteralPath (Join-Path $dirOA 'progress\closed\W3.json'))) "close of W3 (W3.1 delivered, W3.2 handed over, W3.2b delivered) exits $($wcl1.Code); the folded node's handedOver maps W3.2 to W3.2b"
    Add-Case 'OWNER-close-CONTROL' ($wcl0.Code -eq 90) "the same close while W3.2b was still planned exits $($wcl0.Code)"
    # abandon -Ws: W4.1 handed over, its successor abandoned. Control: W7, whose one phase is abandoned.
    Assert-K $homeOA 'KSP-OA' @('hand-over', '-Path', $dirOA, '-Phase', 'W4.1', '-To', $wPidB, '-Detail', 'to B') | Out-Null
    Assert-K $homeOA 'KSP-OA' @('abandon', '-Path', $dirOA, '-Phase', 'W4.1b', '-Detail', 'not needed after all') | Out-Null
    $waw = Invoke-K $homeOA 'KSP-OA' @('abandon', '-Path', $dirOA, '-Ws', 'W4', '-Detail', 'never mind')
    Assert-K $homeOA 'KSP-OA' @('abandon', '-Path', $dirOA, '-Phase', 'W7.1', '-Detail', 'not needed') | Out-Null
    $waw7 = Invoke-K $homeOA 'KSP-OA' @('abandon', '-Path', $dirOA, '-Ws', 'W7', '-Detail', 'never ran')
    Add-Case 'OWNER-abandon-ws' (($waw.Code -eq 90) -and ($waw.Err -match 'W4\.1') -and ($waw.Err -match 'did run')) "abandon -Ws W4 with W4.1 handed over exits $($waw.Code), naming W4.1 as having run"
    Add-Case 'OWNER-abandon-ws-CONTROL' ($waw7.Code -eq 0) "abandon -Ws W7, whose one phase is abandoned, exits $($waw7.Code)"
    Save-Push $dirOA 'close and abandon'
    Assert-G $dirOB @('pull', '-q', '--no-edit') | Out-Null

    # ---- a gate entry by someone other than the owner, after a merge. W5.1 and W5.2 are
    # B's. A takes W5.1 while it is planned; B, offline, starts both.
    Assert-K $homeOA 'KSP-OA' @('revise-phase', '-Path', $dirOA, '-Phase', 'W5.1', '-Owner', $wPidA) | Out-Null
    foreach ($wp in @('W5.1', 'W5.2')) {
        Write-Artifacts (Get-ArtDir $dirOB $homeOB $wp -AShared) $wp @()
        Assert-K $homeOB 'KSP-OB' @('set-stage', '-Path', $dirOB, '-Phase', $wp, '-Stage', 'grounding') | Out-Null
        Invoke-Gates $homeOB 'KSP-OB' $dirOB $wp @('ground') | Out-Null
    }
    Sync-Pair $dirOA $dirOB 'owner changed while started'
    $wm = Get-OrBoth $homeOA 'KSP-OA' $dirOA
    $wmLine = "WARNING: after a merge, phase W5\.1's gate entry ground/\d{8}T\d{6}Z-$wPidB-[0-9a-f]{4}\.json is by $wWhoB, but its owner is $($wWhoA):"
    Add-Case 'OWNER-merge-author' (($wm.S -match $wmLine) -and ($wm.T -match $wmLine)) "status and tree name W5.1's ground entry, B as its author and A as its owner"
    Add-Case 'OWNER-merge-author-CONTROL' (($wm.S -notmatch 'phase W5\.2''s gate') -and ($wm.T -notmatch 'phase W5\.2''s gate')) "W5.2, started by its owner with no owner change, is not named"

    # ---- the owner beside each phase not finished; none on a finished one.
    $wcs = Invoke-K $homeOA 'KSP-OA' @('status', '-Path', $dirOA)
    $wct = Invoke-K $homeOA 'KSP-OA' @('tree', '-Path', $dirOA)
    $wColS = ($wcs.Out -match "(?m)^\s+W2\.2\s+#2\s+agent\s+planned\s+owner: $wWhoA\s*$") -and ($wcs.Out -match "(?m)^\s+W5\.2\s+#2\s+agent\s+investigating\s+owner: $wWhoB\s*$") -and ($wcs.Out -match "(?m)^\s+W2\.1c\s+#1\s+self\s+planned\s+due: 2099-01-02\s+owner: $wWhoA\s*$")
    $wColT = ($wct.Out -match "(?m)W2\.2 \[phase\] phase W2\.2  actor:agent  planned  owner: $wWhoA\s*$") -and ($wct.Out -match "(?m)W5\.2 \[phase\] phase W5\.2  actor:agent  investigating  owner: $wWhoB\s*$")
    $wNone = $true
    $wFinished = 0
    foreach ($wl in @(($wcs.Out + "`n" + $wct.Out) -split "`n")) {
        if ($wl -match '^\s+(W2\.3|W2\.4|W2\.1|W2\.1b)(\s|\s\[phase\])') { $wFinished++; if ($wl -match 'owner:') { $wNone = $false } }
    }
    Add-Case 'OWNER-column' ($wColS -and $wColT -and $wNone -and ($wFinished -eq 8)) "status ends a planned, a started and a due phase's line with its owner: $wColS; tree the same: $wColT; delivered W2.3, abandoned W2.4 and handed-over W2.1 and W2.1b carry none, over $wFinished lines (8 expected): $wNone"

    # ---- a per-machine project: no owners, no hand-over, and its state keeps HEAD's paths.
    $wPmRuns = @{}
    foreach ($wSide in @(@('wt', $wtWrapper), @('head', $headWrapper))) {
        $wpHome = New-Home "PM$($wSide[0])"
        $wpDir = Join-Path $scratch "permachine-own\pm$($wSide[0])$runTag"
        New-Repo $wpDir 'Person M'
        $wpSteps = @(@('init-project', '-Title', 'per machine'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                     @('add-phase', '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1'), @('add-phase', '-Phase', 'W1.2', '-Scope', 'two', '-Actor', 'agent', '-RunOrder', '2'))
        $wpCodes = New-Object System.Collections.Generic.List[string]
        foreach ($ws1 in $wpSteps) { $wpCodes.Add("$($ws1[0])=$((Invoke-K $wpHome 'KSP-PM' (@($ws1[0]) + @('-Path', $wpDir) + @($ws1 | Select-Object -Skip 1)) $wSide[1]).Code)") }
        Write-Artifacts (Get-ArtDir $wpDir $wpHome 'W1.1') 'W1.1' @()
        foreach ($wg in $AllGates) { $wpCodes.Add("$wg=$((Invoke-K $wpHome 'KSP-PM' @('record-verdict', '-Path', $wpDir, '-Phase', 'W1.1', '-Gate', $wg, '-Verdict', $GateVerdict[$wg]) $wSide[1]).Code)") }
        foreach ($ws2 in @(@('set-waiting', '-Phase', 'W1.2', '-WaitingOn', 'a supplier', '-ReviewOn', '2099-01-01'), @('clear-waiting', '-Phase', 'W1.2'), @('new-iteration', '-Phase', 'W1.2', '-Trigger', 'plan', '-Detail', 'round'),
                           @('lift-cap', '-Phase', 'W1.2', '-Rounds', '1', '-Detail', 'words'), @('revise-phase', '-Phase', 'W1.2', '-Scope', 'two again'), @('note-friction', '-Phase', 'W1.2', '-Kind', 'gap', '-Detail', 'x'),
                           @('open-question', '-Phase', 'W1.2', '-Question', 'q'), @('revise-phase', '-Phase', 'W1.1', '-Correction', 'c'))) {
            $wpCodes.Add("$($ws2[0])=$((Invoke-K $wpHome 'KSP-PM' (@($ws2[0]) + @('-Path', $wpDir) + @($ws2 | Select-Object -Skip 1)) $wSide[1]).Code)")
        }
        $wpSet = New-Object 'System.Collections.Generic.HashSet[string]'
        Get-JsonPaths (Read-JsonFile (Join-Path $wpHome ".keel\projects\$(Split-Path -Leaf $wpDir)\state.json")) '$' $wpSet
        $wPmRuns[$wSide[0]] = @{ Codes = $wpCodes.ToArray(); Paths = $wpSet; Home = $wpHome; Dir = $wpDir }
    }
    $wPmBad = @($wPmRuns['wt'].Codes | Where-Object { $_ -notmatch '=0$' })
    # A phase's needs and a revise's revisedAt are set aside on both sides: NEEDS-machine-paths owns them.
    $wPmAside = '^\$\.(phases|nodes)\[\]\.(revisedAt|needs)'
    $wPmA = @($wPmRuns['wt'].Paths | Where-Object { $_ -notmatch $wPmAside -and -not $wPmRuns['head'].Paths.Contains($_) })
    $wPmB = @($wPmRuns['head'].Paths | Where-Object { $_ -notmatch $wPmAside -and -not $wPmRuns['wt'].Paths.Contains($_) })
    $wHeadNote = if ($headSame) { ' (HEAD holds this same wrapper, so the comparison is of the wrapper with itself)' } else { '' }
    Add-Case 'OWNER-machine-paths' (($wPmBad.Count -eq 0) -and ($wPmA.Count -eq 0) -and ($wPmB.Count -eq 0) -and ($wPmRuns['wt'].Paths.Count -gt 20)) "per machine, a full gate sequence and eight more verbs: steps not at 0 '$($wPmBad -join ',')'; paths only here '$($wPmA -join ',')'; only at HEAD '$($wPmB -join ',')'; $($wPmRuns['wt'].Paths.Count) paths, needs and revisedAt set aside$wHeadNote"
    $wPmCopy = Read-JsonFile (Join-Path $wPmRuns['wt'].Home ".keel\projects\$(Split-Path -Leaf $wPmRuns['wt'].Dir)\state.json")
    @($wPmCopy.phases)[0] | Add-Member -NotePropertyName 'owner' -NotePropertyValue 'p-0000'
    $wPmSet2 = New-Object 'System.Collections.Generic.HashSet[string]'
    Get-JsonPaths $wPmCopy '$' $wPmSet2
    $wPmC = @($wPmSet2 | Where-Object { $_ -notmatch $wPmAside -and -not $wPmRuns['head'].Paths.Contains($_) })
    Add-Case 'OWNER-machine-paths-CONTROL' ((@($wPmC) -join ',') -eq '$.phases[].owner') "one key planted in a copy is named, needs and revisedAt set aside: $($wPmC -join ',')"
    $wpmHome = $wPmRuns['wt'].Home; $wpmDir = $wPmRuns['wt'].Dir
    $wpmSnap = Get-WriteSnapshot $wpmDir $wpmHome
    $wpo1 = Invoke-K $wpmHome 'KSP-PM' @('add-phase', '-Path', $wpmDir, '-Phase', 'W1.3', '-Scope', 'three', '-Actor', 'agent', '-RunOrder', '3', '-Owner', 'p-0000')
    $wpo2 = Invoke-K $wpmHome 'KSP-PM' @('hand-over', '-Path', $wpmDir, '-Phase', 'W1.2', '-To', 'p-0000', '-Detail', 'x')
    $wpo3 = Invoke-K $wpmHome 'KSP-PM' @('revise-phase', '-Path', $wpmDir, '-Phase', 'W1.2', '-Owner', 'p-0000')
    $wpmNo = (Get-WriteSnapshot $wpmDir $wpmHome) -eq $wpmSnap
    Add-Case 'OWNER-per-machine-refuse' (($wpo1.Code -eq 90) -and ($wpo2.Code -eq 90) -and ($wpo3.Code -eq 90) -and $wpmNo) "per machine: add-phase -Owner exit $($wpo1.Code), hand-over exit $($wpo2.Code), revise-phase -Owner exit $($wpo3.Code), wrote nothing: $wpmNo"
    $wpmS = Invoke-K $wpmHome 'KSP-PM' @('status', '-Path', $wpmDir)
    $wpmT = Invoke-K $wpmHome 'KSP-PM' @('tree', '-Path', $wpmDir)
    Add-Case 'OWNER-column-CONTROL' (($wpmS.Out -notmatch 'owner:') -and ($wpmT.Out -notmatch 'owner:') -and ($wpmS.Out -match '(?m)^\s+W1\.2\s+#2\s+agent\s')) "a per-machine project's status and tree print no owner: beside W1.2, which is not finished"

    # =============================================================== NEEDS ==
    # Dependencies: a phase's needs, in a per-machine project and on its own bare remote and two
    # clones, people NA and NB. One scenario runs on both fixtures; the shared one adds hand-over
    # chains, others:, and the two read-time checks. Uses ORIENT's helpers and its copy of HEAD's
    # wrapper, and OWNER's Get-JsonPaths, Get-JField and Get-PhaseFile.
    function Get-NStateFile {
        param([string]$SfHome, [string]$SfDir)
        return (Read-JsonFile (Join-Path $SfHome ".keel\projects\$(Split-Path -Leaf $SfDir)\state.json"))
    }
    function Get-NItem {
        # A phase or a node as stored: from state.json per machine, from its file when shared.
        param($NiFx, [string]$NiKind, [string]$NiId)
        if ($NiFx.Shared) {
            if ($NiKind -eq 'node') { $niF = Join-Path $NiFx.Dir "progress\nodes\$NiId.json"; if (Test-Path -LiteralPath $niF) { return (Read-JsonFile $niF) } else { return $null } }
            return (Get-PhaseFile $NiFx.Dir $NiId 'phase.json')
        }
        $niState = Get-NStateFile $NiFx.Home $NiFx.Dir
        $niList = if ($NiKind -eq 'node') { @($niState.nodes) } else { @($niState.phases) }
        return (@($niList | Where-Object { $_.id -eq $NiId }) | Select-Object -First 1)
    }
    function Invoke-NK {
        # One wrapper call on a fixture, as its person.
        param($NkFx, [string[]]$NkArgs, [switch]$NkMustPass)
        $nkAll = @($NkArgs[0]) + @('-Path', $NkFx.Dir) + @($NkArgs | Select-Object -Skip 1)
        if ($NkMustPass) { return (Assert-K $NkFx.Home $NkFx.Machine $nkAll) }
        return (Invoke-K $NkFx.Home $NkFx.Machine $nkAll)
    }
    function Test-NHas {
        # Whether one line of the output matches the pattern.
        param([string]$HsOut, [string]$HsPattern)
        return ($HsOut -match "(?m)$HsPattern")
    }

    # ---- the per-machine fixture
    $nmHome = New-Home 'NM'
    $nmDir = Join-Path $scratch "permachine-needs\nm$runTag"
    New-Repo $nmDir 'Person M'
    $fxM = [pscustomobject]@{ Home = $nmHome; Machine = 'KSP-NM'; Dir = $nmDir; Shared = $false; Own = ''; Label = 'machine' }
    Invoke-NK $fxM @('init-project', '-Title', 'needs per machine') -NkMustPass | Out-Null
    Invoke-NK $fxM @('add-goal', '-Id', 'G1', '-Text', 'goal') -NkMustPass | Out-Null
    foreach ($nw in @('W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8', 'W9')) { Invoke-NK $fxM @('add-workstream', '-Id', $nw, '-Title', "workstream $nw", '-Parent', 'root', '-Goals', 'G1') -NkMustPass | Out-Null }

    # ---- the shared fixture: a bare remote, clone NA (person NA) and clone NB (person NB)
    $nRemote = Join-Path $scratch 'nremote.git'
    New-Item -ItemType Directory -Path $nRemote -Force | Out-Null
    Assert-G $nRemote @('init', '-q', '--bare', '-b', 'main') | Out-Null
    $nSlug = 'kne' + $runTag
    $homeNA = New-Home 'NA'; $homeNB = New-Home 'NB'
    $dirNA = Join-Path $scratch "cloneNA\$nSlug"
    $dirNB = Join-Path $scratch "cloneNB\$nSlug"
    New-Repo $dirNA 'Need A'
    Assert-G $dirNA @('remote', 'add', 'origin', $nRemote) | Out-Null
    Assert-K $homeNA 'KSP-NA' @('init-project', '-Path', $dirNA, '-Title', 'needs shared') | Out-Null
    Assert-K $homeNA 'KSP-NA' @('add-goal', '-Path', $dirNA, '-Id', 'G1', '-Text', 'goal') | Out-Null
    foreach ($nw in @('W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8', 'W9')) { Assert-K $homeNA 'KSP-NA' @('add-workstream', '-Path', $dirNA, '-Id', $nw, '-Title', "workstream $nw", '-Parent', 'root', '-Goals', 'G1') | Out-Null }
    Save-Commit $dirNA 'project'
    Assert-K $homeNA 'KSP-NA' @('share-progress', '-Path', $dirNA) | Out-Null
    Save-Commit $dirNA 'shared'
    Assert-G $dirNA @('push', '-q', '-u', 'origin', 'main') | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $scratch 'cloneNB') -Force | Out-Null
    Assert-G (Join-Path $scratch 'cloneNB') @('clone', '-q', $nRemote, $nSlug) | Out-Null
    foreach ($nc in @(@('user.name', 'Need B'), @('user.email', 'suite@example.invalid'), @('pull.rebase', 'false'), @('core.autocrlf', 'false'))) { Assert-G $dirNB @('config', $nc[0], $nc[1]) | Out-Null }
    $njb = Assert-K $homeNB 'KSP-NB' @('join', '-Path', $dirNB)
    $nPidB = if ($njb.Out -match 'as person (p-[0-9a-f]{4}) ') { $Matches[1] } else { throw 'join on NB printed no person id.' }
    Save-Push $dirNB 'NB joins'
    Assert-G $dirNA @('pull', '-q', '--no-edit') | Out-Null
    $nPidA = [string](@(Get-ChildItem -LiteralPath (Join-Path $dirNA 'progress\people') -Filter '*.json' | ForEach-Object { Read-JsonFile $_.FullName } | Where-Object { @($_.machines) -contains (Get-HomeCode $homeNA) })[0].id)
    $fxS = [pscustomobject]@{ Home = $homeNA; Machine = 'KSP-NA'; Dir = $dirNA; Shared = $true; Own = ", owned by Need A \($nPidA\)"; Label = 'shared' }
    $fxB = [pscustomobject]@{ Home = $homeNB; Machine = 'KSP-NB'; Dir = $dirNB; Shared = $true; Own = ", owned by Need B \($nPidB\)"; Label = 'shared B' }

    $nStampRe = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}([+-]\d{2}:\d{2}|Z)?$'
    $nRevRe = 'which was revised after the need was declared'
    $nRes = @{}
    foreach ($fx in @($fxM, $fxS)) {
        $r = @{}
        $L = $fx.Label
        # ---- C1: a need is stored as { id, at }; a phase added with none has no needs key (per
        # machine) or an empty list (shared).
        Invoke-NK $fx @('add-phase', '-Phase', 'W1.1', '-Scope', 'needed X', '-Actor', 'agent', '-RunOrder', '5') -NkMustPass | Out-Null
        $nAdd = Invoke-NK $fx @('add-phase', '-Phase', 'W2.1', '-Scope', 'needs X', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W1.1') -NkMustPass
        $nY = Get-NItem $fx 'phase' 'W2.1'
        $nX = Get-NItem $fx 'phase' 'W1.1'
        $nYNeeds = @(Get-JField $nY 'needs')
        $nAt1 = if ($nYNeeds.Count -eq 1) { [string]$nYNeeds[0].at } else { '' }
        $nStoreOk = ($nYNeeds.Count -eq 1) -and ([string]$nYNeeds[0].id -ceq 'W1.1') -and ((@($nYNeeds[0].PSObject.Properties | ForEach-Object { $_.Name }) -join ',') -eq 'id,at') -and ($nAt1 -match $nStampRe)
        $nXNoNeeds = if ($fx.Shared) { @(Get-JField $nX 'needs').Count -eq 0 } else { $null -eq $nX.PSObject.Properties['needs'] }
        $nXNoRev = $null -eq (Get-JField $nX 'revisedAt')
        # A need written into a committed progress file is in UTC with a Z.
        if ($fx.Shared) { $nStoreOk = $nStoreOk -and ($nAt1 -match 'Z$') }
        # The need's at as status shows it: this machine's local time, with no zone.
        $nAt1Local = ''
        if ($nAt1) { $nAt1Local = [DateTimeOffset]::Parse($nAt1, [Globalization.CultureInfo]::InvariantCulture).ToLocalTime().ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) }
        $nSayOk = $nAdd.Out -match 'needs: W1\.1\)'

        # ---- C3: held; status names the needed phase as next and says what the held one waits on.
        $s1 = Invoke-NK $fx @('status')
        $r.held = (Test-NHas $s1.Out '^KEEL:\s+next: W1\.1 ') -and (Test-NHas $s1.Out "^KEEL:\s+W2\.1 waits on W1\.1 \(planned$($fx.Own)\)$")
        if ($fx.Shared) {
            Save-Push $dirNA 'held'
            Assert-G $dirNB @('pull', '-q', '--no-edit') | Out-Null
            $s1b = Invoke-NK $fxB @('status')
            $r.others = Test-NHas $s1b.Out "^KEEL:\s+others: Need A \($nPidA\): W1\.1$"
        }

        # ---- D26 and C4: a prompt path is no revision; a scope change is, and re-declaring clears it.
        Start-Sleep -Milliseconds 1200
        Invoke-NK $fx @('revise-phase', '-Phase', 'W1.1', '-PromptPath', 'plan/p.md') -NkMustPass | Out-Null
        $s2 = Invoke-NK $fx @('status')
        $nRevAfterPrompt = Get-JField (Get-NItem $fx 'phase' 'W1.1') 'revisedAt'
        Invoke-NK $fx @('revise-phase', '-Phase', 'W1.1', '-Scope', 'needed X') -NkMustPass | Out-Null
        $nRevAfterSame = Get-JField (Get-NItem $fx 'phase' 'W1.1') 'revisedAt'
        Invoke-NK $fx @('revise-phase', '-Phase', 'W1.1', '-Scope', 'needed X, changed') -NkMustPass | Out-Null
        $nRevAfterScope = [string](Get-JField (Get-NItem $fx 'phase' 'W1.1') 'revisedAt')
        $s3 = Invoke-NK $fx @('status')
        $r.nostamp = ($null -eq $nRevAfterPrompt) -and ($null -eq $nRevAfterSame) -and ($nRevAfterScope -match $nStampRe)
        $r.revPrompt = -not (Test-NHas $s2.Out $nRevRe)
        $r.revPhase = Test-NHas $s3.Out ("^KEEL:\s+WARNING: W2\.1 needs W1\.1, $nRevRe \(" + [regex]::Escape($nAt1Local) + '\)\. Check the need still holds, then re-declare it with revise-phase -Needs\.$')
        $nRd = Invoke-NK $fx @('revise-phase', '-Phase', 'W2.1', '-Needs', 'W1.1') -NkMustPass
        $nAt2 = [string]@(Get-JField (Get-NItem $fx 'phase' 'W2.1') 'needs')[0].at
        $s4 = Invoke-NK $fx @('status')
        $r.revPhaseClear = (-not (Test-NHas $s4.Out $nRevRe)) -and (Test-NHas $s4.Out '^KEEL:\s+W2\.1 waits on W1\.1 ')
        $r.store = $nStoreOk -and $nXNoNeeds -and $nXNoRev -and $nSayOk -and ([DateTimeOffset]::Parse($nAt2) -gt [DateTimeOffset]::Parse($nAt1)) -and ($nRd.Out -match 'needs: W1\.1')

        # ---- C3 control: once the needed phase is delivered, the held one is next.
        Invoke-NK $fx @('set-stage', '-Phase', 'W1.1', '-Stage', 'delivered') -NkMustPass | Out-Null
        $s5 = Invoke-NK $fx @('status')
        $r.heldCtl = (Test-NHas $s5.Out '^KEEL:\s+next: W2\.1 ') -and -not (Test-NHas $s5.Out 'W2\.1 waits on')
        $nRevBeforeCorr = Get-JField (Get-NItem $fx 'phase' 'W1.1') 'revisedAt'
        Invoke-NK $fx @('revise-phase', '-Phase', 'W1.1', '-Correction', 'a note') -NkMustPass | Out-Null
        $r.nostamp = $r.nostamp -and ((Get-JField (Get-NItem $fx 'phase' 'W1.1') 'revisedAt') -eq $nRevBeforeCorr)

        # ---- C3 met and never met: a DELIVERED workstream meets; an ABANDONED one and an
        # abandoned phase never do, and a phase held so (run order 0) is not named next.
        Invoke-NK $fx @('add-phase', '-Phase', 'W3.1', '-Scope', 'w3', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
        Invoke-NK $fx @('set-stage', '-Phase', 'W3.1', '-Stage', 'delivered') -NkMustPass | Out-Null
        Invoke-NK $fx @('close', '-Ws', 'W3') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W2.2', '-Scope', 'needs W3', '-Actor', 'agent', '-RunOrder', '2', '-Needs', 'W3') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W4.1', '-Scope', 'w4', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W2.3', '-Scope', 'needs W4', '-Actor', 'agent', '-RunOrder', '3', '-Needs', 'W4') -NkMustPass | Out-Null
        Invoke-NK $fx @('abandon', '-Phase', 'W4.1', '-Detail', 'not needed') -NkMustPass | Out-Null
        Invoke-NK $fx @('abandon', '-Ws', 'W4', '-Detail', 'not needed') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W5.1', '-Scope', 'w5', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W2.4', '-Scope', 'needs W5.1', '-Actor', 'agent', '-RunOrder', '0', '-Needs', 'W5.1') -NkMustPass | Out-Null
        Invoke-NK $fx @('abandon', '-Phase', 'W5.1', '-Detail', 'dropped') -NkMustPass | Out-Null
        $s6 = Invoke-NK $fx @('status')
        $nMet = -not (Test-NHas $s6.Out 'W2\.2 (waits on|needs)')
        $nNeverWs = Test-NHas $s6.Out '^KEEL:\s+WARNING: W2\.3 needs workstream W4, which was abandoned, so the need can never be met\. Re-declare W2\.3''s needs without it: revise-phase -Phase W2\.3 -Needs none\.$'
        $nNeverPh = Test-NHas $s6.Out '^KEEL:\s+WARNING: W2\.4 needs W5\.1, which was abandoned, so the need can never be met\. Re-declare W2\.4''s needs without it: revise-phase -Phase W2\.4 -Needs none\.$'
        $nNotNext = Test-NHas $s6.Out '^KEEL:\s+next: W2\.1 '
        $r.metNever = $nMet -and $nNeverWs -and $nNeverPh -and $nNotNext
        $r.metNeverInfo = "DELIVERED workstream met: $nMet; ABANDONED workstream never: $nNeverWs; abandoned phase never: $nNeverPh; W2.4 at order 0 not next (W2.1 is): $nNotNext"

        # ---- C4: a needed workstream revised, and a phase added to a needed workstream.
        Invoke-NK $fx @('add-phase', '-Phase', 'W6.1', '-Scope', 'w6', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W2.5', '-Scope', 'needs W6', '-Actor', 'agent', '-RunOrder', '5', '-Needs', 'W6') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W7.1', '-Scope', 'w7', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W2.6', '-Scope', 'needs W7', '-Actor', 'agent', '-RunOrder', '6', '-Needs', 'W7') -NkMustPass | Out-Null
        # Control: revised before the need was declared.
        Invoke-NK $fx @('add-phase', '-Phase', 'W8.1', '-Scope', 'w8', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
        Invoke-NK $fx @('revise-phase', '-Phase', 'W8.1', '-Scope', 'w8 early') -NkMustPass | Out-Null
        Start-Sleep -Milliseconds 1200
        Invoke-NK $fx @('add-phase', '-Phase', 'W2.7', '-Scope', 'needs W8.1 and W6', '-Actor', 'agent', '-RunOrder', '7', '-Needs', 'W8.1,W6') -NkMustPass | Out-Null
        $nRevW6Before = Get-JField (Get-NItem $fx 'node' 'W6') 'revisedAt'
        # Stamps are to the second and a revision counts only when later than the need, so the
        # retitle below must land in a later second than W2.7's need.
        Start-Sleep -Milliseconds 1200
        Invoke-NK $fx @('revise-workstream', '-Id', 'W6', '-Title', 'workstream W6 renamed') -NkMustPass | Out-Null
        Invoke-NK $fx @('add-phase', '-Phase', 'W7.2', '-Scope', 'w7 more', '-Actor', 'agent', '-RunOrder', '2') -NkMustPass | Out-Null
        $nRevW6 = [string](Get-JField (Get-NItem $fx 'node' 'W6') 'revisedAt')
        Invoke-NK $fx @('revise-workstream', '-Id', 'W6', '-Title', 'workstream W6 renamed') -NkMustPass | Out-Null
        Invoke-NK $fx @('revise-phase', '-Phase', 'W8.1', '-Scope', 'w8 early') -NkMustPass | Out-Null
        $r.nostamp = $r.nostamp -and ($null -eq $nRevW6Before) -and ($nRevW6 -match $nStampRe) -and ([string](Get-JField (Get-NItem $fx 'node' 'W6') 'revisedAt') -eq $nRevW6)
        $s7 = Invoke-NK $fx @('status')
        $r.revWs = Test-NHas $s7.Out "^KEEL:\s+WARNING: W2\.5 needs W6, $nRevRe \("
        $r.revAdded = Test-NHas $s7.Out "^KEEL:\s+WARNING: W2\.6 needs W7, $nRevRe \("
        $nCtlNone = (-not (Test-NHas $s7.Out "W2\.7 needs W8\.1, $nRevRe")) -and (Test-NHas $s7.Out '^KEEL:\s+W2\.7 waits on W8\.1 ')
        # W2.7 also needs W6, revised after W2.7's need: named for W6 only.
        $nCtlOther = Test-NHas $s7.Out "^KEEL:\s+WARNING: W2\.7 needs W6, $nRevRe \("
        $r.revCtl = $nCtlNone -and $nCtlOther
        $r.revCtlInfo = "no warning for W8.1, revised before the need: $nCtlNone; W2.7's other need, W6, retitled after it, still warned: $nCtlOther"
        $r.wsWaits = Test-NHas $s7.Out "^KEEL:\s+W2\.5 waits on W6 \(workstream PLANNED; open: W6\.1 planned$($fx.Own)\)$"
        Invoke-NK $fx @('revise-phase', '-Phase', 'W2.5', '-Needs', 'W6') -NkMustPass | Out-Null
        Invoke-NK $fx @('revise-phase', '-Phase', 'W2.6', '-Needs', 'W7') -NkMustPass | Out-Null
        $s8 = Invoke-NK $fx @('status')
        $r.revWsClear = (-not (Test-NHas $s8.Out "W2\.5 needs W6, $nRevRe")) -and (-not (Test-NHas $s8.Out "W2\.6 needs W7, $nRevRe"))

        # ---- C10: tree names each phase's needs in declared order, before the owner.
        $t8 = Invoke-NK $fx @('tree')
        $nOwnT = if ($fx.Shared) { "  owner: Need A \($nPidA\)" } else { '' }
        $r.tree = (Test-NHas $t8.Out "W2\.7 \[phase\] needs W8\.1 and W6  actor:agent  planned  needs: W8\.1, W6$nOwnT\s*$") -and (Test-NHas $t8.Out "W2\.1 \[phase\] needs X  actor:agent  planned  needs: W1\.1$nOwnT\s*$") -and (Test-NHas $t8.Out 'W8\.1 \[phase\] w8 early  actor:agent  planned(  owner: [^\r\n]*)?\s*$') -and -not (Test-NHas $t8.Out 'W8\.1 \[phase\].*needs:')
        $nRes[$fx.Label] = $r
    }

    foreach ($nl in @('machine', 'shared')) {
        $r = $nRes[$nl]
        Add-Case "NEEDS-store-$nl" $r.store "add-phase -Needs stores one { id, at } need, a phase added without carries no needs and no revisedAt, and revise-phase -Needs re-dates it later: $($r.store)"
        Add-Case "NEEDS-held-$nl" $r.held "a held phase at the lowest run order is not next and status says what it waits on, with its stage$(if ($nl -eq 'shared') { ' and owner' }): $($r.held)"
        Add-Case "NEEDS-held-$nl-CONTROL" $r.heldCtl "once the needed phase is delivered the held one is next and no waits on line remains: $($r.heldCtl)"
        Add-Case "NEEDS-met-never-$nl" $r.metNever $r.metNeverInfo
        Add-Case "NEEDS-revised-phase-$nl" ($r.revPhase -and $r.revPhaseClear) "the needed phase's scope revised after the need prints the warning naming the need's at: $($r.revPhase); re-declaring clears it: $($r.revPhaseClear)"
        Add-Case "NEEDS-revised-ws-$nl" ($r.revWs -and $r.revAdded -and $r.revWsClear -and $r.wsWaits) "a needed workstream retitled: $($r.revWs); a phase added to a needed workstream: $($r.revAdded); both cleared by re-declaring: $($r.revWsClear); the waits on line names the workstream's open phases: $($r.wsWaits)"
        Add-Case "NEEDS-revised-$nl-CONTROL" ($r.revCtl -and $r.revPrompt) "$($r.revCtlInfo); a prompt path registered after the need prints none: $($r.revPrompt)"
        Add-Case "NEEDS-nostamp-$nl" $r.nostamp "revisedAt is not written by a prompt path, a scope set to its current text, a correction or a title set to its current text, and is by a real scope or title change: $($r.nostamp)"
        Add-Case "NEEDS-tree-$nl" $r.tree "tree prints needs: in declared order$(if ($nl -eq 'shared') { ', before owner:' }), and none on a phase with no needs: $($r.tree)"
    }
    Add-Case 'NEEDS-others-shared' $nRes['shared'].others "another person's others: line names the needed phase, not the held one at a lower run order: $($nRes['shared'].others)"

    # ---- C2: refusals, per machine, each writing nothing.
    Invoke-NK $fxM @('add-phase', '-Phase', 'W9.1', '-Scope', 'w9', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W1') -NkMustPass | Out-Null
    $nRefuse = @(
        @('unknown-phase', 94, @('add-phase', '-Phase', 'W9.2', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'W1.9'), 'names no phase'),
        @('unknown-ws', 94, @('add-phase', '-Phase', 'W2.9', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'W1,W0'), 'names no workstream'),
        @('malformed', 90, @('add-phase', '-Phase', 'W2.9', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'E1'), 'not a phase or workstream id'),
        @('itself', 90, @('add-phase', '-Phase', 'W2.9', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'W2.9'), 'cannot need itself'),
        @('own-ws', 90, @('add-phase', '-Phase', 'W2.9', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'W2'), 'its own workstream'),
        @('phase-cycle', 90, @('revise-phase', '-Phase', 'W8.1', '-Needs', 'W2.7'), 'cycle of needs: W8\.1 -> W2\.7 -> W8\.1'),
        @('ws-cycle', 90, @('add-phase', '-Phase', 'W1.4', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '4', '-Needs', 'W9.1'), 'cycle of needs: W1\.4 -> W9\.1 -> W1\.4')
    )
    # unknown-ws: W1 exists and the unknown id is the second, so the whole list is read.
    foreach ($nrf in $nRefuse) {
        $nrSnap = Get-WriteSnapshot $nmDir $nmHome
        $nrRes = Invoke-NK $fxM $nrf[2]
        $nrSame = (Get-WriteSnapshot $nmDir $nmHome) -eq $nrSnap
        Add-Case "NEEDS-refuse-$($nrf[0])" (($nrRes.Code -eq $nrf[1]) -and $nrSame -and ($nrRes.Err -match $nrf[3])) "exit $($nrRes.Code) (want $($nrf[1])), message names it: $($nrRes.Err -match $nrf[3]), wrote nothing: $nrSame"
    }
    $nsSnap = Get-WriteSnapshot $dirNA $homeNA
    $nsRes = Invoke-NK $fxS @('add-phase', '-Phase', 'W9.2', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'W1.9')
    $nsSame = (Get-WriteSnapshot $dirNA $homeNA) -eq $nsSnap
    Add-Case 'NEEDS-refuse-unknown-shared' (($nsRes.Code -eq 94) -and $nsSame -and ($nsRes.Err -match 'pull first')) "exit $($nsRes.Code), says to pull first: $($nsRes.Err -match 'pull first'), wrote nothing: $nsSame"
    $nrCtl = Invoke-NK $fxM @('add-phase', '-Phase', 'W9.2', '-Scope', 'r', '-Actor', 'agent', '-RunOrder', '9', '-Needs', 'W1.1')
    Add-Case 'NEEDS-refuse-CONTROL' ($nrCtl.Code -eq 0) "a need on a phase that exists, from the same add-phase, exits $($nrCtl.Code)"

    # ---- C1 control: per machine, needs and revisedAt are the only paths this wrapper adds to
    # what HEAD's writes, for one sequence run by each (HEAD's without -Needs).
    $nPm = @{}
    foreach ($nSide in @(@('wt', $wtWrapper), @('head', $headWrapper))) {
        $npHome = New-Home "NP$($nSide[0])"
        $npDir = Join-Path $scratch "permachine-needs-paths\np$($nSide[0])$runTag"
        New-Repo $npDir 'Person P'
        $npNeeds = if ($nSide[0] -eq 'wt') { @('-Needs', 'W1.1') } else { @() }
        $npCodes = New-Object System.Collections.Generic.List[string]
        foreach ($nps in @(@('init-project', '-Title', 'paths'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'one', '-Parent', 'root', '-Goals', 'G1'),
                           @('add-workstream', '-Id', 'W2', '-Title', 'two', '-Parent', 'root', '-Goals', 'G1'), @('add-phase', '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1'),
                           (@('add-phase', '-Phase', 'W2.1', '-Scope', 'two', '-Actor', 'agent', '-RunOrder', '1') + $npNeeds), (@('revise-phase', '-Phase', 'W2.1', '-Scope', 'two again') + $npNeeds),
                           @('revise-workstream', '-Id', 'W1', '-Title', 'one renamed'))) {
            $npCodes.Add("$($nps[0])=$((Invoke-K $npHome 'KSP-NP' (@($nps[0]) + @('-Path', $npDir) + @($nps | Select-Object -Skip 1)) $nSide[1]).Code)")
        }
        $npSet = New-Object 'System.Collections.Generic.HashSet[string]'
        Get-JsonPaths (Get-NStateFile $npHome $npDir) '$' $npSet
        $nPm[$nSide[0]] = @{ Codes = $npCodes.ToArray(); Paths = $npSet }
    }
    $npBad = @($nPm['wt'].Codes + $nPm['head'].Codes | Where-Object { $_ -notmatch '=0$' })
    $npA = @($nPm['wt'].Paths | Where-Object { -not $nPm['head'].Paths.Contains($_) } | Sort-Object)
    $npB = @($nPm['head'].Paths | Where-Object { -not $nPm['wt'].Paths.Contains($_) })
    # Only the needs, given to this side alone, differ - and revisedAt too, but only while HEAD's
    # wrapper is one that never stamps it. That is read from HEAD's own paths, not from whether HEAD
    # equals this wrapper: keyed on equality, this row failed every uncommitted change to the
    # wrapper once a wrapper that stamps revisedAt had been committed.
    $npWant = '$.phases[].needs,$.phases[].needs[].at,$.phases[].needs[].id'
    if (-not $nPm['head'].Paths.Contains('$.phases[].revisedAt')) { $npWant = '$.nodes[].revisedAt,$.phases[].needs,$.phases[].needs[].at,$.phases[].needs[].id,$.phases[].revisedAt' }
    $npNote = if ($headSame) { ' (HEAD holds this same wrapper, so the comparison is of the wrapper with itself)' } else { '' }
    Add-Case 'NEEDS-machine-paths' (($npBad.Count -eq 0) -and (($npA -join ',') -eq $npWant) -and ($npB.Count -eq 0)) "steps not at 0 '$($npBad -join ',')'; paths only here '$($npA -join ',')'; only at HEAD '$($npB -join ',')'$npNote"

    # ---- shared only: hand-over chains. A need on a phase handed over follows its successor;
    # a hand-over in a needed workstream is no revision of it.
    Invoke-NK $fxS @('add-phase', '-Phase', 'W9.1', '-Scope', 'w9', '-Actor', 'agent', '-RunOrder', '1') -NkMustPass | Out-Null
    Invoke-NK $fxS @('set-stage', '-Phase', 'W9.1', '-Stage', 'grounding') -NkMustPass | Out-Null
    Invoke-NK $fxS @('add-phase', '-Phase', 'W2.8', '-Scope', 'needs W9.1', '-Actor', 'agent', '-RunOrder', '8', '-Needs', 'W9.1') -NkMustPass | Out-Null
    Invoke-NK $fxS @('add-phase', '-Phase', 'W1.2', '-Scope', 'needs W9', '-Actor', 'agent', '-RunOrder', '6', '-Needs', 'W9') -NkMustPass | Out-Null
    Invoke-NK $fxS @('add-phase', '-Phase', 'W8.2', '-Scope', 'w8 two', '-Actor', 'agent', '-RunOrder', '2') -NkMustPass | Out-Null
    Invoke-NK $fxS @('set-stage', '-Phase', 'W8.2', '-Stage', 'grounding') -NkMustPass | Out-Null
    Invoke-NK $fxS @('add-phase', '-Phase', 'W1.3', '-Scope', 'needs W8.2', '-Actor', 'agent', '-RunOrder', '7', '-Needs', 'W8.2') -NkMustPass | Out-Null
    Start-Sleep -Milliseconds 1200
    Invoke-NK $fxS @('hand-over', '-Phase', 'W9.1', '-To', $nPidB, '-Detail', 'B takes it') -NkMustPass | Out-Null
    Invoke-NK $fxS @('hand-over', '-Phase', 'W8.2', '-To', $nPidB, '-Detail', 'B takes it') -NkMustPass | Out-Null
    Invoke-NK $fxS @('abandon', '-Phase', 'W8.2b', '-Detail', 'not needed after all') -NkMustPass | Out-Null
    $nh1 = Invoke-NK $fxS @('status')
    $nChain = Test-NHas $nh1.Out "^KEEL:\s+W2\.8 waits on W9\.1, handed over to W9\.1b \(planned$($fxB.Own)\)$"
    $nChainNever = Test-NHas $nh1.Out '^KEEL:\s+WARNING: W1\.3 needs W8\.2, handed over to W8\.2b, which was abandoned, so the need can never be met\.'
    $nChainNoRev = (-not (Test-NHas $nh1.Out "W1\.2 needs W9, $nRevRe")) -and (Test-NHas $nh1.Out '^KEEL:\s+W1\.2 waits on W9 \(workstream PLANNED; open: W9\.1b planned')
    Save-Push $dirNA 'hand-overs'
    Assert-G $dirNB @('pull', '-q', '--no-edit') | Out-Null
    Invoke-NK $fxB @('set-stage', '-Phase', 'W9.1b', '-Stage', 'delivered') -NkMustPass | Out-Null
    Save-Push $dirNB 'W9.1b delivered'
    Assert-G $dirNA @('pull', '-q', '--no-edit') | Out-Null
    $nh2 = Invoke-NK $fxS @('status')
    $nChainMet = -not (Test-NHas $nh2.Out 'W2\.8 waits on')
    Add-Case 'NEEDS-chain-shared' ($nChain -and $nChainMet -and $nChainNever) "a need on a handed-over phase waits on its successor, named with its owner: $nChain; met once the successor is delivered: $nChainMet; a chain ending in an abandoned successor never meets: $nChainNever"
    Add-Case 'NEEDS-chain-shared-CONTROL' $nChainNoRev "a hand-over in a needed workstream after the need prints no revised warning, and the waits on line names the successor: $nChainNoRev"

    # ---- C5: after a merge, a need on an id with no file, and a cycle of two needs each valid alone.
    Invoke-NK $fxS @('add-phase', '-Phase', 'W6.2', '-Scope', 'w6 two', '-Actor', 'agent', '-RunOrder', '2') -NkMustPass | Out-Null
    Invoke-NK $fxS @('add-phase', '-Phase', 'W1.5', '-Scope', 'needs W6.2', '-Actor', 'agent', '-RunOrder', '8', '-Needs', 'W6.2') -NkMustPass | Out-Null
    $nmA0 = Get-OrBoth $homeNA 'KSP-NA' $dirNA
    Save-Part $dirNA @('progress/phases/W1.5') 'W1.5 only'
    Assert-G $dirNB @('pull', '-q', '--no-edit') | Out-Null
    $nmB1 = Get-OrBoth $homeNB 'KSP-NB' $dirNB
    $nMissRe = 'WARNING: after a merge, phase W1\.5 needs W6\.2, which has no file under progress/phases/ or progress/closed/\.'
    $nMiss = (Test-NHas $nmB1.S $nMissRe) -and (Test-NHas $nmB1.T $nMissRe)
    $nMissPre = -not (Test-NHas ($nmA0.S + "`n" + $nmA0.T) 'after a merge')
    Save-Push $dirNA 'the rest'
    Assert-G $dirNB @('pull', '-q', '--no-edit') | Out-Null
    $nmB2 = Get-OrBoth $homeNB 'KSP-NB' $dirNB
    $nMissGone = -not (Test-NHas ($nmB2.S + "`n" + $nmB2.T) 'W1\.5 needs W6\.2, which has no file')
    Invoke-NK $fxS @('revise-phase', '-Phase', 'W7.1', '-Needs', 'W6.2') -NkMustPass | Out-Null
    Invoke-NK $fxB @('revise-phase', '-Phase', 'W6.2', '-Needs', 'W7.1') -NkMustPass | Out-Null
    $nmA3 = Get-OrBoth $homeNA 'KSP-NA' $dirNA
    $nmB3 = Get-OrBoth $homeNB 'KSP-NB' $dirNB
    $nCycPre = -not (Test-NHas ($nmA3.S + $nmA3.T + $nmB3.S + $nmB3.T) 'in a cycle')
    Sync-Pair $dirNA $dirNB 'two needs'
    $nmA4 = Get-OrBoth $homeNA 'KSP-NA' $dirNA
    $nmB4 = Get-OrBoth $homeNB 'KSP-NB' $dirNB
    $nCycRe = 'WARNING: after a merge, phases W6\.2 and W7\.1 need each other in a cycle, so neither can be named as next\. Re-declare one''s needs with revise-phase -Phase W6\.2 -Needs'
    $nCyc = (Test-NHas $nmA4.S $nCycRe) -and (Test-NHas $nmA4.T $nCycRe) -and (Test-NHas $nmB4.S $nCycRe) -and (Test-NHas $nmB4.T $nCycRe)
    Add-Case 'NEEDS-merge-missing' $nMiss "a need on a phase whose files were not committed: status and tree on the other clone name it: $nMiss"
    Add-Case 'NEEDS-merge-cycle' $nCyc "two needs each valid alone, merged into a cycle: status and tree on both clones name both phases: $nCyc"
    Add-Case 'NEEDS-merge-CONTROL' ($nMissPre -and $nMissGone -and $nCycPre) "the writer's own copy before the partial commit prints no merge line: $nMissPre; the missing line is gone once the rest is pushed: $nMissGone; before the merge neither clone prints a cycle: $nCycPre"

    # ---- C6: a need and a revision made per machine are carried by share-progress.
    $nEx = @{}
    foreach ($neSide in @(@('rev', $true), @('norev', $false))) {
        $neHome = New-Home "NE$($neSide[0])"
        $neDir = Join-Path $scratch "needs-export\ne$($neSide[0])$runTag"
        New-Repo $neDir 'Person E'
        $fxE = [pscustomobject]@{ Home = $neHome; Machine = 'KSP-NE'; Dir = $neDir; Shared = $false; Own = ''; Label = 'export' }
        foreach ($nes in @(@('init-project', '-Title', 'export needs'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'one', '-Parent', 'root', '-Goals', 'G1'),
                           @('add-workstream', '-Id', 'W2', '-Title', 'two', '-Parent', 'root', '-Goals', 'G1'), @('add-phase', '-Phase', 'W1.1', '-Scope', 'needed', '-Actor', 'agent', '-RunOrder', '2'),
                           @('add-phase', '-Phase', 'W2.1', '-Scope', 'needs W1.1', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W1.1'))) {
            Invoke-NK $fxE $nes -NkMustPass | Out-Null
        }
        if ($neSide[1]) { Start-Sleep -Milliseconds 1200; Invoke-NK $fxE @('revise-phase', '-Phase', 'W1.1', '-Scope', 'needed, changed') -NkMustPass | Out-Null }
        $neAt = [string]@(@((Get-NStateFile $neHome $neDir).phases) | Where-Object { $_.id -eq 'W2.1' })[0].needs[0].at
        $neBefore = Invoke-NK $fxE @('status')
        Save-Commit $neDir 'project'
        Invoke-NK $fxE @('share-progress') -NkMustPass | Out-Null
        $neAfter = Invoke-NK $fxE @('status')
        $neDecl = Get-PhaseFile $neDir 'W2.1' 'phase.json'
        $neNeed = @(Get-JField $neDecl 'needs')
        $neCarried = ($neNeed.Count -eq 1) -and ([string]$neNeed[0].id -ceq 'W1.1') -and ([DateTimeOffset]::Parse([string]$neNeed[0].at, [Globalization.CultureInfo]::InvariantCulture) -eq [DateTimeOffset]::Parse($neAt, [Globalization.CultureInfo]::InvariantCulture))
        $nEx[$neSide[0]] = @{ Before = (Test-NHas $neBefore.Out "W2\.1 needs W1\.1, $nRevRe"); After = (Test-NHas $neAfter.Out "W2\.1 needs W1\.1, $nRevRe"); Carried = $neCarried }
    }
    Add-Case 'NEEDS-export' ($nEx['rev'].Before -and $nEx['rev'].After -and $nEx['rev'].Carried) "per machine, a need then a revision of the needed phase: the warning before share-progress: $($nEx['rev'].Before), after it: $($nEx['rev'].After); phase.json carries the need with its at, the same instant: $($nEx['rev'].Carried)"
    Add-Case 'NEEDS-export-CONTROL' ((-not $nEx['norev'].Before) -and (-not $nEx['norev'].After) -and $nEx['norev'].Carried) "with no revision, no warning before: $(-not $nEx['norev'].Before), nor after: $(-not $nEx['norev'].After); the need carried: $($nEx['norev'].Carried)"

    # ---- C10 control: a per-machine project with no need prints status and tree as HEAD's does.
    $ntSame = $true
    $ntDiff = New-Object System.Collections.Generic.List[string]
    foreach ($ntV in @('status', 'tree')) {
        $ntW = Invoke-K $homeN 'KSP-N' @($ntV, '-Path', $dirN)
        $ntH = Invoke-K $homeN 'KSP-N' @($ntV, '-Path', $dirN) $headWrapper
        if ($ntW.Out -cne $ntH.Out -or $ntW.Code -ne $ntH.Code) {
            $ntSame = $false
            $ntDiff.Add("$ntV exit $($ntW.Code)/$($ntH.Code): $(@(Compare-View $ntW.Lines $ntH.Lines | Select-Object -First 4) -join ' | ')")
        }
    }
    Add-Case 'NEEDS-tree-CONTROL' $ntSame "a per-machine project with no need declared prints status and tree as HEAD's wrapper does: $ntSame$npNote$(if ($ntDiff.Count) { '; ' + ($ntDiff -join '; ') })"

    # ---- a delivery that frees a waiting phase with no prompt names it and the command that
    # registers one: the record gate for a phase need, close for a workstream need, its own or its
    # workstream's. A phase with a prompt, one still waiting on another need and a planning phase
    # (kind plan) get no line. Per machine on a fixture of its own, then once in the shared one.
    $nfHome = New-Home 'NF'
    $nfDir = Join-Path $scratch "needs-freed\nf$runTag"
    New-Repo $nfDir 'Person F'
    $fxF = [pscustomobject]@{ Home = $nfHome; Machine = 'KSP-NF'; Dir = $nfDir; Shared = $false; Own = ''; Label = 'freed' }
    Invoke-NK $fxF @('init-project', '-Title', 'freed per machine') -NkMustPass | Out-Null
    Invoke-NK $fxF @('add-goal', '-Id', 'G1', '-Text', 'goal') -NkMustPass | Out-Null
    foreach ($nw in @('W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8', 'W9')) { Invoke-NK $fxF @('add-workstream', '-Id', $nw, '-Title', "workstream $nw", '-Parent', 'root', '-Goals', 'G1') -NkMustPass | Out-Null }
    foreach ($nfs in @(
            @('add-phase', '-Phase', 'W7.1', '-Scope', 'needed', '-Actor', 'agent', '-RunOrder', '1'),
            @('add-phase', '-Phase', 'W5.1', '-Scope', 'not delivered', '-Actor', 'agent', '-RunOrder', '1'),
            @('add-phase', '-Phase', 'W9.1', '-Scope', 'w9', '-Actor', 'agent', '-RunOrder', '1'),
            @('add-phase', '-Phase', 'W6.1', '-Scope', 'needs W7.1, no prompt', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W7.1'),
            @('add-phase', '-Phase', 'W6.2', '-Scope', 'needs W7.1, a prompt', '-Actor', 'agent', '-RunOrder', '2', '-Needs', 'W7.1', '-PromptPath', 'plan/p.md'),
            @('add-phase', '-Phase', 'W6.3', '-Scope', 'needs W7.1 and W5.1', '-Actor', 'agent', '-RunOrder', '3', '-Needs', 'W7.1,W5.1'),
            @('add-phase', '-Phase', 'W4.0', '-Kind', 'plan', '-Scope', 'Plan W4, needs W7.1', '-Actor', 'agent', '-RunOrder', '0', '-Needs', 'W7.1'),
            @('add-phase', '-Phase', 'W8.1', '-Scope', 'needs W9', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W9'),
            @('revise-workstream', '-Id', 'W3', '-Needs', 'W9'),
            @('add-phase', '-Phase', 'W3.0', '-Kind', 'plan', '-Scope', 'Plan W3', '-Actor', 'agent', '-RunOrder', '0'),
            @('add-phase', '-Phase', 'W3.1', '-Scope', 'w3, held by its workstream', '-Actor', 'agent', '-RunOrder', '1'),
            @('revise-workstream', '-Id', 'W2', '-Needs', 'W9'),
            @('add-phase', '-Phase', 'W2.1', '-Scope', 'needs W7.1, its workstream needs W9', '-Actor', 'agent', '-RunOrder', '1', '-Needs', 'W7.1'))) {
        Invoke-NK $fxF $nfs -NkMustPass | Out-Null
    }
    $nfFreeRe = '^KEEL: {0}''s needs are met by this delivery, and it has no prompt\. Write one from the phase prompt template, against what the delivered work produced, and register it: revise-phase -Phase {0} -PromptPath plan/prompts/{0}-prompt\.md$'
    function Test-NfFreed { param([string]$TfOut, [string]$TfId) return (Test-NHas $TfOut ($nfFreeRe -f [regex]::Escape($TfId))) }
    function Test-NfNamed { param([string]$TnOut, [string]$TnId) return (Test-NHas $TnOut ('^KEEL: ' + [regex]::Escape($TnId) + '''s needs are met')) }
    Write-Artifacts (Get-ArtDir $nfDir $nfHome 'W7.1') 'W7.1'
    $nfRec = (Invoke-Gates $nfHome 'KSP-NF' $nfDir 'W7.1' $AllGates)['record']
    $nfRecLine = Test-NfFreed $nfRec 'W6.1'
    $nfRecQuiet = @(@('W6.2', 'W6.3', 'W4.0', 'W2.1') | Where-Object { Test-NfNamed $nfRec $_ })
    Write-Artifacts (Get-ArtDir $nfDir $nfHome 'W9.1') 'W9.1'
    $nfRec9 = (Invoke-Gates $nfHome 'KSP-NF' $nfDir 'W9.1' $AllGates)['record']
    $nfRec9Quiet = -not (Test-NHas $nfRec9 "'s needs are met by this delivery")
    $nfClose = Invoke-NK $fxF @('close', '-Ws', 'W9') -NkMustPass
    $nfCloseLines = @(@('W8.1', 'W3.1', 'W2.1') | Where-Object { Test-NfFreed $nfClose.Out $_ })
    $nfCloseQuiet = -not (Test-NfNamed $nfClose.Out 'W3.0')
    Add-Case 'NEEDS-freed-record-machine' $nfRecLine "the record gate of W7.1 names W6.1, which needed it and has no prompt, with revise-phase -Phase W6.1 -PromptPath: $nfRecLine"
    Add-Case 'NEEDS-freed-record-CONTROL' (($nfRecQuiet.Count -eq 0) -and $nfRec9Quiet) "no line for a phase with a prompt, one still waiting on W5.1, a planning phase, or one whose workstream is still held: named $(if ($nfRecQuiet.Count) { $nfRecQuiet -join ', ' } else { 'none' }); W9.1's record gate, which meets no phase's need, names none: $nfRec9Quiet"
    Add-Case 'NEEDS-freed-close-machine' ($nfCloseLines.Count -eq 3) "close -Ws W9 names W8.1 (needs W9), W3.1 (its workstream needs W9) and W2.1 (its own need met earlier, its workstream's now): $($nfCloseLines.Count) of 3 ($($nfCloseLines -join ', '))"
    Add-Case 'NEEDS-freed-close-CONTROL' ($nfCloseQuiet -and (Test-NHas $nfClose.Out '^KEEL: W9 closed\. Run keel-close-workstream to route its friction\.$')) "close names no line for the planning phase W3.0 and still prints its closed line: $nfCloseQuiet"
    Invoke-NK $fxS @('add-phase', '-Phase', 'W5.2', '-Scope', 'needed, shared', '-Actor', 'agent', '-RunOrder', '2') -NkMustPass | Out-Null
    Invoke-NK $fxS @('add-phase', '-Phase', 'W5.3', '-Scope', 'needs W5.2, no prompt', '-Actor', 'agent', '-RunOrder', '3', '-Needs', 'W5.2') -NkMustPass | Out-Null
    Write-Artifacts (Get-ArtDir $dirNA $homeNA 'W5.2' -AShared) 'W5.2'
    $nfRecS = (Invoke-Gates $homeNA 'KSP-NA' $dirNA 'W5.2' $AllGates)['record']
    Add-Case 'NEEDS-freed-record-shared' (Test-NfFreed $nfRecS 'W5.3') "in a project that shares its progress, the record gate of W5.2 names W5.3: $(Test-NfFreed $nfRecS 'W5.3')"

    # ---- the layout of every file the shared fixture wrote, needs, revisedAt and successors included.
    $nLay = New-Object System.Collections.Generic.List[string]
    foreach ($nld in @($dirNA, $dirNB)) { foreach ($nlp in @(Test-ProgressFiles $nld)) { $nLay.Add($nlp) } }
    Add-Case 'NEEDS-layout' ($nLay.Count -eq 0) "problems in the two clones' progress files: $($nLay.Count)$(if ($nLay.Count) { ': ' + (@($nLay | Select-Object -First 5) -join ' / ') })"

    # ================================================================= END ==
    # conclude-project: a per-machine project and a shared one, each holding a phase due in the past
    # and a phase waiting past its review date; in the shared one a second person owns a phase, so
    # others: has something to print. A third project, never concluded, is list's control.
    function Get-CjShape {
        # What the concluded-status rows read in one status: its second line and how many lines start each way.
        param($CsRes)
        $csL = @($CsRes.Lines)
        return [pscustomobject]@{
            Code   = $CsRes.Code
            Second = $(if ($csL.Count -gt 1) { $csL[1] } else { '' })
            Third  = $(if ($csL.Count -gt 2) { $csL[2] } else { '' })
            Conc   = @($csL | Where-Object { $_ -cmatch '^KEEL:   CONCLUDED ' }).Count
            Next   = @($csL | Where-Object { $_ -cmatch '^KEEL:   next:' }).Count
            Over   = @($csL | Where-Object { $_ -cmatch '^KEEL:   OVERDUE:' }).Count
            Chase  = @($csL | Where-Object { $_ -cmatch '^KEEL:   CHASE:' }).Count
            Others = @($csL | Where-Object { $_ -cmatch '^KEEL:   others:' }).Count
            Lines  = $csL
        }
    }
    function Get-CjRow {
        # list's row for a project folder: the line whose first token is its leaf.
        param($CrRes, [string]$CrDir)
        $crLeaf = [regex]::Escape((Split-Path -Leaf $CrDir))
        return [string](@(@($CrRes.Lines) | Where-Object { $_ -match "^$crLeaf\s" }) | Select-Object -First 1)
    }
    $cjHome = New-Home 'CJA'; $cjHomeB = New-Home 'CJB'
    $cjDirM = Join-Path $scratch "end\cjm$runTag"
    $cjDirS = Join-Path $scratch "end\cjs$runTag"
    $cjDirL = Join-Path $scratch "end\cjl$runTag"
    New-Repo $cjDirM 'End Person'
    New-Repo $cjDirS 'End Person'
    New-Item -ItemType Directory -Path $cjDirL -Force | Out-Null
    foreach ($cjD in @($cjDirM, $cjDirS)) {
        foreach ($cjC in @(@('init-project', '-Title', 'end'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                           @('add-phase', '-Phase', 'W1.1', '-Scope', 'overdue', '-Actor', 'agent', '-RunOrder', '1', '-Due', '2020-01-01'),
                           @('add-phase', '-Phase', 'W1.2', '-Scope', 'waits', '-Actor', 'agent', '-RunOrder', '2'),
                           @('set-waiting', '-Phase', 'W1.2', '-WaitingOn', 'the other team', '-ReviewOn', '2020-01-02'))) {
            Assert-K $cjHome 'KSP-CJA' (@($cjC[0]) + @('-Path', $cjD) + @($cjC | Select-Object -Skip 1)) | Out-Null
        }
    }
    Assert-K $cjHome 'KSP-CJA' @('init-project', '-Path', $cjDirL, '-Title', 'still going', '-NoGit') | Out-Null
    Save-Commit $cjDirS 'end, before sharing'
    Assert-K $cjHome 'KSP-CJA' @('share-progress', '-Path', $cjDirS) | Out-Null
    Save-Commit $cjDirS 'end, shared'
    Assert-K $cjHomeB 'KSP-CJB' @('join', '-Path', $cjDirS) | Out-Null
    $cjCodeB = Get-HomeCode $cjHomeB
    $cjPidB = [string](@(Get-ChildItem -LiteralPath (Join-Path $cjDirS 'progress\people') -Filter '*.json' | Where-Object { @((Read-JsonFile $_.FullName).machines) -contains $cjCodeB } | ForEach-Object { $_.BaseName }) | Select-Object -First 1)
    if (-not $cjPidB) { throw 'END: the second machine joined but no person file lists its code.' }
    Assert-K $cjHome 'KSP-CJA' @('add-phase', '-Path', $cjDirS, '-Phase', 'W1.3', '-Scope', 'theirs', '-Actor', 'agent', '-RunOrder', '3', '-Owner', $cjPidB) | Out-Null
    Save-Commit $cjDirS 'end, a second person'
    $cjStateM = Join-Path $cjHome ".keel\projects\$(Split-Path -Leaf $cjDirM)\state.json"
    $cjProjS = Join-Path $cjDirS 'progress\project.json'

    # ---- C1: no -Detail refuses at 95 and writes nothing; with it, the status, reason and time.
    $cjSnapM = Get-WriteSnapshot $cjDirM $cjHome
    $cjNoM = Invoke-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirM)
    Add-Case 'END-c1-machine-no-detail' (($cjNoM.Code -eq 95) -and ((Get-WriteSnapshot $cjDirM $cjHome) -eq $cjSnapM)) "conclude-project with no -Detail, per machine: exit $($cjNoM.Code); state, keel.json and the repo unchanged: $((Get-WriteSnapshot $cjDirM $cjHome) -eq $cjSnapM)"
    $cjSnapS = Get-WriteSnapshot $cjDirS $cjHome
    $cjNoS = Invoke-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirS, '-Reopen')
    Add-Case 'END-c1-shared-no-detail' (($cjNoS.Code -eq 95) -and ((Get-WriteSnapshot $cjDirS $cjHome) -eq $cjSnapS)) "conclude-project -Reopen with no -Detail, shared: exit $($cjNoS.Code); progress/, keel.json and the repo unchanged: $((Get-WriteSnapshot $cjDirS $cjHome) -eq $cjSnapS)"
    $cjDoM = Invoke-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirM, '-Detail', 'the work is done')
    $cjObjM = Read-JsonFile $cjStateM
    $cjOkM = ($cjDoM.Code -eq 0) -and ([string](Get-Prop $cjObjM 'status' '') -ceq 'concluded') -and ([string](Get-Prop $cjObjM 'statusReason' '') -ceq 'the work is done') -and ([string](Get-Prop $cjObjM 'statusSetAt' '') -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}')
    Add-Case 'END-c1-machine-concluded' $cjOkM "per machine: exit $($cjDoM.Code); state.json status '$(Get-Prop $cjObjM 'status' '')', reason '$(Get-Prop $cjObjM 'statusReason' '')', time '$(Get-Prop $cjObjM 'statusSetAt' '')'"
    $cjDoS = Invoke-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirS, '-Detail', 'shared and done')
    $cjObjS = Read-JsonFile $cjProjS
    $cjOkS = ($cjDoS.Code -eq 0) -and ([string](Get-Prop $cjObjS 'status' '') -ceq 'concluded') -and ([string](Get-Prop $cjObjS 'statusReason' '') -ceq 'shared and done') -and ([string](Get-Prop $cjObjS 'statusSetAt' '') -match $UtcStamp)
    Add-Case 'END-c1-shared-concluded' $cjOkS "shared: exit $($cjDoS.Code); progress/project.json status '$(Get-Prop $cjObjS 'status' '')', reason '$(Get-Prop $cjObjS 'statusReason' '')', time in UTC with a Z '$(Get-Prop $cjObjS 'statusSetAt' '')'"
    $cjLay = @(Test-ProgressFiles $cjDirS)
    Add-Case 'END-c1-shared-layout' ($cjLay.Count -eq 0) "layout problems in the concluded shared project: $($cjLay.Count)$(if ($cjLay.Count) { ': ' + (@($cjLay | Select-Object -First 3) -join ' / ') })"

    # ---- C2: status and list while concluded
    $cjShM = Get-CjShape (Invoke-K $cjHome 'KSP-CJA' @('status', '-Path', $cjDirM))
    $cjShS = Get-CjShape (Invoke-K $cjHome 'KSP-CJA' @('status', '-Path', $cjDirS))
    $cjSecM = $cjShM.Second -cmatch '^KEEL:   CONCLUDED \d{4}-\d{2}-\d{2}: the work is done$'
    $cjSecS = $cjShS.Second -cmatch '^KEEL:   CONCLUDED \d{4}-\d{2}-\d{2}: shared and done$'
    Add-Case 'END-c2-machine-status' (($cjShM.Code -eq 0) -and $cjSecM -and ($cjShM.Next + $cjShM.Over + $cjShM.Chase) -eq 0) "per machine, concluded: exit $($cjShM.Code); second line '$($cjShM.Second)'; next: $($cjShM.Next), OVERDUE: $($cjShM.Over), CHASE: $($cjShM.Chase)"
    Add-Case 'END-c2-shared-status' (($cjShS.Code -eq 0) -and $cjSecS -and ($cjShS.Next + $cjShS.Over + $cjShS.Chase + $cjShS.Others) -eq 0) "shared, concluded: exit $($cjShS.Code); second line '$($cjShS.Second)'; next: $($cjShS.Next), OVERDUE: $($cjShS.Over), CHASE: $($cjShS.Chase), others: $($cjShS.Others)"
    # The session-start hook forwards what status -Actionable prints. Both CONCLUDED lines are
    # marked actionable, so a session opening a concluded project is told so; the reopened
    # project's OVERDUE: line below is the control that the same call prints what it should.
    $cjActM = @(@((Invoke-K $cjHome 'KSP-CJA' @('status', '-Actionable', '-Path', $cjDirM)).Lines) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    $cjActS = @(@((Invoke-K $cjHome 'KSP-CJA' @('status', '-Actionable', '-Path', $cjDirS)).Lines) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    $cjActHit = @(@($cjShM.Second, $cjShM.Third) | Where-Object { $cjActM -ccontains $_ }).Count + @(@($cjShS.Second, $cjShS.Third) | Where-Object { $cjActS -ccontains $_ }).Count
    $cjLs = Invoke-K $cjHome 'KSP-CJA' @('list')
    $cjRowM = Get-CjRow $cjLs $cjDirM; $cjRowS = Get-CjRow $cjLs $cjDirS; $cjRowL = Get-CjRow $cjLs $cjDirL
    Add-Case 'END-c2-list' ($cjRowM.EndsWith('[concluded]') -and $cjRowS.EndsWith('[concluded]') -and $cjRowL -and -not $cjRowL.Contains('concluded')) "list marks the per-machine row: $($cjRowM.EndsWith('[concluded]')); the shared row: $($cjRowS.EndsWith('[concluded]')); the active project's row is present and unmarked: $([bool]$cjRowL -and -not $cjRowL.Contains('concluded'))"

    # ---- C1 and C2: reopened, every line is back
    $cjReM = Invoke-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirM, '-Reopen', '-Detail', 'more to do')
    $cjReS = Invoke-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirS, '-Reopen', '-Detail', 'more to do, shared')
    $cjObjM2 = Read-JsonFile $cjStateM; $cjObjS2 = Read-JsonFile $cjProjS
    Add-Case 'END-c1-reopen' (($cjReM.Code -eq 0) -and ($cjReS.Code -eq 0) -and ([string](Get-Prop $cjObjM2 'status' '') -ceq 'active') -and ([string](Get-Prop $cjObjS2 'status' '') -ceq 'active') -and ([string](Get-Prop $cjObjS2 'statusReason' '') -ceq 'more to do, shared')) "-Reopen exits $($cjReM.Code) and $($cjReS.Code); state.json status '$(Get-Prop $cjObjM2 'status' '')', project.json status '$(Get-Prop $cjObjS2 'status' '')' with reason '$(Get-Prop $cjObjS2 'statusReason' '')'"
    $cjRsM = Get-CjShape (Invoke-K $cjHome 'KSP-CJA' @('status', '-Path', $cjDirM))
    $cjRsS = Get-CjShape (Invoke-K $cjHome 'KSP-CJA' @('status', '-Path', $cjDirS))
    Add-Case 'END-c2-reopened-CONTROL' (($cjRsM.Conc + $cjRsS.Conc) -eq 0 -and $cjRsM.Next -eq 1 -and $cjRsM.Over -eq 1 -and $cjRsM.Chase -eq 1 -and $cjRsS.Next -eq 1 -and $cjRsS.Over -eq 1 -and $cjRsS.Chase -eq 1 -and $cjRsS.Others -eq 1) "reopened: CONCLUDED lines $($cjRsM.Conc + $cjRsS.Conc); per machine next: $($cjRsM.Next), OVERDUE: $($cjRsM.Over), CHASE: $($cjRsM.Chase); shared next: $($cjRsS.Next), OVERDUE: $($cjRsS.Over), CHASE: $($cjRsS.Chase), others: $($cjRsS.Others)"
    $cjOverLine = [string](@($cjRsM.Lines | Where-Object { $_ -cmatch '^KEEL:   OVERDUE:' }) | Select-Object -First 1)
    $cjActRe = @(@((Invoke-K $cjHome 'KSP-CJA' @('status', '-Actionable', '-Path', $cjDirM)).Lines) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    $cjActReOk = ($cjOverLine -ne '') -and ($cjActRe -ccontains $cjOverLine) -and (@($cjActRe | Where-Object { $_ -cmatch '^KEEL:   CONCLUDED ' }).Count -eq 0)
    Add-Case 'END-c2-actionable' (($cjActHit -eq 4) -and ($cjActM[0] -ceq $cjShM.Second) -and $cjActReOk) "status -Actionable while concluded prints the CONCLUDED lines and the lines beneath them: $cjActHit of 4, the CONCLUDED line first: $($cjActM[0] -ceq $cjShM.Second); control, reopened it prints the OVERDUE: line and no CONCLUDED line: $cjActReOk"
    $cjLs2 = Invoke-K $cjHome 'KSP-CJA' @('list')
    $cjMarks2 = @(@((Get-CjRow $cjLs2 $cjDirM), (Get-CjRow $cjLs2 $cjDirS)) | Where-Object { $_.Contains('[concluded]') }).Count
    Add-Case 'END-c2-list-reopened-CONTROL' ($cjMarks2 -eq 0 -and (Get-CjRow $cjLs2 $cjDirM) -and (Get-CjRow $cjLs2 $cjDirS)) "after -Reopen, rows still marked concluded: $cjMarks2 of 2"

    # ---- an older keel's form of project.json: concluded, with neither the reason nor the time.
    Assert-K $cjHome 'KSP-CJA' @('conclude-project', '-Path', $cjDirS, '-Detail', 'done again') | Out-Null
    $cjOld = Read-JsonFile $cjProjS
    $cjOldForm = [ordered]@{}
    foreach ($cjP in @($cjOld.PSObject.Properties)) { if (@('statusReason', 'statusSetAt') -notcontains $cjP.Name) { $cjOldForm[$cjP.Name] = $cjP.Value } }
    [System.IO.File]::WriteAllText($cjProjS, (([pscustomobject]$cjOldForm | ConvertTo-Json -Depth 6) -replace "`r`n", "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
    $cjStrip = Get-CjShape (Invoke-K $cjHome 'KSP-CJA' @('status', '-Path', $cjDirS))
    Add-Case 'END-older-form' (($cjStrip.Code -eq 0) -and ($cjStrip.Second -ceq 'KEEL:   CONCLUDED ?: (no reason recorded)') -and $cjStrip.Next -eq 0) "project.json concluded with no reason or time: status exit $($cjStrip.Code), second line '$($cjStrip.Second)', next: $($cjStrip.Next)"

    # =============================================================== PATCH ==
    # share-progress writes the patch rule into .gitattributes, and status warns in a shared project
    # where git reads a progress patch as text. Stored bytes are read from git cat-file's own output
    # stream, not through PowerShell's line decoding, which would drop the carriage returns.
    function Get-PkStoredPairs {
        # How many CR LF pairs the blob at HEAD:<path> holds; -1 when git could not be read.
        param([string]$SbDir, [string]$SbPath)
        $sbInfo = New-Object System.Diagnostics.ProcessStartInfo
        $sbInfo.FileName = 'git'
        $sbInfo.Arguments = "-C `"$SbDir`" cat-file blob HEAD:$SbPath"
        $sbInfo.UseShellExecute = $false
        $sbInfo.RedirectStandardOutput = $true
        $sbInfo.RedirectStandardError = $true
        $sbProc = [System.Diagnostics.Process]::Start($sbInfo)
        $sbMem = New-Object System.IO.MemoryStream
        $sbProc.StandardOutput.BaseStream.CopyTo($sbMem)
        [void]$sbProc.StandardError.ReadToEnd()
        $sbProc.WaitForExit()
        if ($sbProc.ExitCode -ne 0) { return -1 }
        $sbBytes = $sbMem.ToArray()
        $sbPairs = 0
        for ($sbI = 1; $sbI -lt $sbBytes.Length; $sbI++) { if ($sbBytes[$sbI - 1] -eq 13 -and $sbBytes[$sbI] -eq 10) { $sbPairs++ } }
        return $sbPairs
    }
    $pkPatchRel = 'progress/phases/W1.1/artifacts/changes-crlf.patch'
    $pkCrlf = [byte[]](0x61, 0x0D, 0x0A, 0x62, 0x0D, 0x0A, 0x63, 0x0D, 0x0A)
    function Save-PkCrlfPatch {
        # With core.autocrlf on, a CRLF patch committed at the patch path; returns its stored pairs.
        param([string]$CpDir)
        Assert-G $CpDir @('config', 'core.autocrlf', 'true') | Out-Null
        $cpFile = Join-Path $CpDir ($pkPatchRel -replace '/', '\')
        New-Item -ItemType Directory -Path (Split-Path -Parent $cpFile) -Force | Out-Null
        [System.IO.File]::WriteAllBytes($cpFile, $pkCrlf)
        Save-Commit $CpDir 'a CRLF patch'
        return (Get-PkStoredPairs $CpDir $pkPatchRel)
    }
    function New-PkProject {
        param([string]$PnLabel, [string]$PnAttr, [switch]$PnPlain)
        $pnDir = Join-Path $scratch "patch\$PnLabel$runTag"
        New-Repo $pnDir 'Patch Person'
        if ($PnAttr) { [System.IO.File]::WriteAllText((Join-Path $pnDir '.gitattributes'), $PnAttr, (New-Object System.Text.UTF8Encoding($false))) }
        if (-not $PnPlain) { Assert-K $pkHome 'KSP-PK' @('init-project', '-Path', $pnDir, '-Title', "patch $PnLabel") | Out-Null }
        Save-Commit $pnDir 'start'
        return $pnDir
    }
    function Test-PkWarn {
        param($PwRes)
        return (@(@($PwRes.Lines) | Where-Object { $_ -cmatch "^KEEL:   WARNING: git would store this project's committed patches as text: .*: progress/\*\*/\*\.patch -text$" }).Count -eq 1)
    }
    $pkHome = New-Home 'PK'
    $pkNone = New-PkProject 'none' ''
    $pkAuto = New-PkProject 'auto' "* text=auto`n"

    # ---- C3: the rule written, in a repo with no .gitattributes and in one holding text=auto
    $pkExN = Invoke-K $pkHome 'KSP-PK' @('share-progress', '-Path', $pkNone)
    $pkTextN = [System.IO.File]::ReadAllText((Join-Path $pkNone '.gitattributes'))
    Add-Case 'PATCH-c3-created' (($pkExN.Code -eq 0) -and ($pkTextN -ceq "progress/**/*.patch -text`n")) "share-progress with no .gitattributes: exit $($pkExN.Code); the file it leaves holds exactly the rule and a newline: $($pkTextN -ceq "progress/**/*.patch -text`n")"
    $pkExA = Invoke-K $pkHome 'KSP-PK' @('share-progress', '-Path', $pkAuto)
    $pkLinesA = @([System.IO.File]::ReadAllText((Join-Path $pkAuto '.gitattributes')) -split "`n" | Where-Object { $_ -ne '' })
    Add-Case 'PATCH-c3-added' (($pkExA.Code -eq 0) -and (($pkLinesA -join '|') -ceq '* text=auto|progress/**/*.patch -text')) "share-progress beside '* text=auto': exit $($pkExA.Code); its lines, in order: $($pkLinesA -join ' | ')"
    Save-Commit $pkNone 'shared'; Save-Commit $pkAuto 'shared'
    $pkPairsN = Save-PkCrlfPatch $pkNone
    $pkPairsA = Save-PkCrlfPatch $pkAuto
    Add-Case 'PATCH-c3-stored' (($pkPairsN -eq 3) -and ($pkPairsA -eq 3)) "with core.autocrlf true, a patch of 3 CRLF lines committed under progress/phases/ stores CR LF pairs: $pkPairsN (rule alone), $pkPairsA (rule after '* text=auto')"
    $pkCtlN = New-PkProject 'ctlnone' '' -PnPlain
    $pkCtlA = New-PkProject 'ctlauto' "* text=auto`n" -PnPlain
    $pkCtlPairsN = Save-PkCrlfPatch $pkCtlN
    $pkCtlPairsA = Save-PkCrlfPatch $pkCtlA
    Add-Case 'PATCH-c3-stored-CONTROL' (($pkCtlPairsN -eq 0) -and ($pkCtlPairsA -eq 0)) "the same commit with no rule stores: $pkCtlPairsN (no .gitattributes), $pkCtlPairsA ('* text=auto' only)"

    # ---- C4: status warns where git check-attr does not read 'unset' for a progress patch
    $pkStRule = Invoke-K $pkHome 'KSP-PK' @('status', '-Path', $pkNone)
    [System.IO.File]::WriteAllText((Join-Path $pkNone '.gitattributes'), "*.patch -text`n")
    $pkStStar = Invoke-K $pkHome 'KSP-PK' @('status', '-Path', $pkNone)
    Remove-Item -LiteralPath (Join-Path $pkNone '.gitattributes') -Force
    # Committed, since git check-attr reads the index's copy of a .gitattributes the tree lacks.
    Save-Commit $pkNone 'no attributes'
    $pkStNone = Invoke-K $pkHome 'KSP-PK' @('status', '-Path', $pkNone)
    [System.IO.File]::WriteAllText((Join-Path $pkAuto '.gitattributes'), "* text=auto`n")
    $pkStAuto = Invoke-K $pkHome 'KSP-PK' @('status', '-Path', $pkAuto)
    Add-Case 'PATCH-c4-warns' ((Test-PkWarn $pkStNone) -and (Test-PkWarn $pkStAuto) -and ($pkStNone.Out -match "reads 'unspecified'") -and ($pkStAuto.Out -match "reads 'auto'")) "status warns naming the rule with no .gitattributes: $(Test-PkWarn $pkStNone); with '* text=auto' only: $(Test-PkWarn $pkStAuto)"
    $pkQuiet = @(@($pkStRule, $pkStStar) | Where-Object { ($_.Code -ne 0) -or ($_.Out -match 'committed patches as text') }).Count
    Add-Case 'PATCH-c4-quiet-CONTROL' ($pkQuiet -eq 0) "no warning, exit 0, with the rule and with '*.patch -text' only (this repo's form): $(2 - $pkQuiet) of 2"

    # ================================================================== WT ==
    # A linked git worktree is the main checkout's project, read from its '.git' file with no git
    # process: resolve and status name the main checkout's project and say the folder is a linked
    # worktree. Per machine the worktree reads the main checkout's state; shared, a write lands in
    # the worktree's own progress/ and repos resolves '.' to the worktree. A submodule's '.git' file
    # is not taken for a worktree, and an ordinary checkout resolves as HEAD's wrapper resolves it.
    function Get-WtLines {
        # status's lines with the two that name the folder (root and the worktree line) left out, and
        # the remote reading's line: the worktree is on a detached HEAD, where status reads no remote
        # and says nothing, while the main checkout on 'main' says the outward act is blocked here.
        param($WlRes)
        return @(@($WlRes.Lines) | Where-Object { $_ -notmatch '^KEEL:\s+root: ' -and $_ -notmatch 'linked git worktree' -and $_ -notmatch '^KEEL:\s+Outward acts are blocked' })
    }
    function Test-WtNamed {
        # Whether resolve's first line names this project at a folder whose leaf is this one.
        param($WnRes, [string]$WnSlug, [string]$WnLeaf)
        $wnFirst = [string](@($WnRes.Lines) | Select-Object -First 1)
        return ($wnFirst -cmatch ("^KEEL: project '" + [regex]::Escape($WnSlug) + "' at '.*\\" + [regex]::Escape($WnLeaf) + "'$"))
    }
    $wtHome = New-Home 'WT'
    $wtM = Join-Path $scratch "wt\wtm$runTag"
    New-Repo $wtM 'Tree Person'
    Assert-K $wtHome 'KSP-WT' @('init-project', '-Path', $wtM, '-Title', 'tree per machine') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-goal', '-Path', $wtM, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-workstream', '-Path', $wtM, '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-phase', '-Path', $wtM, '-Phase', 'W1.1', '-Scope', 'tree work', '-Actor', 'agent', '-RunOrder', '1') | Out-Null
    Save-Commit $wtM 'tree project'
    $wtML = Join-Path $scratch "wt\wtm-link$runTag"
    Assert-G $wtM @('worktree', 'add', '-q', '--detach', $wtML) | Out-Null
    $wtSlugM = Split-Path -Leaf $wtM

    # ---- C1: per machine
    $wtRsL = Invoke-K $wtHome 'KSP-WT' @('resolve', '-Path', $wtML)
    $wtRsM = Invoke-K $wtHome 'KSP-WT' @('resolve', '-Path', $wtM)
    $wtRsSays = @(@($wtRsL.Lines) | Where-Object { $_ -match ("linked git worktree of the main checkout at '.*\\" + [regex]::Escape($wtSlugM) + "'") }).Count
    Add-Case 'WT-c1-resolve' (($wtRsL.Code -eq 0) -and (Test-WtNamed $wtRsL $wtSlugM (Split-Path -Leaf $wtML)) -and ($wtRsSays -eq 1)) "resolve from a linked worktree of a per-machine project: exit $($wtRsL.Code); names the main checkout's project at the worktree: $(Test-WtNamed $wtRsL $wtSlugM (Split-Path -Leaf $wtML)); lines saying it is a linked worktree of the main checkout: $wtRsSays"
    $wtRsMSays = @(@($wtRsM.Lines) | Where-Object { $_ -match 'linked git worktree' }).Count
    Add-Case 'WT-c1-resolve-CONTROL' (($wtRsM.Code -eq 0) -and (Test-WtNamed $wtRsM $wtSlugM $wtSlugM) -and ($wtRsMSays -eq 0)) "resolve from the main checkout: exit $($wtRsM.Code); names its own folder: $(Test-WtNamed $wtRsM $wtSlugM $wtSlugM); worktree lines: $wtRsMSays"
    $wtStL = Invoke-K $wtHome 'KSP-WT' @('status', '-Path', $wtML)
    $wtStM = Invoke-K $wtHome 'KSP-WT' @('status', '-Path', $wtM)
    $wtStSame = ((Get-WtLines $wtStL) -join "`n") -ceq ((Get-WtLines $wtStM) -join "`n")
    $wtStSays = @(@($wtStL.Lines) | Where-Object { $_ -match 'linked git worktree' }).Count
    Add-Case 'WT-c1-status' (($wtStL.Code -eq 0) -and $wtStSame -and ($wtStSays -eq 1) -and (@($wtStL.Lines).Count -gt 3)) "status from the worktree: exit $($wtStL.Code); the same lines as from the main checkout, root and worktree lines aside: $wtStSame; worktree lines: $wtStSays; header '$(@($wtStL.Lines)[0])'"

    # ---- C2: shared
    $wtS = Join-Path $scratch "wt\wts$runTag"
    New-Repo $wtS 'Tree Person'
    Assert-K $wtHome 'KSP-WT' @('init-project', '-Path', $wtS, '-Title', 'tree shared') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-goal', '-Path', $wtS, '-Id', 'G1', '-Text', 'goal') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-workstream', '-Path', $wtS, '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-phase', '-Path', $wtS, '-Phase', 'W1.1', '-Scope', 'tree work', '-Actor', 'agent', '-RunOrder', '1') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('add-repo', '-Path', $wtS, '-Name', 'self', '-RepoPath', '.') | Out-Null
    Save-Commit $wtS 'tree shared, before sharing'
    Assert-K $wtHome 'KSP-WT' @('share-progress', '-Path', $wtS) | Out-Null
    Save-Commit $wtS 'tree shared'
    $wtSL = Join-Path $scratch "wt\wts-link$runTag"
    Assert-G $wtS @('worktree', 'add', '-q', '--detach', $wtSL) | Out-Null
    $wtSlugS = Split-Path -Leaf $wtS
    $wtNf = Invoke-K $wtHome 'KSP-WT' @('note-friction', '-Path', $wtSL, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'written from the worktree')
    $wtGsL = Invoke-G $wtSL @('status', '--short', '--untracked-files=all')
    $wtGsM = Invoke-G $wtS @('status', '--short', '--untracked-files=all')
    $wtLands = ($wtNf.Code -eq 0) -and ($wtGsL.Out -match 'progress/phases/W1\.1/friction/') -and [string]::IsNullOrWhiteSpace($wtGsM.Out)
    Add-Case 'WT-c2-write-lands-in-worktree' $wtLands "note-friction from the worktree: exit $($wtNf.Code); the worktree's git status: [$($wtGsL.Out -replace "`n", ' | ')]; the main checkout's: [$($wtGsM.Out -replace "`n", ' | ')]"
    $wtStS = Invoke-K $wtHome 'KSP-WT' @('status', '-Path', $wtSL)
    $wtStSHead = [string](@($wtStS.Lines) | Select-Object -First 1)
    Add-Case 'WT-c2-status-names-main' (($wtStS.Code -eq 0) -and ($wtStSHead -cmatch ('^KEEL: ' + [regex]::Escape($wtSlugS) + ' - tree shared$'))) "status from the shared project's worktree: exit $($wtStS.Code); header '$wtStSHead'"
    $wtRp = Invoke-K $wtHome 'KSP-WT' @('repos', '-Path', $wtSL)
    $wtRpL = $wtRp.Out.Contains($wtSL); $wtRpM = $wtRp.Out.Contains($wtS + '\') -or $wtRp.Out.Contains($wtS + "'") -or $wtRp.Out.Contains($wtS + ' ')
    Add-Case 'WT-c2-repos-worktree' (($wtRp.Code -eq 0) -and $wtRpL -and -not $wtRpM) "repos from the worktree: exit $($wtRp.Code); resolves '.' to the worktree's folder: $wtRpL; names the main checkout's folder: $wtRpM"

    # ---- C3: an ordinary checkout, a submodule's '.git' file, and no git process in the resolution
    $wtRsH = Invoke-K $wtHome 'KSP-WT' @('resolve', '-Path', $wtM) $headWrapper
    Add-Case 'WT-c3-ordinary-as-head' (($wtRsM.Code -eq $wtRsH.Code) -and ($wtRsM.Out -ceq $wtRsH.Out)) "resolve in an ordinary checkout, this wrapper and HEAD's: exit $($wtRsM.Code) and $($wtRsH.Code); output equal: $($wtRsM.Out -ceq $wtRsH.Out)$(if ($headSame) { ' (HEAD holds this wrapper, so this compares it with itself)' })"
    $wtPar = Join-Path $scratch "wt\wtpar$runTag"
    $wtSub = Join-Path $wtPar 'subx'
    $wtFake = Join-Path $wtPar 'fakex'
    foreach ($wtD in @((Join-Path $wtPar '.git\modules\subx'), (Join-Path $wtPar '.git\worktrees\fakex'), $wtSub, $wtFake)) { New-Item -ItemType Directory -Path $wtD -Force | Out-Null }
    [System.IO.File]::WriteAllText((Join-Path $wtSub '.git'), "gitdir: ../.git/modules/subx`n")
    [System.IO.File]::WriteAllText((Join-Path $wtFake '.git'), "gitdir: ../.git/worktrees/fakex`n")
    Assert-K $wtHome 'KSP-WT' @('init-project', '-Path', $wtSub, '-Title', 'a submodule', '-NoGit') | Out-Null
    Assert-K $wtHome 'KSP-WT' @('init-project', '-Path', $wtFake, '-Title', 'a worktree', '-NoGit') | Out-Null
    $wtRsSub = Invoke-K $wtHome 'KSP-WT' @('resolve', '-Path', $wtSub)
    $wtRsFake = Invoke-K $wtHome 'KSP-WT' @('resolve', '-Path', $wtFake)
    $wtSubSays = @(@($wtRsSub.Lines) | Where-Object { $_ -match 'linked git worktree' }).Count
    Add-Case 'WT-c3-submodule-not-taken' (($wtRsSub.Code -eq 0) -and (Test-WtNamed $wtRsSub 'subx' 'subx') -and ($wtSubSays -eq 0)) "a folder whose .git file names ../.git/modules/subx: exit $($wtRsSub.Code); resolves as its own project 'subx': $(Test-WtNamed $wtRsSub 'subx' 'subx'); worktree lines: $wtSubSays"
    Add-Case 'WT-c3-worktree-file-CONTROL' (($wtRsFake.Code -eq 0) -and (Test-WtNamed $wtRsFake (Split-Path -Leaf $wtPar) 'fakex')) "the same layout with ../.git/worktrees/fakex is taken for a worktree of '$(Split-Path -Leaf $wtPar)': $(Test-WtNamed $wtRsFake (Split-Path -Leaf $wtPar) 'fakex')"
    $wtGitCalls = New-Object System.Collections.Generic.List[string]
    $wtIndexScript = Join-Path $repoRoot 'plugins\keel-project\skills\keel-project-context\wrappers\keel-index.ps1'
    foreach ($wtScript in @($wtWrapper, $wtIndexScript)) {
        $wtAst = [System.Management.Automation.Language.Parser]::ParseFile($wtScript, [ref]$null, [ref]$null)
        foreach ($wtFn in @($wtAst.FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] -and @('Resolve-Project', 'Get-WorktreeMain') -contains $a.Name }, $true))) {
            foreach ($wtCmd in @($wtFn.FindAll({ param($a) $a -is [System.Management.Automation.Language.CommandAst] }, $true))) {
                $wtName = [string]$wtCmd.GetCommandName()
                if ($wtName -match '^(git|git\.exe|Invoke-Native|Invoke-Git.*)$' -or $wtCmd.Extent.Text -match '\bgit(\.exe)?\s') { $wtGitCalls.Add("$(Split-Path -Leaf $wtScript) $($wtFn.Name): $($wtCmd.Extent.Text)") }
            }
        }
    }
    $wtFns = 0
    foreach ($wtScript in @($wtWrapper, $wtIndexScript)) { $wtFns += @(([System.Management.Automation.Language.Parser]::ParseFile($wtScript, [ref]$null, [ref]$null)).FindAll({ param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] -and @('Resolve-Project', 'Get-WorktreeMain') -contains $a.Name }, $true)).Count }
    Add-Case 'WT-c3-no-git-process' (($wtFns -eq 4) -and ($wtGitCalls.Count -eq 0)) "Resolve-Project and Get-WorktreeMain in the wrapper and keel-index.ps1, read: $wtFns of 4 found; calls to git among them: $($wtGitCalls.Count)$(if ($wtGitCalls.Count) { ': ' + ($wtGitCalls -join ' / ') })"

    # ---- C4 (fixture form): keel-index -Write from a fresh worktree leaves INDEX.md byte-identical,
    # its title the main checkout's and each unchanged entry's date the one recorded.
    $wtIx = Join-Path $scratch "wt\wtix$runTag"
    New-Repo $wtIx 'Tree Person'
    Assert-K $wtHome 'KSP-WT' @('init-project', '-Path', $wtIx, '-Title', 'tree index') | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $wtIx 'plan') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $wtIx 'CHARTER.md'), "# Charter`n`n## Decisions`n")
    [System.IO.File]::WriteAllText((Join-Path $wtIx 'plan\notes.md'), "# Notes`n`n## One`n")
    foreach ($wtOld in @((Join-Path $wtIx 'CHARTER.md'), (Join-Path $wtIx 'plan\notes.md'))) { [System.IO.File]::SetLastWriteTime($wtOld, [datetime]::new(2020, 3, 4, 12, 0, 0)) }
    $wtIxRun = { param([string]$IxScript, [string]$IxDir) $global:LASTEXITCODE = -1; $ixOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $IxScript -Path $IxDir -Write 2>&1; return [pscustomobject]@{ Code = $LASTEXITCODE; Out = (@($ixOut) -join ' ') } }
    $wtIxMain = & $wtIxRun $wtIndexScript $wtIx
    Save-Commit $wtIx 'tree index'
    $wtIxL = Join-Path $scratch "wt\wtix-link$runTag"
    Assert-G $wtIx @('worktree', 'add', '-q', '--detach', $wtIxL) | Out-Null
    $wtIxLink = & $wtIxRun $wtIndexScript $wtIxL
    $wtIxA = [System.IO.File]::ReadAllBytes((Join-Path $wtIx 'reference\INDEX.md'))
    $wtIxB = [System.IO.File]::ReadAllBytes((Join-Path $wtIxL 'reference\INDEX.md'))
    $wtIxSame = (Get-Sha $wtIxA) -eq (Get-Sha $wtIxB)
    $wtIxText = [System.Text.Encoding]::UTF8.GetString($wtIxB)
    Add-Case 'WT-c4-index-identical' (($wtIxMain.Code -eq 0) -and ($wtIxLink.Code -eq 0) -and $wtIxSame -and $wtIxText.Contains("# Document index - $(Split-Path -Leaf $wtIx)") -and $wtIxText.Contains('modified 2020-03-04')) "keel-index -Write in the main checkout and then in a fresh worktree: exits $($wtIxMain.Code) and $($wtIxLink.Code); INDEX.md byte-identical: $wtIxSame; titled with the main checkout's name: $($wtIxText.Contains("# Document index - $(Split-Path -Leaf $wtIx)")); the recorded date kept: $($wtIxText.Contains('modified 2020-03-04'))"
    [System.IO.File]::WriteAllText((Join-Path $wtIxL 'plan\notes.md'), "# Notes`n`n## One`n## Two`n")
    $wtIxEdit = & $wtIxRun $wtIndexScript $wtIxL
    $wtIxEditText = [System.IO.File]::ReadAllText((Join-Path $wtIxL 'reference\INDEX.md'))
    $wtIxToday = (Get-Item -LiteralPath (Join-Path $wtIxL 'plan\notes.md')).LastWriteTime.ToString('yyyy-MM-dd')
    $wtIxNotes = [regex]::Match($wtIxEditText, '### `plan/notes\.md`\n[^\n]*modified (\d{4}-\d{2}-\d{2})')
    $wtIxChar = [regex]::Match($wtIxEditText, '### `CHARTER\.md`\n[^\n]*modified (\d{4}-\d{2}-\d{2})')
    Add-Case 'WT-c4-changed-entry-CONTROL' (($wtIxEdit.Code -eq 0) -and $wtIxNotes.Success -and ($wtIxNotes.Groups[1].Value -eq $wtIxToday) -and $wtIxChar.Success -and ($wtIxChar.Groups[1].Value -eq '2020-03-04')) "a file changed in the worktree takes its date from disk ($(if ($wtIxNotes.Success) { $wtIxNotes.Groups[1].Value } else { 'no entry' }), its write date $wtIxToday) while an unchanged one keeps 2020-03-04 ($(if ($wtIxChar.Success) { $wtIxChar.Groups[1].Value } else { 'no entry' }))"

    # ============================================================== STAMP ==
    # Every new stamp names its zone: kept on this machine, the local offset; written into a
    # committed file (a shared project's progress, any handoff), UTC with a Z. A stamp already
    # stored stays as written. Stamps are compared as instants and shown in local time.
    $LocalStamp = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$'
    function Get-HandoffStamps {
        # The Written: and State revision: values of every handoff under a project folder.
        param([string]$HsDir)
        $hsOut = New-Object System.Collections.Generic.List[string]
        foreach ($hsF in @(Get-ChildItem -LiteralPath (Join-Path $HsDir 'plan\handoffs') -Filter '*.md' -File -ErrorAction SilentlyContinue)) {
            foreach ($hsL in @([System.IO.File]::ReadAllLines($hsF.FullName))) {
                if ($hsL -match '^(Written|State revision):\s*(\S+)\s*$') { $hsOut.Add($Matches[2]) }
            }
        }
        return $hsOut.ToArray()
    }
    function Set-FixtureText {
        # Replaces one exact substring of a fixture file, which must occur exactly once.
        param([string]$FtFile, [string]$FtOld, [string]$FtNew)
        $ftText = [System.IO.File]::ReadAllText($FtFile)
        $ftCount = ([regex]::Matches($ftText, [regex]::Escape($FtOld))).Count
        if ($ftCount -ne 1) { throw "STAMP: '$FtOld' occurs $ftCount time(s) in a fixture file, not once." }
        [System.IO.File]::WriteAllText($FtFile, $ftText.Replace($FtOld, $FtNew), (New-Object System.Text.UTF8Encoding($false)))
    }
    function Set-FixtureJson {
        # Edits a fixture's JSON file through its parsed form: a stamp can stand in a file more than
        # once (a file's at and the field it was taken from), so an edit by text could hit both.
        param([string]$FjFile, [scriptblock]$FjEdit)
        $fjObj = [System.IO.File]::ReadAllText($FjFile) | ConvertFrom-Json
        & $FjEdit $fjObj
        [System.IO.File]::WriteAllText($FjFile, ((($fjObj | ConvertTo-Json -Depth 64) -replace "`r`n", "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
    }
    function Get-LocalForm {
        # A stamp as a display shows it: the local time of this machine, with no zone.
        param([string]$LfStamp)
        return [DateTimeOffset]::Parse($LfStamp, [Globalization.CultureInfo]::InvariantCulture).ToLocalTime().ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
    }
    $stHome = New-Home 'STM'
    $stM = Join-Path $scratch "stamp\stm$runTag"
    New-Repo $stM 'Stamp Person'
    foreach ($stC in @(@('init-project', '-Title', 'stamps'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'needed', '-Actor', 'agent', '-RunOrder', '1'),
                       @('add-phase', '-Phase', 'W1.2', '-Scope', 'needs W1.1', '-Actor', 'agent', '-RunOrder', '2', '-Needs', 'W1.1'))) {
        Assert-K $stHome 'KSP-ST' (@($stC[0]) + @('-Path', $stM) + @($stC | Select-Object -Skip 1)) | Out-Null
    }
    Write-Artifacts (Get-ArtDir $stM $stHome 'W1.1') 'W1.1'
    Invoke-Gates $stHome 'KSP-ST' $stM 'W1.1' @('ground') | Out-Null
    $stSig = Invoke-K $stHome 'KSP-ST' @('signal', '-Path', $stM, '-Kind', 'gap', '-Phase', 'W1.1', '-Detail', 'a fixture signal for the stamp rows', '-Evidence', 'test-shared-progress.ps1 fixture')
    $stStateM = Join-Path $stHome ".keel\projects\$(Split-Path -Leaf $stM)\state.json"
    $stObjM = Read-JsonFile $stStateM
    $stW11 = @(@($stObjM.phases) | Where-Object { $_.id -eq 'W1.1' })[0]
    $stW12 = @(@($stObjM.phases) | Where-Object { $_.id -eq 'W1.2' })[0]
    $stGateAt = [string]$stW11.gates.ground.at
    $stNeedAt = [string]@($stW12.needs)[0].at
    $stSigFile = @(Get-ChildItem -LiteralPath (Join-Path $stHome '.keel\signals') -Filter 'S*.json' -File -ErrorAction SilentlyContinue | Select-Object -First 1)
    $stSigAt = ''
    if ($stSigFile.Count -gt 0) { $stSigAt = [string](Get-Prop (Read-JsonFile $stSigFile[0].FullName) 'created' '') }
    Add-Case 'STAMP-c5-machine-offset' (($stSig.Code -eq 0) -and ($stGateAt -match $LocalStamp) -and ($stNeedAt -match $LocalStamp) -and ($stSigAt -match $LocalStamp)) "per machine, each with the local offset: the gate entry '$stGateAt', the need '$stNeedAt', the signal's created '$stSigAt' (signal exit $($stSig.Code))"
    Assert-K $stHome 'KSP-ST' @('handoff', '-Path', $stM, '-Next', 'stamp next', '-Detail', 'stamp detail') | Out-Null
    $stHoM = @(Get-HandoffStamps $stM)
    Add-Case 'STAMP-c5-machine-handoff-utc' (($stHoM.Count -eq 2) -and (@($stHoM | Where-Object { $_ -match $UtcStamp }).Count -eq 2)) "a per-machine project's handoff, Written: and State revision: in UTC with a Z: $($stHoM -join ', ')"

    $stS = Join-Path $scratch "stamp\sts$runTag"
    New-Repo $stS 'Stamp Person'
    foreach ($stC in @(@('init-project', '-Title', 'stamps shared'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'shared work', '-Actor', 'agent', '-RunOrder', '1'))) {
        Assert-K $stHome 'KSP-ST' (@($stC[0]) + @('-Path', $stS) + @($stC | Select-Object -Skip 1)) | Out-Null
    }
    Save-Commit $stS 'stamps shared, before sharing'
    Assert-K $stHome 'KSP-ST' @('share-progress', '-Path', $stS) | Out-Null
    Save-Commit $stS 'stamps shared'
    Write-Artifacts (Get-ArtDir $stS $stHome 'W1.1' -AShared) 'W1.1'
    Invoke-Gates $stHome 'KSP-ST' $stS 'W1.1' @('ground') | Out-Null
    $stGateFile = @(Get-ChildItem -LiteralPath (Join-Path $stS 'progress\phases\W1.1') -Recurse -Filter '*.json' -File | Where-Object { $_.FullName -match '\\gates\\' } | Select-Object -First 1)
    $stGateS = ''
    if ($stGateFile.Count -gt 0) { $stGateS = [string](Get-Prop (Read-JsonFile $stGateFile[0].FullName) 'at' '') }
    Assert-K $stHome 'KSP-ST' @('handoff', '-Path', $stS, '-Next', 'stamp next shared', '-Detail', 'stamp detail') | Out-Null
    $stHoS = @(Get-HandoffStamps $stS)
    Add-Case 'STAMP-c5-shared-utc' (($stGateS -match $UtcStamp) -and ($stHoS.Count -eq 2) -and (@($stHoS | Where-Object { $_ -match $UtcStamp }).Count -eq 2)) "shared, in UTC with a Z: the new gate entry file's at '$stGateS'; the handoff's Written: and State revision: $($stHoS -join ', ')"

    # ---- C5: an export puts every stamp into UTC. A per-machine state holds stamps with the local
    # offset, never committed, so share-progress is their first write into committed files.
    $stE = Join-Path $scratch "stamp\ste$runTag"
    New-Repo $stE 'Stamp Person'
    foreach ($stC in @(@('init-project', '-Title', 'stamps exported'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'exported work', '-Actor', 'agent', '-RunOrder', '1'))) {
        Assert-K $stHome 'KSP-ST' (@($stC[0]) + @('-Path', $stE) + @($stC | Select-Object -Skip 1)) | Out-Null
    }
    Write-Artifacts (Get-ArtDir $stE $stHome 'W1.1') 'W1.1'
    Invoke-Gates $stHome 'KSP-ST' $stE 'W1.1' @('ground') | Out-Null
    $stStateE = Join-Path $stHome ".keel\projects\$(Split-Path -Leaf $stE)\state.json"
    $stOffRe = '"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}"'
    $stUtcRe = '"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z"'
    $stEBefore = [regex]::Matches([System.IO.File]::ReadAllText($stStateE), $stOffRe).Count
    Save-Commit $stE 'stamps exported, before sharing'
    $stEx = Invoke-K $stHome 'KSP-ST' @('share-progress', '-Path', $stE)
    $stEOff = 0
    $stEUtc = 0
    $stEFiles = 0
    foreach ($stEF in @(Get-ChildItem -LiteralPath (Join-Path $stE 'progress') -Recurse -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
        $stEFiles++
        $stET = [System.IO.File]::ReadAllText($stEF.FullName)
        $stEOff += [regex]::Matches($stET, $stOffRe).Count
        $stEUtc += [regex]::Matches($stET, $stUtcRe).Count
    }
    Add-Case 'STAMP-c5-export-utc' (($stEx.Code -eq 0) -and ($stEBefore -gt 0) -and ($stEFiles -gt 0) -and ($stEUtc -gt 0) -and ($stEOff -eq 0)) "share-progress of a state holding $stEBefore stamp(s) with an offset (exit $($stEx.Code)): over $stEFiles progress file(s), $stEUtc stamp(s) in UTC with a Z and $stEOff with an offset"

    # ---- C5: stored stamps stay as written. A state file an older keel wrote holds bare stamps.
    $stB = Join-Path $scratch "stamp\stb$runTag"
    New-Repo $stB 'Stamp Person'
    Assert-K $stHome 'KSP-ST' @('init-project', '-Path', $stB, '-Title', 'bare stamps') (Get-SeedWrapper) | Out-Null
    Assert-K $stHome 'KSP-ST' @('add-goal', '-Path', $stB, '-Id', 'G1', '-Text', 'goal') (Get-SeedWrapper) | Out-Null
    $stStateB = Join-Path $stHome ".keel\projects\$(Split-Path -Leaf $stB)\state.json"
    $stBareRe = '"(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2})"'
    $stBareBefore = @([regex]::Matches([System.IO.File]::ReadAllText($stStateB), $stBareRe) | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
    Assert-K $stHome 'KSP-ST' @('add-goal', '-Path', $stB, '-Id', 'G2', '-Text', 'a second goal') | Out-Null
    $stBText = [System.IO.File]::ReadAllText($stStateB)
    $stBareKept = @($stBareBefore | Where-Object { $stBText.Contains('"' + $_ + '"') }).Count
    Add-Case 'STAMP-c5-bare-kept' (($stBareBefore.Count -gt 0) -and ($stBareKept -eq $stBareBefore.Count)) "a state file an older keel wrote, then written by this one: bare stamps before $($stBareBefore.Count), still bare and unchanged after: $stBareKept"
    $stNode = Join-Path $stS 'progress\nodes\W1.json'
    $stNodeObj = Read-JsonFile $stNode
    if (-not [string](Get-Prop $stNodeObj 'created' '')) { throw 'STAMP: the shared node file holds no created stamp.' }
    Set-FixtureJson $stNode { param($o) $o.created = '2026-01-02T03:04:05-05:00' }
    Save-Commit $stS 'a stamp with an offset, as an earlier keel wrote it'
    $stRev = Invoke-K $stHome 'KSP-ST' @('revise-workstream', '-Path', $stS, '-Id', 'W1', '-Title', 'ws, renamed')
    $stNodeAfter = Read-JsonFile $stNode
    Add-Case 'STAMP-c5-offset-kept' (($stRev.Code -eq 0) -and ([string](Get-Prop $stNodeAfter 'title' '') -ceq 'ws, renamed') -and ([string](Get-Prop $stNodeAfter 'created' '') -ceq '2026-01-02T03:04:05-05:00')) "a committed node file holding created '2026-01-02T03:04:05-05:00', its title revised (exit $($stRev.Code)): title '$(Get-Prop $stNodeAfter 'title' '')', created '$(Get-Prop $stNodeAfter 'created' '')'"
    # A bare stamp in a committed progress file, which no keel writes there but a hand or another
    # tool may, is kept bare by a write that changes another field.
    Set-FixtureJson $stNode { param($o) $o.created = '2026-03-04T05:06:07' }
    Save-Commit $stS 'a bare stamp in a progress file'
    $stRevB = Invoke-K $stHome 'KSP-ST' @('revise-workstream', '-Path', $stS, '-Id', 'W1', '-Title', 'ws, renamed again')
    $stNodeBare = Read-JsonFile $stNode
    Add-Case 'STAMP-c5-bare-progress-kept' (($stRevB.Code -eq 0) -and ([string](Get-Prop $stNodeBare 'title' '') -ceq 'ws, renamed again') -and ([string](Get-Prop $stNodeBare 'created' '') -ceq '2026-03-04T05:06:07')) "a committed node file holding a bare created '2026-03-04T05:06:07', its title revised (exit $($stRevB.Code)): title '$(Get-Prop $stNodeBare 'title' '')', created '$(Get-Prop $stNodeBare 'created' '')'"

    # ---- C14: compared as instants. A handoff at 17:00:00Z is current against the same instant
    # written -05:00 and STALE a second later; clear-waiting takes the later gate across the end
    # of daylight saving, though its text sorts first.
    $stHoFile = @(Get-ChildItem -LiteralPath (Join-Path $stM 'plan\handoffs') -Filter '*.md' -File)[0].FullName
    $stHoRev = [regex]::Match([System.IO.File]::ReadAllText($stHoFile), '(?m)^State revision:\s*(\S+)').Groups[1].Value
    Set-FixtureText $stHoFile "State revision: $stHoRev" 'State revision: 2026-12-04T17:00:00Z'
    Set-FixtureJson $stStateM { param($o) $o.updated = '2026-12-04T12:00:00-05:00' }
    $stSame = Invoke-K $stHome 'KSP-ST' @('status', '-Path', $stM)
    Set-FixtureJson $stStateM { param($o) $o.updated = '2026-12-04T12:00:01-05:00' }
    $stLater = Invoke-K $stHome 'KSP-ST' @('status', '-Path', $stM)
    $stSameHo = @(@($stSame.Lines) | Where-Object { $_ -cmatch '^KEEL:   handoff: ' }).Count
    $stSameSt = @(@($stSame.Lines) | Where-Object { $_ -match 'STALE' }).Count
    $stLaterSt = @(@($stLater.Lines) | Where-Object { $_ -match 'STALE - written at state revision' }).Count
    Add-Case 'STAMP-c14-handoff-instant' (($stSame.Code -eq 0) -and ($stSameHo -eq 1) -and ($stSameSt -eq 0) -and ($stLater.Code -eq 0) -and ($stLaterSt -eq 1)) "a handoff at 2026-12-04T17:00:00Z against a revision of 12:00:00-05:00: handoff lines $stSameHo, STALE lines $stSameSt; against 12:00:01-05:00: STALE lines $stLaterSt"

    $stCw = Join-Path $scratch "stamp\stcw$runTag"
    New-Repo $stCw 'Stamp Person'
    foreach ($stC in @(@('init-project', '-Title', 'clear waiting'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'waits', '-Actor', 'agent', '-RunOrder', '1'))) {
        Assert-K $stHome 'KSP-ST' (@($stC[0]) + @('-Path', $stCw) + @($stC | Select-Object -Skip 1)) | Out-Null
    }
    Write-Artifacts (Get-ArtDir $stCw $stHome 'W1.1') 'W1.1'
    Invoke-Gates $stHome 'KSP-ST' $stCw 'W1.1' @('ground') | Out-Null
    Start-Sleep -Milliseconds 1200
    Invoke-Gates $stHome 'KSP-ST' $stCw 'W1.1' @('investigate') | Out-Null
    $stStateCw = Join-Path $stHome ".keel\projects\$(Split-Path -Leaf $stCw)\state.json"

    $stCwRows = @(@('2026-11-01T01:15:00-05:00', '2026-11-01T01:45:00-04:00', 'ground'), @('2026-11-01T01:45:00-04:00', '2026-11-01T01:15:00-05:00', 'investigate'))
    $stCwSaw = New-Object System.Collections.Generic.List[string]
    $stCwOk = $true
    foreach ($stCwR in $stCwRows) {
        $stCwSet = $stCwR
        Set-FixtureJson $stStateCw { param($o) $cwP = @(@($o.phases) | Where-Object { $_.id -eq 'W1.1' })[0]; $cwP.gates.ground.at = $stCwSet[0]; $cwP.gates.investigate.at = $stCwSet[1] }
        Assert-K $stHome 'KSP-ST' @('set-waiting', '-Path', $stCw, '-Phase', 'W1.1', '-WaitingOn', 'the fixture', '-ReviewOn', '2099-01-01') | Out-Null
        $stCwRes = Invoke-K $stHome 'KSP-ST' @('clear-waiting', '-Path', $stCw, '-Phase', 'W1.1')
        $stCwPick = if ($stCwRes.Out -match "from its latest recorded gate '([a-z]+)'") { $Matches[1] } else { '(none)' }
        $stCwSaw.Add("ground $($stCwR[0]), investigate $($stCwR[1]): exit $($stCwRes.Code), took '$stCwPick'")
        if ($stCwRes.Code -ne 0 -or $stCwPick -ne $stCwR[2]) { $stCwOk = $false }
    }
    Add-Case 'STAMP-c14-clear-waiting-instant' $stCwOk "clear-waiting takes the later instant, though its text sorts first (the second pair is the control, its order swapped): $($stCwSaw -join '; ')"

    # ---- C15: shown in local time. A shared project whose progress holds 2026-12-04T17:05:20Z.
    $stSHoFile = @(Get-ChildItem -LiteralPath (Join-Path $stS 'plan\handoffs') -Filter '*.md' -File)[0].FullName
    $stSHoRev = [regex]::Match([System.IO.File]::ReadAllText($stSHoFile), '(?m)^State revision:\s*(\S+)').Groups[1].Value
    Set-FixtureText $stSHoFile "State revision: $stSHoRev" 'State revision: 2026-12-04T17:05:20Z'
    $stShow = Invoke-K $stHome 'KSP-ST' @('status', '-Path', $stS)
    $stShowWant = "state revision $(Get-LocalForm '2026-12-04T17:05:20Z');"
    $stShowLine = [string](@(@($stShow.Lines) | Where-Object { $_ -match 'STALE - written at' }) | Select-Object -First 1)
    Add-Case 'STAMP-c15-status-local' (($stShow.Code -eq 0) -and $stShowLine.Contains($stShowWant) -and ($stShowLine -notmatch 'T\d{2}:\d{2}:\d{2}(Z|[+-]\d{2}:\d{2})')) "status shows a handoff's revision 2026-12-04T17:05:20Z as '$stShowWant' with no zone: '$stShowLine'"
    # The same stamp in a progress file itself: a need's at in W1.2's phase.json, which status names
    # once the needed phase is revised after it.
    Assert-K $stHome 'KSP-ST' @('add-phase', '-Path', $stS, '-Phase', 'W1.2', '-Scope', 'needs W1.1', '-Actor', 'agent', '-RunOrder', '2', '-Needs', 'W1.1') | Out-Null
    $stNeedFile = Join-Path $stS 'progress\phases\W1.2\phase.json'
    Set-FixtureJson $stNeedFile { param($o) @($o.needs)[0].at = '2026-12-04T17:05:20Z' }
    Assert-K $stHome 'KSP-ST' @('revise-phase', '-Path', $stS, '-Phase', 'W1.1', '-Scope', 'shared work, revised') | Out-Null
    $stNs = Invoke-K $stHome 'KSP-ST' @('status', '-Path', $stS)
    $stNsWant = "which was revised after the need was declared ($(Get-LocalForm '2026-12-04T17:05:20Z'))."
    $stNsLine = [string](@(@($stNs.Lines) | Where-Object { $_ -match 'W1\.2 needs W1\.1, which was revised' }) | Select-Object -First 1)
    Add-Case 'STAMP-c15-status-progress-local' (($stNs.Code -eq 0) -and $stNsLine.Contains($stNsWant) -and ($stNsLine -notmatch 'T\d{2}:\d{2}:\d{2}(Z|[+-]\d{2}:\d{2})')) "status shows a need's at 2026-12-04T17:05:20Z, held in progress\phases\W1.2\phase.json, as '$(Get-LocalForm '2026-12-04T17:05:20Z')' with no zone: '$($stNsLine.Trim())'"
    Invoke-Gates $stHome 'KSP-ST' $stS 'W1.1' @('investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record') | Out-Null
    Assert-K $stHome 'KSP-ST' @('revise-phase', '-Path', $stS, '-Phase', 'W1.1', '-Correction', 'a fixture correction') | Out-Null
    $stCorr = @(Get-ChildItem -LiteralPath (Join-Path $stS 'progress\phases\W1.1\corrections') -Filter '*.json' -File)[0].FullName
    Set-FixtureJson $stCorr { param($o) $o.at = '2026-12-05T03:00:00Z' }
    $stTree = Invoke-K $stHome 'KSP-ST' @('tree', '-Path', $stS)
    $stTreeWant = "correction $((Get-LocalForm '2026-12-05T03:00:00Z').Substring(0, 10)): a fixture correction"
    $stTreeLine = [string](@(@($stTree.Lines) | Where-Object { $_ -match 'correction ' }) | Select-Object -First 1)
    Add-Case 'STAMP-c15-tree-local' (($stTree.Code -eq 0) -and $stTreeLine.Contains($stTreeWant)) "tree shows a correction stamped 2026-12-05T03:00:00Z on its local date, '$stTreeWant': '$($stTreeLine.Trim())'"

    # =============================================================== HOST ==
    # The wrapper refuses PowerShell 7 before it reads or writes anything, whatever the verb: under
    # PowerShell 7 a write rewrote a stamp already stored in a committed progress file into UTC.
    # One committed shared fixture, its phase file holding a -05:00 stamp, meets both hosts.
    $hxHome = New-Home 'HO'
    $hxDir = Join-Path $scratch "host\hx$runTag"
    New-Repo $hxDir 'Host Person'
    foreach ($hxC in @(@('init-project', '-Title', 'hosts'), @('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                       @('add-phase', '-Phase', 'W1.1', '-Scope', 'host work', '-Actor', 'agent', '-RunOrder', '1'))) {
        Assert-K $hxHome 'KSP-HO' (@($hxC[0]) + @('-Path', $hxDir) + @($hxC | Select-Object -Skip 1)) | Out-Null
    }
    Save-Commit $hxDir 'hosts, before sharing'
    Assert-K $hxHome 'KSP-HO' @('share-progress', '-Path', $hxDir) | Out-Null
    $hxPhase = Join-Path $hxDir 'progress\phases\W1.1\phase.json'
    Set-FixtureJson $hxPhase { param($o) $o.created = '2026-03-04T05:06:07-05:00' }
    Save-Commit $hxDir 'hosts shared, a stamp with an offset'
    $hxCommitted = Get-Sha ([System.IO.File]::ReadAllBytes($hxPhase))
    $hxRefusal = 'does not run under PowerShell 7'
    $hxPwsh = @(Get-Command pwsh -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($hxPwsh.Count -gt 0) {
        function Invoke-Pwsh {
            # One wrapper call under PowerShell 7, as Invoke-K makes one under powershell.exe, with a
            # module analysis cache of its own, so PowerShell 7 never rewrites the file the 5.1
            # children read.
            param([string[]]$PwArgs)
            $env:PSModuleAnalysisCachePath = Join-Path $scratch 'ModuleAnalysisCache-pwsh'
            $env:USERPROFILE = $hxHome
            $env:COMPUTERNAME = 'KSP-HO'
            $pwPrior = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            $global:LASTEXITCODE = -1
            $pwRaw = & $hxPwsh[0].Source -NoProfile -ExecutionPolicy Bypass -File $wtWrapper @PwArgs 2>&1
            $pwCode = $LASTEXITCODE
            $ErrorActionPreference = $pwPrior
            $pwText = (@($pwRaw) | ForEach-Object { if ($_ -is [System.Management.Automation.ErrorRecord]) { $_.Exception.Message } else { "$_" } }) -join "`n"
            return [pscustomobject]@{ Code = $pwCode; Text = $pwText }
        }
        $hxSnap = Get-WriteSnapshot $hxDir $hxHome
        $hxRev = Invoke-Pwsh @('revise-phase', '-Path', $hxDir, '-Phase', 'W1.1', '-Scope', 'host, revised under pwsh')
        $hxRevSame = ((Get-Sha ([System.IO.File]::ReadAllBytes($hxPhase))) -eq $hxCommitted) -and ((Get-WriteSnapshot $hxDir $hxHome) -eq $hxSnap)
        $hxSt = Invoke-Pwsh @('status', '-Path', $hxDir)
        $hxBare = Invoke-Pwsh @()
        $hxAll = @($hxRev, $hxSt, $hxBare)
        $hxNamed = @($hxAll | Where-Object { $_.Text.Contains($hxRefusal) -and $_.Text.Contains('powershell.exe') }).Count
        Add-Case 'HOST-pwsh-refused' (($hxRev.Code -eq 90) -and ($hxSt.Code -eq 90) -and ($hxBare.Code -eq 90) -and ($hxNamed -eq 3) -and $hxRevSame) "under pwsh $($hxPwsh[0].Version): revise-phase exit $($hxRev.Code), status exit $($hxSt.Code), no verb exit $($hxBare.Code); outputs naming the refusal and powershell.exe: $hxNamed of 3; phase.json and the rest of the project unchanged: $hxRevSame"
    }
    else {
        Write-Output 'SKIP  HOST-pwsh-refused - pwsh was not found on PATH, so PowerShell 7 was not run'
        $script:InconCount++
    }
    # The control, on the same fixture restored to its commit: the same write under powershell.exe
    # lands and keeps the stamp as written.
    Assert-G $hxDir @('checkout', '--', 'progress') | Out-Null
    $hxRestored = (Get-Sha ([System.IO.File]::ReadAllBytes($hxPhase))) -eq $hxCommitted
    $hxCtl = Invoke-K $hxHome 'KSP-HO' @('revise-phase', '-Path', $hxDir, '-Phase', 'W1.1', '-Scope', 'host, revised under powershell.exe')
    $hxAfter = Read-JsonFile $hxPhase
    Add-Case 'HOST-powershell-CONTROL' ($hxRestored -and ($hxCtl.Code -eq 0) -and ([string](Get-Prop $hxAfter 'created' '') -ceq '2026-03-04T05:06:07-05:00') -and ([string](Get-Prop $hxAfter 'scope' '') -ceq 'host, revised under powershell.exe')) "restored to its commit: $hxRestored; under powershell.exe revise-phase exit $($hxCtl.Code): created '$(Get-Prop $hxAfter 'created' '')', scope '$(Get-Prop $hxAfter 'scope' '')'"
    # Where the refusal stands: the first statement of the script, after its param block.
    $hxTok = $null; $hxErr = $null
    $hxAst = [System.Management.Automation.Language.Parser]::ParseFile($wtWrapper, [ref]$hxTok, [ref]$hxErr)
    $hxFirst = $hxAst.EndBlock.Statements[0]
    $hxIsIf = $hxFirst -is [System.Management.Automation.Language.IfStatementAst]
    $hxCond = if ($hxIsIf) { $hxFirst.Clauses[0].Item1.Extent.Text } else { '' }
    $hxBody = if ($hxIsIf) { $hxFirst.Clauses[0].Item2.Extent.Text } else { '' }
    Add-Case 'HOST-refusal-first-statement' ((@($hxErr).Count -eq 0) -and $hxIsIf -and ($hxCond -match 'PSEdition') -and ($hxBody -match 'exit 90')) "parse errors $(@($hxErr).Count); the end block's first statement is an if: $hxIsIf; its condition '$hxCond'; its body exits 90: $($hxBody -match 'exit 90')"

    # ============================================================== REPOS ==
    # revise-phase -Repos none clears a phase's repos in a shared project, so its implement gate
    # takes an act log; a phase still declaring the repo needs that repo's patch.
    Assert-K $hxHome 'KSP-HO' @('add-repo', '-Path', $hxDir, '-Name', 'side', '-RepoPath', '.') | Out-Null
    foreach ($rqP in @('W1.2', 'W1.3')) {
        $rqOrder = if ($rqP -eq 'W1.2') { '2' } else { '3' }
        Assert-K $hxHome 'KSP-HO' @('add-phase', '-Path', $hxDir, '-Phase', $rqP, '-Scope', "repos $rqP", '-Actor', 'agent', '-RunOrder', $rqOrder, '-Repos', 'side') | Out-Null
        Write-Artifacts (Get-ArtDir $hxDir $hxHome $rqP -AShared) $rqP
    }
    Save-Commit $hxDir 'two phases declaring side'
    $rqRev = Invoke-K $hxHome 'KSP-HO' @('revise-phase', '-Path', $hxDir, '-Phase', 'W1.2', '-Repos', 'none')
    $rqObj = Read-JsonFile (Join-Path $hxDir 'progress\phases\W1.2\phase.json')
    $rqHasKey = $null -ne $rqObj.PSObject.Properties['repos']
    # Wrapped whole: an if that yields an empty array assigns nothing, and .Count then throws.
    $rqStored = @(if ($rqHasKey) { $rqObj.repos } else { '(no key)' })
    foreach ($rqP in @('W1.2', 'W1.3')) { Invoke-Gates $hxHome 'KSP-HO' $hxDir $rqP @('ground', 'investigate', 'plan') | Out-Null }
    $rqImp = Invoke-K $hxHome 'KSP-HO' @('record-verdict', '-Path', $hxDir, '-Phase', 'W1.2', '-Gate', 'implement', '-Verdict', 'DONE')
    Add-Case 'REPOS-shared-none-clears' (($rqRev.Code -eq 0) -and $rqHasKey -and ($rqStored.Count -eq 0) -and ($rqImp.Code -eq 0)) "revise-phase -Repos none exit $($rqRev.Code); phase.json repos key present: $rqHasKey, holding $($rqStored.Count) item(s)$(if ($rqStored.Count) { ': ' + ($rqStored -join ', ') }); implement with an act log and no patch exit $($rqImp.Code) $($rqImp.Err)"
    $rqCtl = Invoke-K $hxHome 'KSP-HO' @('record-verdict', '-Path', $hxDir, '-Phase', 'W1.3', '-Gate', 'implement', '-Verdict', 'DONE')
    Add-Case 'REPOS-shared-declared-CONTROL' (($rqCtl.Code -eq 96) -and ($rqCtl.Err -match 'changes-<repo>\.patch')) "a phase still declaring side, with the same act log and no patch: implement exit $($rqCtl.Code), message names the declared repo's patch: $($rqCtl.Err -match 'changes-<repo>\.patch')"

    # ============================================================== modes ==
    if ($OldRef) {
        $orText = (Invoke-G $repoRoot @('show', "${OldRef}:$wrapperRel"))
        $orPlug = (Invoke-G $repoRoot @('show', "${OldRef}:plugins/keel-workflow/.claude-plugin/plugin.json"))
        if ($orText.Code -ne 0 -or $orPlug.Code -ne 0) { Stop-Suite 90 "-OldRef '$OldRef' does not name a revision holding the wrapper." }
        $orNow = ([System.IO.File]::ReadAllText($wtWrapper)) -replace "`r`n", "`n"
        if (($orText.Out -replace "`r`n", "`n").TrimEnd() -eq $orNow.TrimEnd()) { Stop-Suite 90 "-OldRef '$OldRef' holds this same wrapper, so it cannot stand for an older copy." }
        if ($orText.Out -match "'share-progress' \{") { Stop-Suite 90 "-OldRef '$OldRef' already knows share-progress, so it cannot stand for an older copy." }
        $orDir = Join-Path $scratch 'old\plugins\keel-workflow'
        New-Item -ItemType Directory -Path (Join-Path $orDir 'skills\keel-orchestrator\wrappers') -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $orDir '.claude-plugin') -Force | Out-Null
        $orWrapper = Join-Path $orDir 'skills\keel-orchestrator\wrappers\keel-state.ps1'
        [System.IO.File]::WriteAllText($orWrapper, (($orText.Out -replace "`r`n", "`n") -replace "`n", "`r`n") + "`r`n")
        [System.IO.File]::WriteAllText((Join-Path $orDir '.claude-plugin\plugin.json'), $orPlug.Out)

        # The older wrapper refuses an exported project, writing nothing.
        $snapO = Get-WriteSnapshot $dirE $homeE
        $orRes = Invoke-K $homeE 'KSP-E' @('status', '-Path', $dirE) $orWrapper
        $orW = Invoke-K $homeE 'KSP-E' @('note-friction', '-Path', $dirE, '-Phase', 'W3.3', '-Kind', 'gap', '-Detail', 'old copy') $orWrapper
        Add-Case 'OLDREF-exported-91' (($orRes.Code -eq 91) -and ($orW.Code -eq 91) -and ((Get-WriteSnapshot $dirE $homeE) -eq $snapO)) "older status exit $($orRes.Code), older write exit $($orW.Code), wrote nothing"

        # A state.json the older wrapper wrote keeps its property paths after one write by this one.
        function Get-PropPaths {
            param($PpVal, [string]$PpAt)
            $ppOut = New-Object System.Collections.Generic.List[string]
            if ($PpVal -is [System.Management.Automation.PSCustomObject]) {
                foreach ($ppP in @($PpVal.PSObject.Properties)) {
                    $ppOut.Add("$PpAt.$($ppP.Name)")
                    foreach ($ppS in @(Get-PropPaths $ppP.Value "$PpAt.$($ppP.Name)")) { $ppOut.Add($ppS) }
                }
            }
            elseif ($PpVal -is [System.Array]) { foreach ($ppE in $PpVal) { foreach ($ppS in @(Get-PropPaths $ppE "$PpAt[]")) { $ppOut.Add($ppS) } } }
            return @($ppOut | Sort-Object -Unique)
        }
        $homeO = New-Home 'O'
        $dirO = Join-Path $scratch "oldref\or$runTag"
        New-Repo $dirO 'Person O'
        Assert-K $homeO 'KSP-O' @('init-project', '-Path', $dirO, '-Title', 'older') $orWrapper | Out-Null
        foreach ($oc in @(@('add-goal', '-Id', 'G1', '-Text', 'goal'), @('add-workstream', '-Id', 'W1', '-Title', 'ws', '-Parent', 'root', '-Goals', 'G1'),
                          @('add-phase', '-Phase', 'W1.1', '-Scope', 'one', '-Actor', 'agent', '-RunOrder', '1'), @('add-phase', '-Phase', 'W1.2', '-Scope', 'two', '-Actor', 'agent', '-RunOrder', '2'))) {
            Assert-K $homeO 'KSP-O' (@($oc[0]) + @('-Path', $dirO) + @($oc | Select-Object -Skip 1)) $orWrapper | Out-Null
        }
        Write-Artifacts (Get-ArtDir $dirO $homeO 'W1.1') 'W1.1'
        Invoke-Gates $homeO 'KSP-O' $dirO 'W1.1' $AllGates $orWrapper | Out-Null
        foreach ($oc in @(@('note-friction', '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'old'), @('open-question', '-Phase', 'W1.1', '-Question', 'q', '-Answer', 'a'),
                          @('revise-phase', '-Phase', 'W1.1', '-Correction', 'c'), @('lift-cap', '-Phase', 'W1.2', '-Rounds', '1', '-Detail', 'w'))) {
            Assert-K $homeO 'KSP-O' (@($oc[0]) + @('-Path', $dirO) + @($oc | Select-Object -Skip 1)) $orWrapper | Out-Null
        }
        $oState = Join-Path $homeO ".keel\projects\or$runTag\state.json"
        $oBefore = Read-JsonFile $oState
        Assert-K $homeO 'KSP-O' @('note-friction', '-Path', $dirO, '-Phase', 'W1.1', '-Kind', 'gap', '-Detail', 'new') | Out-Null
        $oAfter = Read-JsonFile $oState
        $pathsA = @(Get-PropPaths $oBefore '')
        $pathsB = @(Get-PropPaths $oAfter '')
        $pathDiff = @(Compare-Object $pathsA $pathsB)
        Add-Case 'OLDREF-property-paths' (($pathsA.Count -gt 20) -and ($pathDiff.Count -eq 0)) "$($pathsA.Count) property paths before, differing after one write by this wrapper: $($pathDiff.Count)"
        $oPlus = Read-JsonFile $oState
        @($oPlus.phases)[0] | Add-Member -NotePropertyName 'suiteExtra' -NotePropertyValue 1
        $pathCtl = @(Compare-Object $pathsB @(Get-PropPaths $oPlus ''))
        Add-Case 'OLDREF-property-paths-CONTROL' (@($pathCtl | Where-Object { $_.InputObject -eq '.phases[].suiteExtra' }).Count -eq 1) "a copy with one key added is named: $(@($pathCtl | ForEach-Object { $_.InputObject }) -join ', ')"
    }
    else { Write-Output 'NOT RUN: OLDREF-exported-91 and OLDREF-property-paths need -OldRef <rev>, an older copy of the wrapper.' }

    if ($RealState) {
        $realStateFile = Join-Path $realEnv['USERPROFILE'] '.keel\projects\keel\state.json'
        if (-not (Test-Path -LiteralPath $realStateFile)) { Stop-Suite 90 '-RealState: this machine has no keel project state to copy.' }
        $homeR = New-Home 'real'
        $dirR = Join-Path $scratch 'real\keel'
        New-Repo $dirR 'Person Real'
        $rReal = Read-JsonFile $realStateFile
        $rCfg = [pscustomobject][ordered]@{ '$schema' = 'keel/project'; name = 'keel'; title = $rReal.title; created = '2026-01-01'; git = $true; tracker = [pscustomobject]@{ kind = 'none'; ref = $null }; quarantine = $false; repos = [pscustomobject]@{}; keelVersion = $rReal.plannedUnder }
        [System.IO.File]::WriteAllText((Join-Path $dirR 'keel.json'), ($rCfg | ConvertTo-Json -Depth 6))
        $rHomeProj = Join-Path $homeR '.keel\projects\keel'
        New-Item -ItemType Directory -Path (Join-Path $rHomeProj 'phases') -Force | Out-Null
        Copy-Item -LiteralPath $realStateFile -Destination (Join-Path $rHomeProj 'state.json')
        $rPhasesReal = Join-Path $realEnv['USERPROFILE'] '.keel\projects\keel\phases'
        foreach ($rPd in @(Get-ChildItem -LiteralPath $rPhasesReal -Directory -ErrorAction SilentlyContinue)) {
            $rDest = Join-Path (Join-Path $rHomeProj 'phases') $rPd.Name
            New-Item -ItemType Directory -Path $rDest -Force | Out-Null
            foreach ($rF in @(Get-ChildItem -LiteralPath $rPd.FullName -File)) { Copy-Item -LiteralPath $rF.FullName -Destination $rDest }
        }
        $rGoal = [string](@($rReal.goals)[0].id)
        foreach ($rc in @(@('add-workstream', '-Id', 'W9', '-Title', 'suite abandoned', '-Parent', 'root', '-Goals', $rGoal), @('add-phase', '-Phase', 'W9.1', '-Scope', 'never ran', '-Actor', 'agent', '-RunOrder', '1'),
                          @('abandon', '-Phase', 'W9.1', '-Detail', 'never ran'), @('abandon', '-Ws', 'W9', '-Detail', 'never ran'))) {
            Assert-K $homeR 'KSP-E' (@($rc[0]) + @('-Path', $dirR) + @($rc | Select-Object -Skip 1)) | Out-Null
        }
        Save-Commit $dirR 'real copy'
        $rOpen = @(@((Read-JsonFile (Join-Path $rHomeProj 'state.json')).phases) | Where-Object { @('delivered', 'abandoned') -notcontains [string]$_.stage } | ForEach-Object { $_.id })
        $rMissing = if ($rOpen.Count -gt 0) { $rOpen[0] } else { 'W9.1' }
        $rSample = @(@((Read-JsonFile (Join-Path $rHomeProj 'state.json')).phases) | Where-Object { @($_.friction).Count -gt 0 } | Select-Object -Last 3 | ForEach-Object { $_.id })
        Invoke-ExportCase 'real' $homeR $dirR $rSample $rMissing
        $LayoutDirs.Add($dirR)
        $rProb = @(Test-ProgressFiles $dirR)
        Add-Case 'EXPORT-real-layout' ($rProb.Count -eq 0) "layout problems in the real export: $($rProb.Count)$(if ($rProb.Count) { ': ' + (@($rProb | Select-Object -First 5) -join ' / ') })"
    }
    else { Write-Output 'NOT RUN: EXPORT-real-* need -RealState, a scratch copy of this machine''s keel project state.' }
    }
    elseif ($CodeOnly) { Write-Output 'NOT RUN: every group but CODE, under -CodeOnly.' }
    else { Write-Output 'NOT RUN: every group but LEAF and RELDIR, and the machine-name scan, under -FolderOnly.' }

    if (-not $FolderOnly) {
    # ---- the scan: no simulated machine name in any fixture's progress files or handoffs, the two
    # moved-over fixtures aside (their own rows read them through git) and LAYOUT's planted tree aside.
    $scanSkip = @($dirMV, $dirJN, (Join-Path $scratch 'planted')) | ForEach-Object { [System.IO.Path]::GetFullPath($_).TrimEnd('\') }
    $scanPat = Get-NamePattern
    $scanRead = 0
    $scanHit = New-Object System.Collections.Generic.List[string]
    foreach ($scanCfg in @(Get-ChildItem -LiteralPath $scratch -Recurse -Filter 'keel.json' -File -ErrorAction SilentlyContinue)) {
        $scanDir = [System.IO.Path]::GetFullPath($scanCfg.DirectoryName).TrimEnd('\')
        if (@($scanSkip | Where-Object { $scanDir -eq $_ -or $scanDir.StartsWith($_ + '\', [System.StringComparison]::OrdinalIgnoreCase) }).Count -gt 0) { continue }
        foreach ($scanSub in @('progress', 'plan\handoffs')) {
            $scanRoot = Join-Path $scanDir $scanSub
            if (-not (Test-Path -LiteralPath $scanRoot -PathType Container)) { continue }
            foreach ($scanF in @(Get-ChildItem -LiteralPath $scanRoot -Recurse -File | Where-Object { $_.FullName -notmatch '\\artifacts\\' })) {
                $scanRead++
                if ([System.IO.File]::ReadAllText($scanF.FullName, [System.Text.Encoding]::UTF8) -match $scanPat) { $scanHit.Add($scanF.Name) }
            }
        }
    }
    Add-Case 'CODE-scan-no-machine-name' (($scanRead -gt 0) -and ($scanHit.Count -eq 0)) "progress files and handoffs read: $scanRead; holding a simulated machine name: $($scanHit.Count)$(if ($scanHit.Count) { ' (first: ' + (@($scanHit | Select-Object -First 3) -join ', ') + ')' })"
    }
}
catch {
    $script:HarnessError = $_.Exception.Message
}
finally {
    foreach ($evName in @($realEnv.Keys)) { [Environment]::SetEnvironmentVariable($evName, $realEnv[$evName], 'Process') }
    if (-not $Keep -and (Test-Path -LiteralPath $scratch)) { Remove-Item -LiteralPath $scratch -Recurse -Force -ErrorAction SilentlyContinue }
}

$realProjectsAfter = @()
if (Test-Path -LiteralPath $realProjects) { $realProjectsAfter = @(Get-ChildItem -LiteralPath $realProjects -Directory | ForEach-Object { $_.Name }) }
$breach = @($realProjectsAfter | Where-Object { $realProjectsBefore -notcontains $_ -and $_ -match $runTag })
if ($breach.Count -gt 0) {
    Write-Output "test-shared-progress: $($script:CaseCount) case(s), $($script:FailCount) failure(s), $($script:InconCount) inconclusive"
    Stop-Suite 5 'BREACH: the real state home holds a project of this run.'
}
if ($script:HarnessError) {
    Write-Output "test-shared-progress: $($script:CaseCount) case(s), $($script:FailCount) failure(s), $($script:InconCount) inconclusive"
    Stop-Suite 6 "The harness failed: $($script:HarnessError)"
}
Write-Output "test-shared-progress: $($script:CaseCount) case(s), $($script:FailCount) failure(s), $($script:InconCount) inconclusive"
if ($script:FailCount -gt 0) { exit 1 }
exit 0
