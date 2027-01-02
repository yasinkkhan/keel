# Enact record - W110.3

Reversible: full
Observable: yes

The change can be taken back by a later commit; what was published stays in the public history, and the question said so.

**The first approval, for a trial.** On 2027-01-01 the operator was asked to approve pushing a temporary branch
`try-python-suites` to the public keel repository on GitHub, starting its test runs, pushing repairs to it and deleting it
when the tests pass, and answered "proceed with recommendatin" (as typed), the recommendation being that branch. It held
four commits in turn and no project records. Ten runs were started on it; the last three, 53221805138, 53221808346 and
53221811181, were of its last commit and passed on all six systems. The branch is deleted, here and on `origin`.

**The second approval, for `main`.** At the human gate on 2027-01-01 the question named the acts and their target: pushing
this work to `main` on the same repository, pushing repairs there if GitHub's run shows a failure in it, and pushing this
phase's closing records. The operator answered "proceed with recommendation, push to main".

The acts, in order, all on 2027-01-01:

1. **The change committed**: `6f1585b`, "The smaller suites of the state tool in Python, run on three systems", 17 files.
   `git diff --no-renames 961e336 6f1585b` is byte for byte `progress/phases/W110.3/artifacts/changes-keel.patch`
   (`cmp` exit 0), the patch the verify round read.
2. **The records committed**: `ce08c35`, "W110.3: the smaller suites approved by the operator", 16 files.
3. **`main` pushed to `origin`.** It stood at `961e3362ceb9e847fd7c21475943eced8c68276d` before the push and at
   `ce08c351f0bd549f1c24e7f87b69c70da37a7bc2` after it, by `git ls-remote origin refs/heads/main`.

No repair was needed. The push of the closing records follows the record gate, so it is not described here.

Observable: `git ls-remote origin refs/heads/main`, and GitHub's run 53234379053. No tag and no release were made.
