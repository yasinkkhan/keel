"""Reading and writing a project's state, whichever of the two layouts holds it."""
from . import locks, merge, paths, shared, shared_write, stamps
from .files import write_guarded_json
from .out import fail, line
from .plan_items import find_phase
from .psjson import read_json
from .psrules import Obj, PSError, exists, match

# What an empty state file reads as.
NOTHING = Obj()


def lock(slug):
    """One writer at a time on a project. The lock is let go when the command ends."""
    locks.enter(paths.state_path(slug), "project '%s'" % slug)


def read_state(slug, for_write=False):
    """The project's state. For a write the lock is taken first, and what was read is remembered."""
    if for_write:
        lock(slug)
    if paths.is_shared(slug):
        state = shared.read_state(slug)
        if for_write:
            shared_write.remember(slug, state)
            for text in merge.problems(slug, state).lines:
                line("KEEL:   WARNING: after a merge, " + text)
            shared_write.writer(slug)  # refuses here, before the verb does anything
        return state
    path = paths.state_path(slug)
    if not exists(path):
        fail(91, "No state for project '%s'. Expected '%s'. Run 'init-project' first." % (slug, path))
    locks.note_read(path)
    # An empty file reads as null, and PowerShell answers null as it answers an object with nothing in it.
    held = read_json(path)
    return NOTHING if held is None else held


def write_state(slug, state):
    lock(slug)
    if paths.is_shared(slug):
        shared_write.write_state(slug, state)
        return
    if state is NOTHING:
        raise PSError("Cannot bind argument to parameter 'InputObject' because it is null.")
    state["updated"] = stamps.now()
    write_guarded_json(paths.state_path(slug), state)


def assert_phase_id(value):
    # The letter is one lowercase letter, but the old check ignored case, and so does this one.
    if not match(r"^W\d+\.\d+[a-z]?$", value):
        fail(90, "-Phase '%s' is not a phase id. Expected W<n>.<p> with an optional single lowercase letter, e.g. W4.2 or "
                 "W4.5b." % value)


def phase_or_fail(state, phase_id):
    phase = find_phase(state, phase_id)
    if phase is None:
        fail(94, "Phase '%s' is not declared. Declare it with add-phase before touching it." % phase_id)
    return phase
