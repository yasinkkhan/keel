<#
    keel-runner.ps1 - the part of keel-dashboard.ps1 that starts and drives Claude Code sessions.

    Functions only: keel-dashboard.ps1 loads it and calls it from its one loop. Run alone it does
    nothing. Below, "the server" is keel-dashboard.ps1.

    WHAT IT STARTS. For one item of one project, or with no phase but the operator's own text, in the
    project's root; and for a new project, in a new empty folder of the dashboard's own,
    %USERPROFILE%\.keel\dashboard\new-project\<session id>\:
      claude.exe -p --input-format stream-json --output-format stream-json --verbose
                 --permission-prompt-tool stdio
    with --session-id <new id> and --append-system-prompt <one of $KrInstructions>, or --resume <id> alone,
    which reopens a session of its own list that stopped, under the same id;
    --permission-mode, --model and --effort only where one was chosen; and --settings only where the
    settings file names servers to deny. /api/session/start names an item, never a text: the first
    message is 'start phase <id>', 'resume <id>', 'close out <workstream>' or 'plan <workstream>'.
    /api/session/start-text carries the text, with images or without. A session with no phase is sent it
    as it was typed, a new project's with $KrNewWords before it. A text that is only one of the four
    messages above is refused there, since the item's own control checks what this one does not.
    Claude Code is also started, with no session, in the user's folder, to read the models it offers.

    WHAT MAY START. A phase the project names as next, or whose only reason is lower-first or tie;
    and 'close W<n>' or 'plan W<n>' where the project names that as next. Everything else is refused
    with the reasons the state tool gave, and so is everything in a project that is concluded, whose
    folder is missing, that was not read yet, or that shares its progress and lists this machine as
    no person's. A session with no phase may start in every project whose folder is there, that was
    read and that lists this machine as someone's where it shares its progress, a concluded one too
    (Get-KrBox); one for a new project, always. A session is reopened only where it is in the settings
    file's list, no process holds it, its folder is there, and its transcript is there and was begun
    headless; one started for an item, only where it also begins with the message sent for its line.
    Get-KrReopen decides both what the page offers and what is refused.

    WHAT IT READS OF A STOPPED SESSION. The transcript Claude Code keeps, %USERPROFILE%\.claude\
    projects\<folder it ran in>\<id>.jsonl, of the sessions in the settings file's list
    and of no other (Get-KrTranscript makes every such path): what was said, for its panel, and from
    its end what it was doing. One thread reads them, one at a time and beside the request loop; a
    file is opened again only when its size or time moved, and read from where the last reading
    stopped. The overview holds none of what was said.

    WHO HAS A PROJECT OPEN. Claude Code keeps a file per open session in
    %USERPROFILE%\.claude\sessions\. One counts when its process is alive; where Windows does not
    give that process's start time, it counts as alive. It counts for the deepest known project
    folder that holds the session's folder. Only the .json files are read there, and of each only the
    process, the session, the folder, the entrypoint and the times.

    HOW IT ENDS. Each session runs in a Windows job object of its own, which Windows ends, with
    everything in it, when this process ends for any reason. No session is started without one.

    WHAT IT WRITES. The empty folder of each session for a new project, in which it writes nothing, and
    %USERPROFILE%\.keel\dashboard\settings.json: the last choices, one line per session started here
    (id, project, item, which first message, start time; with no phase, no item and the message 'plain',
    and for a new project no project either and the message 'new'), 'order' and 'archived', the names
    of the projects as the operator ordered and archived them on the page, and
    'denyServers', the names of MCP servers to keep out of every session, which the operator adds by
    hand. It is written to a temporary file beside it, then replaced. It holds no text of a session. A
    file that cannot be read is reported and never written over, and starts are refused meanwhile.
    What a session says, and an image pasted into a reply, is kept in memory only. Add-Type compiles the class below through a temporary
    folder of Windows PowerShell's own, which it empties again.

    KNOWN LIMITS.
      - Between a process starting and being put in its job there is a moment in which a server that
        is killed leaves that process running.
      - '--permission-prompt-tool stdio' is on no public page of Claude Code's; an update may change it.
      - Claude Code writes down that a command or an MCP tool began, but not that a tool which only
        reads did, so a session cut off during such a call reads as waiting for a permission.
      - Claude Code leaves the images it is sent in %TEMP%\claude\<code>\<session id>\images\.
      - A transcript's shape is on no public page. A record of an unknown kind is passed over.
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

// What one session said, read from the transcript Claude Code keeps of it, by one thread for all of
// them. Look() compares the file's size and time with the last reading's; a file that moved is read
// from where the last whole line ended, and from its start when it became shorter or that place no
// longer begins a line. Of a record it keeps what the page shows and what finds the branch.
public sealed class KeelTranscript {
    // One finished reading; never changed afterwards. State: reading, read, gone or failed.
    public sealed class Reading {
        public string State = "reading", Error = "", Said = "", Entrypoint = "", First = "", Model = "", LastResponse, Gen = "";
        public long Context; public int CacheSeconds, Version;
        internal List<string> Parts = new List<string>();
        public int Count { get { return Parts.Count; } }
        // The events from a number on, as the list of a session here holds them.
        public List<string> Events(int since) {
            List<string> o = new List<string>();
            for (int i = Math.Max(0, since); i < Parts.Count; i++) o.Add("{\"n\":" + (i + 1).ToString(CultureInfo.InvariantCulture) + "," + Parts[i]);
            return o;
        }
    }
    sealed class Call { public string Id, Name, Question; }
    sealed class Rec {
        public int Parent = -1, Logical = -1; public char Kind = 'o'; public bool Boundary;
        public string Message = "", Model = "", At, End = "", EndText = ""; public long Context; public int Cache;
        public List<Call> Calls = new List<Call>(); public List<string> Results = new List<string>(), Events = new List<string>();
    }
    const int Cut = 8000;
    const string Unasked = "No response requested.";
    static readonly BlockingCollection<KeelTranscript> work = new BlockingCollection<KeelTranscript>();
    static Thread worker; static int gens;

    public readonly string Path;
    public DateTime Used = DateTime.UtcNow;
    volatile Reading view = new Reading(); volatile bool busy;
    long seenLength = -2, seenTime, offset, opens, bytes;
    List<Rec> recs; Dictionary<string, int> at; Dictionary<string, bool> started; string leaf, entrypoint, first;

    public KeelTranscript(string path) { Path = path; Forget(); }
    public Reading View { get { return view; } }
    public long Opens { get { return Interlocked.Read(ref opens); } }
    public long Bytes { get { return Interlocked.Read(ref bytes); } }

    // True when the reading is of the file as it is now.
    public bool Look() {
        Used = DateTime.UtcNow;
        if (busy) return false;
        FileInfo f = new FileInfo(Path);
        long length = f.Exists ? f.Length : -1, time = f.Exists ? f.LastWriteTimeUtc.Ticks : 0;
        if (length == seenLength && time == seenTime) return true;
        seenLength = length; seenTime = time;
        if (length < 0) { Forget(); Publish(new Reading { State = "gone" }); return true; }
        busy = true;
        if (worker == null) { worker = new Thread(Work); worker.IsBackground = true; worker.Start(); }
        work.Add(this);
        return false;
    }
    static void Work() { foreach (KeelTranscript t in work.GetConsumingEnumerable()) t.Run(); }
    void Run() {
        try { Read(); Publish(Build()); }
        catch (Exception e) { Forget(); seenLength = -2; Publish(new Reading { State = "failed", Error = e.Message }); }
        finally { busy = false; }
    }
    void Forget() {
        offset = 0; leaf = null; entrypoint = ""; first = null;
        recs = new List<Rec>(); at = new Dictionary<string, int>(StringComparer.Ordinal); started = new Dictionary<string, bool>(StringComparer.Ordinal);
    }
    // The numbers of the events go on where the earlier ones stand unchanged; else it is another list.
    void Publish(Reading r) {
        Reading was = view;
        bool on = was.Gen != "" && was.Parts.Count <= r.Parts.Count;
        for (int i = 0; on && i < was.Parts.Count; i++) on = was.Parts[i] == r.Parts[i];
        r.Gen = on ? was.Gen : "t" + Interlocked.Increment(ref gens).ToString(CultureInfo.InvariantCulture);
        r.Version = was.Version + 1;
        view = r;
    }

    void Read() {
        using (FileStream s = new FileStream(Path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete, 4096)) {
            Interlocked.Increment(ref opens);
            if (s.Length < offset) Forget();
            while (!ReadFrom(s)) Forget();
        }
    }
    // False when the place it went on from does not begin a line any more.
    bool ReadFrom(FileStream s) {
        bool check = offset > 0;
        s.Seek(offset, SeekOrigin.Begin);
        byte[] b = new byte[1 << 17]; int have = 0;
        while (true) {
            if (have == b.Length) Array.Resize(ref b, b.Length * 2);
            int n = s.Read(b, have, b.Length - have);
            if (n <= 0) return true;
            Interlocked.Add(ref bytes, n);
            int line = 0, end;
            for (int from = have; (end = Array.IndexOf(b, (byte)10, from, have + n - from)) >= 0; from = line) {
                object x = null;
                try { x = KeelJson.Parse(Encoding.UTF8.GetString(b, line, end - line)); } catch (FormatException) { }
                if (check && x == null) return false;
                check = false;
                Take(x as Dictionary<string, object>);
                offset += end + 1 - line; line = end + 1;
            }
            have = have + n - line;
            if (line > 0) Buffer.BlockCopy(b, line, b, 0, have);
        }
    }

    static object Get(object d, string k) { Dictionary<string, object> m = d as Dictionary<string, object>; object v; return m != null && m.TryGetValue(k, out v) ? v : null; }
    static string Text(object d, string k) { return Get(d, k) as string ?? ""; }
    static bool Is(object d, string k) { object v = Get(d, k); return v is bool && (bool)v; }
    static long Number(object d, string k) { object v = Get(d, k); return v is long ? (long)v : 0; }
    static object[] Blocks(object content) {
        string s = content as string;
        if (s == null) return content as object[] ?? new object[0];
        Dictionary<string, object> d = new Dictionary<string, object>(); d["type"] = "text"; d["text"] = s;
        return new object[] { d };
    }
    static string Joined(object content) {
        List<string> o = new List<string>();
        foreach (object b in Blocks(content)) { if (Text(b, "type") == "text") o.Add(Text(b, "text")); }
        return string.Join("\n", o.ToArray());
    }
    static int Images(object content) { int n = 0; foreach (object b in Blocks(content)) if (Text(b, "type") == "image") n++; return n; }
    static string Between(string s, string tag) {
        int a = s.IndexOf("<" + tag + ">", StringComparison.Ordinal), z = s.IndexOf("</" + tag + ">", StringComparison.Ordinal);
        return a < 0 || z < a ? "" : s.Substring(a + tag.Length + 2, z - a - tag.Length - 2).Trim();
    }
    static string FirstLine(string s) {
        foreach (string l in s.Split('\n')) { string t = l.Trim(); if (t != "") return t.Length > 200 ? t.Substring(0, char.IsHighSurrogate(t[199]) ? 199 : 200) + "..." : t; }
        return "";
    }
    static void Event(Rec r, string kind, params object[] more) {
        System.Collections.Specialized.OrderedDictionary d = new System.Collections.Specialized.OrderedDictionary();
        d["at"] = r.At; d["kind"] = kind;
        for (int i = 0; i < more.Length; i += 2) d[(string)more[i]] = more[i + 1];
        r.Events.Add(KeelJson.Write(d).Substring(1));
    }
    static void Said(Rec r, string text, int images) {
        if (images > 0) Event(r, "sent", "text", text, "images", images); else Event(r, "sent", "text", text);
        r.End = "work";
    }

    void Take(Dictionary<string, object> x) {
        if (x == null) return;
        string type = Text(x, "type");
        if (type == "last-prompt") { leaf = Get(x, "leafUuid") as string; return; }
        if (type == "call-started") { started[Text(x, "toolUseId")] = true; return; }
        string id = Text(x, "uuid");
        if (id == "" || Is(x, "isSidechain")) return;
        Rec r = new Rec(); int p;
        if (at.TryGetValue(Text(x, "parentUuid"), out p)) r.Parent = p;
        if (at.TryGetValue(Text(x, "logicalParentUuid"), out p)) r.Logical = p;
        r.At = Text(x, "timestamp");
        object content = Get(Get(x, "message"), "content");
        if (type == "user") { r.Kind = 'u'; if (!Is(x, "isMeta") && !Is(x, "isCompactSummary")) TakeUser(r, x, content); }
        else if (type == "assistant") { r.Kind = 'a'; TakeAssistant(r, Get(x, "message"), content); }
        else if (type == "system" && Text(x, "subtype") == "compact_boundary") { r.Boundary = true; Event(r, "compacted"); }
        else if (type == "attachment") {
            object a = Get(x, "attachment");
            if (Text(a, "type") == "queued_command" && Text(a, "commandMode") == "prompt") Said(r, Joined(Get(a, "prompt")), Images(Get(a, "prompt")));
        }
        at[id] = recs.Count; recs.Add(r);
    }
    void TakeUser(Rec r, object x, object content) {
        bool result = false;
        foreach (object b in Blocks(content)) {
            if (Text(b, "type") != "tool_result") continue;
            result = true;
            List<string> parts = new List<string>();
            object inner = Get(b, "content");
            foreach (object c in Blocks(inner)) parts.Add(Get(c, "text") is string ? Text(c, "text") : "[" + Text(c, "type") + "]");
            string t = string.Join("\n", parts.ToArray());
            r.Results.Add(Text(b, "tool_use_id"));
            Event(r, "tool-result", "tool", Text(b, "tool_use_id"), "failed", Is(b, "is_error"), "left", Math.Max(0, t.Length - Cut), "text", t.Length > Cut ? t.Substring(0, Cut) : t);
        }
        if (result) { r.End = "work"; return; }
        string text = Joined(content), source = Text(x, "promptSource");
        if (first == null && source != "system") { first = text; entrypoint = Text(x, "entrypoint"); }
        if (text.StartsWith("[Request interrupted by user", StringComparison.Ordinal)) { Event(r, "inserted", "text", text); r.End = "interrupted"; }
        else if (text.StartsWith("<command-name>", StringComparison.Ordinal)) Said(r, (Between(text, "command-name") + " " + Between(text, "command-args")).Trim(), 0);
        else if (text.StartsWith("<local-command-std", StringComparison.Ordinal)) {
            Event(r, "note", "text", Between(text, "local-command-stdout") + Between(text, "local-command-stderr")); r.End = "wait";
        }
        else if (source == "system") r.End = "work";
        else if (source != "") Said(r, text, Images(content));
        else { Event(r, "inserted", "text", text); r.End = "work"; }
    }
    void TakeAssistant(Rec r, object m, object content) {
        r.Message = Text(m, "id");
        string stop = Text(m, "stop_reason"), model = Text(m, "model");
        if (model != "<synthetic>") {
            object u = Get(m, "usage"), c = Get(u, "cache_creation");
            r.Model = model;
            r.Context = Number(u, "input_tokens") + Number(u, "cache_read_input_tokens") + Number(u, "cache_creation_input_tokens");
            r.Cache = Number(c, "ephemeral_1h_input_tokens") > 0 ? 3600 : Number(c, "ephemeral_5m_input_tokens") > 0 ? 300 : 0;
        }
        foreach (object b in Blocks(content)) {
            string type = Text(b, "type");
            if (type == "text") {
                string t = Text(b, "text");
                if (model == "<synthetic>" && t == Unasked) continue;
                Event(r, "text", "text", t);
                r.End = stop != "" && stop != "tool_use" ? "wait" : "work"; r.EndText = FirstLine(t);
            }
            else if (type == "tool_use") {
                Call k = new Call(); k.Id = Text(b, "id"); k.Name = Text(b, "name"); k.Question = "";
                object[] asked = Get(Get(b, "input"), "questions") as object[];
                if (k.Name == "AskUserQuestion" && asked != null && asked.Length > 0) k.Question = FirstLine(Text(asked[0], "question"));
                string j = KeelJson.Write(Get(b, "input"));
                if (j.Length > Cut) Event(r, "tool", "tool", k.Id, "name", k.Name, "inputText", j.Substring(0, Cut), "left", j.Length - Cut);
                else Event(r, "tool", "tool", k.Id, "name", k.Name, "input", Get(b, "input"));
                r.Calls.Add(k); r.End = "work";
            }
            else r.End = "work";
        }
    }

    // The record a resumed session goes on from. 'last-prompt' names one, and the last message of the
    // file is another; where the second hangs from the first, or from the response the first belongs
    // to, the session goes on from the second, and otherwise from the first.
    int Tip(out bool last) {
        int l = recs.Count - 1, n;
        while (l >= 0 && recs[l].Kind == 'o') l--;
        last = true;
        if (leaf == null || !at.TryGetValue(leaf, out n)) return l;
        int b = n;
        while (recs[b].Kind == 'o' && recs[b].Parent >= 0) b = recs[b].Parent;
        if (recs[b].Results.Count > 0) for (int i = b - 1; i >= 0; i--) if (Makes(recs[i], recs[b].Results[0])) { b = i; break; }
        if (recs[b].Calls.Count > 0 && recs[b].Message != "") for (int i = 0; i < b; i++) if (recs[i].Message == recs[b].Message) { b = i; break; }
        for (int i = l; i >= b; i = recs[i].Parent) if (i == b) return l;
        last = false;
        return n;
    }
    static bool Makes(Rec r, string tool) { foreach (Call c in r.Calls) if (c.Id == tool) return true; return false; }

    // The records of the branch in the file's order. Calls made side by side fork the file, each with its
    // result, so the results are found by the call's id and the calls by the response's.
    List<Rec> Branch() {
        bool last; int tip = Tip(out last);
        bool[] on = new bool[recs.Count];
        Dictionary<string, bool> messages = new Dictionary<string, bool>(StringComparer.Ordinal), open = new Dictionary<string, bool>(StringComparer.Ordinal);
        for (int i = tip; i >= 0; ) {
            on[i] = true;
            if (recs[i].Message != "") messages[recs[i].Message] = true;
            int up = recs[i].Parent;
            if (up < 0 && recs[i].Boundary) {
                up = recs[i].Logical;
                // What came before a shortened conversation is often not named by a record of this file.
                if (up < 0) for (up = i - 1; up >= 0 && recs[up].Kind == 'o'; ) up--;
            }
            i = up;
        }
        for (int i = 0; i < on.Length; i++) {
            if (last && !on[i] && recs[i].Calls.Count > 0 && messages.ContainsKey(recs[i].Message)) on[i] = true;
            if (on[i]) foreach (Call c in recs[i].Calls) open[c.Id] = true;
        }
        for (int i = 0; i < on.Length; i++) if (on[i]) foreach (string t in recs[i].Results) open.Remove(t);
        for (int i = on.Length - 1; i >= 0; i--) if (!on[i]) foreach (string t in recs[i].Results) if (open.Remove(t)) on[i] = true;
        List<Rec> o = new List<Rec>();
        for (int i = 0; i < on.Length; i++) if (on[i]) o.Add(recs[i]);
        return o;
    }

    Reading Build() {
        Reading v = new Reading(); v.State = "read"; v.Entrypoint = entrypoint; v.First = first ?? "";
        List<Call> open = new List<Call>(); string end = "work", text = "", message = "";
        foreach (Rec r in Branch()) {
            v.Parts.AddRange(r.Events);
            if (r.Context > 0) { v.Context = r.Context; v.Model = r.Model; v.LastResponse = r.At; }
            if (r.Cache > 0) v.CacheSeconds = r.Cache;
            if (r.End == "") continue;
            end = r.End; text = r.EndText;
            if (r.Results.Count == 0 && (r.Kind != 'a' || r.Message != message)) open.Clear();
            if (r.Kind == 'a') message = r.Message;
            open.AddRange(r.Calls);
            foreach (string t in r.Results) open.RemoveAll(delegate(Call c) { return c.Id == t; });
        }
        const string Waiting = "stopped while waiting on you";
        if (open.Count > 0) {
            Call c = open[0];
            if (c.Name == "AskUserQuestion") v.Said = Waiting + ", for an answer" + Quoted(c.Question);
            else if (started.ContainsKey(c.Id) || c.Name == "Agent" || c.Name == "Task") v.Said = "stopped mid-work";
            else v.Said = Waiting + ": it asked to use " + c.Name;
        }
        else if (end == "interrupted") v.Said = Waiting + ": its turn had been stopped";
        else v.Said = end == "wait" ? Waiting + Quoted(text) : "stopped mid-work";
        return v;
    }
    static string Quoted(string s) { return s == "" ? "" : ": \"" + s + "\""; }
}

public static class KeelImage {
    // The size of an image given as base64, -1 when it is no plain base64, -2 when it is not of the type.
    public static long Size(string type, string data) {
        byte[] b;
        try { b = Convert.FromBase64String(data); } catch (FormatException) { return -1; }
        if (data.Length != (b.Length + 2) / 3 * 4) return -1;
        string h = Encoding.GetEncoding(28591).GetString(b, 0, Math.Min(12, b.Length));
        bool ok = type == "image/png" ? h.StartsWith("\x0089PNG\r\n\x001a\n", StringComparison.Ordinal)
            : type == "image/jpeg" ? h.StartsWith("\x00ff\x00d8\x00ff", StringComparison.Ordinal)
            : type == "image/gif" ? h.StartsWith("GIF8", StringComparison.Ordinal)
            : type == "image/webp" && h.StartsWith("RIFF", StringComparison.Ordinal) && h.EndsWith("WEBP", StringComparison.Ordinal);
        return ok ? b.Length : -2;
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
$KrNewFolders = Join-Path $env:USERPROFILE '.keel\dashboard\new-project'
$KrNewWords = 'Start a new keel project. What I want to get done: '
# A text that is only one of the messages an item's own control sends.
$KrItemWords = '^\s*(start\s+phase\s+W[0-9]+\.[0-9]+[a-z]?|resume\s+W[0-9]+\.[0-9]+[a-z]?|close\s+out\s+W[0-9]+|plan\s+W[0-9]+)\s*$'
# What every session is told beside its first message, and what each kind is told after it.
$KrInstructed = 'This session runs in the keel dashboard, a page in the operator''s browser, and not in a terminal or an editor. ' +
    'The operator reads your messages there and answers there. A question you write in a message, and one you ask with the AskUserQuestion tool, both reach them on the page, and so does each permission request. ' +
    'They cannot see a terminal, open a link to a local file from the page, or run a slash command here, so name files by their full path and give any command they must run themselves as text. '
$KrInstructions = @{
    item  = $KrInstructed + 'When this session has to be started again, for example to load a new version of keel or to begin the next phase, tell them to press End on this session''s panel in the dashboard, and then Start or Continue beside the item there.'
    plain = $KrInstructed + 'They started it with a text of their own, for no phase of this project''s plan. When it has to be started again, for example to load a new version of keel, tell them to press End on this session''s panel in the dashboard, and then to start another in the box "Session with no phase" on the project''s page there. A phase of the plan is started with Start or Continue beside its item there.'
    new   = $KrInstructed + 'They started it to make a new keel project. This session runs in an empty folder of the dashboard''s own, and nothing of the project is kept there: make the project in the folder they name, and ask them for it by its full path when they have not named one. ' +
        'Once the project is made, tell them that it is in the dashboard''s menu within a minute, and to open it there and press Start beside its next item. Do not begin that work in this session.'
}

# Sessions started here since the server started, by id, in the order they started.
$script:KrSessions = [ordered]@{}
$script:KrBusy = $false
$script:KrGen = 0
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
        else {
            foreach ($krK in @('order', 'archived')) { if ($krWhy -eq '' -and $krRead.ContainsKey($krK) -and ($krRead[$krK] -isnot [array] -or @($krRead[$krK] | Where-Object { $_ -isnot [string] -or $_ -eq '' }).Count -gt 0)) { $krWhy = "`"$krK`" is not a list of names" } }
            if ($krWhy -eq '') { $krDoc = $krRead }
        }
    }
    catch { $krWhy = $(if ($null -ne $_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }) }
    if ($krWhy -ne '') { return [pscustomobject]@{ Error = "the dashboard's settings file, .keel\dashboard\settings.json in your user folder, cannot be read ($krWhy); mend or remove it"; Doc = $null } }
    return [pscustomobject]@{ Error = $null; Doc = $krDoc }
}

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

# What a line was started for: 'item', 'plain' (a session with no phase) or 'new' (a new project).
function Get-KrKind { param($KrLine) $krM = Get-KrText $KrLine 'message'; if ($krM -ceq 'plain' -or $krM -ceq 'new') { return $krM }; return 'item' }

# ---------------------------------------------------------------------------
# The order of the projects, and the archived ones
# ---------------------------------------------------------------------------

# Every name in its place, one that is on the list no more too: a project not in the saved order stands
# first, where the state tool's list has it among such ones.
function Get-KrOrder {
    param($KrDoc)
    $krSaved = @($(if ($null -ne $KrDoc) { $KrDoc['order'] }) | Where-Object { $null -ne $_ } | Select-Object -Unique)
    return @(@($script:KdOrder | Where-Object { $krSaved -cnotcontains $_ }) + $krSaved)
}
function Get-KrArchived { param($KrDoc) return @($(if ($null -ne $KrDoc) { $KrDoc['archived'] }) | Where-Object { $null -ne $_ }) }

# Moves one project before or after another, archives one or restores one. Only the settings file changes.
function Invoke-KrProjects {
    param($KrBody)
    $krVerbs = @(@('move', 'archive', 'restore') | Where-Object { $KrBody.ContainsKey($_) })
    $krSides = @(@('before', 'after') | Where-Object { $KrBody.ContainsKey($_) })
    if ($krVerbs.Count -ne 1 -or $krSides.Count -ne $(if ($krVerbs[0] -ceq 'move') { 1 } else { 0 })) { return (New-KrRefusal 400 'bad-request' 'name one project to archive or restore, or one to move and one to move it before or after') }
    $krP = Find-KdProject (Get-KrText $KrBody $krVerbs[0])
    if ($null -eq $krP) { return (New-KrRefusal 404 'no-project' 'no such project') }
    $krSet = Read-KrSettings
    if ($null -ne $krSet.Error) { return (New-KrRefusal 409 'settings' $krSet.Error) }
    if ($krVerbs[0] -ceq 'move') {
        $krBy = Find-KdProject (Get-KrText $KrBody $krSides[0])
        if ($null -eq $krBy) { return (New-KrRefusal 404 'no-project' 'no such project') }
        if ($krBy.Name -ceq $krP.Name) { return (New-KrRefusal 400 'bad-request' 'a project cannot be moved beside itself') }
        $krSet.Doc['order'] = @(foreach ($krN in @(Get-KrOrder $krSet.Doc)) {
            if ($krN -ceq $krP.Name) { continue }
            if ($krN -cne $krBy.Name) { $krN } elseif ($krSides[0] -ceq 'before') { $krP.Name; $krN } else { $krN; $krP.Name }
        })
    }
    else {
        $krRest = @(Get-KrArchived $krSet.Doc | Where-Object { $_ -cne $krP.Name })
        $krSet.Doc['archived'] = @(@($krRest) + @(if ($krVerbs[0] -ceq 'archive') { $krP.Name }))
    }
    try { Save-KrSettings $krSet.Doc }
    catch { return (New-KrRefusal 409 'settings' "the dashboard's settings file could not be written: $(Get-KrInner $_)") }
    return (New-KrAnswer 200 ([ordered]@{ ok = $true }))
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

# Whether a session with no phase may start in a project: { can; why }. It starts no planned work, so
# what holds an item does not hold it, and neither does the project being concluded.
function Get-KrBox {
    param($KrP)
    $krWhy = @(
        if (-not $KrP.RootExists) { New-KrReason 'no-folder' }
        elseif ($null -eq $KrP.Model) { New-KrReason 'not-read' }
        elseif ($KrP.Shared -and $null -eq $KrP.Model.me) { New-KrReason 'no-person' }
    )
    return [ordered]@{ can = ($krWhy.Count -eq 0); why = $krWhy }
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

# Every open session on this machine: { Id; Pid; Project; Where; Started; Item; Kind }. Kind is '' for one not on this server's list.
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
            $krKind = ''
            $krLine = $(if ($null -ne $krLines) { Get-KrLine $krLines $krId } else { $null })
            if ($null -ne $krLine -and $krWhere -ceq 'program') { $krWhere = 'page'; $krItem = Get-KrText $krLine 'item'; $krKind = Get-KrKind $krLine }
            $krMs = Get-KrNumber $krD 'startedAt'
            $krSeen[$krId] = $true
            $krOut += [pscustomobject]@{ Id = $krId; Pid = $krPid; Project = (Get-KrProjectOf (Get-KrText $krD 'cwd')); Where = $krWhere; Item = $krItem; Kind = $krKind
                Started = $(if ($krMs -gt 0) { [DateTimeOffset]::FromUnixTimeMilliseconds([long]$krMs).UtcDateTime.ToString('o') } else { $null }) }
        }
    }
    foreach ($krS in @($script:KrSessions.Values)) {
        if ($krS.Ended -or $krSeen.ContainsKey($krS.Id)) { continue }
        $krOut += [pscustomobject]@{ Id = $krS.Id; Pid = $krS.Run.Id; Project = $krS.Project; Where = 'page'; Item = $krS.Item; Kind = $krS.Kind; Started = $krS.Started }
    }
    return $krOut
}

# ---------------------------------------------------------------------------
# After a stop: what a listed session said
# ---------------------------------------------------------------------------

# The transcripts read, by session id; what the overview says of stopped sessions; and who had a
# session open when last looked, at most every 2 s.
$script:KrTranscripts = @{}
$script:KrStopped = @()
$script:KrStoppedAt = [DateTime]::MinValue
$script:KrOpenList = @()
$script:KrOpenAt = [DateTime]::MinValue

# The transcript of one line of the settings file, looked at now, or $null when there is none. This is
# the only place that makes a transcript's path: an id of the server's own list, in the folder of the
# project's root, or in that of the session's own folder where it was started for a new project.
function Get-KrTranscript {
    param($KrLine, $KrP)
    $krId = Get-KrText $KrLine 'id'
    if ($krId -cnotmatch '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$') { return $null }
    if ((Get-KrKind $KrLine) -ceq 'new') { $krRoot = Join-Path $KrNewFolders $krId }
    elseif ($null -eq $KrP -or [string]::IsNullOrWhiteSpace($KrP.Root)) { return $null }
    else { $krRoot = $KrP.Root }
    $krBase = Join-Path $env:USERPROFILE '.claude\projects'
    $krHead = Get-KdHead $krRoot
    $krFile = [System.IO.Path]::Combine($krBase, $krHead, "$krId.jsonl")
    # Claude Code cuts a long folder name and adds characters of its own.
    if ($krHead.Length -ge 200 -and [System.IO.Directory]::Exists($krBase)) {
        foreach ($krD in [System.IO.Directory]::GetDirectories($krBase, "$krHead*")) {
            $krF = [System.IO.Path]::Combine($krD, "$krId.jsonl")
            if ([System.IO.File]::Exists($krF)) { $krFile = $krF; break }
        }
    }
    $krT = $script:KrTranscripts[$krId]
    if ($null -eq $krT -or $krT.Path -ne $krFile) { $krT = New-Object KeelTranscript $krFile; $script:KrTranscripts[$krId] = $krT }
    [void]$krT.Look()
    return $krT
}

# The first message the server sent a session for an item, from its line.
function Get-KrFirst {
    param($KrLine)
    $krItem = Get-KrText $KrLine 'item'
    switch -CaseSensitive (Get-KrText $KrLine 'message') {
        'start' { return "start phase $krItem" }
        'resume' { return "resume $krItem" }
        'close' { return ($krItem -creplace '^close ', 'close out ') }
        'plan' { return $krItem }
    }
    return ''
}

function Get-KrWhere { param([string]$KrPlace) if ($KrPlace -ceq 'page') { return 'in this dashboard' } elseif ($KrPlace -ceq 'editor') { return 'in an editor' } elseif ($KrPlace -ceq 'terminal') { return 'in a terminal' }; return 'in another program' }

# May a listed session be reopened: { can; kind; why }. The offer and the refusal both come from here.
# It takes one reading of the transcript, since the next can arrive between two looks at it.
function Get-KrReopen {
    param($KrLine, $KrP, $KrV, $KrHeld)
    $krKind = ''
    $krWhy = ''
    $krFor = Get-KrKind $KrLine
    if ($krFor -ceq 'new') {
        if (-not [System.IO.Directory]::Exists((Join-Path $KrNewFolders (Get-KrText $KrLine 'id')))) { $krKind = 'not-startable'; $krWhy = 'it cannot be resumed: the folder it ran in is missing' }
    }
    elseif ($null -eq $KrP -and @($script:KdOrder).Count -eq 0) { $krKind = 'reading'; $krWhy = 'the projects are still being read; try again in a moment' }
    elseif ($null -eq $KrP) { $krKind = 'no-project'; $krWhy = 'its project is not on this machine''s list any more' }
    elseif (-not $KrP.RootExists) { $krKind = 'not-startable'; $krWhy = "it cannot be resumed: $(Get-KrReasonText @(New-KrReason 'no-folder'))" }
    if ($krKind -ne '') { }
    elseif ($null -ne $KrHeld) { $krKind = 'held'; $krWhy = "that session is open in process $($KrHeld.Pid); a session open twice loses messages" }
    elseif ($null -eq $KrV -or $KrV.State -ceq 'gone') { $krKind = 'gone'; $krWhy = 'its conversation is no longer on this machine' }
    elseif ($KrV.State -ceq 'failed') { $krKind = 'gone'; $krWhy = "its conversation could not be read: $($KrV.Error)" }
    elseif ($KrV.State -ceq 'reading') { $krKind = 'reading'; $krWhy = 'its conversation is still being read; try again in a moment' }
    elseif ($KrV.Entrypoint -cne 'sdk-cli') { $krKind = 'not-headless'; $krWhy = 'its conversation was not begun by this dashboard but in another program' }
    elseif ($krFor -ceq 'item' -and $KrV.First -cne (Get-KrFirst $KrLine)) { $krKind = 'other-message'; $krWhy = 'its conversation does not begin with the message this dashboard sent' }
    return [ordered]@{ can = ($krKind -eq ''); kind = $krKind; why = $krWhy }
}

# The open process of a session, or $null, from a list at most 2 s old.
function Get-KrHeld {
    param([string]$KrId)
    if (([DateTime]::UtcNow - $script:KrOpenAt).TotalSeconds -ge 2) { $script:KrOpenList = @(Get-KrOpen); $script:KrOpenAt = [DateTime]::UtcNow }
    foreach ($krO in $script:KrOpenList) { if ($krO.Id -ceq $KrId) { return $krO } }
    return $null
}

# A listed session, looked at now: { Line; P; T; V; Held; Reopen; Said }. $null when it is not listed.
function Get-KrListed {
    param([string]$KrId)
    $krSet = Read-KrSettings
    if ($KrId -eq '' -or $null -ne $krSet.Error) { return $null }
    $krLine = Get-KrLine $krSet.Doc $KrId
    if ($null -eq $krLine) { return $null }
    $krP = Find-KdProject (Get-KrText $krLine 'project')
    $krT = Get-KrTranscript $krLine $krP
    $krV = $(if ($null -ne $krT) { $krT.View } else { $null })
    $krHeld = Get-KrHeld $KrId
    $krSaid = 'stopped'
    if ($null -ne $krHeld) { $krSaid = "open $(Get-KrWhere $krHeld.Where)" }
    elseif ($null -ne $krV -and $krV.State -ceq 'reading') { $krSaid = 'stopped; what it was doing is being read' }
    elseif ($null -ne $krV -and $krV.State -ceq 'read') { $krSaid = $krV.Said }
    return [pscustomobject]@{ Line = $krLine; P = $krP; T = $krT; V = $krV; Held = $krHeld; Reopen = (Get-KrReopen $krLine $krP $krV $krHeld); Said = $krSaid }
}

# What the overview says of stopped sessions, at most every 2 s: of each unfinished item the newest
# listed session, where that is none of this server's; and the $KrNewest newest with no phase of each
# project, and for a new project, that are none of this server's. The mark moves when there is
# something new to ask for; nothing that was said is in it.
$KrNewest = 5
function Update-KrStopped {
    $krNow = [DateTime]::UtcNow
    if (($krNow - $script:KrStoppedAt).TotalSeconds -lt 2) { return }
    $script:KrStoppedAt = $krNow
    $krOut = @()
    $krSet = Read-KrSettings
    $krLines = @($(if ($null -eq $krSet.Error) { $krSet.Doc['sessions'] }) | Where-Object { $_ -is [System.Collections.IDictionary] })
    $krItems = @{}
    $krDone = @{}
    for ($krI = $krLines.Count - 1; $krI -ge 0; $krI--) {
        $krLine = $krLines[$krI]
        $krName = Get-KrText $krLine 'project'
        $krItem = Get-KrText $krLine 'item'
        $krKind = Get-KrKind $krLine
        $krP = $null
        $krId = Get-KrText $krLine 'id'
        if ($krKind -ceq 'item') {
            if ($krDone.ContainsKey("$krName|$krItem")) { continue }
            $krP = Find-KdProject $krName
            if ($null -eq $krP -or $null -eq $krP.Model) { continue }
            if (-not $krItems.ContainsKey($krName)) { $krItems[$krName] = @(@($krP.Model.unfinished | ForEach-Object { $_.id }) + @(Get-KrDerived $krP.Model)) }
            if ($krItems[$krName] -cnotcontains $krItem) { continue }
            $krDone["$krName|$krItem"] = $true
            if ($script:KrSessions.Contains($krId)) { continue }
        }
        else {
            # Where a line for a new project names one all the same, that name is not used.
            if ($krKind -ceq 'new') { $krName = '' } else { $krP = Find-KdProject $krName; if ($null -eq $krP) { continue } }
            if ($script:KrSessions.Contains($krId)) { continue }
            $krItem = ''
            $krCount = [int]$krDone["$krKind|$krName"]
            if ($krCount -ge $KrNewest) { continue }
            $krDone["$krKind|$krName"] = $krCount + 1
        }
        $krT = Get-KrTranscript $krLine $krP
        if ($null -eq $krT) { continue }
        $krHeld = Get-KrHeld $krId
        $krV = $krT.View
        $krThere = $(if ($null -ne $krP) { $krP.RootExists } else { [System.IO.Directory]::Exists((Join-Path $KrNewFolders $krId)) })
        $krOut += [ordered]@{ id = $krId; kind = $krKind; project = $krName; ref = (Get-KrRef $krName); item = $krItem; startedAt = (Get-KrText $krLine 'startedAt')
            mark = "$($krV.Gen).$($krV.Version).$krThere.$(if ($null -ne $krHeld) { $krHeld.Pid })" }
    }
    $script:KrStopped = $krOut
    foreach ($krId in @($script:KrTranscripts.Keys)) { if (($krNow - $script:KrTranscripts[$krId].Used).TotalSeconds -gt 300) { $script:KrTranscripts.Remove($krId) } }
}

# One stopped session as JSON text, in the shape of one that runs here.
function Get-KrStoppedJson {
    param($KrL, [int]$KrSince, [string]$KrGen)
    $krV = $KrL.V
    $krHas = ($null -ne $krV)
    $krD = [ordered]@{
        id = (Get-KrText $KrL.Line 'id'); kind = (Get-KrKind $KrL.Line); project = (Get-KrText $KrL.Line 'project'); ref = (Get-KrRef (Get-KrText $KrL.Line 'project')); item = (Get-KrText $KrL.Line 'item')
        startedAt = (Get-KrText $KrL.Line 'startedAt'); status = 'stopped'; mode = ''; model = $(if ($krHas) { $krV.Model } else { '' })
        chosen = [ordered]@{ mode = ''; model = ''; effort = '' }; servers = @(); cost = $null
        context = $(if ($krHas -and $krV.Context -gt 0) { $krV.Context } else { $null }); window = $null
        lastResponseAt = $(if ($krHas) { $krV.LastResponse } else { $null }); cacheSeconds = $(if ($krHas -and $krV.CacheSeconds -gt 0) { $krV.CacheSeconds } else { $null })
        waiting = @(); ended = $null; ending = $false; last = $(if ($krHas) { $krV.Count } else { 0 }); at = [DateTime]::UtcNow.ToString('o')
        gen = $(if ($krHas) { $krV.Gen } else { '' }); said = $KrL.Said; reopen = $KrL.Reopen
    }
    $krText = [KeelJson]::Write($krD)
    $krFrom = $(if ($KrGen -ne '' -and $KrGen -cne $krD['gen']) { 0 } else { $KrSince })
    return $krText.Substring(0, $krText.Length - 1) + ',"events":[' + $(if ($krHas) { [string]::Join(',', $krV.Events($krFrom)) } else { '' }) + ']}'
}

# ---------------------------------------------------------------------------
# Images in a message
# ---------------------------------------------------------------------------

# The page holds the same three limits, in web/app.js; this server decides.
$KrImages = 20
$KrImageBytes = 10485760
$KrImagesBytes = 20971520
$KrTextBytes = 1048576

# The blocks for Claude Code, or a refusal: { No; Blocks }.
function Read-KrImages {
    param($KrBody)
    $krOut = [pscustomobject]@{ No = $null; Blocks = @() }
    $krList = $KrBody['images']
    if ($null -eq $krList) { return $krOut }
    if ($krList -isnot [array]) { $krOut.No = New-KrRefusal 400 'bad-request' 'images must be a list'; return $krOut }
    if ($krList.Count -gt $KrImages) { $krOut.No = New-KrRefusal 413 'too-many-images' "a message holds at most $KrImages images"; return $krOut }
    $krSum = [long]0
    $krN = 0
    foreach ($krI in $krList) {
        $krN++
        $krType = Get-KrText $krI 'type'
        $krData = Get-KrText $krI 'data'
        if (@('image/png', 'image/jpeg', 'image/gif', 'image/webp') -cnotcontains $krType) { $krOut.No = New-KrRefusal 400 'bad-image' "image $krN is not a PNG, JPEG, GIF or WebP image"; return $krOut }
        $krSize = [KeelImage]::Size($krType, $krData)
        if ($krSize -lt 0) { $krOut.No = New-KrRefusal 400 'bad-image' $(if ($krSize -eq -1) { "image $krN is not base64" } else { "image $krN does not hold what its type says" }); return $krOut }
        $krSum += $krSize
        if ($krSize -gt $KrImageBytes) { $krOut.No = New-KrRefusal 413 'image-too-large' "image $krN is over $($KrImageBytes / 1048576) MB"; return $krOut }
        if ($krSum -gt $KrImagesBytes) { $krOut.No = New-KrRefusal 413 'image-too-large' "the images are over $($KrImagesBytes / 1048576) MB together"; return $krOut }
        $krOut.Blocks += [ordered]@{ type = 'image'; source = [ordered]@{ type = 'base64'; media_type = $krType; data = $krData } }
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

# The text and the images of a message the operator wrote: { No; Text; Blocks }.
function Read-KrMessage {
    param($KrBody, [string]$KrWhat, [bool]$KrNeedsText)
    $krOut = [pscustomobject]@{ No = $null; Text = (Get-KrText $KrBody 'text'); Blocks = @() }
    $krI = Read-KrImages $KrBody
    $krOut.No = $krI.No
    $krOut.Blocks = $krI.Blocks
    if ($null -ne $krOut.No) { return $krOut }
    if ($krOut.Text.Trim() -eq '' -and ($KrNeedsText -or $krOut.Blocks.Count -eq 0)) { $krOut.No = New-KrRefusal 400 'bad-request' "$KrWhat is empty" }
    elseif ([System.Text.Encoding]::UTF8.GetByteCount($krOut.Text) -gt $KrTextBytes) { $krOut.No = New-KrRefusal 413 'too-long' "the text of $KrWhat is over 1 MB" }
    return $krOut
}

# The one place that starts a session. $KrWay is 'item', 'text' (with no phase, or for a new project) or
# 'resume'. $krFor says what the session is for, as Get-KrKind does; one for a new project has no $krP.
function Invoke-KrStart {
    param($KrBody, [string]$KrWay)
    $KrResume = ($KrWay -ceq 'resume')
    $krSet = Read-KrSettings
    $krId = ''
    $krFor = 'item'
    $krSay = $null
    if ($KrResume) {
        $krId = Get-KrText $KrBody 'id'
        if ($null -ne $krSet.Error) { return (New-KrRefusal 409 'settings' $krSet.Error) }
        $krLine = Get-KrLine $krSet.Doc $krId
        if ($null -eq $krLine) { return (New-KrRefusal 409 'not-listed' 'that session was not started from this dashboard, so it is not resumed here') }
        $krName = Get-KrText $krLine 'project'
        $krItem = Get-KrText $krLine 'item'
        $krFor = Get-KrKind $krLine
    }
    else {
        $krName = Get-KrText $KrBody 'project'
        $krItem = Get-KrText $KrBody 'item'
        if ($KrWay -ceq 'text') {
            $krFor = Get-KrText $KrBody 'kind'
            $krItem = ''
            if (@('plain', 'new') -cnotcontains $krFor) { return (New-KrRefusal 400 'bad-request' 'kind must be plain or new') }
        }
    }
    $krP = $(if ($krFor -ceq 'new') { $null } else { Find-KdProject $krName })
    if ($krFor -cne 'new' -and $null -eq $krP) { return (New-KrRefusal 404 'no-project' 'no such project') }
    $krName = $(if ($null -ne $krP) { $krP.Name } else { '' })
    if ($KrWay -ceq 'text') {
        if ($krFor -ceq 'plain') {
            $krBox = Get-KrBox $krP
            if (-not $krBox.can) { return (New-KrRefusal 409 'not-startable' "no session can be started there: $(Get-KrReasonText $krBox.why)" @{ why = $krBox.why }) }
        }
        $krSay = Read-KrMessage $KrBody 'the message' ($krFor -ceq 'new')
        if ($null -ne $krSay.No) { return $krSay.No }
        if ($krSay.Text -match $KrItemWords) { return (New-KrRefusal 409 'item-words' 'that text starts an item of a project''s plan: open the project from the menu and press Start or Continue beside the item, where it is checked whether it may start') }
        if ($krFor -ceq 'new') { $krSay.Text = $KrNewWords + $krSay.Text }
    }
    $krChosen = Read-KrChoices $KrBody
    if ($krChosen.Error -ne '') { return (New-KrRefusal 400 'not-offered' $krChosen.Error) }
    if ($null -ne $krSet.Error) { return (New-KrRefusal 409 'settings' $krSet.Error) }

    $krMay = $null
    if ($KrResume) {
        if ($null -ne $krP -and -not $krP.RootExists) { return (New-KrRefusal 409 'not-startable' "it cannot be resumed: $(Get-KrReasonText @(New-KrReason 'no-folder'))" @{ why = @(New-KrReason 'no-folder') }) }
        # Read to its end before it goes on; the wait is short, since it holds up every other answer.
        $krT = Get-KrTranscript $krLine $krP
        $krClock = [System.Diagnostics.Stopwatch]::StartNew()
        $krFresh = ($null -eq $krT -or $krT.Look())
        while (-not $krFresh -and $krT.View.State -cne 'failed' -and $krClock.ElapsedMilliseconds -lt 1500) { Start-Sleep -Milliseconds 15; $krFresh = $krT.Look() }
        $krV = $(if ($null -ne $krT) { $krT.View } else { $null })
    }
    elseif ($krFor -ceq 'item') {
        $krMay = Get-KrStart $krP $krItem
        if (-not $krMay.can) { return (New-KrRefusal 409 'not-startable' "$krItem cannot be started: $(Get-KrReasonText $krMay.why)" @{ why = $krMay.why }) }
    }

    $krOpen = @(Get-KrOpen)
    if ($KrResume) {
        $krHeld = @($krOpen | Where-Object { $_.Id -ceq $krId })
        $krCan = Get-KrReopen $krLine $krP $krV $(if ($krHeld.Count -gt 0) { $krHeld[0] } else { $null })
        if ($krHeld.Count -gt 0) { return (New-KrRefusal 409 $krCan.kind $krCan.why @{ pid = $krHeld[0].Pid; where = $krHeld[0].Where }) }
        if (-not $krCan.can) { return (New-KrRefusal 409 $krCan.kind $krCan.why) }
        if (-not $krFresh) { return (New-KrRefusal 409 'reading' 'its conversation is still being read; try again in a moment') }
    }
    $krHere = @($krOpen | Where-Object { $null -ne $krP -and $_.Project -ceq $krP.Name })
    $krGo = ($KrBody['confirm'] -is [bool] -and $KrBody['confirm'])
    if ($krHere.Count -gt 0 -and -not $krGo) {
        $krList = @($krHere | ForEach-Object {
            [ordered]@{ session = $_.Id; pid = $_.Pid; where = $_.Where; startedAt = $_.Started; item = $_.Item; kind = $_.Kind
                        phase = $(if ($krP.SessLast.ContainsKey($_.Id)) { $krP.SessLast[$_.Id] } else { '' }) }
        })
        $krSaid = @($krList | ForEach-Object {
            $krOn = $(if ($_.item -ne '') { "on $($_.item)" } elseif ($_.phase -ne '') { "last moved $($_.phase)" } elseif ($_.kind -ceq 'plain') { 'with no phase' } else { 'what it works on is not known' })
            "a session $(Get-KrWhere $_.where), started $($_.startedAt), $krOn"
        }) -join '; '
        return (New-KrRefusal 409 'open' "this project is already open: $krSaid. Two sessions in one folder can overwrite each other's files." @{ open = $krList })
    }

    $krArgs = @($KrBase)
    if ($KrResume) { $krArgs += @('--resume', $krId) }
    else {
        $krId = [guid]::NewGuid().ToString()
        $krArgs += @('--session-id', $krId, '--append-system-prompt', $KrInstructions[$krFor])
    }
    if ($krChosen.Mode -ne '') { $krArgs += @('--permission-mode', $krChosen.Mode) }
    if ($krChosen.Model -ne '') { $krArgs += @('--model', $krChosen.Model) }
    if ($krChosen.Effort -ne '') { $krArgs += @('--effort', $krChosen.Effort) }
    $krDeny = @($krSet.Doc['denyServers'] | Where-Object { $null -ne $_ })
    if ($krDeny.Count -gt 0) { $krArgs += @('--settings', [KeelJson]::Write([ordered]@{ deniedMcpServers = @($krDeny | ForEach-Object { [ordered]@{ serverName = [string]$_ } }) })) }

    $krAt = [DateTime]::UtcNow.ToString('o')
    if (-not $KrResume) {
        $krKept = @($krSet.Doc['sessions'] | Where-Object { $null -ne $_ })
        # Of a text nothing is written down, and of a session with no phase no item.
        $krNew = [ordered]@{ id = $krId; project = $krName; item = $krItem; message = $(if ($krFor -ceq 'item') { $krMay.how } else { $krFor }); startedAt = $krAt }
        foreach ($krK in @('project', 'item')) { if ($krNew[$krK] -eq '') { $krNew.Remove($krK) } }
        $krSet.Doc['sessions'] = @($krKept) + @($krNew)
        $krBefore = $krSet.Doc['choices']
        # With no list read only "my settings" can be asked for, which is then no choice to remember.
        if ($script:KrOffer.State -ceq 'read') { Set-KrChoices $krSet.Doc $krChosen }
        try { Save-KrSettings $krSet.Doc }
        catch { return (New-KrRefusal 409 'settings' "the dashboard's settings file could not be written: $(Get-KrInner $_)") }
    }
    $krRoot = $(if ($krFor -ceq 'new') { Join-Path $KrNewFolders $krId } else { $krP.Root })
    try {
        if ($krFor -ceq 'new' -and -not $KrResume) { [void][System.IO.Directory]::CreateDirectory($krRoot) }
        $krRun = Start-KrProcess $krRoot $krArgs
    }
    catch {
        $krWhy = Get-KrInner $_
        if (-not $KrResume) {
            # Deletes an empty folder only.
            if ($krFor -ceq 'new') { try { [System.IO.Directory]::Delete($krRoot) } catch { } }
            $krSet.Doc['sessions'] = @($krKept)
            if ($null -eq $krBefore) { [void]$krSet.Doc.Remove('choices') } else { $krSet.Doc['choices'] = $krBefore }
            try { Save-KrSettings $krSet.Doc } catch { [Console]::Error.WriteLine("keel-dashboard: the settings file could not be put back: $(Get-KrInner $_)") }
        }
        return (New-KrRefusal 409 'not-started' "no session was started: $krWhy")
    }
    # Assigned in the branch: an 'if' used as a value would unroll the list.
    $krEvents = New-Object 'System.Collections.Generic.List[string]'
    if ($KrResume) { $krEvents = $krV.Events(0) }
    $script:KrGen++
    $krS = [pscustomobject]@{
        Id = $krId; Kind = $krFor; Project = $krName; Item = $krItem; Run = $krRun; Started = $krAt; Events = $krEvents; Gen = "s$($script:KrGen)"
        Turn = $false; Pending = [ordered]@{}; Mode = $krChosen.Mode; Chosen = $krChosen; Model = ''; Servers = @(); Cost = $null
        Context = $null; Window = $null; LastResponse = $null; CacheSeconds = $null; LastError = ''
        EndAsked = $null; Stopped = $false; ExitSeen = $null; Ended = $false; Code = $null; Error = $null
    }
    if ($KrResume) {
        $krS.Model = $krV.Model
        $krS.LastResponse = $krV.LastResponse
        if ($krV.Context -gt 0) { $krS.Context = $krV.Context }
        if ($krV.CacheSeconds -gt 0) { $krS.CacheSeconds = $krV.CacheSeconds }
    }
    $script:KrOpenAt = [DateTime]::MinValue
    $script:KrStoppedAt = [DateTime]::MinValue
    if ($script:KrSessions.Contains($krId)) { $script:KrSessions.Remove($krId) }
    $script:KrSessions[$krId] = $krS
    if ($KrResume) { Add-KrEvent $krS 'resumed' ([ordered]@{}) }
    elseif ($krFor -ceq 'item') { Send-KrMessage $krS $krMay.send }
    else { Send-KrMessage $krS $krSay.Text $krSay.Blocks }
    return (New-KrAnswer 200 ([ordered]@{ id = $krId; kind = $krFor; project = $krName; ref = (Get-KrRef $krName); item = $krItem; sent = $(if ($null -ne $krMay) { $krMay.send } else { '' }) }))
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
    param($KrS, [string]$KrText, $KrBlocks = @())
    $krBlocks = @($KrBlocks)
    $krD = [ordered]@{ text = $KrText }
    $krContent = $KrText
    if ($krBlocks.Count -gt 0) {
        $krD['images'] = $krBlocks.Count
        $krContent = @($krBlocks) + @(if ($KrText.Trim() -ne '') { [ordered]@{ type = 'text'; text = $KrText } })
    }
    Add-KrEvent $KrS 'sent' $krD
    $KrS.Turn = $true
    $KrS.Run.Send([KeelJson]::Write([ordered]@{ type = 'user'; message = [ordered]@{ role = 'user'; content = $krContent } }))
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
            # Such a session makes a project; the menu is to have it without waiting for the next reading.
            if ($KrS.Kind -ceq 'new') { $script:KdListWanted = $true }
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
    if ($KrS.Kind -ceq 'new') { $script:KdListWanted = $true }
    $script:KrOpenAt = [DateTime]::MinValue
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
        [ordered]@{ id = $krS.Id; kind = $krS.Kind; project = $krS.Project; ref = (Get-KrRef $krS.Project); item = $krS.Item; status = (Get-KrStatus $krS); startedAt = $krS.Started; code = $krS.Code }
    })
}

# One session as JSON text: its status, and its events after a number, or all of them where the number
# is of another list of events than this one ('gen').
function Get-KrSessionJson {
    param($KrS, [int]$KrSince, [string]$KrGen)
    if ($KrGen -ne '' -and $KrGen -cne $KrS.Gen) { $KrSince = 0 }
    $krL = $(if ($KrS.Ended) { Get-KrListed $KrS.Id } else { $null })
    $krD = [ordered]@{
        id = $KrS.Id; kind = $KrS.Kind; project = $KrS.Project; ref = (Get-KrRef $KrS.Project); item = $KrS.Item; startedAt = $KrS.Started; status = (Get-KrStatus $KrS)
        mode = $KrS.Mode; model = $KrS.Model
        chosen = [ordered]@{ mode = $KrS.Chosen.Mode; model = $KrS.Chosen.Model; effort = $KrS.Chosen.Effort }
        servers = @($KrS.Servers); cost = $KrS.Cost; context = $KrS.Context; window = $KrS.Window; lastResponseAt = $KrS.LastResponse; cacheSeconds = $KrS.CacheSeconds
        waiting = @($KrS.Pending.Keys | ForEach-Object { [string]$_ })
        ended = $(if ($KrS.Ended) { [ordered]@{ code = $KrS.Code; asked = ($null -ne $KrS.EndAsked); stopped = $KrS.Stopped; error = $KrS.Error } } else { $null })
        ending = ($null -ne $KrS.EndAsked -and -not $KrS.Ended); last = $KrS.Events.Count; at = [DateTime]::UtcNow.ToString('o')
        gen = $KrS.Gen; said = ''; reopen = $(if ($null -ne $krL) { $krL.Reopen } else { $null })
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
    '/api/choices' = 4096; '/api/session/start' = 4096; '/api/session/resume' = 4096; '/api/session/read' = 4096; '/api/session/stopped' = 4096
    # Names of projects, of any length a name has.
    '/api/projects' = 65536
    # A message's images as base64, its text, and what stands around them.
    '/api/session/reply' = 29360128; '/api/session/start-text' = 29360128; '/api/session/answer' = 262144; '/api/session/interrupt' = 4096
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
    elseif ($KrPath -ceq '/api/session/start') { $krR = Invoke-KrStart $krBody 'item' }
    elseif ($KrPath -ceq '/api/session/start-text') { $krR = Invoke-KrStart $krBody 'text' }
    elseif ($KrPath -ceq '/api/session/resume') { $krR = Invoke-KrStart $krBody 'resume' }
    elseif ($KrPath -ceq '/api/projects') { $krR = Invoke-KrProjects $krBody }
    else {
        $krId = Get-KrText $krBody 'id'
        $krS = $(if ($krId -ne '' -and $script:KrSessions.Contains($krId)) { $script:KrSessions[$krId] } else { $null })
        if ($KrPath -ceq '/api/session/read' -or $KrPath -ceq '/api/session/stopped') {
            $krSince = [int][Math]::Min(2147483647, (Get-KrNumber $krBody 'since'))
            $krL = $(if ($null -eq $krS -or $KrPath -ceq '/api/session/stopped') { Get-KrListed $krId } else { $null })
            if ($null -eq $krS -and $null -eq $krL) { $krR = New-KrRefusal 404 'no-session' 'this dashboard started no such session' }
            elseif ($KrPath -ceq '/api/session/stopped') {
                if ($null -eq $krL -or ($null -ne $krS -and -not $krS.Ended)) { $krR = New-KrRefusal 409 'not-stopped' 'that session runs here' }
                else {
                    $krR = New-KrAnswer 200 ([ordered]@{ id = $krId; state = $(if ($null -ne $krL.V) { $krL.V.State } else { 'gone' }); said = $krL.Said; reopen = $krL.Reopen
                        read = [ordered]@{ opens = $(if ($null -ne $krL.T) { $krL.T.Opens } else { 0 }); bytes = $(if ($null -ne $krL.T) { $krL.T.Bytes } else { 0 }) } })
                }
            }
            else {
                Send-KdJson $KrCtx 200 $(if ($null -ne $krS) { Get-KrSessionJson $krS $krSince (Get-KrText $krBody 'gen') } else { Get-KrStoppedJson $krL $krSince (Get-KrText $krBody 'gen') })
                return
            }
        }
        elseif ($null -eq $krS) { $krR = New-KrRefusal 404 'no-session' 'this dashboard runs no such session' }
        elseif ($krS.Ended -or $null -ne $krS.EndAsked) { $krR = New-KrRefusal 409 'ended' 'that session has ended' }
        elseif ($KrPath -ceq '/api/session/reply') {
            $krSay = Read-KrMessage $krBody 'the reply' $false
            if ($null -ne $krSay.No) { $krR = $krSay.No }
            else { Send-KrMessage $krS $krSay.Text $krSay.Blocks; $krR = New-KrAnswer 200 ([ordered]@{ ok = $true }) }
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
