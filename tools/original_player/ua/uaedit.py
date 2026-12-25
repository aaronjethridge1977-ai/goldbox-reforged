#!/usr/bin/env python3
"""uaedit.py: edit an Unlimited Adventures save (HEIRS.DSN/SAVE/SAVGAMx.CSV) for card 17's skip by edit (Coach 45).
Every edit copies the file first to $UA_LAB/saves/edit_<time>_<slot>/ and prints the bytes before and after.

  uaedit.py ran SLOT AREA EVENT [1|0]   set (default) or clear area AREA's event EVENT's 'ran' bit: a once event
                                        with its bit set does not run again (seen: see the README)
  uaedit.py var SLOT V VALUE            set var V (0-63: keys 0-7, special items 8-19, quests and flags 20-63)
  uaedit.py xp SLOT MEMBER|all +N|N     add N XP (+N) or set it (N) for one member or all (the record's XP at
                                        name-28, uasheet.py); the game trains from it at a hall as usual
  uaedit.py hp SLOT MEMBER N            HP now to N (at most the max)
  uaedit.py copy FROM TO                copy slot FROM to slot TO (the CSV and the VAULT file)

A won set fight by edit (card 17): `ran` on the fight's event and on each event of its chain that the fight would
have run (uabook event N E --save S shows the chain and what ran), then the XP (uaedit.py xp) and the treasure by
hand. Load the slot in the game after the edit (the game reads the file at LOAD; a running game keeps its own copy).
Settings: uacore.py (UA_ROOT, UA_LAB).
"""
import os, shutil, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u


def backup(slot):
	p = u.save_path(slot)
	d = os.path.join(u.LAB, 'saves', 'edit_%s_%s' % (time.strftime('%Y%m%d_%H%M%S'), os.path.basename(p)[6:7] or 'x'))
	os.makedirs(d, exist_ok=True); shutil.copy2(p, d)
	return p, d


def write(slot, changes):
	"""changes: [(offset, new byte)]"""
	p, d = backup(slot); b = bytearray(open(p, 'rb').read())
	for i, v in changes:
		print('  byte %d (0x%X): %d -> %d' % (i, i, b[i], v)); b[i] = v
	open(p, 'wb').write(bytes(b)); print('written %s (the old file in %s)' % (p, d))


def main(a):
	if len(a) < 3 or a[0] in ('-h', '--help'): print(__doc__); return 2
	c = a[0]
	if c == 'ran':
		slot, n, e = a[1], int(a[2]), int(a[3]); on = (a[4] != '0') if len(a) > 4 else True
		i, m = u.ran_bit(n, e); v = u.save_bytes(slot)[i]
		print('area %d event %d: ran bit byte %d mask 0x%02X, now %s' % (n, e, i, m, 'set' if v & m else 'clear'))
		write(slot, [(i, (v | m) if on else (v & ~m))])
	elif c == 'var':
		slot, v, x = a[1], int(a[2]), int(a[3])
		if not 0 <= v < 64 or not 0 <= x < 256: sys.exit('uaedit: var 0-63, value 0-255')
		write(slot, [(u.SAVE_VARS + v, x)])
	elif c in ('xp', 'hp'):
		import struct, uasheet
		slot = a[1]; d = u.save_bytes(slot); ms = uasheet.members(d)
		who = ms if a[2].lower() == 'all' else [uasheet.find(ms, a[2])]
		ch = []
		for m in who:
			n = m['off'] + uasheet.PRE
			if c == 'xp':
				v = m['xp'] + int(a[3]) if a[3].startswith('+') else int(a[3])
				print('%s XP %d -> %d' % (m['name'], m['xp'], v)); ch += [(n - 28 + k, b) for k, b in enumerate(struct.pack('<I', v))]
			else:
				v = min(int(a[3]), m['hpmax']); print('%s HP %d -> %d (max %d)' % (m['name'], m['hp'], v, m['hpmax'])); ch.append((n + 299, v))
		write(slot, ch)
	elif c == 'copy':
		f, t = u.save_path(a[1]), u.save_path(a[2])
		for x, y in ((f, t), (f.replace('SAVGAM', 'VAULT').replace('.CSV', '.DAT'), t.replace('SAVGAM', 'VAULT').replace('.CSV', '.DAT'))):
			if os.path.exists(y): backup(y)
			shutil.copy2(x, y); print('copied %s -> %s' % (x, y))
	else: print(__doc__); return 2
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
