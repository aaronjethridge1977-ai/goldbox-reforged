#!/bin/bash
# install.sh [--lab DIR] [--tools DIR] [--game DIR]: install the Player's UA tools from git and set up the UA lab
# (Coach 44). Refuses while a Player run is live and the lab's DOSBox is up.
#   tools -> DIR (default ~/gbr/player_lab/shared/ua): every ua tool, each copied to .new and moved, with its own
#            copies of ../dqk's dqtext.py, fight.py (the RAM reader), dqlook.py, dqrace.py (uapr's rating) and dqmon.py (the effect names) (shared/dqk is never touched)
#   lab   -> DIR (default ~/gbr/player_lab/ua): runs/ saves/ notes/ local/ run/ made if missing; env.sh, start.sh,
#            README.md (replaced each time); ua.conf written once from lab/ua.conf.in
#   game  -> the game copy $LAB/uaroot, made once (never overwritten) from --game DIR (default the Coach lab's
#            ~/gbr/player_lab/coach_ua/uaroot: GOG's Unlimited Adventures with slots A (the shipped start), B (the
#            inn, 12,8), C (camp at the temple door, 5,5))
set -e
G=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
LAB=$HOME/gbr/player_lab/ua; TOOLS=$HOME/gbr/player_lab/shared/ua; GAME=$HOME/gbr/player_lab/coach_ua/uaroot
while [ -n "$1" ]; do case $1 in
	--lab) LAB=$2; shift 2;; --tools) TOOLS=$2; shift 2;; --game) GAME=$2; shift 2;;
	*) echo "install.sh: unknown $1"; exit 2;; esac; done
# a Player run is live on this lab when the Lead's player pid and the lab's DOSBox (run/ua.pid) are both alive
P=$(cat ~/gbr/lead/run/player.pid 2>/dev/null || true); U=$(cat "$LAB/run/ua.pid" 2>/dev/null || true)
if [ -n "$P" ] && kill -0 "$P" 2>/dev/null && [ -n "$U" ] && kill -0 "$U" 2>/dev/null; then
	echo "install.sh: a Player run is live (pid $P) with the lab's DOSBox up (pid $U): not installed"; exit 1; fi
mkdir -p "$TOOLS"
put() { cp "$1" "$2.new" && mv "$2.new" "$2"; }
n=0
for f in "$G"/*.py "$G"/README.md; do put "$f" "$TOOLS/$(basename "$f")"; n=$((n+1)); done
for f in dqtext.py fight.py dqlook.py dqrace.py dqmon.py; do put "$G/../dqk/$f" "$TOOLS/$f"; done	# UA's own copies (shared/dqk untouched)
mkdir -p "$LAB"/runs "$LAB"/saves "$LAB"/notes "$LAB"/local "$LAB"/run
put "$G/lab/env.sh" "$LAB/env.sh"; put "$G/lab/start.sh" "$LAB/start.sh"; put "$G/lab/README.md" "$LAB/README.md"
if [ ! -d "$LAB/uaroot" ]; then
	[ -f "$GAME/CKIT.EXE" ] || { echo "install.sh: no game at $GAME (CKIT.EXE)"; exit 2; }
	cp -a "$GAME" "$LAB/uaroot"; echo "game copied from $GAME"
fi
[ -f "$LAB/ua.conf" ] || sed "s#@ROOT@#$LAB/uaroot#" "$G/lab/ua.conf.in" > "$LAB/ua.conf"
# the reader: strongbox-dataset pinned (the Lead's answer, 2026-12-25): a read-only clone in shared/
SB=$HOME/gbr/player_lab/shared/strongbox-dataset; PIN=$(sed -n "s/^READER_COMMIT = '\(.*\)'/\1/p" "$G/uacore.py")
if [ ! -d "$SB/.git" ]; then echo "install.sh: WARNING: no reader clone at $SB (git clone strongbox-dataset there, checkout $PIN, chmod -R a-w ua)";
elif [ "$(git -C "$SB" rev-parse --short=7 HEAD)" != "$PIN" ]; then echo "install.sh: WARNING: $SB is at $(git -C "$SB" rev-parse --short=7 HEAD), not the pinned $PIN"; fi
chmod +x "$LAB/start.sh" "$TOOLS"/*.py
echo "$(date -Is) install.sh: $n tools -> $TOOLS (git $(git -C "$G" log -1 --format=%h 2>/dev/null)); lab $LAB" | tee -a "$LAB/run/install.log"
