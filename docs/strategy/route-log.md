# The route log: the Player's check-ins

One entry per marker passed or failed (`poolrad-markers.md`, rule 3), newest first: the date and time; the marker;
PASS or FAIL; each member's XP, level and HP; the piles found and missing; the losses on the way (each in
`losses.md`); the minutes; **and a party summary** (Jeremy, 2026-11-29 09:55: one row a member with name, race and class,
level(s), XP, HP now / max, AC, THAC0, the six abilities, readied weapon and armour, magic items, spells memorized;
then the party's coins, consumables, movement and PARTY STRENGTH: `poolrad-markers.md` rule 3). Jeremy reads it to follow the run (2026-11-29 09:52).

## 2026-12-01 12:26 · M12b: the nomads (7:17), Sorcerer's Island and the pyramid (7:22, 7:23) · **FAIL (every flag PASS; the shaman's text not logged; the grade 4 flags)** (Player 82)

Save `p2start/p82H1_y82inn` (3:0 4,12, the inn); `marker.py M12b --front=ALWYN,DURGIN,GARRET,TOMAS --record` (lab
`p82/m12b_checkin.txt`). **Order changed** (Jeremy 10:55 through the Lead: reorder where the scripts call for it): M12a
waits for City Hall (the clerk's three-offer list, ECL3 block 8 0xA845; board 08:46 (b)); the castle's hidden find came
before the slaves (8:16's find is reached only through the L-shaped building, whose first entry brings the old lizard
man once the slaves are free: 0x9F01; board (c)): **the castle's find taken** (p82v1: "YOU FIND SOME TREASURE!", its gem
and jewellery; the giant lizards beaten first, 0x4A60 bit 8). **Done (M12b):** the nomads' friendly way (p82j1: the
three waves and the last fight with Hassad's side, the shaman's reward: 0x4A7E = 3, 0x4A7C = 9, 0x4AB7 = 254; the
shaman's line itself wasn't caught as TEXT, but "NOW PLEASE LEAVE US TO OUR MOURNING" (0xB43C) comes only after his
reward, 0xB3D4-0xB43C, p82j1 log 1398.0); FAELAR scribed Blink, Slow, Hold Person (p82n1); the pyramid (p82G1): the
slaves freed (PARLAY NICE after ADVANCE), the fountain destroyed (the run-out at the first whine), **Yarash beaten in
round 2** (key turns: FAELAR's Fireball, NESSA's and FAELAR's missiles), **all three storerooms paid** (the dial's
SILVER, GOLD, COPPER: 0x4A52 = 61, bits 1, 4, 8, 16, 32: open question 2 answered), 0x4AB3 = 254. **Grade flags:**
ALWYN, TOMAS, FAELAR at movement 3 (the pyramid's polearms and a long sword), TOMAS's Guisarme-Voulge +3 unreadied: the
town step after (identify, the review, the sale). Losses: the kobold waves 3 (p82e1, h1, i1: a fighter alone in the
swarm), p82w1 (stirges downed NESSA), p82x1 (11 lizard men, spells spared), p82E1 (GARRET killed by the slaves'
barrels: the default COMBAT at a distance): all reloaded. Minutes: ~3 h 45 of play (08:43-12:26).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| DURGIN | dwarf fighter/thief | F5/T6 | 31592 | 38/38 | -1 | 15 | 14 13 18 13 15 15 | Broad Sword +1, Shield +1, Plate Mail +2 | Broad Sword +1, Shield +1, Ring of Feather Falling +3, Plate Mail +2 | - |
| ALWYN | human cleric | C6 | 73685 | 41/41 | -1 | 15 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +3 | Cloak of Displacement +2, Shield +1, Hammer +3, Bracers +6, Lucern Hammer +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER, PRAYER |
| GARRET | human fighter | F6 | 68033 | 64/64 | 1 | 10 | 18/00 15 16 12 16 14 | Banded Mail +1, Ring, Long Sword +2, Shield +1 | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Two-Handed Sword +1 +3 vs Undead, Ring of Fire Resistance +3, Long Sword +2, Shield +1 | - |
| TOMAS | human cleric | C6 | 75929 | 34/34 | -1 | 13 | 18/00 13 16 14 15 15 | Plate Mail, Mace +2, Shield +2, Gauntlets of Ogre Power +2, Ring Of Protection +1 | Mace +2, Shield +2, Gauntlets of Ogre Power +2, Sling Of Seeking +2, Ring Of Protection +1, Two-Handed Sword +2, Guisarme-Voulge +3 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F5/MU5 | 33471 | 26/26 | 1 | 12 | 18/27 15 13 13 15 17 | Plate Mail, Short Sword +2, 8 Arrows, Shield +1 | Short Bow +1, Short Sword +2, Shield +1, 5 Darts +1 | MAGIC MISSILE, MAGIC MISSILE, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL |
| NESSA | human magic-user | MU6 | 75300 | 29/29 | 2 | 18 | 15 16 18 14 16 13 | Quarter Staff +1, Bracers AC 4 +6, Ring Of Protection +2 | Bracers AC 6 +4, Quarter Staff +1, Bracers AC 4 +6, Ring Of Protection +2, Long Sword +1 | MAGIC MISSILE, MAGIC MISSILE, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL, HASTE |

Coins: copper 0, silver 0, electrum 0, gold 13, platinum 7222; gems 59, jewellery 60.
Consumables: DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 1 Spell (CAUSE BLINDNESS); DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Wand of Magic Missiles (charges 33); DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: 3 Potion of Healings; ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); GARRET: Potion of Giant Strength; GARRET: Clerical Scroll With 2 Spells (ANIMATE DEAD, CURE BLINDNESS); GARRET: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); GARRET: Potion of Healing; GARRET: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 1 Spell (RESTORATION); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Magic User Scroll With 2 Spells (BURNING HANDS, MIRROR IMAGE); TOMAS: Wand (charges 35); TOMAS: 2 Potions; FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Wand of Lightning Bolt (charges 3); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); FAELAR: Magic User Scroll With 2 Spells (READ MAGIC, FIREBALL); FAELAR: Wand (charges 23); FAELAR: Magic User Scroll (STINKING CLOUD); NESSA: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Potion; NESSA: Clerical Scroll (SLOW POISON, CURE LIGHT WOUNDS).
Movement: DURGIN 9, ALWYN 3, GARRET 9, TOMAS 3, FAELAR 3, NESSA 9.
PARTY STRENGTH: 58 (the original's figure, GAME.OVR 0x200C).

## 2026-12-01 08:25 · M11: Valhingen Graveyard (4:10) · **FAIL (every pile and City Hall PASS; the grade 5 flags)** (Player 81)

Save `p2start/p81n1_m11grade` (3:0 4,12, the inn, healed and memorized); `marker.py M11
--front=ALWYN,DURGIN,GARRET,TOMAS --record` (lab `p81/m11_checkin.txt`). **Done this run:** the town step (DURGIN's
Plate Mail +2 readied, the plain plate and TOMAS's plain Shield left in town; the knight's Long Sword +2 to GARRET, the
only lawful-good fighter: it hurt FAELAR 15 HP and wouldn't ready, p81a1; DURGIN's rings to NESSA and FAELAR, then the
+1 to TOMAS: rings don't add over magic armour); **the coffin SANCTIFYed** (p81d1, 0x4A43 = 251); **the lair won**
(p81f1, 2nd try: two casters' missiles and the line's blows, the vampire down in round 2, no drain; 0x4A41 = 250);
**the trove** (p81h1, 0x4A4A = 255; its 9,000 gp and 12 gems left: the tool's `noshare` leaves MONEY); DURGIN T6,
FAELAR MU5 (Fireball); **the vampire destroyed at his coffin** (p81k2, 2nd try, round 1: missiles; 0x4A41 = 255);
**City Hall's special prize** (p81l1, log 22.7). **Grade flags:** GARRET AC 3 in the front (Long Sword +2 readied, no
shield; the trove's Shield +1 trade to him moved nothing, p81o1), NESSA's base THAC0 19, three magic-user scrolls to
SCRIBE (Blink x2; Slow and Hold Person: FAELAR needs READ MAGIC memorized, every first-level slot holds a Magic
Missile). Losses on the way: p81e1 (the lair), p81k1 (the coffin): GARRET drained both times, reloaded. Minutes: ~60 of
play (07:20-08:25).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| DURGIN | dwarf fighter/thief | F5/T6 | 28896 | 38/38 | -1 | 15 | 14 13 18 13 15 15 | Broad Sword +1, Shield +1, Plate Mail +2 | Broad Sword +1, Shield +1, Ring of Feather Falling +3, Plate Mail +2 | - |
| ALWYN | human cleric | C6 | 67755 | 41/41 | -1 | 15 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +3 | Cloak of Displacement +2, Shield +1, Hammer +3 | BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER, PRAYER |
| GARRET | human fighter | F6 | 62103 | 64/64 | 3 | 10 | 18/00 15 16 12 16 14 | Banded Mail +1, Ring, Long Sword +2 | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Two-Handed Sword +1 +3 vs Undead, Ring of Fire Resistance +3, Long Sword +2 | - |
| TOMAS | human cleric | C6 | 69999 | 34/34 | -1 | 13 | 18/00 13 16 14 15 15 | Plate Mail, Mace +2, Shield +2, Gauntlets of Ogre Power +2, Ring Of Protection +1 | Mace +2, Shield +2, Gauntlets of Ogre Power +2, Sling Of Seeking +2, Shield +1, Ring Of Protection +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F5/MU5 | 30775 | 26/26 | 1 | 12 | 18/27 15 13 13 15 17 | Plate Mail, Short Sword +2, 8 Arrows, Shield +1 | Short Bow +1, Short Sword +2, Shield +1 | MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, STINKING CLOUD, STINKING CLOUD, FIREBALL |
| NESSA | human magic-user | MU6 | 69370 | 29/29 | 2 | 18 | 15 16 18 14 16 13 | Quarter Staff +1, Bracers AC 4 +6, Ring +2 | Bracers AC 6 +4, Quarter Staff +1, Bracers AC 4 +6, Ring +2 | MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, STINKING CLOUD, STINKING CLOUD, FIREBALL, FIREBALL |

Coins: copper 0, silver 0, electrum 0, gold 38, platinum 7421; gems 58, jewellery 59.

Coins: gold 38, platinum 7,421; gems 58, jewellery 59 (City Hall's prize). Movement (`grade.py`): DURGIN 9, ALWYN 6,
GARRET 12, TOMAS 6, FAELAR 6, NESSA 9. PARTY STRENGTH 58. DURGIN carries the trove's unidentified Wand (33 charges,
20,000 gp): identify it at the next shop.

## 2026-11-30 20:45 · M11: Valhingen Graveyard (4:10) · **FAIL (in progress: the knight's tomb taken; the vampire and City Hall next)** (Player 80)

Save `p2start/p80l1_n10home` (3:0 the inn, 4,12, healed and memorized); `marker.py M11 --front=GARRET,DURGIN,ALWYN,TOMAS
--record` (lab `p80/m11_checkin.txt`). **Done this run:** the Lead's 19:11 answer: NESSA's Invisibility 10' Radius
cast off in the inn's camp (p80a7: castable there; the tool misread it until now) and FIREBALL x2 memorized; ALWYN on
the forward square (ALTER ORDER); the checkpoint on 10,1 (Jeremy 19:28); **the spectres beaten on the 5th try (p80i5)
and the knight's tomb taken (0x4AF8 = 1)**: Plate Mail +2 and a Ring +2 (DURGIN), Long Sword +2 (ALWYN), Shield +1
(TOMAS), Ring of Fire Resistance (GARRET), 8 Restorations; the mystic man (8,9) sent away and his fight won (check
445's way); the gifts identified in town. **For the Lead:** the party entered every p80 try invisible (the inn's cast
lasts; losses.md, board 20:32). **Missing:** the vampire's trove and his end (12,4 the coffin; 14,0, 15,0, 15,1), City
Hall. **The floor (30,000; multi-class 15,000): every member over it.** Grade flags: movement 3 (DURGIN, ALWYN, TOMAS:
coins and the spare plate), NESSA's base THAC0, the unreadied Short Sword +2 and Quarter Staff +1. Losses on the way:
p80b1, b2 (the gateway's ghoul packs), h1, i2, i3, i4 (the spectres). Minutes: ~85 of play (19:16-20:41).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| DURGIN | dwarf fighter/thief | F5/T5 | 19237 | 35/35 | 0 | 15 | 14 13 18 13 15 15 | Broad Sword +1, Plate Mail, Shield +1, Ring of Feather Falling +3, Ring Of Protection +1 | Broad Sword +1, Shield +1, Ring of Feather Falling +3, Ring Of Protection +1, Plate Mail +2, Ring +2 | - |
| ALWYN | human cleric | C6 | 46502 | 41/41 | -1 | 15 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +3 | Cloak of Displacement +2, Shield +1, Hammer +3, Long Sword +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER, PRAYER |
| GARRET | human fighter | F6 | 40850 | 64/64 | 3 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Ring, Two-Handed Sword +1 +3 vs Undead | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Two-Handed Sword +1 +3 vs Undead, Ring of Fire Resistance +3 | - |
| TOMAS | human cleric | C6 | 48746 | 34/34 | 0 | 13 | 18/00 13 16 14 15 15 | Plate Mail, Mace +2, Shield +2, Gauntlets of Ogre Power +2 | Mace +2, Shield +2, Gauntlets of Ogre Power +2, Sling Of Seeking +2, Shield +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F5/MU4 | 21116 | 23/23 | 3 | 14 | 18/27 15 13 13 15 17 | Short Bow +1, Plate Mail, 8 Arrows | Short Bow +1, Short Sword +2 | MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU6 | 48117 | 29/29 | 4 | 19 | 15 16 18 14 16 13 | Bracers AC 4 +6, Magic User Scroll With 2 Spells +2 | Bracers AC 6 +4, Quarter Staff +1, Bracers AC 4 +6 | MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, STINKING CLOUD, STINKING CLOUD, FIREBALL, FIREBALL |

Coins: gold 4, platinum 7,803; gems 26, jewellery 23. Movement: DURGIN 3, ALWYN 3, GARRET 12, TOMAS 3, FAELAR 6, NESSA 12.
PARTY STRENGTH: 53.

## 2026-11-30 18:58 · M11: Valhingen Graveyard (4:10) · **FAIL (in progress: stopped at the spectres for the Lead again)** (Player 79)

Save `p2start/p79g1_gin10` (4:10 0,4, the gateway, full spells: NESSA Magic Missile x4, Fireball, Invisibility 10'
Radius; FAELAR Magic Missile x3); `marker.py M11 --front=GARRET,DURGIN,ALWYN,TOMAS --record` (lab `p79/m11_checkin.txt`).
**Done this run:** GARRET's movement 3 -> 12 at the inn (the Lead 18:24: the spare Hammer +1 dropped; 885 pp to ALWYN,
FAELAR and TOMAS, each still 6 under plate; p79a1 m1fix). **Found:** nothing new. **Missing:** the knight's tomb (8,2,
behind the spectres at 9,1: on Jeremy's ruling (the Lead 18:35) five more losses, losses.md 18:57, to the Lead), the
vampire's trove and his end, City Hall. **The floor (30,000; multi-class 15,000): every member over it.** Grade flags:
NESSA's base THAC0 (the record's cache), DURGIN movement 6 (plate), FAELAR on his bow (Jeremy's bows, kept). Losses
on the way: p79a1 (the driders at 7:26 11,27, NESSA down at once; the tool's QUIT left the game to DOS), p79b1, g1,
h1, i1, j1, k1 (the spectres). Minutes: ~30 of play (18:29-18:58).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F6 | 39028 | 64/64 | 3 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Ring, Two-Handed Sword +1 +3 vs Undead | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Two-Handed Sword +1 +3 vs Undead | - |
| DURGIN | dwarf fighter/thief | F5/T5 | 18409 | 35/35 | 0 | 15 | 14 13 18 13 15 15 | Broad Sword +1, Plate Mail, Shield +1, Ring of Feather Falling +3, Ring Of Protection +1 | Broad Sword +1, Shield +1, Ring of Feather Falling +3, Ring Of Protection +1 | - |
| ALWYN | human cleric | C6 | 44680 | 41/41 | -1 | 15 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +3 | Cloak of Displacement +2, Shield +1, Hammer +3 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER, PRAYER |
| TOMAS | human cleric | C6 | 46924 | 34/34 | 0 | 13 | 18/00 13 16 14 15 15 | Plate Mail, Mace +2, Shield +2, Gauntlets of Ogre Power +2 | Mace +2, Shield +2, Gauntlets of Ogre Power +2, Sling Of Seeking +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F5/MU4 | 20288 | 23/23 | 3 | 14 | 18/27 15 13 13 15 17 | Short Bow +1, Plate Mail, 10 Arrows | Short Bow +1, Short Sword +2 | MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU6 | 46295 | 29/29 | 4 | 18 | 15 16 18 14 16 13 | Quarter Staff +1, Bracers AC 4 +6 | Bracers AC 6 +4, Quarter Staff +1, Bracers AC 4 +6 | MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, MAGIC MISSILE, STINKING CLOUD, STINKING CLOUD, FIREBALL, INVISIBILITY, 10' RADIUS |

Coins: copper 0, silver 0, electrum 0, gold 4, platinum 7925; gems 26, jewellery 23.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion of Giant Strength; GARRET: Clerical Scroll With 2 Spells (ANIMATE DEAD, CURE BLINDNESS); GARRET: Magic User Scroll With 2 Spells (READ MAGIC, FIREBALL); GARRET: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); GARRET: Potion of Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 1 Spell (CAUSE BLINDNESS); DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 1 Spell (RESTORATION); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Wand of Lightning Bolt (charges 3); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Magic User Scroll With 2 Spells (BURNING HANDS, MIRROR IMAGE); NESSA: Magic User Scroll With 3 Spells (SLOW, HOLD PERSON).
Movement: GARRET 12, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 12.
PARTY STRENGTH: 54 (the original's figure, GAME.OVR 0x200C).

Coins: platinum 7,925, gold 4; gems 26, jewellery 23. Movement: GARRET 12, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 12.
PARTY STRENGTH: 54.

## 2026-11-30 18:20 · M11: Valhingen Graveyard (4:10) · **FAIL (in progress: stopped at the spectres for the Lead)** (Player 78)

Save `p2start/p78x1_q16inv` (3:0 4,12, the inn, full spells; NESSA: Fireball and Invisibility 10' Radius);
`marker.py M11 --front=GARRET,DURGIN,ALWYN,TOMAS` (lab `p78/m11_checkin.txt`). **Found this run:** the wights (event
20: met on the tower ground, 8,7-8,8, not at 9,5; p78c1, d1, e1), **the third summoner** (9,7: 0x4A3C 3; p78f1), the tower
door's wights (15,6: 0x4AF4 1; p78i1) and **the wraith and the paladin's body** (15,8: 0x4A89 255; Hammer +3, Sling of
Seeking +2, a Slow / Hold Person / Invisibility 10' Radius scroll, a potion; p78j1). **Missing:** the knight's tomb
(8,2, only through the spectres at 9,1: four losses, losses.md 18:20, to the Lead), the vampire's trove and his end,
City Hall. **The floor (30,000; multi-class 15,000): every member over it.** Drains restored at once (the Lead's
16:12): DURGIN four times, GARRET three, ALWYN twice; a Restoration puts XP at the level's floor (DURGIN 19,138 ->
18,001; GARRET 41,558 -> 37,502 at p78f1 with that trip's fights). Grade flags: GARRET movement 3 (3,200 pp, the spare Hammer +1, the bow: the next
town step moves coins), DURGIN 6, NESSA's base THAC0 (the record's cache), FAELAR on his bow (Jeremy's bows, kept).
Losses on the way: p78a1 (the tower ground's second band, three down), p78h1 (GARRET drained twice at the tower door),
p78s1, t1, u1, w1 (the spectres). Minutes: ~125 of play (16:15-18:20, with the tool work).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F6 | 39028 | 64/64 | 3 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Ring, Two-Handed Sword +1 +3 vs Undead | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Two-Handed Sword +1 +3 vs Undead, Hammer +1 | - |
| DURGIN | dwarf fighter/thief | F5/T5 | 18409 | 35/35 | 0 | 15 | 14 13 18 13 15 15 | Broad Sword +1, Plate Mail, Shield +1, Ring of Feather Falling +3, Ring Of Protection +1 | Broad Sword +1, Shield +1, Ring of Feather Falling +3, Ring Of Protection +1 | - |
| ALWYN | human cleric | C6 | 44680 | 41/41 | -1 | 15 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +3 | Cloak of Displacement +2, Shield +1, Hammer +3 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER, PRAYER |
| TOMAS | human cleric | C6 | 46924 | 34/34 | 0 | 13 | 18/00 13 16 14 15 15 | Plate Mail, Mace +2, Shield +2, Gauntlets of Ogre Power +2 | Mace +2, Shield +2, Gauntlets of Ogre Power +2, Sling Of Seeking +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F5/MU4 | 20288 | 23/23 | 3 | 14 | 18/27 15 13 13 15 17 | Short Bow +1, Plate Mail, 10 Arrows | Short Bow +1, Short Sword +2 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU6 | 46295 | 29/29 | 4 | 18 | 15 16 18 14 16 13 | Quarter Staff +1, Bracers AC 4 +6 | Bracers AC 6 +4, Quarter Staff +1, Bracers AC 4 +6 | SLEEP, SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL, INVISIBILITY, 10' RADIUS |

Coins: copper 0, silver 0, electrum 0, gold 4, platinum 7925; gems 26, jewellery 23.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion of Giant Strength; GARRET: Clerical Scroll With 2 Spells (ANIMATE DEAD, CURE BLINDNESS); GARRET: Magic User Scroll With 2 Spells (READ MAGIC, FIREBALL); GARRET: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); GARRET: Potion of Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 1 Spell (CAUSE BLINDNESS); DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 1 Spell (RESTORATION); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Wand of Lightning Bolt (charges 3); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Magic User Scroll With 2 Spells (BURNING HANDS, MIRROR IMAGE); NESSA: Magic User Scroll With 3 Spells (SLOW, HOLD PERSON).
Movement: GARRET 3, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 12.
PARTY STRENGTH: 54 (the original's figure, GAME.OVR 0x200C).

## 2026-11-30 15:43 · M11: Valhingen Graveyard (4:10) · **FAIL (in progress: stopped at the wights for the Lead)** (Player 77)

Save `p2start/p77E1_n7home` (3:0 4,12, the inn, full spells); `marker.py M11 --front=GARRET,DURGIN,ALWYN,TOMAS` (lab
`p77/m11_checkin.txt`). **Found:** the marble chest (0x4A49 255), the scattered objects (0x4A88 255: the Wand of Lightning
Bolt), summoners 2 of 3 (0x4A3C 2: 0,15 and 4,10); also the claws, the skeleton army, the giant skeleton, the west and
south towers, the zombies, the juju zombie and the mummies. **Missing:** the third summoner (9,7, only through the
wights at 9,5: five losses in a row, losses.md 15:41, to the Lead), the crypt body (15,8), the knight's tomb (8,2), the
vampire's trove and his end, City Hall. **The floor (30,000; multi-class 15,000): every member over it.** Trained on
the way: ALWYN C6, GARRET F6, DURGIN F5/T5, FAELAR F5/MU4, NESSA MU6 (Lightning Bolt learnt). Grade flags: ALWYN and
TOMAS movement 3 (a band's copper: the next trip's first coin trades), NESSA 6, NESSA's base THAC0 19 (the record's
cache after training). Losses on the way: p77o1-o2 (the first summoner, a spectre: a drain, a death), p77x1 (driders
in the wilderness, DURGIN down), p77D1-D5 (the wights). Minutes: ~170 of play (12:51-15:43, with the tool work).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F6 | 41558 | 64/64 | 3 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Ring, Two-Handed Sword +1 +3 vs Undead | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Two-Handed Sword +1 +3 vs Undead | - |
| DURGIN | dwarf fighter/thief | F5/T5 | 18230 | 35/35 | 1 | 15 | 14 13 18 13 15 15 | Broad Sword +1, Plate Mail, Shield +1, Ring of Feather Falling +3 | Broad Sword +1, Shield +1, Ring of Feather Falling +3 | - |
| ALWYN | human cleric | C6 | 39980 | 41/41 | -1 | 17 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +1 | Cloak of Displacement +2, Shield +1, Hammer +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER, PRAYER |
| TOMAS | human cleric | C6 | 42224 | 34/34 | 0 | 13 | 18/00 13 16 14 15 15 | Plate Mail, Mace +2, Shield +2, Gauntlets of Ogre Power +2 | Mace +2, Shield +2, Gauntlets of Ogre Power +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F5/MU4 | 18152 | 23/23 | 3 | 12 | 18/27 15 13 13 15 17 | Plate Mail, Short Sword +2 | Short Bow +1, Short Sword +2 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU6 | 41595 | 29/29 | 3 | 19 | 15 16 18 14 16 13 | Ring Of Protection +1, Quarter Staff +1, Bracers AC 4 +6 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1, Bracers AC 4 +6 | SLEEP, SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL, FIREBALL |

Coins: copper 232, silver 4, electrum 0, gold 4, platinum 8107; gems 26, jewellery 23.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion of Giant Strength; GARRET: Clerical Scroll With 2 Spells (ANIMATE DEAD, CURE BLINDNESS); GARRET: Magic User Scroll With 2 Spells (READ MAGIC, FIREBALL); GARRET: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); GARRET: Potion of Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 1 Spell (CAUSE BLINDNESS); DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Magic User Scroll With 2 Spells (BURNING HANDS, MIRROR IMAGE); NESSA: Wand of Lightning Bolt (charges 3).
Movement: GARRET 9, DURGIN 6, ALWYN 3, TOMAS 3, FAELAR 6, NESSA 6.
PARTY STRENGTH: 53 (the original's figure, GAME.OVR 0x200C).

## 2026-11-30 13:04 · Gear review 1 (the inn, before M11) · done (Player 77)

The first review by `gear.py` (Jeremy 11:59 with the guide's five changes): `gear.py p2start/p76q1_m10final3
--front=GARRET,DURGIN,ALWYN,TOMAS --foes=M11 --shop --keep=DURGIN:PLATE,DURGIN:SHIELD +1` (lab `p77/gear_m10final3.txt`).
Foes: M11's undead from MON4CHA (skeleton AC 7, zombie 8, ghoul 6, wight 5, mummy 3, spectre 2, vampire 1, all man-sized;
skeletons take half from edged weapons; wights, spectres and the vampire nothing from a weapon without a plus, *book*).
Damage a round is against each of those seven in turn; value = damage dealt less damage taken (back line at a third).

| member | readied before | AC | value | readied after (plan `p77_01_gear.plan`, run p77a1) | AC (sheet) | value |
|---|---|---|---|---|---|---|
| GARRET F5 | Short Sword +2, Shield +2, Banded Mail +1 | 0 | 6.18 | **Two-Handed Sword +1 (+3 vs undead)**, Banded Mail +1 | 3 | 8.15 |
| DURGIN F4/T5 | Broad Sword +1, Shield +1, plate, Gauntlets | 1 | 5.17 | Broad Sword +1, Shield +1, plate (Jeremy's AC 1 kept; his own STR 14) | 1 | 0.88 |
| ALWYN C5 | Hammer +1, Shield +1, plate, Cloak of Displacement | -1 | 1.10 | the same | -1 | 1.10 |
| TOMAS C6 | Mace +2, Shield, plate | 2 | 1.14 | Mace +2, **Shield +2, Gauntlets of Ogre Power** (STR 18/00) | 0 | 6.36 |
| FAELAR F4/MU4 | Broad Sword +1, plate | 3 | 3.60 | **Short Sword +2** (an elf's +1), plate; bow for opening rounds 4.3 | 3 | 4.15 |
| NESSA MU5 | Quarter Staff +1, Bracers AC 4, Ring of Protection +1 | 3 | 0.74 | the same | 3 | 0.74 |

Saves (record 0x6D-0x71, unchanged by these moves): GARRET 11/12/13/13/14, DURGIN 12/11/12/15/13, ALWYN and TOMAS
9/12/13/15/14, FAELAR 13/13/11/15/12, NESSA 15/14/12/16/13 (with her ring). Party value a round 17.9 -> 21.4. The
review run again on the result (`p2start/p77a1_geared`): no move left; grade 0 flags; movement GARRET 9, NESSA 9, the
rest 6 (DURGIN's platinum, 2,900, to TOMAS, whose allowance the Gauntlets raised from 200 to 3,000).
**Spares kept** (the best of each kind): Broad Sword +1 x2 (GARRET, FAELAR), Short Bow +1 (FAELAR), the plain Shield
(TOMAS), **NESSA's Bracers AC 6** (nobody else can use bracers; never sold). **The shop:** Pool's shops sell no magic, so
**the Flail +1 can't be bought back**; no plain shop weapon or armour beats what anyone readies (the `--shop` pass).
**Before the rule:** Player 76 sold ALWYN's unidentified Short Sword (1,000 gp: a magic spare nobody used) before the
review reached its step; under the rule it would have been kept as a spare (the best Short Sword then). Not yet done:
GARRET's unidentified Clerical and Magic User scrolls and DURGIN's unidentified potion and scroll (identify at the
next shop visit; nothing readied unidentified but DURGIN's Ring, known as Feather Falling).

## 2026-11-30 12:54 · M10 re-recorded on its table and floor · **PASS** (Player 77)

The same save as 12:45 below (`p2start/p76q1_m10final3`, the inn; party summary there, unchanged), judged again on the
Lead's 12:51 table and floor: `marker.py M10 --front=GARRET,DURGIN,ALWYN,TOMAS --record` (lab `p77/m10_checkin.txt`).
**PASS:** the troll room's pile 0x4AD9 = 255; City Hall's Slums 0x4ABB = 255; the floor, magic-users at MU5 (22,501),
multi-class at half: NESSA MU5 29,184 against 22,501, FAELAR F4/MU4 12,410 against 11,250; the grade 0 flags.
(marker.py now reads a level floor, "at MU<n>", as that class's XP for the level, for that class's members only.)

## 2026-11-30 12:45 · M10: the Slums' troll room (2:20 0,14), City Hall · **PASS** (Player 76)

Save `p76q1/m10final3` (3:0 4,12, the inn; `p2start/p76q1_m10final3`); `marker.py M10 --front=GARRET,DURGIN,ALWYN,TOMAS
--record` (it checks only the grade: M10's proof isn't in the markers' table form; checked by hand: **the pile 0x4AD9
= 255, City Hall's Slums report 0x4ABB = 255**). Runs p76l1-p76q1, ~55 minutes. **Two losses on the rules** (p76m1,
m2: `losses.md`), then **won by key turns** (p76n1: NESSA's Fireball at 23,9 in round 1, the ogres slept and killed,
each fallen troll's corner cell held, the last troll killed at 20,6; ALWYN and FAELAR unconscious, no death).
Town: TOMAS C6; FAELAR's sword back and 10 arrows; ALWYN's unidentified Short Sword sold (1,000 gp: a magic spare,
nobody's weapon, sold before Jeremy's 11:59 gear review rule reached this step); the coins spread.
- **The Lead's 11:55 asks:** DURGIN's Bracers AC 4 to NESSA: DURGIN stays AC 1 (they added nothing over plate),
  **NESSA AC 5 -> 3**; her Bracers AC 6 kept in her pack. **ALWYN's "Ring +3" is a Ring of Feather Falling**
  (START.EXE's item words 238 "Feather Falling", 167 "of", hidden: the record's 0x35 = 6; type 90, a Ring of Protection
  is 93): no AC; DURGIN wears it (weight 0).
- **Floor:** "the magic-users at MU5": NESSA MU5; **FAELAR is MU4** (12,410 XP; MU5 at 22,501): the marker has no
  floor row, so this is to the Lead.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F5 | 28927 | 55/55 | 0 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Potion Extra Healing +1, Ring, Shield +2, Short Sword +2 | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Shield +2, Short Sword +2, Two-Handed Sword +1 +3 vs Undead | - |
| DURGIN | dwarf fighter/thief | F4/T5 | 12912 | 34/34 | 1 | 13 | 18/00 13 18 13 15 15 | Broad Sword +1, Potion Extra Healing +1, Gauntlets of Ogre Power +2, Plate Mail, Shield +1, Ring +3 | Broad Sword +1, Gauntlets of Ogre Power +2, Shield +1, Ring +3 | - |
| ALWYN | human cleric | C5 | 27349 | 32/32 | -1 | 17 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +1 | Cloak of Displacement +2, Shield +1, Hammer +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER |
| TOMAS | human cleric | C6 | 29593 | 34/34 | 2 | 16 | 15 13 16 14 15 15 | Shield, Plate Mail, Mace +2 | Mace +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER, PRAYER |
| FAELAR | elf fighter/magic-user | F4/MU4 | 12410 | 20/20 | 3 | 15 | 18/27 15 13 13 15 17 | Broad Sword +1, Plate Mail, 10 Arrows | Broad Sword +1, Short Bow +1 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU5 | 29184 | 23/23 | 3 | 19 | 15 16 18 14 16 13 | Ring Of Protection +1, Quarter Staff +1, Bracers AC 4 +6 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1, Bracers AC 4 +6 | SLEEP, SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL |

Coins: copper 0, silver 0, electrum 0, gold 0, platinum 8273; gems 3, jewellery 8.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion Extra Healing; GARRET: Potion of Giant Strength; GARRET: Clerical Scroll (ANIMATE DEAD, CURE BLINDNESS); GARRET: Magic User Scroll (READ MAGIC, FIREBALL); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion; DURGIN: Clerical Scroll (CAUSE BLINDNESS); ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Magic User Scroll With 1 Spell (BLINK); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Magic User Scroll With 2 Spells (BURNING HANDS, MIRROR IMAGE).
Movement: GARRET 9, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 9.
PARTY STRENGTH: 47 (the original's figure, GAME.OVR 0x200C).

## 2026-11-30 11:47 · M9: the Temple of Bane (1:24) · **PASS** (Player 76)

Save `p76k1/m9final2` (3:0 4,12, the inn; `p2start/p76k1_m9final2`); `marker.py M9 --front=GARRET,DURGIN,ALWYN,TOMAS
--record`. Runs p76a1-p76k1, ~95 minutes. Two sorties from the inn by Player 21's way (2:20, 8:29, 1:18, 7:26 SOUTH):
**sortie 1, the orc lairs** (GEO1 block 31, trip 1's events with SEARCH on, p76c1): the bodies' jewellery (ADMIST THE
BODIES), the dining room's crushed skeleton (UNDERNEATH A BROKEN TABLE: no earlier chain had it), the tapestry and the
great hall's trap door (0x4A2E 63). **Sortie 2, the temple** (GEO1 block 24, through the lairs' west door 0,4): the
blind orc's eight guards, then the big fight started at the door (onto 3,7, back onto 2,7: ECL1 block 24 0xA402 ->
0xAA67) with Bless, both Fireball scrolls, the Sleeps and Hold Person on MACE first (`focus MACE`): **won at once, 3 HP
lost** (p76h1; 0x4ABD 254, journal entry 25). **One loss on the way** (p76f2, a plan fault: the fight met on the way
out, half-spent; `losses.md`). Town: ALWYN readies his Hammer +1; the Mace +1 and 7 arrows sold; a quarter staff from
the pool pooled the small coins to platinum; GARRET 50 pp to NESSA (movement 9).
- **PASS:** the two jewellery texts; the temple cleansed (0x4ABD 254); the XP floor (17,400; multi 8,700); the grade
  (0 flags).
- **Learnt** (*code*, ECL1 block 24 0xAD6A): until 0x4ABD = 254, every eventless square of 1:24 rolls for a band, about
  15% a step with SEARCH on, 3% off (p76g1: 13 band fights in ~25 squares with SEARCH on).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F5 | 26143 | 55/55 | 0 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Potion Extra Healing +1, Ring, Shield +2, Short Sword +2 | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Shield +2, Short Sword +2, Two-Handed Sword +1 +3 vs Undead | - |
| DURGIN | dwarf fighter/thief | F4/T5 | 11647 | 34/34 | 1 | 13 | 18/00 13 18 13 15 15 | Broad Sword +1, Bracers AC 4 +6, Potion Extra Healing +1, Gauntlets of Ogre Power +2, Plate Mail, Shield +1 | Broad Sword +1, Bracers AC 4 +6, Gauntlets of Ogre Power +2, Shield +1 | - |
| ALWYN | human cleric | C5 | 26581 | 32/32 | -1 | 17 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Shield +1, Hammer +1 | Cloak of Displacement +2, Shield +1, Ring +3, Hammer +1 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER |
| TOMAS | human cleric | C5 | 26809 | 32/32 | 2 | 16 | 15 13 16 14 15 15 | Shield, Plate Mail, Mace +2 | Mace +2 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER |
| FAELAR | elf fighter/magic-user | F4/MU4 | 12061 | 20/20 | 3 | 15 | 18/27 15 13 13 15 17 | Broad Sword +1, Plate Mail | Broad Sword +1, Short Bow +1, 20 Arrows +1 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU5 | 26400 | 23/23 | 5 | 19 | 15 16 18 14 16 13 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | SLEEP, SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL |

Coins: copper 0, silver 0, electrum 0, gold 1, platinum 7970; gems 0, jewellery 6.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion Extra Healing; GARRET: Potion of Giant Strength; GARRET: Clerical Scroll (ANIMATE DEAD, CURE BLINDNESS); DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); DURGIN: Potion; ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Magic User Scroll With 1 Spell (BLINK); TOMAS: Magic User Scroll With 1 Spell (BLINK); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Magic User Scroll With 2 Spells (BURNING HANDS, MIRROR IMAGE).
Movement: GARRET 9, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 9.
PARTY STRENGTH: 46 (the original's figure, GAME.OVR 0x200C).

## 2026-11-30 10:05 · M8: Sokal Keep (4:21), City Hall · **PASS** (Player 76)

The same save as Player 75's 09:57 (`p2start/p75h2_m8final`), recorded again on the Lead's 10:03 answer **(a)**:
grade.py now waives coins that leave a member's real movement unchanged (ledger.movement with and without the coins'
weight): ALWYN's 381 pp leave plate's 6 as it is, so the grade has 0 flags; junk still flags. Every other row as at
09:57 (the piles' flags, City Hall, the XP floor); the party summary is 09:57's, unchanged. Next: M9, the Temple of Bane.

## 2026-11-30 09:57 · M8: Sokal Keep (4:21), City Hall · **FAIL: one grade flag, ALWYN's coins (to the Lead)** (Player 75)

Save `p75h2/m8final` (3:0 4,12, the inn; `p2start/p75h2_m8final`); `marker.py M8 --front=GARRET,DURGIN,ALWYN,TOMAS
--record`. Runs p75a1-p75h2, ~45 minutes. Three sorties by boat from the inn: **p75a1 the army** (event 9 from the
south door 9,5: Bless in camp, `advance none`, a step W onto 8,5; NESSA's Fireball scroll, the Sleeps and nine Hold
Persons; one fight of ~11 minutes, **won at the first try, no death**: DURGIN and NESSA unconscious, so the down rule
took the party home by boat); **p75c1** to 8,9 by the empty hall (the patrol: PARLAY, SHESTNI); **p75d1/d5** Ferran
Martinez (PARLAY, LUX, TELL THE TRUTH: 0x4A26 255, 0x4AA7 254), the stands (12,0: Shield +1, Long Sword +1, Chain
Mail +1, Mace +2), the smithy's hammer (15,6, SEARCH), the barracks' gems (`wander` 5,3-4,3, SEARCH: the floorboard
at the first pass). p75b1 lost nothing but time: the run's one typed LUX went to a patrol (two patrol fights won;
reloaded from the inn). **No member dead, no reload as a tactic.**
- **PASS:** the hammer, the gems, the stands' arms (0x4A28, 0x4A29, 0x4A21 = 255); City Hall (0x4AA7 255: +2,470 XP
  each, the Valhingen Graveyard commission: the Two-Handed Sword +1 (+3 vs undead) and four Restoration scrolls); the
  XP floor (15,400; multi 7,700).
- **FAIL, the grade, one flag:** ALWYN carries 381 pp against the grade's 315 (allowance 350 less 35 of unreadied
  scrolls). The party holds 7,618 pp and every other member is at his line (GARRET 2,762 at movement 9, DURGIN 2,970,
  FAELAR 712, NESSA 658 at movement 9, TOMAS 135); ALWYN's movement is plate's 6 with or without the 66 pp (the
  original's cap: over by 768 or less). **To the Lead** (board, Requests).
- **Trained:** NESSA MU5 (learnt FIREBALL), FAELAR MU4, DURGIN T5 (200 pp each from his own purse). **NESSA SCRIBEd
  Haste, Slow, Blink and Hold Person** (GARRET's scroll and her own); the Fireball scrolls kept (GARRET's, now hers;
  FAELAR's). TOMAS readies the Mace +2, ALWYN the stands' Shield +1 (AC 0 -> -1); the spares, the gems sold.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F5 | 22870 | 55/55 | 0 | 11 | 18/00 15 16 12 16 14 | Banded Mail +1, Potion Extra Healing +1, Ring, Shield +2, Short Sword +2 | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Shield +2, Short Sword +2, Two-Handed Sword +1 +3 vs Undead | - |
| DURGIN | dwarf fighter/thief | F4/T5 | 10160 | 34/34 | 1 | 13 | 18/00 13 18 13 15 15 | Broad Sword +1, Bracers AC 4 +6, Potion Extra Healing +1, Gauntlets of Ogre Power +2, Plate Mail, Shield +1 | Broad Sword +1, Bracers AC 4 +6, Gauntlets of Ogre Power +2, Shield +1 | - |
| ALWYN | human cleric | C5 | 23244 | 32/32 | -1 | 17 | 16 15 16 14 15 14 | Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Hammer +1, Shield +1 | Cloak of Displacement +2, Hammer +1, Shield +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER |
| TOMAS | human cleric | C5 | 23472 | 32/32 | 2 | 16 | 15 13 16 14 15 15 | Shield, Plate Mail, Mace +2 | Mace +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER |
| FAELAR | elf fighter/magic-user | F4/MU4 | 10545 | 20/20 | 3 | 15 | 18/27 15 13 13 15 17 | Broad Sword +1, 13 Arrows +1, Plate Mail | Broad Sword +1, Short Bow +1, 13 Arrows +1, 20 Arrows +1 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |
| NESSA | human magic-user | MU5 | 23063 | 23/23 | 5 | 19 | 15 16 18 14 16 13 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | SLEEP, SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD, FIREBALL |

Coins: copper 0, silver 0, electrum 0, gold 0, platinum 7618; gems 0, jewellery 0.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion Extra Healing; GARRET: Potion of Giant Strength; DURGIN: Potion Extra Healing; DURGIN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); ALWYN: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); FAELAR: Magic User Scroll With 1 Spell (BLINK); FAELAR: Magic User Scroll With 1 Spell (FIREBALL); FAELAR: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); NESSA: Magic User Scroll With 3 Spells (BURNING HANDS, MIRROR IMAGE); NESSA: Magic User Scroll With 2 Spells (BLINK); NESSA: Magic User Scroll With 3 Spells (FIREBALL).
Movement: GARRET 9, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 9.
PARTY STRENGTH: 46 (the original's figure, GAME.OVR 0x200C).

## 2026-11-30 09:10 · M7: Kovel Mansion (3:14), City Hall · **PASS** (Player 75)

`marker.py M7 p2start/p74l1_m7final --front=GARRET,DURGIN,ALWYN,TOMAS --record` again after the Lead's 09:09 answer
(accepted: the caskets row is now flag 0x4A46 = 15, the loot row flag 0x4A47 = 45): both PASS (the save: 15, 45);
every other row as in the 09:04 entry below. Same save, same party (the table below).

## 2026-11-30 09:04 · M7: Kovel Mansion (3:14), City Hall · **FAIL: 6 text rows to the Lead (the flags all set)** (Player 74)

Save `p74l1/m7final` (3:0 4,12, the inn; `p2start/p74l1_m7final`); `marker.py M7 --front=GARRET,DURGIN,ALWYN,TOMAS
--record`. Runs p74d1-p74l1, ~55 minutes. Five sorties from the inn (2:20, 8:29, 1:18, 7:26 12,27 NORTH; home by 11,0
N and 7:26's BOAT), each ended by `homeif` when a spell was spent, so every fight began with full spells: p74e1 (events
2 1 8 14: the lone thieves, the weapons pile and its ambush), p74f1 (event 15's chase: SOUTH, the guild master
ATTACKed, the ambush of 15 + 3 thieves won), p74g1 (events 16 17 19: a second ambush, the files, the NW slate), p74h1
(events 6 12 20 7 13 18: the scroll cabinet DISARMed badly by DURGIN, the gas taken, the scrolls kept; casket A; the
jail's ten thugs), p74i1 (caskets B, C, D at 6,7, a visit each from 6,6: the event exits after one casket, ECL3 b14
0xA598; events 3 9 4 10 5 11: the loot, the three cabinets, the tapestries, the NE map). **No member down, no reload.**
- **PASS:** the cabinets (0x4AEB 1, 0x4AEC 1), the weapons pile (text), City Hall (0x4AB2 255: the clerk paid, 21+
  thieves counted in 0x4A45: 39), the XP floor (13,900; multi 6,950), the grade.
- **FAIL, six text rows:** "TINY PEARLS", "A POUCH OF SMALL GEMS", "GOLD CHAINS, PENDANTS", "SOME BEAUTIFUL GEMS",
  "VARIOUS LOOT", "SCROLLS IN SCROLL CASES" aren't in the logs or traces: each is a PRINT_CLEAR followed at once by
  CLEAR_MON / TREASURE (ECL3 b14 0xA56A-0xA586 and the like), so the treasure screen replaces it before the reader sees
  a settled screen. *code*, two looks: the game keeps its own flags (rule 2): **0x4A46 = 15** (bit 1 the pouch,
  0xA561; 2 the chains, 0xA666; 4 the beautiful gems, 0xA74D; 8 the pearls, 0xA862) and **0x4A47 = 45** (1 the loot,
  0x9D66; 4 the tapestries, 0xA2EC; 8 the scrolls, 0xA3D5; 32 the weapons, 0xA9C5/0xAB81), both in the save; and the
  goods themselves: 35 gems (12 + 3 + 20) and 1 jewellery in p74i1's khome before the sale, the Leather Armor +4 (the
  loot, list 56) and five Kovel scrolls (list 25) in the packs. **To the Lead:** those flags as the rows' proofs.
- **Trained:** GARRET F5, DURGIN F4 (F4/T4), FAELAR F4 (F4/MU3). NESSA isn't due: MU5 is 22,501 (she has 20,593).
- **DURGIN's armour (Jeremy 21:29):** Plate Mail and Shield +1 **AC 1** (movement 6); Leather Armor +4 and Shield +1
  **AC 2** (movement 12) (p74j1's `dplate` / `dleather`, the sheet's AC from each save): **plate kept for hard
  fights**, the leather sold (7,500 gp). GARRET readied the Shield +2 and Short Sword +2 (AC 1 -> 0), his Shield +1
  to DURGIN (AC 2 -> 1); ALWYN the Hammer +1.
- **Scrolls:** NESSA SCRIBEd Ray of Enfeeblement, FAELAR Detect Invisibility and Reduce; Haste, Slow, Blink, Hold
  Person and Fireball (three) wait for MU5. The Manual of Bodily Health unread; TOMAS' Restoration scroll kept.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F5 | 20091 | 55/55 | 0 | 12 | 18/00 15 16 12 16 14 | Banded Mail +1, Potion Extra Healing +1, Ring, Shield +2, Short Sword +2 | Broad Sword +1, Banded Mail +1, Manual of Bodily Health +12, Shield +2, Short Sword +2 | - |
| DURGIN | dwarf fighter/thief | F4/T4 | 9037 | 31/31 | 1 | 13 | 18/00 13 18 13 15 15 | Broad Sword +1, Bracers AC 4 +6, Potion Extra Healing +1, Gauntlets of Ogre Power +2, Plate Mail, Shield +1 | Broad Sword +1, Bracers AC 4 +6, Gauntlets of Ogre Power +2, Shield +1 | - |
| ALWYN | human cleric | C5 | 20465 | 32/32 | 0 | 17 | 16 15 16 14 15 14 | Shield, Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail, Hammer +1 | Cloak of Displacement +2, Hammer +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER |
| TOMAS | human cleric | C5 | 20693 | 32/32 | 2 | 17 | 15 13 16 14 15 15 | Shield, Flail +1, Plate Mail | Flail +1 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER |
| FAELAR | elf fighter/magic-user | F4/MU3 | 9282 | 18/18 | 3 | 15 | 18/27 15 13 13 15 17 | Broad Sword +1, 13 Arrows +1, Plate Mail | Broad Sword +1, Short Bow +1, 13 Arrows +1, 20 Arrows +1 | SLEEP, SLEEP, STINKING CLOUD |
| NESSA | human magic-user | MU4 | 20593 | 18/18 | 5 | 19 | 15 16 18 14 16 13 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |

Coins: copper 0, silver 0, electrum 0, gold 11, platinum 5339; gems 0, jewellery 0.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion Extra Healing; GARRET: Potion of Giant Strength; GARRET: Magic User Scroll With 3 Spells (FIREBALL, HASTE, HOLD PERSON); DURGIN: Potion Extra Healing; ALWYN: Potion Extra Healing; ALWYN: Clerical Scroll With 3 Spells (HOLD PERSON, CURE BLINDNESS, BESTOW CURSE); TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; TOMAS: Clerical Scroll With 3 Spells (PRAYER, REMOVE CURSE, ANIMATE DEAD); FAELAR: Magic User Scroll With 1 Spell (BLINK); FAELAR: Magic User Scroll With 3 Spells (FIREBALL); NESSA: Magic User Scroll With 1 Spell (FIREBALL); NESSA: Magic User Scroll With 3 Spells (BLINK, BURNING HANDS, MIRROR IMAGE); NESSA: Magic User Scroll With 3 Spells (BLINK, SLOW).
Movement: GARRET 12, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 9.
PARTY STRENGTH: 44 (the original's figure, GAME.OVR 0x200C).

## 2026-11-30 08:06 · M6: Cadorna's Textile House (4:2), City Hall · **PASS** (Player 74)

Save `p74b2/m6final` (3:0 4,12, the inn; `p2start/p74b2_m6final`); `marker.py M6 --front=GARRET,DURGIN,ALWYN,TOMAS
--record`. Runs p74a1-p74b2, ~10 minutes of town work on Player 73's p73h3 (the 21:35 check-in). **The Lead's 21:39
rulings applied:** Grishnak's row is flag 0x4A74 = 2 (the save: 2); the grade waives movement from body armour and
readied gear (ALWYN 699 against 350, TOMAS 664 against 200: plate, shield, weapon; junk still flags). **The scrolls
weren't written off after all:** both magic-users know READ MAGIC (the spell book, record byte 0x33 + 17; p73h1 failed
because a plan's `picks` lines are read when it loads, so its later Sleep pick overrode READ MAGIC: a tool fault).
p74a2: NESSA cast READ MAGIC in camp and SCRIBEd Burning Hands, Detect Invisibility, Reduce; p74c1: FAELAR SCRIBEd
Mirror Image. Left on the scrolls: Fireball (NESSA's, kept for the trolls) and Blink (FAELAR's): level 3, for MU5. XP
unchanged (no training due). No fights, no losses.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F4 | 15078 | 45/45 | 1 | 13 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1, Potion Extra Healing +1, Ring | Broad Sword +1, Shield +1, Banded Mail +1, Manual of Bodily Health +12 | - |
| DURGIN | dwarf fighter/thief | F3/T4 | 6761 | 25/25 | 2 | 14 | 18/00 13 18 13 15 15 | Broad Sword +1, Bracers AC 4 +6, Potion Extra Healing +1, Gauntlets of Ogre Power +2, Plate Mail, Shield | Broad Sword +1, Bracers AC 4 +6, Gauntlets of Ogre Power +2 | - |
| ALWYN | human cleric | C5 | 15452 | 32/32 | 0 | 18 | 16 15 16 14 15 14 | Mace, Shield, Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail | Cloak of Displacement +2 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER |
| TOMAS | human cleric | C5 | 15680 | 32/32 | 2 | 17 | 15 13 16 14 15 15 | Shield, Flail +1, Plate Mail | Flail +1 | BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER |
| FAELAR | elf fighter/magic-user | F3/MU3 | 7005 | 16/16 | 3 | 16 | 18/27 15 13 13 15 17 | Broad Sword +1, 20 Arrows +1, Plate Mail | Broad Sword +1, Short Bow +1, 20 Arrows +1, 20 Arrows +1 | SLEEP, SLEEP, STINKING CLOUD |
| NESSA | human magic-user | MU4 | 15580 | 18/18 | 5 | 19 | 15 16 18 14 16 13 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |

Coins: copper 0, silver 0, electrum 0, gold 2, platinum 1780; gems 0, jewellery 0.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion Extra Healing; GARRET: Potion of Giant Strength; DURGIN: Potion Extra Healing; ALWYN: Potion Extra Healing; TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; FAELAR: Magic User Scroll With 2 Spells (BLINK); NESSA: Magic User Scroll With 1 Spell (FIREBALL).
Movement: GARRET 12, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 12.
PARTY STRENGTH: 39 (the original's figure, GAME.OVR 0x200C).

## 2026-11-29 21:35 · M6: Cadorna's Textile House (4:2), City Hall · **FAIL: 3 rows wait on the Lead** (Player 73)

Save `p73h3/m6final` (3:0 4,12, the inn; `p2start/p73h3_m6final`); `marker.py M6 --front=GARRET,DURGIN,ALWYN,TOMAS
--record`. Runs p73a1-p73h3, ~2h50m. **PASS:** the box room won and the iron box OPENed (p73c3: the field read and
the orders every round; NESSA's Sleep at 30,18 and 27,18, FAELAR's at 30,16, the clerics' Holds at the front, GARRET
on the ogre; 0x4A75 255), City Hall 0x4AB8 255 (Cadorna confronts the party: the box opened, ECL3 b8 0x9A72) and
0x4AE6 255 (the house cleared: 0x4AE4 10, p73d10), the XP floor (10,600; multi 5,300).
- **FAIL 1, Grishnak's text:** won in p73b13 (figure 7 GRISHNAK in the fight at 3,11, his pile taken at 2,12) but the
  log reader missed "ATOP A SMALL BONE ALTAR" (ECL4 b2 0xA614-0xA66A: after the room's text and a PRESS RETURN, then
  the fight). *code* proof: 0x4A74 = 2 (0xA722, written after the fight is won; 1 after event 1's courtyard), in every
  save since p73b13. **To the Lead:** accept 0x4A74 = 2 for the row.
- **FAIL 2, the grade, movement 6:** ALWYN and TOMAS (and DURGIN, FAELAR) in Plate Mail: Jeremy via the Lead (21:14):
  movement 6 from armour is fine. **To the Lead:** waive the flag.
- **FAIL 3, the grade, the scrolls:** neither magic-user knows READ MAGIC (p73h1: `prepare` memorized a Sleep for it),
  so FAELAR's (Fireball, Detect Invisibility, Reduce) and NESSA's (Blink, Burning Hands, Mirror Image) scrolls can't be
  SCRIBEd. **To the Lead:** written off until READ MAGIC is learnt at the next magic-user training (`learn READ MAGIC`).
- **Trained:** ALWYN and TOMAS C5, FAELAR MU3 (Stinking Cloud), DURGIN T4. **Gear** (the Lead's 21:10, 21:14, 21:25,
  21:29): the Gauntlets of Ogre Power on DURGIN (STR 18/00); Plate Mail for DURGIN (+ a Shield), ALWYN, TOMAS, FAELAR:
  AC 4 -> 2, 1 -> 0, 3 -> 2, 4 -> 3; the spares sold (2 Short Bows +1, 2 Long Swords +1, the Statuette, the Bowl, the
  Wand: not magic, the old Banded Mails, FAELAR's Chain Mail +1); DURGIN's Cursed Necklace (readied by p73e1's
  `readyall`) lifted at the temple of Tempus (REMOVE CURSE, 3,500 gp) and dropped; **the Manual of Bodily Health kept
  unread** in GARRET's pack: p73g1 read it on the Lead's 21:0x note, so the town work was redone from **p73f1/m6load**
  (the save before it, a few minutes back; Jeremy 21:29). The Fireball scroll, TOMAS' Restoration scroll and ALWYN's
  Cloak kept.
- **Losses** (reloads as a tactic, no films): the walk-in bands at count 3-8 (scorpions' poison, the wight's drains):
  p73b7 (NESSA dead), b9 (GARRET, ALWYN dead), b10 (GARRET, DURGIN dead), b11 (wiped), b12 (DURGIN drained), b14
  (TOMAS drained), c6 (GARRET dead), d1 (DURGIN dead), d5 (GARRET dead), d6 (DURGIN drained), d9 (DURGIN drained); the
  box room c1, c2 (the rules' tactics: GARRET's lone charge, no Cloud), then won by hand at c3. Never five in a row.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F4 | 15078 | 45/45 | 1 | 13 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1, Potion Extra Healing +1, Ring | Broad Sword +1, Shield +1, Banded Mail +1, Manual of Bodily Health +12 | - |
| DURGIN | dwarf fighter/thief | F3/T4 | 6761 | 25/25 | 2 | 14 | 18/00 13 18 13 15 15 | Broad Sword +1, Bracers AC 4 +6, Potion Extra Healing +1, Gauntlets of Ogre Power +2, Plate Mail, Shield | Broad Sword +1, Bracers AC 4 +6, Gauntlets of Ogre Power +2 | - |
| ALWYN | human cleric | C5 | 15452 | 32/32 | 0 | 18 | 16 15 16 14 15 14 | Mace, Shield, Potion Extra Healing +1, Cloak of Displacement +2, Plate Mail | Cloak of Displacement +2 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON, PRAYER |
| TOMAS | human cleric | C5 | 15680 | 32/32 | 2 | 17 | 15 13 16 14 15 15 | Shield, Flail +1, Plate Mail | Flail +1 | BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON, PRAYER |
| FAELAR | elf fighter/magic-user | F3/MU3 | 7005 | 16/16 | 3 | 16 | 18/27 15 13 13 15 17 | Broad Sword +1, 20 Arrows +1, Plate Mail | Broad Sword +1, Short Bow +1, 20 Arrows +1, 20 Arrows +1 | SLEEP, SLEEP, STINKING CLOUD |
| NESSA | human magic-user | MU4 | 15580 | 18/18 | 5 | 19 | 15 16 18 14 16 13 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | Bracers AC 6 +4, Ring Of Protection +1, Quarter Staff +1 | SLEEP, SLEEP, SLEEP, STINKING CLOUD, STINKING CLOUD |

Coins: copper 0, silver 0, electrum 0, gold 2, platinum 1780; gems 0, jewellery 0.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion Extra Healing; GARRET: Potion of Giant Strength; DURGIN: Potion Extra Healing; ALWYN: Potion Extra Healing; TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION); TOMAS: Potion of Healing; FAELAR: Magic User Scroll With 3 Spells (FIREBALL, DETECT INVISIBILITY, REDUCE); NESSA: Magic User Scroll (BLINK, BURNING HANDS, MIRROR IMAGE).
Movement: GARRET 12, DURGIN 6, ALWYN 6, TOMAS 6, FAELAR 6, NESSA 12.
PARTY STRENGTH: 39 (the original's figure, GAME.OVR 0x200C).

## 2026-11-29 18:38 · M5: Podol Plaza (1:18): the auction and the clearing · **PASS** (Player 72)

Save `p72t1/m5load` (3:0 4,12, the inn; `p2start/p72t1_m5load`); `marker.py M5 --record`: every row PASS. Runs p72k1-p72t1,
~2h30m of play (much of it Podol's long wave fights).
- **The auction** (p72l1): DISGUISE; the goblins' WHO ARE YOU? answered HAUGHTY (p72k1's NICE blew the cover: a reload);
  STAND, MAKE, FOLLOW; Player 67's three legs (events 8 7 1 / 3 2 11 9 / 5 6), each home; City Hall 0x4AB0 255.
- **Podol cleared** (p72q1-r1): nine fights won in one visit after the auction (ECL1 block 18: 0x4A34, 0xB241); SEARCH on,
  a `wander` on the plaza, a rest between rounds in the hidden temple of Ilmater (1,15: no bands, the Lead's 17:34; the
  door at 2,13 W BASHed); 0x4AE7 254 at 18:30, City Hall 255.
- **XP** against 7,200 (multi 3,600): GARRET 11,176, DURGIN 4,663, ALWYN 10,836, TOMAS 11,064, FAELAR 4,907, NESSA 10,964.
  **Trained:** NESSA MU4 (18 HP, learnt KNOCK). **Grade:** 0 flags after the town work (Podol's Leather Holy Symbols and
  the mirrors dropped, ALWYN's spare Chain Mail +1 left in town, 300 pp to FAELAR); Podol's gold and silver were lost in
  the shop's pool (pooltake took only the platinum).
- **Losses:** 2 reloads at Podol (p72k1: 3 down after the cover blown; p72q2: NESSA down, then FAELAR and NESSA on the way
  home); plan faults p72m1-p1 (the rests: see README "Player 72").

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F4 | 11176 | 45/45 | 1 | 13 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1, Potion +1, Manual +12 | Broad Sword +1, Shield +1, Banded Mail +1, Manual +12, Long Sword +1 | - |
| DURGIN | dwarf fighter/thief | F3/T3 | 4663 | 22/22 | 4 | 17 | 14 13 18 13 15 15 | Broad Sword +1, 18 Arrows, Bracers +6, Potion +1, Brass Mirror, Potion +1 | Short Bow +1, Short Bow +1, Broad Sword +1, 20 Arrows +1, Bracers +6, Long Sword +1 | - |
| ALWYN | human cleric | C4 | 10836 | 25/25 | 1 | 18 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield, Potion +1, Cloak +2 | Cloak +2 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON |
| TOMAS | human cleric | C4 | 11064 | 25/25 | 3 | 17 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON |
| FAELAR | elf fighter/magic-user | F3/MU2 | 4907 | 14/14 | 4 | 16 | 18/27 15 13 13 15 17 | Chain Mail +1, 10 Arrows, Broad Sword +1, Brass Mirror | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | MAGIC MISSILE, SLEEP |
| NESSA | human magic-user | MU4 | 10964 | 18/18 | 5 | 19 | 15 16 18 14 16 13 | Bracers +4, Ring +1, Quarter Staff +1 | Bracers +4, Ring +1, Quarter Staff +1 | SLEEP, SLEEP, SLEEP, MIRROR IMAGE, MIRROR IMAGE |

Coins: platinum 1,618. Consumables: GARRET a clerical scroll (Cure Light Wounds x2), 2 potions; DURGIN 2 potions; ALWYN 1
potion; TOMAS a clerical scroll (Restoration x2). Movement: 12, 12, 9, 9, 12, 12. PARTY STRENGTH 34.

## 2026-11-29 16:14 · M4: the Library's basilisk and the spectre (2:15), City Hall · **PASS** (Player 72)

Save `p72i2/m4done` (3:0 4,12, the inn; `p2start/p72i2_m4done`); `marker.py M4 --record`: every row PASS. The 15:57 fail
fixed (rule 3): runs p72f1-p72i2 (f1-h1 plan faults), ~12 minutes of play.
- **The spectre** (needed for 0x4AC2: below): two stacks' books with SEARCH on (philosophy, map event 2 at 12-14,6-8:
  *Meditations*, a minor work; history, event 4 at 10-12,2-4: Urgund's, the histories), then the spectre at 8,2 on the
  way out: **p72i1 won but DURGIN drained 2 levels: reloaded** (the scroll kept); **p72i2 won, no drain**. 0x4A31 225.
- **City Hall:** the Library reward and three documents paid (0x4AC2 255); **the auction commission now offered**
  (0x4AB0 1).
- **XP** against 6,500 (multi 3,250): GARRET 9,640, DURGIN 4,047, ALWYN 9,479, TOMAS 9,707, FAELAR 4,291, NESSA 9,607.
  DURGIN and FAELAR have F3's XP: they train next. **Grade:** 0 flags (NESSA's HP roll written off).
- **Losses:** 1 reload (p72i1: DURGIN drained by the spectre, in a won fight).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F4 | 9640 | 45/45 | 1 | 13 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1 | Broad Sword +1, Shield +1, Banded Mail +1, Manual +12 | - |
| DURGIN | dwarf fighter/thief | F2/T3 | 4047 | 18/18 | 4 | 18 | 14 13 18 13 15 15 | 4 Arrows, Broad Sword +1, Bracers +6 | Short Bow +1, Short Bow +1, Broad Sword +1, 20 Arrows +1, Bracers +6, Long Sword +1 | - |
| ALWYN | human cleric | C4 | 9479 | 25/25 | 1 | 18 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield, Cloak +2 | Cloak +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON |
| TOMAS | human cleric | C4 | 9707 | 25/25 | 3 | 17 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON |
| FAELAR | elf fighter/magic-user | F2/MU2 | 4291 | 12/12 | 4 | 17 | 18/27 15 13 13 15 17 | Chain Mail +1, Broad Sword +1 | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | MAGIC MISSILE, SLEEP |
| NESSA | human magic-user | MU3 | 9607 | 13/13 | 5 | 19 | 15 16 18 14 16 13 | Bracers +4, Ring +1, Quarter Staff +1 | Bracers +4, Ring +1, Quarter Staff +1 | SLEEP, SLEEP, MIRROR IMAGE |

Coins: platinum 1,624, gold 254. Consumables: GARRET a clerical scroll (Cure Light Wounds x2), 2 potions; DURGIN 2
potions; ALWYN 1 potion; TOMAS a clerical scroll (Restoration x2). Movement: 12, 9, 9, 9, 12, 12. PARTY STRENGTH 30.

## 2026-11-29 15:57 · M4: the Library's basilisk (2:15) · **FAIL** (City Hall only; Player 72)

Save `p72d1/m4done` (3:0 4,12, the inn; `p2start/p72d1_m4done`); `marker.py M4 --record`: the basilisk, XP and the
grade PASS; **City Hall FAIL** (0x4AC2 0). 4 runs, p72a1-p72d1 (a1-c1 plan faults), ~8 minutes of play.
- **Found:** the basilisk at 5,4 (event 5, from 5,5 N) beaten at the first try, GARRET 44/45 the only loss (a Brass Mirror
  each, bought at 14,8 E; shields and NESSA's staff unreadied for it, readied again after); its pile: the Cloak of
  Displacement (ALWYN, not yet worn), a Restoration scroll (x2, TOMAS), 2 potions. 0x4A31 193 (bit 64).
- **Why City Hall paid nothing:** the clerk's Library reward needs **0x4A31 & 96 = 96** (ECL3 block 8, 0x9DC6-0x9DF2; our
  quests.json says the same): bit 32 is **the spectre**, which comes only at the Library's way out after a stacks'
  book (0x4A2F & 159) is taken (ECL2 block 15, 0x9A1F-0x9ADC, MON 17). The guide's tier 1 takes no stacks' book, so
  M4's row can't pass without the spectre: asked the Lead (board, 15:57).
- **XP** against 6,500 (multi 3,250): GARRET 8,859, DURGIN 3,692, ALWYN 8,698, TOMAS 8,926, FAELAR 3,936, NESSA 8,826.
  No one trains yet. **Grade:** 0 flags (NESSA's HP roll written off). **Losses:** none.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F4 | 8859 | 45/45 | 1 | 13 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1 | Broad Sword +1, Shield +1, Banded Mail +1, Manual +12 | - |
| DURGIN | dwarf fighter/thief | F2/T3 | 3692 | 18/18 | 4 | 18 | 14 13 18 13 15 15 | 4 Arrows, Broad Sword +1, Bracers +6 | Short Bow +1, Short Bow +1, Broad Sword +1, 20 Arrows +1, Bracers +6, Long Sword +1 | - |
| ALWYN | human cleric | C4 | 8698 | 25/25 | 3 | 18 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield | Cloak +2 | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON |
| TOMAS | human cleric | C4 | 8926 | 25/25 | 3 | 17 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON |
| FAELAR | elf fighter/magic-user | F2/MU2 | 3936 | 12/12 | 4 | 17 | 18/27 15 13 13 15 17 | Chain Mail +1, Broad Sword +1 | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | SLEEP, SLEEP |
| NESSA | human magic-user | MU3 | 8826 | 13/13 | 5 | 19 | 15 16 18 14 16 13 | Bracers +4, Ring +1, Quarter Staff +1 | Bracers +4, Ring +1, Quarter Staff +1 | SLEEP, SLEEP, MIRROR IMAGE |

Coins: copper 0, silver 0, electrum 0, gold 3, platinum 1226; gems 0, jewellery 0.
Consumables: GARRET: Clerical Scroll With 2 Spells (CURE LIGHT WOUNDS, CURE LIGHT WOUNDS); GARRET: Potion; GARRET: Potion; DURGIN: Potion; DURGIN: Potion; ALWYN: Potion; TOMAS: Clerical Scroll With 2 Spells (RESTORATION, RESTORATION).
Movement: GARRET 12, DURGIN 12, ALWYN 9, TOMAS 9, FAELAR 12, NESSA 12.
PARTY STRENGTH: 30 (the original's figure, GAME.OVR 0x200C).

Coins: platinum 1,226, gold 3. Consumables: GARRET a clerical scroll (Cure Light Wounds x2), 2 potions; DURGIN 2
potions; ALWYN 1 potion; TOMAS a clerical scroll (Restoration x2). Movement: 12, 12, 9, 9, 12, 12. PARTY STRENGTH 30.

## 2026-11-29 15:37 · M3: Mendor's Library (2:15): the jar and the book · **PASS** (Player 71)

Save `p71m1/m3done` (3:0 4,12, the inn; `p2start/p71m1_m3done`); `marker.py M3 --record`: every row PASS. 5 runs,
p71l1-p71m1, ~15 minutes of play. SEARCH on in 2:15 throughout (player.py).
- **Found:** the jar (0x4A2F bit 32: 3 potions) and the study's book (bit 64: the Manual, GARRET carries it unread);
  the gold foil (optional) not seen.
- **The door (8,1 S):** BASH by GARRET's 18/00 (kind-3 door: 18/91+ only, 1-2 on a d6); a failed BASH leaves the menu
  until the party steps onto another square, so `bashdoor S E 15` (new) steps off and back: it gave at try 7. No Knock
  needed.
- **XP** against 6,000 (multi 3,000): GARRET 8,264, DURGIN 3,422, ALWYN 8,103, TOMAS 8,331, FAELAR 3,666, NESSA 8,231.
  **Trained:** GARRET F4 (45 HP). **Grade:** 0 flags (NESSA's HP roll written off).
- **Losses:** 1 reload (p71l1: 3 down to lizard men the party had surprised, fought by the default COMBAT: WAIT since).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F4 | 8264 | 45/45 | 1 | 14 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1 | Broad Sword +1, Shield +1, Banded Mail +1, Manual +12 | - |
| DURGIN | dwarf fighter/thief | F2/T3 | 3422 | 18/18 | 4 | 18 | 14 13 18 13 15 15 | 4 Arrows, Broad Sword +1, Bracers +6 | Short Bow +1, Short Bow +1, Broad Sword +1, 20 Arrows +1, Bracers +6, Long Sword +1 | - |
| ALWYN | human cleric | C4 | 8103 | 25/25 | 3 | 18 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield | - | BLESS, BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON |
| TOMAS | human cleric | C4 | 8331 | 25/25 | 3 | 17 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON |
| FAELAR | elf fighter/magic-user | F2/MU2 | 3666 | 12/12 | 4 | 17 | 18/27 15 13 13 15 17 | Chain Mail +1, Broad Sword +1 | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | SLEEP, SLEEP |
| NESSA | human magic-user | MU3 | 8231 | 13/13 | 5 | 19 | 15 16 18 14 16 13 | Bracers +4, Ring +1, Quarter Staff +1 | Bracers +4, Ring +1, Quarter Staff +1 | SLEEP, SLEEP, MIRROR IMAGE |

Coins: platinum 1,222 (and a little gold, electrum). Consumables: GARRET a clerical scroll (Cure Light Wounds x2); 3
potions (GARRET, DURGIN, ALWYN). Movement: 12, 12, 9, 9, 12, 12. PARTY STRENGTH 30.

## 2026-11-29 15:22 · M2: Kuto's Well (8:29) and Norris · **PASS** (Player 71)

Save `p71k1/m2done` (3:0 4,12, the inn; `p2start/p71k1_m2done`); `marker.py M2 --record`: every row PASS. 21 runs,
p71c1-p71k1, ~1h50m of play.
- **Found:** the rug's compartment (0x4A23 31: bit 4; p71c9: Banded Mail +1, Quarter Staff +1, Bracers); Norris beaten at
  the first try (p71g4: 0x4A24 255); **the bandits' treasure** (text "YOU HAVE FOUND THE BANDIT'S TREASURE", p71g5): ECL
  8:29's event 13 at **13,1 on the catacombs' map**, open only while scratch flag 0x4A0F is 250 (Norris' win sets it,
  leaving the area clears it: p71g4 went home without it and was reloaded from `norris`); City Hall's Norris report
  (0x4AA6 255, p71g6).
- **XP** against 5,300 (multi 2,650): GARRET 7,048, DURGIN 2,918, ALWYN 6,887, TOMAS 7,115, FAELAR 3,113, NESSA 7,015.
- **Trained on the way:** FAELAR F2 (p71d1), NESSA MU3 (p71e2; learnt Mirror Image, then SCRIBEd Stinking Cloud from
  the scroll, p71f1, and Friends, p71j1), DURGIN F2 and T3, ALWYN and TOMAS C4, FAELAR MU2 (Burning Hands) (p71i3).
- **Grade:** 0 flags; NESSA's max HP 13 against the average 13.5 written off (the roll: marker.py lists it, the
  Lead may veto). The rug's Bracers to DURGIN (AC 7 -> 4), the Banded Mail +1 on GARRET, the 22 gems sold, the
  silver and copper left in the shop (movement back to 9-12).
- **Losses:** 3 (p71c4 reload, c5 wipe, c7 reload), 4 trips home by the down rule, 1 stalemate (`losses.md`).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F3 | 7048 | 33/33 | 1 | 14 | 18/00 15 16 12 16 14 | Broad Sword +1, Shield +1, Banded Mail +1 | Broad Sword +1, Shield +1, Banded Mail +1 | - |
| DURGIN | dwarf fighter/thief | F2/T3 | 2918 | 18/18 | 4 | 19 | 14 13 18 13 15 15 | 4 Arrows, Broad Sword +1, Bracers +6 | Short Bow +1, Short Bow +1, Broad Sword +1, 20 Arrows +1, Bracers +6, Long Sword +1 | - |
| ALWYN | human cleric | C4 | 6887 | 25/25 | 3 | 20 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield | - | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, SLOW POISON |
| TOMAS | human cleric | C4 | 7115 | 25/25 | 3 | 19 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON, HOLD PERSON |
| FAELAR | elf fighter/magic-user | F2/MU2 | 3113 | 12/12 | 4 | 17 | 18/27 15 13 13 15 17 | Chain Mail +1, Broad Sword +1 | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | SLEEP, SLEEP |
| NESSA | human magic-user | MU3 | 7015 | 13/13 | 5 | 19 | 15 16 18 14 16 13 | Bracers +4, Ring +1, Quarter Staff +1 | Bracers +4, Ring +1, Quarter Staff +1 | SLEEP, SLEEP, MIRROR IMAGE |

Coins: platinum 1,421. Consumables: GARRET a clerical scroll (Cure Light Wounds x2). Movement: 12, 12, 9, 9, 12, 12.
PARTY STRENGTH 25.

## 2026-11-29 13:21 · M1: the Slums (2:20) · **PASS** (Player 71)

Save `p71b1/m1sleep` (3:0 4,12, the inn; `p2start/p71b1_m1sleep`); `marker.py M1 --record` on the Lead's ruled M1
(ba9a118: the troll room's and City Hall's rows to M10, the potion man by flag, the floor 2,800): **every row PASS**.
From Player 70's `p70p1_train3` (first check: FAIL on the grade alone, its two scroll flags), fixed in town: FAELAR
SCRIBEd the Magic Missile scroll (`p71_01_scribe.plan`, p71a2: READ MAGIC in his one slot, the scroll traded from
DURGIN; p71a1 a plan fault, picks are read once a plan) and memorized SLEEP again (`p71_02_sleep.plan`, p71b1). The
Stinking Cloud and Friends scroll is kept for NESSA's MU3 (the Lead's 13:22): grade.py notes it, not a flag, while no
magic-user has a level-2 slot. ~3 minutes of play; no fights, no losses.
- **Found (by flag):** 0x4AD6, 0x4ACC, 0x4ACE, 0x4A83, 0x4A81 all 255; 0x4ABB 24. **XP** against 2,800 (multi 1,400):
  GARRET 4,298, DURGIN 1,908, ALWYN 4,298, TOMAS 4,365, FAELAR 1,921, NESSA 4,230. **Grade:** 0 flags.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F3 | 4298 | 33/33 | 2 | 15 | 18/00 15 16 12 16 14 | Banded Mail, Broad Sword +1, Shield +1 | Broad Sword +1, Shield +1 | - |
| DURGIN | dwarf fighter/thief | F1/T2 | 1908 | 13/13 | 7 | 19 | 14 13 18 13 15 15 | 10 Arrows, Leather Armor +1, Broad Sword +1 | Short Bow +1, Short Bow +1, Leather Armor +1, Broad Sword +1, 20 Arrows +1 | - |
| ALWYN | human cleric | C3 | 4298 | 19/19 | 3 | 20 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield | - | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, SLOW POISON |
| TOMAS | human cleric | C3 | 4365 | 20/20 | 3 | 19 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS, BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS, HOLD PERSON, HOLD PERSON, HOLD PERSON |
| FAELAR | elf fighter/magic-user | F1/MU1 | 1921 | 8/8 | 4 | 18 | 18/27 15 13 13 15 17 | 10 Arrows, Chain Mail +1, Broad Sword +1 | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | SLEEP |
| NESSA | human magic-user | MU2 | 4230 | 10/10 | 5 | 20 | 15 16 18 14 16 13 | Bracers +4, Ring +1, 4 Darts | Bracers +4, Ring +1 | SLEEP, SLEEP |

Coins: platinum 1,810, gold 2; gems 2. Consumables: GARRET the magic-user scroll (Stinking Cloud, Friends) and a clerical
scroll (Cure Light Wounds x2). FAELAR's book now has Magic Missile. Movement: 9, 9, 9, 9, 12, 12. PARTY STRENGTH 21.

## 2026-11-29 13:07 · M1: the Slums (2:20) · **FAIL: 3 rows wait on the Lead** (Player 70)

Save `p70o1/geared` (3:0 4,12, the inn; `p2start/p70o1_geared`; after it GARRET trained to F3, 33 HP: `p2start/p70p1_train3`, the resume point); `marker.py M1 --record` (two check-ins: `p70n1/c4done`
13:00, FAIL with the grade's 14 loadout flags; fixed in town, `p70_10_gear.plan`; again at `geared`). SEARCH on in
2:20 throughout (player.py). 33 runs, p70b1-p70o1, ~2h50m of play.
- **Found (by flag):** the treasure room 0x4AD6, the stable's leather bag 0x4ACC, the hobgoblins then the valuables
  0x4ACE, the floorboard chest 0x4A83 (behind event 15's 33 guards), the potion man's reward (0x4A81 255: the
  commission, the booth's package by OHLO, GIVE). Set fights won: events 1, 2, 6, 9, 10, 13, 14, 15; the bands until
  they stopped (0x4A80 15). **0x4ABB 24.**
- **FAIL, to the Lead (board, 10:20 and 12:14 requests):** (1) "the sack-of-grain fight" is the troll room (event 20,
  M10); (2) the potion man's text never shows on a settled screen (straight to the treasure screen): proved by 0x4A81
  255 instead; (3) City Hall's Slums report needs 0x4ABB 25: with the bands stopped at 15 and events 3 and 19 closed,
  the 25th is the trolls. Nothing else is left in the Slums for party B.
- **XP:** every floor passed (3,800; multi-class 1,900): GARRET 4,298, DURGIN 1,908, ALWYN 4,298, TOMAS 4,365, FAELAR
  1,921, NESSA 4,230. Trained twice on the way (GARRET F2, the clerics C2 then C3, NESSA MU2, DURGIN thief 2).
- **Grade:** 2 flags, written off (`p70/grade.log`): the Stinking Cloud and Friends scroll waits for NESSA's MU3 (a
  level-2 spell: SCRIBE it then, Jeremy's rule); FAELAR SCRIBEs the Magic Missile scroll at his next camp.
- **The down rule (Jeremy 11:22) in the tools from 11:25:** after a fight with a member down, the cures in hand only;
  anyone downed not over half their HP ends the trip (the plan's `tripend` leg home, the inn). Used twice (p70m2, m4:
  event 13 left NESSA, then FAELAR and NESSA, down: home). Before it, a reload at 3 down (OP_DOWNRELOAD=3).
- **Losses:** 17 losses and reloads, none five in a row at one fight (`losses.md`): 5 on the walk out of the treasure
  room at level 1 (a plan fault: no rest; fixed), event 6 twice, event 9 once, event 13 twice (a tool fault, a
  stalemate). DURGIN's first pass (p70b14) left him at 56 XP to the others' 2,003 (down at both finds): redone (p70d).

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F2 | 4298 | 23/23 | 2 | 15 | 18/00 15 16 12 16 14 | Banded Mail, Broad Sword +1, Shield +1 | Broad Sword +1, Shield +1 | - |
| DURGIN | dwarf fighter/thief | F1/T2 | 1908 | 13/13 | 7 | 19 | 14 13 18 13 15 15 | 10 Arrows, Leather Armor +1, Broad Sword +1 | Short Bow +1 x2, Leather Armor +1, Broad Sword +1, 20 Arrows +1 | - |
| ALWYN | human cleric | C3 | 4298 | 19/19 | 3 | 20 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield | - | BLESS x2, CURE LIGHT WOUNDS x2, HOLD PERSON x2, SLOW POISON |
| TOMAS | human cleric | C3 | 4365 | 20/20 | 3 | 19 | 15 13 16 14 15 15 | Banded Mail, Shield, Flail +1 | Flail +1 | BLESS x2, CURE LIGHT WOUNDS x2, HOLD PERSON x3 |
| FAELAR | elf fighter/magic-user | F1/MU1 | 1921 | 8/8 | 4 | 18 | 18/27 15 13 13 15 17 | 10 Arrows, Chain Mail +1, Broad Sword +1 | Chain Mail +1, Broad Sword +1, Short Bow +1, 20 Arrows +1 | SLEEP |
| NESSA | human magic-user | MU2 | 4230 | 10/10 | 5 | 20 | 15 16 18 14 16 13 | Bracers +4, Ring +1, 4 Darts | Bracers +4, Ring +1 | SLEEP x2 |

Coins: platinum 2,011, gold 2; gems 2. Consumables: GARRET the magic-user scroll (Stinking Cloud, Friends) and a
clerical scroll (Cure Light Wounds x2); DURGIN a magic-user scroll (Magic Missile). Movement: GARRET 9, DURGIN 9, ALWYN
9, TOMAS 9, FAELAR 12, NESSA 12. PARTY STRENGTH 20.

## 2026-11-29 10:15 · M0: the party (New Phlan) · **PASS** (Player 70)

Party B, made by keys (`create.py p70c1 plans/p70_party_b.txt --seed=70000001 --modify --begin`, 45 rolls; every key
in `logs/p70c1.log`); shopped by day, the inn, memorized (`p70a1`, one try, 3.6 minutes of play). Save
`p70a1/shopped` (3:0 4,12), copied to `p2start/p70a1_shopped`. `marker.py M0 --record`: 17 PASS, 0 FAIL.
- **MODIFY** (each Right checked on the sheet): GARRET STR 18/97 -> 18/00, HP 8 -> 12; DURGIN CON 14 -> 15, HP 5 -> 9;
  ALWYN HP 6 -> 9; TOMAS CON 14 -> 15, HP 6 -> 9; FAELAR CON 13 -> 15, HP 5 -> 8; NESSA HP 5 -> 6. Nothing else.
- Piles: none at M0. Losses: none. Floor: none. Grade: 0 flags. No hireling.

| member | race, class | level | XP | HP | AC | THAC0 | STR INT WIS DEX CON CHA | readied | magic items | spells memorized |
|---|---|---|---|---|---|---|---|---|---|---|
| GARRET | human fighter | F1 | 0 | 12/12 | 3 | 17 | 18/00 15 16 12 16 14 | Long Sword, Banded Mail, Shield | - | - |
| DURGIN | dwarf fighter/thief | F1/T1 | 0 | 9/9 | 8 | 20 | 14 13 18 13 15 15 | Long Sword, Leather Armor, 10 Arrows | - | - |
| ALWYN | human cleric | C1 | 0 | 9/9 | 3 | 20 | 16 15 16 14 15 14 | Mace, Banded Mail, Shield | - | BLESS, CURE LIGHT WOUNDS, CURE LIGHT WOUNDS |
| TOMAS | human cleric | C1 | 0 | 9/9 | 3 | 20 | 15 13 16 14 15 15 | Mace, Banded Mail, Shield | - | CURE LIGHT WOUNDS x3 |
| FAELAR | elf fighter/magic-user | F1/MU1 | 0 | 8/8 | 5 | 18 | 18/27 15 13 13 15 17 | Long Sword, Chain Mail, 10 Arrows | - | SLEEP |
| NESSA | human magic-user | MU1 | 0 | 6/6 | 10 | 20 | 15 16 18 14 16 13 | 4 Darts (20 carried) | - | SLEEP |

Coins: platinum 19 (the rest spent). Consumables: none. Movement: GARRET 9, DURGIN 12, ALWYN 9, TOMAS 9, FAELAR 9,
NESSA 12. PARTY STRENGTH 10.
