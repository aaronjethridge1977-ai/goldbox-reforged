# Treasures of the Savage Frontier: the set fights, planned ahead (Strategist)

Gold Box Strategist 1, 2026-12-18 07:10 (started 07:02). For the Player: read `fight-card.md` first; this file
gives each set fight a plan in `fight-plan.md`'s shape, in route order. **The plan is a starting point, not the
fight's record:** at the door read the foes' records and the field (card 16) and check each "door check" line
below; where the field differs, keep the plan's idea, move the aim squares. Tags: *code* (the game's data or
the Curse reconstruction, read only), *book* (Cluebook), *seen* (our play), **estimate**, **open**.

**Strategist 2, 2026-12-18 07:2x:** every plan that ruled out an area spell rechecked on the blast's squares (card 3):
safe Fireball aims found for the ettin room (1a), Legson's (1b, Jeremy's (23,11)), the ranch house (1c) and
Triboar's east knot (2); the Kraken base's two aims confirmed (3); the Way Inn's field wasn't recorded (4: at the
door). Section 0's door checks: camp buffs carry into the fight (answered), USE stays on the menu after a hit (half
answered), Silence's reach still open; Treasures' casting delays from our logs. Strategist 1's clouds in 1a were out
of reach. Each change is marked in place.

## 0. The shape these fights share, and the answer to it

**The shape.** Hosttower sorceresses (MU8, 20 HP, AC 4: Lightning Bolt, Fireball, 2 Stinking Clouds) and Banites (C5,
22 HP, AC 3: 4 Hold Persons each) start in sight of the whole party; with 4-6 enemy casters, some act before each of
ours (card 1), so round 1 brings 2-5 bolts or holds whatever we plan. A bounced bolt kills a magic-user (47-50 HP);
a held member dies to one Kraken master's blow. The four losses all died in round 1-2 to exactly this (*seen*,
reports in `player_lab/p305, p307, p308, p310, p311`).

**What doesn't work, seen:** retrying the same start; Fireballs as the round-1 opener when the MUs are hit first
(both MUs lost CAST at the Way Inn); holds as the clerics' round-1 action (they rarely landed: the clerics were hit
or held first); falling back through a gap (jammed at Triboar).

**The answer, in four layers** (each one cheap; together they change the odds):
1. **Doorstep buffs, every set fight with casters** (camp on the square before the trigger, cast, save, step in):
   **Protection from Evil on every member** (+2 to every save against an evil caster's spell, -2 to an evil
   attacker's hit: *code*, Curse's effect 8; SIR has it already as a paladin, his fx list shows 8), **Prayer** (+1
   to our saves and hits, -1 to theirs; it lives on its caster: keep AMBER standing), **Bless** (+1 to hit).
   Save odds against a Banite's 3-target Hold Person go from about 45% to about 60% for clerics and fighters
   (**estimate**, AD&D 1e save tables: cleric 7-9 needs 12, fighter 7-8 13, MU 6-10 11; +3 from PfE and Prayer).
   A bolt is half damage on a save, so the same +3 keeps a magic-user alive through a bounced bolt more often.
   Durations (*code*, Curse; **check in Treasures**): cleric PfE 3 rounds a level (24), MU PfE 2 a level (18),
   Prayer 1 a level (8), Bless 6. **Prayer last**, then the step in.
   *Door check:* at round 1 the record dump shows each member's fx: PfE (8) on all, Prayer's effect on AMBER. If
   Prayer is missing, the camp cast didn't carry over: AMBER casts it in round 1 instead, and say so on the board.
   **Answered (Strategist 2, 2026-12-18, *seen*):** camp buffs do carry into the fight. Harpell's mansion (Player
   312): before the doorstep casts every member's fx was [] (SIR [8, 131, 10, 74]); after AMBER's Prayer and ANNA's
   Bless at (10,5), then INVESTIGATE, round 1's dump shows **49 and 1 on all seven** (`p312/harpell_foes.txt` against
   `harpell_foes2.txt`; AMBER's PRAYER count down one, ANNA's BLESS down one). So Prayer shows on every member, not
   on its caster only; keep AMBER standing anyway (whether it ends with her: **open**). The won fight is one
   observation; a second (any fight with doorstep buffs) confirms which of 49 and 1 is Prayer.
2. **Silence 15' on the casters' squares, not holds, as the clerics' round-1 action** (*seen*, Legson's: silenced
   Banites read 'SPELL ABORTED'). Aim at a square (AT:x,y) whose 3x3 holds the most casters; two clerics, two
   centres. *Door check:* after the Silence goes off, dump the foes: the ones with a silence effect show its
   reach (the radius is **open**: Legson's try 3 suggests a Banite one square from the centre still cast).
   *Still open after Player 312* (2026-12-18): at Harpell's ANNA lost CAST to the mage's round-1 Ice Storm and never
   cast it. Until it's measured, plan Silence as a 3x3 and keep every member 2+ squares (dx or dy) off its centre.
3. **What goes off at once, first** (card: round 1 favours instant): Magic Missile (5 missiles at MU9, about 17
   damage: a hit before a caster's turn costs it CAST), Stinking Cloud (2x2, range 3: helpless casters cast
   nothing), the fighters' blows on any caster in reach, **the wands and the Necklace by hand** (USE: Wand of
   Magic Missiles and Necklace of Missiles on SNOOZELEAF, Wand of Ice Storm on MISSILE TOE). Card 11 keeps charged
   items for fights the card's spells can't win: each fight in sections 1-4 has lost twice or more, so they
   qualify. *Door check (once, any fight):* whether a member hit before his turn can still USE a wand (CAST is
   lost; USE is **open**). If he can, the wands are the round-1 opener that can't be lost.
   *Half answered (Strategist 2, 2026-12-18, *seen*):* **USE stays on the menu** of a member hit before his turn.
   Harpell's round 1 (`p312/harpell_scr.log` 07:17:07-07:17:16): the Hosttower mage's ICE STORM hit six of ours
   (ANNA 66 -> 49, MISSILE TOE 50 -> 33, SNOOZELEAF 47 -> 30); at her turn (07:17:14) ANNA's menu read "MOVE AIM
   USE GUARD QUICK": no CAST, USE there (MISSILE TOE also had no CAST, `harpell.log`). Whether the wand then fires: still
   **open** (nobody tried): the first fight where a member loses CAST with a wand in hand, USE it and report.
4. **Area spells: draw the blast, then search every aim** (card 3, Jeremy 2026-12-18). Fireball takes every
   square with dx²+dy² ≤ 10 from the aim indoors. Search all the squares, **empty ones and the knot's far side
   included**, for the aim that holds the most casters and none of ours; only if there is none, wait for round 2.
   Tool: `~/gbr/strat_lab/fbaim.py <the map .out with its TERRAIN block> <caster letters> 10 <MU digits>` lists
   them best first and flags aims with no straight line (a wall between). Every field in sections 1-3 had one
   (below): "the knots are in contact" was never a reason by itself. **Two Fireballs on the same knot**, not one
   on each, when its sorceresses must die: they saved all six single Fireballs at the Way Inn (13-16 each, 20 HP);
   two kill them even when both are saved. Fireball is delayed: from round 1 on, **no member steps into the
   blast's squares** until it has gone off (each plan lists them). Whether the blast passes through walls: **open**
   (the tool counts by distance only).

**Casting delays in Treasures** (Strategist 2, 2026-12-18; replaces the Curse table this section leaned on; *seen*
through the fight tool's logs, `player_lab/p290-p312/*.log`, which print "casting time: its aim opens at a later
turn" for a delayed cast): **delayed:** Hold Person, Fireball, Spiritual Hammer, Prayer, Bless, Ice Storm, Hold
Monsters, Silence 15' (each logged so at least once; not every cast of them prints the line, why is **open**).
**Never logged as delayed:** Magic Missile (224 casts) and Stinking Cloud (64): instant, as the plans assume.
Dispel Magic (6) and the cures (24): no line either, so probably instant (**open**). Bless is delayed too: cast it
at the door, never in round 1.

**Memorization for a caster fight** (rest at an inn first; clerics slots 5/5/4/3, MUs 4/3/3/2/1, from the party
sheet `p311/party_sheet.txt`):
- AMBER: PfE x3, Bless, CLW; Silence x2, Hold Person x3; Prayer x2, Dispel Magic x2; Cure Serious x2, Neutralize Poison.
- ANNA: PfE x3, CLW x2; Silence x3, Hold Person x2; Prayer, Dispel Magic x3; Cure Serious x2, Neutralize Poison.
- MISSILE TOE: Magic Missile x3, PfE; Stinking Cloud x3; by the fight (Fireball, Hold Person, Dispel Magic); Ice
  Storm x2; Hold Monsters. SNOOZELEAF: the same, Cone of Cold for Hold Monsters.
  *Strategist 2 (2026-12-18):* every field in sections 1-3 has a safe Fireball aim (layer 4), so the MUs' 3rd level
  is **Fireball x2 + Dispel** in each of them (Fireball x3 for Triboar's two knots), not Hold Person.
- Dispel Magic frees a held member (ANNA freed two at Legson's, *seen*): a held member next to a Kraken master is
  freed before anything else that turn.

**Minor Globe of Invulnerability** (the card's first doorstep buff) **isn't in either book** (Player 311's party
sheet). No shop in the Cluebook sells it as a scroll (*book*: Orlumbor's, Port Llast's, Mirabar's and the Smuggler's
Dock's scroll lists; the Journal describes the spell, so Treasures has it). **It comes only from a training pick:
both MUs take Minor Globe at their next level (10)**, before Neverwinter if the XP allows. Then it goes on as the
last doorstep cast on each MU (it cancels spells below 4th level on its bearer, friendly ones too: PfE and Prayer
first; *code*, Curse effect 63; camp-castable, 1 round a level: **check in Treasures**: CAST in camp lists it).

**Crystals: a wrong colour isn't fatal** (*book*, Luskan event 13: "If the party has managed to get all this way
without collecting" one of each colour, Jagaerda gives the ones still needed). So in a crystal battle the casters
come first; the colour is tried for only when it costs nothing (the Lead's call: board, Requests).

---

## 1. Longsaddle (L): the party is here (Player 311, slot D `ts311_rested_D`, the inn (8,7))

The Lucky Paper mission needs **every** Kraken site cleared (*book*: Harpell's reward, a Ring of Fire Resistance and
a Wand of Lightning, comes then), and Luskan needs every mission: the ranches are on the main path, not minor.
**Released (the Lead, 2026-12-18 07:3x: Legson's and the ranch house yes, the ettin room first).** **Order: the
ettin room, then Legson's, then the ranch house, then the Big Star barn** (the clearest fields first; the ettin room
is the cheapest test of layers 1-4). **Harpell's mansion is won** (Player 312, 07:18, none down: a fresh planner's
plan with doorstep Prayer and Bless; `p312/plan_harpell.md`).

### 1a. The ettin room (byte 33: (2,9)/(4,9)/(3,10); 2 ettins 58 HP, 2 KMs, 4 sorceresses)
1. **Deadliest:** the 4 sorceresses (two bolts in round 1 killed SIULAJIA, 77 HP, *seen*); then the ettins (large: no
   Hold Person; Hold Monsters works).
   **Field** (`p310/ettinroom_map.out`, the same squares as Legson's for ours: AMBER (26,13), SIR (27,13), HAL (28,13),
   ANNA (29,13), SIULAJIA (27,14), MISSILE TOE (28,14), SNOOZELEAF (29,14)): sorceresses H (23,11), G (24,11), E
   (25,11), F (27,11); ettins A (25,12)-(25,13), B (26,11)-(26,12) (two squares each); KMs C (27,12), D (28,12); a wall
   along row 10 and at (28-29,11).
2. **Start:** keep it. *Door check:* run `fbaim.py` on the field; if it matches, the squares below stand.
3. **Doorstep:** layer 1 (PfE all, Bless, Prayer last). Memorization as section 0, MUs' 3rd level: Fireball x2, Dispel.
4. **Round 1** (*corrected by Strategist 2, 2026-12-18*: Strategist 1's clouds AT (24,11) and (26,11) were out of
   reach: from (28,14) a cloud reaches (27,11) but not (26,11), from (29,14) (28,11), *seen* at Legson's tries 1-2;
   both fit dx²+dy² ≤ 10 from the caster. And a Fireball fits, card 3):
   - SNOOZELEAF: **Fireball AT (23,11)** (H, G, E and both ettins; our nearest, AMBER, is d² 13 off: outside).
   - MISSILE TOE: **Stinking Cloud AT (27,11)** (instant; F, KMs C and D; (28,11) is wall).
   - ANNA: **Silence AT (24,11)** (H, G, E: the Fireball's three if it comes late or they save); AMBER: **Silence AT
     (27,11)** (F; AMBER and SIR are 2 rows below its centre).
   - SIR, HAL: the KM or ettin in reach; SIULAJIA GUARD where she stands.
   - **Keep out of the blast until it goes off:** (21-25,13), (22-24,14) and rows 11-12 west of x=27: nobody steps there
     (AMBER stays at (26,13) even if ettin A at (25,13) tempts her).
5. **Rounds 2+:** MISSILE TOE **Fireball AT (23,11)** again if H, G or E stands (two kill a 20-HP sorceress even on
   saves); Magic Missiles at F if free; MISSILE TOE's Hold Monsters at the ettins from round 3; the fighters kill
   the helpless (one blow) and the held; cures at half HP.
6. **Card:** 1-4 yes; 5 yes (clouds, MMs); 6 Hold Monsters on the ettins; 7 AIM; 8 yes; 9 stand (no pocket); 10 yes;
   11 wands kept unless round 1 misses; 12 strategy "cloud-and-silence" (doctrine S: interrupt the casters).
7. **Round-1 condition:** at the end of round 1, 3 of 4 sorceresses helpless, silenced or dead; none of ours dead.
   Missed: reload, and the next try opens with the Wand of MM and the Necklace (layer 3).

### 1b. Legson's ranch (byte 31, (13,0); 4 KMs, 6 Banites, a Kraken spy; 6 losses)
Field (unchanged in 3 tries, `p311/legson_map.out`): Banites J (24,11), H (25,11), G (26,11), I (27,11) in the back
row; Banite F (24,12) and E (29,12) at the ends of the front row; KMs D (25,12), B (26,12), A (27,12), C (28,12);
spy (30,12). Ours: AMBER (26,13), SIR (27,13), HAL (28,13), ANNA (29,13); SIULAJIA (27,14), MISSILE TOE (28,14),
SNOOZELEAF (29,14). A wall above row 10.
1. **Deadliest:** the 6 Banites (24 Hold Persons; a held member dies to one KM blow, *seen* 5 times).
2. **Start:** keep it (no other entry known). ~~The KMs are in contact: no Fireball~~ (*corrected, Strategist 2,
   2026-12-18, Jeremy's catch*: a Fireball **AT (23,11)**, an empty square, takes Banites J, H, G, F and KMs D, B and
   none of ours; `fbaim.py` on `legson_map.out` finds no better aim with a line).
3. **Doorstep:** layer 1, **PfE on all seven** (the KMs' -2 matters as much as the saves). What failed in try 3 was
   one Banite hold before the Silence: the +3 saves are what's new. MUs' 3rd level: Fireball x2, Dispel.
4. **Round 1** (rewritten by Strategist 2: one Fireball, one cloud, two Silences, a blow: each of the six Banites is
   met by two of them):
   - SNOOZELEAF: **Fireball AT (23,11)** (J, H, G, F; KMs D, B; our nearest, AMBER, d² 13).
   - MISSILE TOE: **Stinking Cloud AT (27,11)** (instant; I, KMs A and C, and (28,11) where the spy stood in tries
     1-2; seen in reach from (28,14) in try 1).
   - ANNA: **Silence AT (25,11)** (J, H, G, F, D, B: the Fireball's knot, for those who save or cast first);
     AMBER: **Silence AT (28,11)** (I, E, A, C; AMBER, SIR, HAL and ANNA are all 2 rows below its centre).
   - HAL: strike **E (29,12)** (beside him and ANNA; 22 HP: a hit costs its cast).
   - SIR: strike **A (27,12)** (in the cloud: it coughs, AC worse).
   - SIULAJIA: **GUARD at (27,14)** (Strategist 1 sent her to (25,13): that square is inside the blast, d² 8).
   - **Keep out until the Fireball has gone off:** (21-25,13), (22-24,14), and anything west of x=27 in rows 11-12.
5. **Rounds 2+:** a held member beside a KM is freed first (Dispel: ANNA, AMBER, then the MUs' Dispel); MISSILE TOE
   **Fireball AT (23,11)** again if J, H, G or F stands (two kill a 22-HP Banite even on saves: 9d6 halved twice,
   about 31); Magic Missiles at any Banite still casting (not helpless, not silenced: the dump says which); then
   Hold Person (both clerics, 3 targets) at the KMs; the fighters kill the helpless and the held.
6. **Card:** 1-4 yes (3: the aim found by the blast's squares); 5 yes (Fireball, cloud, Silences, a blow); 6 holds
   wait for the KMs, after the Banites are stopped; 7 AIM the cloud; 8 AIM the Fireball (line from (29,14) checked by
   the tool, the game's AIM decides); 9 stand; 10 yes (the inn after); 11 wands in round 2 if 2+ Banites are still
   free; 12 "burn-the-back, silence-the-rest"; 17: a 7th try, released by the Lead (07:3x).
7. **Round-1 condition:** at the end of round 1, 4 of 6 Banites helpless, silenced, held or dead, and no more than
   one of ours held. Missed: reload.

### 1c. The ranch house (byte 30, from (13,11): the clean front; 6 KMs, a Luskan spy, 2 Banites, 2 sorceresses)
Field (p310 try 2): ours SNOOZELEAF (25,11), MISSILE TOE (26,11), ANNA (25,12), HAL (26,12), SIR (27,12), AMBER
(28,12), SIULAJIA (29,12); KMs (26-30,13) and (28,14); Banites (27,14), (30,14); spy (29,14); sorceresses at the
back, about (31,14) and (32,14) (*door check*: their squares; the report gives both (31,14)/(32,14) and (31,15)/(30,13)).
1. **Deadliest:** the 2 sorceresses (one bolt along our line: SNOOZELEAF dead, HAL 35, SIR 16, *seen*), then the
   2 Banites.
2. **Start:** keep the clean front (13,11); not (14,10) (mixed in: the Banites' holds and the KMs together).
3. **Doorstep:** layer 1. MUs' 3rd level: Fireball x2, Dispel (*corrected, Strategist 2, 2026-12-18*: Strategist 1
   wrote "no Fireball: the knots are in contact"; the blast's squares say otherwise).
4. **Round 1** (Strategist 2: the blast worked out on the squares above, walls not recorded: *door check*, run
   `fbaim.py` on the fight's TERRAIN block, and use its best aim with a line if the field differs):
   - MISSILE TOE: **Fireball AT (31,15)** if it is floor (both sorceresses, Banite (30,14), the spy, KMs (28,14),
     (29,13), (30,13); our nearest, SIULAJIA (29,12), d² 13), else **AT (32,14)** (both sorceresses, the Banite, the
     spy, KMs (29,13), (30,13); SIULAJIA d² 13).
   - SNOOZELEAF: **Magic Missile at sorceress (31,14)** (instant: a hit before her turn costs her the bolt that killed
     him in try 2).
   - AMBER: **Silence AT (31,14)** (both sorceresses, the Banite (30,14), a KM; AMBER and SIULAJIA are 2+ off).
   - ANNA: **Silence AT (27,14)** (the other Banite; our row 12 is outside its 3x3).
   - Fighters: the KMs in reach, from where they stand. **Keep out until the Fireball has gone off:** for (31,15),
     (30-32,12), (29-33,13) and row 14 from x=28; for (32,14), (31-33,11), (30-34,12), (29-35,13). SIULAJIA stays at
     (29,12).
5. **Rounds 2+:** SNOOZELEAF **Fireball at the same aim** if a sorceress stands; the Wand of MM (SNOOZELEAF) on a
   free sorceress; Dispel the held; clerics' holds at the KMs and the Banite (27,14); kill the held.
6. **Card:** as 1b; 12 "burn-the-back-row".
7. **Round-1 condition:** both sorceresses silenced, held or dead by the end of round 1; nobody dead. Missed: reload.

### 1d. The Big Star barn (byte 124, (3,1); 4 KMs, a spy, 4 sorceresses, 2 Banites) and Harpell's mansion
Field not seen yet. **Big Star barn** (Strategist 2, 2026-12-18): at the door run `fbaim.py` on the field (casters:
the 4 sorceresses and 2 Banites); take its best aim with a line for SNOOZELEAF's round-1 Fireball and the same aim
for MISSILE TOE's in round 2; MISSILE TOE's round 1 is a Stinking Cloud on the nearest caster pair within dx²+dy² ≤
10 of him (the reach seen at Legson's), the clerics' Silences on the casters the Fireball misses (3x3, every member
2+ off the centre). Write the plan at the door from the field (fight-plan.md's planner), and list the blast's squares
nobody steps into.
**Harpell's mansion: won** (Player 312, 2026-12-18 07:18; `p312/plan_harpell.md`, fresh planner): doorstep Prayer +
Bless (both seen on all seven at round 1), MMs on a Banite and the mage, the fighters on the Banite in reach, holds
from round 2, Hold Monsters on the margoyles. The mage (MU8, 30 HP) opened with **Ice Storm on our back rows** (six
of ours, 17 each; ANNA and MISSILE TOE lost CAST): a Hosttower **mage** is an area caster like the sorceresses.

---

## 2. Triboar (K): the Waterbaron's crystal battle (K11, square (1,7), ECL1 24 byte 123; 2 losses)

Main path (the Yartar-Triboar mission). Door save: slot I `p308/saves/ts308_harpies_rested_I` (the inn, rested).
Field (`p308/wb_report.md`): ours in a diagonal band, SNOOZELEAF (25,11), MISSILE TOE (26,11), SIULAJIA (27,11),
ANNA (25,12), HAL (26,12), SIR (27,12), AMBER (28,12); a wall row y=10 with a 2-square gap at x=24-25.
**East knot in contact:** KM 8 (27,13), KM 10 (28,13), lord 12 (26,13), lord 14 (29,13), drider 16 (28,14), sorceress
18 (27,14), sorceress 20 (30,14). **West knot 4-6 off:** KM 9 (20,12), KM 11 (21,13), lord 13 (19,11), lord 15
(22,14), drider 17 (22,15), sorceress 19 (19,12), sorceress 21 (20,13).
1. **Deadliest:** the 6 bolt casters (4 sorceresses 20 HP; 2 driders 36 HP, MU8: Lightning Bolt, Ice Storm, Fire
   Shield); then the 4 Zhentil lords (87 HP, AC -3, THAC0 6, 1d10+5: they finish what the bolts start).
2. **Start:** keep it, the fall-back jammed (try 2). *Door check first (one look, reload after):* the event is
   entered from (1,6) facing S; if the walls allow entering (1,7) from another side, look at that field: the ranch
   house's two entries gave two different fields (*seen*). Take the one with the fewest casters within 6 of us.
3. **Doorstep:** layer 1. MUs' 3rd level: Fireball x3; MISSILE TOE keeps Hold Monsters (a drider).
4. **Round 1** (*rewritten by Strategist 2, 2026-12-18*: the east knot in contact has a safe aim too. `fbaim.py` on
   `p308/wb1.out`: **AT (28,16)** takes sorceresses 18 and 20, drider 16, KMs 8 and 10 and lord 14, our nearest d²
   16; (28,16) is floor and in line from both MUs. The west knot: **AT (20,13)** takes all seven, our nearest d² 26):
   - SNOOZELEAF: **Fireball AT (20,13)** (the west knot, all seven).
   - MISSILE TOE: **Stinking Cloud AT (27,14)** (instant: sorceress 18 and drider 16 helpless or coughing; (27,14)
     is the same offset from (26,11) as (27,11) from (28,14), seen in reach at Legson's).
   - ANNA: **Silence AT (29,14)** (drider 16, sorceress 20, KM 10, lord 14; our row 12 is 2 rows off).
   - AMBER: **Silence AT (20,12)** if AIM reaches it (sorceresses 19 and 21 and three more), else **AT (30,14)**.
   - SIR and HAL: **KM 8 (27,13)** from row 12 (in reach of both; it fell first in try 1: if the Lead keeps the
     colour, blue comes free). SIULAJIA stays at (27,11), between the MUs and the gap.
   - **Keep out:** nobody steps into rows 13-16 between x=25 and x=31 (the east blast's squares) or west of x=24
     (the west blast's) until both Fireballs have gone off.
5. **Rounds 2+:** MISSILE TOE **Fireball AT (28,16)** (the east knot, its casters that stand); SNOOZELEAF's second
   **Fireball AT (20,13)** if a west sorceress stands, else at (28,16); a third only at an aim `fbaim.py` lists for
   the field as it stands then. Magic Missiles and the Wand of MM at any sorceress or drider still casting; the
   clerics' Hold Person at the lords (3 targets; a held lord dies to one blow); MISSILE TOE's Hold Monsters at a
   drider (no Hold Person on them); Cone of Cold (SNOOZELEAF) at the west knot as it closes, if no member is in it.
6. **Card:** 1-4 yes (3: both aims from the blast's squares); 5 the cloud and Silences on the east casters, the
   Fireball on the west; 6 holds on the lords from round 2; 7 AIM the cloud; 8 AIM each Fireball; 9 the start
   kept, the other entry looked at; 10 yes; 11 the Necklace and wands qualify (two losses); 12 "cloud-near,
   burn-both"; 13 no Haste, no Lightning Bolt (bounces).
7. **Round-1 condition:** none of ours dead at the end of round 1, at least one Fireball on the west knot and one
   Silence on the east casters. Missed: reload. Two more losses with this plan: Jeremy plays it (the save is the
   door save above), or wait for Minor Globe (section 0).

---

## 3. Yartar (J): the Kraken base (J4, (14,15), ECL1 23 byte 126; 2 losses)

The book gives it as Yartar's Kraken headquarters (the Squid Shield +2 is on the must-not-miss list); the mission
itself ends with the Waterbaron (section 2): play it after Triboar. Door save: slot F `p307/saves/ts307_spies_rested_F`.
Field (`p307/kbase_report.md`): ours SIULAJIA (23,11), AMBER (25,11), MISSILE TOE (24,12), SIR (26,12), SNOOZELEAF
(25,13), HAL (27,13), ANNA (28,14), in a diagonal corridor. **West:** sorceresses P (22,6), R (19,6) (R out of sight at
the start), KMs (21,6), (24,7), 4 cockatrices (20-23,7), spies. **East:** sorceresses Q (32,10), O (33,11), KMs (34,12),
(35,13), 4 cockatrices (32-35,11-14).
1. **Deadliest:** the 4 sorceresses (bolts that bounce in the diagonal corridors: 27-54 a member); then the 8
   cockatrices (they cross the room in round 1; one touch turned ANNA to stone, *seen*).
2. **Start:** keep it (Player 307 found no square out of all sight within one move); the soft members end round 1
   behind a fighter (see 4).
3. **Doorstep:** layer 1. MUs' 2nd level: Stinking Cloud x3 (cockatrices in contact: a helpless one dies to one blow);
   3rd: Fireball x2, Dispel. MISSILE TOE keeps Hold Monsters (cockatrices are monsters).
4. **Round 1:**
   - ANNA: **Silence AT (32,11)** (Q and O both inside; 4 from her).
   - AMBER: **Silence AT (22,6)** (P, a KM, three cockatrices).
   - MISSILE TOE: **Fireball AT (21,6)** (the west knot: P, R, both KMs, the 4 cockatrices, a spy; our nearest d²
     29; *Strategist 2, 2026-12-18*: `fbaim.py` on the report's field confirms the knot and moves the aim one row up
     from (21,7), d² 20, for the same nine).
   - SNOOZELEAF: **Fireball AT (34,12)** (the east knot: Q, O, both KMs, the 4 cockatrices, a spy; our nearest d²
     40; confirmed). One per knot here: the sorceresses are silenced, the Fireballs are for the cockatrices (23 HP: a
     failed save kills); each MU's second Fireball goes on the same aim in round 2 if a sorceress there stands.
   - SIR: to ANNA's east side (between her and the east cockatrices) and GUARD; HAL: GUARD beside SNOOZELEAF;
     SIULAJIA: GUARD at the west end. Fighters take the cockatrices' touches (THAC0 15 against SIR's AC -8).
5. **Rounds 2+:** Stinking Cloud on cockatrices in contact (2x2, aim on their side so no member is inside); MISSILE
   TOE's Hold Monsters at 4 cockatrices; Magic Missiles at R when she comes into sight and at any sorceress not
   silenced; fighters kill the helpless and held first. A stoned member: finish the fight, then the Lead (no stone
   cure known in Treasures' lists to 5th level: **open**; reload is the rule for a death, ask for stone).
6. **Card:** 1-4 yes; 5 Silences and Fireballs at the casters' knots; 6 Hold Monsters on cockatrices; 7 clouds from
   round 2 with AIM; 8 yes; 9 stand, fighters screen; 10 yes; 11 the Wand of Ice Storm on a cockatrice group if two
   or more reach the line; 12 "silence-and-burn"; 13 no Lightning Bolt (diagonal corridors bounce).
7. **Round-1 condition:** none of ours dead or stoned at the end of round 1, both Silences landed or Q, O and P down.
   Missed: reload.

---

## 4. The Way Inn (I): 13, Redbeard's room ((7,15)/(8,15); 2 losses)

Main path: it finishes the Daggerford-Way Inn mission, and Neverwinter won't let the party in before it (*book*).
Field (README 'Player 305'): ours in the corridor between two knots (23-28,11-14). **West (20-24,6-8):** 3 sorceresses,
2 great margoyles, 3 neo-otyughs. **East (32-36,10-13):** 3 sorceresses, 2 great margoyles, 3 otyughs, a Zhentil lord.
All six sorceresses see every member at the start.
1. **Deadliest:** the 6 sorceresses: five bolts in round 1 before either MU acted (try 2, *seen*); all six saved the
   single Fireballs (13-16 each, 20 HP). Great margoyles take no Fireball damage.
2. **Start:** this is the hardest of the four: six casters in sight, both knots out of cloud and blow reach.
   *Door check first:* enter by the other square ((8,15) if (7,15) was used, and from the east side by the stairs
   (9,5) -> (9,13), README 'Player 305') and compare the fields; take the one with fewer sorceresses in sight.
3. **Doorstep:** layer 1. MUs' 3rd level: Fireball x3.
4. **Round 1:**
   - ANNA and AMBER: **Silence on the two densest sorceress squares** (one per knot, or both on the knot with
     three sorceresses adjacent: read their squares in the dump; aim each at a square whose 3x3 holds 2-3).
   - MISSILE TOE and SNOOZELEAF: **both Fireball the same knot** (the one the Silences don't cover), so its three
     sorceresses die even on saves. *Strategist 2, 2026-12-18:* the field's squares weren't recorded (README gives
     only the knots' boxes): at the door run `fbaim.py` on the TERRAIN block and take its best aim with a line for
     each knot (try 1 used (21,7) and (34,12), the Kraken base's aims: check them, don't assume); not "4+ from our
     nearest member" but "no member within dx²+dy² ≤ 10" (card 3).
   - Fighters: GUARD beside the MUs and the clerics (the margoyles and otyughs come to us).
   - If layer 3's door check found that USE works after a hit: SNOOZELEAF opens with the Necklace at that knot
     and keeps his Fireball for round 2.
5. **Rounds 2+:** the second knot gets the two Fireballs if its Silence missed; MMs and the Wand of MM at any free
   sorceress; then the margoyles with magic weapons (immune to Fireball; Hold Monsters, MISSILE TOE); the clerics'
   holds at the lord.
6. **Card:** as section 2; 12 "silence-one, burn-the-other".
7. **Round-1 condition:** none of ours dead and at least four sorceresses silenced or dead by the end of round 2
   (round 1 alone is too much to ask here). Missed: reload.
**If this loses twice more: wait for Minor Globe.** The fix the card names (a globe on each MU) is what this fight
needs; it comes with the MUs' next training. Mintarn, Orlumbor and Farr Windward are reachable from the Smuggler's
Dock without Neverwinter (*book*, the route draft), so the order can carry the party to level 10 first: the
Lead's call (Requests), since leaving Mintarn or Orlumbor costs Siulajia to the pirates until Luskan.

---

## 5. The Tower of Twilight (M, optional, beside Longsaddle): the early road to Minor Globe

**Why it's here:** Malchor Harpell trains **one** magic-user for 500 platinum once the maze is cleared (*book*), and
the script's award is exactly a level's experience from level 6 up (*code*, savage-frontier.md section 2: 115,000 at
level 9). So one MU can reach 10 now, train at a hall, and **pick Minor Globe** before the Way Inn's 13 and
Neverwinter. The other MU picks it at his own 10th. Not needed for the game (*book*): **the Lead's call** (Requests);
my recommendation: yes, right after Longsaddle, MISSILE TOE first (he casts the round-1 holds the globe protects).
*Check first:* each MU's XP (the character sheet): if both are near 10 anyway, the Tower is only an XP stop.

**Its fights** (*book*; records at the door): the maze's **electric spiders** (event 6, choose HACK: retreating
gives them surprise) and an **iron golem** (one of the two the party must clear); a banshee behind an illusory
wall (4); at the tower's foot an old woman (9): **TALK**, never shake her (spectres attack with surprise).
- **Electric spiders:** kill them first with Magic Missiles before their turn (Leilon's 24 HP spider dropped a
  full-HP MU in one enemy round, *seen* Player 297/298); keep the MUs out of their line; Neutralize Poison ready.
- **The iron golem:** magic weapons +3 or better (SIR's Sword of Stonecutting +3; the Sword of Stalking +4,
  two-handed: shield off first); **no Fireball** (it heals it, the route draft); the book's Lightning Bolt (slows it)
  from a member with no one behind the golem's line (bounces); the others stand clear while the fighters hit it.
  Hold and charm don't take golems. Doorstep: Bless, Prayer.
- **The banshee and spectres:** the clerics TURN first (level-8 clerics ended Loudwater's and Secomber's undead,
  *seen*); the banshee's wail: unknown in this engine (**open**: read its record at the door).

---

## 6. The route ahead: plans from the Cluebook (no records yet)

These fights haven't been seen. Each plan is the Cluebook's text (*book*, paraphrased) and the kinds met so far;
**at the door** the Player reads the records and the field and has a fresh planner fit the plan to them
(fight-plan.md), with this section as its starting point. Order: the route draft's (savage-frontier.md Inbox, Player
285), Neverwinter first (the pirates take Siulajia when the party leaves Mintarn or Orlumbor). Two tools join on
the way: **scrolls go off at once** (*book*, the Fireshear page: "spells cast from scrolls take effect immediately"),
so a scroll's Hold or Fireball is a round-1 action no initiative can beat; the magic shops are **Orlumbor's,
Neverwinter's and Mirabar's** (*book*, the shop list): buy every Hold Person / Hold Monsters / Charm Monsters scroll
Mirabar has, and Neverwinter's potion of speed. And **Minor Globe on both MUs** (section 0, section 5).
**Foes' answers** (*book*, the monster pages): fire giants, efreet, fire giant mages, hell hounds: no Fireball (cold,
Ice Storm, Hold Monsters; Lightning Bolt for efreet); margoyles: magic weapons, Ice Storm (great margoyles took no
Fireball damage, *seen*); manticores throw tail spikes first (casters out of sight until ready, then area spells);
kamfults hold and squeeze (Stinking Cloud, Hold Monsters); bulettes: Fireball, Lightning; iron golem: +3 weapons,
Lightning Bolt slows it, Fireball heals it, nothing else works; stone golem: +2 weapons (the Sword of Stonecutting
doubles), it casts Slow (Dispel); cyclopskin: Stinking Cloud, Hold Monsters; ice hounds: Fireball (cold does
nothing); yeti take 1.5x from Fireball; vampire, spectres: TURN, Fireball or Lightning (cold does nothing).

**What the scripts hold** (Strategist 2, 2026-12-18, *code*: Guide 18's `sfscan` groups,
`.lab/guide18/savage/tr_groups.json`, read only; the monsters each once-only fight loads, its XP, the per-monster XP
in brackets as a rough strength; the records' HP, AC and spells aren't in that data: card 16 at the door). Which
Cluebook event each group is: **my match by its make-up (estimate)**. Known records: Hosttower sorceress MU8 20 HP
AC 4 (Lightning, Fireball, 2 Stinking Clouds); **Hosttower mage MU8 30 HP AC 5 (Hold Person, Fireball, Lightning,
Ice Storm, Stinking Cloud; opened Harpell's with Ice Storm on six of ours, *seen* Player 312)**; Kraken master F8 47
HP AC 1; Zhentil lord 87 HP AC -3.
- **Neverwinter:** (a) **5 fire giants [3564], 5 fire giant mages [4060], a Hosttower mage [950], a Kraken spy:
  39,380 XP** (event 15, the mage training fire giants); (b) 8 manticores [765], 2 Zhentil lords [2636]: 11,392;
  (c) up to 3 KMs, 3 Zhentil fighters [265], 3 manticores, **5 sorceresses [750]**: 9,765 (six variants, the
  smallest 4,862; the cell 12-13 or the base 25).
- **Mintarn:** (a) 4 fire giants, 4 cyclopskin [265], **4 fire giant mages**, a KM: 32,531; (b) 3 fire giants, 4
  neo-otyughs [2310], 2 fire giant mages: 28,052; (c) 3 fire giants, a giant skeleton [1355], 3 fire giant mages, a
  Hosttower mage: 25,177 (a-c: events 11, 14, 19); (d) **the HQ (15), in waves**: sorceresses 3, 1, 1 and 4, KMs 2
  and 4, Zhentil captains [1296] 2 and 4, cyclopskin 2: 20,906; (e) an efreeti [2650], 3 Zhentil lords, 3 Hosttower
  mages, a fire giant mage: 17,468 (event 13, as the book says); (f) 6 neo-otyughs, 2 otyughs: 15,836; (g) 2 fire
  giants, 2 cyclopskin, 3 Zhentil lords: 15,566 (event 12); (h) 3 hill giants [2030], 3 cyclopskin, a Waterdeep
  guard: 7,150.
- **What follows:** the fire giant mage is worth more than a fire giant (4060 against 3564): treat each as a
  sorceress with a giant's HP; **Neverwinter (a) has six area casters** (five fire giant mages and a Hosttower
  mage), the biggest caster knot met so far, and none of it is a person (no Hold Person, no Charm Person but the
  mage) and none of the giants burns. That fight wants Minor Globe on both MUs (blocks Fireball on its bearer),
  **Resist Fire on every member** (section 6b's line) and the cold spells; if the Lead's order puts Neverwinter
  before the MUs' 10th level, it is the place to ask for the Tower first (section 5).

### 6a. Neverwinter (Q)
In: submit to the search; rent a boat and hide it to skip later searches; free the ambassadors before exploring
(a second arrest exiles the party to Farr Windward); stay away from Lord Nasher's house (22) until then; **don't talk
to the Fat Man** (26: the cheer gives the Krakens surprise).
- **12-13, the Kraken stronghold's cell (manticores, Zhentil fighters; required).** Manticores' spikes come first:
  the MUs and clerics start the fight out of the manticores' sight if the field allows (card 9), else behind the
  fighters; round 1: Ice Storm or Fireball at the manticores (4+ off), the clerics' Hold Person at the fighters
  (persons, 3 targets); Stinking Cloud on whatever reaches the line.
- **15, a mage training fire giants.** Magic Missile at the mage before his turn (instant); MISSILE TOE's Hold
  Monsters at the giants (the book: hold and charm monster, cold); SNOOZELEAF's Cone of Cold, both Ice Storms and the
  wand at the giants; no Fireball. Resist Fire on the front line at the door (the mage's Fireball).
  *Strategist 2 (2026-12-18), from the scripts (group (a) above, estimate):* the "mage" comes with **five fire giant
  mages**, not only giants: Resist Fire on **all seven**, not the front line; round 1's instant attacks (MMs, the
  Wand of MM, the Necklace) go at the casters nearest to acting: the Hosttower mage first (30 HP: two MMs), then a
  fire giant mage; Silence on the densest 3x3 of fire giant mages (they're casters: Silence stops them whatever
  they are); Ice Storm (blast squares worked out like a Fireball's at the door: its reach in Treasures is
  **open**) on the giants' knot from round 2. Doorstep: layer 1 plus Resist Fire.
- **25, the main Kraken base: a crystal battle** (KMs, Zhentil captains, sorceresses, manticores). The section 0
  shape plus spikes: layer 1 at the door; Silence on the sorceresses' squares; two Fireballs on the farther knot
  (manticores and sorceresses together); the clerics' holds on the captains from round 2. **The colour:** the party
  has only green so far; if a KM (blue) or a Zhentil (red) is the fighters' natural first kill, take it, never at the
  cost of the casters (section 0).

### 6b. Mintarn (N)
In: accept Jagaerda (17: "an excellent fighter"). Clear Southclaw Fort, then the five warehouses (11-15). No rest in
the Fort until it's cleared; the wharf's disguised Zhentil bands (up to 5) until the warehouses are cleared.
**Memorize for giants:** MUs Ice Storm x2 each (plus the wand), MISSILE TOE Hold Monsters, SNOOZELEAF Cone of Cold,
Stinking Cloud x3 (cyclopskin), one Hold Person (lords, Hosttower mages), one Fireball (mages and lords only);
clerics: Resist Fire on every member at the door (fire giant mages' Fireballs: half damage, +3 save; *code*, Curse
effect 20; 10 rounds a level), Silence for the mages' knots, Hold Person.
- **11, 14, 19 (fire giants, fire giant mages, a Hosttower mage, a giant skeleton, neo-otyughs, cyclopskin, a KM):**
  round 1 Magic Missiles at the casters (Hosttower mage first: a person, **30 HP** (*seen*, Harpell's; Strategist 1
  wrote 20): two MMs; then the fire giant mages: Fireball doesn't hurt them, *seen*), Hold Monsters at the giants,
  Stinking Cloud on cyclopskin in contact; Ice Storms on the giants' knot from round 2. *Scripts (Strategist 2):*
  2-4 fire giant mages in each, so Resist Fire on all seven at each door.
- **12 (fire giants, cyclopskin, disguised Zhentil lords):** clouds on cyclopskin, Hold Person on the lords (a held
  lord dies to one blow), Hold Monsters on the giants.
- **13 (lords, Hosttower mages, a fire giant mage, an efreet):** Silence on the mages' squares; MMs at a mage; the
  efreet: Ice Storm, Cone, swords (no Fireball).
- **15, the HQ: a crystal battle with reinforcements** (KMs, Zhentil captains, sorceresses behind cyclopskin; more of
  each in later rounds). Don't empty the spells in round 1: the section 0 opening (Silences on the sorceresses,
  clouds on the cyclopskin wall), then **one Fireball per MU kept for each wave** (wave sorceresses arrive bunched).
  *Scripts (Strategist 2, estimate):* the waves load 3, 1, 1 and 4 sorceresses (nine in all), 2 then 4 KMs, 2 then
  4 Zhentil captains, 2 cyclopskin: the last wave is the biggest, so keep two Fireballs (one each MU) for it, aims
  from `fbaim.py` on the field as it stands when it arrives.
- **13** holds **three Hosttower mages** (Ice Storm casters, *seen* at Harpell's) with the efreet and 3 lords
  (*scripts*): Silence on the mages' 3x3 first, MMs at the mage outside it.
- **20, the Fort's point (two efreet, neo-otyughs, hill giants):** Hold Monsters at the hill giants; Ice Storms and
  Cone at the efreet. Its loot (a composite long bow, two sets of magic arrows) is for Fireshear's beholder: keep it.
- **Leaving:** the pirates take Siulajia (SIR fights worse until Luskan): see the Lead's order question.

### 6c. Orlumbor (O)
Buy the Smuggler's Dock's tunnel map first. **2, the Talos temple: a crystal battle** (all three branches and hell
hounds): layer 1 **plus Resist Fire on every member** (hell hound breath); Silence on the casters; cold on the
hounds (Ice Storm, Cone); holds on the KMs and lords from round 2. **3, 9, 10, 18 (bulettes; kamfults and vilstraks;
bulettes join in rounds 2 and 4):** spend slowly: Stinking Cloud and Hold Monsters on kamfults, Fireball on the
bulettes as they surface, a spell kept for each reinforcement round. The shop: MU scrolls (Slow, Blink, Stinking
Cloud; Fear, MM x2), a cleric scroll with Heal, a wand of ice storm: buy the MM scroll and the wand.

### 6d. Farr Windward (P)
Accept Ougo (1). **2** only if Orlumbor's temple wasn't won: a section 0 caster fight (KMs, spies, mages,
sorceresses). **6 and 11 (Orlumbor guards and greater margoyles):** magic weapons on the margoyles (the Sword of
Stonecutting), Ice Storm (not Fireball), Hold Person on the guards; the brand fight (whichever comes second) is
needed for Ougo's plan. **15:** with the brand, the guards let the party by.

### 6e. Port Llast (R) and the sea tour (S): optional, but two prizes
**Take the sea tour first** (Port Llast 11, 9 AM-4 PM): it shrinks the Kraken HQ (20) to one spy, whose desk holds
the **ring of electrical immunity** (lightning: the sorceresses' bolts) if he's killed before he calls for help:
MMs at him in round 1. The tour's pirate battle comes in waves (pirates, Luskan fighters, then Hosttower mages):
spells kept for the mages; go to the bridge at once (2) and turn back. **19, the iron golem(s):** +3 weapons
(SIR's Stonecutting; the Sword of Stalking +4), the scroll Lightning Bolt (instant) and MISSILE TOE's book one to
slow it, no Fireball; finish fast: a second golem comes from behind. **21, a black-robed spy with Slay Living:**
hit him every round (Magic Missile each round, instant). **3, the spider queen** (her electric allies attack first:
start spread, Neutralize Poison ready); **2, spectres:** answer "not afraid"; **22:** spiders and cockatrices, more
from behind in round 2: back to a wall.

### 6f. Luskan (T), first and second visit
**Never BASH the Hosttower gate (7).** **20 (stone golems, guards, mages):** the Sword of Stonecutting on the golems
(doubles), Dispel for their Slows, Silence on the mages. **21, Siulajia's rescue (margoyles, Luskan guards and
captains, Banites):** the Longsaddle shape again: layer 1, Silence on the Banites first, holds on the captains, magic
weapons on the margoyles. **16, the strong guard force before Jagaerda (second visit):** Hold Person (3 targets) on
the guards' front, Fireballs on the rear knot. **13, Jagaerda:** gives any crystal still missing (section 0;
*check* her line in DOSBox).

### 6g. Ruathym (U)
**Sneak in; never bash the auditorium door (17).** **The book's hint (16): don't let Redleg join** at his cell:
alone he reaches the docks and the pier battle (7: guards, captains, spies, mages, reinforced three times) never
comes. Whether to take that hint is the Lead's call (the route draft has it open). **15, two Luskan captains at
Redleg's cell (required):** Hold Person, then blows. **11, the mansion (optional; the Bloodaxe and the Redshield,
must-not-miss):** spectres, wraiths, wights from front and behind: back to a wall, both clerics TURN in round 1.
**2, 12:** pirates and witch doctors with the first attack: a doorstep Prayer.

### 6h. Mirabar (V)
Check the CROWN (nine missions); **buy the Hold Monsters / Charm Monsters / Hold Person scrolls and the Cone of Cold
scroll** (shop 8). **14, the Council (required), the biggest caster fight:** KMs and sorceresses, then more, then
Zhentil lords and more sorceresses; Mirabar's dwarves fight for us. Round 1: **the scroll holds** (instant) on the
sorceress knot nearest us, Silences on the next, Minor Globes on both MUs from the door; one Fireball per MU kept
per wave. **29, four black-robed spies (high-level clerics, Slay Living):** hit every one every round: MMs, the
Wand of MM, arrows, scroll spells; Silence on their square in round 1. **12 (mages and a Banite with a boat):**
attack at once (sneaking off gives them surprise).

### 6i. The Firemines (X) and Fireshear (W): two-stage fights, no rest between
**Firemines first** (the shops reopen). **X6 (yeti, ice hounds, yeti chiefs; then the grand yeti):** stage A with
as few spells as possible (Fireball the yeti: 1.5x; ice hounds: Fireball, cold does nothing; the scrolls); stage B:
everything on the grand yeti's escort, **not on him** (magic resistance), then the fighters on him. Some members
flee for a while (fear): **open** whether Remove Fear exists here. **W15, the beholder (stage A: ice hounds and yeti
chiefs; stage B: the beholder with yeti and hounds):** spells bounce off it: Hold/Charm Monsters on the lesser foes
to build a "living wall", **bows** (Mintarn's composite bow +2 and arrows +2/+3, HAL's bow +2, SIR's composite +1)
until it's hurt, then everyone hits it in one round; clerics carry Dispel x3 (its Slow and Fear). Check the scrolls
before sailing to the Ice Peak.

### 6j. The Ice Peak (Y 1-4) and the finale
**Aurilssbaarg (1):** never Rolsk's office (11); tell the Northmen the truth (they become allies). **Bjorn's Hold
(2):** destroy both black-robed bands before they meet; **3** (spies and mages resting; masters and spies join in
rounds 1 and 3): Charm and Hold first, back to a wall; **4** (a big band raising a fire elemental): Silence and holds
on the casters at once. **Leaving Bjorn's Hold is no return** (shop, save). **Icewolf (3):** a new save slot; bash the
chest's top (5), never pick it; train and heal before Bleak Sky (14: no return); rest fully at 15. **Freezefire's Lair
(4):** cloud giants (1-3: Hold Monsters, Charm; the shamans cast: MMs at them); **the vampire (7):** TURN, Fireball or
Lightning; the coffin's scroll (2 Restorations, a Resurrection) is for the finale; white gorgimeras (12): Hold
Monsters and Fireball, members without cold resistance out of the breath; a stone cure ready (the Mirabar rod of
stone to flesh). **The finale (14), two halves:** (1) black-robed men at the dragon and more from the tunnel behind,
dwarves with us: **Charm Person / Charm Monsters on the strongest enemy casters first, then Hold Monster**, Minor
Globes and layer 1 at the door; one survivor wins it; heal before the half ends. (2) **Freezefire, a very ancient
white dragon** (cold breath, spells, magic resistance; cold does nothing): the party **spread out and away from the
dwarves** (the breath goes where it hits most: let it take the dwarves), Resist Cold on every member at the door of
the half if the game allows a camp between (**open**), then close in and hit. Fireball and Magic Missile for the
spells that get through; Haste here is worth its year (card 13).
