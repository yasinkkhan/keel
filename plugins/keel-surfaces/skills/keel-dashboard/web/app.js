// keel dashboard page. Plain JavaScript, no library.
//
// Every text from a project (titles, scopes, the lines the state tool prints, prompts and plans) and
// from a session is put on the page with textContent or a text node, never parsed as HTML; a
// message's formatting is built as elements (markdown). The arrows are SVG elements made with
// createElementNS. Every listener is attached to the one element it serves, never delegated from a
// container.
//
// The page starts Claude Code sessions and talks with them, through the server. Whether an item may
// start is the server's answer (startOf), shown and never worked out here, and a start names the item:
// the server writes the message. A session with no phase, and one for a new project, is sent what the
// operator typed in its box. A session is stopped, ended or answered only by a press or a
// reply in its panel; closing the panel or the page's tab ends nothing. A session that stopped with its
// server says what it was doing, and whether it may be reopened is the server's answer too.
//
// The order of the projects and which are archived are kept by the server, which works both out: the page
// asks for one project to be moved beside another, archived or restored, and shows it at once.
//
// An address names a project by the 'ref' the server gives it: its name, or a code where its
// quarantine is on or could not be read, because the browser keeps every address it opens. What
// the page itself keeps in the browser is the key (for the tab), whether the menu is shown, the
// side panel's width, the colour scheme, and which headings are folded in each project whose ref is its name. The
// folds of any other project are held by this page alone and go when it closes. An address names a
// session by its id, and by that alone where the session is for a new project. Nothing a session said, nothing
// typed to one or to start one and no image pasted for one is in an
// address or kept in the browser: it goes when the page closes. What was said comes from the server
// each time, which reads that of a stopped session from Claude Code's own transcript.
//
// What past sessions did and cost comes from the server's session records: ids, times, counts and
// money. They hold no text of a conversation. A gate's verdict is always the
// state tool's; a session's card shows one only where that session's command recorded it.
//
// keel-dashboard static marker: kdstatic-5e1f0c2a. The server sends this file with no-cache and
// never puts this string in an API response; the dashboard suite looks for it in the browser's
// cache as the control for its no-store check.
'use strict';

(function () {
  var KEY_NAME = 'keel-dashboard-key';
  var MENU_NAME = 'keel-dashboard-menu';
  var WIDTH_NAME = 'keel-dashboard-panel-width';
  var FOLDS_NAME = 'keel-dashboard-folds:';
  var SCHEME_NAME = 'keel-dashboard-scheme';

  // ---- the colour scheme, set before anything is drawn. Each is a rule of app.css; with none chosen the
  // page takes the light or the dark one, as the browser says this computer is set.
  var SCHEMES = [['light', 'Light'], ['paper', 'Paper'], ['dark', 'Dark'], ['midnight', 'Midnight'], ['forest', 'Forest']];
  var computerDark = window.matchMedia('(prefers-color-scheme: dark)');
  var scheme = readKept(SCHEME_NAME);
  if (!SCHEMES.some(function (s) { return s[0] === scheme; })) { scheme = ''; }
  function showScheme() { document.documentElement.setAttribute('data-scheme', scheme || (computerDark.matches ? 'dark' : 'light')); }
  showScheme();
  computerDark.addEventListener('change', showScheme);

  var PANEL_MIN = 360;
  var PANEL_MAX_SHARE = 0.8;
  var SVG_NS = 'http://www.w3.org/2000/svg';
  var GATES = ['ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record'];
  var FINISHED = { delivered: true, abandoned: true, 'handed-over': true };
  var REASON_LABEL = {
    'concluded': 'the project is concluded',
    'another-person': "another person's",
    'no-run-order': 'no run order',
    'waiting': 'waiting',
    'phase-need': 'needs',
    'workstream-need': 'its workstream needs',
    'replan-hold': 'held by re-plan',
    'merge-clash': 'clashes after a merge:',
    'unplaced': 'not in the order',
    'tie': 'tied with',
    'lower-first': 'after',
    'unexplained': 'not named next',
    'unowned': "nobody's, so not named next",
    'not-next': 'not what is next; next is',
    'no-item': 'not in the last report',
    'finished': 'finished',
    'no-folder': "the project's folder is missing",
    'not-read': 'the project is not read yet',
    'no-person': 'this machine is registered as no one here'
  };

  // The state tool's commands that move a phase; a session that ran one on a phase worked on it.
  var MOVING = ['record-verdict', 'set-stage', 'new-iteration', 'set-waiting', 'clear-waiting', 'hand-over', 'lift-cap'];
  // How far the time in the report may stand from the command's own for them to be one recording.
  var VERDICT_BEFORE = 2000;
  var VERDICT_AFTER = 600000;

  // ---- the key and the route, both in the fragment
  function parseFragment(hash) {
    var out = {};
    String(hash || '').replace(/^#/, '').split('&').forEach(function (pair) {
      if (!pair) { return; }
      var i = pair.indexOf('=');
      var k = i < 0 ? pair : pair.substring(0, i);
      var v = i < 0 ? '' : pair.substring(i + 1);
      try { out[k] = decodeURIComponent(v); } catch (e) { out[k] = v; }
    });
    return out;
  }

  function fragmentOf(route) {
    var parts = [];
    if (route.p) { parts.push('p=' + encodeURIComponent(route.p)); }
    if (route.s) { parts.push('s=' + encodeURIComponent(route.s)); }
    else if (route.p && route.ph) { parts.push('ph=' + encodeURIComponent(route.ph)); }
    return parts.length ? '#' + parts.join('&') : '';
  }

  // Puts a route in the address in place of the one there, adding no history entry.
  function replaceRoute(route) {
    window.history.replaceState(null, '', window.location.pathname + fragmentOf(route));
  }

  // Takes a key out of the address, at load and whenever the address changes: a server that was
  // restarted prints a new key, and its address opened in this tab changes the fragment alone.
  var key = '';
  function takeKey() {
    var f = parseFragment(window.location.hash);
    if (!/^[0-9a-f]{64}$/.test(f.k || '')) { return false; }
    key = f.k;
    try { window.sessionStorage.setItem(KEY_NAME, key); } catch (e) { /* storage off: the key lives in this page only */ }
    replaceRoute({ p: f.p, ph: f.ph, s: f.s });
    return true;
  }
  if (!takeKey()) {
    try { key = window.sessionStorage.getItem(KEY_NAME) || ''; } catch (e) { key = ''; }
  }

  // ---- what the browser keeps about the view
  function readKept(name) {
    try { return window.localStorage.getItem(name); } catch (e) { return null; }
  }

  function keep(name, value) {
    try { window.localStorage.setItem(name, value); } catch (e) { /* storage off: the choice lasts as long as the page */ }
  }

  // Which headings of a project the user folded or unfolded, by heading key; a heading not in it is
  // as the page first draws it: the tree, Goals in it and each workstream's sessions folded, the
  // rest open.
  var folds = Object.create(null);

  function foldsOf(name, ref) {
    if (!folds[name]) {
      var kept = null;
      if (ref === name) { try { kept = JSON.parse(readKept(FOLDS_NAME + name) || 'null'); } catch (e) { kept = null; } }
      folds[name] = (kept && typeof kept === 'object') ? kept : {};
    }
    return folds[name];
  }

  function isFolded(choices, foldKey) {
    if (typeof choices[foldKey] === 'boolean') { return choices[foldKey]; }
    return foldKey === 'goals' || foldKey === 'tree' || foldKey.indexOf('sessions:') === 0;
  }

  // A project whose quarantine is on leaves no entry holding its name, one kept from before it was
  // turned on included. Removed only where there is one, since removing is itself written down.
  function forgetQuarantined(projects) {
    projects.forEach(function (p) {
      if (p.quarantine && readKept(FOLDS_NAME + p.name) !== null) {
        try { window.localStorage.removeItem(FOLDS_NAME + p.name); } catch (e) { /* storage off */ }
      }
    });
  }

  function currentRoute() {
    var f = parseFragment(window.location.hash);
    return { p: f.p || '', ph: f.s ? '' : (f.ph || ''), s: f.s || '' };
  }

  var menu = document.getElementById('menu');
  var home = document.getElementById('home');
  var project = document.getElementById('project');
  var panel = document.getElementById('panel');
  var statusLine = document.getElementById('status');
  var refreshButton = document.getElementById('refresh');
  var panelClose = document.getElementById('panel-close');
  var panelEdge = document.getElementById('panel-edge');
  var layout = document.getElementById('layout');
  var menuToggle = document.getElementById('menu-toggle');

  var homeList = document.createElement('ul');
  homeList.id = 'home-list';
  home.appendChild(homeList);
  var needsHead = document.getElementById('needs-head');

  function el(tag, cls, text) {
    var e = document.createElement(tag);
    if (cls) { e.className = cls; }
    if (text !== undefined && text !== null) { e.textContent = String(text); }
    return e;
  }

  function clear(node) {
    while (node.firstChild) { node.removeChild(node.firstChild); }
  }

  function timeText(iso) {
    if (!iso) { return 'not yet'; }
    var d = new Date(iso);
    if (isNaN(d.getTime())) { return String(iso); }
    return d.toLocaleTimeString();
  }

  function setStatus(text, bad) {
    statusLine.textContent = text;
    statusLine.className = bad ? 'bad' : '';
  }

  // Ids compared as people read them: W2.10 after W2.9.
  function natCmp(a, b) {
    var ra = String(a).match(/\d+|\D+/g) || [];
    var rb = String(b).match(/\d+|\D+/g) || [];
    for (var i = 0; i < Math.min(ra.length, rb.length); i++) {
      var x = ra[i]; var y = rb[i];
      if (/^\d/.test(x) && /^\d/.test(y)) {
        if (Number(x) !== Number(y)) { return Number(x) - Number(y); }
      } else if (x !== y) {
        return x < y ? -1 : 1;
      }
    }
    return ra.length - rb.length;
  }

  // The short name of a phase: its scope up to the first ':', ';' or ' - ', at most 60 characters.
  function shortName(scope) {
    var s = String(scope || '');
    var cut = s.length;
    [':', ';', ' - '].forEach(function (sep) {
      var i = s.indexOf(sep);
      if (i > 0 && i < cut) { cut = i; }
    });
    s = s.substring(0, cut).trim();
    if (s.length > 60) { s = s.substring(0, 57) + '...'; }
    return s;
  }

  function phaseLink(ref, phaseId) {
    var a = el('a', 'phase-link', phaseId);
    a.href = fragmentOf({ p: ref, ph: phaseId });
    return a;
  }

  // ---- the menu
  // The line that says what became of a move, the projects, and the archived ones in a part of their own that
  // is folded until it is opened. The three stay; their lists are drawn again when something in them changed.
  var menuNote = el('p', 'menu-note');
  menuNote.setAttribute('role', 'status');
  var menuList = el('ul', 'projects');
  var archivedPart = el('details');
  archivedPart.id = 'archived';
  var archivedHead = el('summary');
  var archivedList = el('ul', 'projects');
  archivedPart.appendChild(archivedHead);
  archivedPart.appendChild(archivedList);
  archivedPart.hidden = true;
  [menuNote, menuList, archivedPart].forEach(function (n) { menu.appendChild(n); });

  function sayMenu(text, bad) {
    menuNote.textContent = text;
    menuNote.classList.toggle('bad', !!bad);
  }

  var menuSig = '';
  function renderMenu(projects) {
    // The lists stay as they are under a drag, which draws them when it ends.
    if (moving) { return; }
    var sig = JSON.stringify(projects.map(function (p) {
      return [p.name, p.ref, p.archived, p.concluded, p.rootExists, p.quarantine, p.reading, p.count + waitingIn(p).length, p.title, p.updated, p.localReadAt, p.remoteReadAt, p.error];
    }));
    if (sig === menuSig) { return; }
    menuSig = sig;
    var active = document.activeElement;
    var kept = active && menu.contains(active) ? active.getAttribute('data-keep') : '';
    clear(menuList);
    clear(archivedList);
    projects.forEach(function (p) { (p.archived ? archivedList : menuList).appendChild(menuEntry(p)); });
    archivedPart.hidden = !archivedList.firstChild;
    archivedHead.textContent = 'Archived (' + archivedList.children.length + ')';
    if (!kept) { return; }
    var again = menu.querySelector('[data-keep="' + CSS.escape(kept) + '"]');
    if (again) { again.focus({ preventScroll: true }); }
    // One that went into the folded part cannot take the focus; the part's heading does.
    if (again && document.activeElement !== again && !archivedPart.hidden) { archivedHead.focus({ preventScroll: true }); }
  }

  function menuEntry(p) {
    var li = el('li', 'project');
    li.setAttribute('data-project', p.name);
    li.setAttribute('data-ref', p.ref);
    li.setAttribute('data-archived', p.archived ? '1' : '0');
    li.setAttribute('data-open', p.concluded ? 'concluded' : 'open');
    li.setAttribute('data-missing', p.rootExists ? '0' : '1');
    li.setAttribute('data-quarantine', p.quarantine ? '1' : '0');
    var needing = p.count + waitingIn(p).length;
    li.setAttribute('data-count', String(needing));
    li.setAttribute('data-updated', p.updated || '');
    li.setAttribute('data-local-read', p.localReadAt || '');
    li.setAttribute('data-remote-read', p.remoteReadAt || '');

    li.appendChild(gripOf(p, li));
    var head = el('a', 'name', p.name);
    head.href = fragmentOf({ p: p.ref });
    head.setAttribute('data-keep', 'name:' + p.name);
    li.appendChild(head);
    var count = el('span', 'count', needing);
    count.title = 'entries that need you';
    li.appendChild(count);
    if (p.title) { li.appendChild(el('div', 'title', p.title)); }

    var marks = el('div', 'marks');
    marks.appendChild(el('span', p.concluded ? 'mark-concluded' : 'mark-open', p.concluded ? 'concluded' : 'open'));
    if (!p.rootExists) { marks.appendChild(el('span', 'mark-missing', '[PATH MISSING]')); }
    if (p.quarantine) { marks.appendChild(el('span', 'badge-quarantine', 'quarantine')); }
    if (p.reading) { marks.appendChild(el('span', 'mark-reading', 'reading')); }
    li.appendChild(marks);

    if (p.rootExists) {
      li.appendChild(el('div', 'read-times', 'read ' + timeText(p.localReadAt) + ', remote ' + timeText(p.remoteReadAt)));
    }
    if (p.error) { li.appendChild(el('div', 'error', p.error)); }
    var put = button('menu-act', p.archived ? 'Restore' : 'Archive', function () { archiveProject(p.ref, !p.archived); });
    put.setAttribute('aria-label', (p.archived ? 'Restore ' : 'Archive ') + p.name);
    put.title = p.archived ? 'puts it back among the projects' : 'moves it to the end of this list, on this page alone; nothing in the project changes';
    put.setAttribute('data-keep', 'archive:' + p.name);
    li.appendChild(put);
    return li;
  }

  // ---- the order of the projects, and the archive
  // The changes sent one after another. An overview asked for before the last of them was answered shows
  // what stood before it, and is not used: 'seq' moves when one is sent and when it is answered.
  var changes = { seq: 0, open: 0, last: Promise.resolve() };

  function sendChange(body) {
    changes.seq++;
    changes.open++;
    changes.last = changes.last.then(function () { return postJson('/api/projects', body); }).then(function (a) {
      changes.seq++;
      changes.open--;
      if (a.status !== 200) { sayMenu('It was not changed: ' + a.error, true); }
      if (!changes.open) { poll(); }
    });
    renderMenu(overview.projects);
    renderHome(overview.projects);
  }

  function projectAt(ref) {
    var at = -1;
    overview.projects.forEach(function (p, i) { if (p.ref === ref) { at = i; } });
    return at;
  }

  // Moves a project before or after another of its own part of the menu.
  function moveProject(ref, side, by) {
    var moved = overview.projects.splice(projectAt(ref), 1)[0];
    overview.projects.splice(projectAt(by) + (side === 'after' ? 1 : 0), 0, moved);
    var part = overview.projects.filter(function (p) { return !!p.archived === !!moved.archived; });
    sayMenu(moved.name + ' is now ' + (part.indexOf(moved) + 1) + ' of ' + part.length + '.');
    var body = { move: ref };
    body[side] = by;
    sendChange(body);
  }

  function archiveProject(ref, on) {
    var at = projectAt(ref);
    if (at < 0) { return; }
    overview.projects[at].archived = on;
    sayMenu(overview.projects[at].name + (on ? ' is archived. It stays on the home list while something in it needs you.' : ' is back among the projects.'));
    sendChange(on ? { archive: ref } : { restore: ref });
  }

  // The grip of a project: dragged, or moved one place by the Up and Down keys. While it is dragged a line shows
  // where it would land, and nothing else moves until it is let go. 'moving' is the drag under way.
  var moving = null;
  function gripOf(p, li) {
    var grip = button('grip', '\u2807\u2807', function () {});
    grip.setAttribute('aria-label', 'Move ' + p.name + ': drag it, or press Up or Down');
    grip.title = 'drag to move it, or press Up or Down';
    grip.setAttribute('data-keep', 'grip:' + p.name);
    grip.addEventListener('keydown', function (e) {
      if ((e.key !== 'ArrowUp' && e.key !== 'ArrowDown') || moving) { return; }
      e.preventDefault();
      var by = e.key === 'ArrowUp' ? li.previousElementSibling : li.nextElementSibling;
      if (by) { moveProject(p.ref, e.key === 'ArrowUp' ? 'before' : 'after', by.getAttribute('data-ref')); }
    });
    grip.addEventListener('pointerdown', function (e) {
      if (e.button !== 0 || moving) { return; }
      moving = { li: li, ref: p.ref, land: null, side: '' };
      li.setAttribute('data-dragged', '1');
      grip.setPointerCapture(e.pointerId);
    });
    grip.addEventListener('pointermove', function (e) { if (moving && moving.li === li) { showLanding(e.clientY); } });
    grip.addEventListener('pointerup', function () { endMove(true); });
    grip.addEventListener('pointercancel', function () { endMove(false); });
    grip.addEventListener('lostpointercapture', function () { endMove(false); });
    return grip;
  }

  function showLanding(y) {
    var rows = Array.prototype.slice.call(moving.li.parentNode.children);
    var at = 0;
    while (at < rows.length) {
      var r = rows[at].getBoundingClientRect();
      if (y < r.top + r.height / 2) { break; }
      at++;
    }
    var own = rows.indexOf(moving.li);
    if (moving.land) { moving.land.removeAttribute('data-land'); }
    // Beside itself it stays where it is.
    moving.land = at === own || at === own + 1 ? null : rows[Math.min(at, rows.length - 1)];
    moving.side = at < rows.length ? 'before' : 'after';
    if (moving.land) { moving.land.setAttribute('data-land', moving.side); }
    if (y < document.getElementById('top').offsetHeight + 30) { window.scrollBy(0, -12); } else if (y > window.innerHeight - 40) { window.scrollBy(0, 12); }
  }

  function endMove(done) {
    if (!moving) { return; }
    var was = moving;
    moving = null;
    was.li.removeAttribute('data-dragged');
    if (was.land) { was.land.removeAttribute('data-land'); }
    if (done && was.land && projectAt(was.ref) >= 0 && projectAt(was.land.getAttribute('data-ref')) >= 0) { moveProject(was.ref, was.side, was.land.getAttribute('data-ref')); }
    else { renderMenu(overview.projects); }
  }

  // ---- the home list
  function entryItem(projectName, e) {
    var li = el('li', 'entry');
    li.setAttribute('data-project', projectName);
    li.setAttribute('data-kind', e.kind);
    li.setAttribute('data-remote', e.remote ? '1' : '0');
    li.appendChild(el('span', 'lines', (e.lines || []).join('\n')));
    if (e.remote) { li.appendChild(el('span', 'read-at', 'read at ' + timeText(e.readAt))); }
    return li;
  }

  // The sessions of this dashboard that wait for the operator in one project.
  function waitingIn(p) {
    return ((overview && overview.pageSessions) || []).filter(function (s) { return s.ref === p.ref && WAITS[s.status]; });
  }

  // How a line names a session: by its item, or by what it is for where it has none.
  function sessionTitle(s) { return s.item || (s.kind === 'new' ? 'New project' : 'Session with no phase'); }
  function sessionWords(s) { return s.item ? 'the session on ' + s.item : (s.kind === 'new' ? 'the session for a new project' : 'the session with no phase'); }

  function waitingLine(projectName, s) {
    var line = entryItem(projectName, { kind: 'page-session', lines: [sessionWords(s) + ' ' + STATUS_TEXT[s.status]], remote: false });
    line.classList.add('human');
    line.setAttribute('data-session', s.id);
    line.setAttribute('data-status', s.status);
    var open = sessionLink(s, 'Open session');
    open.setAttribute('data-keep', 'waiting:' + s.id);
    line.appendChild(open);
    return line;
  }

  function homeGroup(id, name) {
    var group = el('li', 'group');
    group.id = id;
    group.appendChild(el('h3', 'group-name', name));
    return group;
  }

  // Drawn again only when something in it changed, so that a warning or the focus in it stays.
  var homeSig = '';
  function renderHome(projects) {
    var making = ((overview && overview.pageSessions) || []).filter(function (s) { return s.kind === 'new' && WAITS[s.status]; });
    showNewProject();
    // With no project there is nothing here that could need anyone.
    needsHead.hidden = homeList.hidden = noProject() && !making.length;
    var sig = JSON.stringify([making, projects.map(function (p) { return [p.name, p.ref, p.archived, p.entries, p.human, waitingIn(p)]; })]);
    if (sig === homeSig) { return; }
    homeSig = sig;
    var active = document.activeElement;
    var kept = active && homeList.contains(active) ? active.getAttribute('data-keep') : '';
    clear(homeList);
    var shown = 0;
    if (making.length) {
      var made = homeGroup('waiting-new', 'New project');
      var lines = el('ul', 'entries');
      making.forEach(function (s) { lines.appendChild(waitingLine('', s)); shown++; });
      made.appendChild(lines);
      homeList.appendChild(made);
    }
    projects.forEach(function (p) {
      var entries = p.entries || [];
      var human = p.human || [];
      var waiting = waitingIn(p);
      if (entries.length === 0 && human.length === 0 && waiting.length === 0) { return; }
      var group = homeGroup('group-' + encodeURIComponent(p.name), p.name);
      group.setAttribute('data-project', p.name);
      if (p.archived) { group.firstChild.appendChild(el('span', 'mark-archived', 'archived')); }
      var items = el('ul', 'entries');
      waiting.forEach(function (s) {
        items.appendChild(waitingLine(p.name, s));
        shown++;
      });
      entries.forEach(function (e) {
        items.appendChild(entryItem(p.name, e));
        shown++;
      });
      human.forEach(function (h) {
        var li = entryItem(p.name, { kind: 'human-gate', lines: [h.id + ' is at the human gate - ' + h.wsTitle + ': ' + h.scope], remote: false });
        li.classList.add('human');
        li.setAttribute('data-phase', h.id);
        li.appendChild(actBox('home', p.ref, h.id));
        items.appendChild(li);
        shown++;
      });
      group.appendChild(items);
      homeList.appendChild(group);
    });
    if (shown === 0) {
      homeList.appendChild(el('li', 'nothing', 'Nothing needs you.'));
    }
    drawControls();
    var again = kept && homeList.querySelector('[data-keep="' + CSS.escape(kept) + '"]');
    if (again) { again.focus({ preventScroll: true }); }
  }

  // ---- the project view
  var projectData = null;
  var projectSig = '';
  // The session records of one project, as last read, and the mark they were read at.
  var sessions = { name: '', mark: '', doc: null };
  // What the reader of the page did to the view of one project; it lasts through every redraw.
  // 'moved' is whether the list was scrolled by hand; until then each redraw places it again.
  var view = null;
  function freshView(name) {
    return { name: name, moved: false, listTop: 0, chosen: null, open: Object.create(null) };
  }
  var panelFor = '';
  var panelToken = 0;

  function indexBy(list, field) {
    var out = {};
    (list || []).forEach(function (x) { out[x[field]] = x; });
    return out;
  }

  function isRootParent(parent) { return !parent || parent === 'root'; }

  function nodeSort(a, b) {
    var ao = typeof a.order === 'number'; var bo = typeof b.order === 'number';
    if (ao && bo && a.order !== b.order) { return a.order - b.order; }
    if (ao !== bo) { return ao ? -1 : 1; }
    return natCmp(a.id, b.id);
  }

  function phaseSort(a, b) {
    var ar = typeof a.runOrder === 'number' && a.runOrder >= 0 ? a.runOrder : Infinity;
    var br = typeof b.runOrder === 'number' && b.runOrder >= 0 ? b.runOrder : Infinity;
    if (ar !== br) { return ar < br ? -1 : 1; }
    return natCmp(a.id, b.id);
  }

  function reasonText(r) {
    var ids = (r.ids || []).filter(Boolean);
    // A workstream need names the workstream first, then what it needs.
    if (r.kind === 'workstream-need' && ids.length > 1) {
      return 'its workstream ' + ids[0] + ' needs ' + ids.slice(1).join(', ');
    }
    var label = REASON_LABEL[r.kind] || r.kind;
    return ids.length ? label + ' ' + ids.join(', ') : label;
  }

  // The view's derived tables: who is who, which phases are unfinished and why, who is next where.
  function viewModel(data) {
    var m = data.model || { goals: [], nodes: [], phases: [], unfinished: [], people: [], others: [], unowned: [] };
    var v = { m: m, shared: !!data.shared };
    v.people = indexBy(m.people, 'id');
    v.me = m.me || null;
    v.name = data.name;
    v.ref = data.ref;
    v.folds = foldsOf(data.name, data.ref);
    v.phaseById = indexBy(m.phases, 'id');
    v.unfinished = indexBy(m.unfinished, 'id');
    v.nodes = indexBy(m.nodes, 'id');
    v.phasesOf = {};
    (m.phases || []).forEach(function (ph) { (v.phasesOf[ph.ws] = v.phasesOf[ph.ws] || []).push(ph); });
    Object.keys(v.phasesOf).forEach(function (ws) { v.phasesOf[ws].sort(phaseSort); });
    v.children = {};
    (m.nodes || []).forEach(function (n) {
      var parent = isRootParent(n.parent) ? '' : n.parent;
      (v.children[parent] = v.children[parent] || []).push(n);
    });
    Object.keys(v.children).forEach(function (k) { v.children[k].sort(nodeSort); });
    v.yourNext = (m.next && m.next.id) ? m.next.id : '';
    v.nextOf = {};
    (m.others || []).forEach(function (o) {
      (o.ids || []).forEach(function (id) { (v.nextOf[id] = v.nextOf[id] || []).push(o); });
    });
    v.unplaced = {};
    (m.unfinished || []).forEach(function (u) {
      (u.reasons || []).forEach(function (r) { if (r.kind === 'unplaced') { v.unplaced[u.id] = true; } });
    });
    v.workstreams = [];
    (function walk(parent) {
      (v.children[parent] || []).forEach(function (n) {
        if (n.role === 'workstream') { v.workstreams.push(n); }
        walk(n.id);
      });
    }(''));
    return v;
  }

  function personText(v, id) {
    var p = v.people[id];
    var name = (p && p.name) ? p.name : id;
    return (v.me && v.me.id === id) ? name + ' (you)' : name;
  }

  // The marks go in 'box'; the attributes on 'node', the line itself.
  function addNextMarks(v, node, box, id) {
    if (v.yourNext && v.yourNext === id) {
      node.setAttribute('data-your-next', '1');
      box.appendChild(el('span', 'mark-next', (v.shared && v.me) ? 'your next' : 'next'));
    }
    var theirs = v.nextOf[id] || [];
    if (theirs.length) {
      node.setAttribute('data-next-of', theirs.map(function (o) { return o.person; }).join(' '));
      theirs.forEach(function (o) { box.appendChild(el('span', 'mark-next-of', 'next for ' + (o.name || o.person))); });
    }
  }

  function progressOf(stage) {
    if (stage === 'delivered' || stage === 'handed-over') { return 'done'; }
    if (!stage || stage === 'planned' || stage === 'abandoned') { return 'none'; }
    return 'under-way';
  }

  // A heading that folds the list under it: a button holding the heading's own parts, which says while
  // folded how many of what it counts it hides. The list stays in the page. Folding draws nothing
  // again, so the button keeps the focus.
  function foldButton(v, foldKey, parts, list, count) {
    var button = el('button', 'fold');
    button.type = 'button';
    button.setAttribute('data-head', foldKey);
    parts.forEach(function (part) { button.appendChild(part); });
    var hiddenCount = el('span', 'fold-count');
    button.appendChild(hiddenCount);
    function show() {
      var folded = isFolded(v.folds, foldKey);
      button.setAttribute('aria-expanded', folded ? 'false' : 'true');
      hiddenCount.textContent = folded ? count + ' hidden' : '';
      list.hidden = folded;
    }
    button.addEventListener('click', function () {
      v.folds[foldKey] = !isFolded(v.folds, foldKey);
      if (v.ref === v.name) { keep(FOLDS_NAME + v.name, JSON.stringify(v.folds)); }
      show();
    });
    show();
    return button;
  }

  // The epics, workstreams and phase lines below a node. A workstream's line of sessions is not counted.
  function countUnder(v, n) {
    var count = 0;
    if (n.role === 'workstream') {
      count += (v.phasesOf[n.id] || []).filter(function (ph) { return !v.unplaced[ph.id]; }).length;
    }
    (v.children[n.id] || []).forEach(function (c) { count += 1 + countUnder(v, c); });
    return count;
  }

  // Brings a node's heading into view, unfolding it and each heading above it that hides it.
  function revealNode(id) {
    var whole = project.querySelector('#tree-head > button.fold[aria-expanded="false"]');
    if (whole) { whole.click(); }
    var item = project.querySelector('#plan li.node[data-node="' + CSS.escape(id) + '"]');
    if (!item) { return; }
    for (var at = item; at; at = at.parentElement ? at.parentElement.closest('li.node') : null) {
      var fold = at.querySelector(':scope > .node-head > button.fold[aria-expanded="false"]');
      if (fold) { fold.click(); }
    }
    var heading = item.querySelector(':scope > .node-head [data-head]');
    heading.scrollIntoView({ block: 'center' });
    heading.focus({ preventScroll: true });
  }

  // A link from an id to its place: a phase's is its address, which opens the side panel; a
  // workstream's or an epic's moves to its heading and leaves the address alone.
  function placeLink(v, id) {
    if (v.phaseById[id]) { return phaseLink(v.ref, id); }
    if (!v.nodes[id]) { return document.createTextNode(id); }
    var a = el('a', 'node-link', id);
    a.href = fragmentOf({ p: v.ref });
    a.addEventListener('click', function (e) {
      if (e.ctrlKey || e.metaKey || e.shiftKey || e.altKey) { return; }
      e.preventDefault();
      revealNode(id);
    });
    return a;
  }

  // A line of text with each of the given ids in it a link.
  function addLinked(v, node, text, ids) {
    var at = 0;
    String(text).replace(/[A-Za-z0-9]+(?:\.[A-Za-z0-9]+)*/g, function (word, offset) {
      if (ids.indexOf(word) < 0) { return word; }
      node.appendChild(document.createTextNode(text.substring(at, offset)));
      node.appendChild(placeLink(v, word));
      at = offset + word.length;
      return word;
    });
    node.appendChild(document.createTextNode(text.substring(at)));
  }

  // ---- the sessions
  function addInto(sum, part) {
    sum.cost += Number(part.cost) || 0;
    sum.responses += part.responses || 0;
    (part.unpriced || []).forEach(function (u) { sum.unpriced[u.model] = (sum.unpriced[u.model] || 0) + u.responses; });
    return sum;
  }

  function emptySum() { return { cost: 0, responses: 0, unpriced: {} }; }

  // Tables over the records: what each phase cost, which sessions worked on it, and the last
  // recording of each gate. 'read' is false until the server has read the sessions once.
  function sessionTables(v) {
    var doc = sessions.name === v.name ? sessions.doc : null;
    var t = { read: !!doc, doc: doc, records: (doc && doc.records) || [], costOf: {}, workedOn: {}, named: {}, lastGate: {}, own: emptySum(), other: emptySum(), total: emptySum() };
    t.records.forEach(function (r) {
      addInto(t.total, r.total);
      addInto(addInto(t.own, r.project.main), r.project.subagents);
      (r.phases || []).forEach(function (share) {
        var sum = v.phaseById[share.id] ? (t.costOf[share.id] = t.costOf[share.id] || emptySum()) : t.other;
        addInto(addInto(sum, share.main), share.subagents);
      });
      r.touched = [];
      (r.commands || []).forEach(function (c) {
        t.named[c.id] = true;
        if (MOVING.indexOf(c.verb) < 0) { return; }
        if (r.touched.indexOf(c.id) < 0) {
          r.touched.push(c.id);
          (t.workedOn[c.id] = t.workedOn[c.id] || []).push(r);
          if (v.phaseById[c.id]) { t.costOf[c.id] = t.costOf[c.id] || emptySum(); }
        }
        if (c.verb === 'record-verdict') {
          var gateKey = c.id + ' ' + c.gate;
          if (!t.lastGate[gateKey] || c.at >= t.lastGate[gateKey].at) { t.lastGate[gateKey] = c; }
        }
      });
    });
    return t;
  }

  // The verdict the report holds for a gate, when this command is the one that recorded it: the last
  // recording of the gate in any record, at the time the report gives. '' otherwise.
  function verdictOf(v, c) {
    var ph = v.phaseById[c.id];
    if (!ph || v.t.lastGate[c.id + ' ' + c.gate] !== c) { return ''; }
    var apart = Date.parse((ph.verdictAt && ph.verdictAt[c.gate]) || '') - Date.parse(c.at);
    if (!(apart >= -VERDICT_BEFORE && apart <= VERDICT_AFTER)) { return ''; }
    return (ph.verdicts && ph.verdicts[c.gate]) || '';
  }

  function numberText(n) { return Number(n || 0).toLocaleString('en-US'); }

  function moneyText(cost) {
    if (cost > 0 && cost < 0.005) { return 'under $0.01'; }
    return '$' + cost.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  }

  function countText(n, one) { return numberText(n) + ' ' + one + (n === 1 ? '' : 's'); }

  // A sum as text: its money, and the responses that have no rate, by model.
  function sumText(sum) {
    var models = Object.keys(sum.unpriced).sort();
    var without = models.reduce(function (n, m) { return n + sum.unpriced[m]; }, 0);
    var said = models.map(function (m) { return countText(sum.unpriced[m], 'response') + ' of ' + m; }).join(', ');
    if (without && without === sum.responses) { return 'not priced: ' + said; }
    return moneyText(sum.cost) + (without ? ' and ' + said + ' not priced' : '');
  }

  // Rounded far below a cent, so that adding many shares does not leave a tail of digits.
  function exact(cost) { return String(Math.round(cost * 1e9) / 1e9); }

  function costSpan(sum) {
    var span = el('span', 'cost', sumText(sum));
    span.setAttribute('data-cost', exact(sum.cost));
    return span;
  }

  // The cost of one phase. A phase no session here worked on has none that is known, never zero.
  function phaseCost(v, ph) {
    if (v.t.costOf[ph.id]) { return costSpan(v.t.costOf[ph.id]); }
    var span = el('span', 'cost none', v.t.read ? 'cost not known' : 'cost not read yet');
    if (v.t.read) { span.title = 'no session here worked on this phase'; }
    return span;
  }

  function dayOf(iso) {
    var d = new Date(iso);
    if (isNaN(d.getTime())) { return ''; }
    return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2);
  }

  function dayText(day, short) {
    var p = day.split('-').map(Number);
    var d = new Date(p[0], p[1] - 1, p[2]);
    return d.toLocaleDateString('en-GB', short ? { day: 'numeric', month: 'short' } : { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
  }

  function clockText(iso) { return new Date(iso).toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' }); }

  function whenText(r) {
    var minutes = Math.round((Date.parse(r.end) - Date.parse(r.start)) / 60000);
    var hours = Math.floor(minutes / 60);
    var long = minutes < 1 ? 'under a minute' : (hours ? hours + ' h ' : '') + (minutes % 60) + ' min';
    var over = dayOf(r.end) !== dayOf(r.start);
    var text = clockText(r.start) + ' to ' + (over ? dayText(dayOf(r.end), true) + ' ' : '') + clockText(r.end) + ', ' + long;
    if (r.days.length > 1) { text += ', on ' + r.days.length + ' days: ' + r.days.map(function (d) { return dayText(d, true); }).join(', '); }
    return text;
  }

  function markSpan(kind, text, phaseId) {
    var m = el('span', 'mark', text);
    m.setAttribute('data-mark', kind);
    if (phaseId) { m.setAttribute('data-of', phaseId); }
    return m;
  }

  var SENT = {
    'DONE': ['sent', 'sent something out'],
    'N/A': ['sent-nothing', 'nothing to send out'],
    'DEFERRED': ['sent-held', 'sending held back'],
    '': ['sent-unknown', 'enact step recorded']
  };

  // One phase a session worked on: its link, a dot for each gate the session recorded, and marks.
  function touchedRow(v, r, id) {
    var row = el('div', 'touched');
    row.setAttribute('data-phase', id);
    row.appendChild(placeLink(v, id));
    var ph = v.phaseById[id];
    if (ph) { row.appendChild(el('span', 'short', shortName(ph.scope))); }
    var last = {};
    r.commands.forEach(function (c) { if (c.verb === 'record-verdict' && c.id === id) { last[c.gate] = c; } });
    var dots = el('span', 'dots');
    GATES.forEach(function (g) {
      if (!last[g]) { return; }
      var verdict = verdictOf(v, last[g]);
      var dot = el('span', 'dot', '\u25CF');
      dot.setAttribute('data-gate', g);
      dot.setAttribute('data-verdict', verdict);
      dot.title = g + ': ' + (verdict || 'recorded here; its verdict now is not from this session');
      dot.setAttribute('role', 'img');
      dot.setAttribute('aria-label', dot.title);
      dots.appendChild(dot);
    });
    row.appendChild(dots);
    if (last.enact) {
      var sent = SENT[verdictOf(v, last.enact)] || SENT[''];
      row.appendChild(markSpan(sent[0], sent[1], id));
    }
    if (last.record && ph && ph.kind === 'replan') { row.appendChild(markSpan('replan', 'changed the plan', id)); }
    return row;
  }

  // "set up next" with the phases and workstreams the session registered; null when none.
  function setUpMark(v, r) {
    var ids = [];
    r.commands.forEach(function (c) {
      if ((c.verb === 'add-phase' || c.verb === 'add-workstream') && ids.indexOf(c.id) < 0) { ids.push(c.id); }
    });
    if (!ids.length) { return null; }
    var box = el('span', 'set-up');
    box.appendChild(markSpan('setup', 'set up next'));
    addLinked(v, box, ' ' + ids.join(', '), ids);
    return box;
  }

  function factsText(r) {
    var parts = [];
    if (r.modes.length) { parts.push('mode ' + r.modes.join(', ')); }
    parts.push(r.models.length ? r.models.join(', ') : 'no response of a model');
    if (r.efforts.length) { parts.push('effort ' + r.efforts.join(', ')); }
    return parts.join('; ');
  }

  function contextText(r) {
    return 'context ' + numberText(r.context.last) + ' tokens at the end, ' + numberText(r.context.peak) + ' at its peak; ' +
      (r.context.compactions ? countText(r.context.compactions, 'compaction') : 'no compaction');
  }

  function detailsOf(v, r, place) {
    var box = el('details', 'more');
    var openKey = place + ':' + r.session;
    var summary = el('summary', null, 'Details');
    summary.setAttribute('data-keep', 'more:' + openKey);
    box.appendChild(summary);
    box.open = !!view.open[openKey];
    box.addEventListener('toggle', function () { view.open[openKey] = box.open; });
    var list = el('ul', 'more-lines');
    function line(kind, text) {
      var li = el('li', null, text);
      li.setAttribute('data-line', kind);
      list.appendChild(li);
    }
    var tokens = r.total.tokens;
    line('responses', countText(r.total.responses, 'response') + ', ' + numberText(r.subagents.responses) + ' of them by subagents');
    line('tokens', 'tokens: ' + numberText(tokens.input) + ' input, ' + numberText(tokens.cacheRead) + ' read from the cache, ' + numberText(tokens.cacheWrite) +
      ' written to it (' + numberText(tokens.cacheWrite1h) + ' for an hour), ' + numberText(tokens.output) + ' output');
    line('subagents', "subagents' share: " + sumText(addInto(emptySum(), r.subagents)) + (r.subagentModels.length ? ', ' + r.subagentModels.join(', ') : ''));
    r.total.unpriced.forEach(function (u) { line('unpriced', countText(u.responses, 'response') + ' of ' + u.model + ' not priced: no rate for it'); });
    line('entrypoint', 'opened from ' + (r.entrypoint || 'a place not recorded'));
    line('rates', 'list prices read ' + r.ratesRead + (v.t.doc.rates && v.t.doc.rates.source ? ' from ' + v.t.doc.rates.source : ''));
    if (r.unlisted) { line('unlisted', countText(r.unlisted, 'command') + ' named a phase this project does not have'); }
    if (r.unreadableLines) { line('unreadable', countText(r.unreadableLines, 'line') + ' of the transcript could not be read'); }
    if (r.filesGone) { line('gone', countText(r.filesGone, 'subagent file') + ' had gone, so that cost is missing'); }
    box.appendChild(list);
    return box;
  }

  // A session that worked on a phase, in the list or in a workstream's box ('place').
  function sessionCard(v, r, place) {
    var li = el('li', 'card');
    li.setAttribute('data-session', r.session);
    li.setAttribute('data-day', r.days[0]);
    li.setAttribute('data-phases', r.touched.join(' '));
    li.setAttribute('data-cost', exact(r.total.cost));
    var head = el('div', 'card-head');
    head.appendChild(el('span', 'when', whenText(r)));
    head.appendChild(costSpan(addInto(emptySum(), r.total)));
    li.appendChild(head);
    r.touched.forEach(function (id) { li.appendChild(touchedRow(v, r, id)); });
    var setUp = setUpMark(v, r);
    if (setUp) { li.appendChild(setUp); }
    li.appendChild(el('div', 'facts', factsText(r)));
    li.appendChild(el('div', 'context', contextText(r)));
    var foot = el('div', 'card-foot');
    if (r.touched.some(function (id) { return v.phaseById[id]; })) {
      foot.appendChild(chooseButton('session', r.session, 'Mark in the lanes', place));
      chooseOnClick(li, 'session', r.session);
    }
    foot.appendChild(detailsOf(v, r, place));
    li.appendChild(foot);
    return li;
  }

  // A session that worked on no phase: one line.
  function sessionLine(v, r) {
    var li = el('li', 'session-line');
    li.setAttribute('data-session', r.session);
    li.setAttribute('data-day', r.days[0]);
    li.setAttribute('data-cost', exact(r.total.cost));
    li.appendChild(el('span', 'when', whenText(r)));
    li.appendChild(el('span', 'about', 'no phase'));
    var setUp = setUpMark(v, r);
    if (setUp) { li.appendChild(setUp); }
    li.appendChild(el('span', 'facts', factsText(r)));
    li.appendChild(costSpan(addInto(emptySum(), r.total)));
    return li;
  }

  // Items ({ day, at, node }) under a heading for each day, oldest first.
  function addDays(box, items) {
    items.sort(function (a, b) { return a.day !== b.day ? (a.day < b.day ? -1 : 1) : a.at - b.at; });
    var list = null; var day = '';
    items.forEach(function (item) {
      if (!list || item.day !== day) {
        day = item.day;
        var section = el('section', 'day');
        section.setAttribute('data-day', day);
        section.appendChild(el('h4', null, dayText(day)));
        list = el('ul', 'day-items');
        section.appendChild(list);
        box.appendChild(section);
      }
      list.appendChild(item.node);
    });
  }

  function lastVerdictAt(ph) {
    var last = NaN;
    GATES.forEach(function (g) {
      var at = Date.parse((ph.verdictAt && ph.verdictAt[g]) || '');
      if (!isNaN(at) && !(last >= at)) { last = at; }
    });
    return last;
  }

  // A finished phase no session here worked on: its id, its name and why it has no card.
  function noSessionLine(v, ph, why) {
    var li = el('li', 'no-session');
    li.setAttribute('data-phase', ph.id);
    li.appendChild(phaseLink(v.ref, ph.id));
    li.appendChild(el('span', 'short', shortName(ph.scope)));
    if (why.indexOf(ph.stage) < 0) { li.appendChild(el('span', 'stage', ph.stage)); }
    li.appendChild(el('span', 'why', why));
    li.appendChild(phaseCost(v, ph));
    return li;
  }

  // What the figures are and are not.
  function renderListNote(v, data) {
    var box = el('div', 'note');
    box.id = 'list-note';
    function line(kind, text) {
      var d = el('div', null, text);
      d.setAttribute('data-note', kind);
      box.appendChild(d);
      return d;
    }
    var state = data.sessions || {};
    if (state.error) { line('error', state.error + (v.t.read ? '; what is shown is from the reading before' : '')).className = 'error'; }
    if (!v.t.read) {
      line('unread', state.error ? 'No session has been read.' : 'The sessions have not been read yet. The first reading of a project can take a minute.');
      return box;
    }
    var rates = v.t.doc.rates || {};
    box.setAttribute('data-total', exact(v.t.total.cost));
    box.setAttribute('data-own', exact(v.t.own.cost));
    line('total', countText(v.t.records.length, 'session') + ', ' + sumText(v.t.total) + ' in all; ' + sumText(v.t.own) + ' of it belongs to no phase.');
    line('price', 'Each cost is at list price, not the amount billed' + (rates.source ? '; the rates are from ' + rates.source + ', read ' + rates.read : '') + '.');
    line('machine', 'Only the sessions of this machine are counted.');
    if (v.t.other.responses) { line('other', sumText(v.t.other) + ' belongs to phases this project no longer has.'); }
    var older = v.t.records.filter(function (r) { return rates.read && r.ratesRead !== rates.read; }).length;
    if (older) { line('older', countText(older, 'session') + ' whose transcript is gone keep' + (older === 1 ? 's' : '') + ' an earlier rate.'); }
    var problems = v.t.doc.problems || [];
    if (problems.length) { line('problems', 'The reading reported: ' + problems.join('; ')).className = 'error'; }
    return box;
  }

  function placeOf(v, ph) {
    if (typeof ph.order === 'number') { return ph.order; }
    var ws = v.nodes[ph.ws];
    return ws && typeof ws.order === 'number' ? ws.order : Infinity;
  }

  // The list: finished and past work by day, the marker that names what is next, then every
  // unfinished phase in the project's run order.
  function renderList(v, list) {
    var phases = v.m.phases || [];
    var before = [];
    if (v.t.read) {
      var items = v.t.records.map(function (r) {
        return { day: r.days[0], at: Date.parse(r.start), node: r.touched.length ? sessionCard(v, r, 'list') : sessionLine(v, r) };
      });
      phases.forEach(function (ph) {
        if (!FINISHED[ph.stage] || v.t.costOf[ph.id]) { return; }
        var at = lastVerdictAt(ph);
        if (isNaN(at)) {
          before.push(noSessionLine(v, ph, ph.stage === 'abandoned' ? 'abandoned before it started' : 'finished on a day not known'));
          return;
        }
        var line = noSessionLine(v, ph, v.t.named[ph.id] ? 'no session worked on this phase here' : 'no session of this phase is on this machine');
        line.setAttribute('data-day', dayOf(at));
        items.push({ day: dayOf(at), at: at, node: line });
      });
      addDays(list, items);
      if (!items.length) { list.appendChild(el('div', 'nothing', 'No session yet.')); }
      if (before.length) {
        var apart = el('ul', 'day-items');
        apart.id = 'undated';
        before.forEach(function (node) { apart.appendChild(node); });
        list.appendChild(apart);
      }
    } else {
      list.appendChild(el('div', 'nothing', 'Past work is shown once the sessions have been read.'));
    }

    var marker = el('div', null);
    marker.id = 'marker';
    marker.appendChild(el('h4', null, 'Next'));
    marker.appendChild(nextItems(v));
    list.appendChild(marker);

    var ahead = el('ul', 'nodes');
    ahead.id = 'ahead';
    phases.filter(function (ph) { return !FINISHED[ph.stage]; }).sort(function (a, b) {
      var pa = placeOf(v, a); var pb = placeOf(v, b);
      return pa !== pb ? (pa < pb ? -1 : 1) : phaseSort(a, b);
    }).forEach(function (ph) { ahead.appendChild(phaseLine(v, ph, 'ahead')); });
    if (!ahead.firstChild) { ahead.appendChild(el('li', 'nothing', 'No unfinished phase.')); }
    list.appendChild(ahead);
  }

  // Scrolls the list so that the marker is in view with the latest day above it.
  function placeList(list) {
    var marker = list.querySelector('#marker').getBoundingClientRect();
    var days = list.querySelectorAll('.day');
    var top = list.getBoundingClientRect().top - list.scrollTop;
    var from = marker.top - top;
    var to = marker.bottom - top;
    var day = days.length ? days[days.length - 1].getBoundingClientRect().top - top : from;
    list.scrollTop = to - day <= list.clientHeight ? day : Math.max(to - list.clientHeight, from - list.clientHeight / 2);
  }

  // A workstream's sessions, folded at first: the cards of those that worked on one of its phases.
  function sessionBox(v, n) {
    var phases = v.phasesOf[n.id] || [];
    if (!phases.length || !v.t.read) { return null; }
    var li = el('li', 'sessions');
    li.setAttribute('data-ws', n.id);
    var total = emptySum();
    var known = false;
    phases.forEach(function (ph) {
      var sum = v.t.costOf[ph.id];
      if (!sum) { return; }
      known = true;
      addInto(total, { cost: sum.cost, responses: sum.responses, unpriced: Object.keys(sum.unpriced).map(function (m) { return { model: m, responses: sum.unpriced[m] }; }) });
    });
    var held = v.t.records.filter(function (r) {
      return r.touched.some(function (id) { return v.phaseById[id] && v.phaseById[id].ws === n.id; });
    });
    if (!held.length) {
      li.appendChild(el('span', 'none', 'No session of it is on this machine.'));
      if (known) { li.appendChild(costSpan(total)); }
      return li;
    }
    li.setAttribute('data-total', exact(total.cost));
    var list = el('div', 'session-list');
    addDays(list, held.map(function (r) { return { day: r.days[0], at: Date.parse(r.start), node: sessionCard(v, r, n.id) }; }));
    li.appendChild(foldButton(v, 'sessions:' + n.id, [el('span', 'word', 'Sessions'), costSpan(total)], list, held.length));
    li.appendChild(list);
    return li;
  }

  // ---- choosing a phase's block or a session's card, which marks the other
  function chosenIs(kind, id) { return !!view.chosen && view.chosen.kind === kind && view.chosen.id === id; }

  function setMark(node, name, on) {
    if (on) { node.setAttribute(name, '1'); } else { node.removeAttribute(name); }
  }

  function showChoice() {
    var held = [];
    Array.prototype.forEach.call(project.querySelectorAll('li.card'), function (card) {
      var phases = card.getAttribute('data-phases').split(' ');
      var id = card.getAttribute('data-session');
      setMark(card, 'data-chosen', chosenIs('session', id));
      if (chosenIs('session', id)) { held = phases; }
      setMark(card, 'data-lit', !!view.chosen && view.chosen.kind === 'phase' && phases.indexOf(view.chosen.id) >= 0);
    });
    Array.prototype.forEach.call(project.querySelectorAll('.block'), function (block) {
      var id = block.getAttribute('data-phase');
      setMark(block, 'data-chosen', chosenIs('phase', id));
      setMark(block, 'data-lit', held.indexOf(id) >= 0);
    });
    Array.prototype.forEach.call(project.querySelectorAll('button.choose'), function (b) {
      b.setAttribute('aria-pressed', chosenIs(b.getAttribute('data-choose'), b.getAttribute('data-id')) ? 'true' : 'false');
    });
  }

  function choose(kind, id) {
    view.chosen = chosenIs(kind, id) ? null : { kind: kind, id: id };
    showChoice();
    if (view.chosen && kind === 'phase') {
      var first = project.querySelector('#list li.card[data-lit]');
      if (first) { first.scrollIntoView({ block: 'center' }); }
    }
  }

  function chooseButton(kind, id, text, place) {
    var b = el('button', 'choose', text);
    b.type = 'button';
    b.setAttribute('data-choose', kind);
    b.setAttribute('data-id', id);
    b.setAttribute('data-keep', 'choose:' + place + ':' + id);
    b.addEventListener('click', function () { choose(kind, id); });
    return b;
  }

  // A click on the card or block itself does what its button does; one on a control in it, or one
  // that ends a selection of text, does not.
  function chooseOnClick(node, kind, id) {
    node.classList.add('choosable');
    node.addEventListener('click', function (e) {
      if (e.target.closest('a, button, details, .act') || String(window.getSelection())) { return; }
      choose(kind, id);
    });
  }

  function phaseLine(v, ph, cls) {
    var li = el('li', cls || 'phase');
    li.setAttribute('data-phase', ph.id);
    li.setAttribute('data-stage', ph.stage);
    li.setAttribute('data-kind', ph.kind || 'deliver');
    li.setAttribute('data-owner', ph.owner || '');
    if (FINISHED[ph.stage]) { li.setAttribute('data-finished', '1'); }
    li.setAttribute('data-progress', progressOf(ph.stage));
    // Two groups, so that a narrow page can give each a row of its own.
    var name = el('span', 'line-name');
    var marks = el('span', 'line-marks');
    li.appendChild(name);
    li.appendChild(marks);
    name.appendChild(phaseLink(v.ref, ph.id));
    name.appendChild(el('span', 'short', shortName(ph.scope)));
    marks.appendChild(el('span', 'stage', ph.stage));
    if (cls === 'ahead' && progressOf(ph.stage) === 'under-way') { marks.appendChild(el('span', 'begun', 'started')); }
    if (ph.stage === 'waiting' && ph.waitingOn) {
      marks.appendChild(el('span', 'waiting', 'waiting on ' + ph.waitingOn + (ph.reviewOn ? ', check again ' + ph.reviewOn : '')));
    }
    if (ph.kind === 'plan') { marks.appendChild(el('span', 'badge-kind', 'plan')); }
    if (ph.kind === 'replan') { marks.appendChild(el('span', 'badge-kind', 're-plan')); }
    var gates = el('span', 'gates');
    GATES.forEach(function (g) {
      var verdict = (ph.verdicts && ph.verdicts[g]) || '';
      var mark = el('span', 'gate', verdict ? verdict.charAt(0) : '.');
      mark.setAttribute('data-gate', g);
      mark.setAttribute('data-verdict', verdict);
      mark.title = g + ': ' + (verdict || 'not recorded');
      gates.appendChild(mark);
    });
    marks.appendChild(gates);
    marks.appendChild(phaseCost(v, ph));
    if (v.shared && ph.owner) { marks.appendChild(el('span', 'owner', 'owned by ' + personText(v, ph.owner))); }
    if (ph.stage === 'handed-over' && ph.handedOverTo) { marks.appendChild(el('span', 'handed', '-> ' + ph.handedOverTo)); }
    if (ph.continues) { marks.appendChild(el('span', 'continues', 'continues ' + ph.continues)); }
    addNextMarks(v, li, marks, ph.id);
    var u = v.unfinished[ph.id];
    if (u && u.reasons && u.reasons.length) {
      var rs = el('span', 'reasons');
      u.reasons.forEach(function (r) {
        var s = el('span', 'reason', reasonText(r));
        s.setAttribute('data-reason', r.kind);
        rs.appendChild(s);
      });
      marks.appendChild(rs);
    }
    marks.appendChild(actBox(cls || 'phase', v.ref, ph.id, '', ((u && u.reasons) || []).map(function (r) { return r.kind; })));
    return li;
  }

  function renderGoals(v, box) {
    var h = el('h3', null);
    box.appendChild(h);
    var list = el('ul', 'goals');
    (v.m.goals || []).forEach(function (g) {
      var claimed = (v.m.nodes || []).filter(function (n) {
        return n.role === 'workstream' && n.status !== 'ABANDONED' && (n.goals || []).indexOf(g.id) >= 0;
      }).map(function (n) { return n.id; }).sort(natCmp);
      var li = el('li', 'goal');
      li.setAttribute('data-goal', g.id);
      li.setAttribute('data-claimed-by', claimed.join(','));
      li.appendChild(el('span', 'id', g.id));
      li.appendChild(el('span', 'text', g.text));
      if (g.status && g.status !== 'OPEN') { li.appendChild(el('span', 'status', g.status)); }
      li.appendChild(el('span', 'claimed', claimed.length ? 'claimed by ' + claimed.join(', ') : 'no workstream'));
      list.appendChild(li);
    });
    var word = el('span', null, 'Goals');
    var count = (v.m.goals || []).length;
    h.appendChild(count ? foldButton(v, 'goals', [word], list, count) : word);
    box.appendChild(list);
  }

  function renderNodes(v, parent, list) {
    (v.children[parent] || []).forEach(function (n) {
      var li = el('li', 'node');
      li.setAttribute('data-node', n.id);
      li.setAttribute('data-role', n.role);
      var head = el('div', 'node-head');
      var inner = el('ul', 'children');
      var parts = [el('span', 'id', n.id), el('span', 'title', n.title)];
      var under = countUnder(v, n);
      if (under) {
        head.appendChild(foldButton(v, 'node:' + n.id, parts, inner, under));
      } else {
        // Nothing to fold: it takes the focus from a link's click, and is no stop for the Tab key.
        var plain = el('span', 'plain-head');
        plain.tabIndex = -1;
        plain.setAttribute('data-head', 'node:' + n.id);
        parts.forEach(function (part) { plain.appendChild(part); });
        head.appendChild(plain);
      }
      if (n.kind === 'planning') { head.appendChild(el('span', 'badge-kind', 'planning')); }
      if (n.status) { head.appendChild(el('span', 'status', n.status)); }
      if (n.needs && n.needs.length) { head.appendChild(el('span', 'needs', 'needs ' + n.needs.join(', '))); }
      li.appendChild(head);
      if (n.role === 'workstream') { head.appendChild(actBox('tree', v.ref, '', n.id)); }
      addNextMarks(v, li, li, n.id);
      if (n.role === 'epic' && n.groups) { li.appendChild(el('div', 'groups', 'groups: ' + n.groups)); }
      if (n.role === 'workstream') {
        var held = sessionBox(v, n);
        if (held) { inner.appendChild(held); }
        (v.phasesOf[n.id] || []).forEach(function (ph) {
          if (!v.unplaced[ph.id]) { inner.appendChild(phaseLine(v, ph)); }
        });
      }
      renderNodes(v, n.id, inner);
      li.appendChild(inner);
      list.appendChild(li);
    });
  }

  function renderTree(v, box) {
    var goals = el('div', 'tree-goals');
    renderGoals(v, goals);
    box.appendChild(goals);
    box.appendChild(el('h3', null, 'Plan'));
    var plan = el('ul', 'nodes');
    plan.id = 'plan';
    renderNodes(v, '', plan);
    box.appendChild(plan);
    var apart = (v.m.phases || []).filter(function (ph) { return v.unplaced[ph.id]; });
    if (apart.length) {
      var un = el('div', null);
      un.id = 'unplaced';
      un.appendChild(el('h3', null, 'Not in the order'));
      var ul = el('ul', 'nodes');
      apart.forEach(function (ph) { ul.appendChild(phaseLine(v, ph)); });
      un.appendChild(ul);
      box.appendChild(un);
    }
  }

  function renderLanes(v, box) {
    box.appendChild(el('h3', null, 'Lanes'));
    var wrap = el('div', 'lanes-wrap');
    var svg = document.createElementNS(SVG_NS, 'svg');
    svg.id = 'arrows';
    svg.setAttribute('class', 'arrows');
    wrap.appendChild(svg);
    var lanes = [];
    v.workstreams.forEach(function (ws) {
      var phases = v.phasesOf[ws.id] || [];
      if (phases.length === 0 && !(ws.needs && ws.needs.length)) { return; }
      var lane = el('div', 'lane');
      lane.setAttribute('data-ws', ws.id);
      var head = el('div', 'lane-head');
      head.appendChild(el('span', 'id', ws.id));
      head.appendChild(el('span', 'title', ws.title));
      head.appendChild(actBox('lanes', v.ref, '', ws.id));
      lane.appendChild(head);
      var row = el('div', 'blocks');
      phases.forEach(function (ph) {
        var b = el('div', 'block');
        b.setAttribute('data-phase', ph.id);
        b.setAttribute('data-actor', ph.actor);
        b.setAttribute('data-stage', ph.stage);
        if (FINISHED[ph.stage]) { b.setAttribute('data-finished', '1'); }
        b.title = ph.scope;
        b.appendChild(phaseLink(v.ref, ph.id));
        b.appendChild(el('span', 'actor', ph.actor));
        b.appendChild(el('span', 'short', shortName(ph.scope)));
        var u = v.unfinished[ph.id];
        var hold = u && (u.reasons || []).filter(function (r) { return r.kind === 'replan-hold'; })[0];
        if (hold) {
          b.setAttribute('data-held', '1');
          b.appendChild(el('span', 'held', 'held by re-plan ' + (hold.ids || []).join(', ')));
        }
        var worked = (v.t.workedOn[ph.id] || []).length;
        if (worked) {
          b.appendChild(chooseButton('phase', ph.id, countText(worked, 'session'), 'lanes'));
          chooseOnClick(b, 'phase', ph.id);
        }
        b.appendChild(actBox('lanes', v.ref, ph.id, '', hold ? ['replan-hold'] : []));
        row.appendChild(b);
      });
      lane.appendChild(row);
      wrap.appendChild(lane);
      lanes.push(lane);
    });
    box.appendChild(wrap);

    // One arrow per declared need, phase needs and workstream needs alike.
    var arrows = [];
    (v.m.phases || []).forEach(function (ph) {
      (ph.needs || []).forEach(function (need) { arrows.push({ type: 'phase', from: need, to: ph.id }); });
    });
    v.workstreams.forEach(function (ws) {
      (ws.needs || []).forEach(function (need) { arrows.push({ type: 'workstream', from: need, to: ws.id }); });
    });
    arrows.forEach(function (a) {
      var path = document.createElementNS(SVG_NS, 'path');
      path.setAttribute('class', 'arrow');
      path.setAttribute('data-type', a.type);
      path.setAttribute('data-from', a.from);
      path.setAttribute('data-to', a.to);
      svg.appendChild(path);
    });
    drawArrows(wrap);
  }

  function endOf(wrap, id) {
    return wrap.querySelector('.block[data-phase="' + CSS.escape(id) + '"]') || wrap.querySelector('.lane[data-ws="' + CSS.escape(id) + '"]');
  }

  function drawArrows(wrap) {
    var svg = wrap.querySelector('svg.arrows');
    if (!svg) { return; }
    var box = wrap.getBoundingClientRect();
    svg.setAttribute('width', String(Math.max(1, Math.round(wrap.scrollWidth))));
    svg.setAttribute('height', String(Math.max(1, Math.round(wrap.scrollHeight))));
    Array.prototype.forEach.call(svg.querySelectorAll('path.arrow'), function (path) {
      var a = endOf(wrap, path.getAttribute('data-from'));
      var b = endOf(wrap, path.getAttribute('data-to'));
      if (!a || !b) {
        path.setAttribute('data-missing', '1');
        path.setAttribute('d', '');
        return;
      }
      path.removeAttribute('data-missing');
      var ra = a.getBoundingClientRect(); var rb = b.getBoundingClientRect();
      var x1 = ra.left + ra.width / 2 - box.left; var y1 = ra.bottom - box.top;
      var x2 = rb.left + rb.width / 2 - box.left; var y2 = rb.top - box.top;
      if (ra.top >= rb.top && ra.top < rb.bottom) { y1 = ra.top + ra.height / 2 - box.top; y2 = rb.top + rb.height / 2 - box.top; x1 = ra.right - box.left; x2 = rb.left - box.left; }
      var mid = (y1 + y2) / 2;
      path.setAttribute('d', 'M ' + x1.toFixed(1) + ' ' + y1.toFixed(1) + ' C ' + x1.toFixed(1) + ' ' + mid.toFixed(1) + ', ' + x2.toFixed(1) + ' ' + mid.toFixed(1) + ', ' + x2.toFixed(1) + ' ' + y2.toFixed(1));
    });
  }

  function redrawArrows() {
    var wrap = project.querySelector('.lanes-wrap');
    if (wrap) { drawArrows(wrap); }
  }

  function nextAct(v, kind, id) {
    if (v.phaseById[id]) { return actBox('next', v.ref, id); }
    return kind === 'close' || kind === 'plan' ? actBox('next', v.ref, kind + ' ' + id) : actBox('next', v.ref, '', id);
  }

  // What is named next: this person's item, each other person's, and what nobody owns.
  function nextItems(v) {
    var nx = el('ul', 'next-items');
    nx.id = 'next-items';
    var m = v.m;
    if (m.next && m.next.id) {
      var mine = el('li', 'yours');
      addLinked(v, mine, ((v.shared && v.me) ? 'your next: ' : 'next: ') + m.next.id + (m.next.kind && m.next.kind !== 'phase' ? ' (' + m.next.kind + ')' : ''), [m.next.id]);
      mine.setAttribute('data-id', m.next.id);
      mine.appendChild(nextAct(v, m.next.kind, m.next.id));
      nx.appendChild(mine);
    } else {
      nx.appendChild(el('li', 'nothing', 'Nothing is named next.'));
    }
    (m.others || []).forEach(function (o) {
      var li = el('li', 'other', (o.name || o.person) + ': ');
      addLinked(v, li, o.text, o.ids || []);
      (o.ids || []).forEach(function (id) { li.appendChild(nextAct(v, 'phase', id)); });
      li.setAttribute('data-person', o.person);
      nx.appendChild(li);
    });
    (m.unowned || []).forEach(function (u) {
      var li = el('li', 'unowned', 'unowned: ');
      addLinked(v, li, u.text, [u.id]);
      li.setAttribute('data-id', u.id);
      li.appendChild(nextAct(v, u.kind, u.id));
      nx.appendChild(li);
    });
    return nx;
  }

  // Drawing again replaces every element. These two find the one that had the focus among the new:
  // by its own key where it has one, a link by its text and its place among the like in its part.
  function focusOf(node) {
    if (!node || !project.contains(node) || node === project) { return null; }
    var name = node.getAttribute('data-head') ? 'data-head' : 'data-keep';
    if (node.getAttribute(name)) { return { selector: '[' + name + '="' + CSS.escape(node.getAttribute(name)) + '"]', at: 0 }; }
    var part = node.closest('#list, #tree, #lanes');
    if (node.tagName !== 'A' || !part) { return null; }
    var selector = '#' + part.id + ' a[href="' + CSS.escape(node.getAttribute('href')) + '"]';
    return { selector: selector, at: Array.prototype.indexOf.call(project.querySelectorAll(selector), node) };
  }

  function focusAgain(kept) {
    var again = kept && project.querySelectorAll(kept.selector)[kept.at];
    if (again) { again.focus({ preventScroll: true }); }
  }

  function renderProject(data) {
    if (!view || view.name !== data.name) { view = freshView(data.name); }
    var kept = focusOf(document.activeElement);
    var pageAt = window.scrollY;
    var oldWrap = project.querySelector('.lanes-wrap');
    var lanesAt = oldWrap ? oldWrap.scrollLeft : 0;
    // The box a session with no phase is started from stays in the page, and with it the text, the caret and
    // the focus in it: the rest is taken out, and drawn before it and after it.
    var free = freePart('plain', data.ref).root;
    Array.prototype.slice.call(project.childNodes).forEach(function (n) { if (n !== free) { project.removeChild(n); } });
    if (!free.parentNode) { project.appendChild(free); }
    var v = viewModel(data);
    v.t = sessionTables(v);
    var head = el('div', 'project-head');
    head.appendChild(el('h2', null, data.name));
    head.lastChild.id = 'project-name';
    if (data.title) { head.appendChild(el('div', 'title', data.title)); }
    if (!data.rootExists) { head.appendChild(el('div', 'mark-missing', '[PATH MISSING]')); }
    if (data.quarantine) { head.appendChild(el('span', 'badge-quarantine', 'quarantine')); }
    if (data.error) { head.appendChild(el('div', 'error', data.error)); }
    if (!data.read) { head.appendChild(el('div', 'note', 'Not read yet.')); }
    if (data.read && v.shared && !v.me) {
      var nr = el('div', 'note', 'This machine is not registered as a person in this project, so the next item shown is the whole project\'s.');
      nr.id = 'not-registered';
      head.appendChild(nr);
    }
    if (data.read && v.shared && v.me) {
      var me = el('div', 'note', 'You are ' + (v.me.name || v.me.id) + '.');
      me.id = 'me';
      head.appendChild(me);
    }
    project.insertBefore(head, free);

    project.insertBefore(el('h3', null, 'Needs you'), free);
    var att = el('ul', 'entries');
    att.id = 'project-attention';
    (data.entries || []).forEach(function (e) { att.appendChild(entryItem(data.name, e)); });
    if (!(data.entries || []).length) { att.appendChild(el('li', 'nothing', 'Nothing needs you here.')); }
    project.insertBefore(att, free);

    project.appendChild(el('h3', null, 'Sessions by day, and what comes next'));
    project.appendChild(renderListNote(v, data));
    var list = el('div', null);
    list.id = 'list';
    list.tabIndex = 0;
    list.setAttribute('role', 'region');
    list.setAttribute('aria-label', 'Sessions by day, and what comes next');
    list.setAttribute('data-keep', 'list');
    renderList(v, list);
    project.appendChild(list);

    var tree = el('div', 'tree');
    tree.id = 'tree';
    renderTree(v, tree);
    var treeHead = el('h3', null);
    treeHead.id = 'tree-head';
    treeHead.appendChild(foldButton(v, 'tree', [el('span', null, 'Goals and plan')], tree, (v.m.goals || []).length + (v.m.nodes || []).length + (v.m.phases || []).length));
    project.appendChild(treeHead);
    project.appendChild(tree);

    var lanes = el('div', 'lanes');
    lanes.id = 'lanes';
    project.appendChild(lanes);
    renderLanes(v, lanes);

    showChoice();
    if (view.moved) { list.scrollTop = view.listTop; } else { placeList(list); }
    view.listTop = list.scrollTop;
    list.addEventListener('scroll', function () {
      if (Math.abs(list.scrollTop - view.listTop) > 2) { view.moved = true; view.listTop = list.scrollTop; }
    });
    project.querySelector('.lanes-wrap').scrollLeft = lanesAt;
    drawControls();
    redrawArrows();
    focusAgain(kept);
    window.scrollTo(window.scrollX, pageAt);
  }

  // ---- the side panel
  function findPhase(id) {
    if (!projectData || !projectData.model) { return null; }
    return (projectData.model.phases || []).filter(function (p) { return p.id === id; })[0] || null;
  }

  function setDoc(node, phaseId, exists, text, none) {
    node.setAttribute('data-phase', phaseId);
    node.setAttribute('data-exists', exists ? '1' : '0');
    node.textContent = exists ? text : none;
  }

  function fetchDoc(ref, phaseId, doc, token, node, none) {
    var url = '/api/doc?project=' + encodeURIComponent(ref) + '&phase=' + encodeURIComponent(phaseId) + '&doc=' + doc;
    window.fetch(url, { headers: { 'X-Keel-Key': key }, cache: 'no-store' })
      .then(function (r) { if (!r.ok) { throw new Error('the server answered ' + r.status); } return r.json(); })
      .then(function (d) {
        if (token !== panelToken || d.phase !== phaseId) { return; }
        setDoc(node, phaseId, d.exists, d.text + (d.truncated ? '\n[cut at 1 MiB]' : ''), none);
      })
      .catch(function (err) {
        if (token !== panelToken) { return; }
        setDoc(node, phaseId, false, '', 'Could not read it: ' + String(err.message || err));
      });
  }

  function openPanel(ref, phaseId, refetch) {
    var id = ref + '/' + phaseId;
    var promptBox = document.getElementById('panel-prompt');
    var planBox = document.getElementById('panel-plan');
    if (panelFor !== id) {
      panelToken++;
      panelFor = id;
      setDoc(promptBox, phaseId, false, '', 'reading');
      setDoc(planBox, phaseId, false, '', 'reading');
      refetch = true;
    }
    closeTalk();
    panelBody.hidden = false;
    panel.hidden = false;
    panel.setAttribute('data-phase', phaseId);
    document.getElementById('panel-id').textContent = phaseId;
    var ph = findPhase(phaseId);
    document.getElementById('panel-scope').textContent = ph ? ph.scope : 'This phase is not in the project\'s last report.';
    var link = document.getElementById('panel-link');
    link.href = fragmentOf({ p: ref, ph: phaseId });
    var actPlace = document.getElementById('panel-act');
    if (actPlace.getAttribute('data-of') !== id) {
      actPlace.setAttribute('data-of', id);
      clear(actPlace);
      actPlace.appendChild(actBox('panel', ref, phaseId));
    }
    drawControls();
    if (refetch) {
      var token = panelToken;
      fetchDoc(ref, phaseId, 'prompt', token, promptBox, 'No prompt file.');
      fetchDoc(ref, phaseId, 'plan', token, planBox, 'No plan.md yet.');
    }
  }

  function closePanel() {
    closeTalk();
    panelToken++;
    panelFor = '';
    panel.hidden = true;
    panel.removeAttribute('data-phase');
  }

  function leavePanel() {
    var route = currentRoute();
    window.location.hash = fragmentOf({ p: projectData ? projectData.ref : route.p });
  }

  // The panel's width, kept between its two limits here and in the style sheet alike, so a width
  // kept from a wider window is cut to this one's.
  function setPanelWidth(width) {
    var w = Math.round(Math.max(PANEL_MIN, Math.min(window.innerWidth * PANEL_MAX_SHARE, width)));
    panel.style.width = w + 'px';
    return w;
  }

  // ---- the server's session routes
  // A number whose own text says more than the number here can (1.50, or one past 2^53) keeps that text,
  // so that what a session asks to do is shown as it was asked.
  function keepNumber(name, value, context) {
    if (typeof value === 'number' && context && context.source !== undefined && context.source !== String(value)) {
      var kept = Object(value);
      kept.source = context.source;
      return kept;
    }
    return value;
  }

  // { status, doc, error }: what a route answered; 'error' is '' for a 200.
  function postJson(path, body) {
    return window.fetch(path, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Keel-Key': key },
      body: JSON.stringify(body),
      cache: 'no-store'
    }).then(function (r) {
      return r.text().then(function (text) {
        var doc = null;
        try { doc = JSON.parse(text, keepNumber); } catch (e) { doc = null; }
        var error = '';
        if (r.status === 403) { error = 'the server refused the key: open the address it printed again'; }
        else if (r.status !== 200) { error = (doc && doc.error) || 'the server answered ' + r.status; }
        return { status: r.status, doc: doc || {}, error: error };
      });
    }).catch(function (err) { return { status: 0, doc: {}, error: 'the server did not answer: ' + String(err.message || err) }; });
  }

  // ---- the choices a start is made with
  // 'doc' is the server's last answer; 'picked' what the bar shows, '' being "my settings".
  var choices = { doc: null, state: 'none', picked: { mode: '', model: '', effort: '' }, token: 0, timer: null, settled: [], error: '' };
  var choicesBar = document.getElementById('choices');
  var pickers = {};
  var choicesNote = el('span', 'choices-note');

  function buildChoices() {
    [['mode', 'Mode'], ['model', 'Model'], ['effort', 'Effort']].forEach(function (pair) {
      var label = el('label', 'choice', pair[1] + ' ');
      var select = el('select');
      select.setAttribute('data-choice', pair[0]);
      select.addEventListener('change', function () { pick(pair[0], select.value); });
      label.appendChild(select);
      choicesBar.appendChild(label);
      pickers[pair[0]] = select;
    });
    choicesNote.setAttribute('role', 'status');
    choicesBar.appendChild(choicesNote);
  }

  function modelOf(value) {
    return ((choices.doc && choices.doc.models) || []).filter(function (m) { return m.value === value; })[0] || null;
  }

  // The effort levels beside a model, or beside "my settings", which can turn out to be any model.
  function effortsOf(model) {
    if (!choices.doc) { return []; }
    if (!model) { return choices.doc.efforts || []; }
    var m = modelOf(model);
    return (m && m.efforts) || [];
  }

  function setOptions(select, list, value) {
    clear(select);
    [{ value: '', text: 'my settings', title: 'what your own Claude Code settings say' }].concat(list).forEach(function (o) {
      var option = el('option', null, o.text);
      option.value = o.value;
      if (o.title) { option.title = o.title; }
      select.appendChild(option);
    });
    select.value = value;
  }

  function drawChoices() {
    var read = choices.state === 'read';
    var doc = choices.doc || {};
    var plain = function (v) { return { value: v, text: v }; };
    choicesBar.setAttribute('data-state', choices.state);
    setOptions(pickers.mode, read ? doc.modes.map(plain) : [], read ? choices.picked.mode : '');
    setOptions(pickers.model, read ? doc.models.map(function (m) { return { value: m.value, text: m.name || m.value, title: m.description }; }) : [], read ? choices.picked.model : '');
    setOptions(pickers.effort, read ? effortsOf(choices.picked.model).map(plain) : [], read ? choices.picked.effort : '');
    Object.keys(pickers).forEach(function (k) { pickers[k].disabled = !read; });
    var said = [];
    if (choices.state === 'failed') {
      said.push('What can be chosen could not be read: ' + (doc.error || choices.error) + '. A session started now uses your own settings, and your last choice is kept.');
    } else if (!read) { said.push('Reading what can be chosen.'); }
    if (doc.settingsError) { said.push(doc.settingsError); }
    if (read && choices.error) { said.push(choices.error); }
    choicesNote.textContent = said.join(' ');
    choicesNote.classList.toggle('bad', !!(doc.settingsError || choices.error || choices.state === 'failed'));
  }

  // Asks the server what can be chosen, with 'save' after storing a choice. Until the list is read it
  // asks again: the server itself starts Claude Code for it at most once a minute.
  function askChoices(save) {
    if (choices.timer) { window.clearTimeout(choices.timer); choices.timer = null; }
    if (!key) { return; }
    var token = ++choices.token;
    postJson('/api/choices', save ? { save: save } : {}).then(function (a) {
      if (token !== choices.token) { return; }
      if (a.status === 200) {
        choices.doc = a.doc;
        choices.state = a.doc.state;
        choices.error = '';
        if (choices.state === 'read') {
          var last = a.doc.last || {};
          var model = modelOf(last.model) ? last.model : '';
          choices.picked = {
            mode: a.doc.modes.indexOf(last.mode) >= 0 ? last.mode : '',
            model: model,
            effort: effortsOf(model).indexOf(last.effort) >= 0 ? last.effort : ''
          };
        }
      } else {
        choices.error = a.error;
        if (!save) { choices.state = 'failed'; }
      }
      drawChoices();
      if (choices.state !== 'asking') { choices.settled.splice(0).forEach(function (go) { go(); }); }
      if (choices.state !== 'read') { choices.timer = window.setTimeout(askChoices, choices.state === 'asking' ? 1000 : 2000); }
      else if (a.doc.kind === 'not-offered') { choices.timer = window.setTimeout(askChoices, 0); }
    });
  }

  function pick(name, value) {
    choices.picked[name] = value;
    if (name === 'model' && effortsOf(value).indexOf(choices.picked.effort) < 0) { choices.picked.effort = ''; }
    choices.error = '';
    drawChoices();
    askChoices({ mode: choices.picked.mode, model: choices.picked.model, effort: choices.picked.effort });
  }

  // Calls 'go' once the list is read or has failed, so that a start does not go without the choice kept.
  function whenChosen(go) {
    if (choices.state === 'none' || choices.state === 'asking') { choices.settled.push(go); } else { go(); }
  }

  // ---- starting: a box beside every place that shows an item
  var overview = null;
  var starting = '';
  // What a press on one box led to, by the box's key: { error, open, again, mark }, 'again' being the id of a
  // session that was to be reopened. It outlasts every redraw.
  var notices = Object.create(null);
  var STATUS_TEXT = {
    working: 'at work', permission: 'waits for your permission', question: 'waits for your answer', reply: 'waits for your reply', ended: 'ended'
  };
  var WAITS = { permission: true, question: true, reply: true };
  var WHERE_TEXT = { page: 'in this dashboard', editor: 'in an editor', terminal: 'in a terminal', program: 'in another program' };

  // 'item' is a phase's id, 'close W<n>' or 'plan W<n>'; for a workstream's heading 'ws' is given in its
  // place. 'said' holds the kinds of reason its line shows already.
  function actBox(place, ref, item, ws, said) {
    var box = el('span', 'act');
    box.setAttribute('data-place', place);
    box.setAttribute('data-ref', ref);
    if (ws) { box.setAttribute('data-ws', ws); } else { box.setAttribute('data-item', item); }
    box.keelSaid = said || [];
    return box;
  }

  function derivedOf(ref, ws) {
    var list = (projectData && projectData.ref === ref && projectData.model && projectData.model.derived) || [];
    return list.filter(function (d) { return d.item === 'close ' + ws || d.item === 'plan ' + ws; })[0] || null;
  }

  // What the server says of starting an item, or null for one that is finished or not known.
  function startOf(place, ref, item) {
    var list = [];
    if (place === 'home') {
      ((overview && overview.projects) || []).forEach(function (p) { if (p.ref === ref) { list = p.human || []; } });
    } else if (projectData && projectData.ref === ref && projectData.model) {
      list = projectData.model.unfinished || [];
      if (item.indexOf(' ') > 0) { var d = derivedOf(ref, item.split(' ')[1]); return d && d.item === item ? d.start : null; }
    }
    var hit = list.filter(function (u) { return u.id === item; })[0];
    return (hit && hit.start) || null;
  }

  // Whether a page session finished its own item, by the record of what that session did.
  function doneIn(s) {
    if (!projectData || projectData.ref !== s.ref || sessions.name !== projectData.name || !sessions.doc) { return false; }
    var rec = (sessions.doc.records || []).filter(function (r) { return r.session === s.id; })[0];
    if (!rec) { return false; }
    function ran(verb, test) { return (rec.commands || []).some(function (c) { return c.verb === verb && test(c); }); }
    var ws = /^(close|plan) (.+)$/.exec(s.item);
    if (!ws) {
      var ph = findPhase(s.item);
      return !!ph && ph.stage === 'delivered' && ran('record-verdict', function (c) { return c.id === s.item && c.gate === 'record'; });
    }
    if (ws[1] === 'plan') { return ran('add-phase', function (c) { return c.id.indexOf(ws[2] + '.') === 0; }); }
    var node = (projectData.model.nodes || []).filter(function (n) { return n.id === ws[2]; })[0];
    return !!node && node.status === 'DELIVERED' && ran('close', function (c) { return c.id === ws[2]; });
  }

  // The page session an item's link opens: the one that finished it, else the newest still running,
  // else the newest.
  function sessionFor(ref, items) {
    var mine = ((overview && overview.pageSessions) || []).filter(function (s) { return s.ref === ref && items.indexOf(s.item) >= 0; });
    var done = mine.filter(doneIn);
    var live = mine.filter(function (s) { return s.status !== 'ended'; });
    var from = done.length ? done : (live.length ? live : mine);
    var stopped = done.length || live.length ? null : stoppedOf(ref, items);
    if (stopped) { return { session: stopped, done: false, stopped: true }; }
    return from.length ? { session: from[from.length - 1], done: done.length > 0 } : null;
  }

  // ---- after a stop
  // What the server said of each stopped session, by its id: { mark, doc }. It is asked again when the
  // overview's mark moved, and while the server is still reading.
  var stops = Object.create(null);

  function stoppedOf(ref, items) {
    var mine = ((overview && overview.stoppedSessions) || []).filter(function (s) { return s.ref === ref && items.indexOf(s.item) >= 0; });
    return mine[mine.length - 1] || null;
  }

  function loadStops() {
    var list = (overview && overview.stoppedSessions) || [];
    Object.keys(stops).forEach(function (id) { if (!list.some(function (s) { return s.id === id; })) { delete stops[id]; } });
    list.forEach(function (s) {
      var had = stops[s.id];
      if (had && had.mark === s.mark && !(had.doc && had.doc.reopen.kind === 'reading')) { return; }
      var now = stops[s.id] = { mark: s.mark, doc: had ? had.doc : null };
      postJson('/api/session/stopped', { id: s.id }).then(function (a) {
        if (stops[s.id] !== now) { return; }
        if (a.status === 200) { now.doc = a.doc; } else { now.mark = ''; }
        drawControls();
      });
    });
  }

  // Asks for a stopped session to go on, with the choices of the bar. 'then' gets the answer.
  function askReopen(id, confirm, then) {
    whenChosen(function () {
      var read = choices.state === 'read';
      postJson('/api/session/resume', {
        id: id, confirm: confirm,
        mode: read ? choices.picked.mode : '', model: read ? choices.picked.model : '', effort: read ? choices.picked.effort : ''
      }).then(function (a) {
        if (a.doc.kind === 'not-offered') { askChoices(); }
        then(a);
      });
    });
  }

  // The warning that a project is open already, with its two buttons.
  function openWarning(open, verb, go, leave) {
    var warning = el('div', 'act-open');
    warning.setAttribute('role', 'alert');
    warning.appendChild(el('div', null, 'This project is already open:'));
    var list = el('ul');
    open.forEach(function (o) { list.appendChild(openLine(o)); });
    warning.appendChild(list);
    warning.appendChild(el('div', null, "Two sessions in one folder can overwrite each other's files."));
    var anyway = button('act-anyway', verb + ' anyway', go);
    anyway.disabled = !!starting;
    warning.appendChild(anyway);
    warning.appendChild(button('act-leave', 'Leave it', leave));
    return warning;
  }

  // A box to write to a session in. It is no form field: the browser keeps what is typed in those, a text
  // that was sent among it, in its own files, whatever 'autocomplete' says. 'value', 'disabled' and
  // 'placeholder' work as a text area's do.
  function textBox(cls, label) {
    var box = el('div', cls + ' words');
    var off = false;
    // The text as its lines are seen. A line break at the end of a run of text is the browser's own, to put
    // the caret after it; an element in between is a line of its own.
    function read(node) {
      var parts = [];
      var run = null;
      function close() { if (run !== null) { parts.push(run.replace(/\n$/, '')); run = null; } }
      node.childNodes.forEach(function (c) {
        if (c.nodeType === 3 || c.tagName === 'BR') { run = (run || '') + (c.nodeType === 3 ? c.data : '\n'); } else { close(); parts.push(read(c)); }
      });
      close();
      return parts.join('\n');
    }
    function hint() { box.classList.toggle('blank', read(box) === ''); }
    function show() { box.setAttribute('contenteditable', off ? 'false' : 'plaintext-only'); box.setAttribute('aria-disabled', String(off)); }
    box.setAttribute('role', 'textbox');
    box.setAttribute('aria-multiline', 'true');
    box.setAttribute('aria-label', label);
    Object.defineProperty(box, 'value', { get: function () { return read(box); }, set: function (v) { box.textContent = /\n$/.test(v) ? v + '\n' : v; hint(); } });
    Object.defineProperty(box, 'disabled', { get: function () { return off; }, set: function (v) { if (off !== !!v) { off = !!v; show(); } } });
    Object.defineProperty(box, 'placeholder', { get: function () { return box.getAttribute('aria-placeholder') || ''; }, set: function (v) { box.setAttribute('aria-placeholder', v); } });
    // The hint goes by a class: taking out what the browser left in an emptied box would lose its undo.
    box.addEventListener('input', hint);
    box.addEventListener('compositionend', hint);
    // The browser's own paste and drop lose or add a line break where the text ends in one, so that text is
    // put in here, as text (its '&' and '<' written out), with its last line breaks as Shift+Enter gives
    // them. True when it was.
    function put(data, ready) {
      var text = data.getData('text/plain').replace(/\r\n?/g, '\n');
      var body = text.replace(/\n+$/, '');
      if (body === text || !ready()) { return false; }
      if (body) { document.execCommand('insertHTML', false, body.replace(/&/g, '&amp;').replace(/</g, '&lt;')); }
      for (var i = body.length; i < text.length; i++) { document.execCommand('insertLineBreak'); }
      return true;
    }
    box.addEventListener('paste', function (e) {
      if (put(e.clipboardData, function () { return true; })) { e.preventDefault(); }
    });
    // Text moved within the box is left to the browser, which also takes it from where it was.
    box.addEventListener('drop', function (e) {
      var own = getSelection();
      if (off || (!own.isCollapsed && box.contains(own.anchorNode))) { return; }
      var at = document.caretRangeFromPoint(e.clientX, e.clientY);
      function ready() {
        if (!at || !box.contains(at.startContainer)) { return false; }
        box.focus();
        own.removeAllRanges();
        own.addRange(at);
        return true;
      }
      if (put(e.dataTransfer, ready)) { e.preventDefault(); }
    });
    hint();
    show();
    return box;
  }

  function button(cls, text, act) {
    var b = el('button', cls, text);
    b.type = 'button';
    b.addEventListener('click', act);
    return b;
  }

  function sessionLink(s, text) {
    var a = el('a', 'session-link', text);
    a.href = fragmentOf({ p: s.ref, s: s.id });
    a.setAttribute('data-session', s.id);
    return a;
  }

  function openLine(o) {
    var on = o.item ? 'on ' + o.item : (o.phase ? 'last moved ' + o.phase : (o.kind === 'plain' ? 'with no phase' : 'what it works on is not known'));
    var since = o.startedAt ? 'since ' + dayText(dayOf(o.startedAt), true) + ' ' + clockText(o.startedAt) : 'since when is not known';
    var li = el('li', null, 'a session ' + (WHERE_TEXT[o.where] || WHERE_TEXT.program) + ', ' + since + ', ' + on + ' ');
    li.setAttribute('data-session', o.session);
    li.setAttribute('data-where', o.where);
    var here = ((overview && overview.pageSessions) || []).filter(function (s) { return s.id === o.session; })[0];
    if (here) { li.appendChild(sessionLink(here, 'Open session')); }
    return li;
  }

  function fillAct(box) {
    var place = box.getAttribute('data-place');
    var ref = box.getAttribute('data-ref');
    var ws = box.getAttribute('data-ws');
    var item = ws ? '' : box.getAttribute('data-item');
    var start = null;
    var alone = box.keelSession || null;
    if (alone) { item = ''; } else if (ws) {
      var derived = derivedOf(ref, ws);
      if (derived) { item = derived.item; start = derived.start; }
      box.setAttribute('data-item', item);
    } else { start = startOf(place, ref, item); }
    var held = alone ? freeSession(alone) : sessionFor(ref, item ? [item] : ['close ' + ws, 'plan ' + ws]);
    var boxKey = place + ':' + ref + ':' + (alone || item || ws);
    var stop = held && held.stopped ? (stops[held.session.id] || {}).doc || null : null;
    var mark = JSON.stringify([start, held && held.stopped ? held.session.id : '', stop && stop.reopen]);
    if (notices[boxKey] && notices[boxKey].mark !== mark) { delete notices[boxKey]; }
    var notice = notices[boxKey] || null;
    var sig = JSON.stringify([start, held && [held.session.id, held.session.status, held.done], stop, starting, notice]);
    if (box.keelSig === sig) { return; }
    box.keelSig = sig;
    clear(box);
    box.setAttribute('data-can', start && start.can ? '1' : '0');
    if (start && start.can && !(notice && notice.open)) {
      var go = button('act-start', starting === boxKey ? 'Starting' : (start.how === 'resume' ? 'Continue' : 'Start'), function () { startItem(boxKey, ref, item, false, mark); });
      go.setAttribute('data-keep', 'act:' + boxKey);
      go.setAttribute('data-how', start.how);
      go.title = 'opens a session here with the message: ' + start.send;
      go.disabled = !!starting;
      box.appendChild(go);
    }
    ((start && start.why) || []).forEach(function (r) {
      if (box.keelSaid.indexOf(r.kind) >= 0) { return; }
      var why = el('span', 'act-why', reasonText(r));
      why.setAttribute('data-why', r.kind);
      box.appendChild(why);
    });
    if (stop) {
      if (stop.reopen.can && !(notice && notice.open)) {
        var again = button('act-reopen', starting === 'again:' + boxKey ? 'Reopening' : 'Reopen', function () { reopenItem(boxKey, held.session, false, mark); });
        again.setAttribute('data-keep', 'again:' + boxKey);
        again.title = 'opens that session again here, with its earlier conversation; nothing is sent to it';
        again.disabled = !!starting;
        box.appendChild(again);
      }
      var was = el('span', 'act-stopped', stop.said);
      was.setAttribute('data-stopped', held.session.id);
      box.appendChild(was);
      if (!stop.reopen.can && stop.reopen.kind !== 'reading') {
        var not = el('span', 'act-not', 'It cannot be reopened: ' + stop.reopen.why + '.');
        not.setAttribute('data-not-reopened', stop.reopen.kind);
        box.appendChild(not);
      }
    }
    if (held) {
      var link = sessionLink(held.session, held.done ? 'done in session' : 'Open session');
      link.setAttribute('data-keep', 'open:' + boxKey);
      if (held.done) { link.setAttribute('data-done', '1'); }
      box.appendChild(link);
      if (!held.done && !held.stopped) {
        var status = el('span', 'act-status', STATUS_TEXT[held.session.status] || held.session.status);
        status.setAttribute('data-status', held.session.status);
        box.appendChild(status);
      }
    }
    if (notice && notice.open) {
      var warning = openWarning(notice.open, notice.again ? 'Reopen' : 'Start', function () {
        if (notice.again) { reopenItem(boxKey, held.session, true, mark); } else { startItem(boxKey, ref, item, true, mark); }
      }, function () { delete notices[boxKey]; drawControls(); focusBox(boxKey); });
      warning.querySelector('.act-leave').setAttribute('data-keep', 'leave:' + boxKey);
      box.appendChild(warning);
    } else if (notice) {
      var error = el('div', 'act-error', notice.error);
      error.setAttribute('role', 'alert');
      box.appendChild(error);
    }
  }

  function drawControls() {
    Object.keys(freeParts).forEach(function (k) { drawFree(freeParts[k]); });
    Array.prototype.forEach.call(document.querySelectorAll('.act'), fillAct);
  }

  // Puts the focus back in a box whose pressed button was drawn again, unless it went elsewhere.
  function focusBox(boxKey) {
    if (document.activeElement && document.activeElement !== document.body) { return; }
    var again = document.querySelector('.act [data-keep="leave:' + CSS.escape(boxKey) + '"], .act [data-keep="act:' + CSS.escape(boxKey) + '"], .act [data-keep="again:' + CSS.escape(boxKey) + '"]');
    if (again) { again.focus({ preventScroll: true }); }
  }

  function reopenItem(boxKey, session, confirm, mark) {
    if (starting) { return; }
    var from = window.location.hash;
    starting = 'again:' + boxKey;
    if (!confirm) { delete notices[boxKey]; }
    drawControls();
    askReopen(session.id, confirm, function (a) {
      starting = '';
      delete notices[boxKey];
      if (a.status !== 200) { notices[boxKey] = { error: a.error, open: a.doc.kind === 'open' ? a.doc.open : null, again: session.id, mark: mark }; }
      drawControls();
      if (a.status !== 200) { focusBox(boxKey); return; }
      if (window.location.hash === from) { window.location.hash = fragmentOf({ p: a.doc.ref || session.ref, s: a.doc.id }); } else { poll(); }
    });
  }

  function startItem(boxKey, ref, item, confirm, mark) {
    if (starting) { return; }
    var from = window.location.hash;
    starting = boxKey;
    if (!confirm) { delete notices[boxKey]; }
    drawControls();
    whenChosen(function () {
      var read = choices.state === 'read';
      postJson('/api/session/start', {
        project: ref, item: item, confirm: confirm,
        mode: read ? choices.picked.mode : '', model: read ? choices.picked.model : '', effort: read ? choices.picked.effort : ''
      }).then(function (a) {
        starting = '';
        delete notices[boxKey];
        if (a.status !== 200) {
          notices[boxKey] = { error: a.error, open: a.doc.kind === 'open' ? a.doc.open : null, mark: mark };
          if (a.doc.kind === 'not-offered') { askChoices(); }
        }
        drawControls();
        if (a.status !== 200) { focusBox(boxKey); return; }
        // Someone who went elsewhere meanwhile is left there; the item's link opens the session.
        if (window.location.hash === from) { window.location.hash = fragmentOf({ p: a.doc.ref || ref, s: a.doc.id }); } else { poll(); }
      });
    });
  }

  // ---- a session with no phase, and one for a new project
  // A part of the page for each: the box it is started from, and under it those that run and the newest that are
  // over. 'plain' has one part per project, on its page; 'new' has one, on the home page. A part is
  // made once, and keeps the text and the images in its box while the page is open.
  var ABOUT_KEEL = 'Keel plans a piece of work with you, splits it into steps, and keeps a record of what was done and checked, in a folder of your own.';
  var OVER_SHOWN = 5;
  var freeParts = Object.create(null);

  function freePart(kind, ref) {
    var name = kind + ':' + ref;
    if (freeParts[name]) { return freeParts[name]; }
    var t = freeParts[name] = { name: name, kind: kind, ref: ref, starter: true, images: [], sending: false, warned: null, sig: '', listSig: '' };
    var fresh = kind === 'new';
    t.root = el('section', 'free');
    t.root.setAttribute('data-kind', kind);
    if (!fresh) { t.root.appendChild(el('h3', null, 'Session with no phase')); }
    t.starter = el('div', 'starter');
    t.starter.setAttribute('data-kind', kind);
    t.starter.setAttribute('data-ref', ref);
    if (fresh) { t.starter.appendChild(el('p', 'starter-about', ABOUT_KEEL)); }
    t.why = el('div', 'starter-why');
    t.starter.appendChild(t.why);
    t.error = el('div', 'starter-error');
    t.error.setAttribute('role', 'alert');
    t.starter.appendChild(t.error);
    t.warning = el('div');
    t.starter.appendChild(t.warning);
    t.form = el('div', 'starter-form');
    t.pictures = picturesOf('Images of your message');
    t.form.appendChild(t.pictures);
    t.box = textBox('starter-box', fresh ? 'What you want to get done' : 'What the session is to do');
    t.box.placeholder = fresh ? 'What do you want to get done?' : 'What is it to do? It is sent as you write it';
    wireBox(t, function () { startFree(t, false); });
    t.form.appendChild(t.box);
    var buttons = el('div', 'starter-buttons');
    t.go = button('starter-go', 'Start', function () { startFree(t, false); });
    buttons.appendChild(t.go);
    buttons.appendChild(el('span', 'starter-keys', 'Enter starts it, Shift+Enter makes a new line'));
    t.form.appendChild(buttons);
    t.starter.appendChild(t.form);
    t.root.appendChild(t.starter);
    t.list = el('ul', 'free-sessions');
    t.list.setAttribute('aria-label', fresh ? 'Sessions for a new project' : 'Sessions with no phase');
    t.root.appendChild(t.list);
    return t;
  }

  // Whether the server would start one here: always for a new project, else as the project's page data says.
  function boxOf(t) {
    if (t.kind === 'new') { return { can: true, why: [] }; }
    return (projectData && projectData.ref === t.ref && projectData.box) || { can: false, why: [] };
  }

  function drawFree(t) {
    if (!t.root.isConnected) { return; }
    drawFreeList(t);
    var may = boxOf(t);
    var sig = JSON.stringify([may, starting, t.sending, t.warned]);
    if (sig === t.sig) { return; }
    t.sig = sig;
    t.starter.setAttribute('data-can', may.can ? '1' : '0');
    // What was typed is kept under a box that cannot be used now.
    t.form.hidden = !may.can;
    t.why.textContent = may.can || !may.why.length ? '' : 'No session can be started here: ' + may.why.map(reasonText).join(', ') + '.';
    t.go.disabled = !!starting;
    t.go.textContent = t.sending ? 'Starting' : 'Start';
    clear(t.warning);
    if (t.warned) {
      t.warning.appendChild(openWarning(t.warned, 'Start', function () { startFree(t, true); }, function () { t.warned = null; drawFree(t); t.box.focus({ preventScroll: true }); }));
    }
    if (may.can) { fitBox(t); }
  }

  // Those of one kind, of one project where it has one: first the open ones, then the newest that are over,
  // ended in this server or stopped with an earlier one.
  function freeSessions(kind, ref) {
    function mine(s) { return s.kind === kind && s.ref === ref; }
    function newest(a, b) { return a.startedAt < b.startedAt ? 1 : -1; }
    var here = ((overview && overview.pageSessions) || []).filter(mine);
    var stopped = ((overview && overview.stoppedSessions) || []).filter(mine);
    return here.filter(function (s) { return s.status !== 'ended'; }).sort(newest)
      .concat(here.filter(function (s) { return s.status === 'ended'; }).concat(stopped).sort(newest).slice(0, OVER_SHOWN));
  }

  // One of them by its id, as a box shows it.
  function freeSession(id) {
    function hit(s) { return s.id === id; }
    var here = ((overview && overview.pageSessions) || []).filter(hit)[0];
    if (here) { return { session: here, done: false }; }
    var stopped = ((overview && overview.stoppedSessions) || []).filter(hit)[0];
    return stopped ? { session: stopped, done: false, stopped: true } : null;
  }

  function drawFreeList(t) {
    var shown = freeSessions(t.kind, t.ref);
    var sig = JSON.stringify(shown.map(function (s) { return [s.id, s.startedAt]; }));
    if (sig === t.listSig) { return; }
    t.listSig = sig;
    var active = document.activeElement;
    var kept = active && t.list.contains(active) ? active.getAttribute('data-keep') : '';
    clear(t.list);
    shown.forEach(function (s) {
      var li = el('li');
      li.setAttribute('data-session', s.id);
      li.appendChild(el('span', 'since', 'begun ' + dayText(dayOf(s.startedAt), true) + ' ' + clockText(s.startedAt)));
      var box = actBox('free', t.ref, '');
      box.keelSession = s.id;
      li.appendChild(box);
      t.list.appendChild(li);
      fillAct(box);
    });
    var again = kept && t.list.querySelector('[data-keep="' + CSS.escape(kept) + '"]');
    if (again) { again.focus({ preventScroll: true }); }
  }

  function startFree(t, confirm) {
    var text = t.box.value;
    if (starting) { return; }
    if (text.trim() === '' && (t.kind === 'new' || !t.images.length)) { sayError(t, t.kind === 'new' ? 'Write what you want to get done.' : 'Write what it is to do, or paste an image.'); return; }
    var from = window.location.hash;
    var images = t.images.slice();
    starting = 'free:' + t.name;
    t.sending = true;
    if (!confirm) { t.warned = null; }
    sayError(t, '');
    showImages(t);
    drawControls();
    whenChosen(function () {
      Promise.all(images.map(function (i) { return i.ready; })).then(function (readable) {
        // One that could not be read is gone from the box and said; the rest waits for another press.
        if (readable.indexOf(false) >= 0) { return { status: 0, doc: {}, error: '' }; }
        var read = choices.state === 'read';
        var body = {
          kind: t.kind, text: text, confirm: confirm,
          mode: read ? choices.picked.mode : '', model: read ? choices.picked.model : '', effort: read ? choices.picked.effort : ''
        };
        if (t.kind === 'plain') { body.project = t.ref; }
        if (images.length) { body.images = images.map(function (i) { return { type: i.type, data: i.data }; }); }
        return postJson('/api/session/start-text', body);
      }).then(function (a) {
        starting = '';
        t.sending = false;
        t.warned = a.doc.kind === 'open' ? a.doc.open : null;
        if (a.status === 200) {
          dropImages(t, images);
          takeSent(t, text);
        } else {
          showImages(t);
          if (a.error && !t.warned) { sayError(t, a.error); }
          if (a.doc.kind === 'not-offered') { askChoices(); }
        }
        drawControls();
        if (a.status !== 200) {
          if (!document.activeElement || document.activeElement === document.body) { (t.warning.querySelector('.act-leave') || t.box).focus({ preventScroll: true }); }
          return;
        }
        // Someone who went elsewhere meanwhile is left there; the list under the box opens the session.
        if (window.location.hash === from) { window.location.hash = fragmentOf({ p: a.doc.ref, s: a.doc.id }); } else { poll(); }
      });
    });
  }

  // The home page's part for a new project: a button that opens the box. With no project on the list the
  // box is open from the start, and is what the page holds.
  var newProject = document.getElementById('new-project');
  var newButton = button(null, 'New project', function () {
    newOpen = !newShown();
    showNewProject();
    if (newOpen) { freePart('new', '').box.focus({ preventScroll: true }); }
  });
  newButton.setAttribute('aria-controls', 'new-project-box');
  newButton.title = 'opens a box to say what you want to get done';
  var newOpen = null;

  function noProject() { return !!(overview && overview.listed && !overview.listError && !(overview.projects || []).length); }
  function newShown() { return newOpen === null ? noProject() : newOpen; }

  function showNewProject() {
    var t = freePart('new', '');
    if (!t.root.parentNode) {
      t.starter.id = 'new-project-box';
      newProject.appendChild(newButton);
      newProject.appendChild(t.root);
    }
    newButton.setAttribute('aria-expanded', newShown() ? 'true' : 'false');
    if (t.starter.hidden === newShown()) {
      t.starter.hidden = !newShown();
      fitBox(t);
    }
    drawFree(t);
  }

  // ---- a message's text as elements
  // Headings, bold, code, fenced code, lists and tables, built with textContent; anything else stays as it
  // was written. Each pass reads the text once from left to right, so a long message costs no more
  // than its length.
  function addInline(node, text) {
    var runs = {}; var used = {};
    text.replace(/`+/g, function (ticks, at) { (runs[ticks.length] = runs[ticks.length] || []).push(at); return ticks; });
    var into = node; var opened = null; var at = 0; var from = 0;
    function flush(end) { if (end > from) { into.appendChild(document.createTextNode(text.substring(from, end))); } }
    while (at < text.length) {
      var c = text.charCodeAt(at);
      if (c === 96) {
        var n = 1;
        while (text.charCodeAt(at + n) === 96) { n++; }
        var list = runs[n]; var i = used[n] || 0;
        while (i < list.length && list[i] <= at) { i++; }
        used[n] = i;
        if (i < list.length) {
          flush(at);
          into.appendChild(el('code', null, text.substring(at + n, list[i])));
          at = from = list[i] + n;
        } else { at += n; }
      } else if (c === 42 && text.charCodeAt(at + 1) === 42) {
        var before = at > 0 && !/\s/.test(text.charAt(at - 1));
        var after = at + 2 < text.length && !/\s/.test(text.charAt(at + 2));
        if (opened && before) {
          flush(at);
          into = node; opened = null;
          at = from = at + 2;
        } else if (!opened && after) {
          flush(at);
          opened = el('strong');
          node.appendChild(opened);
          into = opened;
          at = from = at + 2;
        } else { at += 2; }
      } else { at++; }
    }
    flush(text.length);
    if (opened) {
      // Never closed: the two stars stand as they were written.
      node.insertBefore(document.createTextNode('**'), opened);
      while (opened.firstChild) { node.insertBefore(opened.firstChild, opened); }
      node.removeChild(opened);
      node.normalize();
    }
  }

  function cellsOf(line) {
    var cells = []; var cell = ''; var code = false;
    var s = line.trim();
    if (s.charAt(0) === '|') { s = s.substring(1); }
    for (var i = 0; i < s.length; i++) {
      var c = s.charAt(i);
      if (c === '\\' && s.charAt(i + 1) === '|') { cell += '|'; i++; continue; }
      if (c === '`') { code = !code; }
      if (c === '|' && !code) { cells.push(cell.trim()); cell = ''; continue; }
      cell += c;
    }
    if (cell.trim() !== '') { cells.push(cell.trim()); }
    return cells;
  }

  var FENCE = /^[ \t]*(```+|~~~+)/;
  var ITEM = /^([ \t]*)([-*+]|[0-9]{1,9}[.)])[ \t]+(\S.*)$/;
  function widthOf(space) { return space.replace(/\t/g, '    ').length; }
  function isRule(line) { return !!line && line.indexOf('-') >= 0 && line.indexOf('|') >= 0 && /^[ \t|:-]+$/.test(line); }

  function markdown(text) {
    var box = el('div', 'md');
    var lines = String(text).split('\n');
    var i = 0;
    function fence(into) {
      var mark = FENCE.exec(lines[i])[1];
      var body = [];
      for (i++; i < lines.length; i++) {
        var end = FENCE.exec(lines[i]);
        if (end && end[1].charAt(0) === mark.charAt(0) && end[1].length >= mark.length && lines[i].trim() === end[1]) { i++; break; }
        body.push(lines[i]);
      }
      var pre = el('pre');
      pre.appendChild(el('code', null, body.join('\n')));
      into.appendChild(pre);
    }
    function table() {
      var t = el('table'); var head = el('thead'); var row = el('tr');
      cellsOf(lines[i]).forEach(function (c) { var th = el('th'); addInline(th, c); row.appendChild(th); });
      head.appendChild(row); t.appendChild(head);
      var rows = el('tbody');
      for (i += 2; i < lines.length && lines[i].indexOf('|') >= 0; i++) {
        var tr = el('tr');
        cellsOf(lines[i]).forEach(function (c) { var td = el('td'); addInline(td, c); tr.appendChild(td); });
        rows.appendChild(tr);
      }
      t.appendChild(rows);
      box.appendChild(t);
    }
    function listAt() {
      var stack = [];
      while (i < lines.length) {
        var m = ITEM.exec(lines[i]);
        if (m) {
          var indent = widthOf(m[1]); var kind = /[0-9]/.test(m[2]) ? 'ol' : 'ul';
          while (stack.length > 1 && indent < stack[stack.length - 1].indent) { stack.pop(); }
          var top = stack[stack.length - 1];
          if (!top || indent > top.indent + 1 || top.list.tagName.toLowerCase() !== kind) {
            var list = el(kind);
            if (kind === 'ol' && parseInt(m[2], 10) !== 1) { list.start = parseInt(m[2], 10); }
            if (top && indent > top.indent + 1) { top.item.appendChild(list); } else {
              (top ? top.list.parentNode : box).appendChild(list);
              if (top) { stack.pop(); }
            }
            top = { indent: indent, list: list, item: null };
            stack.push(top);
          }
          top.item = el('li');
          addInline(top.item, m[3]);
          top.list.appendChild(top.item);
          i++;
        } else if (lines[i].trim() === '') {
          var next = i + 1;
          while (next < lines.length && lines[next].trim() === '') { next++; }
          if (next >= lines.length || !(ITEM.test(lines[next]) || /^[ \t]{2,}\S/.test(lines[next]))) { return; }
          i = next;
        } else if (/^[ \t]+\S/.test(lines[i])) {
          var item = stack[stack.length - 1].item;
          if (FENCE.test(lines[i])) { fence(item); } else {
            item.appendChild(document.createTextNode('\n'));
            addInline(item, lines[i].trim());
            i++;
          }
        } else { return; }
      }
    }
    while (i < lines.length) {
      var heading = /^(#{1,6})[ \t]+(\S.*)$/.exec(lines[i]);
      if (lines[i].trim() === '') { i++; }
      else if (FENCE.test(lines[i])) { fence(box); }
      else if (heading) {
        // Two levels down, since the panel's own headings stand above a message's.
        var h = el('h' + Math.min(6, heading[1].length + 2), 'md-' + heading[1].length);
        addInline(h, heading[2]);
        box.appendChild(h);
        i++;
      }
      else if (ITEM.test(lines[i])) { listAt(); }
      else if (lines[i].indexOf('|') >= 0 && isRule(lines[i + 1])) { table(); }
      else {
        var from = i;
        for (i++; i < lines.length; i++) {
          if (lines[i].trim() === '' || FENCE.test(lines[i]) || /^#{1,6}[ \t]+\S/.test(lines[i]) || ITEM.test(lines[i]) || (lines[i].indexOf('|') >= 0 && isRule(lines[i + 1]))) { break; }
        }
        var p = el('p');
        addInline(p, lines.slice(from, i).join('\n'));
        box.appendChild(p);
      }
    }
    return box;
  }

  // ---- a tool's input
  function valueText(value, pad) {
    if (value instanceof Number) { return value.source; }
    if (value === null || typeof value !== 'object') { return JSON.stringify(value); }
    var list = Array.isArray(value);
    var inner = pad + '  ';
    var parts = list ? value.map(function (v) { return inner + valueText(v, inner); })
      : Object.keys(value).map(function (k) { return inner + JSON.stringify(k) + ': ' + valueText(value[k], inner); });
    if (!parts.length) { return list ? '[]' : '{}'; }
    return (list ? '[' : '{') + '\n' + parts.join(',\n') + '\n' + pad + (list ? ']' : '}');
  }

  // A character that shows as nothing or turns the text around it is written as its code, so that what
  // is allowed is what is read.
  function plainly(text) {
    return String(text).replace(/[\u0000-\u0008\u000B-\u001F\u007F-\u009F\u00AD\u061C\u200B-\u200F\u2028-\u202E\u2060-\u206F\uFEFF]/g, function (c) {
      return '[U+' + ('000' + c.charCodeAt(0).toString(16).toUpperCase()).slice(-4) + ']';
    });
  }

  // Every field of an input: its name, and its text as it is, or its value as JSON.
  function inputBox(input) {
    var box = el('div', 'input');
    if (input === null || typeof input !== 'object' || Array.isArray(input) || input instanceof Number) {
      box.appendChild(el('pre', null, plainly(valueText(input === undefined ? null : input, ''))));
      return box;
    }
    Object.keys(input).forEach(function (k) {
      var field = el('div', 'field');
      field.setAttribute('data-field', k);
      field.appendChild(el('span', 'field-name', plainly(k)));
      field.appendChild(el('pre', null, plainly(typeof input[k] === 'string' ? input[k] : valueText(input[k], ''))));
      box.appendChild(field);
    });
    return box;
  }

  function firstInput(e) {
    var text = e.inputText || '';
    if (e.input && typeof e.input === 'object' && !(e.input instanceof Number)) {
      var k = Object.keys(e.input)[0];
      text = k === undefined ? '' : (typeof e.input[k] === 'string' ? e.input[k] : valueText(e.input[k], ''));
    }
    text = plainly(text.substring(0, 400).replace(/\s+/g, ' ')).trim();
    return text.length > 120 ? text.substring(0, 117) + '...' : text;
  }

  function leftOut(count) {
    var line = el('div', 'left-out', numberText(count) + ' more character' + (Number(count) === 1 ? '' : 's') + ' left out here');
    line.setAttribute('data-left', String(count));
    return line;
  }

  // ---- a session in the side panel
  var MODES = ['manual', 'acceptEdits', 'auto', 'plan', 'dontAsk'];
  var PROCEED = 'Proceed with recommendation';
  // How long the cache of a conversation lives after its last response, in seconds: an hour on a Claude
  // subscription within its usage, five minutes otherwise, each response starting it again. The
  // server reads from the responses which of the two was asked for; until one says, the shorter is
  // taken. Source: https://code.claude.com/docs/en/prompt-caching, read 2026-12-25.
  var CACHE_SHORT = 300;
  // What a message's images may be: the server's limits as well ($KrImages, $KrImageBytes and $KrImagesBytes
  // in keel-runner.ps1), which decides.
  var IMAGES_MOST = 20;
  var IMAGE_BYTES = 10485760;
  var IMAGES_BYTES = 20971520;
  var IMAGE_TYPES = ['image/png', 'image/jpeg', 'image/gif', 'image/webp'];

  // The sessions opened since the page was, by id. Each keeps its elements while another is shown, and with
  // them the text typed and the images pasted and not sent. 'talk' is the one shown.
  var talks = Object.create(null);
  var talk = null;
  var panelBody = document.getElementById('panel-body');
  var sessionBody = document.getElementById('session-body');

  function newTalk(id) {
    var t = { id: id, last: 0, doc: null, tools: Object.create(null), asks: Object.create(null), timer: null, reading: false, again: false, sending: false, top: 0, atEnd: true, lastText: null, gone: false,
      gen: '', images: [], opening: false, warned: null, againSig: '' };
    t.root = el('div', 'talk');
    t.root.setAttribute('data-session', id);

    var head = el('div', 'talk-head');
    var line = el('div', 'panel-head');
    t.title = el('h2', null, 'Session');
    t.stop = button('talk-stop', 'Stop', function () { act(t, '/api/session/interrupt', {}); });
    t.stop.title = 'stops what it is doing now; the session goes on';
    t.end = button('talk-end', 'End', function () { act(t, '/api/session/end', {}); });
    t.end.title = 'ends the session';
    var close = button('talk-close', 'Close', leavePanel);
    close.title = 'closes the panel; the session goes on';
    [t.title, t.stop, t.end, close].forEach(function (n) { line.appendChild(n); });
    head.appendChild(line);
    t.where = el('div', 'talk-where');
    head.appendChild(t.where);
    t.status = el('div', 'talk-status', 'reading');
    t.status.setAttribute('role', 'status');
    head.appendChild(t.status);
    var facts = el('div', 'talk-facts');
    function fact(name, node) {
      var f = el('span', 'fact');
      f.appendChild(document.createTextNode(name + ' '));
      node.setAttribute('data-fact', name);
      f.appendChild(node);
      facts.appendChild(f);
      return node;
    }
    t.mode = fact('mode', el('select'));
    t.mode.setAttribute('aria-label', "the session's mode");
    t.mode.addEventListener('change', function () {
      var asked = t.mode.value;
      // It shows what the session reports, so it goes back until the session says it changed.
      t.mode.value = t.doc ? t.doc.mode : '';
      act(t, '/api/session/mode', { mode: asked });
    });
    t.model = fact('model', el('span'));
    t.effort = fact('effort', el('span'));
    t.context = fact('context', el('span'));
    t.cost = fact('cost', el('span'));
    head.appendChild(facts);
    t.cache = el('div', 'talk-cache');
    head.appendChild(t.cache);
    t.servers = el('details', 'talk-servers');
    t.serversHead = el('summary');
    t.serversList = el('ul');
    t.servers.appendChild(t.serversHead);
    t.servers.appendChild(t.serversList);
    head.appendChild(t.servers);
    t.root.appendChild(head);

    var middle = el('div', 'talk-middle');
    t.log = el('div', 'talk-log');
    t.log.tabIndex = 0;
    t.log.setAttribute('role', 'log');
    t.log.setAttribute('aria-label', 'What was said');
    t.log.addEventListener('scroll', function () {
      if (talk !== t) { return; }
      t.top = t.log.scrollTop;
      t.atEnd = t.log.scrollHeight - t.log.clientHeight - t.top < 40;
      showWaitingLink(t);
    });
    middle.appendChild(t.log);
    t.toWaiting = button('to-waiting', 'Show what waits for you', function () {
      if (!t.waits) { return; }
      t.waits.scrollIntoView({ block: t.waits.offsetHeight > t.log.clientHeight ? 'start' : 'center' });
      showWaitingLink(t);
    });
    t.toWaiting.hidden = true;
    middle.appendChild(t.toWaiting);
    t.root.appendChild(middle);

    t.foot = el('div', 'talk-foot');
    t.error = el('div', 'talk-error');
    t.error.setAttribute('role', 'alert');
    t.foot.appendChild(t.error);
    t.reopen = el('div', 'talk-again');
    t.reopen.hidden = true;
    t.foot.appendChild(t.reopen);
    t.pictures = picturesOf('Images of your reply');
    t.foot.appendChild(t.pictures);
    t.box = textBox('talk-box', 'Your reply');
    wireBox(t, function () { sendBox(t); });
    t.foot.appendChild(t.box);
    var buttons = el('div', 'talk-buttons');
    t.send = button('talk-send', 'Send', function () { sendBox(t); });
    t.proceed = button('talk-proceed', PROCEED, function () { sendText(t, PROCEED, false); });
    t.proceed.hidden = true;
    buttons.appendChild(t.send);
    buttons.appendChild(t.proceed);
    buttons.appendChild(el('span', 'talk-keys', 'Enter sends, Shift+Enter starts a new line'));
    t.foot.appendChild(buttons);
    t.root.appendChild(t.foot);
    return t;
  }

  function picturesOf(label) {
    var box = el('div', 'talk-images');
    box.setAttribute('role', 'list');
    box.setAttribute('aria-label', label);
    box.hidden = true;
    return box;
  }

  // A box takes images, grows with its text, and sends on Enter.
  function wireBox(t, send) {
    // An image goes beside the text. Where the clipboard holds a text too, as a table's cells do, the text is
    // what is pasted.
    t.box.addEventListener('paste', function (e) {
      var files = Array.prototype.filter.call(e.clipboardData.files, function (f) { return f.type.indexOf('image/') === 0; });
      if (!files.length || e.clipboardData.getData('text/plain') || t.box.disabled) { return; }
      e.preventDefault();
      sayError(t, '');
      files.forEach(function (f) { addImage(t, f); });
    });
    t.box.addEventListener('input', function () { fitBox(t); });
    t.box.addEventListener('keydown', function (e) {
      if (e.key !== 'Enter' || e.shiftKey || e.isComposing || e.keyCode === 229) { return; }
      e.preventDefault();
      send();
    });
  }

  // Takes what was sent out of a box. What was typed after it stays.
  function takeSent(t, text) {
    t.box.value = t.box.value.indexOf(text) === 0 ? t.box.value.substring(text.length) : t.box.value;
    fitBox(t);
  }

  // As tall as its text, up to 40% of the panel, or of the window for one on the page.
  function fitBox(t) {
    if (t.starter) {
      if (!t.box.offsetParent) { return; }
      t.box.style.height = 'auto';
      t.box.style.height = Math.min(Math.floor(window.innerHeight * 0.4), t.box.scrollHeight + 2) + 'px';
      return;
    }
    if (talk !== t) { return; }
    t.box.style.height = 'auto';
    var most = Math.floor(panel.clientHeight * 0.4);
    t.box.style.height = Math.min(most, t.box.scrollHeight + 2) + 'px';
    if (t.atEnd) { t.log.scrollTop = t.log.scrollHeight; }
    showWaitingLink(t);
  }

  function sayError(t, text) { t.error.textContent = text || ''; }

  // ---- the images of a message
  // Kept by the page alone until they are sent: { type, size, data, ready, node }. Each is drawn small on a
  // canvas, so that the page needs no address for it.
  function addImage(t, file) {
    var no = '';
    var held = t.images.reduce(function (sum, i) { return sum + i.size; }, 0);
    if (IMAGE_TYPES.indexOf(file.type) < 0) { no = 'it is ' + file.type + ', and only png, jpeg, gif and webp are taken'; }
    else if (t.images.length >= IMAGES_MOST) { no = 'a message holds ' + IMAGES_MOST + ' images at most'; }
    else if (file.size > IMAGE_BYTES) { no = 'it is larger than ' + IMAGE_BYTES / 1048576 + ' MB'; }
    else if (held + file.size > IMAGES_BYTES) { no = 'the images of a message hold ' + IMAGES_BYTES / 1048576 + ' MB together at most'; }
    function refuse(why) { sayError(t, 'The image was not added: ' + why + '.'); }
    if (no) { refuse(no); return; }
    var image = { type: file.type, size: file.size, data: '' };
    var node = el('span', 'talk-image');
    node.setAttribute('role', 'listitem');
    var canvas = el('canvas');
    canvas.setAttribute('role', 'img');
    canvas.setAttribute('aria-label', 'image, ' + numberText(Math.ceil(file.size / 1024)) + ' KB');
    canvas.width = canvas.height = 1;
    node.appendChild(canvas);
    var remove = button('image-remove', 'Remove', function () { dropImages(t, [image]); t.box.focus({ preventScroll: true }); });
    remove.setAttribute('aria-label', 'Remove this image');
    node.appendChild(remove);
    image.node = node;
    t.images.push(image);
    t.pictures.appendChild(node);
    image.ready = Promise.all([
      new Promise(function (done, fail) {
        var reader = new FileReader();
        reader.onload = function () { image.data = reader.result.substring(reader.result.indexOf(',') + 1); done(); };
        reader.onerror = fail;
        reader.readAsDataURL(file);
      }),
      window.createImageBitmap(file).then(function (map) {
        var scale = Math.min(1, 72 / Math.max(map.width, map.height));
        canvas.width = Math.max(1, Math.round(map.width * scale));
        canvas.height = Math.max(1, Math.round(map.height * scale));
        canvas.getContext('2d').drawImage(map, 0, 0, canvas.width, canvas.height);
        map.close();
        node.setAttribute('data-drawn', '1');
        fitBox(t);
      })
    ]).then(function () { return true; }, function () { dropImages(t, [image]); refuse('it could not be read as an image'); return false; });
    showImages(t);
  }

  function dropImages(t, gone) {
    gone.forEach(function (i) { if (i.node.parentNode) { t.pictures.removeChild(i.node); } });
    t.images = t.images.filter(function (i) { return gone.indexOf(i) < 0; });
    showImages(t);
  }

  function showImages(t) {
    t.pictures.hidden = !t.images.length;
    Array.prototype.forEach.call(t.pictures.querySelectorAll('button'), function (b) { b.disabled = t.sending; });
    fitBox(t);
  }

  // One request about a session; what comes of it is read at once.
  function act(t, path, body) {
    body.id = t.id;
    sayError(t, '');
    return postJson(path, body).then(function (a) {
      if (a.status !== 200) { sayError(t, a.error); }
      readTalk(t);
      poll();
      return a;
    });
  }

  function sendText(t, text, fromBox) {
    if (t.sending) { return; }
    t.sending = true;
    var images = fromBox ? t.images.slice() : [];
    showControls(t);
    showImages(t);
    Promise.all(images.map(function (i) { return i.ready; })).then(function (read) {
      // One that could not be read is gone from the box and said; the rest waits for another press.
      if (read.indexOf(false) >= 0) { return { status: 0 }; }
      var body = { text: text };
      if (images.length) { body.images = images.map(function (i) { return { type: i.type, data: i.data }; }); }
      return act(t, '/api/session/reply', body);
    }).then(function (a) {
      t.sending = false;
      if (a.status === 200) { dropImages(t, images); } else { showImages(t); }
      if (a.status === 200 && fromBox) { takeSent(t, text); }
      showControls(t);
    });
  }

  // The reply box: an answer to the first question without one while questions wait, else a reply.
  function sendBox(t) {
    var text = t.box.value;
    if ((text.trim() === '' && !t.images.length) || t.sending || isOver(t)) { return; }
    var ask = openQuestion(t);
    if (!ask) { sendText(t, text, true); return; }
    if (t.images.length) { sayError(t, 'An answer to a question holds no image: answer it first, then send the images, or remove them.'); return; }
    var open = ask.questions.filter(function (q) { return !q.answer().length; })[0];
    if (!open) { sayError(t, 'Every question has an answer: press Answer, or clear one to answer it here.'); return; }
    open.setOwn(text);
    t.box.value = '';
    fitBox(t);
    if (ask.questions.every(function (q) { return q.answer().length; })) { ask.send(); }
    showControls(t);
  }

  function openQuestion(t) {
    if (!t.doc || t.doc.status !== 'question') { return null; }
    var ask = t.asks[t.doc.waiting[0]];
    return ask && ask.questions && !ask.sent ? ask : null;
  }

  // ---- what a session said
  function eventNode(e, cls) {
    var node = el('div', 'msg ' + cls);
    node.setAttribute('data-n', String(e.n));
    node.setAttribute('data-kind', e.kind);
    node.title = clockText(e.at);
    return node;
  }

  function noteNode(e, text, bad) {
    var node = eventNode(e, bad ? 'said bad' : 'said');
    node.textContent = text;
    return node;
  }

  function toolNode(t, e) {
    var node = eventNode(e, 'tool');
    var fold = el('details');
    var summary = el('summary');
    summary.appendChild(el('span', 'tool-name', e.name));
    summary.appendChild(document.createTextNode(' '));
    summary.appendChild(el('span', 'tool-first', firstInput(e)));
    var state = el('span', 'tool-state', '');
    summary.appendChild(state);
    fold.appendChild(summary);
    fold.appendChild(e.inputText !== undefined ? el('pre', 'input', plainly(e.inputText)) : inputBox(e.input));
    if (e.left) { fold.appendChild(leftOut(e.left)); }
    var inside = el('div', 'tool-inside');
    fold.appendChild(inside);
    node.appendChild(fold);
    t.tools[e.tool] = { inside: inside, state: state };
    return node;
  }

  function resultNode(e) {
    var node = eventNode(e, 'result' + (e.failed ? ' bad' : ''));
    node.appendChild(el('div', 'result-word', e.failed ? 'it failed:' : 'its result:'));
    node.appendChild(el('pre', null, e.text));
    if (e.left > 0) { node.appendChild(leftOut(e.left)); }
    return node;
  }

  // A request that waits: its card, and what sends the answer.
  function askNode(t, e) {
    var node = eventNode(e, 'ask');
    node.setAttribute('data-request', e.request);
    var ask = { node: node, name: e.name, kind: e.kind, sent: false, questions: null };
    t.asks[e.request] = ask;
    var controls = el('div', 'ask-controls');
    var error = el('div', 'ask-error');
    error.setAttribute('role', 'alert');
    ask.controls = controls;
    function answer(body) {
      if (ask.sent) { return; }
      ask.sent = true;
      lock(true);
      error.textContent = '';
      body.request = e.request;
      act(t, '/api/session/answer', body).then(function (a) {
        if (a.status === 200) { return; }
        sayError(t, '');
        ask.sent = false;
        lock(false);
        error.textContent = a.error;
        showControls(t);
      });
    }
    function lock(on) { Array.prototype.forEach.call(controls.querySelectorAll('button, input, .words'), function (c) { c.disabled = on; }); }

    if (e.kind === 'permission') {
      node.appendChild(el('div', 'ask-title', 'It asks to use ' + e.name));
      if (e.about) { node.appendChild(el('div', 'ask-about', plainly(e.about))); }
      node.appendChild(inputBox(e.input));
      var words = textBox('ask-words', 'What to say when you deny it');
      words.placeholder = 'why not (optional)';
      controls.appendChild(button('ask-allow', 'Allow', function () { answer({ allow: true }); }));
      controls.appendChild(button('ask-deny', 'Deny', function () { answer({ allow: false, message: words.value }); }));
      controls.appendChild(words);
      controls.appendChild(el('div', 'ask-note', 'Deny refuses this one request. It does not steer the session, which may try another way: press Stop and reply to do that.'));
    } else {
      ask.questions = ((e.input && e.input.questions) || []).map(function (q, at) { return questionBox(t, controls, e.request + '-' + at, q); });
      ask.send = function () {
        var answers = {};
        var missing = ask.questions.filter(function (q) { return !q.answer().length; });
        if (missing.length) { error.textContent = 'There is no answer yet to: ' + missing[0].text; return; }
        ask.questions.forEach(function (q) { answers[q.text] = q.answer(); });
        answer({ allow: true, answers: answers });
      };
      controls.appendChild(button('ask-answer', 'Answer', ask.send));
    }
    controls.appendChild(error);
    node.appendChild(controls);
    return node;
  }

  // One question: its choices and a box for one's own words. Where one answer is taken, writing clears
  // the choice and choosing clears the words, so that what shows is what is sent.
  function questionBox(t, controls, name, q) {
    var set = el('fieldset', 'question');
    set.setAttribute('data-question', q.question);
    set.appendChild(el('legend', null, q.question));
    var inputs = [];
    var own = textBox('own-words', 'Your own words for: ' + q.question);
    own.placeholder = q.multiSelect ? 'and in your own words' : 'or in your own words';
    (q.options || []).forEach(function (o) {
      var label = el('label', 'option');
      var input = el('input');
      input.type = q.multiSelect ? 'checkbox' : 'radio';
      input.autocomplete = 'off';
      input.name = name;
      input.value = o.label;
      input.addEventListener('change', function () { if (!q.multiSelect) { own.value = ''; } showControls(t); });
      inputs.push(input);
      label.appendChild(input);
      label.appendChild(el('span', 'option-label', o.label));
      if (o.description) { label.appendChild(el('span', 'option-about', o.description)); }
      if (typeof o.preview === 'string' && o.preview) { label.appendChild(el('pre', null, o.preview)); }
      set.appendChild(label);
    });
    function wrote() { if (!q.multiSelect && own.value.trim()) { inputs.forEach(function (x) { x.checked = false; }); } showControls(t); }
    own.addEventListener('input', wrote);
    set.appendChild(own);
    controls.appendChild(set);
    return {
      text: q.question,
      answer: function () {
        var out = inputs.filter(function (x) { return x.checked; }).map(function (x) { return x.value; });
        if (own.value.trim()) { out.push(own.value); }
        return out;
      },
      setOwn: function (text) { own.value = text; wrote(); }
    };
  }

  function answeredNode(t, e) {
    var node = eventNode(e, 'answered');
    if (e.answers) {
      Object.keys(e.answers).forEach(function (q) {
        var line = el('div', null, q + ' ');
        line.appendChild(el('strong', null, e.answers[q]));
        node.appendChild(line);
      });
    } else { node.textContent = e.allowed ? 'You allowed it.' : 'You denied it: ' + e.message; }
    return node;
  }

  function endedText(e) {
    if (e.error) { return 'The session ended by itself: ' + e.error; }
    if (e.stopped) { return 'The session was stopped: it had not ended 10 s after you asked.'; }
    return e.asked ? 'You ended the session.' : 'The session ended by itself.';
  }

  function addEvent(t, e) {
    var node = null;
    var ask = e.request ? t.asks[e.request] : null;
    var into = e.parent && t.tools[e.parent] ? t.tools[e.parent].inside : t.log;
    switch (e.kind) {
      case 'sent':
        node = eventNode(e, 'sent');
        node.textContent = e.text;
        if (e.images) {
          var withImages = el('div', 'sent-images', 'with ' + countText(Number(e.images), 'image'));
          withImages.setAttribute('data-images', String(e.images));
          node.appendChild(withImages);
        }
        break;
      case 'text':
        node = eventNode(e, 'text');
        node.appendChild(markdown(e.text));
        if (into === t.log) { t.lastText = node; }
        break;
      case 'inserted':
        node = eventNode(e, 'inserted');
        node.appendChild(el('details'));
        node.firstChild.appendChild(el('summary', null, 'text put in by Claude Code, ' + numberText(e.text.length) + ' characters'));
        node.firstChild.appendChild(el('pre', null, e.text));
        break;
      case 'tool': node = toolNode(t, e); break;
      case 'tool-result':
        node = resultNode(e);
        if (t.tools[e.tool]) {
          into = t.tools[e.tool].inside;
          t.tools[e.tool].state.textContent = e.failed ? ' failed' : '';
        }
        break;
      case 'permission': case 'question': node = askNode(t, e); break;
      case 'answered':
        node = answeredNode(t, e);
        if (ask) { ask.sent = true; ask.node.removeChild(ask.controls); ask.node.setAttribute('data-answered', '1'); into = ask.node; }
        break;
      case 'withdrawn':
        node = noteNode(e, 'Its request' + (ask ? (ask.kind === 'question' ? ' for an answer' : ' to use ' + ask.name) : '') + ' was withdrawn.');
        if (ask) { ask.sent = true; ask.node.parentNode.removeChild(ask.node); }
        break;
      case 'mode': node = noteNode(e, 'The mode is now ' + e.mode + '.'); break;
      case 'result': if (e.failed) { node = noteNode(e, 'The turn ended early' + (e.error ? ': ' + e.error : '.'), true); } break;
      case 'compacted': node = noteNode(e, 'The conversation was shortened here to make room.'); break;
      case 'resumed': node = noteNode(e, 'The session was reopened here.'); break;
      case 'ended': node = noteNode(e, endedText(e), !!e.error); break;
      default: node = noteNode(e, e.text || e.kind);
    }
    if (node) { into.appendChild(node); }
  }

  // ---- what stands around the conversation
  function cacheLine(doc, now) {
    if (!doc.lastResponseAt) { return { state: 'none', text: 'No response yet, so nothing is cached.' }; }
    var known = !!doc.cacheSeconds;
    var seconds = known ? Number(doc.cacheSeconds) : CACHE_SHORT;
    var until = Date.parse(doc.lastResponseAt) + seconds * 1000;
    var warm = now < until;
    return {
      state: warm ? 'warm' : 'cold',
      text: 'Cache probably ' + (warm ? 'warm until ' : 'cold since ') + clockText(until) + ', ' +
        (seconds === 3600 ? 'one hour' : 'five minutes') + ' after the last response' + (known ? '.' : ' (assumed).') +
        (warm ? '' : ' The next reply reads the whole conversation at full price.')
    };
  }

  function showCache(t) {
    if (!t.doc) { return; }
    var line = cacheLine(t.doc, Date.now());
    t.cache.setAttribute('data-cache', line.state);
    if (t.cache.textContent !== line.text) { t.cache.textContent = line.text; }
  }

  function showHead(t) {
    var doc = t.doc;
    var owner = ((overview && overview.projects) || []).filter(function (p) { return p.ref === doc.ref; })[0];
    t.title.textContent = sessionTitle(doc);
    clear(t.where);
    if (doc.project) { t.where.appendChild(el('span', 'talk-project', doc.project)); }
    if (owner && owner.quarantine) { t.where.appendChild(el('span', 'badge-quarantine', 'quarantine')); }
    t.where.appendChild(el('span', 'talk-since', 'started ' + dayText(dayOf(doc.startedAt), true) + ' ' + clockText(doc.startedAt)));
    var said = doc.ending ? 'ending' : (doc.status === 'stopped' ? doc.said : STATUS_TEXT[doc.status] || doc.status);
    if (t.status.textContent !== said) { t.status.textContent = said; }
    t.status.setAttribute('data-status', doc.status);
    var modes = MODES.concat(MODES.indexOf(doc.mode) < 0 ? [doc.mode] : []).join(' ');
    if (t.modesShown !== modes) {
      t.modesShown = modes;
      clear(t.mode);
      modes.split(' ').forEach(function (m) {
        var o = el('option', null, m || 'not said yet');
        o.value = m;
        o.disabled = MODES.indexOf(m) < 0;
        t.mode.appendChild(o);
      });
    }
    t.mode.value = doc.mode;
    t.model.textContent = doc.model || doc.chosen.model || 'not said yet';
    t.effort.textContent = doc.chosen.effort || (doc.status === 'stopped' ? 'not known' : 'my settings');
    t.context.textContent = doc.context === null ? 'not known yet' : numberText(doc.context) + (doc.window ? ' of ' + numberText(doc.window) : '') + ' tokens';
    t.cost.textContent = doc.cost === null ? 'not known yet' : moneyText(Number(doc.cost));
    t.cost.setAttribute('data-cost', doc.cost === null ? '' : String(doc.cost));
    t.cost.title = 'at list price, not the amount billed';
    var off = doc.servers.filter(function (s) { return s.status !== 'connected'; }).length;
    var servers = JSON.stringify(doc.servers);
    if (t.serversShown !== servers) {
      t.serversShown = servers;
      t.servers.hidden = !doc.servers.length;
      t.serversHead.textContent = countText(doc.servers.length, 'MCP server') + (off ? ', ' + off + ' not connected' : ', all connected');
      clear(t.serversList);
      doc.servers.forEach(function (s) {
        var li = el('li', null, s.name + ': ' + s.status);
        li.setAttribute('data-server', s.name);
        li.setAttribute('data-status', s.status);
        t.serversList.appendChild(li);
      });
    }
    showCache(t);
  }

  function isOver(t) { return !t.doc || !!t.doc.ended || t.doc.ending || t.doc.status === 'stopped' || t.gone; }

  // Reopen, or why not, under a session that stopped or ended.
  function showAgain(t) {
    var reopen = (isOver(t) && !t.gone && t.doc && t.doc.reopen) || null;
    if (!reopen || !reopen.can) { t.warned = null; }
    var sig = JSON.stringify([reopen, t.opening, t.warned]);
    if (t.againSig === sig) { return; }
    t.againSig = sig;
    clear(t.reopen);
    t.reopen.hidden = !reopen;
    if (!reopen) { return; }
    if (t.warned) {
      t.reopen.appendChild(openWarning(t.warned, 'Reopen', function () { reopenTalk(t, true); }, function () { t.warned = null; showAgain(t); }));
      t.reopen.querySelector('.act-anyway').disabled = t.opening;
    } else if (reopen.can) {
      var go = button('talk-reopen', t.opening ? 'Reopening' : 'Reopen', function () { reopenTalk(t, false); });
      go.disabled = t.opening;
      t.reopen.appendChild(go);
      t.reopen.appendChild(el('span', 'talk-keys', 'It goes on in the same conversation, with the mode, model and effort chosen above; nothing is sent to it.'));
    } else {
      var not = el('span', 'talk-not', 'It cannot be reopened: ' + reopen.why + '.');
      not.setAttribute('data-not-reopened', reopen.kind);
      t.reopen.appendChild(not);
    }
  }

  function reopenTalk(t, confirm) {
    if (t.opening) { return; }
    t.opening = true;
    sayError(t, '');
    showAgain(t);
    askReopen(t.id, confirm, function (a) {
      t.opening = false;
      t.warned = a.doc.kind === 'open' ? a.doc.open : null;
      if (a.status !== 200 && !t.warned) { sayError(t, a.error); }
      showAgain(t);
      if (a.status === 200) { t.toBox = true; }
      readTalk(t);
      poll();
    });
  }

  function showControls(t) {
    var doc = t.doc;
    var over = isOver(t);
    showAgain(t);
    t.stop.hidden = over || doc.status === 'reply';
    t.end.hidden = over;
    t.mode.disabled = over;
    t.box.disabled = over;
    t.send.disabled = over || t.sending;
    t.proceed.hidden = over || doc.status !== 'reply';
    t.proceed.disabled = t.sending;
    var hint = 'Write a reply';
    if (over) { hint = t.gone || (doc && !doc.ending) ? (doc && doc.reopen && doc.reopen.can ? 'Reopen the session to write to it' : 'The session has ended') : ''; }
    else if (openQuestion(t)) {
      var open = openQuestion(t).questions.filter(function (q) { return !q.answer().length; })[0];
      hint = open ? 'Answer: ' + open.text : 'Every question has an answer: press Answer';
    } else if (doc.status !== 'reply') { hint = 'Write a message; it is read when the session gets to it'; }
    t.box.placeholder = hint;
  }

  // Marks the message that waits: the oldest request, or the last text where a reply is waited on.
  function showWaiting(t) {
    var node = null;
    if (t.doc.status === 'reply') { node = t.lastText; }
    else if (WAITS[t.doc.status] && t.asks[t.doc.waiting[0]]) { node = t.asks[t.doc.waiting[0]].node; }
    if (t.waits !== node) {
      if (t.waits) { t.waits.removeAttribute('data-waits'); }
      if (node) { node.setAttribute('data-waits', '1'); }
      t.waits = node;
    }
    showWaitingLink(t);
  }

  function showWaitingLink(t) {
    if (talk !== t || !t.waits) { t.toWaiting.hidden = true; return; }
    var a = t.waits.getBoundingClientRect(); var b = t.log.getBoundingClientRect();
    var seen = Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top);
    t.toWaiting.hidden = seen >= Math.min(a.height, 24);
  }

  // The server counts what a session said anew when it is reopened or its transcript is read from its start;
  // 'gen' says which count an answer belongs to, and with another one the conversation is drawn again.
  function startOver(t, gen) {
    if (t.gen) {
      clear(t.log);
      t.last = 0;
      t.tools = Object.create(null);
      t.asks = Object.create(null);
      t.lastText = null;
      t.waits = null;
    }
    t.gen = gen;
  }

  // Reads what a session said since the last reading, and again while its panel is open.
  function readTalk(t) {
    if (t.timer) { window.clearTimeout(t.timer); t.timer = null; }
    if (talk !== t || !key) { return; }
    if (t.reading) { t.again = true; return; }
    t.reading = true;
    postJson('/api/session/read', { id: t.id, since: t.last, gen: t.gen }).then(function (a) {
      t.reading = false;
      var wait = 2000;
      if (a.status === 200) {
        if (t.unread) { t.unread = false; sayError(t, ''); }
        var end = t.atEnd;
        t.doc = a.doc;
        if (a.doc.gen !== t.gen) { startOver(t, a.doc.gen); }
        a.doc.events.forEach(function (e) {
          if (e.n <= t.last) { return; }
          t.last = e.n;
          addEvent(t, e);
        });
        showHead(t);
        showControls(t);
        if (talk === t && end) { t.log.scrollTop = t.log.scrollHeight; }
        showWaiting(t);
        if (t.toBox && !isOver(t)) { t.toBox = false; if (talk === t) { t.box.focus({ preventScroll: true }); } }
        // One that is over is read on: whether it may be reopened can change.
        if (isOver(t) ? (a.doc.ending || (a.doc.reopen && a.doc.reopen.kind === 'reading')) : a.doc.status !== 'reply') { wait = 700; }
      } else {
        sayError(t, a.error);
        t.unread = true;
        if (a.status === 404) {
          t.gone = true;
          t.status.textContent = 'not running here';
          t.status.setAttribute('data-status', 'gone');
          sayError(t, 'This dashboard runs no such session, and its list of the sessions it started does not hold it.');
          showControls(t);
          return;
        }
      }
      if (t.again) { t.again = false; wait = 0; }
      if (talk === t) { t.timer = window.setTimeout(function () { readTalk(t); }, wait); }
    });
  }

  function openTalk(id) {
    if (talk && talk.id === id) { return; }
    closeTalk();
    panelToken++;
    panelFor = '';
    panel.removeAttribute('data-phase');
    talk = talks[id] = talks[id] || newTalk(id);
    panel.setAttribute('data-session', id);
    panel.setAttribute('aria-label', 'Session');
    panelBody.hidden = true;
    sessionBody.hidden = false;
    sessionBody.appendChild(talk.root);
    panel.hidden = false;
    fitBox(talk);
    talk.log.scrollTop = talk.atEnd ? talk.log.scrollHeight : talk.top;
    showControls(talk);
    showWaitingLink(talk);
    talk.box.focus({ preventScroll: true });
    readTalk(talk);
  }

  // Takes a session out of the panel. Nothing is sent: it goes on, and what was typed is kept.
  function closeTalk() {
    if (!talk) { return; }
    var t = talk;
    talk = null;
    if (t.timer) { window.clearTimeout(t.timer); t.timer = null; }
    sessionBody.removeChild(t.root);
    sessionBody.hidden = true;
    panel.removeAttribute('data-session');
    panel.setAttribute('aria-label', 'Phase');
  }

  // ---- the menu shown or hidden
  function setMenu(shown) {
    menu.hidden = !shown;
    layout.classList.toggle('menu-closed', !shown);
    menuToggle.setAttribute('aria-expanded', shown ? 'true' : 'false');
    menuToggle.textContent = shown ? 'Hide projects' : 'Show projects';
  }

  // ---- reading the server
  function showRoute() {
    var route = currentRoute();
    home.hidden = !!route.p;
    project.hidden = !route.p;
    if (!route.p) { leaveProject(); }
    if (route.s) { openTalk(route.s); } else if (!route.p) { closePanel(); }
  }

  function leaveProject() {
    projectData = null;
    projectSig = '';
    view = null;
    sessions = { name: '', mark: '', doc: null };
    clear(project);
  }

  function getJson(url) {
    return window.fetch(url, { headers: { 'X-Keel-Key': key }, cache: 'no-store' }).then(function (r) {
      if (r.status === 403) { throw new Error('the server refused the key: open the address it printed again'); }
      if (!r.ok) { throw new Error('the server answered ' + r.status + ' for ' + url.split('?')[0]); }
      return r.json();
    });
  }

  // Reads a project's session records again when their mark moved. One that cannot be read leaves
  // the records of the reading before, and the page is drawn with those.
  function loadSessions(data) {
    var mark = (data.sessions && data.sessions.mark) || '';
    if (sessions.name === data.name && sessions.mark === mark) { return Promise.resolve(null); }
    if (sessions.name !== data.name || !mark) { sessions = { name: data.name, mark: '', doc: null }; }
    if (!mark) { return Promise.resolve(null); }
    return getJson('/api/sessions?name=' + encodeURIComponent(data.ref)).then(function (doc) {
      if (sessions.name === data.name) { sessions = { name: data.name, mark: mark, doc: doc }; }
      return null;
    }).catch(function (err) { return err; });
  }

  function pollProject() {
    var route = currentRoute();
    if (!route.p) { return Promise.resolve(); }
    var data = null;
    return getJson('/api/project?name=' + encodeURIComponent(route.p)).then(function (answer) {
      if (currentRoute().p !== route.p) { return null; }
      data = answer;
      return loadSessions(answer);
    }).then(function (failed) {
      if (!data || currentRoute().p !== route.p) { return; }
      var copy = JSON.parse(JSON.stringify(data));
      delete copy.at;
      var sig = sessions.mark + JSON.stringify(copy);
      var changed = sig !== projectSig;
      if (changed) {
        projectSig = sig;
        projectData = data;
        renderProject(data);
      }
      // The address holds the project's ref: a name typed or kept from before a project had a code is
      // replaced by the code, and a code by the name once the project has none.
      if (route.p !== data.ref) { replaceRoute({ p: data.ref, ph: currentRoute().ph, s: currentRoute().s }); }
      var now = currentRoute();
      if (now.s) { openTalk(now.s); } else if (now.ph) { openPanel(now.p, now.ph, changed); } else { closePanel(); }
      if (failed) { throw failed; }
    });
  }

  var pollTimer = null;
  function poll() {
    if (pollTimer) { window.clearTimeout(pollTimer); pollTimer = null; }
    if (!key) {
      setStatus('No key: open the address the server printed, which ends in #k=...', true);
      return;
    }
    var before = changes.seq;
    getJson('/api/overview')
      .then(function (data) {
        var projects = data.projects || [];
        if (changes.open || changes.seq !== before) { return pollProject(); }
        overview = data;
        forgetQuarantined(projects);
        renderMenu(projects);
        renderHome(projects);
        drawControls();
        loadStops();
        setStatus(data.listError ? data.listError : 'updated ' + timeText(data.at), !!data.listError);
        return pollProject();
      })
      .catch(function (err) { setStatus(String(err.message || err), true); })
      .then(function () {
        // One asked for while another ran leaves one timer, not two.
        if (pollTimer) { window.clearTimeout(pollTimer); }
        pollTimer = window.setTimeout(poll, 2000);
      });
  }

  refreshButton.addEventListener('click', function () {
    if (!key) { return; }
    refreshButton.disabled = true;
    window.fetch('/api/refresh', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'X-Keel-Key': key },
      body: '{}',
      cache: 'no-store'
    })
      .then(function (r) { setStatus(r.ok ? 'reading the remotes now' : 'the server answered ' + r.status, !r.ok); })
      .catch(function (err) { setStatus(String(err.message || err), true); })
      .then(function () { refreshButton.disabled = false; });
  });

  panelClose.addEventListener('click', leavePanel);

  window.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && moving) { endMove(false); return; }
    if (e.key === 'Escape' && !e.isComposing && (currentRoute().ph || currentRoute().s)) { leavePanel(); }
  });

  // The panel's left edge, dragged.
  var drag = null;
  panelEdge.addEventListener('pointerdown', function (e) {
    if (e.button !== 0) { return; }
    e.preventDefault();
    drag = { x: e.clientX, from: panel.getBoundingClientRect().width, width: 0 };
    panelEdge.setPointerCapture(e.pointerId);
  });
  panelEdge.addEventListener('pointermove', function (e) {
    if (drag) { drag.width = setPanelWidth(drag.from + drag.x - e.clientX); }
  });
  function endDrag() {
    if (drag && drag.width) { keep(WIDTH_NAME, String(drag.width)); redrawArrows(); }
    drag = null;
  }
  panelEdge.addEventListener('pointerup', endDrag);
  panelEdge.addEventListener('pointercancel', endDrag);

  menuToggle.addEventListener('click', function () {
    var shown = menu.hidden;
    setMenu(shown);
    keep(MENU_NAME, shown ? 'shown' : 'hidden');
    redrawArrows();
  });

  window.addEventListener('hashchange', function () {
    var took = takeKey();
    var before = projectData ? projectData.ref : '';
    var route = currentRoute();
    if (route.p !== before) { leaveProject(); closePanel(); }
    showRoute();
    // A server that was started again holds none of the choices read before, and another list perhaps.
    if (took) { askChoices(); }
    if (key) { poll(); }
  });

  // The panel and the page below the top bar take the height that is left; the bar wraps in a narrow window.
  function measureTop() { document.documentElement.style.setProperty('--top', document.getElementById('top').offsetHeight + 'px'); }
  window.addEventListener('resize', function () { measureTop(); redrawArrows(); if (talk) { fitBox(talk); } Object.keys(freeParts).forEach(function (k) { fitBox(freeParts[k]); }); });
  // The cache line goes cold by the clock, also once a session that ended is read no more.
  window.setInterval(function () { if (talk) { showCache(talk); } }, 5000);

  // The schemes to choose from.
  var schemeSelect = document.getElementById('scheme');
  [['', 'as this computer']].concat(SCHEMES).forEach(function (s) {
    var option = el('option', null, s[1]);
    option.value = s[0];
    schemeSelect.appendChild(option);
  });
  schemeSelect.value = scheme;
  schemeSelect.addEventListener('change', function () {
    scheme = schemeSelect.value;
    keep(SCHEME_NAME, scheme);
    showScheme();
    measureTop();
  });

  setMenu(readKept(MENU_NAME) !== 'hidden');
  var keptWidth = Number(readKept(WIDTH_NAME));
  if (keptWidth > 0) { panel.style.width = keptWidth + 'px'; }
  measureTop();
  buildChoices();
  drawChoices();
  showRoute();
  askChoices();
  poll();
}());
