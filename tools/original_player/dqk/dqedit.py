#!/usr/bin/env python3
"""dqedit.py IN.QSV OUT.QSV [--set OFF=VAL ...] [--var ADDR=VAL ...] [--xp NAME=+N | --xpall +N]
--var: an area script variable [ADDR] as glbecl.py prints it; its save byte is ADDR - 1 (Caergoth: [00A0] = byte 159,
[00A1] = 160, [001B] = 26, each seen in the F -> G pair and by edited-save tests, Player 470).
The Dark Queen of Krynn save editor (Player 470). A DQK save is one plain file SAVGAM<x>.QSV; member records are
variable length; a member's XP is 4 bytes little-endian 36 bytes before its name (seen: F -> G, Caergoth's dragons,
3157 each, 3472 with the 10% prime-requisite bonus). --xpall +N adds N to every party member found by name scan
(the names in NAMES); a prime-requisite member gets what the game gave its peers: pass the real figures with --xp."""
import os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dqitem import members, PRE  # Player 516: names found by walking the records (a text search hit AXEL's name at
# 591, outside his record, and read XP 0: the area vars and the padding hold stale copies of names)
NAMES = [b'SIR LOIN', b'AXEL GREASE', b'BOO BEGONE', b'LUNA TICK', b'BAND AIDA', b'MOONSHINE']
src, dst = sys.argv[1], sys.argv[2]
d = bytearray(open(src, 'rb').read())
args = sys.argv[3:]; i = 0
def name_off(n):
	hit = [m for m in members(d) if m[1].lower() == n.decode('latin1').lower().strip()]  # names may be lowercase (LUNA's)
	if len(hit) != 1: raise SystemExit('member not found: %r (party: %s)' % (n, ', '.join(m[1] for m in members(d))))
	return hit[0][0] + PRE
while i < len(args):
	a = args[i]; v = args[i + 1]; i += 2
	if a == '--set':
		o, x = v.split('='); o = int(o, 0); x = int(x, 0)
		print('set %d (0x%x): %d -> %d' % (o, o, d[o], x)); d[o] = x
	elif a == '--var':
		o, x = v.split('='); o = int(o, 16) - 1; x = int(x, 0)
		print('var [%04X] = byte %d: %d -> %d' % (o + 1, o, d[o], x)); d[o] = x
	elif a == '--xp':
		n, x = v.rsplit('=', 1); o = name_off(n.encode()) - 36
		old = struct.unpack_from('<I', d, o)[0]; new = old + int(x)
		struct.pack_into('<I', d, o, new); print('%s XP %d -> %d' % (n, old, new))
	elif a == '--xpall':
		for n in NAMES:
			try: o = name_off(n)
			except SystemExit: print('skip (not found) %r' % n); continue
			o -= 36; old = struct.unpack_from('<I', d, o)[0]; new = old + int(v)
			struct.pack_into('<I', d, o, new); print('%s XP %d -> %d' % (n.decode(), old, new))
open(dst, 'wb').write(d)
