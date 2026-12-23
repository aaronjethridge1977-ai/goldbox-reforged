#!/usr/bin/env python3
"""dqrace.py: the damage race (Rematch 12; the Lead's directive of 2026-12-23 15:46): will this party win this fight?

  dqrace.py PARTY MONSTER[xN] ... [--area N] [--no-area] [--no-spells]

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
import json, os, sys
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
			saves=c['saves'], front=c['cls'] not in ('mage',), weapon=dqitem.full_name(wp[0]) if wp else ''))
	return out


def monsters(args):
	import dqmon
	out = []
	for a in args:
		nm, n = (a.rsplit('x', 1) + ['1'])[:2] if 'x' in a and a.rsplit('x', 1)[1].isdigit() else (a, '1')
		if os.path.exists(nm):
			rows = json.load(open(nm)); rows = rows if isinstance(rows, list) else [rows]
		else:
			ks = [int(nm)] if nm.isdigit() else dqmon.find(nm.replace('_', ' '))
			if not ks: raise SystemExit('no monster %r' % nm)
			rows = [dqmon.row(ks[0])]
		for w in rows:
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


RAYS_LOST = 0.5   # members a beholder takes out a round (an assumption: four rays a turn, most saved; L9 try 1: three
                  # members gone in about four rounds, Rematch's beholders.md)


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


def main(a):
	if not a or a[0] in ('-h', '--help'):
		print(__doc__); return 2
	area = 0 if '--no-area' in a else int(a[a.index('--area') + 1]) if '--area' in a else 3
	opts = [x for i, x in enumerate(a) if x.startswith('--') or (i and a[i - 1] == '--area')]
	pos = [x for x in a if x not in opts]
	src = pos[0]
	party = json.load(open(src)) if src.endswith('.json') else party_from_save(src)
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
