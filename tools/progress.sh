#!/bin/bash
# One line in the play progress log (Jeremy, 2026-12-18: measure our pace so estimates come from data).
# usage: tools/progress.sh <game> <event> <area> [detail]
#   game:  pool curse silver pools gateway treasures champions deathknights darkqueen ...
#   event: start (area entered) | done (area finished) | won | lost (a set fight; area = the fight's name)
#          | reload | edit (a save edit) | game-start | game-done
# Appends: ISO time, run, game, event, area, detail, weekly usage % to docs/progress/<game>.tsv
g=$1; e=$2; a=$3; d=${4:-}
[ -n "$g" ] && [ -n "$e" ] && [ -n "$a" ] || { echo "usage: tools/progress.sh <game> <event> <area> [detail]"; exit 1; }
u=$(python3 -c "import json;print(json.load(open('/home/aaron/gbr/lead/usage.json'))['seven_day']['used_percentage'])" 2>/dev/null)
f="$(dirname "$0")/../docs/progress/$g.tsv"
[ -f "$f" ] || printf 'time\trun\tgame\tevent\tarea\tdetail\tusage7d\n' > "$f"
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$(date -Iseconds)" "${LEAD_RUN:-?}" "$g" "$e" "$a" "$d" "$u" >> "$f"
echo "logged: $e $a"
