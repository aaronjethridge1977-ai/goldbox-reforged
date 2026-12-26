#!/usr/bin/env python3
"""uawalk.py: walking in Unlimited Adventures (Heirs to Skull Crag) (Coach 44).

  uawalk.py where               the square and facing (RAM), the area loaded (its header found in RAM), the zone and
                                its rest rule, the event on the square
  uawalk.py route X Y [--through]   the way from here to X,Y on this area's walls (GEO file), round every event
                                square but the goal (each kind printed); --through: go walks it across the events printed.
                                With no way round, the way crossing the fewest: texts first, transfers, fights and
                                quest squares last (Player 633: not the keep gate). Stairs and teleports within the
                                area that only ask YES are taken ('then YES at the stairs -> X,Y'; GEO015's maze);
                                the square they land on is walked off, even when it holds the way back (seen, Coach
                                57: GEO008 8,8 YES -> 6,16 'ARRIVED AT THE PANTRY', walking, nothing asked)
  uawalk.py go X Y [--through]  walk that way (to the first stairs: answer YES, go again): turns and steps by keys,
                                the square checked in RAM after each step;
                                texts (PRESS RETURN) are printed and passed; stops on anything else. With no way
                                round the events it refuses (exit 4) unless --through
  uawalk.py safe                the nearest squares where the zone lets the party rest safely, reachable round events
  uawalk.py steps NNEES         walk these sides (N E S W), the same checks
  uawalk.py map [R]             the area's map (R: only R squares round the party): @ the party, letters the events
                                (c fight, t text, $ treasure, > transfer, ? choice, s shop/temple/inn, ! other), | and _
                                walls that block
  uawalk.py area                the loaded area only (number and name)

The map's walls are the files' (strongbox walk.passable: a side blocks when its obstruction is 14 or 15); an open side
on the map's edge leads across to the far side (the map wraps: Coach 50, GEO011's way out east at 23,12); locked doors
count as open (UA says nothing at a locked door without its key: the walk stops there as 'blocked'). A side's code is
its own: a door can be one way (seen, Coach 57: GEO010 19,11's secret door north is code 5, bashed open; 19,10's
south side is 14 and the game refuses that step: no way back through it).
Exit: 0 arrived / done; 3 stopped on a menu, a fight or a question (the screen printed: decide, then go on);
4 blocked (the square did not change); 5 moved off the route (a teleport, a transfer, a turn-back text).
Settings: uacore.py. The area: GEO file headers matched in RAM (cached in /tmp/uawalk_<pid>.json); UA_AREA=N forces it.
"""
import json, os, re, sys, time, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u
import uabook as book

ua = u.reader(); walk = ua.walk
SIDES = ua.SIDES; STEP = {'north': (-1, 0), 'east': (0, 1), 'south': (1, 0), 'west': (0, -1)}
FACE = {'north': 0, 'east': 2, 'south': 4, 'west': 6}
LET = {'combat': 'c', 'combat_pick_one': 'c', 'encounter': 'c', 'text': 't', 'npc_says': 't', 'treasure': '$',
	'combat_treasure': '$', 'go_to_area': '>', 'teleport': '>', 'stairs': '>', 'guided_tour': '>', 'choice_buttons': '?',
	'choice_list': '?', 'yes_no': '?', 'password': '?', 'who_tries': '?', 'who_pays': '?', 'shop': 's', 'temple': 's',
	'small_town': 's', 'tavern': 's', 'training': 's', 'vault': 's', 'camp': 's', 'tavern_tales': 's'}


def _file(n):
	return open(os.path.join(u.DSN, 'GEO%03d.DAT' % n), 'rb').read()


def signature(n):
	"""The area's name and zone names (header bytes 118-262): they stay as in the file in RAM (some header bytes
	don't); in RAM the header (file offset 24) is followed by the map (file offset 322)."""
	return _file(n)[24 + 118:24 + 262]


def loaded_area(m):
	"""The number of the area whose header sits in RAM (cached by address; ties broken by the map after it)."""
	if os.environ.get('UA_AREA'): return int(os.environ['UA_AREA'])
	cache = '/tmp/uawalk_%d.json' % m.m.pid
	try:
		c = json.load(open(cache)); addr, n = int(c['addr']), int(c['area'])
		if m.rd(addr, 144) == signature(n): return n
	except (OSError, ValueError, KeyError): pass
	ram = m.rd(0, 0xA0000); hits = []
	for n in book.area_numbers():
		sig = signature(n); i = ram.find(sig)
		while i >= 0:
			hdr = i - 118; d = _file(n); cells = d[322:322 + 6 * 64]
			same = sum(1 for k in range(len(cells)) if ram[hdr + 290 + k] == cells[k])
			hits.append((same, i, n)); i = ram.find(sig, i + 1)
	if not hits: return None
	hits.sort(reverse=True); same, i, n = hits[0]
	if len(hits) > 1: print('uawalk: area headers in RAM: %s; GEO%03d taken (its map matches best)' % (
		' '.join('GEO%03d@%05X(%d)' % (n_, i_, s_) for s_, i_, n_ in hits), n), file=sys.stderr)
	json.dump(dict(addr=i, area=n), open(cache, 'w'))
	return n


def ev_kind(n, e):
	a = book.area(n); ev = a['events'].get(e)
	return ua.EVENTS[ev['type']][0] if ev else '?'


def chain_kinds(n, first):
	"""'text+combat': the kinds of every event the square's chain can reach (its next events and branches), in order,
	each once (Player 642: GEO010 8,12 printed 'text', e85, though its chain goes on to e67, an IRON GOLEM fight)."""
	a = book.area(n); out = []; todo = [first]; seen = set()
	while todo:
		i = todo.pop(0)
		if not i or i in seen or i not in a['events']: continue
		seen.add(i); e = a['events'][i]; k, s_, subs = book.body(n, a, e)
		if k not in out: out.append(k)
		todo += [e.get('chain', 0)] + [x for l, x in subs]
	return '+'.join(out) or '?'


def event_squares(n):
	"""{(x, y): 'kind+kind'} for every square with an event: the kinds along its whole chain (chain_kinds)."""
	return {(x, y): chain_kinds(n, c['event']) for x, y, c in book.squares(n) if c['event']}


def soft(kinds):
	"""Only texts on the square (SOFT): a 'text+combat' chain is not."""
	return all(k in SOFT for k in kinds.split('+'))


def letter(kinds):
	"""The map's letter for a square's kinds: the gravest one (a fight before a question, a treasure, a shop, stairs, a text)."""
	ls = [LET.get(k, '!') for k in kinds.split('+')]
	return next((c for c in 'c!?$s>t' if c in ls), '!')


def passable(a, y, x, side):
	"""walk.passable, and across the map's edge: an open side on the edge leads to the far side's square (the map
	wraps: Player 629, GEO011 23,12 east gave 0,12's DOES THE PARTY LEAVE THE CAVERN?; 0,12's west side open too)."""
	to = walk.passable(a, y, x, side)
	if to: return to
	h, w = a['header']['height'], a['header']['width']; dy, dx = STEP[side]
	if 0 <= y + dy < h and 0 <= x + dx < w: return None
	if a['cells'][y * w + x][side][1] in (14, 15): return None
	return ((y + dy) % h, (x + dx) % w)


def spread(a, starts):
	"""walk.spread with the edges wrapped (passable above)."""
	way = {s_: None for s_ in starts}; q = collections.deque(starts)
	while q:
		at = q.popleft()
		for side in SIDES:
			to = passable(a, at[0], at[1], side)
			if to and to not in way: way[to] = (at, side); q.append(to)
	return way


def bfs(n, start, goal, avoid):
	a = book.area(n); s = (start[1], start[0]); g = (goal[1], goal[0])
	way = {s: None}; q = collections.deque([s])
	while q:
		at = q.popleft()
		if at == g: break
		for side in SIDES:
			to = passable(a, at[0], at[1], side)
			if to and to not in way and ((to[1], to[0]) not in avoid or to == g):
				way[to] = (at, side); q.append(to)
	if g not in way: return None
	sides = []; p = g
	while way[p]: sides.append(way[p][1]); p = way[p][0]
	return sides[::-1]


SOFT = ('text', 'npc_says')	# events that only show a text: crossed first when no clean way (Player 633: the inn's)


def stairs(n):
	"""{(x, y): (x2, y2)}: the area's stairs and teleports within it that ask nothing of the party but YES (no
	condition, no entry point): uabook's 'to this area at X,Y' (the event's column, row; Player 633, GEO015's maze)."""
	a = book.area(n); out = {}; hd = a['header']
	for x, y, c in book.squares(n):
		e = a['events'].get(c['event']) if c['event'] else None
		if not e or ua.EVENTS[e['type']][0] not in ('stairs', 'teleport'): continue
		if e.get('condition') or e.get('to_entry_point') or e.get('chain_when'): continue
		x2, y2 = e.get('column', 0), e.get('row', 0)
		if 0 <= x2 < hd['width'] and 0 <= y2 < hd['height'] and (x2, y2) != (x, y): out[(x, y)] = (x2, y2)
	return out


def search(n, start, goal, mode, use_stairs=True):
	"""The cheapest way (Dijkstra): [(kind, value)] moves, ('side', 'north') or ('stairs', (x2, y2)) (YES at the
	stairs square). mode 'clean': no event square but the goal and stairs; 'weighted': texts cost 20 a square, stairs 5,
	every other event 1000 (Player 633: the shortest way took the keep gate, 14,3, that puts the party back);
	'through': the shortest, events or not."""
	import heapq
	a = book.area(n); ev = event_squares(n); ev.pop(tuple(start), None); st = stairs(n) if use_stairs else {}
	s0 = (start[1], start[0]); g = (goal[1], goal[0])

	def enter(yx):
		xy = (yx[1], yx[0])
		if yx == g or xy not in ev: return 1
		if mode == 'through': return 1
		if xy in st: return 5
		if mode == 'clean': return None
		return 20 if soft(ev[xy]) else 1000
	# a node is (square, arrived by stairs): a stairs square walked onto is taken (YES), its only way on; one the
	# party arrived on by stairs (or starts on) is walked off (Coach 57, Player 640: GEO010's 12,6 lands on 10,14, the
	# way back up; taking it again shut the route into the north labyrinth: 'no way' to 16,11 from 18,10)
	n0 = (s0, True); best = {n0: 0}; way = {n0: None}; q = [(0, n0)]; end = None
	while q:
		d, node = heapq.heappop(q); at, arrived = node
		if at == g: end = node; break
		if d > best[node]: continue
		nxt = []
		if (at[1], at[0]) in st and not arrived:
			x2, y2 = st[(at[1], at[0])]; nxt.append((((y2, x2), True), ('stairs', (x2, y2)), 1))
		else:
			for side in SIDES:
				to = passable(a, at[0], at[1], side)
				if to: nxt.append(((to, False), ('side', side), enter(to)))
		for to, mv, c in nxt:
			if c is None or d + c >= best.get(to, 1e9): continue
			best[to] = d + c; way[to] = (node, mv); heapq.heappush(q, (d + c, to))
	if end is None: return None
	moves = []; p = end
	while way[p]: moves.append(way[p][1]); p = way[p][0]
	return moves[::-1]


def legs(n, start, goal, through=False, use_stairs=True):
	"""(legs, crossed): legs [(sides, stairs_to or None)], walked one after another (YES at each stairs square);
	crossed: the event squares entered on the way (not the goal), each with its kind."""
	moves = search(n, start, goal, 'clean', use_stairs) or search(n, start, goal, 'weighted', use_stairs)
	# --through (go's consent to the events crossed) takes the same way: the weighted one, not the plain shortest
	# (Player 633: the shortest took the keep gate)
	if moves is None: return None, []
	ev = event_squares(n); a = book.area(n); W_, H_ = a['header']['width'], a['header']['height']
	out = [[[], None]]; crossed = []; x, y = start
	for k, v in moves:
		if k == 'stairs':
			out[-1][1] = v; out.append([[], None]); x, y = v; continue
		x, y = (x + STEP[v][1]) % W_, (y + STEP[v][0]) % H_; out[-1][0].append(v)
		if (x, y) in ev and (x, y) != tuple(goal): crossed.append('%d,%d %s' % (x, y, ev[(x, y)]))
	return [tuple(l) for l in out if l[0] or l[1]], crossed


def plan(n, start, goal, through=False):
	"""(sides, crossed): one leg, no stairs taken (cmd_safe; legs() for route and go)."""
	ls, crossed = legs(n, start, goal, through, use_stairs=False)
	return (ls[0][0] if ls else [], crossed) if ls is not None else (None, [])


def short(sides):
	out = []
	for sd in sides:
		c = sd[0].upper()
		if out and out[-1][0] == c: out[-1][1] += 1
		else: out.append([c, 1])
	return ' '.join('%s%d' % (c, k) if k > 1 else c for c, k in out)


def cmd_where(m, argv):
	x, y, f = m.square(); n = loaded_area(m)
	t, bar, ls = u.screen()
	s = '%d,%d %s' % (x, y, u.FACING.get(f, f))
	if n:
		z = book.rest_rule(n, x, y); a = book.area(n); W = a['header']['width']; e = a['cells'][y * W + x]['event']
		s += ' | GEO%03d %s | zone %s: rest %s' % (n, book.aname(n), z['name'], z['rule'].split(':')[0])
		if e: s += ' | event %d %s here' % (e, chain_kinds(n, e))
	else: s += ' | the area not found in RAM'
	print(s + ' | ' + (bar or '(no bar)'))
	return 0


def cmd_area(m, argv):
	n = loaded_area(m); print('GEO%03d %s' % (n, book.aname(n)) if n else 'not found'); return 0


def cmd_route(m, argv):
	gx, gy = int(argv[0]), int(argv[1]); x, y, f = m.square(); n = loaded_area(m)
	ls, crossed = legs(n, (x, y), (gx, gy), '--through' in argv)
	if ls is None: print('no way from %d,%d to %d,%d on GEO%03d' % (x, y, gx, gy, n)); return 4
	print('%d,%d -> %d,%d: %d steps: %s' % (x, y, gx, gy, sum(len(l[0]) for l in ls), say_legs(ls)))
	cr = [c for c in crossed if not c.endswith(' stairs') and not c.endswith(' teleport')]
	if cr: print('  no way round the events: crosses ' + '; '.join(cr))
	return 0


def leg_end(n, start, sides):
	hd = book.area(n)['header']; x, y = start
	for sd in sides: x, y = (x + STEP[sd][1]) % hd['width'], (y + STEP[sd][0]) % hd['height']
	return (x, y)


def say_legs(ls):
	"""'W S2, then YES at the stairs -> 14,11, then E S3'."""
	out = []
	for sides, to in ls:
		out.append(short(sides) or '(here)')
		if to: out.append('YES at the stairs -> %d,%d' % to)
	return ', then '.join(out)


def turn_to(m, side):
	for attempt in range(3):	# a key pressed while the game finishes a text is lost (seen after a 2-page text)
		x, y, f = m.square(); d = (FACE[side] - f) % 8
		if not d: return
		if d == 2: u.keys('Right')
		elif d == 6: u.keys('Left')
		else: u.keys('Right', 'wait=0.3', 'Right')
		t0 = time.time()
		while time.time() - t0 < 1.2 and m.square()[2] != FACE[side]: time.sleep(0.05)


def settle(m, event=False):
	"""After a step: pass PRESS RETURN texts (printed); return the bar when walking, else (stopped) the screen.
	EVENT: the square has an event in the files: watch the walking bar longer (seen, Coach 45: Lunit's and Dutiocs'
	texts came well after the bar was back, and go said 'arrived' over them)."""
	time.sleep(0.35); n = 0; late = 2.0 if event else 0.5
	while True:
		t0 = time.time()
		while True:
			t, bar, ls = u.screen()
			if u.walking(bar) or 'PRESS RETURN' in bar or 'PRESS ENTER' in bar: break
			if time.time() - t0 > 2.5: break
			time.sleep(0.2)
		if u.walking(bar):
			# an event starts a moment after the step (seen: the bar back, then the text): walking twice, 0.5 s apart
			t1 = time.time()
			while time.time() - t1 < late:
				time.sleep(0.25); t, bar, ls = u.screen()
				if not u.walking(bar): break
			if u.walking(bar): return None
			late = 0.5; continue
		if 'PRESS RETURN' in bar or 'PRESS ENTER' in bar:
			body = [s.strip() for y, s, _ in t if 128 <= y < 168 and s.strip()]
			print('   text: ' + ' / '.join(body)); u.keys('Return'); time.sleep(0.6); n += 1
			if n > 20: return ls
			continue
		return ls


def why_blocked(n, x, y, sd):
	"""': the map's wall code ...' for a refused step (Player 631: 10,12 E was a wall code 14 and steps didn't say)."""
	if not n: return ''
	try:
		a = book.area(n); W = a['header']['width']; c = a['cells'][y * W + x][sd][1]
	except (IndexError, KeyError, TypeError): return ''
	if c == walk.BLOCKED: return ': the map has a wall there (code 14: no way through)'
	if c == walk.FALSE_DOOR: return ': the map has a false door there (code 15: looks like a door, is a wall)'
	return (': the map shows that side open (code %d): a locked door without its key (UA says nothing), or an event '
		'turned the party back (uabook square %d %d %d)' % (c, n, x, y))


def walk_sides(m, sides, goal=None):
	x, y, f = m.square(); n = loaded_area(m); evs = event_squares(n) if n else {}
	for i, sd in enumerate(sides):
		turn_to(m, sd)
		want = (x + STEP[sd][1], y + STEP[sd][0])
		if n: hd = book.area(n)['header']; want = (want[0] % hd['width'], want[1] % hd['height'])	# across the edge
		for attempt in range(2):
			u.keys('Up')
			t0 = time.time()
			while time.time() - t0 < 1.2 and m.square()[:2] == (x, y): time.sleep(0.05)
			stop = settle(m, m.square()[:2] in evs)
			if m.square()[:2] != (x, y) or stop: break
		nx, ny, nf = m.square()
		if (nx, ny) == (x, y) and not stop:
			print('blocked at %d,%d going %s (step %d of %d)%s' % (x, y, sd, i + 1, len(sides), why_blocked(n, x, y, sd))); return 4
		if (nx, ny) != want and (nx, ny) != (x, y):
			print('moved off the route: at %d,%d (wanted %d,%d)' % (nx, ny, *want))
			if stop: print('the screen:'); [print('  ' + s) for s in stop]
			return 5
		x, y = nx, ny
		if stop:
			print('stopped at %d,%d (step %d of %d); the screen:' % (x, y, i + 1, len(sides))); [print('  ' + s) for s in stop]
			return 3
	print('arrived %d,%d %s' % (x, y, u.FACING.get(m.square()[2])))
	return 0


def cmd_go(m, argv):
	gx, gy = int(argv[0]), int(argv[1]); x, y, f = m.square(); n = loaded_area(m)
	t, bar, ls = u.screen()
	if not u.walking(bar): print('not walking: %s' % bar); return 3
	ls, crossed = legs(n, (x, y), (gx, gy), '--through' in argv)
	if ls is None: print('no way from %d,%d to %d,%d on GEO%03d' % (x, y, gx, gy, n)); return 4
	cr = [c for c in crossed if not c.endswith(' stairs') and not c.endswith(' teleport')]
	print('%d,%d -> %d,%d: %s%s' % (x, y, gx, gy, say_legs(ls), ('  (crosses ' + '; '.join(cr) + ')') if cr else ''))
	if cr and '--through' not in argv:
		print('REFUSED (exit 4): no way round the events (Coach 44: a fallback walked a tunnel-collapse trap and the keep '
			'gate); check them (uabook square), then --through, or go to a nearer square'); return 4
	sides, to = ls[0]
	r = walk_sides(m, sides, (gx, gy))
	if to and r == 3 and m.square()[:2] == leg_end(n, (x, y), sides):	# the stairs ask (Player 633: GEO015's maze)
		print('at the stairs (they go to %d,%d): answer YES, then uawalk.py go %d %d again' % (to + (gx, gy)))
	return r


def cmd_steps(m, argv):
	sd = {'N': 'north', 'E': 'east', 'S': 'south', 'W': 'west'}
	sides = [sd[c] for c in ''.join(argv).upper() if c in sd]
	t, bar, ls = u.screen()
	if not u.walking(bar): print('not walking: %s' % bar); return 3
	return walk_sides(m, sides)


def cmd_safe(m, argv):
	x, y, f = m.square(); n = loaded_area(m); a = book.area(n); W = a['header']['width']; z = book.zones(n)
	ev = event_squares(n); out = []
	for (sy, sx) in spread(a, [(y, x)]):
		zz = z[a['cells'][sy * W + sx]['zone']]
		if zz['forbidden'] or zz['chance'] or (sx, sy) in ev: continue
		sides = bfs(n, (x, y), (sx, sy), set(ev) - {(x, y)})
		if sides is not None: out.append((len(sides), sx, sy, zz['name']))
	if out:
		for k, sx, sy, nm_ in sorted(out)[:8]: print('%d,%d zone %s: %d steps' % (sx, sy, nm_, k))
		return 0
	near = []
	for (sy, sx) in spread(a, [(y, x)]):
		zz = z[a['cells'][sy * W + sx]['zone']]
		if zz['forbidden'] or zz['chance'] or (sx, sy) in ev: continue
		sides, crossed = plan(n, (x, y), (sx, sy), True)
		if sides is not None: near.append((len(crossed), len(sides), sx, sy, zz['name'], crossed))
	if not near: print('no safe square reachable on GEO%03d (uabook rest %d)' % (n, n)); return 4
	print('no safe square round the events; across them (check each: uabook square %d X Y; then go X Y --through):' % n)
	for c, k, sx, sy, nm_, crossed in sorted(near)[:6]: print('%d,%d zone %s: %d steps, crosses %s' % (sx, sy, nm_, k, '; '.join(crossed)))
	return 0


def cmd_map(m, argv):
	x0, y0, f = m.square(); n = loaded_area(m); a = book.area(n); W, H = a['header']['width'], a['header']['height']
	r = int(argv[0]) if argv else 99; ev = event_squares(n)
	xs = range(max(0, x0 - r), min(W, x0 + r + 1)); ys = range(max(0, y0 - r), min(H, y0 + r + 1))
	print('GEO%03d %s, the party at %d,%d %s' % (n, book.aname(n), x0, y0, u.FACING.get(f)))
	print('    ' + ''.join('%-2d' % (x % 100) if x % 5 == 0 else '  ' for x in xs))
	blk = lambda x, y, s: a['cells'][y * W + x][s][1] in (walk.BLOCKED, walk.FALSE_DOOR)
	for y in ys:
		row = ''; under = ''
		for x in xs:
			ch = '@' if (x, y) == (x0, y0) else letter(ev[(x, y)]) if (x, y) in ev else '.'
			row += ch + ('|' if blk(x, y, 'east') else ' ')
			under += ('_' if blk(x, y, 'south') else ' ') + ' '
		print('%2d  %s' % (y, row)); print('    ' + under)
	return 0


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	f = globals().get('cmd_' + argv[0])
	if not f: print(__doc__); return 2
	return f(u.Mem(), argv[1:])


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
