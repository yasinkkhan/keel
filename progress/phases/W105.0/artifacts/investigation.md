# W105.0 investigation

Both questions were put to the operator on 2026-12-24 and answered the same day.

Positive control: the search that found no transcripts for four projects finds keel's 43 with the same
match, and the two ways of tying a verdict to its session agree on all 301 while reading different
things (a command's text, and a time).

## Settled without asking

- **Does W105 need another open workstream first?** No. E4's D6, decided by the operator on
  2026-12-09, places W105 next and says none of W94, W95 or W100 touches what the page reads or
  builds. W106 and W107 come after it by the same row.
- **A shared project whose other machines' transcripts are not here** (E4 section 7). Session history
  and cost cover this machine's sessions only, as section 9 already says; another machine's phase says
  that its sessions are not on this machine, never that it cost nothing.

## Q1: what happens to the history once Claude Code deletes the transcripts

Why it is asked: keeping anything needs the server to write a second file of its own, which E4's D11
rules out ("the server writes only its own settings file"), and the third route changes a setting of
the operator's. Put on 2026-12-24.

The question as put, shortened, its options and measured claims kept:

> **What should the dashboard do when Claude Code deletes old sessions?** Without a change, a phase's
> history and cost disappear from the dashboard about a month after the work is done.
>
> Claude Code silently deletes session files after 30 days unless a setting is changed, and it has not
> been. Keel: all 43 sessions are still here and come to $872 at list price; 30 of them reach the limit
> within about two weeks. Four other projects have recorded work but no session files left. The earlier
> decision this touches: the server writes only its own settings file (proposed by a planning session on
> 2026-12-09, approved as part of the whole plan). Keeping it as written rules out option A. Deleted
> session files cannot be recovered; the options themselves can all be reversed.
>
> **A (recommended) - The dashboard keeps its own small record, and you raise the limit to 90 days until
> that ships.** For each session it saves the dates, phases, model, token counts and cost, but none of the
> conversation. The record stays on this machine, outside every project. It only saves while the dashboard
> is running, so a session is missed if the dashboard is not opened before its file is deleted. The
> record's size is not measured.
>
> **B - Only raise the limit.** Nothing extra to build; whole conversations kept for longer in every
> project. Session files take 2.2 GB now, so a year could be roughly 27 GB at the same pace. They are
> unencrypted and include anything a session read or printed. History still ends at the limit.
>
> **C - Show only what is still there.** The page would say that older history is gone. The least work,
> but the cost of finished work would always disappear.
>
> If you choose A, do you also want me to set the session limit to 90 days in your personal settings file,
> which applies to all your projects?

Answer, Yasin Khan (p-3f0f), 2026-12-24, in full: "proceed with recommendation". That is option A.

Done the same day: `cleanupPeriodDays` set to 90 in `%USERPROFILE%\.claude\settings.json`, read back as
90 with the other 17 keys unchanged. E4's D11 is amended by its D17. No check was written from D11 in
this workstream yet, so none changes.

## Q2: whether the one-list view replaces the tree

Put on 2026-12-24, as E4 section 9 asks. The lanes stay in every option.

Options: A, the day-by-day list becomes the main view and the tree stays on the page, folded, below it
(recommended); B, the list replaces the tree, as the downstream copy did; C, the tree stays the main
view and the list is added below it.

What bears on it: the tree shows how epics and workstreams nest and is where the page's links to a
workstream land; a list built from sessions has none to show for the four projects whose transcripts are
gone, except from their recorded verdicts' dates.

Answer, Yasin Khan (p-3f0f), 2026-12-24, in full: "proceed with recommendation". That is option A.

## Found after the questions were put

- **A transcript folder's name is not proof of whose sessions it holds.** Two folders' names begin with
  keel's; every session of the second first ran in another folder (`measure5.py`, the counts by first
  working directory). The spec ties a session to a project by its working directory.
- **Four `record-verdict` commands of 305 show no accepted verdict** (`measure5.py`). The spec counts a
  command only when the state tool accepted it.
- **The figures in `grounding.md` are of that run.** Sessions have run since. `measure.py` leaves out
  every record after 15:00:00 UTC that day and prints the same figures each time; the spec quotes those
  ($868.89 where the grounding has $872.05).
