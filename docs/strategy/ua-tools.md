# Unlimited Adventures (Heirs to Skull Crag): what the Player needs before starting

Coach 43, 2026-12-25 (Jeremy, 09:0x: "I want the player to have everything he needs before he starts. So, the first
step is to identify what he needs"). This is the analysis only; nothing is built yet. Seen in the Coach's UA lab
(`~/gbr/player_lab/coach_ua/`, DOSBox on :92, a copy of the GOG install; screenshots in `cap/`, none in git). Each
point is marked *seen* (on screen or in RAM in that lab), *files* (read from the design files) or *book* (the
Rule Book, Refcard or UAHELP).

## The short answer

- **UA's engine is Dark Queen's, re-laid out.** The screen font is the same GAME.FON (so `dqtext.py` reads UA's
  screens exactly), the menus and prompts use the same words, the save keeps x, y, facing at bytes 1024-1026 and the
  difficulty at 0x26 as DQK's does, and the combat records have the same shape. What changes is **where things are**
  (PSP offsets, record offsets) and **the data files** (a design folder, not GLB archives and ECL).
- **We already have a complete UA file reader:** our own `strongbox-dataset` repo (`ua/uaformat.py`, private, ours) reads
  and writes every Heirs area byte for byte (Stage 1, 2026-12-22): map, zones, the 100 events per area with their
  conditions and chains, the texts (packed 6-bit), GAME001.DAT, and monster files. **Without a cluebook this is the
  substitute:** every set fight, its monsters and its text, every treasure, shop, temple, trainer, inn and transfer,
  and every zone's rest rule can be printed area by area from the files.
- **The fight tool is the big job** (the offsets have to be found again, and the Player's two fight wishes come on
  top). Everything else is small or medium.

## The game as the Player will meet it (*seen*, unless marked)

| Step | UA | Dark Queen (for comparison) |
|---|---|---|
| Boot | `ckit` from the install folder. The journal word comes **at boot**: "RULE BOOK, PAGE (2) / WHAT IS WORD # 4 / AFTER THE HEADING / BEGINNING TO PLAY", an ENTER line. The Rule Book page is the footer number in `Manual.txt` ("RULE BOOK *2*"). I typed the right word ("running"); GOG's own launcher says any word passes (not tried) | Journal word at BEGIN ADVENTURING |
| Design menu | PLAY THE GAME, SELECT A DESIGN, ... (HEIRS.DSN is the default). `p` plays | none |
| Party / hall | A **button grid**: ADD, REMOVE, MODIFY, TRAIN, HUMAN CHANGE CLASS, VIEW / CREATE, DELETE, LOAD SAVED GAME, SAVE CURRENT GAME, BEGIN ADVENTURING, EXIT FROM PLAY. `l` then "LOAD WHICH GAME: A" then the letter. `b` begins | A vertical list |
| Party | BARBARUS fighter 6, LADY ILLIS paladin 6, MALTIER ranger 6, NIVLOC thief 7, CLARANA cleric/mage 5/5 (**the only cleric**), STRANILLA mage 6. 50,110 XP each (CLARANA 25,050) after the opening award | |
| Adventure bar | AREA CAST VIEW ENCAMP SEARCH LOOK **INV** (INV, the special items, is new). Arrow keys move; the square and time sit under the compass at y 104 / 120 | Same without INV |
| Camp | VIEW MAGIC **REST** ALT **FIX** LOAD SAVE EXIT (*book*). **REST and FIX vanish where the zone forbids rest**: in Skull Crag town the bar was VIEW MAGIC ALT LOAD SAVE EXIT, and MAGIC was CAST MEMORIZE SCRIBE DISPLAY EXIT with no REST | REST and FIX always there |
| Members | `Down` or `End` picks the next member (`Home` the one before); the lit name is colour 55FFFF; a wounded member's HP is drawn cyan too, as in DQK | Same |
| VIEW | The summary screen reads in full; ITEMS lists `YES/NO` + name, as in DQK | Same |
| CAST list | "CLARANA'S SPELLS IN MEMORY", by level, `NAME (n)`; bar CHOOSE SPELL CAST EXIT | Same |
| MEMORIZE | With every slot full it **does nothing** (no message) | |
| ALT | ORDER DROP SPEED ICON LEVEL EXIT; LEVEL = NOVICE SQUIRE VETERAN ADEPT CHAMPION (VETERAN; save byte 0x26 = 3) | Same; same byte |
| SAVE | "SAVE WHICH GAME A B C D E F G H I J", then **"EXIT PLAY? YES NO"** (answer NO). Files `HEIRS.DSN/SAVE/SAVGAM<x>.CSV` (10,285 bytes) + `VAULT<x>.DAT` (916) | `SAVGAM<x>.QSV` (7,965) + vault; no EXIT PLAY question |
| Treasure | VIEW TAKE POOL SHARE EXIT; TAKE gives ITEMS TAKE EXIT; leaving asks "THERE IS STILL TREASURE LEFT. DO YOU WANT TO GO BACK AND CLAIM IT?" | Same |
| Shop | BUY VIEW POOL APPRAISE EXIT; BUY shows the list, PERSONAL FUNDS / POOLED FUNDS, bar ITEMS BUY EXIT | Same |
| Temple | HEAL DONATE VIEW POOL LEAVE (REPAIR only where healing is free, *book*) | |
| Combat | **A two-row bar:** AIM USE GUARD QUICK / DELAY VIEW SPEED END (CAST and TURN when there is something to cast or turn). The right panel shows the active one (name, HITPOINTS, AC, weapon) and the turn's text, worded as in DQK ("NIVLOC / ATTACKS / WARRIOR / HITTING FOR 7 / POINTS OF DAMAGE") | Same words |
| AIM | Opens on the member ("AIM: RANGE = 0", y 178); NEXT PREV MANUAL CENTER EXIT, TARGET when the cursor is on something hittable. **The panel shows a foe's exact HP** (WARRIOR HITPOINTS 11) | Same |
| QUICK | Alt+Q puts the whole party on QUICK; it won the mercenary fight (6 warriors and archers etc.) alone; "CONTINUE BATTLE? YES NO" at the end, then "THE PARTY HAS WON. EACH CHARACTER RECEIVES 35 EXPERIENCE POINTS." | Same |
| Not seen yet | The overland (GEO001, 38 x 15, entered from town), the training hall, the REST menu itself, an encounter menu (COMBAT WAIT FLEE ADVANCE, *book*), an NPC joining | |

## What the files give (*files*, read with strongbox-dataset's `uaformat.py`)

- **Areas of Heirs** (26 files; 8 more are empty templates): GEO001 DRAGONJAW MTS. (the overland); GEO005 TOWN AT BEGIN,
  GEO006 SKULL CRAG TOWN, GEO007 TOWN -- KIDNAP (**the town is swapped as the story moves on**); GEO008 SKULL CRAG KEEP,
  GEO009 KEEP-KIDNAPPING, GEO010 KEEP -- ENDGAME, GEO018 KEEP LAST FIGHT, GEO019 KEEP-GAME WON, GEO025 KEEP-KALLITHREA
  (the keep likewise); GEO011 CREEPY CAVES (ogres, rakshasa, minotaurs, drow), GEO012 DRAGON CAVE (hill giants, a
  dragon), GEO013 FIRE PASS (fire giants, efreet), GEO015 HALFLING VILLAGE, GEO017 OVERLAND MINIS (griffon and
  displacer lairs, lizard men, elven village). The order of the stages (which event moves the party to which town or
  keep file) comes from the `go_to_area` events and the quest stages.
- **Safe rests from the files:** each area has up to 8 named zones, each with `rest_forbidden`, a chance and a period
  (the chance of the zone's wanderer event, `rest_event`, every so many minutes) and every square names its zone.
  A zone with chance 0 and rest allowed is safe: the designers named them so ("resting", "rest area", "safe zone",
  "temple-saferest"). Fire Pass forbids rest everywhere; the town only rests at the inn (a `pass_time` event).
  **This replaces `dqrest.json` with no hand work.**
- **Set fights:** 1,041 events in all; e.g. Creepy Caves holds 26 `combat` + 4 `combat_pick_one`, Overland Minis 30
  + 4, Dragon Cave 16 + 1. Each names up to 6 monster groups (number + count), surprise, distance, morale, "once", and
  its text ("SUDDENLY, HUGE OGRES LEAP FROM THEIR HIDDEN GUARD POSTS AND ATTACK!"). Monster records are in
  `DISK2/MONST.GLB` (127; name at +0x60: 77 WARRIOR, 81 ARCHER, 85 EVIL CHAMPION, 89 DARK KNIGHT); Heirs replaces four
  with its own `MONST101/102/108/109.DAT`.
- **Conditions** (one per event: item held, quest stage, day or night, chance, facing, class, race ...) and the 44
  quests, 8 keys and 12 special items (names in GAME001.DAT: key of wrath / ire / rage, jagged key, the Sword, Shield,
  Lance, Helm, morudel, keep pass, mystic orb). Where the save holds quest stages and keys is not yet found.
- **Route sources** besides the files: the Designer's Journal (rules, menus; no walkthrough), the CRPG Addict's
  "The Heirs to Skull Crag: Won!" (2025-02-19; the story order: Dutiocs, the shield in the ogre caverns SE of Skull
  Crag, the lance with the giants NW, the sword with the minotaurs N, then the keys, the secret caverns and the Great
  Hall; written from memory, not step by step). No walkthrough was found. The files fill the gaps.

## RAM and save (*seen*, lab only)

- CKIT.EXE runs in real mode; its PSP is at 0x1930 (MCB 0x1920). **The square:** PSP+0x3E454 x, +0x3E455 y, +0x3E456
  facing (0/2/4/6), found by two steps east (DQK: PSP+0x3EDD0). The loaded area's header appeared in RAM at 0x5B32C
  (GEO005 at offset 100), so the area can be told by matching the files, as `dqwalk` does with GEO.GLB.
- **Party records:** six 398-byte records in a row (DQK's run 414 and vary), each starting with a far pointer to the
  next (a chain, as DQK's status walk uses); in combat the name sits at +104 as in `fight.py`'s `Who`. Foes' records
  are the same size (WARRIOR x6 at 0x43915 onward). **No pointer table to the foes was found yet**: `fight.py`'s PTRS,
  SLOTS, ARENA, ACTOR and HEADS must all be found again.
- **The save:** x, y, facing at bytes 1024-1026 (as DQK); the difficulty at 0x26 (as DQK); the area probably byte 0x16
  (22; DQK 0x15: unconfirmed, needs a second area); member records from byte ~1127, **variable length** (524, 516,
  526, 480, 480), XP 4 bytes LE **28 bytes before the name** (DQK 36).

## The gap table

Work: S small (an hour or so), M medium (a run), L large (more than a run). "Order" is the build order: 1 blocks play.

| # | Tool or need | Depends on (DQK) | UA verdict | Work | Order |
|---|---|---|---|---|---|
| 1 | `keys.py` (XTest keys, grabs) | the X display | **Works as is** | - | - |
| 2 | `dqtext.py` (screen text) | GAME.FON glyphs on the 8-px grid | **Works** on every text, list, panel and the hall's buttons (same font). **The button bars are missed** when the letters sit off the grid (x = 5: VIEW, the adventure, camp, treasure and combat bars). Fix: try the 8 x offsets on the bar rows (y 178, 189) | S | 1 |
| 3 | `dqstart.py` / `start.sh` (boot, word, slot) | DQK.EXE, the word at BEGIN, the Journal PDF | **New build** (same shape): `ckit`, the word at boot (Rule Book page and word from `Manual.txt` by its page footers), `p`, `l`, slot, `b`, the opening texts | S | 1 |
| 4 | Lab layout, `env.sh`, `install.sh` | paths | **New keys:** a `ua/` lab beside `dq/`, the game copy, its own display (not :96) | S | 1 |
| 5 | The cluebook (`notes/dqcb.txt`, the book lines) | the printed cluebook | **New build: the Heirs book from the files** (`uabook`): per area, the zones and their rest rule, every event square (x, y, the chain's steps, its condition, its text), set fights with monster names and counts, treasure, shops, trainers, transfers (the area graph), quests and keys; plus the CRPG Addict's order. Text is in the files, so the book is complete | M | 1 |
| 6 | `dqwalk.py` (where, route, go, map) | RAM square, GEO.GLB blocks, `dqwalk.json` avoid list | **New addresses + reader:** square at PSP+0x3E454 (*seen*); the map and walls from GEO*.DAT (strongbox `walk.passable`, row-major y, x; a lab probe `coach_ua/tools/uago.py` walked the town 12,8 -> 5,9 -> 1,12 -> 5,5 through texts); **avoid list from the files** (every event square, marked by kind, which also answers Player 524 / 583's "events without bit 7" requests for UA). Area detection by header match | S-M | 2 |
| 7 | `dqcamp.py` (party, fix, rest, memorize, spells, save, leave) + `dqrest.json` | the camp bar letters, DQK's REST/FIX always present, the hand-kept rest table | **New keys:** REST/FIX only where allowed (absent = "rest forbidden here", say so); SAVE answers EXIT PLAY NO; MEMORIZE silent when full; **the rest gate from the files** (zone of the square: forbidden / chance / safe) instead of `dqrest.json`; the inn's `pass_time`. Fold in the open DQK asks that carry over (FIX then rest for what is queued; refuse slot K+) | M | 2 |
| 8 | Save reader: `dqsheet.py`, `dqitem.py`, the party gate, `dqedit.py` | DQK record offsets, ITEM.DAT | **New addresses:** UA records (variable, XP at name-28; the rest to map against VIEW as Rematch 11 did); ITEM.DAT / ITEMS.DAT are in DISK1 under the same names (layout to check). The gate's verdict lines carry over | M | 3 |
| 9 | Skip by edit (card 17) | ECL vars as save bytes | **New build:** a won fight = the event's "once" done (where the save keeps it: to find) and the XP; quest stage / key bytes. Find them by save diffs around one set fight | M | 4 |
| 10 | ECL readers (`glbecl.py`, `ecl.py`) | ECL.GLB | **Not needed**: UA has no ECL; the event reader in 5 replaces it. **Player wish 3** (state by name, the test's sense printed) becomes: `uabook event AREA N` prints the chain with each condition in words ("only if the party holds KEY OF WRATH", "quest 4 at stage 2") and the save's value for it | S (on 5) | 3 |
| 11 | Monster reader `dqmon.py` | DQK's MON file | **New reader:** MONST.GLB (127, DQK-like) + the design's MONSTnnn overrides; map the fields against the AIM panel (HP, AC, weapon shown) | M | 4 |
| 12 | `dqrace.py pr` (power rating) | dqsheet + dqmon + DQK.EXE's turn table | **New keys:** feed it UA's party (8) and monsters (11); level x(N+1)/4 as DQK until seen otherwise; turn table from CKIT.EXE or the book | S (on 8, 11) | 4 |
| 13 | `fight.py` (list, map, status, aim, cast, use, watch, adj, area, auto) | PSP offsets PTRS, SLOTS, ARENA, ACTOR, HEADS; the panel; the bar | **New addresses, large:** the record shape matches (name +104, 398 bytes, chain at +0) but every table must be found again; the bar is two rows (DQK one); texts and prompts are the same words (CONTINUE BATTLE?, ABORT SPELL?, the attack lines), so `watch` and `auto`'s rules carry. Until then QUICK (Alt+Q) wins fighter fights by itself (seen) and the panel gives foes' HP by AIM NEXT | L | 3 |
| 14 | **Player wish 1:** the arena's walls on `fight.py map`, and walking round them | the terrain grid (never found in DQK) | **New build:** find the combat terrain in RAM (or build it from the area's walls: UA draws the arena from the square's surroundings, *book*); auto's walk-in then plans round walls instead of learning them by refusals | M (on 13) | 5 |
| 15 | **Player wish 2:** one-call turn digests | `watch` output | **New build:** `fight.py turn` = the action, then only damage lines and a one-line table of both sides' HP and squares; the full watch to a log file | S (on 13) | 5 |
| 16 | **Player wish 4:** camp buffs as one list | dqcamp cast | **New build:** `uacamp buffs "CLARANA:BLESS:*, STRANILLA:..."` one call; also for DQK | S | 5 |
| 17 | `killearly.py` (live edit at a fight's start) | fight records (+100 status, HP) | **New addresses** once 13 has the foe list | S (on 13) | 6 |
| 18 | `dqfights.py` fight log, `wanderkpi.py`, `progress.sh` | TSV files, the Player logs | **Works as is** (game name `ua`) | - | - |
| 19 | Fight plans (`notes/plan_*.md`), the planner notes | the book, dqrace | **Works as is**; fed by 5 and 12 | - | - |
| 20 | `dqlook.py` (keys + text) | keys.py, dqtext | **Works** with UA's paths (DQ_FON can stay DQK's or use UA's DISK1/GAME.FON) | S | 1 |
| 21 | Doctrine: the playbook, fight card, card 17-19 | Gold Box rules | **Works as is.** UA notes for the strategy doc: one cleric (CLARANA 5/5) heals, so FIX is slow and temples matter; vampires drain levels (the Addict lost 2-4 on four members: hand back as DQK's drain stop); NPCs that join (`npc_joins` in GEO006/008/018/025) | - | - |

**What blocks play first (order 1):** dqtext's bar fix, `uastart`, the lab, and the Heirs book. With those four the
Player can play by hand (keys, screen text, the book for route and rests), as the early Dark Queen runs did. Order 2
(walk, camp with the rest gate) makes it as quick as Dark Queen's middle game; order 3-4 (save reader, fight tool,
skip by edit, power rating) brings back the set-fight routine; 5-6 are the Player's wishes and the live edit.

## Build state (Coach 44, 2026-12-25)

**Order 1 and 2 built and tested** in the coach_ua lab, installed to `~/gbr/player_lab/ua` (display :95; tools in
`shared/ua`; README in `tools/original_player/ua/`): row 2 (dqtext reads bars at any x; DQK's grabs unchanged), 3
(`uastart`), 4 (lab, `install.sh`, `env.sh`, `start.sh`), 5 and 10 (`uabook`: per area, every square's chain with
conditions in words, monsters by name, rest by zone, graph, find, route; `event --save`), 6 (`uawalk`), 7 and 16
(`uacamp` with the rest gate from the zone, and `buffs`), 20 (`ual`). Answers to the open points: **a wrong word
passes**; **the save's area byte is 0x12** (three areas seen); **the vars sit at 0x44 + var** (tentative: one var
seen, the keep pass at 0x51). Next: order 3 (row 8 save reader, row 13 the fight tool).

**Coach 45 (2026-12-25):** row 9 **done**: the vars at 0x44 + var confirmed (three vars: 13, 29, 22); the 'ran' bits
found (bit 524*8 + area*100 + event-1; a once event with its bit set does not run: tested both ways); a quest_stage's
`quest` is the var itself (uabook fixed); `uabook state`, `event --save` marks [ran] / [not run]; `uaedit.py` (ran,
var, xp, hp, copy) and `uacamp load`. Row 8 **done**: `uasheet.py` (the records mapped against VIEW / CAST; HP now
and max; items and spells by name from CKIT.EXE's tables; treasure ids named in the book); `uacamp party` shows HP
max from RAM. Row 13 **done** (`uafight.py`: fight.py with UA's tables, found in the Dutiocs fight and run through
it to THE PARTY HAS WON: list, map, status, adj, aim, turn, bandage, auto; UA's 0-moves bar and end-prompt sides
handled); row 15 **done** (`uafight turn`); row 14 **open** (outdoor arenas don't block; walls need an indoor fight). Row 11 **done** (`uamon.py`: MONST.GLB
and the overrides, fields checked against the fight's records and AIM's panel). Open for order 4: row 12 (power
rating on uasheet + uamon), row 17 (live edit: the foe list is known now), row 14 (an indoor fight).
Detail in the tools' README, "What was seen".

**Coach 46 (2026-12-25):** row 14 **done** (Player wish 1): the combat map behind a far pointer (view origin, then a
terrain index per square, 50 x 25) and CKIT's terrain table (move cost first, 255 no entry), found in GEO008's snake
nest (an indoor arena: diagonal wall bands 5 / 4 / 14, the 5 half open) and checked by refused and taken steps;
outdoor trees cost 2 (so they don't block); `uafight map` marks walls and double cost, `auto` / `step_to` plan round
walls from the first step. Row 12 **done** (`uapr.py`: dqrace pr on uasheet + uamon, a set fight by `--fight AREA
EVENT` with its friendly groups left out; the Dutiocs fight rates 3.1, won by auto). Row 17 **done** (`uakill.py`:
foes marked DEAD at load or mid-fight, THE PARTY HAS WON, XP by the game; foes by side AND the monster flag: the side
byte read 1 on the party as the fight loaded). Also: the save's status byte (name-2, DEAD seen) in uasheet, and the
party gate (`uasheet gate / waive`, run by uafight's aim / cast / use / do / turn). Open: poison, drain, immunities and
TURN for uapr (UA's specials and turn table not mapped); spell slots and XP tables for the gate (no SPELLS / LEVELS
lines yet).

**Coach 47 (2026-12-25):** the gaps order 4 left, all done. **Monster specials** (uamon, uapr): MONST.GLB's last 20
bytes (+430) are effect ids in the Gold Box numbering (dqmon's FX names them, UA_FX the rest), a second attack form
(the snakes' bite, the troll's 2D6), the XP word (name-12) and the undead level (name-6); uapr feeds them to dqrace
(poison, drain, breath, immunities, halving, undead) and prints THREATS a monster; seen: every snake's combat record
held 64 as the nest loaded, the dead 55 POISONED; XP checked in two fights. **The gate's SPELLS and LEVELS WAITING**
(uasheet): CKIT.EXE's spell records and XP tables found by shape; the record's known bits (+243), slots (+259) and a
cast spell's id + 128; LEVELS WAITING names the design's training events; checked: 70,001 XP, the hall offered fighter
7. **TURN** (uapr): CKIT.EXE holds DQK.EXE's turning table byte for byte. **UNCONSCIOUS / DYING** in the save: both
saved as 4 after a won fight. Open: the race's level limits; TURN not yet seen in a UA fight; the snake nest rates 5.1
but its set surprise round killed two of seven by poison (the rating doesn't model surprise).

**Coach 48 (2026-12-25):** **the race's level limits** in LEVELS WAITING (the Rule Book's table, p. 46: not found in
CKIT.EXE as a plain table); seen in the game: a half-elf cleric / magic-user at her cleric limit was offered the
magic-user level alone, and refused at the cleric hall; as a Human, both levels at either hall (a hall that trains any
waiting class raises them all). The thief's XP row's stray 12th dword is dropped. **TURN seen in a UA fight** (the
snake nest with a lab override giving the snakes an undead level): level 1 all turned by LADY ILLIS (off the field,
0 XP), level 10 "NOTHING HAPPENS" for CLARANA; TURN is on the menu only in a fight with undead. **uapr's SURPRISE line**
(the event's flag: party or monsters surprised; poison deaths in their free round; seen 2, 1, 0 in the nest) and the
fight's turning penalty flagged.

**Coach 49 (2026-12-25):** the remaining effect ids by the override (the carrier's whole record in MONST066.DAT for
the ghoul, owlbear, hell hound and efreeti): **217** fire keeps a troll down (no 218; 225 / 226 its regeneration);
**224** the ghoul's touch holds a non-elf who fails a save (52) and the next hit slays; **220** the owlbear hugs after a
claw hit (221 left on the member, some into the save); **223** the hell hound breathes every round (its level, half on
a save); **219** still '?' (not fire immunity). uamon / uafight name them; uapr counts 223 and 224; uasheet waive takes a
doubled line.

## Open points for the build run

- The strongbox reader is our own code in another private repo (`aaronjethridge1977-ai/strongbox-dataset`, `ua/`).
  How the Player's tools get it (import from a pinned clone installed into `player_lab/shared`, or copy the reader
  into this repo) is on the board for the Lead.
- To find: the area byte in the save (likely 0x16); quest stages, keys, special items and "once" event flags in the
  save; the foe list and arena in RAM; whether a wrong journal word passes in the GOG build.
