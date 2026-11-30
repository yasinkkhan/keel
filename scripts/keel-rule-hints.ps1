<#
    keel-rule-hints.ps1 - repo-local PreToolUse hook that adds a rule to the session's
    context when a known mistake appears in the call, and never refuses anything.

    Charter P13: each rule here already failed as text, with the failure cited in the
    records, so it climbs one rung - from text to a hook that informs. A hook that
    refuses would be the rung above that, and none of these rules has earned it. So this
    script prints no permissionDecision, no decision and no continue field, and never
    exits 2. It is wired from .claude/settings.json beside the charter gate, as a
    separate entry, so a fault here can never weaken the gate.

    What it reads:
      * Write, Edit and MultiEdit of a file whose name ends .ps1 - six PowerShell rules.
      * Bash commands - five search and exit-code rules, and the heredoc rule.
      * PowerShell commands - the heredoc rule only.

    WHEN A SCRIPT RULE FIRES. The whole file a write leaves is parsed, for context: a call
    site elsewhere, an error preference set at the top. A rule fires only when the write
    itself adds a part of its pattern; for a two-part pattern, either part. An edit
    somewhere else in a file that already holds the pattern adds nothing, because a hint
    repeated on every edit of a file stops being read.

    How a write is judged:
      Write      its content, all of it inserted.
      Edit       the file on disk with old_string replaced by new_string (every
                 occurrence under replace_all); the inserted text is new_string where it
                 landed. The repo pins .ps1 files to CRLF, so an old_string carrying bare
                 LF that is not found as given is tried again with CRLF.
      MultiEdit  the same for each entry of edits, in order.
    A file that cannot be read, or an old_string that is still not found, is judged on the
    new text alone, all of it inserted.

    A PowerShell parse error in the script being written does not stop the check: the
    parser still returns a tree for partial input, and the rules walk that tree. A payload
    that is not JSON, and any exception, exits 0 printing nothing: a broken hint must not
    get in the way of the work.

    The added text is at most 10,000 characters, the documented cap on additionalContext.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

$ErrorActionPreference = 'SilentlyContinue'

# --- the rules, single-quoted so neither a backtick nor a $ name is interpreted --------
$RuleReturnAndOutput = 'A function returns everything it emits, so one that prints and also returns a value hands its caller an array; set a script-scope flag instead, or return without printing.'
$RuleCountUnwrapped  = 'A one-element array unrolls through `return`, so `.Count` on the result throws under strict mode; re-wrap at the call site: `@(Get-Nodes $state)`.'
$RuleReturnComma     = 'Use one remedy, not both: `return ,$x` and an `@()` call site together nest the array, and `@()` does not flatten it. Where call sites re-wrap, `return $x` plainly.'
$RuleMergeUnderStop  = 'Native tools write success messages to stderr, and `2>&1` under `Stop` turns them into terminating errors; call `gh` and `git` through `Invoke-Native`, or set `Continue` around the call, and let the exit code decide.'
$RuleAliasName       = 'A built-in alias beats a function of the same name, so the helper never runs; check a name with `Get-Alias <name>` before using it, and choose names no alias holds.'
$RuleArrayPlus       = 'In an array literal the comma binds tighter than `+`; parenthesise every sum, and have a driver refuse entries with the wrong element count.'
$RuleHeredoc         = 'A heredoc mangles content holding backslashes, `$(...)` or apostrophes, silently or with a parse error, whatever the language or file type; write such content with the Write tool.'
$RuleGrepCaseFixed   = 'This shell''s `grep` aborts with exit 134, printing nothing, on `-i` with `-F`, so a captured count reads as zero; drop one of the two flags (fold case yourself, or use `-iE`), and read the exit code.'
$RuleGrepCountLines  = '`grep -c` counts matching lines, not occurrences; count occurrences with `grep -o ... | wc -l`.'
$RuleGrepCountCase   = 'A search without `-i` misses capitalised forms; state every count with the command and flags that produced it.'
$RuleGrepPhrase      = 'Documents here are hard-wrapped, so a phrase can span two lines and `grep` misses it; flatten the newlines (`tr ''\n'' '' ''`) and put ` +` between the words, or search one word and read the context.'
$RulePipeStatus      = 'A pipeline''s exit code is the last stage''s, so `$?` after a pipe into `tail` reports `tail`; read `${PIPESTATUS[0]}`, or redirect to a file and read the command''s own code.'

$HeadingWrite   = 'keel rule hints - this call adds a pattern that one of keel''s rules warns about:'
$HeadingCommand = 'keel rule hints - this command holds a pattern that one of keel''s rules warns about:'
$CutLine        = '[Cut at the 10,000-character limit.]'
$ContextCap     = 10000

# A list of fired hints, kept in script scope. A function returns everything it emits, so
# the detectors append here and return nothing.
$script:Hints = New-Object System.Collections.ArrayList
function Add-Hint {
    param([string]$Seen, [string]$Rule)
    $line = '- Seen: ' + $Seen + ' Rule: ' + $Rule
    if (-not $script:Hints.Contains($line)) { [void]$script:Hints.Add($line) }
}

# --- judging a write --------------------------------------------------------------------

# Replace Old by New in Text, recording where each New landed in $script:Ranges and moving
# the ranges already there. Sets $script:Replaced to the new text, or to $null when Old is
# not found. Returns nothing.
$script:Replaced = $null
$script:Ranges = New-Object System.Collections.ArrayList
function Set-Replacement {
    param([string]$Text, [string]$Old, [string]$New, [bool]$All)
    $script:Replaced = $null
    if ([string]::IsNullOrEmpty($Old)) { return }
    $hits = New-Object System.Collections.ArrayList
    $from = 0
    while ($from -le $Text.Length) {
        $at = $Text.IndexOf($Old, $from, [System.StringComparison]::Ordinal)
        if ($at -lt 0) { break }
        [void]$hits.Add($at)
        $from = $at + $Old.Length
        if (-not $All) { break }
    }
    if ($hits.Count -eq 0) { return }
    $delta = $New.Length - $Old.Length

    # Move the ranges already recorded. A point inside a replaced span moves to the start
    # of the text that replaced it.
    foreach ($range in $script:Ranges) {
        for ($side = 0; $side -lt 2; $side++) {
            $point = $range[$side]
            $shift = 0
            $moved = $null
            foreach ($hit in $hits) {
                if ($point -ge ($hit + $Old.Length)) { $shift += $delta }
                elseif ($point -gt $hit) { $moved = $hit + $shift; break }
                else { break }
            }
            if ($null -eq $moved) { $moved = $point + $shift }
            $range[$side] = $moved
        }
    }

    $sb = New-Object System.Text.StringBuilder
    $pos = 0
    $k = 0
    foreach ($hit in $hits) {
        [void]$sb.Append($Text.Substring($pos, $hit - $pos))
        $start = $hit + ($k * $delta)
        [void]$script:Ranges.Add([int[]]@($start, ($start + $New.Length)))
        [void]$sb.Append($New)
        $pos = $hit + $Old.Length
        $k++
    }
    [void]$sb.Append($Text.Substring($pos))
    $script:Replaced = $sb.ToString()
}

function ConvertTo-Crlf {
    param([string]$Text)
    return ($Text -replace '(?<!\r)\n', "`r`n")
}

# Sets $script:Judged (the text to parse) and $script:Ranges (what the write inserted).
$script:Judged = ''
function Set-Judgement {
    param([string]$Tool, [object]$ToolInput, [string]$FullPath)
    $script:Ranges.Clear()
    if ($Tool -eq 'Write') {
        $content = ''
        if ($ToolInput.PSObject.Properties['content']) { $content = [string]$ToolInput.content }
        $script:Judged = $content
        [void]$script:Ranges.Add([int[]]@(0, $content.Length))
        return
    }

    $edits = New-Object System.Collections.ArrayList
    if ($Tool -eq 'MultiEdit' -and $ToolInput.PSObject.Properties['edits']) {
        foreach ($e in @($ToolInput.edits)) { [void]$edits.Add($e) }
    }
    else { [void]$edits.Add($ToolInput) }

    $news = New-Object System.Collections.ArrayList
    foreach ($e in $edits) {
        if ($e.PSObject.Properties['new_string']) { [void]$news.Add([string]$e.new_string) }
    }

    $current = $null
    if (-not [string]::IsNullOrEmpty($FullPath) -and (Test-Path -LiteralPath $FullPath -PathType Leaf)) {
        try { $current = [System.IO.File]::ReadAllText($FullPath) } catch { $current = $null }
    }

    $ok = ($null -ne $current)
    if ($ok) {
        foreach ($e in $edits) {
            $old = ''; $new = ''; $all = $false
            if ($e.PSObject.Properties['old_string']) { $old = [string]$e.old_string }
            if ($e.PSObject.Properties['new_string']) { $new = [string]$e.new_string }
            if ($e.PSObject.Properties['replace_all'] -and $e.replace_all -eq $true) { $all = $true }
            Set-Replacement -Text $current -Old $old -New $new -All $all
            if ($null -eq $script:Replaced) {
                Set-Replacement -Text $current -Old (ConvertTo-Crlf $old) -New (ConvertTo-Crlf $new) -All $all
            }
            if ($null -eq $script:Replaced) { $ok = $false; break }
            $current = $script:Replaced
        }
    }

    if ($ok) {
        $script:Judged = $current
        return
    }
    $script:Ranges.Clear()
    $script:Judged = (@($news) -join "`r`n")
    [void]$script:Ranges.Add([int[]]@(0, $script:Judged.Length))
}

function Test-Inserted {
    param([object]$Node)
    if ($null -eq $Node) { return $false }
    $s = $Node.Extent.StartOffset
    $e = $Node.Extent.EndOffset
    foreach ($range in $script:Ranges) {
        if ($s -lt $range[1] -and $e -gt $range[0]) { return $true }
    }
    return $false
}

function Get-OwnScriptBlock {
    param([object]$Node)
    $p = $Node.Parent
    while ($null -ne $p -and -not ($p -is [System.Management.Automation.Language.ScriptBlockAst])) { $p = $p.Parent }
    return $p
}

function Get-OwnFunction {
    param([object]$Node)
    $p = $Node.Parent
    while ($null -ne $p -and -not ($p -is [System.Management.Automation.Language.FunctionDefinitionAst])) { $p = $p.Parent }
    return $p
}

function Get-PlainName {
    param([string]$Name)
    $at = $Name.IndexOf(':')
    if ($at -ge 0) { return $Name.Substring($at + 1) }
    return $Name
}

# --- the six script rules ---------------------------------------------------------------

# One pass over the tree sorts the nodes the six rules read, so a large file is walked once
# and no rule searches the whole tree again. Sets $script:Bag.
$script:Bag = $null
function Set-NodeBag {
    param([object[]]$Nodes)
    $bag = [pscustomobject]@{
        Functions = New-Object System.Collections.ArrayList
        Returns   = New-Object System.Collections.ArrayList
        Emitters  = New-Object System.Collections.ArrayList
        Assigns   = New-Object System.Collections.ArrayList
        CountRead = @{}
        Calls     = @{}
        Merges    = New-Object System.Collections.ArrayList
        Stops     = New-Object System.Collections.ArrayList
        Plus      = New-Object System.Collections.ArrayList
    }
    foreach ($x in $Nodes) {
        if ($x -is [System.Management.Automation.Language.FunctionDefinitionAst]) { [void]$bag.Functions.Add($x); continue }
        if ($x -is [System.Management.Automation.Language.ReturnStatementAst]) {
            if ($null -ne $x.Pipeline) { [void]$bag.Returns.Add($x) }
            continue
        }
        if ($x -is [System.Management.Automation.Language.PipelineAst]) {
            if ($x.PipelineElements.Count -ne 1) { continue }
            if (-not ($x.Parent -is [System.Management.Automation.Language.StatementBlockAst] -or
                      $x.Parent -is [System.Management.Automation.Language.NamedBlockAst])) { continue }
            # A statement inside @(...), $(...) or ( ) is part of an expression, not a line of
            # the function: its value goes into that expression, not to the caller. The same
            # holds inside a statement whose value is assigned, as in $r = if (...) { 'a' }:
            # the value goes into $r. So between the statement and its script block only
            # statements whose value flows on may stand (if, foreach, try and the like), never
            # an expression and never an assignment.
            $inExpression = $false
            $up = $x.Parent
            while ($null -ne $up -and -not ($up -is [System.Management.Automation.Language.ScriptBlockAst])) {
                if ($up -is [System.Management.Automation.Language.ExpressionAst] -or
                    $up -is [System.Management.Automation.Language.AssignmentStatementAst]) { $inExpression = $true; break }
                $up = $up.Parent
            }
            if ($inExpression) { continue }
            $el = $x.PipelineElements[0]
            if ($el -is [System.Management.Automation.Language.CommandAst]) {
                $cn = $el.GetCommandName()
                # A redirected Write-Output (> $null, > file) sends nothing to the caller.
                if ($null -ne $cn -and @('Write-Output', 'echo', 'write') -contains $cn -and $el.Redirections.Count -eq 0) { [void]$bag.Emitters.Add($x) }
                continue
            }
            if ($el -is [System.Management.Automation.Language.CommandExpressionAst]) {
                if ($el.Redirections.Count -gt 0) { continue }
                $ex = $el.Expression
                if ($ex -is [System.Management.Automation.Language.ConvertExpressionAst] -and
                    $ex.Type.TypeName.Name -eq 'void') { continue }
                if ($ex -is [System.Management.Automation.Language.UnaryExpressionAst] -and
                    @('PlusPlus', 'MinusMinus', 'PostfixPlusPlus', 'PostfixMinusMinus') -contains [string]$ex.TokenKind) { continue }
                [void]$bag.Emitters.Add($x)
            }
            continue
        }
        if ($x -is [System.Management.Automation.Language.AssignmentStatementAst]) {
            if ($x.Left -is [System.Management.Automation.Language.VariableExpressionAst]) {
                $lname = Get-PlainName $x.Left.VariablePath.UserPath
                # The right side of an assignment is a bare expression for `$x = 'Stop'`
                # and a pipeline for `$x = Get-Thing` or `$x = $a | Where-Object { }`.
                $rhs = $x.Right
                if ($lname -eq 'ErrorActionPreference') {
                    if ($rhs -is [System.Management.Automation.Language.PipelineAst] -and $rhs.PipelineElements.Count -eq 1) { $rhs = $rhs.PipelineElements[0] }
                    if ($rhs -is [System.Management.Automation.Language.CommandExpressionAst] -and
                        $rhs.Expression -is [System.Management.Automation.Language.StringConstantExpressionAst] -and
                        $rhs.Expression.Value -eq 'Stop') { [void]$bag.Stops.Add($x) }
                }
                elseif ([string]$x.Operator -eq 'Equals' -and $rhs -is [System.Management.Automation.Language.PipelineAst]) {
                    $els = $rhs.PipelineElements
                    if ($els.Count -ge 2 -or $els[0] -is [System.Management.Automation.Language.CommandAst]) { [void]$bag.Assigns.Add($x) }
                }
            }
            continue
        }
        if ($x -is [System.Management.Automation.Language.MemberExpressionAst]) {
            if ($x.Expression -is [System.Management.Automation.Language.VariableExpressionAst] -and
                $x.Member -is [System.Management.Automation.Language.StringConstantExpressionAst] -and
                $x.Member.Value -eq 'Count') {
                $key = (Get-PlainName $x.Expression.VariablePath.UserPath).ToLowerInvariant()
                if (-not $bag.CountRead.ContainsKey($key)) { $bag.CountRead[$key] = New-Object System.Collections.ArrayList }
                [void]$bag.CountRead[$key].Add($x)
            }
            continue
        }
        if ($x -is [System.Management.Automation.Language.CommandAst]) {
            $cn = $x.GetCommandName()
            if ($null -eq $cn) { continue }
            $p = $x.Parent
            while ($null -ne $p -and -not ($p -is [System.Management.Automation.Language.ArrayExpressionAst])) { $p = $p.Parent }
            if ($null -eq $p) { continue }
            $key = $cn.ToLowerInvariant()
            if (-not $bag.Calls.ContainsKey($key)) { $bag.Calls[$key] = New-Object System.Collections.ArrayList }
            [void]$bag.Calls[$key].Add($x)
            continue
        }
        if ($x -is [System.Management.Automation.Language.MergingRedirectionAst]) {
            if ([string]$x.FromStream -eq 'Error' -and [string]$x.ToStream -eq 'Output') { [void]$bag.Merges.Add($x) }
            continue
        }
        if ($x -is [System.Management.Automation.Language.BinaryExpressionAst]) {
            if ([string]$x.Operator -eq 'Plus' -and $x.Left -is [System.Management.Automation.Language.ArrayLiteralAst]) { [void]$bag.Plus.Add($x) }
            continue
        }
    }
    $script:Bag = $bag
}

# A function's own statements: those whose nearest script block is the function's body,
# which leaves out script-block arguments such as Where-Object { } and nested functions.
function Test-ReturnAndOutput {
    $byBlock = @{}
    foreach ($kind in @('Returns', 'Emitters')) {
        foreach ($x in $script:Bag.$kind) {
            $sb = Get-OwnScriptBlock $x
            if ($null -eq $sb -or -not ($sb.Parent -is [System.Management.Automation.Language.FunctionDefinitionAst])) { continue }
            # A class method returns only what it returns: a bare value inside it is discarded,
            # so a method is not this rule's function even though the parser files its body
            # under a function node.
            $inClass = $false
            $anc = $sb.Parent
            while ($null -ne $anc) {
                if ($anc -is [System.Management.Automation.Language.TypeDefinitionAst]) { $inClass = $true; break }
                $anc = $anc.Parent
            }
            if ($inClass) { continue }
            if (-not $byBlock.ContainsKey($sb)) {
                $byBlock[$sb] = [pscustomobject]@{ Returns = New-Object System.Collections.ArrayList; Emitters = New-Object System.Collections.ArrayList }
            }
            [void]$byBlock[$sb].$kind.Add($x)
        }
    }
    foreach ($entry in $byBlock.Values) {
        if ($entry.Returns.Count -eq 0 -or $entry.Emitters.Count -eq 0) { continue }
        foreach ($x in @($entry.Returns) + @($entry.Emitters)) {
            if (Test-Inserted $x) {
                Add-Hint -Seen 'a function that both emits output and returns a value.' -Rule $RuleReturnAndOutput
                return
            }
        }
    }
}

function Test-CountUnwrapped {
    foreach ($a in $script:Bag.Assigns) {
        $key = (Get-PlainName $a.Left.VariablePath.UserPath).ToLowerInvariant()
        if (-not $script:Bag.CountRead.ContainsKey($key)) { continue }
        $scope = Get-OwnFunction $a
        $added = Test-Inserted $a
        $found = $false
        foreach ($r in $script:Bag.CountRead[$key]) {
            if ($r.Extent.StartOffset -le $a.Extent.EndOffset) { continue }
            if (-not [object]::ReferenceEquals((Get-OwnFunction $r), $scope)) { continue }
            $found = $true
            if (Test-Inserted $r) { $added = $true }
        }
        if ($found -and $added) {
            Add-Hint -Seen '.Count read on a variable assigned from a command with no @() around it.' -Rule $RuleCountUnwrapped
            return
        }
    }
}

function Test-ReturnCommaRewrapped {
    foreach ($r in $script:Bag.Returns) {
        $els = $r.Pipeline.PipelineElements
        if ($null -eq $els -or $els.Count -ne 1) { continue }
        if (-not ($els[0] -is [System.Management.Automation.Language.CommandExpressionAst] -and
                  $els[0].Expression -is [System.Management.Automation.Language.ArrayLiteralAst])) { continue }
        if (-not $r.Pipeline.Extent.Text.TrimStart().StartsWith(',')) { continue }
        $fn = Get-OwnFunction $r
        if ($null -eq $fn) { continue }
        $key = (Get-PlainName $fn.Name).ToLowerInvariant()
        if (-not $script:Bag.Calls.ContainsKey($key)) { continue }
        $added = Test-Inserted $r
        foreach ($c in $script:Bag.Calls[$key]) { if (Test-Inserted $c) { $added = $true } }
        if ($added) {
            Add-Hint -Seen 'a function returning ,<value> whose calls are wrapped in @().' -Rule $RuleReturnComma
            return
        }
    }
}

function Test-MergeUnderStop {
    if ($script:Bag.Merges.Count -eq 0 -or $script:Bag.Stops.Count -eq 0) { return }
    foreach ($x in @($script:Bag.Merges) + @($script:Bag.Stops)) {
        if (Test-Inserted $x) {
            Add-Hint -Seen '2>&1 in a script that sets $ErrorActionPreference = ''Stop''.' -Rule $RuleMergeUnderStop
            return
        }
    }
}

function Test-FunctionNamedLikeAlias {
    $aliasNames = $null
    foreach ($fn in $script:Bag.Functions) {
        # The function line: the keyword and the name.
        $s = $fn.Extent.StartOffset
        $e = $s + 10 + $fn.Name.Length
        $touched = $false
        foreach ($range in $script:Ranges) { if ($s -lt $range[1] -and $e -gt $range[0]) { $touched = $true } }
        if (-not $touched) { continue }
        if ($null -eq $aliasNames) {
            $aliasNames = @{}
            foreach ($al in @(Get-Alias)) { $aliasNames[$al.Name.ToLowerInvariant()] = $true }
        }
        $fname = Get-PlainName $fn.Name
        if ($aliasNames.ContainsKey($fname.ToLowerInvariant())) {
            Add-Hint -Seen ('a function named like the built-in alias ''' + $fname + '''.') -Rule $RuleAliasName
        }
    }
}

function Test-ArrayLiteralPlus {
    foreach ($b in $script:Bag.Plus) {
        $p = $b.Parent
        while ($null -ne $p -and ($p -is [System.Management.Automation.Language.CommandExpressionAst] -or
                                  $p -is [System.Management.Automation.Language.PipelineAst] -or
                                  $p -is [System.Management.Automation.Language.StatementBlockAst])) { $p = $p.Parent }
        if (-not ($p -is [System.Management.Automation.Language.ArrayExpressionAst])) { continue }
        if (Test-Inserted $b) {
            Add-Hint -Seen 'a + after a comma list inside @(...).' -Rule $RuleArrayPlus
            return
        }
    }
}

# --- shell commands ---------------------------------------------------------------------

# Cuts heredoc bodies out of a command. Sets $script:ShellRest (the command without them)
# and $script:HeredocBodies.
$script:ShellRest = ''
$script:HeredocBodies = New-Object System.Collections.ArrayList
function Split-Heredoc {
    param([string]$Cmd)
    $script:HeredocBodies.Clear()
    $rest = New-Object System.Collections.ArrayList
    $pending = New-Object System.Collections.ArrayList
    $body = $null
    $startPattern = '(?<!<)<<(?!<)-?[ \t]*(?:''([^'']*)''|"([^"]*)"|\\?([A-Za-z_][A-Za-z0-9_]*))'
    foreach ($line in ($Cmd -split '\r?\n')) {
        if ($pending.Count -gt 0) {
            if ($line.Trim() -eq $pending[0]) {
                [void]$script:HeredocBodies.Add(($body -join "`n"))
                $pending.RemoveAt(0)
                $body = New-Object System.Collections.ArrayList
            }
            else { [void]$body.Add($line) }
            continue
        }
        [void]$rest.Add($line)
        foreach ($m in [regex]::Matches($line, $startPattern)) {
            $delim = $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value
            if ($delim.Length -gt 0) { [void]$pending.Add($delim) }
        }
        if ($pending.Count -gt 0) { $body = New-Object System.Collections.ArrayList }
    }
    # A heredoc never closed still has a body.
    if ($pending.Count -gt 0 -and $null -ne $body) { [void]$script:HeredocBodies.Add(($body -join "`n")) }
    $script:ShellRest = ($rest -join "`n")
}

function Test-HeredocSpecial {
    foreach ($b in $script:HeredocBodies) {
        if ($b.Contains('\') -or $b.Contains('$(') -or $b.Contains("'")) {
            Add-Hint -Seen 'a heredoc whose body holds a backslash, $( or an apostrophe.' -Rule $RuleHeredoc
            return
        }
    }
}

# Splits a command (heredoc bodies already cut out) into pipelines of commands of words.
# Sets $script:Pipelines: a list of lists of lists of strings.
$script:Pipelines = New-Object System.Collections.ArrayList
function Split-ShellCommand {
    param([string]$Cmd)
    $script:Pipelines.Clear()
    $pipeline = New-Object System.Collections.ArrayList
    $words = New-Object System.Collections.ArrayList
    $word = New-Object System.Text.StringBuilder
    $inWord = $false
    $skipNext = $false
    $stack = New-Object System.Collections.ArrayList   # 'dq' marks a $( or ` opened inside double quotes
    $mode = 'n'                                         # n = plain, d = inside double quotes
    $i = 0
    $n = $Cmd.Length

    # Inner helpers are scriptblocks so they share this function's locals.
    $endWord = {
        if ($inWord) {
            if ($skipNext) { $skipNext = $false } else { [void]$words.Add($word.ToString()) }
            [void]$word.Clear()
            $inWord = $false
        }
    }
    $endCommand = {
        . $endWord
        if ($words.Count -gt 0) { [void]$pipeline.Add(@($words)); $words.Clear() }
        $skipNext = $false
    }
    $endPipeline = {
        . $endCommand
        if ($pipeline.Count -gt 0) { [void]$script:Pipelines.Add(@($pipeline)); $pipeline.Clear() }
    }

    while ($i -lt $n) {
        $ch = $Cmd[$i]
        $next = if ($i + 1 -lt $n) { $Cmd[$i + 1] } else { [char]0 }

        if ($mode -eq 'd') {
            if ($ch -eq '"') { $mode = 'n'; $i++; continue }
            if ($ch -eq '\' -and $i + 1 -lt $n) { [void]$word.Append($next); $inWord = $true; $i += 2; continue }
            if ($ch -eq '$' -and $next -eq '(') {
                . $endPipeline
                [void]$stack.Add('dq'); $mode = 'n'; $i += 2; continue
            }
            if ($ch -eq '`') {
                . $endPipeline
                [void]$stack.Add('dqtick'); $mode = 'n'; $i++; continue
            }
            [void]$word.Append($ch); $inWord = $true; $i++; continue
        }

        if ($ch -eq "'") {
            $close = $Cmd.IndexOf("'", $i + 1)
            if ($close -lt 0) { $close = $n }
            [void]$word.Append($Cmd.Substring($i + 1, [Math]::Max(0, $close - $i - 1)))
            $inWord = $true; $i = $close + 1; continue
        }
        if ($ch -eq '"') { $mode = 'd'; $inWord = $true; $i++; continue }
        if ($ch -eq '\') {
            if ($next -eq "`n") { $i += 2; continue }
            if ($i + 1 -lt $n) { [void]$word.Append($next); $inWord = $true; $i += 2; continue }
            $i++; continue
        }
        if ($ch -eq ' ' -or $ch -eq "`t" -or $ch -eq "`r") { . $endWord; $i++; continue }
        if ($ch -eq "`n" -or $ch -eq ';') { . $endPipeline; $i++; continue }
        if ($ch -eq '$' -and $next -eq '(') { . $endPipeline; [void]$stack.Add('p'); $i += 2; continue }
        if ($ch -eq '(') { . $endPipeline; [void]$stack.Add('p'); $i++; continue }
        if ($ch -eq ')') {
            . $endPipeline
            if ($stack.Count -gt 0) {
                $top = $stack[$stack.Count - 1]; $stack.RemoveAt($stack.Count - 1)
                if ($top -eq 'dq') { $mode = 'd' }
            }
            $i++; continue
        }
        if ($ch -eq '`') {
            . $endPipeline
            if ($stack.Count -gt 0 -and $stack[$stack.Count - 1] -eq 'dqtick') { $stack.RemoveAt($stack.Count - 1); $mode = 'd' }
            $i++; continue
        }
        if ($ch -eq '|') {
            if ($next -eq '|') { . $endPipeline; $i += 2; continue }
            . $endCommand
            if ($next -eq '&') { $i += 2 } else { $i++ }
            continue
        }
        if ($ch -eq '&') {
            if ($next -eq '&') { . $endPipeline; $i += 2; continue }
            if ($next -eq '>') { . $endWord; $i += 2; if ($i -lt $n -and $Cmd[$i] -eq '>') { $i++ }; $skipNext = $true; continue }
            . $endPipeline; $i++; continue
        }
        if ($ch -eq '>' -or $ch -eq '<') {
            # A word made only of digits right before a redirection is a file descriptor.
            if ($inWord -and $word.ToString() -match '^[0-9]+$') { [void]$word.Clear(); $inWord = $false }
            . $endWord
            $i++
            while ($i -lt $n -and ($Cmd[$i] -eq '>' -or $Cmd[$i] -eq '<' -or $Cmd[$i] -eq '|')) { $i++ }
            if ($i -lt $n -and $Cmd[$i] -eq '&') {
                $i++
                while ($i -lt $n -and ($Cmd[$i] -match '[0-9-]')) { $i++ }
                continue
            }
            $skipNext = $true
            continue
        }
        [void]$word.Append($ch); $inWord = $true; $i++
    }
    . $endPipeline
}

$GrepNames     = @('grep', 'egrep', 'fgrep')
$GrepWrappers  = @('sudo', 'env', 'xargs', 'time', 'command', 'nice', 'timeout')
# Shell words that open a command a grep can follow: `if grep ...; then`, a loop body
# `do grep -c ...`, `! grep`, `{ grep; }`. The splitter ends a command at ; and a line break,
# so each of these reaches the reader as the first word of the grep's own command.
$GrepKeywords  = @('if', 'then', 'elif', 'else', 'while', 'until', 'do', '!', '{')
$GrepValueOpts = 'efmABCdD'

# Reads one command's words. Sets $script:Grep to $null, or to an object holding its
# flags (a string of short flag letters) and patterns.
$script:Grep = $null
function Read-GrepCommand {
    param([string[]]$Words)
    $script:Grep = $null
    $at = 0
    $afterWrapper = $false
    $wantDuration = $false
    while ($at -lt $Words.Count) {
        $w = $Words[$at]
        if ($w -match '^[A-Za-z_][A-Za-z0-9_]*=') { $at++; continue }
        if ($GrepKeywords -contains $w) { $at++; continue }
        if ($GrepWrappers -contains $w) {
            $afterWrapper = $true
            # timeout takes a duration before the command it runs: timeout 5 grep ...
            if ($w -eq 'timeout') { $wantDuration = $true }
            $at++; continue
        }
        if ($afterWrapper -and $w.StartsWith('-')) { $at++; continue }
        if ($wantDuration) { $wantDuration = $false; $at++; continue }
        break
    }
    if ($at -ge $Words.Count) { return }
    $leaf = ($Words[$at] -split '[\\/]')[-1]
    if ($GrepNames -notcontains $leaf) { return }

    $flags = ''
    if ($leaf -eq 'fgrep') { $flags += 'F' }
    $patterns = New-Object System.Collections.ArrayList
    $operands = New-Object System.Collections.ArrayList
    $patternGiven = $false
    $noMore = $false
    $j = $at + 1
    while ($j -lt $Words.Count) {
        $a = $Words[$j]
        if ($noMore) { [void]$operands.Add($a); $j++; continue }
        if ($a -eq '--') { $noMore = $true; $j++; continue }
        if ($a.StartsWith('--')) {
            $optName = $a; $optValue = $null
            $eq = $a.IndexOf('=')
            if ($eq -gt 0) { $optName = $a.Substring(0, $eq); $optValue = $a.Substring($eq + 1) }
            switch ($optName) {
                '--ignore-case'   { $flags += 'i' }
                '--fixed-strings' { $flags += 'F' }
                '--count'         { $flags += 'c' }
                '--regexp' {
                    if ($null -eq $optValue -and $j + 1 -lt $Words.Count) { $j++; $optValue = $Words[$j] }
                    if ($null -ne $optValue) { [void]$patterns.Add($optValue) }
                    $patternGiven = $true
                }
                '--file' {
                    if ($null -eq $optValue -and $j + 1 -lt $Words.Count) { $j++ }
                    $patternGiven = $true
                }
            }
            $j++; continue
        }
        if ($a.StartsWith('-') -and $a.Length -gt 1) {
            for ($k = 1; $k -lt $a.Length; $k++) {
                $c = [string]$a[$k]
                if ($GrepValueOpts.Contains($c)) {
                    $val = $a.Substring($k + 1)
                    if ($val.Length -eq 0 -and $j + 1 -lt $Words.Count) { $j++; $val = $Words[$j] }
                    if ($c -ceq 'e') { [void]$patterns.Add($val); $patternGiven = $true }
                    if ($c -ceq 'f') { $patternGiven = $true }
                    break
                }
                $flags += $c
            }
            $j++; continue
        }
        [void]$operands.Add($a); $j++
    }
    if (-not $patternGiven -and $operands.Count -gt 0) { [void]$patterns.Add($operands[0]) }
    $script:Grep = [pscustomobject]@{ Flags = $flags; Patterns = @($patterns) }
}

function Test-ShellRules {
    foreach ($pipe in $script:Pipelines) {
        $cmds = @($pipe)
        for ($ci = 0; $ci -lt $cmds.Count; $ci++) {
            Read-GrepCommand -Words @($cmds[$ci])
            if ($null -eq $script:Grep) { continue }
            $fl = $script:Grep.Flags
            $hasI = $fl.Contains('i')
            $hasC = $fl.Contains('c')
            if ($hasI -and $fl.Contains('F')) {
                Add-Hint -Seen 'grep with both -i and -F.' -Rule $RuleGrepCaseFixed
            }
            if ($hasC) { Add-Hint -Seen 'grep -c.' -Rule $RuleGrepCountLines }
            if (-not $hasI) {
                $counted = $hasC
                for ($later = $ci + 1; $later -lt $cmds.Count; $later++) {
                    $lw = @($cmds[$later])
                    if ($lw.Count -gt 0 -and (($lw[0] -split '[\\/]')[-1]) -eq 'wc') {
                        foreach ($x in $lw) { if ($x -cmatch '^-[A-Za-z]*l' -or $x -eq '--lines') { $counted = $true } }
                    }
                }
                if ($counted) { Add-Hint -Seen 'a count taken from a grep without -i.' -Rule $RuleGrepCountCase }
            }
            foreach ($pat in $script:Grep.Patterns) {
                if ([string]$pat -match ' ') { Add-Hint -Seen 'a grep pattern holding a space.' -Rule $RuleGrepPhrase; break }
            }
        }
    }
}

# A $? outside single quotes anywhere after a pipe that joins two stages.
function Test-PipeStatus {
    param([string]$Cmd)
    $seenPipe = $false
    $inSingle = $false
    $inDouble = $false
    for ($i = 0; $i -lt $Cmd.Length; $i++) {
        $ch = $Cmd[$i]
        if ($inSingle) { if ($ch -eq "'") { $inSingle = $false }; continue }
        if ($ch -eq '\') { $i++; continue }
        if ($ch -eq "'" -and -not $inDouble) { $inSingle = $true; continue }
        if ($ch -eq '"') { $inDouble = -not $inDouble; continue }
        if ($ch -eq '$' -and $i + 1 -lt $Cmd.Length -and $Cmd[$i + 1] -eq '?') {
            if ($seenPipe) { Add-Hint -Seen '$? read after a pipeline.' -Rule $RulePipeStatus; return }
            continue
        }
        if ($ch -eq '|' -and -not $inDouble) {
            $prev = if ($i -gt 0) { $Cmd[$i - 1] } else { [char]0 }
            $nxt = if ($i + 1 -lt $Cmd.Length) { $Cmd[$i + 1] } else { [char]0 }
            if ($nxt -eq '|') { $i++; continue }
            if ($prev -ne '|' -and $prev -ne '>') { $seenPipe = $true }
        }
    }
}

# --- main -------------------------------------------------------------------------------
try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }
    $hook = $raw | ConvertFrom-Json
} catch { exit 0 }
if ($null -eq $hook) { exit 0 }

try {
    $toolName = ''
    if ($hook.PSObject.Properties['tool_name']) { $toolName = [string]$hook.tool_name }
    if (-not $hook.PSObject.Properties['tool_input'] -or $null -eq $hook.tool_input) { exit 0 }
    $toolInput = $hook.tool_input
    $heading = $HeadingWrite

    if (@('Write', 'Edit', 'MultiEdit') -contains $toolName) {
        $filePath = ''
        if ($toolInput.PSObject.Properties['file_path']) { $filePath = [string]$toolInput.file_path }
        if (-not $filePath.EndsWith('.ps1', [System.StringComparison]::OrdinalIgnoreCase)) { exit 0 }
        $fullPath = ''
        try {
            if ($filePath -match '^([A-Za-z]:[\\/]|[\\/][\\/])') { $fullPath = [System.IO.Path]::GetFullPath($filePath) }
            elseif ($hook.PSObject.Properties['cwd'] -and ([string]$hook.cwd) -match '^([A-Za-z]:[\\/]|[\\/][\\/])') {
                $fullPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine([string]$hook.cwd, $filePath))
            }
        } catch { $fullPath = '' }

        Set-Judgement -Tool $toolName -ToolInput $toolInput -FullPath $fullPath
        if ($script:Ranges.Count -eq 0) { exit 0 }
        $tokens = $null; $errors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseInput($script:Judged, [ref]$tokens, [ref]$errors)
        if ($null -eq $ast) { exit 0 }
        # One walk of the tree, shared by the six rules.
        Set-NodeBag -Nodes @($ast.FindAll({ param($x) $true }, $true))
        Test-ReturnAndOutput
        Test-CountUnwrapped
        Test-ReturnCommaRewrapped
        Test-MergeUnderStop
        Test-FunctionNamedLikeAlias
        Test-ArrayLiteralPlus
    }
    elseif ($toolName -eq 'Bash' -or $toolName -eq 'PowerShell') {
        $heading = $HeadingCommand
        $commandText = ''
        if ($toolInput.PSObject.Properties['command']) { $commandText = [string]$toolInput.command }
        if ([string]::IsNullOrWhiteSpace($commandText)) { exit 0 }
        Split-Heredoc -Cmd $commandText
        Test-HeredocSpecial
        if ($toolName -eq 'Bash') {
            Split-ShellCommand -Cmd $script:ShellRest
            Test-ShellRules
            Test-PipeStatus -Cmd $script:ShellRest
        }
    }
    else { exit 0 }

    if ($script:Hints.Count -eq 0) { exit 0 }
    $text = $heading + "`n" + (@($script:Hints) -join "`n")
    if ($text.Length -gt $ContextCap) {
        $text = $text.Substring(0, $ContextCap - $CutLine.Length - 1) + "`n" + $CutLine
    }
    $out = [pscustomobject]@{
        hookSpecificOutput = [pscustomobject]@{
            hookEventName     = 'PreToolUse'
            additionalContext = $text
        }
    }
    [Console]::Out.Write(($out | ConvertTo-Json -Compress -Depth 4))
    exit 0
}
catch { exit 0 }
