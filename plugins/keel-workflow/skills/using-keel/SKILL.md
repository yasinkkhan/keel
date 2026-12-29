---
name: using-keel
description: Activates keel - the REQUIRED, ALWAYS-FIRST entry point for ANY work inside a keel project folder - any folder with a keel.json at or above it - however small. Invoke BEFORE reading files, asking questions, or calling any other keel-* skill whenever the request touches a project - a named workstream ("W4", "phase W4.2"), a tracker card, OR a bare request like "fix this", "plan this", "start a new project". Small and one-line tasks route here TOO. A stage skill (keel-plan-*, keel-run-phase, keel-close-workstream) is never an entry point. Only a pure question about how keel itself works is answered read-only instead.
---
# Using keel

Keel runs planning and delivery for every keel project on this machine. A project is any folder with a
`keel.json`.

**You are not here to do the work.** You are here to establish where you are and hand off.

## Step 1 — where am I?

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  "${CLAUDE_PLUGIN_ROOT}/skills/keel-orchestrator/wrappers/keel-state.ps1" resolve
```

The active project is **derived from the working directory** (charter P20) — the wrapper walks up
to the nearest `keel.json`. Never ask the user which project this is when a command can answer it,
and never carry a project name forward from earlier in the conversation.

| Result | What it means | Do |
|---|---|---|
| Exit 0, a project | You are inside a project | Step 2 |
| **Exit 91**, no project | Not in a project folder | Step 3 |

## Step 2 — read `keel.json` before anything else

It carries the per-project choices, and skills behave differently under each:

- **`git`**: whether this project's folder is a repo. Decides whether "commit" is even a step.
- **`tracker`**: `none` / `trello` / `jira` / `github`. Decides whether there is a projection to
  update. The tracker is *never* read back as truth (charter P10): the files are the authority.
- **`quarantine`**: whether this project has sensitive material under
  `%USERPROFILE%\.keel\quarantine\<project>\`. If true, treat every document as potentially identifying
  until proven otherwise, and redact **at extraction** (charter P23).
- **`progress`**: if `"repo"`, the project shares its progress through its own repo, under `progress/`,
  so several people can work on it (charter P15). What a fresh clone needs first is in
  `keel-orchestrator/references/shared-progress.md`.

Then **dispatch `keel-orchestrator`**. It owns everything from here: classification, the plan tree,
dispatching stages, and refusing to advance when a gate is not satisfied.

## Step 3 — no project here

**Exit 91 does not mean no project exists**: the resolve walk goes up, never down. Read
`references/no-project.md` before deciding anything, and do not create a project to be helpful.

## What routes here

**Everything that touches a project**, including, and especially, the small things:

> "fix the importer" · "what should I work on" · "close out W4"

Size never decides *whether* keel runs, only how much artifact it produces. A one-line change still
gets grounding, a positive control, an independent verify and a delivery record. Small changes are
where unmeasured assumptions ship, because nobody thought they were worth checking.

## What does NOT route here

A pure question about how keel itself works — *"what are the gate names"*, *"what does exit 93
mean"* — is answered read-only from `CLAUDE.md`, `DESIGN-CHARTER.md` and the wrapper's own help.
No dispatch, no state written.

## Must not

- **Dispatch a stage skill directly.** `keel-run-phase`, `keel-plan-*` and `keel-close-workstream` are
  reached only through `keel-orchestrator`, even when the user's words match one exactly (charter P1).
- **Start work here.** Not one file read for the task itself, not one edit. Resolve, read `keel.json`,
  dispatch.
- **Edit `plugins/**` from a project session.** If keel itself is wrong, that is a *signal* (charter
  P25), filed through the wrapper.
- **Assume the project from the conversation.** The working directory is the answer.
