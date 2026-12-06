# W99.3 - investigation

All reads on the working tree at `a29eddb` (W99.2's delivery commit, pushed: `git ls-remote origin
refs/heads/main` printed `a29eddb753c7...`), before any edit. The wrapper is
`plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`, 10270 lines.

## 1. The new names are free

`grep -n -i "reopen\|\$stConcluded\|SpPatchRule"` over the wrapper printed nothing. Positive
control: the same command form found `[switch]$Express` and `[switch]$Json` when run as
`grep -n "Reopen\|\[switch\]"`, which printed the switch lines 113-143.

## 2. How `status` builds `next:`, `OVERDUE:` and `CHASE:`

Read from the `'status' {` arm. `next:` is one `if / elseif` chain: its first branch is the
ordered walk (`$stOrdered -and $null -ne $stWalk.Next -and $stWalk.Next.Kind -ne 'phase'`, a
derived item such as `plan W<n>` or `close W<n>`), then the walk's empty cases, then a run-order
clash after a merge, then the runnable phase (which prints `brief:`, `questions:` and `friction:`
beneath it, or the ambiguity warning), then the unordered empty cases. One empty branch ahead of
the chain silences every `next:` line in both kinds of project; the walk itself and
`Write-OrderWarnings` run before the chain and still print their warnings. `others:` and
`unowned:` follow in one `if ($stMine)` block. `OVERDUE:` and `CHASE:` are computed later, from
`$phases` alone, the same in an ordered and an unordered project. The early exit for a project with
no phases (`No phases declared yet.`) comes after the first line, so a `CONCLUDED` line printed
right after the first line reaches it too.

## 3. `list` reads a shared project's status from a frozen snapshot

`Read-KnownProject` returns, for a project that shares its progress, the newest
`state.json.shared-*` that `share-progress` left under the home; nothing writes that file after the
export. So `list` cannot see a conclusion recorded in `progress/project.json` unless it reads that
file at the row's `root`. The shared row prints the root already, so the read is beside it.
Positive control: the per-machine branch reads `state.json` itself (`Read-Json $kpSp`), which a
`conclude-project` writes.

## 4. `gen-suite-docs.ps1` names no verb

`grep -o -iE "verb|init-project|set-goal-status|keel-state" scripts/gen-suite-docs.ps1` printed
nothing. Positive control: `grep -o -i "skill"` over the same file counted 24. So the inventories
change only if the drift check says so.

## 5. `git check-attr` and the stored bytes, measured in a scratch repo

A scratch repo with `core.autocrlf true` set locally, the probe path
`progress/phases/W1.1/artifacts/changes-repo.patch` holding 3 CRLF lines:

- no `.gitattributes`: `text: unspecified`;
- `* text=auto`: `text: auto`;
- `* text=auto` then `progress/**/*.patch -text`: `text: unset` for the probe, `text: unset` for
  `progress/x.patch`, `text: auto` for `other/changes.patch` (the rule reaches only `progress/`);
- committed under the rule: 3 CR LF pairs stored (`git cat-file -p HEAD:<path> | xxd -p`), 3 in
  the file.

Broken-case control, a second scratch repo, `core.autocrlf true`, no `.gitattributes`: the same
patch stored 0 CR LF pairs. So the CRLF row of W99.3-C3 can fail where autocrlf is on, and the
suite must set `core.autocrlf true` in its fixture: its `New-Repo` sets it `false`, and
`GIT_CONFIG_NOSYSTEM` hides the system config that sets it `true` on this machine
(`git config --show-origin core.autocrlf` printed `file:C:/Program Files/Git/etc/gitconfig true`).

This repo: `git check-attr text -- progress/phases/W99.2/artifacts/changes-keel.patch` printed
`text: unset`, from `.gitattributes` line 28, `*.patch -text`.

## 6. The suite's layout check names a project file's fields

`scripts/test-shared-progress.ps1`, `$KindFields.project = @('schema', 'title', 'created',
'status')`, and a field outside a kind's list is reported. A concluded project's file carries two
more, so the check gains them as optional (as a goal's `revisions` is), with `statusSetAt` held to
a stamp with an offset.

## 7. Other suites that call `share-progress`

`grep -ln "share-progress" scripts/*.ps1`: `test-concurrent-writes.ps1`, `test-dispatch-check.ps1`,
`test-items.ps1`, `test-ordered-plan.ps1`, `test-shared-progress.ps1`. A shared fixture made by an
older keel (several in `test-shared-progress.ps1` are exported by `-MoveRef`, `-BindRef` or the
first wrapper) has no `.gitattributes`, so its `status` gains the new warning; a row that counts
`WARNING:` lines could move. All five are run after the change.

## 8. Dates in the past are accepted

`Assert-Date` checks form and reality only, and `set-waiting` refuses no past `-ReviewOn`, so a
fixture can hold an overdue phase and a wait due for review.

Positive control: section 5's broken-case repo, which stored 0 pairs where the rule stored 3; and
section 1's and 4's controls above.
