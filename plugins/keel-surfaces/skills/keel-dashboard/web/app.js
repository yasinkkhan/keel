// keel dashboard page. Plain JavaScript, no library.
//
// Every text from a project (titles, scopes, the lines the state tool prints, prompts and plans) is
// put on the page with textContent or a text node, never parsed as HTML. The arrows are SVG
// elements made with createElementNS. Every listener is attached to the one element it serves,
// never delegated from a container, and nothing on the page starts, stops or answers anything.
//
// An address names a project by the 'ref' the server gives it: its name, or a code where its
// quarantine is on or could not be read, because the browser keeps every address it opens. What
// the page itself keeps in the browser is the key (for the tab), whether the menu is shown, the
// side panel's width, and which headings are folded in each project whose ref is its name. The
// folds of any other project are held by this page alone and go when it closes.
//
// What the sessions did and cost comes from the server's session records: ids, times, counts and
// money. They hold no text of a conversation, so none can be shown. A gate's verdict is always the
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
    'unexplained': 'not named next'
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
    if (route.p && route.ph) { parts.push('ph=' + encodeURIComponent(route.ph)); }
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
    replaceRoute({ p: f.p, ph: f.ph });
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
    return { p: f.p || '', ph: f.ph || '' };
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

  // ---- the menu and the home list
  function renderMenu(projects) {
    clear(menu);
    var list = el('ul', 'projects');
    projects.forEach(function (p) {
      var li = el('li', 'project');
      li.setAttribute('data-project', p.name);
      li.setAttribute('data-open', p.concluded ? 'concluded' : 'open');
      li.setAttribute('data-missing', p.rootExists ? '0' : '1');
      li.setAttribute('data-quarantine', p.quarantine ? '1' : '0');
      li.setAttribute('data-count', String(p.count));
      li.setAttribute('data-updated', p.updated || '');
      li.setAttribute('data-local-read', p.localReadAt || '');
      li.setAttribute('data-remote-read', p.remoteReadAt || '');

      var head = el('a', 'name', p.name);
      head.href = fragmentOf({ p: p.ref });
      li.appendChild(head);
      var count = el('span', 'count', p.count);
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
      list.appendChild(li);
    });
    menu.appendChild(list);
  }

  function entryItem(projectName, e) {
    var li = el('li', 'entry');
    li.setAttribute('data-project', projectName);
    li.setAttribute('data-kind', e.kind);
    li.setAttribute('data-remote', e.remote ? '1' : '0');
    li.appendChild(el('span', 'lines', (e.lines || []).join('\n')));
    if (e.remote) { li.appendChild(el('span', 'read-at', 'read at ' + timeText(e.readAt))); }
    return li;
  }

  function renderHome(projects) {
    clear(homeList);
    var shown = 0;
    projects.forEach(function (p) {
      var entries = p.entries || [];
      var human = p.human || [];
      if (entries.length === 0 && human.length === 0) { return; }
      var group = el('li', 'group');
      group.id = 'group-' + encodeURIComponent(p.name);
      group.setAttribute('data-project', p.name);
      group.appendChild(el('h3', 'group-name', p.name));
      var items = el('ul', 'entries');
      entries.forEach(function (e) {
        items.appendChild(entryItem(p.name, e));
        shown++;
      });
      human.forEach(function (h) {
        var li = entryItem(p.name, { kind: 'human-gate', lines: [h.id + ' is at the human gate - ' + h.wsTitle + ': ' + h.scope], remote: false });
        li.classList.add('human');
        li.setAttribute('data-phase', h.id);
        items.appendChild(li);
        shown++;
      });
      group.appendChild(items);
      homeList.appendChild(group);
    });
    if (shown === 0) {
      homeList.appendChild(el('li', 'nothing', 'Nothing needs you.'));
    }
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
    // A workstream need names the workstream first, then what it needs.
    if (r.kind === 'workstream-need' && r.ids && r.ids.length > 1) {
      return 'its workstream ' + r.ids[0] + ' needs ' + r.ids.slice(1).join(', ');
    }
    var label = REASON_LABEL[r.kind] || r.kind;
    return (r.ids && r.ids.length) ? label + ' ' + r.ids.join(', ') : label;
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
      if (e.target.closest('a, button, details') || String(window.getSelection())) { return; }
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

  // What is named next: this person's item, each other person's, and what nobody owns.
  function nextItems(v) {
    var nx = el('ul', 'next-items');
    nx.id = 'next-items';
    var m = v.m;
    if (m.next && m.next.id) {
      var mine = el('li', 'yours');
      addLinked(v, mine, ((v.shared && v.me) ? 'your next: ' : 'next: ') + m.next.id + (m.next.kind && m.next.kind !== 'phase' ? ' (' + m.next.kind + ')' : ''), [m.next.id]);
      mine.setAttribute('data-id', m.next.id);
      nx.appendChild(mine);
    } else {
      nx.appendChild(el('li', 'nothing', 'Nothing is named next.'));
    }
    (m.others || []).forEach(function (o) {
      var li = el('li', 'other', (o.name || o.person) + ': ');
      addLinked(v, li, o.text, o.ids || []);
      li.setAttribute('data-person', o.person);
      nx.appendChild(li);
    });
    (m.unowned || []).forEach(function (u) {
      var li = el('li', 'unowned', 'unowned: ');
      addLinked(v, li, u.text, [u.id]);
      li.setAttribute('data-id', u.id);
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
    clear(project);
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
    project.appendChild(head);

    project.appendChild(el('h3', null, 'Needs you'));
    var att = el('ul', 'entries');
    att.id = 'project-attention';
    (data.entries || []).forEach(function (e) { att.appendChild(entryItem(data.name, e)); });
    if (!(data.entries || []).length) { att.appendChild(el('li', 'nothing', 'Nothing needs you here.')); }
    project.appendChild(att);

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
    panel.hidden = false;
    panel.setAttribute('data-phase', phaseId);
    document.getElementById('panel-id').textContent = phaseId;
    var ph = findPhase(phaseId);
    document.getElementById('panel-scope').textContent = ph ? ph.scope : 'This phase is not in the project\'s last report.';
    var link = document.getElementById('panel-link');
    link.href = fragmentOf({ p: ref, ph: phaseId });
    if (refetch) {
      var token = panelToken;
      fetchDoc(ref, phaseId, 'prompt', token, promptBox, 'No prompt file.');
      fetchDoc(ref, phaseId, 'plan', token, planBox, 'No plan.md yet.');
    }
  }

  function closePanel() {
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
    if (!route.p) { closePanel(); leaveProject(); }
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
      if (route.p !== data.ref) { replaceRoute({ p: data.ref, ph: currentRoute().ph }); }
      var now = currentRoute();
      if (now.ph) { openPanel(now.p, now.ph, changed); } else { closePanel(); }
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
    getJson('/api/overview')
      .then(function (data) {
        var projects = data.projects || [];
        forgetQuarantined(projects);
        renderMenu(projects);
        renderHome(projects);
        setStatus(data.listError ? data.listError : 'updated ' + timeText(data.at), !!data.listError);
        return pollProject();
      })
      .catch(function (err) { setStatus(String(err.message || err), true); })
      .then(function () { pollTimer = window.setTimeout(poll, 2000); });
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
    if (e.key === 'Escape' && currentRoute().ph) { leavePanel(); }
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
    takeKey();
    var before = projectData ? projectData.ref : '';
    showRoute();
    var route = currentRoute();
    if (route.p !== before) { leaveProject(); closePanel(); }
    if (key) { poll(); }
  });

  window.addEventListener('resize', redrawArrows);

  setMenu(readKept(MENU_NAME) !== 'hidden');
  var keptWidth = Number(readKept(WIDTH_NAME));
  if (keptWidth > 0) { panel.style.width = keptWidth + 'px'; }
  showRoute();
  poll();
}());
