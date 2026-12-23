#!/usr/bin/env python3
"""box.py PNG: Player 503: the DQK aim box's grid cell (col,row of its top-left, 48 px squares from 96,116) by its light frame fill."""
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert('RGB')
def lit(x, y):
	r, g, b = im.getpixel((x, y)); return b > 150 and r > 140 and abs(r - b) < 40
cells = [(c, r) for r in range(7) for c in range(7) if sum(lit(96 + 48*c + dx, 116 + 48*r + dy) for dx in range(2, 46, 4) for dy in range(2, 46, 4)) > 40]
print(min(cells) if cells else 'none', cells)
