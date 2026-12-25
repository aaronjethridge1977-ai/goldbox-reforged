#!/bin/bash
# start.sh SLOT: the Player's one-line UA start (Coach 44): boot CKIT on the lab's display, the Rule Book word,
# PLAY, load SLOT, BEGIN, the opening texts, runs/$LEAD_RUN, where the party stands; then the last saves and notes.
# Installed from git (tools/original_player/ua/lab/start.sh): don't edit here.
. "$(dirname "$(readlink -f "$0")")/env.sh"
[ -z "$1" ] && { echo "usage: start.sh SLOT (A-J)"; exit 2; }
python3 "$T/uastart.py" "$1" --run "${LEAD_RUN:-run}"; r=$?
echo "--- the last saves (saves/index.tsv)"; tail -5 "$UA_LAB/saves/index.tsv" 2>/dev/null
echo "--- the newest notes"; ls -t "$UA_LAB/notes" 2>/dev/null | head -6
exit $r
