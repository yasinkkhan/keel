# Shell and measurement rules

These rules cover every command a session runs here, in Git Bash or PowerShell, and every figure it
quotes. Each is a way a command returned a wrong answer without raising. A rule marked **Hook** is also
added to the session's context by `scripts/keel-rule-hints.ps1`, by the function named, when a Bash
command holds the pattern (the heredoc rule also on a PowerShell command); that hook never refuses. For
a rule marked **Check**, `scripts/check-suite-docs.ps1` refuses the mistake at commit or push.

## Exit codes

- `grep` exits 2 on a malformed pattern, having printed nothing, which a capture reads as zero; an exit
  code outside the range a command returns means it never ran.
- A pipeline's exit code is the last stage's, so `$?` after a pipe into `tail` reports `tail`; read
  `${PIPESTATUS[0]}`, or redirect to a file and read the command's own code. Example: a script printed
  `3 problem(s)` and the next line read `EXIT=0`. **Hook:** `Test-PipeStatus`, on `$?` read after a pipeline.
- A file is not evidence that a command ran: delete a redirect target first, and read the exit code
  before the file. 127 is command not found. Example: a timing command that did not exist killed the
  line, and a leftover file from an earlier run was read as the live answer.

## Searching

- `git diff` reports a rename as the new name alone; pass `--no-renames` where the old path matters.
- This shell's `grep` aborts with exit 134, printing nothing, on `-i` with `-F`, so a captured count
  reads as zero; drop one of the two flags (fold case yourself, or use `-iE`), and read the exit code.
  Example: a sweep for four phrases returned zero for all four, and its positive control read zero too.
  **Hook:** `Test-ShellRules`, on `grep` with `-i` and `-F`.
- In a basic regular expression `\d` is a literal `d`; use `-E` with `[0-9]`, or `-F` with the literal,
  and keep a control known to match. Example: a sweep for an id pattern searched for the letters `Cd`
  and reported that the pattern occurred nowhere.
- `-i` with two or more `-e` patterns aborts the same way, exit 134 and nothing printed; use one
  `-iE 'a|b'` alternation instead.
- In this shell's GNU `sed`, a basic regular expression reads `\|` as alternation, which can match the
  empty string, so `s/\|/X/` matches at the start of every line. A literal pipe is `|` or `[|]`, and the
  two characters `\|` are `[\][|]`. Example: on `a|b`, `s/\|/X/p` prints `Xa|b` and `s/[|]/X/p` prints
  `aXb`; `s/[\][|]/X/p` prints nothing on `a|b` and `aXb` on `a\|b`.
- `git grep -c` prints nothing when nothing matches, where `grep -c` prints 0; assert its exit code (1
  absent, 0 present) or count with `git grep -o ... | wc -l`.
- A search for the text a code path prints finds only the test rows that assert that text; a row that
  provokes the path and asserts only its exit code is invisible to it. To find every row that reaches
  a path, search for what provokes it as well (the input that triggers it, the switch a fake reads).
  Example: a spec stated that no suite row reached a failed issue close, from a search for the warning
  the close prints, and one row reached it through a fake that refused a marked input, asserting only
  exit 0.
- Documents here are hard-wrapped, so a phrase can span two lines and `grep` misses it; flatten the
  newlines (`tr '\n' ' '`) and put ` +` between the words, or search one word and read the context.
  Example: a two-word phrase split across a line ending returned zero, and the absence it supported was
  false. **Hook:** `Test-ShellRules`, on a `grep` whose pattern holds a space.
- `grep -P` does not work in this shell: it exits 2, naming unibyte and UTF-8 locales.
- Markdown emphasis inside a phrase splits it as a line ending does, and flattening does not help; read
  the section, or search single words.
- Strip line-prefix markers (`>`, `#`, `*`, `-`, the pipe and leading space) before flattening, and run
  a control proving the stripped search still finds a sentence known to be there. Example: a quotation
  from a multi-line code comment read as absent after flattening, because the comment markers stood
  inside the phrase.
- A regex dot matches one byte in this shell, and a dash or arrow glyph is three; match the ASCII words
  around a glyph instead of standing a dot in for it.
- An unescaped `$` in an extended regex is an end-of-line anchor, so `'$Name'` never matches; escape it
  as `'\$Name'`. Example: a sweep for a variable name returned a clean zero, while the escaped pattern
  found both uses.
- Inside a bracket a backslash is literal, so `[^\n]` excludes the backslash and the letter `n`, not a
  newline; `grep` already reads one line at a time, so write `.*`. Example: a count of callers passing a
  flag after a verb missed every line with an `n` between the two, and read zero.
- An underscore is a word character, so `\b` does not match between a letter and an underscore, and
  `\bW[0-9]+\b` finds no id written into a file name such as `W4_name.md`. Example: a control's output
  was stated before it ran, on the opposite assumption, and the run printed a different set of ids.
- This repository's history starts at its import commit, `ac343d1`, so `git log -S`, `git blame` and
  any first appearance date everything older to that commit; the earlier history is in the private
  records repository, not here. Example: a line written two months before the import read as added by
  it, and a defect report was judged partly fixed on that date.

## Counting and quoting

- Beside a stated count, give the list it counts, so a wrong count is visible to a reader.
- Quote a command's output from the output and whole: never through `head` or `tail`, and never from
  the one line that mattered, because a quotation of some of the lines a command printed reads as all
  of them. Example: three failed verify rounds in one piece of work were published evidence quoting one
  of three lines, three of twenty, two of three, and five of ten.
- Treat a zero from a hand-written parser as unproven until a second instrument of another kind agrees;
  one instrument's blind spot reads as a clean zero.
  Example: a count of a state file's notes came back zero twice; a plain search for the key found them.
- `grep -c` counts matching lines, not occurrences; count occurrences with `grep -o ... | wc -l`.
  Example: a line holding a word twice gave a line count one lower than the occurrence count.
  **Hook:** `Test-ShellRules`, on `grep -c`.
- A search without `-i` misses capitalised forms; state every count with the command and flags that
  produced it. Example: a prompt stated a count taken without regard to case and did not say so, and a
  verifier running the pattern as written got a smaller number. **Hook:** `Test-ShellRules`, on a count
  from a `grep` without `-i`.
- Count files with `cut -d: -f1 | sort -u | wc -l`, lines with `-c`, occurrences with `-o | wc -l`;
  compute each, never read one off a listing.
- An extraction that returns no rows from a file known to hold them is an instrument failure until a
  control says otherwise. Example: a pattern for an id one character too long matched nothing, and both
  sides of a comparison came back empty.
- Build the two sides of a set comparison with different instruments; from one instrument it only
  agrees with itself.
- When a measurement pairs a rendered value with a source value, take both from one anchor (a line
  number, an offset, the same substring); a wildcard filter over a file is not an anchor. Example: a
  rendered line was reported beside a count from a different line of the same file that happened to
  match.
- Anchor a block-scoped count on an indentation you measured, and ask what a nested block adds before
  loosening the pattern.
- A line range quoted as the extent of a block (a function, a switch arm, a section) is measured from
  that block's own first and last lines, never run up to the next match a search found; the lines
  between can belong to other code. Example: a published evidence line ended a range at the next arm
  a grep had found, and 8 of the 41 matches it counted lay past the arm's closing brace, in a listing
  that only reads the field.
- A block count ending at the next block or the end of the file absorbs whatever follows the last
  block; never use the last block as the control.
- A document that states a count of itself changes the count by being written; re-run a
  self-referential count against the final file, and say which run it came from. Example: a record
  claiming a character occurred nowhere in it held that character in the sentence making the claim.
- The population a count is taken over can grow while the work runs, from another session or from the
  work itself; name the run and the population with every count. Example: a count in a changelog was
  true of a frozen snapshot and false of the live folder one round later.
- Store frozen evidence where the sweep it defends does not walk, or it joins the population it was
  frozen to describe.
- Re-take every quoted quantity after the final edit, from its source, rather than reasoning about which
  edits could have moved it; where a figure describes the file it sits in, prefer deleting it. Example:
  two character counts in a comment were each two short, taken between the first and second edits of
  one repair.
- Where a count is taken over tracked files, name the git operation that will move it, not the commit:
  `git add -N` at a patch step moves it too. Example: a record's count of tracked files went up by one
  before any commit, because the patch step staged the record itself.

## Line endings

- Check line endings by terminators: under `crlf` every LF follows a CR and no CR stands alone; under
  `lf` there is no CR. Never compare CRLF pairs with lines, since a file may end without a newline.
- A commit-time check cannot see a change of line endings alone, because `git add` normalises the blob
  and nothing is staged; only the push-time check over every tracked file sees it.
- Edit a `.ps1` with the Edit tool, not `sed -i`, which rewrites a CRLF file's line endings whole-file
  in this shell. Example: a one-line comment fix with `sed -i` converted two scripts to LF, thousands of
  lines each. **Check:** section 13.
- Any writer, the Edit tool, `sed -i` or a wrapper verb, can change a file's line endings whole-file;
  count bytes after every write and repair against the pin. Example: a three-line insert came back with
  the whole file converted, and git mentioned it once in a status line. **Check:** section 13 refuses a
  terminator that disagrees with the file's `git check-attr eol` pin, in the staged files at commit and
  in every tracked file at push.
- To repair a CRLF-pinned file that went LF, run `sed -i 's/$/\r/'`, then confirm the CRLF pair count
  equals the line count with no lone CR.
- The wrapper's handoff verb writes CRLF into an LF-pinned folder; repair the file before the index
  rebuild, since a repair after it stales the index. **Check:** section 13.
- The wrapper's JSON writer keeps the line endings the file already had, so a CRLF count on a project's
  `keel.json` describes the file it found, not the verb.
- The index generator writes LF only, so a CRLF pair in a project's `reference/INDEX.md` means it has
  not been rebuilt since; rebuild it.
- A working-tree file whose line endings disagree with its pin is not what git holds; never compare it
  byte for byte with `git show HEAD:` output.
- To repair an LF-pinned file, run `sed -i 's/\r$//' <file>`, then count CRLF pairs as bytes:
  `xxd -p <file> | tr -d '\n' | grep -o '0d0a' | wc -l`.
- Give `xxd` one file per call; a second file argument is its output file and is overwritten. Example:
  a line-ending check given two files overwrote the second, a spec, with a hex dump of the first, at
  exit 0.
- Do not count carriage returns with `grep -c $'\r'`, which can return the line count; count bytes.
- Git Bash translates line endings as `sed` reads, so a `\r$` anchor never matches: an anchored
  `sed -i` exits 0, skips its edit and still converts the file. Never anchor `sed` on `\r`. Example: an
  insert into a CRLF JSON file never landed, and the file came back LF.

## Writing files and commands

- Command substitution, `$(cat <file>)`, drops the file's trailing newline, and every blank line before
  it, so a text passed that way can be shorter than the file.
- Git's bundled `tar` reads `C:` in a path as a remote host; call the Windows `tar` by its full path.
- A heredoc mangles content holding backslashes, `$(...)` or apostrophes, silently or with a parse
  error, whatever the language or file type; write such content with the Write tool. Example: a heredoc
  ate one backslash of a regex in a test harness, and two runs then compared an escaping that had never
  been applied. **Hook:** `Test-HeredocSpecial`, on a Bash or PowerShell command.
- A new headless Edge profile is not empty: Edge copies this machine's real browsing history into it,
  so never print or copy rows from a profile's files; search for a planted marker or print a count, and
  delete the profile afterwards. Put this in the brief of any subagent that drives a browser. Example:
  a verifier's probe printed rows of real history; a fresh profile was then counted at 755 web
  addresses, and at 4 when started with the dashboard suite's flags, `--disable-sync` among them.

- List the keys of a file under `%USERPROFILE%\.claude`, never its values: some hold live tokens, and a
  printed value stays in the session's transcript. Example: a listing of the open-session files' values
  printed Claude Code's local peer tokens into the session.

## Commits and pushes

- A killed push proves nothing: the local `origin/<branch>` ref is a cache. Settle it with
  `git ls-remote origin refs/heads/<branch>`.
- A commit message is a subject line, a blank line, then the body; without the blank line git makes the
  whole first paragraph the subject and reports success. Example: a commit shipped with a subject
  several hundred characters long, caught only because its output was read.
- Read a commit's output before pushing it; a pushed message cannot be corrected by a later commit.
