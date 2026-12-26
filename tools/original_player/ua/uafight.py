#!/usr/bin/env python3
"""uafight.py: the fight tool for Unlimited Adventures (Heirs to Skull Crag) (Coach 45): Dark Queen's fight.py with
UA's addresses and record layout. Every command of fight.py works as there (its help: `uafight.py help`):

  uafight.py list | map [--all] | status | aim TARGET | cast SPELL TARGET | use ITEM [TARGET] | adj | area
             | watch | do KEY... | auto [--quick] [--bandage] [--dispel] ... | mem
  uafight.py turn KEY... | turn aim TARGET | turn cast SPELL [TARGET]   (Player wish 2) one call a turn: the action,
             then only the damage and status lines and one line of both sides' HP and squares; the full watch
             goes to $UA_LAB/runs/<run>/watch.log
  cast (and turn cast) needs a TARGET (Player 634): UA's aimed spells ask it now or, delayed, at a later segment; only
  BLESS, PRAYER and MIRROR IMAGE need none; --no-target casts without one
  several TARGETs (Player 637, Coach 56): `cast 'HOLD PERSON' '#9' '#8'` / `aim '#9' '#8'`: UA's HOLD PERSON asks 3
  targets, a foe chosen twice asks again; when the TARGETs run out one EXIT casts it on those chosen (seen: 'THUG / IS
  UNAFFECTED' for each, then the next turn: the spell was not lost, the foes resisted); --more leaves the aim open
  confused members (Player 637, Coach 56): effect 35 CONFUSED; the game turns one to the foes' side (side byte 1) for
  rounds: list shows it 'party ... TURNED', auto never attacks it and fights on (the HP stop line still hands back)
  HOLD PERSON (Coach 57, seen): only character races (the record's race under 6: humans, elves, dwarves...): every
  monster race does nothing; a design file's monster (MONSTnnn.DAT) fights with saves 0 and saves every time: cast and
  aim warn on such a TARGET (the cast goes on); uapr counts neither
  clouds (Player 639, Coach 57): UA's STINKING CLOUD turns its 2x2 squares to terrain 29 (move cost 1, not a wall):
  map shows them '~', turn's line ends '|| CLOUD x,y ...'; auto and step_to never walk a member into one (a foe in a
  cloud is attacked from a clear square next to it, or not at all); CLOUDKILL's 65 assumed (Pool's numbering), not seen

What memory holds (CKIT.EXE, found in coach_ua 2026-12-25 in GEO005 3,17's Dutiocs fight: 6 members, 4 minotaurs,
5 ogres, 4 hill giants, an ogre mage, and Sir Dutiocs with two road guards on the party's side; offsets from CKIT's
PSP, uacore.ckit_psp):
- the combatant pointer table, PSP+0x3C931: far pointers, 1-based (id k at +4k): the party (1-6), the foes (7-20),
  then the allies (21-23: Sir Dutiocs, the road guards; side 0, as the party).
- the arena slots, PSP+0x3DCB6: 6 bytes an id (x word, y word, id, size), as DQK; size 2 = 1 wide x 2 tall (the
  minotaurs, ogres and giants), 1 = one square.
- the arena, PSP+0x3CEAA: 50 x 25 bytes, each square the id on it (a big monster's id on both its squares).
- whose turn it is: a far pointer to the actor's record at PSP+0x3C41D (CLARANA -> NIVLOC -> LADY ILLIS as DELAY
  passed two turns); the turn order is a far-pointer list at PSP+0x3D56E (CLARANA first, as the game began).
- a combatant record: the same 398-byte record as the save's and the camp's (no separate combat copy as DQK's 414):
  the name at +96; from the name: HP max +33, can act +286, side +287 (0 the party and allies, 1 the foes), AC front
  +289 (60 - x), HP now +299 (DQK's offsets -5 from +286 on), the class -7, the levels +56+k, the spells in memory
  +102; the effects list's far pointer at record+4 (10-byte entries, the next pointer at +6).
- the arena's terrain (Coach 46, GEO008 10,14's snake nest in the keep's cellar, an indoor arena with diagonal walls):
  a far pointer at PSP+0x3D6AB to the combat map: +2 the view's left column, +4 its top row (words), +9 the 50 x 25
  terrain indexes (row stride 50); the terrain table at PSP+0x37035 gives each index (1-based, 4 bytes) its move cost
  first: 255 no entry. Seen: floor 23 cost 1; the diagonal wall band 5 / 4 / 14, where 5 costs 1 (members stood on it,
  CLARANA stepped onto it) and 4 and 14 are 255 (two steps onto 4 and one onto 14 refused); outdoors grass 69 cost 1,
  trees 44 cost 2 (Coach 45's tree step). `map` marks '#' walls and ':' double cost; the walls go into step_to's
  BLOCKED before the first step, so auto's walk-in plans round them (it no longer learns them by refusals).
The status byte: name-2 (0 OKAY, 4 UNCONSCIOUS, 5 DYING, 6 DEAD: DQK's numbers; seen on four fallen foes).
The party gate (Coach 46): aim, cast, use, do and turn run uasheet's gate first (uasheet.py gate / waive).
Settings: uacore.py (DISPLAY: the lab's DOSBox).
"""
import os, re, struct, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u
import fight

fight.PTRS, fight.SLOTS, fight.ARENA, fight.ACTOR = 0x3C931, 0x3DCB6, 0x3CEAA, 0x3C41D
fight.HEADS = ()
PRE = 96
STATUS_AT = -2	# from the name (seen, Coach 45: a minotaur 'GOES DOWN AND IS DYING' read 5, another 4 UNCONSCIOUS, ogres 6 DEAD)
fight.STATUS = {0: 'OKAY', 1: 'ANIMATED', 2: 'TEMPGONE', 3: 'RUNNING', 4: 'UNCONSCIOUS', 5: 'DYING', 6: 'DEAD',
	7: 'STONED', 8: 'GONE'}
fight.Mem = u.mem_class()


def gate_check():
	"""The party gate (dqsheet's shape, Coach 46): uasheet.gate() on $UA_SAVE or the newest slot written; refuses (exit
	7, the lines) while DOWN, UNIDENTIFIED or UNREADIED hold a line with no reason logged (uasheet.py waive). Before
	aim, cast, use, do and turn; not auto (a wanderer comes unprepared: the gate is the set fight's door, as DQK). With a
	foe standing (a fight on) the SPELLS lines are left out (Player 632, Coach 54): the spells cast in the fight are not
	the party's preparation; DOWN, UNIDENTIFIED and UNREADIED still refuse."""
	import uasheet
	try:	# a fight on (a foe standing): SPELLS left out (Player 632: the gate refused turn / aim / cast once spells were
		infight = bool(fight.alive_foes(fight.combatants(fight.Mem())))	# cast; the slot's empty slots are the fight's casts)
	except (Exception, SystemExit):
		infight = False
	ok, t = uasheet.gate(skip=('SPELLS',) if infight else ())
	if not ok: print(t); sys.exit(7)
	if len(t.splitlines()) > 1 and not os.environ.get('UA_GATE_QUIET'): print(t, file=sys.stderr)


fight.gate_check = gate_check


_BaseWho = fight.Who


class Who(_BaseWho):
	def __init__(self, m, k, rec):
		self.id = k; self.rec = rec
		b = m.rd(rec, 398); n = b[PRE:]
		self.name = n[:16].split(b'\0')[0].decode('latin-1').upper().strip()
		self.hpmax = n[33]; self.status = b[PRE + STATUS_AT]; self.up = n[286]; self.side = n[287]
		self.ac = 60 - n[289]; self.hp = n[299] if n[299] <= self.hpmax else n[299] - 256
		self.cls = b[PRE - 7]; self.lv_cleric = n[61]; self.lv_mage = n[66]; self.levels = bytes(n[56:72]) + bytes([n[41]])
		x, y, i, z = struct.unpack_from('<hhBB', m.rd(m.psp + fight.SLOTS + 6 * k, 6))
		self.x, self.y, self.size = x, y, z
		self.eff_ptr = struct.unpack_from('<HH', b, 4)
		self.raw_side = self.side; self.turned = False	# turned: a confused member on the foes' side (combatants)

	def st(self):
		return 'TURNED' if self.turned and self.status == 0 else _BaseWho.st(self)

	def effects(self, m):
		out = []; o, s = self.eff_ptr; n = 0
		while s and n < 40:
			e = m.rd(s * 16 + o, 10)
			out.append((e[0], struct.unpack_from('<H', e, 2)[0], e[4], e[5])); o, s = struct.unpack_from('<HH', e, 6); n += 1
		return out

	def memorized(self, m):
		import uasheet
		sp = uasheet.spells(); b = m.rd(self.rec + PRE + 102, 80); out = []
		for x in b:
			if not x: break
			if x < 128 and x < len(sp): out.append(sp[x].upper())
		return out


fight.Who = Who
# UA's effect ids on the combat records (Coach 47, the snake nest: every snake's list held 64 at load, the members it
# killed 55; the Gold Box numbering, uamon.py's specials).
fight.EFFECTS.update({55: 'POISONED', 64: 'POISON (its hit: save or die)', 95: 'RESISTS SLEEP AND CHARM 90%',
	18: 'RESISTS CHARM 30%', 105: "A RANGER'S BONUS AGAINST GIANTS",
	# Coach 49 (the nest with lab overrides): a ghoul's touch held a member with 52 (dur 10); an owlbear's hug left 221
	# (one a hug, str the member's own id; some stay after the fight and in the save; the member still acts); a downed
	# troll 225 (3 rounds) then 226 (3 HP back a round), 218 its count to rising (216 / 217).
	52: 'HELD (Hold Person; a ghoul\'s touch)', 221: 'HUGGED (an owlbear)', 218: 'RISES AGAIN IN (rounds)',
	225: 'REGENERATES IN (rounds)', 226: 'REGENERATES 3 HP A ROUND',
	# Coach 56 (the nest, champions casting only CONFUSION: SPELL:CONFUSION on screen, 35 on the members it caught;
	# 77 came at a confused member's turn as its side turned, 111 later on the confused member and foe alike)
	35: 'CONFUSED', 77: 'CONFUSED (acting: its side turned)', 111: 'CONFUSED (seen with 35)'})
# auto fights on through confusion (Player 637: skip the confused members): combatants keeps them on the party's side,
# so auto never attacks them; the stop line (HP) still hands back, and the end lists them (cure after the fight)
fight.CARRY_ON.update({35, 77, 111})
# auto (Player 628, GEO011): clerics kept back; a magic-user's Fireball went off at once in the lab (STRANILLA, Coach 49:
# the efreeti fight), a cleric / magic-user's came at her next turn (CLARANA, the troll test): only the latter needs room
fight.CASTERS_BACK[0] = True
# auto --dispel (Player 631; Coach 54, the lab at GEO008 10,14: CLARANA's HOLD PERSON on TORNILEE gave 'IS HELD' and 52
# dur 8 str 5, the id a ghoul's touch gives; her DISPEL MAGIC (delayed: it asked at her next turn) asked a TARGET, took
# TORNILEE as one, 'TORNILEE / IS AFFECTED', and 52 left the list; 105 stayed)
fight.HELD_IDS.update({52})
fight.CHASE_ROUNDS[0] = 3	# Player 632: a fleeing shaman chased 10 min; CHASE hands back after 3 idle rounds
_SPIMM = {}


def spell_immune(w):
	"""A foe whose monster record (uamon: MONST.GLB and the design's overrides, matched by its whole name) is immune to
	spells: the rakshasa's 40 (spells under 8th level), dqmon's 117 / 79 (Player 629, GEO011: auto cast MAGIC MISSILE
	on the rakshasas). Allies and unknown names: not immune."""
	if w.name not in _SPIMM:
		import uamon
		if not _SPIMM.get(None):
			_SPIMM[None] = {uamon.fields(r)['name'].upper(): uamon.fields(r)['immune'] for r in uamon.library()[0].values()}
		imm = ' '.join(_SPIMM[None].get(w.name.upper(), []))
		_SPIMM[w.name] = 'spells' in imm or 'most magic' in imm
	return _SPIMM[w.name]


fight.SPELL_IMMUNE = spell_immune
fight.FB_KEEP = lambda me: 10 if me.cls == 5 else 40
_combatants = fight.combatants


HEAD, TAIL = 0x3C3A4, 0x3C3BC	# far pointers to the party's first and last records (Coach 56, coach_ua: in a fight,
# walking and in camp; 7 members: TORNILEE's, 6 (slot C): STRANILLA's); the records' own chain (+0) runs from the last
# member on into the monsters in a fight, so the walk stops at TAIL


def party_recs(m):
	"""The party's record addresses (head to tail by the chain), or an empty set when the walk does not reach TAIL."""
	h, t = m.far(m.psp + HEAD), m.far(m.psp + TAIL); out = []; r = h
	while r and len(out) < 8:
		out.append(r)
		if r == t: return set(out)
		r = m.far(r)
	return set()


def combatants(m):
	"""fight.py's list; at CONTINUE BATTLE? every record's side byte reads 1 (seen, Coach 45: the party, Sir Dutiocs and
	the dead foes alike), so when no one reads 0 the side comes from name-1 (1 on the monsters' records, 0 on the
	party's and the allies' in the Dutiocs fight).
	Confusion (Player 637, GEO011 13,2; Coach 56, the nest with drow champions casting only CONFUSION): effect 35 on a
	member; at its turn 77 is added, its side byte (+287) and name-1 both go to 1, 77 leaves and name-1 goes back to 0,
	the side byte stays 1 for rounds (TORNILEE: 5 minutes, 35 coming and going): fight.py read that member as a foe and
	auto attacked it (UA: ATTACK ALLY?). A confused foe's name-1 went 1 -> 0 and stayed. So a party record (party_recs)
	is always the party's here; `turned` marks one whose side byte reads 1 while another member's reads 0."""
	cs = _combatants(m)
	if cs and not any(w.side == fight.PARTY_SIDE and w.size and w.status == 0 for w in cs):	# (a downed member kept its 0)
		for w in cs: w.side = m.rd(w.rec + PRE - 1, 1)[0]
	pr = party_recs(m) if cs else set()
	any0 = any(w.rec in pr and w.raw_side == fight.PARTY_SIDE for w in cs)
	for w in cs:
		if w.rec in pr:
			w.turned = any0 and w.raw_side != fight.PARTY_SIDE; w.side = fight.PARTY_SIDE
	return cs


fight.combatants = combatants


# --- the arena's terrain (row 14, Player wish 1; Coach 46) --------------------------------------------------------
MAPPTR = 0x3D6AB	# a far pointer to the combat map: +2 the view's left column (word), +4 its top row, +9 the 50 x 25 cells
TERRAIN = 0x37035	# the terrain table in CKIT's data: 4 bytes a terrain index (1-based): move cost (255 none), 3 more
WALL_COST = 255


def terrain(m):
	"""(cells, costs, view origin) of the fight on screen, or None when the map does not read as one: cells the terrain
	index per square (row stride 50), costs[t] the move cost of terrain t (0 is off the arena: blocks)."""
	try:
		o, s = struct.unpack_from('<HH', m.rd(m.psp + MAPPTR, 4)); rec = s * 16 + o
		if not s or rec < m.psp: return None
		head = m.rd(rec, 9); cells = m.rd(rec + 9, fight.W * fight.H)
		tab = m.rd(m.psp + TERRAIN, 4 * 71)
	except Exception: return None
	costs = [WALL_COST] + [tab[4 * k] for k in range(71)]
	if costs[1:5] != [WALL_COST] * 4 or costs[5] != 1: return None	# the table's first entries, as read in coach_ua
	if max(cells) > 71: return None
	return cells, costs, (head[2], head[4])


def walls(m):
	"""(walls, slow): the squares no one can enter (cost 255 or terrain 0) and the ones that cost double (2)."""
	t = terrain(m)
	if not t: return set(), set()
	cells, costs, _o = t; W = fight.W
	wl = {(i % W, i // W) for i, c in enumerate(cells) if costs[c] == WALL_COST}
	sl = {(i % W, i // W) for i, c in enumerate(cells) if 1 < costs[c] < WALL_COST}
	return wl, sl


_combatants2 = fight.combatants


# Clouds on the combat map (Player 639 / Lead 01:16, GEO013's efreeti: auto walked three fighters into STRANILLA's
# Stinking Cloud and the elemental slew them helpless). Coach 57, coach_ua's nest: CLARANA's STINKING CLOUD aimed at a
# snake on 28,14 set the 2x2 cells 28,14 29,14 28,15 29,15 from floor 23 to terrain 29 (move cost 1, so not a wall)
# and the snake STARTS TO COUGH. 65 is Cloudkill's by Pool's numbering (one below Pool's 30 / 66 as 29 is): not seen.
CLOUD_TERRAIN = {29: 'STINKING CLOUD', 65: 'CLOUDKILL (assumed, not seen)'}
_CLOUD = set()	# the cloud squares now in fight.BLOCKED (taken out again when the cloud goes)


def clouds(m):
	"""{(x, y): terrain} of the cloud squares on the combat map now."""
	t = terrain(m)
	if not t: return {}
	cells, _c, _o = t; W = fight.W
	return {(i % W, i // W): c for i, c in enumerate(cells) if c in CLOUD_TERRAIN}


def combatants_walls(m):
	"""The list, and the arena's walls and the clouds now on it into fight.BLOCKED, so step_to / auto plan round them
	from the first step: no member is walked into a cloud (one already in it may step out; a foe in it is attacked
	from a clear square next to it, or not at all: 'stuck', GUARD)."""
	cs = _combatants2(m)
	if cs:
		wl = walls(m)[0]; cl = set(clouds(m))
		fight.BLOCKED.difference_update(_CLOUD - wl - cl); fight.BLOCKED.update(wl, cl)
		_CLOUD.clear(); _CLOUD.update(cl)
	return cs


fight.combatants = combatants_walls


def cmd_map(m, a):
	"""fight.py's map with the terrain: '#' a wall (no entry), ':' double cost (outdoor trees), '.' open."""
	cs = fight.combatants(m); grid = m.rd(m.psp + fight.ARENA, fight.W * fight.H); W, H = fight.W, fight.H
	me = fight.actor(m); wl, sl = walls(m); cl = clouds(m)
	letters = {}; pl = iter('123456789'); fl = iter('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz')
	for w in cs: letters[w.id] = next(pl, '+') if w.side == fight.PARTY_SIDE else next(fl, '?')
	used = [(i % W, i // W) for i in range(W * H) if grid[i]]
	if '--all' in a or not used: x0, x1, y0, y1 = 0, W - 1, 0, H - 1
	else:
		pad = 4
		x0 = max(0, min(p[0] for p in used) - pad); x1 = min(W - 1, max(p[0] for p in used) + pad)
		y0 = max(0, min(p[1] for p in used) - pad); y1 = min(H - 1, max(p[1] for p in used) + pad)
	print('    ' + ''.join('%-2d' % (x % 100) if x % 2 == 0 else '  ' for x in range(x0, x1 + 1)))
	for y in range(y0, y1 + 1):
		row = ''
		for x in range(x0, x1 + 1):
			k = grid[y * W + x]
			row += (letters.get(k, '?') if k else '#' if (x, y) in wl else '~' if (x, y) in cl else ':' if (x, y) in sl else '.') + ' '
		print('%2d  %s' % (y, row))
	if not wl and not sl: print('(no terrain read: walls unknown)' if not terrain(m) else '(no walls on this arena)')
	else: print("'#' wall (no entry)  ':' double move cost  '.' open" + ("  '~' a cloud (auto never walks in)" if cl else ''))
	for (x, y), c in sorted(cl.items()): print('cloud %d,%d: %s' % (x, y, CLOUD_TERRAIN[c]))
	for w in cs:
		if not w.size: continue
		rg = (' range %d' % min(fight.dist((me.x, me.y), s) for s in w.squares())) if me else ''
		print('%s #%-2d %-16s %s HP %d/%d %s%s' % (letters[w.id], w.id, w.name, '/'.join('%d,%d' % s for s in w.squares()),
			w.hp, w.hpmax, w.st(), rg))
	if me: print('turn: %s at %d,%d' % (me.name, me.x, me.y))
	return 0


fight.cmd_map = cmd_map


def party(m):
	"""The party: ids 1.. of the pointer table while side 0 (in a fight), else the RAM chain (camp)."""
	out = [w for w in fight.combatants(m) if w.side == fight.PARTY_SIDE]
	if out: return out
	import uasheet
	return [Who(m, i + 1, o) for i, (o, *_r) in enumerate(uasheet.ram_party(m))]


fight.party = party


def moves_left(bar):
	m = re.search(r'MOVE LEFT = *(\d+)', bar); return int(m.group(1)) if m else None


def step_to(m, me, foe, n=14, stop=1):
	"""fight.py's step_to for UA: when the moves run out UA keeps the bar at MOVE/ATTACK, MOVE LEFT = 0 UNDO DONE and
	waits (seen, Coach 45; DQK ended the turn itself), and DONE goes back to the member's menu: so at 0 moves (or
	stuck) DONE, then GUARD / END, and 'spent'; a key that moved nobody at 0 moves is not a wall. STOP > 1 (auto
	--walk-mages): stop that far from the foe, no attack: 'near' (the bar left at MOVE/ATTACK for auto's DONE), or
	'adjacent' when no step was needed (Coach 50: the first try in a fight hit fight.py's stop= on this one)."""
	moved = False
	def finish():
		fight.keys('d', 'wait=0.6'); fight.end_turn(); return 'spent'
	for i in range(n + 1):
		cs = fight.combatants(m); cur = next((w for w in cs if w.id == me.id), None)
		f = next((w for w in cs if w.id == foe.id and w.hp > 0 and w.status == 0 and w.size), None)
		bar = fight.screen()[1]
		if moved and 'MOVE/ATTACK' not in bar: return 'spent'
		if moved and moves_left(bar) == 0: return finish()
		if not cur or not f: return finish() if moved else 'stuck'
		tx, ty = min(f.squares(), key=lambda s: fight.dist((cur.x, cur.y), s))
		dx = (tx > cur.x) - (tx < cur.x); dy = (ty > cur.y) - (ty < cur.y)
		if stop > 1 and fight.dist((cur.x, cur.y), (tx, ty)) <= stop: return 'near' if moved else 'adjacent'
		if fight.dist((cur.x, cur.y), (tx, ty)) <= 1:
			if not moved: return 'adjacent'
			fight.keys(fight.KDIR[(dx, dy)], 'wait=0.5'); return 'attacked'
		d = fight.path_step(m.rd(m.psp + fight.ARENA, fight.W * fight.H), (cur.x, cur.y), f.squares())
		if not d: return finish() if moved else 'stuck'
		left = moves_left(bar)
		fight.keys(fight.KDIR[d], 'wait=0.5'); moved = True
		w2 = next((w for w in fight.combatants(m) if w.id == me.id), None)
		if w2 and (w2.x, w2.y) == (cur.x, cur.y):
			b2 = fight.screen()[1]
			if moves_left(b2) == 0 or (left is not None and left <= 1): return finish()	# out of moves, not a wall
			fight.BLOCKED.add((cur.x + d[0], cur.y + d[1]))
	return finish() if moved else 'stuck'


fight.step_to = step_to


# --- Player wish 2: one call a turn ---------------------------------------------------------------------------
def table(m):
	cs = fight.combatants(m)
	def side(p): return ' '.join('%s%s %d@%d,%d' % (w.name[:10].strip().replace(' ', '_'), '(TURNED)' if w.turned else '', w.hp, w.x, w.y) for w in cs if (w.side == fight.PARTY_SIDE) == p and w.size and w.hp > 0)
	down = ['%s %s' % (w.name, w.st()) for w in cs if w.side == fight.PARTY_SIDE and (w.hp <= 0 or w.status)]	# off the field too
	gone = sum(1 for w in cs if w.side != fight.PARTY_SIDE and (w.hp <= 0 or w.status))
	cl = clouds(m)	# Coach 57: our own clouds too (auto keeps out of them)
	return 'PARTY %s || FOES %s || foes down %d%s%s' % (side(True), side(False), gone, (' || DOWN ' + ', '.join(down)) if down else '',
		(' || CLOUD ' + ' '.join('%d,%d' % q for q in sorted(cl))) if cl else '')


KEEP = re.compile(r'HIT|DAMAGE|KILL|DIES|DYING|DOWN|DEAD|UNCONSCIOUS|MISS|FLEE|SLEEP|HELD|PARALY|STUN|POISON|DRAIN|'
	r'CHARM|AFFECT|FIRE|BURN|SAVE|turn:|HP |STOP|PRESS|CONTINUE|YES NO|LOST|WON', re.I)


def cmd_turn(m, a):
	"""The action (fight.py's do / aim / cast), its watch to a log, then the lines that matter and the table."""
	import io, contextlib
	run = os.path.join(u.LAB, 'runs', os.environ.get('LEAD_RUN', 'run')); os.makedirs(run, exist_ok=True)
	log = os.path.join(run, 'watch.log')
	if not a: print('usage: uafight.py turn KEY... | turn aim TARGET | turn cast SPELL [TARGET]'); return 2
	f = {'aim': fight.cmd_aim, 'cast': fight.cmd_cast, 'use': fight.cmd_use}.get(a[0], None)
	args = a[1:] if f else a
	buf = io.StringIO()
	with contextlib.redirect_stdout(buf):
		r = f(m, args) if f else fight.cmd_do(m, args)
	out = buf.getvalue()
	with open(log, 'a') as o: o.write('=== %s turn %s\n%s\n' % (time.strftime('%H:%M:%S'), ' '.join(a), out))
	for l in out.splitlines():
		if KEEP.search(l) or l.startswith(('cursor', 'pressed', 'fight.py')): print(l)
	print(table(m))
	print('(exit %s; the full watch in %s)' % (r, log))
	return r


# spells seen to run with no aim in UA (BLESS and PRAYER take the party, MIRROR IMAGE the caster: Coach 44, 53, 55)
NO_AIM = ('BLESS', 'PRAYER', 'MIRROR IMAGE')


def cast_needs_target(a):
	"""Player 634: `cast FIREBALL` with no TARGET cast it, and UA's delayed aim (its casting time) came back at a later
	segment with no one to answer: the turn was lost. TARGET is required now, except for NO_AIM spells; --no-target
	casts anyway (a spell with no aim not in the list). Returns the refusal, or None."""
	if not a: return None
	rest = [x for x in a[1:] if x != '--no-target']
	if '--no-target' in a: a[:] = [a[0]] + rest; return None
	if a[0].upper().replace('_', ' ') in NO_AIM or (rest and not rest[0].startswith('--')): return None
	return ('uafight.py cast %s: give its TARGET (cast %s 3, or a name): UA asks an aimed spell\'s target now or, '
		'delayed by its casting time, at a later segment, and with no TARGET that aim is lost; --no-target casts '
		'anyway (a spell that needs no aim: %s need none)' % (a[0], a[0], ', '.join(NO_AIM)))


# spells whose aim asks several targets (Player 637; Coach 56, coach_ua, the nest with two bugbears left): HOLD PERSON
# asks 3; after each TARGET the same aim comes back (SPELL:HOLD PERSON NEXT PREV MANUAL TARGET CENTER EXIT); TARGET on a
# foe already chosen asks again (the third never comes with two foes); an empty square gives no TARGET; one EXIT from
# that bar (not from MANUAL: that EXIT only leaves MANUAL) casts the spell on the targets chosen: 'BUGBEAR / IS
# UNAFFECTED' twice, then the next member's turn, the spell spent. A spell asking more targets not in this list: add it
MULTI = {'HOLD PERSON': 3}
_cmd_aim = fight.cmd_aim
OPT_VALUE = ('--key', '--max', '--log')


def asks_more(m, me):
	"""The bar asks a MULTI spell's next target, held for two grabs 0.5 s apart, still the caster's turn: its name."""
	for i in range(2):
		if i: time.sleep(0.5)
		bar = fight.screen()[1]; s = re.match(r'SPELL:(.*?) NEXT PREV', bar)
		if not (s and s.group(1).strip() in MULTI and 'TARGET' in bar): return None
	a = fight.actor(m)
	if me and a and a.id != me.id: return None
	return s.group(1).strip()


def cmd_aim(m, a):
	"""fight.py's aim with several TARGETs (Player 637): `aim '#9' '#8'`, `cast 'HOLD PERSON' '#9' '#8' '#10'`. Each
	TARGET in turn while the spell's aim asks more (MULTI); when the TARGETs run out and it still asks, one EXIT casts it
	on those chosen (--more: leave the aim open for another `aim`). One TARGET as before; --dry passes straight on."""
	pos = [x for i, x in enumerate(a) if not x.startswith('--') and (i == 0 or a[i - 1] not in OPT_VALUE)]
	opts = [x for x in a if x not in pos]
	bar = fight.screen()[1]
	if '--dry' in a or not pos or (len(pos) == 1 and not re.match(r'SPELL:(.*?) NEXT PREV', bar)):
		return _cmd_aim(m, a)
	me = fight.actor(m) if 'AIM USE' not in bar else None
	snap = {w.id: (w.hp, w.status, w.size) for w in fight.combatants(m)}
	quietopts = [x for x in opts if x not in ('--no-watch', '--more')] + ['--no-watch']
	chosen = []
	for t in pos:
		r = _cmd_aim(m, [t] + quietopts)
		if r: print('fight.py aim: %s refused (rc %d) after %d chosen%s' % (t, r, len(chosen),
			'; the aim is open: `aim` another, or `do e` to cast on those chosen' if chosen else '')); return r
		chosen.append(t); me = me or fight.ME
		sp = asks_more(m, me)
		if not sp: break
	else:
		sp = asks_more(m, me)
		if sp and '--more' in a:
			print('fight.py aim: %s asks another target (%d chosen of %d): `aim TARGET`, or `do e` to cast it on those' % (sp, len(chosen), MULTI[sp])); return 0
		if sp:
			fight.keys('e', 'wait=0.3')
			for i in range(12):	# the aim's bar stays a moment after EXIT: the watch would stop on it (seen)
				if not re.match(r'SPELL:(.*?) NEXT PREV', fight.screen()[1]): break
				time.sleep(0.25)
			print('fight.py aim: %s: %d chosen of %d, no more TARGETs given: EXIT, it goes off on those (UA: a foe already chosen '
				'asks again)' % (sp, len(chosen), MULTI[sp]))
	if '--no-watch' in a: return 0
	return fight.cmd_watch(m, [x for x in opts if x != '--more'], snap)


fight.cmd_aim = cmd_aim


def hold_warn(m, spell, targets):
	"""Coach 57: HOLD / CHARM PERSON on a target it can't take: a monster's race (6: only character types, the Rule
	Book; seen) or saves 0 (a design file's monster: every save made, seen). A warning: the cast goes on."""
	if not re.search(r'(HOLD|CHARM) PERSON', spell.upper()): return
	cs = {'#%d' % w.id: w for w in fight.combatants(m)}
	for t in targets:
		w = cs.get(t)
		if not w: continue
		race = m.rd(w.rec + 88, 1)[0]; sv = list(m.rd(w.rec + 96 + 35, 5))
		if race >= 6: print('WARNING %s %s: race a monster: %s does nothing to it (character types only)' % (t, w.name, spell.upper()))
		elif not any(sv): print('WARNING %s %s: saves 0 (a design file\'s monster): it makes the save every time (seen)' % (t, w.name))


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	if argv[0] == 'help': print(fight.__doc__); return 0
	if argv[0] in ('cast', 'turn') and argv[1:2] and (argv[0] == 'cast' or argv[1] == 'cast'):
		a = argv[1:] if argv[0] == 'cast' else argv[2:]
		why = cast_needs_target(a)
		if why: print(why); return 2
		argv = argv[:1 if argv[0] == 'cast' else 2] + a
	try:	# Coach 57: who HOLD / CHARM PERSON can't take
		if argv[0] == 'cast' or argv[:2] == ['turn', 'cast']:
			a = argv[1:] if argv[0] == 'cast' else argv[2:]
			if a: hold_warn(fight.Mem(), a[0], [x for x in a[1:] if x.startswith('#')])
		elif argv[0] == 'aim' or argv[:2] == ['turn', 'aim']:
			bar = fight.screen()[1]; s = re.search(r'SPELL:(.*?) (NEXT|TARGET|CENTER|$)', bar)
			if s: hold_warn(fight.Mem(), s.group(1), [x for x in argv if x.startswith('#')])
	except (Exception, SystemExit): pass
	if argv[0] == 'turn': gate_check(); return cmd_turn(fight.Mem(), argv[1:])
	if argv[0] == 'auto':	# an aim left open (a killed run, a dry aim: 'AIM: RANGE = 30 CENTER EXIT') blocks auto's first watch
		bar = fight.screen()[1]
		if 'CENTER' in bar and ('AIM' in bar or 'SPELL:' in bar or 'ITEM:' in bar): fight.back_to_menu()
	return fight.main(argv)


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
