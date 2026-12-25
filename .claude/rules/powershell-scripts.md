---
paths:
  - "**/*.ps1"
---

# PowerShell script rules

For every `.ps1`: keel's scripts run under Windows PowerShell 5.1 (`powershell.exe -NoProfile`) and
are ASCII-only. Each rule below is a mistake that produced a wrong answer without raising. This file
loads when a session reads or writes a `.ps1` here; for a `.ps1` outside this repo,
`scripts/keel-script-rules.ps1` hands it to the session once per agent. A rule marked **Hook** is also
added to the session's context by `scripts/keel-rule-hints.ps1`, by the function named, when a write
adds the pattern; that hook never refuses.

## Refusals and exit codes

- Under `$ErrorActionPreference = 'Stop'`, `Write-Error` throws before `exit`, so every refusal exits
  1; write the message to `[Console]::Error`, then `exit` with its code. Example: a script whose
  refusals used `Write-Error` exited 1 for each, so its exit-code contract never worked.

## Names

- Variable names ignore case, and a parameter's type constraint follows the name, so a local spelt like
  a parameter in another case is that parameter; rename the local. Example: a local holding an object,
  named like a string parameter, became a string and lost every property. **Check:** in this
  repository only, `scripts/check-suite-docs.ps1` section 6 sets aside the records paths and
  passes over hidden files and folders, and in every other `.ps1` it refuses a script git tracks
  that does not parse (an untracked one is skipped, and none is refused when git cannot list what it
  tracks) and, in a script that parses, a line that starts with a plain assignment, `$name =`,
  whatever follows the `=` other than a second `=`, to a local named like a parameter of the
  script's top-level `param(` block; it does not see typed, compound, scope-qualified (`$script:`),
  braced (`${name}`), multiple (`$a, $name =`) or `foreach` assignments, an assignment after the
  start of a line, or function parameters.
- Two locals differing only in case are one variable too, and the parameter check does not see it;
  before adding a variable, search the script for its name without regard to case. Example: a new
  pattern variable named like a boolean three lines below was overwritten before its first use, and the
  gate it served could never arm.
- A built-in alias beats a function of the same name, so the helper never runs; check a name with
  `Get-Alias <name>` before using it, and choose names no alias holds. Example: a helper named like an
  alias of a file-writing command wrote its arguments into new files and returned nothing.
  **Hook:** `Test-FunctionNamedLikeAlias`.

## Collections and return values

- Assert a match or an absence against a joined string, never a collection: `-notmatch` and `-like` on
  a collection filter it instead of testing it. Example: an absence assertion written the obvious way
  returned true with the forbidden character present.
- Hashtable keys and `Sort-Object -Unique` ignore case, so two paths differing only in case fold into
  one; where case matters, compare with `-ceq` or a case-sensitive dictionary.
- Under `Set-StrictMode`, `$obj.PSObject.Properties.Name` throws when the object has no properties;
  index the collection instead: `$obj.PSObject.Properties[$name]`. Example: an empty gates object
  crashed the first read of its property names.
- A function returns everything it emits, so one that prints and also returns a value hands its caller
  an array; set a script-scope flag instead, or return without printing. Example: a checker that
  printed a message and returned false gave back a two-element array, which is true, and reported
  drift that did not exist. **Hook:** `Test-ReturnAndOutput`.
- A one-element array unrolls through `return`, so `.Count` on the result throws under strict mode;
  re-wrap at the call site: `@(Get-Nodes $state)`. Example: a `Where-Object` result holding one element
  came back as a scalar and the next `.Count` threw. **Hook:** `Test-CountUnwrapped`.
- Use one remedy, not both: `return ,$x` and an `@()` call site together nest the array, and `@()` does
  not flatten it. Where call sites re-wrap, `return $x` plainly. Example: a helper returning `,@(...)`
  to a caller wrapping in `@()` printed `System.Object[]` and still counted 1.
  **Hook:** `Test-ReturnCommaRewrapped`.
- An `if`, `switch` or pipeline assigned to a variable unrolls what it yields as `return` does: an
  empty array assigns `$null`, and one element assigns that element, so `.Count` throws under strict
  mode either way; wrap the whole expression, `$x = @(if (...) { ... } else { ... })`. Example: a
  suite row assigned an `if` that yielded an empty array, and the next `.Count` stopped the suite at
  exit 6 after 246 cases.
- A project's `state.json`, under the user's home, holds `phases` and `nodes` as JSON arrays; index
  them with `Where-Object { $_.id -eq $id }`, since `.PSObject.Properties` on an array finds nothing and raises
  nothing.
- In an array literal the comma binds tighter than `+`; parenthesise every sum, and have a driver
  refuse entries with the wrong element count. Example: a probe's sample array split one quoted string
  and its concatenated tail into two elements. **Hook:** `Test-ArrayLiteralPlus`.

## Reading files and text

- Test whether a path is inside a folder by comparing resolved full paths with a trailing separator,
  never by string prefix: `-like "$Root*"` also matches a sibling folder whose name starts the same.
  Example: a hook meant for one repository also spoke in a sibling folder whose name began with the
  repository's name.
- In a double-quoted string or here-string the backtick is the escape character, so markdown backticks
  in it are consumed and can turn the next letter into a control character. Example: a refusal message
  lost every backtick, and one of them turned the letter after it into a tab.
- An empty file parses to `$null` without throwing; null-check after every `ConvertFrom-Json`.
  Example: a manifest truncated by a scripted edit parsed silently and crashed on the first property
  read.
- Under `(?m)` the .NET `$` anchors before the `\n` with the `\r` unconsumed, so `[ \t]*$` never
  matches a CRLF line; use `[ \t\r]*$`. Example: a parser of a CRLF file matched nothing and reported
  nothing.
- A Windows path in a JSON string needs doubled backslashes; a single one is an escape
  `ConvertFrom-Json` rejects.

## Native commands

- `2>&1` turns blank stderr lines into error records whose `ToString()` reads
  `System.Management.Automation.RemoteException`; convert with `$_.Exception.Message`.
- Native tools write success messages to stderr, and `2>&1` under `Stop` turns them into terminating
  errors; call `gh` and `git` through `Invoke-Native`, or set `Continue` around the call, and let the
  exit code decide. Example: a `gh` call closed the issue and exited 0, yet raised an error, so the
  script's own success line never ran. **Hook:** `Test-MergeUnderStop`.
- A child `powershell.exe` started with `-EncodedCommand` writes progress records and uncaught errors
  to a redirected error stream as XML, so its first line reads `#< CLIXML` and not the message;
  `-OutputFormat Text` does not stop it, and `-File` or `-Command` does not do it. Start the child with
  `-File`, or take the text out of the XML. Example: a server printed `#< CLIXML` as the reason a child
  failed.
- Windows PowerShell decodes a native command's output with `[Console]::OutputEncoding`, code page 437
  here, so non-ASCII text is mangled and storing it writes the mangling down; set UTF-8 around the
  call, once, in `Invoke-Native`, and never remove it or copy it to a call site. Example: an issue
  title's dash was stored as three wrong characters and displayed perfectly on the machine that stored
  it.
- Check stored text by its bytes, not by how it displays: the console that mangled it can reverse the
  mangling on display.
- Text piped into a native command is encoded by `$OutputEncoding`, ASCII here; save, set and restore
  `$global:OutputEncoding`, since assigning it inside a function makes a local the pipe ignores.
  Example: a function set the encoding to UTF-8, and git still received a question mark for an
  accented letter.
- The pipe's writer follows `[Console]::InputEncoding`, which at code page 65001 puts a byte-order mark
  before the first line; set it to UTF-8 without one around the call. A test from one shell says
  nothing about another. Example: one phase failed or passed depending on which tool started the shell.

## Calling PowerShell from another shell

- A child process gets `ProgramFiles` from the system whatever its parent sets; to test a missing
  program, set it inside the process that runs the script.
- In a double-quoted bash string a backslash before `$` escapes it, so a Windows path ending in `\$p`
  never expands; build paths for bash with forward slashes. Example: a loop over every project got "no
  project resolved" for each, and the absence read as a finding.
- `powershell.exe -File` does not bind a comma-separated string to a `[string[]]` parameter; pass one
  value per invocation. An exit code outside what a script can return means it never started.
  Example: every probe row returned -196608, a value no script emits, which read as a refusal.
- `cmd` expands `%ERRORLEVEL%` when it parses the line, before anything on it runs; use `cmd /v:on`
  and `!ERRORLEVEL!`. Example: a fixture printed exit 0 beside refusal messages on every row.
- A child `powershell.exe` analyses every module again when it starts unless the module analysis
  cache it reads was saved whole, and a child that exits soon after its lookups saves none or only
  part of it. On GitHub's runner, which lists 264 modules, that is about 24 seconds a start. Where
  `PSModuleAnalysisCachePath` points at a fresh file, have one child look up a missing command and
  wait 15 seconds before any other starts. Example: eleven suites pointed the cache into their
  scratch roots, every child start then cost about 24 seconds on the runner, and the suites' run,
  which had taken 39 to 63 minutes, was cancelled at 150.
