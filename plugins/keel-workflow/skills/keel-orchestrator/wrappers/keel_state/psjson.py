"""JSON as Windows PowerShell 5.1 reads and prints it.

Stored files keep the old tool's exact bytes: an installed older keel may write the same project,
and a shared project's files are committed, so another layout would rewrite every one of them.
"""
import json
import re
from decimal import Decimal

from . import netjson
from .netdecimal import fitted, to_double
from .psrules import RESERVED, WINDOWS, Moment, Obj, PSError, content_bytes, lower, round_trip, s


class _Unlike(ValueError):
    """The two readers part on this text, so PowerShell's own decides."""


def _number(text):
    # A plain decimal keeps its digits (2.50 stays 2.50); one with an exponent is a double.
    if "e" in text or "E" in text:
        value = to_double(text)
        if value in (float("inf"), float("-inf")):
            raise _Unlike()
        return value
    value = fitted(Decimal(text))
    if value is None:
        return to_double(text)
    return value if value else abs(value)  # -0.0 is stored as 0.0


def _integer(text):
    value = int(text)
    if abs(value) >= 1 << 96:
        return to_double(text)
    return value


def _pairs(pairs):
    seen = set()
    for name, _ in pairs:
        low = lower(name)
        if low in seen or name in ("", "__type") or low in RESERVED:
            raise _Unlike()
        seen.add(low)
    return Obj(pairs)


def _unlike(text):
    raise _Unlike()


_decoder = json.JSONDecoder(object_pairs_hook=_pairs, parse_float=_number, parse_int=_integer, parse_constant=_unlike,
                            strict=False)


def _objects(value):
    """What the .NET reader returned, as this package's own objects."""
    if isinstance(value, list):
        return [_objects(item) for item in value]
    if not isinstance(value, dict):
        return value
    out = Obj()
    for name, held in value.items():
        if out.has(name) or lower(name) == "pstypenames":  # which each object has from the start
            first = ([known for known in out.names() if lower(known) == lower(name)] or ["pstypenames"])[0]
            raise PSError("Cannot convert the JSON string because a dictionary that was converted from the string "
                          "contains the duplicated keys '%s' and '%s'." % (first, name))
        held = _objects(held)
        if name == "":
            raise PSError('Cannot process argument because the value of argument "name" is not valid. Change the value of '
                          'the "name" argument and run the operation again.')
        if lower(name) in RESERVED:
            raise PSError('The member name "%s" is reserved.' % name)
        out[name] = held
    return out


def parse(text):
    """The value a JSON text holds; None for an empty text. A text PowerShell refuses raises PSError."""
    plain = text.strip(" \t\r\n")
    if plain == "":
        return None
    try:
        # Half of a two-part character is replaced by the .NET reader and kept by Python's, and a time is a time there.
        if not re.search(r'\\u[dD][89a-fA-F]|"\\/Date\(', plain):
            value, end = _decoder.raw_decode(plain)
            if end == len(plain):
                return value
    except ValueError:
        pass
    try:
        return _objects(netjson.Reader(text).read())
    except netjson.Refused as problem:
        raise PSError(str(problem)) from None


_MARKS = ((b"\xef\xbb\xbf", "utf-8"), (b"\xff\xfe\x00\x00", "utf-32-le"), (b"\x00\x00\xfe\xff", "utf-32-be"),
          (b"\xff\xfe", "utf-16-le"), (b"\xfe\xff", "utf-16-be"))


# Two bytes that can start no character: .NET replaces them by one mark, Python by two.
_PAIR = re.compile(b"\xe0[\x80-\x9f]|\xed[\xa0-\xbf]|\xf0[\x80-\x8f]|\xf4[\x90-\xbf]")


def from_utf8(data):
    """[System.Text.UTF8Encoding]::GetString: a mark at the start is a character here."""
    return _PAIR.sub(b"\xff", data).decode("utf-8", "replace")


def decode(data, unmarked="utf-8"):
    """A file's bytes as text: by the mark it starts with, which PowerShell's own '>' writes, else as named."""
    for mark, name in _MARKS:
        if data.startswith(mark):
            data, unmarked = data[len(mark):], name
            break
    return from_utf8(data) if unmarked == "utf-8" else data.decode(unmarked, "replace")


def read_text(path):
    """A file's text as Get-Content -Raw -Encoding UTF8 gives it."""
    try:
        data = content_bytes(path)
    except OSError as err:
        raise PSError("Could not read '%s': %s" % (path, err.strerror)) from None
    return decode(data)


def read_plain(path):
    """A file's text as Get-Content -Raw gives it with no encoding named: by its mark, else in the
    machine's own code page. None when it is empty or cannot be read."""
    try:
        data = content_bytes(path)
    except (PSError, OSError):
        return None
    return decode(data, "mbcs" if WINDOWS else "utf-8") if data else None


def read_json(path):
    return parse(read_text(path))


# -------------------------------------------------------------------- printing --

_ESCAPE = re.compile("[\\x00-\\x1f\"\\\\'<>&\\u0085\\u2028\\u2029]")
_SHORT = {"\b": "\\b", "\f": "\\f", "\n": "\\n", "\r": "\\r", "\t": "\\t", '"': '\\"', "\\": "\\\\"}


def quote(text):
    return '"' + _ESCAPE.sub(lambda m: _SHORT.get(m.group()) or "\\u%04x" % ord(m.group()), text) + '"'


def _scalar(value):
    if value is None:
        return "null"
    if value is True:
        return "true"
    if value is False:
        return "false"
    if isinstance(value, Moment):
        return '"\\/Date(%d)\\/"' % value.ms
    if isinstance(value, str):
        return quote(value)
    if isinstance(value, float):
        return round_trip(value)
    return s(value)


def _deep(value):
    # An item of a list that lies past the depth asked for.
    if isinstance(value, Obj):
        return ""
    return "System.Object[]" if isinstance(value, list) else s(value)


def _members(value):
    if isinstance(value, Obj):
        return value.items()
    return list(value.items())


def dumps(value, depth, _column=0, _level=0):
    """ConvertTo-Json -Depth: members are indented from the column their bracket stands in."""
    if isinstance(value, (list, tuple)):
        if _level > depth:
            return quote(" ".join(_deep(v) for v in value))
        inner = " " * (_column + 4)
        rows = [inner + dumps(v, depth, _column + 4, _level + 1) for v in value]
        return "[\r\n" + ",\r\n".join(rows) + "\r\n" + " " * _column + "]"
    if isinstance(value, (Obj, dict)):
        if _level > depth:
            return quote(s(value) if isinstance(value, Obj) else "System.Collections.Specialized.OrderedDictionary")
        inner = " " * (_column + 4)
        rows = []
        for name, item in _members(value):
            head = quote(name) + ":  "
            rows.append(inner + head + dumps(item, depth, _column + 4 + len(head), _level + 1))
        return "{\r\n" + ",\r\n".join(rows) + "\r\n" + " " * _column + "}"
    return _scalar(value)
