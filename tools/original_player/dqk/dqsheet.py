#!/usr/bin/env python3
"""dqsheet.py: The Dark Queen of Krynn: a sheet for each party member from a save, a verdict, and the party gate
(Rematch 11, Jeremy 2026-12-23: "a sheet for each character including equipment and memorized spells ... let me know if
they are under level"; Coach 39, Jeremy 2026-12-23: "the party uses all the strength it owns" as a gate the tools enforce).

  dqsheet.py SAVE [MEMBER] [--need MEMBER:SPELL[*N] ...] [--hall TEXT] [--brief]
             the sheets (MEMBER: one; --brief: the verdict only) and the VERDICT: LEVELS WAITING, UNREADIED (what the
             ranking would READY or give), UNIDENTIFIED, SPELLS (empty levels, --need, the SCRIBE lists), INFO (no gate).
             Writes the run's sheet.json (not with --need). Exit 0 clear, 3 anything listed and not waived.
  dqsheet.py brief SAVE      the Lead's line: levels waiting, unreadied, unidentified, empty levels, scribe lists, gate
  dqsheet.py fix IN OUT      by edit: every item identified (the hide flags, as dqitem.py --known) and the gives (an item
             its carrier may not READY to the member who gains most; a mage scroll to the mage of its robe who can
             SCRIBE from it, a full mage giving back an item it has no use for); prints the READY list and each mage's
             SCRIBE list. READY is never by edit (the game recounts AC only on READY: seen): load OUT, then ready.
  dqsheet.py ready [SAVE]    in camp on $DISPLAY's game: presses READY in VIEW ITEMS for each ready / unready line
             (checks the row's name and YES / NO, prints VIEW's AC); SAVE: the save the game holds (default: as the gate)
  dqsheet.py waive "LINE" "REASON"   logs a reason for one verdict line (its text or a part: one line must match) in
             $DQ_LAB/waivers.tsv; the gate passes a waived line. A line whose text changes is a new line.
  dqsheet.py gate            the party gate as fight.py runs it (exit 7 refused, 0 clear)
  --foes "NAME,NAME"         (any command; or $DQ_FOES) the fight's foes, for the sword-and-board rule (the Lead,
             2026-12-23 16:01, Jeremy): the fighters READY the best one-hander and the best shield, except against
             dragons (a foe that breathes or has dragon fear: dqmon.py), where they READY the Footman's Dragonlance;
             a better one-hander another class carries goes to the fighter who lacks one. In a fight fight.py's gate
             passes the live foes; no foes given: no dragon. The gate lists a lance readied with no dragon, and sword
             and board not readied, under UNREADIED.
The run's folder: $DQ_RUN, else $DQ_LAB/runs/$LEAD_RUN (env.sh's $R). The gate's save: $DQ_SAVE; else the slot
dqstart loaded in this run (runs/<run>/loaded.json) or a slot the game wrote after it; else the newest slot.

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
import hashlib, json, os, re, shutil, struct, sys, time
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


# The ranking (Coach 39). ITEMS.DAT, 16 bytes a type, read as the Pools of Darkness reconstruction's base-item row
# (format documentation only; the DQK rows fit it: plate's AC, the hands seen, the class masks below):
#   [0] the slot (0 weapon, 1 shield, 2 body armour, 3 gauntlets, 4-8 helm .. boots, 9 a ring (two may be worn),
#       10 and up no slot: bracers, wands, potions, scrolls, arrows)   [1] hands   [6] AC: bit 7 counts toward AC,
#       the low 7 bits 50 and up set the AC base (armour 10 - (v - 50) - bonus: plate 57 -> 7, Solamnic 60 -> 10,
#       elfin chain 55, bracers 50 + their bonus), under 50 add (shield 1 + bonus)   [12] range (0 = melee)
#   [13] the classes that may READY it: mage 0x01, cleric 0x02, thief 0x04, fighter 0x08, knight 0x10 (the
#       reconstruction's druid bit), paladin and ranger 0x40 (record: long sword 0xFC, mace 0xFA, dart 0xFD,
#       quarter staff 0xFB, plate 0xDA, Gauntlets of Ogre Power 0xFC: not a cleric's; mage scrolls 0x05)
# The game refuses a READY past two hands, a second item in slots 0-8, a third ring, or the wrong class; on load it
# recounts AC, THAC0 and encumbrance from what is readied (the reconstruction's load path). An item whose byte 16
# is 0x80 or more (Gauntlets of Ogre Power, Ring of Free Action, the Dragonlance, the Mace of Disruption) adds an
# effect when READY is pressed: fix leaves those to READY in VIEW (listed), never by edit.
MASK = {'cleric': 0x02, 'knight': 0x10, 'fighter': 0x08, 'paladin?': 0x40, 'ranger?': 0x40, 'mage': 0x01,
	'thief?': 0x04}
TYPES = None


def row(r):
	global TYPES
	if TYPES is None:
		TYPES = open(os.path.join(dqitem.ROOT, 'DISK1', 'ITEMS.DAT'), 'rb').read()
	x = TYPES[16 * r[0]:16 * r[0] + 16]
	return x if len(x) == 16 else bytes(16)


def hands(r): return row(r)[1]
def slot(r): return row(r)[0]
def special(r): return r[16] > 0x7F
def mask(c): return sum(MASK.get(k, 0) for k in c['lv']) or MASK.get(c['cls'], 0)
def allowed(c, r): return bool(row(r)[13] & mask(c))
def melee(r): return slot(r) == 0 and row(r)[12] == 0
def bracers(r): return slot(r) >= 10 and row(r)[6] & 0x7F >= 50


def armour(r):
	"""AC points: 10 - the AC the item alone gives (body armour, bracers), or what it adds (shield, ring, cloak)."""
	v = row(r)[6] & 0x7F
	return (v - 50 if v >= 50 else v) + (r[8] if r[8] < 128 else r[8] - 256)


def plus(r): return r[8] if r[8] < 128 else r[8] - 256
def nm(r): return dqitem.full_name(r)


def ac_points(rs):
	"""10 - AC from what is readied, before DEX (seen on VIEW, coach3 :94, Coach 39: SIR LOIN -5 in Solamnic Plate and
	a Ring of Prot +1, -5 in Plate Mail +4 with the same ring, 5 in neither; LUNA TICK -3 with Ring of Prot +3 and
	+1 as with +3 alone): magic body armour (a bonus) voids rings, cloaks and bracers (as the reconstruction's
	magicBody); bracers are a base only with no body armour; protection does not add up: the best ring counts."""
	body = [x for x in rs if slot(x) == 2]
	magic = any(plus(x) > 0 for x in body)
	base = max([armour(x) for x in body] or [armour(x) for x in rs if bracers(x)] or [0])
	shield = max([armour(x) for x in rs if slot(x) == 1] + [0])
	prot = 0 if magic else max([armour(x) for x in rs if slot(x) == 9] + [0]) + \
		max([armour(x) for x in rs if 3 <= slot(x) <= 8 and row(x)[6] & 0x80] + [0])
	return base + shield + prot


def mu_scroll(r): return 'SCROLL' in nm(r) and row(r)[13] & 0x01 and slot(r) >= 10
def scroll_robe(r): return 'WHITE' if r[11] & 0x20 else 'RED' if r[11] & 0x10 else None


def spell_cap(c):
	"""The highest spell level a mage may SCRIBE here: one past the top base slot (the moons' extra level)."""
	return max([i + 1 for i, s in enumerate(c['mslots']) if s] + [SPELL_LV[x][1] for x in c['mem'] if x in SPELL_LV]) + 1


def scroll_new(c, r):
	return [x for x in r[14:17] if x and x not in c['known'] and SPELL_LV.get(x, ('?', 0))[0] == 'M'
		and SPELL_LV[x][1] <= spell_cap(c)]


class Plan:
	"""What fix and ready do and the verdict lists: steps on a copy of the party's items, so later steps see earlier
	ones. Each line: (kind, member, item index in the record, text); kind ready / unready / view (READY with an
	effect) / give (by edit) / info (no gate)."""
	def __init__(self, cs, foes=None):
		self.cs = cs
		self.foes = foes      # the fight's foes (names; None: not given, the rule takes no dragon)
		self.items = {c['name']: [bytearray(r) for r in c['items']] for c in cs}
		self.was = {id(r): r[10] for its in self.items.values() for r in its}   # fix writes these: READY is the game's
		self.lines = []
		for c in cs:
			for r in self.items[c['name']]:
				r[11] &= ~(dqitem.F_HIDE1 | dqitem.F_HIDE2) & 0xFF   # the plan sees what fix sees
		for c in cs:
			self.member(c)
		n = len(self.lines)
		self.trades()            # after each member's own best, so a give is a real gain
		self.scrolls()
		for c in [c for c in cs if any(w == c['name'] for k, w, i, t in self.lines[n:] if k == 'give') or
				any(t.split(' -> ')[-1].startswith(c['name']) for k, w, i, t in self.lines[n:] if k == 'give')]:
			self.member(c)
		self.sword_and_board()
		self.weapons_hurt()
		seen = set()
		self.lines = [x for x in self.lines if x[0] != 'info' or not (x[3] in seen or seen.add(x[3]))]

	def ready(self, c): return [r for r in self.items[c['name']] if r[10]]
	def in_slot(self, c, s): return [r for r in self.ready(c) if slot(r) == s]
	def hands_used(self, c): return sum(hands(r) for r in self.ready(c))
	def idx(self, c, r): return next(i for i, x in enumerate(self.items[c['name']]) if x is r)

	def add(self, kind, c, r, text): self.lines.append((kind, c['name'], self.idx(c, r) if r is not None else None, text))

	def do(self, c, r, on, why):
		r[10] = 1 if on else 0
		self.add(('view' if special(r) else 'ready') if on else 'unready', c, r,
			'%s: %s %s%s' % (c['name'], 'READY' if on else 'unready', nm(r), why))

	def ac_gain(self, c, r):
		"""AC points c gains by readying r in place of what holds its slot."""
		now = self.ready(c)
		s = slot(r)
		keep = [x for x in now if not (slot(x) == s and s in (1, 2) or bracers(r) and bracers(x))]
		if s == 9 and len([x for x in now if slot(x) == 9]) >= 2:
			return 0
		return ac_points(keep + [r]) - ac_points(now)

	def gain(self, c, r):
		"""How much c gains by readying r (None: nothing, or not allowed). Used for trades."""
		if not allowed(c, r):
			return None
		s = slot(r)
		if s == 0 and melee(r):
			w = [x for x in self.in_slot(c, 0) if melee(x)]
			if not w:
				return 1 + plus(r) if hands(r) + self.hands_used(c) <= 2 else None
			return plus(r) - plus(w[0]) if hands(w[0]) == hands(r) and plus(r) > plus(w[0]) else None
		if s == 1 and (self.in_slot(c, 1) or self.hands_used(c) + hands(r) > 2):
			return None
		if 3 <= s <= 8 and self.in_slot(c, s):
			return None
		if 'OGRE' in nm(r):
			return None if c['stats'][0][0] == 18 and c['strpc'] >= 100 else 18 - min(c['stats'][0][0], 18) + 1
		if s <= 9 or bracers(r):
			g = self.ac_gain(c, r)
			if g > 0:
				return g
			return 1 if special(r) and (s != 9 or len(self.in_slot(c, 9)) < 2) else None
		return None

	def trades(self):
		"""An item its carrier may not READY (the class mask; WRONG CLASS seen: BAND AIDA, a cleric, and the Gauntlets
		of Ogre Power) goes to the member who gains most by it."""
		for c in self.cs:
			mine = self.items[c['name']]
			for r in list(mine):
				if r[10] or (slot(r) > 9 and not bracers(r)) or allowed(c, r) or (slot(r) == 0 and not melee(r)):
					continue
				best = None
				for o in self.cs:
					if o is c or len(self.items[o['name']]) >= dqitem.MAX_ITEMS:
						continue
					g = self.gain(o, r)
					if g is not None and g > 0 and (best is None or g > best[0]):
						best = (g, o)
				if not best:
					if plus(r) > 0 or special(r):
						self.add('info', c, r, '%s: %s carried, not a %s\'s to READY, and no member gains by it' % (c['name'],
							nm(r), c['cls']))
					continue
				o = best[1]
				self.add('give', c, r, '%s: %s -> %s (a %s may not READY it; %s gains %d)' % (c['name'], nm(r), o['name'],
					c['cls'], o['name'], best[0]))
				mine.remove(r); self.items[o['name']].append(r)

	def move(self, a, r, b, why):
		self.add('give', a, r, '%s: %s -> %s (%s)' % (a['name'], nm(r), b['name'], why))
		self.items[a['name']].remove(r); self.items[b['name']].append(r)

	def scrolls(self):
		"""A mage scroll goes to a mage of its robe who can SCRIBE a spell on it: SCRIBE lists only the mage's own
		scrolls, and only those of the mage's robe (seen, coach3 :94, Coach 39: MOONSHINE, white, listed his white
		scrolls' spells, not his red ones; LUNA TICK, white, carrying red scrolls only: nothing). A mage with 16 items
		gives back one it has no use for (another robe's scroll, an item not of its class)."""
		mages = [c for c in self.cs if c['cls'] == 'mage']
		for c in self.cs:
			for r in list(self.items[c['name']]):
				if not mu_scroll(r):
					continue
				col = scroll_robe(r)
				if c in mages and col in (None, robe(c)) and scroll_new(c, r):
					continue
				def need(m):
					have = {x for y in self.items[m['name']] if mu_scroll(y) and scroll_robe(y) in (None, robe(m)) for x in y[14:17]}
					return [x for x in scroll_new(m, r) if x not in have]
				cand = [m for m in mages if m is not c and col in (None, robe(m)) and need(m)]
				if not cand:
					continue
				m = max(cand, key=lambda m: (len(need(m)), -len(self.items[m['name']])))
				if len(self.items[m['name']]) >= dqitem.MAX_ITEMS:
					junk = [x for x in self.items[m['name']] if not x[10] and x is not r and (mu_scroll(x) and not (
						scroll_robe(x) in (None, robe(m)) and scroll_new(m, x)) or slot(x) <= 9 and not allowed(m, x))]
					if not junk:
						self.add('info', c, r, '%s: %s: %s carries 16 items, none spare: make room to SCRIBE %s' % (c['name'],
							nm(r), m['name'], ', '.join(dqitem.spell(x) for x in scroll_new(m, r))))
						continue
					self.move(m, junk[0], c, 'room for a scroll; %s has no use for it' % m['name'])
				self.move(c, r, m, '%s can SCRIBE %s' % (m['name'], ', '.join(dqitem.spell(x) for x in need(m))))

	def sword_and_board(self):
		"""The Lead's rule of 2026-12-23 16:01 (Jeremy): the fighters (knight, fighter, paladin) carry sword and board,
		the best one-handed weapon and the best shield, except against dragons, where they READY the Footman's
		Dragonlance (two hands). A better one-hander a member of another class carries (MOONSHINE's Long Sword +4)
		goes to the fighter who lacks one. A dragon: a foe whose record breathes or has dragon fear (dragons())."""
		fs = [c for c in self.cs if c['cls'].rstrip('?') in FIGHTERS]
		if not fs:
			return
		drag = dragons(self.foes or [])
		why = ' (dragons in the fight: %s)' % ', '.join(drag) if drag else \
			' (sword and board: %s)' % ('no dragon in the fight' if self.foes else 'no foes given, so no dragon')

		def one(c): return [r for r in self.items[c['name']] if melee(r) and hands(r) == 1 and allowed(c, r) and
			'LANCE' not in nm(r)]

		def best1(c): return max([plus(r) for r in one(c)] + [-99])
		for c in [c for c in self.cs if c not in fs]:
			for r in list(self.items[c['name']]):
				if r[10] or not melee(r) or hands(r) != 1 or 'LANCE' in nm(r):
					continue
				want = [o for o in fs if allowed(o, r) and plus(r) > best1(o) and len(self.items[o['name']]) < dqitem.MAX_ITEMS]
				if want:
					o = min(want, key=best1)
					self.move(c, r, o, '%s lacks one; sword and board, the Lead 16:01' % o['name'])
		if self.need() and not drag:
			# a one-hander that hurts the fight's weapon-immune foes goes to the best-armoured fighter (sword and board
			# where it hurts), the donor keeping a weapon that hurts too (a lance): L10's golems, SIR the Long Sword +4
			# at AC -9, AXEL the lance, should win in 15 rounds; SIR on the lance at -5, should lose (Rematch 15 race)
			def n_hurt(x): return sum(1 for f, n in self.need() if plus(x) >= n)
			def armd(c): return (ac_points([r for r in self.items[c['name']] if allowed(c, r)]), -c['ac'])
			def hurt1(c): return max([n_hurt(r) for r in one(c)] + [0])
			for o in sorted(fs, key=armd, reverse=True):
				for d in [d for d in fs if d is not o and armd(d) < armd(o)]:
					r = max([r for r in one(d) if allowed(o, r)], key=lambda r: (n_hurt(r), plus(r)), default=None)
					if r is None or n_hurt(r) <= hurt1(o) or len(self.items[o['name']]) >= dqitem.MAX_ITEMS:
						continue
					rest = [x for x in self.items[d['name']] if x is not r and melee(x) and allowed(d, x)]
					if max([n_hurt(x) for x in rest] + [0]) < n_hurt(r):
						continue
					self.move(d, r, o, 'it hurts %s; %s is the better armoured, %s keeps a weapon that hurts too' % (
						', '.join(sorted(f for f, n in self.need() if plus(r) >= n)), o['name'], d['name']))
					break
		for c in fs:
			its = self.items[c['name']]
			lance = [r for r in its if melee(r) and 'DRAGONLANCE' in nm(r) and allowed(c, r)]
			sword = max(one(c), key=plus) if one(c) else None
			sh = [r for r in its if slot(r) == 1 and allowed(c, r)]
			shield = max(sh, key=armour) if sh else None
			if drag and lance:
				keep = [max(lance, key=plus)]
			elif drag:
				self.add('info', c, None, '%s: dragons in the fight (%s) and no Footman\'s Dragonlance carried' % (
					c['name'], ', '.join(drag)))
				continue
			else:
				keep = [x for x in (sword, shield) if x is not None]
			w = [x for x in keep if slot(x) == 0 and melee(x)]
			alt = self.hurts_more(c, w[0] if w else None)
			wy = why
			if alt:
				keep = [alt] + ([shield] if shield is not None and hands(alt) == 1 else [])
				wy = ' (hurts %s: %s; %s can\'t)' % (', '.join(sorted(f for f, n in self.need() if plus(alt) >= n)),
					'the Lead 18:50, Jeremy: a weapon that hurts the foe', nm(w[0]) if w else 'no weapon')
			for x in [x for x in self.ready(c) if (slot(x) == 0 and melee(x) or slot(x) == 1) and x not in keep]:
				self.do(c, x, False, wy)
			for x in keep:
				if not x[10]:
					self.do(c, x, True, wy)

	def need(self):
		"""[(foe, plus needed)] for the fight's foes immune to weapons under +N."""
		if not hasattr(self, '_need'):
			self._need = immune_plus(self.foes or [])
		return self._need

	def hurts_more(self, c, w):
		"""A carried melee weapon c may READY that hurts more of the fight's weapon-immune foes than w does (the most,
		then the highest plus), else None (Jeremy, the Lead 18:50: always a weapon that will hurt the enemy)."""
		nd = self.need()
		if not nd:
			return None
		def n_hurt(x): return sum(1 for f, n in nd if x is not None and plus(x) >= n)
		cand = [r for r in self.items[c['name']] if melee(r) and allowed(c, r) and n_hurt(r) > n_hurt(w)]
		return max(cand, key=lambda r: (n_hurt(r), plus(r), -hands(r))) if cand else None

	def weapons_hurt(self):
		"""Every member but the fighters (sword_and_board() has them): READY a carried weapon that hurts more of the
		fight's weapon-immune foes; a readied weapon that can't hurt one, with none carried that can, gates (a front
		liner's: cleric, thief; a mage's is INFO: a mage casts)."""
		nd = self.need()
		if not nd:
			return
		for c in self.cs:
			cl = c['cls'].rstrip('?')
			w = [x for x in self.in_slot(c, 0) if melee(x)]
			alt = None if cl in FIGHTERS else self.hurts_more(c, w[0] if w else None)
			if alt and w and cl != 'mage':
				self.do(c, w[0], False, ' (hurts %s: the Lead 18:50, a weapon that hurts the foe)' % ', '.join(
					sorted(f for f, n in nd if plus(alt) >= n)))
				if hands(alt) == 2:
					for x in self.in_slot(c, 1):
						self.do(c, x, False, ' (for %s, two hands)' % nm(alt))
				self.do(c, alt, True, ' (hurts %s: the Lead 18:50, a weapon that hurts the foe)' % ', '.join(
					sorted(f for f, n in nd if plus(alt) >= n)))
				continue
			w = [x for x in self.in_slot(c, 0) if melee(x)]
			if not w:
				continue
			cant = sorted('%s (under +%d)' % (f, n) for f, n in nd if plus(w[0]) < n)
			if cant:
				self.add('info' if cl == 'mage' else 'hurt', c, w[0], '%s: %s readied can\'t hurt %s, and no weapon '
					'carried can' % (c['name'], nm(w[0]), ', '.join(cant)))

	def member(self, c):
		its = self.items[c['name']]
		# armour, shield, bracers, cloak and rings: by the AC they add (ac_points)
		for s in (2, 'bracers', 1, 3, 4, 5, 6, 7, 8, 9, 9):
			cand = [r for r in its if not r[10] and allowed(c, r) and (bracers(r) if s == 'bracers' else slot(r) == s)]
			if s == 1 and self.hands_used(c) + 1 > 2:
				continue
			if s == 'bracers' and (c['cls'] != 'mage' or self.in_slot(c, 2)):
				continue      # never Bracers on a front liner (Jeremy): armour is the base
			best = None
			for r in cand:
				g = self.ac_gain(c, r)
				if 'OGRE' in nm(r):
					g = self.gain(c, r) or 0
				elif g <= 0 and special(r) and (s != 9 and not self.in_slot(c, s) or s == 9 and len(self.in_slot(c, 9)) < 2):
					g = 0.5     # an item with an effect (free action) for an empty place
				if g > 0 and (best is None or g > best[0]):
					best = (g, r)
			if not best:
				continue
			g, r = best
			if s in (1, 2) or s == 'bracers' or 3 <= (s if isinstance(s, int) else 0) <= 8:
				for x in [x for x in self.ready(c) if (bracers(x) if s == 'bracers' else slot(x) == s)]:
					self.do(c, x, False, ' (for %s)' % nm(r))
			self.do(c, r, True, ' (STR %s -> 18(00))' % stat(c, 0) if 'OGRE' in nm(r) else
				' (AC %d better)' % self.ac_gain(c, r) if g >= 1 and 'OGRE' not in nm(r) and r[10] == 0 else '')
		# the melee weapon: a better one of the same hands, or the best when none is readied
		w = [x for x in self.in_slot(c, 0) if melee(x)]
		cand = [r for r in its if melee(r) and not r[10] and allowed(c, r)]
		if w:
			up = [r for r in cand if hands(r) == hands(w[0]) and plus(r) > plus(w[0])]
			if up:
				n = max(up, key=plus)
				self.do(c, w[0], False, ' (for %s)' % nm(n)); self.do(c, n, True, ' (+%d against +%d)' % (plus(n), plus(w[0])))
		elif not self.in_slot(c, 0):
			fit = [r for r in cand if hands(r) + self.hands_used(c) <= 2]
			if fit:
				self.do(c, max(fit, key=lambda r: (plus(r), -hands(r))), True, ' (no weapon readied)')
		# a choice, not a gate line: a two-hander readied while a better one-hander and a shield are carried
		w = [x for x in self.in_slot(c, 0) if melee(x) and hands(x) == 2]
		one = [r for r in its if melee(r) and hands(r) == 1 and not r[10] and allowed(c, r)]
		sh = [r for r in its if slot(r) == 1 and not r[10] and allowed(c, r)]
		if w and one and sh and c['cls'].rstrip('?') not in FIGHTERS:   # the fighters: sword_and_board() decides
			o, s1 = max(one, key=plus), max(sh, key=armour)
			self.add('info', c, w[0], '%s: a choice: %s readied (two hands); carried %s and %s (+%d AC)' % (c['name'],
				nm(w[0]), nm(o), nm(s1), armour(s1)))


FIGHTERS = ('knight', 'fighter', 'paladin')
RULE_WHY = re.compile(r'\((dragons in the fight|sword and board|hurts [^)]*): ')


def dragons(foes):
	"""The foes (names, a fight's) that are dragons: a record that breathes (an ability 'breathes ...') or has dragon
	fear (dqmon.py's abilities; the Lead's 16:01 rule). A name with no record is not a dragon."""
	import dqmon
	out = []
	for f in foes:
		ks = dqmon.find(f.replace('_', ' ').strip())
		if not ks:
			continue
		r = dqmon.row(ks[0])
		if any(x['what'].startswith('breathes') or 'dragon fear' in x['what'] for x in r.get('effects', [])):
			out.append(dqmon.name(dqmon.records()[ks[0]]))
	return sorted(set(out))


def immune_plus(foes):
	"""[(foe name, the weapon plus it needs)] for the foes immune to weapons under +N (dqmon.py's immunities)."""
	import dqmon
	out = []
	for f in foes:
		ks = dqmon.find(f.replace('_', ' ').strip())
		if not ks:
			continue
		r = dqmon.row(ks[0])
		for x in r.get('immune', []):
			m = re.search(r'under \+(\d)', x)
			if m:
				out.append((r['name'], int(m.group(1))))
			elif 'without a plus' in x:
				out.append((r['name'], 1))
	return sorted(set(out))


def env_foes():
	"""The fight's foes from $DQ_FOES (names, comma separated), else None."""
	v = os.environ.get('DQ_FOES', '').strip()
	return [x.strip() for x in v.split(',') if x.strip()] or None


def gear_lines(c, plan=None):
	"""(UNREADIED lines, UNIDENTIFIED lines) for one member."""
	un, ui = [], []
	for r in c['items']:
		if r[11] & (dqitem.F_HIDE1 | dqitem.F_HIDE2):
			ui.append('%s: %s (carried as %s)' % (c['name'], nm(r), dqitem.shown_name(r)))
	if plan:
		un = [t for k, who, i, t in plan.lines if who == c['name'] and (k in ('ready', 'give', 'view', 'hurt') or
			k == 'unready' and RULE_WHY.search(t))]   # the sword-and-board rule's unready lines gate too (a lance with no dragon)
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


def robe(c):
	"""A Krynn mage's robe by alignment (the Rule book: good White, neutral Red, evil Black)."""
	return 'WHITE' if c['align'].endswith('good') else 'BLACK' if c['align'].endswith('evil') else 'RED'


def verdict(cs, need, hall, plan=None, foes=None):
	"""{head: [lines]} for LEVELS WAITING, UNREADIED, UNIDENTIFIED, SPELLS, and INFO (never gates)."""
	plan = plan or Plan(cs, foes)
	lv, un, ui, sp = [], [], [], []
	for c in cs:
		for k, n, nxt, w in next_level(c):
			if w:
				lv.append('%s: %s %d -> %d (XP %s, the next level at %s); train at %s (more than one: training gives one '
					'and drops the XP past it)' % (c['name'], k, n, n + w, format(c['xp'], ','), format(nxt, ','), hall))
		a, b = gear_lines(c, plan)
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
	for c, xs in scribe_lists(cs, plan).items():
		sp.append('%s (%s robe) could SCRIBE from scrolls carried: %s' % (c, robe([m for m in cs if m['name'] == c][0]),
			', '.join('%s (L%d)' % (dqitem.spell(x), SPELL_LV[x][1]) for x, w in xs)))
	info = [t for k, who, i, t in plan.lines if k == 'info']
	return {'LEVELS WAITING': lv, 'UNREADIED': un, 'UNIDENTIFIED': ui, 'SPELLS': sp, 'INFO': info}


def scribe_lists(cs, plan=None):
	"""{mage: [(spell id, [scroll])]}: what each mage could SCRIBE from scrolls it carries (after the plan's gives) of its
	robe (the scroll's flag 0x20 White, 0x10 Red; neither: any robe), spells not in the grimoire, up to spell_cap."""
	out = {}
	plan = plan or Plan(cs)
	for c in cs:
		if c['cls'] != 'mage':
			continue
		got = {}
		for r in plan.items[c['name']]:
			if mu_scroll(r) and scroll_robe(r) in (None, robe(c)):
				for x in scroll_new(c, r):
					got.setdefault(x, []).append(nm(r))
		if got:
			out[c['name']] = sorted(got.items(), key=lambda t: SPELL_LV[t[0]][1])
	return out


GATE = ('UNREADIED', 'UNIDENTIFIED', 'SPELLS')


def print_verdict(v, waived=()):
	print('=' * 78)
	print('VERDICT')
	for head in ('LEVELS WAITING',) + GATE:
		xs = v[head]
		print('%s: %s' % (head, 'clear' if not xs else '%d' % len(xs)))
		for x in xs:
			print('  - ' + x + ('   [waived: %s]' % waived[x] if x in waived else ''))
	if v['INFO']:
		print('INFO (no gate):')
		for x in v['INFO']:
			print('  - ' + x)


def brief(v, waived=()):
	"""The Lead's line."""
	def who(xs): return ' (%s)' % ', '.join(sorted(set(x.split(':')[0].split(' (')[0].split()[0] for x in xs))) if xs else ''
	empty = [x for x in v['SPELLS'] if 'base slots' in x]
	scribe = [x for x in v['SPELLS'] if 'could SCRIBE' in x]
	open_ = [x for h in GATE for x in v[h] if x not in waived]
	return 'party: levels waiting %d%s; unreadied %d%s; unidentified %d%s; empty spell levels %d%s; scribe lists %d%s; ' \
		'gate %s' % (len(v['LEVELS WAITING']), who(v['LEVELS WAITING']), len(v['UNREADIED']), who(v['UNREADIED']),
		len(v['UNIDENTIFIED']), who(v['UNIDENTIFIED']), len(empty), who(empty), len(scribe), who(scribe),
		'OPEN (%d lines)' % len(open_) if open_ else 'clear')


# --- the run's sheet and the waivers (the gate in fight.py reads them) ---------------------------------------------
def lab(): return os.environ.get('DQ_LAB', os.path.expanduser('~/gbr/player_lab/dq'))


def run_dir():
	"""$DQ_RUN, else $DQ_LAB/runs/$LEAD_RUN (as env.sh's $R)."""
	d = os.environ.get('DQ_RUN') or os.path.join(lab(), 'runs', os.environ.get('LEAD_RUN') or 'run')
	os.makedirs(d, exist_ok=True)
	return d


def waivers_path(): return os.path.join(lab(), 'waivers.tsv')


def waivers():
	"""{line: reason}: the lab's waivers (they last: a line that changes is a new line)."""
	out = {}
	p = waivers_path()
	if os.path.exists(p):
		for ln in open(p, encoding='utf-8'):
			f = ln.rstrip('\n').split('\t')
			if len(f) >= 4:
				out[f[2]] = f[3]
	return out


def sha(path): return hashlib.sha1(open(path, 'rb').read()).hexdigest()


def write_sheet(path, v, foes=None):
	j = dict(time=time.strftime('%Y-%m-%d %H:%M:%S'), save=os.path.abspath(path), sha1=sha(path), verdict=v,
		foes=sorted(foes) if foes else None)
	p = os.path.join(run_dir(), 'sheet.json')
	json.dump(j, open(p, 'w'), indent=1)
	return p


def source_save():
	"""(path, how): the save the party in the game came from: $DQ_SAVE; else the newest of the slot dqstart loaded in
	this run (runs/<run>/loaded.json) and any slot the game wrote after that load; else the newest slot written."""
	if os.environ.get('DQ_SAVE'):
		return os.environ['DQ_SAVE'], '$DQ_SAVE'
	sd = os.path.join(dqitem.ROOT, 'SAVE')
	slots = [os.path.join(sd, f) for f in os.listdir(sd) if f.upper().startswith('SAVGAM')] if os.path.isdir(sd) else []
	lp = os.path.join(run_dir(), 'loaded.json')
	if os.path.exists(lp):
		ld = json.load(open(lp))
		later = [f for f in slots if os.path.getmtime(f) > ld['time']]
		if later:
			f = max(later, key=os.path.getmtime)
			return f, 'saved after the load (%s)' % os.path.basename(f)
		return ld['path'], 'loaded by dqstart (slot %s)' % ld['slot']
	if slots:
		f = max(slots, key=os.path.getmtime)
		return f, 'the newest slot written (%s; no loaded.json in the run: a guess)' % os.path.basename(f)
	return None, 'no save found (set DQ_SAVE)'


def gate(foes=None):
	"""(ok, text): the party gate. Refreshes the run's sheet.json when it is not of the source save or of these
	foes (FOES: the fight's foe names, fight.py's live ones; else $DQ_FOES; else none given: the sword-and-board rule
	takes no dragon)."""
	foes = foes if foes is not None else env_foes()
	path, how = source_save()
	if not path or not os.path.exists(path):
		return False, 'PARTY GATE: %s' % how
	p = os.path.join(run_dir(), 'sheet.json')
	j = json.load(open(p)) if os.path.exists(p) else None
	if not j or j.get('sha1') != sha(path) or j.get('foes') != (sorted(foes) if foes else None):
		d = open(path, 'rb').read()
		v = verdict([read(d, m) for m in members(d)], [], HALL, foes=foes)
		write_sheet(path, v, foes)
		j = json.load(open(p))
	v, w = j['verdict'], waivers()
	open_ = [(h, x) for h in GATE for x in v[h] if x not in w]
	head = 'PARTY GATE (dqsheet, %s: %s)' % (how, path)
	if open_:
		return False, '\n'.join([head + ': REFUSED, %d lines open. Fix them (dqsheet.py fix IN OUT; READY in VIEW; '
			'SCRIBE; MEMORIZE), then save and load, or log a reason for each: dqsheet.py waive "LINE" "REASON".' % len(open_)]
			+ ['  %s: %s' % hx for hx in open_])
	warn = [] if j.get('warned') else ['  LEVELS WAITING (warning only): ' + x for x in v['LEVELS WAITING'] if x not in w]
	if warn:
		j['warned'] = True; json.dump(j, open(p, 'w'), indent=1)     # once a sheet
	return True, '\n'.join([head + ': clear' + (' (%d waived)' % sum(x in w for h in GATE for x in v[h]))] + warn)


def cmd_waive(a):
	if len(a) != 2 or not a[1].strip():
		print('usage: dqsheet.py waive "LINE (or a part of one)" "REASON"'); return 2
	p = os.path.join(run_dir(), 'sheet.json')
	if not os.path.exists(p):
		print('no sheet in %s: run dqsheet.py SAVE first' % run_dir()); return 4
	v = json.load(open(p))['verdict']
	hit = [x for h in GATE + ('LEVELS WAITING',) for x in v[h] if a[0] == x] or \
		[x for h in GATE + ('LEVELS WAITING',) for x in v[h] if a[0].lower() in x.lower()]
	if len(hit) != 1:
		print('%d lines of the sheet match %r%s' % (len(hit), a[0], ':\n  ' + '\n  '.join(hit) if hit else '')); return 4
	with open(waivers_path(), 'a', encoding='utf-8') as o:
		o.write('%s\t%s\t%s\t%s\n' % (time.strftime('%Y-%m-%d %H:%M'), os.environ.get('LEAD_RUN', ''), hit[0],
			a[1].replace('\t', ' ').replace('\n', ' ')))
	print('waived (%s): %s' % (waivers_path(), hit[0]))
	return 0


# --- fix ---------------------------------------------------------------------------------------------------------------
def cmd_fix(a):
	if len(a) != 2 or os.path.abspath(a[0]) == os.path.abspath(a[1]):
		print('usage: dqsheet.py fix IN OUT (OUT another file)'); return 2
	d = open(a[0], 'rb').read()
	ms = members(d)
	cs = [read(d, m) for m in ms]
	plan = Plan(cs, env_foes())
	out = bytearray(d[:ms[0][0]])
	for (o, name, cnt, end), c in zip(ms, cs):
		its = plan.items[c['name']]
		head = bytearray(d[o:o + ITEMS_AT])
		head[dqitem.CNT_A] = head[dqitem.CNT_B] = len(its)
		out += head + b''.join(bytes(r[:10]) + bytes([plan.was[id(r)]]) + bytes(r[11:]) for r in its) + \
			d[o + ITEMS_AT + ISZ * cnt:end]
	out += d[ms[-1][3]:]
	if len(out) != len(d):
		raise SystemExit('fix: the buffer changed size (%d -> %d): nothing written' % (len(d), len(out)))
	open(a[1], 'wb').write(out)
	ids = sum(1 for c in cs for r in c['items'] if r[11] & (dqitem.F_HIDE1 | dqitem.F_HIDE2))
	print('%s -> %s: %d items identified, %d given' % (a[0], a[1], ids, sum(k == 'give' for k, w, i, t in plan.lines)))
	for k, who, i, t in plan.lines:
		if k in ('give', 'info', 'hurt'):
			print('  %-5s %s' % (k, t))
	rd = [t for k, w, i, t in plan.lines if k in ('ready', 'unready', 'view')]
	if rd:
		print('READY in the game (load OUT, then `dqsheet.py ready` in camp presses these; never by edit: the game '
			'recounts AC only on READY, and an item with an effect adds it only then):')
		for t in rd:
			print('  ' + t)
	for who, xs in scribe_lists(cs, plan).items():
		print('SCRIBE %s: %s' % (who, ', '.join('%s (L%d)' % (dqitem.spell(x), SPELL_LV[x][1]) for x, w in xs)))
	mi, mo = re.search(r'SAVGAM(.)\.QSV$', a[0], re.I), re.search(r'SAVGAM(.)\.QSV$', a[1], re.I)
	if mi and mo:
		vi = os.path.join(os.path.dirname(a[0]), 'VAULT%s.DAT' % mi.group(1).upper())
		vo = os.path.join(os.path.dirname(a[1]) or '.', 'VAULT%s.DAT' % mo.group(1).upper())
		if os.path.exists(vi) and os.path.abspath(vi) != os.path.abspath(vo):
			shutil.copy(vi, vo); print('vault copied: %s' % vo)
	return 0


def cmd_ready(a):
	"""Press READY in VIEW ITEMS for the plan's ready / unready lines, in camp, on $DISPLAY's game; the save the
	game holds: SAVE, else source_save(). Each step checks the row's name, the YES / NO after, and reads VIEW's AC."""
	import dqcamp, fight
	path, how = (a[0], 'given') if a else source_save()
	d = open(path, 'rb').read()
	cs = [read(d, m) for m in members(d)]
	plan = Plan(cs, env_foes())
	if any(k == 'give' for k, w, i, t in plan.lines) or any(r[11] & 6 for c in cs for r in c['items']):
		print('%s: items to give or identify first: dqsheet.py fix IN OUT, load OUT, then ready' % path); return 4
	steps = [(who, i, k, t) for k, who, i, t in plan.lines if k in ('ready', 'unready', 'view')]
	if not steps:
		print('%s (%s): nothing to READY' % (path, how)); return 0
	m = fight.Mem()
	press = dqcamp.press
	for n in range(6):
		t, bar, box = dqcamp.look()
		if bar.startswith('VIEW MAGIC'): break
		press('e' if bar.startswith('AREA ') or bar.split()[-1:] == ['EXIT'] else 'Escape')
	else:
		print('STOP: not in camp (the bar: %s)' % bar); return 3
	fails = 0
	for who, i, k, t in steps:
		c = [x for x in cs if x['name'] == who][0]
		r = plan.items[who][i]
		dqcamp.select(m, who)
		t1, bar, box = press('v')
		t1, bar, box = press('i')
		rows = [s.strip() for y, s, _ in t1 if 40 <= y < 40 + 8 * 16]
		want = dqitem.shown_name(r)
		if i >= len(rows) or want not in rows[i]:
			print('STOP: %s row %d reads %r, not %s' % (who, i + 1, rows[i] if i < len(rows) else '', want)); return 3
		if i:
			press(*sum([['Down', 'wait=0.15'] for _ in range(i)], []))
		t1, bar, box = press('r', hold=0.2)
		row_ = [s.strip() for y, s, _ in t1 if y == 40 + 8 * i]
		msg = bar if not bar.startswith('RDY') else ''
		ok = row_ and row_[0].startswith('YES' if k != 'unready' else 'NO')
		press('e'); t1, bar, box = dqcamp.look()
		ac = [s.split()[2] for y, s, _ in t1 if s.strip().startswith('ARMOR CLASS')]
		print('%s %s%s (VIEW AC %s)' % ('done' if ok else 'NOT DONE', t, (': ' + msg) if msg else '', ac[0] if ac else '?'))
		fails += not ok
		press('e')
	print('now SAVE (dqc save SLOT NAME): the gate reads the newest save' if not fails else '%d steps not done' % fails)
	return 0 if not fails else 3


HALL = "a Training Hall (from Luminari, the nearest: the Hamlet of Hizden's, cluebook loc 2)"


def main(a):
	if a and a[0] == 'fix':
		return cmd_fix(a[1:])
	if a and a[0] == 'waive':
		return cmd_waive(a[1:])
	if a and a[0] == 'ready':
		return cmd_ready(a[1:])
	if '--foes' in a:
		i = a.index('--foes'); os.environ['DQ_FOES'] = a[i + 1]; a = a[:i] + a[i + 2:]
	if a and a[0] == 'gate':
		ok, t = gate(); print(t); return 0 if ok else 7
	need = []; hall = HALL
	mode = 'brief' if a and a[0] == 'brief' else 'verdict' if '--brief' in a else 'sheet'
	a = [x for x in a if x not in ('--brief',)][1 if mode == 'brief' else 0:]
	while '--need' in a:
		i = a.index('--need'); need.append(a[i + 1]); a = a[:i] + a[i + 2:]
	if '--hall' in a:
		i = a.index('--hall'); hall = a[i + 1]; a = a[:i] + a[i + 2:]
	if not a:
		print(__doc__); return 2
	d = open(a[0], 'rb').read()
	cs = [read(d, m) for m in members(d)]
	v = verdict(cs, need, hall, foes=env_foes())
	w = waivers()
	if not need:
		write_sheet(a[0], v, env_foes())    # the gate's copy (a --need sheet is the plan's, not the gate's: not written)
	if mode == 'brief':
		print(brief(v, w))
	else:
		if mode == 'sheet':
			for c in cs:
				if len(a) < 2 or c['name'].upper().startswith(a[1].upper()):
					sheet(c)
		print_verdict(v, w)
	return 3 if any(x not in w for h in GATE for x in v[h]) or v['LEVELS WAITING'] else 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
