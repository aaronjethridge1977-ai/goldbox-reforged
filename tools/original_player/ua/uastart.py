#!/usr/bin/env python3
"""uastart.py SLOT [--run NAME] [--no-boot] [--word WORD]: Unlimited Adventures, Heirs to Skull Crag: start a Player
run in one call (Coach 44).
Boots CKIT in DOSBox on $DISPLAY (starts Xvfb there if no X server is up: run/xvfb.pid; stops any DOSBox on that
display first; the pid goes to $UA_LAB/run/ua.pid),
answers the journal word asked at boot (the box read exactly by dqtext; the word from the Rule Book, Manual.pdf),
PLAY THE GAME (HEIRS.DSN, the default design), LOAD SAVED GAME, SLOT (A-J), BEGIN ADVENTURING, pages through the
opening texts (printed), makes the run's folder ($UA_LAB/runs/NAME, NAME from --run or $LEAD_RUN) and prints where
the party stands (square and facing from RAM, the screen's square, the bar).
--no-boot: the game is already up (on the word box, the design menu or the hall). --word: type WORD instead (a test).

Settings: uacore.py (DISPLAY, UA_LAB, UA_ROOT, UA_CONF, UA_DOSBOX); UA_MANUAL (default $UA_ROOT/Manual.pdf).
Exit: 0 walking; 3 a screen not expected (printed); 4 the word was refused or not found.

Seen in coach_ua (Coach 43-44, GOG build): the box "RULE BOOK, PAGE (2) / WHAT IS WORD # 4 / AFTER THE HEADING /
BEGINNING TO PLAY", bar ENTER; the 4th word after the heading = RUNNING ("When you start running UNLIMITED ...").
"""
import difflib, html as H, json, os, re, signal, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uacore as u

MANUAL = os.environ.get('UA_MANUAL', os.path.join(u.ROOT, 'Manual.pdf'))


def mine(pid):
	try: return os.path.basename(os.readlink('/proc/%d/exe' % pid)).startswith('dosbox') and \
		('DISPLAY=' + os.environ['DISPLAY']).encode() in open('/proc/%d/environ' % pid, 'rb').read().split(b'\0')
	except (OSError, ValueError): return False


def boot():
	if os.environ['DISPLAY'] == ':96': sys.exit('uastart: :96 is the Dark Queen run\'s display; use the UA lab\'s (env.sh)')
	run = os.path.join(u.LAB, 'run'); os.makedirs(run, exist_ok=True); pf = os.path.join(run, 'ua.pid')
	d = os.environ['DISPLAY'].lstrip(':').split('.')[0]
	try: up = os.path.exists('/proc/%d' % int(open('/tmp/.X%s-lock' % d).read().strip()))
	except (OSError, ValueError): up = False
	if not up:	# the lab's own display, started once (it stays up between runs)
		x = subprocess.Popen(['Xvfb', ':' + d, '-screen', '0', '800x600x24'], stdin=subprocess.DEVNULL,
			stdout=open(os.path.join(run, 'xvfb.log'), 'w'), stderr=subprocess.STDOUT, start_new_session=True)
		open(os.path.join(run, 'xvfb.pid'), 'w').write('%d\n' % x.pid); print('Xvfb :%s started, pid %d' % (d, x.pid)); time.sleep(1.5)
	gone = {int(d) for d in os.listdir('/proc') if d.isdigit() and mine(int(d))}
	for p in gone:
		try: os.kill(p, signal.SIGTERM); print('stopped dosbox pid %d' % p)
		except OSError: pass
	if gone: time.sleep(1.5)
	env = dict(os.environ, SDL_AUDIODRIVER='dummy')
	p = subprocess.Popen([u.DOSBOX, '-conf', u.CONF], cwd=run, env=env, stdin=subprocess.DEVNULL,
		stdout=open(os.path.join(run, 'ua_dosbox.log'), 'w'), stderr=subprocess.STDOUT, start_new_session=True)
	open(pf, 'w').write('%d\n' % p.pid); print('dosbox pid %d on %s (%s)' % (p.pid, os.environ['DISPLAY'], pf))
	return p.pid


def manual_lines():
	"""[(page, x0, y0, x1, text)] for every line of the Manual (pdftotext -bbox-layout, cached in $UA_LAB). The Manual's
	pages are two-column spreads with boxes: the flat text puts a box between a heading and its prose, so the word is
	counted down the heading's own column."""
	cache = os.path.join(u.LAB, 'manual_lines.json')
	if os.path.exists(cache): return json.load(open(cache))
	os.makedirs(u.LAB, exist_ok=True)
	html = subprocess.run(['pdftotext', '-bbox-layout', MANUAL, '-'], capture_output=True, check=True).stdout.decode('utf-8', 'replace')
	out = []
	for pn, page in enumerate(html.split('<page ')[1:]):
		for m in re.finditer(r'<line xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">(.*?)</line>', page, re.S):
			words = re.findall(r'>([^<]*)</word>', m.group(5))
			t = ' '.join(H.unescape(w) for w in words).strip()
			if t: out.append([pn, float(m.group(1)), float(m.group(2)), float(m.group(3)), t])
	json.dump(out, open(cache, 'w'))
	return out


def answer(ls):
	"""The word from the box's lines (RULE BOOK, PAGE (n) / WHAT IS WORD # k / AFTER THE HEADING / H... / ENTER).
	The heading: a short line of the Manual matching the box's, with prose under it in its column (the contents page
	lists the same headings with none); the words are counted down that column, then on into the next one."""
	k = next(int(re.search(r'# *(\d+)', s).group(1)) for s in ls if 'WORD #' in s)
	i = next(i for i, s in enumerate(ls) if 'AFTER THE HEADING' in s)
	head = ' '.join(s for s in ls[i + 1:] if s != 'ENTER' and not s.startswith('ENTER '))
	L = lambda s: re.sub(r'[^A-Z]', '', s.upper())
	ml = manual_lines(); best = None; br = 0; bw = None
	for j, (pn, x0, y0, x1, t) in enumerate(ml):
		if len(t) > 3 * len(head) + 10: continue	# a heading is a short line
		r = difflib.SequenceMatcher(None, L(head), L(t)).ratio()
		if r < 0.7 or r < br: continue
		col = sorted((l for l in ml if l[0] == pn and abs(l[1] - x0) < 20 and l[2] > y0 + 2), key=lambda l: l[2])
		col += sorted((l for l in ml if l[0] == pn and l[1] > x0 + 60 and l[1] < x0 + 260), key=lambda l: (l[1] // 40, l[2]))	# the next column
		words = ' '.join(l[4] for l in col[:12]).split()
		if len(col) < 3 or len(col[0][4].split()) < 3 or len(words) < max(12, k + 1): continue	# no prose: contents
		if r > br: br, best, bw = r, t, words
	if br < 0.7: print('heading not found: %s (best %.2f)' % (head, br)); sys.exit(4)
	w = re.sub(r'[^A-Za-z0-9]', '', bw[k - 1]).lower()
	print('rule book: word %d after %s (the Manual: %s, %.2f) = %s | %s' % (k, head, best, br, w.upper(), ' '.join(bw[:k + 1])))
	return w


def where():
	m = u.Mem(); x, y, f = m.square()
	t, bar, ls = u.screen()
	if not u.walking(bar): print('where: %d,%d %s (RAM, PSP %05X) | not walking: %s' % (x, y, u.FACING.get(f, f), m.psp, bar)); return x, y, f
	sq = next((s for s in u.lines(t, 100, 110) if re.fullmatch(r'\d+,\d+', s)), '?')
	print('where: %d,%d %s (RAM, PSP %05X) | screen %s | %s' % (x, y, u.FACING.get(f, f), m.psp, sq, bar))
	return x, y, f


def main(argv):
	if not argv or argv[0] in ('-h', '--help', 'help'): print(__doc__); return 0
	if not re.fullmatch(r'[A-Ja-j]', argv[0]):	# Coach 50: 'uastart.py help' booted (stopping the Player's DOSBox on :95)
		print('uastart.py: SLOT must be a letter A-J, not %r (nothing started)' % argv[0]); return 2
	slot = argv[0].lower(); run = os.environ.get('LEAD_RUN', 'run')
	if '--run' in argv: run = argv[argv.index('--run') + 1]
	word = argv[argv.index('--word') + 1].lower() if '--word' in argv else None
	rd = os.path.join(u.LAB, 'runs', run); os.makedirs(rd, exist_ok=True)
	t0 = time.time()
	if '--no-boot' not in argv: boot(); time.sleep(5)
	isbox = lambda l: 'WORD #' in ' '.join(l)
	isdesign = lambda l: 'PLAY THE GAME' in ' '.join(l)
	ishall = lambda l: 'BEGIN ADVENTURING' in ' '.join(l)
	t, bar, ls = u.wait_for(lambda b, l: isbox(l) or isdesign(l) or ishall(l), 90)
	if isbox(ls):
		time.sleep(0.5); t, bar, ls = u.screen(); w = word or answer(ls)
		u.keys(*list(w), 'Return')
		r = u.wait_for(lambda b, l: not isbox(l) and (isdesign(l) or ishall(l)), 20, quiet=True)
		if not r:
			t, bar, ls = u.screen(); print('after the word %s: %s' % (w.upper(), ' | '.join(ls))); return 4
		t, bar, ls = r
		print('word %s taken' % w.upper())
	if isdesign(ls):
		u.keys('p'); t, bar, ls = u.wait_for(lambda b, l: ishall(l), 30)
	u.keys('l'); u.wait_for(lambda b, l: 'LOAD WHICH GAME' in b, 10)
	u.keys(slot); u.wait_for(lambda b, l: ishall(l) and any(s.startswith('NAME') for s in l), 20)
	u.keys('b')
	n = 0; menu = None; time.sleep(1.5)
	while True:
		# a text (PRESS RETURN), the adventure bar, or another menu (the shipped start ends on the caravan's purse:
		# VIEW TAKE POOL SHARE EXIT): the tool stops there for the Player
		t, bar, ls = u.wait_for(lambda b, l: b and 'ADVENTURING' not in ' '.join(l), 30)
		if u.walking(bar): break
		body = [s for y, s, _ in t if y < 168 and s.strip() and y >= 128]
		if 'PRESS RETURN' not in bar and 'PRESS ENTER' not in bar:
			time.sleep(1.0); t, bar, ls = u.screen()
			if u.walking(bar): break
			if 'PRESS RETURN' not in bar: menu = bar; break
		print('text: ' + ' / '.join(s.strip() for s in body))
		u.keys('Return'); time.sleep(1.0); n += 1
		if n > 30: print('STOP: 30 texts'); return 3
	print('slot %s loaded in %.0f s (%d texts); the run folder %s' % (slot.upper(), time.time() - t0, n, rd))
	if menu:
		print('the game waits on a menu: %s' % menu); [print('  ' + s) for s in ls]
	sv = os.path.join(u.DSN, 'SAVE', 'SAVGAM%s.CSV' % slot.upper())
	json.dump(dict(slot=slot.upper(), path=sv, time=time.time()), open(os.path.join(rd, 'loaded.json'), 'w'))
	where()
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
