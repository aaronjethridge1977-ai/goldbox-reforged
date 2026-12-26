#!/usr/bin/env python3
"""uamon.py: Unlimited Adventures monsters from the files (Coach 45; dqmon's shape): MONST.GLB (DISK2) with the
design's MONSTnnn.DAT overrides (HEIRS.DSN), each a 450-byte record: the 398-byte character record (uasheet.py's
map) and 52 bytes more.

  uamon.py N | NAME            one monster: HP, AC, THAC0, attacks and damage, level, move, XP, saves, spells, specials
  uamon.py list [TEXT]         every monster (or those whose name holds TEXT): number, name, HP, AC, THAC0, damage
  uamon.py fight AREA EVENT    a set fight's monsters (uabook event): each group's line, the count

The fields (seen, Coach 45: the file's record against the same monster's combat record and AIM's panel in the
Dutiocs fight: minotaur, ogre, hill giant, ogre mage): from the name, HP +33 (fixed: 30 / 22 / 52 / 41 as in the fight),
THAC0 base +31 (60 - x: 13 / 15 / 12 / 12, the combat record's +288), AC +83 (60 - x: the panel's AC 5 / 5 / 4 / 2;
the minotaur's file 6 read 5 in the fight), attacks x2 at +75 (2 = one a round), damage dice +77 and sides +79 (2D4,
1D10, 2D8, 1D10: the combat record's +293 / +295), move +40, level +41, the class levels +56+k, the saves +35..+39,
the spells +102 (CKIT's spell table); a second attack form at +76 / +78 / +80 / +82 (Coach 47: the snakes' and spiders'
only bite is there, the troll's 2 claws 1D4+4 and its 2D6 bite; uamon read only the first before). Coach 47: the XP
value is the word at name-12 (the Dutiocs fight: 4 x 1400 + 5 x 200 + 4 x 2256 + 1000 = 16,624, /6 = the 2,770 each
the game gave), the undead level the byte at name-6 (Pool's order: skeleton 1, zombie 2, ghoul 3, wight 5, wraith 7,
spectre 9, vampire 10, lich 12), and **the specials are the record's last 20 bytes (+430 on): effect ids**, one byte
each, 0 ends: the Gold Box effect numbering, the same as Dark Queen's (dqmon.py's FX names them; UA_FX below for the
ids dqmon lacks): 64 poison (the snakes, spiders: a snake's bite killed a thief, Coach 46), 101 / 102 drain (wight and
wraith one level, spectre and vampire two), 84 / 85 / 90 / 91 / 96 breath (red, white, green, blue, black), 100 dragon
fear, 98 / 6 / 93 immune to cold / electricity / fire, 103 / 125 / 60 weapons without a plus / under +2 / under +3,
58 a petrifying gaze, 65 a petrifying touch. The 32 bytes before (+398) hold item ids on the class-built monsters
(their gear; not read here).
Settings: uacore.py (UA_ROOT).
"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
for _d in ('../dqk', '.'):	# dqmon (the effect names): git's dqk folder, or its copy installed beside the ua tools
	_p = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), _d))
	if os.path.exists(os.path.join(_p, 'dqmon.py')) and _p not in sys.path: sys.path.append(_p)
import uacore as u
import uasheet
import dqmon

# Effect ids UA carries that dqmon.FX lacks or names only by the Krynn rule. *code*: the id's meaning in the Gold Box
# numbering as Talonius' Pools of Darkness reconstruction gives it (read for the numbering only) and it fits UA's
# carriers; *rule*: UA's own id (past PoD's list) or one PoD lacks: the AD&D rule for its carriers, a '?' in front;
# *seen*: watched in a UA fight (Coach 48-49: the snake nest with a lab override MONST066.DAT: the snake's record with
# the id, or the carrier's whole record). 216 / 217 (Coach 48-49, the snakes at 5 HP): each one downed got 225 (a count
# of 3 rounds) then 226 (3 HP back a round, up to full, dead or not); downed by a weapon it also got 218 (rounds, seen
# 4-13, one off a round) and rose OKAY at full HP when that ran out (seen three times; one rose, fled, was cut down and
# got a new 218 at once); downed by a Fireball (two) it got no 218 and stayed down at full HP: 217 is fire keeping it
# dead. 224 (the ghoul's whole record, Coach 49): a hit on a human or half-elf rolls a save ("IS UNAFFECTED") or "IS
# PARALYZED BY POISON" (effect 52, dur 10): seen four of five members held, then the next hit "SLAYS HELPLESS ... WITH
# ONE CRUEL BLOW" (to 0 HP, DYING); the elf (STRANILLA, ~8 hits) had no roll; LADY ILLIS (paladin, protection from evil
# 8) saved 7 of 7. 220 (the owlbear's): "HUGS X" (its second form, 2D6) seen only after its claws hit (4 of 7 hits,
# never after a miss, 9): each hug leaves 221 on the member. 223 (the hell hound's): "BREATHES FIRE" at one member every
# turn it had one in reach (5 of 5, 6 of 6), 7 damage (its level), 3 on a save, a bite besides some turns. 219
# (efreeti, Coach 53): fire resistance: a fire spell does 1 less a die, never under its dice count, then the save
# halves (lab nest, six efreeti, 219 cleared in RAM on three; one roll a Fireball: 6d6 rolled 20, 219 took 14 and 7
# on a save, cleared 10 on a save; 5d6 rolled 8, 219 took 5, cleared 8). A sword hurt it as usual.
UA_FX = {
	18: ('resists charm 30%', 'code'), 37: ('blinks (it phases about the arena)', 'code'),
	40: ("the rakshasa's protection (by the rule: spells under 8th level do nothing)", 'code'),
	45: ('protection from evil, 10-foot radius', 'code'), 58: ('petrifying gaze', 'code'),
	59: ('? a petrifying-gaze trait (basilisk, medusa, dracolisk)', 'rule'), 65: ('petrifying touch', 'code'),
	80: ('a luck stone', 'code'), 82: ('a blessed crossbow bolt kills it', 'code'), 89: ('a magic cloak', 'code'),
	99: ("the bulette's rake", 'code'), 105: ("a ranger's bonus damage against giants", 'code'),
	216: ('rises again: downed (dying or dead) by a weapon it gets 218, and stands at full HP when that runs out; 225 / 226 regenerate it', 'seen'),
	218: ('the count to rising again (rounds left, seen 4-13)', 'seen'),
	217: ('fire keeps it down: downed by fire it gets no 218 (regenerates to full, stays down)', 'seen'),
	219: ("the efreeti's fire resistance: a fire spell 1 less a die, never under its dice count", 'seen'),
	220: ("the owlbear's hug: after a claw hit, its second form (2D6); leaves 221 on the member", 'seen'),
	221: ('hugged by an owlbear (on the member; some stay after the fight)', 'seen'),
	223: ("the hell hound's fire breath: every round at one member, its level in damage (7), half on a save", 'seen'),
	224: ("the ghoul's paralysing touch: a hit on a non-elf, save or held (52, 10 rounds); the next hit slays the held member", 'seen'),
	225: ('regeneration starts in (rounds: 3)', 'seen'), 226: ('regenerates 3 HP a round', 'seen'),
}
FX_AT = 430	# the effect ids: the record's last 20 bytes

N = 96


def library():
	ua = u.reader()
	lib = dict(ua.read_library(open(os.path.join(u.ROOT, 'DISK2', 'MONST.GLB'), 'rb').read()))
	over = set()
	for p in glob.glob(os.path.join(u.DSN, 'MONST*.DAT')):
		k = int(re.search(r'MONST(\d+)', p).group(1)); lib[k] = open(p, 'rb').read(); over.add(k)
	return lib, over


def effects(r):
	"""[dict(id, what, tag)]: the record's special attacks and defences (dqmon's row shape)."""
	out = []
	for x in bytes(r)[FX_AT:FX_AT + 20]:
		if not x: break
		w, t = UA_FX.get(x) or dqmon.FX.get(x) or ('? id %d' % x, 'rule')
		out.append(dict(id=x, what=w, tag=t))
	return out


def UA_IMMUNE(ids):
	"""UA's own immunity ids in dqrace's words (Player 629: uapr rated the rakshasas as if our spells worked): 40 the
	rakshasa's spells under 8th level ('spells': dqrace then counts no spell damage or control on it; the party's 8th
	and 9th level spells are taken as stopped too)."""
	return ['spells under 8th level'] if 40 in ids else []


# Hold Person (Coach 57, coach_ua's nest with lab monsters): the record's race (name-8, CKIT's list: 0 elf, 1 half-elf,
# 2 dwarf, 3 gnome, 4 halfling, 5 human; 6 a monster) decides it, as the Rule Book says ('Hold Person may paralyze
# targets of character types (human, dwarf, etc.)'; Charm Person the same, not seen): thugs (5) with saves 25 IS HELD
# 5 of 5 (two of them 2x1), one set to 6 IS UNAFFECTED with saves 25. Every bugbear (6) is out; the drow (0), the
# human NPCs (5) can be held. A design file's monster (MONSTnnn.DAT) of a character race (name-8 under 6) loads into a
# fight with saves 0 (seen: a library thug and Heirs' own xelez-dar, race 0, copied to MONST066.DAT), and saves 0 IS
# UNAFFECTED every time by Hold Person (9 of 9 with Coach 56's). Coach 58: a race-6 one loads its class table's saves,
# not 0 and not the file's (seen: Khulzond, fighter 14, 5 6 7 5 8; the snake's record with the file's saves set to 25,
# fighter 4, 13 14 15 16 16): Heirs' 101 Khulzond, 102 mordroka, 108 keremish are race 6, only 109 xelez-dar is a
# person. Saves 0 is no sure save against a Fireball (seen: full damage twice, half once).
PERSON_RACES = 6
DAT_SAVES = [0, 0, 0, 0, 0]


def fields(r):
	r = bytes(r) + b'\0' * max(0, 450 - len(r)); n = N
	sp = uasheet.spells(); mem = []
	for x in r[n + 102:n + 150]:
		if not x: break
		mem.append(sp[x] if x < len(sp) else 'spell%d' % x)
	fx = effects(r); ids = {e['id'] for e in fx}
	lv = {uasheet.CLASS_K.get(k - 5, 'class%d' % (k - 5)): r[n + 56 + k] for k in range(5, 16) if r[n + 56 + k]}
	return dict(name=r[n:n + 16].split(b'\0')[0].decode('latin1'), hp=r[n + 33], thac0=60 - r[n + 31], ac=60 - r[n + 83],
		att=r[n + 75] / 2, dice=r[n + 77], sides=r[n + 79], bonus=r[n + 81], move=r[n + 40], level=r[n + 41], lv=lv,
		att2=r[n + 76] / 2, dice2=r[n + 78], sides2=r[n + 80], bonus2=r[n + 82] - 256 if r[n + 82] > 127 else r[n + 82],
		xp=r[n - 12] + 256 * r[n - 11], undead=r[n - 6], race=r[n - 8], person=r[n - 8] < PERSON_RACES, saves=list(r[n + 35:n + 40]), spells=mem, effects=fx,
		immune=[dqmon.IMMUNE[i] for i in sorted(ids) if i in dqmon.IMMUNE] + UA_IMMUNE(ids), half=[dqmon.HALF[i] for i in sorted(ids) if i in dqmon.HALF])


def attacks(f):
	"""The attack forms as text: '2 x 1D4+4, 2D6'."""
	out = []
	for a, d, s, b in ((f['att'], f['dice'], f['sides'], f['bonus']), (f['att2'], f['dice2'], f['sides2'], f['bonus2'])):
		if a and d and s: out.append('%s%dD%d%s' % (('%g x ' % a) if a != 1 else '', d, s, ('%+d' % b) if b else ''))
	return ', '.join(out) or 'no attack'


def specials(f, short=False):
	"""The specials as text (short: the ids' words up to the first ':' or '(')."""
	w = [e['what'] for e in f['effects']]
	if short: w = [x.split(' (')[0] if x.startswith('?') else re.split(r' \(|: ', x)[0] for x in w]
	return '; '.join(w)


def line(k, f, over=False):
	return '%3d %-16s HP %3d  AC %3d  THAC0 %2d  %s  level %d  move %d  XP %d%s%s%s' % (k, f['name'] + (' (Heirs)' if over else ''), f['hp'], f['ac'],
		f['thac0'], attacks(f), f['level'], f['move'], f['xp'], ('  undead %d' % f['undead']) if f['undead'] else '',
		('  spells: ' + ', '.join(f['spells'])) if f['spells'] else '', ('  [%s]' % specials(f, True)) if f['effects'] else '') + (
		'  (class-built: AC and weapon from its items; Sir Dutiocs fought at AC -3)' if f['ac'] == 10 and (f['dice'], f['sides']) == (1, 2) else '')


def find(lib, spec):
	if spec.isdigit(): return int(spec)
	w = spec.upper(); hit = [k for k, r in lib.items() if fields(r)['name'].upper() == w]
	if not hit and len(w) < 3:	# Player 642: a placeholder 'x' was taken for xelez-dar (the one name holding an X)
		sys.exit('uamon: no monster named %r; a part of a name needs 3 letters or more (or give its number)' % spec)
	hit = hit or [k for k, r in lib.items() if w in fields(r)['name'].upper()]
	if not hit: sys.exit('uamon: no monster %s' % spec)
	names = sorted({fields(lib[k])['name'].upper() for k in hit})
	if len(names) > 1:	# Player 642: `uapr H x --fight 18 12` took 'x' for xelez-dar (a part of its name) and rated it a foe
		sys.exit('uamon: %r is part of %d monster names (%s%s): give more of the name or its number' % (
			spec, len(names), ', '.join(names[:8]), ', ...' if len(names) > 8 else ''))
	return sorted(hit)[0]


def main(a):
	if not a or a[0] in ('-h', '--help'): print(__doc__); return 0
	lib, over = library()
	if a[0] == 'list':
		t = a[1].upper() if len(a) > 1 else ''
		for k in sorted(lib):
			f = fields(lib[k])
			if t in f['name'].upper(): print(line(k, f, k in over))
		return 0
	if a[0] == 'fight':
		import uabook
		n, e = int(a[1]), int(a[2]); ev = uabook.area(n)['events'][e]
		for i in range(1, 7):
			c, mk = ev.get('count_%d' % i), ev.get('monster_%d' % i)
			if c: print('%2d x %s' % (c, line(mk, fields(lib[mk]), mk in over) if mk in lib else 'monster %d' % mk))
		return 0
	k = find(lib, ' '.join(a)); f = fields(lib[k])
	print(line(k, f, k in over)); print('    saves %s; class levels %s' % (' '.join(map(str, f['saves'])), f['lv']))
	for e in f['effects']: print('    special %3d  %s (*%s*)' % (e['id'], e['what'], e['tag']))
	if f['immune']: print('    immune to: ' + ', '.join(f['immune']))
	if f['half']: print('    half damage from: ' + ', '.join(f['half']))
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
