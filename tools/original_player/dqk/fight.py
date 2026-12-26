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
  fight.py auto [--quick] [--fb N] [--heal F] [--stop F] [--max S] [--log FILE] [--area TEXT] [--no-record] [--keep]
                [--walk-mages] [--kind set] [--bandage] [--dispel]
                                a wandering fight to its end with no model turns (Coach 41; card 19): fighters on the
                                nearest foe (walking in round walls met), mages FIREBALL on N (3) foes clear of the
                                party else MAGIC MISSILE (in memory, on one of the 4 nearest foes it can aim at, else
                                ABORT SPELL YES and the weapon), clerics cure a member under F (1/3) in reach. Exit 0 won
                                (CONTINUE BATTLE? NO unless a member is DYING, or --keep), 8 HAND BACK (a member under
                                --stop (1/4), down, dead, drained, a new effect, a text: HELD, PARALYZED...), 3 a prompt
                                or STALLED (or CHASE: UA, 3 rounds with no attack or cast, Player 632), 4 timeout (--max, 1200 s), 2 not in a fight. --quick: the game's QUICK for
                                every member, SPACE back at the stop line. Writes a line to fights.tsv (dqfights.py).
                                No party gate (a wanderer comes unprepared). README "Fewer random fights".
                                --walk-mages: a mage with FIREBALL or MAGIC MISSILE and no foe in range or sight walks
                                toward the nearest foe and stops 3 squares short (Player 627; seen in UA's Dutiocs
                                fight, Coach 50: CLARANA walked in twice); with MAGIC MISSILE in memory it first aims
                                the weapon --dry at the 4 nearest and walks when none is in sight (an aborted spell
                                ends a UA turn). --kind set: fights.tsv's kind for a set fight (default wander).
                                --bandage (not with --quick; Player 631, UA): a member DYING or UNCONSCIOUS is no
                                hand back; the next member whose bar offers BANDAGE presses it (b: the first DYING in
                                party order, ends the turn); DEAD still hands back. Not yet seen live (Coach 53).
                                --dispel (not with --quick; Player 631, UA only: HELD_IDS): a member held (Hold Person,
                                a ghoul's touch: effect 52) is no hand back while another member who can act has DISPEL
                                MAGIC in memory; that member's next turn casts it on the held one (UA: aimed as a TARGET,
                                Coach 54's lab). With no DISPEL left, the hold hands back as before.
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
import os, re, struct, subprocess, sys, time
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
EFFECTS = {8: 'PROTECTION FROM EVIL', 172: 'DISEASED', 215: 'DISEASED (2)', 196: 'TURNING TO GREEN FIRE (a fireshadow\'s IMMOLATES)'}	# Coach 42: 196 'BAND AIDA / IS TURNING TO / GREEN FIRE!' (coach3 t4); Coach 37: BAND's PFE on SIR: id 8, duration 42, strength 14; Coach 41: a mummy's hit, 'BAND AIDA / IS DISEASED': 172 (dur 43200, str 191) and 215 (dur 14400)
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
		# HP now is one byte: above max it is negative (a member below 0); AXEL's 130 of 130 is 130 (Coach 41: it read -126)
		self.ac = 60 - n[0x126]; self.hp = n[0x130] if n[0x130] <= self.hpmax else n[0x130] - 256
		self.cls = b[90]; self.lv_cleric = b[165]; self.lv_mage = b[170]; self.levels = bytes(b[160:176]) + bytes([b[145]])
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

	def memorized(self, m):
		"""The spells in memory that can be cast, as names (record +206: ids, 0 ends; dqitem's names, upper case)."""
		import dqitem
		b = m.rd(self.rec + 206, 80); out = []
		for x in b:
			if not x: break
			if x < 128: out.append(dqitem.spell(x).upper())	# +128: cast, to be memorized again (coach3: LUNA's MMs 143)
		return out


def combatants(m):
	out = []
	for k in range(1, MAXID + 1):
		rec = m.far(m.psp + PTRS + 4 * k)
		if not rec: break
		w = Who(m, k, rec)
		if k > 6 and w.side > 1 and (w.status or w.size):	# an NPC member (side 128) off the field (SELIAS unconscious) or on it (GRUNSCHKA OKAY, Player 571) before the
			nxt = m.far(m.psp + PTRS + 4 * (k + 1))	# foes: go on when the next holds a foe (Player 528's lab fix)
			if nxt and Who(m, k + 1, nxt).side == 1:
				if w.size: w.side = PARTY_SIDE	# on the field: ours (an ally to auto, not a target)
				out.append(w); continue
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


TEXTS = []	# every line a watch logged (auto reads them for the stops the HP doesn't show)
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
	if who and (not panel or not panel[0].startswith(who.name[:12])):	# the panel drawn late: read it once more (Coach 42:
		time.sleep(0.8); t, bar = screen(); panel = lines(t, 0, 48)	# a MAGIC MISSILE's aim read blank, the weapon's then showed the foe)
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
	"""Press Down until the lit row (cyan ink) at y0 or below holds WANT; the row's text, or None after 60 tries."""
	# the row's name first (FIREBALL must not take DELAYED BLAST FIREBALL: Player 528), then any part of it
	for n in range(60):
		t = text(); rows = [(y, s.strip(), r) for y, s, r in t if y0 <= y < 176]
		lit = [s for y, s, r in rows if any(x[2] == 0x55FFFF for x in r)]
		if lit and (lit[0].lstrip('*+ ').startswith(want) if n < 30 else want in lit[0]): return lit[0]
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
	for _ in range(8):	# a slow aim: METEOR SWARM's comes ~1.5 s after CAST (Player 626: MOONSHINE's was lost)
		if 'SPELL:' in bar or 'AIM' in bar.split()[:1]: break
		time.sleep(0.25); t, bar = screen()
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


def cmd_watch(m, a, snap=None, until=None, moves=False):
	global STOP
	pbar_held = None
	STOP = None
	maxs = float(a[a.index('--max') + 1]) if '--max' in a else 120.0
	logf = a[a.index('--log') + 1] if '--log' in a else None
	quiet = '--quiet' in a
	log = open(logf, 'a') if logf else None
	t0 = time.time()

	def out(s):
		TEXTS.append(s)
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
		if until:
			why = until()
			if why: out('stop: %s' % why); code = 9; STOP = ('until', why); break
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
			if moves and bar.startswith('MOVE/ATTACK') and bar == pbar_held and act and act.side == PARTY_SIDE:	# left mid-move (auto)
				out('member: %s, mid-move (%s)' % (who, bar)); code = 0; STOP = ('move', who); break
			pbar_held = bar
			if 'SPELL:' in bar and ('NEXT' in bar or 'MANUAL' in bar):	# a delayed spell asks its target (not CENTER: that bar stays up while a blast lands, Coach 41)
				out('member: %s, spell aim (%s)' % (who, bar)); code = 0; STOP = ('spell', who); break
			if any(p in bar for p in ('PRESS RETURN', 'PRESS ENTER', 'YES NO', 'CONTINUE')):
				out('prompt: %s | %s' % (bar, ' / '.join(lines(t, 72, 176)))); code = 3; STOP = ('prompt', who); break
		else:	# the screen held still: what was pending has held
			if moves and pbar and pbar.startswith('MOVE/ATTACK') and act and act.side == PARTY_SIDE:
				out('member: %s, mid-move (%s)' % (last_who, pbar)); code = 0; STOP = ('move', last_who); break
			if pend and pend[1] and pend[1] != last_msg:
				out('  %s' % pend[1]); last_msg = pend[1]
			if pbar and pbar != last_bar and not pbar.startswith('MOVE/ATTACK') and 'AIM USE' not in pbar:
				out('  bar: %s' % pbar); last_bar = pbar
		time.sleep(0.05)
	else:
		out('timeout (%d s)' % maxs)
	return code


# ---- auto: the wanderer mode (Coach 41, Jeremy 2026-12-23 21:29: "fewer random fights fought more quickly") ----
CURES = ('CURE CRITICAL WOUNDS', 'CURE SERIOUS WOUNDS', 'CURE LIGHT WOUNDS')
# the diagonals on the keypad (keys.py kp7 kp9 kp1 kp3): Home / End pick the previous / next character in the Gold Box
# and keys.py has no PageUp (Coach 41: player_lab/dq/local/stepto.py's diagonals never moved)
KDIR = {(0, -1): 'Up', (0, 1): 'Down', (-1, 0): 'Left', (1, 0): 'Right', (-1, -1): 'kp7', (1, -1): 'kp9',
	(-1, 1): 'kp1', (1, 1): 'kp3'}


def alive_foes(cs):
	return [w for w in cs if w.side != PARTY_SIDE and w.size and w.hp > 0 and w.status == 0]


def reach(me, w):
	return min(dist((me.x, me.y), s) for s in w.squares()) if w.size else 99


def quiet(fn, *a):
	"""Run a command function with its prints kept (returned) and sys.exit turned into a return code."""
	import io, contextlib
	buf = io.StringIO()
	try:
		with contextlib.redirect_stdout(buf): r = fn(*a)
	except SystemExit as e:
		r = e.code if isinstance(e.code, int) else 9
		if e.code and not isinstance(e.code, int): buf.write(str(e.code) + '\n')
	return r, buf.getvalue()


def end_turn():
	"""GUARD when the bar has it, else END (SELIAS with a sling: AIM USE QUICK / DELAY VIEW SPEED END; Player 526)."""
	keys('g' if 'GUARD' in screen()[1] else 'e', 'wait=0.6')


def back_to_menu():
	for k in range(5):
		bar = screen()[1]
		if 'AIM USE' in bar: return True
		if 'ABORT SPELL' in bar: keys('y', 'wait=0.8'); continue	# EXIT on a spell's aim asks ABORT SPELL (Coach 42)
		keys('e', 'wait=0.5')
	return 'AIM USE' in screen()[1]


def abort_spell():
	"""Leave a spell's aim: EXIT until the game asks ABORT SPELL, YES (Coach 42: Players 568-601 stalled at that prompt);
	True when the bar is the member menu again or the turn has passed on."""
	for k in range(5):
		bar = screen()[1]
		if 'ABORT SPELL' in bar: keys('y', 'wait=0.8'); continue
		if 'SPELL:' not in bar and 'CENTER' not in bar: return True	# the menu, or the next turn under way
		keys('e', 'wait=0.5')
	return 'SPELL:' not in screen()[1]


def cast_on(m, me, spell, targets, n=4):
	"""CAST SPELL and aim it at the first of TARGETS (nearest first) that gives TARGET; abort the spell when none does
	(out of range or out of sight). The target taken, or None (the menu back: no ABORT SPELL left on screen)."""
	AIMLOG.clear()
	r, o = quiet(cmd_cast, m, [spell, '--no-watch'])
	if r != 0: AIMLOG.append('CAST rc %d: %s' % (r, o.strip()[-100:])); back_to_menu(); return None
	if 'SPELL:' not in screen()[1]: return None	# no aim asked here (a delayed spell): the watcher takes it
	for f in targets[:n]:
		r, o = quiet(cmd_aim, m, ['#%d' % f.id, '--no-watch'])
		if r == 0: return f
		AIMLOG.append('#%d rc %d: %s' % (f.id, r, ' | '.join(o.strip().splitlines()[-2:])[:160]))
	abort_spell(); back_to_menu()
	return None


AIMLOG = []	# why each aim of the last cast_on failed (auto logs it)


def in_sight(m, targets):
	"""AIM --dry on each of TARGETS (the weapon's aim, nothing pressed, EXIT after): True at the first the panel shows
	(in sight), False when none does (auto --walk-mages: walk before casting, Coach 50)."""
	for f in targets:
		r, o = quiet(cmd_aim, m, ['#%d' % f.id, '--dry', '--no-watch'])
		back_to_menu()
		if r == 0: return True
	return False


def blast(m, me, fb, r2=10, rng=10, keep=None):
	"""The best Fireball square (the area model of `area`: foes within r2 caught, no member within keep (default r2)),
	within rng of me; (square, foes caught) or None when fewer than fb. A delayed spell lands a turn later: cast it
	with keep 40 (the foes walk in meanwhile: coach3, umber hulks closed 4 squares in one turn), aim it with keep 10."""
	cs = combatants(m); ps = [w for w in cs if w.side == PARTY_SIDE and w.size]; fs = alive_foes(cs)
	keep = r2 if keep is None else keep
	near = lambda c, w, r=r2: any((c[0] - s[0]) ** 2 + (c[1] - s[1]) ** 2 <= r for s in w.squares())
	occ = {q for f in fs for q in f.squares()}	# a foe's square before an empty one (Player 526: empty = no TARGET)
	best = None; bk = None
	for y in range(H):
		for x in range(W):
			if dist((me.x, me.y), (x, y)) > rng or any(near((x, y), p, keep) for p in ps): continue
			n = [f for f in fs if near((x, y), f)]
			k = (len(n), (x, y) in occ, -dist((me.x, me.y), (x, y)))
			if n and (not best or k > bk): best = ((x, y), n); bk = k
	return best if best and len(best[1]) >= fb else None


BLOCKED = set()	# squares a step was refused onto this fight (walls: the arena map holds combatants only)


def path_step(grid, start, goal_sqs):
	"""The first step of a shortest 8-way path from start to a square next to any of goal_sqs, round combatants and the
	walls learnt (BLOCKED); None when there is none known."""
	from collections import deque
	goals = {(g[0] + i, g[1] + j) for g in goal_sqs for i in (-1, 0, 1) for j in (-1, 0, 1)}
	seen = {start: None}; q = deque([start])
	while q:
		c = q.popleft()
		if c in goals and c != start:
			while seen[c] != start: c = seen[c]
			return (c[0] - start[0], c[1] - start[1])
		for d in KDIR:
			n = (c[0] + d[0], c[1] + d[1])
			if n in seen or not (0 <= n[0] < W and 0 <= n[1] < H) or n in BLOCKED or grid[n[1] * W + n[0]]: continue
			seen[n] = c; q.append(n)
	return None


def step_to(m, me, foe, n=12, stop=1):
	"""Walk me toward foe by a shortest path round combatants and the walls met so far (a refused step marks its square:
	Coach 41, coach3, a shambling mound behind walls). Once a step is taken the bar is MOVE/ATTACK and the attack is a
	move into the foe's square (coach3: AXEL's Left into a disir hit twice), as player_lab/dq/local/stepto.py (Player
	525) does. 'adjacent' (no step taken: aim), 'attacked', 'spent' or 'stuck'. STOP > 1 (a mage walking into spell
	range, Player 627): stop that far from the foe, no attack: 'near' (no step needed: 'adjacent')."""
	moved = False
	for i in range(n + 1):
		cs = combatants(m); cur = next((w for w in cs if w.id == me.id), None)
		f = next((w for w in cs if w.id == foe.id and w.hp > 0 and w.status == 0 and w.size), None)
		bar = screen()[1]
		if moved and 'MOVE/ATTACK' not in bar: return 'spent'
		if not cur or not f: return 'stuck'
		tx, ty = min(f.squares(), key=lambda s: dist((cur.x, cur.y), s))
		dx = (tx > cur.x) - (tx < cur.x); dy = (ty > cur.y) - (ty < cur.y)
		if stop > 1 and dist((cur.x, cur.y), (tx, ty)) <= stop: return 'near' if moved else 'adjacent'
		if dist((cur.x, cur.y), (tx, ty)) <= 1:
			if not moved: return 'adjacent'
			keys(KDIR[(dx, dy)], 'wait=0.5'); return 'attacked'
		d = path_step(m.rd(m.psp + ARENA, W * H), (cur.x, cur.y), f.squares())
		if not d: return 'stuck'
		keys(KDIR[d], 'wait=0.5'); moved = True
		w2 = next((w for w in combatants(m) if w.id == me.id), None)
		if w2 and (w2.x, w2.y) == (cur.x, cur.y):	# refused: a wall (CAN'T GO THERE)
			BLOCKED.add((cur.x + d[0], cur.y + d[1])); moved = 'MOVE/ATTACK' in screen()[1]
	return 'stuck'


MAGE_NEAR = 3	# a mage walking into spell range stops this many squares from the nearest foe
# the Gold Box class ids (DQK's and UA's lists: 0 cleric, 5 magic-user, 11 cleric / magic-user)
CURERS = (0, 11)	# cure first (a member under --heal in reach, herself included)
MAGES = (5, 11)	# the mage's turn (Fireball, Magic Missile, the weapon in reach; no walking in)
CASTERS_BACK = [False]	# a cleric with no foe in reach GUARDs instead of walking in (uafight sets it: Player 628)
FB_KEEP = lambda me: 40	# blast()'s keep (squared squares) when casting Fireball: room for a delayed spell (uafight: 10 for a magic-user)
SPELL_IMMUNE = lambda w: False	# a foe our spells don't touch (uafight: the rakshasa's 40, Player 629): auto casts none on it
BANDAGE_DYING = [False]	# auto --bandage (not --quick): a DYING member is BANDAGEd at the next member's turn, no hand
# back (Player 631, UA, done by hand with b; Coach 53: not yet seen live); DEAD still hands back
WALK_MAGES = [False]	# auto --walk-mages (Player 627; first tried in a fight Coach 50: UA's Dutiocs fight)
DISPEL_HELD = [False]	# auto --dispel (Player 631, UA): a member held is no hand back while a member who can act has
# DISPEL MAGIC in memory; that member's next turn casts it on the held one (Coach 54, the lab: UA's Dispel asks a TARGET)
HELD_IDS = set()	# the effect ids that hold a member (uafight: 52, Hold Person's and a ghoul's touch alike); empty: --dispel off


def held_ids(m, w):
	return {e[0] for e in w.effects(m)} & HELD_IDS


def dispeller(m, cs, but=None):
	"""A member who can cast DISPEL MAGIC now (--dispel): standing, not held, the spell in memory; or None."""
	for w in cs:
		if w.side == PARTY_SIDE and w.size and w.status == 0 and w.id != but and (w.lv_cleric or w.lv_mage) \
				and not held_ids(m, w) and 'DISPEL MAGIC' in w.memorized(m):
			return w
	return None


def auto_turn(m, me, pend, fb, heal):
	"""One member's turn by the defaults: (what was done, rc)."""
	global ME
	ME = me
	cs = combatants(m); fs = alive_foes(cs); ps = [w for w in cs if w.side == PARTY_SIDE]
	if not fs: return 'no foes', 0
	dying = [p for p in ps if p.size and p.status == 5]
	if BANDAGE_DYING[0] and dying and 'BANDAGE' in screen()[1]:	# one BANDAGE: the first DYING in party order, ends the turn
		keys('b', 'wait=0.8'); return 'BANDAGE (DYING: %s)' % ', '.join(p.name for p in dying), 0
	foe = min(fs, key=lambda w: (reach(me, w), w.hp, w.id))
	mem = me.memorized(m) if (me.lv_cleric or me.lv_mage) else []
	up = {p.name for p in ps if p.size and p.status == 0}
	aimed = {t for n, (k, t) in pend.items() if k == 'dispel' and n in up}	# a held member already a standing caster's
	held = [p for p in ps if p.size and p.status == 0 and p.id != me.id and '#%d' % p.id not in aimed
		and held_ids(m, p)] if DISPEL_HELD[0] else []
	if held and 'DISPEL MAGIC' in mem:
		r, o = quiet(cmd_cast, m, ['DISPEL MAGIC', '--no-watch'])
		if r == 0:
			pend[me.name] = ('dispel', '#%d' % held[0].id)
			if 'SPELL:' in screen()[1]: return auto_spell(m, me, pend, fb)
			return 'DISPEL MAGIC for %s (held; delayed: aimed when it asks)' % held[0].name, 0
		back_to_menu()
	if me.lv_cleric and me.cls in CURERS:	# a cleric (a cleric / magic-user too, Player 628): a cure on a member under 1/3 within reach (herself included)
		hurt = sorted((p for p in ps if p.size and p.status == 0 and p.hp < p.hpmax * heal and reach(me, p) <= 1),
			key=lambda p: p.hp / max(1, p.hpmax))
		cure = next((c for c in CURES if c in mem), None)
		if hurt and cure:
			r, o = quiet(cmd_cast, m, [cure, '--no-watch'])
			if r == 0:
				pend[me.name] = ('cure', hurt[0].name)
				return '%s on %s (HP %d/%d)' % (cure, hurt[0].name, hurt[0].hp, hurt[0].hpmax), 0
			back_to_menu()
	if me.cls in MAGES:	# a mage: Fireball on a cluster, else Magic Missile, else melee in reach, else GUARD
		sfs = [w for w in fs if not SPELL_IMMUNE(w)]	# Player 629: MAGIC MISSILE on a rakshasa (immune)
		if not sfs: mem = [s for s in mem if s not in ('FIREBALL', 'MAGIC MISSILE')]	# none to cast on: no walking in either
		if 'FIREBALL' in mem and blast(m, me, fb, keep=FB_KEEP(me)):
			r, o = quiet(cmd_cast, m, ['FIREBALL', '--no-watch'])
			if r == 0:
				pend[me.name] = ('area', None)
				if 'SPELL:' in screen()[1]: return auto_spell(m, me, pend, fb)
				return 'FIREBALL (delayed: aimed when it asks)', 0
			back_to_menu()
		why = 'no MAGIC MISSILE in memory' if sfs else 'every foe immune to spells'
		spells = 'FIREBALL' in mem or 'MAGIC MISSILE' in mem	# before the filter below (Coach 50: STRANILLA GUARDed)
		near = sorted(sfs, key=lambda w: (reach(me, w), w.hp, w.id))[:4]
		if WALK_MAGES[0] and 'MAGIC MISSILE' in mem and reach(me, foe) > MAGE_NEAR and not in_sight(m, near):
			mem = [s for s in mem if s != 'MAGIC MISSILE']	# none of the 4 nearest in sight: walk, don't cast (Coach 50: in
			why = 'MAGIC MISSILE: none of the 4 nearest in sight'	# UA an aborted spell ends the turn, so the walk never came)
		if 'MAGIC MISSILE' in mem:	# the memorized list read first (cast ones are +128: not counted)
			f = cast_on(m, me, 'MAGIC MISSILE', sorted(sfs, key=lambda w: (reach(me, w), w.hp, w.id)))
			if f: return 'MAGIC MISSILE on #%d %s' % (f.id, f.name), 0
			if 'AIM USE' not in screen()[1]: return 'MAGIC MISSILE: no foe in range or sight (aborted; %s)' % ' ;; '.join(AIMLOG), 0
			why = 'MAGIC MISSILE: no foe in range or sight (aborted; %s)' % ' ;; '.join(AIMLOG)
		r, o = quiet(cmd_aim, m, ['#%d' % foe.id, '--no-watch'])	# a sling, a staff, a dagger in reach
		if r == 0: return '%s: attacks #%d %s' % (why, foe.id, foe.name), 0
		back_to_menu()
		if WALK_MAGES[0] and spells and reach(me, foe) > MAGE_NEAR:	# walk into range (Player 627:
			st = step_to(m, me, foe, stop=MAGE_NEAR)	# STRANILLA stood at the start square all the Dutiocs fight)
			if st in ('near', 'spent', 'stuck'):
				if 'MOVE/ATTACK' in screen()[1]: keys('d', 'wait=0.6')	# DONE: end the move where it got
				a2 = actor(m)	# DQK's DONE ends the turn; UA's returns to the member's menu (Coach 46): end it there
				if a2 and a2.id == me.id and 'MOVE/ATTACK' not in screen()[1]: end_turn()
				return '%s: moved toward #%d %s (%s; stops %d short)' % (why, foe.id, foe.name, st, MAGE_NEAR), 0
		end_turn(); return 'GUARD (%s; no foe in weapon reach)' % why, 0
	r, o = quiet(cmd_aim, m, ['#%d' % foe.id, '--no-watch'])
	if r == 0: return 'attacks #%d %s' % (foe.id, foe.name), 0
	back_to_menu()
	if r in (5, 6) and CASTERS_BACK[0] and me.cls in CURERS:	# a cleric stays back (Player 628: CLARANA walked into four hell hounds)
		end_turn(); return 'GUARD (a cleric kept back; no foe in weapon reach)', 0
	if r in (5, 6) and me.cls not in MAGES:	# 5 no TARGET (out of reach), 6 the panel blank (out of sight): walk in
		st = step_to(m, me, foe)
		if st == 'attacked': return 'stepped in and attacked #%d %s' % (foe.id, foe.name), 0
		if st == 'spent': return 'moved toward #%d %s (moves spent)' % (foe.id, foe.name), 0
		if 'MOVE/ATTACK' in screen()[1]:	# stuck mid-move: end the move (DONE), as far as it got
			keys('d', 'wait=0.6'); return 'moved toward #%d %s, stuck: DONE' % (foe.id, foe.name), 0
	end_turn()
	return 'GUARD (aim rc %d)' % r, 0


def auto_spell(m, me, pend, fb):
	"""A delayed spell asks its target (the caster's SPELL: aim)."""
	global ME
	ME = me
	kind, who = pend.pop(me.name, ('?', None))
	bar = screen()[1]
	if any(x in bar for x in ('FIREBALL', 'ICE STORM', 'STINKING', 'CLOUD', 'METEOR', 'BLAST')): kind = 'area'
	if 'CURE' in bar or 'HEAL' in bar: kind = 'cure'	# never a foe (Coach 42: Player 573 a6, BOO's CURE CRITICAL WOUNDS healed a warlord)
	if 'DISPEL' in bar: kind = 'dispel'
	cs = combatants(m); fs = alive_foes(cs)
	if kind == 'dispel':	# on the held member (Coach 54, the lab: TARGET on the member, 'IS AFFECTED', its 52 gone)
		ps = [p for p in cs if p.side == PARTY_SIDE and p.size and p.status == 0 and held_ids(m, p)]
		for t in ([who] if who and any('#%d' % p.id == who for p in ps) else []) + ['#%d' % p.id for p in ps]:
			r, o = quiet(cmd_aim, m, [t, '--no-watch'])
			if r == 0: return 'aimed DISPEL MAGIC on %s' % t, 0
		abort_spell(); back_to_menu(); end_turn()
		return 'DISPEL MAGIC: no held member left in reach or sight (aborted, GUARD)', 0
	if kind == 'cure':
		ps = sorted((p for p in cs if p.side == PARTY_SIDE and p.size and p.status == 0 and reach(me, p) <= 1),
			key=lambda p: p.hp / max(1, p.hpmax))
		for t in ([who] if who else []) + ['#%d' % p.id for p in ps]:
			r, o = quiet(cmd_aim, m, [t, '--no-watch'])
			if r == 0: return 'aimed the cure on %s' % t, 0
		abort_spell(); back_to_menu(); end_turn()
		return 'the cure\'s aim: no member in reach (aborted, GUARD)', 0
	if kind == 'area':
		# never onto a foe among ours (Coach 41, coach3: a delayed FIREBALL asked its aim after the foes closed in;
		# aimed at the nearest foe it hit five members, SIR 56 -> 26, LUNA 33 -> 3): a safe square with 2+ foes, else 1
		b = blast(m, me, 2)
		if b:
			r, o = quiet(cmd_aim, m, ['%d,%d' % b[0], '--no-watch'])
			if r == 0: return 'aimed the blast at %d,%d (%d foes)' % (b[0][0], b[0][1], len(b[1])), 0
		b = blast(m, me, 1)
		if b:
			r, o = quiet(cmd_aim, m, ['%d,%d' % b[0], '--no-watch'])
			if r == 0: return 'aimed the blast at %d,%d (%d foe: none with 2 clear of the party)' % (b[0][0], b[0][1], len(b[1])), 0
		ps = [w for w in combatants(m) if w.side == PARTY_SIDE and w.size]
		# EXIT doesn't cancel it (coach3: the aim came straight back), and far empty squares are mostly out of sight
		# (coach3: five refused): squares on and round the foes (in sight), clear of every member, farthest first
		pr2 = lambda c: min((c[0] - q[0]) ** 2 + (c[1] - q[1]) ** 2 for p in ps for q in p.squares())
		cand = {(f0[0] + i, f0[1] + j) for f in fs for f0 in f.squares() for i in range(-2, 3) for j in range(-2, 3)}
		occ = {q for f in fs for q in f.squares()}	# an occupied square first (Player 526: an empty one gave no TARGET)
		cand = sorted((c for c in cand if 0 <= c[0] < W and 0 <= c[1] < H and pr2(c) > 10), key=lambda c: (c not in occ, -pr2(c)))
		tried = []
		for c in cand[:5]:
			r, o = quiet(cmd_aim, m, ['%d,%d' % c, '--no-watch']); tried.append('%d,%d rc %d' % (c + (r,)))
			if r == 0: return 'no 2-foe blast: aimed clear of the party at %d,%d (tried %s)' % (c + (', '.join(tried),)), 0
		return 'no safe blast (%s): HAND BACK' % (', '.join(tried) or 'no square clear of the party'), 8
	if fs and kind == '?':
		for f in sorted(fs, key=lambda w: (reach(me, w), w.hp))[:4]:
			r, o = quiet(cmd_aim, m, ['#%d' % f.id, '--no-watch'])
			if r == 0: return 'aimed at #%d %s' % (f.id, f.name), 0
	abort_spell()
	if 'AIM USE' in screen()[1]: end_turn()
	return 'the spell\'s aim: no target (aborted)', 0


BAD = re.compile(r'DRAINED|PARALYZ|IS HELD|HELPLESS|PETRIF|TURNS TO STONE|STONED|CHARMED|FEEBLEMIND')
HELD_TEXT = re.compile(r'IS HELD|PARALYZ')	# the hold --dispel answers (no other BAD word in the line)

def text_victim(t, names):
	"""The member a fight text hurts (BAD matched), or None."""
	seg = [x.strip() for x in t.split(' / ')]
	for i, x in enumerate(seg):
		if not BAD.search(x): continue
		if 'SLAYS HELPLESS' in x:	# 'X / SLAYS HELPLESS / Y': X struck the blow; only Y is the victim (Coach 42: 'AXEL
			# GREASE / SLAYS HELPLESS / THENOL WARLORD' handed back 15 times in Players 570-601)
			y = seg[i + 1] if i + 1 < len(seg) else ''
			n = next((n for n in names if y.startswith(n)), None)
			if n: return n
			continue
		if x.startswith('(HELPLESS)'): continue	# the panel's status word over a foe's name, not a message
		for y in ([seg[i - 1]] if i else []) + [x]:
			n = next((n for n in names if y.startswith(n)), None)
			if n: return n
	return None


IDLE_TURN = (re.compile(r'moved toward|GUARD|no foes|aborted'), re.compile(r'attack|aimed|BANDAGE| on #'))	# no blow, no cast
idle_turn = lambda did: bool(IDLE_TURN[0].search(did)) and not IDLE_TURN[1].search(did)
CHASE_ROUNDS = [0]	# auto's CHASE line in rounds (0 off: DQK unchanged; uafight sets 3)
CARRY_ON = {172, 215}	# effects auto fights on with (DISEASED: a mummy's; cure it after), reported at the end


def cmd_auto(m, a):
	"""Run the whole fight with no model turns; exit 0 won, 8 handed back (a member under the stop line, down or dead:
	the Player reloads or steps in), 3 a prompt with foes left, 4 timeout."""
	opt = lambda k, d: type(d)(a[a.index(k) + 1]) if k in a else d
	maxs = opt('--max', 1200.0); fb = opt('--fb', 3); heal = opt('--heal', 1 / 3); stop = opt('--stop', 1 / 4)
	logf = opt('--log', ''); quick = '--quick' in a; area = opt('--area', os.environ.get('DQ_AREA', ''))
	BANDAGE_DYING[0] = '--bandage' in a; DISPEL_HELD[0] = '--dispel' in a and bool(HELD_IDS); WALK_MAGES[0] = '--walk-mages' in a; kind = opt('--kind', 'wander')	# fights.tsv's kind: 'set' for a set fight (Player 627)
	t0 = time.time(); pend = {}; turns = 0; result = None
	cs = combatants(m)
	down0 = {w.id for w in cs if w.side == PARTY_SIDE and (w.status != 0 or w.hp < w.hpmax * stop)}
	foes0 = {}
	for i in range(20):	# a fight just begun may not be on the field yet (coach3: two QUICK trials began too early)
		if alive_foes(cs) and 'CAMPING' not in ' '.join(lines(text())): break
		time.sleep(0.5); cs = combatants(m)
	for w in alive_foes(cs): foes0[w.name] = foes0.get(w.name, 0) + 1
	if not foes0 or 'CAMPING' in ' '.join(lines(text())):
		print('fight.py auto: not in a fight (no foe on the field)'); return 2
	wa = ['--max', '120', '--quiet'] + (['--log', logf] if logf else [])

	def say(s):
		line = '%6.1f %s' % (time.time() - t0, s); print(line, flush=True)
		if logf: open(logf, 'a').write(time.strftime('%H:%M:%S ') + 'auto ' + line + '\n')

	lv0 = {w.id: w.levels for w in cs if w.side == PARTY_SIDE}
	names = [w.name for w in cs if w.side == PARTY_SIDE]
	seen = [len(TEXTS)]
	# what the HP doesn't show (Coach 41, coach3 a4: SIR held by a mummy's touch, status OKAY, then MUMMY SLAYS HELPLESS
	# SIR LOIN WITH ONE CRUEL BLOW: 123 -> 0 in one foe turn; BAND GETS DRAINED twice)
	# the victim is the segment before the words ('BAND AIDA / GETS DRAINED'), or after 'SLAYS HELPLESS' (coach3 a6: 'AXEL
	# GREASE / ATTACKS / UMBER HULK / ... / IS KILLED' is the hulk's death); deaths themselves come from the status
	victim = lambda t: text_victim(t, names)

	eff0 = {w.id: {e[0] for e in w.effects(m)} for w in cs if w.side == PARTY_SIDE}

	def low():
		for w in combatants(m):	# a new effect on a member: auto casts no buffs, so a foe put it there (held? feared?)
			if w.side == PARTY_SIDE and w.id in eff0 and w.status == 0:
				e = {x[0] for x in w.effects(m)} - eff0[w.id] - CARRY_ON
				if e and DISPEL_HELD[0] and e <= HELD_IDS and not quick and dispeller(m, combatants(m), but=w.id):
					continue	# held: a member with DISPEL MAGIC casts it at its turn (auto_turn)
				if e: return '%s has a new effect %s (held? feared? VIEW it: a held member is slain in one blow)%s' % (
					w.name, ', '.join(EFFECTS.get(x, 'id %d' % x) for x in sorted(e)),
					' (--dispel: no member who can act has DISPEL MAGIC)' if DISPEL_HELD[0] and e <= HELD_IDS else '')
		new = TEXTS[seen[0]:]; seen[0] = len(TEXTS)
		for t in new:
			if BAD.search(t) and victim(t):
				if DISPEL_HELD[0] and not quick and HELD_TEXT.search(t) and not BAD.search(HELD_TEXT.sub('', t)):
					v = next((w for w in combatants(m) if w.side == PARTY_SIDE and w.name == victim(t)), None)
					if v and v.status == 0 and dispeller(m, combatants(m), but=v.id): continue	# held: --dispel's
				return 'the text: %s' % t.strip()[:120]
		for w in combatants(m):
			if w.side != PARTY_SIDE or w.id in down0: continue
			if w.id in lv0 and w.levels != lv0[w.id] and sum(w.levels) < sum(lv0[w.id]):	# a level drained (spectres)
				return '%s DRAINED (a level lost: reload, as floop8 and Player 528)' % w.name
			if BANDAGE_DYING[0] and not quick and w.status in (4, 5): continue	# bandaged at the next turn (auto_turn)
			if w.status in (4, 5, 6, 7) or w.status == 0 and w.hp < w.hpmax * stop:
				return '%s HP %d/%d %s' % (w.name, w.hp, w.hpmax, w.st())
		return None

	say('foes: %s; %s' % (', '.join('%s x%d' % kv for kv in sorted(foes0.items())), 'QUICK' if quick else 'the defaults'))
	quicked = set(); prev = None; again = 0; last_hp = None; still = 0; idle = 0
	while time.time() - t0 < maxs:
		bad = low()
		if bad:
			if quick:	# take control back: SPACE, then the next member's turn
				keys('space', 'wait=0.3', 'space'); cmd_watch(m, wa)
			say('HAND BACK: %s' % bad); result = 'handback'; code = 8; break
		if quick:
			r = cmd_watch(m, wa, until=low)
		else:
			r = cmd_watch(m, wa, moves=True)
		if r == 9: continue	# a member under the line: handled at the loop's top
		if r == 3 and 'CONTINUE BATTLE' in screen()[1]:	# the last foe's death lands a grab late (coach3 q7, q8: the
			time.sleep(1.0)	# worms all dead, read as foes left)
		if not alive_foes(combatants(m)):
			t, bar = screen()
			for i in range(3):	# the last kill by a move: end the move, wait for the end prompt (coach3 a10)
				if 'CONTINUE BATTLE' in bar or 'PRESS RETURN' in bar: break
				if 'MOVE/ATTACK' in bar: keys('d', 'wait=0.6')
				cmd_watch(m, ['--max', '8', '--quiet'] + (['--log', logf] if logf else [])); t, bar = screen()
			dying = [w.name for w in party(m) if w.status == 5]
			if 'CONTINUE BATTLE' in bar and not dying and '--keep' not in a:	# the last foe down (coach3: NO = THE PARTY HAS WON)
				keys('n', 'wait=2.5'); t, bar = screen()
			say('no foes left: %s%s' % (' / '.join(s for s in lines(t) if s)[:200],
				(' (DYING: %s: CONTINUE BATTLE? left for BANDAGE)' % ', '.join(dying)) if dying else ''))
			result = 'won'; code = 0; break
		if r == 3 and 'ABORT SPELL' in screen()[1]:	# a spell's aim left by EXIT: YES, and on (Coach 42)
			keys('y', 'wait=0.8'); say('ABORT SPELL? answered YES'); prev = None; continue
		if r == 3:
			say('a prompt with foes left: hand back'); result = 'prompt'; code = 3; break
		if r == 4:
			say('timeout'); result = 'timeout'; code = 4; break
		me = actor(m)
		if not me:
			time.sleep(0.3); me = actor(m)
		if not me: say('no actor at a member stop: %s' % (STOP,)); result = 'lost'; code = 4; break
		if me.side != PARTY_SIDE: time.sleep(0.3); continue	# a foe's turn caught between grabs
		turns += 1
		hp = tuple((w.id, w.hp, w.status) for w in combatants(m))
		if hp != last_hp: last_hp = hp; still = 0
		else: still += 1
		if still >= 3 * max(1, len([w for w in combatants(m) if w.side == PARTY_SIDE and w.status == 0])):
			say('STALLED: three rounds with no HP change (a foe out of sight or out of reach: walk in by hand)')
			result = 'stalled'; code = 3; break
		again = again + 1 if me.id == prev else 0; prev = me.id
		if again >= 2 and not (STOP and STOP[0] == 'spell'):	# back on the menu twice in one turn (a wall the map
			# doesn't show: coach3, AXEL's step CAN'T GO THERE, DONE, step again, for 7 minutes): end the turn
			if 'MOVE/ATTACK' in screen()[1]: keys('d', 'wait=0.6')
			end_turn(); say('%s: GUARD / END (no way through)' % me.name); again = 0; prev = None; continue
		if STOP and STOP[0] == 'move':	# MOVE/ATTACK held (a kill by a move leaves moves): DONE, back to the menu
			if 'MOVE/ATTACK' in screen()[1]: keys('d', 'wait=0.6'); did, rc = 'DONE (left mid-move)', 0
			else: did, rc = auto_turn(m, me, pend, fb, heal)	# the bar was the last member's (d here = DELAY)
		elif STOP and STOP[0] == 'spell':
			did, rc = auto_spell(m, me, pend, fb)
		elif quick and me.id not in quicked:
			keys('q', 'wait=0.3'); quicked.add(me.id); did, rc = 'QUICK', 0
		else:
			did, rc = auto_turn(m, me, pend, fb, heal)
		say('%s: %s' % (me.name, did))
		if rc == 8: result = 'handback'; code = 8; break
		# a chase (Player 632, UA: a fleeing shaman chased 10 min; its spells kept HP changing, so STALLED never came):
		# three rounds with no member attacking or casting on a foe hand back
		idle = idle + 1 if idle_turn(did) else 0
		if CHASE_ROUNDS[0] and idle >= CHASE_ROUNDS[0] * max(1, len([w for w in combatants(m) if w.side == PARTY_SIDE and w.status == 0])):
			say('CHASE: three rounds with no member attacking or casting (a fleeing foe? finish it by hand or let it go)')
			result = 'stalled'; code = 3; break
	else:
		say('timeout (%d s)' % maxs); result = 'timeout'; code = 4
	mins = (time.time() - t0) / 60
	try:
		ill = ['%s %s' % (w.name, ', '.join(EFFECTS.get(x, 'id %d' % x) for x in sorted({e[0] for e in w.effects(m)} - eff0.get(w.id, set()))))
			for w in party(m) if {e[0] for e in w.effects(m)} - eff0.get(w.id, set())]
		if ill: say('new effects (cure after the fight): %s' % '; '.join(ill))
	except Exception: pass
	ps = [w for w in combatants(m) if w.side == PARTY_SIDE] if result != 'won' else party(m)
	say('%s in %.1f min, %d member turns; party: %s' % (result.upper(), mins, turns,
		'  '.join('%s %d/%d%s' % (w.name.split()[0], w.hp, w.hpmax, '' if w.status == 0 else ' ' + w.st()) for w in ps)))
	if '--no-record' not in a:
		import dqfights
		dqfights.add(kind, area or 'block %s' % _block(m), foes=foes0, result=result, minutes=mins,
			mode='quick' if quick else 'auto', turns=turns)
	return code


def _block(m):
	try:
		import dqwalk
		return dqwalk.block(m)
	except Exception:
		return '?'


def cmd_mem(m, a):
	print('pid %d, RAM at %#x, PSP %#x (segment %04x)' % (m.pid, m.base, m.psp, m.psp // 16))
	print('pointers %#x, slots %#x, arena %#x' % (m.psp + PTRS, m.psp + SLOTS, m.psp + ARENA))
	return 0


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	cmds = {'list': cmd_list, 'status': cmd_status, 'map': cmd_map, 'aim': cmd_aim, 'cast': cmd_cast, 'watch': cmd_watch,
		'do': cmd_do, 'mem': cmd_mem, 'use': cmd_use, 'adj': cmd_adj, 'area': cmd_area, 'auto': cmd_auto}
	if argv[0] not in cmds: sys.exit('fight.py: no command %r (%s)' % (argv[0], ', '.join(cmds)))
	if argv[0] in ACTS:
		gate_check()
	return cmds[argv[0]](Mem(), argv[1:])


ACTS = ('aim', 'cast', 'use', 'do')   # the commands that press keys in a fight: the party gate runs before each (not auto: a wanderer comes unprepared; the gate is the set fight's door)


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
