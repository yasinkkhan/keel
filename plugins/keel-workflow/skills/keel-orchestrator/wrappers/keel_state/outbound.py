"""What a published report says, where it goes, and what it is checked for before it leaves.

A report names this machine and its project by random codes, never by name. Its exact text is
checked for a private name, this machine's name and a user folder path; a finding holds the send
and never shows the text it found.
"""
import os
import re
import types
import uuid

from . import files, locks, paths, stamps
from .out import err, fail, line, say
from .proc import outward_blocked, run
from .psjson import decode, parse, read_json, read_plain
from .psrules import (WHITE, Obj, PSError, blank, caseless, content_bytes, delete_file, eq, exists, is_file, join,
                      last_blank, lower, match, net, one_line, prop, s, starts, trim, truth, ucut, ulen)

NO_DESTINATION = ("No report destination is chosen, so nothing was sent. Choose one with: keel-state.ps1 signals-target "
                  "-Repo owner/name (or pass -Repo owner/name on this call).")
NO_GH = "GitHub CLI not found. Looked on PATH and in the standard install locations. Install it, or "
TITLE_TEXT_MAX = 80
TITLE_PARAM_MAX = 100
EVIDENCE_REF_MAX = 240
_OLD_TITLE_MAX = 240


# ----------------------------------------------------------------- destination --

def is_repo(text):
    """owner/name, as GitHub allows them."""
    found = None if blank(text) else match(r"^[A-Za-z0-9][A-Za-z0-9-]{0,38}/([A-Za-z0-9._-]{1,100})$", text)
    return bool(found) and found.group(1) not in (".", "..")


def stored_destination():
    if not is_file(paths.SIGNALS_TARGET):
        return ""
    return trim(read_plain(paths.SIGNALS_TARGET) or "")


def destination(options):
    """Only what a person chose: -Repo on the call, or the stored value. The origin of the checkout
    this runs from is never read: a report would then go to whoever that belongs to."""
    if not blank(options.Repo):
        return trim(options.Repo)
    stored = stored_destination()
    return stored if is_repo(stored) else None


def issue_repo(signal, fallback):
    """The repo of a record's issue, from the link it stores: a number alone names another issue on
    every repo."""
    return url_repo(s(prop(signal, "issueUrl", ""))) or fallback


def url_repo(link):
    found = match(r"^https://github\.com/([A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9._-]+)/issues/\d+/?$", trim(link))
    return found.group(1) if found else None


def same_repo(a, b):
    return not blank(a) and not blank(b) and lower(trim(a)) == lower(trim(b))


def issue_link(repo, number):
    return "https://github.com/%s/issues/%s" % (repo, s(number))


# ---------------------------------------------------------------------- titles --

def derived_title(detail):
    """The detail's first sentence, cut to whole words."""
    first = re.split(r"\r?\n", trim(detail))[0]
    found = re.match(net(r"^(.*?[.!?])(?=\s|$)"), first)
    first = one_line(found.group(1) if found else first)
    if eq(first, ""):  # so is a text of characters that show nothing
        first = "(no detail)"
    if ulen(first) <= TITLE_TEXT_MAX:
        return first
    room = TITLE_TEXT_MAX - 3
    cut = ucut(first, room)
    if ucut(first, room + 1) != cut + " " and last_blank(cut) > 0:
        cut = ucut(cut, last_blank(cut))
    return cut.rstrip(WHITE) + "..."


def issue_title(signal):
    stored = trim(s(prop(signal, "title", "")))
    return "[signal:%s] %s" % (s(signal["kind"]), derived_title(s(signal["detail"])) if eq(stored, "") else stored)


def old_issue_title(signal):
    """The title every issue had before titles were short; only ever compared with, never sent."""
    text = "[signal:%s] %s" % (s(signal["kind"]), s(signal["detail"]))
    return text if ulen(text) <= _OLD_TITLE_MAX else ucut(text, _OLD_TITLE_MAX - 3) + "..."


def published_title(signal):
    """The title a record's issue was published with."""
    titles = s(prop(signal, "issueTitle", "")), s(prop(prop(signal, "origin"), "issueTitle", ""))
    return next((title for title in titles if not eq(title, "")), None) or old_issue_title(signal)


def read_issue(gh, repo, number):
    """(whether it was read, the title there, why not)."""
    answer = run(gh, ["issue", "view", s(number), "--repo", repo, "--json", "number,title,state,url"])
    if answer.code != 0:
        why = next((trim(text) for text in answer.output if not blank(text)), "")
        if ulen(why) > 160:
            why = ucut(why, 157) + "..."
        return False, "", "gh exited %d: %s" % (answer.code, why)
    try:
        title = prop(parse(answer.text), "title")
    except PSError:
        title = None
    if title is None:
        return False, "", "gh returned no readable title"
    return True, one_line(title), ""


# ---------------------------------------------------------------- machine code --

_MACHINE_CODE = re.compile(r"^m-[0-9a-f]{8}$")


def new_code(prefix):
    return prefix + uuid.uuid4().hex[:8]


def machine_code_if_any():
    """This machine's code, None with no file, 'BAD' when the file holds none. Makes nothing."""
    if not is_file(paths.MACHINE_CODE):
        return None
    text = trim(read_plain(paths.MACHINE_CODE) or "")
    return text if _MACHINE_CODE.search(text) else "BAD"


def bad_code_for_shared():
    fail(96, "'%s' does not hold a machine code (m- and eight lowercase hex characters). In a project that shares its "
             "progress this machine is named by that code, so it is not replaced on its own: deleting the file makes a new "
             "code, and this machine is then a new machine in every such project, registered again there with 'join -As "
             "<person id>'. Nothing was written." % paths.MACHINE_CODE)


def machine_code(shared=False):
    """The code a published report names this machine by, made on first need.

    Made through a temporary file and a move that refuses a name that exists, so two first uses at
    once cannot leave two codes. A file that holds no code is refused, not replaced: replacing it
    would change this machine's identity in published reports without anyone deciding it.
    """
    if not is_file(paths.MACHINE_CODE):
        made = join(paths.HOME, "machine-code.%s.tmp" % uuid.uuid4().hex)
        files.write_text(made, new_code("m-"))
        try:
            move_new(made, paths.MACHINE_CODE)
        except OSError:
            remove(made)
    code = machine_code_if_any()
    if code in (None, "BAD"):
        if shared:
            bad_code_for_shared()
        fail(96, "'%s' does not hold a machine code (m- and eight lowercase hex characters). Delete it and a new code is "
                 "made on the next push. Nothing was sent." % paths.MACHINE_CODE)
    return code


def move_new(source, target):
    if os.name == "nt":
        os.rename(source, target)  # refuses a target that exists
    else:
        os.link(source, target)
        os.unlink(source)


def remove(path):
    try:
        if exists(path):
            delete_file(path)
    except OSError as problem:
        err("KEEL-STATE: could not remove temp file '%s' (%s). It is harmless; delete it by hand."
            % (path, problem.strerror))


# --------------------------------------------------------------- project codes --
# One file under the state home: name -> code, and whether the operator allowed the name itself.
# Read and written only under its own lock, let go at once.

_PROJECT_CODE = re.compile(r"^proj-[0-9a-f]{8}$")
_shown = {}


def _bad_store():
    fail(96, "'%s' does not hold keel's project codes (a 'projects' list, each entry a project name and a code of proj- and "
             "eight lowercase hex characters). Published reports name each project by the code it holds, so it is not "
             "replaced on its own: deleting it makes a new code for each project at its next push or preview, and issues "
             "already published keep the old codes. Nothing was written or sent." % paths.PROJECT_CODES)


def enter_codes():
    locks.enter(paths.PROJECT_CODES, "the project code store")
    locks.note_read(paths.PROJECT_CODES)


def leave_codes():
    locks.leave(paths.PROJECT_CODES)


def read_codes():
    if not is_file(paths.PROJECT_CODES):
        return []
    try:
        held = read_json(paths.PROJECT_CODES)
    except PSError:
        held = None
    if not isinstance(held, Obj) or not held.has("projects"):
        _bad_store()
    entries = held.raw("projects")
    entries = entries if isinstance(entries, list) else [entries]
    for entry in entries:
        if blank(prop(entry, "project", "")) or not _PROJECT_CODE.search(s(prop(entry, "code", ""))):
            _bad_store()
    return entries


def find_code(entries, project):
    for entry in entries:
        if eq(s(prop(entry, "project", "")), project):
            return entry
    return None


def name_allowed(entry):
    return truth(prop(entry, "nameAllowed", False))


def new_entry(entries, project):
    taken = [s(prop(e, "code", "")) for e in entries]
    code = new_code("proj-")
    while code in taken:
        code = new_code("proj-")
    return Obj([("project", project), ("code", code), ("nameAllowed", False), ("allowedAt", None)])


def write_codes(entries):
    files.write_guarded_json(paths.PROJECT_CODES, Obj([("projects", entries)]))


def public_name(project):
    """What a published line names a project by: its name once allowed, else its code."""
    if blank(project) or project == "?":
        return "?"
    key = lower(project)
    if key not in _shown:
        enter_codes()
        entries = read_codes()
        entry = find_code(entries, project)
        if entry is None:
            entry = new_entry(entries, project)
            write_codes(entries + [entry])
        leave_codes()
        _shown[key] = project if name_allowed(entry) else s(entry["code"])
    return _shown[key]


# -------------------------------------------------------------------- findings --
# The list and its rules are the product's own private-names check's, read a second time here
# because a shipped plugin cannot call a product script.

USER_PATH = re.compile(r"(?<![A-Za-z0-9_])(?:[A-Za-z]:[\\/]+|/[A-Za-z]/)Users(?![A-Za-z0-9_])", re.IGNORECASE)
_list = {}


def _private_names():
    if "entries" in _list:
        return _list["entries"]
    entries = []
    _list["missing"] = not is_file(paths.PRIVATE_NAMES)
    if not _list["missing"]:
        rows = re.split(r"\r\n|\n|\r", decode(content_bytes(paths.PRIVATE_NAMES)))
        for number, row in enumerate(rows, 1):
            text = trim(row)
            if eq(text, "") or starts(text, "#"):
                continue
            word = starts(text, "word:")
            if word:
                text = trim(text[5:])
            usable = text != "" and text.isascii() and '"' not in text
            entries.append((number, word, text, usable))
    _list["entries"] = entries
    return entries


def _checks():
    out = []
    for number, word, text, usable in _private_names():
        if not usable:
            out.append(("a private-names entry this check cannot read", number, None))
        elif word:
            out.append(("a private-names entry", number,
                        re.compile("(?<![A-Za-z0-9_])" + re.escape(text) + "(?![A-Za-z0-9_])")))
        else:
            out.append(("a private-names entry", number, re.compile(re.escape(text), re.IGNORECASE)))
    if not blank(paths.MACHINE_NAME):
        name = re.escape(trim(paths.MACHINE_NAME))
        out.append(("this machine's name", 0,
                    re.compile("(?<![A-Za-z0-9_])" + name + "(?![A-Za-z0-9_])", re.IGNORECASE)))
    out.append(("a user folder path", 0, USER_PATH))
    return out


def findings(title, body, body_name, more=()):
    """One finding per category and list line, with every place it occurs."""
    parts = [("title", title)] if title else []
    texts = [(body_name, body)] + [(name, text) for name, text in more if text]
    for name, text in texts:
        parts += [("%s line %d" % (name, i), row) for i, row in enumerate(text.split("\n"), 1)]
    out = []
    for category, number, pattern in _checks():
        if pattern is None:
            places = ["every text, until that list line is rewritten"]
        else:
            places = [place for place, text in parts if pattern.search(caseless(text))]
        if places:
            out.append(types.SimpleNamespace(category=category, line=number, places=places))
    return out


def print_findings(signal_id, found, cleared, held):
    if not found:
        line("FINDINGS: 0")
        return
    line("FINDINGS: %d - %s" % (len(found), "cleared by -Clearance on this call" if cleared else "HELD - " + held))
    for one in found:
        what = one.category + (", list line %d" % one.line if one.line > 0 else "")
        line("  %s  %s: %s" % (signal_id, what, ", ".join(one.places)))


def say_list_check():
    _private_names()
    if _list["missing"]:
        say("private names: NOT CHECKED - no list at %USERPROFILE%\\.keel\\private-names.txt; this machine's name and user "
            "folder paths are still checked.")


# ------------------------------------------------------------------ visibility --

def _visibility(gh, repo):
    blocked = outward_blocked()
    if blocked is not None:
        return "could not tell", "the read was not made: " + blocked
    answer = run(gh, ["repo", "view", repo, "--json", "visibility", "--jq", ".visibility"])
    if answer.code != 0:
        return "could not tell", "gh exited %d" % answer.code
    said = next((trim(text) for text in answer.output if not blank(text)), "")
    if said in ("PUBLIC", "PRIVATE"):
        return lower(said), ""
    if re.search(r"^[A-Z]{1,20}$", said):
        return "could not tell", "GitHub answered " + said
    return "could not tell", "an answer that is neither PUBLIC nor PRIVATE"


def say_visibility(gh, repo):
    word, why = _visibility(gh, repo)
    say("Destination visibility: %s (%s)%s. It informs and never decides: a finding holds on a private repo too."
        % (word, repo, " - " + why if why else ""))


# ---------------------------------------------------------------------- bodies --

def issue_body(signal):
    rows = ["**Signal %s** filed from project `%s`, phase `%s`."
            % (s(signal["id"]), public_name(s(prop(signal, "project", ""))), s(signal["phase"])),
            "", "| | |", "|---|---|",
            "| Kind | `%s` |" % s(signal["kind"]),
            "| Filed | %s |" % s(stamps.to_utc(signal["created"])),
            "| Machine | %s |" % machine_code()]
    rows += _versions(signal) + _report(s(signal["detail"]), s(signal["evidence"]))
    rows += ["Filed by `keel-state.ps1`. A signal is a REPORT, not a change (charter P25): promotion is",
             "decided in keel with the other projects in view. `unsafe` and `refusal` act at n=1;",
             "`gap` and `friction` wait for a second project or an argued exception."]
    return "\n".join(rows)


def sighting_comment(signal, sighting):
    rows = ["**Signal %s seen again**, from project `%s`, phase `%s`."
            % (s(signal["id"]), public_name(s(prop(sighting, "project", "?"))), s(prop(sighting, "phase", "?"))),
            "", "| | |", "|---|---|",
            "| Kind | `%s` |" % s(signal["kind"]),
            "| Seen | %s |" % s(stamps.to_utc(prop(sighting, "at", "?"))),
            "| Machine | %s |" % machine_code()]
    rows += _versions(sighting) + _report(s(prop(sighting, "detail", "")), s(prop(sighting, "evidence", "")))
    rows += ["Recorded by `keel-state.ps1 signal -Id` as a further sighting of this open signal, and posted by",
             "`signals-push`. It is evidence for the report above, not a second report."]
    return "\n".join(rows)


def _versions(held):
    return ["| keel release | %s |" % s(prop(held, "release", "not recorded")),
            "| keel-workflow plugin | %s |" % s(prop(held, "keelVersion", "unknown")),
            "| Evidence mode | %s |" % s(prop(held, "evidenceMode", "literal")), ""]


def _report(detail, evidence):
    return ["### What happened", "", detail, "", "### Evidence", "", "```", evidence, "```", "", "---", ""]
