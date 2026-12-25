#!/usr/bin/env python3
"""uamon.py: Unlimited Adventures monsters from the files (Coach 45; dqmon's shape): MONST.GLB (DISK2) with the
design's MONSTnnn.DAT overrides (HEIRS.DSN), each a 450-byte record: the 398-byte character record (uasheet.py's
map) and 52 bytes more.

  uamon.py N | NAME            one monster: HP, AC, THAC0, attacks and damage, level, move, saves, spells
  uamon.py list [TEXT]         every monster (or those whose name holds TEXT): number, name, HP, AC, THAC0, damage
  uamon.py fight AREA EVENT    a set fight's monsters (uabook event): each group's line, the count

The fields (seen, Coach 45: the file's record against the same monster's combat record and AIM's panel in the
Dutiocs fight: minotaur, ogre, hill giant, ogre mage): from the name, HP +33 (fixed: 30 / 22 / 52 / 41 as in the fight),
THAC0 base +31 (60 - x: 13 / 15 / 12 / 12, the combat record's +288), AC +83 (60 - x: the panel's AC 5 / 5 / 4 / 2;
the minotaur's file 6 read 5 in the fight), attacks x2 at +75 (2 = one a round), damage dice +77 and sides +79 (2D4,
1D10, 2D8, 1D10: the combat record's +293 / +295), move +40, level +41, the class levels +56+k, the saves +35..+39,
the spells +102 (CKIT's spell table). Not mapped: the special attacks and defences (immunities, poison, level drain),
the XP value, the 52-byte tail.
Settings: uacore.py (UA_ROOT).
"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u
import uasheet

N = 96


def library():
	ua = u.reader()
	lib = dict(ua.read_library(open(os.path.join(u.ROOT, 'DISK2', 'MONST.GLB'), 'rb').read()))
	over = set()
	for p in glob.glob(os.path.join(u.DSN, 'MONST*.DAT')):
		k = int(re.search(r'MONST(\d+)', p).group(1)); lib[k] = open(p, 'rb').read(); over.add(k)
	return lib, over


def fields(r):
	r = bytes(r) + b'\0' * max(0, 450 - len(r)); n = N
	sp = uasheet.spells(); mem = []
	for x in r[n + 102:n + 150]:
		if not x: break
		mem.append(sp[x] if x < len(sp) else 'spell%d' % x)
	lv = {uasheet.CLASS_K.get(k - 5, 'class%d' % (k - 5)): r[n + 56 + k] for k in range(5, 16) if r[n + 56 + k]}
	return dict(name=r[n:n + 16].split(b'\0')[0].decode('latin1'), hp=r[n + 33], thac0=60 - r[n + 31], ac=60 - r[n + 83],
		att=r[n + 75] / 2, dice=r[n + 77], sides=r[n + 79], bonus=r[n + 81], move=r[n + 40], level=r[n + 41], lv=lv,
		saves=list(r[n + 35:n + 40]), spells=mem)


def line(k, f, over=False):
	att = ('%g x ' % f['att']) if f['att'] != 1 else ''
	return '%3d %-16s HP %3d  AC %3d  THAC0 %2d  %s%dD%d%s  level %d  move %d%s' % (k, f['name'] + (' (Heirs)' if over else ''), f['hp'], f['ac'],
		f['thac0'], att, f['dice'], f['sides'], ('%+d' % f['bonus']) if f['bonus'] else '', f['level'], f['move'],
		('  spells: ' + ', '.join(f['spells'])) if f['spells'] else '') + (
		'  (class-built: AC and weapon from its items; Sir Dutiocs fought at AC -3)' if f['ac'] == 10 and (f['dice'], f['sides']) == (1, 2) else '')


def find(lib, spec):
	if spec.isdigit(): return int(spec)
	w = spec.upper(); hit = [k for k, r in lib.items() if fields(r)['name'].upper() == w] or [k for k, r in lib.items() if w in fields(r)['name'].upper()]
	if not hit: sys.exit('uamon: no monster %s' % spec)
	return sorted(hit)[0]


def main(a):
	if not a or a[0] in ('-h', '--help'): print(__doc__); return 0
	lib, over = library()
	if a[0] == 'list':
		t = a[1].upper() if len(a) > 1 else ''
		for k in sorted(lib):
			f = fields(lib[k])
			if t in f['name'].upper(): print(line(k, f, k in over))
		return 0
	if a[0] == 'fight':
		import uabook
		n, e = int(a[1]), int(a[2]); ev = uabook.area(n)['events'][e]
		for i in range(1, 7):
			c, mk = ev.get('count_%d' % i), ev.get('monster_%d' % i)
			if c: print('%2d x %s' % (c, line(mk, fields(lib[mk]), mk in over) if mk in lib else 'monster %d' % mk))
		return 0
	k = find(lib, ' '.join(a)); f = fields(lib[k])
	print(line(k, f, k in over)); print('    saves %s; class levels %s' % (' '.join(map(str, f['saves'])), f['lv']))
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
