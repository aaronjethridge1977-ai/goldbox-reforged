# The Dark Queen of Krynn: the gear audit at the Tombs (Strategist 9, 2026-12-23)

Asked by the Lead (15:57), on Jeremy's note: "I glanced at the equipment on Queen. My gut tells me that we have missed a
lot. +1 at this level? Maybe... but I doubt it." And Jeremy (16:01): SIR and AXEL use sword and board (Long Sword +4,
the best shield) except against dragons (the Footman's Dragonlances, two-handed); "find all the equipment the party
should have, give it to them, and get them equipped."

**Sources.** The Cluebook's "Major magical items" list and each area's "Treasure:" lines (*book*); every TREASURE in the
area scripts (ECL.GLB blocks 6-12 read with the Pools opcode table, `glbecl.py dis ... --pools`; ids named by
`dqitem.py`'s ITEM.DAT names; *code*); the monsters' carried items (`darkqueen-monsters.md`, *record*); the party in
the Player's newest save, `dq_E_tombs524_in` (Player 525, the Tombs at 27,27; read on a copy with `dqsheet.py`); the
party as imported from Death Knights (`dq_B_trained469`); the area variables in two Caves-era saves (`dq_H_mouth_rested471`,
`dq_G_loc24_rested474`, which agree), and the Naulidis-to-Taladas save `dq_G_taladas496`.

## 1. The table: Caergoth to Luminari (and Kristophan, already passed)

| Item | Where (*book* / *code*) | Held? | Who should carry it, and what it adds |
|---|---|---|---|
| White mage scroll (Dispel Magic, Globe of Invulnerability, Mass Charm) | Caves loc 5 (ECL 6 8EE0) | held: LUNA learnt Globe and Mass Charm; Dispel Magic left on the scroll | done |
| Shield +3 | Caves loc 5 (same TREASURE) | held: SIR, readied | done |
| **Flail +4** | Caves loc 11: the otyughs' lair, then SEARCH ("you grope around in the filth": ECL 6 94DB, with a shield and a cloak) | **MISSED.** The loc 11 fight never happened: its win flag (save byte 164) is 0 in both Caves-era saves, and no flail is in any later save | **BOO** (Mace +2 -> Flail +4: +2 to hit and damage). Check READY: a Krynn cleric's god limits weapons; if WRONG CLASS, BAND, then no one |
| **Necklace of Missiles** (the Caves' one) | Caves loc 17: the old woman (ECL 6 9DCE) | **MISSED.** Her flag (save byte 176) is 0 in both Caves saves. MOONSHINE's necklace came with the party from Death Knights (another record, bonus 5) | **LUNA** (a second Fireball necklace; MOONSHINE keeps his) |
| Ring of Free Action x2 | Naulidis loc 1 and the hinge (ECL 9) | held: SIR, AXEL, readied | done |
| **Staff of Striking** | Naulidis: the dying old priest in the safe halls (heal him: ECL 9 8AE7, "Xaugur, my staff") | **MISSED** (in no save from Taladas on) | **BAND** if a cleric may READY it (a second weapon against foes her Mace of Disruption does nothing extra to); else MOONSHINE (replaces his Quarter Staff +1) |
| **Scimitar +3** | Naulidis: the dying old man, healed (ECL 9 8E07) | **MISSED** (in no save from Taladas on) | **SELIAS** if a thief may READY it (d8 against his Dagger +3's d4); else a spare (no one else gains) |
| Wand of Paralyzation | Celanost loc 13, the mages' table (ECL 7 9E4C) | held: BOO (LUNA's is from Death Knights) | done |
| Footman's Dragonlance | Naulidis loc 26, Lyzian (ECL 8) | held: SIR (AXEL's is from Death Knights) | done |
| The sea elves' presents: Elfin Chain, Trident, Cloak (plain) | Naulidis (ECL 8 A4BD) | held: SIR carries the chain and the trident | nothing to gain (plain) |
| **Prince Talhook's gear: Shield +2, Ring of Protection +2** (and Trident +2, two Daggers +2) | his record's items (*record*); he was beaten by play (Player 495, 2026-12-23 00:31) | **not taken**: none of his items is in the party from Taladas on | **Shield +2 -> BAND** (Shield +1: AC -4 -> -5). **The Ring of Protection +2 gains no one**: a ring adds no AC over magic armour (*seen*, Player 523: BOO's VIEW AC the same with and without), and the mages already wear Rings +3. Trident and daggers: no gain. *rule*: a beaten foe's items go to the treasure screen (the Gold Box rule; not seen in DQK yet) |
| Long Sword -3 (cursed) | Luminari loc 12, the spectral guardians | not taken | correct: leave it |
| Red mage scroll (Disintegrate, Mass Invisibility, Meteor Swarm), White mage scroll (Delayed Blast Fireball, Otto's Irresistible Dance, Power Word Kill), Mirror | Luminari loc 36, the fire elementals' chest (ECL 12 A4FD) | held: given by edit after L8 (Coach 35); MOONSHINE carries them; DBF and Otto's learnt; Power Word Kill left | **the Power Word Kill scroll to LUNA**, SCRIBE (she has a 9th-level slot now: Meteor Swarm is in it; MOONSHINE gets his at MU15, 182,266 XP away). dqsheet lists MOONSHINE: check SCRIBE offers it to LUNA |
| Bracers AC 2, Long Sword +4 | Luminari loc 41, the Hulder woman (ECL 12 9AB7) | held: MOONSHINE wears the bracers; the sword is AXEL's or SIR's (the other +4 came from Death Knights) | done: **both fighters now hold a Long Sword +4 with their best shield readied** (SIR Shield +3, AXEL Shield +2) and the lances unreadied, as Jeremy asked |
| Cloak of Displacement, Helm +3, Dagger +4 | Kristophan loc 2: Eshalla the hag (kiss her; then she finds the hero twice in the east end) | **not held** | **open**: Kristophan is still on the map (if the party can go back from the tombs, do it there; if not, give by edit). Helm +3 -> AXEL (no one wears a helm: AC -7 -> -10 if a helm counts over magic armour, which a ring doesn't: check VIEW); Cloak of Displacement -> LUNA (AC -3, the lowest); Dagger +4 -> SELIAS |
| Potion of Giant Strength | Kristophan loc 22, the thieves (optional, easy) | not held | open, as above (a potion: for a dragon fight) |

**Every set fight passed by edit, and its treasure** (card 17): the Caves' loc 4 (Crysia), the tunnel's 19,28, Celanost's
mage room (0,37), Luminari's L3 web, the third camp horde, L7 (the beholder war), L8 (the fire elementals), L9, L10
(the golems) and L42. **None of them names an item in its TREASURE except L8's chest** (the TREASURE before each COMBAT
holds steel, gems and jewellery only), **and that chest was given back.** None of their monsters carries an item
(*record*: the only magic-item carriers so far are Talhook and the NPCs). The steel and gems those fights would have
given are not back; they don't matter (no shop sells what we lack).

## 2. The give list (for the Player: `dqitem.py give`, then READY in the game)

In this order (each line: item, to whom, the tool's id or name):

1. **FLAIL +4 -> BOO** (`dqitem.py give ... BOO 147 --known`); READY it in place of the Mace +2. If WRONG CLASS: BAND; else back.
2. **NECKLACE OF MISSILES -> LUNA** (`... LUNA 208 --known`); READY.
3. **SHIELD +2 -> BAND** (`... BAND 108 --known`: Talhook's); READY in place of her Shield +1.
4. ~~Ring of Prot +2 -> AXEL~~: **skip** (a ring adds nothing over magic armour, *seen* Player 523).
5. **STAFF OF STRIKING -> BAND** (`... BAND 142 --known`); carried, not readied (the Mace of Disruption stays in hand); if a cleric may not READY it, MOONSHINE.
6. **SCIMITAR +3 -> SELIAS** (`... SELIAS 122 --known`) if a thief may READY it (he is an NPC: the game may not let us; then skip).
7. Inside the party (dqsheet's lines): the **Gauntlets of Ogre Power -> SELIAS** (STR 16 -> 18/00), READY; the **Remove Curse scroll -> LUNA**, SCRIBE; the **Power Word Kill scroll -> LUNA**, SCRIBE; SELIAS' five items identified (`dqsheet.py fix`).
8. **Open (Kristophan, Eshalla and the thieves):** Helm +3 (133) -> AXEL, Cloak of Displacement (48) -> LUNA, Dagger +4 (145) -> SELIAS,
   Potion of Giant Strength (247) -> SIR: by play if the city is reachable again; else to the Lead, by edit.

**What it buys:** BOO's blows +2; BAND AC -4 -> -5; AXEL -7 -> -10 with the Helm +3 if it counts; LUNA AC -3 (-5 with the
cloak) and a second necklace; LUNA a 9th-level spell to choose (Power Word Kill) and Remove Curse.

**Junk worth leaving in a vault** (encumbrance, not strength): AXEL's three Bracers AC 6 and MOONSHINE's three (no one
gains from them), SIR's plain Elfin Chain, Trident, Solamnic Plate, Long Sword +2 and Shield +1 (spares: keep one
plain +2 sword for a fight that steals weapons), the plain short bows.

## 3. "+1 at this level?" What came from Death Knights, and what a party here should carry

**The import (Death Knights' end, `dq_B_trained469`):** AXEL Long Sword +4, Plate Mail +3, Shield +2, the second
Footman's Dragonlance; SIR Plate Mail +4, Shield +1, Long Sword +2, Short Bow +3; BAND Mace of Disruption, Plate +1,
Shield +1, Ring of Protection +2, the Gauntlets; BOO Plate +1, Shield +2, Mace +2; LUNA Bracers AC 4, Ring +3, the
Wands of Fireballs, Paralyzation and Lightning; MOONSHINE Ring +3, the Necklace of Missiles. So **the fighters and the
mages came in at the game's own curve, the clerics came in at +1 and +2 and have stayed there.**

**What Dark Queen itself hands out** (the Cluebook's list, *book*): to Kristophan, +3 and +4 (Shield +3, Flail +4,
Scimitar +3, Long Sword +4, Bracers AC 2); later, Elfin Chain +4, Composite Long Bow +4, Arrows +4 (Hulderfolk),
Short Sword +4 (New Aurim), Plate Mail +3 and a Mace of Disruption (the Palace), Scimitar +4 (Bai'or), Silver Shield +3
and a Vorpal Long Sword (the Glade), Cloak of Protection +3 and Hoopak +4 (Aldinanachru), Ring of Protection +4 and a
Two-Handed Sword +4 (the Tower). **The curve here is +3 to +4.**

**The answer to Jeremy's "+1 at this level?":** he is right for the clerics. Their Plate Mail +1 (both), BAND's Shield
+1 and BOO's Mace +2 are Death Knights' gear the game expected us to replace: the Flail +4 (missed), Talhook's Shield
+2 (left on the floor) now, the Elfin Chain +4 at Hulderfolk next (AC 1 better than Plate +1, and lighter) and the
Palace's Plate Mail +3. The fighters are at the curve (Long Swords +4, Plate +4 and +3, Shields +3 and +2: AC -9 and
-7) but nobody wears a helm (Eshalla's Helm +3). The rings of protection +1 on both fighters add nothing at all over their
magic plate (*seen*, Player 523): not a gap, dead weight. **Missed in all: 4 named items (Flail +4, Necklace of Missiles, Staff of Striking,
Scimitar +3) and Talhook's Shield +2 and Ring +2; 4 more open in Kristophan.** Nothing was lost through the fights
passed by edit.

**Why they were missed** (for the method): loc 11's flail needs the otyugh fight won and SEARCH on (the Caves were
walked to the exit without loc 11); loc 17's old woman is off the route to the exit; the Naulidis staff and scimitar
are the rewards for healing two dying elves (the safe-hall missions: the healing wasn't chosen); Talhook's items stayed
on the treasure screen. Each is a "check the area's named treasure before leaving" line: the Pool route's rule 1
(`poolrad-xp-route.md`) carried to Krynn. **From here on, before leaving an area, the Player ticks its Cluebook
"Treasure:" lines** (the baseline file lists them area by area: `darkqueen-baseline.md`).
