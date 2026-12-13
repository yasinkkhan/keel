// keel dashboard page. Plain JavaScript, no library.
//
// Every text from a project (titles, scopes, the lines the state tool prints, prompts and plans) is
// put on the page with textContent or a text node, never parsed as HTML. The arrows are SVG
// elements made with createElementNS. Every listener is attached to the one element it serves,
// never delegated from a container, and nothing on the page starts, stops or answers anything.
//
// keel-dashboard static marker: kdstatic-5e1f0c2a. The server sends this file with no-cache and
// never puts this string in an API response; the dashboard suite looks for it in the browser's
// cache as the control for its no-store check.
'use strict';

(function () {
  var KEY_NAME = 'keel-dashboard-key';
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

  var key = '';
  var first = parseFragment(window.location.hash);
  if (/^[0-9a-f]{64}$/.test(first.k || '')) {
    key = first.k;
    try { window.sessionStorage.setItem(KEY_NAME, key); } catch (e) { /* storage off: the key lives in this page only */ }
    window.history.replaceState(null, '', window.location.pathname + fragmentOf({ p: first.p, ph: first.ph }));
  } else {
    try { key = window.sessionStorage.getItem(KEY_NAME) || ''; } catch (e) { key = ''; }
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

  function phaseLink(projectName, phaseId) {
    var a = el('a', 'phase-link', phaseId);
    a.href = fragmentOf({ p: projectName, ph: phaseId });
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
      head.href = fragmentOf({ p: p.name });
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

  function addNextMarks(v, node, id) {
    if (v.yourNext && v.yourNext === id) {
      node.setAttribute('data-your-next', '1');
      node.appendChild(el('span', 'mark-next', (v.shared && v.me) ? 'your next' : 'next'));
    }
    var theirs = v.nextOf[id] || [];
    if (theirs.length) {
      node.setAttribute('data-next-of', theirs.map(function (o) { return o.person; }).join(' '));
      theirs.forEach(function (o) { node.appendChild(el('span', 'mark-next-of', 'next for ' + (o.name || o.person))); });
    }
  }

  function phaseLine(v, projectName, ph) {
    var li = el('li', 'phase');
    li.setAttribute('data-phase', ph.id);
    li.setAttribute('data-stage', ph.stage);
    li.setAttribute('data-kind', ph.kind || 'deliver');
    li.setAttribute('data-owner', ph.owner || '');
    if (FINISHED[ph.stage]) { li.setAttribute('data-finished', '1'); }
    li.appendChild(phaseLink(projectName, ph.id));
    li.appendChild(el('span', 'short', shortName(ph.scope)));
    li.appendChild(el('span', 'stage', ph.stage));
    if (ph.kind === 'plan') { li.appendChild(el('span', 'badge-kind', 'plan')); }
    if (ph.kind === 'replan') { li.appendChild(el('span', 'badge-kind', 're-plan')); }
    var gates = el('span', 'gates');
    GATES.forEach(function (g) {
      var verdict = (ph.verdicts && ph.verdicts[g]) || '';
      var mark = el('span', 'gate', verdict ? verdict.charAt(0) : '.');
      mark.setAttribute('data-gate', g);
      mark.setAttribute('data-verdict', verdict);
      mark.title = g + ': ' + (verdict || 'not recorded');
      gates.appendChild(mark);
    });
    li.appendChild(gates);
    if (v.shared && ph.owner) { li.appendChild(el('span', 'owner', 'owned by ' + personText(v, ph.owner))); }
    if (ph.stage === 'handed-over' && ph.handedOverTo) { li.appendChild(el('span', 'handed', '-> ' + ph.handedOverTo)); }
    if (ph.continues) { li.appendChild(el('span', 'continues', 'continues ' + ph.continues)); }
    addNextMarks(v, li, ph.id);
    var u = v.unfinished[ph.id];
    if (u && u.reasons && u.reasons.length) {
      var rs = el('span', 'reasons');
      u.reasons.forEach(function (r) {
        var s = el('span', 'reason', reasonText(r));
        s.setAttribute('data-reason', r.kind);
        rs.appendChild(s);
      });
      li.appendChild(rs);
    }
    return li;
  }

  function renderGoals(v, box) {
    box.appendChild(el('h3', null, 'Goals'));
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
    box.appendChild(list);
  }

  function renderNodes(v, projectName, parent, list) {
    (v.children[parent] || []).forEach(function (n) {
      var li = el('li', 'node');
      li.setAttribute('data-node', n.id);
      li.setAttribute('data-role', n.role);
      var head = el('div', 'node-head');
      head.appendChild(el('span', 'id', n.id));
      head.appendChild(el('span', 'title', n.title));
      if (n.kind === 'planning') { head.appendChild(el('span', 'badge-kind', 'planning')); }
      if (n.status) { head.appendChild(el('span', 'status', n.status)); }
      if (n.needs && n.needs.length) { head.appendChild(el('span', 'needs', 'needs ' + n.needs.join(', '))); }
      li.appendChild(head);
      addNextMarks(v, li, n.id);
      if (n.role === 'epic' && n.groups) { li.appendChild(el('div', 'groups', 'groups: ' + n.groups)); }
      var inner = el('ul', 'children');
      if (n.role === 'workstream') {
        (v.phasesOf[n.id] || []).forEach(function (ph) {
          if (!v.unplaced[ph.id]) { inner.appendChild(phaseLine(v, projectName, ph)); }
        });
      }
      renderNodes(v, projectName, n.id, inner);
      li.appendChild(inner);
      list.appendChild(li);
    });
  }

  function renderTree(v, projectName, box) {
    var goals = el('div', 'tree-goals');
    renderGoals(v, goals);
    box.appendChild(goals);
    box.appendChild(el('h3', null, 'Plan'));
    var plan = el('ul', 'nodes');
    plan.id = 'plan';
    renderNodes(v, projectName, '', plan);
    box.appendChild(plan);
    var apart = (v.m.phases || []).filter(function (ph) { return v.unplaced[ph.id]; });
    if (apart.length) {
      var un = el('div', null);
      un.id = 'unplaced';
      un.appendChild(el('h3', null, 'Not in the order'));
      var ul = el('ul', 'nodes');
      apart.forEach(function (ph) { ul.appendChild(phaseLine(v, projectName, ph)); });
      un.appendChild(ul);
      box.appendChild(un);
    }
  }

  function renderLanes(v, projectName, box) {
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
        b.appendChild(phaseLink(projectName, ph.id));
        b.appendChild(el('span', 'actor', ph.actor));
        b.appendChild(el('span', 'short', shortName(ph.scope)));
        var u = v.unfinished[ph.id];
        var hold = u && (u.reasons || []).filter(function (r) { return r.kind === 'replan-hold'; })[0];
        if (hold) {
          b.setAttribute('data-held', '1');
          b.appendChild(el('span', 'held', 'held by re-plan ' + (hold.ids || []).join(', ')));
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

  function renderProject(data) {
    clear(project);
    var v = viewModel(data);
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

    project.appendChild(el('h3', null, 'Next'));
    var nx = el('ul', 'next-items');
    nx.id = 'next-items';
    var m = v.m;
    if (m.next && m.next.id) {
      var mine = el('li', 'yours', ((v.shared && v.me) ? 'your next: ' : 'next: ') + m.next.id + (m.next.kind && m.next.kind !== 'phase' ? ' (' + m.next.kind + ')' : ''));
      mine.setAttribute('data-id', m.next.id);
      nx.appendChild(mine);
    } else {
      nx.appendChild(el('li', 'nothing', 'Nothing is named next.'));
    }
    (m.others || []).forEach(function (o) {
      var li = el('li', 'other', (o.name || o.person) + ': ' + o.text);
      li.setAttribute('data-person', o.person);
      nx.appendChild(li);
    });
    (m.unowned || []).forEach(function (u) {
      var li = el('li', 'unowned', 'unowned: ' + u.text);
      li.setAttribute('data-id', u.id);
      nx.appendChild(li);
    });
    project.appendChild(nx);

    var tree = el('div', 'tree');
    tree.id = 'tree';
    renderTree(v, data.name, tree);
    project.appendChild(tree);

    var lanes = el('div', 'lanes');
    lanes.id = 'lanes';
    project.appendChild(lanes);
    renderLanes(v, data.name, lanes);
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

  function fetchDoc(projectName, phaseId, doc, token, node, none) {
    var url = '/api/doc?project=' + encodeURIComponent(projectName) + '&phase=' + encodeURIComponent(phaseId) + '&doc=' + doc;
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

  function openPanel(projectName, phaseId, refetch) {
    var id = projectName + '/' + phaseId;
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
    link.href = fragmentOf({ p: projectName, ph: phaseId });
    if (refetch) {
      var token = panelToken;
      fetchDoc(projectName, phaseId, 'prompt', token, promptBox, 'No prompt file.');
      fetchDoc(projectName, phaseId, 'plan', token, planBox, 'No plan.md yet.');
    }
  }

  function closePanel() {
    panelToken++;
    panelFor = '';
    panel.hidden = true;
    panel.removeAttribute('data-phase');
  }

  // ---- reading the server
  function showRoute() {
    var route = currentRoute();
    home.hidden = !!route.p;
    project.hidden = !route.p;
    if (!route.p) { closePanel(); projectData = null; projectSig = ''; clear(project); }
  }

  function getJson(url) {
    return window.fetch(url, { headers: { 'X-Keel-Key': key }, cache: 'no-store' }).then(function (r) {
      if (r.status === 403) { throw new Error('the server refused the key: open the address it printed again'); }
      if (!r.ok) { throw new Error('the server answered ' + r.status + ' for ' + url.split('?')[0]); }
      return r.json();
    });
  }

  function pollProject() {
    var route = currentRoute();
    if (!route.p) { return Promise.resolve(); }
    return getJson('/api/project?name=' + encodeURIComponent(route.p)).then(function (data) {
      if (currentRoute().p !== route.p) { return; }
      var copy = JSON.parse(JSON.stringify(data));
      delete copy.at;
      var sig = JSON.stringify(copy);
      var changed = sig !== projectSig;
      if (changed) {
        projectSig = sig;
        projectData = data;
        renderProject(data);
      }
      var now = currentRoute();
      if (now.ph) { openPanel(now.p, now.ph, changed); } else { closePanel(); }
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

  panelClose.addEventListener('click', function () {
    var route = currentRoute();
    window.location.hash = fragmentOf({ p: route.p });
  });

  window.addEventListener('hashchange', function () {
    var before = projectData ? projectData.name : '';
    showRoute();
    var route = currentRoute();
    if (route.p !== before) { projectData = null; projectSig = ''; clear(project); closePanel(); }
    if (key) { poll(); }
  });

  window.addEventListener('resize', function () {
    var wrap = project.querySelector('.lanes-wrap');
    if (wrap) { drawArrows(wrap); }
  });

  showRoute();
  poll();
}());
