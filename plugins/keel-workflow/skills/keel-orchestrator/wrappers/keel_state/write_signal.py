"""The verbs that file and judge a signal on this machine, and where reports go. Nothing here is sent."""
import re
import uuid

from . import locks, outbound, paths, rules, stamps, stores
from .files import ensure_dir, write_guarded_json, write_json, write_text
from .netint import to_int
from .out import fail, say
from .psjson import read_json
from .psrules import (Obj, PSError, blank, delete_file, eq, exists, join, list_dir, lower_local, lst, match, prop, s,
                      trim, ulen, upper_local)
from .state import assert_phase_id, phase_or_fail, read_state

STORE = "the signal store"


def path_of(signal_id):
    return join(paths.SIGNALS, signal_id + ".json")


def is_id(text):
    return match(r"^S\d{4}$", text) is not None


def not_an_id(value):
    fail(90, "-Id '%s' is not a signal id. Expected S<nnnn>, e.g. S0007." % value)


def unreadable(signal_id, path):
    fail(96, "Signal '%s' did not parse to an object. The file at '%s' is empty or truncated." % (signal_id, path))


def lock_store():
    locks.enter(paths.SIGNALS, STORE)


def one_line_title(value, why=""):
    """A -Title: one line, short enough for an issue's title."""
    if blank(value) or re.search("[\r\n]", value) or ulen(trim(value)) > outbound.TITLE_PARAM_MAX:
        fail(90, "-Title must be one line of 1 to %d characters%s. Nothing was written." % (outbound.TITLE_PARAM_MAX, why))
    return trim(value)


# ------------------------------------------------------------------- the store --

def save_new(signal):
    """File a signal under the next free id. The id is taken by a move that refuses a name that exists."""
    ensure_dir(paths.SIGNALS)
    for _ in range(50):
        taken = list_dir(paths.SIGNALS, lambda name: match(r"^S\d+\.json$", name))
        highest = max([0] + [to_int(name[1:-5]) for name in taken])
        if highest == (1 << 31) - 1:
            raise PSError("Error formatting a string: Format specifier was invalid..")
        signal["id"] = made = "S%04d" % (highest + 1)
        temp = join(paths.SIGNALS, ".new-%s.tmp" % uuid.uuid4().hex)
        write_json(temp, signal)
        try:
            outbound.move_new(temp, path_of(made))
        except FileExistsError:
            outbound.remove(temp)
            continue
        locks.wrote(path_of(made))
        return made
    return fail(89, "Fifty signal ids in a row were taken by other filings while this one was being written. %s Re-run the "
                    "command." % locks.written_note())


def write_fields(path, signal, *names):
    """Put some of a record's fields into the record as it is on disk now.

    Another writer may have changed the rest while GitHub was being asked.
    """
    try:
        fresh = read_json(path)
    except PSError:
        fresh = None
    if fresh is None:
        fresh = signal
    else:
        for name in names:
            fresh[name] = signal.raw(name)
    write_json(path, fresh)
    locks.note_written(path)


# --------------------------------------------------------------------- signal --

def signal(options):
    project = paths.project_or_fail(options.Path)
    sighting = not blank(options.Id)
    if sighting and not is_id(options.Id):
        fail(90, "-Id '%s' is not a signal id. Expected S<nnnn>, e.g. S0007. With -Id, 'signal' records a sighting of that open "
                 "signal." % options.Id)
    if not sighting:
        rules.require(options, "Kind")
    if options.Kind:
        rules.one_of(options.Kind, stores.SIGNAL_KINDS, "Kind")
    rules.require(options, "Detail")
    title = None
    if options.given("Title"):
        if sighting:
            fail(90, "-Title names a new signal's issue. A sighting is posted as a comment on its signal's issue and has no title of "
                     "its own: drop -Title, or drop -Id to file a new signal. Nothing was written.")
        title = one_line_title(options.Title, ": it is the issue's title, and the whole detail goes in the body")
    if blank(options.Phase):
        fail(97, "-Phase is required. A signal cites the moment it came from; a signal with no phase behind it is a wish (charter "
                 "P25).")
    assert_phase_id(options.Phase)
    if blank(options.Evidence):
        fail(97, "-Evidence is required: the command and its actual output, or a path. A paraphrase is not evidence (charter P25).")
    phase_or_fail(read_state(project.slug), options.Phase)
    mode = _evidence_mode(project, options.Evidence)
    if sighting:
        _sighting(project, options, mode)
        return
    made = save_new(Obj([
        ("id", None), ("project", project.slug), ("phase", options.Phase), ("kind", options.Kind), ("title", title),
        ("detail", options.Detail), ("evidence", options.Evidence), ("evidenceMode", mode), ("machine", paths.MACHINE_NAME),
        ("keelVersion", paths.keel_version()), ("release", paths.keel_release()), ("created", stamps.now()), ("state", "OPEN"),
        ("issue", None), ("issueUrl", None), ("pushedAt", None), ("issueCommentedAt", None), ("issueClosedAt", None),
        ("resolvedAs", None), ("resolution", None), ("resolvedAt", None)]))
    say("Filed signal %s (%s) from %s %s. Evidence mode: %s." % (made, options.Kind, project.slug, options.Phase, mode))
    say("  This does NOT change keel. It is triaged in a keel session (charter P25).")
    if outbound.destination(options) is not None:
        say("  It is LOCAL until pushed. Run: keel-state.ps1 signals-push   (preview, then -Apply)")
    else:
        _say_no_destination()


def _say_no_destination():
    say("  It is LOCAL. No report destination is chosen, so it stays on this machine: keel-state.ps1 signals-target -Repo "
        "owner/name")


def _evidence_mode(project, evidence):
    if not paths.is_quarantined(paths.read_config(project.config)):
        return "literal"
    several = re.search("[\r\n]", evidence) is not None
    if several or ulen(evidence) > outbound.EVIDENCE_REF_MAX:
        fail(97, "Project '%s' has quarantine on, so a signal's evidence must be a REFERENCE, not content: a local path plus a short "
                 "description, on one line, at most %d characters. You supplied %d characters%s. A signal leaves this machine; "
                 "pasted output from a quarantined project cannot be unsent (charter P23, P26)."
             % (project.slug, outbound.EVIDENCE_REF_MAX, ulen(evidence), " across multiple lines" if several else ""))
    return "reference"


def _sighting(project, options, mode):
    path = path_of(options.Id)
    lock_store()
    if not exists(path):
        fail(94, "Signal '%s' does not exist. Nothing was written." % options.Id)
    locks.note_read(path)
    held = read_json(path)
    if held is None:
        unreadable(options.Id, path)
    if not eq(held["state"], "OPEN"):
        fail(90, "Signal '%s' is %s, not OPEN. A sighting is recorded on an open signal; a defect seen again after its signal was "
                 "resolved is a new signal, filed without -Id. Nothing was written." % (options.Id, s(held["state"])))
    if options.Kind and not eq(options.Kind, held["kind"]):
        fail(90, "-Kind %s does not match signal '%s', which is %s. A sighting takes its signal's kind: drop -Kind. Nothing was "
                 "written." % (options.Kind, options.Id, s(held["kind"])))
    trail = stores.sightings(held) + [Obj([
        ("at", stamps.now()), ("project", project.slug), ("phase", options.Phase), ("detail", options.Detail),
        ("evidence", options.Evidence), ("evidenceMode", mode), ("machine", paths.MACHINE_NAME),
        ("keelVersion", paths.keel_version()), ("release", paths.keel_release()), ("commentedAt", None), ("commentUrl", None)])]
    held["sightings"] = trail
    write_guarded_json(path, held)
    say("Recorded a sighting of signal %s (%s) from %s %s: %d sighting(s) now on it. No new signal was filed."
        % (options.Id, s(held["kind"]), project.slug, options.Phase, len(trail)))
    if outbound.destination(options) is None:
        _say_no_destination()
    elif prop(held, "issue") is not None:
        say("  It is LOCAL until 'signals-push' posts it as a comment on issue #%s   (preview, then -Apply)" % s(held["issue"]))
    else:
        say("  The signal is not pushed yet: 'signals-push' creates its issue, then posts this as a comment   (preview, then "
            "-Apply)")


# ---------------------------------------------------------------- judge-signal --

def judge_signal(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Id")
    if not is_id(options.Id):
        not_an_id(options.Id)
    if blank(options.Phase):
        fail(97, "-Phase is required. A judgement is an act with an AUTHOR: it records which phase read this signal and reached a "
                 "verdict, which is exactly what distinguishes it from an inference drawn from elapsed workstreams (charter P25).")
    assert_phase_id(options.Phase)
    rules.require(options, "As")
    verdict, scope, review = upper_local(options.As), "", options.ReviewOn
    rules.one_of(verdict, ("DEPRIORITISED", "CONFIRMED"), "As")
    if verdict == "DEPRIORITISED" and blank(review):
        fail(95, "-ReviewOn is required for a DEPRIORITISED judgement: the date this signal gets looked at again. A deferral with no "
                 "return date is a signal dropped quietly, which is what this verdict exists NOT to be (CHARTER.md P5).")
    if not blank(review):
        rules.date(review, "ReviewOn")
    rules.require(options, "Detail")
    if not blank(options.Addresses):
        scope = lower_local(options.Addresses)
        rules.one_of(scope, ("defect", "instance"), "Addresses")
    phase_or_fail(read_state(project.slug), options.Phase)
    path = path_of(options.Id)
    lock_store()
    if not exists(path):
        fail(94, "Signal '%s' does not exist." % options.Id)
    locks.note_read(path)
    held = read_json(path)
    if held is None:
        unreadable(options.Id, path)
    if not eq(held["state"], "OPEN"):
        fail(90, "Signal '%s' is %s, not OPEN. A judgement records that an OPEN signal was read and believed; one that has reached a "
                 "terminal verdict already carries its answer." % (options.Id, s(held["state"])))
    entry = Obj([("at", stamps.now()), ("phase", options.Phase), ("as", verdict)])
    if scope:
        entry["addresses"] = scope
    if not blank(review):
        entry["reviewOn"] = review
    entry["detail"] = options.Detail
    held["judgements"] = trail = lst(prop(held, "judgements")) + [entry]
    write_guarded_json(path, held)
    say("Signal %s judged %s by %s. It STAYS OPEN: %s" % (options.Id, verdict, options.Phase, options.Detail))
    say("  %d judgement(s) now recorded. This is NOT a terminal verdict, and no issue is closed." % len(trail))
    if verdict == "DEPRIORITISED":
        say("  DEPRIORITISED = judged real and consciously not scheduled. A later triage reads this instead of re-deriving it.")
    else:
        say("  CONFIRMED = judged real and still queued. Re-judge it only where the surface it names has moved.")
    if not blank(review):
        say("  Review on %s. This does NOT close anything: the date re-raises the signal, it never resolves it (CHARTER.md P5)."
            % review)


# --------------------------------------------------- where reports go, and names --

def set_target(options):
    if options.given("Repo") and options.Clear:
        fail(90, "Pass -Repo owner/name OR -Clear, not both.")
    if options.Clear:
        if exists(paths.SIGNALS_TARGET):
            delete_file(paths.SIGNALS_TARGET)
            say("Report destination cleared. Signals now stay on this machine until one is chosen.")
        else:
            say("No report destination was set. Nothing changed.")
        return
    new = trim(options.Repo)
    if not outbound.is_repo(new):
        fail(90, "-Repo '%s' is not owner/name (for example octo-org/keel-reports). Nothing was changed." % options.Repo)
    write_text(paths.SIGNALS_TARGET, new)
    say("Report destination set: %s. 'signals-push -Apply' will create issues there." % new)
    say("  Stored in %s. Change it with -Repo, remove it with -Clear." % paths.SIGNALS_TARGET)


def check_name_options(options):
    given = options.given("Project")
    if options.Allow and options.Clear:
        fail(90, "Pass -Allow OR -Clear, not both. Nothing was changed.")
    if (options.Allow or options.Clear) and not given:
        fail(90, "-Allow and -Clear act on one project: name it with -Project <name>, as 'keel-state.ps1 signals-name' lists them. "
                 "Nothing was changed.")
    if given and not options.Allow and not options.Clear:
        fail(90, "-Project needs -Allow, so reports from it name it by name, or -Clear, so they name it by its code again. "
                 "'keel-state.ps1 signals-name' alone lists every project. Nothing was changed.")
    if given and blank(options.Project):
        fail(90, "-Project is empty: name a project as 'keel-state.ps1 signals-name' lists them. Nothing was changed.")


def set_name(options, known):
    """Allow a project's name in published reports, or withdraw it."""
    wanted = trim(options.Project)
    name = next((one for one in known if eq(one, wanted)), None)
    if name is None:
        fail(91, "No project '%s' is known on this machine: the projects home holds no state for it, no signal record names it and "
                 "the code store holds no code for it. 'keel-state.ps1 signals-name' lists the projects this machine knows. Nothing "
                 "was changed." % wanted)
    outbound.enter_codes()
    entries = outbound.read_codes()
    entry = outbound.find_code(entries, name)
    allowed = entry is not None and outbound.name_allowed(entry)
    if options.Allow:
        if allowed:
            say("Project '%s' is already allowed: published reports from it name it by name. Nothing changed." % name)
            return
        if entry is None:
            entry = outbound.new_entry(entries, name)
            entries = entries + [entry]
        entry["nameAllowed"], entry["allowedAt"] = True, stamps.now()
        outbound.write_codes(entries)
        say("Project '%s': published reports and sightings sent from this machine now name it by name, in place of its code %s. "
            "Withdraw it with: keel-state.ps1 signals-name -Project %s -Clear" % (name, s(entry["code"]), name))
        say("  Issues already published keep what they were sent with.")
        return
    if entry is None:
        say("Project '%s' was not allowed and has no code yet: one is made at its first push or preview, and published reports from "
            "it carry that code. Nothing changed." % name)
        return
    if not allowed:
        say("Project '%s' was not allowed: published reports from it already name it by its code %s. Nothing changed."
            % (name, s(entry["code"])))
        return
    entry["nameAllowed"], entry["allowedAt"] = False, None
    outbound.write_codes(entries)
    say("Project '%s': published reports and sightings sent from this machine name it by its code %s again. Issues already "
        "published keep what they were sent with." % (name, s(entry["code"])))
