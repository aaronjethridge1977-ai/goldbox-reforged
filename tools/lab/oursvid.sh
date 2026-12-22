#!/bin/bash
# oursvid.sh <out.mkv> <secs> "<keys>": our engine on a private virtual display (1280x800), with --keys, recorded losslessly (30 fps).
# The display is the first from :94 down with no /tmp/.X<n>-lock (never :97, the Player's; never removes another's lock).
cd "$(dirname "$0")"; G=$PWD/godot/Godot_v4.7.2-stable_linux.x86_64
D=; for n in 94 92 90 89 88 86 85 84; do
	[ -e /tmp/.X$n-lock ] && continue
	Xvfb :$n -screen 0 1280x800x24 >/dev/null 2>&1 & XP=$!
	for i in $(seq 50); do [ -e /tmp/.X$n-lock ] && break; sleep 0.1; done
	sleep 0.5
	if kill -0 $XP 2>/dev/null && [ "$(tr -d ' ' < /tmp/.X$n-lock 2>/dev/null)" = "$XP" ]; then D=:$n; break; fi
	kill $XP 2>/dev/null
done
[ -n "$D" ] || { echo "oursvid: no free display" >&2; exit 1; }
R=vid_$$; rm -rf $R; cp -r proj $R
DISPLAY=$D timeout $(( $2 + 15 )) $G --path $R --rendering-driver opengl3 --resolution 1280x800 --position 0,0 -- --game-path=$PWD/game --save=$PWD/qs.cfg $EXTRA "--keys=$3" > /tmp/oursvid.log 2>&1 & GP=$!
sleep 2; DISPLAY=$D ffmpeg -loglevel error -y -f x11grab -framerate 30 -video_size 1280x800 -i $D -t $2 -c:v ffv1 $1
kill -9 $GP 2>/dev/null; kill $XP 2>/dev/null; rm -rf $R
