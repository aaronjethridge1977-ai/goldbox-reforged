#!/usr/bin/env python3
"""dqwalk.py: The Dark Queen of Krynn: walk the party (Coach 38, the shared walking tool, as fight.py is for fights).
It reads the party's square and facing and the loaded map from the running game's memory, routes on the map's
walls (GEO.GLB), steps, and reads the screen after each step (dqtext: exact). DISPLAY from the environment (the
Player's DOSBox: :96), or DQ_DOSBOX_PID; the game files from DQ_ROOT (default ~/gbr/player_lab/dqroot).

  dqwalk.py where               map block, x,y, facing, the square's event id; the party's HP; the bar
  dqwalk.py go X Y [--avoid X,Y ...] [--keep X,Y ...] [--events LIST | --no-avoid] [--through N] [--dry]
                                walk to X,Y by the shortest route (BFS over the walls and doors) that avoids the
                                squares whose event id is in the map's avoid list (dqwalk.json: pits, teleporters,
                                stairs, lairs as the Player found them; --events 2,8,32-63 sets the list, --no-avoid
                                none) and --avoid's squares; --keep allows squares the list would avoid; X,Y itself is
                                always allowed. After each step: a text that ends in PRESS RETURN is pressed through
                                (each printed; up to --through, default 8) and the walk goes on when the walking menu
                                comes back on the route's square; anything else stops it.
  dqwalk.py steps MOVES [--through N]
                                walk compass letters (NNEES...) from the facing in memory, the same checks per step
  dqwalk.py route X Y [go's avoid options]   print the route only (letters), no walking
  dqwalk.py map [--block N]     the map: each reachable square's event id (. none, # not reachable), the party @
Exit: 0 there (or done); 2 no route; 3 stopped: a menu, a fight, a prompt (the screen is printed); 4 blocked (a
step didn't move the party: a wall or a closed door); 5 moved off the route (stairs, a teleporter, an event's move).

What memory holds (DQK.EXE, coach3 c38, 2026-12-23; offsets from DQK's PSP as in fight.py):
- PSP+0x3EDD0: x, y, facing (0 N, 2 E, 4 S, 6 W) bytes; a save copies them to bytes 1024-1026. Seen: Right from S
  read 6 (W); Up then read x - 1.
- PSP+0x57C10: the loaded GEO block (its header and walls as in GEO.GLB; the first 200 bytes match the file's block,
  so the block is found by matching; the rest of the RAM copy differs from the file and isn't read).
- GEO info byte: & 127 is the square's event id when bit 7 is set (Player 502's avoid list for block 5).
"""
import json, os, struct, sys, time
from collections import deque
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fight

ROOT = os.environ.get('DQ_ROOT', os.path.expanduser('~/gbr/player_lab/dqroot'))
POS, GEOBUF = 0x3EDD0, 0x57C10
FACE = 'NESW'
D = [(0, -1), (1, 0), (0, 1), (-1, 0)]
HERE = os.path.dirname(os.path.abspath(__file__))
_K = None


def fastkeys(*steps):
	"""fight.keys without a process per call: keys.py loaded once (its key() and sleep for wait=)."""
	global _K
	if _K is None:
		import importlib.util
		spec = importlib.util.spec_from_file_location('dq_keys', fight.KEYS); _K = importlib.util.module_from_spec(spec)
		spec.loader.exec_module(_K)
	for s in steps:
		if s.startswith('wait='): time.sleep(float(s[5:]))
		else: _K.key(s)


fight.keys = fastkeys	# for fight's helpers too (light_row ...)


def read_glb(p):
	d = open(p, 'rb').read(); first = struct.unpack_from('<I', d, 0x14)[0]
	offs = [struct.unpack_from('<I', d, 0x14 + 4 * i)[0] for i in range((first - 0x14) // 4)] + [len(d)]
	return {i: d[offs[i]:offs[i + 1]] for i in range(len(offs) - 1)}


_GEO = None
def geo_blocks():
	global _GEO
	if _GEO is None: _GEO = read_glb(os.path.join(ROOT, 'DISK3', 'GEO.GLB'))
	return _GEO


def pos(m):
	x, y, f = m.rd(m.psp + POS, 3)
	return x, y, FACE[(f // 2) % 4]


def block(m):
	"""The loaded GEO block: the one whose first 200 bytes are at PSP+0x57C10 (else anywhere in RAM)."""
	r = m.rd(m.psp + GEOBUF, 200)
	for k, d in geo_blocks().items():
		if r == d[:200]: return k
	ram = m.rd(0, 0xA0000)
	for k, d in geo_blocks().items():
		if ram.find(d[:200]) >= 0: return k
	return None


class Map:
	def __init__(self, k):
		d = geo_blocks()[k]; self.k = k
		self.H, self.W = d[0], d[1]; n = self.W * self.H; o = 8
		self.wne, self.wsw, self.info, self.door = d[o:o+n], d[o+n:o+2*n], d[o+2*n:o+3*n], d[o+3*n:o+4*n]

	def wall(self, x, y, s):
		c = y * self.W + x; return [self.wne[c] >> 4, self.wne[c] & 15, self.wsw[c] >> 4, self.wsw[c] & 15][s]

	def ok(self, x, y, s):
		return self.wall(x, y, s) == 0 or (self.door[y * self.W + x] >> (2 * s)) & 3

	def event(self, x, y):
		v = self.info[y * self.W + x]; return v & 127 if v & 128 else 0

	def inside(self, x, y): return 0 <= x < self.W and 0 <= y < self.H

	def bfs(self, x0, y0, banned=frozenset()):
		prev = {(x0, y0): None}; q = deque([(x0, y0)])
		while q:
			x, y = q.popleft()
			for s, (dx, dy) in enumerate(D):
				nx, ny = x + dx, y + dy
				if self.inside(nx, ny) and (nx, ny) not in prev and (nx, ny) not in banned \
						and self.ok(x, y, s) and self.ok(nx, ny, (s + 2) % 4):
					prev[(nx, ny)] = ((x, y), FACE[s]); q.append((nx, ny))
		return prev

	def route(self, a, b, banned=frozenset()):
		prev = self.bfs(a[0], a[1], banned - {b}); t = b; p = []
		if t not in prev: return None
		while prev[t]: t, f = prev[t]; p.append(f)
		return ''.join(reversed(p))


def ranges(s):
	out = set()
	for part in str(s).replace(' ', '').split(','):
		if not part: continue
		if '-' in part: a, b = part.split('-'); out.update(range(int(a), int(b) + 1))
		else: out.add(int(part))
	return out


def avoid_set(mp, opts):
	if opts.get('no_avoid'): ev = set()
	elif opts.get('events') is not None: ev = ranges(opts['events'])
	else:
		try: ev = ranges(json.load(open(os.path.join(HERE, 'dqwalk.json'))).get(str(mp.k), {}).get('events', ''))
		except OSError: ev = set()
	banned = {(x, y) for y in range(mp.H) for x in range(mp.W) if mp.event(x, y) in ev}
	banned |= set(opts.get('avoid', [])); banned -= set(opts.get('keep', []))
	return banned


# ---- the screen ----
def look():
	t = fight.text(); bar = ' '.join(fight.lines(t, 185))
	box = [s.strip() for y, s, _ in t if 124 <= y < 185 and s.strip()]
	return t, bar, box


def walking(bar): return bar.startswith('AREA ')


def show(t, y0=0):
	for y, s, _ in t:
		if y >= y0 and s.strip(): print('  %3d: %s' % (y, s.rstrip()))


HOLD = float(os.environ.get('DQ_WALK_HOLD', '0.6'))


def settle(t_max=8):
	"""After a key: look every ~0.1 s until the bar and the text box have held still for HOLD s (an event's text
	starts ~0.1 s after the step, seen, and types out letter by letter); the last look."""
	t0 = time.time(); last = None; since = t0
	while True:
		t, bar, box = look(); k = (bar, tuple(box)); now = time.time()
		if k != last: last = k; since = now
		elif bar and now - since >= HOLD: return t, bar, box
		if now - t0 > t_max: return t, bar, box
		time.sleep(0.05)


def turn_to(m, f):
	cur = pos(m)[2]; d = (FACE.index(f) - FACE.index(cur)) % 4
	for key in {1: ['Right'], 2: ['Right', 'Right'], 3: ['Left']}.get(d, []):
		fight.keys(key, 'wait=0.15')
	t0 = time.time()
	while pos(m)[2] != f and time.time() - t0 < 2: time.sleep(0.05)
	return pos(m)[2] == f


_shown = ()


def step(m, f, through=8):
	"""One step facing f. Returns (code, square): 0 walked (texts pressed through), 3 stopped, 4 blocked."""
	if not turn_to(m, f): print('turn to %s failed (facing %s)' % (f, pos(m)[2])); return 3, pos(m)
	a = pos(m); fight.keys('Up', 'wait=0.05')
	t, bar, box = settle()
	n = 0; global _shown
	while True:
		if box and tuple(box) != _shown:	# a text left in the box from the last step isn't printed again
			for s in box: print('  text: ' + s)
		_shown = tuple(box)
		if walking(bar): break	# the walking menu (a text may stay in the box: THE ILLUSIONARY WALL IS ..., seen)
		if 'PRESS RETURN' in bar and n < through:
			n += 1; fight.keys('Return', 'wait=0.1'); t, bar, box = settle(); continue
		print('STOP at %d,%d %s, the bar: %s' % (*pos(m), bar)); return 3, pos(m)
	b = pos(m)
	if b[:2] == a[:2]: return 4, b
	return 0, b


def walk(m, mp, moves, through, target=None):
	for i, f in enumerate(moves):
		a = pos(m); want = (a[0] + D[FACE.index(f)][0], a[1] + D[FACE.index(f)][1])
		code, b = step(m, f, through)
		ev = mp.event(b[0], b[1]) if mp and mp.inside(b[0], b[1]) else 0
		if code == 3: return 3
		if code == 4: print('BLOCKED at %d,%d facing %s (step %d of %d, %s)' % (*b, i + 1, len(moves), moves)); return 4
		if b[:2] != want:
			print('MOVED to %d,%d %s (expected %d,%d; step %d of %d)' % (*b, *want, i + 1, len(moves))); return 5
		if ev: print('  at %d,%d: event %d' % (b[0], b[1], ev))
	x, y, f = pos(m); print('at %d,%d facing %s%s' % (x, y, f, '' if target is None or (x, y) == target else ' (target %d,%d)' % target))
	return 0


# ---- commands ----
def parse(argv):
	o = {'avoid': [], 'keep': [], 'events': None, 'no_avoid': False, 'through': 8, 'dry': False, 'block': None}; rest = []
	i = 0
	def sq(s): x, y = s.split(','); return int(x), int(y)
	while i < len(argv):
		a = argv[i]
		if a in ('--avoid', '--keep'):
			i += 1
			while i < len(argv) and not argv[i].startswith('--'): o[a[2:]].append(sq(argv[i])); i += 1
			continue
		if a == '--events': o['events'] = argv[i + 1]; i += 2; continue
		if a == '--no-avoid': o['no_avoid'] = True; i += 1; continue
		if a == '--through': o['through'] = int(argv[i + 1]); i += 2; continue
		if a == '--block': o['block'] = int(argv[i + 1]); i += 2; continue
		if a == '--dry': o['dry'] = True; i += 1; continue
		rest.append(a); i += 1
	return o, rest


def cmd_where(m, o):
	k = block(m); x, y, f = pos(m)
	ev = Map(k).event(x, y) if k is not None else 0
	print('map block %s  at %d,%d facing %s  event %d' % (k, x, y, f, ev))
	for w in fight.party(m): print('  %-16s HP %3d/%-3d %s' % (w.name, w.hp, w.hpmax, w.st()))
	t, bar, box = look()
	for s in box: print('  text: ' + s)
	print('  bar: ' + bar)


def get_map(m, o):
	k = o['block'] if o['block'] is not None else block(m)
	if k is None: sys.exit('dqwalk: the loaded map is not one of GEO.GLB\'s blocks (in a fight or a menu?): --block N')
	return Map(k)


def cmd_route(m, o, rest, go):
	if len(rest) < 2: sys.exit('usage: dqwalk.py %s X Y' % ('go' if go else 'route'))
	mp = get_map(m, o); x, y, f = pos(m); t = (int(rest[0]), int(rest[1]))
	r = mp.route((x, y), t, frozenset(avoid_set(mp, o)))
	print('block %d from %d,%d %s to %d,%d: %s' % (mp.k, x, y, f, t[0], t[1], r if r is not None else 'NO ROUTE'))
	if r is None: return 2
	if not go or o['dry']: return 0
	t0, bar, box = look()
	if not walking(bar): print('not on the walking menu: %s' % bar); return 3
	return walk(m, mp, r, o['through'], t)


def cmd_steps(m, o, rest):
	k = o['block'] if o['block'] is not None else block(m)
	return walk(m, Map(k) if k is not None else None, rest[0].upper(), o['through'])


def cmd_map(m, o):
	mp = get_map(m, o); x, y, f = pos(m); prev = mp.bfs(x, y)
	print('block %d, %d wide x %d tall; the party @ %d,%d facing %s' % (mp.k, mp.W, mp.H, x, y, f))
	print('   ' + ''.join('%3d' % i for i in range(mp.W)))
	for j in range(mp.H):
		row = []
		for i in range(mp.W):
			if (i, j) == (x, y): row.append('  @')
			elif (i, j) not in prev: row.append('  #')
			else: e = mp.event(i, j); row.append('%3d' % e if e else '  .')
		print('%2d ' % j + ''.join(row))


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	cmd = argv[0]; o, rest = parse(argv[1:]); m = fight.Mem()
	if cmd == 'where': return cmd_where(m, o) or 0
	if cmd in ('go', 'route'): return cmd_route(m, o, rest, cmd == 'go')
	if cmd == 'steps': return cmd_steps(m, o, rest)
	if cmd == 'map': return cmd_map(m, o) or 0
	sys.exit('dqwalk: unknown command %s (where, go, route, steps, map)' % cmd)


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
