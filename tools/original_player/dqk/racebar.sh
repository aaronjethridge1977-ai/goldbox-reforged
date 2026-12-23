#!/bin/bash
# The damage race's bar: every row of docs/strategy/rematch/damage-race-bar.md (lab paths: rm1, the Players' door saves). Usage: racebar.sh [RACE.py] [pr]
R=${1:-$HOME/gbr/rematch/tools/original_player/dqk/dqrace.py}; MODE=${2:-}   # MODE pr: the Power Rating
export DQ_ROOT=$HOME/gbr/player_lab/rm1/dqroot
P=$HOME/gbr/player_lab; S=$P/rm1/sheets/race
run() { n=$1; shift; echo "== $n"; python3 $R $MODE "$@" | grep -E "VERDICT|RATIO|^(FIGHT|PARTY|OPENING|        )"; }
run "HELP BIRD plan" $S/hb_door_fixed.json $S/hb_mound.jsonx2 $S/hb_snake.jsonx3
run "HELP BIRD melee" $S/hb_door_fixed.json $S/hb_mound.jsonx2 $S/hb_snake.jsonx3 --no-spells
run "L3 web" $P/p500/saves/dq_E_L2_500/SAVGAME.QSV whisper_spiderx12 --no-area
run "L3 horde" $P/p501/saves/dq_H_L3healed501/SAVGAMH.QSV enormous_spiderx9 huge_batx9 --no-area
run "L6" $P/p502/saves/dq_G_L6arr502/SAVGAMG.QSV ettinx4 42x5
run "L7" $P/p503/saves/dq_F_L7war_door503/SAVGAMF.QSV beholderx4 umber_hulkx4 gorgonx4
run "L8" $P/p505/saves/dq_G_L8fire_door505/SAVGAMG.QSV fire_elementalx15 --area 1
run "L9" $P/p508/saves/dq_G_L9door508/SAVGAMG.QSV gorgonx8 beholderx1
run "L10" $P/p511/saves/dq_J_L10golems_door511/SAVGAMJ.QSV iron_golemx7
run "L42" $P/p514/saves/dq_F_L42door514/SAVGAMF.QSV greater_otyughx12 purple_wormx4 boring_beetlex17
run "L47" $P/p517/saves/dq_I_L47door517 hydrax7
