import sys, os
sys.path.insert(0, os.environ['DQ_TOOLS']); import dqcamp, fight
tgt = sys.argv[1].upper()
for n in range(10):
	t = fight.text(); lit = [s for y, s, l in dqcamp.rows(t, 16, 100) if l]
	if lit and lit[0].startswith(tgt): break
	fight.keys('Down', 'wait=0.3')
else: print('not lit', lit); sys.exit(4)
t, bar, box = dqcamp.press('s'); print(' | '.join(s.strip() for y, s, _ in t if 136 <= y < 185 and s.strip()))
dqcamp.to_camp()
