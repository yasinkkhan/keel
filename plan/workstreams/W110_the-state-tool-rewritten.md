# W110 - The state tool rewritten: cross-platform, in modules, short output, a structured interface assessed first

**Status: PLANNED - no phase delivered yet.** · **Created:** 2026-12-29 · **Last updated:** 2026-12-29

**Parent:** E5
**Goals:** G1, G5
**Repos:** keel (this repository)
**Source:** `plan/epics/E5_design-reassessed-other-models-voice.md`, ledger row W110, decisions D2 and D3
**Related:** W100 - its last phase measures the first sessions of this workstream; W111 - needs the new
commands; W109.2 - decides what happens to the rest of keel's PowerShell

<!-- keel:phases W110.1,W110.2,W110.3,W110.4,W110.5 run=W110.1,W110.2,W110.3,W110.4,W110.5 -->

---

## 1. The finding

The state tool, the only program that writes keel's state, is one PowerShell file that runs on Windows only. It
is slow on this project, and some of its listings are far longer than a session needs.

**Measured 2026-12-29, at commit 9222838:**

- `wc -lc` on `plugins/keel-workflow/skills/keel-orchestrator/wrappers/keel-state.ps1`: 10,824 lines, 644,749
  bytes.
- `grep -cE '^function '` on the same file: 243.
- The verb list of the tool run with no arguments, counted by a script: 48 verbs.
- `wc -l` on the eight suites whose subject is the tool (`scripts/test-<name>.ps1`): concurrent-writes 795,
  dispatch-check 537, items 702, ordered-plan 2,120, outward-guard 949, quarantine 441, shared-progress 3,480,
  signal-judgement 3,585.
- `grep -nE` for `Parser\]::Parse` and `Global\\keel-write` in those eight: outward-guard and shared-progress
  parse the tool's source; concurrent-writes, items and signal-judgement compute the name of its write lock.
- `grep -n Copy-Item scripts/test-shared-progress.ps1`, and `New-ReleaseLayout` in `scripts/test-signal-judgement.ps1`:
  both copy the tool's one file into a scratch plugin folder and run it there, without what a package would need.
- A shell timer around each command on this project: `resolve` 773 to 793 ms (three runs), `status` 12,045 and
  12,192 ms, `tree` 6,509 and 7,088 ms; `python -I -S` importing six standard modules, 141 to 143 ms (three runs).
- `wc -c` on each command's output, a reading of the live project that moves as phases advance: `status` 4,598, `tree` 21,811, the help 10,227, `signals` 639,494,
  `signals -Cluster` 654.
- A script over the 65 transcripts of this project that precede the session of W110.0, each call counted once by
  its id: 1,177 shell calls ran 1,926 verbs, 472 of the calls more than one; commands 801,280 bytes, of which 86,570
  are the written-out launcher; results 2,536,329 bytes. The figures include anything else the same shell call ran.
- `plugins/keel-surfaces/skills/keel-dashboard/wrappers/keel-sessions.ps1`, `$KsAccepted`: the dashboard
  recognises twelve verbs by the line the tool prints, and reads their options as `-Phase`, `-Gate` and `-Ws`.
- `scripts/keel-session-start.ps1`: it reads the open count from the text of `signals -Brief`.
- `.github/workflows/suites.yml`: one job, `runs-on: windows-latest`.

**Not read:** the bodies of the tool's functions and of the suites, beyond the lock, the process call and the
suites' headers; each phase reads what it ports. The stored states of the other projects on this machine.
Nothing here runs Linux or macOS (the Windows Subsystem for Linux is not installed), so no premise about them was
tested.

## 2. Scope decision - what this workstream does not repair

- **The rest of keel's PowerShell stays**: the index script, the dashboard, the repository's hooks, commit check
  and the suites whose subject is not the state tool. Epic E5's ledger holds it as an area of its own, decided at
  W109.2 once this workstream is delivered. So after W110 the state tool runs on Linux and macOS and keel as a
  whole does not, and the README says exactly that.
- **No tool server** (D2).
- **No verb, gate, rule or stored field is added, removed or changed**, beyond the options D4 names. A defect found
  in the old tool while porting is reproduced and filed, not repaired, unless it loses data.
- **The skills' wording is not reworked.** Only the lines that name or run the tool change; W111 rewords the rest.

## 3. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-29 | The new tool is Python, standard library only. Python becomes something keel needs installed. The lowest version is 3.9, which W110.1 confirms or raises. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-29, for Python on their machines: "python is fine on my work machines". This confirms epic decision D3. The version floor is the planning session's proposal: low enough for the Python that long-supported systems carry, which is unmeasured here. |
| **D2** | 2026-12-29 | One command-line tool that takes and returns structured data on every verb, over a library. No tool server; the library is built so that one could be added later. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-29, approving option A put to them on this point ("proceed with your recommendation"), with their words of 2026-12-27 on the structured interface shown. 40% of calls run several verbs in one go, which a typed tool cannot; output is three times the size of the commands; and the hooks, the dashboard and a person need the command line anyway. A server beside it, and no structured data at all, were offered. |
| **D3** | 2026-12-29 | The same behaviour first, shorter output after. The new tool first reproduces the old one's text, exit codes and stored bytes, judged by the old suites unchanged. Output is shortened only in the last phase. | **Proposed by the planning session.** The old suites were written without sight of the port, so they are the one independent judge of it, and they assert on text. Shortening while porting would leave nothing to compare with. |
| **D4** | 2026-12-29 | Verbs, options and exit codes keep their names, `-Phase` style included. New options only: `-Json` on every verb that lacks it, `-Input -` to read a verb's options as a JSON object from standard input, and `-Full` for today's long listing where the default is shortened. The JSON forms that exist today (`status -Json`, `status -Report`, `list -Json`, `resolve -Json`) keep their shape; on every other verb `-Json` prints one document holding the verb, the id and gate it acted on, the exit code, the messages and the data. | **Proposed by the planning session.** The skills, the prompts of projects in flight and the dashboard's session reader all depend on today's names (design charter P24). |
| **D5** | 2026-12-29 | A small forwarding script stays at the old path, `keel-state.ps1`, passing its arguments to the new tool. The 10,824-line program is removed. The forwarder goes when W109.2's area on the remaining PowerShell decides it. | **Proposed by the planning session.** Sessions open during the switch, and prompts and handoffs in every project, name the old path; without it each would fail (P24). It also lets the old suites run against the new tool unchanged. |
| **D6** | 2026-12-29 | Until the switch the old tool stays the one in use, and it is changed only for a defect that loses data or is unsafe; such a fix is made in both. The new tool sits beside it, named by no skill, and no release is cut before the last phase. | **Proposed by the planning session.** A half-built state tool must not be live for any project. |
| **D7** | 2026-12-29 | On Windows the new tool takes the same named lock as the old one; on Linux and macOS it locks a file under the state home. The state home is `.keel` in the user's home folder: from `USERPROFILE` on Windows, as now, and `HOME` elsewhere. Stored files keep the old tool's exact bytes. | **Proposed by the planning session.** An installed copy or another person's older keel can write the same project meanwhile, and a shared project's files are committed, so a change of formatting would rewrite every one of them. |
| **D8** | 2026-12-29 | Five phases: reading, writing, the five smaller suites with the three systems, the three larger suites, and the switch with the release. The operator tests the result once, in ordinary use after the release. | **Proposed by the planning session**, reading charter C6 (fewer, fuller builds). The tool is about 645 KB and the eight suites 12,609 lines; one session cannot read either whole and port it, so each is cut in two. |
| **D9** | 2026-12-29 | Amends D3. A command line PowerShell itself refuses to read (an unknown, ambiguous or repeated option, a missing value, one word too many) is outside "the old one's text": the new tool prints PowerShell's first sentence after `KEEL-STATE: ` and exits 1, as the old one does. `-?` prints the list of verbs in place of PowerShell's help page. Every message keel itself writes still matches exactly. **W110.1-C4 as amended:** its text, and for these command lines "no difference" is judged on the exit code and that first sentence, with the line breaks PowerShell put in it for the console's width removed; `-?` is left out of the comparison. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-29, approving option 1 put to them on this point ("proceed with recommendation"); copying PowerShell's error layout was offered. The rest of that layout names a script path, a position and a category, and no tracked file of keel outside its plans and records reads it. |
| **D10** | 2026-12-29 | Extends D9 to an error PowerShell raises inside the old script while it reads damaged stored data (a date that is none, an empty file, a file that is not JSON): the new tool prints PowerShell's whole message after `KEEL-STATE: ` and exits 1, as the old one does, without the script path, position and category around it. **W110.1-C4 as amended:** as D9 has it, and for these errors too "no difference" is judged on the exit code, the standard output and that whole message, with the line breaks PowerShell put in it for the console's width removed. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-29, approving option 1 put to them on this point ("proceed with recommendation"); copying PowerShell's block was offered. The block describes the inside of the old script, which the new tool does not use. |
| **D11** | 2026-12-30 | Amends D3. The two tools need not agree on input that nobody working normally meets: a difference that no command of keel's skills and no person working normally could meet is a known limit, not a fault, and is listed in the changelog. **W110.1-C4 as amended:** as D9 and D10 have it, and a difference between the two tools fails the check only if a command keel's own skills give, or a person working normally, could meet it; any rarer one is listed in the changelog as a known limit. The fresh verifier, not the implementer, judges which it is, lists every case it judged rarer with its reason, and the operator sees each one before approving the push. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-30, approving option 1 put to them on this point ("proceed with recommendation"); keeping the strict rule, and stopping, were offered. Five rounds of checking each found rarer differences than the last; the strict rule has no natural end, since the old tool also answers for everything PowerShell itself does. |
| **D12** | 2026-12-30 | Amends D3 and D11, for W110.1's last check. **(a)** For a project on a network share the new tool prints the plain path as its root, names the branch checked out, and reads a project there that shares its progress; the old tool prints PowerShell's long form, says `unknown`, and stops at exit 90. These are named known limits, not faults. **(b)** The closing check of W110.1 re-runs its nine checks and tests the three repairs made after round 7 (a `-Path` of dots ending in a separator, `list` marking a project on a share as missing, an act log's `Produced:` piece over 255 characters); a fault in either still fails. **W110.1-C4 as amended:** as D9, D10 and D11 have it, and any other new difference, one a person could meet included, goes on the list `## Carried to the next phase` of W110.1's `verify-report.md` instead of failing the check; W110.2-C7 settles that list. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-30, approving option 1 put to them on this point ("proceed with recommendation"); keeping D11 unchanged, copying the old tool on shares, and stopping were offered. Two rounds under D11 each found new narrow differences, and nothing uses the new tool before W110.5. |
| **D13** | 2026-12-30 | Amends D12(b), for the round after round 8. **W110.1-C4 as amended:** it fails only if the comparison script reports a difference, or the repaired count of a name's length (an emoji counts as two, as Windows counts it) is wrong in a way a person could realistically meet. Any other difference goes on the list `## Carried to the next phase`, which W110.2-C7 settles; one too rare to matter is listed as rarer, as D11 has it. The other eight checks are unchanged. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-30, approving option 1 put to them on this point ("proceed with recommendation"); leaving the count as it was, and stopping, were offered. Round 8 failed on this one count alone, in a case its checker called very unlikely. |
| **D14** | 2026-12-31 | Amends D11, for W110.2 only, and settles its open points. **(a) The bound:** a difference between the two tools in what is stored, or in what is sent through git or gh, fails however rare it is. For any other difference D11 stands: it fails only if a command keel's own skills give, or a person working normally, could meet it; the fresh verifier judges which, lists each rarer one with its reason, and the operator sees each before approving the push. D9, D10 and D12 stand. **(b)** The seven differences for a project on a network share that the changelog of keel-workflow 0.97.0 lists stand as known limits, the seventh (`handoff`, `add-repo` and the recorded fingerprints work there) being one in what is stored. **(c) W110.2-C1 as amended:** its text, and the row `G1-CONTROL-gh-missing-text-matched-in-process` of outward-guard may be set aside too, the comparison script's `signals-push -Apply` case with no gh standing in for it. **(d)** W110.2-C8 is added. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-31, approving option A put to them on these points ("proceed with reommendation"); keeping D11 exactly, and changing any of the points, were offered. A wrong stored record is trusted by every later session, and this phase writes them. |
| **D15** | 2026-12-31 | Amends D14(c). **W110.2-C1 as amended:** as D14(c) has it, and the scratch copy of outward-guard may be edited for one thing more: to keep Python's own folder on the path that suite empties to hide gh, as long as gh stays hidden and no assertion changes. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-31, approving option A put to them on this point ("proceed with your recommendation"); not allowing it, which would set the rows on that path aside or need another way to find Python, was offered. The new tool cannot start without Python, and round 1's checker judged the edit harmless. |
| **D16** | 2026-12-31 | Amends D14(a). The limit on damaged stored data that the changelog of keel-workflow 0.96.0 states covers writing too: where a stored value has a shape no command of either tool stores (a list or an object in place of a single value, a value of another type in place of a list or an object, a list inside a list, an entry without its id) or is one of the texts that limit names, the two tools may store something else, or one may refuse where the other goes on. The changelog of 0.97.0 says so. A sound stored file keeps D14(a) whole. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-31, approving option A put to them on this point ("proceed with your recommendation"); keeping the strict rule for damaged files, and a new tool that refuses to write to one, were offered. The strict rule protects real projects, whose files no command damages; a refusal is worth taking up once the new tool has taken over. |
| **D17** | 2027-01-01 | Amends D14(a). The new tool reads and writes dates in the ordinary (Gregorian) calendar whatever region Windows is set to. Where Windows uses another calendar (Thai, Saudi, Persian), what the two tools store, accept or show as due may differ; where its language is Turkish or Azerbaijani, a text check that ignores letter case may treat an `i` differently. The changelog of 0.97.0 names both as known limits, and a difference from either cause does not fail W110.2-C8. Everywhere else D14(a) stands. | **Decided by the operator**, Yasin Khan (p-3f0f), 2027-01-01, approving option A put to them on this point ("proceed with your recommendation, keep ordinary dates"); copying the old behaviour exactly was offered. Measured on the old tool: with the Thai setting a phase due 2027-02-01 is shown overdue on 2026-12-31 and a project's creation date is stored as 2569-12-31; with the Saudi one that due date is refused; with the Persian one the creation date is 1405-10-10. Copying that would make due dates useless there. |
| **D18** | 2027-01-01 | Amends D14(a), for W110.2's last check. On a sound stored file, a difference between the two tools in what is stored, or in what is sent through git or gh, fails W110.2-C8 if a command keel's own skills give, or a person working normally, could meet it; or, however rare, if the new tool loses or misplaces data, or sends what it should not. Any other such difference is listed by the fresh verifier with its reason, and the operator sees each before approving the push. D9, D10, D12, D16 and D17 stand. The four differences round 5 found are repaired, and one more check is allowed. | **Decided by the operator**, Yasin Khan (p-3f0f), 2027-01-01, approving option A put to them on this point ("proceed with recommendation"); repairing the four, keeping D14(a) and allowing up to two more checks, and repairing nothing, listing the four and allowing one short check, were offered. Five rounds each found rarer differences than the one before, the last round's likeliest being a file named `aux.txt`. |
| **D19** | 2027-01-01 | Amends D18's last sentence, and settles the round after round 6. `forward.ps1` is repaired so that a command it could not hand on never ends with exit 0, and one more, short check is allowed. It covers that script and the eight old suites run through it (W110.2-C1), the commit check (W110.2-C6), and W110.2-C8 for that script alone. For W110.2-C2, C3, C4, C5, C7 and the rest of C8 round 6's results stand as long as no Python file of the package and neither comparison script has changed since, which the check confirms. A command line longer than Windows allows is refused and named in the changelog as a known limit. | **Decided by the operator**, Yasin Khan (p-3f0f), 2027-01-01, approving option A put to them on this point ("proceed with recommendation"); finishing now with the repair required before the switch, and repeating the full check, were offered. The fault loses a text while reporting success, and the last full check took nearly three hours, most of it on code this repair does not touch. |
| **D20** | 2027-01-01 | Amends D18 and D19 on `forward.ps1`. **(a)** What that script does wrong no longer fails W110.2-C8: nothing calls it before the switch. The changelog of 0.97.0 lists its known faults and says that it is not to be used yet. **(b)** It is redesigned in W110.5, before it takes the old path: it hands the words on by another way than the command line, and its own check, W110.5-C9, must pass before the switch. **(c)** One brief check closes W110.2: that the changelog's text on the script is true, that nothing in the product but that text changed since round 7, and W110.2-C6. For the other checks the results of rounds 6 and 7 stand. | **Decided by the operator**, Yasin Khan (p-3f0f), 2027-01-01, approving option A put to them on this point ("proceed with recommendation"); redesigning the script first, and patching it once more, were offered. Three checks in a row found faults in it, most from how Windows passes text to a program, while the Python tool passed. |
| **D21** | 2027-01-01 | Amends D20(a) and (c). The changelog's list of `forward.ps1`'s faults need not be complete, and says so. One last brief check closes W110.2: it fails W110.2-C8 only if something the changelog says of that script is false, or if anything in the product but that text changed since round 8; a fault the list leaves out is reported and does not fail. W110.2-C6 is run again; for the other checks the results of rounds 6 and 7 stand. | **Decided by the operator**, Yasin Khan (p-3f0f), 2027-01-01, approving option A put to them on this point ("proceed with recommendation"); going on with the text unchanged, and taking the script out of the release, were offered. The warning not to use the script is what protects people, and the redesign replaces it. |

## 4. Phase table

| Phase | Scope | Actor | Repos | Due | Answer lands | Enact step |
|---|---|---|---|---|---|---|
| **W110.1** | The new tool's foundation and its reading half: the Python package in modules, the launcher for Windows, Linux and macOS, the forwarding script, both state layouts read, the calls to git and gh with the outward block, every verb and form that only reads, and a script that compares old and new | agent | keel | - | the package and launcher under `plugins/keel-workflow/skills/keel-orchestrator/wrappers/`; `scripts/compare-state-tools.py` | push to `main` |
| **W110.2** | The writing half: every verb that changes state, signals, items or `keel.json`, the locks, what is sent through git and gh, and the eight old suites passing against the new tool on Windows | agent | keel | - | the same package; the suites' results in the verify report | push to `main` |
| **W110.3** | The five smaller suites ported to Python (concurrent-writes, dispatch-check, items, outward-guard, quarantine), and GitHub running them on Windows, Linux and macOS | agent | keel | - | `scripts/tests/`; `.github/workflows/suites.yml` | push to `main`; read GitHub's run |
| **W110.4** | The three larger suites ported to Python (ordered-plan, shared-progress, signal-judgement), passing on the same three systems | agent | keel | - | `scripts/tests/` | push to `main`; read GitHub's run |
| **W110.5** | Structured input and output on every verb, short output by default, every caller switched, the old program and its eight PowerShell suites removed, the documents corrected, and the release | agent | keel | - | the package; the skills' command lines; `README.md`, `GETTING-STARTED.md`, `CONTRIBUTING.md`, `CHANGELOG.md`; a release tag and the `release` branch | push to `main`; read GitHub's run for that commit; then push the tag and `release` |

**Run order: W110.1, W110.2, W110.3, W110.4, W110.5**, numeric order: writing builds on reading; the suites are
ported once the whole tool passes the old ones; and nothing is switched, shortened or removed until the ported
suites have passed on all three systems.

**The next runnable phase is W110.1.**

## 5. Phases in detail

Three terms used below. **The old tool** is `keel-state.ps1` as commit 9222838 holds it. **The forwarder** is the
small script of D5; during W110.1 to W110.4 it lives in the package's folder under another name, and a scratch copy
of the repository puts it at the old path. **The comparison script** runs one command through both tools on
two identical scratch copies of a state home and project, and reports any difference in exit code, printed text or
stored bytes, after replacing times and generated ids.

**Every phase that changes a file under `plugins/`** reads `DESIGN-CHARTER.md` in full first and answers its eleven
questions in its plan, and its commit carries the `CHANGELOG.md` entry, the version in the plugin's `plugin.json` and
in `.claude-plugin/marketplace.json`, and the two rebuilt inventories, as `CONTRIBUTING.md` requires. No tag is cut
before W110.5.

**Delivery record of W110.0** (planning): `progress/phases/W110.0/artifacts/delivery-record.md`

**Delivery record of W110.1** (the reading half): `progress/phases/W110.1/artifacts/delivery-record.md`

**Delivery record of W110.2** (the writing half): `progress/phases/W110.2/artifacts/delivery-record.md`

**Delivery record of W110.3** (the smaller suites, on three systems): `progress/phases/W110.3/artifacts/delivery-record.md`

### Phase W110.1 - the foundation and the reading half

Builds the package beside the old tool, in modules by subject (options, paths and project resolution, the two
state layouts, the plan walk, printing, one module per family of verbs). No module holds more than 1,500 lines. The
launcher is a shell script and a `.cmd` of one name; each finds a Python of the lowest version or later and, when
there is none, says so in one line and exits 90. Compiled files are kept out of the plugin folder.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | the package in modules | W110.1-C1 |
| R2 | the launcher for the three systems | W110.1-C2 on Windows; **uncovered** on Linux and macOS until W110.3-C3, since nothing here runs them |
| R3 | the forwarding script | W110.1-C3 |
| R4 | both state layouts read | W110.1-C4, W110.1-C5 |
| R5 | every verb and form that only reads | W110.1-C4 |
| R6 | the comparison script | W110.1-C6 |
| R7 | the calls to git and gh with the outward block | W110.1-C4, W110.1-C8 |
| R8 | the lowest Python version settled (D1) | W110.1-C9 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W110.1-C1** - Every `.py` file of the package is 1,500 lines or fewer by `wc -l`, and imports nothing outside
  the standard library: run with `python -I -S`, every module imports. Broken instrument: a planted
  `import requests` in a scratch copy must make the same command exit non-zero.
- **W110.1-C2** - On Windows the launcher runs `resolve` from Git Bash and from PowerShell with exit 0 and the same
  text, from a folder whose path holds a space; with every Python hidden from it, it exits 90 and its one line names
  the version needed; and after ten calls `git status --short --ignored` lists nothing new under `plugins/`. Broken
  instrument: with Python visible the hidden-Python command exits 0.
- **W110.1-C3** - Through the forwarder, these reach the new tool unchanged: an argument holding spaces, double
  quotes, a trailing backslash, an empty string, a line break and a non-ASCII letter, and the forms `-Phase:W1.1`,
  `-phase` and `-Pha`. Decided by the tool echoing what it parsed, compared with what was sent. Broken instrument: a
  forwarder passing `$args` straight through is run on the same list, and what it changes is recorded.
- **W110.1-C4** - The phase's plan lists every verb and form that writes nothing, taken from the old tool's
  source. For each, the comparison script reports no difference on a fixture of each state layout, and on a refusal
  of each verb that has one. Broken instrument: W110.1-C6.
- **W110.1-C5** - For every project `list` shows on this machine whose folder exists, `status`, `tree`, `order` and
  `goal-coverage` give the same exit code and text from both tools, run in a scratch copy of its state folder and of
  the parts of its project folder these verbs read (`keel.json`, and `progress/` and `plan/` where it has them). The
  record states how many projects of each state layout were compared, how many runs exited 0, and how many projects
  were left out and why; at least one project of each layout must exit 0 on all four. Only counts are recorded,
  never a project's name. The remote is not read (`KEEL_OUTWARD=block`). Broken instrument: W110.1-C6.
- **W110.1-C6** - The comparison script reports a difference for each of three planted faults in a scratch copy of
  the new tool: a changed exit code, one changed word of output, and one changed byte in a stored file. Broken
  instrument: it reports none.
- **W110.1-C7** - Covers no requirement; it bounds the phase (from D6): the old tool's file is byte-identical to
  commit 9222838's, no file under `plugins/` outside the new package names the new tool, and
  `scripts/check-suite-docs.ps1` exits 0 on the staged change. Broken instrument: the
  same search, run for `keel-state.ps1`, finds the skills that name it.
- **W110.1-C8** - Every process the package starts goes through one function, which holds the outward block
  (`KEEL_OUTWARD`): a parse of the package's source finds no other use of `subprocess`, `os.system`, `os.popen`,
  `os.exec*` or `os.spawn*`; and with the block set, a fake gh first on the path is never called by a preview of
  `signals-push` or `signals-relink`. Broken instrument: a call planted in a scratch copy is found, and with the block
  off the fake is called.
- **W110.1-C9** (from D1) - W110.1-C4 passes when the package is run by the lowest Python version the launcher accepts,
  unpacked in a scratch folder for this check. Where that version cannot be had, the floor is raised to the lowest that
  can, and D1 gains a dated row. Broken instrument: a scratch module using a statement newer than the floor fails to
  import under it.

**Repos:** keel
**Due:** -
**Enact:** push to `main`. **Reversible:** full · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - PowerShell's argument rules and its JSON formatting have to be reproduced exactly
**Out of scope for this phase:** any verb that writes; any change to the skills

### Phase W110.2 - the writing half

Ports every remaining verb. The stored bytes stay as the old tool writes them (D7), and what it sends
goes through the one function W110.1 built. The old suites are then run against the new tool in
a scratch copy of the repository, with the forwarder at the old path.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | every verb that changes state, signals, items or `keel.json` | W110.2-C1, W110.2-C2, W110.2-C8 |
| R2 | the locks | W110.2-C3 on Windows; **uncovered** on Linux and macOS until W110.3-C5, since nothing here runs them |
| R3 | what is sent through git and gh | W110.2-C1, W110.2-C4 |
| R4 | the eight old suites passing against the new tool on Windows | W110.2-C1 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W110.2-C1** - In a scratch copy of the repository with the forwarder at the old path, each of the eight old
  suites passes every row but those set aside. A row may be set aside only if it reads the old tool's source or calls
  it inside the suite's own process; each is listed by name in the plan with the new check that asserts the same
  thing. The scratch copy of a suite is edited for two things only: to leave out the rows set aside, and, where the
  suite copies the tool's one file elsewhere, to copy the package with it; the edits are kept as a patch in the
  phase folder. The number of rows run is recorded beside the number the old tool gets. Broken instrument: the same
  suites run with a forwarder that always exits 0 and prints nothing must fail, each of them.
- **W110.2-C2** - The verbs in the new tool's own table equal those of the old source's main switch, both ways, and
  running each on the new tool with no options never answers that the command is unknown; a made-up verb exits 90.
  Broken instrument: in scratch copies, a verb removed and a verb added each show up as a difference.
- **W110.2-C3** - On one scratch project, 20 rounds of an old-tool write and a new-tool write released together
  leave all 40 entries stored, or a refusal at exit 89 for each one missing. Broken instrument: the same rounds with
  the new tool's lock and its hash check switched off in a scratch copy; what is lost is recorded, and if nothing is
  lost the check is INCONCLUSIVE.
- **W110.2-C4** - W110.1-C8's parse holds over the whole package, and with the block set a fake gh is called by none of
  the verbs that send. Broken instrument: as there.
- **W110.2-C5** - Covers R1 for a project in flight: on a scratch project of each layout, a phase taken by the old
  tool to `verify` is taken on to `delivered` by the new one with nothing re-entered, and the old tool then reads
  the result with the same `status` as the new. Broken instrument: W110.1-C6's planted stored byte.

- **W110.2-C6** - Covers no requirement; it bounds the phase: `scripts/check-suite-docs.ps1` exits 0 on the staged
  change. Broken instrument: the same change staged without its `CHANGELOG.md` entry is refused.
- **W110.2-C7** - Added 2026-12-30 under D12. Each entry of the list `## Carried to the next phase` in
  `progress/phases/W110.1/artifacts/verify-report.md` is settled: its exact line, run on both tools, no longer
  differs, or the changelog's known limits name it and the operator has approved that limit. An empty list passes.
  Broken instrument: the same line run on the package as W110.1 delivered it shows the difference.
- **W110.2-C8** - Added 2026-12-31 under D14. `scripts/compare-state-tools.py` reports 0 differences, its writing cases
  included, and a writing case in which the old tool refuses every command is itself reported. Any difference found
  beyond the script is judged as D14(a) has it (as amended by D16 to D21). Broken instrument: `--self-test` reports
  each fault it plants in a writing verb.

**Repos:** keel
**Due:** -
**Enact:** push to `main`. **Reversible:** full · **Observable:** yes
**Waiting risk:** none
**Risk:** high - this is the half that can lose data; the old tool stays in use until W110.5
**Out of scope for this phase:** shorter output; Linux and macOS

### Phase W110.3 - the smaller suites, and the three systems

Ports five suites to Python's own `unittest`, keeping each row's name. Fakes of git and gh become small Python
programs that work on all three systems. A row that holds the Windows lock by name holds the file lock on the other
two. The GitHub workflow gains a job for the ported suites on Windows, Linux and
macOS, beside today's.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | concurrent-writes ported | W110.3-C1, W110.3-C2 |
| R2 | dispatch-check ported | W110.3-C1, W110.3-C2 |
| R3 | items ported | W110.3-C1, W110.3-C2 |
| R4 | outward-guard ported | W110.3-C1, W110.3-C2 |
| R5 | quarantine ported | W110.3-C1, W110.3-C2 |
| R6 | GitHub running them on the three systems | W110.3-C3, W110.3-C5 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W110.3-C1** - For each of the five suites, every row name the old suite prints is printed by the ported one, or
  is listed in the plan with its replacement or the reason it cannot apply; the two lists are compared by a script.
  Broken instrument: one row deleted from a scratch copy of a ported suite is reported.
- **W110.3-C2** - The five pass on Windows, and each fails on a scratch copy of the tool holding one fault chosen
  for that suite, named in the plan. Broken instrument: a suite that passes on its fault.
- **W110.3-C3** `post-enact`: GitHub runs the workflow only on what has been pushed. - The workflow run for the
  pushed commit shows the ported suites passing on Windows, Linux and macOS, on the lowest Python version of D1 and
  on the newest. Broken instrument: a job that ran no test; the log's count of tests is recorded for each system and
  is not zero.
- **W110.3-C4** - Covers no requirement; it bounds the phase: the ported suites touch no real state. After a full
  run on this machine no file under `%USERPROFILE%\.keel` has changed, by a hash taken before and after. Broken
  instrument: a file planted under a scratch home changes the same hash.
- **W110.3-C5** `post-enact`: only GitHub's machines run these systems. (from D7) - On Linux and on macOS, a ported
  row runs 20 rounds of two writers released together and finds all 40 entries, and another holds the lock past the
  wait and gets exit 89 with nothing written. Broken instrument: the same run includes a row that switches the lock off
  in a copy and expects exit 0 where the held lock gave 89.

**Repos:** keel
**Due:** -
**Enact:** push to `main`, then read GitHub's run. **Reversible:** full · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - this is the first time the tool runs on Linux and macOS; a repair there needs another push
**Out of scope for this phase:** removing the old suites

### Phase W110.4 - the larger suites

The same for ordered-plan, shared-progress and signal-judgement. Several of their rows run an older keel release as
a second writer; those releases are PowerShell, so such rows run on Windows only and say so when skipped.

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | ordered-plan ported | W110.4-C1, W110.4-C2 |
| R2 | shared-progress ported | W110.4-C1, W110.4-C2 |
| R3 | signal-judgement ported | W110.4-C1, W110.4-C2 |
| R4 | the three passing on the same three systems | W110.4-C3 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W110.4-C1** - As W110.3-C1, for these three suites. Broken instrument: as there.
- **W110.4-C2** - As W110.3-C2, for these three suites, with three faults each. Broken instrument: as there.
- **W110.4-C3** `post-enact`: GitHub runs the workflow only on what has been pushed. - The workflow run for the
  pushed commit shows all eight ported suites passing on the three systems, with the rows skipped on Linux and macOS
  counted and each one a row that runs an older PowerShell keel. Broken instrument: as W110.3-C3.

**Repos:** keel
**Due:** -
**Enact:** push to `main`, then read GitHub's run. **Reversible:** full · **Observable:** yes
**Waiting risk:** none
**Risk:** medium - 9,185 lines to port; a session that cannot finish stops at a whole suite and hands back
**Out of scope for this phase:** the dashboard's suites

### Phase W110.5 - short output, the switch and the release

Adds D4's options, then shortens four defaults, each with `-Full` for today's: `status` lists unfinished phases and
counts the delivered; `tree` gives a finished workstream one line; `signals` gives each open signal one line and
counts the rest; the help lists the verbs, and `help <verb>` explains one. The lines the dashboard and the
session-start hook read keep their wording, and the dashboard's session reader learns the two structured forms, which
carry neither `-Phase` in the command nor a `KEEL:` line in the result. Every line that runs or names the tool is switched: the skills and templates, the
dashboard, the session-start hook, the plugin gate, the measuring script and the commit check. The old program and
its eight suites are removed, and the forwarder takes the old path (D5).

**The requirements this phase is asked to produce, enumerated:**

| # | Requirement | Covered by |
|---|---|---|
| R1 | structured input and output on every verb | W110.5-C1 |
| R2 | short output by default | W110.5-C2 |
| R3 | every caller switched | W110.5-C3, W110.5-C4 |
| R4 | the old program and its eight PowerShell suites removed | W110.5-C5 |
| R5 | the documents corrected | W110.5-C6 |
| R6 | the release | W110.5-C7 |
| R7 | the dashboard's session reader reads the two structured forms | W110.5-C8 |
| R8 | the forwarder redesigned before it takes the old path (added 2027-01-01 under D20) | W110.5-C9 |

**Actor:** agent

**Checks - each must be able to fail:**

- **W110.5-C1** (from D2, D4) - For every verb, `-Json` prints one JSON document and nothing else, on a success and on
  a refusal; outside the four forms D4 names, the document's exit code equals the process's; and a call given its
  options by `-Input -` stores the same bytes as the same call given them as arguments. On a success `status -Json`,
  `status -Report`, `list -Json` and `resolve -Json` differ from the old tool's in nothing but times and generated
  ids. Broken instrument: a stray printed line in a scratch copy fails the parse.
- **W110.5-C2** - On a copy of this project at commit 9222838 with the remote not read: `status` prints 2,500 bytes
  or less, `tree` 10,500 or less and the help 2,500 or less; on the signal suite's fixture `signals` prints at most
  200 bytes for each open signal and 400 besides; with `-Full` each prints what the old tool printed; and `tree`
  takes 2 seconds or less, median of five on this machine. The old tool, measured on the live project on 2026-12-29:
  4,598, 21,811 and 10,227 bytes, and 6.5 seconds or more. The limit for `tree` rests on its output of that day with the
  phase lines of finished workstreams dropped: 9,673 bytes. Broken instrument: the old tool fails each of the limits.
- **W110.5-C3** - Every tracked file outside the records paths, `CHANGELOG.md` and the forwarder that names
  `keel-state.ps1` is listed in the plan with its reason to keep it; no other does. By `git grep -l`, whose count at
  commit 9222838 is recorded beside it. Broken instrument: that earlier count is not zero.
- **W110.5-C4** - The remaining PowerShell suites pass through `scripts/check-suite-docs.ps1 -Strict`, the
  dashboard's three among them, and the session-start hook prints its open-signal line on a fixture with one open
  signal. Broken instrument: the hook prints no such line on a fixture with none.
- **W110.5-C5** (from D5) - `keel-state.ps1` is 100 lines or fewer and holds no verb of its own; the eight
  PowerShell suites are gone; the ported eight pass; and `status`, `record-verdict` and `handoff` run through the old
  path on a scratch project with the same result as through the launcher. Broken instrument: with the forwarder
  absent the same calls fail.
- **W110.5-C6** - `README.md`, `GETTING-STARTED.md` and `CONTRIBUTING.md` each name Python and its lowest version
  as needed; the first two say that the state tool runs on the three systems and that keel as a whole still needs
  Windows; and every command shown in the three that runs the tool exits as the text says. Broken instrument: the
  three files at commit 9222838, where a search for `python` without regard to case finds none.
- **W110.5-C7** `post-enact`: the tag, the branch and GitHub's run exist only after the push. - The release tag, the
  `release` branch and `main` name one commit on the remote by `git ls-remote`, and GitHub's run for it had passed on
  the three systems before the tag was pushed. Broken instrument: `git ls-remote` for a tag that does not exist prints nothing.

- **W110.5-C8** - On a fixture transcript holding one gate move sent four ways (options as arguments or by `-Input -`,
  each with and without `-Json`), the dashboard's session reader reports the same phase and gate for all four. Broken
  instrument: the reader at commit 9222838 reports only the first.
- **W110.5-C9** - Added 2027-01-01 under D20; it passes before the switch is pushed. Through the redesigned forwarder, by
  `powershell.exe -File` and typed in a session, each of these is stored as the old tool stores it: a text of 40,000
  characters, one ending in a backslash and a line feed, `--%` alone, and the words of W110.1-C3. A command the tool refuses,
  and a Python that does not start, never ends with exit 0, also where the caller has its own `$LASTEXITCODE`; what
  cannot be handed on is refused and says so. Broken instrument: the forwarder as W110.2 delivered it fails on the first
  three texts and on the caller's own `$LASTEXITCODE`.

**Repos:** keel
**Due:** -
**Enact:** push to `main`; read GitHub's run for that commit, which must have passed; then push the tag and `release`
with `scripts/keel-release.ps1`. **Reversible:** partial - a published release
can be followed by another, not withdrawn from machines that took it · **Observable:** yes
**Waiting risk:** none
**Risk:** high - from the push, every project on every updated machine uses the new tool; a machine with no Python
gets one line saying so and keel does not run there until it is installed
**Out of scope for this phase:** rewording the skills beyond their command lines (W111)

## 6. Out of scope

- The index script, the dashboard, the hooks and the commit check in another language: E5's area on the rest of
  keel's PowerShell, decided at W109.2.
- A tool server: not doing (D2).
- Codex CLI: W111.

## 7. Open questions

- Whether Python 3.9 can be run on GitHub's macOS machines. W110.1 settles the lowest version; W110.3 meets it.

## 8. Process lessons

## 9. Was it worth it
