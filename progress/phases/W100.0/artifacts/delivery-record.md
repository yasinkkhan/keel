# W100.0 - delivery record

**Phase:** W100.0, planning workstream W100 (what every session carries, cut down), kind plan. Delivered 2026-12-27.

**Evidence:** the phase declares no repos, so the evidence is `act-log.md` and the files it names:
`plan/workstreams/W100_what-every-session-carries-cut-down.md` (the spec), D12 and D13 and one ledger-amendment
line in `plan/epics/E5_design-reassessed-other-models-voice.md`, `plan/prompts/W100.1-prompt.md`, and the artifacts
under `progress/phases/W100.0/artifacts/`. The commit that carries them is pushed to `main` after this record is
written; its hash is in the session's hand-back.

**What it produced:** a spec with five phases in numeric run order, eleven decisions and 50 checks. W100.1 builds
the measuring script and takes the figures before; W100.2 maps every section and proposes the layout, which the
operator decides on; W100.3 and W100.4 rebuild the skills in two released builds; W100.5, which needs W110,
measures the first three whole-phase sessions after the second release.

**The operator's answers,** all on 2026-12-27. At the plan gate ("proceed with recommendations"): W100 is judged
on skill text, each session at half or less of the baseline sessions of its own kind (spec D1, E5 D12); the last
phase waits for W110 (spec D7, E5 D13); a decline resolves a report only when the operator makes it (spec D5); the
frozen private records are not read (spec D6); the builds are edited in a git worktree (spec D8). At the human
gate: "approve as written".

**W100.0-C8, the post-enact half:** answered - the registered rows equal the spec's phase table, both ways.
`progress/phases/` holds W100.1 to W100.5 besides W100.0 and no other phase of W100, and section 4 lists those
five. `keel-state.ps1 tree` prints each stored scope, and each equals its cell. Each `phase.json` reads actor
`agent`; run orders 1 to 5; repos `keel` for W100.1, W100.3 and W100.4 and none for W100.2 and W100.5; and a need
on W110 for W100.5 alone.

**Items the verify report noted rather than failed,** each answered:

1. The row in W100.2's requirements that says it is uncovered (whether each mark in the map is right). Put to
   the operator at the human gate in those words, and approved with it. Nothing was changed.
2. Four checks that carry only what a wrong result prints (W100.2-C6, W100.3-C13, W100.4-C11, W100.5-C4), and
   seven whose control describes output not yet printed without the word unmeasured (W100.1-C1, W100.1-C8,
   W100.2-C8, W100.3-C8, W100.3-C12, W100.4-C6, W100.4-C10). Put to the operator, who approved the spec as
   written. Each phase's own plan runs its controls and states what they printed before its plan gate; W100.1's
   prompt says so for its two.
3. W100.2-C7's control gives no size. The verifier's run of it printed 34,342; W100.2 re-takes it.
4. Section 1's item on the two sets of files names no command. The command is `wc -c` over the files it names;
   the verifier re-took both figures exactly.
5. Section 1 gives three `keel-orchestrator` headings by their first clause ("Asking the human", "Ending a
   session", "Whether to ask, or to act and report"). Each identifies one heading; W100.3-C5 is read with the
   short forms. The session that writes W100.2's prompt is asked, here, to have the layout write each of the ten
   cited headings out in full.
6. Section 1's heading "Three scripts read skill files" is wider than its command, which shows that three files
   hold the text `SKILL.md`. The other files under `scripts/` that name `skills` were not read. W100.3 and W100.4
   each run the three suites in the worktree. The session that writes W100.2's prompt is asked, here, to have the
   layout list every script that reads a skill file by any route.
7. The `git diff --stat` command in section 1 needs its path unquoted. Noted for whoever re-takes it.
8. W100.4's row for the five reports covers S0202 by the post-enact check alone. That is by design: the whole
   restructure answers it, and no single text block does.

**How it went:** plan review round 1 returned 16 findings, 3 in a measured fact; eleven were repaired and five
went to the operator. Verify round 1, by a fresh verifier, passed C1 to C7 and left C8 for this record. Both
dispatches closed with no path written outside the helper's own report and scratch folder. No second plan review
was run on the revised spec; the operator was told so before approving.

Docs impact: none

Remaining phases: unchanged
