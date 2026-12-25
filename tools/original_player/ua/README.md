# The Player's Unlimited Adventures tools (Heirs to Skull Crag)

Built by Coach 44 (2026-12-25) from the gap table in `docs/strategy/ua-tools.md`. UA is Dark Queen's engine laid out
again: these tools reuse `../dqk/dqtext.py` (the same GAME.FON; it now reads button bars off the 8-px grid) and
`../dqk/fight.py`'s RAM reader, and read the design's files with our own strongbox-dataset reader (`uaformat.py`,
`walk.py`; private repo). **Until the Lead names the reader's home** (board, Coach 43's request) the tools import it
from `UA_READER`, default the Coach lab's clone `~/gbr/player_lab/coach_ua/sbd/ua`.

Install: `install.sh` (tools to `~/gbr/player_lab/shared/ua`, the lab `~/gbr/player_lab/ua` with its own game copy
and `ua.conf`; display **:95**, never :96, the Dark Queen run's). Then `. ~/gbr/player_lab/ua/env.sh` in each command.

| short | tool | what |
|---|---|---|
| `start.sh SLOT` | uastart.py | boot CKIT, the Rule Book word (from Manual.pdf, counted down the heading's column), PLAY, load SLOT, BEGIN, the opening texts printed; stops on a menu (the shipped start ends on the caravan's purse: VIEW TAKE POOL SHARE EXIT); prints the square (RAM) |
| `uab` | uabook.py | the Heirs book from the files: `areas`, `area N [--short]`, `event N E [--save S]`, `square N X Y`, `rest N`, `find TEXT`, `monsters`, `graph`, `route` |
| `uaw` | uawalk.py | `where`, `route X Y`, `go X Y`, `steps`, `map` (see its --help) |
| `uac` | uacamp.py | camp: `party`, `fix`, `rest`, `memorize`, `spells`, `buffs`, `save`, `leave` (see its --help) |
| `ual` | ../dqk/dqlook.py | keys, then the screen's text |

Shared: `uacore.py` (settings, screen, RAM: the PSP from CKIT's memory block, the square at PSP+0x3E454).

## What was seen (coach_ua lab, GOG build, 2026-12-25)

- **The word is asked at boot** (before the design menu), about 50 s after start: "RULE BOOK, PAGE (n) / WHAT IS
  WORD # k / AFTER THE HEADING / H". **A wrong word passes** (XYZZY: straight to the design menu; later effects not
  looked for); `uastart` types the right one anyway. The Manual's flat text puts boxes between a heading and its prose,
  so the word is counted from the word boxes (pdftotext -bbox-layout) down the heading's column: checked on BEGINNING
  TO PLAY 4 = RUNNING, NON-PLAYER CHARACTERS 6 = ENCOUNTERS, ALIGNMENT 4 = PHILOSOPHY, ENCAMPING 8 = SAVING.
- The book's numbers: texts are 1-based; vars 0-7 keys, 8-19 special items (GAME001.DAT names; two keys are both
  "key of rage", the design's own), 20-63 flags and quests (a `special_item` may give a flag: var 29 in GEO006);
  conditions coded as strongbox's converter writes them.
- Not yet found: where the save keeps the vars (bytes 586-590 change with the events run: likely per-event "ran"
  bits; row 9), item names (built from the EXE's word tables; row 8).
