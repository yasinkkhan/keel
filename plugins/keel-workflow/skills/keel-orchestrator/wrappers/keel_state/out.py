"""What the tool prints, and how it stops.

Text goes out in the console's code page, with the nearest character put in for one it lacks,
because that is what powershell.exe did and the callers read those bytes.
"""
import os
import re
import sys

from .psrules import net

WINDOWS = os.name == "nt"
EOL = "\r\n" if WINDOWS else "\n"


class Stop(Exception):
    """Ends the run with an exit code; whatever locks are held are let go on the way out."""

    def __init__(self, code):
        super().__init__(code)
        self.code = code


if WINDOWS:
    import ctypes

    def _code_page():
        kernel = ctypes.windll.kernel32
        return kernel.GetConsoleOutputCP() or kernel.GetACP()

    _page = _code_page()

    def encode(text):
        if not text:
            return b""
        if text.isascii():
            return text.encode("ascii")
        wide = text.encode("utf-16-le", "surrogatepass")
        count = len(wide) // 2
        convert = ctypes.windll.kernel32.WideCharToMultiByte
        convert.argtypes = [ctypes.c_uint, ctypes.c_uint, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p,
                            ctypes.c_int, ctypes.c_void_p, ctypes.c_void_p]
        size = convert(_page, 0, wide, count, None, 0, None, None)
        buffer = ctypes.create_string_buffer(size)
        convert(_page, 0, wide, count, buffer, size, None, None)
        return buffer.raw
else:
    def encode(text):
        return text.encode("utf-8", "replace")


_pending = []


def _write(stream, text):
    try:
        if stream.isatty():
            stream.write(text.replace("\r\n", "\n"))
            stream.flush()
            return
        stream.flush()
        stream.buffer.write(encode(text))
        stream.buffer.flush()
    except OSError:  # whoever was reading has gone; what the command did stands, and so does its exit code
        os.dup2(os.open(os.devnull, os.O_WRONLY), stream.fileno())


def flush():
    if _pending:
        text = "".join(_pending)
        _pending.clear()
        _write(sys.stdout, text)


def line(text=""):
    """Write-Output of one text."""
    _pending.append(text + EOL)


def err(text):
    """One line on standard error."""
    flush()
    _write(sys.stderr, text + EOL)


def fail(code, message):
    """The refusal: one line on standard error, and the exit code, which is the contract."""
    err("KEEL-STATE: " + message)
    raise Stop(code)


class _Report:
    """The state behind 'status -Actionable' and 'status -Report'.

    -Actionable prints only the lines marked as something to act on. -Report prints none: each
    marked line becomes an entry under its kind, a continuation line joins the entry before it,
    and every other line is kept, for the report reads the 'next' line back from them.
    """

    act_only = False
    on = False
    remote = False
    remote_read = False
    entries = []
    lines = []


report = _Report()


def say(message, act=False, kind="", more=False):
    if report.on:
        if act:
            if more and report.entries:
                report.entries[-1]["lines"].append(message)
            else:
                report.entries.append({"kind": kind, "lines": [message]})
        else:
            report.lines.append(message)
        return
    if report.act_only and not act:
        return
    line("KEEL: " + message)


_IDS = re.compile(net(r"(?<![A-Za-z0-9])(?:G\d+|E\d+|W\d+(?:\.\d+[a-z]?)?|S\d{4}|I\d{4})(?![A-Za-z0-9])"))


def plan_ids(text):
    """The plan ids a text names, in the order they first appear."""
    return list(dict.fromkeys(_IDS.findall(text)))
