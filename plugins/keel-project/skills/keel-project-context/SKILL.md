---
name: keel-project-context
description: Grounding router for the ACTIVE keel project, resolved from the working directory. The read-only way to answer "what does this project already know": its goals, what the charter decided, which workstream covers an area, what a delivery record or a reference file says. Use as the mandatory grounding step before planning or running a phase, and for read-only questions about a project. Verifies the document index against disk before use and never quotes a stale one. Never plans, edits or enacts, and never answers a live-state question from a document.
---

# Project context

**This skill answers "what does this project already know". It does not do work.** It is how a
session finds the relevant part of a project's documents without reading all of them.

## The one rule that makes this trustworthy

**A document says what was TRUE WHEN WRITTEN. It never says what is true now.**

| Question | Answer from |
|---|---|
| *What are the goals? What did we decide? Why is X out of scope?* | **documents** |
| *What phase is next? What is waiting, and on whom? What is overdue? Is W4 delivered?* | **`keel-state.ps1 status`** — never a document |
| *Does that file still say that? Is the balance still X?* | **measure it now** |

A spec's phase table is the *plan*. `status` is the *record*. When they disagree, that disagreement
is the finding, and you surface it rather than resolving it in favour of whichever you read last
(charter P10).

## Tier 0 — always read, every time

Two things, both small:

1. **`keel.json`** — git, tracker, quarantine. These change how every other skill behaves, and
   `quarantine: true` changes what you are allowed to repeat back.
2. **`CHARTER.md`** — the sections headed *What this is*, *What "done" means*, *Scope boundary* and
   *Goals*. Cited by heading and not by number, because charters written at different times number
   them differently and a range would silently exclude one (P8).

That is the whole always-on cost. Everything else is fetched on demand.

## Tier 1 — the index, verified before use

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1"
```

| Exit | Means | Do |
|---|---|---|
| `0` | `reference/INDEX.md` matches disk | Use it |
| `1` | **stale or missing** | Rebuild with `-Write`, then use it |
| `91` | no project here | You are outside a project folder |

**Run this before quoting the index, every session** (charter P11). The check costs one command.

The index lists every document with its **headings**, never line numbers (P8). Grep it for the
right document and section, then read **only that section**.

> *"Which workstream covered the bank ledger?"* → grep `INDEX.md` for `ledger` → it names
> `plan/workstreams/W1_ledger.md` and its headings → read `## 1. The finding` from that file alone.

## Rebuilding the index

Run this from the project folder whenever documents change, and always at close-out:

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File `
  "${CLAUDE_PLUGIN_ROOT}/skills/keel-project-context/wrappers/keel-index.ps1" -Write
```

**This is the one place keel writes the rebuild command with its path, and every other skill points
here.** `keel-index.ps1` ships in this plugin, and a skill's text can carry the path of its own
plugin only. A session sent here by another skill loads this one to get the command. Never build
the path by hand from another skill's location: in an installed copy that path does not exist.

## Tier 2 — live measurement

When the question is about **now**, not about what was written:

```
keel-state.ps1 status          what is delivered, in flight, waiting, overdue
keel-state.ps1 tree            the shape: goals, epics, workstreams, phases
keel-state.ps1 goal-coverage   which goals nothing is pointing at
```

`keel-state.ps1` is the state wrapper in the keel-workflow plugin. Its full path is the one
`using-keel` and `keel-orchestrator` give; a session that has loaded neither loads `using-keel` to
get it.

And for anything outside keel's own bookkeeping — a file's contents, a balance, a deployed version —
go and look. Every claim of **absence** carries a positive control: a second query proving the
instrument would have found the thing had it been there (charter P7).

## How the documentation accumulates

Which writer puts what where, and how a docs root is declared, is in
`references/documentation.md`: read it before writing or judging a page under a project's docs root.

## What a current-state page may say

In `references/documentation.md`, read on the same occasion. A page may not assert anything a
lookup answers.

## What good grounding looks like

Write what you actually read and, just as importantly, what you did not:

```
Measured: read CHARTER.md under "Scope boundary" and "Goals", and
          plan/workstreams/W1_ledger.md section 1; keel-state.ps1 status shows
          W1.2 waiting on Priya since 2026-08-24.
Not read: the 2022 epic ledger and every delivery record before W1 - out of scope
          for this phase, and nothing under "Scope boundary" suggests they bear on it.
```

An inventory whose gaps are unstated reads as complete. Say what you skipped and why.

## Must not

- **Quote the index without verifying it.** Exit 1 means rebuild first.
- **Answer a live-state question from a document.** Status, waiting, overdue and delivery come from
  `status`.
- **Read everything.** The tiers exist so a session spends its context on the work.
- **Plan, edit, or enact.** This skill is read-only. Hand back to `keel-orchestrator`.
- **Repeat identifying detail out of a quarantined project** (charter P23).
- **Cite a line number.** Headings and unique strings only (P8).
- **Resolve a spec-vs-state disagreement silently.** Surface it; it is a finding.
- **Assert on a docs page anything a lookup answers.** Name the command, or say where to look (P9,
  P10).
