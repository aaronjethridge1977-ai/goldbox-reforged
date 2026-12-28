# Measured completion per port: main-path areas checked against the original (DOSBox)

The Lead's item (2026-12-24 12:57: a measured completion % per port, the share of main-path areas checked against the original), main chat 300, measured from the repo's docs as they stood at 13:00 (`docs/silver-blades-changes.md`, `docs/champions-changes.md`, `docs/death-knights-changes.md`, the route files beside this one, `docs/strategy/pools-of-darkness.md`). **Remeasure** when a lane checks an area: change the row, then the counts and the %. The three judgement calls are at the end.

**The rule.** One row per main-path area in route order (the Cluebook's areas; a revisit that the route file lists
as its own line is its own row). Each area is:
- **checked**: ours compared against the original in DOSBox over the area's main events: the docs say equal, or the
  differences were found and fixed or listed. Fights are compared to their pages and first screen (the fights
  themselves are Combat's lane) and that does not stop an area being checked;
- **partly**: some pages compared, but the docs name main-path events as unseen / not reached / not taken, or they
  don't say enough to tell (each case says why);
- **not checked**: no DOSBox comparison in the docs.

**% = (checked + 0.5 x partly) / areas.** Side areas, optional areas and dice-only branches are left out.

| Port | Areas | Checked | Partly | Not checked | % |
|---|---|---|---|---|---|
| Secret of the Silver Blades | 21 | 15 | 6 | 0 | **85.7%** |
| Champions of Krynn | 20 | 2 | 18 | 0 | **55.0%** |
| Death Knights of Krynn | 16 | 16 | 0 | 0 | **100%** |
| Pools of Darkness | 26 | 0 | 26 | 0 | **50.0%** (lab only) |

---

## Secret of the Silver Blades

Sources: `content/silverblades/areas.json` (block to name), `docs/silver-blades-changes.md` sections 16-40 (§),
the route in `docs/strategy/silver-blades.md` section 2. ECL1.3 (the title's demo, §41) is not an area.

| # | Area | Blocks | Status | Evidence |
|---|---|---|---|---|
| 1 | The opening (Priam's house) | ECL2.17 | checked | §16.2 opening to the Well pixel for pixel; §20.4 pages 1-9 equal after the big-picture fix; §32.5 seen again |
| 2 | New Verdigris (incl. Marcus) | ECL1.16 | checked | §17.1-3 armoury, Marcus' door, leaving; §19.3 Marcus' guards and trap fight pages; §25 townsmen; §29.5 houses; §30.1-5 assassins, trap, old man, greetings |
| 3 | The Well of Knowledge | ECL1.33 | checked | §18.2 first squares; §19.1 DUCK; §20.1-2 the wyrm, after it; §21.3 wyrm's death pages; §29.6 gate, pouch; §31.2-3 fight pages, gems |
| 4 | The Ruins | ECL1.32 | checked | §17.3, §18.1 zone door; §20.3, §21.1 the mine's question and first visit; §22.4 400 of 402 doors equal; §29.1-2 the dragons, bier, gateway equal; §30.6 |
| 5 | Black Circle Headquarters | ECL1.34 | checked | §19.2 the papers; §20.5 pool; §21.2, §22.3 doors both ways; §26 LOCKED; §28 west wing equal; §31.1-2 every room "same pixels" |
| 6 | The Mines: wheel lift, Temple Level | ECL2.48, 2.51 | checked | §32.1-2 lift arrival, minotaurs, doors, dead ends equal after fixes; §32.4 the hole; §32.8 lift menu |
| 7 | The Temple of Tyr | ECL2.52 | checked | §32.3 arrival; §32.7 36 step events incl. Derf and the Ring of Tyr, "every frame the same pixels" (acolytes' rooms 17-19 not reached: minor) |
| 8 | The Mines: Levels 1-4 | ECL2.49 | partly | §33.1 events equal (118 frames); §33 "Not taken": treasures, random answers, barricade; the staff pieces: §51 level 1's piece and the last piece's page (main 301), §55 levels 2-4's pieces (the barracks, the wyvern lair, the pouch) equal (main 304); the fights before them Combat's |
| 9 | The Mines: Levels 5-8 | ECL2.50 | partly | §33.1 storage boxes, lizard king, teleporter LEAVE, tomb entrance, Oswulf's tomb's first page only; §51 level 5's storage-box piece equal (main 301); §55 level 7's dead mage and level 8's tomb chest pieces equal (main 304); Vala's freeing (level 6) and the malfunctioning teleporter's drop not named; treasures not taken |
| 10 | The Mines: Levels 9-10 | ECL2.51 (by 0x4C05) | partly | §34.4 arrivals and dig spots; §51 level 9's canary, STAY, RUN and the tainted air (equal but the dice; STAY's place line fixed); §53 level 9's barrier guards (event 2: TALK / ADVANCE / FLEE), the guards' block, a gem stockpile, the umber hulks to the fight; level 10's lair (FLEE), gem stockpile and the cavern to its fight (main 302), TELL TRUTH and LIE to the fight (main 302); §54 the minotaurs at the temple entrance (LEAVE, ATTACK to the fight; main 303); Combat 245 (olab and ours): the pages after the barrier item's, the cavern's and level 10's first lair's fights equal but the dice; not taken: level 10's other lairs |
| 11 | The Dungeon: the hole's level | ECL2.64 | checked | §32.4 first page; §33.4 screams, rack, riddles, stairs to 65 and 68 equal; §34.1 stairs back up; §51 the brass key (main 301) |
| 12 | The Dungeon | ECL2.65 | partly | §34.1 riddles, sphinx, medusae menu equal; §51 the silver key's guard (pyro-hydras, byte 25) equal (main 301; the brass key is 64's, §51); §52 the weeping image's trap and its random treasure (P252, fixed: Silver's random items; main 302); §34 "Not taken": the other treasures and traps, the gyno-sphinx cell; Combat 247 (olab and ours from main 320's walk `sk1`): the pyro-hydras' fight and YOU TAKE THE SILVER KEY equal but the dice |
| 13 | The Dungeon | ECL2.66 | partly | §34.1 31 frames equal; §51 the secret word (NACACIA, its treasure) equal (main 301); §34 "Not taken": the other treasures, the blind mage's cells; Combat 247 (main 320's walks `hy2`, `wm2`): the hydras' large treasure and the purple worms' gold key (YOU TAKE THE GOLD KEY) equal page for page but the dice (TREASURE's random items, XP by HP rolls); §57 the trap illusion and the screaming illusion equal but for dice (main 311) |
| 14 | The Drider Base | ECL2.68 | checked | §34.1 cells, slaves, kitchen equal; §48 SIR DERIC's join seen (two looks); slave pen not reachable (minor) |
| 15 | The Ice (Western) Crevasses | ECL3.80 | checked | §35.1 60 frames: tracks, woman's lines, teleporter; §35.2 CLEAR_BOX fixed |
| 16 | The Frost Giant Village | ECL3.81 | checked | §35.1 33 of 41 frames equal (the rest lab artefacts), the king's TALK to AGREE TO HELP |
| 17 | The Eastern Crevasses (to the gates) | ECL3.82 | checked | §35.1 arrival, gates without staff; §36.1 remorhaz, hydras, Oswulf's spirit with the staff; §37.1 gates YES |
| 18 | The Castle (first level) | ECL3.96 | checked | §36.2 82 frames: alcoves, forge dwarf, cleric, traps; §37.2-3 alcoves back, stair pages |
| 19 | The Castle's Middle Level | ECL3.97 | checked | §37.4 65 frames equal after one fix: Sargatha's chase, storm giants, golems |
| 20 | The Castle's Upper Level | ECL3.98 | checked | §38.1 72 frames: the three doors and keys, lich, magic mouth; §38.2 fixed |
| 21 | The Dreadlord's Sanctum | ECL3.99 | partly | §39.1 arrival and the Dreadlord's pages; §40.1 gateway to the Well; §40 "Not seen: the pages after the gem's fight" (the gem, the spirits, the ending) |

**Silver Blades: 15 checked, 6 partly, 0 not checked of 21: (15 + 3) / 21 = 85.7%.**

---

## Champions of Krynn

Sources: `docs/progress/champions-areas.txt` (route), `docs/champions-changes.md` "Built" sections (main chats
269-276) and section 6 (Research 2). No `areas.json` for Champions: blocks only where the doc names them. The doc's
work follows the Player's saves, so most areas have a few events compared, not a walk of the area.

| # | Area | Blocks | Status | Evidence |
|---|---|---|---|---|
| 0 | Start (first outpost) | ECL1.36, 1.16, 1.17 | checked | main 269: the inn, the escort, the commandant "text for text, ... equal to the pixel" to the outpost's menu; the outpost's places, the tithe, the overland; caravan fight is Combat's |
| A | Throtl | ECL1.32 | partly | main 269 "Throtl in 3D": move mode and one encounter's page equal; main 270 TRAIN in Throtl's hall; Caramon (A13) not mentioned; main 322: A13's YOU SEE A CHAINED FIGURE TO THE SOUTH. equal |
| B | Throtl Temple | ECL1.33 | partly | main 323 (klab tr323 `b2r`, `b2s`, `b2l`, `b2m`, the Player's kr357 save C): B2's cleric (the mutterings, A CLERIC APPROACHES., ADVANCE, PARLAY: MEEK and SLY, the letter, SPEAK TO CLERIC AGAIN LEAVE) equal after two fixes (PARLAY takes Enter, its column; the leading return); the altar (B5) and the rest not compared; main 324 (klab tr324 `bA`, `b1`-`b8`): the altar's three pages to its fight and every other event (stench, manuscript cleric, opulent temple, surprised clerics, egg carriers, zombies' cleric, stairs) equal to their fights; the altar's won page (A FEW BAAZ RUN INTO THE TEMPLE ...) equal in ours too (main 326, tr326 `o_bwin3`, Combat 250's `foesdead`) |
| C | Throtl Catacombs | - | partly | main 322 (klab tr322 `c2`, the Player's C2 door save): C2's FIGHTERS SURGE ... WARN THE OTHERS. equal, the fight Combat's; the rest of the catacombs not compared |
| D | Gargath | ECL2.48 | partly | main 271: the load and walk to 7,1 equal; "the walk on to the gate (7,15) waits" |
| E | Gargath Keep | - | partly | main 322 (klab tr322 `e18`): E18's stairs (UP DOWN STAY), the tower top (Myrtani on the red dragon) and the black shapes' page equal (our place line's SEARCH wrap only, known-differences line 101); the rest of the keep not compared |
| F | Jelek | ECL2.50 | partly | main 272: step script, Skyla, F13 equal; main 273: safehouse, F14 page; [4CF8] (Mysellia's offer / RUMOR) open |
| G | Tomb of Sir Dargaard | ECL2.67 | partly | main 273: the undead dragons' page and the spirit's pages, the treasure equal; the rest of the tomb not named; main 323 (klab tr323 `gd`, `gc`, lab copies of the Player's p382 save D): the two knightly questions (12,13's duels: WHO WILL ANSWER?, YOU MAY PASS.; 9,13's council: YOU HAVE PASSED THIS TEST, 3,000 XP to the answerer) equal; the crypt door and the test rooms not compared; main 324 (klab tr324 `g7`, `g23`-`g30`): the crypt door, the test's voice, the grating, the skeletons' roof, the treasure rooms (gems, weapons, steel, the pit) equal (dice only); the creatures' question, the minions' rooms 16-22 not compared; main 328 (klab tr328 `mn1`): the minions' rooms 16-18 equal; main 329 (tr329): the creatures' question, the swords (20, RIGHT and its pile) and room 21 equal; rooms 19 and 22 (need the sword) not compared |
| H | Ogre Base | ECL3.99 | partly | main 274: H9 bedroom, old ogre, manor guards, the meeting (H15) equal; no statement the area's events are covered; main 323 (klab tr323 `hg`): Gravnak (6,8: the offer, YES, journal 32, out to the overland) equal (the picture's phase only); the barracks, kitchens and SPIES! not compared; main 324 (klab tr324 `hT`, `hK`, `hM`, `hB`, `hD`, `hY`, `hS`): the dining room, kitchens (TALK), meat room, barracks (GREET, the sergeant), the ogre under the bed, the bodies, the table ogres' WALK PAST to SPIES! equal to their fights; main 326 (tr326 `h6`): the six ogres' won page and the agreement (Morog and Myrtani) equal; the draconians' rooms are fights |
| I | Southern Outpost | ECL2.68 | partly | main 275: tavern, bar, evil door, card players, stable; main 276: the ragged man (I4), the large force; I7, I11, I22, the children (I10), Jadefang not; main 322: I11 (the commandant's three pages to the fight) and Jadefang's LOCKED door, BASH, the green dragon (journal 22) and THEY ATTACK! equal (the dragon's animation phase only); I22's door save didn't step |
| J | Neraka City and Base | ECL2.64 | partly | main 274: Maya leads to Neraka; main 275: J7 (Sir Karl dies), the base's bedroom, passage up |
| K | Neraka Prison | ECL2.66 | partly | main 275: the LOCKED door, the jewelry trap, events 2-18 and 25 equal; the slaves (K23) not named; main 322: the Prison Lord's page equal, the fight Combat's; main 323 (klab tr323 `ks`, `kd`): the slaves' last page (GOOD WORK, ALL THE SLAVES ARE FREE., 5,000 XP: the sheet after equal) and the green dragons' lair page equal; the mobat rooms not compared |
| L | Sanction Docks | ECL3.80 | partly | main 275: the tavern and magic shop only; main 323 (klab tr323 `lw`, `lt`, lab copies of the Player's p397 save E): the warehouse (THE WAREHOUSE IS CRAWLING WITH MINOTAURS., WHAT DO YOU DO? on row 18, LEAVE) and the woman's thanks (the ring, the south pier, 4,000 XP: the sheet after equal) equal; the cell's fight, the pier and the thieves' guild not compared |
| M | Temple of Huerzyd | ECL3.81 | partly | main 275: casks, cells, books, conclave, presence, statues, inscription equal; the high cleric's chamber XP differs (dice, open); M9 trap only in the Player's play |
| N | Shadowpeople's Tunnel | ECL3.81 (events 17-28) | partly | main 275 (filed under M): the conclave (N15) and the presence (N17, journal 63) equal; main 323 (klab tr323 `nt`, a lab copy at 10,12 E): the passage's link 11,12 to 0,14 and the cave's view equal; the rest spot (N16) and the way into Duerghast not compared |
| O | Temple of Duerghast | ECL3.82 | partly | main 275: shadowperson, rich room, scrapes, tobacco, stairs, trumpets; main 320 (lab copies poked, fights won by pokes): the Dragonlance (O7: the door menu fixed, the pages and treasure equal) and Skyla (O10: equal but the treasure's items after the fight, Combat's); main 321: the arena's pages to the corpses' fight (O16) and O18's dragons' page equal; the fights Combat's |
| P | Citadel | ECL3.96 | partly | main 323 (klab tr323 `pa`, `pt`): the arrival from dragonback (the Player's o18 save I: 'I THINK WE'RE GETTING CLOSE' to the courtyard, six pages) and P13 (YOU BURST INTO THE MAIN TOWER, to the fight, Combat's) equal; the towers and P20 not compared; main 324 (klab tr324 `p2`-`p26`): the gate towers, the swarm, the bursting door, the tower's top (TAS, to its fight), the uniformed humans, the citadels and the dragons' ride, the dispirited guards equal; the treasure cache differed (1358 each against 1225: Champions' random items unbuilt); main 325: random items built, the cache **1358 each** in ours as the original (two runs each, the items by the dice); main 327 (tr327 `p20`): P20 after the tower's fight (514 each, Tas's parchment, YES's camp) equal after a fix (the parchment's reader: window 0xC9) |
| Q | Second Citadel | - | partly | main 322 (klab tr322 `qst`, `q9`): the stairway's DO YOU WISH TO GO DOWN? and Q9's uniformed humans (DO YOU ATTACK?) equal; below the stairs ours met ECL3.96's wandering castle guards and the original didn't (a RANDOM 99 roll after ten steps); the rest not compared |
| R | Kernen Square | ECL3.97 | partly | main 323 (klab tr323 `r3`, the Player's r arrival save C, patrols spent by a poke): the humans' discussion (R4's event at 11,14: journal 53, WITH YOUR DISGUISE ..., TALK, the map, journal 81) equal; the barracks, the crown, R11 and the gate not compared; main 324 (klab tr324 `rC`-`rT2`): the crown, the old dragon (journal 57), the ogres, the draconian barracks (TALK, the lantern), the humans' plot, the gate's MOVE AWAY and GIVE THEM THE CROWN, Gravnak again, the trainer equal (ours' CREATE NEW CHARACTER unbuilt, known-differences); main 326 (tr326 `g6`, [4CEB] 6): the gate's won page and THE GATE TO MYRTANI'S BASE IS SECURED. equal; main 327 (tr327 `rw`, `rh`): the three waves ([4CEB] 0) to SECURED and YOUR HOSTAGES ESCAPE to the rubble's page equal |
| S | Kernen Base | ECL3.98 (the ending) | checked | main 276: the vault's LOOK, the passage, S5 (Myrtani) pages; main 319 (S6 from a poked lab save): the roof, the won page, the treasure question, the nine pages after (VICTORY to the outpost), the saved XP, items and cells (one fix: the save count's wrap) |

**Champions: 2 checked, 18 partly, 0 not checked of 20: (2 + 9) / 20 = 55.0%.** (main 319: S checked; main 322: C, E, Q partly; main 323: B, N, P, R partly; main 324: B, G, H, P, R walked to their fights, none checked: each names a page after a fight unseen)

---

## Death Knights of Krynn

Sources: `docs/progress/deathknights-areas.txt` (story order), `docs/death-knights-changes.md` "Ours for Death
Knights" (Combat 210-221). The side areas (E-I, T-X: "no place in the story's order") are left out; none has been
compared. The revisits (C, M again) are rows of their own, as the route file lists them.

| # | Area | Blocks | Status | Evidence |
|---|---|---|---|---|
| 0 | The opening (commemoration, set fight) | ECL1.36 | checked | Combat 211: the fight's field, AIM, after the fight; Combat 212: the walk to the temple, results page "0 pixels" |
| B | Gargath Outpost | ECL1.36, 1.35 (bank) | checked | Combat 212-214: the keep, the commander, the cemetery duty, inn, shop, bar, bank and vault, Ayn, the patrol, Sir Thom (journal 8), the gate: "every frame equal" / "pixel-equal" |
| C | Kalaman | ECL1.32 | checked | Combat 215-219: greeting and lanes, the dream pavilion, the commander's square, the note, the bazaar centre, EVIL ATTACKS, Ariela's HQ, the sivak ambush, out: equal after fixes; the dragons' branch (NO) not taken (an alternative) |
| D | Vingaard Keep | ECL1.33 | checked | Combat 219-220: main street, the dread wolf, the dream merchant, the dream's walk, the hiding man, leaving: pixel-equal; Combat 224-230: training, the temple's HEAL, shops, inn, the card game, Sebas' hideout, the toughs, the random rooms, events 0, 12, 26, 38, the signs, the gangs (three fixes, Combat 229); Combat 238: the gaunt man's chain 0 to 4 (133 frames, by pokes past 1) |
| J | High Clerist's Tower | ECL2.48 | checked | Combat 220: arrival, tour, first fight, SIR DURFEY's join; Combat 221: the crypts' events, 93 pages, Sturm's tomb: "all pixel-equal" |
| K | Tunnels Beneath Tower | ECL2.49 | checked | Combat 221: the dragon and SIR GARREN, the sword, Soth's bolt and fight, YOU PROCEED INTO THE FRESH AIR: "all pixel-equal after nine fixes" |
| L | Dragon Pit | ECL2.50 | checked | Combat 231: the cave from its entry to the precipice (two fixes); Combat 232: from 12,4 on (SPARK, the temple's shapes, the nightmares, the barracks, SIR KARL, the courtyard, Maya's fall, the death dragon, the lair; five fixes); Combat 238: ECL2.50 again from the map with [4C57] 2 poked, 267 of 268 frames |
| C | Kalaman (again) | ECL1.32 | checked | Combat 237: Daine, Ariela's fight and the captive (166 frames, the state by pokes: no save holds it), no difference |
| M | Cerberus | ECL3.80 | checked | Combat 233: Cerberus at peace after the cave (seven fixes with the funeral); Combat 234: [4CA5] 1's loot and XP (fixed), [4CA5] 2 equal |
| N | Graveyard | ECL2.64 | checked | Combat 233: the funeral; Combat 234: the graveyard after it: equal |
| Q | Dargaard Keep - First Floor | ECL3.96 | checked | Combat 234: the gate (DAMAGE's save bits fixed) and the first rooms; Combat 235: the rest of the ground floor (417 frames, no difference) |
| M | Cerberus (again) | ECL3.80 | checked | Combat 233-234: Cerberus' later states compared ([4CA5] 1 and 2: the loot and XP fixed, 2 equal) |
| O | Dulcimer | ECL3.81 | checked | Combat 236: Dulcimer and Voice Wood, 206 frames equal but dice digits and one view cell (b126); Combat 237: b126 fixed (the no-wrap list by the loaded script) |
| P | Voice Wood | ECL3.82 | checked | Combat 236: the hall's voice, the rod, [4CB8] set (with Dulcimer, 206 frames) |
| R | Dargaard Keep - Second Floor | ECL3.97 | checked | Combat 236: to the second floor, 230 frames equal after the guards' DARTS fix; Combat 237: the rest (211 frames) |
| S | Dargaard Keep - Third Floor | ECL3.98 | checked | Combat 237: the third floor, Soth and the game's end (173 frames); Combat 239: the last branches, TALK at the statues, Durfey with them, the spiked doors (236 frames, dice) |

**Death Knights: 16 checked, 0 partly, 0 not checked of 16: 16 / 16 = 100%** (Combat 243 remeasured, 2026-12-26, from
Combat 224-239's entries in docs/death-knights-changes.md and the chat log: before, 5 checked and 1 partly, 34.4%).
Some states were reached by bank pokes where no save holds them (the Dragon Pit, Kalaman again, the gaunt man's chain
past 1). (Counting each area once, revisits dropped: 14 of 14.)

---

## Pools of Darkness

**Lab only** (`GBR_GAME=pools`, main chats 305-307: docs/pools-changes.md section 7); compared against pdlab from the Player's saves. The route is
`docs/strategy/pools-of-darkness.md` section 2 (the Cluebook's stretches; blocks not tied to areas in the docs).

| # | Area | Blocks | Status | Evidence |
|---|---|---|---|---|
| 1 | Phlan | ECL1.64, 1.16, 1.23 (GEO1 64, 16) | partly | pools-changes §7.8-7.9: the inn and the town's walks out of it (12-28 frames each, equal), Phlan's streets to the temple of Sune (35 of 36, the 36th the PIC's cycling, built after) the council chambers (31 frames, Sasha's audience) and a tour of block 16's signs, priest, training hall, park, Traitor's Gate and two temples (122 of 124, the other two a PIC's cycle phase) equal; block 17's streets (144 of 146, one logged) equal; main 308: the crossing's frame fixed (w17 84/84 but the PIC phase), the two shops' pages (the greeting, NO; after YES the thank-you, the shop screen logged: Combat's), the Lakeside and Spendthrift inns' insides and the Troll Toss Tavern's sign (195 frames, equal but the PIC phase, the fountain's random line and two blank DOSBox captures); a PIC's frame animation by the clock (ECL1.82's pets); Sasha's YES at block 17's 0,5 and the departure (105 frames to the fight's end, 104 equal, the treasure page logged: Combat's), then Bane's pages (party list colours on rows 5-8 differ; A SPECTRAL HAND's BIGPIC 243 now drawn and turned as the original); main 309: Kuto's gate (Sasha's escort at 0,4 W, NO and again: fixed, `exit_reads_square`; YES and the advance equal, the treasure pages Combat's) and the gate's dragons (from the overland's red tower, `p225_realm`: the tower's pages, the warriors, DRAGONS DESCEND equal; the fight's field Combat's); not yet: after the dragons' fight (YOU MAKE IT THROUGH KUTO'S GATE., the warrior) |
| 2 | Limbo | ECL1.18 | partly | §7.16 Elminster's camp (HEAL, STORAGE, MOVE ON's AERIE THORNE REALM STAY; temple's REPAIR and menu open, Combat's), §7.18 MOVE ON to Kalistes Land and the arrival (equal); later visits (before Dark Phlan) not walked |
| 3 | The Realms' overland minis | ECL1.17 | partly | main 309: the red tower's site after Marcus (26 at 5,10-11: the ruin's pages, the warriors' question) and Taydome's Keep's site (A STOCKADE ... DO YOU ENTER?) equal against pdlab but the cycled river's phase |
| 4 | Taydome's Keep (Thar) | ECL1.22 | partly | main 309: the arrival (YOU ENTER AN ANCIENT FORTRESS.), the giants' approach (SPRITE_START at 2, two SPRITE_ADVANCEs, DELAY 120 ms) and LEAVE equal against pdlab (fixed: WHAT DO YOU DO?, the area state zeroed at the load, the DELAY); main 321 (§7.25): WAIT, GREET, ATTACK to the fight, the keep's rooms (tapestries, library, tomes, training hall, barracks, the note, the man at the pot, weapons, the cloth: a fix, DAMAGE skips a member not in play, the cupboard) equal; the drow's menu, the giants' table, the voices, the parchment, the teleport note, Kimarr's pages to each fight equal; not yet: the pages after Kimarr's fight; the fights Combat's |
| 5 | Vala's cave | ECL1.37 | partly | §7.19 the giants' question and BLUFF, Vala's YES and NO (equal after GIVE_EXP's colour fix); the giants' fights (Combat's) |
| 6 | The Temple of Tyr | ECL1.50, 1.54 | partly | §7.16 the entry room, PURSUE/LOOK/IGNORE, the worship area, the meeting room; §7.18 after the ritual, the beds to the coffin and the earth elemental's page (equal); §7.28 the upper level's bell tower: the climb, the crater page, PULL ROPES and the ghostly woman's pages (equal after a fix); main 322 (§7.29): the office, the library (chaos; after the freeing, tidy and 'HOW ODD.'), the quarters and the high priest's journal (equal; the camp's CAST list: two fixes); not yet: the braziers' lighting; the fights Combat's |
| 7 | The Hill Giant Steading | ECL1.21 | partly | §7.19 the mercenaries, the training hall, the tavern (Kardal), the peddler (equal after three content fixes; funds and CREATE / CHANGE CLASSES in known-differences); §7.20 the tavern again and the kitchen (equal); main 323 (§7.36, lab copies past the barricaded door): the stench, the bellowing voices, Kardal captured (SNEAK PAST) and the rear guard's CHALLENGE equal to their fights; the dagger, the shaman and the dragons are fights |
| 8 | The Fire Giant Cave | ECL1.32 | partly | §7.19 the door page (equal after LOOK's rule); main 321 (§7.26): the hill giants' DEMAND, the plan, the loose rock and the cave-in equal (a fix: the place line after the cave-in's DAMAGE); the peephole, the assassin's offer (DEMAND), the closing door, the noise equal; main 322 (§7.30): the mage's SIT DOWN (YES, NO to the fight), the offer's ACCEPT and REFUSE, Ungleow's bag equal; not yet: the spinning floors, the coruscating light, the skull squares (rolls); the fights Combat's |
| 9 | The Dragons' Aerie | ECL1.33 | partly | §7.19 the cult's scroll (equal); main 323 (§7.38, lab copies): the pit (BURN THE CORPSES) and Modthryth's challenge (WATCH, journal 54) equal; the rest are fights |
| 10 | Thorne's Cave | ECL1.34 | partly | §7.19 the gate's question and NO (equal); the arrival square walled, main 323 (§7.38, lab copies): Raizel, the old man, the ki-rin's spirit, the prisoners (journal 72) equal; Thorne and the dragons are fights |
| 11 | Zhentil Keep | ECL1.19 | partly | §7.16 the walk to the tower's view, the barracks, MYSTIC TALISMANS (equal); main 322 (§7.35): Mabril's YES and NO (equal); main 323 (§7.36): the wounded man (the Lamp of Vigilance, to the drow's fight) equal; main 324 (§7.39): the tavern (its event needs the wall ahead 0: entered from 7,0 W; YES and NO), Bane's temple, the store (NO, YES's shop), the magic shop, the trading post's man (the MACE +4), the signs equal; the barracks' drow are fights |
| 12 | Manshoon's Tower | ECL1.48 | partly | §7.16 the front court (equal); 5,11's alarm and the tower inside behind fights; §7.20 the court's loop (47 frames, equal); main 323 (§7.37, lab copies past the court): the shaft to the Descent, the lower chamber and the necklace's treasure equal |
| 13 | The Descent | ECL1.35, 1.41 | partly | §7.20 the dark well, the wagons' ride into the keep, the fancy coach to its fight (equal, the coach with the original's roll); §7.21 the coach's ATTACK, PARLEY (the ransom and treasure: equal but the platinum's experience, Combat's) and HOLD HOSTAGE, Traned's join (equal), AREA (a fix); §7.22 the cells, the captains, the abbess to their fights, the idol's and the pillar's trapdoor, the shackles (lab copies: equal); main 327 (§7.42): the ransom refused, its fight won with the no-items cell set (2666 each, NO TREASURE: equal; the control's pile the drow's items); the pages after the other fights behind them; main 328 (§7.43): the captains' fight won, YOU FREE THE CAPTIVE! and Traned's pages equal; main 330 (§7.45): the abbess's two fights won (the sorceresses, then THE ABBESS DEFENDS HERSELF!: the share, the leave-treasure question, the pile's TAKE list) equal, a lab copy at HP 255 |
| 14 | Silk and the slave pens | ECL1.68, 1.71 | partly | §7.17 Silk's room and the guard station, the prison post (equal); §7.24 after the post's fight (Combat 244's won save) the cells' release, Silk's pages and the loot (equal); main 328 (§7.43): the dice room's fight won, its pile, the letter and journal 71 equal |
| 15 | Kalistes' Temple | ECL1.69, 1.72 | partly | §7.17 the wanderer's page, the altar, the cleansing room, the weapons room (equal); the fights (Combat's) |
| 16 | The Web Dimension's minis | ECL1.80, 1.83, 1.85 | partly | §7.17 the drider (fixed: the kept quote's colour, the figure), §7.18-7.19 the area map and its seven sites' questions (equal); main 325 (§7.40): the forest village's inside (the dagger, the cocoon and its loot: equal after a fix, TRADE TO?'s light); main 326 (§7.41): the six other sites' insides and the forest village's 4,4 and 3,4 (every page to its fight equal after two fixes: the menu question's seam, a NEW_ECL's monster flags); the fights Combat's |
| 17 | The Testing Ground | ECL1.81 | partly | §7.17 the edge, Dennia, the gates' page; §7.20 the odd east wall and the eerie chamber, the drow pair's NO, the lizard barracks to the fight (equal); §7.21 the pens at 2,10 and 13,10 (FREE THEM, LEAVE; a lab copy past the drow pairs: equal after two fixes); §7.22 the north pens, Balia's and Locaste's rooms (equal); the tests not reached |
| 18 | Kalistes' Parlor | ECL1.82, 1.84 | partly | §7.17 the chute and the brazier room, §7.18 the hall, books, food, scrolls (fixed: the items heading's colour), §7.19 the servant's mirror (equal); the throne fight (Combat's) |
| 19 | Myth Drannor | ECL1.66 | partly | §7.13 the streets, FIND_NPC (fixed), the hit's lit member (fixed); §7.15 the knights' bodies, the skeleton (fixed: GIVE_EXP, Boots, the no-XP cell), a dusty room; §7.18 the tracks, passage, fine home, the elf's LEAVE (equal); main 322 (§7.32): the narrow passage, the elf's DETECT MAGIC, the rakshasa's THREATEN HIM (journal 78) and LEAVE (equal); the rest fights |
| 20 | The Tower of Marcus | ECL1.70, 1.67 | partly | §7.18 the garden's rolls and the upper level's mosaic, closet, shrine, vines (equal); main 322 (§7.33): the bunks (equal); main 328 (§7.43): the inner court's guards won, the pile and 'OVER HERE!' equal; the other court events are fights only (Combat's); main 329 (§7.44): the pincer's fight (1.70 0x90A0, the 0x1E cell) won, its page equal |
| 21 | Moander's minis | ECL1.52, 1.51 | partly | §7.20 13,4's page to the fight, the hermit (a lab copy past two fights), the area map's three sites (equal); §7.21 the brain's four devices (LOOK, DESTROY: a fix), the woman and the captives (lab copies past their fights: equal); §7.22 the throat (the slide, the amphora) and the captives' belongings (equal) |
| 22 | Moander's heart | ECL1.53, 1.55 | partly | §7.19 the west artery with the original's encounter rolls, a wall bump (equal); §7.24 the muscle tissue, the arteries, the cornucopia and the wedge (`ht1`-`ht4`, 134 frames equal); main 328 (§7.43): Tanetal's cutscene, the fight's pile and the talisman's page equal (the experience not compared: lab); main 329 (§7.44): the interrupted rest's fight (0x95CD, the 0x1E cell) equal, its DUB! after it **fixed** (the box kept) |
| 23 | Mulmaster | ECL1.26 (map 19) | partly | §7.12 the gate, the chant, signs, recruiter, the shop's question (equal after the can-level-up colours); §7.16 the inn (equal); main 322 (§7.34): the bar, the arena's warrior (NO; YES to the coliseum's page), the pens' grating (equal); the arena's fights Combat's |
| 24 | The Cave of the Beholder | ECL1.36 | partly | §7.19 Arcam's hall of victory (equal with ours' wander roll given); main 328 (§7.43): Arcam's defenders (ARCAM HAS GOTTEN AWAY!) and his chamber won, equal; the rest behind fights |
| 25 | Dark Phlan | ECL1.64 | partly | main 315 (lab `g315/pd/dp1_H_p230_arrwon`, `o_dp1`): the dimensional gate back to Limbo and Elminster's 'A GOOD ATTEMPT!' (equal); main 321 (§7.27): the streets' pages (Gragnak, the screams, the temple's congregation, the hall's guards, Sasha paraded, the monument's NO) equal; main 322 (§7.31): the Iron Wall (KNOCK, the horn's count, the ruins), the wedding's YES and NO to the fight, Gothmenes' sneer equal; not yet: Cadorna's ritual and the fights' pages |
| 26 | The Palace of Gothmenes | ECL1.65, 1.73 | partly | §7.20 Mahasvad's false Elminster (ALLOW, DECLINE NO / YES, equal to the fight), the inner palace's LOOK and the objects of power (fixed: [0019]); §7.22 block 73's rooms from lab copies: the clock, the pool and Bane's crystal (a fix: the lit member after the WHO), the clerics, the vampires, Gothmenes' chambers and Xoham, the exhibit halls, the tapestries, the ghostly servant (equal); §7.23 block 74's library rooms (equal after a fix: the loot question's Left / Right) and the clock running out to Gothmenes' return (equal); §7.24 after Mahasvad's fight (equal), the finale at the pool (block 75): the crystal, the summons, COUNTERMAND YES and NO, Xoham's pages (equal but the pictures' animation phase and dice); the finale's fight (Combat's) |

Dave's Challenge (optional, after the ending) left out. **Pools: 0 checked, 26 partly of 26 (main 316 from pools-changes §7.11-7.20 and main 315's Dark Phlan run; every area's fights are Combat's, so none is checked yet): 13 / 26 = 50.0%.**

---

**Judgement calls the Lead may want to change:** Silver's Dungeon rows 12-13 are partly only because no doc shows
the three keys' finds (if they are in 64, row 11 drops to partly instead); Silver row 1 and the Krynn "Start" /
"opening" rows are counted as areas (dropping them: Silver 14 + 3 of 20 = 85.0%, Champions 0 + 6 of 19 = 31.6%,
Death Knights 4 + 0.5 of 15 = 30.0%); Champions' areas with several events compared but no "the rest is unseen" line
(H, K, M) are partly, since its doc never says an area is covered.
