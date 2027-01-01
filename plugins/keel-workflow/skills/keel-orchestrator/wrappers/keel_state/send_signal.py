"""The verbs that reach GitHub: a push, an adoption, and a resolution that closes its issue.

Each asks first whether outward acts are blocked, and prints what it would have run. The text sent is
the text the preview showed, checked for findings, and goes to gh on its standard input.
"""
from . import locks, outbound, paths, rules, stamps, stores
from .files import write_guarded_json
from .netint import to_int
from .out import Stop, err, fail, line, say
from .proc import blocked_message, find_gh, outward_blocked, run
from .psjson import dumps, parse, read_json
from .psrules import (Obj, PSError, blank, eq, exists, lower_local, lst, match, prop, s, sort_unique, trim, ucut, ulen,
                      upper, upper_local)
from .write_signal import is_id, lock_store, not_an_id, one_line_title, path_of, save_new, write_fields

HELD = "-Apply sends nothing until it is cleared"
_CHOSEN = "gh WAS found and a destination WAS chosen - this "


def _post(gh, repo, tail, payload, fields):
    """POST to a repo's issues. The text is on standard input: a command line would mangle it."""
    return run(gh, ["api", "--method", "POST", "repos/%s/issues%s" % (repo, tail), "--input", "-", "--jq", fields],
               given=[dumps(payload, 6)])


def _why(answer):
    why = next((trim(text) for text in answer.output if not blank(text)), "")
    if ulen(why) > 160:
        why = ucut(why, 157) + "..."
    return "gh exited %d - %s" % (answer.code, why or "no output")


def _clearance(options, count):
    return Obj([("at", stamps.now()), ("reason", trim(options.Clearance)), ("findings", count)])


def _is_link(text):
    return match(r"^https://\S+$", text) is not None


# ------------------------------------------------------------------------ push --

def push(options, gh, repo, plan):
    """Send what the preview shows: an issue for each new record, a comment for each sighting."""
    blocked = outward_blocked()
    if blocked is not None:
        commands = []
        for one in plan:
            if one.is_new:
                commands.append("gh api --method POST repos/%s/issues" % repo)
            number = "<new>" if one.is_new else s(prop(one.signal, "issue", "?"))
            commands += ["gh api --method POST repos/%s/issues/%s/comments" % (one.repo, number)] * len(one.comments)
        fail(90, blocked_message(blocked, list(dict.fromkeys(commands)), _CHOSEN + "refusal says nothing about either. Nothing was "
                                 "pushed and no signal record was written."))
    for one in sort_unique([p.repo for p in plan]):
        outbound.say_visibility(gh, one)
    outbound.say_list_check()
    clears, held, named = options.given("Clearance"), [], 0
    for one in plan:
        signal_id = s(one.signal["id"])
        mine = clears and eq(signal_id, options.Id)
        one.cleared = mine and bool(one.found)
        named += len(one.found) if mine else 0
        if one.found:
            outbound.print_findings(signal_id, one.found, mine, HELD)
            if not mine:
                held.append(signal_id)
    if clears and not named:
        say("-Clearance is not needed: %s has no findings, so nothing was cleared or recorded." % options.Id)
    if held:
        fail(95, "Nothing was sent and no record was written: %d signal(s) hold findings not cleared: %s. Read each with "
                 "'signals-push -Id <id>' (a preview). To send one anyway, on the operator's answer for that signal, re-run with "
                 "-Apply -Id <id> -Clearance '<why it may be published>'. A clearance covers that one signal and is recorded on it."
             % (len(held), ", ".join(held)))
    failed = 0
    for one in plan:
        if one.is_new and not _create(options, gh, repo, one):
            failed += 1
            continue
        if prop(one.signal, "issue") is not None:
            failed += sum(not _comment(options, gh, one, sighting, body) for sighting, body in one.comments)
    if failed:
        raise Stop(99)


def _create(options, gh, repo, one):
    signal_id = s(one.signal["id"])
    answer = _post(gh, repo, "", Obj([("title", one.title), ("body", one.body)]), ".number,.html_url")
    if answer.code != 0:
        err("KEEL-STATE: %s NOT pushed: %s" % (signal_id, _why(answer)))
        return False
    number, link = None, ""
    for text in map(trim, answer.output):
        if number is None and match(r"^\d+$", text):
            number = to_int(text)
        elif not link and _is_link(text):
            link = text
    signal, names = one.signal, ["issue", "issueUrl", "pushedAt", "issueTitle"]
    signal["issue"], signal["issueUrl"], signal["pushedAt"], signal["issueTitle"] = number, link, stamps.now(), one.title
    if one.cleared:
        signal["pushClearance"] = _clearance(options, len(one.found))
        names.append("pushClearance")
    write_fields(path_of(signal_id), signal, *names)
    say("%s -> issue #%s  %s" % (signal_id, s(number), link))
    return True


def _comment(options, gh, one, sighting, body):
    signal, signal_id = one.signal, s(one.signal["id"])
    number, at = s(signal["issue"]), stamps.local(prop(sighting, "at", "?"))
    answer = _post(gh, one.repo, "/%s/comments" % number, Obj([("body", body)]), ".html_url")
    if answer.code != 0:
        err("KEEL-STATE: %s sighting of %s NOT posted: %s" % (signal_id, at, _why(answer)))
        return False
    link = next((text for text in map(trim, answer.output) if _is_link(text)), "")
    sighting["commentedAt"], sighting["commentUrl"] = stamps.now(), link
    if one.cleared:
        sighting["clearance"] = _clearance(options, len(one.found))
    signal["sightings"] = stores.sightings(signal)
    write_fields(path_of(signal_id), signal, "sightings")
    say("%s -> sighting of %s posted on #%s  %s" % (signal_id, at, number, link))
    return True


# ----------------------------------------------------------------------- adopt --

def adopt_signal(options):
    """Take an issue another keel instance filed into this machine's store, as a record to triage."""
    rules.require(options, "Project", "Phase", "Kind")
    rules.one_of(options.Kind, stores.SIGNAL_KINDS, "Kind")
    number = options.Issue
    if number <= 0:
        fail(90, "-Issue is required for 'adopt-signal' and must be a positive GitHub issue number, e.g. -Issue 12.")
    if options.Id and not is_id(options.Id):
        fail(90, "-Id '%s' is not a signal id. On 'adopt-signal' it is OPTIONAL and records the id this signal carries on the machine "
                 "that FILED it, e.g. -Id S0007." % options.Id)
    title = one_line_title(options.Title) if options.given("Title") else None
    repo = outbound.destination(options)
    if blank(repo):
        fail(90, outbound.NO_DESTINATION)
    gh = find_gh()
    if gh is None:
        fail(90, outbound.NO_GH + "adopt the issue from a shell where gh resolves.")
    blocked = outward_blocked()
    if blocked is not None:
        fail(90, blocked_message(blocked, ["gh issue view %d --repo %s" % (number, repo)], _CHOSEN + "refusal says nothing about "
                                 "either. No local record was written."))
    lock_store()
    for other in stores.signals():
        if eq(prop(other, "issue"), number) and outbound.same_repo(outbound.issue_repo(other, repo), repo):
            fail(90, "Issue #%d on %s is already held here as signal %s (project %s, state %s). One issue, one local record - "
                     "adopting it again would let two resolutions be written for it."
                 % (number, repo, s(other["id"]), s(other["project"]), s(other["state"])))
    answer = run(gh, ["issue", "view", str(number), "--repo", repo, "--json", "number,title,state,url"])
    if answer.code != 0:
        fail(90, "Could not read issue #%d on %s: gh exited %d. Nothing was written. gh said: %s"
             % (number, repo, answer.code, answer.text))
    try:
        issue = parse(answer.text)
    except PSError:
        issue = None
    if prop(issue, "number") is None:
        fail(90, "Issue #%d on %s returned no readable JSON. Nothing was written. gh said: %s" % (number, repo, answer.text))
    there, state, link = s(prop(issue, "title", "")), s(prop(issue, "state", "UNKNOWN")), s(prop(issue, "url", ""))
    record = Obj([
        ("id", None), ("project", options.Project), ("phase", options.Phase), ("kind", options.Kind), ("title", title),
        ("detail", there), ("evidence", "%s - GitHub issue #%d on %s, filed from another keel instance. The report body is on the "
                                        "issue." % (link, number, repo)),
        ("evidenceMode", "reference"), ("machine", paths.MACHINE_NAME), ("keelVersion", paths.keel_version()),
        ("release", paths.keel_release()), ("created", stamps.now()), ("state", "OPEN"), ("issue", number), ("issueUrl", link),
        ("pushedAt", None), ("issueCommentedAt", None), ("issueClosedAt", None), ("resolvedAs", None), ("resolution", None),
        ("resolvedAt", None),
        ("origin", Obj([("id", options.Id or None), ("machine", options.Name or None), ("project", options.Project),
                        ("phase", options.Phase), ("issueTitle", there), ("issueState", state), ("adoptedAt", stamps.now())]))])
    made = save_new(record)
    say("Adopted issue #%d as %s (%s) from %s %s. The issue is %s on %s."
        % (number, made, options.Kind, options.Project, options.Phase, state, repo))
    if title is not None:
        line("TITLE: " + outbound.issue_title(record))
    say("  This record is FOREIGN: it was filed on another machine and is marked '<' in 'signals'.")
    say("  It is excluded from 'signals-push' - it already has an issue and was never pushed from here.")
    say("  Triage it as any other signal: keel-state.ps1 resolve-signal -Id %s -As <PROMOTED|REJECTED|UNREPRODUCIBLE> -Detail "
        "'<why>' -CloseIssue" % made)
    say("  A PROMOTED verdict also needs -Addresses defect|instance. 'instance' leaves it OPEN and does not close the issue.")


# --------------------------------------------------------------------- resolve --

def resolve_signal(options):
    verdict, into = _resolve_options(options)
    signal_id, path = options.Id, path_of(options.Id)
    lock_store()
    if not exists(path):
        fail(94, "Signal '%s' does not exist." % signal_id)
    locks.note_read(path)
    signal = read_json(path)
    if signal is None:
        signal = Obj()
    _refuse_other_repo(signal, options)
    retry = _is_retry(signal, options, verdict)
    target = _read_target(signal, options, into, retry) if into else None
    scope = "" if retry else _scope(options, verdict)
    if retry:
        say("Signal %s is already %s; re-attempting the GitHub issue close only." % (signal_id, s(signal["state"])))
        if not blank(options.Addresses):
            say("  -Addresses is IGNORED on a retry: a retry re-attempts the close and does not amend a terminal resolution.")
        if not eq(options.Detail, prop(signal, "resolution", "")):
            say("  -Detail differs from the recorded resolution and is IGNORED: a retry does not amend a terminal resolution.")
    elif scope == "instance":
        _one_instance(signal, path, options)
        return
    else:
        _record(signal, path, options, verdict, scope, into)
        if target is not None:
            _carry_judgement(signal, target, signal_id, into)
    number = prop(signal, "issue")
    if number is None:
        return
    if not options.CloseIssue:
        say("  This command did not close issue #%s and did not read its state on GitHub. Re-run with -CloseIssue to close it, or "
            "close it by hand." % s(number))
    elif not _close(signal, path, options, verdict, into, target):
        raise Stop(99)


def _resolve_options(options):
    """(the verdict, the signal it was re-filed as), with each refusal that needs no reading."""
    rules.require(options, "Id")
    if not is_id(options.Id):
        not_an_id(options.Id)
    rules.require(options, "As")
    verdict, into = upper_local(options.As), ""
    rules.one_of(verdict, ("PROMOTED", "REJECTED", "UNREPRODUCIBLE", "REFILED"), "As")
    rules.require(options, "Detail")
    if verdict == "REFILED":
        if blank(options.Into):
            fail(95, "-Into S<nnnn> is required to resolve '%s' as REFILED: the open signal it was re-filed as, which carries the "
                     "defect on. Nothing was written." % options.Id)
        into = upper(trim(options.Into))
        if not is_id(into):
            fail(90, "-Into '%s' is not a signal id. Expected S<nnnn>, e.g. S0007. Nothing was written." % into)
        if eq(into, options.Id):
            fail(90, "-Into '%s' is the signal being resolved. A signal is re-filed as ANOTHER open signal. Nothing was written."
                 % into)
    elif not blank(options.Into):
        fail(90, "-Into is only meaningful with -As REFILED: it names the signal a re-filed one went to. A %s signal went nowhere. "
                 "Nothing was written." % verdict)
    if options.given("Clearance"):
        if not options.CloseIssue:
            fail(90, "-Clearance clears the findings in the closing comment, so it is only meaningful with -CloseIssue. Nothing was "
                     "written.")
        if blank(options.Clearance):
            fail(95, "-Clearance needs the reason the closing comment's findings may be published, in the operator's words. Nothing "
                     "was written.")
    return verdict, into


def _refuse_other_repo(signal, options):
    if not options.CloseIssue or blank(options.Repo) or prop(signal, "issue") is None:
        return
    linked, named = outbound.url_repo(s(prop(signal, "issueUrl", ""))), trim(options.Repo)
    if linked is not None and not outbound.same_repo(linked, options.Repo):
        fail(90, "Signal '%s' holds issue #%s on %s, not on %s. -CloseIssue acts on the repo the record names. If that issue moved to "
                 "%s under the same number, re-point the record first: keel-state.ps1 signals-relink -From %s -Repo %s (a preview; "
                 "add -Apply to write). Nothing was written and nothing was sent."
             % (options.Id, s(signal["issue"]), linked, named, named, linked, named))


def _is_retry(signal, options, verdict):
    """A record already resolved can only have its issue's close tried again."""
    if eq(signal["state"], "OPEN"):
        return False
    already = "Signal '%s' is already %s. Signals reach a terminal state once." % (options.Id, s(signal["state"]))
    if not options.CloseIssue:
        fail(90, already + " Re-run with -CloseIssue to re-attempt ONLY the GitHub issue close.")
    if not eq(prop(signal, "resolvedAs", ""), verdict):
        fail(90, "%s It was resolved as %s, not %s. A retry re-attempts the close; it does not change the verdict."
             % (already, s(prop(signal, "resolvedAs", "nothing")), verdict))
    if prop(signal, "issue") is None:
        fail(90, already + " It has no GitHub issue, so there is nothing to close.")
    if prop(signal, "issueClosedAt") is not None:
        fail(90, "%s Its issue #%s was closed on %s. There is nothing left to retry."
             % (already, s(signal["issue"]), stamps.local(signal["issueClosedAt"])))
    return True


def _read_target(signal, options, into, retry):
    """The signal a re-filed one went to, which carries the defect on and so must be open."""
    path = path_of(into)
    if not exists(path):
        fail(94, "-Into '%s': signal '%s' does not exist. Nothing was written." % (into, into))
    locks.note_read(path)
    target = read_json(path)
    if target is None:
        fail(96, "-Into '%s': the record at %s is empty or unreadable. Nothing was written." % (into, path))
    if retry:
        stored = s(prop(signal, "refiledInto", ""))
        if not eq(stored, into):
            fail(90, "Signal '%s' is already REFILED into %s, not %s (-Into). A retry re-attempts the close; it does not change where "
                     "the signal went. Nothing was written." % (options.Id, stored, into))
    elif not eq(target["state"], "OPEN"):
        fail(90, "-Into '%s' is %s, not OPEN. A signal is re-filed as an OPEN signal that carries the defect on. Nothing was written."
             % (into, s(target["state"])))
    if options.CloseIssue and prop(target, "issue") is None:
        fail(90, "-Into '%s' holds no GitHub issue yet, so the closing comment would point at nothing. Push it first: keel-state.ps1 "
                 "signals-push -Id %s (a preview; add -Apply to send), then re-run this command. Nothing was written and nothing was "
                 "sent." % (into, into))
    return target


def _scope(options, verdict):
    """What a promoted signal's fix addressed: the defect, or one instance of it. '' for the others."""
    if verdict != "PROMOTED":
        if not blank(options.Addresses):
            fail(90, "-Addresses is only meaningful with -As PROMOTED. A %s signal has no fix whose scope could be named." % verdict)
        return ""
    if blank(options.Addresses):
        fail(95, "-Addresses defect|instance is required to resolve '%s' as PROMOTED. Say what the fix addressed. 'defect' means the "
                 "class is fixed and the signal becomes terminal, as a PROMOTED always did. 'instance' means one occurrence is "
                 "fixed, the defect stands, and the signal STAYS OPEN. A fix to the one file a signal names can leave the same "
                 "defect in other files." % options.Id)
    scope = lower_local(options.Addresses)
    rules.one_of(scope, ("defect", "instance"), "Addresses")
    if scope == "instance" and options.CloseIssue:
        fail(90, "-CloseIssue cannot accompany -Addresses instance. The defect stands, so its issue stays open - closing it would "
                 "report a defect as fixed while it stands. Re-run with -Addresses defect when the class itself is fixed, and the "
                 "close happens then.")
    return scope


def _one_instance(signal, path, options):
    signal["instanceFixes"] = fixes = lst(prop(signal, "instanceFixes")) + [
        Obj([("at", stamps.now()), ("detail", options.Detail)])]
    write_guarded_json(path, signal)
    say("Signal %s -> PROMOTED, but an INSTANCE only: %s" % (options.Id, options.Detail))
    say("  The signal STAYS OPEN and its issue is not closed. The defect this instance belongs to is unfixed.")
    say("  %d instance fix(es) now recorded. Resolve with -Addresses defect once the class itself is fixed." % len(fixes))


def _record(signal, path, options, verdict, scope, into):
    signal["state"] = signal["resolvedAs"] = verdict
    signal["resolution"], signal["resolvedAt"] = options.Detail, stamps.now()
    if scope:
        signal["addresses"] = scope
    if into:
        signal["refiledInto"] = into
    write_guarded_json(path, signal)
    say("Signal %s -> %s%s: %s" % (options.Id, verdict, " into " + into if into else "", options.Detail))


def _carry_judgement(signal, target, signal_id, into):
    """A re-filed signal's last judgement goes with it, so its date to be read again is not lost."""
    old, new = lst(prop(signal, "judgements")), lst(prop(target, "judgements"))
    if not old:
        say("  No judgement to carry: %s holds none." % signal_id)
        return
    if new:
        say("  %s's last judgement is NOT carried onto %s: %s holds %d judgement(s) of its own."
            % (signal_id, into, into, len(new)))
        return
    carried = Obj(old[-1].items())
    carried["carriedFrom"] = signal_id
    target["judgements"] = [carried]
    write_guarded_json(path_of(into), target)
    on = s(prop(old[-1], "reviewOn", ""))
    say("  %s's last judgement (%s%s) is carried onto %s, marked carriedFrom %s, so %s's review state reads it."
        % (signal_id, s(prop(old[-1], "as", "?")), ", review " + on if on else "", into, signal_id, into))


# ------------------------------------------------------------- closing an issue --

def _close(signal, path, options, verdict, into, target):
    """Comment on the issue, then close it. False when a call to GitHub failed: what is recorded stands."""
    number, chosen = s(signal["issue"]), outbound.destination(options)
    if blank(chosen):
        say("  Issue #%s NOT closed: %s The local resolution IS recorded; re-run with -CloseIssue once a destination is chosen."
            % (number, outbound.NO_DESTINATION))
        return True
    repo, gh = outbound.issue_repo(signal, chosen), find_gh()
    if gh is None:
        say("  Issue #%s NOT closed: gh could not be resolved. Close it by hand, or re-run with -CloseIssue once it resolves."
            % number)
        return True
    if outward_blocked() is not None:
        say("  Issue #%s NOT closed: %s" % (number, blocked_message(outward_blocked(), [
            "gh api --method POST repos/%s/issues/%s/comments" % (repo, number), "gh issue close %s --repo %s" % (number, repo)],
            _CHOSEN + "says nothing about either. The local resolution IS recorded.")))
        return True
    if prop(signal, "issueCommentedAt") is None:
        body = _closing_text(signal, verdict, into, target, chosen)
        held, posted = _say_why_closed(signal, path, options, gh, repo, body)
        if not posted:
            return held
    answer = run(gh, ["issue", "close", number, "--repo", repo])
    if answer.code != 0:
        say("  Issue #%s NOT closed: %s" % (number, answer.text))
        say("  The closing comment is posted. Re-run the same command with -CloseIssue to retry the close.")
        return False
    signal["issueClosedAt"] = stamps.now()
    write_fields(path, signal, "issueClosedAt")
    say("  Closed issue #%s on %s." % (number, repo))
    return True


def _closing_text(signal, verdict, into, target, chosen):
    where = ""
    if target is not None:
        link = s(prop(target, "issueUrl", ""))
        if blank(link):
            link = outbound.issue_link(outbound.issue_repo(target, chosen), s(prop(target, "issue", "")))
        where = " into %s (%s)" % (into, trim(link))
    return "Resolved as %s%s: %s" % (verdict, where, s(prop(signal, "resolution", "")))


def _say_why_closed(signal, path, options, gh, repo, body):
    """(whether it was only held, whether it was posted) of the closing comment."""
    number, clears = s(signal["issue"]), options.given("Clearance")
    outbound.say_visibility(gh, repo)
    outbound.say_list_check()
    found = outbound.findings("", body, "comment")
    if found:
        outbound.print_findings(options.Id, found, clears, "the comment and the close are not made until it is cleared")
        if not clears:
            say("  Issue #%s NOT commented on or closed: the closing comment holds %d finding(s), named above by place and never by "
                "text. The local resolution IS recorded." % (number, len(found)))
            say("  To post it anyway, on the operator's answer: re-run the same command with -Clearance '<why it may be published>'.")
            return True, False
    elif clears:
        say("  -Clearance is not needed: the closing comment has no findings, so nothing was cleared or recorded.")
    answer = _post(gh, repo, "/%s/comments" % number, Obj([("body", body)]), ".html_url")
    if answer.code != 0:
        say("  Issue #%s NOT closed: the closing comment could not be posted - %s" % (number, answer.text))
        say("  Nothing was closed. Re-run the same command with -CloseIssue to retry.")
        return False, False
    signal["issueCommentedAt"], names = stamps.now(), ["issueCommentedAt"]
    if clears and found:
        signal["commentClearance"] = _clearance(options, len(found))
        names.append("commentClearance")
    write_fields(path, signal, *names)
    return True, True
