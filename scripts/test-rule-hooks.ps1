<#
    test-rule-hooks.ps1 - the suite for the two rule hooks wired in .claude/settings.json:
    scripts/keel-rule-hints.ps1 (twelve rules, each added to the session's context when its
    pattern appears) and scripts/keel-script-rules.ps1 (the script rules file, handed to an
    agent once per session when it writes a .ps1 outside this repo).

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-rule-hooks.ps1
      ... -List           print every row, passing ones included
      ... -BaseRef <rev>  the release the base rows compare against (default v0.96.0, the last
                          release before these hooks). Its hooks must add none of the rules.

    Exit 0 = every row behaved. Exit 1 = at least one did not. check-suite-docs.ps1 -Strict runs
    it and parses the summary line printed last.

    PAYLOADS GO THROUGH settings.json, NOT TO A SCRIPT BY NAME. For each payload the suite reads
    the copy's .claude/settings.json, picks every PreToolUse entry whose matcher matches the
    tool (anchored and case-sensitive, as Claude Code matches it), and runs each entry's script
    with the JSON piped in. So a hook that is not wired for a tool fails its rows, exactly as it
    would fail a session.

    FOUR COPIES, all under one scratch folder inside %TEMP%, deleted at the end:
      wt     this working tree's scripts/ and .claude/settings.json, no rules file
      rules  wt plus a 9,000-character fixture .claude/rules/powershell-scripts.md
      big    wt plus a 12,000-character fixture whose first line holds non-ASCII characters
      base   git archive of -BaseRef, unpacked with the Windows tar (Git's own tar reads the
             drive letter in a path as a remote host)
    USERPROFILE is pointed into the scratch folder for every hook the suite starts, so the
    markers the script-rules hook writes never touch the real keel home.

    ROWS.
      guard    for each rule: a case (the rule's text is added), a control that changes only
               the trigger (the hints hook adds nothing at all), and a base row (the case sent
               through the base release adds no context from any hook)
      edit     an Edit or MultiEdit is judged by the file it leaves, and a rule fires only when
               the edit adds a part of its pattern
      deliver  the script rules arrive once per agent in a session, for a .ps1 outside the copy
               only, never above 10,000 characters, with non-ASCII text intact
      harness  which hooks each copy wires, where the markers land, and a mutated copy of the
               hints hook that must lose a rule
    Every row also asserts no hook refused: no exit 2, no permissionDecision, no decision and no
    continue field in any hook's output.

    REPORT lines give timings and are not scored.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [string]$BaseRef = 'v0.96.0',
    [switch]$List
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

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

$RepoRoot   = Split-Path -Parent $PSScriptRoot
$TempRoot   = [System.IO.Path]::GetFullPath($env:TEMP).TrimEnd('\')
$Scratch    = Join-Path $TempRoot ('keel-rule-hooks-' + [guid]::NewGuid().ToString('N').Substring(0, 12))
$FakeHome   = Join-Path $Scratch 'home'
$Outside    = Join-Path $Scratch 'outside'
$WtRoot     = Join-Path $Scratch 'wt'
$RulesRoot  = Join-Path $Scratch 'rules'
$BigRoot    = Join-Path $Scratch 'big'
$BaseRoot   = Join-Path $Scratch 'base'
$MutRoot    = Join-Path $Scratch 'mut'
$HintsName  = 'keel-rule-hints.ps1'
$RulesName  = 'keel-script-rules.ps1'
$GateName   = 'keel-plugins-gate.ps1'
$ContextCap = 10000

if (-not ([System.IO.Path]::GetFullPath($FakeHome)).StartsWith($TempRoot + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to run: the scratch home $FakeHome does not resolve inside $TempRoot."
}

$script:Rows = New-Object System.Collections.ArrayList
$script:AllHints = New-Object System.Collections.ArrayList
$script:Failures = 0
function Add-Row {
    param([string]$Label, [bool]$Ok, [string]$Why = '')
    [void]$script:Rows.Add($Label)
    if ($Ok) {
        if ($List) { Write-Output ("PASS {0}" -f $Label) }
    }
    else {
        $script:Failures++
        Write-Output ("FAIL {0}: {1}" -f $Label, $Why)
    }
}

# --- copies ---------------------------------------------------------------------------------

function New-Copy {
    param([string]$Root)
    New-Item -ItemType Directory -Path (Join-Path $Root 'scripts') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $Root '.claude') -Force | Out-Null
    foreach ($f in @(Get-ChildItem -LiteralPath (Join-Path $RepoRoot 'scripts') -Filter '*.ps1' -File)) {
        Copy-Item -LiteralPath $f.FullName -Destination (Join-Path $Root 'scripts') -Force
    }
    Copy-Item -LiteralPath (Join-Path $RepoRoot '.claude\settings.json') -Destination (Join-Path $Root '.claude\settings.json') -Force
}

function Set-Fixture {
    param([string]$Root, [string]$Text)
    $dir = Join-Path $Root '.claude\rules'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $dir 'powershell-scripts.md'), $Text, (New-Object System.Text.UTF8Encoding($false)))
}

function Write-CrlfFile {
    param([string]$Path, [string]$Text)
    $crlf = ($Text -replace "`r`n", "`n") -replace "`n", "`r`n"
    [System.IO.File]::WriteAllText($Path, $crlf, (New-Object System.Text.UTF8Encoding($false)))
}

# --- sending a payload the way Claude Code does ------------------------------------------------

$script:SettingsCache = @{}
function Get-HookScripts {
    param([string]$Root, [string]$Tool)
    if (-not $script:SettingsCache.ContainsKey($Root)) {
        $script:SettingsCache[$Root] = Get-Content -LiteralPath (Join-Path $Root '.claude\settings.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    }
    $settings = $script:SettingsCache[$Root]
    $found = @()
    if (-not ($settings.PSObject.Properties['hooks'] -and $settings.hooks.PSObject.Properties['PreToolUse'])) { return $found }
    foreach ($entry in @($settings.hooks.PreToolUse)) {
        $matcher = '*'
        if ($entry.PSObject.Properties['matcher']) { $matcher = [string]$entry.matcher }
        $hit = ($matcher -eq '*' -or [string]::IsNullOrWhiteSpace($matcher) -or ($Tool -cmatch ('^(?:' + $matcher + ')$')))
        if (-not $hit) { continue }
        foreach ($h in @($entry.hooks)) {
            if (-not $h.PSObject.Properties['command']) { continue }
            $m = [regex]::Match([string]$h.command, '-File\s+"([^"]+)"')
            if (-not $m.Success) { continue }
            $path = $m.Groups[1].Value.Replace('${CLAUDE_PROJECT_DIR}', $Root).Replace('/', '\')
            $found += $path
        }
    }
    return $found
}

function ConvertTo-PayloadJson {
    param([string]$Tool, [hashtable]$ToolInput, [string]$Session, [string]$Agent)
    $payload = [ordered]@{
        session_id      = $Session
        hook_event_name = 'PreToolUse'
        cwd             = $Outside
        tool_name       = $Tool
        tool_input      = $ToolInput
    }
    if (-not [string]::IsNullOrEmpty($Agent)) { $payload['agent_id'] = $Agent }
    return ([pscustomobject]$payload | ConvertTo-Json -Depth 8 -Compress)
}

function Invoke-Hooks {
    param([string]$Root, [string]$Tool, [hashtable]$ToolInput, [string]$Session = 'suite-session', [string]$Agent = 'suite-agent')
    $json = ConvertTo-PayloadJson -Tool $Tool -ToolInput $ToolInput -Session $Session -Agent $Agent
    $results = @()
    foreach ($hookPath in @(Get-HookScripts -Root $Root -Tool $Tool)) {
        $prior = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $out = @($json | & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $hookPath 2>$null)
            $code = $LASTEXITCODE
        }
        finally { $ErrorActionPreference = $prior }
        $stdout = (@($out) -join "`n").Trim()
        $parsed = $null
        if ($stdout.Length -gt 0) { try { $parsed = $stdout | ConvertFrom-Json } catch { $parsed = $null } }
        $ctx = ''
        $refuses = ($code -eq 2)
        if ($null -ne $parsed) {
            if ($parsed.PSObject.Properties['decision'] -or $parsed.PSObject.Properties['continue']) { $refuses = $true }
            if ($parsed.PSObject.Properties['hookSpecificOutput']) {
                $hso = $parsed.hookSpecificOutput
                if ($hso.PSObject.Properties['permissionDecision']) { $refuses = $true }
                if ($hso.PSObject.Properties['additionalContext']) { $ctx = [string]$hso.additionalContext }
            }
        }
        $results += [pscustomobject]@{ Script = (Split-Path -Leaf $hookPath); Exit = $code; Stdout = $stdout; Context = $ctx; Refuses = $refuses }
    }
    return $results
}

function Get-Context {
    param([object[]]$Results, [string]$Name)
    $parts = @()
    foreach ($r in $Results) { if ($Name -eq '' -or $r.Script -eq $Name) { if ($r.Context) { $parts += $r.Context } } }
    return ($parts -join "`n")
}

function Get-RefusalNote {
    param([object[]]$Results)
    $bad = @($Results | Where-Object { $_.Refuses } | ForEach-Object { "$($_.Script) exit $($_.Exit)" })
    return ($bad -join ', ')
}

# --- the guard rows ---------------------------------------------------------------------------

function Test-Guard {
    param([string]$Rule, [string]$Tool, [hashtable]$CaseInput, [hashtable]$ControlInput, [string[]]$Fragments)
    $case = @(Invoke-Hooks -Root $WtRoot -Tool $Tool -ToolInput $CaseInput)
    $ctx = Get-Context -Results $case -Name $HintsName
    $missing = @($Fragments | Where-Object { -not $ctx.Contains($_) })
    $refusal = Get-RefusalNote $case
    Add-Row "guard-$Rule-case" ($missing.Count -eq 0 -and $refusal -eq '') ("missing [" + ($missing -join '] [') + "] refusals [$refusal] context: $ctx")

    if ($null -ne $ControlInput) {
        $ctl = @(Invoke-Hooks -Root $WtRoot -Tool $Tool -ToolInput $ControlInput)
        $cctx = Get-Context -Results $ctl -Name $HintsName
        $crefusal = Get-RefusalNote $ctl
        Add-Row "guard-$Rule-control" ($cctx -eq '' -and $crefusal -eq '') ("refusals [$crefusal] context: $cctx")
    }

    $base = @(Invoke-Hooks -Root $BaseRoot -Tool $Tool -ToolInput $CaseInput)
    $bctx = Get-Context -Results $base -Name ''
    $brefusal = Get-RefusalNote $base
    Add-Row "guard-$Rule-base" ($bctx -eq '' -and $brefusal -eq '' -and $base.Count -gt 0) ("hooks run $($base.Count), refusals [$brefusal] context: $bctx")
    [void]$script:AllHints.Add($ctx)
}

function New-WriteInput {
    param([string]$Name, [string]$Content)
    return @{ file_path = (Join-Path $Outside ($Name + '.ps1')); content = $Content }
}

$script:PriorProfile = $env:USERPROFILE
$script:PriorEncoding = $null
try {
    try { $script:PriorEncoding = [Console]::OutputEncoding; [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { $script:PriorEncoding = $null }

    New-Item -ItemType Directory -Path $FakeHome -Force | Out-Null
    New-Item -ItemType Directory -Path $Outside -Force | Out-Null
    New-Copy -Root $WtRoot
    New-Copy -Root $RulesRoot
    New-Copy -Root $BigRoot
    New-Copy -Root $MutRoot

    $fixtureMark = 'FIXTURE-SCRIPT-RULES-' + [guid]::NewGuid().ToString('N')
    $fixture = New-Object System.Text.StringBuilder
    [void]$fixture.Append("# Fixture script rules`n`n" + $fixtureMark + "`n")
    while ($fixture.Length -lt 9000) { [void]$fixture.Append('- A fixture rule line that stands for one rule of the real file.' + "`n") }
    $fixtureText = $fixture.ToString().Substring(0, 9000)
    Set-Fixture -Root $RulesRoot -Text $fixtureText

    $wide = 'Rules fixture ' + [string][char]0x00E9 + ' and ' + [string][char]0x2192 + "`n"
    $big = New-Object System.Text.StringBuilder
    [void]$big.Append($wide)
    while ($big.Length -lt 12000) { [void]$big.Append('- A long fixture line, so the whole text passes the cap on added context.' + "`n") }
    Set-Fixture -Root $BigRoot -Text ($big.ToString().Substring(0, 12000))

    # The base release, as git holds it.
    $tarPath = Join-Path $Scratch 'base.tar'
    New-Item -ItemType Directory -Path $BaseRoot -Force | Out-Null
    $prior = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & git -C $RepoRoot archive --format=tar -o $tarPath $BaseRef scripts .claude/settings.json 2>$null
    $archiveCode = $LASTEXITCODE
    $ErrorActionPreference = $prior
    if ($archiveCode -ne 0) { throw "git archive of $BaseRef failed with exit $archiveCode. Is the tag present? (git fetch --tags)" }
    & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $tarPath -C $BaseRoot
    if ($LASTEXITCODE -ne 0) { throw "tar could not unpack the archive of $BaseRef (exit $LASTEXITCODE)." }

    # With the user folder moved, a child's module analysis cache goes to this file in the scratch root.
    $env:PSModuleAnalysisCachePath = Join-Path $Scratch 'ModuleAnalysisCache'
    Initialize-ScratchModuleCache
    $env:USERPROFILE = $FakeHome

    # --- harness: what each copy wires ---------------------------------------------------------
    $wtWrite = @(Get-HookScripts -Root $WtRoot -Tool 'Write' | ForEach-Object { Split-Path -Leaf $_ }) -join ','
    $wtBash  = @(Get-HookScripts -Root $WtRoot -Tool 'Bash' | ForEach-Object { Split-Path -Leaf $_ }) -join ','
    $baseWrite = @(Get-HookScripts -Root $BaseRoot -Tool 'Write' | ForEach-Object { Split-Path -Leaf $_ }) -join ','
    $baseBash  = @(Get-HookScripts -Root $BaseRoot -Tool 'Bash' | ForEach-Object { Split-Path -Leaf $_ }) -join ','
    Add-Row 'harness-wt-wires-write' ($wtWrite -eq "$GateName,$HintsName,$RulesName") "Write selects: $wtWrite"
    Add-Row 'harness-wt-wires-bash' ($wtBash -eq "$GateName,$HintsName") "Bash selects: $wtBash"
    Add-Row 'harness-base-wires-gate-only' ($baseWrite -eq $GateName -and $baseBash -eq $GateName) "Write selects: $baseWrite; Bash selects: $baseBash"

    # --- guard rows ----------------------------------------------------------------------------
    $q = [string][char]39
    $script:AllHints.Clear()

    Test-Guard -Rule 'return-and-output' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g1' "function Test-Thing { 'checking'; return `$false }") `
        -ControlInput (New-WriteInput 'g1c' "function Test-Thing { `$script:Message = 'checking'; return `$false }") `
        -Fragments @('A function returns everything it emits', 'set a script-scope flag instead')
    Test-Guard -Rule 'return-and-output-bare-variable' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g1b' "function Get-Value { `$result; return `$true }") -ControlInput $null `
        -Fragments @('A function returns everything it emits')
    Test-Guard -Rule 'return-and-output-write-output' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g1w' "function Get-Value { Write-Output 'x'; return `$true }") -ControlInput $null `
        -Fragments @('A function returns everything it emits')
    Test-Guard -Rule 'return-and-output-inside-an-if' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g1i' "function Get-Value { if (`$x) { 'yes' }; return `$true }") -ControlInput $null `
        -Fragments @('A function returns everything it emits')

    # Near misses: an expression inside $(...), @(...) or an assignment's @(...) is not a line
    # the function prints, so a function whose only such line is one of these prints nothing.
    $nearMisses = @(
        @('subexpression-in-the-return', "function Get-Label { return `"Name: `$(`$o.Name)`" }"),
        @('array-expression-in-the-return', "function Get-All { return @(`$items) }"),
        @('array-expression-in-an-assignment', "function Get-Pair { `$y = @(`$a, `$b); return `$y }"),
        @('if-assigned-to-a-variable', "function Get-Mark { `$r = if (`$x) { 'a' } else { 'b' }; return `$r }"),
        @('foreach-assigned-to-a-variable', "function Get-Marks { `$r = foreach (`$i in `$all) { `$i }; return `$r }"),
        @('switch-assigned-to-a-variable', "function Get-Kind { `$r = switch (`$x) { 1 { 'one' } default { 'many' } }; return `$r }"),
        @('try-assigned-to-a-variable', "function Get-Safe { `$r = try { 'ok' } catch { 'no' }; return `$r }"),
        @('write-output-redirected-to-null', "function Get-Quiet { Write-Output 'x' > `$null; return `$true }"),
        @('write-output-redirected-to-a-file', "function Save-It { Write-Output `$json > `$path; return `$true }"),
        @('class-method', "class Box { [int] Size() { 'x'; return 1 } }")
    )
    foreach ($nm in $nearMisses) {
        $r = @(Invoke-Hooks -Root $WtRoot -Tool 'Write' -ToolInput (New-WriteInput ('g1n-' + $nm[0]) $nm[1]))
        $c = Get-Context -Results $r -Name $HintsName
        Add-Row ('guard-return-and-output-control-' + $nm[0]) ($c -eq '' -and (Get-RefusalNote $r) -eq '') "context: $c"
    }

    Test-Guard -Rule 'count-unwrapped' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g2' "`$items = Get-ChildItem `$root`nif (`$items.Count -gt 0) { }") `
        -ControlInput (New-WriteInput 'g2c' "`$items = @(Get-ChildItem `$root)`nif (`$items.Count -gt 0) { }") `
        -Fragments @('`.Count` on the result throws under strict mode', '`@(Get-Nodes $state)`')
    Test-Guard -Rule 'count-unwrapped-where' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g2w' "`$hits = `$all | Where-Object { `$_ }`n`$n = `$hits.Count") -ControlInput $null `
        -Fragments @('`@(Get-Nodes $state)`')

    Test-Guard -Rule 'return-comma-rewrapped' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g3' "function Get-Nodes { return ,`$all }`n`$n = @(Get-Nodes)") `
        -ControlInput (New-WriteInput 'g3c' "function Get-Nodes { return `$all }`n`$n = @(Get-Nodes)") `
        -Fragments @('`return ,$x` and an `@()` call site', '`@()` does not flatten it')

    Test-Guard -Rule 'merge-under-stop' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g4' "`$ErrorActionPreference = 'Stop'`n`$o = git status 2>&1") `
        -ControlInput (New-WriteInput 'g4c' "`$ErrorActionPreference = 'Continue'`n`$o = git status 2>&1") `
        -Fragments @('`2>&1` under `Stop`', '`Invoke-Native`', 'Seen: 2>&1 in a script that sets $ErrorActionPreference = ' + $q + 'Stop' + $q)
    Test-Guard -Rule 'merge-under-stop-function-above' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g4f' "function Get-Status { git status 2>&1 }`n`$ErrorActionPreference = 'Stop'") -ControlInput $null `
        -Fragments @('`2>&1` under `Stop`')

    Test-Guard -Rule 'function-named-like-alias' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g5' "function AC { param(`$x) }") `
        -ControlInput (New-WriteInput 'g5c' "function Add-Count { param(`$x) }") `
        -Fragments @('`Get-Alias <name>`', ('alias ' + $q + 'AC' + $q))

    Test-Guard -Rule 'array-literal-plus' -Tool 'Write' `
        -CaseInput (New-WriteInput 'g6' "`$row = @('X', '', 'Y' + `$suffix)") `
        -ControlInput (New-WriteInput 'g6c' "`$row = @('X', '', ('Y' + `$suffix))") `
        -Fragments @('the comma binds tighter than `+`')

    $hereCase = "cat > f.txt <<'EOF'`nC:\path\file`nEOF"
    $hereCtl  = "cat > f.txt <<'EOF'`nplain words only`nEOF"
    Test-Guard -Rule 'heredoc-special' -Tool 'Bash' `
        -CaseInput @{ command = $hereCase } -ControlInput @{ command = $hereCtl } `
        -Fragments @('`$(...)` or apostrophes', 'write such content with the Write tool')
    Test-Guard -Rule 'heredoc-special-powershell' -Tool 'PowerShell' `
        -CaseInput @{ command = ('bash -c "' + $hereCase + '"') } -ControlInput @{ command = ('bash -c "' + $hereCtl + '"') } `
        -Fragments @('`$(...)` or apostrophes')

    Test-Guard -Rule 'grep-case-fixed' -Tool 'Bash' `
        -CaseInput @{ command = 'grep -i -F foo f.txt' } -ControlInput @{ command = 'grep -i foo f.txt' } `
        -Fragments @(('This shell' + $q + 's `grep` aborts with exit 134'), '`-iE`')
    Test-Guard -Rule 'grep-count-lines' -Tool 'Bash' `
        -CaseInput @{ command = 'grep -ic foo f.txt' } -ControlInput @{ command = 'grep -i foo f.txt' } `
        -Fragments @('counts matching lines, not occurrences', '`grep -o ... | wc -l`')
    Test-Guard -Rule 'grep-count-no-case' -Tool 'Bash' `
        -CaseInput @{ command = 'grep -o Foo f.txt | wc -l' } -ControlInput @{ command = 'grep -io Foo f.txt | wc -l' } `
        -Fragments @('A search without `-i` misses capitalised forms')
    Test-Guard -Rule 'grep-phrase' -Tool 'Bash' `
        -CaseInput @{ command = ('grep -n ' + $q + 'two words' + $q + ' f.txt') } -ControlInput @{ command = ('grep -n ' + $q + 'twowords' + $q + ' f.txt') } `
        -Fragments @(('(`tr ' + $q + '\n' + $q + ' ' + $q + ' ' + $q + '`)'), 'put ` +` between the words')
    Test-Guard -Rule 'pipe-status' -Tool 'Bash' `
        -CaseInput @{ command = 'grep -n foo f.txt | tail -5; echo EXIT=$?' } -ControlInput @{ command = 'grep -n foo f.txt > out.txt; echo EXIT=$?' } `
        -Fragments @('`${PIPESTATUS[0]}`', ('the command' + $q + 's own code'))

    # A grep after a shell keyword or a wrapper is still a grep: a loop body, an if, a
    # negation, a brace group, timeout. Each case beside a control that drops only the flag.
    Test-Guard -Rule 'grep-count-lines-in-a-loop' -Tool 'Bash' `
        -CaseInput @{ command = 'for f in a b; do grep -ic foo $f; done' } -ControlInput @{ command = 'for f in a b; do grep -i foo $f; done' } `
        -Fragments @('counts matching lines, not occurrences')
    Test-Guard -Rule 'grep-case-fixed-after-if' -Tool 'Bash' `
        -CaseInput @{ command = 'if grep -i -F foo f.txt; then echo y; fi' } -ControlInput @{ command = 'if grep -i foo f.txt; then echo y; fi' } `
        -Fragments @('`-iE`')
    Test-Guard -Rule 'grep-phrase-after-negation' -Tool 'Bash' `
        -CaseInput @{ command = ('! grep -n ' + $q + 'two words' + $q + ' f.txt') } -ControlInput @{ command = ('! grep -n ' + $q + 'twowords' + $q + ' f.txt') } `
        -Fragments @('put ` +` between the words')
    Test-Guard -Rule 'grep-count-no-case-in-a-brace-group' -Tool 'Bash' `
        -CaseInput @{ command = '{ grep -o Foo f.txt | wc -l; }' } -ControlInput @{ command = '{ grep -io Foo f.txt | wc -l; }' } `
        -Fragments @('misses capitalised forms')
    Test-Guard -Rule 'grep-count-no-case-after-timeout' -Tool 'Bash' `
        -CaseInput @{ command = 'timeout 5 grep -o Foo f.txt | wc -l' } -ControlInput @{ command = 'timeout 5 grep -io Foo f.txt | wc -l' } `
        -Fragments @('misses capitalised forms')

    $escaped = @($script:AllHints | Where-Object { $_ -and $_.Contains('\|') })
    Add-Row 'guard-no-markdown-escape-in-any-hint' ($escaped.Count -eq 0) ("hints holding a backslash before a bar: " + $escaped.Count)

    # --- edit rows -----------------------------------------------------------------------------
    $e1 = Join-Path $Outside 'e1.ps1'
    Write-CrlfFile -Path $e1 -Text "`$ErrorActionPreference = 'Stop'`n`$x = 1`n"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'Edit' -ToolInput @{ file_path = $e1; old_string = '$x = 1'; new_string = '$x = git status 2>&1'; replace_all = $false })
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'edit-adds-merge-to-a-stop-file' ($c.Contains('`2>&1` under `Stop`') -and (Get-RefusalNote $r) -eq '') "context: $c"

    $e2 = Join-Path $Outside 'e2.ps1'
    Write-CrlfFile -Path $e2 -Text "`$ErrorActionPreference = 'Stop'`n`$o = git status 2>&1`n`$x = 1`n"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'Edit' -ToolInput @{ file_path = $e2; old_string = '$x = 1'; new_string = '$x = 2'; replace_all = $false })
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'edit-elsewhere-in-a-file-holding-the-pattern-adds-nothing' ($c -eq '' -and (Get-RefusalNote $r) -eq '') "context: $c"

    $e3 = Join-Path $Outside 'e3.ps1'
    Write-CrlfFile -Path $e3 -Text "`$ErrorActionPreference = 'Stop'`n`$a = 1`n`$b = 2`n"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'Edit' -ToolInput @{ file_path = $e3; old_string = "`$a = 1`n`$b = 2"; new_string = "`$a = 1`n`$b = git status 2>&1"; replace_all = $false })
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'edit-lf-old-string-on-a-crlf-file-is-found' ($c.Contains('`2>&1` under `Stop`')) "context: $c"

    $e5 = Join-Path $Outside 'e5.ps1'
    Write-CrlfFile -Path $e5 -Text "`$x = 0`n`$o = git status 2>&1`n"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'Edit' -ToolInput @{ file_path = $e5; old_string = '$x = 0'; new_string = "`$ErrorActionPreference = 'Stop'"; replace_all = $false })
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'edit-adds-the-other-part-stop-above-a-merge' ($c.Contains('`2>&1` under `Stop`')) "context: $c"

    $e4 = Join-Path $Outside 'e4.ps1'
    Write-CrlfFile -Path $e4 -Text "`$row = 1`n"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'MultiEdit' -ToolInput @{ file_path = $e4; edits = @(@{ old_string = '$row = 1'; new_string = "`$row = @('X', '', 'Y' + `$s)"; replace_all = $false }) })
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'multiedit-adds-array-literal-plus' ($c.Contains('the comma binds tighter than `+`') -and (Get-RefusalNote $r) -eq '') "context: $c"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'MultiEdit' -ToolInput @{ file_path = $e4; edits = @(@{ old_string = '$row = 1'; new_string = "`$row = @('X', '', ('Y' + `$s))"; replace_all = $false }) })
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'multiedit-parenthesised-sum-adds-nothing' ($c -eq '' -and (Get-RefusalNote $r) -eq '') "context: $c"

    # A file written correctly - 'Stop' at the top, 'Continue' set around the call - still fires
    # when a Write puts it all in, because the rule as approved reads "2>&1 in a script that sets
    # Stop". Pinned so a change to that is a decision, not a drift.
    $guarded = "`$ErrorActionPreference = 'Stop'`n`$p = `$ErrorActionPreference`n`$ErrorActionPreference = 'Continue'`n`$o = git status 2>&1`n`$ErrorActionPreference = `$p`n"
    $r = @(Invoke-Hooks -Root $WtRoot -Tool 'Write' -ToolInput (New-WriteInput 'e6' $guarded))
    $c = Get-Context -Results $r -Name $HintsName
    Add-Row 'write-of-a-guarded-file-still-fires' ($c.Contains('`2>&1` under `Stop`')) "context: $c"

    # --- deliver rows --------------------------------------------------------------------------
    $s1 = 'suite-' + [guid]::NewGuid().ToString('N')
    $outsidePs1 = Join-Path $Outside 'd1.ps1'
    $writeOut = @{ file_path = $outsidePs1; content = '$x = 1' }

    function Test-Delivered {
        param([string]$Label, [object[]]$Results, [bool]$Expect, [string]$Expected)
        $ctx = Get-Context -Results $Results -Name $RulesName
        $refusal = Get-RefusalNote $Results
        $tooLong = @($Results | Where-Object { $_.Context.Length -gt $ContextCap }).Count
        if ($Expect) {
            $ok = ($ctx.Contains($Expected) -and $ctx.Contains('shown once per agent in a session'))
        }
        else { $ok = ($ctx -eq '') }
        Add-Row $Label ($ok -and $refusal -eq '' -and $tooLong -eq 0) ("context length {0}, refusals [{1}], over the cap {2}" -f $ctx.Length, $refusal, $tooLong)
    }

    $want = $fixtureText.TrimEnd()
    Test-Delivered 'deliver-1-first-write-outside' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput $writeOut -Session $s1 -Agent 'A1') $true $want
    Test-Delivered 'deliver-2-same-agent-again-adds-nothing' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput $writeOut -Session $s1 -Agent 'A1') $false ''
    Test-Delivered 'deliver-3-another-agent-same-session' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput $writeOut -Session $s1 -Agent 'A2') $true $want
    Test-Delivered 'deliver-4-edit' @(Invoke-Hooks -Root $RulesRoot -Tool 'Edit' -ToolInput @{ file_path = $outsidePs1; old_string = 'a'; new_string = 'b'; replace_all = $false } -Session $s1 -Agent 'A3') $true $want
    Test-Delivered 'deliver-5-multiedit' @(Invoke-Hooks -Root $RulesRoot -Tool 'MultiEdit' -ToolInput @{ file_path = $outsidePs1; edits = @(@{ old_string = 'a'; new_string = 'b' }) } -Session $s1 -Agent 'A4') $true $want
    $insidePs1 = Join-Path $RulesRoot 'scripts\inside.ps1'
    Test-Delivered 'deliver-6-inside-the-repo-adds-nothing' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput @{ file_path = $insidePs1; content = '$x = 1' } -Session $s1 -Agent 'A5') $false ''
    $insideOther = (Join-Path $RulesRoot 'scripts\other.ps1').Replace('\', '/').ToUpperInvariant()
    Test-Delivered 'deliver-6b-inside-spelt-with-slashes-and-other-case-adds-nothing' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput @{ file_path = $insideOther; content = '$x = 1' } -Session $s1 -Agent 'A6') $false ''
    Test-Delivered 'deliver-7-markdown-file-adds-nothing' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput @{ file_path = (Join-Path $Outside 'notes.md'); content = 'x' } -Session $s1 -Agent 'A7') $false ''
    Test-Delivered 'deliver-9-main-agent' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput $writeOut -Session $s1 -Agent '') $true $want
    Test-Delivered 'deliver-9b-main-agent-again-adds-nothing' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput $writeOut -Session $s1 -Agent '') $false ''

    $markers = @(Get-ChildItem -LiteralPath (Join-Path $FakeHome '.keel\markers') -Filter "script-rules-$s1-*.marker" -File -ErrorAction SilentlyContinue | ForEach-Object { $_.Name } | Sort-Object)
    $wantMarkers = @('A1', 'A2', 'A3', 'A4', 'main' | ForEach-Object { "script-rules-$s1-$_.marker" } | Sort-Object)
    $realMarkers = @(Get-ChildItem -LiteralPath (Join-Path $script:PriorProfile '.keel\markers') -Filter "script-rules-$s1-*.marker" -File -ErrorAction SilentlyContinue)
    Add-Row 'harness-markers-land-in-the-scratch-home-only' ((($markers -join ',') -eq ($wantMarkers -join ',')) -and $realMarkers.Count -eq 0) ("scratch home holds [{0}], the real home holds {1}" -f ($markers -join ','), $realMarkers.Count)

    Remove-Item -LiteralPath (Join-Path $RulesRoot '.claude\rules\powershell-scripts.md') -Force
    $s2 = 'suite-' + [guid]::NewGuid().ToString('N')
    Test-Delivered 'deliver-8-no-rules-file-adds-nothing' @(Invoke-Hooks -Root $RulesRoot -Tool 'Write' -ToolInput $writeOut -Session $s2 -Agent 'A1') $false ''

    $s3 = 'suite-' + [guid]::NewGuid().ToString('N')
    $r = @(Invoke-Hooks -Root $BigRoot -Tool 'Write' -ToolInput $writeOut -Session $s3 -Agent 'A1')
    $c = Get-Context -Results $r -Name $RulesName
    $okBig = ($c.Length -gt 0 -and $c.Length -le $ContextCap -and $c.Contains('[Cut at the 10,000-character limit.') -and
              $c.TrimEnd().EndsWith('.]') -and $c.Contains([string][char]0x00E9) -and $c.Contains([string][char]0x2192))
    Add-Row 'deliver-10-over-the-cap-is-cut-and-keeps-non-ascii' ($okBig -and (Get-RefusalNote $r) -eq '') ("context length {0}" -f $c.Length)

    # --- harness: a mutated hints hook must lose its rule ----------------------------------------
    # A declared coupling to one line of keel-rule-hints.ps1: if that line moves, this row fails
    # and says so, rather than passing having mutated nothing.
    $mutHook = Join-Path $MutRoot "scripts\$HintsName"
    $mutText = [System.IO.File]::ReadAllText($mutHook)
    $needle = '$hasC = $fl.Contains(' + $q + 'c' + $q + ')'
    if ($mutText.Contains($needle)) {
        [System.IO.File]::WriteAllText($mutHook, $mutText.Replace($needle, '$hasC = $false'), (New-Object System.Text.UTF8Encoding($false)))
        $r = @(Invoke-Hooks -Root $MutRoot -Tool 'Bash' -ToolInput @{ command = 'grep -ic foo f.txt' })
        $c = Get-Context -Results $r -Name $HintsName
        Add-Row 'harness-mutated-hook-loses-grep-count-lines' (-not $c.Contains('counts matching lines, not occurrences')) "the mutated hook still added: $c"
    }
    else { Add-Row 'harness-mutated-hook-loses-grep-count-lines' $false "the line to mutate was not found in $HintsName" }

    # --- REPORT: timings, not scored -------------------------------------------------------------
    function Get-MedianMs {
        param([string]$Script, [string]$Json, [int]$Runs = 5)
        $times = @()
        for ($t = 0; $t -lt $Runs; $t++) {
            $sw = [System.Diagnostics.Stopwatch]::StartNew()
            $prior2 = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            $null = $Json | & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Script 2>$null
            $ErrorActionPreference = $prior2
            $sw.Stop()
            $times += $sw.ElapsedMilliseconds
        }
        return (@($times | Sort-Object))[[int][Math]::Floor($Runs / 2)]
    }
    $hintsWt = Join-Path $WtRoot "scripts\$HintsName"
    $rulesWt = Join-Path $RulesRoot "scripts\$RulesName"
    Write-Output ("REPORT {0} on an ignored Bash command: median {1} ms over 5 runs" -f $HintsName, (Get-MedianMs $hintsWt (ConvertTo-PayloadJson -Tool 'Bash' -ToolInput @{ command = 'ls -la' } -Session 'report' -Agent 'r')))
    Write-Output ("REPORT {0} on an ignored Write of a .md: median {1} ms over 5 runs" -f $RulesName, (Get-MedianMs $rulesWt (ConvertTo-PayloadJson -Tool 'Write' -ToolInput @{ file_path = (Join-Path $Outside 'n.md'); content = 'x' } -Session 'report' -Agent 'r')))
    $wrapperPath = Join-Path $RepoRoot 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
    if (Test-Path -LiteralPath $wrapperPath) {
        $firstLine = ([System.IO.File]::ReadAllLines($wrapperPath))[0]
        $wrapperJson = ConvertTo-PayloadJson -Tool 'Edit' -ToolInput @{ file_path = $wrapperPath; old_string = $firstLine; new_string = $firstLine; replace_all = $false } -Session 'report' -Agent 'r'
        Write-Output ("REPORT {0} on an Edit of the wrapper: median {1} ms over 5 runs" -f $HintsName, (Get-MedianMs $hintsWt $wrapperJson))
    }

    $togetherJson = ConvertTo-PayloadJson -Tool 'Write' -ToolInput @{ file_path = (Join-Path $Outside 't.ps1'); content = '$x = 1' } -Session 'report' -Agent 'together'
    $procs = @()
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    foreach ($hs in @(Get-HookScripts -Root $WtRoot -Tool 'Write')) {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = 'powershell.exe'
        $psi.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $hs + '"'
        $psi.UseShellExecute = $false
        $psi.RedirectStandardInput = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $proc = [System.Diagnostics.Process]::Start($psi)
        $proc.StandardInput.Write($togetherJson)
        $proc.StandardInput.Close()
        $procs += $proc
    }
    foreach ($proc in $procs) { $null = $proc.StandardOutput.ReadToEnd(); $null = $proc.StandardError.ReadToEnd(); $proc.WaitForExit() }
    $sw.Stop()
    Write-Output ("REPORT {0} hooks started together on one .ps1 Write: {1} ms" -f $procs.Count, $sw.ElapsedMilliseconds)
}
finally {
    $env:USERPROFILE = $script:PriorProfile
    if ($null -ne $script:PriorEncoding) { try { [Console]::OutputEncoding = $script:PriorEncoding } catch { } }
    if (Test-Path -LiteralPath $Scratch) { Remove-Item -LiteralPath $Scratch -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Output ''
# THIS LINE IS PARSED by check-suite-docs.ps1 (the rule hooks section). Do not reword it.
Write-Output ("test-rule-hooks: {0} case(s), {1} failure(s)." -f $script:Rows.Count, $script:Failures)
if ($script:Failures -gt 0) { exit 1 }
exit 0
