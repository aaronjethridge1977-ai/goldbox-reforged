# Pool of Radiance: the route's markers

Gold Box Guide 15, 2026-11-29, for Jeremy (09:52: "I want a brand new party, with my modify decisions. I want the
player to check in every time it passes a marker. We need the markers well defined. The player can't just ignore the
route."). The route is `poolrad-xp-route.md`; the piles are `poolrad-treasure-xp.md`. *code*: the flags are read from
the game's scripts (ECL<n>.DAX by `tools/ecl.py`) and were checked against party A's save `p68e1/rtown8`.

## The rules

1. **Every stop ends at its marker.** The Player's next plan may start only when the last marker has **passed**
   (the tool refuses otherwise). Leaving the route needs the Lead's or Jeremy's approval, logged on the board.
2. **A marker passes when all four hold:**
   - **Piles:** every pile listed for the stop is found: by its flag in the save where the game keeps one of its own
     (`flag` below), otherwise by its text in the run's logs (`text` below: each pile's message, which shows once,
     when it's found). The fights listed are won (their flag or text).
   - **City Hall:** the area's report flag is 255 (the clerk has paid) where the stop has one.
   - **Experience:** every single-class member at or above the floor (90% of the route's projection, before the 10%
     bonus); multi-class members at half the floor in each class.
   - **The party grade:** passes (HP, gear, spells, coins, movement: `grade.py`).
3. **Check-in at every marker, pass or fail:** one entry, newest first, in `docs/strategy/route-log.md`, and a line on
   the board: the marker; pass or fail; each member's XP, level and HP; the piles found and missing; the losses on the
   way (each with its film, `losses.md`); the minutes.
   **With a party summary** (Jeremy, 2026-11-29 09:55), a table, one row a member: name, race and class, level(s),
   XP, HP now / max, AC, THAC0, the six abilities, the readied weapon and armour, the magic items carried, the spells
   memorized; below it the party's coins, the consumables (potions, scrolls, wands: charges), movement, and PARTY
   STRENGTH. From the save at the marker (`ledger.py`, `grade.py`). **On a fail the Player stops, fixes** (back for the pile,
   SEARCH on; City Hall; train) **and checks again** before going on.
4. **SEARCH on** in every area with a hidden find (`poolrad-treasure-xp.md` marks the 15): the tool sets it on entering
   the area.
5. **Flags 0x4A00-0x4A1F are shared by many areas** (each area's own scratch): never a marker's proof; use the text.

## M0: the party (New Phlan, 3:0)

A brand-new party (Jeremy, 2026-11-29 09:52): six members as party A's classes, **CON 15 or more by MODIFY** on any
member below it (2026-11-28 19:52) and **maximum first-level HP by MODIFY** (the house rule; 2026-11-29 08:17, 09:52)
and **the human fighter's Strength 18/00 by MODIFY** (Jeremy, 2026-11-29 09:59, "for now": BASH opens the Library's
barred doors at M3, 2 in 6 a try); nothing else modified. Checked from each CHRDAT record: CON (0x14) >= 15; max HP
(0x32) = the class's top die per class level 1 (fighter 10, cleric 8, magic-user 4, thief 6; a multi-class the average
of its classes' tops) + the CON bonus; the fighter's Strength 18/00. Shopped by day. **No hireling** (Jeremy,
2026-11-29 09:59: a hireling takes an equal share of every fight's experience and its cut of every coin type: Talonius'
`postcbt.pas`): the party is the six. Floor: none.

## Tier 1

**M1: the Slums (2:20), all but the troll room.** SEARCH on.
| Pile or fight | Proof |
|---|---|
| The treasure room (7,042) | flag 0x4AD6 = 255 |
| The stable's leather bag (1,400; SEARCH) | flag 0x4ACC = 255 |
| The hobgoblins over the gold, then the valuables (1,550; SEARCH) | flag 0x4ACE = 255 (250 = fight won, pile not found) |
| The loose floorboard's chest (2,300; SEARCH) | flag 0x4A83 = 255 |
| The potion man's reward (~3,400): the potion fetched from OHLO's booth and given to him | flag 0x4A81 = 255 (250 = fetched, not given) |
| The set fights but the trolls | flag 0x4ABB = 24 |
Floor: **2,800** XP. (The Lead, 2026-11-29 13:16, on Player 70's 10:20 and 12:14: the sack-of-grain fight is the troll room (ECL2 block 20 event 20), and City Hall's Slums report needs its 25th won fight once the bands stop at 15, so both rows moved to M10; the floor lowered by their shares (~590 and ~405 a member); the potion man's text goes straight to a treasure screen, so his flag is the proof.)

**M2: Kuto's Well (8:29) and Norris.**
| Pile or fight | Proof |
|---|---|
| The bandits' treasure (5,207): event 13 at **13,1 on the catacombs' map**, open only from Norris' win until the party leaves 8:29 (scratch 0x4A0F 250): take it before going home | text "YOU HAVE FOUND THE BANDIT'S TREASURE" |
| The rug's compartment (3,200; SEARCH) | flag 0x4A23 bit 4 set |
| Norris beaten; City Hall: Norris (1,250) | flag 0x4AA6 = 255 |
Floor: **5,300**.

**M3: Mendor's Library (2:15): the jar and the book.** SEARCH on (Player 58: both need it).
| Pile | Proof |
|---|---|
| The jar under the floorboards (1,200) | flag 0x4A2F bit 32 set |
| The study's book (the Manual, kept unread) | flag 0x4A2F bit 64 set |
| The gold foil (0) | text "A BOX WHICH CONTAINS GOLD FOIL" (optional) |
Floor: **6,000**. **Train** (the halls), then the check-in.

## Tier 2

**M4: the Library's basilisk.** Brass mirrors readied.
| Pile or fight | Proof |
|---|---|
| The basilisk beaten, its pile (2,000) | flag 0x4A31 bit 64 set |
| The spectre (it comes at the way out once a stacks' book is taken; reload on a drain) | flag 0x4A31 bit 32 set |
| City Hall: the Library (1,250; paid only with both: 0x4A31 & 96, ECL3 block 8 0x9DC6) | flag 0x4AC2 = 255 |

(The Lead, 2026-11-29 18:43, on Player 72: the spectre row added. The clerk lists at most three open commissions (ECL3 0xA845), so the Library must be paid before the auction is offered.)
Floor: **6,500**.

**M5: Podol Plaza (1:18).**
| Pile or fight | Proof |
|---|---|
| The auction; City Hall: the auction (1,250) | flag 0x4AB0 = 255 |
| Podol cleared; City Hall: Podol (1,250) | flag 0x4AE7 = 255 |
Floor: **7,200**. **Train**, then the check-in.

## Tier 3

**M6: Cadorna's Textile House (4:2).** Grishnak's pile (2 MU scrolls: Read Magic, SCRIBE; with no magic-user knowing READ MAGIC yet, the scrolls are written off until it is learnt at the next magic-user training).
| Pile or fight | Proof |
|---|---|
| Grishnak beaten, his pile (1,296) | flag 0x4A74 = 2 (written after his fight, ECL4 block 2 0xA722; the text goes by before a settled screen: the Lead 21:39, on Player 73) |
| The box room won, the iron box opened (13,603: the Gauntlets) | text "YOU FIND AN IRON BOX" and the treasure taken |
| City Hall: Cadorna's treasure (5,000), the Textile House (1,250) | flags 0x4AB8 = 255, 0x4AE6 = 255 |
Floor: **10,600**.

**M7: Kovel Mansion (3:14)** (moved to tier 3: Jeremy 08:49, a trial).
| Pile | Proof |
|---|---|
| The cabinets' silver and gold (75; 1,800) | flags 0x4AEB = 1, 0x4AEC = 1 |
| The caskets: pearls (5,000), gems (3,000), gold chains (2,200), gems (750) | flag 0x4A46 = 15 (bits 1 pouch, 2 chains, 4 beautiful gems, 8 pearls: ECL3 block 14; the texts never reach the log, the Lead 2026-11-30 09:09) |
| The loot, the scrolls, the weapons, the tapestries (2,400; 4,000; 3,600; 0) | flag 0x4A47 = 45 (bits 1 loot, 4 tapestries, 8 scrolls, 32 weapons: ECL3 block 14; the Lead 2026-11-30 09:09) |
| City Hall: Kovel (1,150) | flag 0x4AB2 = 255 |
Floor: **13,900**.

**M8: Sokal Keep (4:21).**
| Pile | Proof |
|---|---|
| The smithy's hammer (400; SEARCH), the gems (1,250), the stands' arms (2,000) | flags 0x4A28, 0x4A29, 0x4A21 = 255 |
| City Hall: Sokal Keep (7,850) | flag 0x4AA7 = 255 |
Floor: **15,400**.

**M9: the Temple of Bane (1:24).**
| Pile | Proof |
|---|---|
| The crushed skeleton's jewellery (6,600; SEARCH), the jewellery among the bodies (6,600; SEARCH) | text "UNDERNEATH A BROKEN TABLE", "ADMIST THE BODIES YOU FIND SOME JEWELRY" |
| The temple cleansed | flag 0x4ABD >= 254 (no reward) |
Floor: **17,400**. **Train**: the magic-users to MU5 (22,501) before M10: one western band (`poolrad-hunting.md`) or the graveyard's first piles if short.

**M10: the Slums' troll room (2:20 0,14)** with Fireball (Jeremy 08:57; the table form the Lead, 2026-11-30 12:51, on Player 76's 12:47).
| Pile | Proof |
|---|---|
| The troll room's pile (~3,900) | flag 0x4AD9 = 255 |
| City Hall: the Slums (2,700; moved from M1, the Lead 2026-11-29 13:16) | flag 0x4ABB = 255 |
Floor: NESSA at MU5; **a multi-class magic-user at half** (FAELAR passes at MU4), as the XP floors (the Lead 12:51).

## Tiers 4-6

M11 by the Lead (2026-11-30 12:51, from ECL4 block 10 and poolrad.md's graveyard section; veto open; one read of the script: the first check-in confirms each flag in the save); M12-M13 follow below (Tiers 5-6).

**M11: Valhingen Graveyard (4:10).** Before entering: every magic weapon readied (GARRET the council's Two-Handed Sword +1, +3 vs undead: wights need magic weapons), the Restoration scrolls carried, Cure Disease memorized for the mummies; the clerics TURN first; the spectres by TURN then a hasted chase (poolrad.md). **The knight's tomb before the vampire's final death** (0x4A41 = 255 stops every event, the tomb's too).
| Pile | Proof |
|---|---|
| The marble chest (7,6; SEARCH) | flag 0x4A49 = 255 (0x9EB8) |
| The scattered objects | flag 0x4A88 = 255 (0xA09F) |
| The warrior's body in the crypt | flag 0x4A89 = 255 (0xA3E4) |
| The three summoners beaten (the shadowy forms making skeletons, zombies, a wight) | flag 0x4A3C >= 3 (+1 a win: 0xA625, 0xA823, 0xAB40) |
| The knight's tomb (8,2, past the two spectres at 9,1): 8 Restorations, Plate Mail +2, Long Sword +2 (lawful good: GARRET), Shield +1, Ring of Fire Resistance | flag 0x4AF8 >= 1 (0xAD29) |
| The vampire's treasure trove | flag 0x4A4A = 255 (0xB373) |
| The vampire destroyed at his coffin (the graveyard cleared) | flag 0x4A41 = 255 |
| City Hall: the graveyard's special prize | text "SPECIAL PRIZE FOR ENDING THE GRAVEYARD MENACE" (ECL3 block 8 0xA183; if the log misses it, the Lead checks by hand) |
Floor: **30,000** (multi-class half; the Lead's estimate for tier 4's ~25,000-40,000: adjusted at the first check-in). **Train**: ALWYN to C6 before the spectres (TURN needs 16 at C6, 20 at C5).

## Tiers 5-6

M12-M13 by the Lead (2026-12-01 08:40; veto open), from `poolrad-xp-route.md` (tiers 5 and 6), `poolrad-treasure-xp.md`, poolrad.md (sections 2-4) and one
read of the scripts (`tools/ecl.py dis`): ECL3 block 8 (City Hall), ECL6 blocks 1, 25, 28, ECL7 blocks 17, 23, 26, ECL8
blocks 13, 16, 27, ECL2 block 9, ECL5 blocks 3-7. Each address is the WRITE (or the text) in the area's block named in
the marker's heading. Nothing here is checked against a save yet: the first check-in confirms each flag, as M11's.

**City Hall's reports (every M12/M13 City Hall row).** The clerk pays report n when flag 0x4AA6 + n is 254 and then
writes 255 to it (ECL3 block 8 0x9F5A, `WRITE_MEM_BASE_OFF 255, [4AA6], n`); the areas write the 254. Tier 5-6's:
Bivant 0x4AA9, the river 0x4AB3, the Zhentil message 0x4AB4, the lizard men 0x4AB5, the kobolds 0x4AB6, the nomads
0x4AB7, Stojanow Gate 0x4AB9, the end 0x4ABA. One exception: **0x4AA9 = 255 is also written for a bungled rescue**
("BUNGLING THE BIVANT RESCUE", 0x9EBB, from 0x4AA9 = 128), so Bivant's row needs its text or the fort's flag too.
Commissions that gate an area (the rest pay whether or not they were taken): **Bivant** (0xACFA writes 0x4A8C = 255,
offered once Sokal Keep is paid; the base's riders come only with it: ECL6 block 25 0x9D87) and **the Zhentil message**
(0x4A98 = 255: either the clerk's summons to Cadorna (0xAD9F, 254) and the packet in Cadorna's chambers (0xB151), or,
once Cadorna is a known traitor (0x4ABE >= 254), straight from the clerk (0xAE1E); the outpost's riders take the party
in only with it: ECL6 block 25 0x9E4C). **The clerk lists at most three commissions a visit** (0xA845): ask again
("BACK SO SOON?") until both are given.

### M12: Tier 5, the wilderness sweep (one trip, four markers)

**Order (the Lead 10:13, from Player 82's 08:46 read of ECL3 block 8 0xA845):** the clerk offers Bivant only once two of the river, lizard men, kobolds and nomads are reported, and the Zhentil message once three: so **M12b, M12c, City Hall, M12a, City Hall again**. In 8:16 the hidden find comes first (slaves still chained: the L-shaped building's 3 giant lizards open the way), then the pyramid, then the castle's duel, then the caves. **Jeremy (10:55): "The order can be adjusted as needed"**: the Player may reorder M12-M13's stops where the scripts or the fights call for it, saying why in the check-in, without asking first.

The route's one sweep from the WEST boat, City Hall once at the end. Split by the sweep's thirds so the Player checks in
inside the wilderness; **M12a-c have no floor** (City Hall pays about half the tier's XP at M12d), as M0.

**Before leaving (prep for all of M12):** both gating commissions in hand (above); spells for the hard fights (Fireball,
Stinking Cloud, Hold Person, Sleep; Haste for 8:13's throne room). Words: NOKNOK (the pyramid's level-3 door), the
dial BLUE, SAVIOR (the old lizard man), the bands' PARLAY manners (6:25 NICE, 7:26 ABUSIVE, 8:27 ABUSIVE; the best
Charisma lit). SEARCH: on in 7:23, 8:13 and 8:16 (each has a hidden find, see the rows); **off in 7:22** (its room
fights come 1 step in 2 with it on). Known dangers (poolrad.md): 7:26's driders that surprise a party destroy it in a
round; no camp in 6:28 after the night attack; 8:16 is anti-magic (no CAST, even in camp; heal by resting outside);
its lizard-man fights take 4 squares of movement; 8:13's fights give the party -2 to hit (touch spells too).

**M12a: the west: the Zhentil outpost (6:28) and the Buccaneers' base and fort (6:1).** At the outpost: the riders'
"DIPLOMATIC ENVOYS?" YES; after the night attack stay inside and walk (the patrols, then the dwarf's group, then the
commandant's: Hold Person on the leaders, Fireball; Jeremy's way, poolrad.md section 3); the gate squares don't leave,
stepping out does. At the base: PUNCH MERCHANT, RELEASE ANIMALS, the pen gate (PICK, BASH), GET HIM; at the captain's
offer ATTACK, never SURRENDER (it strips items and coins); **never flee a wave** (0x4AA9 = 128 and 0x4A8B = 128: the
rescue counts as bungled even with the boy out, ECL6 block 1 0xA862).
| Pile or fight | Proof |
|---|---|
| The packet handed to the commandant (the message delivered) | flag 0x4A59 = 1 (ECL6 block 28 0x9CCC) |
| The commandant beaten (the outpost surrenders) | flag 0x4A5A = 1 (ECL6 block 28 0xA2FA) |
| The message's report readied (leaving sets 253, 0x993C; the next wilderness step on the outpost's square 254) | flag 0x4AB4 = 254 (ECL6 block 25 0x9E6A) |
| The Bivant heir out of the pen | flag 0x4AA9 = 254 (ECL6 block 1 0xB57A; the fort's capture writes it too, 0xA7BD) |
| The fort's four waves won, the fort captured | flag 0x4A8B = 255 (ECL6 block 1 0xA7B7) |
Floor: none (City Hall at M12d).

**M12b: the middle: the nomads (7:17), Sorcerer's Island and the pyramid (7:22, 7:23).** The nomads' friendly way
only (Jeremy's): JOIN the feast, the lodging, the games, STAY AND FIGHT, the three waves (they come at 18:00 that
day: Fireball from both magic-users in round 1 of each), DESTROY THE KOBOLDS, the shaman's reward. **The camp's
script pays one of three ways, not all five piles:** friends (3,000 + 9,800), enemies (the headman's battles: 5,000 +
8,000) or FLEE at the last menu (500); and **City Hall's nomads report comes only with the feast joined (0x4A7C bit 1)
or the nomads beaten (bit 4)** (0xA1CD-0xA1F6): refusing the feast and leaving loses it. Never ATTACK THE GUARD nor
charge the camp (bit 2 turns every later scene). The pyramid: the rowboat round the river's west side (6,14);
NOKNOK; the human priest PARLAY NICE or MEEK (7:22), not COMBAT; the pumping-room slaves PARLAY NICE and freed
(**before the ruined castle**: M12c's old lizard man needs it); the fountain: DESTROY THE EQUIPMENT, then MOVE QUICKLY
AWAY at the first whine; Yarash by everything on him in round 1 (Hold Person, Magic Missile, blows; Stinking Cloud and
Fireball on the mutants); cures only in 7:22.
| Pile or fight | Proof |
|---|---|
| The kobold attacks beaten off (three) | flag 0x4A7E = 3 (ECL7 block 17 0xAFBA) |
| The last kobold fight with the headman ('THEN LET US DO IT!', 3,000), the shaman's reward (9,800: 5,000 gp, Two-Handed Sword +2, Wand of Magic Missiles) | flag 0x4A7C bit 8 set, bits 2 and 4 clear (0xB3A0), and text "THE SHAMAN WALKS UP TO YOU" (0xB3D4; bit 8 alone is also the FLEE way's, 0xB2C4) |
| The nomads' report readied (on leaving the camp) | flag 0x4AB7 = 254 (ECL7 block 17 0xA1F6) |
| The pumping-room slaves freed | flag 0x4A52 bit 1 set (ECL7 block 23 0xAAAE) |
| The storeroom's junk (~1,912; SEARCH): **three squares, each its own bit and its own pile** (event table 0x9B9F/0x9BBB: bits 8, 16, 32; ~5,736 if all three pay: **unconfirmed in play**) | flag 0x4A52 bits 8, 16, 32 set (0xA3C4) |
| Yarash beaten | flag 0x4A52 bit 4 set (0xAC35) |
| The river's report readied (Yarash dead or the pump destroyed: both call 0xAC43) | flag 0x4AB3 = 254 (0xAC53) |
Floor: none (City Hall at M12d).

**M12c: the east: the ruined castle (8:16), the kobold caves (8:13); home from the east dock (35,29).** SEARCH on in
both. The castle: **the hidden find before the duel** (the duel writes 0x4A60 = 255, 0xA45D, and the find shows only
while bit 1 is clear, 0x9EB2: after the duel it is gone); **answer NO to every hidden tunnel until the duel is won**
(taking one ORs 254 into 0x4A60, 0x9D73, and the old lizard man no longer comes); the old lizard man: SAVIOR, a
champion for the Drythh duel. The caves: in by the LARGE cave (8:27 0x9DB5 writes 0x4AC7 = 255) and **rest and
memorize in its south part before the wyvern** (no camp once the wyvern is woken or fought: 0xB428); free Princess
Fatima (she joins: an NPC takes a share of every later fight and pile: the Lead's call); the brass bottle: PULL IT
OUT, then NO (the truth) to the efreeti; the throne room's three fights with no camp between (Jeremy's plan,
poolrad.md section 3: Stinking Cloud on the trolls, Fireball on the kobolds, Hold Person on the envoys; HASTE cast in
camp at the door).
| Pile or fight | Proof |
|---|---|
| The castle's hidden find (3,450; SEARCH) | text "YOU FIND SOME TREASURE!" (ECL8 block 16 0x9EC8; its flag, 0x4A60 bit 1 at 0x9EE3, is also set by the duel and by a tunnel: not a proof) |
| The duel won (the lizard men's report readied) | text "SEEING THEIR LEADER FALL" (0xA368) and flag 0x4AB5 = 254 (0xA362; also written on leaving with 40 lizard men killed, 0x9CCF) |
| The efreeti's bottle (4,000; **SEARCH on**: the bottle shows only while searching, ECL8 block 13 0xA509; not among the 15 in `poolrad-treasure-xp.md`) | flag 0x4AD3 = 1 (0xA693; ATTACK IT writes it too, 0xA6D3) and text "SUMMON ME ONLY WHEN A VAMPIRE IS NEAR" (0xA633) |
| The wyvern beaten, its nest (~7,168) | flag 0x4A8E = 2 (0xAD4F; 1 = the wyvern fought, nest not found) |
| The throne room's three fights | flag 0x4A8D >= 3 (0xA2AA) |
| The king's guards beaten, the king dead (the kobolds' report readied) | flag 0x4A8D >= 6 and 0x4AB6 = 254 (0xA4FC, 0xA502) |
| The kobolds' wealth (6,950) | flag 0x4A8D = 7 (0xADAD) |
Floor: none (City Hall at M12d).

**M12d: City Hall (3:8), once, home from the sweep.** Every report at one visit (the clerk pays each 254 in turn).
| Report | Proof |
|---|---|
| The river (34,250) | flag 0x4AB3 = 255 (ECL3 block 8 0x9F5A) |
| The Bivant heir (17,250 + list 51: the sword and 4 Restoration scrolls, 2,000) | flag 0x4AA9 = 255 (0x9F5A) with 0x4A8B = 255 (not 128), or text "BIVANT WAS DELIGHTED WITH THE CHILD'S RESCUE" (0xA027) |
| The lizard men (14,800) | flag 0x4AB5 = 255 (0x9F5A) |
| The Zhentil message (12,750) | flag 0x4AB4 = 255 (0x9F5A); its text sets Cadorna a traitor (0x4ABE = 254, 0xA2BA), which opens M13's commission |
| The kobolds (6,250) | flag 0x4AB6 = 255 (0x9F5A) |
| The nomads (5,900) | flag 0x4AB7 = 255 (0x9F5A) |
Floor: **56,000** (multi-class half). From M11's 30,000 plus 90% of tier 5 for six: treasure ~36,300 (the nomads'
friendly way 12,800, the kobold caves 18,100, the castle 3,450, the pyramid 1,900), City Hall 93,200, set fights ~50,000
(the route's estimate, unconfirmed) = ~179,500, ~29,900 a member. **Lower than the route's 76,000-a-member line**,
which counts all five nomad piles (26,300: three ways' alternatives) and the bands' cave finds (17,500), and a seventh
share. Fatima's share in 8:13 costs each member ~700 more (not taken off). **Train** at the halls: F7 at 70,000 (one
level a visit); the casters are at their caps (C6, MU6).

**Not in M12 (optional, not counted in the floor):** the bands' cave finds: the wyvern's treasure (~10,159), "YOU HAVE
FOUND SOME TREASURE." (~2,214) (8:27), the ankheg victims' debris (625), the thri-kreen chest (~4,534) (6:25). Each is
inside a "SMALL DARK CAVE" that a wilderness step offers about 1 in 19 x 1 in 21 (ECL6 block 25 0xA0B3; ECL8 block 27
0x9EA7; coverage-areas.md), and each find's flag is scratch (0x4A13, 0x4A14): text only, if met. The ruined castle's
pool (variable, 0x4A5E) and the Pass (6:1, bought) also left out.

### M13: Tier 6, Stojanow Gate and Valjevo Castle (the end)

**M13a: Stojanow Gate (2:9).** City Hall gives Lord Urslingen's summons once Cadorna is a traitor and the gate isn't
taken (ECL3 block 8 0xAE25-0xAE9E; the gate's script doesn't test it). Buy the merchant's wagon by day (250 gp). The
towers one at a time, by surprise (the wall fight then never comes): Stinking Cloud on the bunched ettins in the
surprise round, Hold Person on the mage and the aide, fighters on the helpless; the east tower's 6th-level mage has
Mirror Image and Fireball. The patrol inside (a 6th-level fighter, 5 hill giants) parleys only with no alarm (HARASH,
or TYRANTHRAXUS). **No road out before the gate:** the town trip waits until the 16 bugbears are beaten. The east tower's
mage carries a Ring of Protection +2 (the finale's gear).
| Pile or fight | Proof |
|---|---|
| The wagon bought | flag 0x4A77 bit 64 set (ECL2 block 9 0xB014) |
| The west tower, the east tower (or both by the wall fight) | flag 0x4A77 bits 4 and 8 set (0xA2BF, 0xA3F2; the wall fight 0xA60E) |
| The gate's bugbears beaten | flag 0x4A77 bit 16 set (0xA7AE, 0xAD9D) |
| The gate taken | flag 0x4AB9 = 254 (0xA702) |
| City Hall: Stojanow Gate (22,000) | flag 0x4AB9 = 255 (ECL3 block 8 0x9F5A) |
Floor: **62,000** (multi-class half; +90% of ~40,000 for six: the towers ~16,400, the bugbears and the patrol, City Hall
22,000: an estimate). **Train** before Valjevo (Jeremy's finale: F7 F7 C6 C6 MU6 MU6).

**M13b: Valjevo Castle (5:3-5:7) and Tyranthraxus: the game's end.** SEARCH on in 5:3. The passwords route (*book*,
poolrad.md section 4): the barracks' fire giants (5:4 9,1) PARLAY HAUGHTY or SLY with no alarm (both passwords, no
fight; fight them only if a member is short of a finale level: the audit decides); 12,12's giants PARLAY (MEEK, NICE, SLY,
ABUSIVE: HARASH; HAUGHTY: TYRANTHRAXUS); the gate: bump west from 12,7, RHODIA. **Leave the Bane chapel's two crossed
swords and the offering box (5:6: NO)**: either sets 0x4A6A bit 2 or 1, and from then on 12,12's giants attack, the
gate answers THIEF for good and patrols cry BLASPHEMERS (the swords are alignment-locked anyway). The alarm: no camp
off a safe square while it rings (cure with spells and walk on). The false Tyranthraxus (5:5): parley past him (MEEK /
NICE). Avoid the medusa room and the upstairs trap door. The finale (5:7): Genheeris's deal is the Lead's call (an
NPC: a share; Jeremy's win went without him); the 12 guards with Hold Person on those touching a member and clouds on
those touching ours, blows on the held; Haste, Prayer and Bless in the guards' last rounds; READY a guard's Ring of
Protection +3 on everyone; fighters in party slots 1-3, casters 3rd-5th; the vote: everyone ATTACK; no caster in his
reach. His fear: members of levels 0-3 paralysed, 4-5 weakened.
| Pile or fight | Proof |
|---|---|
| The loose stone (600; SEARCH) | flag 0x4A65 bit 8 set (ECL5 block 3 0xA498) |
| The well's sword (800: Long Sword +2, the Flame Tongue) | flag 0x4A65 bit 32 set (ECL5 block 3 0xAFB8; text "AND YOU FIND A SWORD!", 0xAE5B) |
| The false Tyranthraxus's treasure (4,200, talked past or fought) | flag 0x4A65 bit 64 set (ECL5 block 5 0xAABF talked, 0xABE6 fought) |
| The chapel's swords and box left (a check, not a pile) | flag 0x4A6A bits 1 and 2 **clear** (ECL5 block 6 0xA7B0, 0xA857 set them) |
| The 12 guards beaten | flag 0x4A6D bit 4 set (ECL5 block 7 0xA620) |
| Tyranthraxus destroyed: **the game is won** (PROGRAM 8 at 0xA82A; the party is walked out to New Phlan, 0xA82D-0xA903) | flag 0x4ABA = 254 (0xA815) |
| City Hall: the end (270,000), "CONGRATULATIONS! YOUR QUEST IS OVER!" (ECL3 block 8 0xA421: play may go on) | flag 0x4ABA = 255 (0x9F5A) |
Floor: **65,000** before the final report (multi-class half; +90% of ~25,000 for six: the guards 16,440, the piles
5,600, Tyranthraxus; an estimate); the final report adds ~45,000 a member (270,000 / 6): reported at the check-in, not
gated. **Where the game ends:** at Tyranthraxus's death (ECL5 block 7, PROGRAM 8, the original's win); City Hall pays
the last report after it and says play may continue (clearing the remaining monsters). The route ends there.

**Not in M13:** the 5:3 giants' room pile (300, 0x4A65 bit 16, only if they are fought), 5:3's 11 gp (SEARCH, 0x4A6C,
a bit set by the square) and 5:6's 20 gp pile: worth under 400 together; the chapel's swords (2,400) and box (1) are
the route's tier 6 numbers but are left on purpose (above): tier 6's treasure is 5,600, not 8,300.

### Open questions

1. **The nomads' piles are alternatives** (ECL7 block 17): the route's and the treasure chart's 26,300 sum three ways
   of the same scene; the friendly way pays 12,800. The chart and the tier 5 projection want fixing (the Lead).
2. **The pyramid's storeroom may pay three times** (three squares, bits 8/16/32 of 0x4A52, each its own TREASURE):
   unconfirmed; the first check-in reads 0x4A52 and the log.
3. **The bands' cave finds** (17,500 in the route's tier 5) are random sites, and their flags are scratch (0x4A13/14):
   whether they reset on leaving (and could be found again) is unconfirmed. Left out of the floor.
4. **The efreeti's bottle needs SEARCH on** (0xA509 tests 0x6DCA): the treasure chart's list of 15 SEARCH finds misses it
   (and 8:13's crippled kobold, 0xAAEA, journal only). Is 8:13's SEARCH-on safe (does it raise its encounters)? Not read.
5. **Fatima and Genheeris:** each joins as an NPC and takes a share; take them or not (the Lead / Jeremy).
6. **The set-fight XP (~50,000 in tier 5, the Stojanow and Valjevo fights)** is the route's estimate, not counted from
   the monsters here; the M12d, M13a and M13b floors move with it (and with M11's 30,000, itself an estimate).
7. **0x4A9A is shared:** the river's cleaning (7:26 0x9AEB -> 0xAF3B) writes 0x4A9A = 255 on the first 7:26 step after
   0x4AB3 >= 254, and City Hall uses the same cell for the council's special meeting (the Valjevo commission, 0xAEA5:
   skipped once it is 254+). ECL5 never reads 0x4A9A, so Valjevo should open anyway; the meeting scene (and anything
   the engine ties to it) may be lost. Unconfirmed.
8. **Order in the sweep vs. the route:** M12a-c follow the route's west-to-east order; Jeremy's own run took the pyramid
   first and the Buccaneers and outpost after a City Hall visit. The only hard orders found: the pyramid's slaves before
   8:16; 8:16's hidden find before its duel and no tunnel before the duel; 8:13's rest before the wyvern and the nest
   after it; the gating commissions before 6:1 and 6:28; never flee 6:1's waves.
9. **The final report (270,000)** after the win: whether the Player goes back to City Hall for it (the game is won
   before it) and whether M13b's check-in counts it (Jeremy).
10. 0x4A5A, 0x4A59 (6:28) and 0x4A7E (7:17) are read by one area only in ECL1-8 (grep of every block); M11's caveat
   stands: the first check-in confirms each flag in a save.

**The Lead's answers (08:40, veto open):** (5) **Jeremy (08:53): Princess Fatima and Genheeris may be taken** ("That shouldn't matter in the long run"; their XP share is accepted). (9) After Tyranthraxus, the Player goes back to City Hall
for the final report and M13b's check-in counts it (Jeremy 08:53: "Absolutely": the party may go on into Curse). (6) The floors are estimates: the first check-in of each marker
adjusts them, as M11's. (2), (3), (7): confirmed or not at the first check-in in a save, and written here then.
(1) The chart and the projection are corrected by the next guide run (Lead's queue).


## Open

- **A floor short after every pile is found and City Hall has paid:** the Player doesn't fight bands to close it; it
  checks in with the shortfall and asks the Lead (the Lead, 2026-11-29 09:59). The projection counted a hireling's
  share; with six members each share is larger, so the floors should hold.
- **`marker.py` is tested first on party A's old saves**, where the answers are known (Kuto's rug taken: PASS; the
  Slums' leather bag missed: FAIL), before it judges the new party (Methods 10's second look).

- The floors use the route's projection; the Manual's 4,800 (M3) isn't seen in DOSBox: M3's floor may move.
- Piles proved by text depend on the Player's logs keeping the game's lines (they do: `player.py`'s logs).
