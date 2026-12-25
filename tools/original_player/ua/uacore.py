#!/usr/bin/env python3
"""uacore.py: what every Unlimited Adventures (Heirs to Skull Crag) tool shares (Coach 44): the settings, the screen
(grab, dqtext's exact read, keys), the game's RAM (DOSBox's emulated memory, the PSP from CKIT's MCB) and the area
file reader.

Settings (environment; the lab's env.sh sets them): DISPLAY (the lab's, default :95; never the Dark Queen's :96),
UA_LAB (default ~/gbr/player_lab/ua), UA_ROOT (the game copy, default $UA_LAB/uaroot), UA_CONF (default
$UA_LAB/ua.conf), UA_DOSBOX (the binary), UA_READER (the folder holding strongbox-dataset's uaformat.py and walk.py).

The reader: our own strongbox-dataset reader (`ua/uaformat.py`, `ua/walk.py`; private repo), imported from a pinned
clone, read only (the Lead, 2026-12-25 09:35, answer to Coach 43): ~/gbr/player_lab/shared/strongbox-dataset at
commit READER_COMMIT (install.sh checks it); UA_READER overrides the folder.
"""
import os, struct, subprocess, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.append(os.path.join(os.path.dirname(HERE), 'dqk'))	# dqtext, fight: a copy beside this file first (installed:
# shared/ua holds its own, so a live Dark Queen run's shared/dqk is never touched), else git's ../dqk
import dqtext

H = os.path.expanduser('~/gbr/player_lab')
os.environ.setdefault('DISPLAY', ':95')
LAB = os.environ.get('UA_LAB', H + '/ua')
ROOT = os.environ.get('UA_ROOT', LAB + '/uaroot')
CONF = os.environ.get('UA_CONF', LAB + '/ua.conf')
DOSBOX = os.environ.get('UA_DOSBOX', H + '/dosbox-staging-linux-x86_64-0.83.0-7b400/dosbox')
READER = os.environ.get('UA_READER', H + '/shared/strongbox-dataset/ua')
READER_COMMIT = '6e3530a'
KEYS = os.environ.get('DQ_KEYS', H + '/keys.py')
DSN = os.path.join(ROOT, 'HEIRS.DSN')
_fon = os.environ.get('DQ_FON', os.path.join(ROOT, 'DISK1', 'GAME.FON'))	# the same font as DQK's
if os.path.exists(_fon) and _fon != dqtext.FON: dqtext.FON = _fon; dqtext.G = dqtext._glyphs()

SQUARE = 0x3E454	# PSP + this: x, y, facing (0 N, 2 E, 4 S, 6 W) (Coach 43, seen)


def reader():
	"""strongbox-dataset's uaformat module (and its walk module as reader().walk)."""
	if READER not in sys.path: sys.path.insert(0, READER)
	try:
		import uaformat, walk
	except ImportError as e: sys.exit('uacore: the UA reader not found in %s (%s); set UA_READER' % (READER, e))
	uaformat.walk = walk
	return uaformat


# --- the screen ---------------------------------------------------------------------------------------------------
def grab():
	from PIL import ImageGrab
	return ImageGrab.grab(xdisplay=os.environ['DISPLAY'])


def text(im=None, box=None):
	return dqtext.read(im or grab(), box)


def lines(t, y0=0, y1=200):
	return [s.strip() for y, s, _ in t if y0 <= y < y1]


def keys(*steps):
	subprocess.run(['python3', KEYS, *steps], check=True, stdout=subprocess.DEVNULL)


def screen():
	"""(text, bar, lines): bar = the button rows (y 168 on) as one string, lines = every non-blank line."""
	t = text(); return t, ' '.join(lines(t, 168)), [s.strip() for y, s, _ in t if s.strip()]


def wait_for(pred, t_max=30, keys_=None, every=3.0, quiet=False):
	"""Poll the screen until pred(bar, lines); press KEYS_ every EVERY s while waiting. Exit 3 (the screen printed)
	when it never comes, or None when quiet."""
	t0 = time.time(); last = 0
	while time.time() - t0 < t_max:
		t, bar, ls = screen()
		if pred(bar, ls): return t, bar, ls
		if keys_ and time.time() - last > every: keys(*keys_); last = time.time()
		time.sleep(0.25)
	if quiet: return None
	t, bar, ls = screen(); print('STOP: waited %ds; the screen:' % t_max); [print('  ' + s) for s in ls]; sys.exit(3)


def walking(bar):
	return bar.startswith('AREA ') and ' ENCAMP' in bar


# --- the game's RAM -----------------------------------------------------------------------------------------------
def _fight():
	import fight
	return fight


def ckit_psp(m):
	"""CKIT's PSP (linear) from its DOS memory block (named CKIT, owned by itself)."""
	low = m.rd(0, 0xA0000); i = low.find(b'CKIT\0')
	while i >= 0:
		mm = i - 8
		if mm % 16 == 0 and low[mm] in (0x4D, 0x5A):
			owner = struct.unpack_from('<H', low, mm + 1)[0]
			if owner == mm // 16 + 1: return owner * 16
		i = low.find(b'CKIT\0', i + 1)
	sys.exit('uacore: CKIT is not running in this DOSBox (no memory block named CKIT)')


def mem_class():
	"""fight.py's Mem (the DOSBox on $DISPLAY, /proc/PID/mem) with CKIT's PSP."""
	F = _fight()
	class _M(F.Mem):
		def _psp(self_): return ckit_psp(self_)
	return _M


class Mem:
	"""The DOSBox on $DISPLAY: rd(linear, n); far(linear); psp = CKIT's PSP (linear) from its memory block."""
	def __init__(self):
		self.m = mem_class()()
		self.psp = self.m.psp

	def rd(self, lin, n): return self.m.rd(lin, n)

	def far(self, lin): return self.m.far(lin)

	def square(self):
		"""(x, y, facing) from RAM."""
		return tuple(self.rd(self.psp + SQUARE, 3))


FACING = {0: 'N', 2: 'E', 4: 'S', 6: 'W'}


# --- the save (HEIRS.DSN/SAVE/SAVGAMx.CSV, 10285 bytes) -----------------------------------------------------------
# Seen in coach_ua (Coach 44-45, save diffs round single events):
#   0x05 minutes (units), 0x06 minutes (tens), 0x07 the hour (0-23); 0x12 the area; 0x26 the difficulty;
#   0x42-0x43 and 0x16-0x17 the square (x, y); 1024-1026 x, y, facing (as DQK);
#   VARS: one byte a var from 0x44 (var 13 the keep pass, var 29 flag 10, var 22 Yemandra's quest: three seen);
#   RAN: one bit an event, bit RAN*8 + area*100 + (event-1), low bit first; set when the event runs (once or not,
#   chain members too: the caravan's e2-e4, the chapel's e78 / e35 / e9, Dutiocs' e64 / e65 all seen).
SAVE_VARS, SAVE_RAN, SAVE_AREA = 0x44, 524, 0x12


def save_path(s):
	"""A slot letter (A-J) or a path."""
	return s if os.path.exists(s) else os.path.join(DSN, 'SAVE', 'SAVGAM%s.CSV' % s.upper())


def save_bytes(s):
	p = save_path(s)
	if not os.path.exists(p): sys.exit('uacore: no save %s (%s)' % (s, p))
	return open(p, 'rb').read()


def ran_bit(area, event):
	"""(byte, mask) of the save's 'ran' bit for AREA's EVENT."""
	b = SAVE_RAN * 8 + area * 100 + event - 1
	return b // 8, 1 << (b % 8)


def ran(sb, area, event):
	i, m = ran_bit(area, event); return bool(sb[i] & m)
