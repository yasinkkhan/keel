"""Writing a project that shares its progress: only the files whose content this command changed.

A verb changes the state object; this module turns each part of it back into the form its file has,
compares that with the form it had when it was read, and writes what differs. An entry (a gate, a
friction note, a question) is always a new file, so two people never write the same one.
"""
import random
import types

from . import locks, outbound, paths, stamps
from .files import ensure_dir, utf8
from .out import fail, line
from .plan_items import CLOSED, goals, is_ws, nodes, order_value, phases
from .proc import git
from .psjson import dumps
from .psrules import (Obj, Table, by, delete_file, eq, exists, has, join, leaf, list_dir, lower, lst, match, parent,
                      path_key, prop, s, sort_by, trim, write_bytes)
from .shared import ENTRY_KINDS, context, contexts, file_text, machines, new_context, people, person_text

_FORMS = {
    "project": ("title", "created", "status"),
    "goal": ("id", "text", "status", "statusReason", "statusSetAt", "created"),
    "node": ("id", "role", "title", "parent", "goals"),
    "decl": ("id", "ws", "scope", "actor", "runOrder", "repos", "due", "promptPath", "created", "revisedAt", "owner",
             "needs", "continues"),
    "run": ("stage", "waitingOn", "reviewOn", "iterations", "abandonedReason"),
    "friction": ("kind", "detail"),
    "questions": ("question", "answer", "resolvedBy"),
    "corrections": ("text",),
    "capLifts": ("rounds", "afterIteration", "words"),
    "ack": ("from", "to", "detail"),
}
_NODE_TAIL = ("created", "revisedAt", "closedAt", "abandonedReason", "abandonedAt")
_LISTS = ("goals", "repos", "needs")
_GATE_OWN = {"enact": ("reversible", "observable", "bindingCheck"), "verify": ("binding",), "human": ("bindingCheck",),
             "record": ("bindingCheck",)}


# ----------------------------------------------------------------------- forms --

def _committed(value, every):
    """A value with each stamp this run made in UTC, however deep it lies."""
    if isinstance(value, str):
        return stamps.committed(value, every)
    if isinstance(value, Obj):
        return Obj((name, _committed(held, every)) for name, held in value.items())
    if isinstance(value, (list, tuple)):
        return [_committed(held, every) for held in value]
    return value


def form(kind, item, owner="", every=False):
    """What an item's file holds, before its author's fields."""
    out = Obj([("schema", 2)] if kind == "project" else ())
    for name in _FORMS[kind]:
        value = item.raw(name) if name not in _LISTS else lst(item.raw(name))
        if kind == "decl" and name == "owner" and value is None:
            value = owner
        out[name] = value
    if kind == "node":
        if eq(s(prop(item, "role", "")), "epic"):
            out["groups"] = prop(item, "groups")
        else:
            out["status"] = prop(item, "status")
        for name in _NODE_TAIL:
            out[name] = prop(item, name)
    # A field an older keel does not know is written only where it is set, so that its files stay as they are.
    if kind in ("node", "decl"):
        if order_value(item) is not None:
            out["order"] = order_value(item)
        if kind == "node" and item.has("needs"):
            out["needs"] = [need for need in lst(item.raw("needs")) if need is not None]
        if s(prop(item, "kind", "")):
            out["kind"] = s(prop(item, "kind", ""))
    if kind == "project":
        for name in ("statusReason", "statusSetAt"):
            if prop(item, name) is not None:
                out[name] = prop(item, name)
    if kind == "goal" and item.has("revisions"):
        out["revisions"] = [one for one in lst(item.raw("revisions")) if one is not None]
    if kind == "run" and eq(s(prop(item, "stage", "")), "handed-over"):
        out["handedOverTo"] = prop(item, "handedOverTo")
        out["handOverReason"] = prop(item, "handOverReason")
    return _committed(out, every)


def _gate_form(gate, entry, every=False):
    out = Obj([("gate", gate), ("verdict", prop(entry, "verdict")), ("artifact", prop(entry, "artifact"))])
    for name in _GATE_OWN.get(lower(gate), ()):
        if entry.has(name):
            out[name] = entry.raw(name)
    return _committed(out, every)


def _json(held):
    return dumps(held, 14)


def _gate_signature(gate, entry):
    return _json(_gate_form(gate, entry)) + "|" + s(stamps.committed(prop(entry, "at", "")))


def _gates(phase):
    held = prop(phase, "gates")
    return held.items() if isinstance(held, Obj) else []


def _entry_count(phase, kind):
    return len(lst(prop(phase, kind)))


def remember(slug, state):
    """Keep each part's form as it was read, for the write to compare with."""
    ctx = context(slug)
    ctx.snap["project"] = _json(form("project", state))
    # Of two files of one id, such as a copy beside its original, the last by file name is the one compared with.
    for sub, item in ctx.read:
        kind = "goal" if sub == "goals" else "node"
        ctx.snap["%s|%s" % (kind, s(item["id"]))] = _json(form(kind, item))
        if kind == "node":
            ctx.node_status[s(item["id"])] = s(prop(item, "status", ""))
    for phase in phases(state):
        phase_id = s(phase["id"])
        ctx.snap["decl|" + phase_id] = _json(form("decl", phase))
        ctx.snap["run|" + phase_id] = _json(form("run", phase))
        for gate, entry in _gates(phase):
            ctx.gate_snap["%s|%s" % (phase_id, gate)] = _gate_signature(gate, entry)
        for kind, _ in ENTRY_KINDS:
            ctx.counts["%s|%s" % (phase_id, kind)] = _entry_count(phase, kind)
    ctx.counts["acks"] = _entry_count(state, "versionAcks")


def _same(table, key, text):
    # The old tool compares by word and without case, so an edit that changes neither writes nothing.
    return key in table and eq(table[key], text)


# --------------------------------------------------------------- one file each --

def file_object(held, person_id, machine, at, exported=False):
    """A form with its author's fields after it."""
    out = Obj(held.items())
    out["by"], out["machine"], out["at"] = person_id, machine, at
    if exported:
        out["source"] = "export"
    return out


def write_file(path, held):
    """UTF-8, LF, no mark and one closing line ending, on every machine."""
    ensure_dir(parent(path))
    text = dumps(held, 14).replace("\r\n", "\n").replace("\r", "\n") + "\n"
    write_bytes(path, utf8(text))


def person_object(person_id, name, machine_list, machine, at, exported=False):
    held = Obj([("id", person_id), ("name", name), ("machines", list(machine_list))])
    return file_object(held, person_id, machine, at, exported)


def new_person_id(folder):
    for _ in range(500):
        made = "p-%04x" % random.randrange(65536)
        if not exists(join(folder, made + ".json")):
            return made
    return fail(90, "Could not choose a free person id under '%s'." % folder)


def git_name(root):
    """The name git has for whoever works here, '' for none."""
    answer = git(root, "config", "--get", "user.name", split=True)
    return "" if answer.not_found or answer.code != 0 else trim(answer.text)


def person_path(ctx, person_id):
    return join(ctx.dir, "people", person_id + ".json")


def assert_unread(ctx, path):
    if file_text(path) != ctx.texts.get(path_key(path)):
        fail(89, "'%s' changed after this command read it. Nothing was written. Re-run the command." % leaf(path))


def _entry_path(at, person_id, folder, taken):
    """A new entry's file: its time, its author and a number that follows the last one of that second."""
    when = stamps.instant(at) or stamps.instant(stamps.now())
    stem = "%sZ-%s-" % (when.strftime("%Y%m%dT%H%M%S").rjust(15, "0"), person_id)
    stem_key = "stem|" + path_key(join(folder, stem))
    highest = taken.get(stem_key, -1)
    for name in list_dir(folder, lambda n: lower(n).startswith(lower(stem)) and lower(n).endswith(".json")):
        found = match(r"-([0-9a-f]{4})\.json$", name)
        if found:
            highest = max(highest, int(found.group(1), 16))
    for attempt in range(300):
        number = highest + 1 + attempt if 0 <= highest < 65535 else random.randrange(32768)
        if number > 65535:
            number = random.randrange(65536)
        path = join(folder, "%s%04x.json" % (stem, number))
        if path_key(path) not in taken and not exists(path):
            taken[path_key(path)] = True
            taken[stem_key] = number
            return path
    return fail(90, "Could not choose a free entry name under '%s'." % folder)


# ------------------------------------------------------------------ the writer --

def find_mine(slug, code):
    """The person files that list this machine, by its code or by its computer name."""
    listed = [p for p in people(slug) if code and has(machines(p), code)]
    listed += [p for p in people(slug) if paths.MACHINE_NAME and has(machines(p), paths.MACHINE_NAME)]
    out = []
    for person in sort_by(listed, by("id")):
        if not out or not eq(s(prop(out[-1], "id", "")), s(prop(person, "id", ""))):
            out.append(person)
    return out


def moved_list(old, code, name):
    """A person's machines with this one's computer name replaced by its code, each once."""
    out = []
    for machine in old:
        machine = s(machine)
        if name and eq(machine, name):
            machine = code
        if machine not in out:
            out.append(machine)
    return out


def say_swap(swap, code):
    line("KEEL:   Moved this machine in person %s (%s) from its computer name to its machine code, %s. Commit "
         "progress/people/%s.json with this change." % (swap.id, swap.name, code, swap.id))


def writer(slug):
    """The id of the person this machine writes as. It refuses when that cannot be told."""
    ctx = context(slug)
    code = outbound.machine_code_if_any()
    if code == "BAD":
        outbound.bad_code_for_shared()
    mine = find_mine(slug, code)
    shown = "code " + code if code else "no machine code yet"
    if not mine:
        fail(95, "This machine (%s) is not registered in '%s', which shares its progress, so a write here would name nobody "
                 "as its author. Register it first: 'join' as a new person, or 'join -As <person id>' for a person already "
                 "under progress/people/. Nothing was written." % (shown, slug))
    if len(mine) > 1:
        who = " and ".join("%s (%s)" % (s(p["id"]), s(prop(p, "name", "?"))) for p in mine)
        fail(90, "This machine (%s) is listed by two person files, %s, most likely after a merge, so whose entry a write "
                 "would be cannot be told. Take it off the one it is not: 'join -As <person id> -Clear'. Nothing was "
                 "written." % (shown, who))
    old, name = machines(mine[0]), paths.MACHINE_NAME
    ctx.swap = None
    if name and not eq(name, code) and has(old, name):
        ctx.swap = types.SimpleNamespace(id=s(mine[0]["id"]), name=s(prop(mine[0], "name", "")), old=old, machine=name)
    return s(mine[0]["id"])


def assert_person(slug, person_id, parameter):
    if not [p for p in people(slug) if s(prop(p, "id", "")) == person_id]:
        known = ", ".join(person_text(slug, s(prop(p, "id", ""))) for p in people(slug))
        fail(90, "-%s '%s' names no person file under progress/people/ (registered: %s). Nothing was written."
             % (parameter, person_id, known))


# ------------------------------------------------------------------- the write --

class _Batch:
    """The files one command writes, collected first, checked together and then written in order."""

    def __init__(self, slug, state, exporter):
        self.slug, self.state, self.ctx = slug, state, context(slug)
        self.exported = exporter is not None
        self.who = exporter if self.exported else writer(slug)
        self.machine = outbound.machine_code(shared=True)
        self.now = stamps.committed(stamps.now())
        self.files = {}      # path key -> [rank, path, object]; entries first, a run record after its entries
        self.taken = {}
        self.deletes = []
        self.pending = Table()  # phase -> the paths this command writes for it
        self.fresh = Table()    # phase -> the entries this command adds to it
        self.meta = Table()

    def add(self, rank, path, held, at):
        self.files[path_key(path)] = [rank, path, file_object(held, self.who, self.machine, at, self.exported)]
        return self.files[path_key(path)][2]

    def form(self, kind, item, owner=""):
        return form(kind, item, owner, self.exported)

    def changed(self, key, held):
        return self.exported or not _same(self.ctx.snap, key, _json(held))

    def at(self, *values):
        """When an item was last written: now, or for an export the newest time it carries itself."""
        return (stamps.latest(values, True) if self.exported else None) or self.now

    def stamp(self, item, name):
        return s(stamps.committed(prop(item, name, self.now), self.exported))


def _add_phase(batch, phase):
    ctx, phase_id = batch.ctx, s(phase["id"])
    folder = join(ctx.dir, "phases", phase_id)
    mine, fresh = batch.pending.setdefault(phase_id, []), batch.fresh.setdefault(phase_id, [])

    def record(key, name, rank, held, at):
        batch.meta[key] = ctx.meta.get(key, {})
        if batch.changed(key, held):
            path = join(folder, name)
            batch.add(rank, path, held, at)
            mine.append(path)
            batch.meta[key] = {"by": batch.who, "machine": batch.machine, "at": at}

    declared, ran = batch.now, batch.now
    if batch.exported:
        made = batch.stamp(phase, "created")
        declared = stamps.latest([prop(phase, "revisedAt")], True) or made
        ran = stamps.latest([prop(entry, "at") for _, entry in _gates(phase)], True) or made
    record("decl|" + phase_id, "phase.json", 1, batch.form("decl", phase, batch.who), declared)
    record("run|" + phase_id, "run.json", 2, batch.form("run", phase), ran)

    def entry(kind, sub, held, at):
        path = _entry_path(at, batch.who, join(folder, sub), batch.taken)
        fresh.append((kind, path, batch.add(0, path, held, at), leaf(path)))
        mine.append(path)

    for gate, verdict in _gates(phase):
        if batch.exported or not _same(ctx.gate_snap, "%s|%s" % (phase_id, gate), _gate_signature(gate, verdict)):
            entry("gate", join("gates", gate), _gate_form(gate, verdict, batch.exported), batch.stamp(verdict, "at"))
    for kind, sub in ENTRY_KINDS:
        rows = lst(prop(phase, kind))
        before = 0 if batch.exported else ctx.counts.get("%s|%s" % (phase_id, kind), 0)
        if len(rows) < before:
            fail(90, "Phase '%s' now holds fewer %s entries than were read. Shared progress only adds entries; nothing was "
                     "written." % (phase_id, kind))
        for row in rows[before:]:
            entry(kind, sub, batch.form(kind, row), batch.stamp(row, "at"))


def _fold(batch, node):
    """A finished workstream's phases become one file under closed/, and their own files go."""
    ctx, ws = batch.ctx, s(node["id"])
    stages, handed, folded = Obj(), Obj(), []
    for phase in phases(batch.state):
        phase_id = s(phase["id"])
        if not eq(phase["ws"], ws) or phase_id in ctx.folded:
            continue
        held = Obj(batch.form("decl", phase, batch.who).items() + batch.form("run", phase).items())
        declared, ran = batch.meta["decl|" + phase_id], batch.meta["run|" + phase_id]
        for name, value in (("declaredBy", declared.get("by")), ("declaredMachine", declared.get("machine")),
                            ("declaredAt", declared.get("at")), ("by", ran.get("by")), ("machine", ran.get("machine")),
                            ("at", ran.get("at"))):
            held[name] = value
        stored = ctx.raw.get(phase_id, [])
        batch.deletes += [row[1] for row in stored]
        rows = sort_by(stored + batch.fresh[phase_id], lambda row: row[3])
        for name, kind in [("gates", "gate")] + [(kind, kind) for kind, _ in ENTRY_KINDS]:
            held[name] = [row[2] for row in rows if row[0] == kind]
        folded.append(held)
        for path in batch.pending[phase_id]:
            batch.files.pop(path_key(path), None)
        batch.deletes += [ctx.paths[key] for key in ("decl|" + phase_id, "run|" + phase_id) if key in ctx.paths]
        stages[phase_id] = prop(phase, "stage")
        if eq(s(prop(phase, "stage", "")), "handed-over"):
            handed[phase_id] = prop(phase, "handedOverTo")
    batch.add(3, join(ctx.dir, "closed", ws + ".json"), Obj([("ws", node["id"]), ("phases", folded)]), batch.now)
    return stages, handed


def _add_node(batch, node):
    ctx, node_id = batch.ctx, s(node["id"])
    folding = (is_ws(node) and has(CLOSED, s(prop(node, "status", "")))
               and (batch.exported or not has(CLOSED, ctx.node_status.get(node_id, ""))))
    extras = _fold(batch, node) if folding else ctx.node_extras.get(node_id)
    held = batch.form("node", node)
    if not folding and not batch.changed("node|" + node_id, held):
        return
    if extras is not None:
        held["phaseStages"], held["handedOver"] = extras
    batch.add(1, join(ctx.dir, "nodes", node_id + ".json"), held,
              batch.at(*(prop(node, name) for name in ("created", "revisedAt", "closedAt", "abandonedAt"))))


def _assert_as_read(batch):
    """Nothing this command writes or deletes may have moved since it was read."""
    for path in [row[1] for row in batch.files.values()] + batch.deletes:
        known = batch.ctx.texts.get(path_key(path))
        if known is not None:
            if file_text(path) != known:
                fail(89, "'%s' under progress/ changed after this command read it, so writing now would erase another write. "
                         "%s Re-run the command." % (leaf(path), locks.written_note()))
        elif path_key(path) not in batch.taken and exists(path):
            fail(89, "'%s' under progress/ appeared after this command read the project, so writing now would erase another "
                     "write. %s Re-run the command." % (leaf(path), locks.written_note()))


def write_state(slug, state, exporter=None):
    """Write what changed, or for an export everything. Returns how many files that was."""
    batch = _Batch(slug, state, exporter)
    ctx = batch.ctx
    held = batch.form("project", state)
    if batch.changed("project", held):
        batch.add(1, join(ctx.dir, "project.json"), held, batch.now)
    for goal in goals(state):
        held = batch.form("goal", goal)
        if batch.changed("goal|" + s(goal["id"]), held):
            batch.add(1, join(ctx.dir, "goals", s(goal["id"]) + ".json"), held,
                      batch.at(prop(goal, "created"), prop(goal, "statusSetAt")))
    for phase in phases(state):
        _add_phase(batch, phase)
    for node in nodes(state):
        _add_node(batch, node)
    acks = lst(prop(state, "versionAcks"))
    before = 0 if batch.exported else ctx.counts.get("acks", 0)
    if len(acks) < before:
        fail(90, "The project now holds fewer version acknowledgements than were read. Shared progress only adds them; "
                 "nothing was written.")
    for ack in acks[before:]:
        at = batch.stamp(ack, "at")
        batch.add(0, _entry_path(at, batch.who, join(ctx.dir, "acks"), batch.taken), batch.form("ack", ack), at)

    swap = None if batch.exported else ctx.swap
    if swap is not None:
        path = person_path(ctx, swap.id)
        person = person_object(swap.id, swap.name, moved_list(swap.old, batch.machine, swap.machine), batch.machine,
                               batch.now)
        batch.files[path_key(path)] = [1, path, person]

    _assert_as_read(batch)
    for _, target, held in sorted(batch.files.values(), key=lambda row: row[0]):
        write_file(target, held)
        locks.wrote(target)
    for target in batch.deletes:
        if exists(target):
            delete_file(target)
    if swap is not None:
        ctx.texts[path_key(path)] = file_text(path)
        ctx.people = [p for p in ctx.people if s(prop(p, "id", "")) != swap.id] + [person]
        ctx.swap = None
        say_swap(swap, batch.machine)
    return len(batch.files)


def start_export(slug, root):
    """Make a project one that shares its progress, for the write that exports it."""
    paths.shared_roots[lower(slug)] = root
    contexts[lower(slug)] = new_context(paths.progress_dir(slug))
