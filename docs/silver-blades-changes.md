# Secret of the Silver Blades: what changes from Curse of the Azure Bonds

The Lead's item (2026-12-12 01:28, main chat 250): research only, **no engine code**; engine work for Silver Blades waits
for Jeremy's go. In the form of `docs/curse-changes.md`: what changes from Curse to Silver Blades for our engine, now
that ours runs Curse. Sources, each line tagged:

- *code*: Talonius' Silver Blades and Curse rebuilds (`~/gbr/refs/talonius/`, the v1.3 tags through `git show`; **read
  only, copy nothing**: our own words, no code, no tables; the routine named as a reference, as our code's comments do).
  Main chat 250 read them with three reading agents (one per area: files and the record; the script machine; the
  rules) and spot-checked the lines marked *files*.
- *files*: Silver Blades' own game files (the GOG copy, read only), decoded with our tools (`tools/ecl.py`: all 22
  script blocks of ECL1-3 decode with no errors, loaded at 0x8000) or measured (file sizes, strings).
- *seen*: the Player lane's DOSBox notes (`docs/strategy/silver-blades.md` Inbox, `silver-blades-plan.md`).
- **open**: not yet checked; nothing here is checked in DOSBox unless it says *seen*.

Lab: `~/gbr/lab/data/c250/sb/` (`rcmp250.py`, `rcmp250.tsv`: the two rebuilds compared routine by routine, as main chat
167's; `units250.md`).

## Ours for Silver Blades (the engine changes by area, main path first)

Drawn from the sections below, for Jeremy and the Lead to plan when Silver Blades' work starts. "Per game" means a
table in `content/silverblades/` (or a branch keyed by the game), Curse's and Pool's kept as they are.

1. **Load and run the scripts** (section 4): Curse's script memory carries over whole (the same four banks, the same
   operand types, CLOCK's two operands, DIVIDE's remainder at 0x7F3F): `content/curse/ecl.json`'s banks serve as they
   are. Per game: the CALL keys (**0x2DCB** the refresh, **0xB203** the sound; 0xC01E as Curse: *files*, the only
   three keys Silver Blades' scripts use); **0x41 AWARD EXPERIENCE** made real (ours decodes it as GIVE_EXP and only
   notes it; Silver Blades' scripts use it 40 times, 1,000 to 60,000 XP: *files*); PROGRAM with Silver Blades' two
   arms (0 the main menu, 9 camp; 8 and 3 do nothing); the character window's new cells (gems 0x7CC5, current HP
   0x7D19, Charisma, max HP, the class levels; the status read's 1-7 code); 0x4CFD and 0x4CFF's new meanings (the
   status line's x and facing offset, no longer "game won" and the animation request); LOAD MONSTER's difficulty
   scaling; DAMAGE rolling per member; the vault arm of COMBAT (0x4CFC).
2. **Saves and the party** (section 3): the 439-byte record (`content/silverblades/record.json`, as Curse's
   `record.json`: every field from 0x1E on moves); the saved game without the script bank (5,469 bytes; Curse 13,149);
   the character files renamed (.WHO, .STF, .SFX; a saved game's CHRDAT<x><n>.SAV keeps its name); VAULT.DAT; the
   67-byte item record (a bundle's chain); the party menu's ADD FROM WHERE? with SECRET and CURSE only, CURSE listing
   Curse's 422-byte .GUY files; **the Curse import** (abilities, levels and XP kept; items, money, memorized spells and
   effects dropped; races renumbered; some known spells cleared; the ranger's and paladin's effects added).
3. **The character rules** (section 5): seven spell levels (cleric 6, magic-user 6 and 7, the ranger's druid spells);
   75 memorized slots; the XP table to level 18 (humans' caps 15 and thieves' 18 by the table's end) and the new
   cleric caps (dwarf 8, elf and gnome 7); training free and every eligible class at once; new characters at 200,000
   XP with no money (a thief 2d6 gp); the XP bonus at 16 but clerics' Wisdom at 15; the Ring of Wizardry on 5th-level
   spells; camp FIX's whole new order (it always rests; Heal and the status cures); the temple free; identify 100 gp;
   the difficulty level (camp ALTER, LEVEL).
4. **Data files and pictures** (section 1): one monster file (MON1, its records now 439-byte characters); pictures
   with fixed disks for some ids; the text font from 8X8D5; 32 dungeon combat tiles, no RANDCOM, no overland files;
   SOUND.DAX; the mouse and joystick (input: QoL already in ours).
5. **Combat** (section 5, last part; Combat's lane): the mirror and gaze rule, the new 6th- and 7th-level spells, the
   ready rules' messages (one open question from the Player's *seen* note).

## 1. Data files and formats

- **The same DAX container** as Curse (index, then entries of id, offset, raw size and packed size; the same run-length
  packing); Silver Blades drops Curse's 36,000-byte block limit (*code*, DaxIo). Ours' DAX reader needs no change.
- **Files by disk, as Curse:** ECL, GEO, WALLDEF, ITEM take the disk as a suffix; Silver Blades ships disks 1-3 of
  each (Curse 1-6 or 2-6) (*files*).
- **Monsters from one file:** MON1CHA, MON1SPC, MON1ITM always (Curse: MON<disk>, six sets) (*code*, SaveLoad;
  *files*: only MON1 ships). A MON1CHA record is a Silver Blades character record (439 bytes); MON1ITM's and ITEM<n>'s
  items are still Curse's 63-byte records, widened to 67 as they load (*code*).
- **Pictures:** PIC, SPRIT, bigpic, HEAD and BODY by disk as Curse, but SPRIT always from disk 1, some PIC ids fixed
  on disk 4 or 5, and 8X8D from disk 1 when the disk is 5 (*code*, Portrait, Sym8x8; the ids in the rebuild). No HEAD
  or BODY files ship (Curse: HEAD2-6, BODY2-6) (*files*): **open** where the camp's portraits come from. The text
  font moves from 8X8D1 to 8X8D5 (block 201 in both) (*code*, TextRend).
- **Combat tiles:** DUNGCOM with 32 tiles (Curse 25); RANDCOM gone (*code*, CombatSt); no TILES, WILDCOM or RANDCOM
  ship: **no overland map** (*files*; the books' one valley).
- **New:** SOUND.DAX (the sound driver and the music) (*code*, SndLoad; *files*); BLADES.CFG for CURSE.CFG, with the
  joystick's calibration (*code*).
- **Unchanged:** COMSPR, SKY, TITLE, CPIC, CHEAD and CBODY, the ITEMS file (16-byte base items; 128 of them, Curse
  129) (*code*, GameInit; *files*: ITEMS 2,050 bytes in both: **open**, the count).

## 2. The character record

**422 bytes in Curse, 439 (0x1B7) in Silver Blades** (*code*, the record type; *files*: the shipped CHRDATA1.SAV is
439 bytes, Curse's 422). The same at the start: the name (0x00), the six abilities (0x10), the exceptional Strength
(0x1C-0x1D). Everything after moves. The mapping by example (Curse -> Silver Blades; the full list goes in a
`record.json` for Silver Blades when the work starts, read from the rebuild and checked on a save):

- memorized spells from 0x1E in both, 84 bytes -> 75; known spells 0x79 -> 0x71, 100 flags -> 117; spell slots
  0x12D -> 0x132, three lists of five levels -> four lists of seven (the magic-user's list now the fourth);
- race 0x74 -> 0x6B (and **renumbered**: elf 1, half-elf 2, dwarf 3, gnome 4, halfling 5, human 6, monster 7, as main
  chat 158 read in START.EXE), class 0x75 -> 0x6C, max HP 0x78 -> 0x70, saves 0xDF -> 0xE8, thief skills 0xEA -> 0xF3
  (a ninth byte before them at 0xF2), coins 0xFB -> 0x103 (seven words), class levels 0x109 -> 0x111 (seven: no
  monk), XP 0x127 -> 0x12C, items 0x14D -> 0x161, the readied slots 0x151 -> 0x165 (13 as Curse), status 0x195 ->
  0x1A6, current HP 0x1A4 -> 0x1B5;
- **gone:** the turn-undead rank, the creature type, the monk levels, the three script-flag bytes; **new:** Cure
  Disease uses (0x6D, a paladin's; Curse's at 0x191), target flags (0x15E), magic resistance (0x1A5), the former
  class of a dual-class (Curse's two spare bytes) (*code*).
- **Items:** 63 bytes -> 67: a pointer at the end chains a **scroll bundle**'s contents (item kind 73, 'I'; its count
  at 0x39). Arrows and quarrels' kinds move (Curse 73 and 28, Silver Blades 30 and 12) (*code*).
- **Effects:** 9 bytes, as Curse (*code*).

## 3. The saved game, the character files and the import

- **SAVGAM<x>.DAT** (A-J, as Curse): the disk, the three zones (2,048 + 2,048 + 1,024 bytes), the position, two
  interface bytes, the three wall-set slots, the count and eight 41-byte names: **5,469 bytes**; Curse's also held
  the script bank (0x8000-0x9DFF) and came to 13,149 (*code*, SaveLoad; *files*: the shipped SAVGAMA.DAT is 5,469
  bytes, Curse's 13,149). Silver Blades always loads the script afresh, even on a resumed save (*code*, the game
  loop), so ours' Curse save code drops the script bank for it; a load ends at the main menu.
- **Character files:** Curse's .GUY / .SWG / .FX become **.WHO / .STF / .SFX**; a saved game's members stay
  CHRDAT<x><n>.SAV with .STF and .SFX beside them (*code*; *files*: the shipped CHRDATA<n>.SFX). Curse's .CHA / .SPC
  (Pool) and .HIL (Hillsfar) are gone.
- **VAULT.DAT** in the save folder: seven coin totals (28 bytes), then 67-byte items, each bundle followed by its
  contents (*code*, Vault).
- **New in the zones** (so in every save): the difficulty at 0x4CF4 (0 NOVICE to 4 CHAMPION; VETERAN, 2, by default),
  a camp-save counter at 0x4C3C (every 30th camp save asks the copy-protection question) (*code*, Camp, GameInit).
- **The Curse import** (*code*, SaveLoad and CharGen; *seen* in part by Player 129-131): ADD FROM WHERE? offers SECRET
  and CURSE; CURSE lists `.GUY` files of exactly 422 bytes (*seen*). Kept: name, abilities, class, levels, XP, HP,
  saves, thief skills, alignment, the icon; the race renumbered (a half-orc becomes "monster"); base Strength capped
  at the race and sex's maximum; seven known spells cleared (spell ids 36, 56, 63, 90, 96, 98, 100); rangers get their
  damage effect, paladins Cure Disease and Protection from Evil. Dropped: items (.STF is read only for Silver Blades'
  own saves), money, memorized spells, effects (it looks for .SFX; Curse wrote .FX). **Open** (the rebuild's own
  doubts): the list skips a file whose byte 0x84 is above 0x7F (Pool's NPC byte, not Curse's 0xF7: in a Curse file
  it falls among the known spells), and the readied-item pointers come over raw with no items.
- **New characters** start at 200,000 XP (100,000 and 66,667 for two and three classes) and train silently; no
  money but a thief's 2d6 gold (*code*, CharGen; *seen*, Player 131: ranger 8 at 200,000; no coin lines).

## 4. The script machine

The machine is Curse's with one opcode more; most handlers are rewritten in the rebuild but keep their meaning.

- **The banks, operands and text do not move** (*code*, the zone types and GbvmZone): flags 0x4B00-0x4EFF, the
  character bank 0x7C00-0x7FFF, the third bank 0x7A00-0x7BFF, the script at 0x8000-0x9DFF; the operand types and the
  packed text as Curse. *Files*: Silver Blades' scripts name cells in 0x4Bxx-0x4Cxx and 0x7Bxx-0x7Fxx only (and
  0x2Dxx, 0x03xx as CALL keys). Most named cells keep Curse's address (map id 0x4BC5, the clock 0x4BC6-0x4BCC, the
  3D-view flag 0x4BE6, the previous script 0x4BF2, no automap 0x4BFB, the training mask 0x7EA8, the approach
  distance 0x7EC1, the move lock 0x7EC9, the temple 0x7EE2, the party size 0x7F3E, the shop 0x7F6C).
- **Changed meaning:** 0x4CFD (Curse: game won) is the x the status line prints (255: the real one), 0x4CFE its y;
  0x4CFF (Curse: the animation request) an offset to the facing shown. **New:** 0x4BE9 (a third picture-set flag),
  0x4C38 (an "area view" flag that holds off redraws and camp's EXIT; **open** what it is), 0x4CF4 the difficulty,
  0x4CF5 no XP award, 0x4CFC open the vault (*code*).
- **0x41 AWARD EXPERIENCE** (new, two operands: the whole party or the current member, and a total): "... gains
  experience" and a pause; each member's share divided by its classes (*code*, eclvm). *Files*: 40 uses (ECL1.34,
  ECL2.49-66, ECL3.81-98; e.g. ECL2.64's 15,000-30,000 for the Dungeon's riddles). Ours: decoded, not run.
- **0x3C** (Curse: the copy-protection question) does nothing and doesn't step on: a script with it would hang (*code*);
  **no Silver Blades script uses it** (*files*). The question moved to the start and every 30th camp save.
- **LOAD MONSTER** scales a hostile monster's HP by (difficulty + 2) / 4 (NOVICE half, CHAMPION one and a half)
  (*code*; Player 129's *code* line agrees). The scripts read the difficulty themselves too: nearly every block's init
  multiplies 0x4CF4 by 12 and by 5 (rest interruption chances, by the book), the mines' blocks by 20 (*files*;
  **open**: what each feeds).
- **COMBAT** gains a first arm: 0x4CFC set opens the vault, then the shop and temple arms as Curse (*code*); *files*:
  ECL1.16 (New Verdigris) sets 0x4CFC 1 and back to 0.
- **DAMAGE** rolls each member's damage apart in a whole-party attack (Curse: one roll for all) (*code*).
- **PICTURE**: the big-picture threshold at 112 (Curse 120); picture 121 draws the map cursor (*code*).
- **LOAD FILES / PIECES:** 127 as 255 (no set) in every slot; with 0x4BE7 and 0x4BE8 both set, 0x4BE9 picks the
  third slot (*code*). *Files*: ECL1.3's init writes 0x4BE7 and 0x4BE8.
- **CHECK PARTY**: its key bias is 0x7C00 (Curse 0x7FFF), new keys Charisma, race, the class levels (*code*). *Files*:
  13 uses: **open** which keys they give.
- **SPELL** searches the memorized slots 0-74 from 0 (Curse 1-101 over its 84) (*code*); *files*: four uses (spells 41
  and 46).
- **DESTROY ITEMS, ROB:** an item is unreadied before it goes (*code*).
- **The character window** (0x7C00 + the cell): the addresses stay while the record behind them moves (race still
  0x7C72); new reads Charisma, max HP, **gems 0x7CC5**, the class levels, current HP 0x7D19; the status read 0x7D00
  gives 1-7 (ok, gone, dead, dying, unconscious, fled, stone; 0 after a failed LOAD CHAR); a write of 1 revives, the
  others do nothing (*code*). *Files*: the Well's gem toll (ECL1.33 0x9B62-0x9CB1, THE WELL REQUESTS GEMS) adds up
  every member's 0x7CC5, takes 100 and writes the rest back: **gems as currency live in the scripts, not the engine**.
- **CALL** (*code* + *files*): 0x2DCB the refresh (Curse 0x2E10; it also clears the monster flags), 0xB203 the sound
  (Curse 0xB200), 0xC01E the step as Curse; 0x6803 and 0xC018 as Curse (unused in the scripts). Curse's duel keys and
  its fight-alone routine (the mirror duel) are gone.
- **PROGRAM** (*code*): 0 the main menu, 9 camp (EXIT after it only when 0x4C38 is clear); Curse's 8 (the win) and 3
  are gone. *Files*: the scripts use 0 (ECL1.16) and 3 (ECL1.3, the demo): 3 does nothing here. **Open**: how the
  game ends without PROGRAM 8.
- **Menus:** both menu opcodes reset the remembered choice; the vertical menu's command line reads "Select"; PARLAY
  and the encounter menu as Curse; the flee test uses each member's worked-out movement halved (*code*).
- **As Curse** (*code*): EXIT, GOTO, GOSUB, COMPARE, the arithmetic, RANDOM, SAVE, APPROACH, the inputs, PRINT, RETURN
  (through EXIT), the IFs, PARTY STRENGTH and SURPRISE, ON GOTO / GOSUB, ROB's operands, the encounter menu, PARLAY,
  FIND ITEM, CLOCK (two operands; the skip table still steps it as one, as Curse), ADD NPC, DELAY, FIND SPECIAL, DUMP.
  *Files*: no script uses DUMP (0x3E); one DESTROY ITEMS and one FIND ITEM (item 54).
- The start script is ECL2 block 17 (Curse ECL2 block 1); the demo ECL1 block 3 (Curse ECL1 block 82) (*code*; *files*:
  both decode).

## 5. Rules

**Readying, shields and mirrors**
- The ready rules are Curse's (hands over 2, a slot taken, the class) and so are the messages: "Your hands are full!",
  "already using ...", "Wrong Class" (*code*, ViewChar; *files*: the hands text is in Silver Blades' GAME.OVR).
- **Open (the Player's request, 2026-12-10):** Player 150 saw **no** message when a shield wouldn't ready beside a
  readied mirror (*seen*, the screen polled 30 ms for 4 s). The code prints one, for game speed x 100 ms; a shield and
  a mirror may share a slot ("already using"), and the hands text is held back for a QUICK member in a fight. To check
  in DOSBox at game speed 9 before Silver Blades' sheet is built.
- **Gazes and mirrors:** Curse reflects a petrifying gaze when the target has a readied item named Mirror (*code*,
  magic); Silver Blades when the target has an effect the readied mirror gives (the effect is a bare marker) (*code*,
  effhndlr; *seen*, Player 133: only a readied mirror works, carrying it does nothing). Silver Shield +5 reflects too
  (*book*): **open** whether by the same effect.
- **Scroll bundles** (new): a bundle trades and halves whole, can't be identified ("remove them from the bundle
  first"), sells, counts each scroll in memorizing time, and goes into the vault whole (*code*).
- **Ring of Wizardry:** doubles a magic-user's 5th-level spells (Curse: levels 1-3) (*code*, ClassCal; *book* agrees).

**Camp FIX** (*code*, Camp; main chat 157's read of GAME.OVR agrees on the spells)
- Curse: pools the memorized cures (Cure Light, Serious, Critical), heals at once when they cover the damage, else
  rests for the cleric slots' time, then heals in party order; hit points only.
- Silver Blades: adds Heal (4d8+5) and the druid's Cure Light Wounds; counts Neutralize Poison, Raise Dead, Remove
  Curse, Stone to Flesh, Cure Blindness, Cure Disease; cleric 6th-level slots as Heals (90 minutes each), druid 2nd as
  Cure Lights; **it always rests** first, then the slot cures, then the status cures (feeblemind by Heal, stone,
  poison, death (not elves or half-elves), curse, disease, blindness), then hit points, then a second rest for the
  status cures still wanted. Runs only when someone is short of hit points. *Seen* (Player 133): FIX heals but doesn't
  bring back spells.

**Training and level limits**
- **Free** (Curse: 1,000 gp, free after the win) (*code*, CharGen; *book*).
- XP for two or more levels: trimmed to one point under the level after next, as Curse (*code*).
- A multi-class trains **every** eligible class at once (Curse: one, the dearest) (*code*).
- **Caps:** the XP table runs to level 18 (Curse 12): 15 for cleric, fighter, paladin, ranger and magic-user, 18 for
  thief, with no race test for humans; the demi-human caps are Curse's plus clerics (dwarf 8, elf and gnome 7; half-elf
  5 as Curse) (*code*; main chat 158's GAME.OVR read agrees, 0x220E1).
- Dual-class: tested as human and never changed class; the paladin's and ranger's effects swapped for the new class
  (*code*; *seen*, Player 131: the menu refuses a character who has changed).
- Rangers know every druid and magic-user spell they have slots for (Curse: druid only) (*code*).

**New characters and the XP bonus**
- 200,000 XP, no money, a thief 2d6 gold (section 3).
- The 10% bonus at 16 in the prime requisite, but **clerics at Wisdom 15** (*code*; Player 129's *code* line agrees).
- XP for treasure as Pool and Curse: a gem 250, jewellery 2,200 (*code*, PostCbt).

**Spells and memorizing**
- Seven levels per list: cleric 6 (Heal, Harm; Wisdom 17), magic-user 6 (Death Spell, Disintegrate, Globe of
  Invulnerability, Stone to Flesh, Flesh to Stone; Intelligence 12) and 7 (Delayed Blast Fireball, Mass
  Invisibility, Power Word Stun; Intelligence 14); the ranger's druid spells as Curse (*code*; *book* agrees).
- Memorizing: 15 minutes a spell level on a base of 4 hours, 6 when any spell is 3rd level or more; no new tier for 6
  and 7 (*code*; answers the Journal's unprinted 5-7 time).

**Temple, identify, vault, gems**
- The temple is **free** (Curse: 100 to 5,500); its Heal leaves 1-4 HP short and lifts blindness, feeblemind and
  disease; Remove Curse also frees a cursed item; Raise Dead refuses elves (*code*, Temple; *seen*, Players 139, 140,
  149: free, feeblemind lifted).
- Identify **100 gp** (Curse 200); selling at half value, only arrows and quarrels divided by 20 (Curse: every stack)
  (*code*).
- The vault: VIEW, TAKE, POOL, EXIT; DROP becomes DEPOSIT inside (*code*). **No platinum-to-gem exchange in the
  engine** (*code*): the book's 100 platinum for a gem (Manual p.10) is either in a script or not there: **open**.
- Gems are appraised and sold or kept, as Curse (*seen*, Player 131: SELL pays the appraised value); the Well's toll
  works on the gem counts (section 4).

**The difficulty level** (new; Curse has none: *code*)
- Camp ALTER, LEVEL: NOVICE, SQUIRE, VETERAN (default), ADEPT, CHAMPION; saved in the zones. The engine's only use is
  the monster HP scale (section 4); the scripts use it for their own chances (section 4). XP comes from the monsters'
  unscaled HP (*code*); the book's "more XP per fight" is **open**.

**Combat** (Combat's lane when the work starts; *code* unless marked)
- ESC takes back a move, as Curse; the move prompt gains DONE.
- Globe of Invulnerability stops spells of level 4 and under (Minor Globe 3); Power Word Stun 4d4 / 2d4 / 1d4 rounds
  by the target's HP (none over 90); Delayed Blast Fireball's delay of 0-50 segments leaves a blast square like the
  clouds; Death Spell spends a budget by the targets' levels; Disintegrate and Flesh to Stone a save or die / stone;
  Mass Invisibility skips anyone with a foe beside them. A caster hit before acting gets no CAST (*seen*, Players 132,
  140).
- Raise Dead costs a point of Constitution (*seen*, Player 153).

## 6. To check in DOSBox first (when the work starts)

1. The shield beside a readied mirror at game speed 9 (the Player's request): which message, if any.
2. A Curse .GUY through the import: the byte 0x84 skip, the readied-item pointers, the sheet after.
3. Writing 0x4BE6 (the 3D-view flag) from a script, and 0x4C38's role.
4. How the game ends (no PROGRAM 8).
5. The vault's platinum-to-gem exchange (a script, or the book's error).
6. The ITEMS file's base-item count (128 against Curse's 129, the files the same size).

## Checklist by unit (Curse -> Silver Blades; first pass)

Counts only, from `rcmp250.tsv` (the two rebuilds are written separately, so "changed" often means rewritten, not a
different rule). Read by area in this chat: eclvm, eclmenu, ecltrace (section 4); types, saveload, daxio, gameio,
gdvars, gdconsts, chargen's import (sections 1-3); viewchar's ready, camp, fixmain, temple, classcal, magic, effhndlr,
gametime, money, vault, postcbt (section 5). Not yet read line by line: the rest.

- **effhndlr** (131 in Curse, 108 in Silver Blades): 0 alike in text, 78 changed, 30 new, 53 gone.
- **magic** (116 in Curse, 121 in Silver Blades): 0 alike in text, 102 changed, 19 new, 14 gone.
- **eclvm** (59 in Curse, 60 in Silver Blades): 3 alike in text, 55 changed, 2 new, 1 gone.
- **charhlp** (52 in Curse, 53 in Silver Blades): 0 alike in text, 48 changed, 5 new, 4 gone.
- **cbtacts** (44 in Curse, 32 in Silver Blades): 1 alike in text, 31 changed, 0 new, 12 gone.
- **camp** (30 in Curse, 36 in Silver Blades): 0 alike in text, 29 changed, 7 new, 1 gone.
- **eclmenu** (33 in Curse, 31 in Silver Blades): 1 alike in text, 30 changed, 0 new, 2 gone.
- **viewchar** (27 in Curse, 28 in Silver Blades): 0 alike in text, 25 changed, 3 new, 2 gone.
- **fxengine** (29 in Curse, 29 in Silver Blades): 1 alike in text, 26 changed, 2 new, 2 gone.
- **combatst** (24 in Curse, 22 in Silver Blades): 0 alike in text, 17 changed, 5 new, 7 gone.
- **chargen** (19 in Curse, 21 in Silver Blades): 0 alike in text, 17 changed, 4 new, 2 gone.
- **cbtmap** (23 in Curse, 23 in Silver Blades): 1 alike in text, 21 changed, 1 new, 1 gone.
- **money** (22 in Curse, 21 in Silver Blades): 0 alike in text, 21 changed, 0 new, 1 gone.
- **saveload** (19 in Curse, 17 in Silver Blades): 0 alike in text, 15 changed, 2 new, 4 gone.
- **menucore** (20 in Curse, 19 in Silver Blades): 0 alike in text, 19 changed, 0 new, 1 gone.
- **textrend** (22 in Curse, 22 in Silver Blades): 4 alike in text, 18 changed, 0 new, 0 gone.
- **gametime** (15 in Curse, 15 in Silver Blades): 0 alike in text, 14 changed, 1 new, 1 gone.
- **combat** (13 in Curse, 14 in Silver Blades): 0 alike in text, 11 changed, 3 new, 2 gone.
- **daxio** (19 in Curse, 17 in Silver Blades): 5 alike in text, 11 changed, 1 new, 3 gone.
- **combatai** (15 in Curse, 13 in Silver Blades): 0 alike in text, 13 changed, 0 new, 2 gone.
- **blit** (30 in Curse, 27 in Silver Blades): 15 alike in text, 12 changed, 0 new, 3 gone.
- **view3d** (12 in Curse, 13 in Silver Blades): 0 alike in text, 11 changed, 2 new, 1 gone.
- **explore** (13 in Curse, 13 in Silver Blades): 0 alike in text, 12 changed, 1 new, 1 gone.
- **classcal** (13 in Curse, 13 in Silver Blades): 0 alike in text, 12 changed, 1 new, 1 gone.
- **border** (8 in Curse, 11 in Silver Blades): 0 alike in text, 5 changed, 6 new, 3 gone.
- **postcbt** (12 in Curse, 12 in Silver Blades): 0 alike in text, 11 changed, 1 new, 1 gone.
- **temple** (12 in Curse, 9 in Silver Blades): 0 alike in text, 9 changed, 0 new, 3 gone.
- **gameio** (5 in Curse, 10 in Silver Blades): 0 alike in text, 4 changed, 6 new, 1 gone.
- **ending** (10 in Curse, 0 in Silver Blades): 0 alike in text, 0 changed, 0 new, 10 gone.
- **portrait** (11 in Curse, 10 in Silver Blades): 3 alike in text, 7 changed, 0 new, 1 gone.
- **mouse** (0 in Curse, 8 in Silver Blades): 0 alike in text, 0 changed, 8 new, 0 gone.
- **mapcurs** (4 in Curse, 5 in Silver Blades): 0 alike in text, 1 changed, 4 new, 3 gone.
- **sndload** (0 in Curse, 7 in Silver Blades): 0 alike in text, 0 changed, 7 new, 0 gone.
- **maptiles** (6 in Curse, 6 in Silver Blades): 0 alike in text, 5 changed, 1 new, 1 gone.
- **pathing** (8 in Curse, 7 in Silver Blades): 2 alike in text, 5 changed, 0 new, 1 gone.
- **mapview** (5 in Curse, 4 in Silver Blades): 1 alike in text, 1 changed, 2 new, 3 gone.
- **joystick** (0 in Curse, 6 in Silver Blades): 0 alike in text, 0 changed, 6 new, 0 gone.
- **shop** (5 in Curse, 4 in Silver Blades): 0 alike in text, 4 changed, 0 new, 1 gone.
- **sym8x8** (3 in Curse, 3 in Silver Blades): 0 alike in text, 2 changed, 1 new, 1 gone.
- **intro** (3 in Curse, 4 in Silver Blades): 0 alike in text, 3 changed, 1 new, 0 gone.
- **sounddrv** (8 in Curse, 8 in Silver Blades): 5 alike in text, 3 changed, 0 new, 0 gone.
- **gameinit** (3 in Curse, 2 in Silver Blades): 0 alike in text, 2 changed, 0 new, 1 gone.
- **ecltrace** (2 in Curse, 2 in Silver Blades): 0 alike in text, 1 changed, 1 new, 1 gone.
- **copyprot** (2 in Curse, 2 in Silver Blades): 0 alike in text, 1 changed, 1 new, 1 gone.
- **vault** (0 in Curse, 1 in Silver Blades): 0 alike in text, 0 changed, 1 new, 0 gone.
- **heaperr** (1 in Curse, 1 in Silver Blades): 0 alike in text, 1 changed, 0 new, 0 gone.
- **gameboot** (1 in Curse, 1 in Silver Blades): 0 alike in text, 1 changed, 0 new, 0 gone.
