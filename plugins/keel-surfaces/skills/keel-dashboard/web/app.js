// keel dashboard page. Plain JavaScript, no library.
//
// Every text from a project (titles, scopes, the lines the state tool prints) is put on the page
// with textContent or a text node, never parsed as HTML.
//
// keel-dashboard static marker: kdstatic-5e1f0c2a. The server sends this file with no-cache and
// never puts this string in an API response; the dashboard suite looks for it in the browser's
// cache as the control for its no-store check.
'use strict';

(function () {
  var KEY_NAME = 'keel-dashboard-key';
  var key = '';
  var found = /(?:^#|&)k=([0-9a-f]{64})(?:&|$)/.exec(window.location.hash || '');
  if (found) {
    key = found[1];
    try { window.sessionStorage.setItem(KEY_NAME, key); } catch (e) { /* storage off: the key lives in this page only */ }
    window.history.replaceState(null, '', window.location.pathname);
  } else {
    try { key = window.sessionStorage.getItem(KEY_NAME) || ''; } catch (e) { key = ''; }
  }

  var menu = document.getElementById('menu');
  var main = document.getElementById('main');
  var statusLine = document.getElementById('status');
  var refreshButton = document.getElementById('refresh');

  var homeList = document.createElement('ul');
  homeList.id = 'home-list';
  main.appendChild(homeList);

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
      head.href = '#group-' + encodeURIComponent(p.name);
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

  function entryItem(projectName, kind, text) {
    var li = el('li', 'entry');
    li.setAttribute('data-project', projectName);
    li.setAttribute('data-kind', kind);
    li.appendChild(el('span', 'lines', text));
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
        var li = entryItem(p.name, e.kind, (e.lines || []).join('\n'));
        li.setAttribute('data-remote', e.remote ? '1' : '0');
        if (e.remote) { li.appendChild(el('span', 'read-at', 'read at ' + timeText(e.readAt))); }
        items.appendChild(li);
        shown++;
      });
      human.forEach(function (h) {
        var li = entryItem(p.name, 'human-gate', h.id + ' is at the human gate - ' + h.wsTitle + ': ' + h.scope);
        li.classList.add('human');
        li.setAttribute('data-phase', h.id);
        li.setAttribute('data-remote', '0');
        items.appendChild(li);
        shown++;
      });
      group.appendChild(items);
      homeList.appendChild(group);
    });
    if (shown === 0) {
      var none = el('li', 'nothing', 'Nothing needs you.');
      homeList.appendChild(none);
    }
  }

  function poll() {
    if (!key) {
      setStatus('No key: open the address the server printed, which ends in #k=...', true);
      return;
    }
    window.fetch('/api/overview', { headers: { 'X-Keel-Key': key }, cache: 'no-store' })
      .then(function (r) {
        if (r.status === 403) { throw new Error('the server refused the key: open the address it printed again'); }
        if (!r.ok) { throw new Error('the server answered ' + r.status); }
        return r.json();
      })
      .then(function (data) {
        var projects = data.projects || [];
        renderMenu(projects);
        renderHome(projects);
        setStatus(data.listError ? data.listError : 'updated ' + timeText(data.at), !!data.listError);
      })
      .catch(function (err) { setStatus(String(err.message || err), true); })
      .then(function () { window.setTimeout(poll, 2000); });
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

  poll();
}());
