# Pool of Radiance: the hunting list (random bands)

Gold Box Guide 15, 2026-11-29, for Jeremy (08:35: "scour the enemies in the game and see if any random (wandering) monster groups have enough loot to make them worth fighting ... a hunting list ... a chart for every random encounter"). *code*: the band generators in the game's event scripts (ECL1-8.DAX, `tools/ecl.py`), each monster's record (MON<n>CHA.DAX: worth 0xBA x HP + 0xB8, coins and gems 0x88) and items (MON<n>ITM.DAX, the plus), by the original's XP rule (`scripts/combat/spoils.gd`; poolrad-treasure-xp.md).

## The short answer

- **Loot almost never makes a band worth it.** Of every monster the band generators can field, only four carry anything that counts: **quicklings** (2 gems: 500 XP each), **centaurs** (6 gp + 2 gems: 506), **thri-kreen** (3 gems: 750) and **driders** (7 pp + 3 gems: 785). Everything else carries a few coins (kobolds 16 copper: nothing) and plain gear (no plus: no XP).
- **Some bands are worth it for the monsters themselves:** the giant mantis (2,120 each), driders (1,163 + 785), thri-kreen (1,064 + 750), wyverns (1,345), phase spiders (910), trolls (813), minotaurs (664), the graveyard's wights (655, they drain). Those are also the dangerous ones.
- **Compare with treasure** (poolrad-treasure-xp.md): one piece of jewellery is 2,200; a +1 item 400. Hunting is the fallback for a small gap, as Jeremy set (2026-11-29 08:17).

## How a band is made

- **Its size grows with the party.** Every generator reads PARTY_STRENGTH: for each member (4 x cleric level + HP + 5 x AC better than 0 + 5 x to-hit bonus + 8 x magic-user level) / 10, summed (`ecl_vm.gd party_strength`; the original's, checked by main chat 82: Player 36's party was 50). About 20-30 for a new party, 40-60 mid-game, 70+ near the end.
- **The wilderness bands** (6:25, 7:26, 8:27; the same code in each): a die picks the type (the chance below); the count is strength / the type's divisor, then cut to a third (2 in 6), a half (3 in 6) or kept (1 in 6): **on average about half of strength / divisor**; for some types one leader for every N in the count. Fleeing or parleying is offered first (the encounter menu).
- **The city's bands** (the Slums, Podol, the Temple of Bane, Kuto's Well, Sokal Keep, the graveyard): each area's own code, also sized by strength (Kuto's Well: strength / 2, 3 or 4 by type); they **run out** (Kuto's Well's top about ten, then none: Player 68, *code*).

## The western band (6:25: the grasslands, Zhentil Keep's side)

| Band | Chance | Monster (each: its XP + loot XP) | Divisor | Leaders | Average count at strength 30 / 50 / 80 | Average band XP at 30 / 50 / 80 |
|---|---|---|---|---|---|---|
| Giant mantis | 5% | Giant Mantis (2120 + 0) | 10 | - | 2 / 3 / 4 | 3,357 / 5,594 / 8,951 |
| Thri-kreen | 10% | Thri-Kreen (1064 + 750) | 10 | - | 2 / 3 / 4 | 2,872 / 4,787 / 7,659 |
| Quicklings | 10% | Quicklings (221 + 500) | 4 | - | 4 / 6 / 11 | 2,664 / 4,566 / 7,611 |
| Centaurs | 10% | Centaur (165 + 506) | 4 | - | 4 / 6 / 11 | 2,479 / 4,250 / 7,083 |
| Tigers | 15% | Tiger (453 + 0) | 6 | - | 3 / 4 / 7 | 1,195 / 1,913 / 3,108 |
| Ankheg | 5% | Ahnkheg (430 + 0) | 8 | - | 2 / 3 / 5 | 681 / 1,362 / 2,269 |
| Wild boars | 15% | Wild Boar (157 + 0) | 4 | - | 4 / 6 / 11 | 580 / 994 / 1,657 |
| Giant snakes | 10% | Giant Snake (260 + 0) | 8 | - | 2 / 3 / 5 | 412 / 823 / 1,372 |
| Soldiers | 10% | Corporal (46 + 0) | 2 | 1 per 10 | 8 / 13 / 21 | 388 / 656 / 1,068 |
| Thieves | 5% | 1St Lvl Thief (14 + 0); leader 6Th Lvl Thief (449 + 6) | 2 | 1 per 40 | 8 / 13 / 21 | 111 / 185 / 536 |

## The central band (7:26: around Phlan, the nomads' side)

| Band | Chance | Monster (each: its XP + loot XP) | Divisor | Leaders | Average count at strength 30 / 50 / 80 | Average band XP at 30 / 50 / 80 |
|---|---|---|---|---|---|---|
| Driders | 5% | Drider (1163 + 785) | 7 | - | 2 / 4 / 6 | 4,112 / 7,197 / 11,309 |
| Displacer beasts | 11% | Displacer Beast (~475 + 0) | 6 | - | 3 / 4 / 7 | 1,253 / 2,006 / 3,259 |
| Lizard men | 16% | Lizardman (98 + 0) | 3 | - | 5 / 8 / 14 | 517 / 828 / 1,345 |
| Stirges | 16% | Stirge (46 + 0) | 2 | - | 8 / 13 / 21 | 364 / 607 / 971 |
| Nomads | 11% | Nomad (16 + 0); leader Aides (89 + 0) | 1 | 1 per 30 | 16 / 26 / 42 | 300 / 469 / 770 |
| Merchants | 11% | Merchant (16 + 0); leader Aides (89 + 0) | 1 | 1 per 30 | 16 / 26 / 42 | 300 / 469 / 770 |
| Bandits | 5% | Bandit (16 + 0); leader Aides (89 + 0) | 2 | 1 per 20 | 8 / 13 / 21 | 127 / 258 / 432 |
| Kobolds | 22% | Kobold (8 + 0); leader Kobold Leader (16 + 0) | 1 | 1 per 40 | 16 / 26 / 42 | 127 / 220 / 355 |

## The eastern band (8:27: Lake Kuto, the kobold and lizard man country)

| Band | Chance | Monster (each: its XP + loot XP) | Divisor | Leaders | Average count at strength 30 / 50 / 80 | Average band XP at 30 / 50 / 80 |
|---|---|---|---|---|---|---|
| Wyverns | 5% | Wyvern (1345 + 0) | 8 | - | 2 / 3 / 5 | 2,130 / 4,259 / 7,099 |
| Phase spiders | 5% | Phase Spider (910 + 0) | 6 | - | 3 / 4 / 7 | 2,401 / 3,842 / 6,244 |
| Trolls | 10% | Troll (813 + 0) | 7 | - | 2 / 4 / 6 | 1,716 / 3,004 / 4,720 |
| Minotaurs | 10% | Minotaur (664 + 0) | 7 | - | 2 / 4 / 6 | 1,402 / 2,453 / 3,855 |
| Hippogriffs | 10% | Hippogriff (132 + 0) | 4 | - | 4 / 6 / 11 | 488 / 836 / 1,393 |
| Lizard men | 15% | Lizardman (98 + 0) | 3 | - | 5 / 8 / 14 | 517 / 828 / 1,345 |
| Gnolls | 15% | Gnoll (48 + 14) | 2 | - | 8 / 13 / 21 | 491 / 818 / 1,309 |
| Giant lizards | 10% | Giant Lizard (124 + 0) | 4 | - | 4 / 6 / 11 | 458 / 785 / 1,309 |
| Kobolds | 20% | Kobold (8 + 0) | 1 | 1 per 40 | 16 / 26 / 42 | 127 / 215 / 346 |

## The city's and the dungeons' bands

Each area writes its own generator (the band types below are read from its tables); the sizes scale with strength too. Loot XP is per monster.

| Area | Monsters (XP + loot XP each) | What to know |
|---|---|---|
| The Slums (2:20) | Kobold 8 + 0; Goblin Guard 15 + 0; Orc 15 + 1; Hobgoblin ~20 + 7 | kobolds, goblins or orcs (a d3), a hobgoblin or a bugbear leading the bigger ones; sized by strength; parley or pay first. **None worth hunting:** a 20-figure band is about 300 XP. |
| Podol Plaza (1:18) | Goblin Guard 15 + 0; Orc 15 + 1; Hobgoblin ~20 + 7; Ogre 195 + 5; Ogre Leader 481 + 7 | goblins, orcs, hobgoblins, ogres with an ogre leader; sized by strength. Ogres (195) and the ogre leader (481) are the only worth; no loot. |
| The Temple of Bane (1:24) | Goblin Guard 15 + 0; Orc 15 + 1; Hobgoblin ~20 + 7; Ogre 195 + 5 | the same mix as Podol, and orcs when resting (10). Ogres only. |
| Kuto's Well (8:29) | Kobold 8 + 0; Lizardman 98 + 0; Gnoll 48 + 14 | kobolds, lizard men or gnolls: strength / 2, 3 or 4 (with 3 kobold leaders on one type); about ten bands, then none (Player 68). Lizard men 98 each, gnolls 48 + 14. |
| Sokal Keep (4:21) | Orc 15 + 1; Orc Leader 44 + 10; Hobgoblin ~20 + 7; Skeleton 19 + 0; Zombie 40 + 0; Poisonous Frog 39 + 0; Huge Scorpion 190 + 0 | orcs, hobgoblins, skeletons, zombies, frogs, scorpions (by where the party is). Scorpions (190) at most; no loot. |
| Valhingen Graveyard (4:10) | Wight 655 + 0; Skeleton 19 + 0; Zombie 40 + 0 | skeletons, zombies and wights; packs of ghouls; juju zombies and mummies in the later rounds. **Wights 655 each but they drain levels** (poolrad.md section 3): not a hunting ground below the caps. |
| (the graveyard, more) | Juju Zombie 206 + 0; Ghoul 85 + 0; Mummy 1414 + 0 | |

## The hunting list (for a small gap; Jeremy 08:17)

1. **Treasure first** (poolrad-treasure-xp.md) and every commission reported; hunt only to close a small gap.
2. **Early (strength 20-35): the central band (7:26) by Phlan.** Most of its bands are cheap and safe (kobolds, nomads, merchants, stirges, lizard men: 300-800 a band), and 1 in 9 is displacer beasts (~1,250). The city's bands are smaller still and run out.
3. **Mid (strength 40-60): the western band (6:25) is the richest in loot:** thri-kreen (paralysis), quicklings and centaurs each carry gems (4,000-4,800 a band at 50); tigers ~1,900. A giant mantis band (5%) is ~5,600 but each mantis is 55 HP.
4. **Late (strength 60+): the eastern band (8:27):** wyverns, phase spiders, trolls and minotaurs, 2,500-4,300 a band at 50, nothing in loot; trolls need fire or a member on the square, wyverns poison.
5. **The driders** (central band, 5%) are the single best band at every strength (~7,200 at 50: their own worth plus 7 pp and 3 gems each), and among the deadliest (casters).
6. **Parley or flee from the cheap bands** (kobolds, nomads, merchants, bandits, soldiers, thieves: under ~500 at 50): they cost spells and HP for little.

**Caveats:** a monster's worth uses its record's HP; in a fight its HP is rolled, so each figure varies (the displacer beast's and the hobgoblin's records hold 0: their value is the flat part, marked ~). Averages are by the original's size rule; one 6:25 slot (5%) wasn't traced. The city bands' exact size rules aren't charted.
