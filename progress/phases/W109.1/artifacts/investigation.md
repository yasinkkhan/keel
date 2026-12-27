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

## 6. Questions resolved without asking, and what is left for the operator

Resolved from evidence, logged with `open-question`: that skill text is a large share of context
(advisor 1); that Claude Code cannot be the route to other models (advisor 2, Anthropic's page);
that WhatsApp cannot deliver an unprompted audio alert after 24 hours of silence (advisor 3, Meta's
pages).

For the operator, because each is scope, cost or risk: how far the redesign may go (inside the
current gates, or reshaping them, which touches a recorded principle of the design charter);
whether the state tool is made to run beyond Windows; which other tools and to what depth; and
which voice route, given WhatsApp's limit.
