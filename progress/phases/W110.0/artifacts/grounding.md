# W110.0 grounding

Taken 2026-12-29 at commit 9222838, working tree clean, in the project folder.

Measured: the items below, each with what it returned.

- `keel-state.ps1 status`, exit 0: `next: W110.0  [plan]`; W100.5, W111 and W109.2 wait on W110.
- `keel-index.ps1`, exit 0: the document index is current.
- `plan/epics/E5_design-reassessed-other-models-voice.md`, read whole: W110's ledger row, D2, D3, D10, D13.
  Its instructions re-taken: the tool's size (`wc -lc`: 10,824 lines, 644,749 bytes) and the suites'
  (`wc -lc scripts/test-*.ps1`: sixteen files) both hold.
- The tool's own help: 48 verbs. `grep -cE '^function '`: 243 functions, in one file.
- Which suites run the tool: eight have it as their subject (concurrent-writes, dispatch-check, items,
  ordered-plan, outward-guard, quarantine, shared-progress, signal-judgement). The headers of two say they
  reach inside it: outward-guard parses its source, concurrent-writes computes its lock name and calls it
  in-process.
- Its shipped callers, by `grep -n keel-state`: the dashboard's server and its session reader (which matches
  the text the tool prints), the session-start hook, and the skills. The index script is coupled to it by
  comment only.
- Time, by a shell timer around each command: `resolve` 773 to 793 ms (three runs), `status` 12.0 and 12.2 s,
  `tree` 6.5 and 7.1 s. Python starting with the modules a rewrite needs: 141 to 143 ms (three runs).
- Python on this machine: 3.14 and 3.13. The Windows Subsystem for Linux is not installed, so nothing here
  runs Linux or macOS; GitHub's hosted machines are the only place those two can be tested.
- `.github/workflows/suites.yml`: one job, on Windows only. Its last run took 1 h 47 min (`gh run list`).
- `DESIGN-CHARTER.md` and `CHARTER.md`, read whole.

Not read: the bodies of the tool's 243 functions and of the suites, beyond the lock, the process call and the
suites' headers - the plan needs their shape, and each build phase reads what it ports. The other projects'
stored states were counted (11 folders), not opened. Whether Python is on the operator's other machines cannot
be read from here and is asked.
