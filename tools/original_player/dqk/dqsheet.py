#!/usr/bin/env python3
"""dqsheet.py SAVE [MEMBER] [--need MEMBER:SPELL[*N] ...] [--hall TEXT] [--brief]: The Dark Queen of Krynn: a sheet
for each party member from a save (Rematch 11, Jeremy 2026-12-23: "a sheet for each character including equipment
and memorized spells ... let me know if they are under level"), and a verdict block at the end.

  SAVE       a SAVGAM<x>.QSV (read only)
  MEMBER     one member (a name or its start); the verdict still covers everyone
  --need     a spell the plan needs memorized (LUNA:"Dispel Magic", MOONSHINE:Fireball*3): listed under SPELLS when
             fewer are in memory
  --hall     where to train (printed in LEVELS WAITING); default: the nearest hall to Luminari (Hizden's, loc 2)
  --brief    the verdict only
Exit: 0 when the verdict is clear, 3 when it lists anything (the Player's set-fight step fixes or logs each line).

The record past dqitem.py's 104 bytes (offsets from the record's start; read in Player 521's slot I of 14:45 and
checked on VIEW for all six members in rm1's DOSBox, :98, Rematch 11; "VIEW" = seen there, "record" = read only):
  +68  XP, 4 bytes LE (VIEW)          +76 steel, +78 gems, +80 jewelry, words (VIEW)    +82 age, word (VIEW)
  +86  encumbrance, word (VIEW)       +88 race (6 human, 1 Qualinesti elf: VIEW)        +90 class (0 cleric,
       1 knight, 2 fighter, 5 mage seen; 3 paladin, 4 ranger, 6 thief guessed)          +96 sex (1 female: VIEW)
  +98  alignment (0 LG, 3 NG seen: VIEW)                +104 the name
  +120 STR INT WIS DEX CON CHA, each two bytes (now, max) (VIEW)   +132 / +133 STR's percent now / max (100 = (00))
  +137 HP max (VIEW)     +408 HP now (record: equal to max for all six in this save)
  +139..143 the five saves: paralysis-poison-death, petrification, rod-staff-wand, breath, spell (record; they match
       AD&D's fighter 10 and 14 tables for SIR and AXEL; not on VIEW)        +144 base movement (12)
  +145 the level VIEW shows      +160 + class: the level in each class (cleric +165, knight +166, fighter +167,
       mage +170: VIEW)
  +206 the spells in memory: spell ids (1-based into DQK.EXE's spell table, as dqitem reads scrolls), sorted, 0 ends
       (VIEW SPELLS, six members; VIEW's page stops after 16 lines, the record holds the rest)
  +343 the spells known: one bit a spell id (bit (id-1)%8 of byte +343+(id-1)//8; the grimoire on MEMORIZE, four
       members)      +359 a cleric's base slots, levels 1-7; +377 a mage's, levels 1-7 (record; the free counts on
       MEMORIZE agree for these levels; a Krynn mage's extra spells (the moons) are not in them: LUNA memorized 8
       first-level spells on a base of 6, and MEMORIZE showed MAGIC-USER free 0 0 0 0 0 0 0 1, an eighth level)
  +397 60 - THAC0 (VIEW, six of six)  +398 60 - AC (VIEW, six of six)
The XP tables are the Adventurer's Journal's (Level Advancement Tables, page 30-32): training raises one level and
drops any XP past one point short of the next level (Rule book, TRAIN CHARACTER): a level waiting costs XP if left.
"""
import os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dqitem
from dqitem import members, ITEMS_AT, ISZ

CLASS = {0: 'cleric', 1: 'knight', 2: 'fighter', 3: 'paladin?', 4: 'ranger?', 5: 'mage', 6: 'thief?'}
RACE = {6: 'human', 1: 'Qualinesti elf'}
ALIGN = {0: 'lawful good', 1: 'lawful neutral', 2: 'lawful evil', 3: 'neutral good', 4: 'true neutral',
	5: 'neutral evil', 6: 'chaotic good', 7: 'chaotic neutral', 8: 'chaotic evil'}
STATS = ('STR', 'INT', 'WIS', 'DEX', 'CON', 'CHA')
SAVES = ('para/poison/death', 'petrify', 'rod/staff/wand', 'breath', 'spell')


def _steps(first, start_level, step):
	"""XP for levels: the table's listed starts, then +step a level."""
	t = dict(first)
	for n in range(start_level, 41):
		t[n] = t[n - 1] + step
	return t


# The level each XP total starts (the Journal's tables). Lower levels as listed; past the table, the fixed step.
XP = {
	'fighter': _steps({1: 0, 2: 2001, 3: 4001, 4: 8001, 5: 18001, 6: 35001, 7: 70001, 8: 125001, 9: 250001}, 10, 250000),
	'cleric': _steps({1: 0, 2: 4000, 3: 7500, 4: 15250, 5: 25000, 6: 40000, 7: 90000, 8: 160000, 9: 250000}, 10,
		250000),  # of good
	'knight': _steps({1: 0, 2: 2500, 3: 5000, 4: 10000, 5: 60000, 6: 125000, 7: 200000, 8: 425000, 9: 800000,
		10: 1500000}, 11, 500000),  # of the Rose (SIR LOIN's order); other orders' tables differ
	'mage': _steps({1: 0, 2: 5000, 3: 10000, 4: 20000, 5: 38000, 6: 55000, 7: 100000, 8: 200000, 9: 400000,
		10: 600000, 11: 800000, 12: 1000000}, 13, 250000),  # white robe; red robe: 200,000 a level past 11th
}

# Spell level by id (DQK.EXE's table order: ids run in blocks a level and a class; levels by the AD&D rules the
# game follows; '?' where the block is not certain). Ids 59-64 are a deity's specials (VIEW SPECIAL).
def _lv():
	t = {}
	def put(a, b, cls, lv):
		for k in range(a, b + 1):
			t[k] = (cls, lv)
	put(1, 8, 'C', 1); put(9, 21, 'M', 1); put(22, 28, 'C', 2); put(29, 35, 'M', 2); put(36, 36, 'C', 6)
	put(37, 44, 'C', 3); put(45, 55, 'M', 3); put(56, 56, 'C', 6); put(57, 58, 'C', 4); put(59, 64, 'S', 0)
	put(66, 70, 'C', 4); put(71, 76, 'C', 5); put(77, 80, 'D', 1); put(81, 89, 'M', 4); put(90, 90, 'D', 2)
	put(91, 95, 'M', 5); put(96, 96, 'D', 2); put(98, 98, 'D', 1); put(100, 100, 'M', 4); put(101, 101, 'C', 6)
	put(102, 105, 'C', 7); put(106, 109, 'D', 3); put(110, 114, 'M', 6); put(115, 119, 'M', 7)
	put(120, 123, 'M', 8); put(124, 126, 'M', 9)
	return t
SPELL_LV = _lv()


def u16(d, o): return struct.unpack_from('<H', d, o)[0]


def read(d, m):
	o, nm, cnt, end = m
	r = d[o:end]
	cls = r[90]
	lv = {CLASS.get(k - 5, 'class%d' % (k - 5)): r[160 + k] for k in range(16) if r[160 + k]}
	mem = []
	for x in r[206:343]:
		if not x:
			break
		mem.append(x)
	known = [i + 1 for i in range(16 * 8) if r[343 + i // 8] >> (i % 8) & 1]
	items = [r[ITEMS_AT + ISZ * i:ITEMS_AT + ISZ * (i + 1)] for i in range(cnt)]
	return dict(off=o, name=nm.upper(), cls=CLASS.get(cls, 'class%d' % cls), lv=lv, level=r[145], xp=struct.unpack_from('<I', r, 68)[0],
		steel=u16(r, 76), gems=u16(r, 78), jewel=u16(r, 80), age=u16(r, 82), enc=u16(r, 86),
		race=RACE.get(r[88], 'race%d' % r[88]), sex='female' if r[96] else 'male', align=ALIGN.get(r[98], '?%d' % r[98]),
		stats=[(r[120 + 2 * k], r[121 + 2 * k]) for k in range(6)], strpc=r[132], hpmax=r[137], hp=r[408],
		saves=list(r[139:144]), move=r[144], thac0=60 - r[397], ac=60 - r[398], mem=mem, known=known,
		cslots=list(r[359:366]), mslots=list(r[377:384]), items=items)


def next_level(c):
	"""(class, level now, XP of the next level, levels waiting)."""
	out = []
	for k, n in c['lv'].items():
		t = XP.get(k)
		if not t:
			out.append((k, n, None, 0)); continue
		w = 0
		while n + w + 1 in t and c['xp'] >= t[n + w + 1]:
			w += 1
		out.append((k, n, t.get(n + 1), w))
	return out


def by_level(ids):
	g = {}
	for x in ids:
		cl, lv = SPELL_LV.get(x, ('?', 0))
		g.setdefault((cl, lv), []).append(x)
	return g


def spell_lines(ids, counts=True):
	g = by_level(ids)
	out = []
	for (cl, lv) in sorted(g, key=lambda k: ('SCMD?'.index(k[0]) if k[0] in 'SCMD?' else 9, k[1])):
		xs = g[(cl, lv)]
		names = []
		for x in sorted(set(xs), key=xs.index):
			n = xs.count(x)
			names.append(dqitem.spell(x) + (' x%d' % n if counts and n > 1 else ''))
		head = 'special' if cl == 'S' else '%s %d' % ({'C': 'cleric', 'M': 'mage', 'D': 'druid'}.get(cl, '?'), lv)
		out.append('%s (%d): %s' % (head, len(xs), ', '.join(names)))
	return out


def stat(c, k):
	v, mx = c['stats'][k]
	s = '%d' % v
	if k == 0 and v == 18 and c['strpc']:
		s += '(%02d)' % (c['strpc'] % 100)
	return s + ('' if v == mx else ' (max %d)' % mx)


def item_row(r):
	sh, fu = dqitem.shown_name(r), dqitem.full_name(r)
	hidden = r[11] & (dqitem.F_HIDE1 | dqitem.F_HIDE2)
	sp = ''
	if 'SCROLL' in fu and 'PROT' not in fu:
		sp = ' [%s]' % ', '.join(dqitem.spell(x) for x in r[14:17] if x)
	return '%s %-28s %s%s' % ('YES' if r[10] else 'no ', sh, ('(not identified: %s)' % fu) if hidden else '', sp)


# What a readied item does, for "a better one carried": armour's AC by the type word (AD&D's; Solamnic Plate as seen
# on SIR LOIN's VIEW: AC -5 = 10 - 4 DEX - 1 ring - 10).
BODY = {'SOLAMNIC': 10, 'PLATE': 7, 'BANDED': 6, 'SPLINT': 6, 'CHAIN': 5, 'SCALE': 4, 'RING MAIL': 3, 'STUDDED': 3,
	'LEATHER': 2, 'ELFIN': 5}
WEAPONS = ('SWORD', 'MACE', 'AXE', 'FLAIL', 'HAMMER', 'STAFF', 'DAGGER', 'DART', 'SPEAR', 'LANCE', 'TRIDENT', 'BOW',
	'SLING', 'CLUB', 'SCIMITAR', 'HALBERD', 'MORNING STAR', 'PICK', 'JAVELIN')


TYPES = None


def hands(r):
	"""The hands an item takes: ITEMS.DAT's row for its type, byte 1 (record: 1 for the long sword, mace, dart and
	shield, 2 for the quarter staff, bows, trident and FOOTMAN'S DRAGONLANCE)."""
	global TYPES
	if TYPES is None:
		TYPES = open(os.path.join(dqitem.ROOT, 'DISK1', 'ITEMS.DAT'), 'rb').read()
	return TYPES[16 * r[0] + 1] if 16 * r[0] + 1 < len(TYPES) else 0


def body_value(fu, bonus):
	for k, v in BODY.items():
		if k in fu:
			return v + (bonus if k != 'SOLAMNIC' else 0)
	return None


def gear_lines(c):
	"""(UNREADIED lines, UNIDENTIFIED lines) for one member."""
	un, ui = [], []
	items = c['items']
	ready = [r for r in items if r[10]]
	full = lambda r: dqitem.full_name(r)
	for r in items:
		if r[11] & (dqitem.F_HIDE1 | dqitem.F_HIDE2):
			ui.append('%s: %s (carried as %s)' % (c['name'], full(r), dqitem.shown_name(r)))
	caster_only = c['cls'] == 'mage'
	if not caster_only:
		worn = [body_value(full(r), r[8]) for r in ready if body_value(full(r), r[8]) is not None]
		now = max(worn) if worn else 0
		best = max(((body_value(full(r), r[8]), r) for r in items if not r[10] and 'ELFIN' not in full(r)
			and body_value(full(r), r[8]) is not None), default=(None, None), key=lambda t: t[0] or 0)
		if best[0] and best[0] > now:
			un.append('%s: %s (armour %d against %d worn: AC %d better)' % (c['name'], full(best[1]), best[0], now,
				best[0] - now))
		two = [r for r in ready if hands(r) == 2]
		if not any('SHIELD' in full(r) for r in ready) and not two:
			sh = [r for r in items if 'SHIELD' in full(r) and 'SCROLL' not in full(r)]
			if sh:
				b = max(sh, key=lambda r: r[8])
				un.append('%s: %s, no shield readied (AC %d; if the readied weapon leaves a hand free: try READY)'
					% (c['name'], full(b), 1 + b[8]))
		if c['stats'][0][0] < 18 or c['strpc'] < 100:
			for r in items:
				if 'OGRE' in full(r) and not r[10]:
					un.append('%s: %s (STR %s -> 18(00))' % (c['name'], full(r), stat(c, 0)))
	rings = [r for r in ready if full(r).startswith('RING')]
	spare = [r for r in items if full(r).startswith('RING') and not r[10]]
	if len(rings) < 2 and spare:
		un.append('%s: %s, %d ring readied (two may be worn: SIR LOIN wears two; whether two protection rings add up, VIEW AC tells)' % (c['name'], full(spare[0]), len(rings)))
	if not any(any(w in full(r) for w in WEAPONS) for r in ready):
		free = 2 - sum(hands(r) for r in ready)	# wands take a hand (Rule book: hands when readied)
		w = [r for r in items if any(x in full(r) for x in WEAPONS) and 0 < hands(r) <= free and (not caster_only
			or any(x in full(r) for x in ('DART', 'STAFF', 'DAGGER', 'SLING')))]
		if w:
			un.append('%s: no weapon readied; carried: %s' % (c['name'], ', '.join(dqitem.shown_name(r) for r in w)))
	return un, ui


def scroll_spells(cs):
	"""{spell id: [where]} for every mage scroll in the party (WHITE / RED in the name)."""
	out = {}
	for c in cs:
		for r in c['items']:
			fu = dqitem.full_name(r)
			if 'SCROLL' in fu and ('MU' in fu or 'MAGE' in fu):
				robe = 'WHITE' if 'WHITE' in fu else 'RED' if 'RED' in fu else ''
				for x in r[14:17]:
					if x:
						out.setdefault(x, []).append((robe, c['name']))
	return out


def sheet(c):
	p = print
	cl = ', '.join('%s %d' % (k, n) for k, n in c['lv'].items())
	p('=' * 78)
	p('%s   %s %s, %s   %s (VIEW level %d)   age %d' % (c['name'].upper(), c['sex'], c['race'], c['align'], cl,
		c['level'], c['age']))
	for k, n, nxt, w in next_level(c):
		if nxt is None:
			p('  XP %s   %s: no XP table here' % (format(c['xp'], ','), k)); continue
		p('  XP %s   %s %d -> %d at %s: %s' % (format(c['xp'], ','), k, n, n + 1, format(nxt, ','),
			('%d LEVEL%s WAITING to train' % (w, 'S' if w > 1 else '')) if w else '%s to go' % format(nxt - c['xp'], ',')))
	p('  ' + '  '.join('%s %s' % (STATS[k], stat(c, k)) for k in range(6)))
	p('  HP %d/%d   AC %d   THAC0 %d   move %d (base)   encumbrance %d   steel %d gems %d jewelry %d' % (c['hp'],
		c['hpmax'], c['ac'], c['thac0'], c['move'], c['enc'], c['steel'], c['gems'], c['jewel']))
	p('  saves: ' + ', '.join('%s %d' % (SAVES[k], c['saves'][k]) for k in range(5)))
	p('  items (%d; readied YES):' % len(c['items']))
	for r in c['items']:
		p('    ' + item_row(r))
	if c['mem']:
		p('  spells in memory (%d):' % len(c['mem']))
		for s in spell_lines(c['mem']):
			p('    ' + s)
	if c['known'] and c['cls'] == 'mage':
		p('  spells known (the grimoire):')
		for s in spell_lines(c['known'], counts=False):
			p('    ' + s)
	elif c['known']:
		p('  spells known: %s (a Krynn cleric or knight has all of the god\'s list at each level)' % len(c['known']))


def verdict(cs, need, hall):
	lv, un, ui, sp = [], [], [], []
	for c in cs:
		for k, n, nxt, w in next_level(c):
			if w:
				lv.append('%s: %s %d -> %d (XP %s, the next level at %s); train at %s (more than one: training gives one '
					'and drops the XP past it)' % (c['name'], k, n, n + w, format(c['xp'], ','), format(nxt, ','), hall))
		a, b = gear_lines(c)
		un += a; ui += b
		mem = c['mem']
		g = by_level(mem)
		base = c['mslots'] if c['cls'] == 'mage' else c['cslots'] if c['cls'] in ('cleric', 'knight') else []
		kind = 'M' if c['cls'] == 'mage' else 'C'
		for i, s in enumerate(base):
			got = len(g.get((kind, i + 1), []))
			if s and got < s:
				kn = [x for x in c['known'] if SPELL_LV.get(x) == (kind, i + 1)]
				sp.append('%s: level %d has %d of %d base slots in memory (%d empty)%s' % (c['name'], i + 1, got, s,
					s - got, '' if kn else '; no spell of this level known: SCRIBE one first'))
	for n in need:
		who, s = n.split(':', 1)
		want = 1
		if '*' in s:
			s, want = s.rsplit('*', 1); want = int(want)
		hit = [c for c in cs if c['name'].upper().startswith(who.upper())]
		if not hit:
			sp.append('--need %s: no such member' % n); continue
		c = hit[0]
		ids = [i for i in range(1, 127) if dqitem.spell(i).lower() == s.lower()]
		have = sum(c['mem'].count(i) for i in ids)
		if have < want:
			knows = any(i in c['known'] for i in ids)
			sp.append('%s: %s x%d in memory, the plan needs %d%s' % (c['name'], s, have, want,
				'' if knows else ' (NOT KNOWN: scribe it or pick another)'))
	scr = scroll_spells(cs)
	for c in cs:
		if c['cls'] != 'mage':
			continue
		top = max([i + 1 for i, s in enumerate(c['mslots']) if s] + [SPELL_LV[x][1] for x in c['mem'] if x in SPELL_LV])
		new = [x for x in scr if x not in c['known'] and SPELL_LV.get(x, ('?', 0))[0] == 'M'
			and SPELL_LV[x][1] <= top + 1]
		if new:
			sp.append('%s could SCRIBE (party scrolls, levels up to %d; the scroll identified or Read Magic cast, the spell '
				'usable by the robe: the SCRIBE menu lists what it allows): %s' % (c['name'], top + 1,
				', '.join('%s (L%d, %s)' % (dqitem.spell(x), SPELL_LV[x][1], '/'.join(sorted(set('%s %s' % w for w in scr[x]))))
				for x in sorted(new, key=lambda x: SPELL_LV[x][1]))))
	print('=' * 78)
	print('VERDICT')
	for head, xs in (('LEVELS WAITING', lv), ('UNREADIED', un), ('UNIDENTIFIED', ui), ('SPELLS', sp)):
		print('%s: %s' % (head, 'clear' if not xs else '%d' % len(xs)))
		for x in xs:
			print('  - ' + x)
	return 3 if lv or un or ui or sp else 0


def main(a):
	need = []; hall = "a Training Hall (from Luminari, the nearest: the Hamlet of Hizden's, cluebook loc 2)"
	brief = '--brief' in a
	a = [x for x in a if x != '--brief']
	while '--need' in a:
		i = a.index('--need'); need.append(a[i + 1]); a = a[:i] + a[i + 2:]
	if '--hall' in a:
		i = a.index('--hall'); hall = a[i + 1]; a = a[:i] + a[i + 2:]
	if not a:
		print(__doc__); return 2
	d = open(a[0], 'rb').read()
	cs = [read(d, m) for m in members(d)]
	if not brief:
		for c in cs:
			if len(a) < 2 or c['name'].upper().startswith(a[1].upper()):
				sheet(c)
	return verdict(cs, need, hall)


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
