# W106.0 grounding

Taken 2026-12-24 on this machine, at commit `0921cce`, in step with `origin/main`, Claude Code 2.1.357.
The probes and what each printed are in `%USERPROFILE%\.keel\projects\keel\phases\W106.0\scratch\`
(`probe.py`, `p1.py` to `p4.py`, `p5.ps1`, `p6.py`, `p7.py`, and a `.out` for each part but `p7.py`). They ran in a scratch folder
on the Haiku model, for about $0.10 at list price.

Measured: the state, the sources, and the installed Claude Code driven headless, as listed below.

**State.** `keel-state.ps1 status` exits 0 and names W106.0 next; `order` prints W106, W107, W94, W95,
W100. `keel-index.ps1` exits 0 (58 documents). `git ls-remote` finds the tag `v0.103.0` at `7978e97` and no
`v0.104.0`.

**The dashboard today.** `keel-dashboard.ps1`, read whole: one thread that waits 200 ms for a request and
then ticks; the only POST is `/api/refresh`, with a body cap of 4096 bytes; it writes no file and starts no
session. `status -Report` gives each unfinished phase its owner, whether it is next, and its reasons.

**The two questions E4 left to W106, both answered.**

- *Does `--permission-prompt-tool stdio` work?* Yes (`p2.out`). In manual mode a file write arrived as a
  `can_use_tool` request; allowed, the file existed; denied with a message, it did not, and Claude read the
  message. The value `stdio` is in no public page: the command reference describes only an MCP tool's name.
  Anthropic's own Agent SDK passes `stdio` itself (read in its public source by advisor 1).
- *What entrypoint does such a transcript carry?* `sdk-cli`, in every user and assistant record, and the
  first user record holds the first message word for word (`p3.out`).

**The rest of the channel.**

- A question arrives as the same kind of request, for the tool `AskUserQuestion`, holding every question
  with its options; the answers go back by question text (`p2.out`, two questions, both read back right).
- An interrupt ends the turn with a result, and the session answers the next message (`p2.out`).
- `initialize` answers in 0.4 s, before any message, with 15 models, each with its effort levels where it
  has any (`p1.out`). A made-up flag exits 1 with `error: unknown option` and nothing on stdout.
- Two images in one message were both read (`p4i.out`).
- Of the modes, `auto` and `acceptEdits` wrote a file without asking, `dontAsk` refused it without asking,
  `plan` asked for its plan to be approved (`p4m.out`). A running session refuses to be switched to
  `bypassPermissions` when it was not started for it.
- Closing the input of an idle session ends it in about a second. When the program hosting a session was killed
  while a permission waited, the session was still running 4 s later and gone 14 s later (`p4k.out`). Killed in the
  middle of a turn instead, the session still ran 45 s later (`p8-midturn.out`, taken after the plan review).
- Windows PowerShell 5.1 can host a session on one thread: non-ASCII text came back unchanged, and the
  longest single look took 10 ms (`p5.out`).

**One session opened twice loses work.** In `p3.out` one session id was held by three processes, not two as first
written here, and a word told to one was lost. Taken again with exactly two (`p8-twice.out`): told ALPHA in one,
BRAVO in the other and CARGO in the first, the session resumed later knew ALPHA and BRAVO. Claude Code's sessions page says the same:
messages from one of them can be missing. Nothing refuses it.

**An open session can be recognised.** While a session runs, `%USERPROFILE%\.claude\sessions\<pid>.json`
names its session id, process and status, and the file is gone once it closes (`p6.out`). Sessions in VS Code
are there too: 3 of keel's when `p7.py` ran, this one among them, and 3 again when `p11.py` kept its output (`p11.out`).

**A session started twice under one id** is refused by Claude Code: `--session-id` of an existing session
exits 1, "already in use" (`p6.out`).

**Terms.** Claude Code's legal page, fetched the same day: a person may sign in to the unmodified program
with their own subscription; a developer may not route other people's requests through one or handle its
credentials. The dashboard starts the operator's own installed `claude.exe` and reads no credential.

Not read: the downstream copy's source, which is not public; `app.js` beyond its size, which the building
phases read; the text of any real session; whether a page-started session loads keel's plugins and runs a
phase through, which only a real phase shows; `DESIGN-CHARTER.md`, because this phase changes no plugin file.
