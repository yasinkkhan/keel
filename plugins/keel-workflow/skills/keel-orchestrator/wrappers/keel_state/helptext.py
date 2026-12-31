"""The verb list, printed with no arguments."""
from .out import line
from .outbound import EVIDENCE_REF_MAX, TITLE_PARAM_MAX, TITLE_TEXT_MAX
from .plan_items import ITERATION_CAP
from .remote import PATCH_RULE

_TEXT = """\
keel-state.ps1 - the only writer of keel project state.

  Project:    init-project  resolve  status  tree  list  goal-coverage
              ack-keel-version  handoff  share-progress  join  conclude-project
  Repos:      add-repo  repos
  Structure:  add-goal  set-goal-status  revise-goal  add-epic  add-workstream  add-phase
              revise-epic  revise-workstream  revise-phase  order
  Execution:  set-stage  set-waiting  clear-waiting  record-verdict
              new-iteration  lift-cap  note-friction  open-question  abandon  hand-over
              close  dispatch-open  dispatch-close
  Signals:    signal  signals  signals-target  signals-name  signals-push  adopt-signal
              judge-signal  resolve-signal  signals-relink
  Items:      send  answer-item  items

  'conclude-project -Detail <why>' records that the project is over; -Reopen -Detail <why> sets it
  active again. While it is concluded, status opens with a CONCLUDED line and names no next item,
  overdue phase or due review, and list marks its row [concluded]. No other verb is refused.
  'status -Actionable' prints only the lines that ask for something to be done, and nothing on a
  project with none; the session-start hook forwards what it prints. In a linked git worktree,
  the project is the main checkout's, named by its folder; resolve and status say so.
  'status -Json' prints the project's stored state as JSON.
  'status -Report [-Remote]' prints the status as one JSON document and nothing else: each
  actionable line as an entry with its kind and ids, next, others, unowned, who this machine is
  and every person (in a project that shares its progress), each unfinished phase with the
  reasons it is or is not next, each phase's folder, and the stored state. It reads the remote
  only with -Remote. 'list -Json' prints the projects list as JSON.
  Stamps: new ones carry the local offset; those written into a committed file, and the times a
  report publishes, are in UTC with a Z. They are compared as instants and shown in local time.
  'revise-phase -Correction' appends a dated note to a DELIVERED phase; its scope stays.
  'revise-phase -Repos <names|none>' replaces the repos a phase declares; none clears them, as
  -Needs none does, unless the project declares a repo named none, which it then names.
  'signals-name' lists how a published report names each project: by a code kept on this
  machine, or by name once 'signals-name -Project <name> -Allow' allows it; -Clear withdraws it.
  'revise-goal -Id G<n> -Text <new wording> -Detail <why>' rewords a goal and keeps the wording
  it replaces on the goal, with the reason and the date; tree marks the goal '(reworded <date>)'.
  'add-phase -Needs <ids>' and 'revise-phase -Needs <ids|none>' declare the phases (W4.2) or
  workstreams (W4) a phase needs delivered first; status names it next only once they are.
  'add-workstream -Needs <ids>' and 'revise-workstream -Needs <ids|none>' declare the work a whole
  workstream needs first; until it is delivered none of its phases is named next, in any project.
  'abandon -Ws' records a workstream that never ran, with a reason. It is one-way.
  'add-phase -Kind plan|replan' registers a planning phase (default deliver). Kind plan in a
  delivery workstream is W<n>.0, the phase that plans it. While a re-plan is open, every other
  unfinished phase of its workstream is held where it is, in any project, and status names the
  re-plan; once it is delivered they are named again at the stages they were at.
  'add-workstream -Kind planning' makes a workstream whose phases plan other work: it declares
  no goal (exit 98 with -Goals) and holds only planning phases. In an ordered project, and for
  the first workstream of a project holding none, add-workstream places the new one and creates
  its planning phase W<n>.0; -Express creates none. 'revise-phase -Kind' and 'revise-workstream
  -Kind' set an unfinished item's kind under the same rules.

  'order' prints the order between workstreams. 'order -Set <ids in order>' places workstreams
  and phases; it must list every unfinished item already placed (exit 90 otherwise). 'order -Id
  <id> -Before <id>' (or -After <id>, -First, -Last) moves one, rewriting no other record; an
  epic id moves all its unfinished workstreams as one block. Once anything is placed, status
  walks the order: a workstream gives its first runnable phase, 'plan W<n>' when it has no
  phases and 'close W<n>' when all are finished, and 'add-workstream' places the new one
  after its epic's last. With nothing placed, status names next as it always has.

  A verify PASS or INCONCLUSIVE records a fingerprint of what it verified. The human,
  enact and record gates, and 'status', WARN when it has moved - they never refuse.
  'dispatch-open -Phase X -Name <helper>' before a helper starts and 'dispatch-close' with the same
  name when it returns: close names each path written meanwhile in the project folder, every
  registered git repo and the top level of the phase folder, and records a dispatch-write
  friction entry. Silent when nothing was written; status names a dispatch never closed. They
  never refuse a write. Known limits, among them git-ignored files: see CHANGELOG.md.

  A signal is local until 'signals-push' (preview) and 'signals-push -Apply' (creates
  GitHub issues on the repo chosen with 'signals-target -Repo owner/name', stored in
  ~/.keel/signals-target.txt). With none chosen NOTHING is sent and signals stay on
  this machine; -Repo owner/name overrides for one call. 'signals-target' alone prints
  the choice and -Clear removes it. Quarantined projects may file evidence BY REFERENCE
  ONLY - a path plus a short description, never pasted content.
  'adopt-signal' is the return half: it brings an issue filed by ANOTHER keel instance
  into this machine's store, so 'signals' and 'resolve-signal' work on it unchanged.
  A record's issue is its repo and number, the repo read from its stored link.
  'resolve-signal -CloseIssue' acts on that repo and refuses a -Repo naming another.
  'resolve-signal -As REFILED -Into S<nnnn>' ends a signal re-filed in new words as another OPEN
  one, storing which; with -CloseIssue its comment names the new signal and its issue link, and
  it refuses, writing nothing, while the new signal has no issue. -Into is refused on other verdicts.
  The old signal's last judgement is copied onto a new signal that holds none, marked carriedFrom,
  so its return date is still counted; nothing is copied onto one that holds its own.
  A -CloseIssue whose closing comment or close fails exits 99, the resolution already recorded.
  'signals-relink -From owner/name [-Repo owner/name]' re-points records whose issues moved
  under the same numbers, checked by title: a preview, then -Apply; -Id adds a mismatch.
  'signals-relink -Id <id> -Issue <n> [-Repo owner/name]' attaches a known issue to an open
  record with none, checked by title: a preview, then -Apply; a mismatch needs -Detail '<why>'.
  'signal -Title <text>' (at most %(title)d characters) is the issue's title; without one the title
  is the detail's first sentence, cut to %(first)d characters. The whole detail is in the body.
  'signal -Id <open signal> -Phase -Detail -Evidence' records a SIGHTING - the defect seen again -
  on that signal instead of filing a second one; 'signals' lists it, and 'signals-push' previews
  it and with -Apply posts it as a comment on the signal's issue, checked like a report.
  A report shows the keel release and the keel-workflow plugin version, each in its own row.
  Payloads go to gh on standard input, so no temp file is written.
  Before anything is sent, 'signals-push' checks the exact title and body for an entry of
  ~/.keel/private-names.txt, this machine's name and user folder paths, and says whether the
  destination is public, private or could not tell. A finding names its place and list line,
  never its text. -Apply sends nothing while one stands (exit 95); -Apply -Id <id> -Clearance
  '<why>' sends that one signal anyway, on the operator's answer, and records why on it.
  'resolve-signal -CloseIssue' checks its comment the same way and, on a finding, records the
  resolution and leaves the issue alone until re-run with -Clearance. A published issue names
  this machine by a random code kept in ~/.keel/machine-code.txt, never by its name.
  'lift-cap' raises ONE phase's iteration cap on the operator's own words; the default
  cap is %(cap)d and nothing else changes it.

  'share-progress' moves a project's progress from this machine into its repo, under
  progress/, once; it commits nothing. It also writes '%(patch)s' into the project's
  .gitattributes, so a committed patch keeps its line endings, and status in such a project
  warns when 'git check-attr text' does not read 'unset' for a patch under progress/phases/.
  'join' registers this machine as a person in such
  a project, -As <person id> as one already listed, -As <id> -Clear to take it off one.
  There every phase has one owner (add-phase -Owner, default you; revise-phase -Owner while
  planned), and anyone else's work on it exits 88. 'hand-over -Phase X -To <person id>
  -Detail <why>' ends a started phase and creates its successor (Xb) for that person.

  Work for another project on this machine is SENT, never written in that project's files.
  'send -To <project> -Title <one line> -Detail <what and why> [-Phase X]', run in the sending
  project, writes one item to ~/.keel/items/ and prints its id; -To is a project 'list' shows.
  The receiving project's status shows each item until it is answered there with
  'answer-item -Id I<nnnn> -As accepted -Into <W<n>|W<n>.<p>>' (unfinished work, or delivered
  work for an item already done; never abandoned work) or '-As declined -Detail <why>'.
  'items' lists the items sent from and to this project with their answers; 'items -Id' prints
  one in full. Items stay on this machine: nothing commits or pushes them. A project with
  quarantine on sends a REFERENCE only: -Detail on one line of at most %(evidence)d characters."""


def show():
    text = _TEXT % {"title": TITLE_PARAM_MAX, "first": TITLE_TEXT_MAX, "cap": ITERATION_CAP, "patch": PATCH_RULE,
                    "evidence": EVIDENCE_REF_MAX}
    for row in text.split("\n"):
        line(row)
