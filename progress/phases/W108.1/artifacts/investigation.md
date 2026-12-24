# W108.1 - investigation

## What the report changes for keel

Every item of the report's three lists is placed in the epic's new section 9, item by item. In short:
the read-only page gains a few items now; session history, page sessions and the unbuilt items gain
detail; the outside ticket pipeline, budgets, a pause control, plan comments and button-driven stages
stay left out (E4 section 2).

Two items are wider than any planned workstream: a plain session in any existing folder, and a new
project started from the home page. They are put to the operator at W107's planning. The first lets a
holder of the page's key start Claude anywhere on the machine, where today's plan stops at a
project's own folder.

## Question put to the operator, and the answer

Put on 2026-12-23: how much to build before the trial. A, the read-only page's gaps, then the trial;
B, everything that applies, then one trial; C, the trial at once. A was recommended. The cost of B
was stated in it: problems in the basic page would surface only after three more parts were built on
it, and the trial after each part goes. The answer was **B**.

## What follows from B

- E4 D7's real-use half is replaced; its release half stands.
- W104.4 is `planned` with no work done, so it is abandoned with the reason, not left waiting: W105
  and W106 need W104 delivered, and a trial that waited for W107 would hold them forever.
- The one trial is the last phase of W107, the last workstream. It carries what the four planned
  trials asked for.
- A browser setting that remembers folding would store a project's name in the browser's profile. For
  a quarantine project that sits badly with E4 D3, so its folding is kept in the page's memory alone.
  The plan reviewer measured, in headless Edge with a scratch profile, that per-tab storage reaches
  the disk too, and that the page's address leaves a project's name in the browser's history.

Positive control: the claim that the page lacks folding, resizing, Esc and a narrow layout rests on
`grep -nE` over `web/` printing nothing for them; the same command printed two lines each for
`data-stage` and `phase-link`. A wrong path would have printed an error and nothing for the control.
