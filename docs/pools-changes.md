# Pools of Darkness: what changes from Secret of the Silver Blades

The Lead's item (2026-12-24 12:57, Jeremy: **Pools of Darkness goes ahead of the rest of Krynn**, ready before he
finishes Silver Blades; main chat 300): research first, as Silver's (`docs/silver-blades-changes.md`) and Curse's
were, in that form: what changes from Silver Blades to Pools for our engine, now that ours runs Silver Blades. This is
the work list. Sources, each line tagged:

- *code*: Talonius' Silver Blades (v1.3) and Pools of Darkness (v1.1) rebuilds (`~/gbr/refs/talonius/`, through `git
  show <tag>:src/...`; **read only, copy nothing**: our own words, no code, no tables; a routine named as a
  reference, as our code's comments do). Main chat 300 read them with three reading agents (files and the record;
  the script machine; the rules), as main chat 250 did for Silver.
- *files*: Pools' own game files (the GOG copy, read only), decoded with our tools (`tools/ecl.py --pools`: all 56
  script blocks of ECL1 decode with no errors) or measured (file sizes, DAX indexes, the shipped characters).
- **open**: not yet checked. Sections 1-5 are unchecked in DOSBox; section 6 (main chat 301) settles lines from
  the Player's DOSBox saves.

Lab: `~/gbr/lab/data/c300/pd/` (`rcmp300.py`, `rcmp300.tsv`: the two rebuilds routine by routine, 1,122 routines, only
26 the same: Pools' rebuild names and orders things its own way, so the list finds routines, it doesn't measure the
change; the three readers' notes; `ecl/` the script counts), `t300a/` (the pack's record read headless).

## Ours for Pools (the engine changes by area, main path first; a first pass)

Drawn from sections 1-5, for Jeremy and the Lead to plan. "Per game" means a table in `content/pools/` or a branch
keyed by the game, the other games' kept as they are. Pools is a bigger step from Silver than Silver was from Curse:
the script memory, the pictures and the money all change shape.

1. **The pack and the record** (sections 2-3; **started, main chat 300**): `content/pools/` (game.json lab only,
   `GBR_GAME=pools`, the marker VACE.EXE; record.json, the 510-byte record into the engine's: name, abilities, race
   renumbered, class, levels, XP, HP, movement, money as platinum / gems / jewellery, items in .THG at 63 bytes,
   effects in .EFX). Read headless from the GOG copy's CHRDATA1-2: BINKY (half-elf fighter / thief, 750,000 XP, 200
   platinum, HP 89) and Guy de Valois (human paladin, 1,500,001 XP, HP 116), their five items each by name. Next:
   the saved game (.PTY, 1,364 bytes: the 1,024-byte bank and the party's square), the vault per letter, the fields
   not moved yet (record.json `_about`).
2. **The script machine** (section 4): the opcode table's 17 changes (ecl.json "ops"); **bank 0 as bytes** (the width
   by operand type: a new memory rule, the largest single change); the character window as the raw record; CALL keys
   1-3; WAIT KEY, CLEAR-AND-EXIT and YES/NO (the most used, by count); STORE's stock lists read from the program.
3. **Pictures** (section 1): 256 colours, one byte a pixel with each picture's own palette (a new reader path);
   SKYGRND, BACK1, BORDERS, CURSOR; the font in 8X8D0.
4. **Items and treasure** (sections 1, 5): ITEM0's 254 definitions (17 bytes) and TREASURE by item id; three money
   kinds, prices in platinum; stacks to 255.
5. **Characters** (section 5.1): creation's start (1,500,001 XP a class share, 200 platinum, the kit, the spellbook),
   levels to 40, the tables to 21 / 29; dual-class by the higher level; free training; the Silver import (section 3).
6. **Spells** (section 5.2): 126 spells (18 new; Restoration, Resurrection), cleric to 7th and magic-user to 9th,
   **a cast spell stays in its slot and the next rest memorizes it again** (the largest change in play), the battlefield
   clouds, Delayed Blast at once, real level drain.
7. **Combat** (section 5.3): difficulty on the party's to-hit, TURN undead (`turn_undead` true), no sweeps, backstab
   capped, the fight ends mid-round; the computer's spells rewritten; WILDCOM's outdoor fights.
8. **Camp, temple, exploring** (sections 5.6-5.7): FIX, the temple's REPAIR, the engine's own BASH / PICK / KNOCK gone.
9. **Sound and the frame** (section 1): ZOUNDS and MUSIC; STARTUP / CONTROL / VACE (the intro and finale films:
   formats open); the transfer save Z around the finale.

**Open, for a first DOSBox pass:** (the import and the opening for an imported party: settled from the Player's
saves, section 6, but a nonzero platinum carry and the item effects' ids); COMBAT's added copies with status 9; the bank-0 cells in 4.2a;
the paladin's Cure Disease; Remove Curse; locked doors.

Reading lane, 2026-12-24. Sources: Talonius' rebuilds (Silver v1.3, Pools v1.1; read only,
nothing copied: routines named as references only), the GOG files of both games (sizes, DAX
indexes and a few bytes measured in place), our `content/silverblades/record.json` and
`docs/silver-blades-changes.md` sections 1-3. Tags: *code* (rebuild), *files* (measured).
Offsets are hex, record offsets from the record's start.

## 1. Data files and formats

**One disk.** Every per-disk file of Silver collapses to a single file (*files*, *code*):

| Silver | Pools | notes |
|---|---|---|
| ECL1-3 | ECL1 (56 blocks, ids 1-86) | always ECL1 (*code* EclMenu) |
| GEO1-3 | GEO1 (32 maps, ids 1-84) | map block still 1,026 bytes (*files*) |
| WALLDEF1-3 | WALLDEF1 (6) | always WALLDEF1 (*code* View3D) |
| PIC1-5 | PIC1 (49) | |
| BIGPIC1-3 | BIGPIC1 (7, ids 240-246) | area pictures by tile set, a fixed table (*code* GDConsts) |
| ITEM1-3 | **ITEM0** (one block) | see items below |
| 8X8D1,2,3,5 | 8X8D0 (201, 202), 8X8D1 (1-6) | font moves to 8X8D0 block 201 (*code* TextRend) |
| SKY | **SKYGRND** (4) | sky and ground pictures (*code* View3D) |
| SOUND | **ZOUNDS** (11 sounds) + **MUSIC** (9: driver image 0, params 1-8) | (*code* GameInit, Music) |
| DUNGCOM (1 set, 32 tiles) | DUNGCOM (6 sets, 25 tiles) by wall set | (*code* CombatSt) |
| - | **WILDCOM** (3 sets, 39 tiles) | overland combat is back: sets 0-2 by tile set (*code* CombatSt) |
| - | **BACK1** (6) | 3D view backdrops (*code* View3D) |
| - | **BORDERS** (4) | the frame symbol set, out of 8X8D (*code* Sym8x8) |
| - | **CURSOR** (1) | the area-map cursor picture (*code* GameInit) |
| START.EXE + GAME.OVR | GAME.EXE + GAME.OVR | the rules tables move with it (**open**: their offsets in GAME.EXE/OVR) |
| BLADES.CFG | POOL4.CFG | below |

Unchanged names: CBODY, CHEAD, COMSPR, CPIC1, SPRIT1, TITLE, MON1CHA/ITM/SPC, ITEMS (*files*).
Entry counts grow (CPIC1 106 -> 244, MON1CHA 70 -> 122, COMSPR 26 -> 44; CHEAD 56 -> 28) (*files*).

New programs and data outside DAX (*files*; *code* Control, Startup):
- START.BAT -> STARTUP.EXE (asks the setup once, writes POOL4.CFG, copies a DIGPAK driver
  over SND.COM from SBLASTER/ADLIB/TANEXTX/TANSLTL/IBMSND.COM) -> CONTROL.EXE.
- CONTROL.EXE plays VACE.EXE INTRO (INTRO.BMA/.ACF), then runs GAME.EXE; on exit code 23
  it plays VACE FINAL (FINAL.BMA/.ACF) and reruns GAME.EXE with argument 1, which loads
  transfer slot Z at once (section 3). **open**: the .BMA/.ACF formats; P1.SMS, P3.SMS
  (no reader found in the rebuild); EGA.DRV, VGA.DRV, TGA.DRV (VACE's, presumably).
- POOL4.CFG lines: sound, video (E/T/V), input (M/J/N), the save folder (C:\SAVE\), the
  **import folder** (Silver's save folder, C:\SECRET\SAVE\), one unused line, then 14
  joystick numbers (*code* GameBoot; *files*: 81 bytes, these lines).
- Oddity: the in-game mouse/joystick menu rewrites `krynn.cfg`, not POOL4.CFG (*code*
  CharGen InitMouseJoystick). **open**: check in DOSBox.

**DAX container: unchanged** (index length word, 9-byte entries id / offset / raw / packed,
the same run-length packing) (*code* DaxIo; *files*: our parse of all Pools DAX works).

**Pictures: a new format** (*code* Blit PreparePic/ExpandPicFrames, LoadPic):
- Silver: height word, width word (cells), two origin words, frame count byte, an 8-byte
  colour map, then 4-bit pixels.
- Pools: height **byte**, width **byte**, two origin words, frame count **word**, first
  palette slot byte, (palette count - 1) byte, the RGB triples (3 bytes each), one nibble
  per entry mapping it to a 16-colour index (for EGA/Tandy), padding (32 bytes when the
  palette is slots 32-143, else 4), then **one byte per pixel** (8 bytes per cell row).
- VGA (MCGA, mode 13h) draws the bytes as they are, transparency by a key colour; EGA and
  Tandy remap each pixel through the nibble map. So pictures are 256-colour with their own
  palettes. **open**: what the padding holds; whether every DAX picture file uses it (all
  pictures go through LoadPic, so expected yes).

**ITEMS** (base item table): **no 2-byte header** in Pools; 128 rows of 16 bytes from
offset 0 (2,048 bytes; Silver 2,050 with 0x0076 first) (*files*: row 0 all zero, row 1 at
0x10; *code* GameInit reads from 0 into a 129-row table). Row layout as Silver's (*code*).

**ITEM0 = item definitions** (new): block 1 holds 254 records of **17 bytes** (4,318 bytes)
(*files*; *code* GameInit LoadItems). A record: base type, 3 name parts, plus, save bonus,
readied, unidentified mask, cursed, weight (word), quantity, value (word), then 3 bytes
(charges / effect / special, or a scroll's 3 spell ids). An item is made by copying a
definition by id: TREASURE now takes platinum, gems, jewelry, a count and that many
**item ids** (0xFF = a random scroll) instead of Silver's ITEM<disk> block of whole items;
shops' stock is a fixed id table in the code (*code* EclVm EclTreasure and the shop opcode).

**Monsters:** MON1CHA records are **510 bytes** (the Pools record); MON1ITM items are
**17-byte definitions** (Silver: 63-byte items widened to 67); MON1SPC effects 9 bytes as
before (*files*: raw sizes 510, multiples of 17, multiples of 9; *code* SaveLoad
LoadCreatureData).

**Item names**: still built from up to 3 name parts, now 125 parts (*code* GDConsts).

## 2. The character record

**439 bytes (0x1B7) in Silver, 510 (0x1FE) in Pools** (*code*, the record type; *files*:
every shipped CHRDATA<n>.SAV and every MON1CHA block is 510). Same at the start: name (0x00,
16), abilities (0x10, 12), exceptional Strength pair (0x1C). Everything after moves.

Field by field (Silver -> Pools; length in brackets where it changes) (*code*; our offsets
worked out from the field list, checked by the rebuild's own fixed offsets: Pools' NPC byte
at 0x147 and the import's copy targets; *files*: race, class, levels, XP, coins, HP read
sensibly from the shipped CHRDATA1-6.SAV at these Pools offsets):

| field | Silver | Pools |
|---|---|---|
| memorized spells | 0x1E [75] | 0x1E **[141]** |
| spell prep / time | 0x69 | 0xAB |
| base THAC0 (60-) | 0x6A | 0xAC |
| race | 0x6B | 0xAD (**renumbered**, see below) |
| class | 0x6C | 0xAE |
| Cure Disease uses (Silver) / poison count (Pools) | 0x6D | 0xAF (meaning changes; **open**) |
| age (word) | 0x6E | 0xB0 |
| max HP | 0x70 | 0xB2 |
| known spells | 0x71 [117] | 0xB3 **[126]** (ids 1-117 the same spells; 126 at 0x130: section 7.1) |
| attack level (Silver) | 0xE6 | - (Pools 0x130 is spell 126's known byte: section 7.1) |
| icon size | 0xE7 | 0x131 |
| saves | 0xE8 [5] | 0x132 |
| base movement | 0xED | 0x137 |
| highest level (Silver) / hit dice (Pools) | 0xEE | 0x138 |
| level at class change (dual) | 0xEF | 0x139 |
| drained levels, drained HP (Silver) | 0xF0, 0xF1 | - (Pools keeps old XP / old max HP, below) |
| Silver's "ninth thief byte" / Pools turn-undead level | 0xF2 | 0x13A |
| thief skills | 0xF3 [8] | 0x13B [8] |
| effects pointer | 0xFB | 0x143 |
| NPC / morale byte | 0xFF | 0x147 |
| modified | 0x100 | 0x148 |
| former class + spare (Silver) | 0x101-0x102 | 0x149-0x14A (unnamed) |
| coins | 0x103 **[7 words]** | 0x14B **[3 words: platinum, gems, jewelry]** |
| class levels | 0x111 [7] | 0x151 [7] |
| old (earlier class) levels | 0x118 [7] | 0x158 [7] |
| peak level per class (new) | - | 0x15F [7] (what a drain leaves; cleared on class change) |
| sex, alignment | 0x11F, 0x120 | 0x166, 0x167 |
| attacks x2 | 0x121 | 0x168 |
| unarmed rolls / dice / mod | 0x123 / 0x125 / 0x127 | 0x16A / 0x16C / 0x16E |
| base AC (60-) | 0x129 | 0x170 |
| use-Strength (Silver) | 0x12A | - |
| icon / creature id | 0x12B | 0x171 |
| XP (long) | 0x12C | 0x172 |
| XP before the last drain (new) | - | 0x176 (long) |
| max HP before the last drain (new) | - | 0x17A |
| class mask | 0x130 | 0x17B |
| rolled HP | 0x131 | 0x17C |
| spell slots | 0x132, 4 lists x 7 (cleric, druid, unused, magic-user) | 0x17D, **3 lists x 9** (cleric, druid, magic-user) |
| XP award (word) | 0x14E | 0x198 |
| Silver's xp-per-HP + 2 spare | 0x150-0x152 | - |
| icon head, body | 0x153, 0x154 | 0x19A, 0x19B |
| order number, icon size 2 | 0x155, 0x156 | 0x19C, 0x19D |
| icon colours [6] | 0x157 | 0x19E |
| creature type flags | 0x15D | 0x1A4 |
| target flags (Silver) / immunities (Pools) | 0x15E | 0x1A5 |
| Silver spare | 0x15F | - |
| item count | 0x160 | 0x1A6 |
| items pointer | 0x161 | 0x1A7 |
| readied pointers [13] | 0x165 | 0x1AB |
| hands, save bonus, load (word) | 0x199, 0x19A, 0x19B | 0x1DF, 0x1E0, 0x1E1 |
| next, combat pointers | 0x19D, 0x1A1 | 0x1E3, 0x1E7 |
| magic / spell resistance | 0x1A5 | 0x1EB |
| can-level flag (new; name drawn in another colour) | - | 0x1EC |
| status, in play, side (hostile), quickfight | 0x1A6-0x1A9 | 0x1ED-0x1F0 |
| THAC0 now, AC front/back [2] | 0x1AA, 0x1AB | 0x1F1, 0x1F2 |
| attacks left, rolls, dice, mod [2 each] | 0x1AD-0x1B4 | 0x1F4-0x1FB |
| HP, movement now | 0x1B5, 0x1B6 | 0x1FC, 0x1FD |

Value changes (*code*):
- **Races renumbered again**: Silver tribble 0, elf 1 ... human 6, monster 7; Pools drops the
  placeholder: elf 0, half-elf 1, dwarf 2, gnome 3, halfling 4, human 5, monster 6 (C_Race;
  the import subtracts 1). Note this is **the engine's Pool order shifted**: check
  record.json's map when writing Pools'.
- Classes: the same numbers; Pools has no cleric/thief (12) in its constants (**open**:
  whether that combination is creatable or just unnamed in the rebuild).
- Money: only **platinum, gems, jewelry** exist (C_Money gone; money pool, TREASURE, vault,
  share/take all three kinds) (*code* Money, Types TMoney; *files*: the pregens' coins
  read 200, 0, 0).
- Spell lists: magic-user is list 2 (Silver 3); levels up to 9; level tables go to level
  29 (spell slots) / 21 (THAC0) (*code* ClassCal).

**Items: 63 bytes again** (Curse's size): name string[40], in-use byte, next pointer, the
17-byte definition at 0x2E (type 0x2E, name parts 0x2F, plus 0x32, save bonus 0x33, readied
0x34, unidentified 0x35, cursed 0x36, weight 0x37, quantity 0x39, value 0x3A, charges /
effect / special 0x3C-0x3E). **No scroll bundles**: Silver's trailing 4-byte bundle pointer
is gone (*code*; *files*: .THG files are 315, 378, 441 = 5-7 x 63). Bytes 0x00-0x3E line up
with Silver's 67-byte item exactly (*code*).

**Effects: 9 bytes as before** (id, duration word, strength, on-remove, next pointer)
(*code*; *files*: .EFX 9 bytes). **open**: whether effect ids mean the same in both.

## 3. Saves, character files, vault, the import

**Names** (*code* SaveLoad; *files*: GOG SAVE folder):
- Saved game: **SAVGAM<x>.PTY** (Silver .DAT), letters A-J; plus **Z**, the transfer slot.
- Members: CHRDAT<x><n>.**SAV** (510) with **.THG** (items) and **.EFX** (effects) (Silver
  .SAV/.STF/.SFX); up to 8 members.
- A character saved alone: <NAME>.**PC** / .THG / .EFX (Silver .WHO / .STF / .SFX); the list
  wants files of exactly 510 bytes and hides those whose byte 0x147 is above 0x7F (NPCs).
- Vault: **VAULT<x>.DAT, one per save letter** (Silver one VAULT.DAT), working copy
  TMPVAULT.DAT in the save folder until the next save.

**SAVGAM<x>.PTY = 1,364 bytes** (Silver 5,469) (*code* SaveGame; *files*: SAVGAMA.PTY 1,364):
- 0x000 the 1,024-byte variable bank 0 only (no disk byte, no zones 1-2);
- 0x400 the party's square: x, y, facing, wall ahead, event (5);
- 0x405 saved interface state, 0x406 interface state;
- 0x407 wall set id (word), 0x409 its symbol slot (word);
- 0x40B member count; 0x40C eight 41-byte names (CHRDAT<x>1..8).
- (*files*: SAVGAMA.PTY: 7,13 facing 0; count 6; names CHRDATA1..)
- A load re-reads the map and wall set if in 3D, else the area picture; the script comes
  fresh from ECL1 as in Silver (*code* LoadGame).
- Save letter Z (transfer): written to the game folder without asking by the ECL exit to
  DOS (before the finale); GAME.EXE 1 loads it and **deletes** the .PTY, the member files
  and VAULTZ.DAT after reading (*code* ExitDos, FixMain, LoadGame, LoadVault).

**Vault** (*code* Vault, SaveLoad LoadVault/WriteVaultFile; *files*: VAULTA.DAT 12 bytes,
empty): three LongInt money totals (12 bytes; Silver seven, 28), then 63-byte items, no
bundle contents. Using the vault writes TMPVAULT.DAT; SAVE renames it to VAULT<x>.DAT, or
copies the last save's vault to the new letter when untouched.

**The Silver Blades import** (*code* SaveLoad LoadChar / LoadCharlist / LoadGame, CharGen
add-character menu):
- Where: ADD and LOAD both ask "POOLS SECRET EXIT". SECRET reads the POOL4.CFG import
  folder: single characters as **.WHO of exactly 439 bytes** (hidden when byte 0xFF > 0x7F,
  Silver's NPC byte); or a whole Silver save: **SAVGAM<x>.DAT**, of which only the member
  count and names at **0x1414** are read, then CHRDAT<x><n>.SAV + .STF + .SFX.
- From a Silver save: **only the party comes over**, no square, time or script state; Silver
  NPCs (byte >= 0x80) are dropped with their items and effects.
- The record is moved in 13 copied runs (Silver -> Pools offset, length): 0x00->0x00 30;
  0x69->0xAB 126; 0xE7->0x131 9; 0xF2->0x13A 17; 0x10B->0x14B 20; 0x11F->0x166 11;
  0x12B->0x171 5; 0x130->0x17B 9; 0x139->0x186 7; 0x147->0x18F 8; 0x153->0x19A 12;
  0x160->0x1A6 70; 0x1A6->0x1ED 17. Everything else starts at zero.
- **Kept:** name, abilities, exceptional Strength; race (minus 1), class, age, max HP,
  rolled HP; known spells 1-117; icon size, saves, movement; Silver's highest level
  becomes hit dice; dual level; thief skills; NPC/modified bytes; **platinum, gems,
  jewelry** (Silver coins 4-6); class levels and old levels; sex, alignment, attacks,
  unarmed dice, base AC; icon id, **XP**; class mask; icon head/body/colours; item count,
  hands, load, magic resistance; status, quickfight, HP, current values.
- **Dropped / reset:** copper, silver, electrum, gold (no exchange); memorized spells (all
  clear); Silver's attack level, drained levels/HP, use-Strength, xp award and the Silver
  spares; the peak levels, old XP and old max HP start at 0 (so no Restoration of a drain
  taken in Silver); spell 126's known byte (0x130; section 7.1) and the can-level flag start at 0; pointers
  cleared; creature type and immunities set to 2 (**open**: what 2 means in each).
- **Recomputed:** dual level = the highest old level for a human, else 0; max HP from
  Constitution again, and if that comes out lower the difference is added to rolled HP
  (max HP **never drops**); then the usual load pass: readied slots, load, AC, Strength;
  spell slots, THAC0 (capped at level 21 rows), saves, thief skills, attacks, class mask
  from the levels; known cleric (and paladin / ranger) spells filled in; non-cursed items
  the class can't use are unreadied (*code* CharHlp RecalcStats, ClassCal RecalcClassStats).
- **Levels and XP: no cap and no change** in the loader (*code*). **open**: whether Pools'
  opening script caps, drains or strips anything (not read here; ECL lane).
- **Items:** read as 63 bytes then skip Silver's 4-byte bundle pointer; a **scroll bundle
  (type 73) and its contents are dropped**; every **type 45 (Boots) gets plus 2** (Pools'
  Boots of Speed definition is +2) and every **type 58 (Cloak of Displacement) gets effect
  89** (Pools' own definition's); readied flags kept (*code*; *files*: ITEM0 definitions 33,
  48, 203 for the types).
- **Effects:** the .SFX effects are **kept** as they are (9 bytes) (*code*). **open**: any
  Silver effect id that means something else in Pools.
- Odd but harmless bytes: Silver's attack level (0xE6) lands on known spell 118 (Fire
  Touch) and Silver's 0xF2 on Pools' turn-undead level; the run 0x147->0x18F carries one byte
  of Silver's xp award into magic-user level-8 slots, which the recompute zeroes (*code*;
  **open**: whether a Silver character with a nonzero attack level shows Fire Touch as known;
  a DOSBox import would settle it).
- Party limits on ADD: at most 6 player characters and 8 in all, and no fourth ranger
  ("too many rangers in party") (*code* CharGen).

**open**, for a DOSBox pass: an import of one of our Silver saves (C:\SECRET\SAVE\) to see
money, Fire Touch, effects and items; the opening script's treatment of an imported party.

## 4. The script machine

Sources (read only, nothing copied): Talonius' Silver Blades rebuild v1.3 (`src/eclvm.pas`, `src/eclmenu.pas`) and
Pools rebuild v1.1 (`src/eclvm.pas`, `src/eclmenu.pas`, `src/types.pas` bank-0 record, `src/includes/c_ecl.pas`,
`gdconsts.pas`); our `content/silverblades/ecl.json`, `scripts/formats/ecl_script.gd`, `scripts/ecl_vm.gd`
(memory part), `docs/silver-blades-changes.md` section 4; Pools' `ECL1.DAX` through `tools/ecl.py --pools`.
Tags: *code* = read in the rebuild; *files* = counted in Pools' ECL1.DAX; **open** = not yet confirmed (DOSBox or
a second reading). Routine names are given only as places to look ("Pools eclvm EclCombat").

Counts in the lab's `data/c300/pd/ecl/counts.txt` and `addresses.txt`; the decoder's block list in `ecl/list.txt`.

### 4.0 The files at a glance

- *files*: Pools has **one** script file, ECL1.DAX, 56 blocks (1-4, 16-27, 32-42, 48-55, 64-77, 80-86). Silver has
  ECL1-3 chosen by disk number. Every block loads at 0x8000 (the decoder finds 0x8000 in all 56).
- *files*: **every block decodes with 0 errors** under `ecl.py --pools`; coverage 95-100% in most, lower in 17
  (6533/7593), 25 (3495/4394), 51 (2820/3611), 80 (2854/3704): bytes not reached by control flow (tables or dead
  code); **open** whether any of it is reached by a computed jump.
- *files*: operand types seen: 0x00, 0x01, 0x02, 0x03, 0x80, 0x81 only (no 0x04 long, no 0x05). Pools' operand
  reader has no case for 0x04/0x05 either (*code*, Pools eclmenu LoadEclVars), so ours may keep them only for Pool.
- *code*: `ecl.py`'s Pools table (POOLS_CHANGES) agrees with every handler's operand loads in the rebuild (checked one
  by one, this reading). Our runtime decoder (`ecl_script.gd`) has no Pools table yet: it needs the same changes
  through ecl.json "ops".

### 4.1 Decoding: the opcode table (first: nothing runs without it)

Silver -> Pools by opcode (*code*, both DispatchEclCommand; *files*: uses in Pools' scripts):

- *code* 0x0C SETUP MONSTER: 3 -> **4 operands** (adds a fourth: the directions the monsters may come from, kept for
  combat). *files* 486 uses.
- *code* 0x1D PARTY STRENGTH (1 operand) -> **WAIT KEY, 0 operands**: a one-choice "Press button or enter to
  continue" menu, then clears the bottom line (Pools eclvm EclContinuePrompt). *files* **1791 uses** (55 blocks).
- *code* 0x1F (unused in Silver) -> **JOURNAL ENTRY, 1 operand**: "This is recorded as journal entry N." in the text
  box from its top, then the same continue menu. *files* 93 uses.
- *code* 0x21 LOAD FILES: 3 -> **2 operands** (map, wall set; see section 4). *files* 51 uses.
- *code* 0x22 PARTY SURPRISE (2) -> **YES/NO, 0 operands**: a yes/no menu; yes sets the equal flag, no the not-equal
  flag (flags cleared first). *files* 375 uses.
- *code* 0x23 SURPRISE (4) -> **0 operands: clear the text box, refresh, EXIT** (Pools eclvm EclRedrawExit). A stop
  for control flow. *files* 751 uses.
- *code* 0x27 TREASURE: 8 fixed -> **4 fixed + N** (the fourth is the count of item operands that follow). *files* 145.
- *code* 0x29 ENCOUNTER MENU (14 operands) -> **does nothing, 0 operands** (steps one byte). *files* 1 use (block 49).
- *code* 0x2C PARLAY (6) -> **PLAY SOUND, 1 operand**: bit 0x80 set starts music piece (value & 0x7F); 2-14 plays that
  sound effect; others nothing. *files* 137 uses.
- *code* 0x31 SPRITE OFF (0) -> **a second horizontal menu, 2 + N operands** (as 0x2B, but first prints "what do you
  do?" in the text box). *files* 143 uses (0x2B itself: 40).
- *code* 0x37 LOAD PIECES (3) -> **FIND NPC, 2 operands** (name string, destination; section 5). *files* 48 uses.
- *code* 0x3C PROTECTION (empty, hangs) -> **STORE, 1 operand** (section 5). *files* 15 uses.
- *code* 0x3E DUMP: unchanged (removes the current member); *files* **22 uses** (Silver's scripts: none).
- *code* 0x40 DESTROY ITEMS: still 1 operand, now bit 0x80 = only magical items (bonus not 0). *files* 5 uses.
- *code* 0x34 CLOCK: 2 operands as Silver. *files*: **no Pools script uses CLOCK**.
- *code*: no opcode past 0x41 in either game; every other opcode keeps its operand count.
- *files* (uses of the unchanged ones, for priority): SAVE 4389, GOTO 3548, PRINT CLEAR 3390, IF_NE 2242, COMPARE 2122,
  EXIT 2006, IF_EQ 1606, PRINT 1493, AND 1114, LOAD MONSTER 979, OR 757, GOSUB 754, DELAY 549, RETURN 509, COMBAT
  463, PRINT RETURN 402, COPY/GET TABLE 382, ADD 368, PICTURE 272, ON GOTO 242, CALL 315, TREASURE 145, AWARD
  EXPERIENCE 111, SPELL 9, FIND ITEM 7, HAS EFFECT 4, CHECK PARTY 4, ROB 1, DIVIDE 2, VERTICAL MENU 3, CLEAR MONSTERS 3.

### 4.2 Memory: the banks and how wide a read is (second: every SAVE/COMPARE depends on it)

- *code* **The banks move and shrink** (Pools eclmenu GbvmZone): bank 0 = 0x0001-0x0400 (game and area variables),
  the current character = 0x0401-0x0800, the script = 0x8000-0x9DFF. **No third bank** (Silver 0x7A00-0x7BFF) and
  **no special zone above** (Silver's 0xC04B-0xC04F, 0x33D, 0x3DE...): anything else reads 0 and writes nothing.
  *files*: every data operand lies in the three banks (0 outside): bank 0 14,061 operand uses at 399 addresses, the
  character 254 at 31, the script image 332.
- *code* **Bank 0 is bytes, not word cells.** Silver keeps one 16-bit cell per address in its banks (as Pool and
  Curse, our `is_cell`); Pools' bank 0 is a 1024-byte record addressed as offset + 1. A read or write is **one byte
  for operand type 0x01 and two bytes (little-endian, spilling into the next address) for 0x02/0x03/0x80/0x81**
  (Pools eclmenu ReadGbvm/WriteGbvm width test). The destination operand's type picks a write's width.
  Ours: `read_var`/`write_var` give whole cells in Pool's windows and a byte elsewhere, never a 2-byte word: a Pools
  bank must be neither (a new rule, e.g. byte memory with type-3 words). *files*: type 0x03 (word) on bank 0 26 times,
  on the character 23 times; type 0x01 13,830 / 156.
- *code* Strings (SAVE of a string, INPUT STRING) go into bank 0 as bytes with a 0 after (WriteGbvmString); into the
  character window only at 0x401 (the name); type 0x81 reads a 0-terminated string from bank 0 or the script, or the
  name at 0x401. *files*: 0x81 operands 280 (bank 0 205, at 0x2xx-0x4xx; the character 75, 0x401 the name).
- *code* Where a width test bites: GET TABLE reads and writes with the **destination's** type; SAVE TABLE writes with
  the **value operand's** type (an immediate 0x00 writes a byte, 0x02 a word); FIND NPC writes with its **first**
  (string) operand's type, i.e. a word (the next cell gets 0); MENU results, RANDOM, INPUT NUMBER and the arithmetic
  use the destination's type.
- *code* DIVIDE leaves its remainder in bank 0x29 (a byte) (Silver 0x7F3F; ecl.json `divide_remainder`).
- *code* EclInit zeroes the rest period 0x2B and the interruption chance 0x2C on every block load, and zeroes the
  area scratch 0x97-0xC8 unless a saved game is being resumed (Silver: 0x4C00-0x4C1F and 0x7F79-0x7F82).
  *files*: 0x97-0xC8 are the scripts' busiest temporaries (0xBF alone: 2408 uses, 1367 writes; 0xC0 668; 0xC1 369).

#### 4.2a Bank 0's named cells (ECL address; Silver's counterpart where the role is the same)

From the bank-0 record layout (Pools types.pas, offset + 1) and the handlers that read each (*code*; each
correspondence is this reading's, **open** until a script use or DOSBox agrees):

- 0x01 monsters' to-hit bonus, 0x02 no magic, 0x03 movement state (LOAD FILES zeroes it: Silver's move lock 0x7EC9),
  0x05-0x0B the clock (Silver 0x4BC6-0x4BCC), 0x0F turn-undead penalty, 0x12 game speed, **0x13 map id** (0x4BC5),
  **0x14 the healer request** (temple, Silver 0x7EE2), 0x15 monsters beaten, **0x16 the previous script** (0x4BF2),
  0x17/0x18 the square before the last step (0x4BF0/0x4BF1), **0x19 search/look flags** (0x7ECA), **0x1A no area map**
  (0x4BFB), 0x1B the break percentage, 0x1C party movement bonus, 0x1D revive, 0x1E no combat items, 0x1F the mirror
  duel, **0x20 party size** (0x7F3E), 0x21 an edge clamp the step loop zeroes (0x7ED5), **0x22 the 3D flag** (0x4BE6),
  **0x24 the map pane**, 0x25/0x26 the party's cell on the area map, **0x27 the difficulty** (0x4CF4), 0x28 the price
  scale, 0x29 DIVIDE's remainder, 0x2B rest period, 0x2C interruption chance, 0x2E surprise mask, 0x2F party to-hit
  bonus, **0x30 the training mask** (0x7EA8), **0x31 open the vault** (0x4CFC), 0x33 river on combat maps, 0x36 allies
  attacked, **0x37 the encounter distance** (0x7EC1) and 0x38 its limit (0x7EC0), **0x39 PRINT's colour** (new), **0x3A
  the tile set** (new), 0x3B sky variant, 0xC6 the loaded 3D map.
- *code* Addresses the read handles itself (Pools eclmenu ReadGbvm): **0x34 x, 0x35 y** (Silver 0xC04B/0xC04C),
  **0x11 the facing** (0-3 in the 3D view, the 0-7 heading halved; raw outdoors; Silver 0xC04D), 0x23 the raw facing,
  **0x32 the wall ahead** (0xC04E), **0x2D the square's event** (0xC04F), **0x10 1 if any creature has Detect Magic**
  (new). *files*: 0x11 399 uses, 0x34 260, 0x35 247, 0x2D 106 (never written), 0x32 71.
- *code* Writes with side effects (Pools eclmenu WriteGbvm): 0x34/0x35/0x11 move or turn the party (0x11 taken mod 4)
  and mark the view for redraw; **0x22 switches between area map and 3D view**; **0x1A non-zero closes the automap**;
  **0x3A (below 5) loads that tile set's 8x8 symbols and redraws the interface**. The byte is stored in every case.
- *files*: 0x39 (PRINT's colour) is written **1476 times**: Pools' scripts colour their text per line.
- Gone with Silver's banks (*code*): 0x4BE7-0x4BE9 (picture-set flags), 0x4C38, 0x4CF5 (no XP award), 0x4CFD-0x4CFF
  (status-line x/y, facing offset), 0x7EE1 (staged portrait), 0x7F6C (the shop request), 0x7F12 (disk number), the
  0x7F22-0x7F26 wall-set writes.

#### 4.2b The character window (0x0401-0x0800) is the raw record

- *code* **A read is the member's own record byte (or word) at address - 0x401** (Pools eclmenu SpecialReadZ1): no
  computed fields. Silver's window (0x7C00 +) hands out chosen fields (status as 1-7, class levels with the old ones,
  the Charisma bonus at 0x2CF, the party index at 0x2B1...). Ours needs a table from window offset to our member's
  fields in Pools' layout (ecl.json `window_game` is the nearest existing key).
- *code* Offsets that Pools' scripts touch (record layout, Pools types.pas; address = offset + 0x401): name 0x401;
  the abilities 0x411-0x41C (pairs); memorized spells 0x41F-0x4AB (141 slots); race 0x4AE; class 0x4AF; hit-point max
  0x4B3; thief skills 0x53C-0x543; coins 0x54C-0x551 (three words: platinum, gems, jewelry); class levels 0x552-0x558,
  old levels 0x559-0x55F; gender 0x567; status 0x5EE (the raw status code: 0 okay, 3 fled, 4 unconscious, 5 dying,
  6 dead, 7 stone, 8 gone); current HP 0x5FD. *files*: 0x401 77 uses, 0x5EE 48, 0x54C 21, 0x54E 12, 0x41F 12.
- *code* Writes reach only: memorized spells, age (word), base movement, the three coin words, alignment, base AC,
  magic resistance, **status (and in play follows it: okay = in play)**, side, current HP (Pools eclmenu
  SpecialWriteZ1). Silver: a write of 1 to 0x7D00 revives; others ignored.
- *code* No "not found" gate on the window (Silver's 0x100 read gives 0 after a failed LOAD CHAR): Pools reads the
  member LOAD CHAR left current. Ours' rules load_char_not_found / not_found_sticks / who_clears_not_found don't apply
  to the read (WHO and LOAD CHAR still set or clear the flag; **open** who reads it).

### 4.3 CALL keys

- *code* Pools' CALL takes the operand's value as the key directly (no address bias): **1 the refresh** (re-reads the
  square's event; if a picture, sprite or move is pending, clears the monster flags, redraws the view and the status
  line, re-reads the wall ahead), **2 one step forward** (wraps at 0/15, re-reads event and wall), **3 the picture's
  next frame** and a pause. Silver: 0x2DCB refresh, 0xC01E step, 0xE804+0x7FFF frame, 0xB203 the sound, 0xC018 wall
  ahead outdoors. Pools has **no sound CALL** (sound is opcode 0x2C) and no wall-only CALL.
  *files*: key 1 237 uses (40 blocks), 2 54, 3 24 (all in block 4, the demo).
- Ours: ecl.json `calls` maps 1 -> the refresh, 2 -> the step, 3 -> the frame. Silver's refresh_clears_picture is
  Pools' too (*code*: the refresh clears the monster flags).

### 4.4 Handlers that changed

- *code* **PRINT / PRINT CLEAR** take their colour from bank 0x39 (1-15; 0 or above 15 gives 10, light green)
  (Pools eclvm EclPrint). Silver: always light green.
- *code* **SETUP MONSTER** (4 operands): sprite, greatest distance, picture, combat directions. **The monster's
  picture (PIC) shows at distance 0, or at once when the sprite is 255**; the sprite (SPRIT) only in a 3D area
  (Pools eclmenu DisplayMonster). Silver: no fourth operand, the staged portrait 0x7EE1, picture 255 clears.
- *code* **PICTURE**: 255 takes a picture or sprite down (redraws the view); **240 and above is a full-screen picture**
  (Silver 112), else a PIC in the view window. Outdoors with the map pane on, a big picture drops the sky and
  backdrop. No map-cursor picture (Silver 121), no portrait staging. The area's own picture after a fight comes from
  the tile set (240, 241, 242, 242, 245 for tile sets 0-4).
- *code* **LOAD FILES** (2 operands): map id below 0x7F, loaded only in a 3D area (stores 0x13, zeroes 0x03); a wall
  set other than 255 loaded **only if it is not the one loaded**, one slot (Silver: three slots through 0x37, 127 as
  255, the 0x4BE7-0x4BE9 nest). Then the frame, party and status line are redrawn if a box was left over the area map.
- *code* **LOAD MONSTER**: hostile monsters' HP scaled for difficulty 1-5 by (difficulty + 1) / 4 (1 half, 3 full,
  5 one and a half; never below 1); **difficulty 0 no scaling** (Silver: 0-4 by (d + 2)/4). A new monster only while
  fewer than **48** are loaded, clones up to 63 (Silver 63). Counts undead for turning (Silver counted thieves).
- *code* **TREASURE** (platinum, gems, jewelry, count, item...): the three amounts are **added** to the fight's money
  pool (three kinds, not seven coins); each item operand is an item definition id; **255 makes a random magic-user
  scroll of three spells**; a definition whose type is 255 is skipped (Pools eclvm EclTreasure, EclBuildRandomScroll).
  Silver: seven coin amounts **set**, then an ITEMn.DAX list (below 0x80) or 0x80+n random rolls.
- *code* **DAMAGE**: one roll before the branch, as Curse (Silver rolled per member); the volley re-rolls after each
  attack. **A made save with bit 0x10 halves the damage** (Silver and Curse: full damage); the save modifier is the
  low 4 bits (Silver 5). The party size comes from 0x20. Closing prompt "press <enter>/<return> to continue".
- *code* **AWARD EXPERIENCE**: the amount is **x 100** (word operand, so up to 6,553,500), shared by class count as
  Silver, credited only to members in play; the single form shows its message only when the member is in play; each
  recipient's "can level" mark is set (Pools eclvm EclAwardExperience). *files* 111 uses.
- *code* **DELAY** waits a fixed 600 ms (Silver: the game-speed pause).
- *code* **SPELL** looks through 141 memorized slots (0-140) of members **in play** only (Silver 75 slots, everyone).
- *code* **COMPARE AND** compares as strings when the first or third operand is a string (Silver: numbers only); with
  a number pair first and a string pair second it compares the first pair again (a quirk to keep).
- *code* **CHECK PARTY** (0x1E) reads its six operands and **does nothing** (Silver's key table is gone). *files* 4 uses
  (blocks 17, 25, 51, 80; key [041A], results to 0xBF/0xC8): the scripts then read cells it never wrote.
- *code* **LOAD CHARACTER**: bit 7 ignored (Silver: with the dump flags it removed the member). No not-found read.
- *code* **COMBAT**: no monsters loaded -> the vault if 0x31 = 1 (cleared), else the healer if 0x14 = 1 (then cleared;
  outdoors no redraw), else the after-combat screen. **No shop arm** (the shop is STORE). With monsters: **before every
  fight the handler adds up to ten copies of a fixed monster chosen by the tile set (59, 6, 2, 8, 59), with status 9**
  (Pools eclmenu CharFightsAlone) - **open**: what they are (placeholders, mirror images?) and whether they ever
  appear; then the distance cap, the fight, the after-combat screen, outdoors the area's picture again. Clears bit 1
  of 0x19.
- *code* **PROGRAM**: 0 the party menu (training/creation); **1 saves the party to the transfer save and quits with
  exit code 23** (the game's end; *files*: block 75 0x966C); **2 quits at once** (*files*: block 24 0x89BE); 9 camp,
  then EXIT when the map pane (0x24) is 1 (Silver: when 0x4C38 is 0); others nothing (*files*: 3 in the demo block 4,
  and one with a cell operand [00C0] in block 1 0x8677). **open**: what 23 hands to the launcher (FINAL.ACF?).
- *code* **NEW ECL**: always ECL1, no failed-load path, no disk number (Silver: ECLn by disk, a failed load restores).
- *code* **ADD NPC** as Silver; **REMOVE (0x3E)** as Silver's DUMP. **FIND ITEM** matches the item's type; **HAS
  EFFECT** as Silver. **ROB** as Silver (money three kinds).
- *code* **CLEAR MONSTERS** calls a shared clear of the encounter (Pools charhlp; **open**: whether it also empties
  the treasure, as Silver's does inline). STORE calls the same clear before and after.
- *code* **EXIT, GOTO, GOSUB, COMPARE, the arithmetic, RANDOM, SAVE, APPROACH, INPUT NUMBER/STRING, RETURN, the IFs,
  ON GOTO/GOSUB, AND/OR, GET/SAVE TABLE, CLOCK, PRINT RETURN, WHO, CLEAR BOX**: Silver's meaning (widths as section 2).
  INPUT NUMBER now limits its digits by operand 1; INPUT STRING its length (Silver: 40).

### 4.5 New handlers

- *code* **FIND NPC (0x37)**: looks for a party member whose name equals operand 1 and who is an NPC (npc byte above
  0x7F); writes its place from 0, +0x80 if out of play, or 255; written as a word (first operand's type).
- *code* **STORE (0x3C)**: category 1-11 (others 1) stocks a store from a fixed list in the program (170 slots; a slot
  of 255 a random scroll), each item shown identified (low three unidentified bits cleared), then the shop menu. The
  lists live in the executable: **ours must read them from GAME.EXE/OVR, not carry a table** (**open**: where).
  *files*: 15 uses, categories 1-6, 10 and four from cells ([00BF], [00C0], [00C2]).
- *code* **WAIT KEY (0x1D), JOURNAL ENTRY (0x1F), YES/NO (0x22), CLEAR-AND-EXIT (0x23), PLAY SOUND (0x2C), the
  prompted horizontal menu (0x31)**: section 1.
- Gone (*code*): PARTY STRENGTH, PARTY SURPRISE, SURPRISE, the encounter menu and PARLAY (with its flee test), SPRITE
  OFF, LOAD PIECES, PROTECTION, the portrait staging, the ECL trace.

### 4.6 Menus

- *code* Horizontal menus (0x2B, 0x31) no longer special-case one choice: no Enter-to-take, no replacement of
  "PRESS BUTTON OR RETURN TO CONTINUE." (ecl.json `press_text` has no Pools meaning). The continue menus (WAIT KEY,
  JOURNAL) take Escape as choice 0. Arrow keys in a 3D area step the highlighted member, as Silver.
- *code* The menu text is lower-cased with '~' marking each hotkey letter, as Silver; Pools' own prompts are mixed case
  ("what do you do?", "Press button or enter to continue").
- *code* The vertical menu (0x15) as Silver ("Select"). *files*: 3 uses only.
- **open**: whether Enter takes the highlighted choice in 0x2B/0x31 (decided in Pools menucore, not read here).

### 4.7 The skip after a false IF

- *code* Pools' skip table (Pools eclmenu SkipEclCmd) steps by fixed operand counts; TREASURE, both horizontal menus,
  the vertical menu and ON GOTO/GOSUB step one byte; CLOCK is still stepped as one operand (as Silver).
  *files*: no IF in Pools is followed by an opcode whose skip length differs from its real length (all 4,580 IF
  pairs checked): ours may skip by the decoded length.

### 4.8 The game loop

- *code* Start script 16 (Silver ECL2.17), demo 4 (Silver ECL1.3). The loop also ends on a script abort (set by the
  party menu). Same entry order as Silver: init (5), then on-move (1) and on-search (2) after each step; camp runs 3
  and, if interrupted, 4. No step sound in the loop (Silver played one when the square changed).
- *code* A NEW ECL inside a step's script runs the new block's init, on-move and on-search, repeating while scripts
  keep changing block (as Silver); the edge clamp 0x21 is zeroed first (Silver 0x7ED5).

### Order for our engine (what to change first)

1. ecl.json "ops" with section 1's 17 changes (decode); start/demo blocks; single ECL1.
2. A byte-memory model for Pools' bank 0 (width by operand type), the three new zones, the special addresses
   (x, y, facing, wall, event, Detect Magic) and the side-effect writes (0x22, 0x1A, 0x3A).
3. The character window as the raw record (read table, write list, status codes).
4. WAIT KEY, CLEAR-AND-EXIT, YES/NO, the prompted menu, PLAY SOUND, PRINT's colour (by use count).
5. CALL keys 1-3; JOURNAL ENTRY; FIND NPC; REMOVE.
6. SETUP MONSTER / PICTURE / LOAD FILES / LOAD MONSTER / TREASURE / COMBAT arms.
7. DAMAGE, AWARD EXPERIENCE x100, DELAY 600 ms, SPELL, COMPARE AND, CHECK PARTY as nothing, TAKE ITEMS' bit 0x80.
8. STORE (needs the stock lists from the program) and PROGRAM 1/2 (the end).
9. Open items to DOSBox: COMBAT's status-9 copies, CLEAR MONSTERS' treasure, Enter in menus, PROGRAM 1's exit,
   the bank-0 correspondences in 2a.

## 5. Rules
Sources: Talonius' rebuilds, Silver Blades v1.3 and Pools of Darkness v1.1. They were read only and nothing was copied.
Routines are named "Pools <unit>.pas <routine>" (Pools v1.1) or "Silver <unit>.pas <routine>" (Silver v1.3).
- *code*: read in the rebuild.
- **open**: unsure, or it depends on data outside the rebuild.

Nothing here has been checked in DOSBox. Each line tells what changes for our engine, which already runs Silver
(docs/silver-blades-changes.md section 5).

### 5.1 Characters, levels and training (the main path starts here)

**New characters**
- *code* Starting XP (Pools chargen.pas CreateCharacterMenu):
  - Single class: 1,500,001 XP (Silver 200,000).
  - Two classes: 750,000 (Silver 100,000).
  - Three classes: 500,000 (Silver 66,667).
  - Creation trains as far as the XP allows and does not trim the XP.
- *code* What that gives, worked out from the tables (verify on the screen):
  - Single-class cleric, fighter or magic-user: level 14.
  - Paladin: 12. Ranger: 13. Thief: 16.
- *code* Money: a new character gets 200 platinum (Silver: none, a thief 2d6 gold).
- *code* Starting kit: a new character gets a fixed set of items, by family: fighter-types, thief, cleric, or
  magic-user (Pools chargen.pas CreateStartingItems).
  - The items are numbered entries in the game's item file, and most come readied.
  - Arrows or darts come as a stack of 50.
- *code* A new magic-user's spellbook (Pools chargen.pas InitKnownSpells):
  - Every magic-user spell of levels 1-3.
  - Fixed groups for each higher level it has slots for.
  - Every magic-user spell once it has 9th-level slots.
  - Silver used fixed sets by exact magic-user level 6-9.
- *code* A new cleric knows every 1st-level cleric spell. Silver's alignment-based starting XP for clerics (2,000 /
  1,500) is gone.
- *code* Class minimums: every class now needs Charisma 6 or more (Silver: no Charisma minimum outside druid and
  paladin).
- *code* The race-to-class lists, the race ability limits, the ages and the alignments are as Silver's. The race ids
  start at elf = 0 (Silver had an unused race 0 first), which matters for the save layout.

**Levels and XP** (Pools classcal.pas XpForLevel, charhlp.pas CanLevelUp, chargen.pas TrainingMenu)
- *code* Levels run to 40.
  - The XP table holds levels 2-11.
  - Past 11, each level costs a fixed amount per class: cleric 225,000, fighter 250,000, paladin 350,000, ranger
    325,000, magic-user 375,000, thief 220,000. These steps match Silver's table, which ran to 15, or 18 for thieves.
  - Silver had a hard stop at the end of its table. Pools has none for humans below 40.
- *code* The level-11 thresholds for paladin and ranger are one XP lower than Silver's (1,050,000 and 650,000). **open**:
  looks like a slip in the original; check the training screen at that edge.
- *code* Demi-human caps (both a hard cap and the Strength / Intelligence steps):
  - They are Silver's for fighter, ranger, magic-user and half-elf cleric.
  - Silver's extra caps for dwarf and elf clerics are gone; those races can't be clerics anyway. The gnome cleric cap
    of 7 stays.
  - Thieves are uncapped for every race.
  - CanLevelUp also reads a race-by-class cap table.
- *code* Training (Pools chargen.pas TrainingMenu):
  - Free, as Silver.
  - No "we don't train that class here": the zone's trainer mask is no longer tested.
  - Silver's free-training cheat is gone.
  - Only a conscious (OKAY) character trains.
  - Multi-classes still train every eligible class at once, and the XP is still trimmed to one under the level after
    next.
- *code* Training no longer gives back drained levels. Silver gave back one drained level's HP per training. In Pools
  only Restoration does (section 6).
- *code* After every XP award and every training, a "can level up" flag is set on the character (CharHlp.CanLevelUp).
  **open**: where it shows. Probably a mark on the roster.

**Derived values** (Pools classcal.pas RecalcClassStats, RecalcSaves, RecalcSpellSlots)
- *code* THAC0 table: runs to level 21.
  - Fighter, paladin and ranger gain 2 every other level instead of 1 a level (THAC0 4 at 17 and up; Silver 3 at 18).
  - Cleric reaches 51 at 19 and up.
  - Magic-user is 40 at levels 1-5 (Silver 39), and 49 at 21.
- *code* Saving throws: the table runs to level 21, with new best values at levels 19-21 for cleric, magic-user and
  thief.
- *code* Dual-class humans: every derived value (THAC0, saves, spell slots, thief skills, caster level, backstab,
  lay on hands) uses the higher of the current and old class level, once the old class is active again.
  - Silver added the two levels for cleric slots, thief skills and backstab.
  - Silver's saves tested only one old class, because of a loop-variable slip.
- *code* Changing class (Pools classcal.pas ChangeClass) needs a conscious character. It also clears the
  memorized spells and the peak-level record. The ability tests (15 / 17) are Silver's.
- *code* The Constitution bonus to the paralysis save is added once per class the character has (a slip in the
  original). Silver added it once. The Constitution-bonus item still applies.
- *code* Attacks per round: fighter and paladin 3/2 from 7, 2/1 from 13; ranger from 8 and 15. As Silver.

**Spell slots** (Pools classcal.pas RecalcSpellSlots, RecalcClericSlots, TrimHighSpellSlots)
- *code* The slot tables now give each level's total, up to level 29 and spell level 9, instead of a gain per level.
- *code* Cleric spells go to level 7:
  - Wisdom 18 is needed for 7th-level spells, and 17 for 6th as before.
  - The Wisdom bonus slots for levels 1-4 are as Silver's.
- *code* Magic-user spells go to level 9:
  - Intelligence 16 is needed for 8th-level spells and 18 for 9th.
  - 6th and 7th still need 12 and 14.
  - The Ring of Wizardry still doubles the 5th-level slots.
- *code* Paladins get cleric spells of levels 1-4 from level 9. Rangers get druid spells 1-3 and magic-user spells 1-2
  from level 8. All are capped by the tables.
  - Clerics, paladins and rangers know every spell of a level they have slots for.
- *code* The memorized list holds 141 spells (Silver 75). The game record changes size (save layout).

### 5.2 Spells and memorizing

**Casting and memorizing**
- *code* Casting no longer empties the slot. The spell is marked cast, and a rest memorizes it again by itself (Pools
  charhlp.pas RemoveSpell; camp.pas CampMemorizeMenu).
  - MEMORIZE first shows the cast list: keep it as it is, or clear it to choose again.
  - This is the biggest change in play.
  - **open**: whether FIX's rest also brings the cast spells back (it rests through the same clock).
- *code* Memorizing time is as Silver's (4 or 6 hours plus 15 minutes a spell level). Slots are shown for levels 1-9.
- *code* Scroll bundles are gone (Silver magic.pas ScribeBundle and the bundle walks).
- *code* Spell range (Pools magic.pas CalcSpellRange): the per-level range is no longer divided by 4.
  - Ranges grow four times faster: Fireball 10 + 4 a level, Silver 10 + 1.
  - Items cast at 6 times the per-level range.
  - **open**: check one range in DOSBox.
- *code* Caster level for a dual-class is the higher of current and old, not the sum (Pools charhlp.pas GetCasterLevel).

**The spell list** (GDConsts spell table: 117 entries become 126; spells 1-100 keep their list and level)
- *code* New cleric spells:
  - 6th: Blade Barrier.
  - 7th: Restoration, Energy Drain, Destruction, Resurrection.
- *code* New druid 3rd (rangers): Cure Disease, Neutralize Poison, Hold Animal, Protection from Fire.
- *code* New magic-user spells:
  - 5th: Fire Touch, Iron Skin.
  - 8th: Mass Charm, Otto's Irresistible Dance, Mind Blank, Power Word Blind.
  - 9th: Meteor Swarm, Power Word Kill, Monster Summoning.
- *code* Record changes:
  - Heal: base range 0.
  - Barkskin: lasts 4 + 1 a level, on one chosen character (Silver: the party, no duration).
  - The magic-user's Bestow Curse: range 3, shorter duration.
  - Globe of Invulnerability: area 0 (**open**: caster only?).
  - The item spells now have names.

**Existing spells whose effect changed** (Pools magic.pas)
- *code* Fireball's routine also runs Delayed Blast Fireball. Delayed Blast is now instant: caster-level d6 plus the
  level, with no delay and no blast square. Silver's delay and its square are gone.
- *code* Stinking Cloud, Cloudkill and Blade Barrier are terrain patches that last the caster level in rounds (Blade
  Barrier three times that). Silver kept the cloud's clock as an effect on the caster.
  (Pools magic.pas SpellStinkingCloud; fxengine.pas ConsiderTerrainEffects, CountDownAreaEffects.)
  - Stinking Cloud: a save means coughing for 1d4+1 rounds and a lost spell; a failure means helpless for 1d4+1.
    Undead are spared.
  - Cloudkill: kills 4 HD and under; 5 HD saves at -4; 6 HD saves normally; more takes 1d10.
  - Blade Barrier: 8d8, which magic resistance can stop.
  - A cloud or barrier square under a creature blocks CAST and USE (Pools cbtacts.pas BeginRound).
- *code* Charm Person: monsters without the charmable type bit are unaffected, and so is anything bigger than one
  square.
- *code* Feeblemind now hits every class. The save is -1 for clerics, +4 for magic-users and +2 for the rest (Silver:
  listed classes only, so fighters and thieves were immune). The victim's cast spells don't come back on rest.
- *code* Entangle does something now: outdoors only, save or lose the turn (Silver: nothing).
- *code* Death Spell checks magic resistance on each target.
- *code* Disintegrate also destroys the failed target's items.
- *code* Enlarge is blocked by both Globes; Strength tops at 22.
- *code* Strength: paladins and rangers roll d8 too.
- *code* Dispel Magic tries every target, and the cloud patches as well.
- *code* Lightning Bolt and the Javelin: the Javelin's extra 1d6+20 first strike is gone. **open**: whether the bolt's
  path now steps in half squares.
- *code* Protection from Fire: a ranger gets the druid form, which absorbs 12 fire points a caster level and then ends;
  anyone else gets Resist Fire.
- *code* Remove Curse (Pools magic.pas SpellRemoveCurse): **open**. The rebuild removes the disease-Strength effect
  instead of Bestow Curse, and unreadies the first cursed item instead of lifting its curse. Probably an original bug:
  check in DOSBox before copying it.
- *code* Unchanged in substance: Sleep, Hold, Heal, Power Word Stun, Mirror Image, Haste, Slow, Fear, Confusion,
  Fire Shield, Raise Dead (no elves, -1 Constitution), Stone to Flesh.

**New spells** (Pools magic.pas)
- *code* Restoration: gives back one drained level and a share of the lost HP, in the class whose next level costs
  least. With one level lost the old XP comes back; otherwise the XP goes to that level's threshold.
- *code* Resurrection: the dead, not elves, with Constitution above 0. Full HP, poison removed, no Constitution loss.
- *code* Energy Drain: drains one level (section 6).
- *code* Destruction: kills unless magic resistance or an immunity bit stops it.
- *code* Hold Animal: save at -4 for one target, -2 for two, -1 for three. A non-animal always saves.
- *code* Mass Charm: a hit-dice budget of twice the caster level, each target saving at -2, never the caster's side.
- *code* Otto's Irresistible Dance: armor class 4 worse, and **every saving throw fails** while dancing (Pools
  fxengine.pas RollSavingThrow).
- *code* Iron Skin: armor class 4 better.
- *code* Fire Touch: 2d6 fire on hit.
- *code* Mind Blank: lasts 1440. It cancels charm, confusion, hold, feeblemind and fear.
- *code* Power Word Blind: blinds targets until their maximum HP pass 100 in total. **open**: which duration is used.
- *code* Power Word Kill: one target of 11-60 maximum HP, or else every target of 10 or less. Magic resistance applies.
- *code* Meteor Swarm: four meteors, each 10d4 on its path and 10d4 in the blast (save for half).
- *code* Monster Summoning: brings in up to two of the area's waiting monsters, which the engine loads before the
  fight, ten copies off the field (Pools eclmenu.pas CharFightsAlone).
- *code* New monster attacks:
  - Breaths: poison (green), lightning (blue, 9 squares), and red, white and black dragon breath (the great red
    24d10+12).
  - Charm gaze, paralysing gaze, and the beholder's eye rays (section 3).
  - Silver's spit, swallow-whole and fire-breath handlers are gone.

### 5.3 Combat

**To-hit, damage, attacks**
- *code* The difficulty level now changes the party's to-hit: +2 / +1 / 0 / -1 / -2 from Novice to Champion. In Silver
  the switch can never fire (Pools fxengine.pas AttackRoll). Monster HP scales as Silver's (difficulty numbered 1-5).
- *code* A natural 17-20 that hits marks a "beheading" hit, for the vorpal effect.
- *code* Elves only now get the +1 to hit with bows, long sword and short sword. Silver gave it to every race (Pools
  charhlp.pas WeaponAdjust).
- *code* Strength bonuses always apply; Silver's flag that gated them is gone. **open**: whether monsters gain Strength
  bonuses through their data.
- *code* Backstab: the multiplier is capped at 5, and two more weapon types qualify (Pools cbtacts.pas CalcWeaponDamage,
  IsBackstab). **open**: which items types 63 and 67 are.
- *code* Damage is 16-bit, so one hit can do more than 255.
- *code* Sweep attacks against level-0 foes are gone (Silver cbtacts.pas SweepAttack).
- *code* AC (Pools charhlp.pas RecalcStats):
  - A cloak is its own part, and only one counts.
  - Magic body armour cancels the plusses of both rings and cloaks of protection (Silver: rings only).
  - The cloak counts toward rear AC.
- *code* A second quarrel-type ammunition fills the bolt slot.

**Fight flow, movement, opportunity**
- *code* The fight now ends mid-round once a side is gone (Silver finished the round).
- *code* A combat-start trigger runs on every creature before round 1, and a zero-hit-points trigger runs when one
  falls.
- *code* The fight menu is one flat menu: MOVE AIM USE CAST TURN GUARD QUICK DELAY BANDAGE VIEW SPEED END (Silver hid
  GUARD, DELAY, BANDAGE and SPEED under DONE). CAST is offered only to a creature with a spell ready.
- *code* Turned creatures, and confused ones losing their turn, get no free swing at a creature stepping away.
- *code* The zone's movement change can be negative, never below 1. Outdoor squares can cost 2 (difficult ground).
- *code* Attacking an ally no longer turns every friendly NPC hostile.
- **open** The defender's stored facing after a frontal blow is reversed compared with Silver. It matters for flanking
  and backstab; check in a fight.
- *code* Fleeing, encumbrance and armour movement limits, dying (10 rounds, or 9 below 0), bandaging, initiative and
  the round limit are as Silver.

**Turn undead and leadership (new)**
- *code* TURN (Pools cbtacts.pas CombatTurnUndead, FindTurnUndeadTarget):
  - Who: clerics, and paladins from level 3 (turning as a cleric two levels lower).
  - The table is the usual AD&D one in shape: 13 undead ranks. Clerics above 8 use one column and 14 and up another.
    A zone value can lower the column.
  - One d20 an attempt, trying the strongest undead in sight first.
  - 1d12 undead are turned, or 1d6+6 where the table says destroy.
  - Tries per fight: as many as the undead loaded.
  - Turned undead flee; destroyed ones leave the fight.
  - Our game.json "turn_undead": false must be true for Pools.
- *code* The AI's clerics and paladins turn undead before thinking of spells (Pools combatai.pas TurnUndeadAi).
- *code* Leadership (Pools cbtacts.pas UseLeadership): at the start of a fight every party NPC is computer-run. Each
  paladin in the party rolls for each NPC with Intelligence over 3, and on success the player controls it.
  - The chance is 20 / 40 / 80% by paladin level, plus 5% a Charisma point over 13.

**AI and morale**
- *code* Spell choice is rewritten (Pools combatai.pas SelectSpellToCast, PickCastableSpell; cbtacts.pas RateSpell,
  RateSpellTarget, AimAreaSpell):
  - Spells are sorted by AI priority, and each is scored against the targets in sight.
  - No spell of 3rd level or lower at a Minor Globe, none of 4th or lower at a Globe, and nothing at over 50% magic
    resistance.
  - Area spells aim at the best square.
  - A warrior-heavy caster (by its fighter, paladin and ranger levels) casts less often.
  - Fleeing creatures don't cast.
- *code* The AI never uses wands or other items (Pools combatai.pas SelectItemToUse always says no).
- *code* The AI's weapon choice knows the target (Pools combatai.pas EquipWeaponAndArmor):
  - It skips weapons below the plus the target needs.
  - It halves weapons the target resists.
  - Its hands test is relaxed.
  - It uses the weapon's full range.
- *code* Morale (Pools combatai.pas CheckMorale): a morale over 102 is just high morale; Silver counted it as 0, which
  means always breaking. A turned creature runs at once.
- *code* The beholder's eyes (Pools cbtacts.pas AttackEyeRays): up to four different rays a round, chosen by range:
  - Disintegrate, Flesh to Stone, death, and 2d8+1 wounds at close range.
  - Fear, Slow and Sleep at any range.
- **open** A party NPC with no morale gets the party size as its morale (Pools combatst.pas InitCreatureCombatData).
  Probably a slip.

**Arenas**
- *code* Outdoor arenas are real: a river with fords, pairs of trees and scattered features by terrain (Pools
  combatst.pas BuildWildernessArena, PlaceRiver, PlaceTrees, ScatterFeatures). Silver's outdoor builder was empty.
- *code* The terrain table grows from 30 to 69 kinds, and icons come in up to 5 sizes.
- *code* Surprise comes only from the zone's surprise mask, -6 on initiative as Silver. Silver's SURPRISE, PARTY
  SURPRISE, PARTY STRENGTH and PARLAY commands are gone from the script engine. **open**: how Pools' scripts set
  surprise.

**After the fight** (Pools postcbt.pas DetermineLootExp, AwardExperience, DetermineCombatResults)
- *code* Monster XP is the monster's fixed award only. Silver added a term from its rolled HP.
- *code* Treasure XP: platinum 2 a coin (Silver 5); a gem 250 and jewellery 2,200 as Silver; 400 for each plus on a
  magic item.
- *code* The prime-requisite 10% is unchanged, and so are the clerics at Wisdom 15. No XP in the mirror duel. Silver's
  duel mode (highest level x 100) is gone.
- *code* NPCs no longer take a share of the money (Silver postcbt.pas NpcTreasureShare gone).
- *code* Like items merge into stacks of up to 255 (Pools postcbt.pas CoalesceItem).
- *code* 15 effects come off at the end of a fight (Silver 11).
- *code* Aging deaths: only party members age, and the gnome's age limit is 525 (Silver 750). **open**: maybe a slip
  in the table.

### 5.4 Effects (Pools effhndlr.pas; the name list grows from 120 to 127)
- *code* Real level drain (Pools effhndlr.pas DrainLevels; the one- and two-level drain handlers):
  - Each lost level comes off the highest class.
  - The XP goes halfway into the new level, and the level's HP are taken back, never leaving more than the levels
    allow (Pools viewchar.pas AdjustLevelHitPoints, HitPointCap).
  - The peak levels are kept for Restoration.
  - Memorized spells beyond the new slots are pruned, cast ones first (PruneSpells).
  - No levels left means death.
- *code* Weapon defences:
  - Only magic weapons hurt. Silver let a playable race or a creature under level 4 through.
  - +2 or better needed; +3 or better needed. An unarmed monster gets through by its hit dice
    (LimitDamageByResistance).
  - Half damage from cutting or piercing; half from crushing. Silver's crushing defence cancelled the blow outright.
  - Half damage from weapons below +3 and below +4. **open**: the names in the name list don't match the code.
- *code* New on-hit effects:
  - Vorpal: a beheading hit kills, unless the target is immune.
  - Giant slaying: 6d6 plus Strength, and +1 to hit.
  - Killed by blessed crossbow bolts.
  - Extra fire: +2d6, or +4d6.
  - Bullet rake: 8 attacks one time in four, else 4.
  - Multiple attacks with new weapons.
- *code* New defences and states:
  - Dragon fear: save at -4. The feared take -2 to hit and -2 damage.
  - Paralysing gaze: save at +3, held 10.
  - Immune to gaze; gaze reflectable; mirror ready.
  - Immune to disease.
  - Rakshasa protection: spells under 8th level do no damage.
  - Stunned: actions end.
  - Dancing.
- *code* Moved or changed:
  - The magic boots no longer improve armor class (Silver's Boots of Speed gave +2).
  - Berserk and confused-berserk swap ids, and dragon fear moves.
  - Our effects_own map in game.json needs a Pools version.
- *code* Gone: swallow whole, spit, fire breath, lasting invisibility, immune to paralysis and poison, immune to sleep
  and charm, and the cloud clocks.

### 5.5 Items, money and shops
- *code* Money is three kinds: platinum, gems and jewellery (Silver: copper to platinum, plus gems and jewellery).
  - Every price, sale and fee is in platinum.
  - Encumbrance counts the three kinds.
- *code* Gems and jewellery are appraised with Silver's rolls, but the values are in platinum, not gold. That is five
  times Silver's worth, since Silver's platinum is 5 gold. **open**: confirm on the appraise screen.
- *code* Identify: 20 platinum, from the character and then the pool. That is Silver's 100 gold in value.
- *code* Selling pays half the value in platinum. Two item types still divide a stack by 20 (arrows and quarrels as
  Silver, **open**: check the type numbers against the item file).
- *code* The item table comes from a data file, ITEM0.DAX (up to 254 templates), at game start (Pools gameinit.pas
  LoadItems). Shops, starting kits and random scrolls copy from it.
  - Silver built random items in code (Silver money.pas GenerateRandomItem gone).
  - For us: a content table loaded from ITEM0.DAX.
- *code* Shops (Pools eclvm.pas EclShop):
  - A script's SHOP names one of 11 stock lists held in the engine. Each list is a run of item-template numbers.
  - A special entry builds a random three-spell magic-user scroll (Pools eclmenu.pas EclBuildRandomScroll).
  - The price scale is the zone's, as Silver (a sixteenth up to eight times).
- *code* Carrying: 16 items, unless the new one stacks onto one already held. The weight limit is as Silver.
  - Like items join into stacks of up to 255 (Pools viewchar.pas JoinItem, CannotCarryItem).

### 5.6 Camp, rest, healing, temple
- *code* Natural healing (1 HP each 288 rest steps) and the rest clock are as Silver.
- *code* Camp FIX (Pools camp.pas CampFixMenu):
  - It does nothing in an anti-magic zone.
  - It no longer pools the cures already memorized. It plans from the slots of the spells the casters know and
    shortens the first rest when that is more healing than the party needs.
  - It adds Restoration (cleric 7th, 105 minutes a level) and Resurrection (105 minutes; preferred to Raise Dead, no
    Constitution loss) to the status cures.
  - It drops Cure Disease.
  - Feeblemind by Heal, stone, poison, Raise Dead's Constitution and HP loss, curse and blindness are as Silver.
  - **open** in the rebuild:
    - Resurrection is also counted from the 6th-level slots, and Remove Curse from the 4th magic-user slots in the
      second pass.
    - Blindness is cured on the current character rather than the blind one.
    - These are probably original slips.
- *code* Paladin Cure Disease cures nothing. The "is diseased" test is never set, so it always says "is not
  diseased", uses up a cure and cures the healthy (Pools viewchar.pas PaladinCureDisease). **open**: check in DOSBox
  before copying it.
- *code* Lay on hands is 2 HP a level, using the higher of the current and old level for a dual-class.
- *code* Temple menu: HEAL VIEW REPAIR EXIT. Still free (Pools temple.pas TempleMainMenu).
  - HEAL lists 11 cures: Restoration is new.
  - Its Heal no longer cures disease; it still leaves 1-4 HP short and lifts blindness and feeblemind.
  - Raise Dead refuses elves; the spell costs a point of Constitution as Silver.
  - Restoration asks first when no level is lost.
- *code* Temple REPAIR (new, Pools temple.pas RepairParty) heals the whole party at once, free, with no questions:
  - Feeblemind, blindness, disease and poison.
  - The dead by Resurrection, except elves.
  - Stone, and every lost level by Restoration.
  - All abilities are worked out again, and everyone not Gone comes back to full HP.
- *code* The difficulty menu (camp ALTER, LEVEL) has the same five words.
- *code* Camp ALTER: ORDER DROP SPEED ICON LEVEL. The camp menu: SAVE VIEW MAGIC REST ALTER FIX EXIT.

### 5.7 Exploring (rules the engine used to own)
- *code* Silver's engine-side BASH, PICK LOCK and KNOCK for locked doors are gone (Silver explore.pas BashDoor,
  PickLock, PartyCastsKnock). Pools' doors are script-driven: section 6.1's last line (main chat 301).
- *code* Overland movement has its own routine (Pools explore.pas MovePartyWilderness), and terrain sets the fight's
  arena.

## 6. Main chat 301: the import and bank 0, from the Player's DOSBox saves

The Lead's (a) (12-24 15:56): a DOSBox lab first, copied, not built. `~/gbr/lab/data/c301/pdlab/` holds a copy of the
Player's Pools lab (`pd.conf` pointed at the copy, `pdroot` with the import's source in `SECRET/SAVE`,
`font_pools.json`; it boots: `tools/boot.py H` reaches the walking menu, tools/lab/README.md 'Chat 301') and copies of three of the Player's saves (`saves/p163a_start`, `p163c_phlan_rested`,
`p164a_haldor_kit`). The Player's saves are the original's own output (Player 163 imported Silver Blades' final save,
slot H, `p162e_16_ending`, through LOAD SAVED GAME, SECRET, in DOSBox), so they settle lines without a new DOSBox
run. `imp301.py` compares each Silver record (439 bytes, `.STF` items 67 bytes, `.SFX`) with the Pools record the
original wrote right after the import (`p163a_start`, 510 bytes, `.THG` 63, `.EFX`), run by run (section 3's 13
runs); `bank0.py` reads bank 0 out of all 642 of the Player's `.PTY` saves (address A at file offset A - 1).
*seen* below means read from those saves' bytes; the second look is Player 163's sheets (README 'Player 163').

**6.1 The import (section 3's open lines):**
- **The 13 runs are right:** in all five imported members every byte inside the runs is Silver's own except the
  ones listed here, and every byte outside them is 0. The race byte drops by 1 (human 6 -> 5) in all five.
- **Money:** the run 0x10B -> 0x14B starts at Silver's platinum, and the class levels later in the same run (0x111
  -> 0x151) landed byte-exact, so platinum, gems and jewellery carry and copper, silver, electrum and gold are in no
  run (dropped). The party had no coins of the kept kinds (VALA's 1,095 platinum went with her: an NPC), so a
  nonzero carry is not seen yet; the run's alignment is.
- **Memorized spells all clear** (*seen*: 0 nonzero bytes in 0x1E-0xAA for all five; Silver's held 7-36 each).
- **Fire Touch:** Pools' known spell 118 (0x128) holds Silver's attack level byte (0xE6) in all five (14, 15, 1, 1,
  1): nonzero for every member, so **every imported character knows Fire Touch** (*seen*; Player 163 saw it in
  NESSA's grimoire). A character made in Pools (HALDOR) has 0.
- **Recomputed** (*seen*): base THAC0 (0xAC) and the current THAC0 and AC (0x1F1-0x1F3; KELVAN, TOMAS and ALWYN
  2 AC worse: the Cloak of Displacement's 2 is lost under magic armour, as Player 163 saw); the dual level (0x139)
  0 for humans who never changed class; **max HP kept, rolled HP raised** where the Constitution pass came out
  lower (GARRET +4, ALWYN +3, TOMAS +2, NESSA +1, KELVAN 0); the byte after the icon (0x19C, Silver's 0x155) is the
  member's place in the party, worked out again (one lower each: VALA's place gone); current movement (0x1FD)
  from the load (Silver's stored value was twice Pools'); creature type and immunities (0x1A4, 0x1A5) both 2;
  the record's pointers (0x143-0x146, the 0x1A7-0x1EA item and effect links).
- **Items:** all 16 a member came over; the 63 bytes are Silver's except the link (0x2A-0x2D). The Boots of Speed
  (type 45) **plus is set to 2** (Silver's 6), not raised by 2. The Cloaks of Displacement (type 58) are unchanged
  because Silver's already carry effect 89 (0x3D): the rule changes nothing for them. Readied (0x34) and
  identified (0x35) bytes kept (so unidentified names show, as Player 163 saw). No scroll bundle in this party.
- **Effects:** the five data bytes of every effect are Silver's (KELVAN 105, 89, 72; GARRET 61, 74, 89, 72; ...);
  only the 4-byte next link differs. Whether each id means the same in Pools: the buffs Player 163 cast (Bless 1 ...
  Barkskin 13) are Silver's ids; the item effects (61, 72, 74, 89, 105) still **open**.
- **The opening for an imported party** (*seen*, `p163a` -> `p163c` -> `p164a`): XP, class levels and money of the
  five unchanged through the code question, Rolf's tour, Phlan's first rest and the training hall (nobody can train:
  below the next level). Pools caps, drains and strips nothing at the start.

- **5.7's locked doors** (*files* + *seen*): Pools' scripts carry their own menus for what's locked: 9 horizontal
  menus with PICK (LOCK), BASH, FORCE (THE DOOR) or KNOCK (SPELL) in 8 blocks (21, 22, 33, 35, 64, 66, 68 twice, 83;
  e.g. NOTHING / USE KEYS / FORCE / PICK / KNOCK, KNOCK / BASH / CLIMB OVER / NOTHING), and the Player met them in
  DOSBox (tools/original_player/README.md: 'Player 172' the chest at 3,14 of 71, PICK LOCK by every member; 'Player 167'
  the shaman's vault, KNOCK; 'Player 176' site 1's guardshack, BASH). So the engine's own BASH / PICK / KNOCK (Silver's) has no part in Pools: ours must not offer it.

**6.2 Bank 0 (4.2a), across the 642 saves:**
- **0x20 = the member count** (0x40B) in 642 of 642: the party size, as read.
- **0x24 (the map pane) = 1 - 0x22 (the 3D flag)** in 642 of 642; 0x22 is 0 in 60 saves, the area-map ones (map
  17 around Hulburg and Thar, 32 before the aerie, 83 and 81's sites).
- **0x34, 0x35, 0x11 do not hold the square** (x 163, y 185, facing 99 of 642 agree with the save's 0x400-0x402):
  the stored bytes are stale, so a script's read must come from the party itself, as the code says (Silver's 0xC04B
  rule); ours must not read these from the bank.
- 0x13 (map id) = 0xC6 (the loaded 3D map) in 490 of the 582 3D saves; 0xC6 is 0 in most of the other 92: partly.
- **0x30 the training mask** is 127 only in the six saves in a training hall (`p185_lv1` ... `p185_trained`), 0 in
  636: agrees.
- 0x27 (the difficulty) is 3 in every save (the Player never changed it); 0x28 (the price scale), 0x31 (open the
  vault), 0x23 (the raw facing) and 0x03 (movement state) are 0 in every save; 0x39 (PRINT's colour) 0 in 619.
- Still **open** (a script use or a DOSBox read in play): 0x16 the previous script, 0x17/0x18 the square before
  the last step, 0x1A no area map (1 in 143), 0x2B/0x2C the rest period and interruption chance, 0x37/0x38, 0x3A/0x3B.
  **Named and routed: section 7.3 (main chat 302).**

**6.3 The engine, first steps (section 4's order; lab only, `GBR_GAME=pools`; nothing of Pools runs yet):**
- **ecl.json "ops"** (`content/pools/ecl.json`): section 4.1's table. Ours' decoder (`ecl_script.gd`) reads all 56
  blocks of ECL1 with no error and finds the same 34,001 instructions at the same offsets as `tools/ecl.py --pools`
  (lab `c301/t301a`, `t.gd`); no block reaches an opcode past 0x41. CALL 1 -> the engine's refresh, 2 -> its step.
- **The byte bank** (4.2): Pools' bank 0 can't sit on Pool's flags as Curse's and Silver's do: its meanings differ (its
  0xE7, used 13 times, would land on the engine's VIEW_3D). So bank 0 goes to 0xD000 (`EclVM.BYTE_BANK`, memory no
  engine cell names) and the cells the engine has a meaning for go to the engine's own, one 1-byte bank each (x, y,
  facing, wall ahead, the square's event, the party size, the 3D flag). Rule `byte_bank`: type 0x01 reads and writes
  a byte, 0x03 and 0x81 a little-endian word spilling into the next address (`EclVM._value` / `_write`). Checked
  headless (`t301a/w.gd`): Pools' byte, word and routes; Pool's cells and bytes as before.
- **The character window as the raw record** (4.2b): rule `window_raw` (`EclVM._char_get_raw` / `_char_set_raw`):
  window offset n is the current member's own record byte n, worked out live (`RecordMap.from_engine`), a byte at a
  time with the byte bank's widths; a string read at 0x401 is the name; writes reach the memorized spells, the coins,
  current HP and status. Headless on the GOG pregen BINKY (`t301a/win.gd`): the name, the length byte 5, platinum 200
  (a word), HP 89, status 0, race 1, XP's low word; a word write of 1,234 platinum and HP 50 reach the member. The
  window's other writes: section 7.4 (main chat 302).

## 7. Main chat 302: the record's fields bank 0's cells and the window's writes (lab only, `GBR_GAME=pools`)

Checked against the Player's DOSBox saves (`~/gbr/player_lab/.lab/player/saves/pools`, 642 saves, 4,503 character
records; read only) and headless in ours (lab `data/c302/t302a`). Task 2's order: (a), (c) and (d) here; (b) the .PTY save's layout (7.2; the writer still to do).

**7.1 The record's other fields (a)** (*seen* in the saves' bytes):
- **0x138 is the highest class level** in all 4,503 records (section 2's "hit dice" row: it is Silver's 0xEE, the same
  field). Now moved to the engine's 0x73 (record.json "highest level"); the round trip (`t302a/rt.gd`: every record
  through RecordMap.to_engine and from_engine) gives back every byte outside the memorized list (that list needs the
  member's own copy, as play passes it) and 0x73 equal to the highest level in 4,503 of 4,503.
- **0x139 and 0x158 are the dual level and the old levels** (the saves' dual-classed: ABAGAIL cleric 11 then
  magic-user, PAINE and NACACIA ranger 9 then magic-user / thief; 0x139 the old class's level). Kept in the game
  record as loaded: no engine field; Silver's rules read them from there by class_rules offsets, which Pools' game.json
  doesn't have yet (with its training).
- **0xAF is 1 for the paladin** (Guy de Valois, the GOG pregen) and 0 for every other class: Cure Disease uses, as
  Silver's 0x6D (section 2's "poison count" open line).
- **The drain fields** 0x15F (peak levels), 0x176 (XP) and 0x17A (max HP) are 0 in every record but GARRET's from
  `p231_inn3` on: his levels (29), his XP at that save, 150; the event that set them is not identified (a drain healed
  by Restoration fits; not filmed). Kept in the game record.
- 0x13A is 0 in every record (clerics too: not a turn-undead level in play, or never set); 0x130 is 1 in 198 records,
  all magic-users past level 22 (NESSA from 23), 0 otherwise: **settled (main 302, a second look): spell 126's known
  byte** (the known list runs 0xB3-0x130, ids 1-126, not 1-125; 126 is MONSTER SUMMONING, magic-user level 9; Talonius'
  Pools spell table and its spell loops to 126, read only). Over the Player's saves (`.lab/player/saves/pools`, 2,935
  distinct records) all 142 with 0x130 set know 123-125 too (POWER WORD BLIND, METEOR SWARM, POWER WORD KILL); 292
  know 124 / 125 and not 126. Not a highest level: section 2's "Pools 0x130: highest level" and the import's "highest
  level (0x130) starts at 0" mean this byte (0 is right: no Silver spell is 126). record.json unchanged (the engine's
  known list holds ids up to 56).
- 0x1EB (magic resistance) holds 88 for SILK and 255 in the Player's cheat saves (`p192_*`, `p213_*`); 0x1EC (the
  can-level flag) toggles 0 / 1 between saves of the same member.

**7.2 The .PTY save (b), its layout** (*seen*: all 642 of the Player's .PTY files are 1,364 bytes; Talonius' Pools
saveload.pas SaveGame for the order, read only). 0x000-0x3FF bank 0 as it stands (ECL address A at A - 1; its stale
square bytes kept: 0x34 / 0x35 equal the square in 109 of 642); **0x400 x, 0x401 y, 0x402 the facing x 2, 0x403 the
wall ahead, 0x404 the square's event**; 0x405 the interface state before the camp and 0x406 the camp's: (4, 2) in 575
saves, (3, 2) in 60 (the area map), (4, 0) in 7 (the import's first save, `p163a_start`, made outside camp); 0x407 the
wall set's id and 0x409 its slot, words (ids 0-6, slot 0 in every save); 0x40B the member count; 0x40C eight 41-byte
names (CHRDAT<x><n>: the slot's letter at the save; Jeremy's copies moved by hand keep J's names in H). Then each
member's CHRDAT<x><n>.SAV / .THG / .EFX (SaveChar) and the vault's file (the same rule as Death Knights', section
"Ours writes it" there).
**Ours doesn't write it yet.** OriginalSave's Death Knights writer (`_write_pty`, three banks a byte a cell) doesn't
fit: Pools' is one byte bank and the square after it. The writer needs bank 0's image (ours' EclVM.BYTE_BANK, 0xD000)
with the routed cells written back at their places (the party size 0x20, the 3D flag 0x22, prevX / prevY, 0x1A, the
rest cells: section 7.3), and the cells the engine keeps for itself routed first (the clock 0x05-0x0B, the game
speed 0x12, the difficulty 0x27, the training mask 0x30, PRINT's colour 0x39, ...: their engine homes as Curse's and
Silver's), else a save would carry the stale bytes; then the 0x400 block and the members through RecordMap (record.json
SAV / THG / EFX). The check: a Player's save loaded into ours and written back byte-equal (but the stale bytes), then
loaded by the original in `pdlab`. **Done, main chat 303: section 7.6.**

**7.3 Bank 0's open cells (c)** (Talonius' Pools types.pas TGbvmBank0 names each, read only; ECL address = the
record's offset + 1; the uses counted in every block of ECL1 by `tools/ecl.py --pools`, lab `/tmp` listing kept as
`t302a/pd_all.txt`):
- **0x16 the area script to load** (areaScriptId; 0 picks the default; the engine sets it at each load): 133 uses
  (67 COMPARE, 65 WRITE). No engine meaning in ours yet; stays a byte.
- **0x17 / 0x18 the party's square before its last step** (prevX / prevY: the engine writes them before each step in
  the 3D view and on the area map): 61 and 60 writes, scripts copying the square (0x34 / 0x35) in and back. **Routed**
  to the engine's PREVIOUS_X / PREVIOUS_Y (0x49F0 / 0x49F1), which ours already writes before a step.
- **0x1A no area map and no coordinates** (areaRestricted; the place line drops x,y): 46 writes. **Routed** to the
  engine's NO_COORDINATES (0x49FB, Curse's 0x4BFB).
- **0x2B / 0x2C the rest's period and interruption chance** (restPeriod / interruptPct: camp counts rest steps and
  rolls d100 against the chance at each period; "Your repose is suddenly interrupted!"): 93 and 103 uses. **Routed**
  to REST_PERIOD / REST_PERCENT (0x6DD2 / 0x6DD3). Found on the way: those two engine cells lie inside ours' 0x300-byte
  window range (0x6B00-0x6DFF), so with window_raw every read gave 0 and every write was lost; and main 302's first
  window change sent every bank-0 write (0xD000+) to the window. **Fixed:** `EclVM._in_window` (0x200 for Pools'
  510-byte window, Pool's 0x300 otherwise). Headless (`t302a/r3.gd`): each routed cell written and read back, the
  bank's bytes 0x16 and 0x19 kept; `w.gd` and `win2.gd` as before.
- 0x37 / 0x38 the encounter's distance and its limit (encounterDist / encounterDistLimit: the engine's, set at an
  approach): no script use. 0x3A the tile set (15 writes; a write of 0-4 reloads the 8x8 set and redraws: WriteGbvm),
  0x3B the sky variant (12 uses; the 3D view's sky 3 when set, before 14:00): not routed yet (Pools' pictures and sky
  aren't built).
- **Seen in DOSBox (main chat 303, `pdlab`, the Player's `p231_inn3` booted, lab `data/c303/pd303/poke_p231_inn3/poke.txt`;
  a first run `poke1_p231_inn3` agrees):** prevX / prevY are written before every step attempt in MOVE, a refused one
  too (12,11 facing N into a wall: the square stays, 0x17 / 0x18 go from 11,11 to 12,11; then E to 13,11: 12,11; a
  bump at 13,11: 13,11), and a turn leaves them; ours' rule as for Pool and Curse (the on-move's end writes the square,
  checks 24 and 45; Talonius' four rebuilds' game loops, read only, the same). **0x1A poked 1** drops the coordinates
  from the place line at the next redraw (row 15 `13,11 E 03:08` -> `N 03:08`, `E 03:08`), **poked 0** brings them back
  (`13,11 N 03:08`), as ours' NO_COORDINATES. AREA did nothing in this inn with either value (not settled there).
  **0x2B / 0x2C** (`poke2_p231_inn3/poke.txt`; a first run `poke2a_p231_inn3`, poked before ENCAMP, shows the camp's
  entry writing both back to 0 in this inn: the area's on-rest script runs at ENCAMP): poked 1 and 100 inside camp,
  REST for 2 hours stops after 5 minutes (03:07 -> 03:12) and the camp closes to the walking menu (the message went
  by unread): the period and the chance as routed (ours' REST_PERIOD / REST_PERCENT, set by the on-rest script).

**7.4 The window's writes (d)** (Talonius' Pools eclmenu.pas SpecialWriteZ1 and WriteGbvm, read only; *code*):
- The write reaches the window **once, with the operand's whole value**: a word write is not two byte writes. Only
  these offsets take it: the memorized spells 0x1E-0xAA (a byte), **age 0xB0 (the word; a write at 0xB1 is dropped)**,
  base movement 0x137, **a coin kind for any offset in 0x14B-0x150 ((offset - 0x14B) / 2 gets the whole value: a byte
  write at a coin's high byte sets the coin)**, alignment 0x167, base AC 0x170, magic resistance 0x1EB, **status 0x1ED
  (and in play = status is okay)**, side 0x1EF, current HP 0x1FC. Every other offset is dropped.
- **Ours now the same** (`EclVM._char_set_raw`, called once from `_write` for the window; Pools only, rule
  `window_raw`). Before: each byte of a word went separately and a coin's byte write kept the other byte; age,
  movement, alignment, base AC, magic resistance, side and in play weren't written. Headless on BINKY
  (`t302a/win2.gd`): age 34 -> 300 (a word; the byte at 0xB1 dropped), movement 12 -> 9, alignment 7 -> 4 (TRUE
  NEUTRAL), base AC 50 -> 55, magic resistance 0 -> 35 (the game record), status 0 -> 2 with in play 1 -> 0, side 0 -> 1,
  platinum 1,234 by a word, gems 7 by a byte at their high byte.
- **Open (a difference, lab only):** a memorized-spell write reads back moved: ours' member keeps the list sorted with
  the empty slots first (Curse's camp sort), so 23 written at 0x1E reads back at 0xAA; the original's window writes the
  slot as it is. No Pools script is known to write a spell slot; left until one does (known-differences.md).

**7.5 A combat note (Combat 227, board 2026-12-25 02:30):** Pools' arena builder draws door corners as Death Knights'
original does (*code*: Talonius' Pools combatst.pas FillCornerNorthWest / FillCornerNorthEast, read only; Death
Knights' seen in memory by Combat 227): content/pools/game.json now sets `arena_door_corners` (main chat 302), inert
until Pools' fights run.

**7.6 The .PTY writer (main chat 303; lab only, `GBR_GAME=pools`).**
- **The engine's own cells routed first** (content/pools/ecl.json "banks"; Talonius' Pools types.pas TGbvmBank0,
  gameinit.pas, camp.pas, gametime.pas, read only): the clock 0x05-0x0B (seven bytes: tenths, minutes, tens, hours,
  days, months, years) -> the engine's GameClock cells 0x49C6-0x49CC; the game speed 0x12 -> SPEED_CELL 0x49FC (the
  save and the load carry it; a new game 4); the difficulty 0x27 -> 0x4AF4 (game.json `difficulty`: base 1, 1 NOVICE
  to 5 CHAMPION, a new game 3; monster HP x (level + 1) div 4, Silver's (level + 2) div 4 on its 0-4: the same); the
  training mask 0x30 -> TRAINING_MASK 0x6DA8. **PRINT's colour 0x39 stays a bank byte**: ours' PRINT has no colour
  cell (Silver's has no such field; Pools' PRINT draws in [0x39], 10 when 0 or over 15; a new game 10): what PRINT
  draws in is open for when Pools' texts run. Pools' years wrap at 100 (ours' clock at 256); year 0 in all 642 saves.
- **The writer** (`OriginalSave._write_bank_pty`, game.json "save" layout `byte_bank`): bank 0's image is the engine's
  BYTE_BANK with each routed cell read from its engine home (`bank_image`), but the square's five routes (0x11, 0x2D,
  0x32, 0x34, 0x35): the bank keeps the bytes it had (stale in the original's saves too), the square going at 0x400;
  0x20 the member count; then 0x400-0x404 the square, 0x405 / 0x406 the states (4 or 3 by the 3D flag, then 2), the
  wall set and slot words, the count and the names; each member through RecordMap (.SAV / .THG / .EFX). The reader
  (`bank_from_pty`) puts bank 0 into BYTE_BANK and each routed byte into its home (the square from 0x400). main.gd's
  LOAD of a Pools save (the area from 0x13 / 0x16) waits for Pools' areas.
- **Round trip** (lab `data/c303/t303a/rt3.gd`, `rt3_all4.txt`: all 642 of the Player's saves loaded headless and
  written back): **the .PTY byte-equal in 642 of 642**, but the stale bytes: each name slot past its name (the last
  string written there) and the slots past the count; two saves moved by hand (J's names in H); the area map's odd
  facings (18 saves: known-differences.md). Members: 11,633 files, the differences all stale or open: the items' and
  effects' next links (THG +42-45, EFX +5-8: zeroed, as ours' Pool and Curse saves; the original rebuilds them), the
  combat cache 0x1F3-0x1FA (ours' recalculation without ITEM0) and the end flag on effects 50 / 57 (Combat's ids):
  known-differences.md. Found on the way and fixed: **Pools' racial effects** are Silver's ids (game.json
  `racial_effects`; ours used Pool's, so every non-human gained a stray 90, 97 or 107), and **a load adds none**
  (`racial_from_save`: an NPC dwarf of the saves, p176e-h's CHRDATH7, holds 26 and 47 without 97).
- **The original loads ours' rewrite** (`pdlab`, lab `data/c303/pd303/run.sh`, slot H; pdroot's SAVE put back,
  SAVE_SAME): the Player's `p231_inn3` (3D, Phlan's inn, 12,11 E) booted from its own files (A) and from ours' (B):
  the walking screen the same (`boot.txt`), and in memory bank 0 (1,024 bytes), the square and all six records (510
  bytes each, from DS:0x9CF2's list) byte-equal; the original works the combat cache out again at its load, so
  ours' zeroed dice don't reach it. Second look: `p168u_overland_71` (the area map, 3D flag 0): the same, all equal.

**7.7 The LOAD and the first area (main chat 304; lab only, `GBR_GAME=pools`).**
- **main.gd's LOAD of a Pools save** (`load_original_save`, layout `byte_bank`; Talonius' Pools saveload.pas LoadGame and
  eclvm.pas GameLoop, read only): one data set (ECL1, GEO1, WALLDEF1), so no set byte; the members from the names at
  0x40C; bank 0 through `OriginalSave.bank_from_pty` (every byte into the byte bank, each routed cell into its engine
  home, the square from 0x400); **the block is bank 0's 0x16** (areaScriptId, now routed to the engine's CURRENT_BLOCK
  0x49F2: 0 is the start script 16, as GameLoop's default; NEW ECL writes the block left there and the new block's init
  its own, as Silver's 0x4BF2) and **the 3D map bank 0's 0x13** (mapId, routed to AREA_MAP_ID 0x49C5: LOAD FILES 0x21
  writes it, below 0x7F in a 3D area; LoadGame's Load3DMap reads it); the 3D view from 0x22 (VIEW_3D); then the block's
  init runs through (game.json save `load_init_waits`, GameLoop's CallEclScript(vmRun[5])). ECL1.16's init opens with
  COMPARE [0016], 16 / IF_EQ EXIT: a save in block 16 must find 16 there.
- **Checked against the original** (pdlab, main 303's boots of the Player's saves, `data/c303/pd303/<save>/A/mem.txt`:
  bank 0 in memory once the walking menu is up; ours headless, lab `data/c304/t304a`, key `bank`, bank 0 as a save
  would write it after the load's init): **`p231_inn3`** (3D, block 64, map 64, 12,11 E): 1,024 of 1,024 bytes equal,
  the save's bank unchanged in both; **`p168u_overland_71`** (the area map, block 17, map 32, 0,1 W): 1,024 of 1,024
  equal, and the init's two writes (0x2B / 0x2C, the rest period and chance) made by both.
- **PRINT's colour** (ecl.json rules `print_colour` 0x0039; Talonius' Pools eclvm.pas EclPrint, read only): PRINT and
  PRINT_CLEAR draw in bank 0's 0x39, 10 when 0 or over 15 (Silver always 10). ECL1 writes 14 (a speaker's words) 778
  times and 0 698 times. Ours: the colour of the PRINT that began the box (`EclVM.text_colour`, GameScreen
  `message_colour`); a PRINT appended in another colour keeps the box's (known-differences.md). p231_inn3 holds 14 at
  0x39, so ECL1.16's DRAGONS DESCEND, entered from it, draws yellow.
- **A new game** (game.json `new_game`, `start_speed`; Talonius' Pools gameinit.pas InitializeGame / ResetGameState,
  read only): bank 0 zeroed but the difficulty 3, the 3D flag 1 and PRINT's colour 10; the party on 7,13 facing east
  (the creator's reset; north only at the very first boot); speed 4; no area script, so block 16, whose init places the
  party (15,0 W) and starts Rolf's welcome. *seen*: the Player's `p163a_start` (the original's save at the party menu
  before the adventure) holds exactly 7,13 E, 0x16 0, 0x22 1, 0x27 3, 0x39 10, 0x12 4. Ours headless: 15,0 W, the
  welcome in colour 14, YES, the tour from 11,2 S. Second look in DOSBox (main 304, pdlab from `p163a_start`,
  `c304/pd304/ng_run1.txt`, `ng_run2.txt`): BEGIN gives 15,0 W, 0x16 16, 0x39 14 and Rolf's welcome; YES 11,2 S with
  the place line 00:03 while the clock bytes already say 4 minutes (ECL1.16's walk adds the minute after its redraw
  CALL); RETURN keeps 00:03; RETURN 7,3 N 00:09. Ours' place line the same at each (`PLACE 11,2 S 00:03` twice, then
  `7,3 N 00:09`; ours' status log shows the live clock, 00:04).
- **The walking menu** (game.json `move_mode`, *seen*: the original's boots, main 303's `pd303/<save>/A/boot.txt` row
  24): MOVE AREA CAST VIEW ENCAMP SEARCH LOOK in a 3D area, as Silver's; ours headless the same, MOVE's EXIT, a step,
  EXIT back. The area map's MOVE ENCAMP not built (known-differences.md). With it, Combat 232's request: game.json
  menus `script_menu_first`, loot `menu_keeps_choice`, ecl.json rules `picture_blocks_monster`, `give_exp_text_40`
  (Death Knights' DOSBox rules, Pools' rebuild the same; not seen in Pools' DOSBox yet).

**7.8 The area map's walk (main chat 305; lab only, `GBR_GAME=pools`).**
- **The walk** (game.json `overland_walk`, `move_escape_leaves`; Talonius' Pools explore.pas MapMainMenu,
  MovePartyWilderness, ResolveMovement and eclvm.pas GameLoop, read only; ECL1.17 by `tools/ecl.py --pools`): on the
  area map (0x22 = 0) with the map pane on (0x24, ECL1.17's init writes 1) the walking menu is MOVE ENCAMP, MOVE's EXIT.
  An arrow, or Home / PgUp / PgDn / End for the four diagonals, sets the party's raw facing and ends the menu; the
  block's on-move runs (ECL1.17 0x8116: ON_GOSUB by **0x23, the raw facing 0-7**, to eight tables of the cell ahead,
  then 255 to **0x03, the movement state**, to refuse), then the cell (0x25 / 0x26) moves one that way (clamped to
  0-37 / 0-14) and 12 hours pass, then the square's script (entry 1: the places' names and DO YOU ENTER?, the
  encounter roll at 0x8BB6). A refused step takes no time. Esc in move mode leaves it and takes the step at the
  facing. Move mode stays on after a step. Blocks 25, 51 and 80 (the other area maps) read 0x23 the same way; no 3D
  block reads it.
- **Ours:** ecl.json routes **0x03 to the engine's MOVEMENT_BLOCK** (also the 3D step's refusal, unrouted before) and
  **0x23 to 0x49EA** (Champions' heading cell); main.gd `_kov_step` takes eight headings (`KOV_DELTA`), the diagonal
  keys (`diagonals`), `edge_clamps`; the save keeps the raw facing (game.json save `raw_facing`: the load puts .PTY
  0x402 there, a save on the area map writes it back; the bank image keeps the bank's own byte at 0x23; a 3D sync
  writes the facing doubled).
- **Checked against the original** (pdlab, the Player's `p168u_overland_71`, `data/c305/pd305/run.sh` + `walk.py`:
  bank 0's cells and rows 15-24 after each key; ours headless in `data/c305/t305a`, `peek=D024:2`): m, Up, Right,
  PgUp, PgDn, End: **7,1 -> 7,0 (CRATER OF VERDIGRIS.) -> 8,0 -> PgUp refused, no time -> 9,1 -> 8,2 (STEADING NEAR
  DRAGONHORN GAP. DO YOU ENTER? YES NO)**, 12 hours a step, equal in both (`walk4_`, `t305a/w6.log`); a second look,
  m, Right, Esc, m, Home, Down: **8,1, Esc steps on to 9,1 and shows MOVE ENCAMP, Home 8,0 (CRATER), Down 8,1**,
  equal (`esc_`, `t305a/w5_1.log`; ours' other two runs rolled ECL1.17's own encounters at 9,1 and 8,1: dice). Bank 0
  after the load still 1,024 of 1,024 for `p231_inn3` and `p168u_overland_71`; the round trip (`t305a/rt5.gd`,
  `rt5_all2.txt`) .PTY 642 of 642 **with the 18 area-map saves' diagonal facings now compared**, and main 303's
  101 effect end-flag differences gone (Combat 232's `effects_own`).
- **The new game's tour to its end** (*seen*: pdlab from `p163a_start`, `data/c305/pd305/runtour.sh` + `tour.py`,
  `tour.txt`; ours headless `t305a/tour1.log`): after 7,3 N 00:09 YES, the temple of Sune 3,2 N 00:14, YES, the
  fountain 3,6 E 00:18, RETURN, the park 3,6 W 00:18 (Rolf leaves: THE COUNCIL'S CHAMBERS ARE NOW DUE EAST), RETURN,
  the walking menu: squares, place lines and pages equal. **One difference, fixed:** the prompt under a page reads
  PRESS BUTTON OR ENTER TO CONTINUE in Pools (ecl.json `press_text`, as Death Knights'); ours had Pool's. The inn
  (`p231_inn3`) walked two ways (`pd305/w3d_`, `w3e_`; ours `inn1.log`, `inn2.log`): 11 places equal, no pages.
- **Pictures** (game.json `pictures` "vga"; scripts/formats/ega_picture.gd `decode_vga`; Talonius' Pools blit.pas
  PreparePic, read only): the plain blocks (height byte, width byte, x, y, frame count word, the palette's first slot
  and count, RGB triples, a nibble each, 32 bytes of padding for slots 32-143 else 4, a byte a pixel) decode in every
  file but the animated ones (BIGPIC1 7, TITLE 3, CPIC1 244, 8X8D1 6, CURSOR, BORDERS 4, SKYGRND 4, BACK1 6, CBODY 128,
  CHEAD 28, COMSPR 44: `t305a/pic5.gd`). BIGPIC1 240 against the original's area map (`pd305/walk4_.../end.png`, 2x):
  36,199 of 36,480 pixels equal once the 6-bit colours are scaled as DOSBox does (c x 255 / 63, rounded); the rest
  are the party's mark and the spots the picture's palette cycling changes (portrait.pas SelectPicturePalettePreset:
  240-246 have presets). Ours' picture viewer shows them (the title, `t305a/v0.png`). **Not yet:** PIC and SPRIT
  (portrait.pas LoadAnimation: a header with byte frame count, the palette, a key frame and first frame byte, each
  frame's size word and delay byte, RLE frames XORed on the key frame), the font (8X8D0 201, 1,416 bytes = 177 glyphs
  of 8 bytes?), the palette cycling.
- **The walking screen draws (main chat 306)** (*seen*: pdlab from the Player's `p231_inn3`, the inn at 12,11 E,
  `data/c306/pd306/shot_p231_inn3/boot.png` and `keys1_.../end.png`; ours windowed `data/r306/b0.png`-`b3.png`,
  compared at 320 x 200 by `pd306/cmp/cmp306.py`): **why it was blank:** main.gd's `_show()` returned at "no wall
  graphics found" before drawing anything (the screen's image stays transparent: Godot's clear colour), because Pools
  loads one wall set, not three LOAD_AREA_DECO slots. Now: LOAD FILES (0x21) <map> <wall set> sets it (ecl.json rule
  `load_files_walls`; the save's 0x407 as before), game.json `wall_sets` builds WALLDEF1's block of 15 walls with its
  symbols from 8X8D1's VGA block of the same id (wall_set.gd `_vga_tiles`: 256 frames of 8 x 8 bytes, palette slots
  32-143), the view drawn in 256 colours (dungeon_view.gd `vga_palette`: EGA's 16, the wall set's slots, the
  backdrop's 144-175); the backdrop as Death Knights' (game.json `backdrop`: BACK1 by wall set indoors, SKYGRND 1 /
  2 from hour 14 outdoors); the font 8X8D0 201 (game.json `font_file`); the frame from BORDERS.DAX by the tile set
  (bank 0's 0x3A, engine 0xD039: block 3's skulls in the inn, block 0's gold on the area map; game.json `frame` with
  `file`, `block_cell`, `base` 296, the joints as Death Knights': game_screen.gd, a small change in Combat's file);
  the walking menu's lit word inverse, Enter takes it, Right moves it (game.json `menus`); the party list's AC the
  record's cache (`list_ac_from_cache`: ours' own figures can't read ITEM0). **Equal:** the 3D view (walls, ceiling,
  floor), the frame, the party list, the menu, pixel for pixel at boot and after Enter, Esc, Right. **Still
  different:** ours' mini-map beside the view (QoL) and the place line (known-differences.md, Pools).
- **The area map draws (main chat 306)** (*seen*: pdlab from `p168u_overland_71` at boot,
  `data/c306/pd306/shot_p168u_overland_71/boot.png`; ours `data/r306/c5.png`): **0 of 64,000 pixels differ.** With
  bank 0's 0x22 (ours' VIEW_3D) 0 the top is BIGPIC1's area picture by the tile set (game.json `overland` `pictures`
  240 241 242 242 245 by `picture_cell` 0xD039; curse_overland.gd `picture_id`; Talonius' Pools mapview.pas
  DisplayMapView, read only), drawn even with no wall set loaded (main.gd `_show`); the party's mark CURSOR.DAX 1 at
  cell (1 + [0x25], 1 + [0x26]), its light magenta clear (game.json `big_pictures.marker` `pictures`, `clear_13`).
  Fixed on the way: a VGA picture's slots 0-15 are the standard 16 colours (ega_picture.gd `decode_vga`: BORDERS'
  white and yellow are slots 15 and 14; ours drew them black).
- **The animated blocks decode (main chat 306)** (ega_picture.gd `decode_vga_anim`, through `decode_any`; Talonius'
  Pools portrait.pas LoadAnimation and vgaframe.asm, read only): height word, width word in 8-pixel units, x, y, the
  last frame's number, the palette's first slot and count, RGB, a nibble a slot, 4 bytes, the key frame and the first
  shown frame, each frame's code size word and delay byte, the codes (a byte up to 0x7F: that many plus one literal
  bytes; above: the next byte 257 minus it times); the key frame whole, the others XORed on it. All of PIC1 (49) and
  SPRIT1 (29) decode with every byte used (`data/c306/pic306/anim306.py` and its sheets: PIC 7's spider in three
  frames, SPRIT 5's spider at three distances). A script PICTURE now shows the block's first frame (not yet compared
  in DOSBox).
- **The town out of the inn (main chat 306)** (*seen*: pdlab from `p231_inn3` by `data/c306/pd306/run.sh` against
  ours headless by the same keys, `cmp/cmp306.py` at 320 x 200). `m Left Left Up Up Up Up` to 10,11 W: the outdoor
  sky differed (ours SKYGRND 1's clouds, the original's red SKYGRND 4): Talonius' Pools view3d.pas DrawBackdrop, read
  only, takes 4 for a tile set other than 0 and 4 (here 3), 3 when the byte after the tile set (engine 0xD03A) is
  nonzero; game.json backdrop `tile_set_cell` and the rest, DungeonView.load_back; then the 3D view 0 pixels apart.
  On to `Right Up Up` (10,9 N, blocked after): equal; from there east to 13,9 and north to 13,6 N (`out4`): equal. South and east to 12,14 E (ECL1.64 0x8C3E SPRITE_START 255, 1,
  62, 0, VAMPIRES ARE BUILDING A MAUSOLEUM HERE.): ours kept the 3D view where the original shows PIC 62; ecl.json
  rules `sprite_255_picture_at_once`, `sprite_3d_only`, `hostile_directions` (Death Knights', from the same rebuild's
  EclSetupMonster / DisplayMonster): the picture and the text pixel-equal. Up at the page lit the member before in the
  original (three runs: no key HALDOR, one Up NESSA, two KELVAN; `out3b`, `out3c`, `out3`), ours kept HALDOR: game.json
  menus `press_steps_member` (Death Knights' key; the rebuild's EclContinuePrompt runs MenuHorizontalCharacterSelect),
  then all three equal. Every shot also differs in ours' mini-map and the time's place (QoL).
- **Open:** a PIC's animation (ours' `_start_picture_animation` reads Pool's layout only; the delays' unit), the 3D
  view's sprites (frame_indices for VGA, slots 176-255), the area picture's palette cycling (its presets read from
  GAME.EXE, not taken from the rebuild), the place line (known-differences.md, Pools); PRINT's colour mid-box, now seen (7,14 S's drow, `out7`; known-differences.md), not fixed; the council chambers
  not reached yet. 5,8 N's A WOMAN'S SCREAMS ECHO THROUGH THE PLAZA. (`out6`): equal. 11,8 W's guards (`out8`, SPRITE_START 8, 1): the
  figure missing in ours (the 3D view's sprites, above), the text and YES NO equal. Enter in move mode leaves it in
  the original (`out9`, `out10`), not in ours (known-differences.md).


**7.9 The town's pages and the display, against pdlab (main chat 307; lab only, `GBR_GAME=pools`).** The original by
`data/c307/pd307/run.sh` (`SV=`, `TAG=`, `KEYS=`; `shots.py` takes a shot after each key, `burstN` N shots as fast as
it can), ours by `ours.sh <tag> <keys>` (`data/r306/p`; `G=` a game folder made by `mkg.sh <save>`), compared by
`cmpall.sh <tag> [save]` (each shot at 320 x 200 by 8 x 8 cells, the mini-map and its time left out); routes by
`pathg.py` (GEO block, start, goal, the event numbers it may cross; a side passes when its wall is 0 or its door bits
aren't 0, as ours' step).
- **Fixed:** PRINT's own colour mid-box (ecl_vm.gd colour_runs; 7,14 S's drow pixel-equal; 3,13 S's Cadorna page, two
  colours, equal); SPRIT's VGA frames in the 3D view (EgaPicture.vga_anim_frames: 0 clear, 13 black, slots 176-255
  from the block) and `menus.monsters_always` (Pools' ALTER has no PICS): 11,8 W's guards equal; `picture_255_figure`
  (12,11 E's innkeep at distance 0, picture 255: the figure stays); JOURNAL_ENTRY's string from GAME.OVR (0x261D,
  `journal_text` "GAME.OVR:0x261D") in colour 10; the place line blank after a load until a move or turn
  (`save.load_blanks_place`); the walking menu's `walk_extended_keeps` and `walk_light_kept` (Combat 235's request:
  Down Down End End Home Up and VIEW's return, nine frames); the palette cycling of the overland picture and of a PIC
  (`palette_cycling`: the presets in GAME.EXE's unpacked image at 0xAB20, the picture-to-row choice in GAME.OVR's code
  at 0x3B936; the original turned BIGPIC 240's range every 0.22 s and PIC 149's two every 0.11 and 0.22 s: delay x 1
  hundredths, in real time with music or without: 7.10); a PIC's frames loop back to the block's loop frame, a delay of
  99 stands, and the PRESS prompt turns them (`press_animates`, *code*).
- **Fixed, the council chambers** (ECL1.23, from `p163b_phlan_camp` through 12,7 W's door: tag `council`): at the
  guard's DO YOU WISH AN AUDIENCE WITH THE COUNCIL? YES NO (9,7 W) the original's Right lit NO, Left lit YES and Enter
  took YES; ours ignored the arrows and Enter (only Y answered). Now `menus.enter_takes_lit` and `arrows_move_word`
  (as Death Knights'; the rebuild's MenuHorizontal); after it all 31 frames equal, Sasha's audience (PIC 130,
  JOURNAL_ENTRY 25) included; the second look (`cq3`: Right, Enter took NO) equal in both.
- **Fixed, Phlan's tour** (block 16 from `p163b_phlan_camp`, tag `tour`, 124 keys in `tour_keys.txt` built leg by leg
  by `legs.py`: the signs (SUNRISE INN, TOWN HALL, PASSENGER DOCK, CLOISTER OF TYR, TRAINING HALL, VALHEGEN PARK, TEMPLE
  OF TEMPUS, TEMPLE OF GOND), the priest at 12,3, the training hall's NO, the park's page, Traitor's Gate's guard and
  journal entry 57, the temples of Tempus' and Gond's NO): after the training hall's NO (ECL1.16 0x8B79 writes the old
  square back, then CLEAR_TEXT_EXIT) the original draws 7,3's street, ours kept 7,2's hall: rule `exit_redraws_moved`
  (Death Knights', Combat 229). Second look `tour2`: 122 of 124 equal; k113 and k122 differ only in PIC 149's red
  range's phase (the shot's moment, not a difference); `tour`'s k119 a blank capture of the original.
- **Fixed, Phlan's western half** (block 17; tag `w17`, 146 keys in `w17_keys.txt`: across at 0,5 W, the quaint
  shop, SMITHY'S CHOICE, FORTUNES TOLD, Sasha and her escort (SHALL WE GO NOW? NO), the shop at 2,10, TROLL TOSS TAVERN,
  SPENDTHRIFT INN, OLD GUILD ARMORY): ours never left block 16 (bank 0's 0x21, the leave-map flag of the rebuild's
  MoveForward, read by ECL1.16 0x8763, now ours' LEAVING_MAP in ecl.json). After it 144 of 146 frames equal: k29 the
  priest's PIC phase; **k82 logged** (known-differences: the view after the step across). The houses (event 43) left
  out: their lines are a RANDOM 2 (0x9267).
- **Equal, frame by frame:** from `p231_inn3` the innkeep's pages (12 frames), the walk west to 2,11 (20), to 3,13 S
  and Cadorna's ritual (18), to 8,3 W and Sasha's parade (28), to 11,2 N (27); from `p163b_phlan_camp` the inn's door
  (8) and the walk through Phlan to the temple of Sune (35 of 36; the 36th the PIC's turning, now built).
- **Not a difference:** the surf line at the seawall (ECL1.16 0x8EC8, RANDOM 99 under 16: the draws differ); Enter in move mode (chat 306 sent `Return`, which ours' key driver doesn't know; `Enter` leaves
  move mode as the original).
- **Logged (known-differences.md):** VIEW's sheet (Pools' own layout; Combat's file, board request).
- **Open:** the figure's approach by frame (SPRITE_ADVANCE: block 64's park and guards stand behind events whose
  scripts must run first); a PIC's frame animation by frame (no animated PIC on a reachable square of blocks 16 and 64;
  ECL1.4, 1.37, 1.53, 1.75, 1.81 and 1.82 use them).

**7.10 The cycling with music, and the view after the crossing (main chat 308; lab only, `GBR_GAME=pools`).**
- **The palette cycling with music: no multiplier** (the Lead's 12-26 08:46: what GOG's setup shows): pdlab copied
  to `data/pdsnd` with GOG's `dosbox_pod.conf` sound (SB16 at 220/7/1/5, OPL, the PC speaker; SND.COM resident: DOSBox
  logs the DSP reset) turned BIGPIC 240's range one slot every 0.2 s after a load (`cyc_p168u_overland_71`, 32 shots,
  22 turns in 4.2 s), as chat 307 saw without sound; and under a script's music piece too (Sasha's departure, ECL1.16
  0x95F4: PICTURE 243 after PLAY_SOUND 130; range 244-247, delay 9: a slot every 0.13 s in both `data/pdsnd` and
  pdlab, `bane_p163b_phlan_camp` b113: *seen* twice). Talonius' Pools menucore.pas waits delay x 5 DOS hundredths while
  the music driver is installed (read only), but the driver runs the DOS clock five times as fast, so the real pace
  is the same. Built for a while (`music_mult`, `Speaker.music`, pushed in c25bd28d) and reverted in this chat:
  `delay_mult` 1 in every case.
- **Fixed, a big picture outside the overland** (`bane_p163b_phlan_camp` k112): at A SPECTRAL HAND (ECL1.16 0x95F4,
  PICTURE 243) the original draws BIGPIC 243 across the top with no party list (Talonius' Pools eclvm.pas ShowPicture:
  240 and up is a BIGPIC, read only); ours drew the empty view frame and the list. Now `overland.big_from` 240, and a big picture's palette turns as the
  overland's (BIGPIC 243's range 244-247: ours' shots 0.5 s apart now differ in the water only).
- **Fixed, the view after the crossing** (known-differences, frame w17 k82): 0,5 W's step west runs ECL1.16 0x880C
  (PLAY_SOUND 10, LOAD_FILES 17, CALL 2, movement 255, EXIT); the walking loop then runs ResolveMovement (refused) and
  DisplayMapView, which draws the 3D view at the party's square and not the place line (Talonius' Pools and Pool v1.3
  eclvm.pas GameLoop, mapview.pas, read only). Ours kept block 16's gate (the script's move had no redraw op:
  `_stale_view`); now the refused step's path marks the stale view drawn (`_stale_view_done`) and keeps the old line.
  Ours again by w17's keys to k84 (`o_w17b`): 83 of 84 frames equal, k29 the logged PIC phase; k82 equal.
- **Fixed, a PIC's frame animation by frame** (task from chat 307: no animated PIC on blocks 16 and 64): the animated
  PICs of the scripts are 7 (3 frames, delays 10 3 3, palette row 0: ECL1.82's foyer and pets, 1.75), 47 (4, ECL1.53)
  and 137 (8, ECL1.81); reachable: ECL1.82's wandering pets with the Ward (event 0, 0x9BC1: after 5 steps a d100 under
  5, then a d100 to 50; 0x9C39 PICTURE 7, PETS SWARM ABOUT YOU, BUT, SENSING THE WARD, DO NOT ATTACK.), from
  `p180_torturer` Enter Right Right Up Right Up (13,10 S), the roll hit in pdlab (`data/pdsnd/pets_p180_torturer`, 24
  shots 0.15 s apart, `data/g308/pic/animf.py`: frame 0 1.0 s, frames 1 and 2 0.3 s each, a cycle of about 1.65 s;
  the palette row turning a slot a tick). Ours (rolls forced in the lab copy, `GBR_ROLLS`) ran the cycle in about 6 s:
  main.gd counted 0.02 s per poll of its one-shot Timer, which fires at most once a drawn frame. Now the clock's time
  since the last poll (scaled as the timer), the overshoot carried as the original turns on the tick itself (Talonius'
  Pools menucore.pas MenuHorizontal: delay x 10 hundredths since the last turn, read only): 1.66 s a cycle
  (`data/g308/o_ptc`). Every game's animated pictures share the code (Pool's and Curse's frames stood up to 1.7 times
  long at 60 fps).
- **Equal, frame by frame: Phlan's shops, inns and tavern** (block 17, from `p163b_phlan_camp` by w17's keys then
  legs: `data/c307/pd307/shop_keys.txt`, `inn_keys.txt`, `buy_keys.txt`): the armory's shop (event 37, 0x9126: PIC
  145, 'WILL YOU BUY?', NO back to 10,12), Ohlo's Mystic Devices (event 36, 0x908F: PIC 144, A YOUNG, YET
  DISTINGUISHED WOMAN GREETS YOU.), the Lakeside and Spendthrift inns' insides (events 51 E and 50 W, 0x9141: PIC
  146, 'WELCOME. THE COMMON ROOM IS FREE.'), the Troll Toss Tavern's sign (event 33; the tavern has no inside in the
  script), the signs between: `shop` 157 frames and `inn17` 195, equal but k29 (the PIC phase), k83-84 (the
  fountain's random line, ECL1.16's) and one blank DOSBox capture each (k87, k168; walk.txt shows the screen).
  After YES: the thank-you page's text equal; **logged**: the shop's screen (the original's menu keeps the picture,
  the greeting and the place line, and the picture stays after EXIT; ours has no Pools shop table yet: Combat's).

**7.11 Kuto's gate and the gate's dragons (main chat 309; lab only, `GBR_GAME=pools`).** Lab `data/c309/pd307`
(`kuto_keys.txt`, `drag_keys.txt`), ours `data/g309/ours309.sh` (`o_kuto5`, `o_drag`).
- **Where they are** (*code*, ECL1.16 and 1.17 by `tools/ecl.py --pools`): Kuto's gate is map 17's event 44 (0,4 and
  0,5, facing W): the step table's 0x92D7, Sasha's escort (her first words, then MY ESCORT IS PREPARED., then
  'SHALL WE GO NOW?'; YES the advance, TREASURE 0, 0, 0, 3, 250 x 3, then the departure of 7.10; NO 0x8B79 puts the
  party back). The guard (0x8826, A GUARD SALUTES AS YOU TRY THE GATE. 'ARE YOU LEAVING PHLAN?') is the on-move's
  event 44 facing W, read from the square the party stands on before the step, so only a party left on 0,4 or 0,5
  meets him. **The gate's dragons** (0x854C) are block 16's init with [0250] set (1 from `p207_marcus` on, Marcus'
  choice) and [00D3] not 255: entered from the overland's red tower (block 17's site 26 at 5,10 and 5,11: the
  ruined tower's warriors from Phlan, YES at 0x8962, NEW_ECL 16). The Player's `p225_realm` stands at 5,12: keys
  `Enter Up Enter Enter y` reach DRAGONS DESCEND AS YOU APPROACH THE GATE. PHLANERIANS COME TO YOUR AID.
- **Fixed, the second approach** (*seen*, `kuto4_p164b_kuto_gate`, keys `m Up n Up y`): after NO at 0,4 the original's
  next step west runs Sasha's line again; ours ran the guard at 1,4 (k04) and on YES the overland's TAKE_ITEMS (not
  built). 0x8B79 writes 1,4 back and 0x8B87 CLEAR_TEXT_EXIT; Pools' UpdateEclDisplay reads the square's event at the
  party's x, y again (Talonius' Pools eclmenu.pas, read only; Silver's and Curse's refresh doesn't); ours kept 0,4's 44.
  Now rule `exit_reads_square` (content/pools/ecl.json; ecl_vm.gd CLEAR_TEXT_EXIT). Ours again (`o_kuto5`): k01-k05
  equal (the walk, both SHALL WE GO NOW?, NO, YES, the advance's page).
- **Logged for Combat** (the TREASURE pages and the sheet, k06-k09): the original's THE PARTY HAS FOUND TREASURE (no
  '!') EACH CHARACTER RECEIVES 200 with PRESS BUTTON OR ENTER TO CONTINUE (ours '!', 0, Pool's prompt); the items page's
  picture (the hand and chest) and TAKE (ours none); the can-level-up colour; VIEW's sheet (ours AC 8, THAC0 3, no
  damage, MIRROR as the weapon line, a '*' and pluses on every item name).
- **The dragons, equal to the fight** (`drag_p225_realm` k01-k05): the red tower's three pages and the warriors'
  question equal but the overland's cycled river and falls (the phase); the dragons' page equal but the can-level-up
  colours (Combat's) and ours' mini-map. **The fight** (k06 on): the original's field shows the city wall and the
  Phlanerians; ours' combat art can't read Pools' DUNGCOM.DAX (an empty frame), the field grey, no figures (Combat's,
  board). After the fight (not reached): YOU MAKE IT THROUGH KUTO'S GATE., the warrior and the town hall (0x85D7-0x86AA).
- **Taydome's Keep's giants, a SPRITE_ADVANCE with no fight** (Player's `p164f_thar_rested` on the overland at the
  keep's door; keys `Enter Left Left Left y Enter Enter`, `c309/pd307/thar_keys.txt`): A STOCKADE MANNED BY GIANTS
  AND OGRES. DO YOU ENTER? YES, ECL1.22's init: YOU ENTER AN ANCIENT FORTRESS., then 0x8082 SPRITE_START 23, 2,
  DELAY, SPRITE_ADVANCE, DELAY, SPRITE_ADVANCE, GIANTS SURROUND YOU. ... LEAVE WAIT ATTACK GREET; LEAVE back to the
  overland's question (0x82DF). Three fixes, each *seen* (frames `thar_p164f_thar_rested` k07, k09; the approach
  by Enter sent and shots at once, `thar2`, `thar3` and `data/pdsnd/thar_p164f_thar_rested`: three runs, two
  setups):
  - **The menu's question:** MENU_HORIZONTAL_BOX (0x31) adds WHAT DO YOU DO? in colour 10 after the speaker's
    yellow words (Talonius' Pools eclvm.pas EclHMenu, read only; GAME.OVR's string at 0x1212): game.json
    `menu_box_prompt` "GAME.OVR:0x1212", and ecl_vm.gd gives it its colour run (games with print_colour).
  - **LEAVE:** 0x82DF retreats into the keep when [00C1] is 1, else NEW_ECL 17. The overland's search writes the
    party's row into [00C1] (1 here), but an area's script load zeroes bank 0's area state, ECL 0x97-0xC8, unless a
    save is resuming (Talonius' Pools eclmenu.pas EclInit and types.pas TAreaState, read only): ecl.json rule
    `init_zeroes` (engine 0xD096-0xD0C7, main.gd beside Pool's 0x4A00-0x4A1F). Ours had retreated, YOU RETREAT INTO
    THE KEEP. at 7,14.
  - **The DELAY:** the giant at 2, 1 and 0 about 0.1-0.2 s apart (0.13 s on the mean) in all three runs; ours waited
    0.9 s each (Pool's speed x 225 ms). Pools' DELAY is Crt.Delay(600) (eclvm.pas EclDelay), calibrated against a
    BIOS tick the music driver runs five times as fast (7.10): game.json `delay_ms` 120. Ours now about 0.2 s for
    the approach (`g309/o_tharc`, a capture loop: `g309/capb.sh`).
  - Equal after: k01-k09 but the overland's cycled river (the phase) and the can-level-up colours (Combat's).
    **Logged:** the original's row 24 reads LOADING...PLEASE WAIT while the figure's picture loads (b00-b02); ours'
    row stays blank.

**7.12 Mulmaster's gate and streets, the can-level-up colours (main chat 310; lab only, `GBR_GAME=pools`).** Lab
`data/c310/pd307` (`mul_keys.txt`, frames `mul2_p225_mulgate`, `cmp_mul2.txt` / `cmp_mul3.txt`), ours
`data/g310/ours310.sh` (`o_mul2` before, `o_mul3` after), map 19's squares by `data/c310/st310/bfs.py`.
- **Where** (*code*, ECL1.17 and 1.26 by `tools/ecl.py --pools`): the overland's site 15 (0x879F) is THE BLACK CITY
  OF MULMASTER. / DO YOU ENTER?, YES NEW_ECL 26 (map 19). Block 26's step table (0x812E, 27 entries): 13 the gate's
  guards (0x83B3: GUARDS LOOK YOU OVER SUSPICIOUSLY. MENU_HORIZONTAL_BOX MOVE ON / ATTACK / LEAVE; GLARE BACK in place
  of ATTACK after a fight at the gate), 1 the Banites' chant (0x92EA, JOURNAL_ENTRY 24 once), 2-7 the signs (A SIGN
  OVER THIS DOOR READS 'ANIMAL PITS' ...), 9 the recruiter (0x8F0A), 12 the shop's 'WANT ANYTHING?' (0x8504, SHOP 6),
  16 the officious man (the arena's sentence), 20-23 the arena and pens (fights). The bar (8) and the inn (10) were
  not reached from the gate without crossing other events' squares (not tried this run).
- **Equal, frame by frame** (from the Player's `p225_mulgate` by `Enter Up Enter Enter m ...`, 46 frames): the site's
  question, the guards' page and MOVE ON, the walk to 3,4 (the chant, JOURNAL ENTRY 24's page), the sign at 3,6, the
  recruiter's two pages at 1,6, back east along row 2 to the signs at 12,1 and 12,0, the shop's question at 13,0 and NO
  (the party put back to 12,0). Move mode survives every page in both. Differences: k01-k02 the overland's cycled water
  (the phase), and the party list's names (below).
- **Fixed, the can-level-up colours** (*seen*: the original draws ALWYN, GARRET and TOMAS light magenta from the
  guards' page on, ours light cyan): Combat 239's keys (board 12:09; tested on Sasha's frames): game.json
  `name_level_up` (0x10B, colour 13) and `level_up_table` (GAME.EXE's class XP and race caps; stat caps from Talonius'
  Pools charhlp.pas CanLevelUp, read only), record.json's can-level byte 0x1EC to the engine's 0x10B. After: k03-k46
  all equal (`o_mul3`).

**7.13 Myth Drannor's streets, FIND_NPC (main chat 310; lab only, `GBR_GAME=pools`).** Lab `data/c310/pd307`
(`mdw_keys.txt`, `mde_keys.txt`; frames `mdw_p194_md_in`, `mde_p194_md_in`), ours `data/g310` (`o_mdw` before,
`o_mdw2`, `o_mde` after).
- **Where** (*code*, ECL1.66): block 66's step table (0x8B2B, 18 entries over GEO1 66's events): 2 the elf at the
  table (10,7: FIND_NPC "NACACIA", then DETECT MAGIC / APPROACH / CHARGE / LEAVE, a rakshasa), 4 Nacacia's tracks
  (13,6: 0x8F55), 12 the knights' bodies (2,9: Nacacia's LEAVE HER / COMFORT HER / STAND HER UP), 14 the fine home
  (12,1), 16 the dusty rooms, the rest fights. The narrow passage north of 10,8 (0x880A, CONTINUE?: a roll for the
  rocks). Random dracolisks only after 25 steps ([00A1], 3 in the Player's `p194_md_in`). The overland walk from
  `p194_realms` to the ruins (seven steps south) met a random fight in one run of two: not used.
- **Fixed, FIND_NPC** (Pools' 0x37, *seen*: `mdw` k08 at 13,6, NACACIA BENDS TO ONE KNEE ... with her PIC, in
  colour 14; ours printed it green with NOT BUILT YET: UNHANDLED FIND_NPC): the first party member of that name whose
  npc byte is 128 or more answers its place from 0, plus 0x80 when out of play (+0x10D 0); none 255 (Talonius' Pools
  EclFindNpc, read only). After: `mdw` 24 of 24 frames equal. **Second look** (`mde`, to the elf by 10,8 and the
  passage's YES): k23 the elf's page with NACACIA STEPS FORWARD. 'DEAR FRIEND ... WHAT DO YOU DO? and its menu
  equal; k22 (the passage's YOU MAKE IT THROUGH WITHOUT MISHAP.) equal by the original's row text (its shot failed).
- **Fixed, the member a hit lights** (*seen*, `mdl` from the same save, the passage's YES: the rocks struck NACACIA in
  both games, 5 and 8 points: dice): the original's hit page lights NACACIA (the LOAD_CHAR walk's member) and keeps her
  lit over the elf's page and after LEAVE's CLEAR_TEXT_EXIT (k22-k25); ours kept HALDOR. Pools' ecl.json now takes
  Curse's and Silver's `damage_lights_current` and `exit_keeps_list` (Talonius' Pools EclInflictDamage redraws the list
  on the current member; EclExit, read only: only EXIT and PROGRAM put the loaded member back). After (`o_mdl2`): k23-k25
  equal, k22 only the damage's number. The elf's LEAVE (k24: back to 10,8, EXIT; k25 Enter: the walking menu) equal.
  Also equal: the fine home at 12,1 (`mdh`, 10 frames: its page, then Enter in move mode back to the walking menu).

**7.14 The fight and sheet keys, Strength, the gauntlets, the cloak, the items' names (main chat 311; lab only,
`GBR_GAME=pools`).** Combat 240's 14:05 request (its lab `combat240`, tested there against main 309's pdlab frames):
content/pools/game.json `fight_menu` (two rows, TURN by the record's undead loads 0x13A), `clutter` false,
`monster_side` record, `monster_file` 1, `menus.list_title_rope` false, `items_header` 0 (Pools' ITEMS has no 2-byte
header: scripts/formats/item_types.gd read every type 2 bytes off). The sheet's rest, from Talonius' Pools (read only)
and seen against pdlab `c309/pd307/kuto5_p164b_kuto_gate` (KELVAN, k08 the sheet, k09 the items):
- **Strength counts for everyone**: Pools' record has no "use strength" byte (charhlp.pas StrToHitAdjust); ours read
  the engine's 0xAA as 0, so no Strength bonus (THAC0 4, 1D8+4; the original 1, 1D8+10). record.json `constants`.
- **The readied-item codes** are Silver's (viewchar.pas ToggleItemEffect: 0, 1, 3, 5, 9; fxengine.pas RecalcAbility):
  game.json `curse_item_codes`, `item_codes` with kinds 0, 3, 5, 9. Kind 1, the Ring of Wizardry, left out (Pools'
  slots are three lists of nine at 0x17D; ours' slot reader would write the movement byte): known-differences.md.
- **A cloak's plus** is kept apart (the last readied cloak's) and magic body armour cancels it, as a ring's
  (AddItemArmorAdjust, slot 7; RecalcStats): `armor_cloak_slot` 7. KELVAN's AC -2 (ours -4 before).
- **The '*'** where a score differs from its base (viewchar.pas PrintStat): sheet `changed_mark`.
- **The items' names** from GAME.EXE's word table (unpacked, 21-byte entries as Pool's): `item_words_exe`; without it
  ours added the plus to every name (SCIMITAR +4 where the unidentified word stays hidden). The stack's s
  (PrintItemString): Pool's rule with type 55 and the missiles' types 30, 5, 7, 12 unless word 3 is 93
  (`item_plural_pool`).
After (`data/g311/kuto3`): k06-k09 0 px from the original. The dragons' fight (`g311/drag`, keys_drag): the menu's two
rows as the original's but **no CAST** for TOMAS: ours has no spell table for Pools (scripts/formats/spell_table.gd reads
START.EXE; Pools keeps its spells in GAME.EXE), so `_combat.magic` is null (Combat's, board); the field's placement
differs (dice, not compared).

**7.15 After the dragons' fight; Myth Drannor's knights' bodies and the skeleton; GIVE_EXP, the Boots, the no-XP cell
(main chat 311; lab only, `GBR_GAME=pools`).** Lab `data/g311` (`prun311.sh`: pdlab with P= a saves folder; ours by
`orun311.sh` from the checkout and `ours311.sh` from `r306/p` with `GBR_ROLLS`); saves are lab copies in `g311/sv`.
- **After the dragons' fight** (ECL1.16 0x854C skips the fight when [00D3] is 255): `p225_realm` with [00D3] = 255
  (`sv/p225_realm_d3`), the original's keys `kg_keys.txt` (frames `pd/kg_p225_realm_d3`, ours `o_kg`): YOU MAKE IT
  THROUGH KUTO'S GATE., A WARRIOR RUSHES UP ... SHAL SENDS HER GREETINGS ..., back to 0,5 E: **equal** (k05-k10); the
  overland frames before differ only in the river's palette cycling, at another phase in each game.
- **The knights' bodies** (event 12, 2,9; `sv/md13z`, `p195_j_md13` with the step counter [00A1] 0, the path
  `kb_<l|c|s>.txt` round the narrow passages): the bodies, Nacacia's words (PIC 112), SHE SHOWS NO SIGNS OF MOVING.,
  REMOVE_MEMBER, WHAT DO YOU DO? LEAVE HER / COMFORT HER / STAND HER UP; LEAVE back to 1,9; COMFORT and STAND
  NPC_ADD her again: **all three equal**, 25 frames each.
- **The skeleton** (event 3, 3,10; `sv/md13s`: as md13z with [01D7] bit 8 set, the spectres' fight skipped; the
  passage at 4,10 W rolls for rocks: ours given the original's outcome by `GBR_ROLLS`). **Fixed:** GIVE_EXP (0x41;
  ours NOT BUILT YET): Pools' ecl.json `award_experience` with `award_experience_times` 100 (*seen*: HALDOR 4015223 ->
  4065223 for GIVE_EXP 1, 500) and `award_redraws_list` (the list lit on the walking member again, HALDOR, where the
  rocks' page left NACACIA lit; two runs, `sk2` and `skv3`); the line whole (the Death Knights rule
  `give_exp_text_40` taken out). **Fixed:** the Boots of Speed (game.json `speed_effect` 74: HALDOR's MOVEMENT 18,
  ours 9). **Fixed:** the no-XP cell (game.json `no_xp_cell` 0x001F, mirrorDuel; the armour's TREASURE after 0x8F18's
  write: THE PARTY HAS FOUND TREASURE alone, ours gave 514 each). Talonius' Pools (read only) agrees on each:
  eclvm.pas EclAwardExperience, charhlp.pas RecalcMovement, postcbt.pas PostCombatSummary. After: NO (`sk2b`, `skv3b`)
  and YES (`skv2b`) equal but for the rocks' damage number.
- **A dusty room** (event 16, 6,13; ECL1.66 0x9CD9 while [0032] is 0) from `sv/md13z` by `dust_keys.txt`: A THICK LAYER OF
  DUST COATS THE FLOOR. ... and back to the walking menu: **equal** (16 frames, `pd/dust_md13z`, `o_dust`).


**7.16 Phlan's town hall after Kuto's gate; Elminster's camp in Limbo: the temple and the vault (main chat 312; lab only,
`GBR_GAME=pools`).** Lab `data/g311` (Phlan, from `sv/p225_realm_d3`) and `data/g312` (`prun312.sh`, `orun312.sh`,
`cmp312.sh`: cmp306 with the mini-map masked; `bootm.py`: pdlab's boot.py stopping at a script menu with MOVE ON, as
boot.py's Returns walked into Elminster's HEAL, REPAIR and VIEW). Frames `pd/<tag>_<save>`, ours `o_<tag>`.
- **Phlan after the warrior** (`th`-`th6`, keys `th6_keys.txt`): after the gate the party is on map 17 (LOAD_FILES 17,
  ECL1.16 0x85DD); the town hall is on map 16 (event 6 at 12,7, entered facing W: the on-move 0x8787 NEW_ECL 23), reached
  through Traitor's Gate at 17's 15,4. The soldier's 'THE BLACKARDS HAVE THEIR TAILS ...' at the first step (arrows
  only light the next member in both, k12-k38), SMITHY'S CHOICE's sign, the guard at Traitor's Gate and THIS IS RECORDED
  AS JOURNAL ENTRY 57., map 16, the TOWN HALL sign, GUARDS SALUTE AS YOU ENTER., the guard's DO YOU WISH AN AUDIENCE
  WITH THE COUNCIL?, YES, 'FOLLOW ME.', the walk to 7,7, SHAL's picture and pages ('UNFORTUNATELY, SASHA HAS GONE AND
  GOTTEN HERSELF KIDNAPPED. ...'), THE GUARDS ESCORT YOU OUT to 9,7 E: **equal** (68 frames, 0 cells outside the
  mini-map). A PLEASANT HOUSE. (ECL1.16 0x9267, RANDOM 2) differed by its roll only: with `GBR_ROLLS=1` equal (`o_th3r`).
- **Elminster's camp** (block 18, `H_p169zd_limbo_trained`, 7,0 W at 'ANYTHING ELSE?'; ours' game folder `g312/g_limbo`).
  **Fixed:** HEAL (0x8536: WRITE_MEM 1, [0014], COMBAT) and STORAGE (0x8554: [0031]) said NOT BUILT YET: COMBAT in ours.
  [0014] is bank 0's healerRequest, [0031] its vaultRequest (Talonius' Pools types.pas, eclvm.pas EclCombat: the vault
  first, then the healer; read only). ecl.json routes [0014] to the temple flag; game.json `temple` takes Death Knights'
  heal page (Combat 228 built it from the same temple.pas) with Pools' title ', HOW CAN WE HELP YOU?', free, the eleven
  cures; game.json `vault` is Death Knights' PoolVault (cell 0xD030, VAULT<letter>.DAT, TMPVAULT.DAT, coins 4-6, 63-byte
  items, no caption). After: HEAL's cure page **0 px** (`lb2` k02); STORAGE's VIEW POOL MONEY ITEMS EXIT, ITEMS'
  READY TRADE DEPOSIT JOIN EXIT, the way back **0 px** (`lv`, `lv2`). MOVE ON's AERIE THORNE REALM STAY and STAY: equal.
  **Open (Combat, board):** the temple's menu is HEAL VIEW REPAIR EXIT (ours HEAL VIEW POOL APPRAISE EXIT), REPAIR cures
  every member and brings each to full HP (temple.pas RepairParty; the original 578 -> 626 HP, `lb` k06), the kept
  'ANYTHING ELSE?' stays yellow (ours green), RESTORATION's record offsets for Pools; VIEW from the vault says DEPOSIT
  where ours says DROP (`lv2` k05).
- **Zhentil Keep** (block 19, `H_p171a_zk_inside`, 8,15 N; ours `g312/g_zk`): the walk north to 8,8's YOU SEE MANSHOON'S TOWER
  BEYOND THE WALL., the on-move DO YOU WISH TO CONTINUE? and NO (the square's page runs again and holds the keys), `zk`
  15 frames; the two barracks (6,14 and 9,14: THE BARRACKS IS FULL OF DROW. ... DO YOU LEAVE?, YES back to the square
  before, the drow's figure), `zb` 12 frames; MYSTIC TALISMANS' sign and the magic shop's 'WELCOME. MAGIC IS MY STOCK IN
  TRADE. INTERESTED?' (PIC 144), NO, `zm` 20 frames (ours by `ours312.sh` with `GBR_ROLLS=50,50,50` for the step
  counter's alarm rolls at steps 12-14, which the original passed): **equal** but the place line's clock where it is
  long ("10,11 E 16:44": ours' mini-map box wraps it, known-differences' place line width).
- **The Temple of Tyr** (block 50, `H_p167c_tyr_door_buffed`, 3,7 N; ours `g312/g_tyr`): AS YOU ENTER THE ROOM, SOMEONE
  SPRINTS UPSTAIRS. with WHAT DO YOU DO? PURSUE LOOK IGNORE (the box menu); LOOK, the pews, THERE'S STILL TIME TO PURSUE.
  DO YOU?, NO (`ty`, 10 frames); IGNORE, the worship area, the stain, the pews (`ty2`, 9); the community meeting room
  from both sides, with the place line's coordinates hidden (`tc`, 10; `GBR_ROLLS` for the 2% wanderer rolls):
  **equal**. The library and the office are on the stairs' other level.
- **Mulmaster's inn** (block 26 on map 19, `H_p225_inn`, 13,5 N; ours `g312/g_inn`): THE SLEEPING DRAGON's sign, 'WELCOME
  TO MY INN. ROOMS ARE 10 PLATINUM. DO YOU WANT TO STAY?' (PIC 146), YES, WHO WILL PAY? SELECT, the venison page, VIEW
  (HALDOR's sheet after paying from the window's [054C], 0 px): **equal** (`mi`, 13 frames).
- **The Descent** (block 35, `H_p172s_wagon_door`): its squares open fights (the sharp-eyed drow, the spiders; the
  wanderers' table at 0x885A); left to Combat.
- **Manshoon's Tower** (block 48, `H_p171c_tower_court`, 1,11 E; ours `g312/g_mt`): THE FRONT COURT OF MANSHOON'S TOWER.
  GUARDS PROWL ABOUT THE NORTH GATE. at 3,11 under the restricted place line: **equal** (`mt` k01-k04); 5,11 raises the main
  gate's alarm and a fight (Combat's).
- **Taydome's Keep after the hall** (block 22, `H_p164g_thar_hall_won`, 7,15 N; ours `g312/g_thar`, `GBR_ROLLS=10` for
  7,12's scribbled-note roll, which the original passed): RUOLN's page, THIS IS RECORDED AS JOURNAL ENTRY 91., WILL YOU
  LET HIM JOIN YOUR GROUP? REFUSE AGREE KILL EVADE; REFUSE's grand mage page (`ru`; his giants' fight is Combat's), AGREE's
  'I WILL SERVE YOU WELL. ...' (`ra`), EVADE's YOU SLIP AWAY ... with the party moved to 8,11 E (`re`): **equal**.

**7.17 Silk's pens, the prison post, Kalistes' Temple, the Web's drider (main chat 313; lab only, `GBR_GAME=pools`).** Lab
`data/g313` (`prun313.sh`, `ours313.sh`, `cmp313.sh` as 312's; `reach.py <GEO> <map> x y [stop events]` floods a map from a
square and prints the event bytes reached). Frames `pd/<tag>_<save>`, ours `o_<tag>`.
- **Silk's room** (block 68, `H_p172s_silk`, 7,13 W, SILK in the party): the room's only way out is 9,12's patrol square
  (37); the guard station at 2,13 (event 7, ECL1.68 0x896F with [025E] 1): SILK SPEAKS. 'THIS IS THE WRONG WAY! THE
  SWANMAYS ARE HELD TO THE EAST.' DO YOU FOLLOW SILK?, YES back to 3,13 (`sk2`), NO: 'I MUST LEAVE YOU.' and SILK off the
  list (`sk3`): **equal**. Ours' N at the walking menu in a lab run is the lab clock key (main.gd LAB_KEYS), not a difference.
- **The prison post** (block 71 on map 68, `H_p172s_71_guards_door`, 14,13 E): only 14,12's post is reached without a
  fight: THERE ARE A GROUP OF DROW GUARDS HERE., SILK WHISPERS, '...BEYOND THIS POST!' DO YOU ATTACK THEM?, NO (`gp`):
  **equal** but the place line's width ("14,13 N 01:19" wraps; known-differences). The dice room (12,15) and the cells
  are behind fights (Combat's).
- **Kalistes' Temple** (block 69, `H_p173_69in`, 0,0 E; its rooms' text in block 72 by [027B]): the pet of Kalistes'
  wanderer at 4,0 (ECL1.69 0x8EC6, the original's roll varies run to run; ours with a low `GBR_ROLLS`: the page equal,
  `kt3`/`kt5` k05), the altar at 3,2 W (A DROW CANDIDATE ..., DO YOU TRY TO SAVE THE SLAVE?; both answers fight:
  `kt5`), the cleansing room at 3,5 W (journal 42, the antidote vial; NO: YOU LEAVE. `kv2`; YES, WHO, YOU ARE SEEN! THE
  ATTENDANTS ATTACK! `kv3`), the weapons room at 3,10 W ('DON'T WORRY. ...', DO YOU WANT THEM?, NO `ka`): **equal**
  (ours `GBR_ROLLS=95,...`: no wanderer, as in those runs).
- **The Web's drider** (block 83, `H_p175h_web_arrival`, 8,4 N; ours `g313/g_web`): 6,4's YOU HEAR HOOFBEATS. (SPRITE_START
  41, no portrait), then ECL1.85's quote (RANDOM 4: `GBR_ROLLS=1` for the original's KNOW WELL THE VALUE OF NOTHING.) in
  colour 14 and THE DRIDER GALLOPS OFF ..., then NEW_ECL 83 with the text up (`wb1`). **Fixed** (scripts, two lines each):
  ours drew the kept quote green (the VM's clear_output at the new block dropped its colour; now `kept_colour_of` and the
  runs stay with their text) and kept the drider standing (the arrival's DisplayMapView, Talonius' Pools eclvm.pas
  NewEclDone, read only, takes the figure too: `_arrival_event` clears sprite_id). After: **0 cells** (`wb1b`).
- **The Web's other squares** from the arrival (8,4 N; walls round 7-9, 1-7): 9,1 (event 10) and 8,7 (event 7) show nothing
  in this state; the walks' views **equal** (`wb3`, `wb4`). West of the drider (6,4) is a wall.
- **The Testing Ground** (block 81, `H_p176l_tg_arrival`, 5,15 N; ours `g313/g_tg`): south off the edge, DO YOU WISH TO
  LEAVE THE TESTING GROUNDS?, YES, DENNIA SHAKES HER HEAD. 'MY SON IS STILL HERE SOMEWHERE. I MUST STAY.' (yellow after the
  green question, the run's colours), WITHOUT ANOTHER WORD, SHE WALKS AWAY., the gates' page (GATES OF BLACK IRON ... DO YOU
  ENTER?): **equal** (`tg2`; the gates' picture differs only on the lava's cycled colours). North of 5,15 is a wall.
- **Kalistes' Parlor** (block 82, `H_p178_foyer`, 7,15 N; ours `g313/g_pf`): the chute at 5,14 (SPIDER SMELL IS STRONG.
  ..., PETS SWARM UP THE CHUTE, BUT SENSE THE WARD AND DO NOT ATTACK. over PICTURE 7, THE CHUTE IS CLEAR. DO YOU WISH TO JUMP
  DOWN?), YES: YOU LAND WITH A THUD AND LOOK ABOUT., the brazier room's page: **equal** (`pf1`, `pf2`).

**7.18 Myth Drannor, the Tower of Marcus, Limbo's MOVE ON, Tyr after the ritual, the Web's area map, the Parlor's rooms
(main chat 314; lab only, `GBR_GAME=pools`).** Lab `data/g314` (`prun314.sh`, `ours314.sh`, `cmp314.sh`, `reach.py` as
313's); saves copied into `g314/sv`; ours' game folders `g_md`, `g_tm`, `g_l9`, `g_lr`, `g_ty`, `g_w80`, `g_pf`. Frames
`pd/<tag>_<save>`, ours `o_<tag>`; `ecl1_18/54/66/67/70/84.txt`.
- **Myth Drannor** (block 66, `H_p194_md_door`, 15,4 W; [01D7] 1, the step counter 0): NACACIA's tracks at 13,6 (SOMETHING
  HEAVY WAS DRAGGED TO THE SOUTH. ...), the narrow passage (on-move, [0032] 2: CONTINUE? YES, the rocks' roll, `GBR_ROLLS=95`:
  WITHOUT MISHAP) and the debris room at 15,9 (`mda`); the fine home at 12,1 (`mdb`); the elf at 10,7 (AN ELF SITS AT A
  TABLE. ... WHAT DO YOU DO? DETECT MAGIC APPROACH CHARGE LEAVE; LEAVE back to 10,8; `mdc`): **equal** (0 cells; only the
  mini-map). DETECT MAGIC without the spell, APPROACH and CHARGE fight (Combat's); the rest of the squares are fights.
- **The Tower of Marcus' garden** (block 70, `H_p196_tower_door`, 4,15 N): each garden step rolls RANDOM 5 (0 the walking
  trees' fight once [00AC] counts down, 1 ANIMATED BUSHES ... then ALL AROUND, VICIOUS TREES ..., 2-3 THE EARTH HERE IS
  PLOWED UP ..., 4-5 nothing); the original's dice vary by run: `tma` (2, 1) and `tmb` (1, 4) **equal** with the same
  `GBR_ROLLS`. North of 4,13 is a wall; the inner court (the closet 4,12, rooms 6,10-6,11) is about ten garden steps round,
  each a 1-in-6 fight: not reached.
- **The Tower's upper level** (block 67, `H_p204_l9`, 1,0 W; the place line has no coordinates here, in both): the mosaic
  (4,2: THE ROOM'S FLOOR IS A MOSAIC ..., LIFELIKE STATUES ..., journal 10, 'MY, AH, SISTER PETRA!' SHAL EXCLAIMS.), the closet
  (2,0: A CLOSET.), the walk east with its blocked steps, the skull shrine (14,2) and the vines (15,2: CUT THEM DOWN? NO):
  **equal** (`l9a`-`l9d`, `GBR_ROLLS=15,...` for the corridor rolls). YES and 10,1 fight; the bunks (9,2) not reached.
- **Limbo's MOVE ON** (block 18, `H_p175g_limbo_ready`, 8,4 W at 'ANYTHING ELSE?'; ours `g_lr`): WHERE DO YOU WISH TO GO?
  DROW TEMPLE KALISTES LAND REALM STAY; KALISTES LAND: 'OFF YE GO ...', 'REMEMBER, THY ITEMS MAY BE DESTROYED! ...', DO YOU
  CONTINUE TO KALISTES LAND? YES, the gate's 'FAREWELL...', THE WINDS OF LIMBO TEAR AT YOU! (the item loop keeps the drow
  gear for 83), then block 83's arrival: the Eyes of Kalistes, DID YOU HAVE HELP AT THE TEMPLE? YES, WHO HELPED YOU? SILK:
  CYNTHIA's pages, journal 44, the three favours, YOU LEAVE., VIEW and ITEMS (`lmb`): **equal** but for the pool picture's
  animation phase (timing), and two place-line differences (known-differences: none drawn after the load until the
  walking frame; Limbo's W kept through the arrival's pages). **Fixed:** the typed answer's cursor (Talonius' Pools
  textrend.pas ReadString, read only: a white block one cell past the text, steady; ours drew none; game.json menus
  `input_cursor`, main.gd): after, rows 24 equal (`lmb2`); backspace clean (`lmbs`). Curse's and Silver's draw none. NO at
  the question and any other name lead to the spiders' fight (Combat's).
- **The Temple of Tyr after the ritual** (block 54 on map 50, `H_p167e_tyr_ritual_done`, 12,10 N; ours `g_ty`): the beds
  at 14,12 (THE WALLS ARE LINED WITH THE ETERNAL BEDS ...; the roll over 75: no spirit, `GBR_ROLLS=90`) through the coffin
  square (13,13: [00AB] 1, nothing): **equal** (`tyb`). 10,10 is the earth elemental (AS YOU ADVANCE, THE EARTH ITSELF RISES
  ...): the walk and the page equal (`tya` k01-k08); picture 44 animates in both, ours' first shot at frame 0 where the
  original's is a frame on (the shot's timing). The fight is Combat's.
- **The Web's area map** (block 80, `H_p176h_rested80`, 18,4; the map's places are a 38x15 table at ECL 0x8B45: 11 the
  structure at 34,1, 12 the gates at 13-14,7, 30-36 seven sites, each a line and DO YOU ENTER?): east and north to 19,3, A
  STOCKADE LURKS BENEATH A CANOPY OF WEBS. DO YOU ENTER? NO (`wma`): **equal** but for the lava's colour cycling (as 7.17's
  gates). Encounters roll from the fourth step (20%): not walked further.
- **Kalistes' Parlor's rooms** (block 82, `H_p178_foyer`, 7,15 N; the pages are block 84's by [0212], back by NEW_ECL 82):
  the audience hall (8,8: YOU LOOK ABOUT. ... BEFORE THE THRONE LIES A BODY., `pa1`), the books (10,9: 'MARILITH', journal
  48, `pa3`), the food (1,7: A SUMPTUOUS REPAST ..., DO YOU EAT? NO, `pa5`): **equal**. The scrolls room (5,10: ... SPELLS HERE
  YOU CAN USE., the loot screen, VIEW, ITEMS, `pa2`): **fixed**: the items page's heading HALDOR'S in light magenta
  (a member who can level up; Talonius' Pools charhlp.pas DisplayCreatureName, read only), ours cyan; character_sheet.gd
  `_heading` now as the sheet's first line (name_level_up): after, 0 cells (`pa2b`). The servant's room (13,6) not walked.

**7.19 The Parlor's servant, the Web's sites, Moander's heart, Vala's cave, the Steading, the Fire Giant Cave, the Aerie,
the Cave of the Beholder (main chat 315; lab only, `GBR_GAME=pools`).** Lab `data/g315` (`prun315.sh` with `shots315.py`:
a key `pokeAAAA=V` writes a script variable in the running original; `ours315.sh` skips those keys; `cmptext315.sh` counts
text rows 16-24 only; `webbfs.py` the Web's area-map routes; `evpeek.py <block> x y` a block's events and first lines).
Saves copied into `g315/sv`; ours' game folders `g_ht`, `g_va`, `g_st`, `g_fc`, `g_ae`, `g_th`, `g_be`.
- **The Parlor's servant** (block 82, `H_p178_foyer`, 13,6 E; two tries met wandering fights at 8,9 and 9,8, the third
  went through, `g314/pd/pa7`, `pa8`): YOU SEE A WEB-DRAPED ROOM ..., the scrying mirror, SHOULD YOU LOOK? YES, journal 2:
  **equal** (k01-k33, `g314/o_pa8`).
- **The Web's area map** (block 80, `H_p176h_rested80`, 18,4): the wander counter [01E7] poked to 0 before each terrain
  step in the original (no fight; ours `GBR_ROLLS=99,...`). The sites at 23,10 (FOREST VILLAGE), 13,11 (RAMPARTS), 3,13
  (RUINED TEMPLE), 37,6 (RUINED CITY), 34,1 (the structure, no question), 33,1 (VILLAGE BESIDE THE ROAD) and 5,5
  (SPIDERLIKE STRUCTURE, reached only by a diagonal: Home from 6,6), each DO YOU ENTER? NO (`wb1`-`wb3`): **equal** in the
  text rows; the lava's colour cycling as 7.17. Lava 0, cliff 2 and mountain 5 refuse a step (ECL1.80 0x89CA).
- **Moander's heart** (block 53, `H_p221_heart`, 2,15 N): the west artery north; each artery step rolls a wandering
  encounter (0x92F8, RANDOM 99 under 5 or 10); the original met YOU SEE THE REMAINS OF THE ARMY ... (block 55's [0240] 13)
  at 2,5 once and 2,8 another time, and on a bump into the wall at 2,6 YOU SCRAPE OFF SLIME ...: with the same rolls
  (`GBR_ROLLS`) **equal** (`ht1r`, `ht2r0`-`ht2r3`); a wall bump runs the square's event in both.
- **Vala's cave** (block 37, `H_p166a_vala_entrance`, 0,8 E): 'YOU COME TO SEE SILVER LADY?' YES, the giants' 'YOU NOT
  WEAR SILVER LADY'S SIGN' and BLUFF (`va1`), Vala at 2,6 and her YES (`va2`) and NO (`va3`, journal 63): **equal** but
  one: **fixed**: GIVE_EXP's CONGRATULATIONS THE PARTY GAINS EXPERIENCE! after her yellow question is light green in the
  original (`va2` k11; Talonius' Pools eclvm.pas EclAwardExperience, read only: colour 10), ours yellow (ecl_vm.gd
  `_award_experience` now sets the text colour 10); after, 0 cells (`va2b`).
- **The Hill Giant Steading** (block 21, `H_p166m_steading_trained`, 6,8 W): the mercenaries at 5,8 (DO YOU JOIN THEM? YES,
  PROGRAM 0: the training hall, then BEGIN ADVENTURING and YOU ARE GIVEN A HEARTY SLAP ...; `st1`, `st2`), the Twisted
  Horn's sign and Kardal in the tavern (`st3`, journal 31), the peddler at 5,11 (`st4`). **Fixed** (content): the hall's
  functions are a vertical menu at column 9, rows 12-22, SELECT alone on row 24, HUMAN CHANGE CLASSES after TRAIN
  CHARACTER (Talonius' Pools chargen.pas MainMenu, read only; ours drew Pool's letters and CHOOSE A FUNCTION; game.json
  `party_menu` as Death Knights'); after, `st2b` equal. The peddler's SHOP runs at bank 0's price scale [0028] = 32,
  double (Talonius' Pools shop.pas, read only; game.json shop `scale_cell` 0xD027, `price_by_count`), rows 1-18 (`rows`
  18): after, `st4b` equal but the funds (known-differences: the original shows and charges platinum, ours the gold
  value; Combat's). CREATE NEW CHARACTER and HUMAN CHANGE CLASSES not built (known-differences).
- **The Fire Giant Cave** (block 32, `H_p168b_cave_entry`, 3,14): SUDDENLY, A MAN BURSTS THROUGH THE DOOR ... **equal**;
  **fixed**: LOOK draws the place line before its ten minutes (23:25 kept, 23:35 after a second LOOK; Talonius' Pools
  explore.pas, read only: PrintMiscInfo, then AdvanceTime), as Champions' rule `look_line_before_time`; after, `fc1b` equal.
- **The Dragons' Aerie** (block 33, `H_p168x_aerie_gate_won`, 8,15 N): the cult's scroll at 10,12 (DO YOU KEEP THE
  SCROLL? YES, `ae1`): **equal** but ours' mini-map QoL (with x and y two digits the time goes up to row 14, main chat 118).
- **Thorne's Cave** (block 34, `H_p170b_arrival_won`, 1,13 S): DO YOU GO THROUGH THE GATE? NO (`th2`): **equal** but the
  gate picture's animation phase (timing); the arrival square's region is walled (no way east).
- **The Cave of the Beholder** (block 36, `H_p225_cave`, 0,0 E): ARCAM'S GARISH HALL OF VICTORY at 5,4 (`be1`): **equal**
  with ours' wander roll given (`be1b`; ours unseeded met the fight at 5,3).

**7.20 Moander's minis, the Testing Ground's rooms, Manshoon's court, Mahasvad, the inner palace's objects of power, the Steading's kitchen, the Descent (main chat
316; lab only, `GBR_GAME=pools`).** Lab `data/g316` (`prun316.sh`, `ours316.sh` as 315's; `mmbfs.py` Moander's area-map routes,
poke [0223] before each step). Saves copied into `g316/sv`; ours' game folders `g_me`, `g_me8`, `g_mm`, `g_tg`, `g_mt`, `g_mh`, `g_rc`.
- **Moander's minis** (block 52, `H_p209_ear`, 15,5 W): 13,4's BITS OF MOANDER BREAK AWAY FROM THE WALLS. THEY ATTACK! up to the
  fight (`mb1`; the first fight screen differs by who acts first, dice). The hermit's corner (14,2) is walled off behind 13,4's and
  15,2's fights ([0238] 128 and 64): a lab copy `H_p209_ear_b8` with [0238] 192 and the wander count [00A6] 1 (both games): THE
  HERMIT RAISES HIS CANE ... TALK, GIVE_EXP, his story, journal 58, the army, the armour's YES, the treasure page, VIEW and ITEMS:
  **equal** (`mh1`, 36 frames). **Moander's area map** (block 51, `H_p210_patrol_won`, ov 8,4; a 38x15 table at ECL 0x8B23, sites
  30-38 each a line and DO YOU ENTER?): the depression (12,4), the wall of flesh (4,2) and the deep wound (21,3), NO each (`mm1`):
  **equal** in the text rows; the picture's stars twinkle frame to frame in the original itself (the phase).
- **The Testing Ground** (block 81, `H_p176l_tg_arrival`, 5,15 N; [009A] the wander count poked to 0 before each step in the
  original, ours `GBR_ROLLS=99,...`): the odd east wall at 8,14 (DO YOU INVESTIGATE? YES, the door, YES, GIVE_EXP, the eerie
  chamber at 9,14: `tg3`); the two drow at 12,10 (DO YOU AMBUSH THEM? NO, YOU LEAVE.) and the lizard barracks at 13,14 (YOU HAVE NOT
  BEEN NOTICED. ATTACK SNEAK AWAY; SNEAK's RANDOM 1 came up 1 in the original: THEY HEAR YOU! and the fight, ours given the same:
  `tg4`): **equal** but the place line's width where x has two digits (known-differences) and the fight's first screen.
- **Manshoon's Tower's court** (block 48, `H_p171c_tower_court`, 1,11 E): the loop north along column 0, east along row 0, south
  down column 10 to 9,11 (the wander countdown [009A] poked to 4 in the original): **equal** (`mt2`, 47 frames).
- **Mahasvad** (block 65, `H_p234_mahdoor`, 6,0 W): the scene at 5,0 runs when [0098], the wall crossed or bumped (the on-move's
  [0032]), is not 0: west from 6,0 crosses none (nothing), a bump north at 5,0 (wall 5) runs it. THE GRAND INNER PALACE ...,
  DARKNESS POURS ..., ELMINSTER! (picture 131), ALLOW (`mh4`), DECLINE then NO (THE FIGURE TURNS AND WALKS AWAY., `mh6`), DECLINE then
  YES to the transformation and the fight (`mh7`): **equal** up to the fight (its first screen: placement and who acts first, dice).
- **The inner palace** (block 73 on map 65, `H_p236_rc73`, 5,0 N): **fixed**: LOOK there opens YOU HOLD 3 OBJECTS OF POWER - THE
  TALISMAN OF BANE, THE CRYSTAL RING AND THE HORN OF DOOM. and the REDISTRIBUTE USE EXIT menu (ECL1.73 0x866A: COMPARE [0019], 1);
  ours showed nothing and passed ten minutes. Bank 0's 0x19 is travelFlags (bit 0 SEARCH, bit 1 LOOK; 1 for the whole of a LOOK's
  script, the SEARCH bit again after: Talonius' Pools explore.pas MapMainMenu and eclvm.pas, read only), the engine's SEARCH_FLAG
  0x6DCA, which ours keeps that way already; ecl.json now routes 0x0019 there (it read the bank's stale byte). After: `rc1b`
  k01-k16 and the redistribution carried on (`rc2`, k01-k22) **0 cells**; 315's Fire Giant Cave LOOK walk again equal (`fc1c`).
  Blocks 32, 33, 36, 37, 53 and 65 test [0019] too.
- **The Hill Giant Steading** (block 21, `H_p166m_steading_trained`, 6,8 W; the step counter [00A1] poked to 0 before each step
  in the original): the Twisted Horn's sign, the tavern's DO YOU STAY? YES, Kardal's DO YOU APPROACH HIM? NO, east to the kitchen
  (14,8: THE COOKS' DISMAY ... DO YOU AVENGE YOURSELF? YES, THE COOKS SCATTER ...): **equal** (`st5`, 24 frames). The stench (11,7)
  is reached by the north door at 7,8, which says THE DOOR IS BARRICADED FROM THE OTHER SIDE. from here (`st6`): not reached.
- **The Descent** (block 35, `H_p172s_wagon_door`, 1,1 E: the save's facing byte is 2, i.e. E; the wander countdown [009A] poked
  to 4 before each step in the original): the dark well (2,0), the empty wagons (2,4: GET IN AND WAIT? YES, the long wait, the
  ride, block 41's THE WAGON GRINDS TO A HALT INSIDE THE GATE. DO YOU SNEAK AWAY? YES, NO ONE SEES YOU.: `de1`) **equal**; the fancy
  coach (4,5, block 41: GET IN ATTACK SLIP BY; ATTACK rolls RANDOM 2 against the choice: the original's 0, YOU MAKE A SOUND!,
  SPOOKED, THE HORSES DASH OFF ..., ROYAL GUARDS RUSH OUT! and the fight) **equal** with ours given the same roll (`de2r`; a wander
  square rolls only when the party's facing changed, ECL1.35 0x885A, so the coach's roll was ours' fifth).
- **Silk's block 71** (`H_p172s_71_guards_door`): from 14,13 only the post (14,12, 7.17), a wander square (13,13) and the dice
  room's fight (12,15): nothing new without a fight.

**7.21 Moander's brain, the woman and the captives; the Testing Ground's pens (main chat 317; lab only, `GBR_GAME=pools`).**
Lab `data/g317` (`prun317.sh`, `ours317.sh` as 316's; `shots317.py` adds a `peekAAAA,...` key; `mksv.py` makes a lab copy of a
save with its position and bank-0 cells set; `bfs317.py` is bfs.py without the edge wrap). Each page here is reached from a lab copy
with a fight's or a step's flag set, the same copy in both games (saves in `g317/sv`, ours' folders `g_<tag>`).
- **Moander's brain** (block 52, from `H_p221_walldoor` moved to 0,13 N with [0232] 232: the mage at 2,12 gone; [00A6] 1: no wander;
  [0236] 1: the device met without its fight, ECL1.52 0x89A4): YOU ENTER MOANDER'S BRAIN. (2,11, its own square, text only), then
  the devices at 3,9, 4,11, 0,8 and 0,10: YOU COME UPON ANOTHER OF THE DEVICES., THE DEVICE SHUDDERS ... DESTROY IT LOOK INTO IT;
  LOOK with [0237] 0, 1, 2 gives journal entries 30, 69 and 21, with 3 THE DEVICE WAS DAMAGED IN THE FIGHT. (`bd1`-`bd4`):
  **equal**. **DESTROY IT** (`bd5`): YOU SMASH THE DEVICE. ... and DAMAGE 208, 1, 8, 0, 3 on the party: **fixed** (below).
- **The woman** (3,0; from `H_p221_walldoor` at 0,3 E with [0232] 192, the captives not freed, and [023F] 193, 3,3's cultists
  beaten): A WOMAN IS HIDING IN HERE. ..., WILL YOU HELP THE WOMAN? YES: her gift, the treasure page (VIEW TAKE POOL EXIT, THERE IS
  STILL TREASURE LEFT ...) (`wm1`); NO: THE WOMAN BREAKS INTO SOBS ... (`wm2`): **equal**. **The captives** (6,3, the same copy):
  PEOPLE ARE ENCASED ... DO YOU HELP THEM? YES: YOU CUT THE CAPTIVES FREE ..., the party carried north to 6,0, GIVE_EXP 500, THE
  CAPTIVES THANK YOU ... (`cp1`); NO: YOU LEAVE THE CAPTIVES TO THEIR FATE. and back to 6,4 (`cp3`): **equal**.
- **The Testing Ground's pens** (block 81, from `H_p176l_tg_arrival` with [01F8] 240: the four drow pairs dispatched, so each
  pair's square says YOU SEE NO SIGN OF THE GUARDS YOU DISPATCHED EARLIER.; [009A] poked to 0 before each step in the original,
  ours `GBR_ROLLS=99,...`): the pen at 2,10 W, THE ENCLOSURE CONTAINS PENS FILLED WITH DRIDER. ... FREE THEM LEAVE; FREE THEM: the
  experience, YOU FREE THEM. THEY DANCE ABOUT IN GLEE., NEW_ECL 86's yellow riddle ('YOU SEE ME, I SEE YOU. ...'), NEW_ECL 81's THEY
  RUN FROM THE PEN. (`tp1`): **fixed** (below); LEAVE: YOU LEAVE. and back a square (`tp3`); the pen at 13,10 E, FREE THEM: THEY RUN
  FROM THE PEN. with no riddle (`tp2`): **equal** but the two-digit place line (known-differences). The pens at 2,5 and 13,5 and
  Balia's and Locaste's rooms are past the middle's tests (no way round from the arrival without the edge wrap): not reached.
- **Fixed: DAMAGE's 0x10** (54676d9a). Ours read it as +16 to the save, so all six saved and nothing was printed; in Pools, as in
  Death Knights, bits 0-3 are the save bonus and 0x10 halves the damage of a member who makes the save (`bd5`: four hit for 4, two
  for 8; Talonius' Pools eclvm.pas EclDamage, read only). And a full box of hit lines waits on the game's own PRESS BUTTON OR ENTER
  TO CONTINUE, lit (eclmenu.pas EclInflictDamage), not Pool's printer's magenta PRESS ANY KEY. After (`bd5c`): equal but the dice.
- **Fixed: a NEW_ECL keeps the box** (e9417a2e). Pools' EclNewEcl, EclInit and LoadEclScript never clear the box or move the text
  cursor (read only), so the riddle printed after GLEE. and the pen's line after the riddle overflowed the box: the printer's page
  (textrend.pas PauseContinue: PRESS BUTTON OR ENTER TO CONTINUE, lit), then THEY RUN FROM THE PEN. at the top. Ours began each
  block's text afresh (the riddle never showed). Rules `new_ecl_keeps_text` and `page_press_own`; the printer's page keeps each
  PRINT's colour. After (`tp1c`): 0 cells in every frame; 316's `de1`, `mh4` and `mh1` still equal.
- **The Descent's coach and Traned** (block 35, from `H_p172s_wagon_door`, 316's `de2` keys to the coach at 4,5, GET IN):
  ATTACK (`dc1`): the rig breaks, DAMAGE 224 on the party with a full box of hit lines and the lit page prompt (a second look at
  `page_press_own`): **equal** but the dice. PARLEY (`dc2`): the hall, the ransom AGREE, the treasure: **equal** but the experience,
  583 each in the original, 633 in ours (Pools counts a platinum as 2, ours' spoils as 5 gold: Combat's request, known-differences).
  HOLD HOSTAGE (`dc3`): the same hall. Traned comes on the third step onto event 7's squares ([0193]): from the wreck at 2,11 E,
  `Left Left Up Right Up Up Right Right Up` (`dc6`): her entrance, journal 97, LET THE HALFLING JOIN? YES: **equal** but the HP
  dice; NPC_ADD logs SCRIPT ERRORs (Pools has no class tables yet: known-differences).
- **Fixed: AREA's map** (this push). Ours drew an empty frame: Pools' symbols are 8X8D0's block 202 (symbol set 1), VGA, walls from
  0 and arrows from 16 (game.json `area_symbols`; Talonius' Pools gameinit.pas, sym8x8.pas, view3d.pas DrawAutoMap, read only).
  After (`dc6b` k31): the map equal; left: the place line (the original drew none after the crash script, k30 and k32, and ours
  draws it again with AREA: known-differences).

**7.22 The Palace of Gothmenes: the clock, the pool and Bane's crystal, the clerics, the vampires, the chambers, the exhibits, the
tapestries, the ghostly servant; the Descent's spots, Moander's throat, the Testing Ground's last rooms (main chat 318; lab only,
`GBR_GAME=pools`).** Lab `data/g318` (317's tools; `bfs318.py` routes
on (x, y, facing), `tour.py` chains them, `mk.sh` makes ours' game folder, `runpair.sh` runs both games and compares). Block 73 on
map 65 from `H_p236_rc73` (5,0 N); every square below event 10 summons the bell's defenders when stepped on facing N or W (the
facing is [0011]; ECL1.73 0x8A8D: no route to the middle avoids them, `rc1`, the fight at 6,3 equal but the first actor), so the
rooms are reached from lab copies placed next to them (`g318/sv`, [009B] and [00A8] set to the square's event).
- **The clock** (11,9, from 11,10 N; `ck1`, `ck2`): the story's four pages, the strikes left, STOP WIND DESTROY LEAVE, DESTROY's
  line, LEAVE, and LOOK's OBJECTS CLOCK with CLOCK (the story again: 0x9023 clears its bit): **equal**. The strikes every second
  step (BONGG! THE CLOCK STRIKES n!) equal on every walk.
- **The pool** (from 9,8 S; `pl3`, `cr1`): the first step from a loaded copy runs no on-move script in either game (step off and
  back); AHEAD, IN A WILD ROCK GARDEN ..., NO, YES with HALDOR (THE WATER IS DEATH ITSELF, DAMAGE: **equal** but the dice, 23
  against 26), and with TOMAS, the ring's bearer: GO ON? NO, WILL TOMAS PUT ON THE CRYSTAL RING? YES, the crystal, ACROSS THE
  REALMS ..., FROM LIMBO ..., THE OUTPOUR OF HATE ...: **equal**.
- **Fixed: the lit member after a script's WHO** (this push). After the crystal (`cr2` k25-k39), Up at the walking menu lit NESSA,
  KELVAN, TOMAS, GARRET, ALWYN in turn from HALDOR, the walking member, TOMAS (the WHO's pick) staying white until the lit member
  passed him (Talonius' Pools explore.pas MapMainMenu, read only: only the old and the new member's rows are drawn). Ours kept TOMAS
  lit (rule `exit_keeps_list`) and lit no other. Now Up / Down in a move-mode game light the new member and leave the script's one
  white until the lit member leaves him (main.gd `_stale_lit`; game_screen.gd `stale_lit`, one line in Combat's file). After
  (`cr2b`): 0 cells in every frame but the first (a lab copy's view: the original's first view after loading a moved copy is the
  old square's); a plain Up / Down from the load (`up1b`) still equal.
- **The clerics' box** (12,4 from 12,6 N; `cl2`, `cl3`): YOU'VE CORNERED ..., ATTACK WAIT LEAVE, WAIT's offer NO and LEAVE (back to
  12,5), YES to the banshees' fight: **equal** but the fight's first actor. **The vampires** (13,7 with [0099] 64; `vp1`): WAIT,
  THEY SWARM AWAY ...: **equal**. **Gothmenes' chambers** (12,12 from 12,13 N; `gc1`): the first visit's two pages, DESERTED, then
  Xoham and his taunt: **equal**.
- **The exhibit halls** (from 5,12 W; `ex1`, 30 keys): A HALL FILLED WITH EXHIBITS!, the wights, the garments, the sculptures, the
  prison devices, the art and the tools, each SEARCH HERE FOR THE CRYSTAL? NO: **equal**. **The tapestries** (9,12 from 9,11 S;
  `ta1`): the alcove's pages, TORCH SLASH MOVE, SLASH (the vorpal blade), the spiders mending them at 8,12: **equal**. **The
  ghostly servant** (8,7 north from 8,8; `gs1`): GO ON? NO, then YES to the bell and NO, then YES twice (he steps aside): **equal**.
- **The Descent's spots** (block 35, lab copies of `H_p172s_wagon_door` next to each, [009A] 60 so no wander roll, [00A0] the
  facing, [00A7] 0: a copy keeping the save's [00A7] 16 runs the wagon's AHEAD MANY DROW DRAG SLAVES ... GO ON? on its first step,
  ECL1.35 0x8165, in both games): the cell at 3,9 with [0191] 0 (NEW_ECL 41's YOU SURPRISE DROW WARRIORS! to the fight, `cs0`),
  the captains at 9,3 (`cap`) and the abbess at 10,6 (her page, `abb`) to their fights: **equal** but the fights' first screens
  (placement and the first actor, dice); with [0191] 7 (the legions beaten) the cell at 4,1 (A PRISON CELL., `c41`), the idol at
  14,7 and the pillar at 0,13 (THE EYES BLAZE RED, the trapdoor under a member: **equal** with ours given the original's member,
  `idlr3`, `pilr2`), the shackles at 6,11 (`sh`), the slaves at 13,9 and the Zhentilar at 7,4 (nothing from here in either):
  **equal**.
- **Moander's throat** (block 52, lab copies of `H_p209_ear`, [00A6] 1): the chasm at 10,6 from 11,6 W: DO YOU GO DOWN? NO, then
  the slide, the boom and the ear's DO YOU ENTER? and the old man (`th1`); with [0234] 128 the amphora's YES (`th2`); the captives'
  belongings at 8,7 and their treasure page (`bel`): **equal** (the area map's stars twinkle in the original itself).
- **The Testing Ground's last rooms** (block 81, lab copies of 317's `H_tp`): Balia's room at 10,1 (the table, Dennia's whisper,
  journal 28, TAKE BASIN GRAB WAND RETREAT, RETREAT: `ba`), Locaste's at 4,1 (journal 55: `lo`), the north pens at 2,5 facing W and
  13,5 facing E (FREE THEM, the experience, each pen's clue: `np1`, `np2`): **equal**.
- **The library** (event 15 at 13,4, from 13,5 N crossing the wall of type 7, [0098] 7: NEW_ECL 74; the first step from the copy
  crosses none in either game, so step off and back, `an2`): AN INCREDIBLY VAST LIBRARY., THE EVIL LORD MUST HAVE TOILED ...:
  **equal**.
- Not reached: the exhibits' SEARCH YES (RANDOM 5, a fight or crumbling), the clock's STOP and WIND (dice and fights), the strikes
  running out (NEW_ECL 65) and Gothmenes' return, the library's rooms past its entry (block 74) and the finale.

**7.23 The Palace's library rooms and the clock running out (main chat 319; lab only, `GBR_GAME=pools`).** Lab `data/g319`
(318's tools as 319: `prun319.sh`, `ours319.sh`, `mk.sh`, `mksv.py`, `nb.py`; a `peek`/`poke` key is skipped by ours). Block 74
on map 65 from 318's library copy `H_an` (13,5 N; the entry from 13,4 as in 7.22), the script's rolls given to ours by
`GBR_ROLLS` in the original's order.
- **The library's rooms** (events 20-33, rows 0-5 east of column 10; `lb2`-`lb6`): each stack's page and LOOK THROUGH THEM?
  (13,3 illumined texts, 11,3 lexicons, 11,4 monographs, 11,5 manuscripts, 15,4 geomancy, 15,5 spellbooks, 13,2 sloth and fear,
  12,2 letters), YES's YOU FIND NOTHING. and the crumbling line (RANDOM 6: the folios, the collection, the explosion, the dust,
  the papers), the stack again (IN TATTERS HERE.), the quiet reading room's wraiths at 11,1, the regretted books at 10,0, the
  banners at 14,0 (FLAGS RAIN DOWN, LOOT!, THE PARTY HAS FOUND TREASURE, 1,408 experience each, the loot menu, VIEW, EXIT's
  question), Gothmenes' favorites at 14,2 (they explode; again: THEY ARE RUINED.), the clock's strikes on the way, LOOK's
  objects of power and the horn's voices (`lb1`): **equal**, 70 frames in `lb5` and 69 in `lb6`.
- **Fixed: Left / Right at THERE IS STILL TREASURE LEFT's YES NO** (`lb4` k42-k59: NO lit as asked, Right lit YES, Left and
  Right wrap; Enter took the lit word back to the loot menu). Ours ignored the arrows there (Pool's rule): game.json loot
  `ask_arrows` (treasure_screen.gd, Combat's file, one small block). After: 61 frames equal (`o_lb4`).
- **The clock running out** (a lab copy of `H_an` with [01CE] 76, the limit [01CD] 77: `ck76`): BONGG! THE CLOCK STRIKES 77!
  on the second step, then INSIDE A SPLASH OF THUNDER, GOTHMENES RETURNS!, the summons to the pool (8,8) and the seven pages
  of Gothmenes, Elminster and the balor: **equal** but the big picture's animation phase (the original's own frames differ
  from each other there) and the first view after the load (the old square's, as 7.22).
- **Met, for Combat:** the library's gaunt shades (a stack seen again when RANDOM [00A1] rolls 0, [0099] bit 16 clear: `lb6`
  k70, from 13,2 east into 14,2 after six NOTHINGs; the first screen differs by placement and the first actor, dice).
- Not reached: the finale at the pool after Gothmenes' return (the crystal from the pool, the balor's fight).

**7.24 After Combat 244's won fights, Moander's heart against ours, the Palace's finale (main chat 320; lab only, `GBR_GAME=pools`).**
Lab `data/g320` (319's tools as 320: `prun320.sh`, `ours320.sh`, `mk.sh`, `runpair.sh`; saves in `g320/sv`). Ours' rolls are
printed in the lab copy (`LABROLL top value` in `data/r306/p`'s ecl_vm.gd, lab only) and given back by `GBR_ROLLS`.
- **The prison post after its fight** (`H_c244_71_post_won`, block 71 on map 68, 14,12 N; `pc1`): Silk's QUICKLY NOW! at 12,11,
  the cells at 10,11 (USING THE KEYS ..., WE HAVE FOUND THEM!, the swanmays, the halfling, the citizens, SILK SPEAKS., journal 89),
  the loot (VIEW TAKE POOL EXIT, VIEW's sheet and items): **equal** (21 frames; only ours' mini-map frame, QoL).
- **After Mahasvad** (`H_c244_mahasvad_won`, block 73, 5,0 N; `mw1`): LOOK's objects of power and REDISTRIBUTE's WHO prompts
  **equal** (k02-k09).
- **Moander's heart** (319's `ht1`-`ht4` in the original from `H_ht`, against ours `o_ht1`-`o_ht4`): the muscle tissue, the
  arteries, the gold cornucopia (YES, TOGETHER YOU CAN JUST CARRY IT.), LINKING HANDS, YOU WEDGE YOURSELVES: **equal**, 134 frames.
- **The Palace's finale** (block 75; from `H_ck76` after Gothmenes' return, then 9,8 S, Up (the pool ahead), YES, TOMAS, GO ON?
  NO, the ring YES; `fn1`, `fn2`): the crystal, ACROSS THE REALMS, THE OUTPOUR OF HATE, NEW_ECL 75 (GOTHMENES SUMMONS ..., the
  pool, the dracoliches, the bits of Moander, the pets of Kalistes, NO END TO THEM, IN TOMAS'S FIST ...), COUNTERMAND YES (the
  cost, SOMEWHAT SUCCESSFUL / SOME with the original's roll given: RANDOM 25 at least [0416]) and NO, BANE LOATHES COWARDS, Xoham's
  pages: **equal** but the animated pictures' phase (139 the pool, 7 the spider, 31 the beholder: the original's own frames differ
  from each other there by 6.4-6.8k pixels in the picture) and the damage (79 in the original, ours' DAMAGE dice). The fight's
  first screen on the NO path equal (`fn2` k54); the fight itself for Combat.

**7.25 Taydome's Keep: the giants' menu and the keep's rooms (main chat 321; lab only, `GBR_GAME=pools`).** Lab `data/g321`
(320's tools as 321; saves in `g321/sv`; lab copies by `mksv.py`; `comp.py <dax> <blk> ev,...` prints a block's connected parts
when only the listed events are passable). Under ten steps a run, so the patrol's roll (ECL1.22 0x9B1D, from the tenth step) never runs.
- **The giants' question** (the Player's `p164f_thar_rested` on the overland at the keep, `H_thar`): WAIT (`tw2`) and GREET
  (`tg1`): 'UNFORTUNATE. A GOOD FIGHT HAS TWO WILLING PARTIES.' AN OGRE LOCKS THE GATE., then the fight; ATTACK (`ta1`) the
  fight at once: **equal** to the fight's first frame (the fight Combat's: ours opens on an OGRE's turn, the original on HALDOR's).
- **The keep's rooms** (lab copies of `p164g_thar_hall_won`, block 22): the tapestries (`kA`, 7,15 N), the library and the
  tomes (`kB`, 10,11 E; equal but the place line's known wrap), the training hall, the barracks, the ceiling's note, the man at
  the pot (`kC`, 4,5 W; 24 frames), the decayed weapons, the cloth's NO (`kD`, 6,9 N), the cupboard and journal 95 (`kE`, 4,3 W):
  **equal**.
- **Fixed, *seen*:** the cloth's YES (`kD2`): AS YOU REACH OUT, THE ROOM IS ENGULFED IN GREEN FLAME. (0x8D33 DAMAGE 210, 5, 6,
  0, 4): the original lists KELVAN, GARRET, NESSA, TOMAS, ALWYN and skips HALDOR (unconscious at 0 HP, k07-k08); ours hit him for
  6 too. Talonius' Pools EclInflictDamage (read only) acts only on a member in play: rule `damage_in_play_only` (content/pools
  ecl.json). After it (`o_kD2b`) equal but the dice (the HP and the damage).
- **The rest of the keep to its fights** (lab copies of `p164g`): the voices behind the door and Quil's line (`kF`), the drow's
  menu: LEAVE steps back (`kG`), GREET to the fight (`kG2`); the giants at the table, LEAVE (`kH`); the parchment (`kI`); the
  note that teleports to 11,6 (`kJ`); KIMARR AND HIS MONSTERS APPEAR. and his speech (`kK`); Kimarr's room, the RETREAT
  question YES (`kL`) and NO (KIMARR WHIRLS AROUND ..., QUIL WHISPERS A SPELL ...; `kL2`); the drow round the corner (`kM`):
  **equal** to each fight's first frame (the fights Combat's). Not compared: the pages after Kimarr's fight.

**7.26 The Fire Giant Cave inside (main chat 321; lab only, `GBR_GAME=pools`).** Lab `data/g321`; a lab copy of the Player's
`p168c_ring_thrown` at 10,13 N (`H_fA`; block 32; the wanderers' roll, ECL1.32 0x82D1, only from the twentieth step).
- **The hill giants and the cave-in** (`fA`, 40 keys): TWO HILL GIANTS ARE FUMBLING ... LEAVE / DEMAND TO SEE THE OBJECT /
  ATTACK, DEMAND, the iron bar, DO YOU TELL THEM ...? YES, the plan, journal 86, THEY ASK YOU TO FOLLOW ...; the walk to 6,10
  (THE HILL GIANTS MOTION TO YOU FROM THE WEST), 4,7 (the loose rock, the peephole's point of light), 3,6 (DO YOU HELP
  THEM? YES, the grinding noise, the wall falls, the party moved to 4,8 S, THE WALL COLLAPSES ...), the rocks' DAMAGE:
  **equal** but the place line's known wrap at two-digit squares and the dice (the hits and HP).
- **Fixed, *seen*:** after the cave-in's DAMAGE and 0x8D2A CLEAR_TEXT_EXIT the original leaves the place line blank (k37-k40);
  ours drew it at the exit: its redraw test still saw the hill giants' figure (gfx_shown, from 10,12's script) and the
  script's moves (pos_dirty), though the refresh CALLs in between had redrawn. Talonius' Pools UpdateEclDisplay (read only)
  clears eclPicState.dirty, eclPicShown and monSpriteShown whenever it redraws: ours now the same under rule
  `exit_redraws_moved` (Pools, Death Knights). After it (`o_fAd`) the line blank as the original's; Taydome's `kG`, `kK`,
  `kL` again equal.
- **The assassin's offer** (`fB`, 2,2 S): AN ASSASSIN GREETS YOU ..., YES, 300 GEMS, FIGHT / ACCEPT / DEMAND MORE MONEY /
  REFUSE, DEMAND ('I SEE YOU ARE SHREWD ...', 'FOLLOW ME THROUGH THIS DOOR TO THE SOUTH.'); the closing door and the dragons
  taking wing (`fC`, 0,3 S); the noise behind the north door (`fD`, 10,3 E); the peephole, journal 66 (`fF`, 4,7 W):
  **equal**.

**7.27 Dark Phlan's streets (main chat 321; lab only, `GBR_GAME=pools`).** Lab `data/g321`; lab copies of the Player's
`p231_inn3` (block 64; each run under the wanderers' twenty steps, ECL1.64 0x870B): Gragnak Ulfim's WAIT, his page, journal
62, 'LEAVE ME. ...' (`dA`, 9,10 N); the woman's screams facing east (`dB`, 4,8 E: neither SOUTH. nor NORTH., as the script's
facing test gives); the temple's congregation (`dC`, 2,2 N); the guards' DO YOU OBEY? YES, a step back (`dD`, 12,8 W);
Sasha paraded, PICTURE 130 (`dE`, 7,4 E); the monument's DO YOU STOP THEIR WORK? NO (`dF`, 3,5 E): **equal**.

**7.28 The Temple of Tyr's bell tower (main chat 321; lab only, `GBR_GAME=pools`).** Lab `data/g321`; a lab copy of the
Player's `p167d_tyr_office_rested` (block 50, 9,4 W; ours with `GBR_ROLLS` 50s, under the upper level's 2% a step): the
belfry's A BELL TOWER REACHES HIGH OVERHEAD menu, CLIMB LADDER to the platform, the crater page (PICTURE 113) with PRIAM's
'THEY WILL PAY FOR THIS!', the climb down, PULL ROPES' THE BELLS ROCK ... GHOSTLY WOMAN. and the banshee's two pages
(`tyA`): **equal** but one (one original frame, `tyA` k12, not captured). **Fixed, display:** at 0x91C9 SPRITE_START 108, 2,
255, 0 the original draws the ghostly woman's figure over the tower room (`tyA` k18, k19), ours a room with no one: ours
kept the crater picture's flag through the CALL 1 redraws, so `picture_blocks_monster` hid the figure. Pools' refresh CALL
clears the picture flags when it redraws (rule `refresh_clears_picture`, as Death Knights'; second look Talonius' Pools
eclvm.pas ShowPicture and eclmenu.pas UpdateEclDisplay, read only). The fights (the banshee on a third pull) are Combat's.

**7.29 The Temple of Tyr's library, office and quarters; the camp's CAST list (main chat 322; lab only, `GBR_GAME=pools`).**
Lab `data/g322`; the Player's `p167d_tyr_office_rested` (block 50) and lab copies. The office's 'THIS OFFICE LOOKS
UNDISTURBED.' (entered facing west), the library's 'WHAT WAS ONCE A STATELY LIBRARY IS NOW IN UTTER CHAOS.' and its empty
treasure (no page), the quarters' 'WRECKED BY THIEVES.' (15,5 facing north) (`tyB`, `tyC`); the high priest's journal
(15,5 facing south: the red leather book, JOURNAL ENTRY 65; `tyH`); after the temple is freed ([0181] 1): the books
'NEATLY PUT AWAY AND DUSTED.' (`tyG` from `p167g_tyr_freed`, no PRIAM: no more) and with PRIAM along 'HOW ODD.' over
PICTURE 113 (`tyI`, a lab copy of p167d with [0181] 1): **equal**. A stray Enter left MOVE and opened NESSA's camp CAST
list (`tyD`); there two fixes: **display:** after a cast the original keeps the list's light on the row cast from, a
row now a heading moving it up (MINOR GLOBE OF INVULNERABILITY, the fourth level's last: ICE STORM (2) lit; ours CLOUD
KILL, Pool's last-row rule): game.json `cast_keeps_light`, as Curse's and Silver's; **input:** Left / Right move the
CHOOSE SPELL light, wrapping (Right: NEXT, Right: EXIT; ours kept CAST, Pool's rule): game.json `list_arrows_move` (the
same in Silver, silver-blades-changes 58). Second look Talonius' Pools camp.pas NoncombatCastMenu and menucore.pas
MenuVertical / MenuHorizontal (read only). After the fixes `tyD` is equal but k33: the original's '<NAME> CASTS' line
is a PauseOnly of game speed x 100 ms in Crt.Delay (the save's speed 4; the music driver runs that five times fast, 7.10:
about 80 ms, gone in the first burst frame, `tyF`); ours holds it at speed 4's pace, Jeremy's P104 (QoL). Not reached
yet: the brazier's lighting (the spirit flame, the lamp), the undead priest's fight (Combat's).

**7.30 The Fire Giant Cave: the mage, the assassin's other answers, Ungleow's bag (main chat 322; lab only, `GBR_GAME=pools`).**
Lab `data/g322`. From the Player's `p168j_ungleow_door` (2,4 S, [0134] 130: the assassin's DEMAND taken): THE FIRE GIANT MAGE
PULLS AWAY ... SIT DOWN / ATTACK / WAIT, SIT DOWN, 'PERHAPS I WAS WRONG ABOUT YOU', JOURNAL ENTRY 53, 'WILL YOU KILL
MANSHOON?' YES, 'GOOD. RETURN TO ME WHEN HE IS DEAD. ...' (`fG`); NO, 'SO, MY MONEY IS NOT GOOD ENOUGH! ...' to SHE MOTIONS
TO THE GUARDS (`fH`, the fight's page). From chat 321's `H_fB`: the assassin's ACCEPT ('FOLLOW ME THROUGH THIS DOOR TO THE
SOUTH.', `fI`) and REFUSE ('THE MAGE WARNED ME OF YOUR ARROGANCE. ... GUARDS!', `fJ`). Ungleow's bag (event 4 at 5,12; a lab
copy of `p168d_giants_block_won` at 5,13 N with [0132] 35, its bit 4 clear): the mage and her guards, JOURNAL ENTRY 12,
'FOR KILLING THE HILL GIANT SHAMAN ...', 'MANY HAVE TRIED ...', SHE VANISHES, the treasure's VIEW TAKE POOL SHARE EXIT and
VIEW (`fK`): **equal**. Not yet: the spinning floors and the coruscating light (rolls), the skulls (a roll), the
assassins' table; the fights Combat's.

**7.31 Dark Phlan: the Iron Wall, the wedding, Gothmenes' sneer (main chat 322; lab only, `GBR_GAME=pools`).** Lab `data/g322`.
The Iron Wall from the Player's `p231_walldoor` (15,12 W): THE IRON WALL STANDS BEFORE YOU ... USE HORN OF DOOM / KNOCK /
BASH / NOTHING, KNOCK, THE WALL REMAINS UNTOUCHED (`fL`); a lab copy with [01B9] 145 (the horn's fight won): USE HORN OF
DOOM, HOW MANY TIMES DO YOU BLOW THE HORN? 6 ([0020]), PICTURE 143 and the wall's shattering, the experience, THE IRON WALL
IS NOW IN RUINS. ... YES, the Palace's antechamber (`fM`); from `p231_wallwon`: the ruins' question again, NO (`fN`). The
wedding (event 18, lab copies of `p231_inn3` at 2,2 N through the congregation): GOTHMENES STANDS AT THE TWISTED ALTAR,
PICTURE 142, DO YOU RESCUE HER? YES to CADORNA'S BLOODLESS EYES (`dG`) and NO to THE CROWD QUICKLY BREAKS UP (`dH`), each
the fight's page; Gothmenes' sneer (event 5 at 2,11, [01BC] 0): ... OUR LITTLE WEDDING.' and 'AH, HERE COMES YOUR ESCORT.'
(`dI`): **equal** but PICTURE 142's animation phase (`dG`/`dH` k08-k10, the figures' faces). Not yet: the drow and the
vampires' mausoleum (fights), Cadorna's ritual; the pages after the fights Combat's won saves.

**7.32 Myth Drannor: the elf's DETECT MAGIC (main chat 322; lab only, `GBR_GAME=pools`).** Lab `data/g322`; the Player's
`H_p194_md_door` (block 66, 15,4 W) by Combat 243's walk: NACACIA's tracks (SOMETHING HEAVY WAS DRAGGED TO THE SOUTH), the
narrow passage's CONTINUE? YES (RANDOM 99 at 0x8861 over 33: YOU MAKE IT THROUGH WITHOUT MISHAP; ours with `GBR_ROLLS` 50),
the elf at 10,7 (DETECT MAGIC / APPROACH / CHARGE / LEAVE), DETECT MAGIC: YOU PENETRATE THE RAKSHASA'S ILLUSION. (ATTACK /
THREATEN HIM / LEAVE); THREATEN HIM, the Maharajah's plan, JOURNAL ENTRY 78 (`mA`); LEAVE, back on 10,8 (`mB`): **equal**.
Not yet: DETECT MAGIC with no one holding the spell (NO ONE HAS THAT SPELL., then the fight).

**7.33 The Tower of Marcus' bunks (main chat 322; lab only, `GBR_GAME=pools`).** A lab copy of the Player's `H_p204_l9` (block
67) at 9,1 N: BUNKS. NO ONE IS IN THEM. at 9,0, the wall south of 9,1 (`bk`): **equal**. The inner court (block 70: the closet
at 4,12, the diagram room) sends each event to the fight table (0x96CC): Combat's.

**7.34 Mulmaster: the bar, the arena's warrior, the pens (main chat 322; lab only, `GBR_GAME=pools`).** Lab copies of the
Player's `H_p225_inn` (block 26 on map 19). The bar (14,5, entered from 14,4 S or 15,5 W): THIS RUNDOWN BAR IS NEARLY EMPTY.
..., the resistance's advice on the arena and the beholders, 'DO NOT LET YOURSELVES BE BROUGHT BEFORE ARCAM ...' (`mu1`,
`mu2`); the one-armed warrior (7,4, only entered facing east): DO YOU ACCEPT? NO, 'RETURN WHEN YOU HAVE MORE COURAGE.', back
on 6,4 (`ar3`); YES, HE RAISES HIS STUMP ..., the coliseum's page (`ar5`, the fight next); the pens' THE GRATING BEFORE YOU
LEADS INTO AN ARENA. (5,6 E, `pn`): **equal** (k01 of `ar3`/`ar5`, before a step, shows the inn's backdrop the copy kept
in the original: the lab copy's, not a rule). Not yet: the arena's fights and what follows (Combat's).

**7.35 Zhentil Keep: Mabril (main chat 322; lab only, `GBR_GAME=pools`).** A lab copy of the Player's `H_p171a_zk_inside`
(block 19) at 14,14 E: A MAN STEPS FROM THE SHADOWS ... 'ARE YOU OPPOSED TO BANE? ANSWER HONESTLY.' YES: 'EXCELLENT! I AM
MABRIL.', JOURNAL ENTRY 36, the map (JOURNAL ENTRY 23), TRANED's messages, the hidden door north, HE LEAVES. (`zm1`); NO: HE
IMMEDIATELY TURNS AND LEAPS FROM A WINDOW. (`zm2`): **equal** but the place line's known wrap at two-digit squares (ours
puts the time above 15,14 E). The tavern ([0032] 0) was not met from 10,14 E, 11,13 S or 6,1 N: not reached.

**7.36 Zhentil Keep's wounded man; the Steading past the barricaded door (main chat 323; lab only, `GBR_GAME=pools`).**
Lab `data/g323` (322's tools as 323; `source runpair.sh; run <tag> <save> <keys>`). **Zhentil Keep** (a copy of
`H_p171a_zk_inside` at 7,0 S with [0181] 0): YOU SEE A WOUNDED MAN IN THE CORNER. DO YOU INVESTIGATE? YES, 'THE LAMP OF
VIGILANCE. IN DANGER OF BEING DESTROYED. GO TO THE TEMPLE OF TYR.', HE SLUMPS IN YOUR ARMS AS DROW BURST INTO THE ROOM. to
the fight (`zw1`): **equal**, the fight Combat's. The tavern (6,0): chat 322's copy stood on it (`zt4` walk.txt: 6,0 N)
and no event ran in the original; why not ([0032], ECL1.19 0x9504) not read yet. **The Hill Giant Steading** (copies of
`H_p166m_steading_trained` beyond chat 320's barricaded door, [00A1] poked to 0 before the step in the original): the
stench (12,7 W to 11,7: THE STENCH OF CARRION PERVADES THIS AREA., `zs1`); the bellowing voices (3,5 N to 3,4, `zv1`);
Kardal captured (6,5 N to 6,4: RESCUE HIM SNEAK PAST LEAVE, SNEAK PAST: THE MONSTERS NOTICE YOU. THEY ATTACK!, `zk1`; the
sneak is RANDOM 99 over 70 (ECL1.21 0x9737): ours rolled past it the first time, `GBR_ROLLS=10` gives the original's page,
`zk1b`); the rear guard (3,7 N to 3,6: LEAVE ATTACK CHALLENGE THEIR AUTHORITY, CHALLENGE, WHO CHALLENGES?, THE GIANTS LOOK
AT EACH OTHER, PUZZLED. THE OGRES HURL INSULTS ..., `zr1`): **equal** to each fight (Combat's). Not yet: the dagger (8,3),
the shaman and the dragons (fights).

**7.37 Manshoon's Tower inside (main chat 323; lab only, `GBR_GAME=pools`).** Lab copies of the Player's
`H_p171c_tower_court` (block 48) past the court's fights: 5,5 N to the shaft (A DEEP SHAFT! WAGONS ARE LOWERED HERE INTO
THE DEPTHS., `ms1`); 4,14 N to the lower chamber (MANSHOON'S LOWER CHAMBER. IN ITS CENTER IS AN INTRICATE DIAGRAM., IN THE
CENTER OF IT, A NECKLACE GLEAMS!, `mc1`); 4,14 E to the necklace's square (the treasure, VIEW TAKE POOL EXIT, VIEW's sheet
and items, `mn1`): **equal** (the place line shows only the facing and the time inside, in both). Not yet: A SPELL TAKES
EFFECT! after the treasure, the examination's signs and the gelt's gaze rooms, the adjutant (a fight).

**7.38 The Dragons' Aerie and Thorne's Cave past their fights (main chat 323; lab only, `GBR_GAME=pools`).** Lab copies of
`H_p168x_aerie_gate_won` (block 33) and `H_p170b_arrival_won` (block 34). **The Aerie:** the pit (9,4 E to 10,4: A LARGE
PIT ... DO YOU BURN THE CORPSES? YES, THE PARTY GAINS EXPERIENCE, DRAGONS STORM THROUGH THE OTHER DOOR. THEY ATTACK!, `ap1`);
Modthryth's challenge (7,5 S to 7,6: TWO DRAGONS, ONE BLUE AND THE OTHER BLACK ..., WATCH SNEAK PAST ATTACK RETREAT, WATCH:
JOURNAL ENTRY 54, the duel, MODTHRYTH ORDERS THE BODY TAKEN TO THE PIT ..., `am3`): **equal** (fights Combat's). **A lab
lesson:** a copy must also carry the square's byte at file offset 0x404 (the original's move script reads the saved one:
`am1` kept the gate square's 0x92 and asked DO YOU WANT TO LEAVE THE AERIE? at 7,5 instead of stepping; `g323/mksv.py` now
writes it from GEO1). **Thorne's Cave:** Raizel at 12,7 (`tr1`), the old man at 9,6 (`to1`), the ki-rin's spirit at 9,4
(`tk1`), the prisoners at 9,12 (DO YOU HELP THEM? YES, the release, Raizel's story, JOURNAL ENTRY 72, `tp1`): **equal**
(the place line's known wrap at 10,13 only). Not yet: the green dragon's cell and the skeletons (squares reached only
through the zones' event squares), Thorne himself (a fight).

**7.39 Zhentil Keep's tavern and streets (main chat 324; lab only, `GBR_GAME=pools`).** Lab `data/g324` (323's tools as
324). **Why the tavern never ran** (*code*: Talonius' Pools eclmenu.pas ReadGbvm, read only): the script's [0032] is not a
bank byte but the wall ahead (the read answers the map's wall on the faced side; ours' ecl.json already routes it to
0xC04E). ECL1.19 0x9504 runs only when [0032] is 0: 6,0 has walls N 9 and E 11 (the door), so stepping in from 6,1 facing N
(chat 322's tries) faces a wall; the door is on the east side, entered from 7,0 facing W. Lab copies of
`H_p171a_zk_inside`: 7,0 W, Up: THE TAVERN IS VERY QUIET ... 'DRINKS ARE HALF PRICE. WILL YOU STAY?' YES, THE
TAVERNKEEPER GOES ON TO EXPLAIN ... (`zt5`), NO back to 7,0 (`zt6`); 10,11 N: the TEMPLE OF BANE sign, then 'WELCOME TO
BANE'S TEMPLE. ... BEGONE!' (`zg2`); 4,4 E: the store's NO ('I BID YOU GOOD DAY THEN.', `zs`) and YES (BUY VIEW POOL
APPRAISE EXIT and the BUY list, `zy`); 14,4 S: the magic shop's NO (`zm`); 8,4 W: the TRADING POST sign, then 7,5's man
('I'VE GOT A ONCE IN LIFETIME DEAL', the MACE +4 for 10 gems, YES: WHO WILL PAY?, `zp`); the FINE WEAPONS and PURPLE PLUME
TAVERN signs (`zf`, `zq`): **all equal** (the place line's known wrap at two-digit squares only). Not yet: the tavern's
second visit ([00FA] bit 8) and its guards' line ([00A7]), the barracks' drow (fights).

**7.40 The Web's forest village inside (main chat 325; lab only, `GBR_GAME=pools`).** Lab `data/g325` (324's tools as
325; `bfs325.py <dax> <blk> x y facing tx ty`, a key path by a GEO block's walls). **The area map's place is [0025],
[0026]** (bank 0, file offsets 0x24, 0x25), not the save's square: lab copies of `H_p176h_rested80` with 0025=22 0026=10
(beside the village at 23,10), [01E7] 0 and [009C] 0 (block 83's wander counter, poked before each step in the
original; ours `GBR_ROLLS=99,...`), and [021F] 2 (the drow guards' square 8,7, on the only way in, marked done).
Right, THE GOSSAMERED WALLS OF A FOREST VILLAGE BECKON TO YOU. DO YOU ENTER? YES: block 83 at 0,8 E (`wv2`); 12 steps to
8,8, YOU SPOT A DAGGER NEAR A DEEP FUNNEL WEB. INVESTIGATE FURTHER? NO (`wv4`), YES: WHO CLIMBS IN?, HALDOR ENTERS THE WEB
... WHAT DO YOU DO? (`wv5`); LEAVE and WAIT run DAMAGE 160, 5, 3, 6, 132 (the chosen member's save vs kind 3, Talonius'
Pools eclvm.pas EclDamage, read only, as ours): the original hit HALDOR for 13 once (`wv6`) and not the other time
(`wv7`), ours not both times (the dice), then 'A TRAP. YOU WERE WISE NOT TO FOLLOW.'; ENTER goes to the spiders' fight
(Combat's). 9,1's LONG COCOON, OPEN IT? YES: A SCIMITAR!, the loot menu (`wv8`; its items not listed): **equal**. **Fixed** (content): VIEW, T: the
original's TRADE TO? keeps EXIT lit (Enter goes back to the view page; `wv8` k51-k52, `wv9` k52), ours lit SELECT
(Pool's); `content/pools/game.json` menus `trade_to_keeps_lit` (Champions' flag): after, `wv9` equal. Not yet: the
village's other squares (1 at 4,4 and 15 at 3,4 run block-wide pages by [021A]), the six other sites' insides.

**7.41 The Web's six other sites inside (main chat 326; lab only, `GBR_GAME=pools`).** Lab `data/g326` (325's tools as
326; `pk.py <src> <dst> AAAA=V` pokes bank 0 only, the square kept; `bfs326.py` takes `AVOID='x,y ...'`; `runpair.sh` now
gives ours `GBR_ROLLS=99,...` for block 83's wander roll). Block 83 is one map for all seven sites: [01E8] (0 temple, 1
stockade, 2 ramparts, 3 forest village, 4 ruined city, 5 village beside the road, 6 spiderlike structure; block 80 writes it
from the area map's terrain code, 30 + site) picks the step table (ECL1.83 0x888B), whose entries index the square's event
(GEO1 83, plane 2 & 63: one table per site); the temple, stockade, ruined city and village enter at 7,9 N, the others at 0,8 E.
The sites on the area map (lab copies of `H_p176h_rested80` beside each: [0025], [0026] the square before, [01E7] 0, [009C] 0
poked before each step): the temple 3,13 (from 4,13, Left), **the stockade 19,3** (from 18,3, Right), the ramparts 13,11, the
ruined city 37,6, the village 33,1, the spiderlike structure 5,5 (Home from 6,6). Walked, every page **equal** to its fight
(the fights Combat's): **temple** (`tt1`-`tt7`): the black pool at 8,4 (YOU STAND BEFORE THE BLACK POOL ..., Storm's 'BUT
WHAT ABOUT MY SISTER?', STORM STAYS BEHIND., back to Limbo), the drider's riddle (6,4), the cave (6,1, [0221] 100: FIREFLIES
..., DO YOU TAKE THEM?, SOMETHING GLIMMERS!, the loot), the drow patrol's CAPTURE (4,4, [0221] 64: DAMAGE, WITH DIFFICULTY
YOU CAPTURE THE DROW., the experience; the dice only); **stockade** (`ts1`-`ts6`, [021E] 128, [021F] 0, [021D] 1): the fresh
dirt's DIG (the weapon) and SING (to the fight), the brutes (1,9, Storm's 'THOSE ARE DWARF CLOTHES!'), the cocoons (3,8),
Storm at 5,6 (journal 35, LET HIM JOIN?), the guardshack's PICK (the weapons); **ramparts** (`tr1`-`tr4`): the tumbleweb
(YOU SPEAR IT., the loot), the thief at 0,1, the female drow at 1,4 ([0220] 16: HELP HER?), the stash at 6,1; **ruined city**
(`tc1`-`tc5`): the large patrol's DISGUISE (THEY GRUMBLE AMENITIES AND MOVE ON.), the trapdoor's ELFIN CHAIN, the slender
cocoon YES and NO; **village** (`tv1`-`tv3`): the trapdoors' SPIDERS!, the pickpockets' LECTURE AND LET GO, the cavity's
coins; **spiderlike structure** (`tx1`-`tx3`, [0219] 1 for the slave): the patrol hidden from ('HIDE,' THE SLAVE TELLS
YOU ...), the spiders' chase, the drow slave's offer (DO YOU AGREE?, YES); **forest village** (`fv1`-`fv3`): 4,4's pets and
Valardis (AGREE ... ARE WE TOGETHER? YES), 3,4's wispy webs to the fight. **Fixed** (scripts/ecl_vm.gd, two): (1) the
stockade's 1,9 (ECL1.83 0x8C36): "'THOSE ARE DWARF CLOTHES!' STORM SAYS. " fills its row; in the original its last space
goes to the next row and WHAT DO YOU DO? follows from column 1 (`ts3` k34): MENU_HORIZONTAL_BOX's question is a string of
its own (Talonius' Pools EclHMenu, read only), now a seam in ours (after: 0 cells, `ts3b`); (2) the ramparts' 1,4: SPRITE_START
255 (the drow, 0x95EA), the page through NEW_ECL 85 and back, HELP HER? YES, 0x9603 SPRITE_START 5: the original redraws
the view and walks the spider up (`tr3` k34); ours kept the drow: a NEW_ECL clears the monster flags (Talonius' Pools
EclNewEcl, read only), so the next figure takes the old picture down (after: the spider, `tr3c`; 38 cells along its outline
left, known-differences; the village's trapdoor spiders through the same path equal, `tv1` k39).

**7.42 The no-combat-items cell compared (main chat 327; lab only, `GBR_GAME=pools`).** Chat 326's `no_items_cell` (bank 0
0x1E) against the original, by the drow wagon's ransom (ECL1.41 0x8374: 'WE WILL PAY RANSOM ...' AGREE? NO; 0x1E 1, a drow
champion and a drow wizard, then 0x1E 0). Lab `data/g327` (326's tools as 327): the copy `H_wg` is the Player's
`p172s_wagon_won` with [0016] 41 and [022D] 3, so the load runs block 41's init straight into 0x82F3 (THE WAGON PULLS UP IN A
HALL FULL OF DROW WARRIORS.); `boot327.py` stops at the first page after the code word; the keys `foes[=NAME]` (every
hostile figure, side byte 1, at HP 0 and status 6) and `wing` / `winq` (GUARD or QUICK each member until CONTINUE BATTLE?,
then NO). *Seen*, the original twice (`wg8`, `wg10`) and ours (`o_wg8`, `playout,foesdead`, six GUARDs, NO): THE PARTY HAS
WON., EACH CHARACTER RECEIVES 2666 EXPERIENCE POINTS., THE PARTY HAS FOUND NO TREASURE **equal**. Control (`wg9`):
`poke001E=0` in the fight, the original's pile is CLOAK, 8 ARROWS, SHORT BOW, two DROW LONG SWORDs, two DROW CHAINs (the
two drow's items). Notes: a QUICK member may throw a javelin, which lands in the pile (THE PARTY HAS FOUND TREASURE, `wg7`):
GUARD keeps the pile clean; poking every side-1 record (`wg8`) also killed ten stale GREAT BASILISK records left from an
earlier fight, and the original counted them (8716 each): name the foes. Not compared: the other four scripts (ECL1.53
0x95F2, 1.67 0x8826, 1.70 0x90A0, 1.77 0x8388), which take the same cell. Block 70's pincer (map 71, 5,9 / 7,9 event 27, 6,9
event 26) runs only when [009C] (0x989F's table by the wall value [0032] at the move) is not 0; three approaches to 5,9 from
a lab copy gave 0 (the copy's wall byte 0x403 not rewritten: mksv writes 0x404 only).

**7.43 The pages after fights, with the new keys (main chat 328; lab only, `GBR_GAME=pools`).** Lab `data/g328` (327's tools
as 328). New keys in `shots324.py`: `foes=A/B/C` (several name prefixes, `_` for a space), `figs` (the fight's figures, nothing
poked) and `figsall` (every slot of the figure table); `wingN` / `winqN` in `ours324.sh` press N GUARDs or QUICKs (N = ours'
members; `wing` alone is six), then N and 1.5 s for THE PARTY WINS. to leave. The GREAT BASILISKs listed after the foes in
most fights are the area's summoning reserve (Talonius' Pools eclmenu.pas CharFightsAlone, read only: ten copies at status
9): never poke them. Each won page, pile (TAKE), the script's pages after and the journal compared:
- **Silk's dice room** (block 71 on map 68, 12,15; `H_dc`: `p172s_71_keys` at 12,14 S; `dc5`: m Up Enter, `foes=DROW`,
  `wing7`): THE PARTY HAS WON., 13371 each, the pile (DROW LONG SWORDs, RINGs, BRACERS ...), THERE IS STILL TREASURE LEFT ...
  NO, YOU FIND A LETTER LYING ON A DESK., journal 71: **equal** but the party's HP and the clock (01:28 against 01:27: the
  drow acted in the original's first round; dice) and ours' mini-map.
- **The Tower of Marcus' inner court, the guards** (block 70, 13,10, ECL1.70 0x88D0; `H_gd`: `p197_guards_door` at 12,10 E;
  `gd3`: `foes=SWORDSMAN/EVIL/BANITE/MARGOYLE`, `wing7`): GUARDS FORM A FIGHTING LINE ... to the fight, 8391 each, the pile
  (SHIELDs, LONG SWORDs, BANDED MAILs), A VOICE CALLS, 'OVER HERE!': **equal** but the place line's known wrap. A control
  (`gd4`, `winq` for `wing`): 8391 again (QUICK alone adds nothing in an ordinary fight).
- **Moander's heart, Tanetal** (block 53, 5,12 from the Player's `p224_talisdoor2`, 5,11 S): the cutscene 'WE HAVE HIM!' ...
  THEY ATTACK. (eight pages, block 55 0x9483-0x979E) **equal**; after the fight (`tn6`, `foes=TANETAL/BIT/MOANDER`, `winq6`):
  the pile's BANDED MAILs and TRIDENTs (the original's HAMMERs and DAGGER are the QUICK members' throws), THERE IS STILL
  TREASURE LEFT ... NO, YOU PICK UP THE TALISMAN OF BANE AND REJOICE! **equal**. **Not compared: the experience** (the
  original 24580 each, ours 9094): with every listed foe poked the original's fight went on (a 2x2 BIT O MOANDER still acting,
  `tn3`, `tn8`; GUARD never ended it), so the QUICK members fought something the figure table doesn't list (a summoning?).
  Ours' fight holds the same seven (`tnm`, key `outcome`). Combat's if it matters; see the board.
- **The Cave of the Beholder** (block 36): Arcam's defenders at 15,7 (`p228_defdoor` at 15,8 E: m Left Up;
  `foes=BEHOLDER/GREAT_M/ETTIN/MEDUSA`, `winq6`: no GUARD on the members' menus in either game, `df2`): 5840 each, ARCAM HAS
  GOTTEN AWAY! **equal** (the original's one HAMMER is a QUICK throw; ours found no treasure). Arcam's chamber at 14,15
  (`p228_chamberdoor` at 14,0 N, `ch1`, `foes=SPECTRE/VAMPIRE/BEHOLDER`, `winq6`): the pile's two SHORT SWORDs and ARCAM'S
  CHAMBER IS FULL OF ODD ORNAMENTS ... **equal**; 7400 each against ours' 6166 because ALWYN was down at the end in the
  original (a spectre's turn before the poke): the share divides by the members standing (Talonius' postcbt.pas
  DetermineLootExp, read only): 37000 over 5 and over 6. Equal, the dice only.
- **The Descent's captains** (block 35, 9,3; main 318's `H_cap`, `cp1`, `foes=DROW`, `wing6`): THE PARTY HAS WON., the pile
  (five DROW LONG SWORDs and DROW CHAINs), YOU FREE THE CAPTIVE!, YOU MEET TRANED., journal 97, LET THE HALFLING JOIN THE
  PARTY? NO: **equal** but HALDOR's HP (dice), the place line's wrap and one HAMMER more on the original's pile (ALWYN's
  readied weapon was a HAMMER after the fight and a MACE before it, `cp2` / `cp3`: likely his own throw; not followed).
- **The no-combat-items cell at the Tower's conclave** (ECL1.67 0x8826, chat 327's open item; block 67, event 6 at 13,11;
  `H_cv`: the Player's `p204_rapdoor` at 13,10 S): YOU STEP WARILY AMONG EVIL GROUPS ... MOVE ATTACK, ATTACK (THE WORSHIPPERS
  LEAP TO THEIR FEET!), the fight with 0x1E 1 (`cv3`, `foes=ROGUE/MOANDER/RED/BANITE`, `wing7`): THE PARTY HAS FOUND NO
  TREASURE, then A CHANCE TO ESCAPE THROUGH THE ARCHES! **equal**; the share 5500 in the original against ours' 4714 is
  KELVAN down at the end (33000 over six and over seven: the dice). Control (`cv4`, `poke001E=0` in the fight): the
  original's pile holds the fifteen foes' QUARTER STAFF, BRACERS, BANDED MAILs, TRIDENTs ...
- **The same cell at Marcus' audience** (ECL1.77 0x8388; block 67's event 3 with [0251] 255 sends [022D] 3 to block 77: the
  Player's `p207_mdoor`, 2,13 W, Up to 1,13; `mr3`, `foes=SPECTRE/BANSHEE`, `wing7`): A SPECTRAL SERVANT APPEARS ... to the
  fight, THE PARTY HAS WON., the share and THE PARTY HAS FOUND NO TREASURE **equal**, then NOW HIDDEN FOES BURST FORTH! and
  the second fight at 1,14 N (the MINIONS OF BANE ...; its first screen differs by placement, dice). Still not compared:
  1.53 0x95F2 (the heart's rest interruption) and 1.70 0x90A0 (the pincer, [009C]).

**7.44 The heart's interrupted rest (main chat 329; lab only, `GBR_GAME=pools`).** Lab `data/g329` (328's tools as 329;
new keys in `shots324.py`: `xpall` lists each figure slot's record with its experience award (+0x198), status, inPlay
(+0x1EE) and side, offsets counted from Talonius' Pools record, read only; `WINDUMP=1` prints the same for every slot at
CONTINUE BATTLE?, before NO). From the Player's `p224_talisdoor2` (block 53, 5,11 S): ENCAMP, REST, DAYS, ADD, ADD, REST
(6:45 alone was never interrupted in the original); HOWLING, AGENTS OF TANETAL CHARGE INTO VIEW. (on rest interrupted
0x82D0 -> 0x95CD, the 0x1E cell at 0x95F2). The fight's monsters are the script's dice (0x960C RANDOM 5 picks a row of
0x9D06-0x9D36: IRON GOLEM and five BIT O MOANDER, or six FIRE ELEMENTALs, two LG IRON GOLEMs and a MOANDER CULTIST ...),
so name them all in `foes=` (`IRON/BIT/LG/MOANDER/FIRE`): a foe not named goes on fighting (chat 328's Tanetal note may be
the same).
- **Won** (`rs7`, the original; `o_rs11`, ours; both IRON GOLEM and five BIT O MOANDER, MON1CHA 47 and 3, awards 14550 and
  12090): THE PARTY HAS WON., THE PARTY HAS FOUND NO TREASURE **equal**; the whole 75000 equal, the share 15000 against
  ours' 12500 is 75000 over five and over six: a member down at the end in the original (seen in `rs14`, another row of
  monsters, WINDUMP: GARRET status 5, inPlay 0, though every foe was poked at the first member's menu; the share leaves
  out inPlay 0, Talonius' postcbt.pas nonAnimCount, read only): the dice, as at Arcam's chamber.
- **After the fight: DUB!** (0x9620 -> 0x9639, GOSUB 0x9A66) on the walking screen, kept there (`rs7` k20-k21, `rs16`
  k18-k20). **Ours wiped it (fixed):** the camp_rest copied from Death Knights cleared the box when the interrupted
  rest's script ended; Pools' EnterCamp (Talonius, read only) redraws only the map view after it. content/pools/game.json
  `camp_rest.interrupt_end_clears` false (main.gd `_rest_clears`; Death Knights unchanged). After: `o_rs17` k19 DUB!.
- **Block 70's pincer** (ECL1.70 0x90A0, map 71; the Player's `p199_pincer_door` at 4,9 E: `m Up Up`): the step to 5,9
  runs nothing (event 27 needs [009C], 0x989F's table by the wall value [0032], not 0: so 0 there), the step to 6,9
  (event 26: [009C] neither 0 nor 7, which would go to the fight at once) gives AHEAD, YOU HEAR WIZARDS COMING, UNAWARE OF YOU., AND BEHIND YOU, YOU HEAR OTHERS COMING! WHAT DO YOU
  DO? TAUNT WAIT MOVE; WAIT goes to 0x9083 (`pc6`, `pc7`: `w`, `foes=EVIL/BLACK/BANITE`, `wing7`; five EVIL KNIGHTs, four
  BLACK MAGEs, a BANITE CLERIC): THE PARTY HAS WON., THE PARTY HAS FOUND NO TREASURE (the cell) **equal**; the whole
  27000 equal, the share 4500 against ours' 3857 is TOMAS down at the end in the original (`pc7` WINDUMP: status 4,
  inPlay 0; 27000 over six and over seven): the dice. Then the second fight at once (BEHIND YOU, MORE ENEMIES!, 0x1E back
  to 0: four F K ASSASSINs, six RED MAGEs, a MASTER THIEF; `foes=F_K/RED/MASTER`) and VIEW TAKE POOL EXIT on its pile (not
  compared: four of the original's members fell before the poke). The 0x1E cell's five scripts are all compared now.
- **The Descent's abbess** (block 35, 10,6; main 318's `H_abb`, `m Up Enter`; ECL1.35 0x98AB): A DROW ABBESS WAITS ..., SHE
  MAKES A SIGN. THEY ATTACK! (six DROW SORCERESSes; `ab3`, `foes=DROW`, `wing6`): THE PARTY HAS WON., THE PARTY HAS FOUND
  TREASURE, VIEW TAKE POOL EXIT and the members' VIEW **equal** but the party's HP; the whole 53200 equal (the original
  53200 each with one member standing, ours 8866 over six): the sorceresses act before the first member's menu, so the
  original's party falls before any poke (`ab2` WINDUMP: four down). Not compared: THE ABBESS DEFENDS HERSELF! and her
  fight (five DROW CHAMPIONs, a DROW WIZARD, the event's TREASURE; ECL1.35 0x9943), which the original's broken party
  would not survive without help.

**7.45 The abbess's own fight (main chat 330; lab only, `GBR_GAME=pools`).** Lab `data/g330` (329's tools as 330). The
lab copy `sv/H_abbhp` is main 318's `H_abb` with every member's HP and maximum set to 255 (record +0x1FC, +0xB2, both
bytes), given to both games, so the original's party lives through the sorceresses' first strike. Keys (`ah4`, `ah5`):
`m Up Enter sleep4 foes=DROW wing6 sleep2 Enter sleep2 e sleep2 n sleep3 foes=DROW wing6 sleep2 Enter sleep2 t`.
- **The sorceresses' fight** (ECL1.35 0x98E9) won with the party standing: THE PARTY HAS WON. and its share **equal** (§7.44's
  53200 against 8866 was the original's fallen members); VIEW TAKE POOL EXIT, then EXIT: THERE IS STILL TREASURE LEFT. DO
  YOU WANT TO GO BACK AND CLAIM IT? YES NO **equal**.
- **NO goes straight into THE ABBESS DEFENDS HERSELF!** (0x98F2 -> 0x9943: five DROW CHAMPIONs, a DROW WIZARD, the
  event's TREASURE 0,0,0,3,216,219,143). The fight's first screen differs only by the dice (who moves first, two figures'
  squares). Won (`foes=DROW`, `wing6`, the whole party standing in both, WINDUMP): THE PARTY HAS WON. EACH CHARACTER
  RECEIVES 11333 EXPERIENCE POINTS. THE PARTY HAS FOUND TREASURE **equal** (`ah4` and `ah5` k15); VIEW TAKE POOL EXIT, TAKE's list (CLOAK,
  8 ARROWS, SHORT BOW, the drow's LONG SWORDs and CHAINs, a COMPOSITE LONG BOW: 18 lines, `ah5` k19) and a member's VIEW **equal**
  but the party's HP (the damage taken: dice). The fight table still holds an earlier fight's GREAT BASILISKs at status
  9 (skipped by the share and the figure list).
- **DROW WARRIORS!** (ECL1.35 0x996C: event 18 at 9,3 when Traned is in the party or [018F] is over 1, instead of the
  captains; lab copy `sv/H_capw`, main 318's `H_cap` with [018F] 2 and HP 255; `dw2`: `m Up sleep3 foes=DROW wing6 sleep2
  Enter sleep2 t sleep2 e sleep2 e sleep2 n sleep3 Enter`): five DROW SORCERESSes and a DROW WIZARD; THE PARTY HAS WON.
  and the share, VIEW TAKE POOL EXIT, TAKE's list, the leave-treasure question **equal** but the HP; back on the walking
  screen at 9,3 N the original's clock read 19:50, ours 19:49 (the save 19:47, the step a minute): **a lab artefact, not
  a difference** (settled at the laboratory below). The original adds a minute at each round's end and ends the fight
  when a side counts none **in play** (Talonius' combat.pas EndOfRound, charhlp.pas CountTeams, read only); `foes=` sets
  HP 0 and status 6 but leaves inPlay (+0x1EE) 1, so the poked foes stayed counted into a second round. New key
  `foesz=A/B` (shots324.py; ours324.sh takes it as `foes=`) clears inPlay too.
- **The alchemist's laboratory** (ECL1.71 0x89A7, event 5 at 14,5 on map 68; the Player's `p172s_lab_door` at 13,5 as
  `sv/H_lab` with HP 255; `lb7`: `m Left Up sleep2 Enter sleep2 a sleep4 foesz=PET/STONE/DROW winq6 sleep2 Enter sleep2 t
  sleep2 e sleep2 e sleep2 n sleep3` and Enters): YOU FIND AN ALCHEMIST'S LABORATORY., DROW MAGES FACE A TABLE ... ATTACK
  WAIT FLEE, ATTACK (three PETs OF KALISTES, two STONE SPIDERs, four DROW SORCERORs; the first screen differs by the dice);
  won: THE PARTY HAS WON. and the share, VIEW TAKE POOL EXIT, TAKE's list, the leave-treasure question, then YOU FREE THE
  ZHENT WOMAN. ('I AM LIIL ...'), the essence's four pages, LIIL RUBS HER ARMS ..., SHE GRABS A SWORD ... and GIVE_EXP's
  CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, back on the walking screen at 12:19 in both: **every frame equal** after
  the fight. With `foes=` (`lb6`) the same pages were equal but the clock (12:20 against 12:19), as at DROW WARRIORS. With
  `wing6` (GUARD) the original twice kept the member's menu up without taking the key (`lb4`, `lb5`): `winq6` there.
- **The skulking beholder** (ECL1.36 0x9070, Arcam's cave; the Player's `p228_skulkdoor` at 13,15 as `sv/H_sk` with HP 255;
  `sk3`: `m Right Up sleep3 foesz=BEHOLDER winq6 sleep2 Enter`): YOU FLUSH A SKULKING BEHOLDER!, the fight with one
  BEHOLDER (no pile), THE PARTY HAS WON. and the share, then FAR OFF, ARCAM'S UGLY ORB DRIFTS INTO AN ARCHWAY. (GOSUB
  0x96BB) **equal** but the place line's known wrap at two-digit squares ("13,14 N 17:12": ours puts the time on the row
  above beside the mini-map; known-differences, the place line's width). Probed, not paired: `p228_medudoor` (four
  MEDUSAs, a BANITE CLERIC and a BEHOLDER at 15,3: a member stoned before the first menu, the dice), `p228_dueldoor`
  (ARCAM'S CHAMBER IS FULL OF ODD ORNAMENTS ..., 13,13), `p229_hallsdoor` and `p227_labdoor` (no event on the square ahead).
- **The area map's arrows turn the party (fixed; Combat 255's request):** on the area map (ECL1.17) an arrow sets the
  party's facing as well as the heading cell (Talonius' explore.pas MapMainMenu, read only; Combat 255 seen pd/w1, pd/w2:
  Left 2 -> 3, Right 2 -> 1), and the outdoor fight places by it (combat254 pd/cells_before). Ours kept the facing it came
  in with ("7,10 S" after every Left / Right), so its fights placed the party facing S. content/pools/game.json
  `overland_walk.arrow_turns` (main.gd `_kov_step`); ours from `p225_realm`, `m Left`: 7,10 W (`g330/o_aw1`). Diagonals
  leave ours' 4-way facing (the original's odd facings not seen in a fight).
- **Moander's body, four rooms to their fights and after** (ECL1.52; the Player's door saves as `sv/H_m*` at HP 255; keys
  `m Up sleep2 Enter sleep4 foesz=* winq6 sleep2 Enter sleep2 t sleep2 e sleep2 e sleep2 n sleep3 Enter sleep2 Enter`; new
  `foesz=*`: every foe but the status-9 reserve): `qdoor67` (p214_door67, 6,7 E: CULTISTS ARE CHANTING BEFORE AN ALTAR
  ... 'DEFILERS!' THEY ATTACK!, nine MOANDER CULTISTs), `qdoor3` (p218_door3, 6,11 W: MAGES ARE USING ELEMENTALS ..., eight
  RED MAGEs, four EARTH ELEMENTALs), `qdoor4` (p218_door4, 10,15 E: ELEMENTALS ARE EXCAVATING A PIT., three EARTH
  ELEMENTALs, four MINIONs OF BANE), `qdoor11` (p218_door11, 11,10 N: SCREAMS FILL THE ROOM AS BITS OF MOANDER ..., six
  BITs O MOANDER): the page, THE PARTY HAS WON. and the share, the loot menu, TAKE, the leave-treasure question, GIVE_EXP's
  CONGRATULATIONS THE PARTY GAINS EXPERIENCE! and the walking screen **equal** (the clock too) but the dice (the first
  fight screen; TOMAS hit before the poke in `qdoor4`) and **GARRET's AC in three** (ours -5 after the fight, the original
  -6, both -6 before): in ours GARRET's QUICK turn after `foesdead` readied another weapon (type 18 -> 29, damage 1d8 ->
  2d4; `o_qd3b` partystats, a lab print in r306/p). The original's fight never reaches his turn: its main loop counts the
  sides after every action and ends at once (Talonius' combat.pas, read only), ours ran the round out after the poke.
  Likely the lab hook's (`foesdead` sets no end); asked of Combat on the board. Not paired: `p214_door27` (2,7 E: 'YOU
  MUST JOIN WITH MOANDER ...'), `p216_door152` (bits), `p220_door` (the priestess's DO YOU SAVE HER?).

**7.46 Moander's last three doors and the priestess's YES NO (main chat 331; lab only, `GBR_GAME=pools`).** Lab `data/g331`
(330's tools as 331; ours from `data/r306/p` refreshed). The three door saves §7.45 left unpaired (`sv/H_mdoor27`,
`H_mdoor152`, `H_mdoor`, HP 255):
- **'YOU MUST JOIN WITH MOANDER. WE WILL TEACH YOU THE WAY!'** (2,7 E; `q27b`: `m Up sleep2 Enter sleep4 foesz=* winq6
  sleep2 Enter sleep2 t sleep2 e sleep2 e sleep2 n sleep3 Enter sleep2 Enter`): the page, the fight, THE PARTY HAS WON. and
  the share, the loot (BANDED MAIL and TRIDENTs), TAKE, the leave-treasure question and the walking screen at 15:56
  **equal in every frame** (the first fight screen too).
- **BITS OF MOANDER BREAK AWAY FROM THE WALLS. THEY ATTACK!** (15,2 S; `q152`: as above but `e` at the empty loot's EXIT):
  equal but the first fight screen (dice) and GARRET's AC after it (the lab's `playout`, below).
- **The priestess** (2,14 N, ECL1.52 0x9642 SPRITE_START 255, 0, 43 then YES_NO): NO's YOU ABANDON HER. (`qpn`) and YES's
  fight (LOAD_MON 43 x3 and 84 x9; `qpy3`: `m Up sleep2 y sleep4 foesz=* winq6 sleep2 Enter sleep2 t sleep2 e
  sleep2 e sleep2 n sleep3` and Enters): the share, TAKE's list, the leave-treasure question, GIVE_EXP's EXPERIENCE!, THE
  PRIESTESS THANKS YOU GRACIOUSLY. and its three pages (the odd man's potion, the amphora) **equal** but the dice (the first
  fight screen; a HAMMER the original's HALDOR threw before the poke, last in its pile) and the `foesdead` round (ours'
  HALDOR readied his HAMMER, GARRET's and KELVAN's AC: -5 against -6 and -8).
- **Fixed, display: the picture turns at YES NO.** PIC 43 has several frames; at DO YOU SAVE HER? the original turned them
  (`qpy` k02 the first, k03 the next two seconds on; `qpd`, a shot every ~1.8 s: eight frame changes in ten shots; `qpn`
  a second look), and stood after the answer. Ours kept the first frame (`o_qpa` k02-k10): its picture menus turned only at
  the encounter, plain and PRESS menus. Talonius' Pools menucore.pas YesNoMenu (read only) runs MenuHorizontal with
  eclPicShown as the animate flag (Curse's and Pool's pass False). content/pools/game.json `menus.yes_no_animates`
  (main.gd `_picture_menu_animates` adds `yes_no`); after: ours turns through the same frames (`o_qpb`; the phase by the
  clock, as every animation pair).
- **Kimarr's fight and after** (ECL1.22; main 321's `H_kL` with HP 255 and HALDOR back in play as `sv/H_kLhp`; `kl1`: `m Up
  sleep2 Enter sleep2 n sleep2 Enter sleep2 Enter sleep4 foesz=* winq6 sleep2 Enter sleep2 t sleep2 e sleep2 e sleep2 n sleep3`
  and Enters; `kl2` the same with NO, YES at Quil): five FIRE GNT MAGEs and five CLOUD GNT MAGEs (awards 4060, 5760); TAKE's
  list, the leave-treasure question, A GIANT WHISPERS IN HIS LAST BREATH ..., QUIL APPEARS ... DO YOU GO WITH QUIL? (NO: QUIL
  LOOKS SURPRISED ... DO YOU FOLLOW?), QUIL TELEPORTS YOU., 'CONGRATULATIONS ...', QUIL TAKES YOU TO THE ENTRANCE ... **equal**
  but the dice and two: **fixed, display: the place line after Quil's teleport.** ECL1.22 0x97AB writes 12,2 W, CALL 1,
  CALL 2 (a step: 11,2), PICTURE 130: the original's pages show "12,2 W" (`kl1` k29, `kl2` k31; opx.where 11,2), ours showed
  11,2 W. Talonius' Pools ShowPicture and EclMoveForward (read only) draw no place line; content/pools/ecl.json
  `picture_keeps_place` (ecl_vm.gd: a PICTURE other than 255 is no redraw, so main.gd's `_stale_view` keeps the square);
  after: `o_kl1b` k29 equal. The share (k13): EACH CHARACTER RECEIVES 8658 in the original, 8591 in ours then; **equal
  now** (Combat 260, §7.53).
- **Mulmaster's arena** (ECL1.26 0x8BFE; main 322's `H_ar3` with HP 255 as `sv/H_arhp`): the rounds are the script's
  RANDOM ([00A6] = 1 + RANDOM 2 + [00A1] bit 0), so the original's [00A6] poked to 1 and ours given `GBR_ROLLS` 0 first
  (ours keeps the low cells apart from `mem=`); `ar5` (NO) and `ar8` (YES): the BLACK DRAGONs' fight, THE PARTY HAS WON.
  and the share (1291), THE CROWD ROARS ITS APPROVAL! ... WILL YOU COME? (the beholder's frames in phase or not), NO's 'YOU
  SHALL ANSWER FOR YOUR INSULTING WAYS!', its fight (an ELDER ORB, five SWORDSMEN), the loot, JEERS FROM THE CROWD ...; YES's
  HE LEADS YOU DOWN INTO THE EARTH. and Arcam's cave at 0,0 E (THE LADDER YOU CAME DOWN IS DRAWN UP ...) **equal**. Lab
  notes: in three runs of seven the original found a DAGGER after the first round (a QUICK member's throw before the poke:
  poke at once, `Enter sleep1 foesz=*`); ours with every roll 0 met ECL1.36's wandering SERVANTS OF EVIL at the arrival
  (`ar8`; with 0 then 99s, `o_ar8b`, equal).
- **The Beholder's medusas** (ECL1.36, `sv/H_medudoor`; `md2`: `m Up sleep3 foesz=* winq6 sleep2 Enter sleep2 t sleep2 e
  sleep2 e sleep2 n sleep3` and Enters): four MEDUSAs, a BANITE CLERIC and a BEHOLDER; the share, the loot, the
  leave-treasure question and the walking screen at 21:02 **equal** but the dice: the original's TOMAS fell to a gaze
  before the first menu (in an earlier probe a MEDUSA was stoned instead), so its share went over five, 4556 (22780),
  ours over six, 3797 (22782).
- **Moander's heart: the magnetic golems** (ECL1.53 0x85FF via ECL1.55's menu; the Player's `p222_magdoor` at 8,3 N with HP 255
  as `sv/H_mag`; `mg4`: `m Right Up sleep3`, Enters through the tuning fork's YES, `Enter sleep1 foesz=* winq6`, the loot
  and the leave-treasure question): IRON GOLEMS SPRING FROM THE WALLS ..., DO YOU USE THE TUNING FORK? YES, the ping (YOUR
  EARS RING. or ANOTHER PING COMES FROM THE DISTANCE.: the script's dice, one each in two runs), YOU RUSH FORWARD TO
  RETRIEVE YOUR WEAPONS. and DAMAGE's pages, YOU PRY THEM LOOSE ..., six IRON GOLEMs and four LG IRON GOLEMs, the share,
  TAKE's list, the leave-treasure question, YOUR WEAPONS ARE NOW MAGNETIC. and the walk on to 3,3 W **equal** but the dice
  (the hits, 6-10 a member; the golem's frame at the PRESS pages; KELVAN's AC after the fight in one of ours' two runs,
  -5: the member whose QUICK turn ends the poked fight readies another weapon).

**7.47 Dark Phlan: Cadorna's ritual and planning room, the wedding's fights, the monument (main chat 332; lab only,
`GBR_GAME=pools`).** Lab `data/g332` (331's tools as 332; ours from `data/r306/p` refreshed). Lab copies of the Player's
`p231_inn3` with HP 255 (`g332/hp255.py`, then `mksv.py`), each paired frame for frame (`source runpair.sh; run ...`):
- **Cadorna's ritual** (event 21, ECL1.64 0x9903; `sv/H_rit` at 3,12 S; `rit2`-`rit4`: `m Up sleep2 Enter sleep2 Enter
  sleep4 foesz=* winq6 sleep2 Enter sleep2 t sleep2 e sleep2 e sleep2 n sleep3` then `y` or `n`): CADORNA IS UNDERGOING AN
  ELABORATE RITUAL ..., 'CURSE YOUR ILLBEGOTTEN SOULS! ...', the Banites' fight, the share (15838), TAKE's list (STAFF
  SLING, FLAIL, BANDED MAIL), the leave-treasure question, DO YOU PLUNDER THE TEMPLE?, YES's pile (THE PARTY HAS FOUND
  TREASURE, the coins' 13016 each, TAKE: MONEY ITEMS EXIT, the question again), NO's walk on **equal in every frame** but
  the first fight screen in one run of three (dice).
- **Cadorna's planning room** (event 16, 0x8FE9; `sv/H_pln` at 7,9 N; `pl1`, `pl2`): YOU BURST IN ON CADORNA MAKING PLANS
  ..., the guards' fight, the share **equal** but the first fight screen; then **fixed, menus: Pools leaves REST and FIX
  out of the camp menu, and REST out of MAGIC's, where every rest is interrupted.** ENCAMP after the fight: the original
  SAVE VIEW MAGIC ALTER EXIT and MAGIC's CAST MEMORIZE SCRIBE DISPLAY EXIT (`pl1` k17, `pl2` k15-k17: a second look), ours
  SAVE VIEW MAGIC REST ALTER FIX EXIT. ECL1.64's rest script writes period 1 and 100% off the inn's squares (events 2, 3);
  Talonius' Pools camp.pas CampMainMenu and CampMagicMenu (read only) skip those words when the chance is 100 and the
  period 1 (Curse's and Silver's camp menus don't). content/pools/game.json `camp_rest.hide_sure_rest` (camp_screen.gd
  `_rest_shut`); after: `pl2` equal but the campfire's frame (the picture's phase).
- **The wedding** (events 17-18; main 322's `H_dG` with HP 255 as `sv/H_wedhp`; `wd2` YES, `wd3` NO): YES's GOTHMENES
  BELLOWS ..., CADORNA'S BLOODLESS EYES ..., the fight, the share, TAKE's list, the leave-treasure question, GIVE_EXP's
  CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, SASHA GRIPS YOUR ARM FERVENTLY ..., the purse (its pile, TAKE: ITEMS, the
  question), 'RETURN TO PHLAN WHEN THIS IS ALL DONE ...' and the walk on; NO's ring of powerlessness, THE CROWD QUICKLY
  BREAKS UP ..., the fight, the share, TAKE's list and the walk on **equal** but PICTURE 142's phase (§7.31) and the first
  fight screen.
- **The monument** (event 6, 0x89D5; `sv/H_mon` at 3,4 E; `mn1`): DO YOU STOP THEIR WORK? YES, the fight, the share,
  CONGRATULATIONS ... (GIVE_EXP 200) and the walk on **equal** but the first fight screen.
Not yet in Dark Phlan: the escort's, the park's and the mausoleum's fights (no pages after them but the loot).

**7.48 Kuto's gate after the dragons, the Temple of Tyr's braziers, the Testing Ground's tests (main chat 332; lab only,
`GBR_GAME=pools`).** Lab `data/g332`; lab copies with HP 255; the original first (`prun324.sh`), ours after
(`oursonly.sh <tag> <save>`, the same keys):
- **Kuto's gate** (ECL1.16 0x854C; the Player's `p225_realm` as `sv/H_kuto`; `ku1`: `Enter Up Enter Enter y`, the
  dragons' fight by `foesz=* winq6`, the loot, then Enters): DRAGONS DESCEND ..., the fight, the share, TAKE's list, the
  leave-treasure question, YOU MAKE IT THROUGH KUTO'S GATE., A WARRIOR RUSHES UP TO YOU. 'IF YOU PLEASE, SHAL SENDS HER
  GREETINGS ...' and the walk on at 0,5 E **equal** but the overland's river phase (k01-k07) and the first fight screen.
- **The braziers** (ECL1.50 0x8981; the Player's `p167g_tyr_freed` with [017D] 13 and [0188] 0-3 as `sv/H_b0`-`H_b3`, one
  at each brazier, and `H_b4` with 8,7's lit; `b0`-`b4`: `m Up sleep2 Enter sleep2 s sleep2 Enter` and Left): AN UNLIT,
  IRON BRAZIER ..., WHAT DO YOU DO? LIGHT BRAZIER SEARCH NOTHING, SEARCH's two window texts (the crater from the south
  pair, Priam's army from the north pair), the four lightings' pages in turn (THE SPIRIT FLAME ..., THE BRAZIER ERUPTS
  ..., THE THIRD BRAZIER IGNITES., THE FOURTH AND FINAL BRAZIER IS LIT.) and THE LIGHT OF JUSTICE BURNS BRIGHT ...
  **equal** (b4's SEARCH word above the mini-map is P78's QoL).
- **The Testing Ground's tests** (ECL1.81; the Player's `p176q_mages_won` as `sv/H_rd` (8,4 W), `H_ht` (4,5 S, [01FA] 31),
  `H_elf` (4,11 S, 63), `H_tp` (5,14 E, 127); `p176r_test_passed` as `H_dz` (8,10 N); `p177_ward_door` as `H_wd` (8,8 W)):
  the riddle (`rd3`: two pages, the typed answer, CAT's LAUGHTER FREEZES YOUR BONES. 'THINK HARDER.', the riddle again,
  BANE's 'WELL DONE ...' and the experience), the wall of heat (`ht1` YES twice: DAMAGE's two pages, the second with
  PRESS <ENTER>/<RETURN> TO CONTINUE, YOU PRESS ON ..., the experience; `ht2` NO: the party put back and the driders'
  fight), the young elf (`el1` APPROACH: AS DENNIA EMBRACES HER SON ...; `el2` TALK; the driders' fight), YOU HAVE PASSED
  THE TEST! (`tp1`: the amulet, the pile, TAKE: MONEY ITEMS EXIT), YOU LOOK ABOUT, DAZED., journal 37, HELP and DON'T HELP
  (`dz1`, `dz2`: GUARDS APPEAR., the fight, the pile, DENNIA IS REUNITED WITH HER SON ..., THE ROOM IS IN A SHAMBLES.)
  and the ward (`wr2`: DO YOU PICK IT UP? YES, SHEST HIMSELF HAS COME., the fight, the experience, YOU NOW HOLD THE WARD
  OF SAFE PASSAGE ...) **equal** but the first fight screens and, in the original's piles, a DAGGER last (the NPC
  STORM's throw before the lab's poke, as §7.46's HAMMER). Lab notes: the ward's first runs `wd1`/`wd2` reused the
  wedding's tags, so `o_wd1`/`o_wd2` now hold a mix (the wedding's results were read before); `wr2` is the ward's.

**7.49 Vala's cave: the breach's set fight in both (Combat 259, 2026-12-28; lab only, `GBR_GAME=pools`).** The Lead's
04:02 queue, item 2 (completion row 5). Lab `combat_lab/combat259/pd` (Combat 258's prun.sh / shots.py on combat252's
pdlab, :85, plus a `cells` key: DS:0x9EF5; ours.sh over a copy of the lane's worktree with GBR_FIELDLOG, :86; cmpp.py:
the original's 640x400 against ours at 320x200). From the Player's `pools-route/H_p166r_breach_door_trained_buffed`
(13,8 E), the same keys in both: MOVE, Up onto 14,8: VAASAN WARRIORS AND ELEMENTALS HAVE BROKEN THROUGH ..., DO YOU USE
THE STAVES ...? YES, the staves' and Vala's four pages, THE VAASANS WHO MADE IT THROUGH ATTACK!; the fight (12 Vaasan
warriors, 7 mages, 8 great basilisks): **all 35 figures' cells equal**; the first figure differs (initiative dice:
GARRET here, HALDOR in ours). Won by `foesz=*` (ours `foes`): EACH CHARACTER RECEIVES 19816, the treasure menu, TAKE's
list (the mages' QUARTER STAFF, ROBE, BRACERS, CLOAK twice; ITEMS : TAKE NEXT EXIT), Esc, THERE IS STILL TREASURE LEFT
... NO, YOU DOUBT THE VAASANS WILL ATTEMPT ANOTHER INVASION ..., CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, the walk:
**every frame 0 px** but ours' mini-map box (pages k01-k09, k23-k27).
- **Fixed: the share's 10% for a paladin and a ranger, and a cleric's at WIS 15** (game.json xp_bonus_paladin_ranger,
  xp_bonus_cleric_over 14, as Silver's; party_member.gd gain_experience). KELVAN (a ranger, STR, INT, WIS 18) went
  2129127 -> 2150924 on VIEW in the original (+21797 = 19816 + 1981), ours +19816 (`out/d_*` k18 against `o_d` k18,
  69 px on the number); after the fix 0 px (`o_e`). Second look: Talonius' Pools postcbt.pas AwardExperience (read only),
  the paladin's and ranger's rule as Curse's, the cleric's `> 14`.
- **The giants at the door** (from `H_p166a_vala_entrance`, 0,8 E; MOVE, Up onto 1,8): 'YOU COME TO SEE SILVER LADY?'
  NO: THE GIANTS BRANDISH THEIR CLUBS. THEY ATTACK! (4 hill giants, 10 great basilisks in reserve): 20 of 20 cells
  equal, the won page 0 px, no treasure, the walk on (ours' mini-map box apart). **The hill giants at 3,8** (event 2;
  YES at 1,8, then Up, Up): 'YOU NOT WEAR SILVER LADY'S SIGN ...' BLUFF ATTACK RETREAT PAY OFF; ATTACK (0x9975: RANDOM
  6 + 3 hill giants, the fight at once): the fight's first frame 0 px; the count is the dice (3, 4, 5, 6, 7 in seven
  boots), so ours was set by `seed=` (seed 2: 5): **the giants' cells equal for 4, 5 and the first six of 7** (`out/m_*`,
  `q2_*`, `p1_*` against `o_s2`, `o_k`); the won page EACH CHARACTER RECEIVES 2256 a giant / 6. Left: the reserve
  basilisks' cells (status 9, off the field until summoned) differ in order (here 29,12 / 31,14 / 29,12 / 31,14 ...;
  ours 29,12 / 29,12 / 30,12 ...): only seen if they gate in.
- **On east along row 8, chained in both** (ours `seed=2`): GIANTS BLOCK YOUR WAY. 'YOU NOT BELONG HERE.' at 9,8 (event 6),
  ATTACK, the same 0x9975 fight; THE ROOM IS A HIVE OF GIANTS ... 'THE VAASANS!' at 11,8 (event 7, 11 hill giants):
  **27 of 27 cells equal** (the reserve's too), its first frame and the won page 0 px (`out/t_*`, `u_*` against `o_t`,
  `o_u`).
- **VAASANS AND DROW ARE LAYING PLANS FOR AN ALLIANCE. THEY ATTACK!** at 6,5 (event 11, after 3,8's fight; north from
  6,8): 5 Vaasan warriors, 3 drow wizards (the basilisks in reserve): **24 of 24 cells equal**, the won page, VIEW TAKE
  POOL EXIT, TAKE's list (HELM, LONG SWORD, CLOAK, CHAIN MAIL twice), Esc, the question, NO, the walk: 0 px but the
  mini-map (`out/w_*`, `o_w`). In the fight's first frame (k29) three figures are drawn mirrored against ours (KELVAN
  at 27,13, the Vaasans at 27,12 and 26,12; each cell 0 px against ours mirrored): **the dice, not a kept facing**
  (Combat 260, lab `combat259/pd`): the same walk three times more (`out/x1_*`, `x2_*`, `x3_*`, a burst from the fight's
  first key): x1's first menu 0 px against ours (HALDOR first, no foe before him); x2's first menu NESSA's; in x3 a
  drow wizard casts Ice Storm before the first party menu (b29_05-b29_14) and HALDOR's menu shows 51 of 75. So foes on
  an earlier initiative act before the first menu, and an attack turns both figures (Talonius' Pools cbtacts.pas
  MakeAttack, read only; ours combat.gd's turn to the target): no change.
- **The converging giants at 6,8** (event 5, Combat 260; lab `combat259/pd`, `out/cv*`, `o_cv*`; keys in
  `combat260/cv_keys.txt`): after 3,8's fight the first step onto 6,8 only counts [01AF] down; off and back on: GIANTS
  CONVERGE ON YOU FROM ALL SIDES. 'THE SILVER LADY WANTS THE VAASANS KILLED!' THEY ATTACK! (8 hill giants from four
  ways, the basilisks in reserve): **24 of 24 cells equal**, the first frame (k28) and the won page (EACH CHARACTER
  RECEIVES 3008, k33) 0 px; ONE OF THE GIANTS IS STILL BARELY ALIVE. KILL IT (YOU QUIETLY DISPATCH THE GIANT.), MAKE IT
  TALK (the four magical items) and LEAVE: 0 px but ours' mini-map. Two other boots' first frames differ by the dice
  (KELVAN first; a giant moved before the first menu).
- **The giants over the rock at 9,0** (event 4; w's walk on from 6,5, `out/rk_*`, `o_rk`, `combat260/rk_keys.txt`):
  GIANTS ARE FIGHTING OVER A ROCK ... DO YOU TRY TO TAKE THE ROCK? YES, 'NO! OURS!' THEY ATTACK!: 3 hill giants and a
  basilisk in reserve, **4 of 4 cells equal**, the first frame (k71) and the won page (k76) 0 px, THE ROCK IS LACED
  WITH VEINS OF GOLD ..., CONGRATULATIONS THE PARTY GAINS EXPERIENCE! and the walk 0 px but the mini-map. NO not walked.
- (Ours' THE PARTY WINS. is a timed pause: a shot or a key inside it on a busy PC puts ours a page behind; `wing6` in
  ours' keys waits it out.)
- **From 6,8 after the converging giants, south** (`combat260/el_keys.txt`, `co_keys.txt`, `sa_keys.txt`):
  ELEMENTALS MATERIALIZE IN FRONT OF A MAGE. ... at 14,15 (event 22; 4 fire elementals, 5 basilisks in reserve):
  **15 of 15 cells equal**, the first frame and the won page 0 px (the arrival page: the PIC's animation phase).
  COFFINS IN THIS ROOM HAVE BEEN BROKEN INTO ... at 4,12 (event 10, entered facing W: [0011] is the facing): YES, THE
  PARTY HAS FOUND TREASURE EACH CHARACTER RECEIVES 9600, VIEW TAKE POOL SHARE EXIT, Esc, the question, NO, the
  LINDENWOOD staff, CONGRATULATIONS ..., THE DEAD RISE AGAINST YOU! (7 wraiths, 17 skeletons, a lich, 10 basilisks in
  reserve): every page and the won page 0 px but the mini-map; **40 of 40 read cells equal** but one skeleton at 31,15
  for 34,18, moved before the first menu (HALDOR next to it at 71 of 75; foes first by the dice). A MASSIVE SARCOPHAGUS
  ... VAMPIRES EMERGE. at 1,11 (event 19; 6 vampires, 3 vampire mages, 2 vampire thieves): the first frame, the won
  page, the treasure menu 0 px; two vampires a step off ours in the first boot (one beside GARRET), **all 27 cells equal
  in a second boot** (`out/sa2_*`, read at the first menu and 3 s later). KELVAN's experience on VIEW 376 short of ours:
  the dice of 3,8 (4 giants in that boot, 1504 each, ours' seed 5, 1880).
- **North of the rock** (`combat260/cr_keys.txt`, `b2_keys.txt`): THE DOOR TO THE EAST BURSTS OPEN ... at 10,2 (event
  23: a page, no fight of its own); A JEWELED CRUCIBLE ... THE TYRANT'S FLAME IS OURS! at 11,4 (event 12; 6 fire
  elementals): **22 of 22 cells equal**, the won page, DO YOU TAKE THE CRUCIBLE? YES and its pages 0 px but the mini-map
  (the arrival page: the PIC's phase; the first figure the dice); VAASAN WARRIORS STREAM THROUGH A BREAK IN THE WALL.
  at 14,1 (event 16; 5 Vaasan warriors, 3 mages): **24 of 24 cells equal**, the first frame, the won page, TAKE's list
  (the warriors' cloaks, chain mail, helms, long swords), the question and NO 0 px but NESSA's HP (52: hit before the
  first menu in the original's boot).
- **By SEARCH** (`oak_keys.txt`, `aw_keys.txt`; [0019] is SEARCH, set from the menu, then MOVE): with SEARCH on, the
  oak roots' code runs from 7,14 too (event 13 falls into it): YOU FIND THE OAKROOT STAFF. DO YOU TAKE THE STAFF? YES,
  YOU SECURE ..., CONGRATULATIONS ..., SUDDENLY, THE ROCKS AROUND YOU COME ALIVE. (5 earth elementals): **21 of 21
  cells equal**, the first frame and the won page 0 px. YOU DISTURB A HOST OF MONSTERS WITH YOUR PROBING. at 1,0
  (event 18; 8 spectres, 26 skeletons, from the south and west): the won page 0 px; **50 of 50 cells equal in a second
  boot** (`out/aw2_*`, read at the first menu and 3 s later; the first boot's four differing cells were foes moving
  before the first menu). The cell read now takes 72 entries (shots.py; 40 cut the table). The walk with SEARCH on:
  ours puts SEARCH on the row above the place line beside its mini-map (known: P78).
Left in Vala's cave: the digging's ghosts and worms (event 0: after 25 steps a d99 of 5 or less, at most four times;
not set up), the chests' sack of loot at 3,14 (event 20, SEARCH: a treasure, no fight).

### 7.50 The Fire Giant Cave's rolled squares, the Steading's shaman, vault and dragons (main 332)

Lab copies (`~/gbr/lab/data/g332/sv`, `hp255.py` then `mksv.py`; pdlab against ours from `data/r306/p`):

- **The skull** (ECL1.32; `sv/H_sk` at 8,15 E; `sk1`: YES, the pick-up, THROW IT AWAY; `sk2`: PUT IT ON): YOU SEE A
  CRUSHED SKULL ON THE FLOOR ..., DO YOU WANT TO STOP AND COLLECT YOUR THOUGHTS?, the ring in the skull, THE RING BEGINS
  TO GLOW ... WHAT DO YOU DO? PUT IT ON EXAMINE IT THROW IT AWAY, THROW's BRILLIANT SHARDS OF LIGHT ... THE ENCHANTMENT IS
  SHATTERED. and PUT IT ON's THE RING SLIPS FROM YOUR HAND ... SHIMMERING HAZE. **equal**.
- **The coruscating light** (`H_cl` at 15,7; `cl1`): YOU FEEL FAINT AS A CORUSCATING LIGHT FILLS THE AIR., SUDDENLY, YOU
  FIND YOURSELF IN A DIFFERENT CORRIDOR. and the square it puts the party on **equal**.
- **The spinning floor** (`H_sp` at 6,2; `sp1`, ours with `GBR_ROLLS=1` then 99s for the original's facing roll): YOU ARE
  DIZZIED AS THE FLOOR SPINS BENEATH YOU. and the new facing **equal**.
- **The shaman** (ECL1.21; `H_sham` at 12,1 E; `sh1`: the page, DAMAGE on all six, the fight won by `foesz=* winq6`):
  THE AIR CRACKLES ... COMPLETES A SPELL., then the six hits. **Two differences, fixed (display):** the third hit doesn't
  fit the box's last row, so the original's DAMAGE prints PRESS <ENTER>/<RETURN> TO CONTINUE in white (not lit, unlike a
  page's usual prompt), clears the box and starts the next page at column 1 with the message's two leading spaces
  (`  KELVAN IS HIT FOR 14 POINTS OF`); ours lit the prompt and dropped the spaces (Talonius' Pools eclmenu.pas
  EclInflictDamage, read only: the overflow pause and the message's spaces). content/pools/ecl.json rules
  `damage_page_plain` and `damage_page_indent`; scripts/ecl_vm.gd `press_plain`, `_box_page(plain)`; scripts/main.gd's
  press24 branch. Lab: `data/r306/dmg332.py` adds `GBR_DMG=<n>` to the lab copy (every DAMAGE die total n) so ours' hits
  match the original's 14s; with it `sh1` is equal after the fix (k04, k06) and `ht1`'s two DAMAGE pages stay equal.
- **The shaman's vault** (`H_vlt2` at 11,0 E with [0115] bit 16 cleared; `vl2`): YOU HAVE FOUND THE SHAMANS VAULT., the
  pile, TAKE: MONEY ITEMS EXIT, the leave question, the TIN BOX's page and journal 52 **equal**.
- **The dragons** (`H_dg` at 3,3 N; `dg3`: up to 3,2's glower page, the fight won, the pile's VIEW TAKE POOL SHARE EXIT,
  TAKE, WANT TO GO BACK AND CLAIM IT? NO, the walk on) **equal** but the first fight screen (k04: the dice); the
  antechamber (`H_ante` at 10,1 E; `an2`: east onto 11,1, DRAGONS REAR UP IN DEFENSE AND THE ANTECHAMBER SHAKES TO THEIR
  ROARS. THEY ATTACK!, the fight won, no treasure (EXIT only), then camp) **equal** but the first fight screen and the
  camp picture's campfire phase (k15-k19, 8 cells).

### 7.51 Limbo's later arrivals (main 332)

ECL1.18's init branches on the area left ([00E7], copied from [0016]) and on Elminster's two report bytes ([00E8],
[00E9]). A save loaded in Limbo starts at the walk in the original (the init's arrival doesn't run), so each pair walks
through the way out of an area, from the Player's saves (`hp255.py`, `mksv.py`; `~/gbr/lab/data/g332/sv`):

- **The Aerie's gateway** (ECL1.33 event 17 at 7,0, entered west; `H_g33x` from `p169zc_before_gate` at 8,0 W; `lp1`):
  A GATEWAY OF SHIMMERING LIGHT ... DO YOU STEP THROUGH?, YOU STEP FROM THE POOL ONTO SOLID GROUND ... A SMALL ISLAND OF
  MATTER IN LIMBO., the boulder, 'WHILE YE WERE GONE ...' HE TELLS YOU., journal 3, Elminster's magic, the pile (VIEW
  TAKE POOL EXIT, the leave question), DRACOLICHES! and 'HOW MAY I HELP?' **equal**.
- **Thorne's gate** (ECL1.34 event 30 at 0,13 W; `H_g34` from `p170w_gate`; `lt2`): DO YOU GO THROUGH THE GATE?,
  TRAVELING BACK THROUGH THE GATE, YOU ARRIVE AT ..., the HORN OF DOOM pages and journal 47 **equal**; again with the
  horn reported (`H_g34r`, [00E9] 1; `lt3`): 'WELCOME BACK TO LIMBO!' **equal**.
- **Kalistes' portal** (ECL1.69 event 24 at 8,4 N; `H_g69` from `p174s_end`; `lk3`): THE PORTAL TO KALISTES REALM
  BECKONS ..., YOU ARRIVE AT ... (no TRAVELING BACK: 69 isn't one of the four gates), the drow's RATTLING, journal 17,
  the drow items' warning **equal**.
- **The Web Dimension's Black Pool** (ECL1.83 at 8,4 N; `H_g83` from `p193_site0`; `lw4`): YOU STAND BEFORE THE BLACK
  POOL ..., THE CRYSTAL RING!, journal 82 **equal**; without the ring (`H_g83n`, [0208] 0; `lw5`): A GOOD ATTEMPT!
  **equal**.
- **Moander's gate** (ECL1.52 event 10 at 7,10 S; `H_g52` from `p225_dep`; `lm2`): DO YOU STEP THROUGH THE GATE?, THE
  TALISMAN OF BANE!, journal 41 **equal**.
- **Moander's vessel** (ECL1.67 event 7 at 13,9 N; `H_g67` from `p207_marcus`; `lv3`, 79 frames): SICK AWE, journal 4,
  the vile flood, the vessel's reel, Shal's JUMP WAIT (JUMP), ECL1.75's cutscene (the cup, the tower's ruin, Shal's
  account of Moander and Tanetal, the ichor's ebb, the Pool of Darkness), then Limbo: Shal and Elminster's exchange,
  FAREWELL, 'PLEASE ACCEPT THIS.' and the pile **equal** (WITH A FLOURISH and the rope's page after the pile not reached:
  the keys ran out in the pile's VIEW).
- **The Pool of Darkness after the Beholder** (ECL1.38; `H_g38` from `p229_pooldoor`; `lb2`): A POOL OF DARKNESS IS
  REVEALED ..., I CHOSE WELL ... THE FINAL ENGAGEMENT! **equal**; with the ring missing (`H_g38r`; `lb3`): WELL DONE
  AGAINST THE ORBS ... THE CRYSTAL RING. I SUGGEST YOU FIND IT ...; both missing (`H_g38b`; `lb4`): ... THE CRYSTAL RING
  AND THE HORN OF DOOM.' ... THESE ITEMS ... **equal**.

In every pair the first one or two pages differ only in the animated pictures (the gateway's swirl, PIC 139; Limbo's
waterfall, PIC 133): the original's cycle phase, as the river's. Not walked: Elminster's I WAS HOPING THAT YE WOULD BRING
THE LASS SHAL (the vessel without Shal) and 'YE ARE BACK ...' (an area outside the list). Lab notes: the Aerie's
event 17 is ON_GOTO's 18th entry (event e is entry e+1); a mksv copy that faces the event's direction checks [0011].

### 7.52 Limbo: 'YE ARE BACK ...' and the way without Shal (main 333)

- **'YE ARE BACK ...'** (ECL1.18 0x921B: any way in but the eight the init names, here Dark Phlan's dimensional gate,
  [00E7] 64, with the horn [0152] 255 and the ring [0208] 1 not both held; lab copies of main 315's
  `H_p230_arrwon`: `g333/sv/H_dpr` ring 0, `H_dph` horn 0, `H_dpb` both; `g333/yab333.sh`, tags `dpr`, `dph`, `dpb`):
  THE DIMENSIONAL GATE ... YES, TRAVELING BACK THROUGH THE GATE, ..., ELMINSTER NOTICES ..., 'YE ARE BACK...AS I
  THOUGHT YE MIGHT. YE STILL NEED, I THINK, THE CRYSTAL RING. / THE HORN OF DOOM. / THE CRYSTAL RING AND THE HORN OF
  DOOM.' I SUGGEST YOU FIND IT / THESE ITEMS BEFORE VENTURING FORWARD., 'HOW MAY I HELP?' and the camp's HEAL **equal**
  (*seen*, 3 runs; the gate picture's cycle phase only, as §7.11).
- **'I WAS HOPING THAT YE WOULD BRING THE LASS SHAL WITH YE.'** (0x8E4F, from the vessel's cutscene ECL1.75 when
  FIND_NPC "SHAL" finds no one): not reachable from the Player's saves. ECL1.75 adds Shal again (NPC_ADD 116 at
  0x814F) whenever [0250] is 1, and the vessel's event in 1.67 doesn't start without it (`H_g67p`, [0250] 0: THE PARTY
  MAKES CAMP ... after the flood page, in both); a renamed Shal (`H_g67n`) is replaced by the new one (`lvn`, equal to
  §7.51's `lv3` but two capture artefacts). The only way is a full party: the NPC add does nothing at 8 members
  (Talonius' saveload.pas AddCreatureToParty, read only). Not walked (a lab party of eight would need two added
  records); ours' join refuses at 8 as well (main.gd `_add_npcs`, *code*), so the page would follow the same way.
- **Thorne's lair after the fight** (row 10; ECL1.34 0x9050-0x9577; the Player's `H_p170t_thorne_buffed` at 4,6 S, HP 255
  as `g333/sv/H_th`; tags `th1`, `th2`; the original won by `foesz=*` and `winq7`): THORNE STANDS AMIDST HIS HORDE ...,
  'BEGONE! ...' YES, FIRE BELCHES ..., the fight, CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, THORNE LIES SMOLDERING ...,
  'I AM GAH-ISEN ...', journal 34, 'THE HORN OF DOOM, AS IT IS NOW CALLED ...', NEAR THE BACK WALL ..., RAIZEL MOVES TO
  THORNE'S HORDE ..., RAIZEL FILLS EVERY POCKET ... (she leaves the party in both), the walk at 4,7 S 23:56 **equal**
  (*seen*, two runs; the fight's own frame and the ki-rin picture's twinkle only).
- **Kalistes' Parlor: the egg room, Kalistes' fight and the drow slave** (row 18; ECL1.82 at 2,6 from 3,6 W, then
  ECL1.84's pages by [0212]; the Player's `H_p190_orderdoor`, HP 255 as `g333/sv/H_od`; tags `ka1`-`ka3`, `ka4` the
  original alone): OBLONG, GELATINOUS EGGS ... DESTROY, CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, NO EGG REMAINS
  WHOLE ..., THE COMMOTION BRINGS SOMEONE ... 'HOW DARE YOU?', the fight (Kalistes and her court) won, the pile (VIEW
  TAKE POOL EXIT, the leave question), YOU HAVE IT! THE RING! ... (ECL1.84, the ring's picture kept across the NEW_ECL),
  'CONGRATULATIONS.' ... THE SLAVE ..., journal 40, 'GIVE ME THE RING. NOW. ...' and the slave's fight opening **equal**
  but one frame: **at 'GIVE ME THE RING' the original shows the plain view, ours picture 44** (0x9B78's SPRITE_START
  255, 0, 44 just before NEW_ECL 84; seen in two runs; the next page, 0x9B8B's same START after NEW_ECL 82, shows it in
  both). Not fixed (the rule not found; known-differences). `ka1`'s HALDOR came out of the fight with his DAGGER
  readied in ours (the fight's own dice: `ka2` kept the sword in both). The slave's fight itself is Combat's.
- **The Aerie's dracoliches** (row 9; ECL1.33 0x8C0B-0x8CF1; the Player's `H_p169za_dracolich_buffed` at 8,2 N, HP 255
  as `g333/sv/H_dl`; tags `dl1`-`dl3`): MODTHRYTH STANDS BESIDE DRACOLICHES ..., HE POINTS HIS TWISTED STAFF ..., the
  fight won, the spoils' pile (VIEW TAKE POOL EXIT, THERE IS STILL TREASURE LEFT ... NO), IN THE CORNERS ... THE MANY
  OFFERINGS MADE TO THE DRACOLICH., its pile (VIEW TAKE POOL SHARE EXIT, VIEW's sheet and items) **equal** (three runs;
  the fight's own frame only). YOU NOTICE A SHIMMERING LIGHT ... after the second pile not reached (the keys).

**7.53 Taydome's Keep: the fights (Combat 260, 2026-12-28; lab only, `GBR_GAME=pools`).** From main 321's lab saves
(`~/gbr/lab/data/g321/sv`, read only) and main 331's `H_kLhp`; the original in pdlab (`combat260/prun.sh`, the cells table
DS:0x9EF5 and every figure's xpAward read at the first menu, then `foesz=*` and a QUICK win), ours over a copy of the
worktree (`combat260/ours.sh`; keys `combat260/t*_keys.txt`, `kl_keys.txt`), the cells compared by `cmpcells.py`:
- **The hall's giants** (`H_thar`, the stockade's YES, ATTACK at GIANTS SURROUND YOU ...): **29 of 29 cells equal**, the
  fight's first frame, the won page, THE PARTY HAS FOUND TREASURE and the menu 0 px (main 321's first frame on an OGRE's
  turn was the dice); the menu pages before it differ only in the mini-map's box.
- **The drow round the corner** (`H_kM`, 10,3): the foes' cells all equal; HALDOR downed by a spell before the first menu
  (status 4) lies as a body at 23,11 in both; the won page 0 px, the treasure pages but the HP.
- **The drow at 7,7** (`H_kG`, GREET): **23 of 23**, every page 0 px.
- **The giants at the table** (`H_kH`, NO, the page, the fight): 24 of 25 in two boots; the one, ogre 7, steps north
  before the first menu (29,8 in one boot, 31,8 in the other); ours' ogre 7 walks north and guards as well (seed 1);
  HALDOR's lying body drawn as the original's.
- **The dead guard's ogres** (a lab copy of `H_kG` moved to 6,10 W): **21 of 21**, every page 0 px.
- **Kimarr's appearance** (`H_kK`, 6,4): 19 of 22, different figures moved in each of two boots (the dice).
- **Kimarr's fight's share** (§7.46's open item; `H_kLhp`, `kl1` keys): **equal now**, 8658 in both (k14 0 px). The
  original's figures: five FIRE GNT MAGEs (4060) and five CLOUD GNT MAGEs (5760) counted, nine GREAT BASILISKs in
  reserve (status 9, not counted: Talonius' Pools postcbt.pas DetermineLootExp, read only); ours' pile 49100 + 300
  platinum x 2 + a gem 250 + five pluses x 400 = 51950 over six. In this boot HALDOR's AC was -5 after the fight (-8
  before; main 331's boot kept -8, as ours): a foe's turn before the poke, the dice.
No difference needing a code change.

**7.54 The Temple of Tyr after the ritual: two fights of block 54 (Combat 260, 2026-12-28; lab only, `GBR_GAME=pools`).**
From the Player's `H_p167e_tyr_ritual_done` (12,10 N), as §7.53 (`combat260/ea_keys.txt`, `va_keys.txt`; the walks by
`tools/lab/pathkeys.gd`, which gives main 314's `tya` walk to 10,10 too):
- **The earth elemental** (10,10, event 18, ECL1.54 0x92F1; one EARTH ELEMENTAL, xpAward 3930): **18 of 18 cells
  equal** (the reserve's size-0 entries with them); the won page and AS THE ELEMENTAL PIECES FALL ... EARTHEN BOWL.
  ... 'I HAVE SEEN THIS BOWL BEFORE ...' WHAT DO YOU DO? TAKE BOWL IGNORE, TAKEN. 0 px but the mini-map; the first
  frame's first actor GARRET in the original, KELVAN in ours (the dice).
- **The vault's creatures** (11,14, event 15's branch at 0x8A95: SLAVERING CREATURES ... 'FRESH MEAT!' THEY ATTACK!;
  five NEO OTYUGHs, 988 each): **15 of 15 cells equal**; the won page, A GHOST RISES FROM ITS MUTILATED BODY ...,
  the treasure's VIEW TAKE POOL EXIT, VIEW and ITEMS (POTION, CLERIC SCROLL 3 SPELLS, SILVER SHIELD) 0 px but the
  mini-map; the first actor NESSA in the original, KELVAN in ours (the dice).
In both the original's figure table holds nine GREAT BASILISKs at status 9 (inPlay 0) after the fight's own: a
reserve left from an earlier load, not placed and not counted (DetermineLootExp skips status 9). Left in block 54:
the temple plunder (0x853A, a TREASURE and a COMBAT with no monsters), 0x9147 (one of 107 and ten of 54), 0x9491
(43 by [00C0]), 0x97B4 and 0x9A7D (the patrol by [00BF]-[00C1]); block 50's (0x9045's twelve of 87, three of 81,
two of 82 and one of 63; 0x93CC's one of 108 and six of 52; 0x9D33; 0x9D3B's five of 126).
No difference needing a code change.

### 7.55 A picture across a NEW_ECL holds its frame (main 334)

- **Kalistes' Parlor's 'GIVE ME THE RING ...'** (row 18; ECL1.82 0x9B78 SPRITE_START 255, 0, 44 right after journal
  40, then NEW_ECL 84, whose init prints the page and waits at PRESS BUTTON): the original shows PIC 44's **first
  frame**, the parlor's empty floor (main 333's "plain view": `g333/pd/ka3_H_od` and `ka4_H_od` k25-k26); after the
  Enter, NEW_ECL 82's same START at 0x9B8B and its WAIT_KEY turn the frames and the creature rises (k27). Ours turned
  them at both prompts. The rule (Talonius' Pools eclmenu.pas EclInit, read only): every NEW_ECL clears eclPicShown,
  the flag the PRESS and YES NO prompts animate by (ShowPicture and DisplayMonster set it), and frees the animation:
  the picture on screen stays on its frame. **Fixed** (ecl.json `new_ecl_stops_picture_turn`; main.gd `_pic_drawn`
  cleared at a NEW_ECL, set when a PIC is drawn): `g334 ka3` k25 0 px (was 108), k27 0, the ring's PICTURE 138 across
  the earlier NEW_ECL (k19) still 0. Regression run `qpy` (Moander's priestess, YES NO turns PIC 43): it turns; k02 hit
  another frame of it than 331's run (timing on a loaded PC; ours' frame is 331's `o_qpb` k04). k01's 32 px in both
  `ka3` runs: the lab's stale quick-save note on row 24 (r306/q.cfg, 1.5 s, slow start); k10 the fight's dice.

### 7.56 Kalistes' Temple: the pages after its fights (main 334)

From the Player's `p174_altar_door` and `p174_antidote_door`, HP 255 (`g334/sv/H_al`, `H_adh`), placed by mksv
(`H_al3` 4,2 W and `H_vd` 4,5 W, [009E] 0 for the first: no guards' roll); tags `al2`, `at3`, `vd2` (`g334`):
- **The guards' random fight** (ECL1.69 0x9CBE, event 0 once [009E] reaches 15: RANDOM 99 against 7, 13 with [009C]
  1; `al2`, from 4,2 by Down, Up, Right, Up to 3,3 W): GUARDS ATTACK! over PIC 35, the fight won, THE PARTY HAS WON ...
  5920, the pile **equal** (ours with the second step's roll at 0: `GBR_ROLLS=99,0,99...`; Down and Right only turn).
  After ours' QUICK fight HALDOR had his 2 JAVELINS readied, the original his SCIMITAR (VIEW, k19-k23; main 333's
  `ka1` the same with a DAGGER): the fight's, sent to Combat.
- **The altar** (0x8B72, 3,2): A DROW CANDIDATE STANDS BEFORE AN ALTAR ..., DO YOU TRY TO SAVE THE SLAVE? YES, the
  fight won (9582 each), the pile, THERE IS STILL TREASURE LEFT ... NO, YOU SEE TRANED UNTYING THE SLAVE. DO YOU ASK
  HER TO JOIN YOUR PARTY? YES, 'I DON'T MIND A RETURN ENGAGEMENT. THANKS.' (Traned joins), THE SLAVE THANKS YOU AND
  LEAVES., CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, 'A WORD OF ADVICE,' ... MARCUS' PEOPLE. **equal** (`at3`: 24
  frames, the fight's k06 only).
- **The vial** (0x8A4F by NEW_ECL 72 and back, 3,5): the room's page, journal 42, THE ATTENDANT DIPS A NEEDLE ... DO
  YOU TRY TO TAKE IT? YES, WHO ATTEMPTS TO STEAL THE VIAL? (HALDOR), YOU ARE SEEN! THE ATTENDANTS ATTACK!, the fight
  won (10971 each), the pile, THE VIAL IS YOURS. YOU RETREAT WITH YOUR SPOILS., back at 4,5 W **equal** (`vd2`: 28
  frames, the fight's k12 only). The sure-hand branch (a roll under the thief's skill) not run.

### 7.57 The Descent: the captive's and the legions' fights and the pages after (main 334)

From the Player's `p172s_legion_door2` and `p172s_legion_door`, HP 255 (`g334/sv/H_ld2`, `H_lg`; the first placed by
mksv at 9,4 N as `H_cap2`); tags `cp1`, `lg1` (`g334`):
- **The captive** (ECL1.35 0x9241, event 18 at 9,3, [0196] bit 2 clear and [018F] at most 1): the step goes straight
  into the fight (DROW CAPTAINS TUSSLE WITH A PRISONER! not up long enough for a shot in either), won (8666 each), the
  pile, THERE IS STILL TREASURE LEFT ... NO, YOU FREE THE CAPTIVE!, YOU MEET TRANED., journal 97, LET THE HALFLING
  JOIN THE PARTY? YES, TRANED in the list **equal** (18 frames, the fight's k02 only).
- **The legions** (event 20 at 3,9 from 2,9 E: [022D] 6 and NEW_ECL 41): the fight won (16114 each), the pile, the
  leave question, back at 3,9 E **equal** (18 frames, the fight's k02 only).
- The pens' door (`p172s_pens_door`, 11,10 E) didn't open with a step (left; event 14's YOU HEAR FAINT SHUFFLING. not
  reached).

### 7.58 Manshoon's Tower, level 2: the ambush and the adjutant (main 334)

From the Player's `p171n_L2_before_ambush` (13,10 N) and `p171o_L2_ambush_done` (13,9 N), HP 255 (`g334/sv/H_am`,
`H_ad`); tags `am1`, `ad1` (`g334`):
- **The ambush** (one step north): the fight won (7248 each), THE PARTY HAS FOUND NO TREASURE (no pile), the walk
  on with the place line's time alone (N 12:13) **equal** (18 frames, the fight's k02 only).
- **The adjutant** (two steps north): MANSHOON'S ADJUTANT RAVES, 'KILL THEM! BUT QUIETLY.' over the beholder's PIC,
  the fight won (5826 each), the pile, THERE IS STILL TREASURE LEFT ... NO, back on the walk **equal** (21 frames, the
  fight's k08 and k10 only).

### 7.59 Limbo: 'I WAS HOPING ... SHAL' with a party of eight, and Elminster's HEAL (main 334)

- **'ELMINSTER LOOKS THE PARTY OVER. 'I WAS HOPING THAT YE WOULD BRING THE LASS SHAL WITH YE.''** (ECL1.18 0x8E4F, by
  0x83A5 when FIND_NPC "SHAL" finds no one): a lab copy of main 333's `H_g67` (Moander's vessel, ECL1.67 13,9) with
  eight members and no Shal (`g334/sv/H_g67e`: CHRDATH7 and 8 copies of HALDOR and GARRET renamed HALDOX and GARREX,
  the PTY's count 8 and their names; Shal's record gone, so 1.75's NPC_ADD finds the party full). By `lv_keys.txt`
  (tag `lve`): the vessel's cutscene, Shal's pages (THE GUSH WILL END ..., SHE LAPSES INTO SILENCE.), THERE IS NOTHING
  TO DO BUT WAIT., the flood, REVEALING A POOL OF DARKNESS!, YOU ARRIVE AT ELMINSTER'S CAMP IN LIMBO., ELMINSTER NOTICES
  ..., I WAS HOPING ..., YOU EXPLAIN WHAT HAPPENED ..., 'WHAT YE STUDY ...', 'WITH MARCUS' TOWER GONE ...', 'HOW MAY I
  HELP?' **equal** (k01-k62; k42 and k44 the capture's one-pixel line, as main 333's `lvn`).
- **Elminster's HEAL** (the keys' Enters ran on into it): CURE BLINDNESS on HALDOR, HALDOR IS NOT BLIND. CAST CURE
  ANYWAY? YES NO (NO lit): **Enter takes NO** and goes back to the list with EXIT lit in the original (k64); ours held
  the question. Fixed (game.json menus `temple_yes_no_enter`, temple_screen.gd: Combat's file, a small change;
  Talonius' Pools temple.pas ConfirmCureAnyway and menucore.pas YesNoMenu / MenuHorizontal, read only). Then EXIT,
  VIEW: **the sheet opens with ITEMS lit** (k70, both runs; ours lit the second word): fixed (menus
  first_word_on_open `temple_view`; ViewCharMenu's selection 1). **Not fixed (Combat's):** the original's VIEW menu
  there is ITEMS DROP EXIT and its items menu READY DROP HALVE JOIN EXIT, ours ITEMS TRADE DROP EXIT and READY TRADE
  DROP HALVE JOIN SELL ID EXIT (k70-k76). SELL and ID: the reconstruction's viewchar.pas adds them only IN_SHOP with
  healerRequest not 1, and a Pools temple is a healer request (eclvm.pas EclCombat); TRADE: no rule found (it reads as
  shown for a PC with money; the pile's VIEW shows it, `al2` k19). Request to Combat; known-differences.

### 7.60 Myth Drannor: the narrow passage's ambush and the knights (main 334)

From the Player's `p195_j_md10_door` (13,14 E), HP 255 (`g334/sv/H_m10`); tag `m10b` (`g334`; ours with `GBR_DMG=8`):
THE PASSAGE AHEAD APPEARS NARROW AND UNSTEADY ... CONTINUE? YES, YOU DISLODGE A FEW ROCKS ... STRIKING NACACIA.,
NACACIA IS HIT FOR 8 POINTS OF DAMAGE., MONSTERS ARE WAITING IN AMBUSH. THEY ATTACK!, KNIGHTS RESPOND TO YOUR CALLS.,
the fight, THE PARTY HAS WON. ... 1570 ... NO TREASURE, the walk at 14,14 E **equal** but the place line's time (ours
lifts it above the coordinates beside the mini-map: known, the place line's width) and the fight. The fight's end
(Combat's): after `foesz=*` the original asked CONTINUE BATTLE? YES NO (the knights still up on the party's side; NO
then the won page), ours went to the won page at once (`o_m10b` k15-k19).

### 7.61 Two walks without a fight: the Beholder's hall gate and the palace's dragons (main 334)

- **The Cave of the Beholder's hall gate** (the Player's `p227_hallgate`, HP 255 as `g334/sv/H_hg`, 4,5 E; tag `hg1`):
  YOU HEAR MANY TROOPS MUSTERING BEYOND THE ARCHES., ALONG WITH A PERSONAL GUARD OF MARGOYLES, THERE ARE 2 TEAMS OF
  MERCENARIES IN THE GREAT CHAMBER! at 5,5 E and again at 6,5 E **equal** (the great chamber's fight not reached).
- **The palace's dragons** (`p232_dragbuff`, as `H_dgb`, 5,6 S; tag `dg0`): DRAGONS CROUCH IN A CIRCLE ABOUT YOU.,
  THEY WAIT TO SEE WHAT YOU WILL DO. and the walking menu **equal**.

### 7.62 The Temple of Tyr: the other fights of blocks 50 and 54 (Combat 261, 2026-12-28; lab only, `GBR_GAME=pools`)
pdlab against ours (`combat260/prun.sh`, `ours.sh`, `cmpcells.py`, lab `combat_lab/combat261`, frames in
`combat259/pd/out/<tag>_<save>` and `o_<tag>`). Block 50 and block 54 share GEO1 50; block 50's stairs are 6,5 E (wall
type 7, a step into it asks) to block 54's 7,13 S, and block 54's 0,8 S goes down to 8,9 (the coffin's side).
§7.54's list corrected: 0x9045 is the library's empty treasure (main 322 compared it); the twelve of 87 ... one of 63 are
the undead priest's band (0x8F03, fought at 0x8D3A).
- **The fire elemental** (block 54, 12,8, event 19, 0x9491; from `H_p167e_tyr_ritual_done` after the earth elemental,
  tag `fe`): **17 of 17 cells equal**; the arrival page (the picture's frame phase apart), the won page, THE DYING FLAME
  ... BOWL YOU CARRY. and PRIAM's 'SO, THIS IS THE SPIRIT FLAME.' 0 px but the mini-map; the first actor by the dice.
- **The lamp and the armory** (14,10 then 14,9, event 20; tag `lm`): the lamp's page, Brimwulf's two pages (his fight was
  already won in that save), DO YOU TAKE THE LAMP?, TAKEN.; the armory's racks and Priam, the TREASURE (0x979F) and its
  COMBAT: THE PARTY HAS FOUND TREASURE / EACH CHARACTER RECEIVES 1028 EXPERIENCE POINTS., VIEW TAKE POOL EXIT, VIEW
  and the item list 0 px but the mini-map, **after a fix**: Esc at TRADE TO? (VIEW, T, Esc) goes back to the sheet with
  TRADE lit (k131-k133); ours stayed on TRADE TO? and unlit the member (Pool's rule). Talonius' Pools SelectChar and
  MenuHorizontal (read only): Esc comes back extended and the pick ends with no one; Curse's and Silver's return key 0
  and stay. game.json `menus.whom_esc_exits` (TRADE TO? and TRADE WITH WHOM?; the item trade's Esc back to the items
  list with TRADE lit seen in `pr` k24-k28).
- **The undead priest and his band** (block 50, 11,1, 0x8D3A; from the door save `H_p167c_tyr_door_buffed`: 3,5's
  PURSUE takes the chase up the stairs and to the fight with surprise, no menu; tags `pr`, `pv`): twelve SWORDSMEN,
  three BANITE CLERICs, two BLACK MAGEs, the VAMPIRE CLERIC and PRIAM's five RED PLUME WARriors on the party's side
  (0x9D3B): **39 of 39 cells equal**; the won pile (VIEW TAKE POOL EXIT, VIEW, ITEMS), YOU FIND MORE VALUABLES ON THE
  VAMPIRE'S BODY., its treasure (0x8D87: VIEW TAKE POOL SHARE EXIT, TAKE: MONEY ITEMS EXIT, ITEMS : TAKE EXIT), THE
  PAPER WRAPPING THE ARROWS ... and JOURNAL ENTRY 11 0 px but the mini-map; the first actor by the dice.
- **The temple plunder** (block 54, 3,11 S, event 11, 0x853A; tag `pl`): IGNORE at 3,5, the stairs down, the
  walk, TEMPLE PLUNDER IS BUNDLED ... YES, SILENCE DROPS LIKE A CURTAIN ..., THE PARTY HAS FOUND TREASURE, VIEW TAKE POOL
  SHARE EXIT and the rest 0 px but the mini-map, **after a fix**: block 54's init writes 7,13 S and CALLs the refresh;
  the original's step script then reads the wall ahead as 7,13 S (4) and asks nothing (k25: EXIT); ours kept the
  stairs' 7 from 6,5 E and asked A STAIRCASE LEADS UPWARD. WILL YOU CLIMB IT?. Talonius' Pools eclmenu.pas (read only):
  a script's write to X, Y or facing sets the view dirty and CALL 1 (UpdateEclDisplay) then reads the wall ahead.
  ecl.json rule `refresh_reads_wall_ahead`, as Curse's.
- **Brimwulf** (block 54, 13,13 N, event 16, 0x9147; the door save, the stairs, 3,8's marauders LET THEM PASS, 0,8 S
  down, the coffin: OPEN COFFIN (a vertical menu: Enter), BRACE FOR ATTACK; tag `bw`, ours seed 3: two other seeds rolled
  block 54's 2% random band on the way, as one original run did at 3,14): BRIMWULF and ten WRAITHs: **25 of 28 cells
  equal, three differ**: the original puts wraiths 7-9 at 25,10, 24,9, 25,9, ours at 24,11, 25,10, 24,10. On the foes'
  slot grid (cell = slot + 22,10) the original refused slots (2,1) and (2,0) at TryPlaceAt and took two from another
  ring (24,9 and 25,9 are off its grid), and its tenth wraith goes back to ring 0 (26,10). The slot bands are equal;
  both draw plain floor there (frames k131, the same window), and Pools' BuildDungeonArena rebuilt by a lab script
  (`combat261/an/arena.py`, from the reconstruction's routine) gives floor (23) at both, so TryPlaceAt's terrain test
  passes by the code; the first line's length (6 or 11, a lab override) changes nothing in ours. ~~Open~~ **Equal
  (Combat 262, §7.67): two more original runs give 28 of 28**; the 25 of 28 run is not seen again.
- **The banshee** (block 50, 12,3, PULL ROPES and YES twice, 0x93CC; main's `p167d_tyr_office_rested`, tag `bn`):
  BANSHEE and six MARGOYLEs; **not compared**: the shriek's DAMAGE (a save) killed two members in each original run
  (HALDOR and ALWYN; GARRET and TOMAS) and other pairs in ours (no seed of four matched); the foes stand on the party's
  square, so the survivors' cells move them. After the win both return to the bell tower's menu (THE BELLS RING ONLY
  ONCE ...) equal but the dead, HP and the clock (16:10 / 16:09).
- **The reserve**: Pools' summoning reserve (CharFightsAlone, read only) is ten copies by the code; the original's
  table showed ten at Brimwulf, the banshee and a random band, nine at the earth and fire elementals and the priest
  (xpall): not placed, not counted, not seen. Ours holds ten each time. A lead, not a difference seen.
Left: the random bands (block 50 0x9D33, block 54 0x9A7D: counts by RANDOM), 3,8's ATTACK (the same band).

### 7.63 The Hill Giant Steading's fights (Combat 261, 2026-12-28; lab only, `GBR_GAME=pools`)

Main's lab copies past the pages it compared (§7.36, §7.50): `~/gbr/lab/data/g323/sv` (H_zr, H_zk) and `g332/sv` (H_sham,
H_dg); the original on pdlab (combat261 `prun.sh`, frames combat259/pd/out/<tag>_<save>), ours with `SEED=3` (`ours.sh`,
`o_<tag>`); `cells`, `xpall`, `foesz=*`, `wing`. The first-round cells, and every page after the win (the XP page, the
pile, VIEW and the items list), are **equal**, apart from the mini-map (a QoL addition) and the first actor (dice):
- **The rear guard** (3,7 N to 3,6, CHALLENGE, tag `zr`): 16/16 cells.
- **Kardal's captors** (6,5 N to 6,4, SNEAK PAST, THE MONSTERS NOTICE YOU., tag `zk`; the sneak failed in the original and
  in ours with seeds 3 and 5): 29/29; EACH CHARACTER RECEIVES 6320, the pile, VIEW, the plate mail's list.
- **The shaman** (12,1 E to 13,1, tag `sh`): 37/37; CONGRATULATIONS THE PARTY GAINS EXPERIENCE! The HP differ by one,
  dice: the spell's DAMAGE rolled 15 a member in the original and 14 in ours (k05: 240 against 241).
- **The dragons** (3,3 N to 3,2, the glower, tag `dg`): 20/20.
Left in block 21: the other COMBATs of the 18 (not reached by these copies; the dagger at 8,3).

### 7.64 Dark Phlan: the pages after the remaining fights, and the pile's join with the event's treasure (main 335)

Lab `data/g335` (334's tools as 335). Lab copies of main 332's `H_rit` (`p231_inn3`, HP 255) placed by mksv, each run in
the original first, then ours (`source runpair.sh; run ...`, `foesz=* winq6`):
- **The vampires and the town treasury** (event 9, ECL1.64 0x8AB9; `H_tr1` 9,7 N; `tr2`): VAMPIRES MOVE FROM BEHIND
  THEIR COFFINS. and the quote, the fight, THE PARTY HAS WON, the pile, THERE IS STILL TREASURE LEFT ... NO, YOU FIND THE
  TOWN TREASURY., the second pile's THE PARTY HAS FOUND TREASURE (14333 each), VIEW TAKE POOL SHARE EXIT **equal** but
  the first fight screen (k04: who is up first, the dice).
- **The mausoleum** (event 11, 0x8C33; `H_ms1` 13,14 W; `ms1`), **the escort** (event 5, 0x88EA, the sneer then the fight;
  `H_es1` 3,11 W with [01BC] 0; `es2`), **the park** (event 7, 0x8A54; `H_pk1` 2,7 N; `pk1`) and **the minions in
  training** (event 10, 0x8BBC; `H_mi1` 7,1 E; `mi1`): each page, THEY ATTACK!, the fight, the won page and the walk on
  **equal** but the first fight screen and the place line's known wrap at 12,14 (no pile: nothing dropped).
- **The drow and the gown** (event 14, 0x8E2C; `H_gw1` 7,13 S; `gw1` BURN IT, `gw2` TAKE IT): FEMALE DROW LAUGH WICKEDLY
  ..., THEIR TWISTED GLEE ..., THEY ATTACK!, the fight, the pile, THE GOWN LIES ON THE FLOOR. WHAT DO YOU DO? BURN IT TAKE
  IT LEAVE IT and YOU TAKE THE GOWN. **equal after a fix, rule (the pile):** the original's share was 10066 each and its
  pile's second line 38 ARROWS (k09, k13; the same in both runs), ours 10466 and 8 ARROWS. The event's TREASURE
  (0x8F05: items 160, 143, 80, 80, 135, 122, 160, 80) is on the same list the fight's items join: the wizard's 8 ARROWS took
  the treasure's three stacks of 10 (item 80), and with them the plus experience of two stacks fewer counted apart (ours
  counted 2400 more: 6 plus at 400). Ours joined a monster's stack only with the other monsters' (Combat 251's rule). Second
  look: Talonius' Pools eclvm.pas EclTreasure (the items go on treasureList) and postcbt.pas DetermineLootExp /
  CoalesceItem (each new stack walks the whole list), read only. **scripts/combat/spoils.gd** (Combat's, small): `_join`
  also takes the event's items (`older`). After: `gw1` k09 and k13 equal, and TAKE's second page (`gw3`: the
  treasure's SCIMITAR, PLATE MAIL, COMPOSITE LONG BOW and CLOAK last) equal.
- **The guards at the table** (event 12, 0x8C9C): from the north (`H_tb1` 6,1 S) the event doesn't run in either ([0011],
  the wall ahead, must be 0); from the south (`H_tb2` 7,3 N to 7,2): GUARDS JUMP UP FROM A TABLE ..., FIGHT BLUFF RETREAT;
  FIGHT's fight, the pile and the walk on (`tb4`), BLUFF's WHO WILL TRY? and THE GUARDS SETTLE DOWN AT THE TABLE ...
  (`tb5`: the original's d100 under 20; ours `GBR_ROLLS=10,...`) and RETREAT (`tb6`) **equal** but the first fight screen.
  THE GUARDS DON'T BELIEVE YOU! not run (the original's roll).

### 7.65 Zhentil Keep's gate toll (main 335)

Lab `data/g335`; the Player's `p171a_zk_inside` with HP 255 (`sv/H_zkhp`), placed at 3,5 N ([00A9] 0: no street roll) to
step onto 3,4 (event 1, ECL1.19 0x8873; from inside at 8,14 S the event doesn't run: [0011], the wall ahead, isn't 0).
DROW GUARD THE GATE TO ZHENTIL KEEP. ... 'THERE IS A 50 PLATINUM TAX IF YOU WANT TO ENTER.' PAY BLUFF ATTACK GROVEL LEAVE:
ATTACK's fight, the pile (TAKE's list), THERE IS STILL TREASURE LEFT ... NO, AN ALARM IS RAISED! MORE SOLDIERS WILL BE HERE
SOON! (`zg1`); PAY's WHO WILL PAY? and THEY THANK YOU AND LET YOU PASS. (`zg2`); GROVEL's THE SOLDIERS LAUGH ... (`zg3`);
LEAVE's OUTSIDE THE CITY OF ZHENTIL KEEP. DO YOU ENTER? (`zg4`); BLUFF's WHO WILL BLUFF? and THEY QUICKLY DECIDE THAT YOU
ARE TOO DANGEROUS TO THREATEN. (`zg5`; ours with `GBR_ROLLS=0,...`): **equal** but the first fight screen and the
overland's colour cycle (`zg4` k04). Not run: BLUFF's failure (THE SOLDIERS ARE UNIMPRESSED. PAY OR DIE SCUM!), NOT
ENOUGH MONEY!, the undead bluffer's page, and the Zhentarim guards ([0208] set).

### 7.66 The Tower of Marcus: the shambling brutes and the cultists (main 335)

Lab `data/g335`; the Player's `p199_12door` with HP 255 (`sv/H_br1`; map 71, 10,4 E; `H_br2` with [009B] 60, no wander
roll): YOU WALK RIGHT INTO SOME SHAMBLING BRUTES. (event 21, ECL1.70 0x8E51), the fight, THE PARTY HAS WON, then NOW ENRAGED
CULTISTS ATTACK! straight into the second fight, its won page and pile (`br3` against ours' `o_br2`): **equal** but the two
first fight screens. In one original run of three (`br2`) the first fight left a pile (a monster's unpriced item, the d10)
where ours and the other two runs had none: the dice. Not reached on the ground floor (map 70, the Player's
`p196_portico_door` placed at 3,13 W and 12,3 N): the portico's webs (event 18) and the 14 warriors (event 12) run in
neither; block 70 dispatches events from 9 up only when [009C] (0x989F's table at [0032]) isn't 0 (0x847E), not so in
these copies.

### 7.67 Main 334's three questions: the temple's VIEW, a weapon after QUICK, CONTINUE BATTLE? (Combat 262, 2026-12-28; lab only, `GBR_GAME=pools`)

- **The temple's VIEW at Elminster's camp** (main 334's party of eight `g334/sv/H_g67e`, its keys `lve_keys.txt`): two
  causes. (a) **SELL and ID:** Pools' temple runs only as a script's healer request, and the item menu adds SELL and ID
  only in a shop without one (Talonius' Pools viewchar.pas, read only): game.json menus `temple_no_sell_id`
  (temple_screen.gd sets the sheet's `shop_sells`). (b) **TRADE:** not a temple rule. On the Vessel of Moander ECL1.75
  0x814F runs `NPC_ADD 116, 100` (Shal); with eight in the party no one joins, but ADD NPC still writes 128 + 100 / 2 =
  0xB2 into the lit member's NPC byte (+0x147). Seen in pdlab with a `selrec` key (combat259/pd/shots.py, lab): HALDOR's
  byte 0 on the walk, **0xB2** at the temple's menu and at its VIEW (`combat259/pd/out/c262lve_H_g67e`); a second look in
  the code: Pools' eclvm.pas EclAddNpc writes after AddCreatureToParty's early exit (Pool v1.3 leaves when the party did
  not grow). So HALDOR counts as a hired NPC: no TRADE (and no SELL in a shop). **An original's bug** (original-bugs.md
  PD1): main.gd `_add_npcs`, game.json npc_add `full_marks_selected`, played only with ORIGINAL'S BUGS on. With both:
  ours' frames k58-k76 of `lve` **0 pixels** from main's original frames (g334/pd/lve_H_g67e; `combat259/pd/o_c262lve`).
  Curse's and Silver's EclAddNpc read the same in the rebuilds (unchecked in DOSBox: no key set).
- **A weapon after QUICK** (`al2`, HALDOR's 2 JAVELINS against the original's SCIMITAR): no rule to change. Pools
  readies nothing after a fight (postcbt.pas); the computer readies its best weapon on each of its turns (combatai.pas
  EquipWeaponAndArmor). In the original's run the foes were poked dead (`foesz=*`) before HALDOR's turn, so he never
  chose; ours' run played its turns. The lab's keys, not the game.
- **CONTINUE BATTLE?** (`m10b`): the original asks it at every round end with the hostile side out of play and the party
  in (combat.pas EndOfRound), knights or none. Ours ends a fight at once when every foe is dead or gone (the QoL of
  2026-11-10, combat.gd `outcome`) and asks only when some are down but not dead, or with `playout`; main's ours324.sh
  sends `foesdead` alone. No change.
- **Brimwulf again** (§7.62's open item; the `bw` keys to BRACE FOR ATTACK, then `cells`, `arena`, `xpall`): four more
  original runs. Two (`c262bw`, `c262bwd` in combat259/pd/out) put every figure on ours' cells: **28 of 28** against
  `o_bw3` (the wraiths on 24,11 / 25,10 / 24,10, as ours); two rolled block 54's random band on the way (`c262bwb` at
  3,14, `c262bwc` at 7,14; SWORDSMEN, BANITE CLERICs, BLACK MAGE). The new `arena` key (combat259/pd/shots.py, lab) reads
  the arena's terrain (far [DS:0xA6E0] + 7) and the slot on each cell (arenaCellSlot, DS:0xA0A5: the rebuild's GDVars
  order after arenaSlots 0x9EF5, ending at the figure table 0xA587); both files equal byte for byte in the two runs, and
  24,11 and 24,10 are floor (23). FindPlacement and TryPlaceAt, read through (combatst.pas), roll no dice for a dungeon
  arena. **The cause of Combat 261's 25 of 28: the lab's reading, not the placement.** `cells` reads the table at the
  first party menu, and the figures who won the initiative have moved by then: 261's read came at ALWYN's menu, this
  run's at KELVAN's (k131 of each; KELVAN already hit, the wraiths not yet moved). A second case below (the mage's guards)
  shows it twice from one save. Ours unchanged; known-differences' line marked not a difference. **Lab rule:** a cells
  pair is a placement check only for the figures that haven't acted before the read (cmpcells compares ours' first turn).
- **The Fire Giant Cave: the mage's guards** (row 8; ECL1.32, main 322's `p168j_ungleow_door` at 2,4 S, `fH`'s keys then
  NO and two Returns to the fight, `combat262/fh_keys.txt`; ours `SEED=3` with `wing6`): six FIRE GNT SHAMANs, the FIRE GNT
  MAGE, eight FIRE GIANTs (size 2), seven F K ASSASSINs, ten reserve basilisks (status 9). The first original run read
  the cells at NESSA's menu, after the mage (24,13 to 24,12) and a giant (26,15 to 24,14) had moved: 35 of 37; the
  second at ALWYN's, no foe moved yet: **37 of 37** (`c262fha`). After `foesz=* wing`: THE PARTY HAS WON. EACH CHARACTER
  RECEIVES 21128 EXPERIENCE POINTS. THE PARTY HAS FOUND TREASURE, the pile's VIEW TAKE POOL SHARE EXIT, VIEW and the
  items list: **k20-k30 0 pixels** (`o_c262fh6`).
- **The Fire Giant Cave: the assassin's guards** (row 8; main 321's `H_fB` at 2,2 S, `fJ`'s keys: YES, REFUSE, 'THE MAGE
  WARNED ME OF YOUR ARROGANCE. ... GUARDS!', one Return to the fight; `combat262/fj_keys.txt`): the F K ASSASSIN, four FIRE
  GNT SHAMANs, eight FIRE GIANTs: **29 of 29** cells; the XP page, VIEW TAKE POOL EXIT, THERE IS STILL TREASURE LEFT. ...
  NO, the walk: **equal** but the mini-map. Won saves in `.lab/stuck/pools-route` (INDEX.md): `H_c262_fg_mage_won` (2,5
  S; after the mage's fight its pages CONGRATULATIONS THE PARTY GAINS EXPERIENCE! and YOU HEAR SHOUTING FROM THE ROOM TO
  THE WEST. 'WARN THE DRAGONS! ...' equal too), `H_c262_fg_assassin_won` (2,3 S), each camping, saved in slot H.
- **The Fire Giant Cave: the hill giants' ATTACK** (main 321's `H_fA` at 10,13 N, Up to 10,12, ATTACK; `combat262/ha_keys.txt`):
  two HILL GIANTs, **18 of 18** cells; the XP page and YOU FIND AN OLD IRON BAR BENEATH THE GIANTS. (no pile) **equal**
  but the mini-map and the place line's known wrap (§7.26). Won save `H_c262_fg_hillgiants_won` (10,12 N).
- **The Dragons' Aerie: the pit's dragons** (row 9; ECL1.33, main 323's `H_ap` at 9,4 E: east onto 10,4, BURN THE
  CORPSES? YES, CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, DRAGONS STORM THROUGH THE OTHER DOOR. THEY ATTACK!;
  `combat262/ap_keys.txt`): two WHITE, three GREEN, two BLUE DRAGONs, **14 of 14** cells; the XP page and the walk after
  (no pile) **equal** but the mini-map; the first fight screen's actor (ALWYN / KELVAN) dice. **Modthryth's challenge,
  ATTACK** (`H_am3` at 7,5 S to 7,6: ATTACK, A FEW OF THE DRAGONS BREAK AWAY TO ENGAGE YOU. ...; `am_keys.txt`): three
  WHITE, three GREEN, two BLUE, **16 of 16**; after the win THE DRAGON'S DUEL IS OVER, THE BLACK DRAGON ROARING IN
  TRIUMPH. and the walk **equal** but the mini-map. Won saves `H_c262_aerie_pit_won` (10,4 E), `H_c262_aerie_duel_won`
  (7,6 S).
- **Zhentil Keep: the wounded man's drow** (row 11; ECL1.19, main 323's `H_zw` at 7,0 S: south onto 7,1, YES, HE SLUMPS IN
  YOUR ARMS AS DROW BURST INTO THE ROOM.; `combat262/zw_keys.txt`): four DROW PRIESTs, three DROW SORCERORs, **23 of 23**;
  the XP page, VIEW TAKE POOL EXIT, THERE IS STILL TREASURE LEFT. ... NO and the walk **equal** but the mini-map. Won save
  `H_c262_zk_drow_won` (7,1 S). **Not a fight's:** the first frame after the load (k00, k01, before the step) the original
  draws a night sky and green ground at 7,0, ours the corridor's ceiling and floor; from 7,1 both the ceiling (main 323's
  own `zw1` pair has the same k01, 4246 px). Main's (the walking screen; request on the board): the lab copy's saved
  backdrop, or 7,0's own.
- **The Web Dimension's village: the trapdoors' SPIDERS** (row 16; ECL1.83 0x9BDB, main 326's `H_v0` at 3,8 S;
  `combat262/tv_keys.txt`): RANDOM 1 into [00BF] picks the band; the block's tables give three kinds and their counts
  (giant, enormous and phase spiders; the counts per band and [009B], 0 here). Band 0 (original twice, `c262tv`, `c262tvs`;
  ours at the default seed): two GIANT, one ENORMOUS (3 cells at 28,14), three PHASE, **13 of 13**; band 1 (original
  `c262tvp`, peek [00BF]=1; ours with the lab's GBR_ROLLS): eight GIANT, **15 of 15**. The loads beyond the arena's room are not placed, in both (band 0 loads six enormous,
  band 1 one enormous and two phase after the eight). Ours' COPY_MEM and LOAD_MON read the same kinds and counts (lab print, removed). The pages after the win not
  compared. Won save `H_c262_web_village_spiders_won` (3,8 S, band 0).

### 7.68 Zhentil Keep: BLUFF's failure and the Zhentarim guards (main 336)

Lab `data/g336` (335's tools as 336). BLUFF (ECL1.19 0x89CB) succeeds when the bluffer's [041B] is over 15 + RANDOM 2:
[041B] is the window's record byte 0x1B, Charisma (record.json CHA; 18 for the whole party). `sv/H_zb1` is `H_zg1` with
HALDOR's Charisma (record 0x1A, 0x1B) 10, so the bluff fails in both: THE SOLDIERS ARE UNIMPRESSED. 'PAY OR DIE SCUM!' WHAT DO
YOU DO? PAY GROVEL ATTACK LEAVE, then LEAVE (`zb1`), GROVEL (`zb2`) and PAY's WHO WILL PAY? to THEY THANK YOU AND LET YOU
PASS. (`zb3`) **equal** (every frame; ours' mini-map apart). ATTACK with [0208] set (`H_zh1`, 3,5 N, [0208] 1: LOAD_MON 79,
10 instead of 35, 8; `zh1`): the fight, the pile and AN ALARM IS RAISED! **equal** but the first fight screen (placement and
who is up first; the original showed 5 of the guards in its first view, ours 10: the fights are Combat's). Not run: NOT
ENOUGH MONEY!, the undead bluffer's page ([05EE]).

### 7.69 The Tower of Marcus' ground floor: the portico's webs and the 14 warriors (main 336)

Block 70 runs events 9 and up only when [009C] isn't 0 (0x847E); entry 1 (0x81E9, skipped while [0097] isn't 0) sets
[009C] from 0x989F's table at [0032], and [0032] is **the wall ahead** (content/pools ecl.json; Talonius' Pools eclmenu.pas
reads bank 0's 0x31 as mapState.wallAhead, read only; the 7.64-7.65 notes' "[0011], the wall ahead" is the facing). The
table is the wall id itself except ids 0, 4, 5 and 10 (0). Why main 335's plain steps (3,13 W to 2,13; 12,3 N to 12,2) gave 0
in both games is not found; the copies here set [0097] 1 and [009C] 1 (`mksv.py ... 0097=1 009C=1`): entry 1 keeps the
save's [009C] and entry 2 clears [0097] and dispatches. **The portico** (`sv/H_pw1`, from `H_pt1`, 3,13 W, event 18,
0x8DA0; `pw1`): IN THE MAIN GATE PORTICO, WEBS DROP UPON YOU!, the fight, the won page and the walk on **equal** but the
first fight screen. **The 14 warriors** (`sv/H_wa1`, from `H_wr1`, 12,3 N to 12,2, event 12, 0x8AF5): 14 ENEMY WARRIORS WAIT
HERE. ATTACK LEAVE: ATTACK's fight and pile (`wa1`) equal but the first fight screen; LEAVE (0x8B62, RANDOM 8 against the
level [017A]): the original heard them in `wa2` (YET SOMEHOW THEY HEAR YOU!, the fight: ours with `GBR_ROLLS=0,...`) and left
quietly in `wa3` (YOU LEAVE QUIETLY., back to 12,3): **equal** both ways.

### 7.70 Dark Phlan: the guards' BLUFF failure (main 336)

`H_tb2` (7,3 N to 7,2), BLUFF, WHO WILL TRY? HALDOR (`tb7`; the original's d100 not under 20 this run, ours the default 99):
THE GUARDS DON'T BELIEVE YOU! THEY ATTACK!, the fight, the pile and the walk on **equal** (9/9 frames).

### 7.71 The Web's sites: the pages after four fights (main 336)

Main 326's walks (`g326/pd/<tag>/walk.txt`; its keys rebuilt by `g336/recon336.py`: a missing step number was a
`poke009C=0`) on HP 255 copies of its saves (`H_s0h`, `H_r0h`, `H_x0h`, `H_v0h`), then `foesz=* winq6` and the pile:
- **The ramparts' spiders** (`wr4`) and **the spiderlike structure's chase** (`wx2`): the won page, the pile and the walk on
  **equal** but the first fight screen and the area map's colour cycle (k02).
- **The stockade's SING** (`ws2`): the band is block 83's RANDOM 5 at 0x9C98 (bands of three monsters from 0x9D6E / 0x9D74 /
  0x9D7A, counts from 0x9D80). The original rolled band 2 (6 PETS OF KALISTES, 2 IRON GOLEMS, 4 GIANT SPIDERS: 16402 each,
  NO TREASURE); ours' forced 99 took the drow band (11257 each and their gear). With `GBR_ROLLS=2,...` (ours takes that one
  roll only, `LABROLL` in a lab-only print): THE PARTY HAS WON., 16402 each, NO TREASURE and the walk on **equal**: the dice.
- **The village's trapdoors** (`wv1`, SPIDERS!, 0x8D6D to 0x9BDB's RANDOM 1): the original rolled band 0 (2 GIANT, 1
  ENORMOUS, 3 PHASE SPIDERS); ours with `GBR_ROLLS=99,0,...` the same monsters and **796 each, equal**. The original's pile
  held one DAGGER (k47) where ours found none (ours' spiders carry no items): likely a member's dagger thrown under QUICK
  (`winq6`; main 327 saw a javelin do that), not confirmed.
The frames after each pile in these four runs are stray camp keys from the key list's tail, not compared.

### 7.72 The finale after its fights: the minions, Xoham, Gothmenes' offer, the balor (main 336)

Lab `data/g336`: main 320's `H_ck76` with HP 255 (`sv/H_ckh`), `g320/fn2_keys.txt`'s first 54 keys (to COUNTERMAND NO
and the minions' fight), then each fight by `foesz=* winq6` (`fz3`; `fz1` the first part alone; `fz2` had one Enter too
many before Xoham's fight). ECL1.75: the minions' fight won (THE PARTY HAS WON., equal), THE DUEL BETWEEN GOTHMENES AND
ELMINSTER RAGES ON!, BOTH ARE TIRING ..., 'BEWARE!' ... THE DEADLY ORBS ..., EYES FULL OF HATRED, XOHAM ASSAILS YOU!, his
fight won, YOU TURN AGAIN ..., EXHAUSTED, THE MAGE STUMBLES ..., IN THE BLINK OF AN EYE ..., WITH A GIBBERING HOWL ...,
HIS EYE TRAVELS ... 'PERHAPS YOU HAVE EARNED THE USE OF MY GEM.', 'WITH IT YOU CAN RULE THE REALMS! ...' AGREE? NO:
GOTHMENES LICKS HIS LIPS. 'MINIONS! TO ME!' ..., 'BANE! PROTECT YOUR CHOSEN ONE!' ..., BUT THEN A WEIRD LIGHT ...,
YOU FEEL YOUR MAGIC POWERS SLIPPING AWAY!, EMBOLDENED, THE BALOR CLOSES ..., the balor's fight (MOVE AIM USE QUICK: no
CAST under the shell) **equal** but the big pictures' animation phase (PIC 246's orbs, k59-k63 and k73-k77; PIC 139,
k91-k93), the fights' first screens and two differences, both in known-differences:
- **The place line after a script's facing write** (*seen* twice: 0x8B53 writes 3 into [0011], the original's k65 S,
  ours W; 0x8E10 writes 1, the original's k83-k95 W, ours E; the original shows E after the balor's fight, k103): Talonius' Pools
  eclmenu.pas WriteGbvm (read only) sets the facing and the picture's dirty flag, no place line. Ours: the finale runs in block 75's init, and main.gd `_adopt_position_from_vm` takes a move or turn during an init (`running_entry == 4`) as drawn (lab prints, `o_fz5`). Not fixed this run.
- **The balor's pile** (k101, one original run): the original 18778 each and NO TREASURE; ours 18978 and TREASURE: ours'
  GOTHMENES carries a vorpal LONG SWORD (10000; `APDBG=1`, `o_fz4/run.log`), whose plus is the 1200 more. Gothmenes was
  among the original's poked dead (record 7). To Combat (the pile).
After it (the original): WITH A SHUDDER OF WINGS THE DYING MONSTER SAILS TO THE POOL! and 'BANE! SAVE YOUR FAITHFUL
SERVANT!' ... THE COLD FLAME IS MERCILESS. (k103, k105); ours had the pile in between, so those weren't compared; the
original's key sender stopped at k107. The YES branch (the word [the lethal word, kept in .lab]) not run.


### 7.73 The finale's answers to Gothmenes and the pages after the balor (main 337)

Lab `data/g337`: main 336's `H_ckh` and `fz3` keys (the original's `g336/pd/fz3_H_ckh`), ours from `data/r306/p`.
- **The place line after the init's facing writes** (main 336's difference): ECL1.75 runs in block 75's init; 0x8B53 and
  0x8E10 write the facing with no redraw, and the original's line keeps the old one (k65 S, k83-k95 W) until the next
  fight. **Fixed** (ecl.json rule `init_turn_keeps_line`, main.gd `_init_line_facing`): a turn an init writes keeps the
  line's facing until a redraw, a fight or the init's end; the view as before. `o_fz3` row 15 equal at k65 and k83-k95;
  the Limbo arrival (main 314's `lmb`) unchanged.
- **AGREE? YES, [the lethal word, kept in .lab]** (`fy1`, 117 keys; AGREE at key 87): I WILL SPEAK THIS WORD ..., the word's pages with
  their DELAYs, the typed answer, AS YOU SPEAK THE WORD ... 'NO!', IT TAKES A LONG MOMENT ..., A WEIRD LIGHT ...
  'FOOLS, YOU HAVE OPENED THE CRYSTAL! ...', DAMAGE 224, 10, 10, 255 (every member dies, HP 255 or not), THE ENTIRE
  PARTY IS KILLED!: **equal** (k89-k108 0 cells) after three fixes: (1) the typed answer keeps the list as last drawn
  (HALDOR lit; ours lit NESSA, 0x8D99's LOAD_CHAR loop's last; Talonius' Pools eclvm.pas EclInputString, read only:
  no DisplayParty; rule `input_keeps_list`); (2) the DAMAGE box keeps the yellow 'FOOLS ...' above HALDOR DIES. (ours
  drew it green: the box's text lost its PRINT colours; ecl_vm.gd `_box_runs`); (3) page one's list shows only its own
  two dead in red (ours all five hit: the name colour reads record +0x10D, now kept with each page's snapshot). After
  the last page the original shows its start menu (CREATE NEW CHARACTER ...), ours its own front menu.
- **A wrong word** (`fy2`, XYZ: 'WRONG! BUT MY BLACK HEART LEAPS ...', 'VERY WELL. MINIONS! TO ME!' ..., POWER
  EMANATES ..., YOU FEEL YOUR MAGIC POWERS SLIPPING AWAY!, the balor's fight) and **no word** (`fy3`, Return: YOU SAY
  NOTHING ...): **equal** to the fight (the pool picture's phase, the first actor the dice).
- **After the balor's pile** (ours `fz6`: `fz3`'s keys to the fight, then `e n` at ours' pile): WITH A SHUDDER OF WINGS
  ... and 'BANE! SAVE YOUR FAITHFUL SERVANT!' ... **equal** (the original's k103 and k105 against ours' k107 and k109,
  0 cells). Ours' pile is Combat's (Gothmenes' sword, board 2026-12-28 14:26).
- **The Web's trapdoor DAGGER** (§7.71; main 336's `wv1` k47): a second original run (`wv2`, the same keys, then VIEW
  NESSA's ITEMS; NESSA holds the party's only DAGGER, CHRDATH6.THG) found NO TREASURE and the DAGGER still hers, not
  readied: the pile varies by run. Whether `wv1`'s was hers (readied and thrown under QUICK) or a foe's is not settled
  (no item in `wv1`'s members seen after it); ours' spiders carry none. Open, not a ruling.

### 7.74 Main 328-334's fights: placements, the pages after, won saves; Mulmaster's arena field (Combat 263, 2026-12-28; lab only, `GBR_GAME=pools`)

From main's lab saves (`~/gbr/lab/data/g328`-`g334/sv`, read only), the original in pdlab (`combat261/prun.sh`; `cells`
and `xpall` at the first party menu, then `foesz=*` and a GUARD or QUICK win), ours over the lab project
(`combat261/ours.sh`, FIELD lines), the cells by `cmpcells.py` and the pages by `cmpp.py`; keys in `combat_lab/combat263`
(`pair.sh` runs both; `*_keys.txt`). Won saves in `.lab/stuck/pools-route` (INDEX.md, 22 `H_c263_*`).
- **Manshoon's Tower, level 2** (row 12; `H_am`, `H_ad`): the ambush (four BLACK, four GREEN DRAGONs, a RED) **25 of 25**,
  the adjutant's fight **24 of 24**; the won pages, the pile, the leave question 0 px, the walk but the mini-map.
- **The Descent** (row 13; `H_cap2`, `H_lg`): the captive's fight **21 of 21**, the legions' **32 of 32**; the pages after
  0 px but the mini-map.
- **Kalistes' Temple** (row 15; `H_al3`, `H_vd`): the altar's fight **25 of 25**, the vial's **28 of 28**; the pages after
  0 px but the mini-map. The guards' random fight (0x9CBE) not run: its RANDOM 99 goes into [00BF] just before the
  compare, so no poke forces it (7 in 100 a step; main 334's run had the roll).
- **Kalistes' Parlor** (row 18; `H_od`): Kalistes and her court **37 of 37**; then the ring's pages to 'GIVE ME THE RING'
  and the drow slave's fight **27 of 27** (the original's table holds ten stale slots past its count, nameless); the
  pages after both 0 px but the mini-map.
- **Myth Drannor's knights** (row 19; `H_m10`): 31 of 32 in the first original run, read after a MYTH KNIGHT on the
  party's side had moved (23,12 to 25,12, beside a medusa); a second run read at the first menu: **32 of 32**. The
  original's CONTINUE BATTLE? after the poke is §7.67's (no change).
- **The Cave of the Beholder** (row 24): Arcam's chamber **23 of 23** (ALWYN's HP the dice), the defenders **25 of 25**
  (the original's pile is a member's QUICK throw: main 328's note), the skulking beholder **17 of 17**, the medusas
  20 of 22 in a run where foes acted before the read (TOMAS down), **22 of 22** in a second (a third: the beholder moved
  first). The members' menus there have no GUARD: the win by QUICK (`W=winq`).
- **Moander's heart** (row 22): the magnetic golems **23 of 23** (the DAMAGE page before: a 38-column hit line skips a
  row in the original, ours' `_box_line` already does; the rolls differed); Tanetal **13 of 13** (`foesz=*` ends it in
  the original, unlike main 328's listed pokes; CONTINUE BATTLE? then the won page; no won save: main has the pages).
- **Mulmaster's arena** (row 23; `H_arhp`, the round count poked to 1): **a difference, fixed.** The original fights on
  a dungeon field: the arena key reads terrain 23 floor and the map's walls (6, 11, 4, 5, 14), bank 0's inDungeon
  [0022] 1 (`combat259/pd/out/c263ara`, `c263arb`; the frame `c263ar` k12: a plain brown floor); ours drew the wilderness
  band field (water and grass) with the back row elsewhere (TOMAS, KELVAN, NESSA: 3 of 18 cells off). The cause: main.gd's
  `WILD_MODE_BLOCKS` (25, 26, 27) is Pool of Radiance's band blocks and Pools' block 26 is Mulmaster (Talonius' Pools
  combatst.pas LoadCombatTileSet, read only: the field by inDungeon alone; ours' VIEW_3D was 1 there too). Now
  game.json `wild_mode_blocks` (Pools: none) for the fight's field (main.gd `_wild_blocks`, shared core, small); the
  walking screen's three uses keep Pool's list (main's, unchanged). After: the black dragons' round **18 of 18** and the
  field 0 px but the first actor (the dice); NO's fight (an ELDER ORB, five SWORDSMEN) **22 of 22**, its pages 0 px but
  the mini-map.
- **Main 336's request: Gothmenes' sword on the balor's pile** (§7.72; `g336/sv/H_ckh`, `fz3_keys.txt`): Pools'
  DetermineLootExp (Talonius' postcbt.pas, read only) puts a dead foe's items on the pile all but those of kind 73, and
  only the pile's pluses count; ours' GOTHMENES carries a vorpal Long Sword of kind 73 (record byte 46; lab print,
  `combat259/pd/o_c263gm`). game.json `pile_skips_types` [73] (spoils.gd `gather`, before the count; Silver's
  `pile_drops_types` drop after it). After: k101 **0 px** against main's original (18778 each, THE PARTY HAS FOUND NO
  TREASURE), k103 and k105 (THE DYING MONSTER SAILS TO THE POOL!, 'BANE! SAVE YOUR FAITHFUL SERVANT!') 0 px but the
  mini-map (`o_c263gm3`).
- **Moander's body** (row 21; main 330's `H_mdoor3`, `H_mdoor4`, `H_mdoor11`, `H_mdoor67`, main 331's `H_mdoor27`,
  `H_mdoor152`; `m Up Enter` to each fight, won by QUICK): the mages' elementals **28 of 28**, the pit **23 of 23**, the
  screaming bits **22 of 22**, the cultists' altar **25 of 25**, MUST JOIN WITH MOANDER **28 of 28**, the bits breaking
  away **20 of 20**; each won page 0 px, the pages after but the mini-map.
- **The Testing Ground** (row 17; main 332's `H_elf`, `H_dz`, `H_wd`; seven with STORM): the young elf's APPROACH to the
  driders **27 of 27**, HELP's guards **22 of 22**, Shest at the ward **23 of 23**; the pages after 0 px but the mini-map.
Two differences needing a code change (the arena's field; kind 73 off the pile).
### 7.75 The Cave of the Beholder: the pages after six more fights (main 338)

pdlab against ours (`~/gbr/lab/data/g338`, `runpair.sh` / `oursonly.sh`; lab copies of the Player's saves with HP 255;
fights won with `foesz=* winq6`). Block 36's event table is the ON_GOTO at 0x83B7 (event n is its entry n).
- **The great chamber** (`g334/sv/H_hg`, 4,5 E: 5,5's MUSTERING page, then 5,6 S): YOU WITNESS A SPECTACLE., journal
  39, THE CHANCELLOR ... WE HAVE A TASK FOR YOU.' HE SCANS HIS DESK. (block 42's [019E] = 31 path: 'YOUR TASK IS TO
  DIE!' flashes) to the mercenaries' fight (0x8996). Its band is three RANDOMs (0x8915's 0-5, then 0x96E4's two) times
  [01A3] (2 here, the four good-side marks of [019E] all set), capped at 14; the original's foes load as LOAD_MON 90
  ROGUE, 89 DARK WARRIOR, 93 MASTER THIEF, 92 DARK LORD (peeks `gc3`, `gc4`: [00BF] [00C0] [00C1] at the fight). With
  the original's band given to ours (`GBR_ROLLS`), the won page (42716 each, THE PARTY HAS FOUND TREASURE), the pile and
  THERE IS STILL TREASURE LEFT ... **equal**; then 0x89A3's RANDOM 1: **1** AS YOUR FOES REGROUP, YOU MAY MANEUVER.
  (`gc2`; seen twice, `gc4`) **equal**; **0** THE CHANCELLOR COVERS ARCAM'S RETREAT!, his fight (6 MARGOYLEs, 5 GREAT
  MARGOYLEs, 2 IRON GOLEMs, a LICH; 0x8A05's TREASURE), its won page, pile and ARCAM HAS FLED TO THE SOUTH! (`gc5`)
  **equal**. Only NESSA's HP differs (250 in the original: a foe's hit before the poke, the dice).
- **Arcam's duel** (the Player's `p228_dueldoor` as `H_dd`, 13,13 N; `dd1`: Left, Up to 12,13): ARCAM MEETS YOU IN A
  DUEL TO THE DEATH!, the fight (DEATH TYRANT, ELDER ORB), the won page (no pile), back at 13,13 W, THE TYRANT'S GREAT
  EYE GAZES ON HIS OWN RUIN. **equal** but the picture's phase and the place line's known wrap at two-digit squares.
  On from there (`cv1`): 12,13 and 11,13, then the passage to 7,13 **equal**.
- **The dying captive** (`H_cp`, 9,13 E, `cp1`, `cp2`): A CAPTIVE IS DYING ..., journal 18, 'DO NOT REST UNTIL ARCAM IS
  DEAD!' ..., her treasure (0x9245: the pile's items under TAKE) **equal**.
- **The envoy** (`H_ev`, 11,11 N, Up to 11,10; event 4): AN ENVOY MEETS YOU. 'LORD ARCAM WISHES TO PARLEY.' AGREE
  REFUSE FIGHT; FIGHT (`ev1`): 'PERFIDY!' ... FIRE ELEMENTALS!, the fight (5 FIRE ELEMENTALs, a RED MAGE), the won page
  and pile **equal** (the elemental's picture animates in the original between two shots: its phase); AGREE, AGREE, NO
  at OPEN IT? (`ev2`): 'IF YOU LEAVE, YOU GET THESE GEMS.' ..., HE DROPS THE BAG ..., HE BOWS AND LEAVES. **equal**;
  REFUSE, YES (`ev3`): 'WILL YOU RETIRE?' and the step back to 11,11 **equal**.
- **The undead ambush** (`H_uf`, 9,10 N, Up; event 8: YOU FOIL AN UNDEAD AMBUSH!, no key before the fight; `uf2`) and
  **the hall of the dead** (`H_hd`, 12,12 N, Up; event 6: 'NONE SHALL LIVE IN THE HALL OF THE DEAD!'; `hd2`): the
  won pages and the ambush's pile **equal** (the first actor the dice). Event 7 (YOU SET OFF ...) from 4,13 N: a wall
  (`ua1`), not reached.
- **Mulmaster's fields, a second look at §7.74's fix** (the Player's `p225_mulgate` as `H_mu`, HP 255): the gate's
  GUARDS LOOK YOU OVER ... ATTACK (`mg1`: 8 SWORDSMEN, the pile, AN ALARM IS RAISED! ...) and, after the alarm, the
  FIRST JUSTICAR (5,4 S: A MAN IN BLACK ROBES ... WILL YOU GO? NO, THE MAN BOWS HIS HEAD ..., BEHOLDERS MATERIALIZE
  AROUND YOU., `mg2`). Before Combat 263's `wild_mode_blocks` ours fought both on the wilderness field and the
  beholders' won page said 9600 each (four beholders placed; the original's walls fit three: 7200); after it `mg1`
  k07 (the field's first frame) and `mg2` k39, k42 (the beholders' field, 7200 each) **equal**, every page too (`mg2`
  k07: the first actor, the dice).
- **Gothmenes' sword, Combat 263's change checked** (main 336's request): ours from `H_ck76`'s `H_ckh` with main 336's
  `fz3` keys (`fz3k`): the won page (18778 each, THE PARTY HAS FOUND NO TREASURE., k101) and WITH A SHUDDER ... and
  'BANE! SAVE ...' (k103, k105) **equal** to the original's `g336/pd/fz3_H_ckh`; the frames before as main 337's (the
  pictures' phase, the dice).
- **Mulmaster's barracks** (`H_mu`: the gate's MOVE ON, then 1,3 and 1,4 S; event 15): THE BARRACKS IS FULL OF
  SOLDIERS. ONE YELLS, 'GET OUT OF HERE!' DO YOU LEAVE? NO (`bk1`): THE SOLDIERS ATTEMPT TO EJECT YOU., the fight (7
  SWORDSMEN, 3 BANITE CLERICs, 2 EVIL KNIGHTs), the won page, the pile, AN ALARM IS RAISED! ... **equal** (the first
  actor the dice); YES (`bk2`): back to 1,3 S **equal**.
- **Vala's cave, the chests' sack of loot** (3,14, event 20, SEARCH on; Combat 260's `sv_aw` placed at 4,14 W as
  `H_vc`, where SEARCH was already on: a SEARCH key turns it off, `vc1`): SMALL CHESTS AND COFFERS LIE SMASHED ON THE
  FLOOR. YOU FIND A SACK OF LOOT ..., the pile (VIEW TAKE POOL SHARE EXIT, TAKE's MONEY ITEMS and the items' list),
  THERE IS STILL TREASURE LEFT ... NO **equal** (`vc2`, `vc3`) but ours' SEARCH word above the place line (P78, known).
- **The prison post's fight** (block 71 on map 68; main 316's `H_p172s_71_guards_door` with HP 255 as `H_pg8`, 14,13 E,
  Left, Up; `gd1`): THERE ARE A GROUP OF DROW GUARDS HERE., SILK WHISPERS ... DO YOU ATTACK THEM? YES, YOU CHARGE THE
  UNSUSPECTING DROW! (no key), the fight, the won page, the pile, THERE IS STILL TREASURE LEFT ... NO, SEARCHING THE
  GUARDS, YOU FIND A RING OF KEYS. **equal** but the place line's known wrap (14,12) and the first actor (the dice).

### 7.76 Moander's heart's three unseen pages, and more (main 339)

Lab copies of the Player's `p221_heart` (block 53, map 53; `g339/sv`, made by `mksv.py`): the heart's step script reads
the square's event id ([002D] & 63) and hands rooms to block 55 by [0240]; the arteries' junctions (id 24) move the
party 1 or 3 squares by the flow [0011] and the remembered x [0017]. Each pair below is the original (pdlab) against ours
(`r306/p`), every frame 0 cells but where named.
- **The wounded soldier** (id 1 at 8,13; from 8,12 S: (9,13) has a wall on its west; `ws1`, `ws2`): YOU FIND A WOUNDED
  SOLDIER ..., 'TANETAL WILL IGNORE YOU ...', 'HERE, PUT THIS TO GOOD USE.' (55 0x91B2), the treasure's 266 each, the
  pile, THERE IS STILL TREASURE LEFT ... NO, 'ALSO, I'VE MADE A SKETCH ...', JOURNAL ENTRY 45, YOU PROMISE TO RESCUE
  HIM LATER. **equal** (two runs).
- **FASHION A WEAPON** (id 5 at 4,5; from 4,4 S with the tools taken, [024A] bit 128): block 55's A MONSTROUS ARROW ...
  and YOU SENSE A RESIDUAL MAGIC ..., back in 53 at 0x86FB DO YOU USE YOUR TOOLS ...? YES with slimy hands ([0241] 0,
  `fa1`): THE TOOLS KEEP SLIPPING. **equal**; with [0241] 1 (`fb1`-`fb3`): the weapon's treasure (200 each), the pile
  (TAKE: the original's RANDOM 19 peeked, 15 then 11 in two runs: STAFF SLING, 10 BOLTS; ours given 15 by `GBR_ROLLS`:
  STAFF SLING), the question again, NO: MOANDER'S HEART HAS QUICKENED. YOU WONDER WHY. **equal** (the second run's
  item the die).
- **The vial** (53 0x8B3E: the junction at 12,3 with the flow east ([0011] 1) carries the party to 15,3; [0242] 3; from
  11,3 E; `vk1`-`vk3`; a copy entering 14,3 from 13,3 runs the junction's other branch in both, no page): BITS OF
  MOANDER RECOIL ... DO YOU TAKE IT? YES: IT'S THE UNGUENT THE WATCHER NEEDS!, YOU ALSO FIND A WEAPON., 266 each, the
  pile (TAKE: DAGGER), and NO **equal**.
- **Silk's guard station's fight** (block 68's event 7 at 2,13, 0x88F8-0x8958; the Player's `p172s_silk` with HP 255 as
  `H_sk9`, chat 313's `sk3` keys: NO, 'I MUST LEAVE YOU.' ([025E] 2), back on 3,13, then the step west again; `gs1`,
  `gs2`): the fight (no key before it: the original's RANDOM 2 peeked 2, ours' 99 clamps to 2), THE PARTY HAS WON., 12348
  each, THE PARTY HAS FOUND TREASURE, the pile and TAKE's list (DROW CHAIN ... RING), THERE IS STILL TREASURE LEFT ...
  NO, back on 2,13 W **equal** (two original runs).
- **The Cave of the Beholder's leftovers** (block 36; lab copies of the Player's `p228_arcamdead` with HP 255 as `H_ad9`,
  placed by `mksv.py`; block 36's square ids: 10 the minions, 31 Arcam's undead, 32 the spectres, 38 the trove, 9,14
  the prison): **the trove** (12,14 W, `tv1`, `tv2`): ARCAM'S TREASURE TROVE!, 2433 each, the pile and TAKE's list
  (POTION, EYES OF CHARMING, SCIMITAR, CLOAK), THERE IS STILL TREASURE LEFT ... NO **equal** but the place line's known
  width (11,14 W 17:19 on two rows in ours, known-differences line 101); **the spectres** (7,1 S, `sp1`: MANIACAL
  SPECTRES PUSH YOU BACK!, the fight, 4354 each, NO TREASURE, back on 7,1 S) and **Arcam's undead** (8,1 S, `un1`: the
  band's two RANDOMs peeked, 1 and 1, given to ours: the same five foes in the same places, 2894 each) **equal** but
  the first actor; **the prison** (9,13 S, `pr1`: A PRISON.) **equal**; **the minions** (11,4 S with [00AA] 45, the
  chamber's step count: BANE MINIONS! WHAT DO YOU DO? FOLLOW: YOU HEAR A CHANT!, journal 46, the march to 12,8 N, THE
  MINIONS TRAMP IN THE GATEWAY. (`mn1`); ATTACK: the fight and 7333 each (`mn2`-`mn5`)) **equal** but the pile: the
  original's THE PARTY HAS FOUND TREASURE in one of four runs (`mn2` k07-k09; `mn3`-`mn5` NO TREASURE), ours never
  (the MINIONs carry no items in ours, `APDBG`): Combat 264's answer: most likely a member's weapon
  thrown under the lab's QUICK, not a die (§7.77 `ts3c`; not yet confirmed).
- **The labyrinth's guards** (a lab copy of main 338's `H_hg` with [0250] 0, Marcus not yet dealt with: the Player's
  party had all three of Thorne, Manshoon and Marcus dead and [019E] 31, so only 'YOUR TASK IS TO DIE!' comes; `gw1`,
  `gw2`): 'AH, OUR HEROES OF THE ARENA. WE HAVE A TASK FOR YOU.' ..., 'ONE OF OUR ALLIES IS GROWING MUCH TOO STRONG.
  MARCUS IN THE ELVEN COURT NEEDS TO BE PUT IN HIS PLACE. WILL YOU DO IT?' YES, 'EXCELLENT! GUARDS! TAKE THEM TO THE
  EXIT!' A MOB OF MARGOYLES LEAP UP. (block 42 0x85E5, [022D] 4), the march to 0,3 W, THE GUARDS URGE YOU TO ENTER. DO
  IT?, NO, THEY INSIST. GO?, NO: the fight, 8136 each, the pile **equal** (the first actor the dice); YES: the overland
  and YOU NOTE THE CAVE LOCATION. **equal after two fixes**: (1) **Pools' TAKE_ITEMS (0x40)** had no case in ours
  (a NOT BUILT YET note under the page, nothing taken): block 17's move script takes drow chain and swords (62, 63)
  whenever [003B] is 0, block 18's passages magic items (bit 0x80: only those with a plus; Talonius' Pools eclvm.pas
  EclDestroyItems, read only); with a lab item given type 63 (`H_gx9`) the original took it at the arrival and ours
  now does (`gx2` k35: HALDOR's ITEMS equal); (2) **the area map's menu** (MOVE ENCAMP): V opened VIEW in ours, the
  original does nothing (`gx1` k31; explore.pas MapMainMenu: only the MOVE and ENCAMP slots): A C V S L do nothing
  there now (main.gd).
- **The escaped prisoner** (block 36's 5,10, event 26, [022D] 6 into block 42; `H_ad9` placed 5,9 S; `ps1`-`ps3`): AN
  ESCAPED PRISONER RUNS TOWARD YOU! WHAT DO YOU DO? STOP ('I MUST WARN YOU!', 'ARCAM PLANS AN ASSASSINATION! LET'S
  LEAVE!' YES), FOLLOW and IGNORE, each to THE PRISONER DARTS INTO THE PASSAGE AND DISAPPEARS. on 0,3 W **equal**.
- **ARCAM ENGINEERS AN AMBUSH!** (event 15 at 14,14, Arcam alive: the Player's `p228_band` with HP 255 as `H_bd9`,
  15,14 W; `ab1`): the band's RANDOM 7 peeked 1, given to ours; the page, the won page (11216 each, THE PARTY HAS
  FOUND TREASURE), the pile and TAKE's list **equal** but the first actor (ours' foes struck NESSA: 250 HP on the
  pages after) and the place line's known width.
- **The Realms' overland sites** (block 17's site table at 0x99B0: 38 columns by 15 rows, the column [0025] + 2; lab
  copies of the Player's `p225_realm` with the map square [0025],[0026] set by `g339/ovsv.py`; one step onto the site,
  then N and Enter; `os3`-`os9`): the steading (from 7,2 Right: A STOCKADE ... DO YOU ENTER? NO), THE CRATER OF
  MELVAUNT. A SMALL TEMPLE SURVIVES. DO YOU ENTER? ([003B] 0; from 20,4 Down), CRATER OF HILLSFAR. (7,11 Right), THE
  BLACK CITY OF MULMASTER. DO YOU ENTER? (31,12 Up), CRATER OF THENTIA. (25,7 Left), CRATER OF ELMWOOD. (24,12 Right)
  and RUINS OF MYTH DRANNOR. DO YOU ENTER? (2,13 Left), each with its EXIT or YES NO and back to MOVE ENCAMP **equal**
  but the cycled river's phase (15-16 cells a frame, two frames of each page). Not yet run: Verdigris, the Sunken
  Barrel's cave, Zhentil Keep, Phlan, Sulasspryn, Hulburg, Elventree, the tunnel and stairs, the mountain cave; and
  Melvaunt's army (Priam's WILL YOU AID US?, [003B] not 0 and [00E0] 0).

### 7.77 The Temple of Tyr's random bands, Kalistes' guards, seven Web fights, three in the palace; the original's seed (Combat 264, 2026-12-29; lab only, `GBR_GAME=pools`)

**The original's dice can be set (lab).** Pools draws its random numbers from Turbo Pascal's generator as Pool does
(TpDice: seed = seed x 134775813 + 1, Random(n) = (seed >> 16) mod n), its seed the dword at **DS:0x7DD8** (found by
two `dsdump`s around one step in the Temple of Tyr, `c264sd`: the one dword moved by exactly one draw, the band's
RANDOM 99; confirmed by a poke, `c264sd2`: 0x1000002F, whose next draw is 0 by `mod` and 78 by a multiply, fired the
band). A new pdlab key `dsw<addr>=<hex dword>` writes it (combat259/pd/shots.py); `combat_lab/combat264/tpseq.py`
lists the draws a seed gives. So a script RANDOM that writes the variable it compares (no poke can force it) is set by
the seed poked before the step: every band below was the one the seed predicted. After the poke the original's other
dice repeat too (both Kalistes runs had NESSA first), so two such runs are not two looks at a dice rule.
Ours: `GBR_ROLLS` (each script roll in turn; `GBR_ROLLPRINT=1` prints them, `LABROLL at <offset>`). Cells by
`cmpcells.py`, pages by `cmpp.py`; keys in `combat_lab/combat264`. Won saves in `.lab/stuck/pools-route` (INDEX.md).
- **The Temple of Tyr's bands** (row 6; `H_p167c_tyr_door_buffed`): the band on every step of blocks 50 (0x9C39) and
  54 (0x998C): d100 under 2, then 3 + Random(8) SWORDSMEN, 1 + Random(3) BANITE CLERICs, 1 + Random(3) BLACK MAGEs, one
  of three texts (block 50 adds 5 RED PLUME WARRIORs on the party's side when 0x9DB4 holds). Combat 262's chance bands:
  `c262bwc` (block 50, 6,5 E: 3, 2, 2 and the five) **19 of 19**, `c262bwb` (block 54, 4,8 N: 9, 2, 3) **31 of 31**
  (k65 0 px). Seeded and won: `b50a` (block 50, 5,5 E: 5, 2, 1 and the five) **30 of 30**, `b54a` (block 54, 4,8 N:
  10, 3, 3, the most) **33 of 33**; the won page, the pile and THERE IS STILL TREASURE LEFT ... NO 0 px, the walk but
  the mini-map; the first party menu differs only in the first actor (the initiative dice).
- **Kalistes' Temple's guards** (row 15; main 334's `g334/sv/H_al`, Down, Up, Right, Up to 3,3 W; 0x9CBE: RANDOM 99
  under 13 with [009C] 1): the seed 0x30000533 (the first step's draw 50, the second's 3): GUARDS ATTACK!, **27 of 27**
  in two original runs (`kg1`, `kg3`); the won page and the pile 0 px. The first frame differs in the first actor
  (NESSA, ours TOMAS) and so in the field's window, which follows the actor.
- **The Web's three fights** (row 16; main 336's `g336/sv` `H_r0h`, `H_x0h`, `H_s0h`): the ramparts' spiders **13 of
  13** (the won page 0 px; a second ours run with its band unforced gave 15 foes, but its pile pages 0 px), the
  spiderlike structure's chase (0x919E's RANDOM 1 at 0) **13 of 13**, the stockade's SING (0x9C98's RANDOM 5 at 2: 6
  PETS OF KALISTES, 2 IRON GOLEMS, 4 GIANT SPIDERS) **29 of 29** against two original runs; each won page (16402 each
  at the stockade, NO TREASURE), pile and walk equal but the mini-map. (Started by Combat 262's run before the outage;
  its three won saves `H_c264_web_*` checked whole against their sources.)
- **Four more Web fights** (row 16; from main 326's walks, `g326/sv`, their keys rebuilt from each walk.txt by
  `combat264/keysof.py`): the forest village's wall (`fv2`, 3,4 N: SPIDERS RUSTLE OVERHEAD. DROW LAUGH ATOP THE WALL ...,
  drow champions, wizards and spiders) **28 of 28**, every frame 0 px to the walk but the mini-map; the ramparts' HELP
  HER? NO, YOU FIGHT! (`tr3`, 1,4 E) **28 of 28**, the won page 0 px, Dennia's four pages, DO YOU HELP HER? YES and
  SHE BOWS BEFORE YOU ... equal but the mini-map (`tr3b`; a key other than Return waits on her page in both); the
  stockade's 'THOSE ARE DWARF CLOTHES!', YOU ATTACK! (`ts3`, 1,9 W, 0x9C98's band) **28 of 28**; the cocoons' SPIDERS
  ATTACK! (`ts4b`, 3,8 S) **13 of 13**, no pile, the walk equal but the mini-map.
- **Not a difference: the lab's QUICK win throws a member's dagger onto the pile.** `ts3`'s first original run said
  THE PARTY HAS FOUND TREASURE where ours had none; a seeded run (`ts3c`, band 0 as ours) listed one DAGGER, and
  NESSA's item file lost its Dagger (CHRDATH6.THG 252 to 189 bytes, the 63-byte record "Dagger" gone; a run with another
  band, `ts3b`, NO TREASURE and the dagger kept). The foes are poked dead at the first party menu and QUICK still
  lets a member throw at one (Combat 262's answer to main 334); in play the throw is the fight's own. This is main
  336's and 337's trapdoor DAGGER too (one run with it, one without, NESSA's dagger kept): row 16's open item.
- **The palace's three fights** (row 26; ECL1.73 on map 65): the bell's defenders (`rc1`, from `H_p236_rc73` to 6,3 W:
  DEFENDERS SUMMONED BY THE BELL!, 0x8AC1's RANDOM 5: two original runs rolled 0, 5 and 3 MINIONS OF BANE, and 2,
  5 MINIONS and 2 DRACOLICHes; ours given each) **19 of 19** and **23 of 23**, the won page 0 px; the walk after the
  second differs in HALDOR's line only (83 HP, AC -2 in the original: a dracolich struck before the first menu and his
  QUICK turn readied other gear; the dice and the lab's QUICK). The clerics' box ATTACK (`cl4`, main 318's `H_cl`:
  THE CLERICS OPEN THE BOX, RELEASING BANSHEES!, 12 BANSHEEs and 6 BANITE CLERICs) **34 of 34**; the vampires' ATTACK
  (`vp2`, `H_vp`: VAMPIRES BARE THEIR FANGS. 'BE OFF!') **29 of 29**; each won page, pile and leave question 0 px, the
  walk but the mini-map, the first menu but the first actor (NESSA in every pdlab run here: the boot's seed). Not run:
  the clock's fights (STOP needs a stone in the party, 0x9D4E, then a roll of 0 at 0x9280, then up to four waves; no
  save has a stone), ASHES AND RUIN (0x977D) and AHA! WEAPONS! (0x9943), block 65's fights.

### 7.78 The palace antechamber's fights: Mahasvad and the dragons (Combat 265, 2026-12-29; lab only, `GBR_GAME=pools`)

pdlab against ours (`combat_lab/combat265/pair.sh`, `cmpcells.py`, `cmpp.py`; frames in `combat259/pd/out/c265<tag>_<save>`
and `o_c265<tag>`). Block 65's fights by the square's event (GEO1 65, flags & 63; the step script's ON_GOTO at 0x8836):
0 Sasha's rakshasas (0x8861, 4,4), 2 the stewards' wander count (0x8B34), 4 the dragons (0x8F6E, 5,7), 5 the minions
(0x9049, 7,5), 6 the stewards on a RANDOM 5 of 0 (0x9122, 8-10,4 and 3,8, 4,9, 3,10), 7 the beholders' lair and the
remains' TREASURE (0x913F, 9,0 and 10,1), 8 the pests after a rest (0x91ED, the room at 0-2,8-10), 10 Mahasvad (0x9348, 5,0).
- **Mahasvad** (`H_p234_mahdoor`, 6,0 W; tag `mh2`): DECLINE, YES, two pages to the fight: **17 of 17 cells**; the won
  page and block 74's pages after (THE DULCET WICKEDNESS OF GOTHMENES' VOICE ..., 'THE CLEVER TURNIPS ...') 0 px but the
  mini-map; the first menu but the first actor (dice). No camp save (block 74's pages come first; main's §7.24 has them).
- **The dragons** (main 334's `H_dgb`, 5,6 S, seven in the party; tag `dg1`): DRAGONS CROUCH ... THEY WAIT ...; then
  `m`, a turn and a bump north (5,7's north wall) re-run the square: THE DRAGONS FLY FORWARD! and the fight: **32 of 32
  cells**, the won page 0 px, the walk after but the mini-map; no pile. Won save `H_c265_palace_dragons_won`.
- **The minions** (from the dragons' won save, tag `mn1`): A LEGION OF BANE'S MINIONS STAND READY BEFORE YOU. and THEY
  WAIT ... at 7,5 E; a turn west and a bump re-run it (the fight began on the bump, not after a step off, so the run's
  extra keys went into the fight). **Combat 266** (tag `mn2`, `combat_lab/combat266`; keys to the bump
  `m Right Right Up sleep3`, no page before the first menu): **39 of 39 cells** (5 PET OF KALISTES, 29 MINION OF BANE;
  31-40 out of play at their four repeated cells in both; Combat 265's `mn1` cells, a second original run, 39 of 39 too);
  the won page 0 px, the walk after (the walking menu in MOVE: EXIT) but the mini-map; no pile. Won save
  `H_c266_palace_minions_won` (pools-route INDEX.md).
- **The stewards** (Combat 266, from the minions' won save; tag `st3`): 7,4 (event 2, `poke009F=9`), then the seed
  `dsw7DD8=c0cffbc4` and the step to 8,4 (event 6, 0x9122): RANDOM 5 is Random(6), drawn 0; then 0x8B65's band, RANDOM 7
  (Random(8)) drawn 2, refused (its bit already in [00A9]) and drawn again, 3 (the seed's third draw, as `tpseq.py`
  predicts; ours `GBR_ROLLS=0,2,3` rolled 0, 2, 3 at the same offsets). STEWARDS OF THE EVIL ONE! (19 MINION OF BANE, 10
  of them out of play): **25 of 25 cells** in two original runs (`st1`, `st3`); the won page 0 px, the walk after but
  the mini-map, no pile. The first menu 0 px when ours' first actor was the original's (`st1`/`st2`, NESSA), else the
  actor (initiative dice). Won save `H_c266_palace_stewards_won`.
- **Sasha's rakshasas** (Combat 266, from the stewards' won save; 4,4 by 8,5, 7,5, 6,5, 6,4, 5,4): her flag ([01D2] bit 1)
  was already set in this party's save ([01D2] 7, [01CD] 77; ours' bank 0 holds [A] at 0xD000 + A - 1, so `mem=D1D1:6`
  in ours, `poke01D2=6` in the original). SUDDENLY YOU HEAR FOOTSTEPS!, PICTURE 130, SASHA APPROACHES ..., her three
  pages, TELL HER? and **YES** (`sy2`: YOU TELL HER OF ELMINSTER'S REFUGE IN LIMBO., [01CD] 66) or **NO, NO** (`sn1`: HER
  EYES FLASH ..., [01CD] 77); the pages 0 px but the mini-map. RAKSHASA ARE REVEALED! (2 RAKSHASA MAH, 7 RAKSHASA
  RAJAH): **25 of 25 cells** in `sn1`; 21 of 25 in `sy2`, where four had already walked up to the party and hit it
  before the first menu (a placement check only for figures that haven't acted: `sn1` checks them). The won page, the
  pile (VIEW TAKE POOL SHARE EXIT, TAKE: MONEY ITEMS EXIT, the ITEMS list) and THERE IS STILL TREASURE LEFT ... 0 px
  (in `sy2` the party list's HP, from the hits). Won saves `H_c266_palace_sasha_yes_won`, `H_c266_palace_sasha_no_won`.
- **The beholders** (Combat 266, from Sasha's NO save; 10,1 by 5,4 ... 8,4 ... 10,2, the seed `dsw7DD8=8d8a0ad7` at
  8,4 so its RANDOM 5 drew 1, ours `GBR_ROLLS=1`; ours' [009F] set with `mem=D09E:9` as the original's poke): BEHOLDERS
  DEFEND THEIR LAIR! (11 GREAT MARGOYLE, 6 SALAMANDER, 4 BEHOLDER): **37 of 37 cells**; the page and the walk after 0 px
  but the mini-map, the won page 0 px, the first menu the first actor (dice); no pile. Won save
  `H_c266_palace_beholders_won`.
- **The remains** (from the beholders' save, 9,0; tags `rm1`, `rm2`): YOU STEP AMONG REMAINS OF PRIOR VICTIMS., THE
  PARTY HAS FOUND TREASURE / EACH CHARACTER RECEIVES 2665 (two original runs), the pile (VIEW TAKE POOL SHARE EXIT,
  TAKE: MONEY ITEMS EXIT, the ITEMS list), THERE IS STILL TREASURE LEFT ...: **every page 0 px** but the mini-map.
  `H_c266_palace_remains_taken`.
- **The pests** (event 8, the room at 0-2,8-10; a lab copy of the remains' save moved to 2,10 W in the .PTY's
  0x400-0x402, whose third byte is the raw facing 0-7): AN EMPTY CHAMBER. (1,10), YOU HEAR FAINT RUSTLING. (1,9); camp
  and REST there (the block's rest script sets [00A0] 1 on an event-8 square; no fight in camp), EXIT, the step to
  1,8: WHILE YOU RESTED, CREATURES CREPT INTO THE CHAMBER! (8 ELECTRIC SPIDER, 4 SALAMANDER, 3 PYRO SNAKE of the
  script's 8, 6, 5 and 3): **21 of 21 cells**, the won page 0 px; then 2,8: MORE PESTS CREEP FORTH! (7 CRYO SNAKE, 2
  ELECTRIC SPIDER, 2 SALAMANDER): **17 of 17**, the won page 0 px; no piles. The camp's rest pages but the campfire's
  frame (ours' lab keys wait 40 frames for its rest: `pair2.sh`, `sleep4.0`). Won saves `H_c266_palace_pests_won`,
  `H_c266_palace_more_pests_won`. **Block 65's fights are all compared.**

### 7.79 The Realms' overland: the other sites and Melvaunt's army (main 340)

Lab copies of the Player's `p225_realm` by `g340/ovsv.py` (the map square [0025],[0026]; block 17's site table at
0x99B0: 38 columns by 15 rows, the column is [0025] itself, the row [0026]; values 11-29 are sites 1-19, 30-37 the
farm and hut encounters by [00DB]'s bits; row 0 is 0x9BEA's when [0134] has bit 1, with the mountain cave at 6,0).
One step onto the site, then N and Enter, as §7.76; each against pdlab.
- **Equal but the cycled rivers** (15-16 cells a frame, the original's river phase): CRATER OF VERDIGRIS. (8,1 Up,
  `vd1`), A NARROW CAVE SURMOUNTED BY A SYMBOL OF THE SILVER BLADES. DO YOU ENTER? (27,3 Up, `sb1`), OUTSIDE THE CITY
  OF ZHENTIL KEEP. DO YOU ENTER? (2,4 Left, `zk1`), CRATER OF PHLAN. (8,4 Right, `ph1`), CRATER OF SULASSPRYN. (29,5
  Right, `su1`), CRATER OF HULBURG. (26,5 Down, `hu1`), CRATER OF ELVENTREE. (11,12 Right, `et1`), YOU LOCATE A
  TUNNEL LEADING FAR UNDERGROUND. ([019C] 1; 34,11 Right, `tn1`), STAIRS LEAD DEEP INTO THE EARTH. ([019D] 1; 32,13
  Left, `st1`), THERE IS A CAVE IN THE MOUNTAINSIDE. ([00DD] 3 and 1; 7,0 Left, `mc1`, `mc2`) and A DRAGON FLIES INTO
  AN OPENING IN THE MOUNTAINS AHEAD EXPOSING A CAVE. ([00DD] 2, `mc3`), each with NO or EXIT and back to MOVE ENCAMP.
- **Melvaunt's army** ([003B] 1, [00E0] 0; 20,4 Down): THE ARMY CAMPED NEAR THE CRATER, the horsemen, then ECL1.17
  0x84DD's GOSUB 0x9653 (the map pane [0024] 0, the 3D view [0022] 1, CLEAR_BOX) and PICTURE 113: the original draws
  the walking screen's frame, the party list, the place line and Priam in the view, the pages below (pdlab `ma1`
  k06-k14). **Ours drew nothing from there** (main.gd's walk draw returned on "no wall graphics": no map is loaded on
  the area map) and kept the horsemen's page on the map until PICTURE 240. **Fixed** (main.gd `_walls_bare_3d`: with
  the 3D view on and no wall set in a game with the map of the lands, the walking screen with the script's picture,
  else a black view): `ma1` k06-k14 0 cells, NO's FAREWELL and the map after equal but the river; the second look, YES
  (`ma2`: 'I WILL BRING A GROUP OF WARRIORS ...', NEW_ECL 50, THIS IS THE ENTRANCE HALL TO THE TEMPLE OF TYR.) 0 cells
  k06-k22.
- **The temple's laughter** ([003B] 1, [00E0] 1, [0181] 1, [00DD] 1; 20,4 Down, `ml1`): YOU LEAVE THE TEMPLE TO HEAR
  JOYOUS LAUGHTER ..., 'WELL DONE, WARRIORS. ...', then THE CRATER OF MELVAUNT ... DO YOU ENTER? NO: equal but the river.
- **Sites 30-37** (0x81F2: each once, by [00DB]'s bit; [00DB] 0 in the copy): YOU SPOT A SMALL FARMYARD. (9,3 from
  8,3 Right, `f30`), A SMALL GROUP OF HUTS LIE IN A VALLEY. (3,9 Down, `f31`), YOU SEE A SMALL PLUME OF SMOKE RISE FROM
  A KEEP. (1,2 Up, `f32`), A RUN DOWN WAYHOUSE ... (23,12 Right, `f33`), A LARGE FARMHOUSE ... (20,2 Up, `f34`), A
  SMALL STOCKADE SURMOUNTS A HILL. (14,2 Up, `f35`), YOU COME UPON A SMALL VILLAGE. (30,12 Up, `f36`), A CROSSROADS
  AHEAD HAS BEEN FORTIFIED. (12,3 Up, `f37`), each DO YOU ENTER? NO and back: equal but the river. Left in block 17:
  the road's random bands (site 0, 0x9498, YOU HAVE RUN INTO A ...: a RANDOM; the seed at DS:0x7DD8, §7.77).

### 7.80 The inner palace's TORCH, ASHES AND RUIN and AHA! WEAPONS!; LOOK's light and the area's first redraw (Combat 266, 2026-12-29; lab only, `GBR_GAME=pools`)

pdlab against ours from main 318's `g318/sv` (`combat_lab/combat266`, frames `combat259/pd/out/c266<tag>_<save>`, `o_c266<tag>`).
Block 73 on map 65.
- **The tapestries' TORCH** (`H_ta`, 9,11 S, a step to 9,12, event 19; tag `tc1`): THIS CHAMBER ALCOVE IS A MAZE ..., A CLOSER
  LOOK ..., YOU HEAR FOOTFALLS ..., MINIONS, CLUTCHING SOMETHING ... TORCH SLASH MOVE, TORCH: THE WEAVINGS ARE INSTANTLY
  ABLAZE., the inferno, OUT OF THE TAPESTRIES SPRING FIERY MINIONS! (0x9655: monsters 43, 10, 103, 43): **31 of 31 cells**;
  every page 0 px but the mini-map, the last one's picture 43 but its frame (it animates: the original's k14 and k15 differ,
  ours shows a third frame); the won page, the pile (0x976C: SLING +4, SCALE MAIL +4, LEATHER ARMOR +4, a potion), THERE IS
  STILL TREASURE LEFT ... and YOU DON'T FIND THE CRYSTAL. 0 px. Won save `H_c266_palace_torch_won`.
- **ASHES AND RUIN** (0x9740, bit 8 of [0099] after TORCH): its pile needs [0019] = 1 in the square's script, but in this block
  [0019] = 1 sends the step script (0x866A) to the objects of power (YOU HOLD 3 OBJECTS OF POWER ..., REDISTRIBUTE USE
  EXIT) before the square's event, for SEARCH on and for LOOK alike (`as1`, `as2`: a SEARCH-on step to 9,13 gives the objects'
  page and nothing after EXIT; `as3`: LOOK the same): with the objects held the pile is out of reach in the original; ours
  the same (`as2`, `as3` pages equal but what follows).
- **LOOK there, two differences fixed** (`as3`, `as4`, `as5`; ours `o_c266as5b` after): (1) after the objects' EXIT the
  original's walking menu has LOOK lit, ours CAST (EXIT's place in the script's menu): Pools' walking loop puts its own
  choice back (game.json menus `look_keeps_light`, main.gd `_end_look`). (2) The first exit after the area's load draws the
  place line again: "S 07:03 SEARCH" (the clock after LOOK's ten minutes, the travel flag still 1), in `as3`, `as4` and
  `as5`; a second LOOK's exit keeps "S 07:03" while the clock reads 07:13 (the turn after shows "W 07:13"): Talonius' Pools
  EclInit marks the display at each script load and UpdateEclDisplay redraws once for it (ecl.json rule `init_marks_redraw`,
  ecl_vm.gd `init_mark`; the held line keeps the flag's SEARCH, main.gd). After: `as5b` k01-k17 0 px but the mini-map (SEARCH
  on the row above beside it: known-differences, the place line's width). `tc1b`, `rm2b` unchanged.
- **AHA! WEAPONS!** (`H_ex`, 5,12 W, by 4,12, 4,13, 4,14, 3,14 (the clock strikes 3) to 2,14, event 41; the seed
  `dsw7DD8=63455b8e` before the last step, its RANDOM 5 drawn 0; ours `GBR_ROLLS=0`; tag `aw1`): MARVELOUSLY CRAFTED GARMENTS
  ARE DISPLAYED HERE. SEARCH HERE FOR THE CRYSTAL? YES, AHA! WEAPONS!, the treasure's page, the pile (0x992E, [00B7] 0:
  STAFF SLING, DART +3, JAVELIN +3, CLOAK OF PROT +2, LIGHT CROSSBOW +1, ARROW +2), TAKE, the ITEMS list, THERE IS STILL
  TREASURE LEFT ...: **every page 0 px** but the mini-map.

### 7.81 The road's bands: the merchant caravan (Combat 266, 2026-12-29; lab only, `GBR_GAME=pools`)

Main 340's request (completion row 3's last cell). From main 340's `H_rb1` (the lands' map, 7,10 S), keys `m`, the seed
`dsw7DD8=e4bd0ad7` before the step (its first draw 0, so block 17's RANDOM 99 at 0xBC7 gives 0 and the band comes), `Right`,
`Return` (YES), `Return`; ours' script rolls matched draw by draw to the seed (`GBR_ROLLS=0,5,0,1,1,9`, lab `rbiter.sh`):
A HEAVILY ARMED MERCHANT CARAVAN APPROACHES ... DO YOU ACCEPT? in both (k03). Tag `rb1`.

- **The stockade's page** (ECL1.17 0xAA9F: VIEW_3D 1, CLEAR_BOX, VIEW_3D 0, PICTURE 145, then THEY SET UP A TEMPORARY
  STOCKADE. and a key): in the original (`c266rb1` k05; a second look at k07, the shop's menu over the same screen) the
  frame, the party list and place line, and the merchant in the view; ours kept the lands' map under the line. Talonius' Pools
  eclvm.pas ShowPicture (read only): a picture below 240 goes in the view window of whatever screen is up, so the frame
  CLEAR_BOX drew stays though the cell is 0 again (ecl.json rule `picture_keeps_view`, ecl_vm.gd PICTURE keeps `view_held`;
  main.gd `_walls_bare_3d` reads the held view, so the bare frame draws). After (`rb1e`): k05-k21 **0 px**; k01 and k03
  233 px, the lake's colour cycling out of step (blue shades only; as 7.17's lava). Past k21 the shop takes the fight keys
  (the original's `wing`, ours' G presses) differently: not a comparison.
- **The monster band** (the seed `dsw7DD8=26b05733`, its first two draws 0: RANDOM 99 0, RANDOM 5 0; ours
  `GBR_ROLLS=0,0,6,9,0,14`, matched as above; main's keys `m Right Return Return`; tag `rb2`): YOU SEE MONSTERS IN THE
  DISTANCE. WHAT DO YOU DO? (k03: 233 px, the lake's cycling), the fight **24 of 24** cells. The first frame differs in the
  first actor (NESSA, ours HALDOR: the initiative dice) and so in the field's window, which follows the actor (as Kalistes'
  guards, 7.78). The walk after the fight (k21, k23) 233 px, the cycling. Completion row 3's road bands: compared.

### 7.82 The exhibits' other SEARCH YES pages and the WHO's Esc (main 341, 2026-12-29; lab only, `GBR_GAME=pools`)

pdlab against ours (`data/g341`: 340's tools as 341, `runpair.sh`, `oursonly.sh`; frames `g341/pd/<tag>_<save>`, `o_<tag>`).
Lab copies of main 318's `g318/sv`: `H_ex341` (`H_ex` with [00B7] 1), `H_ex341b` ([00B7] 0), `H_ex341c` ([00B7] 2), all at
5,12 W, and `H_ta341` (`H_ta` at 9,11 S with [0099] 8, the tapestries burnt). New pdlab key in g341's `shots324.py`:
`dsw<addr>=<hex>` (Combat 264's seed poke, §7.77); ours324.sh skips it. RANDOM 5 is Random(6) here (0-5, as Combat 266
found for the stewards).
- **The garments' SEARCH YES, all six outcomes** (2,14, event 41, by 4,12, 4,13, 4,14, 3,14; the seed poked before the last
  step, ours given the roll): AHA! WEAPONS! with [00B7] 1 and a roll of 0 (0x9915: 10 DARTS, 10 BOLTS twice, TRIDENT, 10
  ARROWS, STAFF SLING; `ah3`, `ah4e`) and with [00B7] 0 (0x992E, VIEW TAKE POOL SHARE EXIT: `ah5`), the found page, TAKE,
  the ITEMS list, Esc back to TAKE (or to the menu with no money), Esc to THERE IS STILL TREASURE LEFT ..., NO: **every
  frame 0 cells**. YOU GET NOTHING. with each of its five endings: roll 2 THEY EXPLODE! (`ah1`, the boot's own seed), roll 5
  THE ITEMS FALL ALL TO PIECES. (`ah2`), roll 1 ALL OF THEM FALL TO RUIN. (`cr1`), roll 3 THE PRICELESS OBJECTS TURN TO
  DUST ... (`cr3`), roll 0 with [00B7] 2 THE TREASURES CRUMBLE ... (`cr0`): **0 cells** (`cr*`'s extra keys after went
  into ENCAMP: the fire's frame, and ours' save screen, a QoL screen).
- **ASHES AND RUIN without SEARCH** (`ar2`, from `H_ta341`: the step to 9,12): the page and the walk after **0 cells**. With
  SEARCH on the objects of power come first (as §7.80).
- **Fixed: Esc and End at a script's WHO** (`ar1`, `ar3`: SEARCH on, the objects' REDISTRIBUTE). The original's Esc at WHO
  WILL HOLD BANE'S TALISMAN? SELECT took the lit member (HALDOR) and asked the ring's WHO (`ar1` k08); at the ring's, End
  End left HALDOR lit and Esc asked WILL HALDOR PUT ON THE CRYSTAL RING? (`ar3` k08-k10; the party list in k05, k06, k09:
  HALDOR white throughout); Esc at the horn's took him too (k12: HALDOR HOLDS THE TALISMAN; HALDOR CARRIES THE HORN ...).
  Second look: Talonius' Pools charhlp.pas SelectChar (read only): the loop ends on Esc, the pick cleared only when EXIT is
  offered (a script's WHO offers none), and only Up / Down (scan codes 0x48 / 0x50) step the member. Ours kept Pool's
  rule (Esc = no one, the question stays; Home / End step the member). Now Pools' ecl.json `who_esc_takes_lit` and
  `who_up_down_only` (main.gd's WHO keys): `ar1`, `ar3` **every frame equal** but the SEARCH word beside the mini-map
  (known, P78). Silver's and Curse's SelectChar read the same (not seen; their rules unset).
- **The clock's STOP and WIND** (main 318's `H_ck`, 11,10 N to 11,9, the story's pages, then STOP WIND DESTROY LEAVE; a seed
  poked at the menu). STOP (`st1`): ONLY A STONE COULD JAM THE MASSIVE GEARS., WHO WILL TRY TO PLACE ONE?, HALDOR (no
  stone): RANDOM 30 drew non-zero, THE STONE POPS OUT! THERE ARE ONLY ABOUT 74 STRIKES LEFT!, and again (73), LEAVE; WIND
  (`wd1`, seed 0: the member roll 0, HALDOR, then RANDOM 5's 4): ALL TUG ON THE HUGE SPRING. YOU REWIND THE CLOCK 4 TICKS.
  (78 strikes), then Enter at the menu takes STOP (the lit word): **every frame 0 cells** but the first view after the load
  (the copy's stale square byte, pre-main-323). Not run: a stone jamming the gears (RANDOM 0) and the waves after (fights).
- **Lab note: ours324.sh's `Esc` sent no key** (main.gd's lab key names are lower case: `esc`); it now sends `esc`. Any
  earlier g-folder run whose keys say `Esc` pressed nothing at that step in ours.

### 7.83 The clock's stone and its four waves' pages (main 342, 2026-12-29; lab only, `GBR_GAME=pools`)

- **STOP with the stone jamming the gears** (ECL1.73 0x9223-0x9348; main 318's `H_ck`, 11,10 N to 11,9, the story's pages;
  the seed poked to `00000000` at the menu, ours' first roll 0): ONLY A STONE COULD JAM THE MASSIVE GEARS., WHO WILL TRY
  TO PLACE ONE? (HALDOR), RANDOM 30 drew 0 ([00BF] 0): THE STONE JAMS THE GEARS! THE CLOCK STOPS!; Enter goes into the
  first wave (RAVENOUS CREATURES SWARM UP THE CHAIN! has no WAIT_KEY before its COMBAT; MORE FIENDS TEEM OUT OF THE PIT!
  the same between waves). Four waves won by `foesz=*` / `winq6` ([0257] 1 to 4): each THE PARTY HAS WON. EACH CHARACTER
  RECEIVES 2794 EXPERIENCE POINTS. / THE PARTY HAS FOUND NO TREASURE page, then after the fourth the script's EXIT and the
  walking menu ([01CE] 2, [01CD] 77). `g342/pd/sj1_H_ck` (to the first fight), `sj2_H_ck` (one wave), `sj3_H_ck` (all
  four), ours `o_sj1`-`o_sj3`: **every page 0 cells** (the four won pages 0 px; the rest but the mini-map), the waves'
  fields not compared (39-92 cells at each start: Combat's).
- **The four waves' fields** (Combat 269; lab `combat259/pd`, the original by `prun.sh` from main 318's save (`g318/g_ck`)
  with main 342's keys and the seed poke, a `cells` read at each wave's first party menu (`out/c269ck_H_ck`); ours by
  `ours.sh c269ck` with GBR_ROLLS 0 (the stone's RANDOM 30) and GBR_FIELDLOG; `combat_lab/combat269/tools/cmpfield.py`):
  wave 1 (13 skeletons, 10 minions of Bane, 5 medusae) **35/35**, wave 2 (21 skeletons, 10 minions, 5 medusae, 2 liches)
  **44/44**, wave 3 (38 skeletons, 10 minions, 5 medusae, 3 liches) **62/62** (the ten past the field's room off it, size 0,
  on the same cells in both), wave 4 (14 skeletons, 10 minions, 5 medusae, 4 liches) **39/39**; the original's table at
  wave 4 keeps wave 3's slots 40-62 past its end (size 0, a stale tail: the 0 ending the list is after them). The won pages
  were main 342's (2794 each). **Equal**; row 26 has no fight left.

### 7.84 The Tower of Marcus: six set fights' fields (Combat 270, 2026-12-30; lab only, `GBR_GAME=pools`)

Main 328's 7.43, 329's 7.44, 335's 7.66 and 336's 7.69 compared these fights' pages and piles "equal but the first fight screen(s)". Lab `combat259/pd`, the original by
`prun.sh` from main 336's copies (`P=g336/sv`, `H_pw1`, `H_wa1`) with main 336's keys to the fight and a `cells` read at the
first party menu (`out/c270pw_H_pw1`, `out/c270wa_H_wa1`); ours by `ours.sh` (game folders `g_H_pw1`, `g_H_wa1` from the same
copies; GBR_FIELDLOG), `combat269/tools/cmpfield.py`.
- **The portico's webs** (event 17, 0x8D96; IN THE MAIN GATE PORTICO, WEBS DROP UPON YOU!: giant, enormous and electric
  twelve giant, eight enormous and five electric spiders and two Banite clerics): **43/43**, the 33 in play and the same
  ten fled great basilisks as below.
- **The 14 warriors** (event 12, 0x8AF5, ATTACK): **30/30**, the twenty in play and, in both, ten great basilisks of an
  earlier fight kept as fled records past them (status 9, on the same cells).
- **The shambling brutes and the cultists** (7.66's two fights, main 335's `g335/sv/H_br2` and its keys, a `cells` read at
  each fight's first party menu; `out/c270br_H_br2`, ours `o_c270br`): the brutes (three bits o' Moander) **10/10 in play**,
  then five fled great basilisks in ours and six in the original past them (size 0, off the field: the stale tail of 7.83,
  no figure in play); the cultists **27/27**.
- **The inner court's guards** (7.43, main 328's `g328/sv/H_gd`, 12,10 E, `m Up`; `out/c270gd_H_gd`, ours `o_c270gd`):
  eight swordsmen, two evil knights, a Banite cleric, four margoyles: **21/21 in play**, then one fled great basilisk in ours and two in
  the original (the stale tail again).
- **The pincer** (7.44, main 329's `g329/sv/p199_pincer_door` and its keys; `out/c270pc_p199_pincer_door`, ours `o_c270pc`):
  the first wave (five evil knights, four black mages, a Banite cleric) **27/27**, the second (six red mages, four F K
  assassins, a master thief) **28/28** (each with the same ten fled great basilisks).
**Equal**; with 7.43, 7.44, 7.66 and 7.69 the court's and ground floor's six set fights are compared from the page to the
pile; the stale tail of fled records past the figures in play is one longer in the original in two of six (never a figure
in play).

### 7.85 The partly rows' open fights: the Steading, the Fire Giant Cave, Kalistes' Temple, the arena's later rounds, the Parlor (Combat 271, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat271`: lab copies by its `mksv.py` (main's, writing to `combat271/sv`), placed one square before each event's square and
facing it, flags poked only to open the event; `both.sh <copy> <tag> "<keys>"` runs the original (`combat259/pd/prun.sh`, :85,
`cells` at the first party menu, `xpall`, `foesz=* wing`) then ours (`ours.sh`, :86, GBR_FIELDLOG) and `cmpfield.py`;
`won.py` matches the original's frames from the win on to ours' (320x200 pixels). Every fight's first-round cells are
compared figure by figure (names by `xpall`); "in play" leaves out the stale fled records past them (status 9, size 0: the
ten great basilisks every lab copy carries).

- **Row 7, the Hill Giant Steading (block 21), the twelve COMBATs not reached** (main 323's `g323/sv/H_zr`; keys
  `m poke00A1=0` then the event's): the guard room (9,14, 0x8812: six ogres, three ogre mages, an iron golem) 26/26; the hill
  giants' insult (7,13, [0115] 128, YES: ten hill giants) 26/26; the assassins (5,10, NO: eight) 24/24; the Fire Knife
  commander (3,9: ten assassins, two fire giants) 18/18 in play; the ogres and ettins (7,9, [0114] 0, ATTACK ETTINS: seven
  ogres, two ogre shamans, eight ettins) 33/33; the cloud giants (9,10, [0114] 3: five, two shamans, two mages) 15/15 in
  play; the otyughs (15,6: a greater, three, three neo, four carrion crawlers) 27/27; a private room (3,12, YES; the band
  by a RANDOM 2: five rogues and three master thieves in both, 24/24; a second run gave the original six swordsmen and
  four evil knights, ours the same with that roll forced (lab GBR_ROLLS 0), 26/26); the rear guard's ATTACK (3,6: eight hill giants, two ogres) 16/16 in play; the
  monsters springing from every corner (5,0, ATTACK: seven hill giants, seven ettins, five ogre shamans) 35/35; the
  antechamber's dragons (11,1: a black, a white) 18/18. Every won page (THE PARTY HAS WON. EACH CHARACTER RECEIVES ...,
  the pile's VIEW TAKE POOL SHARE EXIT and VIEW where there is one) and the walk after **0 px** but the mini-map; past
  the pile's EXIT (THERE IS STILL TREASURE LEFT ... NO) the commander's YOU FIND A LETTER ON THE COMMANDER'S DESK. and
  journal 83, the cloud giants' CONGRATULATIONS THE PARTY GAINS EXPERIENCE! equal too (ours run apart with one more
  Return: its win macro stops a frame earlier, on THE PARTY WINS.; a lab matter). The
  dagger's and the vault's COMBATs (0x961F, 0x9C5D) are treasure pages (no monster loaded; main's §7.50). The wanderers'
  bands (0x8657, RANDOM) not run.
- **Row 8, the Fire Giant Cave (block 32), the fights Combat 262 left** (main 321's `g321/sv/H_fA`): the fire giants at the
  door from the corridor (11,1, FALL AWAY ...: eight fire giants, two shamans, three fire elementals) 29/29; the mage's
  escape and her guards (10,4: seven fire giants, six assassins) 19/19 in play; FIRE GIANTS BLOCK YOUR WAY. (13,12: ten)
  26/26; GUARDS SURROUND YOU (2,3, [0134] 128: eight fire giants, four salamanders) 28/28; the dragons (0,2: a green, two
  red) 19/19; the assassins' table, ATTACK (11,10: ten) 26/26; the assassins dressing their knives (13,9: six) 22/22. Won
  pages and the walk after 0 px but the mini-map and the place line's known wrap (§7.26). The same giants from the room
  behind (12,2 S to 12,3, FIRE GIANTS POUR OUT ... 'THE MAGE WARNED YOU!'): the script sets [002E] 1 there (2 at FALL
  AWAY), the party surprised, so every foe acts before the party's first menu: five `cells` reads at that menu gave five
  layouts (17 to 22 of 29). A second look with the field polled from the fight's start (lab `sendburst0` then `cells`
  every 0.3 s, `c271fp6`, `c271fp7`): at the first read 28 of 29 on ours' cells, the 29th the first mover already off
  its square (a giant at 22,11 for 21,13 in one run, another at 18,13 for 18,12 in the other; each on ours' cell in the
  other run), then the foes step in one by one. **Equal**; ours' surprise flag (combat.gd surprise_flags, the party's
  bit) gives the same first round. Not run: the wanderers (0x82D1, RANDOM) and the medusae or spiders
  of the three rolled squares (0x9D3A, RANDOM 99).
- **Row 15, Kalistes' Temple (block 69), the four set fights main 334 and Combat 263-264 left** (main 334's `g334/sv/H_al`,
  [009E] 0 so the guards' roll waits): the slaves' guards, RESCUE (11,10 E to 12,10, [0272] 10: three drow priests, five
  sorceresses, a drider) 25/25; the second group, YES (12,5, [0272] 12: eight priestesses, two champions, a pet of
  Kalistes, a drider) 28/28; the squad at the long table, ATTACK (14,3 N to 14,2, [0272] 0: six priests, six
  priestesses) 28/28; the attendant's alarm (4,10 W to 3,10, [026D] 32: two champions, six priestesses, two driders)
  26/26. The won pages, the pile (VIEW TAKE POOL EXIT, VIEW, the items) and past its EXIT (SOON ALL THE SLAVES ARE
  GATHERED OUTSIDE THEIR PENS. and the walk) 0 px but the mini-map and the place line's known wrap. Not run: the spider's and the pet's
  wanderers (0x8DCA, 0x8EC6: RANDOM 99 into [00BF] just before the compare, as the guards' roll).
- **Row 23, Mulmaster's arena, the later rounds** (ECL1.26 0x8C87: round [00BF] from 1 to [00A6], each round's monsters from
  the tables at 0x989A-0x98B2; main 322's `H_arhp` as `combat271/sv/ar4` with [00A1] 1; the original's [00A6] poked to 4 at
  the barriers' page, ours given lab GBR_ROLLS 2): round 1, two black dragons, 18/18; round 2, four purple worms and four
  displacer beasts, 24/24; round 3, three salamanders and seven pyro snakes, 26/26 (two original runs, `c271arA`, `c271arB`,
  against ours' `c271ar`); each round's won page and THE CROWD CHEERS. ... 'THE NEXT ROUND!' as round 1's (§7.74). In two
  original runs of four a QUICK member threw a dagger in round 1 (THE PARTY HAS FOUND TREASURE, the pile; ours none):
  Combat 263's lab note, not a rule; it shifts the keys, so round 4 (four of monster 51, five of 32: [00A6] 4 needs [00A1]
  bit 0) was not read in the original (two tries, both with the pile).
- **Row 18, Kalistes' Parlor (block 82; the upper level geo 82 from the Player's `H_p178_foyer`, the lower geo 84 from
  main 334's `H_od`)**: the chute (5,13 S to 5,14, [01F7] 0: PETS AND SPIDERS SWARM UP THE CHUTE ..., two pets, four giant
  spiders, four phase spiders) 17/17 in play, then THE CHUTE IS CLEAR. DO YOU WISH TO JUMP DOWN? and YOU LAND WITH A THUD
  0 px but the mini-map; the guard room (3,14 W to 2,14: four priests, four priestesses) 25/25; the roomful of drow (12,14 E
  to 13,14) 25/25; the late worker, ATTACK (11,9 E to 12,9, [020C] 0: HE'S STILL HERE ..., an ogre and six sorceresses)
  23/23; the pets (6,14 W to 5,14, [01F7] 0: PETS SCURRY ABOUT. THEY ATTACK!, six) 12/12 in play; the lower level's
  wanderers (6,5 W to 5,5, event 20, 0x963C: [020E] steps through six bands, poked 1-6): DRIDERS! (six) 22/22, PHASE
  SPIDERS! (six) 22/22, SPIDERS! (six electric, four stone) 26/26, MORE SPIDERS! (four electric, three stone, two gaze)
  25/25, MEDUSAE! (six) 25/25, SALAMANDERS! (six) 22/22. Won pages and the pile 0 px. The kitchen (3,1 W to 2,1: YOU'VE FOUND THE KITCHEN. ... from block 84, STORM CRIES OUT., RESCUE, GUARDS, PETS AND
  SPIDERS ARRIVE.: four pets, six drow sorcerors, two gaze spiders) 29/29; DRIDERS AND SPIDERS ARE UPON YOU! (13,1 S to
  13,2, after block 84's page: six driders, four stone spiders) 27/27. Won pages and the pile 0 px. Not run: the slaves'
  guards (0x94AF, 0x95C6: through block 84's pages), the driders of 0x933C, the basilisks (0x99D5) and 0x9BB1.
**Equal**, 39 fights (12, 8, 4, 13 and 2 by row, and the private room's second band): no placement, won page or page after differs (main path: rows 7, 8, 15, 18, 23 of the Pools completion
list). Code change: none. Open: the wanderers' bands and rolled squares (RANDOM) in blocks 21, 32 and 69; the arena's
round 4; the Parlor's slaves' guards, the driders of 0x933C, the basilisks, 0x9BB1; row 16's Web fights not yet listed one
by one against Combat 262-264's.

### 7.86 The Web's other fights, the Parlor's last four, the wanderers of blocks 21, 32 and 69; TREASURE adds (Combat 272, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat272`: `run2.sh <copy> <tag> "<keys>" [offset]` runs the original (`cells` at the first party menu, a peek of the
band index [00BF]) and then ours with that roll forced (lab `GBR_ROLLS`; `GBR_ROLL99`, a lab hook in `combat259/pd/proj`
only, answers every RANDOM 99, so the Web's wander rolls on the way miss in ours as the poked counter keeps them away in
the original), then `tools/cmpf.py` (slot by slot; "in play" leaves out the stale fled records both sides carry).
`tools/webwalk.py <site> x y` walks block 83 from a site's entry (main 326's area-map copies `g326/sv/H_*`, one per
site), `tools/webev.py` lists each site's events, `tools/cpsv.py` / `tools/mksv.py` make the lab copies. Won pages by
`combat271/won.py`: every one below is 0 px but ours' mini-map unless said.

**The Web's sites (row 16, block 83; one map for all seven, [01E8] the site).** Its COMBATs: the fights load their monsters
in the subroutine 0x9BEC (three kinds from 0x9D6E / 0x9D74 / 0x9D7A by the band [00BF], counts from 0x9D80 by [009B] +
[0216]: 0 or 18), so `fights.py` marks them treasure pages; the true treasure pages are 0x8BC5, 0x8F34, 0x932D, 0x94A1,
0x9518, 0x98DC, 0x9982, 0x99EA (no monster). Combat 262-264 compared eight (the village's trapdoors, both bands; the
ramparts' spiders at 3,5; the chase; the stockade's SING; the forest village's wall; HELP HER? NO; the dwarf clothes; the
cocoons). The rest, each against one original run with its band given to ours:
- the ruined city's 1,9 (0x8D25, DROW GUARDS FALL UPON YOU!, band 5) 17/17; its large patrol at 5,6 (DISGUISE YOURSELF? NO,
  0x8ECA, [009B] 1, band 4) 15/15; the spiderlike structure's guards at 8,8 (0x8FE5, band 4, [009B] 1) 23/23, its patrol at
  8,7 (THEY SPOT YOU!, band 5) 15/15, its 8,4 (0x96D0, band 5) 17/17; the forest village's 8,7 (0x9006, band 5) 17/17;
- the forest village's funnel web at 8,8 (INVESTIGATE FURTHER? YES, WHO CLIMBS IN?, ENTER: YOU RUSH IN AND ENCOUNTER
  SPIDERS!, 0x92BF) 18/18, **its won page differed and is fixed** (below); the temple's 5,2 (SPIDERS DRAG SOMETHING UP A
  WALL. STOP THEM? YES, 0x939E, band 0) 18/18; the ramparts' stash at 6,1 (DO YOU TRY TO GET THEM? YES, AS YOU TRY TO SHAKE
  THE STASH LOOSE, SPIDERS RAIN ON YOU!, 0x9A78, band 1) 15/15; the ruined city's trapdoor at 3,1 (LIFT IT?, ELFIN CHAIN,
  the pile's EXIT, SPIDERS BOIL OUT OF THE HOLE!, band 0) 13/13; the village's pickpockets at 5,2 (THROW IN WEBS, [009B] 1,
  SPIDERS ATTACK!, band 1) 22/22; the stockade's fresh dirt at 2,9 (DIG, the weapon, DIG DEEPER? YES, A CAVE!, ENTER? YES,
  SPIDERS ATTACK!, band 0) 18/18;
- the Eyes of Kalistes at the first arrival (lab copy with [0213] 0 and [021D] bit 0 clear: YOU EMERGE FROM THE POOL ...,
  DID YOU HAVE HELP AT THE TEMPLE? NO, 'METHINKS YOU TAKE UNDUE CREDIT.', SPIDERS FALL UPON YOU!, 0x83DD, band 0 with
  [0216] 1) 24/24, then MORE SPIDERS APPEAR. ... SLIP AWAY and THERE SEEMS LITTLE ELSE TO FIND HERE. equal;
- YOU ARE DISCOVERED! (the wander, 0x9AAA then 0x9C98's RANDOM 5): see the last item.
- **The wander count is equal step by step** (a second look at its rule): the ramparts' walk to 6,1 without pokes, the
  original peeked after every step (`c272wc`), ours printing its RANDOM 99s (`c272wcu`): [009C] is 1 at the entry, adds 1
  on each square whose code has no event in the site, rolls from 10 on (0,3, 1,3, 2,3, 2,4, 5,4, 5,3, 5,1), skips 1,9,
  2,9, 3,4, 4,4 and 5,2: the same squares in both.
- Not compared: block 80's band fights on the area map (an outdoor field, parked as Pools' outdoor field cell by cell).

**Fixed: a TREASURE adds to what earlier ones made** (content/pools ecl.json rule treasure_adds; scripts/ecl_vm.gd
_treasure_by_ids; Talonius' Pools eclvm.pas EclTreasure, read only: money added, items put at the list's head, the list
emptied only by CLEAR_MON, a fight's end or a shop). The funnel web's fight is made by three TREASUREs (0x929C item 149, a
+4; 0x92A7 item 130, +3; 0x92B2 two of item 110, +3 each): the original's THE PARTY HAS WON. EACH CHARACTER RECEIVES
**2967** (`c272f88` k47: the spiders and all 13 pluses), ours 2567 (only the last TREASURE's two items); after the fix
2967, the pile and its items 0 px (`c272f88x`). The only Pools event with more than one TREASURE before a COMBAT (a scan
of every block). Death Knights unchanged (not seen).

**Row 18, the Parlor's last fights (the lower level, main 334's `H_od`, [020B] poked):** the slaves' guards, BEFORE YOU CAN
SPEAK, THE GUARDS RETURN!, come at the first slave room entered ([020B] 4): the women first (5,2 N to 5,1, Arta's 'HELP
THEM, PLEASE.', block 84's page: four drow priests, four wizards, two driders, 0x94AF) 16/16, the men first (9,2 N to 9,1:
two electric spiders, four priestesses, four sorcerors, 0x95C6) 16/16; DRIDERS. YOU SHOULD HAVE KNOWN ... (14,4 E to 15,4,
[020B] 1, THE END OF YOUR DESCENT ..., 0x933C) 18/18 (the won page not read: the original's win macro left that fight
running); the eggs' NOTHING (2,5 S to 2,6, AS YOU EXAMINE THE EGGS, THEIR NURSEMAIDS COMES BACK., BASILISKS., 0x99D5,
fifteen great basilisks) 21/21, then DURING BATTLE YOU INADVERTENTLY CRUSHED HER EGGS., THE COMMOTION BRINGS SOMEONE.
and Kalistes' fight equal (ours' won page fell between two shots); DESTROY's pages (CONGRATULATIONS ..., NO EGG REMAINS
WHOLE ..., to Kalistes) equal. 0x9BB1 is the drow slave's fight, Combat 263's 27 of 27 (§7.74): not open.

**Row 23, the arena's round 4** (four ettins and five ogres): the original's round 1 poked to round 4's monsters at the
BARRIERS page ([00BF] 4, [00C0] 51, [00C1] 4, [00C2] 32, [00C3] 5; `c272a4a`, `c272a4b`, the same field twice).
Ours played rounds 1 to 3 to reach it (lab GBR_ROLLS 2: [00A6] 4; `c272a4w`, more win keys
per round): **15 of 15** against both, the party in the same cells after three won rounds as at a fresh start.

**The wanderers by the seed poke** (rows 7, 8, 15; the original's seed at DS:0x7DD8 set before the step, §7.77; ours'
rolls given, the counter poked into the lab copy for both):
- **The Steading (block 21, 0x85DC)**: [00A1] 19, so the step makes it 20; d100 at most 10; north of row 10 the band is 3 +
  d5 (bands 3-7 from 4,4 S: carrion crawlers and neo-otyughs 15/15, medusae and displacer beasts 17/17, evil knights
  and swordsmen 16/16, rogues and master thieves 14/14, black mages and swordsmen 14/14), south of it the band is the
  running count [00A0] (from 6,11 S, [00A0] 0, 1, 2: twelve ogres and an ogre mage 19/19, eight hill giants 14/14, eight
  ettins 14/14).
- **The Fire Giant Cave (block 32)**: the wanderers (0x82D1: [00A1] 19, d100 at most 5, the band d4; from 5,4 S: 5 of
  monster 76, 6 of 5, 7 of 74, 6 of 47) 11/11, 12/12, 13/13, 12/12; the three rolled squares (0x9D3A: d100 under 50 the
  spiders, else ten medusae): 8,8 spiders 18/18 and medusae 16/16, 9,14 medusae 16/16, 2,0 spiders 18/18.
- **Kalistes' Temple (block 69)**: the spider and two mages (1,7 W to 0,7, [009A] 4, 0x8DCA, DO YOU ATTACK? YES) 9/9; the
  pet and two guards (4,2 E to 5,2, 0x8EC6) 9/9.
- **The Web's YOU ARE DISCOVERED!** (the ramparts' walk without pokes to 0,3, where the count first reaches 10 in both
  (above), the seed 0x1000007D: d100 0, then 0x9C98's band 3): four driders, four drow wizards, two large iron golems
  17/17 (`c272rd3`).
Won pages: 0 px but the mini-map for every one read.

**Equal**: 37 fights' placements (main path: the Pools completion list's rows 7, 8, 15, 16, 18, 23); one difference
fixed (the funnel web's share, a code change). Open: none in these rows' fights but the parked outdoor fields.

### 7.87 The Dragons' Aerie's fights; an init's LOAD_FILES map measured for SPRITE_START (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (Combat 272's `run2.sh`, `tools/cmpf.py`, `tools/mksv.py`; `tools/pre.py tx ty` the square and facing
one step before a square of block 33; `tools/won2.sh` the won pages). **Block 33's square events** are ECL1.33 0x824D's
ON_GOTO by the square's code from 0 (0x82DE codes 0-4, the wanderers' zones; 5 the scroll; 6 the duel hall; 9 the
dracoliches; 10, 11, 13, 14, 16, 19, 26, 30 the rooms below; 15 the pit; 17 the gate; 23-25 the caches). Copies of
Combat 262's `H_c262_aerie_duel_won` (7,6 S) put one step before each square (mksv), each fight against one original
run:
- **the duel hall** (code 6; the visit count [0143], 0x84E5's ON_GOTO from 0; [00A2] 0 to fire): visit 2 is THE HALL
  STILL REEKS ... alone (no fight: CLEAR_TEXT_EXIT ends it), visit 4 DRAGONS FILE IN FROM THE DOORS OPPOSITE OF YOU
  (0x88DC, two white, two green, one black) 12/12, visit 8 DRAGONS ARE SPARRING (0x8A35 to 0x9DDB, 3 and 2) 17/17,
  visit 11 YOU COME FACE TO FACE WITH A DRAGON! (0x8ADE) 7/7;
- the white dragon and Modthryth's followers at 4,1 (from 3,1 E: journal 67, THE DRAGONS FEEL YOUR BODY WARMTH ...,
  0x8E0B) 18/18; the arguing dragons at 4,14 (0x9036) 11/11; the black dragons' homage at 11,1 (YES, 0x9142) 12/12; the
  amphora at 11,15 (journal 61, 0x92CE) 10/10; Modthryth's snakes at 5,4 (0x964E) 14/14; the white dragons at 0,1
  (0x96F6) 9/9; the imprisoned green dragon at 0,6, ATTACK ([002E] 2) and SET IT FREE ([002E] 1) (0x9834) 7/7 each;
  Modthryth at the archway, 15,6 (0x9940) 17/17; the dracoliches at 8,1 (the Player's `H_p169za_dracolich_buffed`, [0141]
  0; 0x8C89) 9/9;
- **the wanderers** (0x82F1: [009F] 25 steps on codes 0-4, [009E] under 7, RANDOM 99 under 6, RANDOM 5 the count,
  the zone the square's code; code 0 rolls the two kinds again), by the seed poke (DS:0x7DD8) and ours' given rolls,
  [009F] 24 and [00A4] 0 in the copy ([00A4] 6, the duel hall's, takes the zone's air text instead of the roll): zone 1
  (two white kinds) 10/10, zone 2 (black) 10/10, zone 3 (green) 8/8, zone 4 (blue) 10/10, code 0 with both kinds 0 and
  both 5 10/10 and 11/11;
- **the arrival** (the overland's 0,1 W from the Player's `H_p168w_aerie_door_buffed`: MOVE, Left, THERE IS A CAVE IN
  THE MOUNTAINSIDE. DO YOU ENTER? YES; WARNED OF YOUR COMING, DRAGONS RUSH TO DEFEND THE AERIE., 0x9DF9 with 1 and 1):
  **differed and is fixed** (below); after the fix 14/14 (`c273arr3`, the original with another seed: the same cells).
Won pages: 0 px but ours' mini-map for every one; the item lists after a win differ only by the known key offset of ours'
win macro (one Return behind: the original's READY had turned the lit item). Not fights, not compared here: the caches
(codes 23-25, SEARCH on), the sword in the bones (11,10), the locks' menu, the dying dragon's menu.

**Fixed: SPRITE_START in an init measures the map LOAD_FILES named** (scripts/main.gd _open_ahead, the shared core, small;
Talonius' Pools eclvm.pas EclLoadFiles loads the map at once and EclSetupMonster measures from it, read only). The Aerie's
init (ECL1.33 0x8028 LOAD_FILES 33, the party put at 8,15 N, 0x8066 SPRITE_START 27, 1, 255, 1) gives the arrival's
dragons the distance 1: the original's cells 22,7, 20,7, 18,7, 20,5, 18,5, 16,5, 17,3, 15,3 (`c273arr2` and `c273arr3`,
two seeds); ours measured on the last area's map (the walking screen changes maps only after the init): distance 0, the
dragons at 24,12 ... beside the party (seeds 1-3 the same). With the distance forced to 1 in the lab ours placed them on
the original's cells; after the fix the same with no force. Every game (the map switch after the init is ours alone).

**Equal**: 20 fights' placements (row 9, main path); one difference fixed (the arrival's distance, a code change).

### 7.88 Thorne's Cave's and Zhentil Keep's fights; Load3DMap's map id in [00C6] (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` as §7.87 (`tools/pre2.py blk sx sy sf tx ty [facing]`: the square before a square of any block).
**Thorne's Cave** (row 10, block 34; ECL1.34 0x81D1's ON_GOTO by the square's code; copies of main 323's
`H_p170b_arrival_won`, 1,13 S): DRAGONS RUSH THROUGH THE DOOR (6,9, 0x8C6A) 9/9; 'TO THE GATE! IT IS TIME!' (13,1,
0x8CE6) 10/10; the dragons gathered for the final blast (5,1, 0x8F1C) 10/10; 'COMMON THIEVES' (9,0 S to 9,1, 0x8FC9) 9/9;
ALERTED TO YOUR INTENTIONS (2,5, 0x9020) 9/9; Thorne (4,7: YES, 0x9234) 14/14; the purple worms (13,10, 0x95FB) 9/9; the
dragon stuffing its hole, ATTACK (15,12, 0x96DB) 7/7; the dragons wing to wing, NO ([0150] 17, the second blast; 7,14,
0x981A: six of the sixteen placed in both) 14/14; the umber hulks (1,12, 0x9C80) 11/11; the wanderers (0x8265: [009E] 25
steps, [009F] 0 the rogues on RANDOM 99 under 6 by the seed poke, 0x82D0) 14/14 and ([009F] 1, no roll) the two
dragons 8/8. Won pages 0 px but ours' mini-map and the known key offset (Thorne's pages, the hole's and the rogues'
piles: the same pages one key apart). Not compared: the arrival from Limbo (0x80EF, an init's SPRITE_START as the
Aerie's, §7.87; the Limbo save's boot in the lab stopped on an item list), the vault's and the old man's piles.

**Zhentil Keep** (row 11, block 19; copies of the Player's `H_p171a_zk_inside`, 8,15 N): the gate toll's ATTACK at 3,4
with [0208] 0 (eight drow priests, 0x8ACF) 14/14 and 1 (ten Zhentil warriors) 16/16; the barracks at 11,6, NO ([0208] 0,
0x976A) 14/14, and [0208] 1 (ZHENTARIM GRAB THEIR WEAPONS., 0x97E4) 18/18; the street's first random scene by the seed
poke ([00A9] 11, RANDOM 99 under 10: DROW ARE SHOVING AN OLD MAN ..., ATTACK, 0x86FA) 12/12; the wagon's SNEAK AWAY? YES
(7,8, [0190] 1, RANDOM 99 under 15: SOME DROW SPOT YOU ..., 0x8E00) 17/17; GUARDS RESPOND TO THE ALARM ([00F9] 1, [00A7] 1,
0x82D6 LOAD_MON 79, [00C6]): **differed and is fixed** (below), after the fix 28/28 (`c273zal2`). Won pages 0 px but the
mini-map. Combat 262 had the wounded man's drow (23/23).

**Fixed: each read of a 3D map writes the map's id into [00C6]** (content/pools ecl.json rule loaded_map_cell;
scripts/ecl_vm.gd mark_loaded_map, LOAD_FILES; scripts/main.gd the saved game's load; both the shared core, small;
Talonius' Pools view3d.pas Load3DMap: areaState.loadedMapId, types.pas TAreaState at bank offset 0xC5, saveload.pas
LoadGame, read only). ECL1.19 uses [00C6] for the alarm's guards (5 from its init, 3 more each alarm). From a load of
`H_p171a_zk_inside` the original's [00C6] is 19 (peek after the load, `c273zalp`; with the save's byte changed from 5
to 7, still 19, `c273zalq`): 22 ZHENTIL WARRIORs (`c273zal`, `c273zal2`); ours read the save's 5: 8. The first entry
keeps 5 (the init writes it after its LOAD_FILES); entering from the tower (0x8040 skips that write) gives 19 too.

**Equal**: Thorne's Cave 12 fights, Zhentil Keep 7 (main path); one difference fixed (the alarm's count, a code change).

### 7.89 Manshoon's Tower's fights (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batch F, `run2.sh`: the original's cells after the fight opens against ours' GBR_FIELDLOG). Block 48,
copies of `H_c263_manshoon_ambush_won` (level 2) and the Player's `H_p171c_tower_court`:
- level 2: the dragons (4 black, 4 green, 1 red; from 12,9 W and 14,9 E, [0163] 18) 15/15 and 15/15; MANSHOON'S
  SCREAMING FANATICS ([0163] 24, NO) 17/17; the spiders ([00A8] 1: gaze, giant and stone spiders, the PET OF KALISTES)
  22/22; ZHENTIL GUARDS STAND THEIR GROUND. ([0163] 10, YES) 20/20;
- the gate's alarm (0x87A1, SPRITE_START 79, 2, 255, [0167] then SPRITE_ADVANCE; the ways 6, 5 and 12) 20/20 each.
  The first runs of 6 and 5 read 18/20: two warriors next to the party, but they had moved on their initiative before
  the frame (the original's second runs `c273arm_11`, `c273arm_12`, read with the arena dump straight after the
  start: 20/20 each, the two at ours' 34,13 and 32,11, 33,18 and 20,7);
- EVIL FORCES HAVE GATHERED! (0x90C4, by the seed poke: evil knights, evil champions, greater otyughs, fire giant
  mages with the Zhentil warriors and mages) 20/20 each; the evil clerics (0x92FF) 19/19;
- the servants' bands (0x8614, [009A] 0, seven bands by the seed poke and GBR_ROLLS: ettins and ogre mages, fire
  giants, ettins and greater otyughs, otyughs, Zhentil warriors, red mages, dark lords) 12, 12, 13, 13, 14, 14, 12 all
  equal.

Won pages 0 px but ours' mini-map and the known key offset (the item list's first YES/NO, 18,40-40,47, one key
apart). The Zhentil guards' left-over slots: the original keeps one more stale basilisk slot after the in-play ones
(25 against 24; none placed, not seen).

**Equal**: Manshoon's Tower's 20 fights (main path); no code change.

### 7.90 Myth Drannor's fights (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batch G, `run2.sh`), copies of `H_p194_md_door` (block 66, [01D7] 1, the rest of the flags 0), one
step before each square: the elf at the table (10,7): APPROACH (0x8DBF SPRITE_START 255, 2, 70, 1) 8/8 and CHARGE (no
SPRITE_START in the event) 8/8; the spectres (3,10, 0x8E3D) 13/13; RAKSHASAS APPEAR AROUND YOU. with the knights (8,4,
0x909B) 21/21; the rakshasas by the knights' bodies (14,1, 0x9218) 13/13; the knight on the table (7,15, 0x9434) 21/21;
MONSTERS ARE WAITING IN AMBUSH. at 1,3 (0x957E, [00BF] 8: giant and enormous spiders, the knights on the party's side)
23/23; the altar's rakshasas and Banite clerics (3,14, 0x98D0) 23/23; Tyranthraxus (5,1, 0x9BEB) by ATTACK 20/20 and by
SMASH GLOBES (the 750 experience first) 20/20; the dracolisks (0x8BD9: [00A1] 25 steps, RANDOM 99 under 11 by the seed
poke) 14/14. Won pages 0 px but ours' mini-map, the fights' dice (the hit points) and the known key offset (the
treasure's and Tyranthraxus' last page one key apart).

The alcove's knight (4,6, 0x921A) from a copy with the bank's byte [0010] 1: **differed and is fixed**. The original
showed the elf's menu, DETECT MAGIC / APPROACH / CHARGE / LEAVE (`c273dal` k03), though a peek after the step read the
byte 1 (`c273p10`); ours took YOU PENETRATE THE RAKSHASA'S ILLUSION. DO YOU ATTACK? **Fixed: a script's read of [0010]
answers whether any creature has Detect Magic's effect** (content/pools ecl.json rule detect_magic_cell; scripts/ecl_vm.gd
_value, the shared core, small; Talonius' Pools eclmenu.pas ReadGbvm, bank offset 0x0F, read only; a write still goes to
the bank). ECL1.66's elf (0x8CC3) and alcove, and ECL1.69, read it: with Detect Magic up the original goes straight to
the illusion's page. After the fix the alcove's menu is the original's, and DETECT MAGIC, then ATTACK, fights the same
rakshasa 8/8 (`c273dal2`). Not compared: the alcove's YES path with Detect Magic up (0x92D8), the rest fights
(basilisks, trees: 0x856D, 0x8596).

**Equal**: Myth Drannor's 12 fights (main path); one difference fixed (the [0010] read, a code change).

### 7.91 The Tower of Marcus' other fights (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batches H and J): ALL AROUND, VICIOUS TREES (the garden, block 70, from main 328's `H_gd` at 5,9 W,
RANDOM 5 0 by the seed poke, 0x86B8) 12/12; DROW! ODDLY, THE DARK ELVES DO NOT STRIKE., ATTACK (5,5, main 336's `H_wa1`,
0x969D) 14/14. The upper levels (block 71, copies of main 329's `p199_pincer_door`): the rooms' events (codes 9 and up)
run only when the on-move's table (0x989F by [0032], the wall ahead before the step) gives [009C] 1, so through a door;
the copies set the save's wall byte 0x403 too (mksv `0404=1`; the first runs, with the byte left, ran nothing in either
game, `c273pk` peeked [009C] 0): YOU CATCH THE OTYUGHS! (12,5 S, [00A1] 1, [016F] 3, 0x8862) 15/15; EVIL MAGES LEAP UP!
(the woman, 3,12 N, 0x8D49) 23/23; MORE MOANDER BERSERKERS! (11,13 W, 0x8F34) 14/14; the icy visage's ENTHRALLED (5,12 E,
0x9440) 20/20; THE OTYUGH ARMY! (11,10 W, 0x9585) 29/29. Won pages 0 px but ours' mini-map and the known key offset.
Not compared: the wanderers (0x85D9, 0x864B).

**Equal**: seven fights (main path); no code change.

### 7.92 The Descent's fights, cell by cell (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batches K and L). Main 330's copies (`g330/sv`, HP 255): the captains at 9,3 (`H_cap`, 0x9298) 11/11;
DROW WARRIORS! ([018F] 2, `H_capw`, 0x9991) 12/12; the abbess's sorceresses (`H_abbhp`, 10,6, 0x98F0) 12/12 and, after
that fight won, EXIT and NO, THE ABBESS DEFENDS HERSELF! (0x996A) 12/12 (ours' cells from its second fight, `cmpf2.py`;
ours needs longer pauses between the won pages' keys, `c273eabb2`). Copies of `H_p172s_wagon_door` ([009A] 60, [00A7] 0,
[00A0] the facing; the rooms' events, codes 18 and up, through a door: the save's wall byte 0x403 set): THE SHARP-EYED
DROW SPOT YOU! (3,1 W, 0x897F) 15/15; DROW BLADES BLOCK YOUR WAY., FIGHT (7,7 E, 0x987D) 16/16; YOU NEARLY COLLIDE WITH
ZHENTIL WARRIORS (8,2 W, 0x9687) 14/14 (the first run's 13/14: a warrior had moved on its initiative; the original's
second run, read one second after the step, `c273ezh2`, has it on ours' 25,11); THE CHAINS SPRING OPEN! ([0195] 4, 12,4
E, 0x974A: seven umber hulks and 27 more, 38 figures in play) 38/38. Won pages 0 px but ours' mini-map and the known key
offset; the sorceresses' stale tail one longer in the original (not in play). Not compared: the second waves (NOW
SPIDERS RUSH YOU!, NOW DROW ASSAIL YOU!), the cleric's ATTACK (0x95EE), Traned's ambush (0x9158), the archers and the
patrols (the wanderers).

**Equal**: nine fights (main path); no code change.

### 7.93 Silk's fights, cell by cell (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batch M), main 330's and 338's copies (HP 255): the dice room (`H_dc`, 12,15, block 71 on map 68,
0x83BA) 16/16 (the first run's 15/16: SILK, the party's seventh, had moved toward the drow on her initiative; the
original's second run, read a second after the fight opens, `c273sdc2`, has her on ours' 27,11); the alchemist's
laboratory, ATTACK (`H_lab`, 14,5, 0x8AC6) 15/15; the prison post, YES (`H_pg8`, 14,12, 0x8235) 15/15. Won pages 0 px but
the known key offset; the stale tails one longer in the original in two (not in play). Not compared: the guard
station (0x8958, its RANDOM 2), the pets and spiders of block 68 (0x95A7, 0x9613), the golem (0x97A8), the patrols.

**Equal**: three fights (main path); no code change.

### 7.94 Dark Phlan's fights, cell by cell (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batch N), main 335's copies (`g335/sv`, HP 255) and keys to each fight: the treasury's vampires (`H_tr1`,
0x8AB9) 19/19; the mausoleum (`H_ms1`, 0x8C33) 12/12; the escort (`H_es1`, 0x88EA) 17/17; the park (`H_pk1`, 0x8A54)
10/10; the minions in training (`H_mi1`, 0x8BBC) 14/14; the drow and the gown (`H_gw1`, 0x8E2C) 13/13; the guards at the
table, FIGHT (`H_tb2`, 0x8C9C) 17/17. Won pages 0 px but ours' mini-map, the place line's known wrap and the key offset;
the gown's pages not reached in ours: its first member up, NESSA with darts, has no GUARD (ranged and not both thrown and
Strength-adjusted, flags 0x14: ours' can_guard as Talonius' Pools combat.pas CombatMenu, read only), so the lab's
GUARD macro stopped (main 335 compared those pages with QUICK).

**Equal**: seven fights (main path); no code change.

### 7.95 The Cave of the Beholder's fights, cell by cell (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273` (batch O), main 338's copies (HP 255), block 36: Arcam's duel (`b_dd`, 13,13, 0x94C3) 8/8; the hall of
the dead (`b_hd`, 12,12, 0x8E24) 21/21; the foiled ambush (`b_uf`, 9,10, 0x8ECE) 14/14; the maniacal spectres (`b_sp9`,
7,1, 0x92C3) 16/16; the Bane minions, ATTACK (`b_mn9`, 11,4, 0x8F52) 14/14; ARCAM'S UNDEAD! (`b_un9`, 8,2, 0x9279)
10/10. The undead's won page differed (the original 2804 each, ours 1894): its mix is three chained draws (the subroutine
at 0x96E4: [00BF]+1 vampires, Random([00BF]+1)+1 wraiths, Random(wraiths)+1 vampire clerics) and the lab forced only the
first; given the original's draws (`GBR_ROLLS=0,1`, `c273bun2`) ours fields its VAMPIRE, WRAITH and two VAMPIRE CLERICs,
10/10, whose 16829 XP is the original's 2804 each; the original's own second run rolled two wraiths (dice). The envoy's
FIRE ELEMENTALS! (`b_ev`, 11,11, 0x8CF8) 10/11: the elementals act before the first menu, so three original runs
(`c273bev`, `bev2`, `bev3`) read them on three different cells, and its won page (5330 against ours' 4441) is ALWYN
killed in the original's run (26650 over five); the others equal. Won pages 0 px but the known key offset. Not compared:
the mercenaries' waves (0x8776, 0x8977, done by main 338), the chancellor (0x89E9), the patrols.

**Equal**: six fights, the envoy's dice (main path); no code change.

### 7.96 Kuto's gate: the warriors placed after the dragons and mages (Combat 273, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat273`, the Player's `p225_realm` as main 332's `H_kuto` (party facing W at 14,11; `Enter Up Enter Enter y`
and Enter): DRAGONS DESCEND ... PHLANERIANS COME TO YOUR AID. (ECL1.16 0x857D; SPRITE_START 27, 0, 255, 7: the foes from
the N, E and S; LOAD_MON 4 white dragons, 15 black mages, 7 PHLANARIAN WARRIORs, the warriors on the party's side).
The party and the 19 foes equal, the warriors not (25/32): the original's first warrior stood at 26,12 and the six others
at 30,13 / 29,12 / 31,14 / 28,11 / 32,15 / 27,10; ours put the seven at those six and 31,13. Three original runs read
the same cells (`c273ku` four seconds after the fight opens, `c273ku2` one, `c273ku3` at once), so not a move.
*seen*/*code*: the original places in load order, so the warriors come after the foes; 26,12 is the slot (4,2), outside
a W-facing party's band and the start square of an E-facing one: the first warrior is placed on the grid the last foe's
way (the E) left, fresh, and from the second on the grid is fresh for the party's W. Talonius' Pools combatst.pas
PlaceAllCreatures (read only) resets the facing before PrepareCombatOccupancy, which would give 30,13; the original
doesn't. **Fixed** (ecl.json rule `ally_after_foes_grid`, Placement.place_ally; only with SPRITE_START's ways and the
allies loaded together after foes): 32/32 against all three runs, the won pages equal but the known YES/NO line.

**Fixed**: one fight (main path: Kuto's gate); code change: yes.

### 7.97 Phlan after Kuto's gate: the sewer invaders, the soldier, the hostages; QUICK cleared at each fight (Combat 276, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat276/pd` (`prun.sh` on combat245's pdlab, `ours.sh` on a worktree copy with `patch_rolls.py`'s GBR_ROLLS), from
main 332's `H_kuto` by `ku1`'s keys (Kuto's gate, the dragons by `foesz=* winq6`, TAKE, EXIT, NO), no save poked: the gate
writes [00D3] 1 and [00CF] 1 (ECL1.16 0x85D1), and entering the area zeroes [00A1] / [00A2] (§ init_zeroes), so a lab copy
can't carry them; the counter is walked instead.
- **The counter** (*seen*, `o_w1`): ECL1.16's square script (0x88B4, event 0 to 0x896F) adds 1 to [00A1] on each step onto
  an event-0 square, and also on Up into the wall at 1,5 E (no move): [00A1] 1 after the gate's step, 3 after two bumps.
  Ours the same (the invaders at the same press, `u_w2` k66). At 18 a d100 (RANDOM 99) of 10 or less fires (the original
  `dsw7DD8=00000000`, a first draw of 0; ours `GBR_ROLLS=0`).
- **The invaders** (0x89CB: [00A2] 0 -> 1; SPRITE_START 83, INVADERS EMERGE FROM A SEWER DRAIN. DO YOU ATTACK?, 7 RED
  MAGEs, 9 ZHENTIL WARRIORs, 6 PHLANARIAN WARRIORs on the party's side): the page, the field **28/28** (`o_w2` cells,
  `u_w2`), THE PARTY HAS WON. 13996 each, the treasure's menu **equal**.
- **The soldier** (the next 18, [00A2] 1 -> 0x8A99): A SOLDIER RUNS UP TO YOU. 'THEY ARE IN A HOUSE BY KUTO'S GATE. THEY
  HAVE HOSTAGES!' **equal** (`o_w5` / `u_w5` k121, `GBR_ROLLS=0,0`). Later counts (with [00A2] 2-5) give the invaders again.
- **The hostages** (0,9 event 45, 0x9B11: [0250] 1, [00D2] bit 128 clear, [00D3] 1): A FAMILY IS BEING HELD AT KNIFEPOINT.
  DO YOU ATTACK? (k139), the field **16/16** (a BIT O MOANDER and 9 BLACK MAGEs), 11680 each, THERE IS STILL TREASURE
  LEFT..., NO, THE MOTHER THANKS YOU DEMURELY ..., CONGRATULATIONS THE PARTY GAINS EXPERIENCE!, EXIT, the menu **equal**
  (`o_w6` / `u_w6` k153-k159); after it [00D3] 255, [00D2] 129.
- **Fixed: QUICK doesn't carry into the next fight** (*seen*, `o_w3`: GARRET, put on QUICK by `winq6` in the gate fight,
  read record +0x1F0 1 at the treasure and 0 at the invaders' first menu, then had his own menu (k76); *code*: Talonius'
  Pools cbtacts.pas UseLeadership, read only, at CombatMain's start: each party figure's quick := its NPC flag). Ours kept
  the record byte (Pool's rule, check 5), so ALWYN, on QUICK from the gate, fought the invaders by himself (`u_w2`); now
  game.json `quick_cleared_at_fight` (combat.gd _setup_figure): ALWYN's own menu (`u_w3`). **Not built:** the same
  routine's paladin leadership (a paladin, OKAY, takes each NPC follower with INT over 3 on 20/40/80 by paladin level +
  5 per CHA over 13 against d100; no page): no save with a paladin and an NPC.

**Fixed**: one rule (main path: every fight after a QUICK); code change: yes. Fights compared: three, all equal.

### 7.98 Vala's cave: the digging's random fights (Combat 276, 2026-12-30; lab only, `GBR_GAME=pools`)

ECL1.37's square script (0x828B; event 0, or any square once [01AB] is 255, to 0x832C): each step adds 1 to [009E]; at
25, with [009F] under 4, a d100 (RANDOM 99) of 5 or less adds 1 to [009F], zeroes [009E] and starts a fight: THE DIGGING
HAS DISTURBED THE GHOSTS IN THE RUINS. (SPRITE_START 53; 4 of monster 53, 3 of 54) while [01AB] bit 128 is clear, else
WORMS BREAK THROUGH THE WALLS. (69 x 5), both with THEY ATTACK! (0x9A58). Lab copies of the Player's
`H_p166r_breach_door_trained_buffed` by mksv at 12,8 N with [009E] 24 (`combat276/sv/V_g`) and also [01AB] 128 (`V_w`);
the original `dsw7DD8=00000000 m Up` (a first draw of 0), ours `GBR_ROLLS=0` (`combat276/pd` `vg_keys.txt`):
- **The ghosts** (`o_vg` / `u_vg`): the page (k04), the field **13/13**, THE PARTY HAS WON. 1601 each, THE PARTY HAS FOUND
  NO TREASURE, EXIT **equal**; [009E] 0, [009F] 2 after.
- **The worms** (`o_vw` / `u_vw`): the page, the field **11/11**, 5216 each, the pages after **equal**.

Every fight of block 37 now compared. No code change.

### 7.99 The Temple of Tyr: the banshee compared (Combat 276, 2026-12-30; lab only, `GBR_GAME=pools`)

Block 50, 12,3 E, PULL ROPES, YES twice (0x9241-0x93CC; Combat 261's `bn` keys, `combat276/pd/bn3_keys.txt`) from main
322's `p167d_tyr_office_rested` with HP 255 (`g332/hp255.py`, `combat276/sv/H_bn255`), so the shriek kills no one:
DAMAGE 192, 1, 6, 230, 4 is 1d6 + 230 to every figure of the list that fails a save vs spell (Talonius' Pools eclvm.pas
EclDamage, fxengine.pas RollSavingThrow, read only). The original `dsw7DD8=00000000` at the shriek's page: TOMAS and PRIAM
hit for 231 (k30), the same in two runs (`o_bn2`, `o_bn3`); with seed 3E192DDA and the real HP five die (`o_bn`). Ours with
a lab hook giving the saves in list order (`patch_saves.py`, GBR_SAVES=1,1,1,0,1,1,0): the page's layout (two hits, a
blank row between), the field **19/19** (the banshee, six MARGOYLEs, seven members), THE PARTY HAS WON. 833 each, NO
TREASURE, the bell tower's menu **equal**; the damage 235 against 231 (ours' 1d6 isn't the lab's GBR_ROLLS: dice).
No code change. Every fight of blocks 50 and 54 now compared.

### 7.100 The Tower of Marcus: the wanderers of block 70 (Combat 276, 2026-12-30; lab only, `GBR_GAME=pools`)

ECL1.70's square script (0x8440; an event under 9 to the table, event 0 to 0x8506, then 0x8511 with [00A4] not 1): when
[0011] differs from [009E] and the countdown [009B] is out, RANDOM [0170] against [00C2] 1: 0 a fight, 1 THEY DON'T SEE
YOU.; the band is RANDOM 7 (0-7) among the ones not yet met (mask [00A5], a bit each), its leader x 1 and its monster x
count from the tables at 0x985A-0x989E (leaders 6, 2, 4, 22, 92, 106, 81, 3; monsters 5, 42, 42, 67, 87, 83, 82, 84;
counts 8, 3, 2, 5, 7, 6, 7, 4), MARAUDING BEASTS! / OTYUGHS! / PATROL OF MARCUS! by the band, [0170] up 10, [009B] 4.
Lab copy of the Player's `H_p196_tower_door` by mksv at 9,11 S with [009E] 255 (`combat276/sv/T_w`); per band a seed
whose first draws give 0 under 20 and 21 and the band under 7 and 8 (`tw_seeds.txt`; Turbo Pascal's `(seed >> 16) mod n`,
Combat 264's tpseq), `m Up`; ours `GBR_ROLLS=0,<band>` (`tw_batch.sh`, `o_tw0`-`o_tw7`, `u_tw0`-`u_tw7`): the band read
back in [00A6] 0-7 in the eight runs, the fields **15/15, 10/10, 9/9, 12/12, 14/14, 13/13, 14/14, 11/11**, the shares
(906 ... 8650) equal; bands 2 and 3 left a pile in the original (band 3's: a HAMMER, `o_tw3t` k18: a member's throw in
the QUICK fight; ours' otyughs carry nothing, APDBG) and none in ours: the fight's own actions, not a rule.
No code change. Left in the row: block 67's random fights.

### 7.101 The Tower of Marcus: block 67's random fights (Combat 277, 2026-12-30; lab only, `GBR_GAME=pools`)

Lab `combat277/pd` (combat276's `prun.sh` / `ours.sh` / `cmpf.py`; `mont.py` puts the original's and ours' frames side by
side), lab copies of main 322's `H_p204_l9` by mksv (the wall byte 0x403 set to the open side). ECL1.67's square script
(0x829E; the event [002D] & 63 to the table at 0x82FF):
- **Event 1, the wanderers** (0x83A3): when [0011] differs from [00A4] and the countdown [009A] is out, RANDOM 20 (0x83C5):
  1 PANICKED SERVANTS ... / THEY PASS BY., 0 a fight while [0250] is 0 (the same fight as a rest's interruption, 0x80FD).
  The band is [00A7], cycling 0-7: 0-5 EVIL ALLIES OF MARCUS! with the tables at 0x9923 (x4), 0x9929 and 0x992F (x1);
  6 and 7 PROWLING MONSTERS! (monster 4 x1, 2 x2); [009A] 4. Copies `W67_0`-`W67_6` at 4,4 E with [00A7] 0-6, the
  original `dsw7DD8=00000000 m Up` (a first draw of 0), ours `GBR_ROLLS=0` (`w67_batch.sh`, `o_w0`-`o_w6`, `u_w0`-`u_w6`):
  the fields **13/13** (bands 0-5) and **10/10** (PROWLING), the shares 2850, 4840, 4642, 5528, 5914, 3557, 5184, the
  FOUND (NO) TREASURE pages and the menus after **equal**.
- **Event 2, the tower guards** (0x8549, with [009E] and [00A1] not 1): RANDOM 20 (0x8559) at or under [00A3] fires, [00A3]
  up 1, BEYOND THE ARCH, SOMETHING MOVES!, TOWER GUARDS! (52 x3, 87 x [00A3], 88 x2, 81 x2). Copy `G67` at 6,5 E with
  [00A3] 3 (`o_g` / `u_g`): the field **18/18**, 5305 each, the pile's menu and THERE IS STILL TREASURE LEFT **equal**.
- **Event 6, the conclave's cat** (0x87B4, the fourth visit: [009D] 3 -> 4): RANDOM [0020] names who STEPS ON A CAT'S TAIL!,
  'UNBELIEVERS!', then the worshippers' fight (0x8817, the no-items cell). Copy `C67` at 13,10 S with [009D] 3: a draw of 3
  (seed 00070000; ours `GBR_ROLLS=3`) names KELVAN in both; **a draw of 7, one past the seventh member** (seed 00030000,
  [00BF] 7 peeked at the page in a second run `o_c7b`; ours `GBR_ROLLS=7`), names HALDOR in both; the field **20/20**
  (two runs), 4714 each, NO TREASURE, A CHANCE TO ESCAPE THROUGH THE ARCHES! **equal**.

**Equal**: nine fights; no code change. Every fight of block 67 now compared.

### 7.102 The Descent: the second waves (Combat 277, 2026-12-30; lab only, `GBR_GAME=pools`)

Combat 273's copies `e_shd` (3,1 W) and `e_zh` (8,2 W), the first fight won by `foesz=* winq6`, its pile's EXIT and NO,
then the second fight (keys `s_keys.txt`, `z_keys.txt`; ours' second FIELD block, `cmpf.py ... 1`):
- **NOW SPIDERS RUSH YOU!** (ECL1.35 0x8985, after THE SHARP-EYED DROW SPOT YOU!; 6 x7, 5 x4, 20 x5): the field **22/22**,
  3373 each, NO TREASURE, the walking menu **equal** (`o_s2` / `u_s2`).
- **NOW DROW ASSAIL YOU!** (0x9698, after the Zhentil warriors; 36 x4, 38 x3, 40 x1): the field **14/14**, 11566 each, the
  pile's menu, THERE IS STILL TREASURE LEFT **equal** (`o_z2` / `u_z2`); the first fight's pile menus (VIEW TAKE POOL
  SHARE EXIT, VIEW TAKE POOL EXIT) equal too.

**Equal**: two fights; no code change.

### 7.103 The Descent: the cleric, Traned's ambush; CLEAR_BOX's black view fixed (Combat 277, 2026-12-30; lab only, `GBR_GAME=pools`)

- **The drow cleric** (event 27 at 7,4, 0x946E; it runs only while [0162] isn't 255, which holds once Manshoon is dead:
  0x9485, as the princess's page 0x8B99): ZHENTILAR WARRIORS MEET WITH THE DROW. ATTACK LISTEN RETREAT. Copy `e_cl`
  (Combat 273's `e_zh` at 7,5 N through the door, [0162] 0). ATTACK (THEIR QUARREL IS QUICKLY FORGOTTEN.) and LISTEN (THE
  ZHENTS DEMAND TRIBUTE., A DROW CLERIC SPEAKS TOO SOFTLY ... MOVE CLOSER? YES, YOU HEAR HER WHISPER ...) both reach the
  fight at 0x95EE (79 x5, 80 x3, 40 x1): the fields **15/15** both ways, 8600 each, the pages and the pile's menu
  **equal** (`o_cla` / `u_cla`, `o_cll` / `u_cll`).
- **Traned's ambush** (event 14 at 12,9-11, 0x8F5A, Traned in the party): a copy of main 334's `H_pn` at 12,8 S (`e_tr`):
  YOU HEAR FAINT SHUFFLING., SLACKFACED SLAVES ..., TRANED SNIFFS. 'SOMETHING IS UP., ... LET HER GO? YES, SHE COMPOSES
  HERSELF ..., SUDDENLY A DROW VOICE HISSES! ..., TRANED SHOUTS A DROW COMMAND ... REVEALING A DROW AMBUSH!, BOWS TWANG!
  TRANED FALLS! (she leaves the party), the fight (0x9158, 39 x6, 37 x2, its TREASURE): the field **14/14** (two runs),
  15300 each, the pile, TRANED IS WOOZY WITH POISON ..., LET HER GO? YES, THE CAPTIVES SLOWLY RECOVER ..., journal 77
  **equal** (`o_tr` / `u_tr`, 41 keys).
- **Fixed: CLEAR_BOX leaves the view black past the script's end** (*seen*, the same with LET HER GO? NO, `o_trn`,
  `o_trn2`): NPC_ADD 119 brings Traned back (HP 6), then CLEAR_BOX (0x9214) with no CALL after it: the original's view
  window stays black (the frame's inner box empty) through THE CAPTIVES SLOWLY RECOVER (k35), journal 77 and the walking
  menu (k41), and comes back after VIEW and Esc (k46) and at a turn (k52); *code*: Talonius' Pools eclvm.pas EclClearBox
  draws the frame, the party and the misc line, EclExit no view, eclmenu.pas UpdateEclDisplay redraws only what is dirty
  (read only). Ours drew the corridor at once. Now game.json `clear_box_blanks_view` (ecl_vm.gd CLEAR_BOX,
  `end_kept_blank`; main.gd calls it after VIEW and the camp): `u_trn3` k35 / k41 / k46 / k52 equal. Curse and Silver
  (clear_box_redraws) unchanged. Pools' other CLEAR_BOXes are followed by a PICTURE, CALL, NEW_ECL or LOAD_AREA_MAP
  (which already end the black) except ECL1.1 0x8038 / 0x858A, 1.17 0x965F, 1.25 0x8BAE, 1.51 0x87BA, 1.75 0x8B52 / 0x95E5,
  1.80 0x8808, 1.81 0x804A (not seen).
- Not ours to fix (main, board): the join's recount at Traned's NPC_ADD logs SCRIPT ERRORs (ClassTables thac0_at /
  saves_at index 2, main.gd _add_npcs), before and after this change.

**Fixed**: one rule (a side path); code change: yes. Fights compared: three, all equal.

### 7.104 The Descent's wanderers; Myth Drannor's alcove YES path and rest fights; the rest's interruption line fixed (Combat 277, 2026-12-30; lab only, `GBR_GAME=pools`)

- **The drow archers** (ECL1.35 0x8797: the maze's squares, codes 33 and up, run past the table; [009D] is the on-move's
  verdict, 1 or 2 cornered, 4 or 8 outfoxed, [0192] the ones met): copies of `e_zh` at 8,0 E through door 4 onto 9,0
  (code 46, [009C] 4) with [009D] 1 (`A35_1`, YOU CORNER DROW ARCHERS!) and 4 (`A35_4`, YOUR MANEUVERS OUTFOX THE DROW!),
  35 x4, 39 x3: the fields **13/13** both, 9666 each, the pile's menus **equal** (`o_a1` / `u_a1`, `o_a4` / `u_a4`;
  [0192] 1 after, peeked).
- **The patrols** (0x885A, codes 0, 16, 19: when [0011] differs from [00A0] and [009A] is out, RANDOM [015F] (20; 0 fires),
  then RANDOM 7 for the band among the ones not met (mask [018D]); leaders 39, 80, 6, 47, 67, 80, 67, 45 x2 and monsters
  35, 32, 38, 44, 69, 79, 76, 74 x 6, 5, 5, 5, 5, 6, 5, 13 from 0x9B3E-0x9B4E, EVIL ON PATROL! for bands 0-3 (band 3 waits
  for a key), MONSTERS! after; [015F] up 10, [009A] 4): copies of `e_zh` at 5,3 E with [009A] 0, [00A0] 255 (`P35_0`-`P35_7`),
  the original by combat276's `tw_seeds.txt` (the same two draws as block 70's wanderers), ours `GBR_ROLLS=0,<band>`
  (`d35_batch.sh`): [018E] read back 0-7, the fields **14/14, 13/13, 13/13, 13/13, 13/13, 14/14, 13/13, 21/21**, the shares
  10800, 2133, 5500, 8125, 5546, 6386, 1882, 2987 **equal**; band 6 left a HAMMER on the original's pile (`o_p6t` k17: a
  QUICK member's throw, known-differences' pattern) and none in ours: the fight's own actions.
- **Myth Drannor's alcove, YES** (ECL1.66 0x9290, with Detect Magic up): a copy of Combat 273's `d_al` with Detect Magic's
  effect (5) added to CHRDATH4.EFX (a 9-byte record: type, a time word, two bytes, a link, non-zero when another follows;
  `M_al`; the original read [0010] 1 at the step): A KNIGHT CALLS ..., YOU PENETRATE THE RAKSHASA'S ILLUSION. DO YOU
  ATTACK? YES, the rakshasa (72 x1, the party's surprise [002E] 2): the field **8/8**, 1000 each, NO TREASURE, the menu
  **equal** (`o_al` / `u_al`).
- **The rest fights** (ECL1.66 0x8531): the on-rest script sets [002B] 90 and [002C] 100 on squares with codes under 16
  (Pools checks every [002B] five-minute ticks against [002C] percent: an 8-hour rest is broken at 7.5 hours); the square's
  bit 7 sends BASILISKS RAID YOUR CAMP. (46 x4, 59 x2), else TREES CLOSE IN ABOUT YOU. (42 x6). Copies of `d_al` at 4,4
  (`R66t`) and 6,4 (`R66b`), ENCAMP, REST, HOURS, ADD x8, REST (`r66_keys.txt`): the fields **10/10** (trees) and
  **13/13** (basilisks), 3000 and 1736 each, the pages at 17:39 **equal** (`o_rt` / `u_rt2`, `o_rb` / `u_rb`).
- **Fixed: the interruption's line** (*seen*, `o_rti9` b41_01 / b41_02, at game speed 9 so the pause shows: YOUR REPOSE IS
  SUDDENLY INTERRUPTED! in white on row 19 under REST TIME: 00:00:30, then the trees' page; the string in Pools' GAME.OVR;
  *code*: Talonius' Pools gametime.pas CampRest, textrend.pas PauseOnly, game speed x 100 ms, no key, read only). Ours had
  Pool's THE PARTY IS RUDELY INTERRUPTED! for speed x 0.225 s; now game.json camp_rest `interrupted` and `pause_s` 0.1,
  Curse's (camp_screen.gd _interrupt).

**Fixed**: one rule (every interrupted rest in Pools); code change: yes (content only). Fights compared: fourteen, all equal.

### 7.105 Thorne's arrival from Limbo (Combat 277, 2026-12-30; lab only, `GBR_GAME=pools`)

ECL1.34's init (0x805A, [0150] bit 1 clear) after Limbo's gate (ECL1.18: [0099] 1 gives AERIE / THORNE, NEW_ECL [009B] 34
after CLEAR_BOX). Main 312's `H_p169zd_limbo_trained` (Limbo, 7,0 W, [0099] 1, [0150] 0; the pdlab's boot opens on
HALDOR's ITEMS, three Escs back to 'ANYTHING ELSE?'): MOVE ON, THORNE, 'THE SOURCE OF THE STORMS ...', 'HE IS ONE OF THE
MIGHTIEST ...', 'REMEMBER, THY ITEMS MAY BE DESTROYED! ...', DO YOU CONTINUE TO THORNE? YES, ELMINSTER LEADS YOU TO THE GATE.
'FAREWELL...', THE WINDS OF LIMBO TEAR AT YOU! ..., then at 1,13 S THRUST THROUGH THE DIMENSIONAL DOOR ... 'PREPARE TO FLY!
...', the two dragons (26 x2): the field **8/8**, 2336 each, NO TREASURE, HOWLING WINDS WHISTLE THROUGH THE CAVE. ... and
the menu **equal** (`o_lb` / `u_lb`, `lbo_keys.txt` / `lbu_keys.txt`; ours' load opens at the menu). (A copy with [0016]
poked to rerun the init doesn't work: the load reads [0016], `o_t34` booted in block 16.)

**Equal**: one fight; no code change. Every fight of block 34 now compared (the vault's and the old man's piles aside).

### 7.106 Phlan's ettins at the Troll Toss Tavern; Pools' arrows and bolts (Combat 277, 2026-12-31; lab only, `GBR_GAME=pools`)

ECL1.23's search entry, event 12 (0x9A85), runs only with [0011] 2: [0011] is the party's facing (0-3, ecl.json), so the
bar's event is the step onto 1,13 facing south. Block 16 loads map 16 or 17 by [00CF] (0x87E3: the crossing at events 3 /
44); on map 17 the step onto 1,12 facing south (event 33, 0x8797) is NEW_ECL 23, which keeps the map. A lab copy of the
Player's `p163b_phlan_camp` (`sv/E23b`: map byte 17, [00CF] 1, 1,11 S), MOVE, Up, Up: A SIGN OVER THIS DOOR READS
'TROLL TOSS TAVERN', then PIC 147's 'GREETINGS.' HE CONTINUES., journal 9, 'WOULD YOU CARE TO FIGHT THE ETTINS?' YES: the
field (51 x8) **14/14**, every page to it **equal** but ours' mini-map (`o_e23b` / `u_e23b`); won on QUICK (the ettins' HP
poked): THE PARTY HAS WON., 3940 each, the treasure menu and the pile **equal** (`o_e23w` / `u_e23w`).

- **Fixed: Pools' arrows and bolts** (*seen*: the original's HALDOR on QUICK put his scimitar and shield away, readied his
  COMPOSITE LONG BOW +2 and shot: 50 ARROWS +2 to 48, `o_e23h` k32-k34, the same after `o_e23w`; ours' HALDOR GUARDED,
  `u_e23d`). His .THG holds the arrows as ITEMS type 30 (byte 46), the Player's saves' BOLTS as type 12; Pools' 73 is a
  hand weapon and 28 a launcher. Ours looked for Pool's 73 and 28, so no Pools bow or crossbow was ever ready to shoot
  (party_member.gd `_missiles`, combat.gd `choose_weapon`). Now game.json `ammo_types` {arrow 30, quarrel 12}
  (item_types.gd `arrow_type` / `quarrel_type`; Talonius' Pools combatai.pas, read only: the computer readies the bow when
  the arrow slot holds ammunition). After: ours' HALDOR readies the bow and shoots (`u_e23f`). The other games keep 73 / 28.

**Fixed**: one rule (every Pools bow and crossbow, main path); code change: yes. Fights compared: one, equal. Every COMBAT of
block 23 now compared.

### 7.107 A player's AIM with a crossbow: Pools' two kinds of bolts (Combat 278, 2026-12-31; lab only, `GBR_GAME=pools`)

A lab copy of Combat 277's `R66t` (Myth Drannor's trees at 4,4). In the camp KELVAN put his scimitar and SILVER SHIELD
away and readied his LIGHT CROSSBOW and his 8 BOLTS (ITEMS type 74); ALTER, ORDER moved him to fifth, so he stood in the
back row (`pd/pre_keys.txt`). Then REST until the trees' interruption, the fight, AIM, NEXT, TARGET.

- **The bolt slot** (*seen*: READY on his 10 BOLTS (type 12) with the 8 BOLTS readied was refused: still NO, `o_rd2` k29-k30;
  *code*: Talonius' Pools charhlp.pas RecalcStats and viewchar.pas ToggleReadyItem, read only: types 12 and 74 both fill
  the one bolt slot, and a second is refused with already using ...). Ours let both be readied (`u_rd8` k29).
- **The shot** (*seen*: AIM offered TARGET once he stood clear (RANGE = 3, `o_rd6` k81); one bolt, HITTING FOR 9, `o_rd7`
  b83_01; 8 BOLTS to 7 and encumbrance 3174 to 3173 after the fight, `o_rd8` k106-k108; no pile: from the won page
  straight to the walking menu, k88; *code*: cbtacts.pas MakeAttack counts the readied ammunition down and only a thrown
  weapon used up goes to the pile). Ours shot type 12 only (10 BOLTS to 9, `u_rd8` k108), so a crossbow with type 74
  bolts alone never shot.
- **Fixed**: game.json `ammo_types` quarrel [12, 74] (item_types.gd `ammo_list` / `ammo_for` / `ammo_slot`, used by
  party_member.gd `_missiles`, combat.gd `choose_weapon`, character_sheet.gd's ready). After: ours refuses the 10 BOLTS
  and shoots the 8 BOLTS to 7, then the walking menu with no pile (`u_rd8b` k29, k108, k86-k88).
- Equal, not a difference: with a foe next to him (the trees are large figures, so a tree two rows up touches the front
  row) AIM offers no TARGET for a launcher (`o_rd4` k65; the aim menu shows TARGET for a bow only while no foe is
  adjacent, cbtacts.pas AimTargetMenu).
- **Found, not built (the original AIM, SETTINGS' TARGETING SKIPS PARTY off):** Pools' NEXT list leaves the allies out
  (cbtacts.pas BuildAimTargets: CanTarget with allowAlly 0, for spells too); seen for an attack: KELVAN's first NEXT went
  from himself to the tree (RANGE 0 to 2, then 3) past allies at range 1 (`o_rd4` k63-k65, `o_rd6` k79-k81). Ours' original
  cycle walks every figure. The spell side not filmed yet (ALWYN's CURE SERIOUS WOUNDS went off with no aim shown,
  `o_sp1` k81: to be read). Ours' default (the party skipped) is unchanged by either.

**Fixed**: one rule (every Pools crossbow, main path); code change: yes. Fights compared: one (the shot and its count).

### 7.108 The camp's ALTER: LEVEL, the ICON page (main chat 358, 2026-12-31; lab only, `GBR_GAME=pools`)

- DOSBox pdlab (`data/g358/prun324.sh`, the Player's `p163a_start`; frames `g358/pd/ic358c_p163a_start`,
  `ie358_p163a_start`, `lv358_p163a_start`; Talonius' Pools camp.pas CampAlterMenu, gdconsts.pas, chargen.pas
  CustomizeIcon, menucore.pas MenuHorizontal, read only). Ours `g358/o_ic358g`, `o_ie358`, `o_lv358` from the same save
  with the portmaster's question answered first (N, Enter, Enter: the original's boot answers it); the pages compared at
  320x200 (`data/w358/pdc.py`).
- **ALTER reads ORDER DROP SPEED ICON LEVEL EXIT** (k02); ours Pool's PICS: **fixed**, game.json `alter_menu`. LEVEL
  (NOVICE ... CHAMPION; Esc back on LEVEL, Right, Enter leaves): equal.
- **The ICON page** (k03-k21): black, Pools' frame, Curse's words and lights (PARTS 1ST-COLOR 2ND-COLOR SIZE EXIT with
  SIZE lit; 2ND-COLOR's parts read FACE), both boxes the combat cursor's shape (white top and two left columns, black
  bottom and two right columns) in Pools' grey 150,166,178; IS THIS ICON OK? with YES lit; YES: ALTER with ICON lit and
  the camp's box empty. Ours drew Pool's grey page, COLOR-1 COLOR-2, no light, ORDER lit after: **fixed**, game.json
  icon_editor (lit, black_page, box bevel with box_fill, face, ok_lit 0, back_on_icon; icon_editor.gd's box 'bevel',
  Combat's screen, small and flag-gated). After: row 25 equal in every frame; 54 px left in the ACTION icon (its head a few
  pixels apart: the icon's attack frame, Combat's renderer; request on the board, known-differences).
- **Esc does nothing anywhere on the page** (`ie358`: Esc at the main menu, PARTS, NEXT, both colour lists, SIZE and the
  question: no pixel changes; CustomizeIcon skips every extended key): ours went back a level: **fixed**, icon_editor
  `esc_ignored`.

- **ALTER's ORDER** (`po358`: O, Enter (KELVAN / HAS BEEN SELECTED, PLACE EXIT), Right, Enter): the prompt reads PARTY ORDER
  with no colon, and Enter takes the lit word: EXIT at PLACE goes back to ALTER with ORDER lit and the two lines kept
  (k06; PartyOrderMenu leaves on EXIT or Esc from either stage). Ours drew PARTY ORDER: and took Enter as SELECT / PLACE
  (Pool's rule): **fixed**, menus `order_prompt`, `order_enter_takes_lit` (camp_screen.gd, flag-gated). Ours `o_po358`
  before, `o_po358b` equal after.

**Fixed**: five (lab only); code change: yes.

### 7.109 VIEW's ITEMS page: the light after TRADE and DROP, LOSE IT? (main chat 359, 2027-01-01; lab only, `GBR_GAME=pools`)

- DOSBox pdlab (`data/g359/prun324.sh`, the Player's `p163a_start`, KELVAN's list; frames `g359/pd/vi359_p163a_start`,
  `vj359_`, `vk359_`; Talonius' Pools viewchar.pas UseItemMenu, gdconsts.pas loseItemPrompt, read only). Ours
  `g359/o_vk359` (before), `o_vk359b` (after), with the portmaster's question answered first (`n Enter Enter`).
- **The item menu's light comes back on the word taken** (vk359 k08: T on the ELIXIR, TRADE WITH WHOM?, Esc back to the
  list with TRADE lit; k10: D, N: DROP lit; the routine keeps its own selection across the word). Ours lit READY after
  TRADE's Esc and USE after NO: **fixed**, game.json menus `items_keep_word` (character_sheet.gd).
- **DROP asks LOSE IT? YES NO** under YOUR ELIXIR WILL BE GONE FOREVER (k09; ours DROP IT?): **fixed**, menus `drop_prompt`.
- **Equal:** READY USE TRADE DROP JOIN EXIT (no HALVE); T on a readied item (the GAUNTLETS) does nothing but light TRADE
  (vi359 k03); Esc from the list goes back to the sheet; Down moves the lit item; JOIN and USE on the ELIXIR (MUST BE
  READIED for one pause).
- **VIEW's SPELLS** (`vs359`, the six sheets): no member of `p163a_start` has a memorized spell, so no sheet offers
  SPELLS (ITEMS EXIT; HALDOR with his 200 platinum ITEMS TRADE DROP EXIT): nothing to compare yet.
- **The camp's DISPLAY** (`dp359` k03-k08): Pools' own page (no title, magenta names, GAME.EXE's effect labels but only
  some shown, the light on the last row at first): not built (known-differences). Leaving it, the camp's box is empty
  (k09): ours now the same (main chat 359's every-game fix).
- **MEMORIZE's counts** (`mg359` k05, KELVAN: "MAGIC-USER : 10 2  1"; Talonius' Pools camp.pas DisplaySpellSlots, read
  only: each count at its own column, three apart): ours joined them with two spaces, so a two-digit count pushed the
  rest right ("10  2  1"): **fixed** for every game (camp_screen.gd; Curse's and Silver's routines place them the same;
  a count under ten looks as before). Ours `o_mg359b` k08: 0 px (was 76 px, row 19).

**Fixed**: three (lab only); code change: yes.

### 7.110 A character's head in the attack pose (Combat 279, 2027-01-01; lab only, `GBR_GAME=pools`)

- Main 358's request: on ALTER's ICON page the ACTION icon had no head in ours (54 px, x 113-118, y 58-63 and 106-111).
  Talonius' Pools maptiles.pas LoadIconAnim (read only): for CHEAD the one picture is loaded into both frames, for CBODY
  the attack frame is picture + 128; Pool's, Curse's and Silver's load + 128 for the head too. Ours looked for the
  head's + 128 block, which Pools' CHEAD doesn't hold. **Fixed**: game.json `icon_head_one_frame` (combat_art.gd
  record_icon: the fight's attack frame and the ICON page). Seen: pdlab `~/gbr/lab/data/g358/pd/ic358c_p163a_start`
  k03 against ours `combat279/pd/u_ic2` k06: 0 px (was 54); second look k04: only the menu line differs.

**Fixed**: one (lab only); code change: yes.

### 7.111 A helpful spell's AIM: allies out of NEXT; BEGINS CASTING explained (Combat 279, 2027-01-01; lab only, `GBR_GAME=pools`)

- §7.107's open question, why ALWYN's CURE SERIOUS WOUNDS went off with no aim shown: its casting time 7 (div 3 = 2)
  makes it BEGINS CASTING (Talonius' Pools cbtacts.pas CastSpellCombat, read only); the aim comes at ALWYN's later turn
  in the round (combat.pas: spellCast > 0 casts at once). Ours had that already. Filmed: pdlab, a lab copy of R66t
  (Combat 277), `combat279/pd/o_sp3` (shots.py's new `untilrow_AIM`: END every member's menu until the aim).
- **NEXT leaves the allies out for a spell too** (BuildAimTargets: CanTarget allowAlly 0, the aimer allowed): o_sp3
  k83 ALWYN, k84 / k86 / k88 the three WALKING TREEs, k90 ALWYN; second cycle k92-k98 the same. **Built** for SETTINGS'
  TARGETING SKIPS PARTY off: game.json fight_menu `aim_skips_allies` (combat_screen.gd _start_aim); an attack too (§7.107's
  o_rd4 / o_rd6). Ours' default (the setting on: the party skipped, a helpful spell's party first) unchanged.
- **A spell's TARGET counts the range to the figure's own square** (AimTargetMenu: WalkLine to the aim's cell; Pool's
  and Curse's CalcDistance take the nearest square): no TARGET on the WALKING TREE whose lower square touches ALWYN
  (range 1). Ours offered TARGET on all three. **Fixed**: `aim_range_to_cell` (combat_spells.gd why_not_figure). The
  attack's TARGET is the same code, not seen, not built.
- **The aim clears CASTS A SPELL from the panel** (magic.pas PrintCastSpellMsg: the message with its pause, then
  ClearMessageWindow): **fixed**, `aim_clears_message` (Death Knights' flag).
- **AIM: NEXT with a space** (aimPrompt 'aim: '): **fixed**, `aim_gap` 1 (ours' row 24 was 8 px left).
- **Esc at the aim: ABORT SPELL magenta, YES lit straight after it, the view centred on the caster, no box**
  (abortSpellPrompt, YesNoMenu(.., yesChoice); CombatAimMenu's Esc: cursorOn off, ScrollView to the caster): **fixed**,
  `abort` as Death Knights' plus `recentre` (combat_screen.gd: the box and ours' spell cursor off at the question).
- Ours `combat279/pd/u_sp3i` (ours.sh SEED=3, lab keys origaim, until=ALWYN, untilaim): k84 / k85 / k87 / k89 / k91 / k93
  against o_sp3 k83 / k84 / k86 / k88 / k90 / k100: 0 px each (before: `u_sp3` walked the trees with TARGET and kept
  CASTS A SPELL; row 24 8 px apart; the question yellow with NO lit).

**Fixed**: six (lab only); code change: yes. Not built: the attack's range to the figure's own square (not seen; built in §7.115).

### 7.112 The Cave of the Beholder's minions: the pile in some original runs (Combat 279, 2027-01-01; lab only, `GBR_GAME=pools`)

- Row 24's open item (§7.76: THE PARTY HAS FOUND TREASURE in one of four original runs, ours never). pdlab, a lab copy of
  main 339's `H_mn9` (`combat279/sv/mn9`), ATTACK and the lab's win (foes poked dead, QUICK), then TAKE / ITEMS:
  `o_mn1` k11 the pile **HAMMER**; `o_mn3` k13 **DAGGER**; `o_mn2` no treasure, TOMAS's sheet still with his readied
  HAMMER (k29). The save holds one Hammer (TOMAS, CHRDATH4.THG) and one Dagger (HALDOR, CHRDATH1.THG): each pile is a
  member's weapon thrown under the lab's QUICK at a foe poked dead (§7.77's dagger, Combat 262's answer). **Not a
  difference**: in play the throw is the fight's own. Row 24 leaves nothing to Combat.

### 7.113 The Palace's finale: its three fights placed (Combat 279, 2027-01-01; lab only, `GBR_GAME=pools`)

- Row 26's open item ("the finale's fight (Combat's)"). pdlab from main 336's `H_ckh` with `fz3`'s keys and a cell read
  before each fight (`combat279/pd/fz_keys.txt`, `o_fz1`); ours `u_fz1` (ours.sh, `g_ckh`), GBR_FIELDLOG against the
  original's cells (cmpf.py): **the minions 46 of 46, Xoham 13 of 13, the balor 19 of 19**, equal with no roll given.
  Second look `o_fz2` (another original run). Nothing left to Combat in row 26.

### 7.114 A paladin's leadership of the party's NPCs (Combat 279, 2027-01-01; lab only, `GBR_GAME=pools`)

- Talonius' Pools cbtacts.pas UseLeadership (read only), first thing in CombatMain: every party figure's quick byte from
  its NPC flag; then each paladin of the party (not an NPC, OKAY, paladin level above 0) tries each NPC still
  computer-run, OKAY, INT over 3: chance by the paladin level (1 20, 2 40, 3 and up 80) + 5 per CHA over 13 > 1d100;
  a led NPC gets the player's menu. No page (Death Knights' has one). Ours had no Pools leadership: every NPC
  computer-run (unless SETTINGS' CONTROL NPCS).
- Seen: no save has a paladin, so a lab copy of R66t with HALDOR poked to PALADIN 23 (record 0xAE 3, classLevels 0x153 0
  and 0x154 23; `combat279/sv/R66p`): chance 80 + 25 over any d100. pdlab `o_ld1` k78-k79: NACACIA (the NPC thief, INT
  17) gets her own menu MOVE AIM USE GUARD QUICK (shots.py until_NACACIA stopped at it); second look `o_ld2`. In R66t
  as it is (no paladin) she acts on her own (`o_sp3`, ours' `u_sp3*`). **Built**: game.json `leadership` (Death
  Knights' rule with the game record's paladin level at 0x154 for both the test and the tier, `chance_clamp`, `page`
  false); combat.gd leadership (an NPC the player runs by SETTINGS stays the player's), combat_screen.gd (no page when `page`
  false). Ours `u_ld1`: NACACIA's menu; k78 against o_ld1 k79: the menu and panel equal (rows 11-13 the figures: other
  dice).

- Not matched: the draws' order. Pools rolls the leadership before the field's setup (CombatStart: clutter, placement,
  initiative); ours after them (as Death Knights'), so a dice trace would part there. No Pools fight is dice-traced
  yet; known-differences has it.

**Built**: one rule (lab only); code change: yes.

### 7.115 An attack's AIM: a hand weapon's TARGET by the range to the figure's own square (Combat 280, 2027-01-01; lab only, `GBR_GAME=pools`)

- §7.111's open item. Talonius' Pools cbtacts.pas AimTargetMenu (read only) tests the attack as the spell: TARGET when
  the weapon's range (a hand weapon's 0 taken as 1) is at least half the line from the attacker's square to the aim's
  square (NEXT / PREV: the figure's own square); the line's clear-or-not result is unused.
- Filmed: pdlab, combat278's `sv/R66t` with `pre_keys.txt` (combat279/pd), ALWYN's first menu at the trees' fight, AIM
  with his MACE, NEXT five times: `combat279/pd/o_at1` k77 ALWYN RANGE = 0; k79 / k81 / k83 the middle, right and left
  WALKING TREE, **RANGE = 2 and no TARGET** (the middle tree's lower square touches ALWYN); k85 ALWYN; k87 the middle
  tree again, no TARGET. Four frames of the same ruling, with the routine.
- **Fixed**: the hand weapon's test under `aim_range_to_cell` (combat_screen.gd _aim_why: the range from the attacker's
  square to the aim's square, at most 1). Before: TARGET on any figure with a square touching (Pool's rule).
- Ours `combat279/pd/u_at2` (ours.sh SEED=3, `G=g_R66t`, lab key origaim, until=ALWYN) k79-k84 against o_at1 k77-k87:
  0 px each (320x200). Without origaim (`u_at1`) ours' SETTINGS default (the party skipped) walks the trees only, as meant.
- Not built: a missile weapon's range test by the same line (ours keeps the nearest squares' clear line; not seen, no
  save with a short-range missile beside a tall foe).

**Fixed**: one (lab only); code change: yes.

### 7.116 The camp's DISPLAY (main chat 360, 2027-01-01; lab only, `GBR_GAME=pools`)

- *Seen* (main chat 359's film, pdlab `g359/pd/dp359_p163a_start` k03-k08, the Player's `p163a_start`: ENCAMP, MAGIC,
  DISPLAY, Down, Down, Up, End, Home): no title; a blank first line, then each member's name **magenta**, the effects by
  their GAME.EXE labels (KELVAN WEARING MAGICAL CLOAK; GARRET FIRE RESISTANT (RING), WEARING MAGICAL BOOTS, WEARING
  MAGICAL CLOAK; TOMAS INVISIBLE (RING), ...), a blank after each member; NEXT EXIT from column 0. The light opens on the
  page's last effect (ALWYN's WEARING MAGICAL CLOAK), Down / Up move it with a wrap on the page past names and blanks,
  End and Home do nothing. *Code* (Talonius' Pools camp.pas CampDisplayMenu and menucore.pas MenuVertical, read only):
  the blanks are headings (never lit), so the light goes up from the first line; an effect is named only when it is in
  a fixed set, which the game keeps as a 32-byte set (found in GAME.OVR at 0xEB7D of the lab's copy); none: <No Spell
  Effects>.
- **Built:** game.json `display_effects` (GAME.EXE's 38-byte labels, anchored on effect 3 Harrassed by Snakes since
  Blessed is an item name too; `shown` the set's file and offset; `blanks_lit` false; `name_colour` magenta; `menu_col`
  0) and menus `display_list`, `display_list_arrows` (effect_names.gd reads the set; camp_screen.gd's list). Ours
  `g360/o_dp360b` k06-k11 against k03-k08: **0 px** (ours before: the DISPLAY title, cyan names, Pool's labels, no
  light). The known-differences line is removed.

### 7.117 SCRIBE THESE SPELLS? (main chat 361, 2027-01-01; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab, `g361/prun324.sh` from `g361/sv/p361s`: the Player's `p163a_start` with NESSA's known flag for
  Lightning Bolt (51) cleared, CHRDATH3.SAV 0xB3 + 50 (the known flags from 0xB3, Talonius' Pools types.pas TCharRecord
  order, read only); tag `sd361`: `e Down Down m s Up Up Up Return esc esc n esc`): NESSA'S SPELLS ON SCROLLS lists
  each readable scroll's spells, a level line above each, the light on the last (CLOUD KILL, k06); Up x3 lights
  LIGHTNING BOLT, Enter marks it; Esc: NESSA'S SPELLS TO SCRIBE, *LIGHTNING BOLT, **EXIT from column 0** (k10); Esc:
  **SCRIBE THESE SPELLS? magenta, a space, YES NO with YES lit** (k11); N: MAGIC with SCRIBE lit (k12). Second look:
  Talonius' Pools camp.pas CampScribeMenu YesNoMenu(.., yesChoice) (read only). Pools asks nothing at MEMORIZE.
- **Built:** game.json `confirm_spells` (yes_lit, gap 1, magenta, pending_col 0; camp_screen.gd). Ours `g361/o_sd361b`
  k12-k14 against k09-k11: **0 px** (before, `o_sd361`: EXIT from column 1, a yellow prompt, NO lit). The
  known-differences line is replaced (the lab start's place line, below).
- **Open (lab):** from `p163a_start` ours' camp reads 11,2 S 00:04 where the original reads 3,6 W 00:18 (rows 9-11 and
  16, 548 px on every camp frame since chat 359): ours seems to replay the import's opening (its `n Enter Enter`);
  known-differences.

### 7.118 The lab start `p163a_start`: the harness, not ours (main chat 362, 2027-01-01; lab only)

- `p163a_start` runs Pools' start script: Rolf's tour, YES / NO with YES lit. pdlab's `boot.py` presses Return until the
  walking menu, so the original's film takes the tour and opens at 3,6 W 00:18 (`g361/pd/sd361_p361s` k00). Ours' usual
  prefix `n Enter Enter` declines it (11,2 S 00:04). Ours with Enter through the tour (`g362/o_a362` k01-k06 the tour's
  pages; `o_b362` k08) ends at **3,6 W 00:18 with MOVE lit**: 840 px from the original's k00, all in the mini-map window
  (x 232-319, rows 11-17). From this start ours' prefix is eight Enters. known-differences: the line closed.


### 7.119 The camp's SAVE: SAVE WHICH GAME lights A; QUIT TO DOS magenta (main chat 363, 2027-01-01; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab `g363/pd/sv363_p163a_start`, the Player's `p163a_start`, keys `e s h n`): SAVE WHICH GAME (magenta)
  with **A lit** (k02); H saves and asks **QUIT TO DOS** YES NO with the prompt **light magenta** and NO lit (k03); NO
  comes back to the camp menu with SAVE lit (k04). Second look: Talonius' Pools saveload.pas SaveGame resets the
  letters' light before the menu, and camp.pas CampMainMenu asks through YesNoMenu with the game's own colours (Death
  Knights' magenta), read only.
- **Ours before** (`g363/o_sv363`, the QoL save list off): no letter lit (k11), QUIT TO DOS yellow (k12; Pool's);
  the camp after NO equal. **Fixed** by game.json menus `save_letters_lit` and `quit_prompt_colour` 13 (no code):
  `o_sv363b` k11-k13 equal to k02-k04 but the camp fire's frame (117 px, rows 9-11).
- Harness: from `p163a_start` ours took **nine** Enters this time (an EXIT menu stood after Rolf's last page at the
  eighth, `o_sv363` k08); each ours run needs a fresh `mk.sh` folder (a save to H writes over the start).

### 7.120 ALTER's DROP: PICK CHARACTER, DROP <NAME> FOREVER?, ARE YOU SURE? (main chat 363, 2027-01-01; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab `g363/pd`, from `p163a_start`): `al363` (`e a d n esc`): ALTER reads ORDER DROP SPEED ICON LEVEL EXIT;
  DROP asks **PICK CHARACTER SELECT** (magenta, SELECT lit, k03); N does nothing; Esc: ALTER with DROP lit. `dr363`
  (`e a d Return n`): **DROP KELVAN FOREVER? YES NO** (magenta, NO lit, THE PARTY MAKES CAMP... kept, k04); NO: ALTER
  with DROP lit (k05). `ds363` / `dy363` (`... Return y n` / `y y`): **ARE YOU SURE? YES NO** (k05); NO, or YES (KELVAN
  gone, GARRET lit), ALTER with DROP lit and no line (k06). Second look: Talonius' Pools chargen.pas DropCharacterMenu
  and viewchar.pas PickCharacter (read only): the same pages; its farewell / "breathes a sigh of relief" line goes to the
  bottom row, which ALTER's menu draws over at once.
- **Ours before** (`o_al363` k12): Pool's <NAME> / WILL BE GONE and DROP FROM PARTY? (yellow). **Fixed**: game.json
  menus `drop_pick`, camp_screen.gd (Combat's screen) a flag-gated branch: `o_al363b`, `o_dr363b`, `o_ds363b`,
  `o_dy363b` equal in all 22 frames but the camp fire's (109-117 px, rows 9-11).
- Also seen equal (`mr363`, `e m r esc esc a s esc`): Pools' MAGIC reads CAST MEMORIZE SCRIBE DISPLAY EXIT (no REST; R
  nothing); Esc from MAGIC the camp menu, from the camp the walking menu; ours differs only by the mini-map's window
  (known-differences: the place line's wrap).

### 7.121 ALTER's SPEED: the light on FASTER; GAME SPEED (0=FASTEST 9=SLOWEST) = 4 (main chat 363, 2027-01-01; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab `g363/pd/sp363` from `p163a_start`, `e a s f s e esc`): SPEED opens on **FASTER** (k03) with the line
  **GAME SPEED (0=FASTEST 9=SLOWEST) = 4** on row 18; F: 3, S: 4, EXIT: ALTER, Esc: the camp. Second look: Talonius'
  Pools camp.pas CampSpeedMenu (its own light from the first word; gdconsts.pas gameSpeedPrompt), read only.
- **Ours before** (`o_sp363` k12): EXIT lit (the shared light at SPEED's place) and Pool's GAME SPEED = 4
  (0=FASTEST 9=SLOWEST). **Fixed**: game.json menus `speed_opens_first`, words `game_speed` (camp_screen.gd, Combat's
  screen: two flag-gated lines); `o_sp363b` k10-k16 equal but the camp fire's frame.

### 7.122 VIEW: the camp's light after it; Left / Right on the VIEW page's and ITEMS' menus (main chat 363, 2027-01-01; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab `g363/pd`, from `p163a_start`): `vw363` (`e v esc esc`): Esc from VIEW comes back to the camp menu with
  **VIEW lit** (k03); `vx363` (`e v Right Return`): the VIEW page's ITEMS EXIT, **Right lights EXIT** (k03), Return:
  the camp with VIEW lit (k04); `vi363` (`e v i Right Right Left esc esc`): the ITEMS menu READY USE TRADE DROP JOIN EXIT,
  **Right lights USE, then TRADE, Left USE** (k04-k06); Esc: ITEMS EXIT with ITEMS lit; Esc: the camp. Second look:
  Talonius' Pools camp.pas CampMainMenu (its savedChoice put back each time round) and menucore.pas MenuHorizontal
  (an extended Left / Right moves the light, wrapping), read only.
- **Ours before** (`o_vw363` k12: SAVE lit after VIEW's Esc; `o_vx363` k12: Right did nothing, Pool's rule). **Fixed**:
  camp_screen.gd (the camp's own light, `camp_own_lights`, back after the sheet) and game.json menus `view_arrows_move`
  (character_sheet.gd, Combat's screen, flag-gated); `o_vw363b`, `o_vx363b`, `o_vi363b` equal in all frames but the camp
  fire's. Also equal (`wv363`): the walking menu's VIEW, Esc, and MAGIC's Esc.

### 7.123 The shop's APPRAISE page and VIEW's first light; the caravan's shop compared (Combat 283, 2027-01-02; lab only, `GBR_GAME=pools`)

Completion row 3's last cell (the caravan's shop past its menu, §7.81). pdlab (`combat_lab/combat283`, over Combat 261's
`prun.sh`; frames in `combat259/pd/out/c283<tag>_H_rb1`) from main 340's `H_rb1` with §7.81's seed (the caravan, YES, the
stockade), ours `pours.sh` (`GBR_ROLLS=0,5,0,1,1,9`); `cmpp2.py` compares each of ours' frames with the original's and the
one after its pause.
- `cs1` (BUY, Down, Esc, APPRAISE, Esc, VIEW, Esc, POOL, EXIT, the money question's YES): BUY's list, POOL, the leaving
  question and its YES **equal**; two differences:
  - **APPRAISE** (k15-k16): the original's is a page of its own: the view's inside cleared, HALDOR magenta on row 1,
    YOU HAVE A FINE COLLECTION OF: on row 7, **GEMS : 312** on row 9 and **JEWELRY : 52** on row 10, row 24 APPRAISE :
    (magenta) with GEMS JEWELRY EXIT one space apart, GEMS lit. `ap1` (APPRAISE, Enter, Enter, J, K, Esc): THE GEM IS
    VALUED AT 500 PLATINUM. on row 12 under the counts as they were, row 24 **SELL** alone at column 0 (no query; KEEP
    not offered: HALDOR is overloaded), then the page drawn again (GEMS : 311) with **GEMS lit again**; J: THE JEWEL IS
    VALUED AT 850 PLATINUM., K nothing, Esc sold it (JEWELRY : 51). `ap2` (a gem sold, then VIEW): 500, PLATINUM 2136
    to **2636**: the whole value paid. Second look: Talonius' Pools money.pas AppraiseMenu (read only): both counts
    always, the menu's slots set afresh each pass, SELL KEEP under an empty query, each of Pool's values and ranges
    halved and in platinum, GivePlatinum(value) on SELL, KEEP's item type 47 with name word 122 (a gem) or 123 (a jewel).
    Ours had Pool's: the collection in the text box (312 GEMS, 52 PIECES OF JEWELRY), GEMS JEWELRY EXIT with no prompt,
    values in gold by Pool's table (VALUED AT n GP.), SELL paid value / 5.
  - **VIEW** (k19-k20): the original's sheet opens with **ITEMS lit** (ours TRADE, the shop's VIEW's place); after Esc
    the shop's menu lights VIEW again (its own light, shop.pas ShopMainMenu's defaultSelection).
- **Fixed** (scripts/shop_screen.gd, Combat's screen, flag-gated; content/pools game.json `appraise` {page, labels,
  value_query "", unit PLATINUM, value_divisor 2, sell_divisor 1, keep_item}, menus first_word_on_open `shop_view`):
  `o_cs1b` k05-k27 **0 px** (k03 the lake's cycling, as §7.81); `o_ap1b` 0 px but the value's digits on row 12 (k11,
  k15, k17: the dice); `o_ap2` 250 paid whole (2136 to 2386), the same rule. Not seen: KEEP (needs a buyer with room).

### 7.124 The item list's YES / NO and TRADE WITH WHOM?: Left / Right, Enter (main chat 364, 2027-01-02; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab `g364/pd`, from `p163a_start`; KELVAN's unreadied ELIXIR, Down x4 on his list): `yo364` (`e v i Down
  Down Down Down d Right Left n t Right Left esc esc esc`): **LOSE IT? YES NO** with NO lit, **Right lights YES, Left
  NO** (k08-k10); N: DROP lit; **TRADE WITH WHOM? SELECT EXIT** with SELECT lit, **Right lights EXIT, Left SELECT**
  (k12-k14); Esc: TRADE lit (Combat 261's whom_esc_exits). `ye364` (`... d Return d Right Return t Return`): **Enter at
  LOSE IT? takes the lit word**: NO (k09, DROP lit), then after Right YES (k12: the ELIXIR gone, HALVE on the menu).
  `d` / `t` on a readied item only light the word (`yn364` k04, k08). Second look: Talonius' Pools menucore.pas
  YesNoMenu and charhlp.pas SelectChar, both through MenuHorizontal, read only.
- **Ours before** (`o_yo364` k16-k22): NO and SELECT stayed lit (Pool's rule, main chat 90), Enter did nothing at LOSE
  IT?. **Fixed**: game.json menus `view_arrows_move` now covers the item list's YES / NO questions and TRADE WITH WHOM?
  (character_sheet.gd, Combat's screen, flag-gated) and `yes_no_enter` (Curse's and Silver's switch). After:
  `o_yo364b` k03-k17 and `o_ye364b` k07-k13 equal but the camp fire's frame (117 px in rows 9-11 on three frames).

### 7.125 A camp cast's pages: the pace not ruled (main chat 364, 2027-01-02; lab only, `GBR_GAME=pools`)

- **Seen** (pdlab from `p163c_phlan_rested`, TOMAS's PRAYER from camp MAGIC, the key sent by g364's `shots324.py`
  `sendbc:N` and shots as fast as `import` takes them): `cp364` at the save's game speed 4 (`ss364`: GAME SPEED ... = 4):
  KELVAN IS PRAYING at 0.21 s, TOMAS at 0.69, HALDOR at 0.93, the list by 1.16 (b10_00-b10_04), about 0.24 s a page;
  `cq364` at speed 9: about 0.35 s a page (b19_00-b19_06), the list by 2.35 s. The pages scale with the speed but not as
  PauseOnly's game speed x 100 ms (Champions' do: champions-changes 'main chat 364'), the PRAYER lines come from
  ResolveSpell's path in Talonius' Pools magic.pas (read only), and the log's clock ran backwards once mid-burst: **not
  ruled**. Ours holds Pool's (speed + 1) / 5 s, 1 s a page (known-differences).
### 7.126 The shop's APPRAISE KEEP, the shared light and the text box (Combat 284, 2027-01-02; lab only, `GBR_GAME=pools`)

§7.123's open cell (KEEP) and what the runs around it showed. pdlab (`combat_lab/combat284`, `combat261/prun.sh`; frames in
`combat259/pd/out/c284<tag>_H_rb1[z]`) from main 340's `H_rb1` at the caravan's shop, ours `combat284/pours.sh` (`GBR_ROLLS=0,5,0,1,1,9`).
- `kp1` (Down to ALWYN, APPRAISE, Enter, K, Esc, VIEW, ITEMS): ALWYN has room and under 16 items, so **SELL KEEP** (k13);
  K keeps the gem (GEM last in VIEW's ITEMS, k21: type 47, word 122 as built in §7.123) and the page comes back with
  **JEWELRY lit** (k15). Ours lit GEMS: the page's light is the one shared light, the place of the word last taken (KEEP
  the second), the first word when that is past the menu's end (Talonius' Pools menucore.pas MenuHorizontal,
  horizMenuChoice, read only); §7.123's GEMS after each SELL was the same rule. Down keeps the text box (THEY SET UP A
  TEMPORARY STOCKADE., k09); ours emptied it.
- `ap3` (POOL first, then APPRAISE): POOL pools gems and jewellery too (Pools' coins are platinum, gems, jewellery), so
  APPRAISE has nothing; **POOL emptied the text box** (k09): shop.pas ShopMainMenu redraws after POOL by APPRAISE's last
  ok, read before any APPRAISE from whatever the stack holds (here true). Ours kept the line.
- `ng1` (a lab copy `combat284/sv/H_rb1z`, ALWYN's gems and jewellery poked to 0; Down, APPRAISE): NO GEMS OR JEWELRY,
  then **the text box empty** (k11): Pools' shop redraws after every APPRAISE (Pool's and Curse's only after one that
  found something). Ours kept the box.
- **Fixed** (scripts/shop_screen.gd, flag-gated; content/pools game.json shop `pool_clears_text`, `step_keeps_text`,
  `appraise_none_clears_text`; the appraise page's light no longer reset for `labels`): `o_kp1b`, `o_ap3b`, `o_ng1b`
  **0 px** but the value's digits (kp1 k13: the dice); §7.123's `cs1`, `ap1`, `ap2` again as before (`o_*c`).

### 7.127 A missile weapon reaches its ITEMS range, not one less (Combat 285, 2027-01-02; lab only, `GBR_GAME=pools`)

§7.115's open item (a missile's TARGET range) and what it turned up. Talonius' Pools cbtacts.pas CombatAimMenu (read only)
takes the ITEMS range itself as the aim's range (`effRange`), and combatai.pas the same for the AI's reach; Pool's, Curse's
and Silver's take the range less 1. The to-hit band is (range - 1) div 3 in all four.
- Filmed: pdlab (`combat279/pd/prun.sh`, combat278's `sv/R66t`; keys `combat285/tt3_keys.txt`: camp ALTER ORDER puts TOMAS
  sixth, REST to the trees' fight, `until_TOMAS`, AIM, NEXT x7). TOMAS on 29,14 with ITEMS type 6 readied (range 5, thrown
  and hand; the pdlab `cells` table: trees on 26,11 / 25,11 / 27,11, each one square wide and two high): `combat279/pd/o_tt3`
  **k60 RANGE = 5 with TARGET** on the WALKING TREE on 25,11; again k68 (NEXT's second lap); the other trees RANGE = 4
  with TARGET (k56, k58). `o_tt1` (TOMAS second, on 28,13): RANGE 2 / 3 / 4, TARGET on each.
- **Fixed**: party_member.gd `_missiles` (game.json `missile_full_range`): the reach is the ITEMS range; a new
  `missile_band` keeps the to-hit band at (range - 1) div 3 (combat.gd `shoot`). Ours `combat285/o_tt3b` (pours.sh, proj =
  this tree + combat279's lab patches, `SEED=3`, `origaim`): k55-k69 **0 px on rows 23-24** against o_tt3 k54-k68; with
  the flag off (`o_tt3c`) k61 and k69 lack TARGET (334 px). The map differs by ours' turn order (NACACIA's blow, a tree's:
  no trace of the original's initiative), not by the aim.
- Still not built: the aim's range by the line to the aim's own square for a missile (a hand weapon's is, §7.115): from
  29,14 the tree on 25,11 is 5 to either of its squares, so no frame tells the two apart yet; the aim's missing clear-line
  test (the routine's `found` is unused) likewise unseen.

**Fixed**: one (lab only); code change: yes.

### 7.128 The temple's YES / NO and cure list on Left / Right; a camp cast's pace ruled (main chat 365, 2027-01-02; lab only, `GBR_GAME=pools`)

- **Elminster's HEAL in Limbo** (pdlab `g365/pd/ty365_H_g67e`: main 334's `lve` keys to CAST CURE ANYWAY? with NO lit,
  then `Left Right Left Right Enter Right Left Right Escape`): **Left / Right move the light at CAST CURE ANYWAY?** (YES,
  NO, YES, NO: k64-k70), Enter on NO back to the list with EXIT lit (k72); **the list's HEAL EXIT moves on Left / Right
  too** (HEAL, EXIT, HEAL: k74-k78), Esc: HEAL VIEW REPAIR EXIT with HEAL lit (k80, ours already). Ours' code took
  neither arrow there: **fixed**, game.json menus `temple_yes_no_arrows`, `temple_list_arrows` (Silver's switches, main
  chat 365; temple_screen.gd, Combat's screen). After: `g365/o_ty365` k62-k80 **0 px** (pdc.py).
- **A camp cast's pages** (the Lead 05:06, main 364's request (b)): one PauseOnly at P104's speed 4, 0.4 s (game.json
  `cast_page_s`); the films' 0.24 s a page stays in known-differences (Silver's capture: about 0.10 s a page under the
  lab's DOSBox, silver-blades-changes §74).

**Fixed**: two (lab only); code change: yes.

### 7.129 The shop's money question on Left / Right (main chat 366, 2027-01-02; lab only, `GBR_GAME=pools`)

- **The caravan's shop** (pdlab `g366/pd/sq366_H_rb1` from main 340's `H_rb1`: `m dsw7DD8=e4bd0ad7 Right Return Return`,
  POOL, EXIT): AS YOU LEAVE A MAN SAYS, "EXCUSE ME BUT YOU HAVE LEFT SOME MONEY HERE." DO YOU WANT TO GO BACK AND GET YOUR
  MONEY? YES lit (k11); **Right NO, Right YES, Left NO** (k13-k17), Esc and E nothing (k19, k21), Left YES (k23), Enter on
  YES back to the shop with EXIT lit (k25). Talonius' Pools shop.pas / menucore.pas (read only): a MenuHorizontal. Ours'
  light stayed: **fixed**, game.json shop `ask_arrows` (Silver's switch, main chat 365). After: `g366/o_sq366` **0 px** on
  all ten paired frames (pdc.py).

**Fixed**: one (lab only); code change: yes (content only).

### 7.130 Row 24's last fights: the patrols, and the tile set's status-9 copies out of the experience (Combat 287, 2027-01-02; lab only, `GBR_GAME=pools`)

- **The great chamber** (pdlab `c287ch1` from main 334's `H_hg`; ours `GBR_ROLLS=5,6,2,0`): the mercenaries placed
  **41/41**, the chancellor's fight **20/20** (cmpf.py; ours logs a field block a round, paired by hand to the MARGOYLE one).
- **The patrols** (ECL1.36's 0x8450: an event-0 square rolls 1 in [01A1]+1, then Random(8) over the bands not met, mask
  [01A6]; lab saves `combat287/psv/H_pw0-7` at 4,5 N with every band but one met, so each band comes with no seed;
  `batchPW.sh`): all eight placed equal, 17/17, 22/22, 11/11, 15/15, 30/30, 15/15, 13/13, 16/16.
- **The won pages differed**: band 0 (six GNT COCKATRICEs at 2000, four BASILISKs at 1224, a DRACOLISK at 2632) gave
  **3254** each in the original (19528 / 6, the xpall dump: the ten GREAT BASILISKs at status 9, in play 0, left out) and
  **9304** in ours. Combat 282's rule (a status-9 reserve counts, Champions' Duerghast, 1972) also counted Pools' ten
  tile-set copies at status 9 (Combat 243). **Fixed**: the rule is now behind game.json `reserve_exp` (Champions only).
  After: band 0 3254 (k07), band 1 4040, band 2 3567 (two medusas, two dracolisks, a beholder), bands 3-7 equal (wincmp.py,
  0 px in the page's text). Bands 2 and 6's first original runs found a pile (THE PARTY HAS FOUND TREASURE); pw2's second
  run (`c287pw2v`, with VIEW) found none and equals ours at 0 px: the member's weapon thrown under the lab's QUICK (Combat
  279, §7.112), not a difference.

**Fixed**: one (lab only; every Pools fight with the tile set's copies was over-paid since Combat 282); code change: yes.

### 7.131 Thorne's Cave's vaults and the old man's pile; the treasure's coin list (Combat 288, 2027-01-02; lab only, `GBR_GAME=pools`)

Lab `combat_lab/combat288` (batch.sh: the original by combat279/pd/prun.sh, ours by combat285/pours.sh, the same keys;
cmpk.py each frame at 320x200). Copies of the route's `H_p170t_thorne_buffed` (Raizel in the party, Thorne alive,
[0150] 159: the second blast sounded). ECL1.34's vaults are square codes 27 (13,6) and 32 (1,9), both 0x8914, entered
only facing south from the code-40 / code-20 squares, where Raizel disables the lock (without her: A MAGICAL LOCK SEALS
THE DOOR.).
- The east vault (`va`, from 13,4 S): RAIZEL MOTIONS YOU TO THE SOUTH WALL ..., THE PARTY HAS FOUND TREASURE, EACH
  CHARACTER RECEIVES 24000 EXPERIENCE POINTS. (TREASURE 1000, 400, 30), VIEW TAKE POOL SHARE EXIT, VIEW's sheet: 0 px.
- The west vault after the first ([00A0] 1, `vb`): RAIZEL SCREAMS AS THE FLOOR BENEATH HER COLLAPSES ..., then the pile:
  0 px. The emptied vault ([0151] 27, `ve`): THE VAULT IS EMPTY.; [0151] 155 (`vf`): THE BLACK MAW OF A PIT OPENS AT
  YOUR FEET.: both equal but ours' mini-map (QoL).
- The old man (9,6 from 9,7 N, [0156] 1, `om`, `ot`): his three pages, the pile (items 159 and 163), VIEW and TAKE: 0 px.
- **Differed and fixed: the pile's TAKE coin list** (`vt` k13-k17, second look `vg` k13-k27 with the gems): the original
  lists JEWELRY, GEMS, PLATINUM (each coin put before the last), SELECT TYPE OF COIN SELECT EXIT with SELECT lit each time
  it opens, and asks HOW MUCH JEWELRY  WILL YOU TAKE? / HOW MANY GEMS  WILL YOU TAKE? (two spaces: the name ends in one);
  ours listed PLATINUM first, EXIT alone, HOW MUCH PLATINUM WILL YOU TAKE?. Talonius' Pools money.pas TakeMoneyMenu, read
  only, agrees. content/pools game.json coin_menu, coin_list_high_first, take_ask, take_ask_gems (Silver's and
  Champions' flags; the light not kept, Curse's). After: `vtb` and `vg` 0 px on every frame (the typed 10 gems, the list
  after, Esc).

Row 10 now checked: every fight (Combat 273, 277), every page (main 323, 333) and both piles compared. **Fixed**: one
(lab only; every Pools treasure's TAKE of coins); code change: no (content only).

### 7.132 The Aerie's caches, the sword in the bones, the locks' menu and the dying dragon; a PRINT after WHO (Combat 288, 2027-01-02; lab only, `GBR_GAME=pools`)

Lab `combat_lab/combat288` as §7.131 (cache.sh: the original's RANDOM read by a peek, then given to ours by GBR_ROLLS;
cmpk2.py leaves out ours' mini-map). Copies of Combat 273's `a_h2` (block 33, [0142] 1, [0143] 1, [0144] 0).
- **The dying dragon** (the duel hall's fifth visit: [0143] 4, 7,6 from 7,5 S; 0x88DE): A DRAGON LIES ON THE GROUND ...,
  KILL IT MAKE IT TALK LET IT BE; each answer (`dd1`-`dd3`: YOU KILL THE HELPLESS DRAGON EASILY.; the talk, JOURNAL ENTRY
  70 and THE DRAGON'S LIFE SLIPS AWAY ...; THE DRAGON'S EYES GO BLANK ...) equal but the picture's cycling phase.
- **The sword in the bones** (11,10 from 12,10 W; 0x9A3F): YES (`sk`: the rats, the pile with item 157, VIEW, TAKE) and NO
  (`sn`) equal but the place line's known wrap beside ours' mini-map (QoL).
- **The four locks** (7,2 N, walking into the door; 0x9B6E): NOTHING (`lk0`), USE KEYS without the keys (`lk1`: YOU DO
  NOT HAVE ALL THE KEYS.) and with [0144] 15 (`lkk`: THE FOUR KEYS FIT ...), FORCE (`lk2`), PICK (`lk3`, the second
  member), KNOCK (`lk4`: NO ONE HAS THAT SPELL.): equal after one fix.
- **The caches** (codes 23-25 at 6,10, 13,12, 11,6 with SEARCH on; 0x9D07, the item 80 + RANDOM 29: rolls 19, 20, 26 given):
  YOU FIND A CACHE ..., the pile, TAKE's ITEMS list: 0 px (`c23`, `c24`, `c25`; the known place-line wrap aside).
- **Differed and fixed: a PRINT after a WHO.** FORCE and PICK run WHO WILL TRY?, two PRINT_RETURNs and THE DOOR REMAINS
  LOCKED.: the original (`lk2` k11-k13, second look `lk3` k13) blanks the box at the WHO (the prompt on row 24 only) and
  prints the line on row 21, two rows under where the menu's three-row text ended; ours printed WHO WILL TRY? on row 17
  and the line on row 19. Talonius' Pools eclvm.pas EclWho, read only: ClearRect(1, 17, 38, 22) and no cursor move.
  content/pools ecl.json who_keeps_cursor (Curse's rule), and scripts/ecl_vm.gd `_who_blank_text`: the rule now covers a
  PRINT_RETURN or PRINT right after the WHO (before, only DAMAGE's box). After: `lk2c`/`lk2d`, `lk3` 0 px. Curse,
  Champions and Silver set the same rule (their EclWho the same ClearRect, read only; not seen there).

Row 9 now checked: every fight (Combat 262, 273), every page (main 323, 333) and these. **Fixed**: one; code change: yes.

### 7.133 Vala's cave's other pages; the walking light after an interrupted rest (Combat 288, 2027-01-02; lab only, `GBR_GAME=pools`)

Lab `combat_lab/combat288` as §7.131; copies of the route's `H_p166a_vala_entrance` (no Vala) and
`H_p166r_breach_door_trained_buffed` (Vala in the party, [01AD] 15, [01AA] 1).
- **DO YOU WANT TO LEAVE THE CAVE?** (0,8, walking west from it; 0x818C): YES to the overland's A NARROW CAVE ... DO YOU
  ENTER? (`V_lvy`), NO (`V_lvn`), and with Vala in the party, [01AB] 0 and 128 (`V_lvd`, `V_lvg`): equal. Both games
  leave at once with Vala too: FIND_NPC (Talonius' Pools EclFindNpc, read only: the name and the NPC byte, record +0x147,
  Vala's 0xB2) answers 255 in the original's run, as in ours, so VALA SAYS SHE WILL STAY ..., the disappointment,
  GIANTS RELIEVE YOU OF VALA'S BODY., the worldstone's line (0x8822) and 'THAT'S ALL OF THEM ...' (0x9D9D) were not
  reached: left.
- **'YOU HAVE FOUND THE MAGIC?'** at 14,8 with [01AD] 7 (0x9069): YES (THE GIANTS SEE YOU ARE LYING. THEY HURRY YOU
  ALONG., `V_mgy`) and NO (the question and THEY HURRY YOU ALONG., `V_mgn`): equal. With [01AD] 15 and [01AA] 0 (`V_vm`):
  THE EASTERN WALL TREMBLES ... 'I AM VALA.', SHE IS A STRIKING FIGURE ..., the staves' question, NO: equal; [01AA] 2
  (`V_hu`): the staves' question, NO: equal.
- **The ear at the wall** (15,8, SEARCH on, [01AE] 231; 0x99AD, `V_ear`) and **PAY OFF** at 3,8 (KELVAN's 100 platinum:
  THE GIANTS GRUMBLE BRIEFLY ..., `V_pay`; GARRET's none: the fight at once in both, `V_pal`, its first figure and
  count the dice as Combat 259's): equal but the known place-line wrap beside ours' mini-map. The quiet room (8,5) ran
  nothing in either game (`V_qt`, `V_qs`).
- **The rest's interruption** (ENCAMP, REST; 0x8120 THE NOISE FROM THE DIGGING BREAKS YOUR CONCENTRATION ...): the page
  equal; **differed and fixed: the walking menu after it lit MOVE in ours, ENCAMP in the original** (`V_rs` k07-k09: Enter
  camps again; second look `V_rs2` from 4,8: Right, Enter toggles SEARCH in both). Talonius' Pools eclvm.pas GameLoop,
  read only: the walking loop's choice put back after EnterCamp, which runs the area's entry 4 when the rest is broken.
  scripts/main.gd (the rest script's end gives back `_walk_light_at_camp`, under game.json menus walk_light_kept:
  Pools and Death Knights; Death Knights not seen). After: `rsb` k05-k07 0 px (the camp's picture phase and ours' save
  list, QoL, aside).

Row 5 stays partly: Vala's leave pages, the worldstone's line and 'THAT'S ALL OF THEM' need a lab party whose Vala
FIND_NPC finds. **Fixed**: one; code change: yes.

### 7.134 Kuto's gate's treasure and Phlan's armory; the shop menu's Left / Right (Combat 288, 2027-01-02; lab only, `GBR_GAME=pools`)

Row 1's pages main 308 / 309 logged for Combat. Lab `combat_lab/combat288` as §7.131.
- **Kuto's gate** (the route's `H_p164b_kuto_gate`, 1,4 W; SHALL WE GO NOW? YES, the advance, TREASURE 0, 0, 0, 3 x item
  250): THE PARTY HAS FOUND TREASURE, the pile's VIEW TAKE POOL EXIT, VIEW's sheet and item list (`K_gate`), TAKE's
  ITEMS : TAKE EXIT, THERE IS STILL TREASURE LEFT ..., THE GUARDS OPEN THE GATE ..., the journey's pages (`K_take`):
  0 px but TAKE by KELVAN, who can't carry it: ours holds OVERLOADED 1.5 s, the original redraws at once (known,
  Jeremy's P71; known-differences).
- **Phlan's armory** (map 17's code 37 at 10,13 from 10,12 S; ECL1.16 0x9126, SHOP 1; `P_arm`): 'WILL YOU BUY?', YES,
  BUY VIEW POOL APPRAISE EXIT, BUY's list (TWO-HANDED SWORD 6 ..., PERSONAL FUNDS / POOLED FUNDS), Esc: equal.
  **Differed and fixed: Left / Right at the shop's menu** (k15-k27: Right lit VIEW, POOL, APPRAISE, EXIT, then BUY
  again; ours kept BUY): content/pools game.json shop.arrows_light, scripts/shop_screen.gd (Left / Right only; Silver's
  menus.arrows_light also takes 4 / 6 and the script and fight menus). Second look `P_arl` (BUY's list: Right, Right
  lit EXIT, Enter left the list, Left lit APPRAISE, Enter: its page): 0 px after; `armb` 0 px on every frame (the
  place line's known wrap beside ours' mini-map aside). Talonius' Pools shop.pas ShopMainMenu and menucore.pas
  MenuHorizontal, read only.

Row 1 stays partly (its other pages not reread here). **Fixed**: one; code change: yes.

### 7.135 Zhentil Keep's street scenes, the guards at the west gate (Combat 288, 2027-01-02; lab only, `GBR_GAME=pools`)

An event audit of block 19 (every square code's handler against §7.16, 7.35-7.39, 7.65, 7.67, 7.68, 7.88) left
these. Lab `combat_lab/combat288` (batchz.sh: the original's seed `dsw7DD8=20000253` as Combat 273's, ours' d99 by
GBR_ROLLS=0); copies of Combat 273's `z_wg` (8,15 N, [00A9] 11).
- **The four street scenes** ([00F9] 0-3, a code-0 square after 12 steps and a d99 under 10; 0x8336): DROW ARE SHOVING
  AN OLD MAN ... WATCH: A WOMAN SOBS NEARBY ..., APPROACH WOMAN: THE WOMAN IS STARTLED ... WHAT DO YOU ASK HER ABOUT?,
  ZHENTARIM / WAGONS / CRYING ([00A7] 0) and SHE TURNS AND BOLTS AWAY. (`Z_s1a`, `Z_s1c`, `Z_s1e`); LEAVE from either
  menu: YOU MOVE QUICKLY AWAY FROM THE SCENE. (`Z_s1f`, `Z_s1g`); TOWNSMEN MELT INTO THE SHADOWS ... (`Z_s2`), A WAGON
  DRIVEN BY DROW ... (`Z_s3`), YOU OVERHEAR TWO MEN TALKING ... (`Z_s4`); ATTACK won (`foesz=*`): the won page, the pile,
  THERE IS STILL TREASURE LEFT ... NO, THE WOMAN PUSHES THE OLD MAN ... DO YOU APPROACH HER? YES, the question on row 18,
  ZHENTARIM (`Z_s1y`): **0 px on every frame**.
- **The west gate's guards** (code 10 at 0,10, the wall ahead 14; 0x8E4C): GUARDS BLOCK YOUR WAY. 'YOU ARE NOT
  AUTHORIZED ... CLERICS IN MANSHOON'S TOWER.' (`Z_ap`): equal.
- The training hall (code 5, PROGRAM 0; `Z_tr`): the menu equal; CREATE NEW CHARACTER is the known unbuilt one.

Row 11 checked. **Fixed**: none.

### 7.136 Manshoon's Tower's other pages; SPELL searches the party (Combat 288, 2027-01-02; lab only, `GBR_GAME=pools`)

An event audit of block 48 (the dispatcher `ON_GOTO [00A6], 39` at 0x84AC and the move script against §7.16, 7.20,
7.37, 7.58, 7.74, 7.89) left these. Lab `combat_lab/combat288` (batch.sh, the same keys in both), copies of Combat
273's `m_b` (level 0) and `m_19` (level 2):
- **Level 0**: A SIGN. 'PREPARE TO BE EXAMINED.' (code 9, 14,14; `T_sg`); BEHIND YOU, A SECRET DOOR SNICKS SHUT!
  (code 10 facing N, 0,14; `T_sn`); A CRYSTAL WALL! (code 28 after the necklace, [0164] 2; `T_cw`); A GLOOMY,
  HIGH-CEILINGED ROOM. (code 16; `T_gl`); YOU ENTER THE PALATIAL CHAMBER OF MANSHOON. and NEW_ECL 49's MURMURS AHEAD
  ... SHOOT WAIT CHARGE MAGIC (code 50; `T_pc`): **equal** but ours' mini-map.
- **The upper tower** ([00A1] 3, [00A5] 1): MANSHOON FLED THROUGH THIS MAGIC PORTAL ... (code 39 facing N, [0167] 6;
  `T_mf`) and THE ROOF IS COLLAPSING! DEBRIS RAINS DOWN! (`T_rf`) equal; DAMAGE 2, 1, 6, 2, 56 (two attack rolls
  against AC): the original missed in five seeds and hit NESSA for 3 in the sixth (`dsw7DD8=0badf00d`, k04): the hit
  line in white, the place line gone, as ours' hits (`T_rfb` k03). Dice only (ours hit in each of three runs;
  Talonius' Pools EclDamage and AttackRollNoAttacker, read only, roll as ours but for the defender's attack-roll
  effects: invisible, blinking, the magic cloak: not looked into).
- **The gelt's corridor** (level 2, 8,2 S three steps; `T_ge`): FROM NOWHERE YOU FEEL A PAINFUL GAZE., THE PAIN GROWS
  STRONGER!, THE ETHEREAL GELT IS OVERHEAD ...; then the original asked WILL NESSA UTTER THE POWER WORD TO BLIND THE
  GELT? (0x8D59 SPELL 123; k09), YES: YOU SPEAK THE WORD., IT IS BLINDED! (k11, k13); ours went on to THE GELT'S EYES
  LOOK ON HALDOR! and its damage. **Fixed**: SPELL in Pools searches each member in play, its 141 memorized slots
  (content/pools/ecl.json `spell_wiz_slots`, `spell_slot_count` 141; Talonius' Pools EclSpell, read only); after it
  the original then showed HALDOR's name still white beside the lit ALWYN (k05-k17), ours HALDOR cyan: the lab's Up
  at the gaze's PRESS BUTTON steps the member from NESSA (0x8C4B's LOAD_CHAR loop) to ALWYN, and the original redraws
  only those two rows, so HALDOR's lit row stays, through the script's end and the next step. **Fixed** (ecl.json
  `press_step_two_rows`, main.gd `_stale_press`: as the walking menu's, main chat 318; Talonius' Pools eclmenu.pas
  MenuHorizontalCharacterSelect, read only): every frame equal but ours' mini-map (`T_geg`).
- Not reached: A TUNNEL LEADS HERE. (0,15 is walled on both sides in both games: the arrival from the Descent);
  the move script's stairs (YOU GO TO LEVEL n., STAIRS LEAD UP / DOWN.), TRANED HALTS (Traned in the party), the north
  gate and THE WAGON GATE IS SEALED! (the wall types ahead; lab positions gave no page in either game).

Row 12 stays partly (the move script's pages).
