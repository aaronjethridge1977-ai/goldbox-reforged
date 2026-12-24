#!/usr/bin/env python3
"""dqcamp.py: The Dark Queen of Krynn: camping (Coach 38, the shared camp tool, as fight.py is for fights). HP and
the party come from the game's memory (fight.py's records), the menus from the screen (dqtext: exact). Every
command starts from the walking menu or anywhere in camp (it finds its way to the camp menu) and ends on the camp
menu, unless --walk (then it leaves camp). DISPLAY from the environment (:96 for the Player).

  dqcamp.py party               HP now / max, status (memory), and the game's time
  dqcamp.py fix [--times N]     FIX (the clerics cast their cures, then the party rests to relearn them), again
                                while someone is short of HP and the last FIX healed some (up to N, default 4)
  dqcamp.py rest [--hours N]    REST for the time the game offers (what relearning takes; 00:00:00: nothing to
                                relearn, no rest); --hours N adds N hours first (HOURS, ADD x N)
  THE SAFE-CAMP CHECK (Coach 41; rest and fix): first SAVE (--slot S, default $DQ_REST_SLOT or I; --name N, default
                                camp_<run>_<time>; --no-save skips it), then the area's rest variable is read from
                                that save against dqrest.json (the Tombs: [00AF] 0 = the main hall's side, safe);
                                off a safe square: REST REFUSED, exit 7 (walk to one). --unsafe "REASON" rests
                                anyway (card 18: only where no square is safe). An area with no row: a warning.
  dqcamp.py memorize MEMBER SPELL[*N] ...
                                MAGIC, MEMORIZE for MEMBER (a part of the name: BAND): the spells waiting to be
                                learnt (what casting queued: the game queues a cast spell again) are dropped (EXIT)
                                and these are chosen instead, N of each (default 1); then KEEP. Prints the list kept
                                and the slots left; a spell with no free slot or not in the grimoire stops it (exit 6).
                                Learn them with `rest` after.
  dqcamp.py spells [MEMBER...]  each member's SPELLS IN MEMORY (CAST's list, read to its end); default: everyone who
                                has a list
  dqcamp.py save SLOT NAME      SAVE to SLOT (A-J), EXIT TO DOS? NO; checks the slot's file changed; copies
                                SAVGAM<SLOT>.QSV and VAULT<SLOT>.DAT to $DQ_LAB/saves/NAME/ and notes it in
                                $DQ_LAB/saves/index.tsv (time, name, slot, map block, x,y, the run). DQ_LAB default
                                ~/gbr/player_lab/dq.
  dqcamp.py leave               back to the walking menu
  Options for all: --walk (leave camp at the end).
Exit: 0 done; 3 a menu or a text not expected (an encounter while resting: printed); 6 memorize refused;
7 rest / fix refused (not a safe camp).

Seen in coach3 c38 (2026-12-23, Luminari, slot E): FIX with SIR at 60/123 and BAND at 40/92 (HP set in RAM)
healed both to full in one FIX (3:47 -> 6:17 PM). Casting CURE LIGHT WOUNDS in camp queued it to be learnt again
(MEMORIZE showed *CURE LIGHT WOUNDS, SPELLS OK? KEEP EXIT); EXIT there dropped it (CLERIC : 1 slot free); REST then
offered 00:04:15, rested at once. SAVE: SAVE WHICH GAME A..J, then EXIT TO DOS? YES NO.
"""
import hashlib, json, os, shutil, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fight, dqwalk

ROOT = dqwalk.ROOT
LAB = os.environ.get('DQ_LAB', os.path.expanduser('~/gbr/player_lab/dq'))
CAMP, MAGIC = 'VIEW MAGIC', 'CAST MEMORIZE SCRIBE'   # a camp: VIEW MAGIC REST ...; in a town VIEW MAGIC ALT LOAD SAVE EXIT (Player 521, seen Coach 39)


def look(): return dqwalk.look()


def press(*keys, hold=0.35, t_max=8):
	"""Press keys, then wait for the screen to change and hold still (HOLD); the look."""
	t0, bar0, box0 = look()
	fight.keys(*keys, 'wait=0.05')
	t1 = time.time(); last = None; since = t1
	while True:
		t, bar, box = look(); k = (bar, tuple(box), tuple(s for y, s, _ in t if y < 124)); now = time.time()
		if k != last: last = k; since = now
		elif bar and now - since >= hold: return t, bar, box
		if now - t1 > t_max: return t, bar, box
		time.sleep(0.05)


def to_camp():
	for n in range(8):
		t, bar, box = look()
		if bar.startswith(CAMP): return t
		if dqwalk.walking(bar): press('e')
		elif 'SPELLS OK' in bar: press('k')
		elif 'EXIT TO DOS' in bar: press('n')
		elif bar.startswith(('CHOOSE SPELL', MAGIC, 'REST DAYS')) or bar.split()[-1:] == ['EXIT']: press('e')
		else: press('Escape')
	t, bar, box = look(); sys.exit('dqcamp: not in camp (the bar: %s)' % bar)


def lit_member(t):
	for y, s, runs in t:
		if 32 <= y <= 80 and any(r[2] == 0x55FFFF and r[0] < 33 for r in runs): return (y - 32) // 8   # the name's
			# columns, a 7th member at y 80: full HP shows cyan on every row (seen, Rematch 13 on :98; Player 526)
	return None


def select(m, who):
	"""Light the member whose name holds WHO on the camp's party list (it wraps): Down until it is lit."""
	names = [w.name for w in fight.party(m)]
	k = next((i for i, n in enumerate(names) if who.upper() in n), None)
	if k is None: sys.exit('dqcamp: no member %s (%s)' % (who, ', '.join(names)))
	for n in range(8):
		t = fight.text(); i = lit_member(t)
		if i == k: return names[k]
		fight.keys('Down', 'wait=0.3')
	sys.exit('dqcamp: could not light %s' % names[k])


def clock(t):
	for y, s, _ in t:
		if y == 120 and s.strip(): return s.strip()
	return '?'


def hp_line(m):
	return '  '.join('%s %d/%d%s' % (w.name.split()[0], w.hp, w.hpmax, '' if w.status == 0 else ' ' + w.st()) for w in fight.party(m))


def short(m): return [w.name for w in fight.party(m) if w.status == 0 and w.hp < w.hpmax]


def cmd_party(m, a):
	t = to_camp() if '--camp' in a else fight.text()
	for w in fight.party(m): print('%-16s HP %3d/%-3d %s' % (w.name, w.hp, w.hpmax, w.st()))
	print('time', clock(t))


REST_TABLE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dqrest.json')


def safe_camp(m, a):
	"""The safe-camp check (Coach 41; fight-card 18-19, Jeremy 2026-12-23 21:27 / 21:29): save first (the reload point
	a wandering fight can't have: --slot S, default $DQ_REST_SLOT or I; --name N), then read the area and its rest
	variable from that save against dqrest.json. Returns 0 (rest), 7 (refused: off the area's safe squares) or the
	save's own failure. --unsafe "REASON": rest anyway (card 18: where no square is safe, the safest one)."""
	slot = (a[a.index('--slot') + 1] if '--slot' in a else os.environ.get('DQ_REST_SLOT', 'I')).upper()
	name = a[a.index('--name') + 1] if '--name' in a else 'camp_%s_%s' % (os.environ.get('LEAD_RUN', 'run'), time.strftime('%H%M%S'))
	if '--no-save' not in a:
		r = cmd_save(m, [slot, name])
		if r: print('REST REFUSED: the save before it failed'); return r
	b = open(os.path.join(ROOT, 'SAVE', 'SAVGAM%s.QSV' % slot), 'rb').read()
	area = b[0x15]; rule = json.load(open(REST_TABLE)).get(str(area))
	x, y, f = dqwalk.pos(m)
	if not rule:
		print('safe camp: area %d has no row in dqrest.json: read the cluebook\'s Resting line (card 18); resting' % area)
		return 0
	v = b[int(rule['var'], 16) - 1]
	if v in rule['safe']:
		print('safe camp: %s at %d,%d: [%04X] = %d, safe. %s' % (rule['name'], x, y, int(rule['var'], 16), v, rule['book']))
		return 0
	if '--unsafe' in a:
		print('UNSAFE CAMP, resting anyway (%s): %s at %d,%d [%04X] = %d' % (a[a.index('--unsafe') + 1], rule['name'], x, y,
			int(rule['var'], 16), v))
		return 0
	print('REST REFUSED (exit 7): %s at %d,%d is not a safe camp ([%04X] = %d; safe: %s). %s Walk to a safe square, '
		'then rest (saved first: slot %s = %s). Only where no square is safe: --unsafe "REASON".' % (rule['name'], x, y,
		int(rule['var'], 16), v, rule['safe'], rule['book'], slot, name))
	return 7


def cmd_fix(m, a):
	n_max = int(a[a.index('--times') + 1]) if '--times' in a else 4
	r = safe_camp(m, a)
	if r: return r
	t = to_camp(); print('before (%s): %s' % (clock(t), hp_line(m)))
	for n in range(n_max):
		before = [w.hp for w in fight.party(m)]
		t, bar, box = press('f', hold=1.0, t_max=60)
		if box: print('  text: ' + ' | '.join(box))
		if not bar.startswith(CAMP): print('STOP (FIX %d): the bar: %s' % (n + 1, bar)); return 3
		after = [w.hp for w in fight.party(m)]
		print('FIX %d (%s): %s' % (n + 1, clock(t), hp_line(m)))
		if not short(m) or after == before: break
	left = short(m)
	if left: print('still short of HP: %s' % ', '.join(left))
	return 0


def cmd_rest(m, a):
	r = safe_camp(m, a)
	if r: return r
	t = to_camp(); print('before (%s): %s' % (clock(t), hp_line(m)))
	if 'REST' not in look()[1]: print('STOP: no REST in this camp (a town or the overland): %s' % look()[1]); return 4
	t, bar, box = press('r')
	if '--hours' in a:
		press('h')
		for i in range(int(a[a.index('--hours') + 1])): press('a', hold=0.2)
		t, bar, box = look()
	rt = [s for s in box if 'REST TIME' in s]; print(rt[0] if rt else 'REST TIME ?')
	if rt and rt[0].endswith('00:00:00'): print('nothing to rest for'); press('e'); return 0
	t, bar, box = press('r', hold=1.0, t_max=120)
	if box: print('  text: ' + ' | '.join(box))
	if not bar.startswith(CAMP): print('STOP: the bar: %s' % bar); return 3
	print('after (%s): %s' % (clock(t), hp_line(m)))
	return 0


def magic_for(m, who):
	to_camp(); name = select(m, who); t, bar, box = press('m')
	if not bar.startswith(MAGIC): sys.exit('dqcamp: MAGIC gave the bar %s' % bar)
	return name


def rows(t, y0=40, y1=176):
	return [(y, s.strip(), any(r[2] == 0x55FFFF for r in runs)) for y, s, runs in t if y0 <= y < y1 and s.strip()]


def light(name, t_max=60):
	"""Down until the lit row is NAME (exact, else the first lit row starting with it); its rows' text."""
	seen = None
	for n in range(t_max):
		t = fight.text(); lit = [s for y, s, l in rows(t) if l]
		if lit and (lit[0] == name or lit[0].startswith(name)): return t
		key = tuple(s for y, s, l in rows(t))
		if lit and seen and lit[0] == seen[0] and key == seen[1] and n > 2: break	# the end of the list (no move)
		seen = (lit[0] if lit else None, key)
		fight.keys('Down', 'wait=0.2')
	return None


def slots(t):
	return ' / '.join(s.strip() for y, s, _ in t if y in (144, 152) and ':' in s)


def cmd_memorize(m, a):
	if len(a) < 2: sys.exit('usage: dqcamp.py memorize MEMBER SPELL[*N] ...')
	name = magic_for(m, a[0]); t, bar, box = press('m')
	if 'SPELLS OK' in bar:
		print('%s: queued before (dropped): %s' % (name, ', '.join(s for y, s, l in rows(t, 40, 185) if s.startswith('*'))))
		t, bar, box = press('e')
	if not bar.startswith('CHOOSE SPELL MEMORIZE'): print('STOP: the bar: %s' % bar); return 3
	print('%s: free slots %s' % (name, slots(t)))
	for spec in a[1:]:
		sp, _, k = spec.partition('*'); sp = sp.upper().replace('_', ' ')
		for i in range(int(k or 1)):
			if light(sp) is None: print('NOT IN THE GRIMOIRE (or the list): %s' % sp); press('e'); press('k'); return 6
			s0 = slots(fight.text()); t, bar, box = press('m')
			if slots(t) == s0: print('NO FREE SLOT for %s (%s)' % (sp, s0)); press('e'); press('k'); return 6
		print('  %s x%s: slots %s' % (sp, k or 1, slots(t)))
	t, bar, box = press('e')
	kept = [s for y, s, l in rows(t, 40, 185) if s.startswith('*')]
	if 'SPELLS OK' in bar: press('k')
	print('%s kept: %s  (learn them: dqcamp.py rest)' % (name, ', '.join(kept)))
	to_camp(); return 0


def read_list():
	"""The CAST list, walked to its end with Down (it scrolls): its rows in order, grouped by the level headers."""
	out = []; prev = None; first = None
	for n in range(80):
		t = fight.text(); r = [s for y, s, l in rows(t)]; lit = [s for y, s, l in rows(t) if l]
		if n and lit and lit[0] == first: break	# the list wraps (seen: Down on the last spell lights the first)
		for s in r:
			if s not in out: out.append(s)
		if n == 0: first = lit[0] if lit else None
		k = (tuple(r), tuple(lit))
		if k == prev: break	# a Down that moved nothing: the end
		prev = k; fight.keys('Down', 'wait=0.12')
	groups = []
	for s in out:
		if s == 'SPECIAL' or s.endswith(' LEVEL'): groups.append([s.replace(' LEVEL', ''), []])
		elif groups: groups[-1][1].append(s)
		else: groups.append(['', [s]])
	return '; '.join('%s: %s' % (g, ', '.join(x)) for g, x in groups)


def cmd_spells(m, a):
	who = a or [w.name for w in fight.party(m)]
	for w in who:
		name = magic_for(m, w); t, bar, box = press('c')
		if not bar.startswith('CHOOSE SPELL CAST'): print('%s: no spells (%s)' % (name, bar)); to_camp(); continue
		print('%s: %s' % (name, read_list()))
		press('e'); to_camp()
	return 0


def digest(p):
	try: return hashlib.md5(open(p, 'rb').read()).hexdigest()
	except OSError: return None


def cmd_save(m, a):
	if len(a) < 2: sys.exit('usage: dqcamp.py save SLOT NAME')
	S = a[0].upper(); name = a[1]; f = os.path.join(ROOT, 'SAVE', 'SAVGAM%s.QSV' % S); v = os.path.join(ROOT, 'SAVE', 'VAULT%s.DAT' % S)
	where = (dqwalk.block(m), *dqwalk.pos(m))
	t = to_camp(); h0 = (digest(f), os.path.getmtime(f) if os.path.exists(f) else 0)
	t, bar, box = press('s')
	if 'SAVE WHICH' not in bar: print('STOP: the bar: %s' % bar); return 3
	t, bar, box = press(S.lower(), hold=0.6, t_max=20)
	if 'EXIT TO DOS' in bar: t, bar, box = press('n')
	for i in range(20):
		if (digest(f), os.path.getmtime(f)) != h0: break
		time.sleep(0.2)
	else: print('SLOT %s NOT WRITTEN (the bar: %s)' % (S, bar)); return 3
	d = os.path.join(LAB, 'saves', name); os.makedirs(d, exist_ok=True)
	shutil.copy2(f, d); shutil.copy2(v, d) if os.path.exists(v) else None
	with open(os.path.join(LAB, 'saves', 'index.tsv'), 'a') as o:
		o.write('%s\t%s\t%s\tblock %s\t%d,%d %s\t%s\n' % (time.strftime('%Y-%m-%d %H:%M'), name, S, *where, os.environ.get('LEAD_RUN', '')))
	print('saved %s -> %s (map block %s at %d,%d %s)' % (S, d, *where))
	return 0


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	cmd, a = argv[0], argv[1:]; walk = '--walk' in a; a = [x for x in a if x != '--walk']
	m = fight.Mem()
	f = {'party': cmd_party, 'fix': cmd_fix, 'rest': cmd_rest, 'memorize': cmd_memorize, 'spells': cmd_spells,
		'save': cmd_save, 'leave': lambda m, a: 0}.get(cmd)
	if not f: sys.exit('dqcamp: unknown command %s' % cmd)
	r = f(m, a) or 0
	if (walk or cmd == 'leave') and r == 0:
		to_camp(); t, bar, box = press('e')
		if not dqwalk.walking(bar): print('not back on the walking menu: %s' % bar); return 3
	return r


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
