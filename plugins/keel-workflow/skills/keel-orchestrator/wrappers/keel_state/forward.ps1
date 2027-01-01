# Passes a PowerShell command line on to the state tool written in Python, each argument as it came.
#
# Windows PowerShell 5.1 hands a native program its arguments without quoting the double quotes, the trailing
# backslashes or the empty strings in them, so this escapes each one by the rules Python reads them back with, and
# starts Python itself rather than through keel.cmd, where cmd would cut an argument at a line break.
#
# PowerShell hands a script -Name:value as two words, -Name: and value, which the tool reads as the same thing.
#
# Inside a session a word can be a value of another type than text: $true after -Reopen:, or 1kb. The tool is told which
# ones were, with their value, so that it reads them as PowerShell's own options would. It is told as well which words
# that start with a dash were texts in quotes, which name no option: PowerShell marks the ones it read as names. A list
# is refused here, as there: no option takes one, and as text its parts would run together.
#
# This file works from the package's folder and from the folder above it.

# First, so that nothing is read or written: PowerShell 7 hands arguments on by other rules than the ones below.
if ($PSVersionTable.PSEdition -eq 'Core') { [Console]::Error.WriteLine("KEEL-STATE: $(Split-Path -Leaf $PSCommandPath) does not run under PowerShell 7 (this is PowerShell $($PSVersionTable.PSVersion)); it is written for Windows PowerShell 5.1. Nothing was read or written. Run the same command with powershell.exe: powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" <verb> ..."); exit 90 }

# A quote inside is written twice and not as \", because PowerShell adds quotes of its own round an argument in which
# a space follows an even number of them.
function ConvertTo-NativeArgument([string]$NaText) {
    if ($NaText -ne '' -and $NaText -notmatch '[\s"]') { return $NaText }
    $naOut = [regex]::Replace($NaText, '(\\*)"', '$1$1""')
    $naOut = [regex]::Replace($naOut, '(\\+)$', '$1$1')
    return '"' + $naOut + '"'
}

# A name on the path proves nothing: Windows puts a python3 there that only opens its store. What does start Python can
# be a batch file, which would read the arguments again, or a launcher (py, or the python3 that Python's own install
# manager puts there), which starts it as a program of its own and has been seen to lose the arguments once in a long
# while. So each name is asked for the path of the Python behind it, and that one is started. The names are gone
# through twice, for the same reason. The path comes as hex digits, which no code page changes.
function Find-StatePython {
    $fpTest = "import sys; sys.version_info < (3, 9) and sys.exit(1); print(sys.executable.encode('utf-16-le').hex())"
    foreach ($fpName in @('python3', 'python', 'py') * 2) {
        $fpFound = @(Get-Command -Name $fpName -CommandType Application -ErrorAction SilentlyContinue)
        if ($fpFound.Count -eq 0) { continue }
        $fpFirst = @(if ($fpName -eq 'py') { '-3' })
        try {
            $fpHex = [string](& ([string]$fpFound[0].Source) @fpFirst -I -S -c $fpTest 2>$null)
            if ($LASTEXITCODE -ne 0 -or $fpHex -notmatch '^([0-9a-f]{4})+$') { continue }
            $fpExe = -join ([regex]::Matches($fpHex, '(..)(..)') | ForEach-Object { [char][Convert]::ToInt32($_.Groups[2].Value + $_.Groups[1].Value, 16) })
            if (Test-Path -LiteralPath $fpExe -PathType Leaf) { return $fpExe }
        }
        catch { continue }
    }
}

$fwTyped = @()
$fwDashes = [char[]]@(0x2D, 0x2013, 0x2014, 0x2015)
for ($fwAt = 0; $fwAt -lt $args.Count; $fwAt++) {
    $fwValue = $args[$fwAt]
    if ($fwValue -is [array]) {
        $fwBefore = if ($fwAt -gt 0) { [string]$args[$fwAt - 1] } else { '' }
        $fwOf = if ($fwBefore -match '^-(\w+):?$') { " on parameter '$($Matches[1])'" } else { '' }
        [Console]::Error.WriteLine("KEEL-STATE: Cannot process argument transformation$fwOf. Cannot convert a list to one value. Put quotes round a text that holds a comma.")
        exit 1
    }
    if ($null -eq $fwValue) { $fwTyped += "$($fwAt):null" }
    elseif ($fwValue -is [switch]) { $fwTyped += "$($fwAt):$($fwValue.IsPresent)" }
    elseif ($fwValue -is [char] -and $fwDashes -notcontains $fwValue) { $fwTyped += "$($fwAt):$([int]$fwValue)" }
    elseif ($fwValue -is [string] -or $fwValue -is [char]) {
        # A line started with powershell.exe -File has no text of its own here, and no quotes to tell apart.
        if ($MyInvocation.Line -and "$fwValue" -ne '' -and $fwDashes -contains "$fwValue"[0] -and -not $fwValue.PSObject.Properties['<CommandParameterName>']) { $fwTyped += "$($fwAt):text" }
    }
    elseif ($fwValue -is [ValueType] -and ($fwValue -is [bool] -or $fwValue.GetType().IsPrimitive -or $fwValue -is [decimal])) {
        $fwTyped += "$($fwAt):$([System.Convert]::ToString($fwValue.PSObject.BaseObject, [System.Globalization.CultureInfo]::InvariantCulture))"
    }
}

$fwExe = Find-StatePython
if (-not $fwExe) {
    [Console]::Error.WriteLine("KEEL-STATE: keel's state tool needs Python 3.9 or newer, and none was found on the path. Install it and run this again.")
    exit 90
}

# Python's compiled files go to the user's own cache: the plugin's folder is not to be written to.
$fwFlags = @('-I', '-S', '-B')
if ($env:LOCALAPPDATA) { $fwFlags = @('-I', '-S', '-X', "pycache_prefix=$env:LOCALAPPDATA\keel\pycache") }

# The tool ends if this PowerShell is killed: Windows would leave it running, with its lock held.
$fwFlags += @('-X', "keel_parent=$PID")
if ($fwTyped.Count -gt 0) { $fwFlags += @('-X', "keel_typed=$($fwTyped -join ',')") }

$fwMain = "$PSScriptRoot\main.py"
if (-not (Test-Path -LiteralPath $fwMain)) { $fwMain = "$PSScriptRoot\keel_state\main.py" }

$fwWords = @($fwFlags + @($fwMain) + @($args) | ForEach-Object { ConvertTo-NativeArgument ([string]$_) })
if (($fwWords -join '').IndexOf([char]0) -ge 0) {
    [Console]::Error.WriteLine("KEEL-STATE: a text here holds a NUL character, and Windows would cut the command line there. Nothing was read or written.")
    exit 90
}

# Called with & and nothing after it, so that what the tool prints goes to whoever called this script. A program Windows
# does not start leaves the last exit code as it was, which is the 0 of the search above, so that is cleared first and
# the failure is told here.
$global:LASTEXITCODE = $null
try { & $fwExe @fwWords }
catch [System.Management.Automation.ApplicationFailedException], [System.Management.Automation.CommandNotFoundException] {
    $fwWhy = $_.Exception
    while ($fwWhy.InnerException) { $fwWhy = $fwWhy.InnerException }
    $fwSay = if ($fwWhy.NativeErrorCode -eq 206) { "the command line is longer than Windows allows, which is about 32,700 characters. Give a shorter text" } else { "Python could not be started: $($fwWhy.Message.TrimEnd('.'))" }
    [Console]::Error.WriteLine("KEEL-STATE: $fwSay. Nothing was read or written.")
    exit 90
}
if ($null -eq $LASTEXITCODE) { exit 90 }
exit $LASTEXITCODE
