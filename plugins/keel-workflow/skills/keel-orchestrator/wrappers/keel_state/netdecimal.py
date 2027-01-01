"""Decimal sums and doubles with .NET's own digits.

An item's place in the order is stored as a decimal, and the old tool halves the gap between two
neighbours for a new one. Its decimal holds 96 bits and at most 28 places, so what a sum is rounded
to, and the noughts it keeps at its end, are .NET's and not Python's.
"""
import struct
from decimal import Decimal

_MOST = (1 << 96) - 1
_PLACES = 28


def _parts(value):
    sign, digits, exponent = Decimal(value).as_tuple()
    whole = int("".join(map(str, digits)) or "0")
    if exponent > 0:
        whole, exponent = whole * 10 ** exponent, 0
    return -whole if sign else whole, -exponent


def _rounded(top, bottom):
    """top / bottom to the nearest whole number, a half to the even one."""
    whole, rest = divmod(abs(top), bottom)
    if rest * 2 > bottom or (rest * 2 == bottom and whole & 1):
        whole += 1
    return -whole if top < 0 else whole


def _fitted(whole, places):
    """The nearest value the type can hold."""
    out, kept = whole, places
    while kept > _PLACES or abs(out) > _MOST:
        kept -= 1
        out = _rounded(whole, 10 ** (places - kept))
    return _made(out, kept)


def _made(whole, places):
    digits = tuple(int(d) for d in str(abs(whole)))
    return Decimal((1 if whole < 0 else 0, digits, -places))


def fitted(value):
    """The number as .NET reads it, with no more digits than its type holds; None for one too great for it."""
    _, digits, exponent = value.as_tuple()
    if len(digits) <= 28 and exponent >= -_PLACES:
        return value
    out = _fitted(*_parts(value))
    return None if out.as_tuple().exponent > 0 else out


# ------------------------------------------------------------------- doubles --
# .NET Framework reads a double from the first 18 digits alone and multiplies by powers of ten of 64 bits, so its
# last bit can be another than the nearest one.

# How far each power in .NET's own two tables, 1 to 15 and then 16 to 336 by 16, lies above the exact one cut off.
_ABOVE = {1: (0,) * 15 + (0, 1, 0, -1, -1, -2, -2, -1, -1, -2, -3, -4, -5, -3, -3, -3, -4, -4, -5, -2, -4),
          -1: (1, 1, 1, 3, 2, 2, 2, 3, 2, 4, 4, 4, 5, 4, 3) + (5, 9, 12, 14, 16, 16, 35, 36, 37, 36, 36, 35, 34, 67, 65,
                                                              63, 60, 57, 55, 104, 99)}


def _power(size, sign):
    """10 ** size, or 10 ** -size, as 64 bits with the top one set, and the power of two they are multiplied by."""
    bits = (10 ** size).bit_length()
    above = _ABOVE[sign][size - 1 if size < 16 else 14 + size // 16]
    if sign > 0:
        return (10 ** size << 64 >> bits) + above, bits
    return (1 << 63 + bits) // 10 ** size + above, 1 - bits


def to_double(text):
    """[double]::Parse of a plain number."""
    sign, digits, exponent = Decimal(text).as_tuple()
    digits = "".join(map(str, digits)).lstrip("0")
    if not digits:
        return -0.0 if sign else 0.0
    ten = exponent + len(digits) - len(digits[:18].rstrip("0"))
    value, two = int(digits[:18].rstrip("0")), 64
    if abs(ten) >= 352:
        return float("-inf" if sign else "inf") if ten > 0 else 0.0
    shift = 64 - value.bit_length()
    value, two = value << shift, two - shift
    for part in (abs(ten) & 15, abs(ten) & ~15):
        if part:
            by, more = _power(part, 1 if ten > 0 else -1)
            high, low, other, rest = value >> 32, value & 0xFFFFFFFF, by >> 32, by & 0xFFFFFFFF
            value, two = high * other + (high * rest >> 32) + (low * other >> 32), two + more
            if not value >> 63:
                value, two = value << 1, two - 1
    if value & 1 << 10:
        value += (1 << 10) - 1 + (value >> 11 & 1)
        if value >> 64:
            value, two = value >> 1, two + 1
    two += 0x3FE
    if two >= 0x7FF:
        return float("-inf" if sign else "inf")
    if two > 0:
        bits = (two << 52) + (value >> 11 & (1 << 52) - 1)
    elif two <= -52:
        bits = int(two == -52 and value >= 0x8000000000000058)
    else:
        bits = value >> 12 - two
    return struct.unpack("<d", struct.pack("<Q", bits | sign << 63))[0]


def add(a, b, sign=1):
    (one, places), (two, other) = _parts(a), _parts(b)
    most = max(places, other)
    return _fitted(one * 10 ** (most - places) + sign * two * 10 ** (most - other), most)


def times(value, count):
    whole, places = _parts(value)
    return _fitted(whole * count, places)


def over(value, count):
    """value / count. A division that comes out even keeps its places; any other ends without noughts."""
    whole, places = _parts(value)
    if whole % count == 0:
        return _made(whole // count, places)
    kept = _PLACES
    out = _rounded(whole * 10 ** (kept - places), count)
    while abs(out) > _MOST:
        kept -= 1
        shift = kept - places
        out = _rounded(whole * 10 ** shift, count) if shift >= 0 else _rounded(whole, count * 10 ** -shift)
    while kept > 0 and out % 10 == 0:
        out, kept = out // 10, kept - 1
    return _made(out, kept)
