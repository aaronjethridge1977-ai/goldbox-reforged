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


class Mem:
	"""The DOSBox on $DISPLAY: rd(linear, n); psp = CKIT's PSP (linear) from its memory block."""
	def __init__(self):
		M = _fight().Mem
		class _M(M):
			def _psp(self_):
				low = self_.rd(0, 0xA0000); i = low.find(b'CKIT\0')
				while i >= 0:
					mm = i - 8
					if mm % 16 == 0 and low[mm] in (0x4D, 0x5A):
						owner = struct.unpack_from('<H', low, mm + 1)[0]
						if owner == mm // 16 + 1: return owner * 16
					i = low.find(b'CKIT\0', i + 1)
				sys.exit('uacore: CKIT is not running in this DOSBox (no memory block named CKIT)')
		self.m = _M()
		self.psp = self.m.psp

	def rd(self, lin, n): return self.m.rd(lin, n)

	def square(self):
		"""(x, y, facing) from RAM."""
		return tuple(self.rd(self.psp + SQUARE, 3))


FACING = {0: 'N', 2: 'E', 4: 'S', 6: 'W'}
