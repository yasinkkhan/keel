"""The JSON reader inside Windows PowerShell 5.1, for a text Python's stricter one refuses.

PowerShell takes single quotes, names without quotes, 01, .5 and a key repeated exactly, which a merge
that kept both sides of a line leaves behind. A stored file it reads must be read here too, and one it
refuses is refused in its words. Each method follows .NET's JavaScriptObjectDeserializer step by step.
"""
import math
import re
from decimal import Decimal

from .netdecimal import fitted, to_double
from .psrules import WHITE, Moment, net, trim

_ESCAPES = {"b": "\b", "f": "\f", "n": "\n", "r": "\r", "t": "\t", '"': '"', "'": "'", "/": "/"}
_TIME = re.compile(r'"\\/Date\((-?[0-9]+)(?:[a-zA-Z]|[+-][0-9]{4})?\)\\/"')
_FIRST_MS, _LAST_MS = -62135596800000, 253402300799999
_OBJECT = "Invalid object passed in, ':' or '}' expected."


class Refused(Exception):
    pass


def number(text):
    """The number a bare word is, by .NET's rules; None for a word that is none."""
    if "e" not in text.lower():
        if re.match(r"^[+-]?[0-9]+\Z", text) and -(1 << 63) <= int(text) < 1 << 63:
            return int(text)
        found = re.match(r"^([+-]?)([0-9]+\.?[0-9]*|\.[0-9]+)([+-]?)\Z", text)
        if found and not (found.group(1) and found.group(3)):
            value = Decimal(found.group(1) + found.group(3) + found.group(2))
            if abs(value) < 1 << 96:
                if value == value.to_integral_value() and "." not in text:
                    return int(value)
                value = fitted(value)
                if value is not None:
                    return value if value else abs(value)
    if text in ("NaN", "Infinity", "-Infinity"):
        return float(text)
    if re.match(r"^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?\Z", text):
        value = to_double(text)
        if not math.isinf(value):
            return value
    return None


class Reader:
    def __init__(self, text):
        self.text, self.at = text, 0

    def read(self):
        value = self._value()
        if self._solid() is not None:
            raise Refused("Invalid JSON primitive: %s." % self.text[self.at:])
        return value

    def _next(self):
        if self.at >= len(self.text):
            return None
        self.at += 1
        return self.text[self.at - 1]

    def _solid(self):
        """The next character that is not white space."""
        char = self._next()
        while char is not None and char in WHITE:
            char = self._next()
        return char

    def _refuse(self, message):
        raise Refused("%s (%d): %s" % (message, self.at, self.text))

    def _value(self):
        char = self._solid()
        if char is None:
            return None
        self.at -= 1
        if char == "{":
            return self._object()
        if char == "[":
            return self._array()
        if char in "\"'":
            return self._time() or self._string()
        word = self._word()
        if word in ("null", "true", "false"):
            return {"null": None, "true": True, "false": False}[word]
        value = number(word)
        if value is None:
            raise Refused("Invalid JSON primitive: %s." % word)
        return value

    def _time(self):
        """A time as PowerShell stores one, None for any other text."""
        found = _TIME.match(self.text, self.at)
        if found is None or not -(1 << 63) <= int(found.group(1)) < 1 << 63:
            return None
        ms = int(found.group(1))
        if not _FIRST_MS <= ms <= _LAST_MS:
            raise Refused("Ticks must be between DateTime.MinValue.Ticks and DateTime.MaxValue.Ticks.\r\nParameter name: ticks")
        self.at = found.end()
        return Moment(ms)

    def _object(self):
        out = self._members()
        # .NET keeps this name for itself, and takes it out unless it is null.
        kind = out.get("__type")
        if isinstance(kind, dict):
            raise Refused("No parameterless constructor defined for type of 'System.String'.")
        if isinstance(kind, list):
            raise Refused("Type 'System.String' is not supported for deserialization of an array.")
        if kind is not None:
            del out["__type"]
        return out

    def _members(self):
        self._next()
        out = None
        while True:
            char = self._solid()
            if char is None:
                self._refuse(_OBJECT)
            self.at -= 1
            if char == ":":
                self._refuse("Invalid object passed in, member name expected.")
            name = None
            if char != "}":
                name = self._string() if char in "\"'" else self._word()
                if self._solid() != ":":
                    self._refuse(_OBJECT)
            if out is None:
                out = {}
                if name is None:
                    self._solid()
                    return out
            out[name] = self._value()
            char = self._solid()
            if char == "}":
                return out
            if char != ",":
                self._refuse(_OBJECT)

    def _array(self):
        self._next()
        out, more = [], False
        while True:
            char = self._solid()
            if char is None or char == "]":
                break
            self.at -= 1
            out.append(self._value())
            more = False
            char = self._solid()
            if char == "]":
                break
            more = True
            if char != ",":
                self._refuse("Invalid array passed in, ',' expected.")
        if more:
            self._refuse("Invalid array passed in, extra trailing ','.")
        if char != "]":
            self._refuse("Invalid array passed in, ']' expected.")
        return out

    def _word(self):
        start = self.at
        while self.at < len(self.text) and (self.text[self.at].isalnum() or self.text[self.at] in ".-_+"):
            self.at += 1
        return self.text[start:self.at]

    def _string(self):
        quote, out = self._next(), []
        while True:
            char = self._next()
            if char is None:
                self._refuse("Unterminated string passed in.")
            if char == quote:
                break
            if char == "\\":
                char = self._escape()
            out.append(char)
        text = "".join(out)
        if any("\ud800" <= char <= "\udfff" for char in text):
            # Two halves make one character; half of one is replaced.
            text = text.encode("utf-16-le", "surrogatepass").decode("utf-16-le", "replace")
        return text

    def _escape(self):
        char = self._next()
        if char is None:
            self._refuse("Unterminated string passed in.")
        if char == "\\":
            return char
        if char == "u":
            digits = self.text[self.at:self.at + 4]
            if len(digits) < 4:
                raise Refused("Value cannot be null.\r\nParameter name: String")
            self.at += 4
            if not re.match(net(r"^\s*[0-9A-Fa-f]+\s*\Z"), digits):
                raise Refused("Input string was not in a correct format.")
            return chr(int(trim(digits), 16))
        if char not in _ESCAPES:
            self._refuse("Unrecognized escape sequence.")
        return _ESCAPES[char]
