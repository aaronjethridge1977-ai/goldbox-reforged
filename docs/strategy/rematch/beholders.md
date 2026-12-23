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

## Steps 3-6: open (the next chat)

Questions step 3-4 must answer first: what bows/crossbows and arrows the party holds (none known: plan section 0
"any bow"); the ray's range (from the start squares, by text); whether FEAR is stopped by anything we have (Remove
Fear? Prayer?); whether CONTINUE BATTLE? NO can be answered at once when only the beholder is left at L9 (Player 508
answered it late: the beholder had a dozen turns); Hizden's long bows and arrows (a shop: a save edit if out of reach).
