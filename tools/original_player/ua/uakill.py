#!/usr/bin/env python3
"""uakill.py: the live edit for Unlimited Adventures (row 17; card 17's skip, Dark Queen's killearly for UA) (Coach 46).
Marks every foe of the fight that is loading DEAD in RAM, so the game ends the fight itself (THE PARTY HAS WON) and
gives the XP and the treasure as for a won fight.

  uakill.py [--wait S] [--dry]   watch up to S seconds (default 180) for the fight's foes; mark each new one; stop
                                 6 s after the first (a fight's foes load over a moment); --dry: print, write nothing
  Use: start it (in the background, or just before) and then step onto the fight's square or answer its prompt; or
  run it at the first member's menu of a fight already on screen. The game's next turn check ends the fight.

What it writes (uafight.py's record map, seen in the Dutiocs fight, Coach 45-46): in each foe's 398-byte record, from
the name (+96): the status at name-2 := 6 (DEAD), HP now at name+299 := 0, can act at name+286 := 0. A foe is one of
fight.py's combatants with side 1 AND the monster flag at name-1 set (the party, Sir Dutiocs and the road guards read
0 there). The side byte alone is not enough: as the Dutiocs fight loaded it read 1 on the party too (Coach 46: the
first version marked five members DEAD in the lab). Only foes OKAY with HP
above 0 are marked (the last fight's records, still in the table, are dead or gone), and never while the walking bar
is up (no fight on screen).
Settings: uacore.py (DISPLAY: the lab's DOSBox).
"""
import os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uafight	# fight.py with UA's tables and records
import fight

PRE = uafight.PRE
CONFUSED = {35, 77, 111}	# uafight's confusion ids (party records are kept on the party's side by uafight.combatants)
EDITS = ((PRE - 2, 6, 'status'), (PRE + 299, 0, 'HP'), (PRE + 286, 0, 'can act'))


def walking():
	try: bar = fight.screen()[1]
	except Exception: return False
	return 'ENCAMP' in bar and 'AREA' in bar


def main(a):
	if a and a[0] in ('-h', '--help', 'help'): print(__doc__); return 0
	wait = float(a[a.index('--wait') + 1]) if '--wait' in a else 180.0
	dry = '--dry' in a
	t0 = time.time(); done = {}; first = None
	while time.time() - t0 < wait:
		try:
			m = fight.Mem(); cs = [c for c in fight.combatants(m) if c.side == 1 and c.status == 0 and c.hp > 0 and c.size
				and (m.rd(c.rec + PRE - 1, 1)[0] == 1 or CONFUSED & {e[0] for e in c.effects(m)})]	# the monster flag too: the side
			# byte reads 1 on the party as a fight loads; a confused foe's flag reads 0 (Coach 56: uakill left one standing)
		except (Exception, SystemExit):
			cs = []
		new = [c for c in cs if c.rec not in done]
		if new and walking(): new = []
		if new:
			if first is None:
				first = time.time(); print('foes found after %.1f s' % (first - t0))
			w = None if dry else open('/proc/%d/mem' % m.pid, 'r+b', 0)
			for c in new:
				for off, val, what in EDITS:
					old = m.rd(c.rec + off, 1)[0]
					if w: w.seek(m.base + c.rec + off); w.write(bytes([val]))
					print('#%d %s rec %05X %s %d -> %d%s' % (c.id, c.name, c.rec, what, old, val, ' (dry)' if dry else ''))
				done[c.rec] = '#%d %s' % (c.id, c.name)
			if w: w.close()
			sys.stdout.flush()
		if first is not None and time.time() - first > 6: break
		time.sleep(0.1)
	print('marked %d foes: %s' % (len(done), ', '.join(done.values()) or 'none (no fight loaded in %.0f s)' % wait))
	try:	# a member on the foes' side (uafight's TURNED: confused, or charmed) is a foe to the game: no end while it lasts
		time.sleep(1.0); m = fight.Mem(); turned = [c.name for c in fight.combatants(m) if c.turned and c.hp > 0]
	except (Exception, SystemExit):
		turned = []
	if done and turned:
		print('WARNING: %s TURNED (on the foes\' side: confused or charmed): the game counts a member there as a foe, so '
			'the fight does not end while it lasts (seen in coach_ua, Coach 58: Khulzond\'s record marked DEAD at the load '
			'and mid-fight, a member TURNED each time: 12-22 ENDs, no CONTINUE BATTLE; Player 644\'s e12 and e39 of the '
			'same undead ended at once). END turns until it wears off, then END again' % ', '.join(turned))
	return 0 if done else 1


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
