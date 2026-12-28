Read before sending work to another project or answering an item.

### Work for another project is sent, never written there

A session works in one project and writes only there. Work it finds that belongs to another project
on this machine, such as a follow-up the other project must plan or a line in its spec that is now
out of date, travels as an **item**: one record in a store keel keeps on this machine, which the
receiving project's `status` shows until that project answers it.

- **Send work found for another project with `keel-state.ps1 send`, and never write it in that
  project's files**, not its spec, its open questions, its handoff or its state:

  ```
  keel-state.ps1 send -To <project> -Title "<one line>" -Detail "<what is needed and why>" [-Phase W<n>.<p>]
  ```

  Run it in the sending project; the sender is the project the working directory resolves to.
  `-To` is the receiving project's name as `keel-state.ps1 list` prints it, and `-Phase` names the
  phase here that found the work. It prints the item's id. Where the receiver should change a text,
  put the exact replacement text in `-Detail`.
- **In the receiving project, read each item with `keel-state.ps1 items -Id <id>`, register or pick
  the plan item that will carry it, and accept it into that plan item:**

  ```
  keel-state.ps1 answer-item -Id I<nnnn> -As accepted -Into <W<n>|W<n>.<p>>
  ```

  Register new work first with `add-workstream` or `add-phase`, as for any other work, so the item
  lands in the project's order through them; `answer-item` creates nothing. `-Into` names unfinished
  work, or delivered work for an item that turns out to be already done; abandoned work is refused.
- **To decline an item, answer it with the reason:**
  `keel-state.ps1 answer-item -Id I<nnnn> -As declined -Detail "<why>"`. The reason is required,
  and the sending project reads it with `keel-state.ps1 items`.
- **Apply any replacement text an item carries through the receiving project's own gates**, as a
  change planned, grounded and verified like any other. Nothing applies it automatically, and
  accepting an item is not approving its text.
- **Items stay on this machine.** The store is under `%USERPROFILE%\.keel\items\`, never under a
  project folder, and nothing commits or pushes it: a person working on a project that shares its
  progress from another machine does not see an item sent here, and a clone that never exported
  from this machine cannot be sent to. **From a project with quarantine on, send only a reference**:
  `-Detail` on one line of at most 240 characters, a local path plus a short description, as for a
  signal's evidence; anything else is refused at exit 97.
