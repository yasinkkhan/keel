# W107.0 investigation

2026-12-26. The probe script and what it printed are in this phase's machine-local scratch folder,
`%USERPROFILE%\.keel\projects\keel\phases\W107.0\scratch\`: `q1.py`, `q1-hook.out`, `q1-new.out`. The probes cost about
0.18 dollars at list price.

## What was measured

1. **Claude Code runs a folder's own commands without asking when a program starts it.** A folder made a moment before
   held a `SessionStart` hook that writes a file. Started as the dashboard starts it (`-p`, stream-json), the hook ran.
   `claude --help` says the trust dialog is skipped in this mode and to use it "only in directories you trust".
2. **Keel's setup of a new project works from a folder with no project.** Sent "Start a new keel project." and a goal, a
   session on Sonnet loaded `using-keel`, went to `keel-plan-project` and asked its questions. Every permission was
   denied, so it made nothing: `list` before and after is the same. That it finishes is not measured.
3. **It asks about keel's own files there.** In manual mode it asked permission for its first state-tool command and to
   read a skill file, since both lie outside its folder.
4. **A plugin wrote in the folder.** After the probe the empty folder held `.remember`, made by another plugin of the
   operator's. So "empty" is what the server makes, not what a session leaves.

Positive control: for 1, a second new folder with the same settings file and no hook had no such file after the same
run, so the file is the hook's. If the instrument were broken, both folders would lack it. For the "made nothing" of 2,
the same listing names the 11 projects that exist.

## Questions put to the operator, and their answers

- **Q1. Does the trial come before the last items are built, or after?** Put with three options; the trial first was
  recommended. Answer, 2026-12-26: "B", after everything is built. E4 D13 stands; recorded as E4 D21.
- **Q2. In which folders may the page start Claude?** Three options; keel projects only was recommended. Answer: "only my
  keel projects, proceed with recommendation". E4 D22.
- **Q3. Does the home page get a button that starts a new project?** No button was recommended. The operator asked for the
  cleaner solution instead of one bound by earlier rules, said they do want the button, and that keel should
  "become something others can use". Asked whether the recommendation changed, the session changed it, and put the
  design now in E4 D23, saying with it that a newcomer still installs keel and starts the dashboard from a terminal, and
  that this stays out of this workstream. Answer: "Yep proceed with this plan".
- **Beside Q3's answer**, a standing instruction: build something more complete and test it in regular use, not one
  feature at a time, "for Keel projects in general". Recorded as charter C6.

## Resolved without asking

- Where the order and the archived names are kept: in the server's settings file, because the browser must never hold a
  quarantined project's name (`SKILL.md`, "What the browser keeps").
- How a stopped session with no phase is found again: by the id the server made. Its first message is not kept.
- One build phase, not two: read from the standing instruction.

No advisor was sent; each question was a reading of a file or one probe.
