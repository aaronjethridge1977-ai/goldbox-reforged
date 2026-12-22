#!/usr/bin/env python3
"""go.py FACING MOVES: walk by compass letters (N E S W) from the current FACING; after each step OCR the position
and the text box; stops when text shows. Prints 'x,y facing'. Player 470 (DQK)."""
import subprocess, sys
from PIL import Image
D = '/home/aaron/gbr/player_lab/p470/'
order = 'NESW'
face, moves = sys.argv[1], sys.argv[2]
def k(*a):
    subprocess.run(['python3', '/home/aaron/gbr/player_lab/keys.py', *a], env={'DISPLAY': ':97'}, check=True, capture_output=True)
def ocr(box):
    p = D + 'go.png'; k('wait=0.2', 'grab=' + p)
    im = Image.open(p).convert('RGB').crop(box); im = im.resize((im.width * 2, im.height * 2)); im.save(D + 'go_c.png')
    return subprocess.run(['tesseract', D + 'go_c.png', '-', '--psm', '6'] + (['-c', 'tessedit_char_whitelist=0123456789,'] if box[0] == 495 else []), capture_output=True, text=True).stdout.strip()
def lit():
    im = Image.open(D + 'go.png').convert('RGB').crop((100, 375, 700, 465)); return sum(1 for c in im.getdata() if max(c) > 150)
last = None
for m in moves:
    d = (order.index(m) - order.index(face)) % 4
    if d == 1: k('Right', 'wait=0.4')
    elif d == 3: k('Left', 'wait=0.4')
    elif d == 2: k('Down', 'wait=0.4')
    face = m; k('Up', 'wait=1.6')
    ocr((0, 0, 10, 10)); sys.path.insert(0, D); import fonread
    pos = fonread.read(D + 'go.png', (495, 305, 640, 332), 'any')
    print(m, pos, face, flush=True)
    t = ocr((95, 370, 705, 470)).replace('\n', ' | ') if lit() > 30 else ''
    if t: print('TEXT:', t)
    bar = ocr((90, 475, 710, 497))
    if 'AREA' not in bar.upper() or pos == last: print('STOP bar:', bar); break
    last = pos
