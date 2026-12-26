#!/usr/bin/env python3
"""uacamp.py: camping in Unlimited Adventures (Heirs to Skull Crag) (Coach 44; dqcamp's shape). The menus and HP from
the screen (dqtext: exact), the square from RAM, the rest rule from the area's files (the zone of the square). Every
command starts from the walking menu or anywhere in camp and ends on the camp menu, unless --walk (then it leaves).

  uacamp.py party               the camp list (name, AC, HP now / max: max from RAM), the square, the zone's rest rule and the game's time
  uacamp.py fix [--times N]     FIX while someone's HP rose with the last FIX (up to N, default 4). UA shows FIX
                                only where the zone allows rest (absent: says so, exit 4)
  uacamp.py rest [--hours N] [--unsafe "REASON"]
                                THE REST GATE (from the files, no hand table): the zone of the square says forbidden
                                (UA has no REST there: refused, exit 4), a chance of a wanderer every so many minutes
                                (refused, exit 7, unless --unsafe "REASON": card 18), or safe. Then REST: the time the
                                game offers (what relearning takes); --hours N adds N hours (HOURS, ADD x N).
                                rest and fix save first (--slot S, default $UA_REST_SLOT or I; --no-save skips it)
  uacamp.py memorize MEMBER SPELL[*N] ... [--drop]   MAGIC, MEMORIZE for MEMBER: these chosen, N of each, then the
                                spells already queued to relearn (what casting queued: SPELLS OK? KEEP EXIT; UA's EXIT
                                clears them, so they are chosen again: Player 642), then KEEP; --drop leaves the old
                                queue out; a spell whose level is full is skipped ('NO FREE SLOT'; a part of the old
                                queue that found no slot is printed as NOT KEPT)
  uacamp.py spells [MEMBER...]  each member's SPELLS IN MEMORY (CAST's list)
  uacamp.py buffs "WHO:SPELL[:TARGET], ..."   cast a list of spells in camp, one call (Player wish 4); TARGET a part of
                                a member's name (when the spell asks CAST SPELL ON WHOM; default the caster)
  uacamp.py save SLOT NAME      SAVE to SLOT (A-J), EXIT PLAY? NO; checks the file changed; copies SAVGAM<S>.CSV and
                                VAULT<S>.DAT to $UA_LAB/saves/NAME/ and notes it in $UA_LAB/saves/index.tsv
  uacamp.py load SLOT           LOAD the slot (A-J) from camp, then the hall's BEGIN ADVENTURING; ends walking (after uaedit.py, load the
                                edited slot: the running game keeps its own copy until then)
  uacamp.py leave               back to the walking menu
Exit: 0 done; 3 a menu or text not expected (printed); 4 no REST / FIX here; 6 memorize refused; 7 rest refused.

Seen in coach_ua (Coach 43-44): the camp bar VIEW MAGIC REST ALT FIX LOAD SAVE EXIT where rest is allowed, VIEW MAGIC
ALT LOAD SAVE EXIT where the zone forbids it; MAGIC: CAST MEMORIZE SCRIBE DISPLAY EXIT; CAST: CLARANA'S SPELLS IN
MEMORY, bar CHOOSE SPELL CAST EXIT; SAVE: SAVE WHICH GAME A..J, then EXIT PLAY? YES NO.
"""
import hashlib, os, shutil, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u
import uabook as book
import uawalk

CAMP, MAGIC = 'VIEW MAGIC', 'CAST MEMORIZE'


def look():
	# the bar: every line from y 168; a long spell list reaches 168 (Player 629: ARDERIEL's read 'KNOCK CHOOSE SPELL
	# CAST EXIT'), so the bar's words are tested with 'in', not startswith
	t = u.text(); bar = ' '.join(u.lines(t, 168)); box = [s.strip() for y, s, _ in t if 128 <= y < 168 and s.strip()]
	return t, bar, box


def press(*keys, hold=0.4, t_max=8):
	"""Press keys, then wait for the screen to change and hold still (HOLD); the look."""
	u.keys(*keys, 'wait=0.05')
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
		if u.walking(bar): press('e', hold=0.8)
		elif 'EXIT PLAY' in bar: press('n')
		elif bar.startswith(('CHOOSE SPELL', MAGIC, 'REST DAYS', 'ORDER DROP')) or bar.split()[-1:] == ['EXIT']: press('e')
		else: press('Escape')
	t, bar, box = look(); sys.exit('uacamp: not in camp (the bar: %s)' % bar)


def party(t):
	"""[(name, ac, hp, lit)] from the camp's list (y 32-80)."""
	out = []
	for y, s, runs in t:
		if 32 <= y <= 80 and s.strip():
			p = s.split()
			if len(p) >= 3 and p[-1].lstrip('-').isdigit() and p[-2].lstrip('-').isdigit():
				out.append((' '.join(p[:-2]), int(p[-2]), int(p[-1]), any(r[2] == 0x55FFFF and r[0] < 33 for r in runs)))
	return out


def hp_line(t): return '  '.join('%s %d' % (n.split()[0], hp) for n, ac, hp, l in party(t))


def clock(t):
	return next((s.strip() for y, s, _ in t if y == 120 and s.strip()), '?')


def rule_here(m):
	x, y, f = m.square(); n = uawalk.loaded_area(m)
	if not n: return None, x, y, None
	return book.rest_rule(n, x, y), x, y, n


def cmd_party(m, a):
	t = to_camp()
	try:	# HP max from the game's RAM (the 398-byte records' chain: uasheet.ram_party)
		import uasheet; mx = {nm.upper(): (h, x) for o, nm, h, x, ac, th in uasheet.ram_party(m)}
	except (Exception, SystemExit) as e: mx = {}
	for n, ac, hp, l in party(t):
		h = mx.get(n.upper()); print('%-16s AC %3d HP %3d%s%s' % (n, ac, hp, ('/%d' % h[1]) if h else '', '  (lit)' if l else ''))
	z, x, y, n = rule_here(m)
	print('at %d,%d GEO%s, zone %s: rest %s; time %s' % (x, y, '%03d' % n if n else '?', z['name'] if z else '?', z['rule'] if z else '?', clock(t)))
	return 0


def gate(m, a, what):
	"""The rest gate from the files: 0 rest, 4 forbidden, 7 a wanderer's chance (refused unless --unsafe)."""
	z, x, y, n = rule_here(m)
	if not z: print('rest gate: the area not found in RAM: resting on the screen\'s word'); return 0
	if z['forbidden']: print('%s REFUSED (exit 4): GEO%03d zone %s at %d,%d forbids rest (UA shows no REST / FIX here)' % (what.upper(), n, z['name'], x, y)); return 4
	if z['chance']:
		if '--unsafe' in a:
			print('UNSAFE CAMP, resting anyway (%s): zone %s, %s' % (a[a.index('--unsafe') + 1], z['name'], z['rule'])); return 0
		safe = sorted({book.zones(n)[c['zone']]['name'] for _, _, c in book.squares(n) if not book.zones(n)[c['zone']]['chance'] and not book.zones(n)[c['zone']]['forbidden']})
		print('%s REFUSED (exit 7): GEO%03d zone %s at %d,%d: %s. Safe zones here: %s (uabook rest %d). Only where none is safe: --unsafe "REASON"'
			% (what.upper(), n, z['name'], x, y, z['rule'], ', '.join(safe) or 'none', n)); return 7
	print('rest gate: GEO%03d zone %s at %d,%d: safe' % (n, z['name'], x, y)); return 0


def save_first(m, a):
	if '--no-save' in a: return 0
	slot = (a[a.index('--slot') + 1] if '--slot' in a else os.environ.get('UA_REST_SLOT', 'I')).upper()
	name = a[a.index('--name') + 1] if '--name' in a else 'camp_%s_%s' % (os.environ.get('LEAD_RUN', 'run'), time.strftime('%H%M%S'))
	return cmd_save(m, [slot, name])


def cmd_fix(m, a):
	r = gate(m, a, 'fix') or save_first(m, a)
	if r: return r
	n_max = int(a[a.index('--times') + 1]) if '--times' in a else 4
	t = to_camp(); bar = look()[1]
	if ' FIX' not in bar: print('no FIX in this camp: %s' % bar); return 4
	print('before (%s): %s' % (clock(t), hp_line(t)))
	for i in range(n_max):
		before = [p[2] for p in party(t)]
		t, bar, box = press('f', hold=1.2, t_max=90)
		if box: print('  text: ' + ' | '.join(box))
		if not bar.startswith(CAMP): print('STOP (FIX %d): the bar: %s' % (i + 1, bar)); return 3
		print('FIX %d (%s): %s' % (i + 1, clock(t), hp_line(t)))
		if [p[2] for p in party(t)] == before: break
	return 0


def cmd_rest(m, a):
	r = gate(m, a, 'rest') or save_first(m, a)
	if r: return r
	t = to_camp(); bar = look()[1]
	if ' REST' not in bar: print('no REST in this camp: %s' % bar); return 4
	print('before (%s): %s' % (clock(t), hp_line(t)))
	t, bar, box = press('r')
	if '--hours' in a:
		press('h')
		for i in range(int(a[a.index('--hours') + 1])): press('a', hold=0.2)
		t, bar, box = look()
	rt = [s for y, s, _ in t if 'REST' in s and ':' in s]; print(rt[0].strip() if rt else 'REST TIME ?')
	if rt and rt[0].strip().endswith('00:00:00'): print('nothing to rest for (no spell to relearn)'); press('e'); return 0
	t, bar, box = press('r', hold=1.2, t_max=180)
	if box: print('  text: ' + ' | '.join(box))
	if not bar.startswith(CAMP): print('STOP: the bar: %s' % bar); [print('  ' + s) for s in u.lines(t) if s]; return 3
	print('after (%s): %s' % (clock(t), hp_line(t)))
	return 0


def select(who):
	"""Light the member whose name holds WHO on the camp list: Down (it wraps) until lit."""
	for n in range(8):
		t = u.text(); p = party(t)
		k = next((i for i, q in enumerate(p) if who.upper() in q[0]), None)
		if k is None: sys.exit('uacamp: no member %s (%s)' % (who, ', '.join(q[0] for q in p)))
		if p[k][3]: return p[k][0]
		u.keys('Down', 'wait=0.3')
	sys.exit('uacamp: could not light %s' % who)


def magic_for(who):
	to_camp(); name = select(who); t, bar, box = press('m')
	if not bar.startswith(MAGIC): sys.exit('uacamp: MAGIC gave the bar %s' % bar)
	return name


def rows(t, y0=24, y1=176):
	return [(y, s.strip(), any(r[2] == 0x55FFFF for r in runs)) for y, s, runs in t if y0 <= y < y1 and s.strip()]


def light(name, t_max=60):
	seen = None
	for n in range(t_max):
		t = u.text(); lit = [s for y, s, l in rows(t) if l]
		if lit and (lit[0] == name or lit[0].startswith(name)): return t
		key = tuple(s for y, s, l in rows(t))
		if lit and seen and lit[0] == seen[0] and key == seen[1] and n > 2: break
		seen = (lit[0] if lit else None, key)
		u.keys('Down', 'wait=0.2')
	return None


def read_list():
	out = []; prev = None; first = None
	for n in range(80):
		t = u.text(); r = [s for y, s, l in rows(t, 40)]; lit = [s for y, s, l in rows(t, 40) if l]
		if n and lit and lit[0] == first: break
		for s in r:
			if s not in out: out.append(s)
		if n == 0: first = lit[0] if lit else None
		k = (tuple(r), tuple(lit))
		if k == prev: break
		prev = k; u.keys('Down', 'wait=0.12')
	return '; '.join(out)


def cmd_spells(m, a):
	who = a or [p[0] for p in party(to_camp())]
	for w in who:
		name = magic_for(w); t, bar, box = press('c')
		if 'CHOOSE SPELL' not in bar: print('%s: no spells (%s)' % (name, bar)); to_camp(); continue
		print('%s: %s' % (name, read_list()))
		press('e'); to_camp()
	return 0


def queued(t):
	"""[(SPELL, n)]: the queue on MEMORIZE's SPELLS OK? screen ('*MAGIC MISSILE (4)')."""
	out = []
	for y, s, l in rows(t, 40, 185):
		if s.startswith('*'):
			k = s[1:].rstrip().rsplit('(', 1)
			out.append((k[0].strip() if len(k) == 2 and k[1].rstrip(')').isdigit() else s[1:].strip(), copies(s[1:])))
	return out


def cmd_memorize(m, a):
	if len(a) < 2: sys.exit('usage: uacamp.py memorize MEMBER SPELL[*N] ... [--drop]')
	drop = '--drop' in a; a = [x for x in a if x != '--drop']
	name = magic_for(a[0]); t, bar, box = press('m')
	old = []
	if 'SPELLS OK' in bar:
		# the queue (what casting spent: SPELLS OK? KEEP EXIT); UA's EXIT clears it (seen, Coach 58: STRANILLA's
		# '*MAGIC MISSILE (4)', EXIT, the grimoire showed 4 slots free, and MEMORIZE again showed no queue), so it is
		# chosen again below after the new spells (Player 642: keep the queue, add to it); --drop leaves it out
		old = queued(t)
		print('%s: queued before (%s): %s' % (name, 'dropped: --drop' if drop else 'chosen again after the new ones',
			', '.join('%s x%d' % q for q in old) or 'none'))
		t, bar, box = press('e')
	if 'CHOOSE SPELL MEMORIZE' not in bar: print('STOP: the bar: %s' % bar); return 3
	slots = lambda t: ' / '.join(s.strip() for y, s, _ in t if y in (144, 152) and ':' in s)
	print('%s: free slots %s' % (name, slots(t)))
	specs = [(x.partition('*')[0].upper().replace('_', ' '), int(x.partition('*')[2] or 1), False) for x in a[1:]]
	if not drop: specs += [(sp, k, True) for sp, k in old]
	full = False; lost = []
	for sp, k, was in specs:
		if full:
			print('  %s x%d: no slot left (skipped)' % (sp, k))
			if was: lost.append('%s x%d' % (sp, k))
			continue
		got = 0
		for i in range(k):
			if light(sp) is None:
				if was: print('  %s: not found in the grimoire' % sp); break
				print('NOT IN THE LIST: %s' % sp); to_camp(); return 6
			t0 = [s for y, s, l in rows(u.text())]; t, bar, box = press('m', hold=0.8)
			if 'CANNOT MEMORIZE' in ' '.join(u.lines(t)) or [s for y, s, l in rows(t)] == t0:
				print('  NO FREE SLOT for %s at its level (CANNOT MEMORIZE ANY MORE SPELLS)' % sp); break
			got += 1
			if 'SPELLS OK' in bar: full = True; break	# the last slot filled: UA asks SPELLS OK? KEEP EXIT by itself (seen)
		if was and got < k: lost.append('%s x%d' % (sp, k - got))
		print('  %s x%d of %d%s: free slots %s' % (sp, got, k, ' (the old queue)' if was else '', slots(t)))
	t, bar, box = look()
	if 'SPELLS OK' not in bar: t, bar, box = press('e')	# the last free slot filled brings SPELLS OK by itself
	kept = [s for y, s, l in rows(t, 40, 185) if s.startswith('*')]
	if 'SPELLS OK' in bar: press('k')
	print('%s kept: %s (learn them: uacamp.py rest)' % (name, ', '.join(kept)))
	if lost: print('%s: NOT KEPT from the old queue (no slot): %s' % (name, ', '.join(lost)))
	to_camp(); return 0


def copies(row):
	"""A CAST list row's count: 'CURE LIGHT WOUNDS (2)' 2, 'BLESS' 1."""
	k = row.rstrip().rsplit('(', 1)
	return int(k[1].rstrip(')')) if len(k) == 2 and k[1].rstrip(')').isdigit() else 1


def cmd_buffs(m, a):
	if not a: sys.exit('usage: uacamp.py buffs "WHO:SPELL[:TARGET], ..."')
	items = [x.strip() for x in ' '.join(a).split(',') if x.strip()]; r = 0
	for it in items:
		p = [x.strip() for x in it.split(':')]
		who, sp, tgt = p[0], p[1].upper(), (p[2] if len(p) > 2 and p[2] not in ('', '*') else None)
		name = magic_for(who); t, bar, box = press('c')
		if 'CHOOSE SPELL' not in bar: print('%s: no spells to cast (%s)' % (name, bar)); r = 3; to_camp(); continue
		lt = light(sp)
		if lt is None: print('%s: %s not in memory' % (name, sp)); r = 6; to_camp(); continue
		before = {s for y, s, l in rows(lt, 24, 168)}; was = next((s for y, s, l in rows(lt) if l), sp)
		t, bar, box = press('c', hold=0.8)
		# a spell on one member asks CAST SPELL ON WHOM (SELECT EXIT) with the caster lit: Down to the target, SELECT;
		# a party spell (BLESS) runs at once (seen, Coach 44)
		if 'ON WHOM' in bar:
			want = (tgt or name).upper()
			for i in range(8):
				p_ = party(u.text()); k = next((j for j, q in enumerate(p_) if want in q[0]), None)
				if k is None: print('%s: no member %s' % (name, want)); break
				if p_[k][3]: break
				u.keys('Down', 'wait=0.3')
			t, bar, box = press('s', hold=0.8)
		texts = [s for y, s, l in rows(t, 24, 168) if s not in before and not s.startswith('NAME')]
		while 'PRESS RETURN' in bar:
			t, bar, box = press('Return', hold=0.5); texts += [s for y, s, l in rows(t, 24, 168) if s not in before]
		# the list read afresh, always from a CAST list opened again (Player 631: the screen just after the cast still
		# showed BLESS, spent; Player 634 / Coach 55: so did UA's CHOOSE SPELL list it came back to, BLESS x1 -> x1
		# while `spells` showed it gone; PRAYER goes back to the camp menu instead)
		to_camp(); magic_for(who); t, bar, box = press('c')
		if 'CHOOSE SPELL' in bar:
			time.sleep(0.5); now = next((x for x in read_list().split('; ') if x == sp or x.startswith(sp + ' (')), None)
			n0, n1 = copies(was), copies(now) if now else 0
			now = '%s x%d -> x%d (%s)' % (sp, n0, n1, 'spent' if n1 < n0 else 'NOT spent')
		else: now = '%s x%d -> x0 (spent: no spells left to cast)' % (sp, copies(was))
		note = '  (harmless: the images from before are still up; Player 630)' if sp == 'MIRROR IMAGE' and 'UNAFFECTED' in ' '.join(texts) else ''
		print('%s casts %s%s: %s | %s%s' % (name, sp, (' on ' + (tgt or name)) if 'ON WHOM' in ' '.join(texts) or tgt else '',
			' / '.join(texts) or 'no message', now, note))
		to_camp()
	return r


def digest(p):
	try: return hashlib.md5(open(p, 'rb').read()).hexdigest()
	except OSError: return None


def cmd_save(m, a):
	if len(a) < 2: sys.exit('usage: uacamp.py save SLOT NAME')
	S = a[0].upper(); name = a[1]
	f = os.path.join(u.DSN, 'SAVE', 'SAVGAM%s.CSV' % S); v = os.path.join(u.DSN, 'SAVE', 'VAULT%s.DAT' % S)
	x, y, fc = m.square(); n = uawalk.loaded_area(m)
	t = to_camp(); h0 = (digest(f), os.path.getmtime(f) if os.path.exists(f) else 0)
	t, bar, box = press('s')
	if 'SAVE WHICH' not in bar: print('STOP: the bar: %s' % bar); return 3
	t, bar, box = press(S.lower(), hold=0.6, t_max=20)
	if 'EXIT PLAY' in bar: t, bar, box = press('n')
	for i in range(25):
		if os.path.exists(f) and (digest(f), os.path.getmtime(f)) != h0: break
		time.sleep(0.2)
	else: print('SLOT %s NOT WRITTEN (the bar: %s)' % (S, bar)); return 3
	d = os.path.join(u.LAB, 'saves', name); os.makedirs(d, exist_ok=True)
	shutil.copy2(f, d); shutil.copy2(v, d) if os.path.exists(v) else None
	with open(os.path.join(u.LAB, 'saves', 'index.tsv'), 'a') as o:
		o.write('%s\t%s\t%s\tGEO%03d\t%d,%d %s\t%s\n' % (time.strftime('%Y-%m-%d %H:%M'), name, S, n or 0, x, y, u.FACING.get(fc), os.environ.get('LEAD_RUN', '')))
	print('saved %s -> %s (GEO%03d at %d,%d)' % (S, d, n or 0, x, y))
	return 0


def cmd_load(m, a):
	"""LOAD from camp: the camp bar's LOAD, the slot letter; ends on the walking menu (the game asks nothing more)."""
	if not a: sys.exit('usage: uacamp.py load SLOT')
	S = a[0].upper(); f = os.path.join(u.DSN, 'SAVE', 'SAVGAM%s.CSV' % S)
	if not os.path.exists(f): print('no save in slot %s (%s)' % (S, f)); return 3
	to_camp(); t, bar, box = press('l')
	if 'LOAD ANYWAY' in bar: t, bar, box = press('y')	# GAME NOT SAVED. LOAD ANYWAY? (seen): what is unsaved is lost
	if 'WHICH' not in bar: print('STOP: the bar after LOAD: %s' % bar); return 3
	t, bar, box = press(S.lower(), hold=1.0, t_max=30)
	for i in range(20):
		if u.walking(bar): break
		if any('BEGIN ADVENTURING' in x for x in u.lines(t)): t, bar, box = press('b', hold=1.0, t_max=20); continue	# the hall (seen)
		if 'PRESS RETURN' in bar or 'RETURN' in bar.split(): t, bar, box = press('Return', hold=0.8)
		else: time.sleep(0.5); t, bar, box = look()
	if not u.walking(bar): print('STOP: after loading %s the bar: %s' % (S, bar)); [print('  ' + x) for x in box]; return 3
	x, y, fc = m.square(); print('loaded %s: GEO%03d at %d,%d %s' % (S, uawalk.loaded_area(m) or 0, x, y, u.FACING.get(fc))); return 0


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	cmd, a = argv[0], argv[1:]; walk = '--walk' in a; a = [x for x in a if x != '--walk']
	m = u.Mem()
	f = {'party': cmd_party, 'fix': cmd_fix, 'rest': cmd_rest, 'memorize': cmd_memorize, 'spells': cmd_spells,
		'buffs': cmd_buffs, 'save': cmd_save, 'load': cmd_load, 'leave': lambda m, a: 0}.get(cmd)
	if not f: sys.exit('uacamp: unknown command %s' % cmd)
	r = f(m, a) or 0
	if (walk or cmd == 'leave') and r in (0, 4, 7):
		to_camp(); t, bar, box = press('e', hold=0.8)
		if not u.walking(bar): print('not back on the walking menu: %s' % bar); return 3
	return r


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
