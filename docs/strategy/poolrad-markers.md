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

M11 by the Lead (2026-11-30 12:51, from ECL4 block 10 and poolrad.md's graveyard section; veto open; one read of the script: the first check-in confirms each flag in the save); M12 on (the wilderness sweep, Stojanow, Valjevo) are written when the party reaches M11.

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

## Open

- **A floor short after every pile is found and City Hall has paid:** the Player doesn't fight bands to close it; it
  checks in with the shortfall and asks the Lead (the Lead, 2026-11-29 09:59). The projection counted a hireling's
  share; with six members each share is larger, so the floors should hold.
- **`marker.py` is tested first on party A's old saves**, where the answers are known (Kuto's rug taken: PASS; the
  Slums' leather bag missed: FAIL), before it judges the new party (Methods 10's second look).

- The floors use the route's projection; the Manual's 4,800 (M3) isn't seen in DOSBox: M3's floor may move.
- Piles proved by text depend on the Player's logs keeping the game's lines (they do: `player.py`'s logs).
