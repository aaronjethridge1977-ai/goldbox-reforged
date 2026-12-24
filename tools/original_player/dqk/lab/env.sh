# The Player's DQK lab (Coach 38): source it in each command: `. ~/gbr/player_lab/dq/env.sh; dqw where`
# Installed from git (tools/original_player/dqk/lab/env.sh) by install.sh: don't edit here; per-lab settings go in
# local.env beside it (a test lab: DQ_DISPLAY, DQ_ROOT, DQ_CONF, DQ_TOOLS).
DQ_LAB=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
[ -f "$DQ_LAB/local.env" ] && . "$DQ_LAB/local.env"
export DQ_LAB
export DISPLAY=${DQ_DISPLAY:-:96}
export DQ_ROOT=${DQ_ROOT:-$HOME/gbr/player_lab/dqroot}
export DQ_CONF=${DQ_CONF:-$HOME/gbr/player_lab/dq.conf}
export DQ_TOOLS=${DQ_TOOLS:-$HOME/gbr/player_lab/shared/dqk}
export OP_LAB=$HOME/gbr/player_lab OP_DISPLAY=$DISPLAY OP_GAME=darkqueen
T=$DQ_TOOLS                       # the tools: python3 $T/dqwalk.py ...
R=$DQ_LAB/runs/${LEAD_RUN:-run}   # this run's folder (screens, logs, plans)
mkdir -p "$R"
dqw() { python3 "$T/dqwalk.py" "$@"; }    # where | go X Y | route X Y | steps NESW | map
dqc() { python3 "$T/dqcamp.py" "$@"; }    # party | fix | rest | memorize WHO SPELL*N | spells | save SLOT NAME | leave
dqf() { python3 "$T/fight.py" "$@"; }     # list | map | status | adj | aim | cast | use | do | watch | area | auto
dqfl() { python3 "$T/dqfights.py" "$@"; } # the fight log: add set|wander AREA ... | sum
dql() { python3 "$T/dqlook.py" --png "$R/look.png" "$@"; }   # keys, then the screen's text
dqi() { python3 "$T/dqitem.py" "$@"; }    # list SAVE [MEMBER] | give | find
dqe() { python3 "$T/dqedit.py" "$@"; }    # the save editor
dqg() { python3 "$T/qgeo.py" "$@"; }      # GEO block routes and maps by hand
cd "$DQ_LAB"
