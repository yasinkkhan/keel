Read in a project that shares its progress (`"progress": "repo"` in `keel.json`) when `status` prints a
line the table below explains, on an exit 88, or at a hand-over. If the occasion is still live after a
compaction, read it again.

### Resuming a project that shares its progress

A project whose `keel.json` says `"progress": "repo"` keeps its progress under `progress/` in its
own repo, written by several people (charter P15). Six things differ when a session resumes one:

- **A machine is known by its code, not its computer name.** A machine is registered and
  recognised by a code keel keeps for it in `%USERPROFILE%\.keel\machine-code.txt` (`m-` and eight
  hex characters), the code a published signal report names it by: a person file lists codes, and
  every progress file and authored handoff names the code, never the computer's name. A machine
  listed under its computer name, by a keel older than this one, is moved over by its first write
  with this keel, which replaces the name with the code in its person file and prints a line saying
  so; commit that person file with the write. A deleted or lost `machine-code.txt`, or a second
  Windows account, is a new machine: register it again with `join -As <person id>`. A
  `machine-code.txt` that holds no code refuses every write at 96 rather than being replaced, and
  `status` still reads.
- **The behind reading comes first.** If `status` says the remote holds work this copy has not
  pulled, or that this copy is behind, pull and run `status` again before anything else: every other
  line was computed from what this copy holds. If it says the reading was not taken, say so before
  relying on the rest. Work someone has not pushed cannot be seen from any copy, which is why the
  planning skills push an approved plan at once.
- **`next:` is this person's.** It names the first item in the project's order owned by the person
  this machine is registered as (in a project with no order, the lowest-order runnable phase they
  own), and `others:` names everyone else's. A phase `others:` names is someone else's: do not run
  it. A machine no person file lists, or two list, is shown the whole project's next and a line
  saying so; `join` registers it. A phase held by a need not yet met is named by neither; its `waits
  on` line says what it waits for.
- **What a read-time warning means.** Each `WARNING: after a merge,` line is one broken rule:
  - *two phases of one workstream share a run order*: neither is named as next until one moves, with
    `revise-phase -RunOrder`, agreed with whoever owns the other;
  - *a phase is open under a closed or abandoned workstream*: one person closed it while another
    added the phase; abandon that phase, or plan its work in an open workstream;
  - *an id names no file*, a phase's need among them: the file it refers to was not committed or not
    pulled; pull again, or have the person who wrote it commit and push it;
  - *phases need each other in a cycle*: two people each declared one need, each valid alone, and
    together no phase in the cycle can be named as next; agree which need is wrong and re-declare
    that phase's needs with `revise-phase -Needs`;
  - *a machine is listed by two person files*: writes from it are refused until one drops it, with
    `join -As <person id> -Clear`;
  - *a gate entry is by someone other than the phase's owner*: one person changed the owner of a
    planned phase while another, offline, started it. Agree who finishes it; if that is not its
    owner, hand it over (below).

  Other writes go on, so a clash in one workstream does not stop work in another. A repair is a
  write like any other, committed and pushed.
- **A phase is its owner's.** Every phase has one owner, set when it is planned (`add-phase
  -Owner`, the planner by default). Anyone else's work on it is refused at **exit 88**, which names
  the owner: `set-stage`, `set-waiting`, `clear-waiting`, `record-verdict`, `new-iteration` and
  `lift-cap` always, and `revise-phase` and `abandon -Phase` once it has left `planned`. Do not work
  around an 88: ask the owner, or hand the phase over. `note-friction` and `open-question` stay open
  to anyone. While a phase is still `planned`, anyone may change its owner with `revise-phase
  -Owner`, revise it or abandon it, because no work exists yet for a new owner to inherit.
- **When to hand a phase over.** When the owner of a started phase cannot finish it - they have
  left, moved to other work, or agree someone else should - run `hand-over -Phase W5.2 -To <person
  id> -Detail "<why>"`. Anyone may run it, since the owner may be the one who left. It ends W5.2 as
  `handed-over`, which is finished: nothing more runs on it and it can never read as abandoned. It
  creates W5.2b, owned by that person, at the same run order, starting at grounding. Commit and
  push at once, so the new owner sees it. A planned phase is not handed over; change its owner.

**The lines `status` prints only after a merge, a hand-over, a machine listed by name, or a field an
older keel dropped:**

| Line | Means |
|---|---|
| `WARNING: after a merge, ...` | A shared project: two writes, each valid alone, merged into a whole that breaks a rule the wrapper refuses for a single writer. One line per broken rule, naming the ids. See below. |
| `WARNING: person <id> (<name>) lists N machine(s) by computer name, not by machine code. ...` | A shared project: a person file still names a machine by its computer name, as a keel older than this one writes it. Nothing is refused: the next write from that machine with this keel replaces the entry with its code and says so. If the line stays, that machine runs an older keel; have keel updated there. See "Resuming a project that shares its progress" below. |
| `handed-over -> W5.2b` in the phase table | A shared project: the phase ended unfinished and W5.2b continues it. It is finished, like a delivered phase. |
| `WARNING: after a merge, W4 and W5 share order 6, so neither is named as next. ...` | A shared project: two people each placed an item at the same order, so neither is named. Move one, as the line says, agreed with whoever placed the other. |
| `WARNING: after a merge, W1.5 and W1.6 are both open re-plans of W1, ...` | A shared project: two people each registered a re-plan of one workstream. The earlier holds the rest and the later is not named. Agree which one stands, and abandon the other. |
| `WARNING: after a merge, W3 and W4 need each other in a cycle, ...` | A shared project: two people each declared a workstream need, each valid alone, and together neither can be named. Agree which need is wrong and re-declare it with `revise-workstream -Needs`. |
| `WARNING: <file> held order at an earlier commit and no longer does ...` (also `needs`, and `kind '<value>'`) and `WARNING: W5.2b continues W5.2, which held a place in the order, but holds none itself ...` | A shared project: a keel older than this one rewrote a progress file and dropped a field it does not know. Run the command the line names, and have whoever runs the older keel update it. |

**In such a project a phase is run only by its owner**, who records every gate, the `human` verdict included:
the operator at the `human` gate is the owner. Anyone else's gate is refused at exit 88, which names
the owner. If the owner cannot finish a started phase, it is handed over (`keel-orchestrator`,
"When to hand a phase over"), never run on by someone else. **A successor phase** (its `phase.json`
says `continues`) starts at gate 1 like any other. Its predecessor's artifacts, under
`progress\phases\<predecessor>\artifacts\`, are evidence to re-measure at grounding, never to
inherit: a claim, a count or a verdict in them is re-taken, and a gate the predecessor passed is not
passed for the successor.

**A fresh clone.** A fresh clone of it needs no `init-project`: its state came with the clone. Run `join` once on each
machine, so its writes name a person (a write from a machine no person lists is refused at exit 95,
naming `join`), and pull before starting: `status` says when this copy is behind the remote.
