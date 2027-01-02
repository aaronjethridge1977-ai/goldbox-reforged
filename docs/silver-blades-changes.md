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
- *seen*: the Player lane's DOSBox notes (`docs/strategy/silver-blades.md` Inbox, `silver-blades-plan.md`) and main
  chat 251's six checks (section 6).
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
   **Main chat 252 (started on Jeremy's go, 2026-12-12 07:05):** `content/silverblades/` (game.json, lab only: off
   the launcher, `GBR_GAME=silverblades`; ecl.json: Curse's banks, CLOCK and DIVIDE, the keys 0x2DCB and 0xB203,
   Curse's script rules carried over, the code wheel's off); **0x41 AWARD EXPERIENCE real** (rule award_experience);
   **PROGRAM** runs only 0 and 9 (game.json program_arms; 3 goes on); **DAMAGE's dice** (rule
   damage_rolls_per_member: the member picked first, a roll per member in the whole-party form, per attack before its
   target in the volley). `tools/lab/sbcheck.gd`: all 22 blocks of ECL1-3 decode with no error (GIVE_EXP x40, CALL
   0x2C90 x144, 0xBA03 x6, 0xC01E x2, PROGRAM 0 and 3 once each); a made AWARD over a made party gives 60,000 as
   60,000 / 30,000 (two classes) / 0 (out of play) and 1,000 to the current two-class member as 500; a made 1d100
   whole-party DAMAGE hits each member differently (Curse: the same). *Code* only: **not yet seen in DOSBox** (needs
   item 2 to load a party). Left in item 1: the character window's new cells and the status read (they read the
   record: with item 2), 0x4CFD-0x4CFF's new meanings, LOAD MONSTER's scaling (with item 4's monster records), the
   vault arm, the refresh's clearing of the monster flags, the award's text colour (light green) and case (the font,
   item 4).
   **Main chat 259** (section 15): **the place line's script square and facing** (0x4CFD-0x4CFF; and 0x4BFB no longer
   hides the square: seen, save G in ECL1.32); **PARTY_CHECK's own keys** (code, and a made script over save E's party;
   no save reaches a script that uses them); the refresh's monster flags need nothing in ours; the award's colour and
   case were seen in main 253 (section 7, 3). **Left in item 1:** none (the vault arm was main 256's; LOAD MONSTER's
   scaling Combat 156's).
2. **Saves and the party** (section 3): the 439-byte record (`content/silverblades/record.json`, as Curse's
   `record.json`: every field from 0x1E on moves); the saved game without the script bank (5,469 bytes; Curse 13,149);
   the character files renamed (.WHO, .STF, .SFX; a saved game's CHRDAT<x><n>.SAV keeps its name); VAULT.DAT; the
   67-byte item record (a bundle's chain); the party menu's ADD FROM WHERE? with SECRET and CURSE only, CURSE listing
   Curse's 422-byte .GUY files; **the Curse import** (abilities, levels and XP kept; items, money, memorized spells and
   effects dropped; races renumbered; some known spells cleared; the ranger's and paladin's effects added).
   **Main chat 252, the first part:** `content/silverblades/record.json` (63 fields from the rebuild's TCharRecord,
   offsets worked out by the lab's `data/c252/sbrec/offs.py`, 439 bytes as the shipped files; the races renumbered by a
   new `values` entry in RecordMap), the items' 67-byte stride with a bundle's contents kept after it
   (`GameItem.list_from`, written back by `OriginalSave`), `.STF` / `.SFX`, the save without the script bank
   (game.json save `script_bytes` 0: the square at 0x1401, the names from 0x1415, the block from the cell 0x4BF2), the
   save folder from BLADES.CFG's line 4. `sbcheck.gd` reads all ten of the Player's saves (`sbroot/SAVE`, A-J): each
   slot's set, block and square, and every member's name, race, class, alignment, HP, XP and levels as the bytes say,
   and every item count equal to the record's own (0x160). **Not yet:** entering the game from such a save (main.gd's
   loader: the block loaded afresh from its ECL), saving back, the .WHO files, VAULT.DAT, the party menu's ADD, the
   import; the items' kinds per game (item 4); no bundle in these saves to test the bundle path on.
   **Main chat 253:** the loader (section 7, 1): ours enters New Verdigris from the Player's save E and ECL3.98 from
   save H, the party, square, time and SEARCH as the original's; first DOSBox looks at a whole-party DAMAGE and a
   one-member AWARD EXPERIENCE (section 7, 2-3): the same form. **Saving back** in camp matches the original's files
   byte for byte (section 7, 4; four fixes). REMOVE and ADD SECRET with .WHO files (section 7, 5). Gaps found: section
   7, 6. **Main chat 254:** MOVE as the original's (section 8; the Lead's ruling: match); **the Curse import**
   (section 9: `CurseImport.member`, the conversion as the original's; the load's class rules are item 3; the party
   menu's arm is Combat's); **a new game's start** (section 10). **Main chat 256:** VAULT.DAT with Combat's vault mode
   (section 12): the coins byte for byte, the original's file with an item read and written back byte for byte. **Left:**
   the vault's DEPOSIT in the item menu (Combat's sheet).
3. **The character rules** (section 5): seven spell levels (cleric 6, magic-user 6 and 7, the ranger's druid spells);
   75 memorized slots; the XP table to level 18 (humans' caps 15 and thieves' 18 by the table's end) and the new
   cleric caps (dwarf 8, elf and gnome 7); training free and every eligible class at once; new characters at 200,000
   XP with no money (a thief 2d6 gp); the XP bonus at 16 but clerics' Wisdom at 15; the Ring of Wizardry on 5th-level
   spells; camp FIX's whole new order (it always rests; Heal and the status cures); the temple free; identify 100 gp;
   the difficulty level (camp ALTER, LEVEL).
   **Main chat 255:** the load's class rules (section 11: the Curse import and the Player's saves as the original's, byte
   for byte, seen in DOSBox), training (seen in DOSBox) and the fight's XP bonus (code only). **Main chat 256:** camp FIX,
   the spell table and memorizing's time, the difficulty level's cell (section 12). **Main chat 257:** new characters'
   rules, the XP bonus at Wisdom 15 and the Ring of Wizardry seen, a bundle's scrolls in scribing time (section 13).
   **Main chat 258:** HUMAN CHANGE CLASSES' rules (section 14; seen, byte for byte). **Left:** the screens (Combat's: the
   creator's race order, LEVEL, the SCRIBE list's bundles, the temple (frames in section 14), the change-class menu item).
4. **Data files and pictures** (section 1): one monster file (MON1, its records now 439-byte characters); pictures
   with fixed disks for some ids; the text font from 8X8D5; 32 dungeon combat tiles, no RANDCOM, no overland files;
   SOUND.DAX; the mouse and joystick (input: QoL already in ours).
   **Main chat 258** (section 14): the PIC pictures' fixed disks; monsters from MON1 on every disk, their items 63
   bytes. Item 1's left: the character window's Silver Blades cells done (section 14). **Left:** DUNGCOM's 32 tiles and no
   RANDCOM (Combat's), SOUND.DAX.
5. **Combat** (section 5, last part; Combat's lane): the mirror and gaze rule, the new 6th- and 7th-level spells, the
   ready rules' messages (the Player's *seen* note answered: the hands text flashes for about 0.1 s; section 6).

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
- **Unchanged:** COMSPR, SKY, TITLE, CPIC, CHEAD and CBODY. **ITEMS** keeps its form (a 2-byte header, 128 base
  items of 16 bytes; 2,050 bytes in both) but **not its contents**: 66 of the 128 records are not in Curse's file
  (*files*; section 6, item 6: both games load 128; Curse's table has room for 129).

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
  own saves), money, memorized spells, effects (it looks for .SFX; Curse wrote .FX). **Seen (main 251, section 6
  item 2):** the list skips a file whose byte 0x84 is above 0x7F (Pool's NPC byte, not Curse's 0xF7: in a Curse file
  it falls among the known spells); the readied-item pointers do **not** come over (all zero in memory).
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
  0x4CFF (Curse: the animation request) an offset to the facing shown (*seen*, main 259: section 15). **New:** 0x4BE9 (a third picture-set flag),
  0x4C38 (a flag that holds off redraws and camp's EXIT; set only by a script, and no Silver Blades script does:
  always 0, section 6 item 3), 0x4CF4 the difficulty,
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
  13 uses (main 259, `data/c259/pc259/pcheck.gd`): the race 3 (dwarf) in ECL2.49-51, 2.64, 3.96 (THE DWARF NOTICES), the
  thief's find traps 0x7CA7 in 2.49, 2.64, 3.96-98, the ranger level in 3.80 and 3.82 (section 15).
- **SPELL** searches the memorized slots 0-74 from 0 (Curse 1-101 over its 84) (*code*); *files*: four uses (spells 41
  and 46).
- **DESTROY ITEMS, ROB:** an item is unreadied before it goes (*code*).
- **The character window** (0x7C00 + the cell): the addresses stay while the record behind them moves (race still
  0x7C72); new reads Charisma, max HP, **gems 0x7CC5**, the class levels, current HP 0x7D19; the status read 0x7D00
  gives 1-7 (ok, gone, dead, dying, unconscious, fled, stone; 0 after a failed LOAD CHAR); a write of 1 revives, the
  others do nothing (*code*). *Files*: the Well's gem toll (ECL1.33 0x9B62-0x9CB1, THE WELL REQUESTS GEMS) adds up
  every member's 0x7CC5, takes 100 and writes the rest back: **gems as currency live in the scripts, not the engine**.
- **CALL** (*code* + *files*): 0x2DCB the refresh (Curse 0x2E10; it also clears the monster flags: section 15), 0xB203 the sound
  (Curse 0xB200), 0xC01E the step as Curse; 0x6803 and 0xC018 as Curse (unused in the scripts). Curse's duel keys and
  its fight-alone routine (the mirror duel) are gone.
- **PROGRAM** (*code*): 0 the main menu, 9 camp (EXIT after it only when 0x4C38 is clear); Curse's 8 (the win) and 3
  are gone. *Files*: the scripts use 0 (ECL1.16) and 3 (ECL1.3, the demo): 3 does nothing here. Without PROGRAM 8
  **the game never ends**: the Vault of the Soul's win sets [4CD9] and play goes on (section 6 item 4).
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
- **Answered (the Player's request, 2026-12-10; main 251):** Player 150 saw **no** message when a shield wouldn't
  ready beside a readied mirror (*seen*, the screen polled 30 ms for 4 s). The original prints YOUR HANDS ARE FULL!
  on row 24, but only for about 0.1 s even at game speed 9 (*seen*, three runs; at speed 4 too short to catch):
  section 6 item 1. (The hands text is held back for a QUICK member in a fight, *code*.)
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
  engine** (*code*): the book's 100 platinum for a gem (Manual p.10) is **the vault's script** (ECL1.16 TRADE;
  *seen*: 150 platinum buys 1 gem and costs 150; section 6 item 5).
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

## 6. Checked in DOSBox (main chat 251, 2026-12-12 01:45-02:05)

Main's lab, display :99, its own copy of the GOG folder (`~/gbr/lab/sbroot`, the Player's saves copied in; driven
with `tools/original_player` under `OP_LAB=~/gbr/lab OP_DISPLAY=:99`); frames and scripts in the lab's
`data/c251/sb6/`. Each answer had a second look (another run, or the bytes behind the screen).

1. **The shield beside a readied mirror: YOUR HANDS ARE FULL! is printed** (*seen*). TOMAS (slot E/H party: MIRROR
   and FLAIL readied, SHIELD not), READY on the shield: at game speed 9 row 24 reads YOUR HANDS ARE FULL! in the
   first grab after the key (+0.15, +0.17, +0.21 s; frames `c1s9_00151.png`, `c1s9b_*`, `c1s9c_*`) and is back to
   the item menu by the next (+0.24 to +0.32 s): three runs. At speed 4 (the Player's) three runs, a grab every
   50-100 ms, never caught: the message is there but shorter than the poll. **Player 150's "no message" is a flash.**
   Ours holds the message (a display / text-timing difference to keep or not when Silver Blades' sheet is built).
2. **The Curse import** (*seen*; `.GUY` copies of ALWYN's with only the name and byte 0x84 changed): ADD CHARACTER,
   CURSE lists ZZLO (0x84 = 0x00) and ZZ7F (0x7F), **leaves out ZZHI (0x80) and ZZF7 (0xF7)** (two lists; a member
   already in the party is left out too), so the skip is real: a Curse character whose byte 0x84 (among its known
   spells) has the top bit set can't be imported. **The readied-item pointers do not come over:** the .GUY holds
   non-zero pointers at 0x14D-0x15C; in memory the imported record's items pointer (0x161) and all thirteen readied
   slots (0x165-0x198) are zero, for both ZZLO and ZZ7F. The sheet: AC 10, encumbrance 0, damage 1D2+1 (bare hands),
   no weapon or armour line, only EXIT (no ITEMS); race 6 (human), class 0, HP 64/64 as the file.
3. **0x4BE6 and 0x4C38** (*files* + *seen*): **no Silver Blades script names either** (all 22 blocks: ECL1 3, 16,
   32-34; ECL2 17, 48-52, 64-66, 68; ECL3 80-82, 96-99); every save (C-J; maps 16, 32, 33, 34, 98) and the live town
   hold 0x4BE6 = 1, 0x4C38 = 0; AREA leaves both as they are (it draws the area map in the view window). In the code
   (Talonius' Silver Blades, read only) 0x4BE6 = 0 is the overland interface (the map cursor) and a script WRITE to it
   switches the interface; 0x4C38 is only ever set by a script. Poked to 0 in memory, then camp and EXIT: the
   original draws the overland frame (one wide window, no party list), empty (no overland map ships); back to 1 the
   3D view and the list return; twice. So both are module features: Silver Blades itself never leaves the 3D view.
4. **How the game ends** (*files* + *code*, no play): **it doesn't**. No PROGRAM 8 and no end screen: the Vault of the
   Soul's fight (ECL3.99 0x85E6-0x85F4, 12 iron golems and 6 medusae) won sets [4CD9] 1 and [4CDD] bit 2 (0x8600-
   0x8612), the two spirits' text, the cold gone, a gate in the NW corner (0x88B4, back to the Well's block 33). On
   leaving the town by either of two exits [4CD9] 1 becomes 255 (ECL1.16 0x84F7, 0x9A25); the Well (ECL1.33 0x8E3C -> 0x99B7) gives the
   closing words once (BRAVE WARRIORS, YOU HAVE DEFEATED THE DREADLORD ... ELMINSTER'S CHRONICLES; [4C5F] bit 4), then
   THE WELL HAS NOTHING FURTHER FOR YOU. Play goes on; [4CD9] changes many town events (21 reads in ECL1.16, more in
   ECL2.49-52, 64, 66 and ECL3.96-99). Ours: nothing to add to the engine (the scripts carry it).
5. **The vault's platinum-to-gem exchange is a script** (*files* + *seen*): ECL1.16's vault menu DEPOSIT / WITHDRAW /
   TRADE / EXIT (0x8D41); TRADE (0x8D86-0x8F94) pools every member's platinum (0x7CC3) into [7BAE], keeping each
   member's share in [7BC2+], prints 'WE WILL GIVE YOU 1 GEM FOR EVERY 100 PLATINUM YOU GIVE US.' and YOU CAN TRADE n
   (the pool rounded down to the hundred), takes a number (under 100 made 100; over the pool refused), gives
   amount div 100 gems as a treasure (TREASURE then COMBAT, with [4CF5] 255: no XP for them), takes **the whole amount
   entered** from the pool and hands the rest back member by member in order. Seen at the Vault (7,9), slot E (2,095
   platinum: VALA 1,095, DURGIN 1,000): TRADE 200 -> GEMS 2, prompt 1,800; TRADE 150 -> **GEMS 1**, prompt 1,700, and
   [7BAE] = 1,745 in memory (VALA's 1,095 and DURGIN's 650 in [7BC2+]): **150 bought one gem and cost 150** (the odd
   50 lost; the script's rule). The book's line is right; the engine needs nothing new.
6. **ITEMS** (*files* + *seen*): both games' ITEMS are 2,050 bytes = a 2-byte header (0x0076 in both) and **128
   records** of 16. Curse's table is 129 entries and Silver Blades' 128, and both code reads ask for 129 records: the
   file ends one short, so the last of Curse's entries is never filled and Silver Blades' read stops at the file's
   end. In DOSBox Silver Blades' 128 records sit whole at DS:0x7524 and the 16 bytes after them are zero (two starts).
   **The table is not Curse's:** 55 records the same and in place, 7 moved, 66 not in Curse's file (section 1
   corrected). Ours loads ITEMS per game as data: Silver Blades' own file, 128 records.

## 7. Ours against DOSBox (main chat 253, 2026-12-12 11:14-11:44)

Main's lab as section 6 (frames in `data/c253/sb6/`); ours windowed on Xvfb :93 from a copy of the same folder
(`sb6/sbwin.sh <checkout> <keys>`, `GBR_GAME=silverblades`). Ours' rolls not seeded to the original's: the forms are
compared, not the numbers.

1. **A save without the script bank loads** (*seen*, both): slot E (ECL1.16 at 14,7) in both at **14,7 N 11:28 SEARCH**,
   the same seven members with the same AC and HP (the original's party menu and its screen after BEGIN ADVENTURING;
   ours' screen, `ours/e1.png`); slot H (ECL3.98 at 2,9) likewise, 15:47. Ours: `load_original_save` reads the square and the
   interface bytes from `OriginalSave.pos_at()`, takes the block from the cell 0x4BF2 and loads it afresh from its ECL
   (game.json `view_from_flag`, `load_init_waits` as Curse's); the text font from 8X8D5 block 201 (game.json `font_file`).
   The original's load ends at the party menu; ours' (from its start menu) goes straight to the walk screen, as for Curse.
2. **A whole-party DAMAGE with saves** (*seen* + *code*): ECL3.98's four statues (10,8; READ, 0xAD63 DAMAGE 192, 4,
   6: 0x80 + 0x40, each member rolls 4d6 and saves vs type 0, a save takes none). The original (`dm1_00427.png`,
   `dm2_00307.png`): THE RUNES ERUPT INTO A FIERCE EXPLOSION., PRESS ENTER; then the hit members only, white, from row
   18 (KELVAN 15, TOMAS 13, ALWYN 17: four saved), the HP of the hit members redrawn yellow, PRESS ENTER. Ours
   (`ours/h3.png`, `h4.png`): the same text, rows, colours and pages (NESSA 11, TOMAS 9: other rolls). Second look:
   the rebuild's EclDamage (Talonius' Silver Blades eclvm.pas, read only): the area form rolls per member, as ours'
   rule damage_rolls_per_member. **Not yet seen:** the original prints KELVAN's 38-character line, then a blank row 19:
   a line that fills the box leaves an empty row (ours' printer rule for Pool and Curse; not caught in ours' run).
3. **AWARD EXPERIENCE, one member** (*seen*): ECL3.98's trap (10,2, SEARCH on: YOU HAVE FOUND A TRAP. DISARM, DURGIN,
   THE TRAP IS DISARMED., then 0xAC79 GIVE_EXP 0, 1,000). The original (`aw2_00380.png`): CONGRATULATIONS DURGIN GAINS
   EXPERIENCE! in light green, capitals (the font has no lower case), rows 17-18, no key asked: the menu is back by the
   first grab (+0.38 s; the rebuild's PauseOnly is the game delay). DURGIN's VIEW: 939,915 (the save) -> **940,415**
   (1,000 over two classes). Ours (`ours/t4.png`, `t5.png`, tpseed 11111111 for the trap's find and disarm): the same
   text, colour, rows, DURGIN lit, the menu back at once. The whole-party form (mode 1: CONGRATULATIONS THE PARTY GAINS
   EXPERIENCE!) is the same routine; not yet seen.
4. **Saving back** (*seen* + *files*): the Player's saves E and H loaded in the original, ENCAMP, SAVE into slot A
   (the lab's SAVE folder backed up and put back; the original's files in `sb6/origA/`, `origAH/`); ours the same
   through its camp (`sb6/sbwin.sh`) and `tools/lab/sbload.gd load=E save=A`. **Byte for byte the same**: SAVGAMA.DAT
   and every member's .SAV, .STF and .SFX, but for the item and effect pointers ours zeroes (the original rebuilds
   them, as in Pool and Curse) and the leftover memory after the names' strings (an empty eighth slot's too). Fixed on
   the way (*seen*, code change): the readied byte 52 kept as the record holds it (VALA's 128; ours wrote 1); Silver
   Blades' racial effects (`racial_effects`: ours added Pool's 90 to DURGIN); the camp-save counter 0x4A3C counted
   (E's 394 saved as 395; the rebuild's rule-book question at 30 is not in the GOG copy: no question at 395); 0x1406
   the state the last load read (2), in the 3D view too (`save` `prev_state_3d`). The original's camp runs the
   area's on-rest entry on the way in (ECL3.98 0x9977 sets 0x6DD2-0x6DD3, 96 and 30 at VETERAN): ours' camp too.
5. **REMOVE and ADD SECRET** (*seen*): slot A (before the adventure: both open at the party menu). The original's
   REMOVE asks PICK CHARACTER SELECT EXIT, then writes <NAME>.WHO (439 bytes) with .STF and .SFX when the member has
   items and effects, no question when no file of that name exists; ADD CHARACTER TO PARTY asks ADD FROM WHERE? SECRET
   CURSE EXIT; SECRET lists the .WHO files (row 2, ADD A CHARACTER: ADD EXIT); adding leaves the files (a game's save
   deletes them). Ours (game.json `char_file` WHO, `party_add` SECRET; `sb6/ours/p2-p7.png`): REMOVE writes GARRET.WHO,
   **the same 439 bytes** as the original's REMOVE of GARRET but for the next-member pointer (0x19D-0x1A0, memory);
   ADD SECRET lists and adds him. Ours offers no CURSE yet (the import, item 2) and asks no PICK CHARACTER (below).
6. **Gaps found (all display or input, new area; not fixed yet):**
   - **The frame:** the original draws Silver Blades' own frame (blue and grey rules, gold-and-blue columns round the
     view); ours draws Pool's rope (game.json has no `frame` for Silver Blades yet; Curse's comes from START.EXE's
     glyph tables). Item 4. Main chat 254 (read for Combat, whose file GameScreen is; Talonius' Silver Blades border.pas and
     sym8x8.pas, read only): no glyph table: fixed symbols from 8X8D<disk> block 202 (symbol 256 its first frame): the bar
     311 across every rule and frame row (joints too), a vertical run 308 at its top end, 309 between, 310 at its bottom
     end (the window's sides, the view's rule at column 16, rows 1-15); the view's inner box 315 across rows 2 and 14
     (columns 2-14), its sides 312, 313, 314 (rows 3, 4-12, 13); the walking screen draws the sides and bottom and the
     rule at row 16 over a window frame (top and bottom rows the bar); colour 13 clear.
   - **The view's sky and floor:** the town's sky has clouds and the floor is grey cobbles (town and ECL3.98); ours
     draws a flat sky colour and a brown floor. Item 4 (the pictures). **Fixed, main chat 254:** Silver Blades' backdrop is Curse's (SKY.DAX 250-252;
     Talonius' Silver Blades view3d.pas DrawBackdrop, read only): game.json `backdrop`, and START.EXE's sky colours (Curse's
     16 values, at image offset 0xE8C8; the data segment found by `start_exe creation anchor_bytes`, CreationRules.load_ds,
     as Silver Blades' race names run Elf first). Ours' 88x88 view at save E's 14,7 N, 14,7 W and 13,7 W against the
     original's frames (`data/c254/mv254/o_Right.png`, `o2_Left.png`, `o2_Up.png`; ours `data/c254/sky254/ours/`): 0 pixels differ.
   - **The place line:** the original prints `14,7 N 11:28 SEARCH` on row 15; ours with its mini-map up moves SEARCH a row
     up (P78's QoL, Pool's and Curse's too: not Silver Blades' own).
   - **MOVE (input):** the original's walk menu is MOVE AREA CAST VIEW ENCAMP SEARCH LOOK; the arrows there change the
     current member, and only after MOVE do they step (the menu then EXIT; E leaves move mode) (Talonius' Silver Blades
     explore.pas MapMainMenu, read only; seen: `mv.py` presses M before stepping). Ours walks on the arrows, no MOVE.
     Put to the Lead (board): match it or keep ours' arrows. **Fixed, main chat 254** (the Lead 18:35: match): see item 8.
   - **The party menu:** Silver Blades boxes the function list and lights a whole line; REMOVE asks PICK CHARACTER
     SELECT EXIT (Talonius' Silver Blades viewchar.pas, read only; Curse has no such question); ours draws Pool's and
     Curse's list (first letters lit) and removes the current member at once. Combat's file (party_menu.gd).
   - **The character sheet (VIEW):** Silver Blades' layout (STATUS:OKAY on the name's row, HIT POINTS, EXPERIENCE on the
     right, the abilities in a box, ENCUMBRANCE, MOVEMENT, DAMAGE, the readied items; ITEMS EXIT) differs from ours'
     Curse sheet. Item 3 or 4.

## 8. MOVE (main chat 254, 2026-12-12 18:38-18:46)

**The original** (DOSBox, main's lab, save E at 14,7 N; frames `data/c254/mv254/o_<key>.png`, `o2_<key>.png`; the
second look: Talonius' Silver Blades explore.pas MapMainMenu, menucore.pas MenuHorizontal, viewchar.pas
SelectPrevNextChar, read only, which read the same): the walking menu MOVE AREA CAST VIEW ENCAMP SEARCH LOOK, MOVE lit
after a load; **Left / Right** move the lit word, wrapping (Right Right: CAST; Left x3 from there: LOOK); **Up** lights
the member above (from GARRET: DURGIN), **Down** the one below (from DURGIN: GARRET); **Home** and **End** light the
first member; ',' and '.' nothing. **M**: row 24 becomes EXIT (white), the party and text as they were; then Left turns
(14,7 W), Up steps (13,7 W, 11:28 -> 11:38), Down turns round (E); Home and S do nothing (SEARCH stays); **E** or
**Enter** gives the menu back with MOVE lit (the accelerator set the menu's choice to MOVE). Move mode is the game's
(GDVars.moveMode): only a loaded game clears it (the game loop, once before its walking loop); a NEW_ECL, a fight
(EclCombat keeps it) and a script's menu keep it (*code*; not yet seen across a block change).
**Ours** (game.json `move_mode`, `menus.walk_enter_takes_lit`; main.gd `_walk_menu_words`, `_move_menu_key`): the
same keys on the same frames (`mv254/ours/s06-s24.png`, the place line `mv254/ours_place.png`: 14,7 N, W, 13,7 W
11:38, E, then unchanged through Home and S). Ours' own M (the mini-map, a QoL) works only in move mode, where the
original has no M.

## 9. The Curse import (main chat 254, 2026-12-12 18:47-19:00)

**The original** (DOSBox, main's lab, a fresh start: ADD CHARACTER TO PARTY, CURSE, party A's six .GUY files ALWYN,
DURGIN, FAELAR, GARRET, NESSA, TOMAS; SAVE CURRENT GAME J; files in `data/c254/imp254/orig/`, the lab's SAVE folder
put back after): the list as section 6 (ZZF7 and ZZHI not listed); after the sixth the list closes; the party list
shows AC 10 (no items) and HP 64 49 42 90 50 49; six 439-byte CHRDATJ<n>.SAV and **no** .STF or .SFX (no items, no
racial effects: DURGIN the dwarf has none). A paladin and a ranger made in the lab from GARRET's file (`imp254/ZZPAL.GUY`,
`ZZRNG.GUY`, `orig2/`): .SFX with one record each, effect 8 (Protection from Evil) and 105 (the ranger's damage bonus),
no time, power 255; the paladin's Cure Disease byte 0x6D = 1. Second look: the rebuild's LoadChar (Talonius' Silver
Blades saveload.pas, read only) reads the same rule.
**Ours** (`scripts/game/curse_import.gd` `CurseImport.member(path, place)`, `content/silverblades/curse_import.json`:
the copy table from the two records' layouts, the seven known spells cleared, the races renumbered, Strength cut to the
Players Handbook's racial maximum, the class effects; lab `tools/lab/sbimport.gd`, `imp254/cmp.py`): the converted
record equals the original's saved one in every byte the import copies; after the load's work (ours' recalculate:
THAC0, AC, damage, movement; the record's THAC0 / AC cache refreshed as the original's, not kept as a save's)
**GARRET, FAELAR, TOMAS and both lab files' effects are byte for byte the original's** (but the memory pointers).
game.json's party_add lists CURSE; ADD on it needs the party menu's arm (Combat's file; asked on the board).
**Gaps (new area, the character rules, item 3):** the original's every character load ends with its class rules
(RecalcStats, RecalcClassStats: Silver Blades' own tables), which ours doesn't have yet: DURGIN's saves (Curse's 14 10
10 12 11 -> 10 7 5 9 6) and thief skills (116 118 121 116 102 76 134 0 -> 70 72 75 70 56 30 88 40); spells per day
(ALWYN's third cleric level 4 -> 3, NESSA's magic-user 8 8 6 -> 4 4 3); a paladin's and a ranger's known spells and
spells per day at level 9; the class mask worked out from the class. **Open (item 4):** which bytes Silver Blades draws
as the portrait: Curse's portrait (0x13F-0x140) lands at 0x151-0x152, and ours' record.json maps the engine's portrait to
0x153 (the rebuild's name there; Curse's icon bytes land there); the Player's KELVAN has 5, 1 at 0x153.

**Item 3's tables in START.EXE** (main chat 254, 19:40; the unpacked image `data/c254/cr254/start_sb.bin`, image
offsets, which are the data-segment offsets game.json's start_exe uses for Silver Blades; found by Curse's tables'
bytes, `cr254/tfind.py`; the shapes from Talonius' Silver Blades classcal.pas and gdconsts.pas, read only; seven classes,
no monk): **THAC0** (as 60 - THAC0) 0x12A2C, 7 classes x levels 0-18 (19 bytes; the fighter's 39 40 40 42 ... 57); the 8
bytes after it (0, 2, 16, 8, 64, 64, 1, 4) are likely the class bits (not checked); **thief skills** 0x12AD6, levels 1-18 x 8 (level 18: 130 99 99 99
99 55 100 85), then 6 race rows in Silver Blades' race order (elf, half-elf, dwarf, gnome, halfling, half-orc; signed),
then Dexterity 9-19 x 5 (signed; ends 0x12BCD); **Constitution hit points** 0x12E75 (Curse's 23 bytes, equal);
**experience and spells per day** 0x12E8C, a 187-byte block a class: 17 levels' (2-18) 32-bit XP, then 17 x 7 spell
levels' slots gained (ends 0x133A9; the druid's all -1); **gold** 0x133A9 (as Curse's start); **saves** 0x133B7, 7 classes x
levels 1-18 x 5 (ends 0x1362D; the magic-user's level 18: 10 7 5 9 6). Curse's 0x4174 class minimums at 0x12D65 and
alignments at 0x12DCB are equal. **The rules the load runs** (classcal.pas, read only): the best THAC0 over the current
classes; saves the lowest over the current classes, then the last class's earlier level, the Constitution bonus to
the first save (19+; with a dwarf's or halfling's ring-type item, 4-18 too); thief skills from base + race (0 when the race
takes it below 0) + Dexterity for the first five; cleric slots summed over levels 2..level with Wisdom's bonus spells and
levels 6 and 7 cleared below 17 and 18; magic-user levels 6 and 7 cleared below Intelligence 12 and 14; attacks 3 / 4 at
fighter and paladin 7 / 13, ranger 8 / 15; the class bits from current and earlier classes. Next: ClassTables reading
these shapes (game.json training / class_change sizes), then DURGIN, ALWYN and NESSA against section 9's bytes.

## 10. A new game's start (main chat 254, 2026-12-12 18:59-19:06)

**The original** (DOSBox, main's lab, a fresh start, ADD CURSE ALWYN, BEGIN ADVENTURING; frames `data/c254/ng254/ng*_*.png`):
PICTURE 119 (the valley) across the whole top, the party list hidden, then ECL2.17's four texts, each with PRESS
<ENTER>/<RETURN> TO CONTINUE (the script's PRESS BUTTON OR RETURN TO CONTINUE., as Curse's), then New Verdigris (ECL1.16) at
**3,3 S 00:00** with Priam's 'GREETINGS, ... (`ng5_*.png`). A fresh party's SAVE J (`imp254/orig/SAVGAMJ.DAT`): disk 1,
block 0, 7,13 facing north, the difficulty cell 2 (VETERAN). Second look: Talonius' Silver Blades eclvm.pas GameLoop
(no block in the cell: block 17, disk 2) and gameinit.pas InitializeGame (7,13 north, difficulty 2), read only.
**Ours** (game.json `new_game`: ECL2 block 17 at 7,13 N, `cells` 0x4AF4 = 2): the same four texts on the same rows, then
3,3 S 00:00 and Priam's pages (`ng254/ours/n5-n9.png`, `cmp_n5.png`). **Fixed on the way (code change):** a start block
that loads no area map had the next redraw enter the shown map's block over its first PRESS menu (ours went straight
to New Verdigris): `_new_game` now keeps the shown map as the block's (Pool's and Curse's start blocks load their own).
**Gap (display, new area, item 4):** PICTURE 119 is a full-width picture in the original; ours draws an empty view with
the party list and a place line (8,8 N) under it (ours' full-width pictures are Curse's overland's, CurseOverland).

## 11. Item 3, the character rules (main chat 255, 2026-12-13 08:20-09:10)

**The load's class rules** (Silver Blades' RecalcClassStats, run by every character load and by ADD; Talonius' Silver
Blades classcal.pas and saveload.pas LoadChar, read only): `scripts/game/silver_rules.gd` from the tables of section 9
(`ClassTables._load_rules`, game.json `class_rules`: the shapes and START.EXE offsets, the record's offsets, the spell
list's list and level from the 16-byte entries at 0x122CD after the 117 names of 35 bytes at 0x112CE). Run by
`CurseImport.member` (with a game path, else the folder ClassTables' shared tables came from: Combat 154's ADD arm), by the loader for a Silver Blades save (main.gd; the save's THAC0 and movement
cache kept as chat 253's loader: the load word moved 0x1AA in 24 of 63 members, while the original's own load kept B's),
and by `CurseTraining.recalc` when the game has class_rules. Pool's and Curse's paths don't read it.
- **Measured** (`tools/lab/sbimport.gd`, lab `data/c255/imp254/run.sh`, `cmp.py`, `cmp2.py`): party A's six imports and the
  lab paladin and ranger equal the original's saves after ADD, CURSE **byte for byte** (but the memory pointers): DURGIN's
  saves 10 7 5 9 6 and thief skills 70 72 75 70 56 30 88 40, ALWYN's third cleric level 3, NESSA's magic-user 4 4 3, the
  paladin's and ranger's slots, saves, class mask and known spells (the paladin cleric 1-8, the ranger magic-user 9-21 and
  druid 77-80).
- **The Player's saves A-J** (63 members; lab `data/c255/sbl255/`, `sbl255/sbrecalc.gd`, `sbl255/cmp.py`): 62
  unchanged; save B's ALWYN (Wisdom 17, saved with a stale 3 third-level slots) becomes 4. **Seen in DOSBox:** the original
  loads B and saves it as J with 4 at 0x134 and every other byte of the six as before (`sbl255/origBJ/`; the second look:
  saves C, D, F hold 4 with the same Wisdom; the lab's SAVE folder put back, `diff -r` clean). No item file changed.
- **The saves' odd row** (*code* and *seen*): after the class loop the original takes the last class (the thief) once more
  at its earlier level; a thief who never changed class has earlier level 0, and row 0 of the 1-based table is the
  magic-user's level 18 (10 7 5 9 6). Every Silver Blades thief so saves at least that well; DURGIN's bytes show it.
  Ours matches (asked on the board: list it in docs/original-bugs.md as fixed by default, or keep it).
- The poison save's Constitution change only with a readied special-6 item (no race test, unlike Curse's), added as
  the original's; the 19+ bonus as Curse's. The Ring of Wizardry doubles the 5th-level magic-user slots.

**The fight's XP bonus** (*code* only; Talonius' Silver Blades postcbt.pas AwardExperience): a cleric's 10% at Wisdom 15
(Curse 16), paladins and rangers as Curse's (game.json `xp_bonus_cleric_over` 14, `xp_bonus_paladin_ranger`). Not seen:
every cleric in the Player's saves has Wisdom 16 or 17, and save H's square (ECL3.98) gives no fight on a rest (a made
Wisdom 15 TOMAS was tried, `sbl255/`); ours' Silver Blades fights wait for Combat.

**Training** (`SilverRules.plan` / `train`, by PartyMember's training_plan and train when the game has class_rules;
Talonius' Silver Blades chargen.pas TrainingMenu and RollFirstLevelHp, read only): free (no 1,000 gp); every class whose
next level the experience reaches trains at once (Curse: the dearest only), the experience cut to one under the level
after next as Curse's (the dearest-class pass reads the last class's level, as Curse's); the race caps in game.json
class_rules `caps` (dwarf fighter 9 / 8 at STR 17 / 7 below, dwarf cleric 8 on; elf fighter 7 / 6 / 5, magic-user 11 /
10 at INT 17 / 9 below, cleric 7 on; gnome fighter 6 / 5 below STR 18, cleric 7 on; half-elf cleric 5, fighter and
ranger 8 / 7 / 6, magic-user 8 / 7 / 6; halfling fighter 6 / 5 / 4; humans none); levels to 18; then the class rules,
an earlier ranger's or paladin's effect given back, the spell pick for a new magic-user level or a ranger past 8, and
the hit points (each trained class below its fixed level, START.EXE 0x12AC9: the better of two rolls of its dice, 0xE7D0
dice at level 1 and 0xE7D7 sides, and its dice times the Constitution bonus; else its fixed gain in place of the sum;
over the class count; byte sums as the original's).
- **Seen in DOSBox** (lab `data/c255/sbl255/tr/`: save E made with DURGIN, dwarf fighter 8 / thief 13, STR 18/00, XP
  3,000,000, `made_E7.SAV`; New Verdigris' hall at 7,6, mask 127): DURGIN WILL BECOME: A LEVEL 9 FIGHTER AND A LEVEL 14
  THIEF (`become.png`); after YES and SAVE J the record equals ours' trained one byte for byte (XP 1,750,000, levels,
  thief skills 110 97 100 99 93 40 89 65, HP 32/59, rolled 44, no coins taken) but the attack level (0xE6: the original's
  load made it 8 from the made fighter level, ours' loader keeps the save's 9; an honest save holds the same). Second
  look: the rebuild's TrainingMenu. The lab's SAVE folder put back (`diff -r` clean).

**Next in item 3:** new characters at 200,000 XP with no money (a thief 2d6 gp); camp FIX's new order; the temple free;
identify 100 gp; the difficulty level (camp ALTER, LEVEL); memorizing's times; the Ring of Wizardry seen.

## 12. The vault, camp FIX, memorizing, the difficulty level (main chat 256, 2026-12-13 12:50-13:35)

**The vault** (item 2; ecl_vm.gd State.VAULT, main.gd `_open_vault` / `_close_vault`, game.json `vault`; Combat 154's
`TreasureScreen.open_vault`): ECL1.16's DEPOSIT / WITHDRAW write [4AFC] 1 and run COMBAT with no monsters; ours opens the
vault over the script's picture with the place line and SEARCH ("7,9 S 12:58 SEARCH", as the original's), the save
folder's VAULT.DAT read (seven 32-bit coins: copper, silver, electrum, gold, platinum, gems, jewelry; then 67-byte items,
a bundle's contents after it) and written whole at EXIT. **Seen in DOSBox** (lab `data/c256/vlt/`: from save E's 14,7 to
7,9): POOL put 1,000 platinum in (160,886 -> 161,886) and EXIT wrote 28 bytes; ours the same bytes (`ours2/`). GARRET's
MAGE SCROLL deposited in the original (95 bytes, `o_vault2.dat`); that file read and written back by ours byte for byte
(`ours4/`). Second look: Talonius' Silver Blades vault.pas PoolVault (read only). **Differences** (docs/known-differences.md,
Silver Blades): the item menu's DEPOSIT (ours DROP with the "gone forever" question), the TAKE ITEMS list's LOOT title
and the inverse light, the coin list's order (JEWELRY first; game.json `coin_list_high_first` for Combat to read) and
SELECT EXIT (game.json `coin_menu`). The frame is item 4's.

**Camp FIX** (`scripts/game/camp_fix.gd`, game.json `camp_rest` fix "silverblades"; Talonius' Silver Blades camp.pas
CampFixMenu and fxengine.pas RestoreHitPoints, read only): section 5's order. **Seen in DOSBox** (lab `data/c256/fix/`):
save E's FIX at 14,7 rests 11:28 -> 09:13 (1,305 minutes: ALWYN's slots alone, 480 + 8 x 15 + 5 x 60 + 3 x 75 + 2 x 90; the
budget's ratio is 1, so the uncleared start, 14 in Curse, isn't measured), every member at full, TOMAS (0 HP, UNCONSCIOUS)
woken OKAY (Silver Blades' heal wakes outside a fight; Curse's C15 keeps him down); no messages. Ours the same (`ours1/`).
Not seen: the status cures and the second rest (no one in the saves needs one); the second rest is the camp screen's
(Combat's: `CampFix.second_minutes`, `cure_after`).

**The spell table and memorizing** (`scripts/formats/spell_table.gd` name_size; game.json `spell_table`): ours read Silver
Blades' START.EXE with Pool's sizes (56 names of 41 bytes), so every Silver Blades spell's level and class were wrong.
Now 117 names of 35 bytes from Bless (0x112CE), 117 entries; the class byte 0 cleric, 1 druid, 3 magic-user, 4 special.
Memorizing's time is Curse's (4 hours, 6 with a 3rd-level spell or higher, 15 minutes a level) but a level-0 spell being
memorized counts 1 (`memorize_min_level`; camp.pas CampSpellPrepTime). **Seen in DOSBox:** save E after the FIX, ALWYN
memorizing FIND TRAPS and CAUSE BLINDNESS (the list opens with the light on FIND TRAPS): REST TIME 00:07:15; ours'
learn_minutes 435 (`fix/memt.gd`). Party A's imports and saves A-J unchanged. Not done: a scroll bundle's scrolls counted
in scribing time (no bundle in the saves); the original's sums are bytes.

**The difficulty level** (game.json `difficulty`; camp.pas CampDifficultyMenu, gameinit.pas, eclvm.pas EclLoadMonster):
the cell 0x4CF4, 0 NOVICE to 4 CHAMPION, a new game sets 2 (new_game cells). **Seen in DOSBox:** save E's ALTER offers ORDER
DROP SPEED ICON LEVEL EXIT; LEVEL opens on VETERAN (the cell 2); SQUIRE sets 1, CHAMPION 4, VETERAN 2. A monster load
scales a hostile monster's current and maximum hit points by (level + 2) div 4 (at least 1): ours' LOAD_MON rows carry the
level as a fourth value; the scaling and the LEVEL menu are Combat's.

**Next in item 3:** new characters (CreateCharacterMenu: 200,000 XP, two classes 100,000, three 66,667; no platinum, a
thief 2d6 gold; a cleric's two first-level slots and the level-1 cleric spells, a magic-user's 11, 18, 19, 21; the ages'
ability changes; then the free training): main's rules as CurseCreation's (a `chargen` rules "silverblades"), the
creator is Combat's; the temple free and identify 100 gp (Combat's screens); the Ring of Wizardry seen; the XP bonus at
Wisdom 15 seen in a fight (not yet: save E's camp at 14,7 rested 27 days with no wanderer; `fix/party.py` pokes a
member's Wisdom: ALWYN 14 and TOMAS 15, then a fight both survive, TOMAS should gain 10% more; ECL1.16's on-rest
handler 9D0D writes [6DD2] / [6DD3] 50 / 48 when [4A2C] is 1 and its interruption handler 9D4A brings the red-robed
assassins, but with [4A2C] set by `sb6/cell.py` before ENCAMP and REST, two days brought none: those cells' meaning and
when the handler runs are still to read, gametime.pas CampRest's restSafeTime / restInterruptPct).
**The creation tables** (found by main chat 256 in the unpacked START.EXE, `data/c254/cr254/start_sb.bin`, each once;
their shapes from the rebuild's gdconsts.pas, read only): race names 0xEB91 (9-byte strings: Tribble, Elf, Half-Elf,
Dwarf, Gnome, Halfling, Human, Monster), class names 0xE9AB, alignments 0xEBD9, race limits 0x12BCD (races 1-6 from Elf,
16 bytes each as Curse's), race classes 0x12C2D (14 bytes a race: count, classes), starting ages 0x12C81 (race 1-6 x 7
classes x 4), age marks 0x12D29 (5 words a race), class minimums 0x12D65 (17 x 6), class alignments 0x12DCB (17 x 10),
the Constitution bonus 0x12E75 (3-25), starting money dice 0x133A9 (7 x 2), class masks 0x12AB2, the hit-point roll mask
0x12AB9, the icon colours 0x12AD0. The race numbers differ from the engine's (Silver Blades 1 Elf ... 6 Human; Curse's
Pool order): the creator needs a mapping, as the import's (section 9).

## 13. New characters, the XP bonus, the Ring of Wizardry, scroll bundles (main chat 257, 2026-12-13 17:37-18:25)

**CREATE NEW CHARACTER's rules** (`scripts/game/silver_creation.gd`, reached through CurseCreation when game.json
`chargen` rules is "silverblades"; Talonius' Silver Blades chargen.pas CreateCharacterMenu, RollFirstLevelHp and
TrainingMenu's new-character pass, read only): the experience 200,000 (two classes 100,000; three, and the magic-user /
thief, 66,667); no platinum and no gold dice, a thief class 2d6 gold; a cleric knows every first-level cleric spell (the
spell list's), a magic-user 11, 18, 19 and 21 and, when a training pass leaves it at level 6, 7, 8 or 9, that level's
list (`auto_spells`; levels 2-5 and 10+ learn nothing); ages, abilities and limits from START.EXE by Silver Blades' race
numbers (CreationRules.table_race with `race_tables`; the tables' offsets one row before race 1; race names 9 bytes; the
record keeps the engine's race, the save renumbers it); a multi-class's age the most its class could roll; the first
level's hit points by SilverRules (every class, over the class count), then the free training (SilverRules.plan with no
experience cut, every ready class a level a pass, the hit points each level); the racial effects in the creator's
order (`racial_order`: a dwarf 47, 26, 97; a load keeps the file's); SetDefaultIcon's head and body (`default_icon`:
male medium 5, small 0, female 9 / 7; the body by the first class held of cleric 23, ranger 1, paladin and fighter 24,
magic-user 29, else 5); the attack level (0xE6) as RecalcStats (the highest fighter, ranger or paladin level, else 1;
set by the creation only: the original's ADD CURSE keeps GARRET's 9 at fighter level 10, save J). The racial ability
adjustments never apply in the original (the race loop's counter is left at 6, the human), as Pool's bug 20; ours fixes
it with ORIGINAL'S BUGS off as Pool's and Curse's. record.json: 0x153-0x154 are the combat icon's head and body (no
portrait: Silver Blades' sheet draws none; the guess of section 9 dropped), so chargen portraits false.
**Seen in DOSBox** (lab `data/c257/cr`): the original's race list (ELF HALF-ELF DWARF GNOME HALFLING HUMAN); a human
fighter (ZZF: level 8, 200,000), a dwarf fighter / thief (ZZD: 7 / 8, 100,000, age 60, 10 gold) and a half-elf cleric /
fighter / magic-user (ZZH: 5 / 6 / 6, 66,667, age 48) created and saved (.WHO, .SFX); against ours' rolls (`cr/run.sh`,
`sbcr.gd`, `dump.py`) every field the dice don't decide is equal: XP, levels, highest level, saves (the thief's row-0
bug too: 10 7 5 9 6), base THAC0, attack level, class mask, attacks, thief skills (same Dexterity), known spells (ZZH's
34, the level-6 list among them), the cleric slots with the same Wisdom (5 4 1), the magic-user's (4 2 2), icon size,
order number 10, the icon colours, the .SFX's order (but the list pointers, which ours zeroes as for every save).
Abilities, hit points, the random icon id and the coins follow the dice. Saves A-J through the loader unchanged
(`sbl257out` = `sbl256out`), the Curse import's six still SAME.
**The XP bonus at Wisdom 15** (*seen*, no change): with [4A2C] set through game address 0x4C2C (the lab's `cell.py`
takes Silver Blades' game addresses, base 0x4B00: chat 256 had poked 0x4A2C, outside the flags, so no rest was ever
interrupted), ENCAMP runs ECL1.16's 9D0D (restSafeTime 50 ticks, 48%: zone1 0x5A4 / 0x5A6, the ECL's 0x6DD2 / 0x6DD3);
save E after FIX with ALWYN's Wisdom 14 and TOMAS's 15: the rest was interrupted at 21:43, RED ROBED ASSASSINS, won:
2,990 each; TOMAS 3,289, ALWYN 2,990 (GARRET, VALA and NESSA 3,289 too; KELVAN, ranger with Wisdom 14, 2,990). Ours'
gain_experience gives the same (xp_bonus_cleric_over 14).
**The Ring of Wizardry** (*seen* in the original's own saves, no change): save E's and H's NESSA carry a readied item
of special 0x81; the original's saved magic-user slots read 8 at 5th level (MU 14) and 10 (MU 15), double the table's;
ours' class rules give the same bytes.
**Scroll bundles in scribing time** (code change): JOIN on NESSA's mage scrolls made a BUNDLE OF 3 SCROLLS (kind 73,
count 3, its three scrolls after it in the .STF); SCRIBE lists the bundle's spells and refuses known ones ("You
already know that spell", gone at the redraw); DISINTEGRATE and DELAYED BLAST FIREBALL marked: REST TIME 00:09:15 =
6 h + (6 + 7) x 15. Saved in camp (the marks kept; the camp clears them on entering and leaving): ours' scribe_pending
now reads a bundle's scrolls: 555 minutes (`cr/scrt.gd`, `cr/bund/`). **Spending** (code change; magic.pas
RemoveSpellFromScroll, gametime.pas CheckScribeDone, read only): scribe_next takes the bundle's first marked spell and
empties it from the first scroll holding it, whose count word (byte 47: 102 three spells, 100 one; game.json
`scroll_count`) drops, the scroll leaving the bundle below 100 and a bundle of one becoming that scroll. Silver Blades
tells a scroll by its kind (`scroll_types` 39, 40, 73: its ITEMS gives scrolls slot 10, so ours never took its single
scrolls for scrolls); `knows` / `learn_spell` read its 117 known bytes from 0x71. **Seen:** the bundle save loaded,
the two spells marked again (the camp clears marks on entering and leaving), rested 22:50 -> 08:05, saved (`cr/bund2/`):
NESSA's .STF equals ours' after the same two scribes (`cr/scrn.gd`) but for the memory pointers; both spells known. A
made case (`bund/made_J5.STF`, six marks) empties two scrolls in ours: the bundle drops to 2, then becomes its last
scroll (code only). Not yet: the SCRIBE list's bundle spells (Combat's screen; known differences).

## 14. Pictures by fixed disk, HUMAN CHANGE CLASSES, monsters from MON1, the window's cells, the temple (main chat 258, 2026-12-13 21:52-22:45)

**PIC pictures from their fixed disks** (`main.gd _pic_disk`, game.json `pic_disks`; Talonius' Silver Blades portrait.pas
LoadAnimation, read only): PIC 6, 59, 60, 66, 69, 71 and 89 load from PIC4 and 1, 17, 27 and 77 from PIC5 whatever the
disk (each of these ids is only in that file; SPRIT always from SPRIT1). Ours' walk-up test (Curse's PIC not found,
`pic_own_disk`) looked in PIC<disk> only, so a figure walking up with one of them stopped on PIC NOT FOUND: 33
SPRITE_STARTs at a distance in ECL1-3 (lab `data/c258/pic258/picuse.txt`). *Seen*: save C with ECL1.33's small red dragons'
flag cleared (0x4C5E bit 128), from 5,4 facing south onto 5,5: the original's figure walks up, LOADING...PLEASE WAIT,
then PIC4's dragon, frame 0 pixel for pixel (`pic258/o2/rd_00870.png`; at distance 0 too, `o1/rd_00795.png`); ours before
PIC NOT FOUND (`oursA0/a4.png`), after the same frame (`oursA1/a4.png`, 0 pixels different).

**HUMAN CHANGE CLASSES' rules** (`scripts/game/class_change.gd` with game.json `class_change`; Talonius' Silver Blades
classcal.pas ChangeClass and chargen.pas MainMenu, read only): Curse's change over Silver Blades' record: a human (race
6) with no earlier level (0x118, 7 bytes), else "<NAME> doesn't qualify." (red, a flash); the new class's requisites
above 16, the current one's above 14, its alignment; experience 0, attacks 2, the old level kept, the level at the change
(0xEF) the highest level, highest 1; the 28 slot bytes and 75 memorized cleared; a new magic-user knows 11, 12, 18, 21
(the creator's are 11, 18, 19, 21); then RecalcClassStats, slots, saves and **RecalcThiefSkills for every class** (a
non-thief reads the thief table's level 0, the eight bytes before level 1's row: 7 16 6 2 3 9 11 0 at Dexterity 14;
`SilverRules.change_thief`); uncursed items the new mask can't use unreadied; the paladin's Protection from Evil and the
ranger's damage taken off and the new class's added (*code* only: no human in the saves qualifies for either). The menu
item shows whenever training is open (chargen.pas: trainMask or free training), PICK CHARACTER first, the list headed
PICK NEW CLASS with SELECT EXIT. *Seen* (save E, New Verdigris' Hall of Training, `data/c258/cc258/o/`): GARRET no list;
TOMAS (cleric 14, STR 18) offered FIGHTER, NESSA (magic-user 14, WIS 18) CLERIC; saved after both changes, **both records
equal ours' byte for byte** (`cc258/sbcc.gd`); the .STF and .SFX differ only in the original's memory pointers, NESSA's
two unusable items unreadied in both. The menu item in ours is Combat's (party_menu.gd): asked on the board.

**Monsters from MON1** (`PartyMember.load_monster`, game.json `monster_file` 1 and `monster_item_size` 63; Talonius'
Silver Blades saveload.pas LoadCreatureData, read only: `'1'` whatever the disk, the items moved 63 bytes each): ours
opened MON<disk>, so on disks 2-3 every LOAD_MON found nothing, and read MON1ITM at the saves' 67 (a BC VETERAN's items
as garbage). *Seen*: save H with Sargatha's flag cleared (0x4CDC bit 32), 2,10 on disk 3: the original's fight has her
DREAD GUARDs at HITPOINTS 78 with a LONG SWORD (`data/c258/mon258/o_fight_*.png`); ours now loads MON1 73 at 78 HP with
plate +3, long sword +3, shield +2 (`mon258/monload.gd`).

**The character window's own cells** (`ecl_vm.gd`, rule `window_reads_silver`; Talonius' Silver Blades eclmenu.pas
SpecialReadZ1 / SpecialWriteZ1, read only): ours read plain cells for Silver Blades' gems 0xC5 (read and written: the
Well's toll, ECL1.33 B462), Charisma 0x19 (ECL2.49-51), the race 0x72 in its own numbers (PARTY_CHECK: 2.49-51, 2.64,
3.96), max HP 0x76 and current HP 0x119 (read and written: 2.52 heals by copying one into the other), the ranger level
0xD0 (3.80, 3.82), the highest level 0xA0 and the other class levels; silver 0xBD and electrum 0xBF the other way round
from Pool's (no script uses them); the status 0x100 as a code (1 okay, 2 gone, 3 dead, 4 dying, 5 unconscious, 6 fled, 7
stone; Pool's and Curse's 1 or 0x80) and a write of 1 a revive (any other value nothing): ECL2.52 A41D, the dwarf by
Tyr once 0x4A86 is set, heals and revives every member whose code AND 127 isn't 0; ours left the fallen out (*code* only:
no save reaches ECL2.52). *Seen* (`data/c258/well258/`): save C with GARRET's gems at 100 (the original: his
record in memory, `setgems.py`; ours: a patched copy, `pre/`) and the Well's question cells set (0x4A63 255, 0x4A64 1),
onto the Well, YES: the original gives the clue (BRASS FOLLOWS GOLD FOLLOWS SILVER IN THE CASTLE.) and leaves GARRET 4
gems, the rest none; ours before NOT ENOUGH GEMS. (`before/`), now the clue and GARRET's GEMS 4 (`ours2/v1.png`).

**The temple's screens** (for Combat; frames `data/c258/temple258/`, its README): HEAL VIEW POOL APPRAISE EXIT (TAKE and
SHARE only after POOL); HEAL's ten cures, no prices, one Enter cures with no text (DURGIN 31 -> 34); APPRAISE :   GEMS
JEWELRY EXIT, a gem 25 GP and a jewel 5245 GP, YOU CAN : SELL KEEP; a sold gem pays in platinum (25 GP = 5); a kept jewel
becomes a JEWELRY item.

**Item 4, what is left:** the text font is in (main 253); the pictures' disks, MON1 now. Left: DUNGCOM's 32 combat tiles
and no RANDCOM (Combat's combat_art.gd), SOUND.DAX (the music and sounds: not started), the monsters' colours and the
rest of LoadCreatureData's differences from Curse's (no RecalcClassStats at the load; Combat's fight).

## 15. The place line's script square, PARTY_CHECK's keys (main chat 259, 2026-12-14 01:04-01:40)

**The place line** (`main.gd _shown_square / _shown_facing / _status_cells_hide_map`, game.json `status_cells`; Talonius'
Silver Blades charhlp.pas PrintPositionAndTime and mapview.pas DisplayMapView, read only): the square printed is the
script cells' (0x4CFD's low byte, 0x4CFE) unless 0x4CFD is 255; the facing is moved on by 0x4CFF, twice over in the 3D
view, among N NE E SE S SW W NW; **the no-map byte 0x4BFB doesn't hide the square** (Pool's and Curse's line drop it). The
scripts that use them (`winuse.gd`): ECL1.32 (its init picks the shown square from a table, its steps turn the facing),
ECL2.48-51 and 3.80-82 (their own coordinates 0-99 on maps that loop, saved in 0x4A6C / 0x4A6D), and every other block's
init sets 0x4CFD to 255. With the script's square up, the view's next script redraw turns the AREA map off; AREA turns it
on and turns keep it. *Seen* (`data/c259/st259/`, README.txt): save E with the cells poked 12, 34, 1 and a right turn,
"12,34 S"; with 7 and 3 after another, "7,34 E"; AREA's map up with 0x4CFD at 7, still up after a turn ("7,34 S"); save
G (ECL1.32 at 2,12 E, 0x4BFB 1): **"43,36 E 18:23"**, ours before "E 18:23"; ours after all three the same (`oursG/`,
`oursE/`, `oursE2/`). Ours' place line wraps "43,36 S 18:23" onto two rows beside the small box at the right (Curse's
box; the original has none: Combat's screen, asked on the board).

**PARTY_CHECK** (`EclVM._party_check_silver`, rule party_check_silver; Talonius' Silver Blades eclvm.pas EclCheckParty,
read only): the key is a window cell; Charisma 0x19, the thief skills 0xA5-0xAC, movement 0x9F: least, most, mean; the
race 0x72 a found flag for a member of race N in Silver Blades' numbers (3 the dwarf), least and most 255 and 0, the
mean left; the class levels 0xC9-0xD0 with the second operand as a floor, compared as signed bytes against 255 and 0 (so
the least stays 255; an active earlier class's level when higher); the effect search writes 0, 0, 0 and the flag; any
other key nothing. Ours ran Pool's two keys only, so ECL2.49-51's trapdoors never said THE DWARF NOTICES and 3.80's
ranger level stayed unset. *Code* only, with a made script over save E's party (`data/c259/pc259/pcrun.gd`: DURGIN found
for race 3, Charisma 13 / 18 / 14, KELVAN's ranger 13); no save reaches ECL2.49-51, 2.64, 3.80-82 or 3.96 (from save H,
3.98 -> 3.97 -> 3.96 past fights).

**The refresh's monster flags** (CALL 0x2DCB clears DisplayMonster's two flags when it redraws): the next approach
draws the figure and the close-up afresh instead of keeping a head portrait already up. Ours keeps no such flags and
always draws them afresh: nothing to change.

**For Combat** (Combat 158's 01:10 request): `data/c259/st259/tc/` the temple's cure line (at game speed 9: the name in
light cyan on row 18, IS HEALED / IS NOT BLIND / HAS NO NEED OF HEALING in light green on row 19, cleared after the game
delay; at speed 4 gone before the first grab); `mem/` NESSA's MEMORIZE pages (1st-5th level, every slot full) and USE of
her scrolls in camp (nothing happens: their spells don't list in camp).

## 16. PARTY_CHECK seen, the opening in both games, the script menus' keys (main chat 260, 2026-12-14 03:40-04:10)

Main's lab as section 6; frames and scripts in the lab's `data/c260/st260/` (README.txt).

1. **PARTY_CHECK's race key, seen** (*seen*, both directions): a made save, the Player's save H with the block cell
   (0x4BF2, the save's byte 0x1E5) set to 96 and the square to 2,7 N (`st260/SAVGAMH_96.DAT`; ECL3 is H's own set). The
   original loads it in ECL3.96 at 2,7 N 15:47 (the cell 0x4BF2 = 96); MOVE, Up to the alcove at 2,6 (event 2: AS YOU
   ENTER THIS ALCOVE ... WAIT FLEE), WAIT: THE SHAKING ALMOST KNOCKS YOU FROM YOUR FEET, BUT THEN QUICKLY SUBSIDES. **THE
   DWARF REALIZES THAT THE ALCOVE HAS ROTATED.** (rows 17-20), the party at 2,5 S (`o3.png`). Second look, the other
   way: DURGIN's race byte (record 0x6B) made human (`CHRDATH4_human.SAV`): the shaking text alone (`o4_nodwarf.png`).
   Ours (`sb6/sbwin.sh` with the same files): the same lines, square and facing both times (`ours/a2.png`,
   `ours_nd/a2.png`). The lab's SAVE put back (`diff -r` with `st260/savebak`). The thief-skill key (3.96's traps,
   B347) rolls against the party's best: not compared.
2. **The opening from save A** (*seen*; the original `op/o*.png`, ours `oursA*/`; `pair.py` puts them side by side in
   `cmpA/`): ECL2.17's texts and Priam's pages (section 10), then **ECL1.16's TREASURE**: EACH CHARACTER RECEIVES 2500
   EXPERIENCE POINTS. and THE PARTY HAS FOUND TREASURE! (both); the original's twelve items (MAGE SCROLL 3 SPELLS, 30
   ARROWS +1 ... PLATE MAIL +1) and GEMS 20; Priam's three last pages; MOVE, out of the house (3,5) and back (3,4):
   WELCOME BACK ... and journal entry 47; up to the north room's teleporter (3,0 E, DO YOU STEP THROUGH? YES NO);
   Enter: the Well's domain at 1,1 S. **The text box and the view match pixel for pixel** at every frame from Priam's
   pages to the Well (`cmpA/o11`-`o27`, `o40`). Differences (Combat's treasure screen, on the board and in
   known-differences): the results page's order and rows (the original: the experience on rows 5 and 7, the treasure line
   on row 10; ours: the treasure line on row 3 first), the menu's picture (the original a hoard; ours a monster's), and
   Enter on the menu's lit word (the original opened VIEW; ours nothing). **Then the town** (`town.sh`, `ours_town.sh`):
   out of the house, the signs (PRIVATE RESIDENCE at 8,3; HALL OF TRAINING at 7,7; THE MINOTAUR AND MERMAID PUB at 10,7,
   the text kept through MOVE's EXIT and the walking menu), into the pub (10,6): HAVE A DRINK RELAX LEAVE and BEER ... WHISKEY
   chosen with Right / Left and Enter (the light kept between the two menus, as the rebuild's horizChoice), YOU OVERHEAR A
   CONVERSATION ... JOURNAL ENTRY 6: the text box, row 24 and the view the same pixels at every frame (`cmpA/w*`, `p9`-`p22`,
   after the fix below). The second drink's conversation hangs on a roll (A420: over 74 stops them): the original gave
   entry 8, ours rolled the stop (dice not seeded). **The Hall of Training** (7,6: ARE YOU PREPARED FOR ADVANCEMENT?, YES,
   the training party menu, PICK CHARACTER) and **the vault** (7,9: WE WILL STORE ITEMS ..., DEPOSIT WITHDRAW TRADE EXIT by
   Enter, the vault's VIEW TAKE POOL EXIT) the same whole frames (`cmpA/h12`-`h14`, `v14`). **The Temple of Gond** (10,9:
   MAY WE HEAL YOUR PAIN?, YES): the original keeps the place line "10,9 S 00:15" on row 15 at HEAL VIEW POOL APPRAISE
   EXIT; ours blanks it (`cmpA/g16.png`; Combat's temple screen, on the board).
3. **A script's horizontal menu: Enter and the arrows** (*seen*, code change): at the teleporter's YES NO the original
   took Enter for the lit YES; a second run: Right lit NO, comma did nothing, 4 lit YES, 6 NO, Enter with NO stayed
   (`op/t*`). Talonius' Silver Blades menucore.pas MenuHorizontal (read only): Enter takes the lit word; with two words or
   more Left / Right and 4 / 6 move the light, wrapping; comma and period are no keys. Ours took neither: **game.json
   menus `enter_takes_lit`, `arrows_light`** (main.gd `_menu_arrows_light`). After: ours Right NO, comma NO, Left YES,
   Right NO, Enter stayed (`ot2/rows.png`); Enter on YES to the Well (`ot1/`). The screens that read enter_takes_lit (the
   shop, temple, sheet, the party menu's YES NO) take Enter on their lit word now in Silver Blades too (the rebuild's
   rule; not filmed).
   **The member keys** (*seen*, code change): the menu hands any other extended key back and the script's menu
   (eclmenu.pas MenuHorizontalCharacterSelect, viewchar.pas SelectPrevNextChar, read only) moves the lit member: Up the
   one before (from the first: the last), Down the next (from the last: the first), any other key the first. DOSBox at
   the teleporter: Down DURGIN, Down ALWYN, End GARRET, Home GARRET (`op/u_*`); another run, Up FAELAR, Up NESSA, Down
   FAELAR (`op/v_*`). Pool's rule is the other way round (Home / End step, the arrows light the first), and ours had it
   here. Now the same under `arrows_light` (`ot3/`: DURGIN, ALWYN, GARRET, GARRET, FAELAR, NESSA). Down from the last is
   the rebuild's (not seen).

## 17. The armoury, Marcus' house, leaving the town, the ruins' first squares (main chat 261, 2026-12-14 09:10-09:45)

Main's lab as section 6; frames and scripts in the lab's `data/c261/st261/` (README.txt) and `data/c261/st260/op/` (the
original's `a*`, `r*`).

1. **The rest of New Verdigris' first events** (*seen*; the original `st260/town.sh` from save A with `PFX=a`, ours
   `st261/ours_town_seed.sh` (sbwin with `--seed`), the same 54 keys, `st261/keysM.txt`): along row 7 to the
   VERDIGRIS ARMOURY sign (14,7, event 9: ECL1.16 AC36), north into the armoury (14,6, event 1: WELCOME TO MY RATHER
   BARREN SHOP ... YES NO; YES: BUY VIEW POOL APPRAISE EXIT; EXIT: THE MONSTERS MUST TREMBLE ..., then YOU LEAVE THE
   BUILDING at 14,7); round to RESIDENCE OF MARCUS THE WIZARD (13,11, event 14: ACB0) and his door (14,11, event 2: A
   FIGHTER ANSWERS THE DOOR ... TRINKETS? YES NO; YES: the shop; EXIT: IF THERE IS NOTHING ELSE ...; YOU LEAVE THE
   BUILDING at 13,11). **Every frame the same pixels** (`st261/pdiff.py`: 8-pixel text rows, ours' mini-map box left
   out) but the two shop screens' place line (fixed, item 2) and the mini-map's time on row 14 (item 4).
2. **The shop's and temple's place line** (*seen* three times; fixed by Combat Chat 170, 49067b38, the same change main
   261 had made and dropped on its rebase): the original keeps the place line on row
   15 at the armoury (14,6 N 00:18, `op/a19`), Marcus' shop (14,11 E 00:26, `op/a35`) and the Temple of Gond (10,9 S
   00:15, main 260's `op/g16`); Talonius' Silver Blades charhlp.pas DisplayNoncombatInterface, SHOP_TEMPLE, calls
   PrintPositionAndTime (read only). Ours blanked it: **game.json `shop_place_line`** (Curse's switch, main.gd
   `_shop_look`). After (main 261's copy of the switch): the shop frames and chat 260's temple walk (`oursG/g1`-`g16`)
   the same pixels.
3. **Leaving the town** (*seen*): the town's only way out is the door in the east edge at 15,8 (GEO1 block 16: its
   east wall has a door; every other edge square is walled). A step east there: the on-move script (9DBF, 0x6DD5 = 1)
   prints YOU ARE LEAVING THE TOWN. DO YOU CONTINUE? YES NO; Enter (YES) runs NEW_ECL 32: the ruins with the place line
   0,15 E 00:33 (the script's square; the map square is 11,2) and the view of a wall. The same in ours. **Into the
   ruins** (`PFX=r`, `st261/keysR.txt`): left, two steps north (0,14, 0,13), right, two east (1,13, 2,13), about, back
   west to 0,13 and a step into the wall: the same pixels at every frame.
4. **Not differences:** the townsmen's line (TOWNSMEN WALK BY AND SHOUT ENCOURAGEMENT.) is event 0's roll (ECL1.16
   9E71: ten steps counted in 0x4A05, then RANDOM 99 under 5, so 5% a step): ours rolled it twice without a seed, the
   original not in two walks; ours with `--seed=3` doesn't. The time on row 14 when the place line is longer than the
   mini-map leaves room for (12,10 S 00:23) is the mini-map's own layout (QoL, P78; known-differences, "The place line's
   width").

## 18. The ruins' zone door, the Well's first squares, the stretch's fights, a test build (main chat 262, 2026-12-16 08:00-08:50)

Main's lab as section 6; frames and scripts in the lab's `data/c262/st262/` (README.txt). The original from save A as
`st262/town.sh` (the townsmen's 5% roll answered with an extra Enter, the lab's SAVE put back at the end) and
`st262/well.sh` (from Priam's teleporter); ours `st262/ours_town_seed.sh` / `ours_tele.sh` (seed 3, Xvfb :92).

1. **The ruins' arrival room and its door** (*seen*, code change): the room is the map's 11-14, 0-2 (the block's map
   is shut: the ruins are eleven zones the step script switches, 0x4A4B, each with its own square offsets in the
   status cells 0x4AFD-0x4AFF). Walk B (`keysB.txt`): north, east through the door at 13,1 to 14,1, south to 14,2
   (event 29), a step east through the door picture there: the party is put at 10,3 in zone 4. **The original keeps
   "3,15 E" on the place line with the new view (`op/b62`) and shows "4,15 N" at the next turn**: ECL1.32's step
   script moves the party, CALLs the refresh (9F2A) with the status cells still on the old square, and adds the step
   to them only after (A0A5-A0F6); the refresh's PrintPositionAndTime runs at the CALL (Talonius' Silver Blades
   eclvm.pas EclCall, read only). Ours read the cells live: **EclVM.place_drawn holds them as the CALL drew them**
   (main.gd `_status_var`); after, b1-b69 the same pixels. Walk C (`keysC.txt`): on through zone 4, 5,15 to 7,15 and
   south to 7,17: the same pixels (c52-c69). b70-b72: the original's ROCKS FALL FROM THE SHATTERED WALLS (each step
   RANDOM 99 under 6, then under 30 one of four texts in turn, else a wandering fight: A2F6-A547), not a difference.
2. **The Well's first squares** (*seen*, code change): from Priam's teleporter (YES), YOU'VE ENTERED THE DOMAIN OF
   THE WELL OF KNOWLEDGE. YOU HEAR THE CLASH OF ARMS. at 1,1 S; east along row 1 to 4,1: the party turned north,
   PRIESTS AND THIEVES COME POURING OUT OF THE ALLEYWAY ..., then south, MAGES AND SOLDIERS COME CHARGING UP FROM THE
   SOUTH ..., then ECL1.33's MENU_VERTICAL (A0CC) WHAT DO YOU DO? ATTACK MAGES / ATTACK PRIESTS / ATTACK BOTH / DUCK.
   **The original shows SELECT lit on row 24; ours left the row empty** (Pool's rule, lab chat 13). Talonius' Silver
   Blades eclmenu.pas EclVerticalMenu passes 'Select' as the menu's bottom word: **game.json `menus.vertical_select`**
   (main.gd `_draw_screen`; S takes the lit line as Enter, the rebuild's, not seen; the row isn't clickable in ours,
   the list's lines are). The lit line under Up / Down / Left / Right the same; after, w1-w18 the same pixels
   (`op/w*`, `oursW2/`). The choice leads to the faction fights (item 3); not taken here.
3. **The stretch's fights** (*files*, `st262/fights.py` over the ECL dumps; monster names from MON1CHA; [cell] = set at
   run time). For Combat to check against DOSBox, in the order the main path meets them. **Saves that reach them**:
   the Player has no Silver Blades films; the lab's (and the Player's, the same files but H) saves: **A/B** Priam's
   house (the opening, then the Well by the teleporter: `st260/tele.sh`), **C** the Well 6,6 W (near the hatchlings),
   **D/E** the town 14,7 N, **F** the town 10,8 S, **G** the ruins (script square 43,36 E), **I/J** the headquarters
   (ECL1.34: 14,13 S and 10,6 N; **J is past the commander's office**: north onto the desk's square 10,5 (event
   21, A225: the report, JOURNAL ENTRY 16, the map 45, the large key) and east into the commander's half (event 22)
   print nothing in either game, the same pixels, `op/h1-h4`, `oursH/`; the papers need a save from before it).
   Marcus' fight has no save near it (it needs the Well done: a made save, section 16's
   way, or the Player's run).
   - *The Well (ECL1.33)*: the faction ambush at 4,1 (above), by the choice: A153 (THE MAGES ...) SWASHBUCKLER x5,
     BANITE PRIEST x2; A1C3 (THE PRIESTS ...) BC VETERAN x5, BC NECROMANCER x2; A260 both sides (x4, x4, x2, x2); A2F5,
     A33E the survivors (after YOU WATCH AS THE IMPLACABLE ENEMIES CRASH INTO EACH OTHER!); 9CEC BLACK CIRCLE TROOPS and 9D69 BANITES (wandering, counts from cells); A3DC SMALL RED
     DRAGONS (RED HATCHLING x8), A430 SUB-ADULT RED DRAGONS (RED DRAGON x3), **A5A6 THE TREMENDOUS WYRM (ANCIENT
     DRAGON x1: the Well's goal)**.
   - *The town (ECL1.16)*, after the Well: 9D91 RED ROBED ASSASSINS DROP UPON YOU (FIRE KNIFE x5), 9FAF the Black
     Circle's monsters against the town (TOWNSMAN x6 with two cell sets), A22A MORE GUARDS (BC LORD x7), **AF30 Marcus'
     house: COCKATRICE x3, FIRE GIANT x3, MEDUSA x2** (after the trap), AFC9 the assassins' room (FIRE KNIFE x6).
   - *The ruins (ECL1.32)*: A531 the wandering fight (two cell sets), A744 THE VILLAINS JUMP YOU! (the clerk: BC
     TROOPER x3, WARLOCK x2, VETERAN x3, NECROMANCER x2), A970 A DRAGON AND GIANTS GUARD A SMALL TREASURE (RED DRAGON,
     HILL GIANT x2), **AA57 HE'S WAITING FOR YOU! (ANCIENT DRAGON: the Amulet)**, AB77 the catafalque, AC17 'KILL THE
     DESECRATORS!' (ROGUE x3, SWASHBUCKLER x2, BANITE CLERIC x2, PRIEST x2), AD9E THE INSANE PRELATE (SWASHBUCKLER x4,
     OGRE x3, BANITE CLERIC x2), B055 the mine's guard (MINOTAUR, BC VETERAN, NECROMANCER from cells).
   - *The headquarters (ECL1.34)*: 9A52 / 9C64 MONSTERS ATTACK! (NEO OTYUGH x3 and a cell set), 9DC5 the captain,
     9E76 the administration building, 9F29 / 9F51 the warm key's door, A189 the officer's letter, **A458 THE COMMANDER
     SHOUTS (BC LORD, TROOPER x4, VETERAN x3, NECROMANCER x2; the report: the papers)**, A4DD the armoury, ABB9 / ACEB
     MAGES AND SOLDIERS, B017 / B05B YOU CHARGE (TROOPER x4, WIZARD), B186 THE HATCHLINGS, **B280 THE INNER SANCTUM
     (VETERAN x4, NECROMANCER x3, LORD x4, WIZARD x2)**. The COMBATs with no LOAD_MON before them take a shared set
     (a GOSUB or the zone's table).
4. **A test build limited to the stretch** (plan, not built): (a) **the card**: `game_library.gd supported_games` skips
   `lab_only` games; a test export (its own preset with a feature tag, e.g. `sb_test`) lists Silver Blades with the
   card's state "test: to the Mines' entrance"; release builds unchanged. Silver Blades' known copy keys in game.json
   (as Pool's and Curse's) so the card isn't WRONG VERSION. (b) **The stop**: an allow-list in game.json
   (`test_stop`: the ECL sets the stretch uses: ECL2.17 the opening, ECL1.16 the town, 1.33 the Well, 1.32 the ruins,
   1.34 the headquarters) checked at NEW_ECL in the test build only: any other set (the Mines' NEW_ECL 48 at B0FC
   after DO YOU GO INTO THE MINE?, the ice door's 80, the Well's other gates) shows a note "This test build ends
   here: the Mines come next" and leaves the party where it stood (the script's EXIT). (c) **Before it goes to
   Jeremy**: Combat's pass over item 3's fights (the Well's dragons and Marcus first), the treasure screen's known
   differences (section 16), a walk of the Well to its dragon and of Marcus' house (both need saves past the Well),
   and the HQ's papers in both games. About a day of main's work for (a) and (b) with a smoke run.

## 19. The Well's DUCK, the headquarters' papers, Marcus' house, the test build (main chat 263, 2026-12-16 12:35-13:35)

Main's lab as section 6; frames and scripts in the lab's `data/c263/st263/` (README.txt). The original as
`st262/well.sh` and `st263/orig.sh` (`SAVE=<letter>`, `MADE=<file>` copied over that slot first, the lab's SAVE put
back at the end: `SAVE_SAME` every run); ours `st262/ours_tele.sh`, `st262/sbwin_seed.sh`, `st263/sbwin_made.sh`
(seed 3).

1. **The Well's DUCK** (*seen*, code change; item 3 (a)): from `w_used`'s WHAT DO YOU DO? (4,1), Down x3 and Enter
   (DUCK): YOU WATCH AS THE IMPLACABLE ENEMIES CRASH INTO EACH OTHER! (8965 CALL 0x2DCB first), then RANDOM 99: THE
   PRIESTS HAVE DEFEATED THE MAGES! THEY TURN AND ATTACK YOU! (89B1 SPRITE_START 71, 0, 71) and the fight (A2F5:
   SWASHBUCKLER x3, BANITE PRIEST). **The original shows the priest's picture with that text (`op/d23`); ours kept the
   3D view**: the figure's head was the same as the mages' earlier picture, and Curse's rule (a figure with the same
   head isn't drawn again while a picture is up) held, but Silver Blades' refresh CALL clears the picture's flags as it
   redraws (Talonius' Silver Blades eclvm.pas EclCall, read only; Curse's keeps them, check 716). **ecl.json rule
   `refresh_clears_picture`** (ecl_vm.gd). After: d1-d23 the same pixels (`oursD2/`); d24 the fight: before Combat Chat 173's
   fight screen the frame, ground and right pane differed (`cmpD_d24.png`); after it (`oursD3/`, `cmpD3_d24.png`)
   only the dice (ours' swashbuckler struck first).
2. **The headquarters' papers** (*seen*, item 3 (b)): **save offsets checked** on save J: a cell is a word, its low
   byte at 1 + 2 x (address - 0x4B00) (the block cell 0x4BF2 at 0x1E5, section 16; J: [4C56] 96, [4C59] 32, [4C61]
   128, the key [4C5C] 255, block 34, 10,6 N). The made save `SAVGAMJ_office.DAT` (J with [4C56] bit 64, [4C59] bit
   32, [4C61] bit 128 and [4C5C] cleared): m, Up onto the desk's square (10,5, event 21, ECL1.34 8925 = A225): ON THE
   DESK YOU FIND A REPORT ... JOURNAL ENTRY 16 ... JOURNAL ENTRY 45. / YOU ALSO FIND A LARGE KEY. / A PORTAL STANDS AT
   THE OTHER END OF THE ROOM.; then right, Up to 11,5. **Every frame the same pixels** (`op/p1-p7`, `oursP/`).
3. **Marcus' house** (*seen*, code change): **save F reaches it** (town 10,8 S, [4C4D] 128, [4C2E] 0: section 18's
   "no save near it" was wrong; the door asks only [4C4D] not 0 and the trap room [4CD9] 0). Walk M (`origM.log`):
   EESSSE to the sign (13,11) and the door (14,11, event 2): A FIGHTER ANSWERS ... TRINKETS? YES NO; N: 'IF THERE IS
   NOTHING ELSE ...' WHAT DO YOU DO? LEAVE STAY; S: MORE GUARDS RUSH OUT ... DO YOU LEAVE? YES NO; N: the guards' fight
   (8922 = A222: BC LORD x7). **The original lights the first word of each script menu (LEAVE, then YES) after a
   letter took the other one; ours kept the letter's word lit** (Pool's and Curse's shared light). Talonius' Silver
   Blades eclvm.pas EclHMenu sets it to the first word (read only): **game.json `menus.script_menu_first`**
   (ecl_vm.gd). After: m1-m14 the same but rows 14-15 (the mini-map's time, known-differences "The place line's
   width") and m7 (the original rolled the townsmen's 5%); chat 261's town walk (a1-a54) and chat 260's pub (p1-p23)
   still the same pixels. Walk K, the made save `SAVGAMF_marcus.DAT` (F with [4C2E] bit 1: the guards beaten): to the
   door, east into the house (15,11), north to 15,10 (event 15, 943C): AS YOU ENTER, A SYMBOL BLAZES BENEATH YOUR
   FEET., the damage pages (PRESS ANY KEY TO CONTINUE on the first), A DARK MAGE IS RECLINING ..., 'KNOW THAT I AM
   MARCUS OF THE INNER CIRCLE ...', MONSTERS SUDDENLY APPEAR ..., the fight (COCKATRICE x3, FIRE GIANT x3, MEDUSA x2):
   **the same pixels but the dice** (the damage numbers and the HP column) and the mini-map rows.
4. **Saves past the Well**: the wyrm's death sets [4C63] 255 (ECL1.33 8CF2 = A5F2), then the Well's pages and, with
   [4CD9] 0, the town's after-Well state from [4C54], [4C5F], [4C67]; not made yet (the next piece: a made save at the
   Well's goal square with [4C63] 255 and those cells, or the Player's run).
5. **The test build** (item 4 (a) and (b), built on the Lead's go, 2026-12-16 11:01): **(a)** `GameData.test_build()`:
   an export with the feature tag `test_build` (export_presets.cfg's **"Windows Test"** preset; `PRESET="Windows Test"
   tools/build/windows_test.sh ...`) or the lab's `GBR_TEST_BUILD=1`. A lab-only game with a game.json `test` entry is
   listed: Silver Blades' card reads "1990 · Test · to the Mines' entrance" (library.json's row skipped by its alias
   "silver"); no title art yet (game.json has no `title_art`: the title screen isn't checked against the original).
   Its GOG copy key is in `known_copies`. A release export is unchanged (its pack has no `_custom_features`; the test
   pack's says test_build). **(b)** `test.blocks` [17, 16, 33, 32, 34] (the opening, the town, the Well, the ruins, the
   headquarters; block ids are unique across Silver Blades' ECL files, and a NEW_ECL's set cell needn't name the
   block's file: the teleporter writes set 2 for the Well's block 33, in ECL1): any other NEW_ECL (the Mines' 48 at
   ECL1.32 97FC, the ice door's 80, the Well's other gates) doesn't load; the script stops, the party stays, the text
   box says THIS TEST BUILD ENDS HERE: THE MINES COME NEXT. (main.gd). **Smoke** (`tb1/`, `tb2/`, `card/`): the
   teleporter 16 -> 33 passes under the flag; a copy with 33 off the list stops there (3,0 E, the note,
   `tb2/s1.png`); the library's card with the flag and without (`card/cards.png`); opening Silver Blades from the test
   library comes to its start menu (`card/open1.png`). Not seen: the Mines' own NEW_ECL (no save reaches the
   mineshaft: [4C4D] 255 from the headquarters sends it straight to DO YOU GO INTO THE MINE?, 9774).
6. **For Jeremy tonight** (the Lead, 2026-12-16 18:25, Jeremy's ruling; 72ec6b01): `test_build()` is also on in a
   **debug run with no GBR_GAME** (Jeremy runs the project after a pull; the lab's runs always name their game; a
   release export is never a debug build). **ADD, CURSE** also lists Curse's own save folder (game.json `also_game`)
   and its saved games' members (`CHRDAT?n.SAV`, 422 bytes, the .GUY's record), FROM SAVED GAME <letter>, as Curse's
   POOL lists Pool's: an addition (the original lists only .GUY files in its own folder). **Smoke** (lab `st263/jt`:
   a debug run with no GBR_GAME, his two folders copied): the card, PARTY CREATION, ADD, CURSE (save A's six first),
   the six joined, BEGIN, the memorize pages, the opening, Priam (journal 37, the treasure), out of his house and
   back (journal 47), the walk to the teleporter at 3,0 E (`o6`-`o11`). Steps and known gaps on the board (19:21).

## 20. The Well's wyrm, the Well after it, the Mines' question, the opening's picture (main chat 264, 2026-12-16 20:15-21:10)

Frames and scripts in the lab's `data/c264/st264/` (README.txt). **The original on a private lab** (`data/c264/olab`,
Xvfb :91, its own copy of sbroot: `st264/orig.sh`, `oboot.sh`), so main needn't wait for the shared :99. Ours
`st263/sbwin_made.sh`, the film `st264/sbmov_made.sh`.

1. **The wyrm** (*seen*, code change; item 3 (a)): save C reaches it (6,6 S: m, Up, Left, Up onto 7,7, event 27, A449;
   the goal is the four squares 7-8, 7-8). YOU HAVE REACHED THE WELL OF KNOWLEDGE. (PIC 87), SPRITE_START 6, 0, 6, WITH
   ITS BODY CIRCLING THE WELL ..., 'PUNY CREATURES ...', THE TREMENDOUS WYRM ATTACKS! and the fight: the same texts and
   frames but the picture: **the original turns PIC 6's eight frames at each PRESS** (20 grabs, a cycle of about 2 s);
   **ours held frame 1**. Cause: the walking loop sets the picture-turn flag after every step, before the square's
   event (Talonius' Pool v1.3, Curse and Silver Blades eclvm.pas GameLoop, read only); ours set it only for a refused
   step or a script's move (main chat 163's `_pic_drawn`): **main.gd `_step_into` sets it** (all three games). After:
   ours' film turns the frames. The fight itself is Combat's (ANCIENT DRAGON; the party in save C is weak: DURGIN 2 HP,
   NESSA 0).
2. **Past the Well** (*seen*): saves E-J already hold [4C63] 255 (the wyrm dead; section 19 item 4's "not made" was
   wrong). A made save at the goal, `SAVGAMC_well.DAT` (save C with [4C63] 255): 7,7 runs A73C (the town's after-Well
   cells), then THE WELL REQUESTS GEMS. DO YOU GIVE IT SOME? YES, NOT ENOUGH GEMS., A POWERFUL FORCE PUSHES YOU OUT OF
   THE WELL AREA. (6,7 E): **the same pixels** but ours' mini-map window. Not seen: the wyrm's death pages (A5F8-A738:
   journal 25; a won fight needed).
3. **The Mines' question** (*seen*, code change; item 3 (b)): save G (zone 8, 43,36 E) is one step from it: Up, ECL1.32
   B082 **PICTURE 113**, DO YOU GO INTO THE MINE? YES NO. **The original draws BIGPIC1's 113 (the shaft) across the
   top; ours an empty picture frame.** Silver Blades' EclPicture takes 112 and up as a full-screen picture (Curse 120;
   Talonius' Silver Blades eclvm.pas, read only): **game.json `big_pictures.from` 112** (CurseOverland.is_big reads it
   when a game has no overland; Curse's overland settings stay off). After: the same pixels. NO, then north and east
   to 44,35: the same pixels but rows 14-15 (the place line's wrap, known differences). The ruins' step dice
   (A RED SHAPE FLIES BY OVERHEAD!, MONSTERS ATTACK) rolled in ours by seed, none in the original's run: dice.
   **The test build's stop seen** (section 19 item 5's open line): ours with `GBR_TEST_BUILD=1` from save G, m, Up, Y:
   NEW_ECL 48 doesn't load; THIS TEST BUILD ENDS HERE: THE MINES COME NEXT. under the shaft, the party kept at 44,36 E
   (lab `st264/oursT/t1.png`).
4. **The opening** (*seen*, fixed by item 3): BEGIN ADVENTURING from save A: ECL2.17's four pages under **PICTURE 119**
   (BIGPIC2, the glacier): before, ours showed an empty frame on pages 1-4; after, pages 1-9 (to the treasure) the
   same pixels. **This is the first thing Jeremy's Silver test build shows.** The stretch's other big pictures: ECL1.32
   AEEF 113 (the mine's first visit; no save reaches it) and ECL1.34 B085 112 (below).
5. **The headquarters' pool** (*seen*): event 40 (B060) covers 12-15, 12-15; save I stands at 14,13 S with [4C59] 43
   (the pool done: THE HATCHLINGS ATTACK! at once, the same in both). The made save `SAVGAMI_pool.DAT` ([4C59] 40, the
   first visit): m, Down, Up: PICTURE 112 (BIGPIC1) with YOU STEP INTO A LARGE POOL ..., THE POOL IS FULL OF RED
   DRAGON HATCHLINGS! GO FORWARD RETREAT, Enter: SPRITE_START 6 and THE HATCHLINGS ATTACK!, the fight (RED HATCHLING
   x8): **the same pixels** but the picture's animation frame, rows 14-15 (the place line's wrap) and the fight's
   dice (who acts first). (With [4C59] 42, a state play can't reach, the original draws the hatchling over the big
   picture without its frame or the party list; not a difference to build.)

## 21. The mine's first visit, the headquarters' door both ways, the wyrm's death pages (main chat 265, 2026-12-17 01:30-02:40)

Frames and scripts in the lab's `data/c265/st265/` (README.txt); the original on the private lab olab (:91).

1. **The mine's first visit** (*seen*, item 3 (b)): `SAVGAMG_mine.DAT` (save G with [4C4F] 133 -> 132: bit 1 clear,
   [4C4D] 128 kept): m, Up: ECL1.32 AEEF **PICTURE 113**, YOU HAVE FOUND THE ENTRANCE TO THE MINE! A HUGE WHEEL ...,
   then SPRITE_START 69 and THE MINE IS GUARDED BY BLACK CIRCLE DEVOTEES., then the fight (THEY ATTACK! is drawn under
   the fight's start in both). **The same pixels** but the mini-map and the place line's wrap (known differences). The
   fight's placement and first mover differ: Combat's (Requests).
2. **Zone 8's door to the headquarters, both ways** (*seen*, item 3 (b)): the ruins' step script (9A1C) reads its
   tables at the listing's address **+ 2** (the ECL block's two-byte header: a first read at the listing's own address
   pointed at square 17, 14,15, where nothing happens in either game). Zone 8's only 255 is square 15 (0,2) facing 2
   (south), whose south wall is a door picture (type 7): **a refused step into it** runs NEW_ECL 34 with [4A4C] 1, the
   headquarters at 8,0 S. The headquarters' square 1 (8,0, a door north) sends the party back with [4A4C] 1 + 9:
   zone 8 at 0,2 N. Made save `SAVGAMG_hq.DAT` (save G, the party at 0,1 S: bytes 0x1401-0x1405 are x, y, facing x 2,
   the wall ahead and the square's byte): Up, Up -> 8,0 S; Left, Left, Up -> 0,2 N (30,47 N), Up (30,45 N): **the
   same blocks, squares and pixels** but the mini-map, the place line's wrap and row 24 (the lab's quick-save note).
   The test build's list ([17, 16, 33, 32, 34]) holds both blocks: the round trip stays inside it.
3. **The wyrm's death pages** (*seen*, item 3 (a)): a lab-made MON1CHA.DAX in both games' copies (the ANCIENT DRAGON
   at 1 HP; `st265/wyrm/mkdax.py`), save C, m Up Left Up, the three pages, the fight, NO to the treasure question:
   A5F8 THE TREMENDOUS REPTILE LIES DEAD AT YOUR FEET! ..., THE WELL PLACES THE KNOWLEDGE ..., ... JOURNAL ENTRY 25.,
   then A73C's THE WELL REQUESTS GEMS. (NO), A POWERFUL FORCE PUSHES YOU OUT ... (6,7 E): **the same texts and
   pixels** but what the fight left (HP, AC, the clock), PIC 87's animation frame and the mini-map. Not a test of the
   fight: in the original the 1-HP wyrm never reached the combat screen (A BATTLE BEGINS..., then THE PARTY HAS WON,
   9,760 XP each), ours fought it (GARRET killed it; 10,814 each), and ours' KELVAN came out at AC 4 (2 before; he
   guarded). All three are with Combat (Requests).
4. **Combat 175's request** (code change, game state, switch off only): Silver Blades' Curse import puts a slipped
   permanent Strength (the Pool import's 100 / 50) back before the cut to the race's top, as Curse's
   ItemPowers.repair_slipped_strength (docs/original-bugs.md C2): `curse_import.gd` _repair_slipped. Switch on, and
   party A's six (`imp254/run.sh`: 439 SAME x 6), as the original.

## 22. The save row, the title, the headquarters' other exit, the ruins' zone doors (main chat 266, 2026-12-17 06:54-)

Frames and scripts in the lab's `data/c266/st266/` (README.txt); the original on the private lab olab (:91).

1. **The save row** (*code*, the Lead's (b), 06:30): with ORIGINAL'S BUGS off a thief who never changed class takes
   only the thief's own table (`silver_rules.gd` _saves; docs/original-bugs.md S1); on (every lab run), the original's
   row before the table, the magic-user's level 18. DURGIN: on 10 7 5 9 6, off 10 10 10 12 11 (`st266/saverow.gd`).
2. **P217, the title** (*seen*, code change, display): the original's logo and painting (TITLE.DAX blocks 1, 2) are
   the same pixels as ours' decode, so the colours were the original's; ours lacked the rest of the sequence: block 3
   at 16,40, then block 2 again with block 4 at 40,40 (0 pixels apart; Talonius' Silver Blades intro.pas, read only).
   game.json `title_art` (block 2 + block 4: the start screen after the intro and the launcher's picture) and `intro`
   (`title_block`, a picture's `base`; start_menu.gd). Then the credits screen from Silver Blades' GAME.OVR
   (game.json `credits`; its frame's uprights plain, `plain_sides`, credits.gd), 0 pixels apart once drawn. Not
   yet: the title music and the version line with PLAY DEMO after the credits (known-differences).
3. **The headquarters' other exit and zone 10's door back in** (*seen*, item 3 (a)): a made save from the original's
   own save in the headquarters (`SAVGAMJ_hqorig.DAT`; changing the save's block byte alone leaves the old block's
   map). From 15,8 E a step east leaves the map (0x6DD5 = 1, ECL1.34 9A6B, square 45): [4C4C] 2 + 9 = entry 11,
   **zone 10 at 1,2 E** (38,56 E; the post's "zone 8 at 4,13" is entry 9) with [4C4D] 255; Left, Left, Up into 1,2's
   west door picture (square 40, zone 10's 255: 9FF2 -> A03F) -> the headquarters at 15,8 W. **The same blocks,
   squares and pixels** but the mini-map and the place line's wrap (`cmpX/`). Without [4C4D] 255 the door prints THE
   DOOR IS BLOCKED. in both (item 4's specials).
4. **The ruins' zone doors, a sweep** (*seen*, item 3 (b)): every door of ECL1.32's step script (9A1C: the zone's
   table, 64 squares, read at the listing's address + 2; a door is a square whose wall on the table's facing is a door
   picture, 7 or 8): 414 (zone, door) pairs, 12 of them specials (255). In both games from save G: per door the zone,
   the square, the facing and the wall ahead set, the random counters held ([4A1B] 200, [4A12] 0, [4A07] 0, [4AFF] 0),
   Up; the original by its own party bytes (DS:89D7-89DB, the save's 0x1401-0x1405: the ECL cells C04B-C04F are
   copies the engine overwrites), ours by `at=` and `mem=`. **The 12 specials: the same** (block, zone, square,
   facing, and the texts A WALL OF ICE BLOCKS THE DOOR., THE DOOR IS COVERED WITH FROST., THE DOOR IS BLOCKED.).
   **The other 402 doors:** 2 left out (both land on zone 10's 1,1: BLACK CIRCLE TROOPS DRAG A SCREAMING WOMAN ...,
   RESCUE HER / LEAVE, a fight either way: Combat's), **400 the same in both** (`cmp_sweep.py sweep_r.txt oursR/win.log`: compared 400, same 400: the new zone [4A4B], square and facing,
   and any text). The drift seen before the counters were held (the townsmen's 230-step count, a rock fall in the
   unstable passage, ours' lab key `n`) is the runs' own, not a difference. No code change.
5. **P222, the spell lists** (*seen*, code change, display): the original lists a repeated spell once with its count
   (DOSBox: STINKING CLOUD (2), FIREBALL (3), ICE STORM (2), HOLD MONSTERS (2)); game.json `spell_list_counts`, ours
   0 pixels apart (`op/p_cast.png`, `oursP/`). Side finding, to Combat: in camp menus the original's Up/Down move to
   the previous/next member (wrapping); ours keeps Pool's Home/End.
6. **P221, item names** (*code*, code change, text): Silver Blades' DAX records cache stale names (ITEM1.DAX block
   16's canary, words 0 0 105, caches "Footman's"; MON1ITM block 71 "...DUPLICATE PATH"); the original always builds
   the name from the words. GameItem now names every record from its words when it is read (`canary.gd`, Jeremy's
   save B: SOOTHY Q's last item CUTE YELLOW CANARY).
7. **P220, the walking menu's letters** (*seen*): not reproduced. V, E, A, C, S, L work on the full menu in both; after
   M (menu EXIT) both take only E (frames `op/Lv1`, `op/Lm1-3`, `op/Le1-3`; ours `oursC/`).
8. **P218, the automap's names** (*code*, first part): content/silverblades/areas.json names ECL1.16, 1.32, 1.33 and
   1.34 from the Cluebook (unconfirmed); content/silverblades/wall_marks.json sorts all 95 pictures of WALLDEF1-3 by
   eye (`allwalls266.gd`, `aw/walls1-3.png`), then checked against the maps' door bits (`doorbits.gd`): three
   openings by eye are on no passable side (2:1's tunnel, 3:3's ice tunnel, 2:6's dark panel) and became walls. The
   mini-map marks New Verdigris' doors at 3,4 (`oursC/k2.png`). Open: the other blocks' names, the ruins' zones as
   their own maps (Combat).

## 23. Feeblemind's end, the priest's plate, the menus' first word (main chat 267, 2026-12-19 06:19-)

Lab `data/c267/st267/`.

1. **Feeblemind's end** (*code*, Combat 177's request): INT and WIS worked out again from the record when the effect
   ends (Talonius' Silver Blades magic.pas SpellHeal, read only); Curse the same.
2. **P227, the Banite priest's PLATE MAIL +1** (*seen* by Combat 179 in DOSBox: the original plays it +0; *files*: the
   only one of 273 records whose name words say +1 with byte 50 = 0): SSI's data; with ORIGINAL'S BUGS off it plays
   +1 (game.json `item_plus_fixes`; docs/original-bugs.md S2).
3. **The menus' first word** (*code*: explore.pas C, V, E; camp.pas M, R, A, CAST, MEMORIZE set the light to the first
   word; the camp's V, viewchar.pas UseItemMenu and MenuVertical keep it; *seen* by Combat 179: ENCAMP on SAVE, the
   walking VIEW on ITEMS, the camp's VIEW kept): game.json `menus.first_word_on_open` lists the sites; main.gd's
   walking VIEW and CAST take it now; ENCAMP, the camp's and MAGIC's sites when Combat names its calls (board).
   Ours' walking VIEW already opened on ITEMS for save J's two-word menus (st267 `v*`), so no frame shows the change
   there; the four-word case is Combat's frame (combat179 sb/plate1/v1.png).

## 24. The stack's s and Spiritual Hammer's item (main chat 270, 2026-12-20; Combat 183's request)

- **The stack's s** (game.json `item_plural`, item_names.gd; Talonius' Silver Blades charhlp.pas PrintItemString,
  read only): Pool's clauses but the missiles' is word 3 alone, of item types 30, 5, 12, unless word 3 is 93, and there
  is no 0x56 clause; **a scroll bundle** (type 73) shows no count in front, its count stands for word 2 and word 1
  takes the s. DOSBox (lab `st270`, save J): KELVAN's **30 ARROWS +1** (frame `op/b4`; ours had 30 Arrow +1s); chat 257's
  bundle save, NESSA's **BUNDLE OF 3 SCROLLS** (`op/c6`; ours had 3 Bundle ofs Club Scroll). Ours now both
  (`st270/names.sh`, every item of the saves).
- **Spiritual Hammer** (game.json `hammer_item`, `hammer_special`; spell_caster.gd; effhndlr.pas EffSpiritualHammer):
  the item is type 6, name words 6 and 121, +1, item effect 23, special 0x80, added last; its readying (only with no
  weapon readied) slips to the item after it, so it is never readied. DOSBox (save J, ALWYN's first Hold Person slot
  poked to spell 28, cast in camp, saved to J): ALWYN's list ends **NO SPIRITUAL HAMMER**, the mace still readied
  (`op/f19`); the record type 6, words 0 6 121, +1, 23, 128 (`st270/hamsaved`); ours' equal (`st270/ham.sh`). Not
  built: the GAINS AN ITEM line.
- Not taken: the request's "as Curse" keys (keys42) wait for a DOSBox sighting each (docs/known-differences.md).
- **P235, the ruins' MONSTERS band** (ecl.json `picture_255_figure`; ecl_vm.gd `_arrived`): ECL1.32's random band (A2F6: 6 in 100 a step while [4A1B] is 0, then 70 in 100 a band; MONSTERS from the tables at B64F-B67C) starts its figure with picture 255 (A3AB, SPRITE_START [4A0F], [6E7A], [4A0E]); Silver Blades loads no PIC for 255 (eclmenu.pas, read only: Pool's and Curse's routines have no such test) and the figure stays. DOSBox (save G walked between 43,37 and 43,38, the band at the 49th step, frame `st270/op/w99`): MONSTERS ATTACK! over the figure, then the fight. Ours had PIC NOT FOUND (pic_own_disk's test on PIC 255); now the figure stays (`st270/p235/arr.sh`; Curse unchanged).

## 25. A loaded monster's side from its record: the townsmen (main chat 272, 2026-12-20; the Lead's note)

- **The rule:** LOAD_MON leaves a creature's side to its own record's hostile byte (0x1A8; Talonius' Silver Blades
  eclvm.pas EclLoadMonster and the fight's `hostile` field, read only). MON1CHA's records with 0: 50 SIEGLINDA, 51
  CAPET, 52 AVEROES, 76 TOWNSMAN, 77 VALA, 78 SIR DERIC, 98 FROST GIANT. Two scripts load them in a fight: ECL1.16
  (New Verdigris, 0x8696: six TOWNSMEN against the Black Circle's monsters) and ECL3.81 (0x9508, 0x955C: three of 98
  with picture 14, YOU CHARGE DOWN THE HALL WITH SOME OF THE KING'S GUARD BEHIND YOU).
- **DOSBox** (olab, Jeremy's save B from .lab/stuck/silver-jeremy-B-20261220 with 0x4C2D poked to 1 (the town's attack
  phase; his save holds 255, past it) and 0x4C05 to 10 (the step count), `st272/pB`; walked W from 15,8): at 8,8 THE
  BLACK CIRCLE SENDS MONSTERS AGAINST THE TOWN. TOWNSMEN RUSH TO YOUR AID. The six townsmen stand with the party
  (frame `st270/op/ty11`), a TOWNSMAN's name in the party's colour, and when the hatchlings fall the fight asks
  CONTINUE BATTLE: YES NO with the townsmen standing (`st272/tf/f7`, `f9`). Ours had them as enemies.
- **Built:** game.json `monster_side_from_record` (main.gd `_record_teams`, as Champions'): a non-hostile record's
  creature gets 0x80 for the fight (with the party, computer-run). Ours on the same poked save (`st272/sbwin.sh`, field
  log `st272/ours/win.log`): the six TOWNSMEN on team 0. The king's guard (ECL3.81) is past the Lead's scope: not seen.

## 26. The LOCKED menu's keys (main chat 276, 2026-12-21; main 275's known difference)

- **The only locked door in the Lead's scope:** GEO1's maps hold door type 2 or 3 nowhere in blocks 16, 32 and 33;
  block 34 (the headquarters) has one, 8,7's south side.
- **DOSBox** (olab, Jeremy's save B poked: the save's block word 0x1E5 and map id 0x18B to 34, the square 0x1401 to
  8,7 S; lab `data/c276/st276/pHQ`, frames `st270/op/hq*`): LOCKED. BASH KNOCK EXIT with BASH lit; **Enter took the
  lit word** (BASH: through to 8,8, A SHRIEKING ALARM GOES OFF!, hqe3); Right lit KNOCK and Enter went through (hqr3,
  hqr4); 6 lit KNOCK, 4 BASH, Left from BASH lit EXIT and Enter stayed on 8,7 (hq23-hq26, the second run); **comma and
  period did nothing** (hqc3, hqc4 equal to hqc2 to the pixel). As Champions' (main chat 275).
- **Built:** game.json `menus.door_menu_lit` (main.gd's door menu keys, Champions'). Ours on the same save (`st276/
  sbwin.sh`): Right, comma, Enter: through to 8,8 with the alarm (`st276/ours/d.png`). The poked save keeps the town's
  wall sets in its cache (0x1408), so ours draws the town's walls there and the original the headquarters': the poke's,
  not a difference (a save made in the headquarters holds its own).

## 27. VIEW's changed-ability mark (main chat 276, 2026-12-21)

- **The rule** (Talonius' Silver Blades viewchar.pas PrintStat, read only): a `*` at column 12 of an ability's row where
  its current value differs from its base, or STR's exceptional from its max.
- **DOSBox** (olab, frames `data/c276/st270/op/`): save J's KELVAN (STR 18(00), the exceptional 100 over a max of 75: his
  gauntlets): `STR 18(00) *` (sk3); save G's KELVAN (INT 3, WIS 3 over 13, 14): STR, INT, WIS each with `*` (sg3).
- **Built:** game.json `sheet.changed_mark` (character_sheet.gd, Champions' rule from the same chat). Ours on save G equal
  to the pixel (`st276/ours/sg3.png`).

## 28. The headquarters past its locked door (main chat 277, 2026-12-21)

- **The save:** chat 276's poke of Jeremy's B (block 34, 8,7 S; none of the west wing's events done, [4C57] 0) with
  save J's wall-set cache laid over bytes 0x1408..0x140F (J stands in the headquarters; its own [4C57] is 111: it has
  done these rooms): lab `data/c277/st277/pHQ2`, the original's walls in both games. The west wing (events 24-29,
  squares 0-8, 8-13) is reached only through that door.
- **DOSBox** (olab, frames `data/c277/st277/op/h_*`), BASH, then west and south: 8,8 A SHRIEKING ALARM GOES OFF!
  (A4F6: a page, no fight); 5,8 the clerk (A526: the fire, she runs south, journal 69, the mage's GO BACK, THE MAGE
  DISAPPEARS!); 3,10 the flame sphere (A69C, facing N): DO YOU WISH TO ATTEMPT TO DISPEL IT?, YES: SOOTHY Q'S SPELL
  FAILS!, TRY TO DISPEL IT AGAIN?, SOOTHY Q DISPELS THE FLAME SPHERE!., THE SPHERE COLLAPSES ... THE MAGIC USER GETS
  AWAY!; 3,11 the clerk again (A8C3: THREATEN HER, journal 55, 49, 40); 1,12 the inner sanctum's mouth (AAA0: LEAVE
  steps back to 2,12; the next step in goes straight into MAGES AND SOLDIERS' fight, no page).
- **Fixed, the flame sphere's DISPEL** (*seen*, game state): ours asked CAST WHICH SPELL? CLERICAL DISPEL / MAGE
  DISPEL; the original went straight to SOOTHY Q's. Silver's SPELL (Talonius' Silver Blades EclSpell, read only)
  looks through each member's 75 memorized slots (record 0x1E..0x68) and answers the slot from 0; ours took Curse's
  bytes 0x1F..0x83, and both clerics hold 46 at 0x6A, past the 75. The script then writes 0 at [6B1B + slot]
  (SpecialWriteZ1: 0x1B..0x65 is that slot): the original's save after (`st277/oDisp`) has SOOTHY Q's slots 65 and 66
  (DISPEL MAGIC) cleared and 67 kept; ours' VIEW SPELLS after shows one DISPEL MAGIC. ecl.json
  `spell_slots_memorized` (replaces Curse's `spell_searches_party` and `window_spell_slots` for Silver).
- **Fixed, the clerk's WHAT DO YOU DO?** (*seen*, display): after PRINT_CLEAR "" and PRINT_RETURN (B371) the original
  prints it on row 18 under a blank row (EclPrintReturn: a row down always); ours cut a text's leading line breaks
  unless a PRESS page: row 17. game.json `text_keeps_leading_return` (Silver only; Curse's routine is the same but
  not seen).
- **After:** every frame of the route equal to the pixel outside our automap (`st277/cmp_route.txt`, 20 of 24; the
  other 4 the dispel's 50% roll, which fell otherwise in that run; a run with the same rolls was equal). The fight's
  first mover differs (initiative dice). Not looked at: MAGES AND SOLDIERS' fight itself (Combat's).

## 29. The ruins' events left after the door sweep, the town's houses (main chat 278, 2026-12-22)

Frames and scripts in the lab's `data/c278/st278/` (README.txt); the original on olab (:91), each case poked as chat
266's sweep (the counters held, the zone [4C4B], the party cells C24B-C24F and DS:89D7-89DB, Up: `ev_orig.py`), ours
by `mem=`/`at=` (**`at=` leaves the square cell C04F stale: set it with `mem=C04F:` too**, or ECL1.32's step script
reads the old square).

1. **Chat 266's 400 doors, the texts** (*seen*, from its logs: `cmp_text.py`): the same text after every door in both
   (arrows, slime, scum, unstable passage, the gateway), as well as the squares.
2. **ECL1.32's events the sweep never reached** (*seen*, from save G, flags poked to first visits): A DRAGON AND GIANTS
   GUARD A SMALL TREASURE (zone 1, 7,15; [4C4F] bit 4 clear) and FLEE (0,5 N, 43,34 N); AN OLD RED DRAGON CHALLENGES
   YOUR INTRUSION (zone 9; [4C50] 0: the party at 13,12 under the page) and FLEE (0,3 N, [4C50] 128, 43,32 N); A DUSTY
   BIER HOLDS ANCIENT REMAINS (zone 3, 8,15), and under SEARCH: SEARCHING THE CATAFALQUE ..., EACH CHARACTER RECEIVES
   1533 EXPERIENCE POINTS (no monsters: 2 jewelry x 2200 + 12 plus x 400 over 6; Talonius' Silver Blades postcbt.pas,
   read only), DAGGER, LEATHER ARMOR, SCROLL, JEWELRY 2; BANITES APPROACH. (zone 6) to the frenzied attack's page;
   BLACK CIRCLE TROOPS DRAG A SCREAMING WOMAN. (zone 10, 1,1) to RESCUE HER / LEAVE; zone 1's 8,12 (event 58)
   prints nothing in either; the gateway's YES: the Well at 14,1 S. **Equal** but two (below); the dragon's and the
   gateway's pictures animate (the original's own frames include ours' to the pixel: `op/f*`). The fights not taken.
3. **Fixed, the sky after a step's move script** (*seen* twice, `op/bier0` and `op/bis0` from two boots; display):
   through zone 9's door to zone 3's 8,15, the step script CALLs the refresh, then sets the new zone's sky cell (A069:
   0x49FE from its table); the bier's page shows the new green sky, ours the old red until the page's refresh. The
   walking loop redraws the 3D view after the move script and the move, before the square's event (Talonius' Pool
   v1.3, Curse and Silver Blades eclvm.pas, read only: ResolveMovement, DisplayMapView, then vmRun[2]), with the sky
   cells as they stand; the place line isn't redrawn. Ours (main.gd `_view_redrawn_after_move`, every game): the
   CALL's sky is dropped there, its place line kept. An arrival (NEW_ECL) keeps chat 121's rule: no redraw between
   its on-move and its event.
4. **Fixed, the place line after a script's move with no redraw** (*seen* in `op/red0`, the routine: EclCall redraws
   only with a flag set, and no CALL comes before the page; display): the old red dragon's script moves the party to
   13,12 and prints its page; the original keeps "43,34 N" (the step script's CALL; the step then counted 4AFE to
   33), ours showed 43,33. The stale-view rule (main chat 110) now keeps the status cells as the line last showed
   them (main.gd `_stale_status`; Silver only, the other games have no status cells).
5. **New Verdigris** (*seen*, save D): Priam's house (3,4 from 3,5 N): picture 80, WELCOME BACK ..., then I DON'T KNOW
   IF YOU HAVE EVER BEEN TO YULASH ... JOURNAL ENTRY 47.; the old man's house (2,9 from 3,9 W): HE SMILES ... STAY AND
   LISTEN / LEAVE, LEAVE: YOU LEAVE THE BUILDING. at 3,9; again: HE IS PEACEFULLY SNORING AWAY. **Every frame the same
   pixels**, the place line and time too. Not taken: the old man's tale (RANDOM 3, 35% an item) and the townhouses'
   60% greetings (dice).
6. **The Well** (*seen*, save C): the gate at 14,1 (event 12, [4C60] bit 8 clear): THE GATE IS DEAD AND LIFELESS. THE
   OPPOSITE END HAS NOT BEEN OPENED.; with the bit set: A PORTAL RISES BEFORE YOU. DO YOU STEP INTO IT? (NO); 1,7 with
   [4CA8] 128: YOU FIND A MESSAGE AND A POUCH ... JOURNAL ENTRY 60., then EACH CHARACTER RECEIVES 5000 ... (100 gems x
   250 over save C's five) and GEMS 100. **Equal** (the portal's picture animates) but one, Combat's: **the coin list's lit word**
   (no items: TAKE opens the coin list at once; the original lights EXIT, TAKE's place in VIEW TAKE ... EXIT under the
   shared highlight, and Enter takes the lit word; ours lights SELECT: `op/pouch3`, `pouch4`; Talonius' Silver Blades
   money.pas TakeMoneyMenu, menucore.pas MenuVertical, read only; known-differences, the board).

## 30. The town's assassins and Marcus, the dice events with the roll set (main chat 279, 2026-12-22)

Frames and scripts in the lab's `data/c279/st279/` (README.txt); the original on olab (:91) by st278's `ev_orig.py`,
ours by `sbwin.sh` with `mem=`/`at=` keys. **The dice set in both:** RANDOM (op 8) and WRITE_MEM (op 9) take the same
operands, so `RANDOM top,[x]` patched to `WRITE_MEM v,[x]` gives the roll v: in the original in memory (`pokerand.py`:
the loaded block, found by its bytes, two copies for ECL1.32), in ours in a re-packed ECL1.DAX laid over the work copy
(`patchdax.py`, `sbwin.sh` with `ECLP=`).

1. **The assassins** (*seen*, save D, 15,12 from 15,11 S; ECL1.16 0xAF38, [4C2E] bit 4 clear, [4CD9] 0): SOME
   ASSASSINS ARE HERE ... THEY LEAP TO THE ATTACK. and picture 72: **equal** to the pixel; [4C2E] 4 after it in both.
   The fight not taken.
2. **Marcus' trap** (*seen*, save D, 15,10 from 15,11 N; 0xAD60, [4C2E] bit 2 clear; no Well needed): the symbol's
   page, the DAMAGE lines three to a page (PRESS ANY KEY, the last PRESS ENTER), the dark mage's three pages, then the
   fight: **equal** but the dice (the damage, the hit points; the fight's order is Combat's).
3. **The old man's tale and items** (*seen*, save D, 2,9 from 3,9 W; 0xB066 set 1, 0xB0A1 set 0 then 99): the tale
   (JOURNAL ENTRY 17; 51 with 2), the bone scroll case's page, the XP page (333 each), VIEW TAKE POOL EXIT, TAKE straight
   to SCROLL OF PROT DRAGON BREATH, the scroll's history (JOURNAL ENTRY 7), asleep, YOU LEAVE THE BUILDING; and the
   no-item branch: **equal** but one, fixed:
4. **Fixed, the time after a script's CLOCK** (*seen* twice: the item and the no-item branch; display): the tale's
   CLOCK 6, 3 (0xB09C) passes six hours, and the original's tale and sleep pages keep the time from before ("2,9 W
   00:19"; "06:20" in the second run); the new time shows only at the refresh CALL 0xB3C0 (YOU LEAVE THE BUILDING:
   "12:20") or the treasure's screen; ours showed it at once. Talonius' eclvm.pas EclClock (Silver Blades, Curse,
   Pool; read only): AdvanceTime, no redraw. Ours (ecl_vm.gd CLOCK, every game): in the square's event the line keeps
   the time it was drawn with (place_drawn, held: the refresh CALL draws it anew only with a redraw pending). Not
   seen: a CLOCK in a script that ends with no redraw after it (ours keeps the held time until a turn or a step, as
   chat 121's held line).
5. **The townhouses' greetings** (*seen*, save D, 8,2 from 8,3 N; 0xAAF2 set 0, 0xAB00 set 0, 1, 2): the gruff miner,
   the young woman, the tea: **equal**, each page and the walk after it.
6. **The ruins' paper** (*seen*, save G, zone 1, 8,14 from 8,13 S; ECL1.32 0xA2F6 set 0, [4C1B] 1, [4C4D] 128, [4C51]
   bit 8 clear): YOU FIND A PIECE OF PAPER ... JOURNAL ENTRY 57.: **equal**; [4C51] 8 after it in both.

The lab's DOSBox frames show one lab slip only: a second `sel.py BEGIN ADVENTURING` in the game moves the roster's
lit member (rows 4-5 in the old man's first frames), not a difference.

## 31. The Well's and the headquarters' step events left unseen (main chat 280, 2026-12-22)

Frames and scripts in the lab's `data/c280/st280/` (README.txt); the original on olab (:91) by st278's `ev_orig.py`
(BLK=33, 34), ours by `sbwin.sh` with `mem=`/`at=` keys; each event listed from its block's step ON_GOTO (ECL1.33
9B9D: 32 events, ECL1.34 9AEE: 46) against sections 16-30 (`evsum.py`, `ev34.py`).

1. **The headquarters' rooms** (*seen*, save J, flags poked to first visits): the captain at 8,0 (ATTACK / PARLAY /
   LEAVE, PARLAY: THE CAPTAIN REFUSES ..., LEAVE), and with [4C4D] 128 THIS IS THE OLD ADMINISTRATION BUILDING. and
   GUARDS ATTACK!; the warm key at 8,4 (THE KEY FROM THE COMMANDER'S OFFICE GROWS WARM ...) and with SEARCH on YOU HAVE
   FOUND A SECRET DOOR TO THE SOUTH! ([4C52] 255 in both); the watch officer's bedroom (OPEN WARDROBE); the two officers
   (AN OFFICER ... / ANOTHER OFFICER ... DISAPPEARS, [4C5A]); the officer's trunk (journal 43); the mess hall, kitchen,
   pantry, closet; the practice room (LEAVE); A STRONG FORCE PUSHES YOU BACK INTO THE POOL!; the inner sanctum's page
   (RETREAT); the noise and the maelstrom (RETREAT; HOLD GROUND: GARRET DETECTS THAT THE FORCE IS ILLUSIONARY!, WAIT:
   THE PUNY BAND OF ADVERSARIES RUNS AWAY!; the second visit: GARRET YELLS ...); the library (EACH CHARACTER RECEIVES
   400 ..., CLER SCROLL 3 SPELLS and two MAGE SCROLLs, the treasure's EXIT and THERE IS STILL TREASURE LEFT ...). **Every
   frame the same pixels** outside our automap (rows 14-15: the place line and SEARCH beside it, coordinates equal).
2. **The fight pages** (*seen*, one boot each, stopped at the page): YOU HAVE ENTERED A BARRACKS AREA. THE GUARDS
   CHARGE!, THE DOOR IS GUARDED. THEY ATTACK!, THIS IS THE ARMORY. BLACK CIRCLE GUARDS ATTACK!, the Well's SMALL RED
   DRAGONS ATTACK! and SUB-ADULT RED DRAGONS ATTACK! (the picture animates: ours' frame is one of the original's), the
   Well's wandering BLACK CIRCLE TROOPS ATTACK! and BANITES ATTACK! (both rolls set as section 30): **equal**. The fights
   not taken.
3. **The Well's answer for gems** (*seen*, save C with five members' gems set to 30 in the save, [4C63] 255, [4C64]
   144): THE WELL REQUESTS GEMS. YES: the gems pooled, 100 taken, the rest given back in party order (GARRET 30, DURGIN
   20, the others 0), A PARCHMENT SCROLL RISES ... JOURNAL ENTRY 68.; asked again, YES: NOT ENOUGH GEMS., A POWERFUL
   FORCE PUSHES YOU OUT (7,6): **equal**, the gems on each VIEW sheet too (0 pixels). The Well's picture animates.
4. **The maelstrom's roll never matters** (*code*): its check (9CF3) compares RANDOM 20 with [7C9E], which Silver's
   window has no case for (Talonius' Silver Blades eclmenu.pas SpecialReadZ1, read only): a plain cell, 0 in the
   original's memory (read in DOSBox), so the first member who is okay always sees through it; ours reads a plain cell
   there too, and its frames name GARRET as the original's.

Not taken: the fights; the Banite priest (after the factions' fight only); YOU FIND YOURSELVES BACK AT THE WELL ([4C62]
255 from a later area); the portals' YES (other areas); the HQ's random monsters ([4C4D] 255, after the inner sanctum).
No CLOCK without a redraw came up.

## 32. Into the Mines: the wheel lift, the temple level, the temple's door, the hole (main chat 281, 2026-12-22)

Frames and scripts in the lab's `data/c281/st281/` (README.txt); the original on olab (:91) from save G (43,36 E by the
shaft: m, Up, YES), cases by st278's `ev_orig.py` (`BLK=51`), ours by `sbwin.sh` (keys with `mem=C04E`/`C04F` after
each `at=`: the step reads the wall ahead and the square's byte as they were last written, in both games).
**The Mines' blocks:** ECL2.48 is only the wheel lift (no step events: its first visit sets the cells and goes on to
51; later visits ask MOVE TO WHICH LEVEL? SURFACE TEMPLE 1-9 B: 49 and 50 the levels, 51 the temple level, 32 the
surface); ECL2.51 runs the temple level (and other levels by [4C69]) on map 49: Up into a tunnel end (wall type 1) runs
the on-move script by the square's byte (THE MINE DEAD ENDS HERE., a jump to another tunnel end, RUBBLE BLOCKS YOUR
WAY., the hole at 15,11-14 E), wall type 9 the temple's doors (4-5,15 S), and the square script the lift (3,3, byte 61)
and the minotaurs (5,12, byte 49); ECL2.52 the Temple of Tyr; ECL2.64 the hole's area.

1. **The lift's arrival** (*seen*, code change, Pool unaffected): YES at the shaft runs CLEAR_BOX, NEW_ECL 48, whose
   init runs NEW_ECL 51: YOU HAVE REACHED THE TEMPLE LEVEL. **The original drops the shaft's big picture (PICTURE 113)
   for the explore frame and the party list with the view black inside its frame, and keeps the place line CLEAR_BOX
   drew ("44,36 E 18:24") through the page, the move mode's EXIT and the walking menu, until the first turn (50,50 N);
   the corridor is drawn once the page is done** (op/g1-g11). Ours kept the big picture over the page, drew the
   corridor and showed 50,50 at once. Talonius' Silver Blades eclvm.pas EclClearBox (the frame, the roster, the line)
   and NewEclDone (the map view after the init, the inits in turn with no redraw between), read only, as Curse's.
   **game.json `clear_box_redraws` and `arrival_view_after_init`** (two of Combat 183's item 3 keys, now seen), and in
   the shared code: CLEAR_BOX ends a full-screen picture (ecl_vm.gd `box_ends_big`, main.gd), CLEAR_BOX's line takes
   the status cells' square in a game with them (`EclVM.place_text`, main.gd `_clear_box_place`), a NEW_ECL from the
   init of a block entered with the line kept keeps it (ecl_vm.gd), and leaving move mode (E / Enter on EXIT) doesn't
   redraw the place line (main.gd). After: g1-g11 the same pixels but rows 14-15 (the time beside our automap).
2. **The temple level** (*seen*, code change): the minotaurs (THERE IS A GROUP OF MINOTAURS GUARDING THE TEMPLE
   ENTRANCE. ATTACK LEAVE; LEAVE: YOU LEAVE., the party back a square), the temple's doors (YOU ARE AT THE DOORS TO A
   TEMPLE. ENTER LEAVE; LEAVE), two dead ends (bytes 2 and 13), the tunnel at 3,6 S (byte 27) onto the minotaurs'
   square. **On YOU LEAVE.'s page the original's line still shows the square before the script moved the party back
   ("50,49 N"), 50,50 after the page's redraw; ours showed 50,50 at once:** the script restores 0x4CFD-E before the
   page, and ours took the line's cells when it noticed the move. Ours now takes them as the script found them
   (ecl_vm.gd `start_status`, main.gd `_stale_status`). After: every frame the same pixels but rows 14-15.
3. **The temple** (*seen*, code change): from 4,14 S a step and Up into the doors, ENTER: ECL2.52's init moves the
   party, CLEAR_BOX, CALL 0x2DCB, YOU HAVE ENTERED AN OLD TEMPLE. ..., YOU SENSE GOODNESS AND WELL-BEING IN THIS
   PLACE. (7,0 S). **The original draws the antechamber at the CALL; ours kept CLEAR_BOX's black view** (Talonius'
   Silver Blades and Curse EclCall redraw the view when the party moved or a picture, figure or sky changed: a redraw
   ends CLEAR_BOX's blank, ecl_vm.gd). After: the same pixels.
4. **The hole** (*seen*): Up into 15,11 E with [4CD9] 0: YOU STEP THROUGH THE HOLE., NEW_ECL 64: THE IMAGE OF A RAVING
   MADMAN FORMS BEFORE YOU. ..., THE IMAGE DISPERSES IN A PUFF OF SMOKE., the view at 0,12 E: **the same pixels.**
5. **Seen again after the changes** (Silver's other CLEAR_BOX sites): the opening (ECL2.17 CLEAR_BOX, NEW_ECL 16;
   chat 264's n1-n15: 0 pixels), the headquarters' pool (CALL, CLEAR_BOX, the hatchling: as chat 264's but the
   picture's frame), the mine's first visit and the shaft's NO (ECL1.32 9881: as chats 265 and 264).
6. **The test build** (section 19 item 5): `test.blocks` now [17, 16, 33, 32, 34, 48, 51, 52], card "to the Mines'
   temple", end THIS TEST BUILD ENDS HERE: THE REST OF THE MINES COMES NEXT. (the lift's other levels 49 and 50, the
   hole's 64 stop). areas.json: 2:51 The Mines: Temple Level, 2:52 The Temple of Tyr (P218; unconfirmed).

7. **The temple's step events** (*seen*, ECL2.52's square script 8203, 36 events by the square's byte on map 50;
   `nb52.py` a neighbour to step in from, `ev52.py` = ev_orig.py stopping at a menu left up; two boots from save G
   through the lift and the doors): **Derf** at 14,2 (TALK; the interrupt YES; journal 18; the staff's test; the Ring of
   Tyr, [4C85]; shooed out to 13,2), the chapel, the altar, the click at the door, the secret area, the treasury (the
   treasure's EXIT, THERE IS STILL TREASURE LEFT ..., NO), the supplies, the living quarters, the glowing wall, the
   kitchen, the tables, the aerial servant, the high priest's and head acolyte's rooms, the priest's room, the unused
   room, the paper (journal 65), the secret meeting room, the peephole (USE: the minotaurs search, set up camp), the side
   antechambers, the axe, the pews, the hidden base, the training room, the cache (the treasure's EXIT, NO), the spartan
   room, the noises, Vala's room, the muttering, the voice at the door, **the gateway** (PICTURE 94; NO, and YES: NEW_ECL
   33, the Well's 3,3 S): **every frame the same pixels** but Derf's and the gateway's animation frames and rows 14-15
   (the time beside our automap). Lab artefacts, not differences: a poke during a page (the original keeps its view
   and line until the page ends), and the lit member after the lab's Up on a page (NESSA in both when ours is given
   the same Up).

8. **A digit in a script's menu** (*seen*, code change, Silver only: `menus.digit_lights_word`): back at the lift from
   the temple level (a later visit: MOVE TO WHICH LEVEL? SURFACE TEMPLE 1 2 3 4 5 6 7 8 9 B, SURFACE lit), 1 lit the
   word 1 with GARRET (the first member) still lit, and Enter: YOU HAVE REACHED LEVEL 1. (block 49, 3,3 W). Ours took
   1 as End (DURGIN lit), SURFACE stayed lit and Enter went back to the ruins (BLACK CIRCLE FORCES ARE ON GUARD! and a
   fight). Talonius' Silver Blades (read only): MenuHorizontal lights the word a typed digit or capital starts, then
   with the remap hands 1-9 back as the keypad's keys; MenuHorizontalCharacterSelect gives those to SelectPrevNextChar
   (Up the member before, Down the next, others the first) and loops, so only a letter, 0 or Enter takes a word; 4 / 6
   move the light first when there are two words or more. Ours now the same (main.gd); frames L1-L8 equal but rows
   14-15 (lab `st281/op/L*`, `oursL2`). Champions keeps the old rule (not seen).

Not taken: the minotaurs' fights (5,12's ATTACK; the side antechamber at 3,0 after the peephole: Combat's), the
acolytes' rooms (events 17-19: no plain square beside them), the levels 1-9 past level 1's arrival (blocks 49, 50),
the hole's area (64) past its first page.

## 33. The Mines' levels 1-8 (main chat 282, 2026-12-22)

Frames and scripts in the lab's `data/c282/st282/` (README.txt). **The levels:** the lift's menu (ECL2.48 0x8130)
sends 1-4 to block 49 and 5-8 to block 50 (the level in 0x4C69, the block's own level 0-3 in 0x4C05), 9 and B to 51
(after 0x4C70; else THE WHEEL LIFT STOPS ABRUPTLY ...), TEMPLE to 51, SURFACE to 32. Levels 1-8 share GEO2 map 48: 61
tunnel ends (wall type 1; the square's byte 128 + n, n 1-61; 61 the lift at 3,3), six rooms with the byte 192-197, the
rest 128. **Each level is its own graph over the same map:** Up into a tunnel end runs the on-move jump by the level
and 0x4C6B (the tables at ECL2.49 0x99D7-0x9D5B); the square script runs the level's events by the square's byte
(per level a few tunnel ends: the dead adventurer, the umber hulks' wall, the freshly dug pick, the trapdoor, the
barricade, Oswulf's tomb, the teleporter ...) and the six rooms by level (lairs, barracks, storage boxes, the lizard
king, the wyvern's lair, the dead mage). Cases by `ev52.py` from real neighbours (`nb48.py`), the level by pokes
(0x4C05, 0x4C69; the flags 0x4C72-0x4C79 cleared); ours by `sbwin.sh` from save G through the lift (`base1.txt`).

1. **Equal** (*seen*; every frame the same pixels but the pictures' animation frames and rows 14-15, the place lines
   compared by text): level 1 (block 49): the dead adventurer (IGNORE), both dig spots (NO), the lift (NO), the six
   lairs (FLEE: YOU RUN AWAY., the party back a square), the umber hulks' page; levels 2-4: the trapdoor (THE DWARF
   NOTICES ..., AVOID), the barracks (IGNORE), the lairs (FLEE), the wyvern's lair (LEAVE); the lift to 5; levels 5-8
   (block 50): the storage boxes (SEARCH: NOTHING USEFUL; IGNORE), the dig (NO), the lizard king (RUN), the dead mage
   (IGNORE), the teleporter (LEAVE), the tomb's entrance (without the Ring of Tyr: PUSH YOU BACK; with it: THE RING
   OF TYR GLOWS), Oswulf's tomb's first page. 118 frames.
2. **The place line keeps the step's square** (*seen* twice, code change, Silver only): a step onto the lift (ECL2.49
   0x8412 writes 0x4CFD-E 50 before YOU ARE ON THE WHEEL LIFT. ...): the original's line keeps the square the step
   drew ("62,51 E" in one run, "51,50 E" in a second, the cells at 50,50) through the page, NO and the walking menu,
   and through YES, the level menu, NEW_ECL 48 and 50 and LEVEL 5's page. The walking loop draws the line after the
   on-move script and before the square's; the cells the square's script writes show at the next redraw (a turn, a
   step, a refresh CALL, a fight). Ours showed the cells as they stood (50,50). Now ecl_vm.gd `step_drawn` (the cells
   as a step's script found them) and `draws_seen` (refresh CALLs and fights), main.gd `_step_line_held`. After: the
   lift's frames equal; levels 1-4 and chat 281's temple level (keys7, keys8) as before.
3. **The test build** (section 19 item 5): `test.blocks` + 49, 50 (card "to the Mines' levels"); the hole's 64 still
   stops. areas.json: 2:49 The Mines: Levels 1-4, 2:50 The Mines: Levels 5-8 (P218; unconfirmed); since main 299 (P239, Jeremy 2026-12-24) a name a level by the
   lift's 0x4C69 ("levels": The Mines: Temple Level, Level 1 ... Level 10, on 2:49-2:51).

4. **The hole's area** (ECL2.64, GEO2 map 64; *seen*): through the hole from the temple level (chat 281's case), then
   from real neighbours (`nb52.py 64`): the screams (YOU HEAR SCREAMS FROM THE SOUTH., YOU SEE STAIRS DOWN TO THE NORTH.),
   the dwarf's illusionary wall (THE DWARF DETECTS AN ILLUSIONARY WALL TO THE WEST.), Vala's square (no Vala: nothing),
   the pyro-hydras (the madman's VERY GOOD! ..., PYRO-HYDRAS LOOM OVER YOU!, FLEE: back a square), the prisoner on the
   rack (LEAVE: AS YOU TURN TO LEAVE THERE IS A FLASH OF LIGHT ..., EXCEPT FOR THE MAGES AND DRIDERS., then a fight, not
   compared): equal but the pictures' animation frames, rows 14-15 and two lab artefacts (a frame taken while the
   original still typed; a poke during the madman's page). **The member lit at the arrival comes back** (*seen*, code
   change, all games): the lab's Up on the madman's page lit NESSA in both; once the arrival's square script ended the
   original lit GARRET again, ours kept NESSA. Talonius' Silver Blades and Pool eclvm.pas NewEclDone (read only) save the
   current member as the new block's init starts and make it current again after the init, the on-move and the square's
   script, unless one of them ran NEW_ECL. Ours now the same (ecl_vm.gd `arrival_pick`, `arrival_step`; main.gd
   `_arrival_square_event`). Then the riddles (lab answers r8, r18 and a wrong one: the fight's page; 13 frames, equal
   but rows 14-15) and the stairs down to 68 (15,7 E; 6 frames) and to 65 (12,0 N; 3 frames): equal. Not taken: the
   fights, the stairs back up to 51, and 65's and 68's own step events (listed in the lab, `st282/nb65.txt`,
   `nb68.txt`: next chat).

Not taken: the fights (the umber hulks, the lairs' ATTACK, the lizard men's patrols and barracks, the medusa's patrol:
Combat's), the random answers (the lairs' TALK and WAIT, the dig's gems, the random encounters on byte 128), the
treasures (the dead adventurer's SEARCH, the pouch, the tomb's chest), the barricade (5,1 is a tunnel end, reached
only through the tunnels), the levels 9 and B (block 51 by 0x4C70).

## 34. The Dungeon below the hole (65, 66), the stairs back up to 64, the Drider Base (68) (main chat 283, 2026-12-22)

Frames and scripts in the lab's `data/c283/st283/` (README.txt). The original on olab (:91) from save G through the
lift, the hole (st281 `cases9.txt`) and the stairs down (st282 `casesH6.txt`, `casesH5.txt`); cases by `ev52.py` from
real neighbours (`nb65.txt`, `nb68.txt`, `nb66.txt` by st281's `nb52.py`); ours by `sbwin.sh` (keys by `mkkeys.py`).
**The blocks:** ECL2.65 (GEO2 map 65, the square script's 40 events by the byte) and ECL2.66 (map 66, 34 events) are
the Dungeon's levels below the hole: the mad spirit's riddles hold their stairs (a wrong answer sends the party to the
Well, NEW_ECL 33; FIGHT brings his warders), the on-move runs the stairs (65: byte 1 facing S up to 64, byte 39 facing
W down to 66) and six teleport squares. ECL2.68 is the Drider Base (the compound: patrols by room, Sir Deric's rooms,
the kitchen, the slaves); 64's stairs at 15,7 lead there after the fighter's BE FRIENDLY / join page.

1. **Equal** (*seen*; every frame the same pixels but the pictures' animation frames, our automap and the clock beside
   it, rows 9 and 14-15): **65** the laughter (stairs down to the north), the moan, the deathly silence, the stairs'
   lines, the umber hulks (LEAVE), the mage (ATTACK: he vanishes, journal 62), the driders' loot (FLEE), the
   gyno-sphinx (FLEE; PARLAY: 20 PERCENT OF YOUR MONEY, LEAVE), the medusae and ettins' encounter menu (FLEE), four
   riddles answered (the madman, ANSWER, the page, the word typed: THE IMAGE DISPERSES ..., the stairs' line); **the
   stairs back up to 64** (1,10 S): 64's arrival puts the madman's ANSWER / FIGHT before the stairs at 12,0, its riddle
   answered: YOU SEE STAIRS UP TO THE NORTH.; **68** (by 64's stairs, NO to the fighter): the small empty cell, the
   plump humanoids (journal 58), the slaves (journal 70), the officer's quarters, the kitchen (RETREAT; INTERRUPT: the
   cook's page), the skeleton on the gems (RETREAT); **66** (by 65's stairs at 13,9 W): the stairs' lines, the cold
   corridor, the soft and strange noises, the tunnel to the ice, the umber hulks and the pyro-hydras (FLEE), the purple
   worm in the door (the page, FLEE), the fleeing giants (LET THEM PASS), the purple worms' chamber (FLEE), the hydra's
   gate (the madman's page, NO). 94 frames (65, 64, 68) and 31 (66).
2. **A second look** (Methods 10): the mage at 3,10 showed nothing in the original's first run right after the umber
   hulks' LEAVE (ours showed his page); a second boot fired him in both orders (`op/f60`, `g60`, `i60`): a lab
   artefact, not a difference. The pyro-hydras' square at 1,8 (65) fires in neither without the Amulet's flag (0x4C53).
3. **The test build** (section 19 item 5): `test.blocks` + 64, 65, 66, 68 (card "to the Dungeon below the Mines").
   areas.json: 2:64-2:66 The Dungeon, 2:68 The Drider Base (P218; unconfirmed).
4. **Levels 9 and B by the lift** (*seen*, code change, Silver only in effect): from the temple level the lift's 9
   without 0x4C70 set: THE WHEEL LIFT STOPS ABRUPTLY ... BLOCKING THE NINTH LEVEL., then YOU HAVE REACHED LEVEL 8.
   (ECL2.48 9ABC, block 50); from level 8 with 0x4C70 poked 1: 9, YOU HAVE REACHED LEVEL 9. (block 51, 0x4C05 0);
   from level 9: B (the letter takes the word), YOU HAVE REACHED LEVEL 10. (0x4C05 1); the dig spots on levels 10 and 9
   (NO). **Once the level's page is done the original's line still shows the square drawn at the step onto the lift
   ("50,50 W", "51,50 E"); ours showed the cells as the new block's arrival left them (49,50, 50,50):** ours took the
   arrival's square script for a step and drew its cells (NewEclDone runs it without the walking loop's redraw). Ours
   now keeps the step's line through a script's NEW_ECL (ecl_vm.gd `arrival_keeps_line`, main.gd `_init_and_arrive`;
   only games with status cells show a difference). After: the 22 frames (`oursL2`) equal; chat 282's levels 5-8
   (keysB), the hole (keysH) and this section's 65/64/68 and 66 runs as before. Level 9's and 10's own step events
   (ECL2.51's tables by 0x4C05 0 and 1: the lairs, the canary's tainted air, the minotaurs' cavern) not taken.

Not taken: the fights (the patrols, the medusae, the warders, the giants, the driders, the guards: Combat's), the
traps behind the images (a thief's random find, then a pit and a fight), the squares with no plain neighbour (65's
gyno-sphinx cell, 66's blind mage and cells, 68's slave pen), the secret word (66) and the treasures.

## 35. The Ice Crevasses (80), the Frost Giant Village (81), the castle's approach (82) (main chat 284, 2026-12-22)

Frames and scripts in the lab's `data/c284/st284/` (README.txt). The original on olab (:91) from save G as section 34,
then 66's stairs at 2,15 facing S (byte 31: NEW_ECL 80; `g80.txt`), 80's east exit at 3,5 (wall 10 facing E: NEW_ECL 81;
`g81.txt`), 81's guards with the giants' alliance poked (0x4CB7 1, YES: NEW_ECL 82; `g82.txt`); cases by `ev52.py` from
real neighbours (`nb80.txt`, `nb81.txt`, `nb82.txt`; `nb80.py <map>` reads GEO3); ours by `sbwin.sh`. **The blocks**
(ECL3, GEO3): 80 is the glacier's crevasses: one map run as four levels by 0x4C05 and 0x4C6B (the Mines' way: tunnel
ends, wall 5, jump by the tables at 0x9C2C-0x9DB1, RUBBLE BLOCKS YOUR WAY. past 127), the place line two counters
(0x4CFD-E) a step moves; its square script runs 53 events by the byte and level (the kidnapped woman's tracks, the
remorhaz, the frost giants and the Black Circle mages, the clerk's teleporter by 0x4CA8 255); its exits: wall 10 facing
E to 81, else to 66 (level 0) or 32. 81 is the Frost Giant Village (the guards, the rooms by the flags 0x4CAF-0x4CB4,
the doors BASH / EXIT, the ice boulders, the king; the guards pass an ally (0x4CB7) to 80 or 82). 82 leads to the
castle's gates (Oswulf's spirit and his staff, 0x4C86).

1. **Equal** (*seen*; every frame the same pixels but the pictures' animation frames, our automap and its clock, rows
   14-15): **80** the arrival from 66 (YOU NEED THE BRASS / SILVER / GOLD KEY., "88,90 E"), a walk of seven keys (the
   counters on the line), the tunnel ends (wall 5) on two levels, the dead bodies, the clerk's documents (journal 69),
   the tracks (KELVAN SPOTS ..., the split, the captors), the teleporter to the north, the scream, the frost giants
   (LEAVE; EAVESDROP, FLEE), the Black Circle's WAIT page; with 0x4CA8 255 (the woman along): her lines (SEE! I TOLD
   YOU ..., GO WEST!, IT'S TO THE NORTH!), the sharp voices, the on-move's WRONG WAY and I CAN'T GO THIS WAY! (the clerk
   slips away, the step after), the teleporter in the ice (her page, the gateway's YES / NO). 60 frames. **81** the
   arrival (YOU HAVE ENTERED A FROST GIANT VILLAGE ...), the guards' LEAVE (back to 80 at 3,5 W, its keys' page), the
   patrol (FLEE: YOU RUN AWAY.), the retreating guards, the dwelling, the common room, kitchen, pantry, supplies, the
   jail's outer room, the food room, the king's bedroom, the women and children (WAIT; TALK, DECLINE), the king (TALK to
   AGREE TO HELP / REFUSE). 33 of 41 frames; the others are lab artefacts: the ice boulders' damage (no seed: other
   members hit, then their HP) and one frame taken while the arrival's DELAYs ran. **82** the arrival from 81 (the
   frozen monsters' page, then CLEAR_BOX), the corridor of bodies, the rumble, the heavy traffic (KELVAN NOTICES ...),
   the louder noise, the castle's gates without the staff (a second run: the first poked the next case while the page
   typed; after the page both put the party back, "65,85 E", the box empty). 22 frames and 15 (the second run).
2. **CLEAR_BOX clears the text box** (*seen* twice, code change, Silver and Curse): 80's frost giants' LEAVE and FLEE
   (ECL3.80 0x8E75: the party moved, CLEAR_BOX, a redraw, the script ends): the original's box is empty under EXIT, ours
   kept the giants' page; 82's arrival (0x815F, CLEAR_BOX after the frozen monsters' page): the same. Talonius' Silver
   Blades and Curse border.pas (read only): EclClearBox's frame redraw clears rows 1-22, the text rows too. Ours now
   clears the text in games with `clear_box_redraws` (ecl_vm.gd CLEAR_BOX), after unseen text has typed out (as
   PRINT_CLEAR). After: the giants' frames and 82's arrival equal; the Curse list as before (the gate).
3. **The test build** (section 19 item 5): `test.blocks` + 80, 81, 82 (card "to the castle's gates"). areas.json: 3:80
   and 3:82 The Ice Crevasses, 3:81 The Frost Giant Village (P218; unconfirmed).

Not taken: the fights (the remorhaz, the kidnappers, the Black Circle, the village's rooms and king, the castle's
guards, the dragons: Combat's), the random encounters on byte 0, the doors' BASH (a random count), the treasures, the
pouch, 82's other events (the remorhaz at the teleporter, the hydras, the encounter menu, Oswulf with his staff), 96
(66's ice stairs by 0x4AC2) and the castle past 82.

## 36. The castle's approach finished (82), the castle's first level (96) (main chat 285, 2026-12-22)

Frames and scripts in the lab's `data/c285/st285/` (README.txt). The original on olab (:91) from save G as section 35
(`way82.sh`: the madman's pages answered, then MOVE before `s65`: out of MOVE mode Up moves the party list's cursor, the
selected member's line then differs in every frame, a lab artefact) and, for 96, `way66.sh` then 66's ice stairs at
12,13 facing S with 0x4CC2 poked to 1 (byte 20: NEW_ECL 96, arrival 15,9 W; `g96.txt`). Cases by `ev52.py` from real
neighbours (`nb96.txt`); ours by `sbwin285.sh` (st279's on a free display: Combat held :92), keys by `st283/mkkeys.py`
with the hand keys added. **Both blocks' step script is the block's second entry** (the listing's "on search"): LOOK
and a step run it alike; it reads the square's byte, the facing (C04D) and the flags.

1. **82, equal** (*seen*; the pictures' animation frames, our automap and its clock, rows 14-15 aside): the remorhaz at
   the teleporter (A TELEPORTER IS GUARDED BY THREE REMORHAZ. ATTACK / LEAVE; LEAVE puts the party back a square; again:
   THE REMORHAZ ARE STILL HERE.; ATTACK: YOU BACK UP TO MAKE ROOM FOR THE BATTLE., the place line one back, then the
   fight); **the hydras** (byte 35 at 1,14 fires only facing other than W, and the only way in from the east faces W:
   the party comes facing E by the tunnel fold from 14,8 (on-move tables 0x9C4F / 0x9BF7: byte 22 -> 1,14, level 0),
   CLOUD GIANTS AND WHITE DRAGONS ARE STANDING WATCH OVER SEVERAL HYDRAS ... ATTACK / FLEE; FLEE back to 14,8); the
   fighters' encounter menu (byte 33: COMBAT WAIT FLEE PARLAY at once; WAIT, PARLAY to 'LEAVE OR BE DESTROYED.' LEAVE /
   ATTACK, LEAVE to 14,6; FLEE to 14,6; met again: 'YOU HAVE DONE A FOOLISH THING. NOW FACE THE CONSEQUENCES.' and the
   castle guards' fight); **Oswulf's spirit with the staff** (0x4C86 1: A SPIRIT RISES FROM THE GROUND TO MEET YOU.,
   THE STAFF GLOWS ..., HE CONTINUES  AND YOU RECORD IT AS JOURNAL ENTRY 56., his weapons, EACH CHARACTER RECEIVES 666
   EXPERIENCE POINTS., the treasure: SILVER SHIELD +5, SILVER LONG SWORD +5; THERE IS STILL TREASURE LEFT ... NO).
   The remorhaz' picture (41) cycles three frames at the menu in both (six grabs of the original, eight of ours): a
   single frame's phase is timing. Fights compared to their first page only (Combat's).
2. **96, equal** (*seen*, 82 frames): the entryway (YOU HAVE ENTERED A HUGE ENTRYWAY ...), the iron face, the levers
   (A SMALL LEVER ... DO YOU PULL IT? YES / NO), the disorientation squares (8 and 9 swap the party across the level),
   the coal room, the giant armour, the garbage pit, the food store, the ovens; **the turning alcoves** (AS YOU ENTER
   THIS ALCOVE ... WAIT / FLEE; WAIT turns it: THE SHAKING ... THE DWARF REALIZES THAT THE ALCOVE HAS ROTATED., then
   the room by the column: the laughter, Bane's iconography, the rutabagas, the haunches, the iron, the statues); the
   gateway (YES / NO); **the dwarf at the forge** (three pages, HELP / KILL HIM / LEAVE; HELP: the forge lit, JOURNAL
   ENTRY 64, YOU TIRE OF HIS CHATTER AND MOVE ON.; LEAVE puts the party back); the cleric (SPEAK: JOURNAL ENTRY 67;
   IGNORE: HE WANDERS INTO A WALL ...); the traps' YOU HAVE DISCOVERED A TRAP! DISARM / SPRING / LEAVE. The traps are
   found when RANDOM 99 is under the party's best find-traps skill (PARTY_CHECK window 0xA7; DURGIN's record byte 80):
   the original found four of four, ours one of two and sprang the second (SCIMITARS SLICE OUT FROM THE WALLS.): dice,
   a lab artefact; the cases after it were taken again (the dwarf's HELP, ours96h).
3. **The test build**: `test.blocks` + 96 (82's gates with the staff, or 66's stairs once 0x4CC2 is set); 97 (the
   stairs up) and the gateway's 33 still stop. areas.json 3:96 The Castle (P218; unconfirmed).

Not taken: the fights (82's remorhaz, hydras, guards, cloud giants and dragons; 96's medusae, patrols, driders, priests,
basilisks: Combat's), 96's medusa with the scroll (byte 0, 21% a step: SIGN WITHOUT READING robs the party and sends it
to 64), the traps' DISARM and SPRING (dice), the stairway's Vala page (no VALA in save G's party), the alcoves' way back
from the rooms (bytes 4 and 5), the arrival from 82's gates; 97-99 (the castle's upper levels).

## 37. The castle's stairs and the middle level (97) (main chat 286, 2026-12-22)

Frames and scripts in the lab's `data/c286/st286/` (README.txt). The original on olab (:91): boot 1 from save G by
`st285/way82.sh` into 82, the gates with the staff (`g82s.txt`), then 96's alcoves (`s96.txt`); boot 2 by
`st285/way66.sh` and 66's ice stairs (`st285/g96.txt`) into 96 at 15,9 W, 96's stair pages (`s96b.txt`, 0x4CC4 4: the
medusa's 21% roll off), the stairs up into 97 and 97's pages (`s97.txt`, `t97.txt`, `z97.txt`). Ours by
`st285/sbwin285.sh` with `st283/mkkeys.py` (`k1.txt` from st284/keys4.txt, `k2.txt` from st284/base80.txt).

1. **82's gates and the arrival, equal** (*seen*, 6 frames): YOU ARE AT THE GATES TO THE CASTLE. DO YOU ENTER? YES / NO
   (wall 9 at 15,11-12 E; the page comes before the step's redraw: NO leaves the party on 15,11); YES: THE SPIRIT OF
   OSWULF BLESSES YOU AS YOU PASS., then 96 at 0,7 E and the entryway's page. The views of the frames before a step
   differ: the original keeps the view from before the lab's poked teleport (a second look: gy0 shows gn1's view), ours
   redraws at the poke (lab artefact; the same for the stair pages below).
2. **96's alcoves' way back, equal** (*seen*, 10 frames; bytes 4 and 5 with 0x4C04 / 0x4C05 set): AS YOU ENTER THIS
   ALCOVE ... WAIT / FLEE; FLEE back a square; WAIT: THE SHAKING ... THE DWARF REALIZES THAT THE ALCOVE HAS ROTATED.,
   the party a square on, turned (byte 4: 5,5 -> 5,6 N; byte 5: 2,10 -> 2,9 S).
3. **96's on-move pages, equal** (*seen*): off the map at 15,0 E YOU ARE AT A STAIRWAY HEADING UP. DO YOU CONTINUE?, at
   15,9 E HEADING DOWN, at 0,7 W YOU ARE ABOUT TO LEAVE THE CASTLE. DO YOU CONTINUE?; NO stays (at 0,7 the entryway's
   page follows once); UP's YES: 97 at 15,0 W. The medusa (byte 0, 21% a step until 0x4CC4 bit 4) came once in boot 1
   after the stairs' NO: SIGN WITHOUT READING robbed the party and sent it to 64 (dice: not compared).
4. **97, equal after one fix** (*seen*, 65 frames): the voice at 15,0 (YOUR PUNY SKILLS ...), the rubble and the pit
   (flags set), the ballista bolts, the lever (NO; CHECK FOR TRAPS, LEAVE IT ALONE), the sign (RETREAT; CHECK FOR TRAPS,
   RETREAT: the page stays up over EXIT), the iron golems' magic mouth (SPEAK a wrong word: DON'T RESPOND, FLEE;
   STEELEYE: THE IRON GOLEMS MOVE ASIDE.), the stairs (THIS STAIRWAY LEADS DOWN / UP. DO YOU CONTINUE?), Sargatha
   (YOU HEAR SOMETHING TO THE SOUTH., WAIT / GIVE CHASE; GIVE CHASE three squares on, the corner's flagstone, 64's
   cell at 0,11 N), **the storm giants** (PARLAY, BUY IT, WHO WILL BUY THE MAP?, JOURNAL ENTRY 36). **Fixed (code):**
   ours said THAT CHARACTER IS UNABLE TO. at the giants' WHO: 96's stairway square had run its Vala loop (LOAD_CHAR 6
   and 7 past a party of six) and ours' one-shot not-found flag (Curse's) was still set. Silver Blades' WHO clears it
   and its read doesn't (Talonius' Silver Blades EclWho, SpecialReadZ1, read only): rules who_clears_not_found and
   not_found_sticks (ecl.json). Rerun (ours2b): every frame equal but the clock and a page caught typing.
5. **The test build**: `test.blocks` + 97; 98 (97's stairs up) and the gateway's 33 still stop. areas.json 3:97 The
   Castle's Middle Level (P218; unconfirmed).

Not taken: 97's fights (the hydras, driders, giants, cockatrices, golems, Sargatha's WAIT: Combat's), the traps by dice
(the collapse, the floor, the bolts, the lever's YES, the sign's ADVANCE, the corner's flagstone found), the storm giants'
REFUSE / ATTACK, the lab and the caches (treasure), 98-99.

## 38. The castle's upper level (98) and the place line through an on-move's NEW_ECL (main chat 286, 2026-12-23)

The original on olab (:91), boot 3 (`st286/run3.sh`): save G to 96 as section 37's boot 2, 96's stairs up, 97's stairs
up (`g97.txt`) into 98 at 0,15 E, 98's pages (`s98.txt`; the keys poked: 0x4CDE brass, 0x4CDF silver, 0x4CE0 gold), then
through the medusa door into 99. Ours `k3.txt` (ours3, ours3b).

1. **98, equal** (*seen*, 72 frames): the floor's message (CHISELED INTO THE FLOOR ... THE SANCTUM OF THE DREADLORD ...),
   the two signs, the three ornate doors (the door's two pages, YES / NO, WHO WILL TRY THE DOOR?, WHICH KEY DO YOU
   PLACE IN THE LOCK? with the keys held: PICK LOCK / EXIT alone, or the key's word; the right key: THE DOOR SLIDES OPEN
   ..., THE HYDRA GROWLS ..., THERE IS AN AUDIBLE CLICK ...), the lich (FLEE back; LET LICH ATTACK FIRST: the meteor
   storm explodes harmlessly), the treasure trove's gateway (LEAVE), the lightning door (LEAVE), the iron statues
   (LEAVE), the magic mouth (LEAVE; SPEAK OSWULF: PASS BROTHER ..., CONGRATULATIONS THE PARTY GAINS EXPERIENCE!), the
   stairs (YOU HAVE FOUND A STAIRWAY DOWN. DO YOU TAKE IT?). Only the stair pages' views (the poked teleport, section
   37 item 1) and a picture's animation phase differ.
2. **Fixed (code): the place line after an on-move's NEW_ECL.** Through the medusa door (6,1 W, the door open) 98's
   on-move does CALL C01E (to 5,1) and NEW_ECL 99, whose init has no refresh CALL: the hydras' page (WITHIN THIS ROOM
   ARE SOME OF THE LARGEST HYDRA ...) stands under "6,1 W 18:41" in the original; ours showed 5,1 W. Silver Blades'
   Up prints the line for the square the party stands on before the on-move runs, and NewEclDone prints none (Talonius'
   Silver Blades explore.pas, eclvm.pas, read only): game.json on_move_new_ecl_keeps_line, chat 119's off-map rule for
   any on-move that leaves the block. Rerun (ours3b; ours1b for 82's gates, whose 96 init refreshes): equal.
3. **The test build**: `test.blocks` + 98; 99 (the medusa door: the hydras' fight at once, Combat's) and the gateway's
   33 still stop. areas.json 3:98 The Castle's Upper Level (P218; unconfirmed).

Not taken: 98's fights (the warrior in gold, Sargatha, the statues' SMASH, the trove's ATTACK / TAKE LOOT, the doors'
wrong keys and PICK LOCK), the dice (the cold's messages at 8% a step, the trap at byte 17, the lightning door's PICK
LOCKS / BASH / TOSS, the mouth's FORCE DOOR, the statues' READ), 99.

## 39. The Dreadlord's level (99): its first pages (main chat 286, 2026-12-23)

The original, boot 4 (`st286/run4.sh`): as boot 3 to 98, through the medusa door with the hydras' flag set (0x4CDC 64:
their fight skipped) into 99 (5,1 W; 99 uses 98's map), `s99a.txt`, back into 99 (`g99i.txt`), `s99b.txt`. Ours
`k4.txt` (ours4, with sections 37-38's fixes).

1. **Equal** (*seen*, 21 frames): the arrival under the step's line ("6,1 W", twice: section 38 item 2's second and
   third looks); THE TELEPORTER IS DEAD AND LIFELESS. (byte 22 with 0x4C63 0); the Dreadlord's image (byte 6: AS YOU
   ENTER, AN IMAGE OF THE DREADLORD APPEARS ... EXPLORE ROOM / LEAVE; LEAVE back a square); byte 21 east through the
   door back to 98 (on-move CALL C01E, NEW_ECL 98: 98's init has no refresh, so the door's pages come under "5,1 E";
   0x4C05 is a per-visit byte, so the door asks again: NO); the Dreadlord himself (bytes 1-5: COLD AIR ASSAULTS YOU
   ..., 'SO, MY WOULD BE EXECUTIONERS ...', 'YOU STAND WITHIN GROUND CONSECRATED TO BANE ...', then the fight).
2. The fight's first screen differs by its dice (the first figure to act: KELVAN in the original, ALWYN in ours after
   the Dreadlord held GARRET): Combat's, compared to the page only.

Not taken: 99 in the test build (its fights and the ending after them unseen: the gem, the spirits, the gate in the
north-west corner, the gateway's YES / NO), the hydras' fight, the secret door (dice).

## 40. The Dreadlord's level (99) after the fights, the gateway to the Well (main chat 287, 2026-12-23)

The original, boot 5 (`st287/run5.sh`): as boot 4 to 98, through the medusa door with the hydras' flag set (0x4CDC 64)
into 99, then `s99c.txt` with the fights' flags poked (no save after the Dreadlord's fight was found). Ours `k5.txt`
(ours5). 15 frames compared; the four flagged differ only in the pictures' animation phase (rows 3-13 of the picture).

1. **Equal** (*seen*): byte 6 with 0x4CDD 2 (the gem's fight won) and bytes 1-5 with 0x4CDD 3 (the Dreadlord dead)
   show nothing; byte 22 with 0x4C63 set: once skipped while 0x4C2A is set (the arrival through the gate), then
   picture 95, HERE STANDS A GLOWING GATEWAY. DO YOU ENTER? YES / NO; NO back to the walking menu; YES to the Well
   (block 33, 4C62 12) at 12,12 N.
2. 99 joins the test build (game.json test.blocks; areas.json 3:99, P218, unconfirmed): its way out (98, 33) are in.

Not seen: the pages after the gem's fight (ECL3.99 0x8600-0x881D: the gem shattered, the two spirits, Oswulf's words,
the gate in the north-west corner), which need that fight won in the original (a save after it, or a won fight); the
fights (Combat's); byte 23's secret door (dice); the rest with 0x4CD9 1 (no guards).

## 41. ECL1.3: the title's demo (main chat 288, 2026-12-23)

The last block not in the test build. `tools/ecl.py dis ECL1.DAX 3` (746 of 747 bytes, no error; lab
`data/c288/st288`): only its init does anything (rest, move and search EXIT). Who loads it (*code*, Talonius' Silver
Blades v1.3 fixmain.pas and eclvm.pas, read only): after the credits the version line's menu offers PLAY DEMO with D
as the default key and a timeout; D sets the demo mode, and with the previous-block cell [4BF2] 0 the game loop loads
block 3 (not the opening 17), then removes every member after the script; the demo's fight runs with no one at the
keys. No NEW_ECL anywhere names 3: in play it is unreachable.

1. **The script** (*files*): [4BE7] 1 and [4BE8] 1 (the third pieces slot, section 4), the Well's map 33 and deco
   10,11,19, the party at 5,4 S, NPC_ADD 51, 50, 52, YOUR GOAL IS TO LOCATE THE SOURCE OF A MYSTERIOUS HORDE OF
   MONSTERS..., steps, MANY SEEK TO IMPEDE YOUR EFFORTS ..., a sprite and SUCH AS THE DEADLY RED DRAGONS., LOAD_MON
   6,2,6 and COMBAT, more steps and turns, pictures 87, 113, 112, 60, 89 with five pages (the Well of Knowledge, the
   depths, evil plans, magic, gold and gems, OLD FRIENDS ... THE SECRET OF THE SILVER BLADES.), then PROGRAM 3.
2. **Seen in the original** (*seen*, a fresh boot with no keys, `st288/demo.sh`, a grab every 4 s, `st288/demo/`,
   text in `demo.txt`): the version line and PLAY DEMO from 63 s; the demo starts by itself at about 90 s: CAPET,
   SIEGLINDA, AVEROES in the party list, 5,4 S, the first page (frame 090); 7,7 S and the Well page under its
   picture (102); the fight with two red dragons, AVEROES casting LIGHTNING BOLT (266); after PROGRAM 3 the title row
   SECRET OF THE SILVER BLADES PLAY DEMO again and the demo once more: three cycles in 287 s (about 85 s each),
   the second look being the later cycles (262-279 against 90-106).
3. **Ours** has no demo (Curse's title demo was left out by the Lead's ruling (a), 2026-12-12 04:30): listed in
   docs/known-differences.md. Nothing to compare; ours' PROGRAM 3 stays a no-op (the script goes on).

With 3 read, every block of ECL1-3 has been read and every block play can reach is in the test build.

## 42. Two of Combat 183's 'as Curse' keys seen: start_speed and typing_ms (main chat 289, 2026-12-23)

Combat 183's keys42 (Talonius' Silver Blades, read only) set each of Curse's keys for Silver once it is seen. This run
took the two a new game settles (lab `data/c289/st289`).

1. **start_speed 4** (*seen*): the original from a fresh boot (olab), ADD CHARACTER from CURSE (ALWYN), BEGIN
   ADVENTURING, the opening pages, New Verdigris 3,3 S 00:00, ENCAMP ALTER SPEED: GAME SPEED = 4 (0=FASTEST
   9=SLOWEST) (`speed_ng.png`; *code*: gameinit.pas sets 4, as Curse's). Ours' Silver started at Pool's 1:
   game.json `start_speed` 4.
2. **typing_ms 3** (*code*: textrend.pas, PRINT types with Delay(speed x 3), as Curse's; Pool's 10). *Seen* (filmed
   every ~0.12 s, `ng/film*.log`): the letters scale with the speed: about 3.6 ms a letter at speed 4 (the two
   opening pages, 83 letters in 0.30 s and about 40 a grab), 7.9 ms at speed 9 (3,4's WELCOME BACK page, 56 letters
   in 0.44 s, SLOWER five times in ALTER SPEED). So the lab's DOSBox (15000 cycles) runs the game's Delay at about
   0.3 of its milliseconds; Pool's 10 would be 40 ms a letter at 4, far off. game.json `typing_ms` 3 (the rule, as
   Curse's, whose 3 was also read, not filmed); the Lead's (a) (2026-12-23 07:02): ours keeps the rule, for Silver and Curse;
   the film's rate is listed in docs/known-differences.md.

The SAVE folder put back afterwards (st276/clean.sh SAVE_SAME). The other keys still wait on their own sightings.

4. **The test card dropped** (the Lead's (a), 2026-12-23 05:47: its job, stopping unchecked blocks, is done, and
   Jeremy is playing Silver): game.json's `test` is now empty (no card, no blocks), kept only because a test build
   lists a lab-only game by that key (game_library.gd); seen in a lab copy (`st288/lt/tc.gd`, GBR_TEST_BUILD=1):
   Silver listed, card empty (the launcher reads Playable), test_stops false for 99, 3, 1. Not seen stays as
   section 40 says: the pages after 99's gem fight.

## 43. A third of Combat 183's 'as Curse' keys seen: parlay_col (main chat 290, 2026-12-23)

Lab `data/c290/st290` (README.txt). Block 66 (the dungeon's lower level) has a PARLAY (ECL2.66 8D07) behind byte
11's ENCOUNTER_MENU (8C59: A MAGE APPROACHES. / YOU SEE MAGES AND FIRE GIANTS.), unseen before (section 34 left it with
the fights).

1. **parlay_col 1** (*seen*): the original (olab) from save G by st285/way66.sh, then st284/ev52.py at 13,1 entered
   from 14,1 facing W ([4C9B] poked 0): YOU SEE MAGES AND FIRE GIANTS., COMBAT WAIT FLEE ADVANCE; ADVANCE: A MAGE
   APPROACHES., COMBAT WAIT FLEE PARLAY; PARLAY: row 24 reads " HAUGHTY SLY NICE MEEK ABUSIVE", column 0 blank in two
   grabs (`op/par1.png`, `par1b.png`; 36 and 32 lit pixels in columns 1-2), as Curse's (*code*: Talonius' Curse
   EclParlay, read only). Ours' Silver drew it at column 0 (Pool's default): game.json `parlay_col` 1. After: ours
   (st283's keys to 66, then the same square, ADVANCE, PARLAY; `ours/`) equal on all four frames outside row 15's clock
   (18:25 vs 18:26: the original ran another square first, lab artefact) and our automap.

The SAVE folder put back afterwards (st276/clean.sh SAVE_SAME). The parlay's answers (8D15: the mage's warning or the
fight) not taken. The other keys still wait on their own sightings.

## 44. A fourth of Combat 183's 'as Curse' keys seen: pic_load_blanks_bottom (main chat 291, 2026-12-23)

Lab `data/c291/st291` (README.txt). No new DOSBox run: chat 289's film of the original's new game (`data/c290/st289/ng`,
speed 9) already holds the moment.

1. **pic_load_blanks_bottom true** (*seen*): the original, 3,5 N to 3,4 (ECL1.16 8FDA: PICTURE 80, the innkeeper, then
   PRINT_CLEAR 'WELCOME BACK. ...'), filmed by st289/typefilm.py (`ng/fs7.log`): row 24 reads EXIT (MOVE) at 0.00 s,
   LOADING...PLEASE WAIT at 0.16 s, **blank** from 0.23 s to 0.67 s while the page types (15 -> 71 letters), then PRESS
   <ENTER>/<RETURN> TO CONTINUE at 0.75 s. As Curse's (*code*: Talonius' Silver Blades portrait.pas LoadAnimation,
   read only, via Combat 183's keys42). Ours' Silver (Pool's default) kept EXIT lit through the page: ours from save D
   (st278's town keys to 3,5, then up) filmed from outside by `ofilm.sh` (ffmpeg x11grab, 30 fps; the keys' replay
   waits for idle, so a `shot=` can't fall mid-page): `ours1/key/f0255.png` EXIT with BEEN SU typed. Content: game.json
   `pic_load_blanks_bottom` true. After: `ours2/key/f0189-0191` row 24 blank while the page types, then PRESS
   <ENTER>/<RETURN> TO CONTINUE (`tb.py`: text-box and row-24 lit pixels per frame).
2. The 0.1 s LOADING...PLEASE WAIT itself isn't drawn (ours loads at once, as ours' Curse): known-differences.md.

The other keys still wait on their own sightings.

## 45. A fifth of Combat 183's 'as Curse' keys seen: picture_drops_keys (main chat 292, 2026-12-23)

Lab `data/c292/st292` (README.txt): `pdk.py` puts the party on 3,5 N (save D, block 16, MOVE) and steps into 3,4
(ECL1.16: PICTURE 80, the innkeeper, WELCOME BACK, then a second page, I DON'T KNOW IF YOU HAVE EVER BEEN TO YULASH
... JOURNAL ENTRY 47); `runs.sh` boots the original fresh for each case.

1. **picture_drops_keys true** (*seen*, three runs and a control): Up written into the BIOS buffer (0040:001E-003D);
   once the game has read it, Return written **21 ms** or **51 ms** later: both runs, the Return leaves the buffer at
   **87-88 ms** (the same moment: the load's flush) and WELCOME BACK waits at PRESS <ENTER>/<RETURN> TO CONTINUE
   (`run_w0.02.log`, `run_w0.05.log`, `end_w0.0*.png`). Control: Return at **163 ms**, after the load, stays in the
   buffer until 0.42 s and answers WELCOME BACK's PRESS: the second page comes up (`run_w0.15.log`). As Curse's
   (*code*: Talonius' Silver Blades portrait.pas LoadAnimation and blit.pas LoadPic end with FlushKeys, read only).
   Content: game.json `picture_drops_keys` true (ours' Curse rule, EclVM.keys_dropped; Curse's own sighting main 198).
   Ours not filmed: ours' keys' replay waits for idle, so it can't type mid-step, and ours loads the picture at once.
2. Lab lessons: XTest keys (`keys.key`) take about 0.1-0.3 s each to reach the BIOS, too slow to land inside an 80 ms
   load (`run_ahead.log`: the Return arrived after the load and was kept); Up and Return written together are one read
   (chat 127's burst: `run_mem.log`), so write the second key only after the game has read the first.

The other keys still wait on their own sightings.

## 46. A sixth of Combat 183's 'as Curse' keys seen: load_recalcs_record (main chat 293, 2026-12-23)

Lab `data/c293/st293` (README.txt): `poke.py` writes stale cached fields into a save copy's member file (NESSA,
CHRDATD5.SAV: movement +0x1B6 = 3, load +0x19B = 5, THAC0 +0x1AA = 30, AC +0x1AB = 40; the save's own are 12, 171,
41, 54); `lrr.py` reads the party's records in the original's memory (the list at DS:0x7D3C, the next at +0x19D).

1. **load_recalcs_record true** (*seen*, two looks): the original (olab, `st264/oboot.sh d`) at the walking menu held
   NESSA's **12, 171, 41, 54** in memory (`lrr_orig.log`), the other five as saved; her VIEW (a second look):
   ARMOR CLASS 6, THAC0 19, ENCUMBRANCE 171, MOVEMENT 12 (`nessa_view.png`). Ours (`sbwin293.sh`, POKE=CHRDATD5.SAV;
   load D, ENCAMP, SAVE D) wrote her record back with the stale **3, 5, 30, 40** (`ours1`); its VIEW showed the
   live values, so the sheet hid it, but a fight's movement and the cached THAC0 / AC were the save's.
   Code (main.gd's loader): Curse's branch now runs only outside Silver Blades; Silver's branch, after
   SilverRules.recalc, runs PartyMember.refresh_load_word when the key is on (the load word, the cached movement, the
   THAC0 / AC cache unfrozen). Content: game.json `load_recalcs_record` true. After it ours wrote **12, 171, 41, 54**,
   the other five unchanged (`ours2`), as the original's memory.

The other keys (walk_hold_ms, placement_map_walls, deco_from_script, mirror_stands_up, camp_keeps_square, npc_add,
share_spare_one, monster_colour_dice) still wait on their own sightings.

## 47. A seventh of Combat 183's 'as Curse' keys: deco_from_script, inert in Silver (main chat 294, 2026-12-23)

Lab `data/c294/st294/lt` (README.txt in st294): `tc.gd` lists each Silver block's LOAD_AREA_MAP and LOAD_AREA_DECO,
`tc3.gd` each block's NEW_ECL targets (ECL1-3, ours' EclScript over olab's files).

1. **deco_from_script true** (*code*, Combat 183's keys42 from Talonius' Silver; no sighting can differ): the key
   picks the running script's walls over the first script found for the map. In Silver every map loaded by two
   blocks takes the same walls (33: 1.3 and 1.33, 10 11 19; 49: 2.48 and 2.51, 1 2 127; 98: 3.98 and 3.99, 13 14
   127); the blocks that load no map (2.17, 2.49, 2.50) load no walls either; 3.81 loads map 81 with no
   LOAD_AREA_DECO and is entered only from 3.80 and 3.82 (both 3 127 127, the walls ours takes for 81 without the
   key). So ours draws the same walls with the key on or off; set as Curse's for content packs built on Silver.
   Not seen in DOSBox (nothing to see).

monster_colour_dice: the mine's fight's first frame (main 265, `data/c265/st265/cmpM4.png`) already shows the same
monster colours in both, so it settles nothing (section 48 settles it at a join).

## 48. Three more of Combat 183's 'as Curse' keys seen at SIR DERIC's join: npc_add, monster_colour_dice, npc_cpic_icon (main chat 294, 2026-12-23)

Lab `data/c294/st294` (README.txt). The way in: `st264/oboot.sh g`, `k.py` m up enter enter (block 51), `BLK=51
ev52.py st283/hol.txt` and two Enters (the madman's pages, block 64), `BLK=64 ev52.py st294/d68.txt` (chat 283's s68
with YES: ECL2.68's init at 15,7, BE FRIENDLY, Enter, YES: NPC_ADD 78, 100). `npc.py` dumps the party's records from
memory; `cmpnpc.py` compares a saved SIR DERIC with the original's (`origJ`, SAVE J) and MON1CHA 78.

1. **npc_add.record_kept true** (*seen*, two looks): after the join his record in memory (`npc_after.log`) and in the
   original's SAVE J (CHRDATJ7.SAV) held **random id 0x12B = 78** (the monster's id; the record's 0), the side byte
   0x1A8 0 and the NPC byte 0xFF 178 as the record's. Ours (Pool's join) drew 125 (`ours0`). Code (main.gd
   _add_npcs): the kept join wrote the id at Curse's game offset 0x126 (in Silver's record the unarmed dice); it now
   takes the game's own "random id" offset from record.json (Curse 0x126, Silver 0x12B).
2. **monster_colour_dice false** (*seen* at the join; Combat 183's reading for LOAD_MON): the original kept his icon
   size (0x156) and colours (0x157-0x15C) at the record's 0; ours' load_monster drew size 2 and five d6 colours.
   Fights draw CPIC icons, which the colours don't change (main 265's mine fight frame was equal with the dice on).
3. **npc_cpic_icon true** (*seen*): in the guard station's fight (2.68 event 2, 6,8 N; `f2.txt`) the original drew
   him as a monster figure (`op/f2fight.png`), not as a character; ours with the key: the same figure
   (`oursF1/fight.png`; the placement differs, as listed for the mine's fight).

After them ours' saved SIR DERIC equals the original's but for four bytes the original's join works out and ours
leaves 0: 0xE6 (attack level) 10, 0x155 6, 0x161 14, 0x199 (hands) 1 (`ours1`; listed in known-differences.md).
0x155 is the order slot (the other members hold 0-5 in both; Talonius' Silver saveload.pas AddCharToParty, read only,
gives the first free one); its RecalcClassStats (for an NPC byte over 127) sets neither attack level nor hands; 0x161
varies member to member. Ours reads none of the four, so they stay listed. The
others (walk_hold_ms, placement_map_walls, mirror_stands_up, camp_keeps_square, share_spare_one) still wait on their
own sightings.

## 49. The last five of Combat 183's 'as Curse' keys: share_spare_one, walk_hold_ms and camp_keeps_square seen, placement_map_walls and mirror_stands_up inert (main chat 295, 2026-12-23)

Lab `data/c295/st295` (README.txt). A poked save copy: save C's GARRET (18/100, cap 4500) given 3770 copper
(`pokeg.py`; the load recalculated at the load to 4482, `coins.py` on the original's memory), so after his part of a
share he has 2 of room. The way in: `st264/oboot.sh c`, `k.py m`, `BLK=33 ev52.py st295/sh.txt` (the Well's pouch at
2,7: 100 gems, two Enters to VIEW TAKE POOL SHARE EXIT), `k.py s`.

1. **share_spare_one true** (*seen*, two looks): 100 gems among six (16 each, 4 over), the first pass in party order.
   The original gave GARRET his spare at 2 of room (Curse's test: one coin must fit) and the last spare went to TOMAS:
   GARRET 18, DURGIN, ALWYN, TOMAS 18, NESSA 17, KELVAN 16 (memory, `orig_coins.txt`; his VIEW, the second look:
   GEMS 18, ENCUMBRANCE 4499, `o_view.png`). Ours (Pool's test: the whole remainder of 4 must fit) passed him over:
   GARRET 17, NESSA 18 (`ours0`). Talonius' Silver money.pas ShareMoney (read only) has CheckOverload(p, 1).
   Content: game.json `share_spare_one` true (CoinPile.spare_test); ours then GARRET 18, NESSA 17 (`ours1`).
2. **walk_hold_ms {step 30, turn 25}** (*seen*, two bursts each; a second boot of save C, `k.py m`, in the Well from
   6,6 S; `burst.py`, Combat 124's method: keys by XTest, the square and facing at DS:0x89D7 polled every 1 ms): Up
   every 0.04 s took **4 of 4** steps (0.035-0.041 s apart), every 0.02 s **3 of 4**; Left every 0.02 s **4 of 4**
   turns (0.019-0.022 s apart). Curse's measures (Combat 124) are the same; Pool's holds (0.3 s, 0.16 s) would take
   one or two. Content: game.json `walk_hold_ms` as Curse's (main.gd _walk_hold). Pace only.
3. **placement_map_walls true, content only, inert** (*code*): the key acts only on a fight after a load with no map
   up (ours' _no_map: a save with the 3D flag 0 in a view_from_flag game). Silver Blades never leaves the 3D view
   (section 3: no script writes 0x4BE6, every save holds 1), so no sighting can differ; set as Curse's, as
   deco_from_script (section 47).
4. **mirror_stands_up true, content only, inert** (*code*): the key acts only with zone 1's mirror flag set (ECL
   0x6DE6; Talonius' Silver postcbt.pas DetermineCombatResults, read only, mirrorDuel). No Silver script names it
   (`data/c295/st294/lt/tc5.gd` over ECL1-3, 15,432 instructions: no operand in 0x6DE0-0x6DEF but 1.16's WRITE_MEM to
   0x6DE2, none in 0x7EE0-0x7EEF; the same scan over Curse finds Hap's lava tube, 5.50, writing 0x6DE6). Set as Curse's.

5. **camp_keeps_square true** (*seen*, two boots; live in Silver: its scripts WRITE_MEM the party's square often,
   `tc6.gd`): save C at 6,6 S holds the square's byte 0x1A; `mv.py` moved the party in memory to 6,10 (DS:0x89D7-8
   and the ECL cells, not the byte; the place line read 6,10 S), then ENCAMP, SAVE J: SAVGAMJ.DAT bytes 0x1401-0x1407
   **06 0A 04 00 1A 02 02** (`origJ/`); a second boot to 6,8: 06 08 04 00 1A 02 02. Ours (`kc.txt`: at=6;10;2, then
   0xC04F poked back to 0x1A, as a script's move leaves it) synced the map's byte on the camp: **06 0A 04 00 00**
   (`oursC1`). Content: game.json `camp_keeps_square` true; ours then 06 0A 04 00 1A 02 02 (`oursC2`). (The rest of
   the file differs only in the leftover memory after the names' strings, as listed.)

With these every key of Combat 183's keys42 is set in Silver's game.json.

## 50. Spiritual Hammer's GAINS AN ITEM line in camp, every game (main chat 296, 2026-12-23)

Section 24 left the line unbuilt. The effect handler (Talonius' Pool v1.3, Curse and Silver Blades EffSpiritualHammer,
read only) prints "<name>" / "GAINS AN ITEM" and pauses (game speed x 100 ms) only when it makes the hammer (none
carried, under 16 items), in camp and in a fight alike. DOSBox, camp MAGIC, CAST, frames grabbed while the line shows
(the waiting k.py never sees a timed line: `st296/shotburst.py` for olab, `st296/pburst.py` for Pool's lab on :99):
- Silver Blades (st270's save J, ALWYN's slot poked to 28: `st296/ham.sh`): ALWYN CASTS / SPIRITUAL HAMMER (rows 19-20),
  then ALWYN / GAINS AN ITEM (rows 18-19), then the list; seen twice (frames `st296/op/h2`, `i1`).
- Pool (check 209's start in slot G, CEDRIC; ALTER SPEED from 0 to 4 first: at 0 the window opens and clears within a
  frame): CEDRIC CASTS / SPIRITUAL HAMMER, then CEDRIC / GAINS AN ITEM (`st296/op/t3`, `t16`), then the list.

Ours showed the cast's line only. **Fixed for every game** (spell_caster.gd: `_hammer_on` returns whether it made the
hammer; `cast_outside` adds "<NAME> GAINS AN ITEM", shown as the other name lines; headless `st296/ham2.sh`: made
true, a second time false, at 16 items false). Curse is from its reconstruction (the same routine as the two seen).
**In a fight** the line is Combat's (combat_spells.gd, combat.gd's round-end remake: the board's request).

## 51. The Dungeon's secret word (66) and keys (64, 65); the staff of Oswulf's pieces (49, 50); level 9's canary (51) (main chat 301, 2026-12-24)

Lab `data/c301/st301/` (`w66.txt`, `w66b.txt`, `ev66*.log`, `op/` the original's frames; `keys66.txt`, `ours66/`
ours, `cmpdir.txt`). The original on olab (:91) by chat 285's `way66.sh` (save G to 66 at 0,7 W), then `ev52.py`
cases from 13,6 facing W (wall 9) one step to 12,6 (66's square script, byte 12: ECL2.66 0x8DD9); ours by chat
285's keys to 66 (`k96h.txt` up to `d660`) with the same cases. **Equal** (*seen*; 18 frames, every row but the
clock's): with 0x4C9B bit 2 clear, THIS AREA IS HEAVY WITH A MAGICAL AURA. and the walk on; with it set, the aura's
page, then WHAT IS THE SECRET WORD?; a wrong word (X) ends the script with the question left in the box; NACACIA:
the AURA DISAPPEARS line (no pause), then the treasure's EACH CHARACTER RECEIVES 1266 EXPERIENCE POINTS. / THE
PARTY HAS FOUND TREASURE!, VIEW TAKE POOL EXIT, and TAKE's list (STAFF SLING, WAND, 4 DARTS, QUARTER STAFF,
SCIMITAR). Bit 2 is set by the blind mage's event (byte 10, 0x8ADB; one of the squares with no plain neighbour, not taken), so
the cases poked it. Not taken: the screaming illusion (byte 13: DAMAGE rolls).

**The keys** (the Cluebook's three: brass in 64, silver in 65, gold in 66; each wants the Amulet, 0x4C53 = 255,
poked). The original by `way64.sh` (save G, the hole: 64 at 0,12 E; `k64.txt`; then chat 283's `s65.txt` and
`h65.txt`), ours by `keys6465.txt` (`ours6465/`). **Equal** (*seen*; 12 frames): **the brass key** (64, byte 34 at
12,15 from 12,14 S, no fight): THE AMULET REVEALS A BRASS KEY ON A SMALL TABLE., the madman's image, the manic
clown's OH, DEAR!, THE IMAGE DISPERSES, the evil laughter, YOU TAKE THE BRASS KEY. (25,000 XP, ECL2.64 0x942B);
**the silver key's guard** (65, byte 25 at 1,8 from 2,8 W): PYRO-HYDRAS GUARD A SMALL TABLE WITH A SILVER KEY. /
WHAT DO YOU DO? ATTACK FLEE, FLEE back to 2,8 W; met again (0x4C93 bit 32) THE PYRO-HYDRAS REMAIN. Not taken: the
silver and gold keys themselves (each after its fight, Combat's: pyro-hydras in 65, purple worms in 66).

**The staff of Oswulf's pieces** (the main path's gate: eight bits of 0x4C84, 255 = all; each wants the Ring of
Tyr, 0x4C85 = 1, poked). The original by `way49.sh` (save G to level 1; `s49.txt`) and `way50.sh` (level 1, chat
282's `a61y`: the lift to 5; `s50.txt`), ours by `keys49.txt` / `keys50.txt` (`ours49/`, `ours50/`). **Equal**
(*seen*; 10 and 18 frames): **level 1's dead adventurer** (ECL2.49 0x8478, at 1,1 from 0,1 E, the valuables
already taken: 0x4C72 16): SEARCH without the ring: YOU FIND NOTHING.; with it: THE RING OF TYR GLOWS WARMLY. A
SLIVER OF WOOD SHIMMERS IN RETURN. / YOU HAVE FOUND PART OF THE STAFF OF OSWULF. (10,000 XP); with the other seven
found (0x4C84 254): YOU HAVE FOUND ALL OF THE PIECES.; **level 5's storage boxes** (ECL2.50 0x849D, byte 0xC4 at
14,12 from 14,11 S): SEARCH, the secret compartment's treasure (VIEW TAKE POOL EXIT; EXIT; THERE IS STILL TREASURE
LEFT ... NO), then THE RING OF TYR WARMLY GLOWS AND A PIECE OF WOOD GLOWS IN ANSWER. / YOU HAVE FOUND A PIECE OF THE
STAFF OF OSWULF., and with 0x4C84 239, ALL OF THE PIECES. A first try poked level 5's 1,1 (another storage room,
0x8510: its treasure, no piece); the six other pieces' squares run the same two routines (0x9474, 0x9646) and
were not walked.

**Level 9's canary and tainted air** (ECL2.51 0x96D2, byte 32 at 15,6 from 14,6 E; `st301/c51.txt`, `keys51.txt`,
`ours51/`): 13 frames, 10 equal. With a canary (item 54) in the party: YOUR CANARY CHURPS, THEN DIES. / WHAT DO YOU
DO? STAY RUN; RUN: YOU RUN AWAY. and the party back one square (50,50 E). Without it (the canary destroyed): THE AIR
SEEMS TO BE TAINTED IN THIS AREA. / YOU CANNOT BREATHE ..., then every member IS HIT FOR n POINTS OF DAMAGE., the same
lines in the same order and pages; the three frames that differ show only the dice (the damage rolled and the HP
left). **Fixed, STAY's place line** (*seen* twice, `op_stay/st4` and a second boot's `op_stay2/st4b` 3 s after
EXIT; display): STAY runs the tainted air's pages, DAMAGE, then 0x97F2's PICTURE 255, PRINT_CLEAR and CALL 0x2DCB;
the first event after the level's arrival keeps the place line "51,50 E 18:28" at EXIT, the same event run again
blanks it (`op/c33e4`; ours the same). The original's refresh redraws when a flag is up, and the flags for a move or
turn, the sky or colours and a load or arrival (NewEclDone, EclInit) live across scripts until a refresh CALL clears
them: block 51's step script reaches its events with no CALL, so the arrival's flag waits for the first event that
refreshes (Talonius' Silver Blades eclvm.pas EclCall, NewEclDone, EclInit, eclmenu WriteGbvm, read only; Curse's
NewEclDone sets none). Ours blanked it. ecl.json rule `refresh_flags_carry` (ecl_vm.gd `refresh_carry`: set by an
arrival or load and a script's move, sky or colour write, cleared by the refresh; each script starts with it
pending). After: `ours51sf/` st4 shows the line (rows 14-15: the wrap beside our automap), `ours51f/` c33e4 still
blank.

## 52. Random treasure: a TREASURE of 128 + n gave nothing in ours (P252; main chat 302, 2026-12-25)

Jeremy's report (P252, through the desk): the weeping image's trap in the Dungeon (ECL2.65, 2,12; the event at
0x84DE, TREASURE 0, 0, 0, 0, 0, 0, 0, 130 at 0x861D, then COMBAT with no monsters) gave nothing. **Cause:** ours'
random treasure (scripts/game/treasure_maker.gd) had Pool's and Curse's rules only, and Silver's game.json named no
specials' table, so the maker was off and every 128 + n list (docs/gear-maps.md "Where": 31 TREASUREs, the Mines',
the Dungeon's, the drider base's, the castle's) made no item. **Fixed:** the rules silverblades (Talonius' Silver
Blades EclTreasure and GenerateRandomItem, read only, our code; gear-maps.md "The rule"), with the original's own
tables read from START.EXE's unpacked image (game.json start_exe creation: specials 0xE848, entry 1's words 95 94 53
1 400 3 99 0 at 0xE84A; scroll_cleric 0x1362D, rows of 10; scroll_mage 0x1367D, rows of 11; each found once in the
image). A headless run of 30,000 items (lab `data/c302/st302/t.gd`, `items30k.txt`): every kind of the rule,
the javelin of lightning 37 in 189 javelins, bracers AC 6 at 6000, the wand at 5500 (its bytes 60-61: 30, 65).
**DOSBox** (olab :91, `st302/way65w.sh`: save G to 64, the stairs at 12,0 to 65 (`s65.txt`), then `w65.txt` from
1,12 facing E one step to 2,12): the image's pages, GARRET finds the trap, WHO WILL DISARM THE TRAP?, the disarm
fails (the ceiling's damage), EVIL LAUGHTER..., then VIEW TAKE POOL EXIT; TAKE lists **BROAD SWORD, HAMMER**
(`op/wt1.png`). Ours (`keys65w.txt`, `ours65w/`): the same pages to VIEW TAKE POOL EXIT; TAKE lists POTION, 20
DARTS (`wt1.png`): **equal but the dice** (*seen*). Before, ours' treasure page had nothing to take. Game state;
main path (Jeremy's Dungeon).

## 53. The Mines' levels 9 and 10: the barrier's guards, the guards' block and lairs, gem stockpiles, the umber hulks, the cavern (main chat 302, 2026-12-25)

Lab `data/c302/st302/` (`l9b.txt`, `l9h.txt`, `way9b.sh`, `op/` the original's frames; `keys9b.txt`, `ours9b/` ours,
`cmpdir.txt`). The original on olab (:91) from save G to level 9 by chat 301's way (`st301/way51.sh`), then `ev52.py`
cases (BLK=51, 0x4C05 = 0: level 9; GEO2 block 49's squares by the event byte): event 2 at 3,0 from 3,1 facing N
(0x4C70 = 0, 0x4C7B = 0), event 9 at 13,1 from 12,1 facing E, event 4 at 11,0 from 12,0 facing W (0x4C7C = 0), event 11
at 7,2 from 8,2 facing W. Ours by chat 301's keys to level 9 (`st301/keys51.txt` through `l9e1`) with the same cases.
**Equal** (*seen*; 15 frames compared, 4 flagged: ours' mini-map beside the view and the sprite's animation frame at
the shot; every text row and menu the same):
- Event 2 (ECL2.51 0x8872): YOU CAN SEE A GROUP OF MONSTERS GUARDING THE MINE SHAFT. with TALK CHARGE FLEE ADVANCE;
  TALK: 'WHO ARE YOU?', THE LEAD MONSTER ASKS. with TELL TRUTH LIE ATTACK FLEE; FLEE: YOU RUN UNTIL YOU LOOSE THEM. at
  10,0 facing E. ADVANCE: one square north, TALK ATTACK FLEE; FLEE the same run to 10,0.
- Event 9 (the guards' block, 0x8AE6 -> 0x9804): THE MINE AHEAD IS BLOCKED BY A GROUP OF MONSTER GUARDS. with ATTACK
  FLEE WAIT; FLEE: YOU RUN AWAY. and a PRESS, the party one square back.
- Event 4 (a gem stockpile, 0x8B55 -> 0x8FFC): the page with the one-word menu shown as PRESS <ENTER>/<RETURN> TO
  CONTINUE, then EACH CHARACTER RECEIVES ... EXPERIENCE POINTS. THE PARTY HAS FOUND TREASURE! (the original 129 gems,
  5,375 each; ours 107, 4,458: the dice, 250 a gem shared by six), VIEW TAKE POOL SHARE EXIT, TAKE's coin list (GEMS
  n), EXIT's THERE IS STILL TREASURE LEFT. ... YES NO, NO back to the walk.
- Event 11 (the umber hulks, 0x8BDC -> 0x9525): PART OF THE WALL COLLAPSES IN AND A GROUP OF UMBER HULKS SURGE THROUGH
  THE OPENING., then THEY ATTACK! and the fight (the fight itself is Combat's).
**Level 10** (0x4C05 = 1; `l10.txt`, `way10.sh`; ours `keys10.txt`, `ours10/`; `cmp10/`: 8 frames, 1 flagged, the XP
number): a lair (event 4, ECL2.51 0x8C62 -> 0x8EFB: the guards' block page, its monsters from the table at 0x99D9 by
the lair) with FLEE: YOU RUN AWAY. and the PRESS; a gem stockpile (event 44, 0x8D40) to NO at THERE IS STILL TREASURE
LEFT.; the cavern (event 63, 0x8DC7: PICTURE 114, YOU ENTER A LARGE CAVERN WITH THE BODIES OF DEAD MINERS ... THIS
MUST BE THE PLACE THE MINERS TALKED ABOUT., the PRESS, then A GROUP OF MONSTERS POUR THROUGH THE OPENING AND ATTACK.
with no pause and the fight at once in both). **Equal** (*seen*).
TELL TRUTH and LIE (event 2's TALK; `l9t.txt`, `l9l.txt`, `way9t.sh`, `way9l.sh`; ours `keys9tl.txt`, `keys9l.txt`,
`ourstl/`): TRUTH: AFTER YOU TELL HIM ABOUT WHY YOU ARE HERE, HE SPEAKS, 'I'LL HELP YOU MEET YOUR MAKER!' (the original
shot mid-typing; ours goes on to THEY ATTACK! and the PRESS); LIE: the fight at once in both (ours' line ... THE LEADER
JUST LAUGHS AT YOU AND ATTACKS. goes by with no pause, as the original's), the same monsters and party placed alike, the
first to move by the dice. **Equal** (*seen*, 6 frames, flagged only by the mini-map and the fight's first mover).
Not taken: the barrier item's page after it (0x8992), the
lairs' and the cavern's pages after their fights (0x8C7A-0x8D33, 0x8EEE: flags and the refresh); the minotaurs at the
temple entrance (0x8F61); level 9's events 18, 21, 22, 25, 30, 33, 43 and level 10's other lairs and hulks (the same
routines on other squares).

## 54. The Mines: the minotaurs at the temple entrance (main chat 303, 2026-12-25)

Lab `data/c303/st303/` (`lm.txt`, `waym.sh`, `op/` the original's frames; `keysm.txt`, `oursm/` ours). ECL2.51's third
map (0x4C05 = 2: the step script's ON_GOTO at 0x8653 sends event 49 to 0x87EE, then 0x8F61): the original on olab
(:91) from save G to level 9 by chat 301's way, then an `ev52.py` case (BLK=51, 0x4C05 = 2, 0x4C7D = 0) at 5,12 (GEO2
block 49's square byte 0xB1) from 5,13 facing N; ours by chat 302's keys to level 9 and the same pokes. **Equal**
(*seen*; 6 frames, the two fight frames flagged by the dice only): SPRITE 35, THERE IS A GROUP OF MINOTAURS GUARDING
THE TEMPLE ENTRANCE. / WHAT DO YOU DO? with ATTACK LEAVE; LEAVE (0x97AF): YOU LEAVE. and the PRESS, the party back on
5,13 (50,50 N on the place line); ATTACK: YOU CHARGE. goes by and the fight opens at once in both (LOAD_MON 3 and 35:
four DISPLACER BEASTs, as the level's monster set has it, in the same places, the party alike; the first to move by
the dice: the original's beast struck KELVAN, ours' NESSA was up). The fight itself and the page after a win
(0x4C7D bit 8, 0x97F2) are not taken.

## 55. The Mines: the staff of Oswulf's other pieces (49, 50) (main chat 304, 2026-12-25)

Lab `data/c304/st304/` (`p49.txt`, `p50.txt` the cases; `way49p.sh`, `way49q.sh`, `way50p.sh` the original on olab
from save G by st301's ways; `op_49a/`, `op_49c/`, `op/` its frames, `op49m/`, `op50m/` renamed to ours' order;
`keys49p.txt`, `keys50p.txt`, `ours49p/`, `ours50p/` ours, `cmpdir.txt` in each). The pieces' squares are SEARCH or
step events of GEO2 map 48 (one map for levels 1-8; the level is 0x4C05 = 0x4C69 less 1 or 5), each poked to its
level with the Ring of Tyr (0x4C85 = 1) and no piece yet (0x4C84 = 0), and the fight before it marked as fought where
there is one (Combat's fights left out). **Equal** (*seen*; 28 frames, none flagged outside rows 14-15, the same keys
to the same pages in both):
- **Level 2's barracks** (ECL2.49 0x8640, byte 0xC0 at 10,2 from 10,3 N; 0x4C72 = 32: the chests' guards fought):
  the step's THE MINERS USED THIS ROOM AS A BARRACKS ... WHAT DO YOU DO? SEARCH IGNORE, SEARCH: THE RING OF TYR GLOWS
  WARMLY ... YOU HAVE FOUND PART OF THE STAFF OF OSWULF. (0x86CC).
- **Level 3's wyvern lair** (0x8A85, byte 0xC2 at 7,10 from 7,9 S; 0x4C73 = 2: the lair won): the piece's page on the
  step itself (0x8B46 -> 0x8B7A); S on its PRESS does nothing.
- **Level 4's pouch** (0x8C6D, byte 0xA8 at 8,11 from 9,11 W through the door; the west side lets a party through to
  another square, so a start on the pouch's square itself went astray): A LARGE POUCH LIES ON THE GROUND ..., S and the
  page's E / N do nothing, EACH CHARACTER RECEIVES 1758 EXPERIENCE POINTS. / THE PARTY HAS FOUND TREASURE!, VIEW TAKE
  POOL SHARE EXIT, EXIT, THERE IS STILL TREASURE LEFT ... YES NO, NO: the piece (0x8CE9).
- **Level 7's dead mage** (ECL2.50 0x8B5B, byte 0xC1 at 13,2 from 12,2 E; 0x4C77 = 64: the umber hulks fought):
  THERE IS SIGNS OF A RECENT BATTLE ..., THERE IS A DEAD BLACK CIRCLE MAGE ... SEARCH IGNORE, SEARCH: THE RING OF TYR
  WARMLY GLOWS AND A PIECE OF WOOD GLOWS IN ANSWER. / YOU HAVE FOUND A PIECE OF THE STAFF OF OSWULF. (0x8CCA).
- **Level 8, Oswulf's tomb** (0x8D4C, the same 7,10 as level 3's lair, 0x4C05 = 3): YOU ARE IN OSWULF'S TOMB ...,
  ON CLOSER EXAMINATION, YOU SEE AN OPEN CHEST FILLED WITH EQUIPMENT., the experience page, the treasure menu, EXIT,
  NO: the piece (0x8E09).
With section 51's two, seven of the eight pieces are seen equal; the eighth is Vala's (level 6, ECL2.50 0x8880,
after her join: Combat's, with the treasures). Not taken: the fights before three of them (the chests' guards, the
wyverns, the umber hulks: Combat's), the treasures' items.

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

## 56. Three rules from the rebuild, content keys (Combat 233 and 234's requests; main chat 307, 2026-12-26)

*Code* only (Silver's rebuild read for the rule, nothing copied; not yet seen in DOSBox), each a key in
content/silverblades/game.json with a comment key:
- **`no_xp_cell` "0x4CF5"**: while the cell is set, nobody gains from a fight and the summary has no experience
  lines; cleared at the fight's end. ECL1.16 0x8EBF sets it around New Verdigris' platinum trade (Jeremy's path): a
  DOSBox look there is the check still due.
- **`view_unwrapped_blocks` [0, 80]**: with script 0 or 80 (ECL3.80) an off-map square gives no wall; any other
  wraps round the 16 x 16 map (Death Knights' the same code, seen by Combat 233).
- **`share_clamps`**: a member already over the coin ceiling takes nothing from SHARE, never a wrapped amount (before:
  Pool's wrap, bug #9; Death Knights' the same rule, seen by Combat 233).

## 57. The Dungeon's level 2: the trap illusion and the screaming illusion (main chat 311, 2026-12-26)

From the Player's partly index (`docs/progress/silver-partly-index.md`, row 13), no pokes; olab by `c311/st310/sorun.sh`,
ours by `g311/sbours311.sh`, compared by `st282/cmpdir.sh`; paths by `c310/st310/bfs.py` on GEO2 66.
- **The trap illusion** (event 6, 4,0; ECL2.66 0x8564, [4C9A] bit 16): from `H_p141ad_d2_cache` (12,6 W: the patrol's
  and the cells' flags already set) by `g311/trap_keys.txt` through 11,4 and 6,3 (spent). The madman's PIC and words,
  GARRET RECOGNIZES THAT THE ILLUSION IS HIDING A TRAP!., DISARM TRAP / LEAVE, WHO WILL DISARM THE TRAP?, THE IMAGE LETS
  OUT A SCREECH OF TRIUMPH! THE WALLS FALL ON TOP OF YOU!, the hit lines, EVIL LAUGHTER: **equal** (frames
  `c311/st310/trap`, `g311/s_trap`, 38), but for the damage dice and ours' SEARCH on the row above the place line (the
  mini-map, QoL). The original's k32 shot was taken while it was busy (the madman's page came up after it; the next
  key's frames agree).
- **The screaming illusion** (event 13, 15,3; 0x8E7C, [4C9B] bit 64): from `H_p141ah_d2_mages` (13,1 W) by
  `g311/scream_keys.txt`: the madman's words, THE SHRILL SCREAMING GETS LOUDER ..., the hit lines over two pages,
  GARRET MANAGES TO GET FREE OF THE WALL OF SOUND!, ATTACK IMAGE / RUN AWAY: **equal** but for the dice (the first page
  breaks a row early in the original because DURGIN's line, 10 points, is 38 characters and moves the cursor on, as
  ours does for a full line; frames `scream`, `s_scream`).
Left in row 13: the hydras' large treasure (a fight first), the gold key (after its fight), the blind mage's cells.


## 58. Camp's spell lists: Left / Right move CHOOSE SPELL's light (main chat 322, 2026-12-27)

Found in Pools first (docs/pools-changes.md 7.29). **Fixed, input:** in a camp spell list (CHOOSE SPELL: CAST / MEMORIZE /
SCRIBE ... NEXT PREV EXIT) the original's Left and Right move the light along the menu, wrapping (*seen*: olab from the
Player's `H_p137l_mine1_hulks`, ENCAMP, MAGIC, Up to NESSA, CAST, Right, Right: CAST lit, EXIT lit, CAST lit again; lab
`data/c321/st310/sbl2` k04-k06). Ours kept the light, Pool's rule (main chat 92: Pool's and Curse's MenuHorizontal
return the arrow unread). Second look: Talonius' Silver Blades menucore.pas MenuHorizontal moves the choice on an
extended Left / Right (read only). game.json `list_arrows_move` (camp_screen.gd); ours after it pixel-equal on k03-k06
(`data/g311/s_sbl2`).

## 59. The partly rows' fights, in both games (Combat 259, 2026-12-28)

The Lead's 04:02 item (completion rows 8, 9, 10, 12, 13, 21). Each fight from a kept save of the Player's party A (slot
H, real flags; `docs/progress/silver-partly-index.md` and `p2start`), the same keys in both: the original on
combat177/olab (:88), the foes downed by a live edit (HP 0, status 6, DS:0x87CD 0) and QUICK to CONTINUE BATTLE? NO
(an artefact of the edit: a real win has no such question); ours (`shortcutwin`) with QUICK to the end. Compared: the
page before, the fight's first screen (foes by kind, the formation), the won page (the XP each, which also checks the
foes and their HP), the treasure (TAKE ITEMS, MONEY) and the square and clock after. Lab `combat259/sb` (`ofight.sh`,
`oursfight.sh`; frames `op/<tag>*`, `ours_<tag>/`; side by side `g_<tag>.png`). **All equal but the dice** (the first
actor, which centres the view; who is wounded before acting, which drops CAST from the menu in both, GAME.OVR 0x9F46;
the javelins thrown):
- **Row 8, level 1's lair at 10,2** (ECL2.49, main 282's way from save G): six cockatrices (HP 23 each, the record's),
  the formation in front of the party, EACH CHARACTER RECEIVES 1313, THE PARTY HAS FOUND TREASURE!, VIEW TAKE POOL
  SHARE EXIT (its items random: POTION, CLER SCROLL 1 SPELL, GEMS 18 in the original's draw).
- **Row 8, level 2's barracks: no fight.** Its COMBAT (0x8688) follows CLEAR_MON (0x898F) and TREASURE 0x8677: a
  treasure screen only, not "the chests' guards" (section 55's 0x4C72 bit 32 marks the chests taken). Its treasure
  page is main's (0x4C72 bit 32 cleared).
- **Rows 8/9, the barricade** (ECL2.50 0x89B1, `H_p138m_barricade_door`, the Player's 24-step way to 5,1 W; ours by
  the same MOVE and arrow keys): THERE IS A BARRICADE HERE ... ATTACK BRIBE LEAVE TALK at 15:01 in both, YOU BASH
  THROUGH THE BARRICADE!, 8 giant snakes and 20 lizard men around the party's diagonal, 920 XP each, VIEW TAKE POOL
  EXIT (no money), the javelins' pile (1 or 2 each: those thrown), THERE IS STILL TREASURE LEFT ... YES NO, NO: 26,51
  W 15:02, the party at 12,7 W (the script's WRITE_MEMs 0x8A4F-0x8A5B), EXIT, then the walking menu.
- **Row 10, level 10's patrols 2-6** (ECL2.51 0x8EFB, the door saves `p139q`, `p139u`, `p139w`, `p139x`, `p139y`;
  patrol 1 was Combat 245's): THE MINE AHEAD IS BLOCKED BY A GROUP OF MONSTER GUARDS. ATTACK FLEE WAIT; the table's
  kind plus 4 medusas and 2 basilisks (12 margoyles; 16 centipedes; 12 giant spiders; 14 phase spiders; 14 medusas
  with the 4 as one kind); 1734, 1238, 1585, 2592, 2123 XP each; THE PARTY HAS FOUND NO TREASURE!; the clock one
  minute on; EXIT.
- **Row 12, the gyno-sphinx** (ECL2.65 event 34, 0x934A; `H_p141s_d3_sphinx` is after it, 0x4C94 = 49, so the step
  onto 12,0 is silent in both; poked 0x4C94 = 1 in both): A GYNO-SPHINX SITS ... ATTACK FLEE PARLAY, THE GYNO-SPHINX
  AND ETTINS ATTACK! (a PRESS page), the sphinx and 7 ettins in the same places, 26,538 XP each, JEWELRY 4, GEMS 628,
  no items.
- **Row 12, the armory** (event 38, 0x9841; `H_p141x_d3_armory` after it, 0x4C95 = 19; poked 18, MOVE, Down, Up: the
  bump into the south wall re-runs the square's event in both): the madman's image, 'YOU GROW TIRESOME,' ... GET
  TREASURE LEAVE, 'ENOUGH,' ..., THE IMAGE DISPERSES ..., 5 umber hulks: 1408 XP, NO TREASURE; EVIL LAUGHTER ECHOES
  THROUGH THE DUNGEON. (09:28); 6 pyro-hydras: 12,354 XP, LONG SWORD, PLATE MAIL, SHIELD, FLAIL, JEWELRY 6, GEMS 100.
- **Row 12, the rest of block 65's fights** (each from the Player's save on its level, its flag cleared in both, the
  party placed on the square facing a wall and bumped): the umber hulks at 0,13 (event 5; 845 XP; in both they stand
  by the party at once, VALA moving first in the original's hkb02), the medusae at 6,11 (event 9, 0x4C07 = 0x4C08 = 0;
  380), the medusae and ettins at 14,12 (event 15, COMBAT on the encounter menu; the same placement in both; 2299, GEMS
  16), the driders and ettins at 8,10 (event 18; 3651 here, 3708 in ours: TREASURE 130 is two random items and
  Silver's XP counts 400 a plus of every pile item, postcbt.pas DetermineLootExp, read only: ours drew a +1), the
  fire giants and hell hounds at 1,3 (event 24; 4351, PLATINUM 4000) and behind the noise at 14,3 (event 35; COMBAT
  WAIT FLEE ADVANCE; 6346), the mages and medusae at 12,5 (event 37; the madman's two pages; the figures' items in the
  same order, then TREASURE 132's four random items; 12,573 / 12,402 by their pluses), the held gyno-sphinx at 14,14
  (event 14): FREE HER (her map, JOURNAL ENTRY 32, THE GYNO-SPHINX LEAVES.) pixel-equal but ours' place-line box, and
  ATTACK (the won page and coins 0 px). The trap at 10,2 (event 32: the madman's 'MY, MY,' ..., GARRET YELLS ...,
  REMAIN FLEE DISARM, REMAIN: A PIT OPENS UP ..., the party to 15,12, the treasure): equal but who the pit hits and
  the three random items; the coins 0 px. Not taken: the wanderers (event 0, dice).
- **Fixed: the pile drops the giants' boulders** (game.json `pile_drops_types` [55, 56, 57], spoils.gd; Talonius'
  Silver Blades postcbt.pas PurgeTreasureItems, read only: after DetermineLootExp, before the summary and the loot
  menu). Both giant fights: the original's TAKE went straight to the coins; the giants' records (+0x160: 1 item, at
  +0x161 "6 Boulders", kind 57 at item byte 46, +1, 6 and 5 left) carry them, so the purge is what takes them; ours
  listed 6 BOULDERS twice. After it, the won page, the treasure menu and TAKE 0 px (`ours_fg4`, `ours_fn`). Their +1
  still counts in the XP in both (4351).
- **Row 13, the blind mage's cells** (event 10, 0x8875, from `H_p141ab_d2_hulks`; the cells open by locked doors, so
  the party is placed inside at 7,6 and bumps the north wall in both): A BLIND MAN IS STANDING ... WITH AGAINST;
  AGAINST (the proof, 0x4C53 = 255): his story (JOURNAL ENTRY 13), the map (52), 'SAY 'NACACIA' ...', YOU LEAD THE
  BLIND ENCHANTER OUT ..., CONGRATULATIONS THE PARTY GAINS EXPERIENCE!; WITH: THE MAN SIGHS ..., LEAVE ATTACK, ATTACK:
  ALL OF YOUR WEAPONS ..., 'AS YOU HAVE MADE ME BLIND ...', LEAVE: every frame pixel-equal outside ours' place-line
  box (the clock: the original took one step more first). No fight there.
- **Row 8, levels 2-4's lairs** (4 wyverns, 10 displacer beasts, 9 minotaurs; one chained run in both from the same
  save): the original 1576, 2535, 2843 each; ours 1812, 3122, 3572. Ours' parts are the original's rule (1315 a wyvern,
  12 gems, 400 a plus; 9460 / 6 = 1576 had the party stayed whole); the gap is the dice: ours' KELVAN died to the
  wyverns' poison and the random items drew other pluses. **The share divides among the members still standing in
  both** (no change): DOSBox, patrol 2 from `p139q` with KELVAN poked dead (HP 0, status 6, in play 0) at the start:
  the won page EACH CHARACTER RECEIVES 2023 (12,138 / 6, `op/kdw6`), and the saved XP agrees (GARRET, ALWYN, TOMAS,
  NESSA, VALA +2225 with the prime-stat 10%, DURGIN +1011 as a multi-class, KELVAN +0); ours divides by the paid
  members in the fight (spoils.gd). The lairs' TALK / WAIT: random answers (dice), not taken.
- **Row 9, level 5's secret compartment** (ECL2.50 0x849D, 14,12 facing S, bump; `p138j_mine5_box` with 0x4C77 = 0,
  0x4C84 = 15 poked once the menu is up, the box already taken in the save): THIS ROOM IS FILLED WITH STORAGE BOXES.
  SEARCH IGNORE; SEARCH: YOU FIND SOME ITEMS IN A SECRET COMPARTMENT., TREASURE 53: MAGE SCROLL, MAGE SCROLL, CLER
  SCROLL 3 SPELLS, STONE; three taken, the stone left (every frame 0 px, `ours_bx`), THERE IS STILL TREASURE LEFT ...
  NO, the piece's page. Without 0x4C85 YOU FIND NOTHING USEFUL IN THE BOXES. Two fixes on the way (*seen*, code
  change; a second boot for each, `op/bq*`, `op/br*` against `ours_br`, 14 frames 0 px after):
  - **Esc from ITEMS: TAKE EXIT** (the list straight from the menu, no money) comes back on the shared light: TAKE lit
    -> VIEW, EXIT lit -> TAKE; EXIT -> TAKE. Ours lit TAKE every time (Pool's rule). treasure_screen.gd, under loot
    `list_exit_keeps_light` (Silver, Death Knights, Pools: the reconstructions' LootTakeMenu go to the list the same
    way, read only).
  - **Left / Right at ITEMS: TAKE EXIT move the light, wrapping** (Pool's stays still): under `list_arrows_move`
    (Silver, Pools), as main 322's camp lists.
- **Row 9's other fights** (Combat 245, `combat245/README.md`, olab and ours): level 7's dead mage and the umber hulks,
  the malfunctioning teleporter's drop among the hulks, Vala's freeing after the Lizard King's fight: equal but the
  dice (HP, javelins, damage pages) and ours' mini-map. With §51 / §55 (the pieces, the tomb chest) and the barricade
  above, row 9 is checked.
- **Row 21, the gem's fight:** its pages were compared by Combat 239 (9/9 equal, `.lab/stuck/silver-vault-pages/`).

Won saves for main's walks after: `.lab/stuck/silver/INDEX.md`.

## 60. The barracks' chest and the lairs' TALK / WAIT (main chat 333, 2026-12-28)

Combat 259's request (the pages left after §59). Lab `data/g333/slair/` (the original on olab from save G to level 1
by st282's way, then `ev52.py` cases `cbar.txt`, `cbae.txt`, `ct0`/`cw0`/`ct1`/`cw1.txt`; frames `op/`) and
`data/g333/sbar/` (ours from the same save by the same keys and pokes; `ours_bar2/`, `ours_bae2/`, `ours_lair/`;
`../cmpdir.sh`).
- **Level 2's barracks with the chests not taken** (ECL2.49 0x8640, 10,2 from 10,3 N; 0x4C72 = 0, 0x4C85 = 0):
  SEARCH, THE CHESTS ARE TRAPPED. DO YOU DISARM THEM? YES, WHO WILL DISARM THE TRAP? (Down to DURGIN, the thief; ours'
  roll 0), the chest's treasure without a fight: EACH CHARACTER RECEIVES 2808 EXPERIENCE POINTS. / THE PARTY HAS
  FOUND TREASURE! in both, VIEW TAKE POOL SHARE EXIT, VIEW's sheet (ITEMS EXIT), back, EXIT's THERE IS STILL TREASURE
  LEFT ... NO, the walk. GARRET (no thief) in ours: IT EXPLODES DESTROYING EVERYTHING OF VALUE. and the DAMAGE pages
  (the members hit are dice), no YOU FIND NOTHING. (0x4C09 set). **Equal after a fix** (*seen*, two runs): back from
  VIEW's sheet by **Esc** the original lights VIEW (`op/bar7`), by **E** it lights TAKE (`op/bae7`): Esc leaves the
  shared light where the sheet's menu had it (ITEMS, the first word), as every reconstruction's MenuHorizontal
  returns Esc as key 0 without moving it (Talonius' menucore.pas, read only). Ours lit EXIT's place (TAKE) on Esc
  too: **scripts/character_sheet.gd** (the VIEW page's Esc keeps the light). 20 frames equal after.
- **Level 1's lairs at 10,2 and 13,2** (0x9556; 0x7F82 0 in both: THEY DON'T SEEM TO UNDERSTAND YOU.): TALK, WHO
  SPEAKS?, Enter: ... THEY ATTACK!; WAIT: YOU WAIT AND THEY DECIDE TO ATTACK YOU. (the original's draw both times;
  ours by roll 0) **equal** (10 frames). The other answer (a roll over 85: THEY LET YOU GO. / ... TO LET YOU GO.) seen
  in ours only (`ours_lair_go/`, roll 99): the script's text, no fight.

## 61. A script's WHO: Esc and Home / End do nothing (main chat 342, 2026-12-29)

- **The trap illusion's WHO WILL DISARM THE TRAP?** (ECL2.65 0x9CFD; the Player's `H_p141ad_d2_cache` by
  `g311/trap_keys.txt`, DISARM TRAP): **fixed** (*seen* twice, olab `c340/st310/whoesc3` k34-k37 and `whoesc4`
  k34-k41; second look Talonius' Silver menucore.pas MenuHorizontal and charhlp.pas SelectChar, read only: Escape comes
  back as no key and a WHO with no EXIT goes on asking; only Up / Down step). End End then Esc: GARRET still lit, the
  question still up; Down lit DURGIN, Esc kept him and the question, Down KELVAN, Up DURGIN, Home nothing, Enter took
  DURGIN (CONGRATULATIONS DURGIN GAINS EXPERIENCE!). Ours did Pool's: Esc un-lit the member, End stepped it. ecl.json
  `who_esc_ignored`, `who_up_down_only` (main.gd's WHO keys); ours after the fix (`g311/s_whoesc4`, the same keys
  plus End and Esc at DURGIN) lights the same member at every step and gives the same page. Main 341's note that
  Silver's SelectChar read as Pools' missed MenuHorizontal's Esc (Pools' returns Escape; Silver's and Curse's no key).
  Curse's reads as Silver's on Esc (its steps are Home / End): not seen, its rule unset.

## 62. Camp's and the walking menu's lights come back on their own word (main chat 355, 2026-12-30)

- **The camp's, MAGIC's and the walking menu's light** (the Player's `H_p138f_wyverns_won`, 77,37 E; olab
  `c340/st310/sorun342.sh`, the waiting boot): **fixed** (*seen* twice, `c340/st310/sc355a` k01-k14 and `sc355b`
  k01-k11; second look Talonius' Silver camp.pas CampMainMenu / CampMagicMenu and explore.pas MapMainMenu, read only:
  each keeps a saved choice after a word is taken and puts it back when the word's screen ends; M, R, A and the walking
  C, V, E set the light to the first word first). ENCAMP opens on SAVE; ALTER opens on ORDER, Esc lights ALTER (k03),
  SPEED lit then Esc ALTER (k12); MAGIC opens on CAST, Esc lights MAGIC (k05), MEMORIZE lit then Esc MAGIC (k08); FIX
  with no one hurt keeps FIX (k13); leaving camp lights ENCAMP (k14; `sc355b` k10-k11); the walking VIEW and Esc lights
  VIEW (`sc355b` k02); CAST by GARRET (no spells) keeps CAST (k04-k05); the camp's VIEW opens the sheet on TRADE (the
  light at VIEW's place) and comes back on VIEW (k07-k08). Ours lit FIX (ALTER's and MAGIC's EXIT place), SEARCH after
  camp and MOVE after VIEW and CAST. game.json menus `camp_own_lights` (Pools' switch) and `walk_light_kept` (Death
  Knights'); ours after the fix (`g311/s_sb355c`, `s_sb355d`) lights the same word at every step. Not compared: a
  caster's REST and FIX with a rest (the routine puts REST / FIX back; ours follows it with camp_own_lights); CAST by a
  non-caster flashes GARRET / HAS NO SPELLS MEMORIZED for one PauseOnly in both (the lab's shots caught ours' and not
  the original's: timing, not ruled).

## 63. The camp's REST menu: ADD SUBTRACT, and Enter takes its lit word (main chat 356, 2026-12-30)

- **REST's menu** (the Player's `H_p138f_wyverns_won`, 77,37 E; olab `c340/st310/sorun342.sh`): **fixed** (*seen*,
  `c340/st310/sc356a` k02, `sc356b` k02-k06, `sc356c` k04-k06, `sc356d` k05-k08; second look Talonius' Silver
  gametime.pas CampRestMenu, read only: 'Rest Days Hours Mins Add Subtract Exit'; Enter turns into R only when the menu
  returns Enter itself, a mouse click). ENCAMP, R: REST DAYS HOURS MINS ADD SUBTRACT EXIT with REST lit and REST TIME
  00:00:00 (MINS' digits white); H, A, A, A: 00:03:00 with ADD lit; Enter with ADD lit adds an hour, no rest (`sc356c`
  k05); R rests (09:14 -> 11:14) and the camp lights REST (`sc356d` k06); F with no one hurt keeps FIX (k07-k08). Ours
  had Pool's INC DEC (A did nothing) and Enter rested: game.json camp_rest menu (Champions' columns) and enter_takes_lit.
  Ours `g311/s_sb356d` equal after. Not compared: FIX with a hurt party (no Player save has one: every party in
  `.lab/stuck/silver-partly` checked so far is whole); the routine puts FIX back, as ours.


## 64. FIX with a hurt party; the paladin's HEAL and CURE; the dual-class sheet line (main chat 357, 2026-12-30)

- **FIX with a hurt party** (lab copies of the Player's `H_p138f_wyverns_won` with the record's current HP, byte 0x1B5
  (Talonius' Silver types.pas, read only; record.json's HP), lowered: `c340/st310/hurt357` GARRET 30/93, KELVAN 50/92;
  `hurt357b` TOMAS 10/51): **equal** (*seen*, olab `fx357a` k02: both whole, 09:14 -> 15:44, FIX lit; `fx357b` k02-k03:
  09:14 -> 11:54, then VIEW; ours `g311/s_fx357a`, `s_fx357b` 0 px apart).
- **The paladin's HEAL and CURE on VIEW** (Jeremy's party has one: SIR KILLEMGOOD, his slot C; his record put into a lab
  copy of `H_p138f_wyverns_won` as member 1, `c340/st310/pal357`, DURGIN 20/56): **fixed** (*seen* `hl357b` k01-k04,
  `hl357c` k01-k08, `cu357a` k01-k08; second look Talonius' Silver viewchar.pas CanHeal, CanCure, PaladinLayOnHands,
  PaladinCureDisease, read only). VIEW reads ITEMS SPELLS HEAL CURE EXIT; H: HEAL WHOM? SELECT EXIT, the paladin
  picked; Down, Return: DURGIN 20 -> 44 (2 a paladin level) and the sheet drops HEAL (a day's effect 109). Esc at HEAL
  WHOM? takes the member off and stays (three times); Return then goes back with HEAL lit (the word taken's place:
  ViewCharMenu puts the light back). C on himself: IS NOT DISEASED, CURE ANYWAY: YES NO (NO lit); N back on CURE; Y
  spends the use (CURE gone). Ours offered neither (Silver's game.json had no paladin block): game.json `paladin`
  (effects 109 / 110, uses at 0x6D, the four disease effects at START.EXE 0xF95E, `healthy`: YES on a healthy member
  says '<paladin> CURES THE HEALTHY', the reconstruction's line, not filmed: it shows for one PauseOnly) and menus
  `heal_whom_back_lit`. Ours `g311/s_hl357b2`, `s_hl357c`, `s_cu357a` pixel-equal but ours' mini-map (QoL).
- **The dual-class sheet line** (the same record: paladin 12, an old fighter level 8 at 0x11A): **fixed** (*seen*
  `hl357b` k01, `hl357c` k07; Talonius' Silver viewchar.pas DisplayChar, read only): PALADIN/FIGHTER, LEVEL 12/8. Ours
  PALADIN, LEVEL 12: game.json sheet `dual_line`. Curse's sheet (its viewchar.pas) adds the old level to the level line
  only (no class name), and Pools' names the class as Silver: not seen in DOSBox, in known-differences.

## 65. ALTER's DROP and ICON (main chat 357, 2026-12-31)

- **DROP** (the Player's `H_p138f_wyverns_won`; olab `c340/st310/al357a` k03-k07, `al357b` k03-k06; Talonius' Silver
  camp.pas CampDropMenu, read only): **equal**. GARRET / WILL BE GONE, DROP FROM PARTY? with NO lit; N lights DROP; Esc does
  nothing, Enter takes NO; Y drops GARRET and ALTER lights DROP (Silver's own saved light; Curse and Champions light
  ORDER), Esc then the camp's ALTER. Ours `g311/s_al357a`, `s_al357b` equal.
- **ICON** (`al357a` k08-k11; Talonius' Silver chargen.pas CustomizePortrait, read only): **fixed**. PARTS 1ST-COLOR
  2ND-COLOR SIZE EXIT with SIZE lit (ICON's place) on a black page with a black row 24 and Champions' boxes (light grey,
  white top / left, dark grey right / bottom); Esc: IS THIS ICON OK? with **YES** lit (YesNoMenu's 1); Enter takes YES and
  ALTER lights ICON. Ours drew Pool's grey page, COLOR-1 COLOR-2, no light, and Enter did nothing: game.json icon_editor
  (lit, box krynn, black_page, ok_lit 0, back_on_icon). Ours `g311/s_al357c` pixel-equal k01-k14. Not compared: the colour
  lists' words (Pool's).

## 66. Bows and crossbows: Silver's arrows are type 30, its quarrels type 12 (Combat 278, 2026-12-31)

Silver renumbered its ITEMS as Pools later did: type 30 is the arrows (slot 10, 1d6), 12 the quarrels (slot 10, flags
0x8A, 1d4), 27 the light crossbow, 28 the sling; 73 is no ammunition. Ours used Pool's 73 and 28, so no Silver bow or
crossbow could shoot: AIM never offered TARGET and QUICK kept the hand weapon.

- *Seen* (DOSBox, Silver's original on combat177/olab :88, a lab copy of `H_p141x_d3_armory`, the armory fought again by
  0x4C95 = 18, MOVE, Down, Up, GET TREASURE): in the camp KELVAN put his LONG SWORD and MIRROR away, readied his
  COMPOSITE LONG BOW (his 30 ARROWS +1 already readied) and was moved to the back by ALTER, ORDER; in the fight AIM,
  NEXT to the UMBER HULK at RANGE = 3, TARGET: two shots, HITTING FOR 9 and 8 (lab combat278/sb `op/bt2_01`, `bt2_02`);
  VIEW, ITEMS: 28 ARROWS +1 (`op/b46`). His .STF holds the arrows as type 30, the 20 QUARRELS as type 12. *Code*:
  Talonius' Silver charhlp.pas, read only: the arrow slot takes type 30, the bolt slot type 12.
- Ours before: no TARGET on the same hulk at range 3 (`sb/ours_u1` k42). **Fixed**: game.json `ammo_types` {arrow 30,
  quarrel 12} (item_types.gd). After: two shots (`sb/ours_u2`, `ours_u3` run.log), 28 ARROWS +1 and the same list
  (`ours_u3` k44).
- Equal, not a difference: Silver's original NEXT walks every figure in reach, allies first by distance (GARRET, NESSA,
  DURGIN, ALWYN, then the hulk; Talonius' Silver BuildAimTargets keeps allies), which is ours' cycle with SETTINGS'
  TARGETING SKIPS PARTY off; ours' default skips the party (QoL).

## 67. ICON's lists, SIZE, ALTER's LEVEL; the camp after ICON (main chat 358, 2026-12-31)

- **ICON's lists** (the Player's `H_p138f_wyverns_won`; olab `c340/st310/ic358a` k03-k17, `ic358b` k03-k12; Talonius'
  Silver chargen.pas CustomizeIcon, read only): PARTS (HEAD WEAPON EXIT, then NEXT PREV KEEP EXIT; the head steps), 1ST-COLOR
  (WEAPON BODY HAIR SHIELD ARM LEG EXIT; BODY's NEXT recolours), SIZE (SMALL KEEP EXIT) and every Esc back: **equal**
  (ours `g311/s_ic358a`, `s_ic358b` pixel-equal). **2ND-COLOR reads FACE in HAIR's place** (k15 / k04; the routine swaps
  Face in for 2ND-COLOR): **fixed**, game.json icon_editor `face` (as Curse's); F takes it.
- **The camp after ICON** (`ic358b` k13-k16; the routine's caller redraws the whole screen, as Pool's and Curse's):
  THE PARTY MAKES CAMP... is gone once IS THIS ICON OK? YES brings ALTER back. Ours kept it: **fixed** for every game
  (camp_screen.gd, as VIEW's return; Curse seen too, `data/w358/j14`). Ours `g311/s_ic358c` k12-k16 pixel-equal.
- **ALTER's LEVEL** (`ic358b` k14-k15): NOVICE SQUIRE VETERAN ADEPT CHAMPION, Esc back to ALTER: **equal**.
- **ALTER's ORDER and SPEED** (`os358a`: SELECT, PLACE, SELECT, Esc back to ALTER and the camp; `sp358a`: GAME SPEED = 4,
  FASTER, SLOWER, Esc): **equal** (ours `g311/s_os358a`, `s_sp358a`; Silver keeps its own saved light, unlike Curse's and
  Champions' ORDER fixed this chat).
- **The paladin's CURE on a diseased member** (lab save `c340/st310/dis358`: `pal357` with effect 31, one of the routine's
  four disease ids, added to DURGIN's CHRDATH2.SFX and the list's last link pointed on; `cd358a`: `v c Down Return`):
  CURE WHOM?, DURGIN taken with no question, the sheet back without CURE (no uses left): **equal** (ours `s_cd358a`;
  Talonius' Silver viewchar.pas PaladinCureDisease: DURGIN IS CURED for one PauseOnly, not caught by either's shots).

## 68. VIEW's ITEMS page: READY, USE, TRADE, DROP, HALVE, JOIN (main chat 359, 2027-01-01)

- The Player's `H_p138f_wyverns_won`, GARRET's list (olab `c359/st310/sorun342.sh`: `vi359b`, `vi359d`, `vi359f`; ours
  `g311/s_vi359b` .. `s_vi359f`; Talonius' Silver viewchar.pas UseItemMenu, ToggleReadyItem, charhlp.pas PrintBottomLine,
  read only). The walking VIEW, ITEMS: READY USE TRADE DROP HALVE JOIN EXIT, READY lit, the MIRROR lit: **equal**.
- **The light after a word with its own menu** (`vi359d` k04: T, then E at TRADE WITH WHOM?: TRADE lit; k06: D, YOUR
  MIRROR WILL BE GONE FOREVER, DROP IT? YES NO, N: DROP lit; the routine saves the menu's choice before the word and puts
  it back after). Ours lit USE both times (the sub-menu's second word's place in the shared light): **fixed**, game.json
  menus `items_keep_word` (character_sheet.gd); ours `s_vi359e` pixel-equal. Second look `vi359f`: the MIRROR traded to
  DURGIN (Down, Return): TRADE lit, the list without it: equal.
- **Equal:** READY on the MIRROR (YOUR HANDS ARE FULL! for one pause, then the page with the MIRROR lit: ours' line stays
  0.7 s, `s_vi359c` k05 equal once it goes); TRADE WITH WHOM?'s Esc does nothing (the pick and its light stay, as every
  later key but E); HALVE and JOIN on the MIRROR (nothing); USE on the readied PLATE MAIL (nothing) and on the unreadied
  LONG SWORD (MUST BE READIED, then the page).
- **The camp's DISPLAY** (`dt359c`, `ds359`: ENCAMP, MAGIC, DISPLAY; Talonius' Silver camp.pas CampDisplayMenu, read
  only): no title, a lit blank at 1,4, the members cyan, each effect by the game's own label (FIRE RESISTANT (RING),
  WEARING MAGICAL BOOTS, IMMUNE TO DISEASE, INVISIBLE (RING), WEARING MAGICAL CLOAK; none: <NO MAGICAL EFFECTS>), Down /
  Up move the light, End and Home do nothing, NEXT shows the last rows with PREV EXIT; leaving it, the camp's box is
  empty. Ours had Pool's page (the DISPLAY title, no light, Pool's labels: FIRE RESISTANCE, DISPLACED, <NO SPELL
  EFFECTS>, and some effects missing: held ids over 0x200 named nothing) and kept THE PARTY MAKES CAMP...: **fixed**
  (game.json `display_effects`: the labels read from START.EXE, 38-byte entries from effect 0, by the new
  scripts/formats/effect_names.gd; menus `display_list`, `display_list_arrows`; camp_screen.gd). Ours `s_dt359b`
  pixel-equal on all 13 frames. **Lab note:** `sorun342.sh` laid the Player's files over olab's SAVE without removing
  slot H's old ones, so a member with no .SFX (ALWYN here) carried the lab save's CHRDATH4.SFX effects (76, 78, 72:
  IMMUNE TO DISEASE, CARRYING MAGICAL STONE in `dt359`); `st310/sorun359.sh` removes them first (`dt359c`).
- **VIEW's SPELLS** (`vs359`: KELVAN's, ALWYN's, TOMAS's and NESSA's pages; Talonius' Silver viewchar.pas SpellMenu,
  ViewCharMenu, read only): the page is the item list's frame, **no rope under the title** (k12), and EXIT brings the
  sheet back with **SPELLS lit** (k13; the routine puts the menu's choice back after every word). Ours drew the rope and
  lit ITEMS: **fixed** (the SPELLS page follows menus `list_title_rope`, as the item list, Pools' the same; menus
  `view_keeps_word`, character_sheet.gd). Ours `s_vs359b` pixel-equal on all 30 frames. Second look `vt359` (KELVAN:
  TRADE TO?'s EXIT lights TRADE, SELECT TYPE OF COIN's Esc lights DROP): equal. S on a sheet with no SPELLS (GARRET,
  DURGIN) does nothing; Esc from the sheet leaves VIEW.
- **SCRIBE for a cleric** (`mg359` k10, ALWYN; Talonius' Silver magic.pas AddScrollSpells / ClassCanCastSpell, camp.pas
  CampScribeMenu, read only): the original lists SPELLS ON SCROLLS for anyone, each spell their classes can cast from a
  scroll (a scroll's list stops at the first they can't; a cleric reads a cleric scroll unread), in the scrolls' order
  with a level line at each change: RAISE DEAD, POISON, HARM, CAUSE CRITICAL, CAUSE SERIOUS, FLAME STRIKE, SLAY LIVING.
  Ours offered magic-user spells to a magic-user only (ALWYN HAS NO COPYABLE SCROLLS): **fixed**, game.json
  `scribe_by_class` (party_member.gd scribable; a pick needs a slot of the spell's own class, scribe_refusal). Ours
  `s_mg359b` pixel-equal on frames 1-12 (13-14 the mini-map). Picking and resting not yet compared. Curse's routine
  lists every spell on a readable scroll (no class test at all): not seen there yet, ours unchanged (Curse offers the
  magic-user's only).

## 69. SCRIBE's picks, SCRIBE / MEMORIZE THESE SPELLS?, REST after SCRIBE (main chat 360, 2027-01-01)

- The Player's `H_p138f_wyverns_won` (olab `c359/st310/sorun359.sh`: `sc360`, `sd360`; ours `g311/s_sc360`, `s_sd360`):
  ALWYN (cleric) and NESSA (magic-user) at SCRIBE: every pick says YOU ALREADY KNOW THAT SPELL (a cleric knows every
  cleric spell his slots reach; NESSA knows each of hers), for one PauseOnly (gone by the original's shot; ours' note
  stays its P104 second): **equal**. The list's light starts on the last row and moves on **Up / Down only**; Home and
  End do nothing (`sc360` k08-k19; Talonius' Silver menucore.pas MenuVertical, read only); ours moves it on Home / End
  too (known-differences, a question to the Lead). REST from MAGIC with nothing pending: ADD lit, REST TIME 00:00:00,
  each Enter adds 5 minutes, Esc back to MAGIC with REST lit: **equal** (`sc360` k22-k28).
- **SCRIBE THESE SPELLS? and MEMORIZE THESE SPELLS? light YES, with YES right after the question** (the lab save
  `c359/st310/sk360`: NESSA's Cloud Kill (91) poked unknown at the record's 0x71 + 90; `se360` k13: CLOUD KILL marked, Esc:
  NESSA'S SPELLS TO SCRIBE with EXIT alone, Enter: SCRIBE THESE SPELLS?YES NO, YES lit; Enter kept the mark, and SCRIBE
  again showed the pending list first (k16, k17); second look `sm360` k11 from `sn360` (one of NESSA's memorized spells
  cleared): MEMORIZE THESE SPELLS?YES NO; Talonius' Silver camp.pas CampScribeMenu / CampMemorizeMenu YesNoMenu(..., 1),
  read only). Ours lit NO after a space, so Enter dropped the marks: **fixed**, game.json `confirm_spells` (yes_lit, gap
  0; camp_screen.gd). Ours after: `s_sf360` k09-k13, `s_sm360` k08-k13 0 px.
- **REST with a scroll to scribe** (`sf360`): REST TIME 00:07:15 for the 5th-level CLOUD KILL (k13), R rests to 16:29,
  NESSA HAS SCRIBED / CLOUD KILL for one pause, then MAGIC with REST lit (k14): **equal** (`s_sf360b` k15-k20 0 px once
  ours' rest has run: the harness's wait was shorter than ours' rest in `s_sf360`).

## 70. The shop's ITEMS page: SELL, ID; APPRAISE (main chat 361, 2027-01-01)

The original (olab, `data/c361/st310/sorun359.sh`) from olab's save D laid in slot H (lab `c361/st310/sd361`: 14,7 N at
the VERDIGRIS ARMOURY's door; Enter takes MOVE, Up, YES): BUY VIEW POOL APPRAISE EXIT; VIEW, ITEMS on GARRET: READY TRADE
DROP HALVE JOIN SELL ID EXIT (no USE in a shop). Ours `data/g311/sbours311.sh` with the same keys (`wait` for the
original's End, which does nothing in Silver's lists). Talonius' Silver Blades viewchar.pas SellItem / IdentifyItem and
menucore.pas YesNoMenu, read only, as the second look.
- **SELL and ID light YES; SELL asks WILL YOU SELL IT?; the question takes Enter** (`sh361` k08: FOR 100 GOLD PIECES I'LL
  IDENTIFY / YOUR PLATE MAIL +1, IS IT A DEAL? with YES lit; `sj361` k09 / k14: I'LL GIVE YOU 10 GOLD PIECES FOR YOUR /
  MIRROR, WILL YOU SELL IT? (5 for the CUTE YELLOW CANARY), YES lit; `sh361` k15-k16: Enter on the item menu's ID (lit
  again, items_keep_word) reopened the question and Enter took YES: two IDs paid, platinum 96 to 56 at k19). The
  routines: YesNoMenu(.., 1) for both; THEM? for a stack; an item worth nothing says YOUR .. IS WORTHLESS TO ME. /
  SHALL I DISPOSE OF IT FOR YOU? (a stack ARE WORTHLESS. / WOULD YOU LIKE TO DISCARD THEM?), not filmed. Ours asked
  Pool's IS IT A DEAL? with NO lit and took only Y / N: **fixed**, game.json menus `deal_yes`, `sell_will_you`,
  `yes_no_enter` (character_sheet.gd).
- **ID's answer is a PauseOnly** (game speed x 100 ms): after YES the list is back by the 1.2 s shot with ID and the item
  lit (`sh361` k14); ours held I CAN'T TELL ANYTHING NEW ABOUT YOUR PLATE MAIL +1 for Pool's game speed x 225 ms:
  **fixed**, game.json menus `id_pause_s` 0.1. After: `s_sj361b` k09-k15, `s_sh361c` k08-k19 0 px.
- **Equal:** SELL on a readied item does nothing (`sh361` k06-k07); NO on either question goes back to the list.
- **APPRAISE, BUY, POOL: equal** (ours `s_sa361`, `s_sb361`). APPRAISE (`sa361` k04-k07): GARRET / YOU HAVE A FINE
  COLLECTION OF: / 1 GEM, APPRAISE : GEMS EXIT; Enter: THE GEM IS VALUED AT .. GP (a roll: 250, ours 100), YOU CAN : SELL
  KEEP; Enter: the shop's menu. BUY (`sb361` k04-k06): ITEMS: BUY EXIT over the stock, Enter buys the lit item (ours'
  BOUGHT .. (HAS 2) note is Jeremy's QoL); POOL adds TAKE and SHARE to the shop's menu, VIEW then offers ITEMS EXIT
  (k08-k09); Esc does nothing on the shop's menu (k10-k11).

## 71. The camp's SAVE WHICH GAME (main chat 362, 2027-01-01)

- olab (`c362/st310/sorun359.sh` from the lab save `c362/st310/sd361`: 14,7 N at the armoury's door; `sv362`: `e s
  Escape a p p Escape Escape`; Talonius' Silver Blades camp.pas CampMainMenu and saveload.pas SaveGame, read only).
- **SAVE WHICH GAME: A B C D E F G H I J lights A** (k02: the shared light's letter; menucore.pas MenuHorizontal lights
  the shared choice; SAVE was lit). Ours lit none: **fixed**, game.json menus `save_letters_lit` (Curse's and Champions'
  switch). Ours (QoL save list off) `s_sx362` k01-k08 **0 px** (before, `s_sw362` k02: 64 px on row 25).
- **Equal:** Esc at the letters saves nothing and asks QUIT TO DOS YES NO with NO lit (k03; camp.pas asks it after
  SaveGame whatever that did); A, P and Esc at the question do nothing (k04-k08).
- **Ours' save list (QoL, on by default):** ours draws its SAVE A GAME page (`s_sv362` k02) and Esc there goes back to the
  camp with SAVE lit, no QUIT TO DOS (k03). Put to the Lead on the board.
- ALTER has no PICS in Silver (ORDER DROP SPEED ICON LEVEL EXIT; §65, §67): nothing to compare there.


## 72. Left / Right on the VIEW page, ITEMS' menu, the item list's YES / NO and TRADE WITH WHOM? (main chat 364, 2027-01-02)

- olab (`c364/st310/sorun359.sh` from the lab save `c364/st310/sd361`, 14,7 N at the armoury's door; Talonius' Silver
  Blades menucore.pas MenuHorizontal and viewchar.pas ViewCharMenu, read only: the extended Left / Right wrap the light
  on any menu of two words or more, and YesNoMenu and the item list's row go through it).
- **The VIEW page** (`vl364`: `e v Right Right Left Escape`): ITEMS TRADE DROP EXIT opens with TRADE lit (the shared
  light), Right lit DROP, Right EXIT, Left DROP (k02-k05). **ITEMS' menu** (`vm364`): READY lit, Right USE, Right TRADE,
  Left USE (k03-k06); GARRET's MIRROR (Down x3), T: **TRADE WITH WHOM? SELECT EXIT** with SELECT lit, Right EXIT, Left
  SELECT, Right EXIT, Enter took EXIT: the item menu with TRADE lit (k10-k14); D: **DROP IT? YES NO** with NO lit,
  Right YES, Left NO (k15-k17). Ours kept every light (Pool's rule, main chat 90; `g311/s_vl364a`, `s_vl364b`):
  **fixed**, game.json menus `view_arrows_move` (Pools' switch, now covering the YES / NO questions and TRADE WITH
  WHOM? as well; character_sheet.gd). After: `s_vl364c` k01-k06 and `s_vm364c` k01-k18 **0 px**.
- **Equal:** after VIEW the camp lights VIEW again (k06; camp.pas CampMainMenu puts its saved choice back), as main
  chat 267 found.
- **A camp cast's pages: film and code disagree, not ruled** (to the Lead on the board). ALWYN memorized DETECT MAGIC
  (and BLESS) and rested (`cd364b`, `cd364e`, `cd364f`: `e Down Down m m Up x4 m [Up x4 m] e Return Return r r`, Shift_L
  as waits), then CAST by g364-style bursts (`st310/sorunb364.sh`, a key `B:<key>:<times>` sent by `st310/kb364.py` at
  once, shots after; the send itself takes 0.14 s): at the save's game speed 4 (`ss364`) ALWYN / IS AFFECTED already
  shows at 0.14 s and the list is back by 0.31 s (`cd364f` b38_0-b38_2; second look `cd364e` b38_0-b38_2); with nothing
  left, ALWYN / HAS NO SPELLS MEMORIZED types by 0.25 s and the MAGIC menu is back by 0.4 s (`cd364d` b29). Talonius'
  Silver magic.pas PrintCastSpellMsg and charhlp.pas PrintCreatureMessage each end in PauseOnly, Delay(game speed x
  100), 0.4 s a page at speed 4 (read only); the film shows the two pages inside about 0.3 s. Ours holds Pool's (speed +
  1) / 5 s, 1 s a page, and HAS NO SPELLS MEMORIZED 1 s (known-differences).

## 73. The camp's CAST SPELL ON WHOM, the shop's and the temple's YES / NO questions (main chat 365, 2027-01-02)

Main's olab (`data/c365/st310/sorunb365.sh`, lab save D in slot H `sd361` at 14,7 N, game speed 4); ours
`data/g311/sbours311.sh` the same keys; `data/w346/pc.py` per frame.
- **CAST SPELL ON WHOM, equal** (`cw365`: ALWYN memorizes CURE LIGHT WOUNDS, `e Down Down m m Up x6 m e Return Return r r`,
  rests, `c c`): the question opens with SELECT lit; Down lights TOMAS, Right EXIT, Left SELECT; **Esc takes the light
  off the party and the question stays** (Pool's, main chat 93; Talonius' Silver charhlp.pas SelectChar loops with the
  member nil, read only); `c` nothing; Down from no one lights no one (bug 19); SELECT then leaves to the MAGIC menu
  with CAST lit (the spell used up). Ours k34-k41 **0 px**; k42 ours still shows ALWYN / HAS NO SPELLS MEMORIZED (its
  1 s page, the open pace question to the Lead), k43 0 px.
- **The shop, equal** (`sh365`: `m Up y v i`, the armoury at 14,6): the item menu's Left / Right; Esc back to the VIEW
  page; ID's FOR 100 GOLD PIECES ... IS IT A DEAL? YES lit, Right NO, Left YES, Enter on NO back with ID lit; SELL on the
  MIRROR: I'LL GIVE YOU 10 GOLD PIECES ... WILL YOU SELL IT? YES lit, Right NO, Esc nothing, Enter on NO back. Ours
  k03-k25 **0 px** (k01-k02 ours' mini-map, and ours' row 24 at k01 a lab note: a stale quick save in `g311/sw/xdg`
  read by `--keys`). SELL on a readied item does nothing in both (k06).
- **The temple: three differences, fixed** (`tp365`, `tq365`: `m Left Up Up Up Up Left Up Up y`, the Temple of Gond at
  10,9 S): (1) the cure list's HEAL EXIT: **Right lights EXIT, Left HEAL** (k12-k13), Enter on EXIT leaves the list
  with VIEW lit (`tq365` k12-k13); ours kept HEAL lit. (2) **Esc from the list with HEAL lit: the temple's menu with
  HEAL lit** (k14); ours lit VIEW (EXIT's place). (3) POOL, then EXIT: **DO YOU WANT TO GO BACK AND RETRIEVE YOUR
  MONEY? alone**, green, rows 17-18 (k16; second look `tq365` b17, from 0.14 s to 2.2 s: the priest's first line never
  shows; Talonius' Silver temple.pas TempleMainMenu, read only: each line clears the window first), YES lit, **Right NO,
  Left YES, Esc nothing, Enter on YES back to the menu with HEAL lit, on NO out** (STRIKE EVERY BLOW IN GLORY ...); ours
  showed both lines and took neither Left / Right nor Enter. **Fixed:** game.json menus `temple_yes_no_enter`,
  `temple_yes_no_arrows`, `temple_list_arrows` (also the list's Esc light), temple `leave_ask_question_only`
  (temple_screen.gd, Combat's screen: said on the board). After: `s_tp365c` k10-k24 and `s_tq365` k10-k18, b17_9
  against k17 **0 px** (k25 ours' mini-map).

## 74. A camp cast's pace (the Lead's ruling), the target's light, the shop's money question (main chat 365, 2027-01-02)

- **The pace, ruled** (the Lead 05:06, option (b) of main 364's request): a camp cast's pages (CASTS / the spell, each
  target's line, the line under CAST SPELL ON WHOM, HAS NO SPELLS MEMORIZED) hold one PauseOnly at P104's speed 4,
  0.4 s (game.json `cast_page_s` 0.1, camp_screen.gd `_cast_page_hold`; Curse and Pools the same). **The capture
  first, as asked:** `st310/sorunc365.sh` (sorunb365.sh plus a raw key step `K:<keys.py spec>`; DOSBox Staging's
  video capture is **Ctrl+F7**, to `olab/cap`, not Ctrl+Alt+F5) filmed ALWYN's DETECT MAGIC at game speed 4
  (`vc365/cast.avi`, 240 frames at 70.09 a second; `vc365/fr/`): CASTS / DETECT MAGIC frames 98-104, IS AFFECTED typed
  105-107 and held to 113, HAS NO SPELLS MEMORIZED typed 114-118 and held to 124, the MAGIC menu at 126-128: **about
  0.10 s a page**, the code's Delay(game speed x 100) running about 4x fast under the lab's DOSBox (the slow text's
  letters too). Kept by the ruling; known-differences.
- **The target stays lit** (*seen*, code change): `pe365` (ALWYN memorizes PROTECTION FROM EVIL, `e Down Down m m Up Up
  Up m e Return Return r r`, rests, `c c Down`, `B:Return`): the result line was already gone at 0.15 s; ALWYN / HAS
  NO SPELLS MEMORIZED with **TOMAS lit** at 0.15 and 0.24 s (b34_0, b34_1), the MAGIC menu with ALWYN lit by 0.39 s;
  ours lit ALWYN: **fixed**, game.json menus `cast_result_lights_target` (Champions' switch, main chat 365, champions-
  changes); after: `s_pe365b` k34-k36 **0 px** against b34_1, b34_4, b34_7.
- **The shop's money question** (*seen*, code change): `sp365` (`m Up y p e`, the armoury): AS YOU LEAVE THE SHOPKEEPER
  SAYS ... DO YOU WANT TO GO BACK AND GET YOUR MONEY? (both lines, as ours: shop.pas's second line doesn't clear the
  window) with YES lit; Right NO, Left YES, Right NO, Esc nothing, Left YES, Enter back to the shop (BUY lit); `e Right
  Return`: out, THE MONSTERS MUST TREMBLE ... Ours took neither Left / Right nor Enter (`s_sp365` k06-k14): **fixed**,
  game.json shop `ask_enter` (Pools' switch), `ask_arrows` (shop_screen.gd, Combat's screen: said on the board). After:
  `s_sp365b` k03-k13 **0 px** (k14 ours' mini-map).

## 75. The vault's menu and the pub's menus (main chat 366, 2027-01-02)

- **The vault** (*seen*, code change): from lab save `sd361` (14,7 N), `m Left Up Up Up Up Up Up Up Left Up Up` reaches
  New Verdigris' vault at 7,9 (ECL1.16 0x8CF0: 'WE WILL STORE ITEMS FOR YOU OR TRADE FOR PLATINUM.', then WHAT DO YOU WISH
  TO DO? DEPOSIT WITHDRAW TRADE EXIT). olab `c366/st310/vt366`: the script's menu moves on Left / Right, wrapping (k13-k20,
  as ours); WITHDRAW opens the vault's VIEW TAKE POOL EXIT **with TAKE lit** (k21: the shared light from the script's
  menu), Right POOL, EXIT, VIEW, TAKE, Left VIEW (k22-k26), T the coin list (SELECT EXIT, EXIT lit), Esc VIEW lit, E the
  welcome page. Second look `vv366`: DEPOSIT opens on VIEW, Right x3 EXIT, **Enter takes the lit EXIT** (k14-k18); the
  script's menu again opens on DEPOSIT (PRESS's one-word menu resets the light), Left lights EXIT, Enter: 'GOOD DAY.'.
  Talonius' Silver vault.pas PoolVault (read only): a MenuHorizontal. Ours lit VIEW every time and took neither Left /
  Right nor Enter: **fixed**, game.json vault `plain_keys` (the keys: Combat 286's vault rule for Death Knights, the same
  push's line) and `shared_light` (treasure_screen.gd `open_vault`, Combat's screen: said on the board). After:
  `g311/s_vt366e`, `s_vv366d` **0 px** but ours' mini-map (k13-k30).
- **The Minotaur and Mermaid pub** (*seen*, equal): its door is on the north side of 10,7 (`m Left Up Up Up Up Right Up`);
  ECL1.16 0x89FB: HAVE A DRINK RELAX LEAVE and WHAT WILL YOU DRINK? BEER ALE WINE MEAD WHISKEY. olab `pc366`: Left /
  Right wrap on both menus, Enter takes the lit word, the overheard talk (JOURNAL ENTRY 6) after RELAX's turn; ours
  `g311/s_pb366c` **0 px** but the mini-map (k06-k19). (A first try `pb366` met TOWNSMEN WALK BY: a rerun.)
- **The vault's TRADE** (*seen*, code change): DEPOSIT WITHDRAW TRADE EXIT's TRADE (ECL1.16 0x8D86: a LOAD_CHAR loop over
  the party adds up the platinum; 'WE WILL GIVE YOU 1 GEM FOR EVERY 100 PLATINUM YOU GIVE US.'; YOU CAN TRADE 500 PLATINUM
  PIECES. HOW MANY WILL YOU TRADE?; `1 0 0 Return`: THE PARTY HAS FOUND TREASURE!, VIEW TAKE POOL SHARE EXIT). olab
  `tr366`: **GARRET stays lit** in the party list at the number's prompt (k17-k20; ours lit KELVAN, the loop's last:
  Talonius' Silver EclInputNumber draws no party list, read only); POOL lit, E: THERE IS STILL TREASURE LEFT. DO YOU WANT
  TO GO BACK AND CLAIM YOUR TREASURE? YES lit (k25), **Enter on YES: the menu, VIEW lit** (k26). Second look `tt366`:
  YES lit (after TAKE lit), **Right NO, Left YES, Right NO, Enter on NO: out** to the vault's page (k24-k28); postcbt.pas
  LootMenu's question is a MenuHorizontal (read only). Ours took neither key at the question: **fixed**, ecl.json rule
  `input_keeps_list` (Pools') and game.json loot `ask_enter`, `ask_arrows` (Pools' and Death Knights'). After:
  `g311/s_tr366b`, `s_tt366b` **0 px** but the mini-map (k13-k29). (`ts366`, `tu366`: townsmen reruns.)

## 76. P257: an item named '2 SPELLS' was a gem ours kept from APPRAISE (main chat 367, 2027-01-02)

Jeremy's report (desk 13:08): CHOP MCHACK's list shows an item '2 SPELLS'. His folder copied read only to lab
`c367/p257/SAVE` (saves B 13:07, C 13:01) and his recordings to `p257/rec`. His 13:03 session replayed windowed on the
checkout (`p257/r130303/keys_shots`, shots `p257/w_130303/shots`): in New Verdigris' shop CHOP MCHACK's items end with
**2 SPELLS** (s153), FOR 100 GOLD PIECES I'LL IDENTIFY YOUR 2 SPELLS, I CAN'T TELL ANYTHING NEW ABOUT YOUR 2 SPELLS
(s163-s164). Its bytes (save B, CHRDATB2.STF record 15, 67-byte records): type 70, name words 0 0 101, weight 1, the
cached text 'Gem': the gem ours' APPRAISE KEEP made with Curse's record. Silver's word table (START.EXE) has 100-102 = '1
Spell', '2 Spells', '3 Spells' (a scroll's count of spells left, word 1 of its MAGE / CLER SCROLL) and 122 / 123 = Gem /
Jewelry. **Silver's KEEP:** type 47, word 3 122 (a gem) / 123 (jewelry), weight 1, the value as its price (Talonius'
Silver Blades money.pas AppraiseMenu, read only); DOSBox (olab `c367/st310/gk367b` from `sg367`, a copy of `sd361` with
a gem for GARRET: m Up, the shop, APPRAISE, GEMS, THE GEM IS VALUED AT 5 GP., KEEP, VIEW, ITEMS): **NO GEM** (k08). Curse's
KEEP is type 70, 101 / 214 (its money.pas), ours' default, right for Curse; Pools' was set already (Combat 283). **Fixed:**
game.json appraise `keep_item` (type 47, 122 / 123) and `heal_old`: a record ours made before (type 70, words 0 0 101 /
214) loads as Silver's (scripts/game/game_item.gd `keep_heal`, set by main.gd) and is saved so: Jeremy's save B now shows
CHOP MCHACK's **GEM** (`p257/wb` k1). Ours' KEEP after: `g311/s_gk367` k08 **0 px** against the original's k08 (k05's
value line differs by the gem's roll).
