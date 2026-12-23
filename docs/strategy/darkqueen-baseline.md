# The Dark Queen of Krynn: the baseline, Luminari to the end (Strategist 9, 2026-12-23)

Jeremy's step 1 (2026-12-23 14:43): write down what a competent player's party looks like at each point. Then a lane
can tell whether a party is strong enough for a fight, and whether a fight should be winnable at that point. The
method was tested first on Gateway's HELP BIRD (`baseline-test-gateway.md`: it flags that party as under strength).
The gear audit at the Tombs is `darkqueen-gear.md`.

**Tags:** *book* (the Rule Book, the Adventurer's Journal's tables, the Cluebook); *record* (the game's monster
records, `darkqueen-monsters.md`, or our saves' bytes); *measured* (the XP our run's saves show, which is the route's
yield: our party took every set fight, by play or by edit with the fight's XP); *estimate* (my figure, with how).

## 1. The tables behind every row

**XP to level** (*book*, the Journal's Level Advancement Tables; the scan is clear for these, and `dqsheet.py`'s next-level
figures match them):

| Class | Level at | Each level after |
|---|---|---|
| Cleric of good | 12 at 1,000,000; 15 at 1,750,000 | +250,000 (and 1 HP) |
| Fighter | 12 at 1,000,001; 15 at 1,750,001 | +250,000 (3 HP) |
| White-robe mage | 12 at 1,000,000; 15 at 1,750,000 | +250,000 (1 HP) |
| Red-robe mage | 12 at 900,000 | +200,000 |
| Knight of the Sword | 10 at 1,500,000; 11 at 2,000,000 | +500,000 |

**Caps** (*book*, the level-limit chart): every class is "Max" for humans, and Qualinesti elves are Max as clerics and
mages. "Max" is the highest level in the game, and the tables run past 25. **The caps never bind here**, except that
Qualinesti fighters stop at 14. So the level bar comes from the route's XP, not from caps (unlike Gateway).

**Spell levels** (*record* + *book*): the save shows **mage 14 with 8th-level spells and mage 15 with a 9th-level slot**
(MOONSHINE M14: Otto's in the 8th; LUNA M15: Meteor Swarm). The Journal's white-robe row 14 has one 8th-level slot, which
agrees. **Clerics 15 cast 6th-level spells** (Heal, Blade Barrier: the save). **7th-level cleric spells come at about
C16-17** (*estimate*: the Journal's rows 16-17 are unreadable in our scan; row 18 has two 7th-level slots). Knights of
the Sword cast cleric spells from their 6th or so (SIR, knight 10: cleric 1st and 2nd levels).

**The magic-resistance bars** (*book*, the Cluebook's "Dealing with Monsters", in `darkqueen-fight-plans.md` section 0):
- enchanted baaz, traag and kapak resist spells from casters under 20th level;
- enchanted auraks and skeleton warriors resist casters under 30th ("nothing under ~12th");
- the five-headed dragon resists casters under about 25th.

**These bars decide the late game more than any level does.** No party reaches 30th. So from the Palace's enchanted
aurak on, the fights the game builds around enchanted foes are melee fights, buffed by Prayer and Bless, and the bar
there is **the fighters' weapons and AC, not the casters' level**.

**The route's XP** (*measured*, each member, from the run's saves; the XP the edits added is the fights' own, by
the Lead's card 17):

| Point | XP each (a cleric) | What the route paid in that stretch |
|---|---|---|
| The import from Death Knights | 1,250,000 | (DKK's end: F12, C12, MU11-12, knight 9) |
| Caergoth won | 1,253,471 | +3,500 |
| The Draconian Caves' exit | 1,290,111 | +37,000 |
| Naulidis (the ship) | 1,351,966 | +62,000 |
| Taladas (Naulidis and Celanost done) | 1,517,090 | +165,000 |
| Luminari's porch | 1,536,214 | +19,000 (Hizden) |
| Kristophan | 1,764,434 | +228,000 (Luminari) |
| The Tombs' door | 1,814,434 | +50,000 (Kristophan) |

**Ahead (*estimate*):** each area's yield is set against the stretches measured so far, scaled by its foes' worth in
the records:
- the Caves' foes are worth 1,400-2,000 each (whisper and enormous spiders);
- Luminari's 2,000-14,550 (gorgons, beholders, iron golems);
- the late areas' 3,000-16,000 (Thenol warriors and priests 4,000-5,000, the enchanted draconians 3,000-16,000,
  fireshadows 11,000, beholders 14,400).

| Area | XP added, each (*estimate*) | Why |
|---|---|---|
| The Tombs | 150,000-250,000 | the size of Luminari (some 50 locations), undead and vampires (4,000-6,500), death dragons (9,000) |
| Hulderfolk Wood | 20,000-50,000 | a short area, few fights |
| New Aurim | 80,000-150,000 | the press gangs, the Hith priests, the enchanted aurak (16,000) |
| The Palace of the Thenol King | 150,000-250,000 | two levels of draconian patrols; the corruption gathering's waves; Grunschka (11,000) |
| Hawkbluff | 150,000-250,000 | a fortress, catacombs and secret passages, wanderers throughout |
| Bai'or | 100,000-200,000 | sharkmen (4,000 each) in patrols; dragons |
| Blackwater Glade | 80,000-150,000 | swamp monsters, Thenol patrols, the Thenolian invasion |
| Aldinanachru | 80,000-150,000 | no wanderers: set fights only |
| The Tower of Flame | 250,000-400,000 | the biggest: beholders, fire creatures, the enchanted draconians on every level |
| The Abyss and the five-headed dragon | 100,000-200,000 | the Abyss's mix; the dragon's heads (10,000 each) |

**NPCs take a share:** with SELIAS in, each of the six gets 6/7 of a fight's XP. Selias is with the party from
Kristophan; the Cluebook doesn't say when he leaves. Take the lower end of each range while he's in.

## 2. The baseline, area by area

**Levels** are for clerics of good, fighters and white-robe mages, which share one table; a red-robe mage is 1-2 higher,
a Knight of the Sword lower (see section 1). "In" is at the door, all trained: in Krynn, **a level waiting is a fail**,
as at HELP BIRD.

| Area | Levels at the door (*measured* to Kristophan, then *estimate*) | Key gear by then: the Cluebook's named items, all taken (*book*) | Spells it should have | The threat (*record* HD / AC; *book* specials) |
|---|---|---|---|---|
| **Luminari, lower reaches** | **C/F/MU 14**, knight 10 (1,536,000) | everything to Naulidis: Shield +3, Flail +4, Necklace of Missiles, the white scroll (Globe, Mass Charm), 2 Rings of Free Action, Staff of Striking, Scimitar +3, Wand of Paralyzation, the Footman's Dragonlance; plus Death Knights' best | MU: 7th level (DBF only from loc 36's scroll); clerics 6th (Heal) | whisper and enormous spiders (HD 9, AC 4 / 1, poison: save or die), huge bats (HD 9), ettins and two-headed trolls (HD 10), gorgons (HD 8, petrifying breath) |
| **Luminari, upper reaches** (past the vortex) | 14 -> 15 by the top | + the loc 36 scrolls (DBF, Otto's, Power Word Kill; Disintegrate, Mass Invisibility, Meteor Swarm) | MU 8th (Otto's, Mass Charm) by MU14 | **beholders (HD 17, AC 0, immune to spells: missiles and melee)**, umber hulks (HD 10, gaze), iron golems (HD 18, AC 3: **+3 weapons only**), fire elementals (HD 16), hydras (HD 16), the dark wizards |
| **Kristophan** | **C/F/MU 15**, knight 10 (1,764,000) | + Bracers AC 2, Long Sword +4 (loc 41); here: Eshalla's Cloak of Displacement, Helm +3, Dagger +4; the thieves' Potion of Giant Strength | MU 9th at 15 (Meteor Swarm, Power Word Kill) | minotaurs (HD 16, AC 3, THAC0 6), minotaur mages, the arena's champion minotaurs (HD 24, AC -2: optional) |
| **The Tombs** | **15** (1,814,000), 16 by the end | + the Kristophan items | Prayer, Bless, PfE 10'; Dispel Magic; DBF and Death Spell for the knots | **drainers**: vampires (HD 9-13, AC 1; charm), spectres, wraiths; death dragons (HD 15, **AC -11, THAC0 -7**); black puddings (dissolve magic armour); hydras, umber hulks, spiders |
| **Hulderfolk Wood** | 15-16 | + the Tombs' cleric scroll (Restoration, Resurrection, Blade Barrier), the Girdle of Giant Strength, the Eyes of Petrification (the good pair), the Fine Long Bow | as above | few fights (wanderers: none) |
| **New Aurim** | 15-16 | + **Elfin Chain +4** (a cleric: AC 1 better than Plate +1), **Composite Long Bow +4, 20 Arrows +4** (the beholders' answer), Potion of Speed | + cleric 7th level at about C16-17 (*estimate*) | Thenol press gangs: warriors (HD 20, AC 3, **THAC0 4**), priests (HD 19), wizards (HD 22; DBF, Globe); Hith high priests; **the enchanted aurak** (HD 16, AC -8: spells under ~12th wasted; it explodes on the adjacent after its second death) |
| **The Palace of the Thenol King** | 16-17 | + the cleric scroll (Heal, Heal, Restoration), **Short Sword +4** | as above | draconian patrols; the corruption gathering's waves; Grunschka (HD 25, Battle Axe +3); death dragons, beholders (optional); the clerics before Trandamere |
| **Hawkbluff** | 16-18 | + **Plate Mail +3** (the second cleric), the red scroll (Slow, Ice Storm, Iron Skin), **the Mace of Disruption** (for the Tower's fireshadows), Ring of Fire Resistance | MU 9th on both mages | Hith's fortress: Thenol priests and warriors, the generals, Trandamere; wanderers everywhere past the prison |
| **Bai'or** | 17-19 | + the Wand of Fireballs, **10 Darts +4**, **Boots of Speed** (Trandamere's), Potion of Extra Healing | as above | sharkmen (HD 18, AC 6, THAC0 6) in patrols; three dragon fights |
| **Blackwater Glade** | 17-19 | + Ring of Fire Resistance, Bracers AC 2, **Scimitar +4**, **the Scroll of Protection vs Dragon Breath** (keep it for the five-headed dragon) | as above | swamp monsters, Thenol patrols, the Thenolian invasion |
| **Aldinanachru** | 18-20 | + Wand of Ice Storm, **Silver Shield +3**, **Ring of Wizardry** (doubles 5th-level spells), **the Vorpal Long Sword** | Hold Monsters and Cone of Cold doubled | set fights only: Dispel Magic first (A13), the mages (A39) |
| **The Tower of Flame** | 18-21 | + **Cloak of Protection +3, Hoopak +4**, Ring of Invisibility, **Wand of Lightning** (before A22) | buffs above all: Prayer, Bless, Haste where held | **enchanted draconians on every level**: baaz (HD 9, AC 0, steal weapons: **spare +3 weapons**), kapak (HD 10, AC -2, paralysis), bozak (HD 12, AC -4; Fire Shield; explode as Ice Storm), sivak (HD 14, AC -6; Meteor Swarm on death), aurak (HD 16, AC -8). Spells under 20th / 30th wasted on them; beholders (archery), fireshadows (HD 13, AC 0; green fire: **the Mace of Disruption**), fire minions (**Cone of Cold**, never Fireball), salamanders, fire giants |
| **The Abyss** | 19-22 | + **Ring of Protection +4, Two-Handed Sword +4, the Elixir of Youth** (the Tower) | **mage magic is off at loc 1** (*book*): the clerics and the fighters carry it | "a bizarre mix of evil monsters"; no rest after Raistlin |
| **The five-headed dragon** | 19-23 | everything; **the Footman's Dragonlances readied** (Jeremy 16:01: lances only against dragons), the breath scroll read | the clerics' buffs and cures; mages' spells only on what isn't the dragon (it resists casters under ~25th) | the five heads (black, blue, green, red, white: HD 7-11, **AC -10 to -14, THAC0 -2 to -5**, 10,000 XP each), each with its breath (a breath = the head's full HP) |

**What "competent" means in the gear column** (the HELP BIRD rule): every item the Cluebook names before the area is
**taken, identified and readied by the member who gains most**. Nothing is left carried unused or in a vault while a
weaker one is worn. Our lanes check it with `dqsheet.py` (its verdict: LEVELS WAITING, UNREADIED, UNIDENTIFIED).
**Before leaving an area, tick its Cluebook "Treasure:" lines** (the list in column 3 of the next row is that area's).

## 3. Our party against the bar at the Tombs' door (*record*, `dq_E_tombs524_in`, Player 525)

| Bar | Ours | Call |
|---|---|---|
| C/F/MU 15, knight 10, nobody waiting | SIR knight 10; AXEL F15; BAND, BOO C15; LUNA MU15; MOONSHINE MU14 (182,266 XP short of 15); nothing waiting | **at the bar** (MOONSHINE one level under, by XP not training: he came from Death Knights a level lower) |
| MU 9th-level spells | LUNA: Meteor Swarm; the Power Word Kill scroll unused (on MOONSHINE) | at the bar; give the scroll to LUNA |
| Every named item to Kristophan, taken and readied | **6 missed** (Flail +4, the Caves' Necklace, Staff of Striking, Scimitar +3, Talhook's Shield +2 and Ring +2: the ring gains no one); 4 still open in Kristophan | **under**: the give list in `darkqueen-gear.md` section 2 |
| Front-line AC and weapons | SIR AC -9, AXEL -7, Long Swords +4 and the shields readied | at the bar (AXEL -10 with the Helm +3, if a helm counts over magic armour: a ring doesn't, *seen* Player 523) |
| Clerics' gear | Plate +1, Shield +1 / +2, Mace +2 and the Mace of Disruption: AC -4 and -5 | **under** (+1 gear at level 15). The Flail +4 and Shield +2 now; Elfin Chain +4 (New Aurim), Plate +3 (Hawkbluff) next |

**The verdict: at the bar on levels and spells, under on gear** (6 items missed, the clerics in +1). The give list fixes
it. No fight ahead is called unwinnable by the bar. The ones to watch are the enchanted aurak (New Aurim), where the
clerics' AC matters because it is a melee fight, and the Tower, where the fighters' weapons and AC are the whole answer.

## 4. Where the books give no figure, and how I estimated

- **The XP each area pays from the Tombs on:** not in any book. Estimated in section 1 from the measured stretches and
  the foes' XP in the records; ranges, not points. Measure each area as the Player finishes it (the saves' XP, as in
  section 1's first table) and replace the estimate here.
- **Cleric 7th-level spells:** the Journal's rows are unreadable in our scan. C16-17 is a guess; the first save at C16
  will settle it (VIEW the memorize list).
- **Selias' share** (6/7 a fight while he's in): the Cluebook doesn't say when he leaves.
- **Two items are from the Cluebook's list, not from a reading of the area's script:** "Bracers AC 2" listed again
  for Bai'or, and the second Ring of Fire Resistance. Read the area's TREASURE lines (`glbecl.py dis ... --pools`) on
  arrival, as for Caergoth to Luminari in `darkqueen-gear.md`.
- **The magic-resistance bars** are the Cluebook's words ("casters under 20th / 30th level"), not read from the game's
  code. One fight against an enchanted baaz (a Fireball from a MU15-16) would confirm the 20th bar.
