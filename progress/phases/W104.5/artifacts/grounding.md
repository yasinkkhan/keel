# W104.5 - grounding

Measured: on 2026-12-23 at `f7781f0`, which `git ls-remote origin refs/heads/main` also printed, with a
clean tree. The prompt's "What is already true" was re-taken from the files, each file read whole:

- `web/` and the server hold none of `localStorage`, `addEventListener('key`, `aria-expanded`,
  `@container` or `reviewOn` (`grep -o -F` over the five files, 0 each). The same loop printed 2 for
  `sessionStorage` and 2 for `waitingOn`, so it finds what is there.
- `waitingOn` occurs on one line, in `Set-KdModel` in `keel-dashboard.ps1`; `app.js` never draws it.
  The state tool stores `waitingOn` and `reviewOn` at `set-waiting` and clears both at
  `clear-waiting` and at any `set-stage` other than `waiting` (`keel-state.ps1`, the `Set-Prop` lines).
- Entries under "Next" are text; `renderProject` clears the view and draws it again whenever the
  project's data changes, and that data includes the read times, so a redraw comes about once a minute
  with no change to the plan.
- The address is `#p=<project name>`, built by `fragmentOf`; the page asks `/api/project?name=` and
  `/api/doc?project=` by name.
- `list -Json` gives `quarantine` true, false or null; null when the folder or its `keel.json` cannot be
  read (`Get-ListQuarantine`). `Use-KdList` turns null into false.
- `next` is `{kind, id}` with kind phase, plan or close; `others[]` is `{person, name, text, ids}` where
  the text is an id, "plan W5", "close W5" or words with no id; `unowned[]` is `{kind, id, text}`
  (`Format-DerivedItem`, `Get-OrderNextText`).
- Versions: marketplace 0.101.0, `keel-workflow` 0.93.0, `keel-surfaces` 0.5.0; newest tag `v0.101.0`;
  `git diff --stat v0.101.0 -- plugins scripts` prints nothing, so the tree is the released code.
- `DESIGN-CHARTER.md` read whole this session; `CONTRIBUTING.md`'s change process, "Releasing" and
  "Writing a suite" read; the suite `scripts/test-dashboard.ps1` read whole (1818 lines).

Not read: the other thirteen suites and the rest of `keel-state.ps1` (nothing under
`plugins/keel-workflow/` changes); issue 48 itself (the epic's section 9 places its items and the spec
is the authority); GitHub's runner, which the run after the push reads.
