# Curse of the Azure Bonds: the experience route

Combat Chat 89, 2026-12-02, for the Player and Jeremy (Jeremy's decision, ideas Decisions 2026-12-02 11:50: Curse's
experience route, built the way `poolrad-xp-route.md` was). The order is curse.md 2a's: **Tilverton, Hap, Yulash,
Zhentil Keep, Myth Drannor.** Party A is at Tilverton after the royal guards (Player 91, `p2start/p91b6_t7_wave1`), so
Tilverton's end comes first. Numbers are read from the game's own files (every script block of ECL1-6.DAX, the maps in
GEO2-6.DAX, the monster records MON1-6CHA/ITM.DAX, the item lists ITEM1-6.DAX) by the lab's
`combat89/xp/cxp.py` (over `tools/ecl.py`); the rules from Talonius' Curse rebuild v1.3, read only, nothing copied.
Tags: *code* (the game's data or the rebuild), *book* (the Cluebook, as curse.md section 2 has it), *seen* (DOSBox or
a save), *players*. **open** = not known; nothing is guessed.

## The rules (Curse's code)

1. **XP comes from fights and treasure piles only.** *code*: Curse's script engine has no GIVE EXPERIENCE command (its
   dispatch has none; no script uses one) and no City Hall: there are no commission rewards. A pile counts when its
   treasure screen comes up (the same routine as a fight's spoils).
2. **A pile's XP** = copper / 200 + silver / 20 + electrum / 2 + gold + platinum x 5 + **250 a gem + 2,200 a piece of
   jewellery + 400 for each plus** of its items (cursed minuses count nothing). *code* (the post-fight routine), as Pool.
   A random item (a TREASURE item operand of 128 + n) is estimated at ~470 (rows marked `~`).
3. **A fight's XP** = for each monster that fell: its record's award + its per-HP award x its HP, **plus its coins and
   400 for each plus of the items it carries** (unless the script forbids combat items: not checked fight by fight,
   **open**). The chart uses each record's HP (an estimate: HP is rolled). **Carried gear makes drow and Zhentil fights
   rich:** a dark elf fighter is 453 + 500 (coins) + 2,400 (its +3 sword and chain) = 3,353; a Zhentil fighter 2,375.
4. **The split:** the total over the members standing (not the animated), rounded down; a single-class member with
   its prime requisite at 16+ gets +10%; a multi-class gets half (three classes: a third). *code* + **seen**: Player 91's
   two royal-guard fights (5 x ROYAL GUARD, 169 each = 845; / 6 = 140) gave GARRET, ALWYN, TOMAS and NESSA +154 each
   (140 + 10%) and DURGIN and FAELAR +70 each, twice (the save before and after: +308 and +140).
5. **Training: one level a training, and the XP past one short of the level after next is cut at the hall** (not when
   earned). *code* (the training menu) + *seen* (Player 90). A multi-class trains **one class a training**, the class
   whose next level costs most among those it qualifies for (*code*), and **the other class needs another visit**
   (*seen*, Player 90: FAELAR fighter 7 on one visit, "RETURN AGAIN WHEN YOU ARE READY", magic-user 7 on the next).
   1,000 gp a level (*code*).
6. **So:** XP is lost only when a member passes **two** thresholds with no hall between. At party A's levels the
   thresholds are far apart (cleric 8 110,001, 9 225,001; fighter 9 250,001; magic-user 8 90,001, 9 135,001, 10
   250,001; thief 8 70,001, 9 110,001, 10 160,001; the book's tables, the same in the code): **train at every hall
   on the way, and visit twice for a multi-class that qualifies in both classes.**

## The halls (where training is open)

*code*: the scripts that open the training menu (the training mask set to every class).
- **Tilverton** (ECL2.1, 5,2, "DO YOU WANT TO TRAIN?"): closed after the coach (party A is past it).
- **The Thieves' Guild's secret hall, in the sewers' hidden chambers** (ECL2.3, event 14: the squares x 13-15,
  y 6-15; "WELCOME TO THE SECRET TRAINING HALL OF THE GUILD"). The only hall before the hideout; **after the hideout
  the party is banished from Cormyr** (*book*) and can't come back to it.
- **The overland towns with HALL on their menu** (ECL1.80 and 1.81: INN, STORE, HALL, TEMPLE, BAR): by the towns'
  numbers in the scripts' name tables, **Shadowdale, Ashabenford, Voonlar, Teshwave, Essembra, Hillsfar** (the west
  half) and **Dagger Falls, Voonlar, Phlan, Hillsfar and one Yulash entry** (the east half). *code*, not seen: the
  Player checks the first. Towns with INN, STORE, BAR only: Dagger Falls (one entry) and Teshwave (one entry).
- **No hall** in Hap's village (ECL5.49), Yulash's city (3.16), Zhentil Keep (4.32), the dungeons or Myth Drannor
  (*code*: no training in those scripts).
- Which overland town is next to which part (the travel menus' places) is **open**: the scripts list the menus
  (e.g. "ASHABENFORD, ESSEMBRA, HILLSFAR" and "ASHABENFORD, ESSEMBRA, HILLSFAR, MYTH DRANNOR") but not yet which
  town shows each; the Cluebook's Dalelands map or the Player's first trip answers it.

## The route

XP per member = the party's total / 6 (party A has no NPC now), before the 10% bonus; a multi-class gets half.
"Set fights" are placed fights a party on this route meets (alternatives and the fights the Cluebook says to avoid are
left out; random bands not counted). Squares are x,y on the part's map (from the map's event numbers); the chart below
has every row.

### Part 1, Tilverton's end: the guild, the sewers, the hideout (curse.md 2a part 2-3)
1. **The Thieves' Guild (ECL2.2):** the guildmaster's battle (3,3 or 9,3: 2 Fire Knives, 15 thieves, 9,246); **the
   treasure room** (wizard-locked: Knock; 1,3 2,3 13,5 13,6 14,5 14,6; 105 gp, 197 pp, 12 gems, 3 jewellery, 10 items,
   **18,290**); the dogs (0,12 2,12 12,7: 1,410). ~28,900: **~4,800 a member.** *code*; Knock *book*.
2. **The sewers (ECL2.3):** the otyugh pack (1,14 2,14: 5,100); the otyughs' trade at 6 (7-9,10-11: parley and agree,
   *book*; the trade's pile is 5,650: the Zhentrim jewellery and "other trinkets"; fighting instead is 8 neo-otyughs and
   12 otyughs, 32,880); 920B's otyughs (8-9,14-15: 6,660); trolls and crocodiles (11-12,2-3: 4,740); **Bonegrinder's
   trolls and pile** (13-15,2-4: 3,252 + **10,750**: 200 pp, 3 gems, 1 jewellery, the Girdle of the Dwarves, Bracers
   AC 4 and three +1s); the Knight of Myth Drannor (13,10) is passed by answering (*book*), not fought (1,049).
   ~36,000 + random bands (~2,500-7,200 each): **~6,000-7,000 a member.**
3. **Train at the guild's hall** (above), before the hideout: ALWYN and TOMAS cleric 8, NESSA magic-user 8, DURGIN
   thief 8 already qualify (their XP now); FAELAR (magic-user 8 at 90,001) needs ~9,300 more as a half share: likely
   not by then.
4. **The Fire Knives' hideout (ECL2.4):** the door's "DO YOU SURRENDER?" fight (4,12: 7 Fire Knives, 3,906); **the
   last room** (3,13 / 4,12: 20 Fire Knives and a mage, 11,425; its pile 2,000 gp, 3,000 pp, 8 gems, 4 jewellery, 2
   random items, **~28,740**); **the armoury's metal box** (6,13 or 6,15: Flame Tongue, Frost Brand, elfin chain, the
   Necklace, +2 flail and mace; 5,600; the bracers are cursed, *book*); **Kybor's desk** (14,11: 500 gp, 500 pp, 3
   gems, 2 jewellery, 2 random items, ~9,090); the unaware assassins (0-1,9-11: 3,348) and one more band (3,348).
   ~65,000: **~10,900 a member**, carried to the first overland hall.
- **Part 1 from here: ~130,000-138,000 party XP, ~22,000-23,000 a member** (multi-class ~11,500).

### Part 2, Hap: the village, the Cave of the Dracolich, the Wizard's Tower (curse.md 2a part 4-5)
Train first at an overland hall on the way (Shadowdale or Ashabenford by the code's list; which is on the road:
**open**). **Hap has no hall:** everything from the village to the Helm is one stretch.
1. **The village (ECL5.49):** the four drow patrols (the Cluebook: beat all four by day; each at least a drow fighter,
   mage and cleric: 3,353 + 3,710 + 3,886 = **~10,900 each**, the counts drawn in play); the barn (3,13 or 8,4: an
   efreeti and drow, at least ~10,300). ~54,000.
2. **The Cave of the Dracolich (ECL5.50)** on the Cluebook's path: the salamander-led door patrol (3-5,2-4: 17,680);
   **the elf barracks** (14,2: 12 drow fighters, **40,236**; the dragon-slaying sword and the breath scroll, *book*); the
   anhkhegs (0,3 1,5 12,3: 8,856); the efreeti and drow (13,15: 17,610); the pile at 6,15 (5,000 pp, 15 gems, 10
   jewellery, **50,750**: the "black eggs" offer, "ARE YOU?"; what it asks: **open**); the pile 8454 (the "TRY AGAIN?"
   game: ~17,600, **open** square). Patrols at 0,2 0,6 0,10 13,6-8 (11,686-17,655 each) unless a Swanmay lets them
   pass. **Left out** (*book*: avoid): the mage barracks (0-1,7-9: 12 drow mages, 44,520), the cleric barracks (3,13 /
   8,4: 46,632), Crimdrac (7,12: 51,450; the dracolich fights only if the party resists). ~150,000 + patrols.
3. **The Wizard's Tower (ECL5.51)**, squares **open** (the tower picks its events by comparisons, not the map's
   numbers): the dark elf lord (3,1: 11,844); **Dracandros** (38,330: Dracandros, 6 efreeti, 4 drow); **the Helm's
   pile** (25 gems, 18 jewellery, 8 items: **57,450**); **the chests lining the walls** (~78,880); "TIME TO LOOT?"
   (~16,370); the tower's bands (19,848, 13,769, 10,592, 17,473 with owl bears, 8,070 wyverns, 3,735 salamanders;
   some may be alternatives: **open**). **Left out:** the 14 black dragons on the roof (70,252: parley NICE or MEEK,
   *book*). ~276,000.
- **Part 2: ~480,000 party XP, ~78,000 a member** (multi-class ~39,000): the largest stretch with no hall. At party
  A's levels it crosses one threshold each (below), so nothing is cut; a member already a level short at the start
  would lose: **train at the hall before Hap.**

### Part 3, Yulash and the Pit of Moander (curse.md 2a part 6)
Train at a hall before (Voonlar or Hillsfar, or Yulash's HALL entry: **open** which is on the way).
1. **Yulash (ECL3.16):** the Zhentrim band at 1,2 1,3 (37,868: a cleric, 8 fighters, 2 mages; their gear counts);
   the shambling mounds over the dead cleric (11,7 11,8: n x 2,450) and **the wands' pile** (4,800: the Wand of
   Defoliation and the Wand of Lightning). **Not the Red Plumes** (8,525 and the checkpoint fights: the commander's
   judgement, *book*). ~45,000.
2. **The Pit, level 1 (ECL3.17):** "KAHEE-LEEEEE!" (0,12 or 12,4: 10 cultists, 5 large vegepygmies, 5 shambling
   mounds, 24,215); the level's bands (n vegepygmies, mounds 2,450 each, slugs 2,960 each, cultists 894 each).
3. **The Pit, level 2 (ECL3.18)**, squares **open** (no map of its own in the scripts): mounds and slugs (13,270);
   **Mogion** (25,824: Mogion, 5 mounds, 6 cultists; Mogion's gear 4,400); **the bits of Moander** (47,100: three);
   **the cache of jewels and gems** (20 gems, 6 jewellery, a scroll and the Gloves of Thievery: 19,800). Alias and
   Dragonbait's charge (10,112) only if the party runs.
- **Part 3: ~175,000 party XP + bands, ~30,000 a member.**

### Part 4, Zhentil Keep, the Shrine of Bane, the Cave of the Beholder (curse.md 2a part 7)
Train at a hall before (Hillsfar or Voonlar: **open**). Zhentil Keep's own fights are the army's (23,750-44,835; the
Cluebook: don't fight the army) and are left out.
1. **The Shrine of Bane (ECL4.33)**, squares **open**: the priests' fights (n Zhentil clerics 1,745, fighters 2,375,
   high priests 3,390 each); "YOU SUCCEEDED!" (100 pp, 15 gems, 3 jewellery, an Arrow +2, the Wand of Paralyzation, a
   Long Sword +2 Berserker: 16,050).
2. **The Cave of the Beholder (ECL4.34):** **Dexam** (1,10 / 2,11: the beholder, a hooded medusa, 10 minotaurs,
   30,142) and Dexam's pile (~21,030); the journal-59 pile (0,0 / 13,1: ~12,990); the Zhentil forces (n each).
- **Part 4: ~80,000 party XP + the priests (n), ~15,000 a member.**

### Part 5, Myth Drannor and the Grand Ruined Temple (curse.md 2a part 8)
Train at the last hall before (Essembra: its travel list includes Myth Drannor by the code's menus; **open** which
town shows it). The temple has no way out.
1. **The Burial Glen (ECL6.64):** **the princess's gifts** (1,3: "THESE ITEMS MAY HELP YOUR QUEST": 12 gems, 8
   jewellery, Staff Sling +3, Ring of Protection +2, Light Crossbow +5 ...: 28,200); its other piles ("WILL YOU?": the
   cursed list, 7,800; "JEWELRY GLITTERS ON ITS WRIST": 2,200; "YOU GATHER UP SOME VALUABLES": ~24,170) are on the
   looting side of the Cluebook's "rebury the dead, don't loot": **which answers give which: open; take none until it
   is read.** Fights: the rakshasa spirit (3,13 3,14: 1,205), spiders and rakshasa at 6,14 (1,205-1,740 each), the
   false Red Plume (13,6 / 14,3: 9,065).
2. **The ruins (ECL6.66):** "EVENTUALLY YOU FIND A FEW VALUABLES" (2,14: ~30,040); **the dying man's cache** (14,3:
   Gauntlets of Dexterity, Girdle of Giant Strength, Long Sword +5: 3,200); "YOU GATHER THE VALUABLES" (~35,220); the
   rakshasas' band (7,565).
3. **The temple (ECL6.67):** **the room's loot** (9,12 / 10,12: 12 gems, 15 jewellery and coins: **66,000**); the
   minions (n each); **Tyranthraxus** (6,1: with 8 high priests and 28 margoyles, 49,810).
- **Part 5: ~230,000 party XP, ~38,000 a member** (the Glen's looting piles not counted).

## Projection: party A (XP before the 10% bonus where it applies; levels after the hall at each part's start)

| Member | Now (p91b6_t7_wave1) | After part 1 | After part 2 (Hap) | After part 3 (Yulash) | After part 4 (ZK) | After part 5 |
|---|---|---|---|---|---|---|
| GARRET fighter 8 | 172,416 | ~195,000 | ~273,000: **F9** | ~303,000 | ~318,000 | ~356,000 (F10 at 500,001) |
| ALWYN, TOMAS cleric 7 | 110,308 (C8 due) | ~133,000: **C8** | ~211,000 | ~241,000: **C9** | ~256,000 | ~294,000 (C10 at 450,001) |
| NESSA magic-user 7 | 90,308 (MU8 due) | ~113,000: **MU8** | ~191,000: **MU9** | ~221,000 | ~236,000 | ~274,000: **MU10** |
| DURGIN fighter 7 / thief 7 (half) | 70,140 (T8 due) | ~81,500: **T8** | ~120,500: **T9** | ~135,500: **F8** | ~143,000 | ~162,000: **T10** (at the line, 160,001) |
| FAELAR fighter 7 / magic-user 7 (half) | 80,748 | ~92,000: **MU8** | ~131,000 | ~146,000: **MU9** (if FAELAR's INT allows) | ~153,500 | ~172,500 |

The bold level is trained at the hall after that part. FAELAR's fighter side is held by the elf's limit (curse.md
section 1, by FAELAR's Strength: read the sheet) and the magic-user side by FAELAR's Intelligence (9, 10 or 11). Nobody passes
two thresholds in one stretch on this route, so the cut costs nothing **if every hall named is used**.

## Open

1. The towns' HALL by name are read from the scripts' tables, not seen; which town sits on the way to each part.
2. The Wizard's Tower's, the Pit level 2's and the Shrine's squares (their events are picked another way).
3. Fights whose counts are drawn in play (marked `n`): their XP is "n x each".
4. Whether a fight's script forbids its monsters' items (then their pluses don't count).
5. (Answered by Player 90: a multi-class's second class takes a second visit.)
6. The Burial Glen's piles: which answers loot.

## The chart (every placed fight and pile, by script block)

*code*, from `combat89/xp/cxp.py`. Each row: squares (x,y; "open" where the event isn't found on the map) · the
script address · the text just before · the fight's XP (monsters by record, with their coins and carried items; `n`
= a count drawn in play, with each one's XP) and the pile's XP (`~` = random items or coins from a cell). Shops' stock
is left out. The overland's and the wildernesses' rows are random encounters (the wilderness bands' tables are in
`docs/gear-maps.md`).

#### overland, west (ECL1.80)
- open · 8531 · "DRANNOR.' HE FADES AWAY" · fight n (1 table); pile ~3,420
- open · 8A57 · "THE ETTINS. THEY QUIET DOWN AND BECOME FRIENDLY" · fight 2,610 (6 fighter)
- open · 9228 · "INEVITABLE IF YOU ARE GOING TO GET SOME SLEEP" · fight 4,530 (6 displacer beast)
- open · 935F · "DOWN FROM THE SNOWY PEAKS" · fight 1,280 (8 hippogriff)
- open · 93E4 · "DRAGONS" · fight 15,054 (3 black dragon)
- open · 94A2 · "SSSTILL, I CAN AVENGE MYSELF!'" · fight 51,450 (1 dracolich)
- open · 95F9 · "THE SETTING SUN, YOU SEE THE SILHOUETTES OF GIANTS" · fight 17,580 (6 ettin)
- open · 96CF · "LIZARDMEN RUSH FROM A SWAMPY SECTION OF THE RIVERBANK" · fight 2,132 (12 lizard man, 8 crocodile)
- open · 98E3 · "A PATROL" · fight 2,610 (6 fighter)
- open · 99E2 · "THEY ACCEPT YOUR REGRETS AND LEAVE" · fight 8,364 (12 centaur)

#### overland, east (ECL1.81)
- open · 887A · "THEY ORDER YOU TO CLEAN UP THE MESS. DO YOU?" · fight 2,610 (6 fighter)
- open · 8FB0 · "THE ARMY CONTINUES ON PAST YOU" · fight 5,220 (12 fighter)
- open · 92B0 · "TROOPERS" · fight 7,150 (4 fighter, 10 bugbear, 10 worg)
- open · 92D6 · "TROOPERS" · fight 5,410 (10 bugbear, 10 worg)
- open · 94DE · "ENSUES" · fight 5,220 (12 fighter)
- open · 964F · "BOARD AND ATTACK" · fight 5,220 (12 fighter)
- open · 98EC · "CARRIED OUT IMMEDIATELY.'" · fight 5,220 (12 fighter)
- open · 99A7 · "THEY THROW OFF THEIR ROBES AND ATTACK" · fight 2,610 (6 fighter)
- open · 9AA4 · "DECAYING FILTH WHICH MONSTERS NOW USE AS A LAIR" · fight 6,040 (8 displacer beast); pile ~9,540
- open · 9B28 · "ONE SNARLS, 'YOUR TATOO BETRAYS YOU AS A ZHENTRIM SPY.'" · fight 5,220 (12 fighter)
- open · 9BC5 · "FIGHTERS" · fight 2,610 (6 fighter)

#### the opening (ECL1.82)
- open · 8235 · "THE MOST PEACEFUL SCENE CAN HIDE A DEADLY FOE" · fight 10,036 (2 black dragon)

#### Tilverton (ECL2.1)
- 6,10 · 8AC9 · "YOU GET INTO A BRAWL" · fight 830 (10 bar patron)
- 1,0 1,1 1,14 1,15 · 9482 · "'THERE THEY ARE!'" · fight 845 (5 royal guard)

#### the Thieves' Guild (ECL2.2)
- 3,3 9,3 · 84BC · "HIT THE GUILDMASTER IN THE CHEST. THEN, THE BATTLE IS J" · fight 9,246 (2 fire knife, 15 thief)
- 1,3 2,3 13,5 13,6 ... · 8584 · "YOU HAVE FOUND THE TREASURE ROOM" · pile 18,290
- 0,12 2,12 12,7 · 869A · "RELEASES THE PACK" · fight 1,410 (1 fire knife, 12 fighting dog)
- open · 87CF · "THEY CHARGE" · fight 4,384 (3 fire knife, 5 thief)
- 3,3 9,3 · 880D · "ASSASSINS LEAP ON YOU" · fight 3,320 (5 fire knife, 2 mage)
- 1,3 2,3 13,5 13,6 ... · 886C · "THE FIRE KNIVES RELEASE THEIR DOGS" · fight 2,526 (3 fire knife, 12 fighting dog)
- 3,12 10,15 · 88DF · "MONKEYS AND FIRE KNIVES ATTACK" · fight 2,030 (2 fire knife, 12 monkey, 2 mage)
- 0,12 2,12 12,7 · 8925 · "YOU ARE ATTACKED BY A MENAGERIE" · fight 2,601 (3 fire knife, 9 fighting dog, 9 monkey)
- open · 89DF · "THE THIEVES LEAP INTO THE FRAY" · fight 6,504 (12 thief)

#### the sewers (ECL2.3)
- 1,8 5,5 · 83DE · "DO YOU SURRENDER?" · fight 2,790 (5 fire knife)
- 13,10 · 87AC · "'THEN COME TO YOUR DEATH.'" · fight 1,049 (1 knight)
- 1,14 2,14 · 8D6A · "PACK OF OTYUGH" · fight 5,100 (5 otyugh)
- 7,11 8,10 8,11 9,10 ... · 8E85 · "WHAT DO YOU DO?" · fight 32,880 (8 neo-otyugh, 12 otyugh)
- 7,11 8,10 8,11 9,10 ... · 913A · "OTHER TRINKETS AS WELL" · pile 5,650
- 8,14 8,15 9,14 9,15 · 920B · "OTYUGH ATTACK IMMEDIATELY" · fight 6,660 (4 otyugh, 1 neo-otyugh)
- 11,2 11,3 12,2 12,3 · 9387 · "THEY TURN TO YOU. 'ANOTHER PILE OF MEAT, AND SO SOON.'" · fight 4,740 (4 troll, 12 crocodile)
- 13,2 13,3 14,2 14,3 ... · 9452 · "BONEGRINDER -- BUT YOU'LL PROBABLY TASTE BETTER.'" · fight 3,252 (4 troll); pile 10,750
- open · 99C4 · "THE PIECES EVENTUALLY COALESCE INTO THREE TROLLS" · fight 2,439 (3 troll)
- open · 9A3A · "A BAND OF ASSASINS HAS LOCATED YOUR CAMP" · fight 2,666 (3 fire knife, 8 crocodile)
- open · 9A9D · "YOU MEET HUNGRY TROLLS" · fight 3,252 (4 troll)
- open · 9ACF · "SOME OTYUGHS MISTAKE YOU FOR FOOD" · fight 3,060 (3 otyugh)
- open · 9B10 · "SOME TROLLS ARE OUT WALKING THEIR CROCODILES" · fight 2,618 (2 troll, 8 crocodile)
- open · 9B50 · "VERY LARGE SHAPES APPROACH DOWN THE CORIDOR" · fight 7,200 (2 neo-otyugh, 2 otyugh)

#### the Fire Knives' hideout (ECL2.4)
- 4,12 · 82B2 · "DO YOU SURRENDER?" · fight 3,906 (7 fire knife)
- 3,13 4,12 · 838E · "11" · fight 11,425 (20 fire knife, 1 mage); pile ~28,740
- 6,13 6,15 · 87DA · "YOU FIND A LARGE METAL BOX.  DO YOU OPEN IT?" · pile 5,600
- 0,9 0,10 0,11 1,9 ... · 8ACD · "SEEM UNAWARE OF YOU. WHAT DO YOU DO?" · fight 3,348 (6 fire knife)
- 14,11 · 9018 · "9. OTHER ITEMS ALSO COME TO YOUR ATTENTION" · pile ~9,090
- open · 95F1 · "CHARGE IMMEDIATELY" · fight 3,348 (6 fire knife)

#### Yulash (ECL3.16)
- 1,2 1,3 · 842C · "FOR ZHENTIL KEEP!" · fight 37,868 (1 zhentrim cleric, 8 zhentrim fghtr, 2 zhentrim mage)
- 3,1 3,6 5,2 11,1 ... · 8903 · "THE RED PLUME GUARDS ATTACK!" · fight n (n red plume (775 each))
- 1,2 1,3 · 8D1D · "THE RED PLUMES ATTACK" · fight 8,525 (10 red plume, 1 red plume)
- 11,7 11,8 · 8ED3 · "AROUND YOU" · fight n (n shambling mound (2,450 each))
- 11,7 11,8 · 8F14 · "THE DEAD CLERIC CLUTCHES A BONE WAND" · pile 4,800
- 1,8 6,15 10,13 10,14 ... · 8FFD · "A BAND OF ZHENTIL KEEP MARAUDERS JUMP YOU" · fight n (n zhentrim fghtr (2,962 each), 1 zhentrim cleric, n zhentrim mage (5,150 each)); pile ~470
- 0,13 0,14 4,11 6,10 ... · 921D · "THE FIRE KNIVES EMBLAZONED ON THEIR LEATHER ARMOR" · fight n (n looter (345 each))
- 6,12 · 9925 · "A WALL SUDDENLY CRUMBLES AND FALLS ON TOP OF YOU!" · fight n (n red plume (775 each)); pile ~470
- open · 9AD0 · "REMAIN HERE UNTIL YOU ARE CALLED" · fight n (n cultist (894 each)); pile ~470

#### the Pit of Moander, level 1 (ECL3.17)
- 0,13 2,6 2,10 2,13 ... · 8EB3 · "YOU ARE ATTACKED BY VEGEPYGMIES!" · fight n (n sm vegepygmy (165 each), n lg vegepygmy (605 each))
- 0,13 2,6 2,10 2,13 ... · 8FF0 · "YOU ARE ATTACKED BY SHAMBLING MOUNDS!" · fight n (n shambling mound (2,450 each))
- 0,13 2,6 2,10 2,13 ... · 9124 · "GIANT SLUGS ATTACK!" · fight n (n giant slug (2,960 each))
- 0,13 2,6 2,10 2,13 ... · 918E · "MOANDER FANATICS ATTACK!" · fight n (n cultist (894 each))
- 0,12 12,4 · 92DF · "KAHEE-LEEEEE!!!!!" · fight 24,215 (10 cultist, 5 lg vegepygmy, 5 shambling mound)
- 0,13 2,6 2,10 2,13 ... · 932B · "KAHEE-LEEEEE!!!!!" · pile ~470

#### the Pit of Moander, level 2 (ECL3.18)
- open · 839A · "YOU ARE ATTACKED BY VEGEPYGMIES!" · fight n (n sm vegepygmy (165 each), n lg vegepygmy (605 each))
- open · 851A · "YOU ARE ATTACKED BY SHAMBLING MOUNDS!" · fight n (n shambling mound (2,450 each))
- open · 860E · "SHAMBLING MOUNDS AND SLUGS ATTACK!" · fight 13,270 (3 shambling mound, 2 giant slug)
- open · 8695 · "GIANT SLUGS ATTACK!" · fight n (n giant slug (2,960 each))
- open · 86FF · "MOANDER FANATICS ATTACK!" · fight n (n cultist (894 each))
- open · 8B1C · "BEFORE YOU CAN RUN, ALIAS AND DRAGONBAIT CHARGE" · fight 10,112 (1 giant slug, 8 cultist)
- open · 8C48 · "YOU ARE ATTACKED BY CULTISTS OF MOANDER" · fight n (n cultist (894 each), n sm vegepygmy (165 each), n lg vegepygmy (605 each))
- open · 975D · "FOR YOUR DECISION" · fight 25,824 (5 shambling mound, 1 mogion, 6 cultist)
- open · 984B · "THE OOZING MOUNDS TURN AND ATTACK YOU!" · fight 47,100 (3 bit o' moander)
- open · 9A59 · "YOU HAVE FOUND A CACHE OF JEWELS AND GEMS!" · pile 19,800
- open · 9AE5 · "RECORD IT AS JOURNAL ENTRY 20" · pile ~470

#### Yulash's wilderness (ECL3.21)
- open · 856D · "YOU SPOT MONSTERS" · fight n (1 table, 1 table); pile ~1,000
- open · 870F · "AND FORMS INTO HIDEOUS SHAPES THAT REACH FOR YOU" · fight 7,350 (3 shambling mound)
- open · 886F · "LARGE" · fight 15,700 (1 bit o' moander)
- open · 895A · "ZHENTIL KEEP" · fight 6,200 (8 red plume)
- open · 89F6 · "IN FINDING THEM" · fight 15,720 (1 zhentrim cleric, 4 zhentrim fghtr)
- open · 8A69 · "GREEN ROBED CULTISTS" · fight 10,252 (4 red plume, 8 cultist)

#### Zhentil Keep (ECL4.32)
- 1,1 2,2 3,2 4,1 ... · 8686 · "THE HELL WITH THIS.  LET'S TAKE THEM TO THE MAGISTRATE" · fight n (n zhentil fighter (2,375 each), n zhentil mage (4,215 each))
- 2,2 3,2 4,2 4,3 ... · 87FA · "THOSE ARE THE ONES! LORD FZOUL WILL DEAL WITH THEM!" · fight n (n zhentil mage (4,215 each), n zhentil fighter (2,375 each))
- 2,2 3,2 4,2 4,3 ... · 8970 · "GET THEM! THEY ATTACKED OUR BROTHERS!" · fight n (n zhentil cleric (1,745 each), n zhentil fighter (2,375 each))
- 13,7 · 8C6A · "GRINS SLYLY IN TRIUMPH" · pile 257
- 13,7 · 8D89 · "YOU DRAW YOUR WEAPONS AND WADE INTO THE FRAY" · fight 23,750 (10 zhentil fighter)
- 1,7 2,7 3,7 7,15 · 9954 · "YOU MUST COME NOW!" · fight 27,725 (8 zhentil fighter, 5 zhentil cleric)
- 1,7 2,7 3,7 7,15 · 99EE · "DO YOU DO SO?" · fight 44,835 (13 zhentil fighter, 8 zhentil cleric)
- 7,1 · 9BA0 · "THE GUARDS ATTACK!" · fight 35,625 (15 zhentil fighter)

#### the Shrine of Bane (ECL4.33)
- open · 862F · "YOU ARE ATTACKED BY THE PRIESTS OF BANE" · fight n (n zhentil cleric (1,745 each), n zhentil fighter (2,375 each), n high priest (3,390 each))
- open · 8D63 · "THE PRIESTS ATTACK!" · fight n (n zhentil fighter (2,375 each), n zhentil cleric (1,745 each), 1 high priest)
- open · 8F1F · "YOU SUCCEEDED!" · pile 16,050

#### the Cave of the Beholder (ECL4.34)
- 0,0 13,1 · 889B · "YOU PLACE IT IN YOUR JOURNAL AS ENTRY 59" · pile ~12,990
- 1,10 2,11 · 8C38 · "THEY ATTACK!" · fight 30,142 (10 minotaur, 1 hooded medusa, 1 beholder); pile ~21,030
- 0,6 1,7 1,10 2,11 ... · 8E40 · "YOU ARE ATTACKED BY FORCES OF ZHENTIL KEEP!" · fight n (n zhentil fighter (2,375 each), n zhentil mage (4,215 each), n zhentil cleric (1,745 each), 1 high priest)

#### Zhentil Keep's arena (ECL4.35)
- open · 83CD · "YOU ARE BEING ATTACKED BY" · fight n (1 table)

#### Dagger Falls (ECL4.37)
- 12,0 14,0 14,2 15,0 ... · 862E · "IN THE MEANWHILE, HAVE SOME FUN WITH MY PETS.'" · fight 7,140 (7 otyugh)
- 12,0 14,0 14,2 15,0 ... · 87CB · "BEFORE YOU IS A HIGH PRIEST OF BANE" · fight 14,595 (3 zhentil fighter, 4 otyugh, 1 high priest); pile ~21,480
- 5,3 · 88FE · "MEDUSI AND THEIR BODYGUARDS ATTACK!" · fight 7,281 (3 hooded medusa, 5 griffon); pile ~15,240
- 3,7 · 8AE3 · "A MEDUSA LOOKS UP FROM A GRISLY MEAL" · fight 5,282 (1 hooded medusa, 4 griffon, 5 ogre); pile ~10,270
- 6,12 · 8D51 · "" · fight 14,400 (1 beholder)
- 5,13 · 8E26 · "SMILES ON THEIR SUDDENLY FURRY FACES" · fight 6,025 (5 rakshasa); pile 7,850
- 5,11 · 8F5C · "HE LOOKS UP AT YOU AND DRAWS HIS WEAPON" · fight 12,644 (1 dark elf lord); pile ~9,260
- 3,11 · 9028 · "UP AND NOTICES YOU" · fight 43,200 (3 beholder); pile 19,600
- 1,14 · 91B5 · "" · fight 385,980 (15 beholder, 10 dark elf lord, 10 high priest, 8 rakshasa); pile ~79,100
- 4,14 · 91FC · "" · pile ~57,820
- open · 92A2 · "OGRES!" · fight n (n ogre (200 each)); pile 150
- 13,8 · 92D3 · "OTYUGHS!" · fight n (n otyugh (1,020 each))
- open · 9305 · "GRIFFONS!" · fight n (n griffon (795 each))
- 7,7 12,0 14,0 14,2 ... · 9350 · "MANTICORES!" · fight n (n manticore (789 each))
- 2,4 · 9394 · "MINOTAURS!" · fight n (n minotaur (1,464 each))
- 10,7 15,8 · 93E0 · "A BAND OF FIGHTERS.!" · fight n (n zhentil fighter (2,375 each))
- open · 9443 · "FIGHTERS AND MAGES" · fight n (n zhentil fighter (2,375 each), n zhentil mage (4,215 each))
- open · 94A7 · "FIGHTERS AND CLERICS!" · fight n (n zhentil fighter (2,375 each), n zhentil cleric (1,745 each))
- 0,0 0,1 1,0 1,1 ... · 9516 · "FIGHTERS AND CLERICS!" · pile ~0

#### Hap (Haptooth village) (ECL5.49)
- open · 8303 · "ONCE TOO OFTEN. BE HAPPY FOR A QUICK DEATH.'" · fight n (n dk elf fighter (3,353 each), n dark elf mage (3,710 each), n dark elf cleric (3,886 each))
- 3,13 8,4 · 88A3 · "DOOM ON YOUR VILLAGE.'" · fight n (1 efreeti, n dark elf mage (3,710 each), n dark elf cleric (3,886 each))

#### the Cave of the Dracolich (ECL5.50)
- open · 811C · "BY SALAMANDERS AND DARK ELVES" · fight 15,039 (4 salamander, 3 dk elf fighter)
- open · 8283 · "INTENSE HEAT WASHES OVER YOU" · fight 18,675 (15 salamander)
- open · 8454 · "DOES ANYONE WANT TO TRY AGAIN?" · pile ~17,600
- 0,2 0,6 0,10 13,6 ... · 877B · "THEY TAKE MONEY AND ITEMS" · fight 17,655 (3 dk elf fighter, 1 dark elf mage, 1 dark elf cleric)
- 0,2 0,6 0,10 13,6 ... · 878F · "THEY TAKE MONEY AND ITEMS" · fight 17,122 (4 dk elf fighter, 1 dark elf mage)
- 0,2 0,6 0,10 13,6 ... · 87A9 · "THEY TAKE MONEY AND ITEMS" · fight 11,686 (2 dk elf fighter, 4 salamander)
- 0,2 0,6 0,10 13,6 ... · 87F2 · "A PATROL SPOTS YOU AND ATTACKS" · fight 17,655 (3 dk elf fighter, 1 dark elf mage, 1 dark elf cleric)
- 0,3 1,5 12,3 · 8F65 · "LIFE IS FORFEIT.' STRANGE SHAPES RISE UP BEHIND THEM" · fight 8,856 (5 anhkheg, 2 dk elf fighter)
- 14,2 · 8FDA · "WHO RISE UP IN ANGER" · fight 40,236 (12 dk elf fighter)
- 3,13 8,4 · 90F2 · "SHOULD HAVE NO QUARREL.' DO YOU RETREAT?" · fight 46,632 (12 dark elf cleric)
- 3,3 3,4 4,2 4,3 ... · 915D · "THE DOOR IS GUARDED BY A SALAMANDER LED PATROL" · fight 17,680 (3 salamander, 3 dk elf fighter, 1 dark elf cleric)
- 0,7 0,8 0,9 1,7 ... · 92AB · "YOU RETREAT?" · fight 44,520 (12 dark elf mage)
- 7,12 · 93CC · "HEART. PERHAPSSS YOU WILL RECONSSSIDER LATER.'" · fight 51,450 (1 dracolich)
- 13,15 · 94BC · "THIS WAY IS GUARDED BY EFREETI AND DARK ELVES" · fight 17,610 (4 efreeti, 2 dk elf fighter)
- 6,15 · 9614 · ", IF YOU ARE INTERESTED. ARE YOU?" · pile 50,750

#### the Wizard's Tower (ECL5.51)
- open · 84FC · "'YOU ARE RIGHT DRACANDROS. THEY CONDEMN THEMSELVES.'" · fight 70,252 (14 black dragon)
- open · 85E2 · "DRACANDROS FLEES DOWN THE STAIRS" · fight 13,142 (1 efreeti, 2 dk elf fighter, 1 dark elf mage)
- 3,1 · 8A90 · "IN AGONY, HE WORDLESSLY ATTACKS" · fight 11,844 (1 dark elf lord)
- open · 8F82 · "STEPS FOR TOO LONG. NOW YOU SHALL BE DESTROYED.'" · fight 38,330 (1 dracandros, 6 efreeti, 4 dk elf fighter)
- open · 8FD4 · "AMONG HIS TREASURES YOU FIND THE HELM OF DRAGONS" · pile 57,450
- open · 963C · "THE CHESTS LINING THE WALLS CONTAIN MANY VALUABLES" · pile ~78,880
- open · 97C5 · "THIS AREA IS GUARDED BY DARK ELVES WITH OWL BEARS" · fight 17,473 (8 owl bear, 3 dk elf fighter, 1 dark elf cleric)
- open · 9889 · "EMPTY COLLARS. ACROSS THE ROOM YOU HEAR A DEEP GROWL" · fight 8,070 (6 wyvern)
- open · 9950 · "TIME TO LOOT?" · pile ~16,370
- open · 9ACE · "AN EFREET LEADS A BAND OF DARK ELVES AGAINST YOU" · fight 19,848 (1 efreeti, 4 dk elf fighter, 1 dark elf mage)
- open · 9B13 · "A SULFEROUS SMELL ASSAULTS YOU AS YOU MEET SALAMANDERS" · fight 3,735 (3 salamander)
- open · 9B5A · "A PARTY OF DARK ELVES APPROACHES" · fight 10,592 (1 dark elf cleric, 2 dk elf fighter)
- open · 9BA9 · "AN ARMORED CONTINGENT OF DARK ELVES CHARGES" · fight 13,769 (3 dk elf fighter, 1 dark elf mage)

#### Hap's wilderness (ECL5.53)
- open · 8977 · "YOU SPOT MONSTERS" · fight n (1 table, 1 table); pile ~1,000
- open · 8BCC · "THEY ATTACK" · fight 21,008 (4 dk elf fighter, 1 dark elf mage, 1 dark elf cleric)
- open · 8C69 · "IMMEDIATELY" · fight 27,714 (6 dk elf fighter, 1 dark elf mage, 1 dark elf cleric); pile ~11,590
- open · 8D39 · "DRAGONS. DO YOU WANT TO SAVE HER?" · fight 10,036 (2 black dragon)
- open · 8EC3 · "TAKE ALL I CAN SPARE.'" · pile ~32,210
- open · 8F77 · "BATTLE" · fight 15,054 (3 black dragon)
- open · 905D · "LIE HERE. A FEW ITEMS HAVE SURVIVED" · pile ~15,260
- open · 918E · "SLAY, SLAY, SLAY!' THE MONSTERS STRIKES" · fight 51,450 (1 dracolich)
- open · 929E · "THE CREATURES SEEM HOSTILE" · fight 18,610 (4 salamander, 5 efreeti)
- open · 92EA · "YOU FIND THAT THE REMAINS OF THE GEM ARE STILL VALUABLE" · pile 3,750
- open · 94C4 · "THE OWL BEARS CHARGE" · fight 6,356 (6 owl bear, 1 dark elf mage); pile ~9,040

#### Myth Drannor, the Burial Glen (ECL6.64)
- 1,2 1,9 6,12 7,7 ... · 84B7 · "THAT IS UNKNOWN. DIE!" · fight n (n giant spider (435 each), n phase spider (910 each), n thri-kreen (1,814 each))
- 3,13 3,14 · 8729 · "THE SPIRIT FADES" · fight 1,205 (1 rakshasa)
- 6,14 · 880C · "YOU FIND YOURSELF STUCK FAST" · fight 1,740 (4 giant spider)
- 6,14 · 886D · "A RAKSHASA" · fight 1,205 (1 rakshasa)
- 6,14 · 893C · "SOME SPIDERS INVESTIGATE THE NOISE" · fight 1,740 (4 giant spider)
- 1,2 1,9 6,12 7,7 ... · 8D26 · "JEWELRY GLITTERS ON ITS WRIST. WHAT WILL YOU DO?" · pile 2,200
- 13,6 14,3 · 8F46 · "THE RED PLUME STEPS AWAY AND FIRES -- AT YOU. HIS SHAPE" · fight 9,065 (6 phase spider, 1 rakshasa)
- 1,3 · 94A0 · "WILL YOU?'" · pile 7,800
- 1,3 · 9586 · "THESE ITEMS MAY HELP YOUR QUEST.'" · pile 28,200
- 1,2 1,9 6,12 7,7 ... · 982E · "YOU GATHER UP SOME VALUABLES" · pile ~24,170
- 1,2 1,9 6,12 7,7 ... · 9AC4 · "" · pile 250

#### Myth Drannor, the ruins (ECL6.66)
- 1,3 1,4 1,12 2,6 ... · 85A4 · "THE MONSTERS DON'T LIKE YOUR RESPONSE" · fight n (n hell hound (530 each), n margoyle (530 each), n rakshasa (1,205 each))
- 1,3 1,4 1,12 2,6 ... · 8A61 · "'YOU ARE FOOLS, BUT WE WILL THANK YOU AT DINNER.'" · fight 7,565 (1 rakshasa, 6 hell hound, 6 margoyle)
- 2,14 · 8CFF · "EVENTUALLY YOU FIND A FEW VALUABLES" · pile ~30,040
- 14,3 · 8F66 · "JUST AS THE DYING MAN DESCRIBED, YOU LOCATE A CACHE" · pile 3,200
- 1,3 1,4 1,12 2,6 ... · 9356 · "YOU GATHER THE VALUABLES" · pile ~35,220

#### the Grand Ruined Temple (ECL6.67)
- 1,9 4,9 5,11 6,11 ... · 8454 · "MINIONS OF TYRANTHRAXUS RUSH TO ATTACK YOU" · fight n (n high priest (3,390 each), n priest of bane (1,476 each), n hell hound (530 each), n margoyle (530 each))
- 9,12 10,12 · 8D82 · "TO LOOT THE ROOM?" · pile 66,000
- 14,1 15,2 · 90E3 · "HIDDEN AWAY ARE A FEW VALUABLES" · pile 0
- 6,1 · 93DB · "GLORY, LET YOUR LIVES BE FORFEIT!'" · fight 49,810 (28 margoyle, 1 tyranthraxus, 8 high priest)

#### Myth Drannor's wilderness (ECL6.69)
- open · 856A · "YOU SPOT MONSTERS" · fight n (n phase spider (910 each), 1 table, 1 table); pile ~1,000
- open · 869D · "A MAP. THEY SEEM UNAWARE OF YOU. WHAT DO YOU DO?" · fight 4,086 (6 fighter, 1 priest of bane)
- open · 874B · "TREASURE" · pile ~20,650
- open · 8816 · "PIRATES LEAP UPON YOU" · fight 3,480 (8 fighter)
- open · 88AB · "EM.' THE PIRATES RUSH FORWARD" · fight 3,480 (8 fighter)
- open · 88E4 · "YOU FIND THEIR TREASURE" · pile ~26,065
