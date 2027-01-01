"""Times. A stamp names one instant; it is compared as an instant and shown in local time.

New stamps carry this machine's offset. A stamp from before that has none and is this machine's
local time. One in a committed file is in UTC with a Z, so a shared repo carries no zone.
"""
import re
from datetime import datetime, timedelta, timezone

from .psrules import WINDOWS, Moment, PSError, net, s

BARE = re.compile(net(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$"), re.IGNORECASE)
_FORM = re.compile(net(r"^(\d{4})-(\d{2})-(\d{2})[Tt](\d{2}):(\d{2})(?::(\d{2})(?:\.(\d+))?)?"
                       r"\s*(?:([Zz])|([+-])(\d{1,2}(?=:|\s*$)|\d{1,2}(?=\d{2}\s*$))(?::?(\d{1,2}))?)?\s*$".replace(r"\d", "[0-9]")))
_EPOCH = datetime(1, 1, 1, tzinfo=timezone.utc)

if WINDOWS:
    # Windows' own rules for the zone, year by year. Python's follow the TZ variable, which a Unix
    # shell on Windows may set in a form they misread.
    import ctypes

    class _SystemTime(ctypes.Structure):
        _fields_ = [(n, ctypes.c_uint16) for n in ("year", "month", "weekday", "day", "hour", "minute", "second", "ms")]

    _to_local = ctypes.windll.kernel32.SystemTimeToTzSpecificLocalTimeEx
    _to_local.argtypes = [ctypes.c_void_p, ctypes.POINTER(_SystemTime), ctypes.POINTER(_SystemTime)]

    def _offset_at(utc):
        """The local offset at an instant given as a naive UTC time."""
        whole = utc.replace(microsecond=0)
        if utc.year < 1602:  # Windows counts from 1601; its first rule holds for all before
            whole = utc = whole.replace(year=1604)
        source = _SystemTime(utc.year, utc.month, 0, utc.day, utc.hour, utc.minute, utc.second, 0)
        target = _SystemTime()
        if not _to_local(None, ctypes.byref(source), ctypes.byref(target)):
            return timedelta(0)
        local = datetime(target.year, target.month, target.day, target.hour, target.minute, target.second)
        return local - whole
else:
    def _offset_at(utc):
        return utc.replace(tzinfo=timezone.utc).astimezone().utcoffset()


def _local_offset(local):
    """The offset of a local wall time; the standard one where a clock change makes two or none."""
    day = timedelta(hours=26)
    try:
        candidates = {_offset_at(local - day), _offset_at(local + day)}
        real = [o for o in candidates if _offset_at(local - o) == o]
    except OverflowError:
        return _offset_at(local)  # the first or the last day there is
    return min(real or candidates)


# The stamps this run made. A committed file gets these in UTC and any other text as it stands, for a
# person may have typed one.
_made = set()


def now():
    """A new stamp, with this machine's offset."""
    utc = datetime.now(timezone.utc).replace(tzinfo=None, microsecond=0)
    offset = _offset_at(utc)
    minutes = int(offset.total_seconds() // 60)
    sign = "-" if minutes < 0 else "+"
    text = "%s%s%02d:%02d" % ((utc + offset).isoformat(), sign, abs(minutes) // 60, abs(minutes) % 60)
    _made.add(text)
    return text


NOT_A_TIME = 'Exception calling "ParseExact" with "3" argument(s): "String was not recognized as a valid DateTime."'
NO_SUCH_TIME = ('Exception calling "ParseExact" with "3" argument(s): "The DateTime represented by the string is not '
                'supported in calendar System.Globalization.GregorianCalendar."')


def today():
    utc = datetime.now(timezone.utc).replace(tzinfo=None)
    return (utc + _offset_at(utc)).strftime("%Y-%m-%d")


def instant(value):
    """The instant a stamp names, None for anything that is not a stamp."""
    if isinstance(value, Moment):
        return value.when
    if not isinstance(value, str):
        return None
    found = _FORM.match(value)
    if BARE.match(value) and (found is None or len(value) > 19 or value[10] == "t"):
        raise PSError(NOT_A_TIME)  # a small t, a line break after it or a digit of another script
    if found is None:
        return None
    year, month, day, hour, minute, second, fraction, utc, sign, hours, minutes = found.groups()
    try:
        naive = datetime(int(year), int(month), int(day), int(hour), int(minute), int(second or 0),
                         int(((fraction or "0") + "000000")[:6]))
        if utc:
            offset = timedelta(0)
        elif sign is None:
            offset = _local_offset(naive)
        else:
            size = timedelta(hours=int(hours), minutes=int(minutes or 0))
            if int(minutes or 0) > 59 or size > timedelta(hours=14):
                return None
            offset = -size if sign == "-" else size
        return (naive - offset).replace(tzinfo=timezone.utc)
    except (ValueError, OverflowError):
        if BARE.match(value):
            raise PSError(NO_SUCH_TIME) from None
        return None


def ticks(value):
    """The instant as .NET counts it, 0 for anything that is not a stamp."""
    when = instant(value)
    if when is None:
        return 0
    span = when - _EPOCH
    return (span.days * 86400 + span.seconds) * 10000000 + span.microseconds * 10


def to_utc(value):
    """A stamp in UTC with a Z; anything that is not a stamp as it was."""
    when = instant(value)
    return value if when is None else when.strftime("%Y-%m-%dT%H:%M:%S").rjust(19, "0") + "Z"


_OFFSET = re.compile(net(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$"), re.IGNORECASE)


def committed(value, every=False):
    """A value as a committed file holds it. 'every' is for an export, which moves stamps older runs made."""
    if isinstance(value, Moment) or isinstance(value, str) and (value in _made or (every and (BARE.match(value) or _OFFSET.match(value)))):
        return to_utc(value)
    return value


def latest(values, every=False):
    """The newest stamp of some, as a committed file holds it; None when none is a stamp."""
    best, text = None, None
    for value in values:
        when = instant(value)
        if when is not None and (best is None or when > best):
            best, text = when, s(committed(value, every))
    return text


def local(value):
    """A stamp as this machine's local time, for a display."""
    if value is None:
        return ""
    if isinstance(value, str) and BARE.match(value):
        return value
    when = instant(value)
    if when is None:
        return s(value)
    utc = when.replace(tzinfo=None)
    return (utc + _offset_at(utc)).replace(microsecond=0).isoformat()


def local_date(value):
    """The local date of a stamp, '' for none."""
    found = re.match(net(r"^\d{4}-\d{2}-\d{2}"), local(value))
    return found.group() if found else ""


_DATE = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}\Z")


def parse_date(text):
    """The date a text holds; raises as PowerShell does for one that holds none."""
    date = exact_date(text)
    if date is None:
        shaped = isinstance(text, str) and _DATE.match(text)
        raise PSError(NO_SUCH_TIME if shaped else NOT_A_TIME)
    return date


def exact_date(text):
    """[datetime]::ParseExact(text, 'yyyy-MM-dd'): a date, or None."""
    if not isinstance(text, str) or not _DATE.match(text):
        return None
    try:
        return datetime.strptime(text, "%Y-%m-%d").date()
    except ValueError:
        return None
