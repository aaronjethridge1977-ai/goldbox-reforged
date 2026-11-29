# The route log: the Player's check-ins

One entry per marker passed or failed (`poolrad-markers.md`, rule 3), newest first: the date and time; the marker;
PASS or FAIL; each member's XP, level and HP; the piles found and missing; the losses on the way (each in
`losses.md`); the minutes; **and a party summary** (Jeremy, 2026-11-29 09:55: one row a member with name, race and class,
level(s), XP, HP now / max, AC, THAC0, the six abilities, readied weapon and armour, magic items, spells memorized;
then the party's coins, consumables, movement and PARTY STRENGTH: `poolrad-markers.md` rule 3). Jeremy reads it to follow the run (2026-11-29 09:52).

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
