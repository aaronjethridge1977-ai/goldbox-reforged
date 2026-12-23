# Death Knights of Krynn: what changes from Champions of Krynn and Pools of Darkness

The Lead's item (2026-12-22 18:5x, from Jeremy's yes the same day, 17:3x): Death Knights of Krynn in our engine. **Step 1,
research only, no engine code**, in the form of `docs/champions-changes.md`: what our engine needs to run Death Knights
(DKK, the GOG copy), and which of the Pools of Darkness generation's prerequisites (`docs/krynn-plan.md` section 1b:
the script table, the .PTY save, the one-row combat menu) ours already has. Combat Chat 207, 2026-12-22 18:58-.
Sources, each line tagged:

- *files*: DKK's own game files (the project's `Death Knights of Krynn` folder, read only, never committed), decoded
  with our tools (`tools/dax.py check`: **631 blocks, 0 size mismatches**; `tools/ecl.py --pools`: **all 25 script
  blocks of ECL1-3 decode with no errors**, every one loaded at 0x8000) or read from their strings (START.EXE's strings
  are readable; GAME.OVR is an `FBOV` overlay).
- *save*: the six characters and the saved game in the folder's `SAVE` (slot A: SIR DRYDEN, LILLITH, TANAR, FLAVIUS,
  NEACAIL, CELESTE).
- *Player*: seen live in DOSBox by the Player lane, which played DKK through to its ending (Player 468, 2026-12-22;
  `tools/original_player/orig.py` "deathknights", Players 419-421, Coach 33). Their fight saves for Jeremy are in
  `.lab/for-jeremy/deathknights-*` (the j12 crypts, the Dread Wolf, Sturm's altar, the vampires' ambush, Sir Durfey,
  Lord Soth).
- *rebuild*: Talonius' Pools of Darkness rebuild, **read only to learn the rule; nothing copied** (CLAUDE.md). No rebuild
  exists for any Krynn game, so a rule read there is Pools', and DKK's needs its own sighting.
- **open**: not settled.

Lab: `~/gbr/combat_lab/combat207/dk/` (`ecl_stats.txt`: opcodes, CALL keys and cells by count, from
`combat207/tools/dkops.py`; `ecl1-3_list.txt`; `start_strings.txt`, `ovr_strings.txt`; test pictures).

## The prerequisites: what ours has

`docs/krynn-plan.md` (1b, and "Before Death Knights starts") makes the Pools of Darkness generation a condition. Ours
has none of it in the engine yet; there is no `content/pools/`.

| Prerequisite | DKK's | Ours today | Size |
|---|---|---|---|
| **The script table** | Pools' opcode table: the 25 blocks decode with it, none with Curse's (*files*). Only opcodes 0x00-0x41 are used; none past 0x41. | **Partial, tools only.** `tools/ecl.py --pools` holds Pools' operand counts (main chat 163, from the rebuild). The engine reads a game's `ecl.json` "ops" (names and counts by opcode: `ecl_script.gd`), so the table can come from content, but `ecl_vm.gd` runs ops **by name**, and **11 of Pools' names DKK uses have no handler in ours** (next table). | Medium: a handler per new name, each seen in DOSBox. |
| **The .PTY save** | `SAVGAMA.PTY` 2,913 bytes (Pools' 1,364) and `VAULTA.DAT`; the characters as **four files each** (.GAM, .WIZ, .JNK, .EFF) (*files*, *save*). | **None.** `main.gd` load_original_save reads only `SAVGAM<x>.DAT`; `original_save.gd` writes only that. | Medium: a new reader and writer; the record map from the saves and DOSBox. |
| **The one-row combat menu** | START.EXE's string `Move Aim Use Cast Turn Guard Quick@Delay Bandage Yell View Speed End` (*files*): mixed case; the `@` breaks it. In Pools' menu routine a `@` puts the rest **on a second line**, each word's capital is its hotkey, and only the words the game registers for the moment are shown (*rebuild*: menucore MenuHorizontal; DKK's to see). So it is **one menu over two lines**, not one row. | **None.** Ours draws one-line, upper-case menus; no `@` break, no mixed case, no capital-letter hotkeys (grep: nothing in `scripts/`). The camp's, the shops' and the walking menus are the same mixed-case kind (`Move Area Cast View Encamp Search Look`; `Save View Magic Rest Alter Fix Exit`; `Buy View Take Pool Share Appraise Exit`) (*files*). | Medium: every menu in the game, not just combat's (Combat lane with main). |

**Pools' names DKK uses that ours has no handler for** (counts from `ecl_stats.txt`, *files*; the names are ours, from
`tools/ecl.py`): WAIT_KEY 0x1D (952 uses), CLEAR_TEXT_EXIT 0x23 (440), YES_NO 0x22 (158), MENU_HORIZONTAL_BOX 0x31
(69), JOURNAL_ENTRY 0x1F (42), PLAY_SOUND 0x2C (26), LOAD_FILES 0x21 (23), ENCOUNTER_NOP 0x29 (8), SHOP 0x3C (8),
FIND_NPC 0x37 (6), REMOVE_MEMBER 0x3E (5). **Same name, other operands:** SPRITE_START 0x0C takes 4 (ours 3; 198 uses),
TREASURE 0x27 takes 4 with a list (ours 8; 53 uses). **Not used by DKK:** CLOCK 0x34, FIND_ITEM 0x32, HAS_EFFECT 0x3F,
TAKE_ITEMS 0x40, opcode 0x15. **Open:** every other opcode keeps Pool's operand count in Pools' table, but whether it
keeps Pool's meaning (PARTY_CHECK, MENU_HORIZONTAL, COMBAT, ...) is unchecked: ecl.py's table only records counts.

## Ours for Death Knights (the engine changes by area, main path first)

What the engine needs, in the order a new game's start meets it.

1. **The pack** `content/deathknights/` (lab only until Jeremy's word): `game.json` (files by disk, **one monster set**
   MON1, CPIC1 only, the start script), `ecl.json` with **Pools' table** in "ops" (section 4) and the CALL keys
   **0x2DCB** (62 uses: Silver Blades' refresh key, not Champions' 0x2E10) and **0xC01E** (7, the step, as Champions),
   `record.json` (section 2), then `areas.json` and `wall_marks.json` as blocks are walked. Small once the handlers
   exist.
2. **The script machine's new handlers** (the prerequisites' first table). Medium; the main path: WAIT_KEY,
   CLEAR_TEXT_EXIT and YES_NO are in nearly every event.
3. **The character as four files** and its 216-byte record in memory (section 2): reader, writer, `record.json`.
   Medium.
4. **The saved game .PTY and the vault** (section 3). Medium.
5. **The two-line mixed-case menus** (the prerequisites' third row): every menu. Medium.
6. **The Champions import:** LOAD SAVED GAME then CHAMPIONS, or ADD CHARACTER from DEATH / CHAMPIONS (*book*,
   krynn-plan 1b); the GOG copy's `SAVE_CH` folder is where Champions' saves go (its `read.txt`: "Place your Champions
   of Krynn saves in here") and `DKK.CFG` names both folders (`C:\SAVE\`, `C:\SAVE_CH\`) (*files*). Ours has Champions'
   record (content/champions/record.json) to read from. Medium.
7. **Combat:** the one-menu-two-lines, GUARD, DELAY, BANDAGE, SPEED (all in the menu string, *files*); the undead (the monster list below), death knights' rules (krynn-plan 1b); YELL as Champions. Medium to
   large, Combat lane.
8. **Pictures** (section 1): CPIC1, BIGPIC, BACK, SKYGRND and TITLE blocks decode with our EGA reader; PIC and SPRIT
   blocks don't (**open**: a header our reader doesn't know). Small to medium.
9. **Music:** MUSIC.DAX (8 blocks). Ours plays none (Jeremy, 2026-12-19, for the Krynn builds).

## 1. Data files and formats

- **The same DAX container** (*files*: `dax.py check`, 631 blocks, 0 size mismatches). Files by disk 1-3 for ECL, GEO,
  WALLDEF 1-5, PIC 1-7, SPRIT 1-4, BIGPIC 1-3, 8X8D 1-5, BACK 1-5.
- **One monster set, MON1 only** (Champions: MON1-3) with a new fourth file: **MON1CHA** 64 records of **216 bytes**,
  **MON1WIZ** 14 records of **220 bytes** (only some monsters: ids 14 LICH, 20 VAMPIRE MAGE, 21 VAMPIRE CLERIC, 40, 49,
  50, ...: the casters' spell half, as a character's .WIZ), MON1ITM (63-byte items, 2-6 each), MON1SPC (9-byte effects)
  (*files*). The monsters: NIGHTMARE, SKEL WARRIOR, the dragons (blue, black, red, death, spectral, undead), ARIELA,
  UNDEAD BEAST, UNDEAD ROC, ZOMBIE MINOTAUR and MASTODON, SKELETAL GIANT, LICH, SPECTRAL MINION, WRAITH, WIGHT,
  SPECTRE, VAMPIRE (and MAGE, CLERIC), GHOUL, GHAST, DREAD WOLF, FIRE MINION, DEATH KNIGHT, WHISPER SPIDER, HELLHOUND,
  FLESH and IRON GOLEM, WEREBOAR, WERETIGER, SIVAK, FIRE LIZARD, RHINO BEETLE, WYNDLASS, VODYANOI, HATORI, KUO TOA, ...
  (*files*: the first 40 records' names).
- **CPIC1 only** (106 blocks), as Silver Blades and Champions (P238: `game.json cpic_file` 1 already exists in ours).
- **Combat tiles:** DUNGCOM, WILDCOM (one block each); COMSPR, CHEAD (56), CBODY (128) (*files*).
- **New beside Champions':** BACK1-5, SKYGRND (2 blocks), ITEM0 (one 1,632-byte block), MUSIC (8 blocks), SOUND (one
  14,064-byte block) (*files*). `ITEMS` 2,050 bytes, as Champions'. `DKK.CFG`: `E` (EGA, 16 colours), `A`, `M`, the two
  save folders (*files*).
- **GEO** blocks 1,026 bytes as before; GEO1 holds 32, 33, 34, 36 (*files*).

## 2. The character

- **On disk, four files a character** (*save*): `.GAM` **216 bytes**, `.WIZ` **220 bytes**, `.JNK` the items (252 =
  four 63-byte items in slot A's), `.EFF` the effects (9 bytes each). Pools writes **one** file a character (record,
  items, effects in it: *rebuild*, saveload), so the split is DKK's own.
- **.GAM:** the name at 0 (length byte first), **the abilities in pairs from 0x10** (SIR DRYDEN 18/18 13/13 17/17
  17/17 17/17 16/16, then 0x1C-0x1D the exceptional Strength 0x36 0x36 = 54) (*save*), as Champions'.
- **In memory** (*Player*, Players 420-421, DOSBox): the record is 216 bytes; HP max 0x28, the item list 0x7D (Pools'
  item records: name, next at 42, type 46, plus 50, readied 53, weight 55, count 57), **a far pointer at 0xC2 to the
  casters' spell block** (null for a non-caster), the next member 0xB9, status 0xC7 (4 down, 5 dead, 6 gone), THAC0 0xCB,
  AC 0xCC (60 - v), attacks from 0xCE, HP 0xD6, the effects pointer 0x3A.
- **.WIZ:** all six of slot A's start with zero bytes (*save*); **open**: its map (the spell block the 0xC2 pointer
  holds, the memorized and known spells), and whether a non-caster's file is all zeros.
- **Items** are 63 bytes as Champions' and carry their name as text (`Long Sword +1`, mixed case) (*save*: .JNK).
- Every other field: **open** (the six saves and DOSBox, as Champions' section 2 was placed).

## 3. The saved game, the vault and the import

- **SAVGAMA.PTY, 2,913 bytes** (*files*): byte 0 the disk (1); the party count (6) at 0xA18 and **six 41-byte names**
  from 0xA19 (`CHRDATA1` ... `CHRDATA6`, length byte first, as Silver Blades' and Champions' list); 327 bytes from the
  first name to the end. Pools' .PTY holds, in this order: the script bank, the map state, the saved and live interface
  state, the wall set's id and slot, the character count, the names (*rebuild*, saveload); DKK's fits that order with
  larger blocks (**open**: each block's size and DKK's cells in them).
- **VAULTA.DAT** 12 bytes in slot A, all zero (*files*): in Pools, the money pool then the vault's items (*rebuild*);
  DKK's bank at Gargath Outpost (krynn-plan 1b) is likely this file (**open**).
- **The Champions import:** section "Ours", item 6.

## 4. The script machine

- **Pools' table** (*files*: 25 blocks, no errors, loaded at 0x8000). Blocks: ECL1 2, 16, 17, 32-36; ECL2 48-51,
  64-67; ECL3 80-84, 96-99.
- **CALL keys:** 0x2DCB 62 uses (Silver Blades' refresh key), 0xC01E 7 (*files*).
- **The banks:** the scripts name cells from 0x4BC3 up as Champions' (0x4BC3/4 the map, 0x4BE6-0x4BE9, 0x4BF2, 0x4BFB,
  0x4C00 on) (*files*: `ecl_stats.txt`); the Player's lab places the script bank at DS:0x8C2D (base 0x4B00) (*Player*).
- **Open** (to read in GAME.OVR or see in DOSBox): what each new opcode does in DKK; the character window's cells;
  the start script.

## 5. Rules

The books' rules (paladins, rangers' druid and mage spells, the higher levels, the undead and death knights, the free
temples, the copy-protection word to skip) are in `docs/krynn-plan.md` 1b and the Player's strategy notes; this file
adds none yet. Each is to come from GAME.OVR read in our lab and from DOSBox, as Champions' did.

## 6. Open, for the first DOSBox runs

1. The .GAM and .WIZ fields past the abilities (the Player's lab has the live record at DS:0xA2C6: walk it against the
   files).
2. The .PTY blocks' sizes (a save made in DOSBox before and after one known change).
3. The two-line menu as DKK draws it: which words show when, the highlight, the hotkeys (a fight from a
   `.lab/for-jeremy/deathknights-*` save).
4. Each of the 11 new opcodes' behaviour, starting with WAIT_KEY, CLEAR_TEXT_EXIT and YES_NO.
5. The PIC and SPRIT blocks' header.
