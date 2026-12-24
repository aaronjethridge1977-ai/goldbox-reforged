#!/usr/bin/env python3
"""dqfights.py: the fight log (Coach 41, Jeremy 2026-12-23 21:29: "we need fewer random fights fought more quickly"):
one line per fight in the lab's fights.tsv ($DQ_LAB/fights.tsv; the Player copies it to the repo's
docs/progress/darkqueen-fights.tsv at the wrap-up), for the methods review and the KPI (wandering fights per Player
hour, minutes per wandering fight).

  dqfights.py add KIND AREA [--result R] [--tries N] [--min M] [--pr X] [--foes "NAME xN, ..."] [--mode M] [--note T]
        KIND: set | wander. RESULT: won | lost | handback | skipped (by edit) | fled. --pr: a set fight's predicted
        ratio (`dqrace.py pr PARTY MONSTERxN` or docs/strategy/darkqueen-pr.md). `fight.py auto` adds its own
        wander line (mode auto / quick, result, minutes, member turns).
  dqfights.py sum [--run PREFIX] [--hours H]
        per kind and mode: fights, won, minutes each (mean, max), tries; with --hours (the runs' wall hours, from
        hours.py), wandering fights per hour.
Columns: time run game kind area foes pr tries result minutes mode turns note.
"""
import os, sys, time

COLS = ('time', 'run', 'game', 'kind', 'area', 'foes', 'pr', 'tries', 'result', 'minutes', 'mode', 'turns', 'note')


def path():
	return os.path.join(os.environ.get('DQ_LAB', os.path.expanduser('~/gbr/player_lab/dq')), 'fights.tsv')


def add(kind, area, foes=None, pr='', tries=1, result='', minutes=0.0, mode='hand', turns='', note=''):
	p = path(); new = not os.path.exists(p)
	if isinstance(foes, dict): foes = ', '.join('%s x%d' % kv for kv in sorted(foes.items()))
	row = (time.strftime('%Y-%m-%dT%H:%M:%S'), os.environ.get('LEAD_RUN', ''), os.environ.get('OP_GAME', 'darkqueen'),
		kind, area, foes or '', pr, tries, result, '%.1f' % float(minutes), mode, turns, note)
	with open(p, 'a') as o:
		if new: o.write('\t'.join(COLS) + '\n')
		o.write('\t'.join(str(x).replace('\t', ' ') for x in row) + '\n')
	print('fights.tsv: %s' % ' | '.join(str(x) for x in row[3:] if x != ''))


def rows():
	try: f = open(path())
	except OSError: return []
	head = f.readline().rstrip('\n').split('\t')
	return [dict(zip(head, l.rstrip('\n').split('\t'))) for l in f if l.strip()]


def cmd_sum(a):
	pre = a[a.index('--run') + 1] if '--run' in a else ''
	hrs = float(a[a.index('--hours') + 1]) if '--hours' in a else None
	rs = [r for r in rows() if r.get('run', '').startswith(pre)]
	groups = {}
	for r in rs: groups.setdefault((r['kind'], r['mode']), []).append(r)
	for (k, md), g in sorted(groups.items()):
		mins = [float(r['minutes'] or 0) for r in g]
		won = sum(1 for r in g if r['result'] == 'won')
		print('%-7s %-6s fights %3d  won %3d  minutes each %.1f (max %.1f)  tries %d' % (k, md, len(g), won,
			sum(mins) / len(mins), max(mins), sum(int(r['tries'] or 1) for r in g)))
	w = [r for r in rs if r['kind'] == 'wander']
	if hrs: print('wandering fights per Player hour: %.2f (%d in %.2f h)' % (len(w) / hrs, len(w), hrs))
	return 0


def main(a):
	if not a or a[0] in ('-h', '--help'): print(__doc__); return 0
	if a[0] == 'sum': return cmd_sum(a[1:])
	if a[0] != 'add' or len(a) < 3: sys.exit('usage: dqfights.py add KIND AREA [...] | sum')
	kind, area = a[1], a[2]
	if kind not in ('set', 'wander'): sys.exit('dqfights.py: KIND is set or wander')
	o = lambda k, d='': a[a.index(k) + 1] if k in a else d
	add(kind, area, foes=o('--foes'), pr=o('--pr'), tries=o('--tries', 1), result=o('--result'),
		minutes=o('--min', 0), mode=o('--mode', 'hand'), note=o('--note'))
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
