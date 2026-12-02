# W96.1 investigation

Facts the plan needs that grounding did not settle, each with what decided it.

1. **What `gh run list` can return.** `gh run list --help` (gh 2.98.0) lists `-c, --commit SHA`,
   `-w, --workflow`, `-L, --limit` (default 20), `--json` with the fields `attempt, conclusion,
   createdAt, databaseId, displayTitle, event, headBranch, headSha, name, number, startedAt, status,
   updatedAt, url, workflowDatabaseId, workflowName`. The release read asks for `databaseId, status,
   conclusion, headSha, createdAt, event, url`: all ASCII values, so the console code page cannot
   mangle them (`displayTitle`, a commit subject, is not asked for). It takes the run with the
   greatest `createdAt` itself rather than trusting the list's order; ISO 8601 strings and
   `DateTime` values both sort correctly, and Windows PowerShell 5.1's `ConvertFrom-Json` leaves
   them as strings.
2. **Where `gh` finds the repo.** `gh` reads the repo from the current directory's git remotes;
   `keel-release.ps1` already runs `Set-Location -LiteralPath $top` before step 2, so a `gh` call
   after step 4 asks about `origin`'s repo. In C6's scratch clone `origin` is a local bare repo, which
   real `gh` cannot resolve; the fake `gh` answers instead, as the check says.
3. **A fake `gh` on `PATH`.** `scripts/test-items.ps1` lines 360 and 643-650 write a `gh.cmd` into a
   folder put first on `PATH`, and its harness row asserts a child resolves `gh` to it. So PowerShell's
   `& gh` resolves to a `gh.cmd` placed first on `PATH`; a missing `gh` raises
   `CommandNotFoundException`, which the read must catch and refuse at 6.
4. **Which shell on the runner.** `shell: powershell` is Windows PowerShell 5.1 on a Windows runner.
   `CONTRIBUTING.md` "Pushing" records that a 5.1 child inheriting PowerShell 7's `PSModulePath` lacks
   some cmdlets; running `powershell.exe` from a `pwsh` step would hand every child 7's module path.
   So the step uses `shell: powershell` and runs the checker as a child `powershell.exe -NoProfile`,
   the same way the hooks do. (Whether the suites pass there is W96.2's.)
5. **Reading `paths-ignore` without a YAML parser.** Windows PowerShell 5.1 has none. The section
   reads the file's lines: exactly one line may match `^\s*paths-ignore:`; its items are either a flow
   list on that line (`[a, b]`) or the following lines of the form `- item` indented deeper than the
   key, ending at the first line that is neither such an item, blank nor a comment. Surrounding
   single or double quotes are stripped. Zero or two `paths-ignore` keys, or a key with no item, is a
   `Problem` naming what was read, never a pass. The comparison is ordinal set equality against the
   expected list, reporting each missing and each extra entry, and a duplicate entry. This reader's
   limits (anchors, multi-line flow lists, a `paths-ignore` under a trigger other than `push`) are
   stated in the section's comment; the workflow file is one the repo writes, so a form the reader
   cannot read refuses rather than passes.
6. **No suite runs the new section.** Every suite that copies the checker calls it with an *Only
   switch (test-history-ids.ps1:126 `-HistoryOnly`, test-private-names.ps1:128 `$PnOnly`,
   test-signal-judgement.ps1 `-PrivateNamesOnly`), and those modes exit through `Write-Verdict` at
   lines 860-873. A section placed after section 1 therefore runs only at the gates and by hand, and
   its absence of a workflow file in a suite's scratch repo cannot fail a suite.
7. **The skip line's place.** A single `Ran` line printed when `$PushGate` is set and `$Strict` is
   not, placed after section 26, names the twelve suites as not run and points at
   `.github/workflows/suites.yml`. Passing both switches runs everything, `-Strict` winning.

Positive control: the absence claim in item 6 (no suite runs the checker without an *Only switch) was
read from `grep -n 'check-suite-docs' scripts/test-*.ps1`, which printed the three copy sites and 12
further mention lines, so the instrument finds the invocations; the invocation line at each copy site
was then read and each names an *Only switch. Had a suite run the copy bare, its invocation line
would have been among those printed and read. For item 3, the control is test-items.ps1's own harness
row `HARNESS-fake-gh-first-on-path`, which fails when a child does not resolve `gh` to the fake.
