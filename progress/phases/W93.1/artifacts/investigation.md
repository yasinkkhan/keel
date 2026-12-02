# W93.1 investigation - what the plan needs that grounding did not settle

Taken 2026-12-02 at commit 73a6740, in this session; no advisor was dispatched (every question
below is answered by reading or running the code, in one file each).

## Q1. Does the wrapper already have a parameter `-Into`, and would `resolve-signal` collide with it?

Yes, it exists: `[string]$Into` in the top-level `param(` block, commented as "The plan item an
accepted item lands in, for 'answer-item -As accepted'". Only the verb body `'answer-item' {` reads
it (`grep -n -iE '\$Into\b'` over the wrapper: the param line and three lines in `answer-item`).
`resolve-signal` today ignores it, so `resolve-signal ... -Into x` exits 0 and drops the value.

Conclusion: reuse the parameter; extend its comment to name `resolve-signal -As REFILED`. Refusing
`-Into` with another verdict (90) changes only a call that passes a value the verb drops today.
Callers of `resolve-signal` with `-Into` in the repo: `grep -rn -E "resolve-signal[^\n]*-Into"`
over plugins, scripts, .githooks, .github printed 0 lines; positive control, the same pattern with
`-As` in place of `-Into` printed 21.

**Corrected after plan review round 1.** That instrument was broken: in a POSIX bracket `[^\n]`
excludes a backslash and the letter `n`, not a newline, so a line with an `n` between the verb and
`-Into` (after `-Detail '...'`, where `-Into` would sit) could not match, and the `-As` control,
sitting right after `-Id`, could not show it. Re-taken with a second instrument at HEAD:
`git grep -n "resolve-signal" HEAD -- plugins scripts .githooks .github | grep -c -- "-Into"`
printed 0; the same with `-As` printed 22; and the probe line
`resolve-signal -Id S0007 -Detail 'fixed in main' -Into S0007` piped to `grep -c -- "-Into"` printed
1, so this instrument sees `-Into` after an `n`. The count covers this repo's files only, not calls
typed in sessions elsewhere.

## Q2. Which readers of a signal's `state` or `resolvedAs` would need to know REFILED?

Enumerated from the code: `grep -rn -E "resolvedAs"` over plugins and scripts (`.ps1`) prints only
wrapper lines (the retry guard's compare and message, the terminal write, comments and the two
record constructors that set it null); no script reads it. Every reader of `state` in the wrapper
tests `-eq 'OPEN'` or `-ne 'OPEN'` (signals' open filter and row mark and terminal line,
signals-push's pending set and `-Id` refusal, the sighting refusal in `signal -Id`, judge-signal's
terminal refusal, signals-relink's OPEN refusal, status's open count); none names a terminal verdict
by value except `resolve-signal` itself. So a fourth terminal value is read as terminal everywhere
with no change. `scripts/check-suite-docs.ps1` reads the store only for a cited id's file existing.
`scripts/keel-session-start.ps1` reads only `signals -Brief`'s summary line.

## Q3. Does any skill text list the verdict set?

No: `grep -rn UNREPRODUCIBLE plugins scripts --include=*.md` printed 0 lines (control: the same
pattern over `--include=*.ps1` printed 3 wrapper lines). The three `resolve-signal` mentions in
`keel-orchestrator/SKILL.md` are about `-CloseIssue` and repos, not verdicts. So no skill file
changes. The adopt-signal hint line that lists `<PROMOTED|REJECTED|UNREPRODUCIBLE>` is in
`adopt-signal`, out of scope for this phase, and stays.

## Q4. Do any stored records already hold the new field?

No: `grep -l -i refiledInto ~/.keel/signals/*.json | wc -l` printed 0; control, `grep -l
'"resolvedAs"'` over the same files printed 173 (every record carries the key, null while OPEN).
So rendering through `Get-Prop ... 'refiledInto' ''` leaves every stored record's lines as they are.

## Q5. Where does the closing comment's new signal link come from?

From the new signal's own record: `issueUrl` when stored, else built from `Get-SignalIssueRepo`
(the record's link, else the destination) and its `issue` number, the way `-CloseIssue` already
finds the repo of the old issue.

## Q6. Which fake gh lets a row read the comment body?

Group RECORD's `New-RecordGh` in `scripts/test-signal-judgement.ps1`: it logs every call, answers
`repo view` with PRIVATE, answers `issue close` with 0, and appends each body read on standard
input to a bodies file, refusing a body holding FAILME. `Set-LinkedRecord` plants an issue number
and link on a scratch record. A new group reuses both, with its own log and bodies files.

Positive control: Q1's caller count of 21 for `-As` against 0 for `-Into`; Q3's 3 `.ps1` lines
against 0 `.md` lines; Q4's 173 records holding `"resolvedAs"` against 0 holding `refiledInto` -
each instrument shown to find its pattern where it is.
