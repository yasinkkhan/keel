# Contributing to keel

## Reporting a problem, and pull requests

**Issues are welcome, and so are forks. Outside pull requests are not taken for now.** Open an issue
on this repository for a problem, a question or an idea, or send one from inside a keel project as a
signal (see "Reporting a problem or suggesting a change" in `GETTING-STARTED.md`). Fork keel and
change your copy as you like, under the MIT licence.

A pull request opened from outside is read as a report: what it changes is taken as a description of
the problem, and the pull request itself may be closed with a note saying where the report went.
Fixes are made in keel by its maintainer, by the process below. That matches the design charter's
P26, in which a fix comes back as a pull request authored in keel itself.

## Why so little process

keel has one maintainer, who proposes and reviews every change. So there is no review
ritual and no precedent log. What replaces them is `DESIGN-CHARTER.md`, read live before every
plugin change, and `scripts/check-suite-docs.ps1`, which refuses the commit when the docs did not
move with the change.

## The change process

1. **Read `DESIGN-CHARTER.md` in full, this session.** The repo-local `PreToolUse` gate blocks
   `plugins/**` edits without it. Reading it afterwards to satisfy the gate defeats the point.
2. **Answer the eleven questions** at the end of the charter, in writing, in the conversation. Any
   "yes" is a red flag, not a blocker - it means say why anyway.
3. **Make the change.**
4. **Move the docs with it**: `CHANGELOG.md` entry, version bump in BOTH
   `plugins/<name>/.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json` (not again for
   a plugin already bumped since the last release while the marketplace version is not yet tagged;
   see below), and `powershell -File scripts/gen-suite-docs.ps1 -Write` for the README inventory.
5. **Commit.** The pre-commit hook runs the validator on staged files. The pre-push hook runs every
   check except the suites, in seconds; a push to `main` that changes code runs the suites on
   GitHub (see "Pushing").

- A changelog entry says what changed and why, in general terms; which piece of work produced it
  belongs in that work's records, since the product's files state each rule in general terms.
- A plugin's bump is measured from the last release, the newest `v*` tag reachable from `HEAD`
  (`git describe --tags --abbrev=0 --match 'v*'`). While the marketplace version at `HEAD` has no
  `v<version>` tag and the plugin's version at `HEAD` differs from its version at that tag (`git
  show <tag>:plugins/<name>/.claude-plugin/plugin.json`), the plugin already carries the release's
  bump: a further change to it needs its `CHANGELOG.md` entry staged and no manifest. Otherwise the
  change stages a bump in both manifests, and the commit gate refuses it while either is unstaged.
- Before a verify round, re-take every statement in the changelog entry and in the changed skill's
  `SKILL.md` against what was built, the sentences the change did not touch included, since a change can
  make an old sentence false. Example: two verify rounds in a row failed on two `SKILL.md` sentences
  each, while the code passed both times.
- A release note for a detector says what was tested and lists, as known limits, what it does not
  see; never describe the detector in general, which promises more than the tests showed.

## Versioning

Semantic-ish, per plugin:

- **patch** - wording, a clarification, a fix with no contract change
- **minor** - a new verb, a new skill, a widened contract
- **major** - a tightened contract, a removed verb, anything that could strand an in-flight project

A tightening is the one that needs care. Charter P24: contracts widen freely; tightening ships with
a migration and a cited failure, because nothing pins a project to a version. An installed copy
moves when a release is cut and the update commands are run, and from the next session every
project on that machine runs the new version together.

**Fold, don't stack.** Compute the bump against the last release, the newest `v*` tag, never against
the last commit or the working tree: a plugin already bumped since that release, while the
marketplace version is not yet tagged, takes no second bump.

## Releasing

Users and work machines install keel from the `release` branch (README, "Install"). Development
happens on `main`, and `release` moves only when a release is cut. Each release is also tagged
`v<version>`, the version being the marketplace's own, in `.claude-plugin/marketplace.json`.

1. **Land the change on `main` and push it**, with its docs and version bumps. A plugin whose files
   changed carries a new `version`: Claude Code offers an update only when a plugin's version
   changes, so a change without a bump never reaches an installed copy. The marketplace version
   names the release, and there is one release per marketplace version.
2. **Preview**, from the repo root:
   ```
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/keel-release.ps1
   ```
   It refuses, naming why and changing nothing, unless the tree is clean, the branch is `main`,
   `main` is on the remote (read live with `git ls-remote`), GitHub's run of the suites
   (`.github/workflows/suites.yml`) for that exact commit has finished and succeeded, the tag
   `v<version>` does not exist here or on the remote, and the remote's `release` would fast-forward
   to `main`. It prints the run it read. Its header lists the exit code for each. A release waits
   for a green run: while the run is going, wait for it (`gh run watch <id>`); a commit with no run
   (a push GitHub skipped, or one holding only records) gets one with
   `gh workflow run suites.yml --ref main`.
3. **Cut it:**
   ```
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts/keel-release.ps1 -Apply
   ```
   One atomic push moves `release` to `main`'s commit and creates the tag there. The pre-push hook
   runs its quick checks on that push.
4. **Confirm:**
   ```
   git ls-remote origin refs/heads/main refs/heads/release refs/tags/v<version>
   ```
   All three lines carry the same sha.

The README and this file are read from `main` and are not plugin content, so a change to them alone
needs no release.

## Pushing

- Run the pre-push with `PSModulePath` unset (`env -u PSModulePath powershell.exe ...`) until a push
  without it has been measured; a Windows PowerShell child that inherits PowerShell 7's module path
  lacks some cmdlets. Example: a rebuild failed on a hashing cmdlet "not recognized", and a hook
  refused as though the index were stale.
- The pre-push runs `scripts/check-suite-docs.ps1 -PushGate`: every check except the suites, in
  seconds. The suites run on GitHub (`.github/workflows/suites.yml`) after a push to `main`
  that changes a path outside the records paths (`keel.json`, `CHARTER.md`, `plan/`, `record/`,
  `reference/`, `progress/`, and a docs root `keel.json` declares), not after a push holding only
  those; `gh workflow run suites.yml --ref <branch>` runs them on demand. They take about an hour. The
  same workflow runs the Python suites on Windows, Linux and macOS, in minutes.
- Run a new suite, or one that now starts processes or reads system folders, on GitHub's runner from a
  temporary branch before it is pushed to `main`, with the branch's workflow cut to that suite so it
  takes minutes; delete the branch afterwards. A local run cannot show what only the runner lacks.
  Example: a new suite passed every local run and a fresh verifier, then failed on `main`, because the
  runner gives no Documents folder; from a branch, the repair took two runs of under three minutes.
- Read a run with `gh run list --workflow suites.yml` and `gh run view <id>`, and a failure with
  `gh run view <id> --log-failed`. A failed run is answered by a follow-up commit; nothing blocks the
  push it ran after, so read the run before building on it.
- `scripts/check-suite-docs.ps1 -Strict` still runs every check and all the suites by hand, in
  about an hour; give it a long timeout or run it in the background. Example: a push that ran the
  suites was killed at a two-minute timeout before any network work began.

## Adding a skill

The default answer is no (charter P12). Before proposing one, name which existing skill could
absorb it. Every skill's description is always-on in every session and competes for routing
attention with every other, so the marginal skill makes all the others slightly worse at firing.

Check the cost after adding one:

```
claude plugin details keel-workflow@keel
```

## Changing the wrapper

`keel-state.ps1` is the only writer of state, so a bug there is a bug in every project at once.

- **Run it.** Every contract in it was written confidently and three were wrong on first execution.
  A change that has not been executed has not been tested.
- **Test the refusals, not just the successes.** The first test run of this script had every
  refusal passing and every success path broken, which a happy-path test would have called green.
- **Keep it ASCII and 5.1-compatible.** It runs under `powershell.exe -NoProfile`.
- **Widen, do not tighten** (P24). A new required parameter with no default strands in-flight work.

## Writing a suite

The suites under `scripts/` are what `scripts/check-suite-docs.ps1 -Strict` runs: on GitHub after a
push to `main` that changes code, and by hand. A new suite must also pass on GitHub's Windows runner,
where `-Strict` runs under Windows PowerShell 5.1 in a fresh checkout, with no keel state home, no
signal store and no private-names list. A suite is evidence only if each of its rows could fail;
these rules are the ways rows were found unable to.

### The Python suites

The suites of the Python state tool are under `scripts/tests/`, standard library only, and run on Windows,
Linux and macOS with Python 3.9 and the newest. The rules of the sections below hold for them too.

```
python scripts/tests/run.py              every suite, side by side
python scripts/tests/run.py items        one of them
python scripts/tests/faults.py           each suite on a copy of the tool that holds a fault
```

- A suite declares its rows by name and records a result for each in one scenario; a declared row that was
  never recorded fails. `scripts/tests/harness.py` gives the scratch home, the fakes of `gh` and git, two
  writers released together and the held lock; start every command through it, or it can reach the real home.
- A new suite needs a fault in `scripts/tests/faults.py`, with the row that must see it: a suite without one
  is reported there.
- Write a path in a row with `os.path.join`, and skip a row that one system cannot run with its reason, so
  that the log shows the gap.

### Isolation

- A suite works in a scratch home under the temp folder, overriding `USERPROFILE`, and refuses to run
  if that home does not resolve there, so a fixture whose override failed cannot write the real state.
- Before any other row, a harness row proves the fixture's writes land inside the scratch home; a
  fixture writing into the real store would pass every other row.
- Overriding `USERPROFILE` sandboxes keel's state and nothing else; put a fake `gh` first on `PATH`
  that fails loudly if called, so no test reaches a real remote. Example: a fixture following the usual
  pattern could have commented on and closed a real issue.
- Allow an outward call in a test only after checking its destination resolves inside the scratch
  home; one that escapes acts on the real remote.
- A suite that may run from a git hook clears the hook's `GIT_` variables and points `HOME`,
  `GIT_CONFIG_GLOBAL` and `GIT_CONFIG_NOSYSTEM` away from the real ones, or its git calls read the real
  repository and identity; it refuses to run unless git resolves its scratch repository as its own top
  level.
- In a file the history or private-names check reads, build any example id or fixture term at run time
  rather than writing it as a literal, and keep the allowlist to the few examples used on purpose; the
  check reads the suite's own file too.
  Example: a comment explaining the history check, with a refused form as its example, made the check
  refuse its own file. **Check:** `scripts/check-suite-docs.ps1` section 18 refuses a record id, and
  section 16 an entry of the private-names list, in a staged or tracked file, a suite's own comments
  included.

### Cases and controls

- Pair every case with a control on the same input that must behave differently: where the case
  asserts a refusal, the control is a success from the same verb on the same store, so a refusal of
  everything cannot pass.
- Emit a case, its control and a row asserting the two differ from one helper, so a pair cannot be
  added without its discrimination row. Example: two discrimination rows were the literal true, in a
  suite whose header called that row the point.
- Show a suite can fail: mutate the code under test and check that exactly the rows it should fail do,
  then revert. A row that cannot fail is not evidence.
- Show each limb of a case can fail on its own; a comparison against the committed code may exercise
  only one of them.
- Keep control rows for the cases a repair must not change beside the rows it must flip, and re-run
  them with every repair, since a repair can break what already worked. Example: a fix for one arming gap left every new case green and silently made
  the gate unarmable; only the rows that had to keep working caught it.
- Pair an absence assertion with one demanding the thing be present, or deleting the feature passes it.
  Example: deleting a marker from the code left a suite green, because every assertion about it was an
  absence.
- A fixture that asserts on an exit code owes a row in which that code is known to be non-zero, or a
  fixture reading a stale code can never fail.
- A staged-file control must change the file's text from the base commit, or `git add` stages nothing
  and the row passes having read nothing.
- Where a case's control cannot be built, keep the case and label it uncontrolled in its row name, so
  no reader takes it as shown able to fail.
- Name rows so a reader can tell which may pass on the old code (harness rows and controls) and which
  must fail there (cases), so a row passing on the old code is not mistaken for a broken case.

### What a row asserts

- Assert the message as well as the exit code wherever other paths exit with the same code, and expect
  the message a wrong path at that site would print; a bare code is satisfied by a neighbouring path.
- A refusal row also asserts that nothing was written; a verb that wrote half its change before
  refusing still exits with the right code.
- Assert the value of a count, and that it moves by exactly one under a known act, not only that a line
  is there; a line can be present with the wrong number in it.
- Test every output mode that prints a value, not only the one the test happens to call; a repair in
  one mode can leave another wrong.
- Assert what the next reader of an artifact sees, not only the artifact the command wrote; a correct
  file can still be read wrong.
- Match the whole printed line, never a fragment that another line can contain. Example: a row matching
  a file name with an opening bracket also matched a longer name holding it, and failed against correct
  code.
- Make a failing assertion print the value it saw, so the failure can be explained without re-running
  it.
- Where one verb makes several outward calls, assert each one; a case declining one leaves the others
  untested while looking covered.
- Enumerate a script's native calls from its syntax tree: a call through a variable has no command name
  for a text search to find.

### Comparison modes, races and states

- A comparison mode builds its cases from the copy under test, never from the working tree, or two
  identical copies can score differently.
- A control that compares with the committed copy compares the code with itself once the change is
  committed; say so where it is declared, pin a ref that predates the change, and also assert the
  expected text itself.
- When a comparison has several start and end states, write out the table of them before writing the
  rows; a state left out of the table gets no row. Example: two review rounds each found a label
  nobody had tabulated.
- A result that depends on a race is printed as a report, not scored, since it moves between runs.
- Make a race deterministic by pausing a writer at its critical point, for example with a fake `git`
  first on its `PATH`, instead of hoping two processes collide.
- Build a state the current code can no longer create with an older keel, extracted at a pinned ref,
  rather than by editing a state file, which gives a state no keel ever wrote.
- Where a test orders events by timestamps kept to the second, make the later event at least a second
  later, or the two stamps compare equal.

### Couplings, limits and hooks

- A script that reads another script's output, a summary line or a computed name, declares the coupling
  in a comment beside it, and treats an unparseable summary as a failure, never as zero, so a change
  in the other script's wording is found rather than read as a clean result.
- Where a hook parses a script's output, run the hook in the suite rather than imitating its parse; an
  imitation agrees with itself, not with the hook.
- Take a file's line-ending pin from `git check-attr eol`, never by parsing `.gitattributes` by hand.
  Example: a hand-written matcher keyed on one attribute pinned every file, and one keyed on file names
  silently skipped the one pattern with a folder in it.
- A commit-time check reads the staged files only, so drift in an untouched file cannot refuse an
  unrelated commit; the push-time check reads every tracked file.
- A check with nothing to read says so (`NOT CHECKED`) and never passes silently, which would read as
  clean.
- A suite names in its header the cases it does not cover, so no reader takes it as covering them.
- Never write a check demanding a complete list of what a detector cannot see, which can never pass;
  ask that each stated limit be true.
- In a Claude Code hook's payload, `cwd` follows a `cd` or `Set-Location`, while `CLAUDE_PROJECT_DIR`
  stays at the folder the session started in; resolve a command's paths from `cwd`.

## What never goes in this repo

- **State.** It lives under `%USERPROFILE%\.keel\` and is written only by the wrapper.
- **Sensitive material.** Financial documents, identifiers, keys, seed phrases. These live in the
  per-project quarantine outside every repo, redacted at extraction (charter P23).
- **A second backlog.** Signals are the queue. A `TODO.md` here would be a second authority, and it
  would be the one nobody reads.
