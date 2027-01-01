"""What each gate's artifact must say before its verdict is recorded. Every refusal here is exit 96."""
import re

from . import nethash, paths
from .out import fail
from .psjson import read_text
from .psrules import (Table, blank, cmatch, eq, exists, in_word, join, list_dir, lower_local, lst, match, net, prop, s,
                      trim, upper_local)

ARTIFACTS = {"ground": "grounding.md", "investigate": "investigation.md", "plan": "plan.md", "verify": "verify-report.md",
             "enact": "enact-record.md", "record": "delivery-record.md"}
# The verdicts that say the gate did not happen, so there is nothing to read.
_WITHOUT = {("investigate", "blocked"), ("plan", "rejected")}
_CHECK_ID = r"\|\s*[*_`]*\s*(W\d+\.\d+[a-z]?-C\d+)\s*[*_`]*\s*\|"


def lines_of(text):
    """Get-Content's lines."""
    lines = re.split(r"\r\n|\n|\r", text)
    return lines[:-1] if lines[-1] == "" else lines


# ---------------------------------------------------------------------- labels --
# A label is answered on its own line, or by a section under it: a heading, a bullet, a quotation and
# bold are all accepted round it.

def _label(line, label):
    """(what follows the label on its line, the level of its heading), None when the line does not open with it."""
    text = re.sub(r"^[ \t>]+", "", line)
    head = re.match(r"^(#{1,6})[ \t]+", text)
    level = len(head.group(1)) if head else 7
    for mark in (r"^#{1,6}[ \t]+", r"^[-*+][ \t]+", r"^\d+[.)][ \t]+", r"^[*_]{1,3}[ \t]*"):
        text = re.sub(net(mark), "", text)
    found = match("^" + re.escape(label) + r"[ \t]*[*_]{0,3}[ \t]*:?[ \t]*[*_]{0,3}[ \t]*(.*?)[ \t\r]*$", text)
    if found is None or in_word((text[len(label):] or " ")[0]):
        return None
    return re.sub(net(r"[*_`\s]+$"), "", found.group(1)), level


def _under(lines, start, level):
    """The lines of the section a label opens."""
    for line in lines[start + 1:]:
        line = line.rstrip("\r")
        head = re.match(r"^[ \t]*(#{1,6})[ \t]+", line)
        if head and len(head.group(1)) <= level:
            return
        yield line, head


def answered(lines, label, not_table_row=False):
    for place, line in enumerate(lines):
        found = _label(line, label)
        if found is None:
            continue
        if not blank(found[0]):
            return True
        for text, _ in _under(lines, place, found[1]):
            if not blank(text) and not (not_table_row and re.match(r"^[ \t>]*\|", text)):
                return True
    return False


def enumerated(lines, label):
    """Whether a label's section lists anything: a list, a table, a sub-heading or a code block."""
    for place, line in enumerate(lines):
        found = _label(line, label)
        if found is None:
            continue
        for text, head in _under(lines, place, found[1]):
            if head or re.match(net(r"^[ \t]*([-*+][ \t]|\d+[.)][ \t]|\||```|~~~)"), text):
                return True
    return False


def _must_answer(lines, name, label, why, **how):
    if not answered(lines, label, **how):
        fail(96, "'%s' must ANSWER '%s' - %s" % (name, label, why))


# ----------------------------------------------------------------------- gates --

def _act_log(folder, missing):
    log = join(folder, "act-log.md")
    if not exists(log):
        fail(96, missing)
    text = read_text(log)
    if not match("Done by:", text):
        fail(96, "'act-log.md' must carry a 'Done by:' line naming who acted.")
    if not match("Done on:", text):
        fail(96, "'act-log.md' must carry a 'Done on:' line dating the act.")


def _implement(phase, folder):
    actor = prop(phase, "actor", "agent")
    if not eq(actor, "agent"):
        _act_log(folder, "Gate 'implement' on a '%s' phase needs 'act-log.md' in '%s'. Found none." % (s(actor), folder))
        return
    repos = lst(prop(phase, "repos"))
    patches = list_dir(folder, lambda n: lower_local(n).startswith("changes-") and lower_local(n).endswith(".patch"))
    if not patches and not repos:
        _act_log(folder, "Gate 'implement' on an agent phase that declares no repos needs either a 'changes-<repo>.patch' or "
                         "an 'act-log.md' in '%s'. Found neither. If the phase produced code, declare its repo with add-repo "
                         "and revise-phase -Repos; if it produced documents, write act-log.md." % folder)
    elif not patches:
        fail(96, "Gate 'implement' on an agent phase needs at least one 'changes-<repo>.patch' in '%s'. Found none." % folder)
    for repo in repos:
        want = "changes-%s.patch" % s(repo)
        if not exists(join(folder, want)):
            fail(96, "Phase declares repo '%s' but '%s' is not in '%s'. Every declared repo gets its own patch (the "
                     "multi-repo trap)." % (s(repo), want, folder))


def _ground(phase, name, text, lines, config):
    _must_answer(lines, name, "Measured", "the label followed by what you actually ran or read, either on the same line or as "
                 "a section under it (charter P7). '## Measured' with a body counts; the word appearing inside a quotation or "
                 "a code span does not.")
    _must_answer(lines, name, "Not read", "the label followed by the gaps and why they did not matter. '## Not read' with a "
                 "body counts. An inventory whose gaps are unstated reads as complete.")


def _investigate(phase, name, text, lines, config):
    _must_answer(lines, name, "Positive control", "the second query proving the instrument would have found the thing had it "
                 "been there (charter P7). The label with nothing after it is not an answer.")


def _plan(phase, name, text, lines, config):
    _must_answer(lines, name, "Changes", "the label followed by what will change. '## Changes' with a body counts, and so does "
                 "'Changes:' with the list under it.")
    if not enumerated(lines, "Changes"):
        fail(96, "'plan.md' names 'Changes' but does not ENUMERATE anything under it - no list, table, sub-heading or code "
                 "block, only prose. 'Changes: none' is the case this refuses. Say which files, documents, forms, accounts or "
                 "money change, one item each.")


def _verify(phase, name, text, lines, config):
    rows = [line for line in lines if match(r"^\s*\|", line) and match(_CHECK_ID, line)]
    if not rows:
        fail(96, "'verify-report.md' has no check rows. Expected at least one table row naming a check id like '| %s-C1 |'."
             % s(phase["id"]))
    run_by = Table()
    for row in rows:
        found = cmatch(_CHECK_ID, row)
        check = found.group(1) if found else ""
        run_by[check] = run_by.get(check, False) or match("run-by:", row) is not None
    nobody = [check for check in nethash.in_order(run_by) if not run_by[check]]
    if nobody:
        fail(96, "%d check id(s) in 'verify-report.md' have no row carrying 'run-by:': %s. Who ran a check is part of the "
                 "result. A row repeating an id that another row already attributes is a recap, not a second unattributed "
                 "check." % (len(nobody), ", ".join(nobody)))
    _must_answer(lines, name, "Positive control", "what proves the checks would have failed had the work been wrong. Every "
                 "absence claim needs one (charter P7). The per-check table does NOT count: put the control on the label line, "
                 "or in prose under it.", not_table_row=True)


def _enact(phase, name, text, lines, config):
    _must_answer(lines, name, "Reversible", "none, partial or full, for the act in front of you (charter P21).")
    _must_answer(lines, name, "Observable", "yes or no, and how the outcome is read back (charter P21).")


def _record(phase, name, text, lines, config):
    phase_id = upper_local(s(phase["id"]))
    if phase_id not in text:
        fail(96, "'delivery-record.md' must name '%s' in uppercase - it is the only index across projects, and this check is "
                 "case-sensitive." % phase_id)
    for repo in lst(prop(phase, "repos")):
        if not match(re.escape(s(repo)), text):
            fail(96, "'delivery-record.md' does not mention declared repo '%s'. One evidence reference per declared repo."
                 % s(repo))
    docs = prop(config, "docs")
    docs = trim(docs) if isinstance(docs, str) else ""
    if docs:
        _must_answer(lines, name, "Docs impact", "this project declares a docs root ('%s'), so every delivery record says which "
                     "files under it this phase changed, or answers 'none'. What is required is the STATEMENT and not an edit: "
                     "'Docs impact: none' passes and is the common case." % docs)


_CONTRACTS = {"ground": _ground, "investigate": _investigate, "plan": _plan, "verify": _verify, "enact": _enact,
              "record": _record}


def check(phase, gate, verdict, slug, config):
    """Refuse a verdict whose artifact is missing or does not answer what its gate asks."""
    key = lower_local(gate)
    if key == "human" or eq(verdict, "N/A") or (key, lower_local(verdict)) in _WITHOUT:
        return
    folder = paths.phase_dir(slug, s(phase["id"]))
    if not exists(folder):
        fail(96, "Phase directory '%s' does not exist, so gate '%s' has no artifact. Write the artifact before recording a "
                 "verdict (charter P3)." % (folder, gate))
    if key == "implement":
        _implement(phase, folder)
        return
    name = ARTIFACTS[key]
    path = join(folder, name)
    if not exists(path):
        fail(96, "Gate '%s' requires '%s' in '%s'. It is not there." % (gate, name, folder))
    text = read_text(path)
    if blank(text):
        fail(96, "'%s' exists but is empty. An artifact that exists and says nothing is the failure this check is for." % name)
    _CONTRACTS[key](phase, name, text, lines_of(text), config)
