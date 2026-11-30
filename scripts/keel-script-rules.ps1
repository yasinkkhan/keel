<#
    keel-script-rules.ps1 - repo-local PreToolUse hook that hands a session keel's
    PowerShell script rules when it writes a .ps1 outside this repo.

    Inside this repo the rules reach a session through .claude/rules/powershell-scripts.md,
    a rule file scoped to *.ps1 that Claude Code loads when a matching file is read or
    written. A session working from this repo also writes scripts elsewhere - scratch
    folders, a phase folder, a temporary directory - and that file does not load for those.
    This hook adds the same file's text to the session's context the first time an agent
    writes such a script, so the rules arrive before the script is run.

    Once per agent in a session: the marker
        %USERPROFILE%\.keel\markers\script-rules-<session_id>-<agent_id>.marker
    records the delivery. The main agent's payload carries no agent_id and is keyed as
    `main`; a subagent's carries its own, so each subagent gets the rules once too.

    It does nothing for a file inside this repo, for a file that is not a .ps1, or when the
    rules file is absent. It never refuses: no permissionDecision, no decision field, never
    exit 2. A payload that is not JSON, and any exception, exits 0 printing nothing.

    Known limits: the marker is written when the text is printed, so if the write is then
    refused, the agent is not sent the rules again in that session; and after a long
    session's context is compacted, the delivered text may be gone while the marker stays.
    A .ps1 written by a shell redirect is not seen at all.

    The added text is at most 10,000 characters, the documented cap on additionalContext.
    The rules file is meant to stay well under that; if it grows past, the text is cut and
    a last line names the file.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

$ErrorActionPreference = 'SilentlyContinue'

$ContextCap = 10000
$Heading = 'keel''s PowerShell script rules, from .claude/rules/powershell-scripts.md in the keel repo. They are shown once per agent in a session, because this .ps1 is outside the repo, where that file does not load on its own.'

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }
    $hook = $raw | ConvertFrom-Json
} catch { exit 0 }
if ($null -eq $hook) { exit 0 }

try {
    $toolName = ''
    if ($hook.PSObject.Properties['tool_name']) { $toolName = [string]$hook.tool_name }
    if (@('Write', 'Edit', 'MultiEdit') -notcontains $toolName) { exit 0 }
    if (-not $hook.PSObject.Properties['tool_input'] -or $null -eq $hook.tool_input) { exit 0 }

    $filePath = ''
    if ($hook.tool_input.PSObject.Properties['file_path']) { $filePath = [string]$hook.tool_input.file_path }
    if (-not $filePath.EndsWith('.ps1', [System.StringComparison]::OrdinalIgnoreCase)) { exit 0 }

    # A drive letter and a separator, or a UNC start. IsPathRooted is not enough: it calls a
    # bare 'C:' rooted, which then resolves against this process's own folder.
    $rooted = '^([A-Za-z]:[\\/]|[\\/][\\/])'
    $fullPath = ''
    if ($filePath -match $rooted) { $fullPath = [System.IO.Path]::GetFullPath($filePath) }
    elseif ($hook.PSObject.Properties['cwd'] -and ([string]$hook.cwd) -match $rooted) {
        $fullPath = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine([string]$hook.cwd, $filePath))
    }
    if ([string]::IsNullOrEmpty($fullPath)) { exit 0 }

    # This repo is the parent of this script's folder. GetFullPath on both sides turns '/'
    # into '\' and settles '..', and the comparison ignores case, as Windows paths do.
    $repoRoot = [System.IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot)).TrimEnd('\')
    if ([string]::Equals($fullPath, $repoRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
        $fullPath.StartsWith($repoRoot + '\', [System.StringComparison]::OrdinalIgnoreCase)) { exit 0 }

    $rulesPath = Join-Path $repoRoot '.claude\rules\powershell-scripts.md'
    if (-not (Test-Path -LiteralPath $rulesPath -PathType Leaf)) { exit 0 }

    $sessionKey = 'nosession'
    if ($hook.PSObject.Properties['session_id']) { $sessionKey = ([string]$hook.session_id) -replace '[^A-Za-z0-9_-]', '' }
    if ([string]::IsNullOrWhiteSpace($sessionKey)) { $sessionKey = 'nosession' }
    $agentKey = 'main'
    if ($hook.PSObject.Properties['agent_id']) { $agentKey = ([string]$hook.agent_id) -replace '[^A-Za-z0-9_-]', '' }
    if ([string]::IsNullOrWhiteSpace($agentKey)) { $agentKey = 'main' }

    $markerDir = Join-Path (Join-Path $env:USERPROFILE '.keel') 'markers'
    $marker = Join-Path $markerDir ("script-rules-{0}-{1}.marker" -f $sessionKey, $agentKey)
    if (Test-Path -LiteralPath $marker) { exit 0 }

    $rules = [System.IO.File]::ReadAllText($rulesPath, [System.Text.Encoding]::UTF8)
    $text = $Heading + "`n`n" + $rules.TrimEnd()
    if ($text.Length -gt $ContextCap) {
        $cut = "`n[Cut at the 10,000-character limit. Read the rest in $rulesPath.]"
        $text = $text.Substring(0, $ContextCap - $cut.Length) + $cut
    }

    $out = [pscustomobject]@{
        hookSpecificOutput = [pscustomobject]@{
            hookEventName     = 'PreToolUse'
            additionalContext = $text
        }
    }
    $json = $out | ConvertTo-Json -Compress -Depth 4

    # The console's code page would mangle any character outside ASCII on the way out, so
    # the text is written as UTF-8, and the encoding put back afterwards.
    $priorEncoding = $null
    try { $priorEncoding = [Console]::OutputEncoding; [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { $priorEncoding = $null }
    try { [Console]::Out.Write($json); [Console]::Out.Flush() }
    finally { if ($null -ne $priorEncoding) { try { [Console]::OutputEncoding = $priorEncoding } catch { } } }

    if (-not (Test-Path -LiteralPath $markerDir)) { New-Item -ItemType Directory -Path $markerDir -Force | Out-Null }
    Set-Content -LiteralPath $marker -Value ((Get-Date).ToString('s')) -Encoding ASCII
    exit 0
}
catch { exit 0 }
