Read when `keel-state.ps1 resolve` exits 91, before deciding anything.

## Step 3 — no project here

**The resolve walk goes UP, never down.** Sitting in the projects root itself finds nothing, even
though every project is a folder directly beneath it. That is correct and deliberate — a projects
root with its own `keel.json` would make every project nest inside it — but it means "exit 91" does
**not** mean "no projects exist".

So before deciding anything, ask keel what it knows:

```
keel-state.ps1 list
```

Three cases:

- **The user is starting something new** — *"I want to sort out my tax returns"*, *"let's plan the
  crypto apps"*, and `list` shows nothing matching. Dispatch `keel-orchestrator`, which routes to
  `keel-plan-project`. That is the one skill allowed to run outside a project folder, because it is
  the one that creates the folder.

- **The user means a project that already exists** — they name it, or `list` shows an obvious match.
  **Say which folder it is and ask them to reopen the session there.** Do not silently drive it with
  `-Path` from the parent: every verb accepts `-Path`, so it would appear to work, and then a
  session that forgets it writes nothing and reports 91 with no explanation. The folder is the
  selection (charter P20).

  > *"`crypto-apps` exists at the path `list` printed. Open a session in that folder
  > and I will pick it up — from here I would be guessing which project you mean on every command."*

  If they explicitly want to continue from the parent anyway, that is their call: pass `-Path` on
  every wrapper call and say once that you are doing so.

  **Before you hand back, write the handoff** — see "Ending a session — write the handoff before you hand back" in `keel-orchestrator/SKILL.md`. This is the one boundary where the project is not the working directory, so the verb needs `-Path`.

- **The user is just asking a question**, or is in an unrelated directory. Say where you are, say no
  project resolved, and ask rather than guessing. Do **not** create a project to be helpful — a
  project folder is a commitment and `keel.json` is written once.
