#!/usr/bin/env python3
"""dqstart.py SLOT [--run NAME] [--no-boot]: The Dark Queen of Krynn: start a Player run in one call (Coach 38).
Boots DQK in DOSBox on $DISPLAY (stops any DOSBox on that display first; the pid goes to $DQ_LAB/run/dq.pid), loads SLOT (A-J: LOAD SAVED GAME,
TDQK), BEGIN ADVENTURING, answers the journal word (the box read exactly by dqtext; the word from the Journal's text),
makes the run's folder ($DQ_LAB/runs/NAME, NAME from --run or $LEAD_RUN) and prints where the party stands
(dqwalk.py where). --no-boot: the game is already at its title or main menu (or on the journal box).

Settings (environment; dq/env.sh sets them for the Player): DISPLAY, DQ_LAB (default ~/gbr/player_lab/dq),
DQ_CONF (DOSBox conf, default ~/gbr/player_lab/dq.conf), DQ_DOSBOX (the binary), DQ_ROOT (the game's folder),
DQ_JOURNAL (the Journal PDF).
Exit: 0 walking; 3 a screen not expected (printed); 4 the journal word was refused or not found.

Seen in coach3 c38 (2026-12-23): title bar PLAY DEMO QUIT (after Escape); p: the main menu (LOAD SAVED GAME ...);
l: LOAD FROM WHERE? TDQK DKK EXIT; t: LOAD WHICH GAME A..J; the slot: the party list; b: the box
JOURNAL, PAGE (13) / WHAT IS WORD # 8 / AFTER THE HEADING / DIETIES (the game's spelling; the Journal's heading is
Deities) / bar ENTER; the 8th word after the heading = WISDOM.
"""
import difflib, json, os, re, signal, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fight, dqwalk

H = os.path.expanduser('~/gbr/player_lab')
LAB = os.environ.get('DQ_LAB', H + '/dq')
CONF = os.environ.get('DQ_CONF', H + '/dq.conf')
DOSBOX = os.environ.get('DQ_DOSBOX', H + '/dosbox-staging-linux-x86_64-0.83.0-7b400/dosbox')
JOURNAL = os.environ.get('DQ_JOURNAL', '/mnt/d/ai_projects/goldbox-reforged/The Dark Queen of Krynn/Journal.pdf')


def screen():
	t = fight.text(); return t, ' '.join(fight.lines(t, 185)), [s.strip() for y, s, _ in t if s.strip()]


def wait_for(pred, t_max=30, keys=None, every=3.0):
	"""Poll the screen until pred(bar, lines); press KEYS every EVERY s while waiting (None: no keys)."""
	t0 = time.time(); last = 0
	while time.time() - t0 < t_max:
		t, bar, ls = screen()
		if pred(bar, ls): return t, bar, ls
		if keys and time.time() - last > every: fight.keys(*keys); last = time.time()
		time.sleep(0.2)
	t, bar, ls = screen(); print('STOP: waited %ds; the screen:' % t_max); [print('  ' + s) for s in ls]; sys.exit(3)


def mine(pid):
	try: return os.path.basename(os.readlink('/proc/%d/exe' % pid)).startswith('dosbox') and \
		('DISPLAY=' + os.environ['DISPLAY']).encode() in open('/proc/%d/environ' % pid, 'rb').read().split(b'\0')
	except (OSError, ValueError): return False


def boot():
	run = os.path.join(LAB, 'run'); os.makedirs(run, exist_ok=True); pf = os.path.join(run, 'dq.pid')
	try: old = int(open(pf).read().strip())
	except (OSError, ValueError): old = None
	# one game per display: stop the lab's last DOSBox and any other DOSBox on this display (the old pid files)
	gone = {old} if old and mine(old) else set()
	gone |= {int(d) for d in os.listdir('/proc') if d.isdigit() and mine(int(d))}
	for p in gone:
		try: os.kill(p, signal.SIGTERM); print('stopped dosbox pid %d' % p)
		except OSError: pass
	if gone: time.sleep(1.5)
	env = dict(os.environ, SDL_AUDIODRIVER='dummy')
	p = subprocess.Popen([DOSBOX, '-conf', CONF], cwd=run, env=env, stdin=subprocess.DEVNULL,
		stdout=open(os.path.join(run, 'dq_dosbox.log'), 'w'), stderr=subprocess.STDOUT, start_new_session=True)
	open(pf, 'w').write('%d\n' % p.pid); print('dosbox pid %d on %s (%s)' % (p.pid, os.environ['DISPLAY'], pf))
	return p.pid


def journal_text():
	cache = os.path.join(LAB, 'journal.txt')
	if not os.path.exists(cache):
		os.makedirs(LAB, exist_ok=True)
		subprocess.run(['pdftotext', JOURNAL, cache], check=True)
	return open(cache, errors='replace').read()


def answer(ls):
	"""The word from the box's lines (JOURNAL, PAGE (n) / WHAT IS WORD # k / AFTER THE HEADING / H...)."""
	k = next(int(re.search(r'# *(\d+)', s).group(1)) for s in ls if 'WORD #' in s)
	i = next(i for i, s in enumerate(ls) if 'AFTER THE HEADING' in s)
	head = ' '.join(s for s in ls[i + 1:] if s != 'ENTER')
	L = lambda s: re.sub(r'[^A-Z]', '', s.upper())
	txt = re.sub(r'-\n', '', journal_text()); lines = txt.split('\n'); best = None; br = 0
	for j, ln in enumerate(lines):
		if not ln.strip() or len(ln) > 3 * len(head) + 10: continue	# a heading is a short line
		r = difflib.SequenceMatcher(None, L(head), L(ln)).ratio()
		nxt = ' '.join(lines[j + 1:j + 3]).split()[:3] + ln.split()[-1:]
		if any(re.fullmatch(r'[0-9.]+', x) for x in nxt): continue	# a contents line
		if r > br: br, best = r, j
	if br < 0.7: print('heading not found: %s (best %.2f)' % (head, br)); sys.exit(4)
	words = ' '.join(lines[best + 1:best + 40]).split()
	w = re.sub(r'[^A-Za-z0-9]', '', words[k - 1]).lower()
	print('journal: word %d after %s (the Journal: %s, %.2f) = %s | %s' % (k, head, lines[best].strip(), br, w.upper(), ' '.join(words[:k + 1])))
	return w


def main(argv):
	if not argv or argv[0] in ('-h', '--help'): print(__doc__); return 0
	if 'DISPLAY' not in os.environ: sys.exit('dqstart: set DISPLAY (export DISPLAY=:96)')
	slot = argv[0].lower(); run = os.environ.get('LEAD_RUN', 'run')
	if '--run' in argv: run = argv[argv.index('--run') + 1]
	rd = os.path.join(LAB, 'runs', run); os.makedirs(rd, exist_ok=True)
	t0 = time.time()
	if '--no-boot' not in argv: boot(); time.sleep(4)
	t, bar, ls = screen()
	if 'WORD #' not in ' '.join(ls):
		# the title (any key: PLAY DEMO QUIT) -> p -> the main menu -> LOAD SAVED GAME
		t, bar, ls = wait_for(lambda b, l: 'PLAY DEMO' in b or 'LOAD SAVED GAME' in ' '.join(l), 40, keys=('Escape',), every=4)
		if 'PLAY DEMO' in bar: fight.keys('p'); wait_for(lambda b, l: 'LOAD SAVED GAME' in ' '.join(l), 15)
		fight.keys('l'); wait_for(lambda b, l: 'LOAD FROM WHERE' in b, 10)
		fight.keys('t'); wait_for(lambda b, l: 'LOAD WHICH GAME' in b, 10)
		fight.keys(slot); wait_for(lambda b, l: 'BEGIN ADVENTURING' in ' '.join(l) and any(s.startswith('NAME') for s in l), 20)
		fight.keys('b'); t, bar, ls = wait_for(lambda b, l: 'WORD #' in ' '.join(l) or b.startswith('AREA '), 20)
	if 'WORD #' in ' '.join(ls):
		time.sleep(0.5); t, bar, ls = screen(); w = answer(ls)
		fight.keys(*list(w), 'Return')
		t, bar, ls = wait_for(lambda b, l: b.startswith('AREA ') or 'WORD #' not in ' '.join(l) and b, 20)
		if not dqwalk.walking(bar):
			print('after the word: %s' % ' | '.join(ls)); return 4
	print('slot %s loaded in %.0f s; the run folder %s' % (slot.upper(), time.time() - t0, rd))
	# for the party gate (dqsheet.source_save): the slot this run's party came from
	sv = os.path.join(dqwalk.ROOT, 'SAVE', 'SAVGAM%s.QSV' % slot.upper())
	json.dump(dict(slot=slot.upper(), path=sv, time=time.time()), open(os.path.join(rd, 'loaded.json'), 'w'))
	m = fight.Mem(); dqwalk.cmd_where(m, {})
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
