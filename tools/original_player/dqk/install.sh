#!/bin/bash
# install.sh [--lab DIR] [--tools DIR] [--migrate OLDLAB]: install the Player's DQK tools from git and set up the
# permanent lab (Coach 38). The Lead runs it between Player runs (a pre_player.sh step); it refuses while a Player run
# is live (~/gbr/lead/run/player.pid) when it would write the live lab or the shared tools.
#   tools  -> DIR (default ~/gbr/player_lab/shared/dqk): every dqk tool + ecl.py and dax.py (glbecl needs them), each
#             copied to .new and moved (a running call never reads half a file); and the shared copies the Player
#             already calls (shared/dqfight.py = fight.py, dqlook.py, dqtext.py)
#   lab    -> DIR (default ~/gbr/player_lab/dq): runs/ saves/ notes/ local/ run/ made if missing; env.sh, start.sh and
#             README.md from lab/ (tool files: replaced each time); saves, notes, local and runs are never touched
#   --migrate OLDLAB|last (once; last = the highest ~/gbr/player_lab/pN): its saves/* -> saves/ and its notes (*.md *.txt *.tsv) ->
#             notes/, never over a file already there (cp -n); its own scripts are left where they are (see README)
set -e
G=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
LAB=$HOME/gbr/player_lab/dq; TOOLS=$HOME/gbr/player_lab/shared/dqk; MIG=
while [ -n "$1" ]; do case $1 in
	--lab) LAB=$2; shift 2;; --tools) TOOLS=$2; shift 2;; --migrate) MIG=$2; shift 2;;
	*) echo "install.sh: unknown $1"; exit 2;; esac; done
LIVE_TOOLS=$HOME/gbr/player_lab/shared/dqk; LIVE_LAB=$HOME/gbr/player_lab/dq
P=$(cat ~/gbr/lead/run/player.pid 2>/dev/null || true)
if [ "$TOOLS" = "$LIVE_TOOLS" ] || [ "$LAB" = "$LIVE_LAB" ]; then
	if [ -n "$P" ] && kill -0 "$P" 2>/dev/null; then echo "install.sh: a Player run is live (pid $P): not installed"; exit 1; fi
fi
mkdir -p "$TOOLS"
put() { cp "$1" "$2.new" && mv "$2.new" "$2"; }
n=0
for f in "$G"/*.py "$G"/*.json "$G"/README.md "$G"/../../ecl.py "$G"/../../dax.py; do put "$f" "$TOOLS/$(basename "$f")"; n=$((n+1)); done
if [ "$TOOLS" = "$LIVE_TOOLS" ]; then
	S=$HOME/gbr/player_lab/shared
	put "$G/fight.py" "$S/dqfight.py"; put "$G/dqlook.py" "$S/dqlook.py"; put "$G/dqtext.py" "$S/dqtext.py"
fi
mkdir -p "$LAB"/runs "$LAB"/saves "$LAB"/notes "$LAB"/local "$LAB"/run
put "$G/lab/env.sh" "$LAB/env.sh"; put "$G/lab/start.sh" "$LAB/start.sh"; put "$G/lab/README.md" "$LAB/README.md"
chmod +x "$LAB/start.sh" "$TOOLS"/*.py
echo "$(date -Is) install.sh: $n tools -> $TOOLS (git $(git -C "$G" log -1 --format=%h 2>/dev/null)); lab $LAB" | tee -a "$LAB/run/install.log"
if [ "$MIG" = last ]; then MIG=$(ls -d "$HOME"/gbr/player_lab/p[0-9]* | sed 's/.*\/p//' | sort -n | tail -1); MIG=$HOME/gbr/player_lab/p$MIG; fi
if [ -n "$MIG" ]; then
	[ -d "$MIG" ] || { echo "install.sh: no $MIG"; exit 2; }
	s=0; [ -d "$MIG/saves" ] && for d in "$MIG"/saves/*; do [ -e "$LAB/saves/$(basename "$d")" ] || { cp -a "$d" "$LAB/saves/"; s=$((s+1)); }; done
	k=0; for f in "$MIG"/*.md "$MIG"/*.txt "$MIG"/*.tsv; do [ -f "$f" ] || continue; case $f in *.png.txt) continue;; esac; [ -e "$LAB/notes/$(basename "$f")" ] || { cp -a "$f" "$LAB/notes/"; k=$((k+1)); }; done
	echo "$(date -Is) install.sh: migrated from $MIG: $s saves, $k notes" | tee -a "$LAB/run/install.log"
fi
