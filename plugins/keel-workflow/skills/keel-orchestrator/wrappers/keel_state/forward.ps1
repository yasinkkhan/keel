# Passes a PowerShell command line on to the state tool written in Python, each argument as it came.
#
# Windows PowerShell 5.1 hands a native program its arguments without quoting the double quotes, the trailing
# backslashes or the empty strings in them, so this escapes each one by the rules Python reads them back with, and
# starts Python itself rather than through keel.cmd, where cmd would cut an argument at a line break.
#
# PowerShell hands a script -Name:value as two words, -Name and value, which the tool reads as the same thing.

# A quote inside is written twice and not as \", because PowerShell adds quotes of its own round an argument in which
# a space follows an even number of them.
function ConvertTo-NativeArgument([string]$NaText) {
    if ($NaText -ne '' -and $NaText -notmatch '[\s"]') { return $NaText }
    $naOut = [regex]::Replace($NaText, '(\\*)"', '$1$1""')
    $naOut = [regex]::Replace($naOut, '(\\+)$', '$1$1')
    return '"' + $naOut + '"'
}

# A name on the path proves nothing: Windows puts a python3 there that only opens its store. A name can also be a
# batch file that finds the real Python, which would read the arguments again, so Python is asked for its own path.
function Find-StatePython {
    $fpTest = 'import sys; sys.exit(sys.version_info < (3, 9))'
    foreach ($fpName in @('python3', 'python', 'py')) {
        $fpFound = @(Get-Command -Name $fpName -CommandType Application -ErrorAction SilentlyContinue)
        if ($fpFound.Count -eq 0) { continue }
        $fpExe = [string]$fpFound[0].Source
        $fpFirst = @(if ($fpName -eq 'py') { '-3' })
        try {
            $null = & $fpExe @fpFirst -I -S -c $fpTest 2>$null
            if ($LASTEXITCODE -ne 0) { continue }
            if ([System.IO.Path]::GetExtension($fpExe) -ne '.exe') {
                $fpExe = [string](& $fpExe @fpFirst -I -S -c 'import sys; print(sys.executable)' 2>$null)
                $fpFirst = @()
            }
        }
        catch { continue }
        return [pscustomobject]@{ Exe = $fpExe; First = $fpFirst }
    }
}

$fwPython = Find-StatePython
if ($null -eq $fwPython) {
    [Console]::Error.WriteLine("KEEL-STATE: keel's state tool needs Python 3.9 or newer, and none was found on the path. Install it and run this again.")
    exit 90
}

# Python's compiled files go to the user's own cache: the plugin's folder is not to be written to.
$fwFlags = @('-I', '-S', '-B')
if ($env:LOCALAPPDATA) { $fwFlags = @('-I', '-S', '-X', "pycache_prefix=$env:LOCALAPPDATA\keel\pycache") }

# Called with & and nothing after it, so that what the tool prints goes to whoever called this script.
$fwWords = @(@($fwPython.First) + $fwFlags + @("$PSScriptRoot\main.py") + @($args) | ForEach-Object { ConvertTo-NativeArgument ([string]$_) })
$fwExe = $fwPython.Exe
& $fwExe @fwWords
exit $LASTEXITCODE
