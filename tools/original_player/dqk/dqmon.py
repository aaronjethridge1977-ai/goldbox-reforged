#!/usr/bin/env python3
"""dqmon.py: The Dark Queen of Krynn's monster manual from the game's own records (Rematch 12; the Lead's directive of
2026-12-23 15:46, Jeremy: "We need to build our own 'monster manual' ... It would have allowed us to say 'that fight
should not have been lost' definitively").

  dqmon.py dump ID...        a record's decoded bytes (ID 1-based, as mon.py)
  dqmon.py row ID|NAME       one monster's row (JSON)
  dqmon.py table [--md]      every record's row (the manual's table; --md as docs/strategy/darkqueen-monsters.md)
  dqmon.py find NAME         the records whose name holds NAME
  dqmon.py id GID...         the record the game loads for an ECL id (LOAD_MON's), and its row

MONCHA.GLB (DISK2): 'HLIBO9' header; word at 8 = the record count; from 0x14 one dword offset a record. A record
is a big-endian word (its decoded size) then an RLE stream: a byte n < 0x80 copies the next n+1 bytes, n >= 0x80
repeats the next byte 257-n times (mon.py's 256-n and 4-byte skip lose bytes and shift each record differently:
every record decodes to exactly its size word only with this reading; Rematch 12). The decoded record is the
member record dqsheet.py reads (the name at +104): the offsets below are dqsheet's.
**The game's ids are not the record numbers** (Rematch 15): the dword at 0x10 points to a table (0x1A0): a word count
(98), then (game id, record) word pairs. Ids 1-72 are their records; past that the game skips ids (75, 79, 80, 95-111):
73 -> 72 SALAMANDER, 77 -> 75 AURAK, 82 -> 78 BLUE DRAGON, 88-91 -> 84-87 the enchanted kapak to aurak, 112-119 -> the
NPCs. The ECL's LOAD_MON takes game ids (game_ids(), by_id()). Checked on three fights seen in play: Crysia loc 7
(6:AC48, table row 3: 77 x6, 81 x7, 78 x5; seen 6 auraks, 7 sivaks, 4 bozaks: Player 490), Crysia 4 (row 2: 77 x7,
81 x5, 78 x4; seen 7 auraks, 4 sivaks, 2-3 bozaks), Caergoth (3:8C11, 82 x2 + 83 x1; seen 2 blue and a green: Players
470, 479). This file's numbers (dump, row, table) stay the record numbers.
"""
import json, os, struct, sys

ROOT = os.environ.get('DQ_ROOT', os.path.expanduser('~/gbr/player_lab/dqroot'))


def _glb():
	return open(os.path.join(ROOT, 'DISK2', 'MONCHA.GLB'), 'rb').read()


def _dec(b):
	o, i = bytearray(), 0
	while i < len(b):
		c = b[i]; i += 1
		if c < 0x80:
			o += b[i:i + c + 1]; i += c + 1
		else:
			o += bytes([b[i]]) * (257 - c); i += 1
	return bytes(o)


_R = None
def records():
	global _R
	if _R is None:
		d = _glb(); n = struct.unpack_from('<H', d, 8)[0]
		offs = [struct.unpack_from('<I', d, 0x14 + 4 * i)[0] for i in range(n)] + [len(d)]
		_R = {}
		for k in range(1, n + 1):
			raw = d[offs[k - 1]:offs[k]]
			if len(raw) < 3:
				continue
			r = _dec(raw[2:])
			size = raw[0] * 256 + raw[1]
			assert len(r) == size, (k, len(r), size)
			_R[k] = r
	return _R


def name(r): return r[104:120].split(b'\0')[0].decode('latin1')


_G = None
def game_ids():
	"""{game id (the ECL's LOAD_MON): record number}, from the table the dword at 0x10 points to."""
	global _G
	if _G is None:
		d = _glb(); t = struct.unpack_from('<I', d, 0x10)[0]; n = struct.unpack_from('<H', d, t)[0]
		_G = dict(struct.unpack_from('<HH', d, t + 2 + 4 * i) for i in range(n))
	return _G


def by_id(gid):
	"""The record number the game loads for game id gid, or None (an id the table lacks)."""
	return game_ids().get(int(gid))


# The ability entries (+414 the count, then 5 bytes each: id, rounds, 0, caster level, 0; level 0xFF = for good).
# Meanings in our words. Tags: *code* = the id's meaning in the Gold Box effect numbering as Talonius' Pools of
# Darkness reconstruction gives it (read for the numbering only), and it fits every DQK record that carries it (each
# dragon colour has its own breath id; the wraith drains one level, the spectre and vampires two); *seen* = seen in
# our DQK fights; *rule* = DQK's own id (past PoD's list): the meaning is the AD&D / Krynn rule for its carriers,
# not read from the game (these carry a '?').
FX = {
	6: ('immune to electricity', 'code'), 7: ("a gnome's to-hit bonus", 'code'), 8: ('protection from evil', 'code'),
	20: ('resists fire', 'code'), 24: ('sees invisible', 'code'), 26: ("a dwarf's to-hit bonus", 'code'),
	47: ("a dwarf's bonus against giants", 'code'), 48: ("a gnome's bonus against large monsters", 'code'),
	56: ('invisible', 'code'), 60: ('hit only by weapons +3 or better', 'code'),
	64: ('poison: its hit kills unless the target saves', 'code'),
	66: ('half damage from cutting and piercing weapons', 'code'), 67: ('half damage from crushing weapons', 'code'),
	70: ('confusion gaze', 'code'), 73: ('immune to dragon breath', 'code'), 76: ('immune to disease', 'code'),
	79: ("the iron golem's immunity (to most magic; the details not read)", 'code'),
	81: ('half damage from weapons under +3', 'code'),
	84: ('breathes fire (red)', 'code'), 85: ('breathes frost (white)', 'code'), 86: ('poison, save at -2 or die', 'code'),
	88: ('paralysing touch', 'code'), 90: ('breathes gas (green)', 'code'), 91: ('breathes lightning (blue)', 'code'),
	92: ('immune to fear', 'code'), 93: ('immune to fire', 'code'), 94: ('CON bonus on poison saves', 'code'),
	95: ('resists sleep and charm 90%', 'code'), 96: ('breathes acid (black)', 'code'),
	97: ('CON bonus on spell saves', 'code'), 98: ('immune to cold', 'code'), 100: ('dragon fear (an aura)', 'code'),
	101: ('drains one level a hit', 'code'), 102: ('drains two levels a hit', 'code'),
	103: ('immune to weapons without a plus', 'code'), 108: ('its hits burn for 2d6 more', 'code'),
	117: ("the beholder's eye rays (death, disintegrate, stone, wounds, fear, slow, sleep); spells did nothing to it",
		'seen'),
	121: ('fire touch', 'code'), 125: ('immune to weapons under +2', 'code'), 126: ('immune to gaze attacks', 'code'),
	124: ('? a vampire trait (regeneration by the rule)', 'rule'),
	132: ("? the ghast's stench", 'rule'), 137: ("? the ghast's paralysing touch", 'rule'),
	133: ('? a fire minion trait', 'rule'), 134: ('? a fire minion trait', 'rule'), 135: ('? a fire minion trait', 'rule'),
	138: ('? a skeleton / zombie trait', 'rule'), 141: ('? undead: immune to sleep, charm, hold', 'rule'),
	143: ('? undead: turnable', 'rule'), 150: ('? a water creature', 'rule'),
	151: ("? the aurak's death throes", 'rule'), 152: ("? the aurak's fire bolts", 'rule'),
	154: ("? the bozak's bones burst when it dies", 'rule'), 156: ("? the kapak's acid pool when it dies", 'rule'),
	158: ('? a zombie / mummy trait', 'rule'), 159: ('? a zombie trait', 'rule'), 161: ('? a fireshadow trait', 'rule'),
	165: ('? chromatic dragon', 'rule'), 168: ("? the mummy's fear", 'rule'), 169: ("? the mummy's rotting disease", 'rule'),
	170: ('? a mummy trait', 'rule'), 171: ('? a mummy trait', 'rule'),
	173: ("? the mound's engulf", 'rule'), 174: ('? the mound: lightning makes it grow', 'rule'),
	175: ('? the mound: half damage from weapons (halving seen in Gateway)', 'rule'), 176: ('? a mound trait', 'rule'),
	180: ("? the death dragon's breath", 'rule'), 181: ('? regenerates', 'rule'),
	182: ('? explodes when it dies', 'rule'), 183: ('? a gas spore trait', 'rule'), 184: ('? a gas spore trait', 'rule'),
	186: ('? splits when hit', 'rule'), 187: ('? turns to stone when it dies (weapons stick)', 'rule'),
	188: ("? the bozak's bones burst when it dies", 'rule'), 189: ("? takes its killer's shape", 'rule'),
	191: ("? the aurak's death throes", 'rule'), 192: ('? a bakali trait', 'rule'), 193: ('? acid', 'rule'),
	195: ("? the gorgon's petrifying breath", 'rule'), 197: ('? a fireshadow trait', 'rule'),
	198: ('? a fireshadow trait', 'rule'), 199: ("? the kapak's paralysing poison", 'rule'),
	201: ('? a fireshadow trait', 'rule'), 202: ("? Baldric's breath", 'rule'), 204: ("? the sea dragon's breath", 'rule'),
	205: ('? a disir trait', 'rule'), 206: ('? a disir trait', 'rule'), 208: ("? the squid's grip", 'rule'),
	209: ("? the eye of the deep's gaze", 'rule'), 210: ('? chromatic dragon', 'rule'),
	211: ("? the anemone's paralysing sting", 'rule'), 212: ('? an anemone trait', 'rule'), 213: ('? chromatic dragon', 'rule'),
	1: ('bless', 'code'), 9: ('protection from good', 'code'), 10: ('resists cold', 'code'), 17: ('shield', 'code'),
	28: ('mirror images', 'code'), 41: ('protection from missiles', 'code'), 49: ('prayer', 'code'),
	54: ('fire shield (cold)', 'code'), 57: ('globe of invulnerability', 'code'), 112: ('fire shield', 'code'),
	122: ('iron skin', 'code'), 123: ('mind blank', 'code'),
}
# Immunity and halving in plain words, from the ids.
IMMUNE = {6: 'electricity', 60: 'weapons under +3', 73: 'dragon breath', 92: 'fear', 93: 'fire', 98: 'cold',
	103: 'weapons without a plus', 125: 'weapons under +2', 126: 'gaze', 117: 'spells (seen)', 79: 'most magic',
	76: 'disease'}
HALF = {66: 'cutting and piercing weapons', 67: 'crushing weapons', 81: 'weapons under +3',
	175: 'weapons (? the mound)'}
CLASSN = {0: 'cleric', 1: 'knight', 2: 'fighter', 3: 'paladin', 4: 'ranger', 5: 'mage', 6: 'thief'}


def _s(b): return b - 256 if b > 127 else b


def row(k):
	"""One monster's row: every field read from its record (offsets: dqsheet's member record)."""
	import dqitem
	r = records()[k]
	at = [(r[179] / 2, r[181], r[183], _s(r[185])), (r[180] / 2, r[182], r[184], _s(r[186]))]
	ns, ni = r[414], r[415]
	fx, buffs = [], []
	for i in range(ns):
		e = r[416 + 5 * i:421 + 5 * i]
		m, tag = FX.get(e[0], ('? id %d' % e[0], 'rule'))
		if e[3] == 0xFF:
			fx.append(dict(id=e[0], what=m, tag=tag))
		else:
			buffs.append(dict(id=e[0], what=m, rounds=e[1], level=e[3], tag=tag))
	o = 416 + 5 * ns
	its = [r[o + 17 * i:o + 17 * i + 17] for i in range(ni)]
	items = [dqitem.full_name(x) + ('' if x[10] else ' (not readied)') for x in its]
	ids = {f['id'] for f in fx}
	ac = 60 - r[187]
	# Armed monsters: the record holds AC 10 and a 1d2 fist; the fight counts what is readied (as for a member:
	# dqsheet's ac_points; a weapon's dice against man-sized targets are ITEMS.DAT [9]d[10], against large [2]d[3]).
	import dqsheet
	rd = [x for x in its if x[10]]
	if any(dqsheet.slot(x) in (1, 2) or 3 <= dqsheet.slot(x) <= 9 for x in rd):
		ac = min(ac, 10 - dqsheet.ac_points(rd))
	wpn = [x for x in rd if dqsheet.slot(x) == 0 and dqsheet.row(x)[12] == 0]
	if wpn and at[0][1:3] == (1, 2):
		t = dqsheet.row(wpn[0]); at[0] = (at[0][0], t[9], t[10], at[0][3] + dqsheet.plus(wpn[0]))
	return dict(id=k, name=name(r), xp=struct.unpack_from('<H', r, 84)[0], hd=r[145], hp=r[137], ac=ac,
		thac0=60 - r[135], attacks=[dict(n=a[0], dice='%dd%d%s' % (a[1], a[2], ('%+d' % a[3]) if a[3] else ''),
			avg=a[1] * (a[2] + 1) / 2 + a[3]) for a in at if a[0] and a[1]],
		undead=r[92], move=r[144], size=r[138] & 0x7F, saves=list(r[139:144]), cls=CLASSN.get(r[90], str(r[90])),
		levels=[x for x in r[160:172] if x], items=items, spells=[dqitem.spell(x) for x in r[206:290] if x],
		effects=fx, buffs=buffs, immune=[IMMUNE[i] for i in sorted(ids) if i in IMMUNE],
		half=[HALF[i] for i in sorted(ids) if i in HALF])


def find(nm):
	"""Record ids by name: exact first, else the names holding it."""
	R = records(); nm = nm.upper()
	ex = [k for k, r in R.items() if name(r) == nm]
	return ex or [k for k, r in R.items() if nm in name(r)]


MD_HEAD = """# The Dark Queen of Krynn: the monster manual

Generated by `tools/original_player/dqk/dqmon.py table --md` from the game's own records (MONCHA.GLB; Rematch 12,
the Lead's directive of 2026-12-23 15:46). Rebuild it with that command; don't edit the table by hand. The damage
race that uses it: `dqrace.py` (same folder).

**How to read it.** Every number is read from the record (*record*): XP, HD (the level byte), HP (the record's own:
the fight uses it, seen for the beholder 75, gorgon 36, umber hulk 47, fire elemental 72), AC (the record's; the AIM
panel showed the same for those four: *seen*), THAC0 (60 minus the stored byte), attacks a round (count x dice; a
1d2 with items means its weapon decides), movement, size code (1 for every human record; higher the larger ones),
saves (paralysis-poison-death, petrification, rod-staff-wand, breath, spell). **Rear AC:** not in the record; DQK's
rear rule not read yet (Gateway's mound fought at -4 in front and its record's 0 from behind). **Magic resistance:**
no field found; what magic can't do comes from the abilities.
**Abilities** are the record's ability ids with their meaning and its tag: *code* (the Gold Box effect numbering,
as the Pools of Darkness reconstruction gives it; it fits every carrier here), *seen* (seen in our DQK fights),
*rule* (DQK's own id past that list: the AD&D / Krynn rule for its carriers, a guess, marked '?').
**Starts with:** spells already on it when the fight begins (rounds left).

"""


def md():
	R = records()
	out = [MD_HEAD, '| # | Monster | XP | HD | HP | AC | THAC0 | Attacks a round | Move | Size | Saves | Immune / half |'
		' Abilities | Starts with | Spells memorized | Items |', '|' + '---|' * 16]
	for k in R:
		w = row(k)
		if not w['hp']:
			continue
		att = ', '.join('%g x %s' % (a['n'], a['dice']) for a in w['attacks']) or '-'
		imm = []
		if w['immune']: imm.append('immune: ' + ', '.join(w['immune']))
		if w['half']: imm.append('half: ' + ', '.join(w['half']))
		fx = '; '.join('%s (*%s*)' % (f['what'], f['tag']) for f in w['effects']) or '-'
		bf = '; '.join('%s %d rd' % (b['what'], b['rounds']) for b in w['buffs']) or '-'
		out.append('| %d | %s | %d | %d | %d | %d | %d | %s | %d | %d | %s | %s | %s | %s | %s | %s |' % (
			k, w['name'], w['xp'], w['hd'], w['hp'], w['ac'], w['thac0'], att, w['move'], w['size'],
			' '.join(map(str, w['saves'])), '; '.join(imm) or '-', fx, bf, ', '.join(w['spells']) or '-',
			', '.join(w['items']) or '-'))
	return '\n'.join(out) + '\n'


def main(a):
	if not a:
		print(__doc__); return 2
	R = records()
	if a[0] == 'dump':
		for x in a[1:]:
			r = R[int(x)]; print(x, name(r), len(r))
			for j in range(0, len(r), 16):
				if any(r[j:j + 16]):
					print('  %03x %3d  %s' % (j, j, r[j:j + 16].hex(' ')))
		return 0
	if a[0] == 'find':
		for k, r in R.items():
			if a[1].upper() in name(r):
				print(k, name(r))
		return 0
	if a[0] == 'id':
		for x in a[1:]:
			k = by_id(x)
			print('id %s: %s' % (x, 'no record (the table lacks it)' if k is None else 'record %d %s %s' % (
				k, name(R[k]), json.dumps(row(k)))))
		return 0
	if a[0] == 'row':
		for x in a[1:]:
			for k in ([int(x)] if x.isdigit() else find(x)):
				print(json.dumps(row(k)))
		return 0
	if a[0] == 'table':
		if '--md' in a:
			sys.stdout.write(md()); return 0
		for k in R:
			w = row(k)
			print('%2d %-16s xp %5d hd %2d hp %3d ac %3d thac0 %3d  %-28s %s' % (k, w['name'], w['xp'], w['hd'],
				w['hp'], w['ac'], w['thac0'], ', '.join('%g x %s' % (t['n'], t['dice']) for t in w['attacks']),
				'; '.join(w['immune'] + ['half ' + h for h in w['half']])))
		return 0
	print(__doc__); return 2


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
