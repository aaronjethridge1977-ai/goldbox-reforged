# Secret of the Silver Blades: the plan for party A

Written by Player 129 (2026-12-05) for Jeremy's review before the Player starts Silver Blades (Lead's note 07:57,
Jeremy's ideas Decisions 07:20). **Nothing here has been played.** Built on `docs/strategy/silver-blades.md` (the books
processed by Gold Box Sources 2), the guide (`docs/playbook.md`, the Gold Box method, steps 1-11), the Cluebook and the
Adventurer's Journal (the OCR in the lab), Talonius' Silver Blades rebuild v1.3 (read only, nothing copied: every rule
below is in our words), the game's own files (read, never committed) and party A's end save in Curse,
`p2start/p128h_won`.

Each fact carries its source: *code* (the rebuild or the game's data), *book* (Cluebook or Journal, page), *seen*
(read from a save or seen in DOSBox), *players* (online players), **open** (nobody has checked it). Riddle answers and
passwords stay in `.lab` (Jeremy, 2026-11-21): where the route needs one, it says "the answer from `.lab`".

## Jeremy's answers (2026-12-05 08:57, 08:58) and what they change (Player 130)

**Q1-Q7 as recommended.** Two changes, which overrule the lines below where they differ:

- **No ability gain from any item carries.** Party A is exported from Curse with every ability item put away (the
  Girdle, both Gauntlets, the Ioun Stones), so each member arrives at their own scores: **DURGIN STR 18/00, DEX 13;
  ALWYN WIS 16, DEX 14; TOMAS INT 13; FAELAR CHA 17**. So the Strength byte trap below is gone, and **ALWYN never gets
  Heal or Harm in Silver Blades**: her own Wisdom is 16, and no item in the game raises Wisdom (section 3a). The castle
  plan leans on the **Disintegrate scrolls** (the mayor's, Mine 5's), **Globe of Invulnerability scrolls**, Magic
  Missile and the weapons (section 4's Dreadlord lines read without Harm).
- **The Player gets replacement items in Silver Blades** (08:58): every ability item in the game, where it is and who
  gets it, is section 3a: **the Black Circle HQ's Girdle of Giant Strength (STR 23) goes to DURGIN** at stretch 3.
- **The demi-humans: check first** (what a new character starts at; the hard fights with and without FAELAR and DURGIN):
  section 1a, on the board to design. **No stretch is played before Jeremy's answer.**

## Jeremy's answers (2026-12-05 10:17, 10:21) and what they change (Player 131)

- **FAELAR is replaced by a new human ranger, KELVAN; DURGIN stays** (10:17; section 1a's option (b)). KELVAN was made
  in Silver Blades' own creation (*seen*, Player 131): human male, neutral good, ranger 8, 200,000 XP; **the first roll
  kept** (no reroll, no MODIFY): **STR 18/75, INT 13, WIS 14, DEX 13, CON 17, CHA 14; 78 HP; THAC0 11; AC 10**; no
  items, no money. FAELAR was taken out with REMOVE CHARACTER FROM PARTY (his `FAELAR.WHO` written; nothing dropped).
  KELVAN takes FAELAR's planned gear (the mayor's Gauntlets first: 18/75 -> 18/00); FAELAR's spell jobs (Fireball,
  Haste, Minor Globe) are NESSA's (section 4). KELVAN gets no 10% bonus (INT 13, WIS 14).
- **ALWYN's Wisdom 16 -> 17** (10:21: as a human player would, by MODIFY if the game allows it, else by save edit).
  **The game's MODIFY refuses her** (*code*: it opens only for a character whose XP is exactly 0, 66,667, 100,000 or
  200,000 and who has never changed class; *seen* twice: ALWYN chosen, the menu comes straight back; KELVAN chosen, the
  MODIFY screen opens). So by save edit: her record's bytes 0x14 and 0x15 (Wisdom's base and current) 16 -> 17, nothing
  else (lab `p131/wis_edit.py`, its log, the record backed up); her sheet shows WIS 17 and the game's own save kept it.
  **Heal and Harm come back at cleric 11** (675,001; the chart's marker 2): **Harm is an option on the Dreadlord**
  again (section 4).
- Saves: `p2start/p131a_ranger` (slot B: KELVAN in, FAELAR out, ALWYN WIS 16) and **`p2start/p131b_alwyn17`** (slot C:
  the same with WIS 17; the run's start).

**Stretch 1 played (Player 131, *seen*):** the save began before the intro: the mayor's texts, "EACH CHARACTER RECEIVES
2500" (+2,750 with the 10% bonus, KELVAN +2,500, DURGIN +1,250), his twelve items as listed below and 20 gems. DURGIN
trained to thief 10 (HP 50); nobody else has the XP yet. **Money: the armoury's APPRAISE buys gems at their full value,
paid in platinum** (15 gems of 5-2,500 gp: 677 pp = 3,385 gp; 5 kept); the town list bought (below) and 571 pp shared.
**The mayor's magic-user scroll is Stone to Flesh, Disintegrate and Lightning Bolt:** not scribed (NESSA knows Lightning
Bolt; the 6th-level two are kept as scroll spells for the castle). **NESSA's book has no Minor Globe** (4th level:
Confusion, Dimension Door, Fear, Fire Shield, Fumble, Ice Storm): she scribes it from the HQ library's or Mine 2's
scroll. **The old man (2,9)** gives his scroll (then the Cloak) only on a 36% roll, once a town visit (*code*: ECL1.16
0x97A1; none this visit): try on every return. KELVAN's druid spells at 8: Detect Magic, Entangle, Faerie Fire,
Invisibility to Animals (one slot: Entangle). Slots: ALWYN 6/6/4/2/1 (WIS 17), TOMAS 6/6/3/2/1, NESSA 4/4/3/2/2. The
ACs in town: GARRET -1, DURGIN 3, ALWYN 3, TOMAS 3, KELVAN 4 (banded, the Halberd +2 two-handed until the Well's Long
Sword), NESSA 6. Town squares (GEO1 block 16's events): the training hall 7,6 (door from 7,7), the armoury 14,6 (from
14,7), the temple 10,9, the vault 7,9, Marcus 14,11, the old man 2,9. **`p2start/p131d_s1_done`** (slot E: camp at
3,9, every caster memorized and rested).

**Stretch 2 played (Player 132, *seen*):** the mayor's archway (3,0) to the Well (1,1); script id 16 -> 33 at the
crossing. **The faction fight (4,1): DUCK** (three swashbucklers and a Banite priest, three held by one Hold Person):
all eight Well 22 items, as listed in section 3; GARRET Plate +2 and Long Sword +2 (his Plate +1 to TOMAS, Long Sword +1 to
KELVAN), ALWYN Banded +2, Shield +2, Mace +2, TOMAS Shield +2, Mace +2, the Necklace, NESSA the Wand. Random bands on the
way: Black Circle troops (twice), Banites (twice: their cleric's Hold Person killed a held ALWYN once: reload). **The
hatchlings (5,5)** cost a reload (two deaths, blades only) and were won on the third try with Resist Fire on all six
(KELVAN unconscious, not dead). **The sub-adults (6,6):** Resist Fire, Prayer, Hold Monsters held two of three; won (NESSA
unconscious at the end). **The Ancient Red Dragon (7,7):** Resist Fire, Hold Monster held it, one blow; won twice (the
first win was lost to a reload: an assassin raid on a rest in town killed three). Its hoard: **Bracers AC 4 (NESSA),
Composite Long Bow +2 (KELVAN), Potion of Speed (GARRET)**, 2,000 gp, 1,000 pp, 100 gems, 6 jewellery shared. The Well
asked for gems: declined (Q4). **The old man's scroll is Protection from Dragon Breath** (seen in the lost timeline;
none in the kept one's two visits). The plain Plate Mail the bands carried (400 gp, 450 lb) was left: it would have
cost movement before the dragons (take-rule exception, judgement). The ACs after the stretch: **GARRET -2, DURGIN 2
(Shield +1), ALWYN -1, TOMAS -1, KELVAN 2 (Shield +1, banded: plain plate drops him to movement 6), NESSA 4.** XP about
367,500-433,000 (no training: the next marker is after stretch 3). **`p2start/p132a_s2_done`** (slot F, in town at
10,8, healed at the temple, every caster memorized; **don't rest in town**: rest in the Well).

**Stretch 3 played, first half (Player 133, *seen*):** from `p132a_s2_done`. **Marcus's guards** (14,11, STAY then NO:
seven BC Lords, held and cut down; 6,725 XP each): DURGIN and KELVAN took Plate +1 and Long Sword +2, the other sets
sold (~54,000). **Marcus's house** (15,10: an 8d6 trap, then three cockatrices, three fire giants, two medusae; 18,759
XP; one reload: DURGIN dead, ALWYN stoned): a medusa's gaze is turned only by a READY mirror (the shield comes off).
**The assassins** (15,12, six Fire Knives, 4,486 XP; one reload: two dead of their poison): held first, no damage.
After them a rest in town is safe. The old man (2,9): no scroll. **The Ruins** (on foot from the town's east exit; the
Well's three portals read dead from the Well): the sub-adult red dragon and two hill giants (6,144; Shield +2 KELVAN,
Ring of Protection +2 NESSA, a Wand of Fireballs, Flail +2); **the bier** (sub-area 3, 8,15, SEARCH: Leather +5 and
Dagger +2 DURGIN, the Protection from Dragon Breath scroll NESSA; then **"outraged Banite clerics"**: three rogues, two
swashbucklers, two Banite clerics, two Banite priests; 3,376; four tries, see the Inbox: their Hold Person plus one
hit kills); **the insane prelate's band** at sub-area 6 (5,5) (four swashbucklers, three ogres, two Banite clerics;
3,891; one reload, TOMAS dead; won by FIX and PfE/Bless/Prayer one square before it, at 6,0); **the Ancient Red
Dragon** at sub-area 9: met one step N of (0,3) ("an old red dragon challenges": FLEE puts the party at 0,3), Resist
Fire on all six, one Hold Monster, 6,268 XP; Long Sword +2, **Cloak of Displacement (NESSA, AC 0)**, a ring (TOMAS),
the Amulet ("you also find an amulet": no item in any pack: a flag); the Plate Mail +2 (450 lb) stayed (nobody could
carry it). Random bands on the way: minotaurs, hill giants, ogres, crocodiles, BC troopers and warlocks. Not yet: the
Black Circle HQ (Ruins location 14), so no training yet. Saves: `p2start/p133a_guards`, `p133b_marcus_house`,
`p133c_assassins`, `p133d_ruins_dragon2`, `p133e_bier`, **`p133f_ancient_dragon`** (slot H, Ruins sub-area 9 at the
dragon's square, healed by FIX, the casters' spells partly spent: REST before the HQ). NESSA carries coins: movement 3
(bank them in town).

**Stretch 3, the Black Circle HQ (Player 134, *seen*; stopped at the practice room, to the Lead).** The HQ door is **Ruins sub-area 8, (0,2) facing
S** (the Ruins script's blocked-exit table: sub-area 8's exit 255 runs NEW_ECL 34; the party appears at HQ 8,0). Inside
(ECL1/GEO1 block 34; the Cluebook's pp.9-11 map matches the GEO events): the gate guards attack at once (the BC are
hostile since Marcus); bands are rolled on entry (guard posts and the gate: 2-5 troopers, 1-4 veterans, 1-3 warlocks,
1-2 necromancers; 6 to 19 seen), so **reload until a small band, buff, Magic Missile the casters first** (a hit caster
loses its spell), holds on the fighters. **Resting:** the Ruins check for an interruption only every 160 rest ticks
(~13 hours) at 30% (the Ruins' on-rest sets 7ED2 = 12 x 4CF4 - 120, 7ED3 = 5 x 4CF4 + 20; 4CF4 = 2 here; the rebuild's
rest loop), so a rest at the HQ door works with a reload on interruption; **walking a spent party through the Ruins
does not** (three wipes and two deaths to road bands). Once the commander's office (10,5) is taken, **its teleporter
(10,6) opens the Well's building 16 portal**: HQ office <-> Well (14,14) <-> Well (1,1) <-> town archway (3,0); the Well
is a safe rest (its dragon dead). Done: the gate (try 4 of a reload series), the guard post (9,5), **the commander**
(BC Lord, 4 troopers, 3 veterans, 2 necromancers: two Long Swords +2, Bracers AC 6 x2, Short Sword +1, Mace +1, a mage
scroll, 30 gems, 4 jewellery), the office (key, journal 16, 45), the secret door (8,4: LOOK with the key), the locked
door (8,7: DURGIN picks it; it relocks after a reload), the alarm, the clerk twice (SOOTH HER: journal 69, 55, 49, 40),
the flame sphere (3,10: TOMAS's Dispel Magic, 50%), **the magic mouth** (1,12: 4 veterans, 2 lords, 2 necromancers, a
wizard; they start 5-10 squares off: NESSA's two Fireballs on the casters in round 1; won on the third try). Feeblemind
(necromancers) was cured free at the temple (HEAL). In town: all coins to the vault (POOL at 7,9), spares sold (~59,000:
five Bracers AC 6, Shields +1, leathers, spare maces and swords; Leather +5 and Dagger +2 kept), the old man (journal
17, no scroll). **Trained early** (everyone eligible; the marker's levels): GARRET fighter 10, ALWYN and TOMAS cleric
10, **NESSA MU 11, learning Minor Globe of Invulnerability** (it stops the casters' Lightning Bolts; Dimension Door is
on the library's scrolls, to scribe). DURGIN (210,312: thief 11 at 220,001) and KELVAN (300,763) not yet. Party order
now GARRET, DURGIN, KELVAN in front, ALWYN, TOMAS, NESSA behind (KELVAN lost every turn behind). Left: the practice
room (7,9: 5 veterans, 2 lords, 3 necromancers, a wizard, mixed in among the party at the start; **every path south
runs through it**; lost six tries before training), the library (7-8,12-13: scrolls, no guards), the illusion (9,15),
the guard posts (10,11), (12,10), the hatchling pool and the Inner Sanctum (13-14,14-15). Saves: `p2start/p134a_gate`,
`p134b_post`, `p134c_commander`, `p134d_town`, `p134e_mouth`, `p134f_trained` (in town, rested), **`p134g_office`**
(slot J: trained, rested, at the Well's portal square 14,14; LOOK, then the portal puts the party in the HQ office).
**The practice room after training:** about 31 tries in all (some never reached the fight: lab script faults), every real
fight lost or reloaded: the eleven start mixed in among the party, so Fireballs and Stinking Clouds hit friends, and the
necromancers' Slow and Charm and the lords' blows drop a front-liner in round 1 or 2; Prayer, Bless, Protection from Evil,
Enlarge and Minor Globe did not change that. **HASTE is not on the camp CAST list** (camp shows only spells that can be cast
outside a fight), so it has to be cast in round 1. Open to try (the Lead's call, board 2026-12-06): Haste in round 1, then Hold
Monsters on the lords; KELVAN and DURGIN trained first (DURGIN needs ~10,000 XP more, from road bands); or the fight
QUICKed by the game's own AI to compare.
**The practice room won (Player 135, 2026-12-06, the Lead's (a), *seen*):** from `p134g_office`, camp buffs as before
(PfE, Bless, Prayer, Enlarge on GARRET, Minor Globe; no camp Haste), then in round 1 **NESSA's HASTE on the party's
middle member, her two Hold Monsters, and both clerics' Hold Person on the lords first, then the necromancers and the
wizard, then the veterans** (lab `p135/pplan.py`); melee on the held. **Won on the first try both times** (the second a
replay after an unsaved loss): nobody dead (a front-liner dying at the end, unconscious after it). The loot: Bracers AC 6
and three AC 4, two Long Swords +2, seven Shields +1, two Plate Mail +1. **Save at once after a win in the HQ:** a camp
FIX in the practice room drew a guard band (5 troopers, 2 veterans, a warlock, 2 necromancers: "GUARDS ATTACK!") on the
spent party: GARRET and TOMAS dead, reloaded. **The library** (7-8,12-13): a clerical scroll and two mage scrolls, no
guards; NESSA's spellbook already holds Dimension Door (read in memory; Lightning Bolt scribed from her own scroll).
Saves `p2start/p135a_practice` (slot I, at 7,9 after the win), **`p135b_well`** (slot I: rested at the Well 14,14).
**The illusion, the guard posts and the hatchling pool (Player 135, *seen*):** the illusion's band (a wizard, four
troopers) killed ALWYN on the first try; won on the second with Hold Person from both clerics and NESSA's Fireball
(`p135c_illusion`). The guard post (10,11) and its second band (warlocks, necromancers, a veteran) fell to the same
opening: NESSA's Hold Monsters, both clerics' Hold Person, melee on the held (`p135d_post1`, `p135f_post2`; rested at the
Well between, `p135e_well2`, `p135g_well3`). **The pool is entered from (14,11) by stepping south: its prompt ("THE POOL IS
FULL OF RED DRAGON HATCHLINGS!") is on (14,12).** Eight hatchlings (11 HP each) breathe before round 1; camp buffs as at
the practice room plus Resist Fire on GARRET and KELVAN, then NESSA's Haste and Hold Monsters, melee: **won on the first
real try, nobody dead** (DURGIN at 4 HP; 1,246 XP each; no treasure; `p135i_pool`, slot I, on 14,12). **Don't rest by the
pool:** a camp REST on (14,12) drew a second hatchling band on the unbuffed party (NESSA dead: reloaded); with reloads on
an interrupted rest (rest.sh) it went through on the next tries. **Every pool square holds a fixed band** (rerolls don't
clear it): (14,13) had three hatchlings, won at once (`p135l_pool2`); rested and fixed there (`p135m_rested`).
**The Inner Sanctum (14,14), stuck (five losses, request to the Lead 2026-12-06 17:15):** the entry text ("YOU'VE ENTERED THE
INNER SANCTUM ... MAGES AND SOLDIERS PREPARE TO DEFEND THEMSELVES", ATTACK / RETREAT); the thirteen start **at range**,
bunched in two rows. The practice room's opening (holds first) lost three times (holds missed, the fighters ran alone into
the bunch); Fireball first lost twice (the casters raised Minor Globes, and their spells dropped the party in a few
rounds). Twice the spell row read another spell than the one `cast.sh` asked for: check the lab's pick first. Lab
`p135/sanct.sh`, `splan.py`.
**Player 136 (2026-12-07), on the Lead's (a), five more real losses (*seen*):** the spell-row doubt was the foes' own
casts (a foe's SPELL row has no AIM row under it); `cast.sh` picks right (filmed: HASTE three times, FIREBALL twice). In
every try **the foes' casters threw three to five area spells (Lightning Bolts, Ice Storm, then Feeblemind, Charm Person,
Minor Globes) before the party's first cast went off**, on a party still in its 3x2 entry block; NESSA was usually hit
before her turn (no CAST). (1) fighters on GUARD: wiped in round 2; (2) fighters stepping apart: no square farther from
the party that wasn't nearer a foe, round 1 lost GARRET and ALWYN; (3, 4) the whole party walking west behind the wall row
(y 10) out of the casters' sight: the bolts still reached them (DURGIN, then GARRET and KELVAN down), and NESSA's Ice
Storm found no target; (5) GUARD and stay: five down in round 1. One QUICK look (not a try): the computer-run party
wiped too, killing one necromancer and one wizard. XP now (record offset 300): GARRET 534,381, DURGIN 216,671 (thief 11
at 220,001, fighter 9 at 250,001), KELVAN 308,488 (ranger 9 at 325,001), ALWYN 468,618, TOMAS 485,874, NESSA 469,872.
(b), training DURGIN and KELVAN, adds one level each (about +15 HP in all) against 100+ damage a member in round 1:
back to the Lead (board, 2026-12-07). Lab `p136/sanct2.sh`, `tplan.py`, logs `f_t1-5.log`.
**The Inner Sanctum is open (the Lead, 2026-12-07 05:15, option (2)):** left with its Girdle for later; stretch 4 first;
back once trained and better armed (Mine 1's Plate +3, the Ring of Fire Resistance, the Temple's Shields +3), then (3)'s
loadout (NESSA's Minor Globe on herself, the clerics' Dispel Magic on the casters' globes), up to 5 tries. Until it is won
the Black Circle's road bands go on and the mine's guards come back (Cluebook p.11, event 25).

**Stretch 4 played, first part (Player 137, 2026-12-07, *seen*):** from `p135m_rested`. Out of the HQ by the office
teleporter and the main gate (8,0 N: Ruins sub-area 8, 0,2). **The mine entrance is Ruins sub-area 8, (3,12)** (event 59,
squares 3-4,12-13; a step E from 2,12): its guards (2 minotaurs, 3 BC veterans, 2 necromancers; their number grows by one
kind each visit while the Sanctum stands) won on the second try (the first: NESSA dead, reloaded); a road band (4
veterans, 3 necromancers) on the way, won at once (three Bracers AC 4). A second rest outside the mine drew Banites (three
dead, reloaded). **"DO YOU GO INTO THE MINE?"** puts the party on the temple level (GEO2 49, ECL2 51) at the wheel lift
(3,3). **The temple's guard post** (8 displacer beasts, 8 minotaurs; a step S of 3,6 lands on 5,12): one try, nobody
down (fighters on GUARD round 1, NESSA's Fireballs and Ice Storm at range, then Haste). The doors (5,15 S) open the
Temple (GEO2 50, ECL2 52): **Derf** (14,2: TALK, NO to interrupting) gives journal 18 and **the Ring of Tyr**; the
locked door to the treasury (7,11 S) would not pick, BASH opened it; **the treasury (10,12): 200 gems, 50 jewellery**;
**the Silver Blades' cache (15,13)**: Shields +3 to GARRET and DURGIN, Chain +3 to TOMAS (same AC as his Plate +1, 150
lighter), three potions and the Hornet's Dart kept, Bracers AC 4 sold; the gateway (2,15) goes to the Well's building 5.
**Trained** (town hall): DURGIN thief 11, KELVAN ranger 9 (+9 HP); spares sold (~150,000: the coins came as **17,800
platinum, which loaded KELVAN to movement 3 and blocked every TAKE** until pooled and left; keep coins out of packs).
**Mines 1-4 are one folded map** (GEO2 48, ECL2 49; lab `mines.py`, `mgo.py`): pressing forward into a type-1 wall
moves the party to another square and half (0x4C6B) by per-level tables; checked on every step walked. **Mine 1's dead
adventurer is (1,1), half 0** (event 1): Plate +3 and Shield +3 (ALWYN, AC -4), Long Sword +3 and the Ring of Fire
Resistance (GARRET), Arrows +2 (KELVAN), staff piece 1 (+10,000 each). **Mine 2's chest room is (10,2), half 0** (room
event 0): the trapdoor at (1,3) is on the only path (SEARCH on: "AVOID TRAPDOOR"); DURGIN disarmed the chests: Periapt of
Health (DURGIN), Wand of Fireballs (KELVAN carries it: NESSA is at 16 items), Potions of Speed and Giant Strength
(GARRET), Elixir of Youth, a mage scroll; staff piece 2. Wanderers every 20-40 steps on levels 1-2 (displacer beasts,
minotaurs, centipedes; umber hulks at fixed squares: Hold Monsters, then melee); TALK failed twice. **The Temple rests
safely** (lift to TEMPLE, 7 steps S, ENTER). XP now: GARRET 606,006, DURGIN 250,137 (**fighter 9 is due**), KELVAN
355,820, ALWYN 540,243, TOMAS 557,499, NESSA 541,497. KELVAN's sheet shows INT 3 and WIS 3 with a star (a
necromancer's Feeblemind?): cure at the temple in town. Last save **`p2start/p137u_mine2_chest`** (slot H: Mine 2,
10,2, half 0). Next: Mine 3 (Boots of Speed, Mace +4; the guarded rooms 32-36), Mine 4, the Temple to rest.

**Stretch 4 played, second part (Player 138, 2026-12-07, *seen*):** from `p137u_mine2_chest`. To town (lift to TEMPLE,
7 S, the doors; the Temple's gateway 2,15 to the Well's 3,3; the Well's 1,1 to the town archway 3,0): **KELVAN's INT 3 /
WIS 3 was Feeblemind** (base 13 / 14 kept): the town temple's **HEAL** (10,9) lifts it, even at full HP (*code*,
temple.pas's CureWounds kind 4); **trained** DURGIN fighter 9 and KELVAN ranger 10 (the hall offered it at 355,820);
rested in camp at 7,7. Back the same way (the Well's 3,3 portal to the Temple's 2,15; the Temple's door N of 8,0 to the
temple level's 5,15; 7 N to the lift). **Mine 3's wyvern lair is room event 2 at (7,10), half 0** (Cluebook 31; 8
wyverns, 39 HP): the first try lost KELVAN (no aim list for NESSA's Fireball), the second won with nobody down (fighters
on GUARD, NESSA Haste, 2 Hold Monsters, then Fireball / Ice Storm): **Boots of Speed** (GARRET, movement 18), **Mace +4**
(ALWYN), Ring of Protection +2 (spare: **a Ring of Protection gives nothing over magic armour**, seen on KELVAN, and
NESSA wore one already), Trident +3, the Hornet's Nest dart, a potion; 52 gems and 5 jewellery shared; staff piece 3.
**Mine 4's pouch is event 40 at (8,11), half 0, unguarded** (Cluebook 41; avoid the umber hulks' squares 5,0 and 15,4):
**Ring of Protection +3** (NESSA, AC -1; her old ring is a spare), 11 gems, 3 jewellery; staff piece 4. Wanderers on 3:
minotaurs (8), displacer beasts, giant spiders, all melee wins. Guarded rooms (32-36, 42-47) left. XP: GARRET 638,700,
DURGIN 265,906, KELVAN 387,363, ALWYN 572,937, TOMAS 590,193, NESSA 574,191. Last save **`p2start/p138g_mine4_pouch`**
(slot H: Mine 4, 8,11, half 0, full HP; NESSA's area spells partly spent). Then rested at the Temple
(`p138h_temple_rested`). **Mines 5-8 run on ECL2 50 over the same GEO2 48 map** (the lift's ECL2 48 picks 49 for levels
1-4, 50 for 5-8, 51 for the temple; 0x4C05 = level - 5; `mines.py` takes `MECL=50`, `mgo.py` picks it by level).
**Mine 5's box is room event 4 at (14,12), half 0** (Cluebook 51; "SEARCH"): the Stone of Good Luck (DURGIN carries it
until NESSA has room), the cleric scroll of three Raise Deads (ALWYN), two mage scrolls; staff piece 5. The only way
there passes **(11,14), half 0: umber hulks** (4; NESSA's two Hold Monsters held three, then melee, nobody down). A band
of 4 margoyles and 4 gargoyles on the way left DURGIN dying: **the fight goes on while a figure is dying; BANDAGE is in
the DONE menu of a member next to him** (GARRET stepped beside him; a cure spell needs touch range). Last save
**`p2start/p138j_mine5_box`** (slot H: Mine 5, 14,12, half 0, full HP; NESSA's Hold Monsters, Haste, one Magic Missile
spent).
**Mine 6 (the Lizard King), *seen*:** the throne room is **room event 5 at (14,14), half 0**; the only way there runs
over **the barricade (event 6, 5,1, half 0)**: with the Ring of Tyr "THE GUARDS HAVEN'T NOTICED YOU YET", ATTACK bashes
through and moves the party to (12,7), half 1, into 8 giant snakes and 20 lizard men (won on the first try: Cloud
Kill, Fireball, Ice Storm, the clerics' Hold Person on the lizard men; afterwards the square is "A DAMAGED BARRACADE"
and passable both ways); then **three lizard-man patrols (8 snakes, 8 lizard men; events 14, 35, 58 at 14,3, 14,9 and
9,15, half 0; they come every time while the king lives)**, all won with Hold Person and melee. Two reloads on the way
for wandering bands near (14,4) (7 minotaurs and 4 giant slugs: three members unconscious, no cleric standing; then 5
margoyles and 2 basilisks: three members turned to stone). **The king** (the king, 10 giant snakes, 10 lizard men; from
13,14 step E, ATTACK): try 1 lost TOMAS (reloaded: a cleric), try 2 won with nobody down (fighters on GUARD round 1;
NESSA's three Fireballs and two Ice Storms on the snakes, Cloud Kill on the lizard men; Hold Person and Hold Monsters
on the king). Loot: **Eyes of Charming** (KELVAN), **Necklace of Missiles** (ALWYN), 45 gems and 7 jewellery shared;
the Ring of Tyr opens the cage (3d6 to everyone): **Vala joins** (HP 100, AC -2) and staff piece 6. Last save
**`p2start/p138u_vala`** (slot H: Mine 6, 14,14, half 0, full HP; NESSA's area spells and the clerics' Hold Person
spent).
**Mine 7, *seen*:** the dead Black Circle mage is **room event 1 at (13,2), half 0** (SEARCH): the **Ring of Wizardry**
and **Bracers AC 3** (NESSA, AC -2; her two spare Bracers AC 4 to Vala to carry), Quarterstaff +3, the three wands,
two potions; staff piece 7; then **six umber hulks** (first try lost TOMAS, reloaded; from a save beside the room, won:
fighters on GUARD round 1, TOMAS holding back, NESSA's two Hold Monsters, Haste, Fireballs; two members unconscious,
cured). An unavoidable hulk ambush at (0,5) on the way. **Mine 8, *seen*:** **Oswulf's tomb is room event 2 at
(7,10), half 0, unguarded** (the entrance at 15,1 needs the Ring of Tyr): **Banded Mail +5** and the **Cloak of
Displacement** (GARRET: AC -7, movement 24; his Plate to Vala), the Long Sword +3 (vs. giants; ALWYN carries); **staff
piece 8: "YOU HAVE FOUND ALL OF THE PIECES"**. A hulk ambush at (9,3) on the only way (the other at 6,3 and the medusa
patrol at 13,2 avoided). **The tools' party is 7 figures with Vala** (lab `np.py`; Vala fights on her own). XP after
Mine 8: GARRET 721,138, DURGIN 299,154, KELVAN 466,860, ALWYN 642,773, TOMAS 672,631, NESSA 656,629. Last save
**`p2start/p138zb_mine8_done`** (slot H: Mine 8, 7,10).
**Stretch 4 finished (Player 138):** on the way back six wyverns killed NESSA once (reloaded; the second band, nine
cockatrices and four minotaurs, won with Haste and Hold Monsters, no area spells: they start among the party). **Derf
(14,2) mends the staff when all eight pieces are found** (flag 0x4C86; +60,000 each; "YOU ARE NOW SILVER BLADES"); tgo
paged through his text. In town: **trained GARRET fighter 11, ALWYN and TOMAS cleric 11** (ALWYN's first 6th-level
slot: Heal); **the vault (7,9) holds 40,798 platinum, 2,008 gold, 689 gems and 114 jewellery**: DEPOSIT, then POOL puts
every member's coins, gems and jewellery in at once; Player 137's 17,800 platinum is there, not lost. Spares sold at the
armoury (14,6) and the takings banked (a shop keeps sale money in its pool: SHARE it, then the vault's POOL). Vala
carries the Plate, two Bracers AC 4 and scrolls (her row was out of the sell tool's reach). Last save
**`p2start/p138zd_town_banked`** (slot H: town 7,8, rested, every caster memorized). Next: stretch 5 (Mines 9-10).
**Stretch 5, Mines 9-10 (Player 139, *seen* and *code*: ECL2 51):** the lift's script (ECL2 48) loads ECL2 51 for
levels 9-10 only once 0x4C70 is set ("an impenetrable wall blocking the ninth level"); **Mines 9-10 run on ECL2 51 over
GEO2 49, the temple level's map** (0x4C05 = level - 9; the temple level is 2). The way in is **Mine 8's malfunctioning
teleporter, room event 0 at (10,2), half 0** (ENTER): 25-30 damage each, Mine 9 (13,3) half 1, **ten umber hulks**
(+10,000 each once). On the way from Mine 8's lift the fold passes (6,3), **a hulk ambush (event 12, once: four
hulks)**: won, nobody down. Phase spiders (seven) on the way poisoned KELVAN dead (reloaded). The ten hulks: won on the
first try (NESSA's two Hold Monsters, Fireballs, Ice Storms; the fighters on GUARD round 1; DURGIN and ALWYN
unconscious, nobody dead). **The force wall's artifact is event 2 at (3,0), half 0** (38 steps from the landing by the
fold; CHARGE): **five gargoyles and five margoyles**, won on the first try, nobody down: "YOU FIND THE MAGICAL ITEM
THAT GENERATES THE BARRIER AND DESTROY IT" (0x4C70 = 1). The lift is event 61 at (3,3). Mine 9's other events (*code*):
gargoyle-margoyle patrols at events 9, 30, 43 (7-9 of each and a basilisk), gem bags at 4, 21, 22, 25, 33; half 1 has
only wanderers. **Mine 10 (*seen*):** the lift now goes to 9 and 10. **The only way from the lift (3,3) to the breach
cavern (event 63 at 13,15, half 0) runs through all six patrols** ("THE MINE AHEAD IS BLOCKED BY A GROUP OF MONSTER
GUARDS": events 4 at 11,0; 11 at 7,2; 8 at 9,1; 43 at 0,11; 24 at 1,5; 50 at 6,12; each once: 8-16 of a kind (cockatrices,
margoyles, ...) with **four medusae and two basilisks**). Avoid the gas squares (events 16, 23, 35, 55; 3d6+12 each;
TOMAS's canary warns) and the hulk ambushes (26, 32). **Patrol 1 was won three times with ALWYN stoned; patrol 2 once
with five stoned (reloaded).** **A mirror readies only in a free hand** (*seen*: NESSA's stayed NO until her readied
wand was put away; the others' take the shield's place: GARRET AC -3, ALWYN 0, DURGIN, KELVAN, TOMAS 2); *code*: a
medusa's gaze (effect 59) is turned back on her by a target carrying effect 72. **With mirrors on all six, patrol 2
(12 margoyles, 4 medusae, 2 basilisks) and a band of eight medusae right after were won with nobody stoned.** (The
reflection itself isn't in our fight log: one win, not yet proof.) **The town temple's Stone to Flesh is free**
(*seen*: ALWYN, with no coins carried; *code*: temple.pas charges nothing). Patrol 3 (centipedes) won on the first try, patrol 4 (giant
spiders) on the second, patrol 5 (phase spiders) and 6 (medusae) won; wanderers between them (an umber-hulk breakout,
a margoyle-gargoyle band) all won, nobody stoned or dead. **The breach cavern, event 63 at (13,15), half 0** ("A GROUP
OF MONSTERS POUR THROUGH THE OPENING": **8 medusae, 16 margoyles, 8 basilisks**) won on the first try, KELVAN
unconscious only (0x4C7D bit 16 set; 0x4CD9 = 0: the hole, event 62 on (15,11)-(15,14), walked into, leads to the
Dungeon, ECL2 64). **Stretch 5 finished.** XP after: GARRET 818,532, DURGIN 344,634, KELVAN 557,589, ALWYN 734,100,
TOMAS 770,025, NESSA 754,023. The mirrors stay readied (shields carried): put the shields back where no gazer is
expected. Last save **`p2start/p139z_m10_breach`** (slot H: Mine 10, 13,15, half 0, full HP; spells partly spent).
**Stretch 6, the Dungeon levels 10-7 (Player 140, *seen* and *code*: ECL2 64 on GEO2 64):** the first block is **one
16x16 map with four levels side by side** (10: x 0-3, 9: x 4-7, 8: x 8-11, 7: x 12-15; 0x4C87 the level shown); the
stairs are a press into the wall on the riddle squares: (3,0) N to 9, (7,15) S to 8, (11,0) N to 7, (12,0) N to ECL2 65
(stretch 7); (15,7) E is ECL2 68 (the Drider Base, Player 141's correction: not the seven worms, which are in ECL2 66); (0,12-15) W is Mine 10. **The four
riddles, answered** (+20,000 each): YOUR HEART (3,0), YOUR WORD (7,15), YOUR BREATH (11,0), RIVER (12,0). **The
teleporters** (+30,000 each on first find): level 10's (3,6) to the Well's (8,14) and back; level 8's (8,11) to the
Well's (1,8); the town by the Well's 1,1. Fights: **level 10:** six driders (2,13-14; five tries: their round-1
Lightning Bolts kill a cleric before NESSA acts; won by Fireballs, the fighters charging), four driders and a medusa
(0,6; first try), two medusae and two basilisks (1-3; first try), **the portal's six driders, two necromancers and a BC
wizard (1-2,5-6; lost four, a fifth with a lab fault, then won at once with NESSA's Death Spell** after training her to magic-user 12: the
"Dungeon 6" loot, three Bracers); **level 9:** the torture illusion (6-7,2-3: five driders, two necromancers, a medusa;
won; **TOMAS was feebleminded**: no CAST or MEMORIZE, the cleric's Heal spell doesn't lift it, the town temple's HEAL
does), its loot **Plate Mail +3 and Shield +3 (TOMAS, AC 0)**, a Composite Long Bow +2 (KELVAN); **five pyro-hydras**
(4-5,9-10: Resist Fire on four, Hold Monsters, Ice Storms, Cones; won on the first try, twice); the gas trap's treasure
(5,13; the trap went off unseen, small damage); **level 8:** a mage and six basilisks (8,10; ATTACK; the level's map);
**level 7:** five umber hulks (12-13,13-14; first try), **the Brass Key** (12,15; the Amulet shows it; +25,000). The
gyno-sphinx (12,6-7) left alone (optional; her tithe is 10% of the money). **Trained** (town hall, by level 8's
teleporter): NESSA magic-user 12 (Death Spell learnt; on an earlier trip), GARRET fighter 12, DURGIN thief 12, ALWYN and
TOMAS cleric 12; KELVAN not yet. XP after: GARRET 1,017,084, DURGIN 442,383, KELVAN 700,057, ALWYN 932,652, TOMAS
967,907, NESSA 952,575. Reloads: 13 (eight lost fights, one lab fault, two round-1 restarts, two replays for floor loot). Last save
**`p2start/p140zh_town_trained`** (slot H: town 7,7, rested, every caster memorized at the new levels). Next: stretch 7
(ECL2 65 by level 8's teleporter and the stairs, or level 7's (12,0) north).
**Stretch 7, the Dungeon levels 6-1 and the Drider Base (Player 141, *seen* and *code*: ECL2 65, 66, 68):** ECL2 65 is
levels 6-3 side by side like 64; riddles WATER (7,10), SILENCE (8,15), WIND (3,9), FIRE (13,9: on to ECL2 66); level 4's
teleporter (6,3) links to the Well's (14,8). **Won in 65:** hulks, medusae, medusae and ettins, the caged sphinx freed,
driders and ettins, two fire-giant bands, **the Silver Key's six hydras** (Bracers AC 2 to NESSA, a Wand of Paralysis),
mages and medusae, the armory (hulks, then hydras: Shield +4, Plate +3 to KELVAN, Long Sword +3, Flail +4 to TOMAS).
**Trained** in town: KELVAN ranger 11, TOMAS cleric 13, NESSA magic-user 13 (Globe of Invulnerability). **ECL2 66 level 2
won:** hulks, a patrol, **the blind mage (AGAINST; password NACACIA; his cache at 12,6: Quarterstaff +4, Darts +3,
Scimitar +4, Staff Sling +3, a wand)**, the trap illusion, six hydras' treasure, five fire giants and three
necromancers, the screaming image. **Set aside (Lead asked, board 11:21): level 1's door guards (3,15: 7 ettins, 3 BC
necromancers, 2 BC wizards), nine losses**; they stand before the Gold Key's worms and the crevasses' tunnel (ECL3 80).
**ECL2 68 is the Drider Base** (64 level 7's (15,7) E; not the worms): Sir Deric joined (Chain +3 from the chained
skeleton, AC 0); the iron golem (10,7; WHO IS THY MASTER: DREADLORD; it asks every pass) killed; the guard station's
eight BC veterans won; **the meeting room (5,9: 6 veterans, 5 driders, 4 necromancers), the only way to the summoning
room (Sir Deric's mission), three losses, set aside.** XP: GARRET 1,259,228, DURGIN 548,498, KELVAN 952,454, ALWYN
1,097,590, TOMAS 1,277,102, NESSA 1,261,770, VALA 2,046,296, SIR DERIC 604,386. Every pack is full (16): sell on the next
town visit. Saves **`p2start/p141ak_d1_door`** (before the door guards) and **`p2start/p141ap_db_guardst`** (slot H: the
Drider Base 6,8, after the guard station). **Player 142 (the Lead's plan, board 12:50):** the door guards won (camp
Haste on the party, a Fireball aimed where its burst caught the casters and none of ours); level 1's guards at (1,10)
won (6 fire giants and 3 BC wizards: the giants held first, Ice Storm); **the Drider Base's meeting room won** (Death
Spell, then Fireball on the driders; Hold Person on the necromancers). **Set aside for the Lead (board 17:10): the Gold
Key's four purple worms** (five wins, each with a fighter swallowed whole) **and the summoning room** (1,7: 4
necromancers, 8 driders, 8 veterans; two losses). Saves `p2start/p142e_d1_rested2` (level 1, 1,10, rested) and
`p142h_db_rested2` (the Drider Base 5,9, rested). **Player 143 (the Lead's 17:14 answer): stretch 7 finished.** KELVAN
and DURGIN moved to the back (ALTER ORDER); **the Gold Key's four worms won** (try 2, none swallowed; +50,000 each from
the key), **the seven worms (0,14) won** (try 4); town: coins banked, spares sold, **GARRET 13, ALWYN 13, TOMAS 14,
KELVAN ranger 12** trained (DURGIN, NESSA not ready). p142h was a separate branch (before the door guards), so **the
Drider Base was replayed** in this line: Sir Deric, the golem, the guard station (try 1), the meeting room (try 5),
**the summoning room (try 2): Sir Deric's mission done** (*code*: its flag is read nowhere else). Save
**`p2start/p143p_db_rested`** (slot H: 68 (1,7), rested). Next: stretch 8 (the crevasses' tunnel, ECL2 66 (2,15) S
-> ECL3 80) after a town visit (every pack full: 11 Bracers +4 to sell).

**Player 144 (2026-12-09): town, then stretch 8's route.** The Drider Base to town (lab `db2town.sh`, *seen*): 68
(7,15) **S** (not W: "YOU ARE ABOUT TO LEAVE THE COMPOUND", YES) -> 64 level 7 (15,7); S -> level 8 (11,0); the
gateway (8,11) -> the Well (1,8); the Well's (1,1) portal -> town (3,0). Sold at the armoury: 5 Bracers +4, NESSA's
spare Bracers AC 3 (+7), a plain plate, sword, crossbow (~38,000); quarrels discarded (worthless); SHAREd and banked.
VALA's 4 Bracers +4, 2 Bracers +6 and Bracers +7 stay with her (an NPC can't sell). **Not ready to train:** NESSA
(MU 13, 1,353,134 XP), DURGIN (fighter/thief 9/12, 586,654). ALWYN can't READY his spare Shield +3 (refused
silently). Save `p2start/p144b_town_sold`.

**Stretch 8, the Western Crevasses (ECL3 80; *code* the block's events, *book* Cluebook pp.37-39, coordinates [x,y]
with x past 99 on the map's second page: `[4C6B]`=1).** Arrival from the Dungeon at **1 [88,90]**. Then east:
**2** [93,88] a scream; **3** [127,88] the packet of documents (the clerk's letter, journal 69); **4** [144,82] tracks
east (a ranger: KELVAN); **5 [132,77] a remorhaz** (one, swallows whole: kill it fast; Magic Missile, Fireball, the
fighters; 10 gems, 3 jewellery, 4 magic items) in the smooth red corridor north; **6** [151,82] the tracks split;
**7** [142,68] a closer scream; **8** [161,62] the captors went due east; **9** [158,56] the clerk screeching;
**10 [146,50] the kidnappers: 5 BC Lords (monster 69) and 3 BC Wizards (66)**: won, the clerk joins (journal 44) and
"leads" north and west. Her way: **11** [114,48] a pouch (60 gems, 4 jewellery; an *on-square* fight first per the
code's TREASURE 60,4 + COMBAT), **15** [76,39], **16** [67,38], **17 [68,27] the teleporter**: she jumps in and is
gone (the stretch table's "the clerk rescued"); following her (NEW_ECL 33) lands in the Well with gems and her note.
Side rooms on the way (optional, XP): **12** [133,42] voices east -> **13 [143,36] 5 frost giants and 3 BC wizards**
(ATTACK / EAVESDROP / LEAVE: eavesdrop first, they spot the party: ATTACK or FLEE); **14** [142,30] rubble. **The
village's door:** back east past **19** [181,65] (bodies) to **20** [193,74] or [182,97]: **2 BC mages, 3 BC Lords,
3 legionaries, 2 legion wizards** (the BC attack, 30 gems, 3 jewellery); **21 [200,79]: 3 frost giants and 9
mastodons, then 3 BC Lords, 2 legionaries, 2 BC wizards, 1 legion wizard** (75 gems, 1 jewellery, 4 items); **22**
[248,86] the teleporter to the Well's building 14 (the way home); **23 [248,87] the Frost Giant Village's door**
(NEW_ECL 81: stretch 9). **18** [0,38] is the exit west to the Ruins (not needed). Wandering: BC wizards and lords,
cloud and frost giants, griffons, sub-adult white dragons, worgs, mastodons; fleeing is pursued until an arch; no
safe rest ("the more difficult the level, the less likely"). **Order:** buffs (Resist Cold as well as the usual), 1
-> 5 (remorhaz) -> 10 (kidnappers) -> 11 -> 17 (the clerk's escape; don't follow: the Well), then east 19 -> 20 -> 21
-> 22 (home to sell and train) -> 23. The walker: the area is an `LOAD_AREA_MAP 80` map, not a 16x16 GEO block:
`tgo.sh` doesn't know it yet (the lab's first job in it).

**Player 144 played (2026-12-09):** the walker built (`cplan.py`, `cgo.sh`, `cwalk.sh`; README "Player 144"); the
documents (3), **the remorhaz (5) won** (try 1, buffed), **the kidnappers (10) won** (try 1): **the clerk freed**
(journal 44); her teleporter not followed (it only drops the party in the Well). Wanderers every few steps (one
reload: VALA dead to 6 BC lords). **The BC fight 20 ([192,74], local (5,3) on page P1Q0, entered by the warp from
(1,15) E): five losses** (one unbuffed; four with Haste, Bless, Prayer and round-1 restarts, two with the casters
spread): the four casters start 11-15 squares off, out of our aim lists; their Ice Storms, Lightning Bolts and Hold
Monsters drop the party in 3-4 rounds. **Set aside for the Lead** (board). Save **`p2start/p144t_80_bc20door`** (slot
H: (1,15) facing E, rested, the warp into the fight one press away). Left: fight 20, then 21 ([200,79]: frost giants and
mastodons, then the BC force), the village door (3,5) E.

**Player 145 played (2026-12-09):** Player 144's losses came from NESSA having no attack spell memorized (her free
slots read 5 1 5 3 6 0); all spells learned (22 hours' rest), and the lab's spell picker now pages (the Globe sits on
page 2). The Lead's pull-back can't be done here: the party starts in a closed pocket whose openings lie behind the
foes. **Fight 20 in nine tries: three wins (tries 2, 7, 9), each with two or three dead** (VALA held and killed first
in most; ALWYN or TOMAS among the dead each time), six losses. **Set aside for the Lead again** (board). Save
**`p2start/p145b_80_memorized`** (slot H: (1,15) facing E, rested, all spells learned).

## In short

- **Party A imports whole but naked:** levels, XP, HP, ages and spell books carry; every item and coin is lost
  (*code*). Nobody but DURGIN can train at once. ~~FAELAR is at both his limits~~: **replaced by KELVAN, a new human
  ranger 8** (Jeremy 10:17, above). DURGIN is the only thief: every trap is his.
- **The Strength byte trap:** DURGIN arrives with STR 24 (the Girdle's, kept in the record's current byte) but loses it
  for good at the first Enlarge or Girdle/Gauntlets change: no Enlarge on DURGIN, ever.
- **Experience comes from treasure, as in Pool** (a gem 250, jewellery 2,200), **the scripts' quest awards** (each
  member gets the whole award: ~700,000 a member, over half of it in the Dungeon's riddles, keys and teleporters) and
  the fixed fights: **about 1.6 million a member in all** (section 2, the XP chart, Player 130). Training is one level a
  visit and loses the rest: **back to town to train after every big find**, three times in the Dungeon.
- **The route is the Cluebook's** (twelve stretches; the gates force the order). Front-line AC goes from -1 in town to
  -6 in the mines and **-10 at the Dreadlord's door** (Curse's last fight was faced at 2 to 3).
- **The castle plan rests on scrolls:** Globe of Invulnerability (Marcus's shop, the HQ library) on every magic-user,
  Disintegrate (the mayor's and Mine 5's); Harm from cleric 11 (ALWYN's WIS 17, Jeremy 10:21). The Dreadlord can't be held,
  burnt, frozen or Death-Spelled.

## Open questions for Jeremy (each with a recommendation)

| # | Question | Options | Recommendation |
|---|---|---|---|
| Q1 | **The play level** (ALTER, LEVEL): monsters' HP is x0.5 at Novice, x1 at Veteran, x1.5 at Champion (*code*) | Novice ... Champion | **Veteran**: the game's default, what the Cluebook's advice is written for, and the original as shipped |
| Q2 | **Ability gains by export:** the import keeps an item's gain (the record's current byte). Party A's own readied items carry anyway (DURGIN's STR 24, ALWYN's WIS 17). Should the Player also *move* items in Curse before exporting (e.g. the Girdle onto GARRET, a Wisdom stone onto TOMAS for Heal at cleric 11)? | (a) export as party A stands at `p128h_won`, Dust worn off; (b) re-arrange the Curse items first | **(a)**: what a player finishing Curse would carry; (b) is a known trick that game-plays the import |
| Q3 | **The racial effects:** Silver Blades reads no Curse effects file, so DURGIN loses his dwarf bonuses (Con save, +1 to hit, the giants' defence) and FAELAR his elf Sleep/Charm resistance unless a `<name>.SFX` is supplied. DURGIN's own file renamed carries his correctly; FAELAR's would turn into confusion | (a) no `.SFX` (as the importer gives); (b) DURGIN's renamed, FAELAR none; (c) (b) plus a made FAELAR file | **(b)**: the players' documented way (the transfer guide), with the game's own bytes; (c) is a save edit |
| Q4 | **The riddles and passwords** (the Dungeon's spirit, the blind mage, the castle's golems): answer from the Cluebook (in `.lab`) or fight / pay the Well 100 gems | answer / fight | **Answer**: the route is the Cluebook's and the answers give more XP than the golems (*book*, p.23) |
| Q5 | **Vala** (mine 6): a 13th-level fighter NPC with Silver Long Sword +3, Silver Shield +3, Chain +3; she takes a share of every find while along | take her / leave her | **Take her** (the Cluebook: "a very good idea"; she knows the castle, p.43): the lost share is small against her sword |
| Q6 | **Optional fights:** the ten remorhaz (village 17), the seven purple worms (Dungeon 68), the Drider Base's golem room (27), the Prison of Delight (Sanctum 8) | fight / skip | **Skip** the remorhaz and the seven worms (nothing named there); the golem room and the Prison **only if the XP chart says the levels need them** |
| Q7 | **Marcus's shop before he is gone** (4x price: 12,000 gp a Globe scroll) | buy at 4x early / wait for the townsmen's 3,000 | **Wait**: the Globes are needed only from Oswulf's gate on, long after Marcus |


## 1. The import of party A

**Done and seen in DOSBox (Player 130; the tables below are Player 129's reading, kept; where they differ, this
paragraph wins).** Exported from Curse as Jeremy's answer says: every ability item and DURGIN's Flame Tongue put
away (its effect would have read in Silver Blades as permanent immunity to electricity), saved, then REMOVE CHARACTER
for each member, which writes `NAME.GUY` (the 422-byte record), `NAME.FX` and `NAME.SWG`. The won save refuses BEGIN
ADVENTURING, so DURGIN's Dust of Disappearance could not be rested off: it arrives as 104 minutes of Silver Blades'
"magically highlighted" (temporary). Only DURGIN's effects file was carried (`DURGIN.SFX`, Q3 (b)): his dwarf effects
keep their meaning. Imported with ADD CHARACTER, CURSE, in the order GARRET, DURGIN, ALWYN, TOMAS, NESSA, FAELAR; **every
sheet matched Curse's**: GARRET F9 405,630 XP 90 HP STR 18/00; DURGIN F8/T9 162,777 49 HP STR 18/00 DEX 13; ALWYN C9
339,867 64 HP WIS 16; TOMAS C9 357,123 49 HP; NESSA MU10 345,758 50 HP; FAELAR F7/MU9 184,385 42 HP, OKAY; all AC 10,
no items, no coins; the spell books equal by name (ALWYN 35, TOMAS 35, NESSA 36, FAELAR 19). Saves: `p2start/p130a_export`
(Curse J, items put away, with the `.GUY` files) and `p2start/p130b_sbimport` (Silver Blades A, the party in town,
untrained). *seen*

### Party A as it left Curse (`p128h_won`, *seen*: the six records decoded byte by byte)

Abilities as permanent / current where they differ (the current one is what an item adds). Everyone at full HP, no
drain, no bad status.

| Member | Race, sex, alignment, age | Class and level | XP | HP | STR | Other abilities |
|---|---|---|---|---|---|---|
| GARRET | human M LG, 40 | fighter 9 | 405,630 | 90 | 18/00 | INT 15, WIS 16, DEX 12, CON 16, CHA 14 |
| DURGIN | dwarf M NG, 82 | fighter 8 / thief 9 | 162,777 | 49 | **18/00 / 24** (the Girdle) | DEX **13 / 16** (Gauntlets of Dexterity, an Ioun Stone), INT 13, WIS 18, CON 15, CHA 15 |
| ALWYN | human F LG, 43 | cleric 9 | 339,867 | 64 | 16 | WIS **16 / 17** (an Ioun Stone), DEX 14 / 15 (Gauntlets), INT 15, CON 15, CHA 14 |
| TOMAS | human M NG, 42 | cleric 9 | 357,123 | 49 | 18/00 | INT 13 / 14 (an Ioun Stone), WIS 16, DEX 14, CON 15, CHA 15 |
| NESSA | human F NG, 50 | magic-user 10 | 345,758 | 50 | 15 | INT 16, WIS 18, DEX 14, CON 16, CHA 13 |
| FAELAR | elf M CG, 201 | fighter 7 / magic-user 9 | 184,385 | 42 | 18/27 | INT 15, WIS 13, DEX 13, CON 15, CHA 17 / 18 (an Ioun Stone) |

**Spell books** (*seen*): ALWYN and TOMAS know every cleric spell of levels 1-5; NESSA's book holds 36 spells of levels
1-5 (Cone of Cold, Cloudkill, Feeblemind, Hold Monster, Ice Storm, Fire Shield among them); FAELAR's 19 (Fireball,
Haste, Minor Globe, Hold Monster among them).

### What Silver Blades does with them (*code*: the rebuild's import, saveload.pas and chargen.pas; not yet seen in DOSBox)

| | What happens |
|---|---|
| **Kept as they are** | name, race, sex, alignment, age, class, every class level, **XP (no cap, no raise to level 8)**, maximum and current HP, rolled HP, saving throws, thief skills, status, **both bytes of every ability** (permanent and current) and both Strength percentiles |
| **Worked out again on loading** | THAC0, attacks, saves, thief skills, spell slots (clerics by the *current* Wisdom, magic-users by the current Intelligence), AC, movement |
| **Limited** | only the permanent Strength byte, to the race's maximum (18 for all three 18-Strength males): nothing changes for party A |
| **Lost** | **every item, all money** (GARRET's and TOMAS's 1,056 platinum each: nothing carries, nothing is given), every memorized spell, every effect (Curse's .FX file is not read) |
| **The spell book** | copied, except a few Curse spells whose numbers Silver Blades reuses (Animate Dead, Restoration, the magic-user's Bestow Curse): party A knows none of them, so **its books carry whole** |
| **Party rules** | at most six player characters (plus two NPCs); party A passes |

**The Strength byte trap (and the other ability gains).** An ability raised by a readied item lives in the *current*
byte, and the import copies it. So **DURGIN arrives with STR 24 if he is exported wearing the Girdle**, ALWYN with WIS
17, and so on, with no item. But Silver Blades works Strength out again from the permanent byte whenever a Girdle or
Gauntlets of Ogre Power is readied or put away, Enlarge or Strength begins or ends on him, a disease is cured, or Remove
Curse frees an item: **the first Enlarge on DURGIN drops him to 18/00 for good.** Dexterity, Wisdom, Intelligence and
Charisma gains last far longer (only Remove Curse's recount, a Feeblemind cure or Raise Dead redo them). *code*
(fxengine.pas, viewchar.pas, magic.pas, camp.pas, temple.pas) + *players* (the transfer guide: "ability gains from
readied items stay")

**What the import means for each member** (*code*: the hall's limits, silver-blades.md Inbox)
- **GARRET, NESSA, ALWYN, TOMAS (humans):** every class to 15 now. GARRET (405,630) needs 500,001 for fighter 10; NESSA
  (345,758) 375,001 for magic-user 11; the clerics (339,867, 357,123) 450,001 for cleric 10. **Nobody but DURGIN can
  train at the start.**
- **DURGIN (dwarf fighter / thief):** fighter stops at 9 (Strength 18), thief goes to 18; he can train thief 10 at once
  (160,001). He is the party's only thief: **every trap in section 5 is his**.
- **FAELAR (elf fighter 7 / magic-user 9): at both his limits** (fighter 7 with Strength 18; magic-user 9 with
  Intelligence 15). He gains nothing more in Silver Blades, and as a two-class member he still takes a full share of
  every find and earns half of it. He stays useful (4/3/3/2/1 slots: Fireball, Haste, Minor Globe, one Hold Monster),
  but he never grows. An elf can't be raised: his death is always a reload.
- **ALWYN needs Wisdom 17 for Heal and Harm** (6th level, at cleric 11; *book*, Journal p.55): she has it only by the
  Ioun Stone's current byte, which the import keeps. TOMAS (WIS 16) never gets 6th-level spells.
- **Ages:** humans 40-50, FAELAR 201, DURGIN 82: nobody is near old age (*book*, Journal p.3 warns of Haste); Haste
  still ages a year a cast (*code*, effhndlr.pas).

### What to do in Curse before exporting

1. **Rest until the Dust has worn off** (all six carry it, 84-173 minutes left): a renamed effects file would turn it
   into Faerie Fire, and without one it is lost anyway. *code*
2. **Leave the ability items readied** (DURGIN's Girdle, Gauntlets and Ioun Stone; ALWYN's stone and Gauntlets;
   TOMAS's and FAELAR's stones): their current bytes are what carries. This is what a player who exported at the end of
   Curse would get, so it is the original's behaviour. Whether to *add* gains (readying another member's item before the
   save, e.g. the Girdle on GARRET for the export) is question **Q2**.
3. **Nothing else to spend:** money and items are lost whatever is done (*code*).
4. **The export:** the import lists only `.GUY` files of exactly 422 bytes in Silver Blades' SAVE folder, by the name
   inside. Removing each member from the party in Curse writes his `.GUY`; or copy `CHRDATHn.SAV` to `<NAME>.GUY`.
   Then in Silver Blades: remove the ready-made party, ADD CHARACTER, FROM WHERE: CURSE. *code* (correction to
   silver-blades.md section 1: not the `.SAV` files, and effects come only from a `<name>.SFX`)
5. **The racial effects:** without a `.SFX`, DURGIN loses his dwarf effects (the Constitution save bonus, +1 to hit, the
   giants' defence) and FAELAR his elf Sleep and Charm resistance, because Curse's effect file is never read. DURGIN's
   own `.FX` renamed to `DURGIN.SFX` (after the Dust and the Flame Tongue effect are gone) carries his three dwarf
   effects with the same meaning; **FAELAR's must not be renamed** (his elf resistance's number means confusion in
   Silver Blades). Question **Q3**. *code* (both games' effect tables)

**Seen-in-DOSBox check, first thing:** each sheet after the import against this table; DURGIN's STR 24, then 18/00
after an Enlarge ends; ALWYN's WIS 17; FAELAR not berserk; the books whole.

## 1a. The demi-humans: keep FAELAR and DURGIN, or not (Player 130, for Jeremy)

**What a new character starts at in Silver Blades** (*code*: Talonius' v1.3 chargen, read only; *seen*: three made in
the lab's DOSBox, none kept). A new character is given **200,000 XP** (two classes 100,000, three 66,667) and trained at
once as far as that goes, for free: **fighter 8, magic-user 9, thief 10, cleric 8, paladin 8, ranger 8** (two-class
humans can't be made; an elf fighter / magic-user starts 7 / 8, the fighter 5-6 with Strength under 18). Hit points are rolled for every level (*seen*: two
fighters 64 and 68 HP, a magic-user 36). **No items, no money** (a thief 2d6 gp; *seen*: no coin lines, AC 10). A
magic-user's book is fixed: 28 spells of levels 1-5 (*seen*: ten 1st, five 2nd, eight 3rd with Fireball, Haste,
Lightning Bolt, Slow; Charm Monsters, Confusion, Fire Shield, Minor Globe; Hold Monsters), slots 4/3/3/2/1. Then the
mayor's gifts come to everyone alike (twelve items, 20 gems; *seen*: "EACH CHARACTER RECEIVES 15000 EXPERIENCE" for a
party of one). MODIFY CHARACTER is offered for a new character (its scores can be set by hand). Party A, by comparison,
arrives naked too, at 340,000-405,000 XP for the humans; **DURGIN (162,777) and FAELAR (184,385) are below a new
character**.

**Where each of the two stands** (the plan's floor, piles only, split six ways, section 2; monsters' XP on top):

| | at the import | at the Dreadlord | grows? |
|---|---|---|---|
| FAELAR (elf F/MU) | fighter 7 / magic-user 9, 42 HP | **the same** (both at the elf's limits) | never; an elf can't be raised (a death is a reload) |
| a new human ranger instead | ranger 8 | ranger 10 (~445,000) | yes; +his level in damage against giants |
| a new human magic-user instead | magic-user 9 (the 28-spell book) | magic-user 11 (4/4/4/3/3; two free picks) | yes; casts only without armour |
| DURGIN (dwarf F/T) | fighter 8 / thief 9 (thief 10 at once), 49 HP | fighter 9 / thief 11 (~285,000) | to fighter 9, thief to 18 |
| a new human fighter instead | fighter 8 | fighter 9-10 (~445,000) | yes; **no thief left** |

**The hard fights, slot by slot** (expected melee damage a round of that one slot, by the code's to-hit and Strength
rules and the monster records MON1CHA: the Dreadlord AC 0, 135 HP; a storm giant AC 1, 78 HP; an iron golem AC 3, 80
HP; an ancient red dragon AC -1, 88 HP; each with a +3 long sword, 3/2 attacks; Strength 18/00 is the mayor's Gauntlets,
23 the HQ's Girdle; lab `p130/rate.py`):

| slot | Dreadlord | storm giant | iron golem | ancient red dragon |
|---|---|---|---|---|
| FAELAR F7/MU9, 18/00 | 13.2 | 14.2 | 16.2 | 12.1 |
| new ranger 10, 18/00 | 16.2 | **30.0** | 19.2 | 15.2 |
| DURGIN F9/T11, Girdle 23 | 23.6 | 25.0 | 26.4 | 22.2 |
| new fighter 10, Girdle 23 | 25.0 | 26.4 | 26.4 | 23.6 |

Spells: FAELAR's 3rd-level slots (three Fireballs of 9d6, about 31 a giant caught, half on a save) do more against the
giant groups than any slot's blows; a magic-user 11 casts 11d6 Fireballs, six-missile Magic Missiles (21 a round on the
Dreadlord against FAELAR's 17.5) and three Hold Monsters against one, but stands in bracers (AC about 3 against
FAELAR's -4 in plate). A ranger 10 casts almost nothing.

**Playing short-handed instead** (the treasure split five or four ways; *code*: the split is by heads): about 20% or
50% more XP each, which by the Dreadlord makes GARRET fighter 10-11, NESSA magic-user 11 (12 and Death Spell only with
the monsters' XP on top), the clerics 10-11 (no 6th level either way: Wisdom 16); against that, one or two fewer
actions a round in the fights with ten foes, and **without DURGIN no thief** for the traps (section 5).

**Recommendation: keep both; party A whole.** DURGIN is worth a new fighter blow for blow once he wears the HQ's
Girdle, and he is the only thief. FAELAR is the slot that falls behind (about 20-25% less than a new ranger against most
foes, half against giants), but his Fireballs and Hold Monster carry most of that slot's weight in the giant fights,
the castle plan rests on scrolls, Girdles and the +5 gear rather than his levels, and party A carried whole is the
point of the run. **(Answered 10:17: (b), KELVAN for FAELAR; see Jeremy's answers at the top.)** Give FAELAR the mayor's Gauntlets of Ogre Power (18/27 -> 18/00; nobody else gains from them). **If
you want the stronger party instead:** replace FAELAR with a new human ranger (rolled, not MODIFY'd, as party A's
scores were; level 8 at once, 10 by the castle), the best gain in the giant fights. Not recommended: playing four or
five.

## Before the first step: the lab and the charts (the next Player run's work, nothing played)

**Player 130: items 1-4 done.** (1) `OP_GAME=silver` in the tools (`tools/original_player/README.md`, "Player 130": the
addresses, each seen in DOSBox and checked against the rebuild's routine; the fight layer is not yet ported); (2) the
import, section 1; (3) and (4) the XP chart and the markers, section 2. What waits: Jeremy's answer on the demi-humans
(section 1a, the board); then stretch 1.

1. **The lab's game setting** (as Curse's in Player 89-90): a private copy of the GOG folder in the lab
   (`~/gbr/player_lab/sbroot`, empty SAVE, its own DOSBox config on display :97); the tools' `OP_GAME=silver` row in
   `orig.py`'s `GAMES` and `hooks.py`'s `HOOKS` (the random-number routine and seed, the key wait, the party head, the
   record's offsets, the square and facing, the scripts' variables), each address found in DOSBox and checked against
   the rebuild's routine, as Curse's were. Silver Blades' character file is 439 bytes (Curse's 422). The GOG copy has
   SSI's copy-protection check removed (*code*: the rebuild's README); if a word is still asked, the answers are in
   `.lab`. Party A's Curse save is copied into the lab's SAVE folder under its own letter (CHRDATH*), after clearing
   any older CHRDATH* there (Combat 110's finding: a stale .FX loads onto the wrong member).
2. **The import, in DOSBox, checked byte by byte** against section 1's table (what carries, the Strength line, HP, the
   spell book): the first thing played, and the plan's section 1 corrected from what is seen.
3. **The XP chart from the scripts** (the method's step 3): every TREASURE's coins, gems and jewellery by area and
   stretch, the mines' gem bags and digging squares, and the fixed fights' monsters' worth. Main's `docs/gear-maps.md`
   has the items; the money is the missing half. Then the XP projection a member, stretch by stretch, and the markers
   (steps 5-6).
4. **The level each stretch needs** is set from that chart (step 5); the entry-level floors in section 2 are a
   first estimate until then.

## 2. The route

### What gives experience (the method's step 2) and what that means

- **Treasure gives experience when it is found, as in Pool:** every gold piece 1, platinum 5, **a gem 250, a piece of
  jewellery 2,200**, and 400 for each plus on a magic item; the total is split evenly over the party (NPCs count), then
  a single-class member with a high prime requisite gets 10% more, a multi-class member half (two classes) or a third.
  The same routine runs after a fight and after a scripted find with no monsters, so a pile in a room pays like a
  pile after a fight. *code* (postcbt.pas, the loot and award routines; eclvm.pas, the COMBAT opcode's no-monster arm)
- **The bonus thresholds in the code** (not the Journal's 16): cleric Wisdom 15+, fighter Strength 16+, magic-user
  Intelligence 16+, thief Dexterity 16+, paladin Strength and Wisdom 16+, ranger Strength, Intelligence and Wisdom 16+.
  *code* (same routine)
- **Silver Blades is a gem game:** the Cluebook's fixed piles alone come to about **1.4 million experience, about
  240,000 a member** (the gems and jewellery listed in its area notes, counted by stretch below; the mines' loose bags of
  100-200 gems, the digging, the items' pluses and the monsters' own worth come on top). The Temple of Tyr's treasury
  alone (200 gems, 50 jewellery) is **160,000**, the Dungeon's teleporter fight at 54 (400 gems) 111,000. *book*
  (Cluebook pp.6-51) counted by the code's rule; the exact chart from the scripts (the method's step 3) is **open**: the
  first job before play (see "Before the first step").
- **Training is free, one level a visit:** a member with experience for two or more levels trains one and **keeps one
  point short of the level after next; the rest is lost**. *code* (chargen.pas, the training routine) + *book* (Manual
  p.7). New Verdigris' hall (town 5) is the only hall in the Cluebook. **So: go back to town and train after every big
  find** (the Temple's treasury, Mine 3's and 4's rooms, the Dungeon's 54 and 45): one find can be worth more than a
  level, and an untrained second level is thrown away. The Well's teleporters make the trip short once its dragon is
  dead (town 2 to Well 1, Well 5 to the Temple of Tyr).
- **A magic-user who trains picks a new spell for the book** at every level gained (and a ranger above 8). *code*
  (chargen.pas, the training routine)
- **The play level** (ALTER, LEVEL: Novice, Squire, Veteran, Adept, Champion) scales every hostile monster's hit points
  by (level + 2) / 4: half at Novice, full at **Veteran (the default)**, half again at Champion; the Cluebook adds rests
  interrupted and flights failed more often at the harder levels. *code* (eclvm.pas, the monster-loading opcode;
  gameinit.pas sets Veteran) + *book* (Cluebook pp.14, 37-51). The plan assumes Veteran (question Q1).

### The order

The Cluebook's order (pp.2-4), which is also the only order the gates allow: the Well first (its dragon opens the
teleporters), then the town's traitor and the Ruins (the Amulet of Eldamar, needed to see the Dungeon's keys), then the
mines (the Ring of Tyr, the staff), then up the Dungeon (the three keys), the crevasses and the village, and the castle
(the staff lets the party in, the keys open the Sanctum). *book*

| # | Stretch | Gate to enter | Main pickups | Piles' XP (a member of 6) | Ends with |
|---|---|---|---|---|---|
| 1 | **New Verdigris** (town) | the import; train | the mayor's twelve gifts and 20 gems; mirrors and canaries (the old man's scroll and Cloak: **open**, section 3) | 0 | everyone trained, armed, mirrors and canaries in packs |
| 2 | **The Well of Knowledge** | stretch 1 done | Well 22's eight items (two Plate +2-class suits, two Shields +2, Long Sword +2, Wand of Ice Storm, Necklace); the dragon's Bracers AC 4, Potion of Speed, Composite Long Bow +2 | ~7,500 | the Ancient Red Dragon dead (the teleporters open) |
| 3 | **Marcus; the Ruins; the Black Circle HQ** | the Well's dragon dead; trained | the Ruins' Flail +2, Ring of Protection +2, Wand of Fireballs, Shield +2 (2), Leather +5 (5), **the Amulet of Eldamar**, Cloak of Displacement, Ring of Invisibility, Plate +2, Long Sword +2 (13); the HQ's Girdle of Giant Strength, Bracers AC 3, Wand of Lightning (25) | ~19,000 | Marcus gone, his house's assassins dead, the HQ's Inner Sanctum won |
| 4 | **The Temple of Tyr; Mines 1-8** | trained after stretch 3 | Temple 7's Chain +3, two Shields +3, Bracers AC 4 and the rest; the Ring of Tyr; Mine 1's Plate +3, Long Sword +3, Shield +3, Ring of Fire Resistance; Mine 2's Periapt and Wand of Fireballs; Mine 3's **Boots of Speed**, Mace +4, Ring of Protection +2; Mine 4's Ring of Protection +3; Mine 5's Stone of Good Luck and scrolls; Mine 6's Vala and the Eyes of Charming; Mine 7's **Ring of Wizardry**, Bracers AC 3, three wands; Mine 8's **Banded Mail +5**, Cloak, Long Sword vs. Giants; the eight staff pieces | ~74,000 + the mines' gem bags | the staff mended by Derf; **train at least twice on the way** (the Temple's treasury alone is 26,700 a member) |
| 5 | **Mines 9-10** | the staff whole; healed (the teleporter at Mine 8, 82 costs 25-30 each and drops the party among ten umber hulks) | none named | patrols only | the force wall's artifact destroyed; the wheel lift to 10; the Dungeon's breach |
| 6 | **The Dungeon, levels 10-7** | the Amulet carried | Dungeon 6's Bracers AC 3, Fine Long Bow; 10's Plate +3, Shield +3, Arrows +4; the Brass Key (22) | ~67,000 with stretch 7 | the riddles or the golems; level 7 reached |
| 7 | **The Dungeon, levels 6-1; the Drider Base** | trained after stretch 6 (via the Dungeon's teleporters to the Well: 7, 15, 37, 49) | 39's **Silver Key**, **Bracers AC 2**, Wand of Paralysis, Necklace; 45's Flail +4, Shield +4, Plate +3, Long Sword +3; 55's Scimitar +4 and the blind mage's cache; the Gold Key (66); the Drider Base's Chain +3 and its rooms | (above) | the three keys; Sir Deric's mission; the exit to the crevasses |
| 8 | **The Western Crevasses** | trained | random items only | ~34,000 with 9-10 | the Phlan clerk rescued; the village's door |
| 9 | **The Frost Giant Village** | Resist Cold ready | the king's treasure: **Long Sword +4, Shield +4, Plate +4**, Dagger +3, three Potions of Extra Healing | (above) | the king convinced |
| 10 | **The Eastern Crevasses; the castle gate** | the staff; trained; the full buff routine for 8 and 14 | Oswulf's **Silver Long Sword +5 and Silver Shield +5** (16) | (above) | Oswulf's spirit passed |
| 11 | **The Castle's entrance and middle level** | Vala's or the thief's trap work (below); the password from `.lab` for the golems | middle 15's Hammer +4, **Scimitar +5**, Bracers AC 3; 10's Shield +2, Trident +3, Wand of Paralysis; 1's Elixir, Speed, Long Bow +2; 20's potions | ~37,700 with 12 | the stairs to the Sanctum |
| 12 | **The Dreadlord's Sanctum** | everything worn (section 3's last column); every key; trained | 19's **Plate +5, Shield +5, Long Sword +5, Girdle of Giant Strength** (the Golden Warrior); the Dreadlord's Ring of Protection +3, Cloak, Ring of Invisibility | (above) | the Dreadlord; the Vault of the Soul (24): the end |

The XP column is the Cluebook's fixed piles by the code's rule (gems, jewellery, coins; no items, bags, digging or
monsters), split six ways; Vala (and Sir Deric in the Drider Base) take a share while they are in the party. *book* +
*code*

**Entry levels: a floor from the piles alone** (Player 129's first estimate, superseded by the XP chart below; each member's XP from section 1, plus the piles column split six
ways, plus the 10% bonus for GARRET, the clerics and NESSA, half for DURGIN and FAELAR; *code* for the rules, *book*
for the piles). The monsters' own worth comes on top and is **open** until the chart (the method's step 3), so these are
floors, not the projection:

| At the start of | GARRET (fighter) | DURGIN (F / thief) | ALWYN (cleric) | TOMAS (cleric) | NESSA (MU) | FAELAR |
|---|---|---|---|---|---|---|
| 1-2 (the import) | 9 | 8 / 9 (thief 10 at once) | 9 | 9 | 10 | 7 / 9 (capped) |
| 4 (the mines) | 9 | 8 / 10 | 9 | 9 | 10 | capped |
| 6 (the Dungeon) | 10 (from ~516,000) | 8 / 10 | 10 (~450,000) | 10 | **11** (~456,000) | capped |
| 11 (the castle) | 10 | 9 / 11 (casts MU scrolls) | 10 | 10 | 11 | capped |
| the Dreadlord | 10 (~650,000) | 9 / 11 | 10 (~600,000) | 10 | 11 (~616,000) | capped |

What the floor says: **the plan's two big spells depend on the monsters' XP**: ALWYN's Harm and Heal need cleric 11
(675,001) and NESSA's Death Spell magic-user 12 (750,001); the piles alone bring neither. The chart decides whether the
side trips (below) are needed to reach them before the castle; **the gear gates don't depend on it**: the scrolls
(Globe, Disintegrate) and the +3-to-+5 weapons and armour carry the castle plan at these levels.

### The XP chart from the scripts (the method's steps 3, 5 and 6; Player 130)

Read from the game's ECL1-3.DAX with main's `tools/ecl.py` (the lab's `p130/xpchart.py`, output `p130/xpchart.tsv`):
every TREASURE (coins, gems, jewellery by the rule above; a fixed item list 400 a plus, a random item ~330), every
fixed LOAD_MON (the monster record's award plus its per-hit-point bonus times its hit dice, times the count, at
Veteran) and every GIVE_EXP. *code*. Checked once against the screen: the mayor's gift is 15,000 in the script and
showed 2,500 a member split six ways. *seen*

- **The quest awards are the big find:** a GIVE_EXP with mode 1 gives **every member the whole amount** (a
  multi-class member divides it), so the Dungeon's riddles (20,000 each), keys (Brass 25,000, Silver 30,000) and
  teleporters (30,000) are worth **375,000 a member** in the Dungeon alone. Mode 0 (1,000-1,500 for a disarmed trap or a
  failed talk, 8,000 at the Sanctum's door) goes to one character. *code* (the rebuild's GIVE_EXP; the awards in the
  scripts)
- **Counted:** one branch at each alternative (the Well's faction fight: the "common threat" one; the king convinced,
  not fought; the riddles and the castle password answered, so the golems they replace are not counted); the shops
  (Marcus's stash for sale, the mayor's shop) dropped; random encounters (no fixed count) dropped; the Prison of Delight
  (Sanctum 8) left out as optional. Shares split six ways (Vala's share in the mines is ignored: small).

| Stretch (blocks) | Piles, a member | Fixed fights, a member | Quest awards, a member | Total, a member | Running total |
|---|---|---|---|---|---|
| 1 town (1.16, before Marcus) | 3,000 | 0 | 0 | 3,000 | 3,000 |
| 2 Well (1.33) | 13,700 | 8,300 | 0 | 22,000 | 25,000 |
| 3 Marcus, Ruins, HQ (1.16, 1.32, 1.34) | 35,800 | 40,300 | 60,000 (the HQ's Inner Sanctum) | 136,100 | 161,000 |
| 4 Temple, Mines 1-8 (2.52, 2.49, 2.50) | 60,900 | 8,600 | 96,000 (Temple 66,000; two staff pieces and Vala 30,000) | 165,600 | 326,600 |
| 5 Mines 9-10 (2.51) | 0 | 11,100 | 10,000 | 21,200 | 347,800 |
| 6-7 Dungeon, Drider Base (2.64, 2.65, 2.66, 2.68) | 85,600 | 162,000 | 375,000 | 622,600 | 970,400 |
| 8-10 crevasses, village, gate (3.80, 3.81, 3.82) | 72,800 | 140,600 | 140,000 (the village 90,000, Oswulf 50,000) | 353,400 | 1,323,800 |
| 11-12 castle (3.96, 3.97, 3.98, 3.99) | 25,700 | 240,700 | 15,000 | 281,400 | 1,605,200 |

The Dungeon's blocks one by one (a member): 2.64 about 184,000; 2.65 about 229,000; 2.66 about 146,000; the Drider
Base 63,000. Which block is which stretch is by the scripts' texts and the Cluebook (*book*); the split of the Dungeon's
levels between stretches 6 and 7 is **open** until seen.

**The projection** (Curse's XP plus the running total, times 1.1 for GARRET, the clerics and NESSA, halved for DURGIN
and FAELAR; KELVAN no bonus; the levels from the rebuild's tables and race limits: dwarf fighter 9 at STR 18, elf fighter 7, elf
magic-user 9 below INT 17; *code*), the level at the **end** of each stretch, trained:

| End of | GARRET F | DURGIN F/T | ALWYN C | TOMAS C | NESSA MU | KELVAN R (FAELAR's slot) |
|---|---|---|---|---|---|---|
| 1-2 | 9 (433k) | 8/10 | 9 (367k) | 9 | 10 (373k) | 8 (~225k: 9 at 225,001, on the edge) |
| 3 | 10 (583k) | 8/11 | 10 (517k) | 10 | 11 (523k) | 9 (~361k; trained to 9 he keeps 325,000) |
| 4-5 | 11 (788k) | 9/11 (fighter capped) | 11 (722k) | 11 | 11 (728k) | 10 (~547k) |
| 6-7 | 13 (1,473k) | 9/12 | 14 (1,407k) | 14 | 13 (1,413k) | 12 (~1,170k) |
| 8-10 | 15 (1,862k) | 9/13 | 15 (1,796k) | 15 | 14 (1,802k) | 13 (~1,524k) |
| 11-12 | 15 | 9/14 | 15 | 15 | 15 | 14 (~1,805k) |

KELVAN's column (Player 131): 200,000 plus the same running total a member (no bonus); the ranger's table from the
rebuild (9 at 225,001, 10 at 325,001, 11 at 650,001, 12 at 975,001, 13 at 1,300,001, 14 at 1,625,001; *code*); one
level a visit, as for the others. Druid spells from ranger 8, magic-user spells from 9 (*code*); what his list holds is
**open** until seen in camp.

Without the fixed fights (piles and quests only, the floor): ALWYN 647,000 (cleric 10) and NESSA 653,000 (MU 11) when
the Dungeon starts; cleric 14 and MU 13 by the castle. So **the floor table above is superseded: the levels come from
the quest awards**, and NESSA's Death Spell (MU 12, 750,001) comes early in the Dungeon either way.

**The markers (where to train; the method's step 6):**

1. After stretch 3 (the HQ won): everyone trains once (GARRET 10, the clerics 10, NESSA 11, DURGIN thief 11).
2. After the Temple of Tyr (its treasury and 66,000 in awards), and again at the end of the mines: GARRET 11, the
   clerics 11, DURGIN fighter 9 (his limit).
3. **In the Dungeon, after each of its three blocks** (by the teleporters to the Well): a block is worth 150,000-230,000
   a member, more than one level from cleric 11 up; trained only at the end, ALWYN would go from 722,000 to 1,407,000 and
   keep 1,125,000 (one level, cleric 12, and the rest down to one short of 13): **about 280,000 lost** and two levels
   short.
4. After the village (the king's treasure, 292,950, and 90,000 in awards) and after Oswulf.
5. Before the Sanctum (stretch 12): everyone at the chart's level; the castle's fights are the hardest and the last.

What is **open**: the monsters' worth assumes each fixed fight is fought once and every monster killed (fled or
charmed ones give less); the random items' worth is an average; DS:0xA4C2's area numbers are to be seen changing.

**Side trips worth their time** (not needed to win, *book*): the mines' guarded rooms (Mine 2 12-17, Mine 3 32-36, Mine
4 42-47: two random items and 18-42 gems each, ~150,000 in all); the Prison of Delight (Sanctum 8: 8,000 platinum, 80
gems, 30 jewellery, eight items; touching the treasure starts six iron golems and six driders: last, with the party at
its best); the Frost Giant Village's white dragons (30-31: five ancient ones, five random items, 67 gems, 15 jewellery).

**Where to rest** (*book*, Cluebook pp.5-51): the town (once Marcus is gone), the Temple of Tyr (completely safe; Derf
heals free once the staff is mended), the Well after its dragon, the Drider Base's storeroom (4), the Prison of Delight
(Sanctum 8, if nothing is touched). Everywhere else a FIX or a memorize usually gets through.

## 3. The equipment plan (the method's step 10)

Every item is from the game's own scripts and item files (main's `docs/gear-maps.md` and this run's reading of ITEM*.DAX
and ECL*.DAX, *code*), checked against the Cluebook (*book*); nothing seen in play yet. The scripts disagree with the
books four times: **the old man in town (3) gives nothing in the scripts** (the Cluebook's breath scroll and Cloak are
in the item files but no script hands them out: check in DOSBox); **Well 22 holds eight items, not two**; Dungeon 10
also holds Plate +3, a Shield +3 and a Composite Long Bow +2; **the mayor gives twelve items and 20 gems, no coins**.
Three corrections to `silver-blades.md` (for its Inbox): the scroll library is HQ 21 (not the Temple's 21), Oswulf's
tomb is Mine 8, 81 (not level 9), the mayor's list has twelve items.

### 3a. Ability items in Silver Blades: where, who, when (Jeremy 08:58; Player 130)

Every item record in ITEM1-3.DAX and MON1ITM.DAX whose ability byte is set (byte 62, 0x80 and up: the code's
RecalcAbility reads byte 62 & 0x7F as the kind and byte 61 as the choice; lab `p130/abilitems.py`), and the potions
that cast Strength. *code*; where each is handed out: main's `docs/gear-maps.md` (the scripts' TREASURE lists).

| Item | What it gives (*code*) | Where | Who, when |
|---|---|---|---|
| **Girdle of Giant Strength** (kind 5, choice 5) | **STR 23** (+5 to hit, +11 damage) | **the Black Circle HQ's Inner Sanctum (HQ 25, ECL1.34)**, stretch 3 | **DURGIN**, at once (Jeremy: his Strength first): back near Curse's 24 |
| Girdle of Giant Strength (the same record) | STR 23 | **the Golden Warrior** (Sanctum 19, MON1ITM 79), stretch 12, before the Dreadlord | **GARRET**, for the Dreadlord and the Vault |
| Gauntlets of Ogre Power (kind 3) | 18/00 (+3, +6) | **the mayor's gifts** (town 1, ECL1.16), stretch 1 | **KELVAN** (18/75 -> 18/00; Jeremy 10:17); GARRET, DURGIN and TOMAS are 18/00 already |
| Potion of Giant Strength (casts spell 59) | STR 21 (+4, +9) for 50-80, **on anyone, 18/00 included** (it beats 18/00) | Mine 2 (ECL2.49), Dungeon 68 (ECL2.68), the castle middle (ECL3.97, two), the random table (1 in 120 items) | GARRET and TOMAS for the Golden Warrior and the Dreadlord (DURGIN's Girdle is better) |
| Ring of Wizardry (kind 1) | doubles 5th-level magic-user slots | Mine 7 (ECL2.50) | NESSA (section 4) |

**No item raises Wisdom, Intelligence, Dexterity or Constitution in Silver Blades:** no Ioun Stone, no Gauntlets of
Dexterity, no manual or tome in any item file (the Periapt of Health is disease immunity; the Stone of Good Luck is a
save bonus). So ~~ALWYN stays at WIS 16 all game~~ **ALWYN's WIS 17 is by save edit (Jeremy 10:21; top): Heal and Harm at
cleric 11**; TOMAS stays at 16 (no 6th level);
DURGIN's DEX 13 and ALWYN's 14 stand, so section 3's ACs are one or two points worse for them than the table below says
(it was worked out with the Curse items' Dexterity). ITEM1.DAX block 99 holds another Girdle and Gauntlets in a 39-item
list that no script hands out (gear-maps: no TREASURE names it).

### The AC rules (*code*)

- Body armour and bracers don't add: the better one counts. A shield gives 1 + its plus. A Cloak of Displacement gives 2.
- **A Ring of Protection counts only with non-magical body armour (or bracers), and only the best ring counts.** So
  rings go to the magic-users, never to a fighter in magic armour.
- Dexterity: 15 gives 1, 16 gives 2 (ALWYN 1, DURGIN 2 with the import's current bytes; everyone else 0).

### The shops (New Verdigris; *code*: the price is the item's value times the shop's level)

- **The armoury (town 9):** leather 5 gp, banded mail 90, a shield 10, long bow 60, arrows 1 for 10, mace 8, broad sword
  10, **mirror 20, canary 10**. No plate, no long swords, no healing potions anywhere in the game's shops.
- **Marcus's shop (town 10), four times dearer until he is gone:** a Wand of Magic Missiles, Arrows +1, a magic-user
  scroll and a cleric scroll (three fixed spells each: section 4), the Dart of the Hornet's Nest. After Marcus, the
  townsmen sell at a quarter of that, once a visit.
- **Money at the start:** the import brings none and the mayor gives 20 gems; **how the armoury is paid** (gems as
  money, or selling the spare Leather +1 / Halberd +2) is **open**: the first thing to see in town.

### Who wears what, pickup by pickup

| Stretch: where | Get | Put on |
|---|---|---|
| 1: the mayor (town 1) | Plate Mail +1, Shield +2, Long Sword +1 | GARRET |
| | Gauntlets of Ogre Power | **KELVAN** (18/75 -> 18/00; Jeremy 10:17, section 3a) |
| | Scale Mail +2 | DURGIN |
| | Mace +1 | ALWYN |
| | Bracers AC 6, the magic-user scroll (Stone to Flesh, Disintegrate, Lightning Bolt: kept, not scribed; *seen*), Wand of Ice Storm (4 charges) | NESSA |
| | Halberd +2, Leather +1, 30 Arrows +1 | Arrows to KELVAN; the rest spare (or sold) |
| 1: the armoury | banded mail and a shield each for ALWYN, TOMAS, KELVAN; a shield for DURGIN; a mace (TOMAS), broad sword (DURGIN), long bow (KELVAN); **a mirror for all six, two canaries** | as listed |
| 2: Well 22 (any choice gives all eight) | Plate Mail +2, Long Sword +2 | GARRET (his Plate +1 to TOMAS, Long Sword +1 to KELVAN) |
| | Banded Mail +2, Shield +2 | ALWYN |
| | Shield +2, Mace +2, Necklace of Missiles | TOMAS |
| | Wand of Ice Storm (12) | NESSA (FAELAR's wands: a ranger's use of wands is **open**, to be seen at the pickup) |
| 2: Well 20, the dragon | Bracers AC 4 | NESSA |
| | Composite Long Bow +2 | KELVAN |
| | Potion of Speed | kept (section 5) |
| 3: Ruins 2 | Shield +2 | KELVAN |
| | Ring of Protection +2, Wand of Fireballs | NESSA |
| 3: Ruins 5 (SEARCH the bier) | Leather Armor +5, Dagger +2 | DURGIN (the thief's armour: backstab needs leather; *book*, Journal p.11) |
| 3: Ruins 13, the dragon | **the Amulet of Eldamar** | anyone (a flag) |
| | Cloak of Displacement | **NESSA** (the main caster, 50 HP) |
| | Plate Mail +2 | KELVAN |
| | Long Sword +2, Ring of Invisibility | DURGIN |
| 3: HQ 14, 25 | Girdle of Giant Strength | GARRET |
| | Bracers AC 3, Dart of the Hornet's Nest | NESSA |
| | Wand of Lightning | NESSA (for the iron golems: it slows them) |
| 4: Temple 7 | two Shields +3 | GARRET, DURGIN |
| | 2 Potions of Extra Healing, Potion of Invisibility; Chain +3, Bracers AC 4, axes, Dagger +3, Morning Star +2 | potions kept; the rest spare |
| 4: Mine 1, 11 | Plate Mail +3, Shield +3 | ALWYN |
| | Long Sword +3, Ring of Fire Resistance | GARRET |
| | 20 Arrows +2 | KELVAN |
| 4: Mine 2, 21 | Periapt of Health | DURGIN |
| | Wand of Fireballs | NESSA (the second one: TOMAS or DURGIN if their class may use it, **open**) |
| 4: Mine 3, 31 | **Boots of Speed** | GARRET (he must reach the Dreadlord) |
| | Mace +4 | ALWYN |
| 4: Mine 4, 41 | **Ring of Protection +3** | NESSA (the +2 spare) |
| 4: Mine 5, 51 | Stone of Good Luck | NESSA |
| 4: Mine 6, 61 | Eyes of Charming | KELVAN (CHA 14; who may use them **open**) |
| | Necklace of Missiles | ALWYN |
| 4: Mine 7, 71 | **Ring of Wizardry**, Quarterstaff +3 | NESSA |
| | Wands of Ice Storm, Lightning, Paralysis | NESSA (spares carried) |
| 4: Mine 8, 81 | **Banded Mail +5**, Cloak of Displacement | GARRET (his Plate +2 to TOMAS) |
| | Long Sword vs. Giants | GARRET, carried; readied for the giants (stretches 8-12) |
| 6: Dungeon 10 | Plate Mail +3, Shield +3 | TOMAS |
| | 6 Arrows +4 | KELVAN |
| 7: Dungeon 39 | **Bracers AC 2**, Wand of Paralysis | NESSA |
| 7: Dungeon 45 | Shield +4 | GARRET (his +3 to KELVAN) |
| | Plate Mail +3 | KELVAN |
| | Long Sword +3 | DURGIN |
| | Flail +4 | TOMAS |
| 7: Dungeon 55 | Quarterstaff +4, Darts +3 | NESSA |
| | Staff Sling +3 | TOMAS |
| 9: the village king (13) | Plate Mail +4, Long Sword +4 | GARRET |
| | Shield +4 | ALWYN |
| 10: Oswulf (16) | **Silver Long Sword +5, Silver Shield +5** (the shield reflects gazes) | GARRET (his Shield +4 to DURGIN, Long Sword +4 to DURGIN) |
| 11: castle middle 15 (the amulet from 18 first) | Scimitar +5 | DURGIN (the backstab blade) |
| | Hammer +4 | TOMAS |
| 12: Sanctum 19, the Golden Warrior | **Plate Mail +5** | GARRET (his Plate +4 to ALWYN) |
| | Shield +5 | TOMAS |
| | Long Sword +5 | KELVAN |
| | Girdle of Giant Strength | ALWYN (her Gauntlets off) |
| 12: Sanctum 22, the Dreadlord | Cloak of Displacement | ALWYN, before the Vault |

The magic-users' rings: NESSA wears the Ring of Protection and the Ring of Wizardry (two rings). Spares are carried only
while they are worth XP or a swap; the rest stays in the Vault in town.

### The ACs at each marker (worked out by the code's rules; to be checked on the sheets)

| End of stretch | GARRET | DURGIN | ALWYN | TOMAS | KELVAN (DEX 13, as FAELAR's) | NESSA |
|---|---|---|---|---|---|---|
| 1 (town) | -1 | 1 | 2 | 3 | 3 | 6 |
| 2 (the Well) | -2 | 1 | -2 | -1 | 3 | 4 |
| 3 (Ruins, HQ) | -2 | 0 | -2 | -1 | -2 | -1 |
| 4 (the mines) | -6 | -3 | -5 | -2 | -2 | -2 |
| 7 (the Dungeon) | -7 | -3 | -5 | -4 | -4 | -3 |
| 9 (the village) | -8 | -3 | -6 | -4 | -4 | -3 |
| 10 (the gate) | -9 | -4 | -6 | -4 | -4 | -3 |
| 12 (the Dreadlord's door) | **-10** | -4 | -7 (-9 with the Cloak after him) | -6 | -4 | -3 |

Curse's last fight was faced at ACs 2 to 3 (the guide's step 10): here the front line is at -6 or better from the mines
on. DURGIN stays high because he wears leather for the thief's work and the backstab; **whether armour cuts his thief
skills in Silver Blades' code is open**: if it doesn't, he wears Plate +3 between trapped stretches (-7). The ACs assume
the import's Dexterity bytes (section 1).

## 4. The spell plan (the method's step 11)

### The rules that matter (*code*, the rebuild's magic, camp and class routines; the monster records MON1CHA/MON1SPC)

- **Slots a day:** magic-user 10: 4/4/3/2/2; 11: 4/4/4/3/3; 12: 4/4/4/4/4/1; 13: 5/5/5/4/4/2; 14: +one 7th. Cleric 9:
  4/4/3/2/1; 10: 4/4/3/3/2; 11: 5/4/4/3/2/1; plus Wisdom's extras (13 and 14 a 1st each, 15 and 16 a 2nd each, 17 a
  3rd, 18 a 4th), and **no 6th-level slots below Wisdom 17**. 6th-level magic-user spells need Intelligence 12, 7th 14.
- **The Ring of Wizardry doubles 5th-level magic-user slots only** (NESSA at 11: 3 -> 6 Hold Monsters or Cloudkills).
  Confirms the Cluebook (p.60).
- **A human magic-user can't cast in body armour; a demi-human can** (FAELAR casts in plate). A thief of 11+ casts from
  magic-user scrolls (DURGIN from thief 11).
- **Learning:** one free pick at every magic-user level trained; scribing from a scroll needs a slot of that level and
  always works (no roll); **casting from a scroll has no level check** (after Read Magic): NESSA at 10 can cast Globe of
  Invulnerability, Delayed Blast Fireball or Power Word Stun from a scroll.
- **Memorizing:** 4 hours if every spell is 1st-2nd level, else 6, plus 15 minutes a spell level (5th-7th: 6 hours,
  not Curse's 8).
- **Hold Person fails on every non-human foe** (it works on the Black Circle's men, Banite priests, Dread Guards).
  **Hold Monster**: up to four targets (save -3 on one, -1 on two).
- **Cloudkill:** kills 4 HD or less outright, 5 HD saves at -4, 6 HD normally, **7 HD and up untouched (the whole party
  can stand in it)**. **Death Spell:** no save, no magic resistance, a budget of 8-160 hit-dice points; **9 HD and up is
  immune, and it kills party members of 8 HD or less inside its radius** (DURGIN; KELVAN's hit dice at ranger 8 **open**): never on the party's own
  squares.
- **Minor Globe / Globe of Invulnerability** cancel spells of level 3 or less / 4 or less, **friendly ones too**: buff
  first, globe last. Ice Storm (4th) passes a Minor Globe; Delayed Blast Fireball (7th) passes both.
- **Power Word Stun** goes by current HP: 30 or less 4d4 rounds, 60 or less 2d4, 90 or less 1d4, above 90 nothing.
- **Harm:** touch, no save, no to-hit roll: the target is left at 1-4 HP. **Heal** and Harm need Wisdom 17 (ALWYN, by Jeremy's 10:21 edit; at cleric 11).
- **Magic resistance** (driders 15, the Lizard King 20) falls by 5 a caster level below 11. Disintegrate and Flesh to
  Stone seem to skip it (**open**: a DOSBox look).

### What each foe takes (*code*: the monster records)

| Foe | HD | Works | Doesn't |
|---|---|---|---|
| Red dragons (hatchling / sub-adult / ancient) | 7 / 11 / 15 | Fireball (no fire immunity in the data), Ice Storm, Hold Monster; Death Spell and Cloudkill on hatchlings only | Hold Person |
| Driders (MR 15) | 8 | **Death Spell**, Hold Monster, Fireball; their own spells (Magic Missile, Stinking Cloud, Lightning, Fear) all stop at a Minor Globe | Hold Person, Cloudkill |
| Iron golems | 18 | nothing: every spell is cancelled; **Lightning slows them 3 rounds, fire heals them**; only +3 weapons | Fireball, Delayed Blast |
| Storm giants | 15 | Fireball, Ice Storm, Hold Monster, Disintegrate; their Lightning Bolts stop at a Minor Globe | Death Spell, lightning |
| Fire / frost giants | 11 / 10 | the other element, Hold Monster | their own element |
| Remorhaz, purple worms | 14 / 15 | Hold Monster, damage, Power Word Stun (1d4 rounds) | Death Spell, Cloudkill |
| Medusae, basilisks, cockatrices | 6 / 6 / 5 | **Cloudkill**, Death Spell, Hold Monster; mirrors | — |
| Umber hulks | 10 | Hold Monster, damage | Death Spell |
| Lizard men | 2 | Cloudkill, Sleep, Death Spell (~10 a cast) | — |
| Banite priests | 12, human | **Hold Person**, Fireball, Ice Storm; their Hold Person is inside a Minor Globe's reach | Death Spell, Cloudkill |
| **The Dreadlord** | 18, 135 HP | **Magic Missile**, Disintegrate / Flesh to Stone (scrolls), Feeblemind; weapons; **Harm (ALWYN at cleric 11: an option, a touch that leaves him at 1-4 HP)** | fire, cold, lightning, sleep, charm, fear, **hold**, poison, Death Spell, Slay Living, Stinking Cloud. His own: Magic Missile, Stinking Cloud, Lightning, Ice Storm, Hold Monster: **a Globe of Invulnerability stops all but his Hold Monster** |

### The scrolls (fixed ones; *code*: ITEM*.DAX and the scripts)

| Scroll | Where | Use |
|---|---|---|
| MU: Stone to Flesh, Disintegrate, Lightning Bolt | the mayor (stretch 1) | NESSA keeps it unscribed: **Disintegrate for the Dreadlord**, Stone to Flesh for a stoned member mid-castle |
| MU: Globe of Invulnerability, Delayed Blast Fireball, Cloudkill; cleric: Cause Serious, Flame Strike, Slay Living | **Marcus's shop** (4x price, 12,000 gp, until he is gone; then 3,000 from the townsmen) and the HQ library (21) | **the Globe scrolls for every magic-user before the Dreadlord, Oswulf's gate and the storm giants**; Delayed Blast for the castle's giants |
| MU: Confusion, Dimension Door, Minor Globe | the HQ library (21) | scribe Dimension Door and **Minor Globe** (NESSA: not in her book, *seen*) |
| MU: Cone of Cold, Minor Globe, Power Word Stun | Mine 2, 21 | Power Word Stun kept for a remorhaz or worm |
| cleric: three Raise Dead; MU: Feeblemind, Cone of Cold, Disintegrate; MU: Stone to Flesh, Flesh to Stone, Mass Invisibility | Mine 5, 51 | Raise Dead for a fighter's death after a won fight; Disintegrate for the Dreadlord |
| MU: Dimension Door, Fear, Fumble; MU: Charm Monsters, Ice Storm, Power Word Stun | the Drider Base library (22, SEARCH) | |
| Protection from Dragon Breath | the Ruins' bier (5) (the old man's: **open**) | the Eastern Crevasses' red dragons |

No fixed scroll holds Death Spell or Hold Monster; they come from training picks. Whether Marcus's (or the townsmen's)
scrolls can be bought again and again (the shop gives a copy) or once a visit is **open**: the plan needs only six
Globes.

### Who learns what

| Caster | Now | Learns | Memorizes, the usual day | For the hard fights |
|---|---|---|---|---|
| **NESSA** (MU 10, INT 16; human: bracers only) | levels 1-5 (36 spells: Cloudkill, Cone of Cold, Feeblemind, Hold Monster, Ice Storm, Fire Shield ...) | at 11 (375,001): Dimension Door if not scribed, else any gap; **at 12 (750,001): Death Spell**, then Globe of Invulnerability at 13 | Magic Missile x4; Stinking Cloud, Mirror Image; Fireball x2, Haste, Lightning; Ice Storm, Minor Globe; Hold Monster x2 (x4 with the ring), Cloudkill | Dreadlord: Globe (scroll), Magic Missile x4, Disintegrate (scroll), Feeblemind; **FAELAR's jobs (Jeremy 10:17): Haste on the party before every set fight, Enlarge on GARRET (a 1st-level slot for Magic Missile), the Fireballs and Minor Globe** |
| ~~FAELAR~~ (replaced, Jeremy 10:17) | | | **his jobs go to NESSA** (above): Haste before every set fight, the Fireballs on giant groups, Minor Globe (once scribed, stretch 3), Enlarge on GARRET | |
| **KELVAN** (ranger 8, human; WIS 14, INT 13) | druid spells from 8, magic-user from 9 (*code*; the list **open** until seen in camp) | one magic-user spell a level from 9 (*code*): Enlarge first | what his slots allow (open) | blows: + his level in damage against giants (the ranger's bonus) |
| **ALWYN** (cleric 9, **WIS 17** by Jeremy's 10:21 edit) | every cleric spell 1-5 | **at 11 (675,001): Heal and Harm** (6th level) | Bless, Cure Light x3, Prot. Evil; Hold Person x3, Resist Fire x2; Prayer, Dispel Magic, Remove Curse; Cure Serious, Neutralize Poison; Raise Dead or Slay Living | Dreadlord: Prayer, Bless, cures; **Harm on him (an option)**; Raise Dead after |
| **TOMAS** (cleric 9, WIS 16) | every cleric spell 1-5 | none new (no 6th level) | the same, Resist Cold instead of Prot. Evil in the crevasses | Prayer, Bless, Hold Person on the priests, cures |

**Buffs before every set fight** (*book*, Cluebook pp.43, 51): Bless, Prayer (clerics), Haste (NESSA), Enlarge on
GARRET (never on DURGIN while his 24 lasts: section 1), Resist Fire or Cold as the foe needs; the Globes last.

## 5. The hard fights, the traps and the things given once

### The reload rule (the board's, unchanged) and what it means here

Reload on a wipe, a death (KELVAN, a human, can be raised), a level drain without a
Restoration at once, permanent ability loss, a key item lost, petrification with no affordable cure, or anything that
costs an hour without gain. Silver Blades adds: **petrification is common** (medusae, basilisks, cockatrices from Mine 1
to the end); the town's temple and Derf heal free, but a stoned member is out of the fight that is going on: **a stoned
member mid-fight counts as a death for the reload rule unless the fight is already won**. *Jeremy* (the board's rule)
+ *book* (Manual p.4; Cluebook pp.5, 12) **Quick-save at each hard fight's door** and reload at the first bad sign
(the board's "reload as a tactic", Jeremy 2026-11-26).

### The hard fights

Each with: the threat, what disables what, the plan. *book* is the Cluebook (page), unless marked.

| Fight (stretch) | Foes | Threat | Plan |
|---|---|---|---|
| **The Well's red dragons** (2): hatchlings (18), three sub-adults (19), the Ancient Red Dragon (20) | breathers | breath can kill a member at once (p.8) | Resist Fire on everyone; spread out (no two side by side); magic-users far back; Fireball and Ice Storm on the hatchlings; Hold Monster on the ancient one (a dragon is a monster, not a person) and the fighters swarm it. pp.7-8, 52-53 |
| **Marcus's house** (3; town 11) | the trap (~30 each), three cockatrices, two medusae, three fire giants | stoning (gaze, touch); boulders | **enter at full HP** (the trap hits before the fight); a mirror READY on everyone; the high-AC members away from the cockatrices (missiles and spells on them); no Fireball on the giants: Hold Monster, Ice Storm. Then the six assassins in 12 (ends the assassin raids). p.6 |
| **The HQ's Inner Sanctum** (3; HQ 25, after the hatchling pool 24) | four veterans, three necromancers, four lords, two wizards; the pool's hatchlings re-spawn on every square until 25 falls | mages' spells | Fireball and Ice Storm the casters in round 1 (a caster hit loses its spell: Journal p.11); go straight through the pool, don't fight it square by square. pp.9-11 |
| **The Ruins' Ancient Red Dragon** (3; Ruins 13) | as the Well's | breath | as the Well's. pp.27-28 |
| **Mine 7's umber hulks** (4; after 71's treasure) | six umber hulks | confusion by gaze; heavy claws | fight at full HP, Prayer and Bless; Hold Monster (Death Spell doesn't touch 10 HD); Mine 8's teleporter (82) drops the party among **ten** of them already hurt (25-30 each): **cure to full on Mine 8 before stepping in**. pp.20-21, 57 |
| **The Lizard King** (4; Mine 6, 61) | the king, ten giant snakes, ten lizard men | poison bites | prepare before entering; Fireball and Ice Storm on the snakes before they close; Neutralize Poison memorized; Vala and a staff piece are the prize. p.20 |
| **The barricade** (4; Mine 6, 66) | 20 lizard men, eight snakes; javelins if seen | — | approach unseen (the Ring of Invisibility; Mass Invisibility if a magic-user has it); Fireball, Death Spell. p.20 |
| **Margoyles and gargoyles** (5; Mine 9, 91-94) | 5 + 5 at the artifact; patrols of 15-19 with a basilisk | magic weapons only; a basilisk's gaze | everyone with a magic weapon (by then all have one); mirrors; Fireball. pp.21-22 |
| **Mine 10's patrols** (5) | 12-16 margoyles, spiders or centipedes with 4-8 medusae and 2-8 basilisks | gazes en masse | mirrors READY on all, every fight; Fireball first round. p.23 |
| **Pyro-hydras** (6-7; Dungeon 11, 39, 45, 50, 54) | five to seven 12-headed pyro-hydras | many bites a round, fire | Resist Fire; fight in a corridor so the front hydra blocks the rest (p.55); Ice Storm (cold on fire beasts: **open** in the code), Hold Monster. 39 holds the **Silver Key** |
| **Driders** (6-11, everywhere) | 4-9 at a time, often with mages | they cast; magic resistance; poison | hit as many as possible each round to stop their spells; Bless and Prayer for the saves; keep them off the high-AC members (p.53). Their resistance: the spell plan's table |
| **Purple worms** (7; Dungeon 61, 66, 68) | one, four (the Gold Key), seven | swallow, poison sting, huge HP | kill at range; the nearest worm placed to block the others (pp.33-34, 57); Hold Monster; **don't fight 68 (seven)** unless the plan needs it (nothing is listed there) |
| **The Drider Base's iron golems** (7; 26) | five iron golems | only +3 weapons hurt them; **Fireball heals them** | Enlarge on the members with +3 or better weapons, Haste if it goes badly; Lightning Bolt slows them; everyone else away (they are slow). "Very difficult". The treasure room (27) behind is 1,000 gp, 1,000 pp, five items: **optional**. p.37 |
| **Ten remorhaz** (9; village 17) | ten remorhaz | one good hit swallows and kills any fighter | **optional** (nothing named in the room): skip it. If fought: all spells at once, the purple worm placing. p.41 |
| **White dragons** (9; village 27, 30) | ten sub-adults; five ancients | cold breath | Resist Cold on all; Fireball. 30-31 optional (five items, 67 gems, 15 jewellery). p.41 |
| **Three Ancient Red Dragons, twice** (10; Eastern Crevasses 8 and 14) | three each | three breaths a round | Bless, Prayer, Haste, Enlarge, Resist Fire on all before; spread; Hold Monster on two, the fighters on the third. p.43 |
| **Oswulf's gate** (10; 15) | five cloud giants and four white dragons, then five castle guards, four legionaries, three BC wizards, three legion wizards | boulders; the wizards' spells | Bless, Prayer, Enlarge, Haste, Resist Cold; magic-users' Globes last. The reward: the Silver Long Sword +5 and Silver Shield +5. p.43 |
| **Sargatha** (11; entrance and middle 21/23) | 4 basilisks, 4 storm giants, 6 medusae; later 6 storm giants, 4 cockatrices, 4 medusae | stoning; lightning | **don't sign, don't read her scroll: attack at once**; don't chase her into 22 (the teleport trap). Mirrors; Globes on the magic-users. pp.45, 47 |
| **Seven storm giants** (11; middle 9) | seven storm giants | Lightning Bolts that bounce off the walls | refuse the map (it is false; the true one is on their bodies); every caster a Minor Globe or Globe of Invulnerability; Fireball and Ice Storm **even on the party's own squares**. p.47 |
| **The Golden Warrior** (12; Sanctum 19) | a fighter with Plate +5, Shield +5, Girdle, Long Sword +5; six Dread Guards, four medusae, four Banite priests | his blows; the priests' Holds | Hold Person on the priests and Dread Guards (human); on the Warrior himself only if his record is human (**open**), else Hold Monster; mirrors; the prize is the game's best armour |
| **The Dreadlord** (12; Sanctum 22), "the most difficult battle in the game" | the lich, ten storm giants, six Banite priests | his spells; immune to nearly all magic; AC | Enlarge on GARRET, Haste, Bless, Prayer, a Globe of Invulnerability (scrolls) on every magic-user, **before the door** (the Globe stops all his spells but Hold Monster); if they win the initiative and cast, back round a corner and let them come; else Fireball and Ice Storm on the giants, Hold Person on the priests, while the fighters close on him. **He is immune to hold, fire, cold, lightning, Death Spell** (*code*): what hurts him is weapons (GARRET with the Golden Warrior's Girdle, DURGIN with the HQ's, a Potion of Giant Strength on TOMAS), **Magic Missile** (NESSA and FAELAR, every 1st-level slot), the mayor's and Mine 5's **Disintegrate** scrolls, Feeblemind; DURGIN's backstab once his guards are down. **No Harm** (Jeremy 08:57: ALWYN's Wisdom is 16). pp.51, 55 |
| **The Vault of the Soul** (12; 24): the last | twelve iron golems, six medusae | the golems (+3 weapons only, Fireball heals); stoning | mirrors; every +3 weapon (by then: the Silver Long Sword +5, Long Sword +5, +4s, Scimitar +5, Hammer +4, Mace +4); Enlarge, Haste; no Fireball. p.51 |

### The traps (who can find and disarm them)

**The rule in the code:** a script's trap test reads the party's thief skills (the best, the worst or the average of the
party, as the script asks); a member with no thief levels has them at 0. *code* (eclvm.pas, the party-attribute test)
Whether a cleric's Find Traps counts is **open** (the series lane's request on the board). So: **GARRET (or whoever has
thief levels: section 1) walks first in every trapped stretch**, and the trapped squares below are walked with a save
before them.

| Where (stretch) | Trap | Cost if sprung | Found and disarmed by |
|---|---|---|---|
| Marcus's house 11 (3) | a magic trap on entering | ~30 each | nothing: enter at full HP |
| HQ 17 (3) | a rolling sphere of flame | 2-8 each | a member with Dispel Magic can dispel it |
| Temple 22 (4) | an illusion of a horde | 6-11 each | recognised (a save) |
| Mine 2, 22 (4) | a trap door to level 3 | falling damage | SEARCH, a dwarf (DURGIN) or a thief |
| Mine 2, 21 and 23-25 (4) | trapped chests | **open** | a thief |
| the mines' "C" squares (4-5) | toxic fumes | serious damage if the party goes on | **a canary carried** (it dies first: turn back) |
| Mine 8, 82 (4-5) | the broken teleporter (the only way down) | 25-30 each, then ten umber hulks | unavoidable: go in at full HP |
| Dungeon 10 (6) | an illusion of torture | surprise by five driders, two necromancers, a medusa | a save (anyone) |
| Dungeon 12 (6) | poison gas | 2-20 each | a thief |
| Dungeon 16, 17 (6) | pits to level 9 | 1-6 each | **open** |
| Dungeon 18, 19 (6) | illusionary walls | — | a dwarf (DURGIN) sees them |
| Dungeon 27 (7) | a trap behind the riddler's image | 4-14 each | detect, then a thief |
| Dungeon 41 (7) | a trap cloaked in illusion: a drop to level 5 | the fall | **open** |
| Dungeon 51 (7) | the walls fall | 4-18 each | **open** |
| Castle entrance 8, 9, 10 (11) | spiked pit, scimitars, the ceiling | **open** | a thief |
| Castle middle 7, 8 (11) | ceiling, floor | 6-36 each | a thief |
| Castle middle 12, 13 (11) | ballista bolts | 6-36 each | a thief |
| Castle middle 22 (11) | teleport to the Dungeon | the walk back | a thief; don't chase Sargatha |
| Castle middle 28, 30 (11) | the lever; the "obvious trap" | 6-36 | don't pull, don't advance |
| Sanctum 3 (12) | the Dreadlord's image | attacking it teleports the party onto spikes and six medusae, then among iron golems | **let the image attack**: the illusion ends |
| Sanctum 9 (12) | illusory lightning on a lock | 5-30 to a lock-picker | **bash** the door |
| Sanctum 13, 18, 20 (12) | the key doors | the wrong key summons golems, pyro-hydras or medusae | the Silver Key at 13, the Gold at 18, the Brass at 20 |
| Sanctum 14 (12) | a trap | 4-24 each | a thief |
| Sanctum 15 (12) | four inactive iron golems | a fight | don't read the inscription, don't attack |

*book* (Cluebook pp.5-51)

### Given once: spend them on the hard fights, not before

| Item | Where | Spend it on |
|---|---|---|
| Potions of Speed | Well 20; Mine 2, 21; castle middle 1; middle 20 | the Dreadlord (a fighter each), the Vault |
| Potions of Giant Strength | Mine 2, 21; middle 15; middle 20 | the Dreadlord, the Vault (a fighter without the Girdle) |
| Potions of Extra Healing | Temple 7 (2); Mine 7 (2); the village king (3); middle 15; middle 20 | emergencies in the castle |
| Elixirs of Youth | Mine 2, 21; middle 1; middle 20 | the oldest after Haste (section 1's ages) |
| Scrolls of Protection from Dragon Breath | the old man (town 3); the Ruins' bier (5) | the Eastern Crevasses' red dragons (8, 14) |
| Necklaces of Missiles | Well 22; Mine 6, 61; Dungeon 39 | groups of driders, giants |
| Wands (Fireballs, Ice Storm, Lightning, Paralysis) | section 3 | Lightning on the iron golems (slows them); Paralysis on giants; the rest on groups |
| The Prison of Delight (Sanctum 8) | eight items, 8,000 pp | last, after the Dreadlord if the party wants the XP |

*book* (Cluebook pp.6-51; the scripts' lists in `docs/gear-maps.md`, *code*)
