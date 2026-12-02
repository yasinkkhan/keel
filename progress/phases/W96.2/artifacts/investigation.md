# Investigation - W96.2

**Question:** what makes the four failing suites fail on the runner, and does fetching the history
and tags answer it?

## Findings

1. **The cause reproduces off the runner.** A clone made as `actions/checkout@v4` makes it by
   default (one commit, no tags): `git clone -q --depth 1 --no-tags file:///<this repo's folder>
   <scratch>/shallow`, then `git -C <scratch>/shallow archive v0.94.0 > /dev/null` printed
   `fatal: not a valid object name: v0.94.0` and exited 128: the same message section 21 printed on
   the runner. A full clone (`git clone -q file:///<this repo's folder> <scratch>/full`, which
   fetches every branch and tag) archived `v0.85.0` (exit 0) and `v0.94.0` (exit 0), the oldest and
   one of the newer tags the four suites need.
2. **The tags are on the remote.** `git ls-remote --tags origin` lists `v0.85.0`, `v0.94.0`,
   `v0.95.0` and `v0.96.0` (see grounding). A checkout that fetches them has what the suites archive.
3. **The cost of fetching everything is small.** `git count-objects -vH` here: `size-pack: 9.12 MiB`,
   2740 loose objects counted separately; a full fetch on the runner is a few megabytes.
4. **`fetch-depth: 0` is the documented way to fetch all history and tags** with `actions/checkout`
   (from the action's README as recalled, not fetched this session: *unmeasured here*; the trial run
   on `ci-trial` is the measurement, and C2 and C3 read its result).
5. **No suite file has changed since W96.1's pushed commit.** `git diff --stat 88f0250 HEAD --
   'scripts/test-*.ps1'` printed nothing.
6. **The `actions/checkout` version.** The annotation says Node.js 20 is deprecated and the action is
   *forced* to run on Node.js 24, so `@v4` still runs; changing the version is not needed for a green
   run. Per the prompt it is in scope only if needed or approved by the operator at the plan gate. It
   is left at `@v4` and noted in the delivery record as a follow-up.
7. **Whether anything else is missing on the runner once the tags are there** is unknown until the
   trial run; any further failure is found from that run's log and answered outside `plugins/`, or,
   if its cause is in plugin code, stops the phase (D10).

Positive control: the instrument for "the checkout lacks the tag" was shown to discriminate both
ways on the same tag: the shallow, tagless clone failed `git archive v0.94.0` with exit 128 and the
runner's exact message, and the full clone of the same source archived it with exit 0. If the
instrument were broken (for example the archive failing for an unrelated reason), the full clone
would fail too; it did not. For the absence claim in finding 5, the same command over a range known
to change a suite file, `git diff --stat 12504ad~1 12504ad -- 'scripts/test-*.ps1'`, printed
`1 file changed, 229 insertions(+), 3 deletions(-)`, so an empty output means no change rather than
a broken pathspec.
