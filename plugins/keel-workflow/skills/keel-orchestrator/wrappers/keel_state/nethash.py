"""The order in which Windows PowerShell lists the keys of a hash table.

The old tool stores a verify binding's files as one, so this order is the order of the lines in the
stored file. Measured against powershell.exe: the hash of a name is taken over Windows' sort key for
it, and the table is .NET Framework's, which steps over a full place and lists from the last back.
"""
from .psrules import WINDOWS, Obj, sort_by, sort_unique, ulen

_PRIMES = (3, 7, 11, 17, 23, 29, 37, 47, 59, 71, 89, 107, 131, 163, 197, 239, 293, 353, 431, 521, 631, 761, 919, 1103,
           1327, 1597, 1931, 2333, 2801, 3371, 4049, 4861, 5839, 7013, 8419, 10103, 12143, 14591, 17519, 21023, 25229,
           30293, 36353, 43627, 52361, 62851, 75431, 90523, 108631, 130363, 156437, 187751, 225307, 270371, 324449)

if WINDOWS:
    import ctypes
    from ctypes import wintypes

    _map = ctypes.WinDLL("kernel32", use_last_error=True).LCMapStringEx
    _map.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.LPCWSTR, ctypes.c_int, ctypes.c_void_p, ctypes.c_int,
                     ctypes.c_void_p, ctypes.c_void_p, wintypes.LPARAM]
    _SORT_KEY_ANY_CASE = 0x400 | 1

    def _sort_key(text):
        size = _map(None, _SORT_KEY_ANY_CASE, text, ulen(text), None, 0, None, None, 0)
        buffer = ctypes.create_string_buffer(size)
        _map(None, _SORT_KEY_ANY_CASE, text, ulen(text), buffer, size, None, None, 0)
        return buffer.raw


def _hash(text):
    """The name's hash, without its sign."""
    odd = even = 5381
    key = _sort_key(text) if text else b""
    for at in range(0, len(key), 2):
        if key[at] == 0:
            break
        odd = (odd * 33 ^ key[at]) & 0xFFFFFFFF
        if at + 1 >= len(key) or key[at + 1] == 0:
            break
        even = (even * 33 ^ key[at + 1]) & 0xFFFFFFFF
    return (odd + even * 1566083941) & 0x7FFFFFFF


def _put(places, entry):
    size = len(places)
    at = entry[0] % size
    step = 1 + (entry[0] * 101 & 0xFFFFFFFF) % (size - 1)
    while places[at] is not None:
        at = (at + step) % size
    places[at] = entry


def listed(names):
    """The names, put into a hash table one by one, in the order the table lists them."""
    if not WINDOWS:
        return sorted(names)
    places = [None] * 3
    for count, name in enumerate(names):
        if count >= int(0.72 * len(places)):
            grown = [None] * next(p for p in _PRIMES if p >= 2 * len(places))
            for entry in places:
                if entry is not None:
                    _put(grown, entry)
            places = grown
        _put(places, (_hash(name), name))
    return [entry[1] for entry in reversed(places) if entry is not None]


def in_order(table):
    """A table's keys through Sort-Object, which hands names it calls equal on in an order that follows the table's."""
    return sort_by(listed(table.keys()))


def all_names(*tables):
    """The keys of some tables through Sort-Object -Unique. Which of two equal names stays follows the tables' order."""
    return sort_unique([name for table in tables for name in listed(table.keys())])


def stored(table):
    """A table as the object the old tool stores for it."""
    return Obj((name, table[name]) for name in listed(table.keys()))
