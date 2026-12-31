"""What Windows PowerShell does and Python does not: text of a value, equality, sorting, paths.

The first aim of this package is the old tool's exact output, so these rules are PowerShell's own,
each measured against powershell.exe 5.1 before it was written here.
"""
import os
import re
import sys
from decimal import Decimal

WINDOWS = os.name == "nt"


class PSError(Exception):
    """An error PowerShell itself would have raised, ending the script with exit 1."""


class Obj:
    """A JSON object: names keep their order and their case, and are found in any case."""

    __slots__ = ("_d",)

    def __init__(self, pairs=()):
        self._d = {}
        for name, value in pairs:
            self._d[name.lower()] = [name, value]

    def has(self, name):
        return name.lower() in self._d

    def raw(self, name):
        """The stored value, None when absent or null."""
        entry = self._d.get(name.lower())
        return None if entry is None else entry[1]

    def __getitem__(self, name):
        """The value, refusing a name the object does not hold, as strict mode does."""
        entry = self._d.get(name.lower())
        if entry is None:
            raise PSError("The property '%s' cannot be found on this object. Verify that the property exists." % name)
        return entry[1]

    def __setitem__(self, name, value):
        entry = self._d.get(name.lower())
        if entry is None:
            self._d[name.lower()] = [name, value]
        else:
            entry[1] = value

    def remove(self, name):
        self._d.pop(name.lower(), None)

    def names(self):
        return [entry[0] for entry in self._d.values()]

    def items(self):
        return [(entry[0], entry[1]) for entry in self._d.values()]

    def __len__(self):
        return len(self._d)


class Table:
    """A hash table by text: a key is found in any case and listed as it was first written.

    PowerShell's own are so, and an id written by hand may differ in case from the one it names, so
    every table and set of ids in this package is one of these.
    """

    __slots__ = ("_d",)

    def __init__(self, pairs=()):
        self._d = {}
        for key, value in pairs:
            self[key] = value

    def __setitem__(self, key, value):
        self._d.setdefault(key.lower(), [key, None])[1] = value

    def __getitem__(self, key):
        return self._d[key.lower()][1]

    def __contains__(self, key):
        return key.lower() in self._d

    def __iter__(self):
        return iter(self.keys())

    def __len__(self):
        return len(self._d)

    def get(self, key, default=None):
        entry = self._d.get(key.lower())
        return default if entry is None else entry[1]

    def setdefault(self, key, value):
        return self._d.setdefault(key.lower(), [key, value])[1]

    def keys(self):
        return [entry[0] for entry in self._d.values()]

    def values(self):
        return [entry[1] for entry in self._d.values()]

    def items(self):
        return [(entry[0], entry[1]) for entry in self._d.values()]


def names_of(keys):
    """A set of ids, found in any case."""
    return Table((key, True) for key in keys)


def prop(obj, name, default=None):
    """The property's value, or the default when the object, the property or the value is missing."""
    if not isinstance(obj, Obj):
        return default
    value = obj.raw(name)
    return default if value is None else value


def lst(value):
    """A value as the list a pipeline would give: none for None, the items of a list, else one."""
    if value is None:
        return []
    if isinstance(value, (list, tuple)):
        return list(value)
    return [value]


def truth(value):
    """[bool] of a value."""
    if isinstance(value, list):
        return truth(value[0]) if len(value) == 1 else len(value) > 0
    if isinstance(value, Obj):
        return True
    return bool(value)


def _float_text(value):
    if value != value:
        return "NaN"
    if value in (float("inf"), float("-inf")):
        return "Infinity" if value > 0 else "-Infinity"
    text = "%.15g" % value
    if "e" in text:
        mantissa, exponent = text.split("e")
        sign = exponent[0] if exponent[0] in "+-" else "+"
        digits = exponent.lstrip("+-").lstrip("0").rjust(2, "0")
        return "%sE%s%s" % (mantissa, sign, digits)
    return text


def s(value):
    """The text a value has inside a double-quoted PowerShell string."""
    if value is None:
        return ""
    if isinstance(value, str):
        return value
    if value is True:
        return "True"
    if value is False:
        return "False"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, Decimal):
        return format(value, "f")
    if isinstance(value, float):
        return _float_text(value)
    if isinstance(value, (list, tuple)):
        return " ".join(s(v) for v in value)
    if isinstance(value, Obj):
        parts = []
        for name, inner in value.items():
            if isinstance(inner, list):
                shown = "System.Object[]"
            elif isinstance(inner, Obj):
                shown = ""
            else:
                shown = s(inner)
            parts.append("%s=%s" % (name, shown))
        return "@{" + "; ".join(parts) + "}" if parts else ""
    return str(value)


# .NET's white space. Python's own counts the control characters U+001C to U+001F too.
WHITE = "\t\n\v\f\r \x85\xa0\u1680\u2028\u2029\u202f\u205f\u3000" + "".join(map(chr, range(0x2000, 0x200b)))


def trim(text):
    """text.Trim()."""
    return text.strip(WHITE)


def net(pattern):
    """The pattern with white space, \\s and \\S, as .NET has it."""
    out, inside = [], False
    for part in re.findall(r"\\.|[^\\]", pattern, re.DOTALL):
        if part in "[]":
            inside = part == "["
        if part == "\\s":
            part = WHITE if inside else "[%s]" % WHITE
        elif part == "\\S" and not inside:
            part = "[^%s]" % WHITE
        out.append(part)
    return "".join(out)


def blank(value):
    """[string]::IsNullOrWhiteSpace of the value's text."""
    return trim(s(value)) == ""


def eq(a, b):
    """-eq between two scalar values: text ignores case, and the right side takes the left's type."""
    if a is None or b is None:
        return a is None and b is None
    if isinstance(a, str):
        b = s(b)
        return a == b or a.lower() == b.lower()
    if isinstance(a, bool):
        return a == truth(b)
    if isinstance(a, (int, float, Decimal)):
        if isinstance(b, str):
            text = trim(b)
            try:
                return a == (Decimal(text) if text else 0)
            except ArithmeticError:
                return False
        return a == b
    return a is b


def has(items, value):
    """-contains: any item equal to the value, ignoring case."""
    return any(eq(item, value) for item in items)


def match(pattern, text):
    """-match: a search that ignores case, over the value's text."""
    return re.search(net(pattern), s(text), re.IGNORECASE)


def cmatch(pattern, text):
    """-cmatch: the same, with case."""
    return re.search(net(pattern), s(text))


def one_line(text):
    """Runs of white space as one space, trimmed."""
    return trim(re.sub(net(r"\s+"), " ", s(text)))


def split_lines(text):
    """-split "`r?`n"."""
    return re.split(r"\r?\n", s(text))


# ------------------------------------------------------------- UTF-16 lengths --
# .NET counts a character outside the basic plane as two, so a cut or a padding counts it as two.

def ulen(text):
    return len(text) + sum(1 for ch in text if ord(ch) > 0xFFFF)


def ucut(text, count):
    """text.Substring(0, count)."""
    if ulen(text) == len(text):
        return text[:count]
    return text.encode("utf-16-le", "surrogatepass")[: count * 2].decode("utf-16-le", "surrogatepass")


def pad(value, width):
    """'{0,width}' -f value: a negative width aligns left."""
    text = s(value)
    gap = abs(width) - ulen(text)
    if gap <= 0:
        return text
    return text + " " * gap if width < 0 else " " * gap + text


# --------------------------------------------------------------------- sorting --
# Sort-Object is .NET Framework's quicksort, which does not keep the order of equal items, over
# Windows' own comparison of words. Both are copied, because the order of a listing is its output.

if WINDOWS:
    import ctypes
    from ctypes import wintypes

    _compare = ctypes.WinDLL("kernel32", use_last_error=True).CompareStringEx
    _compare.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.LPCWSTR, ctypes.c_int, wintypes.LPCWSTR,
                         ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p, wintypes.LPARAM]
    _NORM_IGNORECASE = 1

    def compare_text(a, b):
        result = _compare(None, _NORM_IGNORECASE, a, ulen(a), b, ulen(b), None, None, 0)
        if not result:
            raise OSError(ctypes.get_last_error(), "CompareStringEx failed")
        return result - 2
else:
    def _word_key(text):
        # Windows weighs a hyphen and an apostrophe last, and letters before their case.
        folded = text.casefold()
        return (folded.replace("-", "").replace("'", ""), folded)

    def compare_text(a, b):
        ka, kb = _word_key(a), _word_key(b)
        return (ka > kb) - (ka < kb)


def compare(a, b):
    """The order of two sort keys: nothing first, then numbers by value, otherwise text."""
    if a is None or b is None:
        return (a is not None) - (b is not None)
    if isinstance(b, str) and isinstance(a, (int, float, Decimal)):
        try:
            b = Decimal(trim(b) or 0)  # the right side takes the left's type, where it can
        except ArithmeticError:
            pass
    if isinstance(a, str) or isinstance(b, str):
        return compare_text(s(a), s(b))
    if isinstance(a, (Obj, list)) or isinstance(b, (Obj, list)):
        return compare_text(s(a), s(b))
    return (a > b) - (a < b)


def _quicksort(items, comparer):
    def order(i, j):
        if i != j and comparer(items[i], items[j]) > 0:
            items[i], items[j] = items[j], items[i]

    def sort(left, right):
        while left < right:
            i, j = left, right
            middle = i + ((j - i) >> 1)
            order(i, middle)
            order(i, j)
            order(middle, j)
            pivot = items[middle]
            while True:
                while comparer(items[i], pivot) < 0:
                    i += 1
                while comparer(pivot, items[j]) < 0:
                    j -= 1
                if i > j:
                    break
                if i < j:
                    items[i], items[j] = items[j], items[i]
                i += 1
                j -= 1
                if i > j:
                    break
            if j - left <= right - i:
                if left < j:
                    sort(left, j)
                left = i
            else:
                if i < right:
                    sort(i, right)
                right = j

    sort(0, len(items) - 1)


MISSING = object()


def sort_by(items, *keys, desc=False):
    """Sort-Object by one or more key functions; with none, by the items themselves. Drops each null, as it does."""
    keys = keys or (lambda item: item,)
    rows = [(tuple(key(item) for key in keys), item) for item in items if item is not None]

    def comparer(a, b):
        for left, right in zip(a[0], b[0]):
            if left is MISSING or right is MISSING:
                if left is not right:
                    return 1 if left is MISSING else -1
                continue
            result = compare(left, right)
            if result:
                return -result if desc else result
        return 0

    _quicksort(rows, comparer)
    return [row[1] for row in rows]


def sort_unique(items):
    """Sort-Object -Unique: equal neighbours after the sort are one."""
    out = []
    for item in sort_by(items):
        if not out or compare(out[-1], item) != 0:
            out.append(item)
    return out


def by(name):
    """A sort key: the property. An object that lacks it comes last, whichever way the sort goes."""
    return lambda item: item.raw(name) if isinstance(item, Obj) and item.has(name) else MISSING


# ----------------------------------------------------------------------- paths --

SEP = os.sep


def join(folder, *children):
    """Join-Path: one separator between the parts, whatever form the child was written in."""
    for child in children:
        child = s(child)
        if WINDOWS:
            folder = folder.replace("/", "\\")
            child = child.replace("/", "\\")
        folder = folder.rstrip(SEP) + SEP + child.lstrip(SEP)
    return folder


def _norm(path):
    return path.replace("/", "\\") if WINDOWS else path


def _is_root(path):
    return bool(re.match(r"^[A-Za-z]:\\?$", path)) if WINDOWS else path == "/"


def parent(path):
    """Split-Path -Parent: '' at a root."""
    path = _norm(path)
    if _is_root(path):
        return ""
    path = path.rstrip(SEP)
    cut = path.rfind(SEP)
    if cut < 0:
        return ""
    head = path[:cut]
    if (WINDOWS and re.match(r"^[A-Za-z]:$", head)) or head == "":
        return head + SEP
    return head


def leaf(path):
    """Split-Path -Leaf."""
    path = _norm(path)
    if _is_root(path):
        return path
    return path.rstrip(SEP).rsplit(SEP, 1)[-1]


def full(path):
    """[System.IO.Path]::GetFullPath: made absolute and tidied, a closing separator kept."""
    out = os.path.abspath(path)
    if path[-1:] in ("\\", "/") and not out.endswith(SEP) and (WINDOWS or path[-1:] == "/"):
        out += SEP
    return out


def resolve(path):
    """(Resolve-Path).Path of a path that exists: absolute, in the case it was given.

    Each folder keeps its name as it was written, a blank or a full stop at its end included. The closing
    separator is kept too, save after dots alone: './' and '..\\' name a folder without one.
    """
    path = _norm(path)
    if WINDOWS and re.match(r"^(?:[A-Za-z]:)?(?:\.\.?\\)+$", path):
        path = path[:-1]
    here = os.getcwd()
    if not WINDOWS or path.startswith("\\\\") or here.startswith("\\\\") or re.match(r"^[A-Za-z]:(?!\\)", path):
        return full(path)
    if path[1:2] != ":":
        path = here[:2] + path if path[:1] == SEP else here + SEP + path
    drive, rest = path[:2], path[2:]
    kept = []
    for part in rest.split(SEP):
        if part == "..":
            del kept[-1:]
        elif part not in ("", "."):
            kept.append(part)
    return drive + SEP + SEP.join(kept) + (SEP if kept and path.endswith(SEP) else "")


_ILLEGAL = re.compile(r'[|"<>\x00-\x1f]')


def _refuse_illegal(path, method):
    if WINDOWS and _ILLEGAL.search(path):
        raise PSError('Exception calling "%s" with "1" argument(s): "Illegal characters in path."' % method)


def rooted(path):
    """[System.IO.Path]::IsPathRooted."""
    _refuse_illegal(path, "IsPathRooted")
    return bool(re.match(r"^(?:[\\/]|[A-Za-z]:)", path)) if WINDOWS else path.startswith("/")


def full_or_none(path):
    """[System.IO.Path]::GetFullPath, None for a text it refuses: a pattern, a web address or a long sentence, say."""
    if WINDOWS and (_ILLEGAL.search(path) or re.search(r"[*?]", path) or ":" in path[2:]):
        return None
    out = full(path)
    return None if WINDOWS and any(ulen(part) > 255 for part in out.split(SEP)) else out


def path_key(path):
    """One spelling for one file, to compare paths by."""
    return full(path).lower()


def exists(path):
    """Test-Path: a device such as nul is not there, and a character no path may hold is an error.

    What stands before a colon is a drive's name to it, and nothing is there on a drive that is none.
    """
    if WINDOWS and path:
        drive = re.match(r"^([^\\/:]+):", path)
        if drive and not (len(drive.group(1)) == 1 and os.path.isdir(drive.group(0) + SEP)):
            return False
        if _ILLEGAL.search(path):
            raise PSError("Illegal characters in path.")
    try:
        return bool(path) and (os.path.isdir(path) or os.path.isfile(path))
    except (OSError, ValueError):
        return False


def is_file(path):
    try:
        return bool(path) and os.path.isfile(path)
    except (OSError, ValueError):
        return False


def env(name, default=""):
    return os.environ.get(name, default)


def _hidden(entry):
    try:
        return WINDOWS and bool(entry.stat(follow_symlinks=False).st_file_attributes & 2)
    except OSError:
        return False


def list_dir(folder, want, files=True):
    """The names in a folder that pass a test, in the order Windows lists them. A hidden one is left out."""
    try:
        entries = list(os.scandir(folder))
    except OSError:
        return []
    out = [e.name for e in entries if (e.is_file() if files else e.is_dir()) and want(e.name) and not _hidden(e)]
    if not WINDOWS:
        out.sort(key=str.upper)
    return out


if sys.version_info < (3, 9):  # main.py refuses first; this names the floor beside the rules
    raise SystemExit(90)
