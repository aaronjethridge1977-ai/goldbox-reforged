#!/usr/bin/env python3
"""dqtext.py PNG [--colour]: the text on a DQK screen (an 800x600 grab: the 320x200 game at 2x from 80,100), read
exactly, no OCR: an 8x8 cell (x on the 8-pixel grid, any y) with two colours is matched against GAME.FON's lowercase
glyphs (the game draws them as small capitals: rows 0,1,3,4,6,8,9 of 12). Lines are the y's that read the most
letters, 8+ pixels apart; pictures read as blanks. Prints 'y: text' (game y; the menu bar is y 189).
--colour: after each line, the runs' ink colours (a highlighted name or menu letter). Coach 34.
Button bars (game y 168-199) are also read at any x (Unlimited Adventures draws each button's letters off the grid,
one offset per button); that read is kept where it finds more letters than the grid's. Coach 44."""
import os, sys
from PIL import Image
FON = os.environ.get('DQ_FON', '/home/aaron/gbr/player_lab/dqroot/DISK1/GAME.FON')
ROWS = (0, 1, 3, 4, 6, 8, 9, 10)


def _glyphs():
	f = open(FON, 'rb').read(); g = {}
	for i in range(1, 96):
		g.setdefault(bytes(f[i * 12 + j] for j in ROWS), chr(32 + i).upper())
	return g


G = _glyphs()


def _game(path, box=(0, 0, 320, 200)):
	"""The 320x200 game screen as rows of 0xRRGGBB (only box's rows and columns filled, the rest 0); path: a PNG or a PIL
	image (an 800x600 grab)."""
	im = (path if isinstance(path, Image.Image) else Image.open(path)).convert('RGB')
	if im.size != (800, 600): raise SystemExit('dqtext: %s is %dx%d, not the 800x600 grab' % (path, *im.size))
	b = im.tobytes()
	x0, y0, x1, y1 = box; out = []
	for y in range(200):
		if not y0 <= y < y1: out.append([0] * 320); continue
		o = ((100 + 2 * y) * 800 + 80) * 3
		out.append([0] * x0 + [(b[o + 6 * x] << 16) | (b[o + 6 * x + 1] << 8) | b[o + 6 * x + 2] for x in range(x0, x1)] + [0] * (320 - x1))
	return out


def _cell(b):
	u = set()
	for r in b:
		u.update(r)
		if len(u) > 2: return None
	if len(u) != 2: return None
	p, q = u
	for fg in (p, q):	# a wide glyph (M, W) has more ink than ground
		ch = G.get(bytes(sum(0x80 >> x for x in range(8) if r[x] == fg) for r in b))
		if ch: return ch, fg
	return None


BAR = (168, 200)	# the rows where a button bar may sit off the 8-pixel grid


def _free(a, y, x0, x1):
	"""Row y read at any x: glyphs matched left to right, 1 pixel at a time; (string, cells) on the 8-px columns of each
	glyph's x (rounded), a blank between words that sit 3+ pixels apart."""
	out = {}; x = x0; last = None
	while x + 8 <= x1:
		c = _cell([r[x:x + 8] for r in a[y:y + 8]])
		if c and c[0] != ' ':
			cx = (x + 4) // 8
			if last is not None and cx <= last: cx = last + 1
			out[cx] = c; last = cx; x += 8
		else: x += 1
	if not out: return '', []
	n = max(out) + 1
	cells = [out.get(i) for i in range(n)]
	return ''.join(c[0] if c else ' ' for c in cells), cells


def _clean(s):
	words = s.split(' '); al = [any(ch.isalnum() for ch in w) for w in words]
	# lone marks are a picture's cells; a mark between two words on the line ('RANGE = 17') is text
	keep = [al[i] or (w and any(al[:i][-3:]) and any(al[i + 1:i + 4])) for i, w in enumerate(words)]
	return ' '.join(w if k else ' ' * len(w) for w, k in zip(words, keep))


def read(path, box=None):
	"""[(y, text, [(x0, x1, ink colour)])], top to bottom. path: a PNG or a PIL image. box: (x0, y0, x1, y1) in game
	pixels, only that part (x on the 8-pixel grid; the text keeps its columns: blanks to the left of x0)."""
	H, W = 200, 320; rows = {}
	x0, y0, x1, y1 = box = box or (0, 0, W, H)
	a = _game(path, box)
	for y in range(y0, min(y1, H) - 7):
		cells = [_cell([r[cx * 8:cx * 8 + 8] for r in a[y:y + 8]]) if cx >= x0 // 8 else None for cx in range(min(x1, W) // 8)]
		s = _clean(''.join(c[0] if c else ' ' for c in cells))
		n = sum(ch.isalnum() for ch in s)
		if BAR[0] <= y < BAR[1]:
			fs, fc = _free(a, y, x0, min(x1, W))
			fs = _clean(fs); fn = sum(ch.isalnum() for ch in fs)
			if fn > n: s, n, cells = fs, fn, fc
		if n: rows[y] = (n, s.rstrip(), cells)
	out = []; taken = []
	for y in sorted(rows, key=lambda y: (-rows[y][0], y)):
		if all(abs(y - t) >= 8 for t in taken):
			taken.append(y)
	for y in sorted(taken):
		n, s, cells = rows[y]; runs = []
		for cx, c in enumerate(cells):
			if c and s[cx:cx + 1] != ' ':
				if runs and runs[-1][2] == c[1] and runs[-1][1] >= cx - 1: runs[-1][1] = cx + 1
				else: runs.append([cx, cx + 1, c[1]])
		out.append((y, s, runs))
	return out


if __name__ == '__main__':
	for y, s, runs in read(sys.argv[1]):
		print('%3d: %s' % (y, s))
		if '--colour' in sys.argv and len({r[2] for r in runs}) > 1:
			print('     ' + ' '.join('%s=%06x' % (s[r[0]:r[1]].strip(), r[2]) for r in runs))
