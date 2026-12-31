"""The command line, read by PowerShell's own rules.

Every skill and every prompt of a project in flight was written against those rules: a name in any
case or cut short, '-Phase:W1.1', and a value that starts with a dash and names no option.
"""
import re
from decimal import ROUND_HALF_EVEN, Decimal

from .out import Stop, err
from .psrules import WHITE, trim

_TEXT = ("Command Path Project Title Id Text Parent Next Groups Goals Ws Phase Scope Actor").split()
_MID = ("Repos Due PromptPath Stage Gate Verdict Artifact WaitingOn ReviewOn Trigger Detail Kind Evidence As "
        "Addresses").split()
_REST = ("Rounds Reversible Observable Tracker Question Answer Correction Status Owner To Needs Before After").split()
_LAST = "Repo From Clearance Into Name RepoPath Branch".split()
_SWITCH = ("NoGit Quarantine Cluster Apply CloseIssue Clear Allow Express Reopen Brief Actionable Report Remote "
           "Json").split()

# In the order the old tool declares them, which an ambiguous name's message lists.
PARAMETERS = ([(n, "text") for n in _TEXT] + [("RunOrder", "int")] + [(n, "text") for n in _MID]
              + [("Issue", "int")] + [(n, "text") for n in _REST] + [("First", "switch"), ("Last", "switch"),
              ("Set", "text")] + [(n, "text") for n in _LAST] + [(n, "switch") for n in _SWITCH])

# The parameters PowerShell adds to every such script. They bind and change nothing here, and they
# count when a shortened name is ambiguous.
_COMMON = [("Verbose", "switch", "vb"), ("Debug", "switch", "db"), ("ErrorAction", "text", "ea"),
           ("WarningAction", "text", "wa"), ("InformationAction", "text", "infa"), ("ErrorVariable", "text", "ev"),
           ("WarningVariable", "text", "wv"), ("InformationVariable", "text", "iv"), ("OutVariable", "text", "ov"),
           ("OutBuffer", "int", "ob"), ("PipelineVariable", "text", "pv")]

_DECLARED = {name for name, _ in PARAMETERS}
_TYPES = {name: kind for name, kind in PARAMETERS}
_TYPES.update({name: kind for name, kind, _ in _COMMON})
_ALIASES = {alias: name for name, _, alias in _COMMON}
_DASHES = "-\u2013\u2014\u2015"
_NET_TYPE = {"text": "System.String", "int": "System.Int32"}
_NET_ACTION = "System.Management.Automation.ActionPreference"


class BindError(Exception):
    pass


class HelpAsked(Exception):
    pass


class Options:
    """The bound values: '' or a number or False where an option was not given."""

    def __init__(self):
        self.bound = {}

    def __getattr__(self, name):
        if name in self.bound:
            return self.bound[name]
        kind = _TYPES.get(name)
        if kind is None:
            raise AttributeError(name)
        if name == "RunOrder":
            return -1
        return {"text": "", "int": 0, "switch": False}[kind]

    def given(self, name):
        return name in self.bound


def _find(name):
    """The parameter a name stands for, None for none; an ambiguous name raises.

    A shortened name that fits one parameter of the script means it, whatever PowerShell's own it fits too.
    """
    if name == "":
        raise Stop(2)  # a dash alone: PowerShell stops here, printing nothing
    if name[0] in _DASHES:
        name = name[1:]
    low = name.lower()
    for known in _TYPES:
        if known.lower() == low:
            return known
    if low in _ALIASES:
        return _ALIASES[low]
    hits = [known for known in _TYPES if known.lower().startswith(low)]
    hits += [known for alias, known in _ALIASES.items() if alias.startswith(low) and known not in hits]
    declared = [known for known in hits if known in _DECLARED]
    if len(hits) == 1 or len(declared) == 1:
        return (declared or hits)[0]
    if hits:
        raise BindError("Parameter cannot be processed because the parameter name '%s' is ambiguous. Possible matches "
                        "include: %s." % (name, " ".join("-" + h for h in hits)))
    return None


def _hexadecimal(digits):
    """(value, problem) of what follows 0x, &h or #."""
    if digits == "":
        return None, ("Index was out of range. Must be non-negative and less than the size of the collection.\r\n"
                      "Parameter name: startIndex")
    if digits.startswith("-"):
        return None, "String cannot contain a minus sign if the base is not 10."
    digits = re.sub(r"^0x", "", digits, flags=re.IGNORECASE)
    found = re.match(r"[0-9a-f]+", digits, re.IGNORECASE)
    if not found:
        return None, "Could not find any recognizable digits."
    value = int(found.group(0), 16)
    if value >= 2 ** 32:
        return None, "Value was either too large or too small for a UInt32."
    if found.end() < len(digits):
        return None, "Additional non-parsable characters are at the end of the string."
    return value - 2 ** 32 if value >= 2 ** 31 else value, None  # its top bit is the sign


def _decimal(text):
    """(value, problem) of a number that is not hexadecimal."""
    if re.match(r"^[+-]?([0-9][0-9,]*\.?[0-9]*|\.[0-9]+)(e[+-]?[0-9]+)?$", text, re.IGNORECASE):
        value = Decimal(text.replace(",", ""))
        if abs(value) < 2 ** 32:
            value = value.quantize(Decimal(1), rounding=ROUND_HALF_EVEN)
        if -(2 ** 31) <= value < 2 ** 31:
            return int(value), None
        if re.match(r"^[+-]?[0-9]+$", text):
            return None, "Value was either too large or too small for an Int32."
    return None, "Input string was not in a correct format."


def _number(text, name):
    if text in ("", None):
        return 0
    clean = trim(text)
    prefix = re.match(r"^(0x|&h|#)", clean, re.IGNORECASE)
    if clean == "":
        value, problem = None, "Index was outside the bounds of the array."
    else:
        value, problem = _hexadecimal(clean[prefix.end():]) if prefix else _decimal(clean)
    if problem:
        doing = "bind parameter" if name == "OutBuffer" else "process argument transformation on parameter"
        raise BindError("Cannot %s '%s'. Cannot convert value \"%s\" to type \"System.Int32\". Error: \"%s\""
                        % (doing, name, text, problem))
    return value


_ACTIONS = ["SilentlyContinue", "Stop", "Continue", "Inquire", "Ignore", "Suspend"]


def _actions_named(word):
    low = word.lower()
    return [a for a in _ACTIONS if a.lower() == low] or [a for a in _ACTIONS if a.lower().startswith(low)]


def _listed(text):
    """A list of whole words is the one action their numbers make joined bit by bit, None for no such list."""
    low = [a.lower() for a in _ACTIONS]
    parts = [trim(part).lower() for part in text.split(",")]
    if len(parts) < 2 or any(part not in low for part in parts):
        return None
    number = 0
    for part in parts:
        number |= low.index(part)
    return number


def _action(text, name):
    """-ErrorAction and its two siblings take one of six words, cut short or by number. They change nothing here."""
    if text is None:
        raise BindError("Cannot bind parameter '%s' to the target. Exception setting \"%s\": \"Object reference not set to "
                        "an instance of an object.\"" % (name, name))
    into = ("Cannot bind parameter '%s'. Cannot convert value \"%s\" to type "
            "\"System.Management.Automation.ActionPreference\"" % (name, text))
    clean = trim(text)
    number = int(clean) if re.match(r"^[+-]?[0-9]+\Z", clean) else _listed(clean)
    if number is not None:
        if not 0 <= number < len(_ACTIONS):
            raise BindError(into + " due to enumeration values that are not valid. Specify one of the following enumeration "
                            "values and try again. The possible enumeration values are \"%s\"." % ",".join(_ACTIONS))
    hits = _actions_named(clean) if number is None else [_ACTIONS[number]]
    if not hits or (text and not clean):
        raise BindError(into + ". Error: \"Unable to match the identifier name %s to a valid enumerator name. Specify "
                        "one of the following enumerator names and try again:\r\n%s\"" % (clean, ", ".join(_ACTIONS)))
    if len(hits) > 1:
        raise BindError(into + ". Error: \"The identifier name %s cannot be processed because it is either too similar or "
                        "identical to the following enumerator names: %s. Use a more specific identifier name.\""
                        % (clean, ", ".join(hits)))
    if hits[0] == "Suspend":
        raise BindError("Cannot bind parameter '%s' to the target. Exception setting \"%s\": \"The %s\"" % (
            name, name, "error action preference of \"Suspend\" is supported only on workflows." if name == "ErrorAction"
            else "action preference of \"Suspend\" is supported only for ErrorAction."))
    return text


def _variable(text, name):
    """The name of a variable to fill, a plus sign before it to add to one. It fills nothing here."""
    if text in ("", "+"):
        raise BindError("Cannot validate argument on parameter '%s'. Cannot process argument because the value of argument "
                        "\"path\" is not valid. Change the value of the \"path\" argument and run the operation again."
                        % name)
    named = (text or "")[1:] if (text or "").startswith("+") else text or ""
    scope, colon, _ = named.partition(":")
    if colon and scope and scope.lower() not in ("global", "script", "local", "private", "variable"):
        raise BindError("Cannot validate argument on parameter '%s'. Cannot validate argument '%s' because it is not a "
                        "valid variable name." % (name, named))
    return text


def _buffer(text):
    if text is None:
        raise BindError("Cannot validate argument on parameter 'OutBuffer'. The argument is null, empty, or an element of "
                        "the argument collection contains a null value. Supply a collection that does not contain any "
                        "null values and then try the command again.")
    value = _number(text, "OutBuffer")
    if value < 0:
        raise BindError("Cannot validate argument on parameter 'OutBuffer'. The %d argument is less than the minimum "
                        "allowed range of 0. Supply an argument that is greater than or equal to 0 and then try the "
                        "command again." % value)
    return value


class _Word:
    """One word of the line: an option with or without a value, or a value alone."""

    def __init__(self, text, name=None, value=None, has_value=False):
        self.text, self.name, self.value, self.has_value = text, name, value, has_value


def _words(argv):
    """The line as powershell.exe -File hands it over.

    A colon ends an option's name only where letters, digits or underscores alone stand between one
    dash and it, so --Phase:W1.1 is one long name. An option that ends in a colon takes the next word,
    whatever that is, and is dropped where there is none.
    """
    out, waiting = [], None
    for arg in argv:
        if waiting is not None:
            out.append(_Word("", waiting, arg, True))
            waiting = None
        elif arg and arg[0] in _DASHES:
            split = re.match(r"^.(\w+):", arg)
            if split and split.end() == len(arg):
                waiting = split.group(1)
            elif split:
                out.append(_Word("", split.group(1), arg[split.end():], True))
            else:
                bare = arg.rstrip(WHITE)
                out.append(_Word(bare, bare[1:-1] if bare.endswith(":") else bare[1:], None, bare.endswith(":")))
        else:
            out.append(_Word(arg, None, arg, True))
    return out


def _join_values(words):
    """Each option that stands without a value given its own: the next word, or True for a switch."""
    out, i = [], 0
    while i < len(words):
        word = words[i]
        i += 1
        out.append(word)
        if word.name is None or word.has_value:
            continue
        found = _find(word.name)
        if found is None:
            continue
        kind = _TYPES[found]
        if kind == "switch":
            word.value, word.has_value = True, True
            continue
        following = words[i] if i < len(words) else None
        if following is None or (following.name is not None
                                 and (_find(following.name) is not None or following.has_value)):
            raise BindError("Missing an argument for parameter '%s'. Specify a parameter of type '%s' and try again."
                            % (found, _NET_ACTION if found.endswith("Action") else _NET_TYPE[kind]))
        word.name, word.value, word.has_value = found, following.text, True  # an option's name that names none is a value
        i += 1
    return out


def _value(found, value):
    kind = _TYPES[found]
    if kind == "switch":
        if value in (None, True):
            return bool(value)
        if found not in _DECLARED:
            raise BindError("Cannot convert 'System.String' to the type 'System.Management.Automation.SwitchParameter' "
                            "required by parameter '%s'." % found)
        raise BindError("Cannot process argument transformation on parameter '%s'. Cannot convert value "
                        "\"System.String\" to type \"System.Management.Automation.SwitchParameter\". Boolean "
                        "parameters accept only Boolean values and numbers, such as $True, $False, 1 or 0." % found)
    if found.endswith("Action"):
        return _action(value, found)
    if found.endswith("Variable"):
        return _variable(value, found)
    if found == "OutBuffer":
        return _buffer(value)
    return _number(value, found) if kind == "int" else value or ""


def _left_over(words, takes_first):
    """The words no option took, in the order PowerShell reports them, the first loose one taken as the verb.

    A loose word right after an option nobody knows goes with that option.
    """
    first, passed, i = None, [], 0
    while takes_first and first is None and i < len(words):
        word = words[i]
        i += 1
        if word.name is None:
            first = word.value
            continue
        passed.append(word)
        if i < len(words) and words[i].name is None:
            passed.append(words[i])
            i += 1
    return first, passed + words[i:]


def bind(argv):
    """The line's options, in PowerShell's own steps, so that of two faults the same one is named."""
    options = Options()
    bound = options.bound
    words = _words(argv)
    if any(word.name == "?" for word in words):
        raise HelpAsked()
    rest = []
    for word in _join_values(words):
        if word.name == "-%":
            continue  # a loose --% is dropped
        found = None if word.name is None else _find(word.name)
        if found is None:
            rest.append(word)
            continue
        if found in bound:
            raise BindError("Cannot bind parameter because parameter '%s' is specified more than once. To provide multiple "
                            "values to parameters that can accept multiple values, use the array syntax. For example, "
                            "\"-parameter value1,value2,value3\"." % word.name)
        bound[found] = _value(found, word.value)
    first, rest = _left_over(rest, "Command" not in bound)
    if first is not None:
        bound["Command"] = first
    if rest and rest[0].name is None:
        raise BindError("A positional parameter cannot be found that accepts argument '%s'." % rest[0].value)
    if rest:
        raise BindError("A parameter cannot be found that matches parameter name '%s'." % rest[0].name)
    return options


def read(argv):
    """The options, or the end of the run where PowerShell would not have bound the line."""
    try:
        return bind(argv)
    except BindError as problem:
        err("KEEL-STATE: " + str(problem))
        raise Stop(1) from None
