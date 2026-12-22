#!/usr/bin/env python3
"""dqtext.py PNG [--colour]: the text on a DQK screen (an 800x600 grab: the 320x200 game at 2x from 80,100), read
exactly, no OCR: an 8x8 cell (x on the 8-pixel grid, any y) with two colours is matched against GAME.FON's lowercase
glyphs (the game draws them as small capitals: rows 0,1,3,4,6,8,9 of 12). Lines are the y's that read the most
letters, 8+ pixels apart; pictures read as blanks. Prints 'y: text' (game y; the menu bar is y 189).
--colour: after each line, the runs' ink colours (a highlighted name or menu letter). Coach 34."""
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


def _game(path):
	im = Image.open(path).convert('RGB')
	if im.size != (800, 600): raise SystemExit('dqtext: %s is %dx%d, not the 800x600 grab' % (path, *im.size))
	px = im.load()
	return [[(lambda c: (c[0] << 16) | (c[1] << 8) | c[2])(px[80 + 2 * x, 100 + 2 * y]) for x in range(320)] for y in range(200)]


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


def read(path):
	"""[(y, text, [(x0, x1, ink colour)])], top to bottom."""
	a = _game(path); H, W = 200, 320; rows = {}
	for y in range(H - 7):
		cells = [_cell([r[cx * 8:cx * 8 + 8] for r in a[y:y + 8]]) for cx in range(W // 8)]
		s = ''.join(c[0] if c else ' ' for c in cells)
		words = s.split(' '); al = [any(ch.isalnum() for ch in w) for w in words]
		# lone marks are a picture's cells; a mark between two words on the line ('RANGE = 17') is text
		keep = [al[i] or (w and any(al[:i][-3:]) and any(al[i + 1:i + 4])) for i, w in enumerate(words)]
		s = ' '.join(w if k else ' ' * len(w) for w, k in zip(words, keep))
		n = sum(ch.isalnum() for ch in s)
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
