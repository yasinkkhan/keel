"""The verbs that change a project as a whole: made, shared, joined, concluded, and its handoffs."""
import os
import re
import shutil
import types

from . import binding, binding_write, locks, outbound, paths, rules, shared, shared_write, stamps
from .files import ensure_dir, write_guarded_json, write_json, write_text
from .out import fail, say
from .plan_items import phases
from .proc import git
from .psjson import from_utf8, read_json
from .psrules import (SEP, Obj, PSError, blank, delete_folder, eq, exists, full, give, has, is_file, join, leaf, list_dir,
                      lower, lower_local, lst, match, parent, prop, read_bytes, rooted, s, trim, truth, write_bytes)
from .state import lock, read_state, write_state

_PATCH_RULE = "progress/**/*.patch -text"


# --------------------------------------------------------------- a new project --

def _refuse_known(slug, root):
    """A project's name is its folder's name, so a second folder of that name would replace its state."""
    path = paths.state_path(slug)
    if not is_file(path):
        return
    try:
        other = s(prop(read_json(path), "root", ""))
    except PSError:
        other = ""
    same = ""
    if blank(other):
        other = "(not readable from its state file)"
    elif eq(paths.plain(other).rstrip(SEP), root.rstrip(SEP)):
        same = " That project is this folder, so its keel.json is missing: restore it rather than initialising again."
    fail(90, "A project named '%s' already has its state on this machine ('%s'), for the project at '%s'. A project's name comes "
             "from its folder's name, so initialising this folder would replace that project's state. Rename this folder and run "
             "init-project again.%s Nothing was written." % (slug, path, other, same))


def init_project(options):
    rules.require(options, "Title")
    root = paths.folder_of(options.Path)
    slug = leaf(root)
    lock(slug)
    config = join(root, "keel.json")
    if exists(config):
        fail(90, "'%s' already exists. A project is initialised once; edit the file to change its settings." % config)
    outer = paths.find_project(parent(root))
    if outer is not None:
        fail(93, "'%s' is already a keel project, so this folder would nest inside it. Projects are siblings, never nested "
                 "(charter P20)." % outer.root)
    _refuse_known(slug, root)
    tracker = "none" if blank(options.Tracker) else lower_local(options.Tracker)
    rules.one_of(tracker, ("none", "trello", "jira", "github"), "Tracker")
    version = paths.keel_version()
    write_json(config, Obj([
        ("$schema", "keel/project"), ("name", slug), ("title", options.Title), ("created", stamps.today()),
        ("git", not options.NoGit), ("tracker", Obj([("kind", tracker), ("ref", None)])), ("quarantine", options.Quarantine),
        ("repos", Obj()), ("keelVersion", version)]))
    write_state(slug, Obj([
        ("schema", 1), ("project", slug), ("root", paths.stored(root, options.Path)), ("title", options.Title), ("created", stamps.now()),
        ("updated", stamps.now()), ("plannedUnder", version), ("status", "active"), ("goals", []), ("nodes", []),
        ("phases", [])]))
    if options.Quarantine:
        ensure_dir(join(paths.HOME, "quarantine", slug))
    say("Initialised project '%s' at '%s'." % (slug, root))
    say("  config: " + config)
    say("  state:  " + paths.state_path(slug))
    say("  tracker: %s   git: %s   quarantine: %s" % (tracker, not options.NoGit, options.Quarantine))
    say("Next: add-goal for each goal, then add-epic / add-workstream / add-phase.")


def add_repo(options):
    project = paths.project_or_fail(options.Path)
    rules.require(options, "Name")
    name, where = options.Name, options.RepoPath
    if not match(r"^[A-Za-z0-9][A-Za-z0-9._-]*$", name):
        fail(90, "-Name '%s' is not a usable repo name. It becomes part of 'changes-<name>.patch', so keep it to letters, digits, "
                 "dot, dash and underscore." % name)
    rules.require(options, "RepoPath")
    lock(project.slug)
    locks.note_read(project.config)
    config = paths.read_config(project.config)
    if config is None:
        fail(90, "Could not read '%s'." % project.config)
    declared = prop(config, "repos")
    if declared is None:
        declared = Obj()
        config = give(config, "repos", declared)
    if isinstance(declared, Obj) and (declared.has(name) or lower(name) == "pstypenames"):  # which each object has
        fail(90, "Repo '%s' is already declared in keel.json. Edit that file to change it." % name)
    external = rooted(where)
    folder = where if external else join(project.root, where)
    if not exists(folder):
        fail(94, "'%s' does not exist. Declare a repo that is on disk - a declared repo with no path is a phase that cannot "
                 "produce its patch." % folder)
    if not external:  # a relative path that leaves the project folder is a repo the project does not own
        root = lower(full(project.root).rstrip("\\/"))
        at = lower(full(folder).rstrip("\\/"))
        external = at != root and not at.startswith(root + os.sep)
    entry = Obj([("path", where), ("branch", options.Branch or None), ("external", external),
                 ("note", options.Detail or None)])
    give(declared, name, entry)  # in place, so a list keeps its brackets and a bare text or number stays as it is
    write_guarded_json(project.config, config)
    say("Declared repo '%s' -> %s%s" % (name, folder, "  [EXTERNAL - referenced, not owned]" if external else ""))
    if external:
        say("  Keel does not own this repo. It is never moved, and nothing is written to it without a preview.")


def conclude_project(options):
    project = paths.project_or_fail(options.Path)
    if blank(options.Detail):
        fail(95, "-Detail is required: say why the project is %s. Nothing was written."
             % ("reopened" if options.Reopen else "concluded"))
    state = read_state(project.slug, for_write=True)
    was = s(prop(state, "status", "active"))
    state["status"] = "active" if options.Reopen else "concluded"
    state["statusReason"] = options.Detail
    state["statusSetAt"] = stamps.now()
    write_state(project.slug, state)
    if options.Reopen:
        say("Project '%s' reopened (it was %s): %s" % (project.slug, was, options.Detail))
        return
    say("Project '%s' concluded (it was %s): %s" % (project.slug, was, options.Detail))
    say("  status now opens with a CONCLUDED line and names no next item; list marks it. No verb is refused. Reopen it with: "
        "conclude-project -Reopen -Detail '<why>'")


def ack_keel_version(options):
    project = paths.project_or_fail(options.Path)
    if blank(options.Detail):
        fail(95, "-Detail is required. Say what you checked between the two versions - 'read the CHANGELOG, all widenings, nothing "
                 "affects this project' is an answer. An ack with no reason is the warning silenced rather than answered.")
    state = read_state(project.slug, for_write=True)
    running, planned = paths.keel_version(), prop(state, "plannedUnder", "unknown")
    if eq(running, planned):
        say("Already stamped at keel %s - there is no drift to acknowledge." % running)
        return
    locks.note_read(project.config)
    config = paths.read_config(project.config)
    state["versionAcks"] = lst(prop(state, "versionAcks")) + [
        Obj([("from", planned), ("to", running), ("detail", options.Detail), ("at", stamps.now())])]
    state["plannedUnder"] = running
    locks.assert_unchanged(project.config)
    write_state(project.slug, state)
    if config is not None:
        config = give(config, "keelVersion", running)
        write_guarded_json(project.config, config)
    say("Acknowledged keel %s -> %s for '%s': %s" % (s(planned), running, project.slug, options.Detail))
    say("  The next keel version will warn again. That is the check working, not repeating itself.")


# ---------------------------------------------------------------------- people --

def _write_person(ctx, person, machine_list, code, at):
    path = shared_write.person_path(ctx, person.id)
    shared_write.write_file(path, shared_write.person_object(person.id, person.name, machine_list, code, at))


def _is_here(machine, code):
    """Whether an entry of a person's list is this machine, by its code or by its computer name."""
    return bool(code and eq(machine, code)) or bool(paths.MACHINE_NAME and eq(machine, paths.MACHINE_NAME))


def join_project(options):
    project = paths.project_or_fail(options.Path)
    slug = project.slug
    if not paths.is_shared(slug):
        fail(90, "Project '%s' keeps its progress on this machine, so there is nobody to join. 'join' is for a project that shares "
                 "its progress through its repo (share-progress)." % slug)
    lock(slug)
    shared.read_state(slug)
    ctx = shared.context(slug)
    code = outbound.machine_code_if_any()
    if code == "BAD":
        outbound.bad_code_for_shared()
    mine = shared_write.find_mine(slug, code)
    this = "code " + code if code else "no machine code yet"
    at = stamps.committed(stamps.now())
    target = None
    if options.As:
        target = next((p for p in shared.people(slug) if s(prop(p, "id", "")) == options.As), None)
        if target is None:
            fail(90, "No person file under progress/people/ has the id '%s'. The ids there: %s. Nothing was written."
                 % (options.As, ", ".join(s(p["id"]) for p in shared.people(slug))))
        target = types.SimpleNamespace(id=options.As, name=s(prop(target, "name", "")),
                                       shown=s(prop(target, "name", "?")), machines=shared.machines(target))
    if options.Clear:
        _leave(ctx, target, code, this, at)
        return
    name = paths.MACHINE_NAME
    if len(mine) == 1 and name and not eq(name, code) and has(shared.machines(mine[0]), name):
        one = s(mine[0]["id"])
        if not options.As or one == options.As:
            shared_write.assert_unread(ctx, shared_write.person_path(ctx, one))
            code = outbound.machine_code(shared=True)
            person = types.SimpleNamespace(id=one, name=s(prop(mine[0], "name", "")))
            _write_person(ctx, person, shared_write.moved_list(shared.machines(mine[0]), code, name), code, at)
            shared_write.say_swap(person, code)
            return
    if mine:
        fail(90, "This machine (%s) is already listed by %s. Nothing was written. To move it, take it off first: join -As <person "
                 "id> -Clear." % (this, " and ".join("%s (%s)" % (s(p["id"]), s(prop(p, "name", "?"))) for p in mine)))
    if target is not None:
        shared_write.assert_unread(ctx, shared_write.person_path(ctx, target.id))
        code = outbound.machine_code(shared=True)
        _write_person(ctx, target, target.machines + [code], code, at)
        say("Added this machine (code %s) to person %s (%s)." % (code, target.id, target.shown))
        say("  Commit progress/people/%s.json and push it, so the others see it too." % target.id)
        return
    _register(project, ctx, at)


def _leave(ctx, target, code, this, at):
    if target is None:
        fail(90, "-Clear takes this machine off ONE person file: name it with -As <person id>. Nothing was written.")
    left = [m for m in target.machines if not _is_here(m, code)]
    if len(left) == len(target.machines):
        fail(90, "Person '%s' does not list this machine (%s), so there is nothing to take off. Nothing was written."
             % (target.id, this))
    shared_write.assert_unread(ctx, shared_write.person_path(ctx, target.id))
    code = outbound.machine_code(shared=True)
    _write_person(ctx, target, left, code, at)
    say("Took this machine (code %s) off person %s (%s)." % (code, target.id, target.shown))
    say("  Commit progress/people/%s.json and push it, so the others see it too." % target.id)


def _no_git_name(root, who):
    fail(95, "git config user.name is not set for '%s', and %s. Set it, then re-run: git -C \"%s\" config user.name \"<your "
             "name>\". Nothing was written." % (root, who, root))


def _register(project, ctx, at):
    name = shared_write.git_name(project.root)
    if blank(name):
        _no_git_name(project.root, "a new person is named from it, once")
    made = shared_write.new_person_id(join(ctx.dir, "people"))
    code = outbound.machine_code(shared=True)
    _write_person(ctx, types.SimpleNamespace(id=made, name=name), [code], code, at)
    say("Registered this machine (code %s) as person %s (%s) in '%s'." % (code, made, name, project.slug))
    say("  Every write from this machine now names %s as its author. Commit progress/people/%s.json and push it." % (made, made))


# -------------------------------------------------------------- sharing progress --

def _refuse_export(project, config):
    """Everything that stops an export, before anything is written. Returns the exporter's name."""
    if config is None:
        fail(90, "Could not read '%s'." % project.config)
    if paths.is_shared(project.slug) or eq(s(prop(config, "progress", "")), "repo"):
        fail(90, "Project '%s' already shares its progress: keel.json says \"progress\": \"repo\". There is nothing to export."
             % project.slug)
    if paths.is_quarantined(config):
        fail(90, "Project '%s' has quarantine on, so it cannot share its progress: progress files are committed, and nothing can "
                 "check that a friction note, a question, a scope or a gate artifact quotes nothing identifying (charter P23). Its "
                 "progress stays on this machine." % project.slug)
    if not truth(prop(config, "git", False)):
        fail(90, "Project '%s' says git: false in keel.json. Shared progress travels with the project repo, so it needs one."
             % project.slug)
    found = git(project.root, "status", "--porcelain", split=True)
    if found.not_found:
        fail(90, "git was not found on PATH, so whether the project repo is clean could not be read. Nothing was written.")
    # On a network share the PowerShell tool hands git the folder by its provider's name, which git does not know, and it
    # cannot read there the progress of a project that shares it.
    named = paths.stored(project.root)
    if found.code != 0 or named != project.root:
        fail(90, "'%s' is not a git work tree (git status exit %d). Shared progress travels with the project repo, so it needs one."
             % (named, found.code or 128))
    if any(not blank(text) for text in found.output):
        fail(90, "The project repo has uncommitted changes. Commit them or put them aside first, so the export's own changes can be "
                 "reviewed alone. Nothing was written.")
    name = shared_write.git_name(project.root)
    if blank(name):
        _no_git_name(project.root, "the exporter is registered as a person named from it")
    folder = join(project.root, "progress")
    if exists(folder):
        fail(90, "'%s' already exists, and the export writes that folder from nothing. Nothing was written." % folder)
    return name


def _strip_paths(project, config, state):
    """A binding taken before now holds this machine's paths, which must not reach a committed file."""
    for phase in phases(state):
        gates = prop(phase, "gates")
        if gates is None:
            continue
        held = prop(prop(gates, "verify"), "binding")
        for tree in lst(prop(held, "trees")):
            if s(prop(tree, "dir", "")) and rooted(s(tree["dir"])):
                tree["dir"] = binding_write.shared_dir(project, config, s(tree["dir"]))
        for one in [held] + [prop(prop(gates, gate), "bindingCheck") for gate in ("human", "enact", "record")]:
            if s(prop(one, "error", "")):
                one["error"] = binding.safe_text(s(one["error"]), project, shared=True)


def _copy_artifacts(project, state):
    count = 0
    for phase in phases(state):
        source = join(paths.PROJECTS, project.slug, "phases", phase["id"])
        if not os.path.isdir(source):
            continue
        target = join(project.root, "progress", "phases", phase["id"], "artifacts")
        for name in list_dir(source, lambda n: True):
            ensure_dir(target)
            if not exists(join(source, name)):
                raise PSError("Cannot find path '%s' because it does not exist." % join(source, name))
            shutil.copy2(join(source, name), join(target, name))
            count += 1
    return count


def _read_bytes(path):
    if not is_file(path):
        return None
    return read_bytes(path)


def _with_patch_rule(held):
    """.gitattributes with the rule that keeps a committed patch's line endings, None when it has it."""
    text = "" if held is None else from_utf8(held)
    if any(trim(row) == _PATCH_RULE for row in re.split(r"\r?\n", text)):
        return None
    eol = "\r\n" if "\r\n" in text else "\n"
    return text + (eol if text and not text.endswith("\n") else "") + _PATCH_RULE + eol


def _set_state_aside(slug):
    path = paths.state_path(slug)
    locks.assert_unchanged(path)
    first = name = "state.json.shared-" + stamps.today()
    number = 2
    while exists(join(parent(path), name)):
        name = "%s-%d" % (first, number)
        number += 1
    outbound.move_new(path, join(parent(path), name))
    return name


def share_progress(options):
    project = paths.project_or_fail(options.Path)
    config = paths.read_config(project.config)
    name = _refuse_export(project, config)
    slug, folder = project.slug, join(project.root, "progress")
    state = read_state(slug, for_write=True)
    locks.note_read(project.config)
    code = outbound.machine_code(shared=True)
    _strip_paths(project, config, state)
    shared_write.start_export(slug, project.root)
    attributes = join(project.root, ".gitattributes")
    before, added, done = _read_bytes(attributes), False, False
    try:
        at = stamps.committed(stamps.now())
        me = shared_write.new_person_id(join(folder, "people"))
        shared_write.write_file(join(folder, "people", me + ".json"),
                                shared_write.person_object(me, name, [code], code, at, exported=True))
        count = 1 + shared_write.write_state(slug, state, exporter=me)
        copied = _copy_artifacts(project, state)
        text = _with_patch_rule(before)
        if text is not None:
            added = True
            write_text(attributes, text)
        config["progress"] = "repo"
        write_guarded_json(project.config, config)
        kept = _set_state_aside(slug)
        done = True
    finally:
        if not done:
            delete_folder(folder)
            if added and before is None:
                outbound.remove(attributes)
            elif added:
                write_bytes(attributes, before, "WriteAllBytes", 2)
    say("Exported '%s' into its repo: %d progress file(s) and %d artifact(s) under progress/." % (slug, count, copied))
    say("  This machine is person %s (%s); every exported file names %s and says source: export." % (me, name, me))
    say("  keel.json now says \"progress\": \"repo\". This machine's state.json is kept as %s, so an older keel finds no state here "
        "and refuses." % kept)
    if added:
        say("  .gitattributes now holds '%s', so a committed patch keeps its line endings." % _PATCH_RULE)
    else:
        say("  .gitattributes already held '%s'." % _PATCH_RULE)
    say("  Nothing was committed or pushed. Review progress/, keel.json and .gitattributes, then commit them together.")


# --------------------------------------------------------------------- handoff --

def handoff(options):
    project = paths.project_or_fail(options.Path)
    slug = project.slug
    state = read_state(slug)
    if blank(options.Next):
        fail(95, "-Next is required: say what the next session should do. A handoff that names no next step is a status report, and "
                 "'status' already exists.")
    if blank(options.Detail):
        fail(95, "-Detail is required: say what you measured that makes that the next step. Without it the next session inherits a "
                 "conclusion it can neither re-derive nor overturn (charter P7).")
    folder = paths.handoff_dir(project, paths.read_config(project.config))
    name = re.sub("[^a-z0-9]+", "-", lower_local(options.Next)).strip("-")[:48].strip("-") or "handoff"
    stamp, path = s(prop(state, "updated", "")), join(folder, name + ".md")
    author, swap = [], None
    if paths.is_shared(slug):
        me, ctx = shared_write.writer(slug), shared.context(slug)
        path = join(folder, "%s-%s.md" % (me, name))
        swap = ctx.swap
        if swap is not None:
            lock(slug)
            shared_write.assert_unread(ctx, shared_write.person_path(ctx, swap.id))
            at = stamps.committed(stamps.now())
            stamp = stamps.latest([stamp, at]) or ""
        code = outbound.machine_code(shared=True)
        shown = next((s(prop(p, "name", "?")) for p in shared.people(slug) if s(prop(p, "id", "")) == me), "?")
        author = ["Author: %s (%s)" % (shown, me), "Machine: " + code]
    rows = ["# Handoff - " + name, "", "Written: " + stamps.to_utc(stamps.now()), "State revision: " + stamps.to_utc(stamp)]
    rows += author + ["Project: " + slug, "", "## Next", "", options.Next, "", "## Why this is next", "", options.Detail, "",
                      "---", "Written by keel-state.ps1 handoff. status compares the state revision above against",
                      "live state and says so when they have diverged. The state file outranks this file on",
                      "any disagreement (charter P10)."]
    write_text(path, "\r\n".join(rows))
    if swap is not None:
        _write_person(ctx, swap, shared_write.moved_list(swap.old, code, swap.machine), code, at)
        shared_write.say_swap(swap, code)
    say("Handoff written: " + path)
    say("  state revision: " + stamps.local(stamp))
    say("  'status' reports this path from now on, and marks it STALE once a later state write moves past that revision.")
