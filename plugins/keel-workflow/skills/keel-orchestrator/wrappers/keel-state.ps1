<#
    keel-state.ps1 - the ONLY writer of keel project state.

    Windows PowerShell 5.1 compatible. ASCII only. Runs from git hooks and Claude Code
    hooks via powershell.exe -NoProfile, which is 5.1 and not the 7.x on pwsh.

    Charter contracts this script exists to enforce:
      P3   a gate is three facts: artifact exists, artifact conforms, verdict recorded
      P4   caps and refusals are exit codes, never prose
      P15  state lives under %USERPROFILE%\.keel and is written only here
      P17  depth is free, roles are not - nesting rules are refused, not warned about
      P18  actor selects evidence, never steps
      P19  a wait names who and when it is re-checked
      P20  the active project is derived from the working directory, never stored
      P21  irreversibility is declared before the act
      P22  every goal is claimed or explicitly unaddressed
      P24  each project records the keel version it was planned under
      P25  a project files signals; it does not edit keel

    Exit codes
      0   ok
      2   CAP-REACHED       iteration cap hit; nothing was incremented or created. The cap is
                            $IterationCap below, raised for ONE phase only by 'lift-cap'
      88  not the owner: in a project that shares its progress, someone other than a phase's
          owner tried to work on it, or to change it once it had started. Nothing was written;
          the message names the owner and 'hand-over'
      89  a concurrent write: another keel command held the write lock past the bounded
          wait ($LockWaitSeconds below), or a file changed after this command read it.
          Nothing more was written; re-running the command is the answer
      90  bad argument, invalid id, an attempt to change something immutable, or a run under
          PowerShell 7
      91  no project resolved, or no state for it
      92  duplicate run order
      93  role or nesting violation
      94  unknown node or undeclared phase
      95  a mandatory answer was not supplied
      96  artifact missing or non-conforming
      97  signal without a citable moment
      98  goal-linkage violation
      99  an outward act did not complete
#>

param(
    [Parameter(Position = 0)][string]$Command,

    [string]$Path,
    [string]$Project,
    [string]$Title,
    [string]$Id,
    [string]$Text,
    [string]$Parent,
    [string]$Next,
    [string]$Groups,
    [string]$Goals,
    [string]$Ws,
    [string]$Phase,
    [string]$Scope,
    [string]$Actor,
    [int]$RunOrder = -1,
    [string]$Repos,
    [string]$Due,
    [string]$PromptPath,
    [string]$Stage,
    [string]$Gate,
    [string]$Verdict,
    [string]$Artifact,
    [string]$WaitingOn,
    [string]$ReviewOn,
    [string]$Trigger,
    [string]$Detail,
    [string]$Kind,
    [string]$Evidence,
    [string]$As,

    # WHAT A 'PROMOTED' RESOLUTION ACTUALLY FIXED: the defect, or one instance of it.
    # Required on PROMOTED and refused on the other two verdicts, which have no fix whose
    # scope could be named. NOT -Scope, which is a phase's scope text at three add-phase
    # and revise-phase sites, and NOT -Shape, whose variable occurs 16 times in this file;
    # both were counted rather than assumed, because PowerShell variable names are
    # case-insensitive and a collision with an existing name is silent.
    [string]$Addresses,
    # A GitHub issue number, for 'adopt-signal'. NOT -Id: 'resolve-signal' validates -Id as
    # ^S\d{4}$, and one flag meaning a signal id on one verb and an integer on another is the
    # ambiguity that produces a wrong call rather than an error. Optional, defaults to 0, so
    # no existing invocation changes (charter P24).
    [int]$Issue = 0,
    # How many extra rounds 'lift-cap' grants one phase. A STRING, validated in that arm, not
    # [int] like -RunOrder and -Issue: under powershell.exe -File, an [int] parameter given
    # 'abc' exits 1 before this script runs - outside the exit-code contract - and given 2.7
    # silently binds 3, which would authorise a round nobody said.
    [string]$Rounds,
    [string]$Reversible,
    [string]$Observable,
    [string]$Tracker,
    [string]$Question,
    [string]$Answer,
    # An append-only dated note on a DELIVERED phase, for 'revise-phase'.
    # Read through $PSBoundParameters there, because -Correction "" must refuse rather than read
    # as absent, which is how every other revise-phase parameter treats an empty string.
    [string]$Correction,
    [string]$Status,
    # A phase's owner, a person id, for 'add-phase' and 'revise-phase'; and the person 'hand-over'
    # hands a phase to. A project that shares its progress only.
    [string]$Owner,
    [string]$To,
    # The phases (W<n>.<p>) and workstreams (W<n>) a phase needs delivered first, comma-separated,
    # for 'add-phase' and 'revise-phase'; 'none' declares no needs.
    [string]$Needs,
    # The order between workstreams, for 'order': -Id <item> with one of -Before <id>, -After <id>,
    # -First or -Last moves one item (or an epic's workstreams, as a block) between its neighbours;
    # -Set <ids> places many at once, in that order.
    [string]$Before,
    [string]$After,
    [switch]$First,
    [switch]$Last,
    [string]$Set,
    [string]$Repo,
    # The repo a signal record's issues moved FROM, for 'signals-relink'. The repo they moved to is
    # -Repo, or the stored destination.
    [string]$From,
    # The reason a finding may be published anyway, for 'signals-push -Apply -Id <id>' and
    # 'resolve-signal -CloseIssue': it clears that one signal's findings and is recorded on it. A
    # string and not a switch, because it carries the reason. NOT -Clear, a switch on two verbs that
    # carries no text, and NOT -Detail, which is resolve-signal's resolution.
    [string]$Clearance,
    # The plan item an accepted item lands in, for 'answer-item -As accepted': a workstream (W<n>) or
    # a phase (W<n>.<p>) in the receiving project's state. For 'resolve-signal -As REFILED', the open
    # signal (S<nnnn>) the resolved one was re-filed as.
    [string]$Into,
    [string]$Name,
    [string]$RepoPath,
    [string]$Branch,
    [switch]$NoGit,
    [switch]$Quarantine,
    [switch]$Cluster,
    [switch]$Apply,
    [switch]$CloseIssue,
    [switch]$Clear,
    [switch]$Allow,
    # A workstream with no planning phase W<n>.0, for 'add-workstream': its one phase's own plan gate
    # carries the plan.
    [switch]$Express,
    # Sets a concluded project back to active, for 'conclude-project'.
    [switch]$Reopen,
    [switch]$Brief,
    # 'status -Actionable': only the lines marked as something to act on (Say -Act), for the
    # session-start hook; nothing on a clean project. 'status -Report' carries the same lines as
    # entries in one JSON document, so the two are not combined.
    [switch]$Actionable,
    # 'status -Report': the status as one JSON document (entries, next, others, unowned, every
    # unfinished phase's reasons, folders, and the stored state), printing nothing else.
    [switch]$Report,
    # 'status -Report -Remote': takes the remote reading plain status takes; without it the report
    # reads nothing over the network.
    [switch]$Remote,
    # 'status -Json' prints the stored state; 'list -Json' prints the projects as JSON.
    [switch]$Json
)

# PowerShell 7 is refused here, before anything is read or written, whatever the verb. Its
# ConvertFrom-Json hands a stored stamp over as a [datetime], so a write under it rewrote a
# committed stamp in UTC. This stays the first statement of the script, so no verb runs
# anything before it.
if ($PSVersionTable.PSEdition -eq 'Core') {
    [Console]::Error.WriteLine("KEEL-STATE: keel-state.ps1 does not run under PowerShell 7 (this is PowerShell $($PSVersionTable.PSVersion)); it is written for Windows PowerShell 5.1. Nothing was read or written. Run the same command with powershell.exe: powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" <verb> ...")
    exit 90
}

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

# ---------------------------------------------------------------- constants --

$KeelHome     = Join-Path $env:USERPROFILE '.keel'
$ProjectsHome = Join-Path $KeelHome 'projects'
$SignalsHome  = Join-Path $KeelHome 'signals'
# The item store: work one project sends another on this machine, one I<nnnn>.json per item, written
# only by 'send' and 'answer-item'. It is this machine's alone, like the signal store: never under a
# project folder, never committed and never pushed, so nothing about an item leaves the machine.
$ItemsHome    = Join-Path $KeelHome 'items'
$ItemTitleMaxChars = 100
# Where this machine's signals are sent: one line, owner/name, written only by 'signals-target'.
# Under the state home on purpose: a fixture that overrides USERPROFILE loses it.
$SignalsTargetFile = Join-Path $KeelHome 'signals-target.txt'
# This machine's code, shown in a published report in place of its name (Get-MachineCode). Under the
# state home for the same reason as the destination: a fixture that overrides USERPROFILE gets its own.
$MachineCodeFile = Join-Path $KeelHome 'machine-code.txt'
$ProjectCodesFile = Join-Path $KeelHome 'project-codes.json'
$ProjectCodePattern = '^proj-[0-9a-f]{8}$'
# The per-machine list of private names. Its format has one home, the comment on section 16 of
# scripts/check-suite-docs.ps1; this wrapper is its second reader (Read-PrivateNameList).
$PrivateNamesFile = Join-Path $KeelHome 'private-names.txt'
$script:PrivateNamesRead    = $false
$script:PrivateNamesMissing = $false
$script:PrivateNameCache    = @()

$IterationCap = 3

# How long a writing command waits for another one writing the same project, or the signal
# store, before it stops with exit 89. The slowest measured hold of a project, a verify verdict
# taking its binding on a state file of about 2.7 MB, is over a second, so this lets several
# queued writers all land. The
# signal store is held longer by 'signals-push -Apply', 'resolve-signal -CloseIssue' and
# 'signals-relink' (its preview too, which reads one issue per record), across their GitHub calls, about a second each (a read-only GitHub API call measured 0.7 to 1 s), so a push of more than about ten signals
# can make a judgement or resolution started meanwhile stop with 89 - refused, never lost.
$LockWaitSeconds = 10

$Actors = @('agent', 'self', 'external')

$Stages = @('planned', 'grounding', 'investigating', 'planning', 'implementing',
            'verifying', 'awaiting-human', 'enacting', 'recording',
            'delivered', 'waiting', 'escalated', 'abandoned')

$GateOrder = @('ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record')

# Where a PASSING verdict leaves the phase: the activity the gate hands over to.
# These live next to $GateOrder so a gate cannot be added without a stage either side.
$GatePassStage = @{
    'ground'      = 'investigating'
    'investigate' = 'planning'
    'plan'        = 'implementing'
    'implement'   = 'verifying'
    'verify'      = 'awaiting-human'
    'human'       = 'enacting'
    'enact'       = 'recording'
    'record'      = 'delivered'
}

# Where a NON-passing verdict leaves it: the gate's own activity. The phase is still
# at that gate and must not advance past it.
$GateHoldStage = @{
    'ground'      = 'grounding'
    'investigate' = 'investigating'
    'plan'        = 'planning'
    'implement'   = 'implementing'
    'verify'      = 'verifying'
    'human'       = 'awaiting-human'
    'enact'       = 'enacting'
    'record'      = 'recording'
}

# The verdicts that pass their gate. Every other verdict in $GateVerdicts holds the
# phase where it is: BLOCKED, REJECTED, FAIL, INCONCLUSIVE, DEFERRED. 'N/A' passes
# because it means the phase has no outward act, not that the gate failed.
$PassingVerdicts = @('DONE', 'APPROVED', 'PASS', 'N/A')

# Stages record-verdict must not move a phase out of. 'waiting' owns the
# waitingOn/reviewOn pair and only clear-waiting may release it (charter P19);
# 'abandoned' is a decision, not a position in the pipeline. 'delivered' is refused
# earlier with exit 90, and 'escalated' is deliberately absent - recording a verdict
# is how an escalated phase resumes.
$StickyStages = @('waiting', 'abandoned')

$GateVerdicts = @{
    'ground'      = @('DONE')
    'investigate' = @('DONE', 'BLOCKED')
    'plan'        = @('APPROVED', 'REJECTED')
    'implement'   = @('DONE')
    'verify'      = @('PASS', 'FAIL', 'INCONCLUSIVE')
    'human'       = @('APPROVED', 'REJECTED')
    'enact'       = @('DONE', 'N/A', 'DEFERRED')
    'record'      = @('DONE')
}

# The artifact each gate is judged on. 'implement' is actor-dependent and 'human'
# happens in chat, so both are resolved at check time rather than listed here.
$GateArtifacts = @{
    'ground'      = 'grounding.md'
    'investigate' = 'investigation.md'
    'plan'        = 'plan.md'
    'verify'      = 'verify-report.md'
    'enact'       = 'enact-record.md'
    'record'      = 'delivery-record.md'
}

# The verify binding; the helpers are under 'verify binding'.
# The two phase-folder files the gates after verify are REQUIRED to write: the enact and
# delivery records.
$BindFolderExempt   = @('enact-record.md', 'delivery-record.md')
# A file created in the phase folder after the verdict counts only if it is one of these.
$BindFolderArtifact = '^(changes-.+\.patch|act-log\.md)$'
$BindCap            = 2000
$BindEmptyTree      = '4b825dc642cb6eb9a060e54bf8d69288fbee4904'
$BindGates          = @('human', 'enact', 'record')
# The project root's tree name. add-repo refuses any name outside ^[A-Za-z0-9][A-Za-z0-9._-]*$,
# so no declared repo can carry it, and the by-path exemptions key on it.
$BindProjectTree    = '(project)'

$GoalStatuses   = @('OPEN', 'UNADDRESSED')
$SignalKinds    = @('unsafe', 'refusal', 'wrong-doc', 'gap', 'friction')
# 'dispatch-write' is written by dispatch-close, for a path written while a helper was out.
$FrictionKinds  = @('correction', 'rework', 'assertion', 'gap', 'stale-doc', 'dispatch-write')
$TrackerKinds   = @('none', 'trello', 'jira', 'github')
$AddressesVals  = @('defect', 'instance')
$ReversibleVals = @('none', 'partial', 'full')
$ObservableVals = @('yes', 'no')
# A phase's kind and a workstream's kind (charter P2, P17). The first of each is the default and is
# never stored, so a record made without one is what it always was.
$PhaseKinds     = @('deliver', 'plan', 'replan')
$WsKinds        = @('delivery', 'planning')

# ------------------------------------------------------------------ helpers --

function Fail {
    # Write-Error would throw under $ErrorActionPreference = 'Stop' and never reach
    # the exit, collapsing every refusal to exit 1. The exit CODE is the contract
    # (charter P4), so the message goes straight to stderr instead.
    param([int]$Code, [string]$Message)
    [Console]::Error.WriteLine("KEEL-STATE: $Message")
    exit $Code
}

# 'status -Actionable' prints only the lines marked -Act at their print site, each with the
# continuation lines printed beside it, which carry the mark too; every other Say prints nothing
# while it runs. Write-Output lines (the phase table) are guarded at their own sites.
# 'status -Report' sets $script:RptOn: then Say prints nothing, and each line marked -Act becomes an
# entry of the report instead, under the -Kind its print site names, its ids read from its own text;
# a continuation line (-More) joins the entry before it. Every other line is kept in
# $script:RptLines, from which the report reads back the next, others and unowned lines. -Kind and
# -More change nothing when the report is off, so every text output is as it was.
$script:SayActOnly = $false
$script:RptOn = $false
$script:RptEntries = New-Object System.Collections.ArrayList
$script:RptLines = New-Object System.Collections.ArrayList
$script:RptRemote = $false
$script:RptRemoteRead = $false
function Say {
    param([string]$Message, [switch]$Act, [string]$Kind = '', [switch]$More)
    if ($script:RptOn) {
        if ($Act) {
            $n = $script:RptEntries.Count
            if ($More -and $n -gt 0) { [void]$script:RptEntries[$n - 1].lines.Add($Message) }
            else {
                $l = New-Object System.Collections.ArrayList
                [void]$l.Add($Message)
                [void]$script:RptEntries.Add([pscustomobject]@{ kind = $Kind; lines = $l })
            }
        } else { [void]$script:RptLines.Add($Message) }
        return
    }
    if ($script:SayActOnly -and -not $Act) { return }
    Write-Output "KEEL: $Message"
}

# The plan ids a line of text names, in order of first appearance and without repeats: goals,
# epics, workstreams, phases (a hand-over's successor such as W5.2b included), signals and items.
function Get-PlanIds {
    param([string]$Text)
    $seen = New-Object 'System.Collections.Generic.List[string]'
    $rx = '(?<![A-Za-z0-9])(?:G\d+|E\d+|W\d+(?:\.\d+[a-z]?)?|S\d{4}|I\d{4})(?![A-Za-z0-9])'
    foreach ($m in [regex]::Matches($Text, $rx)) {
        if (-not $seen.Contains($m.Value)) { $seen.Add($m.Value) }
    }
    return @($seen.ToArray())
}

# STAMPS. Every new stamp carries this machine's UTC offset for that moment, so a stamp read on
# another machine, or after a change of daylight saving, still names one instant. Stamps a
# per-machine state holds from before keel 0.99.0 have no offset and are read as this machine's
# local time (progress files written then carry an offset). A stamp written into
# a committed file is put into UTC first (ConvertTo-SpStamp, handoff), so a shared repo carries no
# zone; a stamp kept only on this machine keeps its offset there, and share-progress, its first
# write into a committed file, puts it into UTC. Stored stamps are never rewritten.
# Every stamp Now made in this run, so the progress writer can tell a stamp made now, which it puts
# into UTC, from one read from a file, which it writes back as it was.
$script:NowMade = New-Object 'System.Collections.Generic.HashSet[string]'
function Now {
    $nwText = [DateTimeOffset]::Now.ToString('yyyy-MM-ddTHH:mm:sszzz', [Globalization.CultureInfo]::InvariantCulture)
    [void]$script:NowMade.Add($nwText)
    return $nwText
}
function Today    { (Get-Date).ToString('yyyy-MM-dd') }

$StampBarePattern = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$'

# A stamp in any of its three forms (bare, offset, Z), or a [datetime], as an instant; $null for
# anything else. A bare stamp is this machine's local time for that moment.
function Get-StampInstant {
    param($SiVal)
    if ($null -eq $SiVal) { return $null }
    # A [datetime] (a stamp a JSON reader parsed, as PowerShell 7's does) is the instant its kind
    # says: UTC for a stamp that had a Z, local for one that had an offset, and local for a bare one.
    if ($SiVal -is [datetime]) {
        if ($SiVal.Kind -eq [DateTimeKind]::Unspecified) { $SiVal = [datetime]::SpecifyKind($SiVal, [DateTimeKind]::Local) }
        return [DateTimeOffset]::new($SiVal)
    }
    if ($SiVal -is [DateTimeOffset]) { return $SiVal }
    # The three forms keel writes, and any other ISO-8601 time that starts like one (fractions of a
    # second, as another host may serialise a time), which TryParse reads as before.
    if ($SiVal -isnot [string] -or $SiVal -notmatch '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}') { return $null }
    if ($SiVal -match $StampBarePattern) {
        $siDt = [datetime]::ParseExact($SiVal, 'yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
        return [DateTimeOffset]::new($siDt, [TimeZoneInfo]::Local.GetUtcOffset($siDt))
    }
    $siOut = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse($SiVal, [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$siOut)) { return $siOut }
    return $null
}

# A stamp in UTC with a Z, for a committed file and for a published report; anything that is not a
# stamp is returned as it was.
function ConvertTo-UtcStamp {
    param($UsVal)
    $usI = Get-StampInstant $UsVal
    if ($null -eq $usI) { return $UsVal }
    return $usI.UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture) + 'Z'
}

# A stamp as this machine's local time, for a display: an offset or a Z is converted and dropped, a
# bare stamp is shown as it is, and anything that is not a stamp is shown as text.
function Format-LocalStamp {
    param($LsVal)
    if ($null -eq $LsVal) { return '' }
    if ($LsVal -is [string] -and $LsVal -match $StampBarePattern) { return $LsVal }
    $lsI = Get-StampInstant $LsVal
    if ($null -eq $lsI) { return [string]$LsVal }
    return $lsI.ToLocalTime().ToString('yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
}

# The local date of a stamp, for a display that shows the date alone; '' for no stamp.
function Format-LocalDate {
    param($LdVal)
    $ldText = Format-LocalStamp $LdVal
    if ($ldText -match '^(\d{4}-\d{2}-\d{2})') { return $Matches[1] }
    return ''
}

function Ensure-Dir {
    param([string]$DirPath)
    if (-not (Test-Path -LiteralPath $DirPath)) {
        New-Item -ItemType Directory -Path $DirPath -Force | Out-Null
    }
    return $DirPath
}

function Require-Param {
    param([string]$Value, [string]$ParamName)
    if ([string]::IsNullOrWhiteSpace($Value)) { Fail 90 "-$ParamName is required for '$Command'." }
}

function Assert-Enum {
    param([string]$Value, [string[]]$Allowed, [string]$ParamName)
    if ($Allowed -notcontains $Value) {
        Fail 90 "-$ParamName '$Value' is not valid. Expected one of: $($Allowed -join ', ')."
    }
}

function Assert-Date {
    param([string]$Value, [string]$ParamName)
    if ($Value -notmatch '^\d{4}-\d{2}-\d{2}$') {
        Fail 90 "-$ParamName '$Value' is not a date. Expected yyyy-MM-dd."
    }
    try { [void][datetime]::ParseExact($Value, 'yyyy-MM-dd', $null) }
    catch { Fail 90 "-$ParamName '$Value' is not a real date." }
}

# Index the property collection by name rather than reading its .Name list: under
# Set-StrictMode, '.Properties.Name' throws on an object with NO properties, and
# a phase's 'gates' object starts empty. Indexing returns $null instead.
function Get-Prop {
    param($Obj, [string]$Name, $Default = $null)
    if ($null -eq $Obj) { return $Default }
    $prop = $Obj.PSObject.Properties[$Name]
    if ($null -ne $prop -and $null -ne $prop.Value) { return $prop.Value }
    return $Default
}

function Set-Prop {
    param($Obj, [string]$Name, $Value)
    if ($null -ne $Obj.PSObject.Properties[$Name]) { $Obj.$Name = $Value }
    else { $Obj | Add-Member -NotePropertyName $Name -NotePropertyValue $Value }
}

function Split-Csv {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return @() }
    return @($Value -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
}

function Read-Json {
    param([string]$FilePath)
    $raw = Get-Content -LiteralPath $FilePath -Raw -Encoding UTF8
    return ($raw | ConvertFrom-Json)
}

# Write-Json re-serialises the whole object, and a writer that imposes ONE fixed on-disk shape
# on whatever it overwrites makes a small edit look like a rewrite: ConvertTo-Json emits CRLF
# on 5.1, and Set-Content -Encoding UTF8 adds a BOM plus a trailing CRLF, so a one-field update
# to a no-BOM/LF keel.json would come back BOM/CRLF with every line reported changed. A
# reviewer of a preview-gated estate cannot see what a command did if every line moved
# (charter P6). The writer preserves what it finds.
#
# NOT preserved: indentation. ConvertTo-Json re-indents unconditionally, so a file some OTHER
# tool formatted still diffs wholesale. Preserving that would mean not re-serialising at all.
#
# Do not 'simplify' this back to Set-Content. That cmdlet cannot write without a BOM on 5.1
# and cannot be told which terminator to use.

function Get-JsonFileShape {
    param([string]$FilePath)

    # The defaults reproduce the fixed shape a writer with no preservation produced, byte for
    # byte, so a file that does not exist yet is written exactly the way it always was
    # (charter P24: contracts widen, they do not shift under an in-flight project).
    $shape = @{ Bom = $true; Eol = "`r`n"; TrailingNewline = $true }

    if (-not (Test-Path -LiteralPath $FilePath)) { return $shape }
    try { $bytes = [System.IO.File]::ReadAllBytes($FilePath) } catch { return $shape }
    if ($bytes.Length -eq 0) { return $shape }

    $shape.Bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)

    $crlfCount = 0
    $lfCount   = 0
    $crCount   = 0
    for ($i = 0; $i -lt $bytes.Length; $i++) {
        if ($bytes[$i] -eq 13) {
            if (($i + 1) -lt $bytes.Length -and $bytes[$i + 1] -eq 10) { $crlfCount++; $i++ }
            else { $crCount++ }
        }
        elseif ($bytes[$i] -eq 10) { $lfCount++ }
    }

    # A re-serialised file cannot keep MIXED terminators line for line - the lines themselves
    # change, and a file can hold CRLF and lone CR together. The dominant terminator wins, ties
    # broken CRLF > LF > CR. Deliberate, not incidental.
    if ($crlfCount -gt 0 -or $lfCount -gt 0 -or $crCount -gt 0) {
        if ($crlfCount -ge $lfCount -and $crlfCount -ge $crCount) { $shape.Eol = "`r`n" }
        elseif ($lfCount -ge $crCount) { $shape.Eol = "`n" }
        else { $shape.Eol = "`r" }
    }

    $lastByte = $bytes[$bytes.Length - 1]
    $shape.TrailingNewline = ($lastByte -eq 10 -or $lastByte -eq 13)
    return $shape
}

# -CheckUnchanged runs the write lock's hash check (Assert-Unchanged, under 'write lock' below)
# AFTER the text is built and immediately before the write. Serialising a large state takes most
# of a second, and a check made before it left that whole second for another writer's change to
# be overwritten unseen.
function Write-Json {
    param([string]$FilePath, $Obj, [switch]$CheckUnchanged)
    Ensure-Dir (Split-Path -Parent $FilePath) | Out-Null

    # [IO.File] is not provider-aware: it resolves a relative path against the .NET current
    # directory, which is NOT PowerShell's location. Set-Content was provider-aware, so this
    # resolution is part of moving off it rather than an extra.
    $fullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($FilePath)

    $shape    = Get-JsonFileShape $fullPath
    $jsonText = $Obj | ConvertTo-Json -Depth 14

    # Normalise to LF first so the result does not depend on what ConvertTo-Json emitted
    # (CRLF on 5.1, measured), then apply the shape found on disk.
    $payloadText = ($jsonText -replace "`r`n", "`n") -replace "`r", "`n"
    if ($shape.Eol -ne "`n") { $payloadText = $payloadText.Replace("`n", $shape.Eol) }
    if ($shape.TrailingNewline) { $payloadText += $shape.Eol }

    $encoder = New-Object System.Text.UTF8Encoding($shape.Bom)
    if ($CheckUnchanged) { Assert-Unchanged $FilePath }
    [System.IO.File]::WriteAllText($fullPath, $payloadText, $encoder)
}

# Write-Json preserves the shape it finds and so cannot be used for a file that must NEVER
# carry a BOM. Set-Content -Encoding UTF8 emits one under Windows PowerShell 5.1 (first
# bytes EF BB BF), and a preserved BOM is just as fatal in a JSON request
# body handed to an HTTP API. Anything that leaves the machine is written here instead.
function Write-TextNoBom {
    # $Payload, not $Text: the script's own param() block has a [string]$Text, and a local
    # of that name IS that parameter, because variable names are case-insensitive. Harmless
    # here - both are [string] - but the rule is zero tolerance because the harmless cases are
    # what teach you to write the harmful one.
    param([string]$FilePath, [string]$Payload)
    Ensure-Dir (Split-Path -Parent $FilePath) | Out-Null
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($FilePath, $Payload, $enc)
}

# -------------------------------------------------------------- write lock --
# Two keel commands writing the same file at overlapping moments used to lose one of the two
# writes while both reported success: each read the whole file, changed its copy and wrote the
# whole file back. Every read-modify-write now runs under a lock taken BEFORE the read and let go
# after the write, so a second writer waits, then reads the first one's result.
#
# THE LOCK IS A NAMED MUTEX, one per guarded target: a project's state path, which also covers
# that project's keel.json, or the signal folder. Chosen by measurement across separate
# powershell.exe processes, beside a lock file opened with FileShare.None: both worked; the
# mutex waits natively, leaves no file behind, and a holder that dies while another process waits
# surfaces as AbandonedMutexException, which hands ownership over, so a killed command never
# blocks the next one. Global\ so that every logon session on the machine shares it; an account
# that is not an administrator can create one. A mutex is owned by a THREAD, which is why the
# dispatch below lets go in a finally: a command run in-process by a caller that keeps running
# would otherwise keep the lock until that caller exits.
#
# scripts/test-concurrent-writes.ps1 computes the same name to hold the lock itself. A DECLARED
# coupling: change the prefix or the hashing here and change it there.
#
# THE HASH CHECK is the second line. A command records the SHA-256 of each file it reads for a
# rewrite and, once its new text is built, checks again immediately before writing, refusing if
# the file has moved. Between two copies of this wrapper that cannot happen under the lock; it is
# what notices a writer that takes no lock, such as an older copy of keel. It cannot notice a
# change landing in the instant between that last check and the write, nor one written AFTER this
# command has written, and nothing on this side can, while an older copy can still write.
$script:WriteLocks  = @{}
$script:ReadShas    = @{}
$script:WrittenList = New-Object System.Collections.Generic.List[string]

function Get-ContentSha {
    param([string]$FilePath)
    if (-not (Test-Path -LiteralPath $FilePath)) { return '' }
    $csAlg = [System.Security.Cryptography.SHA256]::Create()
    try { return (-join ($csAlg.ComputeHash([System.IO.File]::ReadAllBytes($FilePath)) | ForEach-Object { $_.ToString('x2') })) }
    finally { $csAlg.Dispose() }
}

function Get-FullPathKey {
    param([string]$FilePath)
    return [System.IO.Path]::GetFullPath($FilePath).ToLowerInvariant()
}

function Get-WriteLockName {
    param([string]$Target)
    $wlAlg = [System.Security.Cryptography.SHA256]::Create()
    try { $wlHex = -join ($wlAlg.ComputeHash([System.Text.Encoding]::UTF8.GetBytes((Get-FullPathKey $Target))) | ForEach-Object { $_.ToString('x2') }) }
    finally { $wlAlg.Dispose() }
    return ('Global\keel-write-' + $wlHex)
}

# Every 89 says what this command had already written, so the message stays true whichever write
# it stops at.
function Get-WrittenNote {
    if ($script:WrittenList.Count -eq 0) { return 'Nothing was written.' }
    return "This command had already written $($script:WrittenList -join ', '); nothing more was written."
}

function Enter-WriteLock {
    param([string]$Target, [string]$What)
    $elName = Get-WriteLockName $Target
    if ($script:WriteLocks.ContainsKey($elName)) { return }
    $elMutex = $null
    try { $elMutex = [System.Threading.Mutex]::new($false, $elName) }
    catch [System.UnauthorizedAccessException] {
        Fail 89 "The write lock for $What exists but this process may not open it; most likely another user or an elevated session created it and is still running. $(Get-WrittenNote) Re-run the command when that session has finished."
    }
    $elGot = $false
    try { $elGot = $elMutex.WaitOne([TimeSpan]::FromSeconds($LockWaitSeconds)) }
    catch [System.Threading.AbandonedMutexException] { $elGot = $true }
    if (-not $elGot) {
        $elMutex.Dispose()
        Fail 89 "Another keel command is writing $What and did not finish within $LockWaitSeconds seconds. $(Get-WrittenNote) Re-run the command."
    }
    $script:WriteLocks[$elName] = $elMutex
}

function Exit-WriteLocks {
    foreach ($xlMutex in @($script:WriteLocks.Values)) {
        try { $xlMutex.ReleaseMutex() } catch { }
        $xlMutex.Dispose()
    }
    $script:WriteLocks.Clear()
}

function Save-ReadSha {
    param([string]$FilePath)
    $script:ReadShas[(Get-FullPathKey $FilePath)] = Get-ContentSha $FilePath
}

# A path never recorded is not checked: a file this command creates has no earlier reading.
function Assert-Unchanged {
    param([string]$FilePath)
    $auKey = Get-FullPathKey $FilePath
    if (-not $script:ReadShas.ContainsKey($auKey)) { return }
    if ((Get-ContentSha $FilePath) -ne $script:ReadShas[$auKey]) {
        Fail 89 "'$(Split-Path -Leaf $FilePath)' changed after this command read it, so writing now would erase another command's write. $(Get-WrittenNote) Re-run the command."
    }
}

function Write-GuardedJson {
    param([string]$FilePath, $Obj)
    Write-Json $FilePath $Obj -CheckUnchanged
    Save-ReadSha $FilePath
    $script:WrittenList.Add((Split-Path -Leaf $FilePath))
}

# A signal rewrite made AFTER a GitHub call never refuses: refusing would leave a live outward act
# with no local record of it. Under the store lock it re-reads the file and copies onto it only the
# fields that record the call, so a change another writer made meanwhile survives as well.
function Write-SignalFields {
    param([string]$FilePath, $SigObj, [string[]]$Fields)
    $sfFresh = $null
    try { $sfFresh = Read-Json $FilePath } catch { $sfFresh = $null }
    if ($null -eq $sfFresh) { $sfFresh = $SigObj }
    else {
        foreach ($sfField in $Fields) { Set-Prop $sfFresh $sfField $SigObj.PSObject.Properties[$sfField].Value }
    }
    Write-Json $FilePath $sfFresh
    Save-ReadSha $FilePath
    $script:WrittenList.Add((Split-Path -Leaf $FilePath))
}

# ------------------------------------------------------------ id validation --

function Assert-GoalId {
    param([string]$Value)
    if ($Value -notmatch '^G\d+$') { Fail 90 "-Id '$Value' is not a goal id. Expected G<n>, e.g. G1." }
}

function Assert-EpicId {
    param([string]$Value)
    if ($Value -notmatch '^E\d+$') { Fail 90 "-Id '$Value' is not an epic id. Expected E<n>, e.g. E3." }
}

function Test-WsClaiming {
    # Whether a node counts as claiming its goals. An ABANDONED workstream does not. The
    # one definition for 'status', 'goal-coverage' and 'set-goal-status', which would otherwise
    # state one fact three ways (charter P10).
    param($WsNode)
    return ($WsNode.role -eq 'workstream' -and (Get-Prop $WsNode 'status' '') -ne 'ABANDONED')
}

function Assert-WsNotAbandoned {
    # ABANDONED is terminal. Every verb that could move, revise or rewrite a phase beneath one, or
    # rewrite the workstream itself, stops here, or 'status' names as next a phase beneath a
    # workstream 'tree' calls ABANDONED. note-friction and open-question still write: they add, and
    # move nothing.
    param($WsNode)
    if ($null -ne $WsNode -and (Get-Prop $WsNode 'status' '') -eq 'ABANDONED') {
        Fail 90 "Workstream '$($WsNode.id)' is ABANDONED and cannot be changed: $(Get-Prop $WsNode 'abandonedReason' ''). New work takes a new workstream."
    }
}

function Assert-WsId {
    param([string]$Value, [string]$ParamName = 'Id')
    if ($Value -notmatch '^W\d+$') { Fail 90 "-$ParamName '$Value' is not a workstream id. Expected W<n>, e.g. W4." }
}

function Assert-PhaseId {
    param([string]$Value)
    if ($Value -notmatch '^W\d+\.\d+[a-z]?$') {
        Fail 90 "-Phase '$Value' is not a phase id. Expected W<n>.<p> with an optional single lowercase letter, e.g. W4.2 or W4.5b."
    }
}

function Ws-Of-Phase {
    param([string]$PhaseId)
    return ($PhaseId -split '\.')[0]
}

# ----------------------------------------------------- project resolution ----
# P20: derived from the working directory, never stored.

# The main checkout of a linked git worktree, or $null. A linked worktree's '.git' is a FILE
# reading 'gitdir: <common git dir>/worktrees/<name>', where the common git dir is the main
# checkout's '.git' folder. Read from that file alone, with no git process, because this runs on
# every command. A submodule's '.git' file names '<...>/.git/modules/<name>' and is not taken; nor
# is a worktree of a bare repo, whose common git dir is not a '.git' folder; nor a '.git' folder.
# keel-index.ps1 (keel-project) holds a copy of this function, for the index's title; change both.
function Get-WorktreeMain {
    param([string]$WtDir)
    $wtGit = Join-Path $WtDir '.git'
    if (-not (Test-Path -LiteralPath $wtGit -PathType Leaf)) { return $null }
    $wtLine = ''
    try { $wtLine = [string](@([System.IO.File]::ReadAllLines($wtGit)) | Select-Object -First 1) } catch { return $null }
    if ($wtLine -notmatch '^gitdir:\s*(.+?)\s*$') { return $null }
    $wtTarget = $Matches[1]
    try {
        if (-not [System.IO.Path]::IsPathRooted($wtTarget)) { $wtTarget = Join-Path $WtDir $wtTarget }
        $wtTarget = [System.IO.Path]::GetFullPath($wtTarget).TrimEnd('\', '/')
    } catch { return $null }
    $wtWorktrees = Split-Path -Parent $wtTarget
    if ([string]::IsNullOrWhiteSpace($wtWorktrees) -or (Split-Path -Leaf $wtWorktrees) -ne 'worktrees') { return $null }
    $wtCommon = Split-Path -Parent $wtWorktrees
    if ([string]::IsNullOrWhiteSpace($wtCommon) -or (Split-Path -Leaf $wtCommon) -ne '.git') { return $null }
    $wtMain = Split-Path -Parent $wtCommon
    if ([string]::IsNullOrWhiteSpace($wtMain)) { return $null }
    return $wtMain
}

# A project's name is its folder's name; in a linked git worktree (Get-WorktreeMain) it is the main
# checkout's folder name, so the copy reads and writes the project it is a copy of. The root stays
# the folder resolved, so progress/, the handoffs and a relative repo path in keel.json are read
# and written in the copy being edited. Worktree is the main checkout's path, or $null.
function Resolve-Project {
    param([string]$StartPath)

    $dir = $StartPath
    if ([string]::IsNullOrWhiteSpace($dir)) { $dir = (Get-Location).Path }
    if (-not (Test-Path -LiteralPath $dir)) { Fail 90 "-Path '$dir' does not exist." }
    $dir = (Resolve-Path -LiteralPath $dir).Path

    while ($true) {
        $cfg = Join-Path $dir 'keel.json'
        if (Test-Path -LiteralPath $cfg) {
            # Whether it shares its progress through its repo (see 'shared progress'). An
            # unreadable keel.json reads as not sharing, and every verb that needs it says so.
            $rpMain = Get-WorktreeMain $dir
            $rpSlug = if ($null -ne $rpMain) { Split-Path -Leaf $rpMain } else { Split-Path -Leaf $dir }
            $rpCfg = $null
            try { $rpCfg = Read-Json $cfg } catch { $rpCfg = $null }
            if ($null -ne $rpCfg -and [string](Get-Prop $rpCfg 'progress' '') -eq 'repo') { $script:SpRoots[$rpSlug] = $dir }
            return [pscustomobject]@{
                Slug       = $rpSlug
                Root       = $dir
                ConfigPath = $cfg
                Worktree   = $rpMain
            }
        }
        $parentDir = Split-Path -Parent $dir
        if ([string]::IsNullOrWhiteSpace($parentDir) -or $parentDir -eq $dir) { return $null }
        $dir = $parentDir
    }
}

# The line 'resolve' and 'status' print in a linked worktree, as text with its indent.
function Get-WorktreeLine {
    param($WlProj)
    return "  this folder is a linked git worktree of the main checkout at '$($WlProj.Worktree)': the project is '$($WlProj.Slug)', the main checkout's, and what keel writes in the project folder lands in this copy."
}

function Resolve-ProjectOrFail {
    param([string]$StartPath)
    $p = Resolve-Project -StartPath $StartPath
    if ($null -eq $p) {
        Fail 91 "No keel project here. Walked up from '$(if ($StartPath) { $StartPath } else { (Get-Location).Path })' and found no keel.json. Run 'init-project' in the project folder, or cd into one."
    }
    return $p
}

function Get-StatePath { param([string]$Slug) Join-Path (Join-Path $ProjectsHome $Slug) 'state.json' }
# In a project that shares its progress the artifacts are committed with it, under
# progress/phases/<id>/artifacts/; the per-machine phase folder stays as this machine's scratch.
function Get-PhaseDir  {
    param([string]$Slug, [string]$PhaseId)
    if (Test-SharedProgress $Slug) { return (Join-Path (Join-Path (Join-Path (Get-ProgressDir $Slug) 'phases') $PhaseId) 'artifacts') }
    Join-Path (Join-Path (Join-Path $ProjectsHome $Slug) 'phases') $PhaseId
}

# -ForWrite on every read that a Write-State follows: the lock is taken before the read, so a
# second writer waits and then reads the first one's result. A read that misses it still cannot
# lose a write - Write-State takes the lock and the hash check refuses - it is refused instead.
function Read-State {
    param([string]$Slug, [switch]$ForWrite)
    $sp = Get-StatePath $Slug
    if ($ForWrite) { Enter-WriteLock $sp "project '$Slug'" }
    if (Test-SharedProgress $Slug) {
        $rsShared = Read-SharedState $Slug
        if ($ForWrite) {
            # The read-time check runs before every write too, so a person writing into a broken
            # whole hears about it. Written to the console directly, never through Say: Say is
            # Write-Output, and every writing arm assigns this function's result to $state, which
            # would then hold the warning lines as well as the state.
            foreach ($rsLine in @((Get-SpMergeProblems $Slug $rsShared).Lines)) { [Console]::Out.WriteLine("KEEL:   WARNING: after a merge, $rsLine") }
            [void](Get-SpWriter $Slug)
        }
        return $rsShared
    }
    if (-not (Test-Path -LiteralPath $sp)) {
        Fail 91 "No state for project '$Slug'. Expected '$sp'. Run 'init-project' first."
    }
    Save-ReadSha $sp
    return (Read-Json $sp)
}

function Write-State {
    param([string]$Slug, $State)
    $wsPath = Get-StatePath $Slug
    Enter-WriteLock $wsPath "project '$Slug'"
    if (Test-SharedProgress $Slug) { [void](Write-SharedState $Slug $State); return }
    Set-Prop $State 'updated' (Now)
    Write-GuardedJson $wsPath $State
}
# --------------------------------------------------------- shared progress --
# A project whose keel.json says "progress": "repo" keeps its progress in its own repo, under
# progress/, one small JSON file per item and per entry, each naming its author (charter P15, as
# amended). Read-State and Write-State are the only doors to state, so this layout sits behind
# them: the reader builds the same object state.json holds, and the writer compares that object
# with what was read and writes only what changed. No verb decides anything differently.
#
# THE FILES: project.json; people/<person id>.json; goals/<id>.json; nodes/<id>.json;
# phases/<id>/phase.json (what the phase is) and run.json (where it got to); one file per entry
# under phases/<id>/gates/<gate>/, friction/, questions/, corrections/ and cap-lifts/;
# phases/<id>/artifacts/, the gate artifacts; closed/<workstream id>.json, a closed or abandoned
# workstream's phases folded into one file; acks/, one file per version acknowledgement. Every
# file carries 'by' (a person id), 'machine' (the writing machine's code, from Get-MachineCode,
# never its computer name) and 'at', a stamp (see STAMPS below); on a file that is
# rewritten they name the LAST writer, and git history names the earlier ones. The fields of each
# kind are in New-SpForm and New-SpGateForm, and nowhere else.
#
# WHAT A VERB CAN DO TO STATE, read in every writing arm, is what makes a comparison enough: an
# item is rewritten in place; an entry list only grows at its end; a gate is replaced wholesale.
# So a changed item is one rewritten file, each new list element one new entry file, and a
# replaced gate one new gate entry. A list that SHRANK is a change this writer cannot store, and
# it refuses rather than guess.
#
# AN ENTRY'S NAME is '<UTC instant>-<person id>-<4 hex>.json', so two people's entries never share
# a name and never conflict at a merge. Where this writer already has an entry in that folder in
# that second, the hex digits go above the highest there, so one writer's entries sort in the
# order written; across people, one second sorts by person id. An ITEM's name is its id, so two
# people taking one id write one name, which git reports as a conflict at the second pull.
#
# STAMPS. Every verb stamps with (Now), which carries this machine's offset. A stamp this run made
# is put into UTC with a Z when it is written to a file (ConvertTo-SpStamp), so the repo carries no
# zone; a stamp read from a progress file, bare or not, is written back as it was, and an export
# (share-progress) puts every stamp of the per-machine state, bare or not, into UTC. Stamps are
# compared as instants (Get-SpInstant), never as text, and shown in local time (Format-LocalStamp).
#
# ONE WRITE IS SEVERAL FILES, in a fixed order: every file to be replaced or removed is first
# checked against the text this command read, and any that moved refuses with 89 before anything
# is written; then new entries, then items (run.json after phase.json), then a fold, then the
# files the fold replaces are removed. No transaction spans several files, so a crash part-way can
# leave an entry whose item was not advanced, or a fold beside the files it replaces, which a
# reader shows twice until the command is re-run.
#
# THE LOCK is the mutex named for the per-machine state.json path, as for a per-machine project,
# so one lock per project per machine covers every file here and scripts/test-concurrent-writes.ps1
# computes the same name. Read-only verbs take no lock, as before.
#
# FOLD FILES ARE READ ON EVERY COMMAND: 'status' prints each phase's run order and actor, finished
# phases included, and a node's phaseStages holds only the stage. Measured on a project of 52
# closed workstreams: the fold files read and parse in about the time its one state.json did.

$SpEntryKinds = [ordered]@{ friction = 'friction'; questions = 'questions'; corrections = 'corrections'; capLifts = 'cap-lifts' }
$SpClosedStatuses = @('DELIVERED', 'ABANDONED')
$SpPhaseKeys = @('id', 'ws', 'scope', 'actor', 'runOrder', 'repos', 'due', 'promptPath', 'stage', 'waitingOn', 'reviewOn', 'iterations')
$script:SpRoots = @{}
$script:SpCtx = @{}
# A person file Get-SpWriter found listing this machine by its computer name, per project: the
# move to its code that this command's write makes (Write-SharedState, handoff).
$script:SpSwap = @{}

function Test-SharedProgress { param([string]$SpSlug) return $script:SpRoots.ContainsKey($SpSlug) }
function Get-ProgressDir { param([string]$SpSlug) return (Join-Path $script:SpRoots[$SpSlug] 'progress') }

# THE PATCH RULE. A gate's patch is committed under progress/phases/<id>/artifacts/, and where git
# treats it as text and core.autocrlf is on, a CRLF patch is stored with its carriage returns
# stripped and no longer applies. Measured in a scratch repo with autocrlf on: a 3-line CRLF patch
# stored 0 CR LF pairs with no .gitattributes and 0 under '* text=auto', and 3 under this rule.
# share-progress writes it into the project's .gitattributes; status warns where it is missing.
$SpPatchRule = 'progress/**/*.patch -text'

function Get-SpPatchRuleLines {
    # The status warning for a project that shares its progress, as text with no prefix; empty when
    # git reads a progress patch as not text. Keyed on 'git check-attr', never on the file's text, so
    # any rule that covers the path counts ('*.patch -text' does). The probe path need not exist:
    # check-attr reads attributes for a path, so one call answers for every patch the layout writes.
    # Nothing when git is not found, the call fails or its output does not parse: status fails open.
    param($PrProj)
    $prProbe = 'progress/phases/W1.1/artifacts/changes-repo.patch'
    $prRes = Invoke-Native -Exe 'git' -Arguments @('-C', $PrProj.Root, 'check-attr', 'text', '--', $prProbe) -NativeSplitStderr
    if ($prRes.NotFound -or $prRes.Code -ne 0) { return @() }
    $prLine = [string](@($prRes.Output | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }) | Select-Object -First 1)
    if ($prLine -notmatch ': text: (\S+)\s*$') { return @() }
    $prVal = $Matches[1]
    if ($prVal -eq 'unset') { return @() }
    return @("git would store this project's committed patches as text: 'git check-attr text' reads '$prVal' for $prProbe, so where core.autocrlf is on a patch is committed with its carriage returns stripped. Add this line to the .gitattributes in the project's top folder: $SpPatchRule")
}

# A stamp as it is written into a progress file: in UTC with a Z when this run made it (Now) or it
# is a [datetime]; any other stamp, one read from a progress file, bare, with an offset or with a Z,
# is written back exactly as it was read. While share-progress exports a per-machine state
# ($script:SpUtcAll), every stamp goes into UTC, bare or with an offset: a stamp kept only on this
# machine was never committed, so the export is its first write into a committed file. Anything
# that is not a stamp is returned as it was.
$script:SpUtcAll = $false
$StampOffsetPattern = '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$'
function ConvertTo-SpStamp {
    param($SpVal)
    if ($SpVal -is [datetime]) { return (ConvertTo-UtcStamp $SpVal) }
    if ($SpVal -isnot [string]) { return $SpVal }
    if ($script:NowMade.Contains($SpVal)) { return (ConvertTo-UtcStamp $SpVal) }
    if ($script:SpUtcAll -and ($SpVal -match $StampBarePattern -or $SpVal -match $StampOffsetPattern)) { return (ConvertTo-UtcStamp $SpVal) }
    return $SpVal
}

# A stamp as an instant, for comparing - never the text, because text order and time order differ
# across offsets. $null for anything that is not a stamp.
function Get-SpInstant {
    param($SpVal)
    return (Get-StampInstant $SpVal)
}

function Get-SpTicks {
    param($SpVal)
    $spI = Get-SpInstant $SpVal
    if ($null -eq $spI) { return [long]0 }
    return $spI.UtcTicks
}

# A copy of a value with every stamp in its progress-file form (ConvertTo-SpStamp) and every
# dictionary made an object, so two copies of one value serialise alike whatever built them.
function ConvertTo-SpValue {
    param($SpVal)
    if ($null -eq $SpVal) { return $null }
    if ($SpVal -is [string] -or $SpVal -is [datetime]) { return (ConvertTo-SpStamp $SpVal) }
    if ($SpVal -is [System.Collections.IDictionary]) {
        $spOut = [ordered]@{}
        foreach ($spK in @($SpVal.Keys)) { $spOut[[string]$spK] = ConvertTo-SpValue $SpVal[$spK] }
        return [pscustomobject]$spOut
    }
    if ($SpVal -is [System.Management.Automation.PSCustomObject]) {
        $spOut = [ordered]@{}
        foreach ($spP in @($SpVal.PSObject.Properties)) { $spOut[$spP.Name] = ConvertTo-SpValue $spP.Value }
        return [pscustomobject]$spOut
    }
    if ($SpVal -is [System.Collections.IEnumerable]) {
        $spList = New-Object System.Collections.Generic.List[object]
        foreach ($spE in $SpVal) { $spList.Add((ConvertTo-SpValue $spE)) }
        return ,$spList.ToArray()
    }
    return $SpVal
}

function Get-SpJson { param($SpObj) return ($SpObj | ConvertTo-Json -Depth 14 -Compress) }

# The fields of each kind of file, in order, built from the object a verb holds. A field the kind
# always carries is written as null where unset. 'by', 'machine', 'at' and 'source' are added by
# New-SpFileObj. -SpOwner is the owner a phase with none is given: its writer.
function New-SpForm {
    param([string]$SpKind, $SpObj, [string]$SpOwner)
    $spF = [ordered]@{}
    $spNames = switch ($SpKind) {
        'project'     { @('title', 'created', 'status') }
        'goal'        { @('id', 'text', 'status', 'statusReason', 'statusSetAt', 'created') }
        'node'        { @('id', 'role', 'title', 'parent', 'goals') }
        'decl'        { @('id', 'ws', 'scope', 'actor', 'runOrder', 'repos', 'due', 'promptPath', 'created', 'revisedAt', 'owner', 'needs', 'continues') }
        'run'         { @('stage', 'waitingOn', 'reviewOn', 'iterations', 'abandonedReason') }
        'friction'    { @('kind', 'detail') }
        'questions'   { @('question', 'answer', 'resolvedBy') }
        'corrections' { @('text') }
        'capLifts'    { @('rounds', 'afterIteration', 'words') }
        'ack'         { @('from', 'to', 'detail') }
        default       { throw "There is no progress-file form for '$SpKind'." }
    }
    if ($SpKind -eq 'project') { $spF['schema'] = 2 }
    foreach ($spN in $spNames) {
        $spV = $null
        $spP = $SpObj.PSObject.Properties[$spN]
        if ($null -ne $spP) { $spV = $spP.Value }
        if ($SpKind -eq 'decl' -and $null -eq $spV -and $spN -eq 'owner') { $spV = $SpOwner }
        if (@('goals', 'repos', 'needs') -contains $spN) {
            if ($null -eq $spV) { $spV = @() } else { $spV = @($spV) }
        }
        $spF[$spN] = $spV
    }
    if ($SpKind -eq 'node') {
        if ([string](Get-Prop $SpObj 'role' '') -eq 'epic') { $spF['groups'] = Get-Prop $SpObj 'groups' $null }
        else { $spF['status'] = Get-Prop $SpObj 'status' $null }
        foreach ($spN in @('created', 'revisedAt', 'closedAt', 'abandonedReason', 'abandonedAt')) { $spF[$spN] = Get-Prop $SpObj $spN $null }
        # The order and a workstream's needs, only when the node carries them, so a project that
        # places nothing writes HEAD's bytes. A cleared list of needs keeps its key (an empty list),
        # which is what tells a cleared list from one an older keel dropped (Get-OrderDropLines).
        if ($null -ne (Get-OrderValue $SpObj)) { $spF['order'] = Get-OrderValue $SpObj }
        if ($null -ne $SpObj.PSObject.Properties['needs']) { $spF['needs'] = @(@($SpObj.needs) | Where-Object { $null -ne $_ }) }
        # A workstream's kind, only when it is not the default, for the same reason.
        if ([string](Get-Prop $SpObj 'kind' '')) { $spF['kind'] = [string](Get-Prop $SpObj 'kind' '') }
    }
    # Why and when a project was concluded or reopened (conclude-project), only when the state holds
    # them, so a project never concluded writes HEAD's bytes.
    if ($SpKind -eq 'project') {
        foreach ($spN in @('statusReason', 'statusSetAt')) {
            $spV = Get-Prop $SpObj $spN $null
            if ($null -ne $spV) { $spF[$spN] = $spV }
        }
    }
    # A goal's earlier wordings, only when it holds them, so a goal never reworded writes HEAD's bytes.
    if ($SpKind -eq 'goal' -and $null -ne $SpObj.PSObject.Properties['revisions']) { $spF['revisions'] = @(@($SpObj.revisions) | Where-Object { $null -ne $_ }) }
    if ($SpKind -eq 'decl' -and $null -ne (Get-OrderValue $SpObj)) { $spF['order'] = Get-OrderValue $SpObj }
    if ($SpKind -eq 'decl' -and [string](Get-Prop $SpObj 'kind' '')) { $spF['kind'] = [string](Get-Prop $SpObj 'kind' '') }
    if ($SpKind -eq 'run' -and [string](Get-Prop $SpObj 'stage' '') -eq 'handed-over') {
        $spF['handedOverTo'] = Get-Prop $SpObj 'handedOverTo' $null
        $spF['handOverReason'] = Get-Prop $SpObj 'handOverReason' $null
    }
    return (ConvertTo-SpValue $spF)
}

function New-SpGateForm {
    # A gate entry: a gate's own fields only at that gate, and only where record-verdict wrote them.
    param([string]$SpGate, $SpObj)
    $spF = [ordered]@{ gate = $SpGate; verdict = (Get-Prop $SpObj 'verdict' $null); artifact = (Get-Prop $SpObj 'artifact' $null) }
    $spOwn = @()
    if ($SpGate -eq 'enact') { $spOwn = @('reversible', 'observable', 'bindingCheck') }
    elseif ($SpGate -eq 'verify') { $spOwn = @('binding') }
    elseif (@('human', 'record') -contains $SpGate) { $spOwn = @('bindingCheck') }
    foreach ($spN in $spOwn) {
        if ($null -ne $SpObj.PSObject.Properties[$spN]) { $spF[$spN] = $SpObj.PSObject.Properties[$spN].Value }
    }
    return (ConvertTo-SpValue $spF)
}

function Get-SpGateSig {
    param([string]$SpGate, $SpObj)
    return ((Get-SpJson (New-SpGateForm $SpGate $SpObj)) + '|' + [string](ConvertTo-SpStamp (Get-Prop $SpObj 'at' '')))
}

function New-SpFileObj {
    # A file's contents: its fields, then who wrote it, from where and when.
    param($SpForm, [string]$SpBy, [string]$SpMachine, [string]$SpAt, [bool]$SpExported)
    $spO = [ordered]@{}
    foreach ($spP in @($SpForm.PSObject.Properties)) { $spO[$spP.Name] = $spP.Value }
    $spO['by'] = $SpBy
    $spO['machine'] = $SpMachine
    $spO['at'] = $SpAt
    if ($SpExported) { $spO['source'] = 'export' }
    return [pscustomobject]$spO
}

function Write-SpFile {
    # UTF-8 with no byte-order mark, LF, one trailing newline: the same bytes on every machine, so a
    # file nobody changed never shows in a diff.
    param([string]$SpFull, $SpObj)
    Ensure-Dir (Split-Path -Parent $SpFull) | Out-Null
    $spText = (($SpObj | ConvertTo-Json -Depth 14) -replace "`r`n", "`n") -replace "`r", "`n"
    [System.IO.File]::WriteAllText($SpFull, $spText + "`n", (New-Object System.Text.UTF8Encoding($false)))
}

function Read-SpFile {
    param([string]$SpFull, $SpContext)
    $spText = $null
    try { $spText = [System.IO.File]::ReadAllText($SpFull, [System.Text.Encoding]::UTF8) }
    catch { Fail 90 "Could not read the progress file '$SpFull': $($_.Exception.Message)" }
    $spObj = $null
    try { $spObj = $spText | ConvertFrom-Json } catch { $spObj = $null }
    if ($null -eq $spObj) { Fail 90 "The progress file '$SpFull' is not a JSON object. Restore it from the project's git history, then re-run." }
    if ($null -ne $SpContext) { $SpContext.Texts[(Get-FullPathKey $SpFull)] = $spText }
    return $spObj
}

function Split-SpMeta {
    # The object a verb sees, and the writer's fields kept aside. -KeepAt leaves 'at' in the object
    # as well, for an entry, where it is also the entry's own time.
    param($SpObj, [string[]]$SpDrop, [switch]$KeepAt)
    $spMeta = [ordered]@{ by = $null; machine = $null; at = $null; source = $null }
    $spOut = [ordered]@{}
    foreach ($spP in @($SpObj.PSObject.Properties)) {
        if ($spMeta.Contains($spP.Name)) {
            $spMeta[$spP.Name] = $spP.Value
            if ($spP.Name -eq 'at' -and $KeepAt) { $spOut['at'] = $spP.Value }
            continue
        }
        if (@($SpDrop) -contains $spP.Name) { continue }
        $spOut[$spP.Name] = $spP.Value
    }
    return @{ Obj = [pscustomobject]$spOut; Meta = [pscustomobject]$spMeta }
}

function New-SpEntryName {
    param([string]$SpAt, [string]$SpBy, [string]$SpFolder, [hashtable]$SpTaken)
    $spI = Get-SpInstant $SpAt
    if ($null -eq $spI) { $spI = [DateTimeOffset]::Now }
    $spStem = $spI.UtcDateTime.ToString('yyyyMMddTHHmmss', [Globalization.CultureInfo]::InvariantCulture) + 'Z-' + $SpBy + '-'
    $spMax = -1
    $spStemKey = 'stem|' + (Get-FullPathKey (Join-Path $SpFolder $spStem))
    if ($SpTaken.ContainsKey($spStemKey)) { $spMax = [int]$SpTaken[$spStemKey] }
    if (Test-Path -LiteralPath $SpFolder -PathType Container) {
        foreach ($spEx in @(Get-ChildItem -LiteralPath $SpFolder -Filter "$spStem*.json" -File)) {
            if ($spEx.Name -match '-([0-9a-f]{4})\.json$') { $spMax = [Math]::Max($spMax, [Convert]::ToInt32($Matches[1], 16)) }
        }
    }
    for ($spTry = 0; $spTry -lt 300; $spTry++) {
        $spHex = if ($spMax -ge 0 -and $spMax -lt 65535) { $spMax + 1 + $spTry } else { Get-Random -Minimum 0 -Maximum 32768 }
        if ($spHex -gt 65535) { $spHex = Get-Random -Minimum 0 -Maximum 65536 }
        $spFull = Join-Path $SpFolder ($spStem + ('{0:x4}' -f $spHex) + '.json')
        $spKey = Get-FullPathKey $spFull
        if (-not $SpTaken.ContainsKey($spKey) -and -not (Test-Path -LiteralPath $spFull)) {
            $SpTaken[$spKey] = $true
            $SpTaken[$spStemKey] = $spHex
            return $spFull
        }
    }
    Fail 90 "Could not choose a free entry name under '$SpFolder'."
}

function New-SpContext {
    param([string]$SpDir)
    return @{
        Dir = $SpDir; Texts = @{}; Snap = @{}; Meta = @{}; Paths = @{}; People = @()
        GateSnap = @{}; Counts = @{}; Raw = @{}; Folded = @{}; NodeStatus = @{}; NodeExtras = @{}; GateBy = @{}
        MaxAt = $null; MaxAtText = $null
    }
}

function Add-SpSeen {
    # The newest stamp under progress/ is the project's revision: what a handoff is stamped with,
    # and what 'status' compares a handoff against.
    param($SpContext, $SpAt)
    $spI = Get-SpInstant $SpAt
    if ($null -eq $spI) { return }
    if ($null -eq $SpContext.MaxAt -or $spI -gt $SpContext.MaxAt) { $SpContext.MaxAt = $spI; $SpContext.MaxAtText = [string](ConvertTo-SpStamp $SpAt) }
}

function Add-SpGateBy {
    # Who wrote each gate entry, kept for the read-time check of gate authors: the in-memory gate
    # keeps only its newest entry and drops 'by'.
    param($SpContext, [string]$GbPhase, [string]$GbBy, [string]$GbName)
    if (-not $SpContext.GateBy.ContainsKey($GbPhase)) { $SpContext.GateBy[$GbPhase] = New-Object System.Collections.Generic.List[object] }
    $SpContext.GateBy[$GbPhase].Add([pscustomobject]@{ By = $GbBy; Name = $GbName })
}

function Get-SpJsonFiles {
    param([string]$SpFolder)
    if (-not (Test-Path -LiteralPath $SpFolder -PathType Container)) { return @() }
    return @(Get-ChildItem -LiteralPath $SpFolder -Filter '*.json' -File | Sort-Object Name)
}

function Get-SpOrderKey {
    # Goals, nodes and phases in the order they were made, as state.json keeps them.
    param($SpObj)
    return ('{0:D20}|{1}' -f (Get-SpTicks (Get-Prop $SpObj 'created' $null)), [string](Get-Prop $SpObj 'id' ''))
}

function New-SpMemPhase {
    # The phase object a verb sees, from a declaration and a run record (or one fold object, twice).
    param($SpDecl, $SpRun)
    $spP = [ordered]@{}
    foreach ($spN in $SpPhaseKeys) {
        $spSrc = if ($null -ne $SpDecl.PSObject.Properties[$spN]) { $SpDecl } else { $SpRun }
        $spV = Get-Prop $spSrc $spN $null
        if ($spN -eq 'repos') { if ($null -eq $spV) { $spV = @() } else { $spV = @($spV) } }
        $spP[$spN] = $spV
    }
    if ($null -eq $spP['iterations']) { $spP['iterations'] = 0 }
    $spP['gates'] = [pscustomobject]@{}
    $spP['friction'] = @()
    $spP['questions'] = @()
    $spP['created'] = Get-Prop $SpDecl 'created' $null
    $spP['corrections'] = @()
    $spP['capLifts'] = @()
    $spP['abandonedReason'] = Get-Prop $SpRun 'abandonedReason' $null
    foreach ($spN in @('revisedAt', 'owner', 'needs', 'continues')) { $spP[$spN] = Get-Prop $SpDecl $spN $null }
    # A placed phase's order, only when its declaration carries one.
    if ($null -ne (Get-OrderValue $SpDecl)) { $spP['order'] = Get-OrderValue $SpDecl }
    # A planning phase's kind, only when its declaration carries one.
    if ([string](Get-Prop $SpDecl 'kind' '')) { $spP['kind'] = [string](Get-Prop $SpDecl 'kind' '') }
    if ($null -eq $spP['needs']) { $spP['needs'] = @() } else { $spP['needs'] = @($spP['needs']) }
    foreach ($spN in @('handedOverTo', 'handOverReason')) {
        if ($null -ne $SpRun.PSObject.Properties[$spN]) { $spP[$spN] = $SpRun.PSObject.Properties[$spN].Value }
    }
    return [pscustomobject]$spP
}

function Set-SpLatestGate {
    # The gate's verdict is its newest entry by instant; an equal instant goes to the later name.
    param($SpMem, [string]$SpGate, $SpEntryObj)
    $spCur = Get-Prop $SpMem.gates $SpGate $null
    if ($null -eq $spCur -or (Get-SpTicks (Get-Prop $SpEntryObj 'at' $null)) -ge (Get-SpTicks (Get-Prop $spCur 'at' $null))) {
        Set-Prop $SpMem.gates $SpGate (Split-SpMeta $SpEntryObj @('gate') -KeepAt).Obj
    }
}

function Add-SpEntries {
    # The entry files under one phase folder, appended to the phase's lists (after any the fold
    # already gave it) and kept raw, so a fold can carry them whole.
    param($SpContext, $SpMem, [string]$SpPhaseDir)
    $spId = $SpMem.id
    if (-not $SpContext.Raw.ContainsKey($spId)) { $SpContext.Raw[$spId] = New-Object System.Collections.Generic.List[object] }
    $spGatesDir = Join-Path $SpPhaseDir 'gates'
    if (Test-Path -LiteralPath $spGatesDir -PathType Container) {
        foreach ($spGd in @(Get-ChildItem -LiteralPath $spGatesDir -Directory | Sort-Object Name)) {
            foreach ($spF in @(Get-SpJsonFiles $spGd.FullName)) {
                $spRawObj = Read-SpFile $spF.FullName $SpContext
                $SpContext.Raw[$spId].Add(@{ Kind = 'gate'; Path = $spF.FullName; Obj = $spRawObj; Name = $spF.Name })
                Add-SpGateBy $SpContext $spId ([string](Get-Prop $spRawObj 'by' '')) "$($spGd.Name)/$($spF.Name)"
                Add-SpSeen $SpContext (Get-Prop $spRawObj 'at' $null)
                Set-SpLatestGate $SpMem $spGd.Name $spRawObj
            }
        }
    }
    foreach ($spKind in @($SpEntryKinds.Keys)) {
        $spSeq = New-Object System.Collections.Generic.List[object]
        foreach ($spE in @(Get-Prop $SpMem $spKind @())) { $spSeq.Add([pscustomobject]@{ T = (Get-SpTicks (Get-Prop $spE 'at' $null)); I = $spSeq.Count; O = $spE }) }
        foreach ($spF in @(Get-SpJsonFiles (Join-Path $SpPhaseDir $SpEntryKinds[$spKind]))) {
            $spRawObj = Read-SpFile $spF.FullName $SpContext
            $SpContext.Raw[$spId].Add(@{ Kind = $spKind; Path = $spF.FullName; Obj = $spRawObj; Name = $spF.Name })
            Add-SpSeen $SpContext (Get-Prop $spRawObj 'at' $null)
            $spSeq.Add([pscustomobject]@{ T = (Get-SpTicks (Get-Prop $spRawObj 'at' $null)); I = $spSeq.Count; O = (Split-SpMeta $spRawObj @() -KeepAt).Obj })
        }
        # Sort-Object is not stable on Windows PowerShell 5.1, so the position is part of the key.
        Set-Prop $SpMem $spKind @($spSeq | Sort-Object -Property T, I | ForEach-Object { $_.O })
    }
}

function Read-SharedState {
    param([string]$SpSlug)
    $spDir = Get-ProgressDir $SpSlug
    $spProjFile = Join-Path $spDir 'project.json'
    if (-not (Test-Path -LiteralPath $spProjFile)) {
        Fail 91 "Project '$SpSlug' says in keel.json that it shares its progress, but '$spProjFile' does not exist. Pull the project repo, or check out the commit that added progress/."
    }
    $spCtx = New-SpContext $spDir
    $script:SpCtx[$SpSlug] = $spCtx

    $spPs = Split-SpMeta (Read-SpFile $spProjFile $spCtx) @('schema')
    $spCtx.Snap['project'] = Get-SpJson (New-SpForm 'project' $spPs.Obj)
    Add-SpSeen $spCtx $spPs.Meta.at

    $spPeople = New-Object System.Collections.Generic.List[object]
    foreach ($spF in @(Get-SpJsonFiles (Join-Path $spDir 'people'))) {
        $spO = Read-SpFile $spF.FullName $spCtx
        $spPeople.Add($spO)
        Add-SpSeen $spCtx (Get-Prop $spO 'at' $null)
    }
    $spCtx.People = $spPeople.ToArray()

    $spGoals = New-Object System.Collections.Generic.List[object]
    foreach ($spF in @(Get-SpJsonFiles (Join-Path $spDir 'goals'))) {
        $spS = Split-SpMeta (Read-SpFile $spF.FullName $spCtx) @()
        $spCtx.Snap["goal|$($spS.Obj.id)"] = Get-SpJson (New-SpForm 'goal' $spS.Obj)
        Add-SpSeen $spCtx $spS.Meta.at
        $spGoals.Add($spS.Obj)
    }

    $spNodes = New-Object System.Collections.Generic.List[object]
    foreach ($spF in @(Get-SpJsonFiles (Join-Path $spDir 'nodes'))) {
        $spRawNode = Read-SpFile $spF.FullName $spCtx
        $spS = Split-SpMeta $spRawNode @('phaseStages', 'handedOver')
        if ($null -ne $spRawNode.PSObject.Properties['phaseStages']) {
            $spCtx.NodeExtras[$spS.Obj.id] = @{ phaseStages = $spRawNode.phaseStages; handedOver = (Get-Prop $spRawNode 'handedOver' ([pscustomobject]@{})) }
        }
        $spCtx.Snap["node|$($spS.Obj.id)"] = Get-SpJson (New-SpForm 'node' $spS.Obj)
        $spCtx.NodeStatus[$spS.Obj.id] = [string](Get-Prop $spS.Obj 'status' '')
        Add-SpSeen $spCtx $spS.Meta.at
        $spNodes.Add($spS.Obj)
    }

    # Closed workstreams first: each phase folded into one, then any file written for it since.
    $spPhases = @{}
    foreach ($spF in @(Get-SpJsonFiles (Join-Path $spDir 'closed'))) {
        $spFold = Read-SpFile $spF.FullName $spCtx
        Add-SpSeen $spCtx (Get-Prop $spFold 'at' $null)
        foreach ($spFp in @(Get-Prop $spFold 'phases' @())) {
            $spMem = New-SpMemPhase $spFp $spFp
            $spCtx.Folded[$spMem.id] = [string](Get-Prop $spFold 'ws' '')
            $spCtx.Meta["decl|$($spMem.id)"] = [pscustomobject]@{ by = (Get-Prop $spFp 'declaredBy' $null); machine = (Get-Prop $spFp 'declaredMachine' $null); at = (Get-Prop $spFp 'declaredAt' $null) }
            $spCtx.Meta["run|$($spMem.id)"] = [pscustomobject]@{ by = (Get-Prop $spFp 'by' $null); machine = (Get-Prop $spFp 'machine' $null); at = (Get-Prop $spFp 'at' $null) }
            foreach ($spGe in @(Get-Prop $spFp 'gates' @())) {
                Add-SpGateBy $spCtx $spMem.id ([string](Get-Prop $spGe 'by' '')) "$(Get-Prop $spGe 'gate' '?') at $(Get-Prop $spGe 'at' '?')"
                Add-SpSeen $spCtx (Get-Prop $spGe 'at' $null)
                Set-SpLatestGate $spMem ([string](Get-Prop $spGe 'gate' '')) $spGe
            }
            foreach ($spKind in @($SpEntryKinds.Keys)) {
                $spL = @(foreach ($spE in @(Get-Prop $spFp $spKind @())) { Add-SpSeen $spCtx (Get-Prop $spE 'at' $null); (Split-SpMeta $spE @() -KeepAt).Obj })
                Set-Prop $spMem $spKind $spL
            }
            $spPhases[$spMem.id] = $spMem
        }
    }

    $spPhRoot = Join-Path $spDir 'phases'
    if (Test-Path -LiteralPath $spPhRoot -PathType Container) {
        foreach ($spPd in @(Get-ChildItem -LiteralPath $spPhRoot -Directory | Sort-Object Name)) {
            $spDeclFile = Join-Path $spPd.FullName 'phase.json'
            $spRunFile = Join-Path $spPd.FullName 'run.json'
            $spMem = $null
            if (Test-Path -LiteralPath $spDeclFile) {
                $spD = Split-SpMeta (Read-SpFile $spDeclFile $spCtx) @()
                $spR = $null
                if (Test-Path -LiteralPath $spRunFile) { $spR = Split-SpMeta (Read-SpFile $spRunFile $spCtx) @() }
                $spBase = $null
                if ($spPhases.ContainsKey($spPd.Name)) { $spBase = $spPhases[$spPd.Name] }
                $spRunObj = if ($null -ne $spR) { $spR.Obj } elseif ($null -ne $spBase) { $spBase } else { [pscustomobject]@{ stage = 'planned'; iterations = 0 } }
                $spMem = New-SpMemPhase $spD.Obj $spRunObj
                if ($null -ne $spBase) {
                    # A file written for a folded phase overrides the fold; the fold's entries stay.
                    $spMem.gates = $spBase.gates
                    foreach ($spKind in @($SpEntryKinds.Keys)) { Set-Prop $spMem $spKind @(Get-Prop $spBase $spKind @()) }
                }
                $spCtx.Meta["decl|$($spMem.id)"] = $spD.Meta
                $spCtx.Paths["decl|$($spMem.id)"] = $spDeclFile
                Add-SpSeen $spCtx $spD.Meta.at
                if ($null -ne $spR) {
                    $spCtx.Meta["run|$($spMem.id)"] = $spR.Meta
                    $spCtx.Paths["run|$($spMem.id)"] = $spRunFile
                    Add-SpSeen $spCtx $spR.Meta.at
                }
            }
            elseif ($spPhases.ContainsKey($spPd.Name)) { $spMem = $spPhases[$spPd.Name] }
            if ($null -eq $spMem) { continue }
            Add-SpEntries $spCtx $spMem $spPd.FullName
            $spPhases[$spMem.id] = $spMem
        }
    }

    foreach ($spMem in @($spPhases.Values)) {
        $spCtx.Snap["decl|$($spMem.id)"] = Get-SpJson (New-SpForm 'decl' $spMem)
        $spCtx.Snap["run|$($spMem.id)"] = Get-SpJson (New-SpForm 'run' $spMem)
        foreach ($spGp in @($spMem.gates.PSObject.Properties)) {
            $spCtx.GateSnap["$($spMem.id)|$($spGp.Name)"] = Get-SpGateSig $spGp.Name $spGp.Value
        }
        foreach ($spKind in @($SpEntryKinds.Keys)) { $spCtx.Counts["$($spMem.id)|$spKind"] = @(Get-Prop $spMem $spKind @()).Count }
    }

    $spAcks = New-Object System.Collections.Generic.List[object]
    foreach ($spF in @(Get-SpJsonFiles (Join-Path $spDir 'acks'))) {
        $spO = Read-SpFile $spF.FullName $spCtx
        Add-SpSeen $spCtx (Get-Prop $spO 'at' $null)
        $spAcks.Add((Split-SpMeta $spO @() -KeepAt).Obj)
    }
    $spCtx.Counts['acks'] = $spAcks.Count

    # plannedUnder has no file of its own: the newest acknowledgement's 'to', or, with none, the
    # keelVersion keel.json carries, which init-project and ack-keel-version write equal to it.
    $spPlanned = 'unknown'
    if ($spAcks.Count -gt 0) { $spPlanned = [string](Get-Prop $spAcks[$spAcks.Count - 1] 'to' 'unknown') }
    else {
        $spCfgObj = Read-ProjectConfig (Join-Path $script:SpRoots[$SpSlug] 'keel.json')
        if ($null -ne $spCfgObj) { $spPlanned = [string](Get-Prop $spCfgObj 'keelVersion' 'unknown') }
    }
    $spRevision = $spCtx.MaxAtText
    if ([string]::IsNullOrWhiteSpace($spRevision)) { $spRevision = [string](Get-Prop $spPs.Obj 'created' '') }

    $spState = [pscustomobject]@{
        schema       = 2
        project      = $SpSlug
        root         = $script:SpRoots[$SpSlug]
        title        = Get-Prop $spPs.Obj 'title' ''
        created      = Get-Prop $spPs.Obj 'created' $null
        updated      = $spRevision
        plannedUnder = $spPlanned
        status       = Get-Prop $spPs.Obj 'status' 'active'
        goals        = @($spGoals | Sort-Object -Property @{ Expression = { Get-SpOrderKey $_ } })
        nodes        = @($spNodes | Sort-Object -Property @{ Expression = { Get-SpOrderKey $_ } })
        phases       = @($spPhases.Values | Sort-Object -Property @{ Expression = { Get-SpOrderKey $_ } })
        versionAcks  = $spAcks.ToArray()
    }
    # conclude-project's reason and time, only when project.json holds them, so a project never
    # concluded reads as it did (New-SpForm writes them back on the same rule).
    foreach ($spN in @('statusReason', 'statusSetAt')) {
        $spV = Get-Prop $spPs.Obj $spN $null
        if ($null -ne $spV) { $spState | Add-Member -NotePropertyName $spN -NotePropertyValue $spV }
    }
    return $spState
}

function Get-SpLatest {
    # The latest of several stamps, as stamp text; $null when none is one.
    param([object[]]$SpVals)
    $spBest = $null
    $spBestText = $null
    foreach ($spV in @($SpVals)) {
        $spI = Get-SpInstant $spV
        if ($null -ne $spI -and ($null -eq $spBest -or $spI -gt $spBest)) { $spBest = $spI; $spBestText = [string](ConvertTo-SpStamp $spV) }
    }
    return $spBestText
}

function Find-SpMine {
    # The person files that list a machine: those whose machines list holds its code, and those whose
    # list holds its computer name (matched without case, as before codes). An empty code or name
    # matches nothing. A machine is named by its code (Get-MachineCode); the name is read only to
    # recognise a machine a keel older than this one listed under it.
    param($FmPeople, [string]$FmCode, [string]$FmName)
    $fmByCode = @()
    $fmByName = @()
    if ($FmCode) { $fmByCode = @(@($FmPeople) | Where-Object { @(Get-Prop $_ 'machines' @()) -contains $FmCode }) }
    if ($FmName) { $fmByName = @(@($FmPeople) | Where-Object { @(Get-Prop $_ 'machines' @()) -contains $FmName }) }
    $fmAll = @(@(@($fmByCode) + @($fmByName)) | Sort-Object -Property id -Unique)
    return @{ ByCode = $fmByCode; ByName = $fmByName; All = $fmAll }
}

function Get-SpMovedList {
    # A person file's machines list with every entry that is this machine's computer name replaced by
    # its code, the code kept once.
    param($MlOld, [string]$MlCode, [string]$MlName)
    $mlOut = New-Object System.Collections.Generic.List[string]
    foreach ($mlE in @($MlOld)) {
        $mlV = [string]$mlE
        if ($MlName -and $mlV -eq $MlName) { $mlV = $MlCode }
        if (-not ($mlOut -ccontains $mlV)) { $mlOut.Add($mlV) }
    }
    return $mlOut.ToArray()
}

function Get-SpWriter {
    # Which person this machine is, for a write: the one person file whose machines list holds this
    # machine's code or, where a keel older than this one listed it so, its computer name. Decided at
    # Read-State -ForWrite, before a writing verb changes anything, so a refusal writes nothing: this
    # function writes nothing either, not even machine-code.txt, which is made at the write itself
    # (Get-MachineCode -ForShared). A file listing the name is held as a pending move
    # ($script:SpSwap), which the verb's own write makes: Write-SharedState, handoff. A
    # machine-code.txt that holds no code refuses here, at 96, before anything is written.
    param([string]$SpSlug)
    $spCode = Get-MachineCodeIfAny
    if ($spCode -eq 'BAD') { Fail 96 (Get-MachineCodeShareText) }
    $spM = $env:COMPUTERNAME
    $spFound = Find-SpMine $script:SpCtx[$SpSlug].People $spCode $spM
    $spMine = @($spFound.All)
    $spSay = if ($spCode) { "code $spCode" } else { 'no machine code yet' }
    if ($spMine.Count -eq 0) {
        Fail 95 "This machine ($spSay) is not registered in '$SpSlug', which shares its progress, so a write here would name nobody as its author. Register it first: 'join' as a new person, or 'join -As <person id>' for a person already under progress/people/. Nothing was written."
    }
    if ($spMine.Count -gt 1) {
        $spWho = ($spMine | ForEach-Object { "$($_.id) ($(Get-Prop $_ 'name' '?'))" }) -join ' and '
        Fail 90 "This machine ($spSay) is listed by two person files, $spWho, most likely after a merge, so whose entry a write would be cannot be told. Take it off the one it is not: 'join -As <person id> -Clear'. Nothing was written."
    }
    $spOld = @(Get-Prop $spMine[0] 'machines' @())
    if ($spM -and $spM -ne $spCode -and ($spOld -contains $spM)) {
        $script:SpSwap[$SpSlug] = @{ Id = [string]$spMine[0].id; Display = [string](Get-Prop $spMine[0] 'name' ''); Old = $spOld; Name = $spM }
    }
    elseif ($script:SpSwap.ContainsKey($SpSlug)) { $script:SpSwap.Remove($SpSlug) }
    return [string]$spMine[0].id
}

function Get-SpMe {
    # Which person this machine is, for READING: the one person file whose machines list holds this
    # machine's code; where none does, the one whose list holds its computer name, as a keel older
    # than this one wrote it; otherwise $null. It never refuses and never writes: with no
    # machine-code.txt, or one that holds no code, it reads by the name alone. Get-SpWriter is the
    # version that refuses.
    param([string]$SmSlug)
    $smCode = Get-MachineCodeIfAny
    if ($smCode -eq 'BAD') { $smCode = $null }
    $smM = $env:COMPUTERNAME
    $smFound = Find-SpMine $script:SpCtx[$SmSlug].People $smCode $smM
    if (@($smFound.ByCode).Count -eq 1) { return @($smFound.ByCode)[0] }
    if (@($smFound.ByCode).Count -gt 1) { return $null }
    if (@($smFound.ByName).Count -eq 1) { return @($smFound.ByName)[0] }
    return $null
}

function Write-SpSwapLine {
    # The line a write prints when it moved this machine's entry from its computer name to its code.
    # To the console directly: the functions that call it return values.
    param($SlSwap, [string]$SlCode)
    [Console]::Out.WriteLine("KEEL:   Moved this machine in person $($SlSwap.Id) ($($SlSwap.Display)) from its computer name to its machine code, $SlCode. Commit progress/people/$($SlSwap.Id).json with this change.")
}

# OWNERSHIP. In a project that shares its progress every phase has one owner, a person id set when
# it is planned. Only the owner works on it: the verbs that do the work refuse anyone else at every
# stage, and the verbs that change it refuse anyone else once it has left 'planned', each at 88.
# note-friction and open-question stay open to anyone, as does revise-phase -Correction on a
# finished phase. An owner who cannot finish a started phase hands it over ('hand-over'): the phase
# ends as 'handed-over' and a successor continues it. A per-machine project has no owners.
function Get-SpPersonText {
    # A person as status and the refusals name them: '<display name> (<person id>)'.
    param([string]$PtSlug, [string]$PtId)
    $ptPe = @($script:SpCtx[$PtSlug].People | Where-Object { [string](Get-Prop $_ 'id' '') -ceq $PtId })
    if ($ptPe.Count -eq 0) { return "(no person file) ($PtId)" }
    return "$(Get-Prop $ptPe[0] 'name' '?') ($PtId)"
}

function Assert-SpPerson {
    param([string]$PsSlug, [string]$PsId, [string]$PsParam)
    $psPe = @($script:SpCtx[$PsSlug].People | Where-Object { [string](Get-Prop $_ 'id' '') -ceq $PsId })
    if ($psPe.Count -eq 0) {
        $psKnown = (@($script:SpCtx[$PsSlug].People | ForEach-Object { Get-SpPersonText $PsSlug ([string](Get-Prop $_ 'id' '')) })) -join ', '
        Fail 90 "-$PsParam '$PsId' names no person file under progress/people/ (registered: $psKnown). Nothing was written."
    }
}

function Assert-PhaseOpen {
    # A handed-over phase is finished: nothing more runs on it, and it can never also read as abandoned.
    param([string]$PoSlug, $PoPhase)
    if (-not (Test-SharedProgress $PoSlug)) { return }
    if ([string](Get-Prop $PoPhase 'stage' '') -ne 'handed-over') { return }
    $poSucc = [string](Get-Prop $PoPhase 'handedOverTo' '?')
    Fail 90 "Phase '$($PoPhase.id)' was handed over and is finished: $poSucc continues it, so work on $poSucc instead. note-friction, open-question and revise-phase -Correction still accept entries on $($PoPhase.id). Nothing was written."
}

function Assert-PhaseOwner {
    param([string]$OwSlug, $OwPhase, [string]$OwVerb)
    if (-not (Test-SharedProgress $OwSlug)) { return }
    $owId = [string](Get-Prop $OwPhase 'owner' '')
    if (-not $owId) { return }
    $owMe = Get-SpWriter $OwSlug
    if ($owMe -ceq $owId) { return }
    Fail 88 "Phase '$($OwPhase.id)' is owned by $(Get-SpPersonText $OwSlug $owId); only its owner may $OwVerb it, and this machine is $(Get-SpPersonText $OwSlug $owMe). Ask them, or, if they cannot finish it, hand it over: keel-state.ps1 hand-over -Phase $($OwPhase.id) -To <person id> -Detail `"<why>`". Nothing was written."
}

# THE READ-TIME CHECK AFTER A MERGE. Git merges two files without asking keel, so two writes each
# valid alone can merge into a whole that breaks a rule the wrapper refuses for a single writer.
# Run on what Read-SharedState built, which holds every phase, folded ones included, and on the
# person files. Returns one line of text per broken rule (each printed after 'WARNING: after a
# merge, ') and the phases in a run-order clash, which 'status' never names as next. Read by
# 'status', 'tree' and every write; it refuses nothing itself - a write that would add to a broken
# rule is refused by the code that refuses it for one writer (92 for a run order).
function Get-SpMergeProblems {
    param([string]$MpSlug, $MpState)
    $mpOut = @{ Lines = (New-Object System.Collections.Generic.List[string]); Clash = @{}; OrderClash = @{} }
    $mpPhases = @(Get-Phases $MpState)
    $mpNodes = @(Get-Nodes $MpState)
    $mpNodeIds = @{}
    foreach ($mpN in $mpNodes) { $mpNodeIds[[string]$mpN.id] = $mpN }
    $mpGoalIds = @{}
    foreach ($mpG in @(Get-GoalList $MpState)) { $mpGoalIds[[string]$mpG.id] = $true }
    $mpPhaseIds = @{}
    foreach ($mpP in $mpPhases) { $mpPhaseIds[[string]$mpP.id] = $true }
    $mpPeople = @($script:SpCtx[$MpSlug].People)
    $mpPersonIds = @{}
    foreach ($mpPe in $mpPeople) { $mpPersonIds[[string](Get-Prop $mpPe 'id' '')] = $true }
    $mpPull = 'Pull again, or have whoever wrote it commit and push that file.'

    # Two phases of one workstream at one run order: the rule add-phase and revise-phase refuse at
    # 92, every stage counted as they count it. A handed-over phase is set aside, since the phase
    # that continues it takes its place in the order.
    $mpGroups = @{}
    foreach ($mpP in $mpPhases) {
        $mpRo = Get-Prop $mpP 'runOrder' -1
        if ($mpRo -lt 0 -or [string](Get-Prop $mpP 'stage' '') -eq 'handed-over') { continue }
        $mpKey = "$($mpP.ws)|$mpRo"
        if (-not $mpGroups.ContainsKey($mpKey)) { $mpGroups[$mpKey] = New-Object System.Collections.Generic.List[object] }
        $mpGroups[$mpKey].Add($mpP)
    }
    foreach ($mpKey in @($mpGroups.Keys | Sort-Object)) {
        $mpSet = @($mpGroups[$mpKey] | Sort-Object -Property id)
        if ($mpSet.Count -lt 2) { continue }
        $mpIds = @($mpSet | ForEach-Object { [string]$_.id })
        $mpWsId = [string]$mpSet[0].ws
        $mpRo = Get-Prop $mpSet[0] 'runOrder' -1
        $mpNone = if ($mpIds.Count -eq 2) { 'neither is' } else { 'none of them is' }
        $mpOut.Lines.Add("$($mpIds -join ' and ') share run order $mpRo in $mpWsId, so $mpNone named as next. Move one with revise-phase -RunOrder, agreed with whoever owns the other.")
        foreach ($mpI in $mpIds) { $mpOut.Clash[$mpI] = [pscustomobject]@{ Order = $mpRo; Ws = $mpWsId; Others = @($mpIds | Where-Object { $_ -ne $mpI }) } }
    }

    # A phase still open under a workstream that one person closed or abandoned while another
    # added the phase.
    foreach ($mpP in $mpPhases) {
        $mpSt = [string](Get-Prop $mpP 'stage' '')
        if (@('delivered', 'abandoned', 'handed-over') -contains $mpSt) { continue }
        $mpW = $mpNodeIds[[string]$mpP.ws]
        if ($null -eq $mpW) { continue }
        $mpWsSt = [string](Get-Prop $mpW 'status' '')
        if ($SpClosedStatuses -contains $mpWsSt) {
            $mpOut.Lines.Add("phase $($mpP.id) is $mpSt under $($mpP.ws), which is $mpWsSt. Abandon the phase, or plan its work in an open workstream.")
        }
    }

    # A reference to an id with no file: each reference a progress file carries.
    foreach ($mpP in $mpPhases) {
        foreach ($mpNeedId in @(Get-NeedIds $mpP)) {
            if ($mpNeedId -match '^W\d+$') {
                if (-not $mpNodeIds.ContainsKey($mpNeedId)) { $mpOut.Lines.Add("phase $($mpP.id) needs $mpNeedId, which has no file under progress/nodes/. $mpPull") }
            }
            elseif (-not $mpPhaseIds.ContainsKey($mpNeedId)) {
                $mpOut.Lines.Add("phase $($mpP.id) needs $mpNeedId, which has no file under progress/phases/ or progress/closed/. $mpPull")
            }
        }
        if (-not $mpNodeIds.ContainsKey([string]$mpP.ws)) {
            $mpOut.Lines.Add("phase $($mpP.id) names workstream $($mpP.ws), which has no file under progress/nodes/. $mpPull")
        }
        $mpOwner = [string](Get-Prop $mpP 'owner' '')
        if ($mpOwner -and -not $mpPersonIds.ContainsKey($mpOwner)) {
            $mpOut.Lines.Add("phase $($mpP.id) names owner $mpOwner, which has no file under progress/people/. $mpPull")
        }
        $mpCont = [string](Get-Prop $mpP 'continues' '')
        if ($mpCont -and -not $mpPhaseIds.ContainsKey($mpCont)) {
            $mpOut.Lines.Add("phase $($mpP.id) continues $mpCont, which has no file under progress/phases/ or progress/closed/. $mpPull")
        }
    }
    foreach ($mpN in $mpNodes) {
        $mpPar = [string](Get-Prop $mpN 'parent' '')
        if ($mpPar -and $mpPar -ne 'root' -and -not $mpNodeIds.ContainsKey($mpPar)) {
            $mpOut.Lines.Add("$($mpN.role) $($mpN.id) names parent $mpPar, which has no file under progress/nodes/. $mpPull")
        }
        if ([string](Get-Prop $mpN 'role' '') -ne 'workstream') { continue }
        foreach ($mpGid in @(Get-Prop $mpN 'goals' @())) {
            if (-not $mpGoalIds.ContainsKey([string]$mpGid)) {
                $mpOut.Lines.Add("workstream $($mpN.id) names goal $mpGid, which has no file under progress/goals/. $mpPull")
            }
        }
    }

    # Needs that form a cycle: two writes, each valid alone, that each add one need. No phase in the
    # cycle can be named as next, since each waits on another.
    foreach ($mpCyc in @(Get-NeedCycles $MpState)) {
        $mpCycIds = @($mpCyc.Ids)
        if ($mpCycIds.Count -eq 2) { $mpCycText = "phases $($mpCycIds -join ' and ') need each other in a cycle, so neither" }
        else { $mpCycText = "phases $(($mpCycIds[0..($mpCycIds.Count - 2)]) -join ', ') and $($mpCycIds[-1]) need each other in a cycle, so none of them" }
        $mpOut.Lines.Add("$mpCycText can be named as next. Re-declare one's needs with revise-phase -Phase $($mpCycIds[0]) -Needs <ids, or none>.")
    }

    # Two unfinished items at one order: no single writer can make one, since every placing call
    # computes a number strictly between two distinct neighbours, so only a merge does. Neither is
    # named as next; the walk skips every item in OrderClash.
    # Grouped by comparing neighbours in the sorted sequence, never by the number's text: 6 and 6.0
    # are one order.
    $mpSeqItems = @((Get-OrderSequence $MpState).Items)
    $mpGroupsO = New-Object System.Collections.Generic.List[object]
    foreach ($mpIt in $mpSeqItems) {
        if ($mpGroupsO.Count -gt 0 -and $mpGroupsO[$mpGroupsO.Count - 1].Order -eq $mpIt.Order) { $mpGroupsO[$mpGroupsO.Count - 1].Ids.Add($mpIt.Id) }
        else {
            $mpNewG = [pscustomobject]@{ Order = $mpIt.Order; Ids = (New-Object System.Collections.Generic.List[string]) }
            $mpNewG.Ids.Add($mpIt.Id)
            $mpGroupsO.Add($mpNewG)
        }
    }
    foreach ($mpG in $mpGroupsO) {
        $mpSame = @($mpG.Ids)
        $mpOk = Format-Order $mpG.Order
        if ($mpSame.Count -lt 2) { continue }
        foreach ($mpI in $mpSame) { $mpOut.OrderClash[$mpI] = $true }
        if ($mpSame.Count -eq 2) {
            $mpOut.Lines.Add("$($mpSame[0]) and $($mpSame[1]) share order $mpOk, so neither is named as next. Move one with order -Id $($mpSame[1]) -After $($mpSame[0]).")
        }
        else {
            $mpOut.Lines.Add("$(($mpSame[0..($mpSame.Count - 2)]) -join ', ') and $($mpSame[-1]) share order $mpOk, so none of them is named as next. Move all but $($mpSame[0]) with order -Id <id> -After <id>.")
        }
    }

    # Two open re-plans of one workstream: no single writer can make them (add-phase refuses the
    # second), so only a merge does. The earliest by created holds the rest; the later is never named.
    $mpRpOpen = Get-OpenReplans $MpState
    foreach ($mpRpWs in @($mpRpOpen.Keys | Sort-Object)) {
        $mpRpIds = @(@($mpRpOpen[$mpRpWs]) | ForEach-Object { [string]$_.id })
        if ($mpRpIds.Count -lt 2) { continue }
        if ($mpRpIds.Count -eq 2) {
            $mpOut.Lines.Add("$($mpRpIds[0]) and $($mpRpIds[1]) are both open re-plans of $mpRpWs, so $($mpRpIds[1]), the later, is not named as next. Abandon one, or deliver $($mpRpIds[0]) first.")
        }
        else {
            $mpOut.Lines.Add("$(($mpRpIds[0..($mpRpIds.Count - 2)]) -join ', ') and $($mpRpIds[-1]) are all open re-plans of $mpRpWs, so only $($mpRpIds[0]), the earliest, is named as next. Abandon the others, or deliver $($mpRpIds[0]) first.")
        }
    }

    # A workstream's need on an id with no file, as a phase's need above.
    foreach ($mpN in $mpNodes) {
        if ([string](Get-Prop $mpN 'role' '') -ne 'workstream') { continue }
        foreach ($mpNeedId in @(Get-NeedIds $mpN)) {
            if ($mpNeedId -match '^W\d+$') {
                if (-not $mpNodeIds.ContainsKey($mpNeedId)) { $mpOut.Lines.Add("workstream $($mpN.id) needs $mpNeedId, which has no file under progress/nodes/. $mpPull") }
            }
            elseif (-not $mpPhaseIds.ContainsKey($mpNeedId)) {
                $mpOut.Lines.Add("workstream $($mpN.id) needs $mpNeedId, which has no file under progress/phases/ or progress/closed/. $mpPull")
            }
        }
    }

    # A cycle that runs through a workstream's needs. One made of phase needs alone is the check
    # above's, so a group whose members are all phases and which that check already names is left
    # to it.
    if (Test-AnyWsNeeds $MpState) {
        $mpPhaseCycles = @{}
        foreach ($mpCyc in @(Get-NeedCycles $MpState)) { $mpPhaseCycles[(@($mpCyc.Ids) -join '|')] = $true }
        foreach ($mpWc in @(Get-WsNeedCycles $MpState)) {
            $mpWcIds = @(@($mpWc.Ids) | ForEach-Object { $_.Substring(2) })
            $mpWcWs = @(@($mpWc.Ids) | Where-Object { $_ -like 'W:*' } | ForEach-Object { $_.Substring(2) })
            if ($mpWcWs.Count -eq 0 -and $mpPhaseCycles.ContainsKey((@($mpWcIds | Sort-Object) -join '|'))) { continue }
            $mpNamed = @($mpWcWs | Where-Object { @(Get-NeedIds (Find-Node $MpState $_)).Count -gt 0 })
            if ($mpNamed.Count -eq 0) {
                $mpNamed = @($mpWcIds | ForEach-Object { Ws-Of-Phase $_ } | Where-Object { $mpNodeIds.ContainsKey($_) -and @(Get-NeedIds $mpNodeIds[$_]).Count -gt 0 } | Select-Object -First 1)
            }
            $mpFix = if ($mpNamed.Count -gt 0) { $mpNamed[0] } else { $mpWcIds[0] }
            if ($mpWcIds.Count -eq 2) { $mpWcText = "$($mpWcIds -join ' and ') need each other in a cycle, so neither" }
            else { $mpWcText = "$(($mpWcIds[0..($mpWcIds.Count - 2)]) -join ', ') and $($mpWcIds[-1]) need each other in a cycle, so none of them" }
            $mpOut.Lines.Add("$mpWcText can be named as next. Re-declare one workstream's needs with revise-workstream -Id $mpFix -Needs <ids, or none>.")
        }
    }

    # A gate entry written by someone other than the phase's owner. The owner cannot change once work
    # has started, so only a merge produces one: one person changed a planned phase's owner while
    # another, offline, started it. One line per phase and author.
    $mpGateBy = $script:SpCtx[$MpSlug].GateBy
    foreach ($mpP in $mpPhases) {
        $mpOwnerId = [string](Get-Prop $mpP 'owner' '')
        if (-not $mpOwnerId -or -not $mpGateBy.ContainsKey([string]$mpP.id)) { continue }
        $mpByAuthor = [ordered]@{}
        foreach ($mpGe in $mpGateBy[[string]$mpP.id]) {
            $mpBy = [string]$mpGe.By
            if (-not $mpBy -or $mpBy -ceq $mpOwnerId) { continue }
            if (-not $mpByAuthor.Contains($mpBy)) { $mpByAuthor[$mpBy] = New-Object System.Collections.Generic.List[string] }
            $mpByAuthor[$mpBy].Add([string]$mpGe.Name)
        }
        foreach ($mpBy in @($mpByAuthor.Keys)) {
            $mpEntries = $mpByAuthor[$mpBy]
            $mpNoun = if ($mpEntries.Count -eq 1) { 'gate entry' } else { 'gate entries' }
            $mpAre = if ($mpEntries.Count -eq 1) { 'is' } else { 'are' }
            $mpOut.Lines.Add("phase $($mpP.id)'s $mpNoun $($mpEntries -join ', ') $mpAre by $(Get-SpPersonText $MpSlug $mpBy), but its owner is $(Get-SpPersonText $MpSlug $mpOwnerId): the owner was changed while the phase was planned, as someone else started it. Agree who finishes it; if not its owner, hand it over: hand-over -Phase $($mpP.id) -To <person id>.")
        }
    }

    # One machine in two person files: every write from it refuses (Get-SpWriter) until one drops it.
    $mpMach = @{}
    foreach ($mpPe in $mpPeople) {
        foreach ($mpM in @(Get-Prop $mpPe 'machines' @())) {
            $mpMk = [string]$mpM
            if (-not $mpMach.ContainsKey($mpMk)) { $mpMach[$mpMk] = New-Object System.Collections.Generic.List[object] }
            $mpMach[$mpMk].Add($mpPe)
        }
    }
    foreach ($mpMk in @($mpMach.Keys | Sort-Object)) {
        if ($mpMach[$mpMk].Count -lt 2) { continue }
        $mpWho = (@($mpMach[$mpMk] | ForEach-Object { "$(Get-Prop $_ 'id' '?') ($(Get-Prop $_ 'name' '?'))" })) -join ' and '
        $mpOut.Lines.Add("machine $mpMk is listed by two person files, $mpWho, so writes from it are refused until one drops it: join -As <person id> -Clear.")
    }
    return $mpOut
}

function Get-SpNextText {
    # One person's next, in a few words, for the 'others:' line: by the rule 'next:' uses.
    param($NtPool, $NtClash, $NtHeld)
    $ntOrdered = @($NtPool | Where-Object { (Get-Prop $_ 'runOrder' -1) -ge 0 } | Sort-Object -Property @{ Expression = { Get-Prop $_ 'runOrder' -1 } })
    $ntRun = @($ntOrdered | Where-Object { (Get-Prop $_ 'stage' '') -ne 'waiting' -and -not $NtHeld.ContainsKey([string]$_.id) })
    if ($ntRun.Count -eq 0) {
        if (@($ntOrdered | Where-Object { $NtHeld.ContainsKey([string]$_.id) }).Count -gt 0) { return 'waiting or waits on other work' }
        if ($ntOrdered.Count -gt 0) { return 'waiting' }
        return 'no declared run order'
    }
    $ntLow = Get-Prop $ntRun[0] 'runOrder' -1
    $ntTied = @($ntRun | Where-Object { (Get-Prop $_ 'runOrder' -1) -eq $ntLow } | Sort-Object -Property id)
    if ($ntTied.Count -gt 1) { return ('ambiguous, ' + ((@($ntTied | ForEach-Object { [string]$_.id })) -join ' or ')) }
    if ($NtClash.ContainsKey([string]$ntRun[0].id)) { return "none named (run-order clash in $($ntRun[0].ws))" }
    return [string]$ntRun[0].id
}

function Write-SharedState {
    # Writes what changed since Read-SharedState. With -SpExport it writes everything the object
    # holds, every file marked as exported and naming the exporter, each item dated by the latest
    # stamp it stores rather than by now. Returns how many files it wrote.
    param([string]$SpSlug, $SpState, [switch]$SpExport, [string]$SpExporter)
    $spCtx = $script:SpCtx[$SpSlug]
    $spDir = $spCtx.Dir
    $spWho = if ($SpExport) { $SpExporter } else { Get-SpWriter $SpSlug }
    # This machine's code, made here on its first write in any project that shares its progress.
    $spMachine = Get-MachineCode -ForShared
    $spNow = [string](ConvertTo-SpStamp (Now))
    $spX = [bool]$SpExport
    $spWrites = [ordered]@{}
    $spRank = @{}
    $spOwned = @{}
    $spTaken = @{}
    $spFresh = @{}
    $spDeclMeta = @{}
    $spRunMeta = @{}
    $spDeletes = New-Object System.Collections.Generic.List[string]

    # ---- project
    $spProjForm = New-SpForm 'project' $SpState
    if ($spX -or $spCtx.Snap['project'] -ne (Get-SpJson $spProjForm)) {
        $spF = Join-Path $spDir 'project.json'
        $spWrites[$spF] = New-SpFileObj $spProjForm $spWho $spMachine $spNow $spX
        $spRank[$spF] = 1
    }

    # ---- goals
    foreach ($spG in @(Get-GoalList $SpState)) {
        $spForm = New-SpForm 'goal' $spG
        if ($spX -or $spCtx.Snap["goal|$($spG.id)"] -ne (Get-SpJson $spForm)) {
            $spAt = $spNow
            if ($spX) { $spAt = Get-SpLatest @((Get-Prop $spG 'created' $null), (Get-Prop $spG 'statusSetAt' $null)) }
            if (-not $spAt) { $spAt = $spNow }
            $spF = Join-Path (Join-Path $spDir 'goals') "$($spG.id).json"
            $spWrites[$spF] = New-SpFileObj $spForm $spWho $spMachine $spAt $spX
            $spRank[$spF] = 1
        }
    }

    # ---- phases: declaration, run record, and every entry added since the read
    foreach ($spP in @(Get-Phases $SpState)) {
        $spId = $spP.id
        $spPd = Join-Path (Join-Path $spDir 'phases') $spId
        $spOwned[$spId] = New-Object System.Collections.Generic.List[string]
        $spFresh[$spId] = New-Object System.Collections.Generic.List[object]

        $spDecl = New-SpForm 'decl' $spP $spWho
        $spDeclMeta[$spId] = $spCtx.Meta["decl|$spId"]
        if ($spX -or $spCtx.Snap["decl|$spId"] -ne (Get-SpJson $spDecl)) {
            $spAt = $spNow
            if ($spX) { $spAt = Get-SpLatest @((Get-Prop $spP 'revisedAt' $null)) }
            if (-not $spAt) { $spAt = [string](ConvertTo-SpStamp (Get-Prop $spP 'created' $spNow)) }
            if (-not $spX) { $spAt = $spNow }
            $spF = Join-Path $spPd 'phase.json'
            $spWrites[$spF] = New-SpFileObj $spDecl $spWho $spMachine $spAt $spX
            $spRank[$spF] = 1
            $spOwned[$spId].Add($spF)
            $spDeclMeta[$spId] = [pscustomobject]@{ by = $spWho; machine = $spMachine; at = $spAt }
        }

        $spRun = New-SpForm 'run' $spP
        $spRunMeta[$spId] = $spCtx.Meta["run|$spId"]
        if ($spX -or $spCtx.Snap["run|$spId"] -ne (Get-SpJson $spRun)) {
            $spAt = $spNow
            if ($spX) {
                $spGateAts = @(foreach ($spGp in @((Get-Prop $spP 'gates' ([pscustomobject]@{})).PSObject.Properties)) { Get-Prop $spGp.Value 'at' $null })
                $spAt = Get-SpLatest $spGateAts
                if (-not $spAt) { $spAt = [string](ConvertTo-SpStamp (Get-Prop $spP 'created' $spNow)) }
            }
            $spF = Join-Path $spPd 'run.json'
            $spWrites[$spF] = New-SpFileObj $spRun $spWho $spMachine $spAt $spX
            $spRank[$spF] = 2
            $spOwned[$spId].Add($spF)
            $spRunMeta[$spId] = [pscustomobject]@{ by = $spWho; machine = $spMachine; at = $spAt }
        }

        foreach ($spGp in @((Get-Prop $spP 'gates' ([pscustomobject]@{})).PSObject.Properties)) {
            if (-not $spX -and $spCtx.GateSnap["$spId|$($spGp.Name)"] -eq (Get-SpGateSig $spGp.Name $spGp.Value)) { continue }
            $spAt = [string](ConvertTo-SpStamp (Get-Prop $spGp.Value 'at' $spNow))
            $spObj = New-SpFileObj (New-SpGateForm $spGp.Name $spGp.Value) $spWho $spMachine $spAt $spX
            $spF = New-SpEntryName $spAt $spWho (Join-Path (Join-Path $spPd 'gates') $spGp.Name) $spTaken
            $spWrites[$spF] = $spObj
            $spRank[$spF] = 0
            $spOwned[$spId].Add($spF)
            $spFresh[$spId].Add(@{ Kind = 'gate'; Obj = $spObj; Name = (Split-Path -Leaf $spF) })
        }

        foreach ($spKind in @($SpEntryKinds.Keys)) {
            $spArr = @(Get-Prop $spP $spKind @())
            $spN0 = 0
            if (-not $spX -and $spCtx.Counts.ContainsKey("$spId|$spKind")) { $spN0 = [int]$spCtx.Counts["$spId|$spKind"] }
            if ($spArr.Count -lt $spN0) {
                Fail 90 "Phase '$spId' now holds fewer $spKind entries than were read. Shared progress only adds entries; nothing was written."
            }
            for ($spI = $spN0; $spI -lt $spArr.Count; $spI++) {
                $spE = $spArr[$spI]
                $spAt = [string](ConvertTo-SpStamp (Get-Prop $spE 'at' $spNow))
                $spObj = New-SpFileObj (New-SpForm $spKind $spE) $spWho $spMachine $spAt $spX
                $spF = New-SpEntryName $spAt $spWho (Join-Path $spPd $SpEntryKinds[$spKind]) $spTaken
                $spWrites[$spF] = $spObj
                $spRank[$spF] = 0
                $spOwned[$spId].Add($spF)
                $spFresh[$spId].Add(@{ Kind = $spKind; Obj = $spObj; Name = (Split-Path -Leaf $spF) })
            }
        }
    }

    # ---- nodes, folding a workstream this write closed or abandoned (or, on export, every one)
    foreach ($spNd in @(Get-Nodes $SpState)) {
        $spForm = New-SpForm 'node' $spNd
        $spSt = [string](Get-Prop $spNd 'status' '')
        $spWasClosed = $SpClosedStatuses -contains [string]$spCtx.NodeStatus[$spNd.id]
        $spFolding = ([string](Get-Prop $spNd 'role' '') -eq 'workstream') -and ($SpClosedStatuses -contains $spSt) -and ($spX -or -not $spWasClosed)
        $spExtras = $null
        if ($spFolding) {
            $spExtras = Add-SpFold $spCtx $SpState $spNd $spWho $spMachine $spNow $spX $spWrites $spRank $spOwned $spFresh $spDeclMeta $spRunMeta $spDeletes
        }
        elseif ($spCtx.NodeExtras.ContainsKey($spNd.id)) { $spExtras = $spCtx.NodeExtras[$spNd.id] }
        if ($spX -or $spFolding -or $spCtx.Snap["node|$($spNd.id)"] -ne (Get-SpJson $spForm)) {
            $spAt = $spNow
            if ($spX) { $spAt = Get-SpLatest @((Get-Prop $spNd 'created' $null), (Get-Prop $spNd 'revisedAt' $null), (Get-Prop $spNd 'closedAt' $null), (Get-Prop $spNd 'abandonedAt' $null)) }
            if (-not $spAt) { $spAt = $spNow }
            $spBody = [ordered]@{}
            foreach ($spFp in @($spForm.PSObject.Properties)) { $spBody[$spFp.Name] = $spFp.Value }
            if ($null -ne $spExtras) { $spBody['phaseStages'] = $spExtras.phaseStages; $spBody['handedOver'] = $spExtras.handedOver }
            $spF = Join-Path (Join-Path $spDir 'nodes') "$($spNd.id).json"
            $spWrites[$spF] = New-SpFileObj ([pscustomobject]$spBody) $spWho $spMachine $spAt $spX
            $spRank[$spF] = 1
        }
    }

    # ---- version acknowledgements
    $spAcks = @(Get-Prop $SpState 'versionAcks' @())
    $spA0 = 0
    if (-not $spX) { $spA0 = [int]$spCtx.Counts['acks'] }
    if ($spAcks.Count -lt $spA0) { Fail 90 "The project now holds fewer version acknowledgements than were read. Shared progress only adds them; nothing was written." }
    for ($spI = $spA0; $spI -lt $spAcks.Count; $spI++) {
        $spAt = [string](ConvertTo-SpStamp (Get-Prop $spAcks[$spI] 'at' $spNow))
        $spF = New-SpEntryName $spAt $spWho (Join-Path $spDir 'acks') $spTaken
        $spWrites[$spF] = New-SpFileObj (New-SpForm 'ack' $spAcks[$spI]) $spWho $spMachine $spAt $spX
        $spRank[$spF] = 0
    }

    # ---- this machine's person file, when it still lists the machine by its computer name: the
    # entry becomes the code, in the same write (Get-SpWriter found it and wrote nothing)
    $spSwapNow = $null
    $spSwapFile = $null
    if (-not $spX -and $script:SpSwap.ContainsKey($SpSlug)) {
        $spSwapNow = $script:SpSwap[$SpSlug]
        $spSwapFile = Join-Path (Join-Path $spDir 'people') "$($spSwapNow.Id).json"
        $spWrites[$spSwapFile] = New-SpPersonObj $spSwapNow.Id $spSwapNow.Display (Get-SpMovedList $spSwapNow.Old $spMachine $spSwapNow.Name) $spMachine $spNow $false
        $spRank[$spSwapFile] = 1
    }

    # ---- the hash check, by text, on every file this command read and now replaces or removes,
    # all before the first write, so an 89 writes nothing
    foreach ($spF in @(@($spWrites.Keys) + @($spDeletes))) {
        $spKey = Get-FullPathKey $spF
        if ($spCtx.Texts.ContainsKey($spKey)) {
            $spNowText = $null
            if (Test-Path -LiteralPath $spF) { $spNowText = [System.IO.File]::ReadAllText($spF, [System.Text.Encoding]::UTF8) }
            if ($spNowText -cne $spCtx.Texts[$spKey]) {
                Fail 89 "'$(Split-Path -Leaf $spF)' under progress/ changed after this command read it, so writing now would erase another write. $(Get-WrittenNote) Re-run the command."
            }
        }
        elseif ((Test-Path -LiteralPath $spF) -and -not $spTaken.ContainsKey($spKey)) {
            Fail 89 "'$(Split-Path -Leaf $spF)' under progress/ appeared after this command read the project, so writing now would erase another write. $(Get-WrittenNote) Re-run the command."
        }
    }
    $spKeys = @($spWrites.Keys)
    $spOrder = @(for ($spIx = 0; $spIx -lt $spKeys.Count; $spIx++) { [pscustomobject]@{ F = $spKeys[$spIx]; R = [int]$spRank[$spKeys[$spIx]]; I = $spIx } })
    $spOrder = @($spOrder | Sort-Object -Property R, I)
    foreach ($spW in $spOrder) {
        Write-SpFile $spW.F $spWrites[$spW.F]
        $script:WrittenList.Add((Split-Path -Leaf $spW.F))
    }
    foreach ($spF in @($spDeletes)) {
        if (Test-Path -LiteralPath $spF) { Remove-Item -LiteralPath $spF -Force }
    }
    if ($null -ne $spSwapNow) {
        # Written once: the context now holds the moved file, so a second write in this command
        # neither repeats the move nor reads its own file as changed by someone else.
        $spCtx.Texts[(Get-FullPathKey $spSwapFile)] = [System.IO.File]::ReadAllText($spSwapFile, [System.Text.Encoding]::UTF8)
        $spCtx.People = @(@($spCtx.People | Where-Object { [string](Get-Prop $_ 'id' '') -cne $spSwapNow.Id }) + @($spWrites[$spSwapFile]))
        $script:SpSwap.Remove($SpSlug)
        Write-SpSwapLine $spSwapNow $spMachine
    }
    return $spWrites.Count
}

function Add-SpFold {
    # A workstream that has just closed or been abandoned: its phases' records go into
    # closed/<id>.json, their own files are removed in the same write, and the node gains each
    # phase's final stage and any hand-over. The artifacts stay where they are, read as documents.
    param($SpContext, $SpState, $SpNode, [string]$SpWho, [string]$SpMachine, [string]$SpNow, [bool]$SpX,
          $SpWrites, $SpRank, $SpOwned, $SpFresh, $SpDeclMeta, $SpRunMeta, $SpDeletes)
    $spStages = [ordered]@{}
    $spHanded = [ordered]@{}
    $spOut = New-Object System.Collections.Generic.List[object]
    foreach ($spP in @(Get-Phases $SpState | Where-Object { $_.ws -eq $SpNode.id -and -not $SpContext.Folded.ContainsKey($_.id) })) {
        $spId = $spP.id
        $spO = [ordered]@{}
        foreach ($spFp in @((New-SpForm 'decl' $spP $SpWho).PSObject.Properties)) { $spO[$spFp.Name] = $spFp.Value }
        foreach ($spFp in @((New-SpForm 'run' $spP).PSObject.Properties)) { $spO[$spFp.Name] = $spFp.Value }
        $spDm = $SpDeclMeta[$spId]
        $spRm = $SpRunMeta[$spId]
        $spO['declaredBy'] = Get-Prop $spDm 'by' $null
        $spO['declaredMachine'] = Get-Prop $spDm 'machine' $null
        $spO['declaredAt'] = Get-Prop $spDm 'at' $null
        $spO['by'] = Get-Prop $spRm 'by' $null
        $spO['machine'] = Get-Prop $spRm 'machine' $null
        $spO['at'] = Get-Prop $spRm 'at' $null
        $spAll = New-Object System.Collections.Generic.List[object]
        if ($SpContext.Raw.ContainsKey($spId)) { foreach ($spR in $SpContext.Raw[$spId]) { $spAll.Add($spR); $SpDeletes.Add($spR.Path) } }
        foreach ($spR in $SpFresh[$spId]) { $spAll.Add($spR) }
        $spSorted = @($spAll | Sort-Object -Property @{ Expression = { $_.Name } })
        $spO['gates'] = @($spSorted | Where-Object { $_.Kind -eq 'gate' } | ForEach-Object { $_.Obj })
        foreach ($spKind in @($SpEntryKinds.Keys)) { $spO[$spKind] = @($spSorted | Where-Object { $_.Kind -eq $spKind } | ForEach-Object { $_.Obj }) }
        $spOut.Add([pscustomobject]$spO)
        foreach ($spF in @($SpOwned[$spId])) { if ($SpWrites.Contains($spF)) { $SpWrites.Remove($spF) } }
        foreach ($spPk in @("decl|$spId", "run|$spId")) { if ($SpContext.Paths.ContainsKey($spPk)) { $SpDeletes.Add($SpContext.Paths[$spPk]) } }
        $spStages[$spId] = Get-Prop $spP 'stage' $null
        if ([string](Get-Prop $spP 'stage' '') -eq 'handed-over') { $spHanded[$spId] = Get-Prop $spP 'handedOverTo' $null }
    }
    $spF = Join-Path (Join-Path $SpContext.Dir 'closed') "$($SpNode.id).json"
    $SpWrites[$spF] = New-SpFileObj ([pscustomobject][ordered]@{ ws = $SpNode.id; phases = $spOut.ToArray() }) $SpWho $SpMachine $SpNow $SpX
    $SpRank[$spF] = 3
    return @{ phaseStages = [pscustomobject]$spStages; handedOver = [pscustomobject]$spHanded }
}

function Get-SpGitName {
    # The display name a new person file takes, from the project repo's git config, once.
    param([string]$SpRoot)
    $spRes = Invoke-Native -Exe 'git' -Arguments @('-C', $SpRoot, 'config', '--get', 'user.name') -NativeSplitStderr
    if ($spRes.NotFound -or $spRes.Code -ne 0) { return '' }
    return $spRes.Text.Trim()
}

function New-SpPersonId {
    param([string]$SpPeopleDir)
    for ($spTry = 0; $spTry -lt 500; $spTry++) {
        $spCand = 'p-' + ('{0:x4}' -f (Get-Random -Minimum 0 -Maximum 65536))
        if (-not (Test-Path -LiteralPath (Join-Path $SpPeopleDir "$spCand.json"))) { return $spCand }
    }
    Fail 90 "Could not choose a free person id under '$SpPeopleDir'."
}

function New-SpPersonObj {
    # A person file. Its machines list holds machine codes, and its stamp is the writing machine's
    # code ($SpStamp), as every progress file's is.
    param([string]$SpPid, [string]$SpDisplay, [string[]]$SpMachines, [string]$SpStamp, [string]$SpAt, [bool]$SpExported)
    $spForm = [pscustomobject][ordered]@{ id = $SpPid; name = $SpDisplay; machines = @($SpMachines) }
    return (New-SpFileObj $spForm $SpPid $SpStamp $SpAt $SpExported)
}

function Assert-SpUnread {
    # The text check for a person file 'join' rewrites, which goes through no Write-SharedState.
    param($SpContext, [string]$SpFull)
    $spWas = $SpContext.Texts[(Get-FullPathKey $SpFull)]
    $spIs = $null
    if (Test-Path -LiteralPath $SpFull) { $spIs = [System.IO.File]::ReadAllText($SpFull, [System.Text.Encoding]::UTF8) }
    if ($spIs -cne $spWas) { Fail 89 "'$(Split-Path -Leaf $SpFull)' changed after this command read it. Nothing was written. Re-run the command." }
}


# ------------------------------------------------------------ keel version --
# P9/P10: read live from the plugin manifest rather than hardcoded here.

function Get-KeelVersion {
    try {
        $manifest = Join-Path (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))) '.claude-plugin\plugin.json'
        if (Test-Path -LiteralPath $manifest) { return (Read-Json $manifest).version }
    } catch { }
    return 'unknown'
}

# THE KEEL RELEASE, beside the plugin's own version and never in its place. Get-KeelVersion reads
# this plugin's number, which every project's keel.json stores and status compares against, so it
# stays exactly as it is (charter P24). A signal record also names the release, so a report says
# which release it came from as well as which keel-workflow it ran.
#
# READ ONLY FROM A MANIFEST THAT LISTS THIS PLUGIN AT THE VERSION RUNNING, so a manifest belonging
# to some other release is never read as this one's. Two places can hold it: two levels above the
# plugin root, where a clone or a directory marketplace source keeps it; and, for a copy installed
# into the plugin cache at <plugins>\cache\<marketplace>\<plugin>\<version>, the marketplace's own
# copy at <plugins>\marketplaces\<marketplace>. That copy can be updated without the plugins being
# updated, so where a later release left this plugin's version unchanged, the later release is
# read: it still ships exactly this plugin, and the plugin's own number stored beside it stays
# exact. Anything else reads 'unknown', never the plugin number standing in for the release.
function Get-KeelRelease {
    $krRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
    $krSelf = $null
    try { $krSelf = Read-Json (Join-Path $krRoot '.claude-plugin\plugin.json') } catch { $krSelf = $null }
    if ($null -eq $krSelf) { return 'unknown' }
    $krName = [string](Get-Prop $krSelf 'name' '')
    $krVer  = [string](Get-Prop $krSelf 'version' '')
    if ($krName -eq '' -or $krVer -eq '') { return 'unknown' }
    $krCands = @(Join-Path (Split-Path -Parent (Split-Path -Parent $krRoot)) '.claude-plugin\marketplace.json')
    # <plugins>\cache\<marketplace>\<plugin>\<version>: the plugin folder, the marketplace folder, cache.
    $krPluginDir = Split-Path -Parent $krRoot
    $krMarketDir = Split-Path -Parent $krPluginDir
    $krCacheDir  = Split-Path -Parent $krMarketDir
    if ($krCacheDir -and (Split-Path -Leaf $krCacheDir) -eq 'cache') {
        $krMarkets = Join-Path (Split-Path -Parent $krCacheDir) 'marketplaces'
        $krCands += (Join-Path (Join-Path $krMarkets (Split-Path -Leaf $krMarketDir)) '.claude-plugin\marketplace.json')
    }
    foreach ($krPath in $krCands) {
        if (-not (Test-Path -LiteralPath $krPath -PathType Leaf)) { continue }
        $krMan = $null
        try { $krMan = Read-Json $krPath } catch { $krMan = $null }
        if ($null -eq $krMan) { continue }
        $krRel = [string](Get-Prop $krMan 'version' '')
        if ($krRel -notmatch '^\d+\.\d+\.\d+$') { continue }
        foreach ($krEntry in @(Get-Prop $krMan 'plugins' @())) {
            if ($null -eq $krEntry) { continue }
            if (([string](Get-Prop $krEntry 'name' '') -ceq $krName) -and ([string](Get-Prop $krEntry 'version' '') -ceq $krVer)) { return $krRel }
        }
    }
    return 'unknown'
}

# --------------------------------------------------------------- node access --

function Get-Nodes  { param($State) return @(Get-Prop $State 'nodes'  @()) }
function Get-Phases { param($State) return @(Get-Prop $State 'phases' @()) }
function Get-GoalList { param($State) return @(Get-Prop $State 'goals' @()) }

function Find-Node {
    param($State, [string]$NodeId)
    foreach ($n in @(Get-Nodes $State)) { if ($n.id -eq $NodeId) { return $n } }
    return $null
}

function Find-Phase {
    param($State, [string]$PhaseId)
    foreach ($p in @(Get-Phases $State)) { if ($p.id -eq $PhaseId) { return $p } }
    return $null
}

function Get-PhaseOrFail {
    param($State, [string]$PhaseId)
    $p = Find-Phase $State $PhaseId
    if ($null -eq $p) { Fail 94 "Phase '$PhaseId' is not declared. Declare it with add-phase before touching it." }
    return $p
}

# The iteration cap for ONE phase: $IterationCap plus every lift 'lift-cap' recorded on it.
# A phase never lifted has no 'capLifts' field at all - add-phase does not create one - so
# every phase written by an earlier keel reads as the default.
function Get-EffectiveCap {
    param($PhaseObj)
    $lifted = 0
    foreach ($lift in @(Get-Prop $PhaseObj 'capLifts' @())) { $lifted += [int](Get-Prop $lift 'rounds' 0) }
    return ($IterationCap + $lifted)
}

# A phase may only declare a repo the project has registered. Without this, a typo
# ('walletapp' for 'wallet-app') silently creates a repo that never gets a patch, and
# the implement gate then demands changes-walletapp.patch forever.
function Assert-ReposDeclared {
    param($Proj, [string[]]$RepoNames)
    if ($RepoNames.Count -eq 0) { return }
    $cfg = Read-ProjectConfig $Proj.ConfigPath
    $known = @()
    $reg = Get-Prop $cfg 'repos' $null
    if ($null -ne $reg) { $known = @($reg.PSObject.Properties | ForEach-Object { $_.Name }) }
    foreach ($r in $RepoNames) {
        if ($known -notcontains $r) {
            Fail 94 ("Repo '$r' is not declared for project '$($Proj.Slug)'. Known: " + $(if ($known.Count) { $known -join ', ' } else { '(none)' }) + ". Declare it first: add-repo -Name $r -RepoPath <relative-or-absolute path>.")
        }
    }
}

function Assert-GoalsExist {
    param($State, [string[]]$GoalIds)
    $known = @(@(Get-GoalList $State) | ForEach-Object { $_.id })
    foreach ($g in $GoalIds) {
        if ($known -notcontains $g) { Fail 98 "Goal '$g' does not exist in this project. Add it with add-goal first." }
    }
}

function Assert-Parent {
    param($State, [string]$ParentId, [string]$ChildRole)
    if ([string]::IsNullOrWhiteSpace($ParentId) -or $ParentId -eq 'root') { return $null }
    $p = Find-Node $State $ParentId
    if ($null -eq $p) { Fail 94 "Parent '$ParentId' does not exist." }
    if ($p.role -ne 'epic') {
        Fail 93 "Parent '$ParentId' is a $($p.role). Only an epic may contain a $ChildRole (charter P17)."
    }
    return $p
}

# Both revise verbs refuse once anything beneath the node is delivered, for the reason
# 'revise-phase' already gives in its own words: a delivery record cites evidence that
# exists and checks that were run, and retitling what it sits under would make that
# record describe something else.
#
# ONE EXCEPTION: an epic's -Groups line on its own. It says what
# the epic holds, not what a delivered phase did, and an epic's ledger grows after its
# first workstreams deliver - so 'revise-epic' calls this only when -Title or -Goals is
# supplied, and a groups line can be kept true. Title and goal links stay locked.
#
# The WALK is the whole point. For a workstream the set is itself. For an EPIC it is a
# walk DOWN the tree, because an epic contains epics and workstreams and NEVER phases
# directly (charter P17) - so a check on immediate children finds no phases and would
# permit every edit while looking like it had checked. The control that exposes that is
# an epic with no delivered descendant, which must still exit 0.
#
# One helper rather than two copies, so the refusal has ONE home (P10) and the
# workstream and epic paths are the same code reached from two directions.
function Assert-NoDeliveredBeneath {
    param($State, [string]$NodeId, [string]$NodeRole)

    $wsIds = @()
    if ($NodeRole -eq 'workstream') {
        $wsIds = @($NodeId)
    }
    else {
        $pending = @($NodeId)
        while ($pending.Count -gt 0) {
            $cur     = $pending[0]
            $pending = @($pending | Select-Object -Skip 1)
            foreach ($kid in @(Get-Nodes $State | Where-Object { (Get-Prop $_ 'parent' '') -eq $cur })) {
                $kidRole = Get-Prop $kid 'role' ''
                if     ($kidRole -eq 'workstream') { $wsIds   += $kid.id }
                elseif ($kidRole -eq 'epic')       { $pending += $kid.id }
            }
        }
    }
    if ($wsIds.Count -eq 0) { return }

    $hit = @(Get-Phases $State | Where-Object { $wsIds -contains $_.ws -and (Get-Prop $_ 'stage' '') -eq 'delivered' })
    if ($hit.Count -gt 0) {
        Fail 90 ("'$NodeId' has $($hit.Count) delivered phase(s) beneath it: $(($hit | ForEach-Object { $_.id }) -join ', '). " +
                 "A delivery record cites evidence that exists and checks that were run. If delivered work needs redoing, that is a NEW phase whose scope says what it supersedes.")
    }
}

# --------------------------------------------------------- gate conformance --
# P3, second fact: the artifact must CONFORM, not merely exist.

# The non-repo implement artifact. Shared by 'self', 'external', and by an 'agent' phase
# that declares no repos.
function Assert-ActLog {
    param([string]$PhaseDirPath, [string]$MissingMessage)
    $log = Join-Path $PhaseDirPath 'act-log.md'
    if (-not (Test-Path -LiteralPath $log)) { Fail 96 $MissingMessage }
    $c = Get-Content -LiteralPath $log -Raw -Encoding UTF8
    if ($c -notmatch 'Done by:')  { Fail 96 "'act-log.md' must carry a 'Done by:' line naming who acted." }
    if ($c -notmatch 'Done on:')  { Fail 96 "'act-log.md' must carry a 'Done on:' line dating the act." }
}

# ------------------------------------------------- what a gate contract means --
# A gate contract is NOT decided by $content -notmatch '<literal>' - a bare substring
# search anywhere in the file. That fails in BOTH directions. It refuses a plan that
# enumerates its changes under a heading '## Changes' because the contract wants a colon,
# and it accepts one whose only occurrence of the word is 'Changes: none' - or a
# grounding.md that satisfies the gate on a code span quoting the contract's own regex
# while its real answers are headings the check cannot see.
#
# The accepted forms are counted, not invented: across real artifacts in three projects
# they are 'Label:', '**Label:**', '## Label:', '## Label', '## 7. Changes', '*Label:' and
# indented variants of each. Nearly every plan measured uses a heading form, which a
# colon-only contract cannot see at all.
#
# LINE-BASED, never (?m) over the raw text. Artifacts arrive both CRLF and LF, and under
# (?m) the .NET '$' anchors before the \n with the \r unconsumed, so a pattern can fail to
# reach it across a CRLF ending. No line still carries a CR after Get-Content, so
# splitting first disarms that rather than navigating it.
#
# Locals are La-prefixed throughout. PowerShell variable names are case-insensitive
# and a param type constraint follows the name, so a local sharing a name with a
# parameter IS that parameter.

# Does this ONE line introduce $LaLabel? $null when it does not; otherwise what is
# left on the line after the label, and the heading level it sits at - 7 for a
# non-heading, so a plain label line owns the deepest possible section.
function Get-LabelIntroducer {
    param([string]$LaLine, [string]$LaLabel)

    $laText  = $LaLine -replace '^[ \t>]+', ''
    $laLevel = 7
    $laHead  = [regex]::Match($laText, '^(#{1,6})[ \t]+')
    if ($laHead.Success) { $laLevel = $laHead.Groups[1].Value.Length }

    $laText = $laText -replace '^#{1,6}[ \t]+', ''
    $laText = $laText -replace '^[-*+][ \t]+', ''
    $laText = $laText -replace '^\d+[.)][ \t]+', ''
    $laText = $laText -replace '^[*_]{1,3}[ \t]*', ''

    $laPattern = '^' + [regex]::Escape($LaLabel) + '\b[ \t]*[*_]{0,3}[ \t]*:?[ \t]*[*_]{0,3}[ \t]*(?<rest>.*?)[ \t\r]*$'
    $laMatch   = [regex]::Match($laText, $laPattern, 'IgnoreCase')
    if (-not $laMatch.Success) { return $null }

    $laRest = $laMatch.Groups['rest'].Value -replace '[*_`\s]+$', ''
    return [pscustomobject]@{ Rest = $laRest; Level = $laLevel }
}

# ANSWERED: content on the introducer line, or a non-blank line in the section
# below it. A section runs to the next heading at the SAME OR HIGHER level; a
# DEEPER heading is PART of the section. That last clause is not a nicety - the
# house style is '## Changes:' followed by '### 1. <path>', and treating a deeper
# heading as the end of the section refuses real plans in that style.
#
# -LaNotTableRow SKIPS table rows while scanning instead of accepting them, so a
# section holding ONLY table rows falls through to $false. Set by the 'verify'
# limb ALONE: 'verify-report.md' is REQUIRED to
# carry a per-check table, and a bare 'Positive control:' line directly above it
# would be answered BY THAT TABLE, so the limb could never refuse. Skipping - rather
# than treating a table row as closing the section - is deliberate: it still
# accepts a control written below the table, which is a real layout and not the
# defect. The switch defaults OFF, so the other six call sites ('Measured',
# 'Not read', 'Changes', 'Reversible', 'Observable', and investigation.md's own
# 'Positive control') are unchanged. Re-measure before setting it anywhere else:
# real reports pass with it on, but some of them would be refused if the same-line
# limb above were dropped as well.
function Test-LabelAnswered {
    param([string[]]$LaLines, [string]$LaLabel, [switch]$LaNotTableRow)

    for ($laI = 0; $laI -lt $LaLines.Count; $laI++) {
        $laIntro = Get-LabelIntroducer $LaLines[$laI] $LaLabel
        if ($null -eq $laIntro) { continue }
        if ($laIntro.Rest -match '\S') { return $true }
        for ($laJ = $laI + 1; $laJ -lt $LaLines.Count; $laJ++) {
            $laNext = $LaLines[$laJ].TrimEnd("`r")
            if ($laNext -notmatch '\S') { continue }
            $laH = [regex]::Match($laNext, '^[ \t]*(#{1,6})[ \t]+')
            if ($laH.Success -and $laH.Groups[1].Value.Length -le $laIntro.Level) { break }
            if ($LaNotTableRow -and $laNext -match '^[ \t>]*\|') { continue }
            return $true
        }
    }
    return $false
}

# ENUMERATED: the section carries STRUCTURE rather than prose - a deeper heading, a
# list bullet, a numbered item, a table row, or a fenced code block. Used by the
# 'plan' limb only, which is the one contract that asks for changes to be listed
# rather than described. 'Changes: none' is exactly the answer this refuses.
function Test-LabelEnumerated {
    param([string[]]$LaLines, [string]$LaLabel)

    for ($laI = 0; $laI -lt $LaLines.Count; $laI++) {
        $laIntro = Get-LabelIntroducer $LaLines[$laI] $LaLabel
        if ($null -eq $laIntro) { continue }
        for ($laJ = $laI + 1; $laJ -lt $LaLines.Count; $laJ++) {
            $laNext = $LaLines[$laJ].TrimEnd("`r")
            $laH = [regex]::Match($laNext, '^[ \t]*(#{1,6})[ \t]+')
            if ($laH.Success) {
                if ($laH.Groups[1].Value.Length -le $laIntro.Level) { break }
                return $true
            }
            if ($laNext -match '^[ \t]*([-*+][ \t]|\d+[.)][ \t]|\||```|~~~)') { return $true }
        }
    }
    return $false
}

# $TcCfg is the project's parsed keel.json, or $null. It is a PARAMETER and not something
# this function resolves, because $Slug locates the STATE directory and nothing here locates
# the PROJECT directory - the one caller already holds $proj, and re-resolving would give a
# contract checker its own exit-91 failure mode. Get-HandoffDir takes $HoProj/$HoCfg for the
# same reason. Tc-prefixed: locals are prefixed per function in this file, because a local
# sharing a parameter's name IS that parameter.
function Test-Contract {
    param($State, $PhaseObj, [string]$GateName, [string]$VerdictValue, [string]$Slug, $TcCfg)

    # Verdicts that record a non-event carry no artifact requirement.
    if ($GateName -eq 'human') { return }
    if ($VerdictValue -eq 'N/A') { return }
    if ($GateName -eq 'investigate' -and $VerdictValue -eq 'BLOCKED') { return }
    if ($GateName -eq 'plan'   -and $VerdictValue -eq 'REJECTED') { return }

    $phaseDir = Get-PhaseDir $Slug $PhaseObj.id
    if (-not (Test-Path -LiteralPath $phaseDir)) {
        Fail 96 "Phase directory '$phaseDir' does not exist, so gate '$GateName' has no artifact. Write the artifact before recording a verdict (charter P3)."
    }

    # --- implement: the artifact depends on the actor, never the gate list (P18)
    if ($GateName -eq 'implement') {
        $phaseActor    = Get-Prop $PhaseObj 'actor' 'agent'
        $declaredRepos = @(Get-Prop $PhaseObj 'repos' @())
        if ($phaseActor -eq 'agent') {
            $patches = @(Get-ChildItem -LiteralPath $phaseDir -Filter 'changes-*.patch' -File -ErrorAction SilentlyContinue)

            # An agent phase whose legitimate output is documents, in a project with no
            # repos, has NO satisfiable artifact if the patch is demanded unconditionally,
            # while 'self' and 'external' have act-log.md. Research, analysis and
            # bookkeeping projects are mostly such phases. A phase that declares no repos
            # may satisfy the gate either way. WIDENING only (P24): >= 1 patch still passes
            # exactly as before, so nothing already recorded is invalidated.
            if ($declaredRepos.Count -eq 0) {
                if ($patches.Count -eq 0) {
                    Assert-ActLog $phaseDir "Gate 'implement' on an agent phase that declares no repos needs either a 'changes-<repo>.patch' or an 'act-log.md' in '$phaseDir'. Found neither. If the phase produced code, declare its repo with add-repo and revise-phase -Repos; if it produced documents, write act-log.md."
                }
                return
            }

            if ($patches.Count -eq 0) {
                Fail 96 "Gate 'implement' on an agent phase needs at least one 'changes-<repo>.patch' in '$phaseDir'. Found none."
            }
            foreach ($r in $declaredRepos) {
                $want = "changes-$r.patch"
                if (-not (Test-Path -LiteralPath (Join-Path $phaseDir $want))) {
                    Fail 96 "Phase declares repo '$r' but '$want' is not in '$phaseDir'. Every declared repo gets its own patch (the multi-repo trap)."
                }
            }
        }
        else {
            Assert-ActLog $phaseDir "Gate 'implement' on a '$phaseActor' phase needs 'act-log.md' in '$phaseDir'. Found none."
        }
        return
    }

    $artifactName = $GateArtifacts[$GateName]
    if ([string]::IsNullOrWhiteSpace($artifactName)) { return }

    $artifactPath = Join-Path $phaseDir $artifactName
    if (-not (Test-Path -LiteralPath $artifactPath)) {
        Fail 96 "Gate '$GateName' requires '$artifactName' in '$phaseDir'. It is not there."
    }

    $content = Get-Content -LiteralPath $artifactPath -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($content)) {
        Fail 96 "'$artifactName' exists but is empty. An artifact that exists and says nothing is the failure this check is for."
    }
    $lines = @(Get-Content -LiteralPath $artifactPath -Encoding UTF8)

    switch ($GateName) {

        'ground' {
            if (-not (Test-LabelAnswered $lines 'Measured')) {
                Fail 96 "'grounding.md' must ANSWER 'Measured' - the label followed by what you actually ran or read, either on the same line or as a section under it (charter P7). '## Measured' with a body counts; the word appearing inside a quotation or a code span does not."
            }
            if (-not (Test-LabelAnswered $lines 'Not read')) {
                Fail 96 "'grounding.md' must ANSWER 'Not read' - the label followed by the gaps and why they did not matter. '## Not read' with a body counts. An inventory whose gaps are unstated reads as complete."
            }
        }

        'investigate' {
            if (-not (Test-LabelAnswered $lines 'Positive control')) {
                Fail 96 "'investigation.md' must ANSWER 'Positive control' - the second query proving the instrument would have found the thing had it been there (charter P7). The label with nothing after it is not an answer."
            }
        }

        'plan' {
            if (-not (Test-LabelAnswered $lines 'Changes')) {
                Fail 96 "'plan.md' must ANSWER 'Changes' - the label followed by what will change. '## Changes' with a body counts, and so does 'Changes:' with the list under it."
            }
            if (-not (Test-LabelEnumerated $lines 'Changes')) {
                Fail 96 "'plan.md' names 'Changes' but does not ENUMERATE anything under it - no list, table, sub-heading or code block, only prose. 'Changes: none' is the case this refuses. Say which files, documents, forms, accounts or money change, one item each."
            }
        }

        'verify' {
            # Two conditions, not one. Asking only whether an id sits between two pipes fails
            # in opposite directions: it makes a BOLDED id in a real row invisible, and makes
            # an id quoted in PROSE into a phantom row - which carries no 'run-by:' and so
            # fails the whole report, even for a footnote documenting this very contract. So:
            # the line must BE a table row, and the id cell may carry emphasis. The contract
            # itself is unchanged - the detector was wrong, not the rule. Condition 1 tightens
            # (P24), and shipped with a corpus measurement standing in for a migration: on a
            # snapshot of every verify report then available, it changed no conformance
            # verdict and no matched-row count.
            #
            # ONE named expression, because two copies of it would be two authorities for what
            # a check row is (charter P10). The capture group is new and changes nothing about
            # what -match matches - it is what lets the rule below read the id out of the same
            # cell the detector selected on.
            $tcIdCell = '\|\s*[*_`]*\s*(W\d+\.\d+[a-z]?-C\d+)\s*[*_`]*\s*\|'
            $rows = @($lines | Where-Object { $_ -match '^\s*\|' -and $_ -match $tcIdCell })
            if ($rows.Count -eq 0) {
                Fail 96 "'verify-report.md' has no check rows. Expected at least one table row naming a check id like '| $($PhaseObj.id)-C1 |'."
            }

            # A THIRD face of this contract, and one the DETECTOR is not to blame for. A
            # verifier writes a correct, fully attributed main table and then a short RECAP
            # table lower in the same report, repeating ids the main table had already
            # introduced and attributed. Every recap row is a real table row holding a real
            # check-id cell, so the detector selects it correctly - and none carries
            # 'run-by:', so a row-level rule refuses the whole report. The repair a session
            # reaches for is to DELETE the recap table from a correct report, i.e. this
            # mechanism editing the project's own evidence record to satisfy itself. So the
            # rule moves and the detector does not: what must be attributed is every check
            # ID, on at least one of its rows, rather than every row.
            #
            # Order-independent on purpose. "First matching row wins" would refuse the same
            # report written with its recap ABOVE its main table, and would stop requiring
            # attribution of a row that legitimately repeats an id - a report may list
            # W4.2-C4 twice, as 'row 1: CONFIRMS' and 'row 2: CORRECTS'.
            #
            # WIDENING, not a tightening (charter P24): every report that conformed before
            # still conforms, because every row carrying 'run-by:' implies every id does.
            # Nothing in flight is stranded and no recorded verdict is invalidated. Measured
            # on a frozen snapshot of verify reports: none refused before, none refused
            # after, no change of conformance verdict, no change of matched-row count. That
            # zero carries a positive control, because a zero from an instrument that cannot
            # see movement is worth nothing: the same sweep run against a DETECTOR-narrowed
            # variant - the shape this deliberately does not take - moves the matched-row
            # count on some of those files.
            #
            # ONE further widening, disclosed rather than discovered: Groups[1] takes the
            # FIRST id cell on a row, so a row carrying two check-id cells attributes only the
            # first and the second is never required to carry 'run-by:' at all. Not live: no
            # measured row holds more than one id cell, with a positive control confirming
            # the instrument finds a two-id row when one is planted. If a house style ever
            # puts two checks on one row, this is the line to revisit.
            $tcAttributed = @{}
            foreach ($tcRow in $rows) {
                $tcId = [regex]::Match($tcRow, $tcIdCell).Groups[1].Value
                if (-not $tcAttributed.ContainsKey($tcId)) { $tcAttributed[$tcId] = $false }
                if ($tcRow -match 'run-by:') { $tcAttributed[$tcId] = $true }
            }
            $tcUnattributed = @(@($tcAttributed.Keys) | Where-Object { -not $tcAttributed[$_] } | Sort-Object)
            if ($tcUnattributed.Count -gt 0) {
                Fail 96 "$($tcUnattributed.Count) check id(s) in 'verify-report.md' have no row carrying 'run-by:': $($tcUnattributed -join ', '). Who ran a check is part of the result. A row repeating an id that another row already attributes is a recap, not a second unattributed check."
            }
            if (-not (Test-LabelAnswered $lines 'Positive control' -LaNotTableRow)) {
                Fail 96 "'verify-report.md' must ANSWER 'Positive control' - what proves the checks would have failed had the work been wrong. Every absence claim needs one (charter P7). The per-check table does NOT count: put the control on the label line, or in prose under it."
            }
        }

        'enact' {
            if (-not (Test-LabelAnswered $lines 'Reversible')) {
                Fail 96 "'enact-record.md' must ANSWER 'Reversible' - none, partial or full, for the act in front of you (charter P21)."
            }
            if (-not (Test-LabelAnswered $lines 'Observable')) {
                Fail 96 "'enact-record.md' must ANSWER 'Observable' - yes or no, and how the outcome is read back (charter P21)."
            }
        }

        'record' {
            # -cnotmatch, not -notmatch: PowerShell's -notmatch is case-INSENSITIVE,
            # so with it this limb would print the word 'uppercase' while accepting 'w4.2'
            # - a check that does not mean what it says. Measured before tightening
            # (charter P24): every delivery-record.md then available already carried the id
            # in genuine uppercase, so it strands nothing.
            if ($content -cnotmatch [regex]::Escape($PhaseObj.id.ToUpper())) {
                Fail 96 "'delivery-record.md' must name '$($PhaseObj.id.ToUpper())' in uppercase - it is the only index across projects, and this check is case-sensitive."
            }
            foreach ($r in @(Get-Prop $PhaseObj 'repos' @())) {
                if ($content -notmatch [regex]::Escape($r)) {
                    Fail 96 "'delivery-record.md' does not mention declared repo '$r'. One evidence reference per declared repo."
                }
            }

            # The third assertion, and the only one in this whole switch that is gated on
            # the project's own declaration.
            #
            # The QUESTION is universal and the REFUSAL is not, which is the entire design.
            # A docs set is opt-in, so refusing every project would strand pending phases
            # behind an exit 96 until every record was rewritten - the
            # tightening charter P24 forbids. The route the -cnotmatch limb above used is
            # unavailable here: that one shipped on the measured fact that every record
            # then measured already passed, and when this limb was added no measured record
            # carried a 'Docs impact' line. So the universal half is carried as prose
            # instead, in keel-run-phase gate 8 and PHASE_PROMPT_TEMPLATE.md, and this limb
            # refuses only where a docs root is declared.
            #
            # Presence and non-emptiness ONLY. keel-index.ps1's Resolve-DocsRoot is the one
            # authority on whether a docs declaration is VALID and refuses eleven ways at
            # exit 90 (charter P10); a second, weaker copy here would add a second tightening
            # to the one this limb is. Anything that is not a non-empty string reads as no
            # docs root, which can only ever OMIT this requirement, never invent one.
            $tcDocsRoot = ''
            if ($null -ne $TcCfg) {
                # Index the collection: .PSObject.Properties.Name throws under
                # Set-StrictMode when the object has no properties.
                $tcProp = $TcCfg.PSObject.Properties['docs']
                if ($null -ne $tcProp -and $tcProp.Value -is [string]) {
                    $tcDocsRoot = "$($tcProp.Value)".Trim()
                }
            }
            if ($tcDocsRoot -ne '') {
                # Test-LabelAnswered and NOT a fresh (?m)...$ regex. These artifacts are
                # written CRLF and .NET anchors $ before the \n with the \r unconsumed, so a
                # class omitting \r never reaches it - a correct file reporting nothing, with
                # no error and no exit code. The helper already ends
                # [ \t\r]*$ and accepts 'Docs impact: none', the bold form, and a
                # '## Docs impact' heading with content under it.
                if (-not (Test-LabelAnswered $lines 'Docs impact')) {
                    Fail 96 "'delivery-record.md' must ANSWER 'Docs impact' - this project declares a docs root ('$tcDocsRoot'), so every delivery record says which files under it this phase changed, or answers 'none'. What is required is the STATEMENT and not an edit: 'Docs impact: none' passes and is the common case."
                }
            }
        }
    }
}

# ---------------------------------------------------------- verify binding --
# A verify PASS or INCONCLUSIVE stores a fingerprint of what it verified: the phase folder,
# every git work tree the phase can write to, and any act-log 'Produced:' file no tree covers.
# The human, enact and record gates and 'status' re-take it and WARN naming what moved; they
# never refuse (charter P13 and P24).
#
# Every git call here goes through Invoke-Native, which decodes UTF-8: git's output decoded as
# codepage 437 stores a non-ASCII file name as 'deleted' without a word. This script never
# sets $OutputEncoding, so the paths piped to hash-object use Invoke-Native -NativeInput,
# which does - and which also sets the console input encoding, because without it the whole
# fingerprint fails in any session calling the wrapper from a shell at code page 65001.
#
# Two guarantees, because a broken binding must never read like an unmoved one:
# New-Binding and Compare-Binding never throw - a failure is stored or returned as 'error' - and
# every failure prints one line. Nothing here calls Fail.
#
# Every local and parameter carries a 'Bd' prefix: this script's param() block holds $Path,
# $Name, $Text, $Ws and forty more, and a local of the same name IS that parameter.

function Invoke-BindGit {
    param([string]$BdDir, [string[]]$BdArgs, [string[]]$BdIn)
    $bdAll = @('-C', $BdDir) + $BdArgs
    if ($null -ne $BdIn) { return (Invoke-Native -Exe 'git' -Arguments $bdAll -NativeInput $BdIn -NativeSplitStderr) }
    return (Invoke-Native -Exe 'git' -Arguments $bdAll -NativeSplitStderr)
}

function Get-BindGitMessage {
    # git's own words for a failed call, for the stored error: without them the error could
    # say a call failed and never why. Only 'fatal:' and 'error:' lines, or the
    # last line if there are none, so a line-ending warning naming some other file is not carried.
    #
    # Where the project has quarantine on (charter P23) the file name must not be stored. With
    # the names known, each is replaced literally and any quoted token after it. With none known -
    # the diff and ls-files calls, which run before the name list exists - the message is withheld
    # whole, because git has unquoted formats and no pattern can promise to catch a name there. A
    # leak cannot be taken back; the exit code and the command are still stored.
    param($BdRes, [bool]$BdMask, [string[]]$BdNames)
    $bdErrs = @($BdRes.StdErr | Where-Object { $_ })
    $bdPick = @($bdErrs | Where-Object { $_ -match '^(fatal|error):' })
    if ($bdPick.Count -eq 0) { $bdPick = @($bdErrs | Select-Object -Last 1) }
    $bdMsg = (@($bdPick) -join ' ').Trim()
    if (-not $bdMsg) { return '' }
    if ($BdMask) {
        if (@($BdNames).Count -eq 0) { return ": <git's message withheld: quarantine>" }
        # One pass, longest first. A name inside another name would otherwise be replaced first and
        # leave the rest of the longer one standing, and git's filter failures print the name
        # unquoted. Separate passes also rewrote a short name inside the text already written.
        # Select-Object -Unique, not Sort-Object -Unique: that one compares the sort property, so it
        # would keep one name of each length and leave the others unmasked.
        $bdForms = @(@($BdNames) + @($BdNames | ForEach-Object { $_ -replace '/', '\' }) | Select-Object -Unique | Sort-Object Length -Descending)
        $bdAlt = (@($bdForms | ForEach-Object { [regex]::Escape($_) }) -join '|')
        $bdMsg = [regex]::Replace($bdMsg, $bdAlt, '<masked: quarantine>')
        $bdMsg = $bdMsg -replace "'[^']*'", "'<masked: quarantine>'" -replace '"[^"]*"', '"<masked: quarantine>"'
    }
    return ": $bdMsg"
}

function Split-BindNul {
    param([string]$BdRaw)
    return @($BdRaw -split [char]0 | ForEach-Object { $_.Trim([char[]]@([char]13, [char]10)) } | Where-Object { $_ })
}

function Test-BindExempt {
    # The paths exempt by name, applied to the PROJECT tree only. Derived from keel-run-phase
    # gates 6 to 8. If those sections gain a required write to the project tree, add it here: a
    # missing row fails loud - a warning naming the path - never silent.
    #
    # -BdEpics, the epics above the phase's workstream (Get-BindEpics), is passed only by the
    # project-tree comparison in Compare-Binding. Get-BindPatchSha passes none, so a stored patch
    # hashes as it did when its binding was taken.
    param([string]$BdRel, [string]$BdWs, [string[]]$BdEpics = @())
    $bdR = $BdRel -replace '\\', '/'
    if ($bdR -eq 'reference/INDEX.md') { return $true }                # gate 8: the index rebuild
    if ($bdR -like 'plan/handoffs/*.md') { return $true }              # gate 8: the handoff
    if ($bdR -like "plan/workstreams/$($BdWs)_*.md") { return $true }  # gate 8: record appended to the spec
    if ($bdR -like "plan/prompts/$BdWs.*-prompt.md") { return $true }  # gate 8: the next phase's prompt
    foreach ($bdE in @($BdEpics)) {                                    # gate 8 and the planning skills: a record
        if ($bdE -and $bdR -like "plan/epics/$($bdE)_*.md") { return $true }  # appended to the document of an epic above
    }
    if ($bdR -like 'progress/*') { return $true }                      # every gate: shared progress, written by the gates themselves
    return $false
}

function Get-BindEpics {
    # The ids of the epics above a workstream, nearest first: its parent chain, epics only. Stops
    # at an empty parent, 'root', an id naming no node, or a repeat. None when no state is given.
    param($BdState, [string]$BdWs)
    $bdOut = New-Object System.Collections.Generic.List[string]
    if ($null -eq $BdState) { return @() }
    $bdSeen = @{}
    $bdNode = Find-Node $BdState $BdWs
    while ($null -ne $bdNode) {
        $bdPar = [string](Get-Prop $bdNode 'parent' '')
        if (-not $bdPar -or $bdPar -eq 'root' -or $bdSeen.ContainsKey($bdPar)) { break }
        $bdSeen[$bdPar] = $true
        $bdNode = Find-Node $BdState $bdPar
        if ($null -ne $bdNode -and [string](Get-Prop $bdNode 'role' '') -eq 'epic') { $bdOut.Add($bdPar) }
    }
    return @($bdOut)
}

function Test-BindVersionAckOnly {
    # True only when the working keel.json differs from the stored base in 'keelVersion' alone,
    # which is the one key ack-keel-version writes there. Without this, a version
    # acknowledgement alone warned '(project):keel.json (new since PASS)' at three gates. Any
    # other key still warns, and any failure
    # here returns false, which warns. A keel.json already differing from the base at verify is
    # not reached: its old content is only a hash, so it warns on any change, and recovering it
    # would need a new stored field for a case that is loud and rare (charter P12).
    param([string]$BdDir, [string]$BdBase)
    try {
        # './': a bare '<rev>:<path>' reads from the top of the work tree even under -C, which a
        # project in a subfolder of its repo is not at.
        $bdThen = Invoke-BindGit $BdDir @('show', "${BdBase}:./keel.json")
        if ($bdThen.Code -ne 0) { return $false }
        $bdA = $bdThen.Text | ConvertFrom-Json
        $bdB = Get-Content -LiteralPath (Join-Path $BdDir 'keel.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -eq $bdA -or $null -eq $bdB) { return $false }
        $bdA.PSObject.Properties.Remove('keelVersion')
        $bdB.PSObject.Properties.Remove('keelVersion')
        return (($bdA | ConvertTo-Json -Depth 20 -Compress) -ceq ($bdB | ConvertTo-Json -Depth 20 -Compress))
    }
    catch { return $false }
}

function Get-BindSha {
    param([byte[]]$BdBytes)
    $bdAlg = [System.Security.Cryptography.SHA256]::Create()
    try { return (([BitConverter]::ToString($bdAlg.ComputeHash($BdBytes)) -replace '-', '').ToLower()) }
    finally { $bdAlg.Dispose() }
}

function Get-BindFoldSha {
    # SHA-256 over the file's bytes with every 0x0D that precedes 0x0A removed, so a
    # line-ending repair is not a change. Latin-1 maps byte to character one for one, which keeps
    # a binary file's bytes faithful through the string replace.
    param([string]$BdFile)
    $bdL1 = [Text.Encoding]::GetEncoding(28591)
    $bdS = $bdL1.GetString([IO.File]::ReadAllBytes($BdFile)) -replace "`r`n", "`n"
    return (Get-BindSha -BdBytes ($bdL1.GetBytes($bdS)))
}

function Get-BindPatchSha {
    # A changes-*.patch hashed per file section, leaving out the sections for exempt paths,
    # so a patch re-taken after the record gate's own writes hashes the same and one re-taken after
    # a repair does not.
    param([string]$BdFile, [string]$BdWs)
    $bdL1 = [Text.Encoding]::GetEncoding(28591)
    $bdS = $bdL1.GetString([IO.File]::ReadAllBytes($BdFile)) -replace "`r`n", "`n"
    $bdKeep = New-Object System.Text.StringBuilder
    foreach ($bdSec in [regex]::Split($bdS, '(?m)^(?=diff --git )')) {
        if ($bdSec -match '^diff --git a/(\S+) b/(\S+)' -and (Test-BindExempt $Matches[2] $BdWs)) { continue }
        [void]$bdKeep.Append($bdSec)
    }
    return (Get-BindSha -BdBytes ($bdL1.GetBytes($bdKeep.ToString())))
}

function Get-BindFolderFiles {
    # Top-level files of the phase folder only; subfolders are not read.
    param([string]$BdDir, [string]$BdWs)
    $bdMap = @{}
    if (-not (Test-Path -LiteralPath $BdDir -PathType Container)) { return $bdMap }
    foreach ($bdF in @(Get-ChildItem -LiteralPath $BdDir -File)) {
        if ($bdF.Name -like 'changes-*.patch') { $bdMap[$bdF.Name] = Get-BindPatchSha $bdF.FullName $BdWs }
        else { $bdMap[$bdF.Name] = Get-BindFoldSha $bdF.FullName }
    }
    return $bdMap
}

function Get-BindTreeFiles {
    # Paths differing from $BdBase in the working tree, plus untracked files git does not ignore,
    # each hashed by 'git hash-object' with filters on, so a line-ending-only rewrite hashes the
    # same. A path that no longer exists is 'deleted'. Throws on any git failure; the
    # callers turn that into 'error'.
    #
    # -BdNoRenames, which the dispatch check passes: git diff reports a rename as the new name
    # alone, so a file renamed in the window would never show its old name as removed. The verify
    # binding does not pass it, so the fingerprints phases already hold are read as they were taken.
    param([string]$BdDir, [string]$BdBase, [bool]$BdMask, [switch]$BdNoRenames)
    $bdDiffArgs = @('diff', '--name-only', '--relative', '-z')
    if ($BdNoRenames) { $bdDiffArgs += '--no-renames' }
    $bdDiff = Invoke-BindGit $BdDir ($bdDiffArgs + @($BdBase))
    if ($bdDiff.Code -ne 0) { throw "git diff against $BdBase failed in '$BdDir' (exit $($bdDiff.Code))$(Get-BindGitMessage $bdDiff $BdMask @())" }
    $bdOth = Invoke-BindGit $BdDir @('ls-files', '-o', '--exclude-standard', '-z')
    if ($bdOth.Code -ne 0) { throw "git ls-files failed in '$BdDir' (exit $($bdOth.Code))$(Get-BindGitMessage $bdOth $BdMask @())" }
    $bdNames = @(@(Split-BindNul $bdDiff.Text) + @(Split-BindNul $bdOth.Text) | Sort-Object -Unique)
    $bdMap = @{}
    $bdPresent = New-Object System.Collections.Generic.List[string]
    foreach ($bdN in $bdNames) {
        if (Test-Path -LiteralPath (Join-Path $BdDir $bdN) -PathType Leaf) { $bdPresent.Add($bdN) }
        else { $bdMap[$bdN] = 'deleted' }
    }
    if ($bdPresent.Count -gt 0) {
        # --stdin-paths reads a path from the top of the work tree even under -C, where the names
        # above are relative to $BdDir, so a project in a subfolder of its repo would fail 0 of
        # N. The map stays keyed by the relative name.
        $bdPre = Invoke-BindGit $BdDir @('rev-parse', '--show-prefix')
        $bdPrefix = if ($bdPre.Code -eq 0) { $bdPre.Text.Trim() } else { '' }
        $bdFromTop = @($bdPresent | ForEach-Object { "$bdPrefix$_" })
        $bdH = Invoke-BindGit $BdDir @('hash-object', '--stdin-paths') $bdFromTop
        $bdHs = @($bdH.Output | Where-Object { $_ } | ForEach-Object { $_.Trim() })
        if ($bdH.Code -ne 0 -or $bdHs.Count -ne $bdPresent.Count) {
            throw "git hash-object failed in '$BdDir' (exit $($bdH.Code), $($bdHs.Count) of $($bdPresent.Count) hashed)$(Get-BindGitMessage $bdH $BdMask ($bdFromTop + $bdPresent.ToArray()))"
        }
        for ($bdI = 0; $bdI -lt $bdPresent.Count; $bdI++) { $bdMap[$bdPresent[$bdI]] = $bdHs[$bdI] }
    }
    return $bdMap
}

function Get-BindDigest {
    # SHA-256 over the sorted 'path NUL hash' lines - ordinal sort, so it cannot vary by culture.
    param([hashtable]$BdMap)
    [string[]]$bdKeys = @($BdMap.Keys | ForEach-Object { [string]$_ })
    [Array]::Sort($bdKeys, [StringComparer]::Ordinal)
    $bdLines = @($bdKeys | ForEach-Object { "$_`0$($BdMap[$_])" })
    return (Get-BindSha -BdBytes ([Text.Encoding]::UTF8.GetBytes(($bdLines -join "`n"))))
}

function Get-BindMap {
    # A stored map comes back from state.json as a PSCustomObject; a fresh one is a hashtable.
    # Both become a hashtable here. Properties are enumerated, never read as '.Properties.Name',
    # which throws under strict mode on an object with none.
    param($BdObj)
    $bdMap = @{}
    if ($null -eq $BdObj) { return $bdMap }
    if ($BdObj -is [System.Collections.IDictionary]) {
        foreach ($bdK in @($BdObj.Keys)) { $bdMap[[string]$bdK] = [string]$BdObj[$bdK] }
        return $bdMap
    }
    foreach ($bdP in @($BdObj.PSObject.Properties)) { $bdMap[$bdP.Name] = [string]$bdP.Value }
    return $bdMap
}

function Get-BindQuarRoot {
    return (([IO.Path]::GetFullPath((Join-Path $KeelHome 'quarantine'))).TrimEnd('\').ToLower() + '\')
}

function Get-BindTrees {
    # Which work trees a phase can write to. The project root, named '(project)', when
    # keel.json has git: true - and if it is not a work tree for ANY reason, that is an error, not
    # a silent bind of the folder alone. Then each phase repo from
    # keel.json, kept only if it is a work tree, de-duplicated by full path. Nothing under the
    # quarantine store is ever bound.
    param($BdProj, $BdCfg, $BdPhaseObj)
    $bdTrees = @()
    $bdSeen = @{}
    $bdQuar = Get-BindQuarRoot
    $bdRoot = ([IO.Path]::GetFullPath($BdProj.Root)).TrimEnd('\')
    $bdNeedGit = [bool](Get-Prop $BdCfg 'git' $false)
    $bdRepoNames = @(Get-Prop $BdPhaseObj 'repos' @())
    if (($bdNeedGit -or $bdRepoNames.Count -gt 0) -and $null -eq (Get-Command git -ErrorAction SilentlyContinue)) {
        throw 'git not found on PATH'
    }
    if ($bdNeedGit -and -not ($bdRoot.ToLower() + '\').StartsWith($bdQuar)) {
        $bdRp = Invoke-BindGit $bdRoot @('rev-parse', '--is-inside-work-tree')
        if ($bdRp.Code -ne 0 -or $bdRp.Text.Trim() -ne 'true') {
            throw "the project root is not a git work tree (rev-parse exit $($bdRp.Code))"
        }
        $bdTrees += [pscustomobject]@{ name = $BindProjectTree; dir = $bdRoot }
        $bdSeen[$bdRoot.ToLower()] = $true
    }
    $bdReg = Get-Prop $BdCfg 'repos' $null
    foreach ($bdRn in $bdRepoNames) {
        $bdRepoPath = [string](Get-Prop (Get-Prop $bdReg $bdRn $null) 'path' '')
        if (-not $bdRepoPath) { continue }
        $bdTreeDir = if ([IO.Path]::IsPathRooted($bdRepoPath)) { $bdRepoPath } else { Join-Path $bdRoot $bdRepoPath }
        $bdTreeDir = ([IO.Path]::GetFullPath($bdTreeDir)).TrimEnd('\')
        if ($bdSeen.ContainsKey($bdTreeDir.ToLower())) { continue }
        if (($bdTreeDir.ToLower() + '\').StartsWith($bdQuar)) { continue }
        if (-not (Test-Path -LiteralPath $bdTreeDir -PathType Container)) { continue }
        $bdTr = Invoke-BindGit $bdTreeDir @('rev-parse', '--is-inside-work-tree')
        if ($bdTr.Code -ne 0 -or $bdTr.Text.Trim() -ne 'true') { continue }
        $bdTrees += [pscustomobject]@{ name = $bdRn; dir = $bdTreeDir }
        $bdSeen[$bdTreeDir.ToLower()] = $true
    }
    return $bdTrees
}

function Get-BindStoredDir {
    # The folder a binding stores for a tree. In a project that shares its progress the binding is
    # committed with the project and read on other machines, so it names the folder relative to the
    # project folder: '.' for the project itself, a declared repo by its keel.json path as written
    # there, any other folder by its relative path. Only a folder with no relative form (another
    # drive) keeps its full path. Per machine, the full path, as it always was. Never throws.
    param([string]$BdRoot, [string]$BdFull, $BdCfg, [bool]$BdShared)
    if (-not $BdShared -or [string]::IsNullOrWhiteSpace($BdFull)) { return $BdFull }
    try {
        $bdRootFull = ([IO.Path]::GetFullPath($BdRoot)).TrimEnd('\')
        $bdFullN = ([IO.Path]::GetFullPath($BdFull)).TrimEnd('\')
        if ($bdFullN -ieq $bdRootFull) { return '.' }
        $bdReg = Get-Prop $BdCfg 'repos' $null
        if ($null -ne $bdReg) {
            foreach ($bdRegP in @($bdReg.PSObject.Properties)) {
                $bdRegPath = [string](Get-Prop $bdRegP.Value 'path' '')
                if (-not $bdRegPath) { continue }
                $bdRegFull = if ([IO.Path]::IsPathRooted($bdRegPath)) { $bdRegPath } else { Join-Path $bdRootFull $bdRegPath }
                if (([IO.Path]::GetFullPath($bdRegFull)).TrimEnd('\') -ieq $bdFullN) { return $bdRegPath }
            }
        }
        $bdRel = ([Uri]($bdRootFull + '\')).MakeRelativeUri([Uri]($bdFullN + '\'))
        if ($bdRel.IsAbsoluteUri) { return $BdFull }
        $bdRelText = [Uri]::UnescapeDataString($bdRel.ToString()).Replace('/', '\').TrimEnd('\')
        if (-not $bdRelText) { return '.' }
        return $bdRelText
    }
    catch { return $BdFull }
}

function Resolve-BindTreeDir {
    # A stored tree folder as a full path: a rooted one as stored (a per-machine binding, or one an
    # older keel wrote), a relative one against the project folder. Never against the working
    # directory, which is wherever the command happened to be run from.
    param([string]$BdRoot, [string]$BdDir)
    if ([string]::IsNullOrWhiteSpace($BdDir) -or [IO.Path]::IsPathRooted($BdDir)) { return $BdDir }
    return ([IO.Path]::GetFullPath((Join-Path $BdRoot $BdDir))).TrimEnd('\')
}

function Get-BindSafeText {
    # A binding error's text as it is stored. In a project that shares its progress it is committed,
    # and a failed git call names the folder it ran in, so each declared repo's folder and then the
    # project folder are put back in their stored form, in either slash and any case, and any user
    # folder path left is written '~'. Per machine, the text as it is. Never throws.
    param([string]$BdText, [string]$BdRoot, $BdCfg, [bool]$BdShared)
    if (-not $BdShared -or [string]::IsNullOrEmpty($BdText)) { return $BdText }
    try {
        $bdOut = $BdText
        $bdRootFull = ([IO.Path]::GetFullPath($BdRoot)).TrimEnd('\')
        $bdPairs = New-Object System.Collections.Generic.List[object]
        $bdReg = Get-Prop $BdCfg 'repos' $null
        if ($null -ne $bdReg) {
            foreach ($bdRegP in @($bdReg.PSObject.Properties)) {
                $bdRegPath = [string](Get-Prop $bdRegP.Value 'path' '')
                if (-not $bdRegPath -or [IO.Path]::IsPathRooted($bdRegPath)) { continue }
                $bdPairs.Add(@(([IO.Path]::GetFullPath((Join-Path $bdRootFull $bdRegPath))).TrimEnd('\'), $bdRegPath))
            }
        }
        $bdPairs.Add(@($bdRootFull, '.'))
        foreach ($bdPair in $bdPairs) {
            foreach ($bdForm in @($bdPair[0], ($bdPair[0] -replace '\\', '/'))) {
                $bdOut = [regex]::Replace($bdOut, [regex]::Escape($bdForm), $bdPair[1].Replace('$', '$$'), 'IgnoreCase')
            }
        }
        $bdOut = [regex]::Replace($bdOut, '(?i)[A-Za-z]:[\\/]+Users[\\/]+[^\\/''"\s]+', '~')
        $bdOut = [regex]::Replace($bdOut, '(?i)/[A-Za-z]/Users/[^/''"\s]+', '~')
        return $bdOut
    }
    catch { return $BdText }
}

function Get-BindProduced {
    # act-log.md 'Produced:' paths that NO bound tree covers - outside every tree, or inside one
    # but ignored by git. A path in the quarantine store is keyed by a hash of the path, so
    # its name is never stored or printed.
    param([string]$BdPhaseDir, [string]$BdRoot, [object[]]$BdTrees)
    $bdMap = @{}
    $bdAl = Join-Path $BdPhaseDir 'act-log.md'
    if (-not (Test-Path -LiteralPath $bdAl -PathType Leaf)) { return $bdMap }
    $bdQuar = Get-BindQuarRoot
    foreach ($bdLine in @(Get-Content -LiteralPath $bdAl -Encoding UTF8)) {
        if ($bdLine -notmatch '^\s*(?:[-*]\s*)?\**Produced\**\s*:\s*(.+)$') { continue }
        foreach ($bdTok in @($Matches[1] -split '[,;]')) {
            $bdT = $bdTok.Trim().Trim([char[]]@('`', '*')).Trim()
            if (-not $bdT) { continue }
            try { $bdFull = [IO.Path]::GetFullPath($(if ([IO.Path]::IsPathRooted($bdT)) { $bdT } else { Join-Path $BdRoot $bdT })) }
            catch { continue }
            $bdCovered = $false
            foreach ($bdTr in @($BdTrees)) {
                $bdTd = [string](Get-Prop $bdTr 'dir' '')
                $bdTk = $bdTd.TrimEnd('\').ToLower() + '\'
                if (-not $bdFull.ToLower().StartsWith($bdTk)) { continue }
                $bdRel = $bdFull.Substring($bdTk.Length) -replace '\\', '/'
                if ((Invoke-BindGit $bdTd @('check-ignore', '-q', '--', $bdRel)).Code -ne 0) { $bdCovered = $true }
            }
            if ($bdCovered) { continue }
            $bdKey = $bdT
            if ($bdFull.ToLower().StartsWith($bdQuar)) {
                $bdKey = 'quarantine-store file ' + (Get-BindSha -BdBytes ([Text.Encoding]::UTF8.GetBytes($bdFull.ToLower()))).Substring(0, 12)
            }
            if (Test-Path -LiteralPath $bdFull -PathType Leaf) { $bdMap[$bdKey] = Get-BindFoldSha $bdFull }
            else { $bdMap[$bdKey] = 'missing' }
        }
    }
    return $bdMap
}

function New-Binding {
    # Taken at record-verdict -Gate verify with PASS or INCONCLUSIVE. Never throws.
    param($BdProj, $BdCfg, $BdPhaseObj, [string]$BdVerdict)
    $bdOut = [pscustomobject]@{ takenAt = (Now); boundTo = $BdVerdict; folder = @{}; trees = @(); produced = @{}; error = $null }
    try {
        $bdWsId = Ws-Of-Phase $BdPhaseObj.id
        $bdPd = Get-PhaseDir $BdProj.Slug $BdPhaseObj.id
        $bdFolder = Get-BindFolderFiles $bdPd $bdWsId
        $bdTreeList = @(Get-BindTrees $BdProj $BdCfg $BdPhaseObj)
        # The reading takes full folders; what is stored is each folder's stored form, relative to
        # the project in a project that shares its progress (Get-BindStoredDir).
        $bdShared = Test-SharedProgress $BdProj.Slug
        $bdStored = @()
        foreach ($bdTr in $bdTreeList) {
            $bdHd = Invoke-BindGit $bdTr.dir @('rev-parse', '--verify', '-q', 'HEAD')
            $bdBase = if ($bdHd.Code -eq 0 -and $bdHd.Text.Trim()) { $bdHd.Text.Trim() } else { $BindEmptyTree }
            $bdFiles = Get-BindTreeFiles $bdTr.dir $bdBase (Test-Quarantine $BdCfg)
            $bdStored += [pscustomobject]@{
                name   = $bdTr.name
                dir    = (Get-BindStoredDir $BdProj.Root $bdTr.dir $BdCfg $bdShared)
                base   = $bdBase
                count  = $bdFiles.Count
                digest = (Get-BindDigest $bdFiles)
                files  = $(if ($bdFiles.Count -le $BindCap) { $bdFiles } else { $null })
            }
        }
        $bdProduced = Get-BindProduced $bdPd $BdProj.Root $bdTreeList
        $bdOut.folder   = $bdFolder
        $bdOut.trees    = $bdStored
        $bdOut.produced = $bdProduced
    }
    catch {
        $bdOut.folder   = @{}
        $bdOut.trees    = @()
        $bdOut.produced = @{}
        $bdOut.error    = Get-BindSafeText $_.Exception.Message $BdProj.Root $BdCfg (Test-SharedProgress $BdProj.Slug)
    }
    return $bdOut
}

function New-BindMove {
    param([string]$BdWhere, [string]$BdWhat, [string]$BdHow)
    return [pscustomobject]@{ where = $BdWhere; path = $BdWhat; how = $BdHow }
}

function Format-BindMoved {
    # The one formatter for both renderings, so a stored entry is never re-split to print it:
    # stored '<where>:<path> (<how>)' (bindingCheck.moved), printed '<where>: <path> (<how>)'.
    param($BdItem, [switch]$BdStored)
    if ($BdStored) { return "$($BdItem.where):$($BdItem.path) ($($BdItem.how))" }
    return "$($BdItem.where): $($BdItem.path) ($($BdItem.how))"
}

function Compare-Binding {
    # Re-takes the bound scope - each STORED tree against its STORED base, so the enact gate's
    # commit moves nothing - and returns what moved, exemptions dropped. A binding that
    # failed at verify, or a comparison that fails now, comes back as 'error', never as an empty
    # list: silence would read exactly like a phase that has no binding at all. Never throws.
    # -BdState, when given, names the epics above the phase's workstream, whose documents the
    # project-tree comparison exempts (Test-BindExempt).
    param($BdOld, $BdProj, $BdPhaseObj, $BdState = $null)
    $bdRes = [pscustomobject]@{ moved = @(); error = $null; notTaken = $false }
    $bdErr = Get-Prop $BdOld 'error' $null
    if ($bdErr) { $bdRes.error = [string]$bdErr; $bdRes.notTaken = $true; return $bdRes }
    try {
        $bdMoved = New-Object System.Collections.Generic.List[object]
        $bdWsId = Ws-Of-Phase $BdPhaseObj.id
        $bdEpics = @(Get-BindEpics $BdState $bdWsId)
        $bdPd = Get-PhaseDir $BdProj.Slug $BdPhaseObj.id
        # An unreadable config masks: not knowing whether a project is quarantined is not 'it is not'.
        $bdCmpCfg = Read-ProjectConfig $BdProj.ConfigPath
        $bdMaskErr = ($null -eq $bdCmpCfg) -or (Test-Quarantine $bdCmpCfg)

        $bdOldF = Get-BindMap (Get-Prop $BdOld 'folder' $null)
        $bdNowF = Get-BindFolderFiles $bdPd $bdWsId
        foreach ($bdK in @($bdOldF.Keys | Sort-Object)) {
            if ($BindFolderExempt -contains $bdK) { continue }
            if (-not $bdNowF.ContainsKey($bdK)) { $bdMoved.Add((New-BindMove 'phase folder' $bdK 'removed')) }
            elseif ($bdNowF[$bdK] -ne $bdOldF[$bdK]) { $bdMoved.Add((New-BindMove 'phase folder' $bdK 'changed')) }
        }
        foreach ($bdK in @($bdNowF.Keys | Sort-Object)) {
            if ($bdOldF.ContainsKey($bdK) -or $BindFolderExempt -contains $bdK) { continue }
            if ($bdK -match $BindFolderArtifact) { $bdMoved.Add((New-BindMove 'phase folder' $bdK 'new')) }
        }

        # Copies of the stored trees with each folder made full: a relative one (a shared project's)
        # against the project folder, a rooted one as stored. The stored objects are never written,
        # so whatever re-serialises the verify entry later still holds what was stored.
        $bdOldTrees = @(@(Get-Prop $BdOld 'trees' @()) | ForEach-Object {
            [pscustomobject]@{
                name   = (Get-Prop $_ 'name' '')
                dir    = (Resolve-BindTreeDir $BdProj.Root ([string](Get-Prop $_ 'dir' '')))
                base   = (Get-Prop $_ 'base' '')
                count  = (Get-Prop $_ 'count' 0)
                digest = (Get-Prop $_ 'digest' '')
                files  = (Get-Prop $_ 'files' $null)
            }
        })
        foreach ($bdTr in $bdOldTrees) {
            $bdTn = [string](Get-Prop $bdTr 'name' '')
            $bdTreeDir = [string](Get-Prop $bdTr 'dir' '')
            $bdTreeBase = [string](Get-Prop $bdTr 'base' '')
            $bdNowT = Get-BindTreeFiles $bdTreeDir $bdTreeBase $bdMaskErr
            $bdOldFiles = Get-Prop $bdTr 'files' $null
            if ($null -eq $bdOldFiles) {
                # Over the cap at verify: only the digest was stored, so exemptions cannot apply.
                if ((Get-BindDigest $bdNowT) -ne [string](Get-Prop $bdTr 'digest' '')) {
                    $bdMoved.Add((New-BindMove $bdTn "($(Get-Prop $bdTr 'count' 0) paths bound, over the $BindCap cap - not itemised)" 'changed'))
                }
                continue
            }
            $bdOldT = Get-BindMap $bdOldFiles
            foreach ($bdK in @(@($bdOldT.Keys) + @($bdNowT.Keys) | Sort-Object -Unique)) {
                if ($bdTn -eq $BindProjectTree -and (Test-BindExempt $bdK $bdWsId $bdEpics)) { continue }
                $bdO = $null; $bdN = $null
                if ($bdOldT.ContainsKey($bdK)) { $bdO = [string]$bdOldT[$bdK] }
                if ($bdNowT.ContainsKey($bdK)) { $bdN = [string]$bdNowT[$bdK] }
                if ($bdO -eq $bdN) { continue }
                if ($bdTn -eq $BindProjectTree -and $bdK -eq 'keel.json' -and $null -eq $bdO -and $null -ne $bdN -and (Test-BindVersionAckOnly $bdTreeDir $bdTreeBase)) { continue }
                $bdHow = 'changed'
                if ($null -eq $bdO) { $bdHow = 'new since PASS' } elseif ($null -eq $bdN) { $bdHow = 'reverted since PASS' }
                $bdMoved.Add((New-BindMove $bdTn $bdK $bdHow))
            }
        }

        $bdOldP = Get-BindMap (Get-Prop $BdOld 'produced' $null)
        $bdNowP = Get-BindProduced $bdPd $BdProj.Root $bdOldTrees
        foreach ($bdK in @(@($bdOldP.Keys) + @($bdNowP.Keys) | Sort-Object -Unique)) {
            $bdO = $null; $bdN = $null
            if ($bdOldP.ContainsKey($bdK)) { $bdO = $bdOldP[$bdK] }
            if ($bdNowP.ContainsKey($bdK)) { $bdN = $bdNowP[$bdK] }
            if ($bdO -ne $bdN) { $bdMoved.Add((New-BindMove 'Produced' $bdK 'changed')) }
        }
        $bdRes.moved = $bdMoved.ToArray()
    }
    catch {
        $bdRes.error = $_.Exception.Message
        try { $bdRes.error = Get-BindSafeText $bdRes.error $BdProj.Root (Read-ProjectConfig $BdProj.ConfigPath) (Test-SharedProgress $BdProj.Slug) } catch { }
    }
    return $bdRes
}

function Write-BindGateLines {
    # What a comparing gate prints, before its own 'gate ... =' line. Nothing when nothing moved.
    param([string]$BdPhaseId, $BdOld, $BdCheck)
    if ($BdCheck.error) {
        if ($BdCheck.notTaken) { Say "WARNING: could not compare $BdPhaseId's verify binding - it was not taken at verify ($($BdCheck.error)). This gate's verdict is recorded regardless." }
        else { Say "WARNING: could not compare $BdPhaseId's verify binding: $($BdCheck.error). This gate's verdict is recorded regardless." }
        return
    }
    $bdM = @($BdCheck.moved)
    if ($bdM.Count -eq 0) { return }
    Say "WARNING: $BdPhaseId's verify $(Get-Prop $BdOld 'boundTo' '?') (recorded $(Format-LocalStamp (Get-Prop $BdOld 'takenAt' $null))) no longer matches what it verified. $($bdM.Count) path(s) moved since:"
    foreach ($bdI in @($bdM | Select-Object -First 10)) { Say "  $(Format-BindMoved $bdI)" }
    if ($bdM.Count -gt 10) { Say "  ... and $($bdM.Count - 10) more" }
    Say "  If that was a repair, run another verify round before relying on the verdict (keel-run-phase gate 5). This gate's verdict is recorded regardless."
}

function Write-BindStatusLine {
    # One line per in-flight phase whose binding moved or could not be compared. Silent
    # otherwise (P16), and no git call at all for a phase with no binding. Wholly inside a
    # try/catch so a defect here cannot cut status short - session start reads everything below.
    param($BdProj, $BdPhaseObj, $BdState = $null)
    try {
        $bdOld = Get-Prop (Get-Prop (Get-Prop $BdPhaseObj 'gates' $null) 'verify' $null) 'binding' $null
        if ($null -eq $bdOld) { return }
        $bdChk = Compare-Binding $bdOld $BdProj $BdPhaseObj $BdState
        if ($bdChk.error) {
            $bdWhy = [string]$bdChk.error
            if ($bdChk.notTaken) { $bdWhy = "it was not taken at verify ($($bdChk.error))" }
            Say -Act -Kind binding-uncomparable "  WARNING: $($BdPhaseObj.id) verify binding could not be compared: $bdWhy."
            return
        }
        $bdM = @($bdChk.moved)
        if ($bdM.Count -eq 0) { return }
        Say -Act -Kind binding-moved "  WARNING: $($BdPhaseObj.id) verify $(Get-Prop $bdOld 'boundTo' '?') no longer matches what it verified: $($bdM.Count) path(s) moved since $(Format-LocalStamp (Get-Prop $bdOld 'takenAt' $null)), first $($bdM[0].where): $($bdM[0].path)."
    }
    catch {
        Say -Act -Kind binding-uncomparable "  WARNING: $(Get-Prop $BdPhaseObj 'id' '?') verify binding could not be compared: $($_.Exception.Message)."
    }
}

# ---------------------------------------------------------- dispatch check --
# 'dispatch-open' and 'dispatch-close' bracket a helper's run: an advisor, a plan reviewer or a
# verifier, each told by its brief that it reads and does not write. Open stores the same reading
# the verify binding takes; close re-takes it and names every path written while the helper was
# out, as WARNING lines and one 'dispatch-write' friction entry, so a close-out finds them by
# kind. A clean close prints and records nothing (charter P16), and neither command refuses
# because of what it finds: they detect, they do not block.
#
# What is read: the project root when keel.json has git: true, EVERY repo keel.json registers
# that is a git work tree (a helper can write anywhere the session can, not only in the repos a
# phase declares), and the phase folder's top-level files. Not read: a git-ignored file, a
# project with no git tree (open says so in one line), anything outside those places. A tree
# says what changed in a window, never who changed it, so a file the session itself writes
# while a helper is out is named too.
#
# Exempt: 'progress/' in the project tree, which only this wrapper writes (charter P15); in the
# phase folder, the verifier's own report. The snapshot lives in a 'dispatch' folder of this
# machine's phase folder, which nothing compares (Get-BindFolderFiles reads top-level files
# only) and which is never committed, even in a project that shares its progress. Its existence
# is what "open" means; close deletes it only after any friction entry is written, so a refused
# write leaves the dispatch open to re-run.
#
# Same two guarantees as the binding: these functions never throw, and every failure prints one
# line. Every local and parameter carries a 'Dp' prefix, for the reason the binding gives.

function Get-DispatchDir {
    # Built from $ProjectsHome, never from Get-PhaseDir: in a project that shares its progress
    # that function returns the committed artifacts folder.
    param([string]$DpSlug, [string]$DpPhaseId)
    return (Join-Path (Join-Path (Join-Path (Join-Path $ProjectsHome $DpSlug) 'phases') $DpPhaseId) 'dispatch')
}

function Get-DispatchFile {
    # A readable stem and a hash of the exact name, so two names that clean to one stem still
    # get two files.
    param([string]$DpSlug, [string]$DpPhaseId, [string]$DpName)
    $dpStem = $DpName -replace '[^A-Za-z0-9._-]', '-'
    if ($dpStem.Length -gt 40) { $dpStem = $dpStem.Substring(0, 40) }
    $dpHash = (Get-BindSha -BdBytes ([Text.Encoding]::UTF8.GetBytes($DpName))).Substring(0, 12)
    return (Join-Path (Get-DispatchDir $DpSlug $DpPhaseId) "$dpStem-$dpHash.json")
}

function Get-DispatchTrees {
    # Get-BindTrees reads the repos from the phase it is given, so it is given one that names
    # every registered repo. Properties are enumerated, never read as '.Properties.Name', which
    # throws under strict mode on an object with none.
    param($DpProj, $DpCfg)
    $dpReg = Get-Prop $DpCfg 'repos' $null
    $dpNames = @()
    if ($null -ne $dpReg) { $dpNames = @(@($dpReg.PSObject.Properties) | ForEach-Object { $_.Name }) }
    return @(Get-BindTrees $DpProj $DpCfg ([pscustomobject]@{ repos = $dpNames }))
}

function New-DispatchSnapshot {
    param($DpProj, $DpCfg, $DpPhaseObj, [string]$DpName)
    $dpOut = [pscustomobject]@{ name = $DpName; phase = $DpPhaseObj.id; openedAt = (Now); folder = @{}; trees = @(); error = $null }
    try {
        $dpOut.folder = Get-BindFolderFiles (Get-PhaseDir $DpProj.Slug $DpPhaseObj.id) (Ws-Of-Phase $DpPhaseObj.id)
        $dpStored = @()
        foreach ($dpTr in @(Get-DispatchTrees $DpProj $DpCfg)) {
            $dpHd = Invoke-BindGit $dpTr.dir @('rev-parse', '--verify', '-q', 'HEAD')
            $dpBase = if ($dpHd.Code -eq 0 -and $dpHd.Text.Trim()) { $dpHd.Text.Trim() } else { $BindEmptyTree }
            $dpFiles = Get-BindTreeFiles $dpTr.dir $dpBase (Test-Quarantine $DpCfg) -BdNoRenames
            $dpStored += [pscustomobject]@{
                name   = $dpTr.name
                dir    = $dpTr.dir
                base   = $dpBase
                count  = $dpFiles.Count
                digest = (Get-BindDigest $dpFiles)
                files  = $(if ($dpFiles.Count -le $BindCap) { $dpFiles } else { $null })
            }
        }
        $dpOut.trees = $dpStored
    }
    catch {
        $dpOut.folder = @{}
        $dpOut.trees  = @()
        $dpOut.error  = $_.Exception.Message
    }
    return $dpOut
}

function Test-DispatchFolderExempt {
    param([string]$DpFile)
    return ($DpFile -eq 'verify-report.md' -or $DpFile -match '^verify-report-round\d+\.md$')
}

function Compare-DispatchSnapshot {
    # Each stored tree against its STORED base, so a commit inside the window still shows its
    # files. A path whose entry is the same at open and at close is skipped, so a file already
    # deleted or already new at open and left alone is never named. A reading that failed at
    # open comes back as 'error', never as an empty list.
    param($DpOld, $DpProj, $DpPhaseObj)
    $dpRes = [pscustomobject]@{ moved = @(); error = $null }
    $dpErr = Get-Prop $DpOld 'error' $null
    if ($dpErr) { $dpRes.error = "the reading at open failed ($dpErr)"; return $dpRes }
    try {
        $dpMoved = New-Object System.Collections.Generic.List[object]
        $dpCfg = Read-ProjectConfig $DpProj.ConfigPath
        # An unreadable config masks, as the binding does.
        $dpMask = ($null -eq $dpCfg) -or (Test-Quarantine $dpCfg)

        $dpOldF = Get-BindMap (Get-Prop $DpOld 'folder' $null)
        $dpNowF = Get-BindFolderFiles (Get-PhaseDir $DpProj.Slug $DpPhaseObj.id) (Ws-Of-Phase $DpPhaseObj.id)
        foreach ($dpK in @(@($dpOldF.Keys) + @($dpNowF.Keys) | Sort-Object -Unique)) {
            if (Test-DispatchFolderExempt $dpK) { continue }
            if (-not $dpOldF.ContainsKey($dpK)) { $dpMoved.Add((New-BindMove 'phase folder' $dpK 'new')) }
            elseif (-not $dpNowF.ContainsKey($dpK)) { $dpMoved.Add((New-BindMove 'phase folder' $dpK 'removed')) }
            elseif ($dpNowF[$dpK] -ne $dpOldF[$dpK]) { $dpMoved.Add((New-BindMove 'phase folder' $dpK 'changed')) }
        }

        foreach ($dpTr in @(Get-Prop $DpOld 'trees' @())) {
            $dpTn = [string](Get-Prop $dpTr 'name' '')
            $dpDir = [string](Get-Prop $dpTr 'dir' '')
            $dpBase = [string](Get-Prop $dpTr 'base' '')
            $dpNowT = Get-BindTreeFiles $dpDir $dpBase $dpMask -BdNoRenames
            $dpOldFiles = Get-Prop $dpTr 'files' $null
            if ($null -eq $dpOldFiles) {
                # Over the cap at open: only the digest was stored.
                if ((Get-BindDigest $dpNowT) -ne [string](Get-Prop $dpTr 'digest' '')) {
                    $dpMoved.Add((New-BindMove $dpTn "($(Get-Prop $dpTr 'count' 0) paths read at open, over the $BindCap cap - not itemised)" 'changed'))
                }
                continue
            }
            $dpOldT = Get-BindMap $dpOldFiles
            foreach ($dpK in @(@($dpOldT.Keys) + @($dpNowT.Keys) | Sort-Object -Unique)) {
                if ($dpTn -eq $BindProjectTree -and ($dpK -replace '\\', '/') -like 'progress/*') { continue }
                $dpO = $null; $dpN = $null
                if ($dpOldT.ContainsKey($dpK)) { $dpO = [string]$dpOldT[$dpK] }
                if ($dpNowT.ContainsKey($dpK)) { $dpN = [string]$dpNowT[$dpK] }
                if ($dpO -eq $dpN) { continue }
                # The label says whether the file existed at open and whether it exists now: new
                # (not then, now), removed (then, not now), changed (both). The maps hold only paths
                # that differ from the base, so a path missing from the open map existed then
                # exactly when the base holds it (a clean tracked file), and 'deleted' there means
                # it did not. At close the disk itself answers.
                $dpWasThere = $true
                if ($dpO -eq 'deleted') { $dpWasThere = $false }
                elseif ($null -eq $dpO) {
                    # './': a bare '<rev>:<path>' reads from the top of the work tree even under -C.
                    $dpWasThere = ((Invoke-BindGit $dpDir @('cat-file', '-e', "${dpBase}:./$dpK")).Code -eq 0)
                }
                $dpIsThere = Test-Path -LiteralPath (Join-Path $dpDir $dpK) -PathType Leaf
                $dpHow = 'changed'
                if ($dpIsThere -and -not $dpWasThere) { $dpHow = 'new' }
                elseif ($dpWasThere -and -not $dpIsThere) { $dpHow = 'removed' }
                $dpMoved.Add((New-BindMove $dpTn $dpK $dpHow))
            }
        }
        $dpRes.moved = $dpMoved.ToArray()
    }
    catch { $dpRes.error = $_.Exception.Message }
    return $dpRes
}

function Write-DispatchStatusLines {
    # One line per dispatch opened and never closed, in any phase: a check that never ran must
    # not read like a clean one. Silent otherwise, and wholly inside a try/catch so a defect here
    # cannot cut status short.
    param($DpProj)
    try {
        $dpRoot = Join-Path (Join-Path $ProjectsHome $DpProj.Slug) 'phases'
        if (-not (Test-Path -LiteralPath $dpRoot -PathType Container)) { return }
        foreach ($dpPd in @(Get-ChildItem -LiteralPath $dpRoot -Directory | Sort-Object Name)) {
            $dpDd = Join-Path $dpPd.FullName 'dispatch'
            if (-not (Test-Path -LiteralPath $dpDd -PathType Container)) { continue }
            foreach ($dpF in @(Get-ChildItem -LiteralPath $dpDd -File -Filter '*.json' | Sort-Object Name)) {
                $dpS = $null
                try { $dpS = Read-Json $dpF.FullName } catch { $dpS = $null }
                if ($null -eq $dpS) {
                    Say -Act -Kind dispatch-unreadable "  WARNING: $($dpPd.Name) dispatch record '$($dpF.Name)' could not be read, so a dispatch there may never have been closed."
                    continue
                }
                Say -Act -Kind dispatch-unclosed "  WARNING: $(Get-Prop $dpS 'phase' $dpPd.Name) dispatch '$(Get-Prop $dpS 'name' '?')' opened $(Format-LocalStamp (Get-Prop $dpS 'openedAt' $null)) was never closed: run dispatch-close with that name, or what the helper wrote is never compared."
            }
        }
    }
    catch {
        Say -Act -Kind dispatch-list-failed "  WARNING: open dispatches could not be listed: $($_.Exception.Message)."
    }
}

# ------------------------------------------------------------- dependencies --
# A phase may declare that it needs other phases, or whole workstreams, delivered before it can
# start: 'add-phase -Needs' and 'revise-phase -Needs', in every kind of project. 'status' does not
# name a phase as next while a need is unmet, says what it waits on, and flags needed work that was
# abandoned (the need can never be met) or revised after the need was declared. Keel records a
# need someone declared and never infers one from a scope or an order.
#
# A need is { id, at }: a phase id or a workstream id, and when the need was declared. A phase id
# stands for that phase and each phase its hand-over chain continues into, so it is met when the
# last of them is delivered; a workstream id is met when the workstream is DELIVERED. The needs of
# a finished phase (delivered, abandoned, handed over) hold nothing back, so they form no cycle.

function Get-NeedIndex {
    # Every phase by id, and the phase ids of each workstream, read once per question.
    param($NiState)
    $niOut = @{ Phase = @{}; Ws = @{} }
    foreach ($niP in @(Get-Phases $NiState)) {
        $niOut.Phase[[string]$niP.id] = $niP
        $niW = [string](Get-Prop $niP 'ws' '')
        if (-not $niOut.Ws.ContainsKey($niW)) { $niOut.Ws[$niW] = New-Object System.Collections.Generic.List[string] }
        $niOut.Ws[$niW].Add([string]$niP.id)
    }
    return $niOut
}

function Test-NeedFinished {
    param($TfP)
    return (@('delivered', 'abandoned', 'handed-over') -contains [string](Get-Prop $TfP 'stage' ''))
}

function Get-NeedChain {
    # A phase and each phase its hand-over chain continues into, in order. Missing is the id of a
    # link that names no phase, if one does.
    param($NcIndex, [string]$NcId)
    $ncOut = @{ Phases = (New-Object System.Collections.Generic.List[object]); Missing = $null }
    $ncSeen = @{}
    $ncCur = $NcId
    while ($ncCur -and -not $ncSeen.ContainsKey($ncCur)) {
        $ncSeen[$ncCur] = $true
        if (-not $NcIndex.Phase.ContainsKey($ncCur)) { $ncOut.Missing = $ncCur; break }
        $ncP = $NcIndex.Phase[$ncCur]
        $ncOut.Phases.Add($ncP)
        if ([string](Get-Prop $ncP 'stage' '') -ne 'handed-over') { break }
        $ncCur = [string](Get-Prop $ncP 'handedOverTo' '')
        if (-not $ncCur) { $ncOut.Missing = '?' }
    }
    return $ncOut
}

function Get-NeedTargets {
    # The phase ids one need points at, for the cycle check: a phase id, its hand-over chain; a
    # workstream id, every phase of it, and the phase being added when it belongs to it.
    param($NtIndex, [string]$NtId, [string]$NtNewId, [string]$NtNewWs)
    $ntOut = New-Object System.Collections.Generic.List[string]
    if ($NtId -match '^W\d+$') {
        if ($NtIndex.Ws.ContainsKey($NtId)) { foreach ($ntI in $NtIndex.Ws[$NtId]) { $ntOut.Add($ntI) } }
        if ($NtNewId -and $NtNewWs -eq $NtId -and -not $ntOut.Contains($NtNewId)) { $ntOut.Add($NtNewId) }
    }
    else {
        foreach ($ntP in (Get-NeedChain $NtIndex $NtId).Phases) { $ntOut.Add([string]$ntP.id) }
    }
    return @($ntOut)
}

function Get-NeedIds {
    # The ids a phase needs, in declared order.
    param($NdP)
    return @(@(Get-Prop $NdP 'needs' @()) | ForEach-Object { [string](Get-Prop $_ 'id' '') } | Where-Object { $_ })
}

function Find-NeedPath {
    # A path of needs from one phase back to itself, as 'W5.3 -> W4.1 -> W5.3', or $null. The
    # phase's own needs are the ids given, since they are what is about to be written.
    param($FpIndex, [string]$FpId, [string]$FpWs, [string[]]$FpNeedIds, [bool]$FpIsNew)
    $fpNewId = if ($FpIsNew) { $FpId } else { '' }
    $fpPrev = @{}
    $fpQueue = New-Object System.Collections.Generic.Queue[string]
    $fpQueue.Enqueue($FpId)
    $fpPrev[$FpId] = ''
    while ($fpQueue.Count -gt 0) {
        $fpCur = $fpQueue.Dequeue()
        if ($fpCur -eq $FpId) { $fpIds = @($FpNeedIds) }
        else {
            $fpP = $FpIndex.Phase[$fpCur]
            if ($null -eq $fpP -or (Test-NeedFinished $fpP)) { continue }
            $fpIds = @(Get-NeedIds $fpP)
        }
        foreach ($fpNeed in $fpIds) {
            foreach ($fpT in @(Get-NeedTargets $FpIndex $fpNeed $fpNewId $FpWs)) {
                if ($fpT -eq $FpId) {
                    $fpPath = New-Object System.Collections.Generic.List[string]
                    $fpPath.Add($FpId)
                    $fpBack = $fpCur
                    while ($fpBack -ne $FpId) { $fpPath.Insert(0, $fpBack); $fpBack = $fpPrev[$fpBack] }
                    $fpPath.Insert(0, $FpId)
                    return ($fpPath -join ' -> ')
                }
                if ($fpPrev.ContainsKey($fpT)) { continue }
                $fpPrev[$fpT] = $fpCur
                $fpQueue.Enqueue($fpT)
            }
        }
    }
    return $null
}

function Read-NeedsParam {
    # -Needs as the list to store, or a refusal before anything is written. 'none' is no needs.
    param($RnState, [string]$RnPhaseId, [string]$RnWsId, [string]$RnRaw, [bool]$RnIsNew, [string]$RnSlug)
    if ($RnRaw.Trim() -eq 'none') { return @() }
    $rnIds = New-Object System.Collections.Generic.List[string]
    foreach ($rnI in @(Split-Csv $RnRaw)) { if (-not $rnIds.Contains($rnI)) { $rnIds.Add($rnI) } }
    if ($rnIds.Count -eq 0) { Fail 90 "-Needs names no id. Give phase or workstream ids, comma-separated, or none for no needs. Nothing was written." }
    $rnPull = if (Test-SharedProgress $RnSlug) { ' If someone else added it, pull first.' } else { '' }
    $rnIndex = Get-NeedIndex $RnState
    foreach ($rnI in $rnIds) {
        if ($rnI -cnotmatch '^W\d+$' -and $rnI -cnotmatch '^W\d+\.\d+[a-z]?$') {
            Fail 90 "-Needs '$rnI' is not a phase or workstream id. Expected W<n>.<p> for a phase (e.g. W4.2 or W4.5b) or W<n> for a whole workstream (e.g. W4). Nothing was written."
        }
        if ($rnI -ceq $RnPhaseId) { Fail 90 "Phase '$RnPhaseId' cannot need itself. Nothing was written." }
        if ($rnI -ceq $RnWsId) { Fail 90 "Phase '$RnPhaseId' cannot need its own workstream $RnWsId`: it is part of it, so the need could never be met. Order the phases of one workstream by run order. Nothing was written." }
        if ($rnI -match '^W\d+$') {
            $rnNode = Find-Node $RnState $rnI
            if ($null -eq $rnNode -or [string](Get-Prop $rnNode 'role' '') -ne 'workstream') { Fail 94 "-Needs '$rnI' names no workstream on this copy.$rnPull Nothing was written." }
        }
        elseif (-not $rnIndex.Phase.ContainsKey($rnI)) { Fail 94 "-Needs '$rnI' names no phase on this copy.$rnPull Nothing was written." }
    }
    $rnPath = Find-NeedPath $rnIndex $RnPhaseId $RnWsId @($rnIds) $RnIsNew
    if ($rnPath) { Fail 90 "-Needs would close a cycle of needs: $rnPath. No phase in it could ever be named as next. Nothing was written." }
    # Only once a workstream carries needs can a cycle run through one, so a project with none asks
    # nothing more than it did.
    if (Test-AnyWsNeeds $RnState) {
        $rnNewPhase = if ($RnIsNew) { $RnPhaseId } else { '' }
        $rnWsPath = Find-WsNeedPath $RnState @("P:$RnPhaseId") @{ "P:$RnPhaseId" = $rnIds.ToArray() } $rnNewPhase $RnWsId
        if ($rnWsPath) { Fail 90 "-Needs would close a cycle of needs: $rnWsPath. No phase in it could ever be named as next. Nothing was written." }
    }
    $rnAt = Now
    return @($rnIds | ForEach-Object { [pscustomobject]@{ id = $_; at = $rnAt } })
}

function Get-NeedState {
    # Where one need stands: met, never (the needed work was abandoned), missing (an id naming
    # nothing on this copy) or waiting, with the text 'status' prints, and whether the needed work
    # was revised after the need was declared, which only a waiting need reports.
    param($NsIndex, $NsState, [string]$NsSlug, $NsNeed)
    $nsId = [string](Get-Prop $NsNeed 'id' '')
    $nsAt = Get-SpTicks (Get-Prop $NsNeed 'at' $null)
    $nsShared = $NsSlug -and (Test-SharedProgress $NsSlug)
    $nsOut = [pscustomobject]@{ Kind = 'waiting'; Text = $nsId; Revised = $false }
    if ($nsId -match '^W\d+$') {
        $nsNode = Find-Node $NsState $nsId
        if ($null -eq $nsNode) { $nsOut.Kind = 'missing'; return $nsOut }
        $nsSt = [string](Get-Prop $nsNode 'status' '')
        if ($nsSt -eq 'DELIVERED') { $nsOut.Kind = 'met'; return $nsOut }
        if ($nsSt -eq 'ABANDONED') { $nsOut.Kind = 'never'; $nsOut.Text = "workstream $nsId"; return $nsOut }
        $nsOpen = New-Object System.Collections.Generic.List[string]
        $nsWsPhases = @()
        if ($NsIndex.Ws.ContainsKey($nsId)) { $nsWsPhases = @($NsIndex.Ws[$nsId] | ForEach-Object { $NsIndex.Phase[$_] }) }
        # THE PLANNING WINDOW. A workstream needed before it is planned gets its phases from its
        # planning phase - kind plan, <ws>.0 or a hand-over successor of it - which registers them at
        # its enact: they are the plan the need waited for, not a revision of it. The window opens at
        # the earliest planning phase's creation and closes at the record gate of the one delivered,
        # or stays open while one is unfinished. A planning phase delivered with no record gate
        # (set-stage) closes it with no time, so nothing after its opening falls inside.
        $nsPlanRe = '^' + [regex]::Escape($nsId) + '\.0[a-z]?$'
        $nsPlanIds = @{}
        $nsWinFrom = [long]0
        $nsWinTo = [long]0
        $nsWinOpen = $false
        foreach ($nsPl in @($nsWsPhases | Where-Object { (Get-PhaseKind $_) -eq 'plan' -and [string]$_.id -cmatch $nsPlanRe })) {
            $nsPlanIds[[string]$nsPl.id] = $true
            $nsPlC = Get-SpTicks (Get-Prop $nsPl 'created' $null)
            if ($nsPlC -gt 0 -and ($nsWinFrom -eq 0 -or $nsPlC -lt $nsWinFrom)) { $nsWinFrom = $nsPlC }
            if (-not (Test-NeedFinished $nsPl)) { $nsWinOpen = $true }
            elseif ([string](Get-Prop $nsPl 'stage' '') -eq 'delivered') {
                $nsPlR = Get-SpTicks (Get-Prop (Get-Prop (Get-Prop $nsPl 'gates' $null) 'record' $null) 'at' $null)
                if ($nsPlR -gt $nsWinTo) { $nsWinTo = $nsPlR }
            }
        }
        foreach ($nsP in @($nsWsPhases | Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)) {
            # A phase added since the need counts as a revision, with two exceptions: a hand-over's
            # successor, since it continues work the workstream already had, and a planning phase or
            # a phase created inside its window (above). A phase created after the need and before
            # any planning phase existed, or after the planning phase was delivered, still counts.
            $nsCr = Get-SpTicks (Get-Prop $nsP 'created' $null)
            $nsInPlan = $nsPlanIds.ContainsKey([string]$nsP.id) -or ($nsWinFrom -gt 0 -and $nsCr -ge $nsWinFrom -and ($nsWinOpen -or ($nsWinTo -gt 0 -and $nsCr -le $nsWinTo)))
            if ($nsAt -gt 0 -and -not (Get-Prop $nsP 'continues' $null) -and -not $nsInPlan -and $nsCr -gt $nsAt) { $nsOut.Revised = $true }
            if (Test-NeedFinished $nsP) { continue }
            $nsOwn = ''
            if ($nsShared -and (Get-Prop $nsP 'owner' '')) { $nsOwn = ", owned by $(Get-SpPersonText $NsSlug ([string]$nsP.owner))" }
            $nsOpen.Add("$($nsP.id) $(Get-Prop $nsP 'stage' '?')$nsOwn")
        }
        if ($nsAt -gt 0 -and (Get-SpTicks (Get-Prop $nsNode 'revisedAt' $null)) -gt $nsAt) { $nsOut.Revised = $true }
        $nsList = if ($nsOpen.Count -gt 0) { "open: $($nsOpen -join '; ')" } else { 'no open phases; met once the workstream is closed' }
        $nsOut.Text = "$nsId (workstream $nsSt; $nsList)"
        return $nsOut
    }
    $nsChain = Get-NeedChain $NsIndex $nsId
    # ToArray, not @(): Windows PowerShell 5.1 throws 'Argument types do not match' wrapping this list.
    $nsLinks = $nsChain.Phases.ToArray()
    if ($nsChain.Missing -or $nsLinks.Count -eq 0) {
        $nsOut.Kind = 'missing'
        if ($nsLinks.Count -gt 0) { $nsOut.Text = "$nsId, handed over to $($nsChain.Missing)" }
        return $nsOut
    }
    $nsText = (@($nsLinks | ForEach-Object { [string]$_.id })) -join ', handed over to '
    $nsLast = $nsLinks[$nsLinks.Count - 1]
    $nsLastSt = [string](Get-Prop $nsLast 'stage' '')
    if ($nsLastSt -eq 'delivered') { $nsOut.Kind = 'met'; return $nsOut }
    if ($nsLastSt -eq 'abandoned') { $nsOut.Kind = 'never'; $nsOut.Text = $nsText; return $nsOut }
    foreach ($nsP in $nsLinks) {
        if ($nsAt -gt 0 -and (Get-SpTicks (Get-Prop $nsP 'revisedAt' $null)) -gt $nsAt) { $nsOut.Revised = $true }
    }
    $nsOwn = ''
    if ($nsShared -and (Get-Prop $nsLast 'owner' '')) { $nsOwn = ", owned by $(Get-SpPersonText $NsSlug ([string]$nsLast.owner))" }
    $nsOut.Text = "$nsText ($nsLastSt$nsOwn)"
    return $nsOut
}

function Get-HeldPhases {
    # Each phase given that has a need not met, by id: the list of { Need; State }. A phase in it is
    # never named as next.
    param($HpState, [string]$HpSlug, $HpPhases)
    $hpOut = @{}
    $hpIndex = $null
    foreach ($hpP in @($HpPhases)) {
        $hpNeeds = @(Get-Prop $hpP 'needs' @())
        if ($hpNeeds.Count -eq 0) { continue }
        if ($null -eq $hpIndex) { $hpIndex = Get-NeedIndex $HpState }
        $hpList = New-Object System.Collections.Generic.List[object]
        foreach ($hpN in $hpNeeds) {
            $hpSt = Get-NeedState $hpIndex $HpState $HpSlug $hpN
            if ($hpSt.Kind -ne 'met') { $hpList.Add([pscustomobject]@{ Need = $hpN; State = $hpSt }) }
        }
        if ($hpList.Count -gt 0) { $hpOut[[string]$hpP.id] = $hpList }
    }
    return $hpOut
}

function Get-NeedHeldIds {
    # Each unfinished phase held by a need not met, by id: its own or its workstream's, as status
    # combines the two when it chooses next. Read before and after a delivery to see what it freed.
    param($NhState, [string]$NhSlug)
    $nhOut = @{}
    $nhOpen = @(@(Get-Phases $NhState) | Where-Object { -not (Test-NeedFinished $_) })
    $nhOwn = Get-HeldPhases $NhState $NhSlug $nhOpen
    foreach ($nhK in @($nhOwn.Keys)) { $nhOut[[string]$nhK] = $true }
    $nhWs = Get-WsNeedHeld $NhState $NhSlug
    foreach ($nhP in $nhOpen) { if ($nhWs.ContainsKey([string](Get-Prop $nhP 'ws' ''))) { $nhOut[[string]$nhP.id] = $true } }
    return $nhOut
}

function Get-FreedPromptLines {
    # The lines record-verdict -Gate record and close print for each phase the delivery freed: held
    # by a need before it and by none after, unfinished, with no prompt, and not a planning phase
    # (kind plan), whose brief is its workstream's handoff or the planning procedure by design. A
    # phase planned to wait on other work has its prompt written once that work delivers, by the
    # session that delivered it; the wrapper writes no prose, so it names the phase and the command,
    # and keel-run-phase gate 8 and keel-close-workstream Step 1 say who writes the prompt.
    param($FqBefore, $FqState, [string]$FqSlug)
    $fqAfter = Get-NeedHeldIds $FqState $FqSlug
    $fqOut = New-Object System.Collections.Generic.List[string]
    foreach ($fqP in @(@(Get-Phases $FqState) | Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)) {
        $fqId = [string]$fqP.id
        if (-not $FqBefore.ContainsKey($fqId) -or $fqAfter.ContainsKey($fqId)) { continue }
        if ((Test-NeedFinished $fqP) -or (Get-Prop $fqP 'promptPath' '') -or (Get-PhaseKind $fqP) -eq 'plan') { continue }
        $fqOut.Add("$($fqId)'s needs are met by this delivery, and it has no prompt. Write one from the phase prompt template, against what the delivered work produced, and register it: revise-phase -Phase $fqId -PromptPath plan/prompts/$($fqId)-prompt.md")
    }
    return @($fqOut)
}

function Get-NeedCycles {
    # The groups of unfinished phases whose needs form a cycle, each { Ids } sorted (an object, so a
    # single group cannot unroll into its ids on the way out). Only a
    # merge makes one: a single writer is refused at 90.
    param($NyState)
    $nyIndex = Get-NeedIndex $NyState
    $nyStarts = @(@(Get-Phases $NyState) | Where-Object { @(Get-NeedIds $_).Count -gt 0 -and -not (Test-NeedFinished $_) })
    if ($nyStarts.Count -eq 0) { return @() }
    $nyReach = @{}
    foreach ($nyS in $nyStarts) {
        $nySeen = @{}
        $nyQueue = New-Object System.Collections.Generic.Queue[string]
        $nyQueue.Enqueue([string]$nyS.id)
        while ($nyQueue.Count -gt 0) {
            $nyP = $nyIndex.Phase[$nyQueue.Dequeue()]
            if ($null -eq $nyP -or (Test-NeedFinished $nyP)) { continue }
            foreach ($nyNeed in @(Get-NeedIds $nyP)) {
                foreach ($nyT in @(Get-NeedTargets $nyIndex $nyNeed '' '')) {
                    if ($nySeen.ContainsKey($nyT)) { continue }
                    $nySeen[$nyT] = $true
                    $nyQueue.Enqueue($nyT)
                }
            }
        }
        $nyReach[[string]$nyS.id] = $nySeen
    }
    $nyGroups = [ordered]@{}
    foreach ($nyA in @($nyReach.Keys | Sort-Object)) {
        if (-not $nyReach[$nyA].ContainsKey($nyA)) { continue }
        $nyMembers = @(@($nyReach.Keys) | Where-Object { $nyReach[$nyA].ContainsKey($_) -and $nyReach[$_].ContainsKey($nyA) } | Sort-Object)
        $nyGroups[$nyMembers -join '|'] = [pscustomobject]@{ Ids = $nyMembers }
    }
    return @($nyGroups.Values)
}

function Get-RevisionSig {
    # What a revise must change for the phase or workstream to count as revised, for the warning a
    # phase needing it gets: never a prompt path, and never a need re-declared unchanged.
    param($RsObj, [string]$RsKind)
    if ($RsKind -eq 'node') {
        $rsNode = "$(Get-Prop $RsObj 'title' '')`n$((@(Get-Prop $RsObj 'goals' @())) -join ',')"
        # A workstream's needs count too, but only when it has the key, so one with none signs as
        # it always did.
        if ($null -ne $RsObj.PSObject.Properties['needs']) { $rsNode += "`n" + ((@(Get-NeedIds $RsObj)) -join ',') }
        # A kind counts only when stored, for the same reason.
        if ([string](Get-Prop $RsObj 'kind' '')) { $rsNode += "`nkind:$(Get-Prop $RsObj 'kind' '')" }
        return $rsNode
    }
    $rsParts = @(
        [string](Get-Prop $RsObj 'scope' ''), [string](Get-Prop $RsObj 'actor' ''),
        ((@(Get-Prop $RsObj 'repos' @())) -join ','), [string](Get-Prop $RsObj 'due' ''),
        [string](Get-Prop $RsObj 'runOrder' -1), [string](Get-Prop $RsObj 'owner' ''),
        ((@(Get-NeedIds $RsObj)) -join ',')
    )
    if ([string](Get-Prop $RsObj 'kind' '')) { $rsParts += "kind:$(Get-Prop $RsObj 'kind' '')" }
    return ($rsParts -join "`n")
}

# -------------------------------------------------------------------- order --
# THE ORDER between workstreams. A workstream node may carry 'order', and so may a phase, which is
# then a placed phase, walked at its own position instead of inside its workstream. The project's
# sequence is its unfinished workstreams and unfinished placed phases that carry one, by order; an
# item's position is its rank in that sequence, and positions are what every line prints. Neither
# key exists until 'order' or 'add-workstream' in an ordered project writes it, so a project that
# places nothing stores and prints what it always did. Orders are [decimal]: a decimal is written to
# JSON in full and read back equal, where a double is not, so a number between two neighbours is
# always one more decimal, and placing one item never rewrites another. No input names a number,
# so one writer cannot make two unfinished items share one; only a merge can, and the read-time
# check names it. Order is preference and needs are dependency: a workstream may also carry needs,
# the list a phase carries, and is held while one is not met, in any project.

function Get-OrderValue {
    # An item's order as a [decimal], or $null when it has none.
    param($OvObj)
    if ($null -eq $OvObj) { return $null }
    $ovP = $OvObj.PSObject.Properties['order']
    if ($null -eq $ovP -or $null -eq $ovP.Value -or [string]$ovP.Value -eq '') { return $null }
    return [decimal]$ovP.Value
}

function Format-Order {
    # A stored order as text, trailing zeros dropped, the same on every machine.
    param($FoVal)
    return ([decimal]$FoVal).ToString('0.############################', [Globalization.CultureInfo]::InvariantCulture)
}

function Test-WsFinished {
    param($TwNode)
    return ($SpClosedStatuses -contains [string](Get-Prop $TwNode 'status' ''))
}

function Get-PhaseKind {
    # A phase's kind: 'plan' or 'replan' when stored, else 'deliver', the default, stored only where a
    # stored kind was set back to it (revise-phase).
    param($PkObj)
    $pkV = [string](Get-Prop $PkObj 'kind' '')
    if ($pkV -eq 'plan' -or $pkV -eq 'replan') { return $pkV }
    return 'deliver'
}

function Get-WsKind {
    # A workstream's kind: 'planning' when stored, else 'delivery', the default, stored only where a
    # stored kind was set back to it (revise-workstream).
    param($GwObj)
    if ([string](Get-Prop $GwObj 'kind' '') -eq 'planning') { return 'planning' }
    return 'delivery'
}

function Get-OpenReplans {
    # The open re-plans of each workstream, by workstream id, earliest first (by created, then id).
    param($OrState)
    $orOut = @{}
    foreach ($orP in @(Get-Phases $OrState)) {
        if ((Test-NeedFinished $orP) -or (Get-PhaseKind $orP) -ne 'replan') { continue }
        $orWs = [string](Get-Prop $orP 'ws' '')
        if (-not $orOut.ContainsKey($orWs)) { $orOut[$orWs] = New-Object System.Collections.Generic.List[object] }
        $orOut[$orWs].Add($orP)
    }
    foreach ($orWs in @($orOut.Keys)) {
        $orOut[$orWs] = @($orOut[$orWs] | Sort-Object -Property @{ Expression = { Get-SpTicks (Get-Prop $_ 'created' $null) } }, id)
    }
    return $orOut
}

function Get-ReplanHolds {
    # THE HOLD: while a workstream has an open re-plan, every other unfinished phase of it is held
    # where it is, by id the re-plan holding it. Nothing is written to a held phase: it keeps its
    # gates, iterations and verify binding, and is simply not named until the re-plan is delivered.
    # In any project, ordered or not, because registering a re-plan is a step the project took.
    # Where a merge left two open in one workstream, the earliest holds and the later is never named
    # (Get-ReplanLater).
    param($RhState)
    $rhOut = @{}
    $rhOpen = Get-OpenReplans $RhState
    if ($rhOpen.Count -eq 0) { return $rhOut }
    foreach ($rhP in @(Get-Phases $RhState)) {
        $rhWs = [string](Get-Prop $rhP 'ws' '')
        if (-not $rhOpen.ContainsKey($rhWs) -or (Test-NeedFinished $rhP) -or (Get-PhaseKind $rhP) -eq 'replan') { continue }
        $rhOut[[string]$rhP.id] = [string](@($rhOpen[$rhWs])[0].id)
    }
    return $rhOut
}

function Get-ReplanLater {
    # Each open re-plan that is not the earliest in its workstream, by id the earliest. Only a merge
    # makes one: add-phase refuses a second open re-plan.
    param($RlState)
    $rlOut = @{}
    $rlOpen = Get-OpenReplans $RlState
    foreach ($rlWs in @($rlOpen.Keys)) {
        $rlList = @($rlOpen[$rlWs])
        for ($rlI = 1; $rlI -lt $rlList.Count; $rlI++) { $rlOut[[string]$rlList[$rlI].id] = [string]$rlList[0].id }
    }
    return $rlOut
}

function Get-KindTag {
    # What 'next:' adds after a planning phase's id.
    param($KtObj)
    switch (Get-PhaseKind $KtObj) {
        'plan'   { return '  [plan]' }
        'replan' { return '  [re-plan]' }
        default  { return '' }
    }
}

function Assert-PhaseKindFits {
    # The rules a phase's kind obeys, for add-phase and revise-phase: a planning workstream holds only
    # planning phases; kind plan in a delivery workstream is the phase that plans it, W<n>.0; a
    # re-plan is never W<n>.0, and a workstream has one open re-plan at a time.
    param($AkState, $AkWsNode, [string]$AkPhase, [string]$AkKind)
    $akWsId = [string]$AkWsNode.id
    $akPlanning = (Get-WsKind $AkWsNode) -eq 'planning'
    # W<n>.0, or a successor of it after a hand-over (W<n>.0b).
    $akIsZero = $AkPhase -cmatch ('^' + [regex]::Escape($akWsId) + '\.0[a-z]?$')
    if ($akPlanning -and $AkKind -eq 'deliver') {
        Fail 93 "$akWsId is a planning workstream, which holds only planning phases (charter P17). Give $AkPhase -Kind plan or -Kind replan. Nothing was written."
    }
    if ($AkKind -eq 'plan' -and -not $akPlanning -and -not $akIsZero) {
        Fail 90 "The planning phase of a delivery workstream is $akWsId.0, the phase that plans it, and $AkPhase is not it. Use -Phase $akWsId.0, or leave -Kind out. Nothing was written."
    }
    if ($AkKind -eq 'replan') {
        if ($akIsZero) { Fail 90 "$akWsId.0 is the phase that plans $akWsId, so it cannot be a re-plan. Give the re-plan the next free number in $akWsId. Nothing was written." }
        $akOpen = @(Get-Phases $AkState | Where-Object { [string](Get-Prop $_ 'ws' '') -eq $akWsId -and [string]$_.id -cne $AkPhase -and (Get-PhaseKind $_) -eq 'replan' -and -not (Test-NeedFinished $_) })
        if ($akOpen.Count -gt 0) {
            Fail 90 "$akWsId already has an open re-plan, $($akOpen[0].id). Deliver or abandon it first: two open re-plans of one workstream would each hold the other. Nothing was written."
        }
    }
}

function Test-ProjectOrdered {
    # Ordered once any workstream or phase carries an order, finished or not, so a project stays
    # adopted after its first ordered workstream closes.
    param($ToState)
    foreach ($toN in @(Get-Nodes $ToState)) {
        if ([string](Get-Prop $toN 'role' '') -eq 'workstream' -and $null -ne (Get-OrderValue $toN)) { return $true }
    }
    foreach ($toP in @(Get-Phases $ToState)) { if ($null -ne (Get-OrderValue $toP)) { return $true } }
    return $false
}

function Test-AnyWsNeeds {
    param($TnState)
    foreach ($tnN in @(Get-Nodes $TnState)) {
        if ([string](Get-Prop $tnN 'role' '') -eq 'workstream' -and @(Get-NeedIds $tnN).Count -gt 0) { return $true }
    }
    return $false
}

function Get-OrderSequence {
    # The sequence, each item { Kind (ws|phase); Id; Obj; Order; Pos }, by order then id, and the
    # unfinished workstreams that carry no order, in state order. A hashtable, so neither list
    # unrolls on the way out.
    param($OsState)
    $osItems = New-Object System.Collections.Generic.List[object]
    $osUnplaced = New-Object System.Collections.Generic.List[string]
    foreach ($osN in @(Get-Nodes $OsState)) {
        if ([string](Get-Prop $osN 'role' '') -ne 'workstream' -or (Test-WsFinished $osN)) { continue }
        $osO = Get-OrderValue $osN
        if ($null -eq $osO) { $osUnplaced.Add([string]$osN.id); continue }
        $osItems.Add([pscustomobject]@{ Kind = 'ws'; Id = [string]$osN.id; Obj = $osN; Order = $osO; Pos = 0 })
    }
    foreach ($osP in @(Get-Phases $OsState)) {
        if (Test-NeedFinished $osP) { continue }
        $osO = Get-OrderValue $osP
        if ($null -eq $osO) { continue }
        $osItems.Add([pscustomobject]@{ Kind = 'phase'; Id = [string]$osP.id; Obj = $osP; Order = $osO; Pos = 0 })
    }
    $osSorted = @($osItems | Sort-Object -Property Order, Id)
    $osPos = @{}
    for ($osI = 0; $osI -lt $osSorted.Count; $osI++) { $osSorted[$osI].Pos = $osI + 1; $osPos[$osSorted[$osI].Id] = $osI + 1 }
    return @{ Items = $osSorted; Unplaced = $osUnplaced.ToArray(); Pos = $osPos }
}

function Get-WsDescendants {
    # The unfinished workstreams under an epic, nested epics included.
    param($WdState, [string]$WdEpic)
    $wdOut = New-Object System.Collections.Generic.List[object]
    $wdQueue = New-Object System.Collections.Generic.Queue[string]
    $wdQueue.Enqueue($WdEpic)
    $wdSeen = @{}
    while ($wdQueue.Count -gt 0) {
        $wdCur = $wdQueue.Dequeue()
        if ($wdSeen.ContainsKey($wdCur)) { continue }
        $wdSeen[$wdCur] = $true
        foreach ($wdN in @(Get-Nodes $WdState | Where-Object { [string](Get-Prop $_ 'parent' '') -eq $wdCur })) {
            $wdRole = [string](Get-Prop $wdN 'role' '')
            if ($wdRole -eq 'epic') { $wdQueue.Enqueue([string]$wdN.id) }
            elseif ($wdRole -eq 'workstream' -and -not (Test-WsFinished $wdN)) { $wdOut.Add($wdN) }
        }
    }
    return $wdOut.ToArray()
}

function Get-OrderBetween {
    # Count numbers strictly between two distinct neighbouring orders, evenly spaced; $null for a
    # side means the end of the sequence. With neither side, 1 to Count.
    param($ObLo, $ObHi, [int]$ObCount)
    $obOut = New-Object System.Collections.Generic.List[decimal]
    if ($null -eq $ObLo -and $null -eq $ObHi) {
        for ($obI = 1; $obI -le $ObCount; $obI++) { $obOut.Add([decimal]$obI) }
        return $obOut.ToArray()
    }
    if ($null -eq $ObLo) { $ObLo = [decimal]$ObHi - [decimal]($ObCount + 1) }
    elseif ($null -eq $ObHi) { $ObHi = [decimal]$ObLo + [decimal]($ObCount + 1) }
    $obLoD = [decimal]$ObLo
    $obHiD = [decimal]$ObHi
    $obPrev = $obLoD
    for ($obI = 1; $obI -le $ObCount; $obI++) {
        $obV = $obLoD + (($obHiD - $obLoD) * [decimal]$obI) / [decimal]($ObCount + 1)
        if ($obV -le $obPrev -or $obV -ge $obHiD) {
            Fail 90 "There is no number left between these two places in the order: they have been split too many times. Number the whole order again with: order -Set <ids in order>. Nothing was written."
        }
        $obOut.Add($obV)
        $obPrev = $obV
    }
    return $obOut.ToArray()
}

function Get-WsNeedHeld {
    # Each unfinished workstream with a need not met, by id: the list of { Need; State }.
    param($WhState, [string]$WhSlug)
    $whOut = @{}
    $whIndex = $null
    foreach ($whN in @(Get-Nodes $WhState)) {
        if ([string](Get-Prop $whN 'role' '') -ne 'workstream' -or (Test-WsFinished $whN)) { continue }
        $whNeeds = @(Get-Prop $whN 'needs' @())
        if ($whNeeds.Count -eq 0) { continue }
        if ($null -eq $whIndex) { $whIndex = Get-NeedIndex $WhState }
        $whList = New-Object System.Collections.Generic.List[object]
        foreach ($whNd in $whNeeds) {
            $whSt = Get-NeedState $whIndex $WhState $WhSlug $whNd
            if ($whSt.Kind -ne 'met') { $whList.Add([pscustomobject]@{ Need = $whNd; State = $whSt }) }
        }
        if ($whList.Count -gt 0) { $whOut[[string]$whN.id] = $whList }
    }
    return $whOut
}

function Get-WnEdges {
    # What one vertex of the needs graph waits on. A vertex is 'P:<phase id>' or 'W:<workstream id>'.
    # A phase waits on its needs and on its workstream's needs; a workstream on its unfinished phases
    # (it closes after them) and on its needs. A finished item waits on nothing. -WeOverride maps a
    # vertex to the needs about to be written for it; -WeNewPhase is a phase being added to -WeNewWs.
    param($WeIndex, $WeState, [string]$WeV, [hashtable]$WeOverride, [string]$WeNewPhase, [string]$WeNewWs)
    $weOut = New-Object System.Collections.Generic.List[string]
    $weKind = $WeV.Substring(0, 1)
    $weId = $WeV.Substring(2)
    $weIds = New-Object System.Collections.Generic.List[string]
    if ($weKind -eq 'P') {
        $weP = $null
        if ($WeIndex.Phase.ContainsKey($weId)) { $weP = $WeIndex.Phase[$weId] }
        if ($null -ne $weP -and (Test-NeedFinished $weP)) { return @() }
        $weWsId = ''
        if ($null -ne $weP) { $weWsId = [string](Get-Prop $weP 'ws' '') } elseif ($weId -eq $WeNewPhase) { $weWsId = $WeNewWs }
        if ($WeOverride.ContainsKey($WeV)) { foreach ($weX in @($WeOverride[$WeV])) { $weIds.Add([string]$weX) } }
        elseif ($null -ne $weP) { foreach ($weX in @(Get-NeedIds $weP)) { $weIds.Add($weX) } }
        if ($weWsId) {
            if ($WeOverride.ContainsKey("W:$weWsId")) { foreach ($weX in @($WeOverride["W:$weWsId"])) { $weIds.Add([string]$weX) } }
            else {
                $weWsN = Find-Node $WeState $weWsId
                if ($null -ne $weWsN -and -not (Test-WsFinished $weWsN)) { foreach ($weX in @(Get-NeedIds $weWsN)) { $weIds.Add($weX) } }
            }
        }
    }
    else {
        $weN = Find-Node $WeState $weId
        if ($null -ne $weN -and (Test-WsFinished $weN)) { return @() }
        if ($WeIndex.Ws.ContainsKey($weId)) {
            foreach ($wePid in $WeIndex.Ws[$weId]) { if (-not (Test-NeedFinished $WeIndex.Phase[$wePid])) { $weOut.Add("P:$wePid") } }
        }
        if ($WeNewPhase -and $WeNewWs -eq $weId) { $weOut.Add("P:$WeNewPhase") }
        if ($WeOverride.ContainsKey($WeV)) { foreach ($weX in @($WeOverride[$WeV])) { $weIds.Add([string]$weX) } }
        elseif ($null -ne $weN) { foreach ($weX in @(Get-NeedIds $weN)) { $weIds.Add($weX) } }
    }
    foreach ($weNd in $weIds) {
        if ($weNd -match '^W\d+$') { $weOut.Add("W:$weNd") }
        else { foreach ($weCp in (Get-NeedChain $WeIndex $weNd).Phases) { $weOut.Add("P:$([string]$weCp.id)") } }
    }
    return $weOut.ToArray()
}

function Find-WsNeedPath {
    # A path of needs from one of the given vertices back to itself, as 'W3 -> W2 -> W2.1 -> W3', or
    # $null, in the graph Get-WnEdges describes. The starts are the vertices whose edges the write
    # changes: a workstream and its unfinished phases, or one phase.
    param($FwState, [string[]]$FwStarts, [hashtable]$FwOverride, [string]$FwNewPhase = '', [string]$FwNewWs = '')
    $fwIndex = Get-NeedIndex $FwState
    foreach ($fwStart in @($FwStarts)) {
        $fwPrev = @{}
        $fwQueue = New-Object System.Collections.Generic.Queue[string]
        $fwQueue.Enqueue($fwStart)
        $fwPrev[$fwStart] = ''
        while ($fwQueue.Count -gt 0) {
            $fwCur = $fwQueue.Dequeue()
            foreach ($fwT in @(Get-WnEdges $fwIndex $FwState $fwCur $FwOverride $FwNewPhase $FwNewWs)) {
                if ($fwT -eq $fwStart) {
                    $fwPath = New-Object System.Collections.Generic.List[string]
                    $fwPath.Add($fwStart.Substring(2))
                    $fwBack = $fwCur
                    while ($fwBack -ne $fwStart) { $fwPath.Insert(0, $fwBack.Substring(2)); $fwBack = $fwPrev[$fwBack] }
                    $fwPath.Insert(0, $fwStart.Substring(2))
                    return ($fwPath -join ' -> ')
                }
                if ($fwPrev.ContainsKey($fwT)) { continue }
                $fwPrev[$fwT] = $fwCur
                $fwQueue.Enqueue($fwT)
            }
        }
    }
    return $null
}

function Get-WsNeedCycles {
    # The groups of unfinished items whose needs form a cycle through the graph Get-WnEdges
    # describes, each { Ids } in vertex order (workstreams and phases). Only a merge makes one.
    param($WcState)
    $wcIndex = Get-NeedIndex $WcState
    $wcVerts = New-Object System.Collections.Generic.List[string]
    foreach ($wcN in @(Get-Nodes $WcState)) {
        if ([string](Get-Prop $wcN 'role' '') -eq 'workstream' -and -not (Test-WsFinished $wcN)) { $wcVerts.Add("W:$([string]$wcN.id)") }
    }
    foreach ($wcP in @(Get-Phases $WcState)) { if (-not (Test-NeedFinished $wcP)) { $wcVerts.Add("P:$([string]$wcP.id)") } }
    $wcReach = @{}
    foreach ($wcV in $wcVerts) {
        $wcSeen = @{}
        $wcQueue = New-Object System.Collections.Generic.Queue[string]
        $wcQueue.Enqueue($wcV)
        while ($wcQueue.Count -gt 0) {
            foreach ($wcT in @(Get-WnEdges $wcIndex $WcState $wcQueue.Dequeue() @{} '' '')) {
                if ($wcSeen.ContainsKey($wcT)) { continue }
                $wcSeen[$wcT] = $true
                $wcQueue.Enqueue($wcT)
            }
        }
        $wcReach[$wcV] = $wcSeen
    }
    $wcGroups = [ordered]@{}
    foreach ($wcA in $wcVerts) {
        if (-not $wcReach[$wcA].ContainsKey($wcA)) { continue }
        $wcMembers = @($wcVerts | Where-Object { $wcReach[$wcA].ContainsKey($_) -and $wcReach.ContainsKey($_) -and $wcReach[$_].ContainsKey($wcA) })
        $wcGroups[$wcMembers -join '|'] = [pscustomobject]@{ Ids = $wcMembers }
    }
    return @($wcGroups.Values)
}

function Read-WsNeedsParam {
    # A workstream's -Needs as the list to store, or a refusal before anything is written. 'none' is
    # an empty list.
    param($RwState, [string]$RwWsId, [string]$RwRaw, [string]$RwSlug)
    if ($RwRaw.Trim() -eq 'none') { return @() }
    $rwIds = New-Object System.Collections.Generic.List[string]
    foreach ($rwI in @(Split-Csv $RwRaw)) { if (-not $rwIds.Contains($rwI)) { $rwIds.Add($rwI) } }
    if ($rwIds.Count -eq 0) { Fail 90 "-Needs names no id. Give phase or workstream ids, comma-separated, or none for no needs. Nothing was written." }
    $rwPull = if (Test-SharedProgress $RwSlug) { ' If someone else added it, pull first.' } else { '' }
    $rwIndex = Get-NeedIndex $RwState
    foreach ($rwI in $rwIds) {
        if ($rwI -cnotmatch '^W\d+$' -and $rwI -cnotmatch '^W\d+\.\d+[a-z]?$') {
            Fail 90 "-Needs '$rwI' is not a phase or workstream id. Expected W<n>.<p> for a phase (e.g. W4.2 or W4.5b) or W<n> for a whole workstream (e.g. W4). Nothing was written."
        }
        if ($rwI -ceq $RwWsId) { Fail 90 "Workstream '$RwWsId' cannot need itself. Nothing was written." }
        if ($rwI -match '^W\d+\.' -and (Ws-Of-Phase $rwI) -ceq $RwWsId) {
            Fail 90 "Workstream '$RwWsId' cannot need its own phase $($rwI): the phase is part of it, so the need could never be met. Order the phases of one workstream by run order. Nothing was written."
        }
        if ($rwI -match '^W\d+$') {
            $rwNode = Find-Node $RwState $rwI
            if ($null -eq $rwNode -or [string](Get-Prop $rwNode 'role' '') -ne 'workstream') { Fail 94 "-Needs '$rwI' names no workstream on this copy.$rwPull Nothing was written." }
        }
        elseif (-not $rwIndex.Phase.ContainsKey($rwI)) { Fail 94 "-Needs '$rwI' names no phase on this copy.$rwPull Nothing was written." }
    }
    $rwStarts = New-Object System.Collections.Generic.List[string]
    $rwStarts.Add("W:$RwWsId")
    if ($rwIndex.Ws.ContainsKey($RwWsId)) {
        foreach ($rwPid in $rwIndex.Ws[$RwWsId]) { if (-not (Test-NeedFinished $rwIndex.Phase[$rwPid])) { $rwStarts.Add("P:$rwPid") } }
    }
    $rwPath = Find-WsNeedPath $RwState $rwStarts.ToArray() @{ "W:$RwWsId" = $rwIds.ToArray() }
    if ($rwPath) { Fail 90 "-Needs would close a cycle of needs: $rwPath. Nothing in it could ever be named as next. Nothing was written." }
    $rwAt = Now
    return @($rwIds | ForEach-Object { [pscustomobject]@{ id = $_; at = $rwAt } })
}

function Get-OrderWalk {
    # The walk of an ordered project. Each item of the sequence in turn: a placed phase is named if
    # runnable; a workstream, unless its own need is not met, gives 'plan W<n>' when it has no phases
    # at all, else its first runnable phase by run order among those not placed and carrying a run
    # order, else 'close W<n>' when every phase it has is finished; an item in an order clash after a
    # merge is skipped. With -WkByOwner the choice of a phase is one person's: a placed phase counts
    # only if they own it, and a workstream's phase only if they own it, while the derived items are
    # read from the whole workstream and belong to nobody: they are collected in Derived and never
    # named. A workstream's open re-plan comes first, then its planning phase W<n>.0, then the rest by
    # run order; a phase a re-plan holds (-WkRpHeld) is never named, nor the later of two open re-plans
    # (-WkRpLater). A derived 'close W<n>' of a workstream with a W<n>.0 belongs to that phase's owner:
    # in a by-owner walk it is their Next and nobody else's, and only a derived item with no W<n>.0 is
    # collected in Derived.
    # Returns { Next; Derived; Held; Waiting; Skipped }, Next $null when nothing is named.
    param($WkState, $WkItems, $WkPhHeld, $WkWsHeld, $WkClash, [bool]$WkByOwner, [string]$WkOwner, $WkRpHeld = @{}, $WkRpLater = @{})
    $wkOut = [pscustomobject]@{ Next = $null; Derived = (New-Object System.Collections.Generic.List[object]); Held = $false; Waiting = $false; Skipped = $false }
    $wkIndex = Get-NeedIndex $WkState
    foreach ($wkIt in @($WkItems)) {
        if ($WkClash.ContainsKey($wkIt.Id)) { $wkOut.Skipped = $true; continue }
        if ($wkIt.Kind -eq 'phase') {
            $wkP = $wkIt.Obj
            if ($WkByOwner -and [string](Get-Prop $wkP 'owner' '') -cne $WkOwner) { continue }
            if ([string](Get-Prop $wkP 'stage' '') -eq 'waiting') { $wkOut.Waiting = $true; continue }
            if ($WkPhHeld.ContainsKey([string]$wkP.id) -or $WkWsHeld.ContainsKey([string](Get-Prop $wkP 'ws' ''))) { $wkOut.Held = $true; continue }
            if ($WkRpHeld.ContainsKey([string]$wkP.id) -or $WkRpLater.ContainsKey([string]$wkP.id)) { $wkOut.Held = $true; continue }
            if ($null -eq $wkOut.Next) { $wkOut.Next = [pscustomobject]@{ Kind = 'phase'; Id = [string]$wkP.id; Obj = $wkP } }
            continue
        }
        $wkN = $wkIt.Obj
        if ($WkWsHeld.ContainsKey($wkIt.Id)) { $wkOut.Held = $true; continue }
        $wkAll = @()
        if ($wkIndex.Ws.ContainsKey($wkIt.Id)) { $wkAll = @($wkIndex.Ws[$wkIt.Id] | ForEach-Object { $wkIndex.Phase[$_] }) }
        $wkDerived = $null
        if ($wkAll.Count -eq 0) { $wkDerived = 'plan' }
        elseif (@($wkAll | Where-Object { -not (Test-NeedFinished $_) }).Count -eq 0) { $wkDerived = 'close' }
        if ($null -ne $wkDerived) {
            $wkItem = [pscustomobject]@{ Kind = $wkDerived; Id = $wkIt.Id; Obj = $wkN }
            $wkZero = @($wkAll | Where-Object { [string]$_.id -ceq "$($wkIt.Id).0" -and (Get-PhaseKind $_) -eq 'plan' })
            if ($WkByOwner -and $wkDerived -eq 'close' -and $wkZero.Count -gt 0) {
                # The owner of W<n>.0, or, where it was handed over, of the phase that finished it.
                $wkEnd = $wkZero[0]
                $wkHops = 0
                while ([string](Get-Prop $wkEnd 'stage' '') -eq 'handed-over' -and $wkHops -lt 26) {
                    $wkNextP = $null
                    if ($wkIndex.Phase.ContainsKey([string](Get-Prop $wkEnd 'handedOverTo' ''))) { $wkNextP = $wkIndex.Phase[[string](Get-Prop $wkEnd 'handedOverTo' '')] }
                    if ($null -eq $wkNextP) { break }
                    $wkEnd = $wkNextP
                    $wkHops++
                }
                if ([string](Get-Prop $wkEnd 'owner' '') -ceq $WkOwner -and $null -eq $wkOut.Next) { $wkOut.Next = $wkItem }
            }
            elseif ($WkByOwner) { $wkOut.Derived.Add($wkItem) }
            elseif ($null -eq $wkOut.Next) { $wkOut.Next = $wkItem }
            continue
        }
        $wkZeroId = "$($wkIt.Id).0"
        $wkCands = @($wkAll | Where-Object {
            -not (Test-NeedFinished $_) -and $null -eq (Get-OrderValue $_) -and (Get-Prop $_ 'runOrder' -1) -ge 0 -and
            -not $WkRpLater.ContainsKey([string]$_.id) -and
            (-not $WkByOwner -or [string](Get-Prop $_ 'owner' '') -ceq $WkOwner)
        } | Sort-Object -Property @{ Expression = {
                if ((Get-PhaseKind $_) -eq 'replan') { 0 } elseif ([string]$_.id -ceq $wkZeroId -and (Get-PhaseKind $_) -eq 'plan') { 1 } else { 2 } } },
            @{ Expression = { Get-Prop $_ 'runOrder' -1 } }, id)
        foreach ($wkC in $wkCands) {
            if ([string](Get-Prop $wkC 'stage' '') -eq 'waiting') { $wkOut.Waiting = $true; continue }
            if ($WkPhHeld.ContainsKey([string]$wkC.id) -or $WkRpHeld.ContainsKey([string]$wkC.id)) { $wkOut.Held = $true; continue }
            if ($null -eq $wkOut.Next) { $wkOut.Next = [pscustomobject]@{ Kind = 'phase'; Id = [string]$wkC.id; Obj = $wkC } }
            break
        }
    }
    return $wkOut
}

function Format-DerivedItem {
    # A derived item as 'next:' and 'unowned:' print it.
    param($FdItem, [switch]$FdShort)
    $fdTitle = [string](Get-Prop $FdItem.Obj 'title' '')
    if ($FdShort) { return "$($FdItem.Kind) $($FdItem.Id) ($fdTitle)" }
    if ($FdItem.Kind -eq 'plan') { return "$($FdItem.Kind) $($FdItem.Id)  ($fdTitle - no phases yet)" }
    return "$($FdItem.Kind) $($FdItem.Id)  ($fdTitle - every phase finished)"
}

function Get-OrderNextText {
    # One person's next by the walk, in a few words, for the 'others:' line.
    param($OtWalk)
    if ($null -ne $OtWalk.Next) {
        if ($OtWalk.Next.Kind -eq 'phase') { return [string]$OtWalk.Next.Id }
        return "$($OtWalk.Next.Kind) $($OtWalk.Next.Id)"
    }
    if ($OtWalk.Held) { return 'waiting or waits on other work' }
    if ($OtWalk.Waiting) { return 'waiting' }
    return 'nothing placed in the order'
}

function Get-OrderOrphans {
    # Pending phases the order can never reach: not placed, under a workstream that is closed or has
    # no node on this copy.
    param($OoState)
    $ooOut = New-Object System.Collections.Generic.List[string]
    foreach ($ooP in @(Get-Phases $OoState)) {
        if ((Test-NeedFinished $ooP) -or $null -ne (Get-OrderValue $ooP)) { continue }
        $ooN = Find-Node $OoState ([string](Get-Prop $ooP 'ws' ''))
        if ($null -eq $ooN -or (Test-WsFinished $ooN)) { $ooOut.Add([string]$ooP.id) }
    }
    return $ooOut.ToArray()
}

function Write-OrderWarnings {
    # The two lines an ordered project prints about work the walk cannot reach, each starting
    # 'WARNING:', marked actionable so keel-session-start.ps1 forwards it. Sets $script:OrderUnreached rather than
    # returning a count, because a function that prints and returns hands back both.
    param($OwSeq, $OwState)
    $owUnplaced = @($OwSeq.Unplaced)
    if ($owUnplaced.Count -gt 0) {
        Say -Act -Kind order-ws-unplaced "  WARNING: $($owUnplaced.Count) open workstream(s) have no place in the order: $($owUnplaced -join ', '). Place each with: order -Id <id> -After <id>"
    }
    $owOrphans = @(Get-OrderOrphans $OwState)
    if ($owOrphans.Count -gt 0) {
        Say -Act -Kind order-phase-orphaned "  WARNING: $($owOrphans.Count) pending phase(s) sit under a closed workstream, so the order never reaches them: $($owOrphans -join ', '). Place each with: order -Id <id> -After <id>"
    }
    $script:OrderUnreached = ($owUnplaced.Count + $owOrphans.Count) -gt 0
}

function Get-OrderItemText {
    # What the walk would name for one item alone, for the 'order' listing.
    param($OiState, $OiItem, $OiPhHeld, $OiWsHeld)
    $oiRpHeld = Get-ReplanHolds $OiState
    $oiWalk = Get-OrderWalk $OiState @($OiItem) $OiPhHeld $OiWsHeld @{} $false '' $oiRpHeld (Get-ReplanLater $OiState)
    if ($null -ne $oiWalk.Next) {
        if ($oiWalk.Next.Kind -eq 'phase') { return [string]$oiWalk.Next.Id }
        return "$($oiWalk.Next.Kind) $($oiWalk.Next.Id)"
    }
    if ($OiItem.Kind -eq 'ws' -and $OiWsHeld.ContainsKey($OiItem.Id)) {
        return ('waits on ' + ((@($OiWsHeld[$OiItem.Id] | ForEach-Object { [string](Get-Prop $_.Need 'id' '') })) -join ', '))
    }
    $oiPhases = @()
    if ($OiItem.Kind -eq 'phase') { $oiPhases = @($OiItem.Obj) }
    else {
        $oiPhases = @(Get-Phases $OiState | Where-Object { $_.ws -eq $OiItem.Id -and -not (Test-NeedFinished $_) -and $null -eq (Get-OrderValue $_) } |
            Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)
    }
    foreach ($oiP in $oiPhases) {
        $oiPid = [string]$oiP.id
        if ($OiPhHeld.ContainsKey($oiPid)) {
            return "$oiPid waits on " + ((@($OiPhHeld[$oiPid] | ForEach-Object { [string](Get-Prop $_.Need 'id' '') })) -join ', ')
        }
        $oiWsId = [string](Get-Prop $oiP 'ws' '')
        if ($OiWsHeld.ContainsKey($oiWsId)) {
            return "$oiPid waits on " + ((@($OiWsHeld[$oiWsId] | ForEach-Object { [string](Get-Prop $_.Need 'id' '') })) -join ', ')
        }
        if ([string](Get-Prop $oiP 'stage' '') -eq 'waiting') { return "$oiPid waiting" }
        if ($oiRpHeld.ContainsKey($oiPid)) { return "$oiPid held by re-plan $($oiRpHeld[$oiPid])" }
    }
    return 'nothing runnable'
}

function Get-OrderDropLines {
    # A shared project only: each unfinished item whose file held 'order', 'needs' or 'kind' at an earlier
    # commit and no longer does, and each goal whose file held 'revisions'. A keel older than this one
    # rewrites a node, a phase declaration or a goal it changes with only the fields it knows, and
    # never one it does not change (both measured), so a key that vanishes is that keel's write. Read
    # from two local git calls over progress/nodes, progress/phases and progress/goals: the
    # uncommitted diff, and the last 100 commits (a drop older than that is not reported). A key line removed with none added for that key, in a file the diff does not
    # delete (a fold deletes phase files on purpose), whose working copy now lacks the key. A finished
    # item is left out: the remedy refuses it, and an older close or abandon rewrites the node it
    # finishes. Plus, needing no git, a hand-over an older keel made: an unfinished phase continuing
    # one that held an order, holding none itself. Returns the lines, each printed after 'WARNING: '.
    param($OdProj, $OdState)
    $odOut = New-Object System.Collections.Generic.List[string]
    $odRoot = $OdProj.Root
    $odDrops = [ordered]@{}
    $odMark = [string][char]1
    $odCalls = @(
        , @('-C', $odRoot, 'diff', 'HEAD', '-U0', '--no-renames', '--no-color', '--', 'progress/nodes', 'progress/phases', 'progress/goals')
        , @('-C', $odRoot, 'log', '-n', '100', '-p', '-U0', '--no-renames', '--no-color', '--format=%x01%H', '--', 'progress/nodes', 'progress/phases', 'progress/goals')
    )
    foreach ($odArgs in $odCalls) {
        $odRes = Invoke-Native -Exe 'git' -Arguments $odArgs -NativeSplitStderr
        if ($odRes.NotFound -or $odRes.Code -ne 0) { continue }
        $odFile = $null; $odDel = $false; $odRm = @{}; $odAdd = @{}
        foreach ($odLine in @(@($odRes.Output) + @($odMark + 'END'))) {
            # A removed key's value is kept (for kind, which the remedy names); a key's first line is enough.
            $odStart = ($odLine -like 'diff --git *') -or ($odLine.StartsWith($odMark))
            if ($odStart -and $null -ne $odFile) {
                if (-not $odDel) {
                    foreach ($odK in @($odRm.Keys)) { if (-not $odAdd.ContainsKey($odK)) { $odDrops["$odFile|$odK"] = @($odFile, $odK, $odRm[$odK]) } }
                }
                $odFile = $null
            }
            if ($odLine -like 'diff --git *') {
                $odM = [regex]::Match($odLine, '^diff --git a/(\S+) b/')
                $odFile = if ($odM.Success) { $odM.Groups[1].Value } else { $null }
                $odDel = $false; $odRm = @{}; $odAdd = @{}
                continue
            }
            if ($null -eq $odFile) { continue }
            if ($odLine -like 'deleted file mode*') { $odDel = $true; continue }
            if ($odLine.StartsWith('---') -or $odLine.StartsWith('+++')) { continue }
            $odKm = [regex]::Match($odLine, '^([-+])\s*"(order|needs|kind|revisions)"\s*:\s*"?([A-Za-z]*)')
            if ($odKm.Success) {
                if ($odKm.Groups[1].Value -eq '-') { $odRm[$odKm.Groups[2].Value] = $odKm.Groups[3].Value } else { $odAdd[$odKm.Groups[2].Value] = $true }
            }
        }
    }
    foreach ($odD in @($odDrops.Values)) {
        $odPath = [string]$odD[0]; $odKey = [string]$odD[1]; $odWas = [string]$odD[2]
        $odItem = $null; $odKind = ''
        $odNm = [regex]::Match($odPath, '^progress/nodes/(W\d+)\.json$')
        $odPm = [regex]::Match($odPath, '^progress/phases/(W\d+\.\d+[a-z]?)/phase\.json$')
        $odGm = [regex]::Match($odPath, '^progress/goals/(G\d+)\.json$')
        if ($odNm.Success -and $odKey -ne 'revisions') { $odItem = Find-Node $OdState $odNm.Groups[1].Value; $odKind = 'ws' }
        elseif ($odPm.Success -and ($odKey -eq 'order' -or $odKey -eq 'kind')) { $odItem = Find-Phase $OdState $odPm.Groups[1].Value; $odKind = 'phase' }
        elseif ($odGm.Success -and $odKey -eq 'revisions') {
            foreach ($odG in @(Get-GoalList $OdState)) { if ([string]$odG.id -eq $odGm.Groups[1].Value) { $odItem = $odG; $odKind = 'goal' } }
        }
        if ($null -eq $odItem) { continue }
        if ($odKind -eq 'ws' -and (Test-WsFinished $odItem)) { continue }
        if ($odKind -eq 'phase' -and (Test-NeedFinished $odItem)) { continue }
        $odFull = Join-Path $odRoot ($odPath -replace '/', '\')
        if (-not (Test-Path -LiteralPath $odFull)) { continue }
        $odNow = $null
        try { $odNow = [System.IO.File]::ReadAllText($odFull, [System.Text.Encoding]::UTF8) | ConvertFrom-Json } catch { $odNow = $null }
        if ($null -eq $odNow -or $null -ne $odNow.PSObject.Properties[$odKey]) { continue }
        $odId = [string]$odItem.id
        if ($odKind -eq 'goal') {
            # No command restores the list: the earlier wordings are in the file's history.
            $odOut.Add("$odPath held revisions at an earlier commit and no longer does - a keel older than this one rewrote it. The earlier wordings are in: git log -p -- $odPath")
        }
        elseif ($odKey -eq 'kind') {
            $odVerb = if ($odKind -eq 'ws') { "revise-workstream -Id $odId" } else { "revise-phase -Phase $odId" }
            $odOut.Add("$odPath held kind '$odWas' at an earlier commit and no longer does - a keel older than this one rewrote it. Restore it with: $odVerb -Kind $odWas")
        }
        elseif ($odKey -eq 'order') {
            $odOut.Add("$odPath held order at an earlier commit and no longer does - a keel older than this one rewrote it. Place it again with: order -Id $odId -After <id>")
        }
        else {
            $odOut.Add("$odPath held needs at an earlier commit and no longer does - a keel older than this one rewrote it. Declare them again with: revise-workstream -Id $odId -Needs <ids>")
        }
    }
    foreach ($odP in @(Get-Phases $OdState)) {
        if ((Test-NeedFinished $odP) -or $null -ne (Get-OrderValue $odP)) { continue }
        $odCont = [string](Get-Prop $odP 'continues' '')
        if (-not $odCont) { continue }
        $odPrev = Find-Phase $OdState $odCont
        if ($null -eq $odPrev -or $null -eq (Get-OrderValue $odPrev)) { continue }
        $odOut.Add("$($odP.id) continues $odCont, which held a place in the order, but holds none itself - a keel older than this one handed it over. Place it again with: order -Id $($odP.id) -After <id>")
    }
    return $odOut.ToArray()
}

function Write-WsNeedLines {
    # What each held workstream waits on, in state order: one line per need not met, as a phase's.
    param($WnHeld, $WnState)
    foreach ($wnN in @(Get-Nodes $WnState | Where-Object { $WnHeld.ContainsKey([string]$_.id) })) {
        $wnId = [string]$wnN.id
        foreach ($wnH in $WnHeld[$wnId]) {
            $wnNeedId = [string](Get-Prop $wnH.Need 'id' '')
            switch ($wnH.State.Kind) {
                'waiting' {
                    Say "  $wnId waits on $($wnH.State.Text)"
                    if ($wnH.State.Revised) {
                        Say -Act -Kind ws-need-revised "  WARNING: $wnId needs $wnNeedId, which was revised after the need was declared ($(Format-LocalStamp (Get-Prop $wnH.Need 'at' '?'))). Check the need still holds, then re-declare it with revise-workstream -Needs."
                    }
                }
                'never' {
                    $wnRest = @(@(Get-NeedIds $wnN) | Where-Object { $_ -ne $wnNeedId })
                    $wnRestText = if ($wnRest.Count -gt 0) { $wnRest -join ',' } else { 'none' }
                    Say -Act -Kind ws-need-abandoned "  WARNING: $wnId needs $($wnH.State.Text), which was abandoned, so the need can never be met. Re-declare $wnId's needs without it: revise-workstream -Id $wnId -Needs $wnRestText."
                }
                default { Say -Act -Kind ws-need-missing "  $wnId waits on $($wnH.State.Text), which names no phase or workstream on this copy." }
            }
        }
    }
}

# ------------------------------------------------------------------ reports --

function Get-PhaseLineExtras {
    # What a phase line adds in a project that shares its progress, for 'status' and 'tree': a
    # handed-over phase's successor after its stage, and the owner of a phase not yet finished.
    # A per-machine project gets two empty strings, so its lines are what they always were.
    param($ExP, [string]$ExSlug)
    $exOut = @{ Stage = ''; Owner = '' }
    if (-not $ExSlug -or -not (Test-SharedProgress $ExSlug)) { return $exOut }
    $exSt = [string](Get-Prop $ExP 'stage' '')
    if ($exSt -eq 'handed-over') { $exOut.Stage = " -> $(Get-Prop $ExP 'handedOverTo' '?')" }
    $exId = [string](Get-Prop $ExP 'owner' '')
    if ($exId -and @('delivered', 'abandoned', 'handed-over') -notcontains $exSt) { $exOut.Owner = "  owner: $(Get-SpPersonText $ExSlug $exId)" }
    return $exOut
}

function Format-PhaseLine {
    # -FlHeld maps a phase held by a re-plan to that re-plan; a held phase's line says so, and a
    # planning phase's line names its kind, right after the stage.
    param($P, [string]$FlSlug = '', $FlHeld = @{})
    $flEx = Get-PhaseLineExtras $P $FlSlug
    $flMark = ''
    if ($FlHeld.ContainsKey([string]$P.id)) { $flMark = "held by re-plan $($FlHeld[[string]$P.id])" }
    elseif ((Get-PhaseKind $P) -eq 'plan') { $flMark = 'plan' }
    elseif ((Get-PhaseKind $P) -eq 'replan') { $flMark = 're-plan' }
    # A stage longer than its column (a hand-over's '-> W5.2b') would run into the mark.
    if ($flMark -and ([string](Get-Prop $P 'stage' '?') + $flEx.Stage).Length -ge 15) { $flMark = '  ' + $flMark }
    $wait = ''
    if ((Get-Prop $P 'stage' '') -eq 'waiting') {
        $wait = "  waiting-on: $(Get-Prop $P 'waitingOn' '?') review: $(Get-Prop $P 'reviewOn' '?')"
    }
    $dueText = Get-Prop $P 'due' ''
    if ($dueText) { $dueText = "  due: $dueText" }
    $ro = Get-Prop $P 'runOrder' -1
    $roText = if ($ro -lt 0) { 'NO-ORDER' } else { "#$ro" }
    return ("  {0,-9} {1,-9} {2,-9} {3,-15}{7}{4}{5}{6}" -f $P.id, $roText, (Get-Prop $P 'actor' '?'), ([string](Get-Prop $P 'stage' '?') + $flEx.Stage), $dueText, $wait, $flEx.Owner, $flMark)
}

function Get-Signals {
    param([string]$Slug, [string]$FilterKind)
    if (-not (Test-Path -LiteralPath $SignalsHome)) { return @() }
    $out = @()
    foreach ($f in @(Get-ChildItem -LiteralPath $SignalsHome -Filter 'S*.json' -File -ErrorAction SilentlyContinue)) {
        try { $s = Read-Json $f.FullName } catch { continue }
        if ($Slug        -and $s.project -ne $Slug) { continue }
        if ($FilterKind  -and $s.kind    -ne $FilterKind) { continue }
        $out += $s
    }
    return @($out | Sort-Object -Property id)
}

# THE ONE IMPLEMENTATION OF 'DUE', 'SCHEDULED' AND 'UNSCHEDULED'. Both the row suffix and the
# two counts in the 'signals' listing call this, and
# scripts/keel-session-start.ps1 asks that verb for the answer rather than re-deriving the
# dates. A second copy of a selection rule is the duplication charter P10 forbids, and
# nothing mechanical would catch one - which is why the rule is stated here, at the single
# implementation, rather than in the two places that would have carried the copies.
#
# THIS RETURNS A READING AND WRITES NOTHING, and no caller may turn it into a terminal
# verdict. A date arriving RE-RAISES a signal; it never resolves one. That is the constraint
# the whole mechanism is shaped by: a design that lets elapsed time END a signal is a failed
# design. Nothing below reaches state, resolvedAs, resolution or resolvedAt.
#
# AN UNPARSEABLE STORED DATE READS AS 'scheduled', NEVER 'due'. Assert-Date refuses one on
# the way in, but a reader does not assume the writer, and the conservative direction is the
# one that cannot fabricate a due date out of a garbled field. It must also not THROW: this
# runs inside a listing verb, where an exception would take out every row.
function Get-ReviewState {
    param($Judgement, [datetime]$Today)
    $on = Get-Prop $Judgement 'reviewOn' ''
    if ($on -ne '') {
        $parsed = $null
        try { $parsed = [datetime]::ParseExact($on, 'yyyy-MM-dd', $null) } catch { return 'scheduled' }
        if ($parsed -le $Today) { return 'due' }
        return 'scheduled'
    }
    if ((Get-Prop $Judgement 'as' '') -eq 'DEPRIORITISED') { return 'unscheduled' }
    return ''
}

# PER SIGNAL, ON THE LAST JUDGEMENT, and both halves are load-bearing. The trail is
# append-ordered, so the most recent verdict is the operative one: a signal deprioritised
# without a date and later re-judged WITH one is scheduled, not unscheduled. Counting per
# JUDGEMENT instead would leave the superseded dateless entry standing, so a signal that had
# been re-judged with a date would still be counted unscheduled. The two methods diverge for
# every signal re-judged after a dateless deferral, which is how the mechanism is used rather
# than an edge case of it.
#
# NO COUNT OF THE STORE BELONGS IN THIS COMMENT. A count stated here, or a claim that the two
# methods give the same answer, goes false at the next re-judgement and nothing mechanical
# reads it. What holds this function to the LAST
# judgement is row P25 of scripts/test-signal-judgement.ps1, which fails if the index below
# moves to the first.
#
# A CONSEQUENCE WORTH MEETING HERE RATHER THAN IN A LISTING: the row suffix is per
# judgement while this count is per signal, so a signal re-judged with a date still shows
# its OLD row reading UNSCHEDULED while this reports it scheduled. That is correct. The
# trail is a history and the count is a current reading, and erasing the first would hide
# exactly what the trail exists to keep.
function Get-SignalReviewState {
    param($Signal, [datetime]$Today)
    $jgs = @(Get-Prop $Signal 'judgements' @())
    if ($jgs.Count -eq 0) { return '' }
    return (Get-ReviewState -Judgement $jgs[$jgs.Count - 1] -Today $Today)
}

# --------------------------------------------------- signals leave the machine --
# A signal is the ONE artifact that crosses machines (charter P26). Everything below
# supports that crossing, and every one of them is refusable rather than advisory.

# Quarantine projects file evidence BY REFERENCE ONLY. Pasted command output is
# almost always multi-line or long; a reference is a path plus a short description.
# This is a heuristic, but it is an EXIT CODE rather than a warning, because the
# thing it guards has no undo once pushed.
$EvidenceRefMaxChars = 240

function Read-ProjectConfig {
    param([string]$ConfigPath)
    try { return (Read-Json $ConfigPath) } catch { return $null }
}

# gh writes progress and even SUCCESS messages to stderr. Under
# $ErrorActionPreference = 'Stop', a 2>&1 redirect turns those into terminating
# errors, so a call that worked reports as a crash and the success line never runs:
# `gh issue close` closes the issue AND produces a NativeCommandError. Native calls go
# through here so the EXIT CODE decides.
#
# AND gh RETURNS UTF-8, WHICH POWERSHELL DOES NOT DECODE AS UTF-8 BY DEFAULT. Windows
# PowerShell decodes a native command's stdout using [Console]::OutputEncoding, which under
# `powershell.exe -NoProfile` can be codepage 437 - on the machine measured,
# `[Console]::OutputEncoding.CodePage` returned 437. So an em dash arrives as three CP437
# characters and is then PERSISTED that way. Nothing raises: the call exits 0, the success
# line prints, and `signals` renders the row correctly because the same console re-encodes
# CP437 symmetrically on the way out - so the corruption is invisible on the machine that
# caused it and visible everywhere else.
#
# Reproduced directly: gh's own output for an issue title holding ONE `e2 80 94` produced a
# record holding ZERO, and TWO `ce 93 c3 87 c3 b6` - `e2 80 94` decoded as CP437 and
# re-encoded as UTF-8. A wrong answer that raises nothing, at the point where text is
# written down for good.
#
# Set here rather than in the one verb that exposed it, for the same reason the
# ErrorActionPreference dance is here: this is the single door every native call goes
# through, and the next verb to read free text from gh should not have to rediscover this.
# Restored in the finally, and both halves are guarded - [Console]::OutputEncoding throws
# where there is no console, and a wrapper that dies on that would be worse than the bug.
#
# TWO OPTIONAL SETTINGS, off by default, so every call written before them behaves
# exactly as it did:
#   -NativeInput       lines piped to the command's stdin. PowerShell encodes a pipe into a
#                      native command with $OutputEncoding, which was us-ascii under
#                      powershell.exe -NoProfile where measured, so it is set to UTF-8 for the call:
#                      'git hash-object --stdin-paths' given a non-ASCII path exits 128
#                      under us-ascii and returns the right blob id under UTF-8.
#                      [Console]::InputEncoding is set as well: the writer on the pipe is
#                      built from it, and at an inherited console input code page of 65001
#                      it carries a preamble, so the first path reaches git behind a
#                      byte-order mark and git dies on line one - 'exit 128, 0 of N hashed'
#                      at every N. A child of a shell at 65001 fails with both other
#                      encodings set and hashes once this is set to UTF8Encoding($false); a
#                      child of a shell at 437 hashes either way.
#   -NativeSplitStderr stdout only in .Output and .Text, for output that is parsed as data - git's
#                      line-ending warnings would otherwise land inside a -z name list. stderr goes
#                      to .StdErr, by $_.Exception.Message because ToString() on the ErrorRecord of
#                      a blank line yields the type name. Kept rather than discarded, so a stored
#                      error can say why a call failed.
# Both live here and not in a second helper, because this is the single door every native
# call goes through.
#
# A TOOL THAT DOES NOT RESOLVE RETURNS A FAILED RESULT THAT SAYS SO, with NotFound set. Left to
# '& $Exe', a missing git raises CommandNotFoundException, which ends the script at exit 1 - a code
# the header above does not document - and drops the rest of the verb's output, so 'status' lost
# every line after the one that needed git. NotFound lets a caller name the missing tool. The check
# comes before any encoding is touched, so the early return has nothing to restore.
function Invoke-Native {
    param([string]$Exe, [string[]]$Arguments, [string[]]$NativeInput, [switch]$NativeSplitStderr)
    if ($null -eq (Get-Command $Exe -ErrorAction SilentlyContinue)) {
        $nvMissing = "$Exe was not found on PATH"
        return [pscustomobject]@{ Output = @(); Code = -1; Text = $nvMissing; StdErr = @($nvMissing); NotFound = $true }
    }
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $prevEnc = $null
    try {
        $prevEnc = [Console]::OutputEncoding
        [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
    }
    catch { $prevEnc = $null }
    # $global: and not a local: a function-local $OutputEncoding is NOT the one PowerShell
    # encodes the pipe with - with it, hash-object still exits 128 on a non-ASCII path.
    $prevPipeEnc = $global:OutputEncoding
    $prevInEnc = $null
    try {
        if ($null -ne $NativeInput) {
            $global:OutputEncoding = New-Object System.Text.UTF8Encoding($false)
            try {
                $prevInEnc = [Console]::InputEncoding
                [Console]::InputEncoding = New-Object System.Text.UTF8Encoding($false)
            }
            catch { $prevInEnc = $null }
            $raw = $NativeInput | & $Exe @Arguments 2>&1
        }
        else { $raw = & $Exe @Arguments 2>&1 }
        $code = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $prev
        $global:OutputEncoding = $prevPipeEnc
        if ($null -ne $prevInEnc) { try { [Console]::InputEncoding = $prevInEnc } catch { } }
        if ($null -ne $prevEnc) { try { [Console]::OutputEncoding = $prevEnc } catch { } }
    }
    $errText = @()
    if ($NativeSplitStderr) {
        $errText = @($raw | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | ForEach-Object { $_.Exception.Message })
        $raw = @($raw | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] })
    }
    $outText = @($raw | ForEach-Object { $_.ToString() })
    return [pscustomobject]@{ Output = $outText; Code = $code; Text = ($outText -join "`n"); StdErr = $errText; NotFound = $false }
}

function Test-Quarantine {
    param($Cfg)
    if ($null -eq $Cfg) { return $false }
    return [bool](Get-Prop $Cfg 'quarantine' $false)
}

# One format for a state timestamp, wherever one is written down or compared.
#
# WHY THIS EXISTS. ConvertFrom-Json does not agree with itself across hosts about what
# an ISO-8601 string in a JSON document is. With the identical input
# '{"updated":"2026-08-26T16:42:44"}': Windows PowerShell
# 5.1.26100.9278 returns System.String and interpolates 2026-08-26T16:42:44, while
# PowerShell 7.6.5 returns System.DateTime and interpolates 08/26/2026 16:42:44 - the
# host's US short format. Every skill specifies powershell.exe, so 5.1 is the normal case
# and the defect fires only under pwsh, where a handoff is written carrying the US form.
#
# Such a file is worse off than mis-ranked. The reader below captures (\S+) and then
# requires end-of-line; the US rendering contains a SPACE, so the pattern cannot match
# it at all and the file is never a candidate. The same pattern returns False
# against 'State revision: 08/26/2026 16:42:44' and True against the ISO form. So the
# file is invisible, not merely out-ranked.
#
# WHAT IT BREAKS, and why one helper rather than two inline copies. The handoff verb
# writes this value into 'State revision:', and Write-HandoffLine reads the same property
# fresh to compare against it. Both now compare as instants (Get-SpInstant), which reads
# the ISO form this returns and not the US one, so both sites keep one form (charter P10).
function Format-StateStamp {
    param($StampValue)
    if ($null -eq $StampValue) { return '' }
    if ($StampValue -is [datetime]) { return $StampValue.ToString('yyyy-MM-ddTHH:mm:ss') }
    return [string]$StampValue
}

# Where a handoff lives. This is the ONLY wrapper write that lands inside a git repo,
# so the location is decided by the project's own declaration rather than by convention
# (charter P23): the wrapper cannot inspect whether -Next or -Detail quotes something
# identifying, and a quarantined project must not have it land in a tracked folder.
# Locals are Ho-prefixed because $Proj and $Cfg are both live names elsewhere in this
# script and a function param of the same name shadows them.
function Get-HandoffDir {
    param($HoProj, $HoCfg)
    if (Test-Quarantine $HoCfg) {
        return (Join-Path (Join-Path (Join-Path $KeelHome 'quarantine') $HoProj.Slug) 'handoffs')
    }
    return (Join-Path (Join-Path $HoProj.Root 'plan') 'handoffs')
}

# Reports commits that are present locally and absent from the remote - work that has
# never left this machine.
#
# WHY status, AND NOT THE RECORD GATE OR A HOOK. status is where every session
# resumes, it already prints an unpushed count for SIGNALS a few lines below, and the
# failure this answers is later sessions not noticing commits that were never pushed - a
# later-session detection problem that a rule addressed to the committing session does
# not reach. A hook is refused by charter P14, which caps plugin hooks at two and
# requires them to be cheap.
#
# WHY ls-remote AND NEVER refs/remotes/origin/*. The tracking ref is a cache updated by
# fetch: it reports whatever the last fetch saw, which is why it can say 'nothing to
# push' while the remote is behind. Only ls-remote asks the remote. A check of this must
# reject a cache-reading implementation: force the cache to agree with local HEAD, so
# that a wrong implementation cannot pass.
#
# WHAT ls-remote ACTUALLY DOES, measured against a local bare repository and
# through Invoke-Native, because two of these three are not what a reader expects:
#   branch present on the remote   exit 0, one line: sha TAB ref
#   branch ABSENT from the remote  exit 0, and NOTHING on stdout
#   origin path does not exist     exit 128, stderr only
# The middle row is why the empty case is handled BELOW the exit code and never folded
# into it: a zero exit does not mean there was something to compare against.
#
# THE PRINTED LINE NEVER EMBEDS $res.Text. On the failing call, Invoke-Native's
# Text carries the literal System.Management.Automation.RemoteException, because 2>&1
# yields ErrorRecords and ToString() on the ones wrapping blank stderr lines injects that
# class name. The exit code is the only thing read out of a failed call. The text also
# carries the remote URL.
#
# FOUR SILENT CASES, each for a reason, because charter P16 makes silence a success and
# a line that fires on a working repository trains the reader to skip it:
#   git: false in keel.json   not a git project; ZERO calls of any kind are made
#   no origin configured      every project measured declared git: true, and most had
#                             no origin at all. An audible line there is permanent noise
#                             about a repository working exactly as intended.
#   detached HEAD             no branch whose remote counterpart could be behind
#   no commits yet            nothing can be unpushed
# The one AUDIBLE failure is a remote that IS configured and cannot be reached. That one
# must never read as clean: fail open and say so.
#
# ONE local call answers three questions - is this a repo, does it have any commits, and
# what is HEAD - because rev-parse takes both arguments at once and exits 128 on a
# non-repo AND on a repo with no commits. symbolic-ref was the obvious choice and is
# WRONG here: it returns 'main' at exit 0 in a repository with no commits at all, so a
# flow built on it prints an unpushed claim about a repo that has never had a commit.
#
# CALL BUDGET, measured: rev-parse 83-108 ms (local) and ls-remote 1573-1784 ms - the ONLY
# network call. rev-list --count 90-110 ms runs only when the remote sha differs from local
# HEAD, and config --get only when ls-remote failed. So this code makes one local process
# plus one round trip in the clean case, and nothing here makes a second remote call.
#
# THAT IS NOT THE SAME AS FOUR PROCESSES NOT APPEARING. Measured with GIT_TRACE: against
# an https remote, one status shows FOUR git invocations - rev-parse, ls-remote, and 'git
# config --null --list' TWICE, the pair spawned by the credential helper behind ls-remote
# and not by anything above. Against a local bare repository the same trace shows two.
# Still exactly one ls-remote either way, but a reader counting processes should know
# where the other two come from.
#
# Locals carry an 'up' prefix for the reason Write-HandoffLine's carry 'Ho': PowerShell
# variable names are case-insensitive and this script's param() block declares
# [string]$Branch, so a local called $branch IS that parameter, and
# check-suite-docs.ps1 section 6 refuses the commit.
#
# THE READING IS TAKEN ONCE AND PRINTED WHERE IT BELONGS. Get-UnpushedReading does the work and
# returns the lines this has always printed, in the same order and words, so a project that keeps
# its progress on this machine prints exactly what it did. A project that shares its progress
# through its repo also needs the reverse reading - a colleague's pushed work this copy lacks - and
# 'status' prints that at the TOP, before anything a reader might act on; so the reading is taken
# there, kept in $script:UpReading, and the bottom line reuses it rather than making a second
# ls-remote. In a shared project the reading also says when it could not be taken (NotChecked),
# because silence there reads as "this copy is up to date".
$script:UpReading = $null
function Write-UnpushedCommitsLine {
    param($UpProj, $UpCfg)
    # 'status -Report' reads the remote only under -Remote: without it, no reading and no line.
    if ($script:RptOn -and -not $script:RptRemote) { return }
    $upR = $script:UpReading
    if ($null -eq $upR) { $upR = Get-UnpushedReading $UpProj $UpCfg $false }
    # Every line the reading prints reports work stranded here or a reading not taken: all marked.
    foreach ($upLine in @($upR.Lines)) { Say -Act -Kind unpushed-reading $upLine }
}

function Get-UnpushedReading {
    param($UpProj, $UpCfg, [bool]$UpShared)
    $upOut = [pscustomobject]@{ Lines = New-Object System.Collections.Generic.List[string]; NotPulled = $null; Behind = 0; NotChecked = $null }

    if (-not (Get-Prop $UpCfg 'git' $false)) { return $upOut }

    $upRoot = $UpProj.Root

    $upRp = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'rev-parse', 'HEAD', '--symbolic-full-name', 'HEAD')
    # Fail open, as for an unreachable remote, but say the reading did not happen: silence here
    # reads as "nothing unpushed".
    if ($upRp.NotFound) {
        $upOut.Lines.Add("  git NOT FOUND on PATH, so whether this project's commits have reached the remote 'origin' was NOT checked. Install Git for Windows, or put git on PATH.")
        $upOut.NotChecked = 'git not found'
        return $upOut
    }
    if ($upRp.Code -ne 0) { return $upOut }

    $upLines = @($upRp.Output | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
    if ($upLines.Count -lt 2) { return $upOut }
    $upLocalSha = $upLines[0]
    $upRef      = $upLines[1]
    if ($upRef -notlike 'refs/heads/*') {
        # Only a shared project hears about it: a detached HEAD cannot strand work on this machine,
        # but it does leave a colleague's pushed work unread. Only where there is an origin to read.
        if ($UpShared) {
            $upUrl0 = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'config', '--get', 'remote.origin.url')
            if ($upUrl0.Code -eq 0) { $upOut.NotChecked = 'a detached HEAD has no branch to compare' }
        }
        return $upOut
    }
    $upBranch = $upRef.Substring('refs/heads/'.Length)

    # THE OUTWARD GUARD, site 5 of 6 - the only one that is not a gh call, and the
    # one reached from 'status', the verb every session in every project runs first.
    # Its behaviour is DERIVED under four constraints rather than designed, because
    # the guard's design was made for the five gh sites:
    #
    #   1. PLACEMENT is here, immediately before the ls-remote. There is no resolver
    #      pair to sit after, so the gh sites' ordering argument does not apply and
    #      must not be transplanted.
    #   2. SEMANTICS ARE PRESERVED: 'status' continues at exit 0 exactly as it
    #      does when ls-remote fails, and no other line of its output changes.
    #      This returns, which is what the ls-remote failure path already does.
    #   3. THE MESSAGE MUST NOT CLAIM THE REMOTE WAS UNREACHABLE. The existing
    #      "COULD NOT REACH the remote 'origin'" string asserts a reading that was
    #      attempted and failed; under the guard nothing was attempted at all, so
    #      that string must NOT appear here. A guard that lies about its own reason
    #      trains the reader to distrust it, and the same principle applies to this
    #      different false claim - which is why the assurance clause below is about the reading and
    #      not about gh, a program this site never resolves.
    #   4. IT NAMES THE COMMAND IT DECLINED, as the five gh sites do, because that
    #      is what makes the guard testable without a network at all.
    $upBlocked = Test-OutwardBlocked
    if ($null -ne $upBlocked) {
        $upOut.Lines.Add("  " + (Get-OutwardBlockedMessage -OwReason $upBlocked `
            -OwCommands @("git -C $upRoot ls-remote origin $upRef") `
            -OwAssurance 'No reading of the remote was attempted, so this says NOTHING about whether local commits have been pushed.'))
        if ($UpShared) {
            $upUrl1 = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'config', '--get', 'remote.origin.url')
            if ($upUrl1.Code -eq 0) { $upOut.NotChecked = $upBlocked }
        }
        return $upOut
    }

    # GIT_TERMINAL_PROMPT=0 so a remote that wants credentials FAILS instead of blocking
    # the most-run verb in the suite on a prompt nobody is watching. Restored either way.
    # An unmeasured mitigation, stated as one: it stops git prompting on the terminal,
    # and a GUI credential helper is not something that could be provoked to test it.
    # What 'status -Report' states as remote.read: a reading was actually attempted.
    $script:RptRemoteRead = $true
    $upPrevPrompt = $env:GIT_TERMINAL_PROMPT
    $env:GIT_TERMINAL_PROMPT = '0'
    try {
        $upLs = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'ls-remote', 'origin', $upRef)
    }
    finally {
        if ($null -eq $upPrevPrompt) { Remove-Item Env:\GIT_TERMINAL_PROMPT -ErrorAction SilentlyContinue }
        else { $env:GIT_TERMINAL_PROMPT = $upPrevPrompt }
    }

    if ($upLs.Code -ne 0) {
        # Only NOW is it worth asking whether there is a remote at all - the answer costs
        # a process and is needed on this path only.
        $upUrl = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'config', '--get', 'remote.origin.url')
        if ($upUrl.Code -ne 0) { return $upOut }
        $upOut.Lines.Add("  COULD NOT REACH the remote 'origin' (git ls-remote exit $($upLs.Code)). This says NOTHING about whether local commits have been pushed - it is not a clean reading.")
        $upOut.NotChecked = "the remote 'origin' could not be reached"
        return $upOut
    }

    $upRemoteSha = ''
    if (-not [string]::IsNullOrWhiteSpace($upLs.Text)) { $upRemoteSha = (($upLs.Text.Trim()) -split '\s+')[0] }

    if ($upRemoteSha -eq '') {
        $upAll = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'rev-list', '--count', 'HEAD')
        $upAllN = if ($upAll.Code -eq 0) { $upAll.Text.Trim() } else { 'an unknown number of' }
        $upOut.Lines.Add("  branch '$upBranch' is NOT on the remote 'origin': all $upAllN local commit(s) on it exist only on this machine.")
        return $upOut
    }

    if ($upRemoteSha -eq $upLocalSha) { return $upOut }

    $upShort = if ($upRemoteSha.Length -ge 7) { $upRemoteSha.Substring(0, 7) } else { $upRemoteSha }

    $upCount = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'rev-list', '--count', "$upRemoteSha..HEAD")
    if ($upCount.Code -ne 0) {
        # The remote's sha is not in this clone. A shared project says so at the top, as work
        # this copy has not pulled, which is the reading that matters there; the line below would
        # repeat it in other words.
        if ($UpShared) { $upOut.NotPulled = "$upShort on '$upBranch'" }
        else { $upOut.Lines.Add("  the remote 'origin' holds $upShort on '$upBranch', which is not in this clone, so the unpushed count could not be computed. Fetch, then re-run.") }
        return $upOut
    }

    $upN = 0
    if (-not [int]::TryParse($upCount.Text.Trim(), [ref]$upN)) { $upN = 0 }
    if ($upN -gt 0) {
        # The RANGE and not only the count. The range is what makes charter P6's preview
        # exact for a push, and it costs nothing: the remote sha is already in hand from the
        # call that produced the count.
        $upOut.Lines.Add("  $upN commit(s) on '$upBranch' have NOT reached the remote 'origin' ($upShort..HEAD), read live from git ls-remote. They exist only on this machine.")
    }

    # The reverse count, a shared project's only: commits the remote holds that HEAD does not
    # reach, read locally, since the remote's sha is already in this clone (fetched, not merged).
    if ($UpShared) {
        $upBehind = Invoke-Native -Exe 'git' -Arguments @('-C', $upRoot, 'rev-list', '--count', "HEAD..$upRemoteSha")
        $upB = 0
        if ($upBehind.Code -eq 0 -and [int]::TryParse($upBehind.Text.Trim(), [ref]$upB)) { $upOut.Behind = $upB }
    }
    return $upOut
}

# The top of 'status' in a project that shares its progress: whether this copy lacks pushed work,
# whether the reading could be taken at all, and how many progress files here are not committed.
# Each line begins WARNING: and is marked actionable, so keel-session-start.ps1 forwards it to a
# resuming session. Silent
# when there is nothing to say (charter P16).
function Write-SpRemoteLines {
    param($SrProj, $SrCfg)
    # 'status -Report' without -Remote takes no reading of the remote: an empty one stands in, and
    # the local count of uncommitted progress files below still runs.
    if ($script:RptOn -and -not $script:RptRemote) {
        $script:UpReading = [pscustomobject]@{ Lines = (New-Object System.Collections.Generic.List[string]); NotPulled = $null; Behind = 0; NotChecked = $null }
    }
    else { $script:UpReading = Get-UnpushedReading $SrProj $SrCfg $true }
    $srR = $script:UpReading
    if ($srR.NotPulled) { Say -Act -Kind remote-not-pulled "  WARNING: the remote 'origin' holds work this copy has not pulled ($($srR.NotPulled)). Pull before acting on what follows." }
    if ($srR.Behind -gt 0) { Say -Act -Kind remote-behind "  WARNING: this copy is $($srR.Behind) commit(s) behind 'origin'. Pull before acting on what follows." }
    if ($srR.NotChecked) { Say -Act -Kind remote-not-checked "  WARNING: whether this copy is behind 'origin' was NOT checked ($($srR.NotChecked)), so what follows may lack others' pushed work." }

    if (-not (Get-Prop $SrCfg 'git' $false)) { return }
    # --untracked-files=all, because plain porcelain lists a new folder as ONE path however many
    # files it holds. A file in a SUBFOLDER of a phase's artifacts folder is not counted: by the
    # layout only top-level files are artifacts, and a subfolder there can only hold scratch that
    # belongs in the per-machine phase folder. Nothing stops a commit from taking such a file, so
    # this count is not a promise that one will not be committed.
    $srSt = Invoke-Native -Exe 'git' -Arguments @('-C', $SrProj.Root, 'status', '--porcelain', '--untracked-files=all', '--', 'progress') -NativeSplitStderr
    if ($srSt.NotFound) { Say -Act -Kind progress-uncommitted-unchecked '  WARNING: whether progress files here are committed was NOT checked (git not found).'; return }
    if ($srSt.Code -ne 0) { return }
    $srN = @($srSt.Output | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Where-Object {
        $srPath = ([string]$_).Substring([Math]::Min(3, ([string]$_).Length)).Trim('"')
        $srPath -notmatch '^progress/phases/[^/]+/artifacts/[^/]+/'
    }).Count
    if ($srN -gt 0) { Say -Act -Kind progress-uncommitted "  WARNING: $srN progress file(s) written here are not committed, so nobody else can see them." }
}

# Reports the handoff the LAST session wrote for this one, and whether state has moved
# past it. Project-level and not attached to a phase, deliberately: the boundaries this
# repairs are the ones where there is no next phase to hang a brief on.
#
# A FUNCTION and not an inline block because 'status' has two exits - it returns early
# on a project with no phases declared, which is itself one of the boundaries this is
# for. Inline, a quarantined project with a handoff and no phases would report nothing
# at all.
function Write-HandoffLine {
    param($HoProj, $HoState)
    $hoDir = Get-HandoffDir $HoProj (Read-ProjectConfig $HoProj.ConfigPath)
    if (-not (Test-Path -LiteralPath $hoDir)) { return }
    if (Test-SharedProgress $HoProj.Slug) { Write-SpHandoffLines $HoProj $HoState $hoDir; return }

    $hoBest  = $null
    $hoStamp = ''
    $hoI     = $null
    foreach ($hoFile in @(Get-ChildItem -LiteralPath $hoDir -Filter '*.md' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc)) {
        $hoText = Get-Content -LiteralPath $hoFile.FullName -Raw -ErrorAction SilentlyContinue
        # An empty file reads back as nothing without throwing,
        # so the null-check comes before the match, not after.
        if ([string]::IsNullOrWhiteSpace($hoText)) { continue }
        # A file with no parseable stamp is ignored, which is what stops a hand-written
        # note being read as keel-written.
        #
        # [ \t\r]* and not [ \t]*: these files are written CRLF, and under (?m) the .NET
        # '$' anchors before the \n with the \r still unconsumed, so a class that omits
        # \r can never reach the anchor and status silently reports no handoff at all -
        # the file on disk and correct, and status printing nothing, with no error and no
        # exit code.
        if ($hoText -match '(?m)^State revision:[ \t]*(\S+)[ \t\r]*$') {
            # Compared as INSTANTS, never as text: a handoff written from keel 0.99.0 on carries
            # its stamp in UTC with a Z, an older one a bare local stamp, and as text the two
            # forms do not sort by time. A stamp that does not parse is ignored, as no stamp is.
            $hoFileI = Get-SpInstant $Matches[1]
            if ($null -eq $hoFileI) { continue }
            #
            # -ge, over an enumeration ordered by LastWriteTimeUtc, so an exact tie
            # resolves to the file written LAST. A tie is not an edge case here: the
            # handoff verb deliberately writes no state, so two handoffs written in one
            # session ALWAYS carry the identical stamp, and a revised -Next derives a new
            # slug and writes a SECOND file rather than replacing the first. Enumerating
            # by Name and comparing with -gt would let a tie fall to the alphabetically
            # first name, which is the newer file only by accident.
            if ($null -eq $hoI -or $hoFileI -ge $hoI) { $hoI = $hoFileI; $hoStamp = $Matches[1]; $hoBest = $hoFile }
        }
    }
    if ($null -eq $hoBest) { return }

    $hoRel = $hoBest.FullName
    if ($hoRel.StartsWith($HoProj.Root)) { $hoRel = $hoRel.Substring($HoProj.Root.Length).TrimStart('\', '/') }

    # Derived at read time and never stored: a stored staleness flag would be the second
    # authority this check exists to catch (charter P10, P11). STALE when the state's own
    # revision is another instant than the handoff's. A stale handoff's two lines are marked
    # actionable, so keel-session-start.ps1 forwards them; a current one's line is not. Both
    # stamps are shown in local time.
    $hoLiveRaw = Get-Prop $HoState 'updated' $null
    $hoLiveI = Get-SpInstant $hoLiveRaw
    $hoStale = ($null -eq $hoLiveI) -or ($hoLiveI -ne $hoI)
    Say -Act:$hoStale -Kind handoff-stale "  handoff: $hoRel"
    if ($hoStale) {
        Say -Act -Kind handoff-stale -More "           STALE - written at state revision $(Format-LocalStamp $hoStamp); state has since moved to $(Format-LocalStamp (Format-StateStamp $hoLiveRaw))."
    }
}

# A shared project's handoffs. Several people write them, from machines that may sit in different
# time zones, so the newest is chosen by INSTANT: as text, a later stamp from a zone behind this
# one sorts first. A stamp with no offset, from before the project shared its progress, is read as
# this machine's local time. The newest is named with its author, read from its Author: line; when
# this machine's person wrote a different newest one of their own, that is named too, since it is
# usually the one their next session continues. Each is STALE when the revision - the newest 'at'
# under progress/ - is a later instant than its stamp. As above, a stale handoff's lines are
# marked actionable and both stamps are shown in local time.
function Write-SpHandoffLines {
    param($HsProj, $HsState, [string]$HsDir)
    $hsLiveText = Format-StateStamp (Get-Prop $HsState 'updated' '')
    $hsLive = Get-SpInstant $hsLiveText
    $hsMe = Get-SpMe $HsProj.Slug
    $hsMeId = if ($null -ne $hsMe) { [string](Get-Prop $hsMe 'id' '') } else { '' }
    $hsBest = $null
    $hsMine = $null
    foreach ($hsFile in @(Get-ChildItem -LiteralPath $HsDir -Filter '*.md' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc)) {
        $hsText = Get-Content -LiteralPath $hsFile.FullName -Raw -ErrorAction SilentlyContinue
        if ([string]::IsNullOrWhiteSpace($hsText)) { continue }
        if ($hsText -notmatch '(?m)^State revision:[ \t]*(\S+)[ \t\r]*$') { continue }
        $hsStamp = $Matches[1]
        $hsI = Get-SpInstant $hsStamp
        if ($null -eq $hsI) { continue }
        $hsAName = ''
        $hsAId = ''
        if ($hsText -match '(?m)^Author:[ \t]*(.*?)[ \t]*\((p-[0-9a-f]{4})\)[ \t\r]*$') { $hsAName = $Matches[1]; $hsAId = $Matches[2] }
        $hsEntry = [pscustomobject]@{ File = $hsFile; Stamp = $hsStamp; I = $hsI; AName = $hsAName; AId = $hsAId }
        # -ge over files ordered by write time, so a tie goes to the file written last, as above.
        if ($null -eq $hsBest -or $hsI -ge $hsBest.I) { $hsBest = $hsEntry }
        if ($hsMeId -and $hsAId -ceq $hsMeId -and ($null -eq $hsMine -or $hsI -ge $hsMine.I)) { $hsMine = $hsEntry }
    }
    if ($null -eq $hsBest) { return }

    # The leading comma keeps each row a pair: @(@(a, b)) would flatten into two rows.
    $hsRows = @(, @('handoff', $hsBest))
    if ($null -ne $hsMine -and $hsMine.File.FullName -ne $hsBest.File.FullName) { $hsRows += , @('your last handoff', $hsMine) }
    foreach ($hsRow in $hsRows) {
        $hsE = $hsRow[1]
        $hsRel = $hsE.File.FullName
        if ($hsRel.StartsWith($HsProj.Root)) { $hsRel = $hsRel.Substring($HsProj.Root.Length).TrimStart('\', '/') }
        $hsBy = if ($hsE.AId) { "  (by $($hsE.AName), $($hsE.AId))" } else { '  (author not recorded)' }
        $hsStale = ($null -ne $hsLive -and $hsLive -gt $hsE.I)
        if ($hsRow[0] -eq 'handoff') { Say -Act:$hsStale -Kind handoff-stale "  handoff: $hsRel$hsBy" } else { Say -Act:$hsStale -Kind handoff-stale "  your last handoff: $hsRel" }
        if ($hsStale) {
            Say -Act -Kind handoff-stale -More "           STALE - written at state revision $(Format-LocalStamp $hsE.Stamp); state has since moved to $(Format-LocalStamp $hsLiveText)."
        }
    }
}

# gh can be installed at "C:\Program Files\GitHub CLI\gh.exe" without being on PATH.
# Resolving by PATH alone would then report it missing.
function Resolve-Gh {
    $cmd = Get-Command 'gh' -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($p in @(
        (Join-Path $env:ProgramFiles 'GitHub CLI\gh.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'GitHub CLI\gh.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\GitHub CLI\gh.exe')
    )) {
        if ($p -and (Test-Path -LiteralPath $p)) { return $p }
    }
    return $null
}

# ---------------------------------------------------------------------------
# THE OUTWARD-ACT GUARD.
#
# A fixture that overrides $env:USERPROFILE into the temp directory sandboxes
# STATE - $KeelHome is built from USERPROFILE at the top of this file, so state,
# signals and quarantine all move together - and sandboxes NOTHING ELSE. A remote
# slug derived from $PSScriptRoot would be the REAL checkout's, so a scratch-home run
# would reach the real keel repository. The destination is therefore
# $SignalsTargetFile, under $KeelHome, so a scratch home has none unless its fixture
# sets one, and with none nothing is sent. The guard stays: a fixture that DOES set a
# destination is still a sandboxed run. An AST parse of this whole file finds EIGHT
# process invocations across FIVE verbs that leave this machine - the six gh calls in
# signals-push (two: an issue, and a sighting's comment), adopt-signal, signals-relink (one
# read, in Read-RelinkIssue, that both its forms reach) and resolve-signal -CloseIssue (two of
# them), the gh repo view in Get-DestinationVisibility that signals-push and resolve-signal
# -CloseIssue both reach, and the git ls-remote in Get-UnpushedReading reached from 'status'. 'gh'
# never appears as a command name here, because Invoke-Native applies the call
# operator to a variable, so a name-based search cannot enumerate this surface.
#
# THE DETECTION RULE HAS ONE HOME (charter P10). This function is it; the eight
# call sites ask it and report what it says. A run is sandboxed when $KeelHome
# resolves inside $env:TEMP, compared as FULL paths, ordinal and
# case-insensitive. On a default Windows install TEMP is <USERPROFILE>\AppData\Local\Temp,
# so the real <USERPROFILE>\.keel resolves OUTSIDE TEMP and this returns $null for
# every ordinary session. The containment
# runs one way only - TEMP is inside USERPROFILE, never the reverse.
#
# THE OVERRIDE IS ONE VARIABLE WITH THREE STATES, not two variables (P12):
#   absent  - automatic; the containment test decides
#   allow   - outward acts permitted wherever the state home resolves
#   block   - outward acts refused wherever the state home resolves
# Any other value is treated as absent and SAID SO on stderr rather than guessed
# at. KEEL_OUTWARD is read and never written, so it needs none of the
# save-and-restore GIT_TERMINAL_PROMPT gets in Get-UnpushedReading.
#
# IT FAILS OPEN IF TEMP CANNOT BE RESOLVED, and that is deliberate but is the
# weakest point here, so it is stated rather than buried: with no readable TEMP
# there is no containment test to run, and refusing every outward act on a
# machine whose TEMP is unset would break ordinary use to defend a fixture.
# KEEL_OUTWARD=block is always available and is checked BEFORE this path.
#
# WHERE THE CALLS SIT, and it is easy to get backwards. Each gh site calls this
# AFTER Resolve-Gh and Get-SignalsDestination have both succeeded. Placed before
# them, the message could not truthfully say gh was found, and the guarded path
# would be indistinguishable - to a reader AND to a test - from the genuinely
# unresolvable one, which is exactly what a test asserting that message's absence
# needs in order to be able to fire at all.
#
# signals-push is the one site that goes further down, and for the opposite
# reason: its guard sits AFTER the preview branch's exit 0. A preview sends
# nothing; its one outward call, the visibility read, asks this function itself
# and fails open to 'could not tell'. This guard may change only WHY the outward
# half is skipped, never WHETHER the verb proceeds, so guarding at the pre-flight
# would flip a preview from proceed-at-0 to refuse-at-90.
#
# A GUARD INSIDE Invoke-Native IS REJECTED, on a measurement and not on taste:
# signals-push -Apply does not Fail 90 on a gh error, it prints 'gh exited <n>',
# continues the loop and exits 99 - so a guard there would change that verb's
# exit code AND put the words 'gh exited' in front of a reader when gh never
# ran, which is the same false statement the guard's own message is written to
# avoid, arriving by another route. A backstop there IN ADDITION to these seven is
# rejected under P13: a second enforcement mechanism for one rule, with no cited
# failure behind it. What would make it correct is a cited instance of a seventh
# outward call site being added to this wrapper without the guard.
function Test-OutwardBlocked {
    $owOverride = $env:KEEL_OUTWARD
    if (-not [string]::IsNullOrWhiteSpace($owOverride)) {
        $owTrimmed = $owOverride.Trim()
        if ($owTrimmed -eq 'allow') { return $null }
        if ($owTrimmed -eq 'block') { return "KEEL_OUTWARD is set to 'block'" }
        [Console]::Error.WriteLine("KEEL-STATE: KEEL_OUTWARD='$owTrimmed' is neither 'allow' nor 'block'; ignoring it and deciding automatically.")
    }

    if ([string]::IsNullOrWhiteSpace($env:TEMP)) { return $null }

    $owHome = ''
    $owTemp = ''
    try {
        $owHome = [System.IO.Path]::GetFullPath($KeelHome)
        $owTemp = [System.IO.Path]::GetFullPath($env:TEMP)
    }
    catch {
        return $null
    }

    $owTempTrim = $owTemp.TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    $owPrefix   = $owTempTrim + [System.IO.Path]::DirectorySeparatorChar
    if ($owHome.StartsWith($owPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        return "this run's state home resolves inside the temp directory, so it is treated as a sandboxed run"
    }
    return $null
}

# The message has one home too, for the same reason the rule does: five call
# sites wording the same refusal five ways is how four of them drift.
#
# THREE THINGS EVERY MESSAGE CARRIES, and each earns its place. The GUARD as the
# reason, in the first clause, because a guard that lies about its own
# reason trains the reader to distrust it. An explicit denial of the nearest
# WRONG cause, which is what $OwAssurance carries: a reader who has just been
# refused reaches for the nearest explanation, and at the gh sites that is 'gh is
# missing' while at site 5 it is 'the remote is down'. Both are false under the
# guard, and both have an existing string in this file that says them. And the
# LITERAL COMMAND that would have run, which is what makes the guard testable at
# all - the suite reads the message rather than watching the network.
#
# $OwAssurance differs by site and MUST: site 5 resolves neither gh nor a slug,
# so the gh sites' 'gh WAS found and a destination WAS chosen' would itself be a
# false claim there. That is the same principle pointed at a different
# false statement.
function Get-OutwardBlockedMessage {
    param([string]$OwReason, [string[]]$OwCommands, [string]$OwAssurance)

    $owList = @($OwCommands) -join ', then '
    return "Outward acts are blocked: $OwReason. $OwAssurance Would have run: $owList. Set KEEL_OUTWARD=allow to permit outward acts from this state home."
}

# WHERE A SIGNAL IS SENT (charter P26).
#
# The destination is ONLY what a person chose: -Repo on one call, or the value stored by
# 'signals-target'. Taken from the 'origin' of the checkout this wrapper sits in, it would,
# once keel is public, publish the project name, machine name and written detail of anyone
# who cloned it and pushed a report on the public repo. With neither there is no
# destination and nothing is sent. This function never runs git and never reads 'origin' -
# do not add a fallback here, it is exactly the plausible wrong implementation to avoid.
$NoDestinationText = 'No report destination is chosen, so nothing was sent. Choose one with: keel-state.ps1 signals-target -Repo owner/name (or pass -Repo owner/name on this call).'

# owner: 1-39 letters, digits or hyphens, not starting with a hyphen. name: letters, digits,
# '.', '_' or '-', and never '.' or '..' alone.
function Test-RepoSlug {
    param([string]$SlugText)
    if ([string]::IsNullOrWhiteSpace($SlugText)) { return $false }
    if ($SlugText -notmatch '^[A-Za-z0-9][A-Za-z0-9-]{0,38}/([A-Za-z0-9._-]{1,100})$') { return $false }
    $slugName = $Matches[1]
    if ($slugName -eq '.' -or $slugName -eq '..') { return $false }
    return $true
}

# '' for a missing, empty or unreadable file. Get-Content -Raw on a zero-byte file returns
# $null without throwing, and 'status' reads this every session, so a
# truncated file must read as no destination rather than crash the most-run verb.
function Read-SignalsTargetRaw {
    if (-not (Test-Path -LiteralPath $SignalsTargetFile -PathType Leaf)) { return '' }
    $stRaw = $null
    try { $stRaw = Get-Content -Raw -LiteralPath $SignalsTargetFile } catch { return '' }
    if ($null -eq $stRaw) { return '' }
    return ([string]$stRaw).Trim()
}

function Get-SignalsDestination {
    if (-not [string]::IsNullOrWhiteSpace($Repo)) { return $Repo.Trim() }
    $stValue = Read-SignalsTargetRaw
    if (Test-RepoSlug $stValue) { return $stValue }
    return $null
}

# Removes a temp file and CANNOT throw: the machine code is made through one, and a cleanup that
# threw would end a push over a file nobody needs. The outward payloads no longer use a temp file
# at all - they go to gh on standard input - so nothing a push sends is left in TEMP.
function Remove-KeelTempFile {
    param([string]$RtPath)
    try {
        if (Test-Path -LiteralPath $RtPath) { Remove-Item -LiteralPath $RtPath -Force -ErrorAction Stop }
    }
    catch {
        [Console]::Error.WriteLine("KEEL-STATE: could not remove temp file '$RtPath' ($($_.Exception.Message)). It is harmless; delete it by hand.")
    }
}

# THE ISSUE TITLE. The preview and -Apply build it the same way: a preview printing one title while
# -Apply sends another would show, as the last check before content leaves the machine, something
# the act does not produce. ONE builder, called by both branches, so they cannot diverge (P6, P10).
#
# A TITLE IS SHORT. It is '[signal:<kind>] <title>', the title given with 'signal -Title' when the
# record has one. A record with none gets one from its detail's FIRST SENTENCE - up to the first
# '.', '!' or '?' followed by a space or the end, or the first line break - with runs of
# whitespace collapsed; kept whole when it fits in $TitleTextMaxChars characters, and otherwise cut
# to the whole words that fit with '...' after them. The whole detail is always in the body.
# Titles used to be the whole detail cut at 240 characters, which read as a paragraph in every
# list of issues.
$TitleTextMaxChars  = 80
$TitleParamMaxChars = 100

function Get-DerivedTitle {
    param([string]$DtDetail)
    $dtLines = @(([string]$DtDetail).Trim() -split "`r?`n")
    $dtFirst = [string]$dtLines[0]
    if ($dtFirst -match '^(.*?[.!?])(?=\s|$)') { $dtFirst = $Matches[1] }
    $dtFirst = ($dtFirst -replace '\s+', ' ').Trim()
    if ($dtFirst -eq '') { $dtFirst = '(no detail)' }
    if ($dtFirst.Length -le $TitleTextMaxChars) { return $dtFirst }
    $dtRoom = $TitleTextMaxChars - 3
    $dtCut = $dtFirst.Substring(0, $dtRoom)
    if ($dtFirst[$dtRoom] -ne ' ') {
        $dtSpace = $dtCut.LastIndexOf(' ')
        if ($dtSpace -gt 0) { $dtCut = $dtCut.Substring(0, $dtSpace) }
    }
    return ($dtCut.TrimEnd() + '...')
}

function Format-IssueTitle {
    param($Sig)
    $itStored = ([string](Get-Prop $Sig 'title' '')).Trim()
    if ($itStored -ne '') { return "[signal:$($Sig.kind)] $itStored" }
    return "[signal:$($Sig.kind)] $(Get-DerivedTitle ([string]$Sig.detail))"
}

# THE OLD BUILDER, KEPT FOR ONE PURPOSE: comparing a record pushed before titles were short with the
# issue it made. Every issue published before then carries this title, and a record from then
# stores no 'issueTitle', so this is the only way to reproduce what it was published with. Never
# used to build a title that is sent.
$IssueTitleMaxChars = 240

function Format-IssueTitleLegacy {
    param($Sig)
    $t = "[signal:$($Sig.kind)] $($Sig.detail)"
    if ($t.Length -gt $IssueTitleMaxChars) { $t = $t.Substring(0, $IssueTitleMaxChars - 3) + '...' }
    return $t
}

# THE TITLE AN ISSUE WAS PUBLISHED WITH, for comparing a record with the issue it names. One
# reader, so 'signals-relink' and its attach form compare the same thing: the title a push stored
# ('issueTitle', written with the issue number); else the title an adopted record was adopted with
# ('origin.issueTitle', its one home); else the old builder's, for a record pushed before either
# was stored.
function Get-PublishedTitle {
    param($Sig)
    $ptStored = [string](Get-Prop $Sig 'issueTitle' '')
    if ($ptStored -ne '') { return $ptStored }
    $ptOrigin = [string](Get-Prop (Get-Prop $Sig 'origin' $null) 'issueTitle' '')
    if ($ptOrigin -ne '') { return $ptOrigin }
    return (Format-IssueTitleLegacy $Sig)
}

# THE ONE ISSUE READ signals-relink's two forms share: re-pointing moved records and attaching one
# issue to a record. One call site, so the outward surface the outward suite counts does not grow
# with the second form. It returns what it read, and the caller decides; it writes nothing.
function Read-RelinkIssue {
    param([string]$RiGh, [string]$RiRepo, $RiNum)
    $riView = Invoke-Native -Exe $RiGh -Arguments @('issue','view',"$RiNum",'--repo',$RiRepo,'--json','number,title,state,url')
    if ($riView.Code -ne 0) {
        $riWhy = ''
        foreach ($riLn in @($riView.Output)) { if (-not [string]::IsNullOrWhiteSpace([string]$riLn)) { $riWhy = ([string]$riLn).Trim(); break } }
        if ($riWhy.Length -gt 160) { $riWhy = $riWhy.Substring(0, 157) + '...' }
        return [pscustomobject]@{ Ok = $false; Found = ''; Note = "gh exited $($riView.Code): $riWhy" }
    }
    $riIssue = $null
    try { $riIssue = $riView.Text | ConvertFrom-Json } catch { $riIssue = $null }
    # An empty response parses to $null WITHOUT throwing.
    if ($null -eq $riIssue -or $null -eq (Get-Prop $riIssue 'title' $null)) {
        return [pscustomobject]@{ Ok = $false; Found = ''; Note = 'gh returned no readable title' }
    }
    return [pscustomobject]@{ Ok = $true; Found = (([string]$riIssue.title -replace '\s+', ' ').Trim()); Note = '' }
}

# The sightings a record holds, always as an array: ConvertFrom-Json unrolls a one-element array.
function Get-SightingList {
    param($SlSig)
    return @(Get-Prop $SlSig 'sightings' @())
}

# A sighting not yet posted to its signal's issue.
function Test-SightingPending {
    param($SpSight)
    return ($null -eq (Get-Prop $SpSight 'commentedAt' $null))
}

# A RECORD'S ISSUE IS ITS REPO AND ITS NUMBER. A number alone names a different issue on every
# repo, so a record read by number alone is read against whichever repo the call happens to use:
# adopt-signal refused an issue on one repo because a record held the same number on another, and
# resolve-signal -CloseIssue closed the number on the destination whatever repo the record's issue
# was on. The repo is read from the link the record already stores, so no second field holds the
# fact (charter P10). A record with an issue and no link of this shape is read as on the
# destination the call resolves - -Repo for that call, else the stored one - which is what every
# such record was read as before, so it behaves exactly as it did (charter P24).
function Get-IssueUrlRepo {
    param([string]$IuLink)
    if ([string]::IsNullOrWhiteSpace($IuLink)) { return $null }
    if ($IuLink.Trim() -match '^https://github\.com/([A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9._-]+)/issues/\d+/?$') { return $Matches[1] }
    return $null
}

function Get-SignalIssueRepo {
    param($IrSig, [string]$IrFallback)
    $irLinked = Get-IssueUrlRepo ([string](Get-Prop $IrSig 'issueUrl' ''))
    if ($null -ne $irLinked) { return $irLinked }
    return $IrFallback
}

# GitHub compares owner and repo names without regard to case.
function Test-SameRepo {
    param([string]$SrA, [string]$SrB)
    if ([string]::IsNullOrWhiteSpace($SrA) -or [string]::IsNullOrWhiteSpace($SrB)) { return $false }
    return [string]::Equals($SrA.Trim(), $SrB.Trim(), [System.StringComparison]::OrdinalIgnoreCase)
}

function Format-IssueLink {
    param([string]$IlRepo, $IlNumber)
    return "https://github.com/$IlRepo/issues/$IlNumber"
}

# THE MACHINE CODE. A published report names the machine that filed it by this code, never by its
# name: a machine's name is a private detail, and a report on a shared or public repo would publish
# it. Random rather than derived from the name, because a derived code can be confirmed by anyone
# who guesses the name. Made once, on first need, and the same on every report from this state home
# after that. The record keeps the real name locally, in its 'machine' field.
#
# MADE THROUGH A TEMP FILE AND A MOVE, so two first uses at once cannot leave two codes: a move onto
# a name that exists throws, and the loser reads the winner's file. A preview needs the code too, to
# show the exact body (charter P6), so a preview may create this file, and add a project's first code
# to project-codes.json for the same reason (THE PROJECT CODE, below), and writes nothing else.
#
# A FILE THAT DOES NOT HOLD A CODE IS REFUSED, NOT REPLACED. An empty, truncated or hand-edited file
# replaced in silence would change this machine's identity in published reports without anyone
# deciding it. The refusal names the file; deleting it makes a new code on the next push. An empty
# file reads as $null without throwing, which is why the read is null-checked.
#
# THE SAME CODE NAMES THIS MACHINE IN SHARED PROGRESS. In a project that shares its progress a
# person file lists machine codes and every progress file is stamped with the writer's code, so a
# write there makes the file on first need too (-ForShared). There a file that holds no code is
# refused with what deleting it means for shared progress: the next code is a new machine in every
# such project. Reading (Get-MachineCodeIfAny) never makes the file and never refuses.
function Get-MachineCodeShareText {
    return "'$MachineCodeFile' does not hold a machine code (m- and eight lowercase hex characters). In a project that shares its progress this machine is named by that code, so it is not replaced on its own: deleting the file makes a new code, and this machine is then a new machine in every such project, registered again there with 'join -As <person id>'. Nothing was written."
}

function Get-MachineCodeIfAny {
    # This machine's code, $null when there is no file, or 'BAD' when the file holds no code.
    # Creates nothing and refuses nothing.
    if (-not (Test-Path -LiteralPath $MachineCodeFile -PathType Leaf)) { return $null }
    $miRaw = $null
    try { $miRaw = Get-Content -Raw -LiteralPath $MachineCodeFile } catch { $miRaw = $null }
    $miText = ''
    if ($null -ne $miRaw) { $miText = ([string]$miRaw).Trim() }
    if ($miText -cnotmatch '^m-[0-9a-f]{8}$') { return 'BAD' }
    return $miText
}

function Get-MachineCode {
    param([switch]$ForShared)
    if (-not (Test-Path -LiteralPath $MachineCodeFile -PathType Leaf)) {
        $mcNew = 'm-' + [System.Guid]::NewGuid().ToString('N').Substring(0, 8)
        $mcTmp = Join-Path $KeelHome ('machine-code.' + [System.Guid]::NewGuid().ToString('N') + '.tmp')
        Write-TextNoBom $mcTmp $mcNew
        try { [System.IO.File]::Move($mcTmp, $MachineCodeFile) }
        catch { Remove-KeelTempFile $mcTmp }
    }
    $mcRaw = $null
    try { $mcRaw = Get-Content -Raw -LiteralPath $MachineCodeFile } catch { $mcRaw = $null }
    $mcText = ''
    if ($null -ne $mcRaw) { $mcText = ([string]$mcRaw).Trim() }
    if ($mcText -cnotmatch '^m-[0-9a-f]{8}$') {
        if ($ForShared) { Fail 96 (Get-MachineCodeShareText) }
        Fail 96 "'$MachineCodeFile' does not hold a machine code (m- and eight lowercase hex characters). Delete it and a new code is made on the next push. Nothing was sent."
    }
    return $mcText
}

# THE PROJECT CODE. A published report names the project it was filed from by this code unless the
# operator has allowed that project's name on this machine with 'signals-name -Project <name>
# -Allow'. A project's name is as private as a machine's: every project on a machine may sit on its
# private-names list, and one push sends every project's reports. Random rather than derived from
# the name, for the reason the machine code is; made on first need, kept per project, and the same
# on every report from this state home after that. The signal record keeps the name locally.
#
# ONE FILE UNDER THE STATE HOME, NEVER IN A PROJECT FOLDER. One push sends every project's reports,
# so a code kept in a project folder would be written from outside that project. And a project is
# known here by the name a signal record holds, which for an adopted record is free text, so no
# path is ever built from it: the names are entries in one file.
#
# READ AND WRITTEN ONLY UNDER ITS OWN WRITE LOCK, which is let go as soon as the read or the write
# is done. Under it, two previews at once cannot make two codes for one project, and no reader meets
# the file half written, since Write-Json writes in place. Let go at once, so a push that makes a code
# does not hold the store through its GitHub calls. signals-push -Apply holds the signal store's lock
# when it builds a body and takes this one second; signals-name takes this one alone; nothing takes
# them in the other order, and nothing takes this one while already holding it. A preview needs the
# code to show the exact body (charter P6), so a preview may write this file, and only to add a code.
#
# A FILE THAT DOES NOT HOLD THE STORE IS REFUSED, NOT REPLACED, as machine-code.txt is: replaced in
# silence it would change how published reports name a project without anyone deciding it.
function Get-ProjectCodeBadText {
    return "'$ProjectCodesFile' does not hold keel's project codes (a 'projects' list, each entry a project name and a code of proj- and eight lowercase hex characters). Published reports name each project by the code it holds, so it is not replaced on its own: deleting it makes a new code for each project at its next push or preview, and issues already published keep the old codes. Nothing was written or sent."
}

function Read-ProjectCodeStore {
    # The store's entries; nothing when there is no file. Called only under Enter-ProjectCodeLock.
    # The caller wraps the answer in @().
    if (-not (Test-Path -LiteralPath $ProjectCodesFile -PathType Leaf)) { return @() }
    $pcObj = $null
    try { $pcObj = Read-Json $ProjectCodesFile } catch { $pcObj = $null }
    # An empty file parses to $null without throwing.
    if ($null -eq $pcObj -or $null -eq $pcObj.PSObject.Properties['projects']) { Fail 96 (Get-ProjectCodeBadText) }
    $pcList = @($pcObj.projects)
    foreach ($pcEntry in $pcList) {
        if ($null -eq $pcEntry -or $null -eq $pcEntry.PSObject) { Fail 96 (Get-ProjectCodeBadText) }
        $pcName = [string](Get-Prop $pcEntry 'project' '')
        $pcCode = [string](Get-Prop $pcEntry 'code' '')
        if ([string]::IsNullOrWhiteSpace($pcName) -or $pcCode -cnotmatch $ProjectCodePattern) { Fail 96 (Get-ProjectCodeBadText) }
    }
    return $pcList
}

# A project's entry, by its name ignoring case, as the projects home compares folder names.
function Find-ProjectCodeEntry {
    param([object[]]$FpEntries, [string]$FpProject)
    foreach ($fpEntry in @($FpEntries)) {
        if ([string](Get-Prop $fpEntry 'project' '') -eq $FpProject) { return $fpEntry }
    }
    return $null
}

function New-ProjectCodeEntry {
    param([object[]]$NpEntries, [string]$NpProject)
    $npTaken = @(@($NpEntries) | ForEach-Object { [string](Get-Prop $_ 'code' '') })
    do { $npCode = 'proj-' + [System.Guid]::NewGuid().ToString('N').Substring(0, 8) } while ($npTaken -contains $npCode)
    return [pscustomobject]@{ project = $NpProject; code = $npCode; nameAllowed = $false; allowedAt = $null }
}

# Takes the store's lock and records what the file holds now, so the write that follows refuses at
# 89 rather than erase a write another command made meanwhile.
function Enter-ProjectCodeLock {
    Enter-WriteLock $ProjectCodesFile 'the project code store'
    Save-ReadSha $ProjectCodesFile
}

function Exit-ProjectCodeLock {
    $xpName = Get-WriteLockName $ProjectCodesFile
    if (-not $script:WriteLocks.ContainsKey($xpName)) { return }
    $xpMutex = $script:WriteLocks[$xpName]
    try { $xpMutex.ReleaseMutex() } catch { }
    $xpMutex.Dispose()
    $script:WriteLocks.Remove($xpName)
    $script:ReadShas.Remove((Get-FullPathKey $ProjectCodesFile))
}

function Save-ProjectCodeStore {
    param([object[]]$SvEntries)
    Write-GuardedJson $ProjectCodesFile ([pscustomobject]@{ projects = @($SvEntries) })
}

# What a published line names a project by: its name once allowed, else its code, made here on
# first need. One answer per name for the whole run, so one push names one project one way.
$script:ProjectShown = @{}
function Get-ProjectPublicName {
    param([string]$PpProject)
    if ([string]::IsNullOrWhiteSpace($PpProject) -or $PpProject -eq '?') { return '?' }
    $ppKey = $PpProject.ToLowerInvariant()
    if ($script:ProjectShown.ContainsKey($ppKey)) { return $script:ProjectShown[$ppKey] }
    Enter-ProjectCodeLock
    $ppAll = @(Read-ProjectCodeStore)
    $ppEntry = Find-ProjectCodeEntry $ppAll $PpProject
    if ($null -eq $ppEntry) {
        $ppEntry = New-ProjectCodeEntry $ppAll $PpProject
        Save-ProjectCodeStore (@($ppAll) + @($ppEntry))
    }
    Exit-ProjectCodeLock
    $ppShown = [string]$ppEntry.code
    if ([bool](Get-Prop $ppEntry 'nameAllowed' $false)) { $ppShown = $PpProject }
    $script:ProjectShown[$ppKey] = $ppShown
    return $ppShown
}

# WHAT A REPORT IS CHECKED FOR BEFORE IT LEAVES THE MACHINE. signals-push sends a record's title and
# body, and resolve-signal -CloseIssue a comment, to a GitHub repo. A record written on this machine
# can hold this machine's name, a user folder path or a name the operator keeps private, and once
# published it cannot be taken back. So the exact text a call would send is checked first for three
# things, and a finding holds the send until the operator clears it for that one signal.
#
# THE LIST IS SECTION 16'S, READ A SECOND TIME. %USERPROFILE%\.keel\private-names.txt is the
# per-machine list that section 16 of scripts/check-suite-docs.ps1 refuses in the product's own
# files, and its format has one home, that section's comment block. A shipped plugin cannot call a
# product script, so this reads the same file by the same rules, and the coupling is declared in
# both places. Section 16 searches file contents with git grep (-w -F for a 'word:' entry, -i -F for
# a plain one) and matches paths and commit messages with its Get-PnRegex; Get-PnMatcher below is
# that regex, which matches what both halves match. scripts/test-signal-judgement.ps1 (group
# PUBLISH) runs section 16 and this check over one fixture list and one text and compares the list
# lines each flags, so a change to one reader that the other does not follow fails there.
#
# AN ENTRY SECTION 16 CANNOT CHECK IS NOT CHECKED HERE EITHER, AND IT IS A FINDING. Section 16
# refuses an entry that is empty once 'word:' is stripped, holds a byte above 127, or holds a double
# quote, because it cannot pass it to git reliably, and that refusal stops every commit until the
# line is rewritten. Matching such an entry here would make the two readers disagree on it, so it is
# never matched, and it is a finding on every text, naming its list line, until the line is rewritten.
#
# A FINDING NEVER CARRIES THE TEXT IT FOUND. Command output is pasted into notes, issues and
# transcripts, which are the places this check protects. A finding names its category, the list
# line for a list entry, and where it is: the title, or a numbered line of the body or comment.
function Read-PrivateNameList {
    if ($script:PrivateNamesRead) { return $script:PrivateNameCache }
    $script:PrivateNamesRead = $true
    $rpEntries = @()
    if (-not (Test-Path -LiteralPath $PrivateNamesFile -PathType Leaf)) {
        $script:PrivateNamesMissing = $true
    }
    else {
        $rpRaw = @(Get-Content -LiteralPath $PrivateNamesFile -Encoding UTF8)
        for ($rpI = 0; $rpI -lt $rpRaw.Count; $rpI++) {
            $rpText = ([string]$rpRaw[$rpI]).Trim()
            if ($rpText -eq '' -or $rpText.StartsWith('#')) { continue }
            $rpWord = $false
            if ($rpText.StartsWith('word:')) { $rpWord = $true; $rpText = $rpText.Substring(5).Trim() }
            $rpUsable = ($rpText -ne '') -and ($rpText -notmatch '[^\x00-\x7F]') -and (-not $rpText.Contains('"'))
            $rpEntries += [pscustomobject]@{ Line = ($rpI + 1); Word = $rpWord; Text = $rpText; Usable = $rpUsable }
        }
    }
    $script:PrivateNameCache = $rpEntries
    return $rpEntries
}

# Section 16's two rules, as its Get-PnRegex builds them: a 'word:' entry matches as a whole word
# (letters, digits and underscore are word characters, as for git grep -w) and with case; a plain
# entry matches anywhere, in any case.
function Get-PnMatcher {
    param($PmEntry)
    $pmEsc = [regex]::Escape($PmEntry.Text)
    if ($PmEntry.Word) { return [regex]::new("(?<![A-Za-z0-9_])$pmEsc(?![A-Za-z0-9_])") }
    return [regex]::new($pmEsc, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
}

# A user folder path in any slash form: a drive letter, a colon and any run of slashes or
# backslashes - so the JSON-escaped double backslash too - or the /c/ form a POSIX shell prints,
# then Users as a whole word, in any case.
$UserPathPattern = '(?<![A-Za-z0-9_])(?:[A-Za-z]:[\\/]+|/[A-Za-z]/)Users(?![A-Za-z0-9_])'

$FindingListEntry  = 'a private-names entry'
$FindingUnreadable = 'a private-names entry this check cannot read'
$FindingMachine    = "this machine's name"
$FindingUserPath   = 'a user folder path'

# One finding per category and list line, with every place it occurs: the title is built from the
# same detail the body carries, so a detail counted once per place would count twice.
# -ObMore adds further named texts sent with the same signal - a sighting's comments - each one's
# lines named '<name> line <n>', so one signal's findings cover everything it sends in one call.
function Get-OutboundFindings {
    param([string]$ObTitle, [string]$ObBody, [string]$ObBodyName, [object[]]$ObMore = @())
    $obIc = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
    $obParts = @()
    if (-not [string]::IsNullOrEmpty($ObTitle)) { $obParts += [pscustomobject]@{ Place = 'title'; Text = $ObTitle } }
    $obTexts = @([pscustomobject]@{ Name = $ObBodyName; Text = [string]$ObBody })
    foreach ($obExtra in @($ObMore)) { if ($null -ne $obExtra) { $obTexts += $obExtra } }
    foreach ($obText in $obTexts) {
        if ($obText.Name -ne $ObBodyName -and [string]::IsNullOrEmpty([string]$obText.Text)) { continue }
        $obLines = @(([string]$obText.Text) -split "`n")
        for ($obI = 0; $obI -lt $obLines.Count; $obI++) {
            $obParts += [pscustomobject]@{ Place = "$($obText.Name) line $($obI + 1)"; Text = [string]$obLines[$obI] }
        }
    }
    $obChecks = @()
    foreach ($obEntry in @(Read-PrivateNameList)) {
        if ($obEntry.Usable) { $obChecks += [pscustomobject]@{ Category = $FindingListEntry; ListLine = $obEntry.Line; Rx = (Get-PnMatcher $obEntry) } }
        else { $obChecks += [pscustomobject]@{ Category = $FindingUnreadable; ListLine = $obEntry.Line; Rx = $null } }
    }
    if (-not [string]::IsNullOrWhiteSpace($env:COMPUTERNAME)) {
        $obName = [regex]::Escape($env:COMPUTERNAME.Trim())
        $obChecks += [pscustomobject]@{ Category = $FindingMachine; ListLine = 0; Rx = [regex]::new("(?<![A-Za-z0-9_])$obName(?![A-Za-z0-9_])", $obIc) }
    }
    $obChecks += [pscustomobject]@{ Category = $FindingUserPath; ListLine = 0; Rx = [regex]::new($UserPathPattern, $obIc) }
    $obFound = @()
    foreach ($obCheck in $obChecks) {
        $obPlaces = @()
        if ($null -eq $obCheck.Rx) { $obPlaces = @('every text, until that list line is rewritten') }
        else {
            foreach ($obPart in $obParts) { if ($obCheck.Rx.IsMatch($obPart.Text)) { $obPlaces += $obPart.Place } }
        }
        if ($obPlaces.Count -gt 0) { $obFound += [pscustomobject]@{ Category = $obCheck.Category; ListLine = $obCheck.ListLine; Places = $obPlaces } }
    }
    return $obFound
}

# Prints a text's findings and returns nothing: a function that both printed and returned a value
# would hand its caller every printed line as well.
function Write-OutboundFindings {
    param([string]$WfId, $WfFindings, [bool]$WfCleared, [string]$WfHeld)
    $wfAll = @($WfFindings)
    if ($wfAll.Count -eq 0) { Write-Output 'FINDINGS: 0'; return }
    $wfState = "HELD - $WfHeld"
    if ($WfCleared) { $wfState = 'cleared by -Clearance on this call' }
    Write-Output "FINDINGS: $($wfAll.Count) - $wfState"
    foreach ($wfF in $wfAll) {
        $wfWhat = $wfF.Category
        if ($wfF.ListLine -gt 0) { $wfWhat += ", list line $($wfF.ListLine)" }
        Write-Output ("  $WfId  $($wfWhat): " + (@($wfF.Places) -join ', '))
    }
}

function Write-ListCheckLine {
    $null = Read-PrivateNameList
    if ($script:PrivateNamesMissing) {
        Say "private names: NOT CHECKED - no list at %USERPROFILE%\.keel\private-names.txt; this machine's name and user folder paths are still checked."
    }
}

# WHETHER THE DESTINATION IS PUBLIC, said before anything is sent. ONE call, here, for both routes
# that publish text, so the outward surface grows by one, which scripts/test-outward-guard.ps1
# counts. The answer INFORMS AND NEVER DECIDES: a finding holds on a private repo too, because
# private repos get shared and made public. It honours the outward guard and FAILS OPEN, as status's
# remote reading does: under the guard, on a gh error, or on any answer but PUBLIC or PRIVATE it says
# 'could not tell' and the verb goes on exactly as it would have. GitHub answers a repo the caller
# cannot see as one that does not exist, so a failed read cannot say which of the two it was.
function Get-DestinationVisibility {
    param([string]$DvGh, [string]$DvRepo)
    $dvBlocked = Test-OutwardBlocked
    if ($null -ne $dvBlocked) { return [pscustomobject]@{ Word = 'could not tell'; Why = "the read was not made: $dvBlocked" } }
    $dvRes = Invoke-Native -Exe $DvGh -Arguments @('repo', 'view', $DvRepo, '--json', 'visibility', '--jq', '.visibility')
    if ($dvRes.Code -ne 0) { return [pscustomobject]@{ Word = 'could not tell'; Why = "gh exited $($dvRes.Code)" } }
    $dvAnswer = ''
    foreach ($dvLn in @($dvRes.Output)) { if (-not [string]::IsNullOrWhiteSpace($dvLn)) { $dvAnswer = $dvLn.Trim(); break } }
    if ($dvAnswer -ceq 'PUBLIC') { return [pscustomobject]@{ Word = 'public'; Why = '' } }
    if ($dvAnswer -ceq 'PRIVATE') { return [pscustomobject]@{ Word = 'private'; Why = '' } }
    $dvShown = 'an answer that is neither PUBLIC nor PRIVATE'
    if ($dvAnswer -cmatch '^[A-Z]{1,20}$') { $dvShown = "GitHub answered $dvAnswer" }
    return [pscustomobject]@{ Word = 'could not tell'; Why = $dvShown }
}

function Write-VisibilityLine {
    param([string]$VlGh, [string]$VlRepo)
    $vlVis = Get-DestinationVisibility -DvGh $VlGh -DvRepo $VlRepo
    $vlTail = ''
    if ($vlVis.Why -ne '') { $vlTail = " - $($vlVis.Why)" }
    Say "Destination visibility: $($vlVis.Word) ($VlRepo)$vlTail. It informs and never decides: a finding holds on a private repo too."
}

function Format-IssueBody {
    param($Sig)
    $lines = @()
    $lines += "**Signal $($Sig.id)** filed from project ``$(Get-ProjectPublicName ([string](Get-Prop $Sig 'project' '')))``, phase ``$($Sig.phase)``."
    $lines += ''
    $lines += "| | |"
    $lines += "|---|---|"
    $lines += "| Kind | ``$($Sig.kind)`` |"
    # Published in UTC with a Z, whatever form the record keeps, so a report carries no zone.
    $lines += "| Filed | $(ConvertTo-UtcStamp $Sig.created) |"
    $lines += "| Machine | $(Get-MachineCode) |"
    # Two versions, each labelled: the release, and the keel-workflow plugin that wrote the record. A
    # record filed before releases were recorded has only the plugin's number, and shows it as that.
    $lines += "| keel release | $(Get-Prop $Sig 'release' 'not recorded') |"
    $lines += "| keel-workflow plugin | $(Get-Prop $Sig 'keelVersion' 'unknown') |"
    $lines += "| Evidence mode | $(Get-Prop $Sig 'evidenceMode' 'literal') |"
    $lines += ''
    $lines += '### What happened'
    $lines += ''
    $lines += $Sig.detail
    $lines += ''
    $lines += '### Evidence'
    $lines += ''
    $lines += '```'
    $lines += $Sig.evidence
    $lines += '```'
    $lines += ''
    $lines += '---'
    $lines += ''
    $lines += 'Filed by `keel-state.ps1`. A signal is a REPORT, not a change (charter P25): promotion is'
    $lines += 'decided in keel with the other projects in view. `unsafe` and `refusal` act at n=1;'
    $lines += '`gap` and `friction` wait for a second project or an argued exception.'
    return ($lines -join "`n")
}

# A SIGHTING'S COMMENT, in the issue body's layout, so a triager reads it the same way. It is posted
# on the signal's own issue by signals-push and checked first exactly as a report body is.
function Format-SightingComment {
    param($Sig, $ScSight)
    $scLines = @()
    $scLines += "**Signal $($Sig.id) seen again**, from project ``$(Get-ProjectPublicName ([string](Get-Prop $ScSight 'project' '?')))``, phase ``$(Get-Prop $ScSight 'phase' '?')``."
    $scLines += ''
    $scLines += "| | |"
    $scLines += "|---|---|"
    $scLines += "| Kind | ``$($Sig.kind)`` |"
    $scLines += "| Seen | $(ConvertTo-UtcStamp (Get-Prop $ScSight 'at' '?')) |"
    $scLines += "| Machine | $(Get-MachineCode) |"
    $scLines += "| keel release | $(Get-Prop $ScSight 'release' 'not recorded') |"
    $scLines += "| keel-workflow plugin | $(Get-Prop $ScSight 'keelVersion' 'unknown') |"
    $scLines += "| Evidence mode | $(Get-Prop $ScSight 'evidenceMode' 'literal') |"
    $scLines += ''
    $scLines += '### What happened'
    $scLines += ''
    $scLines += [string](Get-Prop $ScSight 'detail' '')
    $scLines += ''
    $scLines += '### Evidence'
    $scLines += ''
    $scLines += '```'
    $scLines += [string](Get-Prop $ScSight 'evidence' '')
    $scLines += '```'
    $scLines += ''
    $scLines += '---'
    $scLines += ''
    $scLines += 'Recorded by `keel-state.ps1 signal -Id` as a further sighting of this open signal, and posted by'
    $scLines += '`signals-push`. It is evidence for the report above, not a second report.'
    return ($scLines -join "`n")
}

function Next-SignalId {
    Ensure-Dir $SignalsHome | Out-Null
    $n = 0
    foreach ($f in @(Get-ChildItem -LiteralPath $SignalsHome -Filter 'S*.json' -File -ErrorAction SilentlyContinue)) {
        if ($f.BaseName -match '^S(\d+)$') { $v = [int]$Matches[1]; if ($v -gt $n) { $n = $v } }
    }
    return ('S{0:D4}' -f ($n + 1))
}

# A new signal takes its id by MOVING a fully written record onto S<n>.json. A move onto a name
# that exists throws and leaves that file alone, so two filings at once cannot take one id, and
# no reader ever sees an empty or half-written signal file. The temporary name does not match
# S*.json. The record holds its own id and later writers build its path from that field, so the
# id is set again on every try. Returns the id taken.
function Save-NewSignal {
    param($SigObj)
    Ensure-Dir $SignalsHome | Out-Null
    for ($nsTry = 0; $nsTry -lt 50; $nsTry++) {
        $nsId = Next-SignalId
        Set-Prop $SigObj 'id' $nsId
        $nsTmp = Join-Path $SignalsHome ('.new-' + [guid]::NewGuid().ToString('N') + '.tmp')
        Write-Json $nsTmp $SigObj
        try {
            [System.IO.File]::Move($nsTmp, (Join-Path $SignalsHome "$nsId.json"))
            $script:WrittenList.Add("$nsId.json")
            return $nsId
        }
        catch [System.IO.IOException] {
            Remove-Item -LiteralPath $nsTmp -Force -ErrorAction SilentlyContinue
        }
    }
    Fail 89 "Fifty signal ids in a row were taken by other filings while this one was being written. $(Get-WrittenNote) Re-run the command."
}

# ------------------------------------------------------------------- items --
# Work one project sends another on this machine. A session writes only in the project it works in,
# so a follow-up that belongs to another project is SENT: 'send' writes one record to the item store,
# never into the receiving project's folder or state, the receiving project's 'status' shows it until
# 'answer-item' accepts it into a plan item there or declines it with a reason, and 'items' shows
# both directions with their answers. One home per item (charter P10); the signal store's layout
# and lock, so no new mechanism (P12).

# WHICH PROJECTS THIS MACHINE KNOWS, the one rule 'list' and 'send' share: a folder of the projects
# home holding state.json, or, for a project that shares its progress, the newest state.json.shared-*
# that share-progress left, kept only if it parses. A clone of a shared project that never exported
# from this machine has no such file: nothing here records it, so it is not known. Returns
# { Shared; State } or $null.
function Read-KnownProject {
    param([string]$KpDir)
    $kpSp = Join-Path $KpDir 'state.json'
    if (Test-Path -LiteralPath $kpSp) {
        return [pscustomobject]@{ Shared = $false; State = (Read-Json $kpSp) }
    }
    $kpShared = @(Get-ChildItem -LiteralPath $KpDir -Filter 'state.json.shared-*' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc)
    if ($kpShared.Count -eq 0) { return $null }
    $kpState = $null
    try { $kpState = Read-Json $kpShared[$kpShared.Count - 1].FullName } catch { $kpState = $null }
    if ($null -eq $kpState) { return $null }
    return [pscustomobject]@{ Shared = $true; State = $kpState }
}

# The projects-home folder whose name equals $KnName, ignoring case, if it is a known project; else
# $null. Each folder's name is compared with the argument, so no path is ever built from it and a
# name holding a separator or '..' matches nothing.
function Get-KnownProjectName {
    param([string]$KnName)
    if (-not (Test-Path -LiteralPath $ProjectsHome)) { return $null }
    foreach ($knDir in @(Get-ChildItem -LiteralPath $ProjectsHome -Directory -ErrorAction SilentlyContinue)) {
        if ($knDir.Name -ne $KnName) { continue }
        if ($null -ne (Read-KnownProject $knDir.FullName)) { return $knDir.Name }
    }
    return $null
}

# Every item in the store, sorted by id. A file that does not parse is skipped here, so a damaged
# record cannot take out 'status'; 'items -Id' and 'answer-item' name it.
function Get-Items {
    if (-not (Test-Path -LiteralPath $ItemsHome)) { return @() }
    $giOut = @()
    foreach ($giFile in @(Get-ChildItem -LiteralPath $ItemsHome -Filter 'I*.json' -File -ErrorAction SilentlyContinue)) {
        if ($giFile.BaseName -notmatch '^I\d{4}$') { continue }
        $giItem = $null
        try { $giItem = Read-Json $giFile.FullName } catch { $giItem = $null }
        if ($null -eq $giItem) { continue }
        $giOut += $giItem
    }
    return @($giOut | Sort-Object -Property id)
}

# One more than the highest id present. Called only under the item store's lock, so two sends cannot
# take one id.
function Next-ItemId {
    $niMax = 0
    if (Test-Path -LiteralPath $ItemsHome) {
        foreach ($niFile in @(Get-ChildItem -LiteralPath $ItemsHome -Filter 'I*.json' -File -ErrorAction SilentlyContinue)) {
            if ($niFile.BaseName -match '^I(\d{4})$') { $niVal = [int]$Matches[1]; if ($niVal -gt $niMax) { $niMax = $niVal } }
        }
    }
    return ('I{0:D4}' -f ($niMax + 1))
}

# One item file, read for 'items -Id' and 'answer-item': absent is 94, unparseable 96.
function Read-ItemOrFail {
    param([string]$RiId)
    $riPath = Join-Path $ItemsHome "$RiId.json"
    if (-not (Test-Path -LiteralPath $riPath)) { Fail 94 "Item '$RiId' does not exist on this machine. 'keel-state.ps1 items' lists the items sent from or to this project. Nothing was written." }
    $riItem = $null
    try { $riItem = Read-Json $riPath } catch { $riItem = $null }
    if ($null -eq $riItem) { Fail 96 "Item '$RiId' did not parse to an object. The file at '$riPath' is empty, truncated or not JSON. Nothing was written." }
    return $riItem
}

function Get-ListQuarantine {
    # For 'list -Json': whether a project's keel.json turns quarantine on; $null when the root is
    # missing or the file cannot be read.
    param([string]$LqRoot, [bool]$LqMissing)
    if ($LqMissing) { return $null }
    $lqFile = Join-Path $LqRoot 'keel.json'
    try {
        if (-not (Test-Path -LiteralPath $lqFile -PathType Leaf)) { return $null }
        $lqCfg = Read-Json $lqFile
    } catch { return $null }
    if ($null -eq $lqCfg) { return $null }
    return [bool](Get-Prop $lqCfg 'quarantine' $false)
}

function Get-PhaseReasons {
    # For 'status -Report': each unfinished phase, in table order, with whether it is the item named
    # next and, if it is not, every reason from a closed list, each naming the ids it rests on:
    # concluded, another-person, no-run-order, waiting, phase-need, workstream-need, replan-hold,
    # merge-clash, unplaced, tie, then lower-first (something else comes first) and, last,
    # unexplained, a fallback no fixture produces. Read from the tables 'status' built to choose next,
    # so nothing here chooses next; the suites compare the two.
    param($PhrCtx)
    $phrOut = New-Object System.Collections.ArrayList
    $phrNextId = ''
    if ($null -ne $PhrCtx.Next -and [string]$PhrCtx.Next.kind -eq 'phase') { $phrNextId = [string]$PhrCtx.Next.id }
    $phrTied = @(@($PhrCtx.Tied) | Where-Object { $null -ne $_ } | ForEach-Object { [string]$_.id })
    $phrOrphans = @($PhrCtx.Orphans)
    $phrUnplaced = @()
    if ($null -ne $PhrCtx.Seq) { $phrUnplaced = @($PhrCtx.Seq.Unplaced) }
    foreach ($phrP in @(@($PhrCtx.Pending) | Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)) {
        $phrId = [string]$phrP.id
        $phrWs = [string](Get-Prop $phrP 'ws' '')
        $phrR = New-Object System.Collections.ArrayList
        $phrIsNext = ($phrNextId -ne '') -and ($phrId -ceq $phrNextId)
        if (-not $phrIsNext) {
            if ($PhrCtx.Concluded) { [void]$phrR.Add([ordered]@{ kind = 'concluded'; ids = @() }) }
            if ($PhrCtx.Mine -and [string](Get-Prop $phrP 'owner' '') -cne [string]$PhrCtx.MeId) {
                [void]$phrR.Add([ordered]@{ kind = 'another-person'; ids = @() })
            }
            if ((Get-Prop $phrP 'runOrder' -1) -lt 0 -and (-not $PhrCtx.Ordered -or $null -eq (Get-OrderValue $phrP))) {
                [void]$phrR.Add([ordered]@{ kind = 'no-run-order'; ids = @() })
            }
            if ([string](Get-Prop $phrP 'stage' '') -eq 'waiting') { [void]$phrR.Add([ordered]@{ kind = 'waiting'; ids = @() }) }
            if ($PhrCtx.Held.ContainsKey($phrId)) {
                [void]$phrR.Add([ordered]@{ kind = 'phase-need'; ids = @($PhrCtx.Held[$phrId] | ForEach-Object { [string](Get-Prop $_.Need 'id' '') }) })
            }
            if ($PhrCtx.WsHeld.ContainsKey($phrWs)) {
                [void]$phrR.Add([ordered]@{ kind = 'workstream-need'; ids = @(@($phrWs) + @($PhrCtx.WsHeld[$phrWs] | ForEach-Object { [string](Get-Prop $_.Need 'id' '') })) })
            }
            if ($PhrCtx.RpHeld.ContainsKey($phrId)) { [void]$phrR.Add([ordered]@{ kind = 'replan-hold'; ids = @([string]$PhrCtx.RpHeld[$phrId]) }) }
            elseif ($PhrCtx.RpLater.ContainsKey($phrId)) { [void]$phrR.Add([ordered]@{ kind = 'replan-hold'; ids = @([string]$PhrCtx.RpLater[$phrId]) }) }
            if ($null -ne $PhrCtx.Merge) {
                if ($PhrCtx.Merge.Clash.ContainsKey($phrId)) {
                    [void]$phrR.Add([ordered]@{ kind = 'merge-clash'; ids = @(@($PhrCtx.Merge.Clash[$phrId].Others) | ForEach-Object { [string]$_ }) })
                }
                elseif ($PhrCtx.Ordered -and $PhrCtx.Merge.OrderClash.ContainsKey($phrId)) {
                    [void]$phrR.Add([ordered]@{ kind = 'merge-clash'; ids = @($phrId) })
                }
                elseif ($PhrCtx.Ordered -and $PhrCtx.Merge.OrderClash.ContainsKey($phrWs)) {
                    [void]$phrR.Add([ordered]@{ kind = 'merge-clash'; ids = @($phrWs) })
                }
            }
            if ($PhrCtx.Ordered -and $null -eq (Get-OrderValue $phrP) -and (($phrUnplaced -ccontains $phrWs) -or ($phrOrphans -ccontains $phrId))) {
                [void]$phrR.Add([ordered]@{ kind = 'unplaced'; ids = @($phrWs) })
            }
            if (-not $PhrCtx.Ordered -and $phrTied.Count -gt 1 -and ($phrTied -ccontains $phrId)) {
                [void]$phrR.Add([ordered]@{ kind = 'tie'; ids = @($phrTied | Where-Object { $_ -cne $phrId }) })
            }
            if ($phrR.Count -eq 0) {
                if ($null -ne $PhrCtx.Next) { [void]$phrR.Add([ordered]@{ kind = 'lower-first'; ids = @([string]$PhrCtx.Next.id) }) }
                elseif ($PhrCtx.ClashFirst) { [void]$phrR.Add([ordered]@{ kind = 'lower-first'; ids = @([string]$PhrCtx.ClashFirst) }) }
                elseif ($phrTied.Count -gt 1) { [void]$phrR.Add([ordered]@{ kind = 'lower-first'; ids = @($phrTied) }) }
                else { [void]$phrR.Add([ordered]@{ kind = 'unexplained'; ids = @() }) }
            }
        }
        [void]$phrOut.Add([ordered]@{
            id = $phrId; ws = $phrWs; stage = [string](Get-Prop $phrP 'stage' ''); owner = [string](Get-Prop $phrP 'owner' '')
            next = $phrIsNext; reasons = @($phrR.ToArray()); folder = (Get-PhaseDir $PhrCtx.Slug $phrId)
        })
    }
    return @($phrOut.ToArray())
}

function Write-StatusReport {
    # 'status -Report': one JSON document and nothing else. The actionable entries are the lines
    # 'status -Actionable' prints, in its order, each under its kind with the ids its text names;
    # 'state' is the text 'status -Json' prints, taken before anything was computed, set in whole.
    # 'me' is the person this machine is, in a project that shares its progress, as 'status' finds
    # it (Get-SpMe), or null; 'people' is every person file's id and name there, and empty in a
    # project that keeps its progress on one machine. No machine code is carried.
    param($WsrProj, $WsrState, [string]$WsrStateJson, [bool]$WsrShared, $WsrNext, $WsrOthers, $WsrUnowned, $WsrUnfinished, $WsrMe = $null)
    $wsrEntries = New-Object System.Collections.ArrayList
    foreach ($wsrE in $script:RptEntries) {
        $wsrLines = @($wsrE.lines.ToArray() | ForEach-Object { [string]$_ })
        [void]$wsrEntries.Add([ordered]@{ kind = [string]$wsrE.kind; ids = @(Get-PlanIds ($wsrLines -join "`n")); lines = $wsrLines })
    }
    $wsrNextLine = $null
    foreach ($wsrL in @(@($script:RptLines.ToArray()) + @($script:RptEntries.ToArray() | ForEach-Object { $_.lines.ToArray() }))) {
        if ([string]$wsrL -like '  next: *') { $wsrNextLine = [string]$wsrL; break }
    }
    $wsrSlug = $WsrProj.Slug
    $wsrChange = if ($WsrShared) { Get-ProgressDir $wsrSlug } else { Get-StatePath $wsrSlug }
    $wsrFolders = [ordered]@{}
    foreach ($wsrP in @(Get-Phases $WsrState)) { $wsrFolders[[string]$wsrP.id] = (Get-PhaseDir $wsrSlug ([string]$wsrP.id)) }
    $wsrMeOut = $null
    $wsrPeople = New-Object System.Collections.ArrayList
    if ($WsrShared) {
        if ($null -ne $WsrMe) { $wsrMeOut = [ordered]@{ id = [string](Get-Prop $WsrMe 'id' ''); name = [string](Get-Prop $WsrMe 'name' '') } }
        foreach ($wsrPe in @($script:SpCtx[$wsrSlug].People | Sort-Object -Property id)) {
            [void]$wsrPeople.Add([ordered]@{ id = [string](Get-Prop $wsrPe 'id' ''); name = [string](Get-Prop $wsrPe 'name' '') })
        }
    }
    $wsrObj = [ordered]@{
        report     = 1
        project    = [string](Get-Prop $WsrState 'project' '')
        root       = [string]$WsrProj.Root
        shared     = $WsrShared
        changePath = [string]$wsrChange
        remote     = [ordered]@{ asked = [bool]$script:RptRemote; read = [bool]$script:RptRemoteRead }
        actionable = @($wsrEntries.ToArray())
        next       = $WsrNext
        nextLine   = $wsrNextLine
        others     = @($WsrOthers)
        unowned    = @($WsrUnowned)
        me         = $wsrMeOut
        people     = @($wsrPeople.ToArray())
        unfinished = @($WsrUnfinished)
        folders    = $wsrFolders
    }
    $wsrJson = [string](ConvertTo-Json -InputObject $wsrObj -Depth 8)
    $wsrCut = $wsrJson.LastIndexOf('}')
    Write-Output ($wsrJson.Substring(0, $wsrCut).TrimEnd() + ",`r`n    `"state`":  " + $WsrStateJson + "`r`n}")
}

# status's two item blocks for one project, each printed only when non-zero (charter P16). An item is
# not yet answered while its state is SENT.
function Write-ItemLines {
    param([string]$IlSlug)
    $ilAll = @(Get-Items)
    if ($ilAll.Count -eq 0) { return }
    $ilIn  = @($ilAll | Where-Object { [string](Get-Prop $_ 'state' '') -eq 'SENT' -and [string](Get-Prop $_ 'to' '') -eq $IlSlug })
    $ilOut = @($ilAll | Where-Object { [string](Get-Prop $_ 'state' '') -eq 'SENT' -and [string](Get-Prop $_ 'from' '') -eq $IlSlug })
    if ($ilIn.Count -gt 0) {
        Say -Act -Kind items-received "  $($ilIn.Count) item(s) received and not yet answered:"
        foreach ($ilItem in $ilIn) { Say -Act -Kind items-received -More "    $($ilItem.id) from $(Get-Prop $ilItem 'from' '?'): $(Get-Prop $ilItem 'title' '')" }
        Say -Act -Kind items-received -More '    Read: keel-state.ps1 items -Id <id>'
    }
    if ($ilOut.Count -gt 0) {
        Say "  $($ilOut.Count) item(s) sent and not yet answered:"
        foreach ($ilItem in $ilOut) { Say "    $($ilItem.id) to $(Get-Prop $ilItem 'to' '?'): $(Get-Prop $ilItem 'title' '')" }
    }
}

# ===================================================================== main ==

if ([string]::IsNullOrWhiteSpace($Command)) {
    Write-Output "keel-state.ps1 - the only writer of keel project state."
    Write-Output ""
    Write-Output "  Project:    init-project  resolve  status  tree  list  goal-coverage"
    Write-Output "              ack-keel-version  handoff  share-progress  join  conclude-project"
    Write-Output "  Repos:      add-repo  repos"
    Write-Output "  Structure:  add-goal  set-goal-status  revise-goal  add-epic  add-workstream  add-phase"
    Write-Output "              revise-epic  revise-workstream  revise-phase  order"
    Write-Output "  Execution:  set-stage  set-waiting  clear-waiting  record-verdict"
    Write-Output "              new-iteration  lift-cap  note-friction  open-question  abandon  hand-over"
    Write-Output "              close  dispatch-open  dispatch-close"
    Write-Output "  Signals:    signal  signals  signals-target  signals-name  signals-push  adopt-signal"
    Write-Output "              judge-signal  resolve-signal  signals-relink"
    Write-Output "  Items:      send  answer-item  items"
    Write-Output ""
    Write-Output "  'conclude-project -Detail <why>' records that the project is over; -Reopen -Detail <why> sets it"
    Write-Output "  active again. While it is concluded, status opens with a CONCLUDED line and names no next item,"
    Write-Output "  overdue phase or due review, and list marks its row [concluded]. No other verb is refused."
    Write-Output "  'status -Actionable' prints only the lines that ask for something to be done, and nothing on a"
    Write-Output "  project with none; the session-start hook forwards what it prints. In a linked git worktree,"
    Write-Output "  the project is the main checkout's, named by its folder; resolve and status say so."
    Write-Output "  'status -Json' prints the project's stored state as JSON."
    Write-Output "  'status -Report [-Remote]' prints the status as one JSON document and nothing else: each"
    Write-Output "  actionable line as an entry with its kind and ids, next, others, unowned, who this machine is"
    Write-Output "  and every person (in a project that shares its progress), each unfinished phase with the"
    Write-Output "  reasons it is or is not next, each phase's folder, and the stored state. It reads the remote"
    Write-Output "  only with -Remote. 'list -Json' prints the projects list as JSON."
    Write-Output "  Stamps: new ones carry the local offset; those written into a committed file, and the times a"
    Write-Output "  report publishes, are in UTC with a Z. They are compared as instants and shown in local time."
    Write-Output "  'revise-phase -Correction' appends a dated note to a DELIVERED phase; its scope stays."
    Write-Output "  'revise-phase -Repos <names|none>' replaces the repos a phase declares; none clears them, as"
    Write-Output "  -Needs none does, unless the project declares a repo named none, which it then names."
    Write-Output "  'signals-name' lists how a published report names each project: by a code kept on this"
    Write-Output "  machine, or by name once 'signals-name -Project <name> -Allow' allows it; -Clear withdraws it."
    Write-Output "  'revise-goal -Id G<n> -Text <new wording> -Detail <why>' rewords a goal and keeps the wording"
    Write-Output "  it replaces on the goal, with the reason and the date; tree marks the goal '(reworded <date>)'."
    Write-Output "  'add-phase -Needs <ids>' and 'revise-phase -Needs <ids|none>' declare the phases (W4.2) or"
    Write-Output "  workstreams (W4) a phase needs delivered first; status names it next only once they are."
    Write-Output "  'add-workstream -Needs <ids>' and 'revise-workstream -Needs <ids|none>' declare the work a whole"
    Write-Output "  workstream needs first; until it is delivered none of its phases is named next, in any project."
    Write-Output "  'abandon -Ws' records a workstream that never ran, with a reason. It is one-way."
    Write-Output "  'add-phase -Kind plan|replan' registers a planning phase (default deliver). Kind plan in a"
    Write-Output "  delivery workstream is W<n>.0, the phase that plans it. While a re-plan is open, every other"
    Write-Output "  unfinished phase of its workstream is held where it is, in any project, and status names the"
    Write-Output "  re-plan; once it is delivered they are named again at the stages they were at."
    Write-Output "  'add-workstream -Kind planning' makes a workstream whose phases plan other work: it declares"
    Write-Output "  no goal (exit 98 with -Goals) and holds only planning phases. In an ordered project, and for"
    Write-Output "  the first workstream of a project holding none, add-workstream places the new one and creates"
    Write-Output "  its planning phase W<n>.0; -Express creates none. 'revise-phase -Kind' and 'revise-workstream"
    Write-Output "  -Kind' set an unfinished item's kind under the same rules."
    Write-Output ""
    Write-Output "  'order' prints the order between workstreams. 'order -Set <ids in order>' places workstreams"
    Write-Output "  and phases; it must list every unfinished item already placed (exit 90 otherwise). 'order -Id"
    Write-Output "  <id> -Before <id>' (or -After <id>, -First, -Last) moves one, rewriting no other record; an"
    Write-Output "  epic id moves all its unfinished workstreams as one block. Once anything is placed, status"
    Write-Output "  walks the order: a workstream gives its first runnable phase, 'plan W<n>' when it has no"
    Write-Output "  phases and 'close W<n>' when all are finished, and 'add-workstream' places the new one"
    Write-Output "  after its epic's last. With nothing placed, status names next as it always has."
    Write-Output ""
    Write-Output "  A verify PASS or INCONCLUSIVE records a fingerprint of what it verified. The human,"
    Write-Output "  enact and record gates, and 'status', WARN when it has moved - they never refuse."
    Write-Output "  'dispatch-open -Phase X -Name <helper>' before a helper starts and 'dispatch-close' with the same"
    Write-Output "  name when it returns: close names each path written meanwhile in the project folder, every"
    Write-Output "  registered git repo and the top level of the phase folder, and records a dispatch-write"
    Write-Output "  friction entry. Silent when nothing was written; status names a dispatch never closed. They"
    Write-Output "  never refuse a write. Known limits, among them git-ignored files: see CHANGELOG.md."
    Write-Output ""
    Write-Output "  A signal is local until 'signals-push' (preview) and 'signals-push -Apply' (creates"
    Write-Output "  GitHub issues on the repo chosen with 'signals-target -Repo owner/name', stored in"
    Write-Output "  ~/.keel/signals-target.txt). With none chosen NOTHING is sent and signals stay on"
    Write-Output "  this machine; -Repo owner/name overrides for one call. 'signals-target' alone prints"
    Write-Output "  the choice and -Clear removes it. Quarantined projects may file evidence BY REFERENCE"
    Write-Output "  ONLY - a path plus a short description, never pasted content."
    Write-Output "  'adopt-signal' is the return half: it brings an issue filed by ANOTHER keel instance"
    Write-Output "  into this machine's store, so 'signals' and 'resolve-signal' work on it unchanged."
    Write-Output "  A record's issue is its repo and number, the repo read from its stored link."
    Write-Output "  'resolve-signal -CloseIssue' acts on that repo and refuses a -Repo naming another."
    Write-Output "  'resolve-signal -As REFILED -Into S<nnnn>' ends a signal re-filed in new words as another OPEN"
    Write-Output "  one, storing which; with -CloseIssue its comment names the new signal and its issue link, and"
    Write-Output "  it refuses, writing nothing, while the new signal has no issue. -Into is refused on other verdicts."
    Write-Output "  The old signal's last judgement is copied onto a new signal that holds none, marked carriedFrom,"
    Write-Output "  so its return date is still counted; nothing is copied onto one that holds its own."
    Write-Output "  A -CloseIssue whose closing comment or close fails exits 99, the resolution already recorded."
    Write-Output "  'signals-relink -From owner/name [-Repo owner/name]' re-points records whose issues moved"
    Write-Output "  under the same numbers, checked by title: a preview, then -Apply; -Id adds a mismatch."
    Write-Output "  'signals-relink -Id <id> -Issue <n> [-Repo owner/name]' attaches a known issue to an open"
    Write-Output "  record with none, checked by title: a preview, then -Apply; a mismatch needs -Detail '<why>'."
    Write-Output "  'signal -Title <text>' (at most $TitleParamMaxChars characters) is the issue's title; without one the title"
    Write-Output "  is the detail's first sentence, cut to $TitleTextMaxChars characters. The whole detail is in the body."
    Write-Output "  'signal -Id <open signal> -Phase -Detail -Evidence' records a SIGHTING - the defect seen again -"
    Write-Output "  on that signal instead of filing a second one; 'signals' lists it, and 'signals-push' previews"
    Write-Output "  it and with -Apply posts it as a comment on the signal's issue, checked like a report."
    Write-Output "  A report shows the keel release and the keel-workflow plugin version, each in its own row."
    Write-Output "  Payloads go to gh on standard input, so no temp file is written."
    Write-Output "  Before anything is sent, 'signals-push' checks the exact title and body for an entry of"
    Write-Output "  ~/.keel/private-names.txt, this machine's name and user folder paths, and says whether the"
    Write-Output "  destination is public, private or could not tell. A finding names its place and list line,"
    Write-Output "  never its text. -Apply sends nothing while one stands (exit 95); -Apply -Id <id> -Clearance"
    Write-Output "  '<why>' sends that one signal anyway, on the operator's answer, and records why on it."
    Write-Output "  'resolve-signal -CloseIssue' checks its comment the same way and, on a finding, records the"
    Write-Output "  resolution and leaves the issue alone until re-run with -Clearance. A published issue names"
    Write-Output "  this machine by a random code kept in ~/.keel/machine-code.txt, never by its name."
    Write-Output "  'lift-cap' raises ONE phase's iteration cap on the operator's own words; the default"
    Write-Output "  cap is $IterationCap and nothing else changes it."
    Write-Output ""
    Write-Output "  'share-progress' moves a project's progress from this machine into its repo, under"
    Write-Output "  progress/, once; it commits nothing. It also writes '$SpPatchRule' into the project's"
    Write-Output "  .gitattributes, so a committed patch keeps its line endings, and status in such a project"
    Write-Output "  warns when 'git check-attr text' does not read 'unset' for a patch under progress/phases/."
    Write-Output "  'join' registers this machine as a person in such"
    Write-Output "  a project, -As <person id> as one already listed, -As <id> -Clear to take it off one."
    Write-Output "  There every phase has one owner (add-phase -Owner, default you; revise-phase -Owner while"
    Write-Output "  planned), and anyone else's work on it exits 88. 'hand-over -Phase X -To <person id>"
    Write-Output "  -Detail <why>' ends a started phase and creates its successor (Xb) for that person."
    Write-Output ""
    Write-Output "  Work for another project on this machine is SENT, never written in that project's files."
    Write-Output "  'send -To <project> -Title <one line> -Detail <what and why> [-Phase X]', run in the sending"
    Write-Output "  project, writes one item to ~/.keel/items/ and prints its id; -To is a project 'list' shows."
    Write-Output "  The receiving project's status shows each item until it is answered there with"
    Write-Output "  'answer-item -Id I<nnnn> -As accepted -Into <W<n>|W<n>.<p>>' (unfinished work, or delivered"
    Write-Output "  work for an item already done; never abandoned work) or '-As declined -Detail <why>'."
    Write-Output "  'items' lists the items sent from and to this project with their answers; 'items -Id' prints"
    Write-Output "  one in full. Items stay on this machine: nothing commits or pushes them. A project with"
    Write-Output "  quarantine on sends a REFERENCE only: -Detail on one line of at most $EvidenceRefMaxChars characters."
    exit 0
}

# A per-call -Repo is shape-checked BEFORE any verb runs. Only the signal
# verbs read it, and resolve-signal writes its local resolution before it reaches GitHub, so a
# check inside Get-SignalsDestination would refuse after a write. 'signals-target' keeps its own
# message, and an empty -Repo still means "not given" everywhere else.
if ($Command -ne 'signals-target' -and -not [string]::IsNullOrWhiteSpace($Repo) -and -not (Test-RepoSlug $Repo.Trim())) {
    Fail 90 "-Repo '$Repo' is not owner/name (for example octo-org/keel-reports). Nothing was written and nothing was sent."
}

# The finally lets go of every write lock on every way out, exit and Fail included: PowerShell runs
# it when a script exits from inside the try, and keeps the exit code.
try {
switch ($Command) {

# --------------------------------------------------------------------------- #
'init-project' {
    Require-Param $Title 'Title'

    $root = $Path
    if ([string]::IsNullOrWhiteSpace($root)) { $root = (Get-Location).Path }
    if (-not (Test-Path -LiteralPath $root)) { Fail 90 "-Path '$root' does not exist." }
    $root = (Resolve-Path -LiteralPath $root).Path
    $slug = Split-Path -Leaf $root

    # Before the existence check, so a second init-project of the same folder waits and then
    # meets the file the first one wrote.
    Enter-WriteLock (Get-StatePath $slug) "project '$slug'"
    $cfgPath = Join-Path $root 'keel.json'
    if (Test-Path -LiteralPath $cfgPath) {
        Fail 90 "'$cfgPath' already exists. A project is initialised once; edit the file to change its settings."
    }

    # A project inside a project would make P20's upward walk ambiguous.
    $outer = Resolve-Project -StartPath (Split-Path -Parent $root)
    if ($null -ne $outer) {
        Fail 93 "'$($outer.Root)' is already a keel project, so this folder would nest inside it. Projects are siblings, never nested (charter P20)."
    }

    # A project's name is its folder's leaf, and its state is kept under that name, so a folder
    # with the same leaf as another project on this machine would replace that project's state.
    # Refused before anything is written. A name whose folder holds only a shared project's
    # renamed state file is not refused: nothing there would be replaced.
    $initStatePath = Get-StatePath $slug
    if (Test-Path -LiteralPath $initStatePath -PathType Leaf) {
        $initOtherRoot = $null
        try { $initOtherRoot = [string](Get-Prop (Read-Json $initStatePath) 'root' '') } catch { $initOtherRoot = $null }
        $initSame = ''
        if ([string]::IsNullOrWhiteSpace($initOtherRoot)) { $initOtherRoot = '(not readable from its state file)' }
        elseif ($initOtherRoot.TrimEnd('\') -ieq $root.TrimEnd('\')) { $initSame = " That project is this folder, so its keel.json is missing: restore it rather than initialising again." }
        Fail 90 "A project named '$slug' already has its state on this machine ('$initStatePath'), for the project at '$initOtherRoot'. A project's name comes from its folder's name, so initialising this folder would replace that project's state. Rename this folder and run init-project again.$initSame Nothing was written."
    }

    $trackerKind = if ([string]::IsNullOrWhiteSpace($Tracker)) { 'none' } else { $Tracker.ToLower() }
    Assert-Enum $trackerKind $TrackerKinds 'Tracker'

    $version = Get-KeelVersion

    $cfg = [pscustomobject]@{
        '$schema'    = 'keel/project'
        name         = $slug
        title        = $Title
        created      = (Today)
        git          = (-not $NoGit.IsPresent)
        tracker      = [pscustomobject]@{ kind = $trackerKind; ref = $null }
        quarantine   = $Quarantine.IsPresent
        repos        = [pscustomobject]@{}
        keelVersion  = $version
    }
    Write-Json $cfgPath $cfg

    $state = [pscustomobject]@{
        schema         = 1
        project        = $slug
        root           = $root
        title          = $Title
        created        = (Now)
        updated        = (Now)
        plannedUnder   = $version
        # Retained for state-shape stability and written by no other verb. NOTHING
        # PRINTS IT - see the 'list' row for why. Do not add a reader for it without
        # first adding a writer that can give it a second value; a field with one
        # possible value read out loud is a reader that looks like it varies and
        # cannot.
        status         = 'active'
        goals          = @()
        nodes          = @()
        phases         = @()
    }
    Write-State $slug $state

    if ($Quarantine.IsPresent) { Ensure-Dir (Join-Path (Join-Path $KeelHome 'quarantine') $slug) | Out-Null }

    Say "Initialised project '$slug' at '$root'."
    Say "  config: $cfgPath"
    Say "  state:  $(Get-StatePath $slug)"
    Say "  tracker: $trackerKind   git: $(-not $NoGit.IsPresent)   quarantine: $($Quarantine.IsPresent)"
    Say "Next: add-goal for each goal, then add-epic / add-workstream / add-phase."
    exit 0
}

# --------------------------------------------------------------------------- #
# Repos. A project may span several, and they do NOT all have to live inside the
# project folder: a repo that already exists elsewhere (with its own remote, CI and
# tooling) is referenced where it is, never moved or copied.
'add-repo' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Name 'Name'
    if ($Name -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') {
        Fail 90 "-Name '$Name' is not a usable repo name. It becomes part of 'changes-<name>.patch', so keep it to letters, digits, dot, dash and underscore."
    }
    Require-Param $RepoPath 'RepoPath'

    # keel.json shares its project's lock with state.json.
    Enter-WriteLock (Get-StatePath $proj.Slug) "project '$($proj.Slug)'"
    Save-ReadSha $proj.ConfigPath
    $cfg = Read-ProjectConfig $proj.ConfigPath
    if ($null -eq $cfg) { Fail 90 "Could not read '$($proj.ConfigPath)'." }

    $repoReg = Get-Prop $cfg 'repos' $null
    if ($null -eq $repoReg) { $repoReg = [pscustomobject]@{}; Set-Prop $cfg 'repos' $repoReg }
    if ($null -ne $repoReg.PSObject.Properties[$Name]) {
        Fail 90 "Repo '$Name' is already declared in keel.json. Edit that file to change it."
    }

    $resolved = $RepoPath
    if (-not [System.IO.Path]::IsPathRooted($RepoPath)) { $resolved = Join-Path $proj.Root $RepoPath }

    if (-not (Test-Path -LiteralPath $resolved)) {
        Fail 94 "'$resolved' does not exist. Declare a repo that is on disk - a declared repo with no path is a phase that cannot produce its patch."
    }

    # A relative path inside the project is the common case. An absolute path, or a relative
    # one that climbs out of the project, points at a repo this project references but does
    # not own. The separator is load-bearing: without it '../proj-old' reads as inside
    # a project at '...\proj'. This sets what add-repo writes; 'repos' reads the stored flag,
    # so a repo already declared keeps its label.
    $external = [System.IO.Path]::IsPathRooted($RepoPath)
    if (-not $external) {
        $rootFull = [System.IO.Path]::GetFullPath($proj.Root).TrimEnd('\')
        $repoFull = [System.IO.Path]::GetFullPath($resolved).TrimEnd('\')
        $external = -not (($repoFull -ieq $rootFull) -or $repoFull.StartsWith("$rootFull\", [System.StringComparison]::OrdinalIgnoreCase))
    }

    Set-Prop $repoReg $Name ([pscustomobject]@{
        path     = $RepoPath
        branch   = $(if ($Branch) { $Branch } else { $null })
        external = $external
        note     = $(if ($Detail) { $Detail } else { $null })
    })
    Write-GuardedJson $proj.ConfigPath $cfg

    Say "Declared repo '$Name' -> $resolved$(if ($external) { '  [EXTERNAL - referenced, not owned]' } else { '' })"
    if ($external) {
        Say '  Keel does not own this repo. It is never moved, and nothing is written to it without a preview.'
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'repos' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    $cfg  = Read-ProjectConfig $proj.ConfigPath
    $repoReg = Get-Prop $cfg 'repos' $null
    $names = @()
    if ($null -ne $repoReg) { $names = @($repoReg.PSObject.Properties | ForEach-Object { $_.Name } | Sort-Object) }

    if ($names.Count -eq 0) {
        Say "No repos declared for '$($proj.Slug)'. Declare one with: add-repo -Name <n> -RepoPath <relative-or-absolute>"
        exit 0
    }

    Say "$($names.Count) repo(s) declared for '$($proj.Slug)'. Measured now, not recalled:"
    $problems = 0
    foreach ($n in $names) {
        $r = $repoReg.$n
        $declared = Get-Prop $r 'path' ''
        $resolved = $declared
        if (-not [System.IO.Path]::IsPathRooted($declared)) { $resolved = Join-Path $proj.Root $declared }

        $exists = Test-Path -LiteralPath $resolved
        $isGit  = $exists -and (Test-Path -LiteralPath (Join-Path $resolved '.git'))
        # symbolic-ref, not rev-parse --abbrev-ref: the latter FAILS on a repo with no
        # commits yet, which would make this report nothing at all rather than saying it
        # could not tell. A branch check that goes quiet is worse than one that says "unknown".
        $actual = ''
        $rpGitMissing = $false
        if ($isGit) {
            $res = Invoke-Native -Exe 'git' -Arguments @('-C', $resolved, 'symbolic-ref', '--short', 'HEAD')
            if ($res.NotFound) { $rpGitMissing = $true }
            elseif ($res.Code -eq 0) { $actual = $res.Text.Trim() }
            else {
                $det = Invoke-Native -Exe 'git' -Arguments @('-C', $resolved, 'rev-parse', '--short', 'HEAD')
                $actual = if ($det.Code -eq 0) { 'DETACHED at ' + $det.Text.Trim() } else { 'unknown' }
            }
        }
        $want = Get-Prop $r 'branch' ''
        $tag  = if ((Get-Prop $r 'external' $false)) { 'EXTERNAL' } else { 'in-project' }

        Write-Output ("  {0,-18} {1,-11} {2}" -f $n, $tag, $resolved)
        if (-not $exists) { Write-Output "                     MISSING - the path does not exist"; $problems++ }
        elseif (-not $isGit) { Write-Output "                     not a git repo (no .git)"; $problems++ }
        # Before the mismatch arm, so a declared branch is never compared with one nobody read.
        elseif ($rpGitMissing) { Write-Output "                     branch: NOT read - git was not found on PATH"; $problems++ }
        elseif ($want -and $actual -and ($want -ne $actual)) {
            Write-Output "                     BRANCH MISMATCH: declared '$want', checked out '$actual'"; $problems++
        }
        elseif ($actual -eq 'unknown') { Write-Output "                     branch: could not be determined"; $problems++ }
        else { Write-Output ("                     branch: {0}{1}" -f $actual, $(if ($want) { " (declared $want)" } else { ' (none declared)' })) }
        $note = Get-Prop $r 'note' ''
        if ($note) { Write-Output "                     note: $note" }
    }
    if ($problems -gt 0) { Say "$problems repo(s) need attention before a phase declares them." }
    exit 0
}

# --------------------------------------------------------------------------- #
# Registers this machine in a project that shares its progress: as a new person, named once from
# the project repo's git config user.name, or with -As as a person already listed. -As <id> -Clear
# takes this machine off that person file, which is how a machine two person files list after a
# merge is put right; it reuses -Clear rather than adding a verb. Writes only progress/people/.
# Deliberately NOT through Read-State -ForWrite, whose person check would refuse the one machine
# this verb exists for: it reads the people files itself, under the same lock.
# A machine is listed by its code (Get-MachineCode), made here on first need, after the refusals.
# The computer name is read only to recognise a machine a keel older than this one listed under it:
# joining from such a machine moves that entry to the code rather than registering a second person.
'join' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    if (-not (Test-SharedProgress $proj.Slug)) {
        Fail 90 "Project '$($proj.Slug)' keeps its progress on this machine, so there is nobody to join. 'join' is for a project that shares its progress through its repo (share-progress)."
    }
    Enter-WriteLock (Get-StatePath $proj.Slug) "project '$($proj.Slug)'"
    [void](Read-SharedState $proj.Slug)
    $jnCtx = $script:SpCtx[$proj.Slug]
    $jnDir = Join-Path $jnCtx.Dir 'people'
    $jnHave = Get-MachineCodeIfAny
    if ($jnHave -eq 'BAD') { Fail 96 (Get-MachineCodeShareText) }
    $jnComputer = $env:COMPUTERNAME
    $jnHit = Find-SpMine $jnCtx.People $jnHave $jnComputer
    $jnMine = @($jnHit.All)
    $jnSay = if ($jnHave) { "code $jnHave" } else { 'no machine code yet' }
    $jnAt = [string](ConvertTo-SpStamp (Now))

    $jnTarget = $null
    if ($As) {
        $jnFound = @($jnCtx.People | Where-Object { [string](Get-Prop $_ 'id' '') -ceq $As })
        if ($jnFound.Count -eq 0) {
            Fail 90 "No person file under progress/people/ has the id '$As'. The ids there: $(@($jnCtx.People | ForEach-Object { $_.id }) -join ', '). Nothing was written."
        }
        $jnTarget = $jnFound[0]
    }

    if ($Clear) {
        if ($null -eq $jnTarget) { Fail 90 "-Clear takes this machine off ONE person file: name it with -As <person id>. Nothing was written." }
        $jnHad = @(Get-Prop $jnTarget 'machines' @())
        $jnLeft = @($jnHad | Where-Object { -not (($jnHave -and $_ -eq $jnHave) -or ($jnComputer -and $_ -eq $jnComputer)) })
        if ($jnLeft.Count -eq $jnHad.Count) {
            Fail 90 "Person '$As' does not list this machine ($jnSay), so there is nothing to take off. Nothing was written."
        }
        $jnFile = Join-Path $jnDir "$As.json"
        Assert-SpUnread $jnCtx $jnFile
        $jnCode = Get-MachineCode -ForShared
        Write-SpFile $jnFile (New-SpPersonObj $As ([string](Get-Prop $jnTarget 'name' '')) $jnLeft $jnCode $jnAt $false)
        Say "Took this machine (code $jnCode) off person $As ($(Get-Prop $jnTarget 'name' '?'))."
        Say "  Commit progress/people/$As.json and push it, so the others see it too."
        exit 0
    }

    # Listed by one person file under its computer name, as a keel older than this one wrote it:
    # that entry becomes the code, and no second person is made.
    $jnOld = @()
    if ($jnMine.Count -eq 1) { $jnOld = @(Get-Prop $jnMine[0] 'machines' @()) }
    if ($jnMine.Count -eq 1 -and $jnComputer -and $jnComputer -ne $jnHave -and ($jnOld -contains $jnComputer) -and (-not $As -or [string]$jnMine[0].id -ceq $As)) {
        $jnMoveId = [string]$jnMine[0].id
        $jnFile = Join-Path $jnDir "$jnMoveId.json"
        Assert-SpUnread $jnCtx $jnFile
        $jnCode = Get-MachineCode -ForShared
        $jnMove = @{ Id = $jnMoveId; Display = [string](Get-Prop $jnMine[0] 'name' '') }
        Write-SpFile $jnFile (New-SpPersonObj $jnMoveId $jnMove.Display (Get-SpMovedList $jnOld $jnCode $jnComputer) $jnCode $jnAt $false)
        Write-SpSwapLine $jnMove $jnCode
        exit 0
    }

    if ($jnMine.Count -gt 0) {
        Fail 90 "This machine ($jnSay) is already listed by $(($jnMine | ForEach-Object { "$($_.id) ($(Get-Prop $_ 'name' '?'))" }) -join ' and '). Nothing was written. To move it, take it off first: join -As <person id> -Clear."
    }

    if ($null -ne $jnTarget) {
        $jnFile = Join-Path $jnDir "$As.json"
        Assert-SpUnread $jnCtx $jnFile
        $jnCode = Get-MachineCode -ForShared
        Write-SpFile $jnFile (New-SpPersonObj $As ([string](Get-Prop $jnTarget 'name' '')) @(@(Get-Prop $jnTarget 'machines' @()) + @($jnCode)) $jnCode $jnAt $false)
        Say "Added this machine (code $jnCode) to person $As ($(Get-Prop $jnTarget 'name' '?'))."
        Say "  Commit progress/people/$As.json and push it, so the others see it too."
        exit 0
    }

    $jnName = Get-SpGitName $proj.Root
    if ([string]::IsNullOrWhiteSpace($jnName)) {
        Fail 95 "git config user.name is not set for '$($proj.Root)', and a new person is named from it, once. Set it, then re-run: git -C `"$($proj.Root)`" config user.name `"<your name>`". Nothing was written."
    }
    $jnId = New-SpPersonId $jnDir
    $jnCode = Get-MachineCode -ForShared
    Write-SpFile (Join-Path $jnDir "$jnId.json") (New-SpPersonObj $jnId $jnName @($jnCode) $jnCode $jnAt $false)
    Say "Registered this machine (code $jnCode) as person $jnId ($jnName) in '$($proj.Slug)'."
    Say "  Every write from this machine now names $jnId as its author. Commit progress/people/$jnId.json and push it."
    exit 0
}

# --------------------------------------------------------------------------- #
# The one-time switch from progress kept on this machine to progress kept in the project repo
# (charter P15, as amended). Writes progress/ from state.json, every file marked as exported and
# naming the exporter as its author, since state.json records no author and on a one-person
# project the exporter is the only person who wrote it; folds every closed or abandoned
# workstream; copies each phase folder's top-level files into progress/phases/<id>/artifacts/
# (its subfolders are this machine's scratch and stay); writes "progress": "repo" into keel.json;
# and renames state.json LAST, to state.json.shared-<date>, so an older keel finds no state and
# refuses (exit 91) rather than writing to a copy nobody reads. Commits nothing and pushes
# nothing: the person reviews and commits, and that commit is previewed like any other (P6).
'share-progress' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    $shCfg = Read-ProjectConfig $proj.ConfigPath
    if ($null -eq $shCfg) { Fail 90 "Could not read '$($proj.ConfigPath)'." }
    if ((Test-SharedProgress $proj.Slug) -or [string](Get-Prop $shCfg 'progress' '') -eq 'repo') {
        Fail 90 "Project '$($proj.Slug)' already shares its progress: keel.json says `"progress`": `"repo`". There is nothing to export."
    }
    if (Test-Quarantine $shCfg) {
        Fail 90 "Project '$($proj.Slug)' has quarantine on, so it cannot share its progress: progress files are committed, and nothing can check that a friction note, a question, a scope or a gate artifact quotes nothing identifying (charter P23). Its progress stays on this machine."
    }
    if (-not [bool](Get-Prop $shCfg 'git' $false)) {
        Fail 90 "Project '$($proj.Slug)' says git: false in keel.json. Shared progress travels with the project repo, so it needs one."
    }
    $shSt = Invoke-Native -Exe 'git' -Arguments @('-C', $proj.Root, 'status', '--porcelain') -NativeSplitStderr
    if ($shSt.NotFound) { Fail 90 'git was not found on PATH, so whether the project repo is clean could not be read. Nothing was written.' }
    if ($shSt.Code -ne 0) { Fail 90 "'$($proj.Root)' is not a git work tree (git status exit $($shSt.Code)). Shared progress travels with the project repo, so it needs one." }
    if (@($shSt.Output | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count -gt 0) {
        Fail 90 "The project repo has uncommitted changes. Commit them or put them aside first, so the export's own changes can be reviewed alone. Nothing was written."
    }
    $shName = Get-SpGitName $proj.Root
    if ([string]::IsNullOrWhiteSpace($shName)) {
        Fail 95 "git config user.name is not set for '$($proj.Root)', and the exporter is registered as a person named from it. Set it, then re-run: git -C `"$($proj.Root)`" config user.name `"<your name>`". Nothing was written."
    }
    $shDir = Join-Path $proj.Root 'progress'
    if (Test-Path -LiteralPath $shDir) {
        Fail 90 "'$shDir' already exists, and the export writes that folder from nothing. Nothing was written."
    }

    $state = Read-State $proj.Slug -ForWrite
    $shStatePath = Get-StatePath $proj.Slug
    Save-ReadSha $proj.ConfigPath
    # The exporter's machine is named by its code, made here before the first write if this machine
    # has none yet; a file that holds no code refuses at 96, writing nothing.
    $shCode = Get-MachineCode -ForShared

    # A verify binding taken here holds each tree's full folder, which the export would commit. In
    # the copy being exported (the state file itself is not written), each rooted folder takes its
    # stored form for a shared project and each stored error text has its paths put the same way.
    foreach ($shP in @(Get-Phases $state)) {
        $shGates = Get-Prop $shP 'gates' $null
        if ($null -eq $shGates) { continue }
        $shBind = Get-Prop (Get-Prop $shGates 'verify' $null) 'binding' $null
        if ($null -ne $shBind) {
            foreach ($shTr in @(Get-Prop $shBind 'trees' @())) {
                $shTd = [string](Get-Prop $shTr 'dir' '')
                if ($shTd -and [IO.Path]::IsPathRooted($shTd)) { Set-Prop $shTr 'dir' (Get-BindStoredDir $proj.Root $shTd $shCfg $true) }
            }
            $shErr = [string](Get-Prop $shBind 'error' '')
            if ($shErr) { Set-Prop $shBind 'error' (Get-BindSafeText $shErr $proj.Root $shCfg $true) }
        }
        foreach ($shGn in @('human', 'enact', 'record')) {
            $shChk = Get-Prop (Get-Prop $shGates $shGn $null) 'bindingCheck' $null
            if ($null -eq $shChk) { continue }
            $shErr = [string](Get-Prop $shChk 'error' '')
            if ($shErr) { Set-Prop $shChk 'error' (Get-BindSafeText $shErr $proj.Root $shCfg $true) }
        }
    }

    $script:SpRoots[$proj.Slug] = $proj.Root
    $script:SpCtx[$proj.Slug] = New-SpContext $shDir
    $shDone = $false
    # The project's .gitattributes, as it was before the export, so a failure puts it back: its
    # bytes, or $null when there was none. $shGaWritten says whether the export changed it.
    $shGa = Join-Path $proj.Root '.gitattributes'
    $shGaOld = $null
    if (Test-Path -LiteralPath $shGa -PathType Leaf) { $shGaOld = [System.IO.File]::ReadAllBytes($shGa) }
    $shGaWritten = $false
    # Every stamp this export writes goes into UTC (ConvertTo-SpStamp), the stored offsets included.
    $script:SpUtcAll = $true
    try {
        $shAt = [string](ConvertTo-SpStamp (Now))
        $shPid = New-SpPersonId (Join-Path $shDir 'people')
        Write-SpFile (Join-Path (Join-Path $shDir 'people') "$shPid.json") (New-SpPersonObj $shPid $shName @($shCode) $shCode $shAt $true)
        $shCount = 1 + (Write-SharedState $proj.Slug $state -SpExport -SpExporter $shPid)

        $shArt = 0
        foreach ($shP in @(Get-Phases $state)) {
            $shSrc = Join-Path (Join-Path (Join-Path $ProjectsHome $proj.Slug) 'phases') $shP.id
            if (-not (Test-Path -LiteralPath $shSrc -PathType Container)) { continue }
            $shDest = Join-Path (Join-Path (Join-Path $shDir 'phases') $shP.id) 'artifacts'
            foreach ($shF in @(Get-ChildItem -LiteralPath $shSrc -File)) {
                Ensure-Dir $shDest | Out-Null
                Copy-Item -LiteralPath $shF.FullName -Destination (Join-Path $shDest $shF.Name)
                $shArt++
            }
        }

        # The patch rule (see $SpPatchRule), added to the project's .gitattributes unless a line of
        # it already reads so: in the file's own line ending (CRLF when it holds one, else LF), after
        # a newline when the file does not end in one; a file that did not exist is created holding
        # the rule. The text is written back as read, so a byte-order mark it held stays.
        $shGaText = ''
        if ($null -ne $shGaOld) { $shGaText = (New-Object System.Text.UTF8Encoding($false)).GetString($shGaOld) }
        $shGaHas = @($shGaText -split "`r?`n" | Where-Object { $_.Trim() -ceq $SpPatchRule }).Count -gt 0
        if (-not $shGaHas) {
            $shGaNl = if ($shGaText.Contains("`r`n")) { "`r`n" } else { "`n" }
            $shGaLead = if ($shGaText.Length -gt 0 -and -not $shGaText.EndsWith("`n")) { $shGaNl } else { '' }
            $shGaWritten = $true
            Write-TextNoBom $shGa ($shGaText + $shGaLead + $SpPatchRule + $shGaNl)
        }

        Set-Prop $shCfg 'progress' 'repo'
        Write-GuardedJson $proj.ConfigPath $shCfg

        Assert-Unchanged $shStatePath
        $shRenamed = "state.json.shared-$(Today)"
        $shN = 2
        while (Test-Path -LiteralPath (Join-Path (Split-Path -Parent $shStatePath) $shRenamed)) { $shRenamed = "state.json.shared-$(Today)-$shN"; $shN++ }
        Rename-Item -LiteralPath $shStatePath -NewName $shRenamed
        $shDone = $true
    }
    finally {
        if (-not $shDone -and (Test-Path -LiteralPath $shDir)) { Remove-Item -LiteralPath $shDir -Recurse -Force -ErrorAction SilentlyContinue }
        if (-not $shDone -and $shGaWritten) {
            if ($null -eq $shGaOld) { Remove-Item -LiteralPath $shGa -Force -ErrorAction SilentlyContinue }
            else { [System.IO.File]::WriteAllBytes($shGa, $shGaOld) }
        }
    }

    Say "Exported '$($proj.Slug)' into its repo: $shCount progress file(s) and $shArt artifact(s) under progress/."
    Say "  This machine is person $shPid ($shName); every exported file names $shPid and says source: export."
    Say "  keel.json now says `"progress`": `"repo`". This machine's state.json is kept as $shRenamed, so an older keel finds no state here and refuses."
    if ($shGaWritten) { Say "  .gitattributes now holds '$SpPatchRule', so a committed patch keeps its line endings." }
    else { Say "  .gitattributes already held '$SpPatchRule'." }
    Say '  Nothing was committed or pushed. Review progress/, keel.json and .gitattributes, then commit them together.'
    exit 0
}

# --------------------------------------------------------------------------- #
'resolve' {
    $p = Resolve-Project -StartPath $Path
    if ($null -eq $p) { Fail 91 "No keel project found by walking up from '$(if ($Path) { $Path } else { (Get-Location).Path })'." }
    # The JSON gains 'worktreeOf' only in a linked worktree, so it reads as before everywhere else.
    if ($Json) {
        $rsJson = [ordered]@{ slug = $p.Slug; root = $p.Root }
        if ($null -ne $p.Worktree) { $rsJson['worktreeOf'] = $p.Worktree }
        [pscustomobject]$rsJson | ConvertTo-Json -Compress
    }
    else {
        Say "project '$($p.Slug)' at '$($p.Root)'"
        if ($null -ne $p.Worktree) { Say (Get-WorktreeLine $p) }
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'list' {
    # -Json: the same rows, read the same way, as one JSON document { projects: [...] } in place of
    # the table and the missing-roots lines. Each project's name, root, whether the root exists,
    # whether it shares its progress, whether it is concluded (as the row's mark reads it, null where
    # the row could not tell), whether its keel.json turns quarantine on (null with no root or no
    # file), and the delivered and total phase counts the row prints (null for a shared project,
    # whose row prints none).
    $jlRows = New-Object System.Collections.ArrayList
    if (-not (Test-Path -LiteralPath $ProjectsHome)) { if ($Json) { Write-Output '{ "projects": [] }' } else { Say 'No keel projects yet.' }; exit 0 }
    $dirs = @(Get-ChildItem -LiteralPath $ProjectsHome -Directory -ErrorAction SilentlyContinue)
    if ($dirs.Count -eq 0) { if ($Json) { Write-Output '{ "projects": [] }' } else { Say 'No keel projects yet.' }; exit 0 }
    # The stored root is written once, at init-project. A project folder that is moved,
    # renamed or deleted would keep printing here as though it were still where it was
    # registered, at exit 0 with no warning of any kind, unless this re-measures it. Charter
    # P7: a claim about live state is re-measured at the moment it matters, and this verb is
    # the moment it matters.
    $lsTotal   = 0
    $lsMissing = 0
    foreach ($d in $dirs) {
        # Which folders are projects is Read-KnownProject's rule, the one 'send' uses too.
        $lsKnown = Read-KnownProject $d.FullName
        if ($null -eq $lsKnown) { continue }
        if ($lsKnown.Shared) {
            $s = $lsKnown.State
            $lsRoot = Get-Prop $s 'root' ''
            $lsTotal++
            $lsMark = ''
            if ([string]::IsNullOrWhiteSpace($lsRoot) -or -not (Test-Path -LiteralPath $lsRoot)) {
                $lsMark = '   [PATH MISSING]'
                $lsMissing++
            }
            # The state above is the snapshot share-progress left, which nothing writes again, so
            # whether the project is concluded is read from its progress/project.json; no mark when
            # that file cannot be read.
            $lsEnd = ''
            $jlConcluded = $null
            if (-not $lsMark) {
                $lsProjFile = Join-Path (Join-Path $lsRoot 'progress') 'project.json'
                $lsProjObj = $null
                try { if (Test-Path -LiteralPath $lsProjFile -PathType Leaf) { $lsProjObj = Read-Json $lsProjFile } } catch { $lsProjObj = $null }
                if ($null -ne $lsProjObj -and [string](Get-Prop $lsProjObj 'status' '') -eq 'concluded') { $lsEnd = '   [concluded]' }
                if ($null -ne $lsProjObj) { $jlConcluded = ([string](Get-Prop $lsProjObj 'status' '') -eq 'concluded') }
            }
            if ($Json) {
                [void]$jlRows.Add([ordered]@{ name = [string]$s.project; root = [string]$lsRoot; rootExists = (-not $lsMark); shared = $true
                    concluded = $jlConcluded; quarantine = (Get-ListQuarantine $lsRoot ([bool]$lsMark)); delivered = $null; phases = $null })
            }
            else { Write-Output ("{0,-22} shared: its progress is in its repo   {1}{2}{3}" -f $s.project, $lsRoot, $lsEnd, $lsMark) }
            continue
        }
        $s = $lsKnown.State
        $ph = @(Get-Phases $s)
        $delivered = @($ph | Where-Object { $_.stage -eq 'delivered' }).Count
        $lsRoot = Get-Prop $s 'root' ''
        $lsTotal++

        # The marker has to READ the path, not merely appear. A marker on every row is
        # indistinguishable from one that never fires, which is why a check of it must
        # assert the marked set EQUALS the set that fails this test, and run it against a store
        # where every root exists and require no marker at all.
        $lsMark = ''
        if ([string]::IsNullOrWhiteSpace($lsRoot) -or -not (Test-Path -LiteralPath $lsRoot)) {
            $lsMark = '   [PATH MISSING]'
            $lsMissing++
        }

        # NO project-level 'status' column here, and this is the one site where that is
        # explained. The field is written by init-project ('active') and by conclude-project
        # ('concluded', or 'active' again with -Reopen), and almost every project reads
        # 'active', so a column would print the same word on nearly every row. A concluded
        # project is marked instead, at the end of its row, and an active row stays as it was.
        #
        # The first whitespace-delimited token of this row is the project name, and
        # scripts/test-quarantine.ps1 -RealProjects reads it that way; a mark at the end of the
        # row does not move it.
        $lsEnd = ''
        if ([string](Get-Prop $s 'status' '') -eq 'concluded') { $lsEnd = '   [concluded]' }
        if ($Json) {
            [void]$jlRows.Add([ordered]@{ name = [string]$s.project; root = [string]$lsRoot; rootExists = (-not $lsMark); shared = $false
                concluded = ([string](Get-Prop $s 'status' '') -eq 'concluded'); quarantine = (Get-ListQuarantine $lsRoot ([bool]$lsMark))
                delivered = $delivered; phases = $ph.Count })
        }
        else { Write-Output ("{0,-22} {1}/{2} phases delivered   {3}{4}{5}" -f $s.project, $delivered, $ph.Count, $lsRoot, $lsEnd, $lsMark) }
    }

    if ($Json) {
        Write-Output ([string](ConvertTo-Json -InputObject ([ordered]@{ projects = @($jlRows.ToArray()) }) -Depth 4))
        exit 0
    }

    # Silent when every root is where it says it is (charter P16 - a clean run prints
    # nothing extra), so this line appearing at all is the finding.
    if ($lsMissing -gt 0) {
        Write-Output ''
        Say "$lsMissing of $lsTotal recorded root(s) do not exist on disk - marked [PATH MISSING] above."
        Say "  A project is resolved by walking up from the working directory (charter P20), so a project that MOVED still works from its new folder and only this stored path is stale. A project that was deleted is gone and this row is its last trace."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'handoff' {
    # The brief for the NEXT session at a boundary where keel has no phase to point at.
    # Measured on a scratch project: status prints its 'brief:' line in
    # exactly ONE of four boundary states - next phase named AND promptPath set - and
    # nothing at all when a project has nothing decomposed yet, when the next phase
    # carries no prompt (every express workstream, by design), or when nothing is
    # pending, which is the close-out boundary.
    #
    # Deliberately writes NO state. If it did, 'updated' would advance as a side effect
    # of writing the handoff and every handoff would be born stale - which is the one
    # thing the drift check in 'status' must never do. The one exception is a shared
    # project's person file moved from a computer name to a machine code (below), and the
    # handoff is stamped with that move's instant so it is not born stale either.
    $proj  = Resolve-ProjectOrFail -StartPath $Path
    $state = Read-State $proj.Slug

    # Not Require-Param, which fails 90. 95 is the established code for a mandatory
    # answer not supplied, and each half of a handoff is mandatory for its own reason.
    if ([string]::IsNullOrWhiteSpace($Next)) {
        Fail 95 "-Next is required: say what the next session should do. A handoff that names no next step is a status report, and 'status' already exists."
    }
    if ([string]::IsNullOrWhiteSpace($Detail)) {
        Fail 95 "-Detail is required: say what you measured that makes that the next step. Without it the next session inherits a conclusion it can neither re-derive nor overturn (charter P7)."
    }

    $cfg   = Read-ProjectConfig $proj.ConfigPath
    $hoDir = Get-HandoffDir $proj $cfg

    # Derived from -Next rather than carried by a new parameter: a new required parameter
    # is what charter P24 forbids, and a derived name keeps the naming fact in one home
    # (P10).
    $hoSlug = ($Next.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
    if ($hoSlug.Length -gt 48) { $hoSlug = $hoSlug.Substring(0, 48).Trim('-') }
    if ([string]::IsNullOrWhiteSpace($hoSlug)) { $hoSlug = 'handoff' }

    # The state's own 'updated' timestamp, never a second counter (charter P10), put
    # through Format-StateStamp so the line written here is ISO-8601 on either host -
    # see that function for why. Both stamps a handoff carries are written in UTC with a Z,
    # since a handoff is committed with the project; status compares them as instants.
    $hoStamp = Format-StateStamp (Get-Prop $state 'updated' '')
    $hoPath  = Join-Path $hoDir "$hoSlug.md"

    # In a project that shares its progress several people write handoffs, so each is named for
    # its author's person id - two people ending with the same -Next no longer overwrite each other -
    # and says who wrote it and from where. The author is the writer every other write here names,
    # so a machine no person file lists is refused at 95, and one two list at 90, writing nothing.
    # The machine is named by its code. Where this machine's person file still lists it by its
    # computer name, the handoff moves that entry to the code (Get-SpWriter found it): the lock and
    # the text check come first, so a refusal still writes nothing; the handoff is stamped with the
    # later of the live revision and the move's own instant, so the person file it then writes
    # leaves it current; then the handoff, then the person file.
    $hoAuthorLines = @()
    $hoSwap = $null
    if (Test-SharedProgress $proj.Slug) {
        $hoPid = Get-SpWriter $proj.Slug
        $hoPerson = @($script:SpCtx[$proj.Slug].People | Where-Object { [string](Get-Prop $_ 'id' '') -ceq $hoPid })
        $hoAuthorName = if ($hoPerson.Count -gt 0) { [string](Get-Prop $hoPerson[0] 'name' '?') } else { '?' }
        $hoPath = Join-Path $hoDir "$hoPid-$hoSlug.md"
        if ($script:SpSwap.ContainsKey($proj.Slug)) {
            $hoSwap = $script:SpSwap[$proj.Slug]
            Enter-WriteLock (Get-StatePath $proj.Slug) "project '$($proj.Slug)'"
            $hoSwapFile = Join-Path (Join-Path $script:SpCtx[$proj.Slug].Dir 'people') "$($hoSwap.Id).json"
            Assert-SpUnread $script:SpCtx[$proj.Slug] $hoSwapFile
            $hoSwapAt = [string](ConvertTo-SpStamp (Now))
            $hoStamp = Format-StateStamp (Get-SpLatest @($hoStamp, $hoSwapAt))
        }
        $hoCode = Get-MachineCode -ForShared
        $hoAuthorLines = @("Author: $hoAuthorName ($hoPid)", "Machine: $hoCode")
    }

    $hoBody = @(
        "# Handoff - $hoSlug"
        ''
        "Written: $(ConvertTo-UtcStamp (Now))"
        "State revision: $(ConvertTo-UtcStamp $hoStamp)"
        $hoAuthorLines
        "Project: $($proj.Slug)"
        ''
        '## Next'
        ''
        $Next
        ''
        '## Why this is next'
        ''
        $Detail
        ''
        '---'
        'Written by keel-state.ps1 handoff. status compares the state revision above against'
        'live state and says so when they have diverged. The state file outranks this file on'
        'any disagreement (charter P10).'
    ) -join "`r`n"

    Write-TextNoBom $hoPath $hoBody
    if ($null -ne $hoSwap) {
        Write-SpFile $hoSwapFile (New-SpPersonObj $hoSwap.Id $hoSwap.Display (Get-SpMovedList $hoSwap.Old $hoCode $hoSwap.Name) $hoCode $hoSwapAt $false)
        Write-SpSwapLine $hoSwap $hoCode
    }
    Say "Handoff written: $hoPath"
    Say "  state revision: $(Format-LocalStamp $hoStamp)"
    Say "  'status' reports this path from now on, and marks it STALE once a later state write moves past that revision."
    exit 0
}

# --------------------------------------------------------------------------- #
'status' {
    $proj  = Resolve-ProjectOrFail -StartPath $Path
    $state = Read-State $proj.Slug
    # Read once here rather than at each of the two Write-UnpushedCommitsLine call sites
    # below - a status invocation reaches at most one of them.
    $cfg   = Read-ProjectConfig $proj.ConfigPath

    # -Phase is OPTIONAL for status, and is validated HERE rather than at its point of use
    # near the end of this block. Two early returns sit below - the -Json dump
    # and the no-phases-declared exit - and a validation placed after them refuses on one path
    # of three while the other two accept a malformed id and ignore it. A parameter that
    # refuses a typo in one invocation and returns 0 for it in another teaches the caller the
    # typo was fine: a script scoping a query with '-Json -Phase' cannot tell a valid scope
    # from a typo, and reads a whole-project dump as though it were one phase.
    #
    # Guarded on 'if ($Phase)', so an ABSENT -Phase reaches nothing new. That guard is the
    # whole of the regression surface: keel-session-start.ps1 runs 'status -Actionable' with no
    # -Phase in every session.
    #
    # Both halves, not just the format check. Assert-PhaseId refuses a malformed id at exit
    # 90; Get-PhaseOrFail refuses a well-formed but undeclared one at exit 94. The full path
    # produces both, and validating here is what makes all three paths agree.
    #
    # BELOW Resolve-ProjectOrFail deliberately. Get-PhaseOrFail needs $state, so no earlier
    # position is possible - and a malformed -Phase run outside any project exits
    # 91 'no project resolved' rather than 90, which moving this above the resolve would
    # silently change on a path no check covers.
    if ($Phase) {
        Assert-PhaseId $Phase
        $qPhase = Get-PhaseOrFail $state $Phase
    }

    # -Report is one JSON document that already carries the stored state and the actionable lines,
    # so it is refused beside the forms that print either alone; -Remote means something only to it.
    if ($Report -and $Json) { Fail 90 "status -Report cannot be combined with -Json: -Json prints the stored state alone, and -Report already carries it under 'state'. Nothing was written and the remote was not read." }
    if ($Report -and $Actionable) { Fail 90 "status -Report cannot be combined with -Actionable: -Report already carries the actionable lines, as entries. Nothing was written and the remote was not read." }
    if ($Remote -and -not $Report) { Fail 90 "-Remote applies only to status -Report: plain status always reads the remote. Nothing was written and the remote was not read." }

    if ($Json) { $state | ConvertTo-Json -Depth 14; exit 0 }

    # -Report: the state's text is taken here, before anything computed can touch the object, so it
    # is what 'status -Json' prints; from here on Say prints nothing and keeps what it would print.
    $jrStateJson = $null
    if ($Report) {
        $jrStateJson = [string]($state | ConvertTo-Json -Depth 14)
        $script:RptOn = $true
        $script:RptRemote = [bool]$Remote
    }

    # -Actionable: from here on only lines marked at their print site (Say -Act) print, with the
    # continuation lines beside them, which carry the mark too; the phase table and the blank lines
    # around the -Phase ledgers are left out at their own sites. scripts/keel-session-start.ps1 runs
    # this and forwards every line it prints, so which lines a session is nudged with is decided
    # here, once, where each line is printed (charter P10). Marked: every WARNING:, STOP:, OVERDUE:
    # and CHASE: line; every reading of the remote that found work stranded or could not be taken;
    # the open-signal line; a need on missing work; a missing brief; a stale handoff; a next item a
    # merge left unnamed; items received; a concluded project; a linked worktree.
    if ($Actionable) { $script:SayActOnly = $true }
    # The Write-Output sites below (the phase table, the blank lines around the -Phase ledgers)
    # print in neither form.
    $stQuiet = $Actionable -or $Report

    $phases = @(Get-Phases $state)
    $nodes  = @(Get-Nodes $state)
    $goalList = @(Get-GoalList $state)
    # An ordered project walks its sequence for next; one with no order anywhere prints what it
    # always printed (see the order section).
    $stOrdered = Test-ProjectOrdered $state

    # No [active] bracket closes this line: the project's status field reads 'active' unless
    # conclude-project set 'concluded', and a concluded project gets a line of its own beneath this
    # one rather than a bracket every live project would carry.
    Say "$($state.project) - $($state.title)"
    # A concluded project says so first, and below it names no next item and no overdue or chase
    # line. The reason and time are read through Get-Prop: an older keel that rewrites a shared
    # project's project.json keeps 'status' and drops the other two. Both lines are marked
    # actionable, so the session-start hook forwards them: a session opening a concluded project is
    # told so before it looks for work. The date is the local date of the stored time.
    $stConcluded = [string](Get-Prop $state 'status' 'active') -eq 'concluded'
    if ($stConcluded) {
        $stCcAt = Get-Prop $state 'statusSetAt' $null
        $stCcDate = Format-LocalDate $stCcAt
        if (-not $stCcDate) { $stCcDate = '?' }
        $stCcWhy = [string](Get-Prop $state 'statusReason' '')
        if ([string]::IsNullOrWhiteSpace($stCcWhy)) { $stCcWhy = '(no reason recorded)' }
        Say -Act -Kind concluded "  CONCLUDED ${stCcDate}: $stCcWhy"
        Say -Act -Kind concluded -More "           Nothing is named next, and no overdue phase or due review is reported, while it is concluded. Reopen it with: conclude-project -Reopen -Detail '<why>'"
    }
    Say "  root: $($proj.Root)"
    if ($null -ne (Get-Prop $proj 'Worktree' $null)) { Say -Act -Kind worktree (Get-WorktreeLine $proj) }

    # P24 - drift between the keel that planned this and the keel now running.
    $running = Get-KeelVersion
    $planned = Get-Prop $state 'plannedUnder' 'unknown'
    if ($running -ne $planned) {
        Say -Act -Kind keel-version-drift "  WARNING: planned under keel $planned, running keel $running. Contracts may have moved (charter P24)."
        Say -Act -Kind keel-version-drift -More "           Check the CHANGELOG between them, then: ack-keel-version -Detail '<what you checked>'"
    }

    # ---- a project that shares its progress: what this copy may lack, then what a merge broke.
    # First, because every line below is computed from what this copy holds. Nothing here runs for
    # a project that keeps its progress on this machine.
    $stShared = Test-SharedProgress $proj.Slug
    $stMerge = $null
    $stMe = $null
    if ($stShared) {
        Write-SpRemoteLines $proj $cfg
        $stMerge = Get-SpMergeProblems $proj.Slug $state
        foreach ($stLine in @($stMerge.Lines)) { Say -Act -Kind merge-problem "  WARNING: after a merge, $stLine" }
        foreach ($stDrop in @(Get-OrderDropLines $proj $state)) { Say -Act -Kind order-key-dropped "  WARNING: $stDrop" }
        foreach ($stPatch in @(Get-SpPatchRuleLines $proj)) { Say -Act -Kind patch-rule-missing "  WARNING: $stPatch" }
        # A person file that still lists a machine by its computer name, as a keel older than this
        # one writes it. The entry itself is never printed: a status line can be copied into a
        # record that is committed, and a computer name must not reach the project's repo that way.
        foreach ($stPe in @($script:SpCtx[$proj.Slug].People | Sort-Object -Property id)) {
            $stNamed = @(@(Get-Prop $stPe 'machines' @()) | Where-Object { [string]$_ -cnotmatch '^m-[0-9a-f]{8}$' }).Count
            if ($stNamed -gt 0) {
                Say -Act -Kind person-computer-name "  WARNING: person $(Get-Prop $stPe 'id' '?') ($(Get-Prop $stPe 'name' '?')) lists $stNamed machine(s) by computer name, not by machine code. The next write from such a machine with this keel replaces its entry with its code; a keel older than this one recognises and writes computer names, so update keel there."
            }
        }
        $stMe = Get-SpMe $proj.Slug
    }

    if (-not $Brief) {
        Say "  goals: $($goalList.Count)   nodes: $($nodes.Count)   phases: $($phases.Count)"
    }

    # ---- goal coverage (P22)
    $claimed = @()
    foreach ($n in $nodes) {
        if (Test-WsClaiming $n) { $claimed += @(Get-Prop $n 'goals' @()) }
    }
    $claimed = @($claimed | Sort-Object -Unique)
    $unclaimed = @($goalList | Where-Object { $claimed -notcontains $_.id -and (Get-Prop $_ 'status' 'OPEN') -ne 'UNADDRESSED' })
    if ($unclaimed.Count -gt 0) {
        Say -Act -Kind goals-unclaimed "  WARNING: $($unclaimed.Count) goal(s) with no workstream and not marked UNADDRESSED: $(($unclaimed | ForEach-Object { $_.id }) -join ', ')"
    }

    # A project with goals but nothing decomposed is a real session boundary - it is
    # where keel-plan-project ends - so the handoff reports here too, before the exit.
    # An ordered project goes on to its walk, which names 'plan W<n>' for a workstream with no phases.
    # The item lines print here too: a project with no phases yet can still have been sent work.
    if ($phases.Count -eq 0 -and -not $stOrdered) {
        Say '  No phases declared yet.'; Write-HandoffLine $proj $state; Write-UnpushedCommitsLine $proj $cfg; Write-ItemLines $proj.Slug
        if ($Report) { Write-StatusReport $proj $state $jrStateJson $stShared $null @() @() @() $stMe }
        exit 0
    }

    # The re-plan hold, in any project: the phases an open re-plan holds, and the later of two open
    # re-plans of one workstream, which only a merge makes. Neither is named as next.
    $stRpHeld = Get-ReplanHolds $state
    $stRpLater = Get-ReplanLater $state

    # ---- phase table (never actionable)
    if ($phases.Count -gt 0 -and -not $stQuiet) {
        Write-Output ''
        Write-Output ("  {0,-9} {1,-9} {2,-9} {3,-15}" -f 'PHASE', 'ORDER', 'ACTOR', 'STAGE')
        foreach ($p in @($phases | Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)) {
            Write-Output (Format-PhaseLine $p $proj.Slug $stRpHeld)
        }
        Write-Output ''
    }

    # ---- what runs next, by DECLARED order only
    $pending = @($phases | Where-Object { @('delivered', 'abandoned', 'handed-over') -notcontains (Get-Prop $_ 'stage' '') })
    $noOrder =@($pending | Where-Object { (Get-Prop $_ 'runOrder' -1) -lt 0 })
    if ($noOrder.Count -gt 0) {
        Say -Act -Kind phases-no-run-order "  WARNING: $($noOrder.Count) pending phase(s) have no declared run order: $(($noOrder | ForEach-Object { $_.id }) -join ', ')"
        Say -Act -Kind phases-no-run-order -More '           Run order is declared data. This script will not guess it.'
    }
    # In a project that shares its progress, next is THIS person's: the phases they own. Everyone
    # else's goes on the 'others:' line below. A machine no person file lists, or two list, has no
    # person to be, so it is shown the whole project's next, and told so. A phase in a run-order
    # clash after a merge is never named (see Get-SpMergeProblems).
    $stPool = $pending
    $stMine = $stShared -and ($null -ne $stMe)
    if ($stMine) {
        $stPool = @($pending | Where-Object { [string](Get-Prop $_ 'owner' '') -ceq [string](Get-Prop $stMe 'id' '') })
    }
    elseif ($stShared) {
        Say "  note: next: is over everyone's phases - this machine is not registered in this project (join), or is listed twice."
    }
    # A phase with a need not yet met is held back: never named as next, here or on 'others:'.
    $stHeld = Get-HeldPhases $state $proj.Slug $pending
    # A workstream with a need not met holds every phase of it, in any project. With no workstream
    # need $stHeldAll is $stHeld, so a project that declares none chooses next as it always did.
    $stWsHeld = Get-WsNeedHeld $state $proj.Slug
    $stHeldAll = @{}
    foreach ($stHk in @($stHeld.Keys)) { $stHeldAll[$stHk] = $stHeld[$stHk] }
    foreach ($stHp0 in $pending) { if ($stWsHeld.ContainsKey([string](Get-Prop $stHp0 'ws' ''))) { $stHeldAll[[string]$stHp0.id] = @() } }
    foreach ($stRk in @($stRpHeld.Keys) + @($stRpLater.Keys)) { $stHeldAll[[string]$stRk] = @() }
    $ordered = @($stPool | Where-Object { (Get-Prop $_ 'runOrder' -1) -ge 0 } | Sort-Object -Property @{ Expression = { Get-Prop $_ 'runOrder' -1 } })
    $runnable = @($ordered | Where-Object { (Get-Prop $_ 'stage' '') -ne 'waiting' -and -not $stHeldAll.ContainsKey([string]$_.id) })
    $stHeldOrdered = @($ordered | Where-Object { $stHeldAll.ContainsKey([string]$_.id) }).Count -gt 0
    $stClashNext = $false
    if ($stShared -and $runnable.Count -gt 0) {
        $stLow0 = Get-Prop $runnable[0] 'runOrder' -1
        $stTied0 = @($runnable | Where-Object { (Get-Prop $_ 'runOrder' -1) -eq $stLow0 })
        $stClashNext = ($stTied0.Count -eq 1) -and $stMerge.Clash.ContainsKey([string]$runnable[0].id)
    }
    # ---- an ordered project: the walk names next, and the lines below print what it named
    $stWalk = $null
    $stSeq = $null
    $stOClash = @{}
    $script:OrderUnreached = $false
    if ($stOrdered) {
        $stSeq = Get-OrderSequence $state
        Write-OrderWarnings $stSeq $state
        if ($null -ne $stMerge) { $stOClash = $stMerge.OrderClash }
        $stMeIdW = if ($stMine) { [string](Get-Prop $stMe 'id' '') } else { '' }
        $stWalk = Get-OrderWalk $state $stSeq.Items $stHeld $stWsHeld $stOClash $stMine $stMeIdW $stRpHeld $stRpLater
        $stClashNext = $false
        $runnable = @()
        if ($null -ne $stWalk.Next -and $stWalk.Next.Kind -eq 'phase') { $runnable = @($stWalk.Next.Obj) }
    }
    if ($stConcluded) {
        # A concluded project names no next item, in either kind of project; the walk above has run,
        # so its warnings still print. The CONCLUDED line at the top says why there is no next: line.
    }
    elseif ($stOrdered -and $null -ne $stWalk.Next -and $stWalk.Next.Kind -ne 'phase') {
        Say "  next: $(Format-DerivedItem $stWalk.Next)"
    }
    elseif ($stOrdered -and $null -eq $stWalk.Next) {
        $stYou = if ($stMine) { ' you own' } else { '' }
        if ($stWalk.Held) { Say "  next: nothing runnable - every pending phase$stYou is waiting or waits on other work (see the waits on lines below)." }
        elseif ($stWalk.Waiting) { Say "  next: nothing runnable - every pending phase$stYou is waiting." }
        elseif ($stWalk.Skipped -or $script:OrderUnreached) { Say '  next: none named - the open work left has no place in the order (see the warnings above).' }
        elseif ($stMine) { Say '  next: nothing pending that you own.' }
        else { Say '  next: nothing pending.' }
    }
    elseif ($stClashNext) {
        $stC = $stMerge.Clash[[string]$runnable[0].id]
        Say -Act -Kind next-merge-clash "  next: none named - $($runnable[0].id) shares run order $($stC.Order) in $($stC.Ws) with $($stC.Others -join ', ') after a merge (see the warning above)."
    }
    elseif ($runnable.Count -gt 0) {
        # Run order is unique per WORKSTREAM (add-phase / revise-phase, exit 92), so two
        # workstreams can each hold a phase at the same order and this state cannot express
        # which of them runs first. When the lowest runnable tier holds more than one phase,
        # decline to name a winner rather than sorting one and announcing it.
        $lowOrder = Get-Prop $runnable[0] 'runOrder' -1
        $tiedLow  = @($runnable | Where-Object { (Get-Prop $_ 'runOrder' -1) -eq $lowOrder } | Sort-Object -Property id)
        $tiedWs   = @($tiedLow | ForEach-Object { Get-Prop $_ 'ws' '' } | Sort-Object -Unique)
        if ($tiedLow.Count -gt 1) {
            Say -Act -Kind next-ambiguous "  WARNING: next is ambiguous - $($tiedLow.Count) phases share the lowest run order $lowOrder, across $($tiedWs.Count) workstream(s)."
            Say -Act -Kind next-ambiguous -More '           Run order is unique per workstream, so this state cannot say which workstream runs first.'
            Say -Act -Kind next-ambiguous -More "           Read this project's declared cross-workstream order and run that. Candidates:"
            foreach ($cand in $tiedLow) { Say -Act -Kind next-ambiguous -More "             $($cand.id)  ($(Get-Prop $cand 'scope' ''))" }
        }
        else {
            Say "  next: $($runnable[0].id)$(Get-KindTag $runnable[0])  ($($runnable[0].scope))"
            # The fresh-session brief this phase already points at, written by add-phase and
            # revise-phase. Printed so a session opening cold does not re-derive what was
            # already written down.
            # Printed ONLY when set: an unset promptPath must add no line at all, or every
            # project that never used prompts gains a permanent empty row.
            $briefPath = Get-Prop $runnable[0] 'promptPath' ''
            if ($briefPath) {
                # Resolved against the project root recorded in state, never the current
                # directory - status is routinely run from a subfolder of the project.
                $briefFull = Join-Path $proj.Root $briefPath
                if (Test-Path -LiteralPath $briefFull) {
                    Say "        brief: $briefPath"
                }
                else {
                    # Marked actionable, so the session-start hook forwards it alone, without
                    # the next: line above it: the brief a resuming session would open is gone.
                    Say -Act -Kind brief-missing "        brief: $briefPath  (MISSING - no file at this path)"
                }
            }

            # The advisor question ledger, which open-question writes - and keel-run-phase
            # gate 6 and the orchestrator's gate table both REQUIRE it to be shown to the
            # human before they approve. State that is recorded and mandated must also be
            # readable by the instrument that demands it.
            #
            # The count only, and only for the phase a resuming session is about to open.
            # The entries themselves need -Phase, so the unscoped view does not grow with
            # the size of the ledger.
            #
            # Conditional on purpose (P16): a line that always fires trains the reader to
            # skip it, and a phase with no questions is the common case.
            #
            # Not marked actionable, so scripts/keel-session-start.ps1, which forwards only
            # what 'status -Actionable' prints, never forwards it, whatever its wording.
            $nextLedger = @(Get-Prop $runnable[0] 'questions' @())
            if ($nextLedger.Count -gt 0) {
                Say "        questions: $($nextLedger.Count) recorded - re-surfaced at the human gate. Read them: status -Phase $($runnable[0].id)"
            }

            # The friction ledger, which note-friction and new-iteration write, and which
            # keel-close-workstream calls the close's entire evidence base. Same shape
            # as the question ledger above ON PURPOSE: two ledgers rendered two different
            # ways is a second thing for every future reader to learn (charter P10).
            #
            # The count only, and only for the phase a resuming session is about to open.
            # The entries themselves need -Phase, so the unscoped view does not grow with
            # the size of the ledger - and a project's ledger can run to well over a hundred
            # items, so that is not a hypothetical bound.
            #
            # Conditional on purpose (P16): a line that always fires trains the reader to
            # skip it, and the silence is also what makes the check discriminate - a line
            # that fired unconditionally would pass a count test and fail the empty-phase
            # test.
            #
            # Not marked actionable, as the question line above. Counts and a pointer ONLY -
            # never entry text: friction detail is free prose written by earlier sessions, and
            # the per-phase listing that renders it is reached only with -Phase.
            $nextFriction = @(Get-Prop $runnable[0] 'friction' @())
            if ($nextFriction.Count -gt 0) {
                Say "        friction: $($nextFriction.Count) recorded - routed at close-out. Read them: status -Phase $($runnable[0].id)"
            }
        }
    }
    elseif ($stMine -and $stHeldOrdered) { Say '  next: nothing runnable - every pending phase you own is waiting or waits on other work (see the waits on lines below).' }
    elseif ($stMine -and $ordered.Count -gt 0) { Say '  next: nothing runnable - every pending phase you own is waiting.' }
    elseif ($stMine) { Say '  next: nothing pending that you own.' }
    elseif ($stHeldOrdered) { Say '  next: nothing runnable - every pending phase is waiting or waits on other work (see the waits on lines below).' }
    elseif ($ordered.Count -gt 0) { Say '  next: nothing runnable - every pending phase is waiting.' }
    else { Say '  next: nothing pending.' }

    # ---- what the chain above named, as data for -Report, from the same variables: nothing in a
    # concluded project, after a merge clash on next or on a tie; otherwise the walk's item, or the
    # one lowest runnable phase. The tie set is the one the chain printed as ambiguous.
    $jrOthers = New-Object System.Collections.ArrayList
    $jrUnowned = New-Object System.Collections.ArrayList
    $jrTied = @()
    $jrNext = $null
    if (-not $stConcluded) {
        if ($stOrdered) {
            if ($null -ne $stWalk.Next) { $jrNext = [ordered]@{ kind = [string]$stWalk.Next.Kind; id = [string]$stWalk.Next.Id } }
        }
        elseif (-not $stClashNext -and $runnable.Count -gt 0) {
            $jrLow = Get-Prop $runnable[0] 'runOrder' -1
            $jrTied = @($runnable | Where-Object { (Get-Prop $_ 'runOrder' -1) -eq $jrLow } | Sort-Object -Property id)
            if ($jrTied.Count -eq 1) { $jrNext = [ordered]@{ kind = 'phase'; id = [string]$runnable[0].id } }
        }
    }

    # ---- everyone else's next, in a project that shares its progress: one line, each other person
    # who owns a pending phase, by name, by the same rule. Silent when nobody else does, and in a
    # concluded project, which names no one's next.
    if ($stMine -and -not $stConcluded) {
        $stOthers = New-Object System.Collections.Generic.List[string]
        $stMeId = [string](Get-Prop $stMe 'id' '')
        foreach ($stPe in @($script:SpCtx[$proj.Slug].People | Sort-Object -Property @{ Expression = { [string](Get-Prop $_ 'name' '') } }, id)) {
            $stPeId = [string](Get-Prop $stPe 'id' '')
            if ($stPeId -ceq $stMeId) { continue }
            $stTheirs = @($pending | Where-Object { [string](Get-Prop $_ 'owner' '') -ceq $stPeId })
            # In an ordered project a person owning no pending phase may still own a close-out (the
            # derived 'close W<n>' belongs to the owner of W<n>.0), so the walk is asked too.
            $stTheirWalk = $null
            if ($stOrdered) { $stTheirWalk = Get-OrderWalk $state $stSeq.Items $stHeld $stWsHeld $stOClash $true $stPeId $stRpHeld $stRpLater }
            if ($stTheirs.Count -eq 0 -and ($null -eq $stTheirWalk -or $null -eq $stTheirWalk.Next)) { continue }
            $stTheirText = if ($stOrdered) { Get-OrderNextText $stTheirWalk } else { Get-SpNextText $stTheirs $stMerge.Clash $stHeldAll }
            $stOthers.Add("$(Get-Prop $stPe 'name' '?') ($stPeId): $stTheirText")
            [void]$jrOthers.Add([ordered]@{ person = $stPeId; name = [string](Get-Prop $stPe 'name' '?'); text = [string]$stTheirText; ids = @(Get-PlanIds ([string]$stTheirText)) })
        }
        if ($stOthers.Count -gt 0) { Say "  others: $($stOthers -join '; ')" }
        # The derived items of the walk belong to nobody, so everyone is shown them, on one line.
        if ($stOrdered -and $stWalk.Derived.Count -gt 0) {
            Say "  unowned: $((@($stWalk.Derived | ForEach-Object { Format-DerivedItem $_ -FdShort })) -join '; ')"
            foreach ($jrD in $stWalk.Derived) { [void]$jrUnowned.Add([ordered]@{ kind = [string]$jrD.Kind; id = [string]$jrD.Id; text = (Format-DerivedItem $jrD -FdShort) }) }
        }
    }

    # ---- each STARTED phase a re-plan holds, in table order: where it stands and when it resumes. A
    # held phase still at 'planned' has nothing to resume, and its table row already says it is held.
    foreach ($stRh in @($phases | Where-Object { $stRpHeld.ContainsKey([string]$_.id) -and [string](Get-Prop $_ 'stage' '') -ne 'planned' } | Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)) {
        $stRhBy = $stRpHeld[[string]$stRh.id]
        Say "  $($stRh.id) is held at $(Get-Prop $stRh 'stage' '?') by re-plan $stRhBy; it resumes there once $stRhBy is delivered."
    }

    # ---- what each held phase waits on, in table order, everyone's: one line per need not met.
    # A need on work abandoned can never be met, and needed work revised after the need was declared
    # may no longer give what was needed; both lines, and a need naming nothing on this copy, are
    # marked actionable, so keel-session-start.ps1 forwards them to a resuming session. A plain
    # 'waits on' line is not. Silent when no phase has a need not met.
    foreach ($stHp in @($pending | Where-Object { $stHeld.ContainsKey([string]$_.id) } | Sort-Object -Property @{ Expression = { $x = Get-Prop $_ 'runOrder' -1; if ($x -lt 0) { 9999 } else { $x } } }, id)) {
        $stHpId = [string]$stHp.id
        foreach ($stHn in $stHeld[$stHpId]) {
            $stHnId = [string](Get-Prop $stHn.Need 'id' '')
            switch ($stHn.State.Kind) {
                'waiting' {
                    Say "  $stHpId waits on $($stHn.State.Text)"
                    if ($stHn.State.Revised) {
                        Say -Act -Kind phase-need-revised "  WARNING: $stHpId needs $stHnId, which was revised after the need was declared ($(Format-LocalStamp (Get-Prop $stHn.Need 'at' '?'))). Check the need still holds, then re-declare it with revise-phase -Needs."
                    }
                }
                'never' {
                    $stRest = @(@(Get-NeedIds $stHp) | Where-Object { $_ -ne $stHnId })
                    $stRestText = if ($stRest.Count -gt 0) { $stRest -join ',' } else { 'none' }
                    Say -Act -Kind phase-need-abandoned "  WARNING: $stHpId needs $($stHn.State.Text), which was abandoned, so the need can never be met. Re-declare $stHpId's needs without it: revise-phase -Phase $stHpId -Needs $stRestText."
                }
                default { Say -Act -Kind phase-need-missing "  $stHpId waits on $($stHn.State.Text), which names no phase or workstream on this copy." }
            }
        }
    }
    # ---- and what each held workstream waits on, the same way. Silent when none has a need.
    if ($stWsHeld.Count -gt 0) { Write-WsNeedLines $stWsHeld $state }

    # ---- the handoff the LAST session wrote for this one
    Write-HandoffLine $proj $state

    # ---- escalations
    $esc = @($phases | Where-Object { (Get-Prop $_ 'stage' '') -eq 'escalated' })
    if ($esc.Count -gt 0) {
        Say -Act -Kind escalated "  STOP: $($esc.Count) phase(s) escalated after hitting the iteration cap: $(($esc | ForEach-Object { $_.id }) -join ', ')"
        Say -Act -Kind escalated -More '        Surface this to the human before doing anything else. Do not quietly retry.'
    }

    # ---- a verify verdict whose bound material has moved
    # One line per in-flight phase, printed with or without -Brief. Each line is marked
    # actionable, so scripts/keel-session-start.ps1 forwards it - deliberately: a resuming session
    # is the one that must see it. Silent, and no git call, for a phase with no binding (P16).
    foreach ($bindPh in @($phases | Where-Object { @('delivered', 'abandoned', 'handed-over') -notcontains (Get-Prop $_ 'stage' '') })) {
        Write-BindStatusLine $proj $bindPh $state
    }

    # ---- a helper dispatch opened and never closed: its check never ran
    Write-DispatchStatusLines $proj

    # ---- time (P19)
    $today = (Get-Date).Date
    $overdue = @($phases | Where-Object {
        $d = Get-Prop $_ 'due' ''
        # An abandoned phase is never overdue: its due date can no longer be met or missed,
        # and listing it forever teaches the reader to skip this line.
        $d -and (Get-Prop $_ 'stage' '') -notin @('delivered', 'abandoned', 'handed-over') -and ([datetime]::ParseExact($d, 'yyyy-MM-dd', $null) -lt $today)
    })
    # Neither line in a concluded project: nobody will act on a due date or a review date there.
    if ($overdue.Count -gt 0 -and -not $stConcluded) {
        Say -Act -Kind overdue "  OVERDUE: $(($overdue | ForEach-Object { "$($_.id) (due $(Get-Prop $_ 'due' ''))" }) -join ', ')"
    }
    $dueReview = @($phases | Where-Object {
        (Get-Prop $_ 'stage' '') -eq 'waiting' -and (Get-Prop $_ 'reviewOn' '') -and
        ([datetime]::ParseExact((Get-Prop $_ 'reviewOn' ''), 'yyyy-MM-dd', $null) -le $today)
    })
    if ($dueReview.Count -gt 0 -and -not $stConcluded) {
        Say -Act -Kind chase "  CHASE: $(($dueReview | ForEach-Object { "$($_.id) waiting on $(Get-Prop $_ 'waitingOn' '?') since review date $(Get-Prop $_ 'reviewOn' '')" }) -join '; ')"
    }

    # ---- N/A census - how many gates have been waived
    $naCount = 0
    foreach ($p in $phases) {
        $gateObj = Get-Prop $p 'gates' $null
        if ($null -ne $gateObj) {
            foreach ($gp in @($gateObj.PSObject.Properties)) {
                if ((Get-Prop $gp.Value 'verdict' '') -eq 'N/A') { $naCount++ }
            }
        }
    }
    if ($naCount -gt 0) { Say "  N/A census: $naCount gate(s) waived across this project." }

    # ---- commits that have never left this machine
    # Immediately above the signals block on purpose: both answer "has this left the
    # machine", one for code and one for signals, and they belong next to each other.
    Write-UnpushedCommitsLine $proj $cfg

    # ---- open signals filed from this project (P16: only when non-zero)
    # The count alone is not enough. OPEN and UNPUSHED are independent, and the operator's
    # question is always "has this left the machine" - so the line answers it in both
    # directions rather than printing a number that invites the wrong inference.
    $open = @(Get-Signals -Slug $proj.Slug -FilterKind '' | Where-Object { $_.state -eq 'OPEN' })
    if ($open.Count -gt 0) {
        $unpushedOpen = @($open | Where-Object { $null -eq (Get-Prop $_ 'issue' $null) })
        if ($unpushedOpen.Count -gt 0) {
            # Name signals-push only when it can work. With no destination it refuses,
            # and this line is marked actionable, so keel-session-start.ps1 forwards it every session: a pointer at a
            # command that cannot run would be a dead end printed forever.
            $sigLead = "  $($open.Count) open signal(s) filed from this project and not yet triaged in keel; $($unpushedOpen.Count) NOT yet pushed - those exist only on this machine."
            if ($null -ne (Get-SignalsDestination)) {
                Say -Act -Kind signals-open "$sigLead Run: keel-state.ps1 signals-push"
            }
            else {
                Say -Act -Kind signals-open "$sigLead No report destination is chosen, so they stay here; to send them, choose one: keel-state.ps1 signals-target -Repo owner/name"
            }
        }
        else {
            Say -Act -Kind signals-open "  $($open.Count) open signal(s) filed from this project and not yet triaged in keel; all pushed as GitHub issues."
        }
    }

    # ---- items sent to and from this project and not yet answered (P16: only when non-zero)
    # Beside the signal lines, the other store this machine keeps for every project.
    Write-ItemLines $proj.Slug

    # ---- the advisor question ledger in full, scoped to one phase
    #
    # -Phase is OPTIONAL here and is bound by the shared param() block. Reading it here adds
    # a reader, not a parameter: every invocation without it keeps its exact behaviour and
    # no in-flight project is stranded, which is what makes this a widening rather than a
    # tightening (charter P24).
    #
    # ADDITIVE, not short-circuiting like -Json above. A session runs this at the human
    # gate, where it must still see STOP:, OVERDUE:, CHASE: and the P24 drift warning
    # printed above - status is the resume mechanism and those lines are why. Suppressing
    # them to render a tidier ledger would trade the gate for the presentation of it.
    #
    # Silent when the phase has none (P16). That silence is also what makes the check
    # discriminate: a stub that always rendered a heading would pass a count test and fail
    # this one.
    #
    # CAUTION, if this output is ever routed anywhere new. These lines echo recorded
    # question and answer text VERBATIM, so they can contain any substring at all -
    # including a WARNING: or any other word a reader acts on. None of these lines is marked
    # actionable, so 'status -Actionable', which scripts/keel-session-start.ps1 runs, prints none
    # of them, with or without -Phase.
    if ($Phase) {
        # Validated and looked up at the top of this block, above the early returns.
        # Not re-asserted here: one home for the check, or the two copies drift (charter P10).
        $ledger = @(Get-Prop $qPhase 'questions' @())
        if ($ledger.Count -gt 0) {
            if (-not $stQuiet) { Write-Output '' }
            Say "  questions on $($qPhase.id) - $($ledger.Count) recorded, re-surfaced at the human gate:"
            $qNum = 0
            foreach ($q in $ledger) {
                $qNum++
                Say "    $qNum. [$(Format-LocalStamp (Get-Prop $q 'at' '?'))] $(Get-Prop $q 'question' '?')"
                $qAnswer = Get-Prop $q 'answer' ''
                if ($qAnswer) { Say "       -> answered by $(Get-Prop $q 'resolvedBy' 'agent'): $qAnswer" }
                else          { Say '       -> OPEN, no answer recorded.' }
            }
        }

        # The friction ledger for this phase, the one keel-close-workstream Step 2 names
        # instead of dumping the whole state as JSON. Kind and timestamp on the numbered
        # line, detail beneath it. Silent when the phase has none, like the question ledger
        # above (P16).
        #
        # CAUTION, identical to the block above and for the identical reason. These lines
        # echo recorded friction detail VERBATIM, so they can contain any substring at all,
        # including a WARNING: or any other word a reader acts on. None of these lines is marked
        # actionable, so 'status -Actionable' prints none of them.
        $fLedger = @(Get-Prop $qPhase 'friction' @())
        if ($fLedger.Count -gt 0) {
            if (-not $stQuiet) { Write-Output '' }
            Say "  friction on $($qPhase.id) - $($fLedger.Count) recorded, routed at close-out:"
            $fNum = 0
            foreach ($fr in $fLedger) {
                $fNum++
                Say "    $fNum. [$(Format-LocalStamp (Get-Prop $fr 'at' '?'))] $(Get-Prop $fr 'kind' '?')"
                $fDetail = Get-Prop $fr 'detail' ''
                if ($fDetail) { Say "       -> $fDetail" }
                else          { Say '       -> no detail recorded.' }
            }
        }

        # Corrections to a delivered phase. The same CAUTION as the two blocks above:
        # verbatim text, and no line of it is marked actionable. Silent when none.
        $cLedger = @(Get-Prop $qPhase 'corrections' @())
        if ($cLedger.Count -gt 0) {
            if (-not $stQuiet) { Write-Output '' }
            Say "  corrections on $($qPhase.id) - $($cLedger.Count) recorded:"
            $cNum = 0
            foreach ($cItem in $cLedger) {
                $cNum++
                Say "    $cNum. [$(Format-LocalStamp (Get-Prop $cItem 'at' '?'))] $(Get-Prop $cItem 'text' '?')"
            }
        }
    }

    if ($Report) {
        $jrCtx = @{
            Slug = $proj.Slug; Pending = $pending; Next = $jrNext; Concluded = $stConcluded; Ordered = $stOrdered
            Mine = $stMine; MeId = $(if ($stMine) { [string](Get-Prop $stMe 'id' '') } else { '' })
            Held = $stHeld; WsHeld = $stWsHeld; RpHeld = $stRpHeld; RpLater = $stRpLater; Merge = $stMerge; Seq = $stSeq
            Orphans = $(if ($stOrdered) { @(Get-OrderOrphans $state) } else { @() }); Tied = $jrTied
            ClashFirst = $(if ($stClashNext) { [string]$runnable[0].id } else { '' })
        }
        $jrUnfinished = @(Get-PhaseReasons $jrCtx)
        Write-StatusReport $proj $state $jrStateJson $stShared $jrNext @($jrOthers.ToArray()) @($jrUnowned.ToArray()) $jrUnfinished $stMe
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'tree' {
    $proj  = Resolve-ProjectOrFail -StartPath $Path
    $state = Read-State $proj.Slug
    $nodes = @(Get-Nodes $state)

    Say "$($state.project) - $($state.title)"
    # The read-time check after a merge, as 'status' prints it: a tree drawn from a broken whole
    # says so above the tree.
    if (Test-SharedProgress $proj.Slug) {
        foreach ($trLine in @((Get-SpMergeProblems $proj.Slug $state).Lines)) { Say "  WARNING: after a merge, $trLine" }
    }
    foreach ($g in @(Get-GoalList $state)) {
        $mark = if ((Get-Prop $g 'status' 'OPEN') -eq 'UNADDRESSED') { '  [UNADDRESSED]' } else { '' }
        # A reworded goal says so, with the date of its last revision; one never reworded prints
        # what it always did.
        $trRevs = @(@(Get-Prop $g 'revisions' @()) | Where-Object { $null -ne $_ })
        $trRew = ''
        if ($trRevs.Count -gt 0) { $trRew = '  (reworded ' + (Format-LocalDate (Get-Prop $trRevs[$trRevs.Count - 1] 'at' '')) + ')' }
        Write-Output ("  {0}  {1}{2}{3}" -f $g.id, $g.text, $mark, $trRew)
    }
    Write-Output ''
    # Positions in the order, empty in a project that places nothing, so its tree is what it was.
    $trPos = (Get-OrderSequence $state).Pos

    function Show-Node {
        param($State, $NodeId, [int]$Depth)
        $pad = '  ' + ('   ' * $Depth)
        foreach ($n in @(Get-Nodes $State | Where-Object { (Get-Prop $_ 'parent' '') -eq $NodeId })) {
            $gl = @(Get-Prop $n 'goals' @())
            $gs = if ($gl.Count -gt 0) { '  -> ' + ($gl -join ',') } else { '' }
            $stMark = ''
            if ($n.role -eq 'workstream') {
                $stVal = Get-Prop $n 'status' ''
                if ($stVal) {
                    # closedAt stays as history on a workstream closed and later abandoned, so it
                    # is not the date of this status.
                    $closed = if ($stVal -eq 'ABANDONED') { Get-Prop $n 'abandonedAt' '' } else { Get-Prop $n 'closedAt' '' }
                    $when   = if ($closed) { ' ' + (Format-LocalDate $closed) } else { '' }
                    $stMark = "  [$stVal$when]"
                }
            }
            $trPosMark = ''
            $trWsNeeds = ''
            if ($n.role -eq 'workstream') {
                if ($trPos.ContainsKey([string]$n.id)) { $trPosMark = "  #$($trPos[[string]$n.id])" }
                $trWsNeedIds = @(Get-NeedIds $n)
                if ($trWsNeedIds.Count -gt 0) { $trWsNeeds = "  needs: $($trWsNeedIds -join ', ')" }
            }
            $trRole = [string]$n.role
            if ($trRole -eq 'workstream' -and (Get-WsKind $n) -eq 'planning') { $trRole = 'workstream, planning' }
            Write-Output ("{0}{1} [{2}] {3}{4}{5}{6}{7}" -f $pad, $n.id, $trRole, $n.title, $gs, $stMark, $trPosMark, $trWsNeeds)
            if ($n.role -eq 'workstream' -and (Get-Prop $n 'status' '') -eq 'ABANDONED') {
                Write-Output ("{0}     abandoned: {1}" -f $pad, (Get-Prop $n 'abandonedReason' ''))
            }
            if ($n.role -eq 'epic') {
                # An epic holds no order; it is shown at its first unfinished workstream's position.
                $trFrom = ''
                $trKids = @(@(Get-WsDescendants $State ([string]$n.id)) | Where-Object { $trPos.ContainsKey([string]$_.id) } | ForEach-Object { [int]$trPos[[string]$_.id] } | Sort-Object)
                if ($trKids.Count -gt 0) { $trFrom = "   order: from #$($trKids[0])" }
                Write-Output ("{0}     groups: {1}{2}" -f $pad, (Get-Prop $n 'groups' ''), $trFrom)
                Show-Node -State $State -NodeId $n.id -Depth ($Depth + 1)
            }
            else {
                foreach ($p in @(Get-Phases $State | Where-Object { $_.ws -eq $n.id } | Sort-Object -Property @{ Expression = { Get-Prop $_ 'runOrder' -1 } })) {
                    $trEx = Get-PhaseLineExtras $p $proj.Slug
                    $trNeedIds = @(Get-NeedIds $p)
                    $trNeeds = if ($trNeedIds.Count -gt 0) { "  needs: $($trNeedIds -join ', ')" } else { '' }
                    $trPhPos = if ($trPos.ContainsKey([string]$p.id)) { "  #$($trPos[[string]$p.id])" } else { '' }
                    $trKind = if ((Get-PhaseKind $p) -ne 'deliver') { "  kind:$(Get-PhaseKind $p)" } else { '' }
                    Write-Output ("{0}   {1} [phase] {2}  actor:{3}  {4}{5}{9}{6}{7}{8}" -f $pad, $p.id, $p.scope, (Get-Prop $p 'actor' '?'), (Get-Prop $p 'stage' '?'), $trEx.Stage, $trNeeds, $trEx.Owner, $trPhPos, $trKind)
                    foreach ($cItem in @(Get-Prop $p 'corrections' @())) {
                        Write-Output ("{0}      correction {1}: {2}" -f $pad, (Format-LocalDate (Get-Prop $cItem 'at' '')), (Get-Prop $cItem 'text' ''))
                    }
                }
            }
        }
    }
    Show-Node -State $state -NodeId '' -Depth 0
    exit 0
}

# --------------------------------------------------------------------------- #
'goal-coverage' {
    $proj  = Resolve-ProjectOrFail -StartPath $Path
    $state = Read-State $proj.Slug
    $nodes = @(Get-Nodes $state)

    foreach ($g in @(Get-GoalList $state)) {
        $claimants = @($nodes | Where-Object { (Test-WsClaiming $_) -and @(Get-Prop $_ 'goals' @()) -contains $g.id })
        $goalStatus = Get-Prop $g 'status' 'OPEN'
        if ($claimants.Count -gt 0) {
            Write-Output ("{0}  CLAIMED by {1}: {2}" -f $g.id, $claimants.Count, (($claimants | ForEach-Object { $_.id }) -join ', '))
        }
        elseif ($goalStatus -eq 'UNADDRESSED') {
            Write-Output ("{0}  UNADDRESSED (declared): {1}" -f $g.id, (Get-Prop $g 'statusReason' ''))
        }
        else {
            Write-Output ("{0}  UNCLAIMED - no workstream points at this and it is not marked UNADDRESSED (charter P22)" -f $g.id)
        }
    }
    exit 0
}

# --------------------------------------------------------------------------- #
# The order between workstreams (see the order section). With no arguments it prints the sequence
# and writes nothing. -Id <item> with one of -Before, -After, -First or -Last moves one unfinished
# workstream or phase, or an epic's unfinished workstreams as one block, between its neighbours, and
# rewrites no other record. -Set <ids> places workstreams and phases in the order given, and must
# list every unfinished item already placed. Order belongs to no one: no owner is asked.
'order' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    $orHow = @()
    if ($PSBoundParameters.ContainsKey('Before')) { $orHow += 'Before' }
    if ($PSBoundParameters.ContainsKey('After')) { $orHow += 'After' }
    if ($First) { $orHow += 'First' }
    if ($Last) { $orHow += 'Last' }

    # ---- -Set: many at once
    if ($PSBoundParameters.ContainsKey('Set')) {
        if ($Id -or $orHow.Count -gt 0) { Fail 90 "-Set places many items at once and stands alone: name no -Id, -Before, -After, -First or -Last with it. Nothing was written." }
        $state = Read-State $proj.Slug -ForWrite
        $orIds = New-Object System.Collections.Generic.List[string]
        foreach ($orI in @(Split-Csv $Set)) {
            if ($orIds.Contains($orI)) { Fail 90 "-Set names '$orI' twice. Each item takes one place. Nothing was written." }
            $orIds.Add($orI)
        }
        if ($orIds.Count -eq 0) { Fail 90 "-Set names no id. Give workstream and phase ids in the order they run, comma-separated. Nothing was written." }
        $orObjs = New-Object System.Collections.Generic.List[object]
        foreach ($orI in $orIds) {
            if ($orI -cmatch '^W\d+$') {
                $orN = Find-Node $state $orI
                if ($null -eq $orN) { Fail 94 "-Set '$orI' names no workstream. Nothing was written." }
                if ([string](Get-Prop $orN 'role' '') -ne 'workstream') { Fail 90 "-Set '$orI' is a $($orN.role), not a workstream. Nothing was written." }
                if (Test-WsFinished $orN) { Fail 90 "-Set '$orI' is $(Get-Prop $orN 'status' ''), so it has no place left to take. Nothing was written." }
                $orObjs.Add($orN)
            }
            elseif ($orI -cmatch '^W\d+\.\d+[a-z]?$') {
                $orP = Find-Phase $state $orI
                if ($null -eq $orP) { Fail 94 "-Set '$orI' names no phase. Nothing was written." }
                if (Test-NeedFinished $orP) { Fail 90 "-Set '$orI' is $(Get-Prop $orP 'stage' ''), so it has no place left to take. Nothing was written." }
                $orObjs.Add($orP)
            }
            elseif ($orI -cmatch '^E\d+$') {
                if ($null -eq (Find-Node $state $orI)) { Fail 94 "-Set '$orI' names no epic. Nothing was written." }
                Fail 90 "-Set '$orI' is an epic, which holds no place of its own: list its workstreams, or move them as a block with order -Id $orI -Before <id>. Nothing was written."
            }
            else { Fail 90 "-Set '$orI' is not a workstream or phase id. Expected W<n> or W<n>.<p>. Nothing was written." }
        }
        $orMissing = @(@((Get-OrderSequence $state).Items) | Where-Object { -not $orIds.Contains($_.Id) } | ForEach-Object { $_.Id })
        if ($orMissing.Count -gt 0) {
            Fail 90 "-Set must list every unfinished item already placed, so none loses its place without being named. Missing: $($orMissing -join ', '). Add them where they belong, or move items one at a time with order -Id. Nothing was written."
        }
        for ($orK = 0; $orK -lt $orObjs.Count; $orK++) { Set-Prop $orObjs[$orK] 'order' ([decimal]($orK + 1)) }
        Write-State $proj.Slug $state
        $orPos = (Get-OrderSequence $state).Pos
        Say "Set the order: $((@($orIds | ForEach-Object { "#$($orPos[$_]) $_" })) -join ', ')."
        exit 0
    }

    # ---- -Id: one item, or an epic's workstreams, between its neighbours
    if ($Id -or $orHow.Count -gt 0) {
        Require-Param $Id 'Id'
        if ($orHow.Count -ne 1) { Fail 90 "order -Id takes exactly one of -Before <id>, -After <id>, -First or -Last$(if ($orHow.Count -gt 1) { "; it was given $($orHow -join ' and ')" }). Nothing was written." }
        $state = Read-State $proj.Slug -ForWrite
        $orBlock = New-Object System.Collections.Generic.List[object]
        $orWhat = ''
        if ($Id -cmatch '^W\d+$') {
            $orN = Find-Node $state $Id
            if ($null -eq $orN) { Fail 94 "Workstream '$Id' does not exist." }
            if ([string](Get-Prop $orN 'role' '') -ne 'workstream') { Fail 90 "'$Id' is a $($orN.role), not a workstream." }
            if (Test-WsFinished $orN) { Fail 90 "Workstream '$Id' is $(Get-Prop $orN 'status' ''), so it has no place left to take. Nothing was written." }
            $orBlock.Add($orN)
        }
        elseif ($Id -cmatch '^W\d+\.\d+[a-z]?$') {
            $orP = Find-Phase $state $Id
            if ($null -eq $orP) { Fail 94 "Phase '$Id' does not exist." }
            if (Test-NeedFinished $orP) { Fail 90 "Phase '$Id' is $(Get-Prop $orP 'stage' ''), so it has no place left to take. Nothing was written." }
            $orBlock.Add($orP)
        }
        elseif ($Id -cmatch '^E\d+$') {
            $orE = Find-Node $state $Id
            if ($null -eq $orE) { Fail 94 "Epic '$Id' does not exist." }
            if ([string](Get-Prop $orE 'role' '') -ne 'epic') { Fail 90 "'$Id' is a $($orE.role), not an epic." }
            $orMembers = @(Get-WsDescendants $state $Id)
            if ($orMembers.Count -eq 0) { Fail 90 "Epic '$Id' holds no unfinished workstream, so there is nothing to move. Nothing was written." }
            $orUnplaced = @($orMembers | Where-Object { $null -eq (Get-OrderValue $_) } | ForEach-Object { [string]$_.id })
            if ($orUnplaced.Count -gt 0) {
                Fail 90 "Epic '$Id' holds workstream(s) with no place in the order yet: $($orUnplaced -join ', '). A block keeps its workstreams' order among themselves, which these do not have; place them first, or use order -Set. Nothing was written."
            }
            foreach ($orM in @($orMembers | Sort-Object -Property @{ Expression = { Get-OrderValue $_ } }, id)) { $orBlock.Add($orM) }
            $orWhat = "$Id's workstream(s) "
        }
        else { Fail 90 "-Id '$Id' is not a workstream, phase or epic id. Expected W<n>, W<n>.<p> or E<n>." }

        $orBlockIds = @{}
        foreach ($orB in $orBlock) { $orBlockIds[[string]$orB.id] = $true }
        $orRest = @(@((Get-OrderSequence $state).Items) | Where-Object { -not $orBlockIds.ContainsKey($_.Id) })
        $orLo = $null; $orHi = $null; $orTarget = ''
        if ($orHow[0] -eq 'First') { if ($orRest.Count -gt 0) { $orHi = $orRest[0].Order } }
        elseif ($orHow[0] -eq 'Last') { if ($orRest.Count -gt 0) { $orLo = $orRest[$orRest.Count - 1].Order } }
        else {
            $orTarget = if ($orHow[0] -eq 'Before') { $Before } else { $After }
            if ($orBlockIds.ContainsKey($orTarget)) { Fail 90 "-$($orHow[0]) '$orTarget' is one of the items being moved. Nothing was written." }
            $orT = @($orRest | Where-Object { $_.Id -ceq $orTarget })
            if ($orT.Count -eq 0) {
                if ($null -eq (Find-Node $state $orTarget) -and $null -eq (Find-Phase $state $orTarget)) { Fail 94 "-$($orHow[0]) '$orTarget' names no workstream or phase." }
                Fail 90 "-$($orHow[0]) '$orTarget' has no place in the order (it is finished, not placed, or an epic), so nothing can go beside it. Nothing was written."
            }
            $orTo = $orT[0].Order
            if ($orHow[0] -eq 'Before') {
                $orHi = $orTo
                foreach ($orIt in $orRest) { if ($orIt.Order -lt $orTo) { $orLo = $orIt.Order } }
            }
            else {
                $orLo = $orTo
                foreach ($orIt in $orRest) { if ($orIt.Order -gt $orTo) { $orHi = $orIt.Order; break } }
            }
        }
        $orVals = @(Get-OrderBetween $orLo $orHi $orBlock.Count)
        for ($orK = 0; $orK -lt $orBlock.Count; $orK++) { Set-Prop $orBlock[$orK] 'order' $orVals[$orK] }
        Write-State $proj.Slug $state
        $orPos = (Get-OrderSequence $state).Pos
        $orAt = (@($orBlock | ForEach-Object { "$($_.id) at #$($orPos[[string]$_.id])" })) -join ', '
        $orWhere = switch ($orHow[0]) { 'First' { 'first' } 'Last' { 'last' } 'Before' { "before $orTarget" } default { "after $orTarget" } }
        Say "Placed $orWhat$orAt, $orWhere."
        exit 0
    }

    # ---- no arguments: the sequence, read only
    $state = Read-State $proj.Slug
    if (-not (Test-ProjectOrdered $state)) {
        Say "order of $($state.project) - nothing is placed, so status names next as it always has. Adopt an order with: order -Set <ids in order>"
        exit 0
    }
    $orSeq = Get-OrderSequence $state
    $orItems = @($orSeq.Items)
    $orPhHeld = Get-HeldPhases $state $proj.Slug @(@(Get-Phases $state) | Where-Object { -not (Test-NeedFinished $_) })
    $orWsHeld = Get-WsNeedHeld $state $proj.Slug
    $orWsCount = @($orItems | Where-Object { $_.Kind -eq 'ws' }).Count
    Say "order of $($state.project) - $orWsCount unfinished workstream(s), $($orItems.Count - $orWsCount) placed phase(s)"
    foreach ($orIt in $orItems) {
        $orLabel = if ($orIt.Kind -eq 'ws') { [string](Get-Prop $orIt.Obj 'title' '') } else { [string](Get-Prop $orIt.Obj 'scope' '') }
        if ($orLabel.Length -gt 40) { $orLabel = $orLabel.Substring(0, 37) + '...' }
        $orUnder = if ($orIt.Kind -eq 'ws') { [string](Get-Prop $orIt.Obj 'parent' '') } else { [string](Get-Prop $orIt.Obj 'ws' '') }
        if (-not $orUnder) { $orUnder = 'root' }
        Write-Output ("  {0,-4} {1,-6} {2,-41} {3,-7} next item: {4}" -f "#$($orIt.Pos)", $orIt.Id, $orLabel, "($orUnder)", (Get-OrderItemText $state $orIt $orPhHeld $orWsHeld))
    }
    $script:OrderUnreached = $false
    Write-OrderWarnings $orSeq $state
    exit 0
}

# --------------------------------------------------------------------------- #
'add-goal' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-GoalId $Id
    Require-Param $Text 'Text'
    $state = Read-State $proj.Slug -ForWrite
    $dupe = @(@(Get-GoalList $state) | Where-Object { $_.id -eq $Id })
    if ($dupe.Count -gt 0) { Fail 90 "Goal '$Id' already exists." }

    $g = [pscustomobject]@{ id = $Id; text = $Text; status = 'OPEN'; created = (Now) }
    $arr = @(Get-GoalList $state); $arr += $g; Set-Prop $state 'goals' $arr
    Write-State $proj.Slug $state
    Say "Added goal $Id."
    exit 0
}

# --------------------------------------------------------------------------- #
# P22 says a goal is claimed OR marked UNADDRESSED, and 'status' and 'goal-coverage'
# both report against that token, so something must be able to write it. Without it
# the only way to clear the warning would be to invent a workstream for a goal
# correctly not being worked yet - worse than the warning, and it trains the reader
# to skim the line (P16). The reason is mandatory: an undeclared UNADDRESSED is the
# silence P22 exists to break.
'set-goal-status' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-GoalId $Id
    Require-Param $Status 'Status'
    $wanted = $Status.ToUpper()
    Assert-Enum $wanted $GoalStatuses 'Status'

    $state = Read-State $proj.Slug -ForWrite
    $arr = @(Get-GoalList $state)
    $target = @($arr | Where-Object { $_.id -eq $Id })
    if ($target.Count -eq 0) { Fail 98 "Goal '$Id' does not exist in this project. Add it with add-goal first." }
    $g = $target[0]

    if ($wanted -eq 'UNADDRESSED') {
        if ([string]::IsNullOrWhiteSpace($Detail)) {
            Fail 95 "-Detail is required to mark a goal UNADDRESSED. Say WHY no workstream claims it - 'the workstream that would decompose it (W1.3) has not run' is an answer; silence is what P22 exists to break."
        }
        # A goal a workstream already points at is claimed, and goal-coverage would
        # report CLAIMED regardless - so the mark would be a lie sitting in state.
        $claimants = @(@(Get-Nodes $state) | Where-Object { (Test-WsClaiming $_) -and @(Get-Prop $_ 'goals' @()) -contains $Id })
        if ($claimants.Count -gt 0) {
            Fail 98 ("Goal '$Id' is already claimed by " + (($claimants | ForEach-Object { $_.id }) -join ', ') + ". A claimed goal is not unaddressed (charter P22).")
        }
    }

    Set-Prop $g 'status' $wanted
    if ($wanted -eq 'UNADDRESSED') { Set-Prop $g 'statusReason' $Detail }
    else                           { Set-Prop $g 'statusReason' $null }
    Set-Prop $g 'statusSetAt' (Now)
    Set-Prop $state 'goals' $arr
    Write-State $proj.Slug $state

    if ($wanted -eq 'UNADDRESSED') { Say "Goal $Id marked UNADDRESSED: $Detail" }
    else                           { Say "Goal $Id set back to OPEN. It now needs a workstream to claim it (charter P22)." }
    exit 0
}

# --------------------------------------------------------------------------- #
# A project that is over says so. Without this verb the project's 'status' field read 'active' for
# good, so a finished project's status kept naming next work and listing overdue and chase lines
# that nobody would act on, and list could not tell it from a live one. The field and its two
# companions take the names a goal's status uses. While a project is concluded, status opens with
# a CONCLUDED line and names no next item and no overdue or chase line, and list marks the row;
# no verb is refused, so work recorded afterwards is still recorded. -Reopen sets it back to
# active. The reason is mandatory either way (95), checked before anything is read for writing.
'conclude-project' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    if ([string]::IsNullOrWhiteSpace($Detail)) {
        if ($Reopen) { Fail 95 "-Detail is required: say why the project is reopened. Nothing was written." }
        Fail 95 "-Detail is required: say why the project is concluded. Nothing was written."
    }
    $state = Read-State $proj.Slug -ForWrite
    $cpWas = [string](Get-Prop $state 'status' 'active')
    $cpTo = if ($Reopen) { 'active' } else { 'concluded' }
    Set-Prop $state 'status' $cpTo
    Set-Prop $state 'statusReason' $Detail
    Set-Prop $state 'statusSetAt' (Now)
    Write-State $proj.Slug $state
    if ($Reopen) { Say "Project '$($proj.Slug)' reopened (it was $cpWas): $Detail" }
    else {
        Say "Project '$($proj.Slug)' concluded (it was $cpWas): $Detail"
        Say "  status now opens with a CONCLUDED line and names no next item; list marks it. No verb is refused. Reopen it with: conclude-project -Reopen -Detail '<why>'"
    }
    exit 0
}

# --------------------------------------------------------------------------- #
# A goal's wording changes when a project decision rewords it. The charter says what a goal MEANS
# and state holds the same wording, which 'tree' prints; without this verb state kept the first
# wording for good and 'tree' went on printing a goal the project had replaced. The wording a
# revision replaces is kept on the goal, with the reason and the date, at the end of its
# 'revisions' list, so nothing is lost and 'status -Json' shows the history. The reason is
# mandatory (95), as set-goal-status's is for UNADDRESSED. Nothing else on the goal moves: its
# status and every workstream's link to it stay as they were.
'revise-goal' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-GoalId $Id
    Require-Param $Text 'Text'
    if ([string]::IsNullOrWhiteSpace($Detail)) {
        Fail 95 "-Detail is required for 'revise-goal'. Say WHY the wording changed - the decision that reworded the goal - so the wording it replaces keeps its reason."
    }

    $state = Read-State $proj.Slug -ForWrite
    $arr = @(Get-GoalList $state)
    $target = @($arr | Where-Object { $_.id -eq $Id })
    if ($target.Count -eq 0) { Fail 98 "Goal '$Id' does not exist in this project. Add it with add-goal first." }
    $g = $target[0]
    $rgOld = [string](Get-Prop $g 'text' '')
    if ($rgOld -ceq $Text) { Fail 90 "-Text is already goal $Id's wording, so there is nothing to revise. Nothing was written." }

    $rgList = @(@(Get-Prop $g 'revisions' @()) | Where-Object { $null -ne $_ })
    $rgList += [pscustomobject]@{ text = $rgOld; reason = $Detail; at = (Now) }
    Set-Prop $g 'text' $Text
    Set-Prop $g 'revisions' $rgList
    Set-Prop $state 'goals' $arr
    Write-State $proj.Slug $state

    Say "Goal $Id reworded. The wording it replaces is kept on the goal with the reason ($($rgList.Count) earlier wording(s); status -Json shows them)."
    Say "Change goal $Id's row in the project's CHARTER.md to the same wording, if it does not already say it."
    exit 0
}

# --------------------------------------------------------------------------- #
# P24's drift warning needs a way to be answered: 'plannedUnder' is written once at
# init-project, so without this verb the moment keel ships any release every project
# warns on every session, forever. An always-on warning is not a warning - and
# this is the one that matters most, because a REAL contract move would then
# arrive indistinguishable from the noise (P16).
#
# This does not silence the check, it ANSWERS it: the reason is mandatory and the
# ack is kept, so 'what did we conclude last time keel moved under this project'
# has an answer. The next version bump warns again, which is the point - each move
# gets reviewed once.
'ack-keel-version' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    # 95, not Require-Param's 90: this is a mandatory ANSWER, not a malformed argument.
    if ([string]::IsNullOrWhiteSpace($Detail)) {
        Fail 95 "-Detail is required. Say what you checked between the two versions - 'read the CHANGELOG, all widenings, nothing affects this project' is an answer. An ack with no reason is the warning silenced rather than answered."
    }

    $state   = Read-State $proj.Slug -ForWrite
    $running = Get-KeelVersion
    $planned = Get-Prop $state 'plannedUnder' 'unknown'
    if ($running -eq $planned) {
        Say "Already stamped at keel $running - there is no drift to acknowledge."
        exit 0
    }

    # keel.json carries the same version for a human reading the folder; leaving the
    # two to disagree would be a second authority that rots (P10). Read, and checked unchanged,
    # BEFORE the state is written: a refusal after the state write would leave the two
    # disagreeing, and a re-run would then find no drift to acknowledge and never repair it.
    Save-ReadSha $proj.ConfigPath
    $cfg = Read-ProjectConfig $proj.ConfigPath

    $acks = @(Get-Prop $state 'versionAcks' @())
    $acks += [pscustomobject]@{ from = $planned; to = $running; detail = $Detail; at = (Now) }
    Set-Prop $state 'versionAcks' $acks
    Set-Prop $state 'plannedUnder' $running
    Assert-Unchanged $proj.ConfigPath
    Write-State $proj.Slug $state

    if ($null -ne $cfg) {
        Set-Prop $cfg 'keelVersion' $running
        Write-GuardedJson $proj.ConfigPath $cfg
    }

    Say "Acknowledged keel $planned -> $running for '$($proj.Slug)': $Detail"
    Say "  The next keel version will warn again. That is the check working, not repeating itself."
    exit 0
}

# --------------------------------------------------------------------------- #
'add-epic' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-EpicId $Id
    Require-Param $Title 'Title'
    Require-Param $Groups 'Groups'   # P17 - an epic must say what it groups

    $state = Read-State $proj.Slug -ForWrite
    if ($null -ne (Find-Node $state $Id)) { Fail 90 "Node '$Id' already exists." }
    if ($Groups.Trim() -eq $Title.Trim()) {
        Fail 93 "-Groups restates the title. It must say what this epic GROUPS, so each rung of the nesting justifies itself (charter P17)."
    }
    [void](Assert-Parent $state $Parent 'epic')

    $goalIds = @(Split-Csv $Goals)
    if ($goalIds.Count -gt 0) { Assert-GoalsExist $state $goalIds }

    $n = [pscustomobject]@{
        id = $Id; role = 'epic'; title = $Title
        parent = $(if ([string]::IsNullOrWhiteSpace($Parent) -or $Parent -eq 'root') { '' } else { $Parent })
        groups = $Groups; goals = $goalIds; created = (Now)
    }
    $arr = @(Get-Nodes $state); $arr += $n; Set-Prop $state 'nodes' $arr
    Write-State $proj.Slug $state
    Say "Added epic $Id under '$(if ($n.parent) { $n.parent } else { 'root' })'."
    exit 0
}

# --------------------------------------------------------------------------- #
# The second rank of the per-role verb grid: 'add-*' writes a node, 'revise-*' corrects
# one BEFORE anything beneath it is delivered. Shaped on 'revise-phase', which is the
# verb a reader will compare these against - matching its structure is worth more than
# any improvement on it. Neither exists to redo delivered work: that is a new phase, and
# Assert-NoDeliveredBeneath is the one place both say so. The exception is an epic's
# groups line alone, which stays revisable after delivery (see that helper).
'revise-epic' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-EpicId $Id

    $state  = Read-State $proj.Slug -ForWrite
    $reNode = Find-Node $state $Id
    if ($null -eq $reNode) { Fail 94 "Epic '$Id' does not exist." }
    if ($reNode.role -ne 'epic') { Fail 93 "'$Id' is a $($reNode.role), not an epic (charter P17)." }

    if (-not $Title -and -not $Groups -and -not $Goals) {
        Fail 90 "Supply at least one of -Title, -Groups or -Goals for 'revise-epic'. A revise that changes nothing has asked for nothing."
    }

    # Only -Title and -Goals are locked after delivery. -Groups alone describes what the
    # epic holds, which grows as its ledger does.
    if ($Title -or $Goals) { Assert-NoDeliveredBeneath $state $Id 'epic' }

    # P17, applied to the RESULTING pair and not to what was passed in. Revising only the
    # title, to a string that happens to equal the STORED groups line, must refuse: a
    # guard that inspects only the supplied arguments lets the invariant break through
    # the one door it is not watching.
    $reNewTitle  = if ($Title)  { $Title }  else { Get-Prop $reNode 'title'  '' }
    $reNewGroups = if ($Groups) { $Groups } else { Get-Prop $reNode 'groups' '' }
    if ($reNewTitle.Trim() -eq $reNewGroups.Trim()) {
        Fail 93 "The resulting -Groups would restate the resulting -Title. It must say what this epic GROUPS, so each rung of the nesting justifies itself (charter P17)."
    }

    # NO mandatory-goal rule here: 'add-epic' has none, and adding one would tighten a
    # contract an in-flight project already satisfies (charter P24). And NO UNADDRESSED
    # clearing: 'goal-coverage', the status coverage warning and the exit-98 guard all
    # filter on role 'workstream', so an epic's -Goals link is not a claim to any reader,
    # and clearing there would CREATE a two-authority disagreement (P10) rather than
    # close one. The measurement behind that is recorded in full under 'add-workstream'.
    if ($Goals) {
        $reGoalIds = @(Split-Csv $Goals)
        if ($reGoalIds.Count -gt 0) { Assert-GoalsExist $state $reGoalIds }
        Set-Prop $reNode 'goals' $reGoalIds
    }
    if ($Title)  { Set-Prop $reNode 'title'  $Title }
    if ($Groups) { Set-Prop $reNode 'groups' $Groups }

    Write-State $proj.Slug $state
    Say "Revised epic $Id."
    exit 0
}

# --------------------------------------------------------------------------- #
'add-workstream' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-WsId $Id
    Require-Param $Title 'Title'
    # The kind (charter P17): delivery, the default, or planning, a workstream whose phases plan work
    # above one workstream. A planning workstream declares no goal (P22) and gets no W<n>.0: its
    # phases are planning phases themselves.
    $awKindVal = 'delivery'
    if ($Kind) { Assert-Enum $Kind $WsKinds 'Kind'; $awKindVal = $Kind }
    if ($awKindVal -eq 'planning' -and $Express) { Fail 90 "-Express is for a delivery workstream: a planning workstream has no planning phase W<n>.0 to leave out. Nothing was written." }

    $state = Read-State $proj.Slug -ForWrite
    if ($null -ne (Find-Node $state $Id)) { Fail 90 "Node '$Id' already exists." }
    [void](Assert-Parent $state $Parent 'workstream')

    $goalIds = @(Split-Csv $Goals)
    if ($awKindVal -eq 'planning') {
        if ($goalIds.Count -gt 0) {
            Fail 98 "A planning workstream declares no goal (charter P22): it plans work, and the work it plans claims the goals. Drop -Goals. Nothing was written."
        }
    }
    else {
        if ($goalIds.Count -eq 0) {
            Fail 98 "-Goals is required for a workstream: at least one goal id, e.g. -Goals G1,G2. Coverage is a query, not a feeling (charter P22)."
        }
        Assert-GoalsExist $state $goalIds
    }
    # A project holding no workstream at all is ordered from its first one, whether or not it holds
    # an epic: that workstream is placed at 1. One that already holds workstreams adopts an order
    # only by 'order -Set'.
    $awFirst = @(Get-Nodes $state | Where-Object { [string](Get-Prop $_ 'role' '') -eq 'workstream' }).Count -eq 0

    # P22's invariant is guarded in BOTH directions. 'set-goal-status' refuses to mark a
    # CLAIMED goal UNADDRESSED (Fail 98), and this clears the label the other way. Without
    # it, a goal marked UNADDRESSED and then claimed keeps that label forever - 'tree'
    # prints [UNADDRESSED] from the stored field while 'goal-coverage' computes CLAIMED
    # from the same state file. Two authorities for one fact (P10), permanent, and cleared
    # by hand on every project.
    # The three fields written here are exactly the three 'set-goal-status -Status OPEN'
    # writes, so a goal cleared here is indistinguishable from one cleared by hand.
    # Epics are deliberately NOT covered: 'goal-coverage', the 'status' coverage warning and
    # the exit-98 guard all filter on role 'workstream', so an epic's -Goals link is not a
    # claim to any reader. Measured - clearing it there would CREATE a disagreement, not
    # close one: 'tree' would print no label while 'goal-coverage' printed UNCLAIMED.
    $goalArr = @(Get-GoalList $state)
    $cleared = @()
    foreach ($gid in $goalIds) {
        $gTarget = @($goalArr | Where-Object { $_.id -eq $gid })
        if ($gTarget.Count -eq 0) { continue }
        if ((Get-Prop $gTarget[0] 'status' 'OPEN') -ne 'UNADDRESSED') { continue }
        Set-Prop $gTarget[0] 'status'       'OPEN'
        Set-Prop $gTarget[0] 'statusReason' $null
        Set-Prop $gTarget[0] 'statusSetAt'  (Now)
        $cleared += $gid
    }
    if ($cleared.Count -gt 0) { Set-Prop $state 'goals' $goalArr }

    $n = [pscustomobject]@{
        id = $Id; role = 'workstream'; title = $Title
        parent = $(if ([string]::IsNullOrWhiteSpace($Parent) -or $Parent -eq 'root') { '' } else { $Parent })
        goals = $goalIds; status = 'PLANNED'; created = (Now)
    }
    # Needs, stored only when given and not 'none', so a workstream added without them is what one
    # always was.
    $awNeeds = @()
    if ($PSBoundParameters.ContainsKey('Needs')) { $awNeeds = @(Read-WsNeedsParam $state $Id $Needs $proj.Slug) }
    if ($awNeeds.Count -gt 0) { Set-Prop $n 'needs' $awNeeds }
    if ($awKindVal -eq 'planning') { Set-Prop $n 'kind' 'planning' }
    # In an ordered project the new workstream takes a place: right after the last unfinished
    # workstream under its parent epic, nested epics included, or last when the parent is the root
    # or has none placed. A project that places nothing places nothing here either, except its first.
    if ((Test-ProjectOrdered $state) -or $awFirst) {
        $awSeq = @((Get-OrderSequence $state).Items)
        $awLo = $null
        if ($n.parent) {
            $awMine = @{}
            foreach ($awW in @(Get-WsDescendants $state $n.parent)) { $awMine[[string]$awW.id] = $true }
            foreach ($awIt in $awSeq) { if ($awIt.Kind -eq 'ws' -and $awMine.ContainsKey($awIt.Id)) { $awLo = $awIt.Order } }
        }
        if ($null -eq $awLo -and $awSeq.Count -gt 0) { $awLo = $awSeq[$awSeq.Count - 1].Order }
        $awHi = $null
        if ($null -ne $awLo) { foreach ($awIt in $awSeq) { if ($awIt.Order -gt $awLo) { $awHi = $awIt.Order; break } } }
        Set-Prop $n 'order' (@(Get-OrderBetween $awLo $awHi 1))[0]
    }
    $arr = @(Get-Nodes $state); $arr += $n; Set-Prop $state 'nodes' $arr
    # A placed delivery workstream is created with its planning phase W<n>.0 (charter P2's kind plan),
    # which status names until it is delivered: planning the workstream is work the state can name.
    # Not for -Express, whose one phase's plan gate carries the plan, nor for a planning workstream.
    $awPlanId = ''
    if ($null -ne (Get-OrderValue $n) -and $awKindVal -ne 'planning' -and -not $Express) {
        $awPlanId = "$Id.0"
        $awPlan = [pscustomobject]@{
            id = $awPlanId; ws = $Id; scope = "Plan $Id - $Title"; actor = 'agent'
            runOrder = 0
            repos = @()
            due = $null
            promptPath = $null
            stage = 'planned'
            waitingOn = $null; reviewOn = $null
            iterations = 0
            gates = [pscustomobject]@{}
            friction = @(); questions = @()
            created = (Now)
        }
        if (Test-SharedProgress $proj.Slug) { Set-Prop $awPlan 'owner' (Get-SpWriter $proj.Slug) }
        Set-Prop $awPlan 'kind' 'plan'
        $awPhases = @(Get-Phases $state); $awPhases += $awPlan; Set-Prop $state 'phases' $awPhases
    }
    Write-State $proj.Slug $state
    if ($awPlanId) { Ensure-Dir (Get-PhaseDir $proj.Slug $awPlanId) | Out-Null }
    $awNote = ''
    if ($null -ne (Get-OrderValue $n)) { $awNote += ", order #$((Get-OrderSequence $state).Pos[$Id])" }
    if ($awNeeds.Count -gt 0) { $awNote += ", needs: $((@($awNeeds | ForEach-Object { $_.id })) -join ', ')" }
    if ($awKindVal -eq 'planning') { Say "Added planning workstream $Id$awNote." }
    else { Say "Added workstream $Id -> $($goalIds -join ',')$awNote." }
    if ($awPlanId) { Say "  Added its planning phase $awPlanId (kind plan, run order 0); status names it until it is delivered." }
    # P16 - conditional on purpose. A line that always fires trains the reader to skip it,
    # and the test of this fails if it announces itself when nothing was cleared.
    if ($cleared.Count -gt 0) {
        Say "  Cleared UNADDRESSED on $($cleared -join ', ') - now claimed by $Id (charter P22)."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'revise-workstream' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'; Assert-WsId $Id

    $state  = Read-State $proj.Slug -ForWrite
    $rwNode = Find-Node $state $Id
    if ($null -eq $rwNode) { Fail 94 "Workstream '$Id' does not exist." }
    if ($rwNode.role -ne 'workstream') { Fail 93 "'$Id' is a $($rwNode.role), not a workstream (charter P17)." }
    Assert-WsNotAbandoned $rwNode

    $rwHasNeeds = $PSBoundParameters.ContainsKey('Needs')
    if (-not $Title -and -not $Goals -and -not $rwHasNeeds -and -not $Kind) {
        Fail 90 "Supply at least one of -Title, -Goals, -Needs or -Kind for 'revise-workstream'. A revise that changes nothing has asked for nothing."
    }
    # A kind set on an open workstream, under add-workstream's rules: how a kind an older keel
    # dropped is restored (Get-OrderDropLines names this command). A planning workstream declares no
    # goal and holds only planning phases; a delivery workstream declares at least one goal.
    if ($Kind) {
        Assert-Enum $Kind $WsKinds 'Kind'
        if ([string](Get-Prop $rwNode 'status' '') -eq 'DELIVERED') { Fail 90 "Workstream '$Id' is closed, so its kind no longer matters. Nothing was written." }
        # Assigned inside each branch, not from an if-expression, which would unroll a list of zero or
        # one goal into $null or a scalar, and .Count on either throws under strict mode.
        $rwGoalsAfter = @()
        if ($Goals) { $rwGoalsAfter = @(Split-Csv $Goals) } else { $rwGoalsAfter = @(Get-Prop $rwNode 'goals' @()) }
        if ($Kind -eq 'planning') {
            if (@($rwGoalsAfter).Count -gt 0) { Fail 98 "A planning workstream declares no goal (charter P22), and '$Id' declares $($rwGoalsAfter -join ','). Nothing was written." }
            $rwDeliver = @(Get-Phases $state | Where-Object { [string](Get-Prop $_ 'ws' '') -eq $Id -and (Get-PhaseKind $_) -eq 'deliver' -and @('abandoned', 'handed-over') -notcontains [string](Get-Prop $_ 'stage' '') })
            if ($rwDeliver.Count -gt 0) { Fail 93 "A planning workstream holds only planning phases (charter P17), and '$Id' holds $(($rwDeliver | ForEach-Object { $_.id }) -join ', '). Nothing was written." }
        }
        else {
            # A delivery workstream's planning phase is W<n>.0 (or its hand-over successor), as add-phase
            # requires: a planning phase of another number would be left where add-phase refuses one.
            $rwPlanPh = @(Get-Phases $state | Where-Object { [string](Get-Prop $_ 'ws' '') -eq $Id -and (Get-PhaseKind $_) -eq 'plan' -and -not (Test-NeedFinished $_) -and [string]$_.id -cnotmatch ('^' + [regex]::Escape($Id) + '\.0[a-z]?$') })
            if (@($rwGoalsAfter).Count -eq 0) { Fail 98 "A delivery workstream declares at least one goal (charter P22): give -Goals with -Kind delivery. Nothing was written." }
            if ($rwPlanPh.Count -gt 0) { Fail 93 "A delivery workstream's planning phase is $Id.0, and '$Id' holds planning phase(s) $(($rwPlanPh | ForEach-Object { $_.id }) -join ', '). Finish or abandon them, or give each another kind with revise-phase -Kind, first. Nothing was written." }
        }
    }

    # The title and goals describe what was delivered, so they lock once a phase is. Needs sequence
    # what is left, so -Needs alone stays open, as revise-epic's -Groups does; a closed workstream
    # has nothing left to wait.
    if ($Title -or $Goals) { Assert-NoDeliveredBeneath $state $Id 'workstream' }
    $rwNeeds = $null
    if ($rwHasNeeds) {
        if ([string](Get-Prop $rwNode 'status' '') -eq 'DELIVERED') { Fail 90 "Workstream '$Id' is closed, so nothing of it is left to wait on other work. Nothing was written." }
        $rwNeeds = @(Read-WsNeedsParam $state $Id $Needs $proj.Slug)
    }

    $rwSigBefore = Get-RevisionSig $rwNode 'node'
    $rwCleared = @()
    # As revise-phase: set back to the default, a stored kind keeps its key, holding 'delivery'.
    if ($Kind) {
        if ($Kind -ne 'delivery' -or $null -ne $rwNode.PSObject.Properties['kind']) { Set-Prop $rwNode 'kind' $Kind }
    }
    if ($Goals) {
        $rwGoalIds = @(Split-Csv $Goals)
        if ($rwGoalIds.Count -eq 0) {
            Fail 98 "-Goals resolved to no goal at all. A workstream declares at least one; coverage is a query, not a feeling (charter P22)."
        }
        Assert-GoalsExist $state $rwGoalIds

        # The same three fields 'add-workstream' writes, and for its reason: a goal
        # cleared here must be indistinguishable from one cleared there, or 'tree' and
        # 'goal-coverage' end up disagreeing about one fact (P10).
        $rwGoalArr = @(Get-GoalList $state)
        foreach ($gid in $rwGoalIds) {
            $rwTarget = @($rwGoalArr | Where-Object { $_.id -eq $gid })
            if ($rwTarget.Count -eq 0) { continue }
            if ((Get-Prop $rwTarget[0] 'status' 'OPEN') -ne 'UNADDRESSED') { continue }
            Set-Prop $rwTarget[0] 'status'       'OPEN'
            Set-Prop $rwTarget[0] 'statusReason' $null
            Set-Prop $rwTarget[0] 'statusSetAt'  (Now)
            $rwCleared += $gid
        }
        if ($rwCleared.Count -gt 0) { Set-Prop $state 'goals' $rwGoalArr }
        Set-Prop $rwNode 'goals' $rwGoalIds
    }
    if ($Title) { Set-Prop $rwNode 'title' $Title }
    # The list is replaced whole, each need dated now; 'none' keeps the key as an empty list.
    if ($null -ne $rwNeeds) { Set-Prop $rwNode 'needs' $rwNeeds }
    # Revised, for the warning a phase needing this workstream gets, only on a real change.
    if ((Get-RevisionSig $rwNode 'node') -cne $rwSigBefore) { Set-Prop $rwNode 'revisedAt' (Now) }

    Write-State $proj.Slug $state
    Say "Revised workstream $Id."
    if ($null -ne $rwNeeds) {
        $rwNeedsText = if ($rwNeeds.Count -gt 0) { (@($rwNeeds | ForEach-Object { $_.id })) -join ', ' } else { 'none' }
        Say "  needs: $rwNeedsText"
    }
    # P16 - conditional on purpose. A line that always fires trains the reader to skip it.
    if ($rwCleared.Count -gt 0) {
        Say "  Cleared UNADDRESSED on $($rwCleared -join ', ') - now claimed by $Id (charter P22)."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'add-phase' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Scope 'Scope'
    Require-Param $Actor 'Actor'; Assert-Enum $Actor $Actors 'Actor'
    # The kind (charter P2): deliver, the default, or plan or replan. It selects what the phase's
    # artifacts hold and which fixed checks apply, never which gates run.
    $apKindVal = 'deliver'
    if ($Kind) { Assert-Enum $Kind $PhaseKinds 'Kind'; $apKindVal = $Kind }

    $state = Read-State $proj.Slug -ForWrite
    $wsId   = Ws-Of-Phase $Phase
    # NOTE: never name a script-scope local after a param. PowerShell variable names are
    # case-insensitive, so '$ws' IS the [string]$Ws parameter and would silently coerce
    # this object to a string, losing every property. Cost the first test run of this script.
    $wsNode = Find-Node $state $wsId
    if ($null -eq $wsNode) { Fail 94 "Workstream '$wsId' does not exist. A phase's id carries its workstream." }
    if ($wsNode.role -ne 'workstream') { Fail 93 "'$wsId' is a $($wsNode.role). Only a workstream may contain phases (charter P17)." }
    Assert-WsNotAbandoned $wsNode
    if ($null -ne (Find-Phase $state $Phase)) { Fail 90 "Phase '$Phase' already exists." }
    Assert-PhaseKindFits $state $wsNode $Phase $apKindVal
    # The owner: a person id, the writer when none is given. Stored explicitly, so the file says it.
    $apShared = Test-SharedProgress $proj.Slug
    $apOwnerId = $null
    if ($Owner -and -not $apShared) { Fail 90 "-Owner is for a project that shares its progress; '$($proj.Slug)' keeps its progress on this machine, so its phases have no owner. Nothing was written." }
    if ($apShared) {
        if ($Owner) { Assert-SpPerson $proj.Slug $Owner 'Owner'; $apOwnerId = $Owner }
        else { $apOwnerId = Get-SpWriter $proj.Slug }
    }

    # A handed-over phase is set aside: the phase that continues it takes its place in the order.
    if ($RunOrder -ge 0) {
        $clash = @(Get-Phases $state | Where-Object { $_.ws -eq $wsId -and (Get-Prop $_ 'runOrder' -1) -eq $RunOrder -and (Get-Prop $_ 'stage' '') -ne 'handed-over' })
        if ($clash.Count -gt 0) {
            Fail 92 "Run order $RunOrder is already taken in $wsId by '$($clash[0].id)'. Move it first with revise-phase; two phases sharing an order makes 'what runs next' arbitrary while status answers it confidently."
        }
    }
    if ($Due) { Assert-Date $Due 'Due' }

    $repoNames = @(Split-Csv $Repos)
    Assert-ReposDeclared -Proj $proj -RepoNames $repoNames
    $apNeeds = @()
    if ($PSBoundParameters.ContainsKey('Needs')) { $apNeeds = @(Read-NeedsParam $state $Phase $wsId $Needs $true $proj.Slug) }

    $p = [pscustomobject]@{
        id = $Phase; ws = $wsId; scope = $Scope; actor = $Actor
        runOrder = $RunOrder
        repos = $repoNames
        due = $(if ($Due) { $Due } else { $null })
        promptPath = $(if ($PromptPath) { $PromptPath } else { $null })
        stage = 'planned'
        waitingOn = $null; reviewOn = $null
        iterations = 0
        gates = [pscustomobject]@{}
        friction = @(); questions = @()
        created = (Now)
    }
    if ($apShared) { Set-Prop $p 'owner' $apOwnerId }
    # Stored only when there is one, so a per-machine phase with no needs is what it always was.
    if ($apNeeds.Count -gt 0) { Set-Prop $p 'needs' $apNeeds }
    if ($apKindVal -ne 'deliver') { Set-Prop $p 'kind' $apKindVal }
    $arr = @(Get-Phases $state); $arr += $p; Set-Prop $state 'phases' $arr
    Write-State $proj.Slug $state
    Ensure-Dir (Get-PhaseDir $proj.Slug $Phase) | Out-Null

    $apOwnerNote = if ($apShared) { ", owner: $(Get-SpPersonText $proj.Slug $apOwnerId)" } else { '' }
    $apNeedsNote = if ($apNeeds.Count -gt 0) { ", needs: $((@($apNeeds | ForEach-Object { $_.id })) -join ', ')" } else { '' }
    $apKindNote = if ($apKindVal -ne 'deliver') { ", kind: $apKindVal" } else { '' }
    Say "Added phase $Phase (actor: $Actor, order: $(if ($RunOrder -ge 0) { $RunOrder } else { 'NOT DECLARED' })$apOwnerNote$apNeedsNote$apKindNote)."
    if ($apKindVal -eq 'replan') { Say "  While it is open, every other unfinished phase of $wsId is held where it is, and status names $Phase." }
    if ($RunOrder -lt 0) { Say '  NOTE: no run order declared. status will refuse to guess what runs next.' }
    exit 0
}

# --------------------------------------------------------------------------- #
'revise-phase' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-WsNotAbandoned (Find-Node $state $p.ws)

    # A correction is the one write a delivered phase accepts. It appends
    # and exits here, so it can reach none of the writes below, and the scope is never touched: the
    # wrong text stays visible beside its correction. Above the refusal because it is the exception
    # to it, and a call also naming another parameter is refused whole rather than half-applied.
    # On a handed-over phase too, from anyone: it is finished, like a delivered one.
    $rpStage = [string](Get-Prop $p 'stage' '')
    if ($PSBoundParameters.ContainsKey('Correction')) {
        Require-Param $Correction 'Correction'
        if (@('delivered', 'handed-over') -notcontains $rpStage) {
            if ($rpStage -ne 'planned') { Assert-PhaseOwner $proj.Slug $p 'revise' }
            Fail 90 "Phase '$Phase' is not delivered, so its scope is still yours to change: use -Scope. -Correction is for a delivered or handed-over phase."
        }
        if ($Scope -or $Actor -or $Repos -or $Due -or $PromptPath -or $Owner -or $Needs -or $Kind -or $RunOrder -ge 0) {
            Fail 90 "-Correction stands alone. Phase '$Phase' is $rpStage and every other revise-phase parameter still refuses; nothing was stored."
        }
        $corrLog = @(Get-Prop $p 'corrections' @())
        $corrLog += [pscustomobject]@{ at = (Now); text = $Correction }
        Set-Prop $p 'corrections' $corrLog
        Write-State $proj.Slug $state
        Say "Correction appended to $Phase. ($($corrLog.Count) recorded; the scope is unchanged.)"
        exit 0
    }

    Assert-PhaseOpen $proj.Slug $p
    if ($rpStage -eq 'delivered') {
        Fail 90 "Phase '$Phase' is delivered. Its record cites evidence that exists and checks that were run. If delivered work needs redoing, that is a NEW phase whose scope says what it supersedes."
    }
    # While planned, anyone may revise it, its owner included: no work exists yet for a new owner to
    # inherit. Once it has started, only its owner.
    if ($rpStage -ne 'planned') { Assert-PhaseOwner $proj.Slug $p 'revise' }
    if ($Owner) {
        if (-not (Test-SharedProgress $proj.Slug)) { Fail 90 "-Owner is for a project that shares its progress; '$($proj.Slug)' keeps its progress on this machine, so its phases have no owner. Nothing was written." }
        if ($rpStage -ne 'planned') { Fail 90 "Phase '$Phase' is $rpStage, so its owner can no longer change: work has started under them. If they cannot finish it, hand it over: keel-state.ps1 hand-over -Phase $Phase -To <person id> -Detail `"<why>`". Nothing was written." }
        Assert-SpPerson $proj.Slug $Owner 'Owner'
    }
    $rpNeeds = $null
    if ($PSBoundParameters.ContainsKey('Needs')) { $rpNeeds = @(Read-NeedsParam $state $Phase ([string]$p.ws) $Needs $false $proj.Slug) }
    # A kind set on an unfinished phase, under add-phase's rules: how a kind an older keel dropped is
    # restored (Get-OrderDropLines names this command).
    if ($Kind) {
        if ($rpStage -eq 'handed-over' -or $rpStage -eq 'abandoned') { Fail 90 "Phase '$Phase' is $rpStage, so its kind no longer matters. Nothing was written." }
        Assert-Enum $Kind $PhaseKinds 'Kind'
        Assert-PhaseKindFits $state (Find-Node $state ([string]$p.ws)) $Phase $Kind
    }
    $rpSigBefore = Get-RevisionSig $p 'phase'

    if ($Owner) { Set-Prop $p 'owner' $Owner }
    if ($Scope) { Set-Prop $p 'scope' $Scope }
    if ($Actor) { Assert-Enum $Actor $Actors 'Actor'; Set-Prop $p 'actor' $Actor }
    if ($Repos) {
        $revNames = @(Split-Csv $Repos)
        # 'none' clears the list, as -Needs none does, so the phase takes act-log.md at implement.
        # A project that declares a repo named none keeps naming it, as it did before.
        if ($Repos.Trim() -eq 'none') {
            $rpRepoReg = Get-Prop (Read-ProjectConfig $proj.ConfigPath) 'repos' $null
            $rpRepoKnown = @()
            if ($null -ne $rpRepoReg) { $rpRepoKnown = @($rpRepoReg.PSObject.Properties | ForEach-Object { $_.Name }) }
            if ($rpRepoKnown -notcontains 'none') { $revNames = @() }
        }
        Assert-ReposDeclared -Proj $proj -RepoNames $revNames
        Set-Prop $p 'repos' $revNames
    }
    if ($Due)   { Assert-Date $Due 'Due'; Set-Prop $p 'due' $Due }
    if ($PromptPath) { Set-Prop $p 'promptPath' $PromptPath }
    # Set back to the default, a kind that was stored keeps its key, holding 'deliver': a key that
    # vanishes is what Get-OrderDropLines reads as an older keel's drop, as an emptied list of needs
    # keeps its key for the same reason. A phase that never had one still stores none.
    if ($Kind) {
        if ($Kind -ne 'deliver' -or $null -ne $p.PSObject.Properties['kind']) { Set-Prop $p 'kind' $Kind }
    }
    if ($RunOrder -ge 0) {
        $clash = @(Get-Phases $state | Where-Object { $_.ws -eq $p.ws -and $_.id -ne $p.id -and (Get-Prop $_ 'runOrder' -1) -eq $RunOrder -and (Get-Prop $_ 'stage' '') -ne 'handed-over' })
        if ($clash.Count -gt 0) { Fail 92 "Run order $RunOrder is already taken in $($p.ws) by '$($clash[0].id)'." }
        Set-Prop $p 'runOrder' $RunOrder
    }
    # The list is replaced whole, each need dated now; 'none' leaves no key, as add-phase does.
    if ($null -ne $rpNeeds) {
        if ($rpNeeds.Count -gt 0) { Set-Prop $p 'needs' $rpNeeds }
        elseif ($null -ne $p.PSObject.Properties['needs']) { $p.PSObject.Properties.Remove('needs') }
    }
    # Revised, for the warning a phase needing this one gets, only when what it is to deliver
    # changed: never by a prompt path alone, or by a revise that sets what was already there.
    if ((Get-RevisionSig $p 'phase') -cne $rpSigBefore) { Set-Prop $p 'revisedAt' (Now) }

    Write-State $proj.Slug $state
    Say "Revised $Phase."
    if ($null -ne $rpNeeds) {
        $rpNeedsText = if ($rpNeeds.Count -gt 0) { (@($rpNeeds | ForEach-Object { $_.id })) -join ', ' } else { 'none' }
        Say "  needs: $rpNeedsText"
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'set-stage' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Stage 'Stage'; Assert-Enum $Stage $Stages 'Stage'
    if ($Stage -eq 'waiting') { Fail 90 "Use 'set-waiting' for the waiting stage - it needs -WaitingOn and -ReviewOn (charter P19)." }

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    Assert-PhaseOwner $proj.Slug $p 'set-stage'
    if ((Get-Prop $p 'stage' '') -eq 'delivered' -and $Stage -ne 'delivered') {
        Fail 90 "Phase '$Phase' is delivered and cannot move backwards."
    }
    Assert-WsNotAbandoned (Find-Node $state $p.ws)
    Set-Prop $p 'stage' $Stage
    if ($Stage -ne 'waiting') { Set-Prop $p 'waitingOn' $null; Set-Prop $p 'reviewOn' $null }
    Write-State $proj.Slug $state
    Say "$Phase -> $Stage"
    exit 0
}

# --------------------------------------------------------------------------- #
'set-waiting' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    if ([string]::IsNullOrWhiteSpace($WaitingOn)) {
        Fail 95 "-WaitingOn is required: name who or what this waits on. 'them' is not a name (charter P19)."
    }
    if ([string]::IsNullOrWhiteSpace($ReviewOn)) {
        Fail 95 "-ReviewOn is required: the date this gets re-checked. A wait with no review date is an abandoned phase wearing a status (charter P19)."
    }
    Assert-Date $ReviewOn 'ReviewOn'

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    Assert-PhaseOwner $proj.Slug $p 'set-waiting'
    if ((Get-Prop $p 'stage' '') -eq 'delivered') { Fail 90 "Phase '$Phase' is delivered." }
    Assert-WsNotAbandoned (Find-Node $state $p.ws)

    Set-Prop $p 'stage' 'waiting'
    Set-Prop $p 'waitingOn' $WaitingOn
    Set-Prop $p 'reviewOn' $ReviewOn
    Write-State $proj.Slug $state
    Say "$Phase is waiting on '$WaitingOn', review $ReviewOn."
    exit 0
}

# --------------------------------------------------------------------------- #
'clear-waiting' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    Assert-PhaseOwner $proj.Slug $p 'clear-waiting'
    if ((Get-Prop $p 'stage' '') -ne 'waiting') { Fail 90 "Phase '$Phase' is not waiting (stage: $(Get-Prop $p 'stage' '?'))." }

    # THE STAGE COMES BACK FROM THE GATES, by record-verdict's own rule. Writing 'planned'
    # here would make a phase that went waiting mid-implementation come back reading as
    # never started. record-verdict is the authority
    # for a phase's stage - it derives it from the gate just recorded, and holds it only
    # while the phase is in $StickyStages, waiting among them - so releasing the wait applies that same rule to the
    # latest recorded gate. That needs no stored "stage before the wait", is right even for
    # a phase whose wait began before this rule existed, and moves with any verdict recorded DURING
    # the wait, which a stored copy would not. What it cannot recover is a stage set by
    # hand with no verdict behind it: 'escalated', or 'grounding' before the first gate.
    $cwStage  = 'planned'
    $cwLatest = $null
    $cwGates  = Get-Prop $p 'gates' $null
    if ($null -ne $cwGates) {
        foreach ($cwG in @($cwGates.PSObject.Properties)) {
            # As instants (Get-SpTicks), never as text: stamps of different offsets, a change
            # of daylight saving among them, do not sort by time as text.
            if ($null -eq $cwLatest -or (Get-SpTicks (Get-Prop $cwG.Value 'at' $null)) -gt (Get-SpTicks (Get-Prop $cwLatest.Value 'at' $null))) { $cwLatest = $cwG }
        }
    }
    if ($null -ne $cwLatest) {
        $cwVerdict = Get-Prop $cwLatest.Value 'verdict' ''
        $cwStage = if ($PassingVerdicts -contains $cwVerdict) { $GatePassStage[$cwLatest.Name] } else { $GateHoldStage[$cwLatest.Name] }
    }
    Set-Prop $p 'stage' $cwStage
    Set-Prop $p 'waitingOn' $null
    Set-Prop $p 'reviewOn' $null
    Write-State $proj.Slug $state
    if ($null -ne $cwLatest) {
        Say "$Phase is no longer waiting; stage $cwStage, from its latest recorded gate '$($cwLatest.Name)' = $cwVerdict."
    }
    else {
        Say "$Phase is no longer waiting; stage planned, no gate recorded yet."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'record-verdict' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Gate 'Gate'
    if ($GateOrder -notcontains $Gate) { Fail 90 "-Gate '$Gate' is not a gate. Expected one of: $($GateOrder -join ', ')." }
    Require-Param $Verdict 'Verdict'
    Assert-Enum $Verdict $GateVerdicts[$Gate] "Verdict (for gate '$Gate')"

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    Assert-PhaseOwner $proj.Slug $p 'record a verdict on'
    if ((Get-Prop $p 'stage' '') -eq 'delivered') { Fail 90 "Phase '$Phase' is delivered; its gates are closed." }
    # Both before the stage logic, whose record-gate DONE branch is tested ahead of
    # $StickyStages: left to it, a direct call would deliver an abandoned phase at exit 0.
    # This is that one call. Beneath a live workstream set-stage is still a hand route to
    # the same place.
    if ($Gate -eq 'record' -and $Verdict -eq 'DONE' -and (Get-Prop $p 'stage' '') -eq 'abandoned') {
        Fail 90 "Phase '$Phase' is abandoned and cannot be delivered: $(Get-Prop $p 'abandonedReason' ''). Work that did happen takes a new phase."
    }
    Assert-WsNotAbandoned (Find-Node $state $p.ws)

    # P21 - the enact gate refuses to record without both answers, BEFORE the act.
    if ($Gate -eq 'enact' -and @('DONE', 'DEFERRED') -contains $Verdict) {
        if ([string]::IsNullOrWhiteSpace($Reversible)) {
            Fail 95 "-Reversible none|partial|full is required to record 'enact'. Declared before the act, not discovered after (charter P21)."
        }
        Assert-Enum $Reversible.ToLower() $ReversibleVals 'Reversible'
        if ([string]::IsNullOrWhiteSpace($Observable)) {
            Fail 95 "-Observable yes|no is required to record 'enact'. An irreversible act whose outcome is unobservable holds until it can be observed."
        }
        Assert-Enum $Observable.ToLower() $ObservableVals 'Observable'
        if ($Reversible.ToLower() -eq 'none' -and $Observable.ToLower() -eq 'no' -and $Verdict -eq 'DONE') {
            Fail 95 "Refusing DONE: this act is irreversible AND its outcome is currently unobservable. Record DEFERRED and hold until it can be observed (charter P21)."
        }
    }

    # P3, second fact.
    Test-Contract -State $state -PhaseObj $p -GateName $Gate -VerdictValue $Verdict -Slug $proj.Slug -TcCfg (Read-ProjectConfig $proj.ConfigPath)

    $gates = Get-Prop $p 'gates' $null
    if ($null -eq $gates) { $gates = [pscustomobject]@{}; Set-Prop $p 'gates' $gates }

    $entry = [pscustomobject]@{
        verdict  = $Verdict
        at       = (Now)
        artifact = $(if ($Artifact) { $Artifact } else { $GateArtifacts[$Gate] })
    }
    if ($Gate -eq 'enact') {
        Set-Prop $entry 'reversible' $(if ($Reversible) { $Reversible.ToLower() } else { $null })
        Set-Prop $entry 'observable' $(if ($Observable) { $Observable.ToLower() } else { $null })
    }

    # The verify binding (helpers under 'verify binding'). verify PASS or
    # INCONCLUSIVE stores it; FAIL stores none, and because this entry replaces the
    # gate's old one wholesale, a FAIL after a PASS drops the old binding. human, enact and record
    # compare against it and store 'bindingCheck', ANY verdict. Both run after Test-Contract,
    # so a contract refusal is exactly what it was, and neither can refuse or change the exit
    # code: New-Binding and Compare-Binding never throw, and this try/catch is the second guard.
    # A phase with no 'binding' - verified before bindings existed - runs nothing here.
    $bindNote  = $null
    $bindOld   = $null
    $bindCheck = $null
    try {
        if ($Gate -eq 'verify' -and @('PASS', 'INCONCLUSIVE') -contains $Verdict) {
            $bindNew = New-Binding $proj (Read-ProjectConfig $proj.ConfigPath) $p $Verdict
            Set-Prop $entry 'binding' $bindNew
            if ($bindNew.error) {
                $bindNote = "note: $Phase's verify verdict is recorded, but its binding could not be taken: $($bindNew.error). Later gates will say so."
            }
        }
        elseif ($BindGates -contains $Gate) {
            $bindOld = Get-Prop (Get-Prop $gates 'verify' $null) 'binding' $null
            if ($null -ne $bindOld) {
                $bindCheck = Compare-Binding $bindOld $proj $p $state
                $bindMovedAll = @($bindCheck.moved)
                $bindErrText = $null
                if ($bindCheck.error) {
                    $bindErrText = [string]$bindCheck.error
                    if ($bindCheck.notTaken) { $bindErrText = "it was not taken at verify ($($bindCheck.error))" }
                    # Stored: an older keel's binding error can still name a full path.
                    $bindErrText = Get-BindSafeText $bindErrText $proj.Root (Read-ProjectConfig $proj.ConfigPath) (Test-SharedProgress $proj.Slug)
                }
                # count is null when the comparison could not run, so a failure can never store
                # the value that means "nothing moved".
                Set-Prop $entry 'bindingCheck' ([pscustomobject]@{
                    at    = (Now)
                    count = $(if ($bindCheck.error) { $null } else { $bindMovedAll.Count })
                    moved = @($bindMovedAll | Select-Object -First 10 | ForEach-Object { Format-BindMoved $_ -BdStored })
                    error = $bindErrText
                })
            }
        }
    }
    catch {
        $bindCheck = $null
        if ($Gate -eq 'verify') {
            # Stored, so in a project that shares its progress its paths are put in stored form.
            $bindSafe = $_.Exception.Message
            try { $bindSafe = Get-BindSafeText $bindSafe $proj.Root (Read-ProjectConfig $proj.ConfigPath) (Test-SharedProgress $proj.Slug) } catch { }
            Set-Prop $entry 'binding' ([pscustomobject]@{ takenAt = (Now); boundTo = $Verdict; folder = @{}; trees = @(); produced = @{}; error = $bindSafe })
            $bindNote = "note: $Phase's verify verdict is recorded, but its binding could not be taken: $($_.Exception.Message). Later gates will say so."
        }
        else {
            $bindNote = "WARNING: could not compare $Phase's verify binding: $($_.Exception.Message). This gate's verdict is recorded regardless."
        }
    }

    Set-Prop $gates $Gate $entry

    # A gate added to $GateOrder without a stage mapping would silently write a null
    # stage, so refuse rather than corrupt the field (charter P4).
    if (-not $GatePassStage.ContainsKey($Gate) -or -not $GateHoldStage.ContainsKey($Gate)) {
        Fail 90 "Gate '$Gate' has no stage mapping. Every gate needs a row in GatePassStage and GateHoldStage."
    }

    # The stage is derived from the gate just recorded, so it cannot drift from the
    # recorded verdicts (charter P10 - one authority per fact). With one call to
    # set-stage at gate 1 as the only writer, every phase would report 'grounding'
    # for its whole life.
    $curStage = Get-Prop $p 'stage' ''
    # The waiting phases this delivery frees with no prompt (Get-FreedPromptLines): which phases a
    # need holds is read before the stage moves and after, in memory, and printed after the gate
    # line. Guarded, so a defect here can neither stop the verdict being written nor change the exit.
    $freedLines = @()
    $freedErr = $null
    $freedHeld = $null
    if ($Gate -eq 'record' -and $Verdict -eq 'DONE') {
        try { $freedHeld = Get-NeedHeldIds $state $proj.Slug } catch { $freedErr = $_.Exception.Message }
    }
    if ($Gate -eq 'record' -and $Verdict -eq 'DONE') {
        Set-Prop $p 'stage' 'delivered'
        if ($null -ne $freedHeld) {
            try { $freedLines = @(Get-FreedPromptLines $freedHeld $state $proj.Slug) } catch { $freedErr = $_.Exception.Message }
        }
    }
    elseif ($StickyStages -contains $curStage) {
        # Hold. See $StickyStages.
    }
    elseif ($PassingVerdicts -contains $Verdict) {
        Set-Prop $p 'stage' $GatePassStage[$Gate]
    }
    else {
        Set-Prop $p 'stage' $GateHoldStage[$Gate]
    }

    Write-State $proj.Slug $state

    # The binding warning lines, before the gate line. Guarded on their own: the
    # verdict is already written, and a printing defect must not turn exit 0 into exit 1.
    try {
        if ($bindNote) { Say $bindNote }
        elseif ($null -ne $bindCheck) { Write-BindGateLines $Phase $bindOld $bindCheck }
    }
    catch {
        try { Say "WARNING: could not print $Phase's binding comparison: $($_.Exception.Message)" } catch { }
    }

    Say "$Phase gate '$Gate' = $Verdict (recorded $(Format-LocalStamp (Now)))."
    if ($Gate -eq 'record' -and $Verdict -eq 'DONE') { Say "$Phase is DELIVERED." }
    try {
        foreach ($freedL in $freedLines) { Say $freedL }
        if ($freedErr) { Say "WARNING: could not list the waiting phases $Phase's delivery frees: $freedErr. The verdict is recorded regardless." }
    }
    catch { }
    exit 0
}

# --------------------------------------------------------------------------- #
'new-iteration' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Trigger 'Trigger'
    Assert-Enum $Trigger @('verify', 'human', 'enact', 'plan') 'Trigger'
    Require-Param $Detail 'Detail'

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    Assert-PhaseOwner $proj.Slug $p 'loop on'
    Assert-WsNotAbandoned (Find-Node $state $p.ws)
    $n = [int](Get-Prop $p 'iterations' 0)
    $capLifts = @(Get-Prop $p 'capLifts' @())
    $effCap = Get-EffectiveCap $p
    $capText = "cap $effCap"
    if ($capLifts.Count -gt 0) { $capText = "cap ${effCap}: $IterationCap plus $($effCap - $IterationCap) lifted" }

    if ($n -ge $effCap) {
        # Nothing is incremented and nothing is created. P4.
        $capErr = [Console]::Error
        $capErr.WriteLine("KEEL-STATE: CAP-REACHED. $Phase has already looped $n times ($capText). Nothing was incremented. Run set-stage -Stage escalated and hand the accumulated feedback to the human. The cap is this script's verdict, not your memory of how many times you have looped.")

        # What each round found, not only how many there were: the entries this verb
        # wrote below, plus every lift. Ordered by ROUND, never by 'at' - 'at' has one-second
        # resolution, a call takes about half a second, and Sort-Object on 5.1 is not stable.
        # Round k sorts at 2k, a lift recorded after round k at 2k+1, and
        # the second key is the entry's position in its own list, so no two keys tie.
        $capHist = @()
        $fPos = 0
        foreach ($fr in @(Get-Prop $p 'friction' @())) {
            $fPos++
            $frDetail = [string](Get-Prop $fr 'detail' '')
            if ((Get-Prop $fr 'kind' '') -eq 'rework' -and $frDetail -match '^iteration (\d+) triggered by ') {
                $capHist += [pscustomobject]@{ Key = 2 * [int]$Matches[1]; Pos = $fPos; At = (Get-Prop $fr 'at' '?'); Text = $frDetail }
            }
        }
        $lPos = 0
        foreach ($lift in $capLifts) {
            $lPos++
            $lcAfter = [int](Get-Prop $lift 'afterIteration' 0)
            $capHist += [pscustomobject]@{ Key = 2 * $lcAfter + 1; Pos = $lPos; At = (Get-Prop $lift 'at' '?'); Text = "cap lifted by $(Get-Prop $lift 'rounds' '?') round(s) after round $lcAfter on the operator's words: $(Get-Prop $lift 'words' '')" }
        }
        $capErr.WriteLine("KEEL-STATE:   rounds recorded on $Phase, oldest first:")
        if ($capHist.Count -eq 0) { $capErr.WriteLine('KEEL-STATE:     (none recorded)') }
        foreach ($h in @($capHist | Sort-Object -Property Key, Pos)) {
            $capErr.WriteLine("KEEL-STATE:     [$(Format-LocalStamp $h.At)] $($h.Text)")
        }
        exit 2
    }

    Set-Prop $p 'iterations' ($n + 1)
    $log = @(Get-Prop $p 'friction' @())
    $log += [pscustomobject]@{ kind = 'rework'; detail = "iteration $($n + 1) triggered by $Trigger`: $Detail"; at = (Now) }
    Set-Prop $p 'friction' $log

    Write-State $proj.Slug $state
    $liftNote = ''
    if ($capLifts.Count -gt 0) { $liftNote = "; cap $IterationCap plus $($effCap - $IterationCap) lifted" }
    Say "$Phase iteration $($n + 1) of $effCap (trigger: $Trigger$liftNote)."
    exit 0
}

# --------------------------------------------------------------------------- #
# The operator lifts ONE phase's cap, on the record. The wrapper cannot verify that
# -Detail holds the operator's words rather than a session's - like confirmEveryAct, that is
# honoured by prose. What this buys is that a lift is dated and visible, rather than a
# counter that silently disagrees with what happened. It consumes no round and changes no stage.
'lift-cap' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    if ([string]::IsNullOrWhiteSpace($Rounds)) { Fail 95 "-Rounds is required for 'lift-cap': how many extra rounds the operator authorised." }
    if ([string]::IsNullOrWhiteSpace($Detail)) { Fail 95 "-Detail is required for 'lift-cap': the operator's own words authorising the rounds. A lift with no words is not on the record." }
    # 1..999. The upper bound only keeps the [int] conversion below from overflowing.
    if ($Rounds -notmatch '^[1-9][0-9]{0,2}$') { Fail 90 "-Rounds '$Rounds' is not a whole number from 1 to 999." }

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    Assert-PhaseOwner $proj.Slug $p 'lift the cap of'
    Assert-WsNotAbandoned (Find-Node $state $p.ws)
    $liftStage = Get-Prop $p 'stage' ''
    if (@('delivered', 'abandoned', 'handed-over') -contains $liftStage) { Fail 90 "$Phase is $liftStage. A lift there changes nothing, and would be a misleading record." }

    $used = [int](Get-Prop $p 'iterations' 0)
    $capLifts = @(Get-Prop $p 'capLifts' @())
    $capLifts += [pscustomobject]@{ rounds = [int]$Rounds; afterIteration = $used; words = $Detail; at = (Now) }
    Set-Prop $p 'capLifts' $capLifts
    Write-State $proj.Slug $state

    $effCap = Get-EffectiveCap $p
    Say "$Phase cap lifted by $Rounds round(s) on the record: cap $effCap ($IterationCap plus $($effCap - $IterationCap) lifted), $used used."
    Say "  operator's words: $Detail"
    Say "  A new-iteration refused at the cap recorded nothing: issue it again. An escalated phase resumes at its next record-verdict."
    exit 0
}

# --------------------------------------------------------------------------- #
'note-friction' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Kind 'Kind'; Assert-Enum $Kind $FrictionKinds 'Kind'
    Require-Param $Detail 'Detail'

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    $log = @(Get-Prop $p 'friction' @())
    $log += [pscustomobject]@{ kind = $Kind; detail = $Detail; at = (Now) }
    Set-Prop $p 'friction' $log
    Write-State $proj.Slug $state
    Say "Noted $Kind on $Phase. ($($log.Count) friction item(s) recorded for this phase.)"
    exit 0
}

# --------------------------------------------------------------------------- #
'open-question' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Question 'Question'

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    $qs = @(Get-Prop $p 'questions' @())
    $qs += [pscustomobject]@{
        question = $Question
        answer   = $(if ($Answer) { $Answer } else { $null })
        resolvedBy = $(if ($Answer) { 'agent' } else { $null })
        at = (Now)
    }
    Set-Prop $p 'questions' $qs
    Write-State $proj.Slug $state
    if ($Answer) { Say "Logged an auto-resolved question on $Phase. It will be re-surfaced at the human gate." }
    else { Say "Logged an open question on $Phase." }
    exit 0
}

# --------------------------------------------------------------------------- #
# A helper dispatch, bracketed; the helpers are under 'dispatch check'. Open before the brief is
# handed over, close when the helper returns, with the same -Name.
'dispatch-open' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Name 'Name'

    # Held until exit, so a second open of the same name waits and then meets this one's file.
    Enter-WriteLock (Get-StatePath $proj.Slug) "project '$($proj.Slug)'"
    $state = Read-State $proj.Slug
    $p = Get-PhaseOrFail $state $Phase
    $dpOpenFile = Get-DispatchFile $proj.Slug $Phase $Name
    if (Test-Path -LiteralPath $dpOpenFile) {
        $dpWhen = '?'
        try { $dpWhen = Format-LocalStamp (Get-Prop (Read-Json $dpOpenFile) 'openedAt' '?') } catch { $dpWhen = '?' }
        Fail 90 "Dispatch '$Name' is already open on $Phase (opened $dpWhen). Close it with dispatch-close -Phase $Phase -Name '$Name' before opening it again, or give this dispatch another name. Nothing was written."
    }
    $cfg = Read-ProjectConfig $proj.ConfigPath
    $dpSnap = New-DispatchSnapshot $proj $cfg $p $Name
    Write-Json $dpOpenFile $dpSnap
    if ($dpSnap.error) {
        Say "WARNING: dispatch '$Name' on $Phase is open, but the trees could not be read at open: $($dpSnap.error). Its close will say that nothing can be compared."
    }
    elseif (@($dpSnap.trees).Count -eq 0) {
        Say "dispatch '$Name' on ${Phase}: this project has no git tree, so the project folder and the repos it uses cannot be compared; only the phase folder is."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'dispatch-close' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Name 'Name'

    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    $dpCloseFile = Get-DispatchFile $proj.Slug $Phase $Name
    if (-not (Test-Path -LiteralPath $dpCloseFile)) {
        Fail 90 "No dispatch '$Name' is open on $Phase, so there is nothing to close. Run dispatch-open -Phase $Phase -Name '$Name' before the helper starts. Nothing was written."
    }
    $dpOld = $null
    try { $dpOld = Read-Json $dpCloseFile } catch { $dpOld = $null }
    $dpOpened = '?'
    $dpCheck = $null
    if ($null -eq $dpOld) { $dpCheck = [pscustomobject]@{ moved = @(); error = 'its reading at open could not be read back' } }
    else {
        $dpOpened = Format-LocalStamp (Get-Prop $dpOld 'openedAt' '?')
        $dpCheck = Compare-DispatchSnapshot $dpOld $proj $p
    }
    # The friction entry's own time is the stamp (written into progress/ in UTC); the times in
    # its text and in the lines printed are shown in local time, with no zone.
    $dpClosedAt = Now
    $dpClosed = Format-LocalStamp $dpClosedAt
    if ($dpCheck.error) {
        Say "WARNING: dispatch '$Name' on $Phase (opened $dpOpened) could not be compared: $($dpCheck.error). What was written while it was out is not known."
    }
    else {
        $dpMv = @($dpCheck.moved)
        if ($dpMv.Count -gt 0) {
            Say "WARNING: dispatch '$Name' on $Phase, out from $dpOpened to ${dpClosed}: $($dpMv.Count) path(s) written while it was out:"
            foreach ($dpI in $dpMv) { Say "  $(Format-BindMoved $dpI)" }
            Say "  Name each in this gate's artifact and leave each file in place until the operator says what to do with it. A path the session wrote itself in that window is named too."
            $dpDetail = "dispatch '$Name', out from $dpOpened to ${dpClosed}: $($dpMv.Count) path(s) written while it was out: " + ((@($dpMv | ForEach-Object { Format-BindMoved $_ })) -join '; ')
            $dpLog = @(Get-Prop $p 'friction' @())
            $dpLog += [pscustomobject]@{ kind = 'dispatch-write'; detail = $dpDetail; at = $dpClosedAt }
            Set-Prop $p 'friction' $dpLog
            Write-State $proj.Slug $state
        }
    }
    Remove-Item -LiteralPath $dpCloseFile -Force
    exit 0
}

# --------------------------------------------------------------------------- #
'abandon' {
    $proj = Resolve-ProjectOrFail -StartPath $Path

    # A workstream that never ran. A workstream already DELIVERED with no delivered phase
    # is accepted, because that state occurs: 'close' could write nothing else.
    # Absorbed-into goes in the reason; nothing would read a field of its own.
    if ($Ws) {
        if ($Phase) { Fail 90 "Name -Ws or -Phase for 'abandon', not both." }
        Assert-WsId $Ws 'Ws'
        Require-Param $Detail 'Detail'
        $state = Read-State $proj.Slug -ForWrite
        $node = Find-Node $state $Ws
        if ($null -eq $node) { Fail 94 "Workstream '$Ws' does not exist." }
        if ($node.role -ne 'workstream') { Fail 93 "'$Ws' is a $($node.role), not a workstream." }
        Assert-WsNotAbandoned $node
        $beneath = @(Get-Phases $state | Where-Object { $_.ws -eq $Ws })
        # A handed-over phase ran, as a delivered one did, so it refuses the same way.
        $beneathDelivered = @($beneath | Where-Object { @('delivered', 'handed-over') -contains (Get-Prop $_ 'stage' '') })
        if ($beneathDelivered.Count -gt 0) {
            Fail 90 "$Ws has delivered or handed-over phase(s) and so did run: $(($beneathDelivered | ForEach-Object { $_.id }) -join ', '). A finished phase's description takes 'revise-phase -Correction'."
        }
        $beneathOpen = @($beneath | Where-Object { (Get-Prop $_ 'stage' '') -ne 'abandoned' })
        if ($beneathOpen.Count -gt 0) {
            Fail 90 "$Ws still has $($beneathOpen.Count) open phase(s): $(($beneathOpen | ForEach-Object { $_.id }) -join ', '). Abandon each with -Phase first, so each keeps its own reason."
        }
        Set-Prop $node 'status' 'ABANDONED'
        Set-Prop $node 'abandonedReason' $Detail
        Set-Prop $node 'abandonedAt' (Now)
        Write-State $proj.Slug $state
        Say "$Ws abandoned: $Detail"
        Say "  goal-coverage no longer counts it, and this cannot be undone: new work takes a new workstream."
        exit 0
    }

    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    Require-Param $Detail 'Detail'
    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-PhaseOpen $proj.Slug $p
    if ((Get-Prop $p 'stage' '') -eq 'delivered') { Fail 90 "Phase '$Phase' is delivered and cannot be abandoned." }
    if ((Get-Prop $p 'stage' '') -ne 'planned') { Assert-PhaseOwner $proj.Slug $p 'abandon' }
    Assert-WsNotAbandoned (Find-Node $state $p.ws)
    Set-Prop $p 'stage' 'abandoned'
    Set-Prop $p 'abandonedReason' $Detail
    Write-State $proj.Slug $state
    Say "$Phase abandoned: $Detail"
    exit 0
}

# --------------------------------------------------------------------------- #
# A started phase whose owner cannot finish it is not reassigned in place: it ends as 'handed-over'
# and a successor continues it, owned by the person named, at the same run order, from grounding.
# Anyone may run it, since the owner may be the one who left. A shared project only.
'hand-over' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Phase 'Phase'; Assert-PhaseId $Phase
    if (-not (Test-SharedProgress $proj.Slug)) {
        Fail 90 "hand-over is for a project that shares its progress: it hands a phase to another person, and '$($proj.Slug)' keeps its progress on this machine. Nothing was written."
    }
    Require-Param $To 'To'
    Require-Param $Detail 'Detail'
    $state = Read-State $proj.Slug -ForWrite
    $p = Get-PhaseOrFail $state $Phase
    Assert-WsNotAbandoned (Find-Node $state $p.ws)
    $hoStage = [string](Get-Prop $p 'stage' '')
    if ($hoStage -eq 'planned') { Fail 90 "Phase '$Phase' is planned: no work has started, so change its owner instead: keel-state.ps1 revise-phase -Phase $Phase -Owner <person id>. Nothing was written." }
    if ($hoStage -eq 'handed-over') { Fail 90 "Phase '$Phase' was already handed over: $(Get-Prop $p 'handedOverTo' '?') continues it. Hand that one over instead. Nothing was written." }
    if (@('delivered', 'abandoned') -contains $hoStage) { Fail 90 "Phase '$Phase' is $hoStage, so it is finished and there is nothing to hand over. Nothing was written." }
    Assert-SpPerson $proj.Slug $To 'To'

    # The successor's id: the first free letter after this phase's own, so W5.2 is continued by
    # W5.2b, and W5.2b by W5.2c. Folded phases are in state, so their ids count as taken.
    $hoBase = [regex]::Match($Phase, '^W\d+\.\d+').Value
    $hoFrom = if ($Phase -cmatch '[a-z]$') { [int][char]$Phase[$Phase.Length - 1] } else { [int][char]'a' }
    $hoSucc = $null
    for ($hoC = $hoFrom + 1; $hoC -le [int][char]'z'; $hoC++) {
        $hoCand = $hoBase + [string][char]$hoC
        if ($null -eq (Find-Phase $state $hoCand)) { $hoSucc = $hoCand; break }
    }
    if (-not $hoSucc) { Fail 90 "Phase '$Phase' has no free successor id: every letter after its own up to z is taken under $hoBase. Plan the rest as a new phase with add-phase. Nothing was written." }

    $hoNew = [pscustomobject]@{
        id = $hoSucc; ws = $p.ws; scope = $p.scope; actor = (Get-Prop $p 'actor' 'agent')
        runOrder = (Get-Prop $p 'runOrder' -1)
        repos = @(Get-Prop $p 'repos' @())
        due = (Get-Prop $p 'due' $null)
        promptPath = (Get-Prop $p 'promptPath' $null)
        stage = 'planned'
        waitingOn = $null; reviewOn = $null
        iterations = 0
        gates = [pscustomobject]@{}
        friction = @(); questions = @()
        created = (Now)
        owner = $To
        needs = @(Get-Prop $p 'needs' @())
        continues = $Phase
    }
    # A placed phase keeps its place: the successor takes its order, as it takes its run order.
    if ($null -ne (Get-OrderValue $p)) { Set-Prop $hoNew 'order' (Get-OrderValue $p) }
    if ((Get-PhaseKind $p) -ne 'deliver') { Set-Prop $hoNew 'kind' (Get-PhaseKind $p) }
    Set-Prop $p 'stage' 'handed-over'
    Set-Prop $p 'handedOverTo' $hoSucc
    Set-Prop $p 'handOverReason' $Detail
    Set-Prop $p 'waitingOn' $null
    Set-Prop $p 'reviewOn' $null
    $arr = @(Get-Phases $state); $arr += $hoNew; Set-Prop $state 'phases' $arr
    Write-State $proj.Slug $state
    Ensure-Dir (Get-PhaseDir $proj.Slug $hoSucc) | Out-Null

    $hoOrder = Get-Prop $p 'runOrder' -1
    Say "$Phase handed over to $(Get-SpPersonText $proj.Slug $To): $hoSucc continues it from grounding, at run order $(if ($hoOrder -ge 0) { $hoOrder } else { 'NOT DECLARED' }). Reason: $Detail"
    Say "  $Phase is finished. Its artifacts are evidence for $hoSucc to re-measure, never to inherit."
    Say "  Commit and push now, so the new owner sees $hoSucc."
    exit 0
}

# --------------------------------------------------------------------------- #
'close' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Ws 'Ws'; Assert-WsId $Ws 'Ws'
    $state = Read-State $proj.Slug -ForWrite
    $node = Find-Node $state $Ws
    if ($null -eq $node) { Fail 94 "Workstream '$Ws' does not exist." }
    if ($node.role -ne 'workstream') { Fail 93 "'$Ws' is a $($node.role), not a workstream." }
    Assert-WsNotAbandoned $node

    # A handed-over phase is done: its successor carries the work, and is counted in its own right.
    $open = @(Get-Phases $state | Where-Object { $_.ws -eq $Ws -and @('delivered', 'abandoned', 'handed-over') -notcontains (Get-Prop $_ 'stage' '') })
    if ($open.Count -gt 0) {
        Fail 90 "$Ws still has $($open.Count) phase(s) not finished (delivered, handed over or abandoned): $(($open | ForEach-Object { $_.id }) -join ', ')."
    }
    # The waiting phases this close frees with no prompt, read as record-verdict reads them.
    $freedLines = @()
    $freedErr = $null
    $freedHeld = $null
    try { $freedHeld = Get-NeedHeldIds $state $proj.Slug } catch { $freedErr = $_.Exception.Message }
    Set-Prop $node 'status' 'DELIVERED'
    Set-Prop $node 'closedAt' (Now)
    if ($null -ne $freedHeld) {
        try { $freedLines = @(Get-FreedPromptLines $freedHeld $state $proj.Slug) } catch { $freedErr = $_.Exception.Message }
    }
    Write-State $proj.Slug $state
    Say "$Ws closed. Run keel-close-workstream to route its friction."
    try {
        foreach ($freedL in $freedLines) { Say $freedL }
        if ($freedErr) { Say "WARNING: could not list the waiting phases closing $Ws frees: $freedErr. The close is recorded regardless." }
    }
    catch { }
    exit 0
}

# --------------------------------------------------------------------------- #
# Signals - the project -> keel improvement queue. Cross-project by design.
# --------------------------------------------------------------------------- #
'signal' {
    $proj = Resolve-ProjectOrFail -StartPath $Path

    # -Id RECORDS A SIGHTING: the defect an OPEN signal describes, seen again. Without it a second
    # session that meets the same defect files a second signal, and the evidence for one defect is
    # split across two records and two issues. A sighting carries the same phase, detail and evidence
    # a new signal does, and the same quarantine rule, because it leaves the machine the same way: as
    # a comment on the signal's issue, posted by signals-push. It is appended to the signal's record,
    # and no new signal is filed. A signal that is no longer OPEN takes no sighting: a defect seen
    # again after its signal was resolved is a new signal.
    $sgSighting = -not [string]::IsNullOrWhiteSpace($Id)
    if ($sgSighting) {
        if ($Id -notmatch '^S\d{4}$') { Fail 90 "-Id '$Id' is not a signal id. Expected S<nnnn>, e.g. S0007. With -Id, 'signal' records a sighting of that open signal." }
        if ($Kind) { Assert-Enum $Kind $SignalKinds 'Kind' }
    }
    else { Require-Param $Kind 'Kind'; Assert-Enum $Kind $SignalKinds 'Kind' }
    Require-Param $Detail 'Detail'

    # -Title IS THE ISSUE'S TITLE, optional, so every existing call is unchanged (charter P24). Read
    # through $PSBoundParameters, so a title of only spaces refuses rather than reads as absent.
    $sgTitleText = $null
    if ($PSBoundParameters.ContainsKey('Title')) {
        if ($sgSighting) {
            Fail 90 "-Title names a new signal's issue. A sighting is posted as a comment on its signal's issue and has no title of its own: drop -Title, or drop -Id to file a new signal. Nothing was written."
        }
        if ([string]::IsNullOrWhiteSpace($Title) -or $Title -match "[`r`n]" -or $Title.Trim().Length -gt $TitleParamMaxChars) {
            Fail 90 "-Title must be one line of 1 to $TitleParamMaxChars characters: it is the issue's title, and the whole detail goes in the body. Nothing was written."
        }
        $sgTitleText = $Title.Trim()
    }

    if ([string]::IsNullOrWhiteSpace($Phase)) {
        Fail 97 "-Phase is required. A signal cites the moment it came from; a signal with no phase behind it is a wish (charter P25)."
    }
    Assert-PhaseId $Phase
    if ([string]::IsNullOrWhiteSpace($Evidence)) {
        Fail 97 "-Evidence is required: the command and its actual output, or a path. A paraphrase is not evidence (charter P25)."
    }

    $state = Read-State $proj.Slug
    [void](Get-PhaseOrFail $state $Phase)

    # P26 - a signal crosses machines, so a quarantine project's evidence must be a
    # REFERENCE, never content. Refused, not warned: a push has no undo.
    $cfg = Read-ProjectConfig $proj.ConfigPath
    $evidenceMode = 'literal'
    if (Test-Quarantine $cfg) {
        $evidenceMode = 'reference'
        $multiline = ($Evidence -match "`n") -or ($Evidence -match "`r")
        if ($multiline -or $Evidence.Length -gt $EvidenceRefMaxChars) {
            Fail 97 ("Project '$($proj.Slug)' has quarantine on, so a signal's evidence must be a REFERENCE, not content: a local path plus a short description, on one line, at most $EvidenceRefMaxChars characters. You supplied $($Evidence.Length) characters" + $(if ($multiline) { ' across multiple lines' } else { '' }) + ". A signal leaves this machine; pasted output from a quarantined project cannot be unsent (charter P23, P26).")
        }
    }

    if ($sgSighting) {
        $sgPath = Join-Path $SignalsHome "$Id.json"
        Enter-WriteLock $SignalsHome 'the signal store'
        if (-not (Test-Path -LiteralPath $sgPath)) { Fail 94 "Signal '$Id' does not exist. Nothing was written." }
        Save-ReadSha $sgPath
        $sgSig = Read-Json $sgPath
        # An empty or truncated file parses to $null without throwing.
        if ($null -eq $sgSig) { Fail 96 "Signal '$Id' did not parse to an object. The file at '$sgPath' is empty or truncated." }
        if ($sgSig.state -ne 'OPEN') {
            Fail 90 "Signal '$Id' is $($sgSig.state), not OPEN. A sighting is recorded on an open signal; a defect seen again after its signal was resolved is a new signal, filed without -Id. Nothing was written."
        }
        if ($Kind -and $Kind -ne $sgSig.kind) {
            Fail 90 "-Kind $Kind does not match signal '$Id', which is $($sgSig.kind). A sighting takes its signal's kind: drop -Kind. Nothing was written."
        }
        # APPENDED, never replaced, and re-wrapped with @() because a one-element array comes back
        # from ConvertFrom-Json as a bare object.
        $sgTrail = @(Get-SightingList $sgSig)
        $sgTrail += [pscustomobject]@{
            at = (Now)
            project = $proj.Slug
            phase = $Phase
            detail = $Detail
            evidence = $Evidence
            evidenceMode = $evidenceMode
            machine = $env:COMPUTERNAME
            keelVersion = (Get-KeelVersion)
            release = (Get-KeelRelease)
            commentedAt = $null
            commentUrl = $null
        }
        Set-Prop $sgSig 'sightings' $sgTrail
        Write-GuardedJson $sgPath $sgSig
        Say "Recorded a sighting of signal $Id ($($sgSig.kind)) from $($proj.Slug) $($Phase): $($sgTrail.Count) sighting(s) now on it. No new signal was filed."
        $sgIssue = Get-Prop $sgSig 'issue' $null
        if ($null -eq (Get-SignalsDestination)) {
            Say '  It is LOCAL. No report destination is chosen, so it stays on this machine: keel-state.ps1 signals-target -Repo owner/name'
        }
        elseif ($null -ne $sgIssue) {
            Say "  It is LOCAL until 'signals-push' posts it as a comment on issue #$sgIssue   (preview, then -Apply)"
        }
        else {
            Say "  The signal is not pushed yet: 'signals-push' creates its issue, then posts this as a comment   (preview, then -Apply)"
        }
        exit 0
    }

    $sid = Next-SignalId
    $sig = [pscustomobject]@{
        id = $sid
        project = $proj.Slug
        phase = $Phase
        kind = $Kind
        title = $sgTitleText
        detail = $Detail
        evidence = $Evidence
        evidenceMode = $evidenceMode
        machine = $env:COMPUTERNAME
        keelVersion = (Get-KeelVersion)
        release = (Get-KeelRelease)
        created = (Now)
        state = 'OPEN'
        issue = $null
        issueUrl = $null
        pushedAt = $null
        # The two halves of the outward act 'resolve-signal -CloseIssue' performs, recorded
        # separately as each lands so a failed one can be retried without repeating the other.
        issueCommentedAt = $null
        issueClosedAt = $null
        resolvedAs = $null
        resolution = $null
        resolvedAt = $null
    }
    $sid = Save-NewSignal $sig
    Say "Filed signal $sid ($Kind) from $($proj.Slug) $Phase. Evidence mode: $evidenceMode."
    Say '  This does NOT change keel. It is triaged in a keel session (charter P25).'
    if ($null -ne (Get-SignalsDestination)) {
        Say '  It is LOCAL until pushed. Run: keel-state.ps1 signals-push   (preview, then -Apply)'
    }
    else {
        Say '  It is LOCAL. No report destination is chosen, so it stays on this machine: keel-state.ps1 signals-target -Repo owner/name'
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'signals-target' {
    # Where this machine's signals go. One value per machine, in one file
    # under the state home, written only here (charter P15). Bare prints it; -Repo sets it;
    # -Clear removes it. Nothing here touches the network.
    $stRepoGiven = $PSBoundParameters.ContainsKey('Repo')
    if ($stRepoGiven -and $Clear) { Fail 90 "Pass -Repo owner/name OR -Clear, not both." }

    if ($Clear) {
        if (Test-Path -LiteralPath $SignalsTargetFile) {
            Remove-Item -LiteralPath $SignalsTargetFile -Force
            Say 'Report destination cleared. Signals now stay on this machine until one is chosen.'
        }
        else { Say 'No report destination was set. Nothing changed.' }
        exit 0
    }

    if ($stRepoGiven) {
        # ContainsKey and not a truthiness test: an EMPTY -Repo must refuse, not fall through
        # to the bare branch and report success.
        $stNew = ([string]$Repo).Trim()
        if (-not (Test-RepoSlug $stNew)) {
            Fail 90 "-Repo '$Repo' is not owner/name (for example octo-org/keel-reports). Nothing was changed."
        }
        Ensure-Dir $KeelHome | Out-Null
        Write-TextNoBom $SignalsTargetFile $stNew
        Say "Report destination set: $stNew. 'signals-push -Apply' will create issues there."
        Say "  Stored in $SignalsTargetFile. Change it with -Repo, remove it with -Clear."
        exit 0
    }

    $stShown = Read-SignalsTargetRaw
    if ($stShown -eq '') {
        Say 'No report destination is chosen. Signals stay on this machine until one is: keel-state.ps1 signals-target -Repo owner/name'
    }
    elseif (Test-RepoSlug $stShown) {
        Say "Report destination: $stShown  (stored in $SignalsTargetFile)"
    }
    else {
        Say "The stored destination in $SignalsTargetFile is not owner/name, so it is ignored and nothing is sent. Set it with -Repo owner/name, or remove it with -Clear."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'signals-name' {
    # HOW A PUBLISHED REPORT NAMES ITS PROJECT, on this machine. Bare lists each project this machine
    # knows, its code and whether its name is allowed; -Project <name> -Allow lets reports from it
    # name it by name, and -Clear withdraws that, so they name it by its code again. Kept in one file
    # under the state home, written only through the functions above (charter P15). Allowing a name
    # decides whether it is published, so it is the operator's act. Nothing here touches the network.
    $sxGiven = $PSBoundParameters.ContainsKey('Project')
    if ($Allow -and $Clear) { Fail 90 'Pass -Allow OR -Clear, not both. Nothing was changed.' }
    if (($Allow -or $Clear) -and -not $sxGiven) {
        Fail 90 "-Allow and -Clear act on one project: name it with -Project <name>, as 'keel-state.ps1 signals-name' lists them. Nothing was changed."
    }
    if ($sxGiven -and -not $Allow -and -not $Clear) {
        Fail 90 "-Project needs -Allow, so reports from it name it by name, or -Clear, so they name it by its code again. 'keel-state.ps1 signals-name' alone lists every project. Nothing was changed."
    }
    if ($sxGiven -and [string]::IsNullOrWhiteSpace($Project)) {
        Fail 90 "-Project is empty: name a project as 'keel-state.ps1 signals-name' lists them. Nothing was changed."
    }

    # The projects this machine knows, by name ignoring case: the projects home's, every signal
    # record's, and the store's. The first spelling met is the one shown.
    $sxNames = @()
    $sxSeen = @{}
    if (Test-Path -LiteralPath $ProjectsHome) {
        foreach ($sxDir in @(Get-ChildItem -LiteralPath $ProjectsHome -Directory -ErrorAction SilentlyContinue)) {
            if ($null -eq (Read-KnownProject $sxDir.FullName)) { continue }
            if (-not $sxSeen.ContainsKey($sxDir.Name.ToLowerInvariant())) { $sxSeen[$sxDir.Name.ToLowerInvariant()] = $true; $sxNames += $sxDir.Name }
        }
    }
    foreach ($sxSig in @(Get-Signals -Slug '' -FilterKind '')) {
        $sxP = [string](Get-Prop $sxSig 'project' '')
        if ($sxP -ne '' -and -not $sxSeen.ContainsKey($sxP.ToLowerInvariant())) { $sxSeen[$sxP.ToLowerInvariant()] = $true; $sxNames += $sxP }
    }
    Enter-ProjectCodeLock
    $sxStore = @(Read-ProjectCodeStore)
    Exit-ProjectCodeLock
    foreach ($sxE in $sxStore) {
        $sxP = [string]$sxE.project
        if (-not $sxSeen.ContainsKey($sxP.ToLowerInvariant())) { $sxSeen[$sxP.ToLowerInvariant()] = $true; $sxNames += $sxP }
    }

    if (-not $sxGiven) {
        Say 'How a published signal report names each project this machine knows: by its code, kept in the state home and made at the first push or preview that needs one, or by its name once allowed.'
        if ($sxNames.Count -eq 0) { Say '  No project is known on this machine yet.' }
        foreach ($sxN in @($sxNames | Sort-Object)) {
            $sxE = Find-ProjectCodeEntry $sxStore $sxN
            $sxCode = 'none yet'
            $sxHow = 'code'
            if ($null -ne $sxE) {
                $sxCode = [string]$sxE.code
                if ([bool](Get-Prop $sxE 'nameAllowed' $false)) { $sxHow = "name allowed since $(Format-LocalStamp (Get-Prop $sxE 'allowedAt' 'an unrecorded date'))" }
            }
            Write-Output ("  {0,-22} {1,-15} {2}" -f $sxN, $sxCode, $sxHow)
        }
        Say "Allow a project's name with -Project <name> -Allow, and withdraw it with -Project <name> -Clear. Allowing a name publishes it in every report and sighting sent from this machine."
        exit 0
    }

    $sxWant = $Project.Trim()
    $sxName = $null
    foreach ($sxN in $sxNames) { if ($sxN -eq $sxWant) { $sxName = $sxN; break } }
    if ($null -eq $sxName) {
        Fail 91 "No project '$sxWant' is known on this machine: the projects home holds no state for it, no signal record names it and the code store holds no code for it. 'keel-state.ps1 signals-name' lists the projects this machine knows. Nothing was changed."
    }

    Enter-ProjectCodeLock
    $sxAll = @(Read-ProjectCodeStore)
    $sxEntry = Find-ProjectCodeEntry $sxAll $sxName
    if ($Allow) {
        if ($null -ne $sxEntry -and [bool](Get-Prop $sxEntry 'nameAllowed' $false)) {
            Say "Project '$sxName' is already allowed: published reports from it name it by name. Nothing changed."
            exit 0
        }
        if ($null -eq $sxEntry) {
            $sxEntry = New-ProjectCodeEntry $sxAll $sxName
            $sxAll = @($sxAll) + @($sxEntry)
        }
        Set-Prop $sxEntry 'nameAllowed' $true
        Set-Prop $sxEntry 'allowedAt' (Now)
        Save-ProjectCodeStore $sxAll
        Say "Project '$sxName': published reports and sightings sent from this machine now name it by name, in place of its code $($sxEntry.code). Withdraw it with: keel-state.ps1 signals-name -Project $sxName -Clear"
        Say "  Issues already published keep what they were sent with."
        exit 0
    }

    if ($null -eq $sxEntry) {
        Say "Project '$sxName' was not allowed and has no code yet: one is made at its first push or preview, and published reports from it carry that code. Nothing changed."
        exit 0
    }
    if (-not [bool](Get-Prop $sxEntry 'nameAllowed' $false)) {
        Say "Project '$sxName' was not allowed: published reports from it already name it by its code $($sxEntry.code). Nothing changed."
        exit 0
    }
    Set-Prop $sxEntry 'nameAllowed' $false
    Set-Prop $sxEntry 'allowedAt' $null
    Save-ProjectCodeStore $sxAll
    Say "Project '$sxName': published reports and sightings sent from this machine name it by its code $($sxEntry.code) again. Issues already published keep what they were sent with."
    exit 0
}

# --------------------------------------------------------------------------- #
'signals-push' {
    # Preview by default; -Apply performs the outward write (charter P6).
    #
    # THE DESTINATION IS CHECKED FIRST, before gh is looked for. With none
    # chosen there is nothing a preview could truthfully say ("would become issues on X" has
    # no X), and exit 90 is the code the earlier no-remote refusal returned here, so no
    # caller sees a new code.
    $slug = Get-SignalsDestination
    if ([string]::IsNullOrWhiteSpace($slug)) { Fail 90 $NoDestinationText }
    $gh = Resolve-Gh
    if ($null -eq $gh) {
        Fail 90 'GitHub CLI not found. Looked on PATH and in the standard install locations. Install it, or pass -Repo and push by hand.'
    }

    # A CLEARANCE IS FOR ONE SIGNAL AND CARRIES A REASON, so both are checked here, before any signal
    # is read, and a refusal writes and sends nothing. Read through $PSBoundParameters, because a
    # value of only spaces must refuse rather than read as absent.
    $spClearGiven = $PSBoundParameters.ContainsKey('Clearance')
    if ($spClearGiven -and [string]::IsNullOrWhiteSpace($Id)) {
        Fail 90 '-Clearance clears the findings of ONE signal: name it with -Id <id>. Nothing was sent and no record was written.'
    }
    if ($spClearGiven -and [string]::IsNullOrWhiteSpace($Clearance)) {
        Fail 95 "-Clearance needs the reason this signal's findings may be published, in the operator's words. Nothing was sent and no record was written."
    }
    $spHeldText = '-Apply sends nothing until it is cleared'

    # With -Apply the store lock is taken before any signal is read, so a judgement or a
    # resolution made meanwhile waits rather than being written over. The preview writes nothing
    # to the store; it may create machine-code.txt, which Get-MachineCode makes on first need, and add
    # a project's first code to project-codes.json, which Get-ProjectPublicName does.
    if ($Apply) { Enter-WriteLock $SignalsHome 'the signal store' }

    # WHAT A PUSH SENDS: each OPEN record with no issue, as a new issue, and each SIGHTING not yet
    # posted on an OPEN record, as a comment on that record's issue - after creating the issue first,
    # in the same run, when the record has none. Comments are never read back: a sighting posted from
    # another machine is read on its issue.
    $pending = @(Get-Signals -Slug '' -FilterKind '' | Where-Object {
        $_.state -eq 'OPEN' -and (($null -eq (Get-Prop $_ 'issue' $null)) -or (@(Get-SightingList $_ | Where-Object { Test-SightingPending $_ }).Count -gt 0))
    })

    # -Id scopes the push to ONE signal. Without it the pending set is every unpushed open
    # signal on the machine, across every project - so an operator asking to push one would
    # have to push all or none, and a confirmation naming two signals can cover a third from
    # a project the human has not read.
    #
    # THIS RUNS BEFORE THE 'Nothing to push' EARLY RETURN, and that ordering is the point.
    # Placed after it, 'signals-push -Id <id>' against a fully-pushed store would print
    # 'Nothing to push' and exit 0 - reporting success for a push that did not happen and
    # never naming the signal asked for. Refusals mirror resolve-signal in this same file
    # rather than inventing codes: bad shape / immutable -> 90, unknown -> 94. A signal already
    # pushed is refused only when no sighting on it is waiting to be sent.
    if (-not [string]::IsNullOrWhiteSpace($Id)) {
        if ($Id -notmatch '^S\d{4}$') { Fail 90 "-Id '$Id' is not a signal id. Expected S<nnnn>, e.g. S0007." }
        $sigPath = Join-Path $SignalsHome "$Id.json"
        if (-not (Test-Path -LiteralPath $sigPath)) { Fail 94 "Signal '$Id' does not exist." }
        $sigOne = Read-Json $sigPath
        # An empty or truncated file parses to $null without throwing, so the crash would
        # otherwise land on the first property access below.
        if ($null -eq $sigOne) { Fail 96 "Signal '$Id' did not parse to an object. The file at '$sigPath' is empty or truncated." }
        if ($sigOne.state -ne 'OPEN') { Fail 90 "Signal '$Id' is $($sigOne.state), not OPEN. Only an open signal is pushed." }
        $alreadyIssue = Get-Prop $sigOne 'issue' $null
        $spWaiting = @(Get-SightingList $sigOne | Where-Object { Test-SightingPending $_ }).Count
        if ($null -ne $alreadyIssue -and $spWaiting -eq 0) {
            Fail 90 "Signal '$Id' was already pushed as issue #$alreadyIssue on $(Format-LocalStamp (Get-Prop $sigOne 'pushedAt' 'an unrecorded date')), and no sighting on it is waiting to be sent. A signal is pushed once; a sighting recorded with 'signal -Id' goes as a comment."
        }
        $pending = @($sigOne)
    }

    if ($pending.Count -eq 0) { Say 'Nothing to push - every open signal already has an issue, and no sighting is waiting to be sent.'; exit 0 }

    # Every text one record would send, built ONCE per record by the same builders the preview, the
    # hold and the send all use. A record with an issue sends no title or body, only its comments.
    $spPlan = @()
    foreach ($s in $pending) {
        $spIsNew = ($null -eq (Get-Prop $s 'issue' $null))
        $spRepo = $slug
        $spNumText = 'the issue this run creates'
        if (-not $spIsNew) { $spRepo = Get-SignalIssueRepo $s $slug; $spNumText = "#$(Get-Prop $s 'issue' '?')" }
        $spTitleText = ''
        $spBodyText = ''
        if ($spIsNew) { $spTitleText = Format-IssueTitle $s; $spBodyText = Format-IssueBody $s }
        $spComments = @()
        foreach ($spOne in @(Get-SightingList $s)) {
            if (-not (Test-SightingPending $spOne)) { continue }
            $spComments += [pscustomobject]@{ Sight = $spOne; Body = (Format-SightingComment $s $spOne) }
        }
        $spMore = @()
        for ($spK = 0; $spK -lt $spComments.Count; $spK++) { $spMore += [pscustomobject]@{ Name = "comment $($spK + 1)"; Text = $spComments[$spK].Body } }
        $spFound = @(Get-OutboundFindings -ObTitle $spTitleText -ObBody $spBodyText -ObBodyName 'body' -ObMore $spMore)
        $spPlan += [pscustomobject]@{ Sig = $s; IsNew = $spIsNew; Repo = $spRepo; NumText = $spNumText; TitleText = $spTitleText; BodyText = $spBodyText; Comments = $spComments; Found = $spFound }
    }
    $spNewCount = @($spPlan | Where-Object { $_.IsNew }).Count
    $spSightCount = 0
    foreach ($spP in $spPlan) { $spSightCount += @($spP.Comments).Count }
    $spRepoList = @($spPlan | ForEach-Object { $_.Repo } | Sort-Object -Unique)

    if (-not $Apply) {
        Say "PREVIEW ONLY. $spNewCount signal(s) would become issues on $slug. Re-run with -Apply to create them."
        if ($spSightCount -gt 0) { Say "  $spSightCount sighting(s) would be posted as comments on their signals' issues, shown below each signal." }
        foreach ($spR in $spRepoList) { Write-VisibilityLine -VlGh $gh -VlRepo $spR }
        Write-ListCheckLine
        $spHeldIds = @()
        foreach ($spP in $spPlan) {
            $s = $spP.Sig
            Write-Output ''
            Write-Output "--- $($s.id) ------------------------------------------------------------"
            if ($spP.IsNew) {
                Write-Output "TITLE: $($spP.TitleText)"
                if (([string](Get-Prop $s 'title' '')).Trim() -eq '') {
                    Write-Output "       (title taken from the detail's first sentence - the whole detail is in the body below)"
                }
                Write-Output "BODY:"
                Write-Output $spP.BodyText
            }
            else {
                Write-Output "ISSUE: $($spP.NumText) on $($spP.Repo) - already published; only its sightings below are sent"
            }
            for ($spK = 0; $spK -lt @($spP.Comments).Count; $spK++) {
                Write-Output ''
                Write-Output "COMMENT $($spK + 1) -> $($spP.Repo) $($spP.NumText) (sighting recorded $(Format-LocalStamp (Get-Prop $spP.Comments[$spK].Sight 'at' '?'))):"
                Write-Output $spP.Comments[$spK].Body
            }
            $spCleared = $spClearGiven -and ($s.id -eq $Id)
            Write-OutboundFindings -WfId $s.id -WfFindings $spP.Found -WfCleared $spCleared -WfHeld $spHeldText
            if (@($spP.Found).Count -gt 0 -and -not $spCleared) { $spHeldIds += $s.id }
        }
        Write-Output ''
        if ($spHeldIds.Count -gt 0) {
            Say ("$($spHeldIds.Count) signal(s) hold findings, so -Apply would send nothing: " + ($spHeldIds -join ', ') +
                 ". Each finding names a place in the text above, never the text. To send one anyway, on the operator's answer for that signal: -Apply -Id <id> -Clearance '<why it may be published>'.")
        }
        Say 'Read the bodies above. Anything from a quarantined project must be a reference, not content.'
        exit 0
    }

    # THE OUTWARD GUARD, and it sits HERE rather than at the pre-flight above.
    # The preview above sends nothing; its one outward call, the visibility read,
    # asks the guard itself and fails open to 'could not tell'. So guarding the
    # preview here would flip a path that proceeds into one that refuses, which the
    # guard must never do - it changes only WHY the outward half is skipped.
    # Everything after this line leads to the loop that creates issues and posts comments.
    # It is still after Resolve-Gh and Get-SignalsDestination, so the message below
    # can truthfully say both succeeded.
    $owBlocked = Test-OutwardBlocked
    if ($null -ne $owBlocked) {
        $owCmds = @()
        foreach ($spP in $spPlan) {
            if ($spP.IsNew) { $owCmds += "gh api --method POST repos/$slug/issues" }
            foreach ($spC in @($spP.Comments)) {
                $owNum = '<new>'
                if (-not $spP.IsNew) { $owNum = "$(Get-Prop $spP.Sig 'issue' '?')" }
                $owCmds += "gh api --method POST repos/$($spP.Repo)/issues/$owNum/comments"
            }
        }
        Fail 90 (Get-OutwardBlockedMessage -OwReason $owBlocked `
            -OwCommands @($owCmds | Select-Object -Unique) `
            -OwAssurance 'gh WAS found and a destination WAS chosen - this refusal says nothing about either. Nothing was pushed and no signal record was written.')
    }

    foreach ($spR in $spRepoList) { Write-VisibilityLine -VlGh $gh -VlRepo $spR }
    Write-ListCheckLine

    # THE HOLD. Every pending record is checked on the exact title, body and comments the loop below
    # sends, before any of them is sent, and one uncleared finding sends nothing at all. Holding only
    # that signal and sending the rest would make what one confirmation published depend on signals
    # the operator did not read. Exit 95, 'a mandatory answer was not supplied': the answer missing is
    # the clearance, which the wrapper can ask for and cannot judge. Nothing is written before this
    # point, so a held run leaves every record as it was. Only finding lines are printed, never a body.
    # A clearance covers everything its one signal sends in this run, report and sightings alike.
    $spHeld = @()
    $spCounts = @{}
    foreach ($spP in $spPlan) {
        $s = $spP.Sig
        $spCounts[$s.id] = @($spP.Found).Count
        if ($spCounts[$s.id] -eq 0) { continue }
        $spCleared = $spClearGiven -and ($s.id -eq $Id)
        Write-OutboundFindings -WfId $s.id -WfFindings $spP.Found -WfCleared $spCleared -WfHeld $spHeldText
        if (-not $spCleared) { $spHeld += $s.id }
    }
    if ($spClearGiven -and $spCounts[$Id] -eq 0) { Say "-Clearance is not needed: $Id has no findings, so nothing was cleared or recorded." }
    if ($spHeld.Count -gt 0) {
        Fail 95 ("Nothing was sent and no record was written: $($spHeld.Count) signal(s) hold findings not cleared: " + ($spHeld -join ', ') +
                 ". Read each with 'signals-push -Id <id>' (a preview). To send one anyway, on the operator's answer for that signal, re-run with -Apply -Id <id> -Clearance '<why it may be published>'. A clearance covers that one signal and is recorded on it.")
    }

    $failed = 0
    foreach ($spP in $spPlan) {
        $s = $spP.Sig
        $spSigPath = Join-Path $SignalsHome "$($s.id).json"
        $spClearUsed = $spClearGiven -and ($s.id -eq $Id) -and $spCounts[$s.id] -gt 0
        if ($spP.IsNew) {
            # THE PAYLOAD TRAVELS ON STANDARD INPUT, NOT AS A NATIVE ARGUMENT AND NOT IN A FILE. Do
            # not "simplify" this back to 'issue','create','--title',$issueTitle. Measured against a
            # .NET receiver parsed by CommandLineToArgvW - the same rules gh's Go runtime uses:
            #   raw --title      : 1/5 titles survive under Windows PowerShell 5.1, 5/5 under pwsh 7.6.3
            #   escaped --title  : 5/5 under 5.1, 1/5 under 7.6.3 (7.x escapes natively, so
            #                      pre-escaping arrives literal) - it would have to be host-conditional
            #   gh api --input   : 5/5 under BOTH
            # 5.1 does not escape a double quote inside a splatted native argument, so a title
            # quoting a status line is split at every quoted word and gh sees stray positionals.
            # A trailing backslash is worse: it escapes the closing quote and swallows the next
            # flag. Every argument below is a flag name, the repo slug or '-', none of which can
            # contain a quote. gh issue create has no --title-file (checked against gh 2.97.0),
            # which is why this is the api verb rather than the issue verb.
            #
            # '--input -' reads the body from standard input, which Invoke-Native -NativeInput writes
            # as UTF-8 with no byte-order mark from a console at any code page. It replaced a temp
            # file in TEMP, which a machine with an 8.3 short TEMP path was seen to keep after every
            # push: with no file written, there is none to leave.
            $payload = [ordered]@{ title = $spP.TitleText; body = $spP.BodyText }

            # --jq keeps gh to two lines. Not cosmetic: the API response echoes the issue BODY,
            # and signal evidence prose can itself contain a github.com/.../issues/<n> URL, which
            # a last-match-wins regex over the whole response would report as the new issue.
            $res = Invoke-Native -Exe $gh -Arguments @('api','--method','POST',"repos/$slug/issues",'--input','-','--jq','.number,.html_url') -NativeInput @(($payload | ConvertTo-Json -Depth 6))

            # THE RECORD IS WRITTEN STRAIGHT AFTER THE POST.
            if ($res.Code -ne 0) {
                # One line naming the signal and why - not gh's usage wall, which buries the
                # cause in forty lines of flags. The full text is reproducible by re-running.
                # Its sightings wait: there is no issue to post them on.
                $why = ''
                foreach ($ln in $res.Output) { if (-not [string]::IsNullOrWhiteSpace($ln)) { $why = $ln.Trim(); break } }
                if ($why.Length -gt 160) { $why = $why.Substring(0, 157) + '...' }
                if ([string]::IsNullOrWhiteSpace($why)) { $why = 'no output' }
                [Console]::Error.WriteLine("KEEL-STATE: $($s.id) NOT pushed: gh exited $($res.Code) - $why")
                $failed++
                continue
            }
            $num = $null
            $urlText = ''
            foreach ($ln in $res.Output) {
                $t = $ln.Trim()
                if ($null -eq $num -and $t -match '^\d+$') { $num = [int]$t }
                elseif ($urlText -eq '' -and $t -match '^https://\S+$') { $urlText = $t }
            }

            Set-Prop $s 'issue' $num
            Set-Prop $s 'issueUrl' $urlText
            Set-Prop $s 'pushedAt' (Now)
            # The title sent is kept, so a later comparison with the issue reads what was published
            # rather than rebuilding it with whatever builder is current then.
            Set-Prop $s 'issueTitle' $spP.TitleText
            $spFields = @('issue', 'issueUrl', 'pushedAt', 'issueTitle')
            # A clearance used is recorded on the one record it covered, in the same write as the
            # issue, so the record says what was published past a finding and why.
            if ($spClearUsed) {
                Set-Prop $s 'pushClearance' ([pscustomobject]@{ at = (Now); reason = $Clearance.Trim(); findings = $spCounts[$s.id] })
                $spFields += 'pushClearance'
            }
            Write-SignalFields $spSigPath $s $spFields
            Say "$($s.id) -> issue #$num  $urlText"
        }

        $spNum = Get-Prop $s 'issue' $null
        if ($null -eq $spNum -or @($spP.Comments).Count -eq 0) { continue }
        $spRepo = $spP.Repo
        $spList = @(Get-SightingList $s)
        foreach ($spC in @($spP.Comments)) {
            # The same route as the issue: the comment on standard input, --jq for its URL alone.
            $spRes = Invoke-Native -Exe $gh -Arguments @('api','--method','POST',"repos/$spRepo/issues/$spNum/comments",'--input','-','--jq','.html_url') -NativeInput @(([ordered]@{ body = $spC.Body } | ConvertTo-Json -Depth 6))
            $spAt = Get-Prop $spC.Sight 'at' '?'
            if ($spRes.Code -ne 0) {
                $why = ''
                foreach ($ln in $spRes.Output) { if (-not [string]::IsNullOrWhiteSpace($ln)) { $why = $ln.Trim(); break } }
                if ($why.Length -gt 160) { $why = $why.Substring(0, 157) + '...' }
                if ([string]::IsNullOrWhiteSpace($why)) { $why = 'no output' }
                [Console]::Error.WriteLine("KEEL-STATE: $($s.id) sighting of $(Format-LocalStamp $spAt) NOT posted: gh exited $($spRes.Code) - $why")
                $failed++
                continue
            }
            $spUrl = ''
            foreach ($ln in $spRes.Output) { $t = $ln.Trim(); if ($t -match '^https://\S+$') { $spUrl = $t; break } }
            # Recorded as it lands, onto the sighting object inside the record's own list, so a
            # failed one after it is retried alone and a posted one is never posted twice.
            Set-Prop $spC.Sight 'commentedAt' (Now)
            Set-Prop $spC.Sight 'commentUrl' $spUrl
            if ($spClearUsed) {
                Set-Prop $spC.Sight 'clearance' ([pscustomobject]@{ at = (Now); reason = $Clearance.Trim(); findings = $spCounts[$s.id] })
            }
            Set-Prop $s 'sightings' $spList
            Write-SignalFields $spSigPath $s @('sightings')
            Say "$($s.id) -> sighting of $(Format-LocalStamp $spAt) posted on #$spNum  $spUrl"
        }
    }
    # A push that did not happen must not report success to whatever called this. Bare exit:
    # each failure already printed its own line, and a summary line would be a second one.
    if ($failed -gt 0) { exit 99 }
    exit 0
}

# --------------------------------------------------------------------------- #
'adopt-signal' {
    # THE RETURN HALF OF P26. 'signals-push' sends a signal out as a GitHub issue; this
    # brings one back. Without it a signal filed on another machine could be READ here as
    # an issue and not recorded, resolved or closed through the wrapper, because
    # 'resolve-signal' looks its argument up in $SignalsHome and refuses at 94 when there is
    # no file. The only route left would be gh by hand, which is the
    # write-around-the-wrapper P4 and P15 exist to stop - and it closes an issue while keel
    # holds no record of the verdict.
    #
    # THIS ADOPTS INTO THE LOCAL STORE rather than teaching 'resolve-signal' about issues.
    # A second resolution path would have no local record to write a verdict
    # into, which is P3's "the file outranks the conversation" with the file removed. One new
    # verb, zero changes to the four existing ones.
    #
    # THE ORIGIN FIELDS ARE SUPPLIED, NOT PARSED, and that is a measurement rather than a
    # preference. An issue filed by hand need not match Format-IssueBody's shape - one has
    # been seen with no table, machine and version inline, and a date the generated line
    # does not carry. A parser written against the generated shape returns NOTHING on such
    # a case; one written against that prose breaks on the next generated one. Both fail by
    # returning an empty answer without raising - and here that silent-wrong-answer would
    # sit directly in front of a terminal, irreversible resolution. The operator triaging
    # has read the issue.
    Require-Param $Project 'Project'
    Require-Param $Phase   'Phase'
    Require-Param $Kind    'Kind'
    Assert-Enum   $Kind $SignalKinds 'Kind'
    if ($Issue -le 0) {
        Fail 90 "-Issue is required for 'adopt-signal' and must be a positive GitHub issue number, e.g. -Issue 12."
    }
    # Every argument is judged BEFORE the network call. A malformed -Id refused after the fetch
    # is still refused and still writes nothing, but it spends a round trip to say so.
    if ($Id -and $Id -notmatch '^S\d{4}$') {
        Fail 90 "-Id '$Id' is not a signal id. On 'adopt-signal' it is OPTIONAL and records the id this signal carries on the machine that FILED it, e.g. -Id S0007."
    }
    # -Title is the record's own short title, as on 'signal'. The issue's title is kept where it
    # always was, in origin.issueTitle.
    $adTitleText = $null
    if ($PSBoundParameters.ContainsKey('Title')) {
        if ([string]::IsNullOrWhiteSpace($Title) -or $Title -match "[`r`n]" -or $Title.Trim().Length -gt $TitleParamMaxChars) {
            Fail 90 "-Title must be one line of 1 to $TitleParamMaxChars characters. Nothing was written."
        }
        $adTitleText = $Title.Trim()
    }

    # -Phase is stored as TEXT and never looked up. The originating phase does not exist in any
    # state file on this machine, so Get-PhaseOrFail cannot apply. That exemption is the one
    # guard this verb loosens, and it loosens it for a record type that did not exist before -
    # nothing already stored changes meaning (charter P24). Get-PhaseOrFail itself is untouched.

    # Destination first, as in signals-push: with none chosen this verb
    # has no repo to read the issue from, and it never derives one from a checkout.
    $adSlug = Get-SignalsDestination
    if ([string]::IsNullOrWhiteSpace($adSlug)) { Fail 90 $NoDestinationText }
    $adGh = Resolve-Gh
    if ($null -eq $adGh) {
        Fail 90 'GitHub CLI not found. Looked on PATH and in the standard install locations. Install it, or adopt the issue from a shell where gh resolves.'
    }

    # THE OUTWARD GUARD, at this verb's pre-flight and after both resolvers. Unlike
    # signals-push this verb has no local-only branch to protect: every path from
    # here reaches the issue view below, so the pre-flight IS the outward point.
    $adBlocked = Test-OutwardBlocked
    if ($null -ne $adBlocked) {
        Fail 90 (Get-OutwardBlockedMessage -OwReason $adBlocked `
            -OwCommands @("gh issue view $Issue --repo $adSlug") `
            -OwAssurance 'gh WAS found and a destination WAS chosen - this refusal says nothing about either. No local record was written.')
    }

    # The store lock first, so the scan below and the write at the end are one step: two
    # adoptions of one issue at once would otherwise both pass the scan.
    Enter-WriteLock $SignalsHome 'the signal store'

    # REFUSE A SECOND RECORD FOR ONE ISSUE, BEFORE the network call. This covers two cases with
    # one test: re-adopting an issue already adopted, and adopting an issue keel ITSELF pushed
    # from a local signal - which would otherwise let two different resolutions be written for
    # one issue, with nothing to say which is keel's answer.
    #
    # ONE ISSUE IS ONE REPO AND ONE NUMBER (Get-SignalIssueRepo). The same number on another repo
    # is another issue, and comparing numbers alone refused a report filed on another repo because
    # a record here held that number on this machine's own.
    foreach ($adExisting in @(Get-Signals -Slug '' -FilterKind '')) {
        if ((Get-Prop $adExisting 'issue' $null) -ne $Issue) { continue }
        if (-not (Test-SameRepo (Get-SignalIssueRepo $adExisting $adSlug) $adSlug)) { continue }
        Fail 90 "Issue #$Issue on $adSlug is already held here as signal $($adExisting.id) (project $($adExisting.project), state $($adExisting.state)). One issue, one local record - adopting it again would let two resolutions be written for it."
    }

    # Read through Invoke-Native so the EXIT CODE decides. gh writes progress and even success
    # text to stderr, and a bare 2>&1 under $ErrorActionPreference = 'Stop' turns that into a
    # terminating error on a call that worked. A nonexistent number exits 1 with a GraphQL
    # resolution error, so the exit code carries it.
    $adFetch = Invoke-Native -Exe $adGh -Arguments @('issue','view',"$Issue",'--repo',$adSlug,'--json','number,title,state,url')
    if ($adFetch.Code -ne 0) {
        Fail 90 "Could not read issue #$Issue on $($adSlug): gh exited $($adFetch.Code). Nothing was written. gh said: $($adFetch.Text)"
    }
    $adIssue = $null
    try { $adIssue = $adFetch.Text | ConvertFrom-Json } catch { $adIssue = $null }
    # An empty response parses to $null WITHOUT throwing, so the try/catch above is not enough
    # and the crash would land later on the first property access.
    if ($null -eq $adIssue -or $null -eq (Get-Prop $adIssue 'number' $null)) {
        Fail 90 "Issue #$Issue on $($adSlug) returned no readable JSON. Nothing was written. gh said: $($adFetch.Text)"
    }

    $adTitle = [string](Get-Prop $adIssue 'title' '')
    $adState = [string](Get-Prop $adIssue 'state' 'UNKNOWN')
    $adUrl   = [string](Get-Prop $adIssue 'url' '')

    # The local id comes from THIS machine's counter, and that is settled by measurement rather
    # than by choosing: an originating id can already be occupied here, by another project's
    # signal with a terminal resolution recorded. Writing a
    # foreign signal under the origin's id would overwrite a recorded terminal resolution
    # through a door resolve-signal's own guard does not watch. The correspondence is kept in
    # 'origin' instead, and the ISSUE NUMBER is the common key across machines (P26).
    $adId = Next-SignalId

    # EVIDENCE IS A REFERENCE, NOT A COPY. An issue body is editable on GitHub, so a copy taken
    # now diverges from it silently and nothing detects that - one fact, two homes (P10).
    # Reference-mode evidence is also what P26 already requires of a quarantined project, so
    # this is keel's established shape for the problem rather than a new one.
    $adSig = [pscustomobject]@{
        id = $adId
        project = $Project
        phase = $Phase
        kind = $Kind
        title = $adTitleText
        detail = $adTitle
        evidence = "$adUrl - GitHub issue #$Issue on $adSlug, filed from another keel instance. The report body is on the issue."
        evidenceMode = 'reference'
        machine = $env:COMPUTERNAME
        keelVersion = (Get-KeelVersion)
        release = (Get-KeelRelease)
        created = (Now)
        state = 'OPEN'
        # Set from birth. This is what excludes an adopted record from 'signals-push', whose
        # pending set is OPEN signals with no issue - no new code causes that, and a test
        # measures it rather than assuming it.
        issue = $Issue
        issueUrl = $adUrl
        pushedAt = $null
        issueCommentedAt = $null
        issueClosedAt = $null
        resolvedAs = $null
        resolution = $null
        resolvedAt = $null
        # The block that makes the record foreign. No stored record has it, so every existing
        # row renders exactly as it does today (charter P24).
        origin = [pscustomobject]@{
            id = $null
            machine = $null
            project = $Project
            phase = $Phase
            issueTitle = $adTitle
            issueState = $adState
            adoptedAt = (Now)
        }
    }
    if ($Id) { $adSig.origin.id = $Id }
    if ($Name) { $adSig.origin.machine = $Name }

    $adId = Save-NewSignal $adSig
    Say "Adopted issue #$Issue as $adId ($Kind) from $Project $Phase. The issue is $adState on $adSlug."
    if ($null -ne $adTitleText) { Write-Output "TITLE: $(Format-IssueTitle $adSig)" }
    Say "  This record is FOREIGN: it was filed on another machine and is marked '<' in 'signals'."
    Say "  It is excluded from 'signals-push' - it already has an issue and was never pushed from here."
    Say "  Triage it as any other signal: keel-state.ps1 resolve-signal -Id $adId -As <PROMOTED|REJECTED|UNREPRODUCIBLE> -Detail '<why>' -CloseIssue"
    Say "  A PROMOTED verdict also needs -Addresses defect|instance. 'instance' leaves it OPEN and does not close the issue."
    exit 0
}

# --------------------------------------------------------------------------- #
'signals-relink' {
    # RE-POINTS STORED LINKS WHOSE ISSUES MOVED to another repo under the same numbers. A record's
    # issue is its repo and number (Get-SignalIssueRepo), so a record still linked to the repo its
    # issue left is read as on that repo: adopt-signal compares against it, and resolve-signal
    # -CloseIssue would comment on and close that number there, which may by then be someone
    # else's issue. Nothing else rewrites a link, and a hand edit of the store is what P15 rules out.
    #
    # EACH RECORD IS CHECKED AGAINST THE ISSUE IT WOULD POINT AT, BY TITLE, because a link
    # pointing at the wrong issue is the defect being repaired: re-pointing by number alone could
    # not tell a moved issue from an unrelated one with the same number. The title compared is the
    # one the issue was published with (Get-PublishedTitle), with runs of whitespace collapsed on both sides,
    # since GitHub keeps a title on one line. A record that does not match is listed and left alone
    # unless it is named with -Id, by someone who has read both titles.
    #
    # PREVIEW BY DEFAULT, and -Apply rewrites issueUrl ALONE, onto a fresh read, the way
    # signals-push records its call. The store lock is taken on every run, the preview's included,
    # before the store is read, so what a preview lists is what -Apply would have acted on then.
    # The cost: a command writing a signal meanwhile waits, and stops at 89 if this outlasts the
    # wait, since each record costs one GitHub read.
    #
    # -Issue IS THE ATTACH FORM: one known issue, attached to one OPEN record that has none. A push
    # can create an issue and fail to record its number, and then the record reads as never pushed
    # while the issue exists; adopting the issue would make a second record of the same defect. So
    # the issue is read and its title compared with the record's, exactly as a re-point is checked,
    # and a preview comes first. The refusals that need no network run before the read, and none of
    # them writes anything.
    if ($Issue -ne 0) {
        if ($PSBoundParameters.ContainsKey('From')) {
            Fail 90 "-From re-points records whose issues moved; -Issue attaches one issue to one record that has none. Use one form per call. Nothing was written and nothing was sent."
        }
        if ($Issue -lt 0) { Fail 90 "-Issue must be a positive GitHub issue number, e.g. -Issue 12. Nothing was written and nothing was sent." }
        Require-Param $Id 'Id'
        if ($Id -notmatch '^S\d{4}$') {
            Fail 90 "-Id '$Id' is not one signal id. The attach form takes exactly one, e.g. -Id S0007. Nothing was written and nothing was sent."
        }
        $atRepo = Get-SignalsDestination
        if ([string]::IsNullOrWhiteSpace($atRepo)) { Fail 90 $NoDestinationText }
        $atGh = Resolve-Gh
        if ($null -eq $atGh) {
            Fail 90 'GitHub CLI not found. Looked on PATH and in the standard install locations. Install it, or attach the issue from a shell where gh resolves.'
        }
        Enter-WriteLock $SignalsHome 'the signal store'
        $atPath = Join-Path $SignalsHome "$Id.json"
        if (-not (Test-Path -LiteralPath $atPath)) { Fail 94 "Signal '$Id' does not exist. Nothing was written and nothing was sent." }
        $atSig = Read-Json $atPath
        if ($null -eq $atSig) { Fail 96 "Signal '$Id' did not parse to an object. The file at '$atPath' is empty or truncated." }
        if ($atSig.state -ne 'OPEN') {
            Fail 90 "Signal '$Id' is $($atSig.state), not OPEN. Only an open record is attached to an issue. Nothing was written and nothing was sent."
        }
        $atHeld = Get-Prop $atSig 'issue' $null
        if ($null -ne $atHeld) {
            Fail 90 "Signal '$Id' already holds issue #$atHeld on $(Get-SignalIssueRepo $atSig $atRepo). A record with a link is re-pointed with -From, never attached again. Nothing was written and nothing was sent."
        }
        foreach ($atOther in @(Get-Signals -Slug '' -FilterKind '')) {
            if ((Get-Prop $atOther 'issue' $null) -ne $Issue) { continue }
            if (-not (Test-SameRepo (Get-SignalIssueRepo $atOther $atRepo) $atRepo)) { continue }
            Fail 90 "Issue #$Issue on $atRepo is already held here as signal $($atOther.id). One issue, one local record. Nothing was written and nothing was sent."
        }
        # THE OUTWARD GUARD, after both resolvers and every local refusal, so it changes only WHY the
        # read is skipped.
        $atBlocked = Test-OutwardBlocked
        if ($null -ne $atBlocked) {
            Fail 90 (Get-OutwardBlockedMessage -OwReason $atBlocked `
                -OwCommands @("gh issue view $Issue --repo $atRepo") `
                -OwAssurance 'gh WAS found and a destination WAS chosen - this refusal says nothing about either. Nothing was read and no signal record was written.')
        }
        $atRead = Read-RelinkIssue -RiGh $atGh -RiRepo $atRepo -RiNum $Issue
        if (-not $atRead.Ok) { Fail 90 "Could not read issue #$Issue on $($atRepo): $($atRead.Note). Nothing was written." }
        # A record with no link may have been pushed by either builder, so either title matches; a
        # record that stored the title it was published with is compared with that alone.
        $atWant = @()
        if ([string](Get-Prop $atSig 'issueTitle' '') -ne '') { $atWant += (Get-PublishedTitle $atSig) }
        else { $atWant += (Format-IssueTitleLegacy $atSig); $atWant += (Format-IssueTitle $atSig) }
        $atMatch = $false
        foreach ($atOne in $atWant) {
            if ([string]::Equals($atRead.Found, (([string]$atOne -replace '\s+', ' ').Trim()), [System.StringComparison]::Ordinal)) { $atMatch = $true }
        }
        $atLine = "$Id  attach #$Issue on $atRepo  MATCH"
        if (-not $atMatch) { $atLine = "$Id  attach #$Issue on $atRepo  MISMATCH  (title there: $($atRead.Found))" }
        Write-Output $atLine
        if (-not $Apply) {
            if ($atMatch) { Say "PREVIEW ONLY. Re-run with -Apply to attach issue #$Issue on $atRepo to $Id." }
            else { Say "PREVIEW ONLY. The titles differ. Attach it only if this issue IS this record's report: re-run with -Apply -Detail '<why it is this record's issue>'." }
            exit 0
        }
        if (-not $atMatch -and [string]::IsNullOrWhiteSpace($Detail)) {
            Fail 90 "The issue's title does not match signal '$Id', so it is not attached without a reason: re-run with -Detail '<why it is this record's issue>', which is recorded on it. Nothing was written."
        }
        Set-Prop $atSig 'issue' $Issue
        Set-Prop $atSig 'issueUrl' (Format-IssueLink $atRepo $Issue)
        Set-Prop $atSig 'issueTitle' $atRead.Found
        $atFields = @('issue', 'issueUrl', 'issueTitle')
        if (-not $atMatch) {
            Set-Prop $atSig 'attachReason' ([pscustomobject]@{ at = (Now); reason = $Detail.Trim() })
            $atFields += 'attachReason'
        }
        Write-SignalFields $atPath $atSig $atFields
        Say "Attached issue #$Issue on $atRepo to $($Id): the record now holds its number, link and title."
        exit 0
    }

    Require-Param $From 'From'
    $rlFrom = $From.Trim()
    if (-not (Test-RepoSlug $rlFrom)) {
        Fail 90 "-From '$From' is not owner/name (for example octo-org/keel-reports). Nothing was written and nothing was sent."
    }
    # The repo the issues moved TO is -Repo, or this machine's destination; with neither there is
    # nothing to compare against, and nothing is read.
    $rlTo = Get-SignalsDestination
    if ([string]::IsNullOrWhiteSpace($rlTo)) { Fail 90 $NoDestinationText }
    if (Test-SameRepo $rlFrom $rlTo) {
        Fail 90 "-From and the repo to re-point to are both $rlTo. Name the repo the issues moved FROM with -From and the one they moved to with -Repo. Nothing was written and nothing was sent."
    }
    $rlNamed = @()
    if (-not [string]::IsNullOrWhiteSpace($Id)) {
        foreach ($rlPart in ($Id -split ',')) {
            $rlOne = $rlPart.Trim()
            if ($rlOne -notmatch '^S\d{4}$') {
                Fail 90 "-Id '$rlOne' is not a signal id. Expected S<nnnn>, e.g. S0007, or several separated by commas. Nothing was written and nothing was sent."
            }
            $rlNamed += $rlOne
        }
    }
    $rlGh = Resolve-Gh
    if ($null -eq $rlGh) {
        Fail 90 'GitHub CLI not found. Looked on PATH and in the standard install locations. Install it, or re-point the links from a shell where gh resolves.'
    }

    Enter-WriteLock $SignalsHome 'the signal store'
    $rlSet = @(Get-Signals -Slug '' -FilterKind '' | Where-Object {
        ($null -ne (Get-Prop $_ 'issue' $null)) -and (Test-SameRepo (Get-IssueUrlRepo ([string](Get-Prop $_ 'issueUrl' ''))) $rlFrom)
    } | Sort-Object -Property id)

    # A name that is not in the set is refused before any network call: it would otherwise be
    # silently ignored, which reads as accepted.
    foreach ($rlOne in $rlNamed) {
        if (@($rlSet | Where-Object { $_.id -eq $rlOne }).Count -eq 0) {
            Fail 90 "Signal '$rlOne' is not a record linked to an issue on $rlFrom, so -Id cannot name it here. Nothing was written and nothing was sent."
        }
    }
    if ($rlSet.Count -eq 0) {
        Say "No signal record links to an issue on $rlFrom. Nothing to re-point."
        exit 0
    }

    # THE OUTWARD GUARD, site 6 of 6, after both resolvers and after the one local-only exit
    # above, so it changes only WHY the reads below are skipped.
    $rlBlocked = Test-OutwardBlocked
    if ($null -ne $rlBlocked) {
        Fail 90 (Get-OutwardBlockedMessage -OwReason $rlBlocked `
            -OwCommands @("gh issue view <n> --repo $rlTo, once for each of $($rlSet.Count) record(s)") `
            -OwAssurance 'gh WAS found and a destination WAS chosen - this refusal says nothing about either. Nothing was read and no signal record was written.')
    }

    $rlMatch = 0
    $rlMismatch = 0
    $rlUnread = 0
    $rlWritten = 0
    foreach ($rlSig in $rlSet) {
        $rlNum = Get-Prop $rlSig 'issue' $null
        $rlOld = [string](Get-Prop $rlSig 'issueUrl' '')
        $rlNew = Format-IssueLink $rlTo $rlNum
        $rlStatus = 'NOT READ'
        $rlNote = ''
        $rlRead = Read-RelinkIssue -RiGh $rlGh -RiRepo $rlTo -RiNum $rlNum
        if (-not $rlRead.Ok) { $rlNote = $rlRead.Note }
        else {
            $rlFound = $rlRead.Found
            $rlBuilt = ((Get-PublishedTitle $rlSig) -replace '\s+', ' ').Trim()
            if ([string]::Equals($rlFound, $rlBuilt, [System.StringComparison]::Ordinal)) { $rlStatus = 'MATCH' }
            else { $rlStatus = 'MISMATCH'; $rlNote = "title there: $rlFound" }
        }
        if ($rlStatus -eq 'MATCH') { $rlMatch++ } elseif ($rlStatus -eq 'MISMATCH') { $rlMismatch++ } else { $rlUnread++ }
        $rlIsNamed = $rlNamed -contains $rlSig.id
        $rlLine = "$($rlSig.id)  #$rlNum  $rlOld -> $rlNew  $rlStatus"
        if ($rlNote -ne '') { $rlLine += "  ($rlNote)" }
        if ($rlIsNamed) { $rlLine += '  [named]' }
        Write-Output $rlLine

        # A record that could not be read is never re-pointed, named or not: nothing says the
        # issue it would point at exists.
        if ($Apply -and ($rlStatus -eq 'MATCH' -or ($rlStatus -eq 'MISMATCH' -and $rlIsNamed))) {
            Set-Prop $rlSig 'issueUrl' $rlNew
            Write-SignalFields (Join-Path $SignalsHome "$($rlSig.id).json") $rlSig @('issueUrl')
            $rlWritten++
        }
    }

    Write-Output ''
    $rlSummary = "$($rlSet.Count) record(s) link to issues on $($rlFrom): $rlMatch MATCH, $rlMismatch MISMATCH, $rlUnread NOT READ on $rlTo."
    if ($Apply) {
        Say "$rlSummary Re-pointed $rlWritten record(s) to $rlTo; only issueUrl changed."
    }
    else {
        Say "PREVIEW ONLY. $rlSummary Re-run with -Apply to re-point the MATCH records. A MISMATCH record is re-pointed only when named with -Id; a NOT READ record never is."
    }
    # A read that did not complete is an outward act that did not complete.
    if ($rlUnread -gt 0) { exit 99 }
    exit 0
}

# --------------------------------------------------------------------------- #
'judge-signal' {
    # A SIGNAL READ, BELIEVED AND CONSCIOUSLY NOT SCHEDULED NEEDS A REPRESENTATION. Without
    # this verb its state is OPEN - byte-identical to a signal nobody has ever opened - so a
    # planner can re-judge signals that were already judged, invisibly, because the queue
    # carries no judgement for a planner to read.
    #
    # WHY A NEW VERB AND NOT A WIDENING OF resolve-signal. Charter P12 defaults to no
    # new verb, so this is the answer that had to be argued rather than the one that
    # needed a case. THREE things in that verb turn on -As: its own enum, the issue-close
    # retry guard which compares -As against the stored resolvedAs, and the -Addresses
    # requirement firing on PROMOTED. A fourth value would have to be made legal on all
    # three, and would then appear in that verb's own refusal text beside three verdicts
    # that END a signal - a mandatory answer whose name asserts something the code does
    # not do. adopt-signal was ADDED rather than teaching resolve-signal about issues, for
    # exactly this trade. What that bought THERE was one new verb and zero changes to the
    # four existing ones. It does NOT buy that here, and the difference is worth stating
    # rather than borrowing the slogan: adding this verb also changed resolve-signal's
    # terminal branch and the signals renderer. What it does buy is the thing charter P24
    # actually asks for - no existing INVOCATION changes behaviour and no stored record is
    # migrated, because both additions are read through Get-Prop with a default.
    #
    # NOTHING HERE CAN EXPRESS A VERDICT DERIVED FROM ELAPSED TIME OR ELAPSED
    # WORKSTREAMS, and that is a constraint rather than an omission. A sunset under which
    # a signal became REJECTED at the close of the next workstream touching a named path
    # was tried: both of its sunsets fired, and BOTH signals were still live when
    # re-measured, so the device would have marked two real defects declined. The operator
    # overruled it. A third value along the lines of LAPSED is FORBIDDEN, not merely
    # unnecessary: a design that lets the sunset be expressed is a failed design.
    $proj = Resolve-ProjectOrFail -StartPath $Path

    Require-Param $Id 'Id'
    if ($Id -notmatch '^S\d{4}$') { Fail 90 "-Id '$Id' is not a signal id. Expected S<nnnn>, e.g. S0007." }

    # -Phase REFUSES AT 97 AND NOT 95, and the code is chosen rather than defaulted. 95
    # is 'a mandatory answer was not supplied' and was the first choice - but the
    # 'signal' verb already answers a missing -Phase on this same store with 97, and the
    # sentence it prints there makes the same argument: deprioritisation is an act with an
    # author. One omission, one code. Note the neighbouring
    # -As and -Detail refuse at 90 for the mirror reason: resolve-signal refuses those
    # two through Require-Param at 90, and two verbs writing one record type must not
    # answer the same omission with two different codes.
    if ([string]::IsNullOrWhiteSpace($Phase)) {
        Fail 97 "-Phase is required. A judgement is an act with an AUTHOR: it records which phase read this signal and reached a verdict, which is exactly what distinguishes it from an inference drawn from elapsed workstreams (charter P25)."
    }
    Assert-PhaseId $Phase

    Require-Param $As 'As'
    # THE SET IS CLOSED AT TWO AND WRITTEN INLINE, matching resolve-signal, which writes
    # its own three-value set inline. $AddressesVals is a constant because TWO verbs now
    # share it; this set has one consumer, so a constant for it would be a new named
    # thing where the established local pattern does the job (charter P12).
    #
    # WHAT THESE TWO VALUES MEAN IS DEFINED IN EXACTLY ONE PLACE: the lines this verb
    # PRINTS - the success line below, and the legend the signals verb prints, which
    # agree with each other. Do not restate either meaning here, and do not quote it:
    # a copy is a second authority (charter P10), and it is the copy that goes stale.
    #
    # DEPRIORITISED exists because a signal deprioritised must be told apart from one disproved.
    # CONFIRMED exists because triage is not only about deferrals: in the triage passes
    # measured, most verdicts were not deferrals, so a trail able to record only deferrals
    # would leave the majority of a triage pass unrecorded. Both of those say why a value EXISTS, not
    # what it MEANS, which is why they stay.
    #
    # A GLOSS OF CONFIRMED WRITTEN HERE ONCE DISAGREED with the printed one - it declined to
    # make a scheduling call where the printed line does make one, so the two selected
    # different verdicts for the same signal. The copy diverged from the original inside the
    # change that created both, which is why neither meaning is restated here.
    $judgedAs = $As.ToUpper()
    Assert-Enum $judgedAs @('DEPRIORITISED', 'CONFIRMED') 'As'

    # -ReviewOn IS REQUIRED ON DEPRIORITISED AND PERMITTED ON CONFIRMED, and the asymmetry
    # is the same one resolve-signal already carries for -Addresses: required on PROMOTED,
    # refused on the two verdicts with no fix whose scope could be named. Here the two
    # verdicts assert OPPOSITE things about scheduling. For DEPRIORITISED the absence of a
    # return date IS the defect - the verdict says nothing is carrying this signal, and
    # without a date nothing ever will. For CONFIRMED the verdict says the queue is already
    # carrying it, so a date is a useful annotation rather than a missing answer.
    #
    # THE CITED FAILURE charter P24 asks for, because this TIGHTENS a contract: a batch of
    # DEPRIORITISED judgements, none scheduling a return and none moved since. Such a
    # verdict is indistinguishable in its CONSEQUENCES from dropping the signal quietly -
    # the record is honest and nothing acts on it.
    #
    # THE MIGRATION IS A READ, NOT A WRITE. No stored record is touched: existing judgements
    # keep the keys they have, and a DEPRIORITISED judgement with no reviewOn reads as
    # UNSCHEDULED rather than as due - see Get-ReviewState. Backfilling a date onto a verdict
    # nobody re-read is forbidden outright.
    #
    # 95 AND NOT 90, and the code is chosen rather than defaulted. set-waiting already answers
    # this exact omission - a missing -ReviewOn - with 95, and the rule the neighbouring
    # refusals above are built on decides the tie: two verbs writing one record type must not
    # answer the same omission with two different codes. Routing it through Require-Param
    # would be one line shorter and would refuse at 90, making a missing review date
    # indistinguishable from a malformed -Id.
    if ($judgedAs -eq 'DEPRIORITISED' -and [string]::IsNullOrWhiteSpace($ReviewOn)) {
        Fail 95 "-ReviewOn is required for a DEPRIORITISED judgement: the date this signal gets looked at again. A deferral with no return date is a signal dropped quietly, which is what this verdict exists NOT to be (CHARTER.md P5)."
    }
    # Validated whichever verdict it accompanies, so a bad date on a CONFIRMED judgement is
    # refused too. A review date in the PAST is deliberately accepted, exactly as set-waiting
    # accepts one: refusing it would be a new refusal with no cited failure (charter P13), and
    # the failure mode is self-correcting - a past date makes the judgement due immediately,
    # which is visible rather than silent.
    if (-not [string]::IsNullOrWhiteSpace($ReviewOn)) { Assert-Date $ReviewOn 'ReviewOn' }

    Require-Param $Detail 'Detail'

    # -Addresses is OPTIONAL here, and validated against the EXISTING constant rather
    # than a new one, so a triage that reaches a provisional classification can record
    # it before any fix exists.
    $judgedAddresses = ''
    if (-not [string]::IsNullOrWhiteSpace($Addresses)) {
        Assert-Enum $Addresses.ToLower() $AddressesVals 'Addresses'
        $judgedAddresses = $Addresses.ToLower()
    }

    # THE PHASE IS VALIDATED, NOT MERELY STORED AS TEXT - the one place this verb is
    # stricter than an existing one. adopt-signal deliberately stores its -Phase as text
    # and never looks it up, because the originating phase exists on another machine.
    # Here the judging phase is local by construction: triage happens in a keel session,
    # in a keel project. So Get-PhaseOrFail applies exactly as it does on 'signal', and
    # the consequence is that this verb refuses at 91 outside a project folder. That is
    # a new refusal on a NEW verb, so no existing invocation changes (charter P24).
    $jgState = Read-State $proj.Slug
    [void](Get-PhaseOrFail $jgState $Phase)

    $jgPath = Join-Path $SignalsHome "$Id.json"
    Enter-WriteLock $SignalsHome 'the signal store'
    if (-not (Test-Path -LiteralPath $jgPath)) { Fail 94 "Signal '$Id' does not exist." }
    Save-ReadSha $jgPath
    $jgSig = Read-Json $jgPath
    # An empty or truncated file parses to $null without throwing, so the crash would
    # otherwise land on the first property access below.
    if ($null -eq $jgSig) { Fail 96 "Signal '$Id' did not parse to an object. The file at '$jgPath' is empty or truncated." }

    # A TERMINAL SIGNAL IS REFUSED. It already carries its verdict, and annotating one
    # would stand a judgement beside a settled answer - two authorities on one question
    # (charter P10). Note what is NOT refused: a trail collected while the signal was
    # open still prints after it resolves. What cannot happen is a new judgement
    # arriving afterwards.
    if ($jgSig.state -ne 'OPEN') {
        Fail 90 "Signal '$Id' is $($jgSig.state), not OPEN. A judgement records that an OPEN signal was read and believed; one that has reached a terminal verdict already carries its answer."
    }

    # THE @() RE-WRAP IS LOAD-BEARING. ConvertFrom-Json unrolls a
    # one-element JSON array to a bare object, so a second call would otherwise be
    # appending to a scalar and .Count would throw under strict mode.
    #
    # IT APPENDS RATHER THAN REPLACES, built the way resolve-signal's instanceFixes
    # branch is built and for the same reason. A judgement can happen to the same signal
    # more than once - triage passes look at overlapping populations - so a scalar
    # judgedAs/judgedAt/judgedBy triple would silently overwrite the first, which is the
    # failure that branch's own comment records.
    #
    # DEPTH 3 FROM THE RECORD ROOT, deliberately: test-outward-guard.ps1's %TEMP%
    # fixture round-trips a whole signal record through ConvertTo-Json -Depth 14 at
    # every push, and a value nesting deeper than that would be truncated there.
    # instanceFixes already passes through that same fixture at the same depth.
    $jgTrail = @(Get-Prop $jgSig 'judgements' @())
    $jgAt = (Now)
    # AN ORDERED MAP RATHER THAN ONE LITERAL PER COMBINATION. One literal per combination,
    # chosen by an if, needs two literals for one optional key, four for two and eight for
    # three, and every copy has to be kept in step by hand. [ordered] preserves insertion
    # order through the [pscustomobject] cast, so the stored key order is at, phase, as,
    # addresses?, reviewOn?, detail - and a record carrying NEITHER optional key serialises
    # byte-identically to the one-literal form (verified under Windows PowerShell 5.1: both
    # forms give {"at":..,"phase":..,"as":..,"detail":..}).
    #
    # EACH OPTIONAL KEY IS WRITTEN ONLY WHEN AN ANSWER WAS SUPPLIED: an empty 'addresses' is
    # not a fact about the judgement, and a later query filtering on the field would have to
    # strip it. The same reasoning governs 'reviewOn', which is absent rather than empty on
    # a CONFIRMED judgement given no date.
    $jgOrdered = [ordered]@{ at = $jgAt; phase = $Phase; as = $judgedAs }
    if ($judgedAddresses -ne '') { $jgOrdered['addresses'] = $judgedAddresses }
    if (-not [string]::IsNullOrWhiteSpace($ReviewOn)) { $jgOrdered['reviewOn'] = $ReviewOn }
    $jgOrdered['detail'] = $Detail
    $jgEntry = [pscustomobject]$jgOrdered
    $jgTrail += $jgEntry
    Set-Prop $jgSig 'judgements' $jgTrail
    Write-GuardedJson $jgPath $jgSig

    Say "Signal $Id judged $judgedAs by $Phase. It STAYS OPEN: $Detail"
    Say "  $($jgTrail.Count) judgement(s) now recorded. This is NOT a terminal verdict, and no issue is closed."
    if ($judgedAs -eq 'DEPRIORITISED') {
        Say '  DEPRIORITISED = judged real and consciously not scheduled. A later triage reads this instead of re-deriving it.'
    }
    else {
        Say '  CONFIRMED = judged real and still queued. Re-judge it only where the surface it names has moved.'
    }
    # ECHOED FOR BOTH VERDICTS, because the date is STORED for both. Echoed only inside the
    # DEPRIORITISED branch, it would give an operator who dated a CONFIRMED judgement no
    # confirmation of the value they had just written down - a silent write is the one
    # thing this verb's own success lines exist to prevent.
    if (-not [string]::IsNullOrWhiteSpace($ReviewOn)) {
        Say "  Review on $ReviewOn. This does NOT close anything: the date re-raises the signal, it never resolves it (CHARTER.md P5)."
    }
    exit 0
}

# --------------------------------------------------------------------------- #
'signals' {
    $filterKind = ''
    if ($Kind) { Assert-Enum $Kind $SignalKinds 'Kind'; $filterKind = $Kind }

    # -Id SCOPES THE LISTING TO ONE SIGNAL. A flag this arm did not read would be inert
    # rather than merely unfiltered: 'signals -Id <id>' would print every row, byte for byte
    # what 'signals' prints, and accept a malformed id at exit 0 - while that is the command
    # a reader reaches for to observe one signal. Scoping rather than refusing the flag,
    # because the command a reader reaches for to look at one signal should show that signal.
    #
    # THE REFUSALS MIRROR signals-push -Id in this same file, message for message: bad shape
    # -> 90, no record -> 94. The id is looked up in the store directly rather than in the
    # filtered population, so an id that exists but is excluded by -Kind or -Project is not
    # reported as missing - it yields an empty listing, which is what the filters asked for.
    #
    # CHARTER P24: refusing a malformed id is a TIGHTENING, and it shipped with its cited
    # failure rather than on its own. Nothing is migrated because nothing is stored: this
    # changes what a call prints, not any record. A well-formed id prints its one signal,
    # which is what the caller asked for.
    $sigOnlyId = ''
    if (-not [string]::IsNullOrWhiteSpace($Id)) {
        if ($Id -notmatch '^S\d{4}$') { Fail 90 "-Id '$Id' is not a signal id. Expected S<nnnn>, e.g. S0007." }
        if (-not (Test-Path -LiteralPath (Join-Path $SignalsHome "$Id.json"))) { Fail 94 "Signal '$Id' does not exist." }
        $sigOnlyId = $Id
    }
    $all = @(Get-Signals -Slug $Project -FilterKind $filterKind)
    if ($sigOnlyId -ne '') { $all = @($all | Where-Object { $_.id -eq $sigOnlyId }) }
    $open = @($all | Where-Object { $_.state -eq 'OPEN' })

    if ($all.Count -eq 0) { Say 'No signals.'; exit 0 }

    # COMPUTED BEFORE ANY EARLY EXIT, because all three modes print these two numbers and
    # two of the three exit before the row loop. -Cluster is the mode that matters most
    # here: it is the command scripts/keel-session-start.ps1 NAMES in its nudge, so an
    # operator told that N deferrals are due lands in a listing that would otherwise show
    # neither the due count nor a single UNSCHEDULED marker - the nudge would advertise a
    # figure its own suggested command could not display.
    $sigToday  = [datetime]::ParseExact((Get-Date -Format 'yyyy-MM-dd'), 'yyyy-MM-dd', $null)
    $jgDue     = @($open | Where-Object { (Get-SignalReviewState -Signal $_ -Today $sigToday) -eq 'due' })
    $jgUnsched = @($open | Where-Object { (Get-SignalReviewState -Signal $_ -Today $sigToday) -eq 'unscheduled' })

    # WORDING IS LOAD-BEARING. scripts/keel-session-start.ps1 reads the number out of this
    # line with the pattern '(\d+)\s+deprioritised signal\(s\) DUE', so the digits, the word
    # 'deprioritised', the '(s)' and the upper-case DUE all have a reader outside this file.
    # Two files kept in step by nothing but a test, which is why this comment sits at every
    # site that prints the line. scripts/test-signal-judgement.ps1 guards it from both ends:
    # its row P26 runs the hook itself against a scratch store and fails if the hook's parse
    # stops reading this line, and its Get-ReviewCounts reads the line with a LONGER pattern
    # that begins with the hook's, so a wording change after the word DUE fails the suite's
    # count rows while leaving the hook untouched.
    #
    # PRINTED IN EVERY MODE, so the operator meets the same two numbers wherever they look
    # and the hook always has a line to parse. A zero here is a real reading - it says the
    # queue is scheduled - which is not the same fact as a missing line.
    $sigReviewLine = "$($jgDue.Count) deprioritised signal(s) DUE for review; $($jgUnsched.Count) unscheduled (no return date)."

    if ($Cluster) {
        # P25 promotes a DEFECT seen by two projects. Kind is a bucket, not a defect:
        # three unrelated gaps from two projects is n=1 three times, and reading that as
        # 'ACTS - n=2 reached' would be a triage instrument returning a verdict its data
        # does not support. Whether two signals are the SAME defect is a judgement
        # no clustering on 'kind' can make, so it is handed back rather than guessed.
        Say "Clustered by kind. Kind is a bucket, not a defect - promotion under P25 is judged per DEFECT."
        $needsJudging = $false
        foreach ($k in $SignalKinds) {
            $ofKind = @($open | Where-Object { $_.kind -eq $k })
            if ($ofKind.Count -eq 0) { continue }
            $projects = @($ofKind | ForEach-Object { $_.project } | Sort-Object -Unique)
            $acts = if (@('unsafe', 'refusal') -contains $k) { 'ACTS at n=1 - this kind never waits' }
                    elseif ($projects.Count -lt 2) { 'holds - one project, so every signal here is n=1' }
                    else { $needsJudging = $true; 'JUDGE PER DEFECT - see below' }
            Write-Output ("  {0,-10} {1,2} open across {2} project(s): {3}   [{4}]" -f $k, $ofKind.Count, $projects.Count, ($projects -join ', '), $acts)
        }
        if ($needsJudging) {
            Write-Output ''
            Say "More than one project filed that kind, which is NOT the same as one defect reaching n=2."
            Say "Read them with 'signals' and decide per defect: two signals describing the SAME defect"
            Say "promote; unrelated ones are still n=1 each and need an argued exception (charter P25)."
        }
        Write-Output ''
        Say $sigReviewLine
        exit 0
    }

    # Push state is shown, not merely stored. With a bare '*' on every OPEN row and no
    # issue number, a signal pushed days ago and one that had never left this machine
    # would render identically, and an operator would be told a signal was local when it
    # had already been pushed.
    # The MARK and the NUMBER both carry it: a mark alone says "these differ" without
    # saying the thing the operator actually needs, which is the issue number.
    $unpushedOpen = @($open | Where-Object { $null -eq (Get-Prop $_ 'issue' $null) })

    # -Brief IS THE MACHINE-READABLE FACE, for scripts/keel-session-start.ps1. It prints the
    # two summary lines and NO rows and NO legend, which is what makes it cheap enough to run
    # in every session the hook runs it in: the rows run to hundreds of lines and the hook needs two
    # numbers. It is placed after -Cluster so the two switches cannot interleave.
    if ($Brief) {
        Say "$($open.Count) open of $($all.Count) total; $($unpushedOpen.Count) open signal(s) not yet pushed."
        Say $sigReviewLine
        exit 0
    }

    foreach ($s in $all) {
        $issueNum = Get-Prop $s 'issue' $null
        # FOREIGN IS TESTED FIRST, and it has to be. An adopted record is open and carries an
        # issue, so without this branch it renders '*' - identical to a signal filed here and
        # pushed, which is the one thing a triaging operator must not confuse it with. The test
        # is Get-Prop on a property no stored record has, and Get-Prop returns its default for
        # a missing property, so every existing row takes the branch it takes today (P24).
        $isForeign = $null -ne (Get-Prop $s 'origin' $null)
        $mark = if ($isForeign) { '<' } elseif ($s.state -ne 'OPEN') { ' ' } elseif ($null -eq $issueNum) { '!' } else { '*' }
        $pushCol = if ($null -eq $issueNum) { 'LOCAL' } else { "#$issueNum" }
        Write-Output ("{0}{1}  {2,-6} {3,-9} {4,-16} {5,-9} {6}" -f $mark, $s.id, $pushCol, $s.kind, $s.project, $s.phase, $s.detail)
        # THE TRAIL PRINTS WHATEVER THE STATE, and the terminal line prints under it.
        # Rendering the trail only while the record is OPEN would erase every instance fix
        # from the listing at the exact moment the defect was finally resolved - so a later
        # reader would see a clean single resolution and could not tell that the defect had
        # taken several attempts. Existing rows are untouched: Get-Prop returns
        # its default for a property no stored record has (charter P24), so a record with
        # no trail prints exactly what it printed before.
        foreach ($fx in @(Get-Prop $s 'instanceFixes' @())) {
            Write-Output ("      INSTANCE FIXED {0}: {1}" -f (Format-LocalStamp (Get-Prop $fx 'at' '?')), (Get-Prop $fx 'detail' ''))
        }
        # THE JUDGEMENT TRAIL SITS AFTER THE INSTANCE-FIX TRAIL AND BEFORE THE TERMINAL
        # LINE, and the order is a decision rather than an accident. The terminal line
        # stays last because every stored record that has one already prints it there,
        # and moving it would change a rendered row - the P24 violation this whole
        # change is shaped to avoid. INSTANCE FIXED keeps its position because it is the
        # trail stored records actually carry, so appending after it leaves those rows
        # byte-identical. Both trail lines
        # carry their own 'at', so a reader needing true chronology has it on the line.
        #
        # THE VERDICT COMES BEFORE THE TIMESTAMP so that a reader scanning a long
        # listing meets the word that matters at a fixed column - the same reason
        # INSTANCE FIXED leads its own line.
        #
        # EVERY EXISTING ROW IS UNTOUCHED because this reads through Get-Prop with a
        # default, and Get-Prop returns that default for a property no stored record
        # has. That was measured, not predicted: the records in the store that carry no
        # instanceFixes already take exactly this branch on every listing (charter P24).
        foreach ($jg in @(Get-Prop $s 'judgements' @())) {
            $jgScope = Get-Prop $jg 'addresses' ''
            $jgSuffix = if ($jgScope -ne '') { " ($jgScope)" } else { '' }
            # THE REVIEW SUFFIX IS APPENDED, NEVER INSERTED, so every column to its left stays
            # where it is and a judgement carrying no date renders exactly what it rendered
            # before. It reads its state from Get-ReviewState rather than re-testing the
            # fields, because the count below reads the same rule and two copies of it would
            # be free to disagree.
            $jgOn = Get-Prop $jg 'reviewOn' ''
            $jgReview = switch (Get-ReviewState -Judgement $jg -Today $sigToday) {
                'due'         { " review $jgOn DUE" }
                'scheduled'   { " review $jgOn" }
                'unscheduled' { ' UNSCHEDULED' }
                default       { '' }
            }
            # A JUDGEMENT CARRIED FROM A RE-FILED SIGNAL SAYS SO, appended after the review suffix
            # for the same reason that suffix is appended; one without 'carriedFrom' renders as
            # before. Without it a judgement made on the old signal reads as one made on this one.
            $jgFrom = [string](Get-Prop $jg 'carriedFrom' '')
            if ($jgFrom -ne '') { $jgReview += " carried from $jgFrom" }
            Write-Output ("      JUDGED {0} {1} {2}{3}{4}: {5}" -f (Get-Prop $jg 'as' '?'), (Format-LocalStamp (Get-Prop $jg 'at' '?')), (Get-Prop $jg 'phase' '?'), $jgSuffix, $jgReview, (Get-Prop $jg 'detail' ''))
        }
        # SIGHTINGS AFTER THE JUDGEMENTS AND BEFORE THE TERMINAL LINE, appended so every row a stored
        # record already prints stays where it is; a record with none prints exactly what it did.
        foreach ($sgLine in @(Get-SightingList $s)) {
            $sgPosted = if (Test-SightingPending $sgLine) { '' } else { ' POSTED' }
            Write-Output ("      SEEN {0} {1} {2}{3}: {4}" -f (Format-LocalStamp (Get-Prop $sgLine 'at' '?')), (Get-Prop $sgLine 'project' '?'), (Get-Prop $sgLine 'phase' '?'), $sgPosted, (Get-Prop $sgLine 'detail' ''))
        }
        if ($s.state -ne 'OPEN') {
            # The scope suffix is OPTIONAL and appears only where the record carries the
            # key, which older records do not. Guarded on non-empty rather than on presence,
            # so a record written by some future path that does store '' still renders the
            # plain line.
            $rsScope = Get-Prop $s 'addresses' ''
            $rsSuffix = if ($rsScope -ne '') { " ($rsScope)" } else { '' }
            # A REFILED record says where it went, read through Get-Prop with a default, so a
            # record without the key prints exactly what it printed before (charter P24).
            $rsWent = [string](Get-Prop $s 'refiledInto' '')
            if ($rsWent -ne '') { $rsSuffix += " into $rsWent" }
            Write-Output ("      {0}{1}: {2}" -f $s.state, $rsSuffix, (Get-Prop $s 'resolution' ''))
        }
    }
    Write-Output ''
    Write-Output "  ! = open, LOCAL - never pushed, exists only on this machine"
    Write-Output "  * = open, pushed as the issue number shown"
    Write-Output "  < = FOREIGN - filed on another machine, adopted here from the issue shown"
    Write-Output "  INSTANCE FIXED = an occurrence was repaired while the DEFECT still stood"
    Write-Output "  JUDGED = read and judged with NO terminal verdict - the signal is still open"
    Write-Output "  DEPRIORITISED = judged real and consciously not scheduled; CONFIRMED = judged real, still queued"
    Write-Output "  UNSCHEDULED = deprioritised with no return date; 'review <date>' = when it is read again; DUE = that date has arrived"
    Write-Output "  SEEN = the defect seen again, recorded with 'signal -Id'; POSTED = sent to its issue as a comment"
    Write-Output "  REFILED into <id> = ended because the defect was re-filed as the signal named, which carries it on"
    Write-Output "  carried from <id> = a judgement copied from the signal named when it was re-filed as this one"
    Say "$($open.Count) open of $($all.Count) total; $($unpushedOpen.Count) open signal(s) not yet pushed."
    Say $sigReviewLine
    exit 0
}

# --------------------------------------------------------------------------- #
'resolve-signal' {
    Require-Param $Id 'Id'
    if ($Id -notmatch '^S\d{4}$') { Fail 90 "-Id '$Id' is not a signal id. Expected S<nnnn>, e.g. S0007." }
    Require-Param $As 'As'
    # REFILED IS A FOURTH VERDICT, AND THE ARGUMENT ABOVE 'judge-signal' IS MET RATHER THAN
    # CONTRADICTED. That comment declined a fourth -As value because it would sit in this enum, in
    # this verb's refusal text and in the retry guard beside three verdicts that END a signal while
    # not ending one. REFILED does end one: the old record becomes terminal exactly as the other three
    # make it, and what it adds is where the defect went - the open signal it was re-filed as, in
    # new words, which carries it on. So its name asserts nothing the code does not do.
    Assert-Enum $As.ToUpper() @('PROMOTED', 'REJECTED', 'UNREPRODUCIBLE', 'REFILED') 'As'
    Require-Param $Detail 'Detail'
    $asUpper = $As.ToUpper()

    # -Into NAMES THE SIGNAL A REFILED ONE WENT TO, and these checks need nothing but the arguments,
    # so they run before the store is read and before anything is written.
    #
    # WHY 95 FOR A MISSING -Into: it is a mandatory answer not supplied, as -Addresses is on PROMOTED
    # below; the wrapper can check that the answer names an open signal, not that it is the right one.
    #
    # WHY -Into IS REFUSED WITH THE OTHER THREE VERDICTS, though this verb dropped it silently before:
    # a dropped answer reads to the caller as an accepted one, so a mistyped verdict paired with -Into
    # would resolve the wrong way with nothing said - the reason -Addresses is refused off PROMOTED.
    # This is a tightening of an invocation that exited 0 (charter P24), shipped as a minor release
    # because the value refused was never read and no caller in this repository passed it.
    $rsInto = ''
    if ($asUpper -eq 'REFILED') {
        if ([string]::IsNullOrWhiteSpace($Into)) {
            Fail 95 "-Into S<nnnn> is required to resolve '$Id' as REFILED: the open signal it was re-filed as, which carries the defect on. Nothing was written."
        }
        # UPPER-CASED BEFORE ANY CHECK: -notmatch and the store's file names both ignore case, so a
        # lowercase id would pass every check below and be stored and printed in lowercase.
        $rsInto = $Into.Trim().ToUpperInvariant()
        if ($rsInto -notmatch '^S\d{4}$') { Fail 90 "-Into '$rsInto' is not a signal id. Expected S<nnnn>, e.g. S0007. Nothing was written." }
        if ($rsInto -eq $Id) { Fail 90 "-Into '$rsInto' is the signal being resolved. A signal is re-filed as ANOTHER open signal. Nothing was written." }
    }
    elseif (-not [string]::IsNullOrWhiteSpace($Into)) {
        Fail 90 "-Into is only meaningful with -As REFILED: it names the signal a re-filed one went to. A $asUpper signal went nowhere. Nothing was written."
    }

    # A clearance covers the closing comment, so it means nothing without -CloseIssue. Both checks
    # run before anything is written; $PSBoundParameters so a value of only spaces refuses.
    $rsClearGiven = $PSBoundParameters.ContainsKey('Clearance')
    if ($rsClearGiven -and -not $CloseIssue) {
        Fail 90 '-Clearance clears the findings in the closing comment, so it is only meaningful with -CloseIssue. Nothing was written.'
    }
    if ($rsClearGiven -and [string]::IsNullOrWhiteSpace($Clearance)) {
        Fail 95 "-Clearance needs the reason the closing comment's findings may be published, in the operator's words. Nothing was written."
    }

    $sp = Join-Path $SignalsHome "$Id.json"
    Enter-WriteLock $SignalsHome 'the signal store'
    if (-not (Test-Path -LiteralPath $sp)) { Fail 94 "Signal '$Id' does not exist." }
    Save-ReadSha $sp
    $sig = Read-Json $sp

    # A -Repo THAT DISAGREES WITH THE RECORD'S OWN LINK IS REFUSED HERE, before the terminal write
    # below, so nothing is written and nothing is sent. -CloseIssue acts on the repo the record's
    # link names; letting a typed -Repo win would reach the same number on another repo, which is
    # an unrelated issue. Without -CloseIssue, -Repo does nothing on this verb and is not checked.
    if ($CloseIssue -and -not [string]::IsNullOrWhiteSpace($Repo) -and $null -ne $sig -and $null -ne (Get-Prop $sig 'issue' $null)) {
        $rsLinked = Get-IssueUrlRepo ([string](Get-Prop $sig 'issueUrl' ''))
        if ($null -ne $rsLinked -and -not (Test-SameRepo $rsLinked $Repo)) {
            Fail 90 ("Signal '$Id' holds issue #$(Get-Prop $sig 'issue' '?') on $rsLinked, not on $($Repo.Trim()). -CloseIssue acts on the repo the record names. " +
                     "If that issue moved to $($Repo.Trim()) under the same number, re-point the record first: keel-state.ps1 signals-relink -From $rsLinked -Repo $($Repo.Trim()) " +
                     "(a preview; add -Apply to write). Nothing was written and nothing was sent.")
        }
    }

    # THE TERMINAL STATE IS STILL WRITTEN BEFORE gh IS CALLED. That ordering is deliberate -
    # the resolution is keel's own record and must survive a network that is not there. A
    # guard that refused EVERY second call would leave a resolution whose issue-close half
    # failed as a resolved signal, an open issue, and no supported route between them.
    #
    # The guard is NARROWED, NOT REMOVED, and the difference matters. Deleting it
    # would let a second call silently overwrite a recorded resolution, which is worse than
    # the defect it repairs. A second call is admitted only when ALL FOUR hold: -CloseIssue
    # was given, the recorded verdict matches the one supplied, an issue exists, and keel has
    # no record of having closed it. Each failure keeps its own message so the caller is told
    # which limb refused (charter P4 - fix the input, do not argue with the exit code).
    $isRetry = $false
    if ($sig.state -ne 'OPEN') {
        $already = "Signal '$Id' is already $($sig.state). Signals reach a terminal state once."
        if (-not $CloseIssue) {
            Fail 90 "$already Re-run with -CloseIssue to re-attempt ONLY the GitHub issue close."
        }
        if ((Get-Prop $sig 'resolvedAs' '') -ne $asUpper) {
            Fail 90 "$already It was resolved as $(Get-Prop $sig 'resolvedAs' 'nothing'), not $asUpper. A retry re-attempts the close; it does not change the verdict."
        }
        if ($null -eq (Get-Prop $sig 'issue' $null)) {
            Fail 90 "$already It has no GitHub issue, so there is nothing to close."
        }
        $closedOn = Get-Prop $sig 'issueClosedAt' $null
        if ($null -ne $closedOn) {
            Fail 90 "$already Its issue #$(Get-Prop $sig 'issue' '?') was closed on $(Format-LocalStamp $closedOn). There is nothing left to retry."
        }
        $isRetry = $true
    }

    # THE SIGNAL -Into NAMES IS READ HERE, after the retry guard and before any write, so every
    # refusal below leaves the store as it was.
    #   - It must exist (94, as an unknown -Id is).
    #   - On a first resolution it must be OPEN: a defect re-filed as a signal that is already
    #     resolved would point at a record that no longer carries it.
    #   - On a retry it must be the one stored: a retry re-attempts only the close, exactly as the
    #     guard above refuses a different verdict, so it cannot change where the signal went. Its
    #     state is not re-tested then, because the retry changes nothing about the resolution.
    #   - With -CloseIssue it must hold an issue. The closing comment names the new issue's link, and
    #     an old issue closed pointing at nothing is the one outcome this verdict exists to avoid, so
    #     the call refuses before gh is resolved or called at all.
    $rsIntoSig = $null
    if ($rsInto -ne '') {
        $rsIntoPath = Join-Path $SignalsHome "$rsInto.json"
        if (-not (Test-Path -LiteralPath $rsIntoPath)) { Fail 94 "-Into '$rsInto': signal '$rsInto' does not exist. Nothing was written." }
        # Recorded, so the carried judgement written below refuses at 89 if this record changed
        # after it was read.
        Save-ReadSha $rsIntoPath
        $rsIntoSig = Read-Json $rsIntoPath
        if ($null -eq $rsIntoSig) { Fail 96 "-Into '$rsInto': the record at $rsIntoPath is empty or unreadable. Nothing was written." }
        if ($isRetry) {
            $rsStoredInto = [string](Get-Prop $sig 'refiledInto' '')
            if ($rsStoredInto -ne $rsInto) {
                Fail 90 "Signal '$Id' is already REFILED into $rsStoredInto, not $rsInto (-Into). A retry re-attempts the close; it does not change where the signal went. Nothing was written."
            }
        }
        elseif ($rsIntoSig.state -ne 'OPEN') {
            Fail 90 "-Into '$rsInto' is $($rsIntoSig.state), not OPEN. A signal is re-filed as an OPEN signal that carries the defect on. Nothing was written."
        }
        if ($CloseIssue -and $null -eq (Get-Prop $rsIntoSig 'issue' $null)) {
            Fail 90 ("-Into '$rsInto' holds no GitHub issue yet, so the closing comment would point at nothing. Push it first: " +
                     "keel-state.ps1 signals-push -Id $rsInto (a preview; add -Apply to send), then re-run this command. Nothing was written and nothing was sent.")
        }
    }

    # A SIGNAL'S TITLE NAMES A DEFECT AND ITS EVIDENCE NAMES ONE INSTANCE OF IT, so this asks
    # which of the two a fix addressed. Without the question, a fix aimed at the instance
    # closes the issue and leaves the defect standing, permanently, because a resolved
    # signal is terminal and no later session has a reason to look again.
    #
    # THE NUMBER THAT MAKES IT MORE THAN BOOKKEEPING. A defect filed as 'nothing detects a
    # working-tree line-ending divergence from .gitattributes' carried ONE file as its
    # evidence. Repairing that file and closing the issue would have recorded the defect as
    # fixed; the detector that shipped instead found NINETEEN divergent files on its first
    # run, and the defect recurred after that.
    #
    # WHY exit 95 AND NOT 90. 95 is 'a mandatory answer was not supplied', which is exactly
    # this: the wrapper cannot judge whether the answer is TRUE, only that it was given.
    # The precedent is P21's -Reversible and -Observable on record-verdict, which refuse at
    # 95 for the same reason and are the shape this deliberately copies.
    #
    # WHY ONLY ON PROMOTED. A REJECTED or UNREPRODUCIBLE signal has no fix whose scope
    # could be described, so requiring the answer there would be ceremony - and charter P13
    # records what happens to ceremony. Supplying it anyway is refused rather than ignored,
    # because a silently-dropped answer reads to the caller as an accepted one.
    #
    # WHY THIS SITS BELOW THE RETRY GUARD AND NOT ABOVE IT. Placed above, it fires on every
    # -As PROMOTED call including the issue-close retry against an ALREADY-TERMINAL
    # record - which is a stored record being re-read through a changed contract, exactly
    # what charter P24 forbids. On a terminal scratch signal, the check placed above refuses
    # that retry at 95, telling the caller to resolve a signal already PROMOTED, where this
    # placement reaches the retry guard and names the real situation. A retry re-attempts
    # only the close and cannot amend the verdict, so it needs no answer about a fix.
    $addressesLower = ''
    if (-not $isRetry) {
        if ($asUpper -eq 'PROMOTED') {
            if ([string]::IsNullOrWhiteSpace($Addresses)) {
                Fail 95 ("-Addresses defect|instance is required to resolve '$Id' as PROMOTED. Say what the fix addressed. " +
                         "'defect' means the class is fixed and the signal becomes terminal, as a PROMOTED always did. " +
                         "'instance' means one occurrence is fixed, the defect stands, and the signal STAYS OPEN. " +
                         "A fix to the one file a signal names can leave the same defect in other files.")
            }
            Assert-Enum $Addresses.ToLower() $AddressesVals 'Addresses'
            $addressesLower = $Addresses.ToLower()
            if ($addressesLower -eq 'instance' -and $CloseIssue) {
                Fail 90 ("-CloseIssue cannot accompany -Addresses instance. The defect stands, so its issue stays open - " +
                         "closing it would report a defect as fixed while it stands. Re-run with -Addresses defect when the " +
                         "class itself is fixed, and the close happens then.")
            }
        }
        elseif (-not [string]::IsNullOrWhiteSpace($Addresses)) {
            Fail 90 "-Addresses is only meaningful with -As PROMOTED. A $asUpper signal has no fix whose scope could be named."
        }
    }

    if ($isRetry) {
        Say "Signal $Id is already $($sig.state); re-attempting the GitHub issue close only."
        if (-not [string]::IsNullOrWhiteSpace($Addresses)) {
            Say '  -Addresses is IGNORED on a retry: a retry re-attempts the close and does not amend a terminal resolution.'
        }
        if ($Detail -ne (Get-Prop $sig 'resolution' '')) {
            Say '  -Detail differs from the recorded resolution and is IGNORED: a retry does not amend a terminal resolution.'
        }
    }
    elseif ($addressesLower -eq 'instance') {
        # THE THREE TERMINAL FIELDS ARE NOT WRITTEN, and that is the whole design rather
        # than a shortcut. The retry guard above hangs off state -ne 'OPEN', so a record
        # left OPEN skips it - and if an instance fix had written resolvedAs, resolution
        # and resolvedAt, the NEXT resolution would overwrite them with no refusal and no
        # warning. The comment on that guard says a silent overwrite is 'worse than the
        # defect it repairs', so an implementation that reused those fields would re-create
        # that silent overwrite by a side door while fixing the instance case. Leaving them
        # null means there is no terminal verdict for a second call to destroy, and
        # 'resolvedAs' keeps one meaning: this signal is terminal.
        #
        # IT APPENDS RATHER THAN REPLACES. A defect can be chipped at more than once, and
        # a second instance fix must not erase the first - the trail is the evidence that
        # the defect outlived them.
        #
        # THE @() RE-WRAP IS LOAD-BEARING. ConvertFrom-Json unrolls a
        # one-element JSON array to a bare object, so a second call would otherwise be
        # appending to a scalar and .Count would throw under strict mode.
        $fixes = @(Get-Prop $sig 'instanceFixes' @())
        $fixes += [pscustomobject]@{ at = (Now); detail = $Detail }
        Set-Prop $sig 'instanceFixes' $fixes
        Write-GuardedJson $sp $sig
        Say "Signal $Id -> PROMOTED, but an INSTANCE only: $Detail"
        Say "  The signal STAYS OPEN and its issue is not closed. The defect this instance belongs to is unfixed."
        Say "  $($fixes.Count) instance fix(es) now recorded. Resolve with -Addresses defect once the class itself is fixed."
        exit 0
    }
    else {
        Set-Prop $sig 'state' $asUpper
        Set-Prop $sig 'resolvedAs' $asUpper
        Set-Prop $sig 'resolution' $Detail
        Set-Prop $sig 'resolvedAt' (Now)
        # THE ANSWER -Addresses MAKES MANDATORY IS PERSISTED. A wrapper that spends an exit 95
        # and an exit 90 enforcing an answer it then discards keeps the defect-versus-instance
        # distinction in this verb's control flow and nowhere in the stored record - and a
        # check asserting the state and the closed issue cannot see that, since both are
        # true. A mandatory question answered and then discarded is worse than not asking,
        # because the refusal tells the caller the answer is being recorded.
        #
        # WRITTEN ONLY WHEN NON-EMPTY. -Addresses is refused at 90 for a non-PROMOTED
        # verdict, so the value here is 'defect' or the empty string, and an empty
        # 'addresses' is not a fact about the resolution - resolvedAs already says the
        # verdict was REJECTED, and a scope answer is meaningless where there is no fix.
        # Storing '' would put a non-fact on every future REJECTED record for a later
        # query to strip, which is the shape of the defect this repairs.
        #
        # THE 'instance' BRANCH ABOVE NEEDS NOTHING: an instanceFixes entry already
        # MEANS addresses = instance, and writing the word beside it would be one fact
        # with two homes (charter P10).
        if ($addressesLower -ne '') { Set-Prop $sig 'addresses' $addressesLower }
        # WHERE A REFILED SIGNAL WENT, written only on REFILED, for the reason 'addresses' above is
        # written only when non-empty: a key every other verdict would carry empty is a non-fact.
        if ($rsInto -ne '') { Set-Prop $sig 'refiledInto' $rsInto }
        Write-GuardedJson $sp $sig
        if ($rsInto -ne '') { Say "Signal $Id -> $($asUpper) into $($rsInto): $Detail" }
        else { Say "Signal $Id -> $($asUpper): $Detail" }

        # A RE-FILED SIGNAL'S LAST JUDGEMENT GOES WITH IT, onto a new record that holds none. The
        # due and unscheduled counts read each OPEN signal's own last judgement, and the old record
        # is no longer OPEN, so without this a deferral with a return date stops being counted the
        # moment its signal is re-filed. Copied unchanged - verdict, return date, text, its time and
        # phase - and marked carriedFrom, so 'signals' can say where it came from. Not a read-through
        # from the counts to the old record, which would keep one signal's review state in two
        # records (charter P10).
        #
        # NOTHING IS COPIED ONTO A RECORD THAT HOLDS A JUDGEMENT: its own is the newer reading of the
        # defect. Here, on a first resolution only: a retry and an instance fix never reach this
        # branch, so a re-run does not copy twice. The line printed says which of the three outcomes
        # happened, so a missing copy is visible.
        if ($rsInto -ne '' -and $null -ne $rsIntoSig) {
            $rsOldJgs = @(Get-Prop $sig 'judgements' @())
            $rsNewJgs = @(Get-Prop $rsIntoSig 'judgements' @())
            if ($rsOldJgs.Count -eq 0) {
                Say "  No judgement to carry: $Id holds none."
            }
            elseif ($rsNewJgs.Count -gt 0) {
                Say "  $Id's last judgement is NOT carried onto $($rsInto): $rsInto holds $($rsNewJgs.Count) judgement(s) of its own."
            }
            else {
                $rsLastJg = $rsOldJgs[$rsOldJgs.Count - 1]
                $rsCarried = [ordered]@{}
                foreach ($rsJgProp in $rsLastJg.PSObject.Properties) { $rsCarried[$rsJgProp.Name] = $rsJgProp.Value }
                $rsCarried['carriedFrom'] = $Id
                Set-Prop $rsIntoSig 'judgements' @([pscustomobject]$rsCarried)
                Write-GuardedJson $rsIntoPath $rsIntoSig
                $rsCarriedOn = [string](Get-Prop $rsLastJg 'reviewOn' '')
                $rsCarriedWhat = [string](Get-Prop $rsLastJg 'as' '?')
                if ($rsCarriedOn -ne '') { $rsCarriedWhat += ", review $rsCarriedOn" }
                Say "  $Id's last judgement ($rsCarriedWhat) is carried onto $rsInto, marked carriedFrom $Id, so $rsInto's review state reads it."
            }
        }
    }

    # A GITHUB CALL THAT WAS MADE AND FAILED ENDS THE VERB AT 99, the code the exit table gives to
    # an outward act that did not complete, as signals-push and signals-relink end. Set only where
    # the comment POST or the issue close returned non-zero, after its line is printed; the local
    # resolution above is already written either way. The four paths that make no GitHub call (no
    # destination chosen, gh not resolved, the outward guard, a comment held for findings) never set
    # it and still end at 0: nothing was attempted there, and the guard's branch below says why.
    $rsCallFailed = $false
    $issueNum = Get-Prop $sig 'issue' $null
    if ($null -ne $issueNum) {
        if ($CloseIssue) {
            # A destination must still be chosen before anything is sent (charter P26); the issue
            # acted on is the one on the repo the record's link names, else on that destination.
            $slug = Get-SignalsDestination
            $rsIssueRepo = Get-SignalIssueRepo $sig $slug
            $gh = $null
            if (-not [string]::IsNullOrWhiteSpace($slug)) { $gh = Resolve-Gh }
            if ([string]::IsNullOrWhiteSpace($slug)) {
                # No destination chosen. The local resolution above is already
                # written, so this verb still exits 0 - it only says the issue was left alone.
                Say "  Issue #$issueNum NOT closed: $NoDestinationText The local resolution IS recorded; re-run with -CloseIssue once a destination is chosen."
            }
            elseif ($null -eq $gh) {
                Say "  Issue #$issueNum NOT closed: gh could not be resolved. Close it by hand, or re-run with -CloseIssue once it resolves."
            }
            elseif ($null -ne (Test-OutwardBlocked)) {
                # THE OUTWARD GUARD GETS ITS OWN BRANCH, and hanging it on a condition
                # above instead would be the bug. Those branches say no destination
                # was chosen or gh could not be resolved - and under the guard BOTH resolved,
                # so sharing one would assert the exact false reason the guard's message
                # exists to avoid. 'GitHub CLI not found' lives solely in signals-push,
                # adopt-signal and signals-relink.
                #
                # THE VERB'S OUTCOME IS PRESERVED: this takes the SAME continue path as the
                # branch above, at exit 0, and the local resolution was already written
                # further up. The verb refusing here would be the contract change nobody
                # asked for.
                #
                # BOTH declined commands are named, not one. This block guards two calls -
                # the comment POST and the issue close - and a message naming only the
                # first would leave the second untested while looking covered.
                $owResolveBlocked = Test-OutwardBlocked
                Say ("  Issue #$issueNum NOT closed: " + (Get-OutwardBlockedMessage -OwReason $owResolveBlocked `
                    -OwCommands @("gh api --method POST repos/$rsIssueRepo/issues/$issueNum/comments", "gh issue close $issueNum --repo $rsIssueRepo") `
                    -OwAssurance 'gh WAS found and a destination WAS chosen - this says nothing about either. The local resolution IS recorded.'))
            }
            else {
                # THE COMMENT TRAVELS ON STANDARD INPUT, NOT AS A NATIVE ARGUMENT. Same defect and
                # the same fix as 'signals-push' above, whose comment block carries the
                # measurement, and no temp file either, for the same reason. Measured against a compiled argument-counting receiver: a
                # -Detail quoting a heading - which charter P8 actively produces - arrived as
                # EIGHT arguments instead of seven, the quotes stripped, the comment truncated
                # at the first quoted word and the remainder delivered to gh as a stray
                # positional. gh issue close has no --body-file or --comment-file (checked
                # against gh 2.97.0), which is why the comment goes through the api verb.
                #
                # THE CLOSE ITSELF STAYS ON THE issue VERB. Once the comment is gone its
                # arguments are an integer, two literal flag names and the repo slug, none of
                # which can carry a double quote or a trailing backslash - the two shapes the
                # signals-push measurement identified. Swapping it for a second api call would
                # drop gh's own state_reason handling for no measured gain (charter P12).
                #
                # COMMENT FIRST, CLOSE SECOND, and each half recorded as it lands. Closing
                # first would strand a failed comment permanently: the retry above requires the
                # issue to be un-closed, so the resolution's reasoning could never be added
                # afterwards. Recording each half is also what lets a retry skip a comment that
                # already posted, so a retry cannot duplicate one, and what lets a completed
                # close refuse a retry without a network call - the offline case the retry
                # exists for.
                $commentOk = $true
                if ($null -eq (Get-Prop $sig 'issueCommentedAt' $null)) {
                    $commentBody = "Resolved as $($asUpper): $(Get-Prop $sig 'resolution' '')"
                    # A REFILED COMMENT NAMES THE NEW SIGNAL AND ITS ISSUE, so a reader of the old
                    # issue can follow the defect. The link is the new record's own: its stored link,
                    # else its number on the repo Get-SignalIssueRepo reads for it - never the old
                    # issue's repo, since the old and new issues can sit on different repos. The
                    # check above refused before this point if the new record held no issue.
                    if ($rsInto -ne '' -and $null -ne $rsIntoSig) {
                        $rsIntoUrl = [string](Get-Prop $rsIntoSig 'issueUrl' '')
                        if ([string]::IsNullOrWhiteSpace($rsIntoUrl)) {
                            $rsIntoUrl = "https://github.com/$(Get-SignalIssueRepo $rsIntoSig $slug)/issues/$(Get-Prop $rsIntoSig 'issue' '')"
                        }
                        $commentBody = "Resolved as $($asUpper) into $rsInto ($($rsIntoUrl.Trim())): $(Get-Prop $sig 'resolution' '')"
                    }
                    # THE COMMENT IS CHECKED LIKE A PUSHED BODY, with the same visibility line. On an
                    # uncleared finding neither the comment nor the close is made: the resolution is
                    # already recorded above, and a re-run with -Clearance reaches this point again
                    # through the retry path, since the issue is still open.
                    Write-VisibilityLine -VlGh $gh -VlRepo $rsIssueRepo
                    Write-ListCheckLine
                    $rsFound = @(Get-OutboundFindings -ObTitle '' -ObBody $commentBody -ObBodyName 'comment')
                    if ($rsFound.Count -gt 0) {
                        Write-OutboundFindings -WfId $Id -WfFindings $rsFound -WfCleared $rsClearGiven -WfHeld 'the comment and the close are not made until it is cleared'
                    }
                    if ($rsFound.Count -gt 0 -and -not $rsClearGiven) {
                        $commentOk = $false
                        Say "  Issue #$issueNum NOT commented on or closed: the closing comment holds $($rsFound.Count) finding(s), named above by place and never by text. The local resolution IS recorded."
                        Say "  To post it anyway, on the operator's answer: re-run the same command with -Clearance '<why it may be published>'."
                    }
                    else {
                        if ($rsClearGiven -and $rsFound.Count -eq 0) { Say '  -Clearance is not needed: the closing comment has no findings, so nothing was cleared or recorded.' }
                        # --jq for the same reason as signals-push: the response echoes the body
                        # back, and signal prose can itself contain a github.com issues URL.
                        $res = Invoke-Native -Exe $gh -Arguments @('api','--method','POST',"repos/$rsIssueRepo/issues/$issueNum/comments",'--input','-','--jq','.html_url') -NativeInput @(([ordered]@{ body = $commentBody } | ConvertTo-Json -Depth 6))
                        if ($res.Code -eq 0) {
                            Set-Prop $sig 'issueCommentedAt' (Now)
                            $rsFields = @('issueCommentedAt')
                            if ($rsClearGiven -and $rsFound.Count -gt 0) {
                                Set-Prop $sig 'commentClearance' ([pscustomobject]@{ at = (Now); reason = $Clearance.Trim(); findings = $rsFound.Count })
                                $rsFields += 'commentClearance'
                            }
                            Write-SignalFields $sp $sig $rsFields
                        }
                        if ($res.Code -ne 0) {
                            $commentOk = $false
                            Say "  Issue #$issueNum NOT closed: the closing comment could not be posted - $($res.Text)"
                            Say '  Nothing was closed. Re-run the same command with -CloseIssue to retry.'
                            $rsCallFailed = $true
                        }
                    }
                }
                if ($commentOk) {
                    $res = Invoke-Native -Exe $gh -Arguments @('issue','close',"$issueNum",'--repo',$rsIssueRepo)
                    if ($res.Code -eq 0) {
                        Set-Prop $sig 'issueClosedAt' (Now)
                        Write-SignalFields $sp $sig @('issueClosedAt')
                        Say "  Closed issue #$issueNum on $rsIssueRepo."
                    }
                    else {
                        Say "  Issue #$issueNum NOT closed: $($res.Text)"
                        Say '  The closing comment is posted. Re-run the same command with -CloseIssue to retry the close.'
                        $rsCallFailed = $true
                    }
                }
            }
        }
        else {
            Say "  This command did not close issue #$issueNum and did not read its state on GitHub. Re-run with -CloseIssue to close it, or close it by hand."
        }
    }
    if ($rsCallFailed) { exit 99 }
    exit 0
}

# --------------------------------------------------------------------------- #
# Items - work one project sends another on this machine (see 'items' above main).
'send' {
    # The sender is the project the working directory resolves to (charter P20); the receiver is named,
    # because nothing could derive it.
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $To 'To'
    Require-Param $Title 'Title'
    Require-Param $Detail 'Detail'
    if ($Title -match "[`r`n]" -or $Title.Trim().Length -gt $ItemTitleMaxChars) {
        Fail 90 "-Title must be one line of 1 to $ItemTitleMaxChars characters: it is what the receiving project's status shows. The whole of the work goes in -Detail. Nothing was written."
    }
    $snTitle = $Title.Trim()
    $snTo = $To.Trim()
    if ($snTo -eq $proj.Slug) {
        Fail 90 "-To '$snTo' is this project. An item carries work from one project to another; work for this project is planned here, with add-workstream or add-phase. Nothing was written."
    }
    $snReceiver = Get-KnownProjectName $snTo
    if ($null -eq $snReceiver) {
        Fail 91 "No project '$snTo' is known on this machine: the projects home holds no state.json and no state.json.shared-* for it. 'keel-state.ps1 list' prints the projects this machine knows, and -To takes one of their names. Nothing was written."
    }
    $snPhase = $null
    if (-not [string]::IsNullOrWhiteSpace($Phase)) {
        Assert-PhaseId $Phase
        $snState = Read-State $proj.Slug
        [void](Get-PhaseOrFail $snState $Phase)
        $snPhase = $Phase
    }

    # A quarantined project sends a REFERENCE, as its signal evidence is: the receiving project may
    # copy an item's text into its tracked files (charter P23).
    $snCfg = Read-ProjectConfig $proj.ConfigPath
    if (Test-Quarantine $snCfg) {
        $snMulti = ($Detail -match "`n") -or ($Detail -match "`r")
        if ($snMulti -or $Detail.Length -gt $EvidenceRefMaxChars) {
            Fail 97 ("Project '$($proj.Slug)' has quarantine on, so an item's detail must be a REFERENCE, not content: a local path plus a short description, on one line, at most $EvidenceRefMaxChars characters. You supplied $($Detail.Length) characters" + $(if ($snMulti) { ' across multiple lines' } else { '' }) + ". The receiving project may copy an item's text into its tracked files (charter P23). Nothing was written.")
        }
    }

    # Under the store's lock from the id to the write, so two sends at once cannot take one id. The
    # record is written to a temporary name the listing never reads, then moved onto its id, so no
    # reader meets a half-written item.
    Enter-WriteLock $ItemsHome 'the item store'
    Ensure-Dir $ItemsHome | Out-Null
    $snId = Next-ItemId
    $snItem = [pscustomobject]@{
        id          = $snId
        from        = $proj.Slug
        fromPhase   = $snPhase
        to          = $snReceiver
        title       = $snTitle
        detail      = $Detail
        created     = (Now)
        keelVersion = (Get-KeelVersion)
        state       = 'SENT'
        answeredAt  = $null
        into        = $null
        reason      = $null
    }
    $snPath = Join-Path $ItemsHome "$snId.json"
    $snTmp = Join-Path $ItemsHome ('.new-' + [guid]::NewGuid().ToString('N') + '.tmp')
    Write-Json $snTmp $snItem
    try { [System.IO.File]::Move($snTmp, $snPath) }
    catch [System.IO.IOException] {
        Remove-Item -LiteralPath $snTmp -Force -ErrorAction SilentlyContinue
        Fail 89 "Item id $snId was taken by another command while this one held the item store's lock, which a copy of keel without that lock can do. $(Get-WrittenNote) Re-run the command."
    }
    $script:WrittenList.Add("$snId.json")
    Say "Sent item $snId to '$snReceiver': $snTitle"
    Say "  It is in this machine's item store; nothing was written in either project. '$snReceiver' sees it in its status until it answers it there with answer-item, and 'items' here shows the answer."
    exit 0
}

# --------------------------------------------------------------------------- #
'answer-item' {
    # Run in the receiving project. Accepting names the plan item that now carries the work, which the
    # receiver registers with the verbs that exist first, so the item lands in its order through them;
    # nothing is created here. Declining needs the reason the sender will read.
    $proj = Resolve-ProjectOrFail -StartPath $Path
    Require-Param $Id 'Id'
    if ($Id -notmatch '^I\d{4}$') { Fail 90 "-Id '$Id' is not an item id. Expected I<nnnn>, e.g. I0001. Nothing was written." }
    Require-Param $As 'As'
    Assert-Enum $As @('accepted', 'declined') 'As'
    $aiAs = $As.ToLowerInvariant()
    $aiInto = $null
    if ($aiAs -eq 'accepted') {
        if ([string]::IsNullOrWhiteSpace($Into)) {
            Fail 90 "-Into is required to accept an item: the workstream (W<n>) or phase (W<n>.<p>) in this project that now carries it. Register new work with add-workstream or add-phase first. Nothing was written."
        }
        $aiInto = $Into.Trim()
        if ($aiInto -notmatch '^W\d+$' -and $aiInto -notmatch '^W\d+\.\d+[a-z]?$') {
            Fail 90 "-Into '$aiInto' is not a workstream or phase id. Expected W<n> or W<n>.<p>, e.g. W4 or W4.2. Nothing was written."
        }
        if (-not [string]::IsNullOrWhiteSpace($Detail)) {
            Fail 90 "-Detail is the reason an item is declined. An accepted item records where it landed, with -Into: drop -Detail. Nothing was written."
        }
    }
    else {
        if (-not [string]::IsNullOrWhiteSpace($Into)) {
            Fail 90 "-Into names where an accepted item lands; a declined item lands nowhere. Drop -Into. Nothing was written."
        }
        if ([string]::IsNullOrWhiteSpace($Detail)) {
            Fail 95 "-Detail is required to decline an item: the reason is what the sending project reads in 'items'. Nothing was written."
        }
    }

    Enter-WriteLock $ItemsHome 'the item store'
    $aiItem = Read-ItemOrFail $Id
    $aiPath = Join-Path $ItemsHome "$Id.json"
    Save-ReadSha $aiPath
    $aiTo = [string](Get-Prop $aiItem 'to' '')
    if ($aiTo -ne $proj.Slug) {
        Fail 90 "Item '$Id' was sent to '$aiTo', not to this project '$($proj.Slug)'. It is answered in '$aiTo', from that project's folder. Nothing was written."
    }
    $aiState = [string](Get-Prop $aiItem 'state' '')
    if ($aiState -ne 'SENT') {
        $aiWas = if ($aiState -eq 'ACCEPTED') { "into $(Get-Prop $aiItem 'into' '?')" } else { "with the reason: $(Get-Prop $aiItem 'reason' '')" }
        Fail 90 "Item '$Id' is already $aiState $aiWas, on $(Format-LocalStamp (Get-Prop $aiItem 'answeredAt' '?')). An item is answered once. Nothing was written."
    }

    if ($aiAs -eq 'accepted') {
        # D13: unfinished work, so the item is in the order, or delivered work, for an item that turns
        # out to be already done. Abandoned work, and a phase handed over, land in no order.
        $aiStateObj = Read-State $proj.Slug
        if ($aiInto -match '^W\d+$') {
            $aiNode = Find-Node $aiStateObj $aiInto
            if ($null -eq $aiNode -or $aiNode.role -ne 'workstream') {
                Fail 94 "-Into '$aiInto' names no workstream in this project's state. Register it with add-workstream first, or name one that exists. Nothing was written."
            }
            if ([string](Get-Prop $aiNode 'status' '') -eq 'ABANDONED') {
                Fail 90 "-Into '$aiInto' is ABANDONED, so an item accepted into it would land in no order. Accept it into unfinished work, or decline it. Nothing was written."
            }
        }
        else {
            $aiPh = Find-Phase $aiStateObj $aiInto
            if ($null -eq $aiPh) {
                Fail 94 "-Into '$aiInto' names no phase in this project's state. Register it with add-phase first, or name one that exists. Nothing was written."
            }
            $aiStage = [string](Get-Prop $aiPh 'stage' '')
            $aiWsNode = Find-Node $aiStateObj ([string](Get-Prop $aiPh 'ws' ''))
            $aiWsAbandoned = ($null -ne $aiWsNode -and [string](Get-Prop $aiWsNode 'status' '') -eq 'ABANDONED')
            if ($aiStage -eq 'abandoned' -or $aiWsAbandoned) {
                Fail 90 "-Into '$aiInto' is abandoned$(if ($aiWsAbandoned) { ', under the ABANDONED workstream ' + $aiWsNode.id } else { '' }), so an item accepted into it would land in no order. Accept it into unfinished work, or decline it. Nothing was written."
            }
            if ($aiStage -eq 'handed-over') {
                $aiSucc = [string](Get-Prop $aiPh 'handedOverTo' '?')
                Fail 90 "-Into '$aiInto' was handed over and is finished: $aiSucc continues it. Accept the item into $aiSucc. Nothing was written."
            }
        }
        Set-Prop $aiItem 'state' 'ACCEPTED'
        Set-Prop $aiItem 'into' $aiInto
    }
    else {
        Set-Prop $aiItem 'state' 'DECLINED'
        Set-Prop $aiItem 'reason' $Detail
    }
    Set-Prop $aiItem 'answeredAt' (Now)
    Write-GuardedJson $aiPath $aiItem
    $aiFrom = [string](Get-Prop $aiItem 'from' '?')
    if ($aiAs -eq 'accepted') { Say "Item $Id from '$aiFrom' ACCEPTED into $aiInto." }
    else { Say "Item $Id from '$aiFrom' DECLINED." }
    Say "  '$aiFrom' reads the answer with 'items'; its status stops showing the item."
    exit 0
}

# --------------------------------------------------------------------------- #
'items' {
    $proj = Resolve-ProjectOrFail -StartPath $Path
    if (-not [string]::IsNullOrWhiteSpace($Id)) {
        if ($Id -notmatch '^I\d{4}$') { Fail 90 "-Id '$Id' is not an item id. Expected I<nnnn>, e.g. I0001." }
        $itItem = Read-ItemOrFail $Id
        $itPhaseText = ''
        if ($null -ne (Get-Prop $itItem 'fromPhase' $null)) { $itPhaseText = " (phase $(Get-Prop $itItem 'fromPhase' ''))" }
        Say "$($itItem.id)  $(Get-Prop $itItem 'state' '?')"
        Say "  from:     $(Get-Prop $itItem 'from' '?')$itPhaseText"
        Say "  to:       $(Get-Prop $itItem 'to' '?')"
        Say "  title:    $(Get-Prop $itItem 'title' '')"
        Say "  sent:     $(Format-LocalStamp (Get-Prop $itItem 'created' '?')) under keel $(Get-Prop $itItem 'keelVersion' '?')"
        $itStateText = [string](Get-Prop $itItem 'state' '')
        if ($itStateText -eq 'ACCEPTED') { Say "  answered: $(Format-LocalStamp (Get-Prop $itItem 'answeredAt' '?')), accepted into $(Get-Prop $itItem 'into' '?')" }
        elseif ($itStateText -eq 'DECLINED') { Say "  answered: $(Format-LocalStamp (Get-Prop $itItem 'answeredAt' '?')), declined: $(Get-Prop $itItem 'reason' '')" }
        else { Say "  answered: not yet - answer it in '$(Get-Prop $itItem 'to' '?')' with answer-item" }
        Say '  detail:'
        foreach ($itLine in @(([string](Get-Prop $itItem 'detail' '')) -split "`r?`n")) { Write-Output "    $itLine" }
        exit 0
    }
    $itMine = @(@(Get-Items) | Where-Object { [string](Get-Prop $_ 'from' '') -eq $proj.Slug -or [string](Get-Prop $_ 'to' '') -eq $proj.Slug } | Sort-Object -Property id -Descending)
    if ($itMine.Count -eq 0) { Say "No items sent from or to '$($proj.Slug)' on this machine."; exit 0 }
    Say "Items sent from or to '$($proj.Slug)', newest first:"
    foreach ($itItem in $itMine) {
        $itWay = if ([string](Get-Prop $itItem 'from' '') -eq $proj.Slug) { "to $(Get-Prop $itItem 'to' '?')" } else { "from $(Get-Prop $itItem 'from' '?')" }
        $itAnswer = ''
        $itSt = [string](Get-Prop $itItem 'state' '')
        if ($itSt -eq 'ACCEPTED') { $itAnswer = "  into $(Get-Prop $itItem 'into' '?')" }
        elseif ($itSt -eq 'DECLINED') { $itAnswer = '  reason: ' + (([string](Get-Prop $itItem 'reason' '')) -replace '\s+', ' ').Trim() }
        Say ("  {0}  {1,-24} {2,-9} {3}{4}" -f $itItem.id, $itWay, $itSt, (Get-Prop $itItem 'title' ''), $itAnswer)
    }
    exit 0
}

# --------------------------------------------------------------------------- #
default {
    Fail 90 "Unknown command '$Command'. Run with no arguments for the verb list."
}

}
}
finally { Exit-WriteLocks }
