"""Shared progress: a project whose keel.json says "progress": "repo" keeps its state in its own repo.

Under progress/, one small file per item and per entry, each naming its author ('by', a person id),
the machine's code and when: project.json, people/, goals/, nodes/, phases/<id>/phase.json (what the
phase is) and run.json (where it got to), one file per entry under gates/, friction/, questions/,
corrections/ and cap-lifts/, closed/ (a finished workstream's phases folded into one file) and
acks/. The reader builds the object a per-machine state.json holds, so no verb decides anything
differently.
"""
import types

from . import paths, stamps
from .outbound import machine_code_if_any
from .out import fail
from .plan_items import order_value
from .psjson import decode, parse
from .psrules import (Obj, PSError, Table, blank, by, exists, has, join, list_dir, lower, lst, path_key, prop, read_bytes, s,
                      sort_by)

ENTRY_KINDS = (("friction", "friction"), ("questions", "questions"), ("corrections", "corrections"),
               ("capLifts", "cap-lifts"))
_PHASE_KEYS = ("id", "ws", "scope", "actor", "runOrder", "repos", "due", "promptPath", "stage", "waitingOn",
               "reviewOn", "iterations")
_META = ("by", "machine", "at", "source")

# What reading a project left behind, by its name: the people, who wrote each gate and the revision for
# the verbs that read; each file's text, author and place for the ones that write.
contexts = {}


def new_context(folder):
    return types.SimpleNamespace(
        dir=folder, people=[], gate_by=Table(), newest=None, newest_text=None,
        texts={},              # path key -> the file's text
        meta=Table(),          # 'decl|<phase>' or 'run|<phase>' -> its writer's fields
        paths=Table(),         # the same keys -> the file
        raw=Table(),           # phase -> [(kind, path, object, file name)]
        folded=Table(),        # phase -> the closed workstream whose one file holds it
        read=[],               # ('goals' or 'nodes', item), in the order of the files' names
        node_extras=Table(),   # node -> what a closed workstream's file adds
        snap=Table(), gate_snap=Table(), counts=Table(), node_status=Table(),  # taken for a write alone
        swap=None)             # this machine, listed by its computer name and not its code


def context(slug):
    return contexts[lower(slug)]


def people(slug):
    return context(slug).people


def people_by_id(slug):
    return sort_by(people(slug), by("id"))


def machines(person):
    return lst(prop(person, "machines"))


def file_text(path):
    """A progress file's text, None when it is not there."""
    try:
        return decode(read_bytes(path, "ReadAllText", 2))
    except FileNotFoundError:
        return None


def _read(ctx, path):
    try:
        text = decode(read_bytes(path, "ReadAllText", 2))
    except (PSError, OSError) as problem:
        fail(90, "Could not read the progress file '%s': %s" % (path, problem))
    try:
        held = parse(text)
    except PSError:
        held = None
    if held is None:
        fail(90, "The progress file '%s' is not a JSON object. Restore it from the project's git history, then re-run."
             % path)
    ctx.texts[path_key(path)] = text
    return held


def _json_files(folder):
    names = sort_by(list_dir(folder, lambda n: lower(n).endswith(".json")))
    return [(name, join(folder, name)) for name in names]


def _split(held, drop=(), keep_at=False):
    """The object a verb sees, and the writer's fields apart. An entry keeps 'at': it is its time."""
    kept, meta = [], {}
    for name, value in held.items():
        low = lower(name)
        if low in _META:
            meta[low] = value
            if low == "at" and keep_at:
                kept.append(("at", value))
        elif not has(drop, name):
            kept.append((name, value))
    return Obj(kept), meta


def _id_of(item, or_null=False):
    """The id a file's item is kept under. A merge can lose the line, and a project is not shown without it."""
    if item["id"] is None and not or_null:
        raise PSError("Index operation failed; the array index evaluated to null.")
    return s(item["id"])


def _seen(ctx, at):
    """The newest stamp under progress/ is the project's revision."""
    when = stamps.instant(at)
    if when is not None and (ctx.newest is None or when > ctx.newest):
        ctx.newest, ctx.newest_text = when, s(at)


def _order_key(item):
    """Goals, nodes and phases in the order they were made, as state.json keeps them."""
    return "%020d|%s" % (stamps.ticks(prop(item, "created")), s(prop(item, "id", "")))


def _memory_phase(decl, run):
    """The phase a verb sees, from its declaration and its run record (or one folded object, twice)."""
    out = Obj()
    for name in _PHASE_KEYS:
        value = prop(decl if decl.has(name) else run, name)
        out[name] = lst(value) if name == "repos" else value
    if out["iterations"] is None:
        out["iterations"] = 0
    out["gates"] = Obj()
    out["friction"] = []
    out["questions"] = []
    out["created"] = prop(decl, "created")
    out["corrections"] = []
    out["capLifts"] = []
    out["abandonedReason"] = prop(run, "abandonedReason")
    for name in ("revisedAt", "owner", "needs", "continues"):
        out[name] = prop(decl, name)
    if order_value(decl) is not None:
        out["order"] = order_value(decl)
    if s(prop(decl, "kind", "")):
        out["kind"] = s(prop(decl, "kind", ""))
    out["needs"] = lst(out["needs"])
    for name in ("handedOverTo", "handOverReason"):
        if run.has(name):
            out[name] = run.raw(name)
    return out


def _latest_gate(phase, gate, entry):
    """A gate's verdict is its newest entry; at an equal instant, the later name."""
    if gate == "":  # a merge can lose the line that names it
        raise PSError("Cannot validate argument on parameter 'NotePropertyName'. The argument is null or empty. Provide an "
                      "argument that is not null or empty, and then try the command again.")
    current = prop(phase["gates"], gate)
    if current is None or stamps.ticks(prop(entry, "at")) >= stamps.ticks(prop(current, "at")):
        phase["gates"][gate] = _split(entry, ("gate",), keep_at=True)[0]


def _gate_by(ctx, phase_id, by, name):
    ctx.gate_by.setdefault(phase_id, []).append((by, name))


def _add_entries(ctx, phase, folder):
    """The entry files of one phase, after any its fold already gave it."""
    if phase["id"] is None:
        raise PSError('Exception calling "ContainsKey" with "1" argument(s): "Key cannot be null.\r\nParameter name: key"')
    phase_id = s(phase["id"])
    raw = ctx.raw.setdefault(phase_id, [])
    gates = join(folder, "gates")
    for gate in sort_by(list_dir(gates, lambda n: True, files=False)):
        for name, path in _json_files(join(gates, gate)):
            entry = _read(ctx, path)
            raw.append(("gate", path, entry, name))
            _gate_by(ctx, phase_id, s(prop(entry, "by", "")), "%s/%s" % (gate, name))
            _seen(ctx, prop(entry, "at"))
            _latest_gate(phase, gate, entry)
    for kind, sub in ENTRY_KINDS:
        rows = [(stamps.ticks(prop(e, "at")), i, e) for i, e in enumerate(lst(prop(phase, kind)))]
        for name, path in _json_files(join(folder, sub)):
            entry = _read(ctx, path)
            raw.append((kind, path, entry, name))
            _seen(ctx, prop(entry, "at"))
            rows.append((stamps.ticks(prop(entry, "at")), len(rows), _split(entry, keep_at=True)[0]))
        phase[kind] = [row[2] for row in sorted(rows, key=lambda row: row[:2])]


def _read_folds(ctx, folder):
    found = Table()
    for _, path in _json_files(join(folder, "closed")):
        fold = _read(ctx, path)
        _seen(ctx, prop(fold, "at"))
        for held in lst(prop(fold, "phases")):
            phase = _memory_phase(held, held)
            phase_id = _id_of(phase)
            ctx.folded[phase_id] = s(prop(fold, "ws", ""))
            ctx.meta["decl|" + phase_id] = {"by": prop(held, "declaredBy"), "machine": prop(held, "declaredMachine"),
                                            "at": prop(held, "declaredAt")}
            ctx.meta["run|" + phase_id] = {name: prop(held, name) for name in ("by", "machine", "at")}
            for gate in lst(prop(held, "gates")):
                _gate_by(ctx, phase_id, s(prop(gate, "by", "")),
                         "%s at %s" % (s(prop(gate, "gate", "?")), s(prop(gate, "at", "?"))))
                _seen(ctx, prop(gate, "at"))
                _latest_gate(phase, s(prop(gate, "gate", "")), gate)
            for kind, _ in ENTRY_KINDS:
                entries = lst(prop(held, kind))
                for entry in entries:
                    _seen(ctx, prop(entry, "at"))
                phase[kind] = [_split(entry, keep_at=True)[0] for entry in entries]
            found[phase_id] = phase
    return found


def _read_phases(ctx, folder, found):
    """Each phase folder, over the folds: a file written for a folded phase since overrides it."""
    root = join(folder, "phases")
    for name in sort_by(list_dir(root, lambda n: True, files=False)):
        here = join(root, name)
        base = found.get(name)
        phase = base
        if exists(join(here, "phase.json")):
            decl, decl_meta = _split(_read(ctx, join(here, "phase.json")))
            run, run_meta = None, {}
            if exists(join(here, "run.json")):
                run, run_meta = _split(_read(ctx, join(here, "run.json")))
            source = run if run is not None else base
            phase = _memory_phase(decl, source if source is not None else Obj([("stage", "planned"), ("iterations", 0)]))
            if base is not None:
                phase["gates"] = base["gates"]
                for kind, _ in ENTRY_KINDS:
                    phase[kind] = lst(prop(base, kind))
            phase_id = s(phase["id"])
            ctx.meta["decl|" + phase_id], ctx.paths["decl|" + phase_id] = decl_meta, join(here, "phase.json")
            _seen(ctx, decl_meta.get("at"))
            if run is not None:
                ctx.meta["run|" + phase_id], ctx.paths["run|" + phase_id] = run_meta, join(here, "run.json")
                _seen(ctx, run_meta.get("at"))
        if phase is None:
            continue
        _add_entries(ctx, phase, here)
        found[s(phase["id"])] = phase


def read_state(slug):
    """The project's state, built from the files under progress/."""
    folder = paths.progress_dir(slug)
    top = join(folder, "project.json")
    if not exists(top):
        fail(91, "Project '%s' says in keel.json that it shares its progress, but '%s' does not exist. Pull the project "
                 "repo, or check out the commit that added progress/." % (slug, top))
    ctx = contexts[lower(slug)] = new_context(folder)
    project, meta = _split(_read(ctx, top), ("schema",))
    _seen(ctx, meta.get("at"))
    for _, path in _json_files(join(folder, "people")):
        person = _read(ctx, path)
        ctx.people.append(person)
        _seen(ctx, prop(person, "at"))

    def items(sub, drop=()):
        out = []
        for _, path in _json_files(join(folder, sub)):
            held = _read(ctx, path)
            item, item_meta = _split(held, drop)
            item_id = _id_of(item, or_null=sub == "goals")
            if held.has("phaseStages"):
                ctx.node_extras[item_id] = (held.raw("phaseStages"), prop(held, "handedOver", Obj()))
            _seen(ctx, item_meta.get("at"))
            out.append(item)
            ctx.read.append((sub, item))
        return out

    goals = items("goals")
    nodes = items("nodes", ("phaseStages", "handedOver"))
    found = _read_folds(ctx, folder)
    _read_phases(ctx, folder, found)
    acks = []
    for _, path in _json_files(join(folder, "acks")):
        ack = _read(ctx, path)
        _seen(ctx, prop(ack, "at"))
        acks.append(_split(ack, keep_at=True)[0])

    # plannedUnder has no file: it is the newest acknowledgement's 'to', else keel.json's version.
    if acks:
        planned = s(prop(acks[-1], "to", "unknown"))
    else:
        planned = s(prop(paths.read_config(join(paths.shared_root(slug), "keel.json")), "keelVersion", "unknown"))
    revision = ctx.newest_text
    if blank(revision):
        revision = s(prop(project, "created", ""))
    state = Obj([("schema", 2), ("project", slug), ("root", paths.shared_root(slug)),
                 ("title", prop(project, "title", "")), ("created", prop(project, "created")), ("updated", revision),
                 ("plannedUnder", planned), ("status", prop(project, "status", "active")),
                 ("goals", sort_by(goals, _order_key)), ("nodes", sort_by(nodes, _order_key)),
                 ("phases", sort_by(found.values(), _order_key)), ("versionAcks", acks)])
    for name in ("statusReason", "statusSetAt"):
        if prop(project, name) is not None:
            state[name] = prop(project, name)
    return state


# ----------------------------------------------------------------------- people --

def _listing(some, machine):
    return [p for p in some if has(machines(p), machine)] if machine else []


def me(slug):
    """The person this machine is, for reading: by its code, else by its computer name, else None.

    It never refuses and never writes; a writer that cannot be told is refused where it writes.
    """
    code = machine_code_if_any()
    by_code = _listing(people(slug), None if code == "BAD" else code)
    if len(by_code) == 1:
        return by_code[0]
    if by_code:
        return None
    by_name = _listing(people(slug), paths.MACHINE_NAME)
    return by_name[0] if len(by_name) == 1 else None


def person_text(slug, person_id):
    """A person as a line names them: '<name> (<person id>)'."""
    for person in people(slug):
        if s(prop(person, "id", "")) == person_id:
            return "%s (%s)" % (s(prop(person, "name", "?")), person_id)
    return "(no person file) (%s)" % person_id
