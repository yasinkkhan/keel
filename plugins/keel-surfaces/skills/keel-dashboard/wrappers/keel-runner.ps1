<#
    keel-runner.ps1 - the part of keel-dashboard.ps1 that starts and drives Claude Code sessions.

    Functions only: keel-dashboard.ps1 loads it and calls it from its one loop. Run alone it does
    nothing. Below, "the server" is keel-dashboard.ps1.

    WHAT IT STARTS. For one item of one project, in the project's root:
      claude.exe -p --input-format stream-json --output-format stream-json --verbose
                 --permission-prompt-tool stdio
    with --session-id <new id> and --append-system-prompt <$KrInstruction>, or --resume <id> alone;
    --permission-mode, --model and --effort only where one was chosen; and --settings only where the
    settings file names servers to deny. A request names an item, never a text: the first message is
    'start phase <id>', 'resume <id>', 'close out <workstream>' or 'plan <workstream>'.

    WHAT MAY START. A phase the project names as next, or whose only reason is lower-first or tie;
    and 'close W<n>' or 'plan W<n>' where the project names that as next. Everything else is refused
    with the reasons the state tool gave, and so is everything in a project that is concluded, whose
    folder is missing, that was not read yet, or that shares its progress and lists this machine as
    no person's.

    WHO HAS A PROJECT OPEN. Claude Code keeps a file per open session in
    %USERPROFILE%\.claude\sessions\. One counts when its process is alive; where Windows does not
    give that process's start time, it counts as alive. It counts for the deepest known project
    folder that holds the session's folder. Only the .json files are read there, and of each only the
    process, the session, the folder, the entrypoint and the times.

    HOW IT ENDS. Each session runs in a Windows job object of its own, which Windows ends, with
    everything in it, when this process ends for any reason. No session is started without one.

    WHAT IT WRITES. %USERPROFILE%\.keel\dashboard\settings.json and nothing else: the last choices,
    one line per session started here (id, project, item, which first message, start time), and
    'denyServers', the names of MCP servers to keep out of every session, which the operator adds by
    hand. It is written to a temporary file beside it, then replaced. It holds no text of a session. A
    file that cannot be read is reported and never written over, and starts are refused meanwhile.
    What a session says is kept in memory only. Add-Type compiles the class below through a temporary
    folder of Windows PowerShell's own, which it empties again.

    KNOWN LIMITS.
      - Between a process starting and being put in its job there is a moment in which a server that
        is killed leaves that process running.
      - '--permission-prompt-tool stdio' is on no public page of Claude Code's; an update may change it.
      - A session on another machine, or run with another configuration folder, is not seen.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

# Every local is Kr-prefixed; the functions and values prefixed Kd are the server's.

$KrSource = @'
using System;
using System.Collections;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Management.Automation;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

// A number that is no plain integer keeps its own text, so that it is written back as it came.
public sealed class KeelNumber {
    public readonly string Text;
    public KeelNumber(string text) { Text = text; }
    public double Value { get { return double.Parse(Text, CultureInfo.InvariantCulture); } }
    public override string ToString() { return Text; }
}

// JSON to and from dictionaries, arrays, strings, long, bool and null. The framework's own reader
// throws on an object that holds a key named __type.
public static class KeelJson {
    sealed class Reader { public string S; public int I; }
    public static object Parse(string s) {
        Reader r = new Reader(); r.S = s;
        object v = Value(r, 0); Space(r);
        if (r.I != s.Length) throw new FormatException("text after the JSON value at " + r.I);
        return v;
    }
    static void Space(Reader r) { while (r.I < r.S.Length && (r.S[r.I] == ' ' || r.S[r.I] == '\t' || r.S[r.I] == '\n' || r.S[r.I] == '\r')) r.I++; }
    static Exception Bad(Reader r) { return new FormatException("not JSON at " + r.I); }
    static object Value(Reader r, int depth) {
        if (depth > 400) throw new FormatException("nested too deep");
        Space(r);
        if (r.I >= r.S.Length) throw Bad(r);
        char c = r.S[r.I];
        if (c == '"') return Str(r);
        if (c == '{') {
            Dictionary<string, object> d = new Dictionary<string, object>(StringComparer.Ordinal);
            r.I++; Space(r);
            if (r.I < r.S.Length && r.S[r.I] == '}') { r.I++; return d; }
            while (true) {
                Space(r);
                if (r.I >= r.S.Length || r.S[r.I] != '"') throw Bad(r);
                string k = Str(r); Space(r);
                if (r.I >= r.S.Length || r.S[r.I] != ':') throw Bad(r);
                r.I++; d[k] = Value(r, depth + 1); Space(r);
                if (r.I >= r.S.Length) throw Bad(r);
                if (r.S[r.I] == ',') { r.I++; continue; }
                if (r.S[r.I] == '}') { r.I++; return d; }
                throw Bad(r);
            }
        }
        if (c == '[') {
            List<object> a = new List<object>();
            r.I++; Space(r);
            if (r.I < r.S.Length && r.S[r.I] == ']') { r.I++; return a.ToArray(); }
            while (true) {
                a.Add(Value(r, depth + 1)); Space(r);
                if (r.I >= r.S.Length) throw Bad(r);
                if (r.S[r.I] == ',') { r.I++; continue; }
                if (r.S[r.I] == ']') { r.I++; return a.ToArray(); }
                throw Bad(r);
            }
        }
        if (string.CompareOrdinal(r.S, r.I, "true", 0, 4) == 0) { r.I += 4; return true; }
        if (string.CompareOrdinal(r.S, r.I, "false", 0, 5) == 0) { r.I += 5; return false; }
        if (string.CompareOrdinal(r.S, r.I, "null", 0, 4) == 0) { r.I += 4; return null; }
        int from = r.I;
        while (r.I < r.S.Length && "+-.0123456789eE".IndexOf(r.S[r.I]) >= 0) r.I++;
        string t = r.S.Substring(from, r.I - from);
        double number; long whole;
        if (!double.TryParse(t, NumberStyles.Float, CultureInfo.InvariantCulture, out number)) throw Bad(r);
        if (long.TryParse(t, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture, out whole) && whole.ToString(CultureInfo.InvariantCulture) == t) return whole;
        return new KeelNumber(t);
    }
    static string Str(Reader r) {
        StringBuilder b = new StringBuilder();
        r.I++;
        while (true) {
            if (r.I >= r.S.Length) throw Bad(r);
            char c = r.S[r.I++];
            if (c == '"') return b.ToString();
            if (c != '\\') { b.Append(c); continue; }
            if (r.I >= r.S.Length) throw Bad(r);
            c = r.S[r.I++];
            switch (c) {
                case 'n': b.Append('\n'); break;
                case 't': b.Append('\t'); break;
                case 'r': b.Append('\r'); break;
                case 'b': b.Append('\b'); break;
                case 'f': b.Append('\f'); break;
                case '"': case '\\': case '/': b.Append(c); break;
                case 'u':
                    int code;
                    if (r.I + 4 > r.S.Length || !int.TryParse(r.S.Substring(r.I, 4), NumberStyles.AllowHexSpecifier, CultureInfo.InvariantCulture, out code)) throw Bad(r);
                    b.Append((char)code); r.I += 4; break;
                default: throw Bad(r);
            }
        }
    }
    public static string Write(object v) { StringBuilder b = new StringBuilder(); Put(b, v, 0); return b.ToString(); }
    static void Put(StringBuilder b, object v, int depth) {
        if (depth > 420) throw new FormatException("nested too deep");
        PSObject p = v as PSObject;
        if (p != null) v = p.BaseObject;
        if (v == null) { b.Append("null"); return; }
        string s = v as string;
        if (s != null) { PutString(b, s); return; }
        if (v is bool) { b.Append((bool)v ? "true" : "false"); return; }
        if (v is KeelNumber) { b.Append(((KeelNumber)v).Text); return; }
        if (v is double) { b.Append(((double)v).ToString("R", CultureInfo.InvariantCulture)); return; }
        if (v is int || v is long || v is decimal || v is uint) { b.Append(Convert.ToString(v, CultureInfo.InvariantCulture)); return; }
        IDictionary d = v as IDictionary;
        if (d != null) {
            b.Append('{'); bool first = true;
            foreach (DictionaryEntry e in d) { if (!first) b.Append(','); first = false; PutString(b, e.Key.ToString()); b.Append(':'); Put(b, e.Value, depth + 1); }
            b.Append('}'); return;
        }
        IEnumerable a = v as IEnumerable;
        if (a != null) {
            b.Append('['); bool first = true;
            foreach (object x in a) { if (!first) b.Append(','); first = false; Put(b, x, depth + 1); }
            b.Append(']'); return;
        }
        PutString(b, v.ToString());
    }
    // ASCII only, so no encoding on the way can change a character.
    static void PutString(StringBuilder b, string s) {
        b.Append('"');
        foreach (char c in s) {
            if (c == '"') b.Append("\\\""); else if (c == '\\') b.Append("\\\\"); else if (c == '\n') b.Append("\\n");
            else if (c < ' ' || c > '~') b.Append("\\u").Append(((int)c).ToString("x4")); else b.Append(c);
        }
        b.Append('"');
    }
}

// One hosted process: in a job that ends with this one, its output read and its input written by
// threads of its own.
public sealed class KeelHosted {
    [StructLayout(LayoutKind.Sequential)] struct Basic { public long T1, T2; public uint Flags; public UIntPtr S1, S2; public uint N; public UIntPtr A; public uint P, C; }
    [StructLayout(LayoutKind.Sequential)] struct Extended { public Basic B; public ulong I1, I2, I3, I4, I5, I6; public UIntPtr M1, M2, M3, M4; }
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateJobObject(IntPtr security, string name);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool SetInformationJobObject(IntPtr job, int kind, ref Extended info, int length);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool TerminateJobObject(IntPtr job, uint code);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
    const uint EndWithLastHandle = 0x2000;

    readonly ConcurrentQueue<string> lines = new ConcurrentQueue<string>();
    readonly BlockingCollection<byte[]> input = new BlockingCollection<byte[]>();
    readonly StringBuilder error = new StringBuilder();
    Process process; IntPtr job; volatile bool outputDone; volatile bool errorDone;
    public int Id { get; private set; }
    public bool OutputDone { get { return outputDone; } }
    public bool ErrorDone { get { return errorDone; } }
    public bool Exited { get { return process.HasExited; } }
    public int ExitCode { get { return process.ExitCode; } }

    static IntPtr MakeJob() {
        IntPtr j = CreateJobObject(IntPtr.Zero, null);
        if (j == IntPtr.Zero) throw new InvalidOperationException("Windows made no job object (error " + Marshal.GetLastWin32Error() + "), so the session would outlive the dashboard");
        Extended e = new Extended(); e.B.Flags = EndWithLastHandle;
        if (!SetInformationJobObject(j, 9, ref e, Marshal.SizeOf(typeof(Extended)))) {
            int code = Marshal.GetLastWin32Error(); CloseHandle(j);
            throw new InvalidOperationException("Windows did not set the job object (error " + code + "), so the session would outlive the dashboard");
        }
        return j;
    }
    public static KeelHosted Start(ProcessStartInfo info) {
        KeelHosted h = new KeelHosted();
        h.job = MakeJob();
        try { h.process = Process.Start(info); } catch { CloseHandle(h.job); throw; }
        bool put = AssignProcessToJobObject(h.job, h.process.Handle);
        int code = Marshal.GetLastWin32Error();
        if (!put && !h.process.WaitForExit(200)) {
            try { h.process.Kill(); h.process.WaitForExit(5000); } catch { }
            CloseHandle(h.job);
            throw new InvalidOperationException("Windows did not put the session in its job object (error " + code + "), so it would outlive the dashboard");
        }
        h.Id = h.process.Id;
        Run(h.ReadOutput); Run(h.ReadError); Run(h.WriteInput);
        return h;
    }
    static void Run(ThreadStart what) { Thread t = new Thread(what); t.IsBackground = true; t.Start(); }
    void ReadOutput() {
        try { string l; while ((l = process.StandardOutput.ReadLine()) != null) lines.Enqueue(l); } catch { }
        outputDone = true;
    }
    void ReadError() {
        try {
            char[] part = new char[1024]; int n;
            while ((n = process.StandardError.Read(part, 0, part.Length)) > 0)
                lock (error) { error.Append(part, 0, n); if (error.Length > 8000) error.Remove(0, error.Length - 4000); }
        } catch { }
        errorDone = true;
    }
    void WriteInput() {
        Stream s = process.StandardInput.BaseStream;
        try { foreach (byte[] b in input.GetConsumingEnumerable()) { s.Write(b, 0, b.Length); s.Flush(); } } catch { }
        try { s.Close(); } catch { }
    }
    public string Next() { string l; return lines.TryDequeue(out l) ? l : null; }
    public bool HasLines { get { return !lines.IsEmpty; } }
    public string ErrorText() { lock (error) { return error.ToString(); } }
    public void Send(string line) { if (!input.IsAddingCompleted) input.Add(Encoding.UTF8.GetBytes(line + "\n")); }
    public void CloseInput() { input.CompleteAdding(); }
    // Ends what is left in the job, this process and whatever it started, and nothing else.
    public void Finish() {
        CloseInput();
        if (job != IntPtr.Zero) { TerminateJobObject(job, 1); CloseHandle(job); job = IntPtr.Zero; }
    }
}
'@

$KrHostError = ''
try { Add-Type -TypeDefinition $KrSource -ErrorAction Stop }
catch { $KrHostError = "the helper that runs sessions could not be compiled: $($_.Exception.Message)" }

$KrModes = @('manual', 'acceptEdits', 'auto', 'plan', 'dontAsk')
$KrEndSeconds = 10
$KrAskSeconds = 20
$KrCut = 8000
$KrSettingsFile = Join-Path $env:USERPROFILE '.keel\dashboard\settings.json'
$KrOpenFolder = Join-Path $env:USERPROFILE '.claude\sessions'
$KrInstruction = 'This session runs in the keel dashboard, a page in the operator''s browser, and not in a terminal or an editor. ' +
    'The operator reads your messages there and answers there. A question you write in a message, and one you ask with the AskUserQuestion tool, both reach them on the page, and so does each permission request. ' +
    'They cannot see a terminal, open a link to a local file from the page, or run a slash command here, so name files by their full path and give any command they must run themselves as text. ' +
    'When this session has to be started again, for example to load a new version of keel or to begin the next phase, tell them to press End on this session''s panel in the dashboard, and then Start or Continue beside the item there.'

# Sessions started here since the server started, by id, in the order they started.
$script:KrSessions = [ordered]@{}
$script:KrBusy = $false
# The offered choices: State is none, asking, read or failed.
$script:KrOffer = [pscustomobject]@{ State = 'none'; Models = @(); Error = $null; Run = $null; Started = [DateTime]::MinValue }

function New-KrAnswer {
    param([int]$KrCode, $KrDoc)
    return [pscustomobject]@{ Code = $KrCode; Doc = $KrDoc }
}
function New-KrRefusal {
    param([int]$KrCode, [string]$KrKind, [string]$KrText, $KrMore = $null)
    $krD = [ordered]@{ kind = $KrKind; error = $KrText }
    if ($null -ne $KrMore) { foreach ($krK in @($KrMore.Keys)) { $krD[$krK] = $KrMore[$krK] } }
    return (New-KrAnswer $KrCode $krD)
}
function Get-KrText { param($KrDict, [string]$KrName) if ($KrDict -is [System.Collections.IDictionary] -and $KrDict[$KrName] -is [string]) { return [string]$KrDict[$KrName] }; return '' }
function Get-KrNumber {
    param($KrDict, [string]$KrName)
    if ($KrDict -isnot [System.Collections.IDictionary]) { return [double]0 }
    $krV = $KrDict[$KrName]
    if ($krV -is [long]) { return [double]$krV }
    if ($null -ne $krV -and $krV.GetType().Name -eq 'KeelNumber') { return $krV.Value }
    return [double]0
}

# ---------------------------------------------------------------------------
# The settings file
# ---------------------------------------------------------------------------

# { Error; Doc }: Doc is a dictionary, empty when there is no file.
function Read-KrSettings {
    $krDoc = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([System.StringComparer]::Ordinal)
    if (-not [System.IO.File]::Exists($KrSettingsFile)) { return [pscustomobject]@{ Error = $null; Doc = $krDoc } }
    $krWhy = ''
    try {
        $krRead = [KeelJson]::Parse([System.IO.File]::ReadAllText($KrSettingsFile))
        if ($krRead -isnot [System.Collections.IDictionary]) { $krWhy = 'it does not hold a JSON object' }
        elseif ($krRead.ContainsKey('sessions') -and $krRead['sessions'] -isnot [array]) { $krWhy = '"sessions" is not a list' }
        elseif ($krRead.ContainsKey('choices') -and $krRead['choices'] -isnot [System.Collections.IDictionary]) { $krWhy = '"choices" is not an object' }
        elseif ($krRead.ContainsKey('denyServers') -and ($krRead['denyServers'] -isnot [array] -or @($krRead['denyServers'] | Where-Object { $_ -isnot [string] -or $_ -eq '' }).Count -gt 0)) { $krWhy = '"denyServers" is not a list of names' }
        else { $krDoc = $krRead }
    }
    catch { $krWhy = $(if ($null -ne $_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }) }
    if ($krWhy -ne '') { return [pscustomobject]@{ Error = "the dashboard's settings file, .keel\dashboard\settings.json in your user folder, cannot be read ($krWhy); mend or remove it"; Doc = $null } }
    return [pscustomobject]@{ Error = $null; Doc = $krDoc }
}

function Get-KrSettingsError { if ($KrHostError -ne '') { return $KrHostError }; return (Read-KrSettings).Error }

# One key to a line, and one session to a line, so that it can be edited by hand.
function Save-KrSettings {
    param($KrDoc)
    $krParts = @(foreach ($krK in @($KrDoc.Keys)) {
        $krV = $KrDoc[$krK]
        $krT = if ($krK -ceq 'sessions' -and @($krV).Count -gt 0) { "[`r`n    " + (@($krV | ForEach-Object { [KeelJson]::Write($_) }) -join ",`r`n    ") + "`r`n  ]" } else { [KeelJson]::Write($krV) }
        '  ' + [KeelJson]::Write([string]$krK) + ': ' + $krT
    })
    $krText = "{`r`n" + ($krParts -join ",`r`n") + "`r`n}`r`n"
    [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($KrSettingsFile))
    $krTemp = "$KrSettingsFile.$PID.tmp"
    try {
        [System.IO.File]::WriteAllText($krTemp, $krText, (New-Object System.Text.UTF8Encoding($false)))
        if ([System.IO.File]::Exists($KrSettingsFile)) { [System.IO.File]::Replace($krTemp, $KrSettingsFile, [System.Management.Automation.Language.NullString]::Value) }
        else { [System.IO.File]::Move($krTemp, $KrSettingsFile) }
    }
    finally { if ([System.IO.File]::Exists($krTemp)) { [System.IO.File]::Delete($krTemp) } }
}

function Get-KrLine {
    param($KrDoc, [string]$KrId)
    foreach ($krL in @($KrDoc['sessions'])) { if ($krL -is [System.Collections.IDictionary] -and (Get-KrText $krL 'id') -ceq $KrId) { return $krL } }
    return $null
}

# ---------------------------------------------------------------------------
# What may start
# ---------------------------------------------------------------------------

$KrReasonText = @{
    'concluded' = 'the project is concluded'; 'another-person' = 'it is another person''s'; 'no-run-order' = 'it has no run order'
    'waiting' = 'it is waiting on someone'; 'phase-need' = 'it needs'; 'workstream-need' = 'its workstream needs, or is'
    'replan-hold' = 'it is held by the re-plan'; 'merge-clash' = 'after a merge it clashes with'; 'unplaced' = 'no place in the order for'
    'tie' = 'it is tied with'; 'lower-first' = 'first comes'; 'unexplained' = 'the state tool gives no reason'
    'no-folder' = 'the project''s folder is missing'; 'not-read' = 'the project has not been read yet'
    'no-person' = 'this machine is registered as no person in the project; run join there'
    'unowned' = 'it belongs to nobody, so it is not named as next'; 'not-next' = 'it is not what the project names as next; next is'
    'finished' = 'it is finished'; 'no-item' = 'the last report holds no such item'
}
function New-KrReason { param([string]$KrKind, $KrIds = @()) return [ordered]@{ kind = $KrKind; ids = @($KrIds) } }
function Get-KrReasonText {
    param($KrReasons)
    return (@($KrReasons | ForEach-Object {
        $krT = $(if ($KrReasonText.ContainsKey([string]$_.kind)) { $KrReasonText[[string]$_.kind] } else { [string]$_.kind })
        ("$($_.kind): $krT " + (@($_.ids) -join ', ')).Trim()
    }) -join '; ')
}

# Reasons that hold for every item of a project; none means its items are looked at one by one.
function Get-KrProjectReasons {
    param($KrP)
    if (-not $KrP.RootExists) { return (New-KrReason 'no-folder') }
    if ($KrP.Concluded) { return (New-KrReason 'concluded') }
    if ($null -eq $KrP.Model) { return (New-KrReason 'not-read') }
    if ($KrP.Shared -and $null -eq $KrP.Model.me) { return (New-KrReason 'no-person') }
}

# Whether an item may start: { can; how; send; why }. An item is a phase id, 'close W<n>' or 'plan
# W<n>'. 'send' is the first message, and 'why' the reasons it may not, or what comes before it.
function Get-KrStart {
    param($KrP, [string]$KrItem)
    $krOut = [ordered]@{ can = $false; how = ''; send = ''; why = @() }
    $krWhy = @(Get-KrProjectReasons $KrP)
    if ($krWhy.Count -gt 0) { $krOut.why = $krWhy; return $krOut }
    $krModel = $KrP.Model
    $krNext = $krModel.next
    if ($KrItem -cmatch '^(close|plan) (W[0-9]+)$') {
        $krHow = $Matches[1]
        $krWs = $Matches[2]
        if ($null -ne $krNext -and $krNext.kind -ceq $krHow -and $krNext.id -ceq $krWs) {
            $krOut.can = $true
            $krOut.how = $krHow
            $krOut.send = $(if ($krHow -ceq 'close') { "close out $krWs" } else { "plan $krWs" })
        }
        elseif (@($krModel.unowned | Where-Object { $_.kind -ceq $krHow -and $_.id -ceq $krWs }).Count -gt 0) { $krOut.why = @(New-KrReason 'unowned') }
        elseif (@(Get-KrDerived $krModel | Where-Object { $_ -ceq $KrItem }).Count -eq 0) { $krOut.why = @(New-KrReason 'no-item') }
        else { $krOut.why = @(New-KrReason 'not-next' @($(if ($null -ne $krNext) { $krNext.id }))) }
        return $krOut
    }
    $krPhase = @($krModel.phases | Where-Object { $_.id -ceq $KrItem })
    $krOpen = @($krModel.unfinished | Where-Object { $_.id -ceq $KrItem })
    if ($krPhase.Count -eq 0) { $krOut.why = @(New-KrReason 'no-item'); return $krOut }
    if ($krOpen.Count -eq 0) { $krOut.why = @(New-KrReason 'finished'); return $krOut }
    $krOut.why = @($krOpen[0].reasons)
    if ($krOpen[0].next -or ($krOut.why.Count -eq 1 -and @('lower-first', 'tie') -ccontains $krOut.why[0].kind)) {
        $krOut.can = $true
        $krOut.how = $(if ($krPhase[0].stage -ceq 'planned') { 'start' } else { 'resume' })
        $krOut.send = $(if ($krOut.how -ceq 'start') { "start phase $KrItem" } else { "resume $KrItem" })
    }
    return $krOut
}

# The open workstreams with no unfinished phase, each as 'plan W<n>' (it has none) or 'close W<n>'.
function Get-KrDerived {
    param($KrModel)
    foreach ($krN in @($KrModel.nodes)) {
        if ($krN.role -cne 'workstream' -or @('DELIVERED', 'ABANDONED') -contains $krN.status) { continue }
        $krMine = @($KrModel.phases | Where-Object { $_.ws -ceq $krN.id })
        if ($krMine.Count -eq 0) { "plan $($krN.id)"; continue }
        if (@($krMine | Where-Object { @('delivered', 'abandoned', 'handed-over') -cnotcontains $_.stage }).Count -eq 0) { "close $($krN.id)" }
    }
}

# The same answers in the project's page data: 'start' on each unfinished phase, and 'derived'.
function Set-KrStarts {
    param($KrP)
    if ($null -eq $KrP.Model) { return }
    foreach ($krU in @($KrP.Model.unfinished)) { $krU['start'] = (Get-KrStart $KrP $krU.id) }
    $KrP.Model['derived'] = @(foreach ($krD in @(Get-KrDerived $KrP.Model)) { [ordered]@{ item = $krD; start = (Get-KrStart $KrP $krD) } })
}

# ---------------------------------------------------------------------------
# Who has a project open
# ---------------------------------------------------------------------------

# The name of the known project whose folder holds this one, the deepest where several do; '' if none.
function Get-KrProjectOf {
    param([string]$KrFolder)
    $krBest = ''
    $krLength = 0
    try { $krFull = [System.IO.Path]::GetFullPath($KrFolder).TrimEnd('\', '/') + '\' } catch { return '' }
    foreach ($krP in @($script:KdProjects.Values)) {
        if ([string]::IsNullOrWhiteSpace($krP.Root)) { continue }
        try { $krRoot = [System.IO.Path]::GetFullPath($krP.Root).TrimEnd('\', '/') + '\' } catch { continue }
        if ($krRoot.Length -gt $krLength -and $krFull.StartsWith($krRoot, [System.StringComparison]::OrdinalIgnoreCase)) { $krBest = $krP.Name; $krLength = $krRoot.Length }
    }
    return $krBest
}

# Does the process of a session file still run? An id used again by another program has another
# start time. A start time Windows does not give says yes.
function Test-KrAlive {
    param([int]$KrPid, [string]$KrStart)
    try { $krProc = [System.Diagnostics.Process]::GetProcessById($KrPid) } catch { return $false }
    try {
        if ($krProc.HasExited) { return $false }
        $krTime = $krProc.StartTime
        $krWant = [long]0
        if ($null -eq $krTime -or -not [long]::TryParse($KrStart, [ref]$krWant)) { return $true }
        return ([Math]::Abs($krTime.ToFileTimeUtc() - $krWant) -lt 10000000)
    }
    catch { return $true }
    finally { $krProc.Dispose() }
}

# Every open session on this machine: { Id; Pid; Project; Where; Started; Item }.
function Get-KrOpen {
    $krOut = @()
    $krSeen = @{}
    $krLines = (Read-KrSettings).Doc
    if ([System.IO.Directory]::Exists($KrOpenFolder)) {
        foreach ($krF in [System.IO.Directory]::GetFiles($KrOpenFolder, '*.json')) {
            $krD = $null
            for ($krTry = 0; $krTry -lt 4 -and $null -eq $krD; $krTry++) {
                try { $krD = [KeelJson]::Parse([System.IO.File]::ReadAllText($krF)) } catch { if (-not [System.IO.File]::Exists($krF)) { break }; Start-Sleep -Milliseconds 20 }
            }
            if ($krD -isnot [System.Collections.IDictionary]) { continue }
            $krPid = [int](Get-KrNumber $krD 'pid')
            $krId = Get-KrText $krD 'sessionId'
            if ($krPid -le 0 -or -not (Test-KrAlive $krPid ([string]$krD['procStart']))) { continue }
            $krWhere = 'program'
            $krEntry = Get-KrText $krD 'entrypoint'
            if ($krEntry -ceq 'cli') { $krWhere = 'terminal' } elseif ($krEntry -match 'vscode|jetbrains|ide|desktop') { $krWhere = 'editor' }
            $krItem = ''
            $krLine = $(if ($null -ne $krLines) { Get-KrLine $krLines $krId } else { $null })
            if ($null -ne $krLine -and $krWhere -ceq 'program') { $krWhere = 'page'; $krItem = Get-KrText $krLine 'item' }
            $krMs = Get-KrNumber $krD 'startedAt'
            $krSeen[$krId] = $true
            $krOut += [pscustomobject]@{ Id = $krId; Pid = $krPid; Project = (Get-KrProjectOf (Get-KrText $krD 'cwd')); Where = $krWhere; Item = $krItem
                Started = $(if ($krMs -gt 0) { [DateTimeOffset]::FromUnixTimeMilliseconds([long]$krMs).UtcDateTime.ToString('o') } else { $null }) }
        }
    }
    foreach ($krS in @($script:KrSessions.Values)) {
        if ($krS.Ended -or $krSeen.ContainsKey($krS.Id)) { continue }
        $krOut += [pscustomobject]@{ Id = $krS.Id; Pid = $krS.Run.Id; Project = $krS.Project; Where = 'page'; Item = $krS.Item; Started = $krS.Started }
    }
    return $krOut
}

# ---------------------------------------------------------------------------
# Starting a process
# ---------------------------------------------------------------------------

# An argument as Windows programs split a command line.
function ConvertTo-KrArgument {
    param([string]$KrText)
    if ($KrText -cmatch '^[A-Za-z0-9_./:=-]+$') { return $KrText }
    $krT = [regex]::Replace($KrText, '(\\*)"', '$1$1\"')
    return '"' + [regex]::Replace($krT, '(\\+)$', '$1$1') + '"'
}

function Find-KrClaude {
    if ($KdClaude -ne '') { return $KdClaude }
    foreach ($krDir in @(([string]$KdGiven['PATH']) -split ';')) {
        if ([string]::IsNullOrWhiteSpace($krDir)) { continue }
        try { $krExe = [System.IO.Path]::Combine($krDir.Trim('"'), 'claude.exe') } catch { continue }
        if ([System.IO.File]::Exists($krExe)) { return $krExe }
    }
    $krExe = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
    if ([System.IO.File]::Exists($krExe)) { return $krExe }
    return ''
}

# Starts Claude Code in a folder with the environment this server was given, less Claude Code's own
# variables, NO_COLOR and the two things PowerShell itself puts in (its execution policy, and the
# user's module folder in PSModulePath, which any PowerShell a session starts puts back).
function Start-KrProcess {
    param([string]$KrFolder, [string[]]$KrArguments)
    $krExe = Find-KrClaude
    if ($krExe -eq '') { throw 'claude.exe was found neither on the PATH nor in .local\bin of your user folder; install Claude Code, or start the dashboard with -Claude <path of claude.exe>' }
    $krPsi = New-Object System.Diagnostics.ProcessStartInfo
    $krPsi.FileName = $krExe
    $krPsi.Arguments = @($KrArguments | ForEach-Object { ConvertTo-KrArgument $_ }) -join ' '
    $krPsi.WorkingDirectory = $KrFolder
    $krPsi.UseShellExecute = $false
    $krPsi.CreateNoWindow = $true
    $krPsi.RedirectStandardInput = $true
    $krPsi.RedirectStandardOutput = $true
    $krPsi.RedirectStandardError = $true
    $krPsi.StandardOutputEncoding = New-Object System.Text.UTF8Encoding($false)
    $krPsi.StandardErrorEncoding = New-Object System.Text.UTF8Encoding($false)
    $krPsi.EnvironmentVariables.Clear()
    foreach ($krK in @($KdGiven.Keys)) {
        if ($krK -like 'CLAUDE*' -or $krK -eq 'NO_COLOR' -or $krK -eq 'PSExecutionPolicyPreference' -or $krK -eq '') { continue }
        $krV = [string]$KdGiven[$krK]
        if ($krK -eq 'PSModulePath') {
            # Empty where the user has no Documents folder: PowerShell then puts nothing in.
            $krDocs = [Environment]::GetFolderPath('MyDocuments')
            if ($krDocs -ne '') {
                $krOwn = Join-Path $krDocs 'WindowsPowerShell\Modules'
                $krV = @($krV -split ';' | Where-Object { $_.TrimEnd('\') -ne $krOwn }) -join ';'
            }
        }
        $krPsi.EnvironmentVariables[$krK] = $krV
    }
    return [KeelHosted]::Start($krPsi)
}
$KrBase = @('-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--permission-prompt-tool', 'stdio')

# ---------------------------------------------------------------------------
# The choices
# ---------------------------------------------------------------------------

function Start-KrAsking {
    if ($script:KrOffer.State -ceq 'asking' -or $script:KrOffer.State -ceq 'read') { return }
    if (([DateTime]::UtcNow - $script:KrOffer.Started).TotalSeconds -lt 60) { return }
    $script:KrOffer.Started = [DateTime]::UtcNow
    try {
        # Without the operator's plugins and hooks, which the list does not depend on, and leaving no session.
        $script:KrOffer.Run = Start-KrProcess $env:USERPROFILE (@($KrBase) + @('--safe-mode', '--no-session-persistence'))
        $script:KrOffer.Run.Send('{"type":"control_request","request_id":"choices","request":{"subtype":"initialize"}}')
        $script:KrOffer.State = 'asking'
        $script:KrOffer.Error = $null
    }
    catch { $script:KrOffer.State = 'failed'; $script:KrOffer.Error = Get-KrInner $_ }
}
function Get-KrInner { param($KrErr) $krE = $KrErr.Exception; while ($null -ne $krE.InnerException) { $krE = $krE.InnerException }; return [string]$krE.Message }

function Update-KrAsking {
    if ($script:KrOffer.State -cne 'asking') { return }
    $krRun = $script:KrOffer.Run
    $krWhy = ''
    while ($null -ne ($krL = $krRun.Next())) {
        $krM = $null
        try { $krM = [KeelJson]::Parse($krL) } catch { continue }
        if ((Get-KrText $krM 'type') -cne 'control_response') { continue }
        $krR = $krM['response']
        $krList = $(if ($krR -is [System.Collections.IDictionary] -and $krR['response'] -is [System.Collections.IDictionary]) { $krR['response']['models'] } else { $null })
        if ($krList -isnot [array]) { $krWhy = 'Claude Code answered without a list of models'; break }
        $script:KrOffer.Models = @(foreach ($krX in $krList) {
            $krValue = Get-KrText $krX 'value'
            if ($krValue -eq '' -or $krValue -ceq 'default') { continue }
            [ordered]@{ value = $krValue; name = (Get-KrText $krX 'displayName'); description = (Get-KrText $krX 'description')
                        efforts = @($krX['supportedEffortLevels'] | Where-Object { $_ -is [string] }) }
        })
        $script:KrOffer.State = 'read'
        break
    }
    if ($script:KrOffer.State -ceq 'asking' -and $krWhy -eq '') {
        if ($krRun.Exited -and $krRun.OutputDone -and -not $krRun.HasLines) { $krWhy = "Claude Code ended with exit code $($krRun.ExitCode) before it listed its models" }
        elseif (([DateTime]::UtcNow - $script:KrOffer.Started).TotalSeconds -gt $KrAskSeconds) { $krWhy = "Claude Code did not list its models within $KrAskSeconds s" }
        else { return }
    }
    if ($krWhy -ne '') { $script:KrOffer.State = 'failed'; $script:KrOffer.Error = $krWhy }
    $krRun.Finish()
    $script:KrOffer.Run = $null
}

# The effort levels offered beside a model, or beside "my settings" (every model's).
function Get-KrEfforts {
    param([string]$KrModel)
    $krOut = @()
    foreach ($krM in @($script:KrOffer.Models)) {
        if ($KrModel -ne '' -and $krM.value -cne $KrModel) { continue }
        foreach ($krE in @($krM.efforts)) { if ($krOut -cnotcontains $krE) { $krOut += $krE } }
    }
    return $krOut
}

# The three choices a request makes, checked against what is offered: { Error; Mode; Model; Effort }.
function Read-KrChoices {
    param($KrBody)
    $krOut = [pscustomobject]@{ Error = ''; Mode = ''; Model = ''; Effort = '' }
    foreach ($krN in @('mode', 'model', 'effort')) {
        if ($null -ne $KrBody[$krN] -and $KrBody[$krN] -isnot [string]) { $krOut.Error = "$krN must be a text"; return $krOut }
    }
    $krOut.Mode = Get-KrText $KrBody 'mode'
    $krOut.Model = Get-KrText $KrBody 'model'
    $krOut.Effort = Get-KrText $KrBody 'effort'
    $krRead = ($script:KrOffer.State -ceq 'read')
    if ($krOut.Mode -ne '' -and -not ($krRead -and $KrModes -ccontains $krOut.Mode)) { $krOut.Error = 'that mode is not offered' }
    elseif ($krOut.Model -ne '' -and @($script:KrOffer.Models | Where-Object { $_.value -ceq $krOut.Model }).Count -eq 0) { $krOut.Error = 'that model is not offered' }
    elseif ($krOut.Effort -ne '' -and @(Get-KrEfforts $krOut.Model) -cnotcontains $krOut.Effort) { $krOut.Error = 'that effort is not offered with that model' }
    return $krOut
}

function Set-KrChoices { param($KrDoc, $KrChosen) $KrDoc['choices'] = [ordered]@{ mode = $KrChosen.Mode; model = $KrChosen.Model; effort = $KrChosen.Effort } }

function Invoke-KrChoices {
    param($KrBody)
    if ($null -ne $KrBody['save']) {
        if ($KrBody['save'] -isnot [System.Collections.IDictionary]) { return (New-KrRefusal 400 'bad-request' 'save must be an object') }
        $krC = Read-KrChoices $KrBody['save']
        if ($krC.Error -ne '') { return (New-KrRefusal 400 'not-offered' $krC.Error) }
        $krSet = Read-KrSettings
        if ($null -ne $krSet.Error) { return (New-KrRefusal 409 'settings' $krSet.Error) }
        Set-KrChoices $krSet.Doc $krC
        Save-KrSettings $krSet.Doc
    }
    Start-KrAsking
    $krSet = Read-KrSettings
    $krLast = [ordered]@{ mode = ''; model = ''; effort = '' }
    if ($null -eq $krSet.Error) { foreach ($krN in @($krLast.Keys)) { $krLast[$krN] = Get-KrText $krSet.Doc['choices'] $krN } }
    $krRead = ($script:KrOffer.State -ceq 'read')
    return (New-KrAnswer 200 ([ordered]@{
        state = $script:KrOffer.State; error = $script:KrOffer.Error; settingsError = $krSet.Error
        modes = @(if ($krRead) { $KrModes }); models = @($script:KrOffer.Models); efforts = @(Get-KrEfforts ''); last = $krLast
    }))
}

# ---------------------------------------------------------------------------
# Sessions: starting and resuming
# ---------------------------------------------------------------------------

function Invoke-KrStart {
    param($KrBody, [bool]$KrResume)
    $krSet = Read-KrSettings
    $krId = ''
    if ($KrResume) {
        $krId = Get-KrText $KrBody 'id'
        if ($null -ne $krSet.Error) { return (New-KrRefusal 409 'settings' $krSet.Error) }
        $krLine = Get-KrLine $krSet.Doc $krId
        if ($null -eq $krLine) { return (New-KrRefusal 409 'not-listed' 'that session was not started from this dashboard, so it is not resumed here') }
        $krName = Get-KrText $krLine 'project'
        $krItem = Get-KrText $krLine 'item'
    }
    else {
        $krName = Get-KrText $KrBody 'project'
        $krItem = Get-KrText $KrBody 'item'
    }
    $krP = Find-KdProject $krName
    if ($null -eq $krP) { return (New-KrRefusal 404 'no-project' 'no such project') }
    $krChosen = Read-KrChoices $KrBody
    if ($krChosen.Error -ne '') { return (New-KrRefusal 400 'not-offered' $krChosen.Error) }
    if ($null -ne $krSet.Error) { return (New-KrRefusal 409 'settings' $krSet.Error) }

    $krMay = $null
    if ($KrResume) {
        if (-not $krP.RootExists) { return (New-KrRefusal 409 'not-startable' "it cannot be resumed: $(Get-KrReasonText @(New-KrReason 'no-folder'))" @{ why = @(New-KrReason 'no-folder') }) }
    }
    else {
        $krMay = Get-KrStart $krP $krItem
        if (-not $krMay.can) { return (New-KrRefusal 409 'not-startable' "$krItem cannot be started: $(Get-KrReasonText $krMay.why)" @{ why = $krMay.why }) }
    }

    $krOpen = @(Get-KrOpen)
    if ($KrResume) {
        $krHeld = @($krOpen | Where-Object { $_.Id -ceq $krId })
        if ($krHeld.Count -gt 0) { return (New-KrRefusal 409 'held' "that session is open in process $($krHeld[0].Pid); a session open twice loses messages" @{ pid = $krHeld[0].Pid; where = $krHeld[0].Where }) }
    }
    $krHere = @($krOpen | Where-Object { $_.Project -ceq $krP.Name })
    $krGo = ($KrBody['confirm'] -is [bool] -and $KrBody['confirm'])
    if ($krHere.Count -gt 0 -and -not $krGo) {
        $krList = @($krHere | ForEach-Object {
            [ordered]@{ session = $_.Id; pid = $_.Pid; where = $_.Where; startedAt = $_.Started; item = $_.Item
                        phase = $(if ($krP.SessLast.ContainsKey($_.Id)) { $krP.SessLast[$_.Id] } else { '' }) }
        })
        $krSaid = @($krList | ForEach-Object {
            $krOn = $(if ($_.item -ne '') { "on $($_.item)" } elseif ($_.phase -ne '') { "last moved $($_.phase)" } else { 'what it works on is not known' })
            "a session in $(if ($_.where -ceq 'page') { 'this dashboard' } elseif ($_.where -ceq 'editor') { 'an editor' } elseif ($_.where -ceq 'terminal') { 'a terminal' } else { 'another program' }), started $($_.startedAt), $krOn"
        }) -join '; '
        return (New-KrRefusal 409 'open' "this project is already open: $krSaid. Two sessions in one folder can overwrite each other's files." @{ open = $krList })
    }

    $krArgs = @($KrBase)
    if ($KrResume) { $krArgs += @('--resume', $krId) }
    else {
        $krId = [guid]::NewGuid().ToString()
        $krArgs += @('--session-id', $krId, '--append-system-prompt', $KrInstruction)
    }
    if ($krChosen.Mode -ne '') { $krArgs += @('--permission-mode', $krChosen.Mode) }
    if ($krChosen.Model -ne '') { $krArgs += @('--model', $krChosen.Model) }
    if ($krChosen.Effort -ne '') { $krArgs += @('--effort', $krChosen.Effort) }
    $krDeny = @($krSet.Doc['denyServers'] | Where-Object { $null -ne $_ })
    if ($krDeny.Count -gt 0) { $krArgs += @('--settings', [KeelJson]::Write([ordered]@{ deniedMcpServers = @($krDeny | ForEach-Object { [ordered]@{ serverName = [string]$_ } }) })) }

    $krAt = [DateTime]::UtcNow.ToString('o')
    if (-not $KrResume) {
        $krKept = @($krSet.Doc['sessions'] | Where-Object { $null -ne $_ })
        $krSet.Doc['sessions'] = @($krKept) + @([ordered]@{ id = $krId; project = $krP.Name; item = $krItem; message = $krMay.how; startedAt = $krAt })
        $krBefore = $krSet.Doc['choices']
        # With no list read only "my settings" can be asked for, which is then no choice to remember.
        if ($script:KrOffer.State -ceq 'read') { Set-KrChoices $krSet.Doc $krChosen }
        try { Save-KrSettings $krSet.Doc }
        catch { return (New-KrRefusal 409 'settings' "the dashboard's settings file could not be written: $(Get-KrInner $_)") }
    }
    try { $krRun = Start-KrProcess $krP.Root $krArgs }
    catch {
        $krWhy = Get-KrInner $_
        if (-not $KrResume) {
            $krSet.Doc['sessions'] = @($krKept)
            if ($null -eq $krBefore) { [void]$krSet.Doc.Remove('choices') } else { $krSet.Doc['choices'] = $krBefore }
            try { Save-KrSettings $krSet.Doc } catch { [Console]::Error.WriteLine("keel-dashboard: the settings file could not be put back: $(Get-KrInner $_)") }
        }
        return (New-KrRefusal 409 'not-started' "no session was started: $krWhy")
    }
    # Assigned in the branch: an 'if' used as a value would unroll the list.
    $krEvents = New-Object 'System.Collections.Generic.List[string]'
    if ($script:KrSessions.Contains($krId)) { $krEvents = $script:KrSessions[$krId].Events }
    $krS = [pscustomobject]@{
        Id = $krId; Project = $krP.Name; Item = $krItem; Run = $krRun; Started = $krAt; Events = $krEvents
        Turn = $false; Pending = [ordered]@{}; Mode = $krChosen.Mode; Chosen = $krChosen; Model = ''; Servers = @(); Cost = $null
        Context = $null; Window = $null; LastResponse = $null; CacheSeconds = $null; LastError = ''
        EndAsked = $null; Stopped = $false; ExitSeen = $null; Ended = $false; Code = $null; Error = $null
    }
    if ($script:KrSessions.Contains($krId)) { $script:KrSessions.Remove($krId) }
    $script:KrSessions[$krId] = $krS
    if ($KrResume) { Add-KrEvent $krS 'resumed' ([ordered]@{}) }
    else { Send-KrMessage $krS $krMay.send }
    return (New-KrAnswer 200 ([ordered]@{ id = $krId; project = $krP.Name; ref = $krP.Ref; item = $krItem; sent = $(if ($KrResume) { '' } else { $krMay.send }) }))
}

# ---------------------------------------------------------------------------
# Sessions: what they say
# ---------------------------------------------------------------------------

function Add-KrEvent {
    param($KrS, [string]$KrKind, $KrMore)
    $krD = [ordered]@{ n = $KrS.Events.Count + 1; at = [DateTime]::UtcNow.ToString('o'); kind = $KrKind }
    foreach ($krK in @($KrMore.Keys)) { $krD[$krK] = $KrMore[$krK] }
    $KrS.Events.Add([KeelJson]::Write($krD))
}
function Send-KrMessage {
    param($KrS, [string]$KrText)
    Add-KrEvent $KrS 'sent' ([ordered]@{ text = $KrText })
    $KrS.Turn = $true
    $KrS.Run.Send([KeelJson]::Write([ordered]@{ type = 'user'; message = [ordered]@{ role = 'user'; content = $KrText } }))
}
function Send-KrControl {
    param($KrS, $KrRequest)
    $KrS.Run.Send([KeelJson]::Write([ordered]@{ type = 'control_request'; request_id = [guid]::NewGuid().ToString('N'); request = $KrRequest }))
}
function Get-KrMode { param([string]$KrName) if ($KrName -ceq 'default') { return 'manual' }; return $KrName }
function Set-KrMode {
    param($KrS, [string]$KrName)
    $krM = Get-KrMode $KrName
    if ($krM -eq '' -or $krM -ceq $KrS.Mode) { return }
    $KrS.Mode = $krM
    Add-KrEvent $KrS 'mode' ([ordered]@{ mode = $krM })
}

# The text of a tool's result: a text, or a list of parts.
function Get-KrResultText {
    param($KrContent)
    if ($KrContent -is [string]) { return $KrContent }
    return (@(foreach ($krB in @($KrContent)) {
        if ($krB -isnot [System.Collections.IDictionary]) { continue }
        if ($krB['text'] -is [string]) { $krB['text'] } else { '[' + (Get-KrText $krB 'type') + ']' }
    }) -join "`n")
}

function Read-KrBlocks {
    param($KrS, $KrM, [string]$KrFrom)
    $krMessage = $KrM['message']
    if ($krMessage -isnot [System.Collections.IDictionary]) { return }
    $krParent = Get-KrText $KrM 'parent_tool_use_id'
    $krParts = $krMessage['content']
    if ($krParts -is [string]) { $krParts = @([ordered]@{ type = 'text'; text = $krParts }) }
    foreach ($krB in @($krParts)) {
        if ($krB -isnot [System.Collections.IDictionary]) { continue }
        $krD = [ordered]@{}
        if ($krParent -ne '') { $krD['parent'] = $krParent }
        switch -CaseSensitive (Get-KrText $krB 'type') {
            'text' {
                $krD['text'] = Get-KrText $krB 'text'
                # Text on the user's side that this server did not send: a skill's text, an interrupt's note.
                Add-KrEvent $KrS $(if ($KrFrom -ceq 'assistant') { 'text' } else { 'inserted' }) $krD
            }
            'tool_use' {
                $krD['tool'] = Get-KrText $krB 'id'
                $krD['name'] = Get-KrText $krB 'name'
                $krJ = [KeelJson]::Write($krB['input'])
                if ($krJ.Length -gt $KrCut) { $krD['inputText'] = $krJ.Substring(0, $KrCut); $krD['left'] = $krJ.Length - $KrCut } else { $krD['input'] = $krB['input'] }
                Add-KrEvent $KrS 'tool' $krD
            }
            'tool_result' {
                $krD['tool'] = Get-KrText $krB 'tool_use_id'
                $krD['failed'] = ($krB['is_error'] -is [bool] -and $krB['is_error'])
                $krT = [string](Get-KrResultText $krB['content'])
                $krD['left'] = [Math]::Max(0, $krT.Length - $KrCut)
                $krD['text'] = $(if ($krT.Length -gt $KrCut) { $krT.Substring(0, $KrCut) } else { $krT })
                Add-KrEvent $KrS 'tool-result' $krD
            }
        }
    }
}

function Read-KrOutput {
    param($KrS, [string]$KrLine)
    if ($KrLine.Trim() -eq '') { return }
    $krM = $null
    try { $krM = [KeelJson]::Parse($KrLine) } catch { $krM = $null }
    if ($krM -isnot [System.Collections.IDictionary]) { Add-KrEvent $KrS 'note' ([ordered]@{ text = $KrLine }); return }
    switch -CaseSensitive (Get-KrText $krM 'type') {
        'system' {
            $krSub = Get-KrText $krM 'subtype'
            if ($krSub -ceq 'init') {
                $KrS.Turn = $true
                $KrS.Model = Get-KrText $krM 'model'
                $KrS.Servers = @(foreach ($krX in @($krM['mcp_servers'])) { if ($krX -is [System.Collections.IDictionary]) { [ordered]@{ name = (Get-KrText $krX 'name'); status = (Get-KrText $krX 'status') } } })
                Set-KrMode $KrS (Get-KrText $krM 'permissionMode')
            }
            elseif ($krSub -ceq 'status') { Set-KrMode $KrS (Get-KrText $krM 'permissionMode') }
            elseif ($krSub -ceq 'compact_boundary') { Add-KrEvent $KrS 'compacted' ([ordered]@{}) }
            elseif ($krSub -ceq 'local_command_output') { Add-KrEvent $KrS 'note' ([ordered]@{ text = (Get-KrText $krM 'content') }) }
        }
        'assistant' {
            # A subagent has a cache of its own, so its responses say nothing of this conversation's.
            if ((Get-KrText $krM 'parent_tool_use_id') -eq '' -and $krM['message'] -is [System.Collections.IDictionary]) {
                $KrS.LastResponse = [DateTime]::UtcNow.ToString('o')
                $krU = $krM['message']['usage']
                $krN = (Get-KrNumber $krU 'input_tokens') + (Get-KrNumber $krU 'cache_read_input_tokens') + (Get-KrNumber $krU 'cache_creation_input_tokens')
                if ($krN -gt 0) { $KrS.Context = [long]$krN }
                # How long the cache written by this response lives; one that wrote none leaves what is known.
                $krC = $(if ($krU -is [System.Collections.IDictionary]) { $krU['cache_creation'] } else { $null })
                if ((Get-KrNumber $krC 'ephemeral_1h_input_tokens') -gt 0) { $KrS.CacheSeconds = 3600 }
                elseif ((Get-KrNumber $krC 'ephemeral_5m_input_tokens') -gt 0) { $KrS.CacheSeconds = 300 }
            }
            Read-KrBlocks $KrS $krM 'assistant'
        }
        'user' { Read-KrBlocks $KrS $krM 'user' }
        'result' {
            $KrS.Turn = $false
            $krBad = ($krM['is_error'] -is [bool] -and $krM['is_error'])
            $krWhy = @(@($krM['errors']) | Where-Object { $_ -is [string] }) -join '; '
            if ($krBad -and $krWhy -eq '') { $krWhy = Get-KrText $krM 'result' }
            if ($null -ne $krM['total_cost_usd']) { $KrS.Cost = $krM['total_cost_usd'] }
            if ($krM['modelUsage'] -is [System.Collections.IDictionary]) {
                $krMine = $krM['modelUsage'][$KrS.Model]
                if ($null -ne $krMine) { $KrS.Window = [long](Get-KrNumber $krMine 'contextWindow') }
            }
            $KrS.LastError = $(if ($krBad) { $(if ($krWhy -ne '') { $krWhy } else { Get-KrText $krM 'subtype' }) } else { '' })
            Add-KrEvent $KrS 'result' ([ordered]@{ outcome = (Get-KrText $krM 'subtype'); failed = $krBad; error = $krWhy; cost = $KrS.Cost })
        }
        'control_request' {
            $krId = Get-KrText $krM 'request_id'
            $krR = $krM['request']
            if ((Get-KrText $krR 'subtype') -ceq 'can_use_tool') {
                $krKind = $(if ((Get-KrText $krR 'tool_name') -ceq 'AskUserQuestion') { 'question' } else { 'permission' })
                $KrS.Pending[$krId] = [pscustomobject]@{ Kind = $krKind; Request = $krR }
                # Whole, however long: the operator is asked to allow it.
                Add-KrEvent $KrS $krKind ([ordered]@{ request = $krId; name = (Get-KrText $krR 'tool_name'); tool = (Get-KrText $krR 'tool_use_id'); about = (Get-KrText $krR 'description'); input = $krR['input'] })
            }
            else {
                $KrS.Run.Send([KeelJson]::Write([ordered]@{ type = 'control_response'; response = [ordered]@{ subtype = 'error'; request_id = $krId; error = 'the keel dashboard does not answer this kind of request' } }))
                Add-KrEvent $KrS 'note' ([ordered]@{ text = "Claude Code asked for something the dashboard does not answer: $(Get-KrText $krR 'subtype')" })
            }
        }
        'control_cancel_request' {
            $krId = Get-KrText $krM 'request_id'
            if ($KrS.Pending.Contains($krId)) { $KrS.Pending.Remove($krId); Add-KrEvent $KrS 'withdrawn' ([ordered]@{ request = $krId }) }
        }
        'control_response' {
            $krR = $krM['response']
            if ((Get-KrText $krR 'subtype') -ceq 'error') { Add-KrEvent $KrS 'note' ([ordered]@{ text = "Claude Code refused: $(Get-KrText $krR 'error')" }) }
            elseif ($krR -is [System.Collections.IDictionary] -and $krR['response'] -is [System.Collections.IDictionary]) { Set-KrMode $KrS (Get-KrText $krR['response'] 'mode') }
        }
    }
}

function Close-KrSession {
    param($KrS)
    $KrS.Code = $KrS.Run.ExitCode
    if ($null -eq $KrS.EndAsked -and $KrS.Code -ne 0) {
        $krLast = @(($KrS.Run.ErrorText() -split "`r?`n") | Where-Object { $_.Trim() -ne '' } | Select-Object -Last 1)
        $KrS.Error = $(if ($krLast.Count -gt 0) { ([string]$krLast[0]).Trim() } elseif ($KrS.LastError -ne '') { $KrS.LastError } else { "Claude Code ended with exit code $($KrS.Code)" })
    }
    foreach ($krId in @($KrS.Pending.Keys)) { $KrS.Pending.Remove($krId); Add-KrEvent $KrS 'withdrawn' ([ordered]@{ request = [string]$krId }) }
    $KrS.Turn = $false
    $KrS.Ended = $true
    $KrS.Run.Finish()
    Add-KrEvent $KrS 'ended' ([ordered]@{ code = $KrS.Code; asked = ($null -ne $KrS.EndAsked); stopped = $KrS.Stopped; error = $KrS.Error })
}

# One pass of the server's loop: at most 150 ms of reading, the sessions in turn. KrBusy says that
# lines are left, so the loop comes back at once.
function Update-KrSessions {
    if ($KrHostError -ne '') { return }
    Update-KrAsking
    $krClock = [System.Diagnostics.Stopwatch]::StartNew()
    $krLive = @($script:KrSessions.Values | Where-Object { -not $_.Ended })
    $script:KrBusy = $true
    while ($script:KrBusy -and $krClock.ElapsedMilliseconds -lt 150) {
        $script:KrBusy = $false
        foreach ($krS in $krLive) {
            for ($krI = 0; $krI -lt 10; $krI++) {
                $krL = $krS.Run.Next()
                if ($null -eq $krL) { break }
                try { Read-KrOutput $krS $krL }
                catch {
                    [Console]::Error.WriteLine("keel-dashboard: a line of a session could not be read: $($_.Exception.Message)")
                    Add-KrEvent $krS 'note' ([ordered]@{ text = 'A message of this session could not be read by the dashboard.' })
                }
            }
            if ($krS.Run.HasLines) { $script:KrBusy = $true }
        }
    }
    foreach ($krS in $krLive) {
        $krNow = [DateTime]::UtcNow
        if ($krS.Run.Exited) {
            if ($null -eq $krS.ExitSeen) { $krS.ExitSeen = $krNow }
            # A process it left behind can hold its output open; that is waited on for 2 s.
            if (-not $krS.Run.HasLines -and (($krS.Run.OutputDone -and $krS.Run.ErrorDone) -or ($krNow - $krS.ExitSeen).TotalSeconds -gt 2)) { Close-KrSession $krS }
        }
        elseif ($null -ne $krS.EndAsked -and -not $krS.Stopped -and ($krNow - $krS.EndAsked).TotalSeconds -gt $KrEndSeconds) {
            $krS.Stopped = $true
            $krS.Run.Finish()
        }
    }
}

# ---------------------------------------------------------------------------
# Sessions: what the page is told and asks
# ---------------------------------------------------------------------------

function Get-KrStatus {
    param($KrS)
    if ($KrS.Ended) { return 'ended' }
    if ($KrS.Pending.Count -gt 0) { return [string]$KrS.Pending[0].Kind }
    if ($KrS.Turn) { return 'working' }
    return 'reply'
}
function Get-KrRef { param([string]$KrName) $krP = Find-KdProject $KrName; if ($null -ne $krP) { return $krP.Ref }; return '' }

# For the overview: every session started here, and nothing any of them said.
function Get-KrOverview {
    return @(foreach ($krS in @($script:KrSessions.Values)) {
        [ordered]@{ id = $krS.Id; project = $krS.Project; ref = (Get-KrRef $krS.Project); item = $krS.Item; status = (Get-KrStatus $krS); startedAt = $krS.Started; code = $krS.Code }
    })
}

# One session as JSON text: its status, and its events after a number.
function Get-KrSessionJson {
    param($KrS, [int]$KrSince)
    $krD = [ordered]@{
        id = $KrS.Id; project = $KrS.Project; ref = (Get-KrRef $KrS.Project); item = $KrS.Item; startedAt = $KrS.Started; status = (Get-KrStatus $KrS)
        mode = $KrS.Mode; model = $KrS.Model
        chosen = [ordered]@{ mode = $KrS.Chosen.Mode; model = $KrS.Chosen.Model; effort = $KrS.Chosen.Effort }
        servers = @($KrS.Servers); cost = $KrS.Cost; context = $KrS.Context; window = $KrS.Window; lastResponseAt = $KrS.LastResponse; cacheSeconds = $KrS.CacheSeconds
        waiting = @($KrS.Pending.Keys | ForEach-Object { [string]$_ })
        ended = $(if ($KrS.Ended) { [ordered]@{ code = $KrS.Code; asked = ($null -ne $KrS.EndAsked); stopped = $KrS.Stopped; error = $KrS.Error } } else { $null })
        ending = ($null -ne $KrS.EndAsked -and -not $KrS.Ended); last = $KrS.Events.Count; at = [DateTime]::UtcNow.ToString('o')
    }
    $krText = [KeelJson]::Write($krD)
    $krFrom = [Math]::Min([Math]::Max(0, $KrSince), $KrS.Events.Count)
    return $krText.Substring(0, $krText.Length - 1) + ',"events":[' + [string]::Join(',', $KrS.Events.GetRange($krFrom, $KrS.Events.Count - $krFrom)) + ']}'
}

function Invoke-KrAnswer {
    param($KrS, $KrBody)
    $krId = Get-KrText $KrBody 'request'
    if ($krId -eq '' -or -not $KrS.Pending.Contains($krId)) { return (New-KrRefusal 409 'not-waiting' 'that request is not waiting: it was answered, withdrawn, or is another session''s') }
    if ($KrBody['allow'] -isnot [bool]) { return (New-KrRefusal 400 'bad-request' 'allow must be true or false') }
    $krAsk = $KrS.Pending[$krId]
    $krInput = $krAsk.Request['input']
    $krSaid = [ordered]@{ request = $krId; allowed = $KrBody['allow'] }
    if (-not $KrBody['allow']) {
        $krWords = Get-KrText $KrBody 'message'
        if ($krWords.Trim() -eq '') { $krWords = 'The operator said no.' }
        $krReply = [ordered]@{ behavior = 'deny'; message = $krWords }
        $krSaid['message'] = $krWords
    }
    else {
        if ($krAsk.Kind -ceq 'question') {
            $krGiven = $KrBody['answers']
            $krWant = @(@($krInput['questions']) | ForEach-Object { Get-KrText $_ 'question' })
            if ($krGiven -isnot [System.Collections.IDictionary]) { return (New-KrRefusal 400 'bad-request' 'answers must hold an answer for each question, by its text') }
            $krAnswers = [ordered]@{}
            foreach ($krQ in $krWant) {
                # Several choices are one text, joined as Claude Code takes them.
                $krA = @($krGiven[$krQ] | Where-Object { $_ -is [string] -and $_.Trim() -ne '' }) -join ', '
                if ($krA -eq '') { return (New-KrRefusal 400 'bad-request' "there is no answer to: $krQ") }
                $krAnswers[$krQ] = $krA
            }
            foreach ($krQ in @($krGiven.Keys)) { if ($krWant -cnotcontains $krQ) { return (New-KrRefusal 400 'bad-request' 'an answer names a question that was not asked') } }
            $krFull = [ordered]@{}
            foreach ($krK in @($krInput.Keys)) { $krFull[$krK] = $krInput[$krK] }
            $krFull['answers'] = $krAnswers
            $krInput = $krFull
            $krSaid['answers'] = $krAnswers
        }
        $krReply = [ordered]@{ behavior = 'allow'; updatedInput = $krInput }
    }
    $KrS.Pending.Remove($krId)
    $KrS.Run.Send([KeelJson]::Write([ordered]@{ type = 'control_response'; response = [ordered]@{ subtype = 'success'; request_id = $krId; response = $krReply } }))
    Add-KrEvent $KrS 'answered' $krSaid
    return (New-KrAnswer 200 ([ordered]@{ ok = $true }))
}

# The routes, each with its body's cap in bytes.
$KrRoutes = @{
    '/api/choices' = 4096; '/api/session/start' = 4096; '/api/session/resume' = 4096; '/api/session/read' = 4096
    '/api/session/reply' = 1048576; '/api/session/answer' = 262144; '/api/session/interrupt' = 4096
    '/api/session/mode' = 4096; '/api/session/end' = 4096
}

# Answers one guarded request; the server has checked the key, the Origin, the type and the cap.
function Invoke-KrRoute {
    param($KrCtx, [string]$KrPath, [string]$KrText)
    $krR = $null
    if ($KrHostError -ne '') { Send-KdJson $KrCtx 409 ([string](ConvertTo-Json -Compress -InputObject ([ordered]@{ kind = 'no-helper'; error = $KrHostError }))); return }
    $krBody = $null
    try { $krBody = [KeelJson]::Parse($KrText) } catch { $krBody = $null }
    if ($krBody -isnot [System.Collections.IDictionary]) { $krR = New-KrRefusal 400 'bad-request' 'the body must be a JSON object' }
    elseif ($KrPath -ceq '/api/choices') { $krR = Invoke-KrChoices $krBody }
    elseif ($KrPath -ceq '/api/session/start') { $krR = Invoke-KrStart $krBody $false }
    elseif ($KrPath -ceq '/api/session/resume') { $krR = Invoke-KrStart $krBody $true }
    else {
        $krId = Get-KrText $krBody 'id'
        $krS = $(if ($krId -ne '' -and $script:KrSessions.Contains($krId)) { $script:KrSessions[$krId] } else { $null })
        if ($null -eq $krS) { $krR = New-KrRefusal 404 'no-session' 'this dashboard runs no such session' }
        elseif ($KrPath -ceq '/api/session/read') {
            Send-KdJson $KrCtx 200 (Get-KrSessionJson $krS ([int][Math]::Min(2147483647, (Get-KrNumber $krBody 'since'))))
            return
        }
        elseif ($krS.Ended -or $null -ne $krS.EndAsked) { $krR = New-KrRefusal 409 'ended' 'that session has ended' }
        elseif ($KrPath -ceq '/api/session/reply') {
            $krT = Get-KrText $krBody 'text'
            if ($krT.Trim() -eq '') { $krR = New-KrRefusal 400 'bad-request' 'the reply is empty' }
            else { Send-KrMessage $krS $krT; $krR = New-KrAnswer 200 ([ordered]@{ ok = $true }) }
        }
        elseif ($KrPath -ceq '/api/session/answer') { $krR = Invoke-KrAnswer $krS $krBody }
        elseif ($KrPath -ceq '/api/session/interrupt') {
            if (-not $krS.Turn) { $krR = New-KrRefusal 409 'no-turn' 'nothing is running to stop' }
            else { Send-KrControl $krS ([ordered]@{ subtype = 'interrupt' }); $krR = New-KrAnswer 200 ([ordered]@{ ok = $true }) }
        }
        elseif ($KrPath -ceq '/api/session/mode') {
            $krT = Get-KrText $krBody 'mode'
            if ($KrModes -cnotcontains $krT) { $krR = New-KrRefusal 400 'not-offered' 'that mode is not offered' }
            else { Send-KrControl $krS ([ordered]@{ subtype = 'set_permission_mode'; mode = $krT }); $krR = New-KrAnswer 200 ([ordered]@{ ok = $true }) }
        }
        else {
            $krS.EndAsked = [DateTime]::UtcNow
            $krS.Run.CloseInput()
            $krR = New-KrAnswer 200 ([ordered]@{ ok = $true })
        }
    }
    Send-KdJson $KrCtx $krR.Code ([KeelJson]::Write($krR.Doc))
}
