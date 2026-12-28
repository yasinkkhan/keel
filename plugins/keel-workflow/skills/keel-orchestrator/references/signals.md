Read before filing, pushing, adopting, relinking or resolving a signal, and when `status` warns that the
project was planned under another keel version.

### Signals cross machines; improvements cross back

A signal is filed **locally**, then pushed as a **GitHub issue** on the repo this machine has chosen,
by an explicit, preview-gated step (charter P26). The fix returns as a **pull request**, authored in
keel.

```
keel-state.ps1 signals-target                  # where reports go from this machine, or that none is chosen
keel-state.ps1 signals-target -Repo owner/name # choose it (one value per machine; -Clear removes it)
keel-state.ps1 signals-push            # PREVIEW - the exact issue title and body
keel-state.ps1 signals-push -Apply     # creates them
keel-state.ps1 signals-push -Id S0007  # scope to ONE signal (preview, then -Apply)
keel-state.ps1 signals-name            # how a published report names each project: its code, or its name once allowed
keel-state.ps1 signals-name -Project <name> -Allow  # publish that project's name (-Clear withdraws it)
```

**With no destination chosen, nothing is sent.** `signals-push` and `adopt-signal` refuse at exit 90
naming `signals-target`, `resolve-signal -CloseIssue` records the resolution and leaves the issue
alone, and `status` says the signals stay on this machine. Keel never works out a destination from
a checkout's `origin`. **Choosing one is the operator's decision, never a session's:** it decides
where a project's name and detail are published, so do not run `signals-target -Repo` unprompted.

**Push the one you meant.** Without `-Id` the pending set is every unpushed open signal on the
machine, across every project — so a confirmation naming one signal can carry others the human has
never read, which is a P6 failure and has held up an enactment before. `-Id` refuses
rather than guessing: unknown id exits 94, and a malformed or non-OPEN id, or one already pushed with
no sighting waiting to be sent, exits 90.

**The preview is checked before you show it.** For each signal it lists `FINDINGS`: an entry of this
machine's `private-names.txt`, this machine's name, or a user folder path, in the exact title and
body that would be sent, each named by its place and list line and never by its text. One line says
whether the destination is `public`, `private` or `could not tell`; it informs and never decides.
`-Apply` sends nothing while any signal it would push holds an uncleared finding, and refuses at exit
95 naming them. To send one anyway: `signals-push -Apply -Id <id> -Clearance "<why it may be
published>"`, which clears that one signal and records the reason on it. **The reason is the
operator's answer for that signal, never a session's:** show them the finding and the body and ask,
as for `-Apply` itself. `resolve-signal -CloseIssue` checks its comment the same way; on a finding it
records the resolution and leaves the issue open until it is re-run with `-Clearance`. A published
issue names the machine by a random code kept in `machine-code.txt` in the state home, never by its
name.

**A published report names its project by a code unless its name is allowed.** The issue body's
`filed from project` line and a sighting's `from project` line carry a code kept on this machine, in
`project-codes.json` in the state home (`proj-` and eight hex characters, made at the first push or
preview that needs one), never the project's name, until that name is allowed. `signals-name` lists
each project this machine knows, its code and whether its name is allowed; `signals-name -Project
<name> -Allow` lets reports from it name it by name, and `-Clear` withdraws that. **Allowing a name is
the operator's decision, never a session's:** it publishes the project's name in every report and
sighting sent from this machine, so do not run `-Allow` unprompted. This covers only the line keel
adds: a report's own title, detail and evidence can still name the project, and the findings check
still holds that as it did. Issues already published keep the name they were sent with.

**A signal's issue is its repo and its number.** The repo is read from the record's stored link,
and a record with no link is read as on the destination the call uses. `adopt-signal` refuses only
an issue already held here on the same repo; `resolve-signal -CloseIssue` comments on and closes the
issue on the repo the record names, and refuses at 90 a `-Repo` naming another, writing nothing.
When a machine's reports moved to another repo under the same numbers, `signals-relink -From
<old owner/name> [-Repo <new owner/name>]` re-points their links: it previews each record as MATCH,
MISMATCH or NOT READ by comparing its title with the issue's on the new repo, and `-Apply` re-points
the matches, plus any mismatch named with `-Id`. Show the operator the preview and every mismatch
before applying, since it rewrites stored records.

**A record whose issue exists but whose number was never stored is attached, not adopted.** A push
can create an issue and fail to record it, and adopting that issue would make a second record of the
same defect. `signals-relink -Id <id> -Issue <n> [-Repo <owner/name>]` reads the issue, compares its
title with the record's and previews; `-Apply` writes the number and link. It refuses a record that
already has a link, an issue another record holds and a record not OPEN, and a title that does not
match is attached only with `-Detail "<why it is this record's issue>"`, which is recorded. Show the
operator the preview before applying.

**An open signal seen again is a sighting, not a second signal.** `signal -Id <open signal id>`,
with `-Phase`, `-Detail` and `-Evidence` as for a new one, appends a dated sighting to that signal's
record, and `signals` lists it under the signal. `signals-push` previews each sighting not yet sent as a comment on the signal's issue, checked for findings and held exactly as a report is, and
`-Apply` posts it, creating the issue first in the same run when the signal has none. Comments are
never read back: a sighting posted from another machine is read on its issue.

**A signal's text, a sighting's and a resolution's are published as written**, so each names no one
and credits no one: see "Text that leaves the project names no one, and marks what the session proposed" in `SKILL.md`.

**Never run `-Apply` unprompted.** Show the preview and wait — it is the last point at which
something that should not leave the machine can be stopped. A project with `quarantine` on may only
file evidence by reference, and the wrapper refuses content with exit 97.

**A merged fix does not reach this machine by itself.** It arrives with the next release - by
`claude plugin marketplace update keel` and `claude plugin update <plugin>@keel` in an installed
copy, or by `git pull` in a keel clone used as a directory source - *and* a new session either way,
because skills load once at session start. If `status` warns that the project
was planned under a different keel version, that is what it is telling you.

**Answer that warning rather than living with it.** Read keel's `CHANGELOG.md` between the two
versions — widenings cannot strand you, a tightening ships with its migration — then record what
you concluded:

```
keel-state.ps1 ack-keel-version -Detail "<what you checked and what it means for this project>"
```

The reason is required, the ack is kept, and the next version bump warns again. A warning nobody
can clear is one the reader learns to skip, and this is the last one you want skipped.
