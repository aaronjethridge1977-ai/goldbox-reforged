# The Player's UA lab (Unlimited Adventures, Heirs to Skull Crag; Coach 44): source it in each command:
# `. ~/gbr/player_lab/ua/env.sh; uaw where`. Installed from git (tools/original_player/ua/lab/env.sh) by install.sh:
# don't edit here; per-lab settings go in local.env beside it (a test lab: UA_DISPLAY, UA_ROOT, UA_CONF, UA_TOOLS).
UA_LAB=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
[ -f "$UA_LAB/local.env" ] && . "$UA_LAB/local.env"
export UA_LAB
export DISPLAY=${UA_DISPLAY:-:95}           # never :96 (the Dark Queen run's)
export UA_ROOT=${UA_ROOT:-$UA_LAB/uaroot}
export UA_CONF=${UA_CONF:-$UA_LAB/ua.conf}
export UA_TOOLS=${UA_TOOLS:-$HOME/gbr/player_lab/shared/ua}
export DQ_FON=$UA_ROOT/DISK1/GAME.FON
export OP_LAB=$HOME/gbr/player_lab OP_DISPLAY=$DISPLAY OP_GAME=ua
T=$UA_TOOLS                       # the tools: python3 $T/uawalk.py ...
R=$UA_LAB/runs/${LEAD_RUN:-run}   # this run's folder (screens, logs, plans)
mkdir -p "$R"
uab() { python3 "$T/uabook.py" "$@"; }    # the Heirs book: areas | area N | event N E | graph | route
uaw() { python3 "$T/uawalk.py" "$@"; }    # where | go X Y | route X Y | steps NESW | map
uac() { python3 "$T/uacamp.py" "$@"; }    # party | fix | rest | memorize | spells | buffs | save SLOT NAME | load SLOT | leave
uas() { python3 "$T/uasheet.py" "$@"; }   # [SLOT] | show SLOT MEMBER | items SLOT [MEMBER] | item N | ram | gate [SLOT] | waive LINE REASON
uaf() { python3 "$T/uafight.py" "$@"; }   # list | map | status | adj | aim T | cast S [T] | turn ... | auto | help
uakill() { python3 "$T/uakill.py" "$@"; }   # [--wait S] [--dry]: card 17's live edit (every foe of the loading fight DEAD; XP by the game)
uapr() { python3 "$T/uapr.py" "$@"; }   # SLOT MONSTER[xN] ... [--fight AREA EVENT]: the Power Rating (dqrace pr)
uam() { python3 "$T/uamon.py" "$@"; }    # N | NAME | list [TEXT] | fight AREA EVENT
uae() { python3 "$T/uaedit.py" "$@"; }    # ran SLOT AREA EVENT [1|0] | var SLOT V VALUE | xp SLOT WHO +N | hp | copy
ual() { python3 "$T/dqlook.py" --png "$R/look.png" "$@"; }   # keys, then the screen's text
cd "$UA_LAB"
