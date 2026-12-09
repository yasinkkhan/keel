<#
    keel-plugins-gate.ps1 - repo-local gate on plugins/**, in two hook events.

    Charter P14: this is a REPO-LOCAL hook, wired from .claude/settings.json, because
    it enforces a rule about THIS repo. It is not a plugin hook and must never become
    one - plugin hooks spawn a process in every session everywhere.

    What it does:
      * PostToolUse, Read tool: a Read whose RESULT carried the whole of this repo's
        DESIGN-CHARTER.md drops a per-session marker. Nothing else arms the gate.
      * Every other payload (PreToolUse, or no hook_event_name, or any other value):
        a change under plugins/** that the write scan recognises is BLOCKED unless
        that marker exists. The scan is a pattern match over the command text, not a
        parser, so it misses some writes; the gaps known so far are listed beside
        $WriteIntoPlugins, and that list is not complete.

    ONE SCRIPT, TWO EVENTS. .claude/settings.json runs this file under PostToolUse on
    matcher Read, and under PreToolUse on the tools whose writes it scans (Edit, Write,
    MultiEdit, NotebookEdit, Bash, PowerShell). One file is the one
    authority for what "read the charter" means. check-suite-docs.ps1 section 8 asserts
    both wirings, because a half whose event is not wired is unreachable code and the
    two can drift apart silently.

    WHY THE ARMING IS IN PostToolUse. Measured with logging hooks in a live session: a
    whole Read of the charter reaches PostToolUse with tool_response.file carrying
    filePath, startLine, numLines and totalLines; a Read with a limit of 5 reports
    numLines 5 below totalLines; and a Read the harness refuses - over its size limit
    (a 563364-byte file), or refused for want of permission - reaches PreToolUse and
    never PostToolUse. Arming in
    PreToolUse counted a Read before anyone knew it would happen, so a refused Read
    armed the gate. Arming on the result counts only a read whose whole content came
    back.

    THE RESULT DECIDES, NOT THE ARGUMENTS. tool_input's limit and offset are not read. A
    Read whose limit or offset still returned every line (measured live: limit 2000,
    and offset 1, on the 714-line charter, each returned startLine 1 and numLines 714
    of 714) carried the whole file and arms the gate; one that returned fewer lines
    does not, whatever it asked for.

    WHY NO SHELL COMMAND ARMS IT. A shell tool hands the session its output only up to a
    limit (measured: a cat of the charter reached the session cut at 30000 characters,
    the rest saved to a file), and nothing in the payload tells this gate how much of
    it the session saw. A gate that counted `cat DESIGN-CHARTER.md` would count a read
    the session never had in full. Reading the charter is the Read tool's job here.

    WHAT IS COMPARED, AND HOW STRICTLY:
      * the event: the string 'PostToolUse', case-sensitive. An array, another case, a
        missing field or any other value is the refusing path, so an unlabelled write
        is scanned and refused rather than waved through;
      * the tool: 'Read', case-sensitive;
      * the path: tool_response.file.filePath must be ROOTED (a drive letter AND a
        separator, or a UNC start - IsPathRooted calls a bare 'C:' rooted, which then
        resolves against this process) and resolve to this gate's own charter. A
        relative path, another folder's charter or OLD-DESIGN-CHARTER.md does not arm;
      * the extent: startLine 1, and numLines equal to totalLines, each an integer
        (Int32 or Int64 as ConvertFrom-Json reads a JSON number). A string, a decimal,
        a missing key or a missing tool_response arms nothing.
    A payload that misses any of these arms nothing, the safe direction: until one
    whole Read arms the gate, the writes it recognises stay refused.

    The refusing half accepts a file-path tool OR a shell command (Bash / PowerShell),
    because a session writes files both ways. A file-path tool's target is read from
    tool_input.file_path, or, when that is absent, from tool_input.notebook_path, which
    is where NotebookEdit names its file. `sed -i` on a file under plugins/ must be
    blocked; a block that tests the tool NAME against Edit/Write/MultiEdit lets every
    shell write through, because Bash is not on that list.

    A PostToolUse payload never refuses: the tool has already run, so exit 2 there would
    stop nothing. One call can no longer arm the gate and write through it, because the
    arming and the refusal happen in different events.

    Fails OPEN on any parse problem: a broken gate must not brick the session.

    Windows PowerShell 5.1 compatible. ASCII only.
    PreToolUse contract: exit 2 blocks the call and feeds stderr back to Claude.
    PostToolUse: always exit 0.
#>

$ErrorActionPreference = 'SilentlyContinue'

try {
    $raw = [Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($raw)) { exit 0 }
    $hook = $raw | ConvertFrom-Json
} catch { exit 0 }

# An empty or whitespace payload parses to $null WITHOUT throwing, so the catch above
# is not enough and the crash would land later, on the first property access.
if ($null -eq $hook) { exit 0 }

# A write whose TARGET is under plugins/. Each pattern stops at a shell separator so
# one segment's verb cannot pair with another segment's path.
#
# This class deliberately does NOT exclude \r\n. A line break inside a command is
# usually a backslash continuation of the SAME command, and missing one of those would
# be a write into plugins/ that this gate waved through. The cost is that
# `rm -f /tmp/x` on one line and a mention of plugins/ on the next is blocked when it
# need not be. Over-blocking is recoverable in one read of the charter; under-blocking
# is the thing the gate exists to prevent.
#
# Known gaps, each a write this scan lets through, and not a complete list: a
# relative `plugins/x` file_path is not caught while `./plugins/x` is, the `ni` and
# `sc` aliases are absent, `mkdir -p plugins/new` is unblocked, and so are
# `dd of=plugins/x`, a `sed` or `perl` whose in-place flag is bundled, long, or suffixed
# with a letter, digit or underscore (`-ni`, `-pi`, `--in-place`, `-ibak`) and sits on a
# later line than the tool's name with no backslash continuation between, unless it is
# the very first thing on the next line (so: indented on the next line, two or more lines
# below, or after another word; a PowerShell backtick continuation counts as none, so a
# flag indented on the line after one passes too), `perl -Vpi`, and a flagless
# `sudo patch plugins/x` (Group 6 of the suite pins that last one as a deliberate
# release).
#
# WHY `patch` CARRIES A LOOKBEHIND AND THE OTHER VERBS DO NOT. As a bare alternative,
# `\b(...|patch)\b`, the \b-delimited word `patch` inside the FILENAME
# changes-keel.patch would satisfy the verb half. That filename is not incidental:
# keel-run-phase mandates changes-<repo>.patch as the implement-gate artifact for every
# agent phase with a declared repo, so the gate would manufacture its own trigger token
# and then refuse with a reason that was FALSE - sending the reader to the charter when
# nothing was being written at all.
#
# The repair is a SUBTRACTION, not a rewrite. `\bpatch\b` is kept exactly as it was and
# one thing is removed from it: a preceding dot. Nothing else about which strings match
# changes, so this cannot under-block relative to the bare form - by construction,
# rather than by anyone having enumerated the safe cases correctly.
#
# THE SHAPE MATTERS. Do not invert the test into a WHITELIST - for example
# `(?<![^\s|;&({/\\])patch\b`, requiring the preceding character to be whitespace, a
# separator, a bracket or a path separator. It reads as careful and can pass a matrix its
# author wrote, yet it leaks on 7 of the 20 characters that can precede a command:
#     bash -c "patch -p1 plugins/x"        sh -c 'patch -p1 plugins/x'
#     "patch" -p1 plugins/x                echo `patch -p1 plugins/x`
# and `=`, `,`, `:` and `-` leak too. On a gate whose failure directions are
# asymmetric, every character forgotten from a whitelist is a hole, and the author of
# the whitelist is the last person who will think of the character they forgot. Do not
# re-invert this.
#
# The git half needs whitespace after `git` and before its verb, so it does not match
# `git` inside a longer word (`my-git-checkout`, `a.gitcheckout`). It does match `git`
# ending a name when whitespace and a guarded verb follow, so `ls repo.git checkout
# plugins/x` is refused, as the original git alternatives refused it too. It allows git's
# options between `git` and the verb, as described with the added patterns below. Group 6
# of test-plugins-gate.ps1 pins the patch rules, including one control per preceding
# character, and Group 10 pins the git half.
#
# THE BARE WORD IS ALSO NARROWED, by the noun rule below, which changes only that
# alternative; the character class stays as it was. The (?<!\.) lookbehind stops the
# artifact FILENAME. It
# does nothing about the same word as an ordinary English NOUN, and since every
# keel-state.ps1 call here names the guarded directory on its own line, any command
# mentioning a diff in prose would be refused for a reason that was false.
#
# The rule is what PRECEDES the word: prose is a word character followed by whitespace,
# and not one of the twenty preceding characters Group 6 enumerates is. That is a
# BLACKLIST of context, not the whitelist this comment forbids above - which is why it
# keeps all twenty controls blocking where the obvious "anchor it after ; & | or a
# newline" repair releases fourteen of them. Do not reach for that repair.
#
# The second limb keys on what FOLLOWS, and exists because the first alone releases a
# real invocation whose first token trails an ordinary word - sudo, env, xargs, time.
# A flag or an input redirect after the word means a command whatever preceded it.
# Three controls in Group 6 pin this limb; a repair that drops it must fail them.
#
# THE TWO ADDED sed AND perl PATTERNS sit beside the original ones, which stay exactly
# as they were, so no sed or perl command refused before is released. The added sed
# pattern refuses a cluster of the short flags b n r s u z E ending in a lower-case i,
# with any suffix (-ibak, -Ei, -ni, -nri), and --in-place or any prefix of it down to
# --i. Those seven letters are GNU sed's short options that take no argument; -e, -f and
# -l take one. The added perl pattern refuses a cluster of the switches a c f g h l n p
# s S t T u U v w W X and the digits, ending in a lower-case i (-pi, -pi.bak, -spi,
# -api, -0777 -pi). Those are perl's switches that take no argument or only attached
# digits; the ones that take an argument or other attached text are left out (-e -E -F
# -I -m -M -d -D -x -V), so `perl -Ilib -ne` stays a read, and so is -C, whose own letter
# list includes i. Any letter outside these two lists is not in either pattern. The flags
# are matched case-sensitively, with (?-i:...), because every pattern here is applied
# with case-insensitive -match, and restricted to argument-free flags because a looser
# class read `-File` and `-NoProfile` as sed flags.
#
# Unlike the original patterns, the span between the tool's name and the flag in the added
# ones does not cross a line break unless a backslash continues the line: a later line of
# one command often holds an unrelated `grep -iE`, `grep -in` or `$x -is [string]`, and a
# cluster pattern that crossed the break refused those. What the flag must follow is a
# line break (LF or CRLF) or other whitespace, so a flag that is the very first thing on
# the next line is matched; one indented on the next line is not. That is deliberate: it
# is how `sed \` followed by `-ibak ...` unindented on the next line is caught, with either
# line ending. Its cost is that a flag starting the line after a sed or perl read, as its
# own command, is refused too. The original patterns keep crossing every break, so `grep -i` on
# a later line is refused exactly as before and no more. A second cost: a `-i<suffix>`
# cluster inside a sed script's own text on the sed line (`sed -n 's/x -in y//p'
# plugins/a`) is refused. A third: the name is matched as a word anywhere, quoted or not,
# so `sed` or `perl` as any word before an operator or flag such as `-in`, `-is` or
# `-ilike` on the same line is read as the tool and its flag (`if ('sed' -in $list) {
# Get-Content plugins/a }` is refused). Group 10 of the suite pins the three costs.
#
# In the git half, the global options listed as taking a separate argument (-C, -c,
# --git-dir, --work-tree, --namespace, --config-env, --attr-source, and --super-prefix,
# which older git versions accept and newer ones reject) consume the token after them,
# and only they do: written alone they are excluded from the one-token option
# alternative, and any other option, such as --no-pager or --git-dir=x, is one token. An
# argument starting with a hyphen is not taken, so then the git half does not match at
# all: `git -C -x checkout plugins/x` passes, as the original git alternatives let it
# pass. So the verb is the first token that is neither an option nor
# such an argument: `git --no-pager log -S checkout`, `git -C checkout diff` and `git -c
# checkout.defaultRemote=x log` stay reads. The verb ends at a word boundary, as in the
# original git alternatives, so with no option before the verb the git half is the
# original one and refuses every command it refused, `git checkout-index` and
# `git checkout.sh` among them. Do not end the verb at whitespace instead: that releases
# `git checkout-index`, which writes.
$WriteIntoPlugins = @(
    '>>?\s*[''"]?[^\s''"|;&]*plugins[\\/]',
    '\bsed\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]',
    '\bsed\b(?:[^|;&\r\n]|\\\r?\n)*?(?:\r?\n|\s)(?-i:-[bnrsuzE]*i|--i(?:n(?:-(?:p(?:l(?:a(?:c(?:e)?)?)?)?)?)?)?(?![\w-]))[^|;&]*?plugins[\\/]',
    '\bperl\b[^|;&]*?\s-i\b[^|;&]*?plugins[\\/]',
    '\bperl\b(?:[^|;&\r\n]|\\\r?\n)*?(?:\r?\n|\s)-(?-i:[acfghlnpsStTuUvwWX0-9]*i)[^|;&]*?plugins[\\/]',
    '\b(cp|mv|rm|tee|install|touch|truncate|ln)\b[^|;&]*?plugins[\\/]',
    '\b(Set-Content|Add-Content|Out-File|New-Item|Remove-Item|Copy-Item|Move-Item|Clear-Content|Rename-Item)\b[^|;&]*?plugins[\\/]',
    '(?:\bgit(?:\s+(?:-[Cc]|--(?:git-dir|work-tree|namespace|config-env|super-prefix|attr-source))\s+(?:"[^"]*"|''[^'']*''|[^\s"''|;&-][^\s|;&]*)|\s+-(?!(?:[Cc]|-(?:git-dir|work-tree|namespace|config-env|super-prefix|attr-source))(?=[\s|;&]|$))[^\s|;&]+)*\s+(?:apply|checkout|restore)\b|(?<!\.)(?:(?<!\w[ \t]+)\bpatch\b|\bpatch\b(?=[ \t]+(?:-+\w|<))))[^|;&]*?plugins[\\/]'
)

try {
    $toolName = ''
    if ($hook.PSObject.Properties['tool_name']) { $toolName = [string]$hook.tool_name }

    # The event, as a string and case-sensitively. Anything that is not exactly the
    # string 'PostToolUse' takes the refusing path below.
    $isPostToolUse = $false
    if ($hook.PSObject.Properties['hook_event_name'] -and
        $hook.hook_event_name -is [string] -and
        $hook.hook_event_name -ceq 'PostToolUse') { $isPostToolUse = $true }

    $sessionId = 'nosession'
    if ($hook.PSObject.Properties['session_id']) { $sessionId = [string]$hook.session_id }
    $sessionId = ($sessionId -replace '[^A-Za-z0-9_-]', '')
    if ([string]::IsNullOrWhiteSpace($sessionId)) { $sessionId = 'nosession' }

    $markerDir = Join-Path (Join-Path $env:USERPROFILE '.keel') 'markers'
    $marker    = Join-Path $markerDir "charter-$sessionId.marker"

    # This gate's own charter, for the arming test and for the refusal, which must name
    # it in full because a bare file name means nothing from another folder. The gate
    # lives at <repo>\scripts\keel-plugins-gate.ps1, so the parent of $PSScriptRoot is
    # the repo root: no env var and no hardcoded path, so a second clone resolves its
    # own charter. If this fails, nothing can arm and the refusal falls back to the
    # bare name.
    $ownCharter   = ''
    $charterShown = 'DESIGN-CHARTER.md'
    try {
        $ownCharter   = [System.IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $PSScriptRoot) 'DESIGN-CHARTER.md'))
        $charterShown = $ownCharter
    } catch { $ownCharter = '' }

    # --- PostToolUse: arm on a whole Read of this charter, and never refuse.
    if ($isPostToolUse) {
        # Its own try/catch: whatever a malformed payload throws here, the answer is
        # "did not arm", and a PostToolUse payload exits 0 either way.
        try {
            $readsCharter = $false
            if ($toolName -ceq 'Read' -and
                -not [string]::IsNullOrWhiteSpace($ownCharter) -and
                $hook.PSObject.Properties['tool_response'] -and
                $null -ne $hook.tool_response -and
                $hook.tool_response.PSObject.Properties['file'] -and
                $null -ne $hook.tool_response.file) {

                $file = $hook.tool_response.file
                $readPath = $null; $startLine = $null; $numLines = $null; $totalLines = $null
                if ($file.PSObject.Properties['filePath'])   { $readPath   = $file.filePath }
                if ($file.PSObject.Properties['startLine'])  { $startLine  = $file.startLine }
                if ($file.PSObject.Properties['numLines'])   { $numLines   = $file.numLines }
                if ($file.PSObject.Properties['totalLines']) { $totalLines = $file.totalLines }

                $wholeNumbers = $true
                foreach ($n in @($startLine, $numLines, $totalLines)) {
                    if (-not ($n -is [int] -or $n -is [long])) { $wholeNumbers = $false }
                }

                if ($wholeNumbers -and
                    $startLine -eq 1 -and
                    $numLines -eq $totalLines -and
                    $readPath -is [string] -and
                    $readPath -match '^([A-Za-z]:[\\/]|[\\/][\\/])') {
                    $candidatePath = [System.IO.Path]::GetFullPath($readPath)
                    if ([string]::Equals($candidatePath, $ownCharter, [System.StringComparison]::OrdinalIgnoreCase)) {
                        $readsCharter = $true
                    }
                }
            }
            if ($readsCharter) {
                if (-not (Test-Path -LiteralPath $markerDir)) { New-Item -ItemType Directory -Path $markerDir -Force | Out-Null }
                Set-Content -LiteralPath $marker -Value ((Get-Date).ToString('s')) -Encoding ASCII
            }
        } catch { }
        exit 0
    }

    # --- Every other payload: does this call change something under plugins/ ?
    $filePath    = ''
    $commandText = ''
    if ($hook.PSObject.Properties['tool_input']) {
        # Index the property collection rather than reading .Name off it: under
        # Set-StrictMode an object with no properties throws.
        if ($hook.tool_input.PSObject.Properties['file_path']) { $filePath    = [string]$hook.tool_input.file_path }
        if ($hook.tool_input.PSObject.Properties['command'])   { $commandText = [string]$hook.tool_input.command }
        # NotebookEdit names its target in notebook_path, never file_path (measured with a
        # live NotebookEdit into plugins/, which passed a gate reading file_path alone).
        if ([string]::IsNullOrWhiteSpace($filePath) -and
            $hook.tool_input.PSObject.Properties['notebook_path']) { $filePath = [string]$hook.tool_input.notebook_path }
    }
    if ([string]::IsNullOrWhiteSpace($filePath) -and [string]::IsNullOrWhiteSpace($commandText)) { exit 0 }

    $touchesPlugins = $false
    $howDetected    = ''

    if (@('Edit', 'Write', 'MultiEdit', 'NotebookEdit') -contains $toolName) {
        if (($filePath -replace '/', '\') -match '\\plugins\\') {
            $touchesPlugins = $true
            $howDetected    = "$toolName on $filePath"
        }
    }

    if (-not $touchesPlugins -and -not [string]::IsNullOrWhiteSpace($commandText)) {
        foreach ($pattern in $WriteIntoPlugins) {
            if ($commandText -match $pattern) {
                $touchesPlugins = $true
                $howDetected    = "a shell command that writes under plugins/"
                break
            }
        }
    }

    if ($touchesPlugins) {
        if (Test-Path -LiteralPath $marker) { exit 0 }

        [Console]::Error.WriteLine(@"
BLOCKED by keel's repo-local charter gate.

You are about to change plugins/** without having read DESIGN-CHARTER.md in this
session. Read it in full first - not summarised, not recalled from a previous
session. It is what stops plausible-but-wrong changes, and it only works before
the change is designed.

  Detected: $howDetected

  Read: $charterShown

If nothing in that command actually writes under plugins/ - the text is only QUOTED,
as in a keel-state.ps1 note whose -Detail repeats a write command - this refusal is
still deliberate, and rewording the note to get past it is the wrong answer, because
that edits the project's own evidence. Take this route instead:

  1. Write the prose to a file with the Write tool. A shell redirect cannot create
     that file: the printf or echo carrying the same text is refused here too.
  2. Pass the file in by command substitution: -Detail "`$(cat <file>)".

Through this hook the route delivers the file verbatim, backticks and both quote
characters included, at exit 0. The one byte it loses is the trailing newline,
which command substitution strips.

Only a whole Read of that path arms the gate: the Read tool, from any folder,
counted when its result comes back holding every line of the file. A Read that
returned only part of it, or a Read the harness refused, does not count.

No shell command arms it, however it reads the file:
not head, tail, sed, more, gc or a grep, and not a command that prints the whole
file either, since a shell tool can hand the session less output than the
command printed and this gate cannot see how much arrived.

Then answer the questions at the end of it in writing, and make the change.
"@)
        exit 2
    }

    exit 0
}
catch { exit 0 }
