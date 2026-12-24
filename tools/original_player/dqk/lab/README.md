# The Player's DQK lab (`~/gbr/player_lab/dq/`, Coach 38)

One lab for every run: **no copying the last lab, no sed on paths.** The tools come from git
(`tools/original_player/dqk/`), installed by the Lead between runs (`install.sh`) to `~/gbr/player_lab/shared/dqk/`.
This file, `env.sh` and `start.sh` are installed too: don't edit them here (ask the Coach, or put a request on the board).

## Start a run

    ~/gbr/player_lab/dq/start.sh H        # boot, load slot H, the journal word, runs/$LEAD_RUN, where the party is

Then each command: `. ~/gbr/player_lab/dq/env.sh; <command>` (DISPLAY=:96, `$T` = the tools, `$R` = this run's
folder, the short names below; the shell starts in this folder).

## The tools (each prints its own `--help`)

| short | tool | what |
|---|---|---|
| `dqw` | dqwalk.py | `where`; `go X Y` (route round pits, teleporters, stairs; presses through PRESS RETURN texts; stops on a menu or a fight); `steps NNEE`; `route X Y`; `map` |
| `dqc` | dqcamp.py | `party`; `fix` (FIX until healed); `rest`; `memorize BAND "HOLD PERSON*2" BLESS`; `spells [WHO]`; `save SLOT NAME`; `leave`; `--walk` leaves camp after. **`rest` and `fix` save first (slot I, `--slot S`) and refuse (exit 7) off the area's safe squares** (dqrest.json: the Tombs' [00AF]); walk to a safe square; `--unsafe "REASON"` only where none is safe (card 18) |
| `dqf` | fight.py | the fight tool (`list`, `map`, `status`, `adj`, `aim`, `cast`, `use`, `do`, `watch`, `area`); **`dqf auto`: a wandering fight start to end with no model turns** (fighters on the nearest foe, walking round walls; mages FIREBALL on 3+ clear of the party, else MAGIC MISSILE; clerics cure a member under 1/3 in reach); exit 0 won, 8 hand back (a member under 1/4, down or dead: reload), 3 stalled or a prompt; logs the fight to `fights.tsv`. Set fights stay by hand |
| `dqfl` | dqfights.py | the fight log: `add set AREA --pr X --tries N --result won --min M` after a set fight; `sum [--run player_5] [--hours H]` |
| `dql` | dqlook.py | press keys, print the screen's text (`dql e wait=2`, `dql Return --more 5`) |
| `dqi` | dqitem.py | items in a save (`list`, `give`, `find`) |
| `dqe` | dqedit.py | the save editor (vars, XP: a skip by edit) |
| `dqg` | qgeo.py | GEO routes and maps by hand (`AVOID='x,y ...'`) |
| | glbecl.py, mon.py, wmap.py, box.py | ECL listings, monster records, wall maps |

Exit codes: 0 done; 3 stopped on a menu, a fight or a text (printed: decide, then go on); 4 blocked / refused; 5 moved
off the route (stairs, a teleporter).

## Folders

| folder | holds | kept |
|---|---|---|
| `runs/<run>/` | this run's screens, logs, plans in progress (`$R`) | for good (small) |
| `saves/<name>/` | named saves (`dqc save SLOT NAME` writes them and a line in `saves/index.tsv`) | for good |
| `notes/` | plans, defeats, disassembly listings, the cluebook text: what the next run reads | for good: update in place |
| `local/` | your own scripts that last (no run number in them; absolute paths or `$DQ_LAB`, `$T`) | for good |
| `run/` | `dq.pid` (the DOSBox on :96), its log, `install.log` | the tools' |

The game's own slots stay in `~/gbr/player_lab/dqroot/SAVE` (A-J); `saves/` holds the named copies.

## From the old labs (p470 ... p5xx)

The last pN lab's saves and notes were copied here once (`install.sh --migrate`). Its scripts were not: the ones run
most are replaced (`boot.sh` + `jw.py` -> `start.sh`; `dqpos.sh` -> `dqw where` (memory, no save to slot I);
`dqwalk.sh`, `ugo.sh`, `avoid.py` -> `dqw go` / `dqw steps`; `campc.sh`, `ccamp.sh`, `dqmem.sh`, `memo.sh`,
`castlist.sh` -> `dqc`; `dqsv.sh` -> `dqc save`; `cur.py` -> the lit row is read by the tools). Need an old one? Copy
it to `local/` once and fix its paths there (p518 -> $DQ_LAB, `../shared` -> `$T`).
