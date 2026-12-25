#!/usr/bin/env python3
"""dqrace.py: the damage race (Rematch 12; the Lead's directive of 2026-12-23 15:46): will this party win this fight?

  dqrace.py PARTY MONSTER[xN] ... [--area N] [--no-area] [--no-spells]
  MONSTER: a name (dqmon find), a record number (dqmon's), idGID (the ECL's LOAD_MON id: id88x2 = 2 enchanted
  kapaks; dqmon.by_id) or a JSON row file.
  dqrace.py pr PARTY MONSTER[xN] ... [same options] [--field TEXT] [--front N] [--thac0 10|foes|own]   the Power Rating (Jeremy 2026-12-23 17:26)
  pr counts the clerics' TURN UNDEAD (the game's table in DQK.EXE) and rates the fight on what it leaves; --front N:
  only the N hardest-hitting foes reach us at once; a level drain costs 15 HP a level a hit (Rematch 15).
  --level N: the game's difficulty (camp ALTER LEVEL: 1 Novice .. 5 Champion; default the save's byte 0x26, else 3):
  each foe's HP is the record's x (N + 1) / 4, rounded down, never under 1 (Rematch 16: seen in play, the L10 iron
  golems' 80 HP read 40 at Novice, 80 at Veteran, 120 at Champion; every lab save and Jeremy's are Veteran: x1).

The PR: sqrt(Offense x Durability) for each side. Offense = expected damage a round against AC 0 (weapons), plus the
memorized spells over a 5-round fight (blasts on the biggest group they hurt, up to --area; Sleep, Hold, Stinking
Cloud, Snake Charm as the HP of the foes they take out; what ignores armour counts at its AC 0 equal); theirs adds breath (a dragon's HP on up to 3), a caster's
blasts, save-or-die poison and a beholder's rays. Durability = HP (and the clerics' cures) over the chance the other
side's blows hit each one: a THAC0 10 blow (the default, the calibrated bar), or with --thac0 own their own THAC0s
(weighted by each attacker's damage; --thac0 foes: the foes' blows only). Rematch 17: own THAC0s unsort the bar (L9); Rematch 19: durability counted the attackers' THAC0 twice, fixed: 10, foes and own all sort it. (PR party / PR fight)^2: 1 a coin flip, 2 comfortable, 4+ a slam dunk. Then the opening (our
best round 1 and theirs), and below 2 the ways to raise it (the sheet, buffs, spell choice) before tactics or a skip.

--no-area: no blast can be placed (foes mixed among ours: the web, the camp horde); --no-spells: weapons only.

PARTY: a DQK save (SAVGAM?.QSV: dqsheet.py reads its members) or a party JSON (a list of members: name, hp, ac,
thac0, attacks (a round), dice [n, sides, plus], plus (the weapon's plus, for 'weapons without a plus' immunities),
level, cls, spells (memorized names), front (true: in melee)). MONSTER: a DQK name or record id (dqmon.py's row),
or a JSON file holding one row or a list of rows (other games: Gateway's from its sheets), xN for N of them.

What it counts (expected values, a round at a time; no dice rolled):
- **ours:** each member's weapon: attacks x P(hit) x the average of the dice now (the record's own: STR and plus
  included), P(hit) = (21 - THAC0 + AC) / 20 held to 5%..95%; 0 if the target is immune to the weapon (no plus /
  under +2 / under +3), half where it halves. Each caster casts one memorized damage spell a round, the best left:
  Magic Missile (one missile a two levels, 3.5 each, never misses, on the focus), Fireball / Lightning Bolt
  (level d6 to 10, half on a save: 50% assumed; on up to --area targets of one group, default 3), Ice Storm
  (3d10), Cone of Cold (level d4 + level), Delayed Blast Fireball (level d6 + level), Flame Strike (6d8, save half),
  Meteor Swarm (4 x 10d4 on the area); none on a target immune to its kind (fire, cold, electricity, spells, most
  magic). Control spells (Hold, Charm, Sleep, Snake Charm, Stinking Cloud, Slow, Fear) are listed, not counted.
- **theirs** (v2, Rematch 13): each living foe hits one member: our living front, the lowest AC first, until
  REACH (8, the squares round a member) stand on him, then the next; the back once the front is down; damage is
  attacks x P(hit) against that member's AC x the average damage. Spell casters and the record's specials are
  flagged (not counted: breath, gaze, drain, poison, rays, a caster's spells).
- **losses:** a member at 0 or under is down for the fight. **Cures are a cleric's round** from that cleric's own
  memorized cures, at range 1 (a front cleric reaches the front, not the mages at the back): before our blows, a
  cleric cures the member it reaches who would go down to what stands on him (the smallest cure that keeps him up,
  else the biggest). Save-or-die poison counts each hit against the member hit, by his own poison save; a beholder
  takes out half a member a round (an assumption from L9 try 1; rays aren't melee: the strongest front member).
  A member down stops fighting.
- **the focus:** melee and Magic Missiles go on the monster we kill fastest (HP over our damage to it); blasts on
  the group with the most living members they can hurt.
Verdict (with the round the first member goes down): **should lose** if their side outlasts ours, two or more members go down, or our damage can't hurt one
of them; **should win** if they all die with nobody down, no other lethal special (death, stone, rays,
drain, breath, a caster's blasts: flagged, not counted) outlives the first round, and a disabling one (hold,
swallow, fear, confusion, charm) only if the race lasts a third of the rounds they'd need to kill us or less;
**risky** otherwise. The table is round by round. Exit 0.
"""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

LETHAL = {64, 86, 117, 84, 85, 90, 91, 96, 180, 195, 202, 204, 101, 102}
LETHAL_SPELLS = ('Meteor Swarm', 'Delayed Blast Fireball', 'Disintegrate', 'Death Spell', 'Power Word Kill',
	'Destruction', 'Slay Living', 'Harm', 'Fireball', 'Lightning Bolt', 'Cone of Cold', 'Ice Storm', 'Flame Strike',
	'Blade Barrier', 'Feeblemind')
SEVERE = {64: 'poison (save or die)', 86: 'poison (save at -2 or die)', 70: 'confusion gaze', 84: 'fire breath',
	85: 'frost breath', 90: 'gas breath', 91: 'lightning breath', 96: 'acid breath', 101: 'drains a level',
	102: 'drains two levels', 117: 'eye rays (death, disintegrate, stone)', 88: 'paralysing touch',
	137: 'paralysing touch?', 199: 'paralysing poison?', 211: 'paralysing sting?', 195: 'petrifying breath?',
	180: 'breath?', 202: 'breath?', 204: 'breath?', 100: 'dragon fear', 173: 'engulfs a member?'}
BIG_SPELLS = ('Meteor Swarm', 'Delayed Blast Fireball', 'Disintegrate', 'Death Spell', 'Power Word Kill', 'Destruction',
	'Slay Living', 'Harm', 'Fireball', 'Lightning Bolt', 'Cone of Cold', 'Ice Storm', 'Flame Strike', 'Blade Barrier',
	'Hold Monsters', 'Hold Person', "Otto's Irr. Dance", 'Confusion', 'Feeblemind', 'Mass Charm', 'Charm Monsters',
	'Power Word Stun', 'Power Word Blind', 'Fear', 'Slow', 'Monster Summoning')
CONTROL = ('Hold Person', 'Hold Monsters', 'Charm Person', 'Charm Monsters', 'Mass Charm', 'Sleep', 'Snake Charm',
	'Stinking Cloud', 'Slow', 'Fear', 'Confusion', "Otto's Irr. Dance", 'Silence, 15\' Radius', 'Entangle', 'Web')
CURES = {'Cure Light Wounds': 4.5, 'Cure Serious Wounds': 10.5, 'Cure Critical Wounds': 16.5, 'Heal': 50.0}


def p_hit(thac0, ac): return min(0.95, max(0.05, (21 - thac0 + ac) / 20))


def spell_dmg(sp, lv, m):
	"""(expected damage to one target, area?) of a damage spell at caster level lv on monster m; None = not damage."""
	imm = ' '.join(m.get('immune', []))
	if 'spells' in imm or 'most magic' in imm:
		return (0, False) if sp in ('Magic Missile', 'Fireball', 'Lightning Bolt', 'Ice Storm', 'Cone of Cold',
			'Delayed Blast Fireball', 'Flame Strike', 'Meteor Swarm') else None
	if sp == 'Magic Missile': return (3.5 * ((lv + 1) // 2), False)
	if sp in ('Fireball', 'Lightning Bolt'):
		if (sp == 'Fireball' and 'fire' in imm) or (sp == 'Lightning Bolt' and 'electricity' in imm): return (0, True)
		return (0.75 * 3.5 * min(lv, 10), True)
	if sp == 'Ice Storm': return (0 if 'cold' in imm else 16.5, True)
	if sp == 'Cone of Cold': return (0 if 'cold' in imm else 0.75 * (2.5 * lv + lv), True)
	if sp == 'Delayed Blast Fireball': return (0 if 'fire' in imm else 0.75 * (3.5 * lv + lv), True)
	if sp == 'Flame Strike': return (0 if 'fire' in imm else 0.75 * 27, False)
	if sp == 'Meteor Swarm': return (0 if 'fire' in imm else 0.75 * 4 * 25, True)
	return None


def weapon_dmg(c, m):
	"""Expected melee damage a round of member c on monster m."""
	if not c.get('front', True) or not c.get('dice'):
		return 0.0
	imm = ' '.join(m.get('immune', [])); half = ' '.join(m.get('half', []))
	pl = c.get('plus', 0)
	if ('weapons without a plus' in imm and pl < 1) or ('under +2' in imm and pl < 2) or ('under +3' in imm and pl < 3):
		return 0.0
	n, s, b = c['dice']
	d = c.get('attacks', 1) * p_hit(c['thac0'], m['ac']) * (n * (s + 1) / 2 + b)
	if half and ('weapons' in half and ('under +3' not in half or pl < 3)):
		d /= 2
	return d


def party_from_save(path):
	import dqitem, dqsheet
	d = open(path, 'rb').read(); out = []
	for mm in dqitem.members(d):
		c = dqsheet.read(d, mm); r = d[mm[0]:mm[3]]
		wp = [x for x in c['items'] if x[10] and dqsheet.slot(x) == 0 and dqsheet.row(x)[12] == 0]
		out.append(dict(name=c['name'], hp=c['hp'], ac=c['ac'], thac0=c['thac0'], attacks=r[179] / 2,
			dice=[r[402], r[404], r[406] - 256 if r[406] > 127 else r[406]], plus=max([dqsheet.plus(x) for x in wp] + [0]),
			level=max(c['lv'].values()), cls=c['cls'], spells=[dqitem.spell(x) for x in c['mem']],
			saves=c['saves'], front=c['cls'] not in ('mage',), weapon=dqitem.full_name(wp[0]) if wp else '',
			turn=max(c['lv'].get('cleric', 0), c['lv'].get('paladin?', 0) - 2)))
	return out


LEVELS = {1: 'Novice', 2: 'Squire', 3: 'Veteran', 4: 'Adept', 5: 'Champion'}
LEVEL = [3]   # the game's difficulty level for monsters(): set by set_level()


def set_level(a, src):
	"""The difficulty level: --level N, else a DQK save's byte 0x26 (1-5; seen: ALTER LEVEL changes only it), else 3."""
	if '--level' in a:
		LEVEL[0] = int(a[a.index('--level') + 1])
	elif not src.endswith('.json'):
		b = open(src, 'rb').read()[0x26]; LEVEL[0] = b if b in LEVELS else 3
	return LEVEL[0]


def level_hp(hp, level=None):
	"""A foe's HP at the difficulty level: hp x (level + 1) // 4, never under 1 (levels 1-5; otherwise as the record)."""
	d = LEVEL[0] if level is None else level
	return max(1, hp * (d + 1) // 4) if 1 <= d <= 5 else hp


def monsters(args):
	import dqmon
	out = []
	for a in args:
		nm, n = (a.rsplit('x', 1) + ['1'])[:2] if 'x' in a and a.rsplit('x', 1)[1].isdigit() else (a, '1')
		if os.path.exists(nm):
			rows = json.load(open(nm)); rows = rows if isinstance(rows, list) else [rows]
		else:
			ks = [int(nm)] if nm.isdigit() else [dqmon.by_id(nm[2:])] if re.match(r'id\d+$', nm) else \
				dqmon.find(nm.replace('_', ' '))
			ks = [k for k in ks if k is not None]
			if not ks: raise SystemExit('no monster %r' % nm)
			rows = [dqmon.row(ks[0])]
		for w in rows:
			w = dict(w); w['hp'] = level_hp(w['hp'])
			for i in range(int(n)):
				m = dict(w); m['left'] = float(m['hp']); m['tag'] = '%s %d' % (m['name'], i + 1); out.append(m)
	return out


def their_round(ms, party):
	front = [c for c in party if c.get('front', True) and c.get('up', True)] or [c for c in party if c.get('up', True)]
	ac = sum(c['ac'] for c in front) / max(1, len(front))
	return sum(a['n'] * p_hit(m['thac0'], ac) * a['avg'] for m in ms if m['left'] > 0 for a in m['attacks'])


def threats(m, kind=None):
	"""The flagged specials: kind 'lethal' (a member lost without HP: death, stone, rays, drain; or big damage not
	counted: breath, a caster's blasts), 'disable' (held, swallowed, feared, confused, charmed), None both."""
	t = []
	for f in m.get('effects', []):
		if f.get('id') in SEVERE and kind in (None, 'lethal' if f['id'] in LETHAL else 'disable'):
			t.append(f.get('what') if f.get('tag') == 'seen' else SEVERE[f['id']])
	for s in sorted(set(m.get('spells', []))):
		if s in BIG_SPELLS and kind in (None, 'lethal' if s in LETHAL_SPELLS else 'disable'):
			t.append(s)
	return t


RAYS_LOST = 1.0   # members a beholder in reach takes out a round (Rematch 18, counted: the films L9 try 2 (p509/rnd_log509.txt:
                  # 3 killed and BOO fled in 4 beholder turns), L9 try 3 (SIR killed, its first turn), L7 try 2 round 1
                  # (p504/war2_log.txt: SIR stoned, SIR and MOONSHINE fled, 3 turns); the PoD rebuild's eye rays: up to four
                  # a round by range, disintegrate / flesh to stone / death each save-or-die, then Fear, Slow, Sleep)


REACH = 8   # foes that can stand next to one member (the eight squares round it); the rest go on the next target


def targets(party):
	"""Their targets in order: our living front, the lowest AC first (the nearest front member: the best armoured
	stand in front), then the back once the front is down."""
	up = [c for c in party if c['up']]
	front = [c for c in up if c.get('front', True)]
	return sorted(front or up, key=lambda c: (c['ac'], party.index(c)))


def assign(ms, party):
	"""Each living foe on one member: the first target until REACH foes stand round it, then the next."""
	ts = targets(party); out = {}
	for i, m in enumerate([m for m in ms if m['left'] > 0]):
		if ts: out.setdefault(ts[min(i // REACH, len(ts) - 1)]['name'], []).append(m)
	return out


def incoming(foes, c):
	return sum(a['n'] * p_hit(m['thac0'], c['ac']) * a['avg'] for m in foes for a in m['attacks'])


TURN_AT = 0x6948A      # DQK.EXE: the turning table, 13 undead levels x 11 columns, signed (Rematch 15)


_TT = []
def turn_table():
	"""The game's turning table read from DQK.EXE (row: the foe's undead level 1-13, the record's byte 92; column: the
	cleric's level, 9 for 9-13, 10 for 14 up; a value: the d20 needed, under 0 destroys, 99 never). Found by its bytes,
	which are those of the Pools of Darkness reconstruction's table (Talonius; read for the rule, not copied: this reads
	the game's own copy). None when the bytes there aren't a table (another version of the game)."""
	if not _TT:
		try:
			d = open(os.path.join(os.environ.get('DQ_ROOT', os.path.expanduser('~/gbr/player_lab/dqroot')), 'DQK.EXE'),
				'rb').read()[TURN_AT:TURN_AT + 143]
			t = [[x - 256 if x > 127 else x for x in d[11 * i:11 * i + 11]] for i in range(13)]
			_TT.append(t if len(d) == 143 and all(r[0] == 99 for r in t) and t[12][1] == 99 else None)
		except OSError:
			_TT.append(None)
	return _TT[0]


def turn_col(lv):
	"""The table column for a cleric of level lv (the area's turning penalty, a zone byte in the PoD rebuild, taken as
	0: DQK's not read)."""
	return 0 if lv <= 0 else lv if lv <= 8 else 9 if lv < 14 else 10


def turn_try(col, ms):
	"""{index in ms: the chance one TURN removes it} for a cleric of table column col, by the routine (one d20 for the
	try; the highest undead level first, the next lower after a failure; the first target sets the count: 1d12, or
	1d6+6 when it destroys; a try that destroys goes on to six at least). Exact over the dice."""
	tt = turn_table()
	cand = [(i, m) for i, m in enumerate(ms) if m['left'] > 0 and 0 < m.get('undead', 0) <= 13]
	if not tt or not col or not cand:
		return {}
	hits = {}
	for r in range(1, 21):
		for j in range(12):
			cap, left, least, gone = 13, None, 6, set()
			while True:
				t = [(m['undead'], -i, i) for i, m in cand if i not in gone and m['undead'] <= cap]
				if not t:
					break
				lv, _, i = max(t); cap = lv
				need = tt[lv - 1][col]
				if left is None:
					left = (j % 6 + 7) if need < 0 else j + 1
				if left <= 0:
					break
				if r >= abs(need):
					gone.add(i); hits[i] = hits.get(i, 0) + 1
					least = max(0, least - 1); left -= 1
					if left == 0 and least > 0 and need < 0:
						left += 1
				else:
					cap -= 1
	return {i: n / 240.0 for i, n in hits.items()}


def turned_by_name(ms, party):
	"""[(name, its foes, the same after the TURNs)] for the turnable kinds."""
	_, after = turn_total(party, ms)
	out = []
	for n in sorted({m['name'] for m in ms if m.get('undead', 0) > 0}):
		ix = [i for i, m in enumerate(ms) if m['name'] == n]
		out.append((n, [ms[i] for i in ix], [after[i] for i in ix]))
	return out


def turn_tries(ms):
	"""Tries a cleric has in the fight: one per undead kind loaded (the PoD rebuild's LOAD_MON adds one to the limit
	for each undead record it loads; kinds stand in for loads)."""
	return len({m['name'] for m in ms if m.get('undead', 0) > 0})


def turn_value(c, ms):
	"""(expected HP of the foes one TURN removes, {index: chance})."""
	p = turn_try(turn_col(c.get('turn', 0)), ms)
	return sum(ms[i]['left'] * q for i, q in p.items()), p


def race(party, ms, area=3, spells=True, rounds=30):
	"""Round by round (v2, Rematch 13): we act first. Each cleric with a cure left first looks at the members it can
	reach (range 1: the front clerics reach the front, a back cleric the back) and cures the one who would go down
	to what is set on him next round (the smallest cure that keeps him up, else the biggest), which is that cleric's
	round. Then blasts, Magic Missiles and melee on the focus. Their round: each living foe hits one member (the
	lowest-AC front member until REACH foes are on him, then the next); a member at 0 or under is down (no cure
	brings him back in the fight). Save-or-die poison by the hits on each member and his own poison save; a
	beholder's rays take RAYS_LOST of its target a round."""
	for c in party:
		c['now'] = float(c['hp']); c['up'] = True; c['_lost'] = 0.0
	casts = {c['name']: sorted([s for s in c.get('spells', [])], key=lambda s: -(spell_dmg(s, c['level'], ms[0]) or (0, 0))[0])
		for c in party} if spells else {c['name']: [] for c in party}
	heal = sum(CURES.get(s, 0) for c in party for s in c.get('spells', [])) if spells else 0
	hp0 = sum(c['hp'] for c in party); taken = 0.0; table = []; rays = 0.0
	tries = {c['name']: turn_tries(ms) for c in party if c.get('turn', 0) > 0}
	for rd in range(1, rounds + 1):
		up = [c for c in party if c['up']]
		alive = [m for m in ms if m['left'] > 0]
		if not alive or not up: break
		notes = []
		acting = list(up)
		# cures: a cleric's round
		on = assign(ms, party)
		for cl in up:
			cures = sorted([s for s in casts[cl['name']] if s in CURES], key=lambda s: CURES[s])
			if not cures: continue
			reach = [c for c in up if c.get('front', True) == cl.get('front', True)]
			need = [(c, incoming(on.get(c['name'], []), c)) for c in reach]
			need = [(c, d) for c, d in need if d > 0 and c['now'] <= d and c['now'] < c['hp']]
			if not need: continue
			c, d = min(need, key=lambda x: x[0]['now'] - x[1])
			sp = next((s for s in cures if c['now'] + CURES[s] > d), cures[-1])
			c['now'] = min(c['hp'], c['now'] + CURES[sp]); casts[cl['name']].remove(sp)
			cl['_cast'] = True; notes.append('%s %s on %s' % (cl['name'].split()[0], 'CLW CSW CCW Heal'.split()[
				['Cure Light Wounds', 'Cure Serious Wounds', 'Cure Critical Wounds', 'Heal'].index(sp)], c['name'].split()[0]))
		for c in acting:
			if c.get('_cast') or not spells or tries.get(c['name'], 0) <= 0: continue
			v, p = turn_value(c, ms)
			if v <= 0: continue
			n = int(sum(p.values()) + 0.5)
			out_ = [i for i, q in sorted(p.items(), key=lambda t: -t[1])][:n]
			for i in out_: ms[i]['left'] = 0
			tries[c['name']] -= 1; c['_cast'] = True
			notes.append('%s TURN x%d' % (c['name'].split()[0], len(out_)))
		alive = [m for m in ms if m['left'] > 0]
		for c in acting:
			if c.get('_cast'): continue
			for sp in list(casts[c['name']]):
				if sp in CURES: continue
				groups = {}
				for m in alive:
					v = spell_dmg(sp, c['level'], m)
					if v and v[1] and not area: v = None
					if v and v[1] and v[0] > 0: groups.setdefault(m['name'], []).append((m, v[0]))
				if groups:
					g = max(groups.values(), key=lambda x: len(x))
					for m, v in g[:area]: m['left'] -= v
					casts[c['name']].remove(sp); notes.append('%s %s x%d' % (c['name'].split()[0], sp, min(area, len(g))))
					c['_cast'] = True
					break
		alive = [m for m in ms if m['left'] > 0]

		def ours(m):
			return sum(weapon_dmg(c, m) for c in acting if not c.get('_cast')) + \
				sum((spell_dmg('Magic Missile', c['level'], m) or (0,))[0] for c in acting
					if not c.get('_cast') and 'Magic Missile' in casts[c['name']])
		if alive:
			focus = min(alive, key=lambda m: m['left'] / max(0.01, ours(m)))
			for c in acting:
				if c.get('_cast'): continue
				if 'Magic Missile' in casts[c['name']] and (spell_dmg('Magic Missile', c['level'], focus) or (0,))[0] > 0:
					focus['left'] -= spell_dmg('Magic Missile', c['level'], focus)[0]; casts[c['name']].remove('Magic Missile')
					notes.append('%s MM' % c['name'].split()[0])
				else:
					focus['left'] -= weapon_dmg(c, focus)
				if focus['left'] <= 0:
					nxt = [m for m in ms if m['left'] > 0]
					if not nxt: break
					focus = min(nxt, key=lambda m: m['left'] / max(0.01, ours(m)))
		for c in party: c.pop('_cast', None)
		# their round: foe by foe, each on its member; a member down hands the next foes to the next target
		for i, m in enumerate([m for m in ms if m['left'] > 0]):
			ts = targets(party)
			if not ts: break
			c = ts[min(i // REACH, len(ts) - 1)]
			d = incoming([m], c); c['now'] -= d; taken += d
			pois = {64: 0, 86: -2}
			for f in m.get('effects', []):
				if f.get('id') in pois:
					sv = (c.get('saves') or [21])[0] - pois[f['id']]
					c['_lost'] += sum(t['n'] * p_hit(m['thac0'], c['ac']) for t in m['attacks']) * min(0.95, max(0.05, (sv - 1) / 20))
				if f.get('id') == 117:
					rays += RAYS_LOST   # rays are not melee: v1's rule kept (the party's pool, the strongest front member)
			while rays >= 1 and [x for x in party if x['up']]:
				rays -= 1
				v = max([x for x in party if x['up']], key=lambda x: (x.get('front', True), x['now']))
				v['up'] = False; v['now'] = 0; notes.append('%s LOST' % v['name'].split()[0])
			if c['_lost'] >= 1:
				c['up'] = False; c['now'] = 0; notes.append('%s LOST' % c['name'].split()[0])
			elif c['now'] <= 0:
				c['up'] = False; notes.append('%s DOWN' % c['name'].split()[0])
		table.append((rd, notes, [dict(tag=m['tag'], left=m['left']) for m in ms], taken,
			sum(1 for c in party if not c['up'])))
	return table, hp0, heal


def verdict(party, ms0, table, hp0, heal):
	ms = table[-1][2] if table else ms0
	won = all(m['left'] <= 0 for m in ms)
	down = table[-1][4] if table else 0
	cant = [m['name'] for m in ms0 if all(weapon_dmg(c, m) == 0 for c in party) and
		all((spell_dmg(s, c['level'], m) or (0,))[0] == 0 for c in party for s in c.get('spells', []))]
	sev = sorted({t for m in ms0 for t in threats(m)})
	if cant or not won or down >= 2:
		return 'should lose', cant, sev
	lethal = [m for m in ms0 if threats(m, 'lethal') and not any(f.get('id') in (64, 86, 117) for f in m.get('effects', []))]
	disable = [m for m in ms0 if threats(m, 'disable')]
	t_us = (hp0 + heal) / max(0.01, their_round(ms0, party))
	if down == 0 and (not lethal or len(table) <= 1) and (not disable or len(table) <= t_us / 3):
		return 'should win', cant, sev
	return 'risky', cant, sev


# --- the Power Rating (Jeremy 2026-12-23 17:26: "a flag in the sand; we will tweak it") ------------------------------
PR_ROUNDS = 5          # spells count over a 5-round fight
SLEEP_HD = 10          # Sleep's 4d4 hit dice of foes (Strategist 10; DQK's own not read)
DRAIN_HP = 15          # a level drained, priced in HP (gear.py's DRAIN_COST; Strategist 10)
THAC0 = ['10']         # --thac0 10 | foes | own: the blows durability is priced at (blows_of(); default 10, the
                       # calibrated bar; own: both sides at their own THAC0s; foes: theirs only. Rematch 17)
FRONT = [None]         # --front N: only the N hardest-hitting foes reach us at once (the battlefield)
HOLD_PICKS = {'Hold Monsters': 4, 'Hold Person': 3}   # DQK's Hold Monsters aims four picks (seen, Player 506)
SAVE_FAIL = 0.5        # a foe's save against a control spell when the record gives none (assumed)
STONE_FAIL = 0.35      # a member's failed save against a gorgon's petrifying breath, once a fight (assumed: not seen in the films
                       # of L7 try 2 and L9 tries 2-3; L9 try 1's two stoned may be the beholder's ray. Rematch 18)


def p10(ac): return p_hit(10, ac)


PERSON = ('HUMAN', 'THIEF', 'MAGE', 'PRIEST', 'CLERIC', 'KNIGHT', 'WARRIOR', 'GUARD', 'SOLDIER', 'BANDIT', 'LORD',
	'GENERAL', 'WIZARD', 'BAAZ', 'BOZAK', 'KAPAK', 'SIVAK', 'AURAK', 'TRAAG', 'DRACONIAN', 'BAKALI', 'DWARF', 'ELF',
	'GOBLIN', 'KOBOLD', 'ORC', 'GNOLL', 'GNOME', 'HALFLING', 'SAHUAGIN')   # Hold Person's targets (rule: AD&D's
	# humans, demihumans and humanoids, with Krynn's draconians; a guess by the name: the record has no such flag)


def is_person(m): return m.get('cls') not in (None, 'fighter') or any(w in m['name'].upper() for w in PERSON)


def fails(m):
	"""The chance a foe fails its save against a spell: its record's spell save (saves[4]); else SAVE_FAIL."""
	sv = m.get('saves')
	return min(0.95, max(0.05, (sv[4] - 1) / 20)) if sv and len(sv) > 4 else SAVE_FAIL


def groups(ms):
	g = {}
	for m in ms:
		if m['left'] > 0: g.setdefault(m['name'], []).append(m)
	return g


def control_value(sp, c, ms, area):
	"""(HP of the foes taken out, the group) by one control spell: Sleep (HD 4 or less), Hold Person (man-sized:
	size 1), Hold Monsters, Stinking Cloud (not on the poison-immune), Snake Charm (snakes: the cleric's HP of them)."""
	best = (0, None)
	for nm, g in groups(ms).items():
		m = g[0]; imm = ' '.join(m.get('immune', []))
		if 'spells' in imm or 'most magic' in imm: continue
		if m.get('undead', 0) > 0 and sp in ('Sleep', 'Hold Person', 'Hold Monsters', 'Charm Person', 'Charm Monsters',
				'Mass Charm'): continue     # the undead: immune to sleep, hold and charm (*rule*; Strategist 10)
		if sp == 'Sleep' and m.get('hd', 99) <= 4:   # 4d4 (10) hit dice of foes of 4 HD or less (Strategist 10)
			n = min(len(g), max(1, area), int(SLEEP_HD / max(1, m.get('hd', 1)))) * fails(m)
		elif sp == 'Hold Person' and is_person(m): n = min(len(g), HOLD_PICKS[sp]) * fails(m)
		elif sp == 'Hold Monsters': n = min(len(g), HOLD_PICKS[sp]) * fails(m)
		elif sp == 'Stinking Cloud' and 'poison' not in imm: n = min(len(g), max(1, min(area, 4))) * fails(m)
		elif sp == 'Snake Charm' and 'SNAKE' in nm.upper(): n = min(len(g), c['hp'] / max(1, m['hp']))
		else: continue
		v = min(n * m['left'], sum(x['left'] for x in g))
		if v > best[0]: best = (v, nm)
	return best


def spell_value(sp, c, ms, area):
	"""(expected HP taken from the foes by one cast, the group): damage on one, blasts on the biggest group they can
	hurt (up to AREA), control spells as the HP of the foes they take out (Jeremy's rule)."""
	if sp in CONTROL:
		return control_value(sp, c, ms, area)
	best = (0, None)
	for nm, g in groups(ms).items():
		v = spell_dmg(sp, c['level'], g[0])
		if not v or v[0] <= 0: continue
		n = min(len(g), max(1, area)) if v[1] else 1
		x = min(v[0] * n, sum(m['left'] for m in g))
		if x > best[0]: best = (x, nm)
	return best


def our_offense(party, ms, area, spells=True):
	"""Damage a round against AC 0 (weapons, with the foes' immunities and halving, weighted by their HP), plus the
	memorized spells' value over PR_ROUNDS rounds."""
	alive = [m for m in ms if m['left'] > 0] or ms
	tot = sum(m['left'] for m in alive) or 1
	w = sum(m['left'] / tot * sum(weapon_dmg(c, dict(m, ac=0)) for c in party if c.get('up', True)) for m in alive)
	sp = sum(spell_value(x, c, ms, area)[0] for c in party if c.get('up', True) for x in c.get('spells', [])) if spells else 0
	return w + min(sp, sum(m['left'] for m in ms)) / PR_ROUNDS * no_armour(alive, blows_of(party))


def turn_total(party, ms):
	"""(expected HP of the foes the clerics' TURNs remove over the fight, the foes as they leave them: each one's
	left HP times the chance it stays). Each cleric's tries in turn, on what the earlier ones left: a disable, counted
	as the HP it takes out (the Lead 18:40); the PR rates the fight on what is left (turned undead leave the field)."""
	ms = [dict(m) for m in ms]; tot = 0.0
	for c in party:
		if not c.get('up', True) or c.get('turn', 0) <= 0: continue
		for _ in range(turn_tries(ms)):
			v, p = turn_value(c, ms)
			if v <= 0: break
			tot += v
			for i, q in p.items(): ms[i]['left'] *= 1 - q
	return tot, ms


def avg_member(party):
	up = [c for c in party if c.get('up', True)]
	return sum(c['hp'] for c in up) / max(1, len(up))


def their_offense(ms, party):
	"""Damage a round against AC 0, plus over PR_ROUNDS rounds: breath (a dragon's: its HP, on up to 3, half on a
	save), a caster's blasts (on up to 3), save-or-die poison (members lost x a member's HP), a beholder's rays."""
	alive = [m for m in ms if m['left'] > 0]
	if FRONT[0]:   # their blows from the FRONT[0] hardest hitters only (the others can't reach us)
		blows = sorted(alive, key=lambda m: -sum(a['n'] * a['avg'] for a in m['attacks']))[:FRONT[0]]
	else:
		blows = alive
	w = sum(a['n'] * p_hit(m['thac0'], 0) * (a['avg'] + drain(m) * DRAIN_HP) for m in blows for a in m['attacks'])
	ex = 0.0; avg = avg_member(party)
	for m in alive:
		ids = {f.get('id') for f in m.get('effects', [])}
		if ids & {84, 85, 90, 91, 96}: ex += 0.75 * m['hp'] * min(3, len(party))
		for sp in m.get('spells', []):
			v = spell_dmg(sp, max(m.get('levels') or [m.get('hd', 1)]), {})
			if v and v[0] > 0: ex += v[0] * (min(3, len(party)) if v[1] else 1)
		if 195 in ids: ex += STONE_FAIL * avg
		if 64 in ids or 86 in ids:
			ex += PR_ROUNDS * sum(t['n'] * p_hit(m['thac0'], 0) for t in m['attacks']) * (0.35 if 64 in ids else 0.45) * avg
		if 117 in ids: ex += PR_ROUNDS * RAYS_LOST * avg
	return w + ex / PR_ROUNDS * no_armour([c for c in party if c.get('up', True)], blows_of(ms))


def drain(m):
	"""Levels one of m's hits drains (dqmon's 'drains one / two levels a hit')."""
	w = ' '.join(f.get('what', '') for f in m.get('effects', []))
	return 2 if 'drains two levels' in w else 1 if 'drains one level' in w else 0


def blows_of(side):
	"""[(THAC0, weight)]: the side's blows, each attacker weighted by its damage a round before the dice hit (a member:
	attacks x the dice's average, in melee only; a living foe: its attacks' n x average, the FRONT[0] hardest hitters
	only when --front). None of them, or --thac0 10 (the default), or --thac0 foes for our blows: [(10, 1)], the
	calibrated THAC0 10 (Rematch 17: the Lead's 22:27 answer to (a) unsorts the bar at L9; see darkqueen-pr.md)."""
	foes = bool(side) and isinstance(side[0].get('attacks'), list)
	if foes:
		alive = [m for m in side if m['left'] > 0]
		if FRONT[0]:
			alive = sorted(alive, key=lambda m: -sum(a['n'] * a['avg'] for a in m['attacks']))[:FRONT[0]]
		out = [(m['thac0'], sum(a['n'] * a['avg'] for a in m['attacks'])) for m in alive]
	else:
		out = [(c['thac0'], c.get('attacks', 1) * (c['dice'][0] * (c['dice'][1] + 1) / 2 + c['dice'][2]))
			for c in side or [] if c.get('up', True) and c.get('front', True) and c.get('dice')]
	out = [(t, w) for t, w in out if w > 0]
	return out if out and THAC0[0] in ('own', 'foes' if foes else 'own') else [(10, 1.0)]


def p_by(bl, ac):
	"""The chance one of the blows BL hits AC (their weighted mean)."""
	return sum(w * p_hit(t, ac) for t, w in bl) / sum(w for _, w in bl)


def no_armour(side, by=None):
	"""Spells, breath, poison and rays ignore armour, but durability divides HP by the chance the other side's blows
	(BY: blows_of(); none: THAC0 10) hit: so their damage counts at AC 0's equal, p(0) / p(the side's mean AC)."""
	if not side: return 1.0
	bl = by or [(10, 1.0)]
	return p_by(bl, 0) / p_by(bl, sum(c['ac'] for c in side) / len(side))


def durability(side, heal=0.0, by=None):
	"""HP (and cures) over the chance the other side's blows hit each one: their own THAC0s (BY: blows_of() of the
	attackers; none: THAC0 10), so armour counts for more against weak crowds than against strong ones. Times
	p(the blows, AC 0) / p(THAC0 10, AC 0): the attackers' offense is already priced at AC 0 with their own THAC0s, so
	only armour's share counts here (Rematch 19: without it --thac0 own / foes counted the attackers' THAC0 twice;
	THAC0 10 reads as before)."""
	bl = by or [(10, 1.0)]
	k = p_by(bl, 0) / p10(0)
	up = [c for c in side if c.get('up', True) and c.get('left', 1) > 0]
	hp = sum(c.get('left', c.get('now', c['hp'])) / p_by(bl, c['ac']) for c in up)
	ac = sum(c['ac'] for c in up) / max(1, len(up))
	return k * (hp + heal / p_by(bl, ac))


def pr(o, d): return (max(0.0, o) * max(0.0, d)) ** 0.5


def opening(party, ms, area):
	"""Our best round 1 (each caster's best single cast: blasts on the start clusters, control as its foes' HP; no
	melee, as contact is unknown), then theirs (breath, a caster's blast, save-or-die, rays): who is left."""
	ms = [dict(m) for m in ms]; notes = []
	# sorted: casts of equal value tie in the order tried (a set's order changed with Python's hash seed; Rematch 18)
	for c in party:
		best = max([(spell_value(x, c, ms, area), x) for x in sorted(set(c.get('spells', [])))] + [((0, None), None)],
			key=lambda t: t[0][0])
		(v, g), sp = best
		tv, tp = turn_value(c, ms)
		if tv > v:
			for i, q in tp.items(): ms[i]['left'] *= 1 - q
			notes.append('%s TURN (%.0f)' % (c['name'].split()[0], tv)); continue
		if not sp or v <= 0: continue
		gr = sorted([m for m in ms if m['name'] == g and m['left'] > 0], key=lambda m: m['left'])
		if sp in CONTROL:   # its expected share (v HP of foes), not at least one whole foe (Strategist 10)
			left = v
			for m in gr:
				if left <= 0: break
				t = min(left, m['left']); m['left'] -= t; left -= t
		else:
			per = v / max(1, len(gr[:max(1, area) if spell_dmg(sp, c['level'], gr[0])[1] else 1]))
			for m in gr[:max(1, area) if spell_dmg(sp, c['level'], gr[0])[1] else 1]: m['left'] -= per
		notes.append('%s %s on %s (%.0f)' % (c['name'].split()[0], sp, g, v))
	return ms, notes


def their_opening(ms, party):
	"""What their round 1 can take before we are sure of contact: breath, blasts, poison, rays (expected HP lost)."""
	alive = [m for m in ms if m['left'] > 0]; hit = 0.0; avg = avg_member(party); why = []
	for m in alive:
		ids = {f.get('id') for f in m.get('effects', [])}
		if ids & {84, 85, 90, 91, 96}: hit += 0.75 * m['hp'] * min(3, len(party)); why.append('%s breath' % m['name'])
		bl = [spell_dmg(sp, max(m.get('levels') or [m.get('hd', 1)]), {}) for sp in m.get('spells', [])]
		bl = [v[0] * (min(3, len(party)) if v[1] else 1) for v in bl if v and v[0] > 0]
		if bl: hit += max(bl); why.append('%s cast' % m['name'])
		if 64 in ids or 86 in ids:
			hit += sum(t['n'] * p_hit(m['thac0'], 0) for t in m['attacks']) * (0.35 if 64 in ids else 0.45) * avg
			why.append('%s poison' % m['name'])
		if 117 in ids: hit += RAYS_LOST * avg; why.append('%s rays' % m['name'])
		if 195 in ids: hit += STONE_FAIL * avg; why.append('%s stone breath' % m['name'])
	return hit, sorted(set(why))


WEAK = (('fire', ('fire',), 'Resist Fire (and Fire Shield / Protection from Fire where the party has it)'),
	('cold', ('frost', 'cold'), 'Resist Cold'),
	('poison', ('poison',), 'Neutralize Poison / Slow Poison ready; the clerics behind'),
	('drain', ('drains',), 'Protection from Evil, 10\' Radius; Prayer and Bless first (a drain is a reload)'),
	('breath', ('breath',), 'the scroll of Protection from Dragon Breath; spread the party; Resist Fire on red'))


def raise_list(party, ms, area, src=None):
	"""Ways to raise the party's PR before tactics or a skip: the sheet's lines (from a save), buffs that cancel a
	weakness the foes play on, spell choice (memorized spells that do nothing here). [(text, re-rated party or None)]."""
	out = []
	if src and not src.endswith('.json'):
		try:
			import dqsheet, dqitem
			d = open(src, 'rb').read(); cs = [dqsheet.read(d, m) for m in dqitem.members(d)]
			v = dqsheet.verdict(cs, [], dqsheet.HALL, foes=sorted({m['name'] for m in ms}))
			for h in ('LEVELS WAITING', 'UNREADIED', 'UNIDENTIFIED'):
				if v[h]: out.append(('%s: %d line(s) on the sheet (dqsheet.py): fix them first' % (h.lower(), len(v[h])), None))
			sp = [x for x in v['SPELLS'] if 'base slots' in x]
			if sp: out.append(('empty spell levels: %d (MEMORIZE after a rest)' % len(sp), None))
		except SystemExit as e:
			out.append(('the sheet: %s' % e, None))
	what = ' '.join(f.get('what', '') for m in ms for f in m.get('effects', [])) + ' ' + ' '.join(
		m['name'] for m in ms) + ' ' + ' '.join(' '.join(m.get('spells', [])) for m in ms)
	for k, words, buff in WEAK:
		if any(w in what.lower() for w in words) or (k == 'fire' and 'FIRE' in what):
			out.append(('the foes bring %s: %s' % (k, buff), None))
	if sum(a['n'] * a['avg'] for m in ms for a in m['attacks']) > 0:
		out.append(('their blows: Prayer and Bless (the clerics), Protection from Evil on the front, Mirror Image on the mages', None))
	dead = sorted({(c['name'], x) for c in party for x in c.get('spells', []) if spell_value(x, c, ms, area)[0] == 0 and (
		spell_dmg(x, c['level'], ms[0]) is not None or x in CONTROL)})
	if dead:
		p2 = [dict(c, spells=[('Magic Missile' if (c['name'], x) in dead and c['cls'] == 'mage' else x)
			for x in c.get('spells', [])]) for c in party]
		out.append(('spell choice: %d memorized cast(s) do nothing to these foes (%s): MEMORIZE others (re-rated with '
			'the mages\' as Magic Missile)' % (len(dead), '; '.join(sorted({'%s %s' % (n.split()[0], x) for n, x in dead}))[:300]), p2))
	return out


def rate(party, ms, area, spells=True):
	heal = sum(CURES.get(x, 0) for c in party for x in c.get('spells', [])) if spells else 0
	po, pd = our_offense(party, ms, area, spells), durability(party, heal, blows_of(ms))
	fo, fd = their_offense(ms, party), durability(ms, 0.0, blows_of(party))
	return dict(po=po, pd=pd, pp=pr(po, pd), fo=fo, fd=fd, fp=pr(fo, fd))


def cmd_pr(a):
	"""dqrace.py pr PARTY MONSTER[xN] ... [--area N] [--no-area] [--no-spells] [--field TEXT]: the Power Rating."""
	area = 0 if '--no-area' in a else int(a[a.index('--area') + 1]) if '--area' in a else 3
	field = a[a.index('--field') + 1] if '--field' in a else None
	FRONT[0] = int(a[a.index('--front') + 1]) if '--front' in a else None
	THAC0[0] = a[a.index('--thac0') + 1] if '--thac0' in a else '10'
	opts = [x for i, x in enumerate(a) if x.startswith('--') or (i and a[i - 1] in ('--area', '--field', '--front', '--level', '--thac0'))]
	pos = [x for x in a if x not in opts]
	src = pos[0]
	party = json.load(open(src)) if src.endswith('.json') else party_from_save(src)
	set_level(a, src)
	for c in party: c['up'] = True
	ms = monsters(pos[1:])
	sp = '--no-spells' not in a
	tv, mt = turn_total(party, ms) if sp else (0, ms)
	r0 = rate(party, ms, area, sp)
	if tv > 0:   # the fight as the clerics' TURNs leave it (a foe's HP left times the chance it stays)
		mt = [m for m in mt if m['left'] > 0.5]
		ms_all, ms = ms, mt
	r = rate(party, ms, area, sp)
	ratio = (r['pp'] / max(0.01, r['fp'])) ** 2
	word = 'slam dunk' if ratio >= 4 else 'comfortable' if ratio >= 2 else 'coin flip or worse' if ratio < 1.2 else 'close'
	print('FIGHT  PR %.0f  (offense %.1f a round, durability %.0f)  %s' % (r['fp'], r['fo'], r['fd'],
		', '.join('%s x%d' % (n, len(g)) for n, g in groups(ms).items())))
	print('PARTY  PR %.0f  (offense %.1f a round, durability %.0f)' % (r['pp'], r['po'], r['pd']))
	if LEVEL[0] != 3:
		print('LEVEL  %s (%d): every foe\'s HP is the record\'s x %d/4' % (LEVELS.get(LEVEL[0], '?'), LEVEL[0], LEVEL[0] + 1))
	print('RATIO  (PR party / PR fight)^2 = %.1f: %s' % (ratio, word))
	if tv > 0:
		print('TURN   the clerics\' TURN UNDEAD (the game\'s table, DQK.EXE; %d tries each) removes %.0f HP of undead '
			'(%s): the fight above is what stays; without TURN the ratio is %.1f' % (turn_tries(ms_all), tv, ', '.join(
			'%s %.1f of %d' % (n, sum(1 - x['left'] / max(1, y['left']) for x, y in zip(mt0, g0)), len(g0)) for n, g0, mt0 in
			turned_by_name(ms_all, party)), (r0['pp'] / max(0.01, r0['fp'])) ** 2))
	if sp:
		left, notes = opening(party, ms, area)
		f2 = pr(their_offense(left, party), durability(left, 0.0, blows_of(party)))
		hit, why = their_opening(ms, party)
		p2 = [dict(c) for c in party]
		for c in sorted(p2, key=lambda c: c['ac'], reverse=True):
			if hit <= 0: break
			t = min(hit, c['hp']); c['now'] = c['hp'] - t; hit -= t
			if c['now'] <= 0: c['up'] = False
		heal = sum(CURES.get(x, 0) for c in p2 if c.get('up', True) for x in c.get('spells', []))
		pp2 = pr(our_offense(p2, ms, area), durability(p2, heal, blows_of(ms)))
		print('OPENING our round 1: %s' % ('; '.join(notes) or 'nothing cast'))
		print('        leaves their PR %.0f of %.0f%s' % (f2, r['fp'], '  -> our round 1 ends this' if f2 < 0.5 else ''))
		print('        their round 1 (%s) leaves ours %.0f of %.0f' % (', '.join(why) or 'blows only, once in contact',
			pp2, r['pp']))
		br = max([m['hp'] for m in ms if m['left'] > 0 and {f.get('id') for f in m.get('effects', [])} & {84, 85, 90, 91, 96}] + [0])
		dead = [c['name'] for c in party if c.get('up', True) and br and c['hp'] <= br]	# a breath does its HP (half on a save)
		if pp2 < 0.5 * r['pp'] or dead:	# UA Player 630: a blue dragon rated 'comfortable' / 4.0 killed TORNILEE in its first turn
			print('WARNING the ratio leaves round 1 out: their opening takes %.0f%% of ours%s' % (100 * (1 - pp2 / max(1, r['pp'])),
				('; a full breath (%d) kills %s: spread out, Protection from Dragon Breath or Resist, or close first' % (br, ', '.join(dead))) if dead else ''))
	if ratio < 2:
		print('RAISE IT (before tactics, then a skip):')
		for t, p2 in raise_list(party, ms, area, src):
			print('  - ' + t)
			if p2:
				r2 = rate(p2, ms, area, sp)
				print('    re-rated: party PR %.0f, ratio %.1f' % (r2['pp'], (r2['pp'] / max(0.01, r2['fp'])) ** 2))
		print('  then the tactics (the fight plan), then a skip')
	if field:
		print('FIELD  ' + field)
	return 0


def main(a):
	if not a or a[0] in ('-h', '--help'):
		print(__doc__); return 2
	if a[0] == 'pr':
		return cmd_pr(a[1:])
	area = 0 if '--no-area' in a else int(a[a.index('--area') + 1]) if '--area' in a else 3
	opts = [x for i, x in enumerate(a) if x.startswith('--') or (i and a[i - 1] in ('--area', '--level'))]
	pos = [x for x in a if x not in opts]
	src = pos[0]
	party = json.load(open(src)) if src.endswith('.json') else party_from_save(src)
	set_level(a, src)
	ms = monsters(pos[1:])
	ms0 = [dict(m) for m in ms]
	table, hp0, heal = race(party, ms, area, '--no-spells' not in a)
	v, cant, sev = verdict(party, ms0, table, hp0, heal)
	their0 = their_round(ms0, party)
	our = {m['name']: sum(weapon_dmg(c, m) for c in party) for m in ms0}
	print('PARTY  %d HP + %.0f in cures; front AC %s' % (hp0, heal, ', '.join('%s %d' % (c['name'].split()[0], c['ac'])
		for c in party if c.get('front', True))))
	for c in party:
		print('  %-14s HP %3d AC %3d THAC0 %3d  %g x %dd%d%+d %s  %s' % (c['name'], c['hp'], c['ac'], c['thac0'],
			c.get('attacks', 1), c['dice'][0], c['dice'][1], c['dice'][2], c.get('weapon', ''),
			', '.join(sorted(set(s for s in c.get('spells', []) if spell_dmg(s, c['level'], ms0[0]) is not None or
				s in CONTROL or s in CURES)))))
	if LEVEL[0] != 3:
		print('LEVEL  %s (%d): every foe\'s HP is the record\'s x %d/4' % (LEVELS.get(LEVEL[0], '?'), LEVEL[0], LEVEL[0] + 1))
	print('THEM   %s' % ', '.join('%s (HP %d, AC %d, THAC0 %d, %s)' % (m['tag'], m['hp'], m['ac'], m['thac0'],
		', '.join('%g x %s' % (t['n'], t['dice']) for t in m['attacks'])) for m in ms0))
	for nm, d in our.items():
		print('  our melee a round on one %s: %.1f%s' % (nm, d, ''.join(' (immune: %s)' % ', '.join(m['immune'])
			for m in ms0[:1] if m['name'] == nm and m.get('immune')) or ''))
	print('  their damage a round at the start: %.1f  -> rounds to kill us with no losses on their side: %.1f' % (
		their0, (hp0 + heal) / max(0.01, their0)))
	print('ROUND  what we cast, who is lost                  their HP left                           taken  down')
	for rd, notes, st, tk, dn in table:
		print('%5d  %-46s %-40s %5.0f  %d' % (rd, '; '.join(notes)[:46], ' '.join('%s:%.0f' % (s['tag'].split()[-1] if len(
			{x['name'] for x in ms0}) == 1 else s['tag'][:3] + s['tag'].split()[-1], max(0, s['left'])) for s in st)[:40], tk, dn))
	if sev:
		print('THREATS (flagged, not counted): lethal: %s; disabling: %s' % (
			'; '.join(sorted({t for m in ms0 for t in threats(m, 'lethal')})) or '-',
			'; '.join(sorted({t for m in ms0 for t in threats(m, 'disable')})) or '-'))
	if cant:
		print('CAN\'T HURT: ' + ', '.join(cant))
	first = next((rd for rd, _, _, _, dn in table if dn), None)
	print('VERDICT: %s  (%d rounds; taken %.0f of %d HP + %.0f cures; members down or lost %d; first member down: %s)' % (
		v.upper(), len(table), table[-1][3] if table else 0, hp0, heal, table[-1][4] if table else 0,
		'round %d' % first if first else 'none'))
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
