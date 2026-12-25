#!/usr/bin/env python3
"""campcast.py WHO SPELL [TARGET] [--lose]: --lose answers YES to CAN'T BE CAST HERE... LOSE IT? (frees the slot; Player 593)
: cast one spell in camp by keys (Player 592's run, from dqcamp.py's helpers).
Selects WHO in ENCAMP, MAGIC, CAST, lights SPELL (light(): Down until lit), CAST; if a target list opens, lights
TARGET (exact name) and SELECTs it (prints the lit name first). Prints the bar and text after.
Folded into git by Coach 49 from Player 626's copy: on CAST SPELL ON WHOM the bar's own SELECT ('s'), not the stale
bar's first letter (Player 616's copy pressed 'c' there, so no targeted spell was ever cast)."""
import sys, os
sys.path.insert(0, os.environ.get('DQ_TOOLS', os.path.expanduser('~/gbr/player_lab/shared/dqk')))
import dqcamp, fight

def main(a):
	lose = '--lose' in a; a = [x for x in a if x != '--lose']
	if len(a) < 2: print(__doc__); return 2
	who, sp = a[0], a[1].upper(); tgt = a[2].upper() if len(a) > 2 else None
	m = fight.Mem()
	name = dqcamp.magic_for(m, who)
	t, bar, box = dqcamp.press('c')
	if not bar.startswith('CHOOSE SPELL CAST'): print('STOP: bar %s' % bar); return 3
	if dqcamp.light(sp) is None: print('NOT IN MEMORY: %s' % sp); dqcamp.press('e'); dqcamp.to_camp(); return 6
	t, bar, box = dqcamp.press('c')
	print('%s casts %s: bar %s' % (name, sp, bar))
	if bar.startswith('LOSE IT'):
		k = 'y' if lose else 'n'; t, bar, box = dqcamp.press(k); print('LOSE IT? -> %s: bar %s' % (k, bar))
		dqcamp.press('e'); dqcamp.to_camp(); return 0 if lose else 5
	if tgt:
		for n in range(12):
			t = fight.text(); lit = [s for y, s, l in dqcamp.rows(t, 16, 185) if l]
			if lit and lit[0].startswith(tgt): break
			fight.keys('Down', 'wait=0.4')
		print('lit: %s' % (lit[0] if lit else None))
		if not (lit and lit[0].startswith(tgt)): print('STOP: target not lit'); return 4
		t, bar, box = dqcamp.press("s")
	for y, s, l in t:
		if s.strip(): print('  %3d %s' % (y, s.strip()))
	dqcamp.press('e'); dqcamp.to_camp(); return 0

sys.exit(main(sys.argv[1:]))
