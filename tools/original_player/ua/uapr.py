#!/usr/bin/env python3
"""uapr.py: the Power Rating for Unlimited Adventures (Heirs to Skull Crag) (Coach 46, row 12): Dark Queen's
`dqrace.py pr` fed UA's party (uasheet: the save) and UA's monsters (uamon: MONST.GLB and the design's overrides).

  uapr.py SLOT [MONSTER[xN] ...] [--fight AREA EVENT] [dqrace pr's options: --area N --no-area --no-spells --front N
          --thac0 10|foes|own --level N --field TEXT]
  MONSTER: a uamon name (any part; '_' for a space) or number, xN for N of them; --fight AREA EVENT adds a set fight's
  groups (uamon.py fight AREA EVENT; its friendly groups, e.g. Sir Dutiocs, are named and left out). SLOT: a save letter or a .CSV path.
  With --fight no MONSTER is needed (`uapr.py H --fight 18 39`); every MONSTER given is added as a foe, and a part of a
  name needs 3 letters or more and must fit one monster (Player 642: a placeholder 'x' was taken for xelez-dar);
  uapr prints which monster each given name became.

What goes in (each side's rows are written to $UA_LAB/runs/<run>/pr/, party.json and one file a monster):
- the party: each member who is OKAY with HP above 0 (the others are listed and left out): HP now, AC, THAC0 (the
  record's), attacks a round (name+75 / 2), damage dice (the record's +293 / +295 / +297: STR and weapon in), the
  highest level, the spells in memory (cast ones not counted), in the front unless a magic-user only, the turning level.
- a monster: HP (the record's, at the save's difficulty: byte 0x26, x (N + 1) / 4 as DQK until seen otherwise), AC,
  THAC0, attacks (+75 / 2 of +77 d +79 + 81, and a second form at +76 / +78 / +80 / +82 when set), level, class levels
  and spells. A class-built monster (AC 10 and 1D2 in the file: Sir Dutiocs, the road guards) fights with its items:
  its row is flagged, rate it from its panel instead (uafight list).
Coach 47: the specials go in (uamon's effect ids, the Gold Box numbering dqrace already reads): poison (64, 86: the
save-or-die chance a hit), level drain (101, 102), breath (84 85 90 91 96), immunities and halving (weapons without a
plus / under +2 / +3, fire, cold, electricity: dqmon's IMMUNE / HALF), the undead level (sleep, hold, charm do
nothing). Flagged only, their damage not counted: a petrifying gaze or touch (58, 65). Counted since Coach 49 (seen in
lab fights): the hell hound's breath (223: 0.75 x its level a round), the ghoul's touch (224: a held non-elf is slain by
the next hit, counted as save-or-die). TURN UNDEAD (Coach 47): dqrace's turning on UA's own table (CKIT.EXE, the same 13 x 11
bytes as DQK.EXE's), a cleric at its level and a paladin at its level - 2 (the AD&D rule). Seen in a UA fight (Coach 48,
the snake nest with the snakes' undead byte set by a lab override): level 1, LADY ILLIS (turns as 4): all six IS TURNED
(RUNNING, off the field, 0 XP); level 10, CLARANA (5): NOTHING HAPPENS; TURN only in a fight with undead. SURPRISE
(Coach 48): a --fight's SURPRISED flag (1 the party: their free round, poison deaths counted; 2 the monsters) and its
turning penalty (Coach 51: counted, the table's column that much lower; Coach 52: the column, not the row, and
none below column 0, seen). The rating reads as dqrace's:
(PR party / PR fight)^2: 1 a coin flip, 2 comfortable, 4+ a slam dunk.
Settings: uacore.py (UA_ROOT, UA_LAB).
"""
import json, os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
for _d in ('../dqk', '.'):	# dqrace: git's dqk folder, or its copy installed beside the ua tools
	_p = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), _d))
	if os.path.exists(os.path.join(_p, 'dqrace.py')) and _p not in sys.path: sys.path.append(_p)
import uacore as u
import uasheet, uamon

PRE = uasheet.PRE


UA_SEVERE = {58: 'petrifying gaze', 65: 'petrifying touch', 224: 'paralysing touch (the held member slain by the next hit)',
	223: 'fire breath (its level a round)'}
UA_LETHAL = {58, 65, 223, 224}


def ua_offense(dqrace):
	"""dqrace.their_offense with UA's two seen specials counted (Coach 49): the hell hound's breath (223: every round at
	one member, its level in damage, half on a save: 0.75 x level) and the ghoul's touch (224: a hit on a non-elf holds
	unless the member saves, and the next hit slays: as save-or-die poison, the elves left out), both ignoring armour."""
	base = dqrace.their_offense

	def their_offense(ms, party):
		w = base(ms, party); ex = 0.0; up = [c for c in party if c.get('up', True)]
		avg = dqrace.avg_member(party); share = sum(not c.get('elf') for c in party) / max(1, len(party))
		fail = sum(min(1.0, max(0.0, (c['saves'][0] - 1) / 20)) for c in party if not c.get('elf')) / max(1, sum(not c.get('elf') for c in party))
		for m in ms:
			if m['left'] <= 0: continue
			ids = {f.get('id') for f in m.get('effects', [])}
			if 223 in ids: ex += 0.75 * m['hd']
			if 224 in ids: ex += sum(t['n'] * dqrace.p_hit(m['thac0'], 0) for t in m['attacks']) * share * fail * avg
		return w + ex * dqrace.no_armour(up, dqrace.blows_of(ms))
	dqrace.their_offense = their_offense


FIRE_DICE = {'Fireball': lambda lv: min(lv, 10), 'Delayed Blast Fireball': lambda lv: lv, 'Flame Strike': lambda lv: 6,
	'Meteor Swarm': lambda lv: 40}	# the dice of each fire spell dqrace counts (Meteor Swarm: 4 balls of 10d4)


def ua_fire_resist(dqrace):
	"""dqrace.spell_dmg with UA's efreeti fire resistance (219, Coach 53, seen): a fire spell does 1 less a die, never
	under its dice count, before the save halves it (two Fireballs in the lab nest, one roll for every target: 6d6 rolled
	20, the efreeti with 219 took 14 and 7 on a save, one with 219 cleared took 10 on a save; 5d6 rolled 8: 219 took 5,
	cleared 8). Counted as 0.75 x the dice less (the save at 50%), never under 0.75 x the dice."""
	base = dqrace.spell_dmg

	def spell_dmg(sp, lv, m):
		v = base(sp, lv, m)
		if v and v[0] and sp in FIRE_DICE and 219 in {f.get('id') for f in m.get('effects', [])}:
			n = FIRE_DICE[sp](lv); v = (max(0.75 * n, v[0] - 0.75 * n), v[1])
		return v
	dqrace.spell_dmg = spell_dmg


def turn_table():
	"""UA's turning table from CKIT.EXE (Coach 47): 13 undead levels x 11 cleric columns, signed (the d20 needed, under
	0 destroys, 99 never), found by its first row and checked by dqrace's shape test; the same bytes as DQK.EXE's."""
	e = uasheet.exe(); at = e.find(bytes([99, 10, 7, 4, 1, 1, 0, 0, 255, 255, 255]))
	if at < 0: return None
	t = [[x - 256 if x > 127 else x for x in e[at + 11 * i:at + 11 * i + 11]] for i in range(13)]
	return t if all(r[0] == 99 for r in t) and t[12][1] == 99 else None


def weapon_plus(c):
	"""The plus of the member's readied weapon (Player 629: --no-spells read 0.0 on rakshasas, our +1 swords taken as
	plain): the highest bonus [8] of a readied item whose type is a hand item (DISK1/ITEMS.DAT's 16-byte type rows,
	[0] the slot, 0 = the hand: the table dqsheet reads in DQK); 0 with none."""
	global _TYPES
	if _TYPES is None:
		try: _TYPES = open(os.path.join(u.ROOT, 'DISK1', 'ITEMS.DAT'), 'rb').read()
		except OSError: _TYPES = b''
	pl = [r[8] - 256 if r[8] > 127 else r[8] for r in c['items'] if r[10] and len(_TYPES) >= 16 * r[0] + 16 and _TYPES[16 * r[0]] == 0]
	return max(pl + [0])


_TYPES = None


def party_rows(d):
	sp = uasheet.spells(); out, left = [], []
	for c in uasheet.members(d):
		n = c['off'] + PRE
		if c['status'] != 0 or c['hp'] <= 0:
			left.append('%s (%s, HP %d)' % (c['name'], uasheet.status_s(c), c['hp'])); continue
		cl = list(c['lv'])
		cls = 'mage' if cl == ['magic-user'] else next((k for k in cl if k != 'magic-user'), 'fighter')
		b = c['dmg'][2]; b = b - 256 if b > 127 else b
		out.append(dict(name=c['name'], hp=c['hp'], ac=c['ac'], thac0=c['thac0'], attacks=d[n + 75] / 2 or 1,
			dice=[c['dmg'][0], c['dmg'][1], b], plus=weapon_plus(c), level=max(c['lv'].values() or [c['level']]), cls=cls,
			spells=[sp[x] for x in c['mem'] if x < 128 and x < len(sp)], saves=c['saves'], front=cls != 'mage',
			turn=max(c['lv'].get('cleric', 0), c['lv'].get('paladin', 0) - 2, 0), elf=d[n - 8] == 0))	# CKIT's races: Elf first
	return out, left


def monster_row(r, dat=False):
	f = uamon.fields(r); r = bytes(r) + b'\0' * 450; n = uamon.N
	def s8(x): return x - 256 if x > 127 else x
	at = [(r[n + 75] / 2, r[n + 77], r[n + 79], s8(r[n + 81])), (r[n + 76] / 2, r[n + 78], r[n + 80], s8(r[n + 82]))]
	built = f['ac'] == 10 and (f['dice'], f['sides']) == (1, 2)
	return dict(name=f['name'], hp=f['hp'], ac=f['ac'], thac0=f['thac0'], hd=f['level'], levels=list(f['lv'].values()),
		cls=(next(iter(f['lv'])) if f['lv'] else None), spells=f['spells'], undead=f['undead'], immune=f['immune'],
		half=f['half'], effects=f['effects'], xp=f['xp'], person=f['person'], dat=dat,
		saves=uamon.DAT_SAVES if dat and f['person'] else f['saves'], dat0=bool(dat and f['person']),
		# Coach 57: a design file's monster of a character race fights with saves 0; Coach 58: a race-6 one with its
		# class table's (seen: Khulzond 5 6 7 5 8), which the file holds
		attacks=[dict(n=a[0], dice='%dd%d%s' % (a[1], a[2], ('%+d' % a[3]) if a[3] else ''), avg=a[1] * (a[2] + 1) / 2 + a[3])
			for a in at if a[0] and a[1] and a[2]], class_built=built)


POISON_KILLS = (64, 86)	# a hit kills unless the target saves (dqmon's FX)


def surprise_lines(ev, party, groups):
	"""[line]: the set fight's SURPRISED flag (the event's; UAHELP: NEITHER / PARTY / MONSTER, the surprised side gets
	no turns in round 1) and its turning penalty. GROUPS: [(monster row, count)]. Seen (Coach 47-48, GEO008 e33, party
	surprised, distance 0): the snakes' free round killed two of seven by poison, then one of six, then none of six (Coach 48)."""
	import dqrace
	out = []; sp = ev.get('surprise', 0); dist = ev.get('distance', 0)
	if sp == 1:
		ac = sum(c['ac'] for c in party) / max(1, len(party))
		fail = sum(min(1.0, max(0.0, (c['saves'][0] - 1) / 20)) for c in party) / max(1, len(party))
		blows = hits = 0.0
		for m, n in groups:
			pois = bool({f.get('id') for f in m['effects']} & set(POISON_KILLS))
			for at in m['attacks']:
				p = n * at['n'] * dqrace.p_hit(m['thac0'], ac)
				blows += p * at['avg']
				if pois: hits += p
		hp = sum(c['hp'] for c in party)
		out.append('SURPRISE the party is surprised (the event\'s flag): their round 1 comes free, ours starts in round 2. '
			+ ('At distance 0 every foe can reach: about %.0f HP by blows (of %d)%s' % (blows, hp,
			('; %.1f poisonous hits: about %.1f members dead (the save vs poison fails %.0f%% of the time)' % (hits, hits * fail, 100 * fail)) if hits else '')
			if dist == 0 else 'At distance %d: their free round moves them up (missiles and spells reach)' % dist)
			+ '. Seen in the snake nest (GEO008 e33): 2 of 7, 1 of 6, 0 of 6, 0 of 5 dead before our first turn (Coach 48-49: 0.75 a time).')
	elif sp == 2:
		out.append('SURPRISE the monsters are surprised (the event\'s flag): our round 1 comes free (buffs, or blasts at distance %d)' % dist)
	if ev.get('turning_harder'):
		out.append('TURN   this fight makes undead harder to turn by %d (the event\'s; UAHELP: "above 20 is practically '
			'impossible"): counted above as the table\'s column %d lower (the PoD rebuild\'s rule; seen in UA, Coach 51: '
			'penalty 3 on undead 3, CLARANA (cleric 5, sure at 0) and LADY ILLIS: NOTHING HAPPENS twice; at 0 she turned '
			'5 of 6; Coach 52: the column, not the row: column 3 at penalty 3 on undead 1, 0 of 8 turned, where the row '
			'would give 40%%; at penalty 1, 4 of 7)' % (ev['turning_harder'], ev['turning_harder']))
	return out


def ua_hold(dqrace):
	"""UA's Hold Person (Coach 57, seen: uamon's PERSON_RACES): a person by the record's race (no name guess), and a
	design file's monster of a character race (saves 0 in a fight) fails no save: no control spell counted on it
	(Coach 58: only those; a race-6 one from a design file fights with its class table's saves)."""
	isp, fl = dqrace.is_person, dqrace.fails
	dqrace.is_person = lambda m: m['person'] if 'person' in m else isp(m)
	dqrace.fails = lambda m: 0.0 if m.get('dat0') else fl(m)


def main(a):
	if not a or a[0] in ('-h', '--help', 'help'): print(__doc__); return 0
	import dqrace
	# UA's lethal and disabling specials dqrace's lists lack (flagged in its threats; their damage not counted):
	for k, w in UA_SEVERE.items(): dqrace.SEVERE.setdefault(k, w)
	dqrace._TT[:] = [turn_table()]	# UA's own table (CKIT.EXE), not DQK.EXE's
	dqrace.LETHAL |= UA_LETHAL
	ua_offense(dqrace); ua_fire_resist(dqrace); ua_hold(dqrace)
	opts, pos, i = [], [], 0
	while i < len(a):
		x = a[i]
		if x == '--fight': pos.append(('fight', int(a[i + 1]), int(a[i + 2]))); i += 3; continue
		if x in ('--area', '--field', '--front', '--level', '--thac0'): opts += a[i:i + 2]; i += 2; continue
		if x.startswith('--'): opts.append(x); i += 1; continue
		pos.append(x); i += 1
	if not pos or not isinstance(pos[0], str): sys.exit('usage: uapr.py SLOT [MONSTER[xN] ...] [--fight AREA EVENT]')
	p = u.save_path(pos[0]); d = open(p, 'rb').read()
	run = os.path.join(u.LAB, 'runs', os.environ.get('LEAD_RUN', 'run'), 'pr'); os.makedirs(run, exist_ok=True)
	party, left = party_rows(d)
	if not party: sys.exit('uapr: no member able to fight in %s' % p)
	pj = os.path.join(run, 'party.json'); json.dump(party, open(pj, 'w'), indent=1)
	lib, over = uamon.library(); margs = []; built = []; allies = []

	rows = []; groups = []; evs = []; named = []

	def add(k, cnt):
		row = monster_row(lib[k], k in over); rows.append(row); groups.append((row, cnt)); f = os.path.join(run, 'mon%03d.json' % k); json.dump(row, open(f, 'w'), indent=1)
		margs.append('%sx%d' % (f, cnt))
		if row['class_built']: built.append(row['name'])
	for x in pos[1:]:
		if isinstance(x, tuple):
			import uabook
			ev = uabook.area(x[1])['events'][x[2]]; evs.append(ev)
			for j in range(1, 7):
				c, mk = ev.get('count_%d' % j), ev.get('monster_%d' % j)
				if c and mk in lib and ev.get('friendly_%d' % j): allies.append('%d %s' % (c, uamon.fields(lib[mk])['name']))
				elif c and mk in lib: add(mk, c)
			continue
		nm, cnt = (x.rsplit('x', 1) if 'x' in x and x.rsplit('x', 1)[1].isdigit() else (x, '1'))
		k = uamon.find(lib, nm.replace('_', ' ')); add(k, int(cnt))
		named.append('%r -> %d %s x%s' % (nm, k, uamon.fields(lib[k])['name'], cnt))
	if not margs: sys.exit('uapr: no monsters given (a --fight event with no foes? see uabook.py event AREA EVENT: the fight may be its chain\'s next event)')
	if '--level' not in opts:
		lv = d[0x26]; opts += ['--level', str(lv if 1 <= lv <= 5 else 3)]
	print('uapr: %s (GEO%03d) %d members%s' % (os.path.basename(p), d[u.SAVE_AREA], len(party),
		('; left out: ' + ', '.join(left)) if left else ''))
	if named: print('uapr: foes given by name (added to any --fight): ' + ', '.join(named))
	if allies: print('uapr: on the party\'s side (the event\'s friendly groups; not counted for us): ' + ', '.join(allies))
	if built: print('uapr: class-built (rated from the file\'s AC 10 / 1D2: low): ' + ', '.join(sorted(set(built))))
	print('uapr: TURN UNDEAD from CKIT.EXE\'s table (%s); stone (gaze, touch) flagged only' % (
		'read' if dqrace._TT[0] else 'NOT FOUND: no turning counted'))
	pen = max([ev.get('turning_harder', 0) for ev in evs] or [0])
	if pen:	# the event's turning penalty (Coach 51, seen to matter): the table's column that much lower, 0 at
		# the floor (never turns): Coach 52 told column from row in the game
		col0 = dqrace.turn_col; dqrace.turn_col = lambda lv: max(0, col0(lv) - pen) if col0(lv) else 0
	rc = dqrace.cmd_pr([pj] + margs + opts)
	if any(m['undead'] for m in rows):
		print('TURN   seen in UA (Coach 48): the menu offers TURN only in a fight with undead (read from the monsters\' files at '
			'the fight\'s start); after one try it leaves the member\'s menu (one undead kind: one try, as the count above); a turned foe runs off the field and gives no XP')
	for ev in evs:
		for line in surprise_lines(ev, party, groups): print(line)
	holders = any(x in ('Hold Person', 'Charm Person') for c in party for x in c['spells'])
	for m in rows:
		le, di = dqrace.threats(m, 'lethal'), dqrace.threats(m, 'disable')
		im = ', '.join(m['immune'] + ['half from ' + h for h in m['half']])
		ids = {e.get('id') for e in m['effects']}
		if le or di or im or m['undead']:
			print('THREATS %s: lethal: %s; disabling: %s%s%s' % (m['name'], ', '.join(le) or '-', ', '.join(di) or '-',
				('; immune: ' + im) if im else '', ('; undead %d (sleep, hold, charm do nothing)' % m['undead']) if m['undead'] else ''))
		if 216 in ids: print('THREATS %s: rises again at full HP 4-13 rounds after a weapon downs it, dying or dead (seen, effect 216)%s: '
			'the fight ends only when every foe is down at once' % (m['name'], '; downed by fire it stays down (217, seen: Fireball)'
			if 217 in ids else ''))
		if 224 in ids: print('THREATS %s: a hit holds a human or half-elf who fails a save (PARALYZED, 10 rounds) and the next hit slays '
			'the held member (seen: 4 of 5 held and slain; elves no roll): kill them at range, Hold / Sleep do nothing (undead)' % m['name'])
		if 223 in ids: print('THREATS %s: breathes fire every round at one member, %d damage (its level), half on a save (seen): counted' % (m['name'], m['hd']))
		if 219 in ids: print('THREATS %s: resists fire: 1 less a die of a fire spell, never under the dice (seen, effect 219): '
			'a Fireball does about 70%%; counted' % m['name'])
		if m.get('dat0') or (not m.get('person', True) and holders):
			print('THREATS %s: %s' % (m['name'], 'a design file\'s monster of a character race (MONSTnnn.DAT): it fights with saves 0: '
				'Hold Person UNAFFECTED 9 of 9 (seen; saves 25 IS HELD); no Hold, Sleep or Stinking Cloud counted (Sleep and the cloud not '
				'seen); a Fireball still hurts it in full at times (saves 0 seen: full damage 2 of 3)' if m.get('dat0') else
				'race: a monster, not a character type: Hold Person and Charm Person do nothing (Rule Book; seen: race 6 UNAFFECTED with saves 25)'))
		if 220 in ids: print('THREATS %s: hugs after its claws hit (2D6, its second attack form, counted)' % m['name'])
	return rc


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
