# W110.3 investigation

Run on 2027-01-01 from a working copy of this repo at commit 961e336, on Windows 11 with Python 3.14, each in a scratch
state home under the temp folder with `KEEL_OUTWARD=block`.

## What was found

1. **Two writers can be released together from Python.** A small program imports the package, prints `READY`, waits for a
   line on its input and then runs the verb. Twenty rounds of two such programs, each filing one friction entry in one
   project: 20 rounds overlapped, every exit code 0, 40 entries in the file, 4 seconds.
2. **A verb takes 0.2 seconds** (the first call 1 second, while Python compiles the package), against a second or more for
   the PowerShell tool. The five ported suites should take minutes, not the better part of an hour.
3. **The package has six calls that leave the machine**, where the PowerShell tool had eight: outbound.py two, remote.py
   one, send_signal.py three. One posting function serves a new issue, a sighting's comment and a resolution's comment.
   Every start of a program goes through `proc.run`.
4. **Python 3.9 is offered on GitHub's three systems**, by the manifest `actions/setup-python` reads. The current releases
   are `actions/setup-python` v7.1.0 and `actions/checkout` v7.0.1.
5. **Code that will not work on Linux or macOS, by reading.** `binding.py` and `binding_write.py` test whether a path lies
   inside a folder by adding a backslash to the folder's name. Where the separator is a slash no path is ever inside: the
   quarantine folder would be read, and a file the act log names would be reported as covered by no repo. A tree's folder
   stored relative to the project is written with backslashes, which another system would not read back.
6. **Names that differ only in letter case.** The package folds case when it lists files, as Windows does. On Linux two
   such files are two files and would be read as one. The stored form has to stay readable by the PowerShell tool, which
   cannot hold both names, so this is a limit to state and not a fault to repair here.
7. **The old suites' rows**, by running a copy of each with its recording function made to print the name, and by reading the
   names from the source. Both give 27, 51, 67, 46 and 7. `-Shared` of the first adds 4 names, and `-AgainstHead` is a mode
   of its own with 6 scored names and one reported.

Positive control: for finding 3, a copy of the package with one more `run(gh, ...)` planted in remote.py gives 7 where the
package gives 6; a second search, for every use of `subprocess`, `os.system`, `os.popen`, `os.exec`, `os.spawn` and
`startfile`, finds `proc.py` alone. For finding 1, the count of overlaps is taken from the start and end times of each
pair, so two writers run one after the other count as none.

No advisor was sent: each question was answered by one command here. What only Linux or macOS can answer is measured on
GitHub's machines during the implement step.
