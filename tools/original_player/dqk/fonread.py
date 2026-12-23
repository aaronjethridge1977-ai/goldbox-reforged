#!/usr/bin/env python3
"""fonread.py PNG X0 Y0 X1 Y1 [colour]: read digits drawn in the DQK font inside the box by matching GAME.FON glyphs
(96 glyphs x 12 bytes from ASCII 32, 8 px wide). colour 'magenta' (default) or 'any' (any bright pixel)."""
import sys
from PIL import Image
F = open(__import__('os').environ.get('DQ_ROOT', __import__('os').path.expanduser('~/gbr/player_lab/dqroot')) + '/DISK1/GAME.FON', 'rb').read()
def glyph(ch):
	b = F[(ord(ch) - 32) * 12:(ord(ch) - 32) * 12 + 12]
	pts = [(x, y) for y in range(12) for x in range(8) if b[y] & (0x80 >> x)]
	xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
	x0, y0 = min(xs), min(ys); w = max(xs) - x0 + 1; h = max(ys) - y0 + 1
	return {(x - x0, y - y0) for x, y in pts}, w, h
CH = '0123456789,'
def read(png, box, mode='magenta'):
	im = Image.open(png).convert('RGB').crop(box); W, H = im.size
	on = lambda c: (c[0] > 180 and c[2] > 180 and c[1] < 140) if mode == 'magenta' else max(c) > 150
	m = [[on(im.getpixel((x, y))) for x in range(W)] for y in range(H)]
	cols = [any(m[y][x] for y in range(H)) for x in range(W)]
	runs = []; x = 0
	while x < W:
		if cols[x]:
			s = x
			while x < W and cols[x]: x += 1
			runs.append((s, x))
		else: x += 1
	out = ''
	for s, e in runs:
		ys = [y for y in range(H) if any(m[y][xx] for xx in range(s, e))]
		y0, y1 = min(ys), max(ys) + 1; gw, gh = e - s, y1 - y0
		best = None
		if gh <= (H // 3) and y0 > H // 2: out += ','; continue
		for ch in CH:
			g, w, h = glyph(ch); sc = 0
			for yy in range(gh):
				for xx in range(gw):
					fx = int(xx * w / gw); fy = int(yy * h / gh)
					sc += (m[y0 + yy][s + xx] == ((fx, fy) in g))
			if best is None or sc > best[0]: best = (sc, ch)
		out += best[1]
	return out
if __name__ == '__main__':
	a = sys.argv
	print(read(a[1], tuple(int(v) for v in a[2:6]), a[6] if len(a) > 6 else 'magenta'))
