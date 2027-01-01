"""Writing files, each in the shape the old tool gives it."""
import os

from . import locks
from .psjson import dumps
from .psrules import PSError, parent, read_bytes, write_bytes


def file_shape(path):
    """(byte-order mark, line ending, closing line ending) of a file, which a rewrite keeps.

    A writer that imposes one shape makes a small edit show as a change of every line. A file that
    does not exist yet gets the shape the old tool gives one: a mark, CRLF, a closing line ending.
    """
    default = (True, "\r\n", True)
    try:
        data = read_bytes(path)
    except (PSError, OSError):
        return default
    if not data:
        return default
    crlf = data.count(b"\r\n")
    lf = data.count(b"\n") - crlf
    cr = data.count(b"\r") - crlf
    eol = "\r\n"
    if (crlf or lf or cr) and not (crlf >= lf and crlf >= cr):
        eol = "\n" if lf >= cr else "\r"
    return data[:3] == b"\xef\xbb\xbf", eol, data[-1:] in (b"\n", b"\r")


def utf8(text):
    """The text's bytes. Half of a two-part character alone becomes the replacement character, as .NET has it."""
    try:
        return text.encode("utf-8")
    except UnicodeEncodeError:
        return text.encode("utf-16-le", "surrogatepass").decode("utf-16-le", "replace").encode("utf-8")


def ensure_dir(folder):
    os.makedirs(folder, exist_ok=True)


def write_json(path, value, check_unchanged=False):
    """Serialise, then write in the shape found. The check runs last, just before the write."""
    folder = parent(path)
    if folder:
        os.makedirs(folder, exist_ok=True)
    mark, eol, closing = file_shape(path)
    text = dumps(value, 14).replace("\r\n", "\n").replace("\r", "\n")
    if closing:
        text += "\n"
    data = utf8(text.replace("\n", eol))
    if check_unchanged:
        locks.assert_unchanged(path)
    write_bytes(path, (b"\xef\xbb\xbf" if mark else b"") + data)


def write_guarded_json(path, value):
    write_json(path, value, check_unchanged=True)
    locks.note_written(path)


def write_text(path, text):
    """UTF-8 with no byte-order mark, and the text as it is."""
    os.makedirs(parent(path), exist_ok=True)
    write_bytes(path, utf8(text))
