"""The write lock: one writer at a time on a project, or on a store under the state home.

On Windows it is the named mutex the old tool takes, under the same name, so that an older keel on
this machine and this one wait for each other. Elsewhere it is a locked file under the state home.
A holder that dies lets go of both kinds.
"""
import hashlib
import os
import time

from . import paths
from .out import fail
from .psrules import WINDOWS, leaf, path_key, read_bytes

# The slowest measured hold of a project is over a second; the signal store is held across GitHub
# calls of about a second each.
WAIT_SECONDS = 10

_held = {}
_read_shas = {}
_written = []


def content_sha(path):
    """The SHA-256 of a file, '' when it does not exist."""
    try:
        return hashlib.sha256(read_bytes(path)).hexdigest()
    except FileNotFoundError:
        return ""


def lock_name(target):
    return "Global\\keel-write-" + hashlib.sha256(path_key(target).encode("utf-8")).hexdigest()


def written_note():
    if not _written:
        return "Nothing was written."
    return "This command had already written %s; nothing more was written." % ", ".join(_written)


if WINDOWS:
    import ctypes
    from ctypes import wintypes

    _kernel = ctypes.WinDLL("kernel32", use_last_error=True)
    _kernel.CreateMutexW.argtypes = [ctypes.c_void_p, wintypes.BOOL, wintypes.LPCWSTR]
    _kernel.CreateMutexW.restype = wintypes.HANDLE
    _kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
    _kernel.ReleaseMutex.argtypes = [wintypes.HANDLE]
    _kernel.CloseHandle.argtypes = [wintypes.HANDLE]

    def _open(name):
        """The lock's handle, None where this process may not open it."""
        return _kernel.CreateMutexW(None, False, name) or None

    def _take(handle):
        # 0: ours. 0x80: ours too, its last holder died with it.
        return _kernel.WaitForSingleObject(handle, WAIT_SECONDS * 1000) in (0, 0x80)

    def _drop(handle, owned):
        if owned:
            _kernel.ReleaseMutex(handle)
        _kernel.CloseHandle(handle)
else:
    import fcntl

    def _open(name):
        folder = os.path.join(paths.HOME, "locks")
        try:
            os.makedirs(folder, exist_ok=True)
            return os.open(os.path.join(folder, name.rsplit("-", 1)[1] + ".lock"), os.O_RDWR | os.O_CREAT, 0o600)
        except PermissionError:
            return None

    def _take(handle):
        end = time.monotonic() + WAIT_SECONDS
        while True:
            try:
                fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
                return True
            except OSError:
                if time.monotonic() >= end:
                    return False
                time.sleep(0.05)

    def _drop(handle, owned):
        os.close(handle)


def enter(target, what):
    name = lock_name(target)
    if name in _held:
        return
    handle = _open(name)
    if handle is None:
        fail(89, "The write lock for %s exists but this process may not open it; most likely another user or an "
                 "elevated session created it and is still running. %s Re-run the command when that session has "
                 "finished." % (what, written_note()))
    if not _take(handle):
        _drop(handle, False)
        fail(89, "Another keel command is writing %s and did not finish within %d seconds. %s Re-run the command."
                 % (what, WAIT_SECONDS, written_note()))
    _held[name] = handle


def leave(target):
    handle = _held.pop(lock_name(target), None)
    if handle is not None:
        _drop(handle, True)
        _read_shas.pop(path_key(target), None)


def leave_all():
    for handle in _held.values():
        _drop(handle, True)
    _held.clear()


def note_read(path):
    """Remember what a file holds now, so a write can tell whether another writer changed it."""
    _read_shas[path_key(path)] = content_sha(path)


def assert_unchanged(path):
    """Refuse when a file read for a rewrite has moved: an older keel may write without the lock."""
    before = _read_shas.get(path_key(path))
    if before is not None and content_sha(path) != before:
        fail(89, "'%s' changed after this command read it, so writing now would erase another command's write. %s "
                 "Re-run the command." % (leaf(path), written_note()))


def wrote(path):
    """Name a file as written, for a refusal that comes after it."""
    _written.append(leaf(path))


def note_written(path):
    note_read(path)
    wrote(path)
