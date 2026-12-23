# Rematch: the beholders (type study): L7's beholder war and L9's gorgon patrol

Rematch lane, chat 1 (2026-12-23 08:05-08:2x). Steps 1-2 begun; 3-6 open. Sources: `player_lab/p503`, `p504`
(`war2_log.txt`, `defeat_L7war.md`, `aim*/d*.png.txt`), `p508` (`fire_log.txt`, `plan_L9patrol.md`), the records
(`mon.py`), and the L9 "won" save `p508/saves/dq_I_L9won_stoned508` read in the lane's own DOSBox (:98).

## Step 1a. The records (MONCHA.GLB, `mon.py ID`; offsets from the start of the run of eleven 0x0A bytes, `r`)

| | beholder (4) | gorgon (20) | umber hulk (12) | fire elemental (43) |
|---|---|---|---|---|
| XP (word at +2; *code*, 489) | 14,400 | 2,000 | 1,864 | 3,930 |
| HP (r+15) | 75 | 36 | 47 | 72 |
| AC (AIM panel, *seen*) | 0 | 2 | 2 | 2 |
| saves (r+17..21: para/poison, petri, rod, breath, spell) | 3 4 5 4 6 | 10 11 12 12 13 | 8 9 10 9 11 | 4 5 6 4 7 |
| = the AD&D fighter save row | F17+ | F7-8 | F9-10 | F15-16 |
| movement (r+22) | 3 | 12 | 6 | 12 |
| level / HD (r+23, again at r+0x2B) | 17 | 8 | 10 | 16 |
| r+13 (probably 60 - THAC0, the Krynn stored form: **unconfirmed**) | 53 | 48 | 48 | 52 |
| flag byte r+0x20 | **0xB2** | 0x80 | 0x80 | 0x80 |
| attack bytes from r+0x36 (n, sides read as gorgon 2d6, elemental 3d8: **tentative**) | 1d8? | 2d6 | layout differs | 3d8 |

Saves, movement and level are read from four records against the AD&D tables (every one fits); the rest is open.
**0xB2** (bits 0x20, 0x10, 0x02 over 0x80) is also on black pudding, spore, the dragon heads (56, 62, 65, 67, 71)
and records 25, 36, 38, 70, 80, 87: **meaning unknown** (a magic-immunity bit is a guess, not a reading).

## Step 1b. The beholder's behaviour (*seen*, the two logs)

- **Spells do nothing to it.** L9: three MMs at the beholder, no "TAKES" line, 75/75 after (fire_log, Player 508).
  L7 try 2: the DBF's and Fireball's damage lists name gorgons and hulks only, never a beholder, though the blasts
  covered beholder squares (war2_log). Its own FEAR: "BEHOLDER IS UNAFFECTED" on the other beholders.
- **Weapons do hurt it:** AXEL hit a beholder for 12 (L7) and 17 (L9); beholders at 60, 54, 7 seen in L7 try 1's aim
  panels after melee and blasts (which did what is not read).
- **Its turn:** up to four rays in one turn (DISINTEGRATE, FLESH TO STONE, DEATH, CAUSE SERIOUS WOUNDS 7-11 damage),
  then a spell (FEAR on an area, SLOW on an area, SLEEP: often "SPELL ABORTED"), and a bite (5 on AXEL from behind).
  Rays reached the back row (LUNA, MOONSHINE) in L9. Ray range: **not read yet** (step 1's open line).
- **FEAR** makes members flee: "IS FORCED TO FLEE" on AXEL's turns for many rounds (L9): a fleeing fighter can't
  attack, and a fleeing member gets bitten "from behind". Minor Globe / Prayer didn't stop the rays.
- Gorgons: FEAR also takes them ("GORGON FLEES IN TERROR"); MMs 23-34 a cast kill one in 1-2 casts.

## Step 1c. The fields (from the reports; to be redrawn from the door saves in step 1's second pass)

- **L7 22,3** (ECL 12 A732): a corridor three squares high; 4 beholders (2x2 figures), 4 hulks, 4 gorgons; **two
  beholders touch AXEL and SIR at the start**; the rest at x -7..-13. All in sight. Main path (AVOID: NO ROUTE).
- **L9 2,25** (ECL 12 ev 74, A58D): 8 gorgons touching the front row at the start; one beholder out of sight at the
  start, which then came on (move 3). Main path.

## Step 2. Failure analysis

**L7 try 1 (Player 503):** won, five members at 0 HP; status not read (the DOSBox was rebooted).
**L7 try 2 (Player 504), round 1** (war2_log): FEAR: SIR and MOONSHINE FLEE IN TERROR; a FLESH TO STONE ray:
**SIR IS STONED**; SLOW on LUNA and BOO; DEATH and DISINTEGRATE rays (targets not shown); CAUSE SERIOUS 10 on AXEL.
Our actions that did nothing: BOO's Silence 15' on a beholder (it cast FEAR, SLOW, SLEEP after), the DBF and
Fireball as far as the beholders went (they killed a gorgon, hurt hulks). Then QUICK: a wipe.

**L9 try 1 (Player 508):** the gorgons died to MMs (all 8). Then the lone beholder, in this order (fire_log 690-790):
FEAR (SIR flees), rays: **BOO IS STONED**, CAUSE SERIOUS 11 on LUNA, **LUNA IS DISINTEGRATED**, **MOONSHINE IS
KILLED** (a DEATH ray), AXEL "IS FORCED TO FLEE" every turn after (FEAR). Our actions that did nothing: every MM at
the beholder (six casts at least), MOONSHINE's and LUNA's GUARD turns. **The README's "SIR petrified, four at 0 HP"
is wrong:** the save `dq_I_L9won_stoned508`, VIEWed in DOSBox :98 (2026-12-23 08:09), reads **SIR PETRIFIED, AXEL
OKAY 61/127, BAND DEAD, BOO PETRIFIED, LUNA GONE, MOONSHINE DEAD**: three dead, one gone for good, two stoned
(second look: the log's IS DISINTEGRATED / IS KILLED lines above agree for LUNA and MOONSHINE; BAND's death is not
in the log's text: read from the save only). The XP (28,400 each) went to AXEL alone in that save.

**What decided both:** the beholder's rays are save-or-die every turn, at range, on several members a turn; FEAR
takes the fighters out of melee; and our damage was spells, which do nothing to it. The only thing that hurt it was
a fighter's weapon.

## Step 1, second pass: L7's round 1 read in DOSBox (Rematch 2, 2026-12-23 08:20, slot F, reloaded after)

Door save `rm1/saves/dq_F_L7war_door503` booted on :98: the party at 23,3 facing north, 2:05 PM, SEARCH on, no buffs.
One step west (2:15): "A BATTLE GOING ON TO YOUR WEST ... TAN BEHOLDERS ... RED-BROWN BEHOLDERS ... AS SOON AS YOU
ENTER THE CHAMBER, BOTH SIDES GIVE UP THE BATTLE TO CONCENTRATE THEIR ATTACKS ON YOU": no choice is offered; combat
at once. **The field** (screen, first grab): the party in a corridor three squares high, two beholders (2x2) at its
west end, one touching SIR's and AXEL's squares; the corridor runs on east past the party (the AIM cursor shows open
floor east, with a diagonal wall south-east); p504's map (above) agrees. BAND moved first (3 moves; a member in
the way gives ATTACK ALLY?).
**Round 1 with every member on GUARD** (watch log, in order): gorgons and umber hulks **GUARDING** (they didn't
come on); beholder: DEATH RAY (no victim line), CAUSE SERIOUS on **BOO 5**; FEAR: SIR, BAND, MOONSHINE, a beholder
UNAFFECTED; DISINTEGRATE RAY (no victim); bite on AXEL, miss; DEATH RAY; CAUSE SERIOUS on **MOONSHINE 6** (he
stood furthest east: **the rays reach the whole party**); FEAR: AXEL unaffected, then a 2nd FEAR: **AXEL FLEES IN
TERROR**; CAUSE SERIOUS on SIR (115 -> 101); **SLOW: all six SLOWED**; SLEEP: SPELL ABORTED. AXEL's next turn: IS
FORCED TO FLEE, bitten "FROM BEHIND", missed. **No ray failed a save in round 1** (6 rays, no IS KILLED / STONED).
**The ray range:** at least the corridor's width plus the party's depth (5-6 squares); falling back inside this
corridor doesn't take anyone out of range. Out of sight (round the corner east) is untested.

## Step 3. Resources at slot F (L7 door; VIEW and ITEMS in DOSBox, 08:18; slot G not read: same party one level on)

| | level, XP | HP | AC | THAC0 | move | weapon | missiles and charged items | scrolls, potions |
|---|---|---|---|---|---|---|---|---|
| SIR (Knight of the Rose) | **10**, 1,635,141 | 115/123 | -5 | 4 | **6** | Footman's Dragonlance 1d8+11 | **SHORT BOW +3, 40 arrows** (not ready) | white MU x2, red MU, white mage scroll 3 spells |
| AXEL (fighter) | 14, 1,588,566 | 116/127 | -4 | 0 | 12 | Footman's Dragonlance 1d8+11 | **SHORT BOW, 80 arrows** (not ready) | cleric scroll 3 spells, white MU 3 spells, red MU, a SCROLL, a POTION |
| BAND (cleric) | 14, 1,576,352 | 84/92 | -4 | 11 | **3** | mace 1d6+3 | STAFF SLING | red MU x2, white MU |
| BOO (cleric) | 14, 1,563,865 | 83/92 | -5 | 10 | **3** | mace +2 1d6+4 | STAFF SLING | cleric 3 spells, cleric 2 spells, a POTION |
| LUNA (white mage) | 14, 1,575,032 | 44/57 | -3 | 16 | **3** | none ready | 45 darts, 16 darts, dart of hornet's nest; WAND OF FIREBALLS, WAND OF PARALYZATION, 2 wands | red MU x4, cleric 2 spells |
| MOONSHINE (white mage) | **13**, 1,329,652 | 46/59 | -1 | 15 | 12 | dagger | WAND OF LIGHTNING, NECKLACE | white MU x2, red MU 1 spell |

Spells memorized: **BAND** Bless x2, CLW x5, PfE, Hold Person x6, Silence, Spiritual Hammer, Dispel x5, Prayer x2,
CSW x5 (5th+ not read); **BOO** CLW x8, Hold Person x2, Resist Fire, Silence x4, Snake Charm, Dispel x4, Prayer x3,
CSW x4, Neutralize Poison x2, CCW x2, Flame Strike; **LUNA** MM x6, Sleep, Stinking Cloud x5, Fireball x3, Hold
Person x2, Ice Storm x4, Cone x2, Hold Monsters x2, Death Spell x3, DBF x2; **MOONSHINE** Charm, MM x4, Sleep x2,
Stinking Cloud x5, Fireball x4, Hold Person, Ice Storm x3, Minor Globe, Cone x2, Hold Monsters x2, Death Spell x3.
Saves: not shown on VIEW (estimate by the AD&D tables: the clerics and AXEL save on 2-4 against death, the mages
on about 11 less their rings (+3): **the mages are the members the rays kill**, as L9 showed).

## Step 4. Missing

- **Bows: not missing.** SIR and AXEL carry short bows and 120 arrows between them; nobody had readied them.
  But the rays reach the whole party (step 1), so range buys nothing at L7's start; a bow is for a beholder that
  is not yet in sight (L9's lone one) or for the slow ones while the fighters stay out of their bite.
- **Training:** SIR (Knight L10 at 1.63 M) and MOONSHINE (L13 at 1.33 M) likely have training due (thresholds not
  read: **open**; it needs a town, so not for this door save).
- **Against FEAR:** nothing memorized names it; Dispel Magic (BAND x5, BOO x4) is the only candidate for FEAR
  and SLOW on us (it also strips our Bless and Prayer). **Protection from Evil** (+2 AC and saves against evil
  attackers, *code* curse-spells.md) is the one save buff: BAND has one, for a mage.
- **L8's chest scrolls:** not given (the party's scrolls are unidentified white/red MU and cleric scrolls; not read).
- **Darts for MOONSHINE:** LUNA has 61; MOONSHINE has no missile (a TRADE at the door).

## Step 5. The plan for L7 (strategy: hide the weak saves, kill one beholder at a time by weapons)

At the door (23,3), in this order: BAND, BOO and LUNA **DROP their steel** (800 each; LUNA's 123 gems too: move 3
is the coins' weight; a lab-only change, on the board) and VIEW shows their move; Bless (BAND), Prayer (BOO, keep
her up), **PfE (BAND) on LUNA**, Minor Globe (MOONSHINE, self: blocks SLOW and SLEEP); then one step west.
In combat: **AXEL and SIR** attack the beholder touching them, both the same one, every round (no bows: melee does
2-3 times the damage, and range doesn't escape the rays). **LUNA and MOONSHINE** move east and round the corner
south (23,3 -> 23,4 on the GEO: `wmap.py 5`), out of the corridor's line; there they GUARD. **BAND and BOO**: melee
the same beholder if a square beside it is free, else Dispel Magic on a SLOWed or fleeing fighter; cures on the
fighters. **No spell at a beholder; no area spell** while the hulks and gorgons only guard; after the beholders,
the mages come back for the hulks and gorgons (Fireball/Cone, card 3 squares). (**Correction, Lead 08:42:** CONTINUE BATTLE?
comes only when no enemy is left in play (Player 509, *code* + *seen*), so "answer NO the moment only the beholder
is left" can't be done; the board's 08:20 request is wrong on this point.)

The card, line by line: 1-2 (initiative mixed; their FEAR/SLOW are cast spells: a hit on the casting beholder may
break them) applies; 3 (area spells) not used; 4 doesn't apply; Range/sight: **applies** (the corner); Bless before
contact: **applies** (cast at the door); Prayer lives on BOO; Save at the door: slot F is it; Read the start: done
above; Doorstep buffs: Globe, Prayer, Bless, PfE; 5 (interrupt casters): the fighters' blows on the adjacent one; 6
(Holds) doesn't (immune); 9 (ground): **the corner**; 10 (spend the spells): no, they do nothing here; 11 (gear):
lances ready, bows carried; 13 Haste: none; 14-15: a member DEAD is a loss (reload); 16: records read (step 1a); 17:
two tries.
**Round 2 must show:** no member dead or stoned; the first beholder at 45 HP or less; the two mages out of the rays
(no ray or CAUSE line on them in round 2). Missed: the try goes on only while nobody is dead.

## Step 6. The tries

**Try 1 (Rematch 2, 2026-12-23 08:30-08:38): LOST in round 1 (BOO KILLED).** Door work as planned: steel dropped
(BAND, BOO 800; LUNA 800 + 123 gems): **move 3 -> 9 (clerics), 3 -> 12 (LUNA)**; Globe on MOONSHINE, PfE on LUNA,
Bless, Prayer; SEARCH off (the step then took 1 minute, 2:05 -> 2:06, not 10). The buffed door is in slot J:
`rm1/saves/dq_J_L7war_buffed_rm2` (try 2 starts there). Round 1: MOONSHINE first: 12 moves east and south into
the passage below the corridor's south wall (out of the corridor's line). AXEL attacked the beholder at range 1
(result not logged: the log started after); then by script (`rm1/war_auto.sh`, log `rm1/war_try1_log.txt`) BAND,
**LUNA (not hidden: a change from the plan, to save context)**, BOO and SIR on GUARD (SIR had no foe in reach).
Beholders: CAUSE SERIOUS on SIR 6; FEAR: **SIR FLEES IN TERROR** (AXEL unaffected); SLOW on LUNA, BOO, SIR, BAND,
AXEL: **not on MOONSHINE** (hidden, or the Globe: one of the two worked); then a DEATH ray: **BOO IS KILLED**.
A loss (card 17): one try left for this plan.
**Read from it:** hiding works for whoever gets there (MOONSHINE took nothing); the death ray kills a cleric too,
so PfE and hiding are wanted on every member who can't hit, not only the mages. **For try 2:** from slot J, LUNA,
BAND and BOO also go round the corner on their first turn (move 12/9 now), only AXEL and SIR fight; if FEAR
takes a fighter, he runs for the corner too.

**Try 2 (Rematch 3, 2026-12-23 08:43-08:52): LOST (stalemate; the plan's 2nd loss, card 17).** From slot J, log
`rm1/try2_rm3/war_try2_log.txt`, screens `rm1/try2_rm3/`. Round 1: SIR then AXEL hit the beholder beside them,
**75 -> 63 -> 30**. **Aiming at a 2x2 beholder:** AIM NEXT gives RANGE 2 and no TARGET though it touches the
fighter; MANUAL, cursor on the touching square, gives RANGE 1 and TARGET (`rm_a.png`; `war_auto.sh`'s NEXT misses
it). LUNA, BOO, BAND and MOONSHINE each went east, through the gap at the corridor's east end and west under its
south wall (5-9 move points; diagonals cost more than 1). Beholders' round 1: FEAR twice (**AXEL, then SIR FLEE IN
TERROR**), SLOW on everyone still in the corridor (**not LUNA**, already hidden), DEATH and DISINTEGRATE rays with no
victim line, CAUSE SERIOUS 11 on SIR and 12 on BOO, then **SIR IS STONED**. Rounds 2-3: the four hidden members
GUARD; **no enemy in their sight** (AIM NEXT lists none) and **every beholder, hulk and gorgon GUARDS**: nobody
comes round the corner; AXEL had no turn and is not on the screens (fled off the map? unknown). No member died.
**Read from it:** hiding works completely (nothing reached the four, nothing hunted them), but FEAR takes both
fighters in round 1, and nobody else can hurt a beholder. **The plan can't win; the defeat report is
`player_lab/rm1/defeat_L7war_rm.md`** (recommendation: pass the war by edit in the lab, as card 17; to the Lead).
**What it costs the Player's party** (Lead 08:41): the steel dropped at the door (800 each from BAND and BOO, 800 and
123 gems from LUNA) is picked up again after the fight (TAKE on the square, the party then back to move 3);
nothing is dropped mid-fight. A party that keeps its steel has move 3: the clerics and LUNA would not reach the
corner on turn 1 (5-9 points needed).

**L9 patrol, Rematch try 1 (Rematch 3, 08:58-09:03): stopped unfinished in round 2 (context line), not counted.**
Buffed door saved in the lab: `rm1/saves/dq_I_L9buffed_rm3` (slot I at 2,26: Minor Globe MOONSHINE, Bless, PfE
LUNA, Prayer; face **north** (Right from the loaded W facing), Up). Start (`rm1/try2_rm3/rm9c1.png`): gorgons in the
two rows above the party, touching the front; the beholder out of sight. Round 1: SIR, BAND, AXEL hit gorgons
(AIM NEXT works on 1x1 gorgons); LUNA's and MOONSHINE's Hold Monsters each take 4 picks when the spell goes off
(NEXT, TARGET x4). The beholder's first act: **FEAR: SPELL ABORTED** (log `rm1/L9_try1_rm3_log.txt`). Next: rerun
from slot I by the same moves, then the beholder by AXEL and SIR (MANUAL aim), the rest out of its sight.

**L9 patrol, Rematch try 1 rerun (Rematch 4, 2026-12-23 09:08-09:34): LOST in round 6 (BOO DISINTEGRATED; card 17,
the try counts).** From slot I, log `rm1/try1_rm4/last_log.txt` (the last rounds; earlier rounds read off the screen
as they ran), helper `rm1/war9h.sh` (war9.sh plus Hold Monsters' four picks; `NOB=1` no stop on BEHOLDER lines; stops
on a fighter with nothing at range 1). Round 1: AXEL 19 on a gorgon, **two gorgons down** (AXEL; BAND slays a held
one); LUNA's and MOONSHINE's Hold Monsters held several (**the beholder: IS UNAFFECTED**); the beholder's first act
FEAR: SPELL ABORTED (as Rematch 3). Round 2: MOONSHINE's 2nd Hold (3 held); the beholder **comes into sight at range 9**
behind the gorgons. Round 3: FEAR (a gorgon flees; BAND unaffected), **SLOW on all six, MOONSHINE included** (the
Minor Globe didn't stop it), SLEEP aborted. Rounds 3-5: the fighters can't reach a gorgon (the party fills the corridor;
SIR boxed in; AXEL reached one by kp7, kp4 and struck); **FEAR every round: SIR flees from round 4 on**, BOO from round 6;
DEATH rays several times with no victim line. Round 5: **the beholder moves into melee** (attacks BAND 6, touches AXEL),
HP 75 -> 45 -> 39 (the hits not seen in the log). Round 6: FLESH TO STONE: **BAND IS STONED**; CAUSE SERIOUS on BOO;
DISINTEGRATE: **BOO IS DISINTEGRATED** (a death: the loss).
**Read from it:** (1) the beholder doesn't stay back: it closes in from out of sight by round 2 and to melee by round 5,
so "the rest out of its sight" needs a place it won't come to; in L9's corridor there isn't one near the door. (2) FEAR
lands every round and takes the fighters one after another; **DQK has no Remove Fear** (BAND's grimoire, 1st level:
Bless, Cure Light Wounds, Detect Magic, Protection from Evil, Resist Cold; `rm1/try1_rm4/band_grimoire.png`); the
clerics' Dispel Magic (BAND 5, BOO 4) is the only cure in hand. (3) The fighters must stand in front at the start
(the corridor is two wide and the clerics blocked them). (4) Keys: in MOVE/ATTACK, **Esc undoes the move**; at the
menu, **e is END** (it ended AXEL's turn beside the beholder); after a move, d (DONE) gives the menu back.

**L9 patrol, Rematch try 2 (Rematch 4, 09:38-10:03): LOST (SIR DISINTEGRATED; the fight's 2nd loss, card 17: stop).**
From slot I, log `rm1/try2_rm4/war_log.txt`, driver `rm1/try2_rm4/war9r.sh` (fighters: `hitb.sh`, the beholder by
AIM MANUAL over the 8 squares, else a gorgon; clerics stop when a fighter flees). Rounds 1-3: SIR 19 and AXEL 12 on
gorgons, BAND on one; three Hold Monsters (LUNA 2, MOONSHINE 1): by round 4 **four gorgons left, all HELPLESS**; the
beholder **at range 10** (round 4), FEAR aborted twice early. Round 4: FEAR: **SIR flees**; SLOW on all six again;
SLEEP aborted. Round 5: **BOO's Dispel Magic on SIR** (an area: SIR, BAND, MOONSHINE and a gorgon IS AFFECTED).
Rounds 6-7: SIR slays a helpless gorgon; FEAR again (SIR, AXEL, BAND flee; a gorgon too); CAUSE SERIOUS on BAND 9;
the beholder in melee; SIR attacks it and misses; **DISINTEGRATE: SIR IS DISINTEGRATED**.
**Read from it:** the Holds win the gorgons; the beholder's FEAR every round beats one Dispel a round, and its rays
kill once it is close. Defeat report `player_lab/rm1/defeat_L9patrol_rm.md`, to the Lead.

**L7 war: passed in the lab by edit (Rematch 5, 2026-12-23 10:29; Lead 10:05).** ECL 12 A732 tests [013B] & 4 and
exits (no fight) when set; a win sets it (A88A). Save byte **314 |= 4** (0 -> 4; the Player's slot G shows 04 there
after their own pass) and **+54,656 XP each** (the Player 504 figure; ECL loads beholder 4 x3, hulk 12 x4, gorgon
20 x4). `rm1/saves/dq_F_L7passed_rm5` (from slot F; not booted: the flag is the same one the Player's game carries).

**L9 patrol, kiting try (Rematch 5, 10:32-10:50): stopped in round 2 at the context line; not counted.** From slot I
with ranged weapons readied at camp (`rm1/saves/dq_I_L9ranged_rm5`): BAND's and BOO's **staff slings are two-handed**
(they ready only with shield and mace off: AC -4/-5 -> -2); LUNA's **Dart of Hornet's Nest readies only alone** (not
with the 45 darts). Log `rm1/try_rm5/war_log.txt`, screens `rm1/try_rm5/`. Round 1: MOONSHINE's and LUNA's Holds
held some gorgons; AXEL and **BOO's sling (range 4) each slew a HELPLESS gorgon** (a missile kills a held foe too).
**A missile can't fire with a foe touching the shooter** (BAND's sling: no TARGET at any range while a gorgon touched
him). Round 2: the beholder **in sight at range 10** (LUNA's aim; `r2beh.png`); LUNA and MOONSHINE walked SE down
the diagonal passage out of sight (2 squares each: SLOW? not read). AXEL swapped lance for bow in combat (VIEW ITEMS;
no turn lost) and **hit at range 9** (2 points). In the same round the beholder landed **CAUSE SERIOUS (5) and FEAR on
BAND** (BAND unaffected; a gorgon fled), BAND standing about as far from it as AXEL. **The ray range:** FEAR and
CAUSE SERIOUS land at about 9-10, the bow's own reach (9 seen): **kiting can't keep the fighters outside its powers**;
only being out of sight does.
