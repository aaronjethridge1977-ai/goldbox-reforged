#!/usr/bin/env python3
"""buff.py WHO SPELL [TARGET]: cast SPELL in camp (Player 593). Waits for the target list after CAST (it comes late),
lights TARGET (a prefix of the name; Down) and SELECTs; with no target list, prints what the game shows. Stops (exit 5)
on any other bar (prints it: e.g. a Fire Shield menu) and leaves the game there."""
import sys, os, time
sys.path.insert(0, os.environ['DQ_TOOLS']); import dqcamp, fight
who, sp = sys.argv[1], sys.argv[2].upper(); tgt = sys.argv[3].upper() if len(sys.argv) > 3 else None
m = fight.Mem(); name = dqcamp.magic_for(m, who); t, bar, box = dqcamp.press('c')
if dqcamp.light(sp) is None: print('NOT IN MEMORY: %s' % sp); dqcamp.to_camp(); sys.exit(6)
fight.keys('c')
t0 = time.time()
while time.time() - t0 < 6:
	time.sleep(0.4); t, bar, box = dqcamp.look()
	if not bar.startswith('CHOOSE SPELL CAST'): break
txt = lambda t: ' | '.join(s.strip() for y, s, _ in t if 136 <= y < 185 and s.strip())
if bar.startswith('CAST SPELL ON WHOM'):
	if not tgt: print('target list, none given'); dqcamp.to_camp(); sys.exit(4)
	for n in range(10):
		t = fight.text(); lit = [s for y, s, l in dqcamp.rows(t, 16, 100) if l]
		if lit and lit[0].startswith(tgt): break
		fight.keys('Down', 'wait=0.3')
	else: print('STOP: target not lit', lit); dqcamp.to_camp(); sys.exit(4)
	t, bar, box = dqcamp.press('s'); print('%s: %s on %s: %s' % (name, sp, tgt, txt(t)))
elif bar.startswith('CHOOSE SPELL CAST') or bar.startswith(dqcamp.CAMP) or bar.startswith(dqcamp.MAGIC):
	t = fight.text(); print('%s: %s: %s' % (name, sp, txt(t)))
else:
	print('%s: %s: OTHER BAR %s | %s' % (name, sp, bar, txt(t))); sys.exit(5)
dqcamp.to_camp()
