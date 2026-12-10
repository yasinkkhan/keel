# W104.0 - investigation

What planning W104 needs settled beyond grounding: whether the state tool can report what needs the
operator and why each phase is or is not next as data (epic E4, D1 and D4), whether the server and a
free browser suite can be built from what this machine has (D8, D9), and the line-ending question the
epic left to this planning step (E4 section 7). Paths under the user folder are written from
`%USERPROFILE%`; other projects are not named.

One advisor was dispatched, bracketed with `dispatch-open` / `dispatch-close` as "advisor 1" (the
close printed nothing). Its notes are `%USERPROFILE%\.keel\projects\keel\phases\W104.0\scratch\advisor1-notes.md`,
on this machine only. The scratch probes `ground-probe.ps1` and `edge-probe.ps1` and the folder
`eolrepo\` are beside it.

## 1. The state tool's status, as data

Advisor 1 read the `status` arm of the wrapper and every function it calls. Its counts, re-taken here
before use (`grep -n -o -E -- '-Act\b' keel-state.ps1 | cut -d: -f1 | sort -u | wc -l` printed 55;
the comment lines among them are 146, 305 and 6551; `uniq -c` shows only line 4906 holding two):

- **52 code lines hold `-Act`, making 53 `Say` calls**, in **37 kinds** the advisor named (concluded,
  worktree, keel-version drift, merge problem with 19 sub-variants, order key dropped, patch rule
  missing, person listed by computer name, goals unclaimed, phases with no run order, next merge
  clash, next ambiguous, brief missing, phase need revised / abandoned / missing, escalated, overdue,
  chase, signals open, binding uncomparable / moved, dispatch unreadable / unclosed / list failed,
  workstream unplaced, phase orphaned, workstream need revised / abandoned / missing, unpushed
  reading, remote not pulled, remote behind, remote not checked, progress uncommitted unchecked,
  progress uncommitted, handoff stale, items received). The full per-site table is in the notes.
- **Nine functions hold `Say -Act` calls** (Write-BindStatusLine, Write-DispatchStatusLines,
  Write-OrderWarnings, Write-WsNeedLines, Write-UnpushedCommitsLine, Write-SpRemoteLines,
  Write-HandoffLine, Write-SpHandoffLines, Write-ItemLines), and the arm prints with `-Act` lines that
  four more build (Get-SpMergeProblems, Get-OrderDropLines, Get-SpPatchRuleLines,
  Get-WorktreeLine). Three calls use `-Act:$var` (handoff staleness).
- **The arm decides and prints in the same statements**, not compute-then-print: for example the
  unclaimed goals are counted at one line and printed at the next; `Write-OrderWarnings` computes the
  orphaned phases and prints them inside itself; `Write-BindStatusLine` keeps the binding comparison
  in a local and discards it after printing. **So a data form has to be captured where each `Say
  -Act` call is made**; there is no gathered result to serialise.
- **Why a phase is or is not next.** The hold tables are kept in variables the arm could reuse:
  `Get-HeldPhases` (phase needs, with each need's state), `Get-WsNeedHeld` (workstream needs),
  `Get-ReplanHolds` and `Get-ReplanLater` (re-plan holds), `Get-SpMergeProblems` (merge clashes),
  `Get-OrderWalk` (the order walk). Lossy today: the combined hold table stores workstream-need and
  re-plan entries as empty arrays, the walk's held / waiting / skipped flags are for the whole walk and
  not per phase, the phases left out as not this person's are dropped with no reason, and a phase
  behind a lower runnable one in its workstream carries no reason at all. A per-phase reason therefore
  needs one function built from the source tables, not from the combined one.
- **The network.** Only the unpushed reading and the three remote lines need it, through one `git
  ls-remote` (wrapper `Get-UnpushedReading`; re-taken: `grep -n ls-remote` finds the call at line
  4709 and no other code line). No `gh` call is reachable from `status`. The slow local readings are
  the verify binding (git and file digests), the dropped-order-key check (a `git log` of 100 commits)
  and the patch rule (`git check-attr`).
- **`list`** prints its rows through `Write-Output` with a format string, from `Read-KnownProject`:
  name, root, delivered and total phase counts for a one-person project, `[concluded]`, `[PATH
  MISSING]`; a shared project gets no counts. No flag gives it a data form (grounding: `list -Json`
  printed the table).
- **No computed JSON exists today** besides `resolve -Json`: `status -Json` prints the stored state
  before any decision (`ConvertTo-Json` appears at 13 lines, `grep -n -E` and the same with `-i`
  agreeing; 3 are comments and the 10 code sites are file writers, comparisons and request bodies).

What this means for the plan, stated as the facts it rests on: one release of `keel-workflow` must add
a data form of `status` that carries each actionable line with a kind and its ids, and a reason for
every unfinished phase; the text `status -Actionable` prints and the data form's lines can come from
the same call, so a suite can compare them; the remote reading can be left out of the data form and
taken only when asked, which is what epic D4's "at most once a minute and on a button" needs; and
`list` needs a data form for the menu.

## 2. Timings the page depends on

From grounding (`ground-out.txt`): `status -Json` took 0.90 to 1.18 s on the five one-person projects
and 4.33 s on keel (34 phases, shared); `status -Actionable` took 1.12 to 3.28 s on one-person
projects and 9.59 s on keel, the difference being the remote reading. A page checking every 2 s
cannot call the wrapper per check; it can compare write times (a one-person project's
`%USERPROFILE%\.keel\projects\<slug>\state.json`, a shared project's `progress\` tree) and call it on
change, which is epic D1. The data form planned above would cost about what `status` costs without
its remote reading; unmeasured until it exists.

## 3. The server and the suite

- A non-admin 5.1 process can serve on `http://127.0.0.1:<port>/` with `System.Net.HttpListener`, no
  URL reservation (grounding probe; `localhost` too).
- `msedge.exe` is installed (under `C:\Program Files (x86)\`). `edge-probe.ps1`: `--headless=new
  --remote-debugging-port=47833 --user-data-dir=<scratch>` served `/json/version` after 1.39 s
  (Edg/158.0.4370.61); `PUT /json/new` opened a new tab; `Runtime.evaluate` of `1+2` over
  `System.Net.WebSockets.ClientWebSocket` returned `{"id":1,"result":{"result":{"type":"number","value":3,...}}}`;
  15 processes held the scratch profile, and stopping each by id left 0. So the suite needs no
  library and no raw socket (epic D10's lessons), and drives a new tab rather than the first.
- Not measured: whether GitHub's `windows-latest` runner has Edge at that path. `CONTRIBUTING.md`
  "Writing a suite": a new suite must also pass there, under 5.1, with no keel state home. The phase
  that builds the suite measures it on a temporary branch run by `workflow_dispatch`, as W102.4 did.
- Wiring: each suite is run by its own section of `scripts/check-suite-docs.ps1`, whose help names
  "the thirteen suites"; a fourteenth suite changes that prose and the workflow's run.

## 4. Line endings of the page's script and style files

`git ls-files '*.js' '*.css' | wc -l` prints 0; `core.autocrlf` is `true` on this machine. In a
scratch repo holding this repo's `.gitattributes`, a `.js` and a `.css` written with CRLF were stored
with **0 CRLF pairs** in the index blob (`git cat-file -p :a.js | xxd -p | ... | grep -o 0d0a | wc
-l`), and so was a `.html` (pinned `lf`); the working `a.js` kept **2**, which shows the count sees
CRLF. So `* text=auto` already stores them LF; what a pin would change is the working copy's endings
and whether section 13 of the commit check reads them. Charter P13 climbs enforcement only on a cited
failure, and W103.1's plan review classed pinning them as an extension of a refusal with no cited
failure. Put to the operator below.

## 5. Adjacent work

- **S0218** (issue 52), filed at W103's close: the verb list never names `status -Json`. W104's first
  phase changes the same verb list for the data form; the operator's standing preference is to fold a
  related one-line defect into the workstream that touches it.
- **S0217** (issue 51) is about a planning template and touches nothing W104 builds: not folded.
- Open workstreams besides E4's: W94 (a second machine), W95 (old records, needs W94), W100 (skills
  sized to readers). None reads or builds what the page does, as W103.1 found and its Q6 answer
  settled; W104 declares no need on them.

Positive control: each absence above names the query that would have found the thing and its output.
No other `-Act` call form: `-Act\b` found one more line than `Say -Act`, a comment, and `\bAct\s*=`
found nothing. No other `ls-remote` code line: the same grep finds the one at 4709 and three lines
quoting it inside that function. No data form of `list`: `list -Json` printed the text table, while
`resolve -Json` in the same wrapper prints JSON. No tracked `.js`/`.css`: the same `git ls-files`
finds `ARCHITECTURE.html` for `*.html`. CRLF counting: the working-tree control printed 2 where the
blobs printed 0. A broken instrument prints nothing for its control as well, which none of these did.

## Questions put to the operator

### Q1 - a line-ending pin for `.js` and `.css` (put 2026-12-09T21:52)

> ## 🔶 Should the dashboard's .js and .css files get a fixed line-ending rule?
>
> **This decides whether the repo's commit checks also cover the dashboard's script and style files, or skip them as they skip any file type with no rule.**
>
> W104 will add keel's first JavaScript and CSS files, the dashboard page's script and its styles. The repo has a file (`.gitattributes`) that fixes which line endings each file type uses: PowerShell gets Windows endings, Markdown, JSON and HTML get Unix endings. JavaScript and CSS have no rule there, so the push-time check that compares each file's line endings with its rule skips them. The dashboard plan left this open because adding a rule widens what that check refuses, and keel's design charter (rule 13) only tightens enforcement after a real failure has happened. That rule is in the charter you approved as a whole; nobody decided it for this case.
>
> I measured what leaving them unruled actually costs, in a scratch repo with this repo's rules and this machine's git settings. A .js and a .css file written with Windows endings were stored in git with Unix endings anyway (0 Windows line breaks in what git stored). The copy on disk kept its 2 Windows line breaks, so the measurement can tell the two apart. So git already stores them with Unix endings. The only differences are the copy on your disk, which browsers don't care about, and whether the check looks at them.
>
> Nothing here is irreversible: a rule can be added or removed in any later commit.
>
> ✅ **A - Leave them unruled.** Git stores them with Unix endings anyway. No check changes, and the charter's rule against tightening without a failure is kept.
>
> **B - Give them a rule like HTML's (Unix endings).** One line each in `.gitattributes`. From then on the push check refuses a .js or .css file on disk whose endings disagree. It matches HTML, but it adds a refusal that no failure has called for yet.
>
> I recommend A. The measurement shows nothing goes wrong without the rule, and B would be the kind of tightening the charter asks us to wait on until something actually breaks.
>
> Reply however you like: pick one, ask about either, or suggest something else.

(As put in the conversation, "compares each file's line endings with its rule" read "against its
rule", the charter sentence stood on its own after "widens what that check refuses.", and the
closing line added that the answer would be folded in once the advisor's findings arrived; the
substance is the block above.)

**Answer** (given 2026-12-09T22:02:30-05:00 by Yasin Khan, p-3f0f): "A, proceed with
recommendation" - option A, `.js` and `.css` left without a pin.
