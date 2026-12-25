# W106.2 investigation

Positive control: named beside each absence claim below.

## 1. How long the prompt cache lasts, and which time a session has

Source: Claude Code's public documentation, page "prompt-caching" (`https://code.claude.com/docs/en/prompt-caching`),
read 2026-12-25 by a web helper twice, the second time for the sentences alone.

- "Cache lifetime": "Each request that hits the cache resets the timer, so the cache stays warm as long as you keep
  working."
- "Which TTL each request gets": "Unless you choose a TTL yourself, Claude Code requests the one-hour TTL only on a
  Claude subscription within your plan's included usage." The table there gives five minutes for the main conversation
  on usage credits, an API key or a cloud provider.
- "Subagents and the cache": a subagent "warms a cache of its own", and "The parent's cache is unaffected."

So there are two times, one hour and five minutes, and which one a session has is not known from its settings alone.
**It can be read from the session**: a response's `usage.cache_creation` holds how many tokens were written for each
time. In this session's own transcript 103 assistant lines wrote for one hour and none for five minutes; control: the
same file holds 103 assistant lines, counted by another pattern. The reader of W105 prices from the same two fields.
A stream-json `assistant` line carries the response's message, `usage` included; that the two fields are in it too was
not measured here (it would take a paid run), so the page has an answer for a session that gives neither: it takes five
minutes, the shorter, and says it is assumed.

`lastResponseAt` today moves with a subagent's response as well (`keel-runner.ps1`, the `assistant` arm of
`Read-KrOutput`, sets it before it looks at `parent_tool_use_id`). By the third quotation that would show a cold cache
as warm.

## 2. What the server gives the page, and what it lacks

Read in `keel-runner.ps1`: `start` on each unfinished phase and on `derived` items, project-wide reasons in `start.why`
that the state tool's own `reasons` do not hold (`concluded`, `no-folder`, `not-read`, `no-person`), `pageSessions` in
the overview, and every session route. Lacking for this phase: only the cache time of section 1.
A mode, model or effort is refused until the list is read, so a start pressed before then has to wait for it; a start
also saves what it sent, so sending "my settings" in its place would lose the operator's last choice.

## 3. Whether a page that asks for choices writes anything

`{}` to `/api/choices` starts Claude Code with `--safe-mode --no-session-persistence` and writes no settings file; only
`save` and a start write it (`Invoke-KrChoices`, `Invoke-KrStart`). The page suite's no-write windows (its C12) and its S11
row on written files therefore hold unchanged while nothing is chosen or started in those four server sessions. The
new rows run in a server session of their own, with a home of its own.

## 4. What the suite needs

- The server under `-AgainstServer` may have no `-Claude` (v0.103.0 has none): the suite reads the parameter list of the
  server's file and passes the stand-in only where it is there.
- The stand-in's source is one string in `scripts/test-dashboard-runner.ps1`; the page suite takes it from there by the
  parser, as that suite takes functions from this one, so there is one stand-in.
- Three rows say that no control names starting: `C6-case-no-start`, `C6-control-start-selector-finds-planted` and
  `S11-case-no-control-starts-a-session`. Control for "three": the expression they use, `$DhStartExpr`, is evaluated at
  four places in the file, all inside those three rows.
