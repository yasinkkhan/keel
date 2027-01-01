"""The signal and item listings, where reports go, and the previews of a push and of a moved link."""
import types

from . import outbound, paths, send_signal, stamps, stores, write_signal
from .out import Stop, fail, line, say
from .proc import blocked_message, find_gh, outward_blocked
from .psjson import read_json
from .psrules import (Obj, blank, by, eq, exists, has, join, lower, lst, match, one_line, pad, prop, s, sort_by,
                      sort_unique, split_lines, trim)

_SENT_NOTHING = " Nothing was written and nothing was sent."
_GH_FOUND = ("gh WAS found and a destination WAS chosen - this refusal says nothing about either. Nothing was read and no "
             "signal record was written.")


def _destination_or_fail(options):
    chosen = outbound.destination(options)
    if blank(chosen):
        fail(90, outbound.NO_DESTINATION)
    return chosen


def _gh_or_fail(otherwise):
    gh = find_gh()
    if gh is None:
        fail(90, outbound.NO_GH + otherwise)
    return gh


def _issue_mark(signal):
    number = prop(signal, "issue")
    return "LOCAL" if number is None else "#" + s(number)


# --------------------------------------------------------------------- signals --

_LEGEND = """\
  ! = open, LOCAL - never pushed, exists only on this machine
  * = open, pushed as the issue number shown
  < = FOREIGN - filed on another machine, adopted here from the issue shown
  INSTANCE FIXED = an occurrence was repaired while the DEFECT still stood
  JUDGED = read and judged with NO terminal verdict - the signal is still open
  DEPRIORITISED = judged real and consciously not scheduled; CONFIRMED = judged real, still queued
  UNSCHEDULED = deprioritised with no return date; 'review <date>' = when it is read again; DUE = that date has arrived
  SEEN = the defect seen again, recorded with 'signal -Id'; POSTED = sent to its issue as a comment
  REFILED into <id> = ended because the defect was re-filed as the signal named, which carries it on
  carried from <id> = a judgement copied from the signal named when it was re-filed as this one"""


def signals(options):
    if options.Kind and not has(stores.SIGNAL_KINDS, options.Kind):
        fail(90, "-Kind '%s' is not valid. Expected one of: %s." % (options.Kind, ", ".join(stores.SIGNAL_KINDS)))
    only = "" if blank(options.Id) else options.Id
    if only:
        if not write_signal.is_id(only):
            write_signal.not_an_id(only)
        if not exists(write_signal.path_of(only)):
            fail(94, "Signal '%s' does not exist." % only)
    some = [x for x in stores.signals(options.Project, options.Kind) if not only or eq(x["id"], only)]
    still_open = [x for x in some if stores.is_open(x)]
    if not some:
        say("No signals.")
        return
    today = stamps.exact_date(stamps.today())
    states = [stores.signal_review_state(x, today) for x in still_open]
    # The session-start hook reads the first number of this line out by its words.
    review = ("%d deprioritised signal(s) DUE for review; %d unscheduled (no return date)."
              % (states.count("due"), states.count("unscheduled")))
    if options.Cluster:
        _say_clusters(still_open)
        line()
        say(review)
        return
    totals = ("%d open of %d total; %d open signal(s) not yet pushed."
              % (len(still_open), len(some), sum(1 for x in still_open if prop(x, "issue") is None)))
    if not options.Brief:
        for signal in some:
            _print_signal(signal, today)
        line()
        for text in _LEGEND.split("\n"):
            line(text)
    say(totals)
    say(review)


def _say_clusters(still_open):
    """By kind, which is a bucket and not a defect: whether two signals are one defect is judged by a reader."""
    say("Clustered by kind. Kind is a bucket, not a defect - promotion under P25 is judged per DEFECT.")
    judge = False
    for kind in stores.SIGNAL_KINDS:
        some = [x for x in still_open if eq(x["kind"], kind)]
        if not some:
            continue
        projects = sort_unique([x["project"] for x in some])
        if kind in ("unsafe", "refusal"):
            verdict = "ACTS at n=1 - this kind never waits"
        elif len(projects) < 2:
            verdict = "holds - one project, so every signal here is n=1"
        else:
            judge, verdict = True, "JUDGE PER DEFECT - see below"
        line("  %s %s open across %d project(s): %s   [%s]" % (pad(kind, -10), pad(len(some), 2), len(projects),
                                                              ", ".join(s(p) for p in projects), verdict))
    if judge:
        line()
        say("More than one project filed that kind, which is NOT the same as one defect reaching n=2.")
        say("Read them with 'signals' and decide per defect: two signals describing the SAME defect")
        say("promote; unrelated ones are still n=1 each and need an argued exception (charter P25).")


def _print_signal(signal, today):
    if prop(signal, "origin") is not None:
        mark = "<"
    elif not stores.is_open(signal):
        mark = " "
    else:
        mark = "!" if prop(signal, "issue") is None else "*"
    line("%s%s  %s %s %s %s %s" % (mark, s(signal["id"]), pad(_issue_mark(signal), -6), pad(signal["kind"], -9),
                                   pad(signal["project"], -16), pad(signal["phase"], -9), s(signal["detail"])))

    def when(entry):
        return stamps.local(prop(entry, "at", "?"))

    for fix in lst(prop(signal, "instanceFixes")):
        line("      INSTANCE FIXED %s: %s" % (when(fix), s(prop(fix, "detail", ""))))
    for judged in lst(prop(signal, "judgements")):
        scope, on, carried = (s(prop(judged, n, "")) for n in ("addresses", "reviewOn", "carriedFrom"))
        tail = " (%s)" % scope if scope else ""
        tail += {"due": " review %s DUE" % on, "scheduled": " review " + on,
                 "unscheduled": " UNSCHEDULED"}.get(stores.review_state(judged, today), "")
        if carried:
            tail += " carried from " + carried
        line("      JUDGED %s %s %s%s: %s" % (s(prop(judged, "as", "?")), when(judged), s(prop(judged, "phase", "?")), tail,
                                              s(prop(judged, "detail", ""))))
    for seen in stores.sightings(signal):
        line("      SEEN %s %s %s%s: %s" % (when(seen), s(prop(seen, "project", "?")), s(prop(seen, "phase", "?")),
                                            "" if stores.is_pending(seen) else " POSTED", s(prop(seen, "detail", ""))))
    if not stores.is_open(signal):
        scope, went = s(prop(signal, "addresses", "")), s(prop(signal, "refiledInto", ""))
        line("      %s%s%s: %s" % (s(signal["state"]), " (%s)" % scope if scope else "", " into " + went if went else "",
                                   s(prop(signal, "resolution", ""))))


# ----------------------------------------------------------------------- items --

def items(options):
    project = paths.project_or_fail(options.Path)
    if not blank(options.Id):
        if not match(r"^I\d{4}$", options.Id):
            fail(90, "-Id '%s' is not an item id. Expected I<nnnn>, e.g. I0001." % options.Id)
        _print_item(stores.item_or_fail(options.Id))
        return
    slug = project.slug
    mine = [i for i in stores.items() if eq(s(prop(i, "from", "")), slug) or eq(s(prop(i, "to", "")), slug)]
    if not mine:
        say("No items sent from or to '%s' on this machine." % slug)
        return
    say("Items sent from or to '%s', newest first:" % slug)
    for item in sort_by(mine, by("id"), desc=True):
        sent = eq(s(prop(item, "from", "")), slug)
        way = "to " + s(prop(item, "to", "?")) if sent else "from " + s(prop(item, "from", "?"))
        state, answer = s(prop(item, "state", "")), ""
        if eq(state, "ACCEPTED"):
            answer = "  into " + s(prop(item, "into", "?"))
        elif eq(state, "DECLINED"):
            answer = "  reason: " + one_line(prop(item, "reason", ""))
        say("  %s  %s %s %s%s" % (s(item["id"]), pad(way, -24), pad(state, -9), s(prop(item, "title", "")), answer))


def _print_item(item):
    def text(name, default="?"):
        return s(prop(item, name, default))

    say("%s  %s" % (s(item["id"]), text("state")))
    phase = " (phase %s)" % text("fromPhase") if prop(item, "fromPhase") is not None else ""
    say("  from:     %s%s" % (text("from"), phase))
    say("  to:       " + text("to"))
    say("  title:    " + text("title", ""))
    say("  sent:     %s under keel %s" % (stamps.local(prop(item, "created", "?")), text("keelVersion")))
    answered = stamps.local(prop(item, "answeredAt", "?"))
    if eq(text("state", ""), "ACCEPTED"):
        say("  answered: %s, accepted into %s" % (answered, text("into")))
    elif eq(text("state", ""), "DECLINED"):
        say("  answered: %s, declined: %s" % (answered, text("reason", "")))
    else:
        say("  answered: not yet - answer it in '%s' with answer-item" % text("to"))
    say("  detail:")
    for row in split_lines(text("detail", "")):
        line("    " + row)


# --------------------------------------------------- where reports go, and names --

def signals_target(options):
    if options.given("Repo") or options.Clear:
        write_signal.set_target(options)
        return
    stored = outbound.stored_destination()
    if eq(stored, ""):
        say("No report destination is chosen. Signals stay on this machine until one is: keel-state.ps1 signals-target "
            "-Repo owner/name")
    elif outbound.is_repo(stored):
        say("Report destination: %s  (stored in %s)" % (stored, paths.SIGNALS_TARGET))
    else:
        say("The stored destination in %s is not owner/name, so it is ignored and nothing is sent. Set it with -Repo "
            "owner/name, or remove it with -Clear." % paths.SIGNALS_TARGET)


def _known_names():
    """(every project this machine knows by any record of it, the entries of the code store)."""
    names = {}
    for folder in stores.project_folders():
        if stores.known_project(join(paths.PROJECTS, folder)) is not None:
            names.setdefault(lower(folder), folder)
    for signal in stores.signals():
        name = s(prop(signal, "project", ""))
        if name:
            names.setdefault(lower(name), name)
    outbound.enter_codes()
    entries = outbound.read_codes()
    outbound.leave_codes()
    for entry in entries:
        names.setdefault(lower(s(entry["project"])), s(entry["project"]))
    return list(names.values()), entries


def signals_name(options):
    """How a published report names each project this machine knows: by its code, or by name once allowed."""
    write_signal.check_name_options(options)
    names, entries = _known_names()
    if options.given("Project"):
        write_signal.set_name(options, names)
        return
    say("How a published signal report names each project this machine knows: by its code, kept in the state home and made "
        "at the first push or preview that needs one, or by its name once allowed.")
    if not names:
        say("  No project is known on this machine yet.")
    for name in sort_by(names):
        entry = outbound.find_code(entries, name)
        code, how = "none yet", "code"
        if entry is not None:
            code = s(entry["code"])
            if outbound.name_allowed(entry):
                how = "name allowed since " + stamps.local(prop(entry, "allowedAt", "an unrecorded date"))
        line("  %s %s %s" % (pad(name, -22), pad(code, -15), how))
    say("Allow a project's name with -Project <name> -Allow, and withdraw it with -Project <name> -Clear. Allowing a name "
        "publishes it in every report and sighting sent from this machine.")


# --------------------------------------------------------- the preview of a push --

def signals_push(options):
    """What a push sends: each open record with no issue, and each sighting not yet posted."""
    repo = _destination_or_fail(options)
    gh = _gh_or_fail("pass -Repo and push by hand.")
    clears = options.given("Clearance")
    if clears and blank(options.Id):
        fail(90, "-Clearance clears the findings of ONE signal: name it with -Id <id>. Nothing was sent and no record was "
                 "written.")
    if clears and blank(options.Clearance):
        fail(95, "-Clearance needs the reason this signal's findings may be published, in the operator's words. Nothing was "
                 "sent and no record was written.")
    if options.Apply:
        write_signal.lock_store()
    pending = [x for x in stores.signals() if stores.is_open(x) and (prop(x, "issue") is None or _unposted(x))]
    if not blank(options.Id):
        pending = [_one_to_push(options.Id)]
    if not pending:
        say("Nothing to push - every open signal already has an issue, and no sighting is waiting to be sent.")
        return
    plan = [_texts(signal, repo) for signal in pending]
    if options.Apply:
        send_signal.push(options, gh, repo, plan)
        return
    say("PREVIEW ONLY. %d signal(s) would become issues on %s. Re-run with -Apply to create them."
        % (sum(1 for p in plan if p.is_new), repo))
    comments = sum(len(p.comments) for p in plan)
    if comments:
        say("  %d sighting(s) would be posted as comments on their signals' issues, shown below each signal." % comments)
    for one in sort_unique([p.repo for p in plan]):
        outbound.say_visibility(gh, one)
    outbound.say_list_check()
    held = []
    for one in plan:
        signal_id = s(one.signal["id"])
        cleared = clears and eq(signal_id, options.Id)
        _print_texts(one, signal_id)
        outbound.print_findings(signal_id, one.found, cleared, send_signal.HELD)
        if one.found and not cleared:
            held.append(signal_id)
    line()
    if held:
        say("%d signal(s) hold findings, so -Apply would send nothing: %s. Each finding names a place in the text above, "
            "never the text. To send one anyway, on the operator's answer for that signal: -Apply -Id <id> -Clearance '<why "
            "it may be published>'." % (len(held), ", ".join(held)))
    say("Read the bodies above. Anything from a quarantined project must be a reference, not content.")


def _unposted(signal):
    return [x for x in stores.sightings(signal) if stores.is_pending(x)]


def _one_to_push(signal_id):
    if not write_signal.is_id(signal_id):
        write_signal.not_an_id(signal_id)
    path = write_signal.path_of(signal_id)
    if not exists(path):
        fail(94, "Signal '%s' does not exist." % signal_id)
    signal = read_json(path)
    if signal is None:
        write_signal.unreadable(signal_id, path)
    if not stores.is_open(signal):
        fail(90, "Signal '%s' is %s, not OPEN. Only an open signal is pushed." % (signal_id, s(signal["state"])))
    if prop(signal, "issue") is not None and not _unposted(signal):
        fail(90, "Signal '%s' was already pushed as issue #%s on %s, and no sighting on it is waiting to be sent. A signal "
                 "is pushed once; a sighting recorded with 'signal -Id' goes as a comment."
                 % (signal_id, s(signal["issue"]), stamps.local(prop(signal, "pushedAt", "an unrecorded date"))))
    return signal


def _texts(signal, repo):
    """Every text one record would send, built once. A record with an issue sends only its comments."""
    is_new = prop(signal, "issue") is None
    title = outbound.issue_title(signal) if is_new else ""
    body = outbound.issue_body(signal) if is_new else ""
    comments = [(x, outbound.sighting_comment(signal, x)) for x in _unposted(signal)]
    more = [("comment %d" % i, text) for i, (_, text) in enumerate(comments, 1)]
    return types.SimpleNamespace(
        signal=signal, is_new=is_new, repo=repo if is_new else outbound.issue_repo(signal, repo),
        number="the issue this run creates" if is_new else "#" + s(signal["issue"]), title=title, body=body,
        comments=comments, found=outbound.findings(title, body, "body", more))


def _print_texts(one, signal_id):
    line()
    line("--- %s ------------------------------------------------------------" % signal_id)
    if one.is_new:
        line("TITLE: " + one.title)
        if eq(trim(s(prop(one.signal, "title", ""))), ""):
            line("       (title taken from the detail's first sentence - the whole detail is in the body below)")
        line("BODY:")
        line(one.body)
    else:
        line("ISSUE: %s on %s - already published; only its sightings below are sent" % (one.number, one.repo))
    for number, (sighting, text) in enumerate(one.comments, 1):
        line()
        line("COMMENT %d -> %s %s (sighting recorded %s):" % (number, one.repo, one.number,
                                                              stamps.local(prop(sighting, "at", "?"))))
        line(text)


# ------------------------------------------------------- the preview of a relink --

def signals_relink(options):
    """Move each record's link to where its issue went, checked by title; without -Apply, say what would move."""
    if options.Issue != 0:
        _attach(options)
        return
    if blank(options.From):
        fail(90, "-From is required for '%s'." % options.Command)
    origin = trim(options.From)
    if not outbound.is_repo(origin):
        fail(90, "-From '%s' is not owner/name (for example octo-org/keel-reports).%s" % (options.From, _SENT_NOTHING))
    target = _destination_or_fail(options)
    if outbound.same_repo(origin, target):
        fail(90, "-From and the repo to re-point to are both %s. Name the repo the issues moved FROM with -From and the one "
                 "they moved to with -Repo.%s" % (target, _SENT_NOTHING))
    named = [] if blank(options.Id) else [trim(part) for part in options.Id.split(",")]
    for one in named:
        if not write_signal.is_id(one):
            fail(90, "-Id '%s' is not a signal id. Expected S<nnnn>, e.g. S0007, or several separated by commas.%s"
                     % (one, _SENT_NOTHING))
    gh = _gh_or_fail("re-point the links from a shell where gh resolves.")
    write_signal.lock_store()
    some = sort_by([x for x in stores.signals() if prop(x, "issue") is not None
                    and outbound.same_repo(outbound.url_repo(s(prop(x, "issueUrl", ""))) or "", origin)], by("id"))
    for one in named:
        if not any(eq(x["id"], one) for x in some):
            fail(90, "Signal '%s' is not a record linked to an issue on %s, so -Id cannot name it here.%s"
                     % (one, origin, _SENT_NOTHING))
    if not some:
        say("No signal record links to an issue on %s. Nothing to re-point." % origin)
        return
    blocked = outward_blocked()
    if blocked is not None:
        fail(90, blocked_message(blocked, ["gh issue view <n> --repo %s, once for each of %d record(s)"
                                           % (target, len(some))], _GH_FOUND))
    counts, written = {"MATCH": 0, "MISMATCH": 0, "NOT READ": 0}, 0
    for signal in some:
        number, is_named = signal["issue"], has(named, signal["id"])
        read, title, why = outbound.read_issue(gh, target, number)
        if not read:
            status, note = "NOT READ", why
        elif title == one_line(outbound.published_title(signal)):
            status, note = "MATCH", ""
        else:
            status, note = "MISMATCH", "title there: " + title
        counts[status] += 1
        line("%s  #%s  %s -> %s  %s%s%s" % (s(signal["id"]), s(number), s(prop(signal, "issueUrl", "")),
                                            outbound.issue_link(target, number), status, "  (%s)" % note if note else "",
                                            "  [named]" if is_named else ""))
        if options.Apply and (status == "MATCH" or (status == "MISMATCH" and is_named)):
            signal["issueUrl"] = outbound.issue_link(target, number)
            write_signal.write_fields(write_signal.path_of(s(signal["id"])), signal, "issueUrl")
            written += 1
    line()
    summary = ("%d record(s) link to issues on %s: %d MATCH, %d MISMATCH, %d NOT READ on %s."
               % (len(some), origin, counts["MATCH"], counts["MISMATCH"], counts["NOT READ"], target))
    if options.Apply:
        say("%s Re-pointed %d record(s) to %s; only issueUrl changed." % (summary, written, target))
    else:
        say("PREVIEW ONLY. %s Re-run with -Apply to re-point the MATCH records. A MISMATCH record is re-pointed only when named "
            "with -Id; a NOT READ record never is." % summary)
    if counts["NOT READ"]:
        raise Stop(99)  # a read that did not complete is an outward act that did not complete


def _attach(options):
    """The other form: one known issue, for one open record that has none."""
    number, signal_id = options.Issue, options.Id
    if options.given("From"):
        fail(90, "-From re-points records whose issues moved; -Issue attaches one issue to one record that has none. Use "
                 "one form per call." + _SENT_NOTHING)
    if number < 0:
        fail(90, "-Issue must be a positive GitHub issue number, e.g. -Issue 12." + _SENT_NOTHING)
    if blank(signal_id):
        fail(90, "-Id is required for '%s'." % options.Command)
    if not write_signal.is_id(signal_id):
        fail(90, "-Id '%s' is not one signal id. The attach form takes exactly one, e.g. -Id S0007.%s"
                 % (signal_id, _SENT_NOTHING))
    repo = _destination_or_fail(options)
    gh = _gh_or_fail("attach the issue from a shell where gh resolves.")
    write_signal.lock_store()
    path = write_signal.path_of(signal_id)
    if not exists(path):
        fail(94, "Signal '%s' does not exist.%s" % (signal_id, _SENT_NOTHING))
    signal = read_json(path)
    if signal is None:
        write_signal.unreadable(signal_id, path)
    if not stores.is_open(signal):
        fail(90, "Signal '%s' is %s, not OPEN. Only an open record is attached to an issue.%s"
                 % (signal_id, s(signal["state"]), _SENT_NOTHING))
    if prop(signal, "issue") is not None:
        fail(90, "Signal '%s' already holds issue #%s on %s. A record with a link is re-pointed with -From, never attached "
                 "again.%s" % (signal_id, s(signal["issue"]), outbound.issue_repo(signal, repo), _SENT_NOTHING))
    for other in stores.signals():
        if eq(prop(other, "issue"), number) and outbound.same_repo(outbound.issue_repo(other, repo), repo):
            fail(90, "Issue #%d on %s is already held here as signal %s. One issue, one local record.%s"
                     % (number, repo, s(other["id"]), _SENT_NOTHING))
    blocked = outward_blocked()
    if blocked is not None:
        fail(90, blocked_message(blocked, ["gh issue view %d --repo %s" % (number, repo)], _GH_FOUND))
    read, title, why = outbound.read_issue(gh, repo, number)
    if not read:
        fail(90, "Could not read issue #%d on %s: %s. Nothing was written." % (number, repo, why))
    if not eq(s(prop(signal, "issueTitle", "")), ""):
        wanted = [outbound.published_title(signal)]
    else:  # pushed by either title builder, if it was pushed at all
        wanted = [outbound.old_issue_title(signal), outbound.issue_title(signal)]
    same = title in [one_line(text) for text in wanted]
    line("%s  attach #%d on %s  %s" % (signal_id, number, repo,
                                       "MATCH" if same else "MISMATCH  (title there: %s)" % title))
    if not options.Apply:
        if same:
            say("PREVIEW ONLY. Re-run with -Apply to attach issue #%d on %s to %s." % (number, repo, signal_id))
        else:
            say("PREVIEW ONLY. The titles differ. Attach it only if this issue IS this record's report: re-run with -Apply "
                "-Detail '<why it is this record's issue>'.")
        return
    if not same and blank(options.Detail):
        fail(90, "The issue's title does not match signal '%s', so it is not attached without a reason: re-run with -Detail "
                 "'<why it is this record's issue>', which is recorded on it. Nothing was written." % signal_id)
    names = ["issue", "issueUrl", "issueTitle"]
    signal["issue"], signal["issueUrl"], signal["issueTitle"] = number, outbound.issue_link(repo, number), title
    if not same:
        signal["attachReason"] = Obj([("at", stamps.now()), ("reason", trim(options.Detail))])
        names.append("attachReason")
    write_signal.write_fields(path, signal, *names)
    say("Attached issue #%d on %s to %s: the record now holds its number, link and title." % (number, repo, signal_id))
