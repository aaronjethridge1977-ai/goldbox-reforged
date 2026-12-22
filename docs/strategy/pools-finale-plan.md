# Pools of Darkness: the finale, a plan for the replay

Pools Finale Plan 1, 2026-12-22 (a one-off planning run for Jeremy, through the Lead). Nothing was played. Sources:
the Player's records (README Players 183, 230, 234-237; lab `~/gbr/player_lab/p237`), the door save
(`.lab/for-jeremy/pools-finale-door-H`, read as files), the original's own data (`pdroot`: MON1CHA, MON1SPC, ITEM0,
ECL block 75), Talonius' Pools reconstruction (read only, nothing copied) and the Cluebook. Tags as in the guide:
*seen*, *code*, *book*.

## Summary

**The seven losses were fought against the wrong breath.** The game's monster file gives the dracolich a
**lightning** breath, not cold, and makes it immune to cold, fire and electricity. The 11-13 "minions" in the fight
are the **blue** Minions of Bane, and they breathe lightning too. So round 1 holds 16-20 lightning bolts (80 each
from a dracolich, 45 from a minion, half on a save), each running through every member standing in its line.
Resist Cold on all six did nothing. Holding a tight line gave each bolt two to four of ours. Closing in made the
fighters strike blue minions, which return double the damage. **Levels are not the fix:** the "5 levels untrained"
are one level each for five members (a few HP), and going back to train would cost the armour found in Bane's
Land. **What matters, in order:** (1) play the right fight: spread out of the bolts' lines, never melee a blue
minion, Delayed Blast the minions first, the one Ring of Electrical Immunity on TOMAS, Haste; (2) re-memorize from
`p234_mahdoor` (about 35 spell slots are dead weight in this fight); (3) the game's own play level (ALTER, LEVEL):
it scales monster HP, and a breath does the breather's maximum HP, so Squire cuts every bolt to three quarters and
Novice to half. At Veteran the three fights in a row, with one immunity ring and no rest, are a long shot even
played right; the Cluebook's own page 1 tells a party that finds the game too hard to lower the level. **One
decision is needed from the Lead before the replay: may the Player drop to Squire, then Novice, after two losses at
Veteran?** Recommended: yes. The ending's script doesn't read the level.

## 1. Why it was lost

**What the records show** (*seen*, logs `fight_p236_f1*.log`, `fight_p237_f1..f4.log`, `fs1..4.log`):

- Our members mostly acted before the foes. In try 2 of Player 237 five of ours had acted (two guards, ALWYN's
  Heal, NESSA's Delayed Blast, TOMAS's Heal) and KELVAN still went from 122 to dead before round 1 ended. So it
  was not "they go first". It was the amount of damage in one round.
- TOMAS died before his turn in two of seven tries (he starts at 1-16 HP; any bolt that touches him kills him).
- Holding the line: KELVAN dead from 122, TOMAS 89 to 4 "without contact". Closing in: NESSA dead from 70; then
  ALWYN, GARRET, TOMAS and KELVAN down in one round. In both close-in tries the log reads "KELVAN strikes MINION
  OF BANE" and "GARRET strikes MINION OF BANE".
- NESSA's Delayed Blast kills minions and pets (3 + 2 a cast). Delayed Blast, Meteor Swarm, Cone of Cold and
  TURN did nothing to the dracoliches.

**What the game's data says** (*code*: MON1SPC.DAX's effect lists for the four monsters the fight loads, ids 77, 3,
9 and 7; effect numbers named from the reconstruction; second look: record 9 is the blue minion whose lightning
breath Players 218-219 saw, so the numbering holds):

| Foe ('many' / 'somewhat') | HP | What it does | What it ignores |
|---|---|---|---|
| Dracolich (5 / 7) | 80 | **lightning breath** for 80, three times a fight; paralysing touch; flies (move 24) | fire, cold, electricity, breath, plain weapons, fear; sees invisible |
| Blue Minion of Bane (11 / 13) | 45 | **lightning breath** for 45, three times; **a blow struck from the next square returns double its damage to the striker** | breath, fear; sees invisible |
| Bit of Moander (4 / 5) | 72 | four blows of 4d6; a petrifying touch; slow (move 12) | fire, electricity, death magic; half damage from blades and clubs |
| Pet of Kalistes (9 / 9) | 59 | poison bite (save or die), Disintegrate, Feeblemind, Charm; blinks | magic resistance 85 (about 15% against a level-25 caster) |

- **There is no cold breath in this fight.** Player 237's note ("the white-dragon effect, a cone, cold") doesn't
  match the file: the dracolich's record carries the blue dragon's breath and nothing else. Resist Cold and Fire
  Shield were wasted. To confirm on the first try: the game prints "breathes lightning" and "from Electricity".
- **A lightning breath** (*code*, the reconstruction's lightning-breath and bolt-path routines): it is used at the
  start of the breather's turn, from where it stands, at long range. The bolt starts at the target and runs on
  about 9 squares, striking **every figure it crosses**, and comes back off a wall. Damage is the breather's
  maximum HP; a save against spells halves it. Unlike the cone breaths, it is **not** refused when the breather's
  own side stands in the way (they are all immune). So "close in so the cones hold their own" could not work.
- **What stops it:** (a) immunity to electricity: the **Ring of Electrical Immunity** (GARRET wears the party's
  only one); (b) immunity to breath: the **Scroll of Protection from Dragon Breath** (the party owns one; it is in
  Limbo's storage, and Bane's gate would destroy it); (c) the save. Nothing else. Minor Globe and Globe act on
  spells by level and a breath is not a spell (NESSA died in round 1 under a Minor Globe, *seen*). Blink and
  Mirror Image act on blows. Resist Cold acts on cold.
- **The size of round 1 at Veteran**, 'many': 5 x 80 + 11 x 45 = 895 before saves, about 500 after them, if every
  bolt found one member. The party holds about 620 HP once TOMAS is healed. In the tight block (two rows of
  three or four) most bolts found two to four members. That is the whole of the seven losses.
- **Turn order** (*code*): each figure rolls d6 plus its Dexterity bonus every round (ours +3 at Dexterity 18),
  highest first. That is why ours usually act before most of theirs. It can't be relied on for all six.

## 2. The fixes, ranked

1. **Fight the lightning, not the cold (free, at the door save).**
   - **Spread out of the lines.** No two of ours on one line from a breather. The mass stands east and south-east,
     so a slanted row from north-east to south-west, a knight's move apart (one square across, two down), takes
     one member a bolt from the east, south-east and south. Keep off the walls (bolts come back).
   - **Never strike a blue minion from the next square.** Arrows, darts and spells from two squares or more only.
     The fighters' blades are for dracoliches and pets.
   - **Minions first.** They are 11 of the 16 breathers and a Delayed Blast kills every one it covers, save or no
     save (about 110 damage against 45 HP). Each minion dead before its turn is up to three bolts gone.
   - **The Ring of Electrical Immunity goes to TOMAS.** He holds the Crystal, starts at 1-16 HP and died first in
     two tries of seven. With the ring no breath can touch him, and ALWYN's first Heal is no longer a race.
   - **The kit faults in every log:** TOMAS has no weapon readied; NESSA's darts aren't counted as ready. TOMAS
     also carries a **Ring of Blinking, not readied** (blows miss him once he has acted in a round).
2. **The play level** (free, the game's own menu; *code* + *book*). A monster's HP is scaled when the fight loads
   it: Novice half, Squire three quarters, Veteran as written; Novice and Squire also add +2 / +1 to our rolls to
   hit. A breath does the breather's maximum HP, so at Squire a dracolich's bolt is 60 and a minion's 33; at
   Novice 40 and 22, and the foes die in half the blows. Saves don't change. The level is a byte in the saved
   game (3 = Veteran now) and block 73's camp has ALTER. The Cluebook's first page: "If you find the game to be
   too hard, you should make it easier by changing the level of difficulty." This is the one fix that also
   carries the third fight (below), where there is no magic to heal with. It needs the Lead's ruling.
3. **Haste** (free; NESSA has one memorized). Doubles the fighters' blows (a dracolich in about two rounds
   instead of four) and everyone's movement for the spread. Cast it last in camp: Player 237's camp spells all
   lasted into the fight. It ages each target a year; the members are 31 to 113 years old now and no ability
   changed on the way there, but check the sheets after the cast. This is the "absolutely necessary" case of
   Jeremy's Haste rule.
4. **Re-memorize from `p234_mahdoor`** (about 30 minutes: Player 236 did exactly this, rest and Mahasvad and the
   clock, in one run). At the door about 35 slots can do nothing in these fights: 8 Resist Cold (cast or left),
   11 Slay Living and 4 Destruction (every foe here is immune to death magic), 9 Hold Person (no persons), 7
   Blade Barrier, NESSA's Death Spell, 2 Stone to Flesh kept as cures, 2 Slow, Hold Person. Better: clerics all
   6th-level slots on **Heal** (18 instead of 10), 5th on Cure Critical Wounds (keep one Raise Dead), 1st on
   Protection from Evil and Bless, 2nd on Resist Fire and Slow Poison; NESSA 3rd on **Haste x3** and Fireball x2,
   5th on Cone of Cold (the Bits take cold) and Hold Monsters (minions), 6th on **Disintegrate x4** (the one
   spell that kills a dracolich: it saves on 11) plus the Globe. No levels are involved.
5. **Gear inside the inner palace** (optional; *code*, block 73's TREASURE lines read against ITEM0.DAX, and the
   Cluebook's rooms 10, 11 and 13). The Alcove of Tapestries holds Scale Mail +4 and Leather +4 (ALWYN wears no
   armour: AC 4) behind a fight; the Artifact Hall and the Room of Flags hold staff slings, bolts +3, darts +3,
   arrows +2 and a javelin +3 (missiles for the last fight). Reaching them from `p236_rc73` costs bell fights
   (any north or west step onto a low-numbered square). Worth it only if the third fight is what fails.
6. **Levels: no.** From the door save's records (class level, XP; thresholds from Player 183): HALDOR fighter 27
   (XP for 28), GARRET fighter 29 (for 30), ALWYN and TOMAS cleric 29 (for 30), NESSA magic-user 25 (for 26),
   KELVAN ranger 25 (trained). **One level each for five members**: about 3 HP a fighter, 2 a cleric, 1 for NESSA.
   The way back is Dark Phlan's gate to Limbo, and coming in again destroys every item with a plus, drow chain
   included (Player 230, *code*): the party would return more exposed than it left. Limbo's storage (119 items,
   among them the breath scroll, Plate +5, Boots of Speed, 8 Potions of Extra Healing) is out of reach for the
   same reason.
7. **Positioning against cones, Fire and Cold Shields, Minor Globe, Mirror Image, Blink:** no effect on this
   breath (section 1). Time Stop is not in Pools' spell list.

## 3. The plan for the Player

### Before the door (each rung starts here)

1. Restore `p237_buffed` (rung A) or the new door save (rung B). Camp.
2. **Trade:** GARRET's Ring of Electrical Immunity to TOMAS; ready it and TOMAS's Ring of Blinking. HALDOR's
   Hammer +4 to TOMAS, readied (a weapon of +3 or more is needed for Gothmenes later). KELVAN's Fine Long Bow to
   HALDOR with HALDOR's own 10 Arrows +4, carried for the third fight. NESSA: ready the darts as ammunition.
   Run `kit.py`: it must print no fault.
3. **Heal to full** with the small cures (ALWYN 96/104, GARRET 134/150 and TOMAS 82/89 in the door save). Keep
   every Heal.
4. **Level** (rungs C and D only): ALTER, LEVEL, then check the save's byte.
5. **Buffs, in this order** (the short ones last): Protection from Evil on NESSA, TOMAS, ALWYN, HALDOR; Barkskin
   (KELVAN); NESSA Mirror Image; Prayer; **Haste on the whole party, last**; check the sheets (ages, abilities).
   Leave out Resist Cold and Fire Shield. Save as the new door save.
6. The deadline step and the grab as `finstart.sh`. **If the countermand drives back only 'somewhat' (7
   dracoliches, 13 minions: memory cell 25C reads 1), restore and step again** before fighting.

### Round 1, first fight

Read the board first: where the minions' biggest knot is, where the dracoliches are, where the walls are.

| Member | Round 1 |
|---|---|
| NESSA | Step to the square farthest from the mass that isn't behind another member, then **Delayed Blast on the minions' biggest knot** (no ally in the blast: work out its squares). Every later round the same, then Meteor Swarm, until no minion stands. |
| ALWYN | Step into the slanted row; **Heal TOMAS**. Later rounds: Heal whoever is under half. |
| TOMAS | Step into the row. If ALWYN's Heal has landed, Heal the most hurt member; if not, Heal himself. |
| KELVAN | Step into the row; two arrows at a minion the blast missed. Never a blade on a minion. |
| HALDOR, GARRET | Step into the row, front (east) end. Strike only a **dracolich or pet** that comes next to them; otherwise guard. No walking out. |

From round 2: NESSA keeps blasting minions, then pets. The fighters, hasted, take the dracoliches one at a time,
two on one. Bits come last and slowly: Cone of Cold and Ice Storm, then blades. A petrified member: Stone to Flesh.
A paralysed member: stand a fighter beside him. After the third round the breaths that are left are few: count
them (three a breather).

**Round-1 condition and restart.** Not "the foes acted first" (initiative mixes the sides every round, fight
card 1). Restart with a new seed when, in round 1, a member dies, or NESSA's first Delayed Blast doesn't land.
Up to five restarts a rung, as the standing rule. Past round 1, fight on to the end.

**Before the last foe falls:** leave one slow foe (a Bit) alive and away from us, spend the Cures and then the
Heals until all six are full, then kill it. There is no camp between the fights.

### The second fight: Xoham (2 death tyrants, an elder orb, 4 beholders; 3 if a member is down)

*code*: 75 HP each, move 3, every spell fails on them (magic resistance 255). Their eye rays are saves, and the
level doesn't change saves. What has worked on this run (Players 226, 228, 229): **blades**. Everyone closes at
once, two or three on one eye, the elder orb first (it holds Disintegrate, Flesh to Stone, Mass Charm, a Delayed
Blast). The clerics follow and heal. NESSA stays out of sight lines when she can and uses Stone to Flesh. Haste,
if it still runs, is worth most here (they barely move; we reach them in one round). A loss here replays the
first fight, so **fight on after a first death**; stop only when three are down. Heal to full before the last eye
falls (they don't close in, so keep one alive only if it is out of sight).

### The offer, and the third fight

Answer **NO** to Gothmenes' offer to teach the word (YES is the trap or a harder fight: one more green dragon and
the stronger Bits). Then the party's magic is stopped: no Heals, no blasts.

*code*: Gothmenes (59 HP, **hit only by +3 or better**, immune to fire, cold and electricity), 2 green dragons
(72 HP, poison breath for 72, half on a save, three times), **8 blue minions** (24 more bolts) and 2 Bits.

- Start in the slanted row again, spread wider.
- **Missiles on the minions**, never blades: KELVAN's bow (arrows +4, +3), GARRET's short bow, HALDOR's Fine Long
  Bow, NESSA's darts +4.
- Blades of +3 or more on Gothmenes when he comes: HALDOR's long sword +3, GARRET's drow sword +3, ALWYN's
  staff +4, TOMAS's hammer +4. KELVAN's sword is +1: he keeps shooting.
- The dragons next (blades), the Bits last (stay out of their reach while anything else lives: a petrified
  member can't be cured here).
- TOMAS, immune to the bolts, stands nearest the minions.
- At Veteran this fight carries about 650 HP of bolts over three rounds with no healing: it is where the level
  matters most. Whether the breaths still work under Bane's ban is not known: watch the first minion's turn.

### The rungs

| Rung | What changes | Tries |
|---|---|---|
| A | The door save as it is, with the trades, the spread, Haste; Veteran. A cheap test of this plan's reading: write down each breath's text, its damage, who was in its line, and that TOMAS takes none. | 2 |
| B | Re-memorized from `p234_mahdoor` (fix 4), Mahasvad, the clock, the same camp steps; Veteran. | 2 |
| C | The same door save at **Squire** (needs the Lead's yes). | 2 |
| D | **Novice.** | 2 |

A try is one fight fought past round 1; round-1 restarts don't count. If rung A's first try shows cold damage or
a cone after all, stop and report: this plan's reading would be wrong.

## 4. If it still loses twice

**Report** (the defeat report, `docs/strategy/defeat-report.md`, per rung): the turn order of round 1 on both
sides; every breath in the game's words (who breathed, "lightning" or not, the damage, saved or not, each member
in its line with their squares); whether TOMAS's ring stopped every bolt; how many minions each blast killed; our
HP after each round; which fight of the three it was; the level byte; how many rounds Haste lasted. Screenshots
of the start, the end of round 1 and the loss. That is enough for the Lead or Jeremy to choose the next step.

**A pass by edit does not lose the ending**, if the edit stays inside the fight. *code* (block 75): after each
of the three fights the script tests only whether the fight was won, then goes on with its own text, the award,
the next fight and the ending. Nothing checks HP, the level or how the foes died. A fight that ends without a
win sends the party round again ("RETURN!", "THE BEHOLDERS CATCH YOU!", "THE BALOR EASILY CATCHES YOU"). So never
edit the script's position or its cells: the story would skip. The choices, least intrusive first:

1. **The play level** (rungs C and D): the game's own setting, no edit at all.
2. **Five more Rings of Electrical Immunity** in the save (a copy of GARRET's item record on each member): an item
   the game itself gives, and it removes the lightning from the first and third fights. The beholders and
   Gothmenes still have to be beaten by play.
3. **The foes' HP in memory during a fight** (the Moander cult's precedent): the fight still ends as a win and
   the script runs on.

With any of the three the offer, the ban on magic, Gothmenes' end and the return to Phlan all play. One thing
does change the text: members down after the second fight (Gothmenes remarks on the losses, and Xoham brings one
beholder fewer when someone is already down), so raise the fallen in the story's own way, not by edit, if the
words are to match a clean win.

## Open points for the first try to settle

- The bolt's damage: the breather's maximum HP by the reconstruction; Player 169 once noted "its current HP" for
  dragons. Read one bolt from a wounded dracolich.
- Whether a wall stands close enough behind the starting block to send bolts back.
- Whether Haste cast in camp still runs when the first fight opens, and into the second.
- The save's seventh character file (SHAL) is not in the party list the fight shows: ignore it.
