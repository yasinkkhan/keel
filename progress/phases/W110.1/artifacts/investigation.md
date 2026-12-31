# W110.1 - investigation

Taken 2026-12-29 at commit 6656d39. The probes were run in the session's scratch folder with Windows PowerShell
5.1, Python 3.13 and 3.14. "The old tool" is `keel-state.ps1`.

## 1. Which verbs and forms write nothing

Method: every call that writes (`Write-State`, `Write-GuardedJson`, `Write-SignalFields`, `Write-TextNoBom`,
`Write-SpFile`, `Save-*`, `Set-Content`, `Remove-Item`, `Copy-Item`, `Rename-Item`, `New-Item`, `Ensure-Dir`, the
.NET file writers, and the two functions that create a code on first need) was listed by the arm that holds it, over
the main switch. Then each arm with a reading form was read whole.

**Arms with no writing call at all: 8.** `repos`, `resolve`, `list`, `status`, `tree`, `goal-coverage`, `signals`,
`items`. (`status` matched the pattern once, on `Write-SpRemoteLines`, which prints.)

**Arms that write in some forms and not in others: 5.** `order`, `signals-target`, `signals-name`, `signals-push`,
`signals-relink`.

**Arms that write in every form that is not refused: 35.** `init-project`, `add-repo`, `join`, `share-progress`,
`handoff`, `add-goal`, `set-goal-status`, `conclude-project`, `revise-goal`, `ack-keel-version`, `add-epic`,
`revise-epic`, `add-workstream`, `revise-workstream`, `add-phase`, `revise-phase`, `set-stage`, `set-waiting`,
`clear-waiting`, `record-verdict`, `new-iteration`, `lift-cap`, `note-friction`, `open-question`, `dispatch-open`,
`dispatch-close`, `abandon`, `hand-over`, `close`, `signal`, `adopt-signal`, `judge-signal`, `resolve-signal`, `send`,
`answer-item`.

8 + 5 + 35 = 48, the number of arms counted separately in `grounding.md`.

**One exception inside the reading forms.** A `signals-push` preview writes no signal and sends nothing, but the old
tool creates `machine-code.txt` and an entry of `project-codes.json` in the state home the first time a preview needs
them. The new tool must do the same, or a preview would show a report without its codes. So these two files, and the
functions that make them, belong to this phase.

## 2. How PowerShell reads the options

92 command lines were run through a script holding the old tool's own parameter block, which printed what it had
bound. What a reader of the source would not guess:

- A name may be cut short while one option begins with it; `-Repo` is exact and wins over `-Repos`.
- Any of four dash characters starts an option, and `--phase` is read as `-phase`.
- `-Detail -foo` binds the text `-foo`, because no option begins with it; `-Detail -Phase` is refused.
- `-RunOrder 2.5` binds 2, `2.7` binds 3, `0x10` binds 16, `1,000` binds 1000 and an empty text binds 0.
- `-Json:$false` is refused under `-File`; `-Phase:` with nothing after it binds nothing.
- A line that cannot be bound ends with exit 1 and PowerShell's own error text, which carries the script's path and
  PowerShell's decoration, wrapped to the console's width.

## 3. How PowerShell prints and stores

- **Characters.** Text goes out in the console's code page, 437 here, with the nearest character put in for one it
  lacks: a curly apostrophe becomes a straight one, a long dash a hyphen. Windows' own `WideCharToMultiByte` does the
  same conversion, and Python can call it.
- **JSON.** `ConvertTo-Json` pads to the column of the opening bracket, writes two spaces after a colon, escapes the
  characters `'`, `<`, `>` and `&`, prints an empty list over three lines, and keeps `2.50` as written. A repeated key
  that differs only in case is an error on reading.
- **Order.** `Sort-Object` does not keep the order of equal items. It follows the older .NET quicksort, over Windows'
  word comparison. A Python copy of both gave the same order as PowerShell on 264 of 264 lists, six kinds of sort over
  44 random lists of up to 100 items.

Positive control: the same 44 lists sorted by one number with Python's own sort, which keeps equal items in order,
agreed with PowerShell on 14 of 44. So the comparison can see a wrong order, and the plain sort would have been wrong.

## 4. The forwarding script

A forwarder that starts Python through .NET with a command line it quotes itself, and one that passes `$args` straight
through, were run on the same 24 argument lists.

- **The quoting forwarder** changed 4: `-Phase:W1.1`, `-Detail:x y`, `-Detail:` and `-Json:$false`. PowerShell splits
  each at the colon before any script sees it, so the new tool receives `-Phase` and `W1.1`, which it reads as the same
  option and value. `-Detail:` binds nothing either way, and `-Json:$false` is refused with exit 1 either way.
- **The plain forwarder** changed 9: the same 4, and also quotes, a trailing backslash after a space, a backslash
  before a quote, and every empty argument. Those 5 lose or alter what the user wrote.

A `.cmd` file cannot carry a line break in an argument: `cmd` stops reading there. So the forwarder must start Python
itself and not go through the `.cmd` launcher. For W110.5, which points the skills at the launcher: the shell launcher
has no such limit.

## 5. Python

- 3.9.25 runs from a scratch folder, installed by `uv` with no registry entry and nothing on the path.
- `-X pycache_prefix=<folder>` puts compiled files in another folder and works with `-I`; Python has had it since 3.8.
  Without compiled files each call would compile the package again.

## 6. The calls to git and gh

Every process the old tool starts goes through `Invoke-Native`. The outward block is asked at the callers, each with
its own message, and a comment there rejects a second block inside `Invoke-Native`, because a caller would then report
that gh had failed when it never ran. Check C8 asks for a function that holds the block. Both are met by keeping the
callers' questions and messages, and by having the one function refuse with an error of its own kind, which no caller
can mistake for an exit code of gh. No caller reaches it while each asks first.

## Not settled here

Whether the package gives the same text on Linux and macOS, where the console's code page and Windows' word comparison
do not exist: W110.3.
