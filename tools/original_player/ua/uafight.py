#!/usr/bin/env python3
"""uafight.py: the fight tool for Unlimited Adventures (Heirs to Skull Crag) (Coach 45): Dark Queen's fight.py with
UA's addresses and record layout. Every command of fight.py works as there (its help: `uafight.py help`):

  uafight.py list | map [--all] | status | aim TARGET | cast SPELL [TARGET] | use ITEM [TARGET] | adj | area
             | watch | do KEY... | auto [--quick] ... | mem
  uafight.py turn KEY... | turn aim TARGET | turn cast SPELL [TARGET]   (Player wish 2) one call a turn: the action,
             then only the damage and status lines and one line of both sides' HP and squares; the full watch
             goes to $UA_LAB/runs/<run>/watch.log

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
The status byte: name-2 (0 OKAY, 4 UNCONSCIOUS, 5 DYING, 6 DEAD: DQK's numbers; seen on four fallen foes).
No party gate yet for UA (fight.py's is Dark Queen's dqsheet): aim, cast, use and do act at once.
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
fight.gate_check = lambda: None


class Who(fight.Who):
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
_combatants = fight.combatants


def combatants(m):
	"""fight.py's list; at CONTINUE BATTLE? every record's side byte reads 1 (seen, Coach 45: the party, Sir Dutiocs and
	the dead foes alike), so when no one reads 0 the side comes from name-1 (1 on the monsters' records, 0 on the
	party's and the allies' in the Dutiocs fight)."""
	cs = _combatants(m)
	if cs and not any(w.side == fight.PARTY_SIDE and w.size and w.status == 0 for w in cs):	# (a downed member kept its 0)
		for w in cs: w.side = m.rd(w.rec + PRE - 1, 1)[0]
	return cs


fight.combatants = combatants


def party(m):
	"""The party: ids 1.. of the pointer table while side 0 (in a fight), else the RAM chain (camp)."""
	out = [w for w in fight.combatants(m) if w.side == fight.PARTY_SIDE]
	if out: return out
	import uasheet
	return [Who(m, i + 1, o) for i, (o, *_r) in enumerate(uasheet.ram_party(m))]


fight.party = party


def moves_left(bar):
	m = re.search(r'MOVE LEFT = *(\d+)', bar); return int(m.group(1)) if m else None


def step_to(m, me, foe, n=14):
	"""fight.py's step_to for UA: when the moves run out UA keeps the bar at MOVE/ATTACK, MOVE LEFT = 0 UNDO DONE and
	waits (seen, Coach 45; DQK ended the turn itself), and DONE goes back to the member's menu: so at 0 moves (or
	stuck) DONE, then GUARD / END, and 'spent'; a key that moved nobody at 0 moves is not a wall."""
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
	def side(p): return ' '.join('%s %d@%d,%d' % (w.name[:10].strip().replace(' ', '_'), w.hp, w.x, w.y) for w in cs if (w.side == fight.PARTY_SIDE) == p and w.size and w.hp > 0)
	down = ['%s %s' % (w.name, w.st()) for w in cs if w.side == fight.PARTY_SIDE and (w.hp <= 0 or w.status)]	# off the field too
	gone = sum(1 for w in cs if w.side != fight.PARTY_SIDE and (w.hp <= 0 or w.status))
	return 'PARTY %s || FOES %s || foes down %d%s' % (side(True), side(False), gone, (' || DOWN ' + ', '.join(down)) if down else '')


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


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	if argv[0] == 'help': print(fight.__doc__); return 0
	if argv[0] == 'turn': return cmd_turn(fight.Mem(), argv[1:])
	if argv[0] == 'auto':	# an aim left open (a killed run, a dry aim: 'AIM: RANGE = 30 CENTER EXIT') blocks auto's first watch
		bar = fight.screen()[1]
		if 'CENTER' in bar and ('AIM' in bar or 'SPELL:' in bar or 'ITEM:' in bar): fight.back_to_menu()
	return fight.main(argv)


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
