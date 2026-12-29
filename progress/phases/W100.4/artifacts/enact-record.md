# Enact record - W100.4

Reversible: none
Observable: yes

Answered for the act as a whole by its least reversible parts: a pushed tag and five closed issues cannot be
undone. The merge and the push of `main` are reversible in part.

**The approval.** At the human gate on 2026-12-28 the question named each act with its target: the push of
the merged build to `main` on `origin`; the tag `v0.107.0`, created and pushed; and the resolving and closing
of S0176 (issue 11), S0177 (issue 12), S0179 (issue 14), S0180 (issue 15) and S0202 (issue 37) with the five
texts quoted word for word. The recommendation was to approve all of them, and the operator answered
"proceed with recommendatin". That was one answer covering every act, not one answer per act; the session
said so to the operator in its next message and no correction came. A second question, put after GitHub's
suites had failed twice, asked for a third run and the release if it passed, and was answered "proceed with
recommendation".

The acts, in the order they happened (times are this machine's, five hours behind UTC):

1. **The build committed** on the branch `w100.4-build` in the worktree, 2026-12-28: commit `18ab80d`,
   "keel-workflow 0.95.0: the planning and close-out skills at two thirds their size", 28 files, its parent
   `e939c97`. `git diff e939c97 18ab80d` is byte for byte `progress/phases/W100.4/artifacts/changes-keel.patch`
   (`cmp` exit 0, 199,448 bytes), the patch the fourth verify round read.
2. **Merged into `main`** in the project folder with `--no-ff`: commit `2fad9d7`, "Merge the second rebuild:
   keel-workflow 0.95.0, keel-project 0.5.0, keel-surfaces 0.10.0", parents `d87d559` and `18ab80d`. The
   records of the human gate were committed above it as `5f4687f`, "W100.4: the build approved by the
   operator".
3. **`main` pushed to `origin`.** The remote's `main` stood at `d87d559` before the push and at
   `5f4687f851f2e033ad9be9c01693ae438e8a38a9` after it, by `git ls-remote origin refs/heads/main`.
4. **GitHub's suites run** for that commit, run 52433302166. Attempts 1 and 2 ended `failure`, each on one
   case, `C5-case-the-largest-holds-nothing-up` of `scripts/test-dashboard-runner.ps1`, which sets a limit of
   2,000 ms and took 6,164 ms and then 2,723 ms on GitHub's machine. The same suite run in the project folder
   printed 149 cases and 0 failures. The build changes no script and no file that suite reads. The two
   failures were put to the operator, who approved a third run. Attempt 3, on 2026-12-29, ended `success`.
5. **The release**, 2026-12-29: `scripts/keel-release.ps1` previewed (exit 0), then `-Apply` exited 0 and
   printed `RELEASED`. `git ls-remote origin` then read `5f4687f851f2e033ad9be9c01693ae438e8a38a9` for
   `refs/heads/main`, `refs/heads/release` and `refs/tags/v0.107.0`. Before it, `release` stood at `8b67998`.
6. **Five reports resolved and their issues closed**, 2026-12-29: S0176 (issue 11), S0177 (12), S0179 (14),
   S0180 (15) and S0202 (37), each `resolve-signal -As PROMOTED -Addresses defect -CloseIssue` with the text
   approved at the human gate, each exit 0 and each printing `Closed issue`. `gh issue view` then printed
   `CLOSED` for all five, and the approved text of each stands whole in its issue's last comment (a substring
   comparison of the text file against the comment, true for all five). No findings were raised on any
   comment and no clearance was given. Each comment names no one and credits no one; no direction to name a
   person was given. Beside the drafts stood `Proposed lines:` with one sentence for S0176 ("This is a rule
   in prose for the session that plans: nothing refuses a spec whose check names HEAD."), one for S0177
   ("This is a rule in prose for the session that plans: nothing refuses a spec whose check searches its own
   document.") and `Proposed lines: none` for S0179, S0180 and S0202, all shown at the human gate.

Observable: `git ls-remote origin`, `gh run view 52433302166`, `gh issue view <n>`, `keel-state.ps1 signals`.

**The warning about the verify verdict.** The state tool reports that 28 paths moved since the verify verdict.
They are the 28 files of the build arriving in the project folder by the merge, not a repair: the `cmp` in
act 1 shows the committed build is the patch that was verified. Nothing the verifier read was changed after
its report.
