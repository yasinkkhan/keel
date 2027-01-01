"""The entry the launchers start: python -I -S main.py <verb> ...

-I keeps the working folder and the user's own packages off the import path, so a file named like a
module here cannot be run in its place. This file adds the one folder that is needed.
"""
import os
import sys

if sys.version_info < (3, 9):
    sys.stderr.write("KEEL-STATE: keel's state tool needs Python 3.9 or newer; this is %d.%d.\n" % sys.version_info[:2])
    sys.exit(90)

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from keel_state import watch  # noqa: E402
from keel_state.cli import main  # noqa: E402
from keel_state.options import typed_words  # noqa: E402

if __name__ == "__main__":
    watch.start()
    sys.exit(main(typed_words(sys.argv[1:], getattr(sys, "_xoptions", {}).get("keel_typed"))))
