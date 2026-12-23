#!/usr/bin/env python3
"""qgeo.py BLOCK X0 Y0 [X1 Y1]: BFS over a DQK GEO.GLB block (header: width, height, 6 bytes; then 4 arrays of w*h: walls N/E nibbles, walls S/W nibbles, info, door bits, as DKK's GEO). Player 471."""
import sys, struct
from collections import deque
import os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'glbecl.py')).read().split('ecl.read_dax')[0])
blk, x0, y0 = map(int, sys.argv[1:4])
d = read_glb(os.environ.get('DQ_ROOT', os.path.expanduser('~/gbr/player_lab/dqroot')) + '/DISK3/GEO.GLB')[blk]
H, W = d[0], d[1]  # header: height, width (Player 475: GEO 3 is 20 wide x 39 tall; square blocks hid it)
n = W * H; o = 8
wne, wsw, info, bar = d[o:o+n], d[o+n:o+2*n], d[o+2*n:o+3*n], d[o+3*n:o+4*n]
def wall(x, y, s):
	c = y * W + x; return [wne[c] >> 4, wne[c] & 15, wsw[c] >> 4, wsw[c] & 15][s]
D = [(0, -1, 'N'), (1, 0, 'E'), (0, 1, 'S'), (-1, 0, 'W')]
AV = {tuple(map(int, a.split(','))) for a in os.environ.get('AVOID', '').split()}  # Player 500: AVOID='4,13 5,12' squares never entered
def ok(x, y, s): return wall(x, y, s) == 0 or (bar[y * W + x] >> (2 * s)) & 3
if len(sys.argv) > 4 and sys.argv[4] == 'sq':
	for a in sys.argv[5:]:
		x, y = map(int, a.split(','));
		print(a, 'walls NESW', [wall(x, y, s) for s in range(4)], 'door %02x' % bar[y*W+x], 'info', info[y*W+x])
	sys.exit()
prev = {(x0, y0): None}; q = deque([(x0, y0)])
while q:
	x, y = q.popleft()
	for s, (dx, dy, nn) in enumerate(D):
		nx, ny = x + dx, y + dy
		if 0 <= nx < W and 0 <= ny < H and (nx, ny) not in prev and (nx, ny) not in AV and ok(x, y, s) and ok(nx, ny, (s + 2) % 4):
			prev[(nx, ny)] = ((x, y), nn); q.append((nx, ny))
if len(sys.argv) > 5:
	t = (int(sys.argv[4]), int(sys.argv[5])); p = []
	if t not in prev: print('NO ROUTE'); sys.exit(1)
	while prev[t]: t, nn = prev[t]; p.append(nn)
	print(''.join(reversed(p)))
else:
	print('   ' + ' '.join('%2d' % x for x in range(W)))
	for y in range(H):
		print('%2d ' % y + ' '.join(('%2d' % (info[y*W+x] & 63) if (x, y) in prev else ' #') for x in range(W)))
