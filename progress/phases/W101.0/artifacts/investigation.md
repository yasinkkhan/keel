# W101.0 investigation - what the plan for W101 needs

Measured 2026-12-07 (local), keel at `05d2eaf`.

## Facts settled

1. **Bringing the six other-machine issues into this store works, and nothing here holds them yet on
   `yasinkkhan/keel`.** The `adopt-signal` arm of the wrapper (lines 9132-9281, read) requires
   `-Project`, `-Phase`, `-Kind` and `-Issue`, takes the origin's id as an optional `-Id` and a short
   `-Title`; it reads the issue with `gh issue view` (a read), gives the record this machine's next
   id, stores the evidence as a reference to the issue, and refuses a second record for one issue,
   comparing repo and number (lines 9212-9216). A Python read of every store record's `issue` field
   for 39, 40, 41, 42, 43 and 48 finds one record each, S0035 to S0039 and S0044, every one PROMOTED
   with an `issueUrl` on `yasinkkhan/keel-records`: the old private repo's issues, not these. So
   adopting from `yasinkkhan/keel` passes the refusal. The highest id held is S0208 (208 files), so
   the first adoption takes S0209.
2. **The verbs a triage records with are as W97 used them.** `judge-signal` (line 9503 on): `-As`
   CONFIRMED or DEPRIORITISED, `-ReviewOn` required for DEPRIORITISED (95). `resolve-signal` (line
   9901 on): `-As` PROMOTED, REJECTED, UNREPRODUCIBLE or REFILED, `-Detail` required, `-Into
   S<nnnn>` required for REFILED (95) and refused with the other three (90). REFILED ("re-filed in
   new words as another open signal") fits #40 against #48 if the operator wants one record carried
   on; that is W101.1's verdict, not this phase's.
3. **The dashboard request is two signals from one project.** #40 (2026-12-03) and #48
   (2026-12-08T02:54:11Z) are both from project code `proj-1daabc06` on machine `m-d023b52b`; #48 is
   the fuller brief and asks for a workstream that investigates first, then four slices. Under the
   design charter's P25 a `gap` waits "for a second project or an argued exception", and the project
   charter's section 2 says "the default answer to a new thing is no". Neither is a Decision row the
   operator signed on this point; both are earlier rules that collide with the operator's stated
   wish, so W101.1 puts them to the operator as a tradeoff, not as a bar.
4. **The next workstream number is W102.** `tree` holds W101 as the highest; `plan/workstreams/`
   holds no W100 or W101 file because neither is planned yet, so a filename listing alone would
   wrongly say W100.
5. **Where the four unjudged defects sit by area** (from each record's detail, read in full):
   S0205 the plugins gate script, S0206 the commit gate's section 6, S0207 the verifier brief
   template (skill text), S0208 the wrapper under PowerShell 7; of the other-machine ones, #39 skill
   text ("Asking the human"), #41 and #43 the wrapper, #42 the test suites.

Positive control: for fact 1, the same Python read finds issue 44 held twice, S0040 on
`yasinkkhan/keel-records` and S0205 on `yasinkkhan/keel` - so the instrument does find records by
issue number and does tell the two repos apart; a broken read (wrong field name) would print NOT HELD
for all seven numbers, including 44. For fact 4, `tree` printed `W101 [workstream]`, and the listing
`ls plan/workstreams | sed -E 's/_.*//' | sort -V | tail -2` printed W98, W99: the control that a
filename count is the wrong instrument here.

## The shape question, as put to the operator (copied word for word)

> ### 🔶 How should W101, the triage of keel's open reports, be shaped?
>
> **This decides whether the dashboard is weighed in the same session as everything else, or on its
> own first.**
>
> What this is: keel has 19 open reports about itself on GitHub. Nine are already queued for the
> skill-text rewrite (W100, not yet planned). Four were filed here during the last two fix
> workstreams and have never been judged. Six came from your other machine's work copy of keel and
> are not in this machine's records yet: two are the dashboard (#40, the short first request of
> 3 December, and #48, the full brief written tonight from the copy's eleven releases), and four are
> small defects. The last triage, W97, judged all its reports in one session and turned the live ones
> into fix workstreams; two of its three have shipped. The dashboard runs into two earlier rules - the
> project charter's "the default answer to a new thing is no", and the rule that a feature request
> waits for a second project or an argued case - and the triage will put those to you as a tradeoff
> rather than treat them as a bar.
>
> Nothing in this answer is irreversible. What the triage later publishes (closing issues, comments)
> is shown to you command by command first.
>
> ✅ **A - one triage session, dashboard first.** W101.1 brings the six reports into this machine's
> records, re-checks all 19 against keel 0.99.0, and puts the dashboard to you first: the two earlier
> rules, its likely size (the brief itself proposes an investigation and then four builds), and which
> open defects, if any, should be fixed before it. Then the rest. Its last act registers the work you
> choose, the dashboard as its own planned work and the defects into fix work, in the order you pick.
>
> **B - two sessions, the dashboard alone first.** W101.1 judges and registers only the dashboard;
> W101.2 triages the other 17. You get the dashboard decision one session sooner, but "what should be
> fixed before it" would be answered before those defects are re-measured, from spot checks only.
>
> **C - plan the dashboard directly, triage the rest later.** No triage verdict on the dashboard: it
> is registered now as its own workstream and planned next; the other 17 wait for a later triage.
> Fastest to building, but it skips the comparison with existing defects you asked for.
>
> Why A: it keeps your priority (the dashboard is the first thing put to you) while the comparison
> you asked for rests on defects actually re-checked that day, and it is the shape that worked for
> W97.
>
> Reply in your own words - pick one, change one, or ask about any of them.

## The operator's answer

2026-12-07T22:12-05:00, Yasin Khan (p-3f0f), in their own words: "A, proceed with recommendation".
W101 is one triage phase, W101.1, with the dashboard put to the operator first (recorded as D1).
