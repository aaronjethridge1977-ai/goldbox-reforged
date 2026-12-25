#!/usr/bin/env python3
"""uabook.py: the Heirs to Skull Crag book, read from the design's own files (HEIRS.DSN), not a cluebook (Coach 44).
Every square's event chain, its conditions in words, its texts, its monsters by name, its treasure and its transfers.

  uabook.py areas                 every area: file, name, size, events, rest by zone, where it leads
  uabook.py area N [--short]      one area (GEO00N): zones and their rest rule, entry points, then every event square
                                  (x,y: the chain); --short: one line a square (first text, fights, transfers)
  uabook.py event N E [--save S]  area N's event E: its chain in full, each condition in words; --save S (a slot letter
                                  or a .CSV path): each event marked [ran] / [not run], and the save's value of every
                                  var the chain tests or writes
  uabook.py state SLOT [N]        the save: area, square, every var not 0 by name, the events that ran per area
                                  (N: only area N, each event's kind and words)
  uabook.py square N X Y [--save S]  the chain that runs on area N's square X,Y
  uabook.py rest N                area N's zone map: '.' safe, 'c' rest with a chance of a wanderer, 'X' forbidden
  uabook.py find TEXT             every area text holding TEXT (any case): area, text number, the events and squares
  uabook.py monsters [N]          monster names by number (MONST.GLB with the design's MONSTnnn overrides); N: one
  uabook.py graph                 the area graph: which area's square leads to which area
  uabook.py route                 the story order (the CRPG Addict's account, with the areas it maps to)

Settings: uacore.py (UA_ROOT, UA_READER). Squares are x,y as the game prints them under the compass (x the column).
Conditions (the reader's converter, strongbox-dataset ua/convert.py): 1 var held / set, 2 var not, 3 day, 4 night,
5 chance %, 6 searching, 7 not searching, 8 facing (N 1, E 2, S 4, W 8), 9 / 10 / 11 quest done / failed / under way,
12 / 13 trap sensed or not, 14 / 15 invisible seen or not, 16 class, 17 race. Vars: 0-7 the keys, 8-19 the special
items (names in GAME001.DAT), 20-63 the quests and flags. After an event: chain_when 0 always on to its chain, 2 on to
its chain only when the event did not run (its condition failed: the 'else'), 1 only when it ran (inferred).
The save (uacore.py, seen by save diffs, Coach 44-45): one byte a var from 0x44 (var 13 the keep pass, var 29 flag 10,
var 22 Yemandra's quest: 0 before, 1 at stage 1); a quest_stage's 'quest' is the var itself (20-63); one 'ran' bit an
event from byte 524: bit area*100 + event-1, set when the event runs (once or not, chain members too).
"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u

ua = u.reader()
RACES = ['elf', 'half-elf', 'dwarf', 'gnome', 'halfling', 'human']
CLASSES = {0: 'cleric', 2: 'fighter', 3: 'paladin', 4: 'ranger', 5: 'magic-user', 6: 'thief'}
SKILLS = {2: 'strength', 3: 'intelligence', 4: 'wisdom', 5: 'dexterity', 6: 'constitution', 7: 'charisma',
	8: 'pick pockets', 9: 'open locks', 10: 'find traps', 11: 'move silently', 12: 'hide', 13: 'hear noise', 14: 'climb'}
SIDE = 'NESW'


def nm(v, n=16):
	return v.to_bytes(n, 'little').split(b'\0')[0].decode('latin-1').strip() if isinstance(v, int) else str(v)


_areas = {}


def area(n):
	if n not in _areas:
		p = os.path.join(u.DSN, 'GEO%03d.DAT' % n)
		if not os.path.exists(p): return None
		a, _, _ = ua.read_area(open(p, 'rb').read())
		_areas[n] = a
	return _areas[n]


def area_numbers():
	out = []
	for p in sorted(glob.glob(os.path.join(u.DSN, 'GEO*.DAT'))):
		n = int(re.search(r'GEO(\d+)', p).group(1)); a = area(n)
		if a and a['events']: out.append(n)
	return out


def aname(n):
	a = area(n); return nm(a['header']['name']) if a else '(no GEO%03d)' % n


_game = None


def game():
	global _game
	if _game is None: _game, _ = ua.read_game(open(os.path.join(u.DSN, 'GAME001.DAT'), 'rb').read())
	return _game


def var_name(v):
	g = game()
	if v < 8: return 'key %d %s' % (v + 1, nm(g['key_%d' % (v + 1)]) or '?')
	if v < 20: return 'item %d %s' % (v - 7, nm(g['item_%d' % (v - 7)]) or '?')
	return 'flag/quest %d' % (v - 19)


_mon = None


def monsters():
	global _mon
	if _mon is None:
		lib = ua.read_library(open(os.path.join(u.ROOT, 'DISK2', 'MONST.GLB'), 'rb').read())
		_mon = {k: nm(int.from_bytes(r[96:112], 'little')) for k, r in lib.items()}
		for p in glob.glob(os.path.join(u.DSN, 'MONST*.DAT')):
			k = int(re.search(r'MONST(\d+)', p).group(1)); r = open(p, 'rb').read()
			_mon[k] = nm(int.from_bytes(r[96:112], 'little')) + ' (Heirs)'
	return _mon


def mname(k):
	return monsters().get(k, 'monster %d' % k)


def cond_words(e):
	c, v = e.get('condition', 0), e.get('condition_value', 0)
	if not c: return ''
	if c == 1: return 'if %s held / set' % var_name(v)
	if c == 2: return 'if NOT %s' % var_name(v)
	if c == 3: return 'by day'
	if c == 4: return 'by night'
	if c == 5: return 'chance %d%%' % v
	if c == 6: return 'if searching'
	if c == 7: return 'if not searching'
	if c == 8: return 'if facing %s' % '/'.join(SIDE[i] for i in range(4) if v >> i & 1)
	if c in (9, 10, 11): return 'if %s %s' % (var_name(v), ('done', 'failed', 'under way')[c - 9])
	if c == 12: return 'if a trap is sensed'
	if c == 13: return 'if no trap is sensed'
	if c == 14: return 'if the invisible is seen'
	if c == 15: return 'if the invisible is not seen'
	if c == 16: return 'if the party has a %s' % CLASSES.get(v, 'class %d' % v)
	if c == 17: return 'if the party has a %s' % (RACES[v] if v < len(RACES) else 'race %d' % v)
	return 'condition %d (%d)' % (c, v)


def item_s(n):
	"""Treasure item N with its name (uasheet: ITEM.DAT record N-1, words from CKIT.EXE)."""
	try:
		import uasheet; return '%d %s' % (n, uasheet.item_name(n))
	except (Exception, SystemExit): return str(n)


def cond_var(e):
	c = e.get('condition', 0)
	return e.get('condition_value', 0) if c in (1, 2, 9, 10, 11) else None


def txt(a, i):
	return a['texts'][i - 1] if i and 0 < i <= len(a['texts']) else ''


def body(n, a, e):
	"""(kind, one line of what it does, [(label, event)] the events it hands on to)."""
	k = ua.EVENTS[e['type']][0]; g = e.get; subs = []; s = ''
	if k in ('text', 'npc_says'):
		s = ' / '.join(txt(a, g('text_%d' % i)) for i in range(1, 6) if g('text_%d' % i))
		if k == 'npc_says': s = '(only with NPC %d in the party) ' % g('npc', 0) + s
	elif k in ('combat', 'combat_pick_one'):
		groups = ['%d %s' % (g('count_%d' % i), mname(g('monster_%d' % i))) for i in range(1, 7) if g('count_%d' % i)]
		s = ('one of: ' if k == 'combat_pick_one' else '') + ', '.join(groups)
		fl = [f for f in ('surprise', 'outdoors', 'no_magic', 'no_monster_treasure', 'party_never_dies') if g(f)]
		s += ' | distance %d morale %d%s' % (g('distance', 0), g('morale', 0), (' ' + ' '.join(fl)) if fl else '')
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
	elif k in ('treasure', 'combat_treasure'):
		its = [item_s(g('item_%d' % i)) for i in range(1, 9) if g('item_%d' % i)]
		s = ', '.join(x for x in ('%d platinum' % g('platinum') if g('platinum') else '', '%d gems' % g('gems') if g('gems') else '',
			'%d jewelry' % g('jewelry') if g('jewelry') else '', ('items ' + ' '.join(its)) if its else '') if x) or 'nothing'
		if g('identified'): s += ' (identified)'
	elif k in ('go_to_area', 'teleport', 'stairs'):
		dest = ('area %d %s' % (g('area'), aname(g('area')))) if k == 'go_to_area' else 'this area'
		at = ('entry %d' % g('entry_point')) if g('to_entry_point') or (k == 'go_to_area' and not g('column') and not g('row')) else '%d,%d' % (g('column', 0), g('row', 0))
		s = 'to %s at %s facing %s%s' % (dest, at, SIDE[g('facing', 0) // 2 % 4] if 'facing' in e else '?', ' (asks)' if g('ask') else '')
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
		if txt(a, g('text_after')): s += ' | after: ' + txt(a, g('text_after'))
	elif k == 'damage':
		s = '%dx %dd%d%+d to %s, save %s' % (g('attacks', 0), g('dice', 0), g('sides', 0), g('bonus', 0),
			('the party', 'the leader', 'one by chance', 'each (%d%%)' % g('chance_each', 0))[g('target', 0)], ('none', 'half', 'all', '?')[g('save', 0)])
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
	elif k in ('choice_buttons', 'choice_list'):
		ans = txt(a, g('answers'))
		s = (txt(a, g('text')) + ' | ' if txt(a, g('text')) else '') + 'answers: ' + ans
		labels = [x.strip() for x in re.split(r'[,/]', ans)] if ans else []
		for i in range(1, 6):
			if g('event_%d' % i): subs.append((labels[i - 1] if i <= len(labels) else 'answer %d' % i, g('event_%d' % i)))
	elif k == 'yes_no':
		s = txt(a, g('text'))
		if txt(a, g('text_yes')): s += ' | yes: ' + txt(a, g('text_yes'))
		if txt(a, g('text_no')): s += ' | no: ' + txt(a, g('text_no'))
		subs += [('YES', g('event_yes')), ('NO', g('event_no'))]
	elif k == 'encounter':
		acts = ['%s%s' % (x, '' if g(x + '_allowed') else '(no)') for x in ua.ACTIONS]
		s = (txt(a, g('text')) + ' | ' if txt(a, g('text')) else '') + 'speed %d, distance %d, %s' % (g('monster_speed', 0), g('distance', 0), ' '.join(acts))
		subs += [('fight', g('event_combat')), ('talk', g('event_talk')), ('escape', g('event_escape'))]
	elif k in ('who_tries', 'who_pays', 'password'):
		if k == 'who_tries': s = '%s against %d, %d tries' % (SKILLS.get(g('skill', 0), 'skill %d' % g('skill', 0)), g('target', 0), g('tries', 0))
		elif k == 'who_pays': s = '%d %s' % (g('price', 0), ('platinum', 'gems', 'jewelry', '?')[g('currency', 0)])
		else: s = 'password "%s", %d tries' % (txt(a, g('password')), g('tries', 0))
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
		if txt(a, g('text_success')): s += ' | success: ' + txt(a, g('text_success'))
		if txt(a, g('text_failure')): s += ' | failure: ' + txt(a, g('text_failure'))
		subs += [('success', g('event_success')), ('failure', g('event_failure'))]
	elif k == 'quest_stage':
		s = '%s stage %d (accept on %d%s%s)' % (var_name(g('quest', 0)), g('stage', 0) + 1, g('accept_on', 0),
			', completes' if g('complete_on_accept') else '', ', fails on no' if g('fail_on_reject') else '')
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
		subs += [('accepted', g('event_accept')), ('refused', g('event_reject'))]
	elif k == 'set_state':
		s = '%s %s %d' % (var_name(g('state', 0)), ('=?', 'set to', 'add', 'subtract')[g('math', 0)], g('amount', 0))
		if g('exit_game'): s += ' | ENDS THE GAME'
	elif k == 'special_item':
		it = g('item', 0)
		s = '%s %s' % ('takes' if g('take') else 'gives', var_name(it))
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
	elif k == 'experience':
		s = '%d XP %s' % (g('xp', 0), 'to one member' if g('one_member') else 'each')
		if txt(a, g('text')): s += ' | ' + txt(a, g('text'))
	elif k == 'pass_time':
		s = '%dd %dh %dm' % (g('days', 0), g('hours', 0), g('minutes', 0)) + (' | ' + txt(a, g('text')) if txt(a, g('text')) else '')
	elif k == 'chain':
		subs.append(('then', g('event')))
	elif k == 'temple':
		s = 'spells to level %d, cost %d, donation %d' % (g('max_spell_level', 0), g('cost', 0), g('donation', 0))
		subs.append(('donation', g('event_donation')))
		if txt(a, g('text_enter')): s += ' | ' + txt(a, g('text_enter'))
	elif k == 'training':
		s = 'trains ' + ' '.join(c for c in ('mage', 'cleric', 'thief', 'fighter', 'paladin', 'ranger') if g('train_' + c)) + ', cost %d' % g('cost', 0)
	elif k == 'small_town':
		s = 'has ' + ' '.join(x for x in ('temple', 'training', 'shop', 'inn', 'tavern', 'vault') if g('has_' + x))
	elif k == 'tavern':
		s = ' / '.join(txt(a, g('tale_%d' % i)) for i in range(1, 5) if g('tale_%d' % i))
		subs += [('fight', g('event_fight')), ('drunk', g('event_drunk'))]
	elif k in ('npc_joins', 'npc_leaves'):
		s = 'NPC %d (monster %s)' % (g('npc', 0), mname(g('npc', 0))) + (' | ' + txt(a, g('text')) if txt(a, g('text')) else '')
	elif k == 'shop':
		s = 'cost %d' % g('cost', 0)
	elif k == 'guided_tour':
		s = '%d steps' % g('steps', 0)
	elif 'text' in e and txt(a, g('text')):
		s = txt(a, g('text'))
	return k, s, [(l, x) for l, x in subs if x]


def chain(n, first, out, seen, depth=0, label='', max_text=0):
	a = area(n); i = first
	while i:
		pre = '  ' * depth + (label + ': ' if label else '')
		label = ''
		if i in seen: out.append('%s-> event %d (above)' % (pre, i)); return
		seen.add(i)
		e = a['events'].get(i)
		if not e: out.append('%sevent %d (empty)' % (pre, i)); return
		k, s, subs = body(n, a, e)
		if max_text and len(s) > max_text: s = s[:max_text] + '...'
		c = cond_words(e)
		flags = (' once' if e.get('once') else '') + (' [%s]' % c if c else '')
		out.append('%se%d %s%s: %s' % (pre, i, k, flags, s))
		for l, x in subs: chain(n, x, out, seen, depth + 1, l, max_text)
		nx = e.get('chain', 0)
		if nx and e.get('chain_when') == 2: out.append('  ' * depth + 'else (it did not run):'); chain(n, nx, out, seen, depth + 1, '', max_text); return
		if nx and e.get('chain_when') == 1: out.append('  ' * depth + 'if it ran:'); chain(n, nx, out, seen, depth + 1, '', max_text); return
		i = nx


def squares(n):
	a = area(n); W = a['header']['width']
	return [(i % W, i // W, c) for i, c in enumerate(a['cells'])]


def zones(n):
	h = area(n)['header']; out = {}
	for z in range(1, 9):
		name = nm(h['zone_name_%d' % z])
		forb, ch, mins = h['rest_forbidden_%d' % z], h['rest_chance_%d' % z], h['rest_minutes_%d' % z]
		rule = 'FORBIDDEN' if forb else ('safe' if not ch else '%d%% every %d min (event %d)' % (ch, mins, h['rest_event_%d' % z]))
		step = h['step_count_%d' % z]
		if ch and not forb:
			a = area(n); ev = a['events'].get(h['rest_event_%d' % z])
			if ev:
				k, b, _ = body(n, a, ev); rule += ': %s %s' % (k, b[:50])
		out[z - 1] = dict(name=name, rule=rule, forbidden=bool(forb), chance=ch, minutes=mins, event=h['rest_event_%d' % z],
			step=(step, h['step_event_%d' % z]))
	return out


def rest_rule(n, x, y):
	"""The rest rule on area n's square x,y: (zone dict)."""
	a = area(n); W = a['header']['width']
	return zones(n)[a['cells'][y * W + x]['zone']]


def exits(n):
	"""[(x, y, area, event)] the squares whose chain reaches a go_to_area."""
	a = area(n); out = []
	for x, y, c in squares(n):
		if not c['event']: continue
		todo = [c['event']]; seen = set()
		while todo:
			i = todo.pop()
			if not i or i in seen or i not in a['events']: continue
			seen.add(i); e = a['events'][i]; k, s, subs = body(n, a, e)
			if k == 'go_to_area': out.append((x, y, e['area'], i))
			todo += [e.get('chain', 0)] + [s_[1] for s_ in subs]
	return out


def cmd_areas(argv):
	for n in area_numbers():
		a = area(n); h = a['header']
		z = zones(n); used = sorted({c['zone'] for _, _, c in squares(n)})
		dests = sorted({d for _, _, d, _ in exits(n)})
		print('GEO%03d %-24s %2dx%-2d events %3d | rest: %s | to: %s' % (n, aname(n), h['width'], h['height'], len(a['events']),
			'; '.join('%s %s' % (z[i]['name'] or 'zone %d' % (i + 1), z[i]['rule'].split(' (event')[0]) for i in used),
			', '.join('%d' % d for d in dests) or '-'))


XY_STEP = {'north': (0, -1), 'east': (1, 0), 'south': (0, 1), 'west': (-1, 0)}
OPPOSITE = {'north': 'south', 'east': 'west', 'south': 'north', 'west': 'east'}


def across(n, x, y):
	"""' (reached across the map's edge from X,Y going E)' when the square is on the edge with that side open and the far
	side's square open toward it: the map wraps (Player 629: GEO011's way out east, walked at 23,12, is 0,12's e21)."""
	a = area(n); W, H = a['header']['width'], a['header']['height']; c = a['cells'][y * W + x]; out = []
	for side in ua.SIDES:
		dx, dy = XY_STEP[side]
		if 0 <= x + dx < W and 0 <= y + dy < H or c[side][1] in (14, 15): continue
		fx, fy = (x + dx) % W, (y + dy) % H; go = OPPOSITE[side]
		if a['cells'][fy * W + fx][go][1] not in (14, 15): out.append('from %d,%d going %s' % (fx, fy, go[0].upper()))
	return (' (reached across the map\'s edge %s)' % ', '.join(out)) if out else ''


def cmd_area(argv):
	n = int(argv[0]); a = area(n); h = a['header']; short = '--short' in argv
	print('GEO%03d %s (%dx%d), %d events, %d texts' % (n, aname(n), h['width'], h['height'], len(a['events']), len(a['texts'])))
	z = zones(n); used = {c['zone'] for _, _, c in squares(n)}
	for i in sorted(used):
		zz = z[i]; st = zz['step']
		print('  zone %d %-16s rest %s%s' % (i + 1, zz['name'], zz['rule'], ('; wanderers every %d steps: event %d' % st) if st[0] and st[1] else ''))
	for i in range(1, 9):
		r, c = h['entry_row_%d' % i], h['entry_column_%d' % i]
		if r or c: print('  entry %d at %d,%d' % (i, c, r))
	for x, y, c in squares(n):
		if not c['event']: continue
		out = []; chain(n, c['event'], out, set(), 1, max_text=70 if short else 0)
		if short:
			ks = [l.strip() for l in out]
			print('%2d,%-2d %s%s' % (x, y, ks[0] + (' (+%d)' % (len(ks) - 1) if len(ks) > 1 else ''), across(n, x, y)))
		else:
			print('%d,%d (zone %d)%s:' % (x, y, c['zone'] + 1, across(n, x, y))); print('\n'.join(out))


def state_var(e):
	"""The var an event writes (quest stage, set state, special item), or None."""
	k = ua.EVENTS[e['type']][0]
	return {'quest_stage': e.get('quest'), 'set_state': e.get('state'), 'special_item': e.get('item')}.get(k)


def cmd_event(argv):
	n, e = int(argv[0]), int(argv[1]); save = argv[argv.index('--save') + 1] if '--save' in argv else None
	out = []; seen = set(); chain(n, e, out, seen)
	sb = u.save_bytes(save) if save else None
	if sb:	# mark each line's event: [ran] / [not run] from the save's bits
		for j, l in enumerate(out):
			m = re.match(r'(\s*(?:[^:]*: )?)e(\d+) ', l)
			if m and int(m.group(2)) in seen: out[j] = l.replace('e%s ' % m.group(2), 'e%s %s ' % (m.group(2), '[ran]' if u.ran(sb, n, int(m.group(2))) else '[not run]'), 1)
	print('\n'.join(out))
	where = [(x, y) for x, y, c in squares(n) if c['event'] == e]
	if where: print('on squares: ' + ' '.join('%d,%d' % w for w in where))
	evs = area(n)['events']
	vs = sorted({v for i in seen if i in evs for v in (cond_var(evs[i]), state_var(evs[i])) if v is not None})
	for v in vs:
		print('  var %d = %s: %s' % (v, var_name(v), ('the save: %d (byte 0x%02X)' % (sb[u.SAVE_VARS + v], u.SAVE_VARS + v)) if sb else 'use --save SLOT'))


def cmd_state(argv):
	"""uabook.py state SLOT [N]: the save's area, square, the vars that are not 0 (by name), and the events that
	ran in each area (N: only area N, with each event's kind and first words)."""
	sb = u.save_bytes(argv[0]); only = int(argv[1]) if len(argv) > 1 else None
	print('%s: area %d %s at %d,%d, %02d:%d%d' % (u.save_path(argv[0]), sb[u.SAVE_AREA], aname(sb[u.SAVE_AREA]), sb[1024], sb[1025], sb[7], sb[6], sb[5]))
	if only is None:
		for v in range(64):
			if sb[u.SAVE_VARS + v]: print('  var %2d = %3d  %s' % (v, sb[u.SAVE_VARS + v], var_name(v)))
	for n in area_numbers():
		if only is not None and n != only: continue
		evs = area(n)['events']; r = [i for i in sorted(evs) if u.ran(sb, n, i)]
		if not r: continue
		if only is None: print('  GEO%03d %-18s ran %d of %d: %s' % (n, aname(n), len(r), len(evs), ' '.join('e%d' % i for i in r)))
		else:
			for i in r:
				k, s, _ = body(n, area(n), evs[i]); print('  e%-3d %s%s: %s' % (i, k, ' once' if evs[i].get('once') else '', s[:90]))


def cmd_square(argv):
	n, x, y = int(argv[0]), int(argv[1]), int(argv[2]); a = area(n); W = a['header']['width']
	c = a['cells'][y * W + x]
	print('GEO%03d %s %d,%d zone %d (%s, rest %s); walls N%s E%s S%s W%s' % (n, aname(n), x, y, c['zone'] + 1, zones(n)[c['zone']]['name'],
		zones(n)[c['zone']]['rule'], *[c[s][1] for s in ua.SIDES]) + across(n, x, y))
	if c['event']: cmd_event([n, c['event']] + argv[3:])
	else: print('no event')


def cmd_rest(argv):
	n = int(argv[0]); a = area(n); W, H = a['header']['width'], a['header']['height']; z = zones(n)
	print('GEO%03d %s: . safe  c chance  X forbidden  (digits under: zone)' % (n, aname(n)))
	print('    ' + ''.join('%d' % (x % 10) for x in range(W)))
	for y in range(H):
		row = ''
		for x in range(W):
			zz = z[a['cells'][y * W + x]['zone']]
			row += 'X' if zz['forbidden'] else ('.' if not zz['chance'] else 'c')
		print('%2d  %s' % (y, row))
	for i in sorted({c['zone'] for c in a['cells']}): print('  zone %d %s: %s' % (i + 1, z[i]['name'], z[i]['rule']))


def cmd_find(argv):
	pat = ' '.join(a for a in argv).upper()
	for n in area_numbers():
		a = area(n)
		for ti, t in enumerate(a['texts'], 1):
			if pat in t:
				evs = [i for i, e in a['events'].items() if ti in [v for k, v in e.items() if k.startswith(('text', 'answers', 'tale', 'password'))]]
				sq = ['%d,%d' % (x, y) for x, y, c in squares(n) if c['event'] in evs]
				print('GEO%03d text %d (events %s; squares %s): %s' % (n, ti, ' '.join(map(str, evs)) or '-', ' '.join(sq) or '-', t))


def cmd_monsters(argv):
	m = monsters()
	for k in ([int(argv[0])] if argv else sorted(m)): print('%3d %s' % (k, m.get(k, '?')))


def cmd_graph(argv):
	for n in area_numbers():
		ex = exits(n)
		if not ex: continue
		print('GEO%03d %s' % (n, aname(n)))
		by = {}
		for x, y, d, e in ex: by.setdefault(d, []).append('%d,%d' % (x, y))
		for d, sq in sorted(by.items()): print('   -> GEO%03d %-24s from %s' % (d, aname(d), ' '.join(sorted(set(sq)))))


ROUTE = """The story order (the CRPG Addict, "The Heirs to Skull Crag: Won!", 2025-02-19, from memory, not step by step;
the area files fill the gaps; areas by `uabook graph` and `uabook find`):
  1. Skull Crag town (GEO005 at the start; GEO006 / GEO007 as the story moves on) and the keep (GEO008): Dutiocs.
  2. The shield in the ogre caverns SE of Skull Crag (GEO011 CREEPY CAVES: ogres, rakshasa, minotaurs, drow).
  3. The lance with the giants NW (GEO012 DRAGON CAVE: hill giants, a dragon; GEO013 FIRE PASS: fire giants, efreet).
  4. The sword with the minotaurs N.
  5. The keys (key of wrath / ire / rage, the jagged key), the secret caverns, the Great Hall; the keep's last fight
     (GEO018) and the end (GEO019).
  Side areas: GEO015 HALFLING VILLAGE, GEO017 OVERLAND MINIS (griffon and displacer lairs, lizard men, the elven
  village), GEO025 KEEP-KALLITHREA. The overland is GEO001 DRAGONJAW MTS.
  Party notes: CLARANA is the only cleric (FIX is slow: temples matter); vampires drain levels (the Addict lost 2-4
  on four members: hand back as the drain stop)."""


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	c = argv[0]
	if c == 'route': print(ROUTE); return 0
	f = globals().get('cmd_' + c)
	if not f: print(__doc__); return 2
	f(argv[1:]); return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
