#!/usr/bin/env python3
"""Measure what one Claude Code session took in of keel's own text, and what each gate cost.

Reads a session transcript (a .jsonl file under the user's .claude/projects folder) and, where
they exist, the transcripts of the helpers it started (the .jsonl files under the folder named
like the transcript, in its subagents folder).

It prints numbers, times, phase ids, the name of the file it was given, and words held in this
source: the gate names and a fixed list of record type names. It never prints a line, a message,
a command, a result or any other string of a transcript.

Usage:
  keel-session-measure.py <transcript.jsonl> [<transcript.jsonl> ...]
  keel-session-measure.py --phase <phase id> [--phase <phase id> ...] [--dir <transcripts folder>]
  keel-session-measure.py --after <time, as 2026-01-31T00:00:00Z> [--dir <transcripts folder>]

  --dir         the folder holding the project's transcripts. Default: the one Claude Code keeps
                for the current folder.
  --phase       measure the session, or sessions, that ran this phase whole.
  --after       list the whole-phase sessions that started after this time, oldest first, and
                measure nothing.
  --prices      the rate file. Default: the dashboard's prices.json in this repository.
  --state-tool  a regular expression naming the state tool in a shell command.

What the figures are:
  skill bodies loaded    bytes of every result of the Skill tool and of the skill body the
                         harness adds after it.
  skill bodies carried   bytes of the skill bodies the harness attaches again after a compaction
                         (names and paths included), as the transcript records them.
  skill file reads       bytes of every result of the Read tool on an .md file inside a keel
                         skill's folder (a folder named using-keel or keel-<name> under skills).
  state tool output      bytes of every result of a shell command that names the state tool. A
                         command that only reads or searches the tool's file is counted too, so
                         the figure is a ceiling; beside it stands the part whose result holds a
                         line the tool itself prints (one starting KEEL:).
  skill text             the first three summed.
  ledger total           the first, the second and the fourth summed.

  All six are of the main transcript: what the session itself took in. What its helpers took
  in is printed on a line of its own and is in none of the sums.

  A whole-phase session is one whose transcript holds a record-verdict call for each of the
  eight gates of one phase.

  Cost per gate: a response belongs to the gate named by the next record-verdict call at or after
  it; a response after the record gate's last verdict call belongs to the row "after record"; a
  response before a verdict call of another gate than the eight is counted with the next of the
  eight. Where the session ran a phase whole, only the verdict calls of such phases, and those
  naming no phase, split the table. A verdict call is a shell command holding record-verdict
  with -Gate and, for the whole-phase test, -Phase: if the state tool comes to spell these
  differently, the three patterns at the top of this file change with it, and --after says how
  many transcripts held any verdict call, so that none found is not read as none run. A request's
  sizes are of the messages that request lists; they are the whole request only where
  messages_kept_from_before is 0, as it is for a first request and the first after a compaction.
  A helper's whole cost goes to the gate that owns the response that started it. Dollars
  are each response's tokens at the rate file's list prices; a response the rate file has no row
  for is counted as unpriced and adds nothing. Each row's dollars are rounded to four places and
  the total is the sum of the rows as printed.

What it does not see: text a shell command printed from a skill's file (cat, grep); a skill
loaded by a typed command with no Skill tool call; requests Claude Code paid for that no
transcript records a response for.
"""
import argparse
import glob
import json
import os
import re
import sys
from decimal import Decimal, ROUND_HALF_UP

GATES = ['ground', 'investigate', 'plan', 'implement', 'verify', 'human', 'enact', 'record']
AFTER = 'after record'

RE_VERDICT = re.compile(r'record-verdict\b([^\n;&|]*)', re.I)
RE_GATE = re.compile(r'-Gate\s+[\'"]?([A-Za-z]+)', re.I)
RE_PHASE = re.compile(r'-Phase\s+[\'"]?(W[0-9]{1,4}\.[0-9]{1,3}[a-z]?)(?![A-Za-z0-9])', re.I)
RE_SKILL_MD = re.compile(r'/skills/(?:using-keel|keel-[a-z0-9-]+)/(?:.+/)?[^/]+\.md$')
RE_TOOL_LINE = re.compile(r'^KEEL:', re.M)
# The attachment types this script prints by name. A type not listed here is summed under 'other',
# so no string of a transcript reaches the output.
KNOWN_TYPES = frozenset((
    'agent_listing_delta', 'auto_mode', 'auto_mode_rules', 'compact_file_reference', 'credential_org',
    'critical_system_reminder', 'date', 'deferred_tools_delta', 'deferred_tools_record', 'edited_text_file',
    'environment', 'hook_additional_context', 'hook_success', 'instructions', 'invoked_skills',
    'mcp_instructions_delta', 'model', 'nested_memory', 'prompt_snapshot', 'queued_command',
    'remote_session_change', 'session_context', 'skill_listing', 'task_status', 'thinking_drop'))
RE_TIME = re.compile(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.]{8,15}Z\Z')


def nbytes(text):
    return len(text.encode('utf-8')) if isinstance(text, str) else 0


def sbytes(value):
    """Bytes of every string inside a value; keys are not counted."""
    if isinstance(value, str):
        return nbytes(value)
    if isinstance(value, list):
        return sum(sbytes(x) for x in value)
    if isinstance(value, dict):
        return sum(sbytes(x) for x in value.values())
    return 0


def strings(value, out):
    if isinstance(value, str):
        out.append(value)
    elif isinstance(value, list):
        for x in value:
            strings(x, out)
    elif isinstance(value, dict):
        for x in value.values():
            strings(x, out)


def result_text(block):
    """The text parts of one tool result, and their bytes."""
    content = block.get('content')
    parts = []
    if isinstance(content, str):
        parts.append(content)
    elif isinstance(content, list):
        for item in content:
            if isinstance(item, dict):
                if item.get('type') == 'text':
                    if isinstance(item.get('text'), str):
                        parts.append(item['text'])
                elif item.get('type') != 'image':
                    strings(item, parts)
    return parts, sum(nbytes(p) for p in parts)


def type_name(value):
    return value if isinstance(value, str) and value in KNOWN_TYPES else 'other'


def count_or_label(value):
    """A count as the transcript gives it, or a fixed label: a field that holds anything else is never printed."""
    if isinstance(value, int) and not isinstance(value, bool):
        return value
    return 'not recorded'


def read_rows(path):
    rows = []
    bad = 0
    with open(path, encoding='utf-8') as handle:
        for line in handle:
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except ValueError:
                bad += 1
                continue
            if isinstance(row, dict):
                rows.append(row)
            else:
                bad += 1
    return rows, bad


# --------------------------------------------------------------------------------------------
# Rates
# --------------------------------------------------------------------------------------------
def load_rates(path):
    with open(path, encoding='utf-8-sig') as handle:
        doc = json.load(handle, parse_float=Decimal)
    rates = {}
    million = Decimal(1000000)
    for row in doc['rates']:
        rate = {'speed': str(row.get('speed', '')), 'over': int(row.get('promptOver', 0)),
                'upto': int(row['promptUpTo']) if 'promptUpTo' in row else None}
        for kind in ('input', 'cacheWrite5m', 'cacheWrite1h', 'cacheRead', 'output'):
            rate[kind] = Decimal(str(row[kind])) / million
        rates.setdefault(str(row['model']), []).append(rate)
    search = Decimal(str(doc.get('webSearchPerThousand', 0))) / Decimal(1000)
    return rates, search


def tokens_of(usage):
    use = usage if isinstance(usage, dict) else {}
    def num(key, src=use):
        value = src.get(key)
        return int(value) if isinstance(value, (int, float)) else 0
    split = use.get('cache_creation') if isinstance(use.get('cache_creation'), dict) else {}
    tool = use.get('server_tool_use') if isinstance(use.get('server_tool_use'), dict) else {}
    return {'in': num('input_tokens'), 'read': num('cache_read_input_tokens'),
            'write': num('cache_creation_input_tokens'), 'out': num('output_tokens'),
            'five': num('ephemeral_5m_input_tokens', split), 'hour': num('ephemeral_1h_input_tokens', split),
            'search': num('web_search_requests', tool),
            'geo': str(use.get('inference_geo') or ''), 'tier': str(use.get('service_tier') or ''),
            'speed': str(use.get('speed') or '')}


def cost_of(model, usage, rates, search):
    """Dollars of one response, or None when the rate file has no row for it."""
    tok = tokens_of(usage)
    rows = rates.get(re.sub(r'-[0-9]{8}$', '', model or ''))
    if rows is None:
        return None
    if tok['five'] + tok['hour'] != tok['write']:
        return None
    if tok['geo'] not in ('', 'global', 'not_available'):
        return None
    if tok['tier'] not in ('', 'standard'):
        return None
    speed = tok['speed'] or 'standard'
    prompt = tok['in'] + tok['read'] + tok['write']
    for row in rows:
        if row['speed'] != speed:
            continue
        inside = prompt > row['over'] and (row['upto'] is None or prompt <= row['upto'])
        if inside or (prompt == 0 and row['over'] == 0):
            return (tok['in'] * row['input'] + tok['read'] * row['cacheRead'] + tok['five'] * row['cacheWrite5m']
                    + tok['hour'] * row['cacheWrite1h'] + tok['out'] * row['output'] + tok['search'] * search)
    return None


# --------------------------------------------------------------------------------------------
# One transcript file
# --------------------------------------------------------------------------------------------
def is_note(model, usage):
    if model != '<synthetic>':
        return False
    tok = tokens_of(usage)
    return tok['in'] + tok['read'] + tok['write'] + tok['out'] == 0


def first_request(rows):
    """Sizes of the first model request a transcript records, or None."""
    shapes = {}
    blobs = {}
    for row in rows:
        kind = row.get('type')
        if kind == 'api-request-shape':
            shapes[row.get('shapeHash')] = row.get('shape') or {}
        elif kind == 'api-request-blob':
            blobs[row.get('hash')] = row.get('message')
        elif kind == 'api-request':
            return request_sizes(row, shapes, blobs)
    return None


def request_sizes(request, shapes, blobs):
    shape = shapes.get(request.get('shapeHash')) or {}
    tools = shape.get('tools') if isinstance(shape.get('tools'), list) else []
    held = [blobs.get(h) for h in request.get('tail') or []]
    return {'system': sbytes(shape.get('system')),
            'tools': sum(nbytes(json.dumps(t, ensure_ascii=False, separators=(',', ':'))) for t in tools),
            'tools_n': len(tools),
            'messages': sum(sbytes(m) for m in held if m is not None),
            'missing': sum(1 for m in held if m is None),
            'kept': request.get('keep') if isinstance(request.get('keep'), int) else 0,
            'texts': held}


def measure(path, state_re):
    rows, bad = read_rows(path)
    out = {'rows': len(rows), 'bad': bad, 'loaded': 0, 'loads': 0, 'carried': 0, 'carries': 0,
           'reload': 0, 'md': 0, 'md_n': 0, 'state': 0, 'state_n': 0, 'state_own': 0, 'state_own_n': 0, 'compactions': [],
           'responses': [], 'verdicts': [], 'phases': {}, 'starts': {}, 'start': '', 'unmatched': 0}
    uses = {}
    index = {}
    shapes = {}
    blobs = {}
    reads = []
    open_compaction = None
    for row in rows:
        kind = row.get('type')
        stamp = row.get('timestamp')
        if kind in ('user', 'assistant') and isinstance(stamp, str) and RE_TIME.match(stamp):
            if out['start'] == '' or stamp < out['start']:
                out['start'] = stamp

        if kind == 'api-request-shape':
            shapes[row.get('shapeHash')] = row.get('shape') or {}
            continue
        if kind == 'api-request-blob':
            blobs[row.get('hash')] = row.get('message')
            continue
        if kind == 'api-request':
            if open_compaction is not None and open_compaction['request'] is None:
                open_compaction['request'] = request_sizes(row, shapes, blobs)
            continue

        if kind == 'system':
            if row.get('subtype') == 'compact_boundary' and row.get('isSidechain') is not True:
                meta = row.get('compactMetadata') if isinstance(row.get('compactMetadata'), dict) else {}
                open_compaction = {'before': count_or_label(meta.get('preTokens')), 'after': count_or_label(meta.get('postTokens')),
                                   'bodies': [], 'carried': 0, 'reload': [], 'refs': 0, 'ref_paths': 0,
                                   'ref_content': 0, 'summary': 0, 'types': {}, 'request': None,
                                   'next_context': None, 'reads_before': list(reads), 'closed': False}
                out['compactions'].append(open_compaction)
            continue

        if kind == 'attachment':
            att = row.get('attachment') if isinstance(row.get('attachment'), dict) else {}
            name = type_name(att.get('type'))
            if name == 'invoked_skills':
                skills = att.get('skills') if isinstance(att.get('skills'), list) else []
                texts = att.get('reloadTexts') if isinstance(att.get('reloadTexts'), list) else []
                out['carried'] += sbytes(skills)
                out['carries'] += len(skills)
                out['reload'] += sbytes(texts)
                if open_compaction is not None and not open_compaction['closed']:
                    open_compaction['carried'] += sbytes(skills)
                    open_compaction['bodies'] += [s.get('content') for s in skills if isinstance(s, dict)]
                    open_compaction['reload'] += [nbytes(s.get('content')) for s in texts if isinstance(s, dict)]
            elif open_compaction is not None and not open_compaction['closed']:
                if name == 'compact_file_reference':
                    open_compaction['refs'] += 1
                    open_compaction['ref_paths'] += nbytes(att.get('filename'))
                    open_compaction['ref_content'] += sum(sbytes(v) for k, v in att.items()
                                                          if k not in ('type', 'filename', 'displayPath'))
                else:
                    held = open_compaction['types']
                    held[name] = held.get(name, 0) + sbytes(att) - nbytes(att.get('type'))
            continue

        message = row.get('message') if isinstance(row.get('message'), dict) else None
        if message is None:
            continue

        if kind == 'assistant':
            key = '%s|%s' % (message.get('id') or '', row.get('requestId') or '')
            if key == '|':
                key = str(row.get('uuid'))
            if key not in index:
                usage = message.get('usage')
                model = message.get('model') if isinstance(message.get('model'), str) else ''
                tok = tokens_of(usage)
                index[key] = len(out['responses'])
                out['responses'].append({'model': model, 'usage': usage, 'note': is_note(model, usage),
                                         'main': row.get('isSidechain') is not True,
                                         'context': tok['in'] + tok['read'] + tok['write']})
                if open_compaction is not None and not open_compaction['closed'] and row.get('isSidechain') is not True:
                    open_compaction['next_context'] = tok['in'] + tok['read'] + tok['write']
                    open_compaction['closed'] = True
            at = index[key]
            content = message.get('content') if isinstance(message.get('content'), list) else []
            for block in content:
                if not isinstance(block, dict) or block.get('type') != 'tool_use':
                    continue
                name = block.get('name')
                given = block.get('input') if isinstance(block.get('input'), dict) else {}
                uses[block.get('id')] = (name, given)
                if name in ('Agent', 'Task'):
                    out['starts'][block.get('id')] = at
                if name in ('Bash', 'PowerShell') and isinstance(given.get('command'), str):
                    for call in RE_VERDICT.finditer(given['command']):
                        gate = RE_GATE.search(call.group(1))
                        phase = RE_PHASE.search(call.group(1))
                        if gate is None:
                            continue
                        gate_name = gate.group(1).lower()
                        out['verdicts'].append((at, gate_name, phase.group(1).upper() if phase is not None else None))
                        if phase is not None and gate_name in GATES:
                            out['phases'].setdefault(phase.group(1).upper(), set()).add(gate_name)
            continue

        if kind == 'user':
            content = message.get('content')
            blocks = [{'type': 'text', 'text': content}] if isinstance(content, str) else content
            if not isinstance(blocks, list):
                continue
            source = row.get('sourceToolUseID')
            for block in blocks:
                if not isinstance(block, dict):
                    continue
                if block.get('type') == 'tool_result':
                    parts, size = result_text(block)
                    use = uses.get(block.get('tool_use_id'))
                    if use is None:
                        out['unmatched'] += 1
                        continue
                    name, given = use
                    if name == 'Skill':
                        out['loaded'] += size
                        out['loads'] += 1
                    elif name == 'Read':
                        where = str(given.get('file_path') or '').replace('\\', '/').lower()
                        if RE_SKILL_MD.search(where):
                            out['md'] += size
                            out['md_n'] += 1
                        reads.append(max(parts, key=len) if parts else '')
                    elif name in ('Bash', 'PowerShell'):
                        if state_re.search(str(given.get('command') or '')):
                            out['state'] += size
                            out['state_n'] += 1
                            if any(RE_TOOL_LINE.search(p) for p in parts):
                                out['state_own'] += size
                                out['state_own_n'] += 1
                elif block.get('type') == 'text':
                    if source and uses.get(source, ('', None))[0] == 'Skill':
                        out['loaded'] += nbytes(block.get('text'))
                    elif row.get('isCompactSummary') and open_compaction is not None and not open_compaction['closed']:
                        open_compaction['summary'] += nbytes(block.get('text'))
    out['first'] = first_request(rows)
    for comp in out['compactions']:
        finish_compaction(comp)
    return out


def found_bytes(body, texts):
    """Bytes of the longest start of a body that stands inside one of the texts."""
    if any(body in t for t in texts):
        return nbytes(body)
    low, high = 0, len(body)
    while low < high:
        mid = (low + high + 1) // 2
        if any(body[:mid] in t for t in texts):
            low = mid
        else:
            high = mid - 1
    return nbytes(body[:low])


def finish_compaction(comp):
    """Which carried bodies and which earlier file reads are inside the first request after it."""
    request = comp['request']
    comp['bodies_n'] = len(comp['bodies'])
    comp['body_sizes'] = [nbytes(b) for b in comp['bodies']]
    comp['bodies_whole'] = None
    comp['bodies_found'] = None
    comp['reads_n'] = None
    comp['reads_in'] = None
    comp['reads_bytes'] = None
    if request is not None and request['missing'] == 0:
        texts = []
        strings(request['texts'], texts)
        comp['bodies_whole'] = sum(1 for b in comp['bodies'] if isinstance(b, str) and any(b in t for t in texts))
        comp['bodies_found'] = sum(found_bytes(b, texts) for b in comp['bodies'] if isinstance(b, str))
        long_reads = [r for r in comp['reads_before'] if len(r) >= 400]
        found = [r for r in long_reads if any(r[len(r) // 2: len(r) // 2 + 300] in t for t in texts)]
        comp['reads_n'] = len(long_reads)
        comp['reads_in'] = len(found)
        comp['reads_bytes'] = sum(nbytes(r) for r in found)
    del comp['bodies'], comp['reads_before']
    if request is not None:
        del request['texts']


# --------------------------------------------------------------------------------------------
# One session: the main transcript and its helpers
# --------------------------------------------------------------------------------------------
def helper_files(path):
    folder = os.path.join(path[:-len('.jsonl')], 'subagents')
    return sorted(glob.glob(os.path.join(glob.escape(folder), '**', '*.jsonl'), recursive=True))


def gate_of(position, verdicts):
    """The row a response at this position belongs to."""
    last_record = max([at for at, gate, _ in verdicts if gate == 'record'], default=None)
    for at, gate, _ in verdicts:
        if at >= position and gate in GATES:
            return gate
    if last_record is not None and position > last_record:
        return AFTER
    return 'no verdict'


def money(value):
    return value.quantize(Decimal('0.0001'), rounding=ROUND_HALF_UP)


def session(path, rates, search, state_re):
    main = measure(path, state_re)
    whole = sorted(p for p, gates in main['phases'].items() if len(gates) == len(GATES))
    if whole:
        # The table is split at the verdict calls of the phases run whole, and at those naming no phase.
        main['verdicts'] = [v for v in main['verdicts'] if v[2] is None or v[2] in whole]
    names = GATES + [AFTER, 'no verdict']
    table = {n: {'main': 0, 'main_cost': Decimal(0), 'helpers': 0, 'helper': 0, 'helper_cost': Decimal(0)} for n in names}
    unpriced = 0
    peak = 0
    main_n = 0
    for at, resp in enumerate(main['responses']):
        if resp['note']:
            continue
        cost = cost_of(resp['model'], resp['usage'], rates, search)
        if cost is None:
            unpriced += 1
            cost = Decimal(0)
        row = table[gate_of(at, main['verdicts'])]
        if resp['main']:
            main_n += 1
            row['main'] += 1
            row['main_cost'] += cost
            peak = max(peak, resp['context'])
        else:
            row['helper'] += 1
            row['helper_cost'] += cost
    helpers = []
    by_time = 0
    inside = {'loaded': 0, 'carried': 0, 'md': 0, 'state': 0}
    for helper_path in helper_files(path):
        helper = measure(helper_path, state_re)
        for part in inside:
            inside[part] += helper[part]
        started_by = None
        meta_path = helper_path[:-len('.jsonl')] + '.meta.json'
        if os.path.exists(meta_path):
            try:
                with open(meta_path, encoding='utf-8-sig') as handle:
                    started_by = (json.load(handle) or {}).get('toolUseId')
            except (ValueError, OSError):
                started_by = None
        position = main['starts'].get(started_by)
        if position is None:
            by_time += 1
            position = len(main['responses'])
        row = table[gate_of(position, main['verdicts'])]
        row['helpers'] += 1
        count = 0
        for resp in helper['responses']:
            if resp['note']:
                continue
            cost = cost_of(resp['model'], resp['usage'], rates, search)
            if cost is None:
                unpriced += 1
                cost = Decimal(0)
            count += 1
            row['helper'] += 1
            row['helper_cost'] += cost
        helpers.append({'responses': count, 'first': helper['first'],
                        'context': next((r['context'] for r in helper['responses'] if not r['note']), None)})
    return {'main': main, 'table': table, 'names': names, 'unpriced': unpriced, 'peak': peak,
            'main_n': main_n, 'helpers': helpers, 'placed_last': by_time, 'inside': inside, 'whole': whole,
            'first_context': next((r['context'] for r in main['responses'] if not r['note']), None)}


def show_request(label, first, context):
    if first is None:
        print('  %s: request_bytes=not recorded first_response_context_tokens=%s' % (label, count_or_label(context)))
        return
    print('  %s: request_bytes=%d system_bytes=%d tools=%d tools_bytes=%d messages_bytes=%d messages_missing=%d messages_kept_from_before=%d first_response_context_tokens=%s'
          % (label, first['system'] + first['tools'] + first['messages'], first['system'], first['tools_n'],
             first['tools'], first['messages'], first['missing'], first['kept'], count_or_label(context)))


def show(path, got):
    main = got['main']
    skill_text = main['loaded'] + main['carried'] + main['md']
    ledger = main['loaded'] + main['carried'] + main['state']
    print('=' * 96)
    print('file=%s' % os.path.basename(path))
    print('whole_phases=%s other_phases=%s start=%s' % (
        ','.join(got['whole']) or 'none',
        ','.join(sorted(p for p in main['phases'] if p not in got['whole'])) or 'none', main['start'] or 'unknown'))
    print('rows=%d unparsed=%d results_with_no_call=%d' % (main['rows'], main['bad'], main['unmatched']))
    print('skill_bodies_loaded=%d skill_loads=%d' % (main['loaded'], main['loads']))
    print('skill_bodies_carried=%d carries=%d compactions=%d' % (main['carried'], main['carries'], len(main['compactions'])))
    print('skill_file_reads=%d reads=%d' % (main['md'], main['md_n']))
    print('state_tool_output=%d calls=%d of_which_with_the_tool_s_own_lines=%d calls=%d' % (
        main['state'], main['state_n'], main['state_own'], main['state_own_n']))
    print('skill_text=%d' % skill_text)
    print('ledger_total=%d' % ledger)
    print('held_for_reload_not_counted=%d' % main['reload'])
    print('in_helpers_not_counted: skill_bodies_loaded=%d skill_bodies_carried=%d skill_file_reads=%d state_tool_output=%d' % (
        got['inside']['loaded'], got['inside']['carried'], got['inside']['md'], got['inside']['state']))
    helper_n = sum(got['table'][n]['helper'] for n in got['names'])
    print('main_responses=%d helper_responses=%d responses=%d peak_context_tokens=%d unpriced_responses=%d'
          % (got['main_n'], helper_n, got['main_n'] + helper_n, got['peak'], got['unpriced']))
    print('start')
    show_request('first request', main['first'], got['first_context'])
    print('compactions')
    if not main['compactions']:
        print('  none')
    for number, comp in enumerate(main['compactions'], 1):
        print('  compaction %d: tokens_before=%s tokens_after=%s next_response_context_tokens=%s' % (
            number, comp['before'], comp['after'], count_or_label(comp['next_context'])))
        print('    skill_bodies_reentered=%d bodies=%d body_bytes=%s whole_in_next_request=%s body_bytes_found_in_next_request=%s' % (
            comp['carried'], comp['bodies_n'], '+'.join(str(s) for s in comp['body_sizes']) or '0',
            'not recorded' if comp['bodies_whole'] is None else comp['bodies_whole'],
            'not recorded' if comp['bodies_found'] is None else comp['bodies_found']))
        print('    held_for_reload=%s' % ('+'.join(str(s) for s in comp['reload']) or '0'))
        print('    file_references=%d path_bytes=%d content_bytes=%d' % (comp['refs'], comp['ref_paths'], comp['ref_content']))
        if comp['reads_n'] is None:
            print('    earlier_file_reads_reentered=not recorded')
        else:
            print('    earlier_file_reads_reentered=%d of %d bytes=%d' % (comp['reads_in'], comp['reads_n'], comp['reads_bytes']))
        print('    summary_bytes=%d' % comp['summary'])
        print('    other_attachments: %s' % (' '.join('%s=%d' % kv for kv in sorted(comp['types'].items())) or 'none'))
        request = comp['request']
        if request is None:
            print('    next request: not recorded')
        else:
            print('    next request: request_bytes=%d system_bytes=%d tools=%d tools_bytes=%d messages_bytes=%d messages_missing=%d messages_kept_from_before=%d' % (
                request['system'] + request['tools'] + request['messages'], request['system'], request['tools_n'],
                request['tools'], request['messages'], request['missing'], request['kept']))
    print('helpers=%d placed_with_no_starting_call=%d' % (len(got['helpers']), got['placed_last']))
    for number, helper in enumerate(got['helpers'], 1):
        show_request('helper %d (responses=%d)' % (number, helper['responses']), helper['first'], helper['context'])
    print('cost per gate (US dollars at list prices)')
    print('  %-13s %9s %10s %8s %9s %10s %10s' % ('gate', 'responses', 'dollars', 'helpers', 'responses', 'dollars', 'dollars'))
    print('  %-13s %9s %10s %8s %9s %10s %10s' % ('', 'main', 'main', 'started', 'helper', 'helper', 'row'))
    sums = [0, Decimal(0), 0, 0, Decimal(0), Decimal(0)]
    for name in got['names']:
        row = got['table'][name]
        if name == 'no verdict' and row['main'] == 0 and row['helper'] == 0 and row['helpers'] == 0:
            continue
        a = money(row['main_cost'])
        b = money(row['helper_cost'])
        print('  %-13s %9d %10s %8d %9d %10s %10s' % (name, row['main'], a, row['helpers'], row['helper'], b, a + b))
        sums = [sums[0] + row['main'], sums[1] + a, sums[2] + row['helpers'], sums[3] + row['helper'], sums[4] + b, sums[5] + a + b]
    print('  %-13s %9d %10s %8d %9d %10s %10s' % ('total', sums[0], sums[1], sums[2], sums[3], sums[4], sums[5]))
    return {'compacted': len(main['compactions']) > 0, 'bodies': main['loaded'] + main['carried'],
            'skill_text': skill_text, 'ledger': ledger, 'state': main['state']}


def mean(values):
    return int((Decimal(sum(values)) / Decimal(len(values))).quantize(Decimal(1), rounding=ROUND_HALF_UP))


def show_averages(figures):
    print('=' * 96)
    print('averages')
    for label, group in (('sessions with no compaction', [f for f in figures if not f['compacted']]),
                         ('sessions that compacted', [f for f in figures if f['compacted']]),
                         ('all sessions', figures)):
        if not group:
            print('  %s: n=0' % label)
            continue
        print('  %s: n=%d skill_bodies=%d skill_text=%d state_tool_output=%d ledger_total=%d' % (
            label, len(group), mean([f['bodies'] for f in group]), mean([f['skill_text'] for f in group]),
            mean([f['state'] for f in group]), mean([f['ledger'] for f in group])))


# --------------------------------------------------------------------------------------------
# Finding sessions
# --------------------------------------------------------------------------------------------
def default_dir():
    home = os.environ.get('USERPROFILE') or os.path.expanduser('~')
    return os.path.join(home, '.claude', 'projects', re.sub(r'[^A-Za-z0-9]', '-', os.getcwd()))


def scan(folder):
    """Every transcript in a folder: its start and the phases it ran whole."""
    found = []
    for path in sorted(glob.glob(os.path.join(glob.escape(folder), '*.jsonl'))):
        phases = {}
        start = ''
        calls = 0
        try:
            handle = open(path, encoding='utf-8', errors='replace')
        except OSError:
            continue
        with handle:
            for line in handle:
                if start == '' and ('"user"' in line or '"assistant"' in line):
                    try:
                        row = json.loads(line)
                    except ValueError:
                        row = {}
                    row = row if isinstance(row, dict) else {}
                    stamp = row.get('timestamp')
                    if row.get('type') in ('user', 'assistant') and isinstance(stamp, str) and RE_TIME.match(stamp):
                        start = stamp
                if 'record-verdict' not in line or '"assistant"' not in line:
                    continue
                try:
                    row = json.loads(line)
                except ValueError:
                    continue
                message = row.get('message') if isinstance(row, dict) and isinstance(row.get('message'), dict) else {}
                for block in message.get('content') if isinstance(message.get('content'), list) else []:
                    given = block.get('input') if isinstance(block, dict) and isinstance(block.get('input'), dict) else {}
                    if not isinstance(block, dict) or block.get('type') != 'tool_use' or not isinstance(given.get('command'), str):
                        continue
                    for call in RE_VERDICT.finditer(given['command']):
                        calls += 1
                        gate = RE_GATE.search(call.group(1))
                        phase = RE_PHASE.search(call.group(1))
                        if gate is not None and phase is not None and gate.group(1).lower() in GATES:
                            phases.setdefault(phase.group(1).upper(), set()).add(gate.group(1).lower())
        whole = sorted(p for p, gates in phases.items() if len(gates) == len(GATES))
        found.append({'path': path, 'start': start, 'whole': whole, 'calls': calls})
    return found


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    parser = argparse.ArgumentParser(description='Measure what a session took in of keel\'s own text, and what each gate cost. Prints numbers only.')
    parser.add_argument('transcripts', nargs='*')
    parser.add_argument('--dir', default=None)
    parser.add_argument('--phase', action='append', default=[])
    parser.add_argument('--after', default=None)
    parser.add_argument('--prices', default=os.path.join(here, '..', 'plugins', 'keel-surfaces', 'skills', 'keel-dashboard', 'prices.json'))
    parser.add_argument('--state-tool', default=r'keel-state\.(?:ps1|py)')
    args = parser.parse_args()

    try:
        state_re = re.compile(args.state_tool, re.I)
    except re.error:
        sys.stderr.write('--state-tool is not a regular expression.\n')
        return 2
    try:
        rates, search = load_rates(args.prices)
    except (OSError, ValueError, KeyError):
        sys.stderr.write('The rate file could not be read: give it with --prices.\n')
        return 2

    folder = args.dir or default_dir()
    paths = list(args.transcripts)
    if args.after is not None or args.phase:
        if not os.path.isdir(folder):
            sys.stderr.write('The transcripts folder does not exist: give it with --dir.\n')
            return 2
        found = scan(folder)
        if args.after is not None:
            if not RE_TIME.match(args.after):
                sys.stderr.write('--after takes a time such as 2026-01-31T00:00:00Z.\n')
                return 2
            later = sorted((f for f in found if f['whole'] and f['start'] > args.after), key=lambda f: f['start'])
            print('whole-phase sessions started after %s: %d of %d transcripts, of which %d hold a verdict call and %d ran a phase whole'
                  % (args.after, len(later), len(found), sum(1 for f in found if f['calls']), sum(1 for f in found if f['whole'])))
            for f in later:
                print('  start=%s phases=%s file=%s' % (f['start'], ','.join(f['whole']), os.path.basename(f['path'])))
            return 0
        for wanted in args.phase:
            hits = [f['path'] for f in found if wanted.upper() in f['whole']]
            if not hits:
                sys.stderr.write('No transcript in the folder ran that phase whole: %d read.\n' % len(found))
                return 3
            paths += hits

    if not paths:
        parser.print_usage(sys.stderr)
        return 2
    figures = []
    for path in paths:
        if not os.path.isfile(path):
            sys.stderr.write('A transcript given does not exist.\n')
            return 2
        try:
            figures.append(show(path, session(path, rates, search, state_re)))
        except Exception:
            # No traceback: one can carry a value from the transcript.
            sys.stderr.write('A transcript given could not be read as a session transcript.\n')
            return 4
    if len(figures) > 1:
        show_averages(figures)
    return 0


if __name__ == '__main__':
    try:
        code = main()
    except Exception:
        # No traceback: one can carry a value from a transcript.
        sys.stderr.write('The transcripts could not be read.\n')
        code = 4
    sys.exit(code)
