# Differential checks

One check = a lab save just before a story-critical event; both games play the same keys from it, then save;
`statediff.sh` compares the saves (script memory 0x4900-0x4AFF; each member's HP, max HP, experience, status,
coins and items). **MATCH** means identical after the ignore list below, where every entry has a reason.
Plan and decisions: ai-business-ideas `ideas/game-modernizer.md` (Methods 2 and 3, 2026-11-14).

## How to run one (main lane lab, chat 20)

- The start save: `mksave.py J <letter> <ecl> <block> <x> <y> <dir> [addr=val ...] [item<n>=<DAX>:<block>:<i>] [strong]`
  (from the shipped save J; never save over J, A or the other shipped files). Up once moves the party there.
- The original: `export DISPLAY=:99` first (WSL sets `:0`, and `pl.py` only defaults to `:99`), then
  `pl.py boot <letter>`, `pl.py do <keys> dump`. Save with ENCAMP, SAVE, F (the check's own slot).
- Ours: `ours.sh --save=<writable .cfg> --keys='load=<letter>,...,F2'` (keys replay only when that file exists;
  Godot's key names: `Up`, `Enter`, letters).
- Compare: `statediff.sh <our .cfg> F --ignore=4AFA,4AFB,4AFC,4AFD,4AFE,4AFF`.

**Ignore list**
- 0x4AFA-0x4AFF: the original writes them at save time from engine words (GAME.OVR 0x1FE9C / 0x1FEC2,
  research/pool-of-radiance-formats.md); no script of any data set reads or writes them. Chat 22: they are the
  three wall-set slots (the last LOAD_AREA_DECO's ids at 0x4AFA-0x4AFC, the slot numbers 1-3 after them), and the
  original reads them back when it loads a save; ours now writes them (and the data set at 0x5012) in its
  original-format saves, so a check whose start save ours made compares them too (check 6: 0 differences without
  the ignore list).

## The first five events

All five reach their event in both games from lab saves made as below (chat 20, checked in DOSBox and ours).

| # | event | start save | keys to the event | check |
|---|---|---|---|---|
| 1 | 3:8 the clerk's reward (Podol Plaza cleared) | `mksave.py J G 3 8 4 5 E 4AE7=254` | Up, Up, Enter x2 (ours Enter x3) to the treasure; SHARE, EXIT; Enter x5 | **MATCH** (chat 20) |
| 2 | 6:19 the silver bottle | `mksave.py J B 6 25 10 10 N 4A87=1 49C3=10 49C4=10 item1=ITEM8:50:0` | Up, Up (the dragon's cave, 10,9), Enter, ENTER CAVE: Diogenes's thanks (0xA3C7) | **MATCH** (chat 20, after two engine fixes: a band's LOAD_AREA_MAP leaves 0x49C5; a band step writes 0x49F0/0x49F1) |
| 3 | 4:2 the chest and seal | `mksave.py J D 4 2 11 14 E 4A97=255 strong` | Up, Up: the ogre chief's fight (ogre, 18 hobgoblins, 4 more), then OPEN IT / TAKE IT UNOPENED | reachable; the original's QUICK fight took ~16 minutes and stalls on GUARDING: the check needs a fight played with fixed keys and the original's dice (`cmpfight2.sh`, side lane) |
| 4 | 2:9 paying past the gate | `mksave.py J C 2 9 7 12 N 4A77=96 4A64=0 4A78=0 4AB9=0` | Up, Up (7,11): the bugbear's 15 gold, YES; Enter (at 8,5) | **MATCH** (chat 20): 3 platinum paid, 2 by the first member and 1 by the second, in both |
| 5 | 5:7 the finale | `mksave.py J B 5 7 3 7 S strong wplus1=10 wplus2=10 wplus3=10 wplus4=10 wplus5=10 wplus6=10` (chat 23) | Up, Up: the audience hall (event 8 at 3,8) | reachable; fights to Tyranthraxus follow (as 3) |

## The fights before checks 3, 5 and 10 (combat lane, Combat Chat 1)

Each fight is played roll for roll in both games with `cmpfight2.sh` (the combat lab: everyone on QUICK with MAGIC on,
CONTINUE BATTLE answered NO), so the state comparison can go on from the fight's end with both games' dice in step.
The start saves are made as above, then **`fixthac0.py J <letter>`**: the original ignores a character file's THAC0
(bytes 0x2D and 0x110; it works it out again before the fight, lab: the strong save's THAC0 1 fought as THAC0 19-20),
ours uses it, so `strong` alone gives ours a party that hits every time. Seeds are Turbo Pascal Random seeds set
with `seed.py` in the original and `tpseed=` in ours, at the point shown.

| check | save | keys before the seed | seed | keys after | fight | result |
|---|---|---|---|---|---|---|
| 3 | D: `mksave.py J D 4 2 11 14 E 4A97=255 strong`, `fixthac0.py J D` | Up | 11111111 | Up, Enter, Enter | the ogre chief, 18 hobgoblins and 4 leaders | **MATCH** roll for roll (15863 draws; regress.sh `orig_D_ogrechief`). Ours: `--keys=load=D,up,tpseed=11111111,up,enter,enter,quickall,magic,fightend,n` |
| 5 | B (not I: I is regress.sh's basilisk save): `mksave.py J B 5 7 3 7 S strong wplus1=10 ... wplus6=10` (chat 23: each member's readied weapon +10; `strong` no longer writes THAC0, so `fixthac0.py` isn't needed; in DOSBox the guards' fight then ends in about 6 minutes, QUICK, the party winning) | Up | 11111111 | Up, Enter, Enter, C (COMBAT at the menu) | the audience hall's guards (8TH LVL FIGHTERs) before Tyranthraxus | **matches 53157 draws** (122 rounds, everything recorded) once main lands the magic-armour movement fix (board request); without it ours splits at draw 960. **But the fight is a stalemate**: the strong party (AC -10) and the guards hit each other only on a 20, and the original had not finished after 45 minutes (59574 draws). For the state check this start needs a party that ends the fight (proposal on the board). Long fights: `OSECS=<s>`, `OWAITS=<n>`, `GTIME=<s>` (cmpfight3.sh) |
| 10 | G: `mksave.py J G 7 23 5 1 W strong wplus1=10 wplus2=10 wplus3=10 wplus4=10 wplus5=10 wplus6=10` (chat 23; was `strong` + `fixthac0.py J G`, which loses: in DOSBox the +10 party, QUICK, beat Yarash in about 40 s) (5,1 facing west: Up steps into 4,1, event 25, Yarash's room) | Up | 11111111 | Up, Enter, C (`MAGIC=1 KW=4 ./cmpfight2.sh G 11111111 up up,enter,c`) | Yarash (7:81) and 6 MUTANT LIZ-MEN (7:58) | **matches all 3689 draws** (Combat Chat 2; regress.sh `orig_G_yarash`, once main lands the magic-armour fix): computer-run item use (0xAFA4) built. **But the party loses**: Yarash's wand of paralyzation holds them one by one and the lizard men slay the held (the original goes to its death screen). For the state check (Yarash beaten) this start needs a party that wins: same proposal as check 5 (strong magic weapons), or another seed |

Kept in the lab: `data/diff_<area>_ours.cfg` and `data/diff_<area>_orig/` for each check run.

**State checks after the fights (chat 24, main lab, `ptrace_scope` 0).** Each fight replayed with `cmpfight2.sh` as in the
table, then the same keys in both games to the next walking menu and a save (the original: ENCAMP, SAVE, F; ours F2). Ours' keys
need `wait`s after `fightend,n` (the won screen and the treasure take a few frames). Kept: `data/diff_<area>_start/`,
`data/diff_<area>_orig/`, `data/diff_<area>_ours.cfg`.

| check | after the fight (both) | ours' keys | result |
|---|---|---|---|
| 10 (7:23) | Enter, E (EXIT), N (don't go back for the treasure) | `load=G,up,tpseed=11111111,up,enter,c,quickall,magic,fightend,n,wait,wait,wait,enter,wait,wait,e,wait,wait,n,wait,wait,F2` | fight MATCH; state **3 differences, the clock only**: original 11:00, ours 10:57 (3 rounds) |
| 3 (4:2) | Enter, E, N, T (TAKE IT UNOPENED: the iron box with Cadorna's seal) | `load=D,up,tpseed=11111111,up,enter,enter,quickall,magic,fightend,n,wait,wait,wait,enter,wait,wait,e,wait,wait,n,wait,wait,t,wait,wait,F2` | all 15863 draws identical; state **3 differences, the clock only**: 11:18 against 10:57 (21 rounds) |
| 5 (5:7) | Enter, E, N, Enter x2 (the dragon's offer), **seed 22222222** in both, A x6 (each member votes ATTACK), Tyranthraxus's fight on QUICK, then Enter, E and Enter through the spirit's scene (PROGRAM 8) to New Phlan's gateway (3:0 0,4 E); save | `load=B,up,tpseed=11111111,up,enter,enter,c,quickall,magic,fightend,n,wait,wait,wait,enter,wait,wait,e,wait,wait,n,wait,wait,enter,wait,enter,wait,tpseed=22222222,a,wait,a,wait,a,wait,a,wait,a,wait,a,wait,wait,quickall,magic,fightend,n,...` | the guards MATCH (9284 draws); **Tyranthraxus's fight splits at draw 794 of 1718** (his first own turn: the original draws a second target d6 at OVR 0x160DB, then the breath's saves; ours draws "breathe? d100"); request to Combat. The original's trace: lab `data/fin_orig_c24.txt` |

**Found: fights don't move our clock.** The original adds a minute at each round's end (GAME.OVR 0xA093: the clock routine
0x241A1 with digit 1, count 1, which also runs the effects down). Ours' `main.gd` adds `_combat.rounds()` after a fight, but
`combat_screen.gd` `_leave()` sets `_combat = null` before `finished`, so it adds 0 (request to Combat). With that fixed,
checks 3 and 10 should match with 0 differences. Also seen: the original keeps the party on QUICK from one fight
to the next (Tyranthraxus's fight played itself); ours' QUICK is per fight.

## The wilderness after the pyramid: save and load (chat 24, main-path gap)

Start: `mksave.py J G 7 26 0 5 E 4AB3=254 4AA2=0` (Yarash beaten, the land not yet seen recovering; into 7:26 from 1:24's
edge, as the pyramid's own way out isn't in the exits graph). Both: Up ("AS YOU LEAVE THE SORCERER'S PYRAMID..."), Enter,
G (GO BACK at the pyramid's door, 20,17), save F (`data/diff_7-26_orig/`; ours `load=G,up,wait,wait,enter,wait,wait,g,wait,wait,F2`).
Then both load that save (ours loads the original's F) and step north twice (19,14 -> 19,12), save again (`data/diff_7-26_orig2/`,
ours `data/diff_7-26_ours2.cfg`, keys `load=F,wait,up,wait,up,wait,F2`).

- First save: **1 difference**, 0x4A0A (original 0, ours 7): the tile loop's `ADD [6E7E], [6E7B], [4A09]` is a word write
  (operand type 3) that can pass 255; ours spills the high byte into 0x4A0A, the original keeps each ECL address of this
  window as its own 16-bit slot (GAME.OVR reads 0x49E5 at [0x49D2] + 0xE5 x 2). A per-visit byte, so the harm ends at the
  next area change; the general rule (word writes in the 0x4900-0x4AFF and 0x6B00-0x6EFF windows) needs an audit.
- Fixed: CALL 0xC003 / 0xC009 printed "[not built yet: call C003 ...]" in the message box after the recovery text. The
  original's CALL handler (GAME.OVR 0x3A36) acts only on 0x2C90, 0x8000/0x8001, 0xBA03, 0xC01E, 0xC018: the rest do nothing.
- After the load: **0x4A1E** original 0, ours 1. The original runs 7:26's init on load and keeps what it writes (its tile
  routine zeroes 0x4A1E at 0xAD6A); ours' `load_original_save` runs the init, then puts all of 0x4900-0x52FF back as saved.
  Chat 25: done (below). Also **0x4AFA-0x4AFF**: ours wrote the last dungeon's wall sets in a wilderness save, the
  original 0 / 0xFFFF (words; they are read back on a load).

**Chat 25: fixed, 0 differences in both halves** (wall-set slots included, no ignore list). (1) A load keeps the
init's writes: `load_original_save` runs the init from the saved image (the original's main loop skips its block load
while 0x49F8 is set, GAME.OVR 0x4093/0x7799) and puts nothing back but the square. (2) Each ECL address of
0x4900-0x4CFF, 0x6B00-0x6EFF and 0x9700-0x98FF is a 16-bit cell (GAME.OVR 0x814A write, 0x82DF read, classes at
0x7BCE), whatever the operand's type; the script image holds bytes. (3) The save's 0x1400 bytes after the data set are
those three cell arrays (0x800, 0x800, 0x400 bytes; the save writer at 0x1FE77), not 0x4900-0x52FF: ours' old
"0x5012" and "0x503E" were 0x6E12 (the data set) and 0x6E3E (the party's size). (4) The wall-set slots: in the
wilderness the original saves them as they stand (stale after a NEW_ECL, as the first save shows); a load in a band,
a new game and `LOAD_AREA_DECO 127` (the city: checks 1 and 5's original saves) leave wall set 0 in slot 1 and -1 in
2-3 (0, 0xFFFF, 0xFFFF / 1, 0xFFFF, 0xFFFF). (5) Byte 0x3206 of a save is the view (DS 0x49FA): 1 a 3D area, 2-4 the
bands 6:25, 7:26, 8:27; ours wrote 1 and **the original stopped on ours' wilderness saves with "Unable to load geo in
Load3DMap"**; now they load and walk (lab). Bytes 0x3204-5 are the wall ahead and the square's info (0xC04E/F), and
the image is restored whole on load (0x1E00 bytes: what longer scripts left past this one's end). Ours' save after
loading the original's and walking the same steps now equals it byte for byte up to the names but for 3 bytes (a
scratch cell, and the wall ahead / square info the original keeps from the last 3D square).

## Chat 25: checks re-run after the load and word-cell changes

Every check's start save and the original's end save loaded in ours before and after the change, saved at once:
only 7:26's moved (its init's writes, now as the original's), and the shipped save A's 0x6B00-0x6EFF cells, which
the old layout didn't restore (loading A in DOSBox and saving at once: ours now differs from the original in 4 of
the 0xA00 cells, the door-menu flags ours keeps at 0x6DDE-0x6DE0 and the party size the original writes at save
time; before, 36). Then each check against its original save (`statediff.sh` now compares words):

| # | keys, ours (with waits; saves in `data/diff_<area>_start/`) | result |
|---|---|---|
| 1 | `load=G,Up,Up,Enter,Enter,Enter,S,E,Enter x5,F2` | **MATCH** |
| 2 | `load=G,Up,Up,Enter,Enter,Enter,2 (IGNORE CAVE),F2` | 0x49F0/0x49F1 (original 5, 5; ours 10, 10), **the same on the old engine**; it matched in chat 20, so bisect (chat 26). Lead: a band step writes the party's map square there (main.gd `_overland_step`); the original's save has the map square 5, 5 (bytes 0x3201-2), ours keeps the 10, 10 `mksave.py` put in 0xC04B/C: find what sets 5, 5 in the original (the band's LOAD_AREA_MAP 4,4,0?) |
| 3 | chat 24's seeded keys (`tpseed=11111111`) | **MATCH** (after Combat Chat 4's clock fix: fights move the clock) |
| 4 | `load=C,Up,Up,Y,Enter x3,F2` | **MATCH** (needs waits: a Y before the menu is up is lost) |
| 6, 7, 9 | as above | **MATCH** (7 with the ignore list) |
| 8 | as above | **MATCH** with the ignore list (its quick save doesn't hold the save-time slots) |
| 10 | chat 24's seeded keys | **MATCH** (the same) |
| 5 | chat 24's seeded keys through the vote, both fights and the closing scene to New Phlan, F2 (after Combat Chat 4's 49a5ec7) | **all but 2 bytes**: 0x49FD/0x49FE (the sky) original 11/10, ours 8/9 after the ending (the same on origin/main without chat 25's changes); the fights MATCH draw for draw (Tyranthraxus: 1718 draws, the same survivors), party and flags agree. Open for chat 26: where the original sets the sky after the closing scene (New Phlan's day values 11/10; ours keeps the night or 5:7's) |

Keyed runs are not always repeatable when the PC is busy (check 5's first run lost a key during a reference check and ended with another member dead; run again, it matched). Reference check (seeded), with all of chat 25's changes: 3:11 87/84, 5:5 91/88 (= baseline).

## Chat 26: 10 of 10

**All ten checks match** (5 with the usual ignore list, its save-time wall-set slots), re-run after the two rule changes
below; driver and logs in the lab, `data/c26/checks/` (`run.sh <n> <area>` takes the keys from chat 25's log of that
check, with Left/Right/Down kept).

- **Check 2** was never broken: `data/diff_6-19_orig/` held an end save the original made from another start (its
  clock, map square 5,5 and other bytes differ too). Played again in DOSBox from `data/diff_6-19_start/` (G: Up; Enter on
  the dragon text; Up to the cave 10,9; ENTER CAVE, Diogenes's three pages, back on the band; IGNORE CAVE; save F),
  the original has 0x49F0/1 = 10, 10 and the map square 10, 10, as ours: **0 differences**. The old save is kept as
  `data/diff_6-19_orig_old/`. Lesson: a check's original save belongs with its start save; re-take both together.
- **Check 5's sky** (0x49FD/E): after any NEW_ECL the original (GAME.OVR 0x3EFA) runs the new block's init, then its
  **on-move** (0x3FFF, the entry at DS:0x49E3) and, unless that moves on, the square's event (0x400E). Ours ran the
  on-move only when a step brought the party (chat 13's rule); the closing scene's NEW_ECL into New Phlan comes from a
  square's event, so 3:0's on-move (sky 11/10 before 14:00) never ran and 5:7's 8/9 stayed. Lab: a jump into 3:0 0,4 E
  saved at once has 0x49FE = 10 (J's was 9). Ours now runs the on-move after every NEW_ECL; a new game and a load go
  through the main loop (0x403E: the init, then the adventure menu) and don't. Check 5: **0 differences**. Its keys
  need ~75 s of `wait` after the closing scene starts (Combat Chat 4's timed pages): `...,fightend,n,wait x6,enter,wait,
  wait,e,wait x150,enter,wait,wait,enter,wait,wait,wait x150,F2` (`data/c26/checks/5.log`).
- **Script DELAY** (opcode 0x3A, GAME.OVR 0x3465) waits game speed x 225 ms, no key (START.EXE 0x709:0xDBE); ours waited
  0.45 s x (speed + 1) / 5, half the original's at speed 4 (P59: the hemp market's "YOU WANDER..." then two DELAYs and a
  random overheard line, 2:20 0xA535). No check moves (the checks run `--fast`).

## Chat 26: main-path gaps (queue item 2)

Rules built in main's files from GAME.OVR, each seen in DOSBox; the screens that use them are Combat's (board request).

- **Load and item limits.** 0x23795 (an item for a character; treasure TAKE via 0x6F0D, the shop's BUY, TRADE): refused
  when the character holds more than 15 items (0xC7) or load (0x102) + the item's weight (0x37, x the count 0x39 when
  above 0) > START.EXE 0xBA:0x13AB (the STR allowance table, ours `load_allowance`) + 1500. Money (0x24CDD, TAKE MONEY
  0x2570F): every coin, gem or jewel weighs 1; over the ceiling nothing is taken. Lab: save E = `mksave.py J E 3 8 4 5 E
  4AE7=254 pp1=1351` (Thrender at 1995 of 2000), the clerk's reward: TAKE, MONEY, GOLD 6 refused, 5 taken.
  `PartyMember.max_load`, `can_take_item`, `can_take_coins`, `coins_room`.
- **Raise Dead** (the temple, 0x4A86): HP 1, status 0, effects 0x20 and 0x37 off; CON - 1; then if CON >= 14:
  cut = (max HP - HP rolled 0xB1) / w, w = the sum over classes of level x (fighters CON - 14, others 2 above CON 15,
  else 1); max HP - cut, except at CON 17+ without fighter levels. Lab: `mksave.py J E 3 0 8 6 W pp1=3000`, Brother
  Sean's CHRDAT patched dead; POOL, HEAL (End moves the list), RAISE DEAD, YES: CON 15, max HP 5 (from 10, rolled 5),
  as `PartyMember.raised_from_dead`.
- **Detect Magic** (spells 5 and 11, effect 5; its handler is empty): START.EXE 0xBA:0x443 builds an item list's line
  and puts "* " before the name when any party member has effect 5 and the item's byte 50 or 51 is above 0 or byte 54
  is set. Lab: `mksave.py J E 3 8 4 5 E wplus1=1 4AC0=1` (0x4AC0 stops City Hall's rest interruptions), Darkstar
  memorizes and casts Detect Magic in camp; Thrender's items: " YES  * FLAIL", " YES  BANDED MAIL".
  `GameItem.detect_magic_marks`, `PartyMember.party_detects_magic`.
- **CALL 0x2C4E, 0x2C51, 0xC003, 0xC009** (7:26 and 8:27's wilderness recovery): the original's CALL handler (0x3A36,
  value - 0x7FFF) acts only on 0x2C90, 0x8000/1, 0xBA03, 0xC01E and 0xC018, so these do nothing there, as in ours
  (chat 24's note confirmed).

## Chat 269: no new checks; Champions of Krynn's engine work (lab only), seven items

- **Champions' engine work** (the Lead's go; docs/champions-changes.md "Built (main chat 269 …)"): the pack, record,
  a new game's start, the outpost's places, money in steel, the moons, the overland, Silver's move mode, the save.
  Every Champions key is new (content/champions); the shared code reads it only where game.json has it: Pool, Curse and
  Silver Blades unchanged. Seen in DOSBox side by side (`data/c269/krynn/eng/side.sh`, `side2.sh`), not as checks.
- **The gate:** godot OK, fast set 1081/1081 (3,722 s), the Curse list (below) on 268f692f over Combat 184's push
  (`data/c269/gate269.sh`, worktree `wta`; `fast269.log`, `dck_curse77.log`). Four runs before it were stopped
  (`gate_a`-`gate_d`): one to batch items, two for Combat 183's and 184's Silver pushes, one to set `DIFFCHECK_RES`
  (diffcheck.sh's 02:44 edit reads it under `set -u`: each check's work folder was left behind).
- No coverage to run (`pos/rank269.txt` = rank268; every sealed Curse check has its `cov230/<n>.json`).

## Chat 268: no new checks; chat 267's four items pushed; Champions of Krynn research 2 (DOSBox, docs only)

- **Chat 267's items** (Feeblemind's end; P227 and the menus' first word by site; the desk's P229-P231) rebased over
  Combat 181's twelve Silver Blades commits onto ac7b6c2c and gated there: fast 967/967 (8,738 s), Curse list 616/616
  (6,711 s) (`data/c268/gate268.sh`, worktree `wta`; `fast268.log`, `dck_curse77.log`). Chat 267's own last run
  (on 8e207dce) passed its fast set (967/967, 9,382 s) and was stopped mid Curse list for Combat 181's push.
- **Krynn research 2** (docs/champions-changes.md section 6, "Research 2"): a Champions lab in DOSBox
  (`data/c268/krynn/klab`); no engine code.
- No coverage to run (`pos/rank268.txt` = rank267; no Curse check sealed since list 77).

## Chat 267: no new checks; Feeblemind's end (Curse, Silver Blades); Silver Blades' plate +1 (P227) and the menus' first word by site; the desk's P229-P231 (all games); Champions of Krynn research (docs only)

- **Feeblemind's end works INT and WIS out again** (Combat 177's request; Curse and Silver Blades): `SpellCaster.ended`
  on game.json's feeblemind effect calls ItemPowers.curse_recalc 1 and 2 (lab data/c266/st266 `feeble.gd`). Gated
  with the items below (gate runs listed at the end).
- **P227** (Silver Blades, ORIGINAL'S BUGS off only): the Banite priest's PLATE MAIL +1 (MON1ITM 71 record 0, byte 50
  = 0) plays as +1; original-bugs S2. Lab runs keep the original's +0, so no check moves.
- **The menus' first word by site** (`EclVM.menu_first(site)`; Silver Blades' list in game.json; Curse's `true` and
  Pool's off unchanged: lab `data/c267/st267/mfirst.gd`).
- **Desk P229-P231** (all games; Combat's scripts/ui, small changes): the intro once per game folder (a game opened from
  the launcher after another showed a title waiting for a key and no credits) and a title outside the intro moves on
  after the game's title time; LIBRARY is OTHER GAMES (key O); the saved games' list takes E as EXIT (it loaded slot
  E). Lab `data/c267/st267/p229.gd`.
- Gate runs: `_a` on 2f85575a green (fast 967/967, 7,536 s; Curse 616/616, 6,602 s) but Combat 179's scripts push
  landed first; `_b` stopped for Combat 179's two requests; `_c` (fast 967/967 on 61a04655, 8,993 s) stopped for
  Combat 180's push; `_d` stopped for the desk's three; the last on 8e207dce.
- No coverage to run (`pos/rank267.txt` = rank266; no Curse check sealed since list 77).

## Chat 266: no new checks; item names from their words (all games); Silver Blades' save row switch, title, credits, spell counts, area names and wall marks; 400 ruins doors seen the same (lab only)

- **Every item's name from its words** (P221; all games): `GameItem.from_record` names a record from its words 47-49
  and byte 53 (ItemNames, the game folder from main.gd) and keeps the cached text only when they build nothing, as the
  original never shows the cached text. Silver Blades' DAX records cache stale names (the canary's "Footman's").
  Gate: the fast set and the Curse list.
- **Silver Blades (lab only):** the save row with ORIGINAL'S BUGS off (docs/original-bugs.md S1); the introduction's
  order and the credits screen (P217, 0 px); spell lists with counts (P222, 0 px); areas.json and wall_marks.json
  (P218). The ruins' zone doors: 12 specials and 400 doors the same in both (silver-blades-changes.md section 22).

## Chat 265: no new checks; Silver Blades' Curse import repairs a slipped Strength (switch off); the mine's first visit, the headquarters' door and the wyrm's death pages seen (lab only)

- **Silver Blades' Curse import** (Combat 175's request; P216's rule, docs/original-bugs.md C2): with ORIGINAL'S BUGS
  off a slipped permanent Strength (100 / 50) is put back (18 with a percentage, else the current byte up to 18)
  before the cut to the race's top (`curse_import.gd`); switch on as the original; party A's six import byte-equal
  (lab `imp254/run.sh`). Gate: the fast set and the Curse list.
- **Seen, no difference to fix** (docs/silver-blades-changes.md section 21): the mine's first visit (PICTURE 113 and
  its pages), zone 8's door picture to the headquarters and back (a refused step into it; the ECL block's tables
  read at the listing's address + 2), the wyrm's death pages (a lab-made 1-HP wyrm in both games). Fight items to
  Combat.

## Chat 264: no new checks; a plain step lets a picture's frames turn (all games); Silver Blades' big pictures from 112 (lab only)

- **A plain step sets the picture-turn flag** (all three games; *seen* in Silver Blades, the rule in Talonius' Pool
  v1.3, Curse and Silver Blades eclvm.pas GameLoop, read only): the walking loop sets it after every step, before the
  square's event; ours set it only for a refused step or a script's move (chat 163's `_pic_drawn`), so a picture a
  plain step's event drew held its first frame at PRESS and the other menus that turn frames. DOSBox, Silver Blades
  save C, the Well's wyrm (PIC 6): the original turns its eight frames; ours now too (main.gd `_step_into`). Gate: the
  fast set and the Curse list.
- **Silver Blades (lab only): PICTURE 112 and up is a full-screen BIGPIC** (Curse 120): game.json `big_pictures.from`;
  the opening's glacier (119) and the Mines' shaft (113) the same pixels as DOSBox. docs/silver-blades-changes.md
  section 20.

## Chat 263: no new checks; a locked door with nothing to offer (Curse, Silver Blades), the Red Plume's THE MONSTERS FLEE. (P211); three Silver Blades fixes and its test build (lab only)

- **The desk's Shrine of Bane door (Curse 4:33):** Jeremy's recording (2026-12-15 13:08, his build ecf4f04) shows his
  Ups at 0,11 N, a plain wall (wall 2, door bits 0: no menu in the original either); at 1,11 N ours shows LOCKED. BASH
  PICK EXIT. On the way: Curse's and Silver Blades' ChangeBarrierImpassable returns at once, so a locked door with
  nothing left to offer stays a door (game.json `door_none_keeps`; Pool's clears it, as ours did for all).
- **Silver Blades (lab only):** the refresh CALL clears the picture's flags (ecl.json `refresh_clears_picture`: the
  Well's DUCK shows the priest); a script's horizontal menu opens on its first word (game.json
  `menus.script_menu_first`: Marcus' door); the test build to the Mines' entrance (`GameData.test_build`, game.json
  `test`, the "Windows Test" export preset). Pool and Curse unchanged (switches off). docs/silver-blades-changes.md
  section 19.
- **P210 (Curse 1:80, the Standing Stones): no difference.** The original's PICTURE 120 and up redraws the whole window
  (Talonius' Curse DisplayBigPic: DrawWindowFrame's ClearBox 1,1-38,22), so TYRANTHRAXUS shows over an empty box after
  the paragraph has typed: chat 231's DOSBox frame `data/c231/ssA/a2.png` (check 993) equals ours' `w2.png`.
- **P211 (Curse 6:64, the lone Red Plume at 13,6), fixed (display; Curse main path):** COMBAT at a distance under
  reaction 2 with the party slower than the plume (speed 15) gives THE MONSTERS FLEE. The rule was right (the
  reconstruction's EclEncounterMenu: a fight only when the party's fastest is at least their speed; ours' comment said
  it backwards, now fixed); but the line had no typing time, so 9ACF's PRINT_CLEAR wiped it in the same frame. The
  encounter menu types its lines (typingDelayOn): now the script resumes with the line's typed characters
  (EclVM `_carry_chars`). Ours' films (`--write-movie`, 30 fps; lab `data/c263/p211`): before, no frame shows it;
  after, frames 1291-1295 type it, then the box clears. **DOSBox** (`p211/orig211.sh`: check 914's start, the walk,
  COMBAT, ffmpeg x11grab at 45 fps): the original types THE MONSTERS FL... over 3 frames (about 0.07 s), then clears the
  box and redraws the view without the plume: the line was never readable there either. The original keeps
  COMBAT WAIT FLEE ADVANCE on row 24 while the line types (then ClearBottomLine); ours blanked it: now kept, the choice
  lit (EclVM `ENC_MENU_LEFT`, cleared when the typing wait ends; `keep/after2_f1294.png` against `orig_f311.png`).
- Coverage: every sealed Curse check had its coverage file; rank263 = rank261. Gate: see the board's Main line.

## Chat 262: no new checks; the library's opening veil (P203), Silver Blades' ruins door and vertical menu (lab only)

- **P203 (Jeremy's desk item):** the library dims under a veil while a game opens, OPENING <TITLE>... large in the
  centre, a busy cursor (launcher.gd `_show_opening`). Not in a lab run, check or replay.
- **Silver Blades (lab only), two fixes:** the place line keeps the script's square as the refresh drew it (EclVM
  `place_drawn` "status"; ECL1.32's zone door: "3,15 E" with the new view); a script's vertical menu shows SELECT lit
  on row 24 (game.json `menus.vertical_select`; the Well's WHAT DO YOU DO?). Both games' frames the same after
  (docs/silver-blades-changes.md section 18). Pool and Curse unchanged (no status cells, no switch).
- Coverage: skipped this run (the Lead's budget for Silver Blades). Gate: see the board's Main line.

## Chat 261: no new checks; the message log in a fight (P202), Silver Blades' town's last events (lab only)

- **P202 (QoL, Jeremy's desk item):** H opens the message log in a fight at the player's keys (the menu, DONE's, MOVE,
  the aim: no H in the original there; Talonius' four rebuilds' combat code read for it), straight to the fight's
  lines; a cast's line carries the spell ("DARK ELF MAGE CASTS A SPELL: LIGHTNING BOLT"). Not in a lab run or replay,
  so no check's frames change. Filmed from check 1312's start (lab `data/c261/p202/`, `GBR_LOG_KEYS=1`).
- **Silver Blades (lab only):** the shop's and temple's place line seen in three screens (game.json `shop_place_line`, Combat 170's);
  the armoury, Marcus' house, leaving the town at 15,8 E and the ruins' first squares: the same frames in both games
  (docs/silver-blades-changes.md section 17).
- Coverage: no new sealed Curse check (rank261 = rank260). Gate: see the board's Main line.

## Chat 260: no new checks; Silver Blades' script menus (Enter, the arrows, the member keys), PARTY_CHECK seen (lab only)

- **A script's horizontal menu** (main.gd `_menu_arrows_light`, game.json menus `enter_takes_lit`, `arrows_light`): at
  Priam's teleporter (ECL1.16 3,0 E, DO YOU STEP THROUGH? YES NO, from save A) the original took Enter for the lit YES,
  Right / 6 lit NO, Left / 4 YES, comma nothing, Enter on NO stayed; Down / Up stepped the lit member (Up from the first:
  the last), End and Home lit the first (DOSBox, lab `data/c260/st260`, two runs each). Ours ignored Enter and the arrows
  and had Pool's member keys there; now the same.
- **PARTY_CHECK's race key seen** (a made save in ECL3.96: THE DWARF REALIZES ... with the dwarf, not without, in both).
- **The opening from save A** to the Well: the text box and view match frame for frame; the treasure screen's
  differences are Combat's (board, main 15:41 entry (11)).
- Coverage: no new sealed Curse check (rank260 = rank259). Gate on 520cc74a: see the board's Main line.

## Chat 259: no new checks; Silver Blades' place line (the script's square) and PARTY_CHECK's keys (lab only)

- **The place line's script square and facing** (main.gd `_shown_square`, `_shown_facing`, game.json `status_cells`): the
  original prints the cells 0x4CFD / 0x4CFE unless 0x4CFD is 255, turns the facing by 0x4CFF, and keeps the square with
  0x4BFB set; save G in ECL1.32 showed "43,36 E 18:23" where ours showed "E 18:23" (DOSBox, lab `data/c259/st259`, and
  save E with the cells poked: 12,34 S, 7,34 E). Ours now the same text in all three.
- **PARTY_CHECK's Silver Blades keys** (ecl_vm.gd `_party_check_silver`): race, Charisma, thief skills, movement, class
  levels; code only (no save reaches a script with them).
- Coverage: no new sealed Curse check (rank259 = rank258). Gate on 7eb52431: see the board's Main line.

## Chat 258: no new checks; Silver Blades' fixed-disk pictures, HUMAN CHANGE CLASSES, monsters from MON1, the window's cells (lab only)

- **PIC pictures from their fixed disks** (main.gd `_pic_disk`, game.json `pic_disks`): a figure walking up with PIC 6 on
  disk 1 (ECL1.33's small red dragons, save C, the flag cleared) stopped on PIC NOT FOUND in ours; the original draws PIC4's
  dragon (DOSBox, lab `data/c258/pic258`, two runs); ours now the same frame, 0 pixels different.
- **HUMAN CHANGE CLASSES' rules** (class_change.gd, game.json `class_change`): TOMAS to fighter and NESSA to cleric in the
  original's Hall of Training (save E); the saved records equal ours' byte for byte after the thief-skill fix (lab
  `data/c258/cc258`). The menu item is Combat's.
- **Monsters from MON1** (PartyMember.load_monster, game.json `monster_file`, `monster_item_size`): on disks 2-3 ours found
  no monsters, and read MON1ITM's 63-byte items at 67; the original's Sargatha fight on disk 3 (save H) shows the DREAD
  GUARDs at 78 HP with a long sword, ours' MON1 73 the same (lab `data/c258/mon258`).
- **The character window's Silver Blades cells** (ecl_vm.gd, rule `window_reads_silver`): the Well's gem toll with 104
  gems said NOT ENOUGH GEMS. in ours; the original takes 100 and gives the clue (save C, lab `data/c258/well258`); ours now
  the same, GARRET left 4 as the original. The status 0x100 as Silver Blades' code and its revive (ECL2.52's heal): code
  only.
- Coverage: no Curse check without its cov file; `pos/rank258.txt` equal to rank257. The gate: `gate258.sh` (worktree
  `wta`), the fast set, then `curse_list77.txt` (615: list 76 plus 1308-1311).

## Chat 257: no new checks; Silver Blades' new characters, the XP bonus, the Ring of Wizardry and scroll bundles (lab only)

- **Silver Blades' CREATE NEW CHARACTER rules** (silver_creation.gd through CurseCreation; game.json chargen
  "silverblades"): a human fighter, a dwarf fighter / thief and a half-elf cleric / fighter / magic-user created in the
  original (DOSBox, lab `data/c257/cr`); every record field the dice don't decide equal to ours' (docs/silver-blades-changes.md
  section 13). Found and fixed on the way: the creator's racial-effect order, SetDefaultIcon's parts (record.json 0x153 is
  the icon, not a portrait), the attack level.
- **The XP bonus at Wisdom 15**: seen in a fight (the red-robed assassins, brought by the rest handler once [4A2C] was set at
  its game address 0x4C2C): TOMAS (15) +10%, ALWYN (14) none; ours the same. **The Ring of Wizardry**: the original's saved
  5th-level slots doubled (NESSA, saves E and H); ours the same. **A scroll bundle in scribing time**: REST TIME 09:15 in
  the original, ours now 555 minutes (it counted none); **scribing from it**: the original's .STF after the rest equals
  ours' (but the memory pointers). Silver Blades' scrolls are told by kind (39, 40, 73), not Pool's ITEMS slots.
- Coverage: 1308-1311 run (`pos/rank257.txt`): ECL6.66 489 -> 515 of 606; no new lines. The Curse list stays
  `curse_list76.txt` (611).

## Chat 256: no new checks; Silver Blades' vault, camp FIX, memorizing and the difficulty cell match (lab only)

- **Silver Blades' vault** (item 2; ecl_vm.gd State.VAULT, main.gd `_open_vault` / `_close_vault`): VAULT.DAT's coins
  after POOL byte for byte as the original's; the original's file with a deposited scroll read and written back byte for
  byte. **Camp FIX** (camp_fix.gd fix "silverblades"): save E's FIX rests 1,305 minutes, heals all and wakes TOMAS as the
  original. **Its own spell table** (spell_table.gd name_size; ours had read it with Pool's sizes) and memorizing's time
  (435 minutes for ALWYN's two picks, the original's REST TIME). **The difficulty level's cell** (0x4CF4, a new game 2;
  LOAD_MON rows carry it). docs/silver-blades-changes.md section 12; the screens' differences to Combat.
- Coverage: Combat's newly sealed 1302-1307 run (`data/c256/pos/cov230/`); `rank256.txt` against `rank255.txt`: only
  rises (ECL6.66 454 -> 489, ECL6.64 573 -> 575, ECL5.49 off the list), no new lines. **`curse_list76.txt` (611: 1302-1307
  added).**

## Chat 255: no new checks; P185's roof name; Silver Blades item 3's class rules and training match (lab only)

- **P185 / P197 (Curse, QoL):** areas.json `parts` name a rectangle of a map; Curse 5:51's roof (x 0-3, y 0-3) is
  WIZARD'S TOWER ROOF, its own automap map and title (2638cbb0).
- **Silver Blades' load-time class rules** (scripts/game/silver_rules.gd; game.json class_rules): party A's six Curse
  imports and a lab paladin and ranger byte for byte as the original's saves after ADD CURSE; the Player's saves A-J (63
  members) unchanged but save B's ALWYN, whose stale slots the original's own load also redoes (DOSBox: B loaded, saved
  as J). **Training** as the original's (DOSBox: a made dwarf fighter 8 / thief 13 trains both classes at once, record
  byte for byte). The fight's XP bonus at a cleric's Wisdom 15: code only. docs/silver-blades-changes.md section 11.
- Coverage: 1299, 1300 and Combat's newly sealed 1301 run (`data/c255/pos/cov230/`); `rank255.txt` against
  `rank254.txt`: only rises (ECL3.18 537 -> 560, ECL3.16 736 -> 757 instructions), no new lines. **`curse_list75.txt`
  (605: 1301 added).**

## Chat 254: no new checks; Silver Blades' MOVE, the Curse import, a new game's start and the backdrop match (lab only); P161 built

- **Silver Blades' MOVE (the Lead's ruling, match):** the walking menu MOVE AREA CAST VIEW ENCAMP SEARCH LOOK; Left /
  Right the lit word, Up / Down the member (wrapping), Home / End the first; MOVE gives EXIT, where the arrows step and
  turn until E. *Seen* (DOSBox, save E; frames `data/c254/mv254/o_*.png`, a second run `o2_*.png`; Talonius' Silver
  Blades MapMainMenu, read only): ours the same, key for key (`mv254/ours/`). Input, new area.
- **The Curse import:** ADD's CURSE source and `CurseImport.member` (content/silverblades/curse_import.json): six
  Curse GUYs added in DOSBox and saved, the same in ours: every copied byte equal; GARRET, FAELAR, TOMAS byte for byte
  after load; the paladin's and ranger's .SFX effects (8, 105) and cure disease equal (`data/c254/imp254/`). Left
  for item 3 (the character rules, load-time): DURGIN's saves and thief skills, ALWYN's cleric and NESSA's
  magic-user spell slots. Game state, new area.
- **A new game's start:** ECL2.17 at 7,13 N, VETERAN; its four texts, then New Verdigris 3,3 S 00:00 (DOSBox frames
  `data/c254/ng254/ng*_*.png`; ours `ng254/ours/`); fixed ours skipping ECL2.17's PRESS menus. Text timing and game
  state, new area. Left: PICTURE 119 drawn full width in the original (display, item 4).
- **The 3D view's backdrop:** SKY 250-252 and START.EXE's sky colours: ours' 88x88 view equals the original's at
  14,7 N, 14,7 W and 13,7 W (0 pixels differ; `data/c254/sky254/`). Display, new area.
- **P161 (desk, low):** the start screen as direction E's shelf (docs/launcher.md); a QoL screen, nothing to compare;
  seen in ours (`data/c254/p161/shot2c.png`).
- **Gates:** MOVE on 5843c5b4, the import on 1285e76f, the new game on ba58e3f1, the backdrop on c8c7555a: the fast set 66/66 or 154/154 each (143-559 s); the Curse list stopped each time for the next item. **On 04b87515 (all of them with P161):** the fast set 154/154 (582 s), `curse_list73.txt` (all 602 sealed Curse checks) **602/602** (6707 s, load 21 falling to 7). Combat 153 pushed scripts/ meanwhile: **rebased (0c69888e) and run again:** the fast set 154/154 (390 s), the Curse list **602/602** (6438 s), and Combat's two newly sealed Curse checks 1299 and 1300 **2/2** (279 s; `curse_list74.txt` = list 73 plus these, 604).
- **Coverage:** no new sealed Curse checks (602, all covered); `pos/rank254.txt` equals rank252.

## Chat 253: no new checks; P193 (Curse quick load's walls) fixed; P197 (the roof) matches; P198 (one SETTINGS) built; Silver Blades item 2 (lab only); the Curse list 602/602 (twice)

- **P193 (desk):** a quick load kept LOAD_AREA_MAP / LOAD_AREA_DECO and the load flag from the game before it: from the
  start menu's CONTINUE Curse drew the map owner's wall sets (*seen*, lab `tools/lab/qload.gd`: the Shrine, ECL4.33 on
  GEO4's map 32, drew 9, 10, 11; walking in and the original's load, check 810: 3, 10, 11), after another area that
  area's. The quick save keeps them now; an older one draws with the running script's own, as an original load does.
  No check covers it (every Curse check starts from GEO2:1's quick save and loads an original save).
- **P197 (desk): the Wizard's Tower roof matches** (*seen*, no code change): check 909's original save put on the roof
  (GEO5 map 51, 1,2; the clock 14:49, then 04:49), all 14 roof squares at each facing in DOSBox and in ours windowed: the
  3D view is the original's pixel for pixel in all 60 (`data/c253/q193/route.py`, `cmpview.py`; frames `o2`, `x2`, `o4`,
  `x4`). No check sealed (a frame comparison, no state).
- **P198 (Jeremy's decision, QoL):** the game's SETTINGS holds every option (paged as the start menu's); a QoL screen,
  nothing of the original's to compare; seen in ours (`data/c253/q193/set2/`).
- **Silver Blades item 2 (lab only):** the original's saves E and H load in ours (no script bank: the block from
  0x4BF2 - 0x200, the square from 0x1401); a camp save writes the original's bytes (the readied byte, the racial
  effects, the camp-save counter, 0x1406); REMOVE writes <NAME>.WHO, ADD lists SECRET's. Seen against DOSBox, frames
  in `data/c253/sb6/`: `docs/silver-blades-changes.md` section 7. No sealed check (Silver Blades has no check set yet).
- **Gates:** P193 with Silver Blades item 2 on cd646b21: the fast set 66/66 (216 s), `curse_list73.txt` (all 602 sealed
  Curse checks) **602/602** (6385 s, load 15); pushed as d676428a. P198 on 4ac20f24: 66/66 (163 s), **602/602** (6278 s,
  load 10-15). Runs on f3f13cd4, 281b1a3c, bc1db2f0 and e0c1fb7c were stopped (a new fix, or Combat pushing scripts/).
- **Coverage:** no new sealed Curse checks; all 602 covered; no new rank line.

## Chat 252: no new checks; Silver Blades items 1 and 2 begun in ours (lab only); the Curse list 602/602

- **Silver Blades (Jeremy's go, 07:05):** `content/silverblades/` (lab only, `GBR_GAME=silverblades`): the script
  machine's content (ecl.json), AWARD EXPERIENCE real, PROGRAM's arms, DAMAGE's dice; the 439-byte record, the 67-byte
  items, the save without the script bank. *Code* (Talonius' Silver Blades, read only) and the shipped and Player's
  files (`tools/lab/sbcheck.gd`); nothing of it yet seen against Silver Blades' DOSBox (no check: ours can't enter a
  Silver Blades game yet). `docs/silver-blades-changes.md`, "Ours for Silver Blades" items 1 and 2.
- **Pool's game.json marker_not SOUND.DAX** (a Silver Blades folder has GEO1.DAX, Pool's marker).
- **Gate** (e39a2f31, rebased over Combat 151): the fast set 74/74 (390 s); `curse_list73.txt` (every sealed Curse
  check, 602) **602/602** (7226 s, load 12-15). A first run on 4eb6632f stopped when Combat pushed scripts/.
- **Coverage:** 1271, 1282-1290 covered (`pos/cov230/`); `pos/rank252.txt` has no new line (fewer gaps in ECL4.37,
  3.16, 4.33, 1.80, 2.3; 2.2 gone); 1291-1298 (sealed during the run) covered too: still no new line (3.18, 4.32,
  5.53, 1.80, 3.17 better; 3.21 and 6.69 gone). All 602 sealed Curse checks covered.

## Chat 251: no new checks; coverage unchanged; Silver Blades' six DOSBox checks done (no engine code); no difference needing a fix

- **Coverage:** 585 sealed Curse checks, all with `pos/cov230/<n>.json`; `pos/rank251.txt` equals `rank250.txt`.
- **The Lead's item (Silver Blades, research only):** `docs/silver-blades-changes.md` section 6, each *seen* with its
  frame or bytes and a second look, in main's lab on :99 with its own copy (`~/gbr/lab/sbroot`; `data/c251/sb6/`):
  (1) the shield beside a mirror prints YOUR HANDS ARE FULL! for about 0.1 s at speed 9 (Player 150's "no message" is
  a flash); (2) the Curse import skips a .GUY whose byte 0x84 is 0x80 or more, and the readied pointers don't come
  over; (3) no script names 0x4BE6 or 0x4C38 (always 1 and 0); (4) the game never ends (the Vault of the Soul's win
  sets [4CD9]; the Well's closing words; code only); (5) the vault's platinum-to-gem trade is ECL1.16's script (150
  platinum buys 1 gem and costs 150); (6) ITEMS: 128 records in both games, but Silver Blades' table is its own.
- `curse_list71.txt` not run (no code change; the PC at load 12-13).

## Chat 250: no new checks; coverage unchanged; Silver Blades' changes from Curse researched (no engine code); no difference found

- **Coverage:** no sealed Curse check without a coverage file (585 sealed, all in `curse_list71.txt`, all with
  `pos/cov230/<n>.json`); `pos/rank250.txt` equals `rank249.txt`: nothing new to classify.
- **The Lead's item (3), research only:** `docs/silver-blades-changes.md` (Talonius' Silver Blades and Curse rebuilds,
  read only; Silver Blades' own files decoded by `tools/ecl.py`; the Player's *seen* notes). Lab `data/c250/sb/`.
- `curse_list71.txt` not run (no code change; the PC at load 12-15).

## Chat 249: no new checks; coverage up to date; the Lead's ruling on 3.18's lie (keep ours); no difference found

- **The Lead's ruling (board, 2026-12-12 01:14): (a)** on chat 248's 3.18 YOU LIE! then LIE (the original hangs): ours
  keeps the step limit's stop (Alias and Dragonbait stay); docs/known-differences.md's line says so. No script change.
- **Coverage:** the two checks sealed in chat 248 had no coverage run: `runcov230.sh 1280 1281` (`/tmp/pos220/proj`
  refreshed by rsync); `pos/cov249.txt`, `pos/rank249.txt`. Newly covered: 2.4 9BD1 (YOU ARE BEING TAKEN TO THEIR
  LEADER) and 5.53 A7C8 (I WILL TRY ON MY OWN); every sealed Curse check (585) now has a coverage file. Nothing else
  changed: every uncovered run is in chat 248's "Looked at, left" or the earlier lists (fight-bound: Combat's or
  docs/curse-fights.md's set pieces; dead code; the random wilderness tables). **4.33 A187** (the hooded woman's second
  visit) offered to Combat from 1201's end (board, main 240's Shrine/Cave request).
- **The Curse list** not run: no code change, no new sealed check (`curse_list71.txt` stays the list), and the PC at
  load 13 with two other lanes running.

## Chat 248: checks 1280, 1281 (Curse: Tilverton's hideout ECL2.4's surrender, the cave ECL5.53's maiden refused); 2 MATCH, sealed; one difference found, not fixed (game state, new area: the Lead's ruling)

- **Coverage brought up to date first:** 18 sealed Curse checks had no coverage run (1200, 1225, 1251-1257, 1270,
  1272-1279; `pos/rc248a.sh`, then 1200 and 1225 by hand with `runcov230.sh`;
  `/tmp/pos220/proj` refreshed by rsync); `pos/cov248.txt`. Now covered: 3.17 AE2D, 3.18's Mogion lines (AB8E, AFD5),
  3.21 9F03, 4.32 B23F, 4.33 A237 and AD7C, 4.34 9922, 5.50 A6F1 and AEAD.
- **1280 (Curse 2:4, the checkpoint's surrender; game state; main path for a party that gives up):** check 1060's start
  (5,12 W, mog_strong), dice 11111111: W to the checkpoint, DO YOU SURRENDER? **YES**: YOU ARE BEING TAKEN TO THEIR LEADER
  (9BD1: [4A21] 1, the party set at 2,12 by the script's writes to the position cells), YOU MEET THE LEADER ... JOURNAL
  ENTRY 11, his fight on QUICK as 1051's (w!206), won, journals 54 and 53, the dream, the edge of Tilverton (lab
  `su248a`). MATCH. Frames 1-3 equal but the mini-map; frame 4 is mid-fight (not comparable).
- **1281 (Curse 5:53, the maiden refused; game state; new area):** Combat's 1097 (start, keys, dice 22222222) to WILL YOU
  TAKE HER BACK? **NO**: ' I WILL TRY ON MY OWN. STILL THANK YOU FOR YOUR HELP. (A7C8), Enter, camp save in the cave
  (lab `mn248a`: the original's keys at wait=2 each through the fight). MATCH. The original's page seen (`a1`); ours'
  frames not taken (the fight is too slow in a windowed run).
- **Found, not fixed (game state; new area): 3.18's YOU LIE! then LIE hangs the original.** At 12,15 (ALIAS GRABS ...
  TATOO?) EVADE rolls RANDOM 99 and only 50 gives YOU LIE! (A206-A274); TELL TRUTH / LIE; LIE prints WE CAN'T STAY HERE.
  GOODBYE., then A2D2-A320 looks for Alias and Dragonbait with LOAD_CHAR [6E79] but never raises [6E79], so it loops on
  the first member for ever. The original (885's start, a reseed to 1FC71FC7 before EVADE; lab `ok248b`): after the
  Enter the screen stays (frame k12), Up, Left, Enter and A change nothing, the square and clock stay (12,15 W 11:37;
  second look: `m1`, `m2` and the script's loop). Ours: the VM's step limit stops the script (state ERROR), then the walk
  goes on with Alias and Dragonbait still in the party (lab `li248a/win2.log`). No check possible (no save at the end).
  To the Lead (Requests): keep ours as is, or remove the two as the script means.
- **Looked at, left:** 4.33 A187 THE OFFER IS STILL OPEN (the hooded woman's second visit, [4A03] 1: both answers end
  in a fight, YES as 1200, NO as 1201; Combat's, from 1201's end); 6.66 AC16 YOU GATHER THE VALUABLES (after the
  margoyles' fight); 6.67 AB80 (the finale's bonds: Combat's set piece); 2.2 A2BC THE THIEVES LEAP INTO THE FRAY (the
  guild's ATTACK: a fight); 2.4 AFD2 THE SHRILL ALARM (after a fled checkpoint fight, as 2.3 B514). Every other
  uncovered run is in chat 246's and earlier lists (fight-bound, dead code, the random wilderness tables).

## Chat 247: checks 1278, 1279 (Curse: the Thieves' Guild ECL2.2 into the sewers ECL2.3, Yulash ECL3.16 into the Pit ECL3.17, both with the AREA map up); 2 MATCH; one difference found and fixed (display, main path)

- **1278 (Curse 2:2 -> 2:3, the guild into the sewers with the AREA map up; display; main path with the map up):** check
  1078's start (8,9 E), dice 22222222 (11111111 meets the guild's wandering dogs at 10,13); A, the walk to 10,13, the locked
  door PICKed, 10,15 (THE GREEN SLIMY MARKS), a step south: the sewers at 0,0 S, ECL2.3's init sets [4BFB] 1 (no map) and
  types YOU ARE ENTERING THE FOUL SMELLING ...; Enter, a turn, a step (lab `data/c247/sw247b`). MATCH. **Found (display;
  fixed):** the original keeps the guild's map (and its place line) while the entry text types (frames a1, a2), then draws
  the 3D view with no map (a3-a8; A there says NOT HERE); ours drew the sewers' map at once and kept it, with no way to
  close it there. Talonius' Curse mapview.pas DisplayMapView (and Pool v1.3's): the view's draw turns the map off where the
  area has none (read only). Second look: the reconstruction's routine and frames a3-a8. `main.gd` `_draw_screen`: with the
  no-map byte set the map goes; while a Curse arrival holds the old view (`_arrival_held`) the old map stays (`_area_last`).
  Frames with the fix (`sw247c`): all equal but the time a row up (the mini-map's own layout, P184).
- **1279 (Curse 3:16 -> 3:17, Yulash into the Pit with the AREA map up; display; main path with the map up):** check 1172's
  walk with A first (`yp247a`): YOU SEE BEFORE THE PIT's picture over the map, NEW_ECL 17, the arrival's five pages. MATCH;
  the original draws the Pit's map during the pages (a4-a10); ours with the fix the same (`yp247b`: mini-map only).
- **Looked at, left:** the guild entered from the sewers keeps [4BFB] 1 (the original: no square on the place line, A says
  NOT HERE; ours the same); a wanted party's thief (1102's start) in Tilverton with no square: A refused, no map; a PICTURE
  with a head (DisplayPortrait) is ours' `_event_image`, under chat 246's fix. Coverage (`pos/rank244.py`) as chat 246's.

## Chat 246: checks 1274-1277 (Curse: the Cave of the Dracolich ECL5.50's Silk, the Pit ECL3.17 with Dragonbait alone and with the AREA map up); 4 MATCH, sealed; two differences found and fixed (display, main path)

- **1274 (Curse 5:50, Silk with no woman in the party; game state; main path variant):** check 869's start with ALWYN and
  NESSA male (.SAV byte 0x119 = 0; lab `data/c246/nw0`, work dir `nw1`): the dark elves, YES, Silk, then IT IS TOO BAD YOU
  HAVE NO WOMEN ... SHE LEAVES. (5.50 A6F1; [6BD6] reads the gender, check 869's rule), a step. MATCH.
- **1275 (Curse 5:50, Silk pays for both; game state; main path):** check 975's start with [4A64] 1 too (save byte 0x2C9;
  `hs1`, work dir `hs2`): I WILL PAY YOU WELL FOR THE DRAGON'S BLACK HEART AND BLACK EGGS (AEAD-AED1), YES, the treasure,
  EXIT, NO, THEN TAKE CARE ...; back on 6,15: nothing. MATCH.
- **1276 (Curse 3:17, Dragonbait alone; game state; main path when Alias has died):** check 726's start with ALIAS dead
  (status 0x195 = 6, 0x196 = 0, HP 0x1A4 = 0) and [4A2E] 130 (`ab1`, work dir `ab2`): 3,5's cleric, Enter twice (the
  second opens the AREA map: Curse's walking Enter takes the lit word), 4,9's lemon, 7,11: YOU SMELL BRIMSTONE.
  DRAGONBAIT LOOKS DISTURBED ABOUT SOMETHING. (AE2D; B0A6 works [4A2E] out again from the records). MATCH. **Found
  (display, main path; fixed):** with the AREA map up the original draws the script's PICTURE 18 over it at 4,9 and 7,11
  (frames a4, a7) and the map again after PICTURE 255 (a5, a8); ours kept the map. Talonius' Curse eclvm.pas EclPicture
  (and Pool v1.3's) leaves the map flag (read only). `main.gd` `_draw_screen`: the map only with no picture up; opening AREA
  drops a picture that's up (as check 1165's closing).
- **1277 (Curse 3:17, the slugs with the AREA map up; display; main path):** check 884's start (`sp2`, work dir `sp3`),
  A (the map), the locked door, P (picked), 6,14: GIANT SLUGS ... ATTACK EVADE, EVADE. MATCH. **Found (display, main path;
  fixed):** the original's figure turns the map off: the figure on the 3D view and the 3D view after (a3-a5), as
  Talonius' DisplayMonster (Curse and Pool v1.3: SPRITE_START, APPROACH, the encounter menu; read only); ours kept the
  map. `ecl_vm.gd` `sprite_started`, `main.gd` `_after_vm`. Second look for both: the reconstruction's routine.
- **Looked at, left:** 2.3 B514 (THE PIERCING ALARM: only after fleeing a checkpoint fight, [6DC7] 1; Combat's); 6.69
  9CD8 and 3.21 9CDF (the random wilderness fights' table); 1.80 A819 / 1.81 A4BF (dead code); 1.82 (the attract demo);
  2.3's sewers refuse AREA (NOT HERE), so no figure-over-map check there. `/tmp/pos220/curse_all_ecl.txt` was gone after
  the power cut: copied back from `data/c246/pos/`.

## Chat 245: checks 1258-1270 and 1272 (Curse: 5.53's caves, Haptooth ECL5.49, Myth Drannor ECL6.64 and ECL6.66, the Thieves' Guild ECL2.2, Tilverton's hideout ECL2.4, the Shrine ECL4.33; the Pool import's AC and limits, P179, P180); 14 MATCH, sealed; one difference found and fixed

- **1270 (Curse 2:1, the training hall's ADD from POOL; P179; display and game state, new area: the import):** check 685's start and keys with
  DURGIN.CHA's DEX poked from 13 to 17 (lab `data/c245/pd0`, `ac1a`). The original's party list shows DURGIN at AC 7 right after
  ADD (frame `ac1a/a2.png`) and saves 0x19A = 53 (AC 7; 685: 50) with the thief skills' Dex share. Ours showed AC 10 (the record's
  base) until the walking screen worked the record out; the save matched already. **Fixed** (`scripts/party_menu.gd`: a Pool import
  runs `recalculate()` as a .GUY's does: Talonius' Curse LoadChar ends in RecalcStats); MATCH and every frame equal; 685 MATCH.
- **1272 (Curse 2:1, P180: the import's race limits; game state, new area):** the same with DURGIN.CHA at INT 18, DEX 18, CHA 18
  (lab `pd1`, `cl1a`): the original keeps INT 18 and clamps DEX to 17 and CHA to 16, a dwarf's limits (saved 0x12-0x1B). Ours the
  same: MATCH, frames equal (no change).
- **P178 and P176 (Jeremy's decisions, built after the films; QoL and text timing):** Esc on the walking screen opens SETTINGS
  (BEEPS, VOLUME); script text types letter by letter at the game's rate (Curse speed x 3 ms, Pool x 10 ms), the prompt or
  menu right after (ours' films `p176/u3`, `u4`: 1264's spirit types over 0.5 s, the menu at once; 677's street 0.67 s,
  PRESS ENTER at once). Curse's typing holds are shorter than before (3 ms a letter, was 10). Found: at a picture event the
  original blanks row 24 while the text types (known-differences, Curse; one film).

Lab `data/c245/`. Coverage over 1233-1250 and the new checks (`pos/rc245a.sh`, `pos/runcov245a.log`, `pos/cov245.txt`;
`rank244.py`). Each probed in the lab's DOSBox first (pos.py, peek.py after every key); every save equal byte for byte.
- **5.53's caves are a node graph with a virtual coordinate** (walk model `bfs553.py`, `wa553.txt`, the block's bytes
  `ecl553.bin`): a wall 15 door sends the party to a node (x, y tables at 9537/956F) picked by the square's byte & 63 from
  three tables per level ([4C07]; 95A7/95DF/9617 for level 0), the third choosing by the virtual y ([4C03]); every step,
  a door's too, moves [4C03]/[4C04] by its facing. A wall 14 is the level's way: with [4C05] = [4C03] up (at level 0: YOU
  ARE ABOUT TO LEAVE), else down a level. The model matched the original for 60 steps.
- **1258** [xd1a] `dg53` (city53a, ALWYN with a Drow Long Sword): the start square's east door to the entrance node
  (2,8), E: **YOU ARE ABOUT TO LEAVE** YES: **YOUR DARK ELF ITEMS FADE AWAY IN THE SUNLIGHT** (the sword gone), the edge of
  Shadowdale. (Chat 244's try turned back and stopped one step short.)
- **1259, 1260** [ts1a, ts2a] `dg53`: two levels down (61 keys; the wounded man at 9,8) to **TARSUS** (the square with
  byte 63, 10,10): INTERESTED? NO: 'I TRAVEL RARELY ...'; YES: the tithe (ROB 1, 10, 10), the drow items fade, Shadowdale.
- **1261** [fd1a] `dg53`: down a level, 15,7 to 14,7 facing W (a level-1 door whose node is 128): **YOU HAVE FOUND A FALSE
  DOOR**.
- **1266, 1267** [as1a, al1a]: **the other two caves** (the cave's init picks [4C08] from [4C9B], which the overland copies
  from [4C9C]: a start with save byte 0x339 = 2 or 3; the story counters [4C22] (0x245) and [4C23] (0x247) set 1), DICE
  33333333 (found by `aptry.sh <seed> <start>`; 11111111 gave nothing in 24 steps, 22222222 monsters): `ap0` the dark pit,
  the first step: **THE ASHEN REMAINS OF ANOTHER PARTY OF ADVENTURERS** (2508 XP; two MU scrolls, padded armor: a scroll
  taken, LEFT ... NO); `ap1` the twisting cavern: **YOU FIND A MAKESHIFT ALTAR SPATTERED WITH FRESH BLOOD.**
- **1262** [pe1a] 1184's start (`pe0`): 0,3's peasants LEAVE (back to 0,2); 1,1's TRY TO TALK FURTHER; camp, rest on 1,1
  (byte 132, event 4): **'PLEASE MOVE ON TO THE INN. YOU PUT US IN GRAVE DANGER.'** Ours' keys paced as 1250's (`playout`,
  20 waits a key, 60 after the rest's R). 5.49's map is GEO5 block 50 (as Hap's caves: LOAD_AREA_MAP 50).
- **1263** [ch1a] `r6c` (r6b with [4CD5] 1, save byte 0x3AB): the walk northeast (`bfs666.py`, `wa666.txt`; the sewer
  grate LET IT? YES, ENTER? NO), SEARCH on, 14,3 (event 6): **JUST AS THE DYING MAN DESCRIBED, YOU LOCATE A CACHE**; the
  treasure (533 XP; a long sword, a girdle, gauntlets): the sword taken, THERE IS STILL TREASURE LEFT ... NO.
- **1264** [sp1a] `rq/s`: 3,14 (event 1): AN ELFISH SPIRIT APPEARS ... ATTACK: **THE SPIRIT DISAPPEARS.**
- **1265** [rt1a] 1078's start, DICE 33333333: THE RUNNING THIEVES, FLEE: **THEY GROWL LOUDLY AS YOU ESCAPE.**
- **1268** [fk1a] 713's start, DICE 22222222 (`fktry.sh <seed>`: 11111111 and 33333333 met a patrol on the way): in at 11,0,
  west round the event squares (`bfs204.py`, `wa204.txt`, GEO2 block 4) to 8,0 (byte 129): **YOU SEE THE REMAINS OF A FIRE
  KNIFE CHECKPOINT. ONLY FIRE KNIVES ARE AMONG THE BODIES.** (THE HIDEOUT IS STRANGELY QUIET on the way with 11111111.)
- **1269** [dt1a] `dt0` (1182's start `hw/s2` moved to 2,14 S by save bytes 0x3201-0x3205), DICE 22222222: SEARCH on, the
  altar (2,15): DETECT TRAP, DISARM TRAP, DURGIN: **A CLOUD OF GAS** (more members hit than 1182's), the treasure, EXIT, NO.
  **The disarm failed under all five seeds tried in DOSBox** (1182's 11111111, then 11111111-44444444 from `dt0`), though
  WHO makes DURGIN current and his record holds 82 at 0xEC (remove traps; the script reads [7CA7]): the value the original
  reads must be lower (armour on a thief, perhaps; not followed). Ours fails the same. YOU SUCCEEDED! (A7FE) stays unseen.
- **4.32's pickpocket (A35F-A68A) is unreachable in the original** (no work): the script's PARTY_CHECK passes 0x7CA5, and
  Curse's routine (Talonius' Curse EclCheckParty, read only) reads thief skills only for operands 0x80A5-0x80AC, so it
  writes nothing and [7F79] keeps the AND's 0: SOME ZHENTIL KEEP GUARDS COME CRASHING OUT always. Second look: check 1249's
  party has DURGIN, a fighter/thief (record byte 0x75 = 14, skills at 0xEA-0xF1 nonzero), and the original printed CRASHING.
  (Chat 244's "byte 0xA5 of 1 counts as none" read the wrong byte: 0xA5 is the script's zone address, not the record's.)
  It is Curse's only PARTY_CHECK; ours ignores the address and agrees.
- **3.16's A DREAM-LIKE VOICE (9EAE) is unreachable**: it needs x 2 on an event-3/9 square facing N; GEO3 block 16 has those
  events only at 11,2 and 3,8.
- Left, all fight-bound (Combat's): 5.49's AKABAR PRESSES FORWARD (a PARLAY with Akabar alive, then the patrol's fight) and
  the trade routes (after the efreet); 5.53's rest-interrupted monsters and the girl's fights; 6.64's THAT IS UNKNOWN. DIE!;
  6.66's Tirsheya, the dying man's thanks, the rakshasa's WAIT. Frames: equal but the mini-map's own layout,
  the overland marker's blink, a PIC's animation frame (1263's margoyle) and SEARCH above the time while the mini-map is up (P78).

## Chat 244: checks 1233-1250 (Curse: Myth Drannor's ruins ECL6.64, Hap's caves ECL5.50, leaving Hap ECL5.48, Zhentil Keep ECL4.32, Haptooth ECL5.49); 18 MATCH, sealed; two differences fixed (PICTURE 255's square byte; Combat 145's overland placement)

Lab `data/c244/`. Coverage over 1227, 1229-1232 and Combat's 1199, 1201, 1202, 1226, 1228 (`pos/runcov244a.log`, `runcov244b.log`;
`pos/cov244.txt`, blocks ranked by uncovered text runs: `pos/rank244.py`). Every save checked for the path (cells, grabs); frames
equal but the mini-map's own layout and the salamanders' PIC animation frame (1238's first, 1239's eighth: the animation's
timing).
- **1233-1236** [dm1a-dm4a] `rq/s` (2,15 E, [4ABA] 128; walk model `bfs664.py`, `wa664.txt`) to 13,14 (event 3): **A SPIRIT
  APPEARS ... PRINCESS DAEMIR.** ACCEPT: GO FORTH WITH MY BLESSING ([4ABA] 133, [4ABB] 2) and the swanmays' line (ALWYN);
  REJECT: YOU PRESUME TOO MUCH! ... YOUR WEAPONS WILL TWIST IN YOUR HANDS ([4ABA] 118, [4ABB] 254); from `dm0` ([4ABA] 127):
  YOU HAVE DESPOILED THE GLEN ... ACCEPT: YOU ARE FORGIVEN (128); FLEE (A27F: back to 13,13, PICTURE 255).
- **Found and fixed (1236; game state; Curse new area; both games):** after FLEE the original's save has 13,13's square byte
  (0xC04F = 0) with 13,14's wall ahead; ours kept 13,14's byte (3). A PICTURE 255 that redraws the view (a picture or a figure
  up) reads the square's byte where the party now stands (Talonius' Curse DisplayMapView, read only, reads the event byte in a
  3D area); with nothing up it draws nothing and the byte stays (744's red web RETREAT, as before). `ecl_vm.gd` PICTURE.
- **1237** [rb1a] `silk/s` (7,11 W, [4A60] 1): the walk to 15,13 (AT YOUR APPROACH, THE ELVES COLLAPSE THE TUNNEL), 15,11 facing
  E and a step: **THE WAY IS BLOCKED WITH RUBBLE** (the pre-move vector 9E6B: byte 144, facing E). Walk model `bfs550.py`.
- **1238** [sl1a] 1154's start, DICE 44444444: the salamander pools, **PARLAY NICE: 'YOU COLD THINGS SHOULD LEAVE ...'**.
- **1239** [sk1a] `sk0` (1154's start, ALWYN dead, [4A63] 6): PARLAY SLY ('WE HAVE NO LOVE FOR DARK ELVES'), the casks YES, WHO:
  ALWYN (**THAT ONE IS NOT HEALTHY ENOUGH**, cleared by WHO at once in both), TOMAS (THE HEAT IS TOO INTENSE ... TRY AGAIN? YES;
  the WHO's light stays on TOMAS), GARRET: **ALL THE CASKS HAVE BEEN EMPTIED**.
- **1240-1242** [de1a-de3a] 1154's start to 14,7 (event 4): FOUR FEMALE DARK ELVES ... WILL YOU ACCOMPANY THEM? NO: **AS YOU
  WISH ...**; ATTACK: **'PARANOID FOOLS!'**; YES (the escort's step), SILK ... WILL ALWYN STEP FORWARD? NO: **'THAT IS TOO BAD
  ...' SHE LEAVES**.
- **1243** [sm1a] `sm0` (1154's start, [4A61] 1), **DICE A2A2A2A2** (first draws 0, 1: a patrol, then the mark): 13,6 facing S:
  **YOU HEAR A PATROL APPROACH FROM BEHIND YOU** (the party turns N), **A PARTY OF ELVES SPOTS YOU, BUT SEEING SILK'S MARK, THEY
  MOVE AWAY**.
- **1244** [sr1a] 1154's start, DICE A2A2A2A2: the patrol (THE PATROL WATCHES YOU), ADVANCE twice, PARLAY NICE: **'YOU ARE TOO
  WEAK ...' DO YOU SURRENDER? YES: THEY TAKE MONEY AND ITEMS** (ROB 1, 50, 125: the same items and coins taken).
- **1245-1247** [wl1a-wl3a] 1154's start, east through 15,5's door off the map: **THIS WILL TAKE YOU TO THE WILDERNESS** NO;
  YES, VILLAGE (5.49); YES, BEYOND (5.48: AKABAR FROWNS AT YOU ... HE STAMPS OFF; the overland).
- **1248** [dg1a] `dg0` (1154's start, ALWYN with a Drow Long Sword copied from `dk`): BEYOND: **AFTER A SHORT TIME IN THE
  SUNLIGHT, YOUR DARK ELF WEAPONS AND ARMOR DECAY TO USELESSNESS**.
- **1249** [pp1a] `pp0` (1191's start, mog_strong, moved to 13,6 S): 13,7 (event 30): **no pick-pocket skill counts** (NESSA's and
  FAELAR's byte 0xA5 of 1): SOME ZHENTIL KEEP GUARDS COME CRASHING OUT ... THEY GLARE. The pickpocket scene (A35F-A68A) needs a
  thief with the skill (Talonius' EclCheckParty, read only: 0xA5-0xAC are the thief skills); none in the lab's Curse saves.
- **1250** [hp1a] `hp0` (1184's start, AKABAR BEL AKAS dead): camp, rest: A DARK ELF PATROL ARRIVES, PARLAY NICE: **'OFF THE STREET
  PEASANT SCUM ...'** (A70E finds no living Akabar, so no AKABAR PRESSES FORWARD). Ours' keys are 1184's (`playout`, 20 waits a
  key: the rest's pace) to its COMBAT, then PARLAY; frames not compared (ours' pacing differs from the grabs').
- **Combat 145's centaurs (main path; game state; fixed, 86c70b53):** after an overland load the original's map buffer is empty
  and its placement walls read it (Talonius' Curse WallBetween / GetBarrierType, read only: every side open); ours read the map last
  decoded, so the second ring went north of the anchor (9,14), not east (10,15). Ours hands the fight an empty map when `_no_map`:
  centaurs 13-18 on the original's cells (chk_cen as lab `cd/9244`, GBR_FIELDLOG); chk_cen still parts later (Combat's).
- Coverage left in these blocks: 6.64's thri-kreen grave and spider fights, 6.66's (Tirsheya, the dying man, the rakshasa),
  5.53's (Tarsus, the false door, the drow items at its exit, the ashen remains) and 3.18's Mogion fights (Combat's).
  **6.66's YOU HAVE TIME TO YELL BUT A SINGLE WORD (9CC0-9D55, TYRANTHRAXUS) is unreachable:** the patrol's set-up writes [4A02] 2
  (9BC4) before its menu, and PARLAY takes that path only with [4A02] 0. **5.53's exit with drow gear** (9E1C): `dg53` (city53a
  with a Drow Long Sword) is ready; turning back at the entrance walks on (`old/xd1a_a`): the cave is a node graph ([4A07], [4A08]),
  its way out still to find.

## Chat 243: Combat's check 1200 made steady; starts for Combat's 19:13 request; checks 1227, 1229-1232 (Curse: the Wizard's Tower ECL5.51, Dagger Falls' manor ECL4.37); 5 MATCH, sealed; no new difference, no code change

Lab `data/c243/`. Each probed in DOSBox first; every save equal byte for byte; frames equal but the mini-map's own layout (44 frames).
- **Check 1200's [7F79] (Combat 144's 18:59 request): no writer to fix.** [7F79] at 1200's end is 4.34's after-scene roll (89D4
  RANDOM 99; under 15 is YOU ARE ATTACKED BY A BAND OF MINOTAURS AND PRIESTS). THE BOND OF FZOUL FADES sets ANIM_REQUEST
  ([4CFF] 255 at 8365): while that page waits the original tints the picture with Random(256) pairs, as many as the wall time
  allows (hw144a: a 240 s stall, 4.39 million draws in its trace; its last draw n=100 -> 59 = the save's byte), and ours tints on
  its own generator (known-differences, Curse: listed by main 195). Two original runs from 1200's start (4 s and 15 s at that
  page) leave it with seeds 0b993db3 / 16cf545d; reseeded 11111111 after its Enter, both save [7F79] 70 and 1200 MATCHES against
  either (`data/c243/cd/1200`). Combat moves the keys and orig over and seals.
- **Starts for Combat's 19:13 request** (`data/c243/starts243.txt`, each seen in the original): the bond's compulsion (4.33 8B41,
  PARLAY at a patrol, RANDOM 99 < 10: 1202's start, reseed 10000018 at the menu); 4.34's YOU WAKE UP IN A CONFUSION OF VOICES is
  **unreachable in play** (4.34 is entered only by 4.33's 8A22, which writes [4CE3] 1 at 8A1C just before): made start `wk33`
  (1200's end, [4CE3] 0, [4BF2] 33, so the load runs the init); B254 / B2EE are 4.32's **temple-front fights** (event 5 at 1-3,7:
  PRIESTS OF BANE RUSH, COMBAT 9954; won, REINFORCEMENTS ... DO YOU DO SO? NO, COMBAT 99EE), not street encounters: 735's start.
- **1227** [nd4] `nd0` (1216's start, GARRET dead): WHO WILL READ THE NOTE? GARRET: **THAT ONE ISN'T HEALTHY ENOUGH** (the line is
  cleared by WHO's prompt at once: nothing shows, in both), ALWYN reads; the explosion's pages, GARRET's turn a page with no line
  and no draw.
- **1229** [td4] `td0` (1212's start, GARRET dead): WHO WILL ENTER THE ROOM? GARRET: **THAT ONE CANNOT ENTER**, PRESS ENTER, WHO
  again with the light still on GARRET; NESSA enters, CONCENTRATE to the end (gone).
- **1230** [tw5] 1212's start, **DICE CCCCCCCC** (from `trial.py`, the Trial's rule fitted to 1229's rounds): CONCENTRATE four times
  (29, 18, 7 feet): **AS THE SPHERE REACHES THE RED WIZARD ... EXPLOSION**, THE CHESTS LINING THE WALLS CONTAIN MANY VALUABLES, the
  treasure left (EXIT, NO).
- **1231** [sw2] `sw0` (1196's start with the stairway's three fights' flags set, DICE 22222222): the west stair to 6,2; 8,2's
  locked door N PICKed, back onto 8,2 facing S and a step into the wall: the passage to 11,0 (the pre-move vector 815C); the **NE
  circular stairway**: 12,0 UP? YES, UP four times to 15,0, DOWN? YES, DOWN three times to 12,0 (DOWN at 15,1 keeps the party at
  15,1 and shows 14,2's menu, as the block says), UP? NO.
- **1232** [sd1] `sd0` (1196's start with [4CF4] bit 2 cleared, DICE 22222222): 6,3, 7,3, 7,4, 6,4: **A DARK SHAPE SCUTTLES
  THROUGH THE ARCHWAY AHEAD AND TO YOUR LEFT.** (event 18, 8809).
- Coverage left: 5.51's ALIAS / DRACANDROS lines and the HELM OF DRAGONS (fight-bound), 4.37's fights (Combat's), 3.21's two fight
  texts.

## Chat 242: checks 1203-1224 (Curse: the war-blasted sections ECL3.21, the ruins ECL6.69, leaving Hap ECL5.48, Dagger Falls' shop ECL4.37, the Wizard's Tower ECL5.51); 22 MATCH, sealed; no difference, no code change

Lab `data/c242/`. Each probed in DOSBox first; every save equal byte for byte; frames equal but the mini-map's own
layout and the overland marker's blink (1203 frames 4, 13; 1204 frame 3; 1211 frame 5).
- **The Curse list 59 (503 = list 58) in one run: 503/503, EXIT 0** (4987 s, on 65fe2665): chat 241's gate cut at 326.
- **ECL3.21's door rule, from the block:** a step at a wall of type 1, 8, 10, 12 or 15 on an event square runs the square's
  table (Voonlar, [4A08] 0: 0xA44F / 0xA48A / 0xA4C5; Phlan, 1: 0xA500 / 0xA53B / 0xA576; the square's own x, y at 0xA3D9 /
  0xA414): under 64 moves there, 100 asks ABOUT TO LEAVE, 128 and up is a FALSE DOOR (Voonlar's squares 3 (1,0) and 8 (2,5)).
  The map is GEO3 block 21 (`wa321.txt`); `bfs321.py` (bfs69.py's model) matched the original key for key.
- **1203** [lv1] `city5`: Voonlar's start 8,12, turned W: **YOU ARE ABOUT TO LEAVE. DO YOU WANT TO? NO**; again **YES**: the
  overland. **1204** [lv2] `city6`: Phlan's start 4,13, turned E: ABOUT TO LEAVE, **YES**.
- **1205** [lv3] `city5`: 22 steps through the doors to 1,0 N: **YOU HAVE FOUND A FALSE DOOR**.
- **1206** [lv4] `city5`, dice 11111111: 53 steps back and forth on row 12: **YOU FIND GRAFFITI CRUDELY SCRAWLED, 'MOGION IS
  NOT MOANDER'S CHOSEN ONE ...'** (9EAA; [4A26] 0 -> 1). ECL3.21 now 194 of 339: what is left are fights (YOU SPOT
  MONSTERS; the plant bodies, A00F; the cultists).
- **961 and 962 never reached a false door** (chat 229's note was wrong): their walks run a square off (the original stays
  on the walking screen at the grab, and so does ours; ours' coverage never ran 0x9AB4). **1207** [lv5] `city7`: by
  `bfs69.py` to 2,4 W: **YOU HAVE FOUND A FALSE DOOR** (6.69's rest are fights).
- **Leaving Hap (5.49's gate 3,0 north, YES) runs ECL5.48:** **1208** [akf1] check 763's end (Akabar joined, [4A5E] 0):
  **AKABAR FROWNS AT YOU ... HE STAMPS OFF** (NPC_REMOVE). **1209** [akt1] the same with [4A5E] and [4A60] 1 (save bytes 0x2BD,
  0x2C1), WILDERNESS: **AKABAR SPEAKS, 'YOUR HELP WAS INVALUABLE TO ME ...' HE LEAVES**. **1210** [dkd1] check 1184's end
  (a dark elf patrol beaten: drow chain mail and long swords carried): Akabar frowns, then **AFTER A SHORT TIME IN THE
  SUNLIGHT, YOUR DARK ELF WEAPONS AND ARMOR DECAY TO USELESSNESS** (items 94, 96, 97 destroyed). ECL5.48 now 65 of 77 (all its text).
- **1211** [dfd1] (4.37) `city3d` with ALWYN's sling record replaced by a Drow Long Sword's (item 97, from 1184's save):
  Dagger Falls' magic shop, EXIT, RETURN TO DAGGER FALLS: **AFTER A FEW HOURS OUT IN THE SUN, YOUR DROW ITEMS FADE TO
  USELESSNESS** (9ADF).
- **The Wizard's Tower (5.51, GEO5 block 51) is several floors on one map joined by stairs** (events 2-9: the facing at
  0x9C81, up or down at 0x9C96, the landing at 0x9C6D / 0x9C77; the stairs ask when the party bumps the wall it faces; the
  arrival square's event runs by the source stair: 2 the burly elf, 4 the toll, 6 the note, 8 the spikes). Walls: a side is
  shut when either square's wall is set and neither has a door (`bfs551.py`, `wa551.txt`; mapdump's letters mislead here).
- **1212** [tsp1] check 909's start (13,2 E): 9,5 E, THE STAIRS LEAD UP (5,4); 7,2: **TRIAL OF THE SPHERE**, YES, NESSA
  enters (8,2); CONCENTRATE seven times (THE SPHERE MOVES TOWARD NESSA.IT IS NOW ONLY 41 FEET FROM NESSA: one page; toward
  the opposing mage: two pages), **SURRENDER: SPOILS FOR THE VICTOR** (ROB 0, 40, 50), outside at 7,2.
- **1213** [tsp2] the same to the end: **THE SPHERE REACHES NESSA, WHO IS SUCKED INTO THE SPHERE AND GONE FOREVER**
  (NPC_REMOVE of a party member; the text stays over the walking menu).
- **1214, 1215** [tly1, tln1] 909's start with [4A01] 0 (byte 0x203; the Player had passed it): down at 5,4 W: the dark elf's
  toll, **WILL YOU PAY? YES**: ROB 1, 40, 125, HE TAKES SOME ITEMS (DELAY); **NO**: ANOTHER ILLUSION.
- **1216** [nt1] check 908's start (14,2 E, the first owl bears beaten): 14,1 N down to 14,6: **'AVOIDING TOWER TRAPS'**, ALWYN
  reads: THE PAPER THEN EXPLODES (each member hit; the full box's PRESS ANY KEY). A magic-user avoids it at 5 x [7CC9] %
  (0x9CA0 by class), a thief at 5%. **1220** [nt2] dice 22222222, NESSA reads: **YOU AVOID READING AN EXPLOSIVE RUNE**.
- **1217** [sp1] check 908's end (12,9 W): 9,12 W down to 0,12: **THE BOTTOM SET OF STAIRS GOES FLAT ... UPTHRUST SPIKES**
  (each 10; NESSA's line wraps). **1218** [sp2] the same with [4A03] 1 (byte 0x207): **YOU FIND THE HIDDEN BUTTON**.
- **1219** [bed2] 908's end: 10,11 N: **A VERY ELEGANT BEDROOM ... LOOT? YES**: the treasure, EXIT, STILL TREASURE LEFT: NO.
- **The tower's way out** (7,15 E, event 1, on the move handler, so it runs with Dracandros dead), from check 1137's start
  (4,13 S, [4A60] 1), SEARCH off: **THIS IS THE WAY DOWN TO THE CAVES. HOWEVER, YOU ALSO NOTE A SECRET PASSAGE ... WHICH DO YOU
  TAKE?** **1221** [wd1] STAY HERE (back to 7,14). **1222** [wd2] WILDERNESS, **DEPART** (5.48: the drow gear decays; the
  overland). **1223** [wd3] **CAVES** (5.50 at 6,15: SILK STEPS OUT ... THE BLACK EGGS? NO). **1224** [wd4] WILDERNESS,
  **VILLAGE** (Hap at 3,0). **1221's first run of the original wrote TOMAS a .FX** (36 bytes: DURGIN's four effect types 97,
  26, 47, 6 with pointer bytes) though he has none; a second run (same keys, slot F cleared by slots.py) wrote none, as ours:
  a one-off in the original's save; the check holds the second run (`old/orig1221_a` the first).
- Coverage (`pos/cov242.txt`; runcov first for 1135-1149, 1191, 1197, 1198, which had none): ECL3.21 161 -> 194 of 339,
  ECL6.69 205 -> 239 of 325, ECL5.48 34 -> 65 of 77, ECL5.51 341 -> 594 of 714, ECL4.37 342 -> 403 of 750. **Left in 5.51:** THAT ONE CANNOT ENTER / ISN'T HEALTHY ENOUGH (a dead or sleeping member), the Trial's win (the wizard's
  explosion: another seed), the fights.

## Chat 241: checks 1194-1198 (Curse: Zhentil Keep's arena tavern ECL4.35, the streets' wandering patrols ECL4.32, Dagger Falls' manor ECL4.37's west rooms, guards, gas spore, stains, arrow trap); 5 MATCH; held 1192 (the trial: C17), 1193 (withdrawn); one fix: a DAMAGE page shows the party list as the last hit left it, AC too

Lab `data/c241/`. Each probed in DOSBox first.
- **1192** (4.35; held) `ct/f250` (check 902's end in the cell, `fs/mkfs.sh` HP=250 mog_strong): the trial, GUILTY: YOUR FINE
  IS 95 PERCENT ... (ROB 1, 95, 50), the arena on QUICK (gladiators), ESCORTED BACK, the magistrate, NEW_ECL 32. **The fine
  is equal** (every member's coins; members 4 and 5 lost the same items). The arena's fight parts by **C17** (the original's
  leftover arena memory after a load in the cell, known-differences; ours' FAELAR shoots all 44 arrows), so held. Frame 1
  differs too: loading a save made in the cell runs the trial before the view is built and the original prints OYEZ over
  the load menu's leftovers; ours draws its view (display, new line in known-differences). Without the HP patch 902's end
  party (two dead, the rest 1 HP) loses the arena: THE MONSTERS REJOICE, game over.
- **1193** withdrawn: 1194's first run with the key name `Return`, which ours' replay doesn't read (it stopped at WHO
  PAYS); held with its area saying so.
- **1194** (4.35; text and input) `tv/s0` (ck26/startB with FAELAR's platinum, record 0x103, 0 and NESSA's 256): 913's route
  to the tavern, GROG paid by NESSA (the high byte borrowed, 8A82), a bet paid by FAELAR: YOU CAN'T AFFORD IT. 'ANYONE
  ELSE HAVE ANY MONEY?' YES, NESSA; MONSTERS 27 times: UNBELIEVABLE, THOSE RAGGED PRISONERS ACTUALLY WON (three times),
  WON 2 PLATINUM (an ACCUSED fight); NOTHING, NO: DEADBEATS. MATCH, frames equal but the mini-map. **Curse's WHO list
  moves with Home / End and wraps**; it starts on the walking view's member, or on the last pick after YOU CAN'T AFFORD IT.
  **BANE HAS DECREED THE PRISONERS GUILTY (A157) is unreachable:** the pick menu writes 0 or 1 over the 25 / 50 the script
  set first, so ACCUSED and PRISONERS both bet 0 (THE PRISONERS LOST), MONSTERS 75 or 51.
- **1195** (4.32; text) ck26/startB, **DICE 33333333**: the streets' wandering patrol (on-move 9D98, 10% a step on an
  ordinary square): mages ADVANCE, PARLAY SLY: ALRIGHT, GET OUT OF HERE; the locked door at 7,2 EXIT and a camp; the
  halfling SNEAK UP; soldiers PARLAY MEEK: WE'LL LET YOU GO THIS TIME; priests PARLAY NICE: MAY THE BLESSINGS OF BANE GO
  WITH YOU. MATCH, frames equal but the mini-map. REST in the streets was never interrupted (three days).
- **1196** (4.37; text) `mn/s0` (check 890's end, 5,3 W), **DICE 22222222** (11111111 meets a wanderer at 4,4), SEARCH on:
  four locked doors PICKed, the circular stairway at 0,2: UP? YES, DOWN? NO, DOWN? YES (a bump at 6,2 asks again), UP? NO;
  the sitting room's search (a treasure: EXIT, NO), the foyer, the library: EVERY BOOK YOU TOUCH CRUMBLES INTO ASHES.
  MATCH, frames equal but the mini-map and P78's SEARCH row.
- **1197** (4.37; text) `mn/s1` (check 1174's end, 5,11 N, mog_strong), DICE 22222222: LOCAL GUARDS COWER BACK: LEAVE
  (back to 5,12); 6,9's push-back once; A LARGE ROUND SHAPE: ATTACK, THE GAS SPORE EXPLODES (24 each, four members);
  THIS ROOM IS COVERED WITH DARK RED STAINS. **Differed (display; both games by the code):** the explosion's first page
  (ALWYN, GARRET, NESSA hit, PRESS ANY KEY) showed DURGIN's AC 8 in ours, 4 in the original (frame 5, then frame 6 after
  his hit: 8 in both; ALWYN's 3 -> 7 likewise: both blind, and the save roll's Blindness handler adds 4 to the shown AC).
  The original rolls each member's save, then prints his hit (the page's pause first), then redraws the list (Talonius'
  Curse EclDamage, EclInflictDamage, read only), so a page shows the list as the last hit left it; ours' page snapshot
  (chat 114: HP and status) was taken after DURGIN's save. **Fixed** (`ecl_vm.gd` `_drawn_snap`: a page keeps the list as
  the last hit's redraw left it, AC too). MATCH, frames equal but the mini-map and the gas spore picture's animation
  phase (its eyestalks; the original's a4 and a5 show the same phase, ours another).
- **1198** (4.37; text) `mn/s2` (1197's end, 10,5 E), DICE 22222222: AN ARROW TRAP GOES OFF! (12,5), YOU FEEL VERY
  STRANGE (12,6), to the foyer. MATCH.
- **The pickpocket (4.32 A35F) is unreachable in the original:** its PARTY_CHECK [6BA5] (Curse's [7CA5]) is not a field
  Curse's CHECK_PARTY answers (Talonius' Curse EclCheckParty, read only: the thief skills only as $A5..$AC), so the AND's 0
  stays and every party gets A68E (SOME ZHENTIL KEEP GUARDS COME CRASHING OUT); check 1176's party has DURGIN, a fighter/
  thief with pick pockets 77 (record 0xEA), and the original gave A68E (DOSBox). Ours writes nothing for that field too.
  Chat 239's "no thief" was the wrong reason.
- Coverage (`pos/cov241.txt`, with Combat's 1171-1174 now run): 4.32 456 -> 515 of 728, 4.35 164 -> 177 of 308 (the trial
  waits on 1192), 4.37 143 -> 342 of 750. Left: 4.32's capture and the patrols' fights (fight-bound), 4.37's NE hub and
  beholders (Combat's set pieces), the medusi, the drow items' fading (leaving with drow items), the dark shape.
- **Combat's chk_mb (lab combat143; Mogion with ALIAS dead), Combat's 14:07 request:** run on a lab copy of diffcheck
  (`data/c241/dcmb/`, the check as 9001, held there). Before: 2 differences; after 6e061f59 (Curse: a camp HASTE reaches
  dead members, `haste_reaches_dead`): ALIAS's age equal; left: his two effect-25 records (INVISIBLE in Curse, not Haste;
  219 and 231 minutes, power 255), not from a camp party cast (tried: no change), back to Combat.

## Chat 240: checks 1182, 1186-1190 (Curse: Zhentil Keep's Shrine ECL4.33: the secret door and the altar's trapped door, Olive, a patrol's PARLAY; ECL4.32's DO YOU WISH TO ENTER?; the Cave ECL4.34's pouch DROP AND LEAVE); 6 MATCH; two fixes: a script's write to the character window's spell bytes is a memorized slot (Curse's), and LOAD_CHAR's high bit lights nobody unless it dismisses

Lab `data/c240/`. Each probed in DOSBox first. **The Shrine (4.33) runs on GEO4 block 32 (Zhentil Keep's map), not 33**
(chat 239's `pos/ev/4.33.txt` is block 33's: the events are at `/tmp/wa4_32.txt`'s squares: 7,15 event 5 Dimswart's cell,
7,14 and 10,11 event 4 Olive, 4,10 event 6 the hooded woman, 4,15 and 5,15 event 7 the secret door, 2,15 event 8 the
altar's door). Starts: `hw/s0` (check 735's end, the cell 7,15 N, [4A01] 1, [4A0E] 0), `hw/s1` (5,10 W outside the
hooded woman's room, saved in the original after picking out), `hw/s2` (s1 with TOMAS's RESIST FIRE made FIND TRAPS, file
byte 0x69: no cleric had it and every slot was full), `hw/s3` (3,15 W, the secret door found), `hw/s4` (s1, [4A01] 0),
`hw/t4` (4,7 W on the streets, [4AE3] 2: both priests' fights won), `hw/s5` (s3 with [4A02] 0).
- **1182** (4.33; game state and display; Curse main path for a party with a thief) from `hw/s2`: SEARCH on, the doors
  PICKed and BASHed to 5,15: YOU FIND A SECRET DOOR TO THE WEST. (A02D), the altar 2,15: DETECT TRAP (TOMAS DETECTS A
  TRAP!), DISARM TRAP, DURGIN fails: A CLOUD OF GAS (15 each to DURGIN and TOMAS), the treasure, EXIT, NO. **Differed
  (game state):** the original's TOMAS lost a HOLD PERSON, the slot after his FIND TRAPS (SPELL 22 answers the slot n,
  A760 writes 0 at [6B20] + n; Talonius' Curse SpecialWriteZ1, read only: the window's 0x20..0x70 is memorized slot
  offset - 0x1F); ours kept every spell (Pool's window layout, record byte offset - 8). **Fixed** (rule
  `window_spell_slots`). **Differed (display):** at OPEN DOOR DISARM TRAP EXIT the original keeps GARRET lit; ours lit
  TOMAS (A786 LOAD_CHAR [6E7A] + 128; Talonius' Curse EclLoadCharacter redraws the list only on a dismissal). **Fixed**
  (rule `load_char_lights_on_dismiss`). MATCH, 13 frames equal but P78's SEARCH above the mini-map.
- **1186** (4.33; text) `hw/s4`: the doors to 7,14: OLIVE SUDDENLY APPEARS ... JOURNAL ENTRY 51, OLIVE SMILES AND
  DISAPPEARS. MATCH, frames equal.
- **1187** (4.32; text and input) `hw/t4`: W to the temple front (YOU STAND BEFORE THE DARK TEMPLE OF BANE., cleared at
  once), face S, forward: DO YOU WISH TO ENTER? NO (the step is cancelled: [6DC9] 255), again YES: the Shrine, A BLINDING
  FLASH, the priest seals the temple. [6DD5] is Curse's LEAVE_MAP (Talonius' explore.pas MoveForward). MATCH, frames equal.
  On the street the priests rush every time unless [4AE3] is 2 (both their fights won): an event on the way (B365) sets
  it 0, so `hw/t4` is patched one square short.
- **1188** (4.33; text) `hw/s0`, DICE 22222222 (the patrol's roll: only the first five steps in the Shrine roll, [4A0E]):
  out of the cell, 7,13: YOU ARE FACE TO FACE WITH THE UNWASHED MINIONS OF BANE, PARLAY NICE: SORRY TO DISTURB YOU, THE
  PRIESTS LEAVE. MATCH, frames equal but P78's SEARCH.
- **1189** (4.34; text) `ep/s2` (check 896's start with TOMAS's first HOLD PERSON made FIND TRAPS, file byte 0x68), 896's
  walk to 13,1: the elf's remains, EXAMINE, CAST FIND TRAP: TOMAS DISCOVERS A TRAP! (A0EF writes 0 at [6B00] + slot: an
  empty memorized slot here, so no spell goes in either), DROP AND LEAVE: YOU DROP THE POUCH AND LEAVE. (A2B3). MATCH,
  frames equal. Run alone on the gate's commit (not in curse_list56; nor is 1190).
- **1190** (4.33; text) `hw/s5` (s3 with [4A02] 0): E to 4,15 (no SEARCH: nothing), SEARCH on, W and back: YOU FIND A
  SECRET DOOR TO THE EAST. (A0D2). MATCH, frames equal but P78's SEARCH.
- **Seen, no check:** the hooded woman (4,10, [4A01] 1, first visit): YES fades the party to 4.34: Dexam, Fzoul turned to
  ash, the bond fades, the fight (as chk9049's frames; a fight: no end save). NO is a fight (Combat's). DURGIN's
  DISARM never succeeded (dice 11111111, 22222222; A7FE YOU SUCCEEDED, 3 ops, not seen). A load then SEARCH then a step
  onto 2,15 gave no menu once in the original; a step off and back did (not followed up).
- Coverage (`pos/cov240.txt`, Combat's 1181 and 1185 with these): 4.32 446 -> 456 of 728, 4.33 331 -> 428 of 567, 4.34
  272 -> 286 of 530.

## Chat 239: checks 1175-1180 (Curse: the Pit level 1's way out with Alias dead; Zhentil Keep ECL4.32's streets, west shops, inn, Olive twice, the legless soldier); 6 MATCH, sealed; two fixes: a shop's multiplied price wraps past 65535 with ORIGINAL'S BUGS on (C18); leaving camp clears the text box

Lab `data/c239/`. Each probed in DOSBox first; dice 11111111. Zhentil Keep's starts: `zk/s0` (check 733's ck26/startB
with [4AE5]-[4AE7] 0, as the city's edge leaves them: a fresh entry) and ck26/startB itself (the once-flags set).
- **1175** (3.17 9D92; game state; Curse main path when Alias has died): check 1167's start with ALIAS dead (status
  0x195 = 6, 0x196 = 0, HP 0x1A4 = 0) and [4A2E] 130: Alias leaves without a word, DRAGONBAIT PICKS UP THE BODY OF
  ALIAS ... HILLSFAR, NEW_ECL 81. MATCH, frames equal.
- **1176** (4.32; text; Curse main path) the streets' talk and sights, each once (events 21-38 from GEO4 block 32;
  `map432.txt`), the legless soldier LET HIM GO, the Gorge and Grog's sign, no pickpocket (no thief: A68E). MATCH, 24
  frames equal. **1180** the soldier KILL HIM (A89D). MATCH, frames equal.
- **1177** (4.32; display; Curse main path) the inn NO, the weapon shop's menu, the magic shop's BUY list. **Differed
  (display):** the magic shop (scale 0x40) lists the WAND OF MAGIC MISSILES (value 20000) at 14464; ours 80000. The
  multiply is 16-bit (Talonius' Curse shop.pas, read only; a second DOSBox run `zk/g`). **Fixed** as an original's bug
  (docs/original-bugs.md C18; `shop_screen.gd` `list_price`: wraps with ORIGINAL'S BUGS on). The charge wasn't seen: every
  member carries 16 items or is over its load and no buy went through (`zk/h`-`zk/o`, even after a drop).
- **1178** (4.32; text) Olive twice from check 735's route: NO (THE HARD WAY), then BACK AGAIN. COMING THIS TIME? NO
  (B0D3), then nothing ([4A00] 2). MATCH, frames equal.
- **1179** (4.32; display; Curse main path) the inn YES: YER ROOMS UPSTAIRS., the camp (PROGRAM 9), REST 8 hours, EXIT.
  **Differed (display):** after the camp's EXIT the original's text box is empty; ours drew YER ROOMS UPSTAIRS. again.
  Both games' CampMainMenu clear the message window at the end (Talonius' Curse and Pool camp.pas, read only). **Fixed**
  (`main.gd` `_on_camp_closed`, both games); frames equal but the campfire's animation.
- **Set aside:** 4.32 9B2D (DO YOU WISH TO ENTER?: [C04F] 5 with facing 2; stepping S into the temple's front 3,7 gave
  PRIESTS OF BANE RUSH, not the question); the pickpocket (A35F, needs a thief); ECL3.18's capture, Mogion's lines and the
  flights (all through Moander's fight: board question to Combat). Coverage (`pos/cov239.txt`): 3.17 566 -> 585 of 793,
  4.32 281 -> 446 of 728; 4.33 331/567, 4.34 272/530 not yet worked.
- **Lab:** a work dir's name must be new: `cp239.py` copies chat 223's `zk1`-`zk4`, and `ckorig.sh` adds to an existing
  `startB` and `F` (1176's and 1177's first runs carried ALIAS and DRAGONBAIT's files from chat 223's `zk1`/`zk2`;
  remade as `zk1` (moved first) and `zs2`). Curse's vertical lists move with Home / End (MenuVertical), not the arrows.

## Chat 238: checks 1150-1153, 1155-1170, 1172 (Curse: the sewers ECL2.3's last gaps; Yulash ECL3.16, the Pit ECL3.17 and 3.18, the war-blasted Phlan ECL3.21); 21 MATCH, sealed; six fixes: a PRINT that overflows the text box pages (PRESS ANY KEY TO CONTINUE); a script's approach distance is measured from its own position cells; closing the area map draws the 3D view; AREA and SEARCH keep the party list as a script left it; NPC_REMOVE lights the new current member; a NEW_ECL arrival's init keeps the list as the leaving script left it (frames)

Lab `data/c238/`. Main 231's `mog_strong` (QUICK, HP 250) where a fight comes; each probed in DOSBox first; dice
11111111 unless said. 1154 is Combat's.
- **1150 the ceiling climb** (event 18, ECL2.3 AD94, [4A27] 1) with NESSA unconscious (status 4 and `enabled` 0: the
  original's WHO list reads `enabled`): THAT ONE IS TOO UNHEALTHY, ALWYN falls, TRY AGAIN? YES (the WHO list starts on
  the last pick: End S), DURGIN retrieves the cloth. **Differed (text/input; Curse main path, the sewers; Pool too):** the
  dress text runs past the box's sixth row; the original pages it (PRESS ANY KEY TO CONTINUE, clears the box, goes on),
  ours wrote on and the page key went to the next menu. Talonius' textrend.pas DisplayMessageWindow (both games, read
  only): a wrap past row 6 with text left pages; a string that starts with the cursor already past the box overwrites
  from the top. **Fixed** (scripts/ecl_vm.gd `_print_page`); MATCH, frames equal (mini-map only).
- **1151** the hidden chambers' first visit (A40B, [4A1F] 0) and TRAIN? NO.
- **1152** made for the checkpoint's remains but ended a square short: kept as the wandering line [4A30] 0 -> 1 (AFB3,
  B022); **1153** the remains (A2A2, [4A18] 1). **Differed (display; Curse, the sewers' checkpoint, off the main path):**
  A2F1 turns the party south in the script cells, then SPRITE_START: the original measures the distance from the cells
  (eclmenu.pas: a write sets partyPos; EclSetupMonster) and draws the Fire Knife small down the corridor; ours measured
  from the facing walked in (a wall). **Fixed** (scripts/main.gd `_open_ahead`); MATCH, frames equal.
- **1155** the otyughs' fight with the bargain made ([4A0B] 1) and the piles (ABA5).
- **Yulash ECL3.16:** **1156** a rest at 2,5 (9BFA: HEY, NO SLEEPING HERE!); **1157** SNEAK PAST, the 35% pass (dice
  33333333); **1158** the rest with the commander dead (A19F: the guards attack, QUICK); **1159** the looters (A94A, dice
  44444444); **1160** marched to the commander (AEE1, a made start: [4A44] 0 at 4,5 W); **1165** north to the Pit (the
  sinkhole, the checkpoint waves you through, NEW_ECL 17, the Pit's arrival, five pages).
  **1165's frame 7 differed twice (display; Curse main path, Yulash to the Pit):** after YOU SEE BEFORE THE PIT (its
  picture), Enter, then AREA twice (Curse's walking Enter takes the lit word): the original draws the 3D view when the
  map closes, ours brought the picture back; and the original keeps FAELAR lit (the sinkhole's damage lit him), ours
  lit DURGIN. DOSBox a second time (`pv/`: Enter, AREA, AREA, grabbed between) and Talonius' Curse explore.pas
  MapMainMenu (read only): AREA toggles the map and draws the 3D view; neither AREA nor SEARCH redraws the party list.
  **Fixed** (scripts/main.gd: AREA's close drops the picture; `after_lit` kept for A and S); MATCH, frames equal.
  **1165's keys stop at 11,0** (the four Enters are AREA on Curse's walking menu; its area said it went north: corrected).
  **1172** goes on north: NEW_ECL 17, the Pit's arrival (ECL3.17's init 9939, five pages), 0,0 E. **Differed (display;
  Curse main path):** the original keeps FAELAR (lit by the sinkhole's damage) lit through the five pages and lights
  DURGIN at the walking menu; ours lit DURGIN from the first page. Talonius' Curse eclvm.pas NewEclDone (read only):
  the init and the new block's entries run under the list as it was; at the end the kept member comes back with
  DisplayParty. **Fixed** (main.gd `_init_and_arrive` carries `list_lit`; ecl_vm.gd `arrival_list`: the init's EXIT
  keeps nothing); MATCH, 12 frames equal.
- **The Pit ECL3.17 / 3.18:** **1161** the bleeding cleric (9FCA); **1162-1164** Alias and Dragonbait at 1,4 (A2DC):
  COMBAT, FLEE, PARLAY NICE (JOIN? NO); **1166** the way out before Moander (AFE1, pushed back); **1167** the way out with
  Alias (9CB7, both NPC_REMOVE, NEW_ECL 81); **1168** the tattoo (A13D, TELL TRUTH).
  **1167's frame 2 differed (display; Curse main path, the Pit's way out):** after Alias's NPC_REMOVE the original
  lights FAELAR (the member before her, now current), ours kept DURGIN. Talonius' Curse eclvm.pas EclDump (read only):
  DisplayParty after RemoveCreature. **Fixed** (scripts/ecl_vm.gd NPC_REMOVE sets `list_lit`); MATCH, frames equal.
- **Frames** (q238a-c, rerun.sh): all 21 equal but for the mini-map's own layout (the place line or SEARCH a row
  up beside it: 1168-1170) and the overland marker's blink (1167's frame 4, once in two runs). Coverage (`pos/cov238.txt`): ECL2.1 633 of 664, ECL2.3 595 of 708 (B514 left, dead),
  ECL3.16 713 of 917, ECL3.17 566 of 793, ECL3.18 500 of 845, ECL3.21 161 of 339.
- **The war-blasted Phlan ECL3.21:** **1169**, **1170** the Red Plumes' stories with [4A28] 0 and 2, LEAVE (A394).
- **No check (dead code):** ECL2.3 B514 (the alarm: nothing jumps there); ECL3.16 9EAE (the dream voice needs x 2; its
  events are at x 3 and 11); ECL3.16 A755-A7AF (RISE UP needs encounter outcome 0, which reaction 2 alone gives; the
  mounds' reactions are 0,1,1,1,0). **Set aside:** the bond of Fzoul (B553, a 10% roll; seven seeds missed); 3.18's YOU
  LIE (A274, a roll of exactly 50); the level-2 Alias meeting A560-A9B0 (no level-2 start without Alias); 3.17 AE2D
  (Dragonbait alone); 3.21's graffiti and the false-door paths; Combat's set pieces (docs/curse-fights.md).

## Chat 237: checks 1094, 1096-1134 (Curse: the opening on a real new game; Tilverton ECL2.1's streets, bar, temple and patrols; the sewers ECL2.3's exits, edges, otyughs and wandering lines); 1094 sealed, 33 MATCH held (sealed after the push); two fixes: a new game (ours ran the start square's event after the init) and the view held through a script's move (frames)

Lab `data/c237/` (`data/c236/cp237.py`). Main 231's `mog_strong` (every member QUICK, HP 250); each probed in DOSBox
first; dice 11111111 unless said. Check numbers 1095, 1097, 1100, 1104, 1108, 1112 and 1123 are Combat's.
- **1094 Curse's opening on a real new game** (DOSBox: PARTY CREATION, ADD from POOL (DURGIN), BEGIN ADVENTURING; the
  original's save as `fs/ng0`, slot G): YOU AWAKEN IN A SMALL ROOM, the marked arm, 7,13 E, camp save. **Differed (game
  state; Curse main path, the start; Pool's new game too): ours ran 7,13's event (ECL2.1 0x9B86's search entry) after the
  init, leaving 0x6E7A = 128; the original 0.** The original's GameLoop (Talonius' Pool v1.3 and Curse, read only) runs
  the block's init on a new game or a load and then the walking menu, no on-move and no square's event. **Fixed**
  (scripts/main.gd `_new_game`: `_enter_script(..., true, false)`); MATCH, sealed; Pool's new game (395) still MATCHes.
  The screens are equal but for the mini-map (QoL). 1091 (chat 236's made start) stays a made-state note.
- **The royal carriage** (event 17 at 1,1, second meeting, [4A10] 3; from 2,1 W): **1096** THERE THEY ARE!, the guards'
  fight, the red-robed men, SURRENDER? YES: jail, the thief, NEW_ECL 2: the guildmaster's CARE TO REST? YES; **1098**
  SURRENDER? NO: a second fight, REINFORCEMENTS ARE COMING., YOU MOVE AWAY.
- **A wanted party** ([4A06] 1): **1099** the street lines (B227's roll, B499 with [4A0F] 1-4 and past the ON_GOTO);
  **1101** a locked door (3,7 E): THE DOOR IS LOCKED ... ROYAL GUARDS, A PATROL, SURRENDER? NO, the fight; **1102** /
  **1103** the thief (event 16 at 7,7): ACCEPT? YES (to the guild, CARE TO REST? YES) / NO (THE THIEF SLIPS AWAY);
  **1106** a street rest: A PATROL ARRIVES, the fight, REINFORCEMENTS; **1120** 'PSST. COMMERE.' (event 19).
- **Rests and street lines:** **1105** a street rest (on-rest 9AEF, the area's 100%): YOUR REPOSE IS SUDDENLY
  INTERRUPTED!, ROYAL GUARDS TELL YOU TO MOVE ALONG.; **1121** / **1122** the rumors ([4A0C] 0: the woman screaming in the
  sewers, the green robes; [4A0C] 4: Gharri, the Knives getting bolder).
- **The bar** (event 8 at 6,10; from 5,10 E): **1107** [4A09] 0, LEMONADE, the special customer YES, the purple sash,
  INVESTIGATE? YES: the walk round the side, AN ORNATE KNIFE, JOURNAL ENTRY 17 (main path); **1109** the customer NO:
  the brawl, TOSSED OUTSIDE, the sash, INVESTIGATE? NO; **1110** [4A09] 2: ASK ABOUT INJURIES, DRAGON'S BREATH kept down
  (Random(100) 70), the tip; **1111** (dice 44444444: 80) the spray and the brawl; **1113** ([4A18] 4) WHISKEY and three
  BASILISKs: THE PARTY PASSES OUT, the inn; **1124** LEMONADE: 'DRINK UP GENTLEMEN.' YES; **1118** the side door (7,11).
- **From the real new game** (1094's end): **1114** the innkeeper (event 6: JOURNAL ENTRY 31) and the dreaming man (event
  20: [4A0E] 1, YOU LEAVE) (main path).
- **Tilverton's others:** **1115** the sage Filani (NO; YES, LIE; YES, EXIT); **1116** the Temple of Gond's accolyte;
  **1117** the high priest NO, then YES: REMOVE CURSE, JOURNAL ENTRY 19; **1119** the Weaponers of Cormyr NO.
- **The sewers (ECL2.3)**, from 853's / 864's / 905's starts: **1125** the north exit at 0,0 ([4A2A] 0): into the guild
  at 10,15 N; **1126** / **1127** [4A2A] 1: THE WAY IS BLOCKED ... SEALED BY ORDER OF HIS MAJESTY ... EXIT TO THE
  WILDERNESS? NO (10,14 N) / YES (the edge of Tilverton, ECL1.80); **1128** / **1129** the north edge's wraps (11,0 to
  5,15; 9,0 to 2,15); **1130** the otyughs with the bargain made and no food ([4A0B] 1): RETREAT; **1131** after the
  trade ([4A0B] 3): PASS THROUGH FREELY; **1132** / **1133** the wandering lines (SEARCH on, AFB3's Random(101) under 30,
  ON_GOTO [4A30]) from [4A30] 1 (JOURNAL ENTRY 41's paper, the green robe, large feet, two red-robed assassins) and 5
  (the remains with the sigils, the rats, the troll pieces: BURN); **1134** [4A30] 7, WATCH THE PIECES: THREE TROLLS, the
  fight (406 XP each), treasure left. Its first run differed in the clock only (ours 20:00, the original 01:49): the
  step list's N after the treasure's EXIT hit ours' lab-only day/night key on the walking menu (the original ignores it):
  re-keyed without it, MATCH. A step list's N must answer a prompt, never land on the walking menu.
- No other difference. The original's vertical script menus move by Home/End only (known differences): the
  bar checks use End.
- **Frames** (queues `q237a`-`q237e`, scr.sh; scrxl.sh for the fights): every frame equal but the mini-map and SEARCH a
  row up (QoL layout; 1105, 1106, 1114, 1125-1129 all equal), except 1130 / 1131's first (the otyugh's animated picture
  caught at another frame: timing) and **1102's frame 2: differed (display; Curse, the wanted party's thief, off the
  main path):** ECL2.1 draws the view (PICTURE 255 at 0xB09C, after the thief's picture), then moves the party (C04B-C04D
  to 8,0) and prints THE MAN LEADS YOU THROUGH HIDDEN PASSAGES ...: the original keeps the street (7,7 E, with its sky:
  the same view as 1103's NO branch, frame 2), ours drew the new square. **Fixed** (scripts/ecl_vm.gd `_note_redraw`: a
  script's move after its redraw cancels the redraw's claim, so main's `_stale_view` keeps the old square; scripts/main.gd:
  that square keeps its own sky): all three frames equal but the mini-map.

## Chat 236: checks 1083-1091 (Curse: Tilverton's Thieves' Guild ECL2.2, the guildmaster and the wandering fights; Curse's opening); 8 MATCH and sealed, 1091 held; a LOAD_CHAR fix (the guild's thieves never joined the party in ours)

Lab `data/c236/` (`data/c235/cp236.py`). Main 231's `mog_strong` (every member QUICK, HP 250), each probed in DOSBox first.
- **1083 [graid] the guildmaster's raid** (the Player's p92h1_g1_fixed by `fs/mkfs.sh`, its own place 9,3 facing S; dice
  11111111): Left, Up into 10,3 (event 1): his talk (four pages), the side door, 2 Fire Knives and 15 thieves; the script
  (0x9D6B-0x9DB8) walks LOAD_CHAR up from figure 10 while [6C00] reads non-zero, setting 0x6C0C = 0x80 and 0x6BB8 = 178:
  four of the thieves fight for the party, run by the computer (the original asks nothing for them: the MOVE/ATTACK line
  is only shown as each moves; the party's QUICK members play themselves). CONTINUE BATTLE NO, 1179 XP each, treasure
  left, THE GUILDMASTER GASPS ... JOURNAL ENTRY 4; then 10,3's wandering roll: A PARTY OF FIRE KNIVES SPOTS YOU, the fight
  (730 XP each). **Differed (game state; Curse main path): ours read 0 at 0x100 for a selected creature, so the loop
  stopped at once and no thief joined:** the original's Fire Knives pick a target by Random(10) (six members, four
  thieves), ours Random(6), from draw 124 (traces `fs/tr/raid_{orig.txt,ours.log}`); ours' fight ran 13 rounds to the
  original's 10, and its step roll then brought no fight. **Fixed** (scripts/ecl_vm.gd, `_char_get` 0x100: a loaded
  creature reads 1; both games' window read gives 1 for an enabled figure, Talonius' Pool v1.3 and Curse read only):
  all 5846 draws to CONTINUE BATTLE equal (`raid_ours2.log`), MATCH.
- **The guild's wandering fights** (ECL2.2 0xA01E: a Random(101) per step, 10 or 30 with SEARCH; then a Random(100):
  under 50 the next staged happening ([4A2C]), else ((d - 49) / 10) into a five-way ON_GOTO; 99 gives 5, past its end:
  falls through to its first, A080). From `fs/gst1` (chat 235's: [4A2C] 1, 8,9 facing E), SEARCH on, one step (two for
  1084); each seed found by its first two draws (Turbo Pascal's generator in Python): **1084** [gwas] 11111111, step 2: ASSASSINS LEAP
  ON YOU. (5 Fire Knives, 2 mages); **1085** [gwdog] 10101010: YOU HEAR HOWLING FROM AHEAD. (the Fire Knives' dogs);
  **1086** [gwmon] 1A1A1A1A: A STONE SHATTERS ... MONKEYS AND FIRE KNIVES ATTACK.; **1087** [gwmen] 77777777: YOU ARE
  ATTACKED BY A MENAGERIE.; **1088** [gw99] 13131313 (d 99, the ON_GOTO's fall-through): A PARTY OF FIRE KNIVES SPOTS
  YOU. Each won, N, Enter, E, N, SEARCH off. All MATCH at once.
- **The guildmaster's opening** (`fs/gm0`: graid's start with [4A17] 0, [4A29] 1, placed at 10,3 facing W; event 1 is
  his square, 9,3; 1083's talk came from the step handler, which runs the raid on any step once [4A17] is 1): **1089**
  [gmyes] Up: BEFORE YOU STANDS A BURLY MAN ... CARE TO REST? YES: THE PARTY MAKES CAMP... (PROGRAM 9, [4A17] 1), EXIT;
  **1090** [gmno] NO: the talk, the raid with the four thieves, his death and journal entry 4, the party left on 9,3.
  Both MATCH.
- **Held: 1091** [op1] Curse's opening from a made start (check 750's with [49F2] 0, so ECL2.1's init runs YOU AWAKEN IN
  A SMALL ROOM ..., the marked arm): DIFFERS: the original keeps the init's placement (7,13 E) and leaves [49F2] 1, ours
  keeps the saved square (1,7 W) and [49F2] 0 (Pool's load rule, chat 61); the two members' cached movement is the decided
  Curse load rule (main chat 187); the original's extra CHRDATF5 is likely a leftover in its game folder. A real save always
  holds its own block: only a new game's start reaches this. Not fixed; known-differences; the real new game's opening to
  compare next.
- **Frames** (`scrxl.sh`: scr.sh's 400 s run out in these fights): 1084-1088 every frame equal but the first (SEARCH a row
  up: the mini-map's QoL layout) and the one grabbed as the fight opens (timing); 1083 frames 1-10 of 14 mini-map only
  (the long window ends in the second fight); 1089 the camp fire; 1090 frames 1-5 mini-map only.
- **Also:** 1049 (chat 234's) made reliable at the Lead's 11:36 note (250 more ours waits in the fight: it ran out of
  keys in two of four runs); 3 of 3 MATCH, resealed.

## Chat 235: checks 1051, 1053-1062, 1064-1082 (Curse: Tilverton's hideout ECL2.4 and Thieves' Guild ECL2.2); 27 MATCH and sealed; a field-decoration difference held for Combat (1051, 1060, 1077)

Lab `data/c235/` (`data/c234/cp235.py`). Main 231's `mog_strong` (every member QUICK, HP 250; dice 11111111 unless named),
starts from the Player's saves (p94j2_j1_door; p94a2_a2_inside and p92a5_g2_knives placed by `fs/place.sh` one step from
an event square: SAVGAM 0x3201-0x3203 = x, y, facing), each probed in DOSBox first. **Read:** ECL2.4's events by the
map's INFO (GEO2 block 4): 1 / 2 the checkpoints' remains (8,0 / 11,0), 4 the checkpoint (4,12), 6 its sighting (6,12),
7 room 15, the leader (3,13), 8 the armoury (6,13 / 6,15), 9-20 the secret doors into the hidden passage (21), 22 the
hospital, 23 the storeroom (SEARCH: the tables), 24 the torture room, 25 the blades, 26 the frozen Fire Knives, 27 the office
(SEARCH: the desk), 28 the smoky hallway, 29 the bedroom, 30 the library, 31 the lab, 32 the bodies; 0: a d100 per step
(10, 30 with SEARCH) for the next of [4A35]'s happenings (0-based after the ADD: quiet, quiet, patrol, Kybor's voice,
patrol, the stuffed Azoun, patrol, the angry voice, patrol, the fop). ECL2.2 (GEO2 block 1, the guild x 8-15): 1 the
guildmaster (9,3), 2 the treasure room, 3 the green marks (10,15), 4 the kennels (12,7), 5 the cages (15,7), 6 the guest
book (11,2-3), 7 the halfling (11,7); 0: a d100 (10 / 30), then d99 < 50 the next of [4A2C]'s stages (the running
thieves, the clang, the bodies, the wounded dogs, the woman in green), else a fight.
- **ECL2.4 (hideout), all MATCH:** 1053 [fhosp] the hospital (journal 27), the storeroom, SEARCH and the tables; 1054
  [feast] the hallway, the bedroom, the library (journal 29); 1055 [fblade] ENTER THE BLADES (the damage), the frozen room
  INTERROGATE (journal 26); 1056 [fblade2] WAIT, KILL; 1057 [foff] SEARCH, the office, the desk (journal 9, the treasure);
  1058 [flab]; 1059 [fbody]; 1061 [ftor] the torture room ATTACK (six Fire Knives, the man freed); 1062 [ftor2] LEAVE;
  1064 [farm] the sighting, the armoury's box YES; 1065 [fsec] the secret doors without SEARCH (the elves' rolls) and
  with it, through into the passage; 1066 [fwanp] the patrol (a fight); 1067-1071 [fwan0-8] the five texts.
- **ECL2.2 (guild), all MATCH:** 1072 [gbook] the guest book; 1073 [ghalf] the halfling; 1074 [gcage] the cages; 1075
  [gmark] the green marks; 1076 [gtres] the treasure room (placed inside: the door is KNOCK's); 1078 [gst0r] the running
  thieves, REMAIN CALM; 1079-1082 [gst1-4] the clang, the bodies, the wounded dogs, the woman in green (dice 33333333).
- **Held for Combat (game state, main path; Requests 09:08): the dungeon field's decoration d10s.** 1051 [fldr] room 15
  (the leader, Fire Knives and a mage; Tilverton's ending, journals 54 and 53, the dream, the edge): ours draws 60, the
  original 54 (draws 1-62 equal; ours' last square 3,15 is the likely extra). 1060 [fcp] the checkpoint (SURRENDER? NO):
  the original 37, ours 36. 1077 [gkenn] the kennels: the original 41, ours 36. In both the original's extra draw is a
  second chair roll after a table on a square's last spot. Ours on QUICK needs ~70 more waits than the original's 100 s
  for 1051's 24 figures (`u!wait`).
- **Frames:** every difference is the mini-map's layout (SEARCH a row up, P78; a two-digit place line's time a row up,
  main chat 118). **Not checked:** the guildmaster's raid (the guild thieves join as allies under manual control:
  MOVE/ATTACK prompts, a key per ally turn); the guild's random fights; the running thieves' FLEE (a stray Enter after it
  left no original save); the alarm (2.4 AFD2). Coverage `pos/cov235.txt`: ECL2.2 42 -> 130 of 374, ECL2.4 65 -> 334
  of 487.

## Chat 234: checks 1042-1050 (Curse's overland: the last fights on QUICK); 7 MATCH and sealed; a target-pick difference held for Combat

Lab `data/c234/` (`data/c233/cp234.py`). Method as chat 233 (`fs/mkfs.sh`, main 231's `mog_strong`, every member QUICK,
HP 250; dice 11111111), each probed in DOSBox first (`pl.py do` with grabs: treasure left or not). **Read (ECL1.80 /
1.81):** the event table 1.80 9CAA / 1.81 9D09 by [4C9D] = 4 x city + line (1.80's cities: 0 Tilverton, 1 Shadowdale,
2 Ashabenford, 3 Dagger Falls, 4 the Standing Stones, 8 Essembra, 9 Hap; 1.81's: 5 Voonlar, 6 Phlan, 7 Teshwave,
10 Yulash, 11 Hillsfar, 12 Zhentil Keep). 1.80's value 2 (the black dragons with [4CA2] 0, else the skeletal shape with
[4C62] 0 and [4C60] 1) is Essembra <-> Hap (32, 36); value 11 (the fire knives as a patrol, TRAIL / the first word,
[4C8E] <= 1) is Ashabenford <-> the Standing Stones (10, 16) and Hillsfar -> the Standing Stones (45: 1.81 hands it to
1.80); 1.81's value 11 (as fighters) is the Standing Stones -> Hillsfar (18: 1.80 hands it to 1.81); 1.81's 6 / 7 (a
river trip BY BOAT) is Teshwave <-> Zhentil Keep (31, 48). End in a journey list moves one line. A start with [4CA3] 6
meets the bridge's old man first (set 0).
- **1043 [ffkp]** Ashabenford -> the Standing Stones, TRAIL, [4A8E] 0: the fire knives as a patrol, treasure NO,
  YOU ARE AT THE STANDING STONES. MATCH. **1044 [ffkf]** the Standing Stones (993's end) -> Hillsfar, TRAIL: as
  fighters. MATCH. **1045 [fspl]** Hillsfar with [4A5A] 0: BAR, RELAX: the Red Plumes spill the drinks, NO, the fight,
  the bar again, EXIT, LEAVE. MATCH. **1046 [frpi]** Teshwave -> Zhentil Keep BY BOAT: DOWNSTREAM, the river pirates,
  THE CAPTAIN IS IMPRESSED. MATCH. **1048 [frpup]** Zhentil Keep -> Teshwave: UPSTREAM. MATCH (frame 7: the marker's
  blink). **1049 [fresc]** the path, ATTACK: the bugbears and worgs to the troopers' rescue (24), BEREFT. **1050
  [fmdf]** the path, MARCH ON DAGGER FALLS: the leaders' quarrel, the fight, BEREFT. Both MATCH on Combat 137's
  placement fix (d78ebb9b; before it ours never left the fight in the keys' time).
- **Difference (game state; Curse main path, the road to Hap; held checks 1042, 1047; to Combat):** at one turn of a
  dragon the original picks a target twice in a row (OVR 0x172A8), ours once: **1042 [fdrg]** Essembra -> Hap, TRAIL,
  [4AA2] 0: the three black dragons, draw 2776 (the original Random(3) = 1, Random(1) = 0, then a d20 at OVR 0x36328
  ours never draws; ours the morale step's d100); **1047 [fskel]** Hap -> Essembra, TRAIL ([4AA2] 1, [4A62] 0,
  [4AA3] 0): the skeletal shape (YOU HAVE DEPRIVED ME OF MY TUTOR; a dracolich), draw 2682 (Random(6) twice; after the
  extra draw the two run on equal). Every draw before is equal; the XP (2509 for the dragons) too. Traces
  `fs/tr/{drg,skel}_{orig.txt,ours.log}`.
- **Coverage** (`pos/cov234.txt`; `/tmp/pos220/proj` brought up to main with Combat 137's fixes): ECL1.80 701 of 803
  instructions run, ECL1.81 679 of 731. **Left: dead code only** (1.80 A819 BY BOAT / EXIT, 1.81 A4BF WILDERNESS /
  EXIT): every text of the overland's two blocks has run in a check (1042 and 1047 still held).

## Chat 233: checks 1028, 1030-1032, 1034-1041 (Curse's overland fights on QUICK); 9 MATCH and sealed; a monster-count difference held for Combat

Lab `data/c233/` (`data/c232/cp233.py`). **Method:** `fs/mkfs.sh` makes each start from the check's save with main 231's
`mog_strong` party, every member's QUICK byte (+0x198) set so the fight runs itself in both games (MAGIC off), and
`HP=250` where the plain party lost (the ettins wiped it on 11111111). Dice 11111111. `steps.py`'s `w!N` gives the
original N seconds and ours 2N half-second waits for the fight. **Read (ECL1.80 / 1.81):** 1.80's Shadow Gap is
[4C9D] 0, 2, 4 (Tilverton <-> Shadowdale, Tilverton -> Dagger Falls); Tilver's gap 1, 8; the ettins 6, 12; the
lizardmen 5, 9 with the second travel word. 1.81's robes ATTACK (99A7) has no GOTO after its COMBAT: TALK's line
follows the fight. Phlan's boat (975A): [4C8A] 0 is the buccaneers' fight (the first trip), 1 the pirates who flee.
- **1030 [farm]** 1.81's army with [4A5A] 1 (989's start): MEET THEM, THE FIRST OFFICER ... SLAY THEM, the fight
  (12; 6578 draws equal in the traces), EXIT, treasure left NO, THE REST OF THE ARMY ... ROUTS. MATCH.
- **1031 [fet2]** 1.80's ettins, RESCUE (p127b5_df_edge, HP 250): the fight (4989 draws equal), no treasure, THE
  FARMER'S FAMILY ... THANKS YOU. MATCH.
- **1034 [fmte]** 1.81's path, PRETEND, MARCH ON TESHWAVE: YOU SWEEP DOWN ..., the troopers (12), THE FORCES TURN OUT TO
  BE CLOSELY MATCHED. MATCH (frames by `scrl.sh`: win_curse.sh's 200 s ended ours mid-fight).
- **1035 [fpir]** 1.81's first boat trip, Phlan -> Hillsfar (991's start): the buccaneers, THE CAPTAIN IS IMPRESSED.
  MATCH. **1036 [fpat1]** Yulash -> Voonlar TRAIL with [4A5A] 1: the patrol, CONDEMNED TO DEATH, the fight. MATCH.
  **1037 [ftat]** Hillsfar -> Yulash TRAIL with [4A5A] 0 (720's start): YOUR TATOO BETRAYS YOU, the fight. MATCH.
  **1038 [frobt]** Hillsfar -> Yulash WILDERNESS: the green robed group, TALK. MATCH. **1039 [froba]** the same,
  ATTACK: the fight, then TALK's line. MATCH. **1040 [ftil]** Tilverton -> Ashabenford: TILVER'S GAP, the flying
  shapes, no treasure. MATCH.
- **Difference (game state; Curse main path; held checks 1028, 1032, 1041; to Combat):** the original fields fewer
  monsters than LOAD_MON loads in some overland fights, ours all of them, so the dice part at the first initiative
  roll past the original's last figure: **1028 [fsg]** Shadow Gap's displacer beasts 5 of 6 (draw 2909; the
  original's trace places figures 7-11 only), **1032 [fpatl]** ATTACK THE LEADERS' bugbears and worgs 17 of 20 (draw
  2660), **1041 [fliz]** the lizardmen and crocodiles 14 of 20 (draw 2712). The ettins (6), the army, the troopers and
  the buccaneers (12 each) field all in both. Talonius' Curse LOAD_MON loads every one (a 63 cap only): the drop is in
  the fight's setup. Traces `fs/tr/`. docs/known-differences.md.
- **Coverage** (`pos/cov233.txt`): ECL1.80 663 of 803 instructions run, ECL1.81 615 of 731. **Left:** 1.80's black
  dragons, the fire knives as a patrol; 1.81's spilt drinks, the bugbears' rescue (ATTACK), MARCH ON DAGGER FALLS and
  BEREFT (the path's 20, behind the count difference), the river pirates (a river trip), the fire knives as fighters.

## Chat 232: checks 1013-1026 (Curse's overland: Tilverton's gate and sewers, 1.81's inns and bars, 1.81's journey events); no difference

Lab `data/c232/` (`data/c231/cp232.py`, its replace fixed to c231 -> c232). `ecl1_81.txt` (1.81 listed), `ecltab.py`
(a block's data bytes), `rdc.py` (a save's cells). **Read (ECL1.81):** a journey's event is `[9D09][4C9D]`, with
[4C9D] = 4 x city + the list's line and [4C9E] = the travel menu's line (0 = its first word: BY BOAT, TRAIL or
WILDERNESS by the route's type `[9CD1]`). **1.80 hands three journeys to 1.81 before its own events** ([4C9D] 7, 13, 18:
Shadowdale -> Voonlar, Dagger Falls -> Teshwave, the Standing Stones -> Phlan); 1.81's init then runs the event at once
([4BF2] 80 -> [7F80] 1). **[4C5A] 1 is the Zhentarim's enemy side:** the patrol, the Red Plumes and the army let a party
with 0 pass ("NOTING THE SIGILS"), fight it with 1. Made starts by `mkst.py` (cells [4Axx] = the listing's [4Cxx]).
- **1013 (1.80; Tilverton)** [twtil]: p94k2_k1_out with [4A59] 1: ENTER CITY: GUARDS BAR YOUR WAY; SEARCH AREA: the
  sewers (NEW_ECL 3), their opening text; camp save there. MATCH.
- **1014-1018 (1.81; the towns)** [twvon twvon0 twtesh twphl twhil]: Voonlar (THE BRIDLED STORM; with [4A5A] 0 the
  sigils' best rooms), Teshwave (INN STORE BAR LEAVE; THE RUINS OF THE CRESTED WAVE; the burnt-out hulk), Phlan (THE
  RADIANT POOL; the renovated tavern: the fourth drink wakes the party in the inn, camp), Hillsfar with [4A5A] 1 (THE
  PLUMED HELM; the dockside bar): INN, camp, EXIT; four WHISKEYs (three tales, then the light purse: ROB); RELAX; LEAVE.
  Teshwave and Phlan are made from Voonlar's edge ([4A9C] 7, 6). MATCH.
- **1019, 1020 [jarmh jarmm]** Shadowdale -> Voonlar by TRAIL: the army of Voonlar, HIDE / (with [4A5A] 0) MEET THEM,
  the officers, PASS. **1021 [jpath]** Dagger Falls -> Teshwave by WILDERNESS: the heavily used path, YES, the troopers
  (JOURNAL 36), PRETEND TO BE MERCENAIES, SLIP AWAY TO WARN DAGGER FALLS: the keys to the city, back on 1.80 at Dagger
  Falls' edge. **1022 [jpat]** Yulash -> Voonlar by TRAIL: the Zhentil patrol, the sigils. **1023 [jslash]** Yulash ->
  Voonlar by WILDERNESS: the slash, YES, the pile of filth, NO. **1024 [jrp]** Hillsfar -> Yulash by TRAIL with [4A5A] 1:
  the Red Plumes' war zone. **1025 [jcoast]** Phlan -> Zhentil Keep by WILDERNESS: the abandoned outpost. **1026 [jpir]**
  Phlan -> Hillsfar BY BOAT with [4A8A] 1: the pirate craft that flees. All MATCH.
- **Not a difference: the overland marker in ours' frames.** Ours' frames missed the marker in most journey frames (1021:
  five in a row, at five 0.5 s offsets) where the original's showed it. Ours' place cell (23) and cursor cell (16, 3)
  are the original's; a lab copy logged the blink toggling, and grabs of ours' X window (`import`, every 0.1 s) show it
  blinking there. The frame tool's viewport capture (`shot=`) misses the blink, so a frame differing only in the
  marker's cell is still animation.
- **Left (fights only):** 1.80's Shadow Gap (displacer beasts, then JOURNAL 58), the ettins' RESCUE (the farmer's
  thanks), the lizardmen, the fire knives; 1.81's army with [4A5A] 1, the bugbears and worgs (and the three other
  WHAT DO YOU DO? lines), the river pirates / buccaneers (first trip), the Red Plumes spilling drinks, the robes'
  ATTACK, the Red Plume tattoo, the fire knives as fighters. Dead code as before: 1.80 A819, 1.81 A4BF.

## Chat 231: checks 993-1002, 1004-1011 (Curse's overland: the Standing Stones, the small towns' inns and bars, the journeys' own events); five overland fixes; Mogion's stronger save

Lab `data/c231/` (`data/c230/cp231.py`). **Mogion's stronger save** (the Lead's (a) with (b), for Combat and 6.64's
stairs fight): `mog/mog.py` from `strong/df_strong`, max HP by the training rule and fuller spell lists (README "Chat 231").
**Read (ECL1.80 / 1.81):** every journey runs the note (99EB: the first member whose window 0xE4 is set, RANDOM 99 <= 40,
[4A9F] <= 2), then the bridge (9A92: every 7th journey, [4AA3]), then the route's event (B5AA by 4 x city + choice).
**Dead code:** 1.80's BY BOAT / EXIT (A819) and 1.81's WILDERNESS / EXIT (A4BF): no route's travel type reaches them.
Starts by `mkst.py` (`ss/sA sB sC`, `tw/df0 df1 shd0 ess0`, `jr/jA j5a j5b jv`; `jr/jn`: GARRET's record 0x192 |= 1).
- **A difference (display; Curse main path), fixed: PICTURE 120 and up is the full-screen BIGPIC** (DOSBox, check 993
  frames 2, 7, 12, 17, 22: TYRANTHRAXUS, 123; Talonius' Curse EclPicture: LoadBigPic, DisplayBigPic, the text cleared;
  read only). Ours showed nothing. curse_overland.gd `is_big`, game.json `overland.big_from` 120; the QoL mini-map off
  over it. Frames before / after on :91 (`pic/run2.sh`, 12 overland checks): only the marker's blink and the camp fire.
- **A difference (input / display; Curse main path), fixed: after PROGRAM 9's camp (an edge's CAMP, a town's INN) the
  original's loop runs the block's entries again** (DOSBox at Dagger Falls' edge; check 996 frame 4; GameLoop): the
  edge's or town's menu comes back. Ours left the walking menu up. Between the two entries the loop writes the square to
  0x49F0/1 (checks 1000, 1001: the Player's starts held 4 / 2, the original's save 3).
- **The quick save at Curse's overland menus (QoL, made to fit the above):** F2 / F3 work there; the save keeps the
  memory the camp's pass started from, as the original's camp save (its CAMP answer in [6E79], 1.80's PATROL FOREST
  flag 0x4A13 still set); the load runs the init back to the menu. Without it 993 and the town checks differed in those
  two cells.
- **A difference (game state; new area, Hillsfar imports), fixed: the character window's 0xE4** (SpecialReadZ1:
  scriptFlags bit 0, record 0x192, set only by a flagged Hillsfar import). Ours read 0: the note pinned to a chest never
  came. Check 1011.
- **A difference (input; Curse main path), decided before: the code wheel at the bridge** (9B6F, 0x3C: Curse's
  EclProtection, not Pool's rune text). The original asks it (Align the espruar and dethek runes ...); ours asks nothing,
  as for Pool's wheel (curse-changes.md, The code wheel), and draws its four dice (rule `protection_wheel`). Check 1004's
  keys give the answer to the original only (`steps.py`'s `o!` tokens).
- **993-995 (Curse 1.80; Standing Stones)** [ssA ssB ssC]: chk720's start (Hillsfar's edge) with the masters' flags made:
  TRAIL; the grey-robed man; all three: TYRANTHRAXUS's reveal, JOURNEY ON with MYTH DRANNOR (A6DD); [4A59] 0: ATTACK, SEEK
  RED; [4A5A] 0: THANK HIM, SEEK BLACK. MATCH.
- **996-1002 (Curse 1.80; the small towns)** [twdf twdf0 twdf1 twshd twash twess twess0]: Dagger Falls (THE KEEN BLADE;
  the barn while [4A5A] is 0; the surly patrons; the farmer), Shadowdale (THE OLD SKULL; the grey-robed man, JOURNAL 18),
  Ashabenford (THE ASHABENFORD ARMS), Essembra (THE BRANCHING OAK; AKABAR; the tales): INN, camp, EXIT; BAR, drinks to
  AFTER DRINKING THE NIGHT AWAY, RELAX's tales; LEAVE. MATCH after the fixes.
- **1004 (Curse 1.80; journeys)** [jbr]: the bridge's old man (QUEST, FRUIT, the wheel, YOU MAY PASS), TYRANTHRAXUS, then
  MYTH DRANNOR by WILDERNESS: the young woman with the purple sash (NACACIA), Myth Drannor's edge. MATCH.
- **1005 [jett]** Dagger Falls to Shadowdale: the ettins, LEAVE. **1006, 1007 [jcena jcenr]** the Standing Stones to
  Essembra: the centaurs, ACCEPT (JOURNAL 45) / REFUSE. **1008, 1009 [jliv1 jliv0]** Shadowdale to Ashabenford with
  [4A9A] 1: the livery of Myth Drannor, the camp's invitation (JOURNAL 55) / THEY MELT INTO THE UNDERBRUSH. **1010
  [jvoon]** Voonlar to Shadowdale by TRAIL with [4A84] 2: the stragglers. **1011 [jnote]** p127b5 with GARRET flagged,
  dice 22222222: the note pinned to GARRET's chest, then the ettins. MATCH.
- Not covered yet: Tilverton's ENTER (GUARDS BAR YOUR WAY) and SEARCH AREA (the sewers), the journeys' fights, the
  Fire Knives.

## Chat 230: checks 973, 975-977, 979, 980, 982-992 (Curse: the coverage sweep's gaps, the Pit's cache, Silk's pay, the overland's JOURNEY ON lists); Curse's walking Enter (fixed)

Lab `data/c230/` (`data/c229/cp230.py`). **The coverage sweep (the Lead's (a)):** every Curse check (curse_list41, 267) played
through ours twice: with the square log (`pos/run230.sh`, `pos/gaps230b.py`: chat 223's ON_GOTO reading plus each check's
start square, SAVGAM 0x3201) and with ours' own script coverage (`--coverage=`, `pos/runcov230.sh`, one file per check;
`pos/covrep230.py [block...]`: per block the PRINT / MENU lines no check ran, in runs; offsets + 0x9900). `classify230.py`
follows each square gap's target and marks a reachable COMBAT. **Read:** every ON_GOTO gap was a fight (Yulash's
marauders and looters, the Pit's bands and Mogion, 4.33's priests, 4.34's placed fights, 5.50's drow, 6.64's thri-kreen
and spiders, 6.67's minions), a script move covered before (Silk's 15,8, the hooded woman's YES, the sinkholes 30 and 31),
or one of the six taken below. 4.34's placed fights (events 1-14) set a [4A05] bit and fight; a second visit does
nothing. **ECL1.82 is the title's attract demo** (the bonds' story, a demo fight, PROGRAM 3): no check, not the game's path.
- **A difference (input; Curse main path), fixed: Curse's walking menu takes Enter as its lit word** (DOSBox twice, from
  the Player's p103d4_ready): after a load AREA is lit (Enter opens the area map, Enter again closes it); after S the lit
  word is SEARCH and each Enter toggles it (S Enter S ends with SEARCH on; the step then costs 10 minutes, not 1). Space
  does nothing. Ours took Pool's rule (chat 122: Enter does nothing there). main.gd, game.json
  `menus.walk_enter_takes_lit` (Curse); a16e846c. Curse list 269/269, fast 67/67.
- **973 (Curse 3:18; game state; main path)** [cache]: p103d4_ready (the altar, 12,3 N), SEARCH on, 12,2-12,0: **YOU HAVE
  FOUND A CACHE OF JEWELS AND GEMS!** (event 16, [6DCA] 1), the treasure (2475 experience each), EXIT, NO; **YOU HAVE ALSO
  FOUND A MAP OF THE TEMPLE ... JOURNAL ENTRY 20**; away and back: nothing. MATCH after the fix (before it ours' S Enter S
  ended with SEARCH off and no cache).
- **975, 976 (Curse 5:50; game state; main path)** [silky, silkn]: made start `silk/s` (p96k1_k_lair_door, 7,11 W, with
  [4A59], [4A60], [4A65] 1: Dracandros beaten, the egg taken, as the Player's p100t4h): 7,12 (Crimdrac's lair does nothing
  once [4A60] is set), 6,15: **SILK STEPS OUT ... I WILL PAY YOU WELL FOR THE BLACK EGGS ... ARE YOU?** YES: the
  treasure, EXIT, NO, then THEN TAKE CARE, ALWYN ...; NO: the farewell only. Both clear [4A64] and [4A65]; back on 6,15:
  nothing. MATCH.
- **977 (Curse 6:64)** [e664]: 915's end (13,5 S): over 13,4 (event 6: the box cleared, the view again) to 13,2 and back.
  MATCH.
- **979 (Curse 4:34)** [melee]: made start `melee/s` (ep/s with [4A08] 7): the door at 9,7 PICKed, the melee room (17, 18):
  8,7 rolls nothing (35% a fight while [4A08] is under 8), then 7,7-5,7: nothing (the counter at 8). MATCH. (With
  [4A08] 4, four rolls: dice 11111111-88888888 all met a fight.)
- **980 (Curse 3:16)** [sink29]: p101j_i_wands (11,7 E), by column 10 to 8,2: **DURGIN NOTICES A POSSIBLE SINKHOLE ...**
  (29, [4A37]); then Enter twice at the walking menu: the area map opens and closes. MATCH.
- **982-992 (Curse 1:80 / 1:81; the overland; the Lead's (b))** [jasha, jdf, jess, jhap, jyul, jzk, jmd, jsd, jtw, jph,
  jtil]: from each city's edge ([4A9B]: 0 Tilverton, 1 Shadowdale, 2 Ashabenford, 3 Dagger Falls, 6 Phlan, 7 Teshwave,
  8 Essembra, 9 Hap, 10 Yulash, 12 Zhentil Keep, 13 Myth Drannor; `stj.sh`), JOURNEY ON's list (FROM HERE YOU MAY
  JOURNEY TO), each destination's HOW WILL YOU GET TO ...? (TRAIL / WILDERNESS / BY BOAT, EXIT), back to the edge; camp
  save on the map. The list opens on its first line each time. All MATCH; frames differ only in the marker's blink.
- **Left (overland):** the Standing Stone's list with Myth Drannor (1.80 A6DD), BY BOAT / EXIT (A819) and 1.81's
  WILDERNESS / EXIT (A4BF); the smaller towns' INN STORE BAR LEAVE (1.80 9F19, 1.81 9CD3) and 1.80's tavern (A486,
  A4F0); 1.81's three-word edge menu (9AE2); the journeys' own events (1.80: Shadow Gap's inn, the Voonlar stragglers,
  the Fire Knives, the centaurs, the note pinned to a chest, the bridge's old man; 1.81: the Voonlar army, the robes,
  the slash near Yulash; the grey-robed man's last meetings). `pos/covrep230.py 1.80 1.81` lists them.

## Chat 229: checks 961-971 (Curse 6:69, the wilderness' ruins: the false doors, the conditional pairs both ways in cities 7 and 11, SEARCH's PATH OUT NO and YES, the note, the priest's LEAVE, the marked stone's treasure, the pinnace; Curse 6:67's step lines: the helm, the bonds, the confused band)

Lab `data/c229/` (`data/c228/cp229.py`). **No difference found** (no code change): every save equal the original's
byte for byte; every frame equal but the mini-map, the overland marker's blink (965) and, with SEARCH on, the place
line's SEARCH one row up (Jeremy's P78 with the mini-map up: QoL, not a difference). **6.69's rule, from DOSBox:** a
step from an event square at a wall of type 1, 3, 10, 13 or 15 (the wall ahead, `cgeo.sh walls`/`wallsall`, not
mapdump's letters) runs the square's table (city 7: 0xA2A3 / 0xA2E3 / 0xA323; city 11: 0xA363 / 0xA3A3 / 0xA3E3):
a value under 64 moves the party there (0xA223 / 0xA263), counted as a step by facing; 100 asks ABOUT TO LEAVE; 128
and up is a FALSE DOOR (the party stays). [4A03] / [4A04] (the walk's counter) move with every step: north -1 / south
+1 on [4A03], east +1 / west -1 on [4A04]; a conditional pair takes its first square only when [4A03] equals the third
table's value. `bfs69.py` (`bfs69c.py` with CITY=11) models it; it matched every walk. The deep pairs ([4A07], 0xA471)
are in no table of either city: dead code. The step's roll: 10% (5% on squares of 64 and up), three times that with
SEARCH on; half of the rolls are the search events while [4A06] is 8 or less (every save here: 8; after one band
nothing more rolls), the other half a band; with SEARCH on and no roll, half the steps find PATH OUT. **Other dice**
(`DICE=` in mk.sh: both sides) brought the random lines chat 228 couldn't meet under 11111111.
- **961 (Curse 6:69)** [f1]: `city7`: 9,6 north -> 2,13; 2,11 north -> 5,10; 5,7 east -> 6,14; 8,14 south with
  [4A03] 3 -> 3,4; 2,4 west: **YOU HAVE FOUND A FALSE DOOR**; 3,4 north with [4A03] 4 -> 8,14; back south. MATCH.
- **962 (Curse 6:69)** [f2]: `city7`: to 5,5; 5,5 east with [4A03] 5 -> 8,5 (its other way, the false door, needs
  [4A03] not 5 at 5,5: no walk gives it, the counter follows the rows there); 12,5 north -> 8,14; **8,14 south with
  [4A03] 4 -> 12,5** (the pair's other way); 12,9 south -> 12,2; 9,2 south: **FALSE DOOR**; at 12,2 the step's roll:
  **YOU FIND A NOTE ... RIVER PIRATES' TREASURE** ([4A24] 1); 14,2 north: **FALSE DOOR**. MATCH. (The FALSE DOOR line
  shows later than the grab after the key in both games: 961's and 962's frames hold the walking screen there.)
- **963 (Curse 6:69)** [pr1]: `city7p` ([4A24] 1), dice 22222222, SEARCH on: **YOU SPOT A PRIEST ARGUING WITH SOME
  PIRATES ... ATTACK / LEAVE: LEAVE** ([4A24] back to 1); 6,8: **YOU LOCATE A PATH OUT ... NO**. MATCH.
- **964 (Curse 6:69)** [tr69]: `city7t` ([4A24] 2), dice 22222222, SEARCH on: **YOU FIND THE AREA MARKED ON THE MAP
  ...** ([4A24] 3), the treasure (3418 experience each; two MU scrolls), EXIT, THERE IS STILL TREASURE LEFT: NO; PATH
  OUT: NO. MATCH.
- **965 (Curse 6:69)** [po1]: `city7`, SEARCH on: PATH OUT at 6,8: **YES**: the overland map (YOU ARE AT THE EDGE OF
  TESHWAVE). MATCH; frames 4, 5: the marker's blink.
- **966 (Curse 6:69)** [pn1]: `city11`, dice 22222222, SEARCH on: **YOU FIND A SMALL PINNACE HIDDEN HERE ...**
  ([4A25] 1). MATCH.
- **967, 968 (Curse 6:69)** [c11a, c11b]: `city11`: city 11's conditional pair (6,5 west): with [4A03] 2 -> 15,8 (by
  14,13 -> 2,13, 2,11 -> 15,10, 15,8 -> 6,5); with [4A03] 18 -> 5,5 (by 13,15 -> 0,0, 1,2 -> 12,2, 12,4 -> 3,4). MATCH.
- **969 (Curse 6:67)** [bw1]: `ps/s`, dice 22222222: at 14,14 **THE BONDS ARE WIGGLING BENEATH THE SKIN ...** MATCH.
- **970 (Curse 6:67)** [cf1]: `ps2/s` ([4ABD] 1), dice 33333333: at 15,14 a band: **THE MONSTERS LOOK CONFUSED AND
  WANDER AWAY**. MATCH.
- **971 (Curse 6:67)** [hm1]: `ps/s`, dice 77777777: at 14,14 **THE HELM OF DRAGONS SHOWS TYRANTHRAXUS ON THE SECOND
  FLOOR, NORTHEAST CORNER**. MATCH.
- **6.66's TYPE A SINGLE WORD is dead code:** both ways into the patrol (0x9AEE, 0x9B66) pass 0x9BC4, which writes 2
  to [4A02] (the rakshasas) before 0x9C30 and 0x9CB5 test it for 0, so a patrol always has its rakshasa and PARLAY;
  chat 227's "not met under these dice" can't be met. No check.
- **Left in 6.69:** fights only: the bands (YOU SPOT MONSTERS), the priest's ATTACK and the map after it, the pirates
  (PIRATES LEAP UPON YOU, the diggers and their treasure). **Left in 6.67:** event 20 (8,0) and the fights.
  **All of Curse's ECL blocks (ECL1-6: 80-82, 1-4, 16-18, 21, 32-35, 37, 48-51, 53, 64, 66, 67, 69) are in
  curse_all_ecl.txt; 6.69 was its last**: what main covers next is on the board (Requests, to Lead).

## Chat 228: checks 949-951, 954-957, 959, 960 (Curse 6:67, the temple, non-fight: the stairs, the rest, the storeroom, the doors that resist, the bedroom's NO, the kitchen; Curse 6:69, the wilderness' ruins: ABOUT TO LEAVE, the paired doors); the lab keys off under the editor

Lab `data/c228/` (`data/c227/cp228.py`). **The lab keys (the Lead, 13:09):** ours' walking-screen test keys (N the
clock, O, B, F4, F9, F12, G, Tab, Shift+M) answered in any debug build, so a stray N moved Jeremy's clock in the
editor. Now (08726498) they answer with `--lab` or `GBR_LAB=1`, or in a debug build started from the command line
(every lab launcher and check); never in a release build and never in a game the editor runs (its debugger attached:
`EngineDebugger.is_active()`, true in a game run from the editor, false from the command line; tried both ways on
4.7.2). No launcher changed. Gate: fast 66/66, the Curse list (curse_list39) 244/244.
Made starts by `mkst.py` (README.txt in each): `ps/s` (dm2/F, 943's end in 6.67's kitchen, with [4A00] 1: after the
entrance scene, the step's rolls on), `ps2/s` (ps/s with [4ABD] 1), `ps3/s` (ps/s with [4A07] 0: come in by the
front), `city7` (city5 with [4A9B], [4A9C] 7). **6.67's map holds both floors** (the upper floor is its west and north
part: the stairs 10,7 and 2,5 join them). Before the scene ([4A00] 0) the step's event 0 rolls nothing, so the walks
there are free of bands. **No difference found:** every save equal the original's byte for byte; every frame equal but
the mini-map, the campfire (950) and the overland marker's blink (959).
- **949 (Curse 6:67)** [su1]: dm2/F, by 13,14-13,8 and 12,7 to 10,7 (event 23): **STAIRS LEAD UP HERE. DO YOU WANT
  TO GO UP? NO**; 9,7 and back: **YES**: the upper floor at 2,5 N. MATCH.
- **950 (Curse 6:67)** [rs1]: dm2/F, ENCAMP, REST, HOURS ADD, REST: **YOUR BANDS WILL NOT LET YOU REST** (on rest
  [6DD2] 1, [6DD3] 100: the original leaves camp after 5 minutes); up x=13 to the storeroom (14,4, event 17): **RATS
  SKITTER UNDER BAGS ... FOOD STOREROOM**; 13,4 and back (once only). MATCH; frames 1-3: the campfire.
- **951 (Curse 6:67)** [sd1]: 949's end (2,5 N), 2,3 north (event 25, [4A00] 0): **THIS DOOR RESISTS ALL ATTEMPTS TO
  BE OPENED**; back to 2,5 (event 24): **STAIRS LEAD DOWN HERE. DO YOU WANT TO DESCEND? NO**; 2,4 and back: **YES**
  (10,7 S). MATCH.
- **954 (Curse 6:67)** [bd1]: dm2/F, the office (12,12): THIS ROOM HAS BEEN CONVERTED TO AN OFFICE; the bedroom
  (10,12): **DO YOU WANT TO LOOT THE ROOM? NO** (737 took YES); 9,12 and 10,12 again (once only). MATCH.
- **955, 956 (Curse 6:67)** [fd1, wd1]: `ps/s`, by 13,10, 7,10 and 7,11-7,15 (the scene's squares quiet after it) to
  the front door (6,15, event 1) south; from there by 6,11, 5,11 and 5,10 to 0,10 (event 6) west: **THIS DOOR RESISTS
  ALL ATTEMPTS TO BE OPENED** both. MATCH. (Each walk stays under 16 steps on event 0: under 11111111 the first band
  rolls at the 16th, 13,8 on the x=13 corridor.)
- **957 (Curse 6:67)** [kt1]: `ps3/s`, 15,15 (event 13 quiet with [4A07] 0), the kitchen (13,14, event 12): **YOU
  HAVE COME INTO THE KITCHEN. SLAVES DIVE UNDER TABLES ...**; 14,14 and 13,14 again (once only). MATCH.
- **959 (Curse 6:69)** [lv1]: `city11` (Hillsfar's edge), SEARCH AREA: YOU HAVE FOUND AN EERIE BLOCK OF RUINS (11,14
  E); west: **YOU ARE ABOUT TO LEAVE. DO YOU WANT TO? NO**; 14,13 north -> 2,13, 2,12, 2,13 south -> 14,13 (the
  paired doors: the square's value indexes the city's table, engine 0xA363, at address - 0x9900 + 2 in the block); back to
  11,14, west, **YES**: Hillsfar's edge (NEW_ECL 81). MATCH; frame 13: the overland marker's blink.
- **960 (Curse 6:69)** [lv2]: `city7`: **YOU FOUND SOME RUINS** (6,10 E), west: ABOUT TO LEAVE, NO; north to 6,6, east
  to 9,6; 9,6 north -> 2,13, 2,12, 2,13 south -> 9,6, 9,7. MATCH.
- **Left in 6.67:** the step's random lines after the scene (THE HELM OF DRAGONS SHOWS TYRANTHRAXUS ..., 5%; THE BONDS
  ARE WIGGLING ..., 5%) and THE MONSTERS LOOK CONFUSED AND WANDER AWAY ([4ABD] 1, the 6.66 rakshasa's PARLAY, then
  half the bands): under 11111111 a band (a fight) came first in four walks (`ps/s`, `ps2/s`, after one and two
  rests); event 20 (8,0: an empty line after an arrival with [C04B] 8); the fights.
- **Left in 6.69:** the false doors (city 7: 9,2, 14,2, 2,4, and 5,5 unless [4A03] 5) and the conditional pairs (by
  [4A03], the walk's counter), SEARCH's PATH OUT (random), the notes, the priest and the pirates (ATTACK / LEAVE), the
  map and the pinnace ([4A24], [4A25]).

## Chat 227: checks 925-929, 931-936, 938-948 and frames-only 9058 (Curse 6:64: the queen's way and the tower's spirit; the shadowy figure's WAIT and FLEE; the knights' three talks; the insects' question by ADVANCE; the ruins' exits. Curse 6:66: Tirsheya, the dying man, the sewer grate, the plaza, the margoyles, the opulent room, the graveyard and the temple's prompts; the temple's entrance scene); the trial's screen listed as the original's bug C16

Lab `data/c227/` (`data/c226/cp227.py`). Made starts by `mkst.py` (README.txt in each): `qn/s` (sp1/F, 916's end,
with [4ABA] 130), `dp/s` (ar1/F, 921's end, with [4AC5] 1: the stairs' DESPOILERS fight done), `kn/s` (rq/s with
[4AB8] 2: the next random band is the knights), `kn2/s` (kn/s with [4A28] 0), `in/s` (rq/s with [4AB8] 3). Each
check's original side from a fresh load with the dice 11111111 (`ckorig.sh`), its work dir in brackets. **No
difference found:** every save equal the original's byte for byte; every frame equal but the mini-map. Check 930 is
Combat Chat 132's (taken while main's first knights run was in DOSBox: **`mk.sh auto`** now takes the next free
number after the original's run).
- **925 (Curse 6:64)** [qn1]: `qn/s`, 3,1: **THE QUEEN WILL SEE YOU, GO UPSTAIRS: THE ARMOR SEEMS TO BOW** (to 2,1 W);
  1,2 **THE COURT GIVES GREETINGS**; 1,3 **MY HEART REJOICES**, the treasure (4700 XP), four items taken (the staff
  sling left), **THERE IS STILL TREASURE LEFT? NO, ALAS, MY TIME IS SHORT**; back over 1,2 and 1,1 (once only). MATCH.
  (Overlaps 901, which came in by the crushed thri-kreen's good branch and took one ring.)
- **926 (Curse 6:64)** [dp1]: `dp/s` ([4ABA] 124), past the crumbled suits to 1,3: **THIS GLEN HAS BEEN CRUSHED BY
  YOUR KIND ... WILL YOU? YES**: the treasure (1300 XP; PLATE MAIL, BRACERS taken), out to 5,2 W ([4ADB] 1);
  **RUBBLE HAS BLOCKED THE ENTRANCE** on each turn at 5,2 (the on-move check, square byte 8), east. MATCH.
- **927 (Curse 6:64)** [dp2]: the same to 1,3, **NO: 'THEN LIE WITH US!' THE TOWER BEGINS TO COLLAPSE** (DAMAGE 192,
  8d8: 28 to four, FAELAR to 0; GARRET and TOMAS untouched), out to 5,2 W, RUBBLE. MATCH.
- **928, 929 (Curse 6:64)** [fg1, fg2]: `rq/s` to 4,8: **A FIGURE APPEARS FROM THE SHADOWS. 'HAIL BONDED ONES!'**
  WAIT: the rapid speech, JOURNAL ENTRY 56 (as 901's PARLAY); FLEE: straight back to the walk; back over 4,8 (once
  only). MATCH.
- **931-933 (Curse 6:64)** [kn1, kn2, kn3]: the third random band, **YOU SEE A GROUP OF KNIGHTS**: ADVANCE x3 (none
  at distance 0), PARLAY: with [4A28] 1 the TILVERTON line is cleared at once by **'YOUR CAUSE IS JUST ... GOOD
  LUCK!'** ([4ABC] 1); with [4A28] 0 the attitudes: **NICE** the same, **HAUGHTY 'YOU ARE OFFENSIVE. WE LEAVE YOU TO
  YOUR FATE.'** MATCH.
- **934 (Curse 6:64)** [in1]: the fourth band, **INSECTS APPEAR**, ADVANCE twice (INSECTS PREPARE, INSECTS WATCH
  YOU), PARLAY, **WHO IS YOUR MASTER? TYRANTHRAXUS** typed. MATCH. (899 the same by WAIT.)
- **935, 936 (Curse 6:64)** [ex1, ex2]: south off the map **HEADING TOWARD THE WILDERNESS. DO YOU CONTINUE? NO**;
  to 15,12, east off the map **HEADING TOWARD MORE RUINS: PATH, WOODS, TURN BACK**: TURN BACK, then PATH (6.66 at
  0,12 E, THE HELM OF DRAGONS REPORTS TYRANTHRAXUS TO THE NORTH); WOODS (6.66 at 0,6). MATCH.
- **938 (Curse 6:64)** [ex3]: south, **YES**: ECL 80, **YOU ARE AT THE EDGE OF MYTH DRANNOR: ENTER CITY**: back at
  2,15 E. MATCH. (937 is Combat Chat 132's.)
- **939-941 (Curse 6:66)** [ts1, ts2, ts3]: `t0` (728's start, 0,12 E), Tirsheya (1,12): **WAIT, his tale (JOURNAL
  ENTRY 5), YES: 'THEN COME WITH ME'** (the walk to 3,14 S), **THE ENTRANCE IS GUARDED. DO YOU ATTACK? NO: THE GUARDS
  NOTICE YOU. DO YOU RUN? YES** (back to 0,12); **ATTACK: TIRSHEYA ... SPRINTS AWAY**; **FLEE**; each with 1,12 again
  (once only). MATCH. Frames: the rakshasa's pipe smoke at another phase (animation); 939's frame 3 caught the
  original mid-print (the walk ends 1.0 s after YES: `ts1/tm/`; settled, equal but the mini-map).
- **942 (Curse 6:66)** [dm1]: `r6/s` (t0 with [4AB9] 10: the patrols done, [4AD0] 1), the dying man (3,7): **RESCUE?
  NO, ATTACK? NO: THE HOUNDS LEAVE THE REMAINS**; 3,6 **NOTHING OF VALUE** (Left and Up swallowed by its PRESS); 3,5
  (once only); the sewer grate (5,6): **A LONE MARGOYLE ... LET IT? YES: IT RUNS DOWN THROUGH THE SEWER; ENTER? NO**;
  round and back, **ENTER? YES: THE DREAM-LIKE VOICE ... STILL CONTINUE? NO** (back to 5,7). MATCH.
- **943 (Curse 6:66)** [dm2]: `r6b/s` (r6/s with [4AD3], [4AD4] 1), the grate: **LET IT? NO: YOU SLAUGHTER IT; ENTER?
  YES; CONTINUE? YES**: ECL 67 at 15,15 W, **THE SEWER ENDS IN A DARKENED KITCHEN ... THE SEWER HAS COLLAPSED**. MATCH.
  The margoyle's arm at another pose in 942's frame 8 and 943's frame 1: the original animates it (six grabs 0.4 s
  apart, two poses: `dm2/anim/`).
- **944 (Curse 6:66)** [pz1]: `r6b/s`, the plaza (9,10): **A SMALL CHILD OR HOBBIT ... RESCUE? NO: THE HOUND
  EMERGES ... TROTS OFF**; the brush (11,11) **A FEW BLOODSTAINS**; 12,9 (once only); the margoyles (11,2): **ATTACK?
  NO** (back to 12,2); again **YES: YOU SWIFTLY KILL THEM ... THE DOORWAY COLLAPSES** (DAMAGE 192, 3d10: 19 to DURGIN
  and FAELAR), **A RAKSHASA ... PLAY DEAD? NO: HE TURNS ON HIS HEEL**; 9,2 (once only). MATCH; frames: the pipe smoke.
- **945 (Curse 6:66)** [gy1]: `r6b/s`, west off the map at 0,12: **YOU ARE HEADING INTO THE GRAVEYARD. CONTINUE? NO**:
  6.66's B0AD puts the party at [49F0], [49F1], which still hold the save's 14,13: **the original goes to 14,13 W**,
  and so does ours. MATCH.
- **946 (Curse 6:66)** [op1]: `r6b/s`, the opulent room (1,4): **SEVERAL MALE RAKSHASAS GAMBLING ... DO YOU FLEE?
  YES** (back to 2,4); 1,4 and 1,3 (once only); north off the map at 2,0: **YOU ARE HEADING TOWARD A LARGE RUINED
  TEMPLE. CONTINUE? NO** (back to 1,0); again, **YES: THE DREAM-LIKE VOICE ... STILL CONTINUE? NO**. MATCH.
- **Frames only `chk9058` (Curse 6:66 -> 6:67; main path)** [tp1, `tp.sh`]: `r6b/s` to 2,0, the temple's prompts
  (NO, then YES and the voice's NO), then YES, YES: **AS YOU ENTER, YOU HEAR A VOICE. 'FINALLY YOU HAVE COME ...'**,
  the bonds' walk, **TYRANTHRAXUS MAKES A SPEECH (JOURNAL ENTRY 48)**, the artifacts into the pool, Nameless'
  unmasking, the parchment's phrase, to **MINIONS OF TYRANTHRAXUS RUSH TO ATTACK YOU** (a fight: no end save). 20
  frames (3 s after each key in the scene): equal but the mini-map and the pictures' animation (Tyranthraxus'
  lightning, the pool's swirl and candles: each seen in both phases on both sides). The first run (`old_tp1_a`) had
  a step too few, so Y and N fell on the walking menu: **ours' N there is a lab key** (day / night, `LAB_KEYS`:
  debug builds and lab runs only) and set the clock to 08:00; the original ignores N. Not a game difference; a check
  whose keys press N at the walking menu would show it.
- **947, 948 (Curse 6:66)** [pt1, pt2]: `pt/s` (t0 with [4AD0] 1; the patrols on), the plaza (RESCUE? NO), back and
  forth on 8,10-9,10, SEARCH on: **A PATROL CONFRONTS YOU** (8,10; a rakshasa with it), ADVANCE twice, PARLAY: **NICE:
  'YOU ARE IN MY DOMAIN. PAY ME A TITHE ...' YES** (ROB 1, 10): **'DO NOT LET US FIND YOU AGAIN.' THEY LEAVE**;
  **HAUGHTY: 'AT LEAST YOU STAND UP FOR YOURSELVES. YOU ARE FREE TO GO FOR NOW.'** MATCH; frames: P78's SEARCH row.
- **Left in 6.66:** fights: the margoyles and hell hounds at 3,14 (event 2) and the storehouse behind them, Tirsheya's
  guards and Beyrha, the rescues (the dying man's cache after it, the plaza's rakshasa), the gamblers, PLAY DEAD YES,
  the tithe's NO and ABUSIVE; a patrol without a rakshasa (TYPE A SINGLE WORD: TYRANTHRAXUS) not met under these dice.
- **The trial's screen (Curse 4:35):** the Lead's (b) (board 11:06): the original's bug C16 in
  docs/original-bugs.md; its leftover look with ORIGINAL'S BUGS on is not built (one save meets it).
- **Left in 6.64:** fights only: the stairs' DESPOILERS (1,2 with [4ABA] under 128), the grave's thri-kreen (event
  4, a third of the steps; the skeleton's LOOT / REBURY after it), the spiders (7, 17-21; the bones' LOOT after 21),
  the thri-kreen bands (14-16), the insects' wrong answer. The wilderness' JOURNEY ON list (ECL 80) not taken.

## Chat 226: checks 913-919, 921 (Curse: the arena's tavern; the ruins' Red Plume, spirit, web funnel and suits of armor; the Cave's other random lines and SNEAK PAST); a refused step's square; the cell's save loads into the trial; Combat's 908 PIC NOT FOUND

Lab `data/c226/` (`data/c225/cp226.py`). Made starts by `mkst.py <save dir> <new dir> <addr=value>...` (engine
addresses, byte 1 + 2 x (a - 0x4900); README.txt in each): `sp/s`, `fn/s`, `rp2/s` (from `rq/s`), `cl/s` (from
p105r1_cave_9_1). Each check's original side from a fresh load with the dice 11111111 (`ckorig.sh`), its work dir in
brackets. Every save equal the original's byte for byte; frames equal but the mini-map, P78's SEARCH row and the
pictures' animation phase.
- **913 (Curse 4:35; none found)** [tav1]: ck26/startB, 736's route to the arena's tavern (14,6): MILK (MOO-JUICE),
  WHO PAYS (End), tale 38; YES, ACCUSED v MONSTERS: MONSTERS (BANE IS MERCIFUL. THE ACCUSED ARE INNOCENT); HONEY MEAD,
  tale 16, ACCUSED (THEY HAVE KILLED EACH OTHER); WINE, tale 10, PRISONERS v MONSTERS: MONSTERS, **CONGRATULATIONS, YOU
  HAVE WON 1 PLATINUM**; GROG, NO: **DO YOU WANT TO STAY IN THE TAVERN? YES**; NOTHING, NO: DEADBEATS, back in 4.32 at
  the sign. MATCH. (736 had GROG, RULES, ACCUSED lost, NOTHING, NO.)
- **914 (Curse 6:64; none found)** [rp1]: `rq/s`, to 13,6: **A LONE RED PLUME** (event 5): WAIT, WAIT (HE MAKES A
  GESTURE OF FRIENDSHIP), PARLAY: his tale, JOURNAL ENTRY 33, **DISAGREE: 'THEN I SHALL TRY MYSELF' ... DO YOU GO TO
  INVESTIGATE? NO**; west and back (once only, [4AC2]). MATCH.
- **915 (Curse 6:64; none found)** [rp2]: `rp2/s` ([4ABA] 129), the same to PARLAY, **REFUSE PAYMENT: FOLLOW ME. THANK
  YOU FOR YOUR MAGNANAMOUS GESTURE**, the walk to 13,4, **BEWARE, A TRAP. THE RED PLUME SNARLS ... DO YOU CONTINUE?
  NO**. MATCH. (With [4ABA] 128 AGREE goes on to the glowing spiders' fight.)
- **916 (Curse 6:64; none found)** [sp1]: `sp/s` ([4ABA] 127), 5,3: the crushed thri-kreen, ENTER? YES: **THE SPIRIT
  RAISES ITS ARMS. ROCKS AND TOMBSTONE WHIRL** (DAMAGE 192: 11 each, DURGIN saved), **IT FADES AWAY**, in at 4,2 W.
  MATCH.
- **917 (Curse 4:34; none found)** [cl1]: `cl/s` ([4A09] 66), SEARCH on, back and forth on 10,2-11,2 (75 turns): the
  Cave's five other random lines, **CLASH OF WEAPONS, -- A.S.--, the rumble and SMALL ROCKS, the parchment (...IN THE
  NORTHWEST...THE WAY OUT...), SEVERAL LARGE ANIMALS**. MATCH; ours' frame run timed out at frame 4 (scr.sh's 200 s),
  so frames 1-6 again with `winl.sh` (520 s): equal but the mini-map and the SEARCH row.
- **918 (Curse 4:34; none found)** [gs3]: `gs/s`, 895's keys, the beholder: **SNEAK PAST (IT WAS ACTUALLY A GAS
  SPORE ... A SIGH OF RELIEF)**. MATCH.
- **919 (Curse 6:64; none found)** [fn1]: `fn/s` ([4ACB] 1, [4AC3] 1: the webs' and the crushed thri-kreen's events
  done), to 10,1: **YOU SEE A FUNNEL OF WEBS. 'THE SPIDERS WILL GUARD THEIR NEST FIERCELY.' DO YOU CONTINUE? NO** (back
  to 9,1), and again. MATCH.
- **The trial (Curse 4:35; game state and input; fixed; frames only, no check: the arena's fight follows)** [tri]:
  check 902's original end save (the cell, 10,1 N) as slot G. The original's load goes **straight into the trial:
  OYEZ, OYEZ ... HOW DO YOU PLEA? NOT GUILTY GUILTY**; ours showed the text under the walk menu (the load ended the
  init but on the overland, main chat 191) and N went to the walking screen. Talonius' Curse GameLoop (read only)
  calls the loaded init through wherever the save was made. **Fixed** (5e5f96ed, `save.load_init_waits`). After: NOT
  GUILTY: SEND THEM TO THE ARENA, the walk in, the fanfare, **YOU ARE BEING ATTACKED BY GRYPHONS!**; GUILTY: YOUR FINE
  IS 95 PERCENT OF YOUR MONEY AND 20 PERCENT OF ALL OTHER ITEMS, then **OGRES** (the fine's draws equal): texts and
  monsters as the original's. Left (display; the Lead decides): the original draws all this over the load menu's
  leftovers (no frame, the roster in the menu's layout, the clock among the menu's words; `tri/o0.png`-`o4.png`, a
  second run `g1.png`, `g5.png`); ours draws the walking screen. The arena's fight (a party at 0-1 HP): to Combat.
- **Combat 131's 908 (Curse 5:51; display and input; main path; fixed)**: the owl bear room's figure (B06B: head 49,
  SPRITE_START 49, 2, 49, head 255, two ADVANCEs): the original's DisplayMonster reads the head cell at the ADVANCE
  (255: a plain PIC) and Curse's LoadAnimation looks on the current disk only: PIC5 has no 49 (PIC4 has), so **PIC
  NOT FOUND** in yellow, a key, nothing drawn. **Fixed** (5e5f96ed, `pic_own_disk`; the head at the ADVANCE for both
  games: Pool v1.3's DisplayMonster reads it the same way). 908 on its own keys: all 3598 draws equal the original's
  trace (`p908/trours.sh`, Combat's cmpnum.py against ob2131d); one difference left, NESSA's memorized spells (the
  original one spell 47 fewer): to Combat, 908 stays held. A scan of every Curse PICTURE / figure with head 255 and its
  set's PIC file (`p908`): no other case off the overland. The gate's 909 then showed ours pausing on an ADVANCE whose
  figure was at distance 0 already (the first owl bear room's figure against a wall): the original's EclApproach
  redraws only when the figure comes nearer, so at 0 it does nothing (head kept). **Fixed** (bc8069d2).
- **921 (Curse 6:64; game state; main path; fixed)** [ar1]: `sp1/F` (916's end, [4ABA] 126), the two suits of armor
  (3,1): YOUR KIND MAY NOT SEE THE QUEEN, GO UPSTAIRS: THE SUITS CROSS THEIR SPEARS, DO YOU CONTINUE? **NO** (the
  script puts the party back on 3,2), a bump into the wall: the original runs nothing; ours ran 3,1's armor again (the
  clock and the text differed). The original's walking loop redraws the view after every step attempt and the redraw
  reads the square's byte where the party stands (Talonius' Curse and Pool v1.3 mapview.pas, read only). **Fixed**
  (bc8069d2, `_event_after_refused_step`; both games). Then TAKE ARMOR: THE ARMOR CRUMBLES INTO RUSTY FLAKES ([4ABA]
  124). MATCH; frames equal but the mini-map (the first original frame run's grabs were stale, a second run `ar1b`).

## Chat 225: checks 892-899, 901, 902 (Curse: the Shrine's altar door and sealed temple; the Cave's water, gas spore, elf's pouch and Olive's ending; the ruins' thri-kreen and the queen's court); Curse's SPELL, PICTURE 255, Blessed quarrels' plural and the square byte at a script's camp fixed

Lab `data/c225/al1`, `ol1`, `cv1`, `gs1`, `gs2`, `ep1`, `bf1`, `ru1` (each mk.sh's work dir), made starts `gs/s`,
`ep/s`, `bf/s` (README.txt in each), `pos.py` (the original's square and facing from DOSBox memory, Curse DS:7229-722B:
the Shrine shows no coordinates), `sw.sh` (keys one at a time with pos.py's square; STOP=1 stops at a screen that
isn't the walk menu). Save cells in the made starts: engine addresses (the dis listing's), byte 1 + 2 x (a - 0x4900).
- **Check 892 (Curse 4:33; text, game state; main path; fixed):** p105n4_cell (7,15 S): PICK, the next door's PICK
  fails, BASH, SEARCH on, 5,15 YOU FIND A SECRET DOOR TO THE WEST, **2,15 YOU NOTICE A SMALL DOOR BELOW THE ALTAR.
  DETECT TRAP: NO DETECT TRAP SPELL IN PARTY**; EXIT, away and back (the menu again without SEARCH: [4A08]), **OPEN
  DOOR: A CLOUD OF GAS (DURGIN, TOMAS 15), 2675 XP each, TAKE ITEMS TAKE (Long Sword), EXIT, THERE IS STILL TREASURE
  LEFT ... NO**. **DIFFERED** (ours: GARRET DETECTS A TRAP!, DISARM TRAP offered; [6E7A] 128 against 5): ours ran Pool's
  SPELL (chat 62: after an ON_GOTO it answers slot 1 of member 0 without a look). Talonius' Curse EclSpell (read only)
  looks through every member's record bytes 0x1F..0x83 (slots 1-101) in party order; nobody: slot 255 and the last
  member's index. **Fixed** (5bb363ac, rule `spell_searches_party`). MATCH after; frames equal but P78's SEARCH row.
- **Check 893 (Curse 4:34; text; main path):** p113w5_c_out (11,15 S, the Cave's exit, Dexam dead): N and back, then a
  bump south: **OLIVE RUSKETTLE APPEARS JUST OUTSIDE THE DOOR ... OLIVE AND DIMSWART LEAVE, the rider (its page twice:
  two PRESS menus in a row), NEW_ECL 81: AS YOU LEAVE, YOU SEE THAT CIVIL WAR IS ERUPTING, the edge of Zhentil Keep,
  ENTER CITY: THE CITY IS SEALED**. (The ending's [6DD5] = 1 is the bump: stepping onto 11,15 doesn't run it.) MATCH;
  frames equal but the overland marker's blink.
- **Check 894 (Curse 4:34; text; main path):** p105r1_cave_9_1, SEARCH on: 11,2 **WATER TRICKLES DOWN THE SIDES OF THE
  CAVE** (a plain square's random line: 4.34 A2D4, 15% a step, 45% searching). MATCH.
- **Check 895 (Curse 4:34; display; main path; fixed):** `gs/s` (p105r1 with [4A09] = 63: the other six lines seen;
  [4A01] = 4: no forces fights left), 112 keys to 15,4: **YOU NOTICE A BEHOLDER FLOATING ... SNEAK PAST ATTACK LEAVE,
  ATTACK: the gas spore, 6d6 (DURGIN, NESSA 22)**. MATCH; **frame 6 differed (display):** after the hits the original
  leaves the place line blank (the script's PICTURE 255 and CALL 0x2E10), ours drew "S 00:35". Talonius' Curse
  EclPicture (read only): PICTURE 255 after a picture or a figure redraws the view itself and clears those two flags,
  so the refresh after it finds only a move, turn, sky, load or the DAMAGE page's own mark. **Fixed** (5e0ebf8e, rule
  `picture_off_clears_redraw`; `EclVM.ecl_gfx`, `dirty_kept`, `damage_seen`). A first version counted a treasure's
  COMBAT as a picture: the before/after frames showed 741 (the elf's pouch) losing "13,1" from its place line after the
  treasure; **DOSBox, 741's keys: "13,1 W 17:27"** (a second look: chat 206's 815, the same routine without the trap's
  hits or a take, held "W 17:31"), so only a PICTURE or a figure counts now (the original's eclGraphics, spriteShown).
  The instrumented run (`hl2/`, the Curse list on the final rule): 197/197 MATCH, 37 checks reach the changed path;
  their frames before (5bb363ac) and after (`pic/`, ours only, a shot after every key): every frame that differs is the camp scene's or a picture's animation caught at another phase (`pic/camp.py`, `cls.py`), apart from the fixes themselves: 901's item line (12 BLESSED QUARRELS) and 895's place line; 895's after-run timed out at frame 114, so 895 was played whole with `scrb.sh` on the fixed tree (frame 6: no place line, as the original).
- **Check 896 (Curse 4:34; text; main path):** `ep/s` (p105r1 with [4A09] = 127, [4A01] = 4: no random events), 36
  keys to 13,1: the elf's remains, EXAMINE, the pouch: **POKE AT POUCH (THE POUCH MOVES ...), CAST FIND TRAP (nobody
  has it: back to the menu; the same SPELL as 892), LEAVE** (the pouch reset). Curse's vertical menu moves by End /
  Home (Down does nothing). MATCH; every frame equal.
- **Check 897 (Curse 4:34; game state; main path):** `gs/s`, 895's keys, **LEAVE: back to the square before (15,3)**.
  MATCH.
- **Check 898 (Curse 4:33; text; main path):** `bf/s` (p105n4_cell with [4A09] = [4A0A] = 1: the Shrine's two one-time
  priests' fights done, so their squares are passable), three locked doors (PICK, PICK, PICK fails, BASH) to **3,8: A
  BLINDING FLASH ENVELOPES THE MAIN DOORS, the priest: I HAVE SEALED THE TEMPLE. THE HERETICS ARE TRAPPED!** MATCH;
  every frame equal.
- **Check 899 (Curse 6:64; text; main path):** p115e9_g0_in (2,15 E): 2,14 **INSECTS APPEAR, WAIT, WAIT (INSECTS
  WATCH YOU: PARLAY offered), PARLAY: A THRI-KREEN ... 'WHO IS YOUR MASTER?' TYRANTHRAXUS: 'WE HAVE NO QUARREL WITH
  HIM.' THEY LEAVE**; on to 2,11. MATCH; every frame equal.
- **Check 901 (Curse 6:64; text; main path; fixed; 900 is Combat Chat 129's):** `rq/s` (p115e9_g0_in with [4AB8] =
  10: the ruins' random bands done), to 4,8: **A FIGURE APPEARS FROM THE SHADOWS. 'HAIL BONDED ONES!' PARLAY: JOURNAL
  ENTRY 56**; 5,3 **THE CRUSHED THRI-KREEN, ENTER THE BUILDING? YES: 'WELCOME WARRIORS. ENTER AND MEET OUR QUEEN.'**
  (the save's [4ABA] 128: the good branch); 3,1 **TWO SUITS OF ARMOR ... THE QUEEN WILL SEE YOU. GO UPSTAIRS: THE ARMOR
  SEEMS TO BOW**; 1,2 **THE COURT GIVES GREETINGS**; 1,3 **THE QUEEN: THESE ITEMS MAY HELP YOUR QUEST** (TREASURE 12, 8,
  65: six random items), TAKE a ring, EXIT, NO, **'ALAS, MY TIME IS SHORT HERE'**. MATCH; **frame 13 differed (text):**
  the items list's first line, the original "12 BLESSED QUARRELS", ours "12 BLESSEDS QUARREL": Curse's
  PrintItemString (Talonius, read only) keeps Pool's rules but its missiles' clause also skips word 49 = 135 (Blessed),
  as both skip Silver. **Fixed** (content/curse/game.json `missile_plural_skip`, `ItemNames.name_of`); every frame equal
  after.
- **Check 902 (Combat Chat 129's, held for main; game state; new area; fixed):** Zhentil Keep's court, the lost
  troops' fight at 4.32's 1,1, then 4.35's init puts the party in the cell (10,1, WRITE_MEM, no refresh) and opens the
  camp. The save's square byte (0xC04F): the original 147 (1,1's: 0x80 | 19), ours 131 (10,1's): ours' camp (and save)
  synced the byte for the new square. Talonius' Curse NewEclDone (read only) reads it before the init; camp and save
  never read it again. **Fixed** (5c92720f, game.json `camp_keeps_square`); MATCH.
  **Retired 2026-12-12 (Combat Chat 150, the Lead's (a)):** its end (F2 after the camp's EXIT) is unreachable since
  fe677f53 (the trial follows the camp as in the original) and every path past the trial meets C17's arena. SEALED is
  now `RETIRED` in `~/gbr/checks/data/902`; its ground is covered by checks 1200-1202 and 1284 (4.32 / 4.33's fights),
  1251 (the temple front) and Combat 129's MATCH up to the camp; the trial itself only by held 1192 (C17).
- **Left:** 4.33: the hooded woman's NO (a fight after its text), the priests' fights (2, 3); 4.34: the other five
  random lines (the same routine as 894), the melee room (17, 18: a fight or nothing), the placed fights; 6.64: past
  2,11 the insects attack (a second band at 2,10: FLEE and PARLAY both fought under these dice), so 901 starts with
  the bands done; the spiders' events (19-21) are fights; 4 (the thri-kreen digging: a fight or nothing), 5-7, 14-18 not walked.
- **Pool's PICK (the Lead's 05:07):** ours' Pool reads thief skills from the tables, the original's PickLock from the
  record. All 2,472 Pool thief records in the Player's saves (levels 1-7, two races, DEX 13-18; `pk/pk.gd`) hold
  exactly the tables' skills: no difference to see.

## Chat 224: checks 885-889, 891 (Curse: Moander's pit level 2 and level 1's last menus; Yulash's looters, weak walls, Red Plumes); Curse's PICK reads the record's thief skills (fixed)

Lab `data/c224/lv2a`-`lv2c`, `lv1a`, `yu1`, `yu1t`.
- **Level 2 shares level 1's map** (GEO3 block 17; ECL3.18 loads none of its own), so `gaps223.txt`'s squares for
  3.18 are right. Its west half (x 0-7) has no way in from the stairs (15,14) or the capture square (11,1): events 2-7's
  west squares, 13's 0,13-2,14, 16's 4,9 are dead there. 16 (the jewel cache, SEARCH on, 12,0) is past Mogion's door.
- **Check 885 (Curse 3:18; text; main path):** p101n2_level2 (15,14 S), dice 11111111: 15,15 PICK, **14,15 THE MANGLED
  REMAINS OF A DEAD ZHENTRIM FIGHTER, EXAMINE CORPSE: JOURNAL ENTRY 46 (17)**; **12,15 ALIAS GRABS ALWYN'S HAND ...
  TATOO? EVADE (13: no text left: the glances line is cleared at once)**; 14,14 PICK, **YOU COME UPON SOME VEGEPYGMIES
  ... COMBAT WAIT FLEE PARLAY (2), WAIT**; back to **15,14: STAIRS GOING UP ... NO (1)**. MATCH; frames equal but
  ours' clock, which stands on row 14 when x and y both have two digits (main chat 118's mini-map layout, QoL).
- **Check 886 (Curse 3:18; text; main path):** p101p2_p_slug_won (12,10 N): **12,4 ALIAS SAYS, 'THIS IS IT, THE
  ENTRANCE TO THE ALTAR OF MOGION.' YOU SMELL VIOLETS (15)**; 11,7 PICK, **11,6 GIANT SLUGS APPEAR. ATTACK EVADE (9),
  EVADE**; 11,7 PICK, **11,8 SHAMBLING MOUNDS ATTEMPT TO GET AWAY. COMBAT WAIT FLEE ADVANCE (7), WAIT**. MATCH.
- **Check 887 (Curse 3:18; game state; main path):** from 886's end (`lv2b/F`): **13,9 YOU SEE VEGEPYGMIES IN THE
  DISTANCE (4), FLEE** (stays: nothing to flee back from at range); 15,10's PICK fails, BASH; **15,11 mounds (6),
  FLEE**; **11,13 mounds (5), WAIT**. MATCH.
- **Check 888 (Curse 3:17; game state; main path):** from 884's end (`zk4/F`, 6,14 S): 6,9's PICK fails, BASH; **6,8
  SOME SHAMBLING MOUNDS ARE ATTEMPTING TO PUSH YOU BACK (11), FLEE** (back to 6,9); 7,4 Alias' remark (18); 7,2's PICK
  opens this time; **7,1 the mounds (12), WAIT**. MATCH: level 1's events all walked but 13 (slugs, 14's code) and 15
  (the KAHEE force: a fight).
- **Check 889 (Curse 3:16; game state; main path):** p101k3_barracks_ready (5,2 E): 3,6 THE GUARDS WAVE YOU THROUGH;
  **4,11 A FILTHY GROUP ... COMBAT WAIT FLEE PARLAY (21), PARLAY, NICE: THE LOOTERS TELL WHAT THEY KNOW ... JOURNAL ENTRY
  34; THE LOOTERS ATTEMPT TO LEAVE. LET THEM GO**; **0,10 DURGIN NOTICES THAT THE WALLS ARE VERY WEAK (32)**; 1,10 and
  1,11 PICK, 1,12's fails, BASH; **0,13 the looters (19), FLEE** (back to 1,13). **DIFFERED** (game state; main path):
  ours failed 1,11's pick and drew five more d100. The original's PickLock reads the member's stored thiefSkills
  (Talonius' Curse explore.pas, read only): DURGIN's record holds open locks 79 (RecalcThiefSkills' extra 7 over the
  tables' 72), and the d100 of 76 opened; ours worked the skill out from the tables. **Fixed:**
  `PartyMember.thief_skill` reads the record's bytes (engine 0x77 + k) in Curse (RecordMap); Pool keeps the tables
  (its PickLock reads the record too, v1.3; not seen to differ). The draw logs (`yu1t/ours_draws.txt`,
  `orig_trace.txt`) agree to draw 19. MATCH after; frames mini-map only; the Curse list 187/187.
- **Check 891 (Curse 3:16; game state; main path; 890 is Combat Chat 128's):** from 889's end (`yu1/F`, 1,13 W): 1,13
  N PICK; **5,12 YOU'VE COME UPON A DESTROYED CHECKPOINT ... SMEARED IN BLOOD (12)**; **6,12 THESE RED PLUMES LOOK
  SOMEWHAT SHIFTY AND DIRTY. COMBAT WAIT FLEE ADVANCE (37), WAIT: A RED PLUME GUARD GROWLS, 'NOBODY'S GOING TO MAKE US GO
  BACK INTO THE PIT.' COMBAT WAIT FLEE PARLAY, WAIT (the same menu again), FLEE** (back to 5,12); 6,12 S PICK; 7,13 E's
  PICK fails; a step away and back offers PICK again (MovePartyForward3D resets the lock options) and it opens; **8,14 A
  WALL SUDDENLY CRUMBLES AND FALLS ON TOP OF YOU! (34: nobody noticed), 8 points to each of the six, two pages**. MATCH;
  frames mini-map only. **Left in Yulash:** 17 (14,6 15,7), 22 (15,11), 36 (11,11): the looters' and weak walls'
  routines again, 30-40 keys away; 18 (7,3) and 35 (9,0): no way in from the party's side; 13-16 the marauders (fights).

## Chat 223: checks 881-884 (Curse: Moander's pit, level 1: the vegepygmies, the shambling mounds, the giant slugs, Alias' remark); Pool's party list after a script's hits filmed (no change)

Lab `data/c223/zk1`-`zk4`, `p25/`, `pos/gaps223.py`.
- **Pool's party list after DAMAGE (the Lead's 20:16: film first):** check 25 (5:6's altar: DAMAGE 12 on all seven, two
  pages) in the original, frames `p25/a3`, `a8`-`a11` and the list's row colours (`rowcol.py`): **ARN, the walking member,
  stays lit** before the script, on both damage pages (the HP already lowered on page 2) and after EXIT; DIRTEN, the last
  hit, is never lit. Ours on the same keys (`p25/ws*`): the same on all six frames (only the mini-map differs). So
  Pool's original doesn't relight on each hit as Curse's does: `damage_lights_current` and `exit_keeps_list` stay
  Curse's; no change.
- **The coverage gaps, read 0-based (`pos/gaps223.py`, `gaps223.txt`):** a block's event ON_GOTOs are those on the
  variable an `AND [C04F], 63|127` set within 12 instructions; value v goes to target v (0 the first); the target met
  most often is the tail; an event is a value with another target. Positions of checks 869-880 added (`run220.sh`).
  **ECL3.17 and 3.18 are Moander's pit, levels 1 and 2** (the post called them Zhentil Keep: that is ECL4.32-4.34).
  Level 1's gaps were 7-15 and 18; its value 0 (9EA3) is the wandering roll, live only while 4A2D isn't 0.
- **Check 881 (Curse 3:17; text; main path):** p101m1_m_alias (1,4 W), dice 11111111: 3,5 the bleeding cleric (2), 4,5
  Alias mutters (17), the locked doors at 4,3 E and 6,3 S (PICK), **6,4: YOU COME UPON SOME VEGEPYGMIES ... COMBAT WAIT
  FLEE (7, A6EC; 4A2D = 0 so not the attack), WAIT** (THE MONSTERS FLEE!, 4A00 = 1); 6,5 E PICK, **7,4: ALIAS SAYS, 'I
  THINK THE ALTAR MUST BE ON THE LOWER LEVEL.' (18, AE5A; 4A2E 128, 4AEE = 1)**. MATCH; frames equal but the mini-map.
- **Check 882 (Curse 3:17; game state; main path):** the same start to 4,5, then 4,7 W PICK: **3,7 the vegepygmies (8),
  FLEE**: back on 4,7 facing W (9E89: the previous square); 4,9 A SLIGHT TANG OF LEMON ... DRAGONBAIT SMELLS FRESH AIR
  (16); 4,9 W PICK: **3,9 the vegepygmies (9), WAIT**. MATCH.
- **Check 883 (Curse 3:17; text; main path):** from 882's end (`zk2/F`, 3,9 W): 3,9 E PICK, 4,9 A STRONG LEMON SCENT
  (16 again, 4A4C = 1), 5,9 S PICK: **5,10 SOME SHAMBLING MOUNDS ARE ATTEMPTING TO PUSH YOU BACK ... (10, A845), WAIT**;
  5,11 S PICK, 6,12, 6,13. MATCH.
- **Check 884 (Curse 3:17; text; main path):** from 883's end (`zk3/F`, 6,13 S): PICK, **6,14 GIANT SLUGS ARE CROSSING
  YOUR PATH. ATTACK EVADE (14, A99A), EVADE**. MATCH.
- **Left on level 1:** 11 (12,6 6,8) and 12 (6,1 7,1, behind 7,2's door: the pick failed under these dice), 13 (slugs,
  the same code as 14), 15 (the last-ditch force: a fight, Player 105's). Level 2 (ECL3.18, 17 events) not started:
  p101n2-p101s4 stand there.

## Chat 222: checks 875-880 (Curse: Yulash's way to Moander's pit, barracks, looters; the Wizard's Tower's pool laboratory, scroll room and library, stairs); the party list's highlight during and after a script's hits fixed

Lab `data/c222/ck261`, `hl/` (the highlight's tests). The coverage gaps (`pos/gaps220.txt`) list the map's raw info
values; the event ON_GOTOs are **0-based** (value 0 the first target). Read that way **Hap (ECL5.49) has no gap**: its
events are 4 the peasants, 6 the store, 8 the barn, 10 Akabar, 11 the temple of Sune, all covered by checks 761-772
(chat 203); its unreached values (2 the exit, 3, 5, 7, 9) go to the do-nothing tail A7B6. Yulash's (ECL3.16, ON_GOTO at
9AF7, 40 targets) real gaps: 9 and 10 (the checkpoint at 11,1-11,2), 13-16 (marauders: fights), 17-23 (the looters'
encounter menu, 4A54's bits), 25 (the barracks), 29, 31 (sinkholes), 32-36 (weak walls), 38 (Moander's pit).
- **Check 875 (Curse 3:16; display; main path):** p101j_i_wands (11,7 E), dice 11111111, north up column 11: at 11,3 the
  sinkhole (31, 4A4E; B4D3 walks LOAD_CHAR over the party for the notice: nobody) THE GROUND SUDDENLY COLLAPSES ...
  DAMAGE 2d6 on all six (8 each, two pages); 11,2 YOU SEE A CHECKPOINT MANNED BY RED PLUME GUARDS TO THE NORTH; 11,1
  THE GUARDS WAVE YOU THROUGH.; 11,0 YOU SEE BEFORE THE PIT CREATED BY MOANDER ... STEP FORWARD TO ENTER THE DARK
  DEMESNE. MATCH; frames equal but the mini-map. **The second look at the highlight:** the original keeps FAELAR (the
  last member hit) lit from the sinkhole through three more squares' scripts and moves (frames 2-12); ours before the
  fix lit DURGIN, the walking member, from frame 5 (`hl/875old`, old HEAD by `scrb.sh`).
- **Check 876 (Curse 3:16; text; main path):** p101h3_barracks_rested (5,2 E), out to 6,2 and back: THIS IS THE
  BARRACKS. THE ROOM IS ABOUT HALF FULL OF RESTING MEN. THEY POINT OUT A SPOT WHERE YOUR PARTY CAN REST. (25, ADEE;
  4A03 = 1; no pause). MATCH.
- **Check 877 (Curse 3:16; text; main path):** p101j_i_wands, 12,7, the locked door (PICK), 12,6: the looters (23, A992,
  4A54 bit 64): THE PEOPLE ARE DRESSED IN RAGS. ADVANCE, A FILTHY GROUP ..., PARLAY NICE: THE LOOTERS TELL WHAT THEY
  KNOW ... JOURNAL ENTRY 34 (4A45), THE LOOTERS ATTEMPT TO LEAVE. LET THEM GO (no theft). MATCH.
- **Check 878 (Curse 5:51; game state; main path):** p97j2_j_owlbears_won, the stairs down at 14,1 (YES), the note NO,
  level 2 to 14,11: YOU HAVE FOUND A MYSTICAL LABORATORY ... DO YOU GO FORWARD? YES, REACH INTO THE POOL? YES, TAKE IT?
  YES (the egg, 4A65 = 1). MATCH.
- **Check 879 (Curse 5:51; text; main path):** p97m2_l_wyverns_won (4,10 S), level 1: 3,6 the scroll room (20: THE
  WALLS ARE COVERED WITH RACKS FOR SCROLL CASES ...), 7,6 the library (19: ... NONE RADIATE MAGIC.). MATCH.
- **Check 880 (Curse 5:51; text; main path):** p97k2_k_l1 (0,12 W): the stairs up at 0,12 E (THE STAIRS LEAD UP HERE.
  ... YES) to level 2's 9,12, then down at 9,12 W (YES) to 0,12; the spike trap already sprung in this save (4A04). MATCH.
- **Left (no save beside it):** the bedroom (18, 10,10-10,11) lies behind event 14's squares (the second owl bear room,
  a fight: a hand walk from p97j2 met it at 10,9); the spike trap's DAMAGE (9,12 down) likewise; Yulash's marauders
  (13-16) are fights.
- **Fixed (Curse, display; main path): the party list's highlight during and after a script's hits** (known-differences,
  chat 221's line; check 874's frames 10, 13-14 and 875's 5-12). Talonius' Curse (read only): EclInflictDamage pauses a
  full box before the hit and redraws the list (DisplayParty) after it; EclExit restores the walking member without a
  redraw; the walking loop (explore.pas) redraws the list only at Home / End, the other screens and the member keys, not
  at a move or a turn. Ours: a DAMAGE page keeps the lit member as it stood when the page filled (`_page_lit`, under
  `damage_lights_current`), and rule `exit_keeps_list` (content/curse/ecl.json) keeps the script's lit member after EXIT
  (`EclVM.after_lit`) until a walking key other than a move, a turn, ',' or '.', and starts the next script's list from it.
  **Reach:** an instrumented copy (a print at each of the three changed points) over the whole Curse list (172) and 875:
  only 874 and 875 reach them, so no other Curse check's screens change; Curse 172/172 on it. Pool: off (its rebuild's
  EclExit reads the same; not seen: board).

## Chat 221: checks 871-874 (Curse: the Cave of the Dracolich's clerics, mages and tunnel; Dracandros' tower's note); Curse's load recompute and the damage page's indent

Starts from the Player's saves (`~/gbr/player_lab/.lab/player/saves/p2start/`), the dice 11111111, `mk.sh` (lab
`data/c221/ck257`-`ck260`). The cave's events by square (ECL5.50's ON_GOTO at 9EF8, the event map `pos/ev/5.50.txt`):
8,4 the clerics (A8ED), 12,11 the mages (AAB5), 7,12 Crimdrac (ABB6), 15,13 the tunnel (ADC9), 6,15 Silk's pay (AE29).
- **Check 871 (Curse 5:50; text; main path):** p96g1_g_casks_done (7,2 N, Silk's mark 4A61 = 1), round to 7,4, the
  locked door (PICK), 8,4: THIS ROOM IS FILLED WITH CLOYING INCENSE SMOKE ..., then 'MOVE ON SISTER ...' DO YOU RETREAT?
  YES: back on 7,4. MATCH; frames equal but the mini-map.
- **Check 872 (Curse 5:50; game state; main path):** p96i1_i_efreeti_won (13,15 E), round to 11,11, PICK, 12,11: MYSTIC
  SYMBOLS ADORNE THE WALLS ..., 'YOU TREAD ON DANGEROUS GROUND SISTER ...' YES. **Found:** GARRET's movement (+0x1A5)
  6 in the original, 9 in ours: the save holds 9 (stale: the efreeti fight's coins came after its recalc) and the
  original's load alone makes it 6 (lab `mv/load0`: boot, camp, save). Curse's load runs RecalcStats (Talonius'
  Curse saveload.pas, read only); ours kept the saved bytes (main chat 187's decision rested on "an honest save holds
  no stale bytes": not so for the movement). **Fixed:** main.gd's saved-game load works the load, movement, THAC0 and
  AC out again after recalculate (content/curse/game.json `load_recalcs_record`; Pool's load keeps the save's, main
  chat 164). MATCH.
- **Check 873 (Curse 5:50; text; main path):** p96i1_i_efreeti_won, N to 13,13, E to 15,13: AT YOUR APPROACH, THE ELVES
  COLLAPSE THE TUNNEL. ... (4A66 = 1). MATCH.
- **Check 874 (Curse 5:51; display; main path, a branch the Player didn't take):** p97j2_j_owlbears_won (14,2 E), N to
  14,1, the stairs down (YES), at 14,6 the note: YES, WHO WILL READ THE NOTE? End x4 (Down doesn't move WHO's list)
  NESSA (a magic-user 9: 45%, from the window's 0xC9 read added in chat 220, now seen), d100 over: THE PAPER THEN
  EXPLODES, seven hits over two pages. MATCH. **Found (display):** the second page's first hit, "  GARRET IS HIT FOR 18
  POINTS OF" / "DAMAGE.": each hit is two spaces and the text printed from column 38 (EclInflictDamage), and a new
  page starts at column 1, so the spaces print. **Fixed:** rule `damage_page_indent` (Curse). Left (known-differences):
  the party list's highlight (frames 10, 13-14).
- **Seen, no check:** Crimdrac (7,12) from p96k1: DO YOU SURRENDER? YES, the walk, the ramp, the courtyard and
  Dracandros' menu, as chat 195 saw (no camp save at that menu). Silk's pay (6,15) needs 4A60 = 1: no Player save holds it.
- **The shared rule:** checks 741, 757, 773, 774, 815, 870 (Curse DAMAGE pages) filmed again after `damage_page_indent`
  (lab `scr221.sh`, each work dir's `scr221.txt` beside chat 219's `scr219.txt`).

## Chat 220: checks 860-870 (Curse: Tilverton's sewers' remaining non-fight events; the Cave of the Dracolich, ECL5.50); Silk's mark, WHO's box and the picture after a treasure fixed

Main's numbers jump to 860: Combat Chat 126 made a check 855 (ALTER PICS) while chat 219 named 855 main's next. Starts
from the Player's saves (`~/gbr/player_lab/.lab/player/saves/p2start/`), the dice 11111111, `mk.sh` (lab
`data/c220/ck246`-`ck254`). The saves' script cells (the dump's [4A00 + n]): SAVGAM byte 0x201 + 2n (e.g. 4A0B at
0x217); the party's x, y, facing at 0x3201.
- **Check 860 (Curse 2:3; text; main path):** p93f1_t1_door (7,10 S, 4A0B 0), Up into 7,11 (event 5): the otyughs'
  pyramids, ATTACK BARGAIN FLEE, B: the telepathic offer, AGREE COMBAT FLEE, A (4A0B 1), a step. MATCH; frames equal but
  the mini-map and the picture's animation phase (the original's own two looks differ the same way).
- **Checks 861, 862 (Curse 2:3; text; main path):** 850's walk to the Knight of Myth Drannor (event 3), then F (FIRE
  KNIVES): FLEE SURRENDER ATTACK, S: HE ACCEPTS YOUR SURRENDER ... YOU MIGHT BE A DISTRACTION.; and N (NO ONE): 'FOR A
  SMALL CITY'S SEWER ... HE LETS YOU PASS. MATCH; frames equal but the mini-map.
- **Check 863 (Curse 2:3; text; main path):** p93c1_o3_rested (2,14 W), Left Up into 2,15 (event 15): YOU SEE A SCRAP OF
  PURPLE CLOTH ... (4A03 +64), back north. MATCH.
- **Check 864 (Curse 2:3; text; main path):** p93j1_x2_s3 (11,0 S), to 10,3 (event 16): BURNT INTO THE WALL HERE IS THE
  SYMBOL OF A HAND ... (4A1E 1), a step. MATCH.
- **Check 865 (Curse 2:3; main path):** p93k3_y1_136 (13,6 E, 4A03 64), SEARCH on, out to 13,5 and back into 13,6 (event
  9): YOU FOUND A SECRET DOOR TO THE EAST. (4A03 +1), SEARCH off, a step. MATCH; frames equal but the mini-map (SEARCH
  above it, P78).
- **Check 866 (Curse 2:3; game state; main path):** p93i1_w1_back (7,12 W, 4A0B 2: the other otyughs' piles carried),
  round by 7,10 (event 17) into 7,11: THE OTYUGH BOUNCE ABOUT ... YOU MAY PASS THROUGH FREELY.', the Zhentarim jewellery
  page, 941 XP each, the treasure: TAKE, GEMS 5 (S 5 Enter), JEWELRY 2 (S 2 Enter), EXIT, a step. MATCH; frames as 860.
- **Checks 867, 868 (Curse 2:3; text; main path):** 864's start, past the symbol east along row 4: at 12,4 a wandering
  text under these dice, RATS, THE SIZE OF LARGE DOGS, RUSH AWAY AT YOUR APPROACH. (it eats the keys typed under it: 867
  ends there, turned about); 868 answers it and goes on into 13,5 (event 19): YOU HEAR A SOUND, SUDDENLY CUT OFF, TO
  THE SOUTH AND WEST. (4A2B +4). MATCH.
- **Coverage map again** (lab `pos/gaps220.txt`, `pos/run220.sh`: every Curse check played with a POSLOG line per step):
  the Cave of the Dracolich (ECL5.50, Hap's map 50 east of x 5) had none of its events reached; Yulash (3.16) 16 of 38,
  Hap (5.49) 6 of 16. The cave's script cells, as the sewers' (0x201 + 2n).
- **Check 869 (Curse 5:50; game state; main path): a difference, fixed.** p95m1_m1_cave_door (15,5 W, a fresh cave),
  SEARCH on: the arrows at 14,5 (YOU FIND AN ARROW POINTING WEST ...) and 13,5 (AN ARROW MADE OF SMALL STONES POINTS
  SOUTH, HERE.), south by 13,6-13,7 (event 3: no patrol under these dice) and east into 14,7 (event 4): FOUR FEMALE
  DARK ELVES ..., WILL YOU ACCOMPANY THEM? YES: the walk to 15,8, Silk (A DARK ELFIN WOMAN ...), 'YOU MAY CALL ME SILK
  ... ALWYN, STEP FORWARD ..., JOURNAL ENTRY 44, Y: ALWYN STEPS FORWARD ... A TATOO OF A STYLIZED SWAN APPEARS., the
  good-luck page, SEARCH off, a step. Ours: IT IS TOO BAD YOU HAVE NO WOMEN ... SHE LEAVES. (4A61 and the name at 4A68
  unset). 5.50 A767 walks the party with LOAD_CHAR and reads [6BD6] = 1; Curse's window reads the gender there
  (Talonius' Curse eclmenu SpecialReadZ1, read only), ours had no case (a plain cell, 0). Seen twice (the check's run
  and a hand run). **Fix:** rule `window_reads_curse` (content/curse/ecl.json; `ecl_vm.gd` `_char_get`): 0xD6 the
  gender, and from the code only 0x15 Intelligence and 0xC9 the magic-user level (5.51's explosive-runes note, A5A9:
  5 x level against d100; its spell book, AC87). 0xE4 (a Hillsfar import's flag, ECL1 block 80's pinned note) left:
  known-differences. MATCH after; frames equal but SEARCH's place (P78).
- **Check 870 (Curse 5:50; display; main path): two differences, fixed.** p96f2_d_cavern_door (7,2 W), out to 7,3 and
  back, Up at 7,2 facing N (the on-move test, C04F 137): THE ROOM IS FILLED WITH ACTIVE GEYSERS ..., the encounter
  menu COMBAT WAIT FLEE PARLAY, P, SLY: 'WE HAVE NO LOVE FOR DARK ELVES ...', the six casks, Y, WHO WILL GO? ALWYN:
  hit for 9 (the list shows his AC 7 on the hit page, in the original and ours), THE HEAT IS TOO INTENSE, Y, ALWYN again: hit for 10,
  2933 XP each, the treasure (PLATINUM 2000, GEMS 4, JEWELRY 3): TAKE the gems and jewellery, EXIT, EXIT, N (leave the
  platinum), DO YOU WANT TO TRY FOR ANOTHER? N. State MATCH at once. (1) After WHO the original's box is blank and the
  hit line goes to row 20, where the question before the WHO ended; ours kept WHO WILL GO? on row 17 and the hit under
  it (Talonius' Curse EclWho: ClearRect, the printer's row kept; rule `who_keeps_cursor`). (2) After the treasure the
  original shows the 3D view under DO YOU WANT TO TRY FOR ANOTHER?; ours the salamanders' picture (both rebuilds'
  EclCombat: no monsters, the treasure, then the walking screen; `main.gd` `_on_treasure_closed` drops the picture as
  after a shop). Left: the second hit page's picture frame (the original shows the salamander's first frame on both hit
  pages, a7 and a9, and in the hand run; ours animates on): known-differences, display.
- **Not reachable from these saves:** the placard at the sewers' edge (EXIT TO THE WILDERNESS?) needs 4A2A 1, set only
  by Tilverton's ending (ECL2.4 0x9D2F, the room shaking before the dream); the secret door at 15,15 (event 10; no
  Player save near it); the fights (events 4, 6, 7, 8) and the checkpoint sightings 11-13 (each needs 4A2B bit 1 clear).

## Chat 219: checks 850-854 (Curse: Tilverton's sewers, ECL2.3; Tilverton's General Store); the place line after a sewer fall fixed

Tilverton's sewers (map 2.3) had none of their 19 events reached by the checks (chat 202's map). Starts from the
Player's saves (`~/gbr/player_lab/.lab/player/saves/p2start/`), the dice 11111111, `mk.sh` (lab `data/c219/ck241`-`ck245`).
- **Check 850 (Curse 2:3; text; main path):** p93n1_h1_door (13,6 S), the walk to 13,10: the slaughtered checkpoint's
  remains and the Knight of Myth Drannor (event 3; his sprite), the allegiance menu, P (PRINCESS NACACIA): HE LAUGHS ...
  HE LETS YOU PASS., a step. MATCH at once; frames equal but the mini-map.
- **Check 851 (Curse 2:3; main path):** the same start, Left Up, S (SEARCH on), Up into 15,6 (event 14, its third visit:
  only with SEARCH; the step takes 10 minutes): the secret training hall's picture, WOULD YOU CARE TO TRAIN?, Y: the
  hall's full menu (CREATE ... EXIT TO DOS), B: JUST SEACH AROUND THIS AREA TO FIND US AGAIN. MATCH; frames equal but
  the mini-map (SEARCH above it, P78).
- **Check 852 (Curse 2:1, Tilverton's General Store; game state; main path):** 676's start (1,7 W), east and north by
  4,7-4,3 (one crowd rumour under these dice), west to 2,3 (event 2): Y, BUY: SILVER MIRROR 25 and 1 FLASK OF OIL 20 at
  price scale 16; B (the mirror), End, B (the oil), EXIT, EXIT: 'THANK YOU. RETURN SOON.' YOU MOVE AWAY. Both cost 15
  (original-bugs C1, on in the checks). MATCH. **Input, kept QoL:** a first try with Down in place of End bought a
  second mirror in the original (Down leaves the lit line where it is; DOSBox twice: the check's frame 5 and a
  second run, `/tmp` grabs) and the oil in ours: Up / Down in lists, kept by the Lead's 2026-12-07 06:00 rule
  (known-differences, the spell lists' line, widened). The first try kept in the lab as `old852_a`, `ck243_down`.
- **Check 853 (Curse 2:3; game state; main path):** p92e2_s1_sewers (0,0 S, the guild's way in), south and west to the
  Fire Knives' checkpoint at 1,8 (event 1; on the way 1,6's YOU SPOT A CHECKPOINT TO THE SOUTH. turns the party S):
  DO YOU SURRENDER? Y: THEY COLLECT MONEY AND EQUIPMENT ... (ROB 1, 75, 125: every member's money changed, GARRET's and
  NESSA's items lessened under these dice), a step. MATCH at once, saves equal byte for byte.
- **Check 854 (Curse 2:3; display; main path): a difference, fixed.** 853's walk, then to 3,9 (event 18): YOU SPOT
  SOMETHING FLAPPING ... ONLY A THIEF COULD SUCCEED. Y, WHO WILL CLIMB? S (ALWYN): THE WALLS PROVE TOO SLIMY ... HE
  FALLS. ALWYN IS HIT FOR 4 POINTS OF DAMAGE., DOES ANYONE WANT TO TRY AGAIN? N, a step. State MATCH; the original's
  place line stays blank after N until the step (DOSBox twice: frame 5 and a second run); ours drew "E 01:39" again at
  the script's closing CALL 0x2E10. Talonius' Curse (read only): EclInflictDamage clears the line; neither DAMAGE nor
  the rest of the script sets any of EclCall's refresh flags. Ours (chat 115's Pool model) let a DAMAGE page count as a
  pending refresh. **Fix:** rule `damage_sets_no_redraw` (content/curse/ecl.json; `ecl_vm.gd` `dirty_from_damage`):
  in Curse a refresh pending only from a DAMAGE page keeps the blanked line. Pool unchanged. The other Curse checks with
  a DAMAGE page (741, 757, 773, 774, 815) give the same frames as before the change.

## Chat 218: checks 847, 848 (Curse: REST's Left / Right; a dual-class human past his old level); the shop's screen seen; DOESN'T QUALIFY's pause fixed; 849 (Tilverton's royal guards)

- **Check 847 (Curse 4:37; input):** `fx/s` (845's start), steps `E R Right A Left Left A R`, 25 waits, `E` (lab
  `data/c218/ck238`). The original (Talonius' Curse gametime.pas CampRestMenu, read only, agrees): REST's field starts
  on MINS (its digits white on row 17); Right moves it right and wraps (MINS -> DAYS -> HOURS), Left back; neither
  moves the lit word; A after Right adds a day, after Left Left an hour: 01:01:00, rested. Escape goes back to the camp
  menu with REST lit; the next REST starts at 00:00:00 on MINS (lab `rl/`: the original's `a*`-`c*`, ours' `w0`-`w8`,
  every frame equal but the picture's fire). MATCH at once; ours had it (`camp_screen.gd` `_field`). Seen equal.
- **Check 848 (Curse 2:1, Tilverton's hall; game state):** `dual/s` (`dual/mk.py`: 690's start with MATHEW a changed
  magic-user 9, old fighter 9, level at the change 9, mask 0x01, 300,000 XP), the dice 11111111, 690's path, T Y on
  MATHEW: A LEVEL 10 MAGIC-USER, his spell (KNOCK lit, the list's last), BEGIN (lab `data/c218/ck239`, the first look
  `dual/o1`). The original: the fighter counts again: base THAC0 44 -> 48, attacks 2 -> 3 (+0x11C), mask 0x01 -> 0x09;
  saves 13 11 9 13 10 (magic-user 10's: the earlier class doesn't help them); slots 4 4 3 2 2; HP 49 -> 56. MATCH at once,
  every frame equal but the mini-map. Seen equal (curse-changes: "the earlier class counting again" closed).
- **The shop's screen (frames only, chk9057):** Tilverton's Weaponers of Cormyr from 698's start (`Up Y B N E E Enter`,
  lab `data/c218/chk9057`): the shop's menu, BUY's two pages and back equal DOSBox cell for cell (the portrait, row 15's
  place line); the walking frames differ only by the QoL mini-map (and SEARCH above it, P78). Hap's store (771's start,
  lab `shop218`) on today's main: the same. Seen equal (curse-changes item 6's "not yet seen" closed).
- **Check 849 (Curse 2:1, Tilverton; game state and text; main path):** 676's start (1,7 W), the dice 11111111: Right,
  Up: the Temple of Gond's service (event 21 at 1,6: three pages, the facing set W), Right Up, then north by 4,7-4,1
  (two crowd rumours, the street's on-move draws), west to 2,1 (a third), Up: YOU ENCOUNTER A GROUP OF ROYAL GUARDS ... THEY SEND YOU
  BACK. YOU MOVE AWAY. (event 17, the first pass: [4A04] + 1, back to 2,1). MATCH at once; frames equal but SEARCH
  above the mini-map (P78). Events 21 and 17 were gaps in chat 202's route map (lab `data/c218/ck240`, the walk `gp/`).
- **DOESN'T QUALIFY (frames only, chk9058; text timing; Curse, Tilverton's hall): a difference, fixed.** `dq/s`
  (`dq/mk.py`: 690's start with MATHEW, paladin 5, at Wisdom 14, under the 15 his class needs), the hall, H: the
  original shows "MATHEW DOESN'T QUALIFY." red on white from column 0, black after (row 24 equal to ours' cell for
  cell), then CHOOSE A FUNCTION; polled every ~15 ms (`dq/poll2.py`), the note is gone 0.12-0.15 s after the key in
  four runs (the first read lands ~0.115 s in). Talonius' Curse (read only): PrintAndPause, gameDelay x 100 ms, as ADD's
  notes; ours held Pool's 0.225 s a speed step (0.9 s at 4), now 0.1 (game.json class_change.pause_per_speed;
  `party_menu.gd`). Code's 0.4 s at speed 4 against DOSBox's ~0.1 s: kept by the Lead's 2026-12-05 12:18 rule
  (docs/known-differences.md, OOPS!'s line).

## Chat 217: checks 845, 846 (Curse: the camp's REST menu; camp casts of 69 and 88); an interrupted REST and FIX seen

- **Check 845 (Curse 4:37):** `fx/s` (check 841's start: four members at 1 HP), steps `E R D A A R`, waits, `E`
  (lab `data/c217/ck236`). The original: REST's menu is Curse's own, REST DAYS HOURS MINS ADD SUBTRACT EXIT with
  single spaces (columns 0 5 10 16 21 25 34), hot keys R D H M A S E, the lit word in inverse (resting too); D A A
  sets 02:00:00 and the party rests two days (THE WHOLE PARTY IS HEALED each day: every HP +2). Main before: DIFFERS
  (ours had Pool's menu, INC DEC with DAYS on Y: D was DEC, A nothing, so no rest: the clock's day 24 for 26). Fixed
  (game.json `camp_rest.menu`, `camp_screen.gd` `_rest_table`); MATCH, and row 24 equal cell for cell at the menu (lab
  `data/c217/ri` a2/a3 against vs0/vs1; the picture's fire differs by its animation frame). Input and display; Curse
  main path (every rest).
- **An interrupted REST (seen, no check: it ends in a fight):** Dagger Falls' street (ECL4.37's on rest: 10% every 30
  rest steps; chat 216's "never interrupts" was the manor's luck), from the same start, `E R D A A R` (2 days, unbroken),
  then `R D A A A R`: the original (lab `ri/c03`, a second run after `b1`/`b2`) shows REST TIME 00:17:30 and YOUR
  REPOSE IS SUDDENLY INTERRUPTED! on row 19, then 16:05 and YOU ARE ATTACKED BY FIGHTERS AND MAGES. (ECL4.37 920F's
  roll), then the fight. Ours after the fix (`ri/win.log`): the same clock, the same HP (ALWYN 14, the four 5, ALIAS
  47) and encounter. Game state equal; the line's frame not caught in ours (its 0.1 s).
- **An interrupted FIX (seen, no check):** the same start, dice **22222222** (11111111 to 55555555 tried: the first to
  interrupt), `E F`: the original (lab `data/c217/rf`, f_a-f23) goes straight to 12:05 (the first roll, 30 steps =
  2:30) and YOU ARE ATTACKED BY OTYUGHS!, nobody healed (ALWYN 10, the four 1); the line not caught at 0.12 s grabs.
  Ours (`rf/win.log`): 12:05, the same HP, OTYUGHS. Game state equal; Curse main path (camp_fix.gd's interrupted branch).
- **Check 846 (Curse 4:37):** `pg/s` (`fx/s` with ALWYN's memorized only 69 Protection from Evil 10' Radius, NESSA's
  only 88 Minor Globe of Invulnerability), steps `E M C Enter Enter E End End End M C Enter E E` (lab `data/c217/ck237`):
  69 asks WHOM (ALWYN on himself), 88 none (on the caster). The original: ALWYN's .FX gains effect 0x2D, NESSA's 0x3F
  (63, the globe) for 9; both lists empty. Ours: MATCH, no change (the table's effects, as chat 216 expected). Game
  state; Curse main path (camp casts).
- **STOP RESTING? (seen equal):** `fx/s`, `E R D` then `A` x 8 (08:00:00), `R` and `x` at once (lab `data/c217/sr`):
  the original and ours both rest one day (HP +1, 07:00:00 left) and show STOP RESTING? YES NO with NO lit inverse:
  equal but the fire's frame.
- **The overland screen (seen equal):** check 705's start at Voonlar (lab `data/c217/ov`): the map, ENTER CITY
  JOURNEY ON CAMP SEARCH AREA, J and Enter's TRAIL WILDERNESS EXIT: three frames equal cell for cell.

## Chat 216: checks 841, 843, 844 (Curse: camp FIX by Curse's rules; Remove Curse outside fights)

- **Check 841 (Curse 4:37):** `fx/s` (lab `data/c216/fx`: s826 with GARRET, NESSA, DURGIN, FAELAR at 1 HP (+0x1A4);
  ALWYN 10/64, ALIAS 43/48: 277 short; clerics ALWYN and TOMAS with slots 6 6 3 2 1 and Cure Light / Serious
  memorized), steps `E F` (FIX), waits, `E`. The original: the clock 10:45 on (645 minutes: 360 + 6 x 15 + 2 x 60 +
  75; the budget 224 is under 277, no shortening), ALWYN and GARRET full, NESSA 1 -> 35, DURGIN and FAELAR still 1
  (the pool spent in party order). Main before the fix: DIFFERS (Pool's QoL FIX: the clock and the HP). Fixed
  (`scripts/game/camp_fix.gd`); MATCH, dice for dice. Game state; Curse main path (FIX in every camp).
- **Check 843 (Curse 4:37):** `fx2/s` (s826 with GARRET, member 3 after the cleric TOMAS, unconscious: +0x195 4,
  +0x1A4 0, +0x10D 0 as the Player's unconscious records): 149 short. The original: 5:25 (645 div 2: the budget 329
  counts GARRET with TOMAS's times, the original never clearing them; without the quirk 224 div 149 = 1, 10:45),
  everyone full, **GARRET at 90 of 90 still UNCONSCIOUS** (original-bugs C15; ours as the original with ORIGINAL'S
  BUGS on, woken off). MATCH. Game state; Curse main path. **Check 842** is the same made before +0x10D was set
  (a poke, not whole): held, never sealed.
- **Check 844 (Curse 4:37):** `rc/s` (s826 with ALWYN's memorized only 43 Remove Curse, NESSA's only 89 (the
  magic-user's), GARRET's readied Shield (item 0) and Banded Mail (item 5) cursed, byte 54 = 1), steps `E M C Enter
  End End Enter` (ALWYN on GARRET), `E End End End M C Enter Home Enter` (NESSA on GARRET), `E E`. The original: the
  Shield unreadied with its curse byte kept, the mail still readied and cursed (NESSA's 89 found the Shield again).
  Main before: DIFFERS (Pool's: the Shield's byte cleared, still readied; 89 nothing). Fixed (`spell_caster.gd`
  `_curse_remove_curse`, game.json `camp_spells` 43, 89); MATCH. Game state; Curse main path (cursed items).
- **The rest's interruption line in Curse** (code and Curse's GAME.OVR string, not filmed: Dagger Falls' manor never
  interrupts): YOUR REPOSE IS SUDDENLY INTERRUPTED! and PauseOnly's game speed x 0.1 s. Text; Curse main path.

## Chat 215: checks 833-835, 840 (Curse: a ranger's camp casting; the attack level at a class change; an "of Holding" item; a Player's save loaded and saved)

- **Check 833 (Curse 4:37):** `rg/s` (lab `data/c215/rg`: s826 with GARRET made a human ranger 10: +0x75 4, +0x109..
  `0 0 0 0 10 0 0 0`, mask +0x12B 0x40, base THAC0 +0x73 49 and THAC0 +0x199 55, memorized 19 Shield and 80
  Invisibility to Animals at the end of +0x1E..0x71, both known, slots druid 1, magic-user 1), steps `E End End M C Enter
  Enter Home Enter E E` (GARRET, MAGIC, CAST: the light on the last spell, INVISIBILITY TO ANIMALS on himself, then
  SHIELD; with the last spell cast the MAGIC menu comes back). The original: CHRDATF3.FX `45 0d00 03` (effect 69, 13
  rounds, strength 3) and `11 0a00 02` (effect 17, 10, strength 2): GetCasterLevel's ranger less 7 (druid) and less 8
  (magic-user). MATCH on main; sealed (no fix). The check's keys have six more waits after SHIELD: ours' spell text at
  speed 4 runs longer than the lab original's, and the two E typed during it fold into one (the get-key's burst rule).
  A first start with the fighter's base THAC0 48 left: the original wrote 49 back (ranger 10's), so the start carries 49.
  Game state; Curse, new area (no ranger 8+ in the party yet).
- **Check 834 (Curse 2:1):** check 689's start with MATHEW made a human fighter 9 (+0xDD 9, base THAC0 48, saves as
  GARRET's), into Tilverton's hall: HUMAN CHANGE CLASSES lists MAGIC-USER only; S, BEGIN, ENCAMP SAVE. The original:
  class 5, MU 1, old fighter 9, level at change 9, base THAC0 40, **+0xDD still 9** (no RecalcStats before the save;
  Curse works it out at a load and a fight's start). MATCH on main; sealed (no fix). Game state; Curse main path (the
  hall).
- **Check 835 (Curse 4:37):** `hold/s` (s826 with GARRET's readied Shield, item 0 of CHRDATF3.SWG, given name part 186
  at byte 47: Pool's NAME_HOLDING), load and ENCAMP SAVE. The original's load stays 1755 (Pool's Bag of Holding would
  take it to his readied weight, 515); a second look from a start with the load poked to 1000 saves 1755 (Curse works
  the load out again at a load, and the item takes nothing off). MATCH on main; sealed. Game state; new area.
- **The Player's Curse route saves through ours (lab `data/c215/sweep`):** all 280 Curse saves in
  `~/gbr/player_lab/.lab/player/saves/p2start` (422-byte records, p100-p130) loaded by `probe_save.gd` (each under its
  own letter: the save names its members' files) and saved again with ours' SAVE: 280 of 280 load and save, no script
  error. A byte round trip of seven of them (`rt.sh`, `rt/`): only the in-memory pointers (the items' links, the .FX
  next words), the names' leftover bytes from 0x321F, the letter and 0x3206, and a few script cells the save path
  without a camp leaves (0x6DD2-0x6DD3 the rest period and chance, 0x6DC6 morale, 0x6E79 scratch).
- **Check 840 (Curse 3:0):** the Player's `p101r1_r_altar_door` (slot H, set 3; 0x6DD2 1, 0x6DD3 100), load, ENCAMP,
  SAVE F. The original keeps the rest cells and writes morale 0x6DC6 0x4B -> 0x50 at the load; ours the same. MATCH on
  main; sealed. (Check numbers: Combat Chat 123 took 836-837 meanwhile; main jumped to 840.)
- **Found by reading, not fixed (Combat's):** ours' sweep caps by the current fighter level only; the original's attack
  level adds the old fighter level once the earlier class counts again, so a dual-class human above its old fighter
  level sweeps up to that level there, 1 in ours. Board request to Combat; docs/known-differences.md. Game state; new
  area.

## Chat 214: checks 831-832 (Curse's camp Neutralize Poison and Cure Critical Wounds)

- **Check 831 (Curse 4:37):** `np/s` (lab `data/c214/np`: s826 with TOMAS's memorized 76 (byte 0x71) made 71, sorted
  order kept; NESSA poisoned and dead: CHRDATF4.FX one 9-byte record `37 0000 ff 00 00000000`, effect 55, as the
  original's AddEffect(POISONED, 0, 255); +0x195 6, +0x196 0, +0x1A4 0), steps `E End M C Home Enter End End Enter E E E`
  (ENCAMP, TOMAS, MAGIC, CAST, NEUTRALIZE POISON (the light starts on the last spell, CURE CRITICAL WOUNDS), NESSA). The
  original: NESSA OKAY, +0x196 1, 1 HP, her .FX gone, TOMAS's 67 cleared. MATCH on main (chat 212's handler). Game state;
  Curse main path. Frames: the campfire only.
- **Check 832 (Curse 4:37):** the same start, TOMAS's Cure Critical Wounds on ALWYN (Home from the caster): 10 -> 20 HP
  (3d8 + 3). MATCH on main. Sealed with 831 (no fix needed).
- In DOSBox a second `pl.py do` after ckorig.sh's run loses the menu state (the keys land elsewhere: Bless was cast); run
  a look's keys in one ckorig.sh call.

## Chat 213: checks 827-829 (Curse's Raise Dead and Restoration outside fights)

- **Check 827 (Curse 4:37, fixed):** `rd/s` (lab `data/c213/rd`: s826 with ALWYN's and TOMAS's memorized 76 made 75,
  Raise Dead; GARRET and FAELAR dead: +0x195 6, +0x196 0, +0x1A4 0), steps `E End M C Enter End Enter E E E` (ENCAMP,
  TOMAS, MAGIC, CAST, RAISE DEAD (lit: the last), GARRET (the WHOM light starts on the caster; End / Home move it, Down
  doesn't)). The original (two runs): GARRET OKAY, CON 16 -> 15, 1 of 70 HP (from 90 max: rolled 68 + the CON bonus
  for the levels past levelAtChange 7); ours had no Curse handler (GARRET stayed dead: DIFFERS, HP 1 / 0). Fixed:
  game.json `camp_spells` 75 -> `SpellCaster._curse_raise_dead`. Game state; Curse main path. Frames: the campfire only.
- **Check 828 (Curse 4:37):** the same start, ALWYN's Raise Dead on FAELAR (an elf): nothing, the spell spent. MATCH
  (before the fix too: ours did nothing for anyone).
- **Check 829 (Curse 4:37):** `rst/s` (s826 with NESSA's clerical scroll copied to ALWYN, first spell made 56; GARRET
  drained by hand to fighter 8, drained 1 / 10 HP, XP 200,000); steps `E V I End x16 R U Home Home Enter End End Enter
  E E E` (the scroll must be readied before USE: "Must be Readied"). The original: fighter 9, 90 of 90 HP, XP 250,001,
  drained 0 / 0. MATCH on main already (the scroll path's LevelDrain.restore). Its start holds 17 items (Curse's cap is
  16: AddItem, money.pas), so ours' list (16 rows) hides the 17th where the original shows it: a test artifact, not a
  difference. Restoration is cleric level 7 in Curse's table: no cleric memorizes it, a scroll is the only way.

## Chat 212: check 826 (Curse's camp Cure Serious Wounds); a Charm Monsters save for Combat

- **Check 826 (Curse 4:37, fixed):** `s826` (lab `data/c212/s826`: `charm/F`, Dagger Falls' manor facing the minotaurs'
  door, ALWYN's HP poked 64 -> 10), steps `E M C Home Enter Enter E E E` (ENCAMP, MAGIC, CAST, CURE SERIOUS WOUNDS, on
  ALWYN). The original healed him 10 -> 26 (2d8 + 1); ours ran Pool's 58 (Keoghtom's Ointment, 1d4 + 8, "IS HEALED"):
  Curse's 58, 67 (Neutralize Poison: ours ran Pool's Manual of Bodily Health) and 71 now run Curse's handlers
  (game.json `camp_spells`). Game state; Curse main path. MATCH with the fix; frames: the list after the cast keeps its
  light in the original (a ready edit to Combat, `ck221/cast_keeps_light.diff`; with it all frames equal but the
  campfire).
- **For Combat 120's (5):** `charm/F` (the original's save: check 830's party, ALIAS the NPC as member 7, NESSA with
  Charm Monsters; `Up B` from it: the minotaurs' fight).

## Chat 211: no check (Curse's camp screens and Pool's spell lists against DOSBox; a ready edit to Combat)

- **Seen equal (cell for cell, `add/cmp.py`):** Curse's camp CAST lists (LEDERA, SHARA, spells poked) and SCRIBE's list
  (FAELAR's two MU scrolls), each opening on its last spell (MenuVertical's index -1 wraps to the end); Pool's learn page
  after Combat's knots (588's walk, all of chat 156's `l0`-`l4`); Curse's intro times headless (5/10/10/10 s).
- **Found (a ready edit to Combat, `data/c211/ck217/curse_display_spells.diff`; fast set 445/445 with it):** (1) Curse's
  DISPLAY is a vertical menu (no title, rows 4-22, a lit blank first, names never lit, Home / End wrap); (2) Curse's VIEW
  SPELLS page lights its last spell and EXIT in inverse; (3) both games' spell lists ignore Up / Down (the Lead decides
  match or QoL). A check for (3) can follow the Lead's ruling and the fix (check 311's start: E End End End M M Up Enter).

## Chat 210: frames-only chk9056 (Curse 5.53: the drow rear guard's story draw); P174 at MU 7 and 9; Pool's learn page

- **chk9056 (none found; frames only):** `city53a`, dice **0A0B0C0D**, steps `wait S Enter Enter S Up Enter Up Enter Up
  Enter Up Enter Up wait wait wait Enter` (lab `data/c210/ck216`, the original by ckorig.sh, 10 frames): the wounded
  man at 6,5, quiet steps to 1,8 and the dead end 0,8 W, the second wall bump: THE DROW TURN TOWARD YOU ... (ECL5.53
  A43F, [4A21] = 2), Enter: the rear guard's fight, its first screen. All frames equal but the mini-map (and, while it
  shows, SEARCH on row 14: P78's QoL layout). No end save (a fight): the later stories ([4A21] 3-5) need a won drow fight
  (Combat). Second look: chat 209's run of ours drew the story at the same bump.
- **P174's second look (none found):** Curse's learn list after Combat's 49aa81ea equals the original cell for cell at
  magic-user 7 (`data/c210/p174` b03/b04 against ms03/ms04) and at 9 (`s9`/`g9`: LEDERA level 8, 135,001 XP; the
  original's two pages c03/c04, 5TH LEVEL CLOUD KILL .. HOLD MONSTERS on page 2; ours ns03-ns05).
- **Pool's learn page (display; Pool main path; ready edit to Combat):** check 588's walk (DARKSTAR, `data/c156/smuL`)
  in ours against chat 156's DOSBox frames `l0`-`l4`: the original knots the title's rope at 0,2 and 39,2 as Curse's;
  ours leaves them out in Pool (49aa81ea put them behind inverse_highlight). `data/c210/pl588/knots_pool.diff`: all
  five frames equal with it.

## Chat 208: 822-825 (Curse: 5.53's search draws: the wounded man, the note, the drawings; a wall bump draws)

Each against DOSBox, the original's side by `data/c208/mk.sh` (now with `DICE=<hex>`: ckorig.sh and steps.py take
the dice from it, 11111111 by default). 5.53's on-search entry (ECL5.53 86B2) runs on every step in the cave: the
chance 10 (5 on a square flagged >= 192), x3 searching; under it, half the draws go to the story (8A7E by the cave,
[4A21] counting: the wounded man, then the others), half to YOU SPOT MONSTERS; above it, searching, a 50 roll for
YOU FEEL A BREATH OF FRESH AIR. DO YOU WANT TO EXIT?
- **822 (none found):** `city53a`, dice **22222222**: S (search on) at 7,5, a step to 6,5: YOU FIND A WOUNDED MAN
  (picture 50, 09:37), back east: the fresh-air question, NO. MATCH; the original filmed at both (ck212 `o5`, `o9`,
  `o10`). With 11111111 no walk of ~20 draws met a story or monsters (fresh air only).
- **823 (none found):** `city53a`, dice 11111111: fresh air at 1,8, NO, into the dead end 0,8 W and bumps: **a bump
  into a wall draws too, in both** (the original filmed bump by bump, ck211 `g5`-`g16`: the question after the third
  bump, again after the next); NO each time. MATCH.
- **824, 825 (none found):** dice 22222222, S at the entry and one step: `city53b` (the dark pit, 3,7 -> 3,6 N): YOU
  COME UPON A NOTE ...; `city53c` (the twisting cavern, 2,3 -> 2,2 N): ... SOME CRUDE DRAWINGS SHOWING OWL BEARS ...;
  Enter back to the walk. MATCH; the original filmed at each (ck214, ck215 `o5`, `o6`). Not yet: the altar and the
  later stories ([4A21] 3-5), the monsters' draw (Combat's).
- Ours' **N in walk mode** is a debug key (it moves the clock 09:47 -> 20:00 -> 08:00): keep it out of walk-mode
  steps in checks.

## Chat 207: 818-821 (Curse: Hap's wilderness caves 5.53, its three entries and its exit); P174 seen in DOSBox

Each against DOSBox (dice 11111111), the original's side by `data/c207/mk.sh`; frames by `scr.sh`.
- **Starts:** `city53a`, `city53b` (city5 with [4C9B] = [4C9C] = 1 / 2 at bytes 0x337 / 0x339 and the 1.81 travel
  script's SEARCH AREA patched in the save's image at 0x8478: WRITE 3 -> 5 at [7F12], NEW_ECL 21 -> 53, as 1.80's own
  0x8655 path); `city53c` (the same with 8, and 1.81's `COMPARE [4C9B], 6` at 0x824C made 8: 1.81 sends only
  locations up to 6 to 0x8478). 5.53's init picks the cave by location (1: A DANK CAVERN at 2,8 W; 2: A DARK PIT and
  8: A TWISTING CAVERN, both 2,4 N), then the torn-up party's text.
- **818 (game state; Curse, new area; fixed):** `city53a`: the entry, then 13 moves through the maze's doors (7,5,
  6,5, 2,8 ...). The original's first walking view after the texts is already another square: 5.53's on-move runs
  straight after the init (Talonius' Curse eclvm.pas NewEclDone: entries 5, then 1 and 2; read only) and, the party
  facing a maze door (wall type 15), sends it through by the event's table (ECL5.53 84CF: 0xC04B / 0xC04C, CALL
  0x2E10) to 7,5 W. Ours ran the on-move too but its arrival then wrote the init's square back before the square's
  event (main.gd `_arrival_event`): the party stayed at 2,8 and the maze ran on from the wrong square. Fixed: the
  arrival takes the square the on-move left. MATCH; 16 frames equal but the mini-map; DIFFERS on origin/main.
- **819, 820 (the same fix):** `city53b` (the dark pit: moved to 3,7 at once) and `city53c` (the twisting cavern:
  2,3), 10 moves each. MATCH, 14 frames each equal but the mini-map; both DIFFER on origin/main.
- **821 (none found after 818's fix):** `city53a`: the entry, E, a step through the door to 2,8 E, a step: YOU ARE
  ABOUT TO LEAVE. DO YOU WANT TO? NO (the move refused), the step again, YES: no drow items, NEW_ECL 80, Shadowdale's
  location menu (OVER=1). MATCH; frames equal but the overland marker's blink.
- **P174's look (display; Curse main path):** chat 186's Tilverton start (`data/c186/tr2/s`) with LEDERA a single-class
  magic-user 6 with 60,001 XP (`data/c207/p174/mk.py`), TRAIN: the original's list and ours equal (levels 1-3, NEXT,
  4th level CHARM MONSTERS .. REMOVE CURSE on page 2). Found: the original draws the lit spell in inverse and knots the
  title's rope at columns 0 and 39 (two grabs, two pages; its learn list is the MEMORIZE menu, Talonius' Curse
  magic.pas SpellSelection, read only). party_menu.gd is Combat's: a ready edit (`p174/learn_inverse.diff`; both pages
  then equal) on the board. The Wizard's Tower 5.51: every roof choice fights (Combat's).

## Chat 206: 815-817 (Curse: 4.34's teleporter and the elf's pouch; 4.37 Dagger Falls' magic shop and the manor)

Each against DOSBox (dice 11111111), the original's side by `data/c206/mk.sh`; frames by `scr.sh`.
- **The gryphons' flag settled:** Curse's first bank is 0x4B00-0x4EFF (Talonius' Curse eclmenu.pas GbvmZone, read
  only), so a Curse ECL address [a] is save byte 1 + 2 x (a - 0x4B00): [4C05] is byte 0x20B (chat 205 poked 0x60B,
  which is [4E05]; the lab's `curse/ECL*.txt` print Curse's own addresses, ours' tools/dis.gd dumps the engine's,
  where 0x4900 stands for 0x4B00). `gryph2`: 741's start with byte 0x20B |= 32: no gryphons at 0,6.
- **815 (display; Curse, new area; fixed):** `gryph2`, pathkeys' 39 steps to 0,0: A GUT WRENCHING JERK, the blur,
  SLAMMED AGAINST A WALL (NESSA 9), 13,1 W: the elf fighter's remains, EXAMINE, PICK UP POUCH, DURGIN finds and
  removes the gas trap, the map (journal 59), 2141 XP each, VIEW, EXIT, EXIT, NO (leave the rest). MATCH. Frames,
  three differences, all fixed: (1) after the map the script clears [4BFB] and calls the refresh: the original keeps
  "W 17:31" until the next turn ("13,1 S"), ours showed "13,1 W" at once (its refresh CALL redraws only with a redraw
  pending: EclVM.draw_dirty / place_hold); (2) the hit line stays white under the script's PRESS menu after DAMAGE
  (ours green); (3) back from VIEW the treasure menu lights SHARE (the shared highlight at EXIT's place), ours kept
  VIEW lit until a key (treasure_screen.gd). After: every frame equal but the mini-map.
- **816 (display; Curse, new area; fixed):** `city3d`: city5 with [4C9B] = [4C9C] = 3 (bytes 0x337, 0x339) and the
  1.81 travel script's SEARCH AREA patched in the save's script image (0x8478's WRITE 3 -> 4 at [7F12], NEW_ECL 21 ->
  37: 1.80's own Dagger Falls path, 0x8665; no save stands on 1.80's map): YOU DISCOVER A SMALL MAGIC SHOP, SHOP,
  BUY's list, EXIT, EXIT, the Mulmaster rumour, RETURN TO DAGGER FALLS (the location menu); OVER=1. MATCH. Found:
  the original keeps the travel script's CLEAR_BOX line "7,15 E 09:27" through 4.37's init (Curse's arrival redraw
  wants a member-list pick, which CLEAR_BOX clears: eclvm.pas EclLoadFiles); ours drew "E 09:27". Fixed; the shop
  draws it anew. After: equal but the overland marker's blink phase.
- **817 (none found):** `city3d`: EXPLORE (THE FOYER OF THE MANOR, 3,0 S), the locked door PICKed, south to 3,2,
  turns and a bump; equal but the marker's blink.
- **Not reached:** 4.35's court (needs a lost street fight: [4CE4] = 255 from 4.32's 842D/848F; a fight, Combat's);
  Dagger Falls' fights (the pets, the priest, the medusae, the beholders: Combat's).

## Chat 205: 811-814 (Curse: MEMORIZE to the 5th level; 6.69 Hillsfar's SEARCH AREA; 6.64 the glen); the desk's P169-P173: MODIFY, the pending list, the areas' names

**Desk items (Jeremy playing Curse).** Each against DOSBox; lab `data/c205/p170`, `p169`, `p171`, `p173`.
- **MODIFY CHARACTER (P170's look; a difference: input, Curse main path; fixed):** the original's MODIFY opened for
  MATHEW at 25000 (no portrait, as P170 expected); ours refused every character with experience (Pool's rule). Curse's
  (Talonius' Curse chargen.pas ModifyCharacterMenu, HpMinimum, HpMaximum, ClassConAdj, read only): experience 0, 8333,
  12500 or 25000 and no change of class; eight rows (the name the eighth); **End / Home move, Up / Down do nothing**
  (DOSBox: Down left STR lit, End lit INT); typing on the name row overwrites (XATHEW). Ours' frames (the page, INT 18,
  HP 50 lit, the name row, XATHEW) equal the original's pixel for pixel; a KEEP (INT 18, CON 15, CHA 18) saved to F:
  the six records equal but the runtime pointers (0xF2-0xF5, 0x189-0x18C); the rolled HP 0x12C 44 in both. The WIS
  row's slot reset left after EXIT: original-bugs C14. Up / Down kept as row moves (QoL).
- **The pending list (P169's film; display, Curse main path; fixed):** TOMAS (cleric 9, 6 6 3 2 1) picking BLESS x6,
  FIND TRAPS x6, CAUSE BLINDNESS x3, POISON x2, FLAME STRIKE: the original lists " *BLESS (6)" ... on one page
  (AddSpellToList), then asks MEMORIZE THESE SPELLS? YES NO. Ours listed each copy.
- **The 4th and 5th spell levels (game state, Curse main path; fixed):** ours' CAN MEMORIZE showed 6 6 3 and offered
  levels 1-3 only (the engine's three levels; Curse's spells 58-100 past its 56-entry book). Now levels 4-5 come from the
  game record (slots at 0x12D, known spells at 0x79), the memory holds 84. **811** (leave camp after the picks: the
  original drops them, MATCH) and **812** (save from the camp menu: the picks saved with the pending bit; before the
  fix DIFFERS: ours lacked POISON x2 and FLAME STRIKE; after, MATCH); the memorize pages and the pending list equal
  the original's frames; frames 4-5 differ only in the campfire's sparks (timing).
- **P171 (display, Curse, ours' addition):** the automap's title came from Pool's old short table (block 1: BUCCANEER
  BASE). Curse's own `content/curse/areas.json`; the old table only for Pool.
- **P173 (none found):** the original Curse keeps AREA CAST VIEW ENCAMP SEARCH LOOK on row 24 while a square's text
  types (DOSBox `p173/u00.png`, check 677's start, Tilverton's crossroads: "YOU HEAR, 'THE WOMAN IN THE GREE" typing);
  second look, the reconstruction: EclPrint never touches row 24 (the PRESS ENTER prompt replaces it). Ours the same
  (Pool's: chat 117).

- **813 (none found):** 6.69 from `city11` (city5's start with [4A9B] and [4A9C] = 11: bytes 0x337, 0x339): SEARCH
  AREA, YOU HAVE FOUND AN EERIE BLOCK OF RUINS, nine steps with turns (no event under 11111111); frames equal but the
  mini-map.
- **814 (none found):** 6.64 from 745's start (13,14 S): the knights (WAIT, ADVANCE, PARLAY), back, then north past
  12,10 (event 19) to 12,8; the next step: AS YOU ENTER, SPIDERS COME OUT OF THE SOLID WALLS (a fight: to Combat).
- **4.34's teleporter (not reached):** from 741's start the only way to 0,0 passes 0,6, the gryphons' placed fight
  ([4C05] bit 32, ECL4.34 8E06); 741's start with byte 0x60B |= 32 (`gryph`) still met them: not settled (Combat asked
  for a won save; or read the cell live).

## Chat 204: 774-789, 810 (Curse: Yulash 3.16, the commander, the garrison's squares, the checkpoints, the town's south; 3.21 from Voonlar's and Phlan's edges); Curse's window reads the race; the arrival's place line after a refresh

**Yulash (3.16), on from 773:** the step event's ON_GOTO at 9AF7 (value v jumps to its v-th address; `evmap.gd`'s grid
in the lab README). The SNEAK IN corridor (0,6 to 2,6) leads only through the checkpoint at 3,6, and the waiting room
(0,3) only out over the troops' square (1,3): past the garrison, [4A42] is 1 (the commander pleased) or 255 (he was
killed: a fight). From 774's end with [4A42] = 1 the signs print and the checkpoints wave the party through; the
signs' ATTEMPT TO SNEAK PAST / MOVE NORMALLY menu shows only with [4A42] = 255 (made to order, `data/c204/cmdead`:
save byte 0x285). Value 1's menu (1,6) writes [4A09] = 0 whatever is picked (9E4E), so the SNEAK IN corridor's
checkpoint always says HALT. Saves equal byte for byte; frames equal but ours' mini-map (and, with a two-digit x, the
place line's time a row up beside it: main chat 118's layout, QoL).
- **774 (none found):** 716's start, SNEAK IN, 1,6's sign (A), the checkpoint's HALT, PARLAY, GO WITH GUARDS (the walk,
  [4A00] = 3), the waiting room (0,3 E), Up: TROOPS COME BURSTING OUT ..., LET THEM GO ('WHY'D YOU LET THEM GO? ...'),
  the commander, NICE: I SEE YOU HAVE ONE OF THE SWANMAYS ..., YOU HAVE PLEASED THE COMMANDER (journal 22), the side
  door: 2,5 E. (Frame 10, the original's walk at 1 s mid-way: ours' replay shoots once the engine is idle.)
- **775 (none found):** 774's end: 3,5 from the west (value 27: nothing unless the last square was 4,5), the
  checkpoint from the north and back from the south (THE GUARDS WAVE YOU THROUGH), 3,8's sign from the south (NORTH).
- **776 (none found):** the mess hall (3,1): YES twice (TAVERN TALE 15, then another; no coins taken: the script has no
  payment op), NO: back to 3,2 facing W ([4A00]), the THEN YOU MUST LEAVE text cleared at once; 2,2's wall west.
- **777 (none found):** made to order (`cmdead`, [4A42] = 255): 3,8's sign, ATTEMPT TO SNEAK PAST, the checkpoint: A RED
  PLUME GUARD LOOKS UP (RUN AWAY / FIGHT / WAIT), WAIT: SO, TRYING TO SNEAK PAST US, HUH?, the guard, RUN AWAY (3,7 W);
  the sign again, MOVE NORMALLY: HALT, RUN AWAY.
- **778 (none found):** made to order (`cpgone`: 775's end, [4A34] = 255, byte 0x269): the deserted checkpoint (9F19)
  three times, then A BAND OF RED PLUME GUARDS SALUTE YOU AND PASS ON BY (RANDOM over 75, [4A42] = 1).
- **779 (none found):** `cmdead`: 5,6's sign from the east (WEST), SNEAK PAST, the checkpoint's guard twice, RUN AWAY.
- **780 (none found):** 775's end south: the locked door at 4,8 E (PICK), 5,12's DESTROYED CHECKPOINT (its text stays
  after Enter: the script EXITs with no redraw), 6,12's deserters (ENCOUNTER_MENU at middle distance), FLEE: 5,12 W.
  (A first try had walking-view letters after an encounter that didn't come: ours' lab-only N key moved the clock.
  Not a difference: the test keys answer only in debug builds.)
- **781 (none found):** the door at 5,10 E (PICK), 6,10's looters: ADVANCE, PARLAY, NICE (journal 34), LET THEM GO: AFTER
  THEY LEAVE, DURGIN NOTICES THAT HIS PURSE IS CONSIDERABLY LIGHTER (ROB 0, 20, 0).
- **782 (none found):** doors at 7,9 and 8,9 (PICK), 9,10's weak walls: DURGIN NOTICES ... LEADS YOU PAST THEM (B4D3).
- **783 (none found):** a door at 8,11, on to 13,12; 13,13's sign (SOUTH), the south checkpoint (13,15) waves the party
  through, 11,15's sign from the west (EAST).
- **784: a difference (game state; Yulash, Curse main path), fixed:** 8,15's sinkhole (value 30): the original's
  DURGIN NOTICES A POSSIBLE SINKHOLE; ours' party fell (THE GROUND SUDDENLY COLLAPSES ...). The notice routine (B4D3)
  gives each member +1 for [6B72] = 1 (a dwarf) and +1 for [6BA7] over 0, then 50% or 75%: ours' draws were the
  original's (tplog: one d100 a member, DURGIN's 71), but ours read [6B72] as 0. Curse's character window reads the
  race at 0x72 (Talonius' Curse SpecialReadZ1, read only); Pool's has no case for it. Rule `window_reads_race`
  (content/curse/ecl.json). Also read in 2.3 and 2.4 (elves and half-elves, race 2 / 4). Curse's other window fields
  Pool lacks (0x15, 0xC9, 0xD6, 0xE4) are listed in known-differences, to check when the pass reaches 5.50, 5.51, 1.80.
- Not covered: value 7 (15,15) and 9-10 (11,2 sign, 11,1 checkpoint) are not reached from the garrison's side (the
  town's other entries); 11 (the shambling mounds), 13-16 (Zhentil marauders), 37's fight and the troops' FIGHT are
  fights (to Combat when Combat takes Yulash).

**3.21 (SEARCH AREA at a city's edge):** the overland's SEARCH AREA (offered once [4A59], [4A5A] or [4A5B] is set)
loads 3.21 for a city numbered 6 or under ([4A9B]; 7 and 11 load 6.69: Hillsfar, 11, shows "AN EERIE BLOCK OF RUINS";
Yulash, 10, just enters the city). 3.21 is a maze whose doors move the party by table (place line hidden, [49FB] = 1);
each step rolls a d100 under 10 (30 with SEARCH on) for an event, then under 50 for the city's story (Voonlar, city 5:
graffiti twice, then the plant bodies' and the cultists' fights; Phlan, city 6: Red Plumes and Zhentrim, ATTACK /
LEAVE) or else a monster fight; with SEARCH on a step without one rolls under 51 for YOU LOCATE A PATH OUT. Made to
order: 719's start (Hillsfar's edge, [4A59] = 1) with [4A9C] and [4A9B] = 5 (`data/c204/city5`, save bytes 0x339,
0x337) or 6 (`city6`). The dice are Turbo Pascal's from 0x11111111 (ours' `tplog` lists them), so a walk can be
planned to an event.
- **785: a difference (display; Curse, 3.21 on the way to Voonlar), fixed:** SEARCH AREA: A WAR BLASTED SECTION OF THE
  CITY, then 24 steps through the doors. The original's place line shows E 09:27 at once; ours showed the overland's
  7,15 E 09:27 until the first step. The init loads its map and decoration (the arrival redraw), sets [49FB], then
  CALL 2E10, which redraws the line; ours' arrival rule (chat 121, Pool's 8:13, which calls nothing after) put back
  the arrival redraw's line regardless. Now only when no refresh ran after it (`EclVM.arrival_calls`, both games).
- **786 (none found):** SEARCH on, YOU LOCATE A PATH OUT, NO, a step. **787 (none found):** the same, YES: back at
  Voonlar's edge (the overland's menu; CAMP there).
- **788 (none found):** Phlan's (city 6): AN UNCONQUERED PART OF THE CITY; twelve steps with SEARCH off, SEARCH on, a
  step: YOU COME UPON A CONTINGENT OF ZHENTRIM TROOPS ... (ATTACK / LEAVE), LEAVE.
- **789 (none found):** Voonlar's with the same keys: the path out (its doors' moves change the draws), NO.
- Not covered in 3.21: Voonlar's graffiti (not lined up), the fights (YOU SPOT MONSTERS, the plant bodies, the
  cultists, ATTACK on the Red Plumes / Zhentrim: Combat's when it takes 3.21).

**Zhentil Keep, the Shrine (4.33):** ECL4.33 loads no map: it runs on 4.32's (GEO4 block 32; `evmap.gd` and
`pathkeys.gd` take it as `map=`), with its own decoration (3, 10, 11). Events: 9 the scrying room (8,14-9,15 and 3,4), 6
the hooded woman (YES leads to Dexam; frames-only chk9049 has it), 8 the altar door (the Player's save is past it), 7
the secret door (found), 4 and 5 (Olive, Dimswart).
- **810: a difference (display; Zhentil Keep, Curse main path), fixed:** 727's start (2,15 W, a save in the Shrine),
  walked through the altar room to the scrying room (the gryphons' picture). On the load the original draws the wood
  walls of 4.33's own LOAD_AREA_DECO; ours drew 4.32's stone (the map's owner) until the first step. Now a script with
  no LOAD_AREA_MAP draws with its own walls on a load (`EclScript.loads_any_map`, main.gd's load decoration). Frames
  22, 31, 34: the picture's animation phase (sampling, not a difference).
- Not covered in 4.33: the secret and altar doors' other states, Olive and Dimswart's own paths (need saves before
  them); 4.34-4.37 next.

## Chat 203: 762-773 (Curse: Hap's temple of Sune, peasants, inn, store, the way to the caves; Yulash's checkpoint); Pool's ring save settled by trace

- **Pool's ring save (the Lead's item, Combat 115's request):** check 452's start with RHIANNON's Ring of Protection +1
  (`data/c203/rs`; `rs/otr.sh` runs the original with trace.py), seed 11111111, Up x3, K, Enter: the original's
  draws are the same in every run (d61 x2, d6 1 and 4, then the saves' d20s 5 20 12 10 9 11); RHIANNON needs 13 (kind 1).
  (a) the ring only added to her file (`sring`): AC 0, as without it (the original's load doesn't recount the
  record), hit; (b) the ring un-readied and readied in DOSBox first (AC -1: the recount ran): **hit on 12**, so the
  plus is not counted; (c) as (b), the ring's byte 51 set to 1 (`sb51`): **saved**. Ours (Combat's 0f2b0b0a, byte 51
  only) the same in (b) and (c). Chat 202's frame is not reproduced. No code change; known-differences' line on the
  fight's saves dropped (fixed by Combat 115), the record's line notes the original's load doesn't recount.

**Hap (5.49, the coverage pass's next stretch):** the town's step event (ON_GOTO on [C04F] & 127 at 9DE1). From 714's
end (Hap's gate 3,1 S), dice 11111111; saves equal byte for byte, frames equal (ours' mini-map apart). Values: 11 the
temple of Sune, 10 the inn, 4 / 6 the peasants' houses (6 the general store once [4A5E] is set), 8 the barn (the
efreet's fight), 1 the gate's way out (a step north off 3,0); 0 rolls a dark elf patrol (RANDOM 99 under 10,
under 30 when [6DCA] is 1; none once [4A5E] is set or more than 4 patrols are beaten, [4A47]).
- **762 (none found):** the temple of Sune (1,7) before the inn: AKABAR BEL AKASH asks to join there; NO: 'I UNDERSTAND
  ...', then A PRIEST APPROACHES, 'WE WILL HIDE YOU HERE ...' (A624).
- **763 (none found):** the same, YES: Akabar joins at the temple (ADD_NPC 59), then the priest.
- **764 / 765 (none found):** the peasants' house (1,1): LEAVE (back to 2,1); TRY TO TALK FURTHER (THE CRINGING
  PEASANTS FLEE).
- **After the barn, made to order** (`data/c203/hapwon`: 714's end with [4A5E] = 1 and [4A01] = 5 poked, the bytes the
  barn's win writes; the listing's [4A5E] is the save's byte 0x2BD, Pool's 1 + 2 x (cell - 0x4900)):
  **766** the store (1,5): JUST BROWSE; **767** the inn: 'THANK YOU FOR YOUR BRAVERY ...'; **768** the peasants:
  'THANK YOU AGAIN ...'; **769** the temple: 'PLEASE COME IN AND REST ... WE SHALL HEAL YOU', NO; **770** the gate:
  north off 3,0, YOU ARE HEADING BACK TO THE WILDERNESS, YES, CAVES / WILDERNESS: WILDERNESS (the overland's
  ENTER CITY / JOURNEY ON / CAMP; CAMP there). The overland party marker blinks in both (its phase in a frame is
  timing). (CAVES: NEW_ECL 50, YOU HAVE ENTERED AN ANCIENT LAVA TUBE, then 5.50's init loads 4 salamanders and 3
  dark elves and fights unless [4A60] = 1: a fight, to Combat with the barn's.)
- **771: a difference (display; Hap, Curse main path), fixed:** the store, BUY SOMETHING: the original's shop menu
  keeps the store's text in the box (frame a2); ours' shop opened with it empty. Talonius' Curse ShopMainMenu draws
  through DisplayNoncombatInterface, which leaves the text box alone (Pool's DrawNoncombatWindows clears it).
  `shop_screen.gd open(..., text)` with game.json shop `open_keeps_text` (Curse). BUY's list: SILVER MIRROR 12,
  FLASK OF OIL 10 in both; EXIT, EXIT.
- **772: a difference (display; Hap, Curse main path), fixed:** the temple, YES (HEAL VIEW POOL APPRAISE EXIT),
  EXIT: the script stops (EXIT at A70D, no redraw call); the original shows the 3D view, ours kept the priest's
  picture. The COMBAT op (both reconstructions) goes back to the walking screen after a shop or temple as after a
  fight; ours' fight end dropped the picture, the shop's and temple's didn't. `main.gd _drop_event_picture` on both
  closes (both games; Pool's scripts take the picture down right after anyway: PICTURE 255 follows every Pool shop
  and temple COMBAT).

**Yulash (3.16, begun):** the step event's ON_GOTO on [C04F] & 63 at 9AF7 (40 values: direction signs that ask
ATTEMPT TO SNEAK PAST / MOVE NORMALLY, Red Plume checkpoints, patrols on RANDOM). From check 716's start (the
overland edge), ENTER CITY, SNEAK IN (716 took ASK PERMISSION): the horseman's two pages (DAMAGE to ALWYN), the party
put at 0,6 E.
- **773 (none found):** Up to 1,6: YOU SEE A CHECKPOINT MANNED BY RED PLUME GUARDS TO THE EAST, ATTEMPT TO SNEAK
  PAST; Up x2 to 3,6: A GUARD WARILY COMES OUT OF A CHECKPOINT (RUN AWAY / FIGHT / PARLAY), RUN AWAY: back to 2,6 W.
- PARLAY there: 'YOU MUST COME WITH US TO SEE THE COMMANDER' (GO WITH GUARDS / FIGHT / RUN AWAY); RUN AWAY then
  starts a fight (no check). GO WITH GUARDS leads to the commander, as check 716's way in.

## Chat 202: 758-761 (Curse: Tilverton's high priest, temple service and royal guards; Hap's Akabar); Pool's ring save

**The route's event squares against the checks** (the Lead's (a), 2026-12-05 15:04): every Curse check's walk traced in
a lab copy of ours (a POSLOG line at each key: `data/c202/pos/run.sh`, all 82 checks), against each ECL block's event
map (`evmap.gd`; `pos/gaps.py`, list `pos/gaps.txt`). Reached / events by block: Tilverton 2.1 14/22 (2.2 2), 2.3 0/19,
2.4 1/29; Yulash 3.16 0/38, 3.17 9/19, 3.21 0/58; Zhentil Keep 4.32 28/36, 4.33 4/36, 4.34 (the Cave) 1/21, 4.37 0/40;
**Hap 5.49 1/16, 5.51 0/20, 5.53 0/56**; Myth Drannor 6.64 3/22, 6.66 7/13, 6.67 10/26, 6.69 0/63. Many values are
plain (a name, a wall-side); the list is where to look, the event's code in `all_curse.txt` says what matters.
Checks from check 676's start (Tilverton, 1,7 W, SEARCH on) or 714's end (Hap's gate 3,1 S); dice 11111111; saves equal
byte for byte, frames equal (ours' mini-map apart).
- **758 (none found):** the high priest's residence (2.1 event 15, 1,10): I AM THE HIGH PRIEST ... TELL ME YOUR STORY?
  YES: REMOVE CURSE, journal entry 19, YOU MOVE AWAY.
- **759 (none found):** the temple service (event 21, 1,6): three pages (the sermon, the comment, people file out).
- **760 (none found):** the royal guards at the town's north end (event 17, 1,1): THIS WAY IS CLOSED ... THEY SEND YOU
  BACK, to 2,1. Three crowd rumours on the way (on-move, random: 4,5, 4,1, 2,1) each wait for Enter.
- **761: a difference (game state; Curse main path), fixed:** Hap's inn (5.49 event 10, 3,3 from 3,1 by 3,2 2,2 2,3):
  AKABAR BEL AKASH joins (YES), the innkeeper's DO YOU STAY, NO (back out to 2,3). The original's Akabar: base THAC0 40,
  magic-user slots 4 / 2 / 1; ours 39 and none: ours ran Pool's join recount (apply_class_tables) in Curse. Curse's
  AddCharToParty recounts with RecalcClassStats only when the record's own NPC byte is over 127 (178 in all three
  records seen), before ADD_NPC writes the morale (Talonius' Curse saveload.pas, eclvm.pas EclAddNpc, read only).
  `main.gd _add_npcs` now calls `CurseTraining.recalc` for Curse; 725 (ALIAS 45, DRAGONBAIT 46) stays equal.
- **Pool's item save bonus (seen, matching; no check: a poked start):** check 452's start, a Ring of Protection +1
  (ITEM2 block 40 record 1, type 93, byte 51 = 0) given to RHIANNON readied (`data/c202/rs/sring`, `give.py`; the
  record's +0x101 left 0), dice 11111111, Up x3, K (KILL IT), Enter: THE ROOF COLLAPSES (DAMAGE 192, kind 1). Ours'
  rolls RHIANNON 12 against 13: without the ring the original hits her (`rs/s452/osheet.png`), with it she isn't hit
  (`rs/sring/osheet.png`), THRENDER, BROTHER SEAN, DARKSTAR and PHINEAS hit both times: the ring's plus counts in
  Pool's script saves (ecl.json's Pool rule, the best ring's larger of plus and byte 51). Ours the same. (The knight's
  tomb RING, ITEM4 29:5 type 69, has armour byte 0: not a protection ring.)
  **Corrected by chat 203: not reproduced.** Traced, the original hits her with the ring readied and recounted; only
  byte 51 counts (Chat 203 below).

## Chat 201: 755-756 (Curse: the temple's preserving room and biers); the ruins' rakshasa hall (frames only); the Conveniences

From check 743's end (the original's save, `data/c201/ck101/F`: the temple's storeroom 15,3 S, SEARCH on), the original's
side from a fresh load with the dice 11111111 (`ckorig.sh`); saves equal byte for byte, frames equal (`scr.sh`; ours'
mini-map and the SEARCH word it moves are no difference).
- **755 (none found):** round by 13,4-13,8 and 11,7 to the preserving room (ECL6.67 event 22, 10,5): THE STENCH OF
  PRESERVING FLUIDS ... SHIFT AND RISE AT YOUR ENTRANCE, Enter, BUT SOON YOU REALIZE THAT THE LIGHT IS PLAYING TRICKS
  ON YOUR EYES, Enter; CAMP SAVE. (Going on with SEARCH on, a band of Tyranthraxus' minions met the party on the way
  north: `ck125`.)
- **756 (none found):** 755's end: S (SEARCH off), north by 11,2 to the biers (event 21, 9,2): THE ROOM CONTAINS OLD
  BIERS AND CASKETS, Enter; CAMP SAVE.
- Frames only: `chk9055` (748's end, the ruins at 12,6: west to the rakshasa's hall 9,6, A RAKSHASA RESIDES HERE IN
  SPLENDOR, COMBAT WAIT FLEE PARLAY; equal). **A difference (input; Curse main path):** Enter at the encounter menu
  takes the lit word (COMBAT) in the original (DOSBox twice: `ck129` at once, `ck130` after three waits); ours ignored
  it. Fixed: game.json menus.enter_takes_lit now covers the encounter menu as the script's MENU_HORIZONTAL. The
  fight's first screen (the rakshasa and the margoyles) differs: to Combat (`ck130/a3.png`, ours `ws3.png`).
- **The Conveniences** (no check: every check runs with them off; tried in ours, `data/c201/conv`): docs/conveniences.md
  "The menu as built".

## Chat 200: 750-754 (Curse: the paladin's HEAL and CURE, the paladin and the ranger at TRAIN, the cure's refill); Curse's ending

From chk689's or chk691's start (Tilverton, MATHEW paladin 5, MARK ranger 8), poked where said, the original's side from
a fresh load with the dice 11111111 (`data/c200/ckorig.sh`); saves equal byte for byte, frames equal after the fixes
(`scr.sh`; ours' automap rows and SEARCH moved by the mini-map, the camp fire's phase are no difference).
- **750 (none found after the build; Curse new area):** camp, VIEW MATHEW: the bar ITEMS TRADE DROP HEAL CURE EXIT; HEAL,
  HEAL WHOM? (SELECT at column 12: the prompt ends in a space), End, SELECT (MARK at full HP: HEAL gone from the bar,
  effect 140 for 1,440 minutes on MATHEW); CURE, SELECT on MATHEW: MATHEW / IS NOT DISEASED, CURE ANYWAY: YES NO (NO
  lit), Y: the use spent (+0x191 0), effect 141 for 10,080 minutes with its end flag 1; CAMP SAVE.
- **751 (none found):** TRAVIS poked to 10 HP: HEAL on him, 20 HP (2 a paladin level).
- **752 (display, input; Curse main path):** MATHEW poked to paladin 8 with 600,000 XP and 1,171 platinum: the hall's
  TRAIN to 9 (a cleric slot, the eight first-level cleric spells known, HP 49 to 62), VIEW, BEGIN. Found and fixed:
  VIEW's THAC0 stayed the old figure after TRAIN (the class stats now worked out again at once); the sheet drew a
  portrait from the hall (Curse's has none); VIEW's bar lit TRADE where the original lit EXIT (a hall letter leaves the
  shared highlight on its word: V is the sixth of C D M T H V A R L S B E J); the hall's leaving text showed the place
  line (BEGIN draws none; it comes back with the walking screen).
- **753 (none found after 752's fixes):** MARK poked to ranger 7: TRAIN to 8 (no spell pick; a druid slot), VIEW, BEGIN.
- **754 (none found):** MATHEW with no Cure Disease use and effect 141 poked to 3 minutes left: HEAL only on the bar;
  five steps (30 minutes): CURE back (the effect's end: (5 - 1) div 5 + 1 = 1 use).
- **Curse's ending** (no check: it needs Tyranthraxus' fight replayed): the dev key `program=8` from chk749's start,
  ours' screens against the Player's film of the original (p128g1, 648-700 s): the six screens' words and rows,
  animations 74, 75, 77, the knight's portrait, Shadowdale and the fireworks; then the hall's menu with the party healed.

## Chat 199: 741-749 (Curse: the Cave of the Beholder's elf, the temple's kitchen and storeroom, Myth Drannor's glen and ruins)

Each from the Player's save (or the lab's 739 end save, `ck91/F`), the original's side from a fresh load with the dice
11111111 (`data/c199/ckorig.sh`); saves equal byte for byte, frames equal after the fixes (`scr.sh`; ours' automap rows
and the pictures' animation phase are no difference).
- **741 (display, both games and Curse; main path):** p106a1 a_camp (the Cave, 9,1 N): the walk to 13,1 (no random
  fight under these dice), the elf fighter's remains: EXAMINE, POKE AT POUCH (End: the vertical menu moves by End, not
  Down), PICK UP POUCH: A GAS TRAP GOES OFF! (GARRET and ALWYN hit), the map (journal 59; the place line shows the
  square from then on), the treasure: TAKE, ITEMS (GARRET overloaded: OVERLOADED, P71's time), MONEY (platinum 150,
  gems 10, jewellery 4), EXIT, NO; CAMP SAVE. Found and fixed: the view drew the Shrine's walls after the load (the script's own
  LOAD_AREA_DECO now); ALWYN's hit a row low after GARRET's full row (both games); Curse lights the current member during
  the hits (FAELAR); VIEW lit after the coin list's SELECT. Kept: DURGIN's AC 8 on the damage pages (Combat).
- **742 (none found):** p117i2 start~w4f9 (6,10 N): the kitchen (13,14), on to 15,15 (the sewer's text needs a flag).
- **743 (none found):** 739's end (`ck91/F`, the library 14,1 E): the food storeroom (15,3), LOOK; CAMP SAVE.
- **744 (game state, display; both games for PICTURE 255; Curse new area):** p115e1 g0_in (the glen, ECL6.64, 2,15 E): a
  random thri-kreen party (PARLAY: WHO IS YOUR MASTER? TYRANTHRAXUS: they leave), the elf spirit (GREET: journal 25),
  the red web (SPEAK, HELLO: it glows more brightly; RETREAT); CAMP SAVE. Found and fixed: the glen's walls (the load
  drew 17, none, 16 from the save's tail: the running script's own LOAD_AREA_DECO now; the Cave's as before); RETREAT's
  PICTURE 255 left the web's view up in the original (it redraws only after a picture or a figure: EclPicture, both
  games); the square's byte 0xC04F stays the web's (130) after RETREAT moves the party back (ours read 128 at the camp).
- **745 (none found):** p115g2 g1_princess (13,14 S): a random band of knights (WAIT, ADVANCE, PARLAY: YOUR CAUSE IS
  JUST), back to 13,14 (the princess's spirit already met); CAMP SAVE. The glen's random parties come often (15%-45% a
  step): further walks there met fights (the thri-kreen after an empty answer or a failed PARLAY).
- Frames only: `chk9051` (p106e6 e_door: Dexam and the medusa, texts equal; the fight's first screen to Combat), `chk9052`
  (743's end: the high priest's circle, the text, DAMAGE's page and DISRUPTED equal; the fight's first screen to Combat),
  `chk9053` (p127h1 t2_tyr_door: Tyranthraxus' three texts equal; the finale's first screen to Combat).
- **746 (none found):** p115h1 r0_ruins (Myth Drannor's ruins, ECL6.66, 0,12 E): the rakshasa Tirsheya (WAIT: journal 5;
  go with him: YES), the guarded entrance (attack: NO; run: YES); CAMP SAVE.
- **747 (none found):** p115h2 r1_rescued (3,5 N): the walk east to the margoyles torturing an animal (attack: NO, twice:
  they hold the doorway); CAMP SAVE.
- **748 (none found):** p115h2 r2_cache (14,3 W): south and west past Nameless ("THE TEMPLE IS TO THE NORTH") to 10,6;
  CAMP SAVE. The rakshasa's hall (9,6) is a fight: FLEE fails into it.
- **749 (none found):** 746's start: Tirsheya, WAIT, go with him: NO (LOOKING DEJECTED, TIRSHEYA TURNS AND LEAVES), a
  step on; CAMP SAVE.
- Frames only: `chk9054` (p115h2 r4_door, 7,1 N: the north edge, YES twice, 13 pages: Nameless unmasked, the bond's
  control fading, Tyranthraxus' speech (journal 48), the minions; equal, page 6 on a second look (`ck122`: the first
  grab caught the draw); the fight's first screen to Combat).
- **706 installed** (Combat 108's rules: all 6905 draws and 0 differences on main's rebased tree).
- **Curse's item list** (lab `ck113`, DOSBox films `sc/use2.mkv`): READY lit each time the list comes back, Enter takes
  the lit word on the item menu and the VIEW page (fixed: input, Curse main path).
- Camp FIX in Curse (lab ck94 a1: CAMP:SAVE VIEW MAGIC REST ALTER FIX EXIT, column 5; Talonius' Curse campMenu): shown
  always (check 740's frames equal).

## Chat 198: 733-740 (Curse: Zhentil Keep's streets, the Shrine, the arena's bar, the temple's rooms)

Each from the Player's save (or the lab's ck26/startB inside Zhentil Keep at 2,0 S), the original's side from a fresh
load with the dice 11111111 (`data/c198/ckorig.sh`); saves equal byte for byte, frames equal after the fixes (`scr.sh`;
ours' automap rows, the pictures' animation phase and a grab caught mid-print are no difference).
- **733 (none found):** ck26/startB: the streets to 10,11 (the guards' text, the GORGE AND GROG sign, the dream voice),
  Olive (DO YOU FOLLOW HER? YES), the Shrine (ECL4.33) to 7,14, the cell's lock PICKed, Dimswart YES; CAMP SAVE.
- **734 (none found):** p105o4 o_cell (7,15 S): N through three locked doors (PICK, PICK fails, BASH) to 5,10 W; CAMP SAVE.
- **735 (none found):** ck26/startB: the streets, Olive NO ("THE HARD WAY"), N to 10,7, W to the temple front 3,7: PRIESTS
  OF BANE RUSH, PARLAY, GO WITH THEM (the Shrine's cell), Dimswart YES; CAMP SAVE. Waits after G: keys typed while the
  Shrine loads are dropped (below).
- **736 (display; both games):** ck26/startB: the magistrate's door PICKed, LEAVE; the courthouse (NO TRIAL); the arena
  14,6 (ECL4.35): GROG (tale 38), RULES, YES, ACCUSED (lost), NOTHING, NO; CAMP SAVE at 13,6. Found: back in 4.32 the
  original shows the 3D view under the sign; ours kept the barkeeper (NewEclDone's DisplayMapView after the init).
- **737 (input, display; TAKE both games):** p117i2 start~w4f9 (6,10 N): round to the office (12,12) and the bedroom
  (10,12): YES, TAKE (straight to the coins), GOLD 100, EXIT, EXIT, NO; CAMP SAVE. Found: ours showed TAKE: MONEY ITEMS
  EXIT first; Curse's coin list SELECT EXIT with the lit coin inverse.
- **738 (none found):** start~w4f9: N, E to 13,8, N to 13,2 (13,1 rolls a band under these dice); CAMP SAVE.
- **739 (none found):** 738's save: SEARCH, 13,1, the library 14,1 (HIDDEN AWAY ARE A FEW VALUABLES), TAKE 1 electrum,
  VIEW POOL EXIT, EXIT; CAMP SAVE.
- Frames only: `chk9049` (p105p1 p_cave: the hooded woman, the Cave's corridor, Dexam's scene; equal; the minotaurs'
  roll after the bond's fade can't match), `chk9050` (the chapel: texts equal, the fight's first screen to Combat).
- Found apart (DOSBox twice: the corridor's Enter, GO WITH THEM's keys; ours windowed): Curse drops keys typed ahead
  when a picture loads (EclVM.keys_dropped).
- Looks, no check (frames only): Pool's PARLAY moods (check 649's start, 4:21's dead elf, TALK: the original's menu from
  column 1, ours' 0: fixed, lab `data/c198/parlay`); APPRAISE without gems (lab ck94's shop, GARRET; filmed at 60 fps,
  `data/c198/ng/app2.mkv` frames 91-97, 199-205, 305-311: row 24 NO GEMS OR JEWELRY in green, the box empty: fixed).
  The camp sheet's coin list (lab ck94's DROP, GARRET: SELECT TYPE OF COIN SELECT EXIT, the lit coin inverse from its
  name to its count; ours windowed `ng/s3`-`s8`): fixed. The camp's box after VIEW (empty in the original: ck94 a9, and Pool's
  4:21 camp from 649's start, `parlay/k3`, `k4`) and the light after camp (AREA: ck94 a10; ours `ng/v9`, `v10`): fixed.
- **740 (display, input, game state; Curse, new area):** lab ck94 (GARRET's gems and jewellery DROPped in Zhentil Keep's
  camp, VIEW, the walk to the equipment shop, APPRAISE without gems, Enter on the lit APPRAISE, End, Enter; CAMP SAVE).
  Found and fixed: the sheet's "* " (FAELAR's Ioun Stone lent Detect Magic by Pool's table), the coin list's SELECT
  EXIT from column 21 and inverse, the camp box after VIEW, AREA lit after camp, the shop's Enter, NO GEMS on row 24.
  0 differences; frames equal but the automap and the fire's phase.

## Chat 197: 725-732 (Curse: the Pit's Alias and stairs, the Shrine's way back, Myth Drannor's ruins and temple, Voonlar, Essembra)

Each from the Player's save at that point (or the lab's), the original's side from a fresh load with the dice 11111111
(`data/c197/ckorig.sh`); each save equal the original's byte for byte; every frame equal cell for cell after the fixes
(`scr.sh`; ours' automap rows, the map cursor's blink and the pictures' animation phase are no difference).
- **725 (game state, display; new area, Curse's main path):** p101l1 l_pit_in (the Pit, ECL3.17): to 2,2 as 724, then
  2,3, 2,4 (the dead clerics, the crashing cleric, the deathly quiet), 1,4: Alias and Dragonbait, PARLAY NICE, TELL HER
  YOUR STORY, the journal, YES: they join; CAMP SAVE. Found: ADD_NPC draws no portrait in Curse (head 255: game.json
  npc_add), PARLAY's menu from column 1 (parlay_col), a PRINT_RETURN after a row filled to column 38 leaves a blank row.
- **726 (display):** p101m1 m_alias (1,4 W): the texts at 3,5, 4,5, 4,9, 7,11; 7,13's locked door PICKed, the stairs
  YES (ECL3.18, 15,14), NO to going up; CAMP SAVE. Found: the printer lays out each PRINT apart (4,9: "A SLIGHT TANG OF
  LEMON IS IN THE AIR.  " fills its row, its last space prints on the next, " ALIAS SAYS," from column 2).
- **727 (none found):** p105o3 o_altar (the Dark Shrine, ECL4.33): the Player's way back to the cell: E x4, N, two locked
  doors (PICK fails, then BASH), into the cell; CAMP SAVE.
- **728 (none found):** p115h1 r0_ruins (Myth Drannor's ruins, ECL6.66, 0,12 E): a step E, Tirsheya (WAIT, his tale, NO),
  a step on; CAMP SAVE.
- **729 (display):** p115h2 r2_cache (14,3 W): the walk to 9,6 (Nameless at 13,7), the rakshasa's COMBAT WAIT FLEE
  PARLAY, PARLAY, HAUGHTY, his story; a step; CAMP SAVE. Found: an encounter menu's and PARLAY's choice keep the box
  ("A RAKSHASA RESIDES HERE IN SPLENDOR" over the parlay menu; both games).
- **730 (none found):** p116d2 t2_up (the temple's upper floor, ECL6.67, 2,5 N): to Tyranthraxus' door 6,0 (each step
  rolls for a band); CAMP SAVE.
- **731 (none found):** the lab's ck17/startB (Voonlar's edge): ENTER, BAR, HAVE A DRINK, BEER (tale 27), RELAX (tale
  58), EXIT, LEAVE; CAMP SAVE on the map.
- **732 (display):** chk720's start (Hillsfar's edge): JOURNEY ON, THE STANDING STONE (End), TRAIL, the grey-robed man,
  THANK HIM, JOURNEY ON, ESSEMBRA, TRAIL, ENTER, LEAVE; CAMP SAVE on the map. Found: Curse's CLEAR_BOX lights the
  current member (the travel's LOAD_CHAR walk leaves the last one: FAELAR).
- **Seen, frames only (fights at once; for Combat):** the slug (p101o2 o_slug_door, 3.18 12,10: text and ATTACK FLEE
  equal; the fight opens on DURGIN in the original, a cultist in ours: Requests), Dexam's hall from Zhentil Keep's cave
  door (p105p1: PICK, the hooded woman, YES, Fzoul, Dexam's menu: equal but the pictures' animation phase).
- **Pool, seen in DOSBox (display):** 5:4's records building (check 23's start): " DO YOU WISH TO SPEND HOURS READING"
  one column in after the full row, as the new printer; the hall (check 333's start): AREA lit after BEGIN ADVENTURING
  (the YES before the hall lights the first word anyway).

## Chat 195: 720-724 (Curse: APPRAISE at Hillsfar's temple and STORE; the guild's treasure room; the Pit's first texts)

From the Player's p101d2_hillsfar_ready (Hillsfar's edge), the original's side from a fresh load with the dice
11111111 (`data/c195/ckorig.sh`, as chat 194), TOMAS chosen with End (ALWYN carries 16 items: KEEP not offered).
Each save equal the original's byte for byte; every frame equal cell for cell (`scr.sh`, lab `ck39`, `ck40`, `ck41`).
- **720 (display; new area, Curse's main path):** ENTER, TEMPLE (APPRAISE lit), End, Enter: the APPRAISE page; G
  (500), S, J (1368), K, G (1000), K, E (the temple's menu on POOL), E, LEAVE, CAMP SAVE. Found: Curse's page (built:
  ShopScreen.draw_appraise_page, game.json appraise.page), the shared highlight kept through the page, K ignored at a
  SELL-only menu (ALWYN, seen: Pool's sells).
- **721 (input):** the same with the keys: Enter on the lit word (GEMS), Right on the page (nothing), Right at SELL
  KEEP (sells), Left (keeps; the light stays on GEMS), Enter, Enter, Esc (the temple's menu on HEAL), E, LEAVE.
- **722 (display):** STORE (it opens on VIEW: the shared highlight; found and built, game.json shop.open_keeps_lit),
  End, APPRAISE, G, S, J, K, Esc (the shop's menu on VIEW), EXIT, LEAVE, CAMP SAVE.
- **723 (none found):** p92b2_g3_door (Tilverton's guild, 12,5 N): Right, a step E onto the wizard-locked door, KNOCK
  (no caster asked), "YOU HAVE FOUND THE TREASURE ROOM.", the treasure (3048 XP each), TAKE, ITEMS, TAKE (a potion),
  EXIT, EXIT, EXIT (THERE IS STILL TREASURE LEFT), NO, the rest text, CAMP SAVE.
- **724 (none found):** p101l1_l_pit_in (the Pit, ECL3.17, 0,0 E): three steps E (the dead cultist, the bread's
  smell), S, S, W (the shambling mound's ichor, the bread stronger), CAMP SAVE.
- **Seen, no check (display; Curse's main path):** the Wizard's Tower from p97a1 (the lair, YES, the ramp, the
  courtyard, Dracandros' WAIT, the roof, the illusion, the bonds' fade, the roof's menu; lab ck46): found the
  courtyard's picture under a held view and the bonds' fade (both built); the rest equal.

## Chat 194: 712-719 (Curse: the coverage pass of the Player's route: the sewers, the hideout, Hap, Yulash, Myth Drannor, Ashabenford, Hillsfar)

Each from the Player's save at that point of its Curse route (`~/gbr/player_lab/.lab/player/saves/p2start/`), the
original's side from a fresh load with the dice 11111111 (`data/c194/ckorig.sh <work dir> <save> <keys>`: putas.py,
pl.py boot, seed.py, pl.py do, camp, slots.py save F; `mkck.sh` makes the folder, `inst.sh` installs and holds it;
`scr.sh` takes ours' screens and compares them with the original's frames). Each save equal the original's byte for
byte; every screen equal cell for cell after the fixes but ours' automap (QoL; its place-line wrap, main chat 118)
and the overland square's blink.
- **712 (display; new area, Curse's main path):** p92e1_g8_exitsq (the guild's exit, 10,15 S): a step S, the sewers'
  entry text, Enter, a step. Found: the sky colours (Curse's own table), the old view kept while the init waits.
- **713 (display):** p93s2_q1_hideout_door: a step S into the hideout (ECL2.4), its two texts, a step. Found: the
  held view ends at the init's redraw CALL.
- **714 (display):** p95f5_hap_edge: ENTER CITY (ECL5.49), the text, a step. Found: Hap's walls (the running
  script's LOAD_AREA_DECO).
- **715:** p95l1_hap_out: ENTER, turn, a step N, YES, WILDERNESS: Hap's edge, CAMP SAVE. (CAVES instead: the lava tube
  equal DOSBox's, then a fight at once: no check.)
- **716 (display):** p101e2_yulash_edge: ENTER, ASK PERMISSION, the horseman (5 damage by the dice), PARLAY, GO WITH
  GUARDS, the waiting room. Found: the guard's picture over the room.
- **717 (display):** p115d5_md_edge: ENTER (the thri-kreen at once), WAIT, PARLAY, TYRANTHRAXUS typed, "THEY LEAVE.",
  a step. Found: the close-up picture in the encounter menu.
- **718 (display):** p95b3_asha: ENTER, HALL, BEGIN ADVENTURING, LEAVE, CAMP SAVE. Found: the menu's highlight after
  the hall.
- **719 (display):** p101d2_hillsfar_ready: ENTER (Hillsfar's village, 7,15 E on the place line), INN ("BEGONE
  ZHENTRIM SCUM"), TEMPLE (it opens with APPRAISE lit: the shared highlight as TEMPLE left it), EXIT, LEAVE, CAMP SAVE.
  Found: the temple's highlight and its Enter. Not in the check: Enter on APPRAISE opens Curse's own APPRAISE page
  (built in chat 195: checks 720-722).

## Chat 193: 709-711 (Curse 1:overland: the green-robed group; Zhentil Keep from the map and back); 706 traced

Each original's side by hand in the lab (`data/c193/ck24`, `ck25`, `ck26`: `orig.sh` each; `putas.py`, `pl.py boot B`,
`seed.py set 11111111`, `pl.py do ...`, `slots.py save`), the dice 11111111 after the load on both sides. Each save
equal the original's byte for byte; the screens equal DOSBox's cell for cell but ours' automap (QoL), the overland
square's blink phase (it blinks at every overland menu in both) and the load's GAME LOADED. note (P39).
- **709 (game state; new area, Curse's main path):** ck17's Voonlar edge with 0x4C5B poked to 0; JOURNEY ON, End
  (TESHWAVE), WILDERNESS: journey 21's encounter 9 by wilderness (ECL1 0x98F1 -> 0x9921): "A GREEN ROBED GROUP
  FOLLOWS YOU." ATTACK TALK IGNORE; TALK, its text, Teshwave's edge, CAMP SAVE. (The journey list moves by Home and End
  only in the original; Up and Down do nothing there: ours' are P33's QoL.)
- **710 (game state; new area):** ck17's save poked to Zhentil Keep's edge (0x4C9B = 0x4C9C = 12, 0x4C5A = 0): ENTER
  CITY (0x8324, NEW_ECL 32), journal 32's questioning, the guard's line, the inner city, the 3D view at 2,0 S; ENCAMP
  SAVE.
- **711 (game state; new area):** 710's end: turn round, step N off the map (ECL4 32's on-move, 0x7ED5 -> NEW_ECL 81):
  Zhentil Keep's edge, CAMP SAVE.
- **706 (lab, unsealed):** traced against the original's dice (`data/c193/tr706/orig.sh`, trace.py; cmpdraws): before
  main chat 193 the draws parted at 2733 (FAELAR's target list: ours saw through tree tops, the field's pictures read
  with terrains 1-31's rules); with the terrain costs and the field's own terrains equal to 3559; then a fighter's
  arrow at FAELAR (rear AC in the original: Curse's facing after a blow, Combat's).

## Chat 192: 707-708 (Curse 1:overland, the Pit from the map and back); 706 in the lab

All from the original's save after the Zhentil patrol at Yulash's edge (lab `data/c192/ck20/F`, as G; made from
`p113v3_voonlar_full` with JOURNEY ON, YULASH, TRAIL, the patrol on QUICK, CONTINUE BATTLE NO, the treasure left, CAMP
SAVE), the dice 11111111 after the load on both sides (`data/c192/ck21/orig.sh`; a run continued from the patrol had
the Pit's arrival roll come up a fight). Each save equal the original's byte for byte but the names' leftover bytes.
- **707 (game state; new area, Curse's main path):** ENTER CITY by Enter ("THE COMBAT IS TOO HEAVY TO ENTER.": 0x4C5B
  set; Curse takes Enter as a several-word script menu's lit word, Pool doesn't), SEARCH AREA ("YOU ENTER THE PIT.":
  0x4BE6 = 1 written, the overland picture kept until NEW_ECL 17), the Pit's texts, ENCAMP SAVE.
- **708 (game state; new area):** as 707 into the Pit, then turn W and step through the back door: ECL3 block 17's
  on-move (0x4C5B = 255, NEW_ECL 81), "AS YOU DEPART, A HUGE FORCE OF ZHENTIL KEEP TROOPS INVADES THE CITY FROM THE
  NORTH.", the edge's menu, CAMP SAVE.
- **706 (lab only, unsealed: `data/c192/chk706`):** p113v3's Voonlar, JOURNEY ON YULASH TRAIL, the patrol on QUICK
  (quickall, CONTINUE BATTLE NO), the treasure left, CAMP SAVE. Curse's wilderness field now equals the original's;
  the fight still goes another way (9 differences: HP, FAELAR's arrows, the clock): Curse's terrain step costs aren't
  built (Combat's; board). Main's number 706 kept for it.

## Chat 191: 704-705 (Curse 1:overland, the overland map after a load)

Both from the Player's `p2start/p113v3_voonlar_full` (ECL1 block 81, 0x4BE6 = 0, at Voonlar's edge; as G), the dice
11111111; the original's sides by hand in the lab (`data/c191/ck17`, `ck18`: `putas.py`, `pl.py boot B`, `pl.py do ...`,
`slots.py save`). Each save equal the original's byte for byte (cells, script image, tail) but the names' leftover bytes
(0x321F on) and heap pointers.
- **704 (game state; new area, Curse's main path):** load, ENTER CITY, LEAVE, CAMP (the script's PROGRAM 9), SAVE F.
  Before main chat 191 ours ended the load's init and showed the walking menu: E opened ours' camp (0x7F79 23 against
  the original's 2), and the save took Tilverton's square byte and the reset wall sets.
- **705 (game state; new area):** load, JOURNEY ON, SHADOWDALE, TRAIL, CAMP SAVE at Shadowdale's edge (through block
  80; no encounter on these dice): the journey's hours and kind (0x4C06 = 6, 0x4C08 = 2) kept through the NEW_ECL, the
  script bank cleared past block 80's end, 0x3205 = 0 and 0x3206 = 3.
- statediff (main chat 191): a game's own effect ids (OWN + id) and Curse's 84 memorized slots are compared right
  (both had shown false differences on this party: GARRET's effect 76, NESSA's 26 spells).

## Chat 190: 699-703 (Curse 2:1, ADD, HILLSFAR's three paths)

Each from check 697's start (tr3/s82 with MATHEW's and LEDERA's load-time bytes), a made-to-order .HIL in the start
(`data/c190/hil/mkhil.py`; diffcheck copies a start's every file into the game copy, so the .HIL, .GUY and .CHA come
along), the dice 11111111; into Tilverton's hall as 697, ADD, HILLSFAR, ADD on the file, EXIT, BEGIN, ENCAMP SAVE F.
The original's sides: `data/c190/ck13/orig.sh` (699), `ck14` (700), `ck15/orig.sh <run> <mkhil args>` (701 a1, 702 a2),
`ck16/orig.sh b1 ...` (703); the checks by `ck15/mk.sh`. Every joined record (CHRDATF5) equal byte for byte but heap
pointers (+0xF2, +0x14D.., +0x189..; .SWG links).
- **699 (game state; new area):** path (c), HILDA: human fighter flags, 5,000 XP, HP 14/14: fighter 3, 300 platinum.
- **700:** path (c), ELSA: elf fighter/magic-user (class code 6), 20,000 XP, HP 9/20: F5/MU4, the elf's effect, the
  magic-user's spells, rolled HP 16.
- **701:** path (a), MATHEW's .GUY as HILDA.GUY (.SWG, .FX): fighter 9 to 1 and trained back to 10, items kept.
- **702:** path (a) with chime 1, wand 2, ring 3, potions 4 and 50,000 gold: the four charge items only (original-bugs
  C11, on in the checks), 4,465 platinum (the load's room; ours shows the overload line). Before main chat 190 ours
  added nothing on any .HIL.
- **703:** path (b), the lab's Pool DURGIN.CHA (and .SPC) with DURGIN.HIL fighter/thief: F7/T8, no .FX (C12).
- Also from these: every ADD sets the joiner's record 0x143 to the lowest 0-7 free (AddCharToParty).

## Chat 189: 698 (Curse 2:1, the Weaponers of Cormyr's BUY at price scale 16)

- **698 (game state; new area):** `data/c189/shop/s0` (chat 170's `tilv` walked to 3,12 W and saved by the original),
  the dice 11111111; west into the shop, YES, BUY, NEXT, End to MORNING STAR (listed 5), BUY for MATHEW, the list's
  and the shop's EXIT, the farewell, ENCAMP SAVE F. The original takes 15 (171 -> 168 platinum: original-bugs C1, on in
  the checks); before main chat 189 ours took the listed 5 (170) and had no price scale at all. The bought item's
  record keeps the base value (bytes 58-59), as Pool. Every record byte equal but memory pointers (.SWG items' links,
  .FX bytes 5-8). Lab `data/c189/chk698`, the original's side `ck12/orig.sh`; the BUY list's screens `shop/o1-o7`
  (DOSBox) against `shop/s04-s08` (ours, `probe_shop.gd`): equal cell for cell but our QoL BOUGHT line.

## Chat 188: 697 (Curse 2:1, the party menu's GAME NOT SAVED.  QUIT ANYWAY?)

- **697 (input; new area):** 694-695's start (`data/c188/tr3/s82`, MATHEW poked by `cr/pokem.py` and TRAVIS's thief
  skills by `q697/poke.py`: the original's load gives the Gauntlets' +10, ours keeps the saved bytes), the dice
  11111111, into Tilverton's hall; E, Y at QUIT TO DOS, GAME NOT SAVED.  QUIT ANYWAY? (NO lit) N: SAVE WHICH GAME: B;
  R (MATHEW to MATHEW.GUY); BEGIN, the hall's text, ENCAMP SAVE F. Before main chat 188 ours quit at YES (the check
  ends with no save). Every record byte equal but memory pointers. Lab `data/c188/chk697`, the original's side
  `q697/orig.sh` (shots o1-o4), the first look `q/` (h1-h5).

## Chat 187: 692-696 (Curse 2:1, CREATE NEW CHARACTER; TRAIN's thief skill items)

All five from 690's start (`data/c187/tr/s`; ours' start with MATHEW's bytes as the original's load works them out:
`cr/pokem.py`), the dice 11111111, into Tilverton's hall (687's path); BEGIN, the hall's text, ENCAMP SAVE F; a `files`
list with the new .GUY and .FX files. Every record byte equal but memory pointers (+0xF2, +0x14D, +0x151.., +0x189, the
.FX records' bytes 5-8); before main chat 187 ours made Pool's characters in Curse (Pool's rules and screens).

- **692 (game state, input; new area, Curse's main path: a new party is made here):** C, HUMAN, MALE, FIGHTER, LAWFUL
  GOOD; the roll: STR 16 INT 13 WIS 17 DEX 17 CON 15 CHA 11, age 19, fighter 5 with 25,000 XP, HP 36, 300 platinum;
  N at REROLL STATS? (NO lit), the name CRA, the icon E, Y, SAVE CRA? (NO lit) Y: CRA.GUY (no .SWG, no .FX). Found on
  the way: Curse's age table is at DS 0x404E (game.json had 0x404A: ours' fighter came out 18 + 1d4, so STR and WIS
  took the age changes). Lab `data/c187/chk692`, the original's look `cr/look1.sh`, `cr/orig.sh`, shots `cr/a*`, `b*`.
- **693:** an elf fighter / magic-user / thief (LAWFUL NEUTRAL, the list's first; 8,333 XP, 4/3/4, the elf's .FX), then a
  female human paladin rolled twice (Y at REROLL STATS?: the second roll kept; Protection from Evil in the .FX, a Cure
  Disease use). Shots `cr/c*`.
- **696:** a human magic-user (level 5: its four spells and the free training's five, HP 27) and a half-elf cleric /
  ranger (4/4 with 12,500; the ranger's doubled first-level Constitution bonus, cleric spells, the half-elf's and the
  ranger's effects). Shots `cr/d*`.
- **694 (game state; new area): TRAIN's skill item 0x8B:** TRAVIS (dwarf fighter 4 / thief 5) given h5's Gauntlets of
  Dexterity readied, the special poked to 0x8B (`tr3/mk.py`; the start's load 310 as the original's load works it out);
  T, Y: fighter 5, the skills 60 72 55 45 36 20 80 20 (without the item 62 69 62 52 43 27 87 27: skill 1 at level 5 + 5,
  skill 2 read at level 7, the six after it with 0 where the unset value gave 7). The original's look `tr3/orig.sh s8b`.
- **695: the skill item 0x82** (the Gauntlets as they are): each skill +10 (72 79 72 62 53 37 97 37); Dexterity stays 17
  (the item's Dexterity power runs at READY, not at a load). `tr3/orig.sh s82`.

## Chat 186: 690-691 (Curse 2:1, TRAIN CHARACTER)

- **691 (Curse 2:1, game state; new area):** 690's start (`data/c186/tr2/mk.py`) with MARK a ranger 8 (225,001 XP) and
  LEDERA (elf fighter 4 / magic-user 4) with 23,000; MATHEW's bytes as the original's load works them out. T, Y on MARK:
  ranger 9, "MARK'S SPELLS TO CHOOSE" (1st level only, SLEEP lit: the list's last), Enter; End x2, T, Y on LEDERA:
  magic-user 5 (the costlier next level), her list over a page (FIREBALL lit, LEARN NEXT), Enter; BEGIN, ENCAMP SAVE F.
  The original: MARK THAC0 48, attacks 3, a druid and a magic-user 1st-level slot, druid spells 77-80 and SLEEP known,
  HP +11; LEDERA slots 4 2 1, FIREBALL known, HP +4. Every record byte equal but memory pointers; origin/main differs
  (MARK's spell book: no pick). Lab `data/c186/chk691`, the original's look `tr2/look.sh`, shots `tr2/b*.png`.

- **690 (Curse 2:1, game state; new area, Curse's main path: every party trains):** check 685's four-member start
  (`data/c186/tr/mk.py`) poked: MATHEW a changed fighter 9 (old paladin 9, level at the change 9) with 500,001 XP and
  300 platinum (attack level 9 and load 335 as the original's boot works them out), MARK paladin 5 with 45,001, TRAVIS
  (dwarf fighter 4 / thief 5) with 25,000, LEDERA unchanged; the dice 11111111, into Tilverton's hall (687's path); T, Y
  on each (End between), T on LEDERA (NOT ENOUGH EXPERIENCE); BEGIN, the hall's text, ENCAMP SAVE F; a `levels` file.
  The original: MATHEW fighter 10, base THAC0 49, attacks 3, saves 8 9 10 9 11, the paladin's cleric slot 1 and cleric
  spells 1-8 known, mask 0x40 -> 0x48, HP +3 (the fixed gain at fighter 10, no dice); MARK paladin 6, THAC0 45, HP +13
  (two d10s, the better, + Constitution 17's 3); TRAVIS **fighter** 5 (not thief 6: the original reads every class's
  next cost at the last class's level), THAC0 44, saves 15 11 12 13 13 (original-bugs C4 on), HP +7 ((10 + 4) / 2); 1000
  gp each. Ours could train no one in Curse (its class tables weren't found); with main chat 186's CurseTraining every
  record byte equals the original's but memory pointers. MATCH; the code before differs (levels, HP, coins). Lab
  `data/c186/chk690`, the original's look `tr/look1.sh` and shots `tr/a*.png`.
- **Not a check, Combat 92/93's request (game state; new area):** h5's Dexam fight from p108r2_door_full (tpseed
  61130505) in ours against the original's trace: all 1574 draws equal from draw 1 (`data/c186/h5/h5.sh`,
  `cmpd.py`; before, draws 4-18 were 15 colour d6s that by luck kept the stream); saved game H against the original's:
  XP equal (was 1,600 short), the memorized slots equal, record 0x19C equal; left: memory pointers and GARRET's Enlarge
  (Combat's).

## Chat 185: 689 (Curse 2:1, HUMAN CHANGE CLASSES)

- **689 (Curse 2:1, game state; new area):** check 685's four-member start, the dice 11111111, into Tilverton's hall
  (687's path); H with MATHEW lit (paladin 5, lawful good, STR 18(00) INT 17 WIS 16 DEX 17 CON 17 CHA 17): PICK NEW
  CLASS lists FIGHTER and MAGIC-USER; End, Home, S: MATHEW IS NOW A 1ST LEVEL FIGHTER. (HUMAN CHANGE CLASSES gone
  for him); End to MARK, H (the same two), EXIT; BEGIN, the hall's text, ENCAMP SAVE F. MATHEW's record in the
  original: base THAC0 44 -> 40, class 3 -> 2, saves 9 9 11 11 12 -> 14 15 16 17 17, highest 5 -> 1, the level at
  the change 5, the old paladin level 5, XP 0, class mask 0x40 -> 0x08, **thief skills from 0 to 23 36 8 14 15 11
  13 14** (ChangeClass recalcs them for any class: a non-thief's level 0 reads the 8 bytes before level 1's row, plus
  an uninitialised extra, 7 here), the THAC0 cache left at 47. Ours equal byte for byte but for the item list's heap
  pointer (0x14F, never read back); MATCH, sealed. Lab `data/c185/cc` (`orig2.sh`, shots m*.png; the first look
  `orig.sh`, k*.png), `data/c185/chk689`.
- **Screens, cell by cell against DOSBox (no check: display):** the Temple of Gond's screen with the priest's portrait
  and the place line (`data/c185/tmp1` t01 against o02); LEDERA's and SHARA's camp MAGIC (the MAGIC menu, MEMORIZE's
  list on both of SHARA's pages, the pending page, MEMORIZE THESE SPELLS?) (`data/c185/mag`, o*/c* against u*;
  `probe_camp.gd`).

## Chat 184: 687 (Curse 2:1, REMOVE writes <NAME>.GUY), 688 (Curse 2:1, the Temple of Gond's HEAL)

- **687 (Curse 2:1, game state (files); new area):** check 685's four-member start (no Pool files), the original's dice
  11111111, into Tilverton's hall as 685; REMOVE MATHEW (MATHEW.GUY, .SWG, .FX written), ADD, CURSE (MATHEW, ZAMMU... :
  ours' game copy has no other .GUY), ADD MATHEW, EXIT, REMOVE again: OVERWRITE MATHEW? NO, NEW FILE NAME: MAT2 (MAT2.GUY),
  ADD, CURSE, the first MATHEW (MAT2's), EXIT, BEGIN, the hall's text, ENCAMP SAVE F: the save deletes MATHEW.GUY / .SWG
  / .FX (the member's own name), MAT2's stay. The `files` list holds MAT2's three: **diffcheck.sh now lists a game's
  own character files beside CHRDATF*** (any .GUY, .SWG or .FX not named CHRDAT, left or wrongly kept). **MATCH** after
  one fix found by the check (new area, game state): a member added from a .GUY kept its saved THAC0, AC and damage
  bytes without its readied items' share (the original works the record out again as it loads). Original side: lab
  `data/c184/ck10/orig.sh` (`clean.py` first), `mkchk687.py`; `try.sh` now compares the files list and keeps ours' files
  (`ours_files/`).
- **688 (Curse 2:1, game state; new area):** chat 171's heal start (tilv, MATHEW 46 of 49 with 2,000 platinum), the
  original's dice 11111111: west into the Temple of Gond, HEAL's list, End x5 to HEAL (sixth; ours had Pool's nine and
  EXIT), H, PAY FOR CURE YES (1,000 platinum paid; the d4 3: HP 46, the maximum less 3), EXIT, EXIT, ENCAMP SAVE F.
  **MATCH**. Original side: lab `data/c184/ck11/orig.sh`, `mkchk2.py` (a start folder as an argument).

## Chat 183: 685 (Curse 2:1, the training hall's ADD, POOL: the Pool import from the party menu), 686 (the bar to the inn's beds)

- **685 (Curse 2:1, game state; new area):** the lab's Tilverton save with four members (MATHEW, MARK, TRAVIS, LEDERA;
  SHARA's and PHILIPPE's files left out, the count 4) and Pool files in the save folder (lab `data/c183/ck8/mk.py`):
  DURGIN.CHA and .SPC (Player 89's party A: a dwarf F6/T6), VILE.CHA (lawful evil, poked from GARRET) and DORN from a
  Pool saved game (check 100's start) as CHRDATJ7.SAV. The original's dice 11111111: east to 4,7, north (the rumor at
  4,5: Enter) to 4,3, east to 5,3, north into the hall at 5,2: DO YOU WANT TO TRAIN? YES, ADD, POOL (DURGIN, VILE, DORN
  FROM SAVED GAME J), ADD DURGIN, VILE refused ("MARK WILL TOLERATE NO EVIL!": MARK is the paladin), ADD DORN (six:
  the list closes), BEGIN ADVENTURING, the hall's text, ENCAMP SAVE F; a `files` list. **MATCH** after three fixes
  (new area, game state; found by the check): the import kept none of Pool's effects (the kept list compared JSON
  floats with ints; chat 182's import looked right only because every record gets its race's effects as it loads);
  a member from a saved game got its race's effects though the original gives it only <NAME>.SPC's (DORN: none);
  the cached movement was Pool's (6 and 9; the original works it out again: 12). The original saves from the
  party menu with no question (seen; ours too).
- **686 (Curse 2:1, game state; main path):** from the lab's Tilverton save (start G), the original's dice 11111111: check
  678's road to the bar (6,10), then four rounds of HAVE A DRINK, BASILISK (+3 to 0x4A0A each), a tip YES and its
  tale for the first three; at the fourth, 12 >= 10: "AFTER MUCH ROISTERING, THE PARTY PASSES OUT.", the party moved
  to 7,14 (the inn's beds), "YOU AWAKEN IN YOUR BEDS AT THE INN...", the clock unchanged (01:51); ENCAMP SAVE F.
  **MATCH** (no change). Seen on the way: a tip NO leads to "A SPECIAL CUSTOMER'S ARRIVED..." (the script's own
  YES/NO compare). The inn's own squares (the innkeeper, the sign) are once-only and seen in the lab's save.
- **The import's load-time work** (`PoolImport.load_time`): on Player 89's DOSBox import ours' six records equal the
  original's but for two heap pointers (+0xF2, +0x189). DURGIN's eight thief skills are Curse's table's +7 (the
  rebuild's RecalcThiefSkills adds a local it never sets; RecalcSaves leaves 7 there): kept as the original.
- **The ADD screens** (lab `data/c183/add`, `probe_add.gd` and `add/cmp.py`): ours' ADD FROM WHERE? and POOL's list
  equal the original's DOSBox shots cell for cell but the frame.

## Chat 182: 678-684 (Curse 2:1: the bar's menus, turns only, SEARCH off, LOOK, the sage's ROB, ENCAMP SAVE, a sign); saving in Curse's layout

- **678 (Curse 2:1, game state and input):** from the lab's Tilverton save (slot B, 1,7 W; start G, end F as Pool's),
  the original's dice 11111111: east, south (a rumor at 4,9: Enter), east past 5,10's sign to 6,10's bar: HAVE A DRINK,
  End and Enter (BASILISK, as the original's highlight: `ck3/o5.png`), two texts, a tip YES, the tale, LEAVE (back to
  5,10 E). **Found (new area, game state; fixed):** the wall ahead 0xC04E, original 2, ours 0: Curse's refresh 0x2E10
  reads it again when it redraws (Pool's never does; Talonius' Curse EclCall). Now `content/curse/ecl.json` rules.
- **679 (turns only):** Left, Down (turns round), Right, Right: 1,7 S, the clock unchanged. **680 (SEARCH off):** S,
  turn round, five steps east: a minute a step (00:36), no rumor. **681 (LOOK):** two steps, LOOK at 3,7, a step, LOOK
  at 4,7: 01:21. Break: 681 without its LOOKs caught (the clock). All MATCH.
- **682 (the sage Filani, 6,5):** YES, TELL THE TRUTH: ROB 1, 50, 0 (half the coins), journal 38, YOU MOVE AWAY (back to
  5,5 by the refresh). MATCH; Curse's ROB rule (the third operand as the item chance) isn't tested by it: MATHEW's two
  items are heavy (the chance falls to 0 either way; a break test with Pool's rule matched too).
- **683 (ENCAMP SAVE):** two steps, ENCAMP, SAVE F, N at QUIT TO DOS, EXIT, F2, with a `files` list (the original's
  CHRDATF names and sizes: .SAV 422, .SWG, .FX). MATCH. The original asks QUIT TO DOS YES NO after a camp save.
- **684 (a sign, a text event):** south to 4,12 (the rumor at 4,9), west onto 3,12: YOU SEE A SIGN OVERHEAD / WEAPONERS
  OF CORMYR (the once-bit, the PRESS page, then the refresh; the lab's save had seen every other sign). MATCH.
- **Saving in Curse's layout** (ours' camp SAVE; `docs/curse-changes.md` "Ours for Curse" 2): ours' save of the loaded
  Tilverton save equals the original's byte for byte up to the names (the original fills the rest of each 41-byte
  name from memory); the original loads ours' save, walks two steps and saves: byte for byte what it saves from its
  own (lab `data/c182/sv1`).
- **diffcheck:** the wall-slot ignore (0x4AFA-0x4AFF) is now Pool's checks' only: Curse's 0x4CFA-0x4CFF are script
  cells and are compared (676-683 match without it). Lab: `data/c182/try.sh <check folder> [repo]` plays one unsealed
  check as diffcheck does; `mkchk.py <n> <original's save>` makes a Curse check from the Tilverton start.

## Chat 181: Curse loads in ours; 676, 677 (Curse's first checks: Tilverton's streets)

- **The game as a setting** (Jeremy's yes, 2026-12-01 17:51): `GameData.game_id()` (`--game=`, `GBR_GAME`, settings
  [game] id; Pool by default) and `content/<game>/game.json` (folder, marker, the START.EXE tables' DS offsets, the
  new game's start, the save's offsets, the racial effects). **Content, not code per game:** Curse's addresses are moved
  into the engine's own (Pool's) layout at the edges: the script operands as they decode (`content/<game>/ecl.json`:
  Curse's 0x4B00, 0x7C00, 0x7A00 and 0x8000 banks at Pool's 0x4900, 0x6B00, 0x9700 and 0x9900; CALL keys; CLOCK's two
  operands; DIVIDE's remainder cell) and the character records as they load (`content/<game>/record.json`, `RecordMap`:
  Curse's 422 bytes into Pool's 285). Every cell and record field ours names keeps its name and meaning, so the
  ~200 references needed no change. Pool has no move tables: it loads as before (the full diffcheck and match_gate
  on the push's code, below).
- **Curse in ours, seen** (lab `data/c181/probe3.gd`, shots `shot_*.png`): a new game runs ECL2 block 1's init (YOU
  AWAKEN IN A SMALL ROOM..., the second text, PRESS BUTTON OR RETURN), the start room's walls, a step west to the
  innkeeper (WELCOME TO THE FAIR CITY OF TILVERTON, her picture); the lab's Tilverton save loads with its party and a
  step west opens the Temple of Gond (its menu still Pool's: "Ours for Curse" item 6).
- **Check 676 (Curse 2:1; `data/676/game` = curse; game copy `data/game-curse`):** the lab's slot B (tilv: the
  Temple of Gond's door, 1,7 W, SEARCH on), Left Left Up Up; the original's save of the same steps (3,7 E, two
  10-minute steps). Statediff with `--banks`: **MATCH**. Found on the way (new area, game state; fixed): Curse's
  DIVIDE also leaves the remainder in 0x7F3F and the search entry takes the square's once-only bit from it (the
  accolyte's greeting at 3,7 showed again in ours); Curse gives the dwarf and the halfling no effect 90; its effects
  are .FX files. diffcheck.sh now exports the check's game as `GBR_GAME` (ours and statediff read it).
- **Check 677 (Curse 2:1):** from the same door with the original's dice (`tpseed=11111111` in ours, `seed.py set
  11111111` in DOSBox after the load; without it the original's own dice gave a rumor at 5,7, "AS YOU ARE PASSING
  THROUGH THE CROWDS...", and ours none): six SEARCH steps east to 7,7's "THE STREET GROWS NARROW AND DIM HERE...",
  Enter at its PRESS menu: **MATCH**. Found on the way (new area, display; fixed): the original shows its own PRESS
  <ENTER>/<RETURN> TO CONTINUE for the script's "PRESS BUTTON OR RETURN TO CONTINUE." (lab `ck2/o6.png`; Talonius'
  Curse EclHMenu swaps that wording, Pool's swaps another): the wording is now per game (`press_text`).
- **Pool unchanged:** the full diffcheck on the loading commits 663/663 (1240 s) and on the run's last code commit
  663/663 (the fast set was the full set); match_gate on the loading commits (f7c91034): 70 of 70 identical. The later
  commits (game speed, the save guard, the PRESS wording) leave Pool's paths as they were (no start_speed, no record
  table, Pool's wording as content).

## Chat 180: 671-675 (never-pressed words: 5:4's GO BACK OUTSIDE, 5:5's STAY, YES and ATTACK, 1:18's MIX WITH MONSTERS); 5:3's ATTACK AS THEY SLEEP as draws

- **671 (main path, input and game state):** check 60's keys (5:4, the kitchen: "WHAT DO YOU DO?" KILL THE OVERSEER
  AND FREE THE SLAVES / GO BACK OUTSIDE / TALK TO THE OVERSEER into 0x6E82; 60 took TALK and KILL), **GO BACK
  OUTSIDE** (never pressed; End once in the vertical menu): ECL5 block 4 0xAA05, 0x4A65 bit 0 clear, so "AN ALARM
  STARTS RINGING!" at 13:33. **MATCH** (the original twice, identical but for 0x3245-0x32E6), with `banks`. Break:
  60's keys against 671's save caught (7 differences, "4A62: original 13, ours 23").
- **672 (main path, input and game state):** check 61's keys (5:5, the giants' tower: YES NO ATTACK LEAVE, NO, then
  "YOU BETTER GO LITTLE MEN." STAY LEAVE; 61 took LEAVE), **STAY** (never pressed): "'OH WELL. CAN'T LET HERDREK HAVE
  ALL FUN.'", the four giants' fight on QUICK (the party wins), the treasure left (EXIT, NO), 13:03. The fight drawn
  first: **draws identical, all 11 figures' cells agree**; then **MATCH** (the original twice, identical but for
  0x3212-0x32E5), with `banks`. Break: 61's keys against 672's save caught (29 differences). Lab `mood/f61s.sh`,
  `mood/o61.sh`; the original side wants an Enter after STAY's text (the fight waits on it).
- **673 (main path, input and game state):** check 74's keys (1:18, the tavern: MIX WITH MONSTERS / DRINK HEAVILY /
  ATTACK / LEAVE into 0x6E79; 74 took DRINK HEAVILY), **MIX WITH MONSTERS** (never pressed): "MONSTERS INSULT YOUR
  ABILITIES AND PARENTAGE.", a second menu (ATTACK / TRY TO LEAVE / INSULT BACK / JOIN IN HEAVY DRINKING), **JOIN**:
  "YOU HAD A GREAT TIME UNTIL YOU ALL PASSED OUT. YOUR PURSE IS MISSING.", the party at 2,10 S, 10:57. **MATCH** (the
  original twice, identical but for 0x3245-0x32E5), with `banks`. Break: 74's keys against 673's save caught only with
  `banks` ("6E79: original 3, ours 1": DRINK HEAVILY and MIX then JOIN end in the same state but the menu cell). The
  original eats keys while a text is still typing: wait for it before the Enter (`wait=6`). The second menu's ATTACK,
  TRY TO LEAVE and INSULT BACK are left (fights: the free for all, 25 + 20 + 5 monsters).
- **5:3's ATTACK AS THEY SLEEP (main path, game state; no check: the party loses):** check 63's keys (SNEAK OUT
  QUIETLY / ATTACK AS THEY SLEEP; 63 took SNEAK), **ATTACK** (never pressed): "A LOOSE BOARD CREAKS", the giants'
  fight on QUICK: **1,133 draws identical, all 10 figures' cells agree**, the party falls in both ("THE PARTY HAS
  FALLEN.", the original back at DOS). Two original runs, identical. Lab `mood/f63a.sh`, `f63b.sh`, `mood/ofight.sh`
  (any check's start, keys to a fight, the fight traced, keys after it, saved).
- **674, 675 (main path, input and game state):** check 61's keys at the giants' first menu (YES NO ATTACK LEAVE; 61
  took NO), **YES** (674: "AS THE GIANT TURNS IN TRIUMPH ...", "'YOU NO HURT THEM. THEM MY BUDDIES!' ... THEY TURN AND
  ATTACK YOU.") and **ATTACK** (675: straight to the fight), each the same four giants' fight as 672's on QUICK (won;
  the treasure left), 13:03. **MATCH** (the original twice each, identical but for 0x3209-0x32E6), with `banks`. YES's
  fight drawn too: **2,652 draws identical** (one lost in the original's trace), all 11 figures' cells agree. 674's end
  state equals 672's, `banks` included (both answers 0 in 0x6E82: the break with 672's keys MATCHes), so 674's break
  is 61's keys (LEAVE: caught, 29 differences); 675's: 674's keys caught only with `banks` ("6E82: original 2, ours 0").
- The input sweep's tally (`~/gbr/lab/data/c168/insw/tally.txt`): marked to 675, **285 left**.

## Chat 179: 665-670 (never-pressed words: 1:24's KILL THEM, 3:0's STAY, 1:18's LEAVE, 3:14's BREAK, LEAVE, PICK); 1:18's ATTACK as draws; statediff --banks

- **1:18's ATTACK (main path, game state; no check: the party loses):** check 95's keys (CHALLENGE ATTACK FLEE
  BRIBE), **ATTACK** (never pressed): the fight on QUICK, **14,033 draws identical**, all 31 figures' cells agree, the
  party falls in round 19 in both (the foes fleeing and guarding from round 16; "THE PARTY HAS FALLEN."). The first
  original run, cut at 9,650 draws by its 400 s limit, agreed to there (a second look). Lab `mood/f95a.sh`
  (`OSECS=1200`: the fight wants ~650 s in DOSBox), `att95_*.txt`.
- **665 (main path, input and game state):** check 11's keys (1:24, the goblin slaves: KILL THEM / LET THEM GO; 11
  took LET THEM GO), **KILL THEM**: "YOU COLDLY KILL THE DEFENCELESS GOBLINS.", no fight, 14,8 E 10:57. **MATCH** (the
  original twice, identical but for 0x3245-0x32E5). The choice's only trace is its menu answer, ECL 0x6E79 (save byte
  0xEF3: 0 KILL THEM, 1 LET THEM GO), outside statediff's 0x4900-0x4AFF, so **statediff takes `--banks`** (a check
  folder holding a `banks` file; diffcheck.sh and seal.sh pass and seal it): 0x6E79-0x6E82, the scripts' scratch cells
  (chat 166's sweep). Break: 11's keys against 665's save caught only with `--banks` ("memory 6E79 (scratch): original
  0, ours 1"); without it, MATCH.
- **666 (main path, input and game state):** check 118's keys (3:0, the brawl, seed 62620001: the fight, the pile, then
  "THE CITY WATCH CHARGES IN. DO YOU RUN AWAY OR STAY TO CONFRONT THEM?" STAY RUN; 118 took RUN), **STAY** (never
  pressed): a second menu, "THE CITY WATCH RESPONDS TO THE NOISE. DO YOU STAY TO FIGHT THEM OR RUN AWAY?" (ECL3 block 0
  0xAD89, into 0x6E79; the first menu writes 0x980A), then **RUN**: the same exit as 118's (3,11 W 21:04). **MATCH**
  (the original twice, identical but for 0x323B-0x32E6). With `banks`: 666's end state differs from 118's only in the
  menu cells (0x6E79 1 against 54, the brawl loop's count; 0x980A 0 against 1). Break: 118's keys against 666's save
  caught ("memory 6E79 (scratch): original 1, ours 54"). The second menu's STAY (a fight with the watch, four groups;
  0x4AC0 = 1 after it: the shops refuse service) is left.
- **667 (main path, input and game state):** check 51's keys (1:18, 14,8 E: "A ROBED ORC IS SITTING HERE. WHAT DO YOU
  DO?" LEAVE GREET ATTACK; 51 took GREET, 577 ATTACK), **LEAVE** (never pressed): the party put back on 13,8 E, the
  text kept, 10:58. **MATCH** (the original twice). Break: 51's keys against 667's save caught (the clock, the place,
  6 differences).
- **668, 669, 670 (main path, input and game state):** check 90's cabinets (3:14, 14,10 E: cabinet A's door, "IT IS
  LOCKED. HOW WILL YOU OPEN THE LOCK?" PICK BREAK CAST KNOCK LEAVE into 0x6E79; 90 and 91 took CAST KNOCK), from 90's
  start: **668 BREAK** (never pressed): "WITH ONE MIGHTY SWING YOU SMASH OPEN THE LOCK ...", no roll, then the files
  (journal entries 23 and 14), LEAVE the cabinets; **669 the door's LEAVE** (never pressed): 0x4AEA = 3, back to the
  cabinets, LEAVE; **670 PICK** (never pressed; seed 11111111): WHO WILL TRY TO PICK THE LOCK?, Down x5, SELECT: "YOU
  TRY TO PICK THE LOCK BUT IT IS TOO COMPLEX ...", PICK again: "YOU HAVE ALREADY TRIED ...", then BREAK and LEAVE. All
  **MATCH** (the original twice each), all with `banks`: 668's end state equals 90's in 0x4900-0x4AFF (only 0x6E79
  and the Knock caster's 0x6E7E differ), 670's equals 668's but for 0x6E7B (2 against 5). Breaks: 90's keys on 668's
  save ("6E79: original 1, ours 2"), 668's on 669's ("4AEA: original 3, ours 1"), 668's on 670's ("6E7B: original 2,
  ours 5") caught. A pick that succeeds (a thief's roll under the skill, [6BA5]) is not covered.
- **3:0's GO/STAY, STAY (main path, game state; no check: the party loses):** check 85's keys (resting in the street,
  seed 30300001: "YOU ARE ROUSTED BY THE CITY WATCH AND TOLD TO MOVE ALONG. WHAT DO YOU DO?" GO STAY; 85 took GO),
  **STAY** (never pressed): the watch's fight (ECL3 block 0 0xADE2, the same fight as 666's second STAY), on QUICK:
  **4,925 draws identical, all 44 figures' cells agree**, the party falls in round 2 in both. Two original runs (the
  first traced 32 figures only: `TPOS=64` for the second). Lab `mood/f85s.sh` (ours' side wants `RW="wait,wait,wait,wait"`
  before S: a `wait=<s>` token waits in the original only, and ours' rest is still running).
- Tally (`data/c168/insw/tally.txt`): 665-670 marked; 1:18's ATTACK and 3:0's GO/STAY STAY as "draws, chat 179 (no
  check)"; 291 words left with "!!".

## Chat 178: 662-664 (never-pressed words: 4:21 Sokal Keep's Ferran, RUN AWAY?; 1:18's FLEE and the auction's LEAVE); Curse looks

- **662 (main path, input and game state):** check 426's keys (4:21, Sokal Keep: the undead patrol's SHESTNI, the chapel,
  Ferran Martinez at 8,10 S: PARLAY, LUX, TELL THE TRUTH? LIE? RUN AWAY?), **RUN AWAY?** (never pressed): no text, the
  party at 11,11 N, 11:16. **MATCH** (the original twice, identical but for 0x3249-0x32E5). The original's walk needs 9 s
  after the chapel's step (its long text eats the next key; ours' keys are 426's). Break: 427's LIE? against 662's save
  caught (0x4A01, the place, the square's event byte); a break without the R failed only for "no save".
- **663 (main path, input and game state):** check 95's keys (1:18, CHALLENGE ATTACK FLEE BRIBE; 95 and 476 challenge),
  **FLEE** (never pressed): "THE PARTY RUNS AND ESCAPES.", Enter, "YOUR COVER IS BLOWN.", 6,2 S 10:57. **MATCH** (the
  original twice, identical but for 0x3245-0x32E6). Break: 663's keys against 95's own save (the fight's end) caught
  (17 differences, 0x4A35 among them); BRIBE's keys failed only for "no save".
- **664 (main path, input):** check 421's keys (1:18, the auction: DO YOU WISH TO: STAND AND LISTEN / MOVE IN CLOSER /
  LISTEN TO COMMENTS / LEAVE; 421, 425, 420 took the first three), **LEAVE** (End x3; never pressed): "AS YOU MOVE AWAY
  THE MONSTERS GLANCE YOUR WAY, GRUMBLE, AND TURN AWAY.", "THE AUCTION ENDS. YOU DON'T SEE WHO BOUGHT THE ITEM.", "THE
  AUCTION OVER, THE MONSTERS GRUMBLE AND TURN AWAY.'", 7,8 N 10:57. **MATCH** (the original twice). The end state equals
  421's own (664's keys against 421's save MATCH: the script keeps nothing of the choice), so 664 guards the pick and its
  pages: LISTEN TO COMMENTS' keys against 664's save fail ("no save": more pages).
- Tally (`data/c168/insw/tally.txt`): 651-664 marked; 452/454's REFUSE and KILL IT marked as chat 175's draw compares
  (no check); 299 words left with "!!".
- **Curse, seen in DOSBox (docs/curse-changes.md):** a fallen foe's unpriced items all go to the pile (10, then 9: no
  roll, no cap of 8); Feeblemind's 7 becomes 3 when an item that works Intelligence out again is readied or unreadied
  (codes 0x88, 0x8D; 0x8C keeps 7 while readied); Cloudkill by the highest level (4 dies with no save, 5 and 6 save, 7+
  untouched; both ways by a poke in the cloud), range 2 at any level; a QUICK member bandages a dying member and its turn
  ends (twice, with a control). Combat 80's save for 2.8's specials: `data/c178/fx/mkmon.py` (a real monster's records
  in place of Tilverton's royal guard) with `fs/s2`. Lab `data/c178/fx/` (`mkmon.py`, `itm10.py`, `pile.sh`, `owl.sh`),
  `fm/`, `ck/`; `fx/slots.py` takes SHOW=e5,df.

## Chat 177: 651-661 (never-pressed words: 8:13's PRINCESS FATIMA, 3:0's harbour master, 5:6's TALK and LEAVE, 6:28's wall, 3:14's cabinets); Curse looks

- **651 (main path, input and game state):** check 370's keys (8:13, PRINCESS FATIMA: YES NO ATTACK HER), **NO**
  (never pressed): "SHE SMILES. 'SO I SHALL CUT MY OWN WAY OUT. GOOD HUNTING.' SHE LEAVES.", 10:57. **MATCH** (the
  original twice). Break: 370's YES against 651's save caught (PRINCESS FATIMA in ours' party).
- **652 (main path, game state):** the same menu, **ATTACK HER** (never pressed): the fight on QUICK, 1236 draws
  identical (three original runs, the same draws), 7 figures' cells agree, CONTINUE BATTLE asked at the same point;
  NO, the summary, the pile (VIEW TAKE POOL EXIT), EXIT, "THERE IS STILL TREASURE LEFT ...": NO, 11:03. **MATCH** (the
  original twice). Break: 651's keys caught (the clock and HP, 19 differences).
- **653, 654, 655, 656 (main path, input and game state):** check 20's walk (3:0, the harbour master, 11,1 N: SOKAL EAST
  WEST BAY NONE; check 20 took EAST), **WEST**, **BAY**, **SOKAL** (each: WHO WILL PAY? End, Enter; "CATCH THE BOAT AT
  THE END OF THE PIER.") and **NONE** (back to the street). All **MATCH** (the original twice each). The boat's place
  is 0x4AC4 (SOKAL 0, WEST 2, BAY 3). Breaks: WEST's keys on BAY's save, SOKAL's on WEST's, BAY's on SOKAL's caught
  (0x4AC4), NONE's on WEST's caught (0x4A01 and the purse).
- **657 (main path, input and game state):** check 69's keys (5:6, the Bane temple's priest: ACCEPT BLESSING TALK LEAVE
  KILL THEM), **TALK** twice (never pressed: "HIS IMMENSITY, TYRANTHRAXUS, HAS SEEN FIT ...", 0x4A6A bit 8 set, then
  "I HAVE NO MORE TIME TO TALK WITH YOU ...", the menu again each time), then 69's ACCEPT BLESSING path and its fight on
  QUICK: 981 draws identical (three original runs and ours); NO, EXIT, NO: 7:44. **MATCH** (the original twice). Break:
  69's own keys caught (0x4A6A 60 / 52).
- **658 (main path, game state):** the same menu, **LEAVE** (never pressed): "THE PRIEST SHOUTS, 'WHAT'S THIS? ... A
  FIREBALL EXPLODES!", every member hit for 15 twice (two DAMAGE ops; DIRTEN left at 4), "THEY ATTACK YOU.", the
  fight on QUICK: 1164 draws identical (three original runs and ours), all 10 figures' cells agree; NO, EXIT, NO: 7:45.
  **MATCH** (the original twice). Break: 69's own keys caught (the clock and HP, 17 differences).
- **659 (main path, input):** check 15's walk (6:28, 14,3 N: THE WALL IS CLIMBABLE HERE ... CLIMB OVER WALL / LEAVE;
  check 15 climbed), **LEAVE** (never pressed): the street, 10:57. **MATCH** (the original twice). Break: 15's climb
  caught (0x49E6 and the place).
- **660, 661 (main path, input and game state):** check 90's cabinets (3:14, 14,10 E: A B C LEAVE; checks 90 and 91
  open A), **B** (never pressed): IT IS LOCKED, CAST KNOCK, "INSIDE THE CABINET YOU FIND FIFTEEN SACK(S) ...", the
  pile, EXIT, NO, then LEAVE at A B C LEAVE; **C** (never pressed): "AS YOU TRY TO DEACTIVATE THE TRAP YOU MANAGE TO SET
  IT OFF ... BROTHER SEAN IS HIT FOR 3", then the same (eighteen). Both **MATCH** (the original twice each; the trap's
  member and damage by the dice, tpseed 11111111 added to 90's keys). Breaks: B's keys on C's save and C's on B's
  caught (0x4AEB, HP).
- Two original runs of the same keys also differ at save bytes 0x3241-0x3245 and 0x32E6 (beside chat 176's 0x3246-0x32E5;
  not compared).
- **Curse, seen in DOSBox (docs/curse-changes.md):** a recast replaces a timed copy even when shorter (PROTECTION FROM
  EVIL, 200 and 90 left both became 15; a permanent copy stays beside); the turn-start effects fire once a turn
  (engulfed's count, menu redraws leave it); a party that fled loses the pile (twice, with a won control); sky indices 2
  and 5 red and green, the sun only under light cyan. Lab `data/c177/fx/` (`eff.py`, `slots.py`, `fleet.py`,
  `cell.py`, `eclpatch.py`).

## Chat 176: 640-650 (never-pressed words: 6:1's slave pen, 2:20's LEAVEs, 4:21's dead elf, 1:18's SNEAK)

- **640 (main path, input and game state):** check 40's walk (6:1, the slave pen, 7,9 N 18:35; WHAT WILL YOU DO?
  PUNCH MERCHANT / AGREE / SAY NOTHING / RESCUE BOY, check 40 took SAY NOTHING), tpseed 11111111, **PUNCH MERCHANT**
  (never pressed): a fight at once, on QUICK: 1273 draws identical, 13 figures' cells agree, and both games ask
  CONTINUE BATTLE at the same point (the guards' morale); NO, the treasure left, "AFTER YOU DEFEAT THE GUARDS ... A
  LARGE MAN IN GLEAMING CHAIN MAIL", the merchant begs forgiveness: 7,9 N 18:37. **MATCH** (the original twice: the
  same 1273 draws, the saves equal outside the run-varying bytes 0x3246-0x32E5). Break: check 40's keys caught (the
  clock and the HP, 17 differences).
- **641 (main path, input):** the same with **AGREE** (never pressed: "YOU'LL HAVE TO OUTBID ME FOR THE WAIF"):
  **MATCH** (the original twice). AGREE and SAY NOTHING leave the same compared state (the break MATCHes): the
  original's saves differ only at byte 0xEF4 (SAY NOTHING 2, AGREE 1: the menu item's index), so this guards the key
  path only.
- **642, 643, 644 (main path, input and game state):** **RESCUE BOY** (never pressed) opens HOW WILL YOU RESCUE THE
  BOY? SNEAK INTO PEN / ATTACK GUARDS / DO NOT RESCUE BOY NOW (a menu no check had shown). 642: **SNEAK INTO PEN**
  (the party at the pen's gate, 7,6 S: ATTACK / TRY TO SNEAK BY / LEAVE), **LEAVE**: 7,10 S. 643: SNEAK INTO PEN,
  **TRY TO SNEAK BY** ("THEY ARE TOO ALERT", ATTACK GUARDS / LEAVE), LEAVE: 7,10 S. 644: **DO NOT RESCUE BOY NOW**:
  7,9 N. All **MATCH** (the original twice each). Breaks: 644's keys against 642's save caught (the place); 642's
  against 643's and SAY NOTHING's against 644's MATCH (the same state: 643, 644 guard the key path).
- **645 (main path, game state):** RESCUE BOY, **ATTACK GUARDS**: the fight on QUICK, 1080 draws identical, 11
  figures' cells agree, CONTINUE BATTLE at the same point in both; NO, the treasure left: 7,9 N 18:36, no more text.
  **MATCH** (the original twice: the same 1080 draws, the saves equal outside the run-varying bytes). Break: 644's
  keys caught (the clock and the HP, 16 differences).
- **646 (main path, input and game state):** check 434's start (2:20, the small man's locked door), Up, Up, BASH,
  then **LEAVE** at LEAVE TALK ATTACK (never pressed): 14,10 E 10:57. **MATCH** (the original twice). Break: 434's own
  keys caught (0x4A04 250 / 0).
- **ATTACK at 434's LEAVE TALK ATTACK (2:20; main path, game state), compared draw by draw, no check:** check 434's
  start, Up, Up, BASH, **ATTACK** (never pressed), the fight on QUICK: 11955 draws identical (one lost in the
  original's trace, unchecked), figures 0-31's cells agree (42 figures: 32-41 unlogged without `TPOS=64`), the party
  destroyed in both: **MATCH**.
- **647 (main path, input and game state):** check 435's start (2:20, the rope guild's booth), Up, Up, **LEAVE** at
  LEAVE ATTACK SPEAK (never pressed): the script closes the booth (0x4A19 255), puts the party at 14,12 W and goes into
  the area's random roll: "ANGRY KOBOLDS" (tpseed 11111111), COMBAT on QUICK: 2179 draws identical, 18 figures, the
  same end (two members down, CONTINUE BATTLE asked in both); NO, the treasure left: W 11:02. **MATCH** (the original
  twice: the same 2179 draws). Break: 435's own keys caught (30 differences).
- **648, 649 (main path, input):** check 440's walk to 4:21's dead elf (6,13 W 10:59, WHAT DO YOU DO? LEAVE SEARCH
  ATTACK TALK; 440 pressed SEARCH and ATTACK): **LEAVE** (648) and **TALK** (649: the parley moods, HAUGHTY, "THE ELF
  IS LONG DEAD."): both **MATCH** (the original twice each). The two leave the same state (649's keys MATCH 648's
  save); 440's own keys against 648 caught (the clock).
- **650 (main path, input and game state):** check 78's start (1:18's plaza, tpseed 5151000a), **SNEAK, REMAINING
  UNSEEN** (never pressed; the choice kept in 0x4A35 from a table): "YOU SPOT A GROUP OF GOBLINS", "YOUR PARTY SLIPS
  PAST THEM": **MATCH** (the original twice). Break: 78's keys (STRIDE BOLDLY FORWARD!, FLEE) caught (4 differences).
- **JOIN TYRANTHRAXUS (5:7, the finale's vote; main path, game state), compared draw by draw, no check:** check 5's
  keys (the guards' fight on QUICK with magic, tpseed 11111111; the dragon's two pages; tpseed 22222222), THRENDER
  GRONE, BAKSHI, RHIANNON, BROTHER SEAN and DARKSTAR vote ATTACK and **PHINEAS JOINs** (the script marks his record:
  0x6C0C 129, 0x6BB8 178): RHIANNON paralysed with fear, the fight on QUICK: 2105 draws identical, the party
  destroyed (THE END!) in both: **MATCH**. Ours ends with PHINEAS at 106 HP, the others dead (the original's records
  unreadable on THE END's screen). The original's trace has no cell for DARKSTAR (figure 4; ours 25,11): the trace
  logs a cell only when it changes after the trace starts, and the guards' fight had left his cell there (not
  checked further; the identical draws, the computer's aim among them, agree). Lab `data/c176/mood/x651.sh` (the
  original by hand: `trace.py install` after the boot), `j651ours.sh`.
- **The cells above statediff's range** (chat 175's note on 0x5079): no Pool script (every ECL1-8 block, `tools/ecl.py
  dis`) reads any cell from 0x4B00 to 0x6AFF; the only script access there is the indexed write at 0x6300 + [0x4A09]
  in 7:26 and 8:27. 0x5079 (auction) and 0x507A (save byte 0xEF4, above) hold the last menu item's index, set by
  the engine and read by no script: statediff's 0x4900-0x4AFF holds every story cell the scripts read.

## Chat 175: 630-632 (three never-pressed menu words)

- **630 (main path, input and game state):** check 434's start (2:20, the small man behind the locked door), tpseed
  11111111: Up, Up, BASH, the talk, NICE, **REJECT IT** (never pressed: "I HAVE NO TIME FOR THE LIKES OF YOU ...
  BEGONE!", STAY LEAVE ATTACK), LEAVE: 14,10 E 10:57. **MATCH** (the original twice, `data/c175/mood/orig.sh 434`;
  STAY starts a fight). Break: ACCEPT, Enter, LEAVE caught (the clock, 5 / 0).
- **631, 632 (main path, input and game state):** check 432's start (4:10, the black marble crypt at 12,4), tpseed
  11111111: Up, Enter, YES (the scroll: journal 43), Enter, YES at "DO YOU WANT TO DO ANYTHING WITH THE COFFIN?", then
  **EXAMINE** ("YOU FIND NOTHING.") / **OVERTURN** ("THE COFFIN MAKES A MESS ON THE FLOOR."): both MATCH (the original
  twice each). The two leave the same state (OVERTURN's keys MATCH EXAMINE's save: only the text differs, as 628's
  NICE / SLY); SANCTIFY for EXAMINE caught (0x4A43 251). The original's save bytes 0x3212-0x3246 differ between runs
  of the same keys (not compared). Keys pressed with no wait in DOSBox drop there: `orig.sh` wants `wait=2` between.
- **RELAX (6:28; main path, game state), compared draw by draw, no check:** check 55's start, the tour, the quarters
  (5,0 W 00:58), **RELAX**: dusk, the dinner (14:58), NOTHING, SAY LITTLE OR NOTHING, back to the quarters: "YOU ARE
  ATTACKED BY FOUR GUARDS IN YOUR SLEEP" (a member dies at once), the fight on QUICK. **Seed 11111111:** the party
  destroyed (THE END!), 2260 draws identical, every figure's cells: **MATCH**. **Seed 11111114** (ours' third seed
  tried): the guards beaten, 1500 draws identical, the same HP and status: **MATCH**; then the treasure left (EXIT,
  NO), "AS YOU DEFEAT THE GUARDS SOME MORE MEN RUN IN AND ATTACK": the second wave destroys the party in both (not
  traced: the original ran it several minutes with the text still on screen). No end save, so no sealed check with
  this party. Lab `data/c175/mood/f55.sh`, `f55ours.sh` (SEED=), `remap.py` (cmpdraws input from ours' log: ours logs
  a member dead before the fight as `downcell`, first, and numbers `pos` moves among the living; without the remap
  cmpdraws reports "positions of N figures" wrongly).
- **KILL IT and REFUSE (8:13, the kobold's truce; main path, game state), compared draw by draw, no check:** check
  452's start, seed 11111111, Up x3, then **KILL IT** ("I'LL NOT GO ALONE!") or **REFUSE** ("THE KOBOLD RETREATS,
  THEN STRIKES THE WALL"): the roof collapses (5 each, two pages), "BEFORE YOU RECOVER, KOBOLDS ARRIVE", the fight on
  QUICK: the same fight either way, 6017 draws identical, 26 figures' cells, the party destroyed: **MATCH** both.
- **ATTACK AS THEY SLEEP (5:3; main path, game state), no check:** check 63's start, seed 11111111, Up, Enter, A: "A
  LOOSE BOARD CREAKS. THE GIANTS GET TO THEIR FEET", the fight on QUICK: 1133 draws identical, the party destroyed:
  **MATCH**.
- **633 (main path, input and game state):** check 3's fight (4:2, Cadorna's textile house), then **OPEN IT** for
  TAKE IT UNOPENED at the iron box with Cadorna's seal: a page, the box's treasure, EXIT, NO: 12,14 S 11:18.
  **MATCH**. The original once (the fight runs ~30 minutes there: its first 12441 draws traced, identical to ours,
  and its end HP the same as ours': the second look at the fight). Break: check 3's own keys against 633's save
  caught (0x4A17: 1 opened, 0 not).
- **634 (main path, input and game state):** check 41's walk (6:1, the two guards at the captain's door, 7,11 S
  18:35): **SHOW PASS** (never pressed; the party has no pass: the question stays up) then **LEAVE** (never pressed:
  back to 7,10 S): **MATCH** (the original twice). Breaks: SHOW PASS alone leaves no save in ours either (the question
  stays); LEAVE alone and check 41's BRIBE, LEAVE MATCH as well (neither changes the state here).
- **ASK FOR MORE MONEY and REFUSE TO GIVE (2:20, the small man with his potion; main path, game state), compared draw
  by draw, no check:** check 436's start, seed 11111111, Up, Up, BASH, then either: "YOU PRESUME TOO MUCH ... HE
  GESTURES", the same fight: 10010 draws identical, the party destroyed, figures 0-31's cells agree: **MATCH** (the
  42 figures pass the trace's 32 logged slots: run such fights with `TPOS=64`).
- **635, 636, 637 (main path, input and game state):** check 52's keys (7:23, "CHANGE TO WHAT SETTING?" BLUE COPPER
  SILVER GOLD; check 52 pressed COPPER) with **BLUE**, **SILVER**, **GOLD**, then the same walk to Yarash's desk and
  its journal pages: all **MATCH** (the original twice each). The setting is 0x4A50 (BLUE 0, COPPER 1, SILVER 2, GOLD
  3); breaks: SILVER's keys against BLUE's save and COPPER's against GOLD's caught there.
- **638, 639 (main path, input):** check 421's keys (1:18, the auction; DO YOU: FOLLOW THE OGRE / MOVE QUIETLY AWAY /
  LOOK FOR THE MAN IN PLAIN CLOTHES, check 421 took the last) with **FOLLOW THE OGRE** ("THE MONSTERS LOOK AROUND FOR
  A SCAPEGOAT ... TURN AWAY", the auction over) and **MOVE QUIETLY AWAY** ("AS YOU MOVE AWAY ...", "THE AUCTION
  ENDS"): both **MATCH** (the original twice each; one run lost a key at the plaza's menu and met goblins in a fight:
  rerun). The three choices end in the same compared state (the breaks MATCH): the original's saves differ only in
  the cell at 0x5079 (FOLLOW 0, MOVE QUIETLY AWAY 1; save byte 0xEF3), outside statediff's 0x4900-0x4AFF. So these two
  guard the key path and the walk's end, not the choice.

## Chat 174: 628 and 629 (two never-pressed menu words each); Curse's poison save seen in two fights; FIX's budget pinned

- **628 (main path, input and game state):** check 6's start (4:21, Ferran's ghost), tpseed 11111111: Up, P, **SLY** (a
  parley mood no check pressed), LUX, **RUN AWAY?** (never pressed: RANDOM 3 picks the square, the party lands at 11,11
  S): **MATCH** (the original twice, `data/c174/mood/omood.sh`; the SAVGAMF bytes at 0x323C differ between the two
  original runs, not compared). Without the seed it differed (11,11 N): the branch draws dice. Breaks: LIE for RUN AWAY
  (4A01) and seed 22222222 (8,13 N) caught; NICE for SLY still MATCHES: this script keeps no mood.
- **629 (main path, input and game state):** check 29's walk (7:22, the rocks room, SEARCH on), **MOVE ON** (never
  pressed: "A FLASH, AND YOU SUDDENLY FIND YOURSELVES ELSEWHERE"), Enter: **MATCH** (the original twice,
  `data/c174/mood/orig.sh 29`). Break: GO BACK for MOVE ON caught (the clock, 23 / 22).
- Set aside: RELAX (check 55's start, 6:28) leads to the commandant's dinner at 14:58 and its talk menus (NOTHING CITY
  MAGIC POLITICS, then TALK / SAY LITTLE OR NOTHING): a longer chain, `orig.sh 55` with `wait=4` between pages; LEAVE
  THEM (check 53) shows only with SEARCH on.
- **Curse (new area), seen in the original:** the poison save in two fights (the lab copy's royal guard given the giant
  spider's bite; docs/curse-changes.md classcal; original-bugs C4's condition met); the bite poisons only on the second
  attack; a Stinking Cloud's saved member ("IS COUGHING", "STARTS TO COUGH", the left cell drawn again); FIX's heal
  budget starts at 14 (four rests with a second cleric). No Pool difference found.

## Chat 173: no new checks; Curse's dwarf poison save (a question to the Lead), the resumed rest and FIX's rest seen

- No Pool difference found; no check added. Ours (Pool) already works the study hours out afresh at each REST, as the
  original (`camp_screen.gd` `_start_rest`).
- **Curse, the dwarf's poison save** (from two records the original wrote, +0xDF): the Constitution change is added to
  the stored number (TRAVIS 12 + 4 = 16; THRENDER GRONE, the original's import, 14 + 4 = 18), and the roll saves when
  the number is at most d20 + items: dwarves and halflings save less often. Not seen in a fight (no poisoner). A
  match-the-original question to the Lead (board 13:41; recommended: original-bugs C4, fixed by default).
- **Seen in DOSBox** (lab `data/c173/rs/`; each in `docs/curse-changes.md`): Tilverton's rest is quiet at x 5+, y 13+
  (ECL2 block 1's on-rest script); making camp clears the spell queue; **a rest resumed after the study hours ran out
  starts them again** (twice: 04:30 then 04:15 offered, +0x72 back to 4); **FIX's rest** (five times): no menu, no
  line, the clock moved on; 5:15 with five first-level slots; 5 / 10 / 11 HP short -> 0:40 / 1:20 / 1:45 (the heal
  budget's unset start behaves as 40-43). A second Stinking Cloud try: the member failed its save (turn ended in the
  cell); the saved case still owed.

## Chat 172: no new checks; HEAL listed as original-bugs C3; a Curse save before a real fight and its looks

- No Pool difference found; no check added. The Lead ruled (a) on HEAL (13:05): `docs/original-bugs.md` C3 (HP never
  lowered; the die still drawn), fixed by default once Curse plays.
- **A Curse save before a real fight** (lab `data/c172/fs/`, README.txt there): the tavern party in slot B at Tilverton
  5,10 E with ECL 4C06 = 1 and 4C05 = 1 (the carriage attacked: the next patrol roll stops the party) and spells poked
  into memory (+0x1E on, the rebuild's layout); `topatrol.sh` steps until "A PATROL SPOTS YOU", NO, and the royal
  guards' fight opens.
- **Seen in DOSBox** (each in `docs/curse-changes.md`): Magic Missile at level 1 fires one missile (twice: 5, 3; the
  guard 14 -> 11); the view stays on the party while foes act out of sight (every view change saved); a fall shows the
  skull icon with "GOES DOWN AND IS DYING" (three falls; the 9 flashes too quick to count); a member through a level-1
  Stinking Cloud (once: the cell redrawn after; nausea on the second step); the rest menu (twice: starts on minutes, D
  days, H hours; DD:HH:MM).
- Set aside: a dwarf's poison save (no poisoner in Tilverton's streets); a rest resumed after the study hours (rests in
  Tilverton are cut short within minutes: a quieter place needed).

## Chat 171: no new checks; Curse's two slips listed (original-bugs C1, C2); three more looks in the original Curse; "Ours for Curse"

- No Pool difference found; no check added. The Lead ruled (a) on chat 170's two Curse slips: `docs/original-bugs.md`
  gains a Curse table (C1 the scale-16 shops' 15, C2 the import's permanent Strength), fixed by default once Curse plays.
- **Curse, seen in DOSBox** (lab `data/c171/`; each fact in `docs/curse-changes.md`): the Weaponers of Cormyr (scale 16)
  takes 15 for a BATTLE AXE (5) and a CLUB (1), as the general store; Zhentil Keep's scale-64 shop lists x 4 and
  charges it (oil 80, mirror 100); **HEAL sets HP to the maximum less 1d4 even below what the member had** (three
  times: 46 -> 45, 48 -> 47, 45 -> 46; a slip question to the Lead). Slot E (punch.sh's tavern) remade at 5,10 E.
- **Lab lesson:** Curse's SAVGAM<x>.DAT names each member's file with its letter (`CHRDAT<x><n>.SAV` at 0x3216 + 41n):
  a save copied to another letter loads the old letter's members unless those names change too (`data/c171/mm/mk.py`).
- Set aside: the fight looks (the tavern brawl's menu has no CAST: a save before a real Curse fight is needed); a script
  writing 0x4BE6 inside an area (only the overland scripts, ECL1 blocks 80-82, behind story events or city entries).

## Chat 170: no new checks (623 landed by Combat); Curse's reading finished (all 45 units) and nine looks in the original Curse

- **623** joined the set with Combat Chat 74's landing of the USE recount (sealed by Combat; its known-differences line
  gone). No Pool difference found this run.
- **Curse, seen in DOSBox** (lab `data/c170/`; each fact's line in `docs/curse-changes.md`): a paladin's OOPS! on a
  magic-user scroll (twice; the scroll keeps its spells); a new magic-user at level 5 with nine known spells (the
  record's bytes from 0x78 by spell number); the Pool import (300 platinum, no items, the permanent Strength byte set
  to the race's percentile cap: twice, from two saves); Enter runs the highlighted item and the highlight is inverse
  (three menus); a new game at speed 4 and 7,13 E; Tilverton's temple lists HEAL at 5,000; **Tilverton's General
  Store (price scale 16) charges 15 for anything** (twice: a slip, to the Lead).

## Chat 169: 626, 627 (a potion and a wand's last charge by hand in a fight); Curse's scripts settle CLOCK, SURPRISE and CHECK PARTY; the pickpocket check seen

- **626** (4:2's ghouls and wight, chat 147's `sthr2G`, seed aeba0d61; from DOSBox twice, the same play): ELWEN QUICK;
  **DORN's first fight menu by hand:** USE (the cursor on his readied SHIELD), READY (the shield off), End x7 to the
  POTION (type 71), READY, USE: the potion goes and the turn ends; the rest QUICK; the fight's end, EXIT, F2. **MATCH**
  (the `cache` compare on), with a break test (DORN's starting item file as the original's end: DIFFERS on his items).
  DORN gets a second turn before the fight ends, so 623's stale load doesn't show here. Lab `data/c169/turn/ofpot.sh`
  (`WHO=`, `KEYS=` from the fight menu, `STOP=1` at the item page), `op*.log`, `pot1`, `pot2`, `chk626`.
- **What the first tries showed in the original:** USE on an unreadied item flashes MUST BE READIED on row 24 for a
  moment and the menu bar comes back (no screen grab caught it; Talonius' Pool v1.3 ItemsMenu: an unreadied item is
  refused before UseItem); READY is refused while a weapon and a shield fill both hands; CEDRIC's type-84 potion
  wouldn't READY even with a hand free (the class mask, likely). Ours has both rules (`character_sheet.gd`).
- **627** (the same start with a Wand of Magic Missiles, check 616's SHAZAM's record cut to **one charge**, added to
  LIRA's items (count 16): `data/c169/wand/start`; from DOSBox twice, the same play): ELWEN, DORN QUICK; **LIRA:** USE,
  End x14 (the SPEAR), READY (off), End (the wand), READY, USE: ITEM:WAND OF MAGIC MISSILES and the aim, NEXT x3 to the
  first GHOUL, TARGET; four QUICKs (LIRA's second turn among them), the fight's end. The wand goes with its last charge
  (LIRA back to 15 items) in both. **MATCH**, with a break test (LIRA's starting items as the original's: DIFFERS).
  Lab `data/c169/wand/` (`ow*.log`, `w1`, `w2`), `chk627`, `chk9627`.
- **Coverage left for USE in a fight:** a member whose next turn doesn't come after the use (623, held for Combat's
  edit); every other USE kind (scroll, potion, wand) now has a check. Set: 614 (623 held).
- **Curse (no check yet: ours doesn't load Curse):** every Curse script block disassembled again with `tools/ecl.py`'s
  two-operand CLOCK (lab `data/c169/curse/lm/`): SURPRISE is never used, CHECK PARTY once (ECL4 block 32, keyed so it
  writes nothing: seen in DOSBox twice), CALL with four keys. `mksave.py` refuses a base save without a script image
  (Curse's shipped A: an inserted patch made F unloadable, "Couldn't find bigpic0.dax"). docs/curse-changes.md has
  the rest.

## Chat 168: the input sweep (which menu words the 607 checks press); 620-625 (fight turns by hand, the locked door's PICK and KNOCK, APPROACH); USE in a fight leaves the load stale (623, held)

- **The input sweep** (a scratch, `/tmp/wt168`: before each key a replay sends, ours prints `INKEY <key> | <place,
  screen, block> | <every visible screen's menu words by row, the lit one> ; VM <the script menu's words, the lit one>`;
  the full set run three times as the capture grew, 1066-1103 s, 607/607 each; lab `data/c168/insw/`: `out/<n>.keys`,
  `tally.py` -> `tally.txt` (each menu as shown, how many checks showed it, each word pressed in how many: its hot
  letter, or Enter on the lit word), `never.txt` (words never pressed anywhere), `merge.py`). 211 menus as shown. **What
  no check pressed:** (1) **a fight turn by hand**: the 607 play fights by QUICK (the `quickall` lab key) or by AIM
  alone (576-579); CAST, TURN, USE and a hand MOVE were never pressed; (2) **the locked door's PICK and KNOCK** (shown in
  9 checks: BASH or EXIT taken); (3) script menus' other branches (the parley moods HAUGHTY, SLY, MEEK, ABUSIVE; most
  one-off story choices: content, read by the VM's opcodes the checks already run); (4) QoL and display only (the save
  list's NAME, the icon's colours, the load letters other than G). The walking screen's six words, the camp's, the
  shop's, the temple's and the treasure's are all pressed somewhere. The sweep's capture misses Enter on a list's lit
  row (the rows aren't one menu), so a list's words count only by their letters.
- **620 (main path, input and game state):** the 4:2 ghouls and the wight (chat 147's `sthr2G`, tpseed aeba0d61),
  ELWEN TURN, LIRA CAST (the list opens on the last spell lit: STINKING CLOUD) NEXT x4 to a GHOUL, TARGET, DORN QUICK,
  CEDRIC TURN, the rest QUICK. The original (`data/c168/turn/ofturn.sh`, twice: the same turns) and ours: **MATCH**;
  the same keys with QUICK for the TURNs and the cast break it (no save: the turns part). **Seen on the way (known, a
  QoL):** the original's lists (the spell list here) ignore Up / Down (MenuVertical takes Home / End and PgUp / PgDn
  only: Talonius' v1.3 MenuCore, and DOSBox: Down then C cast the last spell); ours takes the arrows (Jeremy's P33/P45,
  chat 97's note): the check uses C straight away.
- **621 (main path, game state):** check 24's start (5:3's gate, tpseed 11111111): FORCE THE GATE OPEN, then PICK (every
  member rolls d100 against open locks: fails), Up (the boulders again, PRESS), Enter, KNOCK (ELWEN's memorized KNOCK
  spent, the gate opens, the party steps to 11,8): **MATCH** (`data/c168/door/odoor.sh`). Breaks: EXIT for KNOCK
  (place, the spell kept) and no PICK (the boulders' dice shift): both caught. **Read:** a wizard-locked door (type 3) offers KNOCK to any party with a magic-user; K without
  KNOCK memorized ends the menu with the hit sound (PartyCastsKnock false), and PICK there opens nothing: ours' door
  menu does the same (main.gd `_locked_door`, `_door_choice`).
- **622 (main path, input and game state):** the same fight: ARN, BRAM and CEDRIC MOVE north by hand at their first
  menus (BRAM steps into an empty square, Enter ends the move, then QUICK; CEDRIC's step attacks the GHOUL; ARN moves,
  Enter), the rest QUICK (`data/c168/turn/ofmove.sh`, twice the same): **MATCH**; CEDRIC QUICK in place of his step
  breaks it (LIRA's HP).
- **623 (main path, game state): found, a ready edit for Combat (board).** The same fight: ELWEN and DORN QUICK; LIRA
  USE, End x7 (the MAGIC USER SCROLL WITH 1 SPELL), READY (refused: her SPEAR holds the hand), End x7 READY (the spear
  off), Home x7 READY (the scroll), USE: FIREBALL, CAST, NEXT x3 to a GHOUL, TARGET; the rest QUICK
  (`data/c168/turn/ofuse.sh`, twice the same). One difference: **LIRA's cached load (+0x102), the original 1879, ours
  1929**: the spent scroll's 50 still counted. The original's items page runs RecalcStats after every item action, USE
  in a fight too (Talonius' Pool v1.3 ItemsMenu); ours refreshes a member's load at the fight's setup and at the
  member's own turn (combat.gd), and LIRA had none after the cast. With `m.refresh_load_word()` after
  `CharacterSheet.spend_use` in `combat_spells.gd` `cast()` (lab `data/c168/use/load_after_use.patch`) 623 MATCHES and
  the full set stays 610/610 (`use/full.log`). Combat's file: a ready edit on the board; 623 is held (`seal.sh --hold`)
  and joins the set with the fix; one known-differences line until then. USE wants the item readied (the rebuild's ItemsMenu;
  the scroll's page came only once it was).
- **624 (main path, input):** the same fight: LIRA CAST, CAST (STINKING CLOUD), MANUAL (the cursor on LIRA), Up x3, Left
  x2 (a back-row GHOUL: TARGET not offered, CENTER EXIT only), Down (the WIGHT: TARGET offered), TARGET; the rest QUICK
  (`data/c168/turn/ofman.sh`, twice the same): **MATCH**; one Left fewer breaks it. The set was 611 (620-622, 624; 623
  held).
- **625 (main path, input):** check 532's start (2:15, Mendor's Library, the basilisk, tpseed 11111111): Enter, APPROACH
  (IT HISSES AT YOU., the menu now COMBAT WAIT FLEE PARLAY: ECL APPROACH 0x0D), PARLAY (the fight at once, the party's
  QUICK carried), CONTINUE BATTLE NO, Enter, EXIT, NO (`data/c168/appr/oappr.sh`): **MATCH** once ours' keys drop 532's
  `magicat=0` (532's original pressed Alt-M, this one didn't); without the APPROACH it breaks. The set is 612.

## Chat 167: the record sweep (every byte of the 285-byte record, all 607); the morale clamp; Curse's figure table

- **The record sweep** (a scratch, `/tmp/wt167`: statediff printing `REC <name> <offset>` for every byte of each member's
  record that differs; the full set, 983 s; lab `data/c167/rec/`: `full.log`, `names.txt`, `fail/`, `tally.py` per
  offset against the check's start record: ours kept the start's value O, the original kept it T, neither N;
  `tally.txt`). 115 offsets differ somewhere. **No difference in play found.** By kind:
  - *Pointers* (0x7F effects, 0xC8 items, 0xCC-0xFF readied, 0x104 next, 0x108 combat): addresses, not compared.
  - *Already handled* (memorized order 0x17-0x2B, the cleric spell book 0x33-0x6A, the cache 0x110-0x11A, the slots
    0xB2-0xB7 and base THAC0 0x2D: statediff's sets, `levels` and `cache` files): as before.
  - *Lab starts* (checks 201-244, 135, 140, ...: levels poked by hand with highest level 1; the original recounts base
    THAC0, saves 0x6D-0x71 and highest level as the character joins: chat 133's note).
  - *Derived bytes ours works out live and never stores* (Talonius' Pool v1.3 RecalcStats and the fight's setup store
    them): attack level 0x6B (the fighter level for a character of a race, else 1: ours' sweep reads the fighter level,
    combat.gd `sweep`), thief skills 0x77-0x7E (ours `thief_skill`), the fight's order number 0xBF, the item count
    0xC7 (ours writes it on export only), hands readied 0x100, the save bonus 0x101, attacks this round 0x113. O in
    every check (ours keeps the start's byte). Saved image only: one line in known-differences.
  - *A lab key:* 0x10F QUICK for BAKSHI in checks 71, 77, 80, 445 (ours 1, the original 0): BAKSHI was down before his
    turn; the lab's `quickall` stands for Q at each member's turn (the original's Q sets only the one acting:
    Talonius' v1.3 Combat 'Q'), ours' `quick_all` sets every member at once. Alt-Q (every creature, the downed too)
    matches ours'. Not a play difference.
  - *MODIFY's KEEP* (check 350, ZED): the original sets the NPC treasure share 0x85 to 1 (v1.3 ModifyCharacterMenu),
    ours leaves 0. The share counts only for an NPC-flagged member at the treasure split: saved image only
    (known-differences; a one-line ready edit for Combat's `scripts/ui/character_modify.gd`, board).
- **A new field: the event byte at the party's square** (the save's 0x3205, Talonius' v1.3 eventAtCell beside the
  wall ahead; ours' ECL 0xC04F, which scripts read): a scratch run of all 607 matched (967 s, lab `data/c167/sq/`), so
  statediff compares it from now on (a 3D area only, as the wall ahead). The save's 0x3207 (the interface state) is 2
  in 605 checks' saves, 0 in 380 and 381; ours keeps no such byte. The area script (0x1401-0x3200) isn't comparable:
  ours loads the block from the game's files, it doesn't save it.
- **The items' weight and order** (a scratch printing each item's name text, in-use byte and weight in list order, all
  607; lab `data/c167/itm/`): weight, in-use and order matched in every check, so statediff compares the weight and the
  order from now on (no longer sorted). Only the name text (0-40) differs (180 checks): the original's is a cached
  string (a trailing space; blank for gems and jewellery; a dart stack's old count, "2 Darts" with 11), ours is blank
  for most bought items and is built from the name words when shown. Saved image only, not compared.
- **The .SPC end-handler flag (byte 4) for the spells' effects: found and fixed (save export, new area).** A scratch
  comparing the flag (ours' as OriginalSave writes it) over all 607 (lab `data/c167/spc/`): 71 checks differed, every
  one the original 0 and ours 1, on the effects of 21 spells cast in the checks (Bless 1 in check 218's camp, 39, 8, 25,
  71, 52, 9, 49, 2, 17, ...): chat 152 gave every spell's effect 1. Talonius' Pool v1.3 agrees with the saves: the
  spells' common add passes the flag off but for Friends, Slow Poison, Spiritual Hammer and Cause Disease, and Enlarge,
  Strength, Stinking Cloud's caster mark and Animate Dead add theirs with it on (a second scratch with the fix,
  `data/c167/spc2/`: Enlarge 12 saved with 1 in 8 checks, added). Ours' `end_flag` now gives 1 only to those (and the
  Manual, Slow Poison's tick, disease and rot as before). Disease 0x32 and rot 0x39 are left out of the compare: ours
  always writes 1 (chat 152's repair), and 35 checks' starts were poked with 0, which the original keeps. statediff
  compares the flag from now on (`_aff_key`). Ours' play never reads the byte: only a save exported to the original
  changes (with 1 it ran the type's end handler on expiry where the original's own records run none).
- **The encounter's morale over 100 is cut to 100 as a fight starts** (main path, game state, saved image only):
  Talonius' Pool v1.3's fight setup, beside clearing 0x6E33; ours (ecl_vm.gd, at COMBAT) now does the same. Its
  known-differences line removed.
- **Curse's figure table** (lab, `trace.py` POS lines for Curse): DS:0x66BD + 4 x figure (x, y, aux, size; the count + 1
  at 0x66C0), found from chat 166's MOVE snaps (figure 6's y at 0x66D6, 10 -> 9 in the snaps' arena numbering; chat
  166 read it as "moves left") and seen live (Tilverton's tavern, PUNCH BARKEEP: 16 figures, the party at 23-27, 9-13,
  the patrons at 32-37, 11-15). The occupancy grid is DS:0x6871 + y x 50 + x: chat 166's 0x69E0 is 367 bytes into it.

## Chat 166: the bank sweep (a one-choice menu's answer, the scratch cells, the rest period); Curse's lab; ECL3.21's and 6.69's region level

- **Curse in main's lab** (Methods 10's first piece; tools/lab/README.md "Chat 166"): the lab's tools take the game as
  a setting (`GBR_GAME=curse`); Curse boots on :99 from main's own copy, a save is made to order (`mksave.py`: any
  block and square, ECL variables, XP, coins, items, as Pool's), the seed is set (the same seed gave the same tavern
  brawl screen twice, another seed a different one) and the dice trace logs every draw with its caller in Curse's
  GAME.OVR. Pool characters import: a Pool save's character files in Curse's save folder are listed by ADD
  CHARACTER, POOL (check 23's party; ARN added and saved: the first imported record to compare against). **The import,
  field by field** (lab `data/c166/imp/conv.py <pool .SAV> <curse .SAV>`, against Talonius' Curse ConvertPoolRecord,
  read only): every field the convert copies came over (name, race, class, age, HP, spells known, saves, levels, XP,
  portrait, icon, status ...); the coins become 300 platinum alone; the items go (count 0); the record is then worked
  out without gear (load 300, THAC0 0x30, AC, damage 1d2+6, movement 12, attack level 1 -> 6); **the convert's quirk**:
  Strength's permanent score becomes the race's exceptional-strength maximum when that is higher (ARN: permanent 100,
  current 18; VIEW shows the current, 18(00)). For our own import when ours loads Curse. Not yet: statediff (ours doesn't load Curse yet), Curse's fight state in the trace (Pool's DS addresses).
- **The bank sweep: a one-choice menu's answer, the scratch cells and the rest period (game state, main path; fixed,
  f8508a30).** A scratch statediff comparing the save's other banks too (0x4B00-0x4CFF, 0x6B00-0x6EFF, 0x9700-0x98FF;
  Pool's save keeps all three, statediff only 0x4900-0x4AFF) over the 607 checks (lab `data/c166/bank/`, `tally.py`:
  each cell against the check's start) found 30 cells, none in 0x4B00-0x4CFF. **(a)** The original's HMENU and VMENU
  store the answer whatever the count (Talonius' Pool v1.3 EclHMenu, EclVMenu); ours skipped a one-choice menu (check
  23: 5:4's PRESS BUTTON menu into 0x6E81, the original 0, ours the start's 13): ours now stores it (the sweep again,
  `bank2/`: 0x6E81 21 -> 8 checks, 0x6E79 15 -> 2, 0x9800 6 -> 2; no other compare moved). **(b)** Entering an area
  zeroes 0x6E79-0x6E82 as well as 0x4A00-0x4A1F (v1.3 EclInit; DOSBox: check 2's start, 0x6E7F 1 and 0x6E80 2, one
  step from 2:20 into 6:25, whose scripts never write them: both 0, `bank/o2step`; a load keeps them, `o17load`);
  ours kept them (the sweep with (a) and (b), `bank3/`: 0x6E7A-0x6E82 from 425 check-cells to 8, the encounter draws of
  checks without `tpseed`). **(c)** The rest period and percent (0x6DD2, 0x6DD3) are zeroed on every block load, a loaded
  game's too, and ENCAMP runs the on-rest without zeroing (v1.3 EclInit, EnterCamp); ours zeroed at ENCAMP, so an
  on-rest path writing neither (6:28's, 7:17's, the wilderness sites') kept 0 where the original keeps the last camp's.
  **Explained, no change:** 0x6DD2/0x6DD3/0x6DE1 in most checks (the original's side saves from the camp, whose
  on-rest writes them; ours' F2 doesn't camp), 0x6E3E (ours reads the party's size live, its memory cell 0),
  0x6DDE-0x6DE0 (main.gd's door tries, set again on a load), 0x6DC9 (the original clears the move lock as it refuses a
  step and at every walking menu, ours before the next step; no script reads it: one line in known-differences),
  the encounter cells of checks without `tpseed` (their own draws: check 17), 0x6DC6 (the original clamps the
  encounter's morale to 100 as a fight starts, v1.3 combatst; ours passes 101 and its side test gives the same: one
  line in known-differences), 0x6DC1 and 0x6DA8 (the approach distance and the training mask: ours zeroes them where
  the original keeps them, both set again before use; one line), 0x6BC3 (the character window: ours reads the record
  live), 0x980F (draws).
- **Pools' import from SECRET seen in DOSBox** (the Sources' item (2); new area, no change: ours doesn't run Pools):
  LOAD SAVED GAME, SECRET takes a Silver Blades saved game whole; the shipped party's experience and age came over
  exactly and the HP whole but MALACHITE's (dwarf fighter/thief, CON 17: 58 -> 61); pools-of-darkness.md Inbox.
- **ECL3.21's and ECL6.69's bands never use rows 7-12 (Curse, new area; no change: ours doesn't run Curse yet).** The
  region-level step code is dead (no square table holds 64-127 but 100) and NEW_ECL clears 4C00-4C1F (Talonius'
  Curse EclInit), so [4C07] is 0 there. Seen in DOSBox: [4C07] poked to 2 in a made save read 0 after the step into
  ECL3.21 and again after a walk (docs/gear-maps.md).

## Chat 165: SPIRITUAL HAMMER and a fight's setup work the record out; the plan fighter's moves; Cadorna's box room in ours

- **SPIRITUAL HAMMER's recompute (game state, main path; fixed).** The original's handler (Talonius' Pool v1.3
  EffSpiritHammer) runs RecalcStats after adding the hammer and when the effect ends and the hammer goes; ours added
  and removed the item only. Checks 209, 210 (the camp's SPIRITUAL HAMMER): CEDRIC's cached load (+0x102) 550 in the
  original, the made start's 0 in ours. `SpellCaster._hammer_on` and the effect's end now work the record out
  (`_recount`). **statediff's `--cache` (a check with a `cache` file) now compares the cached load beside the cached
  THAC0 and AC**; 209, 210 and 69 got a `cache` file (370 and 604 still match with it). Second look: on ea468d5 (before
  the fix) 209 and 210 differ on CEDRIC's load, with it both match.
- **A fight's setup works out every member (game state, main path; fixed).** The original's setup (v1.3
  InitCreatureCombatData) runs RecalcStats for every record in its creature list, members down or dead included; ours
  only for the figures it places. Check 69 (5:6, the altar's damage before the fight): DIRTEN, down as the fight began,
  kept the made start's load 0 in ours, the original's 29399. main.gd now refreshes every party record before the fight
  opens; 69 matches with the load compared (and differs before the change).
- **FLEE reads the record's cached movement: seen in DOSBox (chat 164's ruling, second look).** Check 78's start (1:18,
  FLEE escapes the goblins), seed 5151000a, Up, Enter, F: as it is, THE PARTY RUNS AND ESCAPES in the original and ours;
  with every member's +0x11C poked to 1 (the loads and items untouched), the original's FLEE fails and its fight menu
  comes (MOVE VIEW AIM USE QUICK DONE), ours "8 GOBLINS RUSH TO ATTACK."; with only DIRTEN's poked, both escape. The
  original's FLEE takes the stale byte, not the live movement, as ours since 49b64fd. Lab `data/c165/flee/` (`s78p`,
  `s78d`, `ours1.py <start> <keys> <log>`; the original by `data/c165/orunS.sh` with `SEED=5151000a`). Not sealed (a
  failed FLEE ends in a fight, where the capture's ENCAMP SAVE can't run).
- **A strength effect's end doesn't work the record out (game state, main path; fixed; chat 164's over-reach).** Chat
  164 made every strength change recompute; the original does only for a new strength (v1.3 AdjustForNewStrength), its
  ENLARGE / STRENGTH end handler (EffExtraStr) sets the strength back and nothing more. Check 227 (REDUCE lifting
  CEDRIC's ENLARGE): the original's cached load 0 (the start's), ours 550. `Strength.set_to(m, v, recount)`; the end
  passes false. **Found by the cache compare on all 607 checks** (a scratch worktree, `compare_cache := true`, THAC0,
  AC and now the load): 601 matched on 5a9413b7; 227 the only one not a hand-made start.
- **107, 114: lab starts, not play.** ARN's cached load 510 in the original, 0 in ours, ARN never viewed; in 107 the
  original's capture worked out all six members, in 114 (the same start and keys up to H) only ARN and LIRA. No
  RecalcStats in the camp menu, the party cursor or SaveGame (v1.3) explains ARN: the two captures differ, and only a
  hand-made start holds a 0 load (a real record is worked out at creation and every change). Classed with 180, 587,
  592; no change.
- **The plan fighter's move orders** (the Lead's plan-search item; `scripts/dev/plan_fight.gd`'s header):
  `<MEMBER> <round> move N NE ...` or `move to <x>,<y>`, then the member's next line for that round; `@<x>,<y>` aims
  at the foe nearest a square; `PLANFIGHT MAP` prints the ground. Three faults fixed on the way (a second-level spell
  never lit in the spell list, a multi-pick HOLD PERSON on one figure, an `@` aim falling back onto a member).
- **Cadorna's box room (4:2 event 21, 12,14) in ours, 50 seeds a plan** (party A: Player 69's door save `p69m1/b1door`
  with `p69o1/b10`'s records, 97 HP; the ogre and 22 hobgoblins, 153 HP; the party in a pocket north of a 5-wide gap,
  the band in the room south): MAGIC ON alone won 8; **the Fireball scroll on the bunch in round 1 (`@32,18`) then
  MAGIC ON 38 (24 without a death)**; the scripted Sleeps and Cloud without the scroll 12; the scroll + Sleeps + Cloud
  41 (26); + both clerics' Holds 41 (25); + BLESS 42 (31); **+ ISOLDE (13 HP, the front corner) stepping back to 23,13
  and BLESSing 44 (30)**. ISOLDE is the usual death. Lab `data/c165/box/` (`run.sh <seeds> <jobs> <log> <plans>`,
  `r50*.log`); posted to the Player.

## Chat 164: the record's recompute (cached movement, THAC0 and AC; a joining NPC's base skills); diffcheck from its folders; one headless fight timed

- **The record's cached movement (game state, main path, uncommon; fixed, 49b64fd).** The original works a member's
  movement out only where it works the record out again (START.EXE 0x1924: VIEW, an item action, a fight's setup and
  each turn, the treasure's TAKE, ADD_NPC, creation, MODIFY...: the sites ours' `refresh_load_word()` mirrors) and keeps
  it in the record (+0x11C) beside the load (+0x102); the encounter menu's party speeds (GAME.OVR 0x9484: FLEE gets
  away on the slowest) and the scripts' party survey [6C1B] read that byte. Coins taken, payments and TRAIN leave it
  (Talonius' Pool v1.3, read only: the training fee is a plain coin take, TrainingMenu recounts the base skills only).
  Ours read the live movement. **Seen:** Player 66's saves of the original (MIRA, CHRDATH6.SAV: `p66h1/bands` load 549
  movement 12; `p66i1/town8`, after her 1000 gp fee and a rest, load 1174 movement 6; `p66j1/town8b`, after READY, 144
  and 12). **Second look:** statediff now compares the byte ("cached movement", every check): on the code before,
  check 275 (the fighters' hall's TRAIN: THRENDER GRONE, original 9, ours 3) and check 580 (the ogres' spoils taken:
  ARN, original 9, ours 3) differ; with the fix they match. Ours now keeps `cache_move` (set at refresh_load_word(),
  read from a loaded record, written to saves) and FLEE and [6C1B] read it.
- **The rest of that recompute (game state, main path; fixed, d0b4b2e).** The full set with statediff's cached THAC0
  and AC compare turned on for every check (a scratch run; normally only checks with a `cache` file) found two more.
  **(a) A joining NPC's base skills:** the original's join recounts them from the levels (v1.3 AddCharToParty ->
  RecalcBaseSkills: base THAC0, saves, spell slots); PRINCESS FATIMA's monster record (MON8CHA.DAX block 104) has base
  THAC0 42, the original's save after her join 43 (cached 44; check 370), ours kept 42: one worse to hit while she's in
  the party. Ours runs apply_class_tables() at ADD_NPC now. **(b) Every recompute writes the THAC0 and AC cache:** ours
  unfroze it only at some sites; check 604 (the temple's APPRAISE left by Exit: v1.3 AppraiseMenu recounts after every
  pick, Exit too) left THRENDER's 41 in ours, 39 (his Broad Sword -2) in the original. refresh_load_word() now
  unfreezes it too (PARTY_STRENGTH reads it). With the fix the scratch run is 604/607; the three left are hand-poked
  lab starts (180's levels, recounted by the original at load; 587 and 592's made records with 0 caches), not play.
  370 and 604 now carry a `cache` file (statediff compares the cache there).
- **A raw sweep, then the load word (game state, main path; fixed, 690253d5).** A scratch statediff printing every
  record byte that differs over the 607 checks (lab `data/c164/dcfold/rawsum.txt`, `rawclass.txt`: each offset classed
  against the check's start: ours kept the start's byte, or the original kept it) showed 115 offsets, mostly pointers
  (0xC8-0x107), the order slot 0xBF, and hand-poked starts the original recounts at load (thief skills 0x77-0x7E, base
  THAC0, saves, slots, the cleric's book). **The cached load (+0x102, which the coin tests read) differed in 35
  records**: (a) **a shot spent in a figure's last turn** (13 checks: DARKSTAR 48 after check 613's fight, the original
  38, his coins; ELWEN's, PHINEAS', SWORDSMAN's arrows and darts): the original works the attacker's record out after
  each attack (v1.3 CombatAttack: RecalcStats once the quantity drops), ours only at each turn's start: use_shot() now
  refreshes; (b) **a new strength** (ENLARGE in camp, checks 174, 225, 226, 233, 234, 248: CEDRIC 550 in the original, a
  made start's 0 in ours; v1.3 AdjustForNewStrength: RecalcStats): Strength.set_to() now recalculates and refreshes
  (STRENGTH's new to-hit in the cache too: 193, 241). **Left for the next run:** 209, 210 (CEDRIC 550 / 0 after the camp's
  SPIRITUAL HAMMER: v1.3 EffSpiritHammer works the record out once the hammer is added; ours adds it without), 107, 114 (ARN 510 / 0 after the camp's VIEW of LIRA's arrows: ARN was never viewed), 69 (DIRTEN 29399 /
  0 at 5:6): each a made start's 0 where the original works a record out and ours doesn't.
- **diffcheck.sh from its folders** (Methods 10, 12:44): the set is every `data/<n>/SEALED` (all 607 sealed in one
  step), grouped by game, its run time printed; `--fast` = `core.txt` (66 checks: every screen and ECL block the
  checks reach, three times over, mkcore.py) + the checks `fastmap.txt` names for the touched files (by the screens and
  blocks each check's profile shows); `~/gbr/checks/README.md` "Since main chat 164". The old list's script and the new
  one on 0d429a2: the same 607 result lines (1003 s and 975 s).
- **One headless fight timed** (the Lead's gap item for the Player's plan search): the Slums' trolls and ogres (2:20
  0,14) from Player 61's `p61k1/pre20` (party A, 2:20 6,11 S; slot H -> G by `data/c50/slot.py`), the walk as the
  original was sent it (18 keys), then `tools/lab/planfight.sh` with a plan: **100 fights (50 seeds x 2 plans) in 207 s
  at 4 at once** (~2 s of wall time a fight, ~8 s per core, the build included). Both plans (everyone QUICK; QUICK with
  MAGIC ON) lost all 50 (12-13 rounds; TAVIN down every time). Lab `data/c164/tr/` (`run1.sh <seeds> <jobs> <log>`).

## Chat 163: Esc at a script's WHO (check 619); bug 28; a portrait stops a menu's picture turning (5:7's dragon)

- **Esc at a script's WHO with no EXIT (input, main path, rare; fixed, check 619).** Talonius' Pool v1.3 charhlp.pas
  SelectChar: the menu hands Escape back as no key, which clears the pick and keeps asking; Home from no one walks the
  list to its last member; End from no one follows a nil record; Enter or S leave with whatever is picked, nil too
  (bug 28). Filmed at 3:0's tavern from check 484's start (`data/c163/o619.sh <out|-> <keys...>`): WHO WILL GAMBLE?
  SELECT, End lit BAKSHI, Escape lit no one (the question kept), Home lit PHINEAS, Enter: YOU HAVE 1 PP. (his). Ours
  did nothing on Escape (End, Escape, Home lit THRENDER GRONE). The Lead's (b) + (c) (2026-11-28 11:27): Escape
  un-lights, Home lights the last, End the first, SELECT / Enter with no one lit do nothing; the nil read is bug 28 in
  docs/original-bugs.md, not reproduced. Check 619: check 484's keys with End, Escape, Home before the pick; DIFFERS on
  ebba8cf (0x4A0D: original 133, ours 128), MATCH on b6f0e6a. The picks with EXIT (TRADE TO?, CAST SPELL ON WHOM) were
  matched by main chat 93 (check 316).

- **A portrait stops a menu's picture turning until a step (display, main path: the finale; fixed in main.gd, no check:
  lab runs never animate).** Chat 160's open question (which pictures take the picture loader's clearing branch): Talonius'
  Pool v1.3 eclmenu.pas DisplayPortrait (a head-and-body picture: PICTURE with a head set, or an approaching figure
  arriving as one) clears the flag a menu needs to turn a picture; the walking loop sets it after every step's on-move
  entry, before the square's event; PICTURE 255 taking a picture down sets it. Pool's ECL scanned for an animated
  picture after a portrait with no step between (`data/c163/ecl/`, `data/c163/anim_ids.gd` lists the animated PIC
  blocks): 5:7's audience hall, TWO GUARDS MOVE TO BAR YOUR PATH (head 12), COMBAT, then THE DRAGON LOOKS AT YOU WITH
  INTEREST (PIC5 66, three frames) at PRESS BUTTON OR RETURN TO CONTINUE. Filmed from check 5's start
  (`data/c163/drg/odrg.sh`; the original eats the first Up after a load): the dragon held its first frame for 8 s;
  with 0x4A6D bit 4 poked into the save (the guards dead: no portrait) it turned (three frames in 3.6 s). Ours turned
  it both times (filmed after the guards: ours before the fix cycled three frames at that menu, windowed on :98 with
  `drg/drgW.sh`; after it, the first frame held); now `_pic_drawn` (main.gd). The other candidates (3:0's boat, 5:4's kitchen, 6:1's pens, 7:23's
  fountain) follow a step directly.

## Chat 162: the fight's menus' extended keys, Space in MOVE, Enter at the aim cursor, SPEED at its ends (checks 613-615) and the treasure's F10 (check 617), Combat's files: ready edits; City Hall's Bivant and Zhentil rewards (check 616); the LOOT page's names; bug 27, MEMORIZE after a drain (check 618)

Talonius' Pool v1.3 (read only) gave each rule; each was filmed in DOSBox at check 84's goblins (RHIANNON's hand turn,
`data/c162/o61x.sh <out> <keys...>`, as check 597's start) before a line changed.

- **Alt-M and Alt-Q only at the fight's main menu (input / game state, main path; resets the streak).** combat.pas
  CombatMenu keeps Alt-Q / R / X / M among extended keys; DONE's, SPEED's and AIM's menus (MenuHorizontal without its
  reinterpret flag) drop every extended key. Filmed: DONE, Alt-Q kept GUARD DELAY QUIT SPEED EXIT; AIM, Alt-M kept AIM:.
  Ours took QUIT and MANUAL (KeyBurst.menu_key kept M / Q for every fight menu). **Check 613.**
- **Space does nothing in MOVE (input, main path; resets).** MoveMenu's loop ends on Esc and Enter only; Space comes back
  as ' ' and its case's else (CENTER). Filmed: MOVE, Space, Up stepped her (MOVE LEFT 9, then 7 after a second Up: the
  first step's redraw lags 1.5 s under load). Ours' ui_accept took Space and left MOVE. **Check 614.**
- **The aim cursor's Enter and Shift+F1 (input, main path; resets).** ManualAimCursor loops until Esc, Enter, E or T and
  tests scan codes as letters: Enter or Shift+F1 (0x54, 'T') ends it whether TARGET is offered or not, and with no target
  there the AIM: menu comes back, as EXIT; F9 (0x43, 'C') is CENTER (filmed: the view moved, identical to C's). Ours'
  Enter did nothing without TARGET, Shift+F1 and F9 nothing. **Check 615** (A, M, Shift+F1, E, A, M, Enter, E).
- **SPEED offers SLOWER only below 9 and FASTER only above 0 (display, main path; no reset):** filmed GAMESPEED (0) :
  SLOWER EXIT; ours always showed both (the camp's had it since chat 91).
- The edit is in Combat's combat_screen.gd (main's standing permission ended 04:00): the ready patch
  `~/gbr/lab/data/c162/fightkeys.patch` (applies to 3f5552f; checks 613-615 MATCH with it, DIFFER without: lab
  `data/c162/chk613`-`chk615`, sealed by Combat with the patch). Combat 71 had taken 610-612 for Up / Down at the
  treasure, shop and temple menus.
- **The treasure's F10 is DETECT (input / game state, main path; resets).** postcbt.pas LootMenu switches on the scan
  code's letter: F10 (0x44, 'D') casts the lit member's Detect Magic where DETECT is offered (with none memorized the
  original casts an unset spell number: ours does nothing). Filmed at check 571's chest (BAKSHI lit): F10, then VIEW TAKE
  POOL SHARE EXIT, the spell spent. Ours did nothing. **Check 617** (check 571's keys with F10 for D): DIFFERS on main,
  MATCHES with `~/gbr/lab/data/c162/f10.patch` (treasure_screen.gd, Combat's: one entry in the menu's key map).
- **P158, City Hall's rewards (matches; check 616).** 3:8's clerk (0x9D1A) sets [6E7F] to 255 before each report, then
  each report's handler sets its own coins and item list (tables at 0xB5ED / 0xB604 / 0xB61B / 0xB632 by the report's
  number) and TREASURE pays them: Bivant's boy (number 3) item list 51 (ITEM3 block 51: TWO-HANDED SWORD +1 +3 VS UNDEAD,
  four CLERICAL SCROLL WITH 2 SPELLS), Zhentil's mission (14) coins and gems only. Filmed both in one visit (mksave J I
  3 8 4 5 E 4AA9=254 4AB4=254; 3,208 then 2,125 experience each); ours the same (check 616 MATCH before the change).
- **The LOOT page's names (display, main path; no reset).** The original names a TREASURE list's items from their name
  words (LOOT: TWO-HANDED SWORD +1 +3 VS UNDEAD); ours took the record's cached name ("vs. Undead"). Other records differ
  more (ITEM4 block 30's "Clerical Scroll of Restoring Level(s)" is a CLERICAL SCROLL WITH 2 SPELLS by its words;
  "Flask OF Oil Flask(s)", "Sheet(s) OF Gold": lab `data/c162/p158/names.gd` lists them). main.gd `_after_fight` now
  names every TREASURE item as the shop does.
- **The original's bug 27: a level-drained caster memorizes past his slots (game state with ORIGINAL'S BUGS on, main
  path after a drain; resets).** camp.pas SpellSlotsRemaining returns a byte: slots less the spells held at that level.
  A drain lowers the slots and keeps the spells, so the count wraps. Filmed (`data/c162/mem1/om.sh`): check 84's start
  with BROTHER SEAN's 1st-level cleric slots poked 3 -> 1 (two Cure Light Wounds held): CAN MEMORIZE CLERIC SPELLS: 25
  (DisplaySpellSlots' String[2] of 255), MEMORIZE took two Resist Cold, saved pending (136, 136). Ours refused (a
  negative count). party_member.gd `slots_left` now wraps with the switch on, capped at the record's 21 spells (the
  original writes past its array); fixed by default (docs/original-bugs.md #27). **Check 618.** Not changed (Combat's
  camp_screen.gd): the count shows "255" where the original shows its first two characters, "25" (display, to Combat).
- **P58's Esc:** the original's Esc on the walking screen (2:20, check 84's start) left the screen unchanged, so ours'
  Esc opens the message log too (H as well; never in a lab run or a replay).

## Chat 161: the menus' extended keys as letters (Del SHARE, F7 APPRAISE, F8 BUY, Shift+F1 TAKE, Shift+F3 VIEW); APPRAISE's EXIT and the load; F-keys, Alt and Ctrl keys light the first member; ORDER's wrap (checks 602-609)

Talonius' Pool v1.3 (read only) gave each rule; every one was filmed in DOSBox before a line changed. The menu routine
(MenuHorizontal with its reinterpret flag) ends on any extended key and hands back the scan code as a character, so a
caller's letter case takes some extended keys as letters, and the member step (SelectPrevNextChar) takes the first
member for any code but Home (0x47) / End (0x4F).

- **Del is SHARE, F7 APPRAISE, F8 BUY, Shift+F1 TAKE, Shift+F3 VIEW (input / game state, main path; resets the
  streak).** The treasure's VIEW TAKE POOL SHARE EXIT (postcbt.pas), the shop's (shop.pas) and the temple's
  (temple.pas) menus switch on the letter without testing the extended flag except for P (POOL, Down's 0x50) and the
  temple's H (HEAL, Up's 0x48). Filmed: the treasure after check 100's kobolds (End, Del: VIEW TAKE POOL EXIT, the coins
  shared), 3:0's arms and armour shop (Shift+F3 opened VIEW, F8 the BUY list, Shift+F1 after POOL the coin page, Del
  shared: the party at its load, the rest pooled) and 3:0's temple of Tyr (F7 APPRAISE : GEMS EXIT, Del shared).
  Ours did nothing on any of them. Checks **602** (the treasure: End, Del, T, Enter: BRAM takes the sword),
  **603** (the shop: Shift+F3, E, F8, E, P, Shift+F1, E, Del, E, N), **604** (the temple: F7, E, P, Del, E).
  Not filmed: the treasure's F10 (0x44, D: DETECT; with no Detect Magic memorized the original casts an unset spell
  number) and Shift+F1 / Shift+F3 there (the same code as the shop's). Ours' F3 quick load (P56) now takes plain F3
  only: Shift+F3 had restarted the scene.
- **APPRAISE's EXIT works the load out again (game state, main path; resets).** AppraiseMenu (money.pas) runs
  RecalcStats on the member after every key that ends its menu, EXIT and Esc too. Check 318's start has a stale cached
  load (THRENDER's 721 under his 5,146 coins); after POOL his cached load wraps and SHARE gives him a wrapped count:
  the pile keeps JEWELRY 55513 (filmed, **check 605**, matching ours already). After APPRAISE, EXIT the original's
  SHARE empties the pile (check 604); ours' EXIT kept the stale load (shop_screen.gd, temple_screen.gd).
- **The other extended keys light the first member (input, main path; resets).** Chat 160's rule held for every
  extended code the original's BIOS types: on 6:1's walking screen, at BUY PASS and at the camp, End End then F1, F5-F8,
  F10, Shift+F1, Alt+F1, Alt+X, Alt+V, Alt+1, Ctrl+Left, Ctrl+Home, Ctrl+End, Ctrl+PgDn, and at the camp Ins and Del,
  lit the first member; Ctrl+Up, Alt+Up and Ctrl+A did nothing (no code in that BIOS, or a control code). Ctrl+F1
  opens DOSBox's own keymapper: never send it. Ours did nothing on them (chat 128's "Alt+A does nothing" saw only
  that AREA didn't open). main.gd `_ext_first_member_key` (ours' F2 / F3 and the lab's F4 / F9 kept), camp_screen.gd
  the same for CAMP, MAGIC, ALTER and ORDER's SELECT. Checks **606** (F7 on the walking screen), **607** (Alt+X at
  BUY PASS), **608** (the camp: End End, Del, EXIT; BUY PASS robs the first member).
- **ALTER's ORDER (game state, main path; resets).** OrderMoveUp / OrderMoveDown wrap: at PLACE, Home on the first
  member moves him to the end, End on the last to the front (filmed). At PLACE EXIT Up, Down and Left do nothing and
  move no light; at SELECT EXIT every extended key but Home / End lights the first member. Ours stopped at the ends,
  moved the member on Up / Down and the menu's light on Left / Right. **Check 609** (SELECT, Home, Down, PLACE).
- **Not changed, to the Lead (Requests):** Up / Down at the treasure's, the shop's and the temple's menus step the
  member in ours since 2026-11-12; in the original they do nothing (filmed at the treasure: End, Down, Down kept BRAM;
  the shop and temple by the code; TAKE's MONEY ITEMS EXIT the same). Main path, game state through the next choice
  (BUY, TAKE): whether P33 (Up / Down in lists) covers it.
- **VIEW's MOVEMENT while Hasted or Slowed (display, main path; no reset).** The page shows the member's movement times 2
  with Slow's effect (42), div 2 with Haste's (39), a byte (viewchar.pas): filmed from check 186's start (LIRA drinks the
  Potion of Speed in 3:0's camp: MOVEMENT 9, then 4). Ours kept 9 (character_sheet.gd). No check (display).
- **Matched by the code, not changed:** ROB's items (the chance lowered by heavy items for the rest of the member's
  list), BASH's table (Strength 19+ never opens a plain door), a barred door's KNOCK (offered with a magic-user, cast only
  with Knock memorized), the training hall's menu (only Home / End among the extended keys:
  chargen.pas, Combat Chat 57's rule); the item lists (MenuVertical: Home, End, PgUp, PgDn only); SAVE / LOAD WHICH GAME
  (no extended keys); GAME SPEED.

## Combat Chat 71: Up and Down do nothing at the treasure's, the shop's and the temple's menus (checks 610-612)

Main chat 161 filmed it and asked; the Lead answered "match the original" (2026-11-28 06:16). Up (0x48) and Down (0x50)
reach these horizontal menus as the letters H and P, and HEAL and POOL test the extended flag, so they do nothing; only
Home / End step the member. Ours stepped the member on Up / Down there (since 2026-11-12), so a TAKE, BUY or HEAL after
Down acted for another member (game state, main path; resets the streak). Lists (the LOOT list, the BUY list, the
temple's cures, the coin lists) keep P33's Up / Down. Each check's original end filmed in Combat's lab DOSBox
(combat71/o610.sh, o611.sh, o612.sh), each with End then Down, Down:
- **610** (8:27's treasure after check 100's kobolds; check 602's keys with Down, Down after End): the menu keeps BRAM
  lit; Del, T, Enter: BRAM takes the sword. The end save's member files are byte-identical to check 602's.
- **611** (3:0's arms and armour shop from check 293's start): End, Down, Down, P, B, Enter: BRAM buys the HAND AXE;
  E, Del, E, N.
- **612** (3:0's temple of Tyr by check 604's walk): End, Down, Down, P, H (BAKSHI, HOW CAN WE HELP YOU?), End, End,
  Enter (CURE LIGHT WOUNDS: 100 gold), Y: BAKSHI 4 -> 7 HP; E, Del, E, N.
On origin/main before the fix all three differ (610: BRAM's items; 611: BRAM's coins; 612: BAKSHI's HP); after it all
three match (and 602-604 still do).

## Chat 160: P156's TEXT SKIP; P157, P151 fixed; P147, P154 match; the camp loops' extended keys (the knot at SPEED); the extended keys at script menus and the walking screen (checks 600, 601); the gate list's gap

- **P156 built (QoL, Jeremy's decision 2026-11-27 20:04): SETTINGS' TEXT SKIP**, on by default (`scripts/game/text_skip.gd`,
  main.gd `_text_skip`). A key or a left click during a script text's timed hold (the WAIT state: its typing time and
  DELAY, no scripted walk) ends the hold at once and is used up, after a 0.3 s floor from the hold's start; a held key's
  repeats and keys inside the floor stay type-ahead as before. PRESS RETURN pages, questions, menus and inputs wait as
  before. **Off in every lab run** (OriginalBugs.lab_run(): --keys=, tpseed=, GBR_ORIGINAL_BUGS=1; and the bot's
  --play=): the checks keep the original's meaning of a key typed during a hold. A RECORD MY GAME replay plays the
  session's own switch (GBR_ORIGINAL_BUGS=0). Lab (GBR_ORIGINAL_BUGS=0, `timed=`): 6:25's approach to the Buccaneer
  base and 6:1's camp from check 39's start: keys 450 ms apart skip four holds (448-454 ms into each), 170 ms apart one
  (338 ms); off, none. Listed last in SETTINGS (page 2: T would have toggled it before TACTICS FOR QUICK on page 1).
- **P157 fixed (display / text timing, main path; no reset): 6:28's walk back from the dinner.** 0xB453 walks the party
  home a square at a time through 0x9B0E (a step in 0xC04B-0xC04D, CALL 0x2C90, DELAY, ten times). The original's 0x2C90
  redraws the view and the place line only (Talonius' Pool v1.3 confirms: map view and misc info), so the dinner's
  last line stays up. Ours walked each one-square move as a 0.22 s step with the text held back till it arrived
  (`_held_message`, from the first timed playback): the line went off and came back at every step (lab, check 55's
  start, RELAX, NOTHING, SAY LITTLE: the text blank at 7,6, back at 6,2, ...). Now a one-square scripted move is drawn
  at once (main.gd `_adopt_position_from_vm`: a walk only for longer moves); the text stays (7,5, 5,2, 5,0).
- **P151 fixed (display, main path; no reset): a wilderness encounter's figure.** DOSBox from check 20's start (WEST
  passage, the pier, STAY, the walk to 16,26 S: YOU SPOT A GROUP OF LIZARD MEN, `data/c160/p151/o_liz.png`): the
  original draws sprite 57's middle frame over the map and the rider, all 469 pixels at the screen's 56,32 (the 3D
  view's own frame offset, the 88-pixel view's corner 16 pixels into the 120-pixel map). Every band's distance table
  (7:26 0xB0A8) holds 0, so ours' ENCOUNTER_MENU arrived at once and showed its picture 0 (the same "scaly warrior"
  for every wilderness encounter: Jeremy's merchants and stirges). Talonius' Pool v1.3 gives the rule: off the 3D map
  the middle frame whatever the distance, and no close-up. Ours now: ecl_vm `_arrived` and main's timer keep the figure
  on the overland, `_overland_view` draws it (`_draw_frame`). Same keys in ours reach the same encounter; the screens
  differ in 6 pixels, the rider's animation frame under the figure (pre-existing, not chased).
- **P147 (the original's script, no change): the pyramid's equipment.** 7:23 0xA6E3: each DESTROY THE EQUIPMENT breaks
  pieces until a RANDOM 9 gives 0, ten pieces in all, so about a third of the time the first DESTROY reaches YOU HAVE
  DESTROYED THE LAST PIECE OF EQUIPMENT. The place line without coordinates: the init writes 0x49FB = 1 (0x9BF7).
- **P154 (matches): the large kobold cave's right-hand wall.** Jeremy's 17:40 recording starts at 8:13 14,9 N (quick
  save) and goes Right, Up (15,9 E). DOSBox (`mksave.py J I 8 13 13 9 E 4A8E=1`, then I's jump; and 9,15 E) against
  ours with the same save and keys: 13,9 / 14,9 / 15,9 E, 13-15,10 E, 9,15 and 9,14 E all match pixel for pixel. The
  uneven right-hand pieces at 14,9 E are the original's (`Claude outputs/p154_original_14-9E_15-9E.png`).
- **The camp loops' extended keys (DOSBox from check 20's start, ours the same keys, 34 screens): match** except one
  display difference. Camp and MAGIC: Up, Down and digits do nothing, End / Home light the next / previous member;
  the light carries through MAGIC, its EXIT and ALTER; ALTER's Down lights the first member (both); SPEED's and PICS'
  End, Down and digits leave the light. **Found, fixed (display, main path; no reset): GAME SPEED's message kept the
  view frame's knot** (the gold corner at column 16, row 16) in the original (from a fresh camp: ALTER, SPEED, FASTER,
  EXIT; ORDER and PICS too); ours drew the plain rope from SPEED on (`camp_screen.gd` `_show_speed`, Combat's file).
  DROP's NO drops the knot in both.
- **Found, fixed (game state and input, main path; resets the streak by Q35): the extended keys at a script's horizontal
  menu.** DOSBox at 2:20's COMBAT WAIT FLEE PARLAY (check 84's start): End / Home step the lit member (wrapping), and
  **every other extended key the menu hands back lights the first member**: Down, Up, Left, Right, and the digits but 1 / 7
  (the keypad's keys: 2, 3, 5, 8 filmed). Talonius' Pool v1.3 reads the same (its member step: Home the one above, End
  the next, anything else the first). Chat 123 had seen "the arrows nothing" at 7:23's YES / NO, with the first member
  lit. Ours left the light, so a script acting on the lit member could take another: 6:1's BUY PASS after End End Down
  robs THRENDER in the original, the third member in ours. main.gd (`MENU_FIRST_MEMBER_KEYS`); all 22 lights of the
  film now match. **Check 600** (check 471's start and keys with Down after End End; end `o600F`): DIFFERS on 94abb99
  (THRENDER's coins 108 / 144), MATCHES on edc0f80.
- **Found, fixed (game state and input, main path; resets the streak): the walking screen's other extended keys.** The
  walking loop hands every extended key but the four arrows to the same member step (Talonius' Pool v1.3; DOSBox from
  check 20's start, End End then each): **PgUp, PgDn, Ins, Del and the keypad's 3, 5, 9 light the first member; 0
  does nothing** (chat 122's "3, 5, 9 and 0 nothing" was seen with the first member lit). At a script's menu 0 does
  nothing too (6:1's BUY PASS: 0 kept the third member; 4, 6, 9, PgDn, Del lit the first). Ours did nothing on the
  walking screen and took 0 at a script's menu: main.gd `WALK_FIRST_MEMBER_KEYS`, the menu's digits 2-9. All 24 + 17
  lights now match, and the wilderness's 18 (7:26 20,29 E after the West boat: the same keys, the same rule). The camp
  and MAGIC menus (every extended key but Home / End lights the first member) already matched (20 lights); at WHO,
  PgDn, 5, 3 and Del do nothing in both. **Check 601** (check 471's start: the jump, End End PgDn on 6:1's walking screen, then BUY PASS:
  THRENDER robbed; end `o601F`): DIFFERS on 94abb99, MATCHES on e95b5d0. F1 and F4-F10 are extended keys too (the
  original's member step would take the first member); ours keeps them for its QoL and lab keys: not changed.
- **The gate's list had stopped at 597:** `~/gbr/checks/diffcheck.sh` never got 598 and 599 (chat 159 sealed them and
  counted 587; every run since printed 585/585). Now 598-601 are in the list (589), the script swapped in one step
  after a full run of the new copy. **The lab's `dck` copy wrote into the shared game folder:** its `data/game` is a
  link to `~/gbr/checks/data/game` and `cp -r` copied the link, so lab checks wrote their F / G slots there (only those:
  the official gate deletes them from each copy, so its results stand) and parallel lab checks clobbered each other
  (598, 600, 601 "no save" at 4 jobs). The lab copy now uses `cp -rL`.
- **The fight's DONE menu (check 84's goblins): the same words and the same member after QUIT.** Fight screens can't be
  compared from a `--keys` replay: `CombatScreen.paced()` is off there and ours centres each member (DARKSTAR's turn:
  the view two columns over). At RHIANNON's DONE menu ours also drew two wall pieces in the view's right column the
  original leaves out (same view origin): to Combat, to check paced (board).
- **Sources' Curse (1), confirmed:** Talonius' Curse v1.3 and Curse's GAME.OVR 0x1E7EC-0x1E95A (curse.md Inbox).

## Chat 159: P142 and P145 (match); Enter at REST's menu and at ORDER (checks 598, 599); the menu calls' Enter and Space swept; AIM's cursor Space, MODIFY's Enter filmed

- **P142 (matches):** 3:14's thieves (ECL3 block 14, 0xAC4C): NO goes to 0xB343 (SPRITE_OFF, PICTURE 255, EXIT). DOSBox
  from check 89's start (7,5 W, one step west): the picture goes, the view is redrawn and WILL YOU CHASE THEM? stays over
  the walking menu, through a turn too (P125 / P134's rule); ours the same (windowed, same start and keys).
- **P145 (filmed, matches):** the original walked from the Player's played save p21a3 `bane` (1:24 map 31, 15,4 W; no
  jump) along row 4 and column 4 to 0,11, west off the edge into GEO1 block 24 (map 31's on-move table 0x99A8: west ->
  map 24 at 14,11), then to 15,15 (two orc patrols and an ogre band on QUICK). From 15,15 facing west: no wall, Up walks
  to 14,15 (06:39 -> 06:40); from 14,15 facing east: the wall, Up blocked. Ours from the original's saves at both squares
  (`data/c159/o145F`, `o145W`): the same 3D frame and the same steps. A one-way wall in the data, both games.
- **The 35 menu calls' Enter and Space (GAME.OVR, stub 0x3C5:0x2A):** only four callers test 0x0D after the call
  (the script's menus 0x8BB9, AIM's cursor 0x1596E, MODIFY 0x1BAE8, REST 0x24535) and one exit set holds it (ORDER,
  0x1905A: Enter, P, S); none tests 0x20 (Space acts only through the fight's main menu's set, known). MODIFY's test is
  dead (only extended keys reach it): DOSBox, check 365's keys with Enter for Down: Enter did nothing, as ours. The
  list routine (0x2D8AC) returns the lit line on any key the menu routine passes back but G O I Q (extended), P, N, E,
  Esc: Space takes the line, as ours' vertical menu.
- **Found, fixed (game state and input, main path; resets the streak by Q35): Enter at REST's menu.** REST's loop
  (0x244FB-0x2461C) turns Enter into R whatever word is lit (0x2458C) and starts INC / DEC on the minutes at every REST
  (0x244F7). DOSBox at 3:0's camp (check 391's start): R lights MINS (the camp word's place), Enter goes back to the
  camp menu with REST lit (REST TIME 0); MAGIC's REST lights INC, Enter rests (Up then Enter: 5 minutes, the watch
  rousts the party at 11:03); Esc goes back with the light kept. Ours took Enter as the lit word: MINS (nothing), or
  INC from MAGIC (5 minutes more, no rest). `camp_screen.gd` (Combat's). **Check 598** (391's start: ENCAMP MAGIC REST
  Up Enter, GO at the watch); DIFFERS on 0b503b8 (no end), MATCHES on 5d7a3ca.
- **Found, fixed (input, main path; resets the streak by Q35): Enter at ALTER's ORDER.** ORDER's loop takes Enter as
  SELECT / PLACE whatever is lit, the light kept (DOSBox: ALTER ORDER '.' (EXIT lit) Enter: BROTHER SEAN HAS BEEN
  SELECTED, PLACE EXIT with EXIT lit); ours took EXIT. **Check 599** (391's start: ALTER ORDER '.' Enter End End Enter,
  THRENDER third); DIFFERS on 0b503b8, MATCHES on dfdcea5.
- **Found, fixed (display, main path; no reset):** REST's Up / Down change the time and leave the light where it is
  (DOSBox: MINS stayed lit; REST's loop maps the scan codes to I / D itself, 0x24546); ours lit INC / DEC (0ba43e0).
- **The event picture after LOOK (the post's (c), by the code):** a menu animates a picture only while DS:0x84E0
  (PICTURE, 0x15F8; also 0x7B09) and 0x84E1 are both set; 0x84E1 is set by a step's arrival (0x4223) and a 3D redraw
  (0x1684) and cleared only on one branch of the picture loader 0x7A21 (stub 0x2B:0x48: its call of 0x79E4, 0x79E7,
  and 0x7B77; the loader is called by PICTURE at 0x158C, ENCOUNTER_MENU at 0x2D88 and five more handlers, 0x1188,
  0x3033-0x32A8). LOOK touches neither flag, so an event's picture shown by LOOK animates at its menu as after a step,
  as ours. Left open: which pictures take the clearing branch (those then hold their frame at the menu until a step;
  ours turns them), display only.
- **Matched (filmed):** Space at AIM's cursor with TARGET offered (check 84's goblins, RHIANNON's hand turn, `oaim.sh`:
  the screen unchanged in both; 4537c87's by-the-code rule for the fight's cursor). The temple's CAST CURE ANYWAY (NO
  lit) and PAY FOR CURE (YES lit), row 24 pixel for pixel. Ours' AIM opens on the nearest enemy with TARGETING SKIPS
  THE PARTY on (QoL C11-3); the original on the aimer (RANGE = 0).
- **Filmed, matches: Space at the camp's CAST SPELL ON WHOM** (Player 37's played save `p37a1_s37inn`, 3:0's inn:
  ENCAMP, CEDRIC's MAGIC CAST, CURE LIGHT WOUNDS: the screen unchanged in both, SELECT lit in both). It is START.EXE's
  member pick, the one a scroll's and an item's ON WHOM use (4537c87); a scroll's own ON WHOM not reached: CEDRIC's
  CLERICAL SCROLL WITH 1 SPELL does nothing on USE in camp in both games (and the item list moves on Home / End
  only: Up / Down do nothing there in the original, ours' QoL P33).

## Chat 158: the menu routine's timed key (dead), its animation loop (the camp's fire, event pictures), Space at TRADE TO? / TRADE WITH WHOM? and TRADE TO?'s light (checks 595-596), Enter and Space at the fight's menus (597); the hall's limits in Silver Blades and Pools

- **The timed key (0x2CDFF) is dead in Pool:** DS:0x6B2E / 0x6B30 / 0x6B32 are only read (0x2CE01-0x2CE29); no code
  in GAME.OVR or START.EXE writes them by address or through a base near them (0x6B01 / 0x6B06 / 0x6B0A blocks end
  before them). Watched in DOSBox's memory every 20 ms (`data/c158/watch6b.py`) through the title and code wheel (Pool
  has no demo: the credits go to the wheel), a load, 3:0's shop, the camp (SAVE, REST, ALTER, MAGIC, VIEW, TRADE),
  check 100's kobold fight and its treasure, REST at the inn and 1:18's auction: always 0.
- **The animation loop (0x2CD5D-0x2CDFC):** with a frame current (DS:0x6ABF > 0, the picture loader 0x3D0:0x2A fills
  DS:0x6ABE: frame count, current frame, then per frame a delay dword and a far pointer from 0x6AC0), the menu draws the
  current frame each pass and turns to the next when delay x 10 hundredths have passed since the menu began (0x2CD01)
  or since the last turn, read off the BIOS clock (delays 2, 4, 6 stood 0.22, 0.45, 0.6 s). Only when the caller's
  argument +0x0A is set: the camp's menus (0x18C73 MAGIC, 0x19006 ORDER, 0x193BD SPEED, 0x194D0 ALTER, 0x1960B,
  0x19750 the camp), the treasure's TAKE (0x630A, 0x659D), SAVE WHICH GAME in camp (0x1FD82), START.EXE's member picks
  in camp (0x37E8: CAST SPELL ON WHOM, TRADE TO?, TRADE WITH WHOM?), and a script's MENU_HORIZONTAL (0x1F78) and
  ENCOUNTER_MENU (0x2F20) while a picture is up (DS:0x84E0 and 0x84E1: PICTURE n sets the first, a step's arrival 0x4223
  and PICTURE 255 the second). Not REST (0x24535), the lists (0x2D8AC), the YES / NO questions (0x2D9EA), PARLAY,
  MENU_VERTICAL, the walking menu. **Or while script cell 0x4AFF is not 0**, then a frame every pass, delays not
  waited: a SAVE writes slot 3's wall-set number there (0xFFFF; 0x1FEC2) and every menu's return clears it (0x2CFAD).
- **Found, fixed (display, main path; no reset):** (1) the camp's fire stood still in the original in REST's menu,
  DROP FROM PARTY? and QUIT TO DOS (DOSBox, 0x6ABF watched), and flickered 0.12 s a frame at QUIT TO DOS after a save;
  ours turned it everywhere at 0.22 s (camp_screen.gd `FIRE_STILL`, `_fire_fast`; YES / NO's "ask" and a spell's
  result "shown" by the code). (2) An event's animated picture: at 1:18's auction (check 425's start, PICTURE 16, six
  frames, delays 6 2 4 2 4 6) the original held frame 1 while the text typed, turned the frames from PRESS <ENTER> on,
  held them at DO YOU WISH TO: (MENU_VERTICAL); ours turned them from the picture on, always (main.gd
  `_picture_menu_animates`, `_frame_seconds` on the BIOS clock; seen in ours windowed, `data/c158/win.sh`).
- **Found, fixed (input and game state, main path; resets the streak by Q35): TRADE TO?'s light and Space.** At 3:0's
  camp (check 391's start) VIEW, T: TRADE TO? lights SELECT and Enter takes it (the coin page); ours kept TRADE's place
  in the shared highlight (VIEW's 2nd word) and lit EXIT, so Enter went back to the view page. Space at TRADE TO? and
  TRADE WITH WHOM? does nothing in the original (the menu routine returns 0x20, 0x2CEF7; START.EXE's member pick
  ignores it); ours took it as Enter (Godot's ui_accept); a scroll's and an item's CAST SPELL ON WHOM? are the same
  pick (START.EXE 0xBA:0x2C48), fixed with them by the code (4537c87). Matched: Space on the coin page asks HOW MUCH.
  `character_sheet.gd` (Combat's). **Check 595** (ENCAMP VIEW TRADE End Space Enter Enter 1 Enter: one platinum to
  BAKSHI; ours traded none) and **596** (VIEW ITEMS R TRADE End Space Home Enter: the flail to THRENDER's own list
  end; ours gave it to BAKSHI on Space); both DIFFER on 734e7b8, MATCH after.
- **Found, fixed (input, main path; resets the streak by Q35): Enter and Space at the fight's menus.** DOSBox at check
  84's goblins (REST 8 hours, COMBAT: RHIANNON's hand turn): Enter and Space at MOVE VIEW AIM USE QUICK DONE, at DONE's
  GUARD DELAY QUIT SPEED EXIT, at SPEED's and at AIM's menu changed nothing (screens compared pixel for pixel); the
  menu routine returns 0x0D / 0x20 and the callers (0xA772 DONE, 0xAA0E, 0x15427 AIM ...) test only letters; AIM's
  cursor (0x1596E) takes Enter and T as TARGET (0x15979), Space not. The MOVE loop (0xA2CA) ends on any key but the
  directions and Esc, Enter and Space too (as ours). Ours took Enter and Space as the lit word everywhere but the
  main menu's Space (combat_screen.gd `_menu_choice`; Combat's). **Check 597** (check 84's start: Enter, 8 at
  RHIANNON's menu, then Alt-Q; ours before took Enter as MOVE and stepped north, no end). Combat's regress not run.
- **Matched (filmed now): the fight's MOVE with the top row's digits** (chat 157's by-the-code fix): DOSBox at the
  same hand turn, MOVE then 8: RHIANNON stepped north (the goblin guard's blow from behind), then 6 east, MOVE LEFT 9
  -> 7 (`data/c158/omv158.sh`, shots /tmp/m1-m3.png not kept).
- **Silver Blades' hall (the Sources' (1), by the code):** GAME.OVR 0x220E1-0x2228F caps demi-humans as Curse does
  (0x24DDE) plus dwarf clerics at 8 and elf and gnome clerics at 7; humans and thieves have no race test, their caps
  are the experience table's end (DS:0x5064 in START.EXE's data, 0x222ED: 15 for every class, 18 for thieves). **Pools'
  hall:** 0x187A0-0x18930, Curse's demi-human caps and the gnome cleric's 7, then level 40 (0x28) for everyone.
  Lines in silver-blades.md's and pools-of-darkness.md's Inboxes.

## Chat 157: P138 (MOVEMENT after a coin DROP); the menu routine 0x2CC8C's 35 calls: the digits as the keypad's keys, REST's Home / End, GAME SPEED (checks 589-594); Silver Blades' FIX

- **P138 (found, fixed; display, main path):** after a coin DROP from camp VIEW the original leaves both ENCUMBRANCE and
  MOVEMENT as they were, on the coin menu and back on VIEW's menu (DOSBox, `data/c157/odrop157.sh` from `sdropP`:
  chat 154's `sdrop` with ARN's platinum poked to 4000, CHRDATG1.SAV 0x90: 4000 dropped, ENCUMBRANCE 7116 and MOVEMENT 3
  stayed; the coin rows close up at once, GOLD on row 7). Ours kept ENCUMBRANCE (chat 90's rule) but redrew MOVEMENT
  (9). `character_sheet.gd` keeps MOVEMENT with ENCUMBRANCE now (`_move`, worked out with `_measure`). Jeremy's report
  had it the other way round (the original redrawing ENCUMBRANCE): it doesn't.
- **The menu routine 0x2CC8C (stub 0x3C5:0x2A): its keys** (0x2CE41-0x2CF9E): an extended key returns its scan code
  only with the caller's flag (+0x0C) set, otherwise it is dropped; Escape returns 0; Enter returns 0x0D only when the
  menu has light colours (+0x0E or +0x10; the hall's "Choose a function" has none); ',' and '.' move the light; Space
  returns 0x20; a letter or digit that starts a word takes it; with the flag set, the digits 1-9 (the ASCII, the same
  from the top row and from a keypad with Num Lock on) become the keypad's scan codes through DS:0x288C (1 End, 2 Down,
  3 PgDn, 4 Left, 5 0x20, 6 Right, 7 Home, 8 Up, 9 PgUp) and a backslash 0x37. **Callers with the flag:** the temple's
  (0x531C), the treasure's TAKE and its menu (0x630A, 0x659D), the shop's (0x72EE), the script's menus (0x8BB9), the
  fight's QUICK DONE (0xA01B) and MOVE loop (0xA2CA), AIM's cursor (0x1596E), the walking screen (0x1709B, 0x1730B), the
  camp's (0x18C73, 0x19006 ORDER, 0x193BD speed, 0x194D0 ALTER, 0x19750), the hall's (0x19C77, 0x1BAE8), REST
  (0x24535), APPRAISE and SELL KEEP (0x268CB, 0x26A45, 0x26D98), and every list (the list routine's own call,
  0x2D8AC). **Without:** 0xA772 and 0xAA0E (the fight's), AIM's menu (0x15427), LOCKED. (0x17585, 0x176C4), 0x1960B,
  the icon editor (0x1CDC3), 0x1D378, LOAD / SAVE WHICH GAME (0x1F6C3, 0x1FD82), 0x20350, VIEW's (0x21CD1) and the YES /
  NO question (0x2D9EA).
- **Found, fixed (input and game state, main path): the top row's digits.** Ours took the keypad's 7 / 1 (Godot's
  KEY_KP_7) at the shops, the temple, the treasure, the camp's lists, REST, the training hall's lists and the sheet's
  lists, but not the top row's, which the original can't tell apart. DOSBox (`data/c157/oap.sh`, check 298's start at
  3:0's arms and armour shop): 1 lit BRAM, then CEDRIC (End); 7 at APPRAISE appraised a gem (YOU CAN : SELL KEEP); 2, 8,
  3, 9 at the shop's menu did nothing (2 is not POOL); after check 100's kobolds 1 at TAKE gave the taker's place to BRAM
  and 6 was MONEY. `KeyBurst.ext_digit` (scripts/ui/key_burst.gd) turns 1, 3, 4, 6, 7, 9 into End, PgDn, Left, Right,
  Home, PgUp, and 8 / 2 into the keypad's Up / Down (not the arrows ours' lists take as Home / End, Jeremy's P33/P45);
  the shop, temple, treasure, camp, training hall and sheet call it outside typed amounts and YES / NO. **Checks:**
  589 (check 298 with 7 4 7 6 for Home Left Home Right: ours never reached the save before), 590 (check 299 with T 1
  Enter 4 6 ... I 6 Enter: BRAM takes the short sword), 592 (check 587 with the MEMORIZE list's End / Home as 1 / 7:
  CEDRIC's spells 150 150 150 167 before), 593 (`sdrop`, camp VIEW ITEMS 1 1 DROP YES: the javelin dropped; nothing
  before).
- **Found, fixed (input and game state, main path): REST's Home and End.** The original's REST menu takes Up / Down (8 /
  2) as INC / DEC; Home, End, 7, 1, the keypad's Home / End, PgUp and PgDn change nothing (`orest.sh`; `o591.sh` at 3:0's
  inn from check 391's start: Up Up Home 4 8 6 End rested 1:10, 10:59 -> 12:09). Ours took Home as INC and End as DEC
  (camp_screen.gd since its first version) and rested 0:10. **Check 591.**
- **The fight's MOVE and AIM's cursor (by the code, fixed; input, main path):** both read through 0x2CC8C with the flag
  (0xA2CA inside the MOVE loop 0xA236; 0x1596E), so a top-row digit steps as the keypad's; ours' `_STEP_KEYS` and the
  cursor's table had only the keypad's. Not filmed: from check 100's and 543's starts the party fights on its own in
  both games (no hand turn without a timed Space); ours with `controlat=0` from 543's start: 8 steps LIRA north, 7 is
  BLOCKED, as the keypad's.
- **Found, fixed (input and game state, main path): GAME SPEED's Up and Down.** The camp's ALTER SPEED (0x193BD, with
  the flag) takes Up / 8 as SLOWER and Down / 2 as FASTER where offered; Home, End, 7, 1, 4, 6 do nothing (DOSBox at 3:0's
  camp from 0: Up 1, Down 0, 8 1, 2 0). Ours took neither. **Check 594** (ENCAMP, ALTER, SPEED, Up Up 8 Down: speed 2
  at 0x49FC; ours 0 before).
- **The hall's MODIFY (by the code, fixed; input, new area):** its menu (0x1BAE8, "Modify character: Keep Exit") takes
  extended keys; with the flag the caller reads Down (0x50) as the next row, Up (0x48) the one before (7 rows, wrapping),
  Left (0x4B) / Right (0x4D) lower / raise; E and Esc leave (0x1C1CD). So 8 / 2 / 4 / 6 work as those; ours took the
  arrows only (ui/character_modify.gd now through `KeyBurst.ext_digit`). Ours' + / - / = are left as they were (not
  the original's keys: no word and no extended code).
- **Silver Blades' FIX (the Sources' question (2), by the code):** the camp menu (DS:0x3D7, "Save View Magic Rest Alter
  Fix Exit") is in its GAME.OVR (0x1D1FA; not START.EXE), F calls 0x1CFEB. Its tally 0x1C1C1 reads every member's
  memorized spells: Cure Light Wounds (3 and 0x62) 1d8, Cure Serious Wounds (0x3A) 2d8+1, Cure Critical Wounds (0x47)
  3d8+3, Heal (0x24) 4d8+5, and counts Neutralize Poison (0x43), Raise Dead (0x4B), Remove Curse (0x2B, 0x59), Stone to
  Flesh (0x71), Cure Blindness (0x25), Cure Disease (0x27); the unit's own lines (0x1C8FA-0x1C963: "... back to flesh",
  "is detoxified", "has been raised from the dead", "is relieved of a curse", "is cured of disease", "regains sight").
  So FIX uses every cure, not Cure Light Wounds alone (Manual p.8). Spell names from START.EXE's table (35-byte rows
  from Bless, image 0x112CE; the unpacked image `~/gbr/lab/data/c157/sb_start.img`).
- **Matched (seen):** the original's REST: Up INC, Down DEC, 8 / 2 the same, 4 / 6 move the field; the camp's member
  menus' digits (Combat Chat 57); the fight's menus without the flag take no arrows or digits in ours either.

## Chat 156: the coin page's edit landed (585); the list routine's callers: the temple's HEAL list, the camp's and LEARN's lists over two pages, DISPLAY (checks 586-588)

- **The coin page's edit landed** (40b41f8, main chat 155's `coin_wrap.patch` on the Lead's yes; Combat's treasure, shop and
  temple screens): DIFFCHECKS 572/572, match_gate 2 of 2 (p13a1, p17a6); **585 in the gate (573)**.
- **The list routine 0x3C5:0x34's 15 callers in GAME.OVR, each against ours:** 0x50E7 the temple's HEAL list (below);
  0x615F LOOT, 0x233B0 / 0x236AF the sheet's TRADE / DROP coins, 0x25B14 the coin page (chat 155); 0x6E98 the shop's BUY
  (check 379); 0x8CD9 inside 0x8C5B, the script's vertical menu (wraps, chat 123); 0x18BE7 the camp's DISPLAY (below);
  0x1A0F4 / 0x1A38A / 0x1A4DF / 0x1A821 the creation's race, gender, class and alignment lists (one page each; ours wraps:
  match); 0x1CA7A the hall's ADD list (21 rows; ours wraps and keeps the light after an ADD: match); 0x222C9 the sheet's
  ITEMS (18 rows, at most 16 items: ours wraps; match); 0x271EF the spell lists, CAST / MEMORIZE / SCRIBE / LEARN (below).
- **The temple's HEAL list (found, fixed; input and game state, main path):** ten lines, EXIT the tenth (index 9, 0x5169),
  all on one page (rows 4-15); the routine wraps Home / End, and the loop (0x503A) keeps the index after a heal. DOSBox
  (`data/c156/o586.sh`, check 291's start at 3:0): eight Homes from CURE BLINDNESS lit CURE LIGHT WOUNDS (100 gp paid);
  ten Ends from there went round to it again. Ours clamped at CURE BLINDNESS and EXIT. **Check 586** (lab): DIFFERS on main
  (THRENDER GRONE's coins 3201, original 3361), MATCHES with the edit (temple_screen.gd).
- **The camp's MEMORIZE, CAST and SCRIBE lists and the training's LEARN over two pages (found, fixed; input and game
  state, main path: a cleric from level 5 has two MEMORIZE pages):** Home / End wrap on the page and never scroll (0x2D594).
  DOSBox (`omem.sh`, `o587.sh`; the Player's p2c entry, 6:1, CEDRIC cleric 6; `rowlit.py` with `R0=5 R1=16`): MEMORIZE opens
  with FIND TRAPS lit (the page's last line, row 15); End lights BLESS (row 6, the heading skipped), Home there FIND TRAPS;
  twenty Ends cycle rows 6-15 on page 1. Ours went on to page 2's first spell and scrolled. **Check 587** (lab; start
  `smemP`: p2c with CEDRIC's spells in memory poked empty, CHRDATG3.SAV 0x17-0x2B = 0, as play leaves them after casting
  all): End, MEMORIZE; End, MEMORIZE; Home, Home, MEMORIZE; End, Home, NEXT, End, MEMORIZE; EXIT, EXIT, YES, EXIT. The
  original records BLESS, CURSE, FIND TRAPS and page 2's first spell (bytes 81 82 96 97); ours 150 151 152 164 on main;
  MATCHES with the edit (camp_screen.gd `_move_cursor`). **LEARN the same** (party_menu.gd; the same list function 0x271EF):
  DOSBox (`o588.sh`; poked start `smuL`: check 330's start with DARKSTAR at magic-user 2, CHRDATG5.SAV 0x9B = 2, 5001
  experience at 0xAC, 0xB5 = 2, his book 0x33-0x6A emptied, so TRAIN's list is 21 rows on two pages): the list opens on
  KNOCK (page 1's last, row 22); End lights BURNING HANDS (row 6); Home, Home INVISIBILITY (row 21); NEXT keeps row 21
  (STINKING CLOUD); End STRENGTH; LEARN learns it (35). **Check 588** (lab; keys as 330's to TRAIN, YES, then End, Home,
  Home, NEXT, End, LEARN, B, SEARCH, ENCAMP): DIFFERS on main (ours learned 31), MATCHES with the edit.
- **The camp's DISPLAY (found, fixed; display, main path):** the original names effects itself (0x1887D-0x18AE0): the
  spells' effects (1, 2, 5, 8-14, 16, 17, 19-25, 28, 29, 32-34, 36-39, 41, 42, 45, 46, 49, 51-53) by their spell's name
  ("Funky--" if none), fourteen by their own words (0x04 STUDYING MANUAL OF BODILY HEALTH, 0x07 TRAINING WITH MANUAL OF
  BODILY HEALTH, 0x1B FEATHER FALL, 0x1F HELPLESS, 0x23 PRAYER, 0x2C CAUSE DISEASE, 0x32 DREADED MUMMY DISEASE, 0x36
  REPULSED, 0x37 POISONED, 0x3B REGENERATING, 0x3D FIRE RESISTANCE, 0x47 INVISIBLE, 0x48 CAMOUFLAGED, 0x59 DISPLACED), the
  rest not listed; and it pages the party's rows (rows 5-21, NEXT / PREV, the last page the list's last 17 rows). DOSBox
  (`odisp.sh`, p2c's seven members, three poisoned): ARN / POISONED ... DORN on page 1 with NEXT EXIT, BRAM ... DIRTEN /
  POISONED after NEXT with PREV EXIT. Ours showed POISONED as `<NO SPELL EFFECTS>` and cut DIRTEN off. Ours' page now
  matches the original's shot. Not matched: the original's End lit row 6 there and Home nothing (the routine's light on a
  list with no light colour; display only, left).
- **Lab hazard:** a lab `dck/diffcheck.sh` run while the full gate ran gave check 587 another check's party (ours loaded a
  2:20 save); alone it matched. Run lab checks between gate runs.

## Chat 155: HOW MUCH landed (583, 584 in the gate); the coin page's light after a TAKE and Home / End wrapping on the coin page and LOOT (found; ready edit)

- **HOW MUCH landed** (e349417, main chat 154's `amount_clamp.patch` on the Lead's yes; Combat's four screens): the gate on
  the edited tree 572/572 (`~/gbr/lab/data/c155/gate1.log`), 583 and 584 installed (the gate is 572), match_gate 2 of 2
  (p13a1, p17a6: the baseline recordings whose logs type an amount, at the shop).
- **The treasure's coin page (GAME.OVR 0x25974, TAKE's MONEY; xref: also called from 0x534D, by the temple's loop 0x5280, and
  0x7319, in the shop's loop (0x7035-0x7357, shop_screen.gd); shop and temple not run in DOSBox):** the list index ([bp-0x14], passed to the list routine 0x3C5:0x34) is cleared once before the loop
  (0x259A2); each pass after a TAKE rebuilds the list but keeps the index, so **the light keeps its row** (on the last row
  when the list got shorter). DOSBox (`data/c155/ocoin.sh`, `ocoin2.sh`, Player 11's ogres from `sogre`, the pile SILVER
  494 ELECTRUM 2 GOLD 35; `rowlit.py` reads which row is white): ELECTRUM's 2 taken lights GOLD; GOLD's 35 taken (the last
  row) lights ELECTRUM. **Ours went back to the first row** (game state, main path: the next Enter picks another coin).
  **Home on the first row lights the last, End on the last the first**; ours stopped at the ends (input, main path).
  Matched: Esc from HOW MUCH keeps the light; re-entering MONEY starts on the first row.
- **LOOT (0x615F, the same list routine):** Home on the first of 14 items lit the 14th, End there the first (`oloot.sh`);
  ours stopped at the ends (input, main path). The edit wraps it on the page as the shop's BUY list (0x2D594, check 379).
- **The sheet's DROP and TRADE coin lists** clear their index inside the loop (0x2365B, 0x2335A): the first row after each,
  as ours. Its Home / End already wrapped.
- **Ready edit** `~/gbr/lab/data/c155/coin_wrap.patch` (treasure_screen.gd, shop_screen.gd, temple_screen.gd; Combat's
  screens; question to the Lead on the board). Lab check **585** (`data/c155/chk585`, source 583: TAKE, MONEY, End, Enter,
  Esc, End, End (wraps to SILVER), 1; End, 2 (ELECTRUM emptied), Enter (GOLD lit), 5; EXIT, ITEMS, Home, TAKE (the last
  item); original's end `o585F` by `oc585.sh`): DIFFERS on e349417 (ARN 505 silver, 6 gold, the first item; the original
  501, 10, the WOODEN HOLY SYMBOL) and MATCHES with the edit.

## Chat 154: HOW MUCH's digit entry (GAME.OVR 0x24F1D): a number over the coins is read as the coins; only Enter ends it (found; ready edit to Combat)

- **Every key read in the original is now mapped from the code.** START.EXE 0x899: 0x0 is Ctrl-C's quit (not a
  read; 14 GAME.OVR callers, after load errors and the title), 0x59 the get-key, 0x104 the dead flush (chat 127),
  0x122 the fight setup's read-and-drop (chat 126). The get-key's callers: GAME.OVR 0xBB97 / 0xBBA5 (a fight's Magic
  On / Off), 0x24F84 (the digit entry, below), 0x2CE41 / 0x2CE4F (the menu reader, chat 122), 0x2F7A6, 0x2FA45,
  0x32352, 0x32416 (wall set, geo, 8x8 and symbol load errors); START.EXE 0x7ABB (a typed answer, chat 127), 0x709:0xBF5
  (a row-24 note then any key: 12 GAME.OVR callers: DAMAGE's and the hit lines' PRESS <ENTER> (chat 43), the wipe's
  "Press any key to continue" (0x6BAA), the rest load errors and the memory warnings), 0x43B6, 0x802:0x193 (disk and
  file errors). The CRT KeyPressed's GAME.OVR callers are chat 127's five (title, credits, Magic, STOP RESTING?, the
  menu reader). Only the digit entry hadn't been checked.
- **The digit entry (GAME.OVR 0x24F1D; TAKE's 0x25B97 with the pile's coins as its most, TRADE's 0x2342F and DROP's
  0x2372D with the member's):** a digit goes on the end (six characters at most); **a number above the most is replaced
  by the most, on the screen too** (0x24FE4-0x2501B: Str(most)); Backspace takes one off; **only Enter (the number) and
  Esc (0) end it**; every other key, Space too, is ignored. DOSBox (`data/c154/otake.sh`, Player 11's played
  `sogre`, the ogres at seed 12345678, the pile SILVER 494 ELECTRUM 2 GOLD 35): TAKE, MONEY, ELECTRUM, 99999 reads 2
  and ARN takes the two. **Ours showed 99999, tested it against the load: OVERLOADED, nothing taken** (game state, main
  path: the treasure after a fight). Camp VIEW, DROP, PLATINUM: 1 then Space: the original still asks (1); **ours ended
  the entry on Space and dropped the 1** (input, main path); 1 Space 2 Enter: the original reads 12, shows 6 (ARN's
  platinum) and drops all six. Esc goes back to SELECT TYPE OF COIN in both.
- **Ready edit to Combat** (the four screens are Combat's): `~/gbr/lab/data/c154/amount_clamp.patch`
  (`TreasureScreen.amount_digit`, used by the treasure's, the shop's, the temple's and the sheet's HOW MUCH; the sheet's
  ends on Enter only). Lab checks (installed once it lands): **583** (TAKE 99999 ELECTRUM, `sogre`, source 580's keys;
  the original's end `otakeF`) and **584** (DROP PLATINUM 1 Space 2 Enter from `sdrop` = `otakeF` as slot G; end
  `odropF`): both DIFFER on main (583: ARN's electrum 4 against 6; 584: ours never reaches the save) and MATCH with
  the edit; the full gate on the edited tree 570/570 (`dc_wt1.log`, `dc_wt2.log`).

## Chat 153: P137 matches (one spectre); keys typed during the closing pictures wait for the PRESS BUTTON menu (fixed; input, main path)

- **P137 ("YOU SURPRISE A FIGURE AS IT SUMMONS A WIGHT.", no wight on the field): matches the original by the code.**
  4:10 event 24 (ECL4 block 10, 0xAA74): ENCOUNTER_MENU 0xAA97, then CLEAR_MON and `LOAD_MON 17, 1, 17` (0xAAF7): one
  monster, MON4CHA record 17, SPECTRE; its .SPC records (0x6D, 0x75, 0x6F, 0x6C, 0x6E, 0x56, 0x77) hold no summoning.
  The wight is the text's only. Ours runs the same script (LOAD_MON loads the count it is given).
- **The closing pictures read no key (found, fixed; input, main path, resets the streak):** PROGRAM 8 (GAME.OVR
  0x20948) and its animation (0x206A3) call only the text, picture, clock and Delay routines (0xAF8, 0x3D0, 0x464,
  0x709:0xC3F / 0xDBE / 0xDD3 / 0x626, 0xBA:0x27D9's redraw), no key read (START.EXE 0x899); a key typed then stays in
  the BIOS buffer through KNOWING THAT TYRANTHRAXUS...'s typing (chats 116, 120) and the PRESS BUTTON OR RETURN TO
  CONTINUE menu (5:7 0x993D) takes it. Ours (chat 24's hall door save, `data/c153/end.sh`, both fights won with
  `foehp=1`): **V during the pictures opened VIEW over them**, Enter was dropped (the menu waited). Now main.gd
  `_unhandled_input` keeps keys typed during them as type-ahead (as a DELAY's): Enter answers the menu once the text
  has typed (on to New Phlan), V waits. By the code and ours' runs; no DOSBox film (the original's finale needs both
  fights played, chat 24's `orig_end.sh`); no check (the checks' keys wait for the engine). No match recording
  reaches the finale.

## Chat 152: P134, P140, P141 match; P139 (Pool): one load per coin; the .SPC byte 4 kept and written (save export, fixed); a hand-moved member paralysed mid-step (Combat Chat 67's ask, matched)

- **P134 (Jeremy: DO YOU LEAVE? over the walking menu, no YES/NO, 15,6 E at the iron gate): matches the original.**
  4:10's tower (event 10, ECL4 block 10 0xA148): the warning, DO YOU LEAVE? YES (0xB6B7) writes 14,6 W (0xA20D) and
  EXITs with no redraw; the original keeps the tower door, the old place line and the question over the walking menu
  until a turn or a step (DOSBox, chats 110 and 111; gate check 443). Ours from Player 37's `s37chest` poked to 14,6 E
  (`data/c152/s134`): the same (YES -> 14,6 W, DO YOU LEAVE? kept). Not a difference. (A save after the vampire,
  0x4A41 >= 254, runs none of the area's square events: Player 42's `s42coffin` shows nothing at the tower.)
- **P140 (the mystic joins as "LEVEL 6 MU"): matches the original.** 4:10 event 26 (0xAD33), NPC_ADD 24: the
  original's own save names him LEVEL 6 MU (gate check 367's original end, CHRDATF7.SAV).
- **P141 (nothing says the vampire is beaten after the coffin fight): matches the original.** 4:10 event 25: after the
  COMBAT (0xB161) the script writes 0x4A41 = 255, 0x4AB1 = 254 and EXITs with no text (0xB171); the Player's played
  run (`player_lab/logs/p42v37.log` keys 60-63) went CONTINUE BATTLE NO, the fight's PRESS ENTER, the treasure, then
  walking with no text.
- **P139 (coin encumbrance), Pool's half: one load per coin, as ours.** DOSBox, Player 56's `sg042` (ARN 2300
  platinum): VIEW ENCUMBRANCE 3431; the same with ARN's platinum poked to 300 (`data/c152/senc`, SAV 0x90): 1431.
  Curse's rule: not measured (no Curse lab).
- **The .SPC byte 4 (save export, new area; fixed in special_affects.gd `add_records`, original_save.gd `end_flag`).**
  A record loaded from a .SPC keeps its byte 4; OriginalSave writes it back; ours' own adds get the original's: 1 for
  Slow Poison 0x16, its tick 0x0F, the Manual 4 / 7, disease 0x32 and rot 0x39 (always, which also repairs saves ours
  wrote before with 0) and any spell's effect (ours carries the spell), 0 for spell-0 records (racial, monster and item
  powers, POISONED 0x37). DOSBox: ours loaded `sunc` and saved it from camp (slot F, `data/c152/w134`; CEDRIC's .SPC
  37 [0], 16 [1], 0F [1], 08 [08: his own, kept]); that save in the original (`vload.sh`, three steps, camp save
  `v5F`): the tick ran its end at 05:53: renewed at 10, CEDRIC 9 HP -> 0 (unconscious), Slow Poison 58, as chat 150's
  original-poked start. Ours' own play is unchanged (ours ignores the byte); DIFFCHECKS 570/570 on be56614.
- **A member moved by hand, paralysed by a ghoul as he steps (Combat Chat 67's ask): matches.** Start `data/c152/sgh`
  (poked: `sg042` with ARN, BRAM, CEDRIC at 250 HP, SAV 0x11B), tpseed aeba0d61, Up, tpseed 43100005, Enter; LIRA,
  ELWEN, DORN GUARD; ARN: MOVE, Down (ATTACK ALLY: NO), then End, PgUp, End, PgUp, End (`para.sh`, `plog.sh`, frames
  `h*_*.png`). The original: the first step away 250 -> 238 (the wight's drain and blows), the second nothing, the
  third ARN IS PARALYZED, then the next ghoul's blow slays the held ARN (status 5, HP 0) on the square he was leaving,
  and within 0.9 s LIRA's turn (round 2). Ours with the same keys (12 waits after each turn so the monsters' turns run
  first): the same three steps (drained, three misses, IS PARALYZED, GHOUL SLAYS HELPLESS ARN), ARN on 27,13, ROUND 2.
  Not seen: a paralysis with no ghoul left to strike (every try in contact with two or more ghouls ended in the slay).

## Chat 150: a member down with HP left keeps 0 after any damage; members out of a fight age a minute a round (582, fixed)

- **582 (game state, main path; fixed in party_member.gd, ecl_vm.gd, item_powers.gd, spell_caster.gd, main.gd).** Start
  `sunc` (poked: 580's `sogre` with CEDRIC unconscious from before the fight: SAV 0x10C 4, 0x10D 0, HP 9; .SPC
  POISONED 0x37 (0 min, byte 4 = 0), SLOWED_POISON 0x16 (60 min, byte 4 = 1), POISON_TICK 0x0F (2 min, byte 4 = 1),
  then his own effect 8), 581's keys (the p11t1 ogre walk, fight, TAKEs). The original's end: CEDRIC status 4, HP 0,
  +0x10D 0, tick 6, Slow Poison 14. Ours (dd4dbef's parent): HP 4, stood up OKAY, +0x10D 1, tick 10. Two causes:
  (1) **START.EXE 0xBA:0x2228** (the damage routine outside blows: a script's DAMAGE, an item's, the tick through
  0xB0:0x7F -> GAME.OVR 0x2C22E) sets the status from the damage, then any member not OKAY or ANIMATED (the set at
  0xBA:0x2208) gets +0x10D 0 **and HP 0** (0x22EA), one already down with HP left too; ours subtracted. Now
  `PartyMember.take_damage`, shared by the three callers. (2) The round clock ages the party **one minute a round**
  (0xA093 pushes 1, 1 to 0x241A1); ours aged the members left out in one lump after the fight, so the tick renewed
  mid-fight (0xF246 -> 0xEC7A, appended with 10) came out at 10, not 6. Now a minute per round, as the fighters'
  `CombatSpells.tick`. MATCH.
- **The .SPC record's byte 4 is the end-handler flag** (GAME.OVR 0x2AF70: the removal 0x2AF10, from the clock, the
  cures and the kill's strip, calls the type's end handler only when it is not 0). Of the 38 adds through 0xB0:0x52
  (= 0x2BD3C), 16 pass 1 (the spells' effects, Slow Poison's tick 0x28913, the Manual 0xEE13, the disease 0x11092, the
  renewals 0xEC7A) and 22 pass 0 (permanent records: the racial ones 0x1A14D-0x1A288, monster and item powers,
  POISONED 0x10210, 0x19 at 0xFFD4 / 0x103B0 for a minute). A poke with byte 4 = 0 ran no end at all (CEDRIC's tick
  expired with no damage, no renewal: `uw10F` of the first poke). **Open (save export, new area):** ours' loader
  drops byte 4 and OriginalSave writes 0, so a save made in ours and loaded in the original never ends a Slow Poison,
  the Manual's reading or training, a disease's renewal. Ours' own play is unaffected (ours ignores the byte).
- **Per-round handlers** (category 19) run only for the fight's figures; the clock 0x23DCC itself has no status test,
  so a member left out ages his timers and their end handlers run, as checked here.

## Chat 149: SHARE with a fallen member (579, matched); a monster that got away keeps its loot (580, matched); a member out of the fight ages his effects (581, fixed)

- **581 (game state, main path; fixed in main.gd): a member left out of a fight (down before it) ages his effects by
  the fight's rounds.** The original's round clock (0xA093 -> 0x241A1) ages the whole party's effects; ours' fight
  ticked only its fielded figures (the duel's set-aside members were already aged, chat 66's check 95). Start
  `sdead` (poked: 580's `sogre` with CEDRIC dead as a real death leaves him, from 579's save: SAV 0x10C 6, 0x10D 0,
  0x10F 1, 0x11B 0; a first poke with 0x10C alone left 0x10D set and the original fielded him), 580's walk and
  fight (CEDRIC not fielded), NO, Enter; ARN TAKEs the first item (a LONG BOW); End, End (in the original's
  treasure list End steps the cursor; Down didn't: ours takes both, Jeremy's P33); dead CEDRIC TAKEs the next LONG
  BOW (allowed in both games); EXIT, NO. On aa4d277 the one difference: CEDRIC's effect 8 62674 in the original,
  62680 in ours (6 rounds). `_on_event_fight_finished` now runs `SpellCaster.pass_time` on every party member not
  among the fight's figures, as for a duel: MATCH.
- **P132 (display, main path; fixed in ecl_vm.gd): 4:21's elf scroll lost its runes again.** The original (DOSBox,
  a jump save to 4:21, 6,14 N, SEARCH, Up, Enter, Enter): under "...THE LAST PART IS EATEN AWAY." and its PRESS
  <ENTER> the view window is black with the three rune lines (chat 109's page); after the press the view is empty
  (its inner frame) until a turn. Ours showed the picture (the skeleton) or, as Jeremy saw at night, an all-black
  view, no runes. Bisected (`runetest.sh`, chat 109's 98606c9 good): chat 117's 218cff9 (a menu waits for the text
  before it to type) stops the script before the press, and `run()` cleared the rune page on that resume as if the
  press had been answered. `resume()` from a typing wait now keeps the page (`_keep_runes`): MATCH in shots (during
  the press and after it). The other rune pages (5:3, 5:4, 7:23) go through the same path. Shots
  `~/gbr/lab/data/c149/p132_*.png`.
- **P131 (game state, new area; matched, no change): the diary page (Journal Entry 11) in the textile house.** 4:2
  event 23 (0xAB65: 7 squares, 3,3 3,6 7,6 10,6 1,8 15,8 0,13) gives it once while the cell 0x4A0F is not 1, then
  sets it; 0x4A0F is a cell other areas reuse (3:0 0xAE73, 3:11 0xA0A7 write 0; 4:21, 6:28, 1:24, 8:29 ... too), so
  after New Phlan (or a reload from before the find) the page comes back at the first of the 7 squares walked on.
  DOSBox and ours from a jump save (4:2 4,3 W): Up gives the page at 3,3; off and back on 3,3, nothing, in both.
- **P130 (display, main path; matched, no change): the textile house's map.** The original's AREA map and ours at
  4:2 2,2, 13,2, 2,13 and 13,13 (the four 11 x 11 windows cover all 16 x 16): pixel-identical (`areas149.sh`); ours'
  maps read the same GEO data, so the Cluebook's drawing (p. 15) is what differs from the game. (At 13,13 ours'
  place line put the time on row 14: the mini-map's QoL layout, chat 118, applied though AREA hides the mini-map.)
- **P128's second door (Jeremy 14:52, near 7,4 facing N):** every door-bit side is passable in the original's move
  routine, whatever its picture; 4:2 has 45 door-bit sides drawn with a wall-like picture (11,14 E and 15,3 E with
  picture 4, the rest picture 11). 7,4 itself has no door bits (its north side is open).

- **579 (game state, main path; matched; installed): a dead member gets an even SHARE.** GAME.OVR 0x252C3 counts
  (0x25269) and pays every player character (+0x84 control 0 or 0xB3; an NPC, 0x80 and over, skipped) whatever his
  health; ours' `CoinPile.share` the same. Start `sfall` (poked: Player 56's `sg042`, CEDRIC's HP 1 at
  CHRDATG3.SAV 0x11B, no training record), chat 148's 578 keys (seed aeba0d61; AIM NEXT to CEDRIC, ATTACK ALLY YES at
  range 1, else QUICK): DORN and ARN knock CEDRIC dead (status 6); the ghouls carry no money (VIEW POOL EXIT), so POOL,
  then SHARE: CEDRIC takes his part as the rest (copper 62, gold 1416 ...), in both games. Break 9579 (no SHARE)
  DIFFERS. The hirelings' cut (0x6866) skips one with +0x10C not 0 and counts him as one share, as ours'
  `_hirelings_take_shares` (status 0).
- **580 (game state, main path; matched; installed): a monster that got away stays off the pile.** The fight's end walk
  (0x557E, experience and money: 0x55ED side 1, 0x55FB +0x10C 3 skipped) as ours' `defeated()` (down, not fled; a
  panicked monster killed later is looted in both; CONTINUE BATTLE NO marks the standing ones fled). Start `sogre`:
  Player 11's played `p11t1/entry` (1:18 1,15 S; slot.py H -> G), seed 12345678 at the load, the segment's 61
  walking keys: the ogres' random encounter at 7,9 E in both games; COMBAT, QUICK all; an OGRE GOT AWAY; CONTINUE
  BATTLE NO, 322 experience each, SHARE, EXIT, NO. A scratch tree counting the fled ogre DIFFERS (experience + 37,
  one gold and one jewellery more each): the escaped ogre carried money.

## Chat 148: the pile's order with a TREASURE list (577, matched); a training member's fall in a fight (578, lab: a ready edit to Combat)

- **577 (game state, main path; matched; installed): the treasure pile with all three parts.** The robed orc at 1:18
  14,8 (entry 6; [4A35] 255: every answer fights, 0xB181: the ORC LEADER, MON1CHA 5 with four items, and TREASURE list
  22). Start `sorcG`: Player 1a's played `entry` (1:18 8,4 W) by slot.py, THRENDER GRONE given a HAND AXE (give.py,
  ITEM1 53:55) and readied in the original's camp (the FLAIL off), saved F, slot.py F -> G. Keys: route.py's walk
  (8,4 -> 14,8; a second Up after the shrine's text at 13,8, the first is taken by the text in both games), ATTACK;
  PHINEAS, RHIANNON, DARKSTAR DONE DELAY; THRENDER AIM NEXT x12 (the ORC LEADER at range 2) TARGET; the rest QUICK.
  The original's LOOT: LONG BOW, CHAIN MAIL, BATTLE AXE (the orc's, last to first), HAND AXE (thrown), 6 LEATHER HOLY
  SYMBOLS (the TREASURE's); THRENDER TAKEs four, the fifth refused (his load). Confirms chat 147's
  thrown-before-TREASURE order from the code: 577 DIFFERS on e0bc105's parent (the axe after the symbols, not taken),
  MATCHES on main.
- **578 (game state; the Manual of Bodily Health's training and a fall in a fight; lab check until Combat lands the
  edit): the fall runs the training's end.** A figure going down in a fight runs 0x12DE7 -> 0x2BEF4, the same strip as
  the kill outside a fight (0xECB3, chat 142's 554): the first record of each of DS:0xC14's 16 types removed through
  0x2AF10 with its end handler (record byte +4 set). For 0x07 (the training, 43200 minutes after the reading's day)
  that end is CON + 1. Ours' `_went_down` (combat.gd, Combat's) ran only the charm's end. Start `strn` (poked:
  Player 56's `sg042`, CEDRIC's CHRDATG3.SPC a fresh training record 07 c0 a8 ff 01, as the reading's end writes it
  (c142 `oman2`), and his HP 1); seed aeba0d61, Up, Enter; each turn AIM NEXT to CEDRIC: at range 1 TARGET, ATTACK ALLY
  YES; else EXIT, QUICK (`otrn.sh` writes the keys `k578`): DORN and ARN knock CEDRIC down (HP 0), the party wins.
  The original's save: CEDRIC CON 19 (was 18), no .SPC; ours: CON 18, the only difference. Ready edit
  `~/gbr/lab/data/c148/train_fall.patch` (the 0x07 end through `SpellCaster.ended`; 578 MATCHES with it).
- **Read, no change:** a member who falls in a won fight keeps his items: the fight's end walks every figure but
  takes money and items only from side 1 (+0x10E = 1) not running (+0x10C 3) (0x55B3-0x579B), as ours'
  `Spoils.gather(defeated)`; the 1d10 for an item with word +0x3A 0 and the 8 kept are ours' too. A wand's (any
  charged item's) last charge: USE's spend (0x22C7E-0x22CBA) takes one from a stack (+0x39 > 1), else a charge
  (+0x3C), and removes the item at 0 (0xBA:0x1509), as ours' `spend_use`.
- **The effect handlers' table** (for the next reader): far pointers at DS:0x6828 + 4 x type, read live; stub
  segment 0x1E4 is the image's 0x41 (0x20B -> 0x68), so `ovr.stub(seg - 0x1A3, off)` gives the file offset: 0x07
  0xEE8E, 0x0B 0xF05B, 0x16 0xF3D0, 0x1E 0xF6C0, 0x1F / 0x33 / 0x34 / 0x35 0xFF9A (nothing), 0x20 0xF776, 0x36 0xFFB0
  (nothing), 0x3A 0x100AD (fight record byte 6), 0x3B 0x100CD (adds 0x62), 0x4A 0x16281, 0x4B 0x103CA, 0x5F 0x1126B,
  0x62 0x1135B (+3 HP to max), 0x89 0x11DD5 (with its flag: removes 0x17, the Spiritual Hammer, whose end takes the
  hammer). Leads for Combat (code only): a cleric holding the hammer who falls loses it in the original; the troll's
  fall: 0x3B's end adds a 0x62 and only the first 0x62 goes (ours filters every record of a type).

## Chat 147: thrown weapons on the treasure pile (576, fixed); 572, 573 and 576 installed (564)

- **The pile after a fight: a thrown weapon's place (game state, main path; fixed in main.gd `_after_fight`; check
  576):** a thrown weapon whose stack runs out (its type flagged thrown and melee, 0x14: hand axe, spear, types 4, 7, 20;
  not darts or javelins, 0x0A / 0x1A, which are lost in both games) is copied to the pile's head when thrown (GAME.OVR
  0x14200-0x1425D, count byte +0x39 less the blows 0x6E2D, readied byte cleared, then removed from the thrower). The
  TREASURE's items were put on the pile before the fight (0x27EF / 0x2A21, at the head each), and the fight's end puts
  the defeated figures' items at the head (0x571E): the pile reads the figures' items, the thrown weapons last thrown
  first, then the TREASURE's. Ours appended the thrown weapons last, in throw order. DOSBox, start `sthr2G` (Player 56's
  `sg042` with LIRA given a SPEAR and DORN a HAND AXE (give.py: ITEM1 53:26, 53:55, appended, +0xC7 + 1), both readied in
  camp in the original and saved there: no poked readied bytes): the ghouls, ELWEN QUICK, DORN AIM NEXT x7 (a GHOUL at
  range 2) TARGET, LIRA AIM NEXT x4 TARGET, the rest QUICK; LOOT: SPEAR, HAND AXE; TAKE gives ARN the SPEAR (ours before:
  the HAND AXE). 576 DIFFERS on e0bc105's parent, MATCHES with the fix. The thrown-before-TREASURE part is from the
  code (no DOSBox fight with both yet).
- **Read, no change:** the fight's USE of a potion does nothing in the original (USE opens the items page; U on an
  unreadied POTION: nothing, as the post's rule); a charged item's last charge removes it (ours' `spend_use`). The
  inn's payment is the script's own platinum test (3:0, ECL3 block 0 0xA1C1, check 382), not the rounded purse: the
  rounded purse's only callers stay CURE, BUY and TRAIN. Lead 0x101A0 (the fight's poison): "IS POISONED", effect 0x37
  with 0xFF, "KILLED", then 0xECB3; ours' fight fall (`_went_down`) strips the same 16 effects (Combat's; not chased).
- **Installed:** 572, 573 (Combat Chat 66's b68a89f: HALVE's new half after the stack, the self-TRADE) and 576.

## Chat 146: the training hall at 999.5 gold built (B); JOIN's place and a readied stack joined (574, 575, matched); the fight's HALVE and DROP; 565, 569-571 installed (561)

- **The training hall at 999.5 to 999.99 gold (the Lead, 11:22, B; game state, main path, an edge; fixed in
  party_member.gd):** TRAIN tests the purse rounded to the nearest gold piece (GAME.OVR 0x1C369 -> 0x238F8), as the
  shop's ID; ours refused under 1000. Now the offer is the original's; the fee takes all the coins, where the original's
  fee loop (0x1DC6C) runs out and stops with "Runtime error 200" (original-bugs.md #26, not reproduced). No check:
  the original's end is the DOS prompt (chat 145's `s999`, `o999.sh`). Ours tested headless: 10 silver and 999 gold
  offered, all paid; 9 silver and 999 gold refused.
- **JOIN keeps the lit stack in its place (matched; game state, main path; checks 574, 575 in the lab):** `sjoin` (chat
  145's `squar` with LIRA's 10 QUARRELS record copied to her list's end: LONG SWORD, CHAIN MAIL, SHORT BOW, 10 ARROWS,
  10 QUARRELS, 15 ARROWS, 10 QUARRELS), the arms shop, VIEW, ITEMS: JOIN on the first QUARRELS leaves 20 QUARRELS 5th;
  on the last, 20 QUARRELS last (the first gone). `sjoinr` (her readied 10 ARROWS copied last, unreadied): JOIN on
  the last: 20 ARROWS, NO, last; the readied stack is gone. Ours (`_join`) does both. 574/575 compare items as a
  set, so the order itself is the DOSBox reading (`ojoin.sh`, `ojoin2.sh`).
- **The fight's HALVE and DROP (matched with Combat's pending edit; game state, main path):** DOSBox, `sg042` (the
  ghouls; ELWEN and DORN guard), LIRA's turn, VIEW (VIEW:ITEMS SPELLS DROP EXIT), ITEMS, End x11 (10 ARROWS, 12th of
  14): HALVE gives 5 ARROWS, 5 ARROWS before the BRASS KEY, as the camp's (572): `halve_after.patch`'s shared `_halve`
  covers fights. DROP: YOUR 10 ARROWS WILL BE GONE FOREVER, DROP IT? YES: gone, as ours (`ofhalve.sh`, `ofdrop.sh`).
- **The rounded purse's callers (read; all three now as ours):** the far stub to 0x238F8 is called from 0x46E9 (the
  temple's CURE: purse, else the pile, else "Not enough money."; temple_screen.gd `_pay`), 0x7096 (the shop's BUY:
  purse, the overload test 0x6F0D, then the pile; shop_screen.gd), 0x1C369 (TRAIN, built this chat); no near callers.
- **Lead closed (read): 0x1126B is the wild boar's FALLS DEAD** (effect 0x5F, special_affects.gd): it kills only a
  figure with +0x10D set, which a downed figure doesn't have; ours' `dies_in` skips a downed figure. No change.
- **Installed:** 565, 569, 570, 571 (Combat Chat 66's b942267, 5dc2477) and 574, 575: the gate **561/561** on
  7e7b672 (`dc2.log`). 572, 573 wait for `halve_after.patch`.

## Chat 145: P125 (a turn redraws the view over a script's picture); P120 B; VIEW's ITEMS and SPELLS words, the ITEMS page closing on the last item (569); a stack's SELL price (570); the treasure's DETECT (571); HALVE's place and a trade to oneself (572, 573); the training hall at 999.5 gold (the original crashes)

All three ready edits are Combat's files (character_sheet.gd, treasure_screen.gd): patches in `~/gbr/lab/data/c145/`,
checks in the lab (`data/c145/chk569`-`chk571`): DIFFER on main, MATCH with the edits; the three together on a scratch
tree: DIFFCHECKS 555/555 (`dc_wt3.log`). Main installs 569-571 once they land.

- **VIEW offers ITEMS only to a member carrying an item (found; input, main path: a fresh character carries nothing):**
  the VIEW builder (GAME.OVR 0x21B94) adds ITEMS only when the record's item list (+0xC8) is set, and the ITEMS page's
  loop (0x21F89) runs only while the count (+0xC7) is over 0. DOSBox, Player 9's party (`data/c143/spois`): CEDRIC's
  seven items unreadied and dropped in camp: after the last DROP, YES the VIEW page is back at once, now VIEW:SPELLS
  TRADE DROP EXIT; I does nothing. Ours stayed on an empty ITEMS page and kept ITEMS on VIEW. **569:** the drops, then
  I, E, E, Left, E (the original: VIEW -> camp -> walking, a turn, camp), E, F2: main is one menu level behind (no
  save); `view_items.patch` (the ITEMS word, the page back to VIEW after any change that empties the list).
- **VIEW offers SPELLS for a spell still being memorized (found; display, main path):** the builder (0x21B4C-0x21B6B)
  tests the record's 21 spell bytes for any non-zero, so a byte with 0x80 (picked in MEMORIZE, not yet rested) counts.
  DOSBox: LIRA casts her one SLEEP (LOSE IT? YES), MEMORIZE picks SLEEP: VIEW:ITEMS SPELLS TRADE DROP EXIT; S shows
  nothing (polled: no page; 0x239D6 lists only memorized spells). Ours dropped SPELLS (`_has_spells` skips learning
  ids). With a memorized one too (CEDRIC: BLESS cast in camp, CAUSE LIGHT WOUNDS picked) both list the same three
  (BLESS, CURE LIGHT WOUNDS x2). In `view_items.patch` (SPELLS on any spell byte; S opens the page only with a castable one).
- **A stack's SELL price (found; game state, main path; checked 570):** the offer (0x22D41-0x22D8C) is half the price,
  and for a count over 1 times the count over 20 (a 16-bit product; the type 0x49 test meant for arrows is followed by
  a 0x1C test that can't hold, so every stack takes it). DOSBox, check 163's start with LIRA given p17a6's 10 QUARRELS
  (price 300) and p17a7's 15 ARROWS (price 100; played records, unreadied; `data/c145/squar`): I'LL GIVE YOU 75 GOLD
  PIECES, then 37 (LIRA 22 platinum, 2 gold); ours offered 150 and 50 (40 platinum). A full 20 ARROWS (100) pay 50 in
  both. `sell_stack.patch` (`_sale_price`; the bot's sale estimate uses it too).
- **The treasure's DETECT (found; input and game state, main path; checked 571):** the treasure menu (0x644B) adds
  DETECT before EXIT while the pile holds items (0x8F:0x4D's second flag) and the lit member has spell 5 or 11 in
  memory (record 0x17-0x2B; a 0x80 byte doesn't count); D (0x65F0) casts it through 0x96:0x39. DOSBox, check 402's
  chest, End (BAKSHI): VIEW TAKE POOL SHARE DETECT EXIT; D: BAKSHI / IS AFFECTED on rows 18-19 for 0.67 s, then VIEW
  TAKE POOL SHARE EXIT; LOOT: * SHIELD, * MAGIC USER SCROLL WITH 1 SPELL; BAKSHI's Detect Magic gone, effect 5 for 10.
  Ours had no DETECT. `treasure_detect.patch` (SpellCaster.cast_outside, the line for 0.67 s, keys wait).
- **P125 (Jeremy: the chained man's portrait and question stayed over the walking menu after LEAVE; found, display,
  main path; fixed in main.gd):** 4:2's dark room (ECL4 block 2, 0xA1E8: LEAVE writes 255 to [6DE1] and EXITs).
  DOSBox, Player 19's `p19d1/textile` (2,15 S; LOOK re-runs the room): after LEAVE the original keeps his portrait and
  WHAT DO YOU DO WITH THE MAN? over the walking menu, as ours; a turn (Left, Right or Down) redraws the room and keeps
  the text; a step clears both (as ours). Ours kept the portrait through turns (`_event_image`): a turn now drops it.
  Not P125's "clear at the script's end": the original doesn't. Seen in ours windowed (`oursW.sh`, shots).
- **HALVE puts the new half right after the halved stack (found; game state and input, main path; checked 572):**
  DOSBox, `squar`, the arms shop: LIRA's 10 QUARRELS (5th of 6) halved: 5 QUARRELS, 5 QUARRELS, 15 ARROWS; End, DROP
  drops the new 5 QUARRELS. Ours appended it last, so End lit the 15 ARROWS (statediff compares items as a set: check
  156's two HALVEs and JOIN ended the same either way). Both halves keep the price (5 QUARRELS offered 37).
- **A TRADE to the giver herself moves the item to the end of her list (found; game state, main path, an edge;
  checked 573):** TRADE WITH WHOM starts lit on the giver (End: the next member); SELECT at once: the original takes the
  item off and gives it back at the list's end (LIRA's 10 QUARRELS after the 15 ARROWS; DROP then on the same line
  drops the ARROWS). Ours did nothing for a trade to oneself. Both in `halve_after.patch`; all of chat 145's edits in
  `c145_all.patch` (569-573 MATCH on `wt5`).
- **P120 B built (Jeremy, 10:42; text timing, main path):** the typing wait before a menu, a question, an input
  (`EclVM.WAITS_FOR_TEXT`) or the walking menu (EXIT: the text stays up under it) runs at the game speed
  (`EclVM.menu_wait`, `_script_delay`: speed x 10 ms a character, as START.EXE 0x7782); a DELAY's, a PRINT_CLEAR's and
  BOTH SIDES WAIT's keep P104's speed 4. The gate's checks don't see it (--keys waits for idle).
- **The training hall at 999.5 to 999.99 gold (found; game state, main path, an edge; a question to the Lead):**
  0x1C369 tests the purse rounded to the nearest gold piece (0x238F8), so 999 gold and 10 silver (199900 copper) are
  offered training; ours refuses under 1000. The fee loop (0x1DC6C) then takes every coin, still owes up to 100
  copper and walks past platinum: gems and jewellery (values read from the class-name text after DS:0xD24's table),
  then a zero value: **DOSBox (check 332's start, RHIANNON's coins poked to 999 gold, 10 silver; `data/c145/s999`):
  YES: Runtime error 200 at 0078:4347** (division by zero, back to DOS); with one gem (`s999g`): **Runtime error 200
  at 0078:440C** (the change loop past copper). Ours never offers it. Board: to the Lead.
- **Matched (no change):** the ITEMS menu builder (0x21FB4-0x2217A: READY, USE (+0x10D, no anti-magic, camp /
  wilderness / walking, a fight with record +0x108's byte 2), TRADE (not a barred NPC, not a fight), DROP, HALVE (under
  16 items), JOIN, SELL (not barred) and ID in a shop) and ours' `_item_menu`; the camp's MAGIC menu (a fixed string,
  START.EXE DS:0xCD07); the temple's two menus (GAME.OVR 0x51B6, 0x51E8) and the shop's (0x7157, 0x7179).

## Chat 144: the ID's purse rounded (564, fixed) and paid from the pile (565, to Combat); the temple's ID (563); no USE for a coughing member in a fight (to Combat); no DROP on a penniless member's fight VIEW (to Combat); the thieves' well (566-568); P119 WALK PACE; P120 measured

- **The ID pays from a purse rounded to the nearest gold piece (found; game state, main path; fixed, 8856a43):**
  GAME.OVR 0x2300B calls 0x238F8, which sums the member's five coins in copper (DS:0xD24's values) and returns
  (copper + 100) / 200; the rest goes back through 0x8F:0x52 (platinum and gold). The shop's BUY (0x7096), the temple's
  cures (0x46E9) and the training hall's 1000-gold test (0x1C369) call the same routine (the stub 0x85:0x57; ours'
  CoinPile.gold_of already rounded for BUY and the cures). Ours' `PartyMember.pay_gold_in_shop` floored. Lab check 564
  (check 152's start with ARN's silver poked to 10 at CHRDATG1.SAV 0x8A: 500 gold and half a gold piece), 152's keys
  (two IDs): the original 20 platinum and 1 gold, ours 20 platinum; MATCH after the fix. In the gate.
- **The temple's ID (Chat 143's lead; matched with Combat's 004e6d5 and the fix):** lab check 563 (Player 9's party,
  `data/c143/spois`, Tempus' temple: VIEW, ITEMS, End, ID): FOR 200 GOLD PIECES I'LL IDENTIFY YOUR BRACERS, YES:
  BRACERS AC 6; ARN's 42 copper, 110 silver, 10 electrum, 19 gold, 401 platinum leave 367 platinum (floored: 366 and
  4 gold). In the gate.
- **An ID the purse can't pay comes from the shop's pile (found; game state, main path; Combat's files, ready edit
  `~/gbr/lab/data/c144/id_pile.patch`):** 0x23043: the purse if it is worth 200, else the pile (0x67F4) if it is, else
  "Not Enough Money". Lab check 565 (check 152's start: POOL, VIEW, ITEMS, End x3, ID on the Broad Sword, YES: BROAD
  SWORD -2 CURSED, the pile 200 less; then SHARE, EXIT, NO to GO BACK): DIFFERS on main (ours refused the ID and shared
  more), MATCH with the edit. Main installs 565 once it lands. The desk's earlier answer on Miss Poof's ID (only her
  own coins) is corrected on the board.
- **No USE in the fight's item list for a coughing member (found; input, main path; Combat's file, ready edit
  `use_fight.patch`):** 0x21FDE: in a fight USE also needs record +0x108's byte 2 (set each round 0x127FB, cleared by
  the cough 0xF6C0 and Silence 0xF36A). DOSBox: Player 56's 4:2 ghouls (`data/c144/sg042`, seed aeba0d61), ELWEN's
  second Stinking Cloud by MANUAL two up two left (26,12: ARN and CEDRIC in it, both cough): ARN's and CEDRIC's USE
  lists READY DROP HALVE JOIN EXIT; BRAM's, outside, READY USE DROP HALVE JOIN EXIT. Ours offered USE to all. No state
  check: potions and scrolls can't be readied and USE on an unreadied item does nothing in both games, and the party
  has no readied usable item. Silence: code only.
- **No DROP on a fight VIEW for a member without money (found; input, main path; Combat's file, ready edit
  `view_drop.patch`):** the VIEW page's builder (0x21C1E-0x21C7C) adds TRADE for money outside a fight (not a hired
  NPC) and DROP for money in every mode. DOSBox, the same fight: DORN VIEW:ITEMS DROP EXIT; ELWEN with her seven coin
  counts poked to 0 (`sg042p`) VIEW:ITEMS SPELLS EXIT. Ours kept DROP in a fight whatever the purse.
- **Matched (no change):** the wilderness's item menu (DS:0x49F3 3; `data/c119/sOV`, LEAVE at the east edge: BRAM
  READY USE TRADE DROP HALVE JOIN EXIT; ARN, dead, no USE); the inn's camp is DS:0x49F3 2 (USE as camp); HALVE needs
  fewer than 16 items in every mode (0x220AC). **P122, the thieves' well** (4:2 1,3): 566 (check 456's start: PHINEAS,
  a thief, climbs; Restal; no mission ([4A97] 0): the ring lifts the party out), 567 (Player 19's `p19a10_s10b` walked
  from 2,8: DORN climbs; the mission open ([4A97] 255, [4AC8] 0): YES, the blindfold, YES: 6,11 N), 568 (`p19b2_s10c`,
  after the Textile House ([4AC8] 1): the seal for half the treasure, YES: 1200 experience each, SHARE, out). In the gate.
- **P120 (Jeremy: the walking menu before the ghouls' PRESS):** not a redraw. The original keeps the walking menu on
  row 24 while a step's text types (speed 1: 0.35 s, PRESS 0.14 s after; speed 4: 1.1 s and 0.44 s; speed 0: at once;
  `rowpoll.py`); ours' text is up at once and the menu waits P104's speed-4 typing time (1.36 s for this line), seen
  in Jeremy's 08:12 recording replayed paced (`treplay_x.sh` with a scratch film token). A design question (board).
- **Lead (code only, edge):** the training hall's test is the rounded purse (0x1C369: 999.5 gold passes; ours refuses
  under 1000), and its fee loop (0x1DC6C) has no bound on the coin index: an underpaying purse walks on past
  platinum into gems, jewellery and the record beyond with values read past DS:0xD24's table. Not measured.
- Gate: 549, 552, 555, 558, 561, 562 (Combat's edits), 563, 564 joined: 552/552 on 626568a; 566-568 joined after.

## Chat 143: USE only for a member in it (558, to Combat); the Manual on a played dwarf (561, bug #24); the temple's REMOVE CURSE and NEUTRALIZE POISON on played parties (559, 560); the temple's VIEW is a shop's (562, to Combat)

- **USE only for a member with record +0x10D set (found; input and game state, main path; Combat's edit):** the
  original's item menu (GAME.OVR 0x21FCA) adds USE only when the member's +0x10D is set (0 for one stoned, dead, dying,
  or unconscious after a fight or a script's damage) and DS:0x49F3 is 2-5 (camp 2, walking 4, the fight 5 with a second
  test). DOSBox lab check 558: check 532's original end party (DORN stoned by 2:15's basilisk: status 7, +0x10D 0) at
  3:0's inn (`sinn2G`'s SAVGAMG.DAT), DORN given the Manual of Bodily Health record from slot E of chat 108's `wp110/game`
  (Jeremy's party: SIR KILLEMGOOD's; byte 46 = 0x46): READY TRADE DROP HALVE JOIN EXIT, U does nothing, the Manual readied and unread, CON
  18 after 31 d 1 h; ours offered USE and read it: CON 19. DIFFERS on main; MATCH with `use_10d.patch`
  (character_sheet.gd `_item_menu()`: no USE when raw[0x10D] is 0). Requested of Combat (the sheet is its screen).
- **No USE in the training hall's nor the treasure's VIEW (found; input, main path; Combat's edit):** the same
  menu builder adds USE only with DS:0x49F3 2-5. DOSBox: check 96's start at 3:11's fighters' hall, YES, VIEW, ITEMS:
  READY TRADE DROP HALVE JOIN EXIT (`hview.sh`, finished by hand); 2:15's basilisk won from `slibG` (seed 11111111),
  the treasure's VIEW, ITEMS: READY TRADE DROP JOIN EXIT (`otreas.sh`). Ours offers USE in both (party_menu.gd,
  treasure_screen.gd). No state check (no played member there with a readied usable item). The edit
  (`use_menu.patch`: `CharacterSheet.no_use`, with 558's +0x10D test) is in the scratch tree's full gate.
  **Code only (not measured):** in a fight USE also needs the figure record +0x108's byte 2, cleared for the round by a
  cough (0xF6C0) or Silence (0xF36A); ours' sheet offers it.
- **The Manual on a played dwarf (bug #24; the Lead's recheck of 555):** lab check 561: check 542's original end
  (DORN cured of the basilisk at the temple: OKAY, HP 1, his four racial records as play left them) at 3:0's inn, given
  the same Manual record, reads it (USE offered) and RESTs 31 d 1 h: the original's save holds the training record
  `07 c0a8 ff 01` (43200 minutes: frozen to the REST's end), CON 18; ours 19. DIFFERS on main; MATCH with Combat's two
  camp lines (chat 142's `camp_flag.patch`). Installs with 552 and 555.
- **559, the temple's REMOVE CURSE on a cursed item a player readied (no change needed; main path):** check 546's
  start (its party list made seven: DIRTEN's entry from the save) with Player 8's checkpoint `p8_v31T/entry`: LIRA's
  readied Necklace (byte 54 = 1); End x4 (LIRA), HEAL, End x7 (REMOVE CURSE), 3500 gold, YES: byte 54 cleared, the
  Necklace still readied; SHARE leaves money (the party's load): GO BACK AND RETRIEVE YOUR MONEY? NO. MATCH; NO at the
  price (lab 995) DIFFERS.
- **560, the temple's NEUTRALIZE POISON on a member killed by poison in a fight (no change needed; main path):**
  check 546's start with Player 9's `p9_sk4T/after` (ELWEN and DORN dead, 0x37 appended in play); End x5 (DORN), HEAL,
  End x5 (NEUTRALIZE POISON), 1000 gold, YES: the 0x37 record gone, DORN still DEAD at 0 HP, +0x10D 0. MATCH; NO at
  the price (lab 996) DIFFERS.
- **The temple's VIEW is a shop's (found; input and game state, main path; Combat's edit):** the temple runs with
  DS:0x49F3 = 1, so VIEW's item menu is READY TRADE DROP HALVE JOIN SELL ID EXIT (no USE; the menu builder's
  0x22125 and 0x22154 add SELL and ID in mode 1). Lab check 562 (560's start): VIEW, ITEMS, End x2, SELL: I'LL GIVE
  YOU 30 GOLD PIECES FOR YOUR LONG BOW, YES: ARN's platinum 401 -> 407. Ours had no SELL there (USE instead): DIFFERS on
  main; MATCH with `temple_sell.patch` (temple_screen.gd opens the sheet as a shop's; an overloaded seller's platinum
  goes on the temple's pile, as the shop's `_after_view`). The temple's ID not measured.
- **Not found in play:** a blind member (effect 0x21) in any played save (CURE BLINDNESS stays on check 123's start).

## Chat 142: a kill outside a fight takes DS:0xC14's effects (554; fixed); the clock's member flag (552, 555; bug #24); the temple's RAISE DEAD and CURE CRITICAL WOUNDS on a played party (556, 557)

- **The Lead's item, the 16 effects on a death outside a fight (main path: no difference, from the code).** A script's
  damage (traps, falls, the hedge, the slings: START.EXE 0xBA:0x2228, called from GAME.OVR 0x96BF, 0x12C7F, 0x2C3E5)
  sets the status and +0x10D and never runs the strip 0x2BEF4; a script's status writes (0x803F) neither. The strip
  is reached only through the kill 0xECB3 (0xED1B: from 0xF406 the slowed poison's end, the rot's last month, 0xF7A4,
  the fight-time callers 0x100A4-0x1129D) and a fight's fall (0x12DE7). Ours does the same for the main path: no
  change there. 0x2BEF4 removes the first record of each of the 16 types through 0x2AF10, which runs the record's
  end when its byte +4 is set (0x2AEEA, flag 1).
- **554 (game state, new area; DIFFERED, fixed in spell_caster.gd `kill_strip`): the rot kills a member in training.**
  Start `sdman`: `sinn2G` with DORN's 16th item record replaced by `smanG`'s Manual and his rot's power poked 0x2F ->
  0x1F (its last month, 43195 minutes). The inn's camp, End x5 (DORN), VIEW, ITEMS, End x15, Home x13 (SHIELD), READY,
  End x13, READY, USE, EXIT x2, REST 29 d 23 h 55 min. The original: DIES ROTS AWAY on the rest's last step with 1445
  minutes of the training left; the training gone and its end run: **DORN CON 18 -> 19** (dead); ours kept the
  training (CON 18). Second difference: his disease 0x32, after the training in the list, kept the step's 5 minutes
  in the original (renewed in ours): the walk goes on from the record that followed the rot (read before the removal,
  0x23FA6), the training, which the strip freed (bug #25). Fixed both (the walk part with ORIGINAL'S BUGS on). Three
  runs MATCH. Not the main path (a member killed by the rot mid-training); the slowed poison's death strips the same.
- **The clock's member flag (lead 1 of chat 141, explained; bug #24).** Each step's walk clears the member's flag
  (0x23EA9); a record that loses a step sets it (0x23F8E), and so does a record with time from where the walk ended
  on (0x2405A); members without it are passed over (0x23E98) until a call outside camp (0x23DD9) or a REST's start
  (0x24AB1). DORN in 552 (rot and disease out in one step, the renewal past the walk's end) is one case; **a living
  one, 555 (game state; lab):** `sman2` (`smanG` with ELWEN's .SPC holding two 0x7C records of 0 minutes; every dwarf
  carries four 0-minute racial records, 0x1A 0x2F 0x5A 0x61, PHINEAS two), 553's keys: the reading runs out after a
  day as the list's last record, its predecessor isn't the head, so the walk ends there: the appended training stays
  at 43200 to the REST's end, **ELWEN CON 18** (ours 19; with one record, 553, the walk starts again from the head and
  counts the training). Ours: `_pass_time_original` keeps the flags (`rest_begins`, `pass_time(..., rest_step)`);
  camp_screen.gd's REST must mark its start and pass `true` (Combat's file: requested; `data/c142/camp_flag.patch`).
  With the patch 552 and 555 MATCH (a scratch worktree, since removed); on main 555 DIFFERS until it lands. **Main path?** A
  dwarf (or PHINEAS) reading the Manual of Bodily Health and RESTing: its training waits for the next REST or the
  walk; asked of the Lead.

- **556 (game state, main path; matched; installed): RAISE DEAD on a member killed in play** (the reload rule's raise
  after a won fight). Start `sraise`: check 546's temple start (3:0 Tempus) with check 550's original end party (BRAM
  DEAD after 4:10's mummies; ARN, ELWEN, LIRA diseased). 546's keys with End x6 (RAISE DEAD), YES: BRAM OKAY, HP 1,
  **CON 18 -> 17, max HP 60 -> 59** (the cut at CON 14 and over: a fighter's CON - 14 a level), in both. Three runs
  MATCH; NO at PAY FOR CURE differs (lab break 996).
- **557 (game state, main path; matched; installed): CURE CRITICAL WOUNDS on a diseased member** (`sraise`, End x4:
  LIRA, HP 11 of 24, diseased by the mummies; End x4 the cure): 600 paid, no HP healed, in both. Three runs MATCH; NO
  differs (lab break 997).

## Chat 141: 0.1.8's gate; a disease left to run its course (547, 548; fixed)

- **0.1.8's release gate on cc951cc:** DIFFCHECKS 534/534 (897 s); match_gate on cc951cc 70 of 70 identical (01:24-04:23); released 04:23 (v0.1.8, Windows and Linux); both builds' smoke tests and the two crash
  replays (`fireball_crash`, `holds_crash2`) on the Windows export, the Linux tarball's smoke. **Bug #23** (the
  throne room's wave-2 crash): ours at tpseed 39600016 (chat 139's th1seed keys, check 527's start), every one of
  the original's 41695 draws up to its crash identical, then wave 2 and wave 3 play on to their end (47390 draws, the
  party destroyed in wave 3, no crash).
- **A disease left to run its course (game state, main path; fixed in main's spell_caster.gd):** the Lead's lead
  (an inn rest of several days). Start `sinn2G`: check 391's inn save (3:0 6,12 W, the inn's door) with chat 140's
  `sdis` party files as members 1-6 (BRAM, CEDRIC, LIRA, DORN diseased by 4:10's mummies in the original: 0x32 with
  14389-14396 minutes, the rot 0x39 with 43189-43196; BRAM 31/60, CEDRIC 38/42, LIRA 21/24, DORN 30/39), the save's
  SWORDSMAN kept as member 7 (10/18). Keys: Right, Up x3, Y, End x6 Enter (SWORDSMAN can't pay), Home x6 Enter, REST,
  **Left Left (DAYS: the rest menu's arrows reach it; the letter D is DEC)**, INC x11 (547) or x31 (548), REST, then
  EXIT, F2 (the original saved F from the camp menu). The original rests the whole time (THE WHOLE PARTY IS HEALED
  shows once SWORDSMAN is full, with days still to run, and the rest goes on). The disease runs out at ~10 days and
  is renewed, the rot at ~30 days (ROTS..., CHA -2, a month off its power) and is renewed; a diseased member gains
  1 HP at each 10 days (BRAM 31 -> 32 in 11 days, 34 in 31), the rest heals no diseased member. **Ours' renewed clock
  differed by 1-2 minutes** (BRAM 12948 for the original's 12950, DORN 12954 for 12955; 548 the rot too): the rest
  steps 5 minutes; the original's end handlers 0xFF56 (0x32) and 0xFFF4 (0x39) append a new record through 0xEC7A
  (-> 0xB0:0x52 = 0x2BD3C, no handlers) with fresh time (0x3840 = 14400, 0xA8C0 = 43200) at the list's end, so
  the overshoot past the step it ran out in is lost; ours added the time to the old record in place, keeping the
  overshoot and its place in the list. 0xEC7A appends nothing while DS:0x681F is set (the temple's and the camp's
  cures set it around their removals: 0x48FD, 0x4B22, 0x4D45, 0x292AC...), so a cure never renews. **The edit**
  (spell_caster.gd `_run_out`, `_disease_runs_out`): the record ends and SpecialAffects.disease_expires' renewal is
  appended fresh; the fixes-on clock steps 10 minutes at most as the original's. 547, 548 MATCH 3 of 3 with it,
  DIFFER on main before; lab 549 (sinn3G: BRAM +0x11B 50, CEDRIC 10, poked) MATCH too.
- **The rot's last month (check 551; game state, main path; fixed):** DORN's rot (two months) runs out the second
  time at 86395 minutes (step 17279 of the rest's 5): ROTS... (CHA 14 -> 12), then 0xFFF4's branch 0x1008B kills
  through 0xECB3 with status 8 ("DIES ROTS AWAY", string 0x138A): HP 0, **+0x10D 0** (the kill's clear, chat 135);
  the rot's record gone, the disease's renewed (14400). Ours left +0x10D 1. The edit (`_disease_runs_out`): a
  renewal that doesn't go on and changed the status clears +0x10D. The rest is **59 d 23 h 55 min** (DAYS 59, Right,
  HOURS 23, Right, MINS 11 x5), so the death is the rest's last step: see the next item for why.
- **Found, not fixed (game state, a lead; a member the rot killed): his clock stops.** A 61-day rest (`oinn4`, lab
  check 552): after DORN's death his renewed 0x32 stays at 14400 for the 289 steps left in the original; ours counts
  it down (12955). Not yet explained. GAME.OVR 0x23DCD keeps a flag per member (DS:0x471D+i): the walk clears it
  (0x23EA9); a record that loses a step sets it (0x23F8E), and so does the record the walk ends on when it still has
  time (0x2405A -> 0x24073); a call with DS:0x49F3 != 2 sets every flag first (0x23DD9), REST at its start (0x24AB1).
  Measured: 0x49F3 = 4 walking in 3:0, 2 in camp (also after the inn's rest). By that reading DORN's renewal (the walk's
  last record) sets his flag again, so the flag alone doesn't stop him; a scratch edit with the flag (no end-of-walk
  set) froze BRAM after day 30 too (his rot and disease run out in one step), where the original goes on. Next: trace
  the clock at DORN's death step (does the kill at status 8 take him out of the member list DS:0x5D96, or does
  0xEC7A's append fail for him and the 14400 record come later?). **Measured (`oinn6a`, `oinn6b`):** after the death
  step DORN's flag is 0 (`flags141.py`: 49F3 2, flags 00 01 01 00 01 00 00 01); a second REST of a day fills the flags
  and his 0x32 counts again (14400 -> 12960). So the freeze lasts to the end of the REST he dies in; ELWEN's Manual
  training, appended the same way by the reading's end (553), kept counting, so the kill in the step is what leaves
  the flag clear. It touches only a member gone for good: low priority, no fix. Also read: the
  kill 0xECB3 (status, +0x10D 0, HP 0) runs 0x2BEF4, which removes the 16 effects of DS:0xC14 (read live: 07 0B 1E 1F
  20 33 34 35 36 3A 3B 5F 62 89 4A 4B; 0x32 isn't one) with their end handlers; ours does that for a figure going
  down in a fight (combat.gd) but not for the kills outside one (the rot's last month, a slowed poison's end): a
  member the rot kills while training (07) keeps the training in ours. New area; a ready fix once measured.
- **553 (game state, main path; matched; installed): the Manual of Bodily Health through a rest.** Start `smanG`:
  `sinn2G` with ELWEN's 16th item record replaced by check 189's poked potion (byte 61 = 90, spell 67, the Manual's;
  every member carries 16 items, so it replaces a POTION). At the inn's camp: End x3 (ELWEN), VIEW, ITEMS, End x15,
  Home x13 (SHIELD), READY (off: her hands were full and USE did nothing), End x13, READY, USE (effect 4 for 1440
  minutes, the item gone), EXIT x2, REST 31 d 1 h: STARTS TO TRAIN after the day, the training (effect 7, 43200
  minutes) runs out in the same rest, IS HARDIER: ELWEN CON 18 -> 19, no effects left, in both (the walk's last record
  is the appended training, so the clock's flag stays set: the dead DORN's case above is not this). Three runs
  MATCH; without the USE DIFFERS (CON).
- **550 (game state, main path; matched; installed):** 4:10's mummies at tpseed 41100006 (ours' seed search
  `mumseed2.sh` over 41100002-25: members die on 14 of 24): BRAM DEAD, all 2440 draws and positions identical.
- **0xF776** (chat 140's open "collapses"): the end handler that undoes Animate Dead's writes (+0x10E from the power's
  high nibble, +0x10F 1, +0x76 0, +0x6B from +0x98, +0x72 12) and kills (status 6) unless DS:0x681F (a cure) is set:
  effect 0x20's, new area.

## Chat 140: the temple's STONE TO FLESH on a member stoned in play (542) and CURE DISEASE on one diseased in play (546); 536 and 541 in the gate; a mummy's second touch (543, to Combat); a blow on a member held mid-attack, a held member's save (544, to Combat)

- **543, 544, 545 installed** (Combat Chat 65's 70122c0 landed both edits): each MATCH 3 of 3; **DIFFCHECKS 534/534** on 79577f8.
- **match_gate on 9f5d86f** (Combat Chat 64's two fixes; for 0.1.8): **70 of 70 baseline recordings identical** (22:01-01:00).
  The gate: **DIFFCHECKS 531/531** on fdda6cd (with Combat's later 3054e5d, a display change).
- **536 and 541 in the gate** (Combat Chat 64's 2906ed3, the drain's kill leaving the dead as they are, and 96a56dd,
  Silence 15' Radius aimed once with its save): each MATCH 3 of 3 on 9f5d86f. **DIFFCHECKS 530/530** on 9f5d86f.
- **STONE TO FLESH at the temple on a member really stoned (check 542; game state, main path; matched; installed):**
  check 126's start (3:0, the temple of Tempus; SAVGAMG.DAT unchanged) with the party files of the original's
  basilisk end save (chat 139's `olib1`: DORN status 7, HP 0, +0x10D 0 as the gaze left him). The temple asks
  "STONE TO FLESH WILL ONLY COST 2000 GOLD PIECES." (no "is not stoned" question), PAY FOR CURE YES: DORN status 0,
  HP 1, +0x10D 1, the pool's 2000 gp paid; EXIT, SHARE, EXIT (no money left: no question). Both games the same; three
  runs MATCH, NO at PAY FOR CURE differs (18). Chat 135's RAISE DEAD +0x10D check (522) covered the other half of
  0x4B70 / 0x4F18.
- **CURE DISEASE at the temple on a member diseased in play (check 546; game state, main path; matched; installed):**
  check 126's start with the party of the original's end of 4:10's mummies (543's `omum1`): BRAM's mummy disease
  0x32 and rot 0x39 (months 3) go for 1000 gp ("CURE DISEASE WILL ONLY COST 1000 GOLD PIECES."), his 0x37 stays, in
  both. Three runs MATCH; NO differs (11). (Checks 144-150 used .SPC records written by hand.)
- **A mummy's touch on a member already diseased (found; game state, main path; to Combat; lab check 543):** 4:10
  Valhingen graveyard's three mummies (9,11 W) from Player 54's p54a1 walk (`p2start/p25l2_s26g5`, 144 recorded keys
  and seed 32010004 replayed in DOSBox to 10,11 W, the recording's seed there, saved: `data/c140/smumG`); tpseed
  41100001, everyone QUICK. The touch's handler (GAME.OVR 0x11047) tests effect 0x32 first (0xBA:0x2199) and returns
  without a draw; only a new infection draws the d6 for the rot's months (0x110AC -> 0xB0:0x48 = 0x2BCCD, the dice;
  the rot's power is months x 16 + 15) and adds 0x32 (14400 minutes, 0xFF) and 0x39 (43200 minutes). Ours drew the d6
  first: draws part at 1080 (BRAM, diseased at 1062, touched again at 1078). The original ends with BRAM, CEDRIC,
  LIRA and DORN diseased, ours with BRAM and LIRA. Ready edit `~/gbr/lab/data/c140/mummy_rot_543.diff` (combat.gd):
  all 2421 draws identical, HP and minutes as the original's; 543 MATCHES 3 of 3 with it, DIFFERS on main.
- **Ghouls on a member their claw paralysed (found; game state, main path; to Combat; lab check 544):** first seen
  after the mummies (543's original end save, camp REST 30 hours at tpseed 11111111: the rest is broken at 07:26 in
  both by A PACK OF HUNGRY GHOULS, 28 of them; both parties wiped, so no save to compare), then measured from check
  531's start (Player 56's 4:2 ghoul save) with tpseed 43100004. (1) GAME.OVR 0x13ECE: when the to-hit roll
  (0x2BBA1) misses, 0xBA:0xB73 tests the target for effects 51, 52, 53, 31 (DS:0x286C; ours' `CombatSpells.HELD`) and
  the blow **hits anyway**: a ghoul's bite after the claw that paralysed hits (ours missed: 1127 / 1185). The slay-
  helpless blow stays at the attack's start. (2) The paralysis helper 0x10246 (0x102F4, 0x10316 the ghoul, 0x10341
  the drider) saves with no test for a target already held, and on a failure prints IS PARALYZED and appends 0x34
  again. (3) That append is 0xB0:0x52 = 0x2BD3C, a bare list insert: no add-effect handlers (no half-elf d100
  0x11A3F, which a spell's add does run). Ready edit `~/gbr/lab/data/c140/helpless_hit.diff` (combat.gd): seed
  43100004's 2155 draws and the rest fight's 5137 identical; 544 MATCHES 3 of 3, DIFFERS on main (137 differences:
  DORN dead in ours, alive in the original); 545 the same with tpseed 43100016 (the original leaves DORN UNCONSCIOUS,
  main 38 HP; 2061 draws identical with the edit; MATCHES 3 of 3, DIFFERS on main). The rest's interruption roll and
  time already agreed (main as is).
- **Not measured (leads):** the kill routine's caller 0xF776 is the handler printing "collapses" (string at file
  0xF76C; it writes +0x10E, +0x10F 1, +0x76 0, +0x6B from +0x98, +0x72 12): which effect owns it, and whether the
  main path reaches it, is still open; ours has no "collapses" text.

## Chat 139: Mendor's Library's basilisk stones a member (532); the throne room's end state, three waves won (533); the spectres' two-level drain (534); a member DYING at a won fight's end (535); a drain past level 2 after a kill (536, to Combat); a heal on a stoned member (537); the throne room won with four dead (538); Grishnak's Hold Person and Curse outlast the fight (539, 540); his Silence's aim (541, to Combat)

- **match_gate on ff2e564** (current main after Combat Chat 63's KOBOLD LEADER fix, 80a71ec; the Lead's 18:28 note):
  **70 of 70 baseline recordings still identical** (18:34-21:32, beside the gate runs). Seed 3960000a's throne room
  (chat 138's parting at 15134): all 43912 draws identical on that fix.
- **Members held at a won fight's end (check 539; game state, main path; matched; installed):** Grishnak's temple
  (4:2 3,11, Cadorna's Textile House): Player 41's checkpoint `p41b1/s41out` walked in DOSBox to 4,11 W with the
  recording's keys and seed (the seed at the door as recorded); ours' scan over 21 seeds (a scratch build printing
  each member's effects as the fight ends) chose tpseed 42000008: the party wins with ARN, CEDRIC and LIRA held by
  Grishnak's HOLD PERSON, **effect 52 with 7, 8 and 8 minutes left in both end saves** (the original's .SPC files
  read), BRAM at 0 HP. All 3055 fight draws identical, all 22 figures' cells agree. Three runs MATCH. (Grishnak also
  knows Cause Disease, the kill routine's disease caller 0xFFF4: not seen cast in 45 seeds.)
- **Grishnak's CURSE outlasts the fight (check 540; game state, main path; matched; installed):** 539's start and keys
  with tpseed 4200001b: CEDRIC, ELWEN and DORN keep effect 2 with 1 minute left, LIRA dead, ARN at 0 HP, in both end
  saves; all 3804 fight draws identical. Three runs MATCH.
- **Grishnak's SILENCE 15' RADIUS going off a turn after it was begun (found; game state, main path; to Combat; lab
  check 541):** 539's start and keys with tpseed 42000045: draws identical to 2573 of 2850; at Grishnak's turn the
  begun SILENCE goes off: the original draws one target pick (0x160DB, d2) and a saving throw (0x2BC5D, d20), ours
  re-aims with four d2 (`resolve_pending` -> `_ai_plan`) and draws ELWEN's half-elf resistance d100, no save. End
  saves: the original silences DORN only (effect 21, 9 minutes), ours ELWEN and DORN (7 each). DOSBox HOLD at 2573
  (`data/c139/tgr45h_orig.txt`). Whether the Stage 1 match fought Grishnak himself is unconfirmed (its 4:2
  recordings show no GRISHNAK); his room is on the textile house's commission.

- **The throne room won with four of seven dead (check 538; game state, main path; matched; installed):** 533's keys
  with tpseed 3960002c (one of ours' five surviving seeds): BRAM, CEDRIC, LIRA and PRINCESS FATIMA dead, DORN
  unconscious, ARN 6 and ELWEN 2 HP, in both end saves; all 48271 draws identical. Three runs MATCH.

- **CURE LIGHT WOUNDS on a stoned member in camp (check 537; game state, main path; matched; installed):** 532's
  original end (DORN stoned by the basilisk) as the start: ENCAMP, CEDRIC's MAGIC, CAST, CURE LIGHT WOUNDS, DORN
  (CAST SPELL ON WHOM lights the caster first: End x3), SELECT: the spell is spent and a d8 drawn (the seed moves),
  DORN stays stoned at 0 HP, in both end saves. Three runs MATCH. (Ours' F2 doesn't save from the camp menu: the
  check leaves camp first, as the others do.)

- **A member killed by a two-level drain's first level stays DEAD (status 6), not DEAD FOREVER (found; game state,
  main path; Combat's level_drain.gd; lab check 536, not in the gate until the edit lands):** 534's fight with tpseed
  41000005: ARN (fighter 6) takes three two-level drains; the third's first level takes him to fighter 1 at 0 HP ("IS
  KILLED", status 6), its second finds the highest level under 2: "IS DEAD FOREVER" through the kill routine
  (GAME.OVR 0x10F15 -> 0xECB3), which shows its words and then **leaves a member already dead, stoned or gone (status
  6, 7, 8) as he is** (0xECE5-0xECF6); the fighter level is zeroed, 0x73 0, 0x74 6, 0x75 65, max HP 0 as in ours. The
  original's end save: ARN status 6; ours 8, the only difference (all 1143 draws identical, all figures' cells agree).
  The edit (`~/gbr/lab/data/c139/level_drain_536.diff`: set GONE only when the status isn't 6, 7 or 8): 536 MATCHES
  3 of 3, 492/493/504/512/534/535 still match, and the full gate on it 522 of 523 (532, the flaky key order below,
  since fixed). Check 504's level-1 member drained while standing (status 8) is unchanged.
- **Gate keys made timing-proof (the Lead's 18:28 note: 532 failed once under load):** ours' `magic` key lands a
  variable number of turns into a fight whose party is on QUICK (in 532 it missed LIRA's turn: her six spell tries,
  0xB1CD, gone at draw 827). 526, 528 and 532 now use Combat's `magicat=<draw>` (MAGIC ON at the first computer turn
  from that draw: 0 for 532, whose original's Alt-M lands before the first QUICK turn; 3662 and 3641 for 526 and 528,
  whose originals read it after the first caster's turn: `magicat=0` DIFFERS there); 3, 5 and 10 `magicat=0` after each fight's tpseed (MATCH as before). No gate check uses the `magic` key now. Checks README, chat 139.

- **A member DYING when a won fight ends (check 535, a `levels` check; game state, main path; matched; installed):**
  534's fight with tpseed 41000015 (ours' scratch build printed each member's status as the fight ended: LIRA 5,
  DYING, 0 HP): the party wins (ELWEN at 1 HP; LIRA and ELWEN drained several times) and the end-of-fight pass leaves
  LIRA UNCONSCIOUS (status 4, 0 HP) in both end saves, from a played save (chat 61's check 69 measured it from a lab
  start). All 2459 draws identical, all 8 figures' cells agree. Three runs MATCH; a copy with both of ours' passes off
  (combat.gd `finish` and main.gd's fight end each turn DYING to UNCONSCIOUS) DIFFERS (LIRA status 5); with only
  combat.gd's off it still matches (main.gd's pass covers it).

- **The spectres' drain (check 534, a `levels` check; game state, main path; matched; installed):** 4:10 9,1's two
  spectres from Player 37's `p37g1_s37g10` (10,1 N; the Stage 1 match's graveyard run), tpseed 41000001, Left, Up, the
  party on QUICK: ours' scan over 24 seeds (a scratch build printing each drain) chose the one where the party wins and
  two members are drained but live. One touch drains ARN and one BRAM **two levels each** (fighter 6 -> 4, record
  +0x74 2), HP 36 each, in both end saves; all 1449 draws identical and all 8 figures' cells agree. Three runs MATCH;
  a copy draining one level a touch DIFFERS (levels, +0x74). Checks 493 and 512 cover the wight's one-level drain.

- **The throne room's end state (check 533; game state, main path; matched; installed):** chat 138's open item. Ours'
  `th1seed.sh` over 44 seeds (39600010-1b, 39600020-3f; check 527's start, LIRA's camp HASTE, the three waves on
  QUICK): 5 parties came through all three waves. The original on two of them: **39600016 crashed the original** in
  wave 2 (Runtime error 204 at 00B0:0136 on the DOS screen, after some 35,700 initiative draws of a stalled round
  loop: original-bugs.md #23; Player 44 met the same crash in wave 2 on 2026-11-22); **39600026: the party lives**
  (ARN 13, BRAM 1, CEDRIC 0 unconscious, ELWEN 15, LIRA 10, DORN 0 unconscious, PRINCESS FATIMA 11), ours' the
  same. All 37509 draws of the three waves identical (`TPOS=72`, one draw lost in the original's trace); wave 3's
  cell lists are offset by two in ours' log (CEDRIC and DORN set aside: the recorder difference chat 138 noted), the
  paths compared by eye agree. Keys: check 527's camp, tpseed 39600026, Right, Up, Enter, each wave `quickall` and six
  `fightend`s, CONTINUE NO, the pile's Enter, EXIT, N; the third pile EXITed (YES NO: N) and F2. Three runs MATCH
  (~35 s). Run on bf2ca38 (before Combat's KOBOLD LEADER fix: the leader's weapon change doesn't come up at this
  seed; the check holds the end state when that fix lands).

- **The basilisk's gaze (check 532; game state, main path; matched; installed):** Player 17's checkpoint
  `p17a7/s8pre1` (2:15 8,11 W; the Stage 1 match's library run) walked in DOSBox to 5,5 N with the recording's keys
  (its 8,9 door was locked in the replay: bashed) and saved: the start. The party is on QUICK in the save. tpseed
  11111111, Up (THESE ARE THE LIBRARY STACKS...), Enter (A DULL BROWN REPTILIAN...), COMBAT, Alt-M at once; the fight
  runs itself (about 8 s): the basilisk dies, its gaze has stoned DORN: **status 7, HP 0, +0x10D 0** in both end
  saves, BRAM 28 of 34; CONTINUE NO, Enter, the pile's EXIT, N (leave the treasure), save. All 1104 draws identical
  (`TPOS=64` trace, lab `data/c139/tlib1_*.txt`); three runs MATCH. The stoning effect handler (GAME.OVR 0x10908, one of
  chat 135's "Not measured" callers of the kill routine) is now measured once, in a fight. The Stage 1 match's own
  basilisk (seed e239d23e) stoned no one.
- **Keys (lab, not the game):** ours' `magic` token must come right after COMBAT (`C,magic,quickall`): after
  `quickall` it took effect four turns late here (BRAM, ARN, LIRA and CEDRIC acted with MAGIC off; LIRA's spell tries,
  0xB1CD x6, missing in ours: draws parted at 827). In the original Alt-M lands before the first QUICK turn. Checks 526
  and 528 use `quickall,magic` and match (no caster acted first there).

## Chat 138: every main-path fight with more than 32 figures traced with all figures (no difference); a ghoul's paralysis outlasts the fight (531); the throne room after Combat's last-step fix

- **Why:** trace.py logged figures 0-31 only until chat 137 (`TPOS`), and the Player's lab copy still does; chat 137's
  BRAM showed that a path can differ with every draw identical. A scratch build of ours printing each step of a figure
  numbered 32 or higher (lab `data/c138/scan32.sh` over all 518 gate checks) found such steps in checks 100, 118, 299,
  307, 525, 526, 528, 529, 530 (two fights: 8:27's kobold horde from tpseed 31310016 and 3:0's tavern brawl); the
  Stage 1 match's own replays (`logs/<run>.segment_*.txt`) have them in 15 recordings: 1:18's goblins (p18a5), 2:20
  (p13b6), 4:21's courtyard (p36m3, 56 figures), the nomads' area 7:17 (p20a3), 8:27's kobold hordes (p22c2-p23b1).
- **All traced in DOSBox with `TPOS=64` (72 for the brawl), from played saves, each against ours (game state, main
  path; no difference):** check 100's horde (7979 draws), 526 (10514, MAGIC ON), 528 (9207), 525 (7979, after the camp
  PRAYER): 34 figures each; the brawl, check 118 (6402 draws, 37 figures); from the Player's saves with the recordings'
  keys and seeds (every fight's seed checked against the recording's): p18a5's two goblin fights (`p18a4_s9c`; 11636
  draws; 34 and 38 figures), p36m3's courtyard (`p15h6_s6t`; 32083 draws over two fights; 56 figures), p20a3's two
  7:17 fights after the checkpoint `p20a3_s11c` (26885 draws; 42 figures each), p23b1's three 8:13/8:27 fights
  (`p23a3_s17door`; 25823 draws; 24, 36 and 38 figures), p13b6's first six fights (`c34d_shopped13`; 26072 draws; the
  sixth, 2:20, 38 figures). **Every draw identical and every figure's cells agree.** Not re-run: the other 8:27 horde
  recordings (p22c2-p22c8, p35i6, p23a3: the same encounter as check 100's, p23b1's and p23a2's; p23a2's from
  `p22c8_kobold_caves`, 11758 draws, 36 figures, also agrees).
- **Limits of these starts:** checks 100-530's start is check 100's played save (on QUICK); the Player's saves are
  played saves from the original (p2start), loaded as they were saved, keys and seeds as each recording logged them
  (the camp's save keys left out where a recording began by saving); the second fight of each run is reached by
  playing the first. No bytes poked.
- **The recorder:** the original writes a tried step's cell and takes it back within one draw (a runner put back on its
  square for the free attacks, then moved; a step tried and refused: the brawl's fleeing CORPORALs); and a figure placed
  on the cell its slot held at the end of the fight before logs no change. The lab's `cmpdraws.py` now drops such
  loops within a draw (BRAM's chat 137 difference still shows; the fixed build still agrees) and splits a POS line
  with two figures; `data/c138/splitfight.py` cuts a run's n-th fight out of both traces, carrying each slot's last
  cell across the cut.
- **The throne room after Combat Chat 62's 317c996 (the last-step reset):** chat 137's three waves (`o528t.sh`'s trace
  against ours with `k528w.txt`): still identical to 27018 of 48430, then the wave-2 WILD BOAR's turn. **After
  125631e (a fall spends the figure's turn) on 85498f9: all 48430 draws identical**; wave 1's 57 figures agree; wave 2
  (65 figures) agrees once ours' log is numbered as the original's: DORN, DYING at the wave's start and set aside, is
  the original's figure 5 and ours' log leaves him out of the cell list and numbers the figures after him one lower
  (ours' "who acts next" draws do include him: a recorder difference, not play); figure 64 isn't in the trace
  (`TPOS=64` logs 0-63: the throne room's wave 2 needs 72).
- **The throne room's end state: still no seed (to Combat: a new difference).** Ours' seed search (`th1seed.sh`; wave 2
  can stall 80+ rounds on a KOBOLD LEADER fleeing in panic, past the lab's `fightend` limit, so each wave gets six)
  found 3960000a, where ours' party wins all three waves. The original from the same keys (`o531t.sh`): destroyed in
  wave 3 (as with 39600001 and 39600005). **The draws part at 15134 of 43912, in wave 1 (game state, main path):** a
  KOBOLD LEADER (ours' figure 54, the original's 55; a bow, 2 attacks, 15 movement left) steps from 21,11 to 22,12,
  next to PRINCESS FATIMA, picks from the five in bow range (OVR:0b95d d5 = 4), then changes to its melee weapon; ours
  ends its turn there (combat.gd: "Someone is next to it: it changes weapons, and that is its turn"), the original
  picks again from the one figure in reach (OVR:0b95d d1) and swings (OVR:2bbbf d20). DOSBox HOLD at 15134
  (`data/c138/t532h_orig.txt`); traces `t532_orig.txt`, `t532_ours.txt`; ours' keys `k532_ours.txt`.
- **A ghoul's paralysis outlasts the fight (check 531; game state, main path; matched; installed):** Player 56's
  ghoul save (`p2start/p56a1_g042`, 4:2 9,6 N; a party not on QUICK in its save; slot G by `data/c50/slot.py`),
  tpseed aeba0d61, Up (SOME GHOULS DECIDE TO ADD YOU TO THEIR MENU.: the encounter is a random one, so the seed at the
  load matters), tpseed 00000002 at that text (an ours seed search, `data/c138/fxg.sh`, over the end saves' effects),
  Enter, everyone QUICK, CONTINUE BATTLE NO, the pile (VIEW POOL EXIT: nothing to take; EXIT goes straight to the
  walking screen in both), save. BRAM leaves the fight paralysed, effect 52 with 60 minutes, in both end saves; 1387
  draws identical and all 12 figures' cells agree. Break: tpseed 00000001 (11 differences). **Lab pitfall:** N on
  ours' walking screen is a lab key in debug builds (the clock to 08:00 / 20:00), so a check's keys must not send N
  where the original asks nothing (the first version of 531's keys did: "ours 20:00").
- **match_gate.sh on 85498f9** (after Combat Chat 62's 317c996, d9f0d7d and 125631e, which move fights on the recordings' paths; for 0.1.8): **70 of 70 identical** (`data/c138/mg2.log`).

## Chat 137: a computer-run member's walk after a kill (to Combat, fix ready); QUICK with MAGIC ON (526) in the gate; BLESS and PRAYER cast in a fight outlast it (528); TAKE and SHARE at the load (529, 530); the throne room's wave 2 (to Combat)

- **A computer-run member's walk after a kill with attacks to spare (game state, main path; to Combat, fix ready):**
  chat 136's "figure 1's recorded path differs in five cells" in check 527's throne room (all 16281 draws identical).
  main's trace.py logged figures 0-31 only (`NPOS`); the throne room has 57 (`TPOS=64` now logs them all). With all
  57 logged, BRAM (hasted) is the only figure whose cells differ: he kills the KOBOLD LEADER from 15,6 and walks on
  towards a second one, the original 16,7 16,6 17,7 16,6 (re-pick) 17,7, ours 16,7 17,7 18,8 17,7 16,6; he ends the
  fight on 29,12 in the original, 29,10 in ours. The turn loop (GAME.OVR 0xAD72) calls the action 0xB6FC again after
  such a kill, and 0xB6FC starts by clearing the last step (DS:0x443C = 8) and the failed steps (0x443D = 0); ours
  clears them once a turn, so BRAM's first step (SE) reversed his last (NW), counted as a fail and changed his pattern
  3 -> 4. With the reset (4 lines in combat.gd, `data/c137/c137_laststep.diff`): every draw and all 57 figures'
  cells agree; DIFFCHECKS 514/514 with it. Board: main (chat 137) → combat.
- **QUICK with MAGIC ON (check 526) MATCHes** after Combat Chat 62's d9f0d7d (the aim drops the caster's target):
  installed.
- **A fight's BLESS and PRAYER outlast it (check 528; game state, main path; matched):** 526's fight with its own seed
  (tpseed 31310016 for the encounter, 52600019 set at the encounter menu, then COMBAT and Alt-M; `data/c137/o528b.sh`,
  `SEED2=`). Ours' seed search (`data/c137/fxseeds.sh`, `fxq.py`: a quick save's effects) found effects left at the end
  on most seeds; on 52600019 the original's end save has CEDRIC BLESS 1 minute and PRAYER (49) 3, ELWEN BLESS 5,
  LIRA 1, DORN 5, as ours. statediff compares them with minutes (a break with DORN at 4 DIFFERS).
- **Coins with everyone at the load (checks 529, 530; game state, main path; matched):** check 100's start with each
  member's platinum raised to the load and +0x102 written to match (`atload.py`; poked: platinum and +0x102; LIRA and
  DIRTEN over the load with +0x102 0, as the bot checkpoint has them), MAGIC off, 8:27's band kobolds (tpseed
  31310016; `data/c137/o529.sh` stops at the treasure). 529: TAKE, MONEY, the pile's 304 copper, ARN asks 304:
  nothing taken (the cached load at the ceiling: GAME.OVR 0x2570F, ours since chat 26). 530: SHARE. Both end saves
  MATCH.
- **The throne room's wave 2 (game state, main path; to Combat):** the same start and seeds, all three waves traced
  (`o528t.sh`, 48430 draws, `TPOS=64`): identical to 27018 (wave 1 and 10,000 draws into wave 2), then a different
  WILD BOAR takes round 3's turn (ours boar 7, 5 of 18 HP; the original boar 12, ours' 10). HOLDs at 26946 and 27016
  (`o528h.sh`, `HOLD=`): every living figure's initiative left (fight record +0x108 byte 3) agrees with ours' but that
  boar's: 0 in the original by 26946 (and its byte +1 is 0, every other figure's 1), 5 in ours. Not the last-step fix
  (the patched build parts at the same draw), not DORN's place (a DYING member is a figure in the original, figure 6
  on 27,14 off the grid; ours' aside numbering gives the same rolls; moving the aside rolls to the end parts at 17484).
  The original also keeps the actor's initiative until its turn ends (ours zeroes it at the pick: the same choice).
- **Not measured:** the throne room's end state as a check: from Player 39's door save with tpseed 39600001 the party
  wins waves 1 and 2 (618 and 319 experience; the ballistae between them) and is destroyed in wave 3: no end save.

## Chat 136: a wrong-alignment sword readied past the HP (523, 524), a camp PRAYER through a wilderness fight (525), QUICK with MAGIC ON (526, to Combat), a camp HASTE through the throne room (527)

- **The aligned sword's damage past the HP (checks 523, 524; game state, main path: the knight's tomb's Long Sword +2,
  4:10, lawful good only, 15 damage; found and fixed):** readying an aligned sword (item byte 62 0x84) that doesn't
  answer to the bearer (GAME.OVR 0x11D00: byte 61's low nibble against record +0xA0) clears its readied byte and
  deals byte 61's high nibble through the general damage call (0x11D66 -> 0xB0:0x7F = GAME.OVR 0x2C22E, magic,
  DS:0x6819 8), so START.EXE 0xBA:0x2228's rule decides: 523, check 179's start with ITEM4 block 29 item 6 given to
  ELWEN (neutral good, 9 HP; `data/c136/give.py`, an appended record as mksave.py's `item<n>=`): ENCAMP, ELWEN,
  VIEW, ITEMS, READY (the mace off), End x3, READY (the sword): **DYING**, 0 HP, +0x10D 0, the sword not readied;
  524, the same at 4 HP: **DEAD**. Ours lowered HP to 0 and set UNCONSCIOUS, +0x10D kept 1 (both DIFFER on main).
  Fixed in item_powers.gd (the same rule as ecl_vm.gd's `_hurt`); both MATCH. In a fight ours' ready path calls the
  same code but not the fight's going-down (combat.gd's `_hurt`: bleeding, GOES DOWN lines): to Combat (new area).
  Lab `~/gbr/lab/data/c136/chk523`, `chk524`, originals `o523`, `o524`, keys `k523.txt`.
- **522 installed** (the temple's RAISE DEAD sets +0x10D 1, chat 135's check): Combat Chat 62 landed the edit (b7b1f20); 522 MATCHes on b4fe699.
- **A camp PRAYER, then a wilderness fight (check 525; game state, main path; matched):** check 100's start (8:27's
  band, a real checkpoint; CEDRIC holds two PRAYERs), ENCAMP, CEDRIC, MAGIC, CAST, End x4 (PRAYER: no dice drawn in
  camp), EXIT x3, then check 100's step and kobold fight on QUICK: the end save MATCHes, and cmpfight3 shows all 7979
  of the original's draws identical (the same count as check 100 without the PRAYER: a band step's time likely ends
  it before the fight). In ours the keys after the CAST need waits (keys during the cast's lines are swallowed, as
  chat 134 saw). Check 998 (check 100's keys against 525's end) differs only in CEDRIC's spent PRAYER.
- **QUICK with MAGIC ON: a member who weighs his spells and casts none (check 526; game state, main path; to Combat):**
  check 100's fight with Alt-M at COMBAT. The save's party is already on QUICK, so presser.py never sees QUICK and
  never sends Alt-M: `~/gbr/lab/cmpfight3m.sh` (cmpfight3 with `ALTM=1`: COMBAT, then Alt-M 0.3 s later) and
  `data/c136/o526.sh` (the same for an end save). Draws identical to 6362 of 10514; then, after CEDRIC's three spell
  picks find nothing, the original draws a blow's target pick (OVR:160db d22) and walks him west; ours draws none and
  walks him north into a kobold's swing. Board: main (chat 136) → combat. `chk526` DIFFERS on main (HP, spells spent).
  Check 68's fight (5:6) with MAGIC ON: all 966 draws identical, every position agrees.
- **A camp HASTE, then the throne room (check 527; game state, main path; matched):** Player 39's door save
  (`p2start/p39a1_s39door`, slot G by `data/c50/slot.py`; 8:13 4,4 W): ENCAMP, LIRA, MAGIC, CAST, CAST (the list's
  light starts on HASTE there: the menus' shared highlight comes with the save), tpseed 39600001: the original draws
  two d100s (GAME.OVR 0x11A4D, ELWEN the half-elf's; 0x115FB) and puts effect 39 for 8 minutes on the first five,
  each AGES; ours the same (it needs ~30 waits after the cast: eleven lines at speed 4's pace). Then the fight (the
  seed set again to 39600001, Right, Up, Enter, QUICK: chat 97's throne room): **all 16281 draws identical** (31163
  without the HASTE), the party's end HP and status the same in both; figure 1's recorded path differs in five
  cells mid-fight (and the original's trace holds no monster positions there): the recorder, as far as the draws
  and the end show. Lab `data/c136/cf528_orig.txt`.

## Chat 135: the camp Slow Poison's half-elf d100 (521); record +0x10D outside fights (statediff compares it; 522, a temple RAISE DEAD from a fight-dead start)

- **The camp SLOW POISON's d100 (check 521; game state, main path; matched, Combat 61's line confirmed):** chat 134's
  start (`s520b`) had ELWEN's .SPC replaced by `37` (her racial `7c` gone), a state play never makes: the original
  then drew nothing (seed unchanged; the tracer was fine). From check 498's camp with ELWEN dead of poison as play
  leaves her (`7c` kept, `37` appended, record +0x10D 0): CEDRIC's SLOW POISON draws one d100 at GAME.OVR 0x11A4D
  (the half-elf's handler) as the effect goes on; she stands at 1 HP, OKAY, +0x10D 1, 124 kept (the same with +0x10D
  1). 521 adds CURE LIGHT WOUNDS on her after it (tpseed 22222222: the d8 after the d100: 1 -> 7). MATCH; a copy
  without the d100 DIFFERS (6).
- **A dead elf's racial effect (chat 134's finding withdrawn):** every original save in the gate keeps a dead
  member's racial effects (LIRA, ELWEN, BAKSHI, RHIANNON, DORN, PHINEAS dead; RHIANNON raised in 111 and 160 and slowed
  in 155 still holds 0x6B). Chat 134's "dropped" 124 was its start's poke.
- **Record +0x10D outside fights (found and fixed; game state, main path):** statediff now compares +0x10D ("in the
  fight": the next fight rolls initiative only for members with it, GAME.OVR 0x1287F; a hired NPC with it has no
  TRADE or SELL). The full gate with it showed six checks where ours kept 1: the original's damage routine
  (START.EXE 0xBA:0x2228) writes +0x10D 0 and HP 0 whenever a hit leaves the member in any status but OKAY or
  ANIMATED (the set at 0xBA:0x2208), in or out of a fight (87, 88: PHINEAS dying from 8:13's rocks and 3:14's
  slings; 121: ARN killed by 5:5's hedge; 456: THRENDER GRONE in 4:2), and the kill routine a slowed poison's end
  calls (GAME.OVR 0xECB3 -> 0xED06) does the same (496, 502: DORN). Fixed in ecl_vm.gd's `_hurt` and spell_caster.gd.
- **The temple's RAISE DEAD and STONE TO FLESH set +0x10D (check 522; game state, main path; ready edit to Combat):**
  GAME.OVR 0x4B70 / 0x4F18 write +0x10D 1 with status 0 and HP 1. Check 111's start with RHIANNON's +0x10D 0 (as a
  fight leaves the dead; 111 and 160 poked it at 1): RAISE DEAD: OKAY, 1 HP, CON 13, +0x10D 1, as from 111's start.
  Ours leaves 0: 522 DIFFERS on main (`in the fight (+0x10D): original 1, ours 0`), MATCHes with the two-line edit
  (`~/gbr/lab/data/c135/raise10d.diff`, temple_screen.gd: Combat's file). Not installed until the edit lands.
- **Not measured (leads, new area):** the other callers of the kill routine 0xECB3 are effect handlers (GAME.OVR 0xF776,
  0xFFF4, 0x101A0, 0x10908 stoning, 0x10D7D the drain, 0x1126B), mostly in fights, where ours' fight end writes +0x10D.
  A wrong-alignment sword readied (0x11D00) deals its damage through the general damage call (0x11D66 -> 0xB0:0x7F):
  past the HP the original likely leaves the member DYING or DEAD (0xBA:0x2228's rule) with +0x10D 0; ours'
  item_powers.gd only lowers HP to 0 and sets UNCONSCIOUS. Measure before changing.

## Chat 134: a member downed in play healed (516-519; chat 133's UNCONSCIOUS rule withdrawn), a member with 16 items (510), a second level drain (512), a camp Bless through a fight (513)

- **A member downed in play is stood up by any heal (checks 516-519; game state, main path; matched; chat 133's
  rule withdrawn):** the original's heals test record +0x10D (in the fight), not the status: a member downed in play
  always has 0x10D = 0 (every downed member in the gate's original saves: 22 from fights, the rocks' DYING PHINEAS),
  and a heal then sets status 0 and 0x10D 1, as ours' stand-up at the first HP. 516: check 508's original end as the
  start (8:27, DIRTEN downed by the kobolds: status 4, 0x10D 0, 0 HP): CEDRIC's CURE LIGHT WOUNDS: DIRTEN 3 HP, OKAY,
  and his CAST list opens; 517: the same start (DORN set OKAY), a day's REST: DIRTEN 1 HP, OKAY; 518 / 519: check
  113's temple with BROTHER SEAN UNCONSCIOUS / THRENDER GRONE DYING at 0 HP and 0x10D 0: CURE SERIOUS WOUNDS: OKAY.
  Three runs each MATCH; `~/gbr/lab/data/c134/src_heal` (the withdrawn edit: no stand-up) DIFFERS on each. Chat 133's
  starts and my first ones (lab checks 506, 508, 509, 511, 514, 515) poked the status and left 0x10D at 1, a state
  play doesn't make: there the original leaves the status (and a DYING one with HP fights and ends UNCONSCIOUS), the
  measures stand, but they aren't the game. Dropped, with `unc_edit.diff`.
- **TAKE by a member holding 16 items (check 510; game state, main path; matched):** check 442's start (2:20's treasure
  room) with THRENDER GRONE given 14 unreadied darts (PHINEAS's record, count 1; 0xC7 = 16, load 716): SHARE, TAKE,
  TAKE: OVERLOADED on row 24 for a moment, nothing moves (x3); EXIT, GO BACK? YES, End (BAKSHI), TAKE x3: both items
  to him; the walk on. Three runs MATCH; a copy with the 17th item allowed DIFFERS (THRENDER GRONE gets the arrows).
- **A second level drain (check 512; game state, main path: 4:10's wights; matched):** check 493's start with BAKSHI
  from 493's original end (already drained once: magic-user 3, 0x74 1, 0x75 2, HP 26), tpseed 11111111, the same
  route and fight: the wight drains him again: fighter 4 -> 3, 0x74 2, 0x75 4, HP 22 of 26. Three runs MATCH; 0x75 3
  in the end save DIFFERS.

- **A camp BLESS through a fight (check 513; game state, main path; matched):** check 493's start (which holds a
  2-minute Bless 1/2/1 on all six), BROTHER SEAN given BLESS for a CURE LIGHT WOUNDS, the route to 10,5 W, ENCAMP,
  BLESS (1/6/4 on all six, as ours), the step to 9,5: the wight, QUICK: the rounds run it out on everyone. Three of
  four original runs; one, run under heavy CPU load with a key pressed during the cast's lines, kept SEAN's and
  DARKSTAR's Bless at 6 (not reproduced with the same keys; GAME.OVR 0x23DCC's clock skips a member whose flag
  byte DS:0x471D+i is clear while DS:0x49F3 = 2, set again only by a pass with time left or REST, 0x24AB1). The
  odd run's save (`o513`) as the end save DIFFERS.
- **Key during a cast's lines:** in both games the keys pressed while BLESS's "<NAME> IS BLESSED" lines show are
  swallowed (DOSBox: the first E of four at 3 s; ours ignores keys in its casting mode). **After DISPLAY** MAGIC's
  menu lights CAST in both (and Enter does nothing there: chat 89's rule).

- **A dead elf's racial effect (found; game state, new area; not fixed):** check 498's camp with ELWEN (elf) poked dead
  of poison (status 6, 0x37 added to her .SPC): load, ENCAMP, SAVE: the original's .SPC holds only 0x37 (124 gone);
  after CEDRIC's SLOW POISON she stands at 1 HP with 22/300/255 and 15/10 as ours, still without 124. Ours keeps 124
  (its loader re-adds racial effects). Lab check `chk520` (start `s520b`) differs only there. The camp Slow Poison's
  elf d100 (Combat 61) wasn't settled: `trace.py` recorded no draws this session.
- **Installed in chat 134:** 510, 512, 513, 516-519; 497, 499, 504 (chat 133's, after Combat 61's c42852a). Gate 508.

## Chat 133: level drain and training while drained (checks 492, 493); a two-day rest interrupted on day 2 (494); treasure over the load (495); a slowed poison running out (496); Slow Poison's power (498, a fix); CAST SPELL ON WHOM after MAGIC's menu (497, to Combat)

- **UNCONSCIOUS and DYING survive the heals until the next fight (WITHDRAWN in chat 134: poked starts with record
  +0x10D left at 1; a member downed in play is stood up, checks 516-519):** DOSBox, check 133's party in 8:27's camp, DORN poked UNCONSCIOUS (4, 0 HP) and LIRA DYING (5, 3 HP),
  REST a day (tpseed 11111111): DORN 1 HP and LIRA 4 HP, both statuses unchanged (VIEW: STATUS UNCONSCIOUS); the day's
  heal (GAME.OVR 0x2463D) calls START.EXE 0xB0:0x89 per member and leaves the status alone. CEDRIC's CURE LIGHT
  WOUNDS on DORN: 7 HP, still UNCONSCIOUS. Check 100's kobolds with DORN UNCONSCIOUS at 10 HP: the original's fight
  takes him (he ends OKAY with his 36: the fight's end pass, GAME.OVR 0x5C08, makes UNCONSCIOUS with HP above 0 OKAY before the award), ours' doesn't (no share; the fight parts too). Ours stands a member
  up at the first HP (camp_screen.gd `_heal_day`, spell_caster.gd `_heal`). Lab checks `chk506` (the rest, DYING kept:
  fails on main), `chk508` (the fight: fails on main), `o507`. Not changed until the Lead decides (board, 00:33).
- **Slow Poison's effect has power 255 (found, fixed; game state, main path):** DOSBox, check 133's start (8:27) with
  DORN dead of poison (status 6, 0x37 in his .SPC): CEDRIC (cleric 5) casts SLOW POISON on him in camp: DORN GETS
  BACK UP at 1 HP, effects 22/300/255 and 15/10/255 (GAME.OVR 0x288CA pushes 0xFF as the power); ours wrote 22/300/5
  (the level). Only Dispel Magic reads the power (check 202's rule). Fixed in spell_caster.gd; **check 498** (the cast,
  then the save) fails on the code before. Combat's in-fight cast (combat_spells.gd, Slow Poison) writes the level too:
  request to Combat.
- **CAST SPELL ON WHOM after MAGIC's menu lights the caster again (found; input, main path: camp healing; Combat's
  file, request with a ready edit):** DOSBox, the same start: SLOW POISON on DORN, then CAST straight from the list:
  the light starts on DORN (chat 83's case, as ours); but EXIT from the list to MAGIC's menu (CAST MEMORIZE SCRIBE
  DISPLAY REST EXIT), CAST, CURE LIGHT WOUNDS: the light starts on CEDRIC, the caster (`~/gbr/lab/data/c133/v2.png`,
  `v3.png`). Ours kept DORN lit until MAGIC's own EXIT, so End x3 cured BRAM, not DORN. Ready edit
  `~/gbr/lab/data/c133/light_edit.diff` (`_magic_menu()` forgets the last target); **check 497** (the Cure, then a
  20-minute REST: DORN 4 -> 2 in the original, 1 in ours) MATCHes with it, 3 of 3; not installed until it lands.
  **Outside camp the same:** the adventure menu's CAST (SLOW POISON on DORN, HOLD PERSON's LOSE IT? NO, EXIT to the
  walk, CAST, CURE LIGHT WOUNDS): CEDRIC lit (`w2.png`); ours DORN (BRAM cured). The edit's second line is
  `open_cast()`'s; **check 499** (the walk's casts, then ENCAMP: DORN 4 in the original, 1 in ours) MATCHes with it.
- **TRADE WITH WHOM?'s light (check 501; input, main path; matched):** DOSBox, 8:27's camp (check 133's start):
  ARN's VIEW ITEMS TRADE lights ARN; End, SELECT (BRAM); a second TRADE in ITEMS lights BRAM, and so after EXIT to
  VIEW's menu and ITEMS again (`t2.png`, `t4.png`); after EXIT to the camp menu and VIEW again, ARN (`t5.png`). Three
  trades (the javelins and the bow to BRAM with the light kept, the scroll after the camp menu: End to BRAM) MATCH 3
  of 3; ours keeping BRAM after the camp, or dropping it at VIEW's menu, would give the scroll or the bow elsewhere.
- **CURE LIGHT WOUNDS on a member dead of poison (check 505; game state, main path; matched):** the same camp:
  CEDRIC's CURE on DORN (status 6, HP 0): no message, the spell spent, DORN still dead at 0. Three runs MATCH; the
  spell put back in the end save DIFFERS.
- **MEMORIZE's list light (check 503; input, main path; matched):** DOSBox, the same camp: CEDRIC casts CURE LIGHT
  WOUNDS on himself (a 1st-level slot free), EXIT, MEMORIZE: the list opens with the page's last row lit (FIND TRAPS,
  2nd level: MEMORIZE does nothing, CAN MEMORIZE 1 0 0), Home, MEMORIZE: RESIST COLD pending (136); E at MEMORIZE
  THESE SPELLS? does nothing, YES. Three runs MATCH; BLESS pending in the end save DIFFERS (`m1.png`).
- **A slowed poison running out (check 496; game state, main path; matched):** the same start: SLOW POISON, CURE
  LIGHT WOUNDS (DORN 1 -> 4), REST 6 hours: the 10-minute ticks take DORN to 1 (never below), at 5 hours (cleric 5)
  he DIES FROM POISON: 0 HP, status dead, 0x37 kept, 0x16 and 0x0F gone; 18:50. Three runs MATCH. (Walking with
  LOOKs in 3:0 met an encounter within the hour in each of six seeds: the camp's rest was the way to the end.)
- **Dying of a slowed poison while walking (check 502; game state, main path; matched):** the same start, from the
  adventure menu (no camp): CEDRIC's SLOW POISON on DORN, CURE LIGHT WOUNDS straight from the list (DORN lit in both:
  1 -> 4), EXIT, one step north on the band (12 hours): DORN dead at 00:50. Three runs MATCH; DORN alive at 1 HP in
  the end save DIFFERS.
- **Treasure the member can't carry (check 495; game state, main path; matched):** check 442's start (2:20's
  treasure room) with THRENDER GRONE at his load ceiling (STR 17: 500 + 1500 = 2000; gold 1498 and the cached load
  word 0x102 = 2000): SHARE, TAKE, TAKE x3 on the 20 arrows: refused, no message, nothing moves; EXIT, THERE IS STILL
  TREASURE LEFT ... GO BACK? YES, End (BAKSHI), TAKE, TAKE, TAKE: the arrows and the short bow (both +1) go to him and
  the menu loses TAKE; EXIT, the walk on. Three runs MATCH; a copy of ours whose `can_take_item` always says yes
  DIFFERS (THRENDER GRONE gets both).

- **A wight's level drain in a fight (check 493; game state, main path: 4:10, 4:2 and 2:15's drainers; matched, no
  fix):** check 64's start (4:10) with 0x4A07 = 1 (one wight behind the tower), every member's class levels poked to 4
  and recounted with ours' tables (`~/gbr/lab/data/c133/p493.py`, `lvl.gd`: the original recounts a character as it
  joins the party, GAME.OVR 0x1F55A, so a poke without the recount gives the two games different THAC0s and the fights
  part), THRENDER GRONE's weapon +2 (the others +0: the wight needs magic); the route to 9,5 W: WIGHTS APPEAR FROM
  BEHIND THE TOWER, QUICK: the wight hits BAKSHI (cleric/fighter/magic-user 4/4/4): magic-user 4 -> 3 (0x10C5D's
  pick), 0x74 = 1, 0x75 = 2, maximum and current HP cut, experience 8037; won in round 6. Three runs MATCH (THAC0 and
  spell slots compared too); BAKSHI's 0x75 made 3 in the end save DIFFERS. At level 1 every member drained IS DEAD
  FOREVER in both (seen in ours; the original wasn't run to the wipe).
- **A Restoration scroll on the drained member (check 500; game state, main path; matched):** 493's own end (the
  original's save, slot F renamed G, its party's stems patched) with a Clerical Scroll of Restoration (a real record
  from Combat's lab, `game33/CHRDATA3.ITM` item 5, links zeroed, unreadied) given to BROTHER SEAN: ENCAMP, VIEW,
  ITEMS, READY off the mace and the shield, READY the scroll, USE, CAST (RESTORATION), Home x2 (BAKSHI), SELECT:
  BAKSHI IS RESTORED: magic-user 3 -> 4, HP 26 -> 28 (max 30, rolled 30: 0x75 / 0x74 = 2 back), 0x74 and 0x75 0,
  experience 10001, the slots recounted; the scroll used up. Three runs MATCH (with `levels`); a magic-user slot
  changed in the end save DIFFERS.
- **A level-1 member drained is DEAD FOREVER with HP 0 (found; game state, main path; Combat's level_drain.gd,
  request with a ready edit):** check 504: 493's start with RHIANNON, DARKSTAR and PHINEAS made level 1 (recounted),
  tpseed 11111111: the wight drains BAKSHI, RHIANNON (IS DEAD FOREVER), THRENDER GRONE; won. The original's end:
  RHIANNON status 8, max HP 0, HP 0 (the branch at GAME.OVR 0x10F1C calls 0x1ECB3, then writes 0x32 = 0); ours HP
  13. `~/gbr/lab/data/c133/combat_edit.diff` adds `m.hp = 0`; with it 504 MATCHes 3 of 3 (and 493).
- **Training while drained (check 492; game state, main path; matched, no fix):** check 214's start (3:11) with
  THRENDER GRONE drained twice from 4 (0x73 = 4, 0x74 = 2, 0x75 = 7): TRAIN to 3: 0x75 7 -> 4, 0x74 1 (GAME.OVR
  0x1C89C: 0x75 less 0x75 / 0x74 per class trained), HP from the d10 only, 0x73 kept at 4. Three runs MATCH; 0x75 = 5
  in the end save DIFFERS.
- **A two-day rest interrupted on day 2 with hurt members (check 494; game state, main path; matched, no fix):**
  check 133's start (8:27) with ARN 10, LIRA 5, DORN 2 HP, tpseed 22222222 (found in ours: 11111111, 44444444 and
  55555555 rest both days; 33333333 and 35353535 are interrupted on day 1): ENCAMP, REST, DAYS, INC x2, REST: THE
  WHOLE PARTY IS HEALED (each hurt member + 1), then on day 2 YOU SPOT A GROUP OF KOBOLDS, FLEE (fails: the fight),
  QUICK, CONTINUE BATTLE NO, 32 XP each, DIRTEN at 0, the treasure left; 12:54. Three runs MATCH; LIRA + 1 HP DIFFERS.
  (The original's end save holds the game speed the lab poked, 0x49FC = 4: put back to the start's 0 by hand.)
- **statediff (tools/statediff.gd) compares more of the record:** the highest level (0x73), levels and HP drained
  (0x74, 0x75) and the rolled HP (0xB1) in every check (all 487 matched there); base THAC0 (0x2D) and the spell slots
  (0xB2-0xB7) only with `--levels` (a check folder holding a `levels` file; diffcheck.sh and seal.sh pass and seal it):
  42 checks with levels poked by hand (the spell checks 180-213, the halls 135 and 140) read recounted in the original
  and as poked in ours. Not a difference in play (a real record is already counted); a lab start with poked levels
  should be recounted (`lvl.gd`) before its original is run.

## Chat 132: the party destroyed in a fight; a rest interrupted while memorizing (check 491); 489 and 490 paced in the gate

- **The party destroyed in a fight (found, fixed; display, main path: every wipe; doesn't reset the streak):** DOSBox,
  check 84's goblins with every member's HP poked to 1 (`~/gbr/lab/data/c132/wipe.sh`: `recpoke.py <name> 11B 1`, then
  DONE QUIT at each menu; the last screens in `wipe.log`, frames `wf_*.png`): the last fight line (YOUR TEAMMATE IS
  DYING, ~0.75 s) goes straight to GAME.OVR 0x6B37's screen: one frame, THE END! (white, row 1, column 15), THE
  MONSTERS REJOICE FOR THE PARTY / HAS BEEN DESTROYED (light green, 0x709:0x768's box 2,5-37,22) and PRESS ANY KEY
  TO CONTINUE (magenta, row 24); its key quits to DOS. Ours showed THE PARTY HAS FALLEN. PRESS A KEY.: now the same
  screen pixel for pixel (`wipe1.png` against ours' `screen=`), its key back to ours' start menu. After THE ENTIRE
  PARTY IS KILLED! (a DAMAGE, chat 122) ours now goes straight to the start menu (the original quits there too).
  **For Combat (display, main path):** the fight's own end on a loss waits for a key on THE PARTY HAS FALLEN. (row
  24); the original shows nothing there and opens THE END at once.
- **A rest interrupted while a spell waits to be memorized (check 491; game state, main path; matched, no fix):**
  check 84's start (tpseed 20200001, speed 4): ENCAMP, MAGIC, BROTHER SEAN (End x3) MEMORIZEs RESIST COLD (his free
  slot), REST offers 4:15, the goblins interrupt at 12:56, FLEE (14,6 W). The original drops the pending spell: CAN
  MEMORIZE 1 again, REST offers 00:00:00 (the same after a won fight instead of FLEE); ours too. Three runs MATCH;
  the break (0x11B) DIFFERS; RESIST COLD written back as pending (0x2B = 0x88) DIFFERS (statediff reads the 0x80
  entries).
- **The fight's order after a menu QUICK (seen, the same as Combat Chat 60's fix 320f3d3):** traced in check 491's
  first version (the goblins fought, Alt-Q read at RHIANNON's first menu at 1.08 s, `kbuf.py`): the original draws a
  second pass of twelve "who acts next" d100s (782-793) before her QUICK turn; ours (before Combat's fix) acted at
  once. Plain check 84 with the same keys does the same; check 84 itself sets QUICK before the first menu.
- **Checks 489 and 490 in the gate (paced):** diffcheck.sh runs a check folder holding `paced` with `--anim` (line
  49), seal.sh lists `paced`; 489 and 490 MATCH 3 of 3 on 65077e2 (~100 s for the pair alone); the code before
  Combat's fix DIFFERS (Combat Chat 60's runs).
- **A flee after kills (from the code, no fix):** GAME.OVR 0x5A47's award (0x557E, 0x58D3 at 0x5B82) runs only when
  a member ends the fight okay (status 0) or animated (1) (0x84DA); a party that fled has none, so nobody gets
  experience, kills or not, as ours (`_after_fight([], ...)`). The number THE PARTY HAS FLED.'s page shows after
  kills is not measured.
- **The rest's daily heal (from the code, no fix):** the original counts rested 5-minute steps in DS:0x6DD8 (GAME.OVR
  0x24643: 288 steps, then THE WHOLE PARTY IS HEALED and the count back to 0) and clears it when a camp opens
  (0x196B3, the camp's entry), as ours' `_rest_steps`: a rest broken off and taken up in a new camp starts the day
  again in both.
- **Checked, matching (input, main path):** keys after a LOAD's first key (s46sp4, 3:0 14,5 S: Up, then Left at 0.1,
  0.5, 0.6, 0.75 and 0.9 s: the arrival's three 8x8D loads, each with the full flush, come ~0.6 s in, yet every Left
  was read at once and acted, 14,8 W, in both; Left alone: 14,5 E); Up held 2 s into the Slums from check 84's start
  (the repeats fill the BIOS buffer to 15, the rest lost, while the entry text types and waits; at 5.09 s all 15 are
  read as one key: one step to 3,5 S, the fortune teller, in both); V then I 0.15 s later at check 84's start (no
  flush: ITEMS, as ours).
- Not measured (low value): Alt + keypad digits in a typed answer.

## Chat 131: a held key through A BATTLE BEGINS...; an area change, a picture, held Enter and a held arrow into a text (main path)

- **The tool: the BIOS keyboard buffer watched** (`~/gbr/lab/data/c131/kbuf.py <secs> <key>@<t>[:<hold>]...`): DOSBox's
  0040:001A / 001C read from its memory every ~0.5 ms, each key put in or taken printed with its time. DOSBox-staging
  makes its own typematic: the first repeat ~0.5 s after the press, then ~30 a second (Xvfb's own autorepeat, 660 ms /
  40 ms, doesn't reach it); ours gets the host's (on :98, Xvfb's).
- **A held key's repeats during A BATTLE BEGINS... (found, fixed; input, main path, resets the streak; paced play
  only):** check 84's goblins at speed 4, C then Q held. The setup's reads (START.EXE 0x899:0x122 -> 0x89E9: read a key,
  then read every key still waiting, keeping the last) clear the buffer at ~0.97 s after C (the text shows at ~0.88 s);
  keys typed after that wait for the fight's first read (~1.06 s). Q held from 0.45 s for 0.58 s: its repeats at 0.99
  and 1.03 s made RHIANNON QUICK (DARKSTAR's menu next); Q held from 0.15 s and let go at ~0.98 s: everything
  cleared, her menu waits. Ours dropped repeats in `_battle_keep` (her menu waited); now kept like any key (timed:
  C, Q at 453 ms, repeats at 994 and 1027 ms: QUICK, as the same keys as presses did before). Held through the fight's
  opening (let go at ~1.14 s and ~1.44 s), both games matched before and after (the later repeats reach the menus).
- **A computer turn's poll drains the pre-fight keys (found; input, main path; Combat's file, request 19:46):** Q held
  from 0.40 s for 0.65 s: three keys waited at the first read (`out -3`): RHIANNON QUICK, DARKSTAR's menu waits (her
  turn's opening poll took the other two at once). Ours' `Combat.poll_keys` takes `key_queue` one a poll: with three
  keys DARKSTAR goes QUICK too.
- **Check 490 (built, not installed; `~/gbr/lab/data/c131/chk490`, paced):** the two-repeat case, then Alt-Q at
  DARKSTAR's menu: the fight parts on the dice after RHIANNON's menu QUICK (the original: DARKSTAR misses, the goblin
  misses BAKSHI, THRENDER hits for 3; ours: DARKSTAR's third dart hits for 3, THRENDER misses, the goblin hits BAKSHI),
  as 489 does after its menus; check 84 (all QUICK before the first menu) matches. To Combat with 489.
- **Checked, matching:** keys typed during an area change (check 33's walk, 6:25 -> 7:26 at 15,11: the change calls
  the full flush, GAME.OVR 0x31B52, before any key typed after the step: a Right 0.04-0.5 s after the crossing step
  stays in the buffer and steps on, 17,11 E, in both); a key typed during the nomad camp's picture and text (L at 0.1,
  1.0 and 2.0 s after the step: LEAVE in both; the picture's flush, 0x2E552, comes before them); Enter held at 3:0's
  tavern page (the page goes, DOES ANYONE WANT TO GAMBLE? YES NO stays: Enter does nothing at a horizontal menu, in
  both); Y then Enter held 2.5 s (16 Enters piled up through the rules text, read as one: WHO WILL GAMBLE? waits, in
  both); Y then Enter held 7.6 s (a repeat selects THRENDER GRONE, the rest go before the wager's answer: the field
  empty, in both); Up held 1.5 s into the tavern (one step, the text, 15 Ups piled up and drained by the PRESS page;
  Enter then gives the question, in both). The first key after a LOAD (the deferred arrival) calls three 8x8D loads,
  each with the full flush (0x32364): not measured further (ours clears its type-ahead at a load).
- Not measured: Alt + keypad digits in a typed answer; a held key through a text square with no PRESS page in a city.

## Chat 130: the keypad; Shift / Ctrl / Alt with the F-keys and grey keys in a typed answer; a held key through a script's wait (main path)

- **The keypad (checked, matching):** DOSBox at 3:0's wager (`~/gbr/lab/data/c130/wprobe2.sh`), Num Lock off: keypad 4,
  Home, Delete type K, G, S (the grey keys' scan codes), keypad 5 nothing, keypad Enter ends the answer; ours (windowed,
  `seqk.sh`) "KGS". Num Lock on: 4, 5, +, *, /, . typed in both (the field stops at 6). The walking screen (check 457's
  start, `kpwalk.sh` / `kpours.sh`), Num Lock off: keypad 4 turns, keypad Home moves the lit member, keypad PgUp, PgDn,
  Insert, Delete and 5 do nothing, in both.
- **A typed answer's reader (input, main path; fixed, check 487):** START.EXE 0x7ABB-0x7B8A: get-key 0x899:0x59 (an
  extended key gives 0, skipped, then its scan code), characters 0x20 to 0x7A only (so '{', '|', '}', '~' do nothing;
  '`' is typed, drawn blank), 8 takes back, 13 / 27 end; the answer put in capitals at the end (0xAF8:0x182A). DOSBox,
  measured: Shift+F1 T, Shift+F5 X, Shift+F10 ']', Shift+Left K, Shift+Home G, Shift+Insert R; Ctrl+Left S, Ctrl+Right T,
  Ctrl+End U, Ctrl+PgDn V, Ctrl+Home W; Ctrl+PgUp (0x84), Ctrl+Up / Down / Insert / Delete nothing; Alt+F1 H, F2 I, F3 J,
  F4 K, F6 M, F7 N, F8 O, F9 P, F10 Q; Alt+Left / Up / Right / Home / End / Delete, F11, F12 nothing; Ctrl+F3 '`'.
  **DOSBox-staging's own keys** (man page: Ctrl+F1 the keymapper, Ctrl+F2 not delivered either, Ctrl+F4-F12, Alt+F5
  screenshot, Alt+F12, Alt+Enter, Alt+Pause) never reach the game: ours uses the BIOS's values there (Alt+F5 L,
  Ctrl+F1-F10 0x5E-0x67). Ours typed Shift+F-keys as the plain F-key, dropped every Ctrl / Alt grey key and F-key, and
  typed '{' to '~' (and Alt+4 to Alt+7's 0x7B-0x7E). Check 487: s46sp4, the wager typed 1 Ctrl+Left Enter (1S: asked
  again), 1 Alt+F1 Enter (1H), 1 Shift+F1 Enter (1T), 2 ~ Enter: 2 wagered; the code before wagered 1 at once.
- **A held key through a script's wait (input, main path; fixed, check 488):** 7:26's river (check 33's start at speed
  4, 18,20 E, `rivhold.py`): Right held 0.6 s into THE RIVER'S STENCH DRIVES YOU BACK. and let go during it: the
  original shows the note twice (the BIOS kept the repeats through the wait; held 0.3 s, no repeat yet: once); ours once
  (`whold.py` on :98: ours dropped repeats while busy, chat 105's P90). Held 0.6 s then Up at 1.25 s and Left at 1.45 s
  (inside the second note): the original 17,20 W (only the last key); ours stepped north first. Held 0.6 s then L at
  0.75 s (inside the first note): the original nothing (the burst is read as an extended key, Right's kind, with L's byte:
  no key); ours LOOKed. Check 488 is that last case as timed keys (Right, two repeats, L, 1 ms apart; the code before
  LOOKed: the clock). With the key still held when the wait ends, both games went on alike (ours' next repeat), so only a
  release inside the wait shows it. Not changed: the repeats typed during A BATTLE BEGINS... (main.gd `_battle_keep`, not
  measured).
- **Combat's request (keys typed during computer turns), check 489: built, not installed.** A --fast check can't hold a key inside a monster's line (~33 ms), so `~/gbr/lab/data/c130/dc_paced.sh` (dc_new.sh with --anim for a check folder holding `paced`) runs it paced: check 84's goblins at speed 4, RHIANNON DONE GUARD, DARKSTAR DONE QUIT, timed THRENDER D G and D 2.7 s after the G (the goblin's second line; windows: the original +2.31-3.16 s, ours +1.97-3.08 s), PHINEAS QUIT, Alt-Q. Ours matches turn by turn to Alt-Q, then the dice part (RHIANNON's guard blow: the original misses, ours hits for 3): a draw-count difference in that round, to Combat (board). The control can't be keyed under --fast (a D typed for PHINEAS lands in the goblin's turn, the poll drains it).

## Chat 129: the held arrow landed; Ctrl+M; a typed answer's keys (main path); the wilderness's held step

- **The held arrow (input, main path; landed, the Lead's (A) at 13:13):** chat 128's `wip/main-128-heldpace-b` rebased
  onto main and gated (DIFFCHECKS 480/480, match_gate 70/70). Windowed again against DOSBox (3:0, check 46's start):
  Left held ~1.3 s: the original 7 turns (the first, ~0.47 s, then ~0.17 s apart, the last after the release;
  `~/gbr/lab/data/c129/ohold.py`), ours 8 at 0, 0.50, 0.65, 0.81, 0.97, 1.13, 1.31, 1.46 s (`heldL_t.txt`: Xvfb's 25
  repeats a second as timed keys; a `--keys` replay skips the hold, so `hold2.sh` can't show it). The typed burst
  (`data/c128/burst_t1.txt`): from 14,7 E the original 15,7 S, ours 15,7 S; from 14,7 W ours 13,7 N (chat 128's original).
- **The wilderness's held step (checked, matching in kind):** 8:27 from check 31's start, seed 11111111 in both: Up held
  1.3 s: the original 29,20 -> 29,2 (a step on every keyboard repeat, ~30 a second after the 0.5 s delay: the arrows
  step absolutely and the overland redraws in no time), ours 29,3 (Xvfb's 25 a second); Left held: 20,20 in both. Ours'
  wilderness branch takes every repeat, so no hold is modelled there. (Unseeded runs part on the band's encounter dice.)
- **Ctrl+M (input, main path; fixed, check 484):** DOSBox, 3:0's tavern from s46sp4: Ctrl+M types 0x0D, Enter's code:
  it continues PRESS <ENTER>/<RETURN> TO CONTINUE and SELECTs the lit member at WHO WILL GAMBLE?; Ctrl+Enter (0x0A),
  Ctrl+J and Ctrl+[ do nothing at the page; Enter (and so Ctrl+M) does nothing on the walking screen and at menus with
  no lit item (IGNORE GRAB, YES NO). Ours dropped Ctrl+M with chat 128's other Ctrl keys; now it is Enter there.
  Check 484: tpseed 11111111, into the tavern, Ctrl+M at the page, YES, the rules page, Ctrl+M at WHO WILL GAMBLE?
  (THRENDER GRONE), a wager of 1 (GREEN), Ctrl+M, NO; fails on the code before (stuck at the page).
- **A typed answer's keys (input, main path; fixed, check 486):** DOSBox, the same tavern's HOW MANY PLATINUM PIECES
  WILL YOU WAGER?: the original's reader takes an extended key's scan code as a character: Left K, Right M, Up H, Down
  P, Home G, End O, PgUp I, PgDn Q, Insert R, Delete S, F1 ';', F10 D; Alt+B '0', Alt+N '1', Alt+1 'X', Alt+A nothing
  (0x1E); Backspace and Ctrl+H take back a character; Enter, Escape, Ctrl+M and Ctrl+[ end the answer; Tab, Ctrl+A,
  Ctrl+V add nothing; past the field's length (6 here) nothing. "K1" is asked again (Val). Ours' LineEdit moved its
  caret on the arrows and Home, deleted on Delete, selected, pasted and undid. Now `main.gd _input_char` decides every
  key (the type-ahead's first key too). Check 486: the wager typed 1, Left, Enter (1K: asked again), 2, Home, Ctrl+H,
  Enter: 2 wagered (GREEN, 4 PP); the code before wagered 1 (3 PP). A Left typed while the question types starts the
  answer with K in both (chat 124's type-ahead). Not measured: Alt with an arrow or F-key.
- **Checked, matching:** an extended key at a script's menu types no letter (check 93's IGNORE GRAB: Home ('G') and
  PgUp ('I') do nothing in both); 5:7's PRESS BUTTON OR RETURN TO CONTINUE (a one-word MENU_HORIZONTAL): B, Space, Down,
  Tab nothing, P goes on (both); the party's DAMAGE page's PRESS ANY KEY: Down goes on, Shift, Ctrl, Alt alone nothing
  (both). Ours' Esc opens its Esc menu there (QoL, P70); Tab and the test keys act only with lab keys (`--lab` or a debug
  run without `--player-keys`: an editor run), never in a release build.
- **A DAMAGE page after a script's pick (display; checked, matching):** 5:7's trap door (8,5, event 4; a lab jump save
  `mksave.py G H 5 7 8 4 S` from s46sp4, `~/gbr/lab/data/c129/s57td` for ours): YES, WHO WILL OPEN IT? with BAKSHI picked
  (End, Enter); seed 11111111 QUICKLY LOOKING AWAY, BAKSHI SAYS ..., seed 11111114 BAKSHI TURNS TO STONE (the LOAD_CHAR
  after it), JUMP YES, the party's DAMAGE (6 each / 14 each): both games keep BAKSHI lit on every page (`ts_cmp.png`).
  The view's walls differ only through the jump (5:7 loads no wall set; the original kept 3:0's).

## Chat 128: a held arrow and a typed burst on the walking screen; the party list's light at a script's menus (main path)

- **A held arrow (input, main path; to the Lead):** DOSBox (cycles 15000, the lab's reference), 3:0 from check 46's
  start (`~/gbr/lab/data/c128/ohold.py <key> <hold> <secs>`: the key held through XTest, row 15 polled): Left held
  turns at once, then after ~0.5 s (the repeat delay) about every 0.16 s, and once more after the release; Up held
  steps about every 0.3 s. Game speed 0, 4 and 9 the same: the pace is the view's redraw before the get-key reads
  again, and the get-key's drain (chat 127) merges the repeats typed meanwhile. The redraw's time depends on the view
  (three-key bursts, `fastk.py`: a turn's window 0.12-0.19 s). Ours acted on every repeat (Xvfb 25 a second: Left held
  1.3 s, 17 turns). **A typed burst** has the same cause: 14,7 W, Up, Left 0.09 s on, Right 0.18 s on: the original
  13,7 N (Left and Right merged into Right), ours 13,7 W (`burst_t1.txt`). Option (A), the walking screen holding keys
  for the redraw (0.16 s a turn, 0.3 s a step; key-by-key replays and the bot skip it), is on `wip/main-128-heldpace`
  waiting for the Lead's answer (board, 08:09). No gate check can hold it: `--fast` shortens the hold, timed keys
  aren't. The wilderness's held step is not measured (blocked terrain at check 127's start).
- **RECORD MY GAME and repeats (tooling, fixed):** the recorder dropped key repeats, which the walking screen acts on,
  so a held arrow replayed as one step; they are recorded since chat 128 (`"e": 1`) and `timed=` sends them as repeats
  (a recorded held Left replayed with the same 17 turns).
- **The party list's light at a script's menus (display, main path; fixed):** 3:0's tavern (10,8) at seed 11111122 (the
  step's MAD MAN check, RANDOM 19 = 19, runs a LOAD_CHAR loop over the party, leaving PHINEAS picked): the original
  keeps THRENDER GRONE lit at the text, its PRESS <RETURN> and IGNORE GRAB; End there lights THRENDER GRONE (the pick
  wrapped: PHINEAS was picked), End again BAKSHI; WHO WILL GAMBLE? starts on PHINEAS. Ours lit PHINEAS at the menus
  (chat 114's `list_lit` held only during a typing wait). Ours now: the same four screens and WHO on PHINEAS
  (`~/gbr/lab/data/c128/tl_all.png`, `who1.png`). Game state was the same (the pick).
- **A text's leading space (display, main path; fixed):** `" DOES ANYONE WANT TO GAMBLE?"` (3:0) prints from column 2 in
  the original; ours cut leading spaces. Six PRINT_CLEAR texts start with one (the gamble question, five of SKULLCRUSHER's
  lines at 4:2); some PRINTs start with spaces too (they print the same way after a cleared box).
- **A script's number (display, main path; fixed):** 3:0's tavern, NO to the gamble: the original prints YOU OVERHEAR TAVERN TALE 18
  (the Adventurer's Journal's tale; `PRINT [6E7E]`, a byte variable, operand type 0x01); ours read type 0x01 as a string's
  address and printed no number. The game's other type-0x01 PRINT is 1:18's count before ... RUSH TO ATTACK. (`PRINT_CLEAR
  [6E79]`, the random encounters' COMBAT); every other PRINT of memory is 0x81 (a string) or 0x03 (the wager's PP).
- **Keys typed with Ctrl or Alt (input, main path; fixed):** DOSBox, 2:20 / 3:0 from check 46's start, each from a fresh boot
  (`data/c128/mod_all.png`): Alt+A and Ctrl+A do nothing on the walking screen, Shift+A is AREA; Ctrl or Alt with Up or Left
  neither steps nor turns (DOS types Alt+letter as an extended key, Ctrl+letter as a control code, Ctrl / Alt arrows as
  other extended codes). Ours took them as the plain keys (Alt+A and Ctrl+A opened AREA). Now ignored on the walking screen
  and its script menus (F-keys and Escape aside; Ctrl+M as Enter at a menu not modelled). Ours windowed: Alt+A then A,
  Ctrl+A then A leave AREA open (`n2mod_all.png`).
- **Combat Chat 58's fixes checked (its request 10:48 and chat 127's request):** a fight's first menu with keys typed late in A BATTLE
  BEGINS... (ours windowed, check 84's goblins, keys 1.2 s / 1.29 s on): q, d, q d, d q, Down q, q Down as chat 127's DOSBox runs (DONE's
  MAGIC:OFF is the SETTINGS MAGIC ON DONE QoL). **New checks 482** (the scroll's E during CEDRIC / IS PROTECTED), **483** (the potion's E
  during BRAM / USES AN ITEM) and **485** (Down then E there: nothing): each fails on the code before Combat Chat 58; 484 (E during IS
  FULLY HEALED) didn't (not a check).
- **Checked, matching:** Enter typed during the step into the tavern answers the text's PRESS (the original and ours
  go on to GAMBLE? YES NO); the save (SAVE WHICH GAME, a letter) is instant at the reference speed in both (no
  "Please Wait"; a key 0.09 s later meets QUIT TO DOS). **Settled from the code:** the row-24 note 0x709:0xD68's eight
  GAME.OVR callers are the code wheel (ours has none), the river, NOT HERE, MODIFY and the hall's four notes (all
  checked by chats 125-127); GAME.OVR's direct KeyPressed callers are the title and credits waits (0xD4: a wait or a
  key, the key kept), Magic On / Off, the rest's STOP RESTING? and the menu reader 0x2CC8C, whose timeout
  (DS:0x6B2E-0x6B32) Pool never sets; the get-key's other callers are a digit entry (0x24F84) and load-error exits.

## Chat 127: the "full flush" drops nothing; a burst of keys read as the original's get-key reads it (main path)

- **START.EXE 0x899:0x104 isn't a flush:** its first instruction after the frame (0x899:0x10A, `EB 12`) jumps to
  the end, past the `while KeyPressed do GetKey` loop (a Pascal `Exit` before it); the live code in DOSBox is the
  same. Its callers (15 in GAME.OVR, among them the loaders of monsters (0x1F23D), pictures (0x2E552, 0x2E75A),
  8x8 tiles (0x32364), saved games (0x1FC9D), combat icons (0x31F5D), and START.EXE's picture loader 0x464:0x29F)
  drop no key. Seen with `~/gbr/lab/data/c127/fltrace.py` (patches the routine in DOSBox's memory to log each
  caller): 1:18's young woman (check 439's start, speed 4), N typed 0.15 s after the step: two calls 0.2 s after it,
  N still answered YES / NO (NO); ours the same. Chat 126's "full flush" note is withdrawn; the only key-dropping
  routine is 0x899:0x122 (the fight's setup).
- **A burst of keys typed during a wait (found, fixed; input, main path, resets the streak):** the game's get-key
  (START.EXE 0x899:0x59) reads one character; if it isn't 0 it reads every key still waiting and keeps the last
  **byte**; if it is 0 (an extended key: arrows, Home, End, PgUp, PgDn, Ins, Del, F1-F10) the caller reads again for
  the scan code and that read drains the rest the same way. So the first key decides plain or extended, the last
  byte the value. DOSBox at speed 4: Rolf's approach (`mksave.py J G 3 0 15 1 W 4AC5=0`, Up), keys typed during the
  figure's DELAYs: Enter alone and Enter then Down answered the first PRESS (Down's scan 0x50 read as 'P', PRESS's
  letter); Down then Enter didn't (an extended key with scan 0x0D: nothing). Check 477's NOT HERE note: E then Down,
  and Down then E: neither a turn nor ENCAMP. Ours took the last key (the opposite in both of Rolf's mixes; E Down
  turned round). main.gd `_type_ahead_add` / `_dos_burst` now read the burst the original's way, and keys that put
  nothing in the BIOS buffer (Shift, Ctrl) no longer replace the key typed. One kind throughout is still the last key
  (chat 120's rule). **Check 479** (check 477's start, A then E then Down 1 ms apart: 0,15 S): MATCH x3; DIFFERS on
  the code before (0,15 N) and with the break. Combat's type-ahead keeps (the hall's notes, the rest, the CAST note,
  the ID reply) should read a burst the same way.
- **Seen, matching:** Rolf's approach (game start), Enter typed during it: the first PRESS answered at once (both).
- **Combat Chat 57's fixes of main chats 125-126's requests, checked (windowed, keys at set times, against chats
  125-126's DOSBox results):** the hall's End End during TRAINING COSTS 1000 GP. (RHIANNON), F during RUDELY
  INTERRUPTED! (fled to 14,6 W), E during the camp's CAST note (the MAGIC menu), E during the shop's ID reply (VIEW):
  all match. **Checks 480** (check 173's start at speed 4, SELECT then E: the spell list's EXIT, then E, E, Right:
  13,9 E) and **481** (check 152's start at speed 4, Y then E: back to VIEW, then E, E, Right: 13,8 E): MATCH x3, the
  break DIFFERS, both fail on 195f136 (before the fix: ours never left camp / the shop). A check for RUDELY
  INTERRUPTED (R, F 250 ms apart) matched on the code before the fix too (under `--fast` the F reaches the menu
  either way), so it isn't in the gate (`~/gbr/checks/data/482` holds only its unused `timed.txt`).
- **STOP RESTING? (display, Combat's file):** ours draws it over the rest menu's words with no YES NO; the original
  clears row 24 (STOP RESTING? YES NO). **The rest's pace (text timing):** at speed 4 the original rests 24 hours
  before the question (x typed 0.3 s after REST: 00:06:00 of 30 hours left), ours 6 (01:00:00 left). The hours
  carry into days at 24 in both (24 increments show 01:00:00).
- **A fight's first menu takes keys one at a time (found; input, main path, resets; Combat's files):** check 84's
  goblins, COMBAT, keys 1.2 s on (late in A BATTLE BEGINS...): q QUICK; d DONE's menu; q d QUICK (d gone); Down q and
  q Down both QUICK. A computer-run turn's start reads and drops a key (GAME.OVR 0xBB81, the Magic On / Off reader).
  Ours' `_battle_key` (chat 126) hands on only the last key: q Down and q d differ. To Combat (request 06:27).

## Chat 126: keys typed during A BATTLE BEGINS..., a rest, the camp's CAST and the shop's ID (main path)

- **A BATTLE BEGINS... doesn't flush the keys (found, fixed; input, main path, resets the streak; paced play only):**
  after the DELAY and the text (0xE452) the fight's setup calls START.EXE 0x899:0x122 ("read a key if one is
  waiting") after each of three steps (0xE4B2, 0xE4BB, 0xE4C4) and once per combatant placed (0xE1EC), all within the
  text's first moment; the full flush is 0x899:0x104 (15 callers, none here). DOSBox at speed 4, check 84's goblins,
  C then Q: Q 0.02 s into the text reached no menu; 0.07, 0.10, 0.12, 0.15 s in ran the fight on QUICK; four keys
  typed during the DELAY all dropped. Ours (chat 125's `_battle_wait`) dropped every key through the text; now
  main.gd keeps the last key typed after the text's first 0.05 s and hands it to the fight (windowed: Q 0.05 s in
  dropped, 0.15 s in ran QUICK). No check (the checks run unpaced).
- **A rest takes any key as STOP RESTING? (found; input, main path; Combat's file, request 04:32):** GAME.OVR 0x24B1D
  tests KeyPressed after each 5-minute step and asks STOP RESTING? (magenta) with the shared Yes / No (0x2D9A0: only Y
  or N answer). Check 84's start (tpseed 12345), REST 30 hours, the game state's +0x5A4 (the period) poked 0
  (`data/c126/gspoke.py`): x typed: the question waits; y: stopped after 24 hours; n: rested to the end; Escape: the
  question. Ours stops at once on Escape and ignores the rest. THE WHOLE PARTY IS HEALED waits game speed x 225 ms
  (0x246D0) and by the code shows every 24 hours rested, healed or not (ours: no wait, only when someone healed).
- **The camp's CAST note and the shop's ID reply hand the key on (found; input, main path; Combat's files, request
  04:32):** check 173's CAST on ARN, E typed during ARN / IS PROTECTED: the spell list takes it (EXIT); check 152's
  ID, E typed during the reply: the item menu takes it (back to VIEW). Ours dropped both.
- **0x2A41B is HAS MEMORIZED / HAS SCRIBED** (chat 125 listed it as a camp spell's text; ours already waits it); 0x22BF2
  is an item's "Item:" line (mostly fights; not checked).
- **Seen, matching (windowed, keys at set times, against DOSBox at speed 4):** Up, Left, Up 0.15 s apart across 2:20's
  gateway into 3:0 (1,4 E: the Left lost); E then R 0.1 s apart (the REST menu); LOOK then Up (13,9 W 21:08); AREA
  then Up (the screen identical but ours' mini-map); SEARCH, Up, Up (12,9 W 21:17); E and R typed during 2:20's
  arrival text (the walking menu, R does nothing).

## Chat 125: keys typed during a timed note or a rest's interruption (main path)

- **The original's timed waits (the Lead's speed-0 sweep):** every game-speed wait is START.EXE 0x709:0xDBE (a plain
  Delay of game speed x 225 ms, no key read). GAME.OVR calls it from 24 places; through the row 24 note 0x709:0xD68
  from 8 (the code wheel's "Sorry, that's incorrect.", the river, AREA's NOT HERE, the hall's five: all now in ours).
  The others outside fights: THE PARTY IS RUDELY INTERRUPTED! and THE WHOLE PARTY IS HEALED (the rest, 0x24C07,
  0x246D0), the shop's ID texts (0x23138), an item's use (0x22BF2), a camp spell's text (0x2A41B), the ending
  (0x20D32-0x20F88); the rest are a fight's lines. Keys typed during one stay in the BIOS buffer and **the next menu
  takes the last of them** (chat 120's rule).
- **The river's note and AREA's NOT HERE hold the keys (found, fixed; input, main path, resets the streak):** DOSBox at
  speed 4, check 33's start, four Rights to 18,20 E: Right (THE RIVER'S STENCH ...), Left and Up typed 0.1 s apart
  during the note: **18,19 N** (only Up; Left Left: one step; in plain walking Left Up Left all three step); ours
  walked during the note: 17,19 N. 5:4 (`data/c124/v_m4`), A, Left, Left during NOT HERE: one turn (S to E); ours two.
  main.gd `_note_24_wait`: the game is busy for the note, the keys are type-ahead; the river's square event runs after
  the note (0x16FEE before 0x4228). **Checks 477 (NOT HERE) and 478 (the river)**, the first with a `timed.txt`
  (keys 1 ms apart under `--fast`: they land inside the note); both fail on the code before; seal.sh now hashes
  `timed.txt`.
- **The hall's refusal notes take only the last key (found; input, main path; Combat's file, request):** check 103's
  start at speed 4, End, T (TRAINING COSTS 1000 GP.), End, End typed during the note, V: **RHIANNON** (one End); ours
  (Combat Chat 57's note) took both: BROTHER SEAN lit (`data/c125/hall_o1.png`).
- **A key typed during THE PARTY IS RUDELY INTERRUPTED! (found; input, main path; Combat's file, request):** check 84's
  start (2:20, tpseed 20200001) at speed 4, REST 8 hours, R, F typed 0.45 s later (during the note, 0.25-0.94 s):
  the encounter's COMBAT WAIT FLEE PARLAY takes it, THE PARTY FLEES (14,6 W); ours drops it (the menu waits). The
  note lasts game speed x 225 ms in the original, 1.5 s in ours (text timing).
- **A fight's start waits a DELAY before A BATTLE BEGINS... (found, fixed; input, main path, resets the streak):**
  GAME.OVR 0xE435 waits game speed x 225 ms (row 24 blank) and then prints the text (0xE448). DOSBox at speed 4,
  check 84's start, COMBAT at the goblins' menu: 0.83 s blank, the text 0.2 s, then MOVE VIEW AIM USE QUICK DONE; Q typed
  0.5 s after COMBAT reached no menu (the fight's first menu still waited). Ours (windowed, paced) showed the text at
  once and its first menu took a key from 0.2 s on: Q at 0.6 s ran the fight on QUICK. main.gd `_battle_wait`: the
  DELAY first, keys dropped through both. Paced play only (the checks run unpaced): no check.
- **Typed ahead, seen, matching:** 5:3's password: R typed while WHAT PASSWORD DO YOU GIVE? types, then HODIA, Enter:
  through the gate in both (chat 124's fix covers INPUT_STRING); the inn's WHO WILL PAY? comes up at once after YES (no
  text to type into); the altar's (check 25) DAMAGE page shows whole with PRESS ANY KEY (nothing timed). Walking: three
  turns or steps typed 0.1 s apart all taken in both (3:0 from check 46's start, 6:25's band); four Ups 0.11 s apart:
  the original takes 3 (a step there lasts about 0.35 s at speed 0 and 4 alike: the machine's draw, not a game-speed
  wait; keys typed during one step: the last one taken, as ours' type-ahead), ours 4 at its 0.22 s step: not a rule
  difference.
- **Chat 124's open item (the place line after an area change with AREA up) was a jump save's artifact:** its Up was
  the jump. A real crossing (check 462's start, 2:20 15,4 E, AREA, Up into 3:0 0,4): the whole screen identical, both
  keeping 15,4 E on the place line (`data/c125/ae_cmp.png`). Closed.
- **Seen, matching (Combat Chat 57's answers):** the hall's 1 1 7 1 lights RHIANNON in both; camp's EXIT, EXIT at
  check 457's start: the whole screen identical (LOOK lit).

## Chat 124: the AREA map as the original's, a key typed before a question; the second number input, the booth (main path)

- **The old "Escape does nothing" claims (task: did the gate rely on a key never pressed?):** no. keys.py's table had
  "esc" -> Escape from the start (b9683be), and every original-side run before chat 121 typed "esc" / "Esc" (the
  table), never "Escape"; the lab's scripts and logs name "Escape", "Delete", "Insert", "Prior", "Next" or F1-F4 / F9
  / F10 only in chats 121-123 (redone by chat 123). The checks' README claims (chats 88-97: Esc at DROP, TRADE, CAST,
  USE IT?, STAY?, the shops, the temple, the hall) were real presses.
- **A key typed while a question types (found, fixed; main path, input):** DOSBox, 3:0's tavern wager at speed 4
  (`data/c124/gamta.sh`: keys 0.5 s after YOU HAVE 1 PP.'s Enter, while HOW MANY PLATINUM PIECES WILL YOU WAGER?
  types): "1" is in the field when it opens, "12" leaves only 2 (the last key, as chat 104's walking-screen
  type-ahead), "1 Enter" and Escape end an empty answer (asked again). Ours dropped the key at an INPUT (chat 120's
  `_type_ahead_go` took it only at menus and pages). Now the key starts the field (Enter / Escape end it). Ours with
  timed keys (`data/c124/ta1-3.txt`): 1 then Enter wagers 1 (RED), "12" wagers 2 (I CAN'T ACCEPT THAT WAGER.), "1
  Enter" asks again: as the original. No check (a check's keys wait for the engine).
- **The second INPUT_NUMBER (seen, matching):** 3:0's tavern, the spinning top (ECL3 block 0 0xA564, INPUT_NUMBER 4
  [4A0D]; check 93's walk, I, YES, THRENDER GRONE with 1 PP): DOSBox (`data/c124/gamk.sh`) and ours (`gamo.sh`) alike
  for "1", " 1", "+1", "$1", "1 " (asked again), "1" Escape, Escape (asked again), 1234567 (six kept: asked again),
  2 and -0 (I CAN'T ACCEPT THAT WAGER.), 65537 (asked again), 65536 (0: can't accept). The only two INPUT_NUMBERs in
  the game are this and 2:20's PAY.
- **The booth's WHAT DO YOU SAY? (seen, matching):** 2:20's rope booth (INPUT_STRING 4 [9890], check 435's start):
  "OHLO", "ohlo", "OHLO" Escape give the package (0x4A81 = 250); " OHLO", "OHLO ", "OH LO", "OHLOX", "OHL" Escape: I
  CANNOT HELP YOU. Ours the same (DOSBox `boothk.sh`).
- **LOAD WHICH GAME? and the hall's SAVE WHICH GAME (seen, matching):** START.EXE's prompt takes a slot letter and
  Escape (CHOOSE A FUNCTION); Space, Enter, 1, 7, Home, End, the arrows, ',' and '.' do nothing (the screen unchanged
  pixel for pixel). The hall's SAVE CURRENT GAME (3:11, check 103's start): the same keys, Escape back to CHOOSE A
  FUNCTION (camp's asks QUIT TO DOS, chat 88). Ours' start_menu.gd and party_menu.gd take the same.
- **The AREA map (found, fixed; main path, display):** GAME.OVR AREA (0x170B3) toggles DS:0x6AAC and redraws the view;
  the view's draw (0x2EEF4) with it set calls 0x2E8F7: an 11 x 11 window of 8-pixel symbols at the view's corner,
  the window's corner (x - 5, y - 5) kept within 0..5; each square symbol 0x104 + its walls (north 1, east 2, south
  4, west 8; any wall nibble, doors included: 0x2ED72), then the party's square symbol 0x100 + facing / 2. Symbols
  0x100-0x11E are symbol set 4, 8X8D1.DAX block 202 (loaded at 0xEA81; `data/c124/sym202.png`): a dark grey floor
  with light grey edges, white arrows. Every square is drawn, seen or not. Ours drew grey lines on black (chat 11).
  Now the original's: 2:20 14,5 S and 3:0 14,8 N, 15,9 E (an edge, the party in the window's last column) identical
  to DOSBox pixel for pixel, the whole screen (`data/c124/area_o*.png` / `area_s*.png`).
- **Row 24's notes last a script DELAY (found, fixed; main path, display and text timing):** START.EXE 0x709:0xD68
  clears row 24, prints its text in the colour given (GAME.OVR passes 14, yellow), waits a script DELAY (game speed x
  225 ms, 0x709:0xDBE: 0.9 s at speed 4) and clears row 24. The lab runs the original at speed 0 (`dspoke.py 49E2 0`),
  where such a note lasts no time: earlier chats saw "nothing". GAME.OVR's eight callers: AREA's NOT HERE (0x170F1;
  ours showed it white for 1.5 s: now yellow, TEXT_SPEED x 225 ms); **the poisoned river's THE RIVER'S STENCH DRIVES
  YOU BACK.** (0x16FEE: overland river tiles 0x66-0x6C, 0x72 while 0x4AA2 = 0; DOSBox, check 33's start at speed 4,
  four Rights to 18,20 E, Right: the note 0.2-0.9 s, then the walking menu; ours printed nothing: now the original's,
  row 24 identical pixel for pixel, `data/c124/riv_cmp.png`); the training hall's WE ONLY TRAIN CONSCIOUS PEOPLE,
  TRAINING COSTS 1000 GP., WE DON'T TRAIN THAT CLASS HERE, NOT ENOUGH EXPERIENCE (0x1C359-0x1C67F) and "<name> CAN'T
  BE MODIFIED." (0x1BA59) (DOSBox, check 103's start at speed 4, End, TRAIN: TRAINING COSTS 1000 GP. 0.2-0.9 s, then
  CHOOSE A FUNCTION; ours' party_menu.gd shows them 1.5 s with a comment "the original says nothing": Combat's file,
  board request); the code wheel's "Sorry, that's incorrect." (0xCEE; ours has no wheel).
- **The overland's keys (seen, matching):** check 33's start (6:25 14,20 W): 8, 6, 2, 4 step north, east, south,
  west (12 hours each); 9, 3, 5, 0 nothing; 1 / End the next member, 7 / Home the one above (wrapping); Escape, Space,
  Enter, Delete, PgUp, PgDn, Insert, F1 nothing; ',' and '.' move the lit word. Ours the same, pixel for pixel right of
  the view (`data/c124/ovk_*.png` / `ovu_*.png`).
- **A key typed before a vertical menu (seen, matching):** 1:18's plaza (check 474's start, speed 4): End typed 0.6 s
  after the step, while THE PLAZA AHEAD ... types, lights DISGUISE when the menu comes up; ours with timed keys the
  same (chat 120's type-ahead).
- **AREA in seven more areas (seen, matching after the fix):** jump saves (`data/c124/areas.sh`, `al1.txt`): 1:18, 4:2,
  8:29, 6:1 (4,0 N, the top edge), 4:10, 1:24, 4:21 identical to DOSBox, the whole screen; 5:4 and 7:23 (no square on
  the place line) give NOT HERE in both.
- **Open (display, main path, rare; closed by chat 125: a jump save's artifact):** stepping into another area with AREA up (2:20 14,5 N, Up, into 3:0 14,8 N), the
  original draws the new area's map but leaves the place line at the old square (14,5 N) until the next key; ours
  shows 14,8 N (`data/c124/area_edge_cmp.png`).

## Chat 123: typed answers, Escape, the menus' digits and Home / End; checks 468, 470-475 (main path, input and game state)

- **The lab's Escape was never pressed (found, fixed in the lab):** `keys.py` looked keysyms up by the lowercased name,
  and keysym names are case-sensitive: "Escape", "Delete", "Insert", "Prior", "Next", "F1"-"F4", "F9", "F10" sent
  NoSymbol (keycode 204), not the key ("esc", "home", "end", "pgup" in its table were fine). Chats 121-122's "Escape does
  nothing" at LOCKED. and the vertical menu, and their Delete / PgUp / PgDn / Insert / F-key sweep at the walking screen,
  were no presses. Now the table, then the name as given, then lowercased; an unknown name prints a warning. Redone with
  a real Escape below; the walking screen's Delete, PgUp, PgDn, Insert, F1-F4, F9, F10 and Escape do nothing (DOSBox,
  check 457's start: confirmed). The Player's and Combat's labs carry the same keys.py (board, Findings).
- **A typed number (found, fixed; main path, input and game state):** the original reads INPUT_NUMBER's answer as Turbo
  Pascal's Val: leading spaces skipped, then + or -, then digits or $ and hex digits, nothing after (DOSBox, 2:20's PAY,
  one answer per boot, `data/c123/numk.sh`): " 5", "+5", "05", "$A", "$10000" (65536, so 0), "-0" taken; "5 ", "-5",
  "5-3", "1 2", " ", "=5", "5=" asked again. Ours stripped both ends (so "5 " was paid) and took no sign or $ (asked
  again). `EclVM.val_number`. BackSpace edits as in ours.
- **Spaces in a typed word (found, fixed; main path, game state):** INPUT_STRING keeps them: 7:23's password " NOKNOK" and
  "NOKNOK " are wrong in the original (the monster, the party killed); ours stripped them and let the party through.
  Lower case is taken as upper in both.
- **Escape at a typed answer (found, fixed; main path, input):** it ends the answer as Enter does: "56" Esc paid 56, "1A"
  Esc and Esc at an empty field asked again (2:20's PAY); "NOK" Esc asked DO YOU REALLY MEAN NOK? (7:23). Godot's
  LineEdit only stopped editing on Escape: the keys after it were lost and the next Enter only took the field back.
  **Check 468** (2:20 PAY: 5-3 asked again, then $14 and Escape pays 20: THEY PAW THROUGH YOUR COINS; fails before).
- **The menus' digits (found, fixed; main path, input and game state):** GAME.OVR 0x2CC8C (0x2CF60-0x2CF8C) turns the
  digits into the keypad's keys for callers that take extended keys (table DS:0x288C), as chat 122 found at the walking
  screen. At a script's vertical menu (1:18's plaza) 1 lights the next line (End), 7 the one above (Home, wrapping);
  2-6, 8, 9, 0 do nothing. Ours took a digit as the item's number (STRIDE / DISGUISE / SNEAK at once): not the original's
  key (Q24). The lab's bots keep picking by number through `main._press` only. Checks 74, 95, 420, 421, 424 and 425
  typed digits at 1:18's vertical menus: their keys now type End / Enter, as the original's (resealed; they match on the
  old code too). **Check 472** (the plaza: 7, 1, 1, Enter: DISGUISE; fails before).
- **Home / End at a script's horizontal menu (found, fixed; main path, input and game state):** the menu's caller 0x8B57
  hands extended keys to the walking screen's handler (0x85:0x52), so Home / End (and 1 / 7) move the selected member
  there, the menu staying up (DOSBox: 7:23's YES / NO, the party list redrawn; the arrows nothing). At 6:1's BUY PASS
  after End twice, ROB 0 robs the third member; ours did nothing there and robbed the first. **Check 471.**
- **WHO (found, fixed; main path, input and game state):** 1 / 7 move its member as End / Home; Space, ',' and '.' do
  nothing (DOSBox, 1:18's CHALLENGE); ours took Space as SELECT. Escape leaves WHO up (the inn's lock-up, original bug
  16). **Check 473** (3:0's inn, WHO WILL PAY?: 1 then Space then Enter: BAKSHI pays; fails before).
- **Escape at a vertical menu and at LOCKED. (found, fixed; main path, input):** with a real Escape the plaza's menu takes
  the lit line (End then Escape: DISGUISE, 0x4A35 = 1) and LOCKED. leaves as EXIT (5:3's gate); ours did nothing at
  either. A script's horizontal menu still ignores it (7:23's YES / NO; 0x2CE6E sets no key). **Checks 474** (the plaza,
  End, Escape) **and 475** (check 466 with Escape at LOCKED.); both fail before.
- **The walking screen's digits: check 470** (5:3 from check 457's start: 8 4 8 6 8 2 8, 1 1 7; fails on the code
  before chat 122's a069d04).
- **Seen, matching:** SAVE WHICH GAME (camp): every key but a slot letter does nothing, Escape asks QUIT TO DOS (chat
  88's, now with a real Escape); AREA's map stays up through steps and turns, 1 / 7 move the member, ',' '.' the lit
  word, Space, Enter, Escape nothing (3:0); the creation menu (START.EXE, empty party): only letters; digits, Home / End,
  arrows, ',', '.', Enter, Escape nothing (Space redraws the empty party's header away: display, not modelled).
- **Found, not ours to fix (Combat, board):** the training hall's menu takes 1 / 7 as End / Home in the original (the
  member moves; 2, 8 nothing); ours' party_menu.gd takes neither. After 1:18's tavern duel lost by BAKSHI (dying), the
  original drops the plaza's disguise effect (1) from him, ours keeps it (`~/gbr/lab/data/c123/duel473`, its keys
  `k473` before the inn: WHO with 1 and Space at the CHALLENGE; game state, an optional fight).
- **Combat's shared highlight (seen; task 3):** after VIEW's EXIT ours lights ENCAMP as the original does (5:3, check
  457's start); after camp's EXIT the original lights LOOK (EXIT is camp's 6th word), ours AREA (display; Combat's
  camp_screen.gd, board).
- **Found, display (main path; open):** ours' AREA map is a stand-in (grey lines on black, chat 11); the original draws
  the 16 x 16 map as 8-pixel tiles in an 11 x 11 window round the party (dark grey floor, light grey walls with round
  corners, the party as a white arrow): `~/gbr/lab/data/c123/area_cmp.png` (zoomed: `area_zoom.png`). Display only (Q35): doesn't reset the streak.

## Chat 122: the menus' shared highlight (main path, input and display)

- **The walking menu's lit word (found, fixed; main path, display; chat 121's open item):** GAME.OVR's horizontal menu
  routine 0x2CC8C (stub 0x3C5:0x2A, 29 callers in GAME.OVR, one in START.EXE) keeps its highlight in one byte, DS:0x6B2B,
  for the whole session (not saved). At a menu's start a highlight past the last word becomes 1 for good (0x2CCDE); a
  word taken by its letter leaves the highlight on it (0x2CF4B); Enter, Space and Escape leave it. The list routine
  0x2D669 (the script's vertical menu 0x8C5B, WHO, shops' lists) sets it to 1 as it opens (0x2D6B9); the YES / NO
  question 0x2D9A0 sets 2. START.EXE never writes it. DOSBox (5:3, check 457's start): S lights SEARCH, ',' ENCAMP, '.'
  x3 AREA; after the LOCKED. menu's ',' and E, ENCAMP. Ours (`EclVM.menu_hl`, `menu_lit`, `menu_step`): the walking menu,
  a script's horizontal menu and the LOCKED. menu share it; row 24 pixel for pixel in all seven screens. A script's
  menu past its last word now starts from the first (ours lit the last); lists keep their own highlight and put the
  shared one on the first word. **Needs Combat:** VIEW's, camp's, a fight's, the shops' and the treasure's menus
  (their screens) to read and set `EclVM.menu_hl` (after VIEW's EXIT the walking menu lights ENCAMP; ours now VIEW).
- **',' and '.' (found, fixed; main path, input):** 0x2CC8C moves its highlight left with ',' and right with '.',
  wrapping (0x2CE93, 0x2CEB7), at every menu using it; ours took neither key anywhere. At the walking menu, the scripts'
  menus (Enter only for one word, Q24) and LOCKED. (Enter = EXIT) they change only what is lit; Combat's menus that
  take Enter on the lit word would change the choice (Combat's check).
- **A DAMAGE that kills the whole party (found, fixed; main path area 7:23, input and display):** GAME.OVR 0x371B
  checks every member after the hits; with nobody standing (0x3761-0x37DF) it clears the screen to one frame, prints
  THE ENTIRE PARTY IS KILLED! at its top left (green), waits 3 s, then PRESS <ENTER>/<RETURN> TO CONTINUE waits for a
  key, and the game quits to DOS. The boxes that filled before wait as usual (PRESS ANY KEY TO CONTINUE); the last one
  is drawn but not waited on. DOSBox, 7:23's wrong password at 1,1 (DAMAGE 224, 1d1+200 on all six): five DIES lines and
  PRESS ANY KEY, then the kill screen. Ours went straight to THE PARTY HAS FALLEN (two keys fewer); now both screens
  pixel for pixel, then ours' fallen-party screen (ours doesn't quit). The 3 s before the prompt are not modelled
  (text timing, open).
- **A DAMAGE that prints nothing (found, fixed; 7:23, display):** the lizard men's barrels at 5,4 (two DAMAGE 128: one
  random member, a save): the second picks DARKSTAR, who saves (d20 = 20); the original's page shows the first one's
  THRENDER GRONE DIES. still white, ours drew it green. Now `EclVM._damage_left` keeps the white rows. The barrels and
  the fight's set-up: all 881 draws as the original's (trace). **For Combat (display):** the fight's view is one row
  higher in ours (the wall above clipped) and the dead THRENDER GRONE's body isn't drawn at his place (27,13).
- **The fountain's explosion (seen, matching; 7:23 2,1):** DESTROY THE EQUIPMENT four times (tpseed 11111111): the
  whines, then THERE IS AN ENORMOUS EXPLOSION!, the facing written W, 3d10 on all: the same texts and deaths.
- **The walking screen's digits (found, fixed; main path, input):** the original takes the digit keys there as the
  keypad's (a DOS keypad with Num Lock on types digits): 8 steps, 2 turns round, 4 / 6 turn left / right, 7 / 1 move
  the selected member up / down (Home / End); 3, 5, 9 and 0 do nothing (DOSBox, 5:3 from check 457's start, each key
  alone). Ours took none of them; now each matches pixel for pixel (`main.gd WALK_DIGITS`, the keypad's digits too).
  Script menus keep taking digits as choices (Q24).
- **Space at a one-word script menu (found, fixed; main path, input):** PRESS BUTTON OR <RETURN> TO CONTINUE takes Enter
  and its letter P; Space and other keys do nothing (DOSBox, 7:23's sign). Ours took Space (Godot's ui_accept). At the
  vertical menu Space takes the lit line in both (5:3's gate); the LOCKED. menu takes it as EXIT (chat 121).
- **The walking screen's other keys (seen, matching):** 9, 0, Escape, Tab, B D F G H I J K M N O P Q R T U W X Y Z,
  Delete, Page Up / Down, Insert, F1-F10, BackSpace and the punctuation keys do nothing in the original (DOSBox, 44 keys);
  ours' extra keys there are its QoL ones (M, F, Q, F2, F3).
- **INPUT_STRING's length (found, fixed; main path, input and game state):** the original takes 39 characters (row
  24's width) whatever the operand: 7:23's password (INPUT_STRING 6) kept ABCDEFGH whole, and of 43 typed it kept 39
  (DOSBox). Ours cut the text at the operand, so NOKNOKX was taken as the password NOKNOK; the original's answer is
  wrong (the monster, everyone killed). Now 39.
- **INPUT_NUMBER (found, fixed; main path, input and game state):** 2:20's slums patrol, PAY (INPUT_NUMBER 2, TYPE IN
  THE NUMBER OF GP YOU OFFER.): the original's field takes six characters (123456789 shows 123456), and an answer with a
  letter (1A2B), an empty one or a number over 65536 (65537, 70000, 99999, 131072, 999999) is asked for again, the
  field empty and the text kept; 300, 0099, 32768 and 65535 are paid, 65536 is taken as 0 (the fight). Ours cut the
  field at the operand's 2 digits and took any bad answer as 0 (straight to the cheapskates' fight). Signs (- +) not
  tried: ours asks again. The lab's auto answers (the tour, sweep.gd, shadow_explorer.gd, the bot's remembered words)
  type 0 at a number input, as their "x" or "" gave before (refcheck run for bot.gd).
- **The riders at Zhentil Outpost (seen, matching; check 467):** 6:25's event 7 at overland 3,32 (0x4A98 = 255): A GROUP
  OF MEN ON HORSEBACK ..., YES: escorted into 6:28 from the real band (chat 121 saw 6:28 from a jump save only), the
  commandant and the tour, the quarters at 5,0 E 00:33: all twelve screens pixel for pixel. **Check 467** (start: check
  32's with the overland square and cells set; break 0x4AB4 DIFFERS): DIFFCHECKS 464/464.
- **Seen, matching:** the script's vertical menu (5:3's gate) puts the shared highlight on its first word as it opens
  (DOSBox: 4 before, 1 at the menu) and takes no ',' '.' or Escape. Enter and Space at the walking menu do nothing; Escape at LOCKED. and at a script's horizontal
  menu (2:20's kobolds, COMBAT WAIT FLEE PARLAY) does nothing, nor Enter and Space there; AREA's map stays up through a
  step and into the next script menu (1:18, ours the same).

## Chat 121: the 3D view's far row, its edge wrap and backdrop codes; the arrival's place line; CALL 0x2C90's time and sky; the LOCKED. menu; check 466 (main path, display and input)

- **The far row's fillers (found, fixed; main path, display):** GAME.OVR 0x2EF7D draws the far row from the centre
  outward on each side (four squares a side) and puts a wall's filler (part 9) in the gap to the next square out only
  when that square also has a far wall, or, when it hasn't, when the wall's own square has a side wall on that side; a
  square off the map clears it unless its side toward the centre has a wall. Ours (chat 11) drew a filler at every far
  wall's outer side. DOSBox, New Phlan 14,4 W at 20:56 (chat 120's jump save `data/c120/sNP`): the two far walls show
  three panels; ours now matches pixel for pixel (`dungeon_view.gd _far_fillers`).
- **The view's edge wrap (found, fixed; main path, display):** the view's wall lookup (GAME.OVR 0x2ED72) reads a
  square off the map at the map's other edge (a coordinate past 15 reads 0, one under 0 reads 15) in every block but 0
  and 10 (DS:0x84DC); ours drew nothing there. `tools/lab/wrapscan.gd` renders every square and facing both ways: most
  3D areas differ at their edge squares (8:13 3,0 N by 3,004 pixels, the Slums 4,1 E by 54). DOSBox jump saves at both
  match ours now pixel for pixel (`DungeonView.wrap`, set from the block in main).
- **The backdrop's codes (found, fixed; main path, display):** a script's write to 0xC059 / 0xC05F (GAME.OVR 0x82B0)
  sets DS:0x6F68 / 0x6F69, which the view turns into the ground colour and the horizon's top and grey lines (0x2DC4E,
  0x2DC82, 0x2DCB6); each area entry resets them to 0x41 / 9 (0x7689 from 0x40A3: ours' white, grey and brown).
  Valhingen Graveyard (4:10) writes 8 and 11 (black top line, dark-grey lines and ground), 8:29 65 or 8 (black top line).
  DOSBox matched pixel for pixel (4:10 0,4 E after its intro; 8:29 10,5 N); ours drew white, grey and brown everywhere.
- **The arrival's place line (found, fixed; main path, display; chat 120's open item):** GAME.OVR 0x403E sets DS:0x4432
  before an area's init; the LOAD_AREA_MAP / LOAD_AREA_DECO handler (0x19BA, both opcodes) redraws the whole screen
  (START.EXE 0xBA:0x27D9, the place line by 0x34AB) as soon as both have run under it, else 0x403E redraws after the
  init. 8:13's init loads both before it sets 0x49FB, so its arrival from the band shows "6,15 N 12:50" and a turn "W
  12:50" (DOSBox, chat 120); the pyramid and Valjevo's castle set 0x49FB first. Ours now keeps that line
  (`EclVM.arrival_hide`, main's `_place_left`) as chat 119's edge steps do.
- **CALL 0x2C90's time and sky (found, fixed; main path, display):** the redraw keeps the clock and sky as they were
  then: 6:28's init calls it at the hour it found, sets the hour to 0, and its on-move turns 0x49FD to day; DOSBox
  (a jump save at 20:56): the escort's PRESS page shows "7,0 S 20:56" under a black sky, then "7,2 S 00:56" under
  cyan; ours showed 00:56 under cyan at once. `place_drawn` now holds "time" and "sky"; a walking-menu word, a fight or
  camp drops it, as the kept edge line.
- **The LOCKED. menu (found, fixed; main path, input and display):** GAME.OVR 0x17585 shows it with the menu routine
  0x2CC8C (title "LOCKED." in colour 13) and acts only on B, P or K (0x1758D); Enter and Space leave it as EXIT (DOSBox,
  5:3's castle gate after FORCE THE GATE OPEN's boulders: the door's tries DS:0x6DDE-0x6DE0 stay 1, the party where it
  was); Right and End do nothing. Ours took only letters (Enter did nothing: **input**), drew "LOCKED." as a menu word and
  blanked the text box; the original keeps the box (the boulders' hit lines white; the wrong password's 'HAH! HAH!') and
  draws the place line again at the menu's end. Both screens now pixel for pixel. **Check 466** (FORCE THE GATE OPEN,
  then Enter at LOCKED.: on 8c92ed6 ours never leaves the menu).
- **Open (main path, display): the walking menu's lit word.** 0x2CC8C keeps its highlight in DS:0x6B2B across every menu
  that uses it, clamped to the item count: after VIEW's EXIT (its fourth word) the walking menu lights ENCAMP, after SEARCH
  SEARCH, after a door's E ENCAMP (DOSBox, 5:3's gate). Ours always lights AREA. Enter does nothing on the walking menu
  (DOSBox), so display only; it needs camp's and VIEW's last choice (Combat's screens). For chat 122.
- **Seen, matching:** 8:13's truce kobold, KILL IT (check 452's start, tpseed 11111111: the cry, PRESS, THE ROOF COLLAPSES,
  three members hit for 5, BEFORE YOU RECOVER, KOBOLDS ARRIVE, the fight: the screens pixel for pixel); 5:3's bucket of sand
  (check 63's start, tpseed 22222222: the bucket's text, the empty DAMAGE page, THE GIANTS WHO PLACED THE BUCKET THERE
  CHARGE!: pixel for pixel; FLEE fails into the giants' fight, so no check).
- **Seen, matching (view sweep, jump saves at 20:56 and 12:50, after a turn and back; `data/c121/views.sh`, `vcmp.sh`):**
  the Slums (3 squares), 1:18, 1:24, 2:9, 2:15, 3:14, 4:2, 4:21 (Sokal Keep's landing), 5:4's edge, 5:5, 5:6, 7:17, 8:16,
  8:29, all pixel for pixel. 7:23's init loads no walls (the original keeps the last area's; its only way in is the
  pyramid, whose walls ours shows). 1:31, 8:30, 8:32 have no script block (not game cases).

## Chat 120: the wilderness's party mark is ICON.DAX's rider; the bands' arrivals; checks 463-465 (main path, display)

- **The wilderness's party mark (found, fixed; main path, display):** the original draws a galloping rider on the
  party's square, not a box (ours' stand-in since the wilderness was built: "where it keeps that picture is not found
  yet"). From the code: GAME.OVR 0x17285 loads ICON.DAX blocks 0, 1, 2 (and 128, 129, 130 beside them) into picture
  slots 9-11 before the wilderness is drawn; the view's routine (0x2DD-) draws the 5x5 tiles (0x2DE38) and then 0x2DB87,
  which draws slot 9 + n / 2, picture n % 2, for a counter n at DS:0x6DDC that steps 0..5 at each call. Facing (DS:0x6AAF,
  0/2/4/6) above 3 mirrors it (0x31FD2 -> 0x464:0x15C7). Colour 0 isn't drawn. DOSBox (6:25's band, speed 4): the
  screenshot matches ICON 1 mirrored at 56,56 pixel for pixel (facing S); then E 129, E 2, N 130, W 0 mirrored: one
  frame per step; LOOK, ENCAMP, its EXIT and VIEW's EXIT each step it too, SEARCH doesn't; a load shows 128 (the counter
  is 2 after it). Now `OverlandMap.rider` and `main.gd _overland_view` (`_rider_n`, `_rider_step`); ours' screens
  after a load, a step, camp in and out and VIEW's EXIT show the original's frames (`screen=` matched by
  `data/c120/icmatch.py`). **Also from the code:** the view's top-left square is the party's less two, kept inside the
  map (x 0..39, y 0..31, 0x2DDBF), and the party drawn where it falls (0x2DB87): ours' view now keeps inside the map
  too (no band edge square tried in DOSBox).
- **Seen, matching (DOSBox at speed 4 against ours' films with the save's speed 0x49FC = 4):** 8:27's boat at overland
  9,29 (check 34's walk): the text over CAST VIEW ENCAMP SEARCH LOOK (3.6 s), TAKE BOAT STAY; TAKE BOAT: New Phlan's
  dock 15,1 S 00:50, an empty box, AREA CAST VIEW ENCAMP SEARCH LOOK. 7:26's rowboat (check 37's walk): YES: the band
  view moves to 19,16 S (no mark during the DELAY in either), the old text and a blank row 24 for the DELAY (0.9 s),
  then the pyramid's picture and text (4.2 s), ENTER GO BACK; ENTER: 7:22, "S 06:33" (no square), A SECRET DOOR IS
  FOUND BEHIND YOU. (1.2 s), PRESS BUTTON OR <RETURN> TO CONTINUE, then an empty box and the full walking menu. 8:27's
  ruined castle (check 31's walk): ENTER: 8:16, "N 12:50", YOU SENSE AN ANTI-MAGIC SHELL AROUND YOU. (1.5 s), PRESS
  <ENTER>/<RETURN> TO CONTINUE, then the walking menu. 6:25's dragon cave (check 32's walk): ENTER CAVE: YOU ENTER THE
  CAVE. over the mountains' picture (0.6 s), then 6:19's cave picture with the band's place line kept (10,9 W 18:33),
  the magic mouth's text (6.0 s), STATE NAME AND INTENT LEAVE; LEAVE: the band's question again; IGNORE CAVE.
  (Ours' DELAY with no text runs at the save's game speed: a check start at speed 0 shows no DELAY at all, as the
  original would at 0.)
- **A key typed while a script's text types, then a menu (found, fixed; main path, input):** chat 105's P90 rule
  dropped the held key when the script stopped at a menu or page ("not seen in DOSBox"). DOSBox: 6:25's dragon text
  (check 32's walk), E typed 1 s into it: the ENTER CAVE IGNORE CAVE menu takes it as soon as the text has typed (YOU
  ENTER THE CAVE.); "E I": IGNORE CAVE (the last key, as P90 found on the walking screen); 8:16's arrival (check 31's
  walk, ENTER), Enter typed while YOU SENSE AN ANTI-MAGIC SHELL AROUND YOU. types: its PRESS page goes on to the
  walking menu. Now `main.gd _type_ahead_go` hands the held key to the menu or page the script stops at (an INPUT still
  drops it). Tested with `timed=` keys (`data/c120/tcast.rec`, `tdr1.rec`, `tdr2.rec`): the three as the original;
  the code before kept the page up. No check: a check's keys wait for the engine.
- **The 3D view's sky (found, fixed; main path, display):** GAME.OVR 0x2DD1A takes the party square's info byte
  (0x2EE71: the map's +0x200 byte); with bit 7 set (indoors: 8:13's caves, New Phlan's buildings) the sky cell is
  0x49FE, else 0x49FD, and the cell's value indexes a colour table at DS:0x0C26 (read in DOSBox: 0 15 12 11 13 10 9 14,
  twice). Ours drew 0x49FD's value as the colour (8 dark grey, 15 white; 0 shown as cyan) and never used 0x49FE.
  DOSBox: New Phlan 14,4 W at 20:56 (0x49FD = 8, a jump save from check 46's start): a black sky, ours dark grey;
  8:13 6,15 N (0x49FE = 8): black, ours cyan. Now `main.gd SKY_COLOURS`; ours' New Phlan view matches but for the
  far row below.
- **Open (main path, display), not fixed:** (1) **the farthest wall row** (New Phlan 14,4 W at night, the far shop
  front): the original draws three panels (24 px), ours five (40 px) (`~/gbr/lab/data/c120/npsign.png`,
  `np2.png` / `w4/np.png`). (2) **8:13's arrival from the band (SMALL)**: the original's place line shows
  "6,15 N 12:50" though 8:13's init sets 0x49FB (no square); a turn then shows "W 12:50"; ours shows "N 12:50" at
  once. Other arrivals differ: the castle (8:16, its init stops at a PRESS) and the pyramid show no square at once; the
  dragon's cave (6:19) keeps the band's own line (10,9 W). The rule isn't found yet.
- **Feather Fall at 4:2's thieves' well (not found):** the script (0xACF5) looks for 27 in cells 0x4900-0x493F and the
  climber ([0x6DB4]) in 0x4940 + the same index; no script writes those cells. DOSBox, check 456's start with THRENDER
  GRONE given effect 0x1B (FEATHER FALL under camp DISPLAY): the cells stay 0 and he falls (15d6, dies), as ours.
  What fills the table (a cast spell?) isn't found: not tried with a Feather Fall cast in camp.
- **Checks 463-465 (coverage):** 463 the boat's TAKE BOAT (break: check 34's STAY end DIFFERS), 464 the rowboat, YES,
  ENTER, PRESS (break: check 37's GO BACK end), 465 the castle's ENTER, PRESS (break: check 31's LEAVE end). Three runs
  MATCH each; `~/gbr/lab/data/c120/chk463`-`chk465`.

## Chat 119: a step through the map's edge keeps the place line of the square left; the wilderness's walking menu under its text and the empty box after it; checks 459-462 (main path, display)

- **An arrival through the map's edge (found, fixed):** DOSBox at speed 4, 4:2 4,0 N (a real save: check 456's start
  jumped there, then ENCAMP SAVE in the original), Up through the north edge into Podol Plaza (1:18, 4,15 N): the new area's
  view is drawn, but the place line keeps the square left and its time, **4,0 N 10:56**, through the arrival's on-move
  menu (THE PLAZA AHEAD IS CROWDED WITH MONSTERS. HOW WILL YOU PROCEDE?, row 24 blank), after the choice (the walking
  menu back, the line still 4,0 N 10:56) and with no menu at all (0x4AB0 = 0: the line stays 4,0 N until a step shows
  4,14 N 10:57); back south from 4,15 S into 4:2 the same (4,15 S until the next step). SEARCH redraws it (4,15 N 10:56
  SEARCH), as does a step or turn. Ours drew the new square at once. Now `main.gd _place_left`: the line taken as the
  step's on-move leaves the map (0x6DD5 set, a step pending), kept while the party stands on the arrival square and facing,
  until a step, a turn, a walking-menu word (as the blank line's list), a fight or a load.
- **Seen, matching:** the arrival menu's title types after a load (0x4A00 on: 2.2 s, then the items; ours 2.1 s), row
  24 blank under it (both); the time 10:56 at the arrival and 10:57 after the next step (both). A jump save's jump step
  turned 0x4A00 off in the original (1 after the load, 0 after the jump; a real edge step after a load leaves it 1): the
  jump isn't a game case, but it means a check started from a jump save never types a title.
- **The wilderness (found, fixed; main path, display):** check 127's start (a real save on the wilderness map, 24,27 W),
  two steps east onto Phlan's east edge (26,27 E): YOU ARE ON THE EASTERN EDGE OF THE CITY. ... types (6.3 s) **over
  CAST VIEW ENCAMP SEARCH LOOK**, then NORTH SOUTH BOAT LEAVE; ours blanked row 24 (a wilderness step's scripts now leave
  the walking menu there, without AREA, as a 3D step's). **NORTH (or SOUTH) into 3:14 (15,4 W) shows an empty text
  box**; ours kept the edge's text (now cleared when an arrival's init brings the party off the wilderness map and prints
  nothing). **Back out through 3:14's east edge** (15,4 E, Up): the wilderness picture and the edge's text (row 24 blank
  while it types, as ours), the place line still **15,4 E 00:10** (ours showed 26,27 E: the edge rule above covers the
  wilderness too); LEAVE redraws the whole screen (26,27 E, CAST VIEW ENCAMP SEARCH LOOK), as ours.
- **The typewriter switch's other setter (chat 118's "not identified"), from the code:** GAME.OVR 0x6BAF is the end of the
  routine at 0x6AA5, which frees the party (the list at DS:0x6810) on the way back to the start menu, through "The END!" /
  "The monsters rejoice for the party has been destroyed" when the party is wiped; so in play only the start (a load or a
  new game) turns 0x4A00 on. Polled in DOSBox: a rest (ENCAMP, REST one hour on the wilderness) leaves it 0.
- **Seen, matching:** 2:20 15,4 E east through the edge into New Phlan (a real save): 3:0 0,4's YOU ARE BY THE GATEWAY TO
  THE UNSETTLED AREAS. ... types 3.0 s (ours 2.9 s) with row 24 blank, the place line still 15,4 E 10:56 (ours, with the
  edge rule), then the walking menu; the wilderness's BOAT (Phlan's east edge) into 3:0 15,1 W: an empty box (both); AREA
  after an edge arrival redraws the place line (both). 8:13's KILL IT runs REFUSE's code with its own text (0x9C9C:
  THE KOBOLD CRIES OUT, 'I'LL NOT GO ALONE!', then 0xB4ED and the roof): not filmed.
- **Check 462 in the gate:** the gateway above (`~/gbr/lab/data/c119/sG2`), Up, Up; three runs MATCH, the break (0x49F2)
  DIFFERS; DIFFCHECKS 459/459.
- **Checks 460-461 in the gate:** 460 check 127's start, two steps east, the edge's text, NORTH (3:14 15,4 W); 461 from
  460's end saved by the original (`~/gbr/lab/data/c119/sOV`): two turns, Up out through the east edge, the text, LEAVE
  (26,27 E); three runs each MATCH, breaks (0x49F2) DIFFER; DIFFCHECKS 458/458.
- **Check 459 in the gate:** the start above with 0x4AB0 = 1 (`~/gbr/lab/data/c119/sE1`), Up across the edge, STRIDE
  BOLDLY FORWARD (0x4A35 = 255), Up onto 4,14; three runs MATCH, the break (0x4A35 255 -> 1) DIFFERS; DIFFCHECKS
  456/456.

## Chat 118: the Lead's spot-check of chat 117's typing wait (a shop, a temple, a question); spaces type free; the walking menu under an on-move text and a vertical menu; a vertical menu's title types after a load; checks 457-458 (main path, display and timing)

- **Spot-check of chat 117's fourth fix (Lead, chat 118):** DOSBox at speed 4 against ours filmed: 3:0's arms and armour
  shop (check 26's start: THE SHOP SPECIALIZES IN ARMS AND ARMOR. ... types 2.3 s over the walking menu, then YES NO),
  the temple of Tempus (check 110's walk: THE PRIESTS OF TEMPUS BID YOU WELCOME. / ' DO YOU SEEK HEALING?' 2.1 s, then
  YES NO), 6:1's slave pen (check 40, RESCUE BOY: YOU IGNORE THE SLEAZY MERCHANT ... 2.3 s, then the vertical menu HOW
  WILL YOU RESCUE THE BOY?): the order and the row-24 contents as ours. **Lab note:** many checks' starts carry game
  speed 0 (DS:0x49E2 = 0: the original then prints at once, check 26's start, check 40's, check 24's); poke 0x49E2 = 4
  (`data/c82/dspoke.py 49E2 4`) after the boot before timing the original.
- **Spaces cost no typing time (found, fixed):** START.EXE 0x77A4 steps over spaces without 0x7737's per-character wait
  (game speed x 10 ms); the shop's text types its 56 other characters in 2.33 s (41.6 ms each; with spaces it would be
  34.8 ms), 6:1's RESCUE BOY text 2.26 s for 57. Ours counted every character (since chat 107): its texts stayed up about
  15 % too long before a DELAY's end, a menu, a fight or the walking menu. `EclVM.typed_chars` (PRINT, PRINT_CLEAR, BOTH
  SIDES WAIT.). Ours now: the locked door's text 1.4 s to YES NO (the original 1.46 s).
- **The walking menu under an on-move script's text (found, fixed):** 3:0 at night, check 46's locked shop door (Up, Right,
  Up into the door at 14,8 E): THE DOOR IS LOCKED.  DO YOU WANT TO BREAK IN? (the area's on-move script, entry 0) types
  over AREA CAST VIEW ENCAMP SEARCH LOOK, then YES NO; ours blanked row 24 (chat 117 set it only for entry 1's scripts).
  The jump step of a jump save is different in both (row 24 blank): not a game case.
- **A vertical menu leaves the walking menu on row 24 (found, fixed; chat 117's "not seen"):** 5:3's gate (check 24's start
  and walk): A DEEP VOICE CALLS DOWN, 'WHAT IS THE PASSWORD?' with GIVE THE PASSWORD / FORCE THE GATE OPEN over the walking
  menu; after the choice it stays while AN ALARM STARTS RINGING ... and A VOLLEY OF BOULDERS ... type, until DAMAGE's
  prompt; after GIVE THE PASSWORD until the input (WHAT PASSWORD DO YOU GIVE? types 0.9 s, then row 24 clears). Ours
  cleared it at the menu.
- **A vertical menu's title types while the typewriter switch is on (found, fixed):** DS:0x4A00 (START.EXE 0x777B) is set by
  the game's start (GAME.OVR 0xE974; a load comes through it) and by PRINT / PRINT_CLEAR (0x1763) and the encounter menu
  (0x2C4F), each clearing it after (0x17DC, 0x32E0); polled in DOSBox, walking, AREA, VIEW, ENCAMP (and its EXIT), LOOK
  and SEARCH leave it. So only from a load or a new game until the first text does a vertical menu's title type: 5:3's
  gate right after loading check 24's start types the title 1.6 s, then the items; poked to 0 the menu comes at once (as
  6:1's HOW WILL YOU RESCUE THE BOY? after its text). Ours: `EclVM.typewriter` (true at a load, a quick load and a new
  game; false after PRINT, PRINT_CLEAR, ENCOUNTER_MENU); MENU_VERTICAL shows the title alone for its typing time first
  (ours 1.5 s). ECL cell 0x4A00 is not this byte (the cells are words at DS:0x49D2's far pointer, `eclread.py`).
  Not identified: GAME.OVR 0x6BAF (in the routine at 0x6AA5) also sets it; an encounter menu holds it at 1 while up
  (1:18's plaza: 1 at COMBAT WAIT FLEE PARLAY), 0 during the fight after; whether a fight's end or something else turns it
  on again in play is not seen (pl.py can't drive the original's fight quickly).
- **Seen, matching:** 3:14's scything blade (check 65's start, tpseed 11111111: the text, DELAY, BROTHER SEAN IS HIT FOR 1
  POINTS OF DAMAGE., HP 10 -> 9 and the place line blank with the prompt); 5:3's boulders (FORCE THE GATE OPEN: the
  four hit lines, the place line blank with the prompt).
- **For Combat (QoL, the board):** with the mini-map up, its window (cols 29-39) hides the place line's 13th character when x
  and y both have two digits (3:14's "11,10 S 10:57" shows "11,10 S 10:5"); the original has no window there.
- **Checks 457-458 in the gate:** 5:3's gate password, RHODIA (through the gate into 5:5, 11,8 W) and a wrong word (HAH!
  HAH! YOU'RE DUMB!, then the locked gate's menu, EXIT); `~/gbr/lab/data/c118/chk457`, `chk458`; three runs MATCH, each
  one's keys against the other's end DIFFER (4). DIFFCHECKS 455/455.

## Chat 117: the walking menu left on row 24 while a square's script types; a hit page cut mid-line; a NEW_ECL keeps a blank place line; EXIT waits for the text; checks 453-456 (main path, display)

- **The walking menu stays on row 24 while a step's script runs (found, fixed):** DOSBox, 2:15's garden (check 54's
  start jumped to 7,9 W, `~/gbr/lab/data/c117/sGd`; tpseed 77777777, four Ups: the slime at 3,9): YOU SEE WHAT ONCE
  WAS A GARDEN, AS YOU MOVE THROUGH THE GARDEN, YOU STEP INTO A STRANGE GREEN PLANT GROWTH... and their DELAYs type
  over AREA CAST VIEW ENCAMP SEARCH LOOK on row 24 (AREA lit, as the idle menu: `g/gw.png`); the same at 8:13's
  truce kobold (the figure, both texts, until AGREE REFUSE KILL IT) and after LOOK (2:9's bugbears coming over).
  Nothing clears row 24 until a menu, a prompt or a fight draws there; after a horizontal menu's choice row 24 is
  empty (as ours). Ours left row 24 empty while any script ran. Now a step attempt's and a LOOK's square script
  start with `row24_left = EclVM.WALK_MENU_LEFT`, drawn as the walking menu (not clickable); a vertical menu clears
  it (not seen in the original). Films `vid/gs1.mp4` (before), `gs3.mp4` (after).
- **The green slime (DAMAGE then more text):** DAMAGE 160, 1, 4 with no hit lines: PRESS <ENTER>/<RETURN> under the
  slime text, the place line up (no party redraw), one Enter; YOU NOW CAREFULLY AVOID THE GREEN SLIME. types with
  the prompt still on row 24 (chat 116's rule), its DELAY, then the walking menu with the text kept: ours the same.
  In the original a key pressed while the slime text typed was kept and answered DAMAGE's prompt at once (the BIOS
  buffer; ours' replays can't press early: not compared).
- **A hit page cut inside the first hit line (found, fixed):** 2:9's bugbears at the wall (check 54's start jumped
  to 2,11 N with 0x4A78 = 2, `sBb`; Up, TAKE THE PUNCH): the box is full, so THRENDER GRONE IS HIT FOR 2 POINTS OF
  ends the page with the printer's PRESS ANY KEY TO CONTINUE; **the place line stays up and HP still 11** (the party
  redraw comes after the line); the next page DAMAGE. with PRESS <ENTER>/<RETURN>, place line blank, HP 9; then
  'NOW BEAT IT BEFORE WE GET SERIOUS.' types under the prompt with the place line blank, and SPRITE_OFF / CALL
  0x2C90 bring the view, the place line and the walking menu (`g/bb.png`). Ours blanked the place line on the first
  page. Now a page counts the hit lines finished when it was cut (`_box_hits`); the place line blanks only after one.
- **A NEW_ECL keeps a blanked place line (found, fixed):** 6:19's silver dragon, ATTACK (check 47's keys): the story page
  ends with the printer's PRESS ANY KEY (place line up, HP 200: no hit yet), the hit page (BAKSHI's 38-character line
  leaves row 18 blank, as ours), AFTER RECOVERING FROM THE FIREBALL ... types under PRESS <ENTER>/<RETURN> with the
  place line blank, then NEW_ECL 25: row 24 clears, and **the place line stays blank** through the cave's AS YOU HIKE
  ... text and its ENTER CAVE / IGNORE CAVE menu; IGNORE CAVE's band view brings it back (`g/fc.png`). Without the
  DAMAGE (check 2's keys: ENTER CAVE, the dragon's two pages, back by NEW_ECL) the place line is up at the cave
  (`g/cw.png`). Ours brought it back at the NEW_ECL (chat 115 had assumed a new area redraws it). Now NEW_ECL keeps
  `place_blank` and sets `place_back_at_rest`: the walking screen after the arrival's script brings it back
  (`vid/fb.mp4` before, `fb2.mp4` after).
- **The last text before EXIT types before the walking menu comes back (found, fixed):** 8:13's boulder, NO (check
  452's keys): THE KOBOLD DISAPPEARS BEYOND THE BOULDER. types with row 24 blank (the menu's choice cleared it) and
  AREA CAST VIEW ... appears only when it has typed (1.5 s); 4:2's thieves' well: YOUR FRIEND FLOATS OUT OF THE WELL.
  types over DAMAGE's left PRESS <ENTER>/<RETURN> after CALL 0x2C90's redraw (`g/wl.png`). Ours showed the walking
  menu with the text at once. Now EXIT waits the text's typing time first (`_wait_typing`, as NEW_ECL and COMBAT);
  a key pressed meanwhile is kept (`_type_ahead`), as the original's keyboard buffer (`vid/kn.mp4` before, `kn2.mp4`
  after).
- **A menu after a text waits for it too (found, fixed):** 8:13's boulder (check 452's keys): A BOULDER BLOCKS OFF THE
  PASSAGE. ... DO YOU? types for 3.3 s with row 24 blank and YES NO appears only then; ours showed YES NO with the
  text. The original types a PRINT before the next op runs, so now MENU_HORIZONTAL, MENU_VERTICAL, WHO,
  ENCOUNTER_MENU, PARLAY and INPUT wait the typing time of the text before them (`EclVM.WAITS_FOR_TEXT`; `vid/kn4.mp4`).
- **Check 456** (4:2 the thieves' well at 1,3: check 59's start jumped to 1,2 S, `sWl`; Up, CLIMB DOWN, THRENDER
  GRONE (no climbing skill): YOU BEGIN A LONG FALL., YOU HIT AN UNYIELDING STONE FLOOR., 15d6: THRENDER GRONE DIES.
  (status 6), CALL 0x2C90 back to 1,3 W, YOUR FRIEND FLOATS OUT OF THE WELL.). Three runs MATCH; the break (his
  status 6 -> 5) DIFFERS.
- **Seen, matching:** a refused step's script keeps the walking menu too (2:9 3,10 N, Up into the wall: the bugbears,
  no time passing; `sWb`); chat 116's open item, a figure left up then a CAST with no spells (4:2's chained man,
  check 59's keys, LEAVE, C): THRENDER GRONE HAS NO SPELLS MEMORIZED, the man's figure stays, the box empties, as
  ours; 8:29's arrows (check 30's seed): every arrow misses, so no hit page (the slime's case).
- **Check 453** (2:15 the garden's slime, seed 77777777: the description, AS YOU MOVE ..., the slime's d4, YOU NOW
  CAREFULLY AVOID; 0x4A32 = 2), **454** (8:13 the truce kobold with 0x4A8E = 1, `sKy`: AGREE, FOLLOW, the tap (two
  Enters, as 452), the boulder YES, YOU CLAMBER NOISILY, the treasure line, LET IT GO), **455** (2:9 the bugbears,
  TAKE THE PUNCH: THRENDER GRONE hit for 2, 0x4A78 = 3). Three runs MATCH each; the breaks (0x4A32 2 -> 3, 0x4A03
  1 -> 2, 0x4A78 3 -> 2) DIFFER.

## Chat 116: the walking menu's words after a DAMAGE and with a picture up; 8:13's roof; check 452 (main path, display)

- **AREA, LOOK, ENCAMP, VIEW, CAST after 4:10's fumes (the Lead's gate item; chat 115 had only seen SEARCH and a turn):**
  DOSBox from `~/gbr/lab/data/c115/sFm` (one fresh run a word, lab `data/c116/fm.sh`): every one brings the place line
  back (1,13 S). AREA keeps the text (DAMAGE. ...) under the map, and Esc doesn't leave AREA (both games); LOOK empties
  the box and adds ten minutes; **VIEW, ENCAMP and a CAST empty the text box** (a CAST with no spells after its HAS NO
  SPELLS MEMORIZED moment, one with the spell list after EXIT); the same after 1,12's tower text (VIEW). Ours kept
  DAMAGE. after VIEW, ENCAMP and CAST, and **drew nothing after the walking menu's VIEW** (the sheet's `closed` was
  not connected), so the place line stayed blank. Fixed (main.gd: the three words clear the box; `_on_walk_view_closed`).
- **A picture a stopped script left up** (`data/c116/picexit.py`: the scripts where a PICTURE can reach EXIT with no
  PICTURE 255 / CALL / COMBAT / NEW_ECL between; few: 2:20's rope booth after a wrong word, 3:0's Tyr temple after the
  guards were attacked): DOSBox 2:20's rope booth (check 435's start, SPEAK XYZ: I CANNOT HELP YOU., PICTURE 9 up):
  **VIEW drops it** (the 3D view after EXIT), ENCAMP and a CAST with the spell list drop it, SEARCH, End, LOOK and **a
  CAST with no spells keep it**. Ours kept it after VIEW and dropped it after a CAST with no spells (the camp's close
  drops pictures, P63). Fixed. A figure the same: 4:2's chained man (check 59's start, LEAVE): VIEW shows the 3D view
  (ours now too).
- **8:13's roof collapse** (the truce kobold at 8,12, 0x9B78; check 42's start jumped to 6,12 E, three Ups, REFUSE):
  THE KOBOLD RETREATS, THEN STRIKES THE WALL. (press), THE ROOF COLLAPSES. with DAMAGE (two pages), then the kobold's
  figure (SPRITE_START 0, 0, 0: one small frame, then close up), BEFORE YOU RECOVER, KOBOLDS ARRIVE. types, A BATTLE
  BEGINS..., the fight. **Through the text the place line stays blank and row 24 keeps PRESS <ENTER>/<RETURN> TO
  CONTINUE** (GAME.OVR 0x37CD draws it, nothing clears it). Ours showed the place line again (the VM cleared
  `place_blank` when it first met the COMBAT, before waiting for the text to type) and an empty row 24. Fixed:
  `place_blank` and `row24_left` clear when the fight or NEW_ECL really starts; main draws `row24_left` while the
  script runs with no menu. Not changed: the one small frame before the close-up (as 6:1's, chat 115).
- **Check 452 (8:13, the truce kobold, AGREE, FOLLOW, NO):** the escorted walk by CALL 0x2C90 and DELAY (8,12 to 12,9),
  THE KOBOLD PAUSES, IDLY TAPS THE WALL (press), the boulder's YES/NO, NO: THE KOBOLD DISAPPEARS BEYOND THE BOULDER.
  (0x4A03 = 1). In the original the first Enter at the tap's press is lost: the keys give two (an Enter at YES/NO does
  nothing in either game). YES leads to a wyvern (a level-1 party dies). `~/gbr/lab/data/c116/chk452`; three runs
  MATCH, the break (0x4A03 1 -> 2) DIFFERS.

## Chat 115: a place line a DAMAGE blanked stays blank; 6:1's guard after the slave pen (main path, display)

- **The place line after DAMAGE (found, fixed):** chat 114 left open what the original shows after a DAMAGE's last
  page when nothing redraws. DOSBox (lab speed 4): **4:10's fumes** (check 443's start jumped to 1,14 N with 0x4A39 =
  255, `~/gbr/lab/data/c115/sFm`; the arrival puts the party at 0,4 E; Up, Right, Up x8 to 1,12 S, Enter, Up onto
  1,13: NOXIOUS FUMES TEAR AT YOUR THROAT ..., two pages): after the last PRESS <ENTER>/<RETURN> the script stops with
  DAMAGE. in the box, the walking menu and **no place line**; a turn brings it back (1,13 E). **5:6's altar** (check
  25's keys): the blank place line stays through PRINT_CLEAR "", the swords' YES/NO and the script's end; SEARCH
  brings it back. **5:5's hedge** (check 121's keys): the script's CALL 0xC01E moves the party to 11,5 and the place
  line stays blank there; the next step attempt (Up into the next hedge) shows N 12:44 with its question. Ours showed
  the place line again after the last page. Now `EclVM.place_blank` keeps it blank until a CALL 0x2C90, a fight, a
  new area, a step or turn (a refused step too), or AREA/LOOK/ENCAMP/VIEW/CAST/SEARCH/Home/End (SEARCH seen; the others
  as chat 111's redraws, not seen here).
- **Why the hedge's step script doesn't bring it back:** the original's CALL handler (GAME.OVR 0x3A3F, 0x2C90 =
  0xAC91 + 0x7FFF) redraws only when a redraw flag is set (DS:0x84E0/E3/E5/E6/E8, then clears them); the step
  routine clears 0x84E0 after its own redraw and before the square's script (0x421E), so a step script's CALL 0x2C90
  (5:5's every plain square, 0x9C79) draws nothing. Seen with the rocks (8:13, check 87's start with 0x49FB = 1): the
  rest's CALL 0x2C90 does redraw the place line (S 11:01), with 0x49FB set too (DS:0x49F3 = 4 throughout).
  Ours' CALL 0x2C90 in the square's script right after a step leaves the blank (`step_fresh`).
- **6:1's slave pen, PUNCH MERCHANT (seen, as the original but one frame):** check 40's start, at game speed 4 in both
  (the save is at 0: ALTER SPEED first). The text types over the slave pen's picture; 0xB613 (SPRITE_OFF, PICTURE 255)
  clears the picture, so the guard's SPRITE_START 16, 2, 1 is drawn: his portrait for ~2.4 s in the original, ~2 s in
  ours, then the fight. The original shows the restored 3D view with a small figure for one frame (0.1 s at 10 fps)
  before the portrait; ours goes straight to the portrait. A BATTLE BEGINS... shows 0.1 s in the original; ours shows
  it in paced play only (`CombatScreen.paced()`; the --keys film had none). Not changed.
- **8:13's spike trap** (0x9E57: PRINT_CLEAR, DAMAGE, EXIT) has the fumes' shape: covered by the same rule, not run.

## Chat 114: DAMAGE's hit lines and HP, a farewell's name and highlight, figures after a picture (main path, display)

- **Jeremy's answers (07:33), main's items:** (g) **P104 built (QoL):** a script text's pauses (its typing time, a DELAY
  after it, BOTH SIDES WAIT.) run at a fixed reading pace, the original's at game speed 4 (`TEXT_SPEED`), whatever
  SETTINGS says; a DELAY with no text before it keeps the game speed. (f) **P106: as the original.** His sessions
  (17:36, 17:49; copied to `.lab/stuck/jeremy_run_2026-11-22/p106_*.gbrrec`) ran at game speed 1 in 1:18; there THE
  MONSTERS STAND READY is the distance-0 text, and WAIT at distance 0 only prints BOTH SIDES WAIT. and asks again
  (chat 107, check 417, DOSBox). The original shows it only while it types; ours held it 0.2 s at speed 1. With
  P104 it stays up 1.5 s (`vid/bw1.mp4`, speed 1).
- **Spot-checks of chat 113's waits (DOSBox, lab speed 4; `~/gbr/lab/data/c114/g`):** all match. Genheeris (5:7,
  check 371's start: GOOD. types in 0.28 s, he joins the list at 0.40 s); 1:18's Ilmater temple (check 439's start:
  the woman's picture stays while 'YOU CAN REST HERE ...' types, then PICTURE 255 brings the view back, `jsheet.png`);
  1:18's overhear event (check 424's start, tpseed 7171000a: the far orc steps up once AS YOU MOVE YOU OVERHEAR SOME
  has typed, becomes the picture after ORCS SAY, `osheet.png`; ours `vid/ov1.mp4`). Ours prints a text whole and
  waits its typing time (by design), so these compare when the screen changes, not letter by letter.
- **DAMAGE after a text (found, fixed):** 8:13's rocks on an interrupted rest (check 87's start, tpseed 61610001):
  KOBOLDS APPEAR AND BOMBARD YOU WITH ROCKS. types with the HP column as it was, then the hit lines; ours showed the
  hit lines and the HP at once (`ksheet.png`; ours `vid/rk1.mp4`). DAMAGE now waits for the text (`_wait_typing`).
  The hedge's DAMAGE (5:5, check 121) runs in the square's on-move entry, where the original prints at once: no wait.
- **DAMAGE's pages show the HP as they stood (found, fixed):** the original redraws the HP column after each hit, so
  page 1 (RHIANNON and THRENDER GRONE hit) shows BROTHER SEAN 10 and PHINEAS 4; page 2 their hits. Ours showed every
  member's end HP on page 1. Each page keeps the party's HP and status (`_party_snap`, `_show_page`); the last page
  the end values (ours after the fix `vid/rk2.mp4`). End states unchanged.
- **DAMAGE's colours and the place line (found, fixed):** the same pages in the original print the hit lines in
  white under the script's green text, the printer's PRESS ANY KEY TO CONTINUE in colour 13 (PRESS <ENTER>/<RETURN>
  stays white), and the place line is blank from the first hit until the script's CALL 0x2C90 redraws the view
  (`msheet.png`); ours had green lines, a white PRESS ANY KEY and the place line up. Ours now: a page keeps its
  first hit row (`white_from`, drawn white over the text box), colour 13 for PRESS ANY KEY, no place line while a
  page with hits waits for its key (`damage_page`); ours after the fix `vid/rk4.mp4`. After the last page ours
  shows the place line again at once (the rocks redraw right after; a DAMAGE with no redraw after it: not seen).
- **DAMAGE's last prompt stays on row 24 (found, fixed):** 5:4's kitchen (check 60's keys: TALK twice, the
  boiling oil misses): the original shows the empty page with PRESS <ENTER>/<RETURN> TO CONTINUE, and after the key
  the script's WHAT DO YOU DO? vertical menu comes up with that line still on row 24 (`xsheet.png`; the first
  visit's menu, after the script's own press menu, has row 24 clear). Ours cleared it. Ours now keeps it under a
  vertical menu until a horizontal menu, a question or a new script run (`row24_left`; `vid/oil2.mp4`).
- **A farewell's name and highlight (found, fixed):** 3:0's SKULLCRUSHER SPEAKS, 'I MUST GO TO MY MASTER NOW.'
  (start `data/c114/sSk` = check 369's original end jumped to 3:0 4,2 S; Down, Up, Down, Up, Up onto 4,3, event 26):
  the original types it with SKULLCRUSHER in the list and THRENDER GRONE lit, then drops him and types HE LEAVES.
  (`ssheet.png`). Ours waited (chat 113) but blanked his name at the script's WRITE_MEM 0, [6B00] (an empty row
  with AC 8, HP 39) and lit him (the script's LOAD_CHAR pick). The name now changes at the next LOAD_CHAR
  (`_blank_name`; every Pool site has one right after: 1:24 Dirten, 3:0, 5:7, 8:13 the princess); during a typing
  wait the list lights the member lit when the script started or at its last LOAD_CHAR with 0x80 (`list_lit`).
  Ours after the fix `vid/sk5.mp4`.
- **A figure after a picture in the same script (found, fixed):** 6:28's tour (check 55's start): the original
  shows no guard at the barracks (5,4 W), the watch towers (7,2 N) or the quarters (5,0 E) (`wsheet.png`,
  `tsheet.png`); ours drew sprite 16 at each (`vid/tour1.mp4`). GAME.OVR 0x7A21 (the sprite draw) skips the figure
  while DS:0x84C9 is set: PICTURE n sets it (0x15F3), PICTURE 255 clears it (0x1689), so do the script's stop
  (0xD47), COMBAT (0x24E1) and an area entry (0x7689); CALL 0x2C90 doesn't. The commandant's PICTURE 50 leaves it
  set for the whole tour. Ours: `picture_up` / `sprite_hidden` (the figure's distance still counts); ours after the
  fix `vid/tour2.mp4`. Other same-path sites by the same code, not seen: 6:1 0x9DC8 -> 0x9FE8, 3:11 0x9B97 -> 0x9BEE
  (`data/c114/picscan.py`, a rough code-order scan).
- **Not changed:** 5:7's trap door petrification (WRITE_MEM 135 to the status before the text, LOAD_CHAR with 0x80
  after it): the original would show the stone member only at the LOAD_CHAR; not seen (no seed petrifies; a reload).

## Chat 113: a dismissed or joining NPC, a script's PICTURE and its figures wait for the text before them (main path); 450, 451

- **The original's printer types a script's text before the next instruction runs** (chat 109's rule), so whatever
  the instructions after it change on screen changes only once the text has typed. Three more kinds found (DOSBox,
  lab speed 4; `~/gbr/lab/data/c113`): **(a) a member dismissed by LOAD_CHAR** (8:13's exit, DO YOU WANT TO LEAVE?
  YES with PRINCESS FATIMA, start `sPr` = check 370's end jumped to 6,14 S: her farewell types in 3.6 s with her
  still in the party list, then the overland with six; ours dropped her at the text's first character, `p2.png`,
  `vid/pr1.mp4`); **(b) a member joining by NPC_ADD** (4:2's SKULLCRUSHER, check 369's keys: GREAT! MY NAME IS
  SKULLCRUSHER... types with six in the list, he shows with the press; ours showed him with the text, `k1.png`,
  `k2.png`, `vid/sk1.mp4`); **(c) PICTURE** (2:20's patrol, check 72's start, PAY 100: THEY PAW THROUGH YOUR COINS
  AND LEAVE. types over the kobold, then the view comes back with the text up; ours changed the picture at once,
  `py1.png`, `py2.png`, `vid/pay1.mp4`); **(d) SPRITE_START** (1:18's tavern, check 74's start: YOU HAVE ENTERED A
  CROWDED TAVERN. types over the old view, then the drunk's picture, then YOU OPENED THE DOOR INTO A DRUNK BUCCANEER.;
  ours showed the drunk with both texts at once, `t1.png`, `t2.png`, `vid/tv1.mp4`). Fixed in ecl_vm.gd as NEW_ECL and
  CALL 0x2C90 already were (`_wait_typing`): LOAD_CHAR (when it dismisses), NPC_ADD, PICTURE and SPRITE_START /
  SPRITE_ADVANCE / SPRITE_OFF (the last two by the same printer rule, not filmed) wait the typing time of the text printed since the script last stopped, then
  run (films after the fix `vid/pr2.mp4`, `vid/sk2.mp4`, `vid/pay2.mp4`, `vid/tv2.mp4`). Display only (main path: every NPC that
  joins or leaves with a text: Skullcrusher, Dirten, the mystic, Genheeris, the princess; 18 PICTURE sites; 50 sprite
  sites, `scan.py SPRITE_START SPRITE_ADVANCE SPRITE_OFF`).
  ROB after a text (check 72's SURRENDER) changes nothing on screen in the original (the AC column stays): no wait.
- **5:5's YOU GO UPSTAIRS. (NEW_ECL 7) and 5:7's stairs down (NEW_ECL 5), seen in DOSBox:** match. The text types in
  0.63 s over the stepped square's view (place line "E 10:57": 5:5's init hides the square), then 5:7's arrival
  asks at once DO YOU WANT TO GO DOWN THESE STAIRS? (5,7 E is the stairs to 11,7; a step into 5,7's wall from W asks
  for the way down to 5:5 13,15). A step onto 5:7 5,7 from the east finds the secret door first (no question); a
  blocked step runs the square's script again. **Check 450** (start `sUp` = check 58's start jumped to 5:7 6,7 W;
  Up, Up (the secret door), Enter, Up (the question), Y (5:5 13,15 W), Right, Right, Up (YOU GO UPSTAIRS.: 5:7 5,7 E,
  the question again), N (the secret door to the left), Enter; F2). Break of the square DIFFERS; three runs MATCH.
- **Check 451** (start `sPr`; Up, Up, DO YOU WANT TO LEAVE? Y: the princess's farewell, the overland 26,0 S, F2;
  the end has six members). Break of cell 0x4A01 DIFFERS; three runs MATCH.
- **Seen, not changed (artificial starts only):** a jump save's wall set stays the old area's in the original (5:7's
  init loads no deco: wood from 2:20) where ours draws the area's own; check 72's start (2:20 saved with the init still
  to run) keeps "14,5 S" on the place line through the first step's patrol in the original, ours shows 3,4 S.
- **Lead's question (3:14's drainer):** none. Every fixed and table LOAD_MON in ECL1-8 read: drainers only in 2:15,
  4:2 and 4:10; MON3CHA has no drainer at all. The route table's "spectre on the way out" (row 14, `library2` ->
  `kovel`) was the library's spectre (2:15). Poolrad Inbox line.

## Chat 112: a fled fight's results page and treasure menu (main path); 4:2's chased-out confirmed; 447-449

- **4:2's YOU ARE CHASED OUT INTO THE STREETS, confirmed in DOSBox** (chat 111's open item). The courtyard's way out is
  south past the bottom-left wall's corner (the way the party came in): a member who steps off the field there gets
  FLEE: YES NO. A member slower than the hobgoblins (BROTHER SEAN, splint mail, movement 6) gets ESCAPE IS BLOCKED at
  every try; with the armour dropped (movement 12) he gets away. Start `~/gbr/lab/data/c112/sCo2` (chat 111's strong
  camp save `sCoG`, the courtyard's LOAD_MONs cut, SEAN's splint mail dropped in camp; 4,11 N), `autoflee.py` (each
  member: MOVE, down-right then down to the edge, Y), `runflee.sh` (tpseed 11111111; end `oFl`, keys `fkeys.txt`).
- **The original after a fled fight (two runs, one with an item dropped on the field):** THE PARTY HAS FLED. / EACH
  CHARACTER RECEIVES 0 / EXPERIENCE POINTS. on the results page (PRESS <ENTER>/<RETURN> TO CONTINUE), then the
  treasure menu VIEW POOL EXIT with the chest and nothing to take (the dropped splint mail wasn't in it), then at
  EXIT the script (0x6DC7 = 129): YOU ARE CHASED OUT INTO THE STREETS. over the courtyard's view with "4,10 N" on the
  place line and the walking menu at once; the script has moved the party to 4,2 (or 12,2, a d2) with no redraw
  (chat 110's rule): ENCAMP shows 4,2 N. **Ours went from THE PARTY HAS FLED straight to the script** (no results
  page, no treasure menu): fixed in main.gd (`_fled`: `_after_fight` with no spoils, the treasure's EXIT ends the
  fight with 129). Filmed in ours after the fix (scratch copy with the dev flee shortcut, `vid/fl.png`): the same
  pages and the chased-out text over the courtyard at 4,10 N; ENCAMP 12,2. (Main path: every fled fight.)
  **Assumed, not seen:** a flee after some monsters fell still gives 0 experience and an empty pile.
- **No check:** ours' fight from the same keys drifts (the original's keys were chosen from its screen each turn);
  a flee check needs the fight tools (Combat's), not a key list.
- **447-449 (2:20 the Slums' fights; all matched at once):** check 45's start jumped beside each room; every room's
  door is locked (BASH opens it at the first try in both). **447** the goblin instructor (10,2 N, Up, Up, B: A
  HEALTHY-LOOKING GOBLIN IS INSTRUCTING ..., the press, the fight on QUICK: 109 XP each, the six end with the same
  HP in both (PHINEAS 0), SHARE, the loot is armour and short swords: EXIT, THERE IS STILL TREASURE LEFT: NO; 10,1 N
  11:04, 0x4ACB = 255). **448** the monster leaders (0,8 N with 0x4ACF = 255 so the guard room passes; the party at
  200 HP and AC -10, as mksave's `strong`: the shipped party falls there): B, through the guard room, Right, Up: YOU
  INTRUDE ON A GATHERING OF MONSTER LEADERS., the fight on QUICK (63 XP each), SHARE, the loot left; 1,5 E 11:10,
  0x4AD0 = 255. **449** YOU HAVE ALERTED THE GUARDS (the same party at 2,11 E, B; 33 monsters, 65 XP each); 3,11 E
  11:08, 0x4AD8 = 255. Breaks of each cell DIFFER; three runs MATCH. F2 saves only in walk mode (the original saved
  in camp; statediff doesn't mind). **Not made:** the guard room itself (event 13: 34 monsters, 19 rounds, 6.5 minutes
  in ours on QUICK: too long for the gate).

## Chat 111: the walking menu after a script's move; LOOK empties the text; SEARCH kept in a save (main path); 446

- **Chat 110's assumption, checked in DOSBox (4:10's tower, DO YOU LEAVE? YES, one fresh run per key from a camp save
  at 15,5 S, `~/gbr/lab/data/c111/sTwG`, `tow2.sh`): not every walking-menu word redraws the view.** AREA (the map, then
  14,6 W at the second A), LOOK, ENCAMP and VIEW (at their EXIT), and a CAST that opens the spell list (BROTHER SEAN,
  EXIT) redraw the whole screen on the real square. **SEARCH (both presses), Home/End (the selected member) and a CAST
  by a member with no spell list (THRENDER) redraw only the place line** ("14,6 W 11:44 SEARCH"): the tower door
  stays in the view, and DO YOU LEAVE? stays in the box (the no-spell CAST empties the box). A key that is no menu
  word (X) changes nothing. Ours redrew the view at all six words: fixed in main.gd (`_stale_line_done`). Filmed
  in ours after the fix: SEARCH and End keep the door with 14,6 W; LOOK shows the corridor. (Main path, display.)
- **LOOK empties the text box even when the square's script prints nothing** (DOSBox: the tower above, LOOK at 14,6:
  DO YOU LEAVE? gone; 2:20's storage room, YOU HAVE ENTERED A SMALL STORAGE ROOM. gone at LOOK, 11:07). Ours kept
  the tower's question after LOOK (the box only changes when a script prints); now LOOK clears it. (Main path,
  display.)
- **SEARCH carries over in a save** (cell 0x6DCA is in SAVGAM): check 441's end, saved while searching, loads in the
  original with SEARCH on the place line and 1-minute steps after S turns it off; ours loaded with SEARCH off (S
  turned it on, 10-minute steps: check 446 DIFFERED on d674ceb by two hours). Fixed in `load_original_save`.
  (Main path: any save made while searching.)
- **446** (4:21 Sokal Keep, from check 441's original end at 11,11 S, SEARCH on, in slot G: `~/gbr/lab/data/c111/s446`):
  S (off), the stable at 13,10 (UNWHOLESOME MOLD AND FUNGI ...), the undead patrol at 11,10 (event 3's 1-in-5:
  PARLAY, NICE, SAMOSUD: THE UNDEAD LEAVE.), the empty hall at 8,5, west to 6,2, S (on), pacing the barracks (event
  7: with SEARCH on each step rolls 1-in-10; the haunts' text at 0xA3D2 is dead code, jumped over): BENEATH A
  FLOORBOARD ... JOURNAL AS ENTRY 3., DO YOU TAKE THE GEMS? YES (208 XP each), SHARE, EXIT; 6,2 E 13:16, 0x4A29 =
  255. Break 0x4A29 255 -> 0 DIFFERS; three runs MATCH; texts compared by hand. The fungus room (event 5, 2,8) is
  reachable only through the insects' room (event 8, a fight): not made.
- **Not confirmed: 4:2's YOU ARE CHASED OUT INTO THE STREETS** (0x9CDD, after the courtyard's COMBAT with 0x6DC7 =
  129, the party fled). It needs the whole party to run off the combat map: a strong party (`mksave.py ... strong`,
  the courtyard's LOAD_MONs patched to one hobgoblin and one leader in a camp save, `data/c111/sCoG`) tried four
  rounds with DARKSTAR and found only walls (the courtyard's map is closed on three sides: north wall, NW diagonal).
  Ours still redraws at once there. Open.

## Chat 110: a script's move with no redraw (main path, display); 441-443; the coach's replay partings

- **A script that moves the party by writing its square or facing, with no redraw after it, leaves the old square on
  screen (main path, display; fixed in main.gd, ecl_vm.gd's `view_redrawn`).** DOSBox, 4:10 Valhingen's tower (check
  443: check 64's start, 47 steps to 15,6 S): YOU STAND BEFORE A HUGE TOWER..., the warning voices, DO YOU LEAVE? YES:
  0xA20D writes 0xC04B = 14 and 0xC04D = 3 and exits. The original keeps the tower door in the view and "15,6 S 11:30"
  on the place line (8 s and more), DO YOU LEAVE? still up; Left then shows 14,6 S (the turn from W), Right 14,6 W,
  Up 13,6 W 11:31 (the text gone). Ours redrew at once (14,6 W, the wall ahead). Now a position write that no CALL
  0x2C90, NEW_ECL, LOAD_AREA_MAP / LOAD_AREA_DECO, PICTURE or COMBAT follows in the script (and not in an init) keeps
  the drawn view and place line until the party turns or steps (or takes another walking-menu word: assumed, not
  seen); the party's square itself moves at once (saves, LOOK, the automap). Filmed in ours after the fix: 15,6 S and
  the door after YES, 14,6 S / W at the turns, 13,6 W at the step. The scan of every block for writes to 0xC04B-D
  (`data/c110` notes): nearly all go on to CALL 0x2C90 (5:5's and the others' "put back, turned round", the Slums'
  booth, Rolf's tour) and are unchanged; the plain-write sites are the tower and 4:2's YOU ARE CHASED OUT INTO THE
  STREETS (0x9CDD, after a COMBAT: left as it was, not seen in DOSBox).
- **441** (4:21 Sokal Keep's smithy, from check 429's original end at 12,0 W): the route by the illusionary wall and
  the armory to 14,5, 14,6 (A BROKEN HEARTH AND BELLOWS..., the smithy's counter 0x4A0E = 1), SEARCH on, 15,6: the
  hammer (DO YOU TAKE IT? YES, the treasure page, TAKE, TAKE, EXIT; 0x4A28 = 255), back to 14,6 (2), 14,7: THE
  CROAKING RISES IN VOLUME. COMBAT WAIT FLEE ADVANCE (the third smithy step; both games' menu the same), FLEE: the
  random spot 11,11 S 12:18. Break 0x4A28 255 -> 0 DIFFERS.
- **442** (2:20 the Slums, check 45's start jumped to 1,1 N): 1,0, 0,0: YOU HAVE STUMBLED INTO A TREASURE ROOM. (typed
  before the treasure page, chat 108's rule), 1173 XP each, SHARE, TAKE the 20 arrows and the short bow, EXIT; back
  east to 3,0 and south: YOU HAVE ENTERED A SMALL STORAGE ROOM. (0x4A0F = 255) at 11:02. Break 0x4AD6 DIFFERS. The
  Slums' other two text-before-fight sites (the arguing orcs 0x9E2A, the grain sack 0xB077) stop at PRESS RETURN
  before their COMBAT: no typing wait there.
- **443** (4:10 the tower, above): ends 14,6 W 11:30; break (the original's x 14 -> 15) DIFFERS.
- **444** (2:20 the arguing orcs, check 45's start jumped to 14,1 W): 13,1: SEVERAL ORCS ARE ARGUING OVER SOME PAPERS.,
  the press, the fight on QUICK (won, 77 XP each), the pile: SHARE, TAKE the clerical scroll, EXIT; 0x4ACA = 255 at
  13,1 W 11:00. Break 0x4ACA DIFFERS.
- **445** (4:10 the mystic, check 367's start and walk): SEND HIM AWAY: 'THEN DIE YOU SCUM,' THE MAN SPITS. (typed
  before the fight), the fight on QUICK (217 XP each), SHARE, TAKE the ring, EXIT; 0x4A42 = 255 at 8,9 S 11:14. Break
  0x4A42 -> 3 DIFFERS.
- **Not made:** the Slums' grain sack (0xB05C at 0,14): its trolls and ogres destroyed every party tried on QUICK in
  DOSBox (check 45's, 327's and 64's, each jumped to 0,13 S): THE END, no save to compare. Its text and press were
  seen in DOSBox only.
- **The coach's (4), Jeremy's 14:03 and 14:17 replays: replay faults, not differences.** Replayed at their recorded
  times at real speed on his build b865613 (`data/c110/trep.sh`, windowed): the 14:03 session's SHARE runs (the
  treasure menu takes S 1.2 s after the Enter) and its F2 save is byte-identical to the quick save his 14:17 session
  starts from; the 14:17 session goes through the arms shop's typed amounts (288, 6, 1, 88, 4, 2), APPRAISE and EXIT
  as he did, then on to the training hall, and its 566 combat lines (8 fights) match his game log line for line to the
  session's end. The coach's replays ran with `GBR_TSCALE` 2, 6 and 11 (the engine and the keys sped up together): a
  key that lands in a typing or results wait at a different moment is taken differently there.

## Chat 109: script runes (main path, display); 440 (4:21 the dead elf); RECORD MY GAME's replays

- **None of Pool's rune texts was ever seen in ours (main path, display; fixed in ecl_vm.gd and main.gd).**
  PRINT_RUNES sites: 4:21's dead elf (SEARCH: the scroll), 5:3 Cadorna's gate password, 5:4 the gnoll's paper and the
  giants' list (PARLAY: TODAY'S PASSWORD IS, THE GATE PASSWORD IS), 7:23 the dwarvish sign; all five put the runes up between LOAD_AREA_MAP 255,16,255 and
  LOAD_AREA_MAP 255,2,255, then a press. DOSBox: (a) 5:4 (check 60's start, KILL THE OVERSEER): "YOU LOOK AT THE
  WRITING..." on row 17 and the six dwarvish runes (codes 0x8A 0x80 0x87 0x7C 0x81 0x79) on row 18 from column 1, white,
  under PRESS BUTTON OR <RETURN>; the 3D view untouched; (b) 4:21 the elf, SEARCH (vertical menu: End): CLEAR_BOX empties
  the whole view window (no inner frame) and the three rune lines stand at screen (16, 40), (8, 56), (8, 72) beside
  "...THE LAST PART IS EATEN AWAY." and its press; after the press the view is its inner frame, black, until the party
  turns or steps. The glyph for code c is glyph c + 1 of 8X8D1 block 201 (all 34 glyphs of the elf's lines and the
  paper's six pixel-exact against the captures); drawn at once (the elf's "...THE LAST PART" starts typing 0.24 s
  after the Enter). Ours drew a page in the 3D view's square, each glyph one off, 12 pixels a line, and cleared it at
  LOAD_AREA_MAP mode 2, before the press: never on screen (ours' window filmed: the skeleton picture throughout). Now:
  runes print where the text cursor is (inline in the text box) unless a CLEAR_BOX came first (then into the view
  window); that page stays until the press is answered, then the empty view until a turn or step. Seen in ours' window
  after the fix: pixel-exact against both captures (text rows 17-19 of the paper; the elf's three lines). Check 440
  guards the elf's script (state only: SEARCH, LEAVE, ATTACK 0x4A00 = 255, the remains; the runes change no state).
- **A text before NEW_ECL or CALL 0x2C90 types first (main path, display/timing; ecl_vm.gd).** Chat 108's COMBAT
  wait, carried to the other screen changes its scan found (`scan.py`: NEW_ECL 6 sites, CALL 0x2C90 25). DOSBox, 1:18
  (check 78's start, FLEE): "THE PARTY RUNS AND ESCAPES." types in 1.02 s over the orc's picture and the old square,
  then 1.07 s the party stands at 9,4 W with the text still up (the CALL ran only after the typing: the printer is
  synchronous). Ours moved at once (text and new square together). Now ours waits the typing time with the old view
  and square (`redraw_pending`), then runs the CALL; NEW_ECL likewise (5:5's YOU GO UPSTAIRS., 6:28's escapes,
  8:13's princess: there the new block's init could print over the text at once; not seen in DOSBox: by the printer
  above). **The place line after CALL 0x2C90:** 1:18 0x9E62 writes 0x49FB = 1 (no square) after the call; the
  original's line still reads "9,4 W 10:56" until the first turn ("S 10:56"); ours read 0x49FB live and hid the square
  at once. Now the line CALL 0x2C90 drew stays until the party turns or steps (`place_drawn`). Seen in ours' window
  (vid/fl2.mp4): the orc and "THE PARTY RUNS AND ESCAPES." about 1 s, then 9,4 W, S after Left.
- **Check 440 in the gate** (`~/gbr/lab/data/c109/chk440`, start chat 108's `s426`; break 0x4A00 255 -> 0 DIFFERS;
  three runs MATCH): DIFFCHECKS 437/437.
- **RECORD MY GAME's replays (the Lead's question).** Jeremy's 21:42 session (quick-save start, 2093 keys, 34
  minutes; build 0.1.6 = b865613) replayed key by key (`--keys`, as chat 108 did) parts at 1:18 8,10 on his own build
  as on main (a random hobgoblin question meets his walking keys; then camp): a key-by-key replay acts on every key,
  where his game dropped or typed ahead the keys he pressed while a text was up. Replayed at the recorded times
  (`timed=`, windowed, `--anim`) on b865613 it follows his play: Podol, the Slums, the inn, the clerk's rewards and
  commissions, the hidden temple's YES at 1:18 1,15 (P110), on to the frogs at 4:2 (P112). On main the same timed
  replay parts 6 s in at the auction: chat 107's typing-time wait shows a text his build never showed, so his keys
  land on other screens. So recordings replay on the build they were made on, timed; not on a later build whose text
  pacing changed. `tools/lab/treplay.sh` now takes quick-save sessions too (it assumed a slot start), and a timed
  replay prints where each key finds the game ("   at ...").

## Chat 108: Sokal Keep (4:21) and the Slums (2:20) on the main path; 426-439; a text before a fight or treasure (432)

- **A text printed just before a fight, a treasure, a shop or a temple was never seen (main path, display/timing;
  fixed in ecl_vm.gd).** The original's printer types a script's text before the next instruction runs (START.EXE
  0x7782, game speed x 10 ms a character), so a COMBAT right after a PRINT opens its screen only once the text has
  typed. DOSBox, 4:10 the knight's gifts (8,2, 0xACBC "FROM THE MAGICALLY-LIT TOMB ... BEFORE THE PARTY.", then
  TREASURE and COMBAT): the text types for about 4.5 s at speed 4, then THE PARTY HAS FOUND TREASURE!; 4:10 9,1's
  brass doors ("SHADOWY FORMS FLOW FROM BETWEEN THE DOORS AND ATTACK.", 52 characters): typed in about 2.1 s, then A
  BATTLE BEGINS... Ours went to the treasure screen at once (ours' window recorded at 2 fps: never a frame with the
  text) and showed a fight's text only for A BATTLE BEGINS' 0.2 s. Ours' COMBAT now waits the typing time of the text
  printed since the script last stopped, as chat 107's PRINT_CLEAR (`typing_wait`); seen in ours' window: the
  knight's text up about 4 s. 78 COMBATs in Pool's scripts follow a PRINT with no stop between (3:14's treasures,
  1:24's orcs, 6:1's waves, the wilderness ambushes). Not in the rest entry. Check 432 guards the knight's gifts
  (check 12's start with 0x4A18 = 1: the coffin, then 12,1 -> 9,1 (the panel's text) -> 8,2; TAKE four, EXIT, NO).

- **2:20 the Slums, Ohlo's potion and two shops (434-438), all matching:** 434 a jump save to 14,10 W (check 45's
  start): the door LOCKED, BASH (opens with tpseed 11111111), the small man: TALK, NICE, ACCEPT THE COMMISSION, OHLO's
  text, PRESS, YOU GO BACK OUT THE DOOR. (0x4A04 = 250); 435 a jump save to 14,12 E in the rope guild (its text; the
  place line without the square, 0x49FB = 1): the booth, SPEAK, OHLO: the package (0x4A81 = 250, without the
  commission); 436 435's original end jumped to 14,10 W: BASH, YOU HAVE DONE WELL, GIVE: the potion's text (up while
  it types, then the treasure: 558 XP each, a MAGIC USER SCROLL, 150 platinum: TAKE ITEMS, SHARE, EXIT), 0x4ABB + 1;
  437 a jump save to 3,4 S: the fortune teller, PAY (no money taken), the reading by 0x4A80, LEAVE: YOU LEAVE THE
  SHOP. (typed, then cleared by the step's PRINT_CLEAR ""); 438 437's original end walked to 2,7: the hemp market,
  two DELAYs, RANDOM 2: the temple rumour.
- **1:18 Podol Plaza's hidden temple of Ilmater, NO (439; P110):** check 51's start jumped to 1,14 S, the approach menu's DISGUISE, 1,15: A YOUNG WOMAN COMES FORWARD ... ARE YOU IN NEED OF HEALING?, NO: 'YOU CAN REST HERE AS LONG AS YOU WISH.' SHE THEN LEAVES. (0x4A1A = 4), no temple, in DOSBox and ours alike.
- **4:10's arrival scene (THE SKY DARKENS. ..., PRESS, UNTIL AN EXPLOSION OF LIGHTNING ...) matches by eye, but no
  check:** the init copies ECL 0xC059 into 0x4A16 (and back on leaving, 0x992B). The original's variable read
  (GAME.OVR 0x82DF) maps 0xC04B-0xC04F only; 0xC059 (offset 0xE) has a compare and no branch, so it returns an
  uninitialized local (140 from check 45's start jumped in; ours 0). Nothing reads 0x4A16 but that write back, and a
  write to 0xC059 goes nowhere either: no effect in play, but a check there can't match.

Sokal Keep had one check (45, the boat back). Six more, each against DOSBox (tpseed 11111111, the shipped party with
DIRTEN from check 45's start), all matching ours at once: no difference there.
- **426:** check 45's start jumped into the keep (its init puts the party at 8,14 N, THE BOAT DISEMBARKS ...; 0x4AD7
  = 255, the orcs and hobgoblins of the hall already beaten), the gate's text, an undead patrol at 10,11 (A PACK OF
  UNDEAD SUDDENLY APPEARS., PARLAY NICE, the word SHESTNI: THE UNDEAD LEAVE., 0x4A19 = 1), the empty hall, the chapel,
  Ferran Martinez at 8,10 (A PALE FORM RISES BEFORE YOU., PARLAY, LUX, TELL THE TRUTH?: his three texts, 0x4A26 =
  255, 0x4AA7 = 254). Rows as the original's ("KEEP.TO" and "FREED," at the 38th column).
- **427 / 428:** the same to Ferran, then LIE? ('YOU LIE,' ..., 0x4A01 = 255) and a wrong word (THE OUTLINE OF A
  SAD-FACED MAN WAVERS AND FADES AWAY., 0x4A13 = 255: Ferran gone for good).
- **429:** 426's original end: through the armory (its text), the illusionary wall at 15,1 (PRINT_CLEAR, then PRINT
  THERE IS A GLOW ...), the stands' text, the equipment (YES, 333 XP each, TAKE the four items, EXIT; 0x4A21 = 255).
- **430:** 427's original end (Ferran's lie leaves 0x4A26 at 0): the barracks' text at 6,2, the haunts on the fourth
  barracks square (A MIST RISES ...; the menu at distance 2 has ADVANCE, one ADVANCE gives PARLAY), LUX: two texts,
  the floorboard (journal entry 3), the gems (208 XP each, SHARE, EXIT; 0x4A27, 0x4A29 = 255).
- **431:** 430's original end, walked to 5,7: a patrol while 0x4A19 = 1: AN UNDEAD PATROL CONFRONTS YOU. DO YOU GIVE
  THE PASSWORD?, YES: THE UNDEAD LEAVE.
- **Seen:** a key typed while a step's text types (the chapel at speed 4, about 6 s) is acted on when it has typed,
  as ours' P90 rule; ours shows the text at once (kept: Jeremy, 2026-11-16). Not covered: the smithy's frogs (a fight
  on the third smithy square) and the hammer (SEARCH at 15,6 behind them), the insects at 2,11, the patrol's wrong
  word (a fight), the elf's runes (SEARCH at 6,13).

## Chat 107: WAIT in an encounter (P106), a figure starting at distance 0 (P102), a text's typing time (P104, the auction's wand); 417-425

- **WAIT on COMBAT WAIT FLEE PARLAY (P106; main path, display; fixed in ecl_vm.gd).** DOSBox, 1:18 Podol Plaza
  (check 417's start, tpseed 61610002, a random encounter at distance 2): each WAIT closes in a square (STAND READY
  at distance 2: its own text is empty, so the next one round shows; PREPARE at 1; STAND READY and PARLAY at 0), as
  in ours. At distance 0 the original types BOTH SIDES WAIT. (about 0.2 s at speed 4), then types the menu's text
  again; ours replaced it at once, so it never showed: WAIT looked dead. Ours now holds BOTH SIDES WAIT. for one
  script delay, then shows the menu again (`_enc_waited`). Check 417 guards the path.
- **A SPRITE_START at distance 0 is the picture at once (P102; main path, display: 74 STARTs at distance 0 in
  Pool's scripts; fixed in ecl_vm.gd).** START (GAME.OVR 0x1188) and ADVANCE (0x158C) draw through the same far
  call with the distance, and at 0 it draws the picture (chat 40: ADVANCE to 0). DOSBox, 2:15's mad man (11,12 W,
  START 15, 0, 25): picture 25 with his text, through IGNORE's two DELAYs; ours drew figure 15's nearest frame
  until a DELAY ended, so IGNORE flashed the picture up (Jeremy: "a portrait seemed to flash up"). The rest of P102
  is the script: insist NO goes back to PARLAY (2:15 0xA9BE GOTO 0xA8F0), invite NO to the encounter menu.
- **A script's text before a DELAY was up a fraction of the original's time (P104; main path, display; fixed in
  ecl_vm.gd / main.gd).** The original types a script's text at game speed x 10 ms a character (START.EXE 0x7782,
  while DS:0x4A00 is set), then DELAY waits speed x 225 ms (0x709:0xDBE reads DS:0x49E2, the game speed; a script's
  write to cell 0x49FC, as 2:15's 0x9948 does, doesn't change it). DOSBox, 2:15's PHILOSOPHY stacks with SEARCH
  on: "YOU FIND WORKS ON NATURAL PHILOSOPHY ... VERY BORING." (104 characters) types in 3.7 s and stays 0.9 s at
  speed 4; at speed 1 (Jeremy's), 1.0 s and 0.2 s, then the script clears it. Ours printed at once and waited only
  the 0.225 s. `_script_delay` now adds the typing time of the characters PRINTed since the script last stopped
  (`EclVM.delay_chars`). Lab note: a `timed=` replay of an older recording may drift where a key fell inside a
  DELAY. Check 418 guards the stacks' roll. Mendor's library meets random monsters only in the garden (event 1,
  0x9BAF: RANDOM 25 <= 6 per step, while 0x4A32 <= 7); its rest has none (0x6DD2 = 0).
- **A text cleared by the next PRINT_CLEAR with no stop between was never seen (main path, display; fixed in
  ecl_vm.gd / main.gd).** DOSBox, 1:18 Podol Plaza's auction, MOVE IN CLOSER (check 425): 0xA713 PRINT_CLEARs "YOU
  NOW SEE THE WAND ISN'T A MAJOR ARTIFACT, IT'S ONLY A WAND OF FEAR!" and GOTOs 0xA38A, whose PRINT_CLEAR replaces it:
  the original types it (2.2 s at speed 4) and then the next text; ours replaced it at once. A PRINT_CLEAR over text
  the script printed since it last stopped now waits that text's typing time (speed x 10 ms a character, no DELAY of
  its own; `EclVM.typing_wait`), then clears (not in the rest entry; blank texts don't count). Seen in ours' window
  (ffmpeg on :98, `~/gbr/lab/data/c107/vid.sh`).
- **More of the main path checked, all matching (419-425):** 3:8 the clerk's remaining paths (Bivant's cost, the
  library's and Cadorna's rewards, THE PARTY HAS FOUND TREASURE! pages as in DOSBox), 1:18 the auction (STAND AND
  LISTEN / LISTEN TO COMMENTS / WAIT FOR WINNER; MAKE A BID / LOOK FOR THE MAN; MOVE IN CLOSER / TRY TO LEAVE) and
  the overhear event, 8:29 the bandits' treasure after Norris and an eight-hour rest in the hideout. Six texts
  `origwrap.txt` lists (1:18 0xA2B4, 0xA38A, 0xA49C, 0xA637, 0xA79F; 2:15 0xA7B8) seen in DOSBox: the original's rows
  are the model's.

## Chat 106: the printer's rows (START.EXE 0x77F8); P97's picture at TRADE TO?; the clerk's rewards (410-411)

- **The original printer's rows (a difference, main path: every text; fixed in main's files).** DOSBox: Rolf's
  tour (3:0 0xB2F6) shows "TO THE CITY'S MOST IMPORTANT BUILDING." with the closing quote alone on the next row,
  the clerk's Sokal Keep reward "...HERE IS YOUR REWARD." the same; ours moved "BUILDING.'" whole. START.EXE
  0x77F8 (the printer; Pascal string, 1-based, L its length) cuts the string into chunks: from i, the
  separators (DS:0xD16, a small set: `! , - . : ; ?`) while j < L, then the run of other characters while j < L
  up to a space or a separator (that one included), then after a separator the separators that follow while
  j + 1 < L. A chunk that doesn't fit (x + j - i > the right column, 38) goes whole to the next row, where spaces
  are skipped (0x77A4). So the space after a word must fit too (a word followed by a space ends at column 37 at
  most), a full stop or comma may end at 38, and a quote after a full stop is a chunk of its own. Modelled in
  `~/gbr/lab/data/c106/origwrap.py`: the same rows as seven DOSBox screens today (Rolf's first and third pages, the clerk's Sokal Keep reward,
  the clerk's entry, the Slums commission, the books, the auction); 314 of the game's 1390 PRINT_CLEAR texts
  break a row elsewhere in ours. **Fixed:** `scripts/game/print_wrap.gd` (PrintWrap.lines), used by main.gd's
  text box and ecl_vm.gd's DAMAGE box; `tools/lab/printwrap_check.gd` checks it against the model on 1615 texts
  (0 differ). Not done: a message joined from several PRINTs is laid out as one string (the original lays out
  each PRINT's string from the cursor: only a PRINT's last word at column 38 or a quote at a PRINT's end can
  differ; none in the clerk's 26 reward messages, modelled PRINT by PRINT); Combat's screens still use GameScreen.wrap (request on the board). No check (state
  only): ours' rows compared by hand (`data/c106/rolf3b.png`, `clerk2b.png`).
- **P97 (Jeremy, screen only, main path):** TRADE TO? from the treasure menu's VIEW (after Norris, 8:29) drew
  main's last view, Norris' pre-fight portrait and the time before the fight; the original keeps the treasure's
  picture and no place line. From camp VIEW, TRADE: the campfire and "... CAMPING" (ours: the walking view).
  Ready edit for Combat: `~/gbr/lab/data/c106/p97_edit.py` (character_sheet.gd, treasure_screen.gd; DIFFCHECKS
  407/407 on it).
- **410, 411 (3:8 the clerk's rewards for the first two commissions; main path; both matched at once):** 405's
  start with 0x4ABB = 254 (the Slums cleared) / 0x4AA7 = 254 (Sokal Keep taken): Left, Up onto 5,5; THE CLERK
  SPEAKS. 'YOUR CLEARING OF THE SLUM AREAS PERMITS US TO EXPAND. HERE IS YOUR REWARD.' (index 21 of the 26 in
  0x9D63's table; Sokal Keep index 1: WITH SOKAL KEEP IN OUR HANDS ...); the treasure (the tables at 0xB5ED..:
  450 experience each, 250 gold, 50 platinum, 1 jewelry / 1308 experience, 250 platinum, 3 jewelry), SHARE, EXIT;
  0x4AC1 + 1, the cell 255; then the commissions: without the Slums (410) / the Slums again (411), the books,
  Podal Plaza's auction. Breaks: 410's 0x4ABB back to 254, 411's 0x4AC1 to 0: both DIFFER. Texts compared by
  hand (the same words; the rows as above).
- **412-414 (3:8 the clerk's later rewards; main path; all matched at once):** 412: 405's start with 0x4AE7 = 254
  and the Slums paid (0x4ABB = 255): 0x9DC6's other path, 'THERE IS A REWARD FOR CLEARING THE PODAL PLAZA.' HERE IS
  YOUR REWARD.' (the original's own doubled quote), 208 experience, 250 gold and 200 platinum, then the commissions
  (Sokal Keep, the books, the auction). 413: check 327's start (the Player's p16c3 party, levels 5-7, in Kuto's Well)
  jumped to 3:8 4,5 S (`jump.py ... 4 5 S 3 8`): its Sokal Keep reward was never collected (0x4AA7 = 254), so the
  clerk pays it: 1308 experience each over real levels. 414: 413 with 0x4AC1 = 3: the fourth paid commission brings
  0xA592's briefing (0x4AC1 4 or more, 0x4AB1 not 255, PARTY_STRENGTH 19 or more, 0x4A96 not 255): PUTTING DOWN THE
  PAPERS ... VALHINGEN GRAVEYARD, THE UNDEAD ARE CROSSING THE RIVER ..., then the commissions. Breaks (0x4AE7,
  0x4AA7 back to 254; 0x4AC1 to 3) DIFFER. Texts compared by hand.
- **415 (3:8 two book rewards in one visit; matched at once):** 405's start with 0x4AAA and 0x4AAD = 254: WE FIND THESE
  DISCOURSES VALUABLE. (66 experience, 80 platinum), then THESE HISTORIES CONTAIN MUCH USEFUL INFORMATION. (91, 110
  platinum), each its own treasure (SHARE, EXIT), then the commissions (the Slums, Sokal Keep, the books). Break 0x4AAD
  back to 254 DIFFERS. Texts compared by hand.
- **416 (3:8 the clerk after Norris; main path; matched at once):** check 327's original end (the original's save after
  Norris, slot F made G with `data/c50/slot.py`) jumped to 3:8 4,5 S: Norris' reward (0x4AA6 = 254: THE COUNCIL HAS
  AWARDED A BONUS FOR YOUR ELIMINATING NORRIS THE GRAY., 1250 experience, 250 gold, 200 platinum; its last row ends
  with the quote at column 38) and Sokal Keep's (7850 experience: the jewelry's appraisal), BRAM (dead) left out.
  Break 0x4AC1 2 -> 1 DIFFERS.
- **ALTER PICS' PORTRAITS (a difference, main path for any save with it off; fixed in main.gd):** in 416's start
  (the Player's save, 0x49FF = 0: both off) the original shows the clerk's portrait; ours showed the 3D view. Off
  and on (DOSBox: ENCAMP, ALTER, PICS, P: PORTRAITS ON, saved 0x49FF = 1, the clerk again): the portrait both
  times. GAME.OVR keeps the two in DS:0x49F6 (MONSTERS) and DS:0x49F5 (PORTRAITS; the PICS menu 0x19486 labels the
  state; saved as 0x49FF, 0x1FEDB, loaded 0x1F8E9); 0x49F5 is read in one other place, the VIEW page (0x21530: with it
  set and DS:0x5376 = 3 the member's portrait is drawn, 0x3D0:0x34), and 0x49F6 by the approaching figure (0x7AF3).
  Ours had hidden every head picture with PORTRAITS off (an assumption of 2026-11-11). Fixed: main.gd draws the
  event's picture whatever PORTRAITS says. Screen only (no check); `data/c106/o416_fix.png` = the original's.

## Chat 105: keys typed while a script runs (P90); a stack's plural (P91); 395-400 in the gate

- **395-400 joined the gate** after Combat Chat 46 landed chat 104's four edits (13913f1): DIFFCHECKS 398/398.
- **P90 (main path, 2:20's loose floorboard, event 16 at 0xAC56):** no roll and no facing test: the room seen (0x4A14),
  the chest not taken (0x4A83), 0x6DCA >= 1 (SEARCH or LOOK). LOOK finds it in both games. **The difference: a key typed
  while a script prints or waits** (a step's text and its DELAY): DOSBox at speed 9 (0x49FC = 9 in a jump save from
  check 71's start, `jump.py ... 5 9 E 2 20`), L 0.3 s after the step, while "THIS LARGE R..." was still being typed on
  the old square: the LOOK runs after (11:06, the chest). Two keys: "Y L" looks, "L Y" does nothing (the screen is
  left as it was), "L L" looks once: **the last key counts**. Ours dropped every key while busy. main.gd `_type_ahead`:
  the last key typed during a DELAY or a scripted walk on the walking screen, acted on when the script ends there;
  dropped if the script stops at a menu or a page (not seen in DOSBox). Tested with timed keys (`timed=` items: Up at
  500 ms, the keys from 600 ms; all four orders as the original). No check: a check's keys wait for the engine.
  Jeremy's recording (a new game from his slot A party) couldn't be replayed key by key; his L came 1 s after his step.
- **P91 (main path, item names):** START.EXE 0x1100-0x12D1 builds the name (word 49, 48, 47; the count before). The
  stack's "s" goes on the first shown word that is (a) the only word shown, (b) word 47 after word 49 (not for type
  0x56), (c) word 48 with word 47 hidden, (d) word 49 of an item of type 0x56, or (e) any word of type 0x49 / 0x1C
  (arrows, quarrels) unless word 49 is SILVER (0xB1). Ours lacked (b)'s exception, (d) and (e): "20 ARROW +1S" for
  "20 ARROWS +1". DOSBox, DORN's items with edited records (`~/gbr/lab/data/c105/s91`, `s91b`): "20 ARROWS +1",
  "20 ARROWS QUARREL +1", "20 QUARRELS +1", "20 +1S", "20 ARROWS QUARREL", "20 QUARRELS", "20 ARROWS",
  "6 LEATHER HOLY SYMBOLS", type 0x56 "20 QUARREL +1", type 0x1C "20 SILVER QUARREL +1S", "20 SILVER +1S": ours
  (`item_names.gd`) gives all of them (`data/c105/names.gd`). Screen only.
- **401 (a fresh game's SAVE CURRENT GAME in PARTY CREATION, loaded; main path, matched at once):** check 395's keys in
  DOSBox to ZED added, SAVE CURRENT GAME, F (SAVGAMF.DAT and ZED's CHRDATF1 written, the slot's other files left);
  that save as slot G (`slot.py`): the original's LOAD comes back to the party menu with ZED, as ours' `load=G`; BEGIN
  ADVENTURING, Rolf's texts (nine Enters), 0,4 W 00:00 in 3:0. The other way (ours' creation save in the original):
  the same end state but for ZED's portrait body (0xBC: ours' MATCHED PORTRAITS addition, on by default; ORIGINAL
  starts on the first head and body) and DS bytes that differ between two of the original's own runs.
- **402 (2:20 the loose floorboard's chest; main path, the first chest a new party finds in the Slums):** check 71's
  start jumped to 5,9 E, LOOK, YES: THE PARTY HAS FOUND TREASURE, 383 experience each (class-adjusted in the records),
  TAKE, ITEMS, TAKE the SHIELD, TAKE the MAGIC USER SCROLL WITH 1 SPELL, SHARE (the 200 coins), EXIT. **A difference
  (main path, Combat's treasure_screen.gd):** taking the pile's last item goes back to the main menu (VIEW TAKE POOL
  SHARE EXIT, VIEW lit) even with coins left; ours went to TAKE: MONEY ITEMS EXIT when coins were left (Combat Chat
  16's guess; only the no-coins case had been seen). EXIT from the list still goes to TAKE: (DOSBox). Ready:
  `~/gbr/lab/data/c105/treasure_last.py` (402 matches with it). Seen, not fixed (screen only): after this LOOK's
  treasure the original's place line shows SEARCH until the next redraw (the LOOK's flag still 1 when the place line
  is drawn; the next step takes 1 minute, not searching).
- **403, 404 (the same chest's money; main path, matched once the keys used End):** 403: TAKE, MONEY (PLATINUM 200,
  GEMS 2), Enter, 50; End, Enter, 1 (a gem); EXIT, EXIT, SHARE (149 platinum over six: the first five 25, the last
  24; the gem to THRENDER GRONE), EXIT: THERE IS STILL TREASURE LEFT ... YES NO, NO. 404: POOL (SILVER 324,
  PLATINUM 211, GEMS 2), TAKE MONEY 7 silver, EXIT, EXIT, SHARE, TAKE ITEMS, TAKE the shield, EXIT (straight to the
  main menu: no money left), EXIT, NO. **In the original Down doesn't move the coin list's light** (the second TAKE
  took 1 platinum); ours' Down moved to GEMS: ours' ARROWS IN LISTS names WHO, spell and creation lists only, so this
  is put to the Lead (board): the checks use End, which both games take.
- **405, 406 (3:8 City Hall, the council clerk; main path, every new party's first commissions; no check before;
  both matched at once):** check 57's start (the jump to 4,5 S), Left, Up onto 5,5 (event 29, 0x9B91): AT YOUR ENTRY,
  THE COUNCIL CLERK ... I MUST SEE IF YOU ARE DUE A CURRENT REWARD; then THE CLERK SHUFFLES ..., the Slums, Sokal
  Keep, the books (0x4A01 = 1, 0x4A06 = 1). 406: the start with quest counters 0x4A39 = 5 and 0x4A3A = 3 (paid
  0x4A8F.. still 0): WE HAVE BEEN INFORMED YOU HAVE ELIMINATED SOME UNDEAD ..., the reward as a treasure (its
  experience page, SHARE, EXIT), then the commissions; the paid counters copied.
- **407, 408 (3:0 the proclamations at City Hall, event 26; main path, matched at once, texts compared by hand):**
  407: a jump to 4,2 S (check 46's start), a step onto 4,3: YOU ARE OUTSIDE THE CITY HALL ... (PRESS ENTER), then
  PROCLAMATIONS ARE POSTED ON THE WALLS, ... LXIV, LXXVIII, CIX, AND LIX. (0x4A13 = 1; the script asks for the wall
  ahead, 0xC04E = 11). 408: a jump straight onto 4,3 S: the first text only, no proclamations (an arrival's wall ahead
  isn't 11 yet), and none at a LOOK later (0x4A13 already 1). Ours the same in both.
- **409 (3:8 the clerk's second visit; main path, matched at once):** 405's end as slot G, Down, Up (4,5: OUTSIDE THE
  CLERK'S OFFICE, 0x4A06 = 0), Down, Up: 'BACK SO SOON? I CAN ONLY REPEAT THE EARLIER OFFERS: ', then at once THESE
  ARE ALL OF THE COMMISSIONS (the offers' counter 0x4A05 isn't reset, so none is repeated: the original's own way).
- **Gate after chat 105: DIFFCHECKS 407/407** (395-409 all in).

## Chat 104: a hireling's share after a fight; a fresh game's start; the ADD list's close; a hired NPC's VIEW and ADD (checks 393-400)

- **393 (1:18, check 67's rest fight with the hired SWORDSMAN; main path, matched at once on the state):** check 373's
  start jumped to 12,8 E (`jump.py ... 12 8 E 1 18`), ENCAMP REST eight hours, the orcs, QUICK, CONTINUE BATTLE NO:
  GAME.OVR 0x6866 (from the fight's end 0x6AD7, after the experience 0x5A47, before the results 0x5E94) takes each
  conscious hireling's (0x84 bit 7) `0x85 & 7` shares (SWORDSMAN 3, the six player characters 1 each) of every coin
  kind, gems and jewellery: 120 silver -> 39 gone, SHARE gives the 81 left to the player characters only. Ours had the
  rule (main.gd `_hirelings_take_shares`) but glued its line to THE PARTY HAS WON (a newline drawn as a glyph, cut);
  the original gives "SWORDSMAN TAKES AND HIDES HIS SHARE." its own page (row 5 + 2 x i, column 5, wrapped at 34),
  Enter, then the results. Ready for Combat: `~/gbr/lab/data/c104/hide_page.py` (treasure_screen.gd + main.gd's call).
- **394 (a difference, main path when a hireling meets a big pile; bug 21, fixed in main.gd):** 393 with PHINEAS on the
  monsters' side (record 0x10E = 1) carrying 3000 gold: the share's size is kept in a byte (0x6928 `mov [bp-7],al`):
  3000 / 8 = 375 taken as 119, SWORDSMAN hid 357, the five shared 2643 (ours took 1125). Also seen with 3000 gold
  poked into the pile (DS:0x6800; `data/c104/dswrite.py`): 231 taken. As the original with ORIGINAL'S BUGS on (every
  lab run), the whole share off (the Lead's choice: board).
- **395 (a fresh game; main path, the first thing every player does; no check before):** the start menu's PARTY
  CREATION (ours' key `create`), tpseed 11111111, CREATE (a male elf fighter, ZED), ADD, ADD, EXIT, BEGIN ADVENTURING,
  Rolf's eight texts: 0,4 W 00:00 in 3:0. Matches with add_close.py (below); everything else matched at once.
- **396 (3:11's hall):** check 103's start, REMOVE THRENDER GRONE, DROP BAKSHI, ADD THRENDER GRONE (five, no one
  waiting): the list stays open ("* THRENDER GRONE"), EXIT, BEGIN ADVENTURING. **A difference (main path, Combat's
  party_menu.gd):** Combat Chat 46's add_list.py closed the list when no one was left waiting (chat 102's guess; 374
  closed only because the party was six); 395 shows the same. Ready: `~/gbr/lab/data/c104/add_close.py` (374, 375,
  395, 396 match with it).
- **397, 398 (a hired NPC's VIEW; differences, main path, Combat's character_sheet.gd):** GAME.OVR 0x21BFE / 0x22034
  / 0x22107: TRADE (money and items) and SELL are offered only to a record with 0x84 below 0x80, 0x10D clear or status 1
  (ANIMATED): SWORDSMAN's VIEW is VIEW:ITEMS DROP EXIT, his items READY USE DROP HALVE JOIN EXIT, in a shop READY DROP
  HALVE JOIN ID EXIT. 397: camp VIEW, T, ITEMS, End (LONG BOW), T, DROP, YES; 398: the arms shop (`data/c103/s383`),
  the same with S. Ours traded and sold. Ready: `npc_trade.py`. **The sheet's "(NPC)"** (0x210CC: after the name,
  column length + 3, light green; screen only): ready `npc_tag.py`.
- **399, 400 (3:11's hall with the hired SWORDSMAN; differences, main path, Combat's party_menu.gd):** `data/c103/s387`,
  REMOVE PHINEAS (399) or SWORDSMAN (400), ADD him back, BEGIN ADVENTURING: GAME.OVR 0x1CB26-0x1CBF5 counts player
  characters (0x84 below 0x80) apart from the party: a player character joins while fewer than six, an NPC while fewer
  than eight in all, and the list closes at six player characters or eight in all. Ours counted SWORDSMAN among six and
  refused both. In `add_close.py`.
- Breaks: 393 SWORDSMAN's silver, 394 THRENDER's gold, 395 cell 0x4A00 and ZED's HP, 396 RHIANNON's HP, 397-398
  SWORDSMAN's HP, 399-400 THRENDER's HP, and starts with SWORDSMAN's 0x84 = 0 (`brk397s`-`brk400s`). Lab `~/gbr/lab/data/c104/chk393`-`chk400`.

## Chat 103: the list top and Home / End on the page (p17a6); the hall's SAVE and its empty party's LOAD; a hired NPC at the inn and at a shop's SHARE (checks 378-392)

- **p17a6, the match's last item, is the shared list top (a difference, main path; Combat's shop_screen.gd):**
  GAME.OVR's list routine 0x2D669 (overlay stub 0x3C5:0x34; stub base 0x2C8CF, entries 5 bytes from +0x20) keeps the
  page's first item in one global, DS:0x6B29, for all its 15 callers (the shop's BUY 0x6E98, the sheet's items 0x222C9,
  the magic lists 0x1A0F4-0x1A821, the hall's 0x233B0 / 0x236AF, ...), 1 only at the program's start (0xE9D8). At open
  it is lowered only when past the light (0x2D766: the BUY lights item 1, 0x7050); NEXT / PREV move it a page and keep
  the light's row (0x2D502); Home / End (0x2D594) move the light on the page and wrap on it (End past the page's last
  line or the list's end: its first line; Home above the first: its last line), never scrolling. Ours reopened every
  BUY list a line in and moved over the whole list. In p17a6 the mirror shop's PREV left the top at 0, so the arms
  shop opened at its first item and two NEXTs and 7 Ends lit 10 ARROWS; ours lit LIGHT CROSSBOW. Ready for Combat:
  `~/gbr/lab/data/c103/list_top.py` (p17a6 0 differences; p13a1, p15c5, p17a7 identical; DIFFCHECKS 373/373 on it).
- **378, 379 (3:0 the arms shop; in the gate since Combat Chat 45's 85652c1, DIFFCHECKS 388/388):** check 176's start, Up, YES, POOL, BUY, PREV (378)
  or Home (379: lights HAMMER, row 22, the top kept at 1), EXIT, BUY, NEXT, NEXT, BUY, EXIT, EXIT, NO: the original
  buys VOULGE (378, top 0) and TRIDENT (379). 378 differs on origin/main; both 3 of 3 with the fix; breaks (ARN's gold)
  differ.
- **380 (3:11 the training hall's SAVE CURRENT GAME; matched at once, main path):** check 103's start, the four steps,
  YES, End x5, REMOVE (PHINEAS), SAVE, F: the original's end is that save (five members' files: a `files` list), ours'
  F2 after BEGIN ADVENTURING. **381:** the same over a slot F holding a stale CHRDATF6 (start `data/c103/s381`): the
  original leaves the stale files, as ours. Breaks: BAKSHI's HP; 381's `files` without the stale files.
- **382 (3:0 the inn, WHO WILL PAY? with a hired NPC; matched at once, main path):** check 373's start (SWORDSMAN
  hired, 0x84 = 160) jumped to 3:0 (`jump.py ... 7 12 W 3 0`; Right, Up, Up, Up reach STAY?), YES, End x6
  (SWORDSMAN), Enter: THAT PERSON WON'T PAY. (the inn's script, ECL3 block 0 0xA1C1: 0x6BB8 >= 128), Home x6,
  Enter: THRENDER GRONE pays a platinum, camp, EXIT. A start with SWORDSMAN's 0x84 = 0 differs (ours takes the
  NOT ENOUGH PLATINUM exit), as does the usual break.
- **383 (3:0 the arms shop's POOL and SHARE with a hired NPC; matched at once, main path):** check 373's start jumped
  to 13,9 N (Right, Up, Up: the shop's question), YES, POOL, SHARE, EXIT: only the player characters pool and share
  (324 silver, 54 each; SWORDSMAN keeps his 5 silver, no share). A start with his 0x84 = 0 differs (10 differences).
- **384 (3:11 the hall with an empty party; a difference, main path; Combat Chat 45 landed `hall_load.py`, 2ecf030; 384, 385 in the gate):** check 103's
  start, the four steps, YES, REMOVE x6 (the original removes the last one too), then the menu is CREATE NEW
  CHARACTER, ADD CHARACTER TO PARTY, LOAD SAVED GAME, EXIT TO DOS (no heading), LOAD, G: slot G straight into the
  adventure (8,0 N, CAMPING on the place line), ENCAMP, SAVE F. Ours refused the last REMOVE and had no LOAD there
  (PARTY CREATION's empty hall too). With the fix 3 of 3 (break: THRENDER's HP).
- **385 (the same, the last member DROPped):** REMOVE x5, DROP, YES, ARE YOU SURE? YES (the original drops the last
  one; ours refused), then LOAD, G as 384. With the fix 3 of 3.
- **386-388, the hired SWORDSMAN (check 373's start; matched at once, main path: he is hired in 3:11, beside the
  fighters' hall):** 386 ENCAMP, VIEW, ITEMS, READY off, TRADE THRENDER GRONE's flail to him (End x6); 387 a jump save
  onto 8,0 N (`data/c103/s387`), Up (the hall's question), YES, REMOVE SWORDSMAN (the original writes SWORDSMA.CHA
  and lists him on the ADD list), BEGIN ADVENTURING; 388 the same with his experience 9000 and 2000 gold
  (`s388`): TRAIN, YES: fighter 4, HP 18 -> 19 (the d10 from tpseed 11111111), 1000 gold. Breaks: HP, level.
- **389 (the camp's ALTER, DROP of SWORDSMAN; matched at once):** check 373's start, ENCAMP, ALTER, End x6, DROP:
  SWORDSMAN WILL BE GONE / DROP FROM PARTY? YES: six left; EXIT, EXIT. Break: HP.
- **390 (3:0 the temple of Tempus, CURE LIGHT WOUNDS on SWORDSMAN; matched at once):** check 373's start with
  THRENDER GRONE's platinum 3000 and SWORDSMAN at 10 HP, jumped to 2,11 S (`data/c103/s390`; Right, Up, Up, Up: the
  priests' question), YES, POOL, End x6, HEAL, End x2, HEAL, YES (100 gp; a d8: 10 -> 11), EXIT, SHARE, EXIT, the
  retrieve question NO. Break: his HP.
- **391 (3:0 the inn, a night's REST with SWORDSMAN hurt; matched at once):** check 382's start with his HP 10
  (`data/c103/s391`) and keys, then REST, HOURS, INC x8, REST (8 hours: the clock on, no healing for anyone), EXIT.
  Break: his HP.
- **392 (3:0 the arms shop, SWORDSMAN buys; matched at once):** check 383's start, Right, Up, Up, YES, POOL, End x6
  (SWORDSMAN), BUY, BUY (HAND AXE: the pile pays, his 5 silver kept), EXIT, SHARE, EXIT. Break: his silver.
- An original's SAVGAM names its CHRDAT files (0x3208 on, 0x29 apart): a slot's files renamed by hand (F -> G) load
  with the old names; copy slots with `data/c50/slot.py`.

## Chat 102: the icon's SIZE joins the gate; every NPC_ADD site: the portrait and the control byte; a hired NPC loaded; the hall's ADD list; ALTER PICS (checks 359, 360, 367-377)

- **359, 360 in the gate** after Combat Chat 44's 3758972 (icon_size.py): 3 of 3 on origin/main; breaks (the icon size,
  2 -> 1 in the original's end) differ. DIFFCHECKS 364/364.
- **367 (4:10 Valhingen graveyard, the mystic joins; a difference, fixed, main path):** check 64's start without the
  shipped DIRTEN and with 0x4A42 = 3 (the event's counter, 3..249), tpseed 11111111: twenty steps from 12,5 N to 8,9
  (event 26, ECL4 block 10 0xAD33), three Enters, LET HIM JOIN: NPC_ADD 24, 99. The original draws his portrait as
  any NPC's (GAME.OVR 0x1F248 has no exception): LEVEL 6 MU, head 5, body 2, byte 0xAB 0xF7, 0x10E 1; ours kept the
  record's (head 0; two differences) (chat 101 had excepted 0x18, taking him for DIRTEN). Fixed in main.gd `_add_npcs`. Break: body 2 -> 3.
- **368 (3:0 the bishop's study, DIRTEN joins; matched at once, main path):** check 46's start without the shipped
  DIRTEN, 0x4A9B = 254, a jump save onto 12,5 E (the night's shop door at 13,5 is locked on the street route), then
  W, two steps onto 10,5 (event 5, ECL3 block 0 0x9EA6), two Enters, YES: NPC_ADD 107, 99, head 12, body 2.
  Break: head 12 -> 3. Start `~/gbr/lab/data/c102/s368`.
- **369-372, the other NPC_ADD sites (matched at once on the portrait, main path):** 369 4:2 the chained man, check 59's
  start with 0x4A73 = 128 (already freed): PARLAY, NICE, YES: SKULLCRUSHER (NPC_ADD 27, 100; 5, 6); 370 8:13 PRINCESS
  FATIMA (event 14 at 1,3; a jump save onto 2,3 W from check 42's start, then a camp save there: MUFFLED SOUNDS, three
  Enters, YES: NPC_ADD 104, 100; 13, 9); 371 5:7 GENHEERIS (event 7 at 2,5; a jump save onto 3,5 W from check 58's
  start with 0x4A6C bit 32: the merchant's offer at once, two Enters, YES: NPC_ADD 88, 100; 5, 2; a camp save made
  there crashes the original's load, so the jump save is the start); 372 3:11 the dueling room's partner (check 21's
  start: NO to the duel, YES to a partner, YES at 1 SHARE, NO to another: tpseed's RANDOM 250 gives SWORDSMAN,
  NPC_ADD [6E79], [6E7A]; 5, 4). Every fixed NPC_ADD site now has a check (2:15 54, 3:0 368, 3:11 372, 4:2 369,
  4:10 367, 5:7 371, 8:13 370).
- **The control byte (a difference, fixed, main path; statediff compares record 0x84 and 0x10E now):** ADD_NPC writes
  128 + operand / 2 to the record's 0x84 (0 -> 128, 99 -> 177, 100 -> 178; the hire 160); ours kept the monster
  record's 255 in all eight checks. And the scripts' 0x6BB8 read is the record's 0x84 (GAME.OVR 0x7D10), while ours
  loaded "who controls" from 0xB8 (the monster's experience value: the shipped DIRTEN 150 by chance). **373:** 372's
  end (the original's save with SWORDSMAN, 0xB8 35) with 0x4A01 and 0x4A05 cleared: off 7,2 and back, YES to the duel,
  WHO WILL DUEL? Home (THRENDER GRONE lit: wraps to SWORDSMAN), Enter: I CANNOT ARRANGE SUCH A DUEL. Ours before the
  fix made him a player character and started the duel (the run never reaches its save). Fixed in main.gd
  `_add_npcs` and party_member.gd `load_files`. Breaks: 0x84 160 -> 100 (372, 373).
- **374, 375 (the hall's ADD list; a difference, waits for Combat's file, main path):** check 103's start at 3:11's
  hall. In the original the ADD list stays open after an ADD ("* NAME", the light kept on it), the light moves over
  every entry, ADD on an added one does nothing, EXIT (or the ADD that leaves no one waiting) closes it, and a reopened
  list holds those still waiting, the first lit; ours went back to the menu after each ADD. 374: REMOVE PHINEAS (End
  x5), REMOVE DARKSTAR (lit next), ADD, End, ADD (DARKSTAR), End, ADD (PHINEAS: the list closes), BEGIN ADVENTURING;
  375: three REMOVEs, ADD PHINEAS, End, Home, ADD (nothing), EXIT, ADD, ADD (DARKSTAR), EXIT, BEGIN (BROTHER SEAN
  left waiting). Ready `~/gbr/lab/data/c102/add_list.py`; with it 3 of 3, without it ours never reaches its save.
- **376, 377 (the camp's ALTER PICS; a difference, fixed, main path):** check 142's start (3:0, 0x49FF = 0: both
  off, the labels show the state), ENCAMP, ALTER, PICS, M and P (376) or M only (377), EXIT x3. The original keeps
  PICS in ECL cell 0x49FF and its saves (2 monsters on, 1 portraits on; a new game 3); ours kept it in CampScreen's
  statics, never saved. Fixed in main.gd (`_pics_to_mem` at every save, `_pics_from` at a load). Breaks: 0x49FF -> 1.
- **DIRTEN's 0, 4:** the shipped party's (slot J's CHRDATJ7: 0xAB 0xFF); every save with him descends from it (491 in
  the labs: 0, 4, 0xFF); none from a join.

## Chat 101: character creation of more kinds, EXIT at the creation lists, the icon's SIZE, an NPC's portrait, MODIFY on a party member (checks 351-366)

All at 3:11 from check 103's start and tpseed 11111111, main path, as chat 100's 344 (the four steps, YES, REMOVE
PHINEAS, CREATE, KEEP, a name, K, EXIT, YES, ADD the new one, BEGIN ADVENTURING; ours' keys Down where the original's
steps End: `~/gbr/lab/data/c101/gen.py`); the original's ends in `~/gbr/lab/data/c101/o<n>`. **statediff now compares
each member's race, sex, class and alignment** (0x2E, 0x9E, 0x2F, 0xA0: before, a creation check saw them only through
the levels, age and abilities; the 348 gate checks unchanged). Every break of the original's end caught (`brk<n>`).
- **351-357 matched at once, 3 of 3 each:** 351 a human cleric (lawful good; spells 1-8 known), 352 a halfling thief,
  353 a female gnome fighter/thief, 354 a female dwarf fighter, 355 a half-elf cleric/fighter, 356 a female human thief
  (chaotic evil), **357 a female dwarf fighter after 5 rerolls: a raw STR of 18 kept to her limit 17, no percentile
  drawn** (found with `data/c101/aim.py`, the original's generator in python, calibrated on 351). Breaks: alignment,
  race, sex, class, race, alignment, STR 18.
- **358 (EXIT at each creation list): a difference, fixed in Combat's file (waits for it):** in the original EXIT (Esc
  or E) at the race, sex, class or alignment list goes back to the hall menu; ours stepped back to the list before. The
  check: EXIT at the sex list, E at the class list, Esc at the alignment list, Esc at the race list, then ADD PHINEAS
  back and BEGIN ADVENTURING (ours unfixed never leaves the creator). Ready `~/gbr/lab/data/c101/creator_exit.py`
  (`c101_creator_exit.diff`); with it 358 matches 3 of 3. Break: PHINEAS's max HP. **Landed (Combat Chat 44, 7fbd1e9):
  358 in the gate.** With Combat Chat 44's Home / End in the creation lists, **344-358 press End as the original** (keys
  from the original's steps: `data/c101/o2k.py`; re-sealed, 3 of 3).
- **The matched portraits (a QoL addition, on by default) are off in the gate:** the original starts every new
  character on head 1, body 1; statediff now compares the portrait and the combat icon too (0xBB-0xC6 but 0xBF).
- **359, 360 (the icon editor's SIZE): a difference, fixed in Combat's file (waits for it):** in the original SIZE opens
  SMALL KEEP EXIT (or LARGE KEEP EXIT): the word is the size to switch to, its letter switches and flips it (the other
  letter does nothing), KEEP keeps, EXIT drops; ours toggled at once. 359: check 351's creation with S, L, S, KEEP, S, L,
  KEEP, S, S, EXIT, EXIT, YES at the icon (human: large); 360: ENCAMP, ALTER, ICON on THRENDER GRONE (dwarf: small) with
  S, KEEP, S, S, KEEP, S, L, EXIT, S, L, KEEP, EXIT, YES. Ready `data/c101/icon_size.py` (`c101_icon_size.diff`); with it
  both match 3 of 3, without it both differ (icon size).
- **NPC_ADD's portrait (checks 54, 216; a difference found by the new statediff fields, fixed, main path):** the original
  draws Random(256) for byte 0xAB, one of the record's classes, the body from that class's table and the head by sex
  (GAME.OVR 0x1F248; START.EXE DS 0x8C7 heads, 0x8D7 / 0x8E1 / 0x8EB / 0x8F5 bodies; traced on MAD MAN: 11, 5); ours kept
  the record's (35, 3). `CreationRules.npc_join` from main.gd's `_add_npcs`; DIRTEN (0x18) keeps his record's 0, 4 as
  in 610 of the original's saves (how he skips it isn't read).
- **361-364 matched at once, 3 of 3 each (in the gate):** 361 the camp's ALTER ICON on THRENDER GRONE: PARTS, HEAD,
  NEXT x3, KEEP (0x0B wraps to 0), WEAPON, PREV x2, EXIT (dropped), COLOR-1 BODY NEXT x5 KEEP, HAIR PREV KEEP, COLOR-2
  LEG NEXT x2 KEEP, SHIELD PREV KEEP, EXIT, YES (break: body colours); 362 the creator's name line (16 letters typed: 15
  kept, two Backspaces, a space, Z: `ZBCDEFGHIJKLM Z`) and portrait page (HEAD x15, BODY x13: both wrap to 2; break: head
  3); 363 an elf female magic-user/thief, 364 a half-elf cleric/magic-user (chaotic evil; breaks: class, sex).
- **365, 366 (MODIFY CHARACTER on a party member), matched at once:** the original opens MODIFY for a member with 0
  experience (BROTHER SEAN's 48 set to 0 in `data/c101/s365`: End x3, MODIFY, Right, Down, Left, Down x5, Right x2, KEEP:
  STR 17, INT 11) and does nothing at 48 (366: the same keys, nothing changed), as ours' rule (party_menu.gd: experience
  0). Breaks: INT 12, STR 17.

## Chat 100: training and money, a magic-user's racial limit, a three-class member, character creation and MODIFY (checks 336-350)

All at 3:11 from tpseed 11111111, main path, matched at once, 3 of 3 each; the original's ends in `~/gbr/lab/data/c100/o<n>`
(steps `o<n>.steps`, orun.sh); statediff caught each break of the original's end (`brk<n>`).
- **336 (training refused for money):** check 103's start with THRENDER GRONE's gold 5000 -> 900 (4 silver, 2 platinum
  kept: under 1000 gp's worth): the four steps, YES, TRAIN: **TRAINING COSTS 1000 GP.** (no prompt; the Y after it is a
  dead key), BEGIN ADVENTURING: nothing paid, fighter 2. Break: gold 0.
- **337 (exactly enough, from two coin kinds):** gold 995 and 2 platinum: trained (level 3, HP 25); **995 gold and 1
  platinum taken** (a platinum piece is 5 gp), 4 silver and 1 platinum left. Break: platinum 2.
- **338 (the second room can't be paid):** check 334's keys from sfm with RHIANNON's gold 1500: the hall trains
  fighter 2 (1000 gp paid as 999 gold, 30 silver and 1 electrum back: 501 gold, 6 silver, 1 electrum), then the
  magic-users' room says **TRAINING COSTS 1000 GP.**; Y (dead), BEGIN ADVENTURING. Break: magic-user 2.
- **339 (a magic-user at an elf's limit):** sfm with RHIANNON at magic-user 11 (top level 11) and 800000 experience;
  check 331's walk, YES, End x2, TRAIN: **NOT ENOUGH EXPERIENCE** (the hall at an elf's fighter limit, 335, said
  nothing), and **experience drops to 4000** without training (the fighter's "level after next, less 1": the cut is made
  before the room looks at its class). Break: experience 800000.
- **340 (a three-class member, hall then room):** sfm with RHIANNON made a half-elf (+0x2E 4, .SPC effect 0x7C)
  cleric/fighter/magic-user 1/1/1 (+0x2F 9, mask +0xB0 11), 5000 experience; check 334's keys: fighter 2 at the hall
  (experience 4000), magic-user 2 and a spell at the room (experience 3000: cleric 3's 3001 less 1), HP 7 -> 9, 3001
  gold. Break: experience 4000.
- **341 (the same member at the clerics' hall, 5,0):** check 140's walk, YES, End x2, TRAIN, YES, BEGIN ADVENTURING:
  cleric 2, experience 4000, HP 7 -> 8, 4001 gold. Break: HP 9.
- **342 (the wrong class at the fighters' hall):** check 103's start with DARKSTAR (magic-user 1) given 6000 experience
  and 5000 gold; the four steps, YES, End x4, TRAIN: **WE DON'T TRAIN THAT CLASS HERE**, yet **experience drops to 5000**
  (magic-user 3's 5001 less 1: the cut comes before the class test, as ours' training_plan). Break: experience 6000.
- **343 (an unconscious trainee):** check 103's start with THRENDER GRONE unconscious (status +0x10C 4, HP 0): TRAIN:
  **WE ONLY TRAIN CONSCIOUS PEOPLE**, experience 9000 kept (no cut). Break: experience 8000.
- **Gate: DIFFCHECKS 341/341.**
- **344-346 (main path: CREATE NEW CHARACTER, ADD CHARACTER TO PARTY; two differences found, fixed):** check 103's
  start, tpseed 11111111: the four steps, YES, End x5 (PHINEAS), REMOVE, CREATE: race, sex, class, alignment, KEEP
  THIS CHARACTER? (345: NO once, a reroll), YES, a name, HEAD BODY KEEP: K, the icon page: EXIT, IS THIS ICON OK? YES,
  ADD (the list: PHINEAS, the new one): End, ADD, BEGIN ADVENTURING. 344: ZED, a human male fighter, lawful good
  (age 18, STR 12 INT 15 WIS 11 DEX 14 CON 14 CHA 11, HP 7, 90 gold); 345: ZOE, an elf female fighter/magic-user/thief,
  chaotic evil, one reroll; 346: ZAK, a dwarf male fighter, lawful good (every list's first line). The original's draws
  (traced): Random(256) for byte 0xAB, the age dice, six tries of 3d6 per ability, the gold dice, the hit die; a
  reroll from the abilities on: ours' creation now draws from TpDice under tpseed (lab only), in that order.
  **Found:** (1) **Wisdom's young adjustment** (GAME.OVR 0x1B011): -1 at or below the race's first age mark (a human
  of 20 or less); ours took 1 off past the mark instead (every older character one WIS short, a young one one over).
  Fixed (creation_rules.gd; default play). (2) **The original applies no racial adjustments** (bug 20,
  docs/original-bugs.md: the race test reads the race list's loop counter, 7): fixed with ORIGINAL'S BUGS off as ours
  always played, as the original with it on. (3) **The creation lists move on Home / End in the original** (End
  down, wrapping; Down does nothing), ours only on Up / Down: Combat's file (ready
  `~/gbr/lab/data/c100/creator_keys.py`); until it lands ours' key lists use Down where the original's steps use End.
  All three fail on the code before chat 100 (WIS; DEX, CON; CON, CHA) and matched 3 of 3 after; breaks caught.
- **347-349 (main path: creation, more kinds; matched at once on chat 100's fix):** 347: ZEB, a human fighter, NO
  19 times (the 20th roll, found by running the original's generator in python): STR 18/67, the percentile drawn right
  after STR's tries (before INT's), as ours; 348: ZIA, a human female magic-user (age 28: no young WIS): her spell book
  holds the four first-level spells (statediff compares the book: a break that drops one shows); 349: ZEN, a half-elf
  cleric/fighter/magic-user (age 48, the multi-class's fixed age; HP 5 and 93 gold, split three ways; the cleric's and
  the magic-user's spells). 3 of 3 each; breaks caught (STR 18/68, a spell dropped, HP 6).
- **Gate: DIFFCHECKS 347/347** (344-349 joined after the fix reached origin/main).
- **350 (main path: MODIFY CHARACTER on a new member):** 344's keys to the ADD (ZED lit), MODIFY, Right x2 (STR 14),
  Down, Right (INT 16), End (nothing: in MODIFY the original moves on Up / Down, not Home / End, unlike the creation
  lists), Right (INT 17), Down x5 (HP), Right x3 (10, the d10's most), Left (9), KEEP, BEGIN ADVENTURING: STR 14,
  INT 17, HP 9 (max 9; the rolled byte 0xB1 stays 7). Matched at once, 3 of 3; break (INT 18) caught. In the original MODIFY
  on members with experience (check 103's party) does nothing, no message (ours' code offers it only without experience;
  not checked). **Gate: DIFFCHECKS 348/348.**

## Chat 99: a multi-class member trains both classes in one visit, and at an elf's fighter limit (checks 333-335)

- **The walk:** 3:11's start square is the fighters' hall (8,0 N); after the hall's BEGIN ADVENTURING the party stands
  there, so check 331's walk (Down, Up, Right, Up, Up, Right, Up, Right, Up) reaches the magic-users' room (7,0 E).
- **The light is kept:** back in the room's party list the light stays on the member lit when the hall's session ended
  (RHIANNON), in both games. **333:** YES, End x2, TRAIN lights and trains DARKSTAR (magic-user 2). Matched at once.
- **334 (main path: both classes in one visit):** check 332's hall keys (RHIANNON fighter 2, experience 5000 -> 4000),
  BEGIN ADVENTURING, the walk, YES, TRAIN: **RHIANNON WILL BECOME: A LEVEL 2 MAGIC-USER** (the 4000 left still
  trains the other class), YES, End, End, L, TRAIN, BEGIN ADVENTURING: levels 2/2, experience 4000, 3001 gold.
  Matched at once, 3 of 3.
- **335 (main path: an elf at its fighter limit):** the same keys from `~/gbr/lab/data/c99/scap` (sfm with RHIANNON at
  fighter 7 and 130000 experience): **the hall's TRAIN does nothing** (no message, no prompt; the Y after it is a dead
  key, there to make a wrong prompt in ours show), the room trains magic-user 2 and **experience drops to 5000** (one
  below magic-user 3). Matched at once, 3 of 3.
- statediff caught each break of the original's end (DARKSTAR or RHIANNON magic-user 1; fighter 8). **All three in the
  gate: DIFFCHECKS 333/333.**
- **Seen:** the camp's SCRIBE list (check 159's start) ignores Up / Down in the original, Home moves (as MEMORIZE and
  the training page): covered by the Lead's (a) under Q13 (ARROWS IN LISTS); no question.

## Chat 98: a multi-class member's training, the shop's arrows (checks 331, 332; one question)

- **331 (main path: a fighter/magic-user trains at the magic-users' room):** check 330's start with RHIANNON (elf
  fighter/magic-user 1/1) given 5000 experience and 5000 gold (`~/gbr/lab/data/c98/sfm`); the walk to 7,0 E, YES,
  End x2 (RHIANNON), TRAIN: **RHIANNON WILL BECOME: A LEVEL 2 MAGIC-USER** (the room trains only its class, though
  5000 is enough for fighter 3), YES, the spell page: End, End, L, then TRAIN again (nothing), BEGIN ADVENTURING.
  The original: magic-user 2, fighter 1, experience 5000 -> 4000, 999 gold paid, HP 7 -> 8. Matched at once, 3 of 3.
- **332 (main path: the same member at the fighters' hall):** the same start, check 103's walk (Down, Up, Down, Up),
  YES, End x2, TRAIN: **A LEVEL 2 FIGHTER** (not 3), YES, TRAIN again (nothing), BEGIN ADVENTURING: fighter 2, the
  same experience and gold. Matched at once, 3 of 3. statediff caught each break of the original's end (fighter level
  2 in 331, experience 4999, gold 4000). **Both in the gate: DIFFCHECKS 330/330.**
- **Seen (to the Lead):** the shop's BUY list and its member pick (BUY VIEW POOL APPRAISE EXIT) ignore Up / Down in the
  original (Home / End move, wrapping); ours takes the arrows in both (shop_screen.gd), as the WHO and spell lists.

## Chat 97: a magic-user's training pick, the aligned sword in the computer's weapon choice (checks 329, 330; one difference, one question)

- **statediff compares the magic-user's spell book** (record 0x33..0x6A, ids 9-21, 29-35, 45-55) **and the levels by
  class** (0x96..0x9D). The whole book failed 47 gate checks: the original fills a cleric's book with every castable
  cleric spell as it loads a save (ours at creation and training: the same in play; lab-edited saves differ) and in
  5:x sets DIRTEN's 56 (RESTORATION, cleric level 7; not yet read); so only the magic-user's part is compared.
  DIFFCHECKS 327/327 with it.
- **329 (main path: LIRA learns at training):** check 103's start (3:11) with DARKSTAR (magic-user 1) given 4000
  experience and 5000 gold; the walk to the magic-users' room (7,0 E: WE TRAIN ONLY MAGIC USERS HERE), YES, End x4,
  TRAIN, YES, then on the spell page (DARKSTAR'S SPELLS TO CHOOSE FROM, 1ST LEVEL, the last spell lit, CHOOSE SPELL:
  LEARN): Esc, Up, Up, Home, Home, End, End, End, Enter. **The original:** Esc and the arrows do nothing; Home / End
  light the spell above / below, wrapping; Enter learns BURNING HANDS (9) and goes straight back to CHOOSE A FUNCTION.
  Ours' arrows moved: PROTECTION FROM GOOD (17). The camp's MEMORIZE list is the same in the original (Down nothing, End
  wraps); ours takes the arrows there too, as in the WHO lists Jeremy kept (Q13): put to the Lead (board). Under (b)
  `~/gbr/lab/data/c97/learn_keys.py` (party_menu.gd) and 329 join (3 of 3 with it, 0 on main). At 2500 experience the original's TRAIN does nothing (the next level is 2501).
- **330 (coverage):** the same page: End (wraps to the first), Home (wraps to the last), Home, L: PROTECTION FROM GOOD
  (17). Matches on main; a clamped list (no wrap) breaks 329 and 330. **In the gate** (DIFFCHECKS 328/328).
- **The throne room (8:13) from Player 39's door save, tpseed 39600001, all QUICK** (`cmpfight3.sh G 39600001 ""
  "right,up,enter"`): draws identical to 7711 of 31163, then LIRA's first hit: the original 2d4 (her Broad Sword +1),
  ours 1d2 (bare hands). Ours' computer weapon choice rated her Long Sword +2 (an aligned sword of another alignment:
  byte 62 0x84, byte 61 0xF0) over the Broad Sword, readied it each turn, took its 15 damage and fought bare-handed.
  The original's rating (GAME.OVR 0xBF3E) is 0 for an aligned sword that doesn't answer to the bearer, and (0xBF5F) for
  an item whose byte 61 is 0x53. Fix (Combat's combat.gd `_rate`): `~/gbr/lab/data/c97/aligned_rate.py`: all 31163
  draws identical. The original's trace: `~/gbr/lab/data/c97/throne_39600001_orig.txt`.

## Chat 96: PgDn / PgUp in a treasure LOOT list, the pile's coins as experience, experience by class (checks 327, 328; three differences)

- **Gate: DIFFCHECKS 325/325**: 321, 322, 323, 324 and 326 joined after Combat Chat 42 landed chat 95's `c95_esc.diff`
  (b8a304d; the five 3 of 3 on origin/main first).
- **Gate: DIFFCHECKS 327/327**: 327 and 328 joined after Combat Chat 43 landed the c96 fixes unchanged (0ff8cc4; both 3
  of 3 on origin/main 52d2408 first).

- **Check 327 (8:29, Norris the Gray; main path):** the Player's `p2start/p16c3_s6pre12` (slot H, copied as G:
  `~/gbr/lab/data/c96/s6pre12`), tpseed 11111111: Right, Up x5 into Norris (1,5), FIGHT, everyone on QUICK
  (`presser.py 240 noenter`; ARN alone standing), CONTINUE BATTLE NO, the results, End x2 (CEDRIC, 11 items; ARN and
  BRAM hold 16), TAKE, ITEMS (a 20-item pile: ITEMS: TAKE NEXT EXIT), PgDn x2, End, TAKE (a SHORT SWORD), PgUp x2,
  End, TAKE (a STUDDED LEATHER ARMOR), EXIT x3, NO (leave the pile), the journal (entry 50), 1,5 N 07:53. The
  original's end saved twice: the character files identical (SAVGAMF.DAT differs in 34 bytes from 12870 on, not
  compared: 327 matches either save). The original's run: `data/c96/o327.sh <out>` (the fight in the middle).
- **Difference 1: the LOOT list pages on PgDn / PgUp** as NEXT / PREV (the light keeps its screen row; PgDn on the
  last page and PgUp on the first do nothing), as the shop's BUY list (chat 92). Ours ignored both: the same keys
  took a STUDDED LEATHER ARMOR from page 1 and nothing more (CEDRIC's load). Also seen: after a TAKE the original
  keeps the page's top (19 items from item 2 as 18 rows, PREV shown); ours pulled the page back to the last 19 (the
  same item lit, its row moved). Ready `~/gbr/lab/data/c96/loot_pg.py` (treasure_screen.gd, Combat's).
- **Difference 2: the pile's coins count for experience kind by kind** (GAME.OVR 0x57B1-0x584B: copper / 200,
  silver / 20, electrum / 2, gold, platinum x 5, each a long division rounded down, then gems x 250, jewellery x 2200,
  400 a magic item's plus): Norris's 288 copper and 18 silver are 1 gold, so EACH CHARACTER RECEIVES 1250; ours
  added the coins in copper first (468 / 200 = 2): 1251 (ARN 6601, the original 6600). Ready `coin_xp.py`
  (spoils.gd, Combat's). Both: `data/c96/c96_fixes.diff` (on origin/main 6d4fd50, after chat 95's Esc landed; 327
  matches there with it); the `.py` scripts apply with or without chat 95's change.
- **Difference 3 (new area): experience by class** (GAME.OVR 0x58D3-0x5A26, read while answering Series Party 1's question):
  +10% only for a cleric (WIS), fighter (STR), magic-user (INT) or thief (DEX) over 15; no bonus for paladins or rangers
  (ours gave them one); half for classes 8, 10-14 and **16** (the magic-user/thief: ours gave the whole share), a third for
  9 and 15; no level limit read. **Check 328:** 327's start with ARN's class byte (0x2F) set to 16 (`data/c96/s6mut`),
  the same fight, then EXIT, NO: ARN 5225 -> 5850 in the original (625, half of 1250), ours 6476. Fixed in ours
  (party_member.gd, main's: `data/c96/xp_split.py`); 328 also needs Combat's `coin_xp.py`: 3 of 3 with all three, 0 with
  Combat's two alone.
- 327: 3 of 3 with both; 0 on main; 0 with either fix alone (the other difference left). DIFFCHECKS 320/320 on a copy
  with both; 321-324, 326 and 327 match on a copy with both diffs.

## Chat 95: Esc at the hall's DROP questions, the camp's YES NO questions and the treasure's GO BACK question (checks 321-326; three differences); the build's smoke test replays Jeremy's crashes

- **Gate: DIFFCHECKS 320/320**: 325 joined (matched on origin/main), then 317, 318, 319 after Combat Chat 42 landed
  chat 94's `c94_esc.diff` (c8ef896; each 3 of 3 on origin/main 67c3a7d).
- **Esc at the training hall's DROP <NAME> FOREVER? and ARE YOU SURE? (3:11, check 321; main path):** nothing in the
  original (the question stays); ours took NO. With chat 94's half every hall question takes only Y and N. Ready
  `~/gbr/lab/data/c95/drop_esc.py` (party_menu.gd, Combat's; applies on main or on top of `c94_esc.diff`).
- **Esc at the camp's YES NO questions (3:0, checks 322-324; main path):** ALTER's DROP FROM PARTY? (322), a combat-only
  spell's LOSE IT? from the adventure menu's CAST (323), MEMORIZE THESE SPELLS? (324) and QUIT TO DOS (after Esc at
  SAVE WHICH GAME; seen, no check: the gate's QoL save list never asks it) ignore Esc in the original; ours took NO.
  Ready `camp_esc.py` (camp_screen.gd: Esc is EXIT where the menu has one, else nothing).
- **Esc at the treasure's DO YOU WANT TO GO BACK AND CLAIM YOUR TREASURE? (1:18 after check 67's orcs, check 326; main
  path):** nothing in the original; ours took NO (left the pile). The treasure menu's, TAKE's Esc: EXIT in both. Ready
  `treasure_esc.py` (treasure_screen.gd).
- All three: `~/gbr/lab/data/c95/c95_esc.diff` (on top of chat 94's `c94_esc.diff`): 321-324 and 326 3 of 3 with it,
  0 on main (321 also 0 on main + `c94_esc.diff`); DIFFCHECKS 316/316 on a copy with both diffs.
- **A magic-user scroll's CAST SPELL ON WHOM (check 325, coverage):** check 179's start (LIRA's scroll), USE, CAST, Esc,
  SELECT (back to ITEMS, the scroll kept), USE, CAST, Esc, End, SELECT: cast on no one, the scroll used up (bug 19, as
  316's clerical scroll). Matched on origin/main 3 of 3; 0 on a copy where End lights the first member.
- **Set aside:** PgDn / PgUp in a treasure LOOT list over 19 items (no fight pile that big found among the checks'
  starts).
- **The build's smoke test (e)** (tools/build/windows_test.sh; the Lead's yes): `fireball_crash` and `holds_crash2`
  replayed on the release template (treplay.sh, windowed on Xvfb :95, about 4 minutes each); each must play to its end
  (exit 0, "timed done" and the waits after it). On a commit with a deliberate `set_pixelv(100000, 100000)` in `_bevel`
  holds_crash2 segfaults (exit 139: BUILD FAILED); fireball_crash alone didn't catch that break. origin/main: BUILD OK.

## Chat 94: Esc at the shop's, temple's and training hall's menus and questions (checks 317-320; three differences); the crash fix's checks join the gate

- **Gate: DIFFCHECKS 316/316.** 313, 315, 316 joined after Combat Chat 42 landed `c93_fixes.diff` (7d1152d; each 3 of 3
  on origin/main fec4772); 320 joined matched.
- **Esc at the shop (3:0's arms and armour shop, check 317; main path):** the original ignores Esc at the shop's menu (BUY
  VIEW POOL APPRAISE EXIT: the member stays lit) and at YOU HAVE LEFT SOME MONEY's YES NO; ours left the shop and took
  NO. The BUY list and APPRAISE take Esc as EXIT in both. Ready diff `~/gbr/lab/data/c94/shop_esc.py` (Combat's file).
- **Esc at the temple (Tyr's temple, check 318; main path):** the same at the temple's menu, CAST CURE ANYWAY: YES NO, PAY
  FOR CURE YES NO and the left-money question; HEAL's list takes Esc as EXIT in both. Ready `temple_esc.py`.
- **Esc at the training hall (3:11, check 319; main path):** the menu ignores Esc in both; DO YOU WISH TO TRAIN? and QUIT
  TO DOS YES NO ignore it in the original (ours took NO). DROP's questions not seen: unchanged. Ready `hall_esc.py`.
- **Esc at the inn's STAY? YES NO (check 320; main path):** nothing in both (script menus ignore Esc). Not WHO WILL PAY?
  (it locks the original up).
- All three fixes: `~/gbr/lab/data/c94/c94_esc.diff` (DIFFCHECKS 313/313 then, 317-319 3 of 3; each check 0 on main
  and 0 on every copy missing one part).
- **Release builds, other out-of-image writes:** every `set_pixel` read (`_bevel` was the only unguarded one; Combat
  Chat 42 read them too and added guards); Jeremy's `holds`, `magicuser`, `won` replayed on test3's code with the
  Linux release template and with the debug binary: exit 0, no bounds errors. `fireball_crash` and `holds_crash2` on
  origin/main fec4772's release build: exit 0. In these replays `fireball_crash`'s last TARGET gives NO TARGET THERE on
  test3 and on main alike (chat 93 saw the Fireball resolve there: a timed replay's aim drifts with the PC's load; both
  of chat 94's ran beside other lanes' gate runs).

## Chat 93: Jeremy's crash after TARGET found (a release-build-only write outside an image); picks not yet learned; Esc in the camp's member lists (checks 312-316; three differences, original's bug 19 twice more)

- **The crash (main path, Jeremy's 0.1.7-test2 finale fights):** `combat_screen.gd` `_bevel` drew the selected figure's
  cursor box with two `set_pixelv` calls even when the figure was off the view (after a cast the view follows the
  spell; the caster stays selected). Debug builds (every lab run) check `set_pixel`'s bounds, log `Index p_x = -24 is
  out of bounds` and skip it; **release templates don't check**: the write lands outside the image (4.7.2 Linux
  release template: `set_pixel(-1, 0)` dumps core). Reproduced: `tools/lab/treplay.sh` (his session's keys at their
  own times, windowed and paced) on a Linux release export of test2's code: **segfault right after
  `fireball_crash`'s TARGET**, as on his PC; with the fix the Fireball resolves and the fight goes on. `holds_crash2`
  kept all 99 complete lines of his log (a key-by-key replay parted at line 17); its last TARGET gave NO TARGET THERE
  and no crash on Linux (its out-of-image writes landed inside the heap; on Windows a hang or crash). Not GDScript's
  fault or the sound's. Every bounds error in the windowed logs (chats 91, 93) came from `_bevel`. Fix:
  `~/gbr/lab/data/c93/bevel.diff` (Combat's file; ready diff): only pixels inside the image. No check can see it
  (headless draws nothing): DIFFCHECKS unchanged with it (311/311). The proof is the release-template replay above.
- **Picks not yet learned (chat 92's open finding):** the original keeps MEMORIZE's picks (0x80 + id) through leaving
  camp; in the next camp its first action other than SAVE (VIEW, MAGIC, REST, EXIT seen) drops them (a SAVE made first
  still holds 0x8B; MEMORIZE then shows the book with every slot free; REST TIME 00:00:00). Ours drops them at ENCAMP
  (main.gd, chat 83): the same in play, as a loaded game must ENCAMP again. **Check 312** (into the gate, matched):
  picks, YES, out, ENCAMP, EXIT, F2; fails on a copy without ours' clear.
- **REST at REST TIME 00:00:00 (difference, main path):** the original's REST goes straight back (from the camp: the
  camp menu, SAVE lit; from MAGIC: its menu, CAST lit), the clock unmoved; ours stayed in the REST menu. **Check
  313** (312's keys to the second ENCAMP, REST, REST, EXIT, F2): 0 on main, 3 of 3 with `data/c93/rest0.diff`
  (Combat's camp_screen.gd). Both fixes: `data/c93/c93_fixes.diff` (DIFFCHECKS 311/311 with them).
- **Esc in the camp's member lists (main path):** ALTER's PARTY ORDER (SELECT EXIT) and PLACE take Esc as EXIT (back to
  ALTER; DORN HAS BEEN SELECTED stays up): ours the same. **Check 314** (into the gate): a later P is ALTER's PICS,
  not PLACE, so the order stays; fails on a copy where Esc does nothing there. **CAST SPELL ON WHOM** (the camp's
  CAST on a member) differs: Esc takes the light off the party and stays (as TRADE's lists, chat 92); SELECT then
  backs out (the spell kept), Home lights the last member, End no one, and SELECT then casts on no one: the spell is
  used up, nobody healed (**original's bug 19**, its second place). Ours went back to the list on Esc. **Check 315**:
  0 on main and on a copy where End lights the first member, 3 of 3 with `data/c93/whom_esc.diff` (Combat's
  camp_screen.gd). The CAST list opens with its last spell lit.
- **A scroll's CAST SPELL ON WHOM** (the view sheet's USE, CAST; main path) the same: Esc takes the light off and
  stays, SELECT then backs out to the ITEMS page (the scroll kept), Esc, End, SELECT casts on no one and the scroll is
  used up (bug 19's third place). Ours went back to ITEMS on Esc. **Check 316** (check 185's start): 0 on main and
  on a copy where End lights the first member, 3 of 3 with `data/c93/scroll_esc.diff` (Combat's character_sheet.gd).
- Matched by construction, no check: the view sheet's ITEMS list never pages (16 items, the most a character
  carries, fill rows 5-20).
- **Gate:** checks 295-304 and 306-311 joined (Combat Chat 41 landed chat 90-92's diffs; each 3 of 3 on origin/main)
  and 312, then 314: **DIFFCHECKS 312/312.** All of chat 93's fixes: `data/c93/c93_fixes.diff` (bevel, rest0, whom_esc, scroll_esc; DIFFCHECKS 312/312 and 313, 315, 316 with them).

## Chat 92: the view sheet's money TRADE / DROP keys, PgDn / PgUp in the shop's BUY list and the camp's spell lists (checks 308-311; five differences, one original's bug)

**Gate unchanged: DIFFCHECKS 294/294.** Combat had not landed `c90_bundle.diff` / `c91_on_c90.diff` by 15:24, so
295-307 still wait. Jeremy's Godot log for the crash after TARGET had not arrived.

**Seen (main path, DOSBox at 3:0's camp from check 178's start, DORN 3 gold 1000 platinum):**
- **SELECT TYPE OF COIN:** Home / End move the light (Up / Down are ours' exception P33/P45); Left, Right do nothing;
  Space and Enter ask HOW MUCH; Esc at HOW MUCH goes back to the coins (nothing traded), Enter with nothing
  typed trades or drops 0; Backspace works. All as ours.
- **Difference 1: TRADE's coin page, EXIT and Esc:** back to the **view page** while HOW MUCH hasn't been asked on
  this visit, back to TRADE TO? once it has (answered, 0, or Esc'd). Ours: always TRADE TO? (EXIT), Esc the same.
  DROP's coin page: the view page either way (as ours).
- **Difference 2: Esc at TRADE TO? and TRADE WITH WHOM?** takes the light off the party list and stays (ours: EXIT).
  SELECT with no one lit backs out (the view page / the item list), Home lights the last member; the next TRADE starts
  on the member lit before the Esc (the last chosen, as ours already keeps).
- **Difference 3, original's bug 19:** End after that Esc lights no one, and SELECT trades to a member past the
  party's end: DORN's Long Sword left his list and nobody had it; 100 platinum left his purse the same way.
  docs/original-bugs.md row 19. Fixed by default (End from no one lights the first member); on in lab runs.

**Fix:** a ready diff to Combat (character_sheet.gd is Combat's): `~/gbr/lab/data/c92/trade_esc.diff` (on origin/main;
the edit as a script: `data/c92/trade_esc.py <checkout>`); with chat 90-91's diffs: `data/c92/c92_all.diff` (c91_all
plus this). DIFFCHECKS 294/294 on a copy with all of them; 295-303, 304, 306, 307 and 308-309 match on it too.

**Seen too (main path, DOSBox):**
- **Difference 4: the shop's BUY list (ITEMS: BUY NEXT PREV EXIT) pages on PgDn / PgUp** as NEXT / PREV (the light
  stays on the page's row; PgDn on the last page and PgUp on the first do nothing). Ours: no PgUp / PgDn anywhere.
  Ready diff `data/c92/shop_pg.diff` (shop_screen.gd; edit as a script `shop_pg.py`).
- **Difference 5: the camp's spell lists (CHOOSE SPELL: MEMORIZE / SCRIBE ... NEXT PREV EXIT) page on PgDn / PgUp,
  and Left / Right do nothing there** (the lit word stays: Enter after PgDn, PgUp and Right memorized the lit spell).
  Ours moved the menu light on Left / Right (Enter then took NEXT or EXIT). Ready diff `data/c92/camp_pg.diff`
  (camp_screen.gd; `camp_pg.py`).
- **Open (not a check yet): picks not yet learned are gone after leaving camp.** ELWEN's MEMORIZE picks (MAGIC
  MISSILE, BLESS, 2 SPIRITUAL HAMMER), MEMORIZE THESE SPELLS? YES, EXIT to the walk, ENCAMP, MAGIC, MEMORIZE: the book
  again with every slot free (seen three times in one DOSBox session). But check 260's original end (the same start,
  the same flow, ENCAMP and SAVE F) holds the pick (0x8B), and chat 92's first 311 end held none: what clears them
  isn't known yet (the time? a save?). Ours keeps them. Check 311 rests before leaving camp, so it doesn't depend on it.

**All of chat 92's fixes:** `data/c92/c92_fixes.diff` (on origin/main); with chat 90-91's diffs `data/c92/c92_all.diff`
(on origin/main; after `c91_all.diff` the shop part conflicts: run the three `.py` edits instead). DIFFCHECKS 294/294
on a copy with all of them; 295-311 match on it.

**Checks (ready, not in the gate; lab `data/c92/chk308`-`chk311`, keys `k<n>`, the original's ends `o<n>`):**
- **308:** check 178's start: ENCAMP, Home (DORN), VIEW, TRADE, Esc (no one lit), Home x2 (DORN, LIRA), SELECT, Enter,
  100, Enter, Esc (TRADE TO?: HOW MUCH was asked), Home (ELWEN), SELECT, Enter, 50, Enter, EXIT x2, TRADE, SELECT
  (ELWEN's coins), Esc (the view page: nothing asked), DROP, Enter, 7, Enter, EXIT, ITEMS, READY (the sword off),
  TRADE, Esc, Home x2, SELECT (the sword to LIRA), EXIT x3, F2. 3 of 3 with the fix; 0 on main and on a copy with
  only the Esc-at-the-list half.
- **309:** check 178's start: ENCAMP, Home, VIEW, ITEMS, READY (off), TRADE, Esc, End, SELECT (bug 19: the sword
  gone), EXIT x3, F2. 3 of 3 with the fix; 0 on main and on a copy with the bug off.
- **310:** check 270's start (DORN 1000 platinum): Up, YES, End x5, BUY, PgDn, End x2, BUY (from page 2), PgDn, PgUp,
  PgUp, End, BUY, EXIT x2, F2. 3 of 3 with `shop_pg.diff`; 0 on main.
- **311:** check 260's start (`data/c83/mem_start`): ENCAMP, End x3 (ELWEN), MAGIC, MEMORIZE, PgDn x2, PgUp, Right,
  Enter, Left, Enter (2 SPIRITUAL HAMMER), EXIT, EXIT, YES, REST, REST (22:50), EXIT x2, F2. 3 of 3 with
  `camp_pg.diff`; 0 on main and on a copy with either half alone.

## Chat 91: USE IT?, the view sheet's SPELLS page, the shop's ID question, the treasure's TAKE on PgUp, the camp's light (checks 304-307; four differences)

**Joined:** 305 (no fix needed): **DIFFCHECKS 294/294.** 295-303 wait for Combat's landing of `c90_bundle.diff` (not
on origin/main by 14:30); 293/293 on a copy with the bundle and chat 91's three diffs.

**Differences (main path, DOSBox at 3:0's camp and arms and armour shop, 8:27 after check 100's kobolds):**
- **USE IT? takes only Y / N** (check 304, check 134's start: LIRA's combat-only wand): Enter, Right, Left and Esc do
  nothing in the original, then YES spends the charge; ours on main and with the bundle alone falls out of step (Enter
  takes the lit word). Fix: `"use"` joins the bundle's DROP IT? / IS IT A DEAL? list (`data/c91/useit.diff`).
- **ID's IS IT A DEAL? the same** (check 306, check 152's start): Enter, Right, Left, Esc nothing, YES pays 200 gold and
  identifies; already in the bundle (`"id"`), seen in DOSBox now. Fails on main (ARN's gold 500 kept).
- **The treasure's TAKE: MONEY ITEMS EXIT opens ITEMS on PgUp** (scan code 0x49, the letter I; as Right is MONEY):
  check 307 (check 100's fight, then T, PgUp, Enter: the LOOT list's TAKE takes the lit SHORT SWORD). Ours ignores PgUp.
  Fix: `data/c91/take_pgup.diff` (on the bundle). The treasure's main menu (VIEW TAKE POOL SHARE EXIT) ignores Down,
  PgUp, PgDn, End (no POOL); the view sheet's VIEW menu ignores PgUp (no ITEMS), its ITEMS menu Up (no HALVE); the
  temple's menu Up / Down (no HEAL / POOL) and its HEAL list Up, Down, PgDn (no light move; ours moves it on Up / Down:
  Jeremy's P33, an addition).
- **The camp's light after a submenu** (display only: the camp's, MAGIC's and ALTER's menus take no Enter or arrows,
  so no check can see it): the light keeps the index of the word last chosen, in whatever menu comes next, and past that
  menu's end starts at the first word. ORDER's EXIT (from SELECT EXIT or PLACE EXIT, index 1) lights ALTER's DROP;
  PICS's EXIT SPEED; SPEED's EXIT DROP (SLOWER EXIT) or SPEED; ICON's IS THIS ICON OK? YES ORDER; ALTER's and MAGIC's
  EXIT the camp's EXIT; REST's EXIT (index 6) SAVE or CAST; DISPLAY's EXIT CAST; CAST's list EXIT MEMORIZE,
  MEMORIZE NEXT EXIT's EXIT SCRIBE; REST's menu opens on MINS from the camp, INC from MAGIC (ours already).
  Ours fixed each to its own word. Also **GAME SPEED: offers FASTER only above 0 and SLOWER only below 9** (SLOWER
  EXIT at 0, FASTER SLOWER EXIT at 1, FASTER EXIT at 9). Fix: `data/c91/camp_light.diff` (camp_screen.gd, applies to
  origin/main alone).

**Matched (no fix):** the view sheet's SPELLS page (check 305, check 134's start): only E, Enter and Esc leave it (to
VIEW, ITEMS lit); I, R, D, Y, Home, Right nothing. Ours matches; fails on copies where Enter doesn't leave or I opens
ITEMS.

**Checks:** 304-307 in the lab (`data/c91/chk<n>`, keys `k<n>`, the original's ends `o<n>`), ~/gbr/checks/README.md
"Chat 91". 304 and 307 3 of 3 with the fixes (`data/c91/c91_on_c90.diff`, or all of it from origin/main
`c91_all.diff`), 0 on main and on the bundle alone; 306 3 of 3 with the bundle, 0 on main; 305 matches on main.

## Chat 90: APPRAISE's SELL KEEP and menu keys, the treasure's TAKE, the view sheet's questions and menus (checks 295-303; six differences), chat 89's ten join the gate

**Joined:** 284-286 and 288-294 after Combat Chat 40 landed `c89_five.diff` (72f845a): 3 of 3 each on origin/main;
**DIFFCHECKS 293/293.**

**Differences (main path, DOSBox at 3:0's arms and armour shop, check 108's start, and Tyr's temple, check 153's start;
ready diff to Combat, lab `data/c90/c90_bundle.diff`, shop_screen.gd, temple_screen.gd, treasure_screen.gd and
character_sheet.gd):**
- **YOU CAN: SELL KEEP** (the Lead's answer (b), 2026-11-21): Right and keypad 6 sell, Left and keypad 4 keep (DOS's
  Left is scan code 0x4B, the letter K; with KEEP not offered Left sells, as K does); Esc sells too in the original:
  **original's bug 18** (on under ORIGINAL'S BUGS and in every lab run; off, Esc keeps). Ours: Left / Right moved the
  light, Esc kept. Check 295 (shop): APPRAISE, GEMS (50 gp), Left (kept), GEMS (100 gp), Esc (sold: 20 platinum), EXIT.
  Check 296 (temple): APPRAISE, GEMS (500 gp), Right (sold), GEMS (100 gp, SELL alone), Left (sold), EXIT, NO.
- **APPRAISE's menu (GEMS JEWELRY EXIT)**, the shop's and the temple's: Enter, Space, the digits, the arrows and End
  choose nothing but make the original work the member's cached load (+0x102) out again (read live: 721 -> 5721 on
  THRENDER GRONE, 0 -> 512 on ARN), which KEEP's offer reads with ORIGINAL'S BUGS on; Home and keypad 7 (scan code
  0x47, the letter G) appraise a gem; other letters, X, and Backspace do nothing. Ours: Enter took the lit word,
  Left / Right moved the light, Home did nothing. Check 297 (temple): APPRAISE, Enter, Right, Enter, then as 296: the
  first gem now SELL alone, Right sells, the second SELL KEEP, Left keeps (fails by 1 platinum and a gem on a copy
  that only ignores the keys). Check 298 (shop): APPRAISE, Home (a gem: 50 gp), Left (kept), Space, Home (100 gp),
  Right (sold), EXIT.

- **The treasure's TAKE: MONEY ITEMS EXIT and its LOOT list** (DOSBox at 8:27 after check 100's kobolds: money and six
  short swords; treasure_screen.gd): TAKE's menu ignores Enter and Left, and **Right is MONEY** (scan code 0x4D, the
  letter M: the coin list opens); the LOOT list (ITEMS: TAKE EXIT) takes Enter for its lit word (TAKE: a sword), but
  Left / Right don't move its light; the coin list (SELECT TYPE OF COIN EXIT) takes Enter for the lit coin, as ours.
  Ours: Enter took MONEY, Left / Right moved the lights. Check 299: check 100's start and fight, TAKE, Enter, Left,
  Right (the coins), EXIT, ITEMS, Right, Enter (ARN takes a short sword), EXIT x3, NO (ours on main: no sword).

- **The view sheet's DROP IT? and IS IT A DEAL? take only Y and N** (character_sheet.gd's "confirm" for DROP, SELL and
  ID): Enter, Esc, Left and Right do nothing in the original (DOSBox: 3:0's camp VIEW ITEMS DROP, check 106's start;
  the arms and armour shop's SELL, check 163's start); ours took Enter for the lit NO, Esc as NO, and moved the light.
  USE IT? not seen (left as it is). Check 300: DROP, Enter, Right, Enter, Esc (nothing), YES: the sword gone (ours on
  main: kept). Check 301: SELL (7 gold), Right, Esc, Enter (nothing), YES: sold (ours on main: not).
- **TRADE WITH WHOM? and TRADE TO? (SELECT EXIT) keep the light on Left / Right**; Enter is SELECT (DOSBox, check 105's
  and 178's starts). Ours moved the light to EXIT. Check 302: TRADE, Right, End (BRAM), Enter: the sword to BRAM
  (ours on main: EXIT, kept).

- **The view sheet's VIEW page menu (VIEW:ITEMS ... EXIT, EXIT lit) and ITEMS menu (READY USE TRADE ..., READY lit)
  take only their letters and Esc (EXIT, as ours)**: Enter and Left / Right do nothing (DOSBox, check 106's start).
  Ours: Enter on VIEW's page closed the sheet, Enter on ITEMS readied or unreadied the lit item, the arrows moved the
  light. Check 303: VIEW, Enter, ITEMS, Enter, Right, Enter (nothing), READY (off), DROP, YES (ours on main: the sheet
  closed and REST opened; a copy fixing only VIEW's page fails too).
- Matched, no check: Esc at the treasure's TAKE menu, LOOT list and coin list (EXIT each); the shop's coin page (Right
  nothing, Enter HOW MUCH, Esc back).

Each 3 of 3 with the bundle `data/c90/c90_bundle.diff` (on origin/main 791987a: SELL KEEP, the APPRAISE menu, the
treasure's TAKE, the sheet's questions and menus; check_godot OK, DIFFCHECKS 293/293 with it); 0 of 9 on main. They
join after the bundle lands.

## Chat 89: Enter and Left / Right at the temple's, the shop's, the camp's, the training hall's and the treasure's menus, the shop's SELL NO (checks 284-294; five differences)

Main path, each against the original in DOSBox (3:0's temple and arms and armour shop), 3 of 3 and failing on a broken
copy. **Matched, in the gate (DIFFCHECKS 280/280):** 287 the shop's SELL, Enter at IS IT A DEAL? (NO lit: nothing), NO
(the item menu with READY lit and the item still lit), EXIT x3: nothing sold.

**Differences (ready diffs to Combat, lab `data/c89/`; checks 284-286 wait for them):**
- **The temple's menu takes only its letters** (`temple_letters.diff`, temple_screen.gd; the Lead's answer to main chat 88,
  Q24 extended): Enter and Left / Right do nothing on the menu, CAST CURE ANYWAY and PAY FOR CURE; the HEAL list takes
  Enter (HEAL) but Left / Right don't move its light (ours moved the light and took the lit word). Check 284: Right,
  Enter, EXIT leaves the temple in the original; ours opened VIEW. Check 291: the HEAL list's Right, Enter (HEAL: IS
  NOT BLIND, CAST CURE ANYWAY), Enter, Right, Enter, NO, CURE LIGHT WOUNDS, HEAL (PAY FOR CURE, YES lit), Enter, Right,
  Enter, YES (100 gp), EXIT, EXIT.
  The temple's DO YOU WANT TO GO BACK AND RETRIEVE YOUR MONEY? (YES lit) the same: check 294: POOL, EXIT, Enter, Right,
  Enter (nothing), NO (the temple left, the pool behind).
- **The shop's menu the same, and its BUY list keeps the light on Left / Right** (`shop_letters.diff`, shop_screen.gd):
  the original's shop menu ignores Enter, Left and Right; its BUY list (ITEMS: BUY NEXT PREV EXIT) takes Enter for the
  lit word (BUY) but Right doesn't move the light. Check 285: Enter, BUY, EXIT, EXIT buys nothing in the original (ours
  opened the list and bought); 286: BUY, Right, Enter buys a hand axe in the original (ours paged with NEXT).
  APPRAISE's menu (GEMS lit) the same: check 292 (check 108's start): APPRAISE, Enter, Right (nothing), GEMS, Enter
  (SELL, the lit word: 10 platinum), GEMS, KEEP. YOU HAVE LEFT SOME MONEY HERE ... GO BACK? (YES lit) the same:
  check 293 (check 176's start): POOL, EXIT, Enter, Right, Enter (nothing), NO (the shop left, the pool behind). **YOU CAN: SELL KEEP is different** (a question to the Lead): Enter,
  Right, keypad 6 and Esc all sell, Left keeps, X does nothing (DOS's Left arrow is scan code 0x4B, the letter K; the
  caller seems to keep only on K); ours sells on Enter (matched), keeps on Esc, and Left / Right only move the light.
- **The camp's menu, MAGIC's and ALTER's the same** (`camp_letters.diff`, camp_screen.gd): Enter and Left / Right do
  nothing there in the original (REST's menu takes Enter, and Left / Right pick its field: kept). Check 288: ENCAMP,
  Right, Enter, MAGIC, Right, Enter, EXIT, ALTER, Right, Enter, EXIT, EXIT; ours opened VIEW. The lit words on entry
  (REST, SCRIBE, PICS here) already match.
- **The training hall's questions** (`hall_letters.diff`, party_menu.gd, on top of chat 88's `hall_drop_remove.diff`):
  DO YOU WISH TO TRAIN? and QUIT TO DOS take only Y and N (NO lit; Enter, Left and Right do nothing); ours took Enter
  for the lit NO. Check 289: TRAIN, Enter, Right, Enter, Left, YES trains in the original; ours went back to the menu
  untrained. (The hall's SAVE CURRENT GAME with a letter matched: no message, no QUIT TO DOS, back to CHOOSE A FUNCTION.)
- **The treasure's menu and THERE IS STILL TREASURE LEFT's YES NO** (`treasure_letters.diff`, treasure_screen.gd): Enter
  and Left / Right do nothing (VIEW lit, then YES lit). Check 290 (check 92's start, 3:14's rugs): Enter, Right, Enter,
  EXIT, Enter, Right, Enter, NO; ours opened VIEW. The LOOT list (ITEMS: TAKE EXIT) not seen (nothing could be taken
  there): unchanged.

All nine pending diffs to Combat (chat 87's ALTER, chat 88's three, chat 89's five) apply together as
`data/c89/all_pending.diff`: DIFFCHECKS 280/280 and 281-292 (no 287) all match with it (chat 87's and 88's landed in Combat Chat 40; chat 89's five are now `data/c89/c89_five.diff`: DIFFCHECKS 283/283, 284-286 and 288-294 match); the bot presses none of these keys
there (its Enter is LEARN WHICH SPELL?'s and the results page's, both kept).

## Chat 88: the training hall's TRAIN NO, DROP and REMOVE, the inn's STAY NO, camp SAVE's Esc, the temple's VIEW and TAKE EXIT (checks 275-283; three differences)

Main path, each against the original in DOSBox, 3 of 3 and failing on a broken copy. **Matched, in the gate (DIFFCHECKS
279/279):** 275 the training hall's DO YOU WISH TO TRAIN? NO (nothing trained, the member still lit); 276 the inn's STAY?
NO (THEN YOU MUST LEAVE., the party a square east); 277 camp SAVE then Esc (ours with the QoL save list, the gate's
setting); 278 the temple's VIEW, EXIT, POOL, TAKE, EXIT, EXIT, RETRIEVE YOUR MONEY? YES, SHARE, EXIT; 279 the hall's DROP
... FOREVER? NO; 280 the hall's VIEW CHARACTER, EXIT TO DOS NO, REMOVE, ADD's EXIT and ADD (the member back last).

**Differences (ready diffs to Combat, lab `data/c88/`):**
- **The training hall's DROP and REMOVE** (`hall_drop_remove.diff`, party_menu.gd; landed in Combat Chat 40's 26a00d5; checks 281-283 joined the gate in main chat 89, DIFFCHECKS 283/283): DROP's
  YES asks again, ARE YOU SURE? (yellow) YES NO with NO lit (ours drops at the first YES); after a DROP or a REMOVE the
  member before the one gone is lit (ours keeps the row: the next action took the wrong member).
- **Camp SAVE's Esc** (`save_esc.diff`, camp_screen.gd; display, with the QoL save list off): the original saves nothing
  and asks QUIT TO DOS (NO lit), NO: the camp menu with VIEW lit; ours goes straight to the camp menu.
- **The temple's TAKE EXIT** (`temple_take_exit.diff`, temple_screen.gd; display): the original lights HEAL, ours TAKE.
  The original's temple menu also takes no Enter and no Left / Right (Q24 is for a script's menus: to the Lead).

**Seen, no check:** Esc at the inn's WHO WILL PAY? locks the original up (docs/original-bugs.md 16); ours ignores it.
**Keys:** `esc` in lower case (the replay maps only `esc`).

## Chat 87 (5): chat 86's three differences fixed (Combat Chat 39, 72d52ba): checks 250, 252, 253, 256-258 and 271 join the gate

Each 3 of 3 on origin/main after the fix; the full gate DIFFCHECKS 273/273.

## Chat 87 (4): the REST time after EXIT, the adventure menu's VIEW (checks 272-274)

Main path, coverage (no difference), each 3 of 3 and failing on a broken copy. **REST left by EXIT (272):** the time
set (00:00:10) isn't kept: REST opens at 00:00:00 again; MINS, INC, REST rests 5 minutes. **The adventure menu's VIEW
(outside camp; no check had it):** the same words as the camp's: DROP of the unreadied sword (273), TRADE of the
shield to BRAM (274).

## Chat 87 (3): the shop's BUY list reopened after NEXT and EXIT, the shop's VIEW without money (checks 270, 271; 271 a difference)

**The arms shop's BUY left by EXIT on page 2 (270, coverage, matched 3 of 3):** BUY opens on page 1 with the first
item lit again (fails on a copy reopening where it was left). **The shop's VIEW of a member with no money (271, main
path, the same difference as chat 86's 256):** the original offers VIEW:ITEMS EXIT in the shop too; ours' DROP opened
the money page. Chat 86's `view_money.diff` (with Combat) fixes it, 3 of 3; 271 joins with 256-258.

## Chat 87 (2): NO at an item's DROP, the shop's SELL and ID, the temple's two questions (checks 265-269)

Main path, coverage (no difference): each checked in DOSBox and matched at once, 3 of 3, and each fails on a copy
deliberately broken (recipes: ~/gbr/checks/README.md "Chat 87 (2)"). After NO the original keeps the item (or the
cure) lit and lights the menu's first word (READY; HEAL): camp DROP (265), the arms shop's SELL (266) and ID (267),
the temple's PAY FOR CURE (268) and CAST CURE ANYWAY (269); the next key acts on the same item or cure. Ours the same
(screens compared for 265). Enter does nothing on the original's item menu (seen).

## Chat 87: MEMORIZE reopened after a page turn, EXIT at PLACE, MEMORIZE and SCRIBE THESE SPELLS? NO, ALTER DROP's NO (checks 260-264; two display differences)

Main path, coverage (no state difference): each checked in DOSBox against the original and matched at once, 3 of 3,
and each fails on a copy deliberately broken (recipes: ~/gbr/checks/README.md "Chat 87"). **MEMORIZE left by EXIT
with page 2 showing and the light moved (260):** MEMORIZE opens on page 1 again with the page's last spell lit (fails on
a copy reopening on the page left). **EXIT at PLACE (261):** straight back to ALTER (not ORDER's menu), the order so far
kept. **MEMORIZE THESE SPELLS? NO (262):** back to MAGIC, the pick dropped (the book again with the slot free).
**SCRIBE THESE SPELLS? NO (263):** the pick dropped; SCRIBE again, the other spell, a rest: only it is scribed. **ALTER
DROP, NO (264):** the light stays on the member, DROP lit. **Two display differences (main path, the camp's ALTER;
ready diffs to Combat, `camp_screen.gd`, lab `data/c87/alter_both.diff`):** the original keeps "<NAME> / HAS BEEN
SELECTED" after EXIT at PLACE, through the camp menu and ALTER again (ours cleared it); after DROP's NO the original's
message area is empty from 36 ms on (read every 8 ms): ours said "<NAME> / BREATHES A SIGH OF RELIEF" (not in Pool).

## Chat 86: a fighter/magic-user with a clerical scroll, one scroll's two spells in turn, readied arrows' DROP, the adventure menu's ENLARGE, a scroll's EXIT, the scroll page's light, EXIT at WHOM, DISPLAY after a REST, VIEW's money words, VIEW's SPELLS (checks 245-259 but 255; 250, 252, 253, 256-258 differences)

Main path, coverage only (no fix): each checked in DOSBox against the original and matched at once, 3 of 3, and each
fails on a copy deliberately broken (recipes: ~/gbr/checks/README.md "Chat 86"). **A fighter/magic-user given a
clerical scroll (245, 243's reverse):** READY does nothing, no message; USE nothing (fails on a copy without READY's
class test). **One clerical scroll's two spells in turn (246):** the scroll's page lights its last spell; after CURE
LIGHT WOUNDS on ARN the second USE's CAST SPELL ON WHOM starts on ARN, the last target, not the caster (ours keeps the
sheet's target; fails on a copy resetting it). **Readied arrows (247):** DROP on a readied stack is refused with no
question (as 119's sword), HALVE keeps the light on the readied part down to 1, READY off, DROP asks YOUR 1 ARROW WILL BE
GONE FOREVER. **The adventure menu's ENLARGE on another member, then SHIELD (248):** the list comes back after the cast
with its last row lit; CEDRIC [12, 10, 1], LIRA [17, 5, 1] (fails on a copy starting the target on the first member).
**A scroll's target question left by EXIT (249):** the spell is kept; USE again lights the page's last spell and the
target starts on the caster. **A fighter/thief given a magic-user's scroll (251):** READY refused silently, USE nothing.
**The scroll page's light (250, a difference, main path):** the original lights the last spell wherever the scroll sits
in the item list; ours lit the item cursor's row, so a scroll on the first row cast its first spell (Combat's
`character_sheet.gd`: a one-line diff on the board; 250 joins when it lands). **219, 225, 226** (chat 83's MEMORIZE
paging and WHOM light) joined after Combat Chat 38's fixes. **dc_new.sh's shared game folder:** checks run side by side
through `DC_DATA` shared one game folder (a `cp -r` of the `cd/game` link), which made 219/225/226 look flaky; fixed in
the lab copy `data/c86/dc_new.sh`; the gate's diffcheck.sh was never affected. **EXIT at CAST SPELL ON WHOM (252 the adventure menu, 253 the camp; a
difference, main path):** the original builds the spell list again with its last spell lit; ours kept the row, so the
next CAST cast a different spell and the keys parted (Combat's `camp_screen.gd`: a diff on the board; 252-253 join when
it lands). **DISPLAY before and after a REST that ends an effect (254):** the original's own save of check 248's end:
both games list SHIELD, then not after 5 minutes; ENLARGE 10 -> 5 (ours' pages seen with `screen=`). **TRADE's EXIT:** both games go back to VIEW (seen; no check: the end state can't show it). **VIEW's money
TRADE and DROP (256-258, a difference, main path):** the original offers them only to a member carrying money (gems and
jewelry count) and goes back to VIEW when the last coin is dropped or traded; ours offered them to everyone and went back
to the coin list (Combat's `character_sheet.gd`: a diff on the board; 256-258 join when it lands). **VIEW of a caster with nothing memorized (259):** no SPELLS in either game. DIFFCHECKS
252/252.

## Chat 85: the camp's CAST list after a cast, STRENGTH twice, the adventure menu's HASTE, a cleric with a magic-user's scroll, BLESS after PRAYER (checks 240-244, matched)

Main path, coverage only (no fix): each checked in DOSBox against the original and matched at once, 3 of 3 (recipes:
~/gbr/checks/README.md "Chat 85"). **The CAST list after a cast (240):** the original rebuilds it with the last row lit,
not the row cast from (four spells, the second cast: the light on the last of three); ours does so since Combat Chat 18;
the check fails on a copy keeping the row. **STRENGTH twice on one member (241):** two records of 180 minutes, STR 18.
**HASTE from the adventure menu (242):** as the camp's, every member [39, 8, 21]. **A cleric given a magic-user's scroll
(243):** READY does nothing, no message; USE nothing. **BLESS after PRAYER (244):** both records kept. DIFFCHECKS 241/241.

## Chat 84: a second HASTE on a hasted member (checks 235, 236, a fix); CAST SPELL ON WHOM after MAGIC's EXIT, ENLARGE twice, ANIMATE DEAD's limits, a scroll of REMOVE CURSE (checks 233, 234, 237-239, matched)

Main path (the camp's CAST). **HASTE on a member already hasted (GAME.OVR 0xF8A5):** the common add (0x2C540) keeps the old record when the new one isn't longer, and the effect's handler is given the member's first Haste record: one already aged (power bit 0x10) ages nobody, so the new record stays at the plain power (DOSBox: ARN [39, 8, 21], LIRA's HASTE at magic-user 5: [39, 8, 21] and [39, 8, 5], age 19 kept; ours had aged him to 20, check 236). With an old record of 3 minutes it goes, the new one ages him (check 235, matched). Fixed in `spell_caster.gd` (Haste: only the first record of the type). **CAST SPELL ON WHOM after MAGIC's EXIT:** the light starts on the caster again (DOSBox: LIRA's ENLARGE on CEDRIC, EXIT to the camp menu, MAGIC, REDUCE: LIRA lit; check 233 matches on main and with Combat's `camp_whom.diff`, fails if the diff keeps the target past EXIT): the diff's clearing at EXIT is right. The spell list reopens with the light on its last row before the EXIT (SLEEP). **ENLARGE twice** on CEDRIC: two [12, 10, 1] records (check 234). **ANIMATE DEAD** at cleric 1 with two dead raises the first only (237); a dead half-elf and a dead elf both rise, no racial save (238). **A clerical scroll of REMOVE CURSE** read in camp (CEDRIC on ARN's readied cursed Long Sword): byte 54 cleared, the scroll gone (check 239). **A paladin can't reach level 9 in Pool:** START.EXE's experience table (image 0x10863, 56 bytes a class) has -1 for every paladin and ranger level, so neither class trains at all (ours reads the same table: `class_tables.gd`); the paladin's cleric spells can't come up in Pool.

## Chat 83: ANIMATE DEAD (check 231, a fix); HASTE on a slowed member, the magic-user's DETECT MAGIC and DISPEL MAGIC (checks 228-230, matched)

Main path (the camp's CAST). **ANIMATE DEAD (GAME.OVR 0x29087):** up to the caster's level of dead members (status 6, record +0x9F 0), in party order, rise: each takes the caster's side (+0x10E, +0x10F 1), +0x76 2, +0x6B 0, base movement +0x72 6, an empty memory, morale +0x84 0xB2 (over 0x7F) or 0xB3, +0x9F 4; 0x2C753 stands it up at full HP (+0x10D 1); the effect 0x20 for no time at power (old +0x10E << 4) + level goes on through the common add ("IS ANIMATED") and the status is 1, ANIMATED. DOSBox (check 202's start, CEDRIC at cleric 5 with ANIMATE DEAD, ARN dead at 0 HP): ARN ANIMATED, HP 14 of 14, [0x20, 0, 5]; the bytes as read. Ours put effect 0x20 on every living member and left ARN dead. **Fixed** in spell_caster.gd; check 231 3 of 3, fails on the code before. **Matched at once:** 228 HASTE with ARN slowed (his Slow lifted, no haste, no year; the next four hasted), 229 the magic-user's DETECT MAGIC ([5, 6, 3] at magic-user 3), 230 the magic-user's DISPEL MAGIC (at magic-user 6 on ARN's Protection from Evil power 1: gone).

## Chat 83: FRIENDS cast twice (checks 223, 224); REDUCE (check 227, a fix); CAST SPELL ON WHOM's light (checks 225, 226, Combat's)

Main path (the camp's CAST). **FRIENDS twice** (check 199's start, LIRA with two FRIENDS): at magic-user 3 the original keeps two records [14, 3, 18] and [14, 3, 24], CHA 25 (check 223); at magic-user 12 with a 5-minute REST between, the longer recast removes the old record, whose end handler gives back 18 after 0x283F1 raised it: [14, 12, 24], CHA 18 (check 224). Both matched on chat 83's add-effect fix and fail on the code before. **REDUCE (GAME.OVR 0x28387):** the target saves against spells (0x2BC4D: kind 4, no bonus); failing, an ENLARGE on it is lifted through 0x2BF6B ("IS CURED", the first record removed, the strength given back) and "HAS BEEN REDUCED"; Reduce adds no effect of its own. Ours added effect 13 for 10 minutes and left the ENLARGE. **Fixed** in spell_caster.gd; **check 227** (CEDRIC enlarged in the start's .SPC, LIRA's REDUCE on him: no record left) 3 of 3, fails on the code before. **CAST SPELL ON WHOM** (Combat's camp_screen.gd): the light starts on the last target picked since MAGIC was opened (LIRA's ENLARGE on CEDRIC, then REDUCE: the light on CEDRIC, so Home x2 reached ARN: check 225, REDUCE on ARN, nothing; 226, SELECT at once: CEDRIC's ENLARGE gone); after EXIT the camp menu has the caster lit. Ours starts on the caster every time. Checks 225 and 226 match with Combat's diff (`~/gbr/lab/data/c83/camp_whom.diff`; DIFFCHECKS 223/223 with it); a request to Combat.

## Chat 83: spells picked under MEMORIZE and not rested for (checks 220-222, a fix); the MEMORIZE list's PREV (check 219, Combat's)

Main path (the Stage 1 match's p36h1: ELWEN's 7:17 MEMORIZE; DOSBox from `data/c83/mem_start`, the Player's s27t checkpoint with ELWEN's memory emptied). **(1) The record's 0x80:** a spell picked and not yet memorized is written as 0x80 + its id (ELWEN's MAGIC MISSILE 143); ours wrote the bare id (a save made before the rest loaded with the spell ready) and read 0x81.. as spell 129... **Fixed** in `PartyMember` (`from_record` / `to_record`: id + LEARNING <-> 0x80 + id). **(2) The picks are gone by the next camp:** MEMORIZE MAGIC MISSILE, YES, EXIT the camp, ENCAMP, SAVE: not in her record; the save from (1) loaded, ENCAMP: gone (REST TIME 00:00:00; after a 5-hour rest still gone). Ours kept them (it dropped them only after an interrupted rest). **Fixed** in main.gd's `_make_camp` (`cancel_learning` for each member). Checks: **220** (pick, EXIT, F2: [143]), **221** (the 143 save loaded, ENCAMP, EXIT, F2: []), **222** (pick, EXIT, ENCAMP, EXIT, F2: []); each 3 of 3, each fails on the code before. **(3) The list's PREV (Combat's camp_screen.gd):** the light keeps its screen row on NEXT and PREV; landing on a level heading, NEXT moves it to the spell below and PREV to the spell above (ELWEN's ANIMATE DEAD, PREV: SLEEP above "2ND LEVEL"; CEDRIC's CAUSE BLINDNESS, PREV: RESIST COLD); PREV is offered only with a spell above the page (ELWEN's list at top 1, only "1ST LEVEL" above: MEMORIZE NEXT EXIT; CEDRIC's at top 5: PREV). Ours moved the light down on both and offered PREV at top 1: p36h1's keys picked SHIELD, not MAGIC MISSILE. **Check 219** (p36h1's keys #819-#881 from `mem_start`: [129, 131 x3, 143, 149 x2, 151 x3, 170 x2]) matches 3 of 3 with Combat's diff (`data/c83/camp_paging.diff`) and main's fix together; a request to Combat.

## Chat 83: an effect cast twice (check 218, a fix)

Main path (the camp's CAST; also every fight's spell on a figure already under it). **Found in DOSBox:** CEDRIC casting BLESS twice in camp leaves two [1, 6 minutes, 1] records in each member's .SPC. The original's common add (GAME.OVR 0x2C540) finds the member's first record of the type (START.EXE 0xba:0x2199) and removes it (0x2AF10) only when the new one lasts longer (the old one not 0) or the new one is 0; then 0x2BD3C always appends the new record at the list's end. Ours merged them into one with the longer minutes. **Fixed** in `SpellCaster.add_affect` (main's file; Combat's fight code calls it too); DIFFCHECKS 216/216 with the fix, check 218 3 of 3, and it fails on the code before. **Not checked:** a longer recast (the old record removed, its end handler run: FRIENDS' charisma, ENLARGE's strength), fights.

## Chat 82: the records' cached THAC0 and AC (+0x110, +0x111): TRAIN leaves them stale (checks 214, 215, a fix), ADD_NPC refreshes them (216, a fix); PARTY_STRENGTH reads them (Combat Chat 37's p36h1 request)

Main path (the Stage 1 match's segment 27). **Found in DOSBox** (lab `data/c82/rec.py` reads a party record live by its name; `recpoke.py` writes one byte): the original keeps a cached THAC0 (+0x110) and AC (+0x111) in each record and works them out again only at START.EXE 0xba:0xbb8 (and 0xba:0x0 for a readied weapon), called from VIEW's page (GAME.OVR 0x2165C), READY (0x224AF), TRADE (0x2280B), coin DROP (0x237A1), the gem and jewel appraisal (0x26ECA), ADD_NPC (0x3933), a fight's setup (0xD8DA) and effect handlers. **Seen not to refresh:** a load, ENCAMP, MAGIC MEMORIZE (with YES), REST, either hall's TRAIN (fighter, magic-user with LEARN, a multi-class), BEGIN ADVENTURING, the inn's pay, a step, an encounter whose monsters flee; a READY that unreadies (check 180's original: LIRA's 43 kept). **p36h1 replayed in the original from the Player's log** (`data/c82/replay_log.py`, the graveyard save, seed 26a10001): ARN's and LIRA's caches stale from the fighters' hall to the band (45 and 43, fresh 46 and 44), so PARTY_STRENGTH at 7:26 is 49 (ours 51): ECL7 block 26 halves it (0xAC11): 24 nomads, ours 25. GAME.OVR 0x200C reads the cache.
- **Ours:** `PartyMember` keeps the cache equal to the live values except while frozen: TRAIN freezes it (`freeze_cache`), a loaded record whose cache differs from the live values keeps its own, a fight's setup (`_start_event_fight`) and ADD_NPC thaw it (`refresh_cache`); `party_strength` and saves (`to_record`) read `cached_thac0_60` / `cached_ac_60`. **p36h1 now matches 16372+ of 16374 draws** (was 3932: the band's size); what remains at its end is ELWEN's memorized spells (statediff).
- **statediff `--cache`** compares +0x110/+0x111, for a check folder with a `cache` file (diffcheck.sh passes it). With it on for all 213: 54 (fixed: ADD_NPC), 131, 138, 153 (VIEW's and the appraisal's refresh: in Combat's character_sheet.gd, temple_screen.gd, shop_screen.gd; request on the board, a three-line diff that makes all three match) and 180 (an unreadying READY doesn't refresh: needs the cache kept apart from the live values everywhere) differ; so only checks that ask compare it.
- **214** (check 103 with `cache`: THRENDER GRONE's level 3 TRAIN, cached THAC0 41 kept, base 42) and **215** (check 96 with `cache`: level 2, 41 kept): without the fix ours 43 and 42. **216** (check 54 with `cache`: MAD MAN joins; the monster record's own +0x110 is 149, an editor leftover; the original's ADD_NPC works it out: 41): without the ADD_NPC refresh ours 149. Each 3 of 3.
- **217 (ready, not in the gate)**: the camp's CURE BLINDNESS (CEDRIC, cleric 5, id 37 in +0x28) on ARN holding two blindness records (.SPC [0x21, 60 min, power 1], [0x21, 120, 2]): the original lifts the first, the 120-minute one stays (GAME.OVR's handler as the temple's). Ours lifted every 0x21 (fixed in spell_caster.gd), but ours' .SPC loader (`SpecialAffects.add_records`, Combat's) keeps only one record per type, so ours ends with none: the check waits for the loader (request to Combat). Lab `data/c82/chk217`.

## Chat 81: the camp's CAST of PROTECTION FROM GOOD, DETECT INVISIBILITY, MIRROR IMAGE (checks 196-198), FRIENDS (199, 200, a fix), PRAYER (201), DISPEL MAGIC (202, 203, a fix) HASTE (204, 205, a fix), INVISIBILITY 10' RADIUS (207), PROTECTION FROM NORMAL MISSILES (208), SPIRITUAL HAMMER (209, 210, a fix), REMOVE CURSE (211, 212, a fix), PROTECTION FROM EVIL 10' RADIUS (213)

All against the original in DOSBox (3:0, tpseed 11111111), from checks 192's and 193's starts; recipes in ~/gbr/checks/README.md "Chat 81", the lab's `data/c81/`. All main path (the camp's spells).
- **196-198, 201**: PROTECTION FROM GOOD on ARN (effect 9, 9 minutes, power 3), DETECT INVISIBILITY (24, 15, 3), MIRROR IMAGE (28, 6, 3: no image dice in camp), PRAYER at cleric 5 (49, 5, 5). Matched at once.
- **199, 200 (Friends, a fix)**: GAME.OVR 0x283F1: the caster's charisma + 2d4, at most 25, then the common cast (0x278DB) adds effect 14 with the old charisma as its power; 0xF231, its end, puts it back. Ours added the effect only (power = level). `SpellCaster.cast_outside` and `ended`.
- **202, 203 (Dispel Magic, a fix)**: GAME.OVR 0x293A0: each of the target's effects with a power below 255 (the racial ones are 255) goes on a d100 at most 50, + 5 a caster level above the power's low four bits, - 2 a level below; "IS AFFECTED" when one went. Ours did nothing in camp. **Combat's Dispel Magic clears every effect, the racial ones too, with no dice** (combat_spells.gd: request to Combat).
- **204, 205 (Haste, a fix)**: the first (level) members in party order (DORN, sixth, not at 5; LIRA herself not at 3); the effect's handler GAME.OVR 0xF8A5 runs at once: a power without bit 0x10 gets it, "AGES", the record's age word (0x30) + 1, once per effect (power 5 -> 21). Ours hasted everyone at power 5 and aged nobody. **statediff.gd compares age now** (break test 174/194). A Potion of Speed in camp (check 186) stays at power 12, no ageing. Combat's Haste already ages at its first round (combat_spells.gd `adjust_round`, Combat's reading of the same handler).
- **207, 208**: INVISIBILITY, 10' RADIUS at magic-user 5 reaches all six (effect 25, power 5: only Haste stops at the level); PROTECTION FROM NORMAL MISSILES on CEDRIC (41, 50 minutes, power 5). Matched at once.
- **209, 210 (Spiritual Hammer, a fix)**: the effect's handler (GAME.OVR 0xF420) runs as it is added: unless the member has the spell's hammer or 16 items, a record goes on the end of his list (type 0x14, name words 0x14 0xF3, +1, bytes 61-62 0x17 0x89, no name, weight or price, not readied); with its end flag it takes the hammer away (after a 5-minute REST: gone). Ours made no hammer. Combat's cast still makes none (its "Not yet"; the request to Combat).
- **211, 212 (Remove Curse, a fix)**: GAME.OVR 0x29558, as the temple's (temple_screen.gd): effect 0x24 (Bestow Curse) goes if there is one ("IS UN-CURSED"), else the first carried item with its curse byte (54) set loses it ("'S ITEM IS UN-CURSED"; ARN's cursed Long Sword, still readied). Ours did nothing in camp. **213**: PROTECTION FROM EVIL, 10' RADIUS on one member (45, 10 minutes, power 5). Matched at once.
- Not checked: Friends cast twice (the second raise and the effect's merge), Haste on a slowed member in camp (ours ends the Slow, as combat), what 0xb0:0x2a (Dispel's removal) runs (ours runs the effect's end); the paladin's cleric spells (chat 80's note).

## Chat 80: the camp's USE of a clerical scroll (check 185), of a Potion of Speed (check 186, a fix) and of three more item spells (checks 187-189); the camp's CAST of RESIST COLD, DETECT MAGIC and RESIST FIRE at cleric level 3 (checks 190-192), STRENGTH, INVISIBILITY, FIND TRAPS (checks 193-195)

Both against the original in DOSBox (3:0, tpseed 11111111), from checks 130's and 167's starts; recipes in ~/gbr/checks/README.md "Chat 80", the lab's `data/c80/`.
- **185**: CEDRIC (cleric 1) reads a Clerical Scroll of PROTECTION FROM EVIL (spell 6) on ARN: effect 8 for **18 minutes, power 6**, as a magic-user scroll's (checks 179/180). Matched at once (chat 79's fix covers it), 3 of 3; one Home fewer (BRAM) differs; without chat 79's fix differs (3 minutes, power 1).
- **186**: LIRA (fighter/magic-user 1) drinks a Potion of Speed in camp: effect 39 for 10 minutes (5d4), **power 12**. **Ours differed** (power 6: chat 79's fix gave every item's spell 6). **The rule**, START.EXE 0xba:0x26c2 (image 0x3262), the level any spell is cast at: the spell's class byte (DS:0x31FA + 16 x id; read live: ids 1-8, 22-28, 36-44, 56 class 0; 9-21, 29-35, 45-55 class 1; 57-67 class 2) gives the cleric level (+0x96) for 0, the magic-user level (+0x9B) for 1, **12 for 2** (the item spells: Speed, Neutralize Poison, Giant Strength, the javelin's lightning, Paralyzation, Healing, Disappearance, Missiles, Magic Missiles, Displacement, Bodily Health); then, while an item is in use (DS:0x6DBF) and the class is below 2, **6**. The Speed handler (GAME.OVR 0x29E1A) goes through the common cast 0x278DB, whose level override ([bp+0x10]) is 0 there, so 0x26c2 gives the power passed to the add-effect 0x2C540. **Fix:** `PartyMember.caster_level` gives 12 for class 2 (in combat too: the item spells' power, ranges and table durations); `SpellCaster.cast_outside` casts an item's spell at 6 only below class 2. 3 of 3; tpseed 22222222 differs (13 minutes).
- **187**: the same start, the potion's byte 61 made 86 (Disappearance, spell 63): every member gets effect 71, each its own (1d10+10) x 10 minutes (LIRA 200, ARN 110, BRAM 190), power 12. Matched (with 186's fix); another seed differs; without the fix differs (power 6).
- **188**: byte 61 made 81 (Neutralize Poison, spell 58), LIRA at 1 HP of 30, not poisoned: CAST SPELL ON WHOM (on LIRA), SELECT: 1d4 + 8 healed (1 -> 12; GAME.OVR 0x29E65, chat 27's reading confirmed). Matched; another seed differs.
- **189**: byte 61 made 90 (Bodily Health, spell 67, the Manual's): effect 4 for 1440 minutes, power 255, the item gone. Matched; without the USE differs.
- **190-192** (check 173's start with CEDRIC's memorized spell changed): RESIST COLD on ARN (effect 10, 10 minutes, power 1); DETECT MAGIC (no target: effect 5 on CEDRIC, 10 minutes, power 1); RESIST FIRE with CEDRIC at cleric level 3 (the list gets a 2ND LEVEL heading above 1ST, in record order; effect 20, 30 minutes, power 3). All matched at once; another target, no CAST, level 2: each differs.
- **193**: LIRA made magic-user 3 with STRENGTH memorized, on CEDRIC with STR 12: 17 (a cleric's 1d6), effect 38 for 180 minutes, the old strength kept in the record's power; her only spell cast, the original goes back to the magic menu (one EXIT fewer). With STR 18 the dice can't show (a non-fighter stops at 18): the start lowers it. Another seed differs (15).
- **194**: the same with INVISIBILITY on CEDRIC: effect 25, 0 minutes (until broken), power 3. **195**: CEDRIC (cleric 3) FIND TRAPS: effect 19 on himself, 30 minutes at level 2 and 3 alike, power 3. Both matched at once; another target, level 2 differ.
- Not checked: the paladin's cleric spells (0x26c2 reads only +0x96, the cleric level; ours takes paladin level - 8) and the ranger's; combat's scroll USE still at the reader's level (Combat's request, chat 79).

## Chat 79: the camp's USE of a Magic User scroll (checks 179 and 180, a fix), money TRADE to a member who can't carry it (ready check 181, to Combat), the silver shop's SELL (check 182), a buff CAST with SEARCH on then a step (check 183), a scroll's combat-only spell in camp (check 184)

Main path, against the original in DOSBox (lab `data/c79/chk179`, `chk180`, links in `data/c79/cd/`), tpseed 11111111, check 159's start (LIRA, fighter/magic-user 1, with a read scroll of PROTECTION FROM GOOD and SHOCKING GRASP).

- **179**: ENCAMP, End x4 (LIRA), VIEW, ITEMS, READY (the long sword off: a scroll takes both hands), End x4, READY (the scroll), USE (LIRA'S SPELLS ON SCROLL, in the record's order, the light on the last line), Home, CAST, Home x2 (CEDRIC), SELECT (back to the items, the scroll WITH 1 SPELL), EXIT x3, save: CEDRIC's .SPC holds effect 9 for **12 minutes, power 6**. **Ours differed** (2 minutes, power 1: LIRA's magic-user level). **Fix:** `SpellCaster.cast_outside` casts a spell from an item at level 6 (spell_caster.gd). 3 of 3 with it; without it differs; one Home fewer (ELWEN) differs.
- **180**: the same with LIRA's magic-user level (+0x9B) made 8: the original still 12 minutes, power 6, so a scroll's level is a fixed 6 (not the reader's level, not "at least 6"); ours without the fix 16 minutes, power 8. 3 of 3 with it.
- **181** (ready, not in the gate: Combat's file): the view page's money TRADE to a member who can't carry it: check 178's start with DORN's platinum 30000: ENCAMP, Home (DORN), VIEW, TRADE, End (ARN), SELECT, Enter, 30000, Enter (refused: nothing moves, no message on the screen), Enter, 3000, Enter, Enter, 3000, Enter (both taken: ARN's cached word never rises, GAME.OVR 0x250D5), EXIT x4, save: ARN 6000, DORN 24000. Ours moves the 30000 (then the gold). The fix (one test in character_sheet.gd) is with Combat (board); 3 of 3 with it. Lab `data/c79/chk181`, the diff `data/c79/chk181_fix.diff`.
- **182** (3:0 the silver shop's SELL): check 157's start: Up, YES, End x4 (LIRA), VIEW, ITEMS, End x2 (SHORT BOW), SELL (7 gold, as the arms shop's), YES, EXIT x3, save. Matched at once, 3 of 3; NO differs.
- **183** (3:0 the adventure menu's CAST of a buff with SEARCH on, then a step): check 173's start: SEARCH, End x2 (CEDRIC), CAST, End (PROTECTION FROM EVIL), CAST, Home x2 (ARN), SELECT, EXIT, Up (a searching step: 10 minutes, into the arms shop's square), NO, save: ARN's 3-minute effect gone, 06:10. Matched at once, 3 of 3; without SEARCH differs (the clock).
- **184** (3:0 the camp's USE of a scroll's combat-only spell): check 179's keys to USE, CAST on SHOCKING GRASP: THAT ITEM / IS A COMBAT-ONLY ITEM... / USE IT?, YES: the spell gone, the scroll WITH 1 SPELL. Matched at once, 3 of 3; NO differs.
- Not checked: whether a wand or potion used by a spell caster also casts at 6 (the fix assumes so: ours already gave 6 to anyone who casts no spells, the original's rule for items); combat's scroll USE (combat_spells.gd, Combat's file) still takes the reader's level: to Combat.

## Chat 78: the camp's DROP of a stack (check 169), the adventure menu's CAST (check 170), a combat-only spell there (check 171), ALTER SPEED (check 172, a fix), CAST PROTECTION FROM EVIL on another member (check 173), ENLARGE and SHIELD (check 174), an effect running out in REST (check 175), the shop's POOL, TAKE and SHARE (check 176), back for the money (check 177), the view page's money TRADE and DROP (check 178)

Main path, against the original in DOSBox (lab `data/c78/chk169`, links in `data/c78/cd/`), tpseed 11111111, both from check 165's start.

- **169** (3:0 the camp's DROP of a stack): ENCAMP, End x4 (LIRA), VIEW, ITEMS, End x3 (10 ARROWS), READY (off), DROP: YOUR 10 ARROWS WILL BE GONE FOREVER / DROP IT? YES NO (no count asked: the whole stack goes), YES, EXIT x3, save. Matched at once, 3 of 3; without DROP, YES differs.
- **170** (3:0 the adventure menu's CAST, outside camp): check 102's start (ARN at 5 HP): End x2 (the party cursor to CEDRIC), CAST (his memory, on the last line), CAST (CURE LIGHT WOUNDS), Home x2 (ARN), SELECT (5 -> 8, one d8; the list comes back), EXIT, save. Matched at once, 3 of 3; tpseed 22222222 and BRAM as the target differ.
- **171** (3:0 the adventure menu's CAST of a combat-only spell): check 102's start: End x4 (LIRA), CAST (SLEEP her only spell), CAST: SLEEP / IS A COMBAT-ONLY SPELL... / LOSE IT? YES NO; NO keeps it (the list again), CAST, YES loses it (the list closes), save. Matched at once, 3 of 3; NO then EXIT differs.
- **172** (3:0 the camp's ALTER SPEED): check 102's start (speed 0): ENCAMP, ALTER, SPEED (GAME SPEED = 0 (0=FASTEST 9=SLOWEST), SLOWER EXIT), SLOWER x3, FASTER, EXIT x3, save: the original's save has **2 in cell 0x49FC** (SAVE writes DS:0x49E2 into the live script memory, GAME.OVR 0x1FECE, high byte 0). **Ours differed (0): its quick save kept the speed only in [qol] speed**, its original-format save only in the file's copy. **Fixed** (main.gd `_quick_save` and `_save_original` write the speed into the live cell, as the original). Then 3 of 3; without FASTER differs (3). Main path: only the save's contents (no script reads 0x49FC that we know of); DIFFCHECKS 172/172.
- **173** (3:0 the camp's CAST PROTECTION FROM EVIL on another member): check 102's start with CEDRIC given spell 6 (+0x28): ENCAMP, End x2, MAGIC, CAST, End (the list wraps from its last line to PROTECTION FROM EVIL), CAST, Home x2 (ARN), SELECT, EXIT x3, save: ARN's .SPC holds effect 8 for 3 minutes, power 1. Matched at once, 3 of 3; BRAM as the target differs.
- **174** (3:0 the camp's CAST ENLARGE on another member, then SHIELD): check 102's start with LIRA given ENLARGE (+0x2A = 12) and SHIELD (+0x29 = 19): ENCAMP, End x4, MAGIC, CAST, Home (ENLARGE), CAST, Home x2 (CEDRIC), SELECT, Home (SHIELD: after a cast the light stays on the same line), CAST (the caster, no question), EXIT x3, save: CEDRIC effect 12 for 10 minutes (STR 18/00 unchanged: already above Enlarge's level-1 target), LIRA effect 17 for 5 minutes. Matched at once, 3 of 3; ELWEN as the target differs.
- **175** (3:0 an effect running out in the camp's REST): check 173's cast, then EXIT x2, REST, MINS, INC x2 (10 minutes: five a step), REST, save: 06:10, ARN's 3-minute effect gone, no healing in 10 minutes. Matched at once, 3 of 3; 5 minutes differs (the clock).
- **176** (3:0 the arms shop's POOL, TAKE and SHARE): check 156's start (DORN holds all the money: 3 gold, 1000 platinum): Up, YES, POOL (the menu gains TAKE and SHARE), TAKE, End (PLATINUM), Enter, 400, Enter (to ARN), EXIT, SHARE, EXIT: YOU HAVE LEFT SOME MONEY HERE... GO BACK AND GET YOUR MONEY? NO; save. The original's SHARE is uneven: ARN 1 gold 500 platinum, BRAM and CEDRIC 1 gold 100, ELWEN and LIRA 100, DORN nothing, 100 platinum left behind. Ours matched at once, 3 of 3; TAKE 300 differs.
- **177** (3:0 the arms shop, back for the money SHARE left): check 176 to the question, YES: the pile shows PLATINUM 100 and **JEWELRY 44936**, and SHARE has given every member jewelry up to his load (ARN 3999 ... DORN 4503: check 110's word wrap on the load word), so every TAKE (100 or 10 platinum, by ARN or BRAM, 1 jewelry) is refused with no message; EXIT, EXIT, NO, save. Matched at once, 3 of 3; without SHARE the TAKEs go through and it differs. The jewelry is the original's bugs #9/#10 (docs/original-bugs.md: SHARE's wrap on the stale load word); the gate runs with the bugs on.
- **178** (3:0 the view page's money TRADE and DROP): check 156's start: ENCAMP, Home (DORN), VIEW, TRADE, End (ARN), SELECT, Enter (PLATINUM), 250, Enter, End (GOLD), Enter, 5 (more than his 3: all go), Enter, EXIT, EXIT, DROP, Enter, 100, Enter, EXIT x3, save: ARN 3 gold 250 platinum, DORN 650 platinum. Matched at once, 3 of 3; 2 gold differs.
- Not in the gate (they repeat check 116, chat 67): LIRA's short bow refused while her long sword is readied and the sword refused while the bow is; and (lab `data/c78/chk171r`) ARN's bow refused with the shield readied, the shield refused with the bow: both matched 3 of 3.

## Chat 77: CAST READ MAGIC then SCRIBE from an unread scroll (check 162), the shop's SELL (163), the shop's ID of a scroll then SCRIBE (164), TRADE of a stack (165), a Potion of Healing's USE (166), a Potion of Giant Strength's (167, 168); the checks run ours with QoL off

Main path, against the original in DOSBox (lab `data/c77/chk162`, links in `data/c77/cd/`), tpseed 11111111.

- **162** (3:0 the camp): check 159's start with LIRA's scroll unread (byte 53 = 6) and READ MAGIC memorized (+0x2B = 18): ENCAMP, End x4, MAGIC, CAST, CAST (on herself, at once), SCRIBE (PROTECTION FROM GOOD, SHOCKING GRASP listed), Home, SCRIBE, EXIT, EXIT, YES, REST, REST (4:15), EXIT x2, save. The original: 17 in the book, the scroll 210 with 20 and **byte 53 cleared** (read), READ MAGIC gone from memory, no affect left in the .SPC. Ours matched, 3 of 3; without the CAST differs.
- **The gate's settings (a check-script change):** the first run differed: ours' REST put the cast READ MAGIC back (4:30 of rest, +0x2B = 18) because ours ran with the release's QoL defaults (REST REMEMORIZES on). `diffcheck.sh` now writes ours' settings.cfg with every QoL switch that changes play off, the same list as segment.py's `QOL_OFF` (rememorize, fix, magic_menu, aim_skips_party, start_memorized, quick_bandages, smart_quick, smart_monsters): the 161 earlier checks still match (161/161); the deliberate-break test 142/162. Not a game difference: no code change.
- **163** (3:0 the arms shop, SELL): check 156's start: Up, YES, End x4 (LIRA), VIEW, ITEMS, End x2 (SHORT BOW, not readied), SELL (I'LL GIVE YOU 7 GOLD PIECES), YES (paid as 1 platinum and 2 gold), SELL on the readied 10 ARROWS (nothing happens), READY (off), SELL (0 GOLD PIECES), YES, EXIT x3, save. Matched at once, 3 of 3; SELL of the still-readied stack with YES differs (ours too keeps it).
- **164** (3:0 the arms shop's ID of an unread scroll, then SCRIBE): check 156's start with LIRA's gold 500 and the unread scroll (byte 53 = 6, spells 17, 20): VIEW, ITEMS, End x4, ID (FOR 200 GOLD PIECES), YES (MAGIC USER SCROLL WITH 2 SPELLS: byte 53 cleared), EXIT x3, ENCAMP (the shop's pick carried over: End x4 lands on CEDRIC; SCRIBE on a cleric does nothing), End x2, MAGIC, SCRIBE (both spells listed), Home, SCRIBE, EXIT, EXIT, YES, REST, REST (4:15), save: 300 gold left as 60 platinum, 17 in the book, the scroll 210. Matched at once, 3 of 3; without the ID differs.
- **165** (3:0 the camp's TRADE of a stack): check 156's start: ENCAMP, End x4 (LIRA), VIEW, ITEMS, End x3 (10 ARROWS), READY (off), TRADE (TRADE WITH WHOM?, the cursor on LIRA), End (DORN), SELECT: the whole stack of 10 moves to DORN, unreadied. Matched at once, 3 of 3; to ELWEN differs.
- **166** (3:0 the camp's USE of a Potion of Healing): no save of ours had one; the record (type 70, byte 60 one charge, byte 61 = 85: item spell 62, value 200, unread) copied from a Player save, appended to LIRA with HP 1 of 9: ENCAMP, End x4, VIEW, ITEMS, End x4 (POTION), USE (**nothing while the potion isn't readied**), READY, USE (the potion gone, no message on the list), EXIT x2, save. tpseed 22222222 (simulated so the two d4 draws are low: 0, 1; the original's trace: two draws of 4 at OVR 0x2A001): 2d4+2 = 5, HP 6 (tpseed 11111111 gives 8, the maximum: a cap could hide an error). Ours matched at once, 3 of 3; USE without READY differs (HP 1).
- **167** (3:0 the camp's USE of a Potion of Giant Strength): a Player save's record (byte 61 = 82: spell 59; link bytes zeroed) appended to LIRA (long sword only): ENCAMP, End x4, VIEW, ITEMS, End x4, READY, USE, EXIT x3, save: STR 21 (exceptional byte cleared), affect 38 for 70 minutes, power 76 (the minutes from one d4 draw at OVR 0x2783D: tpseed 22222222 gives 50). Matched at once, 3 of 3; tpseed 22222222 differs.
- **168** (the same potion on ARN, long sword and shield readied): READY refused without a message (no free hand), USE does nothing: STR 18(00) kept. Matched at once, 3 of 3; with the shield unreadied first differs (STR 21).

## Chat 76: the shop's HALVE and JOIN (check 156), the silver shop's BUY of a ring (check 157), MEMORIZE then REST (check 158), SCRIBE from a scroll (check 159, a fix; ready check `scrord` for Combat), the temple's RAISE DEAD (check 160), SCRIBE using up a one-spell scroll (check 161); DIFFCHECKS 161/161

All main path, each against the original in DOSBox (lab `data/c76/chk156`-`chk159`, links in `data/c76/cd/`), tpseed 11111111.

- **Check 156, HALVE and JOIN** (3:0 the arms and armour shop): check 154's start (LIRA's 10 arrows, readied): Up, YES,
  End x4 (LIRA), VIEW, ITEMS, End x3 (the arrows), HALVE (5 readied, 5 not), HALVE (3 readied, the new 2 inserted after it,
  then the 5), End (the 2), JOIN (all three into the 2: one stack of 10, not readied), EXIT x3, F2 (the original: ENCAMP,
  SAVE F). Matched at once, 3 of 3; JOIN on the readied 3 differs (readied).
- **Check 157, the silver shop's BUY** (3:0): check 27's start with DORN given 1000 platinum: Up, YES, End x5 (DORN), BUY
  (the list opens on page 2: BUY PREV EXIT), End x10 (SILVER RING, 90), BUY, Home x4 (20 SILVER ARROWS, 20), BUY, EXIT x2,
  F2: 22 platinum paid (110 gp), the ring unidentified (words 0.66.177). Matched at once, 3 of 3; one Home fewer (a quarrel)
  differs. No jewel is sold in Pool's shops; the ring is the silver shop's one piece of jewellery.
- **Check 158, MEMORIZE then REST** (3:0 camp): check 157's start with LIRA's memory cleared (+0x2B = 0): ENCAMP, End x4,
  MAGIC, MEMORIZE (the list opens on its last line, SLEEP), Home (SHIELD), MEMORIZE, EXIT, EXIT, YES, REST (4:15 offered),
  REST (06:00 -> 10:15), EXIT x2, F2: SHIELD (19) memorized. Matched at once, 3 of 3; SLEEP instead differs.
- **Check 159, SCRIBE** (3:0 camp): check 158's start with a read Magic User Scroll appended to LIRA's items (byte 53 = 0,
  spells 17 and 20, word 48 = 211 "WITH 2 SPELLS"): ENCAMP, End x4, MAGIC, SCRIBE, Home (PROTECTION FROM GOOD), SCRIBE,
  EXIT, EXIT, YES, REST, REST (4:15), EXIT x2, F2: 17 in the book, the scroll kept with 20 and word 48 = 210. **Ours left
  word 48 at 211 (the difference; main path): fixed.** The original spends a scroll spell through GAME.OVR 0x2A2A2: the
  last of bytes 60-62 holding the spell is emptied, byte 48 counts one down, and below 210 the scroll is removed whatever
  its slots hold (a made-up 212 scroll with one spell stayed, 211 and empty; a 210 scroll is gone): `PartyMember.
  spend_scroll_spell` (ours removed it when all three slots were empty and didn't count the word down). 3 of 3; SCRIBE of 20
  instead differs. An unread scroll (byte 53 = 6) offers nothing to SCRIBE in the original either (no message seen).
- **Check 161, SCRIBE from a one-spell scroll:** check 159 with the scroll's spells 20, 0, 0 and word 48 = 210, no Home:
  20 in the book, the scroll gone (210 - 1 < 210). Matched at once, 3 of 3 (ours removed it before the fix too); without
  the REST differs.
- **Check 160, RAISE DEAD** (3:0 Tempus' temple): check 155's start (RHIANNON dead, +0x10C = 6, with the poison 0x37 in
  her .SPC): check 144's walk, YES, POOL, End x2 (RHIANNON), HEAL, End x6 (RAISE DEAD), HEAL (WILL ONLY COST 5500 GOLD
  PIECES), YES (RHIANNON / IS CURED.: no survival roll seen), EXIT, SHARE, EXIT, NO, F2: OKAY, HP 1, CON 14 -> 13, the
  poison record gone. Matched at once, 3 of 3; NO at PAY FOR CURE differs.
- **The shop's OVERLOADED** (check 154's BUY of a sixth PLATE MAIL): no text caught on the original's screen even 0.02 s
  after the key (GAME.OVR holds "Overloaded" at 0x250CB and 0x25707); ours flashes the same word: display only, left.
- **Ready check `scrord` (for Combat, camp_screen.gd):** the same with the scroll's spells 20, 17. The original lists a
  scroll's spells in record order, a level heading wherever the level changes (17, 34, 20 shows 1ST PROTECTION FROM GOOD /
  2ND STINKING CLOUD / 1ST SHOCKING GRASP), the cursor on the last; ours sorts them by number, so Home picks 17, not 20
  (`DC_DATA=<lab>/data/c76/cd DIFFCHECK_ONLY=scrord bash data/c52/dc_new.sh <repo>`; differs now by the scroll's slots).

## Chat 75: the camp's CAST CURE DISEASE, then a day's REST (check 149), and on effect 0x22 alone (check 150, a fix), REST with a diseased member (check 151), the shop's ID twice (check 152; statediff compares record byte 53), the temple's APPRAISE (check 153), the shop's BUY that overloads (check 154), SLOW POISON then the temple's NEUTRALIZE POISON (check 155); DIFFCHECKS 155/155

- **Check 149, CURE DISEASE cast in camp** (main path; Gold Box Guide 4's request: Jeremy is sure it works): check 144's
  start (3:0, THRENDER GRONE with the mummy's disease 0x32 and rot 0x39) with THRENDER at 3 HP and BROTHER SEAN given
  CURE DISEASE in memory (a made-up state: no cleric of this party reaches 3rd-level spells), tpseed 11111111. In the
  original (DOSBox): ENCAMP, MAGIC, CAST (the list opens on its last line: End wraps to CURE DISEASE), CAST, THRENDER:
  "THRENDER GRONE / IS CURED", both effects gone from his .SPC; then MAGIC's REST, 24 hours (twelve d100 interruption
  rolls, none): THRENDER 3 -> 4, as every living member. So the camp spell does cure, and the cured heal on rest as
  others (a diseased member doesn't: check 148's rule). Ours the same (`SpellCaster` CURE_DISEASE ->
  `SpecialAffects.cure_disease`): matched at once, 3 of 3; the cure cast on BAKSHI instead differs (THRENDER HP 3).
- **Check 150, the same spell on effect 0x22 alone** (main path; **a difference, fixed**): check 149's start with
  THRENDER's 0x32 record made 0x22 and the rot dropped. The original: "THRENDER GRONE / IS CURED", 0x22 gone. Cure
  Disease's handler is GAME.OVR 0x29347, a wrapper of 0x292A2 (Neutralize Poison's cure on the unpoisoned): each of
  0x22, 0x2B (with 0x2C, 0x1F) and 0x32 (with 0x39) found is named cured through 0x2BF6B and removed; nothing on the
  healthy (the spell is spent; no message). Ours' camp spell went through `SpecialAffects.cure_disease` (0x32, 0x39,
  0x1F, 0x2B, 0x2C, no 0x22, no message): ours kept 0x22. Now `SpellCaster._cure_292a2`, shared with Neutralize
  Poison: "IS CURED" per cure, as the original. 3 of 3; before the fix and with the cure on BAKSHI it differs. The
  temple's CURE DISEASE still uses `SpecialAffects.cure_disease` (Combat's; check 144 matches; 0x22 there untested).
- **Check 151, the camp's REST of a day with a diseased member** (main path, the standing list): check 149's start, no
  cure: ENCAMP, REST 24 hours (twelve d100 interruption rolls, none). The original: THRENDER (the mummy's disease) stays
  at 3 HP, BAKSHI and PHINEAS 4 -> 5; ours the same (the heal skips the diseased). Matched at once, 3 of 3; with the
  disease taken from the start, ours heals him (differs). Ours' keys wait after REST: a key sent while ours still
  rests leaves it in camp, where F2 doesn't save (a first try compared a stale save).
  Check 149's keys had the same fault under load (the Lead's autocheck on 4fd2c88: "F2 not reached"): 30 waits
  after its REST now, resealed.
- **Check 152, the arms shop's ID twice** (main path, the standing list): check 143's start with ARN given 500 gold.
  The original: ID on the unreadied BROAD SWORD (record byte 53 = 6), YES: the list shows BROAD SWORD -2 CURSED (the
  reply was gone within 0.5 s); ID on the LONG SWORD (byte 53 = 0), YES; 400 gp paid, the 100 left regrouped as 20
  platinum, the sword's byte 53 cleared. Ours the same (`character_sheet.gd` `_identify`). **statediff.gd now compares
  byte 53** (`h` in the item key; it compared neither it nor any check's ID before): all 152 checks match with it;
  the first ID moved to the Long Sword (coins the same) differs only by `h6`. NO at the second ID differs (coins).
- **Check 153, Tyr's temple APPRAISE** (main path): chat 74's ready check `data/c74/tapp` joins the gate after Combat
  Chat 36's fix (d4d9d13: the temple's APPRAISE is the shop's, KEEP only when one more coin fits and under 16 items,
  SELL through 0x24E8C). MATCH 3 of 3 on 3c24252 (5 differences before the fix); KEEP at the first offer differs.
- **Check 154, the arms shop's BUY that overloads** (main path, the standing list): check 146's start with DORN given
  1000 platinum; PLATE MAIL (400 gp, weight 450) bought eight times. The original: five bought (600 platinum left,
  load word 3163), the last three refused with nothing paid (the refusal's text flashes too fast for the dumps). Ours
  the same (`PartyMember.can_take_item`: the load plus the item over the ceiling). Matched at once, 3 of 3.
- **Check 155, SLOW POISON in camp, then the temple's NEUTRALIZE POISON** (main path, the standing list): check 144's
  start (RHIANNON dead of poison, 0x37) with BROTHER SEAN given SLOW POISON. The original: RHIANNON / IS AFFECTED,
  GETS BACK UP (HP 1); the walk to the temple; NEUTRALIZE POISON, 1000 gp, RHIANNON / IS CURED.: 0x37, 0x16 (slowed)
  and 0x0F (the tick) gone, HP 1, OKAY. Ours the same. Also seen: the temple's party cursor starts on the camp's last
  pick (SEAN), not the first member; ours follows it (the keys go through PHINEAS and back). 3 of 3.

## Chat 74: the shop's SELL of a readied item (check 143), the temple's CURE DISEASE (check 144), the camp's ALTER DROP (check 145), the shop's BUY four times and BUY refused for money (checks 146, 147), the temple's CURE LIGHT WOUNDS on a diseased member (check 148); DIFFCHECKS 148/148

- **Check 143, SELL of a readied item** (main path): check 132's start (3:0's arms and armour shop, tpseed 11111111).
  In the original (DOSBox): VIEW, ITEMS, SELL with ARN's readied Long Sword lit does nothing (no message on the bottom
  line, grabbed at once, 0.3 s and 0.7 s; the list unchanged), as ours (`character_sheet.gd`: SELL only of an unreadied
  item); READY unreadies it, SELL: I'LL GIVE YOU 7 GOLD PIECES FOR YOUR LONG SWORD, YES, the sword gone and 7 gp to
  ARN. Matched at once, 3 of 3; without the READY it differs (ARN's coins).
- **Check 144, the temple's CURE DISEASE** (main path): check 136's start (3:0, the walk to Tyr's temple) with
  THRENDER GRONE given a mummy's disease in his CHRDATG1.SPC: 0x32 (14400 minutes, power 255) and 0x39 (43200 minutes,
  0x3F: 3 months). In the original: POOL, HEAL, End, HEAL: CURE DISEASE WILL ONLY COST 1000 GOLD PIECES, YES: both
  effects gone (the other standing effects kept), as ours (`SpecialAffects.cure_disease`). Matched at once, 3 of 3; a
  variant with a standing 0x24 added to ours' start only differs (statediff compares the effects).
- **Check 145, the camp's ALTER, DROP** (main path): check 142's start (check 130's party at 3:0). In the original:
  ENCAMP, ALTER, End x2 (CEDRIC), DROP: CEDRIC / WILL BE GONE and DROP FROM PARTY? YES NO; YES: the message area is
  cleared and the party is five (the slot's save holds five CHRDAT files). Ours the same. Matched at once, 3 of 3; NO
  instead of YES differs (CEDRIC still in ours).
- **Check 146, the shop's BUY four times** (main path): check 98's start, DORN (3 gold, 8 platinum) buys four
  Bardiches (7 gp each): 43 gp -> 15 gp, his purse regrouped as 3 platinum, seven items. Matched at once; three BUYs
  differ.
- **Check 147, BUY refused for money** (main path): check 146's end (slot.py F -> G), DORN with 15 gp buys the
  Glaive-Guisarme (10 gp) twice: the first bought (1 platinum left), the second refused (GAME.OVR 0x712C, "Not enough
  Money." through the message routine; not caught on screen by any grab). Matched at once; the Glaive (6 gp, both
  bought) differs.
- **Check 148, the temple's CURE LIGHT WOUNDS on a diseased member** (main path): check 144's start with THRENDER
  GRONE at 3 HP. The original: CURE LIGHT WOUNDS WILL ONLY COST 100 GOLD PIECES, YES, THRENDER GRONE IS CURED., the
  gold taken, HP still 3 and the disease kept, as ours (`temple_screen.gd`: the wound cures skip the diseased).
  Matched at once; without the disease it differs (ours heals him to 7).

## Chat 73: the camp's USE of a Potion of Giant Strength (check 137), TRADE of a readied cursed item (check 138), REMOVE CURSE with effect 0x24 and a cursed item (check 139), a half-elf cleric at the hall (check 140), a band REST interrupted that fights (check 141), the camp's ALTER ORDER (check 142; statediff compares the party's order); DIFFCHECKS 142/142

- **Check 137, the camp's USE of a potion** (main path): check 130's start with ARN given a Potion of Giant Strength
  (the record from check 100's start: type 84, byte 61 = 82, the item spell 59; ARN's item count +0xC7 3 -> 4). In the
  original (DOSBox, tpseed 11111111): VIEW, ITEMS; with sword and shield readied, READY of the potion is refused (no
  message to be seen) and USE of an unreadied potion does nothing; the shield unreadied, READY, USE: one d4 (GAME.OVR
  0x2783D: 2), the potion gone without a message, effect 0x26 for 70 minutes (3 x 10 + 40; power 101), STR 21/00 on the
  sheet and in the save. Ours the same (also the refusal with hands full). Matched at once; variants: without USE
  differs (STR 18), tpseed 11111115 differs (the effect's minutes 50). No potion of Healing exists in any save of the
  lab (only Giant Strength's record), so Healing's 2d4+2 stays without a check.
- **Check 138, TRADE of a readied cursed item** (main path): check 131's start (THRENDER GRONE's readied Broad Sword -2):
  TRADE says MUST BE UNREADIED (the bottom line, as DROP's) and nothing moves; there is no curse message, the readied
  test comes first. Ours the same; matched at once.
- **Check 139, the temple's REMOVE CURSE on a member with Bestow Curse's effect and a cursed item** (main path): check
  136's start with THRENDER GRONE's .SPC given a standing 0x24 record; HEAL, REMOVE CURSE, 3500 gp, YES: the original
  lifts the effect and leaves the readied Broad Sword -2 cursed (one curse a cure, the effect first: GAME.OVR 0x4DB6),
  as Combat Chat 35's fix does. Matched at once; without the effect it differs (the sword uncursed).
- **Check 140, a half-elf cleric 5 at the clerics' hall** (main path): check 135's start remade (THRENDER GRONE a half-elf
  cleric 5, 40000 experience); 3:11's clerics' room is 5,0 (through 6,0's west door; the magic-users' 7,0, east):
  YES, TRAIN: NOT ENOUGH EXPERIENCE (Pool's half-elf cleric cap, GAME.OVR 0x1C3F7-0x1C501, ours' race_capped).
  Matched at once; as a cleric 4 it trains (differs).
- **Check 141, a band REST interrupted that fights** (main path): check 133's start (8:27, tpseed 35353535), REST 8
  hours: YOU SURPRISE A GROUP OF GNOLLS, COMBAT (the party already on QUICK), 5642 draws identical, CONTINUE BATTLE NO,
  93 XP each, DIRTEN at 0 HP, the treasure left. Matched at once. In the original's trace a fleeing gnoll is put back
  on the square it left while the two free blows' d20s (GAME.OVR 0x2BBBF) are rolled, then steps on; ours rolls the
  same two without that position (a logging difference: same draws, same end).
- **Check 142, the camp's ALTER, ORDER** (main path): check 130's start, SELECT ARN, End x2, PLACE: BRAM, CEDRIC, ARN.
  **statediff.gd compares the party's order now**: it paired the members by name, so no check ever compared the order
  (the variant with one End matched before the change; it differs now). All 141 earlier checks keep their order;
  the deliberate-break test (SUB broken) 121/141. Display only, to Combat: the original clears the message at PLACE,
  ours keeps ARN HAS BEEN SELECTED until the camp menu.
- **Item type table** (DS:0x5582, 16 bytes a type): +0 the slot, +1 hands, +0xD the classes allowed (and-ed with the
  character's +0xB0); READY's results (GAME.OVR 0x22585-0x2274C): 1 "Wrong Class", 2 a slot taken.

## Chat 72: Player 34's three state differences (the wall ahead twice, 0x4A5F) explained and two fixed; the camp's USE of a clerical scroll (check 130); a cursed item readied (check 131), SELL of a cursed item (check 132), a REST interrupted in a wilderness band (check 133), USE of a combat-only wand in camp (check 134), a race-capped fighter at the hall (check 135), REMOVE CURSE on a cursed item (check 136, Combat's fix); DIFFCHECKS 136/136

- **p22c2's wall ahead (original 1, ours 0): fixed** (`ecl_vm.gd` CALL 0xC018). DOSBox from a jump save to 1:18 1,4 W
  (`mksave.py J G 1 18 1 4 W`, `dsread.py 6aad 5` after each key): 0,4 W 1; the step off the west edge 0 (the on-move's
  CALL 0xC01E at the wrapped 15,4); the wilderness leaves it; the step into 8:27's band writes **1** = 1:18's wall at
  15,4 facing E. The arrival (GAME.OVR 0x3EFA) sets 0x49FA = 1 (0x3F2E) before it runs the new block's init and sets
  the band's / wilderness's kind (0x3F4C-0x3F94) after, so the band init's CALL 0xC018 (8:27 0xAACF, 0xAAF3, 0xAB14)
  takes the 3D branch (0x3AFA-0x3B12) on the geo still in memory at 0x6AAD-0x6AAF. Ours now reads it in any init.
- **p16d1's wall ahead (original 8, ours 2): a replay artefact, no change.** DOSBox from p16d1's `s6norris`: 2 after
  the climb up and NO; **ENCAMP writes 8**: the camp runs the area's rest block (8:29 0x9BDD: CALL 0xC018 in the plaza's
  map 29 at 7,7 N). The original's checkpoint is saved in camp; the segment's replay stops before the checkpoint's
  ENCAMP, so ours' F2 is taken outside camp. Ours does the same when it camps (from `s6norris` with ENCAMP, SAVE,
  EXIT: statediff 0 for the wall ahead). Asked of the Player: end the replay with the checkpoint's ENCAMP and EXIT.
- **p25e4's 0x4A5F (original 8, ours 6): fixed** (`main.gd`, ECL 0x6DC8 after a fight). 8:16 0x99D0 adds the fight's
  0x6DC8 to 0x4A5D (lizard men, capped) and 0x4A5F (giant lizards). The first fight (20 lizard men, 4 giant lizards,
  two got away): the original 24 (0x4A5D 20, 0x4A5F 4 at `s22d`), ours 22. GAME.OVR 0x672A counts every monster figure
  taken off the list that is out of the fight (record +0x10D not 1), those that got away too; ours counted only the
  ones put down. Spoils still go by `defeated()`. Both replays now identical (p25e4 0 differences; p22c2 only the
  ignored 4AFx). DIFFCHECKS 129/129 with both changes, then 131/131.
- **Check 130, the camp's USE of a clerical scroll** (main path): chat 71's open question answered in GAME.OVR: USE
  needs the item readied (0x222F4 "Must be Readied"), a scroll's type (62) takes **both hands** (DS:0x5582 table,
  hands byte 2; READY 0x225AC: "Your hands are full!"), so CEDRIC must unready mace and shield first; then USE opens
  "CEDRIC'S SPELLS ON SCROLL", CAST, the target, one d8. Ours already did this (Combat Chat 5). Matched at once.
- **Check 131, a cursed item readied** (main path, 3:14's Broad Sword -2): READY refused (IT'S CURSED, 0x22547),
  DROP refused (MUST BE UNREADIED), another weapon refused (ALREADY USING BROAD SWORD). Matched at once.
- **Check 132, a SELL of a cursed item** (main path): check 98's start, ARN given the Broad Sword -2 unreadied: the
  arms shop offers 0 gold (its value is 0), YES, the sword gone. Matched at once.
- **Check 133, a camp REST interrupted in a wilderness band** (main path): check 31's start in 8:27, tpseed 35353535
  picked by simulating the dice (the rest draws one d100, interrupted under the rest block's 10: 1); the 8 hours
  pass, then 8:27's rest-interrupted block (0x4A15 = 1, the band's encounter): YOU SURPRISE A GROUP OF GNOLLS, FLEE.
  Matched at once.
- **Check 134, the camp's USE of a combat-only wand** (main path, 4:10's Wand of Lightning Bolt, ITEM4 list 28):
  LIRA readies it (one hand with her sword), USE: THAT ITEM / IS A COMBAT-ONLY ITEM... / USE IT?, YES: a charge
  spent (record byte 60: 3 -> 2), nothing cast. Matched at once.
- **Check 135, a race-capped fighter at the training hall** (main path; made-up start): check 103's start with
  THRENDER GRONE an elf fighter 5, STR 16, 40000 experience: TRAIN says NOT ENOUGH EXPERIENCE in both (an elf
  fighter stops at 5 under STR 17). The start carries the elf's effect 0x6B in its .SPC: ours adds a race's
  missing standing effects on load, the original doesn't (only made-up starts show it).
- **Check 136, REMOVE CURSE on a member with a cursed item** (main path): chat 71's ready check `curse`, joined
  when Combat Chat 35's fix (87e2f9a, main chat 71's patch with the spell's own text) reached origin/main: MATCH;
  with the fix's clear of byte 54 left out it differs (the sword still cursed).
- **Racial level limits:** Pool enforces them at the hall (GAME.OVR 0x1C3F7-0x1C501; ours `LevelDrain.race_capped`
  already does); Curse's are in its GAME.OVR 0x24DDE-0x24F5B (playbook Inbox).
- **match_gate.sh** replays four recordings side by side (`OP_MATCH_JOBS`, default 4).

## Chat 71: 3:14's poison gas trap (check 125), STONE TO FLESH on a member not stoned (check 126), a wilderness save loaded and stepped (check 127), a shop's BUY over the load and at it (checks 128-129), REMOVE CURSE on a cursed item (ready, Combat's fix); the shortcut win's segment 28 replayed; DIFFCHECKS 129/129

- **Check 125, 3:14 Kovel Mansion, the poison gas trap** (event 4 at 13,11: the step's dispatch 0x99D6 -> the find-traps
  test 0xB3A2 -> 0x9AA4, `DAMAGE 129, 1, 3, 0, 0`: 0x80 one random member, save bonus 1, kind 0): a jump save
  (`mksave.py J G 3 14 13 10 S`), tpseed 222238ba (picked by simulating TpDice: seed x 134775813 + 1, (seed >> 16) mod n,
  which reproduced the first try's five draws exactly); Up (the jump), Up onto 13,11: d100 11 finds the trap (AVOID TRAP
  DISARM TRAP), D, SELECT (THRENDER GRONE, the first): d100 95 fails, THE PARTY HEARS THE CRACKING OF GLASS, d3 = 3,
  d6 picks PHINEAS, d20 = 4 (+1 fails): PHINEAS IS HIT FOR 3 (4 -> 1); Enter, F2. **Matched at once, 3 of
  3.** Variant (tpseed 2222224b: d20 12, PHINEAS saves) differs: PHINEAS HP 1 / 4. Lab `data/c71/chk125`.
- **Check 126, the temple's STONE TO FLESH on a member who isn't stoned** (check 122's start and keys, End x8): IS NOT
  STONED, CAST CURE ANYWAY YES, 2000 gp, YES; nothing else changes in the original. **Matched at once, 3 of 3**; check
  122's keys against this end differ (the coins). Lab `data/c71/chk126`.
- **Ready check `curse`: REMOVE CURSE on a member with a cursed item** (check 122's start, THRENDER GRONE's Flail
  unreadied and ITEM3 list 27's first record appended, readied: the Broad Sword -2 from 3:14's weapons pile, record
  byte 54 = 1, count +0xC7 3, weight +0x102 721). The original (GAME.OVR 0x4DB6): a carried item with byte 54 set, or
  effect 0x24, means cursed: no "IS NOT CURSED", the price, YES, then the spell (0x29558): effect 0x24 goes if there is
  one, else the first cursed item's byte 54 is cleared ("'S ITEM IS UN-CURSED"). Ours' temple doesn't model curses
  (temple_screen.gd `_needs`): it stops at IS NOT CURSED and the keys part. **A difference on the main path** (3:14's
  sword, 4:2's Cursed Necklace); Combat's file: requested on the board, with `data/c71/remove_curse.patch` (MATCH with
  it). Joins the list once it lands.
- **Check 127, a save made in the wilderness band loaded and stepped** (Player 10's `p10b1/band` save of the original,
  view byte 0x3206 = 3, at 24,27 W 00:10, ARN unconscious; slot H -> G by slot.py), tpseed 33333333: Up x3 (north is
  blocked there: the party only turns N), Left x2 (23,27, 22,27: each step half a day, 12:10 then 00:10), F2. **Matched
  at once, 3 of 3**; one Left fewer differs (0x49C3, the wilderness x). Lab `data/c71/chk127`.
- **Checks 128 and 129, the arms shop's BUY over the load and at it** (check 98's start and keys; DORN, STR 18/99: load
  limit 2000 + 1500 = 3500, items 310, coins 11; the cached load word +0x102 written to match): 3130 silver (128): the hand
  axe (weight 50) would make 3501: **refused**, nothing paid, no message seen; 3129 silver (129): exactly 3500: **bought**
  (limit inclusive, as `can_take_item`), the purse regrouped to 39 platinum 3 gold (20 silver = 1 gold). Both matched at
  once, 3 of 3; 128's start against 129's end differs. Lab `data/c71/chk128`, `chk129`.
- **The shortcut win, segment 28 (p27c2, the Stojanow wall at 2:9 7,6)** replayed in ours with `shortcutwin` after the
  fight's opening key (`segment.py p27c2 begin stojanow --start=p27a1_s28p --tplog --ours-key=46:shortcutwin`, in a
  scratch copy of the Player's lab): **draws identical to 1057** (the shortcut's point, as segment 34's 801); then the
  original's party plays the round on against the "dead" figures left on its map (ELWEN aims at one), ours has ended
  the fight. statediff 1: LIRA's memorized Sleep (spent in the original's extra round). With `GBR_PLAYOUT=1` ours plays
  the round but has no figures to aim at (138 differences, stops at CONTINUE BATTLE). Both shortcut runs are labelled
  "known shortcut" (the Lead, 2026-11-20).

## Chat 70: CURE BLINDNESS as check 123; a save made with a NEW_ECL pending (check 124); the Player's shortcut win in ours; DIFFCHECKS 124/124

- **Check 123, the temple's CURE BLINDNESS** (main chat 68's lab check `chkblind`, now numbered; Combat Chat 34
  landed the fix in temple_screen.gd): a blind member (effect 0x21 in his .SPC), the walk, YES, POOL, End x3, HEAL,
  HEAL, YES (1000 gp), EXIT, SHARE, EXIT, NO, save. MATCH 3 of 3; on the code before the fix (4689ebf^) 41
  differences.
- **A save made while a NEW_ECL's arrival is pending loads in the 3D view** (Player 33's `p20a3_s11k`, fixed in
  main.gd `load_original_save`, read in GAME.OVR, the Player's recording the evidence). The party left 7:17's
  nomad camp after its waves: the NEW_ECL to 26 loaded 26's script but its arrival waits for the main loop
  (0x442F; the view and menu stay 3D, chat 59), and the Player camped and saved there: image 26, 0x49F2 17, view
  byte 1. The original's load runs the image's init (the main loop 0x403E skips the block load while LOAD's 0x49F8
  is set) and **keeps the save's view**: only the arrival routine sets the wilderness view, from the block number
  (0x3F4C: 25, 26, 27 -> 2, 3, 4); 26's init's `LOAD_AREA_MAP 5,5,0` doesn't. Ours turned the wilderness on at
  that LOAD_AREA_MAP. Now the view after a load is the save's: 7:17's map at 0,0 W, 26's script running (one step
  north: LARGE NOMAD CAMP ENTER/LEAVE), as the original. The Player's segment p20a4 (`begin nomads`) was 78
  differences from its first keys; now its draws are identical to 16668 of 19860, then the QUICK-caster
  family (the replay's MAGIC timing: no MAGIC lines in the trace). **Check 124** (the save as slot G, tpseed 70700001): load,
  Right, Up (0,15 N: LARGE NOMAD CAMP, ENTER LEAVE), L (LEAVE: the 3D view stays, 0,15 N), save: MATCH 3 of 3; on
  the code before the fix (3583e43^) and without the L it differs.
- **The Player's logged shortcut win in ours' replay** (the Lead's Stage 1 item; lab key `shortcutwin`, main.gd):
  the same write as tools/original_player game.py `_shortcut_win` (every monster HP 0, status dead, out of the fight,
  no blows or spells), sent after the fight opens (`segment.py ... --ours-key=<n>:shortcutwin`). Segment 34 (p29f2:
  the finale's 12 guards, then Tyranthraxus): draws identical to 801 (the shortcut's point); then the original's
  party plays out the round against the "dead" figures, which stay on its map as targets (the hack skips the kill
  routine that takes a fallen figure off the map), ELWEN and CEDRIC casting, while ours' have left the field. With
  `GBR_PLAYOUT=1` (ours plays the round out and asks CONTINUE BATTLE) and 70 waits for the closing scene, statediff
  at valjevo7 is 8: the wall-set cells match.py ignores and 4 from those casts (CEDRIC's and ELWEN's memorized
  spells, Bless-type effect 2 on ARN and DORN, CEDRIC's 49). Ours applies the same state change; the parting is the
  hack's artefact, not a game difference. (The bot's own shortcut is different again: `dev_auto_win` ends the fight
  before any round, no CONTINUE BATTLE; unchanged, the Lead holds bot changes.)

## Chat 69: 5:5's poisonous hedge; the square left behind after a script moves the party; REMOVE CURSE on a member who isn't cursed; checks 121-122, DIFFCHECKS 122/122

- **Check 121, 5:5's poisonous hedge** (ECL 5:5 0x9B4B: CUT THROUGH, `DAMAGE 128, 1, 1, 200, 0`, then CALL 0xC01E;
  check 28's start at 11,7 W, tpseed 22222222): Right, Up (11,6), Up into the hedge, YES: SOMEONE IS PRICKED, **ARN
  fails the save: 200 damage, ARN DIES** (status 6, HP 0), Enter, the party is through at 11,5; save. (Seeds 11111111:
  the save made, nobody hurt; 33333333: LIRA dies.) **Found a difference: 0x49F1, the original 5, ours 6.** After a
  step's on-move the original writes the party's square (GAME.OVR 0x41B9: DS:0x6AAD / 0x6AAE) to 0x49F0 / 0x49F1;
  ours wrote the square of the attempt, which is the same square unless the script moved the party (the hedge's
  CALL 0xC01E, 5:7's stairs). Fixed in `main.gd` `_after_vm` (the VM's party square after the on-move). Three runs
  MATCH; NO instead of YES differs (5); the code before the fix differs (1).

- **Check 122, 3:0 the temple, REMOVE CURSE on a member who isn't cursed** (check 112's start; the walk, YES, POOL,
  THRENDER GRONE, HEAL, End x7, HEAL): **THRENDER GRONE / IS NOT CURSED. / CAST CURE ANYWAY: YES NO**, YES: REMOVE
  CURSE WILL ONLY COST 3500 GOLD PIECES., PAY FOR CURE YES: paid, no text after (the list back with an empty box);
  EXIT, SHARE, EXIT, NO, save. Matched at once (ours' `_needs` has no curses yet, which is right for a member with
  none). Three runs MATCH; NO at CAST CURE ANYWAY differs (20). The cure on a cursed member (a cursed item readied)
  is not checked.

## Chat 68: the tavern brawl, DROP and HALVE on a readied item, BUY at 16 items; CURE BLINDNESS ready for Combat; the game's poison death read; checks 118-120, DIFFCHECKS 120/120

- **Check 118, 3:0 New Phlan's tavern brawl** (ECL 3:0 0xA696; check 93's start, tpseed 62620001, GRAB; 46 drunks
  against the party and 13 patrons on its side): the whole party on QUICK, won (114 experience each), Enter x2, EXIT,
  NO (THERE IS STILL TREASURE LEFT), THE CITY WATCH CHARGES IN: RUN (3,11 W), save. The original's end and trace from
  chat 63 (6402 draws; ours identical since Combat Chat 32's 1e269a3). Three runs MATCH; tpseed 62620002 differs (44);
  1e269a3^ differs (16: ours lost the brawl).
- **Check 119, camp DROP and HALVE on a readied item** (check 106's start): DROP on ARN's readied long sword does
  nothing (no YES NO, no message), HALVE does nothing; READY off, HALVE on the single sword: nothing (**a stack of 1
  isn't split**). Matched at once; READY off before DROP, then YES, differs (1).
- **Check 120, the arms and armour shop, BUY at 16 items** (check 98's start with DORN holding 16 items: check 115's
  13 single arrows appended, 0xC7 = 16): BUY on the hand axe twice: refused, nothing paid, no message seen in the
  original (ours flashes OVERLOADED). Matched at once; DORN at 15 items differs (2).
- **Ready for Combat: CURE BLINDNESS on a blinded member** (lab `data/c68/chkblind`, `cd/blind`; check 113's start with
  effect 0x21 appended to BROTHER SEAN's `.SPC`): the original tests 0x21 (GAME.OVR 0x47D9), asks 1000 gp and removes
  the first 0x21 (0x4834 -> 0x2AF10). Ours' temple says IS NOT BLIND and stays on its screen (DIFFERS 41). A tested
  fix for `temple_screen.gd` (`_needs` and `_pay`, 10 lines) is in the lab (`data/c68/temple_blind.diff`): three
  runs MATCH with it; SEAN not blind then differs (41). It joins the gate as a numbered check when Combat lands it.
- **The game's own poison death** (read in the code; the standing list's open question from check 112): the poison
  routine (GAME.OVR 0x101A0) adds 0x37 through 0x2BD3C with minutes 0, **power (+3) 0xFF**, +4 0, then the kill
  routine 0xECB3 sets status 6, +0x10D 0, HP 0 and sends the death event (0xD) through 0x2B1E4. NEUTRALIZE POISON
  (0x4CC9) removes 0x37, 0x16 and 0x0F only and never touches status or HP; 0x37's handler (0xFFB7) is empty. So
  check 112's made-up state is the game's own, and a member dead of poison stays dead after the temple's cure in
  the original; chat 31's THRENDER stood at HP 1 because Slow Poison had stood him up before the temple. **Ours
  writes the poison effect with value 0** (`combat.gd`'s poison hit; the lab hook too): a save-file difference only
  (to Combat on the board).

## Chat 67: the temple's wound cures, camp JOIN, TRADE to a full member, READY of a two-handed weapon, the inn without money; checks 113-117, DIFFCHECKS 117/117

Coverage checks (the post's standing list), each played in DOSBox; all matched at once (no code change).
- **Check 113, 3:0 the temple, CURE SERIOUS and CURE CRITICAL WOUNDS** (check 110's start with THRENDER GRONE's
  platinum = 3000 and HP 1, BROTHER SEAN HP 1): POOL, SEAN, HEAL, End x3, HEAL, YES (2d8+1: draws 20-21), EXIT,
  THRENDER (End x3 wraps), HEAL, End x4, HEAL, YES (3d8+3: draws 22-24), EXIT, SHARE, EXIT, NO. All 24 draws
  identical; NO at the second cure differs (11); fails before Combat Chat 30's 60e9ec1 (33).
- **Check 114, camp JOIN** (check 107's start, LIRA's 10 arrows): HALVE, JOIN (10 readied); HALVE, Down to the
  unreadied half, JOIN: **10 arrows, not readied: the join keeps the lit stack's readied flag**. The other half lit
  differs (1); no second JOIN differs (1).
- **Check 115, TRADE to a member with 16 items** (check 105's TRADE with BRAM's .ITM holding 13 single arrows more,
  record byte 0xC7 = 16): refused, the sword stays with ARN. BRAM at 15 items differs (2).
- **Check 116, READY with a two-handed weapon** (ARN with a Short Bow beside his sword and shield): the bow is refused
  while the sword or the shield is readied; with the bow readied the shield and the sword are refused (no message in
  either game). One shield unready left out differs (1).
- **Check 117, 3:0 the inn, STAY with no money** (check 97's start, THRENDER GRONE's coins 0): YOU DON'T HAVE ENOUGH
  PLATINUM. and the inn's script ends: no second payer, no rest. THRENDER with his money differs (22).
- **Made-up starts:** an .ITM record's bytes 42-45 (the in-memory link) are 0 in every record we append (the original's
  own files have them on all but the last). A record read and written in one Python line with `open(p,'wb')` first
  empties the file (chat 67 lost ARN's items that way before the boot showed it).

## Chat 66: camp TRADE, DROP and HALVE, a shop's APPRAISE; ENCOUNTER_MENU's choices read; statediff compares whole items and effects; checks 105-112, DIFFCHECKS 112/112

- **Check 112, 3:0 the temple, NEUTRALIZE POISON and CURE DISEASE** (check 110's start with THRENDER's platinum = 3000;
  RHIANNON dead, HP 0, with effect 0x37 added to her `.SPC`; BROTHER SEAN with effect 0x32, disease, 14400 minutes):
  POOL, RHIANNON, HEAL, NEUTRALIZE POISON (End x5), HEAL, YES (1000 gp): **the 0x37 goes, but she stays DEAD at HP 0**
  (a made-up state: chat 31's THRENDER, poisoned by the game itself, came back at HP 1; what the game's poison death
  holds beyond 0x37 is not read); SEAN, CURE DISEASE, YES: the 0x32 goes; EXIT, SHARE, EXIT, NO. Matched at once,
  effects and the jewelry slot's share too. Three runs MATCH (lab `data/c66/chk112`).
- **Check 111, 3:0 the temple, RAISE DEAD** (check 110's start with RHIANNON dead, +0x10C = 6 and HP 0, and THRENDER
  GRONE's platinum +0x90 = 3000): the walk, YES, POOL, End x2, HEAL, End x6 (the list opens on CURE BLINDNESS), HEAL:
  RAISE DEAD WILL ONLY COST 5500 GOLD PIECES. / PAY FOR CURE YES: HP 1, OKAY, **CON 14 -> 13**, max HP kept (CON under
  14); EXIT, SHARE, EXIT, NO, F2. No draws past the walk's 19. Matched at once; NO instead of paying differs (23).
  **statediff compares the ability scores** (+0x10-0x15, STR 18/xx +0x16) from here: 111/111 with it; break test
  rerun: SUBTRACT 94/111, ADD 110/111 (17 and 1 caught, as before). Three runs MATCH (lab `data/c66/chk111`).
- **Check 110, 3:0 the temple of Tempus (COMBAT with 0x6DE2 = 1: the handler table's temple line now runs in a matching
  check)**: chat 64's ready check (`data/c64/chk_temple`): THRENDER GRONE's 2000 gp, tpseed 11111111, the walk, YES;
  BAKSHI, HEAL, CURE LIGHT WOUNDS, HEAL, YES (no money on him: nothing), EXIT, POOL, HEAL, the cure (the game's d8,
  draw 20), EXIT, SHARE, EXIT, the retrieve question, NO. **All 20 draws, statediff 0 (whole items and effects too)**
  since Combat Chat 31's 1e9660d (the temple's pile as the shop's; the jewelry slot's 3500 / 2333 / ... is SHARE's
  word wrap on THRENDER's stale load word); fails on the code before (15 differences). Three runs MATCH. The tavern
  brawl still waits (Combat asked the Lead whether it is a gate item).
- **statediff compares the standing effects** (the original's `.SPC` beside each record: type, minutes, power; ours'
  `affects`). Across the 109 checks five differed: **(1) stale `.SPC` files in four checks' original ends** (19 and 21:
  F4, F5; 34 and 35: F1-F3, F7: ARN with a dwarf's race effects): DOSBox shows the original **deletes a member's `.SPC`
  when it saves one with no effects** (check 19's start, LOOK, ENCAMP SAVE: SEAN's and DARKSTAR's went when their
  2-minute effect 1 ran out) and writes none for ARN (check 34's start and keys played again: no F1-F3/F7 `.SPC`), and
  that it **loads any `.SPC` it finds** beside a record (a stale one put by hand came back in the next save): the files
  were left by how those folders were made. Removed from `~/gbr/checks/data/{19,21,34,35}/orig` and resealed.
  **(2) Check 95, 1:18's buccaneer duel: a difference fixed.** The members set aside for a duel kept a 2-minute effect 1
  in ours (the fight ticks only its fighters; the clock moves by its rounds after it); the original's save has it gone
  from all six (its figure list holds them). `main.gd` `_on_event_fight_finished` now passes the fight's rounds for the
  members set aside. Fails on the code before. Break test rerun: SUBTRACT 91/109, ADD 107/109 (on origin/main without
  the duel fix, so 95 fails in both; otherwise as before).
- **statediff compares the items whole** (`tools/statediff.gd` `_items`): until now only the name words (bytes 47-49)
  were compared, though its header said plus, count and readied; now type, the name words, plus and save plus,
  readied, cursed, count, price and bytes 60-62. **All 109 checks match with it** (check 26 with ARN's sword unreadied
  after it now differs on `r1`/`r0`). Deliberate-break test rerun (`data/c44/brk`, on origin/main 94e810d + the new
  statediff): SUBTRACT off by one 92/109 (17 caught), ADD off by one over 200 108/109 (1 caught), as before.
- **Check 108, 3:0 the arms and armour shop, APPRAISE gems** (check 101's start with ARN's gems, record +0x92, = 2;
  tpseed 11111111): Up, YES, APPRAISE (YOU HAVE A FINE COLLECTION OF: 2 GEMS), GEMS: a d100 (OVR:26900, 38): THE GEM
  IS VALUED AT 50 GP. / YOU CAN : SELL KEEP, SELL; GEMS (68: 100 GP), KEEP; EXIT, F2 (the original: ENCAMP SAVE).
  Draws identical (3, with the shop step's d20). Matched at once; KEEP replaced by SELL differs (ARN's platinum).
  Three runs MATCH (lab `data/c66/chk108`, the original's trace `data/c66/gem/trace.txt`).
- **Check 109, the same shop, APPRAISE jewelry** (ARN's jewelry, +0x94, = 2): JEWELRY: a d100 (OVR:26b8d, 38), then
  START.EXE 0x8D1D's d1500 (1068: VALUED AT 1368 GP), SELL: ARN gets 273 platinum (the 3 gp over dropped); JEWELRY
  (97, then a d10000: 8144 GP), KEEP: the jewel leaves the coin slot. Draws identical (5); three runs MATCH
  (`data/c66/chk109`, trace `data/c66/jewel/trace.txt`).

- **Check 105, 3:0 camp VIEW ITEMS, TRADE** (check 26's start, tpseed 11111111): ENCAMP, VIEW, ITEMS, READY (ARN's long
  sword off; TRADE on a readied item does nothing in the original, no message), TRADE: TRADE WITH WHOM? SELECT EXIT,
  End (BRAM), SELECT: the sword is BRAM's fourth item; EXIT x3, F2 (the original: ENCAMP SAVE). Matched at once; the
  same keys without the TRADE differ (ARN's items), so the check sees it. Three runs MATCH (lab `data/c66/chk105`).
- **Check 106, camp DROP**: the same start, READY (off), DROP: YOUR LONG SWORD WILL BE GONE FOREVER / DROP IT? YES NO,
  YES. Matched at once. Three runs MATCH (`data/c66/chk106`).
- **Check 107, camp HALVE**: the same start, Down x4 (LIRA), VIEW, ITEMS, Down x3 (her 10 ARROWS, readied), HALVE: 5
  ARROWS readied and 5 ARROWS not, after them. Matched at once. Three runs MATCH (`data/c66/chk107`).
- **ENCOUNTER_MENU's choice logic (GAME.OVR 0x2EEF-0x32ED) read beside `ecl_vm.gd` `_encounter_choice`: the five
  reactions agree branch for branch** (outcome 1 a fight, 2 away, 0 the monsters flee with THE MONSTERS FLEE., 3
  talk; BOTH SIDES WAIT. and the close-in loop back to the menu at 0x2D8D). **One difference fixed:** the party's
  slowest and fastest come from 0x9484 (each figure's +0x11C, **doubled as a byte under Haste, effect 39, else halved
  under Slow, effect 42**); ours ignored both (`_party_moves`). Only a member still hasted or slowed when a menu
  comes can see it (reaction 0's FLEE, reaction 2's COMBAT): no check. A reaction above 4 writes nothing and leaves
  the menu (ours would show it again); none of Pool's 94 ENCOUNTER_MENUs has one or takes one from a cell.
  **DS 0x4A00, 0x84E9 and 0x84E4 are display:** 0x4A00 set makes the text printer wait 0x49E2 x 10 ms a character
  (START.EXE 0x777B: the typewriter text during the menu; cleared at the end), 0x84E9 set (with 0x49F6 = 0) skips
  0x7A21's redraw of the approaching figure, 0x84E4 = 0 makes the walking-key routine clear the text window once
  (0x173ED).
- **The walking-key routine and the main loop (GAME.OVR 0x17060, 0x40FF-0x418F) beside `main.gd`: they agree.** S
  toggles bit 0 of the search word (+0x594 from 0x49D6) with no time and no step; a step costs 0x241A1(2, 1), ten
  minutes, with the bit set, else (1, 1), a minute (0x16E99); L sets bit 1, passes ten minutes and the loop runs the
  look entry [0x49E5] with the word at 1, then puts SEARCH's bit back (0x4136-0x416D); E calls the camp (0x3B19) and
  reads the next key without the step scripts. Left and Right call a sound (0x8AE:0xDC with DS 0x2628), Down (turn
  round) doesn't.

## Chat 65: the arena's duel, a band fight, a SELL, a camp's Bless and cure, a second training level; checks 99-104, DIFFCHECKS 104/104

**The handler table's last line closes: CALL 0x8000 now runs in a matching check (99).** Every opcode Pool's scripts
use, and every CALL target the original acts on (but 0xBA03, a sound), runs in a check that matches.

- **Check 99, 3:11 the arena's duel (CALL 0x8000, 0x9CA6)**: chat 64's ready start at 7,4 W, tpseed 11111111: Up x3,
  YES to the duel, QUICK: **all 1488 draws identical** (the double, morale 0xB2, fights on hurt: Combat Chat 30's
  3741bdd; the duelist's 100 experience per level through the class adjustments: THRENDER GRONE 158), then CONTINUE
  NO, the treasure, EXIT, F2. Fails on the code before Combat Chat 30's a6c7afb (the clock: the copy fled). Three runs
  MATCH (lab `data/c64/chk_arena`).
- **Check 100, 8:27 a band fight** (check 31's start, tpseed 31310016): one step north, YOU SPOT A GROUP OF KOBOLDS,
  COMBAT, QUICK: the wilderness battlefield (GAME.OVR 0xD785's field: 0xCE75's flags, the scatter, the clutter;
  Combat Chat 30's 0c76388), **7979 draws identical**, CONTINUE BATTLE NO, the treasure left (E, N), F2. Main chat
  61's band kobold request, closed. Fails on the code before 0c76388. Three runs MATCH (lab `data/c65/chk100`).
- **Check 101, 3:0 the arms and armour shop, a SELL** (check 26's start, tpseed 11111111): Up, YES, VIEW, ITEMS,
  SELL on ARN's readied long sword (the original does nothing: a readied item isn't sold), READY (off), SELL: I'LL
  GIVE YOU 7 GOLD PIECES FOR YOUR LONG SWORD / IS IT A DEAL? YES: ARN gets **1 platinum and 2 gold** (the price
  paid in the larger coins), EXIT x3, F2 (the original: ENCAMP SAVE). A coverage check (matched at once). Three runs
  MATCH (lab `data/c65/chk101`; the original's end `data/c65/sell/orig`).
- **Check 102, camp MAGIC: Bless, then Cure Light Wounds** (check 26's start with ARN's HP, record +0x11B, set to 5;
  tpseed 11111111): ENCAMP, MAGIC, End x2 (CEDRIC), CAST (the light starts on the list's last spell), End (it wraps
  to BLESS), CAST, then CAST again (CURE LIGHT WOUNDS), Home x2 (ARN), SELECT, EXIT x3, F2. **The original draws two
  d100s for the Bless** (trace `data/c65/cure_orig.txt`: OVR:11a4d -> 70, OVR:115fb -> 38), then the cure's d8 is
  draw 3 (1: ARN 5 -> 6). Those are the race handlers the add-effect routine (GAME.OVR 0x2C540) runs for every effect
  it adds, in or out of a fight: the half-elf's 30% (0x11A3F, ELWEN) and the elf's 90% (0x115ED, LIRA), each a d100
  whatever the effect (Combat's `SpecialAffects.blocks`, used in fights since Combat Chat 2). **Ours added a camp
  spell's effect without them** (no draws: the cure took draw 1, ARN 8). Fixed in `scripts/game/spell_caster.gd`
  `cast_outside`: each target's effect goes through `SpecialAffects.blocks` (with the spell's level, for magic
  resistance) after its duration; a blocked one says IS UNAFFECTED (not seen out of a fight: Sleep and Charm can't be
  cast there). Fails on the code before; three runs MATCH (lab `data/c65/chk102`).
- **Check 103, 3:11 the training hall, level 2 to 3**: the start is check 96's end in the original (after BEGIN
  ADVENTURING, 8,0 N) with THRENDER GRONE's experience 9000 and gold 5000; tpseed 11111111: Down, Up, Down, Up (back
  onto 8,0), YES, TRAIN, YES, BEGIN ADVENTURING. The original: level 3, one d10 (OVR:1dc04, 1): HP 22 -> 25, experience
  cut to 8000, 1000 gp (trace `data/c65/train2_orig.txt`). A coverage check (matched at once). Three runs MATCH.
- **Check 104, the training hall, TRAIN twice in one visit**: check 96 with a second TRAIN after the first (4000
  experience, short of level 3's: the original shows nothing and stays on CHOOSE A FUNCTION), then BEGIN ADVENTURING.
  Matched at once (a message needing a key in ours would put the keys out of step). Three runs MATCH.
- **ENCOUNTER_MENU (GAME.OVR 0x2C3E) read beside ours, part:** the set-up (operand 1 the sprite -> DS 0x6F81, 2 the
  maximum -> +0x580, 3 the picture -> 0x6F82, three texts, operands 13/14; the distance +0x582 = min(0x7955's open
  squares, the maximum)) and the text by distance (0x2DB9-0x2E94: distance d starts at text d+1 and wraps until one
  isn't empty) agree with `ecl_vm.gd`. Not in ours, effect unknown: the handler's first writes DS 0x84E9 = 1, 0x84E4 =
  0, 0x4A00 = 1 (DS bytes, not ECL cells). For a distance above 2 the original picks no text (its buffer is left as
  it was) where ours shows the third; Pool's constant maxima are 0-2, the cell ones are capped by the open squares.
  **The choice logic (0x2EEF on, ~1 KB) is not read yet.**
- **Still not checks:** the temple (COMBAT with 0x6DE2: the cure's d8 matches since Combat Chat 30's b8db5a7; the pile
  menus TAKE / SHARE and the retrieve question, and the jewelry slot, wait on Combat) and the tavern brawl (the
  patrons' placement, asked of the Lead by Combat Chat 30).

## Chat 64: the handler table (Methods 7: every ECL opcode Pool's scripts use, and the checks that run it); ECL CLOCK; a lost duel; the training hall, the inn, a purchase; checks 94-98, DIFFCHECKS 98/98

**How the table was made.** `~/gbr/checks/diffcheck.sh` copied with `--coverage=/tmp/opcov/cov/$n.json` added to ours'
command line (main.gd's dev coverage option, M6: each block's instruction offsets that ran), all 93 checks played
(93/93), then lab `data/c64/opcov.py <cov dir> data/c62` maps each offset to its opcode through chat 62's listings
(address = 0x9900 + offset). "Sites": how often the opcode appears in Pool's 29 blocks; "run": how many of those
sites ran in at least one check; "checks": the checks whose replay ran it (ours ran it and the end state matched the
original's). A check only compares state (ECL 0x4900-0x4AFF, the party, the place, the clock), so a handler whose
effect is display only (PICTURE, SPRITE_*, PRINT_*, CLEAR_BOX, DELAY, CALL 0xBA03) is run but not judged.

| opcode | sites | sites run | checks |
|---|---|---|---|
| ADD | 317 | 87 | 1 2 3 4 5 6 7 12 ... (61 checks) |
| AND | 356 | 109 | 1 2 3 4 5 6 7 8 ... (90 checks) |
| CALL | 180 | 55 | 2 3 4 5 7 10 12 13 ... (55 checks) |
| CLEAR_BOX | 27 | 8 | 2 31 32 33 34 35 37 39 ... (13 checks) |
| CLEAR_MON | 251 | 14 | 1 3 5 10 25 26 27 64 ... (19 checks) |
| CLOCK | 1 | 1 | 94 |
| COMBAT | 245 | 14 | 1 3 5 10 25 26 27 64 ... (19 checks) |
| COMPARE | 1504 | 488 | 1 2 3 4 5 6 7 8 ... (93 checks) |
| COMPARE_AND | 65 | 28 | 1 4 5 7 12 13 14 18 ... (39 checks) |
| COPY_MEM | 271 | 90 | 1 2 4 5 7 10 13 15 ... (53 checks) |
| DAMAGE | 48 | 11 | 24 25 30 47 60 69 70 87 ... (9 checks) |
| DELAY | 188 | 31 | 4 5 13 16 21 24 30 37 ... (20 checks) |
| DIVIDE | 29 | 9 | 4 18 51 67 71 72 73 77 ... (13 checks) |
| ENCOUNTER_MENU | 94 | 9 | 5 6 10 13 18 71 72 73 ... (14 checks) |
| EXIT | 985 | 172 | 1 2 3 4 5 6 7 8 ... (93 checks) |
| FIND_ITEM | 7 | 2 | 2 59 62 |
| GOSUB | 916 | 223 | 1 2 3 4 5 6 7 8 ... (77 checks) |
| GOTO | 1844 | 242 | 1 2 3 4 5 6 7 9 ... (84 checks) |
| IF_EQ | 690 | 257 | 1 2 3 4 5 6 7 8 ... (92 checks) |
| IF_GE | 127 | 61 | 1 2 3 4 5 6 7 8 ... (92 checks) |
| IF_GT | 281 | 65 | 1 3 4 5 6 7 12 13 ... (56 checks) |
| IF_LE | 24 | 9 | 2 4 7 13 15 17 31 32 ... (25 checks) |
| IF_LT | 180 | 59 | 1 4 5 7 9 12 13 18 ... (56 checks) |
| IF_NE | 634 | 167 | 1 2 3 4 5 6 7 8 ... (90 checks) |
| INPUT_NUMBER | 2 | 1 | 73 |
| INPUT_STRING | 20 | 1 | 6 |
| LOAD_AREA_DECO | 35 | 21 | 1 2 3 4 5 6 7 8 ... (70 checks) |
| LOAD_AREA_MAP | 61 | 29 | 1 2 3 4 5 6 7 8 ... (78 checks) |
| LOAD_CHAR | 36 | 14 | 3 4 5 18 20 30 48 51 ... (12 checks) |
| LOAD_MON | 330 | 11 | 3 5 10 67 68 69 70 71 ... (12 checks) |
| MENU_HORIZONTAL | 204 | 86 | 1 2 3 4 5 6 7 10 ... (74 checks) |
| MENU_VERTICAL | 15 | 7 | 24 40 47 51 60 74 77 78 ... (13 checks) |
| MULTIPLY | 12 | 2 | 71 72 73 77 78 79 80 84 |
| NEW_ECL | 79 | 13 | 2 5 7 13 15 21 33 37 ... (15 checks) |
| NPC_ADD | 8 | 1 | 54 |
| ON_GOSUB | 37 | 12 | 1 2 7 13 15 31 32 33 ... (23 checks) |
| ON_GOTO | 427 | 121 | 2 3 4 5 6 7 8 9 ... (91 checks) |
| OR | 208 | 30 | 2 4 5 10 11 16 18 19 ... (23 checks) |
| PARLAY | 41 | 5 | 6 54 59 71 72 73 86 |
| PARTY_CHECK | 4 | 3 | 65 71 |
| PARTY_SKILL_CHECK | 22 | 4 | 63 71 72 73 81 82 83 84 ... (9 checks) |
| PARTY_STRENGTH | 18 | 4 | 17 38 44 51 67 71 72 73 ... (15 checks) |
| PICTURE | 137 | 55 | 1 2 4 5 6 7 8 11 ... (61 checks) |
| PRINT | 289 | 36 | 1 2 5 6 13 23 25 30 ... (34 checks) |
| PRINT_CLEAR | 1401 | 278 | 1 2 3 4 5 6 7 10 ... (88 checks) |
| PRINT_RETURN | 20 | 3 | 6 60 |
| PRINT_RUNES | 12 | 2 | 60 |
| PROGRAM | 4 | 1 | 5 |
| RANDOM | 144 | 43 | 4 5 7 9 13 14 15 17 ... (55 checks) |
| RETURN | 440 | 147 | 1 2 3 4 5 6 7 8 ... (77 checks) |
| ROB | 14 | 6 | 72 73 74 76 93 |
| SPELL | 1 | 1 | 90 91 |
| SPRITE_ADVANCE | 97 | 12 | 4 13 21 51 57 68 69 70 ... (9 checks) |
| SPRITE_OFF | 56 | 30 | 2 4 5 6 7 8 10 11 ... (58 checks) |
| SPRITE_START | 187 | 29 | 3 4 10 11 13 16 21 28 ... (29 checks) |
| SUBTRACT | 76 | 20 | 1 2 4 7 13 15 18 20 ... (29 checks) |
| SURPRISE | 22 | 4 | 63 71 72 73 81 82 83 84 ... (9 checks) |
| TREASURE | 77 | 7 | 1 25 26 27 64 76 92 |
| WHO | 11 | 2 | 20 58 |
| WRITE_MEM | 2341 | 553 | 1 2 3 4 5 6 7 8 ... (93 checks) |
| WRITE_MEM_BASE_OFF | 17 | 5 | 1 4 18 90 91 |

**Every one of Pool's 61 opcodes now runs in a matching check.** CLOCK was the only one with none (7:17 0x9D37, the
nomads' escorted walks): check 94 is new. The five the Next step named: **LOAD_MON** checks 3, 5, 10, 67-71, 77, 79,
80, 84; **CLEAR_MON** 1, 3, 5, 10, 25-27, 64, 67-71, 76, 77, 79, 80, 84, 92; **SPRITE_START** 3, 4, 10, 11, 13, 16,
21, 28, 30, 41, 43, 51, 54, 55, 57, 59, 61, 63, 67-70, 74, 76, 81-83, 85, 87; **ENCOUNTER_MENU** (GAME.OVR 0x2C3E)
5, 6, 10, 13, 18, 71-73, 77-80, 84, 86; **PARLAY** 6, 54, 59, 71-73, 86. **The fight's end** (ECL 0x6DE3 / 0x6DE6
zeroed, chat 63) runs in every fight check (3, 5, 10, 67-71, 77, 79, 80, 84) but statediff doesn't compare 0x6Dxx
and only the tavern brawl sets them: the brawl check (Combat's placement first) is its check. **LOOK's flag through
the script** (chat 63): 4:21's elf skeleton changes no state either way (text, then PICTURE 255 / EXIT on both
paths): no check; 7:22's corpse (0x4A00) would be one, behind its secret doors.

**CALL by target** (the original acts on 0x2C90, 0x8000/0x8001, 0xBA03, 0xC01E, 0xC018; GAME.OVR 0x3A36):
0x2C90 41 of 114 sites run (checks 3, 4, 5, 10, 12, 13, 16, 17, 18, 23, ...), 0xC018 13 checks, 0xC01B 17, 0xC01E
checks 19 and 38, 0x0806 13 checks. **Not run by any check:** 0x8000 (3:11's duel, 0x9CA6: ready, waits on Combat, below; **chat 65: check 99**);
0x8001 (1:18's buccaneer challenge 0xA9D3, 8:16 0xA344) is run by check 95 (new); 0x2C4E / 0x2C51 / 0xC003 / 0xC009 (7:26
0xAD66-0xAE89 and 8:27 0xAB25-0xAB99, the bands' land-recovery loops: no-ops in the original, chat 24); 0xBA03 (a
sound: nothing to compare).

**ECL CLOCK (GAME.OVR 0x3807) passes no time after a GOSUB.** The handler reads its operand (0x74D3), then pushes
`[bp-1]`, a stack byte it never sets, as the *operand number* to fetch (0x7609: operand slots 1..n at DS 0x7005 /
0x7045 / 0x7085), and calls 0x241A1(that value, 1): add it to clock word 1 (0x49C7, minutes; the carries through
DS 0x363A's limits 10, 10, 6, 24, 30, 12) and tick durations (0x23DCC). So the minutes come from whatever operand slot
the previous handler's leftover byte names, as SPELL's stop flag (chat 62). Pool's only CLOCK (7:17 0x9D37) is
reached only by GOSUB (0x9CF5, 0x9D2D), and there the slot holds 0: **in DOSBox the clock cells stay 10:57 through
the 13 steps to the clearing and the 5 to the lodging** (read live with `ecl_poke.py`), and the party is in camp at
18:57 (the script's WRITE_MEM 18 to the hour). Ours added a minute a step (18:15). `ecl_vm.gd`: CLOCK after GOSUB
passes no time; any other CLOCK keeps its operand (not seen in Pool).

- **Check 94, 7:17 the nomads' feast** (check 13's start, tpseed 11111111): Up, PARLAY, YES to the feast, seven
  PRESS RETURNs (the escorted walks: the clearing at 9,9, then the lodging at 9,12 S), 'HERE YOU MAY REST.', camp
  (PROGRAM 9), EXIT: 9,12 S 18:57 (the original's ENCAMP SAVE after the EXIT). Fails on the code before (18:15).
  Three repeat runs MATCH.
- **Check 95, 1:18 the tavern's drunk buccaneer, CHALLENGE** (check 74's start, tpseed 11111111): DISGUISE, the
  tavern, CHALLENGE, THRENDER GRONE duels the 4th-level fighter (CALL 0x8001, the first check to run it), QUICK:
  **1063 draws identical** (in a duel the original's figure list holds the members set aside: the fighter is its
  figure 6, at 27,12 as ours'), THRENDER GRONE loses. **The original: YOU HAVE LOST THE DUEL. / THE DUELIST RECEIVES
  0 / EXPERIENCE POINTS., the treasure menu (VIEW POOL EXIT), then the script's 0x6DC7 <= 128 branch (THE BATTLE IS
  OVER, THE PATRONS RETURN TO DRINKING.)**: the members set aside stand, so it isn't a lost fight. Ours went on with
  129 (THE BUCCANEER SMILES ...): `main.gd` now ends a lost duel as any fight. Both branches write the same state,
  so the check sees the fix only through the key list falling out of step (THE CREATURES IGNORE YOU, LEAVE: 4,9 N
  11:01); it fails on the code before. Three runs MATCH.
- **PROGRAM by operand** (each opens a different engine screen): 9, camp (check 94; the inn's 3:0 0xA1AD below), 8,
  the closing scene (check 5), **0, the training hall (3:11 0xA049): check 96, new**, from check 21's start with
  THRENDER GRONE's record edited (experience +0xAC = 5000, gold +0x8E = 2000): YES to train, TRAIN, YES, BEGIN
  ADVENTURING. The original: level 2, a d10 for hit points (8: 11 -> 22), the experience cut to 4000 (one level per
  visit), 1000 gp paid from silver and gold (144 sp -> 4, 2000 gp -> 1007); ours the same at once (a coverage check,
  no fix). Three draws identical. Three runs MATCH.
- **Check 97, 3:0 the inn at 6,12** (check 46's start, tpseed 11111111, 20:56): twelve steps by route, STAY? YES,
  WHO WILL PAY? THRENDER GRONE (a platinum piece), camp (PROGRAM 9), REST 8 hours (no interruption roll at the
  inn), EXIT: 6,12 W 05:08; 13 draws identical. A coverage check (matched at once). Three runs MATCH.
- **Check 98, 3:0 the arms and armour shop, a purchase** (check 26's start, tpseed 11111111): YES, DORN selected
  (End x5; the only member with coins), BUY, BUY the hand axe (1 gp: gold 3 -> 2, one item more), EXIT, EXIT. The
  first check with a purchase (26-27 leave without one). A coverage check (matched at once). Three runs MATCH. (A
  `files` list can't be used with an F2 end: ours' quick save writes no CHRDAT files; statediff compares items.)
- **The temple (COMBAT with 0x6DE2 = 1), not a check yet:** 3:0's temple of Tempus (event 24, 2,12): the original's
  cure draws a d8 from the game's dice (OVR:049B0) that ours doesn't, and POOL / SHARE / the retrieve question
  differ (Requests, main -> combat); lab `data/c64/chk_temple` is ready.
- **3:11's arena duel (CALL 0x8000), not a check yet:** draws identical to 1018 of 1486, then ours' copy flees in
  panic where the original's attacks (Requests, main -> combat); lab `data/c64/chk_arena` is ready for when it
  matches.
- **A coverage artefact, not the game:** blocks recorded as 2:20 hold two offsets (0x9926, 0x992C) that aren't
  instruction starts in any Pool block (2:20's 0x9921 is a 6-byte WRITE_MEM); cause not found (no shadow VM in
  these runs). Dev-only (M6 coverage), outside the checks' comparison; left as is.

## Chat 62: ECL SPELL and the character window's record bytes; memorized spells in statediff; the comparison flags; RANDOM 255; checks 90-93, DIFFCHECKS 93/93

Read from the original's ECL dispatcher (GAME.OVR 0x3C73: the opcode in DS 0x6F7F, a near call per opcode; SURPRISE
0x240F, PARTY_SKILL_CHECK 0x236F, FIND_ITEM 0x33B0 and the door's KNOCK 0x16D13 agree with ours).

- **SPELL (0x3949) never clears its stop flag** ([bp-8]): the flag holds what the previous handler left in that
  stack slot. Pool's only SPELL (3:14's cabinets at 14,10, CAST KNOCK, 0x9ECA) follows the menu's ON_GOTO, whose last
  call pushed a jump target's high byte there (never 0), so the loop never runs and SPELL answers place 1, member 0:
  **the first member "casts a Knock spell and opens the lock" whoever has Knock, even when no one does, and no spell
  is spent.** Seen in DOSBox with three parties (Knock on the second member; no Knock; the first member holding two
  other spells): THRENDER GRONE casts every time, every spell kept. Ours answered "NO ONE IN THE PARTY HAS THE KNOCK
  SPELL!" or named the holder and spent his Knock. (With the flag clear the loop would read only the first member's
  record bytes 0x18..0x69 and count one past him; not seen.)
- **The character window's 0x20-0x70 is the record's bytes** (the write, 0x7F6C: record byte = offset - 8, and the
  cell too; the read 0x7C9F has no case for them: a plain cell). Ours had 0x21.. as the memorized list from its top,
  so SPELL's follow-up write (0, at 0x6B21: record 0x19) took a spell away. 6:19's on-rest writes 0x6B32 (record 0x2A,
  a memorized byte) but the dragon's den sends the party straight back to the band: no rest happens there.
- **statediff compares each member's memorized spells** (record 0x17..0x2B, sorted: where they sit isn't compared, as
  ours keeps no gaps). All 89 earlier checks still match; the deliberate-break test rerun at 89 checks: SUBTRACT
  80/89, ADD 88/89.
- **PARTY_STRENGTH (0x200C) adds into a byte** (wraps past 255; ours capped). Not reachable with Pool's parties; no check.
- **The comparison flags** (DS 0x6F78-0x6F7D, EQ NE LT GT LE GE; the IFs 0x1898 test one each): COMPARE (0xE6C)
  sets all six from its two numbers (0x8DBE, the first against the second: ours' `compare = a - b` holds); **AND and
  OR (0x1B35) compare 0 with the result**, so after them IF_GT is never true, IF_LT means "not 0", IF_LE always,
  IF_GE "0" (ours had "not 0" for GT and GE); **COMPARE_AND (0x1833) and FIND_ITEM (0x33B0) clear the six and set
  only EQ or NE**, so the other four IFs are false after them (`compare_eq_only`). In Pool only one script tests an
  AND with anything but IF_EQ / IF_NE: **3:14's rugs and tapestries (14,14, 0xA274: AND 4, [4A47]; IF_GT; GOTO
  leave): the original shows them and their treasure on every visit** (DOSBox: bit 4 set, LOOK, the treasure again);
  ours left once the bit was set.
- **RANDOM's top is a byte raised by one only below 255** (0xF7A): RANDOM 255 is Random(255), 0..254; ours rolled
  Random(256). Pool's one RANDOM 255 is New Phlan's taverns (3:0 event 20, 0xA328: 25 or less, a pickpocket), and
  with the original's dice the two part on most seeds (Turbo Pascal's Random(n) is the high word mod n).
- **Check 90, 3:14 the three cabinets, nobody with Knock** (a save from the original's own walk there: check 43's start
  with 0x4AB2 = 1, doors bashed, THRENDER given memorized spells 5 and 21): LOOK, A, CAST KNOCK, LEAVE: 0x4AEA = 1, the
  spells kept. Fails on the code before (ours refused, then LEAVE: 12 differences).
- **Check 91, the same with BAKSHI holding Knock**: THRENDER casts, BAKSHI keeps it. Fails on the code before (BAKSHI's
  memorized spells: ours spent the Knock), with the new statediff.
- **Check 92, 3:14 the rugs again** (a save of the original at 14,13 S after a first visit, 0x4A47 = 4): Up, the rugs'
  text and treasure, EXIT, NO, Down, Up: 14,13 N 11:35. Fails on the code before (ours left at once; the later keys
  opened camp).
- **Check 93, 3:0 the tavern at 15,10** (check 46's start, tpseed 62620001, chosen so the two part at 25): Random(255)
  gives 6, the pickpocket (ROB 1, 20, 5), IGNORE, NO, TAVERN TALE 17; 22 draws. Fails on the code before (59: no
  robbery). (Consecutive seeds, and the golden-ratio spread, kept landing just above 25: pick seeds by computing the
  draw.)

## Chat 61: the wall ahead in statediff; checks 75-86 (2:20 the Down key, 6:1 the seedy little man's ROB 0, 1:18 the plaza's fights and FLEE, 5:4 the scribe, rests in 2:20, 3:0, 8:13 and 3:14, a band PARLAY, a dying member outside fights), DIFFCHECKS 89/89

- **The wall ahead joins statediff.** The original's save keeps ECL 0xC04E (DS 0x6AB0) at byte 0x3204; statediff
  now compares it in a 3D area (`wall ahead (0xC04E)`). On the code before chat 61, **13 of the 74 checks differed
  there** (41-46, 48, 49, 57, 59, 71-73): ours wrote the square's own wall at every position sync. The original
  writes it only on a step (0x16E71: the new square's wall; at an edge the wrapped square on the map being left), a
  turn (0x171AE, 0x171F5, 0x1723A), CALL 0xC01E (0x8F33, with the square's byte at 0x8F1F) and CALL 0xC018 in a 3D
  area (0x3B12), and a LOAD reads it back from the save (DOSBox: check 71's start reads 0 after loading; after Up
  2:20's patrol script put the party on 3,4 with the 0 of the step onto 14,6). Ours now does the same (`main.gd`
  `_write_wall_ahead`, `_script_wall`; `ecl_vm.gd` CALL): 74/74 with the comparison on. The deliberate-break test
  was rerun (statediff changed): SUBTRACT 66/74, ADD 73/74 (check 18). No arrival that shows it on screen found: the
  Slums' two gates into New Phlan (15,4 and 15,12 east) land on events 25 and 24, not 3:0's night locked-door
  squares (event 0 with wall 9, 4 with 7, 26 with 11).
- **Check 75, 2:20 the Down key** (check 71's start, tpseed 11111111): Up (the arrival: 3,4 S), Left (E), Down, Up
  into the wall. **Found:** the original's Down turns the party round where it stands (GAME.OVR 0x17187, scan code
  0x50: the facing + 4 of 8, the wall ahead read again, no sound; DOSBox 3,4 E -> 3,4 W); ours stepped backwards.
  Two d14 identical. Fails on the code before chat 61 (3 differences).
- **Check 76, 6:1 the seedy little man** (event 6 at 2,11; `mksave.py J G 6 1 2 12 N 49F2=1`, tpseed 11111111): BUY
  PASS: `ROB 0, 25, 0`, the selected member only (two d100 for THRENDER's two items, 70 and 38: nothing taken; his
  coins at 25), the pass as treasure, TAKE, TAKE, EXIT. **Found:** the original's LOAD keeps 0x49F2 as saved (DOSBox:
  a jump save in 2:20 holding 1 reads 1 after loading; check 74's reads its 20); ours wrote the block after the
  load's init, so 6:1's init placed the party at the gate. Fails on the code before (12 differences).
- **Check 77, 1:18 the plaza, STRIDE BOLDLY FORWARD** (check 51's start, tpseed 5151000a from a 40-seed search in
  ours): THE MONSTERS STAND READY at once, COMBAT, QUICK: goblins, **1866 draws identical**, BAKSHI falls,
  CONTINUE BATTLE NO, the treasure left. MATCHes on chat 60's code too (guards the fight). PARLAY there plays the
  same fight, draw for draw (no check); WAIT shows the menu again with no draws in both.
- **Check 78, the same encounter, FLEE**: THE PARTY RUNS AND ESCAPES to 9,4 W (a d4 and a d8), 0x49FB = 1 (no
  square on the place line). Five draws identical.
- **Checks 79 and 80, the plaza's STRIDE with seeds 5151001c (ogres, 1292 draws identical, RHIANNON falls) and
  51510026 (orcs, 1320, BAKSHI falls)**; HP and status member for member as the original's.
- **Checks 81-83, 5:4 the records building's scribe** (check 23's start, tpseed 54540005: the reading's d19 under
  3): RUN AWAY (AN ALARM STARTS RINGING!, 0x4A62-0x4A64 from the clock, put back on 15,8 N), AMBUSH AND KILL HIM and
  AMBUSH AND TIE HIM UP (each PRESS BUTTON OR <RETURN> TO CONTINUE as written, then NO to reading); four draws
  identical each. 82 and 83 write no flags: they guard the vertical menu's routing.
- **Check 84, 2:20 a rest interrupted** (check 71's start, tpseed 20200001): the rest's first d100 (21) interrupts at
  12:56, ANGRY GOBLINS, COMBAT on QUICK: **1864 draws identical**, 3,4 S 13:02.
- **Check 85, 3:0 a rest in the street** (check 46's start, tpseed 30300001): 3:0's rest odds are 101, so every rest
  there is interrupted (21:01): ROUSTED BY THE CITY WATCH, GO. Two draws identical. STAY (the watch's fight)
  destroys check 46's party in ours: not a check.
- **Check 86, 8:27 a band encounter's PARLAY** (check 31's start, tpseed 31310016): kobolds, PARLAY, HAUGHTY: a d31,
  back on the band with no text (every attitude the same in ours). Seven draws identical. COMBAT, WAIT and FLEE
  there go to the fight, which parts at the wilderness clutter (below).
- **Check 87, 8:13 a rest interrupted by the kobolds' rocks** (check 42's start, tpseed 61610001): ECL DAMAGE on
  every member, two pages, 11:01; PHINEAS (4 HP) hit for 5. **Found:** the original's save has him **dying** (status
  5, 0 HP); ours made him unconscious. The original's damage routine (START.EXE 0xBA:0x2228, from GAME.OVR 0x96BF)
  follows the fight's rule (ours' `combat.gd`): 0 HP unconscious, below 0 dying, more than 9 below dead; ours'
  `ecl_vm.gd` `_hurt` now does too. That moved check 69 (the priest's fireball fells DIRTEN before the fight): the
  original's save after the fight has him at 4: **a fight's end turns every dying member unconscious, one down before
  the fight too** (its figure list holds the whole party); `main.gd` `_on_event_fight_finished` now does (Combat's
  `finish()` covers the fighters). 25 draws identical; fails on the code before.
- **Check 88, 3:14 a rest interrupted by three thieves with slings** (check 43's start, tpseed 61610001): DAMAGE's
  volley form (a random member and a d20 to hit per bullet), PHINEAS hit for 4 and 3 at 4 HP: dying. 12 draws
  identical; fails on the code before.
- **Check 89, a dying member outside fights** (check 88's end as the start, six LOOKs: an hour): the original's save
  still has PHINEAS dying at 0 HP (no bleeding outside fights), as ours. The damage routine read in START.EXE
  (0xBA:0x2228, image 0x2DC8): HP at or above the damage drops (0: unconscious); short of it the excess decides (over
  9 dead, else dying, the bleed count set in a fight); an ANIMATED member at 0 dies; the down keep HP 0. Ours kept a
  negative HP on a member a script killed outright: now 0. **Open (to Combat, Rule changes):** a member left dying by
  a script bleeds from 0 in ours' next fight; the original sets the count only inside a fight.
- **Not a check yet: a band fight** (8:27, check 31's start, tpseed 31310016: YOU SPOT A GROUP OF KOBOLDS, COMBAT;
  c34d's party): parts at the field's setup, the wilderness clutter (GAME.OVR 0xD3A1: a d100 of 0 at 0xD3AC, then
  a d10 at 0xD3BF; ours, the dungeon rule, draws the next cell's d100), Player 21's open request (a) to Combat. The
  original's trace (from draw 7: the step's six ecl draws came before the reader attached; 7973 to CONTINUE BATTLE)
  and its ENCAMP SAVE are in the lab (`data/c61/kobold_orig.txt`, `data/c61/kobold_band/orig`): a check once the
  clutter lands. **The trace hook blocks the game when its buffer is full and no reader runs** (after ~7980 draws
  the original froze at CONTINUE BATTLE until a second `trace.py run` drained it): give a long fight's reader time.
- **Also fixed, from the original's walking-key routine (0x17060):** AREA where 0x49FB is set prints NOT HERE on row
  24 and opens no map (0x170B3); CAST does nothing when the selected member isn't OKAY (0x170FC; DOSBox: status 4).

## Chat 60: checks 72-74 (2:20 a patrol's SURRENDER and PAY, 1:18 the tavern: ROB as the original), DIFFCHECKS 74/74

- **Check 72, 2:20 a slums patrol, SURRENDER** (check 71's start and tpseed 33330018; lab `data/c60/chk72/`): Up,
  YOU SPY A GROUP OF SEEDY-LOOKING KOBOLDS, PARLAY, HAUGHTY, SURRENDER: THE MONSTERS ROB AND BLINDFOLD YOU (`ROB 1,
  100, 100`), PRESS RETURN, the random spot (0xB225: 11,2 N in both). 23 draws identical (14 d100 at GAME.OVR 0x9337,
  one per item). **Found:** the original's item loop (0x92C3) is called once per member with the chance as a
  parameter, so the cut after a heavy item (-90 over 255, -50 over 24) lasts only for that member's items; ours
  lowered one chance for the whole party, so after THRENDER's banded mail nobody lost anything. Fails on the code
  before chat 60 (BROTHER SEAN's mace, DARKSTAR's and PHINEAS's darts and dagger).
- **Check 73, the same patrol, PAY 99 gp** (`data/c60/chk73/`): THEY PAW THROUGH YOUR COINS AND LEAVE (`ROB 1, 50,
  0`); DARKSTAR's darts go on a d100 of 48. **Found:** the original's ROB handler (0x2AF7) reads operand 2 twice
  (0x7609 with 1, 2, 2): the items' chance is the coins' percentage and the third operand is never read. Ours now
  does the same (`ecl_vm.gd` `_rob`); every ROB in Pool whose two numbers differ takes items more or less often than
  the script's third number says (1:18 `ROB 1, 100, 50`; 2:9 `1, 100, 20`; 3:0 `1, 20, 5`; 6:1 `1, 75, 50`, `1, 75,
  10`, `0, 25, 0`; 6:28 and 8:13 `1, 100, 255`; 8:13 `0, 20, 20`, `1, 25, 10`). 20 draws identical. Fails on the
  code before chat 60.
- **Check 74, 1:18 the tavern** (event 2 at 4,8; `mksave.py J G 1 18 4 9 N 4AB0=1`, tpseed 11111111;
  `data/c60/chk74/`): DISGUISE, north onto 4,8: A DRUNK BUCCANEER, BRIBE, YES (`ROB 1, 10, 10`: 14 d100, nothing
  under 10), the creatures ignore you, DRINK HEAVILY: put on 2,10 S, `ROB 1, 100, 50` (at 100 per member in the
  original). 28 draws identical. Fails on the code before chat 60 (5 differences: ours robbed at 50 for the party).
- **Also found:** a script's one-choice menu reading exactly `PRESS <RETURN> OR BUTTON TO CONTINUE` is shown as the
  game's `PRESS <ENTER>/<RETURN> TO CONTINUE` (MENU_HORIZONTAL, GAME.OVR 0x1E5A; the other wordings as written): ours
  now does the same (fbdb7fe; display only).
- **The stale wall ahead after a real arrival (the standing question): answered.** The original's ECL reads of
  0xC04B-0xC04F (GAME.OVR 0x82DF, 0x83C4) are DS 0x6AAD (x), 0x6AAE (y), 0x6AAF / 2 (facing), 0x6AB0 (the wall
  ahead) and 0x6AB1 (the square's byte). The arrival (0x3EFA: init, on-move, event) refreshes 0x6AB1 only; 0x6AB0 is
  written by a step (0x16E71: the new square's wall, on the old map with the coordinates wrapped at an edge), a turn
  (0x171AE, 0x171F5, 0x1723A), CALL 0xC018 (0x3B12, when 0x49FA = 1) and CALL 0xC01E (0x8F33). So after a NEW_ECL
  arrival or CALL 0x2C90 the wall ahead stays the last step's: check 49's original save (the boat to New Phlan
  15,1 E) holds 1, the band's, where New Phlan's wall there is 14. Ours writes the new square's wall on every sync.
  Scripts reading 0xC04E: 3:0's on-move (the night locked door, after 14:00 on an event-0 square: 0x997E), 5:5's
  hedge, 6:1's slave pen, 7:17's camp. Not changed yet (main, open): no case found where an arrival shows it.
- PAY with 0 gp (the cheapskates, then the fight) plays check 71's fight draw for draw in ours (1109, INPUT_NUMBER
  draws nothing): not made a check (it would repeat 71).

## Chat 59: checks 68-71 (5:6 the priest of Bane: KILL THEM, ACCEPT BLESSING, LEAVE; 2:20 a patrol's RUN: fight checks), DIFFCHECKS 71/71

- **Check 68, 5:6 the priest** (check 25's start with 0x4A69 bit 128 cleared: c34d's party had cleared the temple;
  lab `data/c59/chk68/`): tpseed 11111111, Left, Up, Up, Left, Up, PRESS RETURN, A PRIEST AND TWO ACOLYTES ..., KILL
  THEM; everyone on QUICK. **966 draws identical, every figure's cells** in both games (the original re-traced by hand:
  boot J, `trace.py install`, `seed.py set`, the keys, `presser.py 280 noenter`), since Combat 25's a93a0d0 (DORN's load
  tested signed: chat 57's parting at 940). CONTINUE BATTLE NO, THE PARTY HAS WON, 450 XP each, the treasure's EXIT,
  THERE IS STILL TREASURE LEFT NO; the original's ENCAMP SAVE J; DIRTEN at 0 HP. **MATCH.** It also MATCHes on the
  code before a93a0d0 (the parting at 940 changed only moves, not the end state), so it guards the fight's outcome, not
  that draw.
- **Check 69, the priest's ACCEPT BLESSING** (check 68's start and seed, A): the blessing's DAMAGE page by page (a d10 and
  a d7 per member, DIRTEN twice), THE PRIEST SHOUTS ... A FIREBALL EXPLODES (15 each: DIRTEN down before the fight), 13
  Enters in all (ours pages the fireball's lines as the original), QUICK. **981 draws identical, every cell.** The
  original numbers the downed DIRTEN as figure 6 (30,14), ours lists him apart (`downcell`), so cmpdraws' "positions"
  lines name figures 6-8 differently: the cells agree. **MATCH.**
- **Check 70, the priest's LEAVE** (L): the fireball first, 5 Enters, QUICK. **1164 draws identical, every cell**;
  CEDRIC falls; at CONTINUE BATTLE the original holds him dying (status 5, `partyrec.py`), ours 4; both saves 4, HP 0.
  **MATCH.** (Q4: a win with a death; the check guards the state, not the verdict.)
- **Check 71, 2:20 a slums patrol's RUN** (guards chat 57's PARTY_CHECK change): check 17's start; the seed found in
  ours (a batch run: `load=G,tpseed=<s>,Up,wait,wait` for 60 seeds in one run, 8 s): tpseed 33330018 meets SEEDY-LOOKING
  KOBOLDS on the first step (0x9B3A's d13 above 12; 0x9D58's menu). PARLAY, HAUGHTY (0xB2A1's 10 + d30 + [6DCF] lands
  in 75-85): PAY / SURRENDER / RUN / FIGHT; RUN: 0xB488 `PARTY_CHECK [6C1B], 0, [6E81], [6E79], [6E79], [6E79]` leaves 0
  in [6E79] (operand 6 written last), [9805] is above it: the fight (0xB157). QUICK: **1109 draws identical, every
  cell**; BAKSHI down; CONTINUE BATTLE NO, 9 XP each, the treasure's EXIT, NO: 3,4 S 10:58. **MATCH; 8 differences on
  the code before 6b2428f.**

## Chat 57: PARTY_CHECK's cells (Player 22's (d)), checks 65-67 (3:14 a door trap, 5:3 Cadorna's cell, 1:18 a rest interrupted by a fight: the first fight check), DIFFCHECKS 67/67; two fights compared draw for draw

- **ECL PARTY_CHECK** (opcode 0x1E, GAME.OVR 0x217B; its writer 0x211D): operands 3, 4, 5, 6 get the party's worst,
  best and average and 0 (a field), or 0, 0, an unset stack byte (left alone in ours) and the effect flag (field 0).
  Two fields only: [6BA7] (record +0x79, find / remove traps) and [6C1B] (record +0x11C, movement); any other writes
  nothing. Ours wrote 0, the average, the best, the worst. The scripts: 3:14's B3A2 (every Kovel trap: d100 under
  [6E7A], now the best, finds it; the disarm uses it too), 2:20's RUN at PAY / SURRENDER / RUN / FIGHT (0xB488:
  COMPARE [9805] (the monsters' movement) with [6E79], 0 in the original: RUN goes on to 0xB157, never away), 3:14's
  and 8:13's Find Traps tests (field 0). `ecl_vm.gd` `_party_check`.
- **Check 65, 3:14 a door trap** (`mksave.py J G 3 14 11 9 S`, tpseed 2222224b): south onto 11,10 (event 3 ->
  0x99D6 -> B3A2): d100 = 21 under the best find-traps (28-32 with this party; the average far lower): YOUR PARTY
  DETECTS A TRAP, AVOID TRAP (0x4A13 = 1). **MATCH on 6b2428f; 3 differences on the code before** (the blade fell:
  0x4A00 = 1, RHIANNON's HP).
- **Check 66, 5:3 Porphyrys Cadorna's cell:** 5:3's init picks its map by 0xC04D ([3,5,5,3] at 0x9C24, DAX block data
  2 bytes in), so the cell is map 5's 14,10 (value 178, & 31 = 18 -> table 0x9B99 -> 14 -> 0xAFD5). It needs 0x4A66
  bit 2 clear and 0x4A6B bit 8 set (16, 32 clear). Start: `mksave.py J G 5 3 14 11 E 4a6b=8`, ours took the jump and
  ENCAMP SAVEd (H, renamed G). tpseed 11111111, Left, Up through the door; PRESS RETURN; KILL ('WAIT!...' 0x6E7C bit 1),
  LEAVE ('...I'LL RAISE THE ALARM' bit 2), RELEASE, TAKE ME WITH YOU? YES: 0x4A6B = 24, 0x4A66 = 2, the party back on
  14,11 turned round (0x9C4B). **MATCH.**
- **Check 67, 1:18 a rest interrupted by a fight (the first fight check):** check 56's start, ENCAMP REST eight hours,
  the plaza's rest entry at 13:16 (0x9960: 0x9F86's d8 picks orcs, COMBAT), everyone on QUICK, CONTINUE BATTLE NO, PRESS
  RETURN, the treasure's EXIT, NO: 12,8 E 13:18. **Draws compared first** (`cmpfight2.sh G 11111111 ""
  "up,e,r,h,i,i,i,i,i,i,i,i,r"`, OSECS=240): **1290 draws identical, every figure's cells, the same end.** Chat 55's
  "ours won in round 2" was the harness: `quickall,fightend` reached ours while the party still rested; ours' keys wait
  eight times first. **MATCH**, three repeat runs too.
- **5:3's awake giants** (check 63's start, tpseed 22222222, SEARCH on, west: the bucket, PRESS RETURN, THE GIANTS ...
  CHARGE!, COMBAT, PRESS RETURN): **1041 draws identical, the party destroyed in both.** No end save (the game ends):
  not a check.
- **5:6's priest** (check 25's start with 0x4A69 bit 128 cleared: c34d's party had cleared the temple; tpseed 11111111,
  Left, Up, Up, Left, Up onto 1,2, PRESS RETURN, KILL THEM): the party wins in both, the same end (CONTINUE BATTLE, HP,
  DIRTEN at 0), but **the draws part at 940 of 966**: at DORN's turn the original draws a d8 at GAME.OVR 0x0AC3A and a d4
  at 0x0AC63, ours the d4 the others drew at 0x0AC2B (BRAM, LIRA move further in the original after it). To Combat
  (board). Not a check until it matches. The original's trace: lab `data/c57/priest_orig.txt` (the presser never saw QUICK
  on row 24 here, so CONTINUE BATTLE was answered by hand; `partyrec.py ARN ... DIRTEN` for the end).
- **The gate is DIFFCHECKS 67/67** (~80 s).

## Chat 56: Q24 (a script's menus of two or more choices: the letters only), checks 62-64 (6:19 / 6:25 Q24, 5:3 the sleeping giants, 4:10 the marble chest), DIFFCHECKS 64/64; diffcheck.sh's no-save guard

- **Q24 (Jeremy, 2026-11-18): the original's keys only.** GAME.OVR's menu routine 0x8B57 (shared by MENU_HORIZONTAL
  0x1E17, PARLAY 0x3311 and ENCOUNTER_MENU 0x2C3E) reads a key; 0x0D is taken only when its argument [bp+8] is set,
  and then gives choice 0 (the first, never a lit one). MENU_HORIZONTAL sets it for a one-choice menu (0x1E5A:
  PRESS <RETURN>), PARLAY (0x3370: push 0) and ENCOUNTER_MENU (0x2F18: push 0) never. Ours (`main.gd`
  `_unhandled_input`): a script's horizontal menu of two or more choices takes its letters (digits too, ours' fallback
  where two choices share a first letter: the original builds distinct highlight letters, 0x8A40) and the mouse;
  Enter, keypad Enter, Space and Left / Right do nothing. One-choice, vertical and WHO menus keep Enter.
- **Check 2's keys:** Enter (ENTER CAVE) and 2 (IGNORE CAVE) became E and I, the original's keys; resealed. With Enter
  ignored ours had stayed at the menu and ended with 0x4A87 = 1 (the original 3).
- **diffcheck.sh: a run that never saved is a difference** ("no save: ours.cfg unchanged by the run"). Check 2's start
  cfg was an end-like state at the cave: a run ending in camp (F2 doesn't save there) compared equal to the original's
  end. Every check saves (64/64). Break test at 61 with the guard: SUBTRACT 54/61, ADD 60/61.
- **Check 62, 6:19 / 6:25 (Q24):** check 2's start and the original's end; at ENTER CAVE / IGNORE CAVE Right, End,
  Enter, keypad Enter (nothing), E; the dragon's two pages; at the menu again Right, Enter, keypad Enter, I. Its start
  cfg is check 32's. **MATCH on 9f5b101, 15 differences on 18c3cd1** (the old code took IGNORE by Right + Enter and
  then camped on E). The original's end is check 2's: the ignored keys weren't replayed in DOSBox (the routine above
  and chat 53's DOSBox observation).
- **Check 63, 5:3 the sleeping giants:** `mksave.py J G 5 3 2 7 W`'s jump drops the original to DOS (as chat 40's
  into 5:3), so ours took the jump and saved (ENCAMP SAVE H, renamed G), as check 24's start: 2,7 W 10:56, the hour
  under 14 (four giants). tpseed 11111111, west onto 1,7 (its map value 39, & 31 = 7: 0xA51F): the surprise roll (0x9914:
  PARTY_SKILL_CHECK, SURPRISE) gives AS YOU ENTER THE ROOM YOU SEE SOME SLEEPING GIANTS in both; Enter (nothing),
  SNEAK OUT QUIETLY: back on 2,7 facing E (0x9C4B). **MATCH.** Seen (display): the original's position line keeps
  "W" after SNEAK OUT until the screen is redrawn (the camp shows E); ours shows E at once. The awake branch
  (seeds 22222222, 33333333, 60606063 with SEARCH on: the bucket kicked aside, THE GIANTS ... CHARGE!) ends in a
  fight on every choice, FLEE included: left for a fight check.
- **Check 64, 4:10 the marble chest:** check 12's real start (12,5 N; a jump into 4:10 lands at 0,4 E) with cells set
  in the start save, read by both games: 0x4AF2 = 10 (the giant skeleton beaten), 0x4A01 / 02 / 03 / 07 = 0 (the
  skeleton, zombie and wight squares quiet), 0x4A43 = 251 (the crypt at 12,4 done). 37 steps (route.py) to 6,6 E,
  SEARCH on, east onto 7,6 (event 5, 0x9DDC: 0x4AF2 over 9, 0x6DCA = 1): YOU FIND A MARBLE CHEST. OPEN IT? Enter
  (nothing), YES: THE PARTY HAS FOUND TREASURE, 5095 experience each, the treasure screen, EXIT, NO (leave the rest):
  0x4A49 = 255, 7,6 E 11:41 (the searched step ten minutes). **MATCH.**
- **The gate is DIFFCHECKS 64/64** (~75 s).

## Chat 55: checks 51-61 (1:18, 7:23, 1:24, 2:15, 6:28, 1:18's rest, 3:8, 5:7, 4:2, 5:4, 5:5), DIFFCHECKS 61/61; an arrival's square event after its on-move, the previous square after a step that leaves the area

- **Check 51, 1:18 Podol Plaza** (`mksave.py J G 1 18 12 8 E 4AB0=1`): PLAZA AHEAD: DISGUISE (0x4A35 = 1), then the
  square's event: 12,8's d25 (YOU SPOT A GROUP OF GOBLINS ... LAUGH TO THEMSELVES AND WALK ON), the shrine at 13,8, the
  robed orc at 14,8: GREET, NO (escorted out to 13,8: 0x4A38 = 1, 0x4A19 = hour + 2), back onto 14,8 (nothing).
  **DIFFERS on ab4d271** (4 differences: ours ran no event after the arrival's menu), **MATCH on 70cfcd3**.
- **Check 52, 7:23 Yarash's pyramid** (jump to 5,1 N): the dial at 5,0, CHANGE THE SETTING? YES, COPPER (0x4A50 = 1);
  back to 5,1, SEARCH on, Yarash's desk at 6,1: five journal entries (0x4A52 bits 64, 128). MATCH.
- **Check 53, 1:24 on map 31** (jump onto the hay beds 10,14 W, 0x4A44 = 2): SEARCH THE BEDS (nothing), 9,14 and a bump
  west (a d60 each), 9,15 (the beds again: 0x4A0A = 1, nothing). MATCH.
- **Check 54, 2:15 Mendor's library** (jump onto 11,12 W): the mad fighter, PARLAY, NICE (a d4 scream), invite YES,
  insist YES: MAD MAN joins (NPC_ADD 25). **DIFFERS on 70cfcd3** (0x49F1: ours wrote the jump step's square 14,5, the
  original keeps the save's 14,4), **MATCH on d1279ef**.
- **Check 55, 6:28 Zhentil Outpost** (jump to 6,0 W): the init puts the party on 7,0 S at hour 0, the escort and the
  guard's tour (nine texts), the quarters at 5,0, east and back: WALK AROUND. MATCH.
- **Fixed: an arrival's on-move that stops (a menu) or prints is followed by the square's event** (GAME.OVR 0x3FFF
  on-move, 0x400E [0x49E5] unless 0x442F, a NEW_ECL): ours ended the arrival with the on-move's menu.
- **Fixed: a step's previous square is written after its on-move, and not when the on-move leaves the area**
  (GAME.OVR 0x4199 on-move; 0x41A1: 0x442F set, the arrival, then 0x423B; else 0x41B9-0x41CE write 0x6AAD/0x6AAE to
  ECL cells 0x49F0/0x49F1). Ours wrote it before the on-move.
- **Check 56, the first rest** (1:18 12,8 E, a jump save: the plaza's rest odds 2, encounter 16): ENCAMP REST two
  hours: twelve interruption rolls in ours, none hit; 12:56 in both. MATCH. (Eight hours: interrupted at 13:16 by
  orcs in both; the fight not compared draw for draw, so not a check.)
- **Check 57, 3:8 City Hall** (jump to 4,5 S): the council guard at 4,6, DO YOU LEAVE? YES (4,5 N); ENCAMP REST two
  hours: interrupted at 11:02 in both (City Hall's rest entry: 0x6DD2 = 1, 0x6DD3 = 101, the guard again), YES. MATCH.
- **Check 58, 5:7 the trap door** (jump onto 8,5 N): OPEN IT? YES, WHO WILL OPEN IT? THRENDER GRONE, the d20 + 1
  against his record: he looks away; JUMP THROUGH? NO. MATCH.
- **Check 59, 4:2 the chained man** (jump onto 2,15 N): FREE: UNLOCK (no key), PICK LOCK, BREAK CHAINS; PARLAY NICE;
  LEAVE. MATCH.
- **Check 60, 5:4 the kitchen** (check 23's start: the only way in is from 15,8): TALK TO THE OVERSEER twice (the
  boiling oil: DAMAGE, four d6/d7 and a d20), KILL THE OVERSEER (no fight): the paper's runes, the hedge maze's
  password, 0x4A66 bit 128. MATCH. From a jump save the original quit to DOS at the runes' press: a jump-save artifact.
- **Check 61, 5:5 the tower giants** (check 28's start and walk): NO at the argument, the laughter, STAY / LEAVE:
  LEAVE (9,11 W). MATCH.
- Break test at 51: SUBTRACT 47/51, ADD 50/51; at 61: SUBTRACT 55/61, ADD 60/61.
- Jump saves: `mksave.py J G ...` reads lab slot J: put the pristine J back first (`data/c50/slot.py
  data/c48/slotJ_backup J game J`); 52-54's starts were made from 51's (0x4AB0 = 1 in both games' start, no effect).
  A jump save's patched 0x49F2 survives the original's load (6:28's init then skips its placement), ours writes the
  block on load: only a jump save can tell the two apart (a real save holds its own block there).
- Driving the original: a key pressed while the original walks the party (6:28's tour) can be dropped; ours' replay
  waits for idle, so the key list counts one Enter per text.

## Chat 54: checks 49 (8:27, a bump into the water at the boat) and 50 (8:16, the moat), DIFFCHECKS 50/50; the band's refused step, the wilderness box, the nomads' kobolds

- **Check 49, 8:27 the boat again:** check 34's keys to the boat at overland 9,29 (shown 35,29; tpseed 11111111),
  STAY, Right into the water east: the original asks WILL YOU TAKE IT? again, facing E, no minute passing (DOSBox);
  TAKE BOAT: New Phlan 15,1 facing E. **DIFFERS on 586f0cf** (8 differences: ours stayed on the band, the clock
  18 minutes on), **MATCH on f5818d1**. Break test at 49: SUBTRACT 45/49, ADD 48/49.
- **Check 50, 8:16 the ruined castle's moat** (8:16's second check; check 7's start): the arrival at 8,14 N, PRESS,
  east to 11,14, south onto 11,15 (event 14: its on-move entry wants facing S and prints nothing on arrival), south
  again: AHEAD OF YOU IS A MOAT ... YOU CANNOT PROCEED (0x9C4D, 0x6DC9 = 255), the party stays at 11,15 S 11:00 in both
  (DOSBox, seed 11111111). **MATCH** on df5f23f. Break test at 50: SUBTRACT 46/50, ADD 49/50.
- **Fixed: a refused step on the band runs the square's event** (Player 20's (b), 7:26 11,28): GAME.OVR's band move
  (0x16EE3) refuses water and the poisoned river with no time passing, and the step routine then runs ECL entry
  [0x49E5] whether the party moved or not (0x4228), as in 3D (chat 48). p19c2 `begin s10d`: draws agree to 5003 of
  5410 (were 1568); the next difference is a fleeing goblin guard (Combat's).
- **Fixed (display): the wilderness box after leaving a non-wilderness block** (chat 53's (b)): the walking input
  (0x17054) ends with 0x49F9 = 0x49FA (0x173E7); an arrival sets 0x49F9 to the mode left (0x3F2B); the modes come
  from the block number (0x3F4C: 25-27 the wilderness, everything else 1, 6:19's cave too); on the wilderness branch
  (0x17285) a 0x49F9 under 2 redraws the whole screen (START.EXE 0xBA:0x2B5E: the ICONs, the view, the party list), so
  the box is empty at the first walking menu. Start-up sets 0x49F9 = 1 (0xE9BE). The redraw at the end of the arrival
  (0xBA:0x767) is the party list only. A 3D arrival (8:27's boat into New Phlan): an empty box in both (no text there).
- **Not PARTY_STRENGTH: the nomads' kobolds** (Player 20's (a)): ours' formula is the original's (0x200C, ECL opcode
  0x1D; the original adds into a byte, ours caps at 255). 7:17 0x9B20 asks for max(PARTY_STRENGTH, 56 - [4A00]) / 2
  per LOAD_MON; at the first wave [4A00] is 0, so 28 + 28 kobolds in both; the original's LOAD_MON (0x1196) stops only
  at 63. The original seats 36, ours 48: to Combat (placement). The ECL dispatch: a cmp chain at GAME.OVR 0x3C79-0x3EAD
  (`3C op 75 07 0E E8 rel`), e.g. 0x0B LOAD_MON 0x1196, 0x1C CLEAR_MON 0x1FA3, 0x1D PARTY_STRENGTH 0x200C.

## Chat 53: checks 47 (6:19, the silver dragon's cave) and 48 (7:22, the rocks), DIFFCHECKS 48/48; two input and display differences seen

- **Check 47, 6:19 (the dragon's cave, the CHALLENGE path):** `mksave.py J G 6 25 10 10 N 4A87=0 49C3=10 49C4=10
  strong`, tpseed 11111111. Up (the jump: "OFF IN THE DISTANCE..."), Up (10,9, 22:56: the dragon lands by a cave),
  E (ENTER CAVE: 6:19's magic mouth), S (STATE NAME AND INTENT), Enter, End, Enter (the vertical menu's CHALLENGE),
  Enter, S (SLAY DRAGON), Enter, F (FOLLOW), A (ATTACK: 0xA0DF `DAMAGE 192, 11, 6, 0, 4`: BAKSHI, RHIANNON and
  PHINEAS hit for 36 each in both), Enter, Enter (NEW_ECL 25: the cave menu again), E (the magic mouth again: 6:19's
  0x9918 tests 0x4A87's bit 128 with `COMPARE [6E7A], 1`, so the bit never stops it, in both), L (LEAVE), I (IGNORE
  CAVE). **MATCH** on 93d286e and 8c87c86. Lab `data/c53/chk47/`.
- **Check 48, 7:22 (outside Yarash's pyramid, the rocks):** `mksave.py J G 7 22 15 0 S`, tpseed 11111111. Up (the
  jump; the init puts the party on 15,0 S; the arrival's event: the secret-door roll, "A SECRET DOOR IS FOUND
  BEHIND YOU." in both), Enter, S (SEARCH on), Up x7 (15,7, ten minutes a step), Right (W), Up (14,7, 12:16: "YOU
  SEE ROCKS SCATTERED ABOUT..."), Enter (searching: the tingle, GO BACK / MOVE ON / THROW A ROCK), T, Enter (the
  menu again, 0x4A4D bit 2), G (GO BACK: 0x992D's table index 8 puts the party on 15,7 E), Left. **MATCH**. Lab
  `data/c53/chk48/`. (7:22's event tables: kind 0x9B91 + event, kind 5 the rocks at events 15-17, as ours reads them.)
- **The gate is DIFFCHECKS 48/48** (~60 s). Break test at 48: SUBTRACT 44/48, ADD over 200 47/48 (the same checks
  as at 46).
- **Seen, not changed (input): a script's horizontal menu with two or more choices ignores Enter in the original**
  (6:25's ENTER CAVE / IGNORE CAVE, 6:19's STATE NAME AND INTENT / LEAVE: Return and keypad Enter do nothing, End
  and Right don't move the lit choice; only the letters choose). One-choice menus (PRESS <RETURN>) and vertical menus
  take Enter. Ours takes Enter for the lit choice (the first). To design (board), like Q13's arrows.
- **Seen, not changed (display): after a NEW_ECL arrival the original redraws the whole screen once the scripts
  end, and the box goes blank:** the jump's NEW_ECL 25 prints "OFF IN THE DISTANCE..." (seen printing, the position
  line still the old area's) and then the box is empty, the overland drawn; after 6:19's LEAVE (NEW_ECL 25), IGNORE
  CAVE leaves an empty box, where the same IGNORE after a step (no NEW_ECL) keeps the question. Ours keeps the text
  in all three. Only seen in the wilderness (6:25); 3D areas and the rule's place in GAME.OVR (the arrival,
  0x3EFA-0x403E) not read. Next main chat.

## Chat 52: check 41 (6:1, the captain's door), five NO checks (42-46), the previous square after a stopped edge step, DIFFCHECKS 46/46

- **Check 41, 6:1's captain's door:** check 39's keys, then Right, Up (7,10), Left, Up to 7,11 (event 4, 0xAA17;
  0x4A09 and 0x4A0E are 0 from check 39's start): the two guards, SHOW PASS / LEAVE / BRIBE / ATTACK; B (refused:
  "GET OTTA' HERE YA SCUM'", ATTACK / LEAVE), L: 0xB5A5 puts the party back on its previous square, 7,10 S 18:35,
  no fight, the refusal's text kept in both games. **MATCH** on 246a7c8. Lab `data/c52/chk41/`.
- **Answering NO where the script prints nothing** (chat 51's box rule; statediff compares the state, the text was
  compared on the screens by hand), each from a `mksave.py J G` jump save, tpseed 11111111, in areas with no NO check:
  - **42, 8:13:** 10,14 S, Up to 10,15 (event 28, 0x99C1): DO YOU WANT TO LEAVE?, NO (EXIT), Left: the question
    stays through the turn in both. **MATCH**.
  - **43, 3:14 Kovel Mansion:** 7,5 W, Up to 6,5 (event 15, 0xAC2E): the two thieves, WILL YOU CHASE THEM?, NO
    (0xB343: SPRITE_OFF, PICTURE 255, EXIT; 0x4A16 = 255 from before the menu), Left: the text stays. **MATCH**.
  - **44, 2:20 the stable:** SEARCH on, 4,2 E, Up to 5,2 (event 5, 0xA3F6; 11:06): the original prints the stable's
    text and at once the leather bag's question (ours shows only the second: display only, the same box after);
    NO (0xB250: PICTURE 255, EXIT), Left: the question stays. **MATCH**.
  - **45, 4:21 Sokal Keep's south edge:** 7,15 S jump (the keep's init: 8,14 N, THE BOAT DISEMBARKS YOU), Enter,
    Right, Right, Up (8,15), Up through the edge door: DO YOU WANT TO TAKE A BOAT BACK TO PHLAN?, NO (0x9992: the
    stop 0x6DC9 = 255): the stopped step clears the box in both, no minute (10:57). **DIFFERED** on 246a7c8:
    0x49F1 original 15, ours 14.
- **The fix (`main.gd`):** a step off the map that the on-move script stops writes the current square to
  0x49F0/0x49F1, as any refused step (chat 42); one that leaves the area keeps the square before (check 7, 8:16's
  south edge into the wilderness). Still inferred from cases (the original reaches 0x49F0 through a base register:
  no literal address in GAME.OVR). Check 45 MATCH after it; the other 44 unchanged.
- **A lab trap found:** `data/c51/dc_new.sh` copies `$DC_DATA/game` with `cp -r`; the lab's `cd/game` is a symlink,
  so each check ran in the one shared `~/gbr/checks/data/game` (two checks at once raced: check 41 once played 42's
  start). `data/c52/dc_new.sh` copies with `cp -rL`. `diffcheck.sh` itself was never affected (its `data/game` is a
  folder); the shared copy's F and G slots were overwritten, which no check reads (each removes them first).
- **Check 46, 3:0 at night (the locked shop door):** `mksave.py J G 3 0 14 8 N 49C9=20` (the on-move's 0x99AF asks
  only from 20:00 on, 0x49C9 >= 14 giving 0x6E7D = 8, at a square with no event facing wall 9: 14,8 E), Up (jump),
  Right, Up: THE DOOR IS LOCKED. DO YOU WANT TO BREAK IN?, NO (0x99E4: the stop): the box cleared, no minute, in
  both. **MATCH**. Lab `data/c52/chk46/`.
- **Seen, not changed (a jump-save artifact, maybe more):** started facing E, ours asked the door's question at the
  jump's arrival (the arrival's on-move with 0xC04E computed for 14,8 E); the original asked nothing and its next Up
  walked through the door into the shop (15,8, 20:57): after a script's jump its 0xC04E/0xC04F keep the old area's
  values until a turn or step (after a turn it asks, 14,8 E 20:58). Real arrivals (an edge step, a boat) may show
  the same in a rare case (arriving at night facing such a door); not checked.
- **The gate is DIFFCHECKS 46/46.** Break test at 46: SUBTRACT 42/46, ADD over 200 45/46 (the same checks as at 40).

## Chat 51: check 38 (8:29 -> 2:20 -> 8:29: across the map edge both ways, no step carried on), checks 39 and 40 (6:1), the place compared, DIFFCHECKS 40/40

- **The fix** (Player 18's request): ours carried a step through a map edge (the leaving script's CALL 0xC01E) on into
  the new area when the arrival showed nothing: one square further in, a minute later (`main.gd` `_arrival_event`,
  from a chat 6 note "Slums 0,4 W arrives in Kuto's Well at 14,4"). DOSBox shows no such carry: 2:20 0,4 W arrives at
  8:29 **15,4 W, 07:20** (the minute of the step only), and 8:29 15,11 E at 2:20 **0,11** (with the Slums' greeting,
  where ours already stopped). Player 18's logs (p12-p18) agree in all 54 crossings. The carry and the VM's
  `stepped_through` flag are gone; a step through the edge now ends on the edge square, as a jump does.
- **Check 38:** check 36's start (8:29 7,14 S 06:52), tpseed **33333333** (60606063 and 11111111 and 44444444 roll an
  encounter on the way), the route 7,14 -> 7,8 -> 12,8 -> 12,9 -> 13,9 -> 13,10 -> 15,10 -> 15,11, east into the Slums
  (0,11 E 07:09, the greeting), 0,11 -> 0,8 -> 1,8 -> 1,7 -> 2,7 -> 2,4 -> 0,4, west into Kuto's Well (15,4 W 07:20),
  Left, Right; ENCAMP SAVE (slot J, copied as F). Ours: the same keys, `wait,wait` after them, then F2. **DIFFERS** on
  bdf2ea6 (ours at 14,4 07:21: 0x49C7 the clock, 0x49F0 the previous square); **MATCH** with the fix. Lab
  `data/c51/chk38/` (keys in `data/c51/k38.txt`), sealed as `~/gbr/checks/data/38`.
- **The box after a declined question (display only, chat 50's open item):** the original's MENU_HORIZONTAL leaves the
  text box as it is; what follows decides. DOSBox: NO at Kuto's Well (8:29 0xAF71: MENU, EXIT; both after a plain step
  onto 7,7 and after the climb up) keeps the question, through a turn, until a step to a square with its own text or
  none; the rowboat's NO (7:26 0xAD47) and the altar's two NOs (5:6, subroutine 0x9AD7) clear it with their own
  PRINT_CLEAR " "; the nailed door's NO (8:29 0xAA96, an on-move script that sets the stop 0x6DC9 = 255 first) clears
  it with the stopped step that follows. Ours cleared the box at any menu choice; now a script's horizontal menu
  leaves the script's text (`main.gd`, the menu branch of `_unhandled_input`; vertical, encounter, WHO, PARLAY and
  DAMAGE's pages as before). Ours from the same starts and keys shows what the original shows in all four cases.
- **Check 39, 6:1 at last (the Buccaneer base):** check 35's start and route (6:25, tpseed 11111111) to 12,31, ENTER
  instead of LEAVE: the party is taken in to 6:1's merchants' camp, 8,10 S ("YOU ARE IN THE MERCHANTS' CAMP AREA.", no
  minute passing; the gate text at 0x9BCF never shows in the original, nor in ours). **MATCH** on 317e966. Lab
  `data/c51/chk39/`, sealed as `~/gbr/checks/data/39`. **Every area now has a check.** The slave pen (0x9D96: the boy,
  the vertical menus) and the captain's door (0xAA4B: SHOW PASS / LEAVE / BRIBE / ATTACK) are the next 6:1 checks from
  this start (walks inside 6:1, guards' rolls on the way).
- **Check 40, 6:1's slave pen:** check 39's keys, then Right, Up (7,10: the camp text again), Right, Up to 7,9 facing the
  pen (0x9D96 wants the wall ahead, 0xC04E, to be 8): the three pages (the pen, the boy, the merchant), the vertical
  menu WHAT WILL YOU DO?, End, End, Enter: SAY NOTHING (0xB59A: PICTURE 255, EXIT; 0x4A01 = 1, the box cleared in
  both games, as a vertical menu's choice clears it). **MATCH** on 635dfbc, ours' log on the same squares and pages.
  Lab `data/c51/chk40/`, sealed as `~/gbr/checks/data/40`.
- **The gate is DIFFCHECKS 40/40** (~50 s). Break test (the clone `data/c44/brk` on origin/main): at 38 SUBTRACT 34/38,
  ADD over 200 37/38; at 39 (with the place compared) 35/39, 38/39; at 40 36/40, 39/40.
- **statediff.gd compares the party's square and facing** in a 3D area (the original's save 0x3201 x, y, facing x 2
  when the view byte 0x3206 is 1; ours' `[place]`): memory alone caught check 38's carried step only through 0x49F0
  and the clock. All 39 match with it; on bdf2ea6 check 38 now also shows `place: original 15,4 W, ours 14,4 W`.
- Lesson: `pl.py do` keys at 0.6 s apart were fine here, but a save made into the check's own start slot (J) loads the
  end state on the next `boot j`: put J back (`data/c50/slot.py`) after every ENCAMP SAVE J.

## Chat 50: checks 36 (8:29, climbing out of Kuto's well) and 37 (7:26, the rowboat and the pyramid), DIFFCHECKS 37/37

- **The fix first** (663cf93, Player 17's request): 8:29's climb up (0xA245: "YOU MAKE THE LONG, ARDUOUS CLIMB UP THE
  WELL.", LOAD_AREA_MAP 29, CALL 0x2C90, GOTO the search entry 0x9A23) reads the square's event from the map just
  loaded: on the street the well square (event table 0xAFCE -> 0xA2D1) asks "RUNGS ARE SET IN THE SIDES OF THE WELL
  WALL. DO YOU WANT TO CLIMB DOWN?". Ours followed a script's LOAD_AREA_MAP only when the script stopped, so 0x2C90 read
  the catacombs' square at 7,7 (event 16: "YOU ARE JUST EAST OF KUTO'S WELL.", no question). Now the VM's square read
  (`main.gd` `_script_square_info`) takes the map the script loaded.
- **Check 36:** check 30's start (8:29 7,14 S 06:52), Right, Right, seven steps north to the well at 7,7 (CLIMB DOWN?),
  YES (the catacombs: CLIMB UP THE RUNGS?), YES (the street: CLIMB DOWN?), NO; tpseed 60606063. The original: slot J
  (`data/c50/slot.py` copies a save renamed, the character-file names patched), `pl.py boot j`, `seed.py set 60606063`,
  the same keys, ENCAMP SAVE J (renamed F). Ours: `load=G,tpseed=60606063,Right,Right,Up x7,y,wait,wait,y,wait,wait,n,
  wait,wait,F2`. **MATCH** on 5a0764c; **DIFFERS** on 0a28128 (before the fix: ours asked nothing after the climb and the
  NO's `n` reached the walking screen's N key, which set the clock: 0x49C7). Lab `data/c50/chk36/`, sealed as
  `~/gbr/checks/data/36`. Break test at 36 (the clone `data/c44/brk` moved to 5a0764c): SUBTRACT 32/36, ADD over 200
  35/36.
- **Check 37, 7:26 again: a second event in the middle band, the cheap way.** 7:26's table (y 0xB04A [10, 11, 12, 26,
  27, 28, 14, 16, 29], counts 0xB061 [2, 3, 2, 2, 1, 1, 1, 1, 1], x 0xB053, kinds 0xB06A): 0 the abandoned camp
  (around the nomad camp; 0x4A0E), 1 the nomad camp at 12,11 (check 33), 2 the city's north edge (12,26 13,26: CITY /
  GRAVEYARD / LEAVE), 3 its east edge (13,27: NORTH / SOUTH / BOAT / LEAVE), 4 its west edge (11,28), 5 the rowboat
  (6,14), 6 the pyramid (6,16), 7 the boat home (7,29). Band-local x is the shown x minus 13. Start: check 33's
  (`bot_band1`, overland 14,20 W 06:33 in 6:25); nine north, five east (across the band edge at shown 15,11), three
  south to shown 19,14: "YOU HAVE FOUND A ROWBOAT HIDDEN AMOUNGST THE REEDS. WILL YOU TAKE IT TO THE PYRAMID?", YES
  (0x49C3 6, 0x49C4 16: "YOU ARE IN FRONT OF A MAGNIFICENT PYRAMID...", ENTER / GO BACK), GO BACK (0x49C4 14); tpseed
  11111111, no encounter. **MATCH** on 5a0764c. Honest limit: YES + GO BACK ends in the same state as NO (the party back
  at 6,14), so the check holds the route, the rolls and the clock, not the choice. Lab `data/c50/chk37/`, sealed as
  `~/gbr/checks/data/37`. Break test at 37: SUBTRACT 33/37, ADD over 200 36/37.
- **Seen, open for main (display only):** after NO at the well (0xAF71: MENU, then EXIT) the original keeps the question
  in the box (row 24 back to the walking menu); ours clears the box at any menu choice (`main.gd`, `_message.text =
  ""`). Not general: the rowboat's NO (0xAD47) clears the box in the original too. So the original's menu doesn't clear;
  the script's next ops do. Not changed yet: what ours does at 0xAD47-like paths must be checked first.
- Areas no check visits: 6:1 only, as before.

## Chat 49: checks 34 (8:27, the boat to New Phlan) and 35 (6:25, the slavers and the Buccaneer base), DIFFCHECKS 35/35

- **Check 34, 8:27 again: a second event in a checked band, the cheap way.** 8:27's band table (y at 0xABA6
  [8, 14, 15, 16, 29], counts 0xABB4 [1, 2, 3, 2, 1], x 0xABAB [11, 6, 7, 5, 6, 7, 6, 7, 9], kinds 0xABB9 [0, 1, 1,
  1, 2, 1, 1, 1, 3]): 0 the ruined castle (check 31), 1 the kobold horde (a fight), 2 the two caves (6,15: every
  neighbour is a kobold square), 3 the boat at 9,29. Start: check 31's (c34d's `bot_band3`, overland 3,20, shown 29,20
  E 12:50); six steps east and nine south (tpseed 11111111; no encounter on this route): "THERE IS A BOAT DOCKED HERE
  THAT WILL RETURN YOU TO THE CIVILIZED SECTION OF PHLAN. WILL YOU TAKE IT?", TAKE BOAT / STAY: STAY (`S`; 0xAAA2
  redraws the band's marks, writes nothing). The original: `boot j`, `seed.py set 11111111`, `right` x6, `down` x9,
  `s`, ENCAMP SAVE J (renamed F, the character-file names patched). Ours: `load=G,wait,tpseed=11111111,` the same
  arrows, `wait,S,wait,wait,F2`. **MATCH** on c6f6d30; one step short DIFFERS (0x49C4 28 / 29, the clock). Lab
  `data/c49/chk34/`, sealed as `~/gbr/checks/data/34`. Break test at 34: SUBTRACT 30/34, ADD over 200 33/34.
- **Check 35, 6:25 again.** 6:25's table (y 0xADD6 [8, 9, 10, 24, 30, 31, 32, 33], counts 0xADF5 [3, 3, 2, 1, 2, 5,
  5, 2], x 0xADDE, kinds 0xADFD; kinds 0-2 the dragon, 3 the anhkhegs (a fight), 4 the slavers ride by (0x9D2E: when
  0x4A8C = 255 and 0x4AA9, 0x4A10 are 0, the text and 0x4A10 = 1), 5 the Buccaneer base (ENTER / LEAVE), 6 the guards
  ride by (0x4A11 = 1), 7 the outpost (YES / NO)): slavers at 12,30 13,30 11,31 13,31 12,32 13,32 around the base at
  12,31; guards at 2-4,31-33 around the outpost at 3,32. Start: check 32's (`bot_band1`, overland 14,20 W 06:33);
  ten steps south (the tenth, to 14,30, refused by the map: no time passes, no roll, in both), west, south to 13,30:
  "A SMALL CARAVAN OF SLAVERS RIDE BY YOU TOWARD THE BUCCANEER BASE." (0x4A10 = 1), south refused, west to 12,30
  (nothing: 0x4A10 set), south to 12,31: "YOU HAVE REACHED THE BUCCANEER BASE...", ENTER / LEAVE: LEAVE; tpseed
  11111111, no encounter. **MATCH** on c6f6d30. Lab `data/c49/chk35/`, sealed as `~/gbr/checks/data/35`. Break test at
  35: SUBTRACT 31/35, ADD over 200 34/35 (35 uses neither).
- Seen, not a difference: the band scripts' eight-way tables (0x033D) are the heading times two; the original takes no
  diagonal step either (Home, PgUp, keypad 7 and 9 do nothing in the band).
- Areas no check visits: 6:1 only, as before.

## Chat 48: checks 30-33 (8:29 the catacombs' secret door; the three wilderness bands 8:27, 6:25, 7:26), DIFFCHECKS 33/33

- **Two engine fixes first** (7ce7091, d15afe3; Player 16's request): a script's [6B72] reads a plain cell, not the race
  (GAME.OVR 0x7C8F, the character window's read, has no case for 0x72; DOSBox at 8:29 5,8: the cell 0, 0x980D 0 after
  the search loop), so the secret-door searches' elf / half-elf +1 never applies; and every step attempt runs the
  square's event (ECL entry [0x49E5]) afterwards, a wall bump, a step the on-move script refuses and a locked door's
  refused try too (GAME.OVR 0x41A1-0x422D), unless the on-move script loaded a new script.
- **Check 30** is a Player run, not a lab save: Player 16's p16c3 in the original (start `p2start/p16c1_s6well`, the
  original's dice from tpseed 60606063), its keys as `segment.py` gives them (without `tplog`), slot H renamed G (start)
  and F (the original's checkpoint `s6pre12` at 8:29 1,10), the character file names in the saves renamed with them.
  It walks into Kuto's well, the arrow volley at 7,8, the secret door at 5,8 (eight d6 on arrival, nothing found; eight
  more at the bump north; LOOK finds it), the arrows at 4,13 and 2,10. Files in main's lab `data/c48/chk30/`.
- **Results:** MATCH on d15afe3; DIFFERS on f37a477 (before the fixes: ours found the door on arrival). All thirty:
  **DIFFCHECKS 30/30, ~40 s.** Break test (`data/c44/brk.py` on the clone `data/c44/brk` at d15afe3): SUBTRACT off by one
  caught (26/30), ADD over 200 caught (29/30). Also replayed (main's `data/c48/seglab/`, `OP_LAB` set): p16c2 (20 bumps
  north) 186 of 186 draws identical; p13b5 (Player 14's PICK) identical to draw 2350, then the kobold fight (Combat).

- **Check 31, 8:27 (the east wilderness band): the ruined castle, LEAVE.** The first check in a band. Start: c34d's
  `bot_band3.cfg` (overland 3,20 in band 2, shown as 29,20, 12:50) saved by ours' ENCAMP SAVE as slot G (as check 24's
  start); the original loads it. Keys: twelve steps north and eight east (the band's arrows move by compass; each step
  is 12 hours and an encounter roll; with tpseed 11111111 no encounter on this route), arriving at overland 11,8 (the
  band's position tables at 0xABA6 / 0xABB4 / 0xABAB / 0xABB9: y 8, x 11 is the castle; the docs' earlier "8,11" was
  y,x): "YOU FIND A RUINED CASTLE SURROUNDED BY QUICKSAND..." (0x4AA0 bit 0 set on arrival), ENTER / LEAVE: LEAVE. The
  original: `boot j`, `seed.py set 11111111`, `up` x12 and `right` x8 with waits, `l`, then ENCAMP SAVE J (renamed F).
  Ours: `load=G,wait,tpseed=11111111,` the same arrows, `wait,L,wait,wait,F2`. **MATCH**; one step short DIFFERS (a
  scratch copy, removed). Lab `data/c48/chk31/` (the start from `data/c48/g27/`), sealed as `~/gbr/checks/data/31`.
- **Check 32, 6:25 (the west band): the dragon.** Start: c34d's `bot_band1.cfg` (overland 14,20, 06:33) as G the same
  way. Eleven steps north and four west (tpseed 11111111): at 11,9 "OFF IN THE DISTANCE YOU SEE A LARGE DRAGON..."
  (0x4AA1 = 1), at 10,9 "...LANDS IN FRONT OF A CAVE" (0x4AA1 = 255), ENTER CAVE / IGNORE CAVE: IGNORE (`I`). The
  band's tables: y at 0xADD6, counts 0xADF5, x 0xADDE, kinds 0xADFD. **MATCH**; one step short DIFFERS (0x49C3).
- **Check 33, 7:26 (the middle band), entered from 6:25:** the same start, nine steps north and eleven east: at 15,11
  the next step east crosses the band edge (6:25's on-move: 0x49C3 = 3, NEW_ECL 26; no time passes on that step, in
  both), then east to overland 12,11: "YOU HAVE STUMBLED UPON A LARGE NOMAD CAMP..." (0x4A9F = 1), ENTER / LEAVE:
  LEAVE. **MATCH.** Seen, not changed: right after the crossing the original's place line shows 15,11 (ours' log
  16,11); one step on, both show the same numbers (25,11 at the camp).
- `diffcheck.sh` runs 33 (**DIFFCHECKS 33/33, ~40 s**). Break test repeated at 33: SUBTRACT 29/33, ADD over 200
  32/33 (at 31: 27/31, 30/31).
- **Areas no check visits now: 6:1 only** (the slave pen's GET HIM is behind a gate needing earlier state). A band
  check is cheap (a c34d checkpoint in or next to the band, ours' ENCAMP SAVE, a seed with no encounter on the route,
  the original from DOSBox: `pl.py boot`, `seed.py set`, arrows, ENCAMP SAVE); lab `data/c48/chk31..33/`, starts in
  `data/c48/g25/`, `g27/`.

## Chat 44: the replay waits for the engine, not for frames

No new checks (the Lead's note: the release's map first). Combat Chat 15 found checks 21 (3:11) and 24 (5:3) passing only
because the old automap's parchment made frames slow: ours' replay waited at most 300 frames after a key, and with the new
map's fast frames a chain of script DELAYs (24: AN ALARM..., A VOLLEY...) outlasted them, so Enter, E and F2 landed mid-text
and F2 never wrote. `_replay_keys` now waits until nothing is busy (ceiling 300 frames and 5 s, whichever later). Proof:
DIFFCHECKS 29/29 on origin/main, on origin/main + the new map (8b86606), and 21 / 23 / 24 / 25 with the old map's ink time
cut to 0.0001 s (Combat's failing case); break test repeated (SUBTRACT and ADD both caught). No key list or seal changed.

## Chat 43: DAMAGE's pages and PRESS <ENTER>, checks 25-29 (5:6 the altar, New Phlan's shops, 5:5 the giants, 7:22 the rocks room), DIFFCHECKS 29/29

- **The pause after scripted damage (the Lead's item 1, chat 42's finding):** the original's DAMAGE handler ends,
  whatever the form and whoever was hit, by drawing "press <enter>/<return> to continue" (GAME.OVR 0x37CD-0x37DF,
  colour 15) through START.EXE 0x709:0xBF5: row 24 cleared, the text at column 0, then GetKey (0x899:0x59), so any
  key goes on. Not after THE ENTIRE PARTY IS KILLED (ours opens the end program there, as before).
- **The hit lines (GAME.OVR 0x959F, seen in DOSBox at check 25):** "  NAME is hit FOR n points of Damage." / "  NAME
  dies. ", printed with the column set to 38 first (0x9691), so each starts on a new row; a line that fills its row
  leaves the cursor on the next one (a blank row follows it: CEDRIC's and DIRTEN's 38-character lines); a new row
  past row 22 makes the printer show "PRESS ANY KEY TO CONTINUE" and start a cleared box at row 17; a cursor already
  past row 22 before a line gives a "PRESS <ENTER>/<RETURN>" page instead (0x9661, not seen). Each member's HP drops
  as their line prints. Ours (`ecl_vm.gd _box_line`): the same rows and pages as a queue of "press" menus
  (`_press_queue`); `main.gd` draws the page's prompt on row 24 in white, takes any key, and keeps a page's leading
  blank row. **Left:** ours' party list shows every member's new HP from the first page (the original lowers them
  page by page; the list is drawn by `game_screen.gd`, Combat's). Ours' pages at the altar: lab
  `data/c43/shot/press.png`; the original's in the run's dumps (`data/c35/chk25/orig.log` has only the end).
- **Check 24's ours keys** gain the key the original's already had (`...End,wait,Enter,wait,wait,wait,Enter,wait,E,
  ...`), resealed (`seal.sh 24`). With the old keys ours now fails check 24 (0x49C0: the E went to the prompt).
- **Check 25, 5:6 (Valjevo, temple side): the altar** (1,0, square type 8 → 0xA758, inside: bit 64, no patrol
  roll). Start: c34d's `bot_valjevo6.cfg` (0,0 W, 07:39) saved by ours' ENCAMP SAVE into an empty slot G (the
  original loads it). "YOU ARE BEFORE THE ALTER. NEAR IT IS THE OFFERING BOX..." YES: 0x4A6A bit 1, the treasure
  (THE PARTY HAS FOUND TREASURE!, EXIT, NO to going back), "THERE IS A FEELING OF SOMETHING IMMENSE AND EVIL..."
  (PRESS BUTTON), DAMAGE 224, 2, 10, 2, 0 (the whole party, no save: one roll, 12 each at seed 11111111), two pages
  (four lines, then three), the swords: NO. Keys: the original `wait=2 right wait=1 right wait=1 up wait=3 y wait=3
  enter wait=2 e wait=2 n wait=4 enter wait=4 space wait=3 enter wait=3 n wait=2` (SEED=11111111); ours
  `load=G,wait,tpseed=11111111,Right,wait,Right,wait,Up,wait,wait,Y,wait,wait,Enter,wait,E,wait,N,wait,wait,Enter,
  wait,wait,Space,wait,Enter,wait,N,wait,wait,F2`. **MATCH**, 0 differences. Lab `data/c35/chk25/`
  (`mkcheck35.sh 25`), sealed as `~/gbr/checks/data/25`; `diffcheck.sh` runs 25 (~38 s). Break test repeated (a lab
  copy, removed): SUBTRACT off by one caught (4, 18, 20, 21: 21/25); ADD over 200 caught (18: 24/25).
- **Checks 26 and 27, 3:0 (New Phlan): EXIT from a shop with no purchase** (the Lead's question for Jeremy: where
  does the party stand after a shop?). Starts: c34d's `bot_shopped.cfg` with its place set beside a shop door (13,9
  N for the arms and armour shop at 13,8; 11,9 S for the silver shop at 11,10), saved by ours' ENCAMP SAVE into slot
  G. Keys: the original `wait=2 up wait=3 y wait=3 e wait=3`; ours `load=G,wait,Up,wait,wait,Y,wait,wait,E,wait,
  wait,F2`. Both games leave the party on the shop's square, facing as it came in (13,8 N / 11,10 S, 06:01).
  **MATCH**, 0 differences each; no engine change. Pool's only shops are New Phlan's four (a scan of every ECL
  block for a COMBAT with 0x6EF6 = 1: 3:0 only). Lab `data/c35/chk26/`, `chk27/`. DIFFCHECKS 27/27; break test
  repeated (SUBTRACT 23/27, ADD over 200 26/27).
- **Check 28, 5:5 (Valjevo, the tower giants, LEAVE)** (10,11, square type 2 → 0xA485): from c34d's
  `bot_valjevo3.cfg` (11,7 W, 12:43) by ours' ENCAMP SAVE; nine steps over outdoor squares (patrol rolls: none at
  seed 11111111) to "THIS TOWER IS OCCUPIED BY FOUR GIANTS...", PRESS BUTTON, "'FROGS AND TOADS NOT SAME THING...'"
  YES / NO / ATTACK / LEAVE: LEAVE ("AS YOU QUICKLY LEAVE THE ROOM...", 0x9D0C) puts the party back on its previous
  square (0x49F0/1: 9,11) turned round (W). No flag; it checks the previous-square fix of chat 42 in a third place.
  Keys: the original `wait=2 left wait=1 up wait=1 right wait=1 up wait=1 up wait=1 up wait=1 left wait=1 up wait=1
  left wait=1 up wait=1 right wait=1 up wait=1 up wait=1 left wait=1 up wait=3 enter wait=3 l wait=3`; ours the same
  turns and steps from `load=G,wait,tpseed=11111111,`, then `Enter,wait,wait,L,wait,wait,wait,F2`. **MATCH**. Seen,
  not changed: the original's status line still shows the old facing (E) after LEAVE until its next redraw (the
  CAMPING line shows W); ours shows W at once.
- **Check 29, 7:22 (Yarash's pyramid, outside): the rocks room with SEARCH on** (14,7, square type 14): from c34d's
  `bot_pyramid2b.cfg` (15,12 S, 20:17); S (SEARCH), right, right, up x5, left, up: "YOU SEE ROCKS SCATTERED ABOUT THE
  SMOOTH FLAGSTONES.", PRESS BUTTON, GO BACK / MOVE ON / THROW A ROCK: THROW A ROCK ("SUDDENLY IT DISAPPEARS WITH A
  FLASH!", 0x4A4D bit 0), PRESS BUTTON, GO BACK. Seed 11111111. **MATCH**. (Without SEARCH the party is flashed away
  to 7:23: coverage-areas.md, 7:22.)
- `diffcheck.sh` runs 29 (**DIFFCHECKS 29/29**, ~45 s). Break test repeated at 29: SUBTRACT off by one caught (4,
  18, 20, 21: 25/29); ADD over 200 caught (18: 28/29).
- Not done: 6:1 (the slave pen's GET HIM, 0x4AA9 = 254, is behind a gate needing earlier state: `bot_heir` is after
  it), the wilderness bands 6:25, 7:26, 8:27 (events by the overland position 0x49C3/0x49C4 through byte tables, an
  encounter roll each step; 8:27's ruined castle, ENTER / LEAVE, sets 0x4AA0 bit 1 at overland 8,11).
- 5:6's other no-fight events with a flag: the smokehouse (0,6: 0x4A69 bit 64) and the coal storeroom (9,5 / 1,13:
  bit 16), both outside squares away (patrol rolls on the way). Areas no check visits now: 6:1, 6:25, 7:26, 8:27.

## Chat 42: check 24 (5:3 the portcullis), two engine fixes, DIFFCHECKS 24/24

The standing list (Q6, item 1), after the Lead's items (showcase item 5, test build 2's dry run).

- **The start (new way into the castle):** c34d's checkpoint `data/c34/cp_c34d/bot_valjevo5.cfg` (5:3 at 12,7 E,
  17:04) loaded in ours and saved by ours' ENCAMP SAVE into an empty slot G (`--keys=wait,E,wait,S,wait,G,wait,wait,
  N`): **the original loads it** (chat 40's jump into 5:3 dropped it to DOS). Any c34d checkpoint can start a check
  this way.
- **Check 24, 5:3 (Valjevo's outer castle): the portcullis** (the step west from 12,8 into the gate, on-move script
  0xA8A0): "A DEEP VOICE CALLS DOWN, 'WHAT IS THE PASSWORD?'" GIVE THE PASSWORD / FORCE THE GATE OPEN; FORCE: "AN
  ALARM STARTS RINGING!" (0x99D8: 0x4A64 = the hour + 1, the hour kept in 0x49C8/9), 0x4A6A bit 64, "A VOLLEY OF
  BOULDERS..." (DAMAGE 12, 2, 6, 0, 48: twelve throws at random members, each a d20 to hit, 2d6), then the door's
  LOCKED menu, EXIT. Seed 11111111: CEDRIC 5, ARN 10, BRAM 4, ELWEN 9 in both. (GIVE THE PASSWORD: the password is
  RHODIA, 0xAA5C; it writes only 0x6DC9, so FORCE is the one checked.) Keys: the original `wait=2 up right up right
  up up end enter wait=15 enter e` (End moves its vertical menu, Up/Down don't; it waits on PRESS <ENTER> after the
  boulders); ours `load=G,wait,tpseed=11111111,Up,wait,Right,wait,Up,wait,Right,wait,Up,wait,Up,wait,End,wait,Enter,
  wait,wait,wait,E,wait,wait,F2`. **MATCH**, 0 differences. Lab `data/c35/chk24/`, sealed as `~/gbr/checks/data/24`.
- **Fix 1, DAMAGE's draws (`ecl_vm.gd _damage`):** the original rolls the damage, then **always** picks a random
  member (dice 1 x party size, GAME.OVR 0x354C-0x355E) unless 0x40 (the whole party) is set, before it tests 0x80;
  the volley form (no 0x80) and the selected member's form never use that pick. Ours drew it only in the random
  member's form, so the volley form was one draw short (the first take: the same four hits but ARN's on the wrong
  members). Found with `trace.py` (the draws in `data/c42/trace24.txt`: 2 damage, the pick at 0x355e, then per
  throw member 0x36ad, d20 0x2bb4d, the next damage 0x3702).
- **Fix 2, the previous square (`main.gd _try_move`):** the original writes the square it stands on to
  0x49F0/0x49F1 at a step's attempt, before the on-move script, so a refused step (the gate) leaves the current
  square there; ours wrote it only on a completed step (0x49F0: original 12, ours 13). Not for a step off the map:
  check 7 (8:16's south edge into the wilderness) keeps the square before in the original. Inferred from these two
  cases; a wall bump with no script in between wasn't seen separately.
- `diffcheck.sh` runs 24 (**DIFFCHECKS 24/24, ~35 s**). Break test repeated (a lab copy, removed): SUBTRACT off by
  one caught (4, 18, 20, 21: 20/24); ADD over 200 caught (18: 23/24).
- Seen, not changed: ours doesn't wait on "PRESS <ENTER>" after the boulders' damage lines (the original does), so
  the keys differ there; a pacing difference left open for main (board), not in the saved state.
- Areas no check visits now: 5:5, 5:6, 6:1, 6:25, 7:22, 7:26, 8:27. 5:6 next: `bot_valjevo6.cfg` the same way.

## Chat 41: checks 22 (the save files) and 23 (5:4 the records building), DIFFCHECKS 23/23

Player 12's request (Lead's item 1): ours' save writer left 0-byte `CHRDAT<x><n>.ITM` / `.SPC` files for a member with
no items / no standing effects; the original loads a 0-byte .ITM as one garbage readied item (THAC0 148, ENCUMBRANCE
60420, every purchase refused as overloaded).

- **The original (DOSBox, lab `data/c41/`):** from save G with member 1's items taken out (record 0xC7 = 0, no .ITM)
  and member 4 (a human: only a Bless) without its .SPC, ENCAMP SAVE F over a slot holding a stale `CHRDATF1.ITM`,
  a stale `CHRDATF4.SPC` and a whole stale member 7: the original writes **no** .ITM for member 1 and **no** .SPC
  for member 4, and **removes** the stale ones; member 7's files (past the party's size) **stay as they were**.
- **Ours (`scripts/game/original_save.gd`):** an empty list now writes no file and removes the member's old one
  (`_put_or_remove`); files past the party's size are left, as the original. The record's item count (0xC7) is now
  the number of records written.
- **Check 22** (`~/gbr/checks/data/22`, sealed): that start, ours' keys `load=G,wait,E,wait,S,wait,F,wait,wait,N,
  wait,E,wait,wait,F2` (F2 is ignored while ours' camp is open: EXIT first). A check with a `files` list (new in
  `diffcheck.sh`) clears slots F and G in its game copy before the start (the shared copy's own G files would fill
  the start's gaps), then compares the `CHRDATF*` files ours left (names and sizes) with the original's before the
  usual statediff. **MATCH**; on the old writer: `DIFFERS (files) > CHRDATF1.ITM 0 > CHRDATF4.SPC 0`.
  **DIFFCHECKS 22/22, ~35 s.**
- **statediff fix:** it read every `CHRDAT<X>1-8.SAV` beside the save as the party; it now reads the members the
  save names (count at 0x3208, names from 0x3209), so a stale member past the party's size isn't counted (check 22's
  member 7 showed as "DIRTEN is in the original's party"). The other twenty-one still MATCH.
- **Break test repeated** (lab copy `data/c41/oldrepo`): SUBTRACT off by one caught (checks 4, 18, 20, 21: 18/22);
  ADD off by one over 200 caught (check 18: 21/22).
- `tools/check_save_files.gd <game folder> <slot> <scratch>`: the same rule without either game (loads a slot,
  empties member 1, saves over stale files, checks the files): PASS on the fix, 2 FAILs on the old writer.
- **Check 23, 5:4 (Valjevo Castle, north side): the records building** (event 8, entered at 15,9 facing S): "YOU ARE
  IN A BUILDING FULL OF RECORDS. DO YOU WISH TO SPEND HOURS READING THE RECORDS?" YES; with no alarm (0x4A64 = 0) and
  the hour 17 or less, each round draws RANDOM 19 (under 3: a scribe walks in); seed 11111111 gives none: "...RED
  WIZARDS OF THAY ARE ALLIED TO TYRANTHRAXUS" (0x4A68 = 1), the pattern of his activities (two texts, 0x4A68 = 2),
  "TO FIND ANYTHING MORE YOU WILL HAVE TO SPEND SO MUCH TIME...". No fight; the steps roll no patrol while 0x4A64 = 0
  (0x995D returns "less" and the step skips the RANDOM). **Start:** not a jump (chat 40: the original dropped to DOS
  on 5:3's jump): c27a's own checkpoint `data/c29/fx/c27a_5-4_giant` (written by ours' bot, loaded by the original
  since Player 5), at 13,12 E, slot I -> G, its 0-byte .SPC files left out (the writer's old bug). Route (route.py,
  avoiding events): Left, Up x4 (13,8), Right, Up, Up (15,8), Right, Up (15,9 S). Keys, the original `wait=2` first;
  ours `load=G,wait,tpseed=11111111,Left,wait,Up,wait,Up,wait,Up,wait,Up,wait,Right,wait,Up,wait,Up,wait,Right,wait,
  Up,wait,Y,wait,Enter,wait,Enter,wait,Enter,wait,wait,F2`. **MATCH**, 0 differences (both at 15,9 S 13:33, 0x4A68
  = 2). Lab `data/c35/chk23/` (`SEED=11111111 mkcheck35.sh 23 5-4 ...`), sealed as `~/gbr/checks/data/23`.
- **`diffcheck.sh`: every check now clears slots F and G in its game copy before its start** (was only check 22):
  the shared copy's own G files filled a start's gaps (check 23's members with no .SPC got the copy's). All 23 MATCH
  after it; the break test repeated on 23: SUBTRACT caught (4, 18, 20, 21: 19/23), ADD over 200 caught (18: 22/23).
- Areas no check visits now: 5:3, 5:5, 5:6, 6:1, 6:25, 7:22, 7:26, 8:27. For the castle's other parts, start from an
  original-loadable save already inside (c27a's checkpoints; the Player's) rather than a jump.
- Seen, not changed: a dwarf whose .SPC is missing loads in ours with its racial effect (0x7C) back (`from_bytes`
  adds the race's effects), where the original would have none. Only a hand-edited save gets there (every original
  save of a demihuman carries the .SPC), so it is noted, not matched.

## Chat 40: check 21 (3:11 the dueling room), DIFFCHECKS 21/21

The standing list (Q6, item 1). Areas no check visits now: 5:3, 5:4, 5:5, 5:6, 6:1, 6:25, 7:22, 7:26, 8:27 (6:25, 7:26 and 8:27 are wilderness: their events sit on the overland's coordinate tables, e.g. 6:25 0xADD6 / 0xADDE; 6:25's outpost approach writes 0x4AB4 253 -> 254 with no menu when 0x4A98 = 255).

- **Check 21, 3:11 (the Training Schools; the school shares New Phlan's map, its squares 5-9 by 0-2, with its own
  script):** the dueling room (event 14 at 7,2): "THE ROOM IS FILLED WITH DUELING PAIRS." (0x4A05 = 1), Enter, the
  arena master's figure walks up (three DELAYs and SPRITE_ADVANCEs), DUEL? NO (0x4A01 = 1), "DO YOU SEEK A PARTNER
  FOR YOUR ADVENTURING?" NO (0x4A08 = 1). On the way the notices at 6,2 (event 10, 0x4A00 + 1). No fight, no dice on
  the path (the seed set anyway, as 20). Start `mksave.py J G 3 11 5 2 E` (one real step before the notices). Keys,
  both games: Up (the jump), Up, Up, Enter, N, N; ours
  `load=G,wait,tpseed=11111111,Up,wait,Up,wait,Up,wait,Enter,wait,N,wait,N,wait,wait,F2`. **MATCH**, 0 differences.
  `~/gbr/checks/data/21` (lab `data/c35/chk21/`, made with `SEED=11111111 mkcheck35.sh 21 3-11 ...`). The original
  took the first Up only after a 2 s wait from the boot (the first take ended at 6,2: one Up lost, not a game
  difference); its keys now start `wait=2`. `diffcheck.sh` runs 21: **DIFFCHECKS 21/21, ~34 s**.
- **Deliberate-break test repeated** (the check list changed; a scratch copy in /tmp, removed): SUBTRACT off by one
  **caught** (checks 4, 18, 20 and now 21, `17/21`, exit 1); ADD off by one over 200 **caught** (check 18, `20/21`,
  exit 1).
- **Tried and set aside: 5:3 (Valjevo's outer castle), the loose stone** (event 5 at 0,2, entered from 1,2 W with
  SEARCH on: "UNDER A LOOSE STONE YOU FIND SOME TREASURE. DO YOU TAKE IT?" YES: 0x4A65 bit 8, a treasure find of
  200 gold, no monsters; event 5 found through the table at 0x9B99 (event -> index) and the ON_GOTO at 0x9B5D).
  Ours plays it from `mksave.py J G 5 3 1 2 W` (keys `load=G,wait,tpseed=11111111,Up,wait,S,wait,Up,wait,Y,wait,
  wait,Enter,wait,wait,E,wait,N,wait,wait,F2`), but **the original drops to DOS on the jump's first step** (the
  same as chat 35's jump into 1:24's map 31). A start needs the original's own save in 5:3 (walked in, or a jump to
  a square of 5:3's that loads, then ENCAMP SAVE there). Lab `data/c35/chk22/` (not installed).
- The same session's display fix (Rule changes, chat 40: a script's SPRITE_ADVANCE to distance 0 shows the
  encounter's picture; cleared after a fight) changed no check: 20/20 before check 21 was added.

## Chat 39: checks 19 and 20 (8:29 the nailed door and the woman; 3:0 the harbour master), DIFFCHECKS 20/20

The standing list (Q6, item 1): the next checks go to the areas none of the eighteen visits (3:0, 3:11, 5:3-5:6, 6:1,
6:25, 7:22, 7:26, 8:27, 8:29). One this chat:

- **Check 19, 8:29 (Kuto's Well's catacombs):** the nailed door south of 7,13 (event 21 facing S: "THE DOOR HAS BEEN
  NAILED SHUT. WILL YOU FORCE IT OPEN?", YES: 0x4A23 bit 16, the step goes on into 7,14) and the wide-eyed woman behind
  it (event 22: her warning, 0x4A23 bit 2). No dice, no fight. Start `mksave.py J G 8 29 7 11 S 4A23=8` (bit 8: the
  lizard patrol before the door, a set fight, already beaten). Keys, both games: Up (the jump), Up, Up (7,13), Up (the
  question), Y, Enter, Enter; ours `load=G,wait,Up,wait,Up,wait,Up,wait,Up,wait,Y,wait,Enter,wait,Enter,wait,wait,F2`.
  **MATCH**, 0 differences (0x4A23 = 26 in both, the party at 7,14 S, 10:59). Lab `data/c35/chk19/` (made with
  `mkcheck35.sh 19 8-29 ...`), installed and sealed as `~/gbr/checks/data/19`.
- **Check 20, 3:0 (New Phlan): the harbour master** (event 2 at 11,1, entered facing N): EAST (0x4AC4 = 1), WHO WILL
  PAY? the second member (End), BAKSHI's platinum 2 -> 1 (SUBTRACT on the member's record through LOAD_CHAR), 0x4A07
  and 0x4A01 = 1. No dice on the path. Start `mksave.py J G 3 0 12 4 N 4AC5=1 4AA7=254` (Rolf's tour done; Sokal Keep
  cleared, so the harbour offers all four boats and asks for the fare). Keys, both games: Up (the jump), Up, Up, Left,
  Up (11,2: "TO THE NORTH IS THE PASSENGER DOCK."), Right, Up (the harbour master), E, End, Enter, Enter; ours
  `load=G,wait,tpseed=11111111,Up,wait,Up,wait,Up,wait,Left,wait,Up,wait,Right,wait,Up,wait,E,wait,End,wait,Enter,wait,Enter,wait,wait,F2`.
  **MATCH**, 0 differences. `~/gbr/checks/data/20`. `diffcheck.sh` runs twenty: **DIFFCHECKS 20/20, ~33 s**.
- **Deliberate-break test repeated** (the check script's list changed; scratch copies in /tmp, removed): SUBTRACT off
  by one **caught** (checks 4, 18 and now 20, `17/20`, exit 1); ADD off by one over 200 **caught** (check 18, `19/20`,
  exit 1).
- **Found making check 20 (not in the check): the original's WHO WILL PAY? ignores Down** (the first take with Down
  had THRENDER GRONE pay in the original, BAKSHI in ours); End moves the choice in both. Ours also takes the arrows
  in WHO menus (`main.gd`, the "who" menu keys): an addition, on the board to design.
- **Lab-only, not a game difference: a jump save leaves the original's square byte (0xC04F) stale.** From the first
  start (`mksave ... 7 12 S`, the jump straight onto the square before the door) the original asked about the door on
  the first step from 7,12, at 10:56, then opened it into 7,13; ours (and the original after a real step, start
  7,11) asks only when stepping south from 7,13. The original's on-move script reads 0xC04F, which the jump (the
  patched on-move's NEW_ECL) doesn't refresh until a real step; ours refreshes it on loading the area. Start a
  jump save at least one real step before any on-move event (as 7,11 here).

## Chat 37: Main item 7 (an init that stops for the player), no new check

- **Fixed in `main.gd`:** after a step or NEW_ECL into an area, the original (GAME.OVR 0x3EFA) runs the init, the
  on-move script and the square's event in turn, however long the init runs. Ours did so only for an init that ran
  through at once; one that stopped for the player (Rolf's tour, 3:0's init when 0x4AC5 is 0) ended with nothing
  after it. Now `_after_vm` runs the arrival (`_arrival_event`) when such an init ends. Rolf's tour from
  `mksave.py J G 3 0 15 1 W 4AC5=0`, Up, Enter x9: ours ends at 0,4 W 10:56 with the gateway text (0xAAD8) and the
  AREA menu, as chat 36's DOSBox screens (lab `data/c36/rolf_orig_dumps.txt`). 4:10's init doesn't stop (it places
  the party at 0,4 E and exits), so it already took the immediate path.
- **No differential check for it:** with this save the gateway event writes nothing (Cadorna's treasure isn't
  carried), so the end states match with and without the fix; statediff compares memory and the party, not the
  text. A check would need an arrival whose square's event changes state after a stopping init; none found yet.
- DIFFCHECKS 18/18 on every push of this chat (29-34 s).

## Chat 36: check 18 (2:9 the wagon: an ADD past 200), DIFFCHECKS 18/18; the break test's gap closed

The Lead's item: a check whose path adds past 200 (chat 35's break test: ADD off by one over 200 was not caught).

- **4:10's ADD 5 to 249 can't be reached in play.** The shadowy form's fight (event 15 at 0,15) needs 0x4A05 (the
  skeletons still to come, set at the area's init as PARTY_STRENGTH / 2 - 0x4A39) or 0x4A08 (0x4A39 = PARTY_STRENGTH /
  2 exactly). PARTY_STRENGTH is at most 255 (ours caps it there), so 0x4A39 stays at most 127 and the event's
  `ADD 5` gives at most 132; the cap at 249 never acts. A fight check there would not add past 200.
- **2:9's payment routine does, with no fight.** The wagon (event 9 at 4,14, before 14:00, 0x4A77 bit 64 clear):
  PARLAY, YES, 250 gold = 50 platinum. The routine (`GOSUB 0x9956`) pays platinum first; with none in the party
  it converts what is left to gold by repeated ADD (`0x9A82`: 50 + 50 + 50 + 50 + 50, the last sum 250), and pays
  that from the members' gold. So an ADD over 200 that is off changes what is paid. The coin sums at `0x9978` ff.
  (gold + the smaller coins) also pass 200 when a member holds 300 gold, but they only feed a comparison.
- **Check 18:** start `mksave.py J G 2 9 4 15 N 4A77=0 4A64=0 4A78=0 4AB9=0 pp1=0 ... pp6=0 gp1=300` (the lab's
  mksave takes `gp<n>=` since this chat); both games: Up (the jump), Up, Enter, P (PARLAY: the seller's offer), Y,
  Enter x3. Ours `load=G,wait,Up,wait,Up,wait,Enter,wait,P,wait,wait,Y,wait,wait,Enter,wait,Enter,wait,Enter,wait,wait,F2`.
  No dice on the path (2:9's patrol roll is for rows 0-6). **MATCH**, 0 differences: THRENDER GRONE's gold 300 -> 50
  in both, 0x4A77 = 64. Lab `data/c35/chk2-9w/` (made with `mkcheck35.sh 2-9w 2-9 ...`); installed and sealed as
  `~/gbr/checks/data/18`; `diffcheck.sh` runs eighteen: **DIFFCHECKS 18/18, ~28 s**.
- **Deliberate-break test repeated** (scratch worktree in /tmp, removed, never pushed): ADD off by one when the sum
  is over 200: **caught**, check 18 DIFFERS (THRENDER GRONE coins 3: 50 vs 49: ours paid 251), `DIFFCHECKS 17/18`,
  exit 1. SUBTRACT off by one: **caught**, checks 4 and 18 (`16/18`).
- Not a fight check with the original's dice as the Lead's note had it: that note followed chat 35's two candidates,
  both after fights; the payment path reaches the case without one, so the check needs no seed.
- `diffcheck.sh` fix: a result with exactly one difference ("1 difference") was shown as "no comparison"; it now
  shows the count and the difference.

## Chat 35: checks 11-17 (the next seven: 1:24, 4:10, 7:17, 8:13, 6:28, 2:15, 2:20), DIFFCHECKS 17/17

Approved by Jeremy (Q6). One event per area, each with no fight and a fixed answer, story flags first (found with
`writers.py`, now `ECL_PY=` for the lab, and a readers grep over every block's listing). Made with the lab's
`mkcheck35.sh <n> <area> <original's keys> <ours' keys>` (`SEED=<hex>` sets the original's dice after boot; ours'
key list then has `tpseed=` after `load=G`). Installed as `~/gbr/checks/data/11`-`17`, sealed (`seal.sh`), and
`diffcheck.sh` runs all seventeen: **DIFFCHECKS 17/17 in about 30 s** (4 at once), on 56a7d30 and on this push.

| # | area | event | flag (readers) | start save | keys (ours) | result |
|---|---|---|---|---|---|---|
| 11 | 1:24 | the goblin slaves, LET THEM GO (map 31, 14,8) | 0x4A2E bit 32 (1:24) | ours at 13,8 E (mksave J G 1 24 13 8 E 49C5=31 49F2=24, then ENCAMP SAVE) | `load=G,wait,tpseed=11111111,Up,wait,L,wait,wait,F2` | **MATCH** |
| 12 | 4:10 | the black marble coffin: read the scroll, SANCTIFY (12,4) | 0x4A43 = 251 (4:10's vampire) | ours at 12,5 N after the arrival scene | `load=G,wait,Up,wait,Enter,wait,Y,wait,Enter,wait,Y,wait,S,wait,F2` | **MATCH** |
| 13 | 7:17 | the nomads: PARLAY, the feast refused, LEAVE (7,14) | **0x4AD2 = 1 (7:26)**; out to 7:26 13,0 | ours at 6,14 E | `load=G,wait,tpseed=11111111,Up,wait,wait,Enter,wait,P,wait,wait,Enter,wait,N,wait,Y,wait,wait,F2` | **MATCH** |
| 14 | 8:13 | the kobold king falls into his pit (10,1) | **0x4AB6 = 254 (3:8, 8:27)**, 0x4A8D = 6 | mksave J G 8 13 10 2 N 4A8D=5 (jump save) | `load=G,wait,Up,wait,Up,wait,F2` | **MATCH** |
| 15 | 6:28 | the outpost's wall, CLIMB OVER WALL (14,3) | **0x4AB4 = 253 (3:8, 6:25)**; out to 6:25 | the original's own save at 14,4 N (jump with 49F2=28, then ENCAMP SAVE G in DOSBox) | `load=G,wait,tpseed=11111111,Up,wait,C,wait,wait,F2` | **MATCH** |
| 16 | 2:15 | the mad fighter, IGNORE (11,12) | **0x4A31 bit 1 (3:8)** | ours at 10,12 E | `load=G,wait,tpseed=11111111,Up,wait,I,wait,wait,F2` | **MATCH** |
| 17 | 2:20 | the old woman: PAY, the fortune, LEAVE (3,5) | 0x4A0B = 251, the party put at 3,4 N | mksave J G 2 20 3 4 S (jump save) | `load=G,wait,Up,wait,Up,wait,P,wait,Enter,wait,Enter,wait,L,wait,F2` | **MATCH** |

The original's keys are in each check's `orig.log` in the lab (`data/c35/chk<area>/`).

- **Why the original's seed in 15 (and 11, 13, 16):** the first 6:28 end save from DOSBox had a wandering giant-snake
  encounter at 14,3 instead of the wall (the original's dice, not the script's); with the seed set (seed.py set
  11111111) and `tpseed=11111111` in ours both games take the same path. Checks 11-17 hold only ours' side in the
  gate (as 1-10), so the stored end save fixes the original's run once.
- **Lab-only, not a game difference:** a jump save (mksave) with 49F2 (the current block) set loads in the original
  with that value kept (so an area's init that tests 49F2 skips its arrival scene); ours sets 49F2 from the area
  it loads into, so it plays the arrival scene. Real saves always hold the current block there, so start saves for
  6:28 were made in the original instead. A jump save into 1:24's map 31 (49C5=31) crashed the original to DOS;
  ours' start save there loads in both.
- **Deliberate-break test repeated** (Lead, 2026-11-16, on the seventeen): SUBTRACT off by one in `ecl_vm.gd`:
  **caught**, check 4 DIFFERS (THRENDER GRONE coins 4: 0 vs 65535), `DIFFCHECKS 16/17`, exit 1. ADD off by one only
  when the sum is over 200: **still not caught (17/17)**: none of the seventeen paths adds past 200 (the candidates,
  4:10's `WRITE_MEM 249` then `ADD 5` and 2:20's kill count to 25, both follow fights). Scratch worktree in /tmp,
  removed, never pushed.

## Chat 34: c33b's 5:4 and 4:10 shortcuts: three bot causes, then the dice; the acceptance run's fourth try

c33b's shortcut wins at 4:10 9,1 (the spectres) and 5:4 9,1 (four fire giants) were not the game: the original wins
them without a death about half the time (Player 7, Player 8), and so does ours from the same squares on QUICK.
Three causes in the bot, all in main's files:
- **The restore shortcut took the racial abilities away.** `DevShortcuts.restore` cleared every effect, and the racial
  ones (`SpecialAffects.RACIAL`: the dwarf's 0x5A/0x61/0x1A/0x2F, the elf's 0x6B...) come back only on a load. The
  restore runs right after the reload, so every try after a loss was fought without them: DORN without 0x2F (the
  dwarf's defence against FIRE GIANT and HILL GIANT) at 5:4, ELWEN without the elf's sleep and charm resistance. The
  log showed it as the same "ELWEN (1 effects); LIRA (1 effects); DORN (4 effects)" at every restore. Now the racial
  standing effects stay; only spell effects and conditions go.
- **Back onto the fight after training.** After an event, explore went to New Phlan to train and then toured back
  to the square it had left, which is the event's own square: at 4:10 that was 9,1, and the spectres fought again.
  In c33b's second try at 4:10, the first 9,1 fight was won with no death, and BRAM and LIRA died in that second
  fight. `_tour_back` (also used by the inn trip) now stops if that square holds an event, and explore goes on from
  wherever the party came in.
- **A death was noticed late.** The training trip and `_heal_if_low` ran with a member already dead (c33b at 5:4:
  DIRTEN killed at 9,1, then the trip to train, the patrols, a wipe at 5:6), so the reload blamed the last fight, not
  the one that killed. Both now wait for the main loop's reload.

Measured from c33b's own checkpoints (`zhentil`, `valjevo3`; resume plans that stop after the area, random seeds):
**4:10 9,1** shortcut in 3 of 3 runs on the old code, 1 of 5 with the fixes. **5:4 9,1**: 48 bot fights over 20
runs, 41 won, **23 without a death (48%)**, the same as Player 8's QUICK (4 of 8) and the original (1 of 2). FLEE,
COMBAT and PARLAY at the giants' menu make no difference (5 runs each). So 5:4 is the dice: with the shortcut after
two losses, about one run in four will take it there. Not a fight rule.

**The retry budget.** A full run stops after 8 reloads since the plan's last `checkpoint` line. c34a (fresh, the first
fourth try) was drained by random wights on the road from 4:2 at day 63 (ARN and BRAM back to level 3) and ran
out of tries in the kobold caves (8:13), several events apart. Explore's own checkpoint now resets the count, once
per event (a reset at every checkpoint looped: an event done again after a reload set the count back to 1 each time,
and the ladder never got past "restore"; c34b and c34c were stopped for it).

## Chat 33: Tyranthraxus was a shared record (the bot's branch explorer), the acceptance run's third try

- **Tyranthraxus (c32a, c33a: every bot fight lost): a bug in ours, now fixed.** `PartyMember.clone()` passed the
  record's bytes to `from_bytes`, which keeps them (`m.raw = d`), and a Packed array assigned in Godot 4 is the same
  array (checked: a write through the copy shows in the original). The bot's branch explorer (`ShadowExplorer`) forks
  the script VM with cloned members and tries every choice of each menu three deep; at the finale's vote its tries
  of JOIN TYRANTHRAXUS (5:7 0xA771, `WRITE_MEM 129, [6C0C]`) set record byte 0x10E (the side) in the **real**
  ARN, BRAM and CEDRIC, so in every bot fight they fought for Tyranthraxus (logs: "ARN ATTACKS ELWEN", the party
  "fallen" while ARN and CEDRIC stood). Found by logging every side write: at ARN's vote, seven writes from 0xE71
  (0xA771 - 0x9900), the explorer's tree. Fix: `clone()` duplicates the record. Only the vote wrote a side that
  matters (1:18, 3:0, 7:17 write 128 for monsters); the arena's ROLF (`copy.raw[0x84] = 0xB2`) also wrote the
  duelist's morale byte (now its own). Since Combat Chat 6 made 0x10E the side. DIFFCHECKS 10/10 with the fix.
  From c33a's `valjevo6` on the fixed code the party fights together; Tyranthraxus still beats this party in most
  tries (its breath does 80, the party has 30-70 HP, levels 5-7; 1 win in 5 tries, `data/c33/e1-e4.log`, and 0 of
  ~12 in `f1-f4`), as the original beat c32a's party in 2 of 3 (Player 7).
- **The bot's spell planner is not the cause:** with the party's own casting off (`party_casts = false`, plain
  QUICK as Player 7's runs) the party lost 6 of 6 tries from c33a's `valjevo6`, with it 4 of 5 (both before the
  fix, `data/c33/tA*`, `tB*`).
- **The finale won with a member dead ends the run** (bot only): Methods 4's reload on a death is for fights the run
  goes on from; after Tyranthraxus falls (0x4ABA = 254, written at 5:7 0xA815) nothing depends on that member. The
  plan's new `won 4ABA 254` line names the flag (data, not engine); a death once it's set is logged ("the run's end,
  no reload"). c33b: BRAM died in the winning fight.
- **c33a's teleport 6:28 -> 3:0 (bot):** a thri-kreen fight on the last walk into Zhentil Outpost, after the band's
  heal, left ARN hurt; inside, the rest rule sent the party to the inn and the quarters have no way out. The plan
  now says `rest 6:28 none` (no rest there, the cleric's memorized cures only); 4 of 4 resumes from c33a's
  `buccaneers` reached `zhentil` with no teleport.
- **The drained party (c33a):** 4:10's wights and spectres drained BRAM 2, ARN 1, DORN 2 levels; with no temple
  Restoration in Pool and no scrolls, the party went into 2:9 at levels 4-5 and into 5:7 a level under the plan's
  7 (`ISSUE ... is behind`). 9 of c33a's 24 member deaths came after fights the party won (4:10's spectres drain a
  member to "DEAD FOREVER"). Methods 4 (no resurrection) and "level drain earned back in play" are design's.
- **Acceptance run, third try, c33b** (fresh from creation, seed 2c2220da, on the fixed code; refcheck on the same
  code below): plan line `stop` reached, **Tyranthraxus beaten in play** (the first time in a full run), **11 shortcut
  wins in 7 fights**: 2:20 0,14 [8 x2, 31 x4] (day 44), 4:2 3,11 [28 x1, 7 x3, 6 x12] (day 50), 8:13 4,3 the throne room's waves x5 (one a stalemate, round 53), 4:10 9,1 [17 x2] (spectres: BRAM drained
  to "DEAD FOREVER" in a won fight, then ARN), 2:9 7,6 the two magic-users, 5:4 9,1 [56 x4], 5:7 3,8 the guards [85 x12]. No teleport.
  Of these, the original loses too from c32a's saves: the throne room (Player 2-3), 2:9 7,6 and the guards (Player 7,
  both seeds). Still to the Player: 2:20 0,14, 4:2 3,11, 5:4 9,1 and 4:10 9,1 from c33b's checkpoints.

## Chat 32: c31a's stop and shortcuts explained (the bot), the acceptance run's second try

- **5:4's chain of patrols (c31a's stop; c29b had the same chain and was luckier): the bot, not our rules.** Every
  Valjevo area (5:3-5:6 on rest, e.g. 5:4 0x9B32) gives a rest interruption check **every 5-minute step at 17%**
  while the alarm cell **0x4A64** is set (else none). The alarm is set by the scribes' officers at 5:4 14,12
  (0xABCB, at their menu, so on the first visit), a fled fight (0x9B83), and others; **only a step** clears it
  (0x995D: once the clock passes the alarm's hour and minute, 0x4A64/0x4A63; resting never clears it). The
  interruption is a giant patrol (0x9BD1: [75 x1, 55 x5]). The bot healed by camping in 5:4 after every fight,
  so patrol followed patrol until a wipe. The original runs the same script with the same dice (Player 5: ours
  interrupts at the original's minute), so a player camping there would meet the same. Fix (bot only): the plan's
  new `rest <area> inn-while 4A64 1` for 5:3-5:6 (the inn while the alarm is up, else camp), and memorized cures
  are cast before an inn trip. From c31a's `valjevo3` checkpoint (`data/c32/v1.log`): **5:4 with no shortcut**
  (two member deaths reloaded), 5:5, 5:6 through; 5:7's guards [85 x12] and Tyranthraxus [66 x1] still by
  shortcut, as in c29b (the gate's "Tyranthraxus alone" item, the Player's rerun).
- **The teleport 3:0 -> 2:9 and "summoned to City Hall but not inside": the bot, not a commit.** The training trip
  started inside 2:9's `explore 3 4 5 6 7 8 9 12 13`, and `main.avoid_events` (explore's events walked round, global
  since the pyramid, eff2a26) blocked those event numbers **in every area**: New Phlan's dock at 3:0 15,1 (where the
  boat lands) is closed in by squares with events 2, 3 and 6, so "no route from (15, 1)", no clerk, no inn, and the
  trip back teleported. c29b never trained during such an explore. Reproduced from c31a's `stojanow` checkpoint
  (`data/c32/t3.log`; also 2:9 -> 1:18 bounced through 5:6 and teleported), fixed in `t5.log`: avoided events hold
  only in their own area (`main.avoid_area`), and on a trip (`_travel`) the walk goes through them when there's no
  way round.
- **6:1 7,0's stalemate (round 54): the dice on this party, not systematic.** From c31a's `heir` checkpoint (the
  same party, just before the gate fight), 7 runs on other dice all win the fight [100 x4, 99 x30] in 3-18 rounds
  (`data/c32/b2-b8.log`). c31a's stalemate left two buccaneers, one fleeing every round without getting away, one
  guarding, while the QUICK party guarded for 50 rounds. Whether the original's QUICK party also guards there is
  Combat's question (board request); the bot's stalemate now prints every standing figure's square.
- **2:15 5,4 [26 x1] and 8:13 4,3** (c31a): earlier in the run, not looked at in this chat; see the second try.

## Chat 31: check 4's flake, the finale's vote, the poison cure

- **Check 4 failed about 1 run in 5** (THRENDER GRONE coins 4: original 0, ours 2): not load or timing. 2:9 7,11 rolls
  between the bugbear's toll (the original's end save) and "THEY ARE IMPOSTERS!" (then SURRENDER: 4,14, nothing paid).
  Ours' script dice came from the clock: `--seed=` seeded only Godot's global generator. Now `--seed=<n>` seeds every
  generator (the script's dice, the screens', the doors, the global one, as the bot's `_seed_all`), and
  `~/gbr/checks/diffcheck.sh` runs ours with `--seed=1`. Seed 7 gives the impostors three times in three, seed 1 the
  toll three in three (lab `data/c31/one4.sh`); **10 full diffcheck runs, two at a time (8 Godot jobs): 10/10 each**
  (`data/c31/ten.log`). Checks 3, 5 and 10 switch to the original's dice (`tpseed=`) in their key lists as before. For a
  check whose path hangs on a script draw, seed 1 is simply one that takes the original's branch (not the original's
  own dice); a future check with such a draw either matches on seed 1 or gets `tpseed=` with the original's seed.
- **The finale's vote** (Player 5): 5:7's script asks only members whose control byte (0x6BB8) is under 128 (0xA72D);
  in the record it is byte **0xB8** (DIRTEN 150 = 128 + morale 44 / 2; player characters 0; in a monster record the
  same byte is the experience value). Ours didn't read it from an original's save, so DIRTEN voted. From c27a's save
  ours now asks ARN..DORN only (lab `data/c31/vote.sh`, before: DIRTEN seventh).
- **Poison (Jeremy, (b))**: checked in DOSBox (slot G's party, THRENDER dead with effect 0x37, New Phlan's temple
  at 3:0 2,12): Slow Poison from BROTHER SEAN in camp: "IS AFFECTED", "GETS BACK UP", HP 1, OKAY, **CON 16**; the
  temple's NEUTRALIZE POISON (1000 gold): "IS CURED.", **CON 16**, and the original's own save after it has CON 16,
  status 0, HP 1 and no 0x37 or 0x16 (lab `data/c31/slotJ_cured`). Neither costs constitution. The bot keeps one
  Slow Poison memorized (the first free level-2 cleric slot), casts it on a member dead of poison before it counts a
  death, and buys NEUTRALIZE POISON at a temple.
- **The acceptance run, first try c31a** (from creation, on Combat Chat 7's three fights + chat 31; refcheck held at
  87% / 91%): **stopped at plan line 557 of 626** in 5:4, the bot's 8 retries spent on the 14,9 giant patrol (won by
  shortcut four times; each time more patrols came until a wipe). Shortcut wins before it: 2:15 5,4, 8:13 4,3, 6:1 7,0
  (stalemate, round 54), 2:9 7,6; a teleport 3:0 -> 2:9 (travel found no way). Not yet explained (board, Main item 4).
  Five Slow Poisons replaced five reloads.
- In the original's lists (temple cures, spell targets) **End moves the cursor down and Home up**; Up and Down don't
  (lab note for `pl.py`).

## Chat 30: check 5 was the driver's, 10 of 10; c29b's three new shortcuts

- **Check 5 never regressed in the code.** Chat 26's matched commit cc5a14d fails the same way (8 differences) under chat
  29's `run1.sh`, while every commit up to origin/main (b242219) gives **0 differences** with chat 26's key list. The
  driver took its keys from chat 25's logs (`data/c25/checks/<n>_<area>.log`), which have 2 `wait`s after the
  treasure's `e` at 5:7 3,8; since chat 26's P59 fix (DELAY waits game speed x 225 ms, twice what it was) the closing
  scene needs ~150, so ours got F2 before the scene ran. Chat 26 ran check 5 with longer waits (its
  `data/c26/checks/5.log`). Lab driver now `data/c30/run1.sh <n> <area> <abs dir>` (keys from chat 26's ten logs; it
  also clears slot F before copying the original's save in, as chat 26's did); `data/c29/run1.sh` calls it.
  **All ten checks: 0 differences on b242219** (lab `data/c30/checks_main.out`, check 5 `data/c30/ck_main`).
- **The checks join the push gate** (Jeremy, Methods 5): `~/gbr/checks/diffcheck.sh <repo or worktree>` runs all ten
  from its own data (`~/gbr/checks/data`, copied from this lab: start saves, ours' start cfgs, the original's end
  saves, chat 26's key lists), each in its own temporary game copy and Godot user folder, so lanes can run it at the
  same time; per check MATCH or the first difference, `DIFFCHECKS n/10`, exit 0 only on 10/10. **Wall time: 36 s for
  all ten** (3 at once, with refcheck's two bots running beside it). Checked failing: check 5 with chat 25's keys gives
  `DIFFERS (8 differences)`, exit 1. CLAUDE.md's "Before every push" runs it for any push touching `scripts/` or
  `content/`.
  Safeguards (design office): `~/gbr/checks/known_failures.txt` (a check failing for a known reason, with its lane and
  board entry; exit 0 only when every failure is listed; empty since chat 30, and empty before the acceptance run) and a
  `manifest` per check (sha256 of keys, start cfg, start save, the original's end save; a mismatch is `INVALID`;
  `seal.sh <n>` after a deliberate change). Checked: a stale key list gives INVALID (exit 1); a listed failure exit 0.
- **c29b's three new shortcut wins** (against c28a), from `data/logs29/full_c29b.log.gz`:
  - **8:13 14,8, the wyvern** (event 17, 1 wyvern): won all three times, but each time a sting's failed save killed a
    member (CEDRIC and DORN; then LIRA; then the third try), and in a full run a death is a reload. The poison rule
    (effect 0x40, save or die) is Combat's, `checked` in `docs/coverage.md`. **The game's difficulty under the run's
    death rule.** A poisoned member is the original's poison, not death proper: Slow Poison stands them up at 1 HP and a
    temple's NEUTRALIZE POISON cures them, which the bot never tries (question to design on the board: whether a full
    run may cure poison before counting a death). Same cause as c28a's 4:21 scorpions.
  - **4:10 9,1, the brass doors' two spectres** (event 23, [17 x2]): won both times, but BRAM drained 2 levels a hit
    until DEAD FOREVER (the original's rule: a drain below level 2 kills, GAME.OVR 0x10F15) and CEDRIC killed. The fight
    is Combat's `orig_A_spectre`, matched roll for roll. **The game's difficulty**, with a party weaker than c28a's at
    that point (c29b ends ARN 7 / BRAM 7 / LIRA 6/6 / DORN 6/7, c28a ARN 8 / BRAM 8 / LIRA 7/6 / DORN 7/8).
  - **5:4 9,1, four fire giants** ([56 x4]): **the bot's.** It beat the party only once (won, with ELWEN killed), but the
    bot's retry counter was per checkpoint, not per fight: 14,9's patrol had used tries 2 and 3, so 9,1's first loss
    (try 4) took a shortcut win and logged "this fight beat the party twice". Fixed in `bot.gd` (`_losses`: a fight
    is won by shortcut only after it has beaten the party twice itself; a first loss restores and retries). The
    acceptance run will show whether the giants' room is hard (melee only; Combat's melee rules are in regress.sh).
- **For the Player:** none of the three needs the original: the wyvern's and the spectres' rules are checked, and the
  giants' room was not actually lost twice. If the acceptance run loses the giants' room twice, that one is for the
  Player.

## Chat 29: loading 5:4/5:7, P63, NPCs' side, full runs c29a/c29b (stopped by the Lead)

- **The original's LOAD** (GAME.OVR 0x1FBB3): with the view byte 0x49FA below 2 it loads GEO<data set> block
  **[0x49C5]** (the map last loaded; not 0x49F2), then the wall sets from 0x4AFA-0x4AFF. Ours now loads that map before
  the init. The Player's fixtures (`c27a_5-7_finale`, `c27a_5-4_alarm`, `c27a_5-4_giant`, slot I, lab `data/c29/fx`):
  GEO5 block 7 / 4 after load; 5:7 3,6's stairs ask; 5:4 13,12 E, Up: "YOU ENTER A BRIGHTLY LIT BUILDING ..." at 13:27, the
  same as the original from the same save (DOSBox).
- **Checks on chat 29's load change:** 1, 2, 3, 4, 10: 0 differences. **Check 5: 8 differences** (ours ends in 5:7 3,8:
  the guards surrender at once, Tyranthraxus's fight ends at CONTINUE BATTLE and the closing scene never comes). **The
  same on origin/main, on 6eff49e (chat 28's end, before Combat Chat 6) and on 464f521 (before chat 28's random
  treasure)**: not chat 29's, and older than chat 28's treasure. Next: bisect further back (chat 26's cc5a14d matched),
  then hand the fight to Combat if it is a fight rule. Checks 6-9 not re-run (stopped). Driver:
  `data/c29/run1.sh <n> <area> <abs dir>` (an absolute folder: a relative `--save` replays no keys and idles 25 minutes).
- **P63** (the inn at New Phlan 6,12, `PICTURE 24 ... PROGRAM 9`): after paying and EXIT from camp the original shows the 3D
  view (the party at 6,13 N); ours kept the innkeeper. Leaving camp now clears the event picture (lab: before/after
  screens `data/c29/ours_inn3*.png`, the original's `data/c29/inn3.png`). Seen on the way, not fixed: **indoor squares
  draw a pink ceiling in the original** (6,13, map flag 137; both games hold sky 11/10), ours always the sky colour.
- **ADD_NPC** (GAME.OVR 0x38C4) sets record 0x10E = 0 (1 only for monster 0x18). Full run **c29a** (before the fix):
  DIRTEN fought the party from his first fight (2:15's lizardmen, BRAM ATTACKS DIRTEN in round 1) and the run ended wiped at
  1:18 (plan line 244, 8 retries). **c29b** (with the fix, training as the original): **reached the plan's end** (line
  626, day ~558, 0 teleports), 10 fights won by shortcut (c28a 7): 4:21 2,11; 8:13 14,8; 8:13 4,3 x2 (one a stalemate);
  4:10 9,1; 2:9 7,6; 5:4 14,9; 5:4 9,1; 5:7 3,8 x2. **Not yet explained one by one** (new against c28a: 8:13 14,8, 4:10 9,1,
  5:4 9,1); levels at the end ARN 7, BRAM 7, CEDRIC 6, ELWEN 5/6/6, LIRA 6/6, DORN 6/7, DIRTEN 6. Logs: lab `data/logs29/`.

## Chat 28: fresh full run c28a (from creation, chat 28's code: random treasure, mop-ups)

Reached the end, day 498, **0 teleports**, 0 level grants, 16 party restores on first retries. Fights won by shortcut
(each beat the party twice): Sokal Keep 4:21 2,11's huge scorpions (day 27, levels 1-3: poison kills, and a death is a
reload; c27a had left that room for later), the kobold king's hall once (c27a x4), 2:9 7,6's ettins, 5:4 14,9's hill
giant and fighters once (c27a x2), and in 5:7 the guards (twice) and Tyranthraxus. The Player plays 2:9, 5:4 and
Tyranthraxus in the original (its item 3); the guards and the king's hall lost in the original too (Player 2). The
mop-ups: 2:20 events 13 and 15 and 7:17 event 1 won later; 2:20 20 and 4:2 18 still judged unwinnable; Sokal Keep has
no travel route back. End levels: ARN 8, BRAM 8, CEDRIC 6, ELWEN 6/5/6, LIRA 7/6, DORN 7/8 (c27a: DORN 6/7, ELWEN
6/6/5). Log: `data/logs28/full_c28a.log.gz`, checkpoints in the lab archive (`data/c28/cp_c28a`).

## Chat 28: more honest experience before the finale (Jeremy, Q1: both)

- **Where c27a's experience stood**: the bot trains as soon as anyone qualifies (`_can_train` after every event), so
  the lag (ARN 6 on day 306, 7 on day 483, 8 only after the finale) is experience not earned, not training missed.
  Commission rewards do count: the original gives a treasure's worth as experience (gold value, 250 a gem, 2200 a
  piece of jewellery, 400 a plus; `Spoils`), and City Hall pays through TREASURE (no GIVE_EXP in any Pool script);
  the random treasure (above) now adds its items' pluses too.
- **Experience left on the table**: set fights `explore` judged unwinnable and never came back to (c27a: Sokal Keep
  4:21 [9, 12, 8], the Textile House 4:2 [18], the nomads 7:17 [1], the graveyard 4:10 [28, 5]). Built: the plan's
  **`mopup`** (after the graveyard and after Stojanow Gate): back to each such area once the party has gained half a
  level a member since, training first, taking on those events it now judges winnable. Test (c27a's `graveyard`
  checkpoint with those lists): 7:17's event won; 4:2's 18 and 4:10's 28/5 still judged unwinnable; Sokal Keep has no
  travel route back (reached by the plan's own menu steps), so it stays logged.
- **The hard fights in the original**: given to the Player (its item 3) with c27a's checkpoints named on the board.
- **Tried and dropped**: weighing poisoners in the bot's odds (c28a's Sokal Keep scorpions killed members at levels 1-3):
  the insect room is reached as event 5 too, where the bot sees no monsters ahead, so the rule didn't stop it.

## Chat 28: random treasure at TREASURE (combat's request)

- **The original rolls an event's random treasure at the TREASURE, before the fight.** TREASURE's handler (GAME.OVR
  0x26F5) reads the coins and the item list; a list of 128 or more makes (list - 128) items at once (0x2886..0x2AA9),
  each put at the front of the treasure list DS:0x6810 (so the last made shows first). Per item a d100 (0x28B4) picks
  the kind: 1-60 a weapon or armour (a second d100, 0x28D3, gives the type; 60-90 a d10 at 0x2910), 61-85 a
  magic-user's scroll (type 61), 86-92 a cleric's scroll (62), 93-98 a d16 among wands, rings and the like, 99-100
  type 69. The item is then built from its type (0x25C99): a d20 plus (0x25C5B: 1-14 +1, 15-19 +2, 20 +3), name words,
  weight and price by type; scrolls get d3 spells, each a d3 for its level and a die for the spell (0x26224...); the
  other kinds take an entry of START.EXE's table DS:0x970 (eight words: three name words, weight, price, three special
  bytes). The second d100's 48 and 49 set no type (the variable keeps the last item's). Built:
  `scripts/game/treasure_maker.gd`, called at ECL TREASURE (`ecl_vm.gd`); the treasure screen shows those items.
- **The monsters' records load at LOAD_MON, not at the fight.** LOAD_MON's handler (0x1196) loads the record at once
  (0x78E4 -> 0x1EEAA: the five icon-colour d6s); ours loaded them when the fight began, which put the colours after
  the treasure's dice. Lab dice now draw them at LOAD_MON (`PartyMember.draw_colours`), the fight takes them.
- **Lab, 2:20 0,14's ogres and trolls** (`TREASURE 0,0,0,30,50,0,1,131`; Combat's start `combat5/saves/troll`, seed
  11111111 after the step into the building): the original's 16 treasure draws and ours' are the same, and the three
  items are **byte for byte the original's** (bytes 0x2E-0x3E of each record read from DS:0x6810 in DOSBox, held
  after the treasure): BASTARD SWORD +1, TWO-HANDED SWORD +1, a CLERICAL SCROLL with spells 38, 42, 6 (2100 gold). The fight then
  matches to **draw 701 of 2561** (was 11; MAGIC on): at 702 the original aims Bakshi's spell (d6 target pick,
  0x160DB) where ours picks a spell again (Combat's). Spectre (`orig_A_spectre`, MAGIC): 3195 of 3195 draws on this code.
- Where it plays: lists 129-131 at 2:20 (0xA390, 0xB0FB), 6:25 (0xAAA4), 7:23 (0xA3CF), 8:13 (0xAD3A), 8:27 (0xA39E,
  0xA5EC); 1:24, 3:8 and 8:16 take the list from a variable.
- Lab note: a save's SAVGAM names its character files (CHRDATA1...), so a fixture copied to another slot letter
  needs those names patched (`tools/lab/slot.sh`), or it loads slot A's party.

## Chat 27: Valhingen's "dead forever" and the full run's teleports

- **Record byte 0x73, the highest level.** A level drain (0x10D7D) kills "forever" when 0x73 is under 2 (0x10F15).
  The original raises 0x73 only in its level recount (0x2AA87: to the highest class level, never down), which runs
  **after training** (0x1C8D9, after "CONGRATULATIONS...") and **as a character joins the party** (0x1F55A: loading a
  save, ADD CHARACTER); creation sets 1 (0x1A521). Ours never raised it, so every drained character of any level died
  forever (c26a's 8 reloads at 4:10). Lab: `mksave.py J G 3 0 4 13 N`, CHRDATG1 patched to fighter 3 with 0x73 = 1;
  the original loaded it and saved it to E with **0x73 = 3** (lab `data/c27/o_73_load_*.SAV`). Built:
  `PartyMember.raise_highest()`, called from `apply_class_tables` (training, the drain's recount) and as a party is
  loaded (`load_files`, the quick save). Also from 0x1C89C: **a level trained while drained pays back the drain's
  record** (0x75 less 0x75 / 0x74, 0x74 - 1), so a later Restoration doesn't give that level twice.
  Run c27v (c26a's `zhentil` checkpoint, this code): the spectres now drain levels ("DRAINED 2 LEVELS", no "DEAD
  FOREVER"), the graveyard is checkpointed, and the party reaches the plan's end.
- **c26a's three teleports** (`data/logs26/data_full_c26a.log.gz`):
  1. *8:29 -> 3:0, day 26*: the training trip began at the bottom of Kuto's Well (8:29's well map, 0x4ADB = 2, after
     CLIMB DOWN YES), whose only way out is the rungs' menu (0xA1DA "CLIMB UP THE RUNGS?" YES, then LOAD_AREA_MAP); the
     area graph has no walking exit from it. Rare (a trip starting there); not fixed, logged with its cause.
  2. *7:26 -> 7:17, day 60*: on the nomad camp's square (12,11) the band's **random site** came first (7:26 0xA10E ->
     0xA44C: "A SMALL WOODED GROVE" or "SOME RUINED HUTS", a sub-map, 0x49E6 = 1), and the gate's answer ENTER took
     the party into it. Bot fixed: a gate's answer is never given at those two sites (travel leaves them).
  3. *7:26 -> 3:0, day 68*: a knock-on of 2: the teleport left 0x49E6 = 1, so the next arrival in 7:26 from the
     nomads ran the grove's edge ("ABOUT TO LEAVE THIS AREA", 0xAA9A) and RETURN put the party in the grove's map.
     Bot fixed: a teleport out clears 0x49E6 and 0x4A9E as the site's own LEAVE does (0xAAE7).

## Chat 27: fresh full run c27a (from creation, no level grants)

Code: chat 27's (0x73, Restoration scrolls in the bot, no level grants in a full run). From creation to the plan's
end (plan line 612, after Tyranthraxus), game day 497, in about 40 minutes of wall time. Lab log
`data/logs27/full_c27a.log.gz`. Counters: won 17, lost 11, wipes 4, deaths 10 (each a reload), **restorations 12**
(the drained given levels back by the clerical scrolls the party found), **0 level grants**. Final levels: ARN 8,
BRAM 8, CEDRIC 6, ELWEN 6/6/5, LIRA 7/6, DORN 6/7, DIRTEN 6. Every shortcut and its cause:

| Shortcut | Where | Cause |
|---|---|---|
| teleport 6:28 -> 3:0 | Zhentil Outpost, day 392 | Arrived hurt (an ankheg fight in 6:25 on the way); the escort confines the party to its quarters and the rest rule's inn trip found no way out. Plan fixed: heal and memorize in 6:25 before going in. |
| win x4 | 8:13 4,3 (the kobold king's hall) | Difficulty: the Player lane's throne-room fight (its queue item 2). |
| win | 2:9 7,6 (ettins and company) | Difficulty: a fight the party lost twice at level 6-8; not yet compared with the original (Combat's LEVEL 6 MU fight is in this area). |
| win x2 | 5:4 15,9 / 14,9 (a hill giant, five 6th-level fighters) | Difficulty: lost twice; not yet compared. |
| win | 5:7 3,8 (**Tyranthraxus**) | Difficulty: his fight matches the original roll for roll (check 5, Combat Chat 4); the party (levels 6-8) lost it twice. Question for design on the board. |
| restore x14 | the first reload after each loss | The run's rule: the party restored on the first retry from the checkpoint (logged). |

The finale's guards (5:7, 85 x12) were won in play this time. Left as issues, not shortcuts: events left "for later"
(the party couldn't win them yet) in 7:17, 7:23, 5:5, 4:2, 4:21, 4:10, 2:9, 2:20; CEDRIC behind at 3:14 (level 3,
the area expects 5); 4:2's "WHAT DO YOU DO WITH THE MAN?" repeating.

## Proposed next five (chat 21, for Jeremy)

One per closed area without a check, story flags first: the flags below are written in that area and read by another area's
script (found by listing every write of 0x4A20-0x4AFF and the areas that read it; City Hall, 3:8, reads most of them for its
commission rewards). The first four need no fight: the start save sets the counter or state just before the event, so they
run like checks 1, 2 and 4. The fifth follows a set fight and waits on the side lane like 3 and 5.

| # | area | event | flag (readers) | start save | fight? |
|---|---|---|---|---|---|
| 6 | 4:21 Sokal Keep | Ferran Martinez freed: the password SAMOSUD (0xAD42-0xADAA) | 0x4A26 = 255, 0x4AA7 = 254 (3:0, 3:8) | at the keep's ghost, parley (as the playthrough) | no · **MATCH** (chat 22) |
| 7 | 8:16 ruined castle | the castle cleared (0x9CBD-0x9CCF) | 0x4AB5 = 254 (3:8) | 0x4A5D = 40 (its count) | no · **MATCH** (chat 22, after a fix) |
| 8 | 3:14 Kovel Mansion | the thieves cleared (0xB343-0xB361) | 0x4AB2 = 254 (3:8) | 0x4A45 = 21 (its count) | no · **MATCH** (chat 22) |
| 9 | 1:18 Podol Plaza | the plaza's report (0xB241-0xB24E) | 0x4AE7 = 254, 0x4A34 = 10 (3:8: check 1's reward) | 0x4A34 = 9, a plain square searched | no · **MATCH** (chat 22) |
| 10 | 7:23 Yarash's pyramid | Yarash beaten (0xAC23-0xAC53) | 0x4AB3 = 254 (3:0, 3:8, 7:26, 8:27) | before Yarash's fight | yes (side lane) |

**Recommendation:** run 6-9 next (no fight, about an hour together in the lab), and ask the side lane for 10's fight with
checks 3 and 5's. The other closed areas without a check (1:24, 4:10, 7:17, 8:13, 6:28, 2:15, 2:20...) follow in the same
way after these (done in chat 35: checks 11-17, section "Chat 35").

## Checks 6-9 (chat 22)

**Start saves made by ours.** Where the area's own init would move a party that jumps in by `mksave.py` (Sokal Keep puts
every first arrival on the pier) and the way to the event crosses random patrols, ours writes the start save: load the
`mksave.py` save, `at=x;y;dir` puts the party at the square, ENCAMP, SAVE. Both games then load that same file. Ours'
original-format saves load in DOSBox since chat 22 (before, a save made after a change of data set stopped the original
with "Unable to load geo in Load3DMap": ours kept the old data set at 0x5012 and the old wall sets at 0x4AFA-0x4AFC).
Typing in a text prompt: the original takes the letters, ours' `--keys` needs `say=<word>` (replayed letter keys carry
no text).

| # | start save | keys, original | keys, ours | result |
|---|---|---|---|---|
| 6 | `mksave.py J G 4 21 9 10 W`; ours `--keys=load=G,Up,Enter,at=8;9;2,E,S,G,N,E` (save G at 8,9 S) | Up (8,10: A PALE FORM RISES), P, N (NICE), LUX, Enter, T (TELL THE TRUTH), Enter until the walking menu; save F | `load=G,Up,P,N,say=LUX,T,Enter,Enter,Enter,F2` | **MATCH**, 0 differences (with or without the ignore list); both 0x4A26 = 255, 0x4AA7 = 254. The word that frees Ferran is LUX (any other lays him to rest: 0x4A13 = 255) |
| 7 | `mksave.py J G 8 16 8 14 S 4A5D=40` (the castle's init puts the party at 8,14 N) | Up (YOU SENSE AN ANTI-MAGIC SHELL), Enter, Right, Right, Up (8,15), Up (out onto the band, 8:27 26,0); save F | `load=G,Up,Enter,Right,Right,Up,Up,F2` | **MATCH** after a fix: first 0x49E5 differed (original 0, ours 1). The castle's init sets it (the anti-magic shell) and the original's area entry clears it every time (GAME.OVR 0x771B, the routine at 0x7689 that also sets 0x49E6); ours kept it. Fixed in `main.gd`; then 0 differences (with the ignore list; 0x4AFA-C are save-time values ours' quick save doesn't hold). Both 0x4AB5 = 254 |
| 8 | `mksave.py J G 3 14 8 7 S 4A45=21` | Up (in at 8,7 S), Up (walled), Left, Up (9,7: a square with no event runs 0xB343); save F | `load=G,Up,Up,Left,Up,F2` | **MATCH**, 0 differences; both 0x4AB2 = 254 |
| 9 | `mksave.py J G 1 18 8 4 W`; ours `--keys=load=G,Up,mem=4A34:9,E,S,G,N,E` (1:18's init zeroes 0x4A34 on a fresh arrival, so the count is set inside) | Up (7,4: a plain square, d25, then 0xB241); save F | `load=G,Up,F2` | **MATCH**, 0 differences without the ignore list; both 0x4AE7 = 254, 0x4A34 = 10 |

Kept in the lab: `data/diff_<area>_start/` (each start save with its CHRDAT files; copy into `game/` to replay), `data/diff_<area>_orig/`
and `data/diff_<area>_ours.cfg`. Lab save G is the scratch slot for start saves (check 1's G: remake it with its recipe).

**Found by checks 6-9, outside the events themselves:** ours' original-format saves didn't load in DOSBox after a change of data
set (the data set at 0x5012 and the wall sets at 0x4AFA-0x4AFC, written by the original only at save time; fixed); the
anti-magic flag 0x49E5 survived leaving the ruined castle (fixed); the anti-magic shell itself is not modelled in ours (the
original tests 0x49E5 at 0x9F59, 0xAFF6, 0x17BB2 and 0x21FD6; not yet read: on the board as a gap).

