#!/usr/bin/env python3
"""dqitem.py: The Dark Queen of Krynn: list a member's items in a save, or give one (Coach 35, card 17: skipped
treasure and missed items go back by edit, Jeremy 2026-12-23).

  dqitem.py list SAVE [MEMBER] [--raw]          each item: slot, ITEM.DAT id, the name as VIEW ITEMS shows it,
                                                the full name, bonus, readied (all members when MEMBER is left out)
  dqitem.py give SAVE OUT MEMBER ITEM [--bonus N] [--known]
                                                ITEM: an id (as the ECL's TREASURE gives it, 1-254) or a name
                                                ("STAFF SLING +3"); --bonus N: the same item's +N record from ITEM.DAT;
                                                --known: the name shown in full (as identified)
  dqitem.py find TEXT                           the ITEM.DAT records whose full name holds TEXT
  MEMBER: a name or its start, case-blind (BOO, "LUNA"). The game files: $DQ_ROOT (default ~/gbr/player_lab/dqroot).

What the save holds (read in the Player's saves and checked in DOSBox, coach3 c35, 2026-12-23):
- SAVGAM<x>.QSV is a fixed 7965-byte buffer: area vars, then the member records one after another from byte 1039,
  then padding (0xFF run and stale bytes) to the end. A record: 104 bytes, the name at +104 (the XP 4 bytes LE at
  +68, dqedit's "36 before the name"), the item count at +8 and again at +201, the items from +414, 17 bytes each,
  then a list of 9-byte entries (5 bytes, then a 4-byte far pointer to the next; a null pointer ends the list; the
  record's +4 is the pointer to the first, null when the list is empty: SIR LOIN in Player 469's import; the
  entries' meaning not known, 0-2 seen a member), then the next record.
- An item is ITEM.DAT's 17-byte record as the game keeps it: [0] the item type (ITEMS.DAT's row, 16 bytes each),
  [1] [2] [3] name words, shown in the order [3] [2] [1] from DQK.EXE's word table (Plate=36, Mail=47, +1=111...;
  read from the EXE at run time); [4-5] weight (encumbrance adds it on load: BOO 1392 -> 1452 for a Staff Sling,
  weight 60); [6-7] value (not checked); [8] the bonus (+N; Bracers AC 6 = 4, AC 2 = 8); [10] readied (1 = YES in
  VIEW, 8 of 8 rows); [11] flags: 0x04 hides word [1], 0x02 hides word [2] until identified (VIEW: STAFF SLING for
  Staff Sling +3 at 0x04; POTION for Potion of Extra Healing at 0x06), 0x10 / 0x20 are on Red / White mage scrolls
  (meaning not checked), 0x01 not seen; [13] quantity (20 ARROWS); [14] a wand's charges (not checked);
  [9] and [12] not known. A mage or cleric scroll's [14-16] are its spells, 1-based into DQK.EXE's spell table
  (the wands' [15] read the same way: Wand of Fireballs 47 = Fireball, Wand of Lightning 51 = Lightning Bolt);
  the scrolls' spells are not checked in the game.
- Treasure ids are 1-based: id N is ITEM.DAT record N-1 (ECL block 6's TREASURE 138, 253 are SIR LOIN's Shield +3
  and White Mage Scroll, records 137 and 252, side by side in his list; the ids run 1-254 over all ECL blocks).
- A give: the record goes in after the member's last item, both counts +1, the padding at the end shrinks by 17.
  Checked in DOSBox: VIEW ITEMS lists it (as a found item: not identified), READY works, THAC0 and damage follow
  its bonus while unidentified (BOO: 10 -> 6, 2D4+3), and it fires in a fight (L42: 'BOO BEGONE ATTACKS PURPLE
  WORM HITTING FOR 9', the worm 68 -> 59).
- 16 items is the most seen on a member in any save; give refuses a 17th (not tried in the game).
"""
import os, re, shutil, struct, sys

ROOT = os.environ.get('DQ_ROOT', os.path.expanduser('~/gbr/player_lab/dqroot'))
FIRST = 1039          # the first member record
PRE = 104             # bytes before the name
NAME_LEN = 16
CNT_A, CNT_B = 8, 201  # the item count, twice (offsets in the record)
ITEMS_AT = 414
ISZ = 17
MAX_ITEMS = 16
F_HIDE1, F_HIDE2 = 0x04, 0x02


EXE = None
SEG = None   # (file offset of the data segment's start, its segment value)


def _exe():
	global EXE
	if EXE is None:
		EXE = open(os.path.join(ROOT, 'DQK.EXE'), 'rb').read()
	return EXE


def _strings_at(i, n):
	"""n strings from the far-pointer table at file offset i ('' first, so a 1-based id indexes it)."""
	e = _exe(); base, seg = SEG
	out = ['']
	for k in range(n):
		off, s = struct.unpack_from('<HH', e, i + 4 * k)
		if s != seg:
			break
		q = base + off
		out.append(e[q:e.find(b'\x00', q)].decode('latin1'))
	return out


def _item_words():
	"""DQK.EXE's item-name words: the far-pointer table whose entries point at Battle Axe, Hand Axe, Club (the strings
	run on in the file: 11 and 9 bytes apart). Sets SEG. Found at run time; no game text lives in this file."""
	global SEG
	e = _exe()
	o = e.find(b'Battle Axe\x00Hand Axe\x00Club\x00')
	if o < 0:
		raise SystemExit('DQK.EXE: no item-name words')
	for i in range(len(e) - 12):
		if e[i + 2:i + 4] != e[i + 6:i + 8] or e[i + 2:i + 4] != e[i + 10:i + 12]:
			continue
		a = e[i] | e[i + 1] << 8
		if (e[i + 4] | e[i + 5] << 8) - a == 11 and (e[i + 8] | e[i + 9] << 8) - a == 20 and a <= o:
			SEG = (o - a, e[i + 2] | e[i + 3] << 8)
			w = _strings_at(i, 255)
			if len(w) > 150 and w[153] == 'Blank':     # the item words run on to 'Blank' (153)
				return w
	raise SystemExit('DQK.EXE: the item-name word table not found')


def _spells():
	"""The spell names: the far-pointer table whose first entry points at Bless (same data segment)."""
	if SEG is None:
		word(1)
	e = _exe(); base, seg = SEG
	o = e.find(b'Bless\x00')
	while o >= 0:
		i = e.find(struct.pack('<HH', o - base, seg))
		if i >= 0 and _strings_at(i, 2)[1:] == ['Bless', 'Curse']:
			return _strings_at(i, 255)
		o = e.find(b'Bless\x00', o + 1)
	raise SystemExit('DQK.EXE: the spell table not found')


W = S = None


def word(n):
	"""Item-name word n (1 = Battle Axe; 0 = none)."""
	global W
	if W is None:
		W = _item_words()
	return W[n] if 0 < n < len(W) else ('' if n == 0 else '?%d' % n)


def spell(n):
	"""Spell id n (1 = Bless), as the wands' byte 15 gives it (Wand of Fireballs 47 Fireball, Wand of Lightning 51
	Lightning Bolt)."""
	global S
	if S is None:
		S = _spells()
	return S[n] if 0 < n < len(S) else '?%d' % n


def item_dat():
	d = open(os.path.join(ROOT, 'DISK1', 'ITEM.DAT'), 'rb').read()
	return [d[k * ISZ:(k + 1) * ISZ] for k in range(len(d) // ISZ)]


def full_name(r):
	return ' '.join(word(x) for x in (r[3], r[2], r[1]) if x).upper()


def shown_name(r):
	"""As VIEW ITEMS shows it: hidden words left out; a quantity over 1 in front and the type word plural (20 ARROWS,
	45 DARTS seen in VIEW; 4 DARTS +3 as DKK's export reads, not seen in DQK's VIEW)."""
	parts = [word(r[3]) + ('s' if r[13] > 1 else '')]
	if r[2] and not r[11] & F_HIDE2:
		parts.append(word(r[2]))
	if r[1] and not r[11] & F_HIDE1:
		parts.append(word(r[1]))
	n = ' '.join(p for p in parts if p).upper()
	if r[13] > 1:
		n = '%d %s' % (r[13], n)
	return n


def members(d):
	"""[(record offset, name, count)] walked from the first record; stops at a record whose name isn't text."""
	out = []
	o = FIRST
	while o + ITEMS_AT < len(d) and len(out) < 8:
		nm = d[o + PRE:o + PRE + NAME_LEN].split(b'\x00')[0]
		if not nm or not all(32 <= c < 127 for c in nm):
			break
		c = d[o + CNT_A]
		if c > MAX_ITEMS or d[o + CNT_B] < c:   # +201 lags after a scribe uses up a scroll (16 -> 15 at +8 only: Player 523, seen)
			raise SystemExit('record at %d (%s): item counts differ (%d, %d): layout not as known' % (o, nm, c, d[o + CNT_B]))
		e = o + ITEMS_AT + ISZ * c
		more = d[o + 4:o + 8] != b'\x00\x00\x00\x00'   # the record's pointer to the list's first entry
		for _ in range(32):          # the 9-byte list after the items
			if not more:
				break
			more = d[e + 5:e + 9] != b'\x00\x00\x00\x00'
			e += 9
		else:
			raise SystemExit('record at %d (%s): the list after the items has no end' % (o, nm))
		out.append((o, nm.decode('latin1').strip(), c, e))
		o = e
	return out


def find_member(d, who):
	ms = members(d)
	hit = [m for m in ms if m[1].upper().startswith(who.upper())]
	if len(hit) != 1:
		raise SystemExit('member %r: %s (party: %s)' % (who, 'not found' if not hit else 'more than one',
			', '.join(m[1] for m in ms)))
	return hit[0], ms


def ident(r, dat):
	"""The ITEM.DAT id (1-based) of a carried item: same type, words and bonus (+ the spells/charges when one fits)."""
	c = [k for k, x in enumerate(dat) if x[:4] == r[:4] and x[8] == r[8]]
	if not c:
		c = [k for k, x in enumerate(dat) if x[:4] == r[:4]]
		return '~%d' % (c[0] + 1) if c else '-'
	best = [k for k in c if dat[k][14:17] == r[14:17]]
	k = (best or c)[0]
	return '%d%s' % (k + 1, '' if best and len(best) == 1 or len(c) == 1 else '?')


def cmd_list(path, who=None, raw=False):
	d = open(path, 'rb').read()
	dat = item_dat()
	ms = members(d)
	if who:
		ms = [find_member(d, who)[0]]
	for o, nm, c, e in ms:
		print('%s: %d items' % (nm.upper(), c))
		for i in range(c):
			r = d[o + ITEMS_AT + ISZ * i:o + ITEMS_AT + ISZ * (i + 1)]
			sh, fu = shown_name(r), full_name(r)
			bare = sh.split(' ', 1)[1].replace(word(r[3]).upper() + 'S', word(r[3]).upper(), 1) if r[13] > 1 else sh
			print('  %2d %-4s %-3s %-26s%s  bonus %d%s' % (i + 1, ident(r, dat), 'YES' if r[10] else 'NO', sh,
				'' if fu == bare else ' (%s)' % fu, r[8], '  ' + r.hex(' ') if raw else ''))
			if 'SCROLL' in fu and 'PROT' not in fu:
				print('            spells: %s' % ', '.join(spell(x) for x in r[14:17] if x))


def pick(item, bonus, dat):
	if re.fullmatch(r'\d+', item):
		k = int(item) - 1
		if not 0 <= k < len(dat):
			raise SystemExit('id %s: ITEM.DAT has 1-%d' % (item, len(dat)))
	else:
		want = item.upper().split()
		c = [k for k, r in enumerate(dat) if full_name(r).split() == want]
		if not c:
			raise SystemExit('no ITEM.DAT record named %r (dqitem.py find TEXT)' % item)
		k = c[0]
	r = dat[k]
	if bonus is not None:
		plus = lambda x: re.fullmatch(r'[+-]\d', word(x) or '') is not None
		base = [x for x in (r[1], r[2]) if x and not plus(x)]
		c = [j for j, x in enumerate(dat) if x[0] == r[0] and x[3] == r[3] and x[8] == bonus
			and [y for y in (x[1], x[2]) if y and not plus(y)] == base]
		if not c:
			raise SystemExit('%s: no +%d record in ITEM.DAT' % (full_name(r), bonus))
		k = c[0]
	return k


def cmd_give(path, out, who, item, bonus=None, known=False):
	if os.path.abspath(path) == os.path.abspath(out):
		raise SystemExit('OUT must be another file than SAVE')
	d = bytearray(open(path, 'rb').read())
	dat = item_dat()
	(o, nm, c, e), ms = find_member(d, who)
	if c >= MAX_ITEMS:
		raise SystemExit('%s carries %d items (16 is the most seen): nothing given' % (nm, c))
	k = pick(item, bonus, dat)
	r = bytearray(dat[k])
	if known:
		r[11] &= ~(F_HIDE1 | F_HIDE2) & 0xFF
	end = ms[-1][3]
	if end + ISZ > len(d):
		raise SystemExit('the save buffer is full (party ends at %d of %d)' % (end, len(d)))
	n = len(d)
	at = o + ITEMS_AT + ISZ * c
	d[at:at] = r
	d[o + CNT_A] += 1
	d[o + CNT_B] += 1
	del d[n:]
	open(out, 'wb').write(d)
	print('%s: + %s (id %d; shows as %s) -> %d items; %s' % (nm, full_name(r), k + 1, shown_name(r), c + 1, out))
	mi, mo = re.search(r'SAVGAM(.)\.QSV$', path, re.I), re.search(r'SAVGAM(.)\.QSV$', out, re.I)
	if mi and mo:
		vi = os.path.join(os.path.dirname(path), 'VAULT%s.DAT' % mi.group(1).upper())
		vo = os.path.join(os.path.dirname(out) or '.', 'VAULT%s.DAT' % mo.group(1).upper())
		if os.path.exists(vi) and os.path.abspath(vi) != os.path.abspath(vo):
			shutil.copy(vi, vo)
			print('vault copied: %s' % vo)


def main(a):
	if len(a) < 2 or a[0] not in ('list', 'give', 'find'):
		print(__doc__.split('\n\nWhat')[0]); return 2
	if a[0] == 'find':
		t = ' '.join(a[1:]).upper()
		for k, r in enumerate(item_dat()):
			if t in full_name(r):
				print('%3d  %-32s bonus %d  shows as %s' % (k + 1, full_name(r), r[8], shown_name(r)))
		return 0
	if a[0] == 'list':
		raw = '--raw' in a
		rest = [x for x in a[1:] if x != '--raw']
		cmd_list(rest[0], rest[1] if len(rest) > 1 else None, raw); return 0
	bonus = None; known = '--known' in a
	rest = [x for x in a[1:] if x != '--known']
	if '--bonus' in rest:
		i = rest.index('--bonus'); bonus = int(rest[i + 1]); del rest[i:i + 2]
	if len(rest) != 4:
		print(__doc__.split('\n\nWhat')[0]); return 2
	cmd_give(rest[0], rest[1], rest[2], rest[3], bonus, known)
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
