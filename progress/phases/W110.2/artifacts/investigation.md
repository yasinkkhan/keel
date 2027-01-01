# W110.2 - investigation

## 1. The old suites: which rows cannot run against another program

Swept in the eight suites of W110.2-C1: every use of PowerShell's parser, every read of the tool's text, every copy of
its file, every call of it without a new process.

```
grep -nE 'ParseFile|ParseInput|Copy-Item|ReadAllText\(...(Wrapper|Tool|State)|Get-Content...(Wrapper|Tool)|& '?$...(Wrapper|Tool)|git ... show ' scripts/test-<suite>.ps1
```

Positive control: the same pattern on the two suites known to parse the tool. It prints `test-outward-guard.ps1:491`
and `test-shared-progress.ps1:3007`, `3016` and `3309`. With `ParseFile` misspelled it prints none of the four.

| Suite | Row | What it does | Can it run? |
|---|---|---|---|
| outward-guard | `G0-ast-outward-count-equals-declared` | parses the tool's PowerShell and counts its outward calls | no: it reads the source |
| outward-guard | `G0-CONTROL-filter-discriminates` | the control of that count | no: it proves an instrument that no longer applies |
| outward-guard | `G1-CONTROL-gh-missing-text-matched-in-process` | calls the tool inside a child PowerShell whose PATH and ProgramFiles were emptied inside that process | no: see below |
| shared-progress | `WT-c3-no-git-process` | parses the tool and the index script, looking for a git call in two named functions | no: it reads the source |
| shared-progress | `HOST-refusal-first-statement` | parses the file at the old path: the first statement refuses PowerShell 7 | yes, if the forwarder starts with that refusal |

`G1-CONTROL-gh-missing-text-matched-in-process` is not in the suite's own process but in a child it prepares, so the
check's words do not cover it. What it sets up cannot reach another program. Measured, in a PowerShell that set its own
PATH and ProgramFiles to an empty folder and then started Python by full path: in the shell, `C:\empty; python found:
False`; in the Python it started, `child ProgramFiles: C:\Program Files | python: None | py: None`. So the forwarder finds
no Python, and a program started all the same sees the real ProgramFiles. Put to the operator as a question.

Rows in modes the push check never uses (`-Shared`, `-AgainstHead`, `-OldRef`) are outside the check's count. In
`-Shared`, `ITEM-UNLOCKED-loses-a-write` edits the tool's text; W110.2-C3's broken instrument asserts the same.

**Places where a suite copies the tool's one file:** shared-progress, the plugin that claims version 0.0.1
(`$v001`); signal-judgement, `New-ReleaseLayout`. Both need the package folder copied beside it.

**Older releases.** ordered-plan and shared-progress take older tools out of git with `git show`. The scratch copy
must therefore be a clone with its tags, with the forwarder left uncommitted, so that `HEAD` still holds the old tool.

## 2. The forwarder at the old path

`forward.ps1` lies inside the package today and starts `$PSScriptRoot\main.py`. At the old path it needs three things:

1. to look for `keel_state\main.py` beside it as well;
2. to refuse PowerShell 7 in its first statement, exit 90, with the old tool's text. PowerShell 7 quotes a native
   program's arguments differently, so the refusal is also right on its own;
3. to take its Python with it when it is killed. `test-concurrent-writes.ps1` kills the PowerShell process while the
   tool holds a lock and expects the next command to get through. A Python left running would keep the lock.
   Python offers a place for the parent's number that touches no environment: its own `-X name=value` option.

## 3. What the writing functions store

The old tool was read whole. Points that decide the shape of the port:

- `Write-State` goes two ways: one guarded JSON file, or, in a project that shares its progress, only the files whose
  form changed since the read. The second needs what the read saw (each file's text, author and place), which the
  new reader does not keep today.
- Files under `progress/` are UTF-8 with LF, no mark and one closing newline. `state.json` and the stores keep the
  shape found. A handoff is CRLF with no mark. Payloads for gh go on its standard input.
- A stamp made by this run is written in UTC under `progress/` and as local time in `state.json`.
- Random parts: person ids, entry names in an empty folder, the machine and project codes, the name of a temporary
  signal file. A comparison has to mask them.
- 48 verbs in the main switch: 13 answer already in some form, 35 only write; five of the 13 have a writing form too.

## 4. Baselines on the old tool

Each suite with no switches, run from this repository at 69c867b.

| Suite | Exit | Seconds | Its last line |
|---|---|---|---|
| concurrent-writes | 0 | 140 | `27 case(s), 0 failure(s), 0 inconclusive` |
| dispatch-check | 0 | 350, and 191 on a second run | `51 case(s), 0 failure(s).` |
| outward-guard | 0 | 112 | `46 case(s), 0 failure(s).` |
| items | 0 | 180 | `67 case(s), 0 failure(s).` |
| quarantine | 0 | 36 | `7 case(s), 0 failure(s).` |
| signal-judgement | 0 | 721 | `364 case(s), 0 failure(s).` |
| ordered-plan | 0 | 1350 | `194 case(s), 0 failure(s)` |
| shared-progress | 0 | 2111 | `253 case(s), 0 failure(s), 0 inconclusive` |

The comparison script: `941 case(s): 802 on forms that read, 152 of them refusals; 92 where PowerShell itself raises;
47 writing form(s) refused by the new tool` and `0 difference(s)`.

## 5. The six differences on a network share

None is met on a drive letter. The causes are those W110.1's verify report measured, and they are not one:

| # | Where | Cause | Which answer is right |
|---|---|---|---|
| 1 | `status`: unpushed commits | the old tool hands git PowerShell's long form of the folder, and git cannot read it | the new |
| 2 | the handoff's path | the old tool cuts its root, in the long form, off a plain path | either: the same file, whole or relative |
| 3 | `Produced:` files counted as moved | PowerShell refuses the long form as a path, so the old tool leaves those files out | the new |
| 4 | `resolve -Path` with dots at the end | PowerShell does not tidy the dots of such a path, and `.` is taken for the project's name | the new |
| 5 | `resolve -Path` with a `/` at the end | PowerShell keeps the slash as typed | either: one character |
| 6 | `resolve -Path \` from a share | Windows reads it as the share's own top, PowerShell finds nothing: exit 91 against 90 | either: both refuse |

D12 already accepts the plain path as the printed root. The six are proposed as known limits, for the operator to approve.

**What `init-project` stores for a project on a share.** Measured on the old tool, in a scratch state home, on
`\\localhost\C$\...`. It stores the long form, `Microsoft.PowerShell.Core\FileSystem::\\server\share\project`. With the
plain form put in its place, `list` and `status` still answer, exit 0. `init-project` on a folder that lost its `keel.json`
refuses at 90 either way, but with the plain form it no longer says `That project is this folder, so its keel.json is
missing: restore it rather than initialising again.` So the new tool stores the long form, as D7 has it, until the old
tool is retired.

No advisor was sent: every question was answered by reading the source.
