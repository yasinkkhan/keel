# W104.5 - investigation

## 1. Facts the plan rests on

- **The name in the browser's profile.** Re-plan W108.1 measured that an address's fragment reaches
  the profile's history and that per-tab storage reaches its files. So a quarantine project's name must
  be in no address, no link the page follows and no storage key or value. The page's own requests go to
  the server with `cache: 'no-store'` and are no navigation; they will carry the code as well.
- **Redraws.** The fold state must live outside the drawn elements. A redraw also drops keyboard focus,
  so a fold heading that held it gets it back.
- **Listeners.** The suite's no-Start rows look at each element's own listeners and at every button and
  link; headings as native `<button>` elements answer click, Enter and Space without a key handler.
- **Style rules.** The page's content security policy allows no inline style element; setting
  `element.style.width` from the script is not covered by it.
- **The address of a restarted server.** The page reads the key from the fragment once, at load. A tab
  still open on the page, given the new address, only changes its fragment, so the page does not load
  again, the new key is not taken and stays visible in the address. Check C13 needs the coded address to
  work after a restart, so the key is taken on a fragment change too.

## 2. Questions resolved here (each logged)

- **What the code is made from.** SHA-256 over a fixed label, the project's name and its folder, first
  16 hex characters, as `q-<code>`. It needs no stored file, is the same at each start and changes only
  if the project's folder moves. Limit: someone who already guesses the name and the folder can confirm
  the guess. The user has said no one else views this history (D17).
- **A project whose quarantine setting cannot be read** (null) is named by its code too: the safe side.
- **What a folded heading counts.** Goals: its goals. A workstream: the phase lines under it. An epic:
  every epic, workstream and phase line under it. A heading with nothing under it has nothing to fold.
- **A project that turns quarantine on after its folds were stored:** its stored entry is removed when
  the page next draws it.

Positive control: `grep -o -F` over the five page and server files printed 0 for `localStorage`,
`addEventListener('key`, `aria-expanded`, `@container` and `reviewOn`, and 2 for `sessionStorage` and 2
for `waitingOn`, which are there; a broken search would have printed 0 for those two as well.
