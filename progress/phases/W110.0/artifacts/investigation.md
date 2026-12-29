# W110.0 investigation

Taken 2026-12-29. The two questions in section 4 were put to the operator and answered.

## 1. How sessions use the tool today

Counted by a script over the 65 session transcripts of this project on this machine that precede this session,
each call counted once by its id, printing numbers only. (The question put to the operator quoted 1,182 calls, taken
with this session's own calls included; the shares are the same.)

- 1,177 shell calls ran 1,926 verbs; 472 of the calls (40%) ran more than one verb.
- The commands sent hold 801,280 bytes, of which 86,570 are the written-out launcher
  (`powershell.exe ... keel-state.ps1`). The results hold 2,536,329 bytes, three times the commands. Both
  figures include whatever else the same shell call ran.
- The harness marked 7 of the 1,177 results as errors. That undercounts refusals: a command that ends with
  `echo` exits 0 whatever the tool returned.
- Most used, by verb, from an earlier run that included this session: record-verdict 362, set-stage 285, status 273, dispatch-open 172, dispatch-close 169.
- Largest single output: `signals` with no arguments prints 639,494 bytes today; with `-Cluster`, 654.
  `tree` prints 21,811, the help 10,227, `status` 4,598.

Positive control: the first version of the count keyed on every transcript line and returned 1,915 rows for the
same calls; counting by id gives 1,177, so the script does see repeated rows and the id removes them. A broken
pattern returns 0 calls, which an earlier run with a wrong verb list did.

## 2. The structured interface, assessed

Meaning: a tool server (the Model Context Protocol) that Claude Code or Codex starts, through which a session
calls typed tools in place of shell commands.

For it: arguments arrive typed, so no shell quoting; results arrive as data; Codex and Claude Code both
start such servers (their documentation, read 2026-12-29).

Against it, here:

- 40% of calls run several verbs in one go. A typed tool runs one per call.
- The larger cost is what the tool prints, and shortening that needs no server.
- The command line stays needed whatever is chosen: the hooks, the dashboard and a person use it. A server is
  a second front to keep correct.
- Claude Code starts a plugin's server in every session where the plugin is enabled (its documentation),
  whether or not the folder is a keel project.
- How much a session's context grows by it is unmeasured. Claude Code's documentation says, in a part read only
  as a summary, that names load at the start and definitions on demand; Codex's page does not say.

Middle course: the command line gains structured input and output on every verb (`--json`), over a library a
server could later call. Claude Code puts a plugin's `bin/` folder on its Bash tool's path, by its
documentation, so the launcher could shrink to one word there; untested, and nothing is said of PowerShell.

## 3. Language

Python with the standard library only (epic decision D3) starts in about a fifth of the time `resolve` takes
today. It is a new thing to install: Windows does not come with it, and today keel needs only what Windows has.

## 4. Asked of the operator, and answered 2026-12-29

1. Whether W110 builds the command line with structured output only, or a tool server too: "proceed with your
   recommendation", which was the command line with structured data in and out and no server.
2. Whether Python can be installed on the other machines keel is used on: "python is fine on my work machines".
