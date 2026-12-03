# W97.1 grounding - the open signals triaged

Taken 2026-12-03, at keel commit `2088336` (HEAD, equal to `origin/main` by `git ls-remote origin
refs/heads/main`). The working tree was clean apart from `progress/phases/W97.1/run.json`, written by
this phase's `set-stage`.

Measured: `keel-state.ps1 status` (exit 0): next W97.1 with brief `plan/prompts/W97.1-prompt.md`;
"29 open signal(s) filed from this project and not yet triaged in keel; all pushed as GitHub issues";
the handoff for W97.0 marked STALE; W95 waits on W94.

Measured: a Python read of `~/.keel/signals/*.json` (202 files) on field `state`: PROMOTED 133,
REFILED 29, OPEN 29, REJECTED 9, UNREPRODUCIBLE 2. The 29 OPEN are S0174 to S0202, issues 9 to 37 in
id order, each with 0 judgements. Each one's predecessor (the REFILED record whose `refiledInto` names
it) and its last judgement: S0174 S0076 (DEPRIORITISED 2027-01-25 W72.1); S0175 S0084 (DEPRIORITISED
2026-12-07 W72.1); S0176 S0094, S0177 S0097, S0178 S0100, S0180 S0109, S0181 S0110, S0182 S0119 (each
DEPRIORITISED 2027-01-25 W61.1); S0179 S0102 (DEPRIORITISED 2027-01-25 W72.1); S0183 S0130
(DEPRIORITISED 2027-01-25 W64.1); S0184 S0134, S0185 S0135 (DEPRIORITISED 2027-02-22 W72.1); S0186
S0136, S0187 S0138, S0188 S0139, S0189 S0140, S0190 S0141, S0191 S0144 (each DEPRIORITISED 2026-12-07
W72.1); S0192 S0161 to S0202 S0173 (no judgement, eleven). The title, detail and evidence of each of
the 29 were read in full.

Measured: `gh issue list -R yasinkkhan/keel --state open --limit 100 --json number` (exit 0): 9 to 37,
29 numbers, the same set as the stored issue numbers.

Measured (spec D3, the re-take for unchanged files): `git diff --quiet <c> HEAD -- plugins scripts
.claude/settings.json CLAUDE.md DESIGN-CHARTER.md CONTRIBUTING.md CHANGELOG.md .gitattributes .githooks
.github` exits 0 for c = `bf42249` and for c = `bfa5504`. Every file the 29 signals' evidence cites
lies under those paths. Positive control, varying only the path: `git diff --quiet <c> HEAD --
.claude/rules/shell-and-measurement.md` exits 1 for both commits, the one product file changed since
(by `a387d0d`). A broken instrument (a wrong commit, a path outside the tree) would exit 0 on the
control too, or 128. `git diff --no-renames --name-only <c> HEAD` with `progress/ plan/ record/
reference/` filtered out prints only that rules file, from `bf42249`, `bfa5504` and `803e831`.

Measured, re-run because they rest on live state rather than a file:
- S0178: `keel-state.ps1 status -Brief` (exit 0, 24 lines) filtered with line 50's pattern of
  `scripts/keel-session-start.ps1` (`grep -E`, case-sensitive like `-cmatch`) keeps the progress
  WARNING, the `next: W97.1 (All 29 open signals ...)` line and the open-signal count line, and drops
  the `handoff: ... STALE` line. The `next:` line passes only because its scope holds "open signals".
  This session's own start-up context showed the same three lines.
- S0183: the store today: S0202 `created` 2026-12-03T08:46:33, S0173 `resolvedAt`
  2026-12-03T08:46:37, S0168 `resolvedAt` 2026-11-24T17:48:23, each with no offset; the W97.0 record
  gate entry's `at` is `2026-12-03T11:51:15-05:00`, with one.
- S0194: `grep -n -i -E "concluded|conclude-project|close-project|archive-project|retire"` over the
  wrapper prints nothing (exit 1); `status` over the 11 state files under `~/.keel/projects/*/` reads
  `active` 10 times (one folder has no such field). Corrected after verify round 1: the 11 folders
  hold 10 `state.json` files, each `active`, and this project's folder holds
  `state.json.shared-2026-12-01` instead, also `active`; the figure above was wrong.
- S0196: `git log -1 --format=%B 73a6740` holds "status warned that W95 needs W93, revised after the
  need was declared; the need is unchanged ... so it is re-declared".
- S0197: the record gate entry the evidence cites was moved by W93's close (`a387d0d`) into
  `progress/closed/W93.json`, whose line 230 holds `E3_one-public-repo.md (new since PASS)`; the
  instance stands, its file path has moved.

Measured: `keel-state.ps1 tree`, `order`, `goal-coverage` (exit 0 each): goals G1 to G7 (G1 and G6
unaddressed); order W97 #1, W94 #2 (under epic E3), W95 #3 (needs W93 and W94); the highest workstream
id is W97, so the next free ids are W98 onward. W97.0 friction 1 holds the lost-dates measurement for
the new signal.

Not read: the frozen private records behind the 18 earlier deferrals (W61.1, W64.1, W72.1 triage
documents): the predecessor records give the verdict, date and phase, which is what D5 shows; the
reasoning is the operator's to recall. Comments on the 29 public issues: keel never reads them back.
The in-process probe behind S0188 and the scratch-repo probes behind S0199 and S0200 were not re-run:
they exercise the wrapper and the validator, which are byte-identical to the commits they were run at,
so D3's diff re-takes them; the gh install and Windows build they ran on are not claimed unchanged.
Whether each signal's suggested repair is right: the area workstream's planning measures that.
