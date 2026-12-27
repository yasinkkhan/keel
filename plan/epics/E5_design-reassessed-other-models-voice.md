# E5 - keel's design reassessed, then run on other AI models and by voice

**Status: PLANNING - 4 of 7 areas decomposed.** · **Created:** 2026-12-27 · **Last updated:** 2026-12-27

**Groups:** an assessment of keel's design (the gates, what context is kept and passed between sessions, what it costs in tokens) with the redesign and debt removal it decides; support for AI models other than Claude; and use by voice from a phone, with spoken notices sent back
**Parent:** project root
**Goals served:** G1, G2, G5 in the state; its workstreams also claim G3 (W100, at the project root)
and G4 (W112)
**Source:** the operator's ask of 2026-12-27, in conversation: assess whether keel's underlying
design still makes sense, make it more token efficient, support other AI models with Claude the
default, and allow use by voice from a phone with keel running elsewhere on the subscription
account; "some optimizing / removal of tech debt, then some new features". Investigated and
decomposed at W109.1, whose `progress/phases/W109.1/artifacts/investigation.md` holds the
measurements, the advisors' findings and the keep, adapt or drop mark of each part of the design.

---

## 1. What "done" means for this epic

Keel carries less into every session, by a measured amount, and the cost of each gate is known and
the gates decided on from it. The state tool is one cross-platform, structured program with the
behaviour its suites hold today. A phase can be run through keel in OpenAI's Codex CLI, and a fresh
verifier has said gate by gate whether a non-Claude model held to the process. The operator can
speak to keel from a phone and be asked and answered by voice, on Telegram and on WhatsApp, under
the rules of D6 and D7. The three areas that waited for a result are each decided.

Not part of done: the items section 2 leaves out.

## 2. Scope boundary

- **No keel project other than keel changes here.** A project in flight carries on across the
  rewrite with nothing re-entered (area 2's done-means).
- **The eight gates do not change in this epic until area 5 is decided** (D1, decided by the
  operator).
- **No AI tool beyond Codex CLI is supported until area 6 is decided** (D4, decided by the
  operator).
- **Claude's own phone app as a second way in is left out** (D11, decided by the operator).
- **Running keel on a server or in a cloud session** is not planned as work of its own: the bridge
  runs on the operator's computer, and the rewrite makes other hosts possible without planning one.
  Proposed by the planning session; the operator was told that nothing asked for needs more than
  their own computer left on.

## 3. Inventory - what exists that this must account for

**Measured 2026-12-27, by the state tool, `wc -c`, a script over keel's 48 session cost records, and
three fresh advisors** (the full figures are in `progress/phases/W109.1/artifacts/grounding.md` and
`investigation.md`):

- **Cost.** 48 recorded sessions of keel's own work, 984.35 US dollars at list price, 36% of it in
  helper sessions. 96.8% of all tokens are re-reads of context already held. A session that runs a
  whole phase has a median of 262 model responses. Over all 48 sessions the median peak context is
  364 thousand tokens, and 16 compacted.
- **What fills the context** (six whole-phase sessions, byte shares of the main conversation): skill
  bodies 15.9%, or 22.9% with those carried across a compaction; file reads 16.8%; state tool output
  6.3%; suite output 5.3%; other shell output 10.1%; text the harness injects 18.5%; the session's
  own writing 17.0%. The dispatcher skill's 97 KB body is the largest item in every session.
- **Keel's text on disk.** Eleven `SKILL.md` files, 295,445 bytes; twelve templates and one
  reference file, 84,283; twelve specs, 614,530; 31 phase prompts, 424,578; a median 47 KB of gate
  records per phase.
- **The state tool.** One PowerShell file, 644,749 bytes and 10,824 lines, which refuses anything
  but Windows PowerShell 5.1; about 0.68 s for its simplest call on this machine. Sixteen suites,
  about 1.85 MB. The skills and templates name it 129 times across 18 files.
- **Other AI tools.** Five tools read the same skill format keel uses: OpenAI's Codex CLI, Google's
  Antigravity CLI, xAI's Grok Build, opencode and Goose. Claude Code does not support non-Claude
  models. Nothing published measures how a non-Claude model holds to a gated procedure.
- **Voice.** The dashboard's runner already starts and answers Claude sessions on the subscription,
  on the local machine only. Telegram bots send and receive voice notes freely. WhatsApp's official
  route sends audio only within 24 hours of the person's last message. Speech recognition and speech
  output can both run locally.
- **Work already open in the project:** W100 (the skills sized to their readers; planned, holding
  eleven confirmed reports), W107 (its one open phase is the operator's dashboard trial), W94 (keel
  developed from a second machine) and W95 (the old records frozen and archived, which needs W94).
  All are the operator's. The operator was asked whether any area needs one of them first and named
  none (D10).

**Not enumerated:** what the other keel projects on this machine cost, since only keel's own
sessions were read; the frozen private records before 2026-12-01; any AI tool other than the five
named; token shares as opposed to byte shares; the cost of each gate, which area 1 measures.

## 4. Decomposition ledger

| Area | Status | Done means | Goals | Blocked by | Notes |
|---|---|---|---|---|---|
| What every session carries, cut down: skills split so a session loads only the part it needs, lighter specs and records, helpers started lean, the eleven confirmed reports W100 already holds, and each gate's cost measured | `W100` | Over three whole-phase sessions run after it ships, keel's own text entering the main conversation (skill bodies, loaded and carried across a compaction, plus state tool output, measured as `investigation.md` section 1 measured them) averages 268 KB a session or less, against the six-session baseline of 402 KB; a table of cost per gate exists for those three sessions; each of the eleven reports is resolved | G2, G3 | - | W100's node sits at the project root, where it was registered on 2026-12-03, not under E5: no verb moves a workstream. Its title is widened (D8). The threshold is the planning session's proposal; W100's planning may tighten it and may not loosen it without the operator |
| The state tool rewritten: one cross-platform program in modules, short output by default, the structured interface assessed first, the same behaviour the suites hold today, and no project in flight stranded | `W110` | Every command the tool has today gives the same result from the new tool on Windows, Linux and macOS, shown by the ported suites passing on all three; a project planned under the old tool carries on under the new one with nothing re-entered; the old tool is removed from the repo | G1, G5 | - | D2, D3. Its place after W100 is order, not need: its edits to the skills are confined to the lines that name commands |
| Other AI tools, first step: keel's skills made tool-neutral and OpenAI's Codex CLI supported to the by-hand depth | `W111` | In Codex CLI on Windows, one real phase of a scratch keel project is taken through all eight gates with keel's skills, helpers and hooks, and a fresh verifier's report states, gate by gate, whether the gate held | G2, G5 | W100, W110 | D4. It rewords the skills W100 restructures, and the commands they name are the ones W110 replaces |
| Voice: a bridge on the operator's computer, with Telegram and WhatsApp as destinations | `W112` | A voice note sent to a private bot starts or continues the right work in the right project through the dashboard's runner; when a session needs the operator a voice note with its question arrives and a spoken or typed reply answers it; a project with quarantine on sends only a notice naming it by its code and takes no spoken content in; no audio or text leaves the computer for a hosted speech service; a project the operator has not switched on sends nothing; an act that cannot be undone is announced by voice and approved only typed or at a screen; on WhatsApp the same holds inside its 24-hour window and a text notice is sent outside it | G1, G2, G4 | - | D5, D6, D7. The WhatsApp side needs a Meta business account and a phone number, which the operator sets up. Whether its closing trial and the dashboard trial (W107.2) become one phase is for its planning |
| The gates and the session shape reconsidered, from the first area's cost per gate | `NOT-DECOMPOSED` | set when it is decomposed, at W109.2 | G2, G3 | W100 | D1. Changing the gates touches design charter principle P2 (one pipeline) and every project in flight (P24) |
| More AI tools and deeper support: Google's Antigravity CLI, xAI's Grok Build, opencode and local models; sessions driven from the dashboard; another model as reviewer or verifier | `NOT-DECOMPOSED` | set when it is decomposed, at W109.2 | G5 | W111 | D4 |
| The rest of keel's PowerShell: the index script, the dashboard server and runner, the repo's hooks, commit check and suites | `NOT-DECOMPOSED` | set when it is decomposed, at W109.2 | G5 | W110 | Follows from D2; not asked of the operator as a question of its own |
| Claude's own phone app as a second way in: a front door for sessions started by Remote Control | `EXCLUDED` | - | - | - | Decided by the operator, Yasin Khan (p-3f0f), 2026-12-27: they chose the bridge alone where the bridge with this front door was offered beside it (D11) |

**Decomposed 4 of 7** (the excluded row is not counted). The next planning session, W109.2, decides
the three `NOT-DECOMPOSED` rows once W100 and W111 are delivered; `status` holds it until then.
This session stopped here because each of the three waits for a result that does not exist yet.

## 5. Workstream manifest

The order column is a copy of `keel-state.ps1 order`'s output as proposed on 2026-12-27; the state
is the authority. Each workstream's name below is its title in the state, word for word.

| Order | Workstream | Goals | Finishes independently? | Blocked by | Mostly which actor? |
|---|---|---|---|---|---|
| 2 | **W100** What every session carries, cut down: the skills sized to their readers with the rules for checks and controls weighed in, lighter records, lean helpers, and each gate's cost measured | G2, G3 | yes | - | agent |
| 3 | **W110** The state tool rewritten: cross-platform, in modules, short output, a structured interface assessed first | G1, G5 | yes | - | agent |
| 4 | **W111** Keel's skills made tool-neutral, and OpenAI's Codex CLI supported by hand | G2, G5 | no - needs the restructured skills and the new tool's commands | W100, W110 | agent |
| 5 | **W112** Keel by voice: a bridge on the operator's computer, to Telegram and WhatsApp | G1, G2, G4 | yes | - | agent, with the operator for the Meta setup and the closing trial |

Place 1 is W109, this epic's planning workstream. After W112 come W107 (the dashboard trial, which
gains a need on W112), W94 and W95 (D9).

## 6. Decisions

| ID | Date | Decision | Reasoning |
|---|---|---|---|
| **D1** | 2026-12-27 | Trim what every session carries first, measure each gate's cost, and decide on the gates only then. The eight gates stay until that decision. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, in their own words: "trim first, measure the gates, then decide on them". The trimming rests on measurements already taken; the case for cutting gates was measured neither way. Reshaping the gates now, and assessing only, were offered beside it. |
| **D2** | 2026-12-27 | The state tool is rewritten, cross-platform and properly structured, in place of staying on Windows or being made to run on PowerShell 7. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, in their own words, after asking which language would be best and what a rewrite buys: "I'm sold when you said structured interface, I think I want the re-write. In the most optimal, properly structured way." The structured interface they named had been put to them as a possibility not yet assessed, and they were told so again after this answer (D3). The planning session had recommended staying on Windows for now, since nothing asked for needs more, and said the rewrite competes with the trimming and does not by itself reduce token cost. |
| **D3** | 2026-12-27 | The rewrite is planned in Python with the standard library only, and assesses a structured interface before anything else. W110's planning confirms both against the machines keel is used on. | **Proposed by the planning session**; told to the operator on 2026-12-27, who raised no objection. No build step, read and written well by every model, proper test tooling; Node and Go were weighed beside it. The structured interface was named to the operator as unassessed: typed tool definitions are themselves loaded into every session, so they can add context as well as save it. |
| **D4** | 2026-12-27 | Other AI tools start with one, OpenAI's Codex CLI, to the by-hand depth, with keel's skills made tool-neutral and a verifier-checked run of a real phase. More tools and deeper support are decided from that result. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving option A put to them on this point ("proceed with recommendation"), with charter decision C6 shown beside the options. Whether a non-Claude model holds to the gates is the unknown everything else here rests on. All tools at once, driving from the dashboard, and another model as verifier only were offered beside it. |
| **D5** | 2026-12-27 | Voice is a bridge on the operator's computer with Telegram and WhatsApp as destinations, built in one workstream and trialled once. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving option A of two questions put to them on this point ("proceed with recommendation" to each): the bridge with Telegram first, then, with charter decision C6 shown, WhatsApp built in from the start. WhatsApp's official route sends audio only within 24 hours of the person's last message, which the questions said. |
| **D6** | 2026-12-27 | An act that cannot be undone is never approved by voice: it is announced by voice and approved typed or at a screen. | **Proposed by the planning session**, inside the question on the voice route, as a default the operator could overrule; they did not. A spoken approval can be mis-heard. |
| **D7** | 2026-12-27 | The bridge sends a session's actual question only for a project without quarantine. A project with quarantine on sends a bare notice naming it by its code and takes no spoken content in. Speech runs on the operator's computer only. Every project is off until switched on. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving option A put to them on this point ("proceed with recommendation"). Bare notices for every project, and full content for every project switched on, were offered beside it; the second would have amended design charter principles P23 and P26. |
| **D8** | 2026-12-27 | W100 is the trimming workstream. It keeps its number, its eleven reports and its place at the project root, and its title is widened. | **Proposed by the planning session**, following D1, whose option text said W100 folds into the trimming. Keeping the number keeps the eleven reports' recorded judgements, which name W100. |
| **D9** | 2026-12-27 | E5's four workstreams run first. The dashboard trial (W107.2) follows them and waits on W112, so the whole is trialled as one piece. W94 and W95 follow the trial. Amends the order chosen on 2026-12-08 (`record/W101/W101.1-triage.md`), which had W94 and W95 ahead of W100. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, in their own words, with the earlier order shown: "I don't want to wait for my dashboard trial, I'd rather have these features built first and then trial the entire solution as one cohesive piece." The place of W94 and W95 after the trial is the planning session's reading; the operator's words did not name them. |
| **D10** | 2026-12-27 | W111 needs W100 and W110. No other need is declared, on W94, W95 or the trial, or between the rest. | **Proposed by the planning session**; the operator was asked to name any dependency that had been missed and named none. The order among the rest is preference. |
| **D11** | 2026-12-27 | Claude's own phone app as a second way in is left out. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, choosing the bridge alone where the bridge with that front door was offered beside it. |
| **D12** | 2026-12-27 | Amends the done-means of W100 in the ledger. W100 is judged on the skill text a session takes in (skill bodies loaded, skill bodies carried across a compaction, and reads of the skills' own files), not on the 268 KB total. Each of the three sessions measured after it ships is compared with the baseline sessions of its own kind, compacted or not, and takes in half or less. The 268 KB total is reported beside it and is not the pass mark. The table of cost per gate and the eleven reports stand as written. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving option A put to them on this point at W100.0's plan gate ("proceed with recommendations"). Read one by one, the six baseline sessions run from 175 KB to 702 KB by whether they compacted, and two are under 268 KB already; the state tool's share, which W100 does not change, is 121 KB in the three recent sessions against a mean of 87 KB. Keeping 268 KB, and two thirds of the skill text alone, were offered beside it. Whether half is reachable is not measured until W100 maps the skills. |
| **D13** | 2026-12-27 | Amends D10. W100's last phase, the measurement after it ships, needs W110, whose first phases are the sessions it measures. | **Decided by the operator**, Yasin Khan (p-3f0f), 2026-12-27, approving the recommendation put to them on this point at W100.0's plan gate ("proceed with recommendations"), with D10 shown. W100's own sessions run before its last release. W111 needs both already, so nothing else waits longer; W100 stays open through W110. |

## 7. Open questions

- Which of ChatGPT, Gemini and Grok the operator already pays for. Asked on 2026-12-27 and not
  answered; W111's planning needs it for Codex CLI, and area 6 for the rest.
- Whether an always-on personal setup that drives Claude on a subscription is within Anthropic's
  terms. Their pages say such use draws on the subscriber's plan and forbid offering the sign-in to
  other people; none rules on this case in so many words. Told to the operator on 2026-12-27 as
  their judgement to make; W112's planning re-reads the pages.

## 8. Session log

| Date | Covered | Left open |
|---|---|---|
| 2026-12-27 | W109.1: the design assessed from 48 session cost records and six transcripts, each part marked keep, adapt or drop (`progress/phases/W109.1/artifacts/investigation.md`, section 6); other AI tools and voice routes read by advisors; seven questions put to the operator; four areas decomposed into W100, W110, W111 and W112, one excluded | Three areas wait for a result and are decided at W109.2: the gates, more AI tools, the rest of the PowerShell |

**Ledger amendments and delivery records**

- 2026-12-27: W109.1 delivered; its record is `progress/phases/W109.1/artifacts/delivery-record.md`.
- 2026-12-27, at W100.0: the ledger row for W100 is read with D12 (its done-means) and D13 (its last phase needs
  W110). The row itself is not rewritten.
