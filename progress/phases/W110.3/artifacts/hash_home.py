"""The script of W110.3-C4: one hash over every file of a folder, by its place and its bytes, to take before and after.

    python hash_home.py            %USERPROFILE%\\.keel, this machine's own state
    python hash_home.py <folder>   another folder, for the control: plant a file there and the hash must move

Prints the hash, the number of files and how many could not be read, and no name: a name there can be private. A file
that cannot be read counts by its place alone.
"""
import concurrent.futures
import hashlib
import os
import sys


def one(path):
    try:
        with open(path, "rb") as file:
            return path, hashlib.sha256(file.read()).hexdigest()
    except OSError:
        return path, "unreadable"


def main():
    folder = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.expanduser("~"), ".keel"))
    if os.name == "nt":  # the form of a path in which Windows allows more than 260 characters, and a file named 'nul'
        folder = "\\\\?\\" + folder
    found = [os.path.join(where, name) for where, _, names in os.walk(folder) for name in names]
    with concurrent.futures.ThreadPoolExecutor(32) as pool:
        held = list(pool.map(one, found))
    lines = sorted("%s:%s" % (path[len(folder):], digest) for path, digest in held)
    unread = sum(digest == "unreadable" for _, digest in held)
    print("%s %d file(s), %d unreadable"
          % (hashlib.sha256("\n".join(lines).encode("utf-8", "surrogatepass")).hexdigest(), len(lines), unread))
    return 0 if lines else 1


if __name__ == "__main__":
    sys.exit(main())
