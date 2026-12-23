# HELP BIRD (Gateway): the party's and the foes' stat sheets (Rematch 11, 2026-12-23 15:20)

Jeremy asked (14:16) for the sheets behind the fight, to work out how fights are won. Tags: *record* = read from
the save or the game's files; *seen* = on the game's screen or in its memory during the fight in my lab (rm1, :98);
*rule* = what a code does in Curse (the engine Gateway is built on), not checked in Gateway; *book* = the cluebook.

## 1. The party at the door (slot E, `gw265_star`)

Read from `CHRDATE1-7.SAV` (Curse's 422-byte record: our own table `content/curse/record.json`) and the `.SWG` item
files; spell names from Gateway's own table. **Checked on VIEW** for Sir Cumference and Missile Toe (*seen*):
name, level, XP, HP, AC, THAC0, damage, coins, weapon, armour, the item list and Missile Toe's spells in memory all
match. (An eighth record, MUTHTUR, sits in the folder but is not in the party: the party list shows seven.)

Where each value comes from (record offsets): STR..CHA +0x10..+0x1B (permanent, current), STR % +0x1C, spells in
memory +0x1E (84 bytes), base THAC0 +0x73, max HP +0x78, spells known +0x79 (a byte per spell), saves +0xDF..+0xE3,
coins +0xFB, class levels +0x109, XP +0x127, half-attacks +0x11C, base AC +0x124, QUICK +0x198, THAC0 +0x199, AC
+0x19A, HP +0x1A4 (as 60 - value for THAC0 and AC).

| | Sir Cumference | Hal Berd | Amber Lance | Anna Thema | Missile Toe | Snoozeleaf | Krevish (NPC) |
|---|---|---|---|---|---|---|---|
| class, level | paladin 5 | fighter 6 | cleric 6 | cleric 6 | magic-user 5 | magic-user 5 | fighter 5 |
| XP | 71,544 | 70,573 | 69,151 | 66,921 | 66,716 | 66,994 | 57,400 |
| levels waiting | **1** (L6 at 45,001) | **1** (L7 at 70,001) | none: the hall refused them at C6 (Player 267, *seen*) | none (same) | **2** (L6 at 40,001, L7 at 60,001) | **2** | **1** |
| STR INT WIS DEX CON CHA | 18(00) 18 18 18 18 18 | 18(00) 18 18 18 18 18 | 18 18 18 18 18 18 | 18 18 18 18 18 18 | 18 18 18 19 18 18 | 16 18 18 19 18 18 | 14 17 18 14 12 14 |
| HP | 59/59 | 76/76 | 55/55 | 49/49 | 28/28 | 28/28 | 39/39 |
| AC | -2 | -2 | -1 | -1 | 6 | 4 | 5 |
| THAC0 (with weapon, STR) | 11 | 12 | 17 | 17 | 19 | 20 | 15 |
| attacks a round | 1 | 1 | 1 | 1 | 1 | 1 | 1 |
| damage | 1d8+8 | 1d8+6 | 1d6+3 | 1d6+3 | 1d6+2 | 1d6+1 | 2d4+1 |
| saves: para/poison, petrify, wand, breath, spell | 9 9 11 11 12 | 11 12 13 13 14 | 9 12 13 15 14 | 9 12 13 15 14 | 14 13 11 15 12 | 14 13 11 15 12 | 11 12 13 13 14 |
| QUICK | **on** | **on** | off | off | off | off | on (NPC) |

Training: Gateway trains one level a visit and drops XP past one short of the next (the mages came out of
Player 267's training at MU6 with exactly 60,000: *seen* in `gw267_trained`).

**Items** (YES = readied; "unidentified" = the shown name lacks the item's plus):
- **Sir:** YES Splint Mail, YES +2 Long Sword, YES +1 Shield; carried: Shield, Long Sword, Long Bow, 30 Arrows,
  Dagger (+1, unidentified), 20 +1 Arrows, Composite Long Bow (+1, unidentified), 20 Arrows (+1, unidentified),
  **Wand of Ice Storm (15 charges; a paladin can't use it)**, Silver Mirror.
- **Hal:** YES Long Sword, YES Shield, YES Plate Mail; carried: 90 Arrows, Long Bow, **Meteorite Ore**, Silver Mirror.
- **Amber, Anna:** YES Splint Mail, Shield, Mace; carried: Sling, Silver Mirror.
- **Missile Toe:** YES Quarter Staff, YES MU Scroll with 2 Spells (unread); carried: **+1 Armor of the Glacier**
  (he can't wear it), Leather Armor +1 and Leather Armor (unidentified), Silver Mirror.
- **Snoozeleaf:** YES Quarter Staff, YES Ring of Protection +2; carried: MU Scroll with 2 Spells (unread), Leather
  Armor +1 x2 and Leather Armor (unidentified), Silver Mirror.
- **Krevish:** YES Chain Mail, YES Broad Sword (+1, unidentified); carried: Short Bow (**no arrows**), Short Sword.

**Spells.** Memorized: Amber: Bless, Cure Light Wounds x4 / Hold Person x3, Slow Poison x2 / Dispel Magic, Prayer x2.
Anna: Bless, CLW x4 / Hold Person x2, Silence 15', Slow Poison x2 / Dispel Magic, Prayer x2. Both mages: Magic
Missile x4 / Mirror Image, Stinking Cloud / Fireball. Known: the clerics have their whole list of levels 1-3
(23 spells, **Snake Charm among them, never memorized**). Missile Toe knows Detect Magic, Enlarge, Magic Missile,
Read Magic, Sleep / Mirror Image, Stinking Cloud / Dispel Magic, Fireball, Haste, Lightning Bolt; Snoozeleaf the
same and Ray of Enfeeblement. Slots: clerics 5/5/3, mages 4/2/1.

## 2. The foes (MON6CHA.DAX records 55 and 40, MON6SPC.DAX effects)

| | Shambling mound (x2) | Giant snake (x3) |
|---|---|---|
| Hit dice / level | 11 | 4 |
| HP | 49 | 20 |
| AC | **0 in the record; -4 in the fight** (see below) | 5 (record and fight) |
| THAC0 | 10 | 15 |
| Attacks | 2 a round, 2d8 each | 1 a round, 1d3 |
| Movement | 6 | 15 |
| Saves (para/poison, petrify, wand, breath, spell) | **7**, 8, 9, 8, 10 | 13, 14, 15, 16, 16 |
| Magic resistance | none in the record | none |
| Size byte | 130 (large) | 131 |
| Effects (codes) | 112, 84, 82, 81, 57 | 67 |
| XP | 4,000 + 10 a HP | 300 + 5 a HP |

What each code does, in Curse's numbering (*rule*, from our engine's Curse notes): **57** both arms hit = the
victim is swallowed (held, struck every round until it drops); **81** a weapon's damage halved; **82** fire or cold:
a save vs spell negates, else half; **84** lightning does nothing and heals 8; **112** no fire damage. **67** (the
snake) a bite paralyzes for 2d8 rounds unless the target saves.

**The AC question, resolved (*seen* in memory, the fight's figure records, both mounds, at the start):** the base
AC byte is 60 (AC 0, as the file), and the fight's working AC byte is 64: **AC -4. The game fights with -4**, the
number the panel shows. The snakes' two bytes agree (AC 5). The rear-attack byte of the mound is 60 (AC 0): the 4
points are like a shield and DEX, lost from behind. The source is probably the five items the mound carries in its
MON6ITM record (three marked readied); not confirmed. So both readings were right: the record says 0, the fight
uses -4, and **attacking a mound from behind takes the 4 away**.

**Weapon halving (code 81), now *seen*:** the Players' logs hold no damage numbers, so I watched the mounds' HP in
memory, blow by blow (`hpwatch.py`, lab): a blow on a mound with **only Sir beside it took 5** (49 -> 44); later,
with Sir and Hal beside it, one blow took 5 (44 -> 39). Sir does 9-16 at full (1d8+8), Hal 7-14: **both blows were
halved.** The swallow was seen again too: Sir 54 -> 0 in one read with the mound beside him.

What is which: **seen**: AC -4 in the fight, AC 0 from behind, weapon halving, swallowing, the mounds coming fast, the
snakes' bite holding Amber (Rematch 10). **record**: HD, HP, THAC0, attacks, saves, XP, the effect codes. **rule**
(Curse's meaning, not checked in Gateway): fire immunity, fire/cold save-or-half, lightning healing, the
paralysis's length, Snake Charm on these snakes.

## 3. How a normal party beats this

Jeremy's experience is that mounds are easy. The cluebook (*book*, Ceptienne's mountains): **"Let the enemy come
to the party ... using the natural protection of the forest ... while archers pepper them with arrows. Fireball
and Lightning Bolt are very useful against the snakes, while the Wand of Ice Storm, even doing just one half damage,
still softens up the Shambling Mounds."** It adds, for all fights: keep NPCs supplied with arrows so they don't
charge.

The gap between that party and ours:
- **Arrows, not swords.** Halving is a *weapon* rule but missiles hit the mound from range before it can swallow;
  Sir carried a Composite Long Bow +1 and 20 +1 Arrows, Hal a Long Bow and 90 arrows, all unused; Krevish a Short Bow
  with no arrows. Our fighters walked in on QUICK and were swallowed.
- **QUICK on** Sir and Hal (and Krevish, an NPC with no arrows): the game walked them into the mounds.
- **The wand on the wrong member:** the Wand of Ice Storm sat in Sir's pack; a mage casts it.
- **Levels:** five members had a level waiting (the mages two): at level 6-7 the mages get a second 3rd-level
  spell, all get HP and THAC0. Player 267 trained them after the fight.
- **Gear missed before the door** (restored by edit later): Chain Mail +1 and Mace +1 for both clerics, Sword of
  Icewind Dale +1 and Shield +1 for Hal, Bracers AC 6 for Missile Toe, the Sword of Stonecutting +3 (from the ore).
- **Spells:** Snake Charm never memorized (two clerics' 2nd-level slots on Hold Person, which works on neither foe);
  Magic Missiles spread over snakes instead of one mound.
- **Tactics:** hit the mounds from behind or both sides (AC 0 from behind, *seen*), never let a fighter stand alone
  in front of one.

So the mound is "easy" for a party that shoots it, burns the snakes and never stands in its arms; ours met it at
AC -4 with halved swords on QUICK, and lost.
