# Placed treasure in the Forgotten Realms sequels' scripts

Main chat 163 (2026-11-28), for the Sources' requests (Curse (5), Silver Blades (4), Pools (5) on the board): every item
list a script's TREASURE hands out, read from each game's own files. **Not here yet:** the places of monsters met through tables (random encounters), Pools' monsters' items, and Silver Blades' and Pools' random items (Curse's: below, main chat 164). Places are given by ECL file and block, the
TREASURE's address, and the start of the last text printed before it (the area and square still to be named).

How it was read: `tools/ecl.py` (Curse and Silver Blades load their ECL at 0x8000 with Pool's opcode table; Pools with
`--pools`); Curse's and Silver Blades' TREASURE names an item block of `ITEM<n>.DAX` (each list number is found in the
ITEM file of its script's number), 63-byte records named by their three words as the game builds them (ours'
`ItemNames` on the game's START.EXE: the records' cached names are unreliable); Pools' TREASURE carries its items inline
as `ITEM0.DAX` record numbers counted from 1 (checked against three texts that name the item: 1:19's MACE +4, Kardal's
dagger in 1:21, the scroll among 1:23's books), named by the words in Pools' GAME.EXE; 255 there is a random scroll.
Lab: `~/gbr/lab/data/c163/curse/`, `sb/`, `pools/` (`gear.txt`, `items.tsv`, the listings).

## Curse of the Azure Bonds (12 lists; lists 1 and 5 are shops' stock, left out)

- ECL2.2 0x8573 (after "YOU HAVE FOUND THE TREASURE ROOM."): Banded Mail +1; Long Sword +1; Potion Extra Healing; MU Scroll With 3 Spells; MU Scroll With 3 Spells; Ioun Stone Deep Red; Dust of Disappearance; Potion of Speed; Potion of Invisibility; Potion of Giant Strength
- ECL2.3 0x9441 (after "BONEGRINDER -- BUT YOU'LL PROBABLY TASTE BETTER.'"): Staff Sling +1; Flail +1; Ioun Stone Pink And Green; Girdle of The Dwarves; Bracers AC 4
- ECL2.4 0x87C9 (after "YOU FIND A LARGE METAL BOX.  DO YOU OPEN IT?"): Flail +2; Mace +2; Bracers ac10; Long Sword +1 Flame Tongue; Long Sword +3 Frost Brand; Elfin Chain Mail; Necklace of Missiles
- ECL3.16 0x8F03 (after "THE DEAD CLERIC CLUTCHES A BONE WAND."): Wand of Defoliation; Wand of Lightning
- ECL3.18 0x9A48 (after "YOU HAVE FOUND A CACHE OF JEWELS AND GEMS!"): Clrc Scroll With 3 Spells; Gloves of Thievery
- ECL4.32 0x954C (after "YOU WISH TO PURCHASE MAGIC, YES?"): Arrow +1; Dart of Hornets Nest; MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; Wand of Magic Missiles; Potion of Invisibility; Potion of Speed; Potion Extra Healing; Javelin of Piercing
- ECL4.33 0x8F0E (after "YOU SUCCEEDED!"): Arrow +2; Wand of Paralyzation; Long Sword +2 Berserker
- ECL4.37 0x80AD (after "YOU DISCOVER A SMALL MAGIC SHOP."): Arrow +1; Dart of Hornets Nest; MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; Wand of Magic Missiles; Potion of Invisibility; Potion of Speed; Potion Extra Healing; Javelin of Piercing
- ECL5.51 0x8FC3 (after "AMONG HIS TREASURES YOU FIND THE HELM OF DRAGONS."): MU Scroll With 3 Spells; MU Scroll With 3 Spells; MU Scroll With 3 Spells; Robe of Powerlessness; Ioun Stone Scarlet And Blue; Ring of Wizardry; Wand of Ice Storm; Wand of Fireballs
- ECL6.64 0x948F (after "WILL YOU?'"): Long Sword +2 Berserker; Long Sword -2 Cursed; Robe of Vermin; Robe of Powerlessness; Hat of Stupidity; Gauntlets of Fumbling; Bracers ac10; Plate Mail Vulnerability
- ECL6.64 0x9575 (after "THESE ITEMS MAY HELP YOUR QUEST.'"): Staff Sling +3; Ring Of Prot. +2; Scroll Of Prot. Paralyzation; Ring of Invisibility; Light Crossbow +5; Blessed Quarrel
- ECL6.66 0x8F55 (after "JUST AS THE DYING MAN DESCRIBED, YOU LOCATE A CACHE."): Gauntlets of Dexterity; Girdle of Giant Strength; Long Sword +5

ITEM2 block 5 and ITEM5 blocks 48 and 50 are named by no TREASURE (given another way, or unused).

### Curse: magic items monsters carry (MON<n>ITM.DAX, by the same block of MON<n>CHA.DAX; where met: the scripts' LOAD_MON with its number, in the monster file of the script's number (Silver Blades has only MON1))

- MON1 block 85 RUSTLE: Two-Handed Sword +1 · an NPC: NPC_ADD at ECL1.82 0x801F (main chat 165)
- MON1 block 88 CYNTHIA: Quarter Staff +1 · an NPC: NPC_ADD at ECL1.82 0x8024 (main chat 165)
- MON1 block 90 GRENDEL: Staff Sling +1 · an NPC: NPC_ADD at ECL1.82 0x8029 (main chat 165)
- MON3 block 17 CULTIST: Ring Mail +1 · loaded at ECL3.21 0x8A62 ("GREEN ROBED CULTISTS."), ECL3.17 0x9186 ("MOANDER FANATICS ATTACK!"), ECL3.17 0x92CA ("KAHEE-LEEEEE!!!!!"), ECL3.16 0x9AB7 ("REMAIN HERE UNTIL YOU ARE CALLED.") and 4 more
- MON3 block 19 ZHENTRIM CLERIC: Mace +1; Splint Mail +2 · loaded at ECL3.21 0x89E8 ("IN FINDING THEM."), ECL3.16 0x8417 ("FOR ZHENTIL KEEP!"), ECL3.16 0x8FDD ("A BAND OF ZHENTIL KEEP MARAUDERS JUMP YO")
- MON3 block 20 ZHENTRIM FGHTR: Broad Sword +1; Banded Mail +1 · loaded at ECL3.21 0x89EF ("IN FINDING THEM."), ECL3.16 0x841E ("FOR ZHENTIL KEEP!"), ECL3.16 0x8FD5 ("A BAND OF ZHENTIL KEEP MARAUDERS JUMP YO")
- MON3 block 21 ZHENTRIM MAGE: Bracers AC 4; Dart of Hornets Nest · loaded at ECL3.16 0x8425 ("FOR ZHENTIL KEEP!"), ECL3.16 0x8FE4 ("A BAND OF ZHENTIL KEEP MARAUDERS JUMP YO")
- MON3 block 24 MOGION: Ioun Stone Incandescent Blue; Cloak of Displacement; Mace +2; Shield +2; Plate Mail +3 · loaded at ECL3.18 0x974F ("FOR YOUR DECISION.")
- MON4 block 32 ZHENTIL FIGHTER: Quarrel +1; Light Crossbow +1; Broad Sword +1; Chain Mail +1 · loaded at ECL4.33 0x861F ("YOU ARE ATTACKED BY THE PRIESTS OF BANE."), ECL4.33 0x8CC2 ("REINFORCEMENTS ARRIVE, AND THE PRIESTS A"), ECL4.33 0x8D46 ("THE PRIESTS ATTACK!"), ECL4.32 0x8676 ("THE HELL WITH THIS.  LET'S TAKE THEM TO") and 11 more
- MON4 block 33 ZHENTIL MAGE: Dart +1; Bracers AC 4; Dagger +1 · loaded at ECL4.32 0x867E ("THE HELL WITH THIS.  LET'S TAKE THEM TO"), ECL4.32 0x87EA ("THOSE ARE THE ONES! LORD FZOUL WILL DEAL"), ECL4.37 0x943B ("FIGHTERS AND MAGES."), ECL4.34 0x8D15 ("YOU ARE ATTACKED BY FORCES OF ZHENTIL KE")
- MON4 block 34 ZHENTIL CLERIC: Mace +1; Chain Mail +1 · loaded at ECL4.33 0x8617 ("YOU ARE ATTACKED BY THE PRIESTS OF BANE."), ECL4.33 0x8CCA ("REINFORCEMENTS ARRIVE, AND THE PRIESTS A"), ECL4.33 0x8D4E ("THE PRIESTS ATTACK!"), ECL4.32 0x8960 ("GET THEM! THEY ATTACKED OUR BROTHERS!.") and 5 more
- MON4 block 41 MINOTAUR: Plate Mail +1; Battle Axe +1 · loaded at ECL4.37 0x938C ("MINOTAURS!"), ECL4.34 0x8A62 ("YOU ARE ATTACKED BY A BAND OF MINOTAURS"), ECL4.34 0x8C12 ("THEY ATTACK!")
- MON4 block 43 DARK ELF LORD: Drow Long Sword +5; Shield +2; Drow Chain Mail · loaded at ECL4.37 0x8F44 ("HE LOOKS UP AT YOU AND DRAWS HIS WEAPON"), ECL4.37 0x918E, ECL4.34 0x8AAD ("OGRES ATTACK!"), ECL4.34 0x8B29 ("GRYPHONS ATTACK!") and 1 more
- MON4 block 72 HIGH PRIEST: Flail +1; Plate Mail +2 · loaded at ECL4.33 0x8627 ("YOU ARE ATTACKED BY THE PRIESTS OF BANE."), ECL4.33 0x8CD2 ("REINFORCEMENTS ARRIVE, AND THE PRIESTS A"), ECL4.33 0x8D56 ("THE PRIESTS ATTACK!"), ECL4.37 0x87B3 ("BEFORE YOU IS A HIGH PRIEST OF BANE.") and 4 more
- MON5 block 48 DARK ELF LORD: Drow Long Sword +5; Shield +2; Plate Mail +3 · loaded at ECL5.51 0x8A89 ("IN AGONY, HE WORDLESSLY ATTACKS.")
- MON5 block 49 DK ELF FIGHTER: Drow Long Sword +3; Drow Chain Mail · loaded at ECL5.53 0x8BB7 ("THEY ATTACK."), ECL5.53 0x8C42 ("IMMEDIATELY."), ECL5.50 0x8115 ("BY SALAMANDERS AND DARK ELVES."), ECL5.50 0x8766 ("THEY TAKE MONEY AND ITEMS.") and 14 more
- MON5 block 50 DARK ELF MAGE: Drow Long Sword +3; Drow Chain Mail · loaded at ECL5.53 0x8BBE ("THEY ATTACK."), ECL5.53 0x8C49 ("IMMEDIATELY."), ECL5.53 0x94AC ("THE OWL BEARS CHARGE."), ECL5.50 0x876D ("THEY TAKE MONEY AND ITEMS.") and 8 more
- MON5 block 51 DARK ELF CLERIC: Drow Mace +3; Drow Chain Mail · loaded at ECL5.53 0x8BC5 ("THEY ATTACK."), ECL5.53 0x8C50 ("IMMEDIATELY."), ECL5.50 0x8774 ("THEY TAKE MONEY AND ITEMS."), ECL5.50 0x87EB ("A PATROL SPOTS YOU AND ATTACKS.") and 6 more
- MON5 block 58 DRACANDROS: Bracers AC 2; Ring Of Prot. +3; Quarter Staff +2 · loaded at ECL5.51 0x8F6D ("STEPS FOR TOO LONG. NOW YOU SHALL BE DES")
- MON6 block 72 HIGH PRIEST: Flail +1; Plate Mail +2 · loaded at ECL6.67 0x8413 ("MINIONS OF TYRANTHRAXUS RUSH TO ATTACK Y"), ECL6.67 0x93D4 ("GLORY, LET YOUR LIVES BE FORFEIT!'")
- MON6 block 73 RAKSHASA: Arrow +3; Long Bow +3 · loaded at ECL6.64 0x8F3F ("THE RED PLUME STEPS AWAY AND FIRES -- A")

### Curse: monsters met through tables (LOAD_MON with a cell operand; main chat 165)

Five LOAD_MONs take the monster from a cell; each cell is written just before from a table in the block's own data
(`COPY_MEM [table], [index], [cell]`), the index a RANDOM, the count a second table plus a RANDOM (lab
`data/c165/curse/lm/tables.py <game dir>`, `full13.py`). A row is "count x monster number name" (the script's MON<n>CHA);
a second LOAD_MON adds the "+" part when its count isn't 0.

- **ECL1.80 0x850F** (PATROL FOREST): index RANDOM 6 (0-6): 80 DISPLACER BEAST, 81 HIPPOGRIFF, 82 ETTIN (x3), 53 BLACK
  DRAGON (x2); count 7, 7, 5, 6, 7, 1, 2, plus RANDOM 1 (0-1). Then TREASURE 0,0,0,0,0,3,1,129 when a RANDOM 2 (0-2)
  draws 2.
- **ECL4.35 0x83C3** (the arena: "YOU ARE BEING ATTACKED BY ..."): index RANDOM 4: 12 GRIFFON, 13 OGRE, 15 OTYUGH, 13
  MANTICORE, 19 ZHENTIL FIGHTER (MON4 37, 35, 9, 38, 32).
- **ECL3.21 0x8537, ECL5.53 0x8941, ECL6.69 0x8534** (the wilderness bands, "YOU SPOT MONSTERS."): 13 rows a table;
  half the time the index is 3 + 3·[4C07] + RANDOM 3, else 3 + 3·[4C07] - RANDOM 3 (so rows 3·L to 3·L + 6 for
  [4C07] = L; the band's morale 60 + 10·L, at most 100). ECL5.53: 3 x SALAMANDER; 1 BLACK DRAGON; 1 SALAMANDER + 2 OWL
  BEAR; 2 DK ELF FIGHTER; 1 WYVERN; 1 EFREETI + 3 OWL BEAR; 1 DK ELF FIGHTER + 3 ANHKHEG; 2 BLACK DRAGON; 2 EFREETI + 2
  SALAMANDER; 1 DRACOLICH; 3 DK ELF FIGHTER + 4 OWL BEAR; 2 DARK ELF MAGE; 1 DARK ELF LORD. ECL3.21 rows 0-6: 4
  CULTIST; 5 LOOTER; 2 SHAMBLING MOUND; 8 SM VEGEPYGMY; 4 LG VEGEPYGMY + 4 SM VEGEPYGMY; 2 SHAMBLING MOUND + 3 CULTIST; 1
  GIANT SLUG. ECL6.69 rows 0-6: 4 GIANT SPIDER; 3 PHASE SPIDER; 3 HELL HOUND; 4 MARGOYLE; 1 PRIEST OF BANE + 4 HELL
  HOUND; 3 THRI-KREEN + 2 PHASE SPIDER; 1 RAKSHASA + 4 HELL HOUND. **Rows 7-12 of ECL3.21's and ECL6.69's tables are
  ECL5.53's bytes** (monster numbers 48-60, MON5's dark elves, dracolich ...; MON3 and MON6 have no such blocks): reached
  only with [4C07] 1 or more there. **They are never reached (main chat 166):** the step code (ECL3.21 0x8249-0x8297,
  ECL6.69 0x8232-0x8280: a square's table value 64-127 other than 100 moves [4C07] by value - 100) is dead, since
  neither block's square tables (ECL3.21 0x8B4F, 0x8B8A, 0x8C00, 0x8C3B; ECL6.69 0x89A3, 0x89E3, 0x8A63, 0x8AA3) hold
  a value in 64-127 but 100 (the leave prompt); NEW_ECL clears 4C00-4C1F (Talonius' Curse, EclInit), so [4C07] is 0
  there and the bands come from rows 0-6 only. Seen in DOSBox: a made save with [4C07] = 2 stepped into ECL3.21 and
  saved 0 (lab `data/c166/cz/r21`), and 0 again after walking to 15,12 (`r21b`).
- The MON1 NPCs RUSTLE, CYNTHIA and GRENDEL above join by NPC_ADD (ECL1.82); LOAD_CHAR (42 sites) always takes a cell.

### Curse: random treasure (a TREASURE item operand of 128 + n; main chat 164)

**The rule** (Talonius' Curse v1.3 EclTreasure and GenerateRandomItem, read only, our words; *code*, not yet filmed):
an item operand of 128 + n makes **n random items**, each by one roll table (there are no numbered tables: 129 is one
item, 139 eleven); **255 gives no items** (the coins only). Each item: a d100:
- **1-60, a weapon, armour or shield:** a second d100: 1-44, 46, 47 and 50-58 give that item type (types 1-47 are the
  weapons in word order, Battle Axe to Sling; 50-58 Leather to Plate), 45 (Heavy Crossbow), 48, 49 and 59 a Shield;
  60-90 a sword by a d10 (1-4 Long, 5-7 Broad, 8 Bastard, 9 Short, 10 Two-Handed); 91-94 10 Arrows; 95-97 a Ring of
  Prot.; 98-100 Bracers (AC 6 at +1, AC 4 at +2). Each has a plus of a d20: 1-14 +1, 15-20 +2 (**never +3: Pool's 20
  is +3**); a Javelin is a Javelin of Lightning 1 time in 5.
- **61-85, a MU Scroll, 86-92 a Clrc Scroll,** with a d3 spells, each of level d5 (**Pool: d3**), one of that level's
  spells evenly.
- **93-98:** a d15: 1-9 a Potion of Healing (a d8 of 1-5) or Potion Extra Healing (6-8); 10 a Potion of Giant
  Strength; 11-15 a Wand of Magic Missiles. (91-92 stop at the cleric's scroll first: the table's ranges overlap.)
- **99-100:** a Shield (**Pool: type 69, a wand by a template**).
The fixed items (the potions, the wand, the Javelin of Lightning, and the Gauntlets of Ogre Power no roll reaches) are
**seven 8-word templates in Curse's START.EXE at file offset 0xAE69** (three name words, weight, value, three
property bytes), read there: Potion Extra Healing 800, Potion of Giant Strength 1100, Potion of Healing 400, Potion
of Speed 450 (no roll reaches it), Wand of Magic Missiles 11000, Gauntlets of Ogre Power 15000, Javelin of Lightning
3000. Pool's table (ours' `scripts/game/treasure_maker.gd`) differs at 93-98 too (a d16 over seven types) and sets no type at 48-49 (the last item's kept).
**Where:** ECL1.80 0x8520 (1), ECL1.81 0x9A93 (2), ECL2.4 0x837B (2), ECL2.4 0x9005 (2), ECL3.16 0x8FEC (1), ECL3.16 0x9ABF (1), ECL3.16 0x9914 (1), ECL3.17 0x9318 (1), ECL3.18 0x9AD2 (1), ECL4.34 0x8C27 (4), ECL4.34 0x888A (2), ECL4.37 0x8AD2 (1), ECL4.37 0x8F4B (3), ECL4.37 0x87BA (4), ECL4.37 0x88EC (2), ECL4.37 0x91A3 (5), ECL4.37 0x91E6 (11), ECL5.51 0x993E (1), ECL5.51 0x9629 (4), ECL5.53 0x8C57 (2), ECL5.53 0x8EB1 (3), ECL5.53 0x94B3 (2), ECL5.53 0x904B (3), ECL6.64 0x981B (1), ECL6.66 0x8CEC (2), ECL6.66 0x9343 (1), ECL6.69 0x88CE (2), ECL6.69 0x8735 (2). **255 (coins only):** ECL2.3 0x9129, ECL4.32 0x8C59, ECL4.37 0x8E15, ECL4.37 0x9017, ECL4.37 0x9291, ECL5.50 0x9602, ECL5.53 0x92D9, ECL6.64 0x8D15, ECL6.64 0x9AB3, ECL6.67 0x8D6F, ECL6.67 0x90D2. Lab `~/gbr/lab/data/c164/curse/rt/` (`uses.txt`, `words.tsv`).

## Secret of the Silver Blades (39 lists; list 16 is the first shop's stock, left out)

- ECL1.16 0x824B (after "'WE SCRAPED TOGETHER SOME EQUIPMENT AND MONEY FOR YOU. ALAS,"): Plate Mail +1; Shield +2; Long Sword +1; Mace +1; Halberd +2; Bracers AC 6; Wand of Ice Storm; Gauntlets of Ogre Power; Scale Mail +2; Leather Armor +1; Arrow +1; Mage Scroll 3 Spells
- ECL1.16 0x8822 (after "A FIGHTER ANSWERS THE DOOR, 'MARCUS IS INVOLVED AND CANNOT B"): Wand of Magic Missiles; Arrow +1; Mage Scroll 3 Spells; Cler Scroll 3 Spells; Dart of Hornet's Nest
- ECL1.16 0x89BA (after "'WE HAVE FOUND MARCUS' STASH OF ITEMS AND ARE SELLING THEM O"): Wand of Magic Missiles; Arrow +1; Mage Scroll 3 Spells; Cler Scroll 3 Spells; Dart of Hornet's Nest
- ECL1.32 0x905E (after "A DRAGON AND GIANTS GUARD A SMALL TREASURE."): Flail +2; Ring Of Prot +2; Wand of Fireballs; Shield +2
- ECL1.32 0x9145 (after "HE'S WAITING FOR YOU!"): Cloak of Displacement; Ring of Invisibility; Plate Mail +2; Long Sword +2
- ECL1.32 0x9266 (after "SEARCHING THE CATAFALQUE CAUSES THE BODY TO DISINTEGRATE."): Scroll Of Prot Dragon Breath; Leather Armor +5; Dagger +2
- ECL1.33 0x8842 (after "THE MAGES "): Mace +2; Banded Mail +2; Shield +2; Wand of Ice Storm
- ECL1.33 0x88B2 (after "THE PRIESTS "): Long Sword +2; Shield +2; Plate Mail +2; Necklace of Missiles
- ECL1.33 0x894F (after "COMMON THREAT."): Mace +2; Banded Armor +2; Shield +2; Wand of Ice Storm; Long Sword +2; Shield +2; Plate Mail +2; Necklace of Missiles
- ECL1.33 0x89E4 (after " MAGES! "): Mace +2; Banded Armor +2; Shield +2; Wand of Ice Storm; Long Sword +2; Shield +2; Plate Mail +2; Necklace of Missiles
- ECL1.33 0x8A2D (after " PRIESTS!"): Mace +2; Banded Armor +2; Shield +2; Wand of Ice Storm; Long Sword +2; Shield +2; Plate Mail +2; Necklace of Missiles
- ECL1.33 0x8C93 (after "THE TREMENDOUS WYRM ATTACKS!"): Bracers AC 4; Potion of Speed; Composite Long Bow +2
- ECL1.34 0x8BCC (after "THIS IS THE ARMORY. BLACK CIRCLE GUARDS ATTACK!"): Quarter Staff +2; Dagger +2; Dart of Hornet's Nest
- ECL1.34 0x943D (after "THIS IS THE LIBRARY. YOU FIND SOME SCROLLS."): Mage Scroll 3 Spells; Mage Scroll 3 Spells; Cler Scroll 3 Spells
- ECL1.34 0x996E (after "YOU'VE ENTERED THE INNER SANCTUM OF THE BLACK CIRCLE!  MAGES"): Girdle of Giant Strength; Bracers AC 3; Wand of Lightning
- ECL2.49 0x84DC (after "YOU FIND SOME VALUABLES!"): Ring of Fire Resistance; Plate Mail +3; Long Sword +3; Shield +3; Composite Long Bow +2; Arrow +2
- ECL2.49 0x8677 (after ""): Periapt of Health; Mage Scroll 3 Spells; Wand of Fireballs; Potion of Speed; Potion of Giant Strength; Elixer of Youth
- ECL2.49 0x8B25 (after "YOU FIND THEIR CACHE OF GEMS."): Boots of Speed; Dart of Hornet's Nest; Potion of Invisibility; Trident +3; Mace +4; Ring Of Prot +2
- ECL2.49 0x8CBC (after "A LARGE POUCH LIES ON THE GROUND. IT CONTAINS GEMS AND ITEMS"): Ring Of Prot +3
- ECL2.50 0x84DF (after "YOU FIND SOME ITEMS IN A SECRET COMPARTMENT."): Stone of Good Luck; Cler Scroll 3 Spells; Mage Scroll 3 Spells; Mage Scroll 3 Spells
- ECL2.50 0x8671 (after "YOU ATTACK!"): Eyes of Charming; Necklace of Missiles
- ECL2.50 0x8C21 (after "YOU FIND SOME EQUIPMENT AND MONEY!"): Ring of Wizardry; Wand of Lightning; Wand of Ice Storm; Wand of Paralyzation; Potion Extra Healing; Potion Extra Healing; Bracers AC 3; Quarter Staff +3
- ECL2.50 0x8DDC (after "ON CLOSER EXAMINATION, YOU SEE AN OPEN CHEST FILLED WITH EQU"): Long Sword vs Giants; Banded Mail +5; Cloak of Displacement
- ECL2.52 0x97AB (after "YOU HAVE FOUND A CACHE OF WEAPONS AND ARMOR."): Bracers AC 4; Shield +3; Dart of Hornet's Nest; Potion Extra Healing; Potion Extra Healing; Potion of Invisibility; Battle Axe +2; Dagger +3; Morning Star +2; Hand Axe +2; Chain Mail +3; Shield +3
- ECL2.64 0x8809 (after "THEY ATTACK!"): Bracers AC 3; Fine Long Bow
- ECL2.64 0x8C6F (after " YELLS, 'THE TORTURE CHAMBER IS AN ILLUSION! WE ARE ALMOST S"): Arrow +4; Plate Mail +3; Shield +3; Composite Long Bow +2
- ECL2.65 0x91A2 (after "THE PYRO-HYDRAS REMAIN."): Bracers AC 2; Wand of Paralyzation; Necklace of Missiles
- ECL2.65 0x992F (after "THE PYRO-HYDRAS ATTACK!"): Flail +4; Shield +4; Plate Mail +3; Long Sword +3
- ECL2.66 0x8E5D (after "THE MAGICAL AURA DISAPPEARS!"): Scimitar +4; Quarter Staff +4; Dart +3; Wand of Fireballs; Staff Sling +3
- ECL2.68 0x8727 (after "SCATTERED ACROSS THIS ROOM ARE JUGS, FLASKS AND ASSORTED ALC"): Potion of Giant Strength; Potion Extra Healing; Potion of Speed; Potion Extra Healing
- ECL2.68 0x87CB (after "SEARCHING REVEALS SOME INTERESTING SCROLLS."): Mage Scroll 3 Spells; Mage Scroll 3 Spells
- ECL2.68 0x8F52 (after "A SKELETON WEARING CHAINMAIL IS CHAINED TO THE WALL. THE ARM"): Chain Mail +3
- ECL3.81 0x95A7 (after "THE KING THANKS YOU AND GIVES YOU HIS TREASURE ..."): Long Sword +4; Shield +4; Plate Mail +4; Dagger +3; Potion Extra Healing; Potion Extra Healing; Potion Extra Healing
- ECL3.81 0x96F1 (after "THE KING'S TREASURE IS AT YOUR FEET."): Long Sword +4; Shield +4; Plate Mail +4; Dagger +3; Potion Extra Healing; Potion Extra Healing; Potion Extra Healing
- ECL3.82 0x973A (after "'MAY TYR GO WITH YOU.' "): Silver Long Sword +5; Silver Shield +5
- ECL3.97 0x821C (after "A CACHE OF GEMS AND ITEMS IS HIDDEN BEHIND A LOOSE STONE."): Elixer of Youth; Potion of Speed; Long Bow +2
- ECL3.97 0x8773 (after "YOU DISCOVER A TRAPDOOR. BENEATH IS A VALUABLE CACHE."): Wand of Paralyzation; Shield +2; Trident +3; Potion of Invisibility
- ECL3.97 0x8A3C (after "IT IS OBVIOUS WHY THE ROOM WAS SO VICIOUSLY GUARDED. GEMS AN"): Hammer +4; Scimitar +5; Bracers AC 3; Potion of Giant Strength; Potion Extra Healing
- ECL3.97 0x8CCE (after "YOU FIND SEVERAL POTIONS THAT ARE STILL GOOD."): Potion of Giant Strength; Potion of Speed; Elixer of Youth; Potion Extra Healing

### Silver Blades: magic items monsters carry (MON<n>ITM.DAX; where met: the scripts' LOAD_MON with its number, in the monster file of the script's number (Silver Blades has only MON1))

- MON1 block 15 HILL GIANT: Boulder +1 · loaded at ECL1.32 0x9057 ("A DRAGON AND GIANTS GUARD A SMALL TREASU")
- MON1 block 28 DREADLORD: Ring of Invisibility; Cloak of Displacement; Ring Of Prot +3 · loaded at ECL3.99 0x83E1 ("'YOU STAND WITHIN GROUND CONSECRATED TO")
- MON1 block 50 SIEGLINDA: Long Sword +5 · loaded by no LOAD_MON with a fixed number (an NPC, or a table)
- MON1 block 51 CAPET: Long Sword +4 · loaded by no LOAD_MON with a fixed number (an NPC, or a table)
- MON1 block 65 BC NECROMANCER: Bracers AC 6 · loaded at ECL1.33 0x88AB ("THE PRIESTS"), ECL1.33 0x8941 ("COMMON THREAT."), ECL1.33 0x8A26 ("PRIESTS!"), ECL1.32 0x8E3D ("THE VILLAINS JUMP YOU!") and 16 more
- MON1 block 66 BC WIZARD: Bracers AC 4 · loaded at ECL3.80 0x8BD0 ("THE KIDNAPPERS ATTACK!"), ECL3.80 0x9355 ("THE BLACK CIRCLE ATTACKS!"), ECL3.80 0x976D ("THEY ATTACK!"), ECL3.82 0x9918 ("THE BLACK CIRCLE BREAK OFF THEIR ATTACK") and 9 more
- MON1 block 68 BC VETERAN: Shield +1 · loaded at ECL1.33 0x83D5 ("BLACK CIRCLE TROOPS ATTACK!"), ECL1.33 0x88A4 ("THE PRIESTS"), ECL1.33 0x893A ("COMMON THREAT."), ECL1.33 0x8A1F ("PRIESTS!") and 13 more
- MON1 block 69 BC LORD: Plate Mail +1; Shield +1; Long Sword +2 · loaded at ECL3.80 0x8BC9 ("THE KIDNAPPERS ATTACK!"), ECL3.80 0x9347 ("THE BLACK CIRCLE ATTACKS!"), ECL3.80 0x975F ("THEY ATTACK!"), ECL3.82 0x8EED ("CASTLE GUARDS ATTACK!") and 5 more
- MON1 block 71 BANITE PRIEST: Plate Mail +1; Mace +2 · loaded at ECL3.99 0x83DA ("'YOU STAND WITHIN GROUND CONSECRATED TO"), ECL1.33 0x883B ("THE MAGES"), ECL1.33 0x8948 ("COMMON THREAT."), ECL1.33 0x89DD ("MAGES!") and 5 more
- MON1 block 72 FIRE KNIFE: Leather Armor +2 · loaded at ECL1.16 0x848A ("RED ROBED ASSASSINS DROP UPON YOU."), ECL1.16 0x96C2 ("SOME ASSASSINS ARE HERE, SHARPENING THEI")
- MON1 block 73 DREAD GUARD: Plate Mail +3; Long Sword +3; Shield +2 · loaded at ECL3.82 0x8EFB ("CASTLE GUARDS ATTACK!"), ECL3.82 0x990A ("THE BLACK CIRCLE BREAK OFF THEIR ATTACK"), ECL3.98 0x9270 ("BEFORE YOU STANDS A WARRIOR DRESSED IN G"), ECL3.98 0x97B8 ("SARGATHA APPEARS BEFORE YOU. 'I AM AFRAI") and 3 more
- MON1 block 75 SWASHBUCKLER: Leather Armor +1 · loaded at ECL1.33 0x8459 ("BANITES ATTACK!"), ECL1.33 0x8834 ("THE MAGES"), ECL1.33 0x8933 ("COMMON THREAT."), ECL1.33 0x89D6 ("MAGES!") and 2 more
- MON1 block 77 VALA: Chain Mail +3; Silver Long Sword +3; Silver Shield +3 · loaded by no LOAD_MON with a fixed number (an NPC, or a table)
- MON1 block 79 GOLDEN WARRIOR: Girdle of Giant Strength; Plate Mail +5; Shield +5; Long Sword +5 · loaded at ECL3.98 0x9269 ("BEFORE YOU STANDS A WARRIOR DRESSED IN G")
- MON1 block 96 LEGIONAIRE: Shield +3; Plate Mail +3; Long Sword +3 · loaded at ECL3.80 0x934E ("THE BLACK CIRCLE ATTACKS!"), ECL3.80 0x9766 ("THEY ATTACK!"), ECL3.82 0x8EF4 ("CASTLE GUARDS ATTACK!"), ECL3.82 0x9911 ("THE BLACK CIRCLE BREAK OFF THEIR ATTACK") and 1 more
- MON1 block 97 LEGION WIZARD: Bracers AC 4 · loaded at ECL3.80 0x8EAD ("FROST GIANTS COMPLAIN TO SOME MAGES ABOU"), ECL3.80 0x935C ("THE BLACK CIRCLE ATTACKS!"), ECL3.80 0x9774 ("THEY ATTACK!"), ECL3.82 0x8F02 ("CASTLE GUARDS ATTACK!") and 2 more

### Silver Blades: random treasure (a TREASURE item operand of 128 + n; main chat 165)

**The rule** (Talonius' Silver Blades v1.3 EclTreasure and GenerateRandomItem, read only, our words; *code*; **built
by main chat 302 for P252** (scripts/game/treasure_maker.gd, rules silverblades; the tables read from START.EXE) and
**seen** at the weeping image's trap, ECL2.65 0x861D: the original's list held two items, BROAD SWORD and HAMMER,
ours two of the same rule; docs/silver-blades-changes.md section 52): 128 + n makes **n random items**, one roll table; **255 gives none**; under 128 a fixed list from ITEM<disk>.
Each item: a d100:
- **1-31, a weapon:** a second d100: 1-20 a d10 (1-2 Hammer, 3-6 Mace, 7-8 Flail, 9 Quarter Staff, 10 Staff Sling);
  21-44 a d3 (20 Darts, Quarrels, 20 Arrows); 45-60 a d20 (1-3 Javelin, 4-6 Long Bow, 7-9 Composite Long Bow, 10-12
  Short Bow, 13-14 Composite Short Bow, 15-17 Sling, 18-20 Quarter Staff); 61-100 a d4: 1-3 a sword by a d20 (1-8
  Long, 9-13 Broad, 14 Scimitar, 15 Bastard, 16-18 Short, 19-20 Two-Handed), 4 a d8 (1 Battle Axe, 2-3 Dagger, 4-5
  Morning Star, 6 Military Pick, 7 Spear, 8 Halberd).
- **32-62 a Mage Scroll, 63-70 a Cler Scroll:** a d3 spells, a mage's of level d7, a cleric's of level d6 (**Curse:
  d5, Pool: d3**), one of the level's spells evenly; worth 150 x the level a spell.
- **71-80 a Shield; 81-85 a Ring of Prot. +1** (+1 to saves); **86-95 armour** by a d20 (1-3 Leather, 4-11 Banded,
  12-16 Plate, 17 Ring, 18 Scale, 19-20 Chain).
- **96-100** a d6: 1-2 Bracers AC 6 (6000); 3-4 a potion by a d8 (1-2 Extra Healing 400, 3-4 Healing 200, 5-6 Speed
  225, 7-8 Invisibility 500); 5 a Wand of Magic Missiles (5500); 6 a Potion of Giant Strength (550).
- Weapons, armour and shields have a plus of a d10: **1-6 +1, 7-9 +2, 10 +3** (Curse's d20 never +3); a Javelin is a
  Javelin of Lightning (1500) 1 time in 5. The seven fixed items are 8-word templates in a 56-word table (three name
  words, weight, value, three spell bytes).
**Where** (lab `data/c165/sb/rt/uses.py <game dir>`, `uses.txt`): 129: ECL2.49 0x9347, ECL2.50 0x9516, ECL2.51
0x95A5; 130: ECL1.32 0x948D, ECL2.49 0x95B0, ECL2.64 0x857A, ECL2.65 0x861D, ECL2.65 0x8D6C, ECL3.96 0x97E0, ECL3.97
0x8AFB; 131: ECL2.65 0x9014; 132: ECL1.34 0x8B47, ECL2.49 0x8844, 0x888C, 0x88D4, ECL2.64 0x8E78, ECL2.65 0x981A,
ECL2.66 0x86F3, ECL3.80 0x8D90, 0x977B, ECL3.96 0x911C; 133: ECL2.68 0x8911, 0x8C7D, ECL3.80 0x9363, ECL3.82 0x8A1F;
134: ECL1.16 0x961F, ECL2.64 0x8DAE, ECL2.66 0x8539, 0x9543, 0x9A0E, ECL2.68 0x869F, ECL3.81 0x8B48; 137: ECL3.98
0x8DAB; from a cell: ECL1.32 0x8C1F ([7F7D]). **255 (coins only):** ECL1.16 0x8EC6, ECL1.33 0x8A8E, ECL1.34 0x9C23,
ECL2.49 0x943B, ECL2.50 0x960D, 0x97C7, ECL2.51 0x903E, 0x9699, ECL2.52 0x8E78, 0x920D, ECL2.64 0x903B, 0x9638,
ECL2.65 0x9440, ECL3.80 0x994D, ECL3.82 0x84DD.

## Pools of Darkness (135 lists; 1:1's arena list left out)

- ECL1.16 0x945F (after "'GOOD. I KNOW IT IS CUSTOMARY TO PAY AN ADVANCE FO"): Cleric Scroll 3 Spells; Cleric Scroll 3 Spells; Cleric Scroll 3 Spells
- ECL1.17 0x954B (after "THEY ATTACK!"): item in cell [00C0]; item in cell [00C1]; random scroll
- ECL1.17 0x9564 (after "THEY ATTACK!"): Composite Short Bow +4; Sling +4; Scale Mail +4; random scroll; random scroll
- ECL1.18 0x82B7 (after "'HERE IS SOME MAGIC THAT I HAVE SAVED FOR SUCH AN"): Sling +4; Dart +4; Dart +4; Ring; Ring Of Prot from evil
- ECL1.18 0x8DFB (after "'PLEASE ACCEPT THIS. I THINK YOU WILL NEED IT MORE"): vorpal Long Sword
- ECL1.19 0x933C (after "'I'LL SELL THIS TO YOU FOR 10 GEMS. IT'S A MACE +4"): Mace +4
- ECL1.20 0x8BF2 (after "OGRES AND A HILL GIANT SEARCH THE BLACKSMITH'S SHO"): Helm; Banded Mail; Bastard Sword; Short Sword +2; Bolt +4; Leather Armor +4
- ECL1.20 0x8EAA (after "A WOMAN AND TWO CHILDREN COWER IN THE BACK OF THE"): Leather Armor +4; Arrow +1; Arrow +1
- ECL1.20 0x93A2 (after "VAMPIRES LEAP TO PROTECT THEIR COFFINS."): Blessed Bolt; Blessed Bolt
- ECL1.20 0x9927 (after "THERE IS A LOOSE PILE OF LOOT IN THIS ROOM."): Arrow +2; Arrow +2; Light Crossbow +3; Javelin +4; Javelin +4; Bolt +3
- ECL1.20 0x9A72 (after "CLOUD AND FIRE GIANTS GUARD A PILE OF TREASURE."): Arrow +4; Chain Mail +4; Leather Armor +4
- ECL1.20 0x9D1F (after "YOU ENTER A RANSACKED TRAVELER'S SUPPLY STORE. UND"): Trident +3; Dagger +3; Light Crossbow +1; Potion of Speed; Potion of Speed
- ECL1.21 0x9614 (after "YOU RECOGNIZE THE DAGGER AS THE ONE WORN BY KARDAL"): Dagger +4
- ECL1.21 0x999E (after "'SO! YOU WOULD PLUNDER WHAT IS OURS? WE WILL EAT W"): Long Sword vs Giants; Arrow +2; Bolt +4; Bolt +4; Shield +3; Dagger +3
- ECL1.21 0x9C49 (after "YOU HAVE FOUND THE SHAMANS VAULT."): Robe; Flail; Cleric Scroll 3 Spells; Ring of Fire Resistance; Scimitar +3
- ECL1.22 0x81F9 (after "'KIMARR REQUIRES US TO KILL YOU. WE MUST OBEY ORDE"): random scroll; Cloak Of Prot +1; Hammer +1
- ECL1.22 0x8AA1 (after "THE DROW ARE NOT PLEASED."): Arrow +1; Light Crossbow +1; random scroll
- ECL1.22 0x8B58 (after "TWO PHLAN GUARDS ARE CHAINED HERE. THEIR OGRE GUAR"): Hand Axe; Broad Sword; Dagger +1; Dart +2
- ECL1.22 0x8D66 (after "IT SLIDES TO THE FLOOR."): Quarter Staff +3; Mage Scroll 3 Spells
- ECL1.22 0x9206 (after "THEY DRAW WEAPONS."): Battle Axe +3; random scroll
- ECL1.22 0x95F9 (after "KIMARR TRANSFORMS INTO A BLUE DRAGON."): Arrow +1; Long Sword +3; Ring of Electrical Immunity; random scroll
- ECL1.22 0x9D76 (after "'TAYDOME'S SPELL DOES NOT WORK OUTSIDE THE KEEP.'"): Bolt +1; item in cell [00B3]
- ECL1.23 0x99BC (after "OPENING BOOKS AT RANDOM, YOU FIND A SCROLL."): Mage Scroll 3 Spells
- ECL1.23 0x9A75 (after "YOU FIND A WAND THAT HAS FALLEN BEHIND SOME BOOKS."): Wand of Magic Missiles
- ECL1.32 0x8858 (after "SHE VANISHES THROUGH THE SOUTH DOOR."): Ring of Vulnerability
- ECL1.32 0x96D9 (after "SHE MOTIONS TO THE GUARDS AND THEY FALL UPON YOU."): Two-Handed Sword +2; Trident +3; Javelin +4; Fine Long Bow; Cloak Of Prot +3; Ring of cold resistance
- ECL1.33 0x8CDE (after "IN THE CORNERS AND SCATTERED ACROSS THE FLOOR ARE"): Leather Armor +4; Bolt +3; Scroll Of Prot Dragon Breath; Battle Axe +4
- ECL1.33 0x8DE8 (after "THE DRAGONS FEEL YOUR BODY WARMTH AND WARN MODTHRY"): Wand of Ice Storm; Mage Scroll 3 Spells; Ring; Battle Axe; Long Sword +4; Short Sword +2
- ECL1.33 0x9016 (after "THEY ATTACK!"): Bastard Sword; Scimitar +4; Short Bow; Arrow; Plate Mail; Bolt +2; Hammer +2; Quarter Staff
- ECL1.33 0x9128 (after "BLACK DRAGONS ARE PAYING HOMAGE TO THE DRAGON WHIC"): Wand of Paralyzation; Mace +3; Long Bow; Dart of Hornet's Nest; Robe
- ECL1.33 0x92AE (after "MODTHRYTH HEADS TOWARD THE NORTHEAST WALL AS THE D"): Spear; Elfin Chain; Flail +4; Ring; Ring; Long Sword +1; Ring Mail +4; Shield
- ECL1.33 0x9B19 (after "RATS SCURRY BETWEEN YOUR LEGS AS YOU PICK THROUGH"): Short Sword +4
- ECL1.33 0x9D56 (after "YOU FIND A CACHE UNDER A PILE OF DEBRIS."): item in cell [00C0]
- ECL1.34 0x82BC (after "YOU STUMBLE UPON A GROUP OF ROGUES."): Javelin +4; Javelin +4
- ECL1.34 0x83AA (after "DUMPED IN THE CORNER IS THE ROTTING CORPSE OF A KI"): Composite Long Bow; Club; Cloak; Long Sword; Ring Mail; Plate Mail +2; Plate Mail +2; Short Sword +2; Arrow +4; Sling +4; Short Sword +3; Banded Mail +4; Bolt +4; Elfin Chain +4; Light Crossbow +4
- ECL1.34 0x970C (after "YOU SEARCH THE HOLE AND FIND A MODEST HORDE."): Arrow +4; Necklace of Missiles; Ring of Fire Resistance; Flail +4; Mace +4; Long Sword +4; Silver Shield +3; Bracers AC 2
- ECL1.34 0x99DA (after "'IT MAY HELP ME MORE IF YOU HAD THESE.'"): Trident +4; Helm +4
- ECL1.35 0x9145 (after "BOWS TWANG! TRANED FALLS!"): Composite Short Bow +4; Arrow +3; Drow Long Sword +1; Drow Chain +3; Bracers AC 4
- ECL1.35 0x995B (after "THE ABBESS PURSUES YOU!"): Drow Long Sword +3; Drow Chain +3; Composite Long Bow +4
- ECL1.36 0x8A05 (after "THE CHANCELLOR COVERS ARCAM'S RETREAT!"): Cloak of Displacement; Long Sword +4; Quarter Staff +4
- ECL1.36 0x9245 (after "'DO NOT REST UNTIL ARCAM IS DEAD!' WITH A LAST SHU"): Ring Mail +4; Silver Shield +3
- ECL1.36 0x956A (after "ARCAM'S TREASURE TROVE!"): Cloak Of Prot +3; Scimitar +4; Eyes of Charming; Potion of Healing
- ECL1.37 0x86AA (after "'I'M GLAD TO HEAR IT. HERE, TAKE THIS SHIELD. CALL"): Silver Shield +4
- ECL1.37 0x9245 (after "COFFINS IN THIS ROOM HAVE BEEN BROKEN INTO AND A R"): Helm +2; Bolt +3; Hammer +1; Battle Axe +4
- ECL1.37 0x97F8 (after "YOU FIND A SACK OF LOOT TUCKED BEHIND A CHEST."): Ring; Dart +4; Ring of Blinking; Plate Mail +4
- ECL1.39 0x9076 (after "AN OPEN CHEST."): Potion Extra Healing; Potion Extra Healing; Potion Extra Healing; Fine Long Bow +2; vorpal Long Sword; Plate Mail +4
- ECL1.39 0x9463 (after "THE TRAP IS DISARMED AND THE CHEST OPENS."): Elfin Chain +4; Ring of Blinking; Potion of Invisibility; Potion Extra Healing; Potion Extra Healing; Potion Extra Healing
- ECL1.39 0x96AA (after "YOU FIND TREASURE."): Boots of Speed; Boots of Speed; Boots of Speed; Girdle of Giant Strength; Girdle of Giant Strength; vorpal Long Sword; vorpal Long Sword; Bracers AC 2; Fine Long Bow +2; Silver Shield +4
- ECL1.40 0x87A4 (after "A CHEST LIES OPEN BEFORE YOU."): Potion Extra Healing; Potion Extra Healing; Potion Extra Healing; Ring Of Prot +5; Flail +4; Mace +4
- ECL1.41 0x8405 (after "SOME ELVES BRING TREASURE."): Drow Long Sword +1; Drow Chain +1; Light Crossbow Cursed -3
- ECL1.48 0x8BBE (after "'KILL THEM! BUT QUIETLY.'"): Dart +4; Bolt +4; Ring of cold resistance
- ECL1.48 0x8F8D (after "IN THE CENTER OF IT, A NECKLACE GLEAMS!"): Necklace of Missiles
- ECL1.48 0x92EA (after "EVIL CLERICS ESCORT SOME DROW!"): Elfin Chain +2; Dagger +4; Trident +4; Cleric Scroll 3 Spells; Light Crossbow +4; Dart +4
- ECL1.49 0x8E1A (after "YOU UNMASK ZHENTIL ILLUSIONISTS!"): Dart +4; Cloak Of Prot +2
- ECL1.50 0x8D78 (after "YOU FIND MORE VALUABLES ON THE VAMPIRE'S BODY."): Arrow +3; Wand of Fireballs; Potion of Invisibility
- ECL1.50 0x9038 (after "WHAT WAS ONCE A STATELY LIBRARY IS NOW IN UTTER CH"): Cleric Scroll 3 Spells; Cleric Scroll 3 Spells
- ECL1.51 0x860A (after "THEY ATTACK!"): item in cell [00C0]; item in cell [00C1]; random scroll
- ECL1.51 0x8623 (after "THEY ATTACK!"): Javelin +4; Two-Handed Sword +4; Elixir of Youth; random scroll; random scroll
- ECL1.52 0x8923 (after "MAGES ARE ARGUING OVER HOW TO BEST TAKE ADVANTAGE"): Dart +4
- ECL1.52 0x8B70 (after "DO YOU LEAVE?"): Dart +4
- ECL1.52 0x8F45 (after "'MY FRIENDS! MY FRIENDS! I AM FOREVER IN YOUR DEB"): Elixir of Youth; Elixir of Youth; Potion of Healing; Potion of Healing
- ECL1.52 0x9287 (after "'OH, THANK YOU! BUT BEFORE YOU GO, TAKE THESE. MY"): Scimitar +4; Scale Mail +4
- ECL1.52 0x9327 (after "'DEFILERS!'"): Arrow +4; Cleric Scroll 3 Spells; Staff Sling +4; Hammer +4
- ECL1.52 0x9537 (after "MANY OF THE CAPTIVES' BELONGINGS ARE THROWN IN THI"): Boots of Speed; Arrow; Long Sword; Shield +2; Club; Ring Mail +2; Belt; Short Sword; Helm +2; Long Sword +3; Cloak; Leather Armor; Long Bow; Boots; Ring Mail
- ECL1.52 0x9DAA (after "MAGES LEAP UP FROM THE DEVICE THEY ARE WORKING ON."): Trident +4; Ring Mail +4; Leather Armor +4; Plate Mail +2; Shield +3; Long Sword +3
- ECL1.53 0x8653 (after "YOU PRY THEM LOOSE AT GREAT COST, THEN RETURN THE"): Scale Mail +4
- ECL1.53 0x8770 (after "DO YOU USE YOUR TOOLS TO FASHION A WEAPON FROM THE"): item in cell [00BF]
- ECL1.53 0x8BD8 (after "YOU ALSO FIND A WEAPON."): Dagger +4
- ECL1.54 0x8528 (after "SILENCE DROPS LIKE A CURTAIN AROUND YOU. A STRONG"): Robe; Boots; Hammer +1; Cloak Of Prot +1
- ECL1.54 0x8BC0 (after "IT THEN FADES AWAY."): Potion of Speed; Ring Of Prot +4; Drow Long Sword +1
- ECL1.54 0x979F (after "'THERE IS MORE THAN ENOUGH HERE TO EQUIP MY BAND"): Hammer +4; Two-Handed Sword +3; Wand of Lightning; Quarter Staff +4; Helm +3; Elfin Chain +3
- ECL1.55 0x91D2 (after "'HERE, PUT THIS TO GOOD USE.'"): Staff Sling +4
- ECL1.64 0x813B (after "ONE PULLS SASHA THROUGH THE DOOR WHILE THE OTHERS"): Arrow +3; Cloak of Displacement; Dart +4; Quarter Staff +4; Composite Short Bow +4; Arrow +4; Arrow +3; Arrow +3
- ECL1.64 0x8B96 (after "YOU FIND THE TOWN TREASURY."): Short Sword +4; Elfin Chain +3; Javelin of Lightning; Bracers AC 2; Ring Of Prot +4; Shield +4; Javelin +4; Bolt +4; Bolt +4; Banded Mail +4; Plate Mail +4; Arrow +3; Arrow +2
- ECL1.64 0x8F05 (after "THEIR TWISTED GLEE TURNS TO MENACE AS THEY NOTICE"): Cloak Of Prot +4; Composite Long Bow +4; Arrow +2; Arrow +2; Plate Mail +3; Scimitar +3; Cloak Of Prot +4; Arrow +2
- ECL1.64 0x9517 (after "'HERE TAKE THIS, IT IS ALL I HAVE.'"): Ring Of Prot +2; Ring Of Prot +2
- ECL1.64 0x9A4B (after "GOLD TOTEMS AND OTHER RELICS ARE ARRANGED ON THE A"): Composite Long Bow +3; Arrow +4; Shield +3; Staff Sling +3; Arrow +3; Arrow +3
- ECL1.65 0x8A48 (after "RAKSHASA ARE REVEALED! THEY SCATTER TO ATTACK."): Hammer +4; Javelin +4; Two-Handed Sword +4; Arrow +4
- ECL1.65 0x91D2 (after "YOU STEP AMONG REMAINS OF PRIOR VICTIMS."): Helm +4; Plate Mail +4; Ring Of Prot +4; Arrow +4; Staff Sling +2; Arrow +3; Arrow +3; Arrow +3
- ECL1.66 0x82F0 (after "'SPLENDID! HERE, TAKE THESE. THEY WILL HELP GREATL"): Light Crossbow +4; Bolt +4; Blessed Bolt; Blessed Bolt; Blessed Bolt; Blessed Bolt
- ECL1.66 0x87E9 (after "HER BEARING IS MORE CONFIDENT AS SHE DIRECTS THE K"): Elfin Chain +4; Arrow +4; Fine Long Bow +2; Light Crossbow +3; Bolt +4
- ECL1.66 0x8F1E (after "YOU STRIP THE ARMOR OFF THE SKELETON, SCATTERING I"): Girdle of Giant Strength; Blessed Bolt; Blessed Bolt; Bolt +4; Light Crossbow +2
- ECL1.66 0x90FC (after "YOU FIND A STASH OF ARCHERY SUPPLIES."): Composite Long Bow +3; Arrow +4; Bolt +4; Blessed Bolt; Blessed Bolt; Blessed Bolt; Blessed Bolt; Light Crossbow +3
- ECL1.67 0x871C (after "THE CLERICS LEFT A FEW THINGS BEHIND."): Quarter Staff +1; Staff Sling +1; Cleric Scroll 3 Spells; Mace +2; Boots of Speed
- ECL1.68 0x8CAA (after "SHE RELEASES THE SPIDER. DRAWING A SWORD, SHE JOI"): Ring Mail +4; Dart +4
- ECL1.68 0x8E15 (after "THE DROW FROM THE TEMPLE ARE HERE, ONLY NOW THE SP"): Dart +4; Ring Mail +4
- ECL1.69 0x8A07 (after "THE ATTENDANT SEES YOU AND RAISES THE ALARM."): Battle Axe +4; Drow Long Sword +1; Drow Long Sword +1; Drow Chain +1; Drow Chain +1
- ECL1.69 0x8AEC (after "YOU ARE SEEN! THE ATTENDANTS ATTACK!"): Potion of Healing; Potion of Healing
- ECL1.69 0x9110 (after "DROW GUARD SOME SLAVES."): Fine Long Bow; Light Crossbow +1; Bolt +1
- ECL1.69 0x91CC (after "DO YOU RESCUE THIS GROUP?"): random scroll; Helm +2; Arrow +3
- ECL1.69 0x931F (after "YOU RAISE YOUR WEAPONS AND BURST INTO THE ROOM."): Drow Long Sword +1; Drow Long Sword +3; Drow Chain +1; Drow Chain +3; Drow Long Sword +1; Drow Chain +1
- ECL1.70 0x8939 (after "GUARDS FORM A FIGHTING LINE. A FEW STREAK FOR A SI"): Flail +4
- ECL1.70 0x8FB3 (after "YOU FIND A FELLOW HERO - TOO LATE. YOU COMPOSE THE"): Javelin +2; Two-Handed Sword +4; Ring Of Prot from evil
- ECL1.70 0x9181 (after "YOU RIFLE THEM TO FIND LOOT!"): Dagger +1; Bracers AC 6; Robe; Dagger; Dart +1; Mirror; Mage Scroll 3 Spells; Wand of Ice Storm
- ECL1.70 0x9506 (after "IMPALED BY LIGHT, EVIL SHADES WAIL AND PERISH. WHA"): Helm +4; Ring Mail +4; Two-Handed Sword; Shield +4; Military Pick; Chain Mail +4
- ECL1.71 0x8396 (after "THEY ATTACK."): Cloak Of Prot +4; Ring Mail +4; Boots of Speed
- ECL1.71 0x8660 (after "SILK SPEAKS."): Drow Long Sword +3; Drow Chain +3; Drow Long Sword +3; Drow Long Sword +3; Cleric Scroll 3 Spells; Mage Scroll 3 Spells
- ECL1.73 0x976C (after "ASHES AND RUIN."): Sling +4; Scale Mail +4; Leather Armor +4; Potion of Healing
- ECL1.73 0x9915 (after "AHA! WEAPONS!"): Staff Sling +3; Arrow +2; Trident +2; Bolt +3; Bolt +3; Dart +3
- ECL1.73 0x992E (after "AHA! WEAPONS!"): Staff Sling; Dart +3; Javelin +3; Cloak Of Prot +2; Light Crossbow +1; Arrow +2
- ECL1.74 0x9987 (after "THEY MOVE TO STOP YOU!"): Light Crossbow +3; Bolt
- ECL1.74 0x99F3 (after "HERE ARE GOTHMENES' FAVORITES - STUDIES IN TERROR!"): Dagger +3; Javelin +3; Arrow +2; Arrow +3; Arrow +3; Arrow +1; Helm +3; Composite Long Bow +2
- ECL1.74 0x9BD7 (after "LOOT!"): Arrow +3; Arrow +3; Sling +3; Dagger +3; Dagger +3; Javelin +3
- ECL1.77 0x847C (after "'DEFEAT THEM! KEEP THEM AWAY!'"): Dart +4; Bolt +3; Light Crossbow +3; Staff Sling +3
- ECL1.77 0x8598 (after "'I MUST PROTECT PETRA, OR ALL IS LOST!'"): Elixir of Youth; Ring of Wizardry
- ECL1.77 0x8857 (after "TREASURE!"): Dagger +1; Ring; Dart +2; Cloak; Mage Scroll 3 Spells
- ECL1.80 0x87CF (after "THEY ATTACK!"): item in cell [00C0]; item in cell [00C1]; random scroll
- ECL1.80 0x87E8 (after "THEY ATTACK!"): Short Sword +4; Chain Mail +4; random scroll; random scroll; random scroll
- ECL1.81 0x8114 (after "'THIS ISN'T WHAT I SIGNED UP FOR.'"): Elfin Chain +1; Short Sword +1; Dagger +2; Dagger +2; Dagger +2
- ECL1.81 0x8795 (after "THEY HEAR YOU! DROW GRAB WEAPONS."): Bolt +1; Drow Long Sword +1; Drow Chain +1; Fine Long Bow +2; Silver Shield +3
- ECL1.81 0x88CF (after "EASILY DISPATCHES THEM."): Arrow; Cloak Of Prot +2; Dagger +2
- ECL1.81 0x8AAD (after "YOU HEAR FOOTSTEPS. A TALL ELF ENTERS THE ROOM."): Composite Long Bow +4; Dagger +2; Dart +2; Dart +2
- ECL1.81 0x96D5 (after "YOU SEE AMULETS AND DAGGERS."): Dagger +3; Dagger +3; Dagger +3; Dagger +3; Dagger +3; Dagger +3
- ECL1.81 0x98D8 (after "GUARDS APPEAR."): Chain Mail +4; Elfin Chain +3; Elfin Chain +3; Ring Mail +3; Long Sword +3; Arrow +3; Arrow +3
- ECL1.81 0x99BB (after "YOU CANNOT SEE DARIS; ONLY HIS GUARDS."): Ring of Invisibility
- ECL1.82 0x8A17 (after "A ROOMFUL OF DROW TURN TOWARD YOU."): Helm +2; Banded Mail +2; Mirror; Dart +2; Dart +2
- ECL1.82 0x8C1B (after "THE PETS AND SPIDERS HESITATE, BUT THE GUARDS COMM"): Banded Mail +3; Flail +1; Cloak Of Prot +1; Potion of Speed
- ECL1.82 0x8E2B (after "DRIDERS AND SPIDERS ARE UPON YOU!"): Elfin Chain +4; Light Crossbow +3; Bolt +3; Bolt +3
- ECL1.82 0x9131 (after "YOU BEND OVER IT AND PEER INTO THE DEPTHS."): Potion of Speed; Mage Scroll 3 Spells; Mage Scroll 3 Spells
- ECL1.82 0x932A (after "DRIDERS. YOU SHOULD HAVE KNOWN THEY'D LIKE TO PLAY"): Scimitar +3; Two-Handed Sword +3; Hammer +3; Trident +3
- ECL1.82 0x9846 (after "HE'S STILL HERE. HE SEEMS TO ENJOY HIS JOB."): Flail +3; Quarter Staff +3; Mace +3
- ECL1.83 0x8BBA (after "A SCIMITAR!"): Scimitar +4
- ECL1.83 0x8F29 (after "YOU SPEAR IT."): Scale Mail +4
- ECL1.83 0x91A8 (after "A DRIDER GALLOPS UP AND PROMPTLY SPEAKS."): Banded Mail +4
- ECL1.83 0x929C (after "AND ENCOUNTER SPIDERS!"): Javelin +4
- ECL1.83 0x92A7 (after "AND ENCOUNTER SPIDERS!"): Cloak Of Prot +3
- ECL1.83 0x92B2 (after "AND ENCOUNTER SPIDERS!"): Arrow +3; Arrow +3
- ECL1.83 0x9322 (after "YOU FIND ELFIN CHAIN!"): Elfin Chain +4
- ECL1.83 0x9393 (after "SPIDERS BOIL OUT OF THE HOLE!"): Long Sword +4
- ECL1.83 0x9492 (after "YOU FIND WEAPONS!"): Arrow +3; Bolt +3; Scale Mail +4
- ECL1.83 0x957D (after "YOU FIND WEAPONS!"): Banded Mail +4
- ECL1.83 0x98D1 (after "YOU FIND A WEAPON!"): Trident +3
- ECL1.83 0x9977 (after "YOU SEE A SLENDER COCOON AMONG WEBS. OPEN IT?"): Javelin +4
- ECL1.83 0x99DF (after "SOMETHING GLIMMERS!"): Dagger +3
- ECL1.83 0x9A67 (after "SOMETHING GLIMMERS!"): Light Crossbow +3; Composite Long Bow +3; Arrow +3; Bolt +3

### Pools: magic items monsters carry (MON1ITM.DAX, 17-byte records by the same block of MON1CHA.DAX; main chat 165)

The item words from Pools' own GAME.EXE (EXEPACK, unpacked: 21-byte Pascal strings from word 1, Battle Axe); an item's
name is its words 3, 2, 1 (the third the plus word, 111 = +1). Where met: ECL1's LOAD_MONs with that number (the text
printed just before). Lab `data/c165/pools/mi/` (`mi.py <Pools dir> words_game.tsv`, `gear.txt`).

- MON1 block 12 GOTHMENES: vorpal Long Sword · loaded at ECL1.39 0x8CCA ("THE FIRST PAIR STEP FORWARD."), ECL1.75 0x92B2 ("'PREPARE FOR THE ENDLESS COLD, YOU INSE), ECL1.75 0x94AF ("'PREPARE FOR THE ENDLESS COLD, YOU INSE)
- MON1 block 13 KALISTES: Two-Handed Sword +4; Long Sword +4; Dagger +4; Bastard Sword +4; Spear +4 · loaded at ECL1.39 0x8D03 ("THE NEXT TWO STEP UP FOR THEIR CHANCE."), ECL1.82 0x9AAC (" 'HOW DARE YOU?'")
- MON1 block 35 DROW PRIEST: Bracers AC 4; Drow Long Sword +1 · loaded at ECL1.19 0x86F3 ("YOU ATTACK THE STARTLED GUARDS. ONE SHO), ECL1.19 0x8AC8 ("THEY ATTACK!"), ECL1.19 0x8DEB ("SOME DROW SPOT YOU AND CHARGE UP THE ST), ECL1.19 0x94EF (" 'THERE HE IS! AND THESE MUST BE HIS CO) and 26 more
- MON1 block 36 DROW SORCEROR: Bracers AC 4; Drow Long Sword +3; Ring Of Prot +1 · loaded at ECL1.1 0x8809 ("A HUGE DEATH DRAGON, FLANKED BY NIGHTMA), ECL1.19 0x8DF2 ("SOME DROW SPOT YOU AND CHARGE UP THE ST), ECL1.19 0x94F6 (" 'THERE HE IS! AND THESE MUST BE HIS CO), ECL1.19 0x9763 ("THE DROW ATTEMPT TO EJECT YOU.") and 17 more
- MON1 block 37 DROW CHAMPION: Drow Chain +3; Drow Long Sword +3 · loaded at ECL1.19 0x8DF9 ("SOME DROW SPOT YOU AND CHARGE UP THE ST), ECL1.22 0x8A8C ("THE DROW ARE NOT PLEASED."), ECL1.22 0x91F8 ("THEY DRAW WEAPONS."), ECL1.35 0x913E ("BOWS TWANG! TRANED FALLS!") and 16 more
- MON1 block 38 DROW PRIESTESS: Drow Chain +1; Drow Long Sword +1; Cloak · loaded at ECL1.22 0x8A93 ("THE DROW ARE NOT PLEASED."), ECL1.35 0x96B1 ("NOW DROW ASSAIL YOU!"), ECL1.35 0x9868 ("'BEGONE!' "), ECL1.41 0x83B6 ("DROW LEGIONS ATTACK!") and 15 more
- MON1 block 39 DROW SORCERESS: Arrow +1; Drow Long Sword +3; Short Bow +1; Drow Chain +3 · loaded at ECL1.22 0x91FF ("THEY DRAW WEAPONS."), ECL1.35 0x8851 ("YOUR MANEUVERS OUTFOX THE DROW!"), ECL1.35 0x9137 ("BOWS TWANG! TRANED FALLS!"), ECL1.35 0x97BC ("YOU UNCOVER A DROW AMBUSH!") and 19 more
- MON1 block 40 DROW WIZARD: Drow Chain +3; Drow Long Sword +3; Short Bow +2; Arrow +2; Cloak · loaded at ECL1.22 0x8A9A ("THE DROW ARE NOT PLEASED."), ECL1.35 0x95E7 ("'SEE, HERE THEY ARE NOW.'"), ECL1.35 0x96B8 ("NOW DROW ASSAIL YOU!"), ECL1.35 0x9954 ("THE ABBESS PURSUES YOU!") and 14 more
- MON1 block 41 DRIDER: Composite Long Bow +1; Arrow +1 · loaded at ECL1.4 0x8495 ("'NOT JUST YOUR OWN LIFE, BUT THE REALMS), ECL1.68 0x8518 ("THEY ATTACK!"), ECL1.68 0x8943 ("THEY READY WEAPONS AND ATTACK!"), ECL1.69 0x8A00 ("THE ATTENDANT SEES YOU AND RAISES THE A) and 13 more
- MON1 block 65 VAMPIRE THIEF: Short Sword +2 · loaded at ECL1.20 0x92CC ("FOREWARNED BY THE BODIES IN THE BARN, Y), ECL1.20 0x938D ("VAMPIRES LEAP TO PROTECT THEIR COFFINS.), ECL1.36 0x8F01 ("YOU FOIL AN UNDEAD AMBUSH!"), ECL1.36 0x943F ("ARCAM'S CHAMBER IS FULL OF ODD ORNAMENT) and 8 more
- MON1 block 78 MARCUS: Bracers AC 2; Cloak of Displacement; Ring Of Prot +3; Mace +4; Dart of Hornet's Nest; Dart of Hornet's Nest · loaded at ECL1.77 0x8591
- MON1 block 79 ZHENTIL WARRIOR: Chain Mail +2; Shield +2; Long Sword +2 · loaded at ECL1.16 0x8A07 ("INVADERS EMERGE FROM A SEWER DRAIN. DO ), ECL1.19 0x82D6 ("GUARDS RESPOND TO THE ALARM."), ECL1.19 0x8AC0 ("THEY ATTACK!"), ECL1.19 0x97D6 ("NOT BOTHERING TO ASK QUESTIONS, THEY AT) and 6 more
- MON1 block 80 ZHENTIL MAGE: Bracers AC 4; Quarter Staff +1; Dart +1; Ring Of Prot +1; Robe · loaded at ECL1.19 0x97DD ("NOT BOTHERING TO ASK QUESTIONS, THEY AT), ECL1.33 0x8DFD ("THE DRAGONS FEEL YOUR BODY WARMTH AND W), ECL1.33 0x9939 ("STOPPING SHORT AS HE SEES YOU, HE ORDER), ECL1.35 0x95E0 ("'SEE, HERE THEY ARE NOW.'") and 7 more
- MON1 block 81 BANITE CLERIC: Banded Mail +2; Staff Sling +2; Flail +2 · loaded at ECL1.26 0x8262 ("GUARDS RESPOND TO THE ALARM."), ECL1.26 0x975C ("THE SOLDIERS ATTEMPT TO EJECT YOU."), ECL1.36 0x93CC, ECL1.48 0x888E ("'THE MASTER IS CONJURING! HE MUST NOT B) and 22 more
- MON1 block 82 BLACK MAGE: Bracers AC 4; Quarter Staff +2; Dart +2; Cloak Of Prot +1; Robe · loaded at ECL1.16 0x85C2 ("PHLANERIANS COME TO YOUR AID."), ECL1.16 0x9B75 ("A FAMILY IS BEING HELD AT KNIFEPOINT. D), ECL1.33 0x8C7B (" ONE DRACOLICH RAISES ITSELF TO ITS FUL), ECL1.50 0x8F17 ("THE DOOR SHREDS AS IT HITS THE BLADE BA) and 14 more
- MON1 block 83 RED MAGE: Bracers AC 4; Quarter Staff +2; Dart +2; Robe · loaded at ECL1.16 0x8A00 ("INVADERS EMERGE FROM A SEWER DRAIN. DO ), ECL1.36 0x8B19, ECL1.36 0x8D0F ("FIRE ELEMENTALS!"), ECL1.48 0x879A ("GUARDS AT THE MAIN GATE RAISE THE ALARM) and 9 more
- MON1 block 84 MOANDER CULTIST: Banded Mail +2; Trident +3 · loaded at ECL1.52 0x824A ("'YOU WILL CHANGE YOUR MIND, JUST AS THE), ECL1.52 0x9339 (" 'DEFILERS!'"), ECL1.52 0x93A9 ("'YOU MUST JOIN WITH MOANDER. WE WILL TE), ECL1.52 0x9696 ("MOANDER CULTISTS ARE FORCING THE PRIEST) and 9 more
- MON1 block 85 MANSHOON: Bracers AC 2; Cloak Of Prot +4; Ring Of Prot +3; Dagger +4; Dart +4 · loaded by no LOAD_MON with a fixed number
- MON1 block 87 SWORDSMAN: Banded Mail +2; Shield +1; Long Sword +2 · loaded at ECL1.21 0x8E14 ("HE SCREAMS FOR HELP AND GUARDS RUSH TO ), ECL1.21 0x96CE ("MONSTERS HAVE CAPTURED KARDAL. HE LIES ), ECL1.26 0x825A ("GUARDS RESPOND TO THE ALARM."), ECL1.26 0x848D and 14 more
- MON1 block 88 EVIL KNIGHT: Plate Mail +2; Helm; Scimitar +3; Cloak; Shield +1 · loaded at ECL1.26 0x9763 ("THE SOLDIERS ATTEMPT TO EJECT YOU."), ECL1.48 0x89DF (""), ECL1.64 0x8D26 ("GUARDS JUMP UP FROM A TABLE. THEY DRAW ), ECL1.67 0x85C1 ("TOWER GUARDS!") and 4 more
- MON1 block 89 DARK WARRIOR: Ring Mail +4; Helm +1; Two-Handed Sword +2 · loaded at ECL1.36 0x877E, ECL1.36 0x897F, ECL1.36 0x8B12, ECL1.67 0x8E76 ("RED WIZARDS!")
- MON1 block 90 ROGUE: Elfin Chain +2; Short Sword +3; Sling +2 · loaded at ECL1.34 0x82C9 ("YOU STUMBLE UPON A GROUP OF ROGUES."), ECL1.36 0x8776, ECL1.36 0x8977, ECL1.48 0x8880 ("'THE MASTER IS CONJURING! HE MUST NOT B) and 4 more
- MON1 block 91 EVIL CHAMPION: Scale Mail +4; Helm +1; Long Sword +2; Composite Long Bow +1; Arrow +1 · loaded at ECL1.39 0x8E21 ("'ANYTHING ON THIS ISLAND BECOMES MINE W), ECL1.48 0x8793 ("GUARDS AT THE MAIN GATE RAISE THE ALARM), ECL1.48 0x89E6 (""), ECL1.64 0x8D2D ("GUARDS JUMP UP FROM A TABLE. THEY DRAW ) and 4 more
- MON1 block 92 DARK LORD: Plate Mail +3; Helm +1; Long Sword +3 · loaded at ECL1.36 0x878E, ECL1.36 0x898F, ECL1.64 0x8C15 ("MINIONS ARE BEING INSTRUCTED IN THEIR D), ECL1.64 0x93E4 ("CADORNA'S BLOODLESS EYES GLARE AT YOU W) and 4 more
- MON1 block 93 MASTER THIEF: Leather Armor +4; Long Sword +3; Sling +3 · loaded at ECL1.36 0x8786, ECL1.36 0x8987, ECL1.39 0x8E28 ("'ANYTHING ON THIS ISLAND BECOMES MINE W), ECL1.70 0x910B ("BEHIND YOU, MORE ENEMIES!")
- MON1 block 96 VASSAN WARRIOR: Chain Mail +2; Helm +1; Long Sword +2; Cloak · loaded at ECL1.37 0x8FCC ("THE VAASANS WHO MADE IT THROUGH ATTACK!), ECL1.37 0x9337 ("VAASANS AND DROW ARE LAYING PLANS FOR A), ECL1.37 0x9629 ("VAASAN WARRIORS STREAM THROUGH A BREAK )
- MON1 block 97 VASSAN MAGE: Bracers AC 4; Cloak Of Prot +1; Quarter Staff +1; Robe · loaded at ECL1.37 0x8FD3 ("THE VAASANS WHO MADE IT THROUGH ATTACK!), ECL1.37 0x9630 ("VAASAN WARRIORS STREAM THROUGH A BREAK )
- MON1 block 106 F K ASSASSIN: Leather Armor +3; Short Sword +3; Sling +3; Dagger +3; Robe · loaded at ECL1.21 0x8B66 (" DO YOU LEAVE?"), ECL1.21 0x8BFA ("THE FIRE KNIFE COMMANDER AND TWO FIRE G), ECL1.32 0x9098 ("BEFORE YOU CAN STOP HER, THE MAGE ESCAP), ECL1.32 0x938E ("'THE MAGE WARNED ME OF YOUR ARROGANCE. ) and 5 more
- MON1 block 112 NACACIA: Bracers AC 4; Long Sword +3; Composite Long Bow +2; Arrow +3; Ring Of Prot +2 · loaded by no LOAD_MON with a fixed number
- MON1 block 113 PRIAM: Plate Mail +3; Shield +3; Long Sword +3; Composite Long Bow +2; Arrow +3; Helm +2 · loaded by no LOAD_MON with a fixed number
- MON1 block 114 VALA: Elfin Chain +4; Silver Shield +3; Silver Long Sword +3; Ring of Blinking · loaded by no LOAD_MON with a fixed number
- MON1 block 115 SILK: Drow Chain +3; Drow Long Sword +3; Cloak of Displacement · loaded by no LOAD_MON with a fixed number
- MON1 block 116 SHAL: Plate Mail +4; Dagger +4 · loaded by no LOAD_MON with a fixed number
- MON1 block 117 RAIZEL: Leather Armor +4; Short Bow +2; Arrow +3; Arrow +2; Dagger +4; Short Sword +3 · loaded by no LOAD_MON with a fixed number
- MON1 block 118 STORM: Plate Mail +3; Helm +3; Battle Axe +3; Light Crossbow +2; Bolt +3 · loaded by no LOAD_MON with a fixed number
- MON1 block 119 TRANED: Drow Chain +3; Silver Shield +3; Helm +2; Drow Long Sword +3; Dagger +3; Light Crossbow +2; Bolt +2 · loaded by no LOAD_MON with a fixed number
- MON1 block 120 SIR CYNEHELM: Plate Mail +3; Shield +2; vorpal Long Sword · loaded by no LOAD_MON with a fixed number
- MON1 block 121 ALEFRAED: Plate Mail +3; Shield +2; Mace +3 · loaded by no LOAD_MON with a fixed number
- MON1 block 122 KRISTKA: Robe; Quarter Staff +3; Cloak Of Prot +3; Dart of Hornet's Nest; Dart of Hornet's Nest; Ring Of Prot +2 · loaded by no LOAD_MON with a fixed number
- MON1 block 125 MYTH KNIGHT: Plate Mail +3; Shield +3; Long Sword +3; Helm +1 · loaded at ECL1.66 0x9094 (" KNIGHTS RALLY TO YOUR SIDE."), ECL1.66 0x942D (" OTHER KNIGHTS RALLY TO THE SOUNDS OF B), ECL1.66 0x9561 ("KNIGHTS RESPOND TO YOUR CALLS.")
- MON1 block 126 RED PLUME WAR: Plate Mail +2; Shield +2; Helm; Long Sword +2; Composite Short Bow +1; Arrow +1 · loaded at ECL1.50 0x9D3B
- MON1 block 127 PHLANARIAN WAR: Banded Mail +1; Helm +1; Long Sword +2 · loaded at ECL1.16 0x85C9 ("PHLANERIANS COME TO YOUR AID."), ECL1.16 0x8A0E ("INVADERS EMERGE FROM A SEWER DRAIN. DO ), ECL1.20 0x962D ("THE DRAGONS HAVE LANDED! THEY ENGAGE TH), ECL1.22 0x95DC ("KIMARR TRANSFORMS INTO A BLUE DRAGON.") and 1 more

### Pools: random items (main chat 165)

**The rule** (Talonius' Pools v1.1 EclTreasure and EclBuildRandomScroll, read only, our words; *code*, not yet
filmed): Pools' TREASURE is platinum, gems, jewellery, a count, then that many item numbers (each from the area's item
block; an empty definition is skipped). **Item 255 is the one random item: a Mage Scroll with 3 spells** (+1, weight
1, value 3000), each spell a d126 drawn again until it is a magic-user spell (so any magic-user spell evenly, every
level). No weapon, armour or potion is random in Pools. **Where** (11 TREASUREs, 15 scrolls; lab
`data/c165/pools/rt/uses.py`, `uses.txt`): ECL1.17 0x954B (1), 0x9564 (2); ECL1.22 0x81F9, 0x8AA1, 0x9206, 0x95F9 (1
each); ECL1.51 0x860A (1), 0x8623 (2); ECL1.69 0x91CC (1); ECL1.80 0x87CF (1), 0x87E8 (3).
