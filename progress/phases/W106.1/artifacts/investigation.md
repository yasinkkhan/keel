# W106.1 investigation

`S` is this phase's scratch folder, `%USERPROFILE%\.keel\projects\keel\phases\W106.1\scratch\`.

Positive control: the claim "with `--safe-mode`, `initialize` runs no hook" was read by listing every message before
the answer. The same listing without the flag printed `hook_started, hook_response, control_response`; with it,
`control_response` alone (`S\g2.out`). A listing that could not see hooks would have printed one line for both.

What the plan needed and how each was settled:

1. **Can the JSON reader the server already loads carry a session's messages?** No. `JavaScriptSerializer`
   threw "Value cannot be null. Parameter name: type" on an object holding a key named `__type`, which a tool's
   input may hold, so an allowed request could be lost. `ConvertFrom-Json` in Windows PowerShell 5.1 uses the
   same class. The helper gets a small JSON reader and writer of its own, which also keeps a number's own text,
   so an allowed input goes back as it came.
2. **What does compiling a helper cost at the start?** 140 ms for a one-line class (`Add-Type`).
3. **What does the server's environment hold that it was not given?** Its two git settings, and
   `PSExecutionPolicyPreference=Bypass`, which `powershell.exe -ExecutionPolicy Bypass` sets in its own process
   and every child inherits (printed by a child started that way). A hosted session gets none of the three.
4. **Can the model list be asked for without the operator's hooks running?** Yes, with `--safe-mode`.
5. **Is a session's folder enough to say whose it is?** A project's folder can hold another project's. A
   session counts for the deepest known project folder that holds its working directory.
6. **What tells who holds a project?** `entrypoint` was read as `cli` (a terminal), `claude-vscode` (an editor) and
   `sdk-cli` (run by a program). The phase a session last moved is the last command in its record, which the
   session reader already gives the server.

Kept out, and why: a transcript is not opened to name what an unknown session works on, since D12 allows that for
page sessions alone; the answer says that it is not known.

No advisor was sent: each question took one command. No question about scope, cost, risk or a person came up.
