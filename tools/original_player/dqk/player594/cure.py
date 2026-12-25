#!/usr/bin/env python3
"""cure.py WHO N: WHO casts CURE LIGHT WOUNDS on himself N times in camp (at full HP it is spent: IS FULLY HEALED),
to free the slots for a swap (Player 593)."""
import sys, os, time
sys.path.insert(0, os.environ['DQ_TOOLS']); import dqcamp, fight
who, n = sys.argv[1], int(sys.argv[2]); m = fight.Mem()
for i in range(n):
	name = dqcamp.magic_for(m, who); t, bar, box = dqcamp.press('c')
	if dqcamp.light('CURE LIGHT') is None: print('none left'); break
	t, bar, box = dqcamp.press('c')
	for k in range(20):
		t, bar, box = dqcamp.look()
		if bar.startswith('CAST SPELL ON WHOM'): break
		time.sleep(0.2)
	lit = [s for y, s, l in dqcamp.rows(t, 16, 100) if l]
	if not lit: print('STOP: no target lit'); break
	print('on', lit[0].split('  ')[0])
	t, bar, box = dqcamp.press('s'); print(i + 1, ' '.join(s.strip() for y, s, _ in t if y in (144, 152, 160)))
	dqcamp.press('e'); dqcamp.to_camp()
