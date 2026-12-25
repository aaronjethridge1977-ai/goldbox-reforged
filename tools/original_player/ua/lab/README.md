# The Player's UA lab (`~/gbr/player_lab/ua/`, Coach 44)

Unlimited Adventures, **Heirs to Skull Crag**. One lab for every run; the tools come from git
(`tools/original_player/ua/`), installed by `install.sh` to `~/gbr/player_lab/shared/ua/`. This file, `env.sh` and
`start.sh` are installed too: don't edit them here (ask the Coach on the board). Display **:95** (never :96, the
Dark Queen run's); `start.sh` starts Xvfb there if it is not up.

## Start a run

    ~/gbr/player_lab/ua/start.sh B        # boot, the Rule Book word, PLAY, load slot B, BEGIN, where the party is

Then each command: `. ~/gbr/player_lab/ua/env.sh; <command>` (`$T` = the tools, `$R` = this run's folder).

Inside a fight (a lost one, a retry), `uac load` can't reach the slot: `start.sh SLOT` again (it reboots; Player 630).

## The slots in the game copy (from the Coach lab, 2026-12-25)

| slot | where |
|---|---|
| A | the shipped start (the caravan arrives; ends on its purse: VIEW TAKE POOL SHARE EXIT) |
| B | GEO005 the inn, 12,8 (opening done, the purse taken) |
| C | GEO005 camp at the temple door, 5,5 |
| D | GEO006 3,17 after the Dutiocs fight (won by QUICK in the lab, 2,770 XP each; the keep pass held) |
| E | GEO008 the keep's rest area, 17,27 (saved by `uac fix` before it healed: members wounded, a FIX away from full) |

## The tools (each prints its own `--help`)

| short | tool | what |
|---|---|---|
| `uab` | uabook.py | the Heirs book from the files: `areas`, `area N [--short]`, `event N E`, `square N X Y`, `rest N`, `find TEXT`, `monsters`, `graph`, `route` |
| `uaw` | uawalk.py | `where`; `go X Y` (round every event square; refuses when it can't: `--through` after checking them); `steps NNEE`; `route X Y`; `safe` (the nearest safe rest squares); `map [R]` |
| `uac` | uacamp.py | `party`; `fix`; `rest` (**the rest gate from the zone: forbidden exit 4, a wanderer's chance exit 7**, safe: rests; saves first, slot I); `memorize WHO "SPELL*N" ...`; `spells`; `buffs "WHO:SPELL[:TARGET], ..."`; `save SLOT NAME`; `leave`; `--walk` |
| `ual` | dqlook.py | press keys, print the screen's text |

Exit codes: 0 done; 3 stopped on a menu, a fight or a text (printed: decide, then go on); 4 blocked / refused / not
allowed here; 5 moved off the route; 6 memorize refused; 7 rest refused (a wanderer's chance).

Fights: no fight tool yet (row 13, order 3). QUICK (Alt+Q) puts the party on QUICK; CONTINUE BATTLE? N at the end.
