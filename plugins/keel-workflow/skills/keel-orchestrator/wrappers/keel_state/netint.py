"""[int] of a value, as PowerShell casts one: a half goes to the even number, and a text may be hexadecimal."""
import re
from decimal import ROUND_HALF_EVEN, Decimal

from .psrules import Obj, PSError, handed_on, s, trim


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


def read(text):
    """(value, problem) of a text."""
    if text == "":
        return 0, None
    clean = trim(text)
    if clean == "":
        return None, "Index was outside the bounds of the array."
    prefix = re.match(r"^(0x|&h|#)", clean, re.IGNORECASE)
    return _hexadecimal(clean[prefix.end():]) if prefix else _decimal(clean)


def to_int(value):
    value = handed_on(value)
    if value is None or isinstance(value, bool):
        return int(value or 0)
    if isinstance(value, (Obj, list)):
        text, kind = s(value), "System.Management.Automation.PSCustomObject"
        if isinstance(value, list):
            text = kind = "System.Object[]"
        raise PSError('Cannot convert the "%s" value of type "%s" to type "System.Int32".' % (text, kind))
    if isinstance(value, str):
        whole, problem = read(value)
    else:
        try:
            whole = int(Decimal(value).to_integral_value(ROUND_HALF_EVEN))
        except ArithmeticError:
            whole = 1 << 31
        problem = None if -(1 << 31) <= whole < 1 << 31 else "Value was either too large or too small for an Int32."
    if problem:
        raise PSError('Cannot convert value "%s" to type "System.Int32". Error: "%s"' % (s(value), problem))
    return whole
