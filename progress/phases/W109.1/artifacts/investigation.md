# W109.1 investigation

Taken 2026-12-27. Three fresh advisors answered one factual question each; their full answers and
scripts are in this machine's scratch folder,
`%USERPROFILE%\.keel\projects\keel\phases\W109.1\scratch\` (`out.txt` and `ctx_measure.py` for
advisor 1, `advisor-2-models.md`, `advisor-3-voice.md`). Each dispatch was bracketed. The closes
for advisors 1 and 3 printed nothing. The close for advisor 2 named one path, `investigation.md` in
this phase folder: this session wrote that file itself, before closing that bracket, and no helper
wrote it.

## 1. What fills a phase session's context (advisor 1, measured from transcripts)

Sample: six whole-phase sessions, three before 2026-12-20 (W96.0, W98.1, W104.3) and three from
2026-12-22 on (W108.1, W104.5, W105.1). Unit: bytes of content that entered the main conversation
over the session, 8,264,918 in all. Byte shares, not token shares.

| What entered the main conversation | Share |
|---|---|
| Skill bodies loaded by a skill call (52 loads) | 15.9% |
| Skill bodies carried across a compaction (10) | 7.0% |
| File reads, all kinds | 16.8% |
| Shell output: other than the state tool and the suites | 10.1% |
| Shell output: the state tool | 6.3% |
| Shell output: suites and the commit check | 5.3% |
| Injected by the harness (skill, tool and agent listings, instruction files, memory, hook hints, compaction summaries) | 18.5% |
| The session's own writing (file edits 9.3%, command text 4.1%, helper briefs 2.2%, prose 1.2%) | 17.0% |
| Messages from the operator and from helpers | 2.3% |
| Helper reports returned to the main session (23) | 0.3% |

In bytes, the rows keel's own text makes up: skill bodies loaded 1,313,040; skill bodies carried
across a compaction 576,599; state tool output 522,784, which is 473,994 from commands that ran the
state tool alone and 48,790 from commands that ran it together with a suite; suites and the commit
check alone 440,073. (Added after verify round 1, from the advisor's `out.txt`, so that a figure
the plan cites is in a committed file.)

Other findings from the same run:

- Every session starts at 64 to 71 thousand tokens of context before any work.
- The largest single item in every session is the dispatcher skill's body, 97 KB; one session
  loaded it three times, and a second skill body of 38 to 39 KB is in every session's ten largest.
- The state tool's output per call rose from about 1.6 KB in the three earlier sessions to about
  6.8 KB in the three later ones (three sessions against three; indicative only).
- Repeat reads of one file cost 4.7% of main bytes, most of it ranged reads of one large test file.
- Helpers: 23 helper transcripts held 7.8 MB between them and returned about 1 KB each. 30.6% of
  what entered a helper's context was injected by the harness (skill listing 8.1%, instruction
  files 5.7%, connector instructions 4.7%, tool listing 3.8%, memory 3.2%, agent listing 2.2%).

Not established by advisor 1: whether a skill body carried across a compaction enters the context
once or twice (if not at all, skill text is 15.9% and not 22.9%); the size of the model's private
reasoning, which the transcript does not store; token shares as opposed to byte shares.

Positive control: advisor 1's parser was checked against keel's own session summaries for all six
sessions and agreed exactly on three figures each (main responses, total responses, peak context:
for example 61 = 61, 109 = 109 and 363,680 = 363,680 for W104.5); a parser that dropped lines would
have printed a smaller response count. This session re-took one of its figures by another
instrument: `wc -c` of `keel-orchestrator/SKILL.md` gives 97,944 bytes, against the 97,154 to
97,466 the advisor read for the injected body.

## 2. What this session measured beside it (from grounding.md)

48 session records, list price 984.35 US dollars; 96.8% of all tokens are re-reads of context
already held; median 262 model responses in a session that runs a whole phase; median peak context
364 thousand tokens; 16 of 48 sessions compacted; helpers are 36% of the cost. Read together with
section 1: cost follows how large the context is and how many responses a phase takes, and keel's
own text (skills, state tool output, suites, instruction files, records it writes and re-reads) is
a large and reducible part of that context.

## 3. Other AI tools (advisor 2, read on the vendors' own pages on 2026-12-27)

Keel depends on six things in a harness: skills, fresh-context helpers, hooks, shell calls to the
state tool, a headless mode a server can drive, and installation from a git repository.

| Tool | Skills | Fresh helpers | Hooks that can refuse | Headless, resumable | Windows | Paid by |
|---|---|---|---|---|---|---|
| OpenAI Codex CLI (ChatGPT models) | yes, the same `SKILL.md` format | yes, parallel | yes | yes, with programmatic approvals | native | ChatGPT sign-in or API key |
| Google Antigravity CLI (successor to Gemini CLI) | yes | yes | yes | partly: no approvals when headless | native | Google sign-in or API key |
| xAI Grok Build | yes, and says it reads Claude Code skills, plugins and hooks as they are | yes | yes | partly: approvals and token counts not established | native | Grok sign-in or API key |
| opencode (open source, many providers, local models) | yes, reads `.claude/skills` too | yes | partly: by plugin code, no hook file | yes, by a local server | runs, WSL recommended | several sign-ins, API keys, local models |
| Goose (open source) | yes | partly | yes | partly | native | API keys, local models |

- Claude Code itself: Anthropic's page says it "doesn't support routing Claude Code to non-Claude
  models through any gateway"; a gateway also stops the subscription being used.
- Standards: the skill format (`SKILL.md` folders) is read by all five; hooks have no single
  standard but four of the five use a shape close to Claude Code's; helpers have no shared file
  format.
- Evidence on how well other models follow a long gated procedure: two benchmark papers show the
  effect of skills depends on the pairing of tool and model; nothing found measures adherence to
  gates. One vendor's own page says its tool "currently works best with Claude 4 models".
- Not established: which paid plans of each vendor include their tool; whether the state tool's
  PowerShell 5.1 commands run unchanged from each tool's hooks and shell; Grok Build's claim to read
  Claude Code plugins is the vendor's own and untested here.

## 4. Voice and reaching keel from a phone (advisor 3, read on 2026-12-27)

- **Remote Control** (in the subscription): the Claude phone app can start a new Claude Code
  session in a chosen folder on the operator's computer, see its output and answer its questions
  and approvals. The computer stays on with one command running.
- **Spoken replies**: voice calls with Claude Code are in public beta for the desktop app and cloud
  sessions; into a session on the operator's own computer from the phone: not established. Phone
  dictation exists on all plans; in the Code tab: not established.
- **Notifications**: push notifications fire when a session needs a decision or finishes, and a
  session can be asked to send one; no audio is documented.
- **Chat links**: an official two-way link exists for Telegram, Discord and iMessage (research
  preview); WhatsApp is not among them; voice notes over it are not documented.
- **Cloud sessions**: Linux, no local files, plugins only as the repository declares them; the
  state tool does not run there today (section 5).
- **WhatsApp, official business route**: can send a voice note (Ogg, Opus, mono) only within 24
  hours of the person's last message to it; outside that only approved templates, which cannot
  carry audio; needs a Meta business setup and a number; 1,000 service messages a month free.
- **WhatsApp, automating a personal account**: against WhatsApp's terms, with a ban risk.
- **Telegram bot**: free, voice notes both ways, no 24-hour window, no inbound port needed.
- **Speech**: speech to text and text to speech both run locally on a Windows computer without a
  graphics card (Whisper-family, Parakeet; Piper, Kokoro), or hosted for cents per hour of audio.
- **The subscription**: Anthropic's pages say `claude -p` and the Agent SDK draw on the subscriber's
  plan, give a token for scripts, and forbid offering that sign-in to other people inside a
  product. No page rules on an always-on personal server in so many words.

## 5. What this session measured about keel's own portability

- The state tool refuses PowerShell 7 before it reads anything, so it runs on Windows alone.
- It is one file of 644,749 bytes and 10,824 lines; the sixteen suites total about 1.85 MB.
- The dashboard runner already starts, resumes and answers Claude sessions on the subscription; its
  server listens on the local machine alone.
- The skills name subagents 29 times and Claude-only tool names 5 times across all skill and
  template files (`grep -o -iE`, case folded; a count of occurrences, not lines).

## 6. Each part of the design: keep, adapt or drop

Added 2026-12-27 after the plan review found the marks missing. The figures are the ones in
sections 1, 2 and 5 and in `grounding.md`; where a part has no figure of its own, the row says so.

| Part | Mark | What it costs, as measured | Reason |
|---|---|---|---|
| One writer of state that refuses by exit code | keep the design, adapt the program | 6.3% of main-conversation bytes; about 0.68 s for its simplest call and about 10.8 s for `status` on this machine | The rule that the file outranks the conversation is what lets a fresh session resume. The program is one 10,824-line file bound to Windows; the operator chose a rewrite (plan, D2) |
| The eight gates, the same for every phase | keep, and measure | Not measured per gate | Nothing measured says which gate pays least. The operator chose to measure first (plan, D1) |
| One fresh session per phase | keep, decide with the gates | Median 262 responses, median peak 364 thousand tokens, 16 of 48 sessions compacted | The cost follows context size times responses, and both come from running eight gates in one session; that is the same decision as the gates |
| Fresh helpers: plan reviewer, verifier, advisors | keep, adapt how they start | 36% of list-price cost; 30.6% of what enters a helper is injected listings and instructions; each returns about 1 KB | The independent read is the design's main check and its reports are already small. What a helper is started with is the reducible part |
| Skills | adapt | 15.9% of main bytes, up to 22.9% with bodies carried across a compaction; the dispatcher's 97 KB body is the largest item in every session and was loaded three times in one | The largest single reducible item. A session needs the part for its own stage, not the whole |
| Specs, phase prompts and gate records | adapt | Specs average 51 KB (12 specs, 614,530 bytes) and grow as delivery records are appended; prompts average 13.7 KB (31, 424,578 bytes); a phase writes a median 47 KB of artifacts; reads under `plan/` are 3.7% of main bytes and 3.8% of helper bytes | Each is read whole by the main session and again by each helper. The appended delivery records are the clearest candidate to become a pointer |
| Instruction files loaded in every session | adapt | 2.9% of main bytes and 5.7% of helper bytes; 30,163 bytes on disk | About a third is rules against Windows PowerShell and Git Bash hazards, which the rewrite may retire; which ones is not measured |
| Repo hooks: rule hints, plugins gate, session start | keep | Rule hints 1.4% of main bytes, session-start output 0.5%; the gate prints only when it refuses | Small, and each answers a failure on record. The hints' share may fall with the rewrite; not measured |
| Hand-offs | keep | 16 files, 21,811 bytes in all | Negligible cost, and they carry the one boundary the state cannot |
| Just-in-time phase prompts | keep | Counted under specs and prompts above | Written by the session that saw the previous phase deliver, which is why they are accurate |
| The dashboard and its runner | keep | Not part of a session's context | The runner is what a voice bridge would call |
| Signals and their triage | keep | Not measured in this phase | Outside the ask; nothing found against it |

Nothing is marked drop. No part was measured as paying nothing, and the two outright removals the
figures point at (a skill body loaded a second and third time, delivery records copied into specs)
are inside parts marked adapt.

## 7. Questions resolved without asking, and what is left for the operator

Resolved from evidence, logged with `open-question`: that skill text is a large share of context
(advisor 1); that Claude Code cannot be the route to other models (advisor 2, Anthropic's page);
that WhatsApp cannot deliver an unprompted audio alert after 24 hours of silence (advisor 3, Meta's
pages).

For the operator, because each is scope, cost or risk: how far the redesign may go (inside the
current gates, or reshaping them, which touches a recorded principle of the design charter);
whether the state tool is made to run beyond Windows; which other tools and to what depth; and
which voice route, given WhatsApp's limit.
