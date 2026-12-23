#!/bin/bash
# start.sh SLOT: the Player's one-line start (Coach 38): boot DQK on the lab's display, load SLOT, answer the journal
# word, make runs/$LEAD_RUN, print where the party stands; then the last saves and the newest notes.
# Installed from git (tools/original_player/dqk/lab/start.sh): don't edit here.
. "$(dirname "$(readlink -f "$0")")/env.sh"
[ -z "$1" ] && { echo "usage: start.sh SLOT (A-J)"; exit 2; }
python3 "$T/dqstart.py" "$1" --run "${LEAD_RUN:-run}"; r=$?
echo "--- the last saves (saves/index.tsv)"; tail -5 "$DQ_LAB/saves/index.tsv" 2>/dev/null
echo "--- the newest notes"; ls -t "$DQ_LAB/notes" 2>/dev/null | head -6
exit $r
