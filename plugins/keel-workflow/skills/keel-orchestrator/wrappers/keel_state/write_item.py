"""Work sent from one project on this machine to another, and its answer."""
import re
import uuid

from . import locks, outbound, paths, rules, stamps, stores
from .files import ensure_dir, write_guarded_json, write_json
from .netint import to_int
from .out import fail, say
from .plan_items import find_node, find_phase, is_ws, stage
from .psrules import Obj, blank, eq, join, list_dir, lower, match, prop, s, trim, ulen
from .state import assert_phase_id, phase_or_fail, read_state

_STORE = "the item store"
_TITLE_MAX = 100


def _receiver(name):
    """A project this machine knows, in the case its folder has, None for none."""
    for folder in stores.project_folders():
        if eq(folder, name) and stores.known_project(join(paths.PROJECTS, folder)) is not None:
            return folder
    return None


def _next_id():
    highest = 0
    for name in list_dir(paths.ITEMS, lambda n: match(r"^I\d{4}\.json$", n)):
        highest = max(highest, to_int(name[1:5]))
    return "I%04d" % (highest + 1)


def _refuse_content(project, detail):
    """The receiving project may copy an item into its tracked files, so a quarantined one sends a reference."""
    several = re.search("[\r\n]", detail) is not None
    if several or ulen(detail) > outbound.EVIDENCE_REF_MAX:
        fail(97, "Project '%s' has quarantine on, so an item's detail must be a REFERENCE, not content: a local path plus a short "
                 "description, on one line, at most %d characters. You supplied %d characters%s. The receiving project may copy an "
                 "item's text into its tracked files (charter P23). Nothing was written."
             % (project.slug, outbound.EVIDENCE_REF_MAX, ulen(detail), " across multiple lines" if several else ""))


def send(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "To", "Title", "Detail")
    title, to = trim(options.Title), trim(options.To)
    if re.search("[\r\n]", options.Title) or ulen(title) > _TITLE_MAX:
        fail(90, "-Title must be one line of 1 to %d characters: it is what the receiving project's status shows. The whole of the "
                 "work goes in -Detail. Nothing was written." % _TITLE_MAX)
    if eq(to, project.slug):
        fail(90, "-To '%s' is this project. An item carries work from one project to another; work for this project is planned here, "
                 "with add-workstream or add-phase. Nothing was written." % to)
    receiver = _receiver(to)
    if receiver is None:
        fail(91, "No project '%s' is known on this machine: the projects home holds no state.json and no state.json.shared-* for it. "
                 "'keel-state.ps1 list' prints the projects this machine knows, and -To takes one of their names. Nothing was "
                 "written." % to)
    phase = None
    if not blank(options.Phase):
        phase = options.Phase
        assert_phase_id(phase)
        phase_or_fail(read_state(project.slug), phase)
    if paths.is_quarantined(paths.read_config(project.config)):
        _refuse_content(project, options.Detail)
    locks.enter(paths.ITEMS, _STORE)
    ensure_dir(paths.ITEMS)
    made = _next_id()
    path, temp = join(paths.ITEMS, made + ".json"), join(paths.ITEMS, ".new-%s.tmp" % uuid.uuid4().hex)
    write_json(temp, Obj([
        ("id", made), ("from", project.slug), ("fromPhase", phase), ("to", receiver), ("title", title), ("detail", options.Detail),
        ("created", stamps.now()), ("keelVersion", paths.keel_version()), ("state", "SENT"), ("answeredAt", None), ("into", None),
        ("reason", None)]))
    try:
        outbound.move_new(temp, path)
    except FileExistsError:
        outbound.remove(temp)
        fail(89, "Item id %s was taken by another command while this one held the item store's lock, which a copy of keel without "
                 "that lock can do. %s Re-run the command." % (made, locks.written_note()))
    locks.wrote(path)
    say("Sent item %s to '%s': %s" % (made, receiver, title))
    say("  It is in this machine's item store; nothing was written in either project. '%s' sees it in its status until it answers it "
        "there with answer-item, and 'items' here shows the answer." % receiver)


def _answer(options):
    """(accepted or declined, where it lands), with each refusal that needs no reading."""
    rules.require(options, "Id")
    if not match(r"^I\d{4}$", options.Id):
        fail(90, "-Id '%s' is not an item id. Expected I<nnnn>, e.g. I0001. Nothing was written." % options.Id)
    rules.require(options, "As")
    rules.one_of(options.As, ("accepted", "declined"), "As")
    if lower(options.As) == "declined":
        if not blank(options.Into):
            fail(90, "-Into names where an accepted item lands; a declined item lands nowhere. Drop -Into. Nothing was written.")
        if blank(options.Detail):
            fail(95, "-Detail is required to decline an item: the reason is what the sending project reads in 'items'. Nothing was "
                     "written.")
        return False, None
    if blank(options.Into):
        fail(90, "-Into is required to accept an item: the workstream (W<n>) or phase (W<n>.<p>) in this project that now carries "
                 "it. Register new work with add-workstream or add-phase first. Nothing was written.")
    into = trim(options.Into)
    if not match(r"^W\d+(\.\d+[a-z]?)?$", into):
        fail(90, "-Into '%s' is not a workstream or phase id. Expected W<n> or W<n>.<p>, e.g. W4 or W4.2. Nothing was written."
             % into)
    if not blank(options.Detail):
        fail(90, "-Detail is the reason an item is declined. An accepted item records where it landed, with -Into: drop -Detail. "
                 "Nothing was written.")
    return True, into


def _refuse_landing(state, into):
    """An item accepted into work that is over would land in no order."""
    tail = "so an item accepted into it would land in no order. Accept it into unfinished work, or decline it. Nothing was written."
    if match(r"^W\d+$", into):
        node = find_node(state, into)
        if node is None or not is_ws(node):
            fail(94, "-Into '%s' names no workstream in this project's state. Register it with add-workstream first, or name one "
                     "that exists. Nothing was written." % into)
        if eq(s(prop(node, "status", "")), "ABANDONED"):
            fail(90, "-Into '%s' is ABANDONED, %s" % (into, tail))
        return
    phase = find_phase(state, into)
    if phase is None:
        fail(94, "-Into '%s' names no phase in this project's state. Register it with add-phase first, or name one that exists. "
                 "Nothing was written." % into)
    node = find_node(state, s(prop(phase, "ws", "")))
    over = node is not None and eq(s(prop(node, "status", "")), "ABANDONED")
    if over or eq(stage(phase), "abandoned"):
        fail(90, "-Into '%s' is abandoned%s, %s"
             % (into, ", under the ABANDONED workstream " + s(node["id"]) if over else "", tail))
    if eq(stage(phase), "handed-over"):
        after = s(prop(phase, "handedOverTo", "?"))
        fail(90, "-Into '%s' was handed over and is finished: %s continues it. Accept the item into %s. Nothing was written."
             % (into, after, after))


def answer_item(options):
    project = paths.project_or_fail(options.Path)
    accepted, into = _answer(options)
    locks.enter(paths.ITEMS, _STORE)
    item = stores.item_or_fail(options.Id)
    path = join(paths.ITEMS, options.Id + ".json")
    locks.note_read(path)
    to, was = s(prop(item, "to", "")), s(prop(item, "state", ""))
    if not eq(to, project.slug):
        fail(90, "Item '%s' was sent to '%s', not to this project '%s'. It is answered in '%s', from that project's folder. Nothing "
                 "was written." % (options.Id, to, project.slug, to))
    if not eq(was, "SENT"):
        how = ("into " + s(prop(item, "into", "?")) if eq(was, "ACCEPTED")
               else "with the reason: " + s(prop(item, "reason", "")))
        fail(90, "Item '%s' is already %s %s, on %s. An item is answered once. Nothing was written."
             % (options.Id, was, how, stamps.local(prop(item, "answeredAt", "?"))))
    if accepted:
        _refuse_landing(read_state(project.slug), into)
        item["state"], item["into"] = "ACCEPTED", into
    else:
        item["state"], item["reason"] = "DECLINED", options.Detail
    item["answeredAt"] = stamps.now()
    write_guarded_json(path, item)
    sender = s(prop(item, "from", "?"))
    say("Item %s from '%s' %s." % (options.Id, sender, "ACCEPTED into " + into if accepted else "DECLINED"))
    say("  '%s' reads the answer with 'items'; its status stops showing the item." % sender)
