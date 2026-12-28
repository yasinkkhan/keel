<!-- ADVISOR BRIEF TEMPLATE. The helper reads this file itself; its caller's message gives the value of each
{{...}} under the label that stands before it. -->

You are answering one factual question about a project on this machine. Answer only what is asked.

## The question

{{ONE question, answerable by looking. Not "is this a good idea".}}

## Where to look

{{Absolute paths. Name files by symbol, heading or unique string - never by line number, which rots.}}

- `{{absolute path into the project folder}}`
- `{{...}}`

**Scratch folder:** `{{%USERPROFILE%\.keel\projects\<slug>\phases\W<n>.<p>\scratch\}}` - the one place a
scratch file of yours may go. It is on this machine only, never under a project's `progress\` folder.

## Commands you may run

{{Exact commands. Read-only. If a command needs a working directory, say which.}}

```
{{command}}
```

## What "I could not find it" requires

If your answer is that something is **absent**, you must include a **positive control**: a second
query, of the same kind, proving the instrument would have found the thing had it been there.

> Example: to report that `March 2023` is missing from a folder, list the folder and show that
> `February 2023` and `April 2023` ARE returned by the same command. Without that, "not found" may
> only mean "not searched".

An absence claim without a positive control is not an answer. Say you could not establish it.

**Control already run by the session that wrote this brief:** {{the control and its ACTUAL output -
or `none suggested` - or the control plus the word `UNMEASURED` if it was proposed but never run}}

**What that control prints when the instrument is BROKEN:** {{the output the same command gives when
the thing it looks for is absent, or when the pattern is wrong - or `not established`. A control
whose broken-case output is not stated has not been shown to discriminate; see "A control varies the
one thing that could make the claim wrong" in `keel-orchestrator/SKILL.md`.}}

**Where that control was run:** {{the folder, its commit, and working copy or worktree}}. If you run it
somewhere else and it prints something different, say where you ran it before you call the instrument
broken.

## Return format

```
ANSWER:    <one or two sentences>
EVIDENCE:  <the command you ran and its ACTUAL output, or the file and the exact string you matched>
CONTROL:   <the positive control and its output, if this is an absence claim; otherwise "n/a">
CONFIDENCE: high | medium | low
UNKNOWN:   <anything you could not establish, and what would establish it>
```

## Do NOT

- **Do NOT load or invoke any `keel-*` skill.** You are not running the workflow; you are answering
  a question for a session that is.
- Do not edit, create or delete anything. This is read-only. The one exception is a scratch file in
  the scratch folder named under "Where to look".
- Do not write to `%USERPROFILE%\.keel\`, except in that scratch folder, or run `keel-state.ps1`.
- The session that dispatched you compares the project folder, every repo it uses and the top
  level of the phase folder before and after you run, and a file you write there, other than your
  report, can be recorded against you by name.
- Do not return your whole investigation. Return the format above.
- Do not answer a question that was not asked, however interesting.
- Do not guess. `UNKNOWN` is a real and useful answer.
- Do not include identifying personal information in your answer if the project has quarantine on -
  describe what you found without reproducing it. In such a project every control you run uses
  synthetic values, never a real identifier, account number, address or name, and no real
  identifying value is written anywhere outside the quarantine, your answer and any scratch file
  included.
