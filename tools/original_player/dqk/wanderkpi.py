#!/usr/bin/env python3
"""wanderkpi.py N [N...]: the wandering-fight KPI from the Player logs (Coach 41; Jeremy 2026-12-23 21:29, "fewer
random fights fought more quickly"). Read only, ~/gbr/lead/logs/player_N.log (stream-json, as hours.py).

A wandering fight starts at a camp call (dqc, dqcamp.py or a fork as local/dqcamp7.py: rest or fix) whose result shows the rest broken (STOP: the
bar, AWAKEN, SURROUND, ATTACK) and ends at the first later result with THE PARTY HAS WON (won), a reload
(start.sh / dqstart.py: lost or reloaded) or the run's end. A `dqf auto` result (WON / HANDBACK in N min) is counted
the same way (fights.tsv holds its own line). Prints each fight (run, start, minutes, end) and per run: wall hours (first
to last message), wandering fights, per hour, minutes each. Wanderers met while walking aren't counted (no marker yet).
"""
import json, os, re, sys
LOGS = os.path.expanduser('~/gbr/lead/logs')
CAMP = re.compile(r"\b(dqc|dqcamp\w*\.py)\s+(rest|fix)\b")
BROKEN = re.compile(r'STOP: the bar|AWAKEN|SURROUND|ATTACK!|REST REFUSED')
WON = re.compile(r'THE PARTY HAS WON|\bWON in [\d.]+ min')
RELOAD = re.compile(r'\b(start\.sh|dqstart\.py)\b')


def ts(s):
	from datetime import datetime
	return datetime.fromisoformat(s.replace('Z', '+00:00'))


def text_of(c):
	x = c.get('content')
	if isinstance(x, list): return ' '.join(i.get('text', '') for i in x if isinstance(i, dict))
	return str(x or '')


def scan(n):
	calls = {}; ev = []; t_first = t_last = None
	for line in open('%s/player_%d.log' % (LOGS, n), errors='replace'):
		try: d = json.loads(line)
		except Exception: continue
		if 'timestamp' not in d: continue
		t = ts(d['timestamp']); t_first = t_first or t; t_last = t
		if d.get('type') == 'assistant':
			for c in d['message'].get('content', []):
				if c.get('type') == 'tool_use' and c.get('name') == 'Bash':
					calls[c['id']] = (c.get('input') or {}).get('command', '')
					if RELOAD.search(calls[c['id']]): ev.append((t, 'reload', ''))
		elif d.get('type') == 'user':
			for c in (d.get('message', {}).get('content') or []):
				if isinstance(c, dict) and c.get('type') == 'tool_result' and c.get('tool_use_id') in calls:
					cmd = calls[c['tool_use_id']]; out = text_of(c)
					if CAMP.search(cmd) and BROKEN.search(out) and 'REST REFUSED' not in out: ev.append((t, 'start', cmd))
					if WON.search(out): ev.append((t, 'won', ''))
	fights = []; cur = None
	for t, k, c in ev:
		if k == 'start' and cur is None: cur = t
		elif k in ('won', 'reload') and cur is not None:
			fights.append((cur, (t - cur).total_seconds() / 60, k)); cur = None
	if cur is not None: fights.append((cur, (t_last - cur).total_seconds() / 60, 'run end'))
	return fights, ((t_last - t_first).total_seconds() / 3600 if t_first else 0)


def main(a):
	if not a: print(__doc__); return 0
	runs = []
	for x in a:
		if '-' in x: lo, hi = map(int, x.split('-')); runs += list(range(lo, hi + 1))
		else: runs.append(int(x))
	F = 0; Hs = 0.0; M = 0.0
	for n in runs:
		try: fs, h = scan(n)
		except OSError: print('player_%d: no log' % n); continue
		for t0, mins, k in fs: print('  player_%d %s %5.1f min -> %s' % (n, t0.strftime('%H:%M'), mins, k))
		print('player_%d: %.2f h, %d wandering fights from camps%s' % (n, h, len(fs),
			(', %.1f min each' % (sum(f[1] for f in fs) / len(fs))) if fs else ''))
		F += len(fs); Hs += h; M += sum(f[1] for f in fs)
	if Hs: print('ALL: %.2f h, %d wandering fights from camps: %.2f per Player hour, %s min each, %.0f%% of the hours' % (
		Hs, F, F / Hs, ('%.1f' % (M / F)) if F else '-', 100 * M / 60 / Hs))
	return 0


if __name__ == '__main__':
	sys.exit(main(sys.argv[1:]))
