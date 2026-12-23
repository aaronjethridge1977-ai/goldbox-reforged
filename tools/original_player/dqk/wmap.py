#!/usr/bin/env python3
"""Player 475: wmap.py GEO_BLOCK: ASCII wall map of a DQK GEO.GLB block (| and - walls, = door bits set; event id & 63 in the cell)."""
import sys
import os; exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'glbecl.py')).read().split('ecl.read_dax')[0])
d = read_glb(os.environ.get('DQ_ROOT', os.path.expanduser('~/gbr/player_lab/dqroot')) + '/DISK3/GEO.GLB')[int(sys.argv[1])]
H, W = d[0], d[1]  # header: height, width (Player 475: GEO 3 is 20 wide x 39 tall; square blocks hid it)
n = W * H; o = 8
wne, wsw, info, bar = d[o:o+n], d[o+n:o+2*n], d[o+2*n:o+3*n], d[o+3*n:o+4*n]
def wall(x, y, s):
	c = y * W + x; return [wne[c] >> 4, wne[c] & 15, wsw[c] >> 4, wsw[c] & 15][s]
def door(x, y, s): return (bar[y * W + x] >> (2 * s)) & 3
print('    ' + ''.join('%-3d' % x for x in range(W)))
for y in range(H):
	top = '   +'; mid = '%2d ' % y
	for x in range(W):
		w = wall(x, y, 0); top += ('==' if door(x, y, 0) else '--' if w else '  ') + '+'
	for x in range(W):
		w = wall(x, y, 3); e = info[y*W+x] & 63
		mid += ('/' if door(x, y, 3) else '|' if w else ' ') + ('%2d' % e if e else '  ')
	mid += '/' if door(W-1, y, 1) else '|' if wall(W-1, y, 1) else ' '
	print(top); print(mid)
print('   +' + ''.join(('==' if door(x, H-1, 2) else '--' if wall(x, H-1, 2) else '  ') + '+' for x in range(W)))
