# keel - the tooling itself

**Created:** 2026-12-01 · **Last updated:** 2026-12-26
**Config:** `keel.json` - git: yes · tracker: none · quarantine: no · progress: shared through this repo

> **Two charters live in this repo, and they are different documents.**
>
> - **`DESIGN-CHARTER.md`** is keel's engineering charter: the principles every change to
>   `plugins/**` is checked against.
> - **This file** is keel's project charter, the same document every keel project has: what keel is,
>   what done means, the scope boundary, the goals `keel-state.ps1` tracks and the project's
>   decisions.
>
> Where they seem to disagree, `DESIGN-CHARTER.md` decides how to build and this file decides what
> to build.

---

## 1. What keel is

Keel plans and runs projects with Claude Code: goals, epics, workstreams and phases, each phase
passing the same gates, with its state kept by one wrapper and its checks run by a fresh reader. It
is a Claude Code plugin marketplace, and this repo is both the product and keel's own project: keel
is planned and delivered through keel, which is the honest test of whether its gates are worth
having.

Keel serves two kinds of work: validating and building software ideas, and mapping out and guiding
goals outside software, where the human does the work and the agent guides and checks it.

## 2. What "done" means

Keel is done for a given period when the seven goals below hold for the projects actually running
through it, not in principle. It grows by deepening what exists, and the default answer to a new
thing is no.

Keel is also a product for other people: what a newcomer needs is a reason to change it.

## 3. Scope boundary

- **Any project's actual work.** A session here changes keel. One that is writing a project's code
  or filing its paperwork is in the wrong folder.
- **Fixing a project's problem from inside that project.** A project files a signal; keel triages
  it here.
- **Outside pull requests**, and the checks on GitHub, templates and security policy that would come
  with them: a later epic decides (E3 D3).
  Amended 2026-12-01 (C5): the suites run as checks on GitHub after a push that changes code; the
  rest stands.

## 4. Goals

Registered with `keel-state.ps1 add-goal`. The state is the authority for which goals are claimed;
this table carries the same text as the state, byte for byte.

| ID | True when keel works |
|---|---|
| **G1** | I can plan a large project with Claude and the plan survives sessions, compaction and months of gaps |
| **G2** | Work gets done and independently verified - including the work only I can do |
| **G3** | The system improves from friction that actually happened, not from good intentions |
| **G4** | Nothing sensitive leaves this machine by accident, in any project |
| **G5** | Someone other than me can clone keel and use it on their own machine without editing it first |
| **G6** | The projects keel delivers are worth delivering: the ask is examined before it is planned, and the result is judged after it ships |
| **G7** | Several people can work on one keel project, each in their own sessions, without losing or overwriting each other's work or decisions |

## 5. History

This project was started fresh on 2026-12-01, inside the product repo. Keel's earlier work, from
its first build to workstream W91 and the first phases of W92, is in the frozen private records and
is not copied here. Ids continue from there: W92 to W95 keep their numbers, and new work starts at
W96 (W92 spec D2).

## 6. Decisions

Project-level decisions that bind more than one workstream. Epic and workstream decisions live in
their own documents under `plan/`.

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **C1** | 2026-11-26 | Keel is one public repo: this repo holds keel's product and its own plans, records and progress, started fresh. The old private records are frozen and kept, and nothing reads them once the move is finished. | **Decided by the operator**, 2026-11-26, in their own words: "A, but this needs to be planned and implemented as cleanly as possible, as if I'm going to turn Keel into a product." Recorded as E3 D1. |
| **C2** | 2026-11-26 | The project keeps the seven goals word for word with the same numbers, and this short charter, whose first decision is one public repo. | **Decided by the operator**, 2026-11-26, approving option A put to them on this point. Recorded as E3 D8; the goal texts are the state's (W92 spec D5). |
| **C3** | 2026-11-27 | Public records never carry a private-names entry or a user folder path. The commit and push checks refuse both, and every machine that writes keel's records holds the private-names list. | **Proposed by the planning session.** Recorded as E3 D10. |
| **C4** | 2026-11-30 | Ids continue from the frozen records: W92 to W95 keep their numbers here and new work starts at W96. | **Decided by the operator**, 2026-11-30, approving option A put to them at W92's planning. Recorded as W92 spec D2. |
| **C5** | 2026-12-01 | Amends E3 D3 for checks on GitHub: the twelve suites run on GitHub after a push to `main` that changes code, a records-only push runs none, and a release waits for GitHub's result; the push itself keeps the quick checks, private names and user paths among them. Outside pull requests, templates and a security policy stay with the later epic. | **Decided by the operator**, 2026-12-01, approving option 1 put to them on this point during W92.3's plan gate ("proceed with recommendation"), whose text said the work "would amend D3 as your decision"; the sentence on what stays with the later epic is the planning session's reading. Recorded as E3 D13 and W96 spec D1 to D3 and D9. |
| **C6** | 2026-12-26 | Work on keel is planned as fewer, fuller builds, and the operator tests the result in regular use at the end, not one feature at a time. The suites and the fresh verifier still run in every phase. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-26, in their own words at W107's planning: "it's better to just build something more complete and then test it in regular use ... I would normally agree, but I want to avoid doing that for Keel projects in general." The second sentence is the planning session's reading. |

## 7. Open questions

None at the start.
