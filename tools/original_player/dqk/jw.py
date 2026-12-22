#!/usr/bin/env python3
"""jw.py: answer DQK's journal-word box on :97 (JOURNAL, PAGE (n) / WHAT IS WORD # k / AFTER THE HEADING / H).
Reads the box by tesseract, finds H in Journal.pdf's text (pdftotext), types word k after it (punctuation dropped,
hyphenated line ends joined), Return. --dry prints only. Player 470."""
import subprocess, sys, re
from PIL import Image
D = '/home/aaron/gbr/player_lab/p470/'
PDF = '/mnt/d/ai_projects/goldbox-reforged/The Dark Queen of Krynn/Journal.pdf'
def k(*a): subprocess.run(['python3', '/home/aaron/gbr/player_lab/keys.py', *a], env={'DISPLAY': ':97'}, check=True, capture_output=True)
k('wait=0.3', 'grab=' + D + 'jw.png')
im = Image.open(D + 'jw.png').convert('RGB').crop((95, 120, 705, 260)); im = im.resize((im.width * 2, im.height * 2)); im.save(D + 'jw_c.png')
t = subprocess.run(['tesseract', D + 'jw_c.png', '-', '--psm', '6'], capture_output=True, text=True).stdout
lines = [l.strip() for l in t.splitlines() if l.strip()]
print(lines)
sys.path.insert(0, D); import fonread
n = int(fonread.read(D + 'jw.png', (360, 156, 480, 188)))
print('word #', n)
head = lines[-1]
txt = subprocess.run(['pdftotext', PDF, '-'], capture_output=True, text=True).stdout
txt = re.sub(r'-\n', '', txt)
# loose match of the heading (OCR noise): compare letters only
L = lambda s: re.sub(r'[^A-Z]', '', s.upper())
hl = L(head); words = txt.split()
import difflib
lines_t = txt.split('\n'); best = None; br = 0
for i, ln in enumerate(lines_t):
	r = difflib.SequenceMatcher(None, hl, L(ln)).ratio()
	nxt = ' '.join(lines_t[i + 1:i + 3]).split()[:3] + ln.split()[-1:]
	if any(re.fullmatch(r'[0-9.]+', x) for x in nxt): continue  # a contents line (page numbers), not the heading
	if r > br: br, best = r, i
if br < 0.7: raise SystemExit('heading not found: %s (best %.2f)' % (head, br))
print('heading line match %.2f: %s' % (br, lines_t[best]))
words = ' '.join(lines_t[best + 1:best + 40]).split(); best = -1
w = re.sub(r'[^A-Za-z0-9]', '', words[best + n]).lower()
print('word', n, 'after', head, '=', w, '| context:', ' '.join(words[best + 1:best + n + 2]))
if '--dry' not in sys.argv:
	k(*list(w), 'Return', 'wait=3')
