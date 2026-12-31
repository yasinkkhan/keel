"""Reading a project's state, whichever of the two layouts holds it."""
from . import paths, shared
from .out import fail
from .plan_items import find_phase
from .psjson import read_json
from .psrules import Obj, exists, match

# What an empty state file reads as.
NOTHING = Obj()


def read_state(slug):
    if paths.is_shared(slug):
        return shared.read_state(slug)
    path = paths.state_path(slug)
    if not exists(path):
        fail(91, "No state for project '%s'. Expected '%s'. Run 'init-project' first." % (slug, path))
    # An empty file reads as null, and PowerShell answers null as it answers an object with nothing in it.
    held = read_json(path)
    return NOTHING if held is None else held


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
