# Pool of Radiance: experience from treasure

Gold Box Guide 15, 2026-11-29, for Jeremy (08:24: "an xp chart for every hidden treasure in the game, including
estimates for treasure with random elements"). *code*: read from the game's own event scripts with `tools/ecl.py`
(every TREASURE in ECL1-8.DAX, 77 of them; Pool has no direct GIVE_EXP anywhere) and the item lists in ITEM1-8.DAX
(byte 50, the plus). Shops and the buccaneers' pass are left out. The XP rule is the original's (`scripts/combat/spoils.gd`,
GAME.OVR, checked in DOSBox on the Slums orcs and against Player 67's two City Hall rewards).

## How treasure turns into experience

- **The XP comes with finding the pile**, taken or not (Jeremy, 2026-11-29 08:17), and is split among the members
  standing (rounded down), each adding their class bonus (10% for a prime requisite of 16+, single-class).
- **Coins** at their gold value, each kind rounded down: copper / 200, silver / 20, electrum / 2, gold, platinum x 5.
  **A gem 250, a piece of jewellery 2,200**, whatever they sell for. **A magic item 400 for each plus** (byte 50):
  the Manual of Bodily Health (+12), the wands (+10, +12) and the Efreeti Bottle (+10) count by that byte too (by the
  code's rule; not yet seen in DOSBox).
- **A random item** (an item list of 128 + n: n items made from the dice, GAME.OVR 0x26F5, `treasure_maker.gd`):
  60% a weapon or armour with a d20 plus (1-14 +1, 15-19 +2, 20 +3: 1.35 on average), 40% a scroll or special item
  (+1). **Estimate: about 484 XP an item** (400 to 1,200). Rows with random items are marked `~`.
- **A fight's pile** counts the same, on top of the monsters' own worth (not in this chart).
- **City Hall's rewards are treasure finds too** (ECL3 block 8, below): report every commission as soon as it's done.

## By area

Finds and fight piles, one of each pair of alternatives; City Hall's commission rewards are separate (below).

| Area | Tier | XP from treasure (party, finds and fight piles, one of each alternative) |
|---|---|---|
| The Slums (2:20) | 1 | 19,658 |
| Kuto's Well (8:29) | 1 | 8,407 |
| Mendor's Library (2:15) | 1 | 8,000 |
| Cadorna's Textile House (4:2) | 3 | 14,899 |
| Temple of Bane (1:24) | 3 | 13,200 |
| Sokal Keep (4:21) | 3 | 3,650 |
| Valhingen Graveyard (4:10) | 4 | 82,340 |
| Kovel Mansion (3:14) | 4 | 22,825 |
| Nomad camp (7:17) | 5 | 26,300 |
| Kobold caves (8:13) | 5 | 18,118 |
| Wilderness (8:27) | 5 | 12,373 |
| Wilderness (6:25) | 5 | 5,159 |
| Ruined castle (8:16) | 5 | 3,450 |
| The pyramid (7:23) | 5 | 1,912 |
| Valjevo Castle (5:5) | 6 | 4,200 |
| Valjevo Castle (5:6) | 6 | 2,421 |
| Valjevo Castle (5:3) | 6 | 1,711 |
| City Hall (3:8) | - | 2,000 |
| **All** | | **250,623** |

**For the route** (poolrad.md section 2): tier 1's three places hold about **36,000** (the Slums, Kuto's Well, the
Library): about 5,100 a member for seven, tier 2's entry line from treasure alone, before any band. The graveyard
(82,000) is the biggest single place, then the nomads, Kovel Mansion and the Slums.

## City Hall's rewards (the party's XP for each report)

From the clerk's four tables (ECL3 block 8, 0xB5ED-0xB649, by report 0x4AA6 + n; poolrad.md Inbox). Before items:

| Report | XP | Report | XP |
|---|---|---|---|
| The graveyard (+ its sword and 4 Restoration scrolls: list 51, +2,000) | 58,750 | The kobolds | 6,250 |
| The river | 34,250 | The nomads | 5,900 |
| Stojanow Gate | 22,000 | Cadorna's family treasure | 5,000 |
| The Bivant heir | 17,250 | The Slums | 2,700 |
| The lizardmen | 14,800 | The five old-Phlan books | 2,500 |
| Cadorna's message to the Zhentil outpost | 12,750 | Norris; the auction; the Library, Podol, the Textile House clearings | 1,250 each |
| Sokal Keep | 7,850 | Kovel Mansion | 1,150 |
| Valjevo (the end) | 270,000 | The Temple of Bane; the traitor Cadorna | none |

All the commissions before Valjevo: **199,400** (the graveyard's items in); with the treasure above, about **448,023** for the party before
Valjevo, about 64,003 a member for seven (Jeremy's single-class run ended at about 82,000 each, with the monsters).

## Every treasure

**SEARCH on:** 15 finds show only while the party searches as it steps there (the script tests 0x6DCA = 1: a
search-mode walk; the Library's jar and book by Player 58, *seen*); marked below. Walking past with SEARCH off finds
nothing and the XP is lost until the party comes back searching (Gold Box Guide 15, 2026-11-29: party A missed the
Slums' three).

"Tier" is the area's first tier on the route (poolrad.md section 2; the Library's basilisk, A591, is tier 2, the Slums' troll room tier 2). The script address is in the area's ECL block (`tools/ecl.py dis ECL<n>.DAX <block>`); "what the game says" is the
last text before it, to find it in play. Variable piles (the clerk's, the Temple's altar, the ruined castle's pool) are
set by the script at the time.

| Tier | Area | Script | Kind | What the game says | In the pile | XP (party) | Note |
|---|---|---|---|---|---|---|---|
| 1 | Mendor's Library (2:15) | A591 | fight pile | SUDDENLY, YOU SPOT A DULL BROWN REPTILIAN MONSTER WHICH IS JUST COMING… | Clerical Scroll With 2 Spell +1, Cloak +2, Potion +1, Potion +1 | 2,000 |  |
| 1 | Mendor's Library (2:15) | A647 | find (**SEARCH on**) | YOU SEE A JAR UNDER THE FLOORBOARDS. | Potion +1, Potion +1, Potion +1 | 1,200 |  |
| 1 | Mendor's Library (2:15) | AB80 | find (**SEARCH on**) | BURIED AMID ALL THE TRASH YOU SEE A BOOK. | Manual +12 | 4,800 |  |
| 1 | Mendor's Library (2:15) | AC5A | find | AMID THE TRASH YOU FIND A BOX WHICH CONTAINS GOLD FOIL. | 3 Sheet(s) OF Gold | 0 |  |
| 1 | The Slums (2:20) | A390 | find | THE MAN TAKES THE POTION AND GULPS IT GREEDILY.  AS YOU WATCH, HE SEEM… | 150 pp; 1 jewels; 1 random item | ~3,434 |  |
| 1 | The Slums (2:20) | A4AC | find (**SEARCH on**) | YOU FIND A LONG LEATHER BAG.  WILL YOU OPEN IT? | 100 gp; 2 gems; Short Bow +1, 20 Arrow(s) +1 | 1,400 |  |
| 1 | The Slums (2:20) | A75A | find | YOU EASILY MURDER THE OLD WOMAN.  EXCEPT FOR A FEW COPPER PIECES YOU F… | 3 cp | 0 |  |
| 1 | The Slums (2:20) | AABC | find (**SEARCH on**) | YOU FIND A LARGE NUMBER OF VALUABLES. | 500 gp; 50 pp; Short Bow +1, Ring +1 | 1,550 |  |
| 1 | The Slums (2:20) | AB2F | find | YOU HAVE STUMBLED INTO A TREASURE ROOM. | 1,000 ep; 92 gp; 50 pp; 4 gems; 2 jewels; Short Bow +1, 20 Arrow(s) +1 | 7,042 |  |
| 1 | The Slums (2:20) | AD03 | find (**SEARCH on**) | YOU FIND A LOOSE FLOORBOARD.  PRYING IT UP, YOU FIND A CHEST HIDDEN BE… | 200 pp; 2 gems; Magic User Scroll With 1 Spe +1, Shield +1 | 2,300 |  |
| 1 | The Slums (2:20) | B0FB | fight pile | SOME MONSTERS ARE TOSSING A SACK OF GRAIN. WHEN THE SACK BREAKS THEY W… | 30 gp; 50 pp; 1 jewels; 3 random items | ~3,932 |  |
| 1 | Kuto's Well (8:29) | 9FE8 | find | YOU GRAB THE LOOT. | 2,300 sp; 92 gp; 20 gems | 5,207 |  |
| 1 | Kuto's Well (8:29) | AC5C | find (**SEARCH on**) | BENEATH A RUG YOU FIND A COMPARTMENT CONTAINING ARMS AND ARMOR.  DO YO… | Bracers +6, Quarter Staff +1, Banded Mail +1 | 3,200 |  |
| 2 | Podol Plaza (1:18) | B15D | fight pile | MANY CREATURES HAVE GATHERED. THE ROBED ORC STANDS AND CALLS OUT,'FIRS… | 6 Leather Holy Symbol | 0 |  |
| 2 | Podol Plaza (1:18) | B18F | fight pile |  | 6 Leather Holy Symbol | 0 |  |
| 3 | Temple of Bane (1:24) | 9D29 | find (**SEARCH on**) | UNDERNEATH A BROKEN TABLE YOU FIND A CRUSHED SKELETON.  IT HAS SOME JE… | 3 jewels | 6,600 |  |
| 3 | Temple of Bane (1:24) | 9EED | find (**SEARCH on**) | ADMIST THE BODIES YOU FIND SOME JEWELRY.  WILL YOU TAKE IT? | 3 jewels | 6,600 |  |
| 3 | Temple of Bane (1:24) | AA34 | find | THE REMAINS OF AN EVIL ALTAR ARE NEARBY. | items: variable | variable |  |
| 3 | Temple of Bane (1:24) | B074 | fight pile | . | 6 Leather Holy Symbol | 0 |  |
| 3 | Cadorna's Textile House (4:2) | A705 | fight pile | ATOP A SMALL BONE ALTAR, STANDS AN ANCIENT, HOBGOBLIN. SHE SCREAMS 'I … | 100 cp; 20 sp; 30 ep; 40 gp; 8 pp; Magic User Scroll +1, Magic User Scroll +1, Scale Armor, Stone Statuette, Quarter Staff, Potion +1, Brass Key, Necklace | 1,296 |  |
| 3 | Cadorna's Textile House (4:2) | A9BC | find | YOU FIND AN IRON BOX, ACROSS THE LOCK IS THE SEAL OF THE FAMILY OF CAD… | 450 cp; 20 sp; 400 pp; 8 gems; 4 jewels; Gauntlets of Ogre Power +2, Gold Banded Wand, Jewel Studded Bowl, Jewelled Dragon Statuette, Ring | 13,603 |  |
| 3 | Cadorna's Textile House (4:2) | AEF4 | find | 'WE CAN DUPLICATE THE SEAL ON THAT CHEST -- FOR HALF THE TREASURE -- N… | 200 pp; 4 gems; 2 jewels; Gauntlets of Ogre Power +2, Gold Banded Wand, Jewel Studded Bowl, Jewelled Dragon Statuette, Ring | 7,200 | or A9BC: Restal's guild opens the box for half |
| 3 | Sokal Keep (4:21) | A19A | find (**SEARCH on**) | DO YOU TAKE IT? | Hammer +1 | 400 |  |
| 3 | Sokal Keep (4:21) | A597 | find | DO YOU TAKE THE GEMS? | 5 gems | 1,250 |  |
| 3 | Sokal Keep (4:21) | A937 | find | DO YOU TAKE IT? | Mace +2, Chain Mail +1, Long Sword +1, Shield +1 | 2,000 |  |
| 4 | Kovel Mansion (3:14) | 9D54 | find | PILED HERE IS VARIOUS LOOT.  THERE IS A WIDE VARIETY OF NICK NACKS FRO… | Electrum Decanter, Silver Scarab, Incense, Silver Mirror, Leather Armor +4, Short Sword +2 | 2,400 |  |
| 4 | Kovel Mansion (3:14) | A12C | find | INSIDE THE CABINET YOU FIND FIFTEEN SACKS FILLED WITH SILVER PIECES. | 1,500 sp | 75 |  |
| 4 | Kovel Mansion (3:14) | A1B3 | find | INSIDE THE CABINET YOU FIND EIGHTEEN SACKS FILLED WITH GOLD PIECES. | 1,800 gp | 1,800 |  |
| 4 | Kovel Mansion (3:14) | A2DA | find | YOU SEE A WIDE COLLECTION OF RUGS AND TAPESTRIES.  TWO OF THEM LOOK EX… | 2 Fine Tapestry, 26 Huge Tapestry | 0 |  |
| 4 | Kovel Mansion (3:14) | A3C3 | find | YOU FIND A WIDE VARIETY OF SCROLLS IN SCROLL CASES. | Magic User Scroll +1, Magic User Scroll +1, Scale Armor, Stone Statuette, Clerical Scroll +2, Clerical Scroll +2, Magic User Scroll +2, Magic User Scroll +2 | 4,000 |  |
| 4 | Kovel Mansion (3:14) | A586 | find | YOU FIND A POUCH OF SMALL GEMS. | 12 gems | 3,000 |  |
| 4 | Kovel Mansion (3:14) | A6A6 | find | INSIDE THE CASKET IS A VARIETY OF GOLD CHAINS, PENDANTS AND JEWELRY. | 1 jewels | 2,200 |  |
| 4 | Kovel Mansion (3:14) | A77A | find | INSIDE THE CASKET ARE SOME BEAUTIFUL GEMS. | 3 gems | 750 |  |
| 4 | Kovel Mansion (3:14) | A850 | find | THE CASKET IS FILLED WITH TINY PEARLS! | 20 gems | 5,000 |  |
| 4 | Kovel Mansion (3:14) | A9B3 | find | INSIDE THIS ROOM YOU FIND A LARGE PILE OF WEAPONS AND SHIELDS.  THEY A… | Broad Sword, Chain Mail +1, Shield +2, Short Sword +1, Scimitar +1, Morning Star +1, Hammer +1, Dagger +1, Dagger +1 | 3,600 |  |
| 4 | Kovel Mansion (3:14) | AB32 | fight pile | AS YOU NEAR THE PILE OF WEAPONS AN AWFUL SMELLING CLOUD OF GAS FORMS. … | Broad Sword, Chain Mail +1, Shield +2, Short Sword +1, Scimitar +1, Morning Star +1, Hammer +1, Dagger +1, Dagger +1 | 3,600 | or A9B3: the same pile, gas trap set off |
| 4 | Valhingen Graveyard (4:10) | 9EA6 | find (**SEARCH on**) | YOU FIND A MARBLE CHEST.  OPEN IT? | 28 sp; 69 gp; 10 gems; 12 jewels; Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1 | 30,570 |  |
| 4 | Valhingen Graveyard (4:10) | A08C | find | VARIOUS OBJECTS ARE SCATTERED ABOUT. WILL YOU PICK THEM UP? | 290 sp; 110 gp; Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Wand +12, Potion +1 | 6,124 |  |
| 4 | Valhingen Graveyard (4:10) | A3D2 | find | IN THE CRYPT LIES THE FULLY-EQUIPPED BODY OF A MIGHTY WARRIOR.  DO YOU… | Clerical Scroll +1, Sling +2, Hammer +3, Potion +1, Magic User Scroll With 3 Spe +2 | 3,600 |  |
| 4 | Valhingen Graveyard (4:10) | A5E3 | fight pile |  | 2,000 gp; 555 pp; 3 jewels | 11,375 |  |
| 4 | Valhingen Graveyard (4:10) | A7E1 | fight pile |  | 1,111 gp; 542 pp; 13 gems | 7,071 |  |
| 4 | Valhingen Graveyard (4:10) | AAFE | fight pile |  | 2,000 gp; 555 pp; 3 jewels | 11,375 | the other variant of A5E3 |
| 4 | Valhingen Graveyard (4:10) | AD17 | find | FROM THE MAGICALLY-LIT TOMB OF A BRAVE KNIGHT, A BODY RISES FROM ITS R… | Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Shield +1, Ring +3, Long Sword +2, Plate Mail +2 | 4,800 |  |
| 4 | Valhingen Graveyard (4:10) | B360 | find (**SEARCH on**) | YOU FIND THE VAMPIRE'S TREASURE TROVE.  DO YOU TAKE IT? | 9,000 gp; 12 gems; Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Shield +1, Clerical Scroll of Restoring +1, 3 Potion +1, Wand +10 | 18,800 |  |
| 5 | Wilderness (6:25) (6:25) | A7AA | find | THE REMAINS OF SEVERAL OF THE ANHKHEG'S VICTIM.  ADMIST THE DEBRIS IS … | 5,000 cp; 2,000 sp; 500 ep; 1 gems | 625 |  |
| 5 | Wilderness (6:25) (6:25) | AAA4 | fight pile | YOU ENTER A CAVE ROOM WITH FOUR THRI-KREEN WARRIORS IN IT.  ON THE FLO… | 2,000 sp; 1,000 gp; 3 gems; 1 jewels; 1 random item | ~4,534 |  |
| 5 | Nomad camp (7:17) | A193 | fight pile | THE HEROIC DEATHS OF THOSE YOU HAVE JUST BATTLED HAS BOUGHT TIME FOR T… | 5,000 gp | 5,000 |  |
| 5 | Nomad camp (7:17) | B2D4 | find | WITHIN TEN MINUTES THE KOBOLDS BREAK, HALF THEIR NUMBER DEAD. THE CHIE… | 500 gp | 500 |  |
| 5 | Nomad camp (7:17) | B355 | fight pile | 'THEN LET US DO IT!' | 3,000 gp | 3,000 |  |
| 5 | Nomad camp (7:17) | B429 | find | THE SHAMAN WALKS UP TO YOU. 'YOU FOUGHT AS THE HEROES OF LEGEND. A REW… | 5,000 gp; Wand +10, Two-Handed Sword +2 | 9,800 |  |
| 5 | Nomad camp (7:17) | B69A | fight pile | JUST AS YOU THINK YOURSELVES FREE OF DANGER, THE HEADMAN, HIS SHAMAN A… | 8,000 gp | 8,000 |  |
| 5 | The pyramid (7:23) | A3CF | find (**SEARCH on**) | HOWEVER, HIDDEN AMIDST ALL THIS JUNK YOU FIND SOME TREASURE. | 1,200 sp; 400 gp; 3 random items | ~1,912 |  |
| 5 | Kobold caves (8:13) | A681 | find | 'FOOLS, SUMMON ME ONLY WHEN A VAMPIRE IS NEAR OR FACE MY WRATH.' HE RE… | Efreeti Bottle +10 | 4,000 |  |
| 5 | Kobold caves (8:13) | AD3A | find | AMONGST A NEST OF LOGS YOU FIND SOME TREASURE. | 1,000 sp; 500 ep; 1,000 gp; 2 gems; 2 jewels; 2 random items | ~7,168 | the wyvern's nest (14,6), only after the wyvern fight (0x4A8E = 1); journal entry 28 (the kobold barracks' wall map at 2,3 and 3,3) most likely points here |
| 5 | Kobold caves (8:13) | AD9A | find | STREWN ACROSS THE FLOOR IS THE ACCUMULATED WEALTH OF THE KOBOLD COMMUN… | 50,000 cp; 6 gems; 2 jewels; Magic User Scroll +1, Magic User Scroll +1, 25 Dust Covered Boots, 5 Rotting Leather Saddle, Silver Brooch, 6 Fungus Covered Tapestry, Silver Mirror, 3 Copper Brazier, 6 Rotting Rug, 50 Chain(s) OF Bone | 6,950 |  |
| 5 | Ruined castle (8:16) | 9EED | find (**SEARCH on**) | YOU FIND SOME TREASURE! | 1,000 gp; 1 gems; 1 jewels | 3,450 |  |
| 5 | Ruined castle (8:16) | ADA8 | find | YOU FIND SOME TREASURE. | 1,000 sp; 1,000 gp; 1 gems; items: variable | variable |  |
| 5 | Wilderness (8:27) (8:27) | A39E | find | YOU HAVE FOUND THE WYVERN'S TREASURE! | 5,000 cp; 6,000 sp; 2,000 ep; 1,000 gp; 3 gems; 3 jewels; 1 random item | ~10,159 |  |
| 5 | Wilderness (8:27) (8:27) | A5EC | find | YOU HAVE FOUND SOME TREASURE. | 6,000 cp; 4,000 sp; 3,000 ep; 1 random item | ~2,214 |  |
| 6 | Valjevo Castle (5:3) | A4A2 | find (**SEARCH on**) | UNDER A LOOSE STONE YOU FIND SOME TREASURE. | 200 gp; Potion +1 | 600 |  |
| 6 | Valjevo Castle (5:3) | A73B | fight pile | AS YOU SNEAK TOWARD THEM A LOOSE BOARD CREAKS. THE GIANTS GET TO THEIR… | 300 gp | 300 |  |
| 6 | Valjevo Castle (5:3) | A885 | find (**SEARCH on**) | YOU FIND SOME TREASURE. | 11 gp | 11 |  |
| 6 | Valjevo Castle (5:3) | AFC2 | find | TRY AGAIN? | Long Sword +2 | 800 |  |
| 6 | Valjevo Castle (5:5) | AAD2 | find | HE RUNS OUT OF THE HALL. THERE IS TREASURE ALL ABOUT. | 8 gems; 1 jewels | 4,200 |  |
| 6 | Valjevo Castle (5:5) | ABD0 | fight pile | THEN FEEL MY WRATH! | 8 gems; 1 jewels | 4,200 | or AAD2: the same treasure, fought for |
| 6 | Valjevo Castle (5:6) | A2A6 | fight pile | PILED UP OUT OF THE WAY ARE AN ASSORTMENT OF WEAPONS AND ARMOR. | 20 gp | 20 |  |
| 6 | Valjevo Castle (5:6) | A7BA | find | NEAR IT IS THE OFFERING BOX WITH SOME CHANGE IN IT. | 37 sp | 1 |  |
| 6 | Valjevo Castle (5:6) | A86A | find | BEHIND THE ALTER ARE TWO CROSSED SWORDS. DO YOU TAKE THEM? | Long Sword +3, Long Sword +3 | 2,400 |  |
| - | City Hall (3:8) | A780 | find | 'EXCELLENT.' | Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Clerical Scroll With 2 Spell +1, Two-Handed Sword +1 +3 vs. U +1 | 2,000 |  |
