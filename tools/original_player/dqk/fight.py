#!/usr/bin/env python3
"""fight.py: The Dark Queen of Krynn: the shared fight tool (Coach 36, for the Fight lane and the Player). It reads the
running game's memory (DOSBox's emulated RAM, through /proc/PID/mem) and the screen (dqtext.py), and presses keys
(keys.py). DISPLAY from the environment; the DOSBox is the one on that display (or DQ_DOSBOX_PID).

  fight.py list                 every combatant: id, name, side, square(s), HP now / max, status, AC (front)
  fight.py map [--all]          the arena as text (each combatant a letter; the legend gives id, name, HP, range
                                from the member whose turn it is); --all: the whole 50 x 25 arena, not only the
                                part that holds combatants
  fight.py status [MEMBER...]   the party (its own record chain: in a fight and after it): HP now / max, status,
                                effects (id, duration, strength; named: 8 PROTECTION FROM EVIL)
  fight.py aim TARGET [--key K] [--dry] [--no-watch] [watch's options]
                                AIM MANUAL onto a square and press TARGET (or K). TARGET: X,Y (arena square),
                                +DX,+DY / -DX,+DY (from the member), an id (`#25`) or a name (`"PURPLE WORM"`, the
                                nearest of that name; a big monster: its square nearest the member). AIM and a
                                spell's aim open on a target, not the member (L42: MAGIC MISSILE opened on its
                                caster once, on an otyugh another time): the cursor is read from memory each time. From the member's menu (AIM USE ...: presses AIM), the
                                AIM menu (NEXT PREV MANUAL ...) or a spell's aim (SPELL: ...). Checks the panel
                                (name, RANGE) before the key; no TARGET on the bar (out of reach) = exit 5, aim left
                                open. --dry: move only. After the key it watches (as watch: the member's own
                                text, then the foes' turns, to the next member's turn) unless --no-watch.
  fight.py cast SPELL [TARGET] [aim's options]
                                from the member's menu: CAST, light SPELL's row (its name or a part: "HOLD MON"),
                                CAST; a spell that asks its target now goes to aim TARGET (or stops there when no
                                TARGET is given); a delayed one (DQK: CURE LIGHT WOUNDS from BOO, seen) watches.
                                Exit 7: the spell is not in the list (the list closed).
                                With a TARGET a delayed spell is aimed when it asks (its caster's SPELL: aim; Coach 37:
                                BAND's CURE LIGHT WOUNDS onto SIR). A cure reaches range 1 only (MOONSHINE at 2: no TARGET).
  fight.py use ITEM [TARGET] [aim's options]
                                from the member's menu: USE, light ITEM's row (a part of its name: "WAND OF LIGHT"),
                                USE; an item that asks its target (ITEM: ... MANUAL) goes to aim TARGET (or stops
                                there). Exit 7: not in the items. Seen (Coach 37, L42): WAND OF LIGHTNING from
                                MOONSHINE, WAND OF PARALYZATION from LUNA.
  fight.py adj                  who touches whom: each member's HP, status, square and the foes at range 1 (any square
                                of either), lowest HP first; and BANDAGE: whether it is on the bar and whom it bandages
  fight.py area [--r2 R2] [--range N] [--top K]
                                blast squares: within N of the member whose turn it is, no member within dx^2+dy^2 <= R2
                                (default 10: the Fight lane's Fireball model, NOT checked against the game), the foes
                                caught (any square inside), most first. Line of sight not checked.
  fight.py watch [--max S] [--log FILE] [--quiet]
                                log every screen text and every HP and status change until a member's turn (the bar
                                AIM USE ..., or a delayed spell's aim SPELL: ... NEXT: exit 0), a prompt (PRESS RETURN, YES NO, CONTINUE: exit 3) or S seconds
                                (default 120: exit 4). 'turn: #id NAME' from memory (each foe's turn, even
                                when two of one kind follow each other); 'panel:' is the name atop the right panel
                                (the actor, or the target while a spell lands). Grabs every 0.05 s (an attack's text stays ~0.4 s), reads the
                                HP from memory every grab, so a hit is logged even when its text is missed.
  fight.py do KEY... [watch's options]
                                press the keys (keys.py names: g = GUARD, b = BANDAGE, d = DELAY ...), then watch
  THE PARTY GATE: aim, cast, use and do first run dqsheet's gate (exit 7 and the open lines while the party
  leaves strength unused: dqsheet.py fix / ready / waive; tools/original_player/README.md, "The party gate").
  Exit 7 from the gate prints PARTY GATE first; cast's and use's own exit 7 (not in the list) don't.
  fight.py mem                  where the tables are (pid, PSP, the addresses), for checking
  An ally is aimed as a foe is: aim MOONSHINE / "#6" (MANUAL from the cursor; a member is taken at any HP).

BANDAGE (Coach 37, coach3 L42, members' status set in RAM): it is on every member's bar while any member is DYING (BAND
2 squares from a DYING LUNA; Rematch 8 saw it on AXEL 3 away); one BANDAGE bandages the FIRST DYING member in party
order, whatever the distance (AXEL and BOO DYING: BAND bandaged AXEL, 2 away, not BOO, adjacent), to UNCONSCIOUS at 0
HP, and ends the turn. As Pools of Darkness's reconstruction (charhlp BandageDying).

What memory holds (DQK.EXE, found in coach3 c36 2026-12-23 in L42's fight and checked against the screen; offsets
from the program's PSP (MCB named DQK), so they don't depend on the DOS setup):
- the combatant pointer table, PSP+0x3D6D8: far pointers, 1-based (id k at +4k); ids 1-6 the party in the party's
  order, then the monsters in their record order (L42: 7-18 otyughs, 19-22 worms, 23-39 beetles). Entries past the
  fight's last are stale (L42: Gorgons from an older fight, off the field, status 9, side 128): the list ends at the
  first monster with side > 1 or off the field with status OKAY.
- the arena slots, PSP+0x3E7D1: 6 bytes per id (x word, y word, id, size); size 1 = 1x1, 2 = 1 wide x 2 tall
  (otyugh), 3 = 2 wide x 1 tall (beetle), 4 = 2x2 (worm), 0 = out. x, y: the top-left square.
- the arena, PSP+0x3DBDD: 50 x 25 bytes (row stride 50), each square the id on it (0 = none): a big monster's id on
  each of its squares. AIM's RANGE and TARGET go by the square (an otyugh at 25,9-10: RANGE 2 from 25,11 on its
  top square, 1 and TARGET on its lower one).
- a combatant record (414 bytes; the name at +104, as in the save): status at +100 (name-4; 0 = OKAY, 5 = DYING:
  a beetle MAGIC MISSILE'd to 0 read 5 as the screen said GOES DOWN AND IS DYING; others: see STATUS), max HP
  name+0x21, name+0x123 1 while it can act (0 on the dying beetle), side name+0x124 (in a fight 0 party, 1 monsters; the party reads 1 in camp),
  AC front / rear name+0x126 / +0x127 (as 60 - AC), HP now name+0x130; the effects list's far pointer at record+4
  (entries: id, duration word, strength, on-remove, next far pointer).
- whose turn it is: a far pointer to the actor's record at PSP+0x3D147 (followed through a round: the party's and
  each foe's turn in order; null for moments between turns).
- the view's upper-left square: x word PSP+0x42EA4, y word PSP+0x42EA6 (Coach 37: 21,10 -> 21,9 as the view moved
  from BOO to SIR; the only such pair in memory). A lead for the walls, NOT checked: a stride-50 grid of tile ids at
  PSP+0x42FB0 (floor 23) holds the two bottom wall blocks of L42's pit exactly (21-22,15-16 = 19 18 / 21 24) and the
  top-right diagonal, but reads floor where the grab shows the top-left stone (21,10), and 0 / other data from row 20
  on, where beetles stand: `map` shows no walls yet.
- AIM's cursor x, y are bytes on the stack, 2 apart (found each time by pressing Right and Left and seeing which byte
  moves; L42: PSP+0x4232E for AIM and for a spell's aim; a copy of x at PSP+0x42305 moves too, its y byte not: the
  last candidate is taken).
"""
import os, struct, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dqtext

KEYS = os.environ.get('DQ_KEYS', '/home/aaron/gbr/player_lab/keys.py')
PTRS, SLOTS, ARENA, ACTOR, HEADS = 0x3D6D8, 0x3E7D1, 0x3DBDD, 0x3D147, (0x3D688, 0x3D0A0)
W, H = 50, 25
MAXID = 72
# status names: Gold Box order (DQK's VIEW words); 'seen' marks the ones checked in this game's VIEW
STATUS = {0: 'OKAY (seen)', 1: 'ANIMATED', 2: 'TEMPGONE', 3: 'RUNNING', 4: 'UNCONSCIOUS', 5: 'DYING (seen)', 6: 'DEAD',
	7: 'STONED', 8: 'GONE'}
# effect ids named so far (seen: cast in a lab fight, the id that `status` showed appear). The party's entries with
# duration 0 and strength 255 (95, 147, 150, 200 at L42's door) are standing ones, not the door's buffs: unnamed.
EFFECTS = {8: 'PROTECTION FROM EVIL'}	# Coach 37: BAND's PFE on SIR: id 8, duration 42, strength 14
PARTY_SIDE = 0
SIZE = {1: (1, 1), 2: (1, 2), 3: (2, 1), 4: (2, 2)}
PANEL = (176, 0, 320, 176)	# the right panel: who acts (y 8-56), the turn's text (y 80+)
BAR = (0, 176, 320, 200)


# ---- memory ----
class Mem:
	def __init__(self):
		self.pid = self._pid()
		self.f = open('/proc/%d/mem' % self.pid, 'rb', 0)
		self.base = self._base()
		self.psp = self._psp()

	def _pid(self):
		if os.environ.get('DQ_DOSBOX_PID'): return int(os.environ['DQ_DOSBOX_PID'])
		disp = os.environ.get('DISPLAY')
		if not disp: sys.exit('fight.py: set DISPLAY (the DOSBox to read) or DQ_DOSBOX_PID')
		mine = []
		for d in os.listdir('/proc'):
			if not d.isdigit(): continue
			try:
				if not os.path.basename(os.readlink('/proc/%s/exe' % d)).startswith('dosbox'): continue
				env = open('/proc/%s/environ' % d, 'rb').read().split(b'\0')
			except OSError: continue
			if ('DISPLAY=' + disp).encode() in env: mine.append(int(d))
		if len(mine) != 1: sys.exit('fight.py: %d DOSBox processes on %s (%s); set DQ_DOSBOX_PID' % (len(mine), disp, mine))
		return mine[0]

	def _base(self):
		"""The emulated RAM's start in the process: the BIOS date (01/01/92 in DOSBox) sits at F000:FFF5."""
		cache = '/tmp/dqfight_%d.base' % self.pid
		try:
			b = int(open(cache).read(), 16)
			self.f.seek(b + 0xFFFF5)
			if self.f.read(8) == b'01/01/92': return b
		except (OSError, ValueError): pass
		for l in open('/proc/%d/maps' % self.pid):
			a, perm = l.split()[:2]
			if 'rw' not in perm: continue
			lo, hi = (int(x, 16) for x in a.split('-'))
			if hi - lo < 0x110000 or hi - lo > 0x40000000: continue
			try:
				self.f.seek(lo); buf = self.f.read(hi - lo)
			except OSError: continue
			i = buf.find(b'01/01/92')
			while i >= 0:
				if i >= 0xFFFF5 and buf[i - 0xFFFF5 + 0x400:i - 0xFFFF5 + 0x402] in (b'\xf8\x03', b'\x00\x00'):
					b = lo + i - 0xFFFF5; open(cache, 'w').write('%x' % b); return b
				i = buf.find(b'01/01/92', i + 1)
		sys.exit('fight.py: the emulated RAM not found in pid %d' % self.pid)

	def rd(self, lin, n):
		self.f.seek(self.base + lin); return self.f.read(n)

	def _psp(self):
		low = self.rd(0, 0xA0000)
		i = low.find(b'DQK\0')
		while i >= 0:
			m = i - 8
			if m % 16 == 0 and low[m] in (0x4D, 0x5A) and struct.unpack_from('<H', low, m + 1)[0] == m // 16 + 1:
				return m + 16
			i = low.find(b'DQK\0', i + 1)
		sys.exit('fight.py: DQK.EXE is not running in pid %d' % self.pid)

	def far(self, lin):
		o, s = struct.unpack_from('<HH', self.rd(lin, 4)); return s * 16 + o if s else 0


class Who:
	def __init__(self, m, k, rec):
		self.id = k; self.rec = rec
		b = m.rd(rec, 414); n = b[104:]
		self.name = n[:16].split(b'\0')[0].decode('latin-1').upper().strip()
		self.hpmax = n[0x21]; self.status = b[100]; self.up = n[0x123]; self.side = n[0x124]
		self.ac = 60 - n[0x126]; self.hp = struct.unpack_from('<b', n, 0x130)[0]
		x, y, i, z = struct.unpack_from('<hhBB', m.rd(m.psp + SLOTS + 6 * k, 6))
		self.x, self.y, self.size = x, y, z
		self.eff_ptr = struct.unpack_from('<HH', b, 4)

	def squares(self):
		w, h = SIZE.get(self.size, (0, 0))
		return [(self.x + i, self.y + j) for j in range(h) for i in range(w)]

	def effects(self, m):
		out = []; o, s = self.eff_ptr; n = 0
		while s and n < 40:
			e = m.rd(s * 16 + o, 9)
			out.append((e[0], struct.unpack_from('<H', e, 1)[0], e[3], e[4])); o, s = struct.unpack_from('<HH', e, 5); n += 1
		return out

	def st(self):
		return STATUS.get(self.status, '?%d' % self.status).split(' ')[0]


def combatants(m):
	out = []
	for k in range(1, MAXID + 1):
		rec = m.far(m.psp + PTRS + 4 * k)
		if not rec: break
		w = Who(m, k, rec)
		if k > 6 and (w.side > 1 or not w.size and not w.status): break	# a stale entry from an older fight
		out.append(w)
	return out


def party(m):
	"""The party by its own chain (record +0: the next record), from the head pointer (PSP+0x3D688 in camp and in a
	fight; in a fight the chain goes on into the monsters: it stops where the side byte changes; that byte reads 1 for
	the party in camp, 0 in a fight)."""
	for h in HEADS:
		rec = m.far(m.psp + h); out = []
		while rec and len(out) < 8:
			w = Who(m, len(out) + 1, rec)
			if not w.name or out and w.side != out[0].side: break
			out.append(w); rec = m.far(rec)
		if out: return out
	return []


def dist(a, b):
	return max(abs(a[0] - b[0]), abs(a[1] - b[1]))


# ---- screen and keys ----
def grab():
	from PIL import ImageGrab
	return ImageGrab.grab(xdisplay=os.environ['DISPLAY'])


def text(im=None, box=None):
	return dqtext.read(im or grab(), box)


def lines(t, y0=0, y1=200):
	return [s.strip() for y, s, _ in t if y0 <= y < y1]


def keys(*steps):
	subprocess.run(['python3', KEYS, *steps], check=True, stdout=subprocess.DEVNULL)


def screen():
	t = text(); bar = ' '.join(lines(t, 176)); return t, bar


def actor(m, t=None):
	"""Whose turn it is: the record the game's actor pointer holds (any side); None between turns."""
	rec = m.far(m.psp + ACTOR)
	for w in combatants(m):
		if w.rec == rec: return w
	return None


# ---- commands ----
def cmd_list(m, a):
	for w in combatants(m):
		sq = '%d,%d' % (w.x, w.y) + ('' if w.size in (0, 1) else ' (%dx%d)' % SIZE.get(w.size, (0, 0)))
		print('#%-2d %-16s %-5s %-14s HP %3d/%-3d %-11s AC %d' % (w.id, w.name, 'party' if w.side == PARTY_SIDE else 'foe',
			sq if w.size else 'out', w.hp, w.hpmax, w.st(), w.ac))
	return 0


def cmd_status(m, a):
	want = [x.upper() for x in a]
	for w in party(m):
		if want and not any(w.name.startswith(x) for x in want): continue
		eff = w.effects(m)
		print('%-16s HP %3d/%-3d %-12s%s' % (w.name, w.hp, w.hpmax, w.st(),
			('  effects: ' + ', '.join('%sid %d dur %d str %d' % ((EFFECTS[e[0]] + ' ') if e[0] in EFFECTS else '', *e[:3])
				for e in eff)) if eff else ''))
	return 0


def cmd_map(m, a):
	cs = combatants(m); grid = m.rd(m.psp + ARENA, W * H)
	me = actor(m)
	byid = {w.id: w for w in cs}
	letters = {}
	pl = iter('123456789'); fl = iter('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz')
	for w in cs:
		letters[w.id] = next(pl, '+') if w.side == PARTY_SIDE else next(fl, '?')
	used = [(i % W, i // W) for i in range(W * H) if grid[i]]
	if '--all' in a or not used: x0, x1, y0, y1 = 0, W - 1, 0, H - 1
	else:
		x0 = max(0, min(p[0] for p in used) - 1); x1 = min(W - 1, max(p[0] for p in used) + 1)
		y0 = max(0, min(p[1] for p in used) - 1); y1 = min(H - 1, max(p[1] for p in used) + 1)
	print('    ' + ''.join('%-2d' % (x % 100) if x % 2 == 0 else '  ' for x in range(x0, x1 + 1)))
	for y in range(y0, y1 + 1):
		row = ''
		for x in range(x0, x1 + 1):
			k = grid[y * W + x]
			row += (letters.get(k, '?') if k else '.') + ' '
		print('%2d  %s' % (y, row))
	for w in cs:
		if not w.size: continue
		rg = (' range %d' % min(dist((me.x, me.y), s) for s in w.squares())) if me else ''
		print('%s #%-2d %-16s %s HP %d/%d %s%s' % (letters[w.id], w.id, w.name, '/'.join('%d,%d' % s for s in w.squares()), w.hp,
			w.hpmax, w.st(), rg))
	if me: print('turn: %s at %d,%d' % (me.name, me.x, me.y))
	return 0


def find_cursor(m):
	"""Press Right and Left in MANUAL, then Down and Up: the stack byte that went +1 and back is the cursor's x, and the
	byte 2 on (its y; each in a word slot, the high byte not cleared) must do the same on the vertical keys."""
	end = m.psp - 16 + struct.unpack_from('<H', m.rd(m.psp - 16 + 3, 2))[0] * 16 + 16	# the program's block: the stack at its end
	start = max(m.psp, end - 0x4000)

	def wiggle(off, pairs):
		for first, back in pairs:
			s0 = m.rd(start, end - start); keys(first, 'wait=0.3'); s1 = m.rd(start, end - start); keys(back, 'wait=0.3')
			s2 = m.rd(start, end - start); d = 1 if first in ('Right', 'Down') else -1
			hits = [i for i in range(len(s0) - 3) if s1[i + off] == s0[i + off] + d and s2[i + off] == s0[i + off]
				and s0[i] < W and s0[i + 2] < H and s1[i + 2 - off] == s0[i + 2 - off]]
			if hits: return set(hits), s2
		return set(), None
	xs, _ = wiggle(0, (('Right', 'Left'), ('Left', 'Right')))
	if not xs: return []
	ys, s2 = wiggle(2, (('Down', 'Up'), ('Up', 'Down')))
	both = sorted(xs & ys)
	return [(start + i, s2[i], s2[i + 2]) for i in both]


def pick(m, spec, cur, me=None):
	"""The square to aim at: offsets and a big monster's nearest square go from the member (me) when known, else from
	the cursor's start."""
	cs = combatants(m); org = (me.x, me.y) if me else cur
	if ',' in spec and not spec.startswith('#'):
		xs, ys = spec.split(',')
		if xs[:1] in '+-' and ys[:1] in '+-': return (org[0] + int(xs), org[1] + int(ys)), None
		return (int(xs), int(ys)), None
	if spec.startswith('#'):
		k = int(spec[1:]); ws = [w for w in cs if w.id == k]
	else:
		# a foe at 0 HP is down (DYING, DEAD); a party member by name is taken at any HP (a cure on the dying)
		ws = [w for w in cs if w.name.startswith(spec.upper()) and w.size and (w.hp > 0 or w.side == PARTY_SIDE)]
	if not ws: sys.exit('fight.py aim: no %s on the field' % spec)
	best = min(((dist(org, s), dist(cur, s), s, w) for w in ws if w.size for s in w.squares()), key=lambda r: r[:3])
	return best[2], best[3]


STOP = None	# how the last watch ended: ('member' | 'spell' | 'prompt', the panel's name)
ME = None	# the member whose turn it is, read from the menu before AIM or CAST opens (the panel then shows targets)


def cmd_aim(m, a):
	key = 't'; dry = '--dry' in a
	if '--key' in a: key = a[a.index('--key') + 1]
	spec = [x for i, x in enumerate(a) if not x.startswith('--') and (i == 0 or a[i - 1] != '--key')][0]
	global ME
	t, bar = screen()
	if 'AIM USE' in bar: ME = actor(m, t); keys('a', 'wait=0.8'); t, bar = screen()
	if 'MANUAL' in bar: keys('m', 'wait=0.6'); t, bar = screen()
	elif 'CENTER' not in bar: sys.exit('fight.py aim: not in AIM (bar: %s)' % bar)
	cand = find_cursor(m)
	if not cand: sys.exit('fight.py aim: the cursor not found in memory')
	addr, cx, cy = cand[-1]
	if len({c[1] for c in cand}) > 1: print('fight.py aim: cursor copies disagree %s; the last taken' % cand)
	dest, who = pick(m, spec, (cx, cy), ME)
	steps = []
	dx, dy = dest[0] - cx, dest[1] - cy
	steps += (['Right' if dx > 0 else 'Left', 'wait=0.12'] * abs(dx)) + (['Down' if dy > 0 else 'Up', 'wait=0.12'] * abs(dy))
	if steps: keys(*steps, 'wait=0.5')
	at = [(b[0], b[2]) for b in (m.rd(c[0], 3) for c in cand)]
	x, y = dest if dest in at else at[-1]	# a copy of the cursor may stay behind
	if (x, y) != dest:
		print('fight.py aim: the cursor is at %d,%d, not %d,%d' % (x, y, dest[0], dest[1])); return 6
	t, bar = screen(); panel = lines(t, 0, 48)
	rng = ' '.join(s for s in lines(t, 176) if 'RANGE' in s)
	print('cursor %d,%d (from %d,%d%s): %s | %s' % (x, y, cx, cy, '; %s at %d,%d' % (ME.name, ME.x, ME.y) if ME else '',
		' / '.join(panel) or '(nothing)', bar))
	if who and (not panel or not panel[0].startswith(who.name[:12])):
		print('fight.py aim: the panel does not show %s' % who.name); return 6
	if dry: return 0
	if key == 't' and 'TARGET' not in bar:
		print('fight.py aim: no TARGET on the bar (%s); aim left open: %s' % ('out of reach' if panel else
			'the panel is blank: no line of sight, I take it (L42: a worm 4 squares from LUNA, FIREBALL)', bar)); return 5
	snap = {w.id: (w.hp, w.status, w.size) for w in combatants(m)}	# before the key: the game takes the HP at once
	keys(key)
	print('pressed %s' % key.upper())
	if '--no-watch' in a: return 0
	return cmd_watch(m, a, snap)


def light_row(want, y0):
	"""Press Down until the lit row (cyan ink) at y0 or below holds WANT; the row's text, or None after 30 tries."""
	for n in range(30):
		t = text(); rows = [(y, s.strip(), r) for y, s, r in t if y0 <= y < 176]
		lit = [s for y, s, r in rows if any(x[2] == 0x55FFFF for x in r)]
		if lit and want in lit[0]: return lit[0]
		keys('Down', 'wait=0.25')
	return None


def cmd_cast(m, a):
	"""CAST, light the spell's row (the lit row's ink is cyan), CAST; then aim if a TARGET is given."""
	if not a: sys.exit('fight.py cast: SPELL [TARGET] [aim options]')
	spell = a[0].upper(); rest = a[1:]
	global ME
	t, bar = screen()
	if 'CAST' not in bar or 'AIM USE' not in bar: sys.exit('fight.py cast: no CAST on the bar (%s)' % bar)
	ME = actor(m, t)
	keys('c', 'wait=1.2')
	row = light_row(spell, 16)
	if not row:
		keys('e', 'wait=1'); print('fight.py cast: %s not in the list (closed it)' % spell); return 7
	print('cast: %s' % row)
	keys('c', 'wait=1.0')
	t, bar = screen()
	print('bar: %s' % bar)
	if 'SPELL:' in bar and ('NEXT' in bar or 'MANUAL' in bar):
		if rest and not rest[0].startswith('--'): return cmd_aim(m, rest)
		print('the spell asks its target: fight.py aim TARGET'); return 0
	print('no aim (a delayed spell: it asks its target later, as the watcher shows)')
	if '--no-watch' in rest: return 0
	r = cmd_watch(m, rest)
	target = rest and not rest[0].startswith('--')
	if r == 0 and target and STOP and STOP[0] == 'spell' and ME and STOP[1].startswith(ME.name[:12]):
		print('the delayed spell asks its target: aim %s' % rest[0])
		return cmd_aim(m, rest)
	if r == 0 and target and STOP and STOP[0] == 'spell':
		print('a delayed spell asks its target, not %s\'s (panel %s): left open' % (ME.name if ME else '?', STOP[1]))
	elif r == 0 and target and STOP and STOP[0] == 'member':
		print('no target asked before the next member\'s turn (the spell lost, or it needs none): %s not aimed' % rest[0])
	return r


def cmd_use(m, a):
	"""USE, light ITEM's row, USE; then aim TARGET when the item asks one (ITEM: ... MANUAL), else watch."""
	if not a: sys.exit('fight.py use: ITEM [TARGET] [aim options]')
	item = a[0].upper(); rest = a[1:]
	global ME
	t, bar = screen()
	if 'AIM USE' not in bar: sys.exit('fight.py use: not at the member menu (bar: %s)' % bar)
	ME = actor(m, t)
	keys('u', 'wait=1.2')
	row = light_row(item, 32)	# below the heading READY ITEM (y 24, cyan too)
	if not row:
		keys('e', 'wait=1'); print('fight.py use: %s not in the items (closed the list)' % item); return 7
	print('use: %s' % row)
	if not row.startswith('YES'): print('(not readied: DQK may refuse it)')
	keys('u', 'wait=1.2')
	t, bar = screen()
	print('bar: %s' % bar)
	if 'ITEM:' in bar and ('NEXT' in bar or 'MANUAL' in bar):
		if rest and not rest[0].startswith('--'): return cmd_aim(m, rest)
		print('the item asks its target: fight.py aim TARGET'); return 0
	if '--no-watch' in rest: return 0
	return cmd_watch(m, rest)


def touching(a, b):
	return any(dist(p, q) == 1 for p in a.squares() for q in b.squares())


def bandage_line(ps):
	dying = [w for w in ps if w.status == 5]
	if not dying: return 'BANDAGE: not on the bar (no member DYING)'
	return ('BANDAGE: on every member\'s bar (any distance); one BANDAGE ends the turn and bandages the first DYING '
		'in party order: %s (then %s)' % (dying[0].name, ', '.join(w.name for w in dying[1:]) or 'none'))


def cmd_adj(m, a):
	"""Who touches whom: each member's foes at range 1 (any square of each), lowest HP first; and the BANDAGE line."""
	cs = combatants(m); me = actor(m)
	ps = [w for w in cs if w.side == PARTY_SIDE]; fs = [w for w in cs if w.side != PARTY_SIDE and w.size and w.hp > 0]
	for p in ps:
		if not p.size: print('%-16s HP %3d/%-3d %-11s off the field' % (p.name, p.hp, p.hpmax, p.st())); continue
		t = sorted((f for f in fs if touching(p, f)), key=lambda f: (f.hp, f.id))
		print('%-16s HP %3d/%-3d %-11s %d,%d  touched by %d%s' % (p.name, p.hp, p.hpmax, p.st(), p.x, p.y, len(t),
			(': ' + ', '.join('#%d %s %d' % (f.id, f.name, f.hp) for f in t)) if t else ''))
	print('foes left %d (touching a member: %d)' % (len(fs), sum(1 for f in fs if any(touching(p, f) for p in ps if p.size))))
	print(bandage_line(ps))
	if me: print('turn: %s at %d,%d' % (me.name, me.x, me.y))
	return 0


def cmd_area(m, a):
	"""Blast squares: each square within --range N of the member whose turn it is (default any), with no member within
	--r2 R2 (dx^2+dy^2; default 10, the Fight lane's Fireball model, not checked against the game), by foes caught."""
	r2 = int(a[a.index('--r2') + 1]) if '--r2' in a else 10
	rng = int(a[a.index('--range') + 1]) if '--range' in a else 99
	top = int(a[a.index('--top') + 1]) if '--top' in a else 10
	cs = combatants(m); me = actor(m)
	ps = [w for w in cs if w.side == PARTY_SIDE and w.size]; fs = [w for w in cs if w.side != PARTY_SIDE and w.size and w.hp > 0]
	near = lambda c, w: any((c[0] - s[0]) ** 2 + (c[1] - s[1]) ** 2 <= r2 for s in w.squares())
	out = []
	for y in range(H):
		for x in range(W):
			if me and dist((me.x, me.y), (x, y)) > rng: continue
			if any(near((x, y), p) for p in ps): continue
			caught = [f for f in fs if near((x, y), f)]
			if caught: out.append((len(caught), sum(f.hp for f in caught), (x, y), caught))
	out.sort(key=lambda r: (-r[0], -r[1], dist((me.x, me.y), r[2]) if me else 0))
	if not out: print('no square catches a foe without a member inside dx^2+dy^2 <= %d' % r2)
	for n, hp, c, caught in out[:top]:
		print('%d,%d%s: %d foes (HP %d): %s' % (c[0], c[1], (' range %d' % dist((me.x, me.y), c)) if me else '', n, hp,
			', '.join('#%d %s' % (f.id, f.name) for f in caught)))
	print('(line of sight not checked: aim shows a blank panel where there is none)')
	return 0


def cmd_do(m, a):
	ks = [x for i, x in enumerate(a) if not x.startswith('--') and (i == 0 or a[i - 1] not in ('--max', '--log'))]
	snap = {w.id: (w.hp, w.status, w.size) for w in combatants(m)}
	keys(*[k for x in ks for k in (x, 'wait=0.3')])
	print('pressed %s' % ' '.join(ks))
	return cmd_watch(m, a, snap)


def cmd_watch(m, a, snap=None):
	global STOP
	STOP = None
	maxs = float(a[a.index('--max') + 1]) if '--max' in a else 120.0
	logf = a[a.index('--log') + 1] if '--log' in a else None
	quiet = '--quiet' in a
	log = open(logf, 'a') if logf else None
	t0 = time.time()

	def out(s):
		line = '%6.2f %s' % (time.time() - t0, s)
		if not quiet:
			try: print(line, flush=True)
			except BrokenPipeError: pass	# a closed pipe (| head) must not stop the log
		if log: log.write(time.strftime('%H:%M:%S ') + line + '\n'); log.flush()

	before = snap or {w.id: (w.hp, w.status, w.size) for w in combatants(m)}
	names = {w.id: w.name for w in combatants(m)}
	last_who = last_msg = last_bar = pbar = None; pend = None; last_px = None; code = 4; last_act = None
	while time.time() - t0 < maxs:
		im = grab()
		px = im.crop((80 + 2 * 176, 100, 720, 500)).tobytes() + im.crop((80, 100 + 2 * 176, 720, 500)).tobytes()
		for w in combatants(m):
			now = (w.hp, w.status, w.size); was = before.get(w.id)
			if was and now != was:
				ch = []
				if now[0] != was[0]: ch.append('HP %d -> %d' % (was[0], now[0]))
				if now[1] != was[1]: ch.append('status %s -> %s' % tuple(STATUS.get(v, str(v)).split(' ')[0] for v in (was[1], now[1])))
				if now[2] != was[2] and not now[2]: ch.append('off the field')
				out('  [mem] #%d %s: %s' % (w.id, w.name, '; '.join(ch)))
			before[w.id] = now
		act = actor(m)
		if act and act.id != last_act:
			out('turn: #%d %s (HP %d)' % (act.id, act.name, act.hp)); last_act = act.id; last_bar = None
		if px != last_px:
			last_px = px
			t = text(im, PANEL) + text(im, BAR)
			who = ' '.join(lines(t, 0, 16)); msg = ' / '.join(lines(t, 72, 176)); bar = ' '.join(lines(t, 176))
			state = (who, msg)
			# text is drawn letter by letter: log a message when it has held for two grabs
			if pend == state and msg and msg != last_msg:
				out('  %s' % msg); last_msg = msg
			if not msg: last_msg = None
			held = pend and pend[0] == who; pend = state
			if who and who != last_who and (held or 'AIM USE' in bar):
				out('panel: %s' % who); last_who = who; last_bar = None
			if bar and bar != last_bar and bar == pbar and not bar.startswith('MOVE/ATTACK') and 'AIM USE' not in bar:
				out('  bar: %s' % bar); last_bar = bar
			pbar = bar
			if 'AIM USE' in bar:
				out('member: %s (%s)' % (who, bar)); code = 0; STOP = ('member', who); break
			if 'SPELL:' in bar and ('NEXT' in bar or 'MANUAL' in bar):	# a delayed spell asks its target
				out('member: %s, spell aim (%s)' % (who, bar)); code = 0; STOP = ('spell', who); break
			if any(p in bar for p in ('PRESS RETURN', 'PRESS ENTER', 'YES NO', 'CONTINUE')):
				out('prompt: %s | %s' % (bar, ' / '.join(lines(t, 72, 176)))); code = 3; STOP = ('prompt', who); break
		else:	# the screen held still: what was pending has held
			if pend and pend[1] and pend[1] != last_msg:
				out('  %s' % pend[1]); last_msg = pend[1]
			if pbar and pbar != last_bar and not pbar.startswith('MOVE/ATTACK') and 'AIM USE' not in pbar:
				out('  bar: %s' % pbar); last_bar = pbar
		time.sleep(0.05)
	else:
		out('timeout (%d s)' % maxs)
	return code


def cmd_mem(m, a):
	print('pid %d, RAM at %#x, PSP %#x (segment %04x)' % (m.pid, m.base, m.psp, m.psp // 16))
	print('pointers %#x, slots %#x, arena %#x' % (m.psp + PTRS, m.psp + SLOTS, m.psp + ARENA))
	return 0


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	cmds = {'list': cmd_list, 'status': cmd_status, 'map': cmd_map, 'aim': cmd_aim, 'cast': cmd_cast, 'watch': cmd_watch,
		'do': cmd_do, 'mem': cmd_mem, 'use': cmd_use, 'adj': cmd_adj, 'area': cmd_area}
	if argv[0] not in cmds: sys.exit('fight.py: no command %r (%s)' % (argv[0], ', '.join(cmds)))
	if argv[0] in ACTS:
		gate_check()
	return cmds[argv[0]](Mem(), argv[1:])


ACTS = ('aim', 'cast', 'use', 'do')   # the commands that press keys in a fight: the party gate runs before each


def gate_check():
	"""The party gate (Coach 39, Jeremy 2026-12-23: the party uses all the strength it owns): dqsheet.gate() reads
	the run's sheet.json for the save the fight came from (made fresh when it is not of that save) and refuses
	(exit 7, the list) while UNREADIED, UNIDENTIFIED or SPELLS hold a line with no reason logged (dqsheet.py waive).
	LEVELS WAITING only warns. tools/original_player/README.md, "The party gate"."""
	import dqsheet
	try:   # the fight's foes for the sword-and-board rule (the live combatants of the other side)
		foes = sorted({w.name for w in combatants(Mem()) if w.side != PARTY_SIDE and w.name}) or None
	except Exception:
		foes = None
	ok, t = dqsheet.gate(foes)
	if not ok:
		print(t); sys.exit(7)
	if len(t.splitlines()) > 1 and not os.environ.get('DQ_GATE_QUIET'):
		print(t, file=sys.stderr)


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
