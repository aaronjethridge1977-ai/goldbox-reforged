#!/usr/bin/env python3
"""uasheet.py: the party from an Unlimited Adventures save (HEIRS.DSN/SAVE/SAVGAMx.CSV) or from the running game's
RAM (Coach 45; dqsheet's shape). Names (items, spells, classes, races, alignments) are read from the game's own
CKIT.EXE at run time.

  uasheet.py [SLOT]                 the party: class and levels, HP now / max, AC, THAC0, XP, money, items, spells
                                    (SLOT a letter A-J or a path; default the newest save)
  uasheet.py show SLOT MEMBER       one member in full: stats, saves, damage, items (VIEW's name and the full name,
                                    bonus, readied, hidden words), spells in memory, effects (raw)
  uasheet.py items SLOT [MEMBER]    every item, by member
  uasheet.py ram                    the party from RAM (the live game): name, HP now / max, AC, THAC0
  uasheet.py item N                 treasure item N (as the book's 'items 96 233' give them: ITEM.DAT record N-1)
  uasheet.py gate [SLOT]            the party gate (dqsheet's shape; uafight's aim / cast / use / do run it): exit 7 while
                                    DOWN, UNIDENTIFIED or UNREADIED hold a line with no reason logged; HURT warns only
                                    (SLOT: default $UA_SAVE, else the newest slot written)
  uasheet.py waive "LINE" "REASON"  log a reason for a gate line ($UA_LAB/waivers.tsv; a changed line is a new line)
MEMBER: a name or its start, any case.

The record (seen in coach_ua, Coach 45: the save's bytes against VIEW, CAST and the camp list for seven members; HP
now confirmed by an edit: 78 -> 70 at name+299 gave VIEW's HIT POINTS 70/78). The records follow one another from
byte 1039 (the member count at 1037); a record is 398 bytes (the name at +96), then its items (the count at
name+97), 18 bytes each, then its effects (a list of 10-byte entries, the last 4 a far pointer to the next; the
record's +4 points to the first, null when none), then the next record. RAM keeps the same 398-byte records in a
chain (+0 the far pointer to the next). Offsets from the name:
  -28 XP (4)   -20 platinum   -18 gems   -16 jewelry   -14 age   -10 encumbrance (2 each)   -8 race   -7 class
  -4 sex (1 female)   -3 alignment   +16 the six stats, now / max each   +28 exceptional strength (now / max)
  +33 HP max   +35..+39 saves   +40 base movement   +41 level   +56+k the level in class k-5 (cleric 0, fighter 2,
  paladin 3, ranger 4, magic-user 5, thief 6)   +97 the item count   +102 the spells in memory (1-based into
  CKIT's spell table, 0 ends)   +288 THAC0 (60 - x)   +289 AC (60 - x)   +293 / +295 / +297 damage dice, sides,
  bonus (Barbarus 1D8+4 as VIEW)   +299 HP now   +300 movement now (VIEW's, encumbered)
An item (as ITEM.DAT's records): [0] type, [1] [2] [3] name words shown [3] [2] [1], [4-5] weight, [6-7] value,
[8] bonus, [10] readied (1 = YES), [11] 0x04 hides word [1], 0x02 hides word [2] (until identified), [13] quantity.
Settings: uacore.py (UA_ROOT).
"""
import glob, os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u

FIRST, COUNT_AT, REC, ISZ, ESZ, PRE = 1039, 1037, 398, 18, 10, 96
CLASS_K = {0: 'cleric', 2: 'fighter', 3: 'paladin', 4: 'ranger', 5: 'magic-user', 6: 'thief'}
_exe = None; _tabs = {}


def exe():
	global _exe
	if _exe is None: _exe = open(os.path.join(u.ROOT, 'CKIT.EXE'), 'rb').read()
	return _exe


def _cstr(o):
	e = exe(); return e[o:e.index(b'\0', o)].decode('latin1')


def far_table(names, n):
	"""The far-pointer table in CKIT.EXE whose first entries point to NAMES (three strings in a row): found by the
	strings' distances, so no offset is kept here. [''] + N strings, 1-based."""
	key = (names[0], n)
	if key in _tabs: return _tabs[key]
	e = exe(); fs = []; at = 0
	for x in names: at = e.find(b'\0' + x.encode() + b'\0', at) + 1; fs.append(at)
	d1, d2 = fs[1] - fs[0], fs[2] - fs[0]
	occ = []; i = e.find(b'\0' + names[0].encode() + b'\0')
	while i >= 0: occ.append(i + 1); i = e.find(b'\0' + names[0].encode() + b'\0', i + 1)
	cands = []
	for p in range(0, len(e) - 12):
		o1, s1, o2, s2, o3, s3 = struct.unpack_from('<HHHHHH', e, p)
		if not (s1 and s1 == s2 == s3 and o2 - o1 == d1 and o3 - o1 == d2): continue
		for f in occ:	# the strings may stand twice in the EXE: the copy the table points to reads all three
			base = f - o1
			if _cstr(base + o2) != names[1] or _cstr(base + o3) != names[2]: continue
			out = []; score = 0
			for k in range(n):
				o, sg = struct.unpack_from('<HH', e, p + 4 * k)
				good = sg == s1 and 0 < base + o < len(e)
				score += good and e[base + o - 1] == 0	# a whole string (the linker shares tails: Invisibility)
				out.append(_cstr(base + o) if good else '?')
			cands.append((score, out))
	if cands:	# several tables start with the same three names: the one whose entries most often start a string
		_tabs[key] = [''] + max(cands, key=lambda c: c[0])[1]; return _tabs[key]
	sys.exit('uasheet: the table of %s not found in CKIT.EXE' % ', '.join(names))


def words(): return far_table(('Battle Axe', 'Hand Axe', 'Club'), 125)		# word 1 Battle Axe ... 0x6F +1 (seen)
def spells(): return far_table(('Bless', 'Curse', 'Cure Light Wounds'), 120)


def run_list(first, n):
	"""N strings in a row from FIRST (CKIT's plain lists: classes, races, alignments)."""
	e = exe(); o = e.find(b'\0' + first.encode() + b'\0') + 1; out = []
	for k in range(n): s = _cstr(o); out.append(s); o += len(s) + 1
	return out


def word(w):
	ws = words(); return ws[w] if 0 < w < len(ws) else ('word%d' % w if w else '')


def full_name(r): return ' '.join(word(x) for x in (r[3], r[2], r[1]) if x).upper()


def shown_name(r):
	parts = [word(r[3]) + ('s' if r[13] > 1 else '')]
	if r[2] and not r[11] & 0x02: parts.append(word(r[2]))
	if r[1] and not r[11] & 0x04: parts.append(word(r[1]))
	n = ' '.join(p for p in parts if p).upper()
	return ('%d %s' % (r[13], n)) if r[13] > 1 else n


def u16(d, o): return struct.unpack_from('<H', d, o)[0]


def member(d, o):
	"""The record at O (its 398 bytes, then its items and effects, as in the save)."""
	n = o + PRE; r = d
	cls = run_list('Cleric', 15); races = run_list('Elf', 6); al = run_list('Lawful Good', 9)
	lv = {CLASS_K.get(k - 5, 'class%d' % (k - 5)): r[n + 56 + k] for k in range(5, 16) if r[n + 56 + k]}
	mem = []
	for x in r[n + 102:n + 102 + 120]:
		if not x: break
		mem.append(x)
	c = dict(off=o, name=r[n:n + 16].split(b'\0')[0].decode('latin1'), xp=struct.unpack_from('<I', r, n - 28)[0],
		plat=u16(r, n - 20), gems=u16(r, n - 18), jewel=u16(r, n - 16), age=u16(r, n - 14), enc=u16(r, n - 10),
		race=races[r[n - 8]] if r[n - 8] < 6 else 'race%d' % r[n - 8], cls=cls[r[n - 7]] if r[n - 7] < 15 else 'class%d' % r[n - 7],
		sex='female' if r[n - 4] else 'male', align=al[r[n - 3]] if r[n - 3] < 9 else '?', lv=lv,
		stats=[(r[n + 16 + 2 * k], r[n + 17 + 2 * k]) for k in range(6)], strpc=r[n + 28], hpmax=r[n + 33],
		saves=list(r[n + 35:n + 40]), move=r[n + 40], level=r[n + 41], mem=mem, thac0=60 - r[n + 288], ac=60 - r[n + 289],
		dmg=(r[n + 293], r[n + 295], r[n + 297]), hp=r[n + 299], movenow=r[n + 300], count=r[n + 97], status=r[n - 2])
	return c


STATUS = {0: 'OKAY', 1: 'ANIMATED', 2: 'TEMPGONE', 3: 'RUNNING', 4: 'UNCONSCIOUS', 5: 'DYING', 6: 'DEAD', 7: 'STONED',
	8: 'GONE'}	# the byte at name-2, as in combat (DQK's numbers; seen in a save: DEAD 6 after a snake's poison, Coach 46)


def status_s(c): return STATUS.get(c['status'], 'status%d' % c['status'])


def members(d):
	"""[member] walked from byte 1039; each record's end from its item count and its effects list."""
	out = []; o = FIRST
	for i in range(d[COUNT_AT] if 0 < d[COUNT_AT] <= 8 else 8):
		if o + REC > len(d): break
		nm = d[o + PRE:o + PRE + 16].split(b'\0')[0]
		if not nm or not all(32 <= ch < 127 for ch in nm): break
		c = member(d, o); e = o + REC
		c['items'] = [d[e + ISZ * k:e + ISZ * (k + 1)] for k in range(c['count'])]; e += ISZ * c['count']
		eff = []; more = d[o + 4:o + 8] != b'\0\0\0\0'
		for _ in range(40):
			if not more: break
			eff.append(d[e:e + ESZ]); more = d[e + 6:e + 10] != b'\0\0\0\0'; e += ESZ
		c['effects'] = eff; c['end'] = e; out.append(c); o = e
	return out


def newest():
	ps = glob.glob(os.path.join(u.DSN, 'SAVE', 'SAVGAM?.CSV'))
	if not ps: sys.exit('uasheet: no save in %s' % os.path.join(u.DSN, 'SAVE'))
	return max(ps, key=os.path.getmtime)


def find(ms, who):
	w = who.upper(); hit = [c for c in ms if c['name'].upper() == w] or [c for c in ms if c['name'].upper().startswith(w)]
	if len(hit) != 1: sys.exit('uasheet: member %s: %s' % (who, 'not found' if not hit else 'more than one'))
	return hit[0]


def lv_s(c): return '/'.join('%s %d' % (k, v) for k, v in c['lv'].items()) or 'level %d' % c['level']


def spell_s(c):
	sp = spells(); out = []
	for x in c['mem']:
		s = sp[x] if x < len(sp) else 'spell%d' % x
		if out and out[-1][0] == s: out[-1][1] += 1
		else: out.append([s, 1])
	return ', '.join(s + (' x%d' % k if k > 1 else '') for s, k in out)


def cmd_party(argv):
	p = u.save_path(argv[0]) if argv else newest(); d = open(p, 'rb').read()
	print('%s (area %d at %d,%d)' % (p, d[u.SAVE_AREA], d[1024], d[1025]))
	for c in members(d):
		print('%-12s %-22s HP %3d/%-3d %-11s AC %3d THAC0 %2d XP %7d  plat %d gems %d jewelry %d  %d items' % (c['name'], lv_s(c),
			c['hp'], c['hpmax'], status_s(c), c['ac'], c['thac0'], c['xp'], c['plat'], c['gems'], c['jewel'], c['count']))
		if c['mem']: print('             spells: ' + spell_s(c))


def item_line(r):
	sh, fu = shown_name(r), full_name(r)
	return '%-28s%s  %s  wt %d  value %d' % (sh, (' (full: %s)' % fu) if fu != sh else '', 'READY' if r[10] else 'not ready', u16(r, 4), u16(r, 6))


def cmd_show(argv):
	d = u.save_bytes(argv[0]); c = find(members(d), argv[1])
	print('%s: %s %s %s, %s, age %d; %s' % (c['name'], c['sex'], c['race'], c['cls'], c['align'], c['age'], lv_s(c)))
	print('  %s' % status_s(c))
	print('  HP %d/%d  AC %d  THAC0 %d  damage %dD%d%+d  movement %d (base %d)  encumbrance %d' % (c['hp'], c['hpmax'], c['ac'],
		c['thac0'], c['dmg'][0], c['dmg'][1], c['dmg'][2], c['movenow'], c['move'], c['enc']))
	st = ' '.join('%s %d%s' % (k, a, ('(%d)' % c['strpc']) if k == 'STR' and c['strpc'] else '') for k, (a, b) in zip(('STR', 'INT', 'WIS', 'DEX', 'CON', 'CHA'), c['stats']))
	print('  %s   saves %s' % (st, ' '.join(map(str, c['saves']))))
	print('  XP %d  platinum %d  gems %d  jewelry %d' % (c['xp'], c['plat'], c['gems'], c['jewel']))
	for i, r in enumerate(c['items']): print('  item %d: %s' % (i + 1, item_line(r)))
	if c['mem']: print('  spells: ' + spell_s(c))
	for e in c['effects']: print('  effect: %s' % e[:6].hex(' '))


def cmd_items(argv):
	d = u.save_bytes(argv[0]); ms = members(d)
	for c in ([find(ms, argv[1])] if len(argv) > 1 else ms):
		print(c['name'])
		for i, r in enumerate(c['items']): print('  %d: %s' % (i + 1, item_line(r)))


def item_dat():
	b = open(os.path.join(u.ROOT, 'DISK1', 'ITEM.DAT'), 'rb').read()
	return [b[k * ISZ:(k + 1) * ISZ] for k in range(len(b) // ISZ)]


def item_name(n):
	"""Treasure item N (1-based: ITEM.DAT record N-1, as in DQK; the book's 'items 96 233 100')."""
	t = item_dat(); return full_name(t[n - 1]) if 0 < n <= len(t) else 'item %d' % n


def ram_party(m=None):
	"""[(name, hp, hpmax, ac, thac0)] from RAM: the 398-byte records' chain (found from a record named as in the
	newest save, or any record whose next pointer leads to another)."""
	m = m or u.Mem(); low = m.rd(0, 0xA0000); names = [c['name'] for c in members(open(newest(), 'rb').read())]
	heads = []
	for nm in names:
		i = low.find(nm.encode() + b'\0')
		while i >= 0:
			if i > PRE: heads.append(i - PRE)
			i = low.find(nm.encode() + b'\0', i + 1)
	def walk(o):
		out = []; seen = set()
		while o and o not in seen and o + REC <= len(low) and len(out) < 8:
			seen.add(o); r = low[o:o + REC]; n = PRE
			nm = r[n:n + 16].split(b'\0')[0]
			if not nm or not all(32 <= ch < 127 for ch in nm): break
			out.append((o, nm.decode('latin1'), r[n + 299], r[n + 33], 60 - r[n + 289], 60 - r[n + 288]))
			off, seg = struct.unpack_from('<HH', r, 0); o = seg * 16 + off if seg else 0
		return out
	best = []	# the longest chain: the one from the first record
	for h in heads:
		ch = walk(h)
		if len(ch) > len(best): best = ch
	return best


def cmd_ram(argv):
	for o, nm, hp, mx, ac, th in ram_party(): print('%-12s HP %3d/%-3d AC %3d THAC0 %2d   (RAM %05X)' % (nm, hp, mx, ac, th, o))


def cmd_item(argv):
	t = item_dat(); n = int(argv[0]); r = t[n - 1]
	print('item %d: %s (VIEW before identified: %s) type %d wt %d value %d bonus %d' % (n, full_name(r), shown_name(r), r[0], u16(r, 4), u16(r, 6), r[8]))


# --- the party gate (dqsheet's shape, Coach 46): the party uses all the strength it owns (Jeremy, 2026-12-23) ---
GATE = ('DOWN', 'UNIDENTIFIED', 'UNREADIED')
WORN = {35: 'banded mail', 36: 'plate mail', 37: 'shield', 41: 'helm', 50: 'bracers', 59: 'ring', 61: 'elfin chain',
	75: 'cloak'}	# ITEM.DAT types seen worn in the lab's saves (Coach 46): an unreadied one with none of its kind readied


def verdict(d):
	"""{head: [lines]}: DOWN (a member not OKAY in the save), UNIDENTIFIED (an item with a word still hidden),
	UNREADIED (an item not readied with a higher bonus than a readied one of the same ITEM.DAT type, same member; or a
	magic worn item (WORN) with none of its kind readied),
	HURT (HP under max: a warning only). UA's spell slots and XP tables are not read: no SPELLS or LEVELS lines."""
	v = {h: [] for h in GATE + ('HURT',)}
	for c in members(d):
		if c['status'] != 0: v['DOWN'].append('%s: %s (HP %d/%d): raise or heal before a fight' % (c['name'], status_s(c), c['hp'], c['hpmax']))
		elif c['hp'] < c['hpmax']: v['HURT'].append('%s: HP %d/%d' % (c['name'], c['hp'], c['hpmax']))
		ready = [r for r in c['items'] if r[10]]
		for r in c['items']:
			if shown_name(r) != full_name(r) and r[11] & 0x06: v['UNIDENTIFIED'].append('%s: %s' % (c['name'], shown_name(r)))
			if not r[10] and r[8]:
				low = [x for x in ready if x[0] == r[0] and x[8] < r[8]]
				if low: v['UNREADIED'].append('%s: %s (bonus %d) not readied, %s (bonus %d) is' % (c['name'], full_name(r), r[8],
					full_name(low[0]), low[0][8]))
				elif r[0] in WORN and not any(x[0] == r[0] for x in ready):
					v['UNREADIED'].append('%s: %s not readied, none of its kind is%s' % (c['name'], full_name(r),
						' (a two-handed weapon readied stops a shield: waive it)' if r[0] == 37 else ''))
	return v


def waivers_path(): return os.path.join(u.LAB, 'waivers.tsv')


def waivers():
	out = {}
	if os.path.exists(waivers_path()):
		for ln in open(waivers_path(), encoding='utf-8'):
			f = ln.rstrip('\n').split('\t')
			if len(f) >= 4: out[f[2]] = f[3]
	return out


def source_save():
	"""(path, how): $UA_SAVE, else the newest slot written."""
	if os.environ.get('UA_SAVE'): return u.save_path(os.environ['UA_SAVE']), '$UA_SAVE'
	return newest(), 'the newest slot written'


def gate(path=None):
	"""(ok, text): refused while DOWN, UNIDENTIFIED or UNREADIED hold a line with no reason logged (uasheet.py waive)."""
	how = 'given'
	if not path: path, how = source_save()
	if not path or not os.path.exists(path): return False, 'PARTY GATE: no save (%s)' % how
	v = verdict(open(path, 'rb').read()); w = waivers()
	open_ = [(h, x) for h in GATE for x in v[h] if x not in w]
	head = 'PARTY GATE (uasheet, %s: %s)' % (how, os.path.basename(path))
	if open_:
		return False, '\n'.join([head + ': REFUSED, %d lines open. Fix them (READY in VIEW, identify, raise / heal), then '
			'save, or log a reason for each: uasheet.py waive "LINE" "REASON".' % len(open_)] + ['  %s: %s' % hx for hx in open_])
	return True, '\n'.join([head + ': clear' + (' (%d waived)' % sum(x in w for h in GATE for x in v[h]))] +
		['  HURT (warning only): ' + x for x in v['HURT']])


def cmd_gate(argv):
	ok, t = gate(u.save_path(argv[0]) if argv else None); print(t); return 0 if ok else 7


def cmd_waive(argv):
	if len(argv) != 2 or not argv[1].strip(): print('usage: uasheet.py waive "LINE (or a part of one)" "REASON"'); return 2
	path, how = source_save(); v = verdict(open(path, 'rb').read())
	hit = [x for h in GATE for x in v[h] if argv[0] == x] or [x for h in GATE for x in v[h] if argv[0].lower() in x.lower()]
	if len(hit) != 1: print('%d lines of the gate match %r%s' % (len(hit), argv[0], ':\n  ' + '\n  '.join(hit) if hit else '')); return 4
	import time
	with open(waivers_path(), 'a', encoding='utf-8') as o:
		o.write('%s\t%s\t%s\t%s\n' % (time.strftime('%Y-%m-%d %H:%M'), os.environ.get('LEAD_RUN', ''), hit[0], argv[1].replace('\t', ' ').replace('\n', ' ')))
	print('waived (%s): %s' % (waivers_path(), hit[0])); return 0


def main(argv):
	if argv and argv[0] in ('-h', '--help'): print(__doc__); return 0
	if argv and argv[0] in ('gate', 'waive'): return {'gate': cmd_gate, 'waive': cmd_waive}[argv[0]](argv[1:])
	if not argv or argv[0] not in ('show', 'items', 'ram', 'item'): cmd_party(argv); return 0
	{'show': cmd_show, 'items': cmd_items, 'ram': cmd_ram, 'item': cmd_item}[argv[0]](argv[1:]); return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
