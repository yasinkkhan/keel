Read when a session is given an ask that `status` does not already name, before anything is registered.

## Step 0.4 — what SIZE of thing is this?

Four levels, and the answer changes which skill runs. **The test is never how big it feels — it is
what the ask actually contains.**

| The ask contains | Level | Route |
|---|---|---|
| No project folder exists yet for this | **project** | `keel-plan-project` |
| Independently deliverable areas that could ship on different days, in a different order | **epic** | `keel-plan-epic` |
| One coherent thing, however many sittings | **workstream** | `keel-plan-workstream` |
| One sitting's work inside an existing workstream | **phase** | `keel-run-phase` |
In a project that has placed its workstreams (`keel-state.ps1 order` prints them), a
workstream-level ask is registered first with `add-workstream`, which creates its planning phase
`W<n>.0`, and placed with `order`; then `keel-run-phase` is dispatched for `W<n>.0`, with
`keel-plan-workstream` as the procedure its gates follow. An epic-level ask is registered as a
planning workstream (`add-workstream -Kind planning`) under the epic, with its first phase, and
dispatched the same way with `keel-plan-epic` as the procedure. In a project with no order, the
routes in the table stand as written.


Two traps:

- **A twelve-phase workstream is fine.** Splitting it into epics because the number is large adds a
  rung that carries no information. An epic must contain pieces a reasonable person would *plan
  separately*.
- **"It's small" is not a level.** A one-line change is a phase in a workstream, with all eight
  gates. See Step 0.5 for how the artifacts shrink.

Planning an epic **spans sessions by design**. In a project that has placed its workstreams, each
session is a phase of the epic's planning workstream and `status` names the next one; in a project
with no order, a later session resumes from the ledger's first `NOT-DECOMPOSED` row rather than
starting over. Either way an epic decomposes and stops: it never runs a delivery phase.

## Step 0.5 — express or full workstream? (fresh starts only)

**Every change runs this pipeline, including one-line fixes.** Size decides *how much artifact*,
never *how many checks*. Ask once, at the start, and never again for this piece of work. **Never on
a resume** — that was decided already.

| | **Express** | **Full workstream** |
|---|---|---|
| When | one sitting, one repo or one errand, no phase boundaries | genuinely spans phases, or phases ship independently |
| Spec file | **none** — the tracker card or the stated intent is the spec | `plan/workstreams/W<n>_name.md` |
| Phase prompts | none — this session does the work | the next runnable phase's only, in `plan/prompts/`; the rest written at each delivery |
| Plan artifact | a paragraph in `plan.md` | a document |
| Gates | **the same eight** | the same eight |
| W number | still allocated | still allocated |
A planning workstream has no spec either. Everywhere a skill or template provides for an express
workstream's missing spec, a planning workstream takes the same route, with its epic document, where
it has one, read in the spec's place.


**Recommend, do not interrogate.** Say which you think it is in one line and let the human correct
you: *"This reads like one sitting in the wallet repo — express? (or a full workstream if you want
it phased.)"* Put it as a plain-text question carrying a recommendation, not an open question — the
form is in `SKILL.md`, under "Asking the human".

**Express setup** — a W number is still allocated, so one grep still indexes everything:

```
keel-state.ps1 add-workstream -Id W<n> -Title "<one line>" -Parent <E<n>|root> -Goals G<n>[,G<n>] -Express
keel-state.ps1 add-phase -Phase W<n>.1 -Scope "<the whole change>" -Actor <agent|self|external> -RunOrder 1 [-Repos <csv>] [-Due <yyyy-MM-dd>]
```
`-Express` keeps `add-workstream` from creating a planning phase `W<n>.0`: the express phase's own
plan gate carries the plan.


Then dispatch `keel-run-phase`. Skip Step 1's spec reading — there is no spec, and the card plus
your plan are the record.

**If express turns out to be wrong** — the work grows phases once you are into it — do not force
it. Stop, say so, and plan it properly. Discovering the shape was wrong is a normal outcome, and
much cheaper than an express phase quietly becoming four changes in one commit.
