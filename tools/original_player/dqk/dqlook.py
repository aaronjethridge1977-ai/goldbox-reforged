#!/usr/bin/env python3
"""dqlook.py [STEP...] [--more N] [--png PATH] [--colour]: The Dark Queen of Krynn: press keys, grab the screen and
print its text in one call (no Read of the picture, no tesseract). Coach 34.

STEPs go to keys.py as given (key names: Return, Up, Escape, letters...; wait=S); a wait=1.0 is added after the last
key unless you end with a wait=. DISPLAY from the environment (the Player's DOSBox: export DISPLAY=:96).
Text is read exactly from the game's font (dqtext.py: GAME.FON's glyphs on the 8-pixel grid), so names, HP, the
time, x,y, the text box and the menu bar come back as typed; pictures, the 3D view and the fight map are not text:
Read the PNG (printed last) only when you need them.
  --more N   while the bar says PRESS RETURN TO CONTINUE, press Return and print the next screen (up to N times)
  --png PATH where the grab goes (default ./look.png)
  --changed  print only the lines that differ from the last look's (same --png), and how many stayed
  --colour   each line's ink colours (a highlighted member, the menu's hot letters): 55ffff cyan, ff55ff magenta
Examples: dqlook.py                      the screen as it is
          dqlook.py e wait=2             ENCAMP, then read
          dqlook.py Return --more 5      through a run of text boxes
"""
import os, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dqtext

KEYS = os.environ.get('DQ_KEYS', '/home/aaron/gbr/player_lab/keys.py')


def main(argv):
	more = 0; png = os.path.abspath('look.png'); colour = False; changed = False; steps = []
	i = 0
	while i < len(argv):
		a = argv[i]
		if a == '--more': more = int(argv[i + 1]); i += 2; continue
		if a == '--png': png = os.path.abspath(argv[i + 1]); i += 2; continue
		if a == '--colour': colour = True; i += 1; continue
		if a == '--changed': changed = True; i += 1; continue
		if a in ('-h', '--help'): print(__doc__); return 0
		steps.append(a); i += 1
	if 'DISPLAY' not in os.environ: sys.exit('dqlook: set DISPLAY to the DOSBox (export DISPLAY=:96)')
	if steps and not steps[-1].startswith('wait='): steps.append('wait=1.0')
	for n in range(more + 1):
		subprocess.run(['python3', KEYS, *steps, 'grab=' + png], check=True, stdout=subprocess.DEVNULL)
		lines = dqtext.read(png)
		if n: print('--- Return')
		if not lines: print('(no text on the screen)')
		txt = ['%3d: %s' % (y, s) for y, s, _ in lines]
		try: before = set(open(png + '.txt').read().split('\n')) if changed else set()
		except OSError: before = set()
		open(png + '.txt', 'w').write('\n'.join(txt))
		same = 0
		for t, (y, s, runs) in zip(txt, lines):
			if t in before: same += 1; continue
			print(t)
			if colour and len({r[2] for r in runs}) > 1:
				print('     ' + ' '.join('%s=%06x' % (s[r[0]:r[1]].strip(), r[2]) for r in runs))
		gone = len(before - set(txt) - {''})
		if same or gone: print('(%d lines as before%s)' % (same, '; %d gone' % gone if gone else ''))
		bar = ' '.join(s for y, s, _ in lines if y >= 185)
		if 'PRESS RETURN' not in bar: break
		steps = ['Return', 'wait=1.5']
	print('(picture: %s)' % png)
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
