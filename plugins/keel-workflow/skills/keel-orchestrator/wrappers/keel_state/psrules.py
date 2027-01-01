"""What Windows PowerShell does and Python does not: text of a value, equality, sorting, paths.

The first aim of this package is the old tool's exact output, so these rules are PowerShell's own,
each measured against powershell.exe 5.1 before it was written here.
"""
import functools
import os
import re
import shutil
import stat
import sys
import unicodedata
from datetime import datetime, timedelta, timezone
from decimal import ROUND_HALF_UP, Context, Decimal

from .netdecimal import to_double

WINDOWS = os.name == "nt"
if WINDOWS:
    import _winapi
    import msvcrt


class PSError(Exception):
    """An error PowerShell itself would have raised, ending the script with exit 1."""


class Moment(str):
    """A time that PowerShell itself stored as JSON, "\\/Date(ms)\\/": its text is .NET's, and it is stored as it came."""

    def __new__(cls, ms):
        when = datetime(1970, 1, 1) + timedelta(milliseconds=ms)
        self = super().__new__(cls, "%02d/%02d/%04d %02d:%02d:%02d" % (when.month, when.day, when.year, when.hour,
                                                                       when.minute, when.second))
        self.ms, self.when = ms, when.replace(tzinfo=timezone.utc)
        return self


class Obj:
    """A JSON object: names keep their order and their case, and are found in any case."""

    __slots__ = ("_d",)

    def __init__(self, pairs=()):
        self._d = {}
        for name, value in pairs:
            self._d[_name_key(name)] = [name, value]

    def has(self, name):
        return _name_key(name) in self._d

    def raw(self, name):
        """The stored value, None when absent or null."""
        entry = self._d.get(_name_key(name))
        return None if entry is None else entry[1]

    def __getitem__(self, name):
        """The value, refusing a name the object does not hold, as strict mode does."""
        entry = self._d.get(_name_key(name))
        if entry is None:
            raise PSError("The property '%s' cannot be found on this object. Verify that the property exists." % name)
        return entry[1]

    def __setitem__(self, name, value):
        entry = self._d.get(_name_key(name))
        if entry is None:
            self._d[_name_key(name)] = [name, value]
        else:
            entry[1] = value

    def remove(self, name):
        self._d.pop(_name_key(name), None)

    def names(self):
        return [entry[0] for entry in self._d.values()]

    def items(self):
        return [(entry[0], entry[1]) for entry in self._d.values()]

    def __len__(self):
        return len(self._d)


class Table:
    """A hash table by text: a key is found by any text -eq calls equal, and listed as it was first written.

    PowerShell's own are so, and an id written by hand may differ in case from the one it names, so
    every table and set of ids in this package is one of these.
    """

    __slots__ = ("_d",)

    def __init__(self, pairs=()):
        self._d = {}
        for key, value in pairs:
            self[key] = value

    def __setitem__(self, key, value):
        self._d.setdefault(_word_key(key), [key, None])[1] = value

    def __getitem__(self, key):
        return self._d[_word_key(key)][1]

    def __contains__(self, key):
        return _word_key(key) in self._d

    def __iter__(self):
        return iter(self.keys())

    def __len__(self):
        return len(self._d)

    def get(self, key, default=None):
        entry = self._d.get(_word_key(key))
        return default if entry is None else entry[1]

    def setdefault(self, key, value):
        return self._d.setdefault(_word_key(key), [key, value])[1]

    def keys(self):
        return [entry[0] for entry in self._d.values()]

    def values(self):
        return [entry[1] for entry in self._d.values()]

    def items(self):
        return [(entry[0], entry[1]) for entry in self._d.values()]


def names_of(keys):
    """A set of ids, found in any case."""
    return Table((key, True) for key in keys)


def handed_on(value):
    """What a PowerShell function returns for a list: its one item, None for an empty one, else the list."""
    if isinstance(value, list) and len(value) < 2:
        return value[0] if value else None
    return value


def prop(obj, name, default=None):
    """The property's value, or the default when the object, the property or the value is missing."""
    if not isinstance(obj, Obj):
        return default
    value = obj.raw(name)
    return default if value is None else handed_on(value)


# Names every PowerShell object has for itself: no JSON object may hold one, nor a value be given one.
RESERVED = ("psobject", "psbase", "psadapted", "psextended", "pstypenames")
_METHODS = ("equals", "gethashcode", "gettype", "tostring")


def give(value, name, held):
    """Give a value a property, and return what the file it was read from then holds for it.

    Written by hand as a list, each of its objects gets the property; a bare text or number becomes the 'value' of an
    object that has it.
    """
    if isinstance(value, Obj) and value.has(name):
        value[name] = held
        return value
    items = value if isinstance(value, list) else [value]
    if lower(name) in RESERVED + _METHODS or any(isinstance(item, Obj) and item.has(name) for item in items):
        raise PSError('Cannot add a member with the name "%s" because a member with that name already exists. To overwrite '
                      'the member anyway, add the Force parameter to your command.' % name)
    if isinstance(value, Obj):
        value[name] = held
        return value
    if isinstance(value, list):
        return [give(item, name, held) for item in value]
    return Obj([("value", value), (name, held)])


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


def _digits(value, count):
    """A number cut to so many digits, a half away from nought as .NET rounds it."""
    if value != value or value in (float("inf"), float("-inf")):
        return "NaN" if value != value else "Infinity" if value > 0 else "-Infinity"
    if not value:
        return "0"
    cut = Context(count, ROUND_HALF_UP).create_decimal(Decimal(value))
    first = cut.adjusted()
    if -5 < first < count:
        text = format(cut, "f")
        return text.rstrip("0").rstrip(".") if "." in text else text
    digits = "".join(map(str, cut.as_tuple().digits)).rstrip("0")
    return "%s%sE%+03d" % ("-" if value < 0 else "", digits[0] + ("." + digits[1:] if digits[1:] else ""), first)


def round_trip(value):
    """ToString('r') of a double, the form a stored file has: 15 digits where they read back the same, else 17."""
    text = _digits(value, 15)
    return text if text[-1:] in "Ny" or to_double(text) == value else _digits(value, 17)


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
        return _digits(value, 15)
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


# .NET's digits in a pattern, from the nought of each script. Python's own take in those beyond the basic plane, which
# are two characters to .NET and neither a digit. A number or a date is read from 0 to 9 alone.
_NOUGHTS = ("30 660 6f0 7c0 966 9e6 a66 ae6 b66 be6 c66 ce6 d66 de6 e50 ed0 f20 1040 1090 17e0 1810 1946 19d0 1a80 1a90 "
            "1b50 1bb0 1c40 1c50 a620 a8d0 a900 a9d0 a9f0 aa50 abf0 ff10")
DIGITS = "".join("%s-%s" % (chr(int(nought, 16)), chr(int(nought, 16) + 9)) for nought in _NOUGHTS.split())


def net(pattern):
    """The pattern with white space and digits, \\s, \\S and \\d, as .NET has them."""
    out, inside = [], False
    for part in re.findall(r"\\.|[^\\]", pattern, re.DOTALL):
        if part in "[]":
            inside = part == "["
        if part == "\\s":
            part = WHITE if inside else "[%s]" % WHITE
        elif part == "\\d":
            part = DIGITS if inside else "[%s]" % DIGITS
        elif part == "\\S" and not inside:
            part = "[^%s]" % WHITE
        out.append(part)
    return "".join(out)


def blank(value):
    """[string]::IsNullOrWhiteSpace of the value's text."""
    return trim(s(value)) == ""


# ------------------------------------------------------------- letters and words --
# Two texts are the same word to -eq and to a hash table when Windows' own comparison says so: 'Straße' is
# 'Strasse', and a letter with its accent apart is the letter with it on. A lock, a path and a property's name
# go by single letters instead. Python folds other letters than .NET does, so the system is asked.

def _plain(text):
    return text.isascii() and text.isprintable()


def lower(text):
    """text.ToLowerInvariant()."""
    return text.lower() if text.isascii() else _letters(text, False, False)


def _name_key(name):
    """A property's name in any case: a letter outside the basic plane has but one there."""
    if name.isascii():
        return name.lower()
    return "".join(ch if ord(ch) > 0xFFFF else lower(ch) for ch in name)


def upper(text):
    """text.ToUpperInvariant()."""
    return text.upper() if text.isascii() else _letters(text, True, False)


def lower_local(text):
    """text.ToLower(), by this user's language: Turkish has another small letter for I, and another capital for i."""
    return text.lower() if text.isascii() and "I" not in text else _letters(text, False, True)


def upper_local(text):
    """text.ToUpper(), by this user's language."""
    return text.upper() if text.isascii() and "i" not in text else _letters(text, True, True)


def _same_word(a, b, with_case):
    if a == b:
        return True
    if _plain(a) and _plain(b):
        return not with_case and a.lower() == b.lower()
    return _words_equal(a, b, with_case)


def ceq(a, b):
    """-ceq between two texts."""
    return _same_word(a, b, True)


def eq(a, b):
    """-eq between two scalar values: text by word and in any case, and the right side takes the left's type."""
    if a is None or b is None:
        return a is None and b is None
    if isinstance(a, str):
        b = s(b)
        return _same_word(a, b, False)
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


# Python takes these two letters for an 'i' and an 's' in another case; .NET does not.
_NO_CASE = {0x131: "\uffff", 0x17f: "\uffff"}


def caseless(text):
    """A text to search with re.IGNORECASE for what .NET's IgnoreCase finds."""
    return text if text.isascii() else text.translate(_NO_CASE)


class Found:
    """What a search found, in the text as it was given: 'caseless' puts one character for one."""

    def __init__(self, found, text):
        self._found, self._text = found, text

    def group(self, number=0):
        start, end = self._found.span(number)
        return None if start < 0 else self._text[start:end]


def match(pattern, text):
    """-match: a search that ignores case, over the value's text."""
    text = s(text)
    found = re.search(net(pattern), caseless(text), re.IGNORECASE)
    return found and Found(found, text)


def replace(pattern, new, text):
    """-replace, for a new text that holds no '$'."""
    out, at = [], 0
    for found in re.finditer(net(pattern), caseless(text), re.IGNORECASE):
        out += [text[at:found.start()], new]
        at = found.end()
    return "".join(out) + text[at:]


# Letters and marks newer than .NET Framework's own tables, which .NET takes for no part of a word.
_NEWER = ("61 560 588 5ef 7fd 860-86a 870-887 889-88e 897-89f 8b5-8e1 9fc 9fe afa-aff b55 c04 c3c c5d c80 cdd d00 "
           "d04 d3b-d3c d54-d56 d81 e86 e89 e8c e8e-e93 e98 ea0 ea8-ea9 eac eba ece 170d 171f 180f 1878 1abf-1ace "
           "1b4c 1c80-1c8a 1c90-1cba 1cbd-1cbf 1cf2-1cf3 1cfa 1df6-1dfb 2c2f 2c5f 312e-312f 31bb-31bf 4db6-4dbf "
           "9fd6-9fff a7ae-a7af a7b8-a7cd a7d0-a7d1 a7d3 a7d5-a7dc a7f2-a7f6 a82c a8c5 a8fe-a8ff a9bd ab66-ab69")


def in_word(char):
    """Whether .NET's \\b takes a character for part of a word."""
    if char.isascii():
        return char.isalnum() or char == "_"
    if ord(char) > 0xFFFF:
        return False
    if char in "\u200c\u200d\u1734":
        return True
    if unicodedata.category(char) not in ("Lu", "Ll", "Lt", "Lm", "Lo", "Mn", "Nd", "Pc"):
        return False
    return not any(int(row.split("-")[0], 16) <= ord(char) <= int(row.split("-")[-1], 16) for row in _NEWER.split())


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


def starts(text, prefix):
    """text.StartsWith(prefix), by this user's language: a character with no weight of its own is passed over."""
    return text.startswith(prefix) if text.isascii() else _place(text, prefix, False) == 0


def last_blank(text):
    """text.LastIndexOf(' '), by this user's language: a blank that carries an accent is another character."""
    return text.rfind(" ") if text.isascii() else _place(text, " ", True)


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

    _kernel = ctypes.WinDLL("kernel32", use_last_error=True)
    _compare = _kernel.CompareStringEx
    _compare.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.LPCWSTR, ctypes.c_int, wintypes.LPCWSTR,
                         ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p, wintypes.LPARAM]
    _map = _kernel.LCMapStringEx
    _map.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.LPCWSTR, ctypes.c_int, ctypes.c_void_p, ctypes.c_int,
                     ctypes.c_void_p, ctypes.c_void_p, wintypes.LPARAM]
    _find = _kernel.FindNLSStringEx
    _find.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.LPCWSTR, ctypes.c_int, wintypes.LPCWSTR, ctypes.c_int,
                      ctypes.c_void_p, ctypes.c_void_p, ctypes.c_void_p, wintypes.LPARAM]
    _long = _kernel.GetLongPathNameW
    _long.argtypes = [wintypes.LPCWSTR, wintypes.LPWSTR, wintypes.DWORD]
    _FROM_END, _AT_START = 0x800000, 0x100000
    _NORM_IGNORECASE, _LOWER, _UPPER, _SORT_KEY, _LINGUISTIC = 1, 0x100, 0x200, 0x400, 0x01000000
    _INVARIANT = ""  # and None is this user's own language

    def _compared(language, flags, a, b):
        result = _compare(language, flags, a, ulen(a), b, ulen(b), None, None, 0)
        if not result:
            raise OSError(ctypes.get_last_error(), "CompareStringEx failed")
        return result - 2

    def _place(text, wanted, last):
        """Where Windows finds a text in another, -1 for nowhere, counted as .NET counts."""
        return _find(None, _FROM_END if last else _AT_START, text, ulen(text), wanted, ulen(wanted), None, None, None, 0)

    def compare_text(a, b):
        return _compared(None, _NORM_IGNORECASE, a, b)

    def _words_equal(a, b, with_case):
        return _compared(_INVARIANT, 0 if with_case else _NORM_IGNORECASE, a, b) == 0

    def _letters(text, up, by_language):
        size = ulen(text)
        out = ctypes.create_unicode_buffer(size + 1)
        flags = (_UPPER if up else _LOWER) | (_LINGUISTIC if by_language else 0)
        if not _map(None if by_language else _INVARIANT, flags, text, size, out, size, None, None, 0):
            raise OSError(ctypes.get_last_error(), "LCMapStringEx failed")
        return out[:size]

    @functools.lru_cache(maxsize=None)
    def _word_key(text):
        """The same bytes for each text a hash table takes for the same key."""
        if not text:
            return b""
        size = _map(None, _SORT_KEY | _NORM_IGNORECASE, text, ulen(text), None, 0, None, None, 0)
        out = ctypes.create_string_buffer(size)
        if not _map(None, _SORT_KEY | _NORM_IGNORECASE, text, ulen(text), out, size, None, None, 0):
            raise OSError(ctypes.get_last_error(), "LCMapStringEx failed")
        return out.raw
else:
    # Near to Windows' own answers, not the same: its tables are Windows' alone.
    def _sort_weight(text):
        # Windows weighs a hyphen and an apostrophe last, and letters before their case.
        folded = text.casefold()
        return (folded.replace("-", "").replace("'", ""), folded)

    def _place(text, wanted, last):
        return ulen(text[:text.rfind(wanted)]) if last and wanted in text else 0 if text.startswith(wanted) else -1

    def compare_text(a, b):
        ka, kb = _sort_weight(a), _sort_weight(b)
        return (ka > kb) - (ka < kb)

    def _word(text):
        kept = "".join(ch for ch in text if unicodedata.category(ch) != "Cf" and not "\ufe00" <= ch <= "\ufe0f")
        return unicodedata.normalize("NFC", kept).replace("\xdf", "ss").replace("\ufb01", "fi").replace("\ufb02", "fl")

    def _words_equal(a, b, with_case):
        a, b = _word(a), _word(b)
        return a == b if with_case else a.casefold() == b.casefold()

    def _letters(text, up, by_language):
        folded = ((ch, ch.upper() if up else ch.lower()) for ch in text)
        return "".join(new if len(new) == 1 else old for old, new in folded)

    def _word_key(text):
        return _word(text).casefold()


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


def _absolute(path):
    out = os.path.abspath(path)
    if path[-1:] in ("\\", "/") and not out.endswith(SEP) and (WINDOWS or path[-1:] == "/"):
        out += SEP
    return out


def here():
    """The working folder as PowerShell names it: a short name is written out as it starts, and only then."""
    return full(os.getcwd())


def full(path):
    """[System.IO.Path]::GetFullPath: made absolute and tidied, a closing separator kept, a short name written out."""
    if WINDOWS and path.startswith("\\\\?\\"):
        return path
    out = _absolute(path)
    if WINDOWS and any("~" in name and ulen(name) <= 12 for name in out.split(SEP)):
        return _written_out(out)
    return out


def _written_out(path):
    """A path whose names in Windows' short form, such as PROGRA~1, are the long ones, as far as the path exists.

    .NET looks for the longest part that exists, in a buffer no longer than the path. Where the long form does not
    fit, it makes room but then looks further back, so a name just before a short rest stays short. A lock is named
    after what comes out, so that is copied too.
    """
    if path.startswith("\\\\"):
        lead, asked = 6, "\\\\?\\UNC" + path[1:]
        root = asked.find("\\", asked.find("\\", 8) + 1)
    else:
        lead, asked, root = 4, "\\\\?\\" + path, 6
    end, room = len(asked), len(asked) + 1
    while True:
        out = ctypes.create_unicode_buffer(room)
        size = _long(asked[:end], out, room)
        if size >= room:
            room = size
            if end == len(asked):
                continue
        elif size:
            long = out.value + asked[end:]
            return "\\" + long[lead + 1:] if lead == 6 else long[lead:]
        elif ctypes.get_last_error() not in (2, 3):  # no such file, no such folder
            return path
        end = asked.rfind("\\", 0, min(end, len(asked) - 1))
        if end <= root:
            return path


def resolve(path):
    """(Resolve-Path).Path of a path that exists: absolute, in the case it was given.

    Each folder keeps its name as it was written, a blank or a full stop at its end included. The closing
    separator is kept too, save after dots alone: './' and '..\\' name a folder without one.
    """
    path = _norm(path)
    if WINDOWS and re.match(r"^(?:[A-Za-z]:)?(?:\.\.?\\)+$", path):
        path = path[:-1]
    base = here()
    if WINDOWS and lower(path[:2]) == lower(base[:2]) and path[1:2] == ":" and path[2:3] != SEP:
        path = base + SEP + path[2:]
    if not WINDOWS or path.startswith("\\\\") or base.startswith("\\\\") or re.match(r"^[A-Za-z]:(?!\\)", path):
        return _absolute(path)
    if path[1:2] != ":":
        path = base[:2] + path if path[:1] == SEP else base + SEP + path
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
    return lower(full(path))


_DEVICE = re.compile(r"(?:con|prn|aux|nul|com[1-9]|lpt[1-9])(?:\.[^.]*)?\Z", re.IGNORECASE | re.ASCII)


def _device(path):
    """Whether a name is a device's, with or without an ending. Windows 11 keeps such a file, and Test-Path finds none."""
    return WINDOWS and bool(_DEVICE.match(re.split(r"[\\/]", path)[-1]))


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
        return bool(path) and not _device(path) and (os.path.isdir(path) or os.path.isfile(path))
    except (OSError, ValueError):
        return False


def is_file(path):
    try:
        return bool(path) and not _device(path) and os.path.isfile(path)
    except (OSError, ValueError):
        return False


def env(name, default=""):
    return os.environ.get(name, default)


_SHELL_DRIVES = ("alias", "cert", "env", "function", "hkcu", "hklm", "variable", "wsman")


def _assert_drive(path):
    """Join-Path refuses a path on a drive that is not there. What stands before a colon is a drive's name to it."""
    found = re.match(r"^([^\\:]+):", path)
    if not WINDOWS or not found or lower(found.group(1)) in _SHELL_DRIVES:
        return
    name = found.group(1)
    there = _kernel.GetLogicalDrives()
    if not re.match(r"[A-Za-z]\Z", name) or not there >> (ord(name.upper()) - 65) & 1:
        raise PSError("Cannot find drive. A drive with the name '%s' does not exist." % name)


def env_folder(name):
    """A variable that names a folder, for Join-Path, which takes neither a missing one nor an empty one."""
    held = env(name, None)
    if not held:
        raise PSError("Cannot bind argument to parameter 'Path' because it is %s."
                      % ("null" if held is None else "an empty string"))
    _assert_drive(held)
    return held


# .NET opens a file so that no other program may be writing it meanwhile, and refuses when one is. Python's own
# open() goes on then, and would read a file half written or write into one that is in use.
_SHARE_READ, _SHARE_BOTH = 1, 3


def _taken(path, writing, share):
    """A file opened as .NET opens it; what Windows refuses is a PSError in .NET's words. A missing one is Python's."""
    if not WINDOWS:
        return open(path, "wb" if writing else "rb")
    try:
        handle = _winapi.CreateFile(path, 0x40000000 if writing else 0x80000000, share, 0, 2 if writing else 3, 0, 0)
    except OSError as problem:
        if problem.winerror == 32:
            raise PSError("The process cannot access the file '%s' because it is being used by another process."
                          % full(path)) from None
        if problem.winerror == 5:
            raise PSError("Access to the path '%s' is denied." % full(path)) from None
        raise
    if _kernel.GetFileType(wintypes.HANDLE(handle)) != 1:
        _winapi.CloseHandle(handle)
        raise PSError("FileStream was asked to open a device that was not a file. For support for devices like 'com1:' or "
                      "'lpt1:', call CreateFile, then use the FileStream constructors that take an OS handle as an IntPtr.")
    return open(msvcrt.open_osfhandle(handle, 0 if writing else os.O_RDONLY), "wb" if writing else "rb")


def _called(how, count, path, writing, use):
    try:
        with _taken(path, writing, _SHARE_READ) as handle:
            return use(handle)
    except PSError as problem:
        raise PSError('Exception calling "%s" with "%d" argument(s): "%s"' % (how, count, problem)) from None


def read_bytes(path, how="ReadAllBytes", count=1):
    """[IO.File]::ReadAllBytes, or the reading method named, with the number of its arguments."""
    return _called(how, count, path, False, lambda handle: handle.read())


def write_bytes(path, data, how="WriteAllText", count=3):
    """[IO.File]::WriteAllText, or the writing method named, with the number of its arguments."""
    _called(how, count, path, True, lambda handle: handle.write(data))


def delete_file(path):
    """Remove-Item -Force: a file marked read-only goes as well."""
    if WINDOWS:
        os.chmod(path, stat.S_IREAD | stat.S_IWRITE)
    os.remove(path)


def delete_folder(folder):
    """Remove-Item -Recurse -Force, with what cannot be removed left where it is."""
    def again(_act, path, _problem):
        try:
            os.chmod(path, stat.S_IREAD | stat.S_IWRITE)
            os.remove(path) if os.path.isfile(path) else os.rmdir(path)
        except OSError:
            pass

    shutil.rmtree(folder, onerror=again)


def content_bytes(path):
    """The bytes Get-Content reads, which it does while another program writes the file."""
    with _taken(path, False, _SHARE_BOTH) as handle:
        return handle.read()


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
