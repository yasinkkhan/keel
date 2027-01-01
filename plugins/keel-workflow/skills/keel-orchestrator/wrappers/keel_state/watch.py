"""Ending with the PowerShell that started this tool through forward.ps1.

Windows leaves a program running when the one that started it is killed. A session that kills the PowerShell it
started would then leave a write running, with its lock held, which nobody is waiting for.
"""
import os
import sys
import threading

from .psrules import WINDOWS

SYNCHRONIZE = 0x00100000
FOREVER = 0xFFFFFFFF


def start():
    """Watch the process forward.ps1 named, and end when it ends. A launcher that names none is not watched."""
    given = getattr(sys, "_xoptions", {}).get("keel_parent")
    if not WINDOWS or not isinstance(given, str) or not (given.isascii() and given.isdigit()):
        return
    import ctypes
    from ctypes import wintypes
    kernel = ctypes.WinDLL("kernel32")
    kernel.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
    kernel.OpenProcess.restype = wintypes.HANDLE
    kernel.WaitForSingleObject.argtypes = [wintypes.HANDLE, wintypes.DWORD]
    kernel.WaitForSingleObject.restype = wintypes.DWORD
    handle = kernel.OpenProcess(SYNCHRONIZE, False, int(given))
    if not handle:  # refused, or gone already: the command runs unwatched, as it does from the other launchers
        return

    def wait():
        if kernel.WaitForSingleObject(handle, FOREVER) == 0:
            os._exit(1)

    threading.Thread(target=wait, daemon=True).start()
