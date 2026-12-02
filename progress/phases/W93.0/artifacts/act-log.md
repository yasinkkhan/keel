Done by: claude
Done on: 2026-12-02
Produced: plan/workstreams/W93_open-signals-re-checked-and-re-filed.md (the W93 spec, sections 1-9,
from the outline in plan.md as revised after two plan review rounds)

Checked before handing to verify:

- Line endings: 0 CRLF pairs in the spec and in grounding.md, investigation.md and plan.md
  (`xxd -p | grep -o 0d0a | wc -l`); all four are pinned `lf`.
- A Python scan of the spec and the three artifacts against `~/.keel/private-names.txt` (48 entries,
  case-folded) found no entry, and the user-path pattern of `scripts/check-suite-docs.ps1` found no
  user folder path. Positive control: the same scan over the stored detail of S0163 found 5 entries.

Not yet written: the state rows (enact), `plan/prompts/W93.1-prompt.md`, the E3 ledger line and the
delivery record (record gate).
