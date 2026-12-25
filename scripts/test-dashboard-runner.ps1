<#
    test-dashboard-runner.ps1 - the suite for the Claude Code sessions keel's local dashboard starts:
    plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-runner.ps1, through the server that loads
    it, keel-dashboard.ps1 beside it.

    WHY THIS EXISTS. The server starts a program that acts on the operator's projects with their
    signed-in account. It must start only what the project's own rules allow, say who already has the
    project open, never open one session twice, pass each question and answer unchanged, refuse a
    request that is not its own page's, and leave no session running once it is gone. Each is a row.

    WHAT IT COVERS, in four parts with a scratch root and ports each, run at once by default.
    -Only starts:
      C1   the command line, folder, environment and first message of a start, for the four kinds of
           item; the chosen mode, model and effort once each, and none for "my settings"; the added
           instruction at a start and not at a resume / a plain child of the same shell has the
           variables a session must not see
      C5   a session open in the project, of this page, an editor, a terminal or another program,
           draws a warning that names it, and a confirm starts / other projects, a folder whose name
           only begins the same, an ended process and a reused process id draw none
      C6   a session a live process holds is not resumed, confirm or not; nor one not in the settings
           file / once its process ended the same request is accepted
    -Only reasons:
      C2   over real projects holding eleven kinds of reason, each item starts or is refused with its
           reasons, as worked out here from the state tool's own report, and the page data says the
           same, and the overview of a phase at the human gate / the needed phase delivered, the
           refused one starts
    -Only talk:
      C3   replies, permissions and questions pass unchanged, both ways; a request answered twice,
           withdrawn or of another id is refused
      C4   a stop, a change of mode, End, what End does to a process that stays / a session beside it
      C7   the choices equal the stand-in's list; what is not offered is refused; a stand-in that
           never answers holds nothing up, and a start then keeps the saved choices / another list,
           another offer; a start with the list read saves its own
      C8   the settings file: what it holds, that it survives a restart, that a broken one is left as
           it is / a marker sent to a session is in the stand-in's record and not in the file
      C9   each route without the key, with a foreign Origin, none, another type, another method, or a
           body over its cap / the same request with all of them right
      C16  sessions of two projects through the five statuses in the overview; the servers of a
           session; the names denied; the cache's time / the marker is in the session route's answer;
           a subagent's response moves neither the time nor the last response, a main one both
    -Only bounds:
      C10  three sessions writing 2,000 lines each while the overview is asked for; a message of
           200,000 characters / a line dropped on purpose is missed by the count
      C11  what changed on disk over the whole part / a planted file is found
      C17  the server closed, and killed, takes its sessions and their children with it; a copy that
           can make no job object starts nothing / a stand-in started beside the server lives on
      C1   a copy whose user has no Documents folder starts a session, which is given the module path
           whole

    THE STAND-IN for claude.exe is a C# program compiled in the scratch root. It records its command
    line, folder, environment and input in its runs folder, leaves the file in .claude\sessions that
    Claude Code leaves, and acts on the words of a reply (see its source below). The installed Claude
    Code is never started but under -Live.

    THE FIXTURE FUNCTIONS are read out of scripts/test-dashboard.ps1 by name, so that the projects
    holding every kind of reason are made in one place. A DECLARED coupling: a function renamed there
    stops this suite.

    NOT COVERED: the reason 'unexplained', which no project here can be brought to give; the moment
    between a process starting and being put in its job object; anything the page shows.

    Run it:
      powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/test-dashboard-runner.ps1
      ... -List                    every row, passing rows included
      ... -Only starts|reasons|talk|bounds   one part
      ... -AgainstServer <path>    another keel-dashboard.ps1 with its keel-runner.ps1 and web folder
      ... -Mutations               breaks one thing at a time in copies of the server and expects the
                                   rows of that check to fail, and an unbroken copy to pass
      ... -Live                    the installed Claude Code, signed in as this Windows user: it costs
                                   money (Haiku, each session capped at 0.50 dollars) and takes about
                                   twelve minutes. It makes one scratch project under the real profile
                                   and removes what it made, by exact path or id.
    -Mutations and -Live are run by hand, never by a hook or on GitHub.

    Exit 0 = every row behaved. Exit 1 = at least one did not.

    Windows PowerShell 5.1 compatible. ASCII only.
#>

[CmdletBinding()]
param(
    [switch]$List,
    [ValidateSet('', 'starts', 'reasons', 'talk', 'bounds')][string]$Only = '',
    [string]$AgainstServer = '',
    [switch]$Mutations,
    [switch]$Live
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Every local in this file is Dr-prefixed; the Dh-prefixed names are those the borrowed functions use.
$DrSelf = $MyInvocation.MyCommand.Path
$DhRepoRoot = Split-Path -Parent $PSScriptRoot
$DhWrapper = Join-Path $DhRepoRoot 'plugins\keel-workflow\skills\keel-orchestrator\wrappers\keel-state.ps1'
$DrSkill = Join-Path $DhRepoRoot 'plugins\keel-surfaces\skills\keel-dashboard'
$DrServer = Join-Path $DrSkill 'wrappers\keel-dashboard.ps1'
if (-not [string]::IsNullOrWhiteSpace($AgainstServer)) {
    if (-not (Test-Path -LiteralPath $AgainstServer -PathType Leaf)) {
        [Console]::Error.WriteLine("test-dashboard-runner: -AgainstServer '$AgainstServer' is not a file.")
        exit 1
    }
    $DrServer = (Resolve-Path -LiteralPath $AgainstServer).Path
}
$DrTempBase = [System.IO.Path]::GetFullPath([System.IO.Path]::GetTempPath()).TrimEnd('\', '/')

# ---------------------------------------------------------------------------
# Runs of this script by itself: the parts at once, and the mutations
# ---------------------------------------------------------------------------

function Start-DrPart {
    param([string]$DrPart, [string]$DrAgainst)
    $drPsi = New-Object System.Diagnostics.ProcessStartInfo
    $drPsi.FileName = Join-Path $PSHOME 'powershell.exe'
    $drPsi.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $DrSelf + '" -Only ' + $DrPart + $(if ($DrAgainst) { ' -AgainstServer "' + $DrAgainst + '"' }) + $(if ($List) { ' -List' })
    $drPsi.UseShellExecute = $false
    $drPsi.CreateNoWindow = $true
    $drPsi.RedirectStandardOutput = $true
    $drP = [System.Diagnostics.Process]::Start($drPsi)
    return [pscustomobject]@{ Part = $DrPart; Proc = $drP; Out = $drP.StandardOutput.ReadToEndAsync() }
}

# Waits for a part: { Part; Lines; Cases; Fails }. A part with no summary line counts as one failure.
function Wait-DrPart {
    param($DrRun)
    $DrRun.Proc.WaitForExit()
    $drLines = @($DrRun.Out.Result -split "`r?`n")
    $drOut = [pscustomobject]@{ Part = $DrRun.Part; Lines = @(); Cases = 0; Fails = 1 }
    foreach ($drL in $drLines) {
        if ($drL -match '^test-dashboard-runner:\s+(\d+)\s+case\(s\),\s+(\d+)\s+failure\(s\)') { $drOut.Cases = [int]$Matches[1]; $drOut.Fails = [int]$Matches[2] }
        elseif ($drL.Trim() -ne '') { $drOut.Lines += $drL }
    }
    if ($DrRun.Proc.ExitCode -ne 0 -and $drOut.Fails -eq 0) { $drOut.Fails = 1 }
    return $drOut
}

$DrLiveNote = 'the paid rows did not run: they start the installed Claude Code and need -Live'

if ($Mutations) {
    $DrMutRoot = Join-Path $DrTempBase ('keel-run-mut-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    # Each: the part to run, the check whose rows must fail, the file, the text and what it becomes.
    $DrMuts = @(
        @{ Name = 'reason-test';     Part = 'reasons';Row = 'C2-';  File = 'keel-runner.ps1';    Old = "@('lower-first', 'tie') -ccontains"; New = "@('lower-first', 'tie', 'phase-need', 'waiting') -ccontains" },
        @{ Name = 'warning';         Part = 'starts'; Row = 'C5-';  File = 'keel-runner.ps1';    Old = 'if ($krHere.Count -gt 0 -and -not $krGo) {'; New = 'if ($false) {' },
        @{ Name = 'one-holder-test'; Part = 'starts'; Row = 'C6-';  File = 'keel-runner.ps1';    Old = 'if ($krHeld.Count -gt 0) {'; New = 'if ($false) {' },
        @{ Name = 'environment';     Part = 'starts'; Row = 'C1-';  File = 'keel-runner.ps1';    Old = "if (`$krK -like 'CLAUDE*' -or"; New = "if (`$krK -like 'NOSUCH*' -or" },
        @{ Name = 'origin-test';     Part = 'talk';   Row = 'C9-';  File = 'keel-dashboard.ps1'; Old = 'if ([string]$kdReq.Headers[''Origin''] -cne $KdOrigin) {'; New = 'if ($false) {' },
        @{ Name = 'job-object';      Part = 'bounds'; Row = 'C17-'; File = 'keel-runner.ps1';    Old = 'const uint EndWithLastHandle = 0x2000;'; New = 'const uint EndWithLastHandle = 0;' },
        @{ Name = 'unbroken';        Part = 'starts'; Row = '';     File = ''; Old = ''; New = '' },
        @{ Name = 'unbroken';        Part = 'reasons'; Row = '';    File = ''; Old = ''; New = '' },
        @{ Name = 'unbroken';        Part = 'talk';   Row = '';     File = ''; Old = ''; New = '' },
        @{ Name = 'unbroken';        Part = 'bounds'; Row = '';     File = ''; Old = ''; New = '' }
    )
    $DrBad = 0
    try {
        $DrQueue = @()
        foreach ($DrM in $DrMuts) {
            $DrDir = Join-Path $DrMutRoot ($DrM.Name + '-' + $DrM.Part)
            New-Item -ItemType Directory -Path $DrDir -Force | Out-Null
            Copy-Item -LiteralPath $DrSkill -Destination $DrDir -Recurse
            $DrW = Join-Path $DrDir 'keel-dashboard\wrappers'
            if ($DrM.File -ne '') {
                $DrFile = Join-Path $DrW $DrM.File
                $DrText = [System.IO.File]::ReadAllText($DrFile)
                if (($DrText.Split([string[]]@($DrM.Old), [System.StringSplitOptions]::None).Count - 1) -ne 1) { throw "mutation '$($DrM.Name)': its text is not in $($DrM.File) exactly once" }
                [System.IO.File]::WriteAllText($DrFile, $DrText.Replace($DrM.Old, $DrM.New))
            }
            $DrQueue += [pscustomobject]@{ Mut = $DrM; Path = (Join-Path $DrW 'keel-dashboard.ps1') }
        }
        # Five at a time.
        for ($DrI = 0; $DrI -lt $DrQueue.Count; $DrI += 5) {
            $DrBatch = @($DrQueue[$DrI..([Math]::Min($DrI + 4, $DrQueue.Count - 1))] | ForEach-Object { [pscustomobject]@{ Mut = $_.Mut; Run = (Start-DrPart $_.Mut.Part $_.Path) } })
            foreach ($DrB in $DrBatch) {
                $DrR = Wait-DrPart $DrB.Run
                $DrFailedRows = @($DrR.Lines | Where-Object { $_ -match '^\s+FAIL\s' } | ForEach-Object { ($_.Trim() -split '\s+')[1] })
                if ($DrB.Mut.Row -eq '') { $DrOk = ($DrR.Fails -eq 0 -and $DrR.Cases -gt 0) }
                else { $DrOk = (@($DrFailedRows | Where-Object { $_.StartsWith($DrB.Mut.Row) }).Count -gt 0) }
                if (-not $DrOk) { $DrBad++ }
                Write-Output ("  {0}  {1,-16} {2,-7} {3} case(s), {4} failure(s): {5}" -f $(if ($DrOk) { 'PASS' } else { 'FAIL' }), $DrB.Mut.Name, $DrB.Mut.Part, $DrR.Cases, $DrR.Fails, ($DrFailedRows -join ', '))
                if (-not $DrOk) { $DrR.Lines | ForEach-Object { Write-Output "      $_" } }
            }
        }
    }
    finally { if (Test-Path -LiteralPath $DrMutRoot) { Remove-Item -LiteralPath $DrMutRoot -Recurse -Force -ErrorAction SilentlyContinue } }
    Write-Output ("test-dashboard-runner mutations: {0} run(s), {1} not as expected." -f $DrMuts.Count, $DrBad)
    if ($DrBad -gt 0) { exit 1 }
    exit 0
}

if ($Only -eq '' -and -not $Live) {
    $DrCases = 0
    $DrFails = 0
    Write-Output "== dashboard runner: $DrServer"
    foreach ($DrRun in @(@('starts', 'reasons', 'talk', 'bounds') | ForEach-Object { Start-DrPart $_ $AgainstServer })) {
        $DrR = Wait-DrPart $DrRun
        $DrCases += $DrR.Cases
        $DrFails += $DrR.Fails
        $DrR.Lines | ForEach-Object { Write-Output $_ }
        if ($DrR.Fails -gt 0 -and $DrR.Cases -eq 0) { Write-Output "  FAIL  the part '$($DrR.Part)' printed no summary" }
    }
    Write-Output "  note: $DrLiveNote"
    Write-Output ("test-dashboard-runner: {0} case(s), {1} failure(s)." -f $DrCases, $DrFails)
    if ($DrFails -gt 0) { exit 1 }
    exit 0
}

# ---------------------------------------------------------------------------
# The stand-in for claude.exe
# ---------------------------------------------------------------------------
$DrStandInSource = @'
using System;
using System.Collections;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Web.Script.Serialization;

static class StandIn {
    [DllImport("kernel32.dll")] static extern bool FreeConsole();
    [DllImport("kernel32.dll")] static extern bool AttachConsole(uint pid);
    [DllImport("kernel32.dll")] static extern bool GenerateConsoleCtrlEvent(uint what, uint group);
    [DllImport("kernel32.dll")] static extern bool SetConsoleCtrlHandler(IntPtr handler, bool add);
    static readonly JavaScriptSerializer Json = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
    static readonly BlockingCollection<string> Lines = new BlockingCollection<string>();
    static readonly Queue<string> Messages = new Queue<string>();
    static readonly string Here = AppDomain.CurrentDomain.BaseDirectory;
    static readonly int Pid = Process.GetCurrentProcess().Id;
    static string Base, Sid = "", Mode = "default", SessionFile = "", Waiting = "", Cache = "";
    static bool Hang, StayOnClose; static int CodeOnClose; static Stream Out; static int Counter;

    static string Quote(string s) {
        StringBuilder b = new StringBuilder("\"");
        foreach (char c in s) { if (c == '"' || c == '\\') b.Append('\\').Append(c); else if (c < ' ' || c > '~') b.Append("\\u").Append(((int)c).ToString("x4")); else b.Append(c); }
        return b.Append('"').ToString();
    }
    static void Say(string line) { byte[] b = new UTF8Encoding(false).GetBytes(line + "\n"); Out.Write(b, 0, b.Length); Out.Flush(); }
    static void Text(string t) { Say("{\"type\":\"assistant\",\"message\":{\"role\":\"assistant\",\"content\":[{\"type\":\"text\",\"text\":" + Quote(t) + "}],\"usage\":{\"input_tokens\":7,\"cache_read_input_tokens\":1000" + Cache + "}},\"parent_tool_use_id\":null}"); }
    static string Wrote(int hour, int five) { return ",\"cache_creation\":{\"ephemeral_5m_input_tokens\":" + five + ",\"ephemeral_1h_input_tokens\":" + hour + "}"; }
    static void Result(bool ok) {
        Say("{\"type\":\"result\",\"subtype\":\"" + (ok ? "success" : "error_during_execution") + "\",\"is_error\":" + (ok ? "false" : "true") + ",\"total_cost_usd\":0.0125,\"modelUsage\":{\"standin-model\":{\"contextWindow\":200000}}}");
        Waiting = ""; Hang = false;
    }
    static void WriteSession(string id, string cwd, string entry) {
        string dir = Path.Combine(Environment.GetEnvironmentVariable("USERPROFILE"), ".claude\\sessions");
        Directory.CreateDirectory(dir);
        SessionFile = Path.Combine(dir, Pid + ".json");
        long ms = (long)(DateTime.UtcNow - new DateTime(1970, 1, 1, 0, 0, 0, DateTimeKind.Utc)).TotalMilliseconds;
        File.WriteAllText(SessionFile, "{\"pid\":" + Pid + ",\"sessionId\":" + Quote(id) + ",\"cwd\":" + Quote(cwd) + ",\"startedAt\":" + ms + ",\"procStart\":\"" + Process.GetCurrentProcess().StartTime.ToFileTimeUtc() + "\",\"entrypoint\":" + Quote(entry) + "}");
    }
    static void Ask(string id, string tool, string input) {
        Waiting = id;
        Say("{\"type\":\"control_request\",\"request_id\":\"" + id + "\",\"request\":{\"subtype\":\"can_use_tool\",\"tool_name\":\"" + tool + "\",\"input\":" + input + ",\"tool_use_id\":\"tu_" + id + "\",\"description\":\"what it does\"}}");
    }
    static int Leave(int code) { try { if (SessionFile != "") File.Delete(SessionFile); } catch { } return code; }

    // What a message makes it do, by its first word. A message with no such word is echoed.
    static int Turn(string text) {
        Say("{\"type\":\"system\",\"subtype\":\"init\",\"session_id\":\"" + Sid + "\",\"model\":\"standin-model\",\"permissionMode\":\"" + Mode + "\",\"mcp_servers\":[{\"name\":\"alpha\",\"status\":\"connected\"},{\"name\":\"beta\",\"status\":\"failed\"}]}");
        string[] w = text.Split(' '); string id = "req-" + Pid + "-" + (++Counter);
        int n = w.Length > 1 && Regex.IsMatch(w[1], "^[0-9]+$") ? int.Parse(w[1]) : 0;
        switch (w[0]) {
            case "perm": Ask(id, "Bash", "{\"command\":\"echo \\u00e9\",\"__type\":\"kept\",\"n\":1.50,\"big\":12345678901234567890,\"none\":null}"); return -1;
            case "bigperm": Ask(id, "Bash", "{\"command\":" + Quote(new string('p', 30000)) + "}"); return -1;
            case "ask": Ask(id, "AskUserQuestion", "{\"questions\":[{\"question\":\"Which town?\",\"header\":\"Town\",\"options\":[{\"label\":\"Lima\"},{\"label\":\"Oslo\"}],\"multiSelect\":false},{\"question\":\"Which fruits?\",\"header\":\"Fruits\",\"options\":[{\"label\":\"Apple\"},{\"label\":\"Pear\"}],\"multiSelect\":true}]}"); return -1;
            case "withdraw": Ask(id, "Bash", "{\"command\":\"x\"}"); Thread.Sleep(1200); Say("{\"type\":\"control_cancel_request\",\"request_id\":\"" + id + "\"}"); break;
            case "wait": Hang = true; return -1;
            case "hang": {
                Hang = true;
                ProcessStartInfo c = new ProcessStartInfo(Process.GetCurrentProcess().MainModule.FileName, "sleep") { UseShellExecute = false, CreateNoWindow = true };
                File.WriteAllText(Base + ".child", Process.Start(c).Id.ToString()); return -1; }
            case "flood": { int drop = w.Length > 3 ? int.Parse(w[3]) : 0; for (int i = 1; i <= n; i++) if (i != drop) Text("line " + i); break; }
            case "long": Text(new string('x', n) + "END"); break;
            case "tool":
                Say("{\"type\":\"assistant\",\"message\":{\"content\":[{\"type\":\"thinking\",\"thinking\":\"hidden thought\"},{\"type\":\"tool_use\",\"id\":\"t1\",\"name\":\"Read\",\"input\":{\"file\":\"a\"}}]}}");
                Say("{\"type\":\"user\",\"message\":{\"role\":\"user\",\"content\":[{\"type\":\"tool_result\",\"tool_use_id\":\"t1\",\"content\":" + Quote(text + new string('r', 9000)) + "}]}}"); break;
            case "cache": Cache = w[1] == "1h" ? Wrote(500, 0) : w[1] == "5m" ? Wrote(0, 500) : ""; Text("cache " + w[1]); break;
            case "side":
                Say("{\"type\":\"assistant\",\"message\":{\"content\":[{\"type\":\"tool_use\",\"id\":\"side1\",\"name\":\"Agent\",\"input\":{\"description\":\"look\"}}]},\"parent_tool_use_id\":null}"); Thread.Sleep(1500);
                Say("{\"type\":\"assistant\",\"message\":{\"content\":[{\"type\":\"text\",\"text\":\"said aside\"}],\"usage\":{\"input_tokens\":3" + Wrote(0, 9) + "}},\"parent_tool_use_id\":\"side1\"}");
                Say("{\"type\":\"user\",\"message\":{\"role\":\"user\",\"content\":[{\"type\":\"tool_result\",\"tool_use_id\":\"side1\",\"content\":\"looked\"}]}}"); break;
            case "odd": Say("this is no JSON"); Say("{\"type\":\"control_request\",\"request_id\":\"odd1\",\"request\":{\"subtype\":\"no_such_thing\"}}"); break;
            case "exit": Console.Error.WriteLine("a first line"); Console.Error.WriteLine("the stand-in broke"); return n;
            case "leave": CodeOnClose = n; break;
            case "stay": StayOnClose = true; Hang = true; {
                ProcessStartInfo c = new ProcessStartInfo(Process.GetCurrentProcess().MainModule.FileName, "sleep") { UseShellExecute = false, CreateNoWindow = true };
                File.WriteAllText(Base + ".child", Process.Start(c).Id.ToString()); } return -1;
            default: Text("echo " + text); break;
        }
        Result(true); return -1;
    }

    static int Main(string[] a) {
        if (a.Length > 0 && a[0] == "sleep") { Thread.Sleep(600000); return 0; }
        if (a.Length > 0 && a[0] == "ctrlc") { FreeConsole(); if (!AttachConsole(uint.Parse(a[1]))) return 5; SetConsoleCtrlHandler(IntPtr.Zero, true); return GenerateConsoleCtrlEvent(0, 0) ? 0 : 6; }
        if (a.Length > 0 && a[0] == "hold") { WriteSession(a[3], a[2], a[1]); Thread.Sleep(600000); return 0; }
        string runs = Path.Combine(Here, "runs"); Directory.CreateDirectory(runs);
        Base = Path.Combine(runs, DateTime.UtcNow.Ticks + "-" + Pid);
        StringBuilder env = new StringBuilder();
        foreach (DictionaryEntry e in Environment.GetEnvironmentVariables()) env.Append(e.Key).Append('=').Append(((string)e.Value).Replace("\r", " ").Replace("\n", " ")).Append('\n');
        File.WriteAllText(Base + ".env", env.ToString());
        if (a.Length > 0 && a[0] == "env") return 0;
        File.WriteAllText(Base + ".cwd", Environment.CurrentDirectory);
        // The installed Claude Code in its place, with a cap on what it may spend.
        string real = Path.Combine(Here, "real.txt");
        if (File.Exists(real)) {
            string line = Environment.CommandLine; int at = line[0] == '"' ? line.IndexOf('"', 1) + 1 : line.IndexOf(' ');
            File.WriteAllLines(Base + ".args", a);
            Process p = Process.Start(new ProcessStartInfo(File.ReadAllText(real).Trim(), line.Substring(at) + " --max-budget-usd 0.50") { UseShellExecute = false });
            File.WriteAllText(Base + ".child", p.Id.ToString());
            p.WaitForExit(); return p.ExitCode;
        }
        bool asked = false;
        for (int i = 0; i < a.Length; i++) {
            if ((a[i] == "--session-id" || a[i] == "--resume") && i + 1 < a.Length) Sid = a[i + 1];
            if (a[i] == "--permission-mode" && i + 1 < a.Length && a[i + 1] != "manual") Mode = a[i + 1];
            if (a[i] == "--safe-mode") asked = true;
        }
        Out = Console.OpenStandardOutput();
        if (!asked) WriteSession(Sid, Environment.CurrentDirectory, "sdk-cli");
        File.WriteAllLines(Base + ".args", a);
        Thread t = new Thread(delegate() {
            StreamReader r = new StreamReader(Console.OpenStandardInput(), new UTF8Encoding(false)); string l;
            while ((l = r.ReadLine()) != null) { File.AppendAllText(Base + ".in", l + "\n", new UTF8Encoding(false)); Lines.Add(l); }
            Lines.CompleteAdding();
        }); t.IsBackground = true; t.Start();
        foreach (string l in Lines.GetConsumingEnumerable()) {
            Match id = Regex.Match(l, "\"request_id\":\"([^\"]+)\"");
            if (l.StartsWith("{\"type\":\"user\"")) {
                IDictionary<string, object> m = (IDictionary<string, object>)((IDictionary<string, object>)Json.DeserializeObject(l))["message"];
                Messages.Enqueue((string)m["content"]);
            }
            else if (l.Contains("\"subtype\":\"initialize\"")) {
                string list = Path.Combine(Here, "models.json");
                if (File.Exists(list)) Say("{\"type\":\"control_response\",\"response\":{\"subtype\":\"success\",\"request_id\":\"" + id.Groups[1].Value + "\",\"response\":{\"models\":" + File.ReadAllText(list) + "}}}");
            }
            else if (l.Contains("\"subtype\":\"interrupt\"")) {
                if (Waiting != "") Say("{\"type\":\"control_cancel_request\",\"request_id\":\"" + Waiting + "\"}");
                Say("{\"type\":\"control_response\",\"response\":{\"subtype\":\"success\",\"request_id\":\"" + id.Groups[1].Value + "\"}}");
                Result(false);
            }
            else if (l.Contains("\"subtype\":\"set_permission_mode\"")) {
                Mode = Regex.Match(l, "\"mode\":\"([^\"]+)\"").Groups[1].Value; if (Mode == "manual") Mode = "default";
                Say("{\"type\":\"control_response\",\"response\":{\"subtype\":\"success\",\"request_id\":\"" + id.Groups[1].Value + "\",\"response\":{\"mode\":\"" + Mode + "\"}}}");
            }
            else if (l.StartsWith("{\"type\":\"control_response\"") && Waiting != "" && id.Groups[1].Value == Waiting) { Waiting = ""; Text("answered"); Result(true); }
            while (Waiting == "" && !Hang && Messages.Count > 0) { int code = Turn(Messages.Dequeue()); if (code >= 0) return Leave(code); }
        }
        if (StayOnClose) Thread.Sleep(600000);
        return Leave(CodeOnClose);
    }
}
'@

# ---------------------------------------------------------------------------
# The harness: a scratch root, the borrowed fixture functions, the server, its routes
# ---------------------------------------------------------------------------
$script:DrRows = @()
function Add-DrRow { param([string]$DrName, [bool]$DrOk, [string]$DrWhy) $script:DrRows += [pscustomobject]@{ Name = $DrName; Ok = $DrOk; Why = $DrWhy } }

$DrBorrow = @('Initialize-ScratchModuleCache', 'Set-DhFile', 'ConvertTo-DhNativeArg', 'Invoke-DhK', 'Assert-DhK', 'Get-DhReport', 'Invoke-DhGit', 'New-DhRepo', 'Save-DhCommit',
    'Get-DhFreePort', 'Invoke-DhHttp', 'Wait-DhUntil', 'Get-DhRefWrapper', 'Get-DhPersonOf', 'Get-DhProp', 'Get-DhFolderOf', 'Complete-DhPhase', 'New-DhPageFixtures')
$DrErrors = $null
$DrTree = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PSScriptRoot 'test-dashboard.ps1'), [ref]$null, [ref]$DrErrors)
foreach ($DrName in $DrBorrow) {
    $DrFn = @($DrTree.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $_.Name -ceq $DrName })
    if ($DrFn.Count -ne 1) { [Console]::Error.WriteLine("test-dashboard-runner: scripts/test-dashboard.ps1 no longer defines $DrName."); exit 1 }
    . ([scriptblock]::Create($DrFn[0].Extent.Text))
}
$script:DhModuleCacheWarmed = ''
$script:DhUsedPorts = @()
$script:DhSeen = @()

$script:DhRoot = Join-Path $DrTempBase ('keel-run-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $script:DhRoot -Force | Out-Null
$script:DhRoot = (Get-Item -LiteralPath $script:DhRoot).FullName.TrimEnd('\', '/')
if (-not $script:DhRoot.StartsWith($DrTempBase + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    [Console]::Error.WriteLine("test-dashboard-runner: refusing to run - scratch root '$($script:DhRoot)' does not resolve inside '$DrTempBase'.")
    exit 1
}
$DrRealHome = $env:USERPROFILE
$DrRealPath = $env:PATH
$script:DhHome = $(if ($Live) { $DrRealHome } else { Join-Path $script:DhRoot 'home' })
$script:DhHomeB = Join-Path $script:DhRoot 'home-b'
foreach ($DrD in @($script:DhHome, $script:DhHomeB)) { New-Item -ItemType Directory -Path $DrD -Force | Out-Null }
$DrFx = Join-Path $script:DhRoot 'fx'
$DrStandDir = Join-Path $script:DhRoot 'stand-in'
$DrRuns = Join-Path $DrStandDir 'runs'
New-Item -ItemType Directory -Path $DrStandDir -Force | Out-Null
$DrStand = Join-Path $DrStandDir 'claude.exe'
$DrSettings = Join-Path $script:DhHome '.keel\dashboard\settings.json'
$DrModelsA = '[{"value":"default","displayName":"Default","description":"d","supportedEffortLevels":["low"]},{"value":"m-one","displayName":"One","description":"first","supportedEffortLevels":["low","high"]},{"value":"m-two","displayName":"Two","description":"second"}]'
$DrModelsB = '[{"value":"default","displayName":"Default"},{"value":"m-three","displayName":"Three","description":"third","supportedEffortLevels":["max"]}]'

# The servers' stand-ins. The state tool is the real one, its list cut under -Live to the scratch
# project; the session reader prints what the suite wrote for a project, or no records.
$script:DhStandIn = Join-Path $script:DhRoot 'state-tool.ps1'
$script:DrReader = Join-Path $script:DhRoot 'reader.ps1'
Set-DhFile $script:DrReader ("`$drName = ''`nfor (`$drI = 0; `$drI -lt `$args.Count - 1; `$drI++) { if (`$args[`$drI] -eq '-Project') { `$drName = `$args[`$drI + 1] } }`n" +
    "`$drF = Join-Path '$($script:DhRoot)' ('records-' + `$drName + '.json')`n" +
    "if (Test-Path -LiteralPath `$drF) { [System.IO.File]::ReadAllText(`$drF) } else { '{""heads"":[],""records"":[]}' }`nexit 0`n")
Set-DhFile $script:DhStandIn "& '$DhWrapper' @args`nexit `$LASTEXITCODE`n"

$script:DrServers = @()
# Starts a server from an environment that holds what a session must not get and one git setting of the
# operator's own. What the suite itself sets for git and keel is there too.
$DrPlanted = @{ CLAUDECODE = '1'; CLAUDE_CODE_ENTRYPOINT = 'planted'; claude_lower = 'planted'; NO_COLOR = '1'; GIT_CONFIG_COUNT = '1'; GIT_CONFIG_KEY_0 = 'user.fixture'; GIT_CONFIG_VALUE_0 = 'own' }
function Start-DrServer {
    param([string]$DrUse = '', [string]$DrClaude = $DrStand, [int]$DrTries = 4)
    if ($DrUse -eq '') { $DrUse = $DrServer }
    Initialize-ScratchModuleCache
    $drPort = Get-DhFreePort $DrPorts[0] $DrPorts[1]
    $drPsi = New-Object System.Diagnostics.ProcessStartInfo
    $drPsi.FileName = Join-Path $PSHOME 'powershell.exe'
    $drPsi.Arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Port {1} -NoBrowser -StateTool "{2}" -SessionReader "{3}" -Claude "{4}"' -f $DrUse, $drPort, $script:DhStandIn, $script:DrReader, $DrClaude)
    $drPsi.UseShellExecute = $false
    $drPsi.RedirectStandardOutput = $true
    $drPsi.RedirectStandardError = $true
    $drPsi.CreateNoWindow = $true
    $drPsi.EnvironmentVariables['USERPROFILE'] = $script:DhHome
    foreach ($drK in @($DrPlanted.Keys)) { $drPsi.EnvironmentVariables[$drK] = $DrPlanted[$drK] }
    $drProc = [System.Diagnostics.Process]::Start($drPsi)
    $drLineTask = $drProc.StandardOutput.ReadLineAsync()
    $drErr = $drProc.StandardError.ReadToEndAsync()
    $drLine = $(if ($drLineTask.Wait(90000)) { [string]$drLineTask.Result } else { '' })
    # Exit 3: another run of this suite took the port between the look and the listening.
    if ($drLine -eq '' -and $drProc.WaitForExit(5000) -and $drProc.ExitCode -eq 3 -and $DrTries -gt 1) { return (Start-DrServer $DrUse $DrClaude ($DrTries - 1)) }
    if ($drLine -notmatch '#k=([0-9a-f]{64})') { throw "the server did not start: [$drLine] $(if ($drProc.HasExited) { $drErr.Result })" }
    $drSrv = [pscustomobject]@{ Proc = $drProc; Key = $Matches[1]; Base = "http://127.0.0.1:$drPort"; Err = $drErr }
    $script:DrServers += $drSrv
    # Ready once every project whose folder is there was read.
    $drReady = Wait-DhUntil { $drO = (Get-DrOverview $drSrv).Doc; (@($drO.projects).Count -gt 0) -and (@($drO.projects | Where-Object { $_.rootExists -and $null -eq $_.localReadAt }).Count -eq 0) } 120 300
    if (-not $drReady) { throw 'the server did not read every project within 120 s' }
    return $drSrv
}
function Stop-DrServer { param($DrSrv) try { Stop-Process -Id $DrSrv.Proc.Id -Force -ErrorAction Stop } catch { }; try { [void]$DrSrv.Proc.WaitForExit(20000) } catch { } }

# { Code; Doc; Body }. A key ConvertFrom-Json cannot take is renamed for it, in what the row reads only.
function ConvertTo-DrDoc {
    param($DrR)
    $drDoc = $null
    try { $drDoc = $DrR.Body.Replace('"__type"', '"x_type"') | ConvertFrom-Json } catch { $drDoc = $null }
    return [pscustomobject]@{ Code = $DrR.Code; Doc = $drDoc; Body = $DrR.Body }
}
function Invoke-DrPost {
    param($DrSrv, [string]$DrPath, $DrBody)
    $drText = $(if ($DrBody -is [string]) { $DrBody } else { ConvertTo-Json -InputObject $DrBody -Depth 8 -Compress })
    $script:DhSeen = @()
    return (ConvertTo-DrDoc (Invoke-DhHttp 'POST' ($DrSrv.Base + $DrPath) @{ 'X-Keel-Key' = $DrSrv.Key; 'Origin' = $DrSrv.Base } $drText 'application/json'))
}
function Get-DrOverview { param($DrSrv) $script:DhSeen = @(); return (ConvertTo-DrDoc (Invoke-DhHttp 'GET' ($DrSrv.Base + '/api/overview') @{ 'X-Keel-Key' = $DrSrv.Key })) }
function Get-DrPage { param($DrSrv, [string]$DrName) $script:DhSeen = @(); return (ConvertTo-DrDoc (Invoke-DhHttp 'GET' ($DrSrv.Base + '/api/project?name=' + $DrName) @{ 'X-Keel-Key' = $DrSrv.Key })) }
function Read-DrSession { param($DrSrv, [string]$DrId, [int]$DrSince = 0) return (Invoke-DrPost $DrSrv '/api/session/read' @{ id = $DrId; since = $DrSince }) }
function Get-DrEvents { param($DrSrv, [string]$DrId, [string]$DrKind) return @((Read-DrSession $DrSrv $DrId).Doc.events | Where-Object { $_.kind -ceq $DrKind }) }
function Wait-DrStatus {
    param($DrSrv, [string]$DrId, [string]$DrStatus, [int]$DrSeconds = 20)
    return (Wait-DhUntil { (Read-DrSession $DrSrv $DrId).Doc.status -ceq $DrStatus } $DrSeconds 150)
}
# Sends a reply and waits for the status it leads to; the session as it then is.
function Send-DrReply {
    param($DrSrv, [string]$DrId, [string]$DrText, [string]$DrStatus = 'reply', [int]$DrSeconds = 20)
    $drN = @(Get-DrEvents $DrSrv $DrId 'result').Count
    $drR = Invoke-DrPost $DrSrv '/api/session/reply' @{ id = $DrId; text = $DrText }
    if ($drR.Code -ne 200) { throw "the reply '$DrText' was refused: $($drR.Body)" }
    if ($DrStatus -ceq 'reply') { [void](Wait-DhUntil { @(Get-DrEvents $DrSrv $DrId 'result').Count -gt $drN } $DrSeconds 150) }
    if (-not (Wait-DrStatus $DrSrv $DrId $DrStatus $DrSeconds)) { throw "after the reply '$DrText' the session is not at $DrStatus : $((Read-DrSession $DrSrv $DrId).Doc.status)" }
    return (Read-DrSession $DrSrv $DrId).Doc
}

# One run of the stand-in: its files, by the session's id.
function Get-DrRun {
    param([string]$DrId, [int]$DrNth = 0)
    $drHit = @(Get-ChildItem -LiteralPath $DrRuns -Filter '*.args' -ErrorAction SilentlyContinue | Sort-Object Name | Where-Object { [System.IO.File]::ReadAllText($_.FullName).Contains($DrId) })
    if ($drHit.Count -le $DrNth) { return $null }
    $drB = $drHit[$DrNth].FullName -replace '\.args$', ''
    $drText = @{}
    foreach ($drX in @('args', 'cwd', 'env', 'in', 'child')) { $drText[$drX] = $(if ([System.IO.File]::Exists("$drB.$drX")) { Read-DrShared "$drB.$drX" } else { '' }) }
    return [pscustomobject]@{ Pid = [int](($drB -split '-')[-1]); Args = @($drText.args -split "`r?`n" | Where-Object { $_ -ne '' }); Cwd = $drText.cwd; Env = @($drText.env -split "`n"); In = $drText.in; Child = $drText.child }
}
function Read-DrShared {
    param([string]$DrFile)
    $drS = New-Object System.IO.FileStream($DrFile, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    $drR = New-Object System.IO.StreamReader($drS, (New-Object System.Text.UTF8Encoding($false)))
    try { return $drR.ReadToEnd() } finally { $drR.Close() }
}
function Get-DrRunCount { return @(Get-ChildItem -LiteralPath $DrRuns -Filter '*.args' -ErrorAction SilentlyContinue).Count }
function Test-DrLives { param([int]$DrPid) return ($null -ne (Get-Process -Id $DrPid -ErrorAction SilentlyContinue)) }
function Get-DrArg { param($DrRun, [string]$DrFlag) for ($drI = 0; $drI -lt $DrRun.Args.Count - 1; $drI++) { if ($DrRun.Args[$drI] -ceq $DrFlag) { return $DrRun.Args[$drI + 1] } }; return $null }
function Get-DrArgCount { param($DrRun, [string]$DrFlag) return @($DrRun.Args | Where-Object { $_ -ceq $DrFlag }).Count }

function Start-DrItem {
    param($DrSrv, [string]$DrProject, [string]$DrItem, [hashtable]$DrMore = @{})
    $drB = @{ project = $DrProject; item = $DrItem }
    foreach ($drK in @($DrMore.Keys)) { $drB[$drK] = $DrMore[$drK] }
    return (Invoke-DrPost $DrSrv '/api/session/start' $drB)
}
# Ends a session and waits until it has.
function Stop-DrSession {
    param($DrSrv, [string]$DrId, [int]$DrSeconds = 20)
    [void](Invoke-DrPost $DrSrv '/api/session/end' @{ id = $DrId })
    if (-not (Wait-DrStatus $DrSrv $DrId 'ended' $DrSeconds)) { throw "session $DrId did not end within $DrSeconds s" }
}
# A process that holds a session open the way an editor or a terminal does.
$script:DrHolds = @()
function Start-DrHold {
    param([string]$DrEntry, [string]$DrFolder, [string]$DrId)
    $drP = Start-Process -FilePath $DrStand -ArgumentList ('hold {0} "{1}" {2}' -f $DrEntry, $DrFolder, $DrId) -PassThru -WindowStyle Hidden -WorkingDirectory $script:DhRoot
    $script:DrHolds += $drP
    if (-not (Wait-DhUntil { Test-Path -LiteralPath (Join-Path $script:DhHome ".claude\sessions\$($drP.Id).json") } 10 50)) { throw 'the holding process left no session file' }
    return $drP
}
function Stop-DrHold { param($DrP) try { Stop-Process -Id $DrP.Id -Force -ErrorAction Stop; [void]$DrP.WaitForExit(5000) } catch { } }

# A one-person project with one express workstream of the given planned phases.
function New-DrProject {
    param([string]$DrName, [int]$DrPhases = 1)
    $drR = Join-Path $DrFx $DrName
    New-Item -ItemType Directory -Path $drR -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $drR, '-Title', "$DrName fixture", '-NoGit'))
    [void](Assert-DhK @('add-goal', '-Path', $drR, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $drR, '-Id', 'W1', '-Title', 'some work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    for ($drI = 1; $drI -le $DrPhases; $drI++) { [void](Assert-DhK @('add-phase', '-Path', $drR, '-Phase', "W1.$drI", '-Scope', "phase $drI", '-Actor', 'agent', '-RunOrder', "$drI")) }
    return $drR
}

# ---------------------------------------------------------------------------
# Part starts: C1, C5, C6, and C2 for what is no unfinished phase
# ---------------------------------------------------------------------------
function Invoke-DrStarts {
    # Where Windows takes the Documents folder from USERPROFILE, as on GitHub's runner, the scratch home
    # needs one for the row on the module path to say anything.
    New-Item -ItemType Directory -Path (Join-Path $script:DhHome 'Documents') -Force | Out-Null
    $drPlain = New-DrProject 'fplain'
    $drClose = New-DrProject 'fclose'
    Complete-DhPhase $drClose 'W1.1'
    [void](Assert-DhK @('add-workstream', '-Path', $drClose, '-Id', 'W2', '-Title', 'later work', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    $drPlanWs = Join-Path $DrFx 'fplanws'
    New-Item -ItemType Directory -Path $drPlanWs -Force | Out-Null
    [void](Assert-DhK @('init-project', '-Path', $drPlanWs, '-Title', 'plan next', '-NoGit'))
    [void](Assert-DhK @('add-goal', '-Path', $drPlanWs, '-Id', 'G1', '-Text', 'fixture goal'))
    [void](Assert-DhK @('add-workstream', '-Path', $drPlanWs, '-Id', 'W1', '-Title', 'unplanned', '-Parent', 'root', '-Goals', 'G1', '-Express'))
    $drTwo = New-DrProject 'ftwo' 3
    [void](Assert-DhK @('set-stage', '-Path', $drTwo, '-Phase', 'W1.1', '-Stage', 'grounding'))
    $drGone = New-DrProject 'fgone'
    Remove-Item -LiteralPath $drGone -Recurse -Force
    Set-DhFile (Join-Path $script:DhRoot 'records-ftwo.json') '{"heads":[],"records":[{"session":"hold-moved","commands":[{"verb":"set-stage","id":"W1.2"},{"verb":"record-verdict","id":"W1.3"}]}]}'

    $drSrv = Start-DrServer
    [void](Invoke-DrPost $drSrv '/api/choices' @{})
    [void](Wait-DhUntil { (Invoke-DrPost $drSrv '/api/choices' @{}).Doc.state -ceq 'read' } 20 200)

    # C1: what a start passes. A phase under way in ftwo, a planned one in freason, and the two others.
    $drRunsBefore = Get-DrRunCount
    $drA = Start-DrItem $drSrv 'ftwo' 'W1.1' @{ mode = 'acceptEdits'; model = 'm-one'; effort = 'high' }
    $drIdA = [string](Get-DhProp $drA.Doc 'id')
    [void](Wait-DrStatus $drSrv $drIdA 'reply')
    $drR = Get-DrRun $drIdA
    Add-DrRow 'C1-case-chosen-flags-once' (((Get-DrArg $drR '--permission-mode') -ceq 'acceptEdits') -and ((Get-DrArg $drR '--model') -ceq 'm-one') -and ((Get-DrArg $drR '--effort') -ceq 'high') -and (@('--permission-mode', '--model', '--effort', '--session-id', '--append-system-prompt' | Where-Object { (Get-DrArgCount $drR $_) -ne 1 }).Count -eq 0)) ($drR.Args -join ' | ')
    $drShape = @('-p', '--input-format', 'stream-json', '--output-format', 'stream-json', '--verbose', '--permission-prompt-tool', 'stdio')
    Add-DrRow 'C1-case-shape' ((($drR.Args[0..7]) -join ' ') -ceq ($drShape -join ' ')) (($drR.Args[0..7]) -join ' ')
    Add-DrRow 'C1-case-folder-is-the-root' ($drR.Cwd.TrimEnd('\') -ieq $drTwo) $drR.Cwd
    $drInstr = [string](Get-DrArg $drR '--append-system-prompt')
    Add-DrRow 'C1-case-instruction' ($drInstr.Contains('keel dashboard') -and $drInstr.Contains("operator's") -and $drInstr.Contains('press End')) $drInstr
    $drNoSee = @($drR.Env | Where-Object { $_ -match '^(CLAUDE|NO_COLOR=|GIT_OPTIONAL_LOCKS=|GIT_CONFIG_KEY_1=|GIT_CONFIG_VALUE_1=|PSExecutionPolicyPreference=)' })
    $drSees = @($drR.Env | Where-Object { $_ -cmatch '^(GIT_CONFIG_COUNT=1|GIT_CONFIG_KEY_0=user\.fixture|GIT_CONFIG_VALUE_0=own)$' })
    Add-DrRow 'C1-case-environment' (($drNoSee.Count -eq 0) -and ($drSees.Count -eq 3)) "must not see: [$($drNoSee -join '; ')]; its own git setting: [$($drSees -join '; ')]"
    $drMods = @($drR.Env | Where-Object { $_ -like 'PSModulePath=*' }) -join ''
    $drDocs = [Environment]::GetFolderPath('MyDocuments')
    Add-DrRow 'C1-case-module-path' (($drDocs -ne '') -and ($drMods.Length -gt 13) -and -not $drMods.Contains((Join-Path $drDocs 'WindowsPowerShell\Modules'))) "Documents [$drDocs]; $drMods"
    # The control: a plain child of the server's own shell environment.
    $drPsi = New-Object System.Diagnostics.ProcessStartInfo $DrStand, 'env'
    $drPsi.UseShellExecute = $false
    foreach ($drK in @($DrPlanted.Keys)) { $drPsi.EnvironmentVariables[$drK] = $DrPlanted[$drK] }
    $drChild = [System.Diagnostics.Process]::Start($drPsi)
    $drChild.WaitForExit()
    $drEnvFile = @(Get-ChildItem -LiteralPath $DrRuns -Filter "*-$($drChild.Id).env")[0].FullName
    $drEnvSeen = @([System.IO.File]::ReadAllLines($drEnvFile) | Where-Object { $_ -match '^(CLAUDECODE|CLAUDE_CODE_ENTRYPOINT|claude_lower|NO_COLOR|GIT_CONFIG_KEY_0)=' })
    Add-DrRow 'C1-control-plain-child-sees-them' ($drEnvSeen.Count -eq 5) ($drEnvSeen -join '; ')
    Stop-DrSession $drSrv $drIdA

    $drFirst = @()
    foreach ($drT in @(@('ftwo', 'W1.1', 'resume W1.1'), @('fplain', 'W1.1', 'start phase W1.1'), @('fclose', 'close W1', 'close out W1'), @('fplanws', 'plan W1', 'plan W1'))) {
        $drS = Start-DrItem $drSrv $drT[0] $drT[1]
        $drId = [string](Get-DhProp $drS.Doc 'id')
        if ($drS.Code -ne 200) { $drFirst += "$($drT[1]): $($drS.Code) $($drS.Body)"; continue }
        [void](Wait-DrStatus $drSrv $drId 'reply')
        $drRun = Get-DrRun $drId
        $drWant = '{"type":"user","message":{"role":"user","content":"' + $drT[2] + '"}}'
        if ($drRun.In.Trim() -cne $drWant) { $drFirst += "$($drT[1]): its input is [$($drRun.In.Trim())]" }
        if (@($drRun.Args | Where-Object { @('--permission-mode', '--model', '--effort', '--settings') -ccontains $_ }).Count -ne 0) { $drFirst += "$($drT[1]): a flag for my settings: $($drRun.Args -join ' ')" }
        Stop-DrSession $drSrv $drId
    }
    Add-DrRow 'C1-case-first-message-of-each-kind' ($drFirst.Count -eq 0) ($drFirst -join '; ')
    $drS = Invoke-DrPost $drSrv '/api/session/resume' @{ id = $drIdA }
    [void](Wait-DhUntil { $null -ne (Get-DrRun $drIdA 1) } 10 100)
    $drRun = Get-DrRun $drIdA 1
    Start-Sleep -Milliseconds 500
    Add-DrRow 'C1-case-resume' (($drS.Code -eq 200) -and ($null -ne $drRun) -and ((Get-DrArg $drRun '--resume') -ceq $drIdA) -and ((Get-DrArgCount $drRun '--append-system-prompt') -eq 0) -and ((Get-DrArgCount $drRun '--session-id') -eq 0) -and ($drRun.In -eq '')) "$($drS.Code): $(if ($null -ne $drRun) { ($drRun.Args -join ' ') + ' input [' + $drRun.In + ']' })"
    Stop-DrSession $drSrv $drIdA

    # C2: the items that are no unfinished phase.
    $drN = Get-DrRunCount
    $drOdd = @()
    foreach ($drT in @(@('fgone', 'W1.1', 409, 'no-folder'), @('fclose', 'plan W2', 409, 'not-next'), @('fclose', 'close W9', 409, 'no-item'), @('fclose', 'W1.1', 409, 'finished'), @('ftwo', 'W9.9', 409, 'no-item'), @('ftwo', 'start phase W1.1', 409, 'no-item'), @('nosuch', 'W1.1', 404, 'no such project'))) {
        $drS = Start-DrItem $drSrv $drT[0] $drT[1]
        if ($drS.Code -ne $drT[2] -or -not $drS.Body.Contains($drT[3])) { $drOdd += "$($drT[0]) $($drT[1]): $($drS.Code) $($drS.Body)" }
    }
    Add-DrRow 'C2-case-other-refusals' (($drOdd.Count -eq 0) -and ((Get-DrRunCount) -eq $drN)) ($drOdd -join ' || ')
    $drDer = @((Get-DrPage $drSrv 'fclose').Doc.model.derived)
    Add-DrRow 'C2-case-page-names-workstreams' ((@($drDer | ForEach-Object { "$($_.item)=$($_.start.can)" }) -join ' ') -ceq 'close W1=True plan W2=False') (@($drDer | ForEach-Object { "$($_.item)=$($_.start.can)" }) -join ' ')

    # C5: who has the project open. None of these is in ftwo.
    $drOut = @(
        (Start-DrHold 'cli' $drPlain 'hold-elsewhere'),
        (Start-DrHold 'cli' ($drTwo + '-b') 'hold-like-name')
    )
    $drSess = Join-Path $script:DhHome '.claude\sessions'
    Set-DhFile (Join-Path $drSess '999999.json') ('{"pid":999999,"sessionId":"hold-ended","cwd":' + (ConvertTo-Json $drTwo) + ',"startedAt":1,"procStart":"1","entrypoint":"cli"}')
    Set-DhFile (Join-Path $drSess "$PID.json") ('{"pid":' + $PID + ',"sessionId":"hold-reused","cwd":' + (ConvertTo-Json $drTwo) + ',"startedAt":1,"procStart":"1","entrypoint":"cli"}')
    $drS = Start-DrItem $drSrv 'ftwo' 'W1.1'
    Add-DrRow 'C5-control-none-open-starts-at-once' ($drS.Code -eq 200) "$($drS.Code) $($drS.Body)"
    $drPageId = [string](Get-DhProp $drS.Doc 'id')
    [void](Wait-DrStatus $drSrv $drPageId 'reply')
    $drN = Get-DrRunCount
    $drS = Start-DrItem $drSrv 'ftwo' 'W1.2'
    $drO = @(Get-DhProp $drS.Doc 'open' @())
    Add-DrRow 'C5-case-page-session-warned' (($drS.Code -eq 409) -and ($drS.Doc.kind -ceq 'open') -and ($drO.Count -eq 1) -and ($drO[0].session -ceq $drPageId) -and ($drO[0].where -ceq 'page') -and ($drO[0].item -ceq 'W1.1') -and ((Get-DrRunCount) -eq $drN)) $drS.Body
    Stop-DrSession $drSrv $drPageId
    $drIn = @((Start-DrHold 'cli' $drTwo 'hold-moved'), (Start-DrHold 'claude-vscode' (Join-Path $drTwo 'plan') 'hold-editor'), (Start-DrHold 'sdk-cli' $drTwo.ToUpperInvariant() 'hold-program'))
    $drN = Get-DrRunCount
    $drS = Start-DrItem $drSrv 'ftwo' 'W1.1' @{ confirm = 'yes' }
    $drO = @(Get-DhProp $drS.Doc 'open' @() | Sort-Object session | ForEach-Object { "$($_.session)=$($_.where)/$($_.phase)" }) -join ' '
    Add-DrRow 'C5-case-editor-terminal-program-named' (($drS.Code -eq 409) -and ($drO -ceq 'hold-editor=editor/ hold-moved=terminal/W1.3 hold-program=program/') -and ((Get-DrRunCount) -eq $drN)) "$($drS.Code) [$drO] $($drS.Body)"
    $drErr = [string](Get-DhProp $drS.Doc 'error')
    Add-DrRow 'C5-case-warning-in-words' ($drErr.Contains('a terminal') -and $drErr.Contains('last moved W1.3') -and $drErr.Contains('an editor') -and $drErr.Contains('not known')) $drErr
    $drS = Start-DrItem $drSrv 'ftwo' 'W1.1' @{ confirm = $true }
    if ($drS.Code -eq 200) { [void](Wait-DrStatus $drSrv $drS.Doc.id 'reply') }
    Add-DrRow 'C5-case-confirm-starts' (($drS.Code -eq 200) -and ((Get-DrRunCount) -eq ($drN + 1))) "$($drS.Code) $($drS.Body)"
    foreach ($drH in ($drIn + $drOut)) { Stop-DrHold $drH }

    # C6: one session, one process.
    $drId = [string](Get-DhProp $drS.Doc 'id')
    $drPidA = (Get-DrRun $drId).Pid
    $drN = Get-DrRunCount
    $drHeld = @()
    foreach ($drC in @($false, $true)) {
        $drS = Invoke-DrPost $drSrv '/api/session/resume' @{ id = $drId; confirm = $drC }
        if ($drS.Code -ne 409 -or $drS.Doc.kind -cne 'held' -or -not $drS.Doc.error.Contains([string]$drPidA)) { $drHeld += "confirm=$drC : $($drS.Code) $($drS.Body)" }
    }
    Stop-DrSession $drSrv $drId
    # Held by a process this server did not start.
    $drH = Start-DrHold 'cli' $drPlain $drId
    $drS = Invoke-DrPost $drSrv '/api/session/resume' @{ id = $drId; confirm = $true }
    if ($drS.Code -ne 409 -or $drS.Doc.kind -cne 'held' -or -not $drS.Doc.error.Contains([string]$drH.Id)) { $drHeld += "held outside: $($drS.Code) $($drS.Body)" }
    Add-DrRow 'C6-case-held-is-refused' (($drHeld.Count -eq 0) -and ((Get-DrRunCount) -eq $drN)) ($drHeld -join ' || ')
    $drS = Invoke-DrPost $drSrv '/api/session/resume' @{ id = [guid]::NewGuid().ToString(); confirm = $true }
    Add-DrRow 'C6-case-unlisted-is-refused' (($drS.Code -eq 409) -and ($drS.Doc.kind -ceq 'not-listed') -and ((Get-DrRunCount) -eq $drN)) "$($drS.Code) $($drS.Body)"
    Stop-DrHold $drH
    $drS = Invoke-DrPost $drSrv '/api/session/resume' @{ id = $drId }
    Add-DrRow 'C6-control-released-is-resumed' ($drS.Code -eq 200) "$($drS.Code) $($drS.Body)"
    Add-DrRow 'C1-case-each-start-is-one-run' ((Get-DrRunCount) -gt $drRunsBefore) "$(Get-DrRunCount) runs"

    # The program: a path that is no file, and none found.
    $drPsi = New-Object System.Diagnostics.ProcessStartInfo (Join-Path $PSHOME 'powershell.exe'), ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -NoBrowser -Port {1} -StateTool "{2}" -Claude "{3}"' -f $DrServer, (Get-DhFreePort $DrPorts[0] $DrPorts[1]), $script:DhStandIn, (Join-Path $script:DhRoot 'none.exe'))
    $drPsi.UseShellExecute = $false
    $drPsi.CreateNoWindow = $true
    $drPsi.RedirectStandardError = $true
    $drX = [System.Diagnostics.Process]::Start($drPsi)
    [void]$drX.WaitForExit(30000)
    Add-DrRow 'C1-case-no-such-program-exit-2' ($drX.HasExited -and $drX.ExitCode -eq 2) "exit $(if ($drX.HasExited) { $drX.ExitCode })"
}

# ---------------------------------------------------------------------------
# Part reasons: C2
# ---------------------------------------------------------------------------
function Invoke-DrReasons {
    $script:DhOldWrapper = Get-DhRefWrapper 'v0.85.0'
    if ($null -eq $script:DhOldWrapper) { throw 'the wrapper at v0.85.0 could not be extracted' }
    $drP = New-DhPageFixtures 'marker'
    $drTwo = New-DrProject 'ftwo' 2
    [void](Assert-DhK @('set-stage', '-Path', $drTwo, '-Phase', 'W1.1', '-Stage', 'awaiting-human'))
    $drDone = New-DrProject 'fdone'
    [void](Assert-DhK @('set-stage', '-Path', $drDone, '-Phase', 'W1.1', '-Stage', 'awaiting-human'))
    [void](Assert-DhK @('conclude-project', '-Path', $drDone, '-Detail', 'fixture concluded'))
    $drSrv = Start-DrServer

    # The overview says the same of a phase at the human gate.
    $drHum = @((Get-DrOverview $drSrv).Doc.projects | ForEach-Object { $drPn = $_.name; $_.human | Where-Object { $null -ne $_ } | ForEach-Object { "$drPn $($_.id) $($_.start.can) $($_.start.how) [$(@($_.start.why | ForEach-Object { $_.kind }) -join ',')]" } })
    Add-DrRow 'C2-case-overview-says-the-same' ($drHum -ccontains 'ftwo W1.1 True resume []') ($drHum -join '; ')
    Add-DrRow 'C2-control-overview-of-a-concluded-one' ($drHum -ccontains 'fdone W1.1 False  [concluded]') ($drHum -join '; ')

    # C2: every unfinished phase of each project, judged here from the state tool's report.
    $drKinds = @()
    $drFaults = @()
    $drStarted = 0
    $drRefused = 0
    foreach ($drT in @(@('freason', $drP.Reason), @('fplan', $drP.Plan), @('fnoone', $drP.NoOne), @('ftwo', $drTwo), @('fdone', $drDone))) {
        $drRep = Get-DhReport $drT[1]
        $drPage = (Get-DrPage $drSrv $drT[0]).Doc
        $drClosed = ($drT[0] -ceq 'fdone' -or $drT[0] -ceq 'fnoone')
        foreach ($drU in @($drRep.unfinished)) {
            $drWhy = @(@($drU.reasons) | Where-Object { $null -ne $_ } | ForEach-Object { [string]$_.kind })
            $drKinds += $drWhy
            $drCan = (-not $drClosed) -and ($drU.next -or ($drWhy.Count -eq 1 -and @('tie', 'lower-first') -ccontains $drWhy[0]))
            if ($drClosed) { $drWhy = @($(if ($drT[0] -ceq 'fdone') { 'concluded' } else { 'no-person' })) }
            $drOn = @($drPage.model.unfinished | Where-Object { $_.id -ceq $drU.id })[0].start
            $drPageWhy = @($drOn.why | ForEach-Object { $_.kind }) -join ','
            if ([bool]$drOn.can -ne $drCan -or $drPageWhy -cne ($drWhy -join ',')) { $drFaults += "$($drT[0]) $($drU.id): the page data says can=$($drOn.can) why=[$drPageWhy], the report [$($drWhy -join ',')]" }
            $drN = Get-DrRunCount
            $drS = Start-DrItem $drSrv $drT[0] $drU.id
            if ($drCan) {
                if ($drS.Code -ne 200) { $drFaults += "$($drT[0]) $($drU.id) should start: $($drS.Code) $($drS.Body)"; continue }
                $drStarted++
                [void](Wait-DrStatus $drSrv $drS.Doc.id 'reply')
                if ((Get-DrRunCount) -ne ($drN + 1)) { $drFaults += "$($drT[0]) $($drU.id): no run was recorded" }
                Stop-DrSession $drSrv $drS.Doc.id
            }
            else {
                $drRefused++
                $drSaid = @(Get-DhProp $drS.Doc 'why' @() | ForEach-Object { $_.kind }) -join ','
                $drNamed = (@($drWhy | Where-Object { -not ([string](Get-DhProp $drS.Doc 'error')).Contains($_) }).Count -eq 0)
                if ($drS.Code -ne 409 -or $drSaid -cne ($drWhy -join ',') -or -not $drNamed) { $drFaults += "$($drT[0]) $($drU.id) should be refused for [$($drWhy -join ',')]: $($drS.Code) $($drS.Body)" }
                if ((Get-DrRunCount) -ne $drN) { $drFaults += "$($drT[0]) $($drU.id): something started" }
            }
        }
    }
    Add-DrRow 'C2-case-every-item-as-reported' ($drFaults.Count -eq 0 -and $drStarted -ge 3 -and $drRefused -ge 8) "$drStarted started, $drRefused refused; faults: $($drFaults -join ' || ')"
    $drEleven = @('concluded', 'another-person', 'no-run-order', 'waiting', 'phase-need', 'workstream-need', 'replan-hold', 'merge-clash', 'unplaced', 'tie', 'lower-first')
    Add-DrRow 'HARNESS-eleven-kinds-of-reason' (@($drEleven | Where-Object { $drKinds -cnotcontains $_ }).Count -eq 0) "missing: $(@($drEleven | Where-Object { $drKinds -cnotcontains $_ }) -join ', ')"
    $drS = Start-DrItem $drSrv 'freason' 'W2.2'
    Complete-DhPhase $drP.Reason 'W2.1'
    [void](Wait-DhUntil { [bool](@((Get-DrPage $drSrv 'freason').Doc.model.unfinished | Where-Object { $_.id -ceq 'W2.2' })[0].start.can) } 30 500)
    $drT = Start-DrItem $drSrv 'freason' 'W2.2'
    Add-DrRow 'C2-control-need-delivered-starts' (($drS.Code -eq 409) -and ($drT.Code -eq 200)) "before: $($drS.Body); after: $($drT.Code) $($drT.Body)"
    if ($drT.Code -eq 200) { Stop-DrSession $drSrv $drT.Doc.id }
}

# ---------------------------------------------------------------------------
# Part talk: C3, C4, C7, C8, C9, C16
# ---------------------------------------------------------------------------
function Invoke-DrTalk {
    $drOne = New-DrProject 'fone'
    $drTwo = New-DrProject 'ftwo'
    $drMark = 'mk' + [guid]::NewGuid().ToString('N')

    # C7 first: a stand-in that never answers.
    Remove-Item -LiteralPath (Join-Path $DrStandDir 'models.json')
    Set-DhFile $DrSettings '{"choices":{"mode":"plan","model":"m-one","effort":"low"}}'
    $drSrv = Start-DrServer
    Add-DrRow 'C7-case-not-asked-starts-nothing' ((Get-DrRunCount) -eq 0) "$(Get-DrRunCount) runs before anything asked"
    $drC = Invoke-DrPost $drSrv '/api/choices' @{}
    $drSlow = 0
    $drClock = [System.Diagnostics.Stopwatch]::StartNew()
    [void](Wait-DhUntil { $script:DrOne = [System.Diagnostics.Stopwatch]::StartNew(); [void](Get-DrOverview $drSrv); if ($script:DrOne.ElapsedMilliseconds -gt $script:DrSlowest) { $script:DrSlowest = $script:DrOne.ElapsedMilliseconds }; (Invoke-DrPost $drSrv '/api/choices' @{}).Doc.state -ceq 'failed' } 40 200)
    $drD = (Invoke-DrPost $drSrv '/api/choices' @{}).Doc
    $drAsk = @(Get-ChildItem -LiteralPath $DrRuns -Filter '*.args')
    $drAskPid = [int]((($drAsk[0].Name -replace '\.args$', '') -split '-')[-1])
    Add-DrRow 'C7-case-silent-program' (($drC.Doc.state -ceq 'asking') -and ($drD.state -ceq 'failed') -and ($script:DrSlowest -lt 2000) -and (@($drD.models).Count -eq 0) -and (@($drD.modes).Count -eq 0) -and ($drAsk.Count -eq 1) -and -not (Test-DrLives $drAskPid)) "state $($drD.state) after $([int]$drClock.Elapsed.TotalSeconds) s ($($drD.error)); slowest overview $($script:DrSlowest) ms; $($drAsk.Count) asking run(s)"
    $drS = Start-DrItem $drSrv 'fone' 'W1.1' @{ model = 'm-one' }
    $drT = Start-DrItem $drSrv 'fone' 'W1.1'
    Add-DrRow 'C7-case-unread-list-my-settings-only' (($drS.Code -eq 400) -and ($drT.Code -eq 200)) "a model: $($drS.Code); my settings: $($drT.Code)"
    $drKept = ([System.IO.File]::ReadAllText($DrSettings) | ConvertFrom-Json).choices
    Add-DrRow 'C7-case-unread-start-keeps-the-choices' (("$($drKept.mode) $($drKept.model) $($drKept.effort)" -ceq 'plan m-one low') -and ($drT.Code -eq 200)) "$($drKept.mode) $($drKept.model) $($drKept.effort)"
    Stop-DrServer $drSrv

    Set-DhFile (Join-Path $DrStandDir 'models.json') $DrModelsA
    $drSrv = Start-DrServer
    [void](Wait-DhUntil { (Invoke-DrPost $drSrv '/api/choices' @{}).Doc.state -ceq 'read' } 20 200)
    $drD = (Invoke-DrPost $drSrv '/api/choices' @{}).Doc
    $drGot = @($drD.models | ForEach-Object { "$($_.value)/$($_.name)/$($_.description):$(@($_.efforts) -join ',')" }) -join ' '
    Add-DrRow 'C7-case-offer-is-the-list' (($drGot -ceq 'm-one/One/first:low,high m-two/Two/second:') -and ((@($drD.modes) -join ' ') -ceq 'manual acceptEdits auto plan dontAsk') -and ((@($drD.efforts) -join ' ') -ceq 'low high')) "[$drGot] modes [$(@($drD.modes) -join ' ')] efforts [$(@($drD.efforts) -join ' ')]"
    $drN = Get-DrRunCount
    $drBad = @()
    foreach ($drX in @(@{ model = 'default' }, @{ model = 'm-three' }, @{ model = 'm-two'; effort = 'low' }, @{ effort = 'max' }, @{ mode = 'bypassPermissions' }, @{ mode = 'default' }, @{ mode = 5 })) {
        $drS = Start-DrItem $drSrv 'fone' 'W1.1' $drX
        $drT = Invoke-DrPost $drSrv '/api/choices' @{ save = $drX }
        if ($drS.Code -ne 400 -or $drT.Code -ne 400) { $drBad += "$(ConvertTo-Json $drX -Compress): start $($drS.Code), save $($drT.Code)" }
    }
    Add-DrRow 'C7-case-not-offered-is-400' (($drBad.Count -eq 0) -and ((Get-DrRunCount) -eq $drN)) ($drBad -join ' || ')

    # C3.
    $drS = Start-DrItem $drSrv 'fone' 'W1.1' @{ mode = 'manual' }
    $drId = $drS.Doc.id
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drKept = ([System.IO.File]::ReadAllText($DrSettings) | ConvertFrom-Json).choices
    Add-DrRow 'C7-control-read-start-saves-them' ("$($drKept.mode)/$($drKept.model)/$($drKept.effort)" -ceq 'manual//') "$($drKept.mode)/$($drKept.model)/$($drKept.effort)"
    $drWords = "caf$([char]0xE9) $([char]0x4E2D)$([char]0xD83D)$([char]0xDE00)`nsecond ""line"" \ end`t$drMark"
    $drD = Send-DrReply $drSrv $drId $drWords
    $drEcho = @($drD.events | Where-Object { $_.kind -ceq 'text' })[-1].text
    $drSent = @($drD.events | Where-Object { $_.kind -ceq 'sent' })[-1].text
    $drLast = (@((Get-DrRun $drId).In.Trim() -split "`n")[-1] | ConvertFrom-Json).message.content
    Add-DrRow 'C3-case-reply-as-sent' (($drEcho -ceq "echo $drWords") -and ($drSent -ceq $drWords) -and ($drLast -ceq $drWords)) "echoed [$drEcho]; recorded [$drLast]"
    $drD = Send-DrReply $drSrv $drId 'perm' 'permission'
    $drQ = @($drD.events | Where-Object { $_.kind -ceq 'permission' })[-1]
    $drWrong = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = 'req-other'; allow = $true }
    Start-Sleep -Milliseconds 400
    Add-DrRow 'C3-control-another-requests-id' (($drWrong.Code -eq 409) -and ((Read-DrSession $drSrv $drId).Doc.status -ceq 'permission') -and -not (Get-DrRun $drId).In.Contains('control_response')) "$($drWrong.Code) $($drWrong.Body)"
    $drA = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = $drQ.request; allow = $true }
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drIn = '"response":{"behavior":"allow","updatedInput":{"command":"echo \u00e9","__type":"kept","n":1.50,"big":12345678901234567890,"none":null}}'
    Add-DrRow 'C3-case-allowed-with-its-own-input' (($drA.Code -eq 200) -and (Get-DrRun $drId).In.Contains($drIn)) @((Get-DrRun $drId).In.Trim() -split "`n")[-1]
    $drA = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = $drQ.request; allow = $true }
    Add-DrRow 'C3-case-answered-twice' ($drA.Code -eq 409) "$($drA.Code) $($drA.Body)"
    $drD = Send-DrReply $drSrv $drId 'perm' 'permission'
    [void](Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = @($drD.waiting)[0]; allow = $false; message = "no, use b$([char]0xE9)ta" })
    [void](Wait-DrStatus $drSrv $drId 'reply')
    Add-DrRow 'C3-case-denied-with-the-words' ((Get-DrRun $drId).In.Contains('"response":{"behavior":"deny","message":"no, use b\u00e9ta"}')) @((Get-DrRun $drId).In.Trim() -split "`n")[-1]
    $drD = Send-DrReply $drSrv $drId 'ask' 'question'
    $drRq = @($drD.waiting)[0]
    $drPart = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = $drRq; allow = $true; answers = @{ 'Which town?' = 'Lima' } }
    $drMore = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = $drRq; allow = $true; answers = @{ 'Which town?' = 'Lima'; 'Which fruits?' = @('Apple'); 'Other?' = 'x' } }
    $drA = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = $drRq; allow = $true; answers = @{ 'Which town?' = 'Lima'; 'Which fruits?' = @('Apple', 'Pear') } }
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drL = @((Get-DrRun $drId).In.Trim() -split "`n")[-1]
    Add-DrRow 'C3-case-both-questions-answered' (($drPart.Code -eq 400) -and ($drMore.Code -eq 400) -and ($drA.Code -eq 200) -and $drL.Contains('"answers":{"Which town?":"Lima","Which fruits?":"Apple, Pear"}') -and $drL.Contains('"questions":[{"question":"Which town?"')) "one answer $($drPart.Code), one too many $($drMore.Code), both $($drA.Code): $drL"
    [void](Invoke-DrPost $drSrv '/api/session/reply' @{ id = $drId; text = 'withdraw' })
    [void](Wait-DrStatus $drSrv $drId 'permission')
    $drRq = @((Read-DrSession $drSrv $drId).Doc.waiting)[0]
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drA = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drId; request = $drRq; allow = $true }
    Add-DrRow 'C3-case-withdrawn-is-refused' (($drA.Code -eq 409) -and (@(Get-DrEvents $drSrv $drId 'withdrawn' | Where-Object { $_.request -ceq $drRq }).Count -eq 1)) "$($drA.Code) $($drA.Body)"
    $drD = Send-DrReply $drSrv $drId 'bigperm' 'permission'
    Add-DrRow 'C3-case-permission-shown-whole' (@($drD.events | Where-Object { $_.kind -ceq 'permission' })[-1].input.command.Length -eq 30000) 'a permission input of 30,000 characters'
    [void](Invoke-DrPost $drSrv '/api/session/interrupt' @{ id = $drId })
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drD = Send-DrReply $drSrv $drId "tool $drMark"
    $drT = @($drD.events | Where-Object { $_.kind -ceq 'tool-result' })[-1]
    Add-DrRow 'C3-case-long-result-cut-and-counted' (($drT.text.Length -eq 8000) -and ($drT.left -eq (9005 + $drMark.Length - 8000)) -and ((Read-DrSession $drSrv $drId).Body -notmatch 'hidden thought')) "kept $($drT.text.Length), left $($drT.left)"
    $drD = Send-DrReply $drSrv $drId 'odd'
    [void](Wait-DhUntil { (Get-DrRun $drId).In.Contains('"subtype":"error","request_id":"odd1"') } 5 100)
    Add-DrRow 'C3-case-unknown-request-answered' (((Get-DrRun $drId).In.Contains('"subtype":"error","request_id":"odd1"')) -and (@($drD.events | Where-Object { $_.kind -ceq 'note' -and $_.text -ceq 'this is no JSON' }).Count -eq 1)) @((Get-DrRun $drId).In.Trim() -split "`n")[-1]

    # C4, with a second session beside it.
    $drB = (Start-DrItem $drSrv 'ftwo' 'W1.1').Doc.id
    [void](Wait-DrStatus $drSrv $drB 'reply')
    $drI0 = Invoke-DrPost $drSrv '/api/session/interrupt' @{ id = $drId }
    [void](Send-DrReply $drSrv $drId 'wait' 'working')
    $drI = Invoke-DrPost $drSrv '/api/session/interrupt' @{ id = $drId }
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drD = Send-DrReply $drSrv $drId 'after the stop'
    Add-DrRow 'C4-case-stop-then-next-reply' (($drI0.Code -eq 409) -and ($drI.Code -eq 200) -and (@($drD.events | Where-Object { $_.kind -ceq 'text' })[-1].text -ceq 'echo after the stop')) "with no turn $($drI0.Code), in one $($drI.Code)"
    $drModeA = (Read-DrSession $drSrv $drId).Doc.mode
    [void](Invoke-DrPost $drSrv '/api/session/mode' @{ id = $drId; mode = 'plan' })
    [void](Wait-DhUntil { (Read-DrSession $drSrv $drId).Doc.mode -ceq 'plan' } 5 100)
    $drModeB = (Read-DrSession $drSrv $drId).Doc.mode
    [void](Invoke-DrPost $drSrv '/api/session/mode' @{ id = $drId; mode = 'manual' })
    [void](Wait-DhUntil { (Read-DrSession $drSrv $drId).Doc.mode -ceq 'manual' } 5 100)
    $drModeC = (Read-DrSession $drSrv $drId).Doc.mode
    $drM = Invoke-DrPost $drSrv '/api/session/mode' @{ id = $drId; mode = 'bypassPermissions' }
    Add-DrRow 'C4-case-mode-switch' (($drModeA -ceq 'manual') -and ($drModeB -ceq 'plan') -and ($drModeC -ceq 'manual') -and ($drM.Code -eq 400) -and (Get-DrRun $drId).In.Contains('"subtype":"set_permission_mode","mode":"plan"')) "$drModeA, $drModeB, $drModeC; bypassPermissions $($drM.Code)"

    # C16: the five statuses over two projects, and the marker nowhere in the overview.
    $drSeen = @()
    foreach ($drX in @(@('wait', 'working'), @('perm', 'permission'), @('ask', 'question'))) {
        [void](Send-DrReply $drSrv $drId "$($drX[0]) $drMark" $drX[1])
        $drV = Get-DrOverview $drSrv
        $drSeen += @($drV.Doc.pageSessions | ForEach-Object { "$($_.project)/$($_.item)/$($_.status)" }) -join ' '
        if ($drV.Body.Contains($drMark)) { $drSeen += 'THE MARKER' }
        [void](Invoke-DrPost $drSrv '/api/session/interrupt' @{ id = $drId })
        [void](Wait-DrStatus $drSrv $drId 'reply')
    }
    $drD = (Read-DrSession $drSrv $drId)
    Add-DrRow 'C16-control-marker-in-the-session' ($drD.Body.Contains($drMark)) 'the session route holds what the overview leaves out'
    Add-DrRow 'C16-case-servers' ((@($drD.Doc.servers | ForEach-Object { "$($_.name)=$($_.status)" }) -join ' ') -ceq 'alpha=connected beta=failed') (@($drD.Doc.servers | ForEach-Object { "$($_.name)=$($_.status)" }) -join ' ')
    Add-DrRow 'C16-case-cost-context-model' (([string]$drD.Doc.cost -ceq '0.0125') -and ($drD.Doc.context -eq 1007) -and ($drD.Doc.window -eq 200000) -and ($drD.Doc.model -ceq 'standin-model')) "$($drD.Doc.cost) $($drD.Doc.context) $($drD.Doc.window) $($drD.Doc.model)"

    # The cache's time, from the main conversation's responses alone.
    $drSeen2 = @([string]$drD.Doc.cacheSeconds)
    foreach ($drX in @('cache 5m', 'cache 1h', 'cache none')) { $drSeen2 += [string](Send-DrReply $drSrv $drId $drX).cacheSeconds }
    Add-DrRow 'C16-case-cache-time-as-written' (($drSeen2 -join '/') -ceq '/300/3600/3600') "none, 5 minutes, an hour, none again: $($drSeen2 -join '/')"
    $drD = Send-DrReply $drSrv $drId 'side'
    $drMain = @($drD.events | Where-Object { $_.kind -ceq 'tool' -and $_.tool -ceq 'side1' })[-1].at
    $drAside = @($drD.events | Where-Object { $_.kind -ceq 'text' -and $_.text -ceq 'said aside' })[-1].at
    Add-DrRow 'C16-case-subagent-leaves-the-cache-alone' (($drD.cacheSeconds -eq 3600) -and (([datetime]$drAside - [datetime]$drD.lastResponseAt).TotalSeconds -gt 1) -and ([Math]::Abs(([datetime]$drMain - [datetime]$drD.lastResponseAt).TotalSeconds) -lt 0.5)) "seconds $($drD.cacheSeconds); last response $($drD.lastResponseAt), the main one $drMain, the subagent's $drAside"
    $drD = Send-DrReply $drSrv $drId 'cache 5m'
    Add-DrRow 'C16-control-main-response-moves-both' (($drD.cacheSeconds -eq 300) -and ([datetime]$drD.lastResponseAt -gt [datetime]$drAside)) "seconds $($drD.cacheSeconds); last response $($drD.lastResponseAt)"

    # C4: End, and exits.
    [void](Send-DrReply $drSrv $drId 'leave 3')
    Stop-DrSession $drSrv $drId
    $drE = (Read-DrSession $drSrv $drId).Doc.ended
    $drAfter = Invoke-DrPost $drSrv '/api/session/reply' @{ id = $drId; text = 'x' }
    Add-DrRow 'C4-case-code-after-end-no-error' (($drE.code -eq 3) -and ($null -eq $drE.error) -and $drE.asked -and -not $drE.stopped -and ($drAfter.Code -eq 409)) "code $($drE.code), error [$($drE.error)], a reply after it $($drAfter.Code)"
    $drV = Get-DrOverview $drSrv
    $drSeen += @($drV.Doc.pageSessions | ForEach-Object { "$($_.project)/$($_.item)/$($_.status)/$($_.code)" }) -join ' '
    $drWant = @('fone/W1.1/working ftwo/W1.1/reply', 'fone/W1.1/permission ftwo/W1.1/reply', 'fone/W1.1/question ftwo/W1.1/reply', 'fone/W1.1/ended/3 ftwo/W1.1/reply/')
    Add-DrRow 'C16-case-five-statuses-in-the-overview' (($drSeen -join '; ') -ceq ($drWant -join '; ')) ($drSeen -join '; ')
    $drId = (Start-DrItem $drSrv 'fone' 'W1.1').Doc.id
    [void](Wait-DrStatus $drSrv $drId 'reply')
    [void](Invoke-DrPost $drSrv '/api/session/reply' @{ id = $drId; text = 'exit 3' })
    [void](Wait-DrStatus $drSrv $drId 'ended')
    $drE = (Read-DrSession $drSrv $drId).Doc.ended
    Add-DrRow 'C4-case-same-code-without-end-is' (($drE.code -eq 3) -and ($drE.error -ceq 'the stand-in broke') -and -not $drE.asked) "code $($drE.code), error [$($drE.error)]"
    $drId = (Start-DrItem $drSrv 'fone' 'W1.1').Doc.id
    [void](Wait-DrStatus $drSrv $drId 'reply')
    [void](Send-DrReply $drSrv $drId 'stay' 'working')
    [void](Wait-DhUntil { (Get-DrRun $drId).Child -ne '' } 5 100)
    $drRun = Get-DrRun $drId
    $drClock = [System.Diagnostics.Stopwatch]::StartNew()
    [void](Invoke-DrPost $drSrv '/api/session/end' @{ id = $drId })
    Start-Sleep -Seconds 5
    $drStill = Test-DrLives $drRun.Pid
    [void](Wait-DrStatus $drSrv $drId 'ended' 15)
    $drTook = [int]$drClock.Elapsed.TotalSeconds
    $drE = (Read-DrSession $drSrv $drId).Doc.ended
    Add-DrRow 'C4-case-end-stops-what-stays' ($drStill -and $drE.stopped -and ($null -eq $drE.error) -and -not (Test-DrLives $drRun.Pid) -and -not (Test-DrLives ([int]$drRun.Child)) -and $drTook -ge 9 -and $drTook -le 14) "there after 5 s: $drStill; ended after $drTook s; its child lives: $(Test-DrLives ([int]$drRun.Child))"
    $drD = Send-DrReply $drSrv $drB 'still here'
    Add-DrRow 'C4-control-second-session-goes-on' (@($drD.events | Where-Object { $_.kind -ceq 'text' })[-1].text -ceq 'echo still here') 'the session of the other project'

    # C8 and the denied names.
    [void](Invoke-DrPost $drSrv '/api/choices' @{ save = @{ mode = 'plan'; model = 'm-one'; effort = 'low' } })
    $drText = [System.IO.File]::ReadAllText($DrSettings)
    $drJ = $drText | ConvertFrom-Json
    $drKeys = @(@($drJ.sessions) | ForEach-Object { @($_.PSObject.Properties | ForEach-Object { $_.Name }) -join ',' } | Sort-Object -Unique) -join '|'
    Add-DrRow 'C8-case-what-the-file-holds' (((@($drJ.PSObject.Properties | ForEach-Object { $_.Name }) | Sort-Object) -join ',') -ceq 'choices,sessions' -and ($drKeys -ceq 'id,project,item,message,startedAt') -and (@($drJ.sessions).Count -eq 5) -and -not $drText.Contains($drMark)) "keys of a session: $drKeys; $(@($drJ.sessions).Count) sessions"
    Add-DrRow 'C8-control-marker-was-sent' (@(Get-ChildItem -LiteralPath $DrRuns -Filter '*.in' | Where-Object { (Read-DrShared $_.FullName).Contains($drMark) }).Count -ge 1) 'the marker is in a record of the stand-in''s input'
    Add-DrRow 'C8-case-no-temporary-file-left' (@(Get-ChildItem -LiteralPath (Split-Path -Parent $DrSettings) -File).Count -eq 1) (@(Get-ChildItem -LiteralPath (Split-Path -Parent $DrSettings) -File | ForEach-Object { $_.Name }) -join ', ')
    Set-DhFile $DrSettings ('{"denyServers":["a server","b"],"own":[1.50,{"k":null}],' + $drText.Trim().Substring(1))
    Set-DhFile (Join-Path $DrStandDir 'models.json') $DrModelsB
    Stop-DrServer $drSrv
    $drSrv = Start-DrServer
    [void](Wait-DhUntil { (Invoke-DrPost $drSrv '/api/choices' @{}).Doc.state -ceq 'read' } 20 200)
    $drD = (Invoke-DrPost $drSrv '/api/choices' @{}).Doc
    Add-DrRow 'C8-case-choices-survive-a-restart' ("$($drD.last.mode) $($drD.last.model) $($drD.last.effort)" -ceq 'plan m-one low') "$($drD.last.mode) $($drD.last.model) $($drD.last.effort)"
    Add-DrRow 'C7-control-another-list' ((@($drD.models | ForEach-Object { "$($_.value):$(@($_.efforts) -join ',')" }) -join ' ') -ceq 'm-three:max') (@($drD.models | ForEach-Object { $_.value }) -join ' ')
    $drId = (Start-DrItem $drSrv 'fone' 'W1.1').Doc.id
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drRun = Get-DrRun $drId
    Add-DrRow 'C16-case-denied-names-passed' (((Get-DrArg $drRun '--settings') -ceq '{"deniedMcpServers":[{"serverName":"a server"},{"serverName":"b"}]}') -and ((Get-DrArgCount $drRun '--settings') -eq 1)) ([string](Get-DrArg $drRun '--settings'))
    $drText = [System.IO.File]::ReadAllText($DrSettings)
    Add-DrRow 'C8-case-other-keys-kept' ($drText.Contains('"own": [1.50,{"k":null}]') -and $drText.Contains($drId)) $drText.Substring(0, [Math]::Min(200, $drText.Length))
    Stop-DrSession $drSrv $drId
    $drN = Get-DrRunCount
    $drBad = @()
    foreach ($drX in @('{"sessions":[', '', '{"denyServers":"one"}', '[]')) {
        Set-DhFile $DrSettings $drX
        $drS = Start-DrItem $drSrv 'fone' 'W1.1'
        $drT = Invoke-DrPost $drSrv '/api/choices' @{ save = @{ mode = 'plan' } }
        $drV = Get-DrOverview $drSrv
        if ($drS.Code -ne 409 -or $drS.Doc.kind -cne 'settings' -or $drT.Code -ne 409 -or [string]::IsNullOrEmpty($drV.Doc.settingsError) -or [System.IO.File]::ReadAllText($DrSettings) -cne $drX) { $drBad += "[$drX]: start $($drS.Code), save $($drT.Code), overview [$($drV.Doc.settingsError)]" }
    }
    Add-DrRow 'C8-case-unreadable-is-left-alone' (($drBad.Count -eq 0) -and ((Get-DrRunCount) -eq $drN)) ($drBad -join ' || ')
    Remove-Item -LiteralPath $DrSettings

    # C9: a live session to act on, an ended one to resume, and each route seven wrong ways.
    $drB = (Start-DrItem $drSrv 'ftwo' 'W1.1').Doc.id
    [void](Wait-DrStatus $drSrv $drB 'reply')
    Stop-DrSession $drSrv $drB
    $drId = (Start-DrItem $drSrv 'fone' 'W1.1').Doc.id
    [void](Wait-DrStatus $drSrv $drId 'reply')
    $drN = Get-DrRunCount
    $drInBefore = (Get-DrRun $drId).In
    $drText = [System.IO.File]::ReadAllText($DrSettings)
    $drBad = @()
    $drRoutes = [ordered]@{
        '/api/choices' = @{ save = @{ mode = 'plan' } }; '/api/session/start' = @{ project = 'ftwo'; item = 'W1.1' }; '/api/session/resume' = @{ id = $drB; confirm = $true }
        '/api/session/read' = @{ id = $drId; since = 0 }; '/api/session/reply' = @{ id = $drId; text = 'x' }; '/api/session/answer' = @{ id = $drId; request = 'r'; allow = $true }
        '/api/session/interrupt' = @{ id = $drId }; '/api/session/mode' = @{ id = $drId; mode = 'plan' }; '/api/session/end' = @{ id = $drId }
    }
    foreach ($drPath in @($drRoutes.Keys)) {
        $drBody = ConvertTo-Json -InputObject $drRoutes[$drPath] -Compress
        $drUrl = $drSrv.Base + $drPath
        $drCap = $(if ($drPath -like '*reply') { 1048576 } elseif ($drPath -like '*answer') { 262144 } else { 4096 })
        $drGot = @(
            (Invoke-DhHttp 'POST' $drUrl @{ 'Origin' = $drSrv.Base } $drBody 'application/json'),
            (Invoke-DhHttp 'POST' $drUrl @{ 'X-Keel-Key' = ('0' * 64); 'Origin' = $drSrv.Base } $drBody 'application/json'),
            (Invoke-DhHttp 'POST' $drUrl @{ 'X-Keel-Key' = $drSrv.Key; 'Origin' = 'http://evil.example' } $drBody 'application/json'),
            (Invoke-DhHttp 'POST' $drUrl @{ 'X-Keel-Key' = $drSrv.Key } $drBody 'application/json'),
            (Invoke-DhHttp 'POST' $drUrl @{ 'X-Keel-Key' = $drSrv.Key; 'Origin' = $drSrv.Base } $drBody 'text/plain'),
            (Invoke-DhHttp 'GET' $drUrl @{ 'X-Keel-Key' = $drSrv.Key; 'Origin' = $drSrv.Base }),
            (Invoke-DhHttp 'POST' $drUrl @{ 'X-Keel-Key' = $drSrv.Key; 'Origin' = $drSrv.Base } ($drBody + (' ' * ($drCap + 1 - $drBody.Length))) 'application/json')
        )
        $drCodes = @($drGot | ForEach-Object { $_.Code }) -join ' '
        if ($drCodes -cne '403 403 403 403 403 405 413') { $drBad += "$drPath : $drCodes" }
        if (@($drGot | Where-Object { $_.Body.Contains('events') -or $_.Body.Contains('models') }).Count -gt 0) { $drBad += "$drPath : a refusal showed something" }
    }
    Start-Sleep -Milliseconds 400
    Add-DrRow 'C9-case-each-route-refused' ($drBad.Count -eq 0) ($drBad -join ' || ')
    Add-DrRow 'C9-case-refusals-did-nothing' (((Get-DrRunCount) -eq $drN) -and ((Get-DrRun $drId).In -ceq $drInBefore) -and ([System.IO.File]::ReadAllText($DrSettings) -ceq $drText) -and ((Read-DrSession $drSrv $drId).Doc.status -ceq 'reply')) "$(Get-DrRunCount) runs, $drN before"
    $drBad = @()
    foreach ($drPath in @($drRoutes.Keys)) {
        # An answer to nothing waiting and a stop with no turn are refused for what they ask, not by the guard.
        $drWant = $(if ($drPath -like '*answer' -or $drPath -like '*interrupt') { 409 } else { 200 })
        $drBody = ConvertTo-Json -InputObject $drRoutes[$drPath] -Compress
        $drCap = $(if ($drPath -like '*reply') { 1048576 } elseif ($drPath -like '*answer') { 262144 } else { 4096 })
        $drS = Invoke-DrPost $drSrv $drPath ($drBody + (' ' * ($drCap - $drBody.Length)))
        if ($drS.Code -ne $drWant) { $drBad += "$drPath : $($drS.Code) $($drS.Body)" }
    }
    Add-DrRow 'C9-control-all-right-is-accepted' ($drBad.Count -eq 0) ($drBad -join ' || ')
    $drS = Invoke-DrPost $drSrv '/api/session/read' @{ id = 'nosuch' }
    $drT = Invoke-DrPost $drSrv '/api/session/read' '[1]'
    Add-DrRow 'C9-case-unknown-session-and-body' (($drS.Code -eq 404) -and ($drT.Code -eq 400)) "$($drS.Code) $($drT.Code)"
}

# ---------------------------------------------------------------------------
# Part bounds: C10, C11, C17
# ---------------------------------------------------------------------------
function Get-DrSnap {
    $drMap = @{}
    foreach ($drD in @($script:DhHome, $DrFx)) {
        foreach ($drF in @(Get-ChildItem -LiteralPath $drD -Recurse -File -Force -ErrorAction SilentlyContinue)) { $drMap[$drF.FullName] = "$($drF.Length)|$($drF.LastWriteTimeUtc.Ticks)" }
    }
    return $drMap
}
function Compare-DrSnap {
    param($DrA, $DrB)
    return @(@(@($DrB.Keys | Where-Object { -not $DrA.ContainsKey($_) -or $DrA[$_] -cne $DrB[$_] }) + @($DrA.Keys | Where-Object { -not $DrB.ContainsKey($_) })) | Sort-Object)
}
# A session of a project brought to a turn that never ends, with a child process: { Id; Pids }.
function Start-DrHang {
    param($DrSrv, [string]$DrProject)
    $drS = Start-DrItem $DrSrv $DrProject 'W1.1'
    if ($drS.Code -ne 200) { throw "no session to hang: $($drS.Body)" }
    [void](Wait-DrStatus $DrSrv $drS.Doc.id 'reply')
    [void](Send-DrReply $DrSrv $drS.Doc.id 'hang' 'working')
    [void](Wait-DhUntil { (Get-DrRun $drS.Doc.id).Child -ne '' } 5 100)
    $drR = Get-DrRun $drS.Doc.id
    return [pscustomobject]@{ Id = $drS.Doc.id; Pids = @($drR.Pid, [int]$drR.Child) }
}

function Invoke-DrBounds {
    foreach ($drN in @('fa', 'fb', 'fc')) { [void](New-DrProject $drN) }
    $drBefore = Get-DrSnap
    $drSrv = Start-DrServer

    # C10.
    $drIds = @(foreach ($drN in @('fa', 'fb', 'fc')) { (Start-DrItem $drSrv $drN 'W1.1').Doc.id })
    foreach ($drI in $drIds) { [void](Wait-DrStatus $drSrv $drI 'reply') }
    $drAt = (Get-DrOverview $drSrv).Doc.projects[0]
    [void](Invoke-DrPost $drSrv '/api/refresh' @{})
    foreach ($drI in $drIds) { [void](Invoke-DrPost $drSrv '/api/session/reply' @{ id = $drI; text = 'flood 2000' }) }
    $drSlow = 0
    $drAsked = 0
    $drClock = [System.Diagnostics.Stopwatch]::StartNew()
    do {
        $drOne = [System.Diagnostics.Stopwatch]::StartNew()
        $drV = Get-DrOverview $drSrv
        $drSlow = [Math]::Max($drSlow, $drOne.ElapsedMilliseconds)
        $drAsked++
        $drBusy = @($drV.Doc.pageSessions | Where-Object { $_.status -cne 'reply' }).Count
        Start-Sleep -Milliseconds 100
    } while ($drBusy -gt 0 -and $drClock.Elapsed.TotalSeconds -lt 90)
    $drTook = $drClock.Elapsed.TotalSeconds
    Add-DrRow 'C10-case-overview-within-2-s' (($drSlow -lt 2000) -and ($drBusy -eq 0) -and ($drAsked -ge 3)) "$drAsked requests over $([int]$drTook) s, the slowest $drSlow ms"
    [void](Wait-DhUntil { $script:DrNow = (Get-DrOverview $drSrv).Doc.projects[0]; ($script:DrNow.remoteReadAt -cne $drAt.remoteReadAt) -and ($script:DrNow.localReadAt -cne $drAt.localReadAt) } 60 300)
    Add-DrRow 'C10-case-state-reads-still-run' (($script:DrNow.remoteReadAt -cne $drAt.remoteReadAt) -and ($script:DrNow.localReadAt -cne $drAt.localReadAt)) "remote $($drAt.remoteReadAt) then $($script:DrNow.remoteReadAt)"
    $drWant = @(1..2000 | ForEach-Object { "line $_" }) -join "`n"
    $drBad = @()
    foreach ($drI in $drIds) {
        $drE = @((Read-DrSession $drSrv $drI).Doc.events)
        $drGot = @($drE | Where-Object { $_.kind -ceq 'text' -and $_.text -clike 'line *' } | ForEach-Object { $_.text }) -join "`n"
        if ($drGot -cne $drWant) { $drBad += "$drI : not the 2,000 lines in order" }
        if ((@($drE | ForEach-Object { $_.n }) -join ' ') -cne (@(1..$drE.Count) -join ' ')) { $drBad += "$drI : the numbers have a gap" }
    }
    Add-DrRow 'C10-case-every-line-once-in-order' ($drBad.Count -eq 0) ($drBad -join ' || ')
    $drLast = (Read-DrSession $drSrv $drIds[0]).Doc.last
    [void](Send-DrReply $drSrv $drIds[0] 'flood 2000 drop 700' 'reply' 60)
    $drGot = @((Read-DrSession $drSrv $drIds[0] $drLast).Doc.events | Where-Object { $_.kind -ceq 'text' }).Count
    Add-DrRow 'C10-control-dropped-line-is-missed' ($drGot -eq 1999) "$drGot lines"
    $drLast = (Read-DrSession $drSrv $drIds[0]).Doc.last
    [void](Send-DrReply $drSrv $drIds[0] 'long 200000')
    $drT = @((Read-DrSession $drSrv $drIds[0] $drLast).Doc.events | Where-Object { $_.kind -ceq 'text' })[0].text
    Add-DrRow 'C10-case-long-message-whole' ($drT.Length -eq 200003 -and $drT.EndsWith('xEND')) "$($drT.Length) characters"
    foreach ($drI in $drIds) { Stop-DrSession $drSrv $drI }

    # C17: closed, then killed. A session of a stand-in this suite started lives on through both.
    $drApart = Start-Process -FilePath $DrStand -ArgumentList 'sleep' -PassThru -WindowStyle Hidden
    $script:DrHolds += $drApart
    $drH = Start-DrHang $drSrv 'fa'
    $drC = Start-Process -FilePath $DrStand -ArgumentList "ctrlc $($drSrv.Proc.Id)" -PassThru -WindowStyle Hidden
    [void]$drC.WaitForExit(10000)
    $drLeft = $drSrv.Proc.WaitForExit(10000)
    $drClean = Wait-DhUntil { @($drH.Pids | Where-Object { Test-DrLives $_ }).Count -eq 0 } 10 100
    Add-DrRow 'C17-case-closed-takes-them-along' ($drLeft -and $drClean -and $drC.ExitCode -eq 0) "Ctrl+C sent (exit $($drC.ExitCode)); server gone: $drLeft; still there: $(@($drH.Pids | Where-Object { Test-DrLives $_ }) -join ', ')"
    foreach ($drX in $drH.Pids) { if (Test-DrLives $drX) { Stop-Process -Id $drX -Force -ErrorAction SilentlyContinue } }
    $drSrv = Start-DrServer
    $drH = Start-DrHang $drSrv 'fa'
    Stop-DrServer $drSrv
    $drClean = Wait-DhUntil { @($drH.Pids | Where-Object { Test-DrLives $_ }).Count -eq 0 } 10 100
    Add-DrRow 'C17-case-killed-takes-them-along' $drClean "still there: $(@($drH.Pids | Where-Object { Test-DrLives $_ }) -join ', ')"
    foreach ($drX in $drH.Pids) { if (Test-DrLives $drX) { Stop-Process -Id $drX -Force -ErrorAction SilentlyContinue } }
    Add-DrRow 'C17-control-stand-in-beside-lives' (Test-DrLives $drApart.Id) "process $($drApart.Id)"

    # A copy that can make no job object.
    $drCopy = Join-Path $script:DhRoot 'nojob'
    Copy-Item -LiteralPath (Split-Path -Parent (Split-Path -Parent $DrServer)) -Destination $drCopy -Recurse
    $drFile = Join-Path $drCopy 'wrappers\keel-runner.ps1'
    $drText = [System.IO.File]::ReadAllText($drFile)
    $drNew = $drText.Replace('IntPtr j = CreateJobObject(IntPtr.Zero, null);', 'IntPtr j = IntPtr.Zero;')
    if ($drNew -ceq $drText) { throw 'the copy with no job object could not be made' }
    [System.IO.File]::WriteAllText($drFile, $drNew)
    $drText = [System.IO.File]::ReadAllText($DrSettings)
    $drSrv = Start-DrServer (Join-Path $drCopy 'wrappers\keel-dashboard.ps1')
    $drN = Get-DrRunCount
    $drS = Start-DrItem $drSrv 'fa' 'W1.1'
    Start-Sleep -Milliseconds 500
    Add-DrRow 'C17-case-no-job-no-session' (($drS.Code -eq 409) -and $drS.Body.Contains('job object') -and ((Get-DrRunCount) -eq $drN) -and ([System.IO.File]::ReadAllText($DrSettings) -ceq $drText)) "$($drS.Code) $($drS.Body)"
    Stop-DrServer $drSrv

    # A copy whose user has no Documents folder, so that GetFolderPath gives an empty text. The module
    # path it is given holds a folder of the user's own.
    $drCopy = Join-Path $script:DhRoot 'nodocs'
    Copy-Item -LiteralPath (Split-Path -Parent (Split-Path -Parent $DrServer)) -Destination $drCopy -Recurse
    $drFile = Join-Path $drCopy 'wrappers\keel-runner.ps1'
    $drText = [System.IO.File]::ReadAllText($drFile)
    $drNew = $drText.Replace("[Environment]::GetFolderPath('MyDocuments')", "''")
    if ($drNew -ceq $drText) { throw 'the copy with no Documents folder could not be made' }
    [System.IO.File]::WriteAllText($drFile, $drNew)
    $drWas = $env:PSModulePath
    $drOwn = Join-Path $script:DhRoot 'own-modules'
    $env:PSModulePath = "$drWas;$drOwn"
    try { $drSrv = Start-DrServer (Join-Path $drCopy 'wrappers\keel-dashboard.ps1') } finally { $env:PSModulePath = $drWas }
    $drS = Start-DrItem $drSrv 'fa' 'W1.1'
    $drMods = @()
    if ($drS.Code -eq 200) {
        [void](Wait-DrStatus $drSrv $drS.Doc.id 'reply')
        $drMods = @((@((Get-DrRun $drS.Doc.id).Env | Where-Object { $_ -like 'PSModulePath=*' }) -join '').Substring(13) -split ';')
    }
    Add-DrRow 'C1-case-no-documents-folder' (($drS.Code -eq 200) -and ($drMods -ccontains $drOwn)) "$($drS.Code) $($drS.Body) modules: $($drMods -join ';')"
    Stop-DrServer $drSrv

    # C11: over all of it.
    $drPlant = Join-Path $DrFx 'fa\planted.txt'
    $drOk = '^(' + [regex]::Escape((Join-Path $script:DhHome '.keel\dashboard\settings.json')) + '|' + [regex]::Escape((Join-Path $script:DhHome '.keel\dashboard\sessions\')) + '.*|' + [regex]::Escape((Join-Path $script:DhHome '.claude\sessions\')) + '[0-9]+\.json)$'
    $drDiff = @(Compare-DrSnap $drBefore (Get-DrSnap) | Where-Object { $_ -notmatch $drOk })
    Add-DrRow 'C11-case-writes-its-settings-alone' (($drDiff.Count -eq 0) -and (Test-Path -LiteralPath $DrSettings)) "also changed: $($drDiff -join ', ')"
    Set-DhFile $drPlant 'planted'
    $drDiff = @(Compare-DrSnap $drBefore (Get-DrSnap) | Where-Object { $_ -notmatch $drOk })
    Add-DrRow 'C11-control-planted-file-is-found' (($drDiff.Count -eq 1) -and ($drDiff[0] -ieq $drPlant)) ($drDiff -join ', ')
}

# ---------------------------------------------------------------------------
# -Live: the installed Claude Code. C13.
# ---------------------------------------------------------------------------

# Every path under the two folders or straight in the Temp folder whose name, or a named file's text,
# holds the scratch project's name. A plugin the session loads can leave files in Temp named after the project.
function Get-DrTraces {
    param([string]$DrName)
    $drOut = @()
    foreach ($drD in @((Join-Path $DrRealHome '.keel'), (Join-Path $DrRealHome '.claude'))) {
        $drOut += @(Get-ChildItem -LiteralPath $drD -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name.Contains($DrName) } | ForEach-Object { $_.FullName })
    }
    $drOut += @(Get-DrTempTraces $DrName)
    foreach ($drF in @($DrSettings, (Join-Path $DrRealHome '.claude\history.jsonl'), (Join-Path $DrRealHome '.claude.json'), (Join-Path $DrRealHome '.keel\project-codes.json'))) {
        if ([System.IO.File]::Exists($drF) -and (Read-DrShared $drF).Contains($DrName)) { $drOut += "$drF (its text)" }
    }
    return $drOut
}
function Get-DrTempTraces { param([string]$DrName) return @(Get-ChildItem -LiteralPath ([System.IO.Path]::GetTempPath()) -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name.Contains($DrName) } | ForEach-Object { $_.FullName }) }
function Get-DrLiveIds { return @($script:DrLiveIds | Where-Object { $_ }) }

function Invoke-DrLive {
    $drReal = @(($env:PATH -split ';') | Where-Object { $_ -ne '' } | ForEach-Object { Join-Path $_ 'claude.exe' } | Where-Object { [System.IO.File]::Exists($_) } | Select-Object -First 1)
    if ($drReal.Count -eq 0) { $drReal = @(Join-Path $DrRealHome '.local\bin\claude.exe') }
    if (-not [System.IO.File]::Exists($drReal[0])) { throw 'the installed claude.exe was not found' }
    Set-DhFile (Join-Path $DrStandDir 'real.txt') $drReal[0]
    $drName = 'keel-live-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
    $script:DrLiveIds = @()
    $drCosts = [ordered]@{}
    $drHad = [System.IO.File]::Exists($DrSettings)
    $drOldChoices = $(if ($drHad) { [System.IO.File]::ReadAllText($DrSettings) } else { '' })
    $drTracesBefore = @(Get-DrTraces $drName)
    # The list is cut to the scratch project, so that no other project is read here.
    Set-DhFile $script:DhStandIn ("if (`$args[0] -ne 'list') { & '$DhWrapper' @args; exit `$LASTEXITCODE }`n" +
        "`$drT = (& '$DhWrapper' @args | Out-String) | ConvertFrom-Json`n`$drT.projects = @(`$drT.projects | Where-Object { `$_.name -ceq '$drName' })`nConvertTo-Json -InputObject `$drT -Depth 8 -Compress`nexit 0`n")
    $drRoot = $null
    $drProjDirs = Join-Path $DrRealHome '.claude\projects'
    $drErr0 = $ErrorActionPreference
    try {
        $drRoot = New-DrProject $drName
        $ErrorActionPreference = 'Continue'
        '' | & $drReal[0] -p --no-such-flag-of-keel hello 2>&1 | Out-Null
        $drCode = $LASTEXITCODE
        $ErrorActionPreference = $drErr0
        Add-DrRow 'C13-control-made-up-flag-refused' ($drCode -ne 0) "exit $drCode"

        $drSrv = Start-DrServer
        $drClock = [System.Diagnostics.Stopwatch]::StartNew()
        [void](Wait-DhUntil { (Invoke-DrPost $drSrv '/api/choices' @{}).Doc.state -cne 'asking' } 30 300)
        $drD = (Invoke-DrPost $drSrv '/api/choices' @{}).Doc
        Add-DrRow 'C13-case-choices-read' (($drD.state -ceq 'read') -and (@($drD.models | Where-Object { $_.value -ceq 'haiku' }).Count -eq 1)) "$($drD.state) after $([int]$drClock.Elapsed.TotalSeconds) s: $(@($drD.models | ForEach-Object { $_.value }) -join ', ') $($drD.error)"
        $drHaiku = @{ mode = 'manual'; model = 'haiku'; confirm = $true }

        # A session that waits ten minutes for an answer, beside the others.
        $drW = (Start-DrItem $drSrv $drName 'W1.1' $drHaiku).Doc.id
        $script:DrLiveIds += $drW
        # Whatever it asks for is refused until its first turn is over.
        function Complete-DrTurn {
            param([string]$DrId, [int]$DrSeconds = 180)
            $drEnd = [DateTime]::UtcNow.AddSeconds($DrSeconds)
            while ([DateTime]::UtcNow -lt $drEnd) {
                $drX = (Read-DrSession $drSrv $DrId).Doc
                if ($drX.status -ceq 'reply' -or $drX.status -ceq 'ended') { return $drX }
                if (@($drX.waiting).Count -gt 0) { [void](Invoke-DrPost $drSrv '/api/session/answer' @{ id = $DrId; request = @($drX.waiting)[0]; allow = $false; message = 'No. This is a test: do nothing more, reply with the one word done.' }) }
                Start-Sleep -Milliseconds 400
            }
            throw "the turn of $DrId did not end within $DrSeconds s"
        }
        $drD = Complete-DrTurn $drW
        $drSkill = @($drD.events | Where-Object { $_.kind -ceq 'tool' -and $_.name -ceq 'Skill' } | ForEach-Object { ConvertTo-Json $_.input -Compress })
        Add-DrRow 'C13-case-start-loads-keels-entry-skill' (($drSkill -join ' ') -match 'using-keel') "$($drSkill -join ' ')"
        $drRes = @($drD.events | Where-Object { $_.kind -ceq 'result' })
        Add-DrRow 'C13-case-start-reaches-a-result' (($drRes.Count -ge 1) -and ($drD.status -ceq 'reply')) "$($drRes[-1].outcome), $(@($drD.servers).Count) server(s) named"
        $drAskText = 'This is a test of a tool. Ignore every other task. Use the Write tool once to write the word ok to the file {0} in this folder. Do nothing else.'
        [void](Send-DrReply $drSrv $drW ($drAskText -f 'late.txt') 'permission' 120)
        $drLate = [System.Diagnostics.Stopwatch]::StartNew()

        $drS = (Start-DrItem $drSrv $drName 'W1.1' $drHaiku).Doc.id
        $script:DrLiveIds += $drS
        [void](Complete-DrTurn $drS)
        $drD = Send-DrReply $drSrv $drS ($drAskText -f 'live.txt') 'permission' 120
        [void](Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drS; request = @($drD.waiting)[0]; allow = $true })
        [void](Wait-DrStatus $drSrv $drS 'reply' 120)
        Add-DrRow 'C13-case-permission-allowed' (Test-Path -LiteralPath (Join-Path $drRoot 'live.txt')) 'the file it asked to write is there'
        $drD = Send-DrReply $drSrv $drS 'Use the AskUserQuestion tool once with exactly two questions: "Which town?" with the options Lima and Oslo, one choice; and "Which fruits?" with the options Apple, Pear and Plum, several choices allowed. Then repeat my answers in one line.' 'question' 120
        $drQ = @($drD.events | Where-Object { $_.kind -ceq 'question' })[-1]
        $drAns = @{}
        foreach ($drX in @($drQ.input.questions)) { $drAns[[string]$drX.question] = $(if ($drX.multiSelect) { @('Apple', 'Plum') } else { 'Oslo' }) }
        $drA = Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drS; request = $drQ.request; allow = $true; answers = $drAns }
        [void](Wait-DrStatus $drSrv $drS 'reply' 120)
        $drSaid = [string]@(Get-DrEvents $drSrv $drS 'text')[-1].text
        Add-DrRow 'C13-case-question-answered' (($drA.Code -eq 200) -and $drSaid.Contains('Oslo') -and $drSaid.Contains('Apple') -and $drSaid.Contains('Plum') -and -not $drSaid.Contains('Lima')) "$($drA.Code): $drSaid"
        $drD = Send-DrReply $drSrv $drS ($drAskText -f 'never.txt') 'permission' 120
        $drRq = @($drD.waiting)[0]
        [void](Invoke-DrPost $drSrv '/api/session/interrupt' @{ id = $drS })
        [void](Wait-DrStatus $drSrv $drS 'reply' 60)
        Add-DrRow 'C13-case-stop-withdraws-the-request' ((@(Get-DrEvents $drSrv $drS 'withdrawn' | Where-Object { $_.request -ceq $drRq }).Count -eq 1) -and -not (Test-Path -LiteralPath (Join-Path $drRoot 'never.txt'))) "status $((Read-DrSession $drSrv $drS).Doc.status)"
        [void](Invoke-DrPost $drSrv '/api/session/mode' @{ id = $drS; mode = 'acceptEdits' })
        [void](Wait-DhUntil { (Read-DrSession $drSrv $drS).Doc.mode -ceq 'acceptEdits' } 20 200)
        Add-DrRow 'C13-case-mode-switched' ((Read-DrSession $drSrv $drS).Doc.mode -ceq 'acceptEdits') (Read-DrSession $drSrv $drS).Doc.mode
        [void](Send-DrReply $drSrv $drS 'Remember the word marmalade. Reply with ok and use no tool.' 'reply' 120)
        $drCosts['session 2'] = (Read-DrSession $drSrv $drS).Doc.cost
        Stop-DrSession $drSrv $drS 30
        $drA = Invoke-DrPost $drSrv '/api/session/resume' @{ id = $drS; confirm = $true; model = 'haiku'; mode = 'manual' }
        $drD = Send-DrReply $drSrv $drS 'Which word did I ask you to remember? Reply with it alone and use no tool.' 'reply' 120
        $drSaid = [string]@($drD.events | Where-Object { $_.kind -ceq 'text' })[-1].text
        Add-DrRow 'C13-case-resumed-remembers' (($drA.Code -eq 200) -and ($drSaid -match 'marmalade')) "$($drA.Code): $drSaid"
        $drCosts['session 2, resumed'] = $drD.cost
        Stop-DrSession $drSrv $drS 30

        while ($drLate.Elapsed.TotalSeconds -lt 605) { Start-Sleep -Seconds 5 }
        $drD = (Read-DrSession $drSrv $drW).Doc
        $drRq = @($drD.waiting)
        $drA = $(if ($drRq.Count -gt 0) { Invoke-DrPost $drSrv '/api/session/answer' @{ id = $drW; request = $drRq[0]; allow = $true } } else { [pscustomobject]@{ Code = 0 } })
        [void](Wait-DrStatus $drSrv $drW 'reply' 120)
        Add-DrRow 'C13-case-permission-after-ten-minutes' (($drA.Code -eq 200) -and (Test-Path -LiteralPath (Join-Path $drRoot 'late.txt'))) "answered after $([int]$drLate.Elapsed.TotalSeconds) s: $($drA.Code)"

        # The server killed in the middle of a turn.
        [void](Invoke-DrPost $drSrv '/api/session/reply' @{ id = $drW; text = 'Count from 1 to 400 in words, one to a line, and use no tool.' })
        [void](Wait-DrStatus $drSrv $drW 'working' 10)
        Start-Sleep -Seconds 3
        $drMid = (Read-DrSession $drSrv $drW).Doc
        $drCosts['session 1'] = $drMid.cost
        $drRun = Get-DrRun $drW
        $drPids = @($drRun.Pid, [int]$drRun.Child)
        $drWere = @($drPids | Where-Object { Test-DrLives $_ }).Count
        Stop-DrServer $drSrv
        $drClean = Wait-DhUntil { @($drPids | Where-Object { Test-DrLives $_ }).Count -eq 0 } 10 200
        Add-DrRow 'C13-case-killed-server-leaves-none' (($drMid.status -ceq 'working') -and ($drWere -eq 2) -and $drClean) "it was $($drMid.status), $drWere process(es); after the kill: $(@($drPids | Where-Object { Test-DrLives $_ }) -join ', ')"
    }
    finally {
        $ErrorActionPreference = $drErr0
        foreach ($drX in @($script:DrServers)) { Stop-DrServer $drX }
        Start-Sleep -Seconds 3
        # What these rows made, each by its exact path or id.
        $drMade = @()
        $drState = Join-Path $DrRealHome ".keel\projects\$drName"
        $drRec = Join-Path $DrRealHome ".keel\dashboard\sessions\$drName"
        foreach ($drX in @($drState, $drRec)) { if (Test-Path -LiteralPath $drX) { $drMade += $drX } }
        if ($null -ne $drRoot) {
            $drT = Join-Path $drProjDirs ([System.IO.Path]::GetFullPath($drRoot) -replace '[^A-Za-z0-9]', '-')
            if (Test-Path -LiteralPath $drT) { $drMade += $drT }
        }
        foreach ($drI in (Get-DrLiveIds)) {
            foreach ($drSub in @('file-history', 'session-env', 'tasks', 'todos')) { $drX = Join-Path $DrRealHome ".claude\$drSub\$drI"; if (Test-Path -LiteralPath $drX) { $drMade += $drX } }
        }
        $drMade += @(Get-DrTempTraces $drName)
        foreach ($drX in $drMade) { Write-Output "  made and removed: $drX"; Remove-Item -LiteralPath $drX -Recurse -Force -ErrorAction SilentlyContinue }
        if ([System.IO.File]::Exists($DrSettings)) {
            $drJ = [System.IO.File]::ReadAllText($DrSettings) | ConvertFrom-Json
            $drMine = @(@($drJ.sessions) | Where-Object { (Get-DrLiveIds) -ccontains $_.id })
            Write-Output "  made and removed: $($drMine.Count) line(s) in $DrSettings"
            if (-not $drHad -and $drMine.Count -eq @($drJ.sessions).Count) { Remove-Item -LiteralPath $DrSettings }
            elseif ($drHad) {
                $drNow = @(@($drJ.sessions) | Where-Object { (Get-DrLiveIds) -cnotcontains $_.id })
                $drOldDoc = $drOldChoices | ConvertFrom-Json
                $drWas = @(Get-DhProp $drOldDoc 'sessions' @())
                # Unchanged but for these rows: the file as it was. Otherwise only these lines come out.
                if ($drNow.Count -eq $drWas.Count) { [System.IO.File]::WriteAllText($DrSettings, $drOldChoices, (New-Object System.Text.UTF8Encoding($false))) }
                else { Write-Output "  LEFT: $DrSettings was changed by another server meanwhile; take out the lines of $((Get-DrLiveIds) -join ', ') by hand" }
            }
        }
        $drTraces = @(Get-DrTraces $drName | Where-Object { $drTracesBefore -cnotcontains $_ })
        Add-DrRow 'C13-case-nothing-left-behind' ($drTraces.Count -eq 0) "still naming the scratch project: $($drTraces -join ', ')"
        $drSum = 0.0
        foreach ($drK in @($drCosts.Keys)) { Write-Output "  cost of $drK : $($drCosts[$drK]) dollars"; if ($null -ne $drCosts[$drK]) { $drSum += [double]$drCosts[$drK] } }
        Write-Output "  cost together, less the turn that was killed: $drSum dollars"
    }
}

# ---------------------------------------------------------------------------
# Isolation, then the run
# ---------------------------------------------------------------------------
$DrPorts = $(switch ($Only) { 'starts' { @(48100, 48199) } 'reasons' { @(48500, 48599) } 'talk' { @(48200, 48299) } 'bounds' { @(48300, 48399) } default { @(48400, 48499) } })
foreach ($DrVar in @(Get-ChildItem Env: | Where-Object { $_.Name -like 'GIT_*' })) { Remove-Item -LiteralPath "Env:$($DrVar.Name)" }
if (-not $Live) {
    $env:USERPROFILE = $script:DhHome
    $env:HOME = $script:DhRoot
    $env:KEEL_OUTWARD = 'block'
    $env:PSModuleAnalysisCachePath = Join-Path $script:DhRoot 'mac\ModuleAnalysisCache'
    $DrGit = Join-Path $script:DhRoot 'gitglobal'
    Set-DhFile $DrGit "[gc]`n`tauto = 0`n[receive]`n`tautogc = false`n[maintenance]`n`tauto = false`n"
    $env:GIT_CONFIG_GLOBAL = $DrGit
    $env:GIT_CONFIG_NOSYSTEM = '1'
    $DrFake = Join-Path $script:DhRoot 'fake-gh'
    New-Item -ItemType Directory -Path $DrFake -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $DrFake 'gh.cmd') -Encoding ASCII -Value @('@echo off', 'echo fake gh: this suite never calls GitHub 1>&2', 'exit /b 7')
    $env:PATH = "$DrFake;$env:PATH"
}
# The real profile has its own module cache.
else { function Initialize-ScratchModuleCache { } }
Set-DhFile (Join-Path $DrStandDir 'models.json') $DrModelsA
$script:DrSlowest = 0
# A shell that runs a command in the background starts it deaf to Ctrl+C, and its children with it; the
# rows that close a server with Ctrl+C need one that hears it.
Add-Type -Namespace DrNative -Name Keys -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool SetConsoleCtrlHandler(IntPtr handler, bool add);'
[void][DrNative.Keys]::SetConsoleCtrlHandler([IntPtr]::Zero, $false)

$DrFailed = 0
$DrAbort = ''
try {
    Add-Type -TypeDefinition $DrStandInSource -ReferencedAssemblies 'System.Web.Extensions' -OutputAssembly $DrStand -OutputType ConsoleApplication
    try { switch ($Only) { 'starts' { Invoke-DrStarts } 'reasons' { Invoke-DrReasons } 'talk' { Invoke-DrTalk } 'bounds' { Invoke-DrBounds } default { Invoke-DrLive } } }
    catch { $DrAbort = $_.Exception.Message + ' (at line ' + $_.InvocationInfo.ScriptLineNumber + ')' }
    foreach ($DrRow in @($script:DrRows)) {
        if (-not $DrRow.Ok) { $DrFailed++ }
        if ($List -or $Live -or -not $DrRow.Ok) { Write-Output ("  {0}  {1,-46} {2}" -f $(if ($DrRow.Ok) { 'PASS' } else { 'FAIL' }), $DrRow.Name, $DrRow.Why) }
    }
    if ($DrAbort) {
        # A step that failed stops the part; it is a failure, never a short green list.
        $DrFailed++
        Write-Output "  FAIL  step: $DrAbort"
    }
}
finally {
    foreach ($DrX in @($script:DrServers)) { Stop-DrServer $DrX }
    if ($DrFailed -gt 0) { foreach ($DrX in @($script:DrServers)) { if ($DrX.Err.Wait(1000) -and $DrX.Err.Result.Trim() -ne '') { Write-Output "  the server's error stream: $($DrX.Err.Result.Trim())" } } }
    foreach ($DrX in @($script:DrHolds)) { Stop-DrHold $DrX }
    # Anything still running out of the scratch root, which nothing but this suite uses.
    foreach ($DrX in @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $null -ne $_.CommandLine -and $_.CommandLine.Contains($script:DhRoot) -and $_.ProcessId -ne $PID })) {
        try { Stop-Process -Id $DrX.ProcessId -Force -ErrorAction Stop } catch { }
    }
    $env:USERPROFILE = $DrRealHome
    $env:PATH = $DrRealPath
    Start-Sleep -Milliseconds 500
    try { Remove-Item -LiteralPath $script:DhRoot -Recurse -Force -ErrorAction Stop } catch { }
}
Write-Output ("test-dashboard-runner: {0} case(s), {1} failure(s)." -f @($script:DrRows).Count, $DrFailed)
if ($DrFailed -gt 0) { exit 1 }
exit 0
