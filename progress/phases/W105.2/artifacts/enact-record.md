# W105.2 enact record

Reversible: partial
Observable: yes

Both answered before the act. A release can be followed by a newer one but not recalled from an install that took it.
What shows the result: `git ls-remote origin`, and GitHub's suites run on the commit.

Approved on 2026-12-24, on the question put with the change set: "proceed with recommendation", which was to commit, push to
`main`, wait for GitHub's suites on that commit and, only if they pass, create the tag `v0.103.0` and move `release` to it.
