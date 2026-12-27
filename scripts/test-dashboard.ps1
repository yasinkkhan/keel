<#
    test-dashboard.ps1 - the suite for what keel's local dashboard shows:
    plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-dashboard.ps1 and its page in web/.

    WHY THIS EXISTS. The dashboard is a local web server that reads every project through the state
    tool and shows, in a browser, the projects and one list of what needs the operator. It must
    listen on the loopback address only, refuse any request for data without its per-start key, show exactly
    what the state tool reports, follow a change within seconds, take the remote reading once a
    minute and on its button, show every text as text, keep no copy of project data in the
    browser's cache, and write nothing of its own while it is only read. Its page starts Claude Code
    sessions and carries what they say and ask, so it must offer a start exactly where the server would
    make one, show what is asked whole, and send what was pressed or typed and nothing else. Each of
    those is a row here; the routes behind them are scripts/test-dashboard-runner.ps1's.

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
      C6   phases another person owns say so, a machine registered as no one is told, and every
           control that names starting stands in an item's box, where the server's answer is that it
           can start, or in a box for the operator's own text, one for a new project and one on the page of
           a project where the server would start such a session / the own name carries "(you)", and a
           planted Start with a click listener is found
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
      S7   while the reader takes 40 s the overview answers within 2 s and both state-tool reads run;
           the reader is not run again while no transcript moves / one moved line runs it once, and no
           sooner than a minute after the last
      S8   a finished phase with no session here stands on the day of its last verdict and says so, an
           abandoned one before the marker, and none reads as free / one with a record shows its cost
      S9   choosing a lane block marks its cards and brings the first into view, choosing a card marks
           its blocks / a block no session touched marks none
      S11  the sessions route needs the key and says no-store; a failed reading is told by its exit
           code, its text going to the server's error stream alone; text as text; a control names
           starting only where the server offers it; nothing but records written under the
           dashboard's folder
    THE PAGE'S OWN SESSIONS, a fifth server session (-Only talk) with a stand-in for claude.exe, over projects
    of its own, one of them quarantined, by real clicks and key presses:
      T1   Start or Continue stands in the home list, the tree, the lanes, the list, Next and a phase's
           panel exactly where the server would start the item, and the reasons elsewhere; a click starts
           it and opens the panel; a close-out and a workstream to plan start too; "done in session" /
           a delivered need brings the control; a phase delivered elsewhere does not say done
      T2   a project that is open draws the warning with that session named and starts nothing; going on
           starts one, leaving it none; a refusal stands beside its own control / none open, no warning
      T3   the bar holds "my settings" and what the server offers, with the chosen model's efforts; a
           choice outlives a reload and goes with the start; the panel's mode reaches the session /
           another list from the stand-in, another bar
      T4   every message once, in order and whole, one of 200,000 characters among them; a cut result
           says how much is left; formatting as elements, an HTML element as text; the head's figures;
           the panel's height; its address; the cache's line after each time / an element the page makes
      T5   Allow, Deny with words, choices, one's own words and an answer from the reply box reach the
           stand-in as given; a withdrawn request leaves / Deny does not allow
      T6   Enter sends once, Shift+Enter not; the box grows; Proceed only while a reply is waited on;
           typed text outlives a redraw / an empty box sends nothing
      T7   Stop ends the turn, End the session, and one that ended by itself says why / closing the
           panel ends nothing
      T8   a session that waits has one line on the home list and counts in the menu, and the line leaves
           after the answer; the waiting message's mark, for each of the three, and its link / a session
           at work has none
      T9   with sessions side by side in one project and in two, each answer reaches its own
      T11  what a session said is in no address, in no answer but the session route's and in no file of
           the browser, nor is what was typed and stood 8 s in each box, sent or not; a quarantined
           project's name is in no address / the session route holds it, and a title is in those files
    AFTER A STOP, AND IMAGES, a sixth server session (-Only stop) over two projects of its own; the stand-in
    writes a transcript of each session, and the server is stopped and started again:
      P1   beside an item whose session stopped: what it was doing, Reopen, its own control and a link,
           a reply's text as text / an item with no session has none of it
      P2   Reopen beside the item and in the panel resumes that session; the reply box is off until
           then; with another session open the warning names it first, and Leave it starts nothing; one
           that was ended here reopens too
      P3   one whose transcript is gone says why it cannot be reopened, in both places / put back, it
           is offered
      P4   the panel shows what was said before the stop as it did then / what is said after stands below
      P5   pasted images are shown small, one can be removed, the rest reach the session byte for byte
           and in order; an image alone; a real paste; each limit refused and said; kept when sending
           fails; none with Proceed or with an answer; none in a file of the browser / at each limit
           they are taken, a message without one holds none, a text beside an image is the paste
    THE HOME PAGE AND THE SCHEMES, a seventh server session (-Only home) over four projects of its own, and
    one server more with no project at all:
      C1   a project is moved by its grip, over a redraw meanwhile, and by the arrow keys, the focus staying
           on it; Escape leaves it; the order outlives a restart, a new project first / with none saved the
           state tool's
      C2   an archived project stands in a folded part, its entries on the home list under a label, over a
           reload; Restore puts it back, and nothing in it changed / the others have no label
      C3   the box on a project's page keeps text, caret and focus over a redraw, sends the text and the
           image as given, lists the session, and warns of an open one / Leave it starts none
      C4   a text that is an item's message is refused there with where to press, and stays in the box
      C5   after a restart the sessions under both boxes say what they were doing, reopen in their own
           folder, or say why not / none under another project's
      C7   the New project button opens its box; each start has an empty folder of its own; one that waits
           is on the home list / with projects the home list stands as before, with none only the box shows
      C8   in each scheme every text on ten views is 4.5 to 1 on its ground and every mark that says something
           3 to 1; the choice outlives a reload and a restart; as this computer follows the browser; no
           colour is written outside the schemes / a text in its ground's colour, a planted colour
    Rows named HARNESS- check the fixtures and the instruments and pass whatever server runs; a row
    named <check>-case- needs the dashboard to pass; a <check>-control- row may pass without it.

    NOT COVERED: how a transcript becomes a record (scripts/test-dashboard-sessions.ps1 holds that);
    which transcripts the server opens (scripts/test-dashboard-runner.ps1 holds that); the reader
    stopped after 600 s;
    a linked worktree's transcripts; that a redraw keeps the list's place and open details;
    browsers other than Edge; how the page looks beyond the rows L6, L7, L8 and C8, the
    lanes' arrows among it (their count and ends are read, their drawing is not); the server's own search for
    keel-state.ps1 when -StateTool is not given; opening a browser without -NoBrowser; HEAD
    requests; what a real project shows, which is read in real use, not here; the installed Claude
    Code, which no run starts: what it says is as the stand-in says it.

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
    where a row needs it, and otherwise runs the reader beside the server under test. A third, given as
    -Claude to every server that takes it, stands for claude.exe: the C# program in the source of
    scripts/test-dashboard-runner.ps1, read out of that file and compiled here. A DECLARED coupling: a
    value or word renamed there stops the fifth, the sixth and the seventh session.

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-dashboard.ps1
      ... -List                    every row, passing rows included
      ... -Only pages|list|talk|stop|home   the first three sessions, the fourth, the fifth, the sixth
                                   or the seventh, so that the five can run at once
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
    [ValidateSet('', 'pages', 'list', 'talk', 'stop', 'home')][string]$Only = ''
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
        $script:DhStarted++
        if ($script:DhTakesClaude) { $dhPsi.Arguments += (' -Claude "{0}"' -f $script:DhClaude); $script:DhStartedWith++ }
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
    # The programs named claude.exe this server started, looked at while it runs.
    foreach ($dhP in @(Get-CimInstance Win32_Process -Filter "Name='claude.exe' AND ParentProcessId=$($DhSrv.Proc.Id)" -ErrorAction SilentlyContinue)) {
        if ($dhP.ExecutablePath -ine $script:DhClaude) { $script:DhOtherClaude += 'a program that is not the stand-in' }
    }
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
    # In one-byte and in two-byte form: the browser's session files hold the second.
    $dhLatin = [System.Text.Encoding]::GetEncoding(28591)
    $dhWide = $dhLatin.GetString([System.Text.Encoding]::Unicode.GetBytes($DhMarker))
    $dhN = 0
    foreach ($dhF in @(Get-ChildItem -LiteralPath $DhDir -Recurse -File -Force -ErrorAction SilentlyContinue)) {
        try { $dhText = $dhLatin.GetString([System.IO.File]::ReadAllBytes($dhF.FullName)) } catch { continue }
        if ($dhText.Contains($DhMarker) -or $dhText.Contains($dhWide)) { $dhN++ }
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
# listener of its own, or one carrying an action attribute, whose own text names starting; the text of a
# live element inside another is the inner one's. The page's own start controls stand in 'offers', by
# the place and the item of their box; 'boxes' is every such box, with the reasons it and its line give.
# Those of the boxes for the operator's own text stand in 'starters', by kind and project.
$DhStartExpr = @'
JSON.stringify((function () {
  var hits = []; var offers = []; var starters = []; var els = document.querySelectorAll('*'); var kinds = ['click', 'mousedown', 'mouseup', 'pointerdown', 'pointerup', 'keydown'];
  var live = new Set();
  function attr(e, a) { return e.getAttribute(a) || ''; }
  for (var i = 0; i < els.length; i++) {
    var e = els[i];
    if (e.matches('button, a, input, select, summary, [role="button"], [tabindex]')) { live.add(e); continue; }
    var l = getEventListeners(e); for (var k = 0; k < kinds.length; k++) { if (l[kinds[k]] && l[kinds[k]].length) { live.add(e); } }
  }
  function own(e) {
    var t = '';
    e.childNodes.forEach(function (c) { if (c.nodeType === 3) { t += c.data; } else if (c.nodeType === 1 && !live.has(c)) { t += own(c); } });
    return t;
  }
  for (i = 0; i < els.length; i++) {
    e = els[i];
    if (live.has(e)) {
      var t = own(e) + ' ' + (e.value || '') + ' ' + attr(e, 'title') + ' ' + attr(e, 'aria-label');
      if (/\bstart\b/i.test(t) || e.matches('.act-start')) {
        var box = e.matches('button.act-start') && e.closest('.act[data-can="1"]');
        var own2 = e.matches('button.starter-go') && e.closest('.starter');
        if (box) { offers.push(attr(box, 'data-place') + '|' + attr(box, 'data-item')); }
        else if (own2 && attr(own2, 'data-can') === '1') { starters.push(attr(own2, 'data-kind') + '|' + attr(own2, 'data-ref')); }
        else if (own2 && !e.getClientRects().length) { continue; }
        else { hits.push(e.tagName + (e.id ? '#' + e.id : '') + ': ' + t.replace(/\s+/g, ' ').substring(0, 60)); }
      }
    }
    if (e.hasAttribute('data-action')) { hits.push(e.tagName + '[data-action]'); }
  }
  var boxes = Array.prototype.map.call(document.querySelectorAll('.act'), function (b) {
    var line = b.closest('li.phase, li.ahead, div.block');
    var why = Array.prototype.map.call(b.querySelectorAll('.act-why'), function (w) { return attr(w, 'data-why'); });
    if (line) {
      line.querySelectorAll('.reason').forEach(function (w) { why.push(attr(w, 'data-reason')); });
      if (line.querySelector('.held')) { why.push('replan-hold'); }
    }
    return { place: attr(b, 'data-place'), project: attr(b, 'data-ref'), item: attr(b, 'data-item'), can: attr(b, 'data-can'), how: attr(b.querySelector('.act-start') || b, 'data-how'), word: (b.querySelector('.act-start') || { textContent: '' }).textContent, why: why.sort().join(' ') };
  });
  return { hits: hits, offers: offers, starters: starters, boxes: boxes, scanned: els.length };
})())
'@

# What the page offers to start on the view it shows, beside what the server says of each item there:
# one line per fault. A project's view must hold a box for each unfinished phase in the list, the tree
# and the lanes, one for each item named next, and one in the tree for each workstream to close or
# plan; the home view one per phase at the human gate. A control stands exactly where the server would
# start the item, and what is in the way, as the server says it, on the box or its line. A start of the
# operator's own text stands in the home page's box, and in that of the project shown where the server
# would make one.
function Get-DhStartFaults {
    param($DhSrv, $DhShown, [string]$DhName = '')
    $dhHead = @{ 'X-Keel-Key' = $DhSrv.Key }
    $dhBad = @(@($DhShown.hits) | Where-Object { $_ } | ForEach-Object { "names starting: $_" })
    $dhWant = @{}
    $dhFree = @('new|')
    if ($DhName -eq '') {
        $dhDoc = (Invoke-DhHttp 'GET' ($DhSrv.Base + '/api/overview') $dhHead).Body | ConvertFrom-Json
        foreach ($dhP in @($dhDoc.projects)) { foreach ($dhH in @(Get-DhProp $dhP 'human' @())) { $dhWant["home|$($dhP.ref)|$($dhH.id)"] = Get-DhProp $dhH 'start' $null } }
    }
    else {
        $dhDoc = (Invoke-DhHttp 'GET' ($DhSrv.Base + '/api/project?name=' + $DhName) $dhHead).Body | ConvertFrom-Json
        if ([bool](Get-DhProp (Get-DhProp $dhDoc 'box' $null) 'can' $false)) { $dhFree += "plain|$($dhDoc.ref)" }
        $dhM = $dhDoc.model
        $dhAll = @{}
        foreach ($dhU in @($dhM.unfinished)) {
            $dhAll[[string]$dhU.id] = Get-DhProp $dhU 'start' $null
            foreach ($dhPlace in @('ahead', 'phase', 'lanes')) { $dhWant["$dhPlace|$($dhDoc.ref)|$($dhU.id)"] = $dhAll[[string]$dhU.id] }
        }
        foreach ($dhD in @(Get-DhProp $dhM 'derived' @())) { $dhAll[[string]$dhD.item] = $dhD.start; $dhWant["tree|$($dhDoc.ref)|$($dhD.item)"] = $dhD.start }
        $dhNx = @()
        if ($null -ne $dhM.next) { $dhNx += $(if (@('close', 'plan') -contains $dhM.next.kind -and -not $dhM.next.id.Contains('.')) { "$($dhM.next.kind) $($dhM.next.id)" } else { [string]$dhM.next.id }) }
        foreach ($dhO in @(Get-DhProp $dhM 'others' @())) { $dhNx += @(@($dhO.ids) | Where-Object { $_ -match '\.' }) }
        foreach ($dhO in @(Get-DhProp $dhM 'unowned' @())) { $dhNx += "$($dhO.kind) $($dhO.id)" }
        foreach ($dhI in $dhNx) { $dhWant["next|$($dhDoc.ref)|$dhI"] = $(if ($dhAll.ContainsKey($dhI)) { $dhAll[$dhI] } else { $null }) }
    }
    $dhHasFree = @(Get-DhProp $DhShown 'starters' @())
    if ((@($dhHasFree | Sort-Object) -join ' ') -cne (@($dhFree | Sort-Object) -join ' ')) { $dhBad += "boxes for a text of one's own: [$($dhHasFree -join ' ')], wanted [$($dhFree -join ' ')]" }
    foreach ($dhKey in @($dhWant.Keys | Sort-Object)) {
        $dhAt = $dhKey -split '\|', 3
        $dhBox = @(@($DhShown.boxes) | Where-Object { $_.place -ceq $dhAt[0] -and $_.project -ceq $dhAt[1] -and $_.item -ceq $dhAt[2] })
        $dhStart = $dhWant[$dhKey]
        if ($null -eq $dhStart) { $dhBad += "$($dhKey): the server gives no answer for it"; continue }
        if ($dhBox.Count -ne 1) { $dhBad += "$($dhKey): $($dhBox.Count) boxes"; continue }
        $dhHas = @(@($DhShown.offers) | Where-Object { $_ -ceq "$($dhAt[0])|$($dhAt[2])" }).Count
        if (($dhHas -gt 0) -ne [bool]$dhStart.can) { $dhBad += "$($dhKey): the server starts it [$($dhStart.can)], controls [$dhHas]" }
        if ($dhStart.can -and $dhBox[0].how -cne $dhStart.how) { $dhBad += "$($dhKey): how [$($dhBox[0].how)], the server's [$($dhStart.how)]" }
        if ($dhStart.can -and $dhBox[0].word -cne $(if ($dhStart.how -ceq 'resume') { 'Continue' } else { 'Start' })) { $dhBad += "$($dhKey): the control reads [$($dhBox[0].word)], how [$($dhStart.how)]" }
        $dhWhy = @(@($dhStart.why) | ForEach-Object { $_.kind } | Sort-Object) -join ' '
        if ($dhBox[0].why -cne $dhWhy) { $dhBad += "$($dhKey): reasons shown [$($dhBox[0].why)], the server's [$dhWhy]" }
    }
    foreach ($dhB in @($DhShown.boxes)) { if ($dhB.can -ceq '1' -and -not $dhWant.ContainsKey("$($dhB.place)|$($dhB.project)|$($dhB.item)") -and $dhB.place -cne 'lanes' -and -not ($DhName -ne '' -and $dhB.place -ceq 'home')) { $dhBad += "$($dhB.place)|$($dhB.item): offered where nothing was wanted" } }
    return $dhBad
}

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
        $dhStartBad = @(Get-DhStartFaults $dhSrv $dhSt | ForEach-Object { "home: $_" })
        $dhStartOffers = @(@($dhSt.offers) | ForEach-Object { "home $_" })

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
            $dhStartBad += @(Get-DhStartFaults $dhSrv $dhSt $dhN | ForEach-Object { "${dhN}: $_" })
            $dhStartOffers += @(@($dhSt.offers) | ForEach-Object { "$dhN $_" })
        }
        Add-DhRow 'C6-case-start-only-where-offered' ($dhStartBad.Count -eq 0 -and $dhStartViews.Count -eq 9 -and $dhStartOffers.Count -gt 0) "faults [$($dhStartBad -join ' || ')]; offered [$($dhStartOffers -join ', ')]; views scanned $($dhStartViews.Count) (wanted 9): $($dhStartViews -join ' | ')"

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
    $dhKeys = @{ Enter = @('Enter', 13, "`r"); Space = @(' ', 32, ' '); Escape = @('Escape', 27, ''); ArrowUp = @('ArrowUp', 38, ''); ArrowDown = @('ArrowDown', 40, '') }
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

    # The reader waits 40 s for flist and exits 5 for ftwo.
    Set-DhFile $script:DhReaderModes "flist=40`nftwo=fail`n"
    $dhPort = Get-DhFreePort 47600 47699
    $dhSrv = Start-DhServer $dhPort
    $dhEdge = $null
    try {
        if ($dhSrv.Key -eq '') { throw "the fourth server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhK = @{ 'X-Keel-Key' = $dhSrv.Key }

        # --- S7: the overview while the reader for flist runs, with a change to read in that time.
        [void](Wait-DhUntil { @(Get-DhReaderRuns 'flist').Count -gt 0 } 45 200)
        # The reader is held for 40 s, so that on a busy machine too both state reads can begin in it.
        $dhSlow = 0; $dhAsked = 0; $dhBadCode = 0; $dhChanged = $false; $dhPressed = $false
        $dhStop = [DateTime]::UtcNow.AddSeconds(75)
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
        Add-DhRow 'S7-case-overview-beside-a-slow-reader' (($dhTook -ge 40) -and ($dhAsked -ge 20) -and ($dhBadCode -eq 0) -and ($dhSlow -lt 2000)) "the reader took $([Math]::Round($dhTook, 1)) s; $dhAsked overview requests in it, $dhBadCode not answered 200, the slowest in $dhSlow ms"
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
        $dhBad = @(Get-DhStartFaults $dhSrv $dhStart 'flist')
        Add-DhRow 'S11-case-start-only-where-offered' ($dhHas -and (@($dhNow.cards).Count -gt 0) -and ($dhBad.Count -eq 0) -and (@($dhStart.offers).Count -gt 0)) "faults [$($dhBad -join ' || ')]; offered [$(@($dhStart.offers) -join ', ')] of $($dhStart.scanned) elements"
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
# ---------------------------------------------------------------------------
# The fifth server session: sessions started and worked from the page
# ---------------------------------------------------------------------------

# The choices bar, the session's panel and the page around them. A message longer than 400 characters
# is given by its length, its first 200 and its last 20.
$DhTalkExpr = @'
JSON.stringify((function () {
  function txt(e) { return e ? e.textContent : ''; }
  function attr(e, a) { return e ? (e.getAttribute(a) || '') : ''; }
  function all(from, sel, f) { return from ? Array.prototype.map.call(from.querySelectorAll(sel), f) : []; }
  function seen(e) { return !!e && !e.hidden && e.getClientRects().length > 0; }
  function some(t) { return t.length > 400 ? t.substring(0, 200) + '[...]' + t.substring(t.length - 20) : t; }
  var panel = document.getElementById('panel'); var bar = document.getElementById('choices');
  var talk = document.querySelector('#session-body .talk'); var log = document.querySelector('.talk-log'); var box = document.querySelector('.talk-box');
  var at = function (e) { var r = e ? e.getBoundingClientRect() : { top: 0, bottom: 0, height: 0 }; return { top: r.top, bottom: r.bottom, height: r.height }; };
  return {
    url: window.location.href, has: !!bar, name: txt(document.getElementById('project-name')),
    bar: { state: attr(bar, 'data-state'), note: txt(document.querySelector('.choices-note')),
           selects: all(bar, 'select', function (s) { return { name: attr(s, 'data-choice'), value: s.value, off: s.disabled, options: Array.prototype.map.call(s.options, function (o) { return o.value + '=' + o.textContent; }) }; }) },
    session: panel && !panel.hidden ? attr(panel, 'data-session') : '', panel: at(panel), height: window.innerHeight,
    talk: talk ? attr(talk, 'data-session') : '', talkAt: at(talk), logAt: at(log), foot: at(document.querySelector('.talk-foot')),
    status: attr(document.querySelector('.talk-status'), 'data-status'), statusText: txt(document.querySelector('.talk-status')), where: txt(document.querySelector('.talk-where')),
    facts: all(talk, '[data-fact]', function (f) { return attr(f, 'data-fact') + '=' + (f.tagName === 'SELECT' ? f.value : f.textContent); }), cost: attr(document.querySelector('[data-fact=cost]'), 'data-cost'),
    cache: attr(document.querySelector('.talk-cache'), 'data-cache'), cacheText: txt(document.querySelector('.talk-cache')),
    servers: all(talk, '.talk-servers li', function (l) { return attr(l, 'data-server') + ':' + attr(l, 'data-status'); }), serversHead: txt(document.querySelector('.talk-servers summary')),
    msgs: all(log, '.msg', function (m) { var t = m.textContent; return { n: Number(attr(m, 'data-n')), kind: attr(m, 'data-kind'), cls: m.className, size: t.length, text: some(t), waits: m.hasAttribute('data-waits'), inside: !!m.parentElement.closest('.msg') }; }),
    left: all(log, '.left-out', function (l) { return attr(l, 'data-left'); }),
    asks: all(log, '.ask', function (a) { return { request: attr(a, 'data-request'), answered: a.hasAttribute('data-answered'), text: some(a.textContent), questions: all(a, 'fieldset.question', function (q) { return attr(q, 'data-question'); }), boxes: a.querySelectorAll('.own-words').length }; }),
    waits: all(log, '[data-waits]', function (w) { var a = w.getBoundingClientRect(), b = log.getBoundingClientRect(); return { n: Number(attr(w, 'data-n')), shown: Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top) > 10 }; }),
    toWaiting: seen(document.querySelector('.to-waiting')), stop: seen(document.querySelector('.talk-stop')), end: seen(document.querySelector('.talk-end')), proceed: seen(document.querySelector('.talk-proceed')),
    box: box ? box.value : '', boxHeight: at(box).height, boxOff: box ? box.disabled : true, focus: document.activeElement ? document.activeElement.className : '', error: txt(document.querySelector('.talk-error')),
    warned: all(document, '.act-open', function (w) { return { place: attr(w.closest('.act'), 'data-place'), item: attr(w.closest('.act'), 'data-item'), sessions: all(w, 'li', function (l) { return attr(l, 'data-session') + '@' + attr(l, 'data-where'); }), text: w.textContent }; }),
    refused: all(document, '.act-error', function (w) { return { place: attr(w.closest('.act'), 'data-place'), item: attr(w.closest('.act'), 'data-item'), text: w.textContent }; }),
    links: all(document, '#project .session-link', function (a) { var b = a.closest('.act'); return { place: attr(b, 'data-place'), item: attr(b, 'data-item'), session: attr(a, 'data-session'), done: attr(a, 'data-done'), text: a.textContent }; }),
    home: all(document, '#home-list li.entry[data-kind="page-session"]', function (l) { return attr(l, 'data-session') + ':' + attr(l, 'data-status') + ':' + l.closest('li.entry').querySelectorAll('a.session-link').length; }),
    counts: all(document, '#menu li.project', function (l) { return attr(l, 'data-project') + '=' + attr(l, 'data-count'); }),
    probe: document.querySelector('#dashprobe') ? 'found' : 'none', made: document.querySelector('#session-body .talk .talk-log') ? 'found' : 'none',
    kept: (function () { var o = ''; [window.localStorage, window.sessionStorage].forEach(function (s) { for (var i = 0; i < s.length; i++) { o += s.key(i) + '=' + s.getItem(s.key(i)) + ';'; } }); return o; })()
  };
})())
'@
function Get-DhTalk { param($DhEdge) return (Invoke-DhJs $DhEdge $DhTalkExpr) }

# The settings file as it stands. A read that meets the server's own write is made again.
function Read-DhSettings {
    param([string]$DhPath)
    foreach ($dhI in 1..20) {
        try { return ([System.IO.File]::ReadAllText($DhPath) | ConvertFrom-Json) } catch { if ($dhI -eq 20) { throw }; Start-Sleep -Milliseconds 50 }
    }
}

# One step of the session: the rows it owes, then what makes them. A step that cannot be taken, as on a
# server without these routes, fails every row it had not reached, and the next step goes on.
function Invoke-DhStep {
    param([string[]]$DhOwes, [scriptblock]$DhBody)
    $dhWhy = 'not reached'
    try { . $DhBody } catch { $dhWhy = "$($_.Exception.Message) (at line $($_.InvocationInfo.ScriptLineNumber))" }
    $dhHave = @($script:DhRows | ForEach-Object { $_.Name })
    foreach ($dhName in $DhOwes) { if ($dhHave -cnotcontains $dhName) { Add-DhRow $dhName $false $dhWhy } }
}

# One request to a session route, and its answer parsed.
function Invoke-DhAsk {
    param($DhSrv, [string]$DhPath, $DhBody)
    $dhR = Invoke-DhHttp 'POST' ($DhSrv.Base + $DhPath) @{ 'X-Keel-Key' = $DhSrv.Key; 'Origin' = $DhSrv.Base } (ConvertTo-Json -InputObject $DhBody -Depth 6 -Compress) 'application/json'
    $script:DhSeen = @()
    $dhDoc = $null
    try { $dhDoc = $dhR.Body.Replace('"__type"', '"x_type"') | ConvertFrom-Json } catch { $dhDoc = $null }
    return [pscustomobject]@{ Code = $dhR.Code; Doc = $dhDoc; Body = $dhR.Body }
}
function Read-DhSaid { param($DhSrv, [string]$DhId) return (Invoke-DhAsk $DhSrv '/api/session/read' @{ id = $DhId; since = 0 }) }
function Get-DhResults { param($DhSrv, [string]$DhId) return @(@((Read-DhSaid $DhSrv $DhId).Doc.events) | Where-Object { $_.kind -ceq 'result' }).Count }

# Goes to an address and waits until the page shows it.
function Show-DhProject {
    param($DhEdge, [string]$DhName)
    Set-DhRoute $DhEdge "#p=$DhName"
    if (-not (Wait-DhUntil { $dhT = Get-DhTalk $DhEdge; ($dhT.name -ceq $DhName) -and ($dhT.session -ceq '') } 20 150)) { throw "the page did not show $DhName" }
}
function Show-DhSession {
    param($DhEdge, [string]$DhProject, [string]$DhId)
    Set-DhRoute $DhEdge "#p=$DhProject&s=$DhId"
    if (-not (Wait-DhUntil { $dhT = Get-DhTalk $DhEdge; ($dhT.talk -ceq $DhId) -and ($dhT.status -cne '') } 20 150)) { throw "the panel did not open session $DhId" }
    [void](Wait-DhFresh $DhEdge $DhId)
}
# Waits until the panel shows the last event the server holds that has a line of its own.
function Wait-DhFresh {
    param($DhEdge, [string]$DhId)
    $dhDoc = (Read-DhSaid $script:DhTalkSrv $DhId).Doc
    $dhLast = @(@($dhDoc.events) | Where-Object { $_.kind -cne 'result' } | ForEach-Object { [int]$_.n })
    if ($dhLast.Count -eq 0) { return $true }
    return (Wait-DhUntil { $dhT = Get-DhTalk $DhEdge; ($dhT.talk -ceq $DhId) -and ($dhT.status -ceq $dhDoc.status) -and (@($dhT.msgs | ForEach-Object { [int]$_.n }) -contains $dhLast[-1]) } 15 200)
}

# Presses the start control of one place and item; the id of the session whose panel then opens.
function Start-DhFromPage {
    param($DhEdge, [string]$DhPlace, [string]$DhItem, [string]$DhButton = '.act-start')
    $dhWas = (Get-DhTalk $DhEdge).session
    if (-not (Invoke-DhClick $DhEdge "#project .act[data-place=`"$DhPlace`"][data-item=`"$DhItem`"] $DhButton")) { throw "no $DhButton for $DhItem at $DhPlace" }
    if (-not (Wait-DhUntil { $dhT = Get-DhTalk $DhEdge; ($dhT.session -cne '') -and ($dhT.session -cne $dhWas) -and ($dhT.status -cne '') } 30 200)) { throw "pressing $DhButton for $DhItem at $DhPlace opened no panel: $((Get-DhTalk $DhEdge).refused | ForEach-Object { $_.text })" }
    $dhId = [string](Get-DhTalk $DhEdge).session
    $script:DhPageIds += $dhId
    if (-not (Wait-DhUntil { (Read-DhSaid $script:DhTalkSrv $dhId).Doc.status -ceq 'reply' } 20 200)) { throw "session $dhId never waited for a reply" }
    [void](Wait-DhFresh $DhEdge $dhId)
    return $dhId
}

# Types into an element as a keyboard's text does, and one press of Shift+Enter.
function Send-DhText {
    param($DhEdge, [string]$DhSelector, [string]$DhText)
    $dhSel = ConvertTo-Json -InputObject $DhSelector
    if (-not (Invoke-DhJs $DhEdge ("(function(){ var e = document.querySelector($dhSel); if (!e) { return 'false'; } e.focus(); return JSON.stringify(document.activeElement === e); })()"))) { throw "nothing to type into: $DhSelector" }
    [void](Invoke-DhCdp $DhEdge 'Input.insertText' @{ text = $DhText })
}
function Send-DhShiftEnter {
    param($DhEdge)
    foreach ($dhType in @('keyDown', 'keyUp')) {
        $dhP = @{ type = $dhType; key = 'Enter'; code = 'Enter'; windowsVirtualKeyCode = 13; modifiers = 8 }
        if ($dhType -ceq 'keyDown') { $dhP.text = "`r" }
        [void](Invoke-DhCdp $DhEdge 'Input.dispatchKeyEvent' $dhP)
    }
}
# One editing command, given with its key as the browser itself gives it. A headless browser's clipboard is its own.
function Send-DhEdit {
    param($DhEdge, [string]$DhKey, [int]$DhCode, [int]$DhModifiers, [string]$DhCommand)
    [void](Invoke-DhCdp $DhEdge 'Input.dispatchKeyEvent' @{ type = 'keyDown'; key = $DhKey; windowsVirtualKeyCode = $DhCode; modifiers = $DhModifiers; commands = @($DhCommand) })
    [void](Invoke-DhCdp $DhEdge 'Input.dispatchKeyEvent' @{ type = 'keyUp'; key = $DhKey; windowsVirtualKeyCode = $DhCode; modifiers = $DhModifiers })
}
# Copies a text from a text area of the suite's own, and pastes it into an element with a real paste.
function Send-DhPaste {
    param($DhEdge, [string]$DhSelector, [string]$DhText)
    $dhSel = ConvertTo-Json -InputObject $DhSelector
    $dhLit = ConvertTo-Json -InputObject $DhText
    [void](Invoke-DhJs $DhEdge "(function(){ var a = document.createElement('textarea'); a.id = 'dhcopy'; document.body.appendChild(a); a.value = $dhLit; a.focus(); a.select(); return JSON.stringify('ok'); })()")
    Send-DhEdit $DhEdge 'c' 67 2 'copy'
    [void](Invoke-DhJs $DhEdge "(function(){ document.getElementById('dhcopy').remove(); document.querySelector($dhSel).focus(); return JSON.stringify('ok'); })()")
    Send-DhEdit $DhEdge 'v' 86 2 'paste'
}
# Types a reply into the open panel, presses Enter, and waits for what it leads to, on the server and on the page.
function Send-DhSay {
    param($DhEdge, [string]$DhId, [string]$DhText, [string]$DhStatus = 'reply')
    $dhN = Get-DhResults $script:DhTalkSrv $DhId
    Send-DhText $DhEdge '.talk-box' $DhText
    Send-DhKey $DhEdge 'Enter'
    if (-not (Wait-DhUntil { ((Read-DhSaid $script:DhTalkSrv $DhId).Doc.status -ceq $DhStatus) -and (($DhStatus -cne 'reply') -or ((Get-DhResults $script:DhTalkSrv $DhId) -gt $dhN)) } 20 150)) { throw "after '$DhText' session $DhId is not at $DhStatus" }
    if (-not (Wait-DhFresh $DhEdge $DhId)) { throw "after '$DhText' the panel did not show all of session $DhId" }
}
function Wait-DhStatus { param([string]$DhId, [string]$DhStatus, [int]$DhSeconds = 15) return (Wait-DhUntil { (Read-DhSaid $script:DhTalkSrv $DhId).Doc.status -ceq $DhStatus } $DhSeconds 150) }
function Get-DhRunOf {
    param([string]$DhId)
    $dhHit = @(Get-DhRuns | Where-Object { @($_.Args) -ccontains $DhId })
    if ($dhHit.Count -eq 0) { throw "the stand-in was not run for session $DhId" }
    return $dhHit[-1]
}
function Get-DhLastIn { param([string]$DhId) return [string]@((Get-DhRunOf $DhId).In.Trim() -split "`n")[-1] }
function Get-DhArgOf { param($DhRun, [string]$DhFlag) for ($dhI = 0; $dhI -lt $DhRun.Args.Count - 1; $dhI++) { if ($DhRun.Args[$dhI] -ceq $DhFlag) { return $DhRun.Args[$dhI + 1] } }; return '' }
function Get-DhSelectOf { param($DhShown, [string]$DhName) return (Get-DhOne $DhShown.bar.selects 'name' $DhName) }
# Chooses in a select as a person does: its value and the event a choice raises.
function Set-DhSelect {
    param($DhEdge, [string]$DhSelector, [string]$DhValue)
    $dhSel = ConvertTo-Json -InputObject $DhSelector
    $dhV = ConvertTo-Json -InputObject $DhValue
    if (-not (Invoke-DhJs $DhEdge "(function(){ var e = document.querySelector($dhSel); if (!e || e.disabled) { return 'false'; } e.value = $dhV; e.dispatchEvent(new Event('change', { bubbles: true })); return 'true'; })()")) { throw "cannot choose $DhValue in $DhSelector" }
}

function New-DhTalkProject {
    param([string]$DhName, [string[]]$DhMore = @())
    $dhR = Join-Path $script:DhRoot "fxt\$DhName"
    New-Item -ItemType Directory -Path $dhR -Force | Out-Null
    [void](Assert-DhK (@('init-project', '-Path', $dhR, '-Title', "$DhName fixture", '-NoGit') + $DhMore))
    [void](Assert-DhK @('add-goal', '-Path', $dhR, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $dhR, '-Id', 'W1', '-Title', 'some work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    return $dhR
}
function Add-DhTalkPhase { param([string]$DhDir, [string]$DhPhase, [string]$DhOrder, [string[]]$DhMore = @()) [void](Assert-DhK (@('add-phase', '-Path', $DhDir, '-Phase', $DhPhase, '-Scope', "part $DhPhase", '-Actor', 'agent', '-RunOrder', $DhOrder) + $DhMore)) }

function Invoke-DhTalkCases {
    param([string]$DhMarker, [string]$DhEdgeExe)
    $script:DhHome = Join-Path $script:DhRoot 'home-talk'
    New-Item -ItemType Directory -Path $script:DhHome -Force | Out-Null
    # The windows of C12 are not kept here: the sessions' own processes write files.
    $script:DhLastSnap = $null
    Set-DhFile $script:DhReaderModes ''

    # tmain: an item under way that is next, one that needs it, one at the human gate, a workstream whose
    # phases are done and one with none. tsecond: one phase. tclose and tplan: the next item is a
    # close-out, and a plan. thide: quarantined.
    $dhMain = New-DhTalkProject 'tmain'
    Add-DhTalkPhase $dhMain 'W1.1' '1'
    Add-DhTalkPhase $dhMain 'W1.2' '2' @('-Needs', 'W1.1')
    Add-DhTalkPhase $dhMain 'W1.3' '3'
    [void](Assert-DhK @('set-stage', '-Path', $dhMain, '-Phase', 'W1.1', '-Stage', 'grounding'))
    [void](Assert-DhK @('set-stage', '-Path', $dhMain, '-Phase', 'W1.3', '-Stage', 'awaiting-human'))
    foreach ($dhW in @('W2', 'W3')) { [void](Assert-DhK @('add-workstream', '-Path', $dhMain, '-Id', $dhW, '-Title', "work $dhW", '-Parent', 'root', '-Goals', 'G1', '-Express')) }
    Add-DhTalkPhase $dhMain 'W2.1' '1'
    Complete-DhPhase $dhMain 'W2.1'
    $dhSecond = New-DhTalkProject 'tsecond'
    Add-DhTalkPhase $dhSecond 'W1.1' '1'
    $dhClose = New-DhTalkProject 'tclose'
    Add-DhTalkPhase $dhClose 'W1.1' '1'
    Complete-DhPhase $dhClose 'W1.1'
    $dhPlan = New-DhTalkProject 'tplan'
    $dhHide = New-DhTalkProject 'thide' @('-Quarantine')
    Add-DhTalkPhase $dhHide 'W1.1' '1'

    $script:DhPageIds = @()
    # What a step hands to the next: a step runs in a scope of its own.
    $dhS = @{ A = ''; B = ''; C = '' }
    $dhSaidMark = 'kdsaid' + ([guid]::NewGuid().ToString('N').Substring(0, 10))
    $dhTypedMark = 'kdtyped' + ([guid]::NewGuid().ToString('N').Substring(0, 10))
    $dhSrv = Start-DhServer (Get-DhFreePort 47700 47799)
    $script:DhTalkSrv = $dhSrv
    $dhEdge = $null
    try {
        if ($dhSrv.Key -eq '') { throw "the fifth server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhEdge = Start-DhEdge $DhEdgeExe 'edge-profile-5' 48600 48699
        Set-DhWindow $dhEdge 1500 900
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        $dhRead = Wait-DhUntil { $dhPg = Get-DhPage $dhEdge; (@($dhPg.menu).Count -eq 5) -and (@(@($dhPg.menu) | Where-Object { [string]::IsNullOrEmpty($_.local) }).Count -eq 0) } 90 500
        Add-DhRow 'HARNESS-fifth-page-shows-every-fixture' $dhRead "menu rows $(@((Get-DhPage $dhEdge).menu).Count) (wanted 5, each read)"
        if (-not $dhRead) { throw "the fifth page did not show every fixture: $(Get-DhServerErr $dhSrv)" }

        # --- T1: where a start is offered.
        Invoke-DhStep @('T1-case-start-only-where-offered', 'T1-case-phase-panel-has-its-control') {
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).bar.state -ceq 'read' } 5 200)
            $dhBad = @(); $dhOffers = @()
            foreach ($dhN in @('', 'tmain', 'tsecond', 'tclose', 'tplan')) {
                if ($dhN -ne '') { Show-DhProject $dhEdge $dhN }
                $dhSt = Invoke-DhJs $dhEdge $DhStartExpr -DhConsole
                $dhBad += @(Get-DhStartFaults $dhSrv $dhSt $dhN | ForEach-Object { "$($dhN): $_" })
                $dhOffers += @(@($dhSt.offers) | Where-Object { ($dhN -eq '') -or -not $_.StartsWith('home|') } | ForEach-Object { "$($dhN) $_" })
            }
            $dhMust = @(' home|W1.3', 'tmain next|W1.1', 'tmain ahead|W1.1', 'tmain phase|W1.3', 'tsecond lanes|W1.1', 'tclose next|close W1', 'tclose tree|close W1', 'tplan next|plan W1', 'tplan tree|plan W1')
            $dhLack = @($dhMust | Where-Object { $dhOffers -cnotcontains $_ })
            Add-DhRow 'T1-case-start-only-where-offered' (($dhBad.Count -eq 0) -and ($dhLack.Count -eq 0)) "faults [$($dhBad -join ' || ')]; offers lacking [$($dhLack -join ', ')]"
            Set-DhRoute $dhEdge '#p=tmain&ph=W1.1'
            [void](Wait-DhUntil { (Get-DhProj $dhEdge).panel.phase -ceq 'W1.1' } 20 200)
            $dhA = @((Invoke-DhJs $dhEdge $DhStartExpr -DhConsole).boxes | Where-Object { $_.place -ceq 'panel' })
            Set-DhRoute $dhEdge '#p=tmain&ph=W1.2'
            [void](Wait-DhUntil { (Get-DhProj $dhEdge).panel.phase -ceq 'W1.2' } 20 200)
            $dhB = @((Invoke-DhJs $dhEdge $DhStartExpr -DhConsole).boxes | Where-Object { $_.place -ceq 'panel' })
            Add-DhRow 'T1-case-phase-panel-has-its-control' (($dhA.Count -eq 1) -and ($dhB.Count -eq 1) -and ($dhA[0].item -ceq 'W1.1') -and ($dhA[0].how -ceq 'resume') -and ($dhB[0].can -ceq '0') -and ($dhB[0].why -ceq 'phase-need')) "in the side panel: W1.1 [$($dhA | ForEach-Object { "$($_.item) $($_.can) $($_.how) $($_.why)" })], W1.2, which needs it, [$($dhB | ForEach-Object { "$($_.item) $($_.can) $($_.how) $($_.why)" })]"
        }

        # --- T3: what can be chosen, and that a choice is kept.
        Invoke-DhStep @('T3-case-bar-offers-what-the-server-offers', 'T3-case-choice-kept-over-a-reload') {
            Show-DhProject $dhEdge 'tmain'
            $dhT = Get-DhTalk $dhEdge
            $dhDoc = (Invoke-DhAsk $dhSrv '/api/choices' @{}).Doc
            $dhMode = @((Get-DhSelectOf $dhT 'mode').options) -join ','
            $dhModel = @((Get-DhSelectOf $dhT 'model').options) -join ','
            $dhLevels = @{ '' = @((Get-DhSelectOf $dhT 'effort').options) -join ',' }
            foreach ($dhM in @('m-two', 'm-one')) {
                Set-DhSelect $dhEdge '#choices select[data-choice="model"]' $dhM
                $dhLevels[$dhM] = @((Get-DhSelectOf (Get-DhTalk $dhEdge) 'effort').options) -join ','
            }
            $dhWantMode = '=my settings,' + (@(@($dhDoc.modes) | ForEach-Object { "$_=$_" }) -join ',')
            Add-DhRow 'T3-case-bar-offers-what-the-server-offers' (($dhMode -ceq $dhWantMode) -and ($dhMode -ceq '=my settings,manual=manual,acceptEdits=acceptEdits,auto=auto,plan=plan,dontAsk=dontAsk') -and ($dhModel -ceq '=my settings,m-one=One,m-two=Two') -and ($dhLevels['m-one'] -ceq '=my settings,low=low,high=high') -and ($dhLevels['m-two'] -ceq '=my settings') -and $dhLevels[''].StartsWith('=my settings,')) "modes [$dhMode]; models [$dhModel]; effort beside my settings [$($dhLevels[''])], beside One [$($dhLevels['m-one'])], beside Two, which has none, [$($dhLevels['m-two'])]"
            Set-DhSelect $dhEdge '#choices select[data-choice="effort"]' 'high'
            Set-DhSelect $dhEdge '#choices select[data-choice="mode"]' 'plan'
            [void](Wait-DhUntil { $dhL = (Invoke-DhAsk $dhSrv '/api/choices' @{}).Doc.last; ($dhL.mode -ceq 'plan') -and ($dhL.effort -ceq 'high') } 10 200)
            [void](Invoke-DhReload $dhEdge 'tmain')
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).bar.state -ceq 'read' } 10 200)
            $dhT = Get-DhTalk $dhEdge
            $dhGot = @($dhT.bar.selects | ForEach-Object { "$($_.name)=$($_.value)" }) -join ' '
            Add-DhRow 'T3-case-choice-kept-over-a-reload' ($dhGot -ceq 'mode=plan model=m-one effort=high') "chosen plan, m-one and high; after a reload the bar shows [$dhGot]"
        }

        # --- T1, T2, T3: a press starts it, the panel opens, the choice goes with it, and nothing warned.
        Invoke-DhStep @('T1-case-click-starts-and-opens-the-panel', 'T2-control-no-warning-with-none-open', 'T3-case-choice-goes-with-the-start') {
            Show-DhProject $dhEdge 'tmain'
            $dhN0 = @(Get-DhRuns).Count
            $dhS.A = Start-DhFromPage $dhEdge 'next' 'W1.1'
            $dhT = Get-DhTalk $dhEdge
            $dhRun = Get-DhRunOf $dhS.A
            $dhMine = @(Get-DhRuns | Where-Object { @($_.Args) -cnotcontains '--safe-mode' }).Count
            Add-DhRow 'T1-case-click-starts-and-opens-the-panel' ($dhT.url.EndsWith("#p=tmain&s=$($dhS.A)") -and ($dhT.session -ceq $dhS.A) -and ($dhMine -eq 1) -and ($dhRun.Cwd -ieq $dhMain) -and $dhRun.In.Contains('"content":"resume W1.1"')) "the address [$($dhT.url)], the panel's session [$($dhT.session)], sessions started $dhMine (wanted 1) in [$($dhRun.Cwd)] with [$($dhRun.In.Contains('"content":"resume W1.1"'))]"
            Add-DhRow 'T2-control-no-warning-with-none-open' (@($dhT.warned).Count -eq 0) "warnings shown after a start with no session open: $(@($dhT.warned).Count)"
            $dhGot = @('--permission-mode', '--model', '--effort' | ForEach-Object { Get-DhArgOf $dhRun $_ }) -join ' '
            Add-DhRow 'T3-case-choice-goes-with-the-start' ($dhGot -ceq 'plan m-one high') "mode, model and effort given to the session: [$dhGot], chosen [plan m-one high]"
        }

        # --- T4: a scripted conversation.
        Invoke-DhStep @('T4-case-every-message-once-in-order', 'T4-case-long-message-whole', 'T4-case-cut-result-says-how-much', 'T4-case-formatted-kinds-are-elements', 'T4-case-marker-as-text', 'T4-control-page-made-element-found') {
            Send-DhSay $dhEdge $dhS.A 'flood 30'
            Send-DhSay $dhEdge $dhS.A 'long 200000'
            Send-DhSay $dhEdge $dhS.A 'tool'
            Send-DhSay $dhEdge $dhS.A "$DhMarker $dhSaidMark"
            $dhLines = @('say', '# Top', 'plain **bold** and `code` here', '', '- one', '  - inner', '- two', '', '3. third', '4. fourth', '', '| a | b |', '|---|---|', '| c1 | **c2** |', '', '```', 'fenced **not bold**', '```', 'an <i>angle</i> stays')
            Send-DhSay $dhEdge $dhS.A ($dhLines -join "`n")
            $dhT = Get-DhTalk $dhEdge
            $dhEv = @((Read-DhSaid $dhSrv $dhS.A).Doc.events | Where-Object { $_.kind -cne 'result' })
            $dhWant = @($dhEv | ForEach-Object { [int]$_.n }) -join ' '
            $dhGot = @($dhT.msgs | ForEach-Object { [int]$_.n }) -join ' '
            $dhFlood = @($dhT.msgs | Where-Object { $_.text -cmatch '^line [0-9]+$' } | ForEach-Object { $_.text }) -join ','
            $dhOff = @()
            foreach ($dhE in @($dhEv | Where-Object { @('sent', 'text') -ccontains $_.kind -and -not $_.text.Contains('# Top') })) {
                $dhM = Get-DhOne $dhT.msgs 'n' ([string]$dhE.n)
                if ($null -eq $dhM -or $dhM.size -ne $dhE.text.Length -or ($dhM.size -le 400 -and $dhM.text -cne $dhE.text)) { $dhOff += "$($dhE.n) of $($dhE.text.Length) characters shown with $(if ($dhM) { $dhM.size } else { 'none' })" }
            }
            Add-DhRow 'T4-case-every-message-once-in-order' (($dhGot -ceq $dhWant) -and ($dhFlood -ceq (@(1..30 | ForEach-Object { "line $_" }) -join ',')) -and ($dhOff.Count -eq 0)) "event numbers shown [$dhGot], held by the server [$dhWant]; the thirty lines [$dhFlood]; messages not whole [$($dhOff -join '; ')]"
            $dhLong = @($dhT.msgs | Where-Object { $_.size -gt 100000 })
            Add-DhRow 'T4-case-long-message-whole' (($dhLong.Count -eq 1) -and ($dhLong[0].size -eq 200003) -and $dhLong[0].text.EndsWith('xEND')) "messages of over 100000 characters: $($dhLong.Count), of [$($dhLong | ForEach-Object { $_.size })] (wanted 200003), ending [$($dhLong | ForEach-Object { $_.text.Substring($_.text.Length - 5) })]"
            $dhCut = @($dhEv | Where-Object { $_.kind -ceq 'tool-result' })
            Add-DhRow 'T4-case-cut-result-says-how-much' (($dhCut.Count -eq 1) -and ([int]$dhCut[0].left -gt 0) -and ((@($dhT.left) -join ',') -ceq [string]$dhCut[0].left) -and ([int]$dhCut[0].left + $dhCut[0].text.Length -eq 9004)) "left out as shown [$(@($dhT.left) -join ',')], as the server says [$(@($dhCut | ForEach-Object { $_.left }) -join ',')], beside $(@($dhCut | ForEach-Object { $_.text.Length }) -join ',') characters given of 9004"
            $dhMd = Invoke-DhJs $dhEdge "JSON.stringify((function(){ var all = document.querySelectorAll('.talk-log .msg.text .md'); var m = all[all.length - 1]; function t(s) { return Array.prototype.map.call(m.querySelectorAll(s), function (e) { return e.textContent; }).join('/'); } return { head: t(':scope > .md-1'), bold: t('p > strong'), code: t('p > code'), list: m.querySelectorAll(':scope > ul > li').length, inner: t(':scope > ul > li > ul > li'), from: (m.querySelector(':scope > ol') || {}).start, ordered: t(':scope > ol > li'), heads: t('table th'), cells: t('table td'), cellBold: t('table td strong'), fence: t('pre > code'), fenceBold: m.querySelectorAll('pre strong').length, angle: m.textContent.indexOf('an <i>angle</i> stays') >= 0 && !m.querySelector('i') }; })())"
            $dhMdText = "$($dhMd.head)|$($dhMd.bold)|$($dhMd.code)|$($dhMd.list)|$($dhMd.inner)|$($dhMd.from)|$($dhMd.ordered)|$($dhMd.heads)|$($dhMd.cells)|$($dhMd.cellBold)|$($dhMd.fence)|$($dhMd.fenceBold)|$($dhMd.angle)"
            Add-DhRow 'T4-case-formatted-kinds-are-elements' ($dhMdText -ceq 'Top|bold|code|2|inner|3|third/fourth|a/b|c1/c2|c2|fenced **not bold**|0|True') "heading, bold, code, list, nested, numbered from, items, table heads, cells, bold in a cell, fenced, bold in it, angle brackets as text: [$dhMdText]"
            $dhShown = @($dhT.msgs | Where-Object { $_.kind -ceq 'text' -and $_.text.Contains($DhMarker) }).Count
            Add-DhRow 'T4-case-marker-as-text' (($dhT.probe -ceq 'none') -and ($dhShown -eq 1)) "document.querySelector('#dashprobe'): $($dhT.probe); messages of the session showing the marker as text: $dhShown"
            Add-DhRow 'T4-control-page-made-element-found' ($dhT.made -ceq 'found') "an element the page makes in the panel: $($dhT.made)"
        }
        Invoke-DhStep @('T4-case-head-equals-the-session', 'T4-case-fills-the-height', 'T4-case-address-opens-it-again', 'T4-case-cache-warm-then-cold', 'T4-case-cache-of-five-minutes', 'T4-control-cache-time-not-said') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            $dhT = Get-DhTalk $dhEdge
            $dhFacts = @($dhT.facts | Where-Object { -not $_.StartsWith('cost=') }) -join '; '
            Add-DhRow 'T4-case-head-equals-the-session' (($dhFacts -ceq 'mode=plan; model=standin-model; effort=high; context=1,007 of 200,000 tokens') -and ($dhT.cost -ceq '0.0125') -and ((@($dhT.servers) -join ' ') -ceq 'alpha:connected beta:failed') -and $dhT.serversHead.Contains('1 not connected')) "the head says [$dhFacts], cost $($dhT.cost), servers [$(@($dhT.servers) -join ' ')] under [$($dhT.serversHead)]"
            $dhFill = @()
            foreach ($dhH in @(900, 600)) {
                Set-DhWindow $dhEdge 1500 $dhH
                Start-Sleep -Milliseconds 300
                $dhT = Get-DhTalk $dhEdge
                $dhFill += [pscustomobject]@{ Window = $dhH; Panel = [int]$dhT.panel.height; Below = [int]($dhH - $dhT.panel.bottom); Log = [int]$dhT.logAt.height; Foot = ($dhT.foot.bottom -le $dhH -and $dhT.foot.bottom -gt $dhH - 40) }
            }
            Set-DhWindow $dhEdge 1500 900
            Add-DhRow 'T4-case-fills-the-height' ((@($dhFill | Where-Object { $_.Below -lt 0 -or $_.Below -gt 12 -or -not $_.Foot -or $_.Log -lt 150 }).Count -eq 0) -and ($dhFill[0].Panel - $dhFill[1].Panel -eq 300)) "per window height, the panel's height, the space below it, the conversation's height, the reply box at the bottom: [$(@($dhFill | ForEach-Object { "$($_.Window): $($_.Panel) $($_.Below) $($_.Log) $($_.Foot)" }) -join '; ')]"
            $dhWas = @((Get-DhTalk $dhEdge).msgs | ForEach-Object { "$($_.n):$($_.size)" }) -join ' '
            [void](Invoke-DhReload $dhEdge 'tmain')
            Show-DhSession $dhEdge 'tmain' $dhS.A
            $dhT = Get-DhTalk $dhEdge
            $dhNow = @($dhT.msgs | ForEach-Object { "$($_.n):$($_.size)" }) -join ' '
            Add-DhRow 'T4-case-address-opens-it-again' (($dhT.session -ceq $dhS.A) -and ($dhWas -ne '') -and ($dhNow -ceq $dhWas)) "after a reload at its address the panel shows [$($dhT.session)] with the same messages: $($dhNow -ceq $dhWas) ($(@($dhT.msgs).Count) of them)"
            # The clock moves, not the session: the page's own Date.now is set ahead.
            $dhCacheAt = {
                param([int]$DhAhead)
                [void](Invoke-DhJs $dhEdge "(function(){ window.kdNow = window.kdNow || Date.now; Date.now = function () { return window.kdNow() + $($DhAhead * 1000); }; return JSON.stringify('ok'); })()")
                $dhWas = (Get-DhTalk $dhEdge).cacheText
                [void](Wait-DhUntil { (Get-DhTalk $dhEdge).cacheText -cne $dhWas } 6 200)
                $dhT = Get-DhTalk $dhEdge
                "$($dhT.cache) $(if ($dhT.cacheText.Contains('one hour')) { 'hour' } elseif ($dhT.cacheText.Contains('five minutes')) { 'five' })$(if ($dhT.cacheText.Contains('(assumed)')) { ' assumed' })"
            }
            $dhNone = & $dhCacheAt 0
            Send-DhSay $dhEdge $dhS.A 'cache 1h'
            $dhHour = @((& $dhCacheAt 0), (& $dhCacheAt 3500), (& $dhCacheAt 3601)) -join ', '
            Add-DhRow 'T4-case-cache-warm-then-cold' ($dhHour -ceq 'warm hour, warm hour, cold hour') "with a cache of one hour written: just after a response, after 3500 s and after 3601 s the line reads [$dhHour]"
            [void](& $dhCacheAt 0)
            Send-DhSay $dhEdge $dhS.A 'cache 5m'
            $dhFive = @((& $dhCacheAt 0), (& $dhCacheAt 301)) -join ', '
            Add-DhRow 'T4-case-cache-of-five-minutes' ($dhFive -ceq 'warm five, cold five') "with one of five minutes: just after and after 301 s [$dhFive]"
            Add-DhRow 'T4-control-cache-time-not-said' ($dhNone -ceq 'warm five assumed') "before any response said how long: [$dhNone]"
            [void](& $dhCacheAt 0)
        }

        # --- T3: the mode of a running session.
        Invoke-DhStep @('T3-case-mode-chosen-in-the-panel') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            Set-DhSelect $dhEdge '.talk [data-fact="mode"]' 'acceptEdits'
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).msgs | Where-Object { $_.kind -ceq 'mode' }).Count -gt 0 } 10 200)
            $dhT = Get-DhTalk $dhEdge
            $dhIn = (Get-DhRunOf $dhS.A).In
            Add-DhRow 'T3-case-mode-chosen-in-the-panel' ($dhIn.Contains('"subtype":"set_permission_mode"') -and $dhIn.Contains('"mode":"acceptEdits"') -and (@($dhT.facts) -ccontains 'mode=acceptEdits')) "asked of the session: $($dhIn.Contains('"mode":"acceptEdits"')); the panel shows [$($dhT.facts[0])]"
        }

        # --- T5: permissions and questions.
        Invoke-DhStep @('T5-case-allow-reaches-it', 'T5-case-input-shown-whole', 'T5-case-deny-with-words', 'T5-control-deny-does-not-allow') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            Send-DhSay $dhEdge $dhS.A 'perm' 'permission'
            $dhT = Get-DhTalk $dhEdge
            $dhText = [string]@($dhT.asks | Where-Object { -not $_.answered })[0].text
            $dhE9 = 'echo ' + [string][char]0x00E9
            Add-DhRow 'T5-case-input-shown-whole' ($dhText.Contains('Bash') -and $dhText.Contains($dhE9) -and $dhText.Contains('1.50') -and $dhText.Contains('12345678901234567890') -and $dhText.Contains('nonenull')) "the request as shown: [$dhText]"
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-allow')
            [void](Wait-DhStatus $dhS.A 'reply')
            $dhIn = Get-DhLastIn $dhS.A
            Add-DhRow 'T5-case-allow-reaches-it' ($dhIn.Contains('"behavior":"allow"') -and $dhIn.Contains('"n":1.50')) $dhIn
            [void](Wait-DhFresh $dhEdge $dhS.A)
            Send-DhSay $dhEdge $dhS.A 'perm' 'permission'
            Send-DhText $dhEdge '.ask:not([data-answered]) .ask-words' 'not this one'
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-deny')
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhIn = Get-DhLastIn $dhS.A
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T5-case-deny-with-words' ($dhIn.Contains('"behavior":"deny","message":"not this one"') -and (@($dhT.asks | Where-Object { $_.answered -and $_.text.Contains('You denied it: not this one') }).Count -eq 1)) $dhIn
            Add-DhRow 'T5-control-deny-does-not-allow' ($dhIn.Contains('"behavior":"deny"') -and -not $dhIn.Contains('"allow"')) "the answer sent holds an allow: $($dhIn.Contains('"allow"'))"
        }
        Invoke-DhStep @('T5-case-choices-reach-it', 'T5-case-two-questions-two-boxes', 'T5-case-own-words-reach-it', 'T5-case-answered-from-the-reply-box', 'T5-case-withdrawn-leaves') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            Send-DhSay $dhEdge $dhS.A 'ask' 'question'
            $dhT = Get-DhTalk $dhEdge
            $dhOpen = @($dhT.asks | Where-Object { -not $_.answered })
            Add-DhRow 'T5-case-two-questions-two-boxes' (($dhOpen.Count -eq 1) -and ((@($dhOpen[0].questions) -join '|') -ceq 'Which town?|Which fruits?') -and ($dhOpen[0].boxes -eq 2)) "requests $($dhOpen.Count), its questions [$(@($dhOpen | ForEach-Object { $_.questions }) -join '|')], boxes $(@($dhOpen | ForEach-Object { $_.boxes }) -join ',')"
            foreach ($dhX in @('Oslo', 'Apple', 'Pear')) { [void](Invoke-DhClick $dhEdge ".ask:not([data-answered]) input[value=`"$dhX`"]") }
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-answer')
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhIn = Get-DhLastIn $dhS.A
            Add-DhRow 'T5-case-choices-reach-it' $dhIn.Contains('"answers":{"Which town?":"Oslo","Which fruits?":"Apple, Pear"}') $dhIn
            Send-DhSay $dhEdge $dhS.A 'ask' 'question'
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) input[value="Lima"]')
            Send-DhText $dhEdge '.ask:not([data-answered]) fieldset[data-question="Which town?"] .own-words' 'Quito'
            Send-DhText $dhEdge '.ask:not([data-answered]) fieldset[data-question="Which fruits?"] .own-words' 'a plum'
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-answer')
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhIn = Get-DhLastIn $dhS.A
            Add-DhRow 'T5-case-own-words-reach-it' $dhIn.Contains('"answers":{"Which town?":"Quito","Which fruits?":"a plum"}') "Lima chosen, then own words written in both: $dhIn"
            Send-DhSay $dhEdge $dhS.A 'ask' 'question'
            Send-DhText $dhEdge '.talk-box' 'La Paz'
            Send-DhKey $dhEdge 'Enter'
            Start-Sleep -Milliseconds 600
            $dhHalf = (Read-DhSaid $dhSrv $dhS.A).Doc.status
            Send-DhText $dhEdge '.talk-box' 'figs'
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhIn = Get-DhLastIn $dhS.A
            Add-DhRow 'T5-case-answered-from-the-reply-box' (($dhHalf -ceq 'question') -and $dhIn.Contains('"answers":{"Which town?":"La Paz","Which fruits?":"figs"}')) "after the first answer it still waits [$dhHalf]; after the second: $dhIn"
            $dhN = @((Get-DhTalk $dhEdge).asks).Count
            Send-DhText $dhEdge '.talk-box' 'withdraw'
            Send-DhKey $dhEdge 'Enter'
            $dhCame = Wait-DhUntil { @((Get-DhTalk $dhEdge).asks).Count -eq $dhN + 1 } 5 100
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T5-case-withdrawn-leaves' ($dhCame -and (@($dhT.asks).Count -eq $dhN) -and (@($dhT.msgs | Where-Object { $_.kind -ceq 'withdrawn' }).Count -eq 1)) "the request was shown: $dhCame; requests before it $dhN, after it was withdrawn $(@($dhT.asks).Count); lines saying so $(@($dhT.msgs | Where-Object { $_.kind -ceq 'withdrawn' }).Count)"
        }

        # --- T6: the reply box.
        Invoke-DhStep @('T6-case-enter-sends-once-shift-enter-does-not', 'T6-case-box-grows', 'T6-case-proceed-only-while-a-reply-is-waited-on', 'T6-case-typed-text-survives', 'T6-control-empty-box-sends-nothing', 'T6-case-pasted-text-as-given', 'T6-case-undo-brings-an-emptied-box-back') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            $dhSent = { @((Read-DhSaid $dhSrv $dhS.A).Doc.events | Where-Object { $_.kind -ceq 'sent' } | ForEach-Object { $_.text }) }
            $dhN = @(& $dhSent).Count
            $dhLow = (Get-DhTalk $dhEdge).boxHeight
            Send-DhText $dhEdge '.talk-box' 'first line'
            foreach ($dhI in 1..5) { Send-DhShiftEnter $dhEdge }
            Send-DhText $dhEdge '.talk-box' 'last line'
            Start-Sleep -Milliseconds 800
            $dhT = Get-DhTalk $dhEdge
            $dhMid = @(& $dhSent).Count
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhUntil { @(& $dhSent).Count -gt $dhN } 10 150)
            Start-Sleep -Milliseconds 1000
            $dhAll = @(& $dhSent)
            $dhAfter = Get-DhTalk $dhEdge
            Add-DhRow 'T6-case-enter-sends-once-shift-enter-does-not' (($dhMid -eq $dhN) -and ($dhAll.Count -eq $dhN + 1) -and ($dhAll[-1] -ceq "first line`n`n`n`n`nlast line") -and ($dhAfter.box -ceq '')) "sent before $dhN, after five Shift+Enter $dhMid, after Enter $($dhAll.Count); the text sent has $(@($dhAll[-1] -split "`n").Count) lines (wanted 6); left in the box [$($dhAfter.box)]"
            Add-DhRow 'T6-case-box-grows' (($dhT.boxHeight -gt $dhLow + 40) -and ($dhAfter.boxHeight -eq $dhLow)) "the box's height: $dhLow empty, $($dhT.boxHeight) with six lines, $($dhAfter.boxHeight) after sending"
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            foreach ($dhX in @('', '   ')) { if ($dhX) { Send-DhText $dhEdge '.talk-box' $dhX }; Send-DhKey $dhEdge 'Enter' }
            Start-Sleep -Milliseconds 800
            $dhN = @(& $dhSent).Count
            Add-DhRow 'T6-control-empty-box-sends-nothing' ($dhN -eq $dhAll.Count) "sent after Enter in an empty box and in one of spaces: $($dhN - $dhAll.Count) more"
            [void](Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-box').value = ''; return JSON.stringify('ok'); })()")
            # Pasted text is sent as it was copied: the line breaks at its end, blanks, and what looks like markup.
            $dhOff = @()
            foreach ($dhX in @("pasted one`nline two`n", "pasted two`n`n  <b>not bold</b> &amp; so`n`n", "pasted three`nno break at the end")) {
                $dhN = @(& $dhSent).Count
                Send-DhPaste $dhEdge '.talk-box' $dhX
                Send-DhKey $dhEdge 'Enter'
                [void](Wait-DhUntil { @(& $dhSent).Count -gt $dhN } 10 150)
                [void](Wait-DhStatus $dhS.A 'reply')
                [void](Wait-DhFresh $dhEdge $dhS.A)
                $dhGot = @(& $dhSent)
                if (($dhGot.Count -ne $dhN + 1) -or ($dhGot[-1] -cne $dhX)) { $dhOff += "$(ConvertTo-Json -InputObject $dhX) came as $(ConvertTo-Json -InputObject ([string]$dhGot[-1]))" }
            }
            Add-DhRow 'T6-case-pasted-text-as-given' ($dhOff.Count -eq 0) "pasted, and sent otherwise: [$($dhOff -join '; ')]"
            $dhDraft = "a long draft`nof two lines`n"
            Send-DhPaste $dhEdge '.talk-box' $dhDraft
            Send-DhEdit $dhEdge 'a' 65 2 'selectAll'
            Send-DhEdit $dhEdge 'Backspace' 8 0 'deleteBackward'
            $dhGone = (Get-DhTalk $dhEdge).box
            Send-DhEdit $dhEdge 'z' 90 2 'undo'
            $dhBack = (Get-DhTalk $dhEdge).box
            Add-DhRow 'T6-case-undo-brings-an-emptied-box-back' (($dhGone -ceq '') -and ($dhBack -ceq $dhDraft)) "after all of it was deleted the box holds [$dhGone], after an undo [$dhBack]"
            [void](Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-box').value = ''; return JSON.stringify('ok'); })()")
            $dhN = @(& $dhSent).Count
            $dhShown = (Get-DhTalk $dhEdge).proceed
            [void](Invoke-DhClick $dhEdge '.talk-proceed')
            [void](Wait-DhUntil { @(& $dhSent).Count -gt $dhN } 10 150)
            [void](Wait-DhStatus $dhS.A 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhWords = @(& $dhSent)[-1]
            Send-DhSay $dhEdge $dhS.A 'wait' 'working'
            $dhBusy = (Get-DhTalk $dhEdge).proceed
            Add-DhRow 'T6-case-proceed-only-while-a-reply-is-waited-on' ($dhShown -and ($dhWords -ceq 'Proceed with recommendation') -and -not $dhBusy) "shown while it waits for a reply: $dhShown; it sent [$dhWords]; shown while a turn runs: $dhBusy"
            Send-DhText $dhEdge '.talk-box' 'half a thought'
            [void](Assert-DhK @('revise-phase', '-Path', $dhMain, '-Phase', 'W1.2', '-Scope', 'part W1.2 renamed'))
            $dhDrew = Wait-DhUntil { @((Get-DhProj $dhEdge).phases | Where-Object { $_.short -ceq 'part W1.2 renamed' }).Count -gt 0 } 15 300
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T6-case-typed-text-survives' ($dhDrew -and ($dhT.box -ceq 'half a thought') -and $dhT.focus.Contains('talk-box')) "the project behind the panel was drawn again: $dhDrew; the box holds [$($dhT.box)], the focus on [$($dhT.focus)]"
            [void](Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-box').value = ''; return JSON.stringify('ok'); })()")
        }

        # --- T7: stop. The turn left running above is stopped.
        Invoke-DhStep @('T7-case-stop-ends-the-turn', 'T7-control-closing-the-panel-ends-nothing') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            $dhBefore = (Read-DhSaid $dhSrv $dhS.A).Doc.status
            [void](Invoke-DhClick $dhEdge '.talk-stop')
            $dhStopped = Wait-DhStatus $dhS.A 'reply'
            [void](Wait-DhFresh $dhEdge $dhS.A)
            Send-DhSay $dhEdge $dhS.A 'still there'
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T7-case-stop-ends-the-turn' (($dhBefore -ceq 'working') -and $dhStopped -and (@($dhT.msgs)[-1].text -ceq 'echo still there') -and -not $dhT.stop) "before Stop [$dhBefore]; waiting for a reply after it: $dhStopped; then it answers [$(@($dhT.msgs)[-1].text)]; Stop shown with no turn running: $($dhT.stop)"
            $dhPidA = (Get-DhRunOf $dhS.A).Pid
            [void](Invoke-DhClick $dhEdge '.talk-close')
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).session -ceq '' } 5 150)
            $dhShut = (Get-DhTalk $dhEdge).session
            Show-DhSession $dhEdge 'tmain' $dhS.A
            Send-DhKey $dhEdge 'Escape'
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).session -ceq '' } 5 150)
            Start-Sleep -Milliseconds 800
            $dhLives = $null -ne (Get-Process -Id $dhPidA -ErrorAction SilentlyContinue)
            $dhIs = (Read-DhSaid $dhSrv $dhS.A).Doc.status
            Add-DhRow 'T7-control-closing-the-panel-ends-nothing' (($dhShut -ceq '') -and ((Get-DhTalk $dhEdge).session -ceq '') -and $dhLives -and ($dhIs -ceq 'reply')) "closed by its button and by Esc: the panel's session [$((Get-DhTalk $dhEdge).session)]; its process runs: $dhLives; its status [$dhIs]"
        }

        # --- T2: a start while a session is open here.
        $dhNew = { @(Get-DhRuns | Where-Object { @($_.Args) -cnotcontains '--safe-mode' }).Count }
        Invoke-DhStep @('T2-case-warning-names-the-session', 'T2-case-leaving-it-starts-none', 'T2-case-going-on-starts-one') {
            Show-DhProject $dhEdge 'tmain'
            $dhN = & $dhNew
            $dhPress = '#project .act[data-place="ahead"][data-item="W1.1"] '
            if (-not (Invoke-DhClick $dhEdge ($dhPress + '.act-start'))) { throw 'no start control on W1.1 in the list' }
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).warned).Count -gt 0 } 10 150)
            $dhT = Get-DhTalk $dhEdge
            $dhWarn = @($dhT.warned)
            Add-DhRow 'T2-case-warning-names-the-session' (($dhWarn.Count -eq 1) -and ($dhWarn[0].place -ceq 'ahead') -and ((@($dhWarn[0].sessions) -join ' ') -ceq "$($dhS.A)@page") -and $dhWarn[0].text.Contains('on W1.1') -and ((& $dhNew) -eq $dhN)) "warnings [$(@($dhWarn | ForEach-Object { "$($_.place) $($_.item): $(@($_.sessions) -join ' ') $($_.text)" }) -join ' || ')], the open session $($dhS.A); started by the press: $((& $dhNew) - $dhN)"
            [void](Invoke-DhClick $dhEdge ($dhPress + '.act-leave'))
            Start-Sleep -Milliseconds 800
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T2-case-leaving-it-starts-none' (($dhWarn.Count -eq 1) -and (@($dhT.warned).Count -eq 0) -and ((& $dhNew) -eq $dhN) -and ($dhT.session -ceq '')) "after Leave it: warnings $(@($dhT.warned).Count), started $((& $dhNew) - $dhN)"
            [void](Invoke-DhClick $dhEdge ($dhPress + '.act-start'))
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).warned).Count -gt 0 } 10 150)
            $dhS.B = Start-DhFromPage $dhEdge 'ahead' 'W1.1' '.act-anyway'
            Add-DhRow 'T2-case-going-on-starts-one' (((& $dhNew) -eq $dhN + 1) -and ($dhS.B -cne $dhS.A) -and ((Read-DhSaid $dhSrv $dhS.A).Doc.status -ceq 'reply')) "after Start anyway: started $((& $dhNew) - $dhN), the new session [$($dhS.B)]"
        }
        Invoke-DhStep @('T2-case-refusal-beside-its-own-control', 'T2-control-start-after-the-refusal') {
            Show-DhProject $dhEdge 'tsecond'
            Rename-Item -LiteralPath $script:DhClaude -NewName 'claude.away'
            try {
                if (-not (Invoke-DhClick $dhEdge '#project .act[data-place="next"][data-item="W1.1"] .act-start')) { throw 'no start control on W1.1 under Next' }
                [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).refused).Count -gt 0 } 15 150)
                $dhT = Get-DhTalk $dhEdge
            }
            finally { Rename-Item -LiteralPath (Join-Path $script:DhClaudeDir 'claude.away') -NewName 'claude.exe' }
            $dhNo = @($dhT.refused)
            Add-DhRow 'T2-case-refusal-beside-its-own-control' (($dhNo.Count -eq 1) -and ($dhNo[0].place -ceq 'next') -and $dhNo[0].text.StartsWith('no session was started: ') -and ($dhT.session -ceq '')) "with the program moved away, refusals shown [$(@($dhNo | ForEach-Object { "$($_.place) $($_.item): $($_.text)" }) -join ' || ')]"
            $dhS.C = Start-DhFromPage $dhEdge 'next' 'W1.1'
            Show-DhProject $dhEdge 'tsecond'
            Add-DhRow 'T2-control-start-after-the-refusal' (@((Get-DhTalk $dhEdge).refused).Count -eq 0) "with it back the start goes through, and refusals still shown: $(@((Get-DhTalk $dhEdge).refused).Count)"
        }

        # --- T9: three sessions side by side, two of them in one project, each asked and answered apart.
        Invoke-DhStep @('T9-case-each-answer-reaches-its-own') {
            if ($dhS.A -eq '' -or $dhS.B -eq '' -or $dhS.C -eq '') { throw 'three sessions were not started' }
            $dhAt = @(@('tmain', $dhS.A, 'Lima'), @('tmain', $dhS.B, 'Oslo'), @('tsecond', $dhS.C, 'Quito'))
            foreach ($dhX in $dhAt) { Show-DhSession $dhEdge $dhX[0] $dhX[1]; Send-DhSay $dhEdge $dhX[1] 'ask' 'question' }
            $dhAll = @($dhAt | ForEach-Object { (Read-DhSaid $dhSrv $_[1]).Doc.status }) -join ' '
            # A's own words are typed and left, B and C are answered, then A.
            Show-DhSession $dhEdge 'tmain' $dhS.A
            Send-DhText $dhEdge '.ask:not([data-answered]) fieldset[data-question="Which town?"] .own-words' 'Lima'
            foreach ($dhX in @($dhAt[1], $dhAt[2], $dhAt[0])) {
                Show-DhSession $dhEdge $dhX[0] $dhX[1]
                if ($dhX[1] -cne $dhS.A) { Send-DhText $dhEdge '.ask:not([data-answered]) fieldset[data-question="Which town?"] .own-words' $dhX[2] }
                Send-DhText $dhEdge '.ask:not([data-answered]) fieldset[data-question="Which fruits?"] .own-words' "for $($dhX[2])"
                [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-answer')
                [void](Wait-DhStatus $dhX[1] 'reply')
            }
            $dhBad = @($dhAt | Where-Object { -not (Get-DhLastIn $_[1]).Contains("`"answers`":{`"Which town?`":`"$($_[2])`",`"Which fruits?`":`"for $($_[2])`"}") } | ForEach-Object { "$($_[2]): $(Get-DhLastIn $_[1])" })
            Add-DhRow 'T9-case-each-answer-reaches-its-own' (($dhAll -ceq 'question question question') -and ($dhBad.Count -eq 0)) "all three waiting at once [$dhAll]; answers that did not reach their own session: [$($dhBad -join ' || ')]"
        }

        # --- T11: what is typed and left to stand in each box, sent or not, for the search of the closed browser's
        # files below, which hold a planted title too.
        Invoke-DhStep @('T8-case-mark-on-a-question-and-a-reply', 'T11-case-typed-text-reaches-the-session') {
            if ($dhS.B -eq '') { throw 'no session was started' }
            Show-DhSession $dhEdge 'tmain' $dhS.B
            Send-DhSay $dhEdge $dhS.B 'perm' 'permission'
            Send-DhText $dhEdge '.ask:not([data-answered]) .ask-words' "$($dhTypedMark)deny"
            Start-Sleep -Seconds 8
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-deny')
            [void](Wait-DhStatus $dhS.B 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.B)
            $dhT = Get-DhTalk $dhEdge
            $dhMarked = @(@($dhT.msgs | Where-Object { $_.waits }) | ForEach-Object { "$($_.kind) $($_.n)" }) -join ','
            $dhWant = 'text ' + @($dhT.msgs | Where-Object { $_.kind -ceq 'text' -and -not $_.inside })[-1].n
            Send-DhSay $dhEdge $dhS.B 'ask' 'question'
            $dhT = Get-DhTalk $dhEdge
            $dhMarked += '; ' + (@(@($dhT.msgs | Where-Object { $_.waits }) | ForEach-Object { "$($_.kind) $($_.n)" }) -join ',')
            $dhWant += '; question ' + @($dhT.msgs | Where-Object { $_.kind -ceq 'question' })[-1].n
            Add-DhRow 'T8-case-mark-on-a-question-and-a-reply' ($dhMarked -ceq $dhWant) "marked [$dhMarked], want [$dhWant]"
            Send-DhText $dhEdge '.ask:not([data-answered]) fieldset[data-question="Which town?"] .own-words' "$($dhTypedMark)own"
            Start-Sleep -Seconds 8
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) input[value="Apple"]')
            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-answer')
            [void](Wait-DhStatus $dhS.B 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.B)
            Send-DhText $dhEdge '.talk-box' "$($dhTypedMark)sent"
            Start-Sleep -Seconds 8
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhUntil { (Read-DhSaid $dhSrv $dhS.B).Body.Contains("$($dhTypedMark)sent") } 10 150)
            [void](Wait-DhStatus $dhS.B 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.B)
            $dhIn = (Read-DhSaid $dhSrv $dhS.B).Body
            Send-DhText $dhEdge '.talk-box' "$($dhTypedMark)left"
            Start-Sleep -Seconds 8
            Show-DhSession $dhEdge 'tmain' $dhS.A
            Start-Sleep -Seconds 2
            Show-DhSession $dhEdge 'tmain' $dhS.B
            $dhBox = (Get-DhTalk $dhEdge).box
            [void](Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-box').value = ''; document.title = '$($dhTypedMark)title'; return JSON.stringify('ok'); })()")
            Start-Sleep -Seconds 4
            $dhLost = @(foreach ($dhW in @('deny', 'own', 'sent')) { if (-not $dhIn.Contains("$dhTypedMark$dhW")) { $dhW } })
            Add-DhRow 'T11-case-typed-text-reaches-the-session' (($dhLost.Count -eq 0) -and ($dhBox -ceq "$($dhTypedMark)left")) "typed, left 8 s and sent, but not in the session: [$($dhLost -join ' ')]; the text not sent, after another session was shown: [$dhBox]"
        }

        # --- T8: what waits, on the home list, in the menu and in the panel.
        Invoke-DhStep @('T8-control-a-session-at-work-has-none', 'T8-case-one-line-each-and-counted', 'T8-case-line-leaves-after-the-answer', 'T8-case-waiting-message-marked', 'T8-case-link-only-while-out-of-view') {
            if ($dhS.A -eq '' -or $dhS.B -eq '' -or $dhS.C -eq '') { throw 'three sessions were not started' }
            $dhMenu = { param($DhName) $dhHit = @(@((Get-DhTalk $dhEdge).counts) | Where-Object { $_.StartsWith("$DhName=") }); [int]($dhHit[0] -split '=')[1] }
            foreach ($dhX in @(@('tmain', $dhS.A), @('tmain', $dhS.B), @('tsecond', $dhS.C))) { Show-DhSession $dhEdge $dhX[0] $dhX[1]; Send-DhSay $dhEdge $dhX[1] 'wait' 'working' }
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).home).Count -eq 0 } 6 200)
            $dhT = Get-DhTalk $dhEdge
            $dhMain0 = & $dhMenu 'tmain'; $dhSecond0 = & $dhMenu 'tsecond'
            Add-DhRow 'T8-control-a-session-at-work-has-none' ((@($dhT.home).Count -eq 0) -and (@($dhT.waits).Count -eq 0) -and -not $dhT.toWaiting) "with three sessions at work: home lines $(@($dhT.home).Count), marked messages $(@($dhT.waits).Count), the link shown: $($dhT.toWaiting)"
            foreach ($dhX in @(@('tmain', $dhS.A, 'perm', 'permission'), @('tmain', $dhS.B, 'ask', 'question'), @('tsecond', $dhS.C, 'said', 'reply'))) {
                Show-DhSession $dhEdge $dhX[0] $dhX[1]
                [void](Invoke-DhClick $dhEdge '.talk-stop')
                [void](Wait-DhStatus $dhX[1] 'reply')
                [void](Wait-DhFresh $dhEdge $dhX[1])
                Send-DhSay $dhEdge $dhX[1] $dhX[2] $dhX[3]
            }
            $dhWant = @("$($dhS.A):permission:1", "$($dhS.B):question:1", "$($dhS.C):reply:1") | Sort-Object
            [void](Wait-DhUntil { (@((Get-DhTalk $dhEdge).home | Sort-Object) -join ' ') -ceq ($dhWant -join ' ') } 6 200)
            $dhGot = @((Get-DhTalk $dhEdge).home | Sort-Object) -join ' '
            $dhMain1 = & $dhMenu 'tmain'; $dhSecond1 = & $dhMenu 'tsecond'
            Add-DhRow 'T8-case-one-line-each-and-counted' (($dhGot -ceq ($dhWant -join ' ')) -and ($dhMain1 -eq $dhMain0 + 2) -and ($dhSecond1 -eq $dhSecond0 + 1)) "home lines [$dhGot], wanted [$($dhWant -join ' ')]; menu counts tmain $dhMain0 -> $dhMain1, tsecond $dhSecond0 -> $dhSecond1"

            # In the panel, with a long conversation above the request.
            Show-DhSession $dhEdge 'tmain' $dhS.A
            [void](Invoke-DhJs $dhEdge "(function(){ var l = document.querySelector('.talk-log'); l.scrollTop = l.scrollHeight; return JSON.stringify('ok'); })()")
            Start-Sleep -Milliseconds 400
            $dhIn = Get-DhTalk $dhEdge
            $dhAskN = @(@((Read-DhSaid $dhSrv $dhS.A).Doc.events) | Where-Object { $_.kind -ceq 'permission' })[-1].n
            Add-DhRow 'T8-case-waiting-message-marked' ((@($dhIn.waits).Count -eq 1) -and ([int]$dhIn.waits[0].n -eq [int]$dhAskN)) "marked messages [$(@($dhIn.waits | ForEach-Object { $_.n }) -join ',')], the request that waits is $dhAskN"
            [void](Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-log').scrollTop = 0; return JSON.stringify('ok'); })()")
            Start-Sleep -Milliseconds 400
            $dhOut = Get-DhTalk $dhEdge
            [void](Invoke-DhClick $dhEdge '.to-waiting')
            Start-Sleep -Milliseconds 400
            $dhBack = Get-DhTalk $dhEdge
            Add-DhRow 'T8-case-link-only-while-out-of-view' ($dhIn.waits[0].shown -and -not $dhIn.toWaiting -and -not $dhOut.waits[0].shown -and $dhOut.toWaiting -and $dhBack.waits[0].shown -and -not $dhBack.toWaiting) "the message in view and the link shown: at the end $($dhIn.waits[0].shown) $($dhIn.toWaiting), at the top $($dhOut.waits[0].shown) $($dhOut.toWaiting), after the link $($dhBack.waits[0].shown) $($dhBack.toWaiting)"

            [void](Invoke-DhClick $dhEdge '.ask:not([data-answered]) .ask-allow')
            [void](Wait-DhStatus $dhS.A 'reply')
            # The session that was asked now waits for a reply, so it is put to work; its line then goes.
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhWatch = [System.Diagnostics.Stopwatch]::StartNew()
            Send-DhText $dhEdge '.talk-box' 'wait'
            Send-DhKey $dhEdge 'Enter'
            $dhGone = Wait-DhUntil { @(@((Get-DhTalk $dhEdge).home) | Where-Object { $_.StartsWith($dhS.A) }).Count -eq 0 } 10 100
            $dhTook = $dhWatch.Elapsed.TotalSeconds
            Add-DhRow 'T8-case-line-leaves-after-the-answer' ($dhGone -and ($dhTook -lt 5) -and (@((Get-DhTalk $dhEdge).home).Count -eq 2)) ("the line left {0:N1} s after the answer (wanted under 5); lines left {1}" -f $dhTook, @((Get-DhTalk $dhEdge).home).Count)
        }

        # --- T1: what stands beside an item once its session has finished it. W1.1 is delivered by the
        # first session, as its transcript says; W1.2 from outside, with a page session on it that did not.
        Invoke-DhStep @('T1-control-a-met-need-brings-the-control', 'T1-case-done-in-session', 'T1-control-delivered-elsewhere-not-done') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            Show-DhProject $dhEdge 'tmain'
            $dhBox = { param($DhItem) @(@((Invoke-DhJs $dhEdge $DhStartExpr -DhConsole).boxes) | Where-Object { $_.place -ceq 'ahead' -and $_.item -ceq $DhItem })[0] }
            $dhWas = & $dhBox 'W1.2'
            Complete-DhPhase $dhMain 'W1.1'
            $dhNow = [DateTime]::Now
            Add-DhTranscript $dhMain $dhS.A @((New-DhTurn $dhNow.AddSeconds(-2) $dhMain -DhEntry 'sdk-cli'), (New-DhReply $dhNow.AddSeconds(-2) $dhMain @(1000, 0, 0, 0, 1000)), (New-DhVerdictCommand $dhNow.AddSeconds(-1) $dhMain 'W1.1' 'record' 'DONE') | ForEach-Object { $_ })
            [void](Wait-DhUntil { (& $dhBox 'W1.2').can -ceq '1' } 15 300)
            $dhIs = & $dhBox 'W1.2'
            Add-DhRow 'T1-control-a-met-need-brings-the-control' (($dhWas.can -ceq '0') -and ($dhWas.why -ceq 'phase-need') -and ($dhIs.can -ceq '1') -and ($dhIs.how -ceq 'start')) "W1.2 before its need was delivered [$($dhWas.can) $($dhWas.why)], after [$($dhIs.can) $($dhIs.how)]"
            if (-not (Invoke-DhClick $dhEdge '#project .act[data-place="ahead"][data-item="W1.2"] .act-start')) { throw 'no start control on W1.2' }
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).warned).Count -gt 0 } 10 150)
            $dhD = Start-DhFromPage $dhEdge 'ahead' 'W1.2' '.act-anyway'
            Complete-DhPhase $dhMain 'W1.2'
            Add-DhTranscript $dhMain $dhD @((New-DhTurn ([DateTime]::Now) $dhMain -DhEntry 'sdk-cli'), (New-DhReply ([DateTime]::Now) $dhMain @(1000, 0, 0, 0, 1000)))
            Show-DhProject $dhEdge 'tmain'
            $dhIn = { param($DhItem) @(@((Get-DhTalk $dhEdge).links) | Where-Object { $_.place -ceq 'phase' -and $_.item -ceq $DhItem }) }
            [void](Wait-DhUntil { (@(& $dhIn 'W1.1' | Where-Object { $_.done -ceq '1' }).Count -eq 1) -and ($null -ne (Get-DhProp (Get-DhStored 'tmain') $dhD $null) -or (Get-DhStored 'tmain').ContainsKey($dhD)) } 100 1000)
            Start-Sleep -Seconds 3
            $dh1 = @(& $dhIn 'W1.1'); $dh2 = @(& $dhIn 'W1.2')
            Add-DhRow 'T1-case-done-in-session' (($dh1.Count -eq 1) -and ($dh1[0].text -ceq 'done in session') -and ($dh1[0].session -ceq $dhS.A)) "on W1.1, which the first session delivered: [$(@($dh1 | ForEach-Object { "$($_.text) $($_.session)" }) -join ' | ')], the session [$($dhS.A)]"
            $dhStoredD = (Get-DhStored 'tmain').ContainsKey($dhD)
            Add-DhRow 'T1-control-delivered-elsewhere-not-done' ($dhStoredD -and ($dh2.Count -eq 1) -and ($dh2[0].text -ceq 'Open session') -and ($dh2[0].session -ceq $dhD)) "on W1.2, delivered from outside its session, whose record was read ($dhStoredD): [$(@($dh2 | ForEach-Object { "$($_.text) $($_.session)" }) -join ' | ')]"
        }

        # --- T1 and T7: a close-out and a plan; End, and one that ended by itself.
        Invoke-DhStep @('T1-case-close-and-plan-start', 'T7-case-end-in-one-click', 'T7-case-ended-by-itself-says-why') {
            Show-DhProject $dhEdge 'tclose'
            $dhE = Start-DhFromPage $dhEdge 'next' 'close W1'
            $dhSent = (Get-DhRunOf $dhE).In
            $dhPidE = (Get-DhRunOf $dhE).Pid
            [void](Invoke-DhClick $dhEdge '.talk-end')
            $dhDone = Wait-DhStatus $dhE 'ended'
            [void](Wait-DhFresh $dhEdge $dhE)
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T7-case-end-in-one-click' ($dhDone -and ($dhT.status -ceq 'ended') -and $dhT.boxOff -and -not $dhT.end -and ($null -eq (Get-Process -Id $dhPidE -ErrorAction SilentlyContinue)) -and (@($dhT.msgs)[-1].text -ceq 'You ended the session.')) "ended: $dhDone; the panel says [$($dhT.status)] and [$(@($dhT.msgs)[-1].text)]; its process gone: $($null -eq (Get-Process -Id $dhPidE -ErrorAction SilentlyContinue))"
            Show-DhProject $dhEdge 'tplan'
            Open-DhTree $dhEdge
            $dhF = Start-DhFromPage $dhEdge 'tree' 'plan W1'
            Add-DhRow 'T1-case-close-and-plan-start' ($dhSent.Contains('"content":"close out W1"') -and (Get-DhRunOf $dhF).In.Contains('"content":"plan W1"')) "sent for the close-out [$($dhSent.Contains('"content":"close out W1"'))], for the plan [$((Get-DhRunOf $dhF).In.Contains('"content":"plan W1"'))]"
            Send-DhText $dhEdge '.talk-box' 'exit 3'
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhStatus $dhF 'ended')
            [void](Wait-DhFresh $dhEdge $dhF)
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T7-case-ended-by-itself-says-why' (($dhT.status -ceq 'ended') -and @($dhT.msgs)[-1].text.StartsWith('The session ended by itself') -and @($dhT.msgs)[-1].text.Contains('the stand-in broke')) "the panel says [$(@($dhT.msgs)[-1].text)]"
        }

        # --- T11: a quarantined project, and where the text of a conversation is.
        Invoke-DhStep @('T11-case-quarantined-by-its-code') {
            # A press can fall on a menu that is being drawn again.
            for ($dhI = 0; $dhI -lt 5 -and (Get-DhTalk $dhEdge).name -cne 'thide'; $dhI++) {
                [void](Invoke-DhClick $dhEdge '#menu li.project[data-project="thide"] a.name')
                [void](Wait-DhUntil { (Get-DhTalk $dhEdge).name -ceq 'thide' } 5 200)
            }
            $dhG = Start-DhFromPage $dhEdge 'next' 'W1.1'
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T11-case-quarantined-by-its-code' (($dhT.url -cmatch '#p=q-[0-9a-f]{16}&s=[0-9a-f-]{36}$') -and $dhT.where.Contains('quarantine') -and ((Get-DhRunOf $dhG).Cwd -ieq $dhHide)) "the address [$($dhT.url -replace '^[^#]*', '')], the head [$($dhT.where)]"
            Send-DhSay $dhEdge $dhG "$dhSaidMark hidden"
        }
        Invoke-DhStep @('T11-case-said-text-in-no-other-answer', 'T11-control-said-text-in-the-session-route', 'T11-case-said-text-not-stored-by-the-page') {
            if ($dhS.A -eq '') { throw 'no session was started' }
            $dhHead = @{ 'X-Keel-Key' = $dhSrv.Key }
            $dhHeld = @()
            foreach ($dhU in @('/api/overview', '/api/project?name=tmain', '/api/sessions?name=tmain', '/api/doc?project=tmain&phase=W1.1&doc=plan')) {
                $dhR = Invoke-DhHttp 'GET' ($dhSrv.Base + $dhU) $dhHead
                if ($dhR.Code -ne 200) { $dhHeld += "$dhU answered $($dhR.Code)" }
                if ($dhR.Body.Contains($dhSaidMark)) { $dhHeld += $dhU }
            }
            if ((Invoke-DhAsk $dhSrv '/api/choices' @{}).Body.Contains($dhSaidMark)) { $dhHeld += '/api/choices' }
            $dhIn = (Read-DhSaid $dhSrv $dhS.A).Body.Contains($dhSaidMark)
            Add-DhRow 'T11-case-said-text-in-no-other-answer' ($dhIn -and ($dhHeld.Count -eq 0)) "answers holding what was said, or not given: [$($dhHeld -join ', ')]"
            Add-DhRow 'T11-control-said-text-in-the-session-route' $dhIn "the session route's answer holds it: $dhIn"
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T11-case-said-text-not-stored-by-the-page' ($dhIn -and -not $dhT.kept.Contains($dhSaidMark) -and -not $dhT.url.Contains($dhSaidMark) -and -not $dhT.kept.Contains($dhS.A)) "the page's storage holds [$($dhT.kept)]"
        }

        # --- T3 control: another server, another list of models. The choice kept is no longer offered.
        Invoke-DhStep @('T3-control-another-list-changes-the-bar', 'T4-control-a-session-never-listed-said-gone') {
            Stop-DhServer $dhSrv
            Set-DhFile (Join-Path $script:DhClaudeDir 'models.json') $script:DhModelsB
            $dhSrv = Start-DhServer $dhSrv.Port
            $script:DhTalkSrv = $dhSrv
            if ($dhSrv.Key -eq '') { throw "the server did not start again: $(Get-DhServerErr $dhSrv)" }
            [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).bar.state -ceq 'read' -and @((Get-DhSelectOf (Get-DhTalk $dhEdge) 'model').options).Count -eq 2 } $(if ((Get-DhTalk $dhEdge).has) { 30 } else { 1 }) 300)
            $dhT = Get-DhTalk $dhEdge
            $dhModel = @((Get-DhSelectOf $dhT 'model').options) -join ','
            Add-DhRow 'T3-control-another-list-changes-the-bar' (($dhModel -ceq '=my settings,m-three=Three') -and ((Get-DhSelectOf $dhT 'model').value -ceq '')) "with another list the bar offers [$dhModel] and shows [$((Get-DhSelectOf $dhT 'model').value)]"
            Set-DhRoute $dhEdge "#p=tmain&s=$([guid]::NewGuid())"
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).status -ceq 'gone' } 15 200)
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'T4-control-a-session-never-listed-said-gone' (($dhS.A -ne '') -and ($dhT.status -ceq 'gone') -and $dhT.error.Contains('runs no such session') -and $dhT.boxOff) "the panel says [$($dhT.statusText)] and [$($dhT.error)]; its reply box is off: $($dhT.boxOff)"
        }
    }
    finally {
        Stop-DhServer $script:DhTalkSrv
        Stop-DhEdge $dhEdge
        Set-DhFile (Join-Path $script:DhClaudeDir 'models.json') $script:DhModelsA
    }
    if ($null -ne $dhEdge) {
        $dhHeld = @(foreach ($dhW in @('deny', 'own', 'sent', 'left')) { "$($dhW)=$(Get-DhMarkerFileCount $dhEdge.Profile "$dhTypedMark$dhW")" }) -join ' '
        $dhTitled = Get-DhMarkerFileCount $dhEdge.Profile "$($dhTypedMark)title"
        Add-DhRow 'T11-case-typed-text-in-no-browser-file' (($dhTitled -gt 0) -and ($dhHeld -ceq 'deny=0 own=0 sent=0 left=0')) "files of the closed browser's profile holding what was typed in a box and stood there: [$dhHeld]; holding a title the page had, by the same search: $dhTitled"
        $dhN = Get-DhMarkerFileCount $dhEdge.Profile $dhSaidMark
        $dhOwn = Get-DhMarkerFileCount (Join-Path $dhEdge.Profile 'Default\Cache') $script:DhStaticMarker
        Add-DhRow 'T11-case-said-text-in-no-browser-file' (($script:DhPageIds.Count -gt 0) -and ($dhN -eq 0) -and ($dhOwn -ge 1)) "files of the closed browser's profile holding what was said: $dhN; cache files holding the page's own script, by the same search: $dhOwn; sessions started: $($script:DhPageIds.Count)"
        $dhHideHits = Get-DhHistoryCount $dhEdge.Profile 'thide'
        $dhMainHits = Get-DhHistoryCount $dhEdge.Profile 'tmain'
        Add-DhRow 'T11-case-quarantined-name-in-no-history' (($script:DhPageIds.Count -gt 5) -and (@($dhHideHits.Hits).Count -eq 0) -and (@($dhMainHits.Hits).Count -gt 0)) "history and session files of $($dhHideHits.Files) holding thide: [$(@($dhHideHits.Hits) -join ' ')]; holding tmain: [$(@($dhMainHits.Hits) -join ' ')]"
    }
    $dhLost = @($script:DhPageIds | Where-Object { $dhI = $_; @(Get-DhRuns | Where-Object { @($_.Args) -ccontains $dhI }).Count -ne 1 })
    Add-DhRow 'HARNESS-every-page-session-ran-the-stand-in' ($dhLost.Count -eq 0) "sessions started from the page: $($script:DhPageIds.Count); not run by the stand-in, once each: [$($dhLost -join ' ')]"
}

# ---------------------------------------------------------------------------
# The sixth server session: images in a reply, and sessions after their server stopped
# ---------------------------------------------------------------------------

# What this session adds to the page: the boxes with a stopped session, the panel's way to reopen, the
# images waiting to be sent.
$DhStopExpr = @'
JSON.stringify((function () {
  function txt(e) { return e ? e.textContent : ''; }
  function attr(e, a) { return e ? (e.getAttribute(a) || '') : ''; }
  function seen(e) { return !!e && !e.hidden && e.getClientRects().length > 0; }
  var foot = document.querySelector('.talk-foot'); var again = document.querySelector('.talk-again');
  return {
    boxes: Array.prototype.map.call(document.querySelectorAll('#project .act'), function (b) {
      return { place: attr(b, 'data-place'), item: attr(b, 'data-item'), said: txt(b.querySelector('.act-stopped')), stopped: attr(b.querySelector('.act-stopped'), 'data-stopped'),
        start: seen(b.querySelector('.act-start')), reopen: seen(b.querySelector('.act-reopen')), not: attr(b.querySelector('.act-not'), 'data-not-reopened'), notText: txt(b.querySelector('.act-not')),
        link: attr(b.querySelector('.session-link'), 'data-session'), warned: Array.prototype.map.call(b.querySelectorAll('.act-open li'), function (l) { return attr(l, 'data-session'); }), anyway: txt(b.querySelector('.act-anyway')) };
    }),
    again: { shown: seen(again), reopen: seen(document.querySelector('.talk-reopen')), not: attr(document.querySelector('.talk-not'), 'data-not-reopened'), text: txt(document.querySelector('.talk-not')),
      warned: Array.prototype.map.call(again ? again.querySelectorAll('.act-open li') : [], function (l) { return attr(l, 'data-session'); }), anyway: txt(again && again.querySelector('.act-anyway')) },
    images: Array.prototype.map.call(document.querySelectorAll('.talk-image'), function (i) { var c = i.querySelector('canvas'); return { drawn: attr(i, 'data-drawn'), size: c.width + 'x' + c.height, colour: Array.prototype.slice.call(c.getContext('2d').getImageData(0, 0, 1, 1).data, 0, 3).join(','), remove: seen(i.querySelector('.image-remove')) }; }),
    sentImages: Array.prototype.map.call(document.querySelectorAll('.talk-log .sent-images'), function (i) { return attr(i, 'data-images') + ':' + i.textContent; }),
    inFoot: !!foot
  };
})())
'@
function Get-DhStop { param($DhEdge) return (Invoke-DhJs $DhEdge $DhStopExpr) }
function Get-DhStopBox {
    param($DhEdge, [string]$DhItem, [string]$DhPlace = 'next')
    $dhHit = @(@((Get-DhStop $DhEdge).boxes) | Where-Object { $_.place -ceq $DhPlace -and $_.item -ceq $DhItem })
    if ($dhHit.Count -eq 0) { return [pscustomobject]@{ place = ''; item = ''; said = ''; stopped = ''; start = $false; reopen = $false; not = ''; notText = ''; link = ''; warned = @(); anyway = '' } }
    return $dhHit[0]
}

# One colour as a PNG, with a text after its last chunk, which a reader of images passes over.
function New-DhPicture {
    param([string]$DhColour, [string]$DhAfter)
    Add-Type -AssemblyName System.Drawing
    $dhB = New-Object System.Drawing.Bitmap 120, 60
    $dhG = [System.Drawing.Graphics]::FromImage($dhB)
    $dhG.Clear([System.Drawing.Color]::FromName($DhColour))
    $dhM = New-Object System.IO.MemoryStream
    $dhB.Save($dhM, [System.Drawing.Imaging.ImageFormat]::Png)
    $dhG.Dispose(); $dhB.Dispose()
    return [Convert]::ToBase64String([byte[]]($dhM.ToArray() + [System.Text.Encoding]::ASCII.GetBytes($DhAfter)))
}
# Gives a box, the reply's where none is named, a paste of files, each '<type>|<base64>|<size to fill up to>', and of a text. The event
# is the suite's own, so that the bytes are known; one row makes a real paste.
function Send-DhPasteFiles {
    param($DhEdge, [string[]]$DhFiles, [string]$DhText = '', [string]$DhSelector = '.talk-box')
    $dhLit = ConvertTo-Json -InputObject @($DhFiles) -Compress
    $dhT = ConvertTo-Json -InputObject $DhText
    return (Invoke-DhJs $DhEdge ("(function(){ var d = new DataTransfer(); $dhLit.forEach(function (s, n) { var p = s.split('|'); var b = Uint8Array.from(atob(p[1]), function (c) { return c.charCodeAt(0); }); var parts = [b]; if (Number(p[2]) > b.length) { parts.push(new Uint8Array(Number(p[2]) - b.length)); } d.items.add(new File(parts, 'image' + n, { type: p[0] })); });" +
        " if ($dhT) { d.setData('text/plain', $dhT); } var e = new ClipboardEvent('paste', { clipboardData: d, bubbles: true, cancelable: true }); var box = document.querySelector('$DhSelector'); box.focus(); box.dispatchEvent(e); return JSON.stringify(e.defaultPrevented); })()"))
}
function Wait-DhImages { param($DhEdge, [int]$DhCount) return (Wait-DhUntil { $dhI = @((Get-DhStop $DhEdge).images); ($dhI.Count -eq $DhCount) -and (@($dhI | Where-Object { $_.drawn -cne '1' }).Count -eq 0) } 10 150) }
function Clear-DhImages { param($DhEdge) for ($dhI = 0; $dhI -lt 25 -and @((Get-DhStop $DhEdge).images).Count -gt 0; $dhI++) { [void](Invoke-DhClick $DhEdge '.image-remove') } }
# The blocks of the last message a session was given, as '<type> <base64>' and 'text <text>'; a plain text as 'plain <text>'.
function Get-DhLastBlocks {
    param([string]$DhId)
    $dhC = ((Get-DhLastIn $DhId) | ConvertFrom-Json).message.content
    if ($dhC -is [string]) { return @("plain $dhC") }
    return @($dhC | ForEach-Object { if ($_.type -ceq 'image') { "$($_.source.media_type) $($_.source.data)" } else { "text $($_.text)" } })
}
# What was said, without what only a running session says: its mode, its requests and their answers.
# The stand-in's stream leaves out the call of a question it asks and that call's result, and its
# transcript holds both, as Claude Code's does, so both are left out here.
function Get-DhSaidList { param($DhEdge) return (@((Get-DhTalk $DhEdge).msgs | Where-Object { @('sent', 'text', 'tool', 'tool-result') -ccontains $_.kind -and -not (($_.kind -clike 'tool*') -and ($_.text -cmatch '^(AskUserQuestion|its result:refused$)')) } | ForEach-Object { "$($_.kind):$($_.size):$($_.text)" }) -join "`n") }

function Invoke-DhStopCases {
    param([string]$DhMarker, [string]$DhEdgeExe)
    $script:DhHome = Join-Path $script:DhRoot 'home-stop'
    New-Item -ItemType Directory -Path $script:DhHome -Force | Out-Null
    $script:DhLastSnap = $null
    Set-DhFile $script:DhReaderModes ''
    # The stand-in writes transcripts, as Claude Code does.
    $dhFlag = Join-Path $script:DhClaudeDir 'transcripts'
    Set-DhFile $dhFlag 'yes'

    # pstop: three phases, the first next. pgo: one.
    $dhStop = New-DhTalkProject 'pstop'
    foreach ($dhN in 1..3) { Add-DhTalkPhase $dhStop "W1.$dhN" "$dhN" }
    $dhGo = New-DhTalkProject 'pgo'
    Add-DhTalkPhase $dhGo 'W1.1' '1'

    $script:DhPageIds = @()
    $dhS = @{ A = ''; B = ''; G = ''; SaidA = ''; SaidB = ''; Sent = $false }
    $dhImageMark = 'kdimage' + ([guid]::NewGuid().ToString('N'))
    $dhRed = New-DhPicture 'Red' $dhImageMark
    $dhGreen = New-DhPicture 'Lime' $dhImageMark
    $dhBlue = New-DhPicture 'Blue' $dhImageMark
    $dhSrv = Start-DhServer (Get-DhFreePort 47400 47499)
    $script:DhTalkSrv = $dhSrv
    $dhEdge = $null
    try {
        if ($dhSrv.Key -eq '') { throw "the sixth server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhEdge = Start-DhEdge $DhEdgeExe 'edge-profile-6' 47300 47399
        Set-DhWindow $dhEdge 1500 900
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        $dhRead = Wait-DhUntil { $dhPg = Get-DhPage $dhEdge; (@($dhPg.menu).Count -eq 2) -and (@(@($dhPg.menu) | Where-Object { [string]::IsNullOrEmpty($_.local) }).Count -eq 0) } 90 500
        Add-DhRow 'HARNESS-sixth-page-shows-every-fixture' $dhRead "menu rows $(@((Get-DhPage $dhEdge).menu).Count) (wanted 2, each read)"
        if (-not $dhRead) { throw "the sixth page did not show every fixture: $(Get-DhServerErr $dhSrv)" }
        [void](Wait-DhUntil { (Get-DhTalk $dhEdge).bar.state -ceq 'read' } 10 200)

        # Two sessions: one that will wait for a permission, one for a reply.
        Show-DhProject $dhEdge 'pstop'
        $dhS.A = Start-DhFromPage $dhEdge 'next' 'W1.1'
        Send-DhSay $dhEdge $dhS.A 'the first words'
        Send-DhSay $dhEdge $dhS.A 'tool'
        Send-DhSay $dhEdge $dhS.A 'perm' 'permission'
        $dhS.SaidA = Get-DhSaidList $dhEdge
        Show-DhProject $dhEdge 'pgo'
        $dhS.B = Start-DhFromPage $dhEdge 'next' 'W1.1'

        # --- P5: images.
        Invoke-DhStep @('P5-case-images-reach-it-as-pasted', 'P5-case-each-shown-small-with-remove', 'P5-control-no-image-sends-none') {
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhRed|0", "image/png|$dhGreen|0"))
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhBlue|0"))
            [void](Wait-DhImages $dhEdge 3)
            $dhI = @((Get-DhStop $dhEdge).images)
            Add-DhRow 'P5-case-each-shown-small-with-remove' ((@($dhI | ForEach-Object { "$($_.size) $($_.colour) $($_.remove)" }) -join '; ') -ceq '72x36 255,0,0 True; 72x36 0,255,0 True; 72x36 0,0,255 True') "after pasting a red, a green and a blue one of 120x60: [$(@($dhI | ForEach-Object { "$($_.size) $($_.colour) $($_.remove)" }) -join '; ')]"
            [void](Invoke-DhClick $dhEdge '.talk-image:nth-child(2) .image-remove')
            [void](Wait-DhImages $dhEdge 2)
            Send-DhSay $dhEdge $dhS.B 'look at these'
            $dhGot = @(Get-DhLastBlocks $dhS.B)
            $dhD = Get-DhStop $dhEdge
            $dhS.Sent = (($dhGot -join '|') -ceq "image/png $dhRed|image/png $dhBlue|text look at these")
            Add-DhRow 'P5-case-images-reach-it-as-pasted' ($dhS.Sent -and (@($dhD.images).Count -eq 0) -and ((@($dhD.sentImages) -join ',') -ceq '2:with 2 images')) "with the green one removed the session was given $($dhGot.Count) blocks, the red, the blue and the text as pasted: $($dhS.Sent); the message says [$(@($dhD.sentImages) -join ',')]; left by the box: $(@($dhD.images).Count)"
            Send-DhSay $dhEdge $dhS.B 'just words'
            $dhGot = @(Get-DhLastBlocks $dhS.B)
            Add-DhRow 'P5-control-no-image-sends-none' ($dhS.Sent -and (($dhGot -join '|') -ceq 'plain just words') -and (@((Get-DhStop $dhEdge).sentImages).Count -eq 1)) "after a message with images, one without: [$($dhGot -join '|')]"
        }
        Invoke-DhStep @('P5-case-an-image-alone', 'P5-case-a-real-paste', 'P5-control-a-text-beside-it-is-the-paste') {
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhGreen|0"))
            [void](Wait-DhImages $dhEdge 1)
            Send-DhSay $dhEdge $dhS.B ''
            $dhGot = @(Get-DhLastBlocks $dhS.B)
            Add-DhRow 'P5-case-an-image-alone' (($dhGot -join '|') -ceq "image/png $dhGreen") "blocks given: $($dhGot.Count)"
            $dhTook = Send-DhPasteFiles $dhEdge @("image/png|$dhGreen|0") 'a cell'
            Add-DhRow 'P5-control-a-text-beside-it-is-the-paste' ($dhS.Sent -and -not $dhTook -and (@((Get-DhStop $dhEdge).images).Count -eq 0)) "a paste holding a text and an image was taken as an image: $dhTook"
            [void](Invoke-DhCdp $dhEdge 'Browser.grantPermissions' @{ origin = $dhSrv.Base; permissions = @('clipboardReadWrite', 'clipboardSanitizedWrite') })
            [void](Invoke-DhJs $dhEdge "(function(){ window.kdCopied = ''; navigator.clipboard.write([new ClipboardItem({ 'image/png': new Blob([Uint8Array.from(atob('$dhBlue'), function (c) { return c.charCodeAt(0); })], { type: 'image/png' }) })]).then(function () { window.kdCopied = 'yes'; }, function (e) { window.kdCopied = String(e); }); document.querySelector('.talk-box').focus(); return JSON.stringify('ok'); })()")
            [void](Wait-DhUntil { (Invoke-DhJs $dhEdge 'JSON.stringify(window.kdCopied)') -cne '' } 10 100)
            Send-DhEdit $dhEdge 'v' 86 2 'paste'
            [void](Wait-DhImages $dhEdge 1)
            $dhI = @((Get-DhStop $dhEdge).images)
            Add-DhRow 'P5-case-a-real-paste' (($dhI.Count -eq 1) -and ($dhI[0].colour -ceq '0,0,255')) "copied [$(Invoke-DhJs $dhEdge 'JSON.stringify(window.kdCopied)')]; images in the box after Ctrl+V: [$(@($dhI | ForEach-Object { "$($_.size) $($_.colour)" }) -join '; ')]"
            Clear-DhImages $dhEdge
        }
        Invoke-DhStep @('P5-case-over-a-limit-refused-and-said', 'P5-control-at-the-limit-taken') {
            $dhBad = @()
            $dhTry = {
                param([string]$DhWhat, [string[]]$DhFiles, [string]$DhSay, [int]$DhLeft)
                [void](Send-DhPasteFiles $dhEdge $DhFiles)
                [void](Wait-DhUntil { (Get-DhTalk $dhEdge).error -cne '' } 5 100)
                [void](Wait-DhImages $dhEdge $DhLeft)
                $dhE = (Get-DhTalk $dhEdge).error; $dhC = @((Get-DhStop $dhEdge).images).Count
                if (-not $dhE.Contains($DhSay) -or $dhC -ne $DhLeft) { "$($DhWhat): [$dhE], $dhC left" }
            }
            $dhBad += @(& $dhTry 'another type' @("image/bmp|$dhRed|0") 'image/bmp' 0)
            $dhBad += @(& $dhTry 'over 10 MB' @("image/png|$dhRed|10485761") 'larger than 10 MB' 0)
            $dhBad += @(& $dhTry 'no image' @('image/png|AAAA|0') 'could not be read' 0)
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhRed|10485760", "image/png|$dhBlue|10485760"))
            $dhTwo = Wait-DhImages $dhEdge 2
            $dhBad += @(& $dhTry 'over 20 MB together' @("image/png|$dhGreen|0") '20 MB together' 2)
            Clear-DhImages $dhEdge
            [void](Send-DhPasteFiles $dhEdge @(1..20 | ForEach-Object { "image/png|$dhRed|0" }))
            $dhTwenty = (Wait-DhImages $dhEdge 20) -and ((Get-DhTalk $dhEdge).error -ceq '')
            $dhBad += @(& $dhTry 'the twenty-first' @("image/png|$dhGreen|0") '20 images at most' 20)
            Clear-DhImages $dhEdge
            Add-DhRow 'P5-case-over-a-limit-refused-and-said' ($dhBad.Count -eq 0) "not refused as wanted: [$($dhBad -join ' || ')]"
            Add-DhRow 'P5-control-at-the-limit-taken' ($dhTwo -and $dhTwenty) "two of 10 MB taken: $dhTwo; twenty taken: $dhTwenty"
        }
        Invoke-DhStep @('P5-case-kept-when-sending-fails', 'P5-case-proceed-sends-its-words-alone', 'P5-case-not-sent-as-an-answer') {
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhRed|0"))
            [void](Wait-DhImages $dhEdge 1)
            [void](Invoke-DhJs $dhEdge "(function(){ var f = window.fetch; window.fetch = function (u, o) { if (String(u).indexOf('/reply') < 0) { return f.call(window, u, o); } window.fetch = f; return Promise.reject(new Error('cut off')); }; return JSON.stringify('ok'); })()")
            Send-DhText $dhEdge '.talk-box' 'kept words'
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).error.Contains('cut off') } 5 100)
            $dhT = Get-DhTalk $dhEdge
            $dhC = @((Get-DhStop $dhEdge).images).Count
            Add-DhRow 'P5-case-kept-when-sending-fails' (($dhC -eq 1) -and ($dhT.box -ceq 'kept words') -and $dhT.error.Contains('cut off')) "after a request cut off the box holds [$($dhT.box)] and $dhC image(s), and says [$($dhT.error)]"
            $dhN = Get-DhResults $dhSrv $dhS.B
            [void](Invoke-DhClick $dhEdge '.talk-proceed')
            [void](Wait-DhUntil { (Get-DhResults $dhSrv $dhS.B) -gt $dhN } 15 150)
            [void](Wait-DhFresh $dhEdge $dhS.B)
            $dhGot = @(Get-DhLastBlocks $dhS.B)
            Add-DhRow 'P5-case-proceed-sends-its-words-alone' ((($dhGot -join '|') -ceq 'plain Proceed with recommendation') -and (@((Get-DhStop $dhEdge).images).Count -eq 1) -and ((Get-DhTalk $dhEdge).box -ceq 'kept words')) "sent [$($dhGot -join '|')], with $(@((Get-DhStop $dhEdge).images).Count) image(s) and [$((Get-DhTalk $dhEdge).box)] still in the box"
            Clear-DhImages $dhEdge
            Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-box').value = ''; return JSON.stringify('ok'); })()" | Out-Null
            Send-DhSay $dhEdge $dhS.B 'ask' 'question'
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhRed|0"))
            [void](Wait-DhImages $dhEdge 1)
            $dhWas = (Get-DhRunOf $dhS.B).In.Length
            Send-DhText $dhEdge '.talk-box' 'Lima'
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).error -cne '' } 5 100)
            $dhT = Get-DhTalk $dhEdge
            Add-DhRow 'P5-case-not-sent-as-an-answer' ($dhT.error.Contains('holds no image') -and ($dhT.box -ceq 'Lima') -and (@((Get-DhStop $dhEdge).images).Count -eq 1) -and ((Get-DhRunOf $dhS.B).In.Length -eq $dhWas)) "with a question open the page says [$($dhT.error)] and keeps [$($dhT.box)]; sent to the session: $((Get-DhRunOf $dhS.B).In.Length - $dhWas) characters"
            Clear-DhImages $dhEdge
            Invoke-DhJs $dhEdge "(function(){ document.querySelector('.talk-box').value = ''; return JSON.stringify('ok'); })()" | Out-Null
            [void](Invoke-DhClick $dhEdge '.talk-stop')
            [void](Wait-DhStatus $dhS.B 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.B)
        }
        Send-DhSay $dhEdge $dhS.B $DhMarker
        $dhS.SaidB = Get-DhSaidList $dhEdge

        # --- P1: the server stops, and another starts.
        Stop-DhServer $dhSrv
        $dhSrv = Start-DhServer $dhSrv.Port
        $script:DhTalkSrv = $dhSrv
        if ($dhSrv.Key -eq '') { throw "the server did not start again: $(Get-DhServerErr $dhSrv)" }
        [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
        [void](Wait-DhUntil { (Get-DhTalk $dhEdge).bar.state -ceq 'read' } 30 300)
        Invoke-DhStep @('P1-case-item-says-what-it-was-doing', 'P1-control-an-item-with-no-session', 'P1-case-a-reply-waited-on-as-text') {
            Show-DhProject $dhEdge 'pstop'
            [void](Wait-DhUntil { (Get-DhStopBox $dhEdge 'W1.1').reopen } 20 300)
            $dhA = Get-DhStopBox $dhEdge 'W1.1'
            Add-DhRow 'P1-case-item-says-what-it-was-doing' (($dhA.said -ceq 'stopped while waiting on you: it asked to use Bash') -and $dhA.reopen -and $dhA.start -and ($dhA.link -ceq $dhS.A)) "beside W1.1: [$($dhA.said)], Reopen $($dhA.reopen), its own control $($dhA.start), a link to [$($dhA.link)]"
            $dhB = Get-DhStopBox $dhEdge 'W1.2' 'ahead'
            Add-DhRow 'P1-control-an-item-with-no-session' (($dhA.said -cne '') -and ($dhB.said -ceq '') -and -not $dhB.reopen) "beside W1.2: [$($dhB.said)], Reopen $($dhB.reopen)"
            Show-DhProject $dhEdge 'pgo'
            [void](Wait-DhUntil { (Get-DhStopBox $dhEdge 'W1.1').reopen } 20 300)
            $dhB = Get-DhStopBox $dhEdge 'W1.1'
            Add-DhRow 'P1-case-a-reply-waited-on-as-text' (($dhB.said -ceq "stopped while waiting on you: `"echo $DhMarker`"") -and ((Get-DhTalk $dhEdge).probe -ceq 'none')) "beside pgo's W1.1: [$($dhB.said)]; an element made of it: $((Get-DhTalk $dhEdge).probe)"
        }

        # --- P2 and P4: reopened from the panel, with what was said before.
        Invoke-DhStep @('P4-case-earlier-conversation-shown', 'P2-case-panel-offers-it-with-the-box-off', 'P2-case-reopened-from-the-panel', 'P4-control-goes-on-below-it') {
            Show-DhSession $dhEdge 'pgo' $dhS.B
            [void](Wait-DhUntil { (Get-DhStop $dhEdge).again.reopen } 10 200)
            $dhT = Get-DhTalk $dhEdge
            $dhNow = Get-DhSaidList $dhEdge
            Add-DhRow 'P4-case-earlier-conversation-shown' (($dhNow -ceq $dhS.SaidB) -and $dhNow.Contains('with 2 images') -and $dhNow.Contains('just words')) "what the panel shows equals what it showed before the stop: $($dhNow -ceq $dhS.SaidB) ($(@($dhNow -split "`n").Count) messages); before only: [$(@(Compare-Object @($dhS.SaidB -split "`n") @($dhNow -split "`n") | Where-Object { $_.SideIndicator -ceq '<=' } | ForEach-Object { $_.InputObject }) -join ' / ')]; after only: [$(@(Compare-Object @($dhS.SaidB -split "`n") @($dhNow -split "`n") | Where-Object { $_.SideIndicator -ceq '=>' } | ForEach-Object { $_.InputObject }) -join ' / ')]"
            Add-DhRow 'P2-case-panel-offers-it-with-the-box-off' (($dhT.status -ceq 'stopped') -and $dhT.statusText.StartsWith('stopped while waiting on you') -and $dhT.boxOff -and -not $dhT.end -and (Get-DhStop $dhEdge).again.reopen) "the panel says [$($dhT.statusText)]; its box is off: $($dhT.boxOff); Reopen: $((Get-DhStop $dhEdge).again.reopen)"
            $dhN = @(Get-DhRuns).Count
            [void](Invoke-DhClick $dhEdge '.talk-reopen')
            [void](Wait-DhUntil { $dhT = Get-DhTalk $dhEdge; ($dhT.status -ceq 'reply') -and -not $dhT.boxOff } 20 200)
            [void](Wait-DhFresh $dhEdge $dhS.B)
            $dhT = Get-DhTalk $dhEdge
            $dhRun = Get-DhRunOf $dhS.B
            Add-DhRow 'P2-case-reopened-from-the-panel' (($dhT.status -ceq 'reply') -and ((Get-DhArgOf $dhRun '--resume') -ceq $dhS.B) -and ($dhRun.Cwd -ieq $dhGo) -and (@($dhT.msgs | Where-Object { $_.text -ceq 'The session was reopened here.' }).Count -eq 1) -and $dhT.focus.Contains('talk-box') -and (@(Get-DhRuns).Count -eq $dhN + 1)) "the panel is at [$($dhT.status)], run with --resume [$(Get-DhArgOf $dhRun '--resume')]; the focus is in [$($dhT.focus)]"
            Send-DhSay $dhEdge $dhS.B 'and after'
            $dhT = Get-DhTalk $dhEdge
            $dhNow = Get-DhSaidList $dhEdge
            $dhNs = @($dhT.msgs | ForEach-Object { [int]$_.n })
            Add-DhRow 'P4-control-goes-on-below-it' ($dhNow.StartsWith($dhS.SaidB) -and $dhNow.EndsWith('text:14:echo and after') -and (($dhNs -join ' ') -ceq (@($dhNs | Sort-Object -Unique) -join ' '))) "the earlier conversation once, then the new: $($dhNow.StartsWith($dhS.SaidB)), its end [$(@($dhNow -split "`n")[-1])]"
        }
        Invoke-DhStep @('P2-case-ended-here-reopens-too') {
            [void](Invoke-DhClick $dhEdge '.talk-end')
            [void](Wait-DhStatus $dhS.B 'ended')
            [void](Wait-DhUntil { (Get-DhStop $dhEdge).again.reopen } 15 200)
            $dhWas = Get-DhSaidList $dhEdge
            [void](Invoke-DhClick $dhEdge '.talk-reopen')
            [void](Wait-DhStatus $dhS.B 'reply')
            [void](Wait-DhFresh $dhEdge $dhS.B)
            Send-DhSay $dhEdge $dhS.B 'once more'
            $dhNow = Get-DhSaidList $dhEdge
            Add-DhRow 'P2-case-ended-here-reopens-too' (($dhWas -cne '') -and $dhNow.StartsWith($dhWas) -and $dhNow.EndsWith('text:14:echo once more')) "after End and Reopen the same conversation goes on: $($dhNow.StartsWith($dhWas)), its end [$(@($dhNow -split "`n")[-1])]"
        }

        # --- P2: from the item, with another session of the project open.
        Invoke-DhStep @('P2-case-warned-of-the-open-one', 'P2-case-leave-it-starts-nothing', 'P2-case-reopen-anyway-opens-it') {
            Show-DhProject $dhEdge 'pstop'
            $dhS.G = Start-DhFromPage $dhEdge 'ahead' 'W1.2'
            Show-DhProject $dhEdge 'pstop'
            $dhN = @(Get-DhRuns).Count
            [void](Invoke-DhClick $dhEdge '#project .act[data-place="next"][data-item="W1.1"] .act-reopen')
            [void](Wait-DhUntil { @((Get-DhStopBox $dhEdge 'W1.1').warned).Count -gt 0 } 10 200)
            $dhA = Get-DhStopBox $dhEdge 'W1.1'
            Add-DhRow 'P2-case-warned-of-the-open-one' (((@($dhA.warned) -join ' ') -ceq $dhS.G) -and ($dhA.anyway -ceq 'Reopen anyway') -and (@(Get-DhRuns).Count -eq $dhN) -and (@((Get-DhTalk $dhEdge).warned).Count -eq 1)) "the box names [$(@($dhA.warned) -join ' ')] under [$($dhA.anyway)]; started meanwhile: $(@(Get-DhRuns).Count - $dhN)"
            [void](Invoke-DhClick $dhEdge '#project .act[data-place="next"][data-item="W1.1"] .act-leave')
            [void](Wait-DhUntil { (Get-DhStopBox $dhEdge 'W1.1').reopen } 5 200)
            $dhA = Get-DhStopBox $dhEdge 'W1.1'
            Add-DhRow 'P2-case-leave-it-starts-nothing' ((@($dhA.warned).Count -eq 0) -and $dhA.reopen -and $dhA.start -and (@(Get-DhRuns).Count -eq $dhN)) "after Leave it: warnings $(@($dhA.warned).Count), Reopen $($dhA.reopen), its own control $($dhA.start); started $(@(Get-DhRuns).Count - $dhN)"
            [void](Invoke-DhClick $dhEdge '#project .act[data-place="next"][data-item="W1.1"] .act-reopen')
            [void](Wait-DhUntil { @((Get-DhStopBox $dhEdge 'W1.1').warned).Count -gt 0 } 10 200)
            [void](Invoke-DhClick $dhEdge '#project .act[data-place="next"][data-item="W1.1"] .act-anyway')
            [void](Wait-DhUntil { $dhT = Get-DhTalk $dhEdge; ($dhT.talk -ceq $dhS.A) -and ($dhT.status -ceq 'reply') } 20 200)
            [void](Wait-DhFresh $dhEdge $dhS.A)
            $dhT = Get-DhTalk $dhEdge
            $dhNow = Get-DhSaidList $dhEdge
            Add-DhRow 'P2-case-reopen-anyway-opens-it' (($dhT.talk -ceq $dhS.A) -and ($dhT.status -ceq 'reply') -and $dhNow.Contains('echo the first words') -and $dhNow.Contains('sent:4:perm') -and ((Get-DhArgOf (Get-DhRunOf $dhS.A) '--resume') -ceq $dhS.A)) "the panel shows [$($dhT.talk)] at [$($dhT.status)] with its earlier conversation: $($dhNow.Contains('echo the first words'))"
        }
        Invoke-DhStep @('P2-case-the-panel-warns-too') {
            [void](Invoke-DhClick $dhEdge '.talk-end')
            [void](Wait-DhStatus $dhS.A 'ended')
            [void](Wait-DhUntil { (Get-DhStop $dhEdge).again.reopen } 15 200)
            [void](Invoke-DhClick $dhEdge '.talk-reopen')
            [void](Wait-DhUntil { @((Get-DhStop $dhEdge).again.warned).Count -gt 0 } 10 200)
            $dhW = (Get-DhStop $dhEdge).again
            Add-DhRow 'P2-case-the-panel-warns-too' (((@($dhW.warned) -join ' ') -ceq $dhS.G) -and ($dhW.anyway -ceq 'Reopen anyway') -and (Get-DhTalk $dhEdge).boxOff) "the panel names [$(@($dhW.warned) -join ' ')] under [$($dhW.anyway)]"
            [void](Invoke-DhClick $dhEdge '.talk-again .act-leave')
        }

        # --- P3: one whose transcript is gone, in the panel and beside its item, and put back.
        Invoke-DhStep @('P3-case-says-why-not', 'P3-control-put-back-is-offered') {
            Show-DhSession $dhEdge 'pstop' $dhS.G
            [void](Invoke-DhClick $dhEdge '.talk-end')
            [void](Wait-DhStatus $dhS.G 'ended')
            $dhLog = Join-Path $script:DhHome ('.claude\projects\' + ($dhStop -replace '[^A-Za-z0-9]', '-') + "\$($dhS.G).jsonl")
            Move-Item -LiteralPath $dhLog -Destination "$dhLog.away"
            [void](Wait-DhUntil { (Get-DhStop $dhEdge).again.not -ceq 'gone' } 15 200)
            $dhW = (Get-DhStop $dhEdge).again
            Stop-DhServer $dhSrv
            $dhSrv = Start-DhServer $dhSrv.Port
            $script:DhTalkSrv = $dhSrv
            [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhSrv.Url })
            [void](Wait-DhUntil { (Get-DhTalk $dhEdge).bar.state -ceq 'read' } 30 300)
            Show-DhProject $dhEdge 'pstop'
            [void](Wait-DhUntil { (Get-DhStopBox $dhEdge 'W1.2' 'ahead').not -cne '' } 15 300)
            $dhB = Get-DhStopBox $dhEdge 'W1.2' 'ahead'
            $dhSay = 'It cannot be reopened: its conversation is no longer on this machine.'
            Add-DhRow 'P3-case-says-why-not' (($dhW.text -ceq $dhSay) -and -not $dhW.reopen -and ($dhB.notText -ceq $dhSay) -and -not $dhB.reopen) "in the panel [$($dhW.text)], Reopen $($dhW.reopen); beside its item [$($dhB.notText)], Reopen $($dhB.reopen)"
            Move-Item -LiteralPath "$dhLog.away" -Destination $dhLog
            $dhBack = Wait-DhUntil { (Get-DhStopBox $dhEdge 'W1.2' 'ahead').reopen } 15 300
            Add-DhRow 'P3-control-put-back-is-offered' $dhBack "with its transcript back Reopen stands beside W1.2: $dhBack"
        }
    }
    finally {
        Stop-DhServer $script:DhTalkSrv
        Stop-DhEdge $dhEdge
        Remove-Item -LiteralPath $dhFlag -Force -ErrorAction SilentlyContinue
    }
    if ($null -ne $dhEdge) {
        $dhPart = [Convert]::ToBase64String([Convert]::FromBase64String($dhRed), 90, 60)
        $dhN = Get-DhMarkerFileCount $dhEdge.Profile $dhImageMark
        $dhM = Get-DhMarkerFileCount $dhEdge.Profile $dhPart
        $dhOwn = Get-DhMarkerFileCount (Join-Path $dhEdge.Profile 'Default\Cache') $script:DhStaticMarker
        Add-DhRow 'P5-case-no-image-in-a-browser-file' ($dhS.Sent -and ($dhN -eq 0) -and ($dhM -eq 0) -and ($dhOwn -ge 1)) "files of the closed browser's profile holding a pasted image: $dhN, holding it as it was sent: $dhM; cache files holding the page's own script, by the same search: $dhOwn; images were sent: $($dhS.Sent)"
    }
}

# ---------------------------------------------------------------------------
# The seventh server session: the order and the archive, sessions with no phase, a new project, the schemes
# ---------------------------------------------------------------------------

# What this session adds to the page: the menu's order and its archived part, the home page's parts, the two
# boxes a session is started from, and the sessions under each.
$DhHomeExpr = @'
JSON.stringify((function () {
  function txt(e) { return e ? e.textContent : ''; }
  function attr(e, a) { return e ? (e.getAttribute(a) || '') : ''; }
  function all(from, sel, f) { return from ? Array.prototype.map.call(from.querySelectorAll(sel), f) : []; }
  function seen(e) { return !!e && e.getClientRects().length > 0; }
  function name(li) { return attr(li, 'data-project'); }
  var part = document.getElementById('archived'); var note = document.querySelector('.menu-note');
  function box(root) {
    var s = root ? root.querySelector('.starter') : null; var b = root ? root.querySelector('.starter-box') : null; var go = root ? root.querySelector('.starter-go') : null;
    return { there: !!s, shown: seen(b), can: attr(s, 'data-can'), text: b ? b.value : '', go: seen(go) && !go.disabled, why: txt(s && s.querySelector('.starter-why')), error: txt(s && s.querySelector('.starter-error')),
      warned: all(s, '.act-open li', function (l) { return attr(l, 'data-session') + '@' + attr(l, 'data-where'); }).join(' '), warnText: txt(s && s.querySelector('.act-open')), anyway: txt(s && s.querySelector('.act-anyway')), images: all(s, '.talk-image[data-drawn]', function () { return 1; }).length,
      focus: !!b && document.activeElement === b, caret: b && document.activeElement === b && getSelection().anchorNode ? getSelection().anchorOffset : -1,
      list: all(root, '.free-sessions > li', function (l) { return { id: attr(l, 'data-session'), said: txt(l.querySelector('.act-stopped')), status: attr(l.querySelector('.act-status'), 'data-status'), reopen: seen(l.querySelector('.act-reopen')), not: txt(l.querySelector('.act-not')), link: attr(l.querySelector('.session-link'), 'href') }; }) };
  }
  return {
    url: window.location.hash, title: txt(document.querySelector('#session-body .talk h2')), where: txt(document.querySelector('.talk-where')),
    order: all(document, '#menu > .projects > li.project', name).join(' '), archived: all(part, 'li.project', name).join(' '), partShown: seen(part), partOpen: !!part && part.open, partText: txt(part && part.querySelector('summary')),
    note: txt(note), noteBad: !!note && note.classList.contains('bad'), focus: attr(document.activeElement, 'data-keep') || (document.activeElement ? document.activeElement.tagName : ''),
    dragged: name(document.querySelector('.project[data-dragged]')), land: all(document, '.project[data-land]', function (l) { return attr(l, 'data-land') + ' ' + name(l); }).join(' '),
    counts: all(document, '#menu li.project', function (l) { return name(l) + '=' + attr(l, 'data-count'); }).join(' '),
    home: { button: txt(document.querySelector('#new-project > button')), open: attr(document.querySelector('#new-project > button'), 'aria-expanded'), about: seen(document.querySelector('.starter-about')) ? txt(document.querySelector('.starter-about')) : '',
      needs: seen(document.getElementById('needs-head')), list: seen(document.getElementById('home-list')), text: seen(document.getElementById('home')) ? document.getElementById('home').innerText : '' },
    groups: all(document, '#home-list > li.group', function (g) { var h = g.querySelector('.group-name'); return { name: txt(h && h.firstChild), label: txt(g.querySelector('.mark-archived')), lines: all(g, 'li.entry .lines', txt).join(' | '), links: all(g, 'a.session-link', function (a) { return attr(a, 'href'); }).join(' ') }; }),
    fresh: box(document.querySelector('#new-project')), plain: box(document.querySelector('#project')),
    scheme: attr(document.documentElement, 'data-scheme'), chosen: (document.getElementById('scheme') || { value: 'none' }).value, back: getComputedStyle(document.body).backgroundColor,
    schemes: all(document.getElementById('scheme'), 'option', function (o) { return o.value; }).join(' ')
  };
})())
'@
function Get-DhHome { param($DhEdge) return (Invoke-DhJs $DhEdge $DhHomeExpr) }
function Get-DhGroup {
    param($DhShown, [string]$DhName)
    $dhG = Get-DhOne $DhShown.groups 'name' $DhName
    if ($null -eq $dhG) { return [pscustomobject]@{ name = ''; label = ''; lines = ''; links = '' } }
    return $dhG
}
function Show-DhHome {
    param($DhEdge)
    Set-DhRoute $DhEdge '#'
    if (-not (Wait-DhUntil { (Get-DhHome $DhEdge).fresh.there -and ((Get-DhTalk $DhEdge).session -ceq '') -and ((Get-DhTalk $DhEdge).name -ceq '') } 15 150)) { throw 'the page did not show the home page' }
}
# Presses the start button of a box once its text is in it; the id of the session whose panel then opens.
function Start-DhFree {
    param($DhEdge, [string]$DhPart, [string]$DhText, [string]$DhButton = '.starter-go')
    if ($DhText -ne '') { Send-DhText $DhEdge "$DhPart .starter-box" $DhText }
    if (-not (Invoke-DhClick $DhEdge "$DhPart $DhButton")) { throw "no $DhButton in $DhPart" }
    if (-not (Wait-DhUntil { $dhT = Get-DhTalk $DhEdge; ($dhT.session -cne '') -and ($dhT.status -cne '') } 30 200)) { $dhH = Get-DhHome $DhEdge; throw "pressing $DhButton in $DhPart opened no panel: [$($dhH.fresh.error)] [$($dhH.plain.error)] [$($dhH.plain.warnText)]" }
    $dhId = [string](Get-DhTalk $DhEdge).session
    if (-not (Wait-DhUntil { @('reply', 'permission', 'question') -ccontains (Read-DhSaid $script:DhTalkSrv $dhId).Doc.status } 20 200)) { throw "session $dhId never waited" }
    [void](Wait-DhFresh $DhEdge $dhId)
    return $dhId
}
# The first message a session was given: its text, and how many images were beside it.
function Get-DhFirstOf {
    param([string]$DhId)
    $dhC = (@((Get-DhRunOf $DhId).In.Trim() -split "`n")[0] | ConvertFrom-Json).message.content
    if ($dhC -is [string]) { return "$dhC +0" }
    return "$(@($dhC | Where-Object { $_.type -ceq 'text' } | ForEach-Object { $_.text }) -join '') +$(@($dhC | Where-Object { $_.type -ceq 'image' }).Count)"
}
# Opens a page of a server anew and waits until its menu holds the projects, each read.
function Open-DhHomePage {
    param($DhEdge, $DhSrv, [int]$DhCount)
    [void](Invoke-DhCdp $DhEdge 'Page.navigate' @{ url = 'about:blank' })
    [void](Invoke-DhCdp $DhEdge 'Page.navigate' @{ url = $DhSrv.Url })
    return (Wait-DhUntil { $dhPg = Get-DhPage $DhEdge; (@($dhPg.menu).Count -eq $DhCount) -and (@(@($dhPg.menu) | Where-Object { [string]::IsNullOrEmpty($_.local) }).Count -eq 0) -and ((Get-DhTalk $DhEdge).bar.state -ceq 'read') } 90 400)
}

# The contrast of what is on the page, by the styles the browser worked out: every text that shows against the
# ground it stands on, and the marks that say something. 'shown' is how many elements each named state has.
$DhContrastExpr = @'
JSON.stringify((function (states) {
  function parts(c) { var m = /^rgba?\(([\d.]+), ([\d.]+), ([\d.]+)(?:, ([\d.]+))?\)$/.exec(c); return m ? [Number(m[1]), Number(m[2]), Number(m[3]), m[4] === undefined ? 1 : Number(m[4])] : null; }
  function over(a, b) { return [0, 1, 2].map(function (i) { return a[i] * a[3] + b[i] * (1 - a[3]); }).concat([1]); }
  function lum(c) { var v = [0, 1, 2].map(function (i) { var x = c[i] / 255; return x <= 0.04045 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4); }); return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]; }
  function ratio(a, b) { var x = lum(a); var y = lum(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); }
  function ground(e) {
    var layers = [];
    for (; e; e = e.parentElement) { var c = parts(getComputedStyle(e).backgroundColor); if (c && c[3] > 0) { layers.push(c); if (c[3] === 1) { break; } } }
    var base = [255, 255, 255, 1];
    while (layers.length) { base = over(layers.pop(), base); }
    return base;
  }
  function faded(e) { for (; e; e = e.parentElement) { if (Number(getComputedStyle(e).opacity) < 1) { return true; } } return false; }
  function where(e) { return e.tagName + (e.id ? '#' + e.id : '') + (typeof e.className === 'string' && e.className ? '.' + e.className.split(' ').join('.') : ''); }
  var bad = {}; var texts = 0; var marks = 0; var least = 99; var leastMark = 99;
  function judge(e, colour, back, wanted, what) {
    var c = parts(colour); var r = c ? ratio(over(c, back), back) : 0;
    if (faded(e)) { r = 0; }
    if (wanted === 3) { marks++; leastMark = Math.min(leastMark, r); } else { texts++; least = Math.min(least, r); }
    if (r < wanted) { bad[where(e) + ' ' + what] = r.toFixed(2); }
  }
  Array.prototype.forEach.call(document.querySelectorAll('body *'), function (e) {
    if (!e.getClientRects().length || e.matches('option, canvas, script')) { return; }
    var s = getComputedStyle(e);
    var own = e.tagName === 'SELECT' || Array.prototype.some.call(e.childNodes, function (n) { return n.nodeType === 3 && n.data.trim(); });
    if (own) { judge(e, s.color, ground(e), e.matches('.gate, .dot, .grip') ? 3 : 4.5, 'text'); }
    ['::before', '::after'].forEach(function (p) {
      var b = getComputedStyle(e, p);
      if (/^".+"$/.test(b.content)) { judge(e, b.color, ground(e), 4.5, p); }
    });
  });
  [['.words:not([aria-disabled="true"])', 'borderTopColor'], ['select:not(:disabled)', 'borderTopColor'], ['.entry', 'borderLeftColor'], ['.card', 'borderLeftColor'], ['.block', 'borderTopColor'], ['.arrow', 'stroke'],
   ['.msg[data-waits]', 'borderLeftColor'], ['#marker', 'borderTopColor'], ['.act-open', 'borderTopColor']].forEach(function (m) {
    Array.prototype.forEach.call(document.querySelectorAll(m[0]), function (e) {
      if (!e.getClientRects().length) { return; }
      var c = getComputedStyle(e)[m[1]];
      judge(e, c, ground(e), 3, m[1]);
      judge(e, c, ground(e.parentElement), 3, m[1] + ' beside it');
    });
  });
  var shown = {};
  states.forEach(function (q) { shown[q] = Array.prototype.filter.call(document.querySelectorAll(q), function (e) { return e.getClientRects().length && (e.textContent || e.tagName === 'CANVAS' || e.querySelector('canvas') || e.matches('.words, .arrow')); }).length; });
  return { bad: Object.keys(bad).map(function (k) { return k + ' ' + bad[k]; }), texts: texts, marks: marks, least: least, leastMark: leastMark, scheme: document.documentElement.getAttribute('data-scheme'), lacking: states.filter(function (q) { return !shown[q]; }) };
})(DHSTATES))
'@
$DhSchemeNames = @('light', 'paper', 'dark', 'midnight', 'forest')
$script:DhContrast = @{ Bad = @(); Lacking = @(); Views = @(); Least = 99.0; LeastMark = 99.0 }
# One view under every scheme, with the states it is to hold.
function Measure-DhView {
    param($DhEdge, [string]$DhView, [string[]]$DhStates)
    $dhExpr = $DhContrastExpr.Replace('DHSTATES', (ConvertTo-Json -InputObject @($DhStates) -Compress))
    $dhTexts = 0
    foreach ($dhN in $DhSchemeNames) {
        Set-DhSelect $DhEdge '#scheme' $dhN
        $dhM = Invoke-DhJs $DhEdge $dhExpr
        if ($dhM.scheme -cne $dhN) { $script:DhContrast.Bad += "$DhView $($dhN): the page shows $($dhM.scheme)" }
        $script:DhContrast.Bad += @($dhM.bad | ForEach-Object { "$DhView $($dhN): $_" })
        if ($dhN -ceq 'light') { $script:DhContrast.Lacking += @($dhM.lacking | ForEach-Object { "$($DhView): $_" }) }
        $script:DhContrast.Least = [Math]::Min($script:DhContrast.Least, [double]$dhM.least)
        $script:DhContrast.LeastMark = [Math]::Min($script:DhContrast.LeastMark, [double]$dhM.leastMark)
        $dhTexts = $dhM.texts
    }
    $script:DhContrast.Views += "$DhView ($dhTexts texts)"
}
# The colours written in a text of the page outside its schemes, each as written.
function Get-DhLooseColours {
    param([string]$DhText)
    $dhLeft = [regex]::Replace($DhText, ':root\[data-scheme="[a-z]+"\] \{[^}]*\}', '')
    $dhOut = @([regex]::Matches($dhLeft, '(?i)#([0-9a-f]{8}|[0-9a-f]{6}|[0-9a-f]{3,4})(?![\w-])|\b(rgba?|hsla?|hwb|lab|lch|oklab|oklch|color)\(') | ForEach-Object { $_.Value })
    $dhOut += @([regex]::Matches($dhLeft, '(?i)\b(color|background|background-color|border[a-z-]*|outline|fill|stroke|box-shadow)\s*:[^;{}]*\b(white|black|red|green|blue|gr[ae]y|silver|yellow|orange|purple|brown|pink|navy|teal|maroon|olive|lime|aqua|cyan|magenta|gold|beige|ivory|linen|tan)\b') | ForEach-Object { $_.Value })
    return $dhOut
}

function Invoke-DhHomeCases {
    param([string]$DhEdgeExe)
    # Short, as 'hn' below is: a new project's transcript has this folder in its path twice, and Windows takes
    # 260 characters. On GitHub's runner, whose temporary folder is longer than most, 'home-home' made 262.
    $script:DhHome = Join-Path $script:DhRoot 'hh'
    New-Item -ItemType Directory -Path $script:DhHome -Force | Out-Null
    $script:DhLastSnap = $null
    Set-DhFile $script:DhReaderModes ''
    $dhFlag = Join-Path $script:DhClaudeDir 'transcripts'
    Set-DhFile $dhFlag 'yes'

    # halpha: a delivered phase, one at the human gate, one that needs it, and a past session on two of them.
    # hbeta and hgamma: one phase each. hnew comes later.
    $dhAlpha = New-DhTalkProject 'halpha'
    Add-DhTalkPhase $dhAlpha 'W1.1' '1'
    Complete-DhPhase $dhAlpha 'W1.1'
    Add-DhTalkPhase $dhAlpha 'W1.2' '2'
    Add-DhTalkPhase $dhAlpha 'W1.3' '3' @('-Needs', 'W1.2')
    [void](Assert-DhK @('set-stage', '-Path', $dhAlpha, '-Phase', 'W1.2', '-Stage', 'awaiting-human'))
    $dhBeta = New-DhTalkProject 'hbeta'
    Add-DhTalkPhase $dhBeta 'W1.1' '1'
    $dhGamma = New-DhTalkProject 'hgamma'
    Add-DhTalkPhase $dhGamma 'W1.1' '1'
    $dhD = [DateTime]::new(2026, 3, 10, 9, 0, 0, [DateTimeKind]::Local)
    Add-DhTranscript $dhAlpha (Get-DhSessionId 90) @(
        (New-DhTurn $dhD $dhAlpha 'default'),
        (New-DhReply $dhD.AddMinutes(1) $dhAlpha @(1000, 0, 0, 0, 1000)),
        (New-DhVerdictCommand $dhD.AddMinutes(2) $dhAlpha 'W1.1' 'ground' 'DONE'),
        (New-DhCommand $dhD.AddMinutes(3) $dhAlpha 'set-stage -Phase W1.2 -Stage grounding' 'W1.2 -> grounding'),
        (New-DhReply $dhD.AddMinutes(4) $dhAlpha @(100, 0, 0, 0, 100)) | ForEach-Object { $_ })

    $dhSettings = Join-Path $script:DhHome '.keel\dashboard\settings.json'
    $dhFolders = Join-Path $script:DhHome '.keel\dashboard\new-project'
    $dhImage = New-DhPicture 'Teal' 'kdhome'
    # What a step hands to the next: a step runs in a scope of its own.
    $dhS = @{ Order = ''; Plain = ''; Perm = ''; Ask = ''; NewA = ''; NewB = '' }
    $dhSrv = Start-DhServer (Get-DhFreePort 47500 47549)
    $script:DhTalkSrv = $dhSrv
    $dhEdge = $null
    $dhBare = $null
    try {
        if ($dhSrv.Key -eq '') { throw "the seventh server printed no address with a key: $(Get-DhServerErr $dhSrv)" }
        $dhEdge = Start-DhEdge $DhEdgeExe 'edge-profile-7' 47550 47599
        Set-DhWindow $dhEdge 1500 900
        $dhRead = Open-DhHomePage $dhEdge $dhSrv 3
        Add-DhRow 'HARNESS-seventh-page-shows-every-fixture' $dhRead "menu rows $(@((Get-DhPage $dhEdge).menu).Count) (wanted 3, each read)"
        if (-not $dhRead) { throw "the seventh page did not show every fixture: $(Get-DhServerErr $dhSrv)" }

        # --- C1: the order.
        Invoke-DhStep @('C1-control-no-order-is-the-tools-own', 'C1-case-keys-move-one-place', 'C1-case-focus-stays-on-the-moved-grip') {
            $dhList = @((Invoke-DhK @('list', '-Json')).Text | ConvertFrom-Json | ForEach-Object { $_.projects } | ForEach-Object { $_.name }) -join ' '
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C1-control-no-order-is-the-tools-own' (($dhH.order -ceq $dhList) -and ($dhList -ceq 'halpha hbeta hgamma')) "the menu [$($dhH.order)], the state tool's list [$dhList]"
            [void](Invoke-DhKeyOn $dhEdge '[data-keep="grip:hgamma"]' 'ArrowUp')
            $dhA = Get-DhHome $dhEdge
            Send-DhKey $dhEdge 'ArrowUp'
            Send-DhKey $dhEdge 'ArrowUp'
            $dhB = Get-DhHome $dhEdge
            Send-DhKey $dhEdge 'ArrowDown'
            Start-Sleep -Seconds 5
            $dhC = Get-DhHome $dhEdge
            $dhSaved = @((Read-DhSettings $dhSettings).order) -join ' '
            Add-DhRow 'C1-case-keys-move-one-place' (($dhA.order -ceq 'halpha hgamma hbeta') -and ($dhB.order -ceq 'hgamma halpha hbeta') -and ($dhC.order -ceq 'halpha hgamma hbeta') -and ($dhSaved -ceq $dhC.order) -and $dhB.note.Contains('1 of 3')) "Up [$($dhA.order)], Up at the top too [$($dhB.order)], Down [$($dhC.order)] after two readings; saved [$dhSaved]; said [$($dhB.note)]"
            Add-DhRow 'C1-case-focus-stays-on-the-moved-grip' ((@($dhA.focus, $dhB.focus, $dhC.focus) -join ' ') -ceq 'grip:hgamma grip:hgamma grip:hgamma') "the focus after each: [$($dhA.focus)], [$($dhB.focus)], [$($dhC.focus)]"
        }
        Invoke-DhStep @('C1-case-dragged-over-a-redraw', 'C1-case-escape-leaves-it') {
            $dhFrom = Get-DhSpot $dhEdge '[data-keep="grip:halpha"]'
            if ($null -eq $dhFrom) { throw 'there is no grip' }
            $dhTo = Invoke-DhJs $dhEdge "(function(){ var r = document.querySelector('#menu li.project[data-project=hbeta]').getBoundingClientRect(); return JSON.stringify(r.bottom - 4); })()"
            Send-DhMouse $dhEdge 'mousePressed' $dhFrom.x $dhFrom.y 1
            Send-DhMouse $dhEdge 'mouseMoved' $dhFrom.x (($dhFrom.y + $dhTo) / 2) 1
            Send-DhMouse $dhEdge 'mouseMoved' $dhFrom.x $dhTo 1
            $dhA = Get-DhHome $dhEdge
            # A change the menu shows, read by the page while the button is down.
            [void](Assert-DhK @('set-waiting', '-Path', $dhGamma, '-Phase', 'W1.1', '-WaitingOn', 'someone', '-ReviewOn', '2020-01-02'))
            $dhTold = Wait-DhUntil { (Get-DhGroup (Get-DhHome $dhEdge) 'hgamma').lines -cne '' } 20 300
            $dhB = Get-DhHome $dhEdge
            Send-DhMouse $dhEdge 'mouseMoved' $dhFrom.x ($dhTo - 1) 1
            Send-DhMouse $dhEdge 'mouseReleased' $dhFrom.x ($dhTo - 1) 0
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).order -ceq 'hgamma hbeta halpha' } 5 100)
            $dhC = Get-DhHome $dhEdge
            Start-Sleep -Seconds 4
            $dhE = Get-DhHome $dhEdge
            Add-DhRow 'C1-case-dragged-over-a-redraw' (($dhA.dragged -ceq 'halpha') -and ($dhA.land -ceq 'after hbeta') -and ($dhA.order -ceq 'halpha hgamma hbeta') -and $dhTold -and ($dhB.dragged -ceq 'halpha') -and ($dhB.land -ceq 'after hbeta') -and $dhB.counts.Contains('hgamma=0') -and ($dhC.order -ceq 'hgamma hbeta halpha') -and ($dhE.order -ceq $dhC.order) -and $dhE.counts.Contains('hgamma=1') -and ($dhE.dragged + $dhE.land -ceq '')) "held: [$($dhA.dragged)] lands [$($dhA.land)], order [$($dhA.order)]; after a change was read: [$($dhB.dragged)] lands [$($dhB.land)], counts [$($dhB.counts)]; let go [$($dhC.order)]; two readings later [$($dhE.order)], counts [$($dhE.counts)]"
            $dhFrom = Get-DhSpot $dhEdge '[data-keep="grip:halpha"]'
            Send-DhMouse $dhEdge 'mousePressed' $dhFrom.x $dhFrom.y 1
            $dhTo = Invoke-DhJs $dhEdge "(function(){ var r = document.querySelector('#menu li.project[data-project=hgamma]').getBoundingClientRect(); return JSON.stringify(r.top + 4); })()"
            Send-DhMouse $dhEdge 'mouseMoved' $dhFrom.x $dhTo 1
            $dhA = Get-DhHome $dhEdge
            Send-DhKey $dhEdge 'Escape'
            Send-DhMouse $dhEdge 'mouseReleased' $dhFrom.x $dhTo 0
            Start-Sleep -Seconds 3
            $dhB = Get-DhHome $dhEdge
            Add-DhRow 'C1-case-escape-leaves-it' (($dhA.land -ceq 'before hgamma') -and ($dhB.order -ceq 'hgamma hbeta halpha') -and ($dhB.land -ceq '')) "before Escape it lands [$($dhA.land)]; after it the order is [$($dhB.order)]"
            $dhS.Order = $dhB.order
        }

        # --- C2: the archive.
        Invoke-DhStep @('C2-case-archived-stands-apart', 'C2-case-its-entries-stay-under-a-label', 'C2-control-no-label-on-the-others', 'C2-case-restored') {
            $dhWas = @{}
            foreach ($dhF in @(Get-ChildItem -LiteralPath $dhAlpha, (Join-Path $script:DhHome '.keel\projects\halpha') -Recurse -File -Force)) { $dhWas[$dhF.FullName] = Get-DhSha ([System.IO.File]::ReadAllBytes($dhF.FullName)) }
            [void](Invoke-DhClick $dhEdge '[data-keep="archive:halpha"]')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).archived -ceq 'halpha' } 5 100)
            [void](Invoke-DhCdp $dhEdge 'Page.reload')
            [void](Wait-DhUntil { ((Get-DhHome $dhEdge).archived -ceq 'halpha') -and ((Get-DhGroup (Get-DhHome $dhEdge) 'halpha').lines -cne '') } 20 200)
            $dhA = Get-DhHome $dhEdge
            [void](Invoke-DhClick $dhEdge '#archived > summary')
            $dhB = Get-DhHome $dhEdge
            Add-DhRow 'C2-case-archived-stands-apart' (($dhA.order -ceq 'hgamma hbeta') -and $dhA.partShown -and -not $dhA.partOpen -and ($dhA.partText -ceq 'Archived (1)') -and $dhB.partOpen) "after a reload the menu is [$($dhA.order)], then [$($dhA.partText)] holding [$($dhA.archived)], open $($dhA.partOpen); a press opens it: $($dhB.partOpen)"
            $dhG = Get-DhGroup $dhA 'halpha'
            Add-DhRow 'C2-case-its-entries-stay-under-a-label' (($dhG.label -ceq 'archived') -and $dhG.lines.Contains('W1.2 is at the human gate')) "halpha on the home list: label [$($dhG.label)], [$($dhG.lines)]"
            $dhO = Get-DhGroup $dhA 'hgamma'
            Add-DhRow 'C2-control-no-label-on-the-others' (($dhO.lines -cne '') -and ($dhO.label -ceq '')) "hgamma on the home list: label [$($dhO.label)], [$($dhO.lines)]"
            [void](Invoke-DhClick $dhEdge '#archived [data-keep="archive:halpha"]')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).archived -ceq '' } 5 100)
            Start-Sleep -Seconds 3
            $dhB = Get-DhHome $dhEdge
            $dhMoved = @($dhWas.Keys | Where-Object { -not [System.IO.File]::Exists($_) -or (Get-DhSha ([System.IO.File]::ReadAllBytes($_))) -cne $dhWas[$_] })
            Add-DhRow 'C2-case-restored' (($dhB.order -ceq $dhS.Order) -and -not $dhB.partShown -and ((Get-DhGroup $dhB 'halpha').label -ceq '') -and ($dhB.focus -ceq 'archive:halpha') -and ($dhMoved.Count -eq 0) -and ($dhWas.Count -gt 5)) "the menu is [$($dhB.order)] again, the part shown $($dhB.partShown), the focus on [$($dhB.focus)]; of halpha's $($dhWas.Count) files changed: $($dhMoved.Count)"
        }

        # --- C3 and C4: a session with no phase, from the project's page.
        Invoke-DhStep @('C3-case-text-outlives-a-redraw', 'C4-case-item-words-are-refused-in-the-box', 'C3-case-box-sends-it-as-typed', 'C3-case-listed-with-its-link') {
            Show-DhProject $dhEdge 'hbeta'
            Send-DhText $dhEdge '#project .starter-box' 'start  Phase w1.1'
            [void](Invoke-DhJs $dhEdge "(function(){ getSelection().collapse(getSelection().anchorNode, 5); window.kdBox = document.querySelector('#project .starter-box'); return JSON.stringify('ok'); })()")
            [void](Assert-DhK @('set-waiting', '-Path', $dhBeta, '-Phase', 'W1.1', '-WaitingOn', 'someone', '-ReviewOn', '2020-01-02'))
            $dhTold = Wait-DhUntil { (Invoke-DhJs $dhEdge "JSON.stringify(document.querySelectorAll('#project-attention li.entry').length)") -gt 0 } 20 300
            $dhH = Get-DhHome $dhEdge
            $dhSame = Invoke-DhJs $dhEdge "JSON.stringify(window.kdBox === document.querySelector('#project .starter-box'))"
            Add-DhRow 'C3-case-text-outlives-a-redraw' ($dhTold -and $dhSame -and ($dhH.plain.text -ceq 'start  Phase w1.1') -and $dhH.plain.focus -and ($dhH.plain.caret -eq 5)) "the page was drawn again: $dhTold; the box holds [$($dhH.plain.text)], has the focus $($dhH.plain.focus), the caret at $($dhH.plain.caret) (wanted 5)"
            $dhN = @(Get-DhRuns).Count
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).plain.error -cne '' } 10 150)
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C4-case-item-words-are-refused-in-the-box' ($dhH.plain.error.Contains('press Start or Continue beside the item') -and ($dhH.plain.text -ceq 'start  Phase w1.1') -and (@(Get-DhRuns).Count -eq $dhN)) "it says [$($dhH.plain.error)]; the box still holds [$($dhH.plain.text)]; started $(@(Get-DhRuns).Count - $dhN)"
            [void](Invoke-DhJs $dhEdge "(function(){ document.querySelector('#project .starter-box').value = ''; return JSON.stringify('ok'); })()")
            Send-DhText $dhEdge '#project .starter-box' 'look at <b>this</b>'
            Send-DhShiftEnter $dhEdge
            Send-DhText $dhEdge '#project .starter-box' 'and that'
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhImage|0") '' '#project .starter-box')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).plain.images -eq 1 } 10 150)
            $dhS.Plain = Start-DhFree $dhEdge '#project' ''
            $dhRun = Get-DhRunOf $dhS.Plain
            $dhFirst = Get-DhFirstOf $dhS.Plain
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C3-case-box-sends-it-as-typed' (($dhFirst -ceq "look at <b>this</b>`nand that +1") -and ($dhRun.Cwd -ieq $dhBeta) -and ($dhH.title -ceq 'Session with no phase') -and ($dhH.plain.text -ceq '') -and ($dhH.plain.images -eq 0) -and $dhH.url.Contains("p=hbeta&s=$($dhS.Plain)")) "it was sent [$dhFirst] in hbeta's folder $($dhRun.Cwd -ieq $dhBeta); the panel's title [$($dhH.title)], the address [$($dhH.url)]; left in the box [$($dhH.plain.text)], images $($dhH.plain.images)"
            Show-DhProject $dhEdge 'hbeta'
            [void](Wait-DhUntil { @((Get-DhHome $dhEdge).plain.list).Count -eq 1 } 10 200)
            $dhL = @((Get-DhHome $dhEdge).plain.list)
            Add-DhRow 'C3-case-listed-with-its-link' (($dhL.Count -eq 1) -and ($dhL[0].id -ceq $dhS.Plain) -and ($dhL[0].status -ceq 'reply') -and ($dhL[0].link -ceq "#p=hbeta&s=$($dhS.Plain)")) "under the box: [$(@($dhL | ForEach-Object { "$($_.id) $($_.status) $($_.link)" }) -join '; ')]"
        }
        Invoke-DhStep @('C3-case-warned-of-the-open-one', 'C3-control-leave-it-starts-none', 'C3-case-start-anyway-starts-one') {
            $dhN = @(Get-DhRuns).Count
            Send-DhText $dhEdge '#project .starter-box' 'perm'
            [void](Invoke-DhClick $dhEdge '#project .starter-go')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).plain.warned -cne '' } 10 150)
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C3-case-warned-of-the-open-one' (($dhH.plain.warned -ceq "$($dhS.Plain)@page") -and $dhH.plain.warnText.Contains('with no phase') -and ($dhH.plain.anyway -ceq 'Start anyway')) "it names [$($dhH.plain.warned)]: [$($dhH.plain.warnText)]"
            [void](Invoke-DhClick $dhEdge '#project .starter .act-leave')
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C3-control-leave-it-starts-none' (($dhH.plain.warned -ceq '') -and ($dhH.plain.text -ceq 'perm') -and $dhH.plain.focus -and (@(Get-DhRuns).Count -eq $dhN)) "after Leave it the box holds [$($dhH.plain.text)] and has the focus $($dhH.plain.focus); started $(@(Get-DhRuns).Count - $dhN)"
            [void](Invoke-DhClick $dhEdge '#project .starter-go')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).plain.warned -cne '' } 10 150)
            $dhS.Perm = Start-DhFree $dhEdge '#project' '' '.starter .act-anyway'
            Show-DhHome $dhEdge
            [void](Wait-DhUntil { (Get-DhGroup (Get-DhHome $dhEdge) 'hbeta').lines.Contains('permission') } 10 200)
            $dhG = Get-DhGroup (Get-DhHome $dhEdge) 'hbeta'
            Add-DhRow 'C3-case-start-anyway-starts-one' (((Get-DhFirstOf $dhS.Perm) -ceq 'perm +0') -and (@(Get-DhRuns).Count -eq $dhN + 1) -and $dhG.lines.Contains('the session with no phase waits for your permission')) "started $(@(Get-DhRuns).Count - $dhN); on the home list [$($dhG.lines)]"
        }

        # --- C7: a new project.
        Invoke-DhStep @('C7-case-button-opens-the-box', 'C7-control-the-home-list-as-before', 'C7-case-new-project-in-its-own-folder', 'C7-case-waiting-one-on-the-home-list', 'C7-case-second-has-another-folder') {
            Show-DhHome $dhEdge
            $dhA = Get-DhHome $dhEdge
            [void](Invoke-DhClick $dhEdge '#new-project > button')
            $dhB = Get-DhHome $dhEdge
            Add-DhRow 'C7-case-button-opens-the-box' (($dhA.home.button -ceq 'New project') -and ($dhA.home.open -ceq 'false') -and -not $dhA.fresh.shown -and ($dhB.home.open -ceq 'true') -and $dhB.fresh.shown -and $dhB.fresh.focus -and $dhB.home.about.StartsWith('Keel plans a piece of work with you')) "before the press the box shows $($dhA.fresh.shown), after it $($dhB.fresh.shown), with the focus $($dhB.fresh.focus) and [$($dhB.home.about)]"
            Add-DhRow 'C7-control-the-home-list-as-before' ($dhA.home.needs -and $dhA.home.list -and ((@($dhA.groups | ForEach-Object { $_.name }) -join ' ') -ceq 'hgamma hbeta halpha')) "with projects the list shows $($dhA.home.list) under its heading $($dhA.home.needs), in the menu's order: [$(@($dhA.groups | ForEach-Object { $_.name }) -join ' ')]"
            $dhN = @(Get-DhRuns).Count
            Send-DhKey $dhEdge 'Enter'
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).fresh.error -cne '' } 5 100)
            $dhEmpty = (Get-DhHome $dhEdge).fresh.error
            $dhS.NewA = Start-DhFree $dhEdge '#new-project' 'sort the shed'
            $dhH = Get-DhHome $dhEdge
            $dhRun = Get-DhRunOf $dhS.NewA
            $dhDir = Join-Path $dhFolders $dhS.NewA
            $dhFirst = Get-DhFirstOf $dhS.NewA
            Add-DhRow 'C7-case-new-project-in-its-own-folder' (($dhEmpty -cne '') -and (@(Get-DhRuns).Count -eq $dhN + 1) -and ($dhRun.Cwd -ieq $dhDir) -and ($dhFirst -ceq 'Start a new keel project. What I want to get done: sort the shed +0') -and ($dhH.url -ceq "#s=$($dhS.NewA)") -and ($dhH.title -ceq 'New project')) "an empty box says [$dhEmpty]; sent [$dhFirst] in a folder of its own $($dhRun.Cwd -ieq $dhDir); the address [$($dhH.url)], the title [$($dhH.title)]"
            Set-DhFile (Join-Path $dhDir 'left-behind.txt') 'planted'
            Send-DhKey $dhEdge 'Escape'
            [void](Wait-DhUntil { ((Get-DhTalk $dhEdge).session -ceq '') -and ((Get-DhGroup (Get-DhHome $dhEdge) 'New project').links -cne '') } 10 200)
            $dhG = Get-DhGroup (Get-DhHome $dhEdge) 'New project'
            [void](Invoke-DhClick $dhEdge '#waiting-new a.session-link')
            $dhOpened = Wait-DhUntil { (Get-DhTalk $dhEdge).talk -ceq $dhS.NewA } 10 150
            Add-DhRow 'C7-case-waiting-one-on-the-home-list' (($dhG.lines -ceq 'the session for a new project waits for your reply') -and ($dhG.links -ceq "#s=$($dhS.NewA)") -and $dhOpened) "on the home list [$($dhG.lines)], its link [$($dhG.links)] opens it: $dhOpened"
            Show-DhHome $dhEdge
            $dhS.NewB = Start-DhFree $dhEdge '#new-project' 'ask nothing'
            $dhDirB = Join-Path $dhFolders $dhS.NewB
            $dhIn = @(Get-ChildItem -LiteralPath $dhDirB -Force | ForEach-Object { $_.Name })
            Add-DhRow 'C7-case-second-has-another-folder' (((Get-DhRunOf $dhS.NewB).Cwd -ieq $dhDirB) -and ($dhS.NewB -cne $dhS.NewA) -and ($dhIn.Count -eq 0) -and [System.IO.File]::Exists((Join-Path $dhDir 'left-behind.txt'))) "the second runs in a folder of its own $((Get-DhRunOf $dhS.NewB).Cwd -ieq $dhDirB), holding [$($dhIn -join ' ')], while the first holds the file left in it: $([System.IO.File]::Exists((Join-Path $dhDir 'left-behind.txt')))"
        }

        # --- a restart, with a project more and a scheme chosen: C1, C5 and C8.
        # A page that offers no scheme fails the row below, and the rows after it still run.
        $dhForest = ''
        try { Set-DhSelect $dhEdge '#scheme' 'forest'; $dhForest = (Get-DhHome $dhEdge).back } catch { }
        [void](New-DhTalkProject 'hnew')
        Stop-DhServer $dhSrv
        $dhGone = Join-Path $dhFolders "$($dhS.NewB)"
        # A session ends with its server, a moment after it.
        if ("$($dhS.NewB)" -cne '' -and -not (Wait-DhUntil { try { [System.IO.Directory]::Delete($dhGone) } catch { }; -not [System.IO.Directory]::Exists($dhGone) } 15 300)) { throw 'the folder of a stopped session could not be deleted' }
        $dhSrv = Start-DhServer $dhSrv.Port
        $script:DhTalkSrv = $dhSrv
        if ($dhSrv.Key -eq '') { throw "the server did not start again: $(Get-DhServerErr $dhSrv)" }
        [void](Open-DhHomePage $dhEdge $dhSrv 4)
        Invoke-DhStep @('C1-case-order-over-a-restart-new-first', 'C8-case-choice-over-reload-and-restart') {
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C1-case-order-over-a-restart-new-first' ($dhH.order -ceq "hnew $($dhS.Order)") "after a restart, with hnew made meanwhile, the menu is [$($dhH.order)]"
            [void](Invoke-DhCdp $dhEdge 'Page.reload')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).order -cne '' } 15 200)
            $dhI = Get-DhHome $dhEdge
            Add-DhRow 'C8-case-choice-over-reload-and-restart' ((@($dhH.scheme, $dhH.chosen, $dhI.scheme, $dhI.chosen) -join ' ') -ceq 'forest forest forest forest' -and ($dhI.back -ceq $dhForest)) "after the restart [$($dhH.scheme)], shown as chosen [$($dhH.chosen)]; after a reload [$($dhI.scheme)] [$($dhI.chosen)], its ground [$($dhI.back)], before [$dhForest]"
        }
        Invoke-DhStep @('C5-case-stopped-ones-say-what-they-did', 'C5-case-folder-gone-says-why', 'C5-case-reopened-from-the-list', 'C5-control-none-in-another-project') {
            [void](Wait-DhUntil { $dhL = @((Get-DhHome $dhEdge).fresh.list); ($dhL.Count -eq 2) -and (@($dhL | Where-Object { $_.reopen -or $_.not -cne '' }).Count -eq 2) } 20 300)
            $dhF = @((Get-DhHome $dhEdge).fresh.list)
            Show-DhProject $dhEdge 'hbeta'
            [void](Wait-DhUntil { @(@((Get-DhHome $dhEdge).plain.list) | Where-Object { $_.reopen }).Count -eq 2 } 20 300)
            $dhP = @((Get-DhHome $dhEdge).plain.list)
            $dhA = Get-DhOne $dhF 'id' $dhS.NewA; $dhB = Get-DhOne $dhF 'id' $dhS.NewB; $dhC = Get-DhOne $dhP 'id' $dhS.Perm; $dhD = Get-DhOne $dhP 'id' $dhS.Plain
            Add-DhRow 'C5-case-stopped-ones-say-what-they-did' (($dhA.said -ceq 'stopped while waiting on you: "echo Start a new keel project. What I want to get done: sort the shed"') -and $dhA.reopen -and ($dhC.said -ceq 'stopped while waiting on you: it asked to use Bash') -and $dhC.reopen -and $dhD.reopen) "the new project's [$($dhA.said)], Reopen $($dhA.reopen); hbeta's [$($dhC.said)] $($dhC.reopen) and [$($dhD.said)] $($dhD.reopen)"
            Add-DhRow 'C5-case-folder-gone-says-why' (-not $dhB.reopen -and $dhB.not.Contains('the folder it ran in is missing')) "the one whose folder was deleted: [$($dhB.not)], Reopen $($dhB.reopen)"
            Show-DhProject $dhEdge 'hgamma'
            $dhG = Get-DhHome $dhEdge
            Add-DhRow 'C5-control-none-in-another-project' ($dhG.plain.there -and (@($dhG.plain.list).Count -eq 0)) "under hgamma's box: $(@($dhG.plain.list).Count)"
            Show-DhHome $dhEdge
            $dhN = @(Get-DhRuns).Count
            [void](Invoke-DhClick $dhEdge "#new-project li[data-session=`"$($dhS.NewA)`"] .act-reopen")
            $dhOn = Wait-DhUntil { $dhT = Get-DhTalk $dhEdge; ($dhT.talk -ceq $dhS.NewA) -and ($dhT.status -ceq 'reply') } 20 200
            Send-DhSay $dhEdge $dhS.NewA 'and the roof'
            $dhRun = Get-DhRunOf $dhS.NewA
            Add-DhRow 'C5-case-reopened-from-the-list' ($dhOn -and ((Get-DhArgOf $dhRun '--resume') -ceq $dhS.NewA) -and ($dhRun.Cwd -ieq (Join-Path $dhFolders $dhS.NewA)) -and (@(Get-DhRuns).Count -eq $dhN + 1) -and (Get-DhSaidList $dhEdge).Contains('sort the shed') -and (Get-DhSaidList $dhEdge).EndsWith('echo and the roof')) "the panel shows it at a reply $dhOn, resumed in its own folder $($dhRun.Cwd -ieq (Join-Path $dhFolders $dhS.NewA)), its conversation going on: $((Get-DhSaidList $dhEdge).EndsWith('echo and the roof'))"
        }

        # --- C8: the schemes.
        Invoke-DhStep @('C8-case-as-this-computer', 'C8-case-no-colour-outside-the-schemes', 'C8-control-a-planted-colour-is-found') {
            Show-DhHome $dhEdge
            $dhSeen = @()
            Set-DhSelect $dhEdge '#scheme' ''
            foreach ($dhWant in @('light', 'dark', 'light')) {
                [void](Invoke-DhCdp $dhEdge 'Emulation.setEmulatedMedia' @{ features = @(@{ name = 'prefers-color-scheme'; value = $dhWant }) })
                [void](Wait-DhUntil { (Get-DhHome $dhEdge).scheme -ceq $dhWant } 3 100)
                $dhSeen += (Get-DhHome $dhEdge).scheme
            }
            Set-DhSelect $dhEdge '#scheme' 'midnight'
            [void](Invoke-DhCdp $dhEdge 'Emulation.setEmulatedMedia' @{ features = @(@{ name = 'prefers-color-scheme'; value = 'light' }) })
            Start-Sleep -Milliseconds 300
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C8-case-as-this-computer' ((($dhSeen -join ' ') -ceq 'light dark light') -and ($dhH.scheme -ceq 'midnight') -and ($dhH.schemes -ceq " $($DhSchemeNames -join ' ')")) "with the browser set light, dark and light: [$($dhSeen -join ' ')]; one that was chosen stays: [$($dhH.scheme)]; offered [$($dhH.schemes)]"
            $dhWeb = Join-Path (Split-Path -Parent (Split-Path -Parent $script:DhServer)) 'web'
            $dhLoose = @(); $dhCss = [System.IO.File]::ReadAllText((Join-Path $dhWeb 'app.css'))
            foreach ($dhF in @('index.html', 'app.css', 'app.js')) { $dhLoose += @(Get-DhLooseColours ([System.IO.File]::ReadAllText((Join-Path $dhWeb $dhF))) | ForEach-Object { "$($dhF): $_" }) }
            # Every name a rule takes is set by every scheme.
            $dhUsed = @([regex]::Matches($dhCss, 'var\((--[a-z-]+)\)') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique | Where-Object { $_ -cne '--top' })
            $dhSets = @([regex]::Matches($dhCss, ':root\[data-scheme="([a-z]+)"\] \{([^}]*)\}'))
            $dhUnset = @(foreach ($dhB in $dhSets) { foreach ($dhU in $dhUsed) { if (-not $dhB.Groups[2].Value.Contains("$($dhU):")) { "$($dhB.Groups[1].Value) lacks $dhU" } } })
            Add-DhRow 'C8-case-no-colour-outside-the-schemes' (($dhLoose.Count -eq 0) -and ($dhSets.Count -eq 5) -and ($dhUsed.Count -gt 10) -and ($dhUnset.Count -eq 0)) "colours outside the $($dhSets.Count) schemes: [$($dhLoose -join '; ')]; of the $($dhUsed.Count) names used, not set: [$($dhUnset -join '; ')]"
            $dhPlanted = @(Get-DhLooseColours ($dhCss + "`n.x { color: #1a2b3c; }")) + @(Get-DhLooseColours ($dhCss + "`n.x { border: 1px solid red; }")) + @(Get-DhLooseColours ($dhCss + "`n.x { background: rgba(0, 0, 0, 0.2); }"))
            Add-DhRow 'C8-control-a-planted-colour-is-found' ($dhPlanted.Count -eq 3 + 3 * @(Get-DhLooseColours $dhCss).Count) "planted three ways: [$($dhPlanted -join '; ')]"
        }
        Invoke-DhStep @('C8-case-contrast-in-every-scheme', 'C8-case-every-state-was-on-the-page', 'C8-control-text-as-its-ground-fails') {
            # The project page: a block chosen and its card lit, then the card chosen and its blocks lit; a stopped
            # session's text, a button that is off, an image under the box, and the warning of an open project.
            Show-DhProject $dhEdge 'hbeta'
            [void](Wait-DhUntil { @(@((Get-DhHome $dhEdge).plain.list) | Where-Object { $_.reopen }).Count -eq 2 } 20 300)
            $dhS.Ask = Start-DhFree $dhEdge '#project' 'ask'
            [void](Invoke-DhClick $dhEdge '#session-body .question input')
            Measure-DhView $dhEdge 'a question' @('.msg.ask[data-waits]', '.question legend', '.own-words', '.msg.sent', '.talk-cache', '.talk-status[data-status="question"]', '#project-attention .entry')
            Show-DhProject $dhEdge 'hbeta'
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhImage|0") '' '#project .starter-box')
            [void](Assert-DhK @('clear-waiting', '-Path', $dhBeta, '-Phase', 'W1.1'))
            [void](Wait-DhUntil { Invoke-DhJs $dhEdge "JSON.stringify(!!document.querySelector('#project .act[data-place=`"next`"] .act-start'))" } 20 300)
            Send-DhText $dhEdge '#project .starter-box' 'once more'
            [void](Invoke-DhClick $dhEdge '#project .starter-go')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).plain.warned -cne '' } 10 150)
            [void](Invoke-DhClick $dhEdge '#project .act[data-place="next"] .act-start')
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).warned).Count -ge 2 } 10 150)
            [void](Invoke-DhJs $dhEdge "(function(){ document.getElementById('refresh').disabled = true; return JSON.stringify('off'); })()")
            Measure-DhView $dhEdge 'a project with a warning' @('.starter .act-open', '.act .act-open', '.starter .talk-image canvas', '.act-stopped', '#refresh:disabled', '.starter-keys')
            [void](Invoke-DhClick $dhEdge "#project li[data-session=`"$($dhS.Perm)`"] .act-reopen")
            [void](Wait-DhUntil { $dhT = Get-DhTalk $dhEdge; @($dhT.warned).Count -ge 3 } 10 150)
            [void](Invoke-DhClick $dhEdge "#project li[data-session=`"$($dhS.Perm)`"] .act-anyway")
            [void](Wait-DhUntil { $dhT = Get-DhTalk $dhEdge; ($dhT.talk -ceq $dhS.Perm) -and ($dhT.status -ceq 'reply') } 20 200)
            Send-DhSay $dhEdge $dhS.Perm 'tool'
            Send-DhSay $dhEdge $dhS.Perm 'perm' 'permission'
            [void](Send-DhPasteFiles $dhEdge @("image/png|$dhImage|0"))
            Measure-DhView $dhEdge 'a permission' @('.msg.ask[data-waits]', '.ask-allow', '.ask-words', '.ask-note', '.msg.tool', '.talk-foot .talk-image canvas', '.talk-status[data-status="permission"]')
            [void](Invoke-DhClick $dhEdge '.talk-end')
            [void](Wait-DhStatus $dhS.Perm 'ended')
            [void](Wait-DhUntil { (Get-DhStop $dhEdge).again.reopen } 15 200)
            Measure-DhView $dhEdge 'an ended session' @('.talk-box[aria-disabled="true"]', '.talk-send:disabled', '.talk-reopen')

            Show-DhProject $dhEdge 'halpha'
            [void](Wait-DhUntil { (Invoke-DhJs $dhEdge "JSON.stringify(document.querySelectorAll('#list li.card').length)") -gt 0 } 90 500)
            Open-DhTree $dhEdge
            [void](Invoke-DhClick $dhEdge '#lanes .block[data-phase="W1.1"] button.choose')
            Measure-DhView $dhEdge 'a chosen block' @('.block[data-chosen]', '.card[data-lit]', '.block[data-finished="1"]', '.dot', '.gate[data-verdict=""]', '.gate[data-verdict="DONE"]', '.arrow', '.phase[data-progress="done"]', '.phase[data-progress="under-way"]', '.mark-next', '.reason')
            [void](Invoke-DhClick $dhEdge '#list li.card button.choose')
            Measure-DhView $dhEdge 'a chosen card' @('.card[data-chosen]', '.block[data-lit]', '.block[data-lit][data-finished="1"]')
            Set-DhRoute $dhEdge '#p=halpha&ph=W1.1'
            [void](Wait-DhUntil { (Get-DhProj $dhEdge).panel.phase -ceq 'W1.1' } 20 200)
            [void](Wait-DhUntil { Invoke-DhJs $dhEdge "JSON.stringify(!!document.querySelector('#panel-plan[data-exists] , #panel-plan .none') && !!document.querySelector('#panel-plan').textContent)" } 20 200)
            Measure-DhView $dhEdge 'a phase in the panel' @('#panel-prompt[data-exists="0"]', '#panel-plan[data-exists="1"]', '#panel-link')

            # The settings file broken: the bar says so, and a move, a start of an item and one of a new project are refused.
            Show-DhHome $dhEdge
            [void](Invoke-DhClick $dhEdge '[data-keep="archive:hgamma"]')
            [void](Wait-DhUntil { (Read-DhSettings $dhSettings).archived -ccontains 'hgamma' } 5 100)
            if (-not (Get-DhHome $dhEdge).partOpen) { [void](Invoke-DhClick $dhEdge '#archived > summary') }
            Set-DhFile $dhSettings '{ "order": 7 }'
            [void](Invoke-DhKeyOn $dhEdge '[data-keep="grip:halpha"]' 'ArrowUp')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).noteBad } 10 100)
            $dhRefused = (Get-DhHome $dhEdge).note
            if (-not (Get-DhHome $dhEdge).fresh.shown) { [void](Invoke-DhClick $dhEdge '#new-project > button') }
            Send-DhText $dhEdge '#new-project .starter-box' 'paint the fence'
            Set-DhSelect $dhEdge '#choices select[data-choice="mode"]' 'plan'
            # Its choice is refused too, and what the bar then says moves what is below it.
            [void](Wait-DhUntil { Invoke-DhJs $dhEdge "JSON.stringify(!!document.querySelector('.choices-note.bad'))" } 10 150)
            [void](Invoke-DhClick $dhEdge '#new-project .starter-go')
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).fresh.error -cne '' } 10 150)
            Measure-DhView $dhEdge 'the home page refusing' @('.menu-note.bad', '.starter-error', '.choices-note.bad', '.starter-about', '#home .act-start', '.mark-archived', '.entry.human', '.grip', '.menu-act', '#waiting-new .entry')
            # Archived is a choice in the file that cannot be read, so its part is measured with a file that can.
            Set-DhFile $dhSettings '{ "archived": ["halpha"], "order": [] }'
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).archived -ceq 'halpha' } 10 200)
            if (-not (Get-DhHome $dhEdge).partOpen) { [void](Invoke-DhClick $dhEdge '#archived > summary') }
            Measure-DhView $dhEdge 'the archived part' @('#archived > summary', '#archived .menu-act', '#archived .name', '#home .mark-archived')
            $script:DhContrast.Lacking = @($script:DhContrast.Lacking | Where-Object { $_ -cne 'the home page refusing: .mark-archived' })
            Set-DhFile $dhSettings '{ "order": 7 }'
            [void](Wait-DhUntil { (Get-DhHome $dhEdge).archived -ceq '' } 10 200)
            [void](Invoke-DhClick $dhEdge '#home .act-start')
            [void](Wait-DhUntil { @((Get-DhTalk $dhEdge).refused).Count -gt 0 } 10 150)
            Measure-DhView $dhEdge 'a refused start' @('.act .act-error')
            Add-DhRow 'C8-case-contrast-in-every-scheme' (($script:DhContrast.Bad.Count -eq 0) -and ($script:DhContrast.Views.Count -eq 10)) "$($script:DhContrast.Views -join ', '); the least text $($script:DhContrast.Least.ToString('0.00')) to 1 (4.5 wanted), the least mark $($script:DhContrast.LeastMark.ToString('0.00')) (3 wanted); under it: [$(@($script:DhContrast.Bad | Select-Object -First 12) -join '; ')] $($script:DhContrast.Bad.Count)"
            Add-DhRow 'C8-case-every-state-was-on-the-page' (($script:DhContrast.Lacking.Count -eq 0) -and $dhRefused.StartsWith('It was not changed: ')) "not on the page when measured: [$($script:DhContrast.Lacking -join '; ')]; the refused move says [$dhRefused]"
            $dhExpr = $DhContrastExpr.Replace('DHSTATES', '[]')
            [void](Invoke-DhJs $dhEdge "(function(){ var n = document.createElement('p'); n.id = 'kdplant'; n.textContent = 'planted'; n.style.color = getComputedStyle(document.body).backgroundColor; document.getElementById('home').appendChild(n); return JSON.stringify('ok'); })()")
            $dhBadOnes = @((Invoke-DhJs $dhEdge $dhExpr).bad)
            [void](Invoke-DhJs $dhEdge "(function(){ document.getElementById('kdplant').remove(); return JSON.stringify('ok'); })()")
            Add-DhRow 'C8-control-text-as-its-ground-fails' (($dhBadOnes.Count -eq 1) -and $dhBadOnes[0].StartsWith('P#kdplant text 1.00')) "with a text in the colour of its ground: [$($dhBadOnes -join '; ')]"
        }
        Stop-DhServer $script:DhTalkSrv

        # --- C7: with no project.
        Invoke-DhStep @('C7-case-with-no-project-only-the-box', 'C7-case-first-project-from-there') {
            $script:DhHome = Join-Path $script:DhRoot 'hn'
            New-Item -ItemType Directory -Path $script:DhHome -Force | Out-Null
            $dhBare = Start-DhServer (Get-DhFreePort 47500 47549)
            $script:DhTalkSrv = $dhBare
            [void](Invoke-DhCdp $dhEdge 'Page.navigate' @{ url = $dhBare.Url })
            [void](Wait-DhUntil { $dhH = Get-DhHome $dhEdge; $dhH.fresh.shown -and -not $dhH.home.needs -and ((Get-DhTalk $dhEdge).bar.state -ceq 'read') } 60 300)
            $dhH = Get-DhHome $dhEdge
            $dhText = @($dhH.home.text -split "\r?\n" | Where-Object { $_.Trim() -ne '' })
            Add-DhRow 'C7-case-with-no-project-only-the-box' ($dhH.fresh.shown -and -not $dhH.home.needs -and -not $dhH.home.list -and ($dhH.order -ceq '') -and ($dhText.Count -eq 4) -and ($dhText[0] -ceq 'New project') -and $dhText[1].StartsWith('Keel plans a piece of work with you') -and $dhText[2].StartsWith('Start')) "the home page holds [$($dhText -join ' | ')]; its list shows $($dhH.home.list)"
            $dhId = Start-DhFree $dhEdge '#new-project' 'the first one'
            $dhIn = Join-Path $script:DhHome ".keel\dashboard\new-project\$dhId"
            Show-DhHome $dhEdge
            [void](Wait-DhUntil { (Get-DhGroup (Get-DhHome $dhEdge) 'New project').links -cne '' } 10 200)
            $dhH = Get-DhHome $dhEdge
            Add-DhRow 'C7-case-first-project-from-there' (((Get-DhRunOf $dhId).Cwd -ieq $dhIn) -and $dhH.home.list -and ((Get-DhGroup $dhH 'New project').links -ceq "#s=$dhId")) "it runs in a folder of its own $((Get-DhRunOf $dhId).Cwd -ieq $dhIn), and the home list, shown $($dhH.home.list), links to it"
        }
    }
    finally {
        Stop-DhServer $script:DhTalkSrv
        Stop-DhEdge $dhEdge
        Remove-Item -LiteralPath $dhFlag -Force -ErrorAction SilentlyContinue
    }
}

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

    if ($Only -eq 'talk') { Invoke-DhTalkCases -DhMarker '<b id="dashprobe">x</b>' -DhEdgeExe $dhEdgeExe; return }
    if ($Only -eq 'stop') { Invoke-DhStopCases -DhMarker '<b id="dashprobe">x</b>' -DhEdgeExe $dhEdgeExe; return }
    if ($Only -eq 'home') { Invoke-DhHomeCases -DhEdgeExe $dhEdgeExe; return }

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

    # The fifth session: sessions started and worked from the page.
    if ($Only -eq '') { Invoke-DhTalkCases -DhMarker $dhMarker -DhEdgeExe $dhEdgeExe }

    # The sixth session: images in a reply, and sessions after their server stopped.
    if ($Only -eq '') { Invoke-DhStopCases -DhMarker $dhMarker -DhEdgeExe $dhEdgeExe }

    # The seventh session: the order, the archive, sessions with no phase, a new project and the schemes.
    if ($Only -eq '') { Invoke-DhHomeCases -DhEdgeExe $dhEdgeExe }

    # C12 over the first four sessions: every window from the first fixtures to the end.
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

# The stand-in for claude.exe: the one of scripts/test-dashboard-runner.ps1, whose source is read from
# that file and compiled here, given as -Claude to every server that has the parameter. It leaves the
# files of each run in 'runs' beside it.
$script:DhClaudeDir = Join-Path $script:DhRoot 'stand-in-claude'
$script:DhClaude = Join-Path $script:DhClaudeDir 'claude.exe'
$script:DhTakesClaude = [System.IO.File]::ReadAllText($DhServer) -match '(?m)^\s*\[string\]\$Claude\b'
$script:DhStarted = 0
$script:DhStartedWith = 0
$script:DhOtherClaude = @()
function Get-DhRunnerValue {
    param($DhTree, [string]$DhName)
    $dhHit = @($DhTree.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.AssignmentStatementAst] -and $_.Left.Extent.Text -ceq ('$' + $DhName) })
    if ($dhHit.Count -ne 1) { throw "scripts/test-dashboard-runner.ps1 no longer sets `$$DhName once at its top" }
    return [string]$dhHit[0].Right.Expression.Value
}
function New-DhClaudeStandIn {
    $dhErrors = $null
    $dhTree = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'test-dashboard-runner.ps1'), [ref]$null, [ref]$dhErrors)
    New-Item -ItemType Directory -Path $script:DhClaudeDir -Force | Out-Null
    Add-Type -TypeDefinition (Get-DhRunnerValue $dhTree 'DrStandInSource') -ReferencedAssemblies 'System.Web.Extensions' -OutputAssembly $script:DhClaude -OutputType ConsoleApplication
    $script:DhModelsA = Get-DhRunnerValue $dhTree 'DrModelsA'
    $script:DhModelsB = Get-DhRunnerValue $dhTree 'DrModelsB'
    Set-DhFile (Join-Path $script:DhClaudeDir 'models.json') $script:DhModelsA
}

# The runs of the stand-in: the arguments, folder and input of each, oldest first.
function Get-DhRuns {
    foreach ($dhF in @(Get-ChildItem -LiteralPath (Join-Path $script:DhClaudeDir 'runs') -Filter '*.args' -ErrorAction SilentlyContinue | Sort-Object Name)) {
        $dhText = @{}
        foreach ($dhX in @('args', 'cwd', 'in')) {
            $dhPart = $dhF.FullName -replace '\.args$', ('.' + $dhX)
            $dhText[$dhX] = ''
            if ([System.IO.File]::Exists($dhPart)) {
                $dhS = New-Object System.IO.FileStream($dhPart, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
                $dhR = New-Object System.IO.StreamReader($dhS, (New-Object System.Text.UTF8Encoding($false)))
                try { $dhText[$dhX] = $dhR.ReadToEnd() } finally { $dhR.Close() }
            }
        }
        [pscustomobject]@{ Pid = [int](($dhF.BaseName -split '-')[-1]); Args = @($dhText.args -split "`r?`n" | Where-Object { $_ -ne '' }); Cwd = $dhText.cwd; In = $dhText.in }
    }
}

$DhFailed = 0
$DhAbort = ''
try {
    try {
        New-DhClaudeStandIn
        Invoke-DhCases
        $DhStandRuns = @(Get-DhRuns).Count
        Add-DhRow 'HARNESS-servers-given-the-stand-in' ((-not $script:DhTakesClaude) -or (($script:DhStartedWith -eq $script:DhStarted) -and ($DhStandRuns -gt 0))) "the server under test has -Claude: $($script:DhTakesClaude); servers started $($script:DhStarted), with the stand-in $($script:DhStartedWith); runs of the stand-in $DhStandRuns"
        Add-DhRow 'HARNESS-no-other-claude-started' (@($script:DhOtherClaude).Count -eq 0) "claude.exe other than the stand-in under a server when it was stopped: $(@($script:DhOtherClaude).Count)"
    }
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
