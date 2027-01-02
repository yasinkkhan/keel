# W110.3 grounding

Taken 2027-01-01, at commit 961e336, which is also what `git ls-remote origin refs/heads/main` answers.

Measured:

- `keel-state.ps1 resolve`: project keel, exit 0. `status`: exit 0, next W110.3 with its brief, no line about the remote.
  `repos`: one declared repo, `keel`, on branch main as declared. `keel-index.ps1`: exit 0, the index matches.
- Nothing under `plugins/`, `scripts/` or `.github/` changed after ad9f19b, the commit the prompt measured.
- The package: 44 files, 10,635 lines. The five suites: 795, 537, 702, 949 and 441 lines. All as the prompt says.
- GitHub's run 53185170788, for the W110.2 commit, succeeded in 1 h 28 min. It was unfinished when W110.2 was delivered.
- Read whole: `DESIGN-CHARTER.md`, `CONTRIBUTING.md`, `CHARTER.md`, `suites.yml`, the spec, the prompt, the five old
  suites, and of the package: main, cli, locks, proc, paths, files, binding, binding_write, write_item, both launchers and
  the path functions of psrules.
- The spec's open question, whether GitHub offers Python 3.9 on its macOS machines: yes by the manifest that
  `actions/setup-python` reads (`actions/python-versions`, versions-manifest.json). macOS arm64 has 3.9.13 and x64 up to
  3.9.25; Windows x64 has 3.9.13; Linux has up to 3.9.25. The newest stable version there is 3.15.3. The run itself confirms.
- This machine has Python 3.14 and 3.13, and no WSL, Docker or podman: Linux and macOS can be tried on GitHub only.
- The instructions of the prompt, re-taken: every path it names exists; `gh` is logged in and reads runs; the facts
  behind its warnings on `USERPROFILE`/`HOME`, `PATHEXT` and `KEEL_OUTWARD` are in `paths.py` and `proc.py` as it says.

Not read: the other package modules in full (the verbs the five suites call are exercised by the suites themselves), the
three suites of W110.4, `forward.ps1` (out of scope), and the records of workstreams before W110.
